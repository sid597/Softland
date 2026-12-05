(ns x1.passc
  "Pass C: the store's commits replayed as acts, in arms N (the id is the
  name), K (an id of its own, kept by a matcher) and H (the id is the
  content). Each commit: cut the files that it changed (cut B), read what
  the lane holds for them, write the difference."
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [x1.core :as core]
            [x1.cut :as cut]
            [x1.git :as git]
            [x1.line :as line])
  (:import [java.util.concurrent Executors Callable TimeUnit]))

(def scope ["src-store" "test-store"])
(def first-commit "c70bc3405d987cb7c8289ab3f84bd89a51d87dbc")
(def empty-tree "4b825dc642cb6eb9a060e54bf8d69288fbee4904")

(defn commits
  "The commits of main's first-parent line from c70bc34 to the subject that
  touch the scope, oldest first."
  []
  (let [all (str/split-lines (apply git/sh "rev-list" "--first-parent" "--reverse" git/subject "--" scope))]
    (vec (drop-while #(not= first-commit %) (remove str/blank? all)))))

(defn parent-of [sha] (or (git/first-parent sha) empty-tree))

;; ------------------------------------------------------------------ helpers

(def ^:private pool (delay (Executors/newFixedThreadPool 8)))

(defn pmap8 [f coll]
  (let [fs (mapv (fn [x] (.submit ^java.util.concurrent.ExecutorService @pool ^Callable (fn [] (f x)))) coll)]
    (mapv #(.get ^java.util.concurrent.Future %) fs)))

(defn- counter [] (atom 0))

(defn- place-state
  "A read's places into {k {:value :fact}}, values only."
  [places]
  (reduce (fn [m [[_ k] p]] (if (= :value (:holds p)) (assoc m k {:value (:value p) :fact (:fact p)}) m))
          {} places))

(defn read-entity-state [ctx lanes reads e]
  (swap! reads inc)
  (place-state (:places (core/read-entity ctx lanes e))))

(defn read-file-state
  "What the lane holds of a file: {:file {k {:value :fact}} :parts {pid {k ..}}}."
  [ctx lanes reads fid]
  (swap! reads inc)
  (let [pids (map first (keys (:places (core/read-points-at ctx lanes :part/of fid))))
        fstate (read-entity-state ctx lanes reads fid)
        ps (pmap8 (fn [pid] [pid (read-entity-state ctx lanes reads pid)]) pids)]
    {:file fstate :parts (into {} (filter #(= fid (get-in (second %) [:part/of :value]))) ps)}))

(defn find-file
  "The file entity at `path`, by `:points-at` on `:file/path`."
  [ctx lanes reads path]
  (swap! reads inc)
  (some (fn [[[e _] p]] (when (= :value (:holds p)) e))
        (:places (core/read-points-at ctx lanes :file/path path))))

;; ------------------------------------------------------------------ orders

(defn orders
  "Order numbers for the new parts of a file, in order, where each may carry
  the order it had (`olds`, nil for none). Parts whose old orders rise are
  kept; the others take the whole number halfway between their neighbours
  (spread evenly when several), or the file is numbered anew. Gives
  [orders renumbered?]."
  [olds]
  (let [n (count olds)
        kept (loop [i 0 last -1 out #{}]
               (if (= i n) out
                   (let [o (nth olds i)]
                     (if (and o (> o last)) (recur (inc i) o (conj out i)) (recur (inc i) last out)))))
        res (loop [i 0 out [] ok? true]
              (if (= i n) [out ok?]
                  (if (kept i)
                    (recur (inc i) (conj out (nth olds i)) ok?)
                    ;; a run of unkept parts from i to j-1
                    (let [j (or (first (filter #(or (kept %) (= % n)) (range i (inc n)))) n)
                          lo (if (seq out) (peek out) 0)
                          hi (when (< j n) (nth olds j))
                          k (- j i)]
                      (if (nil? hi)
                        (recur j (into out (map #(+ lo (* 1024 (inc %))) (range k))) ok?)
                        (let [os (map #(+ lo (quot (* (- hi lo) (inc %)) (inc k))) (range k))]
                          (if (and (< (- hi lo) (inc k)) true)
                            [nil false]
                            (recur j (into out os) ok?))))))))]
    (if (first res)
      [(first res) false]
      [(mapv cut/order-of (range n)) true])))

;; ------------------------------------------------------------------ diffs

(defn diff-facts
  "old {e {k {:value :fact}}} and new {e {k value}}: the facts that make
  the lane hold new, with counts."
  [old new]
  (let [facts (transient []) c (atom {:new 0 :replacing 0 :retract 0})]
    (doseq [[e ks] new [k v] ks]
      (let [o (get-in old [e k])]
        (cond
          (nil? o) (do (conj! facts {:e e :k k :v v}) (swap! c update :new inc))
          (not= (:value o) v) (do (conj! facts {:e e :k k :v v :replaces (:fact o)}) (swap! c update :replacing inc))
          :else nil)))
    (doseq [[e ks] old [k o] ks :when (not (contains? (get new e) k))]
      (conj! facts {:e e :k k :replaces (:fact o)}) (swap! c update :retract inc))
    [(persistent! facts) @c]))

(defn part-values [fid order p]
  (cond-> {:part/of fid :part/order order :part/kind (:kind p) :part/text (:text p)}
    (:name p) (assoc :part/name (:name p))
    (:level p) (assoc :part/level (:level p))))

(defn file-values [path blob bytes n]
  {:file/path path :file/blob blob :file/bytes bytes :file/parts n})

;; ------------------------------------------------------------------ the matcher (arm K)

(defn- line-sim [a b]
  (let [la (frequencies (str/split-lines a)) lb (frequencies (str/split-lines b))
        common (reduce + 0 (map (fn [[l n]] (min n (get lb l 0))) la))
        total (+ (reduce + 0 (vals la)) (reduce + 0 (vals lb)))]
    (if (zero? total) 0.0 (/ (* 2.0 common) total))))

(def near-equal 0.5)

(defn match-parts
  "Matches the new parts of the commit's changed files to the old parts
  that the lane held. `files` is [{:fid :new [parts] :old {pid state}}].
  Gives {fid [old-pid-or-nil ...]} and counts by rung."
  [files]
  (let [claimed (atom #{})
        res (atom (into {} (map (fn [f] [(:fid f) (vec (repeat (count (:new f)) nil))]) files)))
        rungs (atom {:kind-and-name 0 :equal-text 0 :near-equal-text 0 :new 0})
        old-of (fn [f] (sort-by #(get-in (val %) [:part/order :value]) (:old f)))
        v (fn [st k] (get-in st [k :value]))
        rung-of (atom {})
        take! (fn [fid i pid rung] (swap! claimed conj pid) (swap! res assoc-in [fid i] pid) (swap! rungs update rung inc)
                (swap! rung-of assoc [fid i] rung))]
    ;; rung 1: kind and name in its file
    (doseq [f files [i p] (map-indexed vector (:new f)) :when (:name p)]
      (when-let [pid (some (fn [[pid st]] (when (and (not (@claimed pid)) (= (:kind p) (v st :part/kind)) (= (:name p) (v st :part/name))) pid))
                           (old-of f))]
        (take! (:fid f) i pid :kind-and-name)))
    ;; rung 2: equal text, its own file first, then anywhere in the commit
    (doseq [f files [i p] (map-indexed vector (:new f)) :when (nil? (get-in @res [(:fid f) i]))]
      (when-let [pid (or (some (fn [[pid st]] (when (and (not (@claimed pid)) (= (:text p) (v st :part/text))) pid)) (old-of f))
                         (some (fn [g] (when (not= g f) (some (fn [[pid st]] (when (and (not (@claimed pid)) (= (:text p) (v st :part/text))) pid)) (old-of g)))) files))]
        (take! (:fid f) i pid :equal-text)))
    ;; rung 3: in one file, near-equal text of the same kind
    (doseq [f files [i p] (map-indexed vector (:new f)) :when (nil? (get-in @res [(:fid f) i]))]
      (let [cands (for [[pid st] (old-of f) :when (and (not (@claimed pid)) (= (:kind p) (v st :part/kind)))
                        :let [s (line-sim (:text p) (or (v st :part/text) ""))] :when (>= s near-equal)]
                    [pid s])]
        (if-let [[pid _] (first (sort-by (comp - second) cands))]
          (take! (:fid f) i pid :near-equal-text)
          (do (swap! rungs update :new inc) (swap! rung-of assoc [(:fid f) i] :new)))))
    {:match @res :rungs @rungs :rung-of @rung-of :claimed @claimed}))

;; ------------------------------------------------------------------ arms N and K

(defn cut-new
  "The new text of a path at a commit, cut B. Nil when the blob is not text."
  [rd sha path]
  (let [blob (str/trim (git/sh "rev-parse" (str sha ":" path)))
        bs (rd blob)
        text (git/utf8-text bs)]
    (when text
      {:path path :blob blob :bytes (alength ^bytes bs) :parts (:parts (cut/parts path text))})))

(defn replay-commit
  "One commit in arm :n or :k. Gives the commit's counts."
  [ctx lane arm draw rd prev-commit-id sha]
  (let [lanes [(:lane lane)]
        reads (counter)
        parent (parent-of sha)
        changes (sort-by :path (git/changes parent sha scope))
        t0 (line/now-ms)
        ;; the files, old and new
        files (vec
               (for [{:keys [status path from]} changes
                     :let [s (first status)
                           old-path (case s (\R) from (\A \C) nil path)
                           new? (not= s \D)]]
                 {:status status :path path :old-path old-path :new? new?}))
        with-old (mapv (fn [f]
                          (let [fid-old (when (:old-path f)
                                          (case arm
                                            :n (cut/file-id-n (:old-path f))
                                            :k (find-file ctx lanes reads (:old-path f))))
                                st (when fid-old (read-file-state ctx lanes reads fid-old))]
                            (assoc f :fid-old (when (seq (:file st)) fid-old) :old st)))
                        files)
        with-new (mapv (fn [f] (assoc f :cut (when (:new? f) (cut-new rd sha (:path f))))) with-old)
        ;; ids of the files as they are now
        with-fid (mapv (fn [f]
                         (assoc f :fid (when (:cut f)
                                         (case arm
                                           :n (cut/file-id-n (:path f))
                                           :k (or (:fid-old f) (draw))))))
                       with-new)
        ;; part ids
        k-match (when (= arm :k)
                  (match-parts (for [f with-fid :when (:fid f)]
                                 {:fid (:fid f) :new (get-in f [:cut :parts])
                                  :old (merge {} (get-in f [:old :parts]))})))
        ;; arm K: a part matched in another file's old state is moved: its
        ;; old state is under that file. Collect every old part by id.
        old-parts (into {} (mapcat #(get-in % [:old :parts]) with-fid))
        renumbered (atom 0)
        new-state (into {}
                        (mapcat
                         (fn [f]
                           (when-let [c (:cut f)]
                             (let [ps (:parts c)
                                   pids (case arm
                                          :n (cut/part-ids-n (:path f) ps)
                                          :k (mapv (fn [m] (or m (draw))) (get-in k-match [:match (:fid f)])))
                                   olds (mapv (fn [pid] (get-in old-parts [pid :part/order :value])) pids)
                                   [os re?] (orders olds)]
                               (when re? (swap! renumbered inc))
                               (into [[(:fid f) (file-values (:path f) (:blob c) (:bytes c) (count ps))]]
                                     (map (fn [pid o p] [pid (part-values (:fid f) o p)]) pids os ps))))))
                        with-fid)
        old-state (into {} (concat (keep (fn [f] (when (:fid-old f) [(:fid-old f) (get-in f [:old :file])])) with-fid)
                                   old-parts))
        commit-id (case arm :n (cut/name-uuid (str "x1|commit|" sha)) :k (draw))
        commit-facts (cond-> [{:e commit-id :k :commit/sha :v sha}
                              {:e commit-id :k :commit/subject :v (git/subject-of sha)}]
                       prev-commit-id (conj {:e commit-id :k :commit/parent :v prev-commit-id}))
        [facts counts] (diff-facts old-state new-state)
        by-e (group-by :e facts)
        groups (into [commit-facts] (vals by-e))
        acts (core/pack groups)
        t1 (line/now-ms)
        logs (core/send! ctx lane acts)
        born (count (remove old-state (keys new-state)))
        ended (count (remove new-state (keys old-state)))
        changed (count (filter (fn [e] (and (old-state e) (new-state e) (by-e e))) (keys new-state)))
        moved (count (filter (fn [e] (let [o (get-in old-state [e :part/of :value]) n (get-in new-state [e :part/of])]
                                       (and o n (not= o n))))
                             (keys new-state)))
        files-moved (count (filter #(and (= \R (first (:status %))) (= (:fid-old %) (:fid %))) with-fid))]
    {:sha sha :arm arm :commit-id commit-id
     :facts (+ (count facts) (count commit-facts)) :facts-by counts :acts (count acts)
     :accepted (count (filter #(= :accepted (line/verdict %)) logs))
     :refused (vec (keep #(when (not= :accepted (line/verdict %)) (get-in % [:answer :answer])) logs))
     :last-stamp (get-in (last logs) [:answer :answer :stamp])
     :born born :ended ended :changed changed :parts-moved moved :files-moved files-moved
     :renumbered @renumbered
     :rungs (:rungs k-match)
     :reads @reads
     :git (git/numstat parent sha scope)
     :not-text (count (filter #(and (:new? %) (nil? (:cut %))) with-fid))
     :ms {:read-and-cut (- t1 t0) :send (- (line/now-ms) t1)}}))

(defn check-tree
  "Projects the lane (reads alone) and holds it against git at `sha`."
  [ctx lanes sha dir]
  (let [p (core/project! ctx lanes dir)
        expected (git/ls-tree sha scope)
        cmp (core/compare-tree dir expected)]
    {:sha sha :same (count (:same cmp)) :differ (:differ cmp) :missing (:missing cmp) :extra (:extra cmp)
     :project-ms (:ms p) :reads (:reads p)}))

(defn checkpoints [cs]
  (let [n (count cs)]
    (set (concat [(nth cs (quot n 4)) (nth cs (quot n 2)) (nth cs (quot (* 3 n) 4)) (last cs)]))))

(defn run-arm
  "Replays every commit in one arm. `out` is called with each commit's
  counts. Gives {:lane :commits [...] :checks [...]}."
  [ctx arm cs dir out]
  (let [lane (core/lane! ctx {:marked-keys (cut/marks :pass-c)})
        _ (out {:lane (:lane lane) :arm arm})
        draw (cut/draw-k)
        rd (git/blob-reader)
        cps (checkpoints cs)]
    (try
      (loop [cs cs prev nil acc [] checks []]
        (if-let [[sha & more] (seq cs)]
          (let [r (replay-commit ctx lane arm draw rd prev sha)
                _ (out r)
                chk (when (cps sha)
                      (let [c (check-tree ctx [(:lane lane)] sha (str dir "/" arm "/" (subs sha 0 8)))]
                        (out {:check c}) c))]
            (recur more (:commit-id r) (conj acc r) (cond-> checks chk (conj (assoc chk :last-stamp (:last-stamp r))))))
          {:lane (:lane lane) :commits acc :checks checks}))
      (finally (rd :close)))))

;; ------------------------------------------------------------------ fold (tried once)

(defn fold-tree
  "The tree at an earlier commit, made from the lane's acts by stamp alone:
  every taken act up to `stamp`, its facts applied in order."
  [ctx lane stamp dir]
  (let [all (core/read-acts ctx lane 0)
        words (filterv :word all)
        acts (filterv :stamp all)
        taken (filter #(and (<= (:stamp %) stamp) (= :accepted (get-in % [:answer :verdict]))) acts)
        state (reduce (fn [m act]
                        (reduce (fn [m f] (if (contains? f :v) (assoc-in m [(:e f) (:k f)] (:v f)) (update m (:e f) dissoc (:k f))))
                                m (get-in act [:thing :facts])))
                      {} taken)
        parts-of (group-by #(get-in state [% :part/of]) (filter #(get-in state [% :part/of]) (keys state)))]
    (doseq [[fid m] state :when (:file/path m)]
      (let [f (io/file dir (:file/path m))]
        (io/make-parents f)
        (spit f (apply str (map #(get-in state [% :part/text]) (sort-by #(get-in state [% :part/order]) (parts-of fid)))) :encoding "UTF-8")))
    {:acts-read (count acts) :acts-applied (count taken) :without-thing (count (remove :thing taken))
     :last-stamp-read (:stamp (last acts)) :words words}))

;; ------------------------------------------------------------------ arm H

(defn h-id [& xs] (cut/name-uuid (apply str "x1|h|" xs)))
(def h-scope-thing (h-id "scope|src-store+test-store"))

(defn h-place-has? [ctx lanes reads e k]
  (swap! reads inc)
  (= :value (get-in (core/read-place ctx lanes e k) [:place :holds])))

(def manifest-chunk 1000)

(defn h-manifest
  "The manifest facts for a vector of part ids. Gives [id facts-to-write
  counts]: reads whether each manifest's id already holds its list."
  [ctx lanes reads pids pending]
  (let [one (fn [k ids]
              (let [mid (h-id "manifest|" (line/sha256-hex (str/join "," ids)))]
                [mid (when-not (or (@pending mid) (h-place-has? ctx lanes reads mid k))
                       (swap! pending conj mid)
                       [{:e mid :k k :v (vec ids)}])]))]
    (if (<= (line/value-bytes (vec pids)) line/max-value-bytes)
      (let [[mid fs] (one :manifest/parts pids)] [mid fs {:split 0}])
      (let [subs (mapv #(one :manifest/parts %) (partition-all manifest-chunk pids))
            [mid fs] (one :manifest/of-manifests (mapv first subs))]
        [mid (vec (concat (mapcat second subs) fs)) {:split 1}]))))

(defn replay-commit-h
  [ctx lane rd sha]
  (let [lanes [(:lane lane)]
        reads (counter)
        parent (parent-of sha)
        changes (git/changes parent sha scope)
        t0 (line/now-ms)
        ;; the present: the head place, and the tree of its commit
        _ (swap! reads inc)
        head (:place (core/read-place ctx lanes h-scope-thing :head/commit))
        head-commit (when (= :value (:holds head)) (:value head))
        _ (when head-commit (swap! reads inc))
        tree (if head-commit
               (get-in (core/read-place ctx lanes head-commit :commit/tree) [:place :value])
               {})
        pending (atom #{})
        c (atom {:parts-new 0 :parts-met-again 0 :parts-repeated-in-commit 0 :manifests-new 0 :manifests-met-again 0 :manifest-split 0})
        results (for [{:keys [status path from]} changes
                      :let [s (first status)]]
                  (if (= s \D)
                    {:drop [path]}
                    (let [cn (cut-new rd sha path)]
                      (if (nil? cn)
                        {:drop (cond-> [path] (= s \R) (conj from)) :not-text 1}
                        (let [part-facts
                              (vec (mapcat (fn [p]
                                             (let [pid (h-id "part|" (line/sha256-hex (:text p)))]
                                               (cond
                                                 (@pending pid) (do (swap! c update :parts-repeated-in-commit inc) [])
                                                 (h-place-has? ctx lanes reads pid :part/text) (do (swap! c update :parts-met-again inc) [])
                                                 :else (do (swap! pending conj pid) (swap! c update :parts-new inc)
                                                           (cond-> [{:e pid :k :part/text :v (:text p)} {:e pid :k :part/kind :v (:kind p)}]
                                                             (:name p) (conj {:e pid :k :part/name :v (:name p)}))))))
                                           (:parts cn)))
                              pids (mapv #(h-id "part|" (line/sha256-hex (:text %))) (:parts cn))
                              [mid mfs {:keys [split]}] (h-manifest ctx lanes reads pids pending)]
                          (swap! c update (if (seq mfs) :manifests-new :manifests-met-again) inc)
                          (swap! c update :manifest-split + split)
                          {:drop (if (= s \R) [from] []) :put [path mid] :facts (into part-facts mfs)})))))
        results (vec results)
        tree' (reduce (fn [t r] (cond-> (apply dissoc t (:drop r)) (:put r) (assoc (first (:put r)) (second (:put r)))))
                      tree results)
        cid (h-id "commit|" sha)
        commit-facts (cond-> [{:e cid :k :commit/sha :v sha}
                              {:e cid :k :commit/subject :v (git/subject-of sha)}
                              {:e cid :k :commit/tree :v (into {} tree')}
                              (cond-> {:e h-scope-thing :k :head/commit :v cid}
                                (= :value (:holds head)) (assoc :replaces (:fact head)))]
                       head-commit (conj {:e cid :k :commit/parent :v head-commit}))
        groups (conj (vec (keep #(seq (:facts %)) results)) commit-facts)
        acts (core/pack (map vec groups))
        t1 (line/now-ms)
        logs (core/send! ctx lane acts)]
    (merge @c
           {:sha sha :arm :h :commit-id cid
            :facts (reduce + 0 (map count acts)) :acts (count acts)
            :accepted (count (filter #(= :accepted (line/verdict %)) logs))
            :refused (vec (keep #(when (not= :accepted (line/verdict %)) (get-in % [:answer :answer])) logs))
            :last-stamp (get-in (last logs) [:answer :answer :stamp])
            :tree-bytes (line/value-bytes (into {} tree'))
            :reads @reads
            :not-text (reduce + 0 (keep :not-text results))
            :git (git/numstat parent sha scope)
            :ms {:read-and-cut (- t1 t0) :send (- (line/now-ms) t1)}})))

(defn h-tree-at
  "The tree at a commit by reads alone: the commit by `:points-at` on
  `:commit/sha`, its tree, the manifests, the parts."
  [ctx lanes sha dir]
  (let [reads (counter)
        _ (swap! reads inc)
        cid (some (fn [[[e _] p]] (when (= :value (:holds p)) e))
                  (:places (core/read-points-at ctx lanes :commit/sha sha)))
        _ (swap! reads inc)
        tree (get-in (core/read-place ctx lanes cid :commit/tree) [:place :value])
        manifest-ids (fn manifest-ids [mid]
                       (let [st (read-entity-state ctx lanes reads mid)]
                         (if-let [ps (get-in st [:manifest/parts :value])]
                           ps
                           (vec (mapcat manifest-ids (get-in st [:manifest/of-manifests :value]))))))
        written (pmap8 (fn [[path mid]]
                         (let [pids (manifest-ids mid)
                               texts (mapv (fn [pid] (swap! reads inc)
                                             (get-in (core/read-place ctx lanes pid :part/text) [:place :value]))
                                           pids)
                               f (io/file dir path)]
                           (io/make-parents f)
                           (spit f (apply str texts) :encoding "UTF-8")
                           path))
                       tree)
        cmp (core/compare-tree dir (git/ls-tree sha scope))]
    {:sha sha :commit cid :files (count tree) :reads @reads
     :same (count (:same cmp)) :differ (:differ cmp) :missing (:missing cmp) :extra (:extra cmp)}))

(defn run-h [ctx cs dir out]
  (let [lane (core/lane! ctx {:marked-keys [:commit/sha :part/name]})
        _ (out {:lane (:lane lane) :arm :h})
        rd (git/blob-reader)]
    (try
      (let [rs (mapv (fn [sha] (let [r (replay-commit-h ctx lane rd sha)] (out r) r)) cs)
            t0 (line/now-ms)
            checks (mapv (fn [sha] (let [c (h-tree-at ctx [(:lane lane)] sha (str dir "/h/" (subs sha 0 8)))] (out {:check c}) c))
                         (sort-by #(.indexOf ^java.util.List cs %) (checkpoints cs)))]
        {:lane (:lane lane) :commits rs :checks checks :check-ms (- (line/now-ms) t0)})
      (finally (rd :close)))))


;; ------------------------------------------------------------------ the matcher, again, with no store

(defn- trunc [s] (when s (if (> (count s) 4000) (str (subs s 0 4000) "…[cut at 4000 of " (count s) " characters]") s)))

(defn matcher-again
  "Arm K's matcher run once more over the commits, with nothing sent: the
  state that the lane held is kept here, in this run only, as the replay
  left it (the same code of ids, orders and matches). Gives {:records
  [...] :facts-per-commit [[sha n]]}: one record per new part of each
  commit, with its rung, and what it matched."
  [cs]
  (let [draw (cut/draw-k)
        rd (git/blob-reader)
        files (atom {})   ; fid -> {:file {k {:value}} :parts {pid {k {:value}}}}
        path->fid (atom {})
        records (transient [])
        per-commit (transient [])
        st (fn [m] (into {} (map (fn [[k v]] [k {:value v}]) m)))]
    (try
      (doseq [sha cs]
        (let [parent (parent-of sha)
              changes (sort-by :path (git/changes parent sha scope))
              fs (vec (for [{:keys [status path from]} changes
                            :let [s (first status) old-path (case s (\R) from (\A \C) nil path)]]
                        (let [fid-old (when old-path (@path->fid old-path))]
                          {:status status :path path :old-path old-path :new? (not= s \D)
                           :fid-old fid-old :old (when fid-old (@files fid-old))})))
              fs (mapv (fn [f] (assoc f :cut (when (:new? f) (cut-new rd sha (:path f))))) fs)
              fs (mapv (fn [f] (assoc f :fid (when (:cut f) (or (:fid-old f) (draw))))) fs)
              m (match-parts (for [f fs :when (:fid f)]
                               {:fid (:fid f) :new (get-in f [:cut :parts]) :old (merge {} (get-in f [:old :parts]))}))
              old-parts (into {} (mapcat #(get-in % [:old :parts]) fs))
              old-path-of (into {} (for [f fs [pid _] (get-in f [:old :parts])] [pid (:old-path f)]))
              new-state (into {} (mapcat
                                  (fn [f]
                                    (when-let [c (:cut f)]
                                      (let [ps (:parts c)
                                            pids (mapv (fn [x] (or x (draw))) (get-in m [:match (:fid f)]))
                                            [os _] (orders (mapv (fn [pid] (get-in old-parts [pid :part/order :value])) pids))]
                                        (into [[(:fid f) (file-values (:path f) (:blob c) (:bytes c) (count ps))]]
                                              (map (fn [pid o p] [pid (part-values (:fid f) o p)]) pids os ps)))))
                                  fs))
              _ (draw) ; the commit's id, drawn as the replay drew it
              old-state (into {} (concat (keep (fn [f] (when (:fid-old f) [(:fid-old f) (get-in f [:old :file])])) fs) old-parts))
              [facts _] (diff-facts old-state (into {} (map (fn [[e kv]] [e kv]) new-state)))
              unmatched (for [[pid stt] old-parts :when (not ((:claimed m) pid))]
                          {:path (old-path-of pid) :kind (get-in stt [:part/kind :value]) :name (get-in stt [:part/name :value])
                           :text (trunc (get-in stt [:part/text :value]))})]
          (conj! per-commit [sha (+ (count facts) (if (= sha (first cs)) 2 3))
                             (frequencies (map :k (filter #(and (contains? % :replaces) (contains? % :v)) facts)))
                             (frequencies (for [f fs :when (:fid f) [i _] (map-indexed vector (get-in f [:cut :parts]))
                                                :let [pid (get-in m [:match (:fid f) i]) o (when pid (old-parts pid))]
                                                :when (and o (= (get-in o [:part/text :value]) (:text (get-in f [:cut :parts i]))))]
                                            [(get-in m [:rung-of [(:fid f) i]]) (get-in o [:part/kind :value]) (= (old-path-of pid) (:path f))]))])
          (doseq [f fs :when (:fid f) [i p] (map-indexed vector (get-in f [:cut :parts]))]
            (let [rung (get-in m [:rung-of [(:fid f) i]])
                  pid (get-in m [:match (:fid f) i])
                  o (when pid (old-parts pid))]
              (conj! records
                     (cond-> {:commit sha :rung rung
                              :after {:path (:path f) :kind (:kind p) :name (:name p) :text (trunc (:text p))}}
                       o (assoc :before {:path (old-path-of pid) :kind (get-in o [:part/kind :value]) :name (get-in o [:part/name :value])
                                         :text (trunc (get-in o [:part/text :value]))})
                       (= rung :new) (assoc :removed-unmatched-in-commit (vec (take 30 unmatched))
                                            :removed-unmatched-count (count unmatched))))))
          ;; the lane now holds new-state for these entities
          (doseq [f fs]
            (when (:fid-old f) (swap! files dissoc (:fid-old f)) (swap! path->fid dissoc (:old-path f))))
          (doseq [f fs :when (:fid f)]
            (swap! files assoc (:fid f) {:file (st (new-state (:fid f)))
                                         :parts (into {} (for [[e kv] new-state :when (= (:fid f) (:part/of kv))] [e (st kv)]))})
            (swap! path->fid assoc (:path f) (:fid f)))
          ;; a part taken by another file leaves its old file's parts
          (let [moved (set (for [[e kv] new-state :when (:part/of kv)] e))]
            (swap! files (fn [fsm] (into {} (map (fn [[fid v]] [fid (update v :parts (fn [ps] (into {} (remove (fn [[pid _]] (and (moved pid) (not= fid (get-in new-state [pid :part/of])))) ps))))]) fsm)))))))
      {:records (persistent! records) :facts-per-commit (persistent! per-commit)}
      (finally (rd :close)))))

(defn sample
  "Up to 50 records of each rung, drawn with java.util.Random seed 20261205,
  then shuffled together. Gives [rows rungs]."
  [records]
  (let [r (java.util.Random. 20261205)
        picked (vec (mapcat (fn [rung]
                              (let [xs (java.util.ArrayList. ^java.util.Collection (filterv #(= rung (:rung %)) records))]
                                (java.util.Collections/shuffle xs r)
                                (take 50 xs)))
                            [:kind-and-name :equal-text :near-equal-text :new]))
        al (java.util.ArrayList. ^java.util.Collection picked)]
    (java.util.Collections/shuffle al r)
    (let [rows (vec al)]
      [(vec (map-indexed (fn [i x] (assoc (dissoc x :rung) :row i)) rows))
       (vec (map-indexed (fn [i x] [i (:rung x)]) rows))])))
