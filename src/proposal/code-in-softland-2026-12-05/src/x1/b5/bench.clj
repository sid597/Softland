(ns x1.b5.bench
  "Builder 5's bench: one command line (`bin/x1s`) by which an agent reads
  Softland's code from the store, changes it there as acts in a lane of its
  task, and brings a tree out. An instrument of experiment x1, not a design
  for Softland's tools.

  Lanes (made once by `setup`, under the bench's own sign-in): `base` holds
  \"kept\" at the subject commit (cut B, arm K); `edges` builds on it and
  holds cut C; `t0`..`t3` each build on `base`. Each task has a run of its
  own, lent its lane, `base` and `edges`. Reads go through [task base];
  `uses`/`used-by` through [edges base].

  No cache: every call reads the store. The state file holds only the ids
  of the lanes, the runs' sessions and their permissions."
  (:require [clojure.edn :as edn]
            [clojure.walk]
            [clojure.pprint]
            [clojure.java.io :as io]
            [clojure.string :as str]
            [softland.command.client :as client]
            [softland.store.door.text :as text]
            [x1.core :as core]
            [x1.cut :as cut]
            [x1.cutc :as cutc]
            [x1.git :as git]
            [x1.line :as line])
  (:import [java.util UUID]))

(def scratch "/tmp/claude-0/s/224808294213/scratchpad")
(def url (or (System/getenv "X1S_URL") "http://localhost:8900"))
(def home (or (System/getenv "X1S_HOME") (str scratch "/b5/home")))
(def state-file (io/file home "x1s-state.edn"))
(def log-file (io/file (or (System/getenv "X1S_LOG") (str scratch "/trial/s/bench-log.edn"))))
(def agent-name "bench")

(def tasks ["t0" "t1" "t2" "t3"])

;; ------------------------------------------------------------------ counting

(def ^:dynamic *count* nil)

(defn- value-text-bytes [places]
  (reduce + 0 (for [p places
                    :let [a (if (or (map-entry? p) (vector? p)) (second p) p)]
                    :when (and (map? a) (= :value (:holds a)))]
                (line/value-bytes (:value a)))))

(defn- counted-read!
  [orig]
  (fn [run lanes asks]
    (let [got (orig run lanes asks)
          ps (:places got)
          ps (cond (map? ps) (seq ps) :else ps)]
      (when *count*
        (swap! *count* (fn [c] (-> c
                                   (update :reads inc)
                                   (update :places + (count ps))
                                   (update :read-bytes + (value-text-bytes ps))
                                   (update :read-kinds update (first asks) (fnil inc 0))))))
      got)))

;; ------------------------------------------------------------------ the line

(defn- state [] (when (.isFile state-file) (edn/read-string (slurp state-file))))

(defn- reconnect-run
  "The run of a task, on its own session again: the runtime keeps a session
  open when its connection closes (`client/close!`)."
  [line {:keys [session who]}]
  (let [conn (client/connect {:url (:url line) :credential (:credential line) :session session})
        _ (when (:could-not conn) (throw (ex-info "could not connect the task's run" conn)))
        hello (client/hello conn)]
    {:conn conn :hello hello :session session :who who}))

(defn ctx-of
  "{:ctx :st :task :lanes {:task :base :edges} :lane-maps}"
  [task]
  (let [st (or (state) (throw (ex-info "no bench state: run `setup` first" {:file (str state-file)})))
        _ (when-not (get-in st [:runs task]) (throw (ex-info (str "no task lane " task) {:tasks (keys (:runs st))})))
        l (line/open-line url home agent-name)
        r (reconnect-run l (get-in st [:runs task]))
        perms (get-in st [:runs task :permissions])]
    {:ctx {:line l :run r}
     :st st :task task
     :lanes {:task (get-in st [:lanes task :lane]) :base (get-in st [:lanes "base" :lane]) :edges (get-in st [:lanes "edges" :lane])}
     :task-lane (assoc (get-in st [:lanes task]) :permission (get perms task))}))

;; ------------------------------------------------------------------ setup

(defn setup!
  "Makes base (import of kept, cut B), edges (cut C, by builder 1's
  `x1.cutc` join of builder 2's edges file), t0..t3, a run for each task
  lent its lane, base and edges. Writes the state file."
  []
  (when (state) (throw (ex-info "the bench is set up already" {:file (str state-file)})))
  (let [ctx (core/open! {:url url :home home :agent agent-name :model "x1s-setup"})
        t0 (line/now-ms)
        base (core/lane! ctx {:marked-keys (cut/marks :b)})
        imp (core/import! ctx {:scope :kept :cut :b :lane base})
        t1 (line/now-ms)
        idx (cutc/part-index imp)
        file-ids (into {} (map (fn [{:keys [file]} {fid :file}] [(:path file) fid]) (:files imp) (:ids imp)))
        edges (cutc/read-edges)
        joined (mapv #(cutc/join-edge idx file-ids %) edges)
        ok (filterv #(and (:from %) (:to %)) joined)
        distinct-ok (vals (group-by (juxt :from :as :to) ok))
        facts (mapv (fn [[j]] (let [e (cutc/edge-id j)]
                                [{:e e :k :ref/from :v (:from j)} {:e e :k :ref/to :v (:to j)} {:e e :k :ref/as :v (:as j)}]))
                    distinct-ok)
        elane (core/lane! ctx {:builds-on [(:lane base)] :marked-keys (cut/marks :c)})
        elogs (core/send! ctx elane (core/pack facts))
        t2 (line/now-ms)
        task-lanes (into {} (for [t tasks] [t (core/lane! ctx {:builds-on [(:lane base)] :marked-keys (cut/marks :b)})]))
        runs (into {} (for [t tasks]
                        (let [c2 (core/another-run! ctx (str "x1s-" t))
                              perms (into {} (for [[nm lm] (concat [["base" base] ["edges" elane]] [[t (task-lanes t)]])]
                                               [nm (:permission (core/lend! c2 lm))]))]
                          [t {:session (:session (:run c2)) :who (:who (:run c2)) :permissions perms}])))
        strip (fn [lm] (select-keys lm [:lane :made :opts]))
        st {:url url :made-at (str (java.time.Instant/now))
            :lanes (merge {"base" (strip base) "edges" (strip elane)} (update-vals task-lanes strip))
            :runs runs
            :import {:files (count (:files imp)) :acts-sent (:acts-sent imp)
                     :answers (frequencies (map (juxt line/verdict line/reason) (:logs imp)))
                     :facts (reduce + 0 (map :facts (:logs imp))) :ms (- t1 t0)}
            :edges {:in-file (count edges) :joined (count ok) :things (count distinct-ok)
                    :not-joined (- (count joined) (count ok))
                    :acts (count elogs) :answers (frequencies (map (juxt line/verdict line/reason) elogs))
                    :facts (reduce + 0 (map :facts elogs)) :ms (- t2 t1)}}]
    (io/make-parents state-file)
    (spit state-file (pr-str st))
    (dissoc st :runs)))

;; ------------------------------------------------------------------ reads

(defn- value-at [places e k]
  (let [p (get places [e k])] (when (= :value (:holds p)) (:value p))))

(defn- entity [b lanes e]
  (:places (core/read-entity (:ctx b) lanes e)))

(defn- read-lanes-of [b] [(get-in b [:lanes :task]) (get-in b [:lanes :base])])
(defn- edge-lanes-of [b] [(get-in b [:lanes :edges]) (get-in b [:lanes :base])])

(defn- text-bytes [s] (if s (text/utf8-count s) 0))

(defn- newlines [^String s] (count (filter #(= \newline %) (or s ""))))

(defn- with-rows [ps]
  (loop [ps ps row 1 out []]
    (if-let [[p & more] (seq ps)]
      (recur more (+ row (newlines (:text p))) (conj out (assoc p :row row)))
      out)))

(defn- file-id! [b path]
  (or (core/file-id (:ctx b) (read-lanes-of b) path)
      (throw (ex-info (str "no file at " path " in the task's lane or base") {}))))

(defn- file-parts [b fid] (with-rows (core/file-parts (:ctx b) (read-lanes-of b) fid)))

(defn- whole
  "Every thing of [task base], as {e {k v}}: one read per range of ids."
  [b]
  (let [got (core/read-lanes (:ctx b) (read-lanes-of b))]
    {:es (core/entities (:places got)) :reads (:reads got) :words (:words got)}))

(defn- files-of [es]
  (let [paths (into {} (keep (fn [[e m]] (when (:file/path m) [e (:file/path m)])) es))
        parts (group-by #(get-in es [% :part/of]) (filter #(get-in es [% :part/of]) (keys es)))]
    (into (sorted-map)
          (for [[fid path] paths]
            [path {:id fid :parts (->> (parts fid)
                                       (map (fn [pid] (assoc (es pid) :id pid)))
                                       (sort-by :part/order)
                                       (map (fn [m] {:id (:id m) :kind (:part/kind m) :name (:part/name m) :text (:part/text m) :order (:part/order m)}))
                                       with-rows)}]))))

(defn files-call [b prefix]
  (let [{:keys [es reads]} (whole b)
        fs (files-of es)
        shown (filter #(str/starts-with? (key %) (or prefix "")) fs)]
    (println (str ";; read the whole of the task's lane and base (" reads " range reads): the store has no read of paths by prefix"))
    (doseq [[path {:keys [parts]}] shown]
      (println (format "%-70s %4d parts %8d bytes" path (count parts) (reduce + 0 (map (comp text-bytes :text) parts)))))
    (println (str ";; " (count shown) " files"))))

(defn- one-line [s] (let [s (str/replace (or s "") #"\s+" " ")] (if (> (count s) 70) (str (subs s 0 70) "...") s)))

(defn parts-call [b path]
  (let [fid (file-id! b path)
        ps (file-parts b fid)]
    (println (str ";; " path ", file " fid ", " (count ps) " parts, in order"))
    (println ";; n  row   kind          bytes  id                                    name")
    (doseq [[i p] (map-indexed vector ps)]
      (if (= :gap (:kind p))
        (println (format "%3d %4d   gap          %5d  %s  %s" (inc i) (:row p) (text-bytes (:text p)) (:id p)
                         (str "(" (newlines (:text p)) " newlines" (when (re-find #";" (or (:text p) "")) ", with a comment") ")")))
        (println (format "%3d %4d   %-12s %5d  %s  %s" (inc i) (:row p) (some-> (:kind p) name) (text-bytes (:text p)) (:id p) (or (:name p) "")))))))

(defn- parse-uuid* [s] (try (UUID/fromString s) (catch Exception _ nil)))

(defn- part-by-name
  "The parts named `nm` in the file `fid`, through the lanes (default
  [task base]), current name."
  [b fid nm & [lanes]]
  (let [lanes (or lanes (read-lanes-of b))
        cands (map first (keys (:places (core/read-points-at (:ctx b) lanes :part/name nm))))]
    (->> cands
         (keep (fn [pid] (let [ps (entity b lanes pid)]
                           (when (and (= fid (value-at ps pid :part/of)) (= nm (value-at ps pid :part/name)))
                             {:id pid :order (value-at ps pid :part/order) :text (value-at ps pid :part/text)}))))
         (sort-by :order)
         vec)))

(defn- print-text
  "A part's text as it is, and a newline after it when it ends without one
  (a form's part ends at its last bracket: the gap after it holds the
  newline). `set-part` leaves one last newline of its file out again."
  [t]
  (print t)
  (when-not (str/ends-with? t "\n") (println)))

(defn part-call [b args]
  (let [[a nm n] args]
    (if-let [pid (and (nil? nm) (parse-uuid* a))]
      (let [ps (entity b (read-lanes-of b) pid)]
        (if-let [t (value-at ps pid :part/text)]
          (print-text t)
          (println (str ";; no part " pid " (or it was dropped)"))))
      (let [fid (file-id! b a)
            found (part-by-name b fid nm)
            i (if n (dec (Long/parseLong n)) 0)]
        (cond
          (empty? found) (println (str ";; no part named " (pr-str nm) " in " a))
          (>= i (count found)) (println (str ";; only " (count found) " parts named " (pr-str nm)))
          :else (do (when (> (count found) 1)
                      (println (str ";; " (count found) " parts have this name; this is number " (inc i))))
                    (print-text (:text (nth found i)))))))
    (flush)))

(defn- describe
  "path#name (kind) of a part id, through `lanes`."
  [b lanes pid]
  (let [ps (entity b lanes pid)
        fid (value-at ps pid :part/of)
        path (if fid (value-at (entity b lanes fid) fid :file/path) (value-at ps pid :file/path))]
    {:path path :name (or (value-at ps pid :part/name) (when-not fid "(top level of the file)"))
     :kind (value-at ps pid :part/kind) :id pid}))

(defn named-call [b nm]
  (let [lanes (read-lanes-of b)
        cands (map first (keys (:places (core/read-points-at (:ctx b) lanes :part/name nm))))
        found (for [pid cands :let [d (describe b lanes pid)] :when (= nm (:name d))] d)]
    (println (str ";; parts named " (pr-str nm) ": " (count found)))
    (doseq [d (sort-by :path found)]
      (println (format "%-66s %-10s %s" (:path d) (some-> (:kind d) name) (:id d))))))

(def edge-note ";; from the edges of the base at the subject commit (cut C): nothing makes them again when a part changes")

(defn- def-part
  "The part of `ns/name` in the base: the ns part names its file."
  [b qualified]
  (let [i (str/index-of qualified "/")
        _ (when-not i (throw (ex-info "give <ns>/<name>" {})))
        ns-name (subs qualified 0 i) nm (subs qualified (inc i))
        lanes [(get-in b [:lanes :base])]
        ns-parts (for [pid (map first (keys (:places (core/read-points-at (:ctx b) lanes :part/name ns-name))))
                       :let [ps (entity b lanes pid)] :when (= :ns (value-at ps pid :part/kind))]
                   (value-at ps pid :part/of))
        fid (first ns-parts)]
    (when-not fid (throw (ex-info (str "no namespace " ns-name " in base") {})))
    (let [found (part-by-name b fid nm lanes)]
      (when (empty? found) (throw (ex-info (str "no definition " nm " in " ns-name " in base") {})))
      (:id (first found)))))

(defn- edges-of [b k pid]
  (let [lanes (edge-lanes-of b)]
    (for [e (map first (keys (:places (core/read-points-at (:ctx b) lanes k pid))))
          :let [ps (entity b lanes e)]]
      {:from (value-at ps e :ref/from) :to (value-at ps e :ref/to) :as (value-at ps e :ref/as)})))

(defn uses-call [b qualified]
  (let [pid (def-part b qualified)
        es (filter #(= :uses (:as %)) (edges-of b :ref/from pid))
        inside (filter (comp uuid? :to) es)
        outside (remove (comp uuid? :to) es)]
    (println edge-note)
    (println (str ";; " qualified " uses " (count inside) " definitions inside \"kept\""))
    (doseq [d (sort-by (juxt :path :name) (map #(describe b (edge-lanes-of b) (:to %)) inside))]
      (println (format "%-66s %-10s %s  %s" (:path d) (some-> (:kind d) name) (:name d) (:id d))))
    (println (str ";; and " (count outside) " outside \"kept\": " (str/join " " (sort (map :to outside)))))))

(defn used-by-call [b qualified]
  (let [pid (def-part b qualified)
        es (filter #(= :uses (:as %)) (edges-of b :ref/to pid))]
    (println edge-note)
    (println (str ";; " (count es) " definitions use " qualified))
    (doseq [d (sort-by (juxt :path :name) (map #(describe b (edge-lanes-of b) (:from %)) es))]
      (println (format "%-66s %-10s %s  %s" (:path d) (some-> (:kind d) name) (:name d) (:id d))))))

(defn scan-call [b regex prefix]
  (let [re (re-pattern regex)
        {:keys [es reads]} (whole b)
        fs (files-of es)
        read-bytes (reduce + 0 (for [[_ m] es] (text-bytes (:part/text m))))
        hits (for [[path {:keys [parts]}] fs :when (str/starts-with? path (or prefix ""))
                   p parts :when (and (:text p) (re-find re (:text p)))]
               [path p])]
    (println (str ";; the store has no read that finds by text: this read the whole of the task's lane and base ("
                  reads " range reads, " read-bytes " bytes of part text) and filtered here"))
    (doseq [[path p] hits]
      (println (str path "  " (some-> (:kind p) name) " " (or (:name p) "") "  " (:id p)))
      (doseq [[i l] (map-indexed vector (str/split-lines (:text p))) :when (re-find re l)]
        (println (format "  %5d: %s" (+ (:row p) i) l))))
    (println (str ";; " (count hits) " parts match"))))

;; ------------------------------------------------------------------ writes

(defn- send-facts! [b facts]
  (let [logs (core/send! (:ctx b) (:task-lane b) (core/pack [facts]))]
    (when *count*
      (swap! *count* (fn [c] (-> c (update :wrote-facts + (reduce + 0 (map :facts logs)))
                                 (update :wrote-bytes + (reduce + 0 (map :bytes logs)))
                                 (update :answers into (map (fn [l] [(line/verdict l) (line/reason l)]) logs))))))
    (doseq [l logs]
      (println (str ";; act of " (:facts l) " facts: " (name (or (line/verdict l) :no-answer))
                    (when (line/reason l) (str " " (line/reason l)))
                    (when-let [s (get-in l [:answer :answer :stamp])] (str ", stamp " s)))))
    logs))

(defn- task-fact
  "A fact at [e k] in the task's lane: names the fact it replaces when the
  task's lane holds the current one; else it covers the base's."
  [b e k v?]
  (let [p (:place (core/read-place (:ctx b) [(get-in b [:lanes :task])] e k))
        own (when (and (= (get-in b [:lanes :task]) (:lane p)) (:fact p)) (:fact p))]
    (cond-> {:e e :k k}
      (not= v? ::retract) (assoc :v v?)
      own (assoc :replaces own))))

(defn- clojure-file? [path] (= :clojure (cut/kind-of-file (or path ""))))

(defn- cut-text [path text]
  (if (clojure-file? path)
    (or ((cut/clojure-cutter) text) [{:kind :form :name nil :text text}])
    [{:kind :lines :name nil :text text}]))

(defn set-part-call [b id file]
  (let [pid (or (parse-uuid* id) (throw (ex-info "give a part's id" {})))
        lanes (read-lanes-of b)
        ps (entity b lanes pid)
        fid (or (value-at ps pid :part/of) (throw (ex-info (str "no part " pid) {})))
        path (value-at (entity b lanes fid) fid :file/path)
        kind (value-at ps pid :part/kind)
        raw (slurp file :encoding "UTF-8")
        text (if (and (not= :gap kind) (str/ends-with? raw "\n")) (subs raw 0 (dec (count raw))) raw)
        cut (when (not= :gap kind) (cut-text path text))
        forms (remove #(= :gap (:kind %)) cut)
        [nk nn] (when (= 1 (count cut)) [(:kind (first cut)) (:name (first cut))])
        old-name (value-at ps pid :part/name)
        facts (cond-> [(task-fact b pid :part/text text)]
                (and nk (not= nk kind)) (conj (task-fact b pid :part/kind nk))
                (and nk (not= nn old-name)) (conj (task-fact b pid :part/name (if nn nn ::retract))))]
    (when (not= raw text) (println ";; the file's last newline is left out: the blank after a form is the gap's"))
    (when (and (not= :gap kind) (not= 1 (count cut)))
      (println (str ";; the text cuts into " (count cut) " parts (" (count forms) " forms): it stays one part, kind and name as they were")))
    (when (and nk (not= [nk nn] [kind old-name]))
      (println (str ";; kind and name from the cutter: " (name nk) " " (or nn "(none)") ", were " (some-> kind name) " " (or old-name "(none)"))))
    (send-facts! b facts)))

(defn add-part-call [b path after-id file]
  (let [aid (or (parse-uuid* after-id) (throw (ex-info "give the id of the part to add after" {})))
        fid (file-id! b path)
        ps (file-parts b fid)
        i (or (first (keep-indexed (fn [i p] (when (= aid (:id p)) i)) ps))
              (throw (ex-info (str "no part " aid " in " path) {})))
        after (nth ps i)
        lo (:order after)
        hi (if-let [nx (get ps (inc i))] (:order nx) (+ lo 4096))
        content (-> (slurp file :encoding "UTF-8") (str/replace #"^\s+" "") (str/replace #"\s+$" ""))
        cut (cut-text path content)
        new (if (= :gap (:kind after))
              (conj (vec cut) {:kind :gap :name nil :text "\n\n"})
              (into [{:kind :gap :name nil :text "\n\n"}] cut))
        step (quot (- hi lo) (inc (count new)))]
    (when (< step 1)
      (throw (ex-info (str "no room between orders " lo " and " hi " for " (count new) " parts") {})))
    (let [ids (repeatedly (count new) #(UUID/randomUUID))
          facts (vec (mapcat (fn [j pid p] (cut/part-facts fid pid (+ lo (* (inc j) step)) p)) (range) ids new))]
      (doseq [[pid p] (map vector ids new)]
        (println (str ";; new part " pid " " (name (:kind p)) " " (or (:name p) ""))))
      (send-facts! b facts))))

(defn drop-part-call [b id]
  (let [pid (or (parse-uuid* id) (throw (ex-info "give a part's id" {})))
        ps (entity b (read-lanes-of b) pid)
        ks (for [[[e k] p] ps :when (and (= e pid) (= :value (:holds p)))] k)]
    (when (empty? ks) (throw (ex-info (str "no part " pid " (or it is dropped already)") {})))
    (println (str ";; retracts " (count ks) " places of the part in the task's lane; the gaps on each side stay"))
    (send-facts! b (mapv #(task-fact b pid % ::retract) (sort ks)))))

(defn out-call [b dir]
  (let [got (core/project! (:ctx b) (read-lanes-of b) dir)]
    (println (str ";; " (count (:made got)) " files made in " dir " from " (:reads got) " range reads of the task's lane and base"))
    (doseq [nm (:not-made got)] (println (str ";; not made: " (pr-str nm))))
    (when (seq (:words got)) (println (str ";; the read path said: " (pr-str (:words got)))))))

;; ------------------------------------------------------------------ main

(def usage
  "x1s <call> ...   (the task's lane from X1S_TASK, e.g. X1S_TASK=t1)
  files [prefix]                      paths under a prefix, parts and bytes
  parts <path>                        the parts of one file, in order
  part <id> | part <path> <name> [n]  the text of one part
  named <name>                        the parts with this name, in every file
  uses <ns>/<name>                    what it uses inside \"kept\" (edges of the subject commit)
  used-by <ns>/<name>                 what uses it (edges of the subject commit)
  scan <regex> [prefix]               parts whose text matches (reads the whole lane)
  set-part <id> <file>                the part's text becomes the file's content
  add-part <path> after <id> <file>   new parts after that one (cut from the file)
  drop-part <id>                      the part is taken out in the task's lane
  out <dir>                           the tree through the task's lane then base
  check <dir>                         the store's four pure proofs in that folder")

(defn- at-cwd
  "A path as the caller gave it, against the folder the caller ran from."
  [p]
  (let [f (io/file p)]
    (if (or (.isAbsolute f) (nil? (System/getenv "X1S_CWD"))) p (str (io/file (System/getenv "X1S_CWD") p)))))

(defn- append-log! [m]
  (io/make-parents log-file)
  (locking log-file (spit log-file (str (pr-str m) "\n") :append true)))

(defn -main [& [call & args]]
  (case call
    "setup" (do (prn (setup!)) (shutdown-agents) (System/exit 0))
    "bench-compare" (let [r (core/compare! (at-cwd (first args)) git/subject :kept)]
                      (prn (update-vals r count))
                      (when (seq (concat (:differ r) (:missing r) (:extra r))) (prn (dissoc r :same)))
                      (shutdown-agents) (System/exit 0))
    "bench-acts"
    ;; the acts of a task's lane, each fact without its value: to see what
    ;; the bench wrote (`:replaces` among them)
    (let [b (ctx-of (System/getenv "X1S_TASK"))]
      (doseq [a (core/read-acts (:ctx b) (get-in b [:lanes :task]) 0)]
        (prn (clojure.walk/postwalk (fn [x] (if (and (string? x) (> (count x) 60)) (str (subs x 0 60) "...") x)) a)))
      (shutdown-agents) (System/exit 0))
    "bench-keep"
    ;; addition 3: each lane's acts as files under runs/log/5/: the task
    ;; lanes whole, the bulk lanes as one line per act
    (let [out-dir (io/file (at-cwd (first args)))
          st (state)
          gz-bytes (fn [lines] (let [bo (java.io.ByteArrayOutputStream.)]
                                 (with-open [w (io/writer (java.util.zip.GZIPOutputStream. bo) :encoding "UTF-8")]
                                   (doseq [l lines] (.write w (str l "\n"))))
                                 (.toByteArray bo)))
          write! (fn [base-name lines]
                   (loop [k 1]
                     (let [chunks (if (= k 1) [lines] (partition-all (long (Math/ceil (/ (count lines) (double k)))) lines))
                           blobs (mapv gz-bytes chunks)]
                       (if (and (some #(> (alength ^bytes %) (* 1900 1024)) blobs) (< k 64))
                         (recur (inc k))
                         (vec (for [[i b] (map-indexed vector blobs)
                                    :let [f (io/file out-dir (if (= 1 (count blobs)) base-name
                                                                 (str/replace base-name #"\.edn\.gz$" (str "." (inc i) ".edn.gz"))))]]
                                (do (io/make-parents f)
                                    (with-open [o (io/output-stream f)] (.write o ^bytes b))
                                    {:file (.getName f) :bytes (alength ^bytes b)})))))))
          summary
          (vec
           (for [[nm whole? reader] [["base" false "t0"] ["edges" false "t0"] ["t0" false "t0"]
                                     ["t1" true "t1"] ["t2" true "t2"] ["t3" true "t3"]]]
             (let [b (ctx-of reader)
                   lane (get-in st [:lanes nm :lane])
                   got (core/read-acts (:ctx b) lane 0)
                   words (filterv :word got)
                   acts (remove :word got)
                   verdict #(get-in % [:answer :verdict])
                   lines (if whole?
                           (map pr-str acts)
                           (map #(pr-str {:stamp (:stamp %) :act-id (:act-id %) :answer (:answer %)
                                          :facts (count (get-in % [:thing :facts]))})
                                acts))
                   files (write! (str nm (if whole? ".acts.edn.gz" ".acts-index.edn.gz")) lines)]
               {:name nm :lane lane :builds-on (get-in st [:lanes nm :opts :builds-on])
                :marks (get-in st [:lanes nm :opts :marked-keys])
                :acts (count acts) :verdicts (frequencies (map verdict acts))
                :reasons (frequencies (keep #(get-in % [:answer :reason]) acts))
                :who (frequencies (map #(get-in % [:thing :who]) acts))
                :suspect (count (filter #(re-find #"(?i)credential|token|secret|password" %) lines))
                :words words :files files})))]
      (spit (io/file out-dir "summary.edn") (with-out-str (clojure.pprint/pprint summary)))
      (clojure.pprint/pprint summary)
      (shutdown-agents) (System/exit 0))
    "bench-signin-home"
    ;; a SOFTLAND_HOME signed in as an agent of the first person, for the
    ;; check of task 2: the command line's own file, `sign-in.edn`
    (let [dir (at-cwd (first args))
          her ((requiring-resolve 'softland.runtime.drive/sign-in) url {:sub "1001" :email "first@example.com" :name "First Person"})
          got ((requiring-resolve 'softland.runtime.drive/program) url "the agent \"checker\" of the trial"
               (fn [code] ((requiring-resolve 'softland.runtime.drive/yes) url (:cookie her) code {:agent "checker" :see true :write true})))
          f (io/file dir "sign-in.edn")]
      (when-not (:credential got) (throw (ex-info "not signed in" got)))
      (io/make-parents f)
      (spit f (str ((requiring-resolve 'softland.wire.frame/write) {:url url :credential (:credential got)}) "\n"))
      (println (str "signed in: " f))
      (shutdown-agents) (System/exit 0))
    nil)
  (do
    (let [task (System/getenv "X1S_TASK")
          t0 (line/now-ms)
          counts (atom {:reads 0 :places 0 :read-bytes 0 :read-kinds {} :wrote-facts 0 :wrote-bytes 0 :answers []})
          orig line/read!
          result (atom :ok)]
      (try
        (when-not (and task (some #{task} tasks)) (throw (ex-info (str "set X1S_TASK to one of " (str/join " " tasks)) {})))
        (when-not call (throw (ex-info usage {})))
        (binding [*count* counts]
          (with-redefs [line/read! (counted-read! orig)]
            (let [b (ctx-of task)]
              (case call
                "files" (files-call b (first args))
                "parts" (parts-call b (first args))
                "part" (part-call b args)
                "named" (named-call b (str/join " " args))
                "uses" (uses-call b (str/join " " args))
                "used-by" (used-by-call b (str/join " " args))
                "scan" (scan-call b (first args) (second args))
                "set-part" (set-part-call b (first args) (at-cwd (second args)))
                "add-part" (let [[path w id file] args]
                             (when (not= "after" w) (throw (ex-info "add-part <path> after <id> <file>" {})))
                             (add-part-call b path id (at-cwd file)))
                "drop-part" (drop-part-call b (first args))
                "out" (out-call b (at-cwd (first args)))
                (throw (ex-info (str "no call " call "\n" usage) {}))))))
        (catch clojure.lang.ExceptionInfo e
          (reset! result {:error (ex-message e)})
          (binding [*out* *err*] (println (str "x1s: " (ex-message e)))))
        (catch Throwable e
          (reset! result {:error (str e)})
          (binding [*out* *err*] (println (str "x1s: " e)))))
      (flush)
      (append-log! (merge {:time (str (java.time.Instant/now)) :task task :call call :args (vec args)}
                          (dissoc @counts :answers)
                          {:answers (frequencies (:answers @counts))
                           :result @result :ms (- (line/now-ms) t0)}))
      (shutdown-agents)
      (System/exit (if (= :ok @result) 0 1)))))
