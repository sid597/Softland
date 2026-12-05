(ns x1.cutc
  "Cut C: relations. Builder 2's edges of \"kept\" joined to the parts of
  cut B by the cutter's rows, written in a lane of their own that builds on
  the lane of \"kept\", and three questions answered by reads alone, each
  held against the edges file."
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.string :as str]
            [x1.core :as core]
            [x1.cut :as cut]
            [x1.git :as git]
            [x1.line :as line]))

(def edges-file "/tmp/claude-0/s/224808294213/scratchpad/shared/edges.edn")

(defn read-edges [] (edn/read-string (slurp edges-file)))

(defn part-index
  "path -> sorted [[row pid kind name] ...] from an import of kept."
  [imp]
  (into {} (map (fn [{:keys [file parts]} {pids :parts}]
                  [(:path file) (mapv (fn [p pid] [(:row p) pid (:kind p) (:name p)]) parts pids)])
                (:files imp) (:ids imp))))

(defn part-at
  "The part of the file that holds `row`: the last whose row is not after
  it. Gives [pid kind name] or nil."
  [idx path row]
  (when-let [ps (idx path)]
    ;; a gap begins on the row where the form before it ends, so the gap
    ;; is never the part that holds a definition's row
    (some-> (last (filter #(not= :gap (nth % 2)) (take-while #(<= (first %) row) ps))) rest vec)))

(defn ns-part [idx path] (some (fn [[_ pid kind]] (when (= :ns kind) pid)) (idx path)))

(defn outside-text [{:keys [ns name]}] (if name (str ns "/" name) (str ns)))

(defn join-edge
  "Gives {:from id :to id-or-text :as kw :why-not ...}."
  [idx file-ids {:keys [as from to]}]
  (let [from-id (cond
                  (= as :requires) (ns-part idx (:path from))
                  (:row from) (let [[pid kind] (part-at idx (:path from) (:row from))] (when (not= :gap kind) pid))
                  :else (file-ids (:path from)))
        from-how (cond (= as :requires) :ns-part (:row from) :part :else :file)
        to-id (cond
                (and (= as :requires) (:path to)) (ns-part idx (:path to))
                (and (:path to) (:row to)) (let [[pid kind] (part-at idx (:path to) (:row to))] (when (not= :gap kind) pid))
                :else (outside-text to))]
    {:from from-id :to to-id :as as :from-how from-how :inside? (uuid? to-id) :edge {:as as :from from :to to}}))

(defn edge-id [{:keys [from to as]}] (cut/name-uuid (str "x1|ref|" from "|" (name as) "|" to)))

(defn run-cut-c!
  [ctx out-dir]
  (let [t0 (line/now-ms)
        kept (core/import! ctx {:scope :kept :cut :b})
        base (:lane kept)
        idx (part-index kept)
        file-ids (into {} (map (fn [{:keys [file]} {fid :file}] [(:path file) fid]) (:files kept) (:ids kept)))
        edges (read-edges)
        joined (mapv #(join-edge idx file-ids %) edges)
        not-joined (filterv #(or (nil? (:from %)) (nil? (:to %))) joined)
        ok (filterv #(and (:from %) (:to %)) joined)
        ;; two edges of the file can join to one pair of ends: one thing
        distinct-ok (vals (group-by (juxt :from :as :to) ok))
        facts (mapv (fn [[j]] (let [e (edge-id j)]
                                [{:e e :k :ref/from :v (:from j)} {:e e :k :ref/to :v (:to j)} {:e e :k :ref/as :v (:as j)}]))
                    distinct-ok)
        lane (core/lane! ctx {:builds-on [(:lane base)] :marked-keys (cut/marks :c)})
        t1 (line/now-ms)
        logs (core/send! ctx lane (core/pack facts))
        t2 (line/now-ms)
        lanes [(:lane lane) (:lane base)]
        timed (fn [f] (let [t (System/nanoTime) r (f)] [r (/ (- (System/nanoTime) t) 1e6)]))
        reads (atom 0)
        rd (fn [f & args] (swap! reads inc) (apply f ctx lanes args))
        value-at (fn [places e k] (let [p (get places [e k])] (when (= :value (:holds p)) (:value p))))
        named-part (fn [path nm]
                     (let [fid (ffirst (keys (:places (rd core/read-points-at :file/path path))))
                           cands (map first (keys (:places (rd core/read-points-at :part/name nm))))]
                       (some (fn [pid] (let [ps (:places (rd core/read-entity pid))]
                                         (when (= fid (value-at ps pid :part/of)) pid)))
                             cands)))
        describe (fn [x] (if (uuid? x)
                           (let [ps (:places (rd core/read-entity x))
                                 fid (value-at ps x :part/of)
                                 path (if fid (value-at (:places (rd core/read-entity fid)) fid :file/path)
                                          (value-at ps x :file/path))]
                             (str path "#" (or (value-at ps x :part/name) (some-> (value-at ps x :part/kind) name) "file")))
                           x))
        edges-pointing (fn [k v] (map first (keys (:places (rd core/read-points-at k v)))))
        q1 (timed (fn []
                    (reset! reads 0)
                    (let [pid (named-part "src-store/softland/store/gate/stamp.clj" "next-stamp")
                          es (edges-pointing :ref/to pid)
                          users (sort (distinct (for [e es :let [ps (:places (rd core/read-entity e))]
                                                      :when (= :uses (value-at ps e :ref/as))]
                                                  (describe (value-at ps e :ref/from)))))]
                      {:part pid :users (vec users) :reads @reads})))
        q2 (timed (fn []
                    (reset! reads 0)
                    (let [pid (named-part "src-store/softland/store/door.clj" "send-acts")
                          es (edges-pointing :ref/from pid)
                          used (sort (distinct (for [e es :let [ps (:places (rd core/read-entity e))]
                                                     :when (= :uses (value-at ps e :ref/as))]
                                                 (describe (value-at ps e :ref/to)))))]
                      {:part pid :uses (vec used) :reads @reads})))
        q3 (timed (fn []
                    (reset! reads 0)
                    (let [es (core/entities (:places (do (swap! reads inc) (core/read-lanes ctx [(:lane base)]))))
                          paths (into {} (keep (fn [[e m]] (when (:file/path m) [e (:file/path m)])) es))
                          defs (for [[e m] es :when (and (:part/name m) (not (#{:ns :gap :chunk :section :preamble} (:part/kind m)))
                                                         (str/starts-with? (paths (:part/of m) "") "src-store/"))]
                                 [e (str (paths (:part/of m)) "#" (:part/name m))])
                          unused (filterv (fn [[e _]]
                                            (let [es2 (edges-pointing :ref/to e)]
                                              (not-any? (fn [x] (= :uses (value-at (:places (rd core/read-entity x)) x :ref/as))) es2)))
                                          defs)]
                      {:definitions (count defs) :unused (vec (sort (map second unused))) :reads @reads})))
        ;; the same three from the edges file alone
        f1 (sort (distinct (for [e edges :when (and (= :uses (:as e)) (= 'softland.store.gate.stamp (get-in e [:to :ns])) (= 'next-stamp (get-in e [:to :name])))]
                             (str (get-in e [:from :path]) "#" (or (get-in e [:from :var]) "(top level)")))))
        f2 (sort (distinct (for [e edges :when (and (= :uses (:as e)) (= 'softland.store.door (get-in e [:from :ns])) (= 'send-acts (get-in e [:from :var])))]
                             (if (get-in e [:to :path]) (str (get-in e [:to :path]) "#" (get-in e [:to :name])) (outside-text (:to e))))))
        used-defs (set (for [e edges :when (and (= :uses (:as e)) (get-in e [:to :path]))] [(get-in e [:to :path]) (str (get-in e [:to :name]))]))
        f3 (sort (for [[path ps] idx :when (str/starts-with? path "src-store/")
                       [_ _ kind nm] ps :when (and nm (not (#{:ns :gap :chunk :section :preamble} kind)))
                       :when (not (used-defs [path nm]))]
                   (str path "#" nm)))
        res {:edges (count edges)
             :joined (count ok) :distinct-things (count distinct-ok)
             :not-joined (count not-joined)
             :not-joined-sample (vec (take 10 (map :edge not-joined)))
             :from-how (frequencies (map :from-how ok))
             :to-inside (count (filter :inside? ok)) :to-outside (count (remove :inside? ok))
             :kept-lane (:lane base) :edges-lane (:lane lane)
             :acts (count logs) :acts-by-answer (frequencies (map (juxt line/verdict line/reason) logs))
             :facts (reduce + 0 (map :facts logs))
             :ms {:import-and-join (- t1 t0) :send (- t2 t1)}
             :q1 {:answer (first q1) :ms (second q1) :from-edges-file (vec f1)}
             :q2 {:answer (first q2) :ms (second q2) :from-edges-file (vec f2)}
             :q3 {:answer (update (first q3) :unused count) :unused (:unused (first q3)) :ms (second q3)
                  :unused-from-edges-file (vec f3)
                  :same-as-edges-file? (= (vec (sort (:unused (first q3)))) (vec f3))}}]
    res))
