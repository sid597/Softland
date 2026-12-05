(ns x1.core
  "The program's core, as builder 2 calls it. See src/CORE-READY.md.

    open!      the line as the agent, a run of its own
    lane!      a lane (builds-on, marked keys), lent to the run
    import!    a scope at a commit into a lane, under cut A or B
    send!      facts as the run into a lane, as acts within the limits
    read-*     one entity, one place, what points at a thing, whole lanes
    project!   a tree out of the store through a list of lanes, from reads
    compare    a folder against git's tree at a commit"
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.text :as text]
            [softland.wire.frame :as frame]
            [x1.cut :as cut]
            [x1.git :as git]
            [x1.line :as line])
  (:import [java.io File]
           [java.util UUID]))

;; ------------------------------------------------------------------ the line

(defn open!
  "Signs in (or reuses the kept credential in `home`), opens the agent's
  line and a run of its own. Gives a ctx {:line :run}."
  [{:keys [url home agent model] :or {agent "experimenter" model "x1"}}]
  (let [l (line/open-line url home agent)
        r (line/open-run! l model)]
    {:line l :run r}))

(defn lane!
  "Makes a lane for the run: {:builds-on [lanes] :marked-keys [keys]}.
  Gives {:lane :permission ...}: pass it to `send!`."
  [ctx opts]
  (line/lane-for-run! (:line ctx) (:run ctx) opts))

(defn send!
  "Sends acts (fact vectors) as the run. Facts may carry :replaces. Gives
  the log lines, one per act, each with its answer whole."
  ([ctx lane acts] (send! ctx lane acts {}))
  ([ctx lane acts opts] (line/send-facts! (:run ctx) lane acts opts)))

(defn pack
  "Groups of facts into acts within the store's limits."
  [groups]
  (line/pack groups {}))

;; ------------------------------------------------------------------ reads

(defn read-entity [ctx lanes e] (line/entity (:run ctx) lanes e))
(defn read-place [ctx lanes e k] (line/place (:run ctx) lanes e k))
(defn read-points-at [ctx lanes k v] (line/points-at (:run ctx) lanes k v))
(defn read-lanes
  "Every place of the lanes (nearest first), by ranges."
  [ctx lanes]
  (line/whole-lanes (:run ctx) lanes))
(defn read-acts [ctx lane from] (line/acts-of (:run ctx) lane from))

(defn entities
  "Places as a read gives them, into {e {k value}}; a place that holds no
  value (a retract) is left out."
  [places]
  (reduce (fn [m p]
            (let [[[e k] a] (if (map-entry? p) [(key p) (val p)] p)]
              (if (= :value (:holds a)) (assoc-in m [e k] (:value a)) m)))
          {} places))

;; ------------------------------------------------------------------ import

(defn- over-limit-act?
  [facts]
  (and (= 1 (count facts)) (line/over-limit? (first facts))))

(defn cut-files
  "Cuts the files under `cut` (:a or :b). Gives for each file
  {:file f :parts [...] :cut-info}."
  [files cut]
  (mapv (fn [f]
          (if (or (= cut :a) (nil? (:text f)))
            {:file f}
            (let [c (cut/parts (:path f) (:text f))]
              {:file f :parts (:parts c) :cut-info (dissoc c :parts)})))
        files))

(defn ids-for
  "Ids for cut files: :k (arm K, drawn over the scope in path order) or
  :n (arm N)."
  [cut-files arm]
  (case arm
    :k (let [m (cut/arm-k-ids (map (fn [{:keys [file parts]}] [(:path file) (count parts)]) cut-files))]
         (mapv (fn [{:keys [file]}] (m (:path file))) cut-files))
    :n (mapv (fn [{:keys [file parts]}]
               {:file (cut/file-id-n (:path file)) :parts (cut/part-ids-n (:path file) (or parts []))})
             cut-files)))

(defn facts-for
  "Groups of facts for the cut files with their ids."
  [cut cut-files ids]
  (vec (mapcat (fn [{:keys [file parts]} {fid :file pids :parts}]
                 (if (= cut :a)
                   [(cut/file-facts-a fid file)]
                   (cut/file-facts-b fid pids file parts)))
               cut-files ids)))

(defn- clojure-path? [p] (= :clojure (cut/kind-of-file p)))

(defn import!
  "Brings a scope at a commit into a lane under a cut. opts: :commit :scope
  (:all :text :kept or paths) :cut (:a :b) :arm (:k :n) :lane (one made
  already, else one is made with the cut's marks and :builds-on) :log-file
  (a path: each act's log line, one EDN per line) :keep-acts (a path: the
  acts whole, gzipped EDN, one per line).

  A value over the limit goes in an act of its own. For Clojure files it is
  sent, so that a gate refuses it; for any other file the declaration's
  check is run in the program and nothing is sent (`:checked-not-sent`)."
  [ctx {:keys [commit scope cut arm lane builds-on log-file keep-acts files]
        :or {commit git/subject arm :k}}]
  (let [t0 (line/now-ms)
        files (or files (git/files commit scope))
        cf (cut-files files cut)
        ids (ids-for cf arm)
        groups (facts-for cut cf ids)
        acts (pack groups)
        path-of (into {} (map (fn [{:keys [file]} {fid :file}] [fid (:path file)]) cf ids))
        lane (or lane (lane! ctx {:builds-on builds-on :marked-keys (cut/marks cut)}))
        token-long? (fn [facts] (some #(and (contains? % :v) (< frame/max-token-chars (frame/longest-token (text/text (:v %))))) facts))
        {to-send false not-sent true}
        (group-by (fn [facts] (boolean (or (and (over-limit-act? facts)
                                                (not (clojure-path? (path-of (:e (first facts)) ""))))
                                           (token-long? facts))))
                  acts)
        checked (mapv (fn [facts]
                        (let [act {:version 1 :who (:who (:run ctx)) :lane (:lane lane)
                                   :permission (:permission lane) :facts facts
                                   :act-id [(:lane lane) (UUID/randomUUID)] :door-time (line/now-ms)}
                              v (declaration/check act)]
                          {:path (path-of (:e (first facts))) :k (:k (first facts))
                           :bytes (line/value-bytes (:v (first facts)))
                           :checked-not-sent (or (:refuse v) :passed)
                           :wire-would-refuse (when (token-long? facts) :a-token-too-long)}))
                      not-sent)
        t1 (line/now-ms)
        w (when log-file (io/writer log-file))
        ka (when keep-acts (io/writer (java.util.zip.GZIPOutputStream. (io/output-stream keep-acts))))
        logs (try
               (send! ctx lane (vec to-send)
                      {:log! (fn [l] (when w (.write w (str (pr-str l) "\n"))))})
               (finally (when w (.close w))))]
    (when ka
      (try (doseq [[facts l] (map vector to-send logs)]
             (.write ka (str (pr-str {:act-id (:act-id l) :lane (:lane lane) :facts facts :answer (:answer l)}) "\n")))
           (finally (.close ka))))
    {:lane lane
     :commit commit :scope scope :cut cut :arm arm
     :files cf :ids ids :path-of path-of
     :acts-made (count acts) :acts-sent (count logs) :sent-acts (vec to-send)
     :logs logs :checked-not-sent checked
     :ms {:cut-and-pack (- t1 t0) :send (- (line/now-ms) t1)}}))

;; ------------------------------------------------------------------ project

(defn project!
  "Makes every file from what reads of `lanes` give, into `dir`. Given the
  lanes and nothing else. Gives {:made [paths] :not-made [{:path :why}]
  :reads :places :ms :words}."
  [ctx lanes dir]
  (let [t0 (line/now-ms)
        {:keys [places reads words]} (read-lanes ctx lanes)
        t1 (line/now-ms)
        es (entities places)
        parts-of (group-by #(get-in es [% :part/of])
                           (filter #(contains? (es %) :part/of) (keys es)))
        made (transient []) not-made (transient [])]
    (doseq [[fid m] es :when (contains? m :file/path)]
      (let [path (:file/path m)
            text (cond
                   (contains? m :file/text) (:file/text m)
                   (seq (parts-of fid))
                   (let [ps (sort-by #(get-in es [% :part/order]) (parts-of fid))]
                     (if (some #(not (contains? (es %) :part/text)) ps)
                       ::part-without-text
                       (apply str (map #(get-in es [% :part/text]) ps))))
                   (= 0 (:file/parts m)) ""
                   :else nil)]
        (cond
          (nil? text) (conj! not-made {:path path :why :no-text-and-no-parts})
          (= ::part-without-text text) (conj! not-made {:path path :why :a-part-without-text})
          :else (let [f (io/file dir path)]
                  (io/make-parents f)
                  (spit f text :encoding "UTF-8")
                  (conj! made path)))))
    {:made (persistent! made) :not-made (persistent! not-made)
     :reads reads :places (count places) :words words
     :ms {:read (- t1 t0) :write (- (line/now-ms) t1)}}))

;; ------------------------------------------------------------------ compare

(defn- walk-files [^File dir]
  (let [base (.toPath dir)]
    (for [^File f (file-seq dir) :when (.isFile f)]
      (str (.relativize base (.toPath f))))))

(defn compare-tree
  "Holds the folder against git's tree at `commit` for the expected entries
  (from `git/ls-tree`, restricted as the caller wants). Gives {:same [paths]
  :differ [paths] :missing [paths] :extra [paths]}."
  [dir expected]
  (let [d (io/file dir)
        on-disk (set (when (.isDirectory d) (walk-files d)))
        exp (into {} (map (juxt :path :blob) expected))
        res (reduce (fn [acc [path blob]]
                      (let [f (io/file d path)]
                        (cond
                          (not (.isFile f)) (update acc :missing conj path)
                          (= blob (git/blob-id (java.nio.file.Files/readAllBytes (.toPath f)))) (update acc :same conj path)
                          :else (update acc :differ conj path))))
                    {:same [] :differ [] :missing []}
                    (sort exp))]
    (assoc res :extra (vec (sort (remove exp on-disk))))))

(defn compare!
  "compare-tree against git at `commit` for a scope (:all :text :kept or
  paths); for :text only the text files are expected."
  [dir commit scope]
  (let [expected (if (= :text scope)
                   (map #(select-keys % [:path :blob]) (git/files commit :text))
                   (git/ls-tree commit (cond (vector? scope) scope (git/scopes scope) (git/scopes scope) :else [])))]
    (compare-tree dir expected)))

;; ------------------------------------------------------------------ more runs, one file

(defn another-run!
  "A second run of the same agent, on the same line: a ctx of its own.
  It may act in a lane only after `lend!`."
  [ctx model]
  {:line (:line ctx) :run (line/open-run! (:line ctx) model)})

(defn lend!
  "The agent lends seeing and writing in a lane (as `lane!` gave it) to the
  run of `ctx`. Gives the lane map with that run's permission: pass it to
  `send!` with that ctx."
  [ctx lane]
  (assoc lane :permission (line/lend! (:line ctx) (:run ctx) (:made lane))))

(defn file-id
  "The id of the file at `path`, through the lanes, by `:points-at` on
  `:file/path` (marked). Nil when none."
  [ctx lanes path]
  (let [got (read-points-at ctx lanes :file/path path)]
    (ffirst (keys (:places got)))))

(defn file-parts
  "The parts of a file through the lanes, in order: [{:id :order :kind :name
  :text :places {k place}}]. One `:points-at` on `:part/of`, then one entity
  read for each part."
  [ctx lanes fid]
  (let [ids (map first (keys (:places (read-points-at ctx lanes :part/of fid))))]
    (->> ids
         (map (fn [pid]
                (let [ps (:places (read-entity ctx lanes pid))
                      v (fn [k] (let [p (get ps [pid k])] (when (= :value (:holds p)) (:value p))))]
                  {:id pid :order (v :part/order) :kind (v :part/kind) :name (v :part/name)
                   :text (v :part/text) :of (v :part/of) :places ps})))
         (filter #(= fid (:of %)))
         (sort-by :order)
         vec)))

(defn project-file!
  "One file out of the store through a list of lanes, from reads alone,
  written to `dir`/path. Gives {:path :parts n :written? bool}."
  [ctx lanes path dir]
  (let [fid (file-id ctx lanes path)
        ps (when fid (file-parts ctx lanes fid))]
    (if (or (nil? fid) (some (comp nil? :text) ps))
      {:path path :file fid :written? false}
      (let [f (io/file dir path)]
        (io/make-parents f)
        (spit f (apply str (map :text ps)) :encoding "UTF-8")
        {:path path :file fid :parts (count ps) :written? true}))))

(defn replace-text-facts
  "The fact that writes `text` as a part's text in `lane`, naming the fact
  it replaces when that fact is the lane's own (else it covers a lane
  below). Read first, then send: (send! ctx lane [(replace-text-facts ...)])."
  [ctx lane pid text]
  (let [p (:place (read-place ctx [(:lane lane)] pid :part/text))]
    [(cond-> {:e pid :k :part/text :v text}
       (and (= (:lane lane) (:lane p)) (:fact p)) (assoc :replaces (:fact p)))]))

(defn new-part-facts
  "The facts of a new part after the last part of a file: its order is the
  last order and 1,024. Gives [pid facts]."
  [ctx lanes fid {:keys [kind name text]}]
  (let [last-order (or (:order (last (file-parts ctx lanes fid))) 0)
        pid (UUID/randomUUID)]
    [pid (cut/part-facts fid pid (+ last-order 1024) {:kind kind :name name :text text})]))

(defn adopt-lane!
  "A lane made earlier by this agent, lent to the run of `ctx`: the agent's
  permission in it is read with `:held` on the named lane. Gives the lane
  map for `send!` and reads."
  [ctx lane]
  (let [agent (:who (:hello (:line ctx)))
        held (line/say! (:agent (:line ctx)) {:word :read :query {:asks [:held agent] :asker agent :lanes [lane]}})
        perm (:permission (first (:held held)))]
    (lend! ctx {:lane lane :made {:made lane :permission perm}})))
