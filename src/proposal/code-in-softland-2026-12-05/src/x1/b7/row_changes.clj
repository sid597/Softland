(ns x1.b7.row-changes
  "Builder 7: what a change to a declared thing is made of. For each row of
  builder 4's `changes.edn` that is `:what :changed`, `:which :code` with
  `:class-after` one of `:value`, `:computed-value`, `:table`, the text of
  the definition before and after is found the way builder 4 found it (git's
  text of the file at the commit and at its first parent, cut with
  `x1.cut.clojure/parts`, paired with `x1.b4.change-rate/keyed`), and the
  change of its value is sorted into one class, the first that fits:
  unread, kind, fields, rows-code, rows-names, rows-plain, value.

  Nodes are compared as text (rewrite-clj nodes, comments and discarded
  forms left out, blank space collapsed); no form is read into values."
  (:require [clojure.edn :as edn]
            [clojure.set :as set]
            [clojure.string :as str]
            [rewrite-clj.node :as n]
            [rewrite-clj.parser :as p]
            [x1.b4.change-rate :as b4]
            [x1.cut.clojure :as cut]))

(def here "src/proposal/code-in-softland-2026-12-05")
(def out-dir (str here "/runs/row-changes"))
(def heavy-commits #{"752feb3c" "9d08cf53" "b6c3f5de"})
(def classes [:unread :kind :fields :rows-code :rows-names :rows-plain :value :none])

;; ---------------------------------------------------------------- nodes

(def ^:private gap-tags #{:whitespace :newline :comma :comment :uneval})
(defn- kids [node] (remove #(gap-tags (n/tag %)) (n/children node)))
(defn- strip-meta [node] (if (= :meta (n/tag node)) (recur (last (kids node))) node))

(defn text-of
  "The node as text, comments and discarded forms left out, blank space
  collapsed to one space between children."
  [node]
  (b4/skeleton node []))

(defn- token-value [node] (try (n/sexpr node) (catch Throwable _ ::unreadable)))

(defn value-node
  "The value of a (def name doc? value) form, metadata passed over; nil
  when there is none."
  [text]
  (let [form (first (kids (p/parse-string-all text)))]
    (when (= :list (n/tag form))
      (let [[_ _ & more] (kids form)]
        (when (seq more) (strip-meta (last more)))))))

(defn shape
  "The kind of a top-level value: :map, :vector, :set, :list (a call), :quote
  around a collection, :scalar, or the node's own tag."
  [node]
  (case (n/tag node)
    (:map :namespaced-map) :map
    :vector :vector
    :set :set
    :list :list
    :quote [:quote (shape (strip-meta (first (kids node))))]
    (:token :multi-line :regex) :scalar
    (n/tag node)))

(defn- inner-coll
  "The collection node under a quote or a namespaced map's prefix."
  [node]
  (case (n/tag node)
    :quote (inner-coll (strip-meta (first (kids node))))
    :namespaced-map (inner-coll (last (kids node)))
    node))

(defn- coll-node? [node] (#{:map :vector :set} (n/tag (inner-coll node))))

(defn- rows-of
  "Rows of a top-level collection: for a map, {:key text :key-node :val-node};
  for a vector or set, {:item node}."
  [node]
  (let [c (inner-coll node)]
    (if (= :map (n/tag c))
      (for [[k v] (partition 2 (kids c))]
        {:key (text-of k) :nodes [k v] :val v})
      (for [it (kids c)] {:item it :nodes [it]}))))

(defn- map-node [node] (let [s (strip-meta node)] (when (#{:map :namespaced-map} (n/tag s)) (inner-coll s))))

(defn- row-maps
  "The rows as map nodes when every row is a map (a map's values, a vector's
  or set's items); nil otherwise. An empty collection gives []."
  [node]
  (let [rs (rows-of node)
        ms (map #(map-node (or (:val %) (:item %))) rs)]
    (when (every? some? ms) (vec ms))))

(defn- field-names [maps]
  (set (for [m maps [k _] (partition 2 (kids m))] (text-of k))))

(defn- first-key-val [node]
  (when-let [m (map-node node)]
    (let [[k v] (kids m)] (when (and k v) [(text-of k) (text-of v)]))))

(defn- first-item [node]
  (let [s (strip-meta node)]
    (when (= :vector (n/tag s)) (some-> (first (kids s)) text-of))))

(defn- pair-key [node]
  (or (some->> (first-key-val node) (vector :map))
      (some->> (first-item node) (vector :vector))))

(defn- multiset-minus [xs ys]
  (let [ys (frequencies (map :t ys))]
    (first (reduce (fn [[acc left] x]
                     (if (pos? (get left (:t x) 0))
                       [acc (update left (:t x) dec)]
                       [(conj acc x) left]))
                   [[] ys] xs))))

(defn row-diff
  "{:added [nodes…] :removed [nodes…] :changed [[before-nodes after-nodes]…]}
  between two collections of the same kind."
  [a b]
  (let [ra (rows-of a) rb (rows-of b)]
    (if (= :map (n/tag (inner-coll a)))
      (let [ka (into {} (map (juxt :key identity) ra))
            kb (into {} (map (juxt :key identity) rb))]
        {:added (vec (for [r rb :when (not (ka (:key r)))] (:nodes r)))
         :removed (vec (for [r ra :when (not (kb (:key r)))] (:nodes r)))
         :changed (vec (for [r rb :let [o (ka (:key r))]
                             :when (and o (not= (text-of (:val o)) (text-of (:val r))))]
                         [(:nodes o) (:nodes r)]))})
      (let [ta (map #(assoc % :t (text-of (:item %))) ra)
            tb (map #(assoc % :t (text-of (:item %))) rb)
            removed (multiset-minus ta tb)
            added (multiset-minus tb ta)
            ;; pair a removed item with an added one by the value of their
            ;; first key (maps) or their first item (vectors), in order
            [changed removed added]
            (reduce (fn [[ch rem add] r]
                      (let [pk (pair-key (:item r))
                            i (when pk (first (keep-indexed #(when (= pk (pair-key (:item %2))) %1) add)))]
                        (if i
                          [(conj ch [(:nodes r) (:nodes (nth add i))]) rem (vec (concat (subvec add 0 i) (subvec add (inc i))))]
                          [ch (conj rem r) add])))
                    [[] [] (vec added)] removed)]
        {:added (mapv :nodes added) :removed (mapv :nodes removed) :changed changed}))))

(defn- any-node? [pred node]
  (or (pred node)
      (and (n/inner? node) (boolean (some #(any-node? pred %) (kids node))))))

(defn- code-node? [node] (#{:list :fn} (n/tag node)))
(defn- symbol-node? [node] (and (= :token (n/tag node)) (symbol? (token-value node))))

(defn sort-change
  "The class of one change, and its counts and fields."
  [before-text after-text]
  (let [a (try (value-node before-text) (catch Throwable _ nil))
        b (try (value-node after-text) (catch Throwable _ nil))]
    (cond
      (or (nil? a) (nil? b)) {:class :unread :why (if (nil? a) "no value before" "no value after")}
      (not= (shape a) (shape b)) {:class :kind :shape-before (shape a) :shape-after (shape b)}
      (coll-node? b)
      (let [{:keys [added removed changed]} (row-diff a b)
            counts {:rows-added (count added) :rows-removed (count removed) :rows-changed (count changed)}
            ma (row-maps a) mb (row-maps b)
            fa (when (and ma mb) (field-names ma))
            fb (when (and ma mb) (field-names mb))
            came (when fa (sort (set/difference fb fa)))
            went (when fa (sort (set/difference fa fb)))
            touched (concat (apply concat added) (apply concat removed)
                            (for [[x y] changed n (concat x y)] n))]
        (merge counts
               (cond
                 (or (seq came) (seq went)) {:class :fields :fields-came (vec came) :fields-went (vec went)}
                 (empty? touched) {:class :none :why "no row added, removed or changed (order or metadata only)"}
                 (some #(any-node? code-node? %) touched) {:class :rows-code}
                 (some #(any-node? symbol-node? %) touched) {:class :rows-names}
                 :else {:class :rows-plain})))
      (not= (text-of a) (text-of b)) {:class :value}
      :else {:class :none :why "value text the same; change is outside the value"})))

;; ---------------------------------------------------------------- finding the texts

(defn the-rows []
  (->> (edn/read-string (slurp (str here "/runs/change-rate/changes.edn")))
       (filter #(and (= :changed (:what %)) (= :code (:which %))
                     (#{:value :computed-value :table} (:class-after %))))
       vec))

(defn pairs-of
  "Builder 4's pairing for one file of one commit: the changed pairs
  [before-part after-part] keyed [kind name nth]."
  [sha path]
  (let [c (b4/commit-info sha)
        boundary (or (nil? (:parent c)) (not (b4/parent-present? (:parent c))))
        base (if boundary b4/empty-tree (:parent c))
        entry (first (filter #(= path (:path %)) (b4/changed-files base (:sha c))))
        st (first (:status entry))
        old-path (case st \A nil (\R \C) (:from entry) path)
        before (when old-path (cut/parts (b4/text-at base old-path)))
        after (cut/parts (b4/text-at (:sha c) path))]
    (if (or (nil? entry) (nil? before) (nil? after))
      {:error (cond (nil? entry) "file not among the commit's changes" (nil? before) "before not cut" :else "after not cut")}
      (let [kb (b4/keyed before) ka (b4/keyed after)]
        {:pairs (for [[k a] ka :let [b (get kb k)] :when (and b (not= (:text a) (:text b)))] [k b a])}))))

(defn sort-all [rows]
  (let [by-file (group-by (juxt :commit :path) rows)
        found (into {}
                    (for [[[sha path] _] by-file]
                      [[sha path] (try (pairs-of sha path) (catch Throwable e {:error (str "threw: " (ex-message e))}))]))
        used (atom {})]
    (vec
     (for [r rows
           :let [{:keys [pairs error]} (found [(:commit r) (:path r)])
                 cands (filter (fn [[[k nm _] _ _]] (and (= k (:kind r)) (= nm (:name r)))) pairs)
                 i (get @used [(:commit r) (:path r) (:kind r) (:name r)] 0)
                 _ (swap! used update [(:commit r) (:path r) (:kind r) (:name r)] (fnil inc 0))
                 [_ b a] (nth (vec cands) i nil)
                 res (cond error {:class :unread :why error}
                           (nil? a) {:class :unread :why "pair not found"}
                           :else (try (sort-change (:text b) (:text a))
                                      (catch Throwable e {:class :unread :why (str "threw: " (ex-message e))})))]]
       (merge (select-keys r [:path :name :commit :kind :class-after])
              {:rows-added nil :rows-removed nil :rows-changed nil}
              res)))))

;; ---------------------------------------------------------------- tables

(defn- table [title cols rows]
  (str "### " title "\n\n| " (str/join " | " cols) " |\n|"
       (str/join "|" (repeat (count cols) "---")) "|\n"
       (apply str (for [r rows] (str "| " (str/join " | " r) " |\n"))) "\n"))

(defn- class-table [title rs]
  (let [groups [["all" rs]
                ["value" (filter #(= :value (:class-after %)) rs)]
                ["computed-value" (filter #(= :computed-value (:class-after %)) rs)]
                ["table" (filter #(= :table (:class-after %)) rs)]]
        fs (into {} (for [[g xs] groups] [g (frequencies (map :class xs))]))]
    (table title (cons "class" (map first groups))
           (concat (for [c classes :when (some #(get (fs %) c) (map first groups))]
                     (cons (name c) (for [[g _] groups] (get (fs g) c 0))))
                   [(cons "total" (for [[_ xs] groups] (count xs)))]))))

(defn tables [rs]
  (let [by-def (->> (group-by (juxt :path :name) rs)
                    (filter #(>= (count (val %)) 3))
                    (sort-by (comp - count val)))]
    (str "# Row changes (builder 7)\n\n"
         "Made by `x1.b7.row-changes` from `runs/change-rate/changes.edn`: the "
         (count rs) " changes of code to parts sorted :value, :computed-value or :table.\n\n"
         (class-table "(a) classes over all, over values, computed values and tables" rs)
         (class-table (str "(b) the same without commits " (str/join ", " (sort heavy-commits)))
                      (remove #(heavy-commits (:commit %)) rs))
         (table "(c) definitions with at least three code changes"
                ["path" "name" "class-after" "changes" "by class"]
                (for [[[path nm] xs] by-def]
                  [path nm (name (:class-after (last xs))) (count xs)
                   (str/join ", " (for [c classes :let [k (count (filter #(= c (:class %)) xs))] :when (pos? k)]
                                    (str (name c) " " k)))]))
         (table "(d) class fields"
                ["commit" "path" "name" "came" "went"]
                (for [r rs :when (= :fields (:class r))]
                  [(:commit r) (:path r) (:name r) (str/join " " (:fields-came r)) (str/join " " (:fields-went r))]))
         (let [odd (filter #(#{:unread :none} (:class %)) rs)]
           (if (seq odd)
             (table "unread and none, with why" ["commit" "path" "name" "class" "why"]
                    (for [r odd] [(:commit r) (:path r) (:name r) (name (:class r)) (:why r)]))
             "")))))

(defn -main [& _]
  (let [rows (the-rows)
        rs (sort-all rows)
        shuffled (let [l (java.util.ArrayList. ^java.util.Collection rs)]
                   (java.util.Collections/shuffle l (java.util.Random. 20261205))
                   (vec l))
        md (tables rs)]
    (.mkdirs (java.io.File. out-dir))
    (spit (str out-dir "/rows.edn")
          (with-out-str
            (println ";; one row for each code change of a value, computed value or table; made by x1.b7.row-changes")
            (println "[")
            (doseq [r rs] (prn r))
            (println "]")))
    (spit (str out-dir "/tables.md") md)
    (println md)
    (println "control: the first 12 of the shuffle")
    (doseq [r (take 12 shuffled)]
      (prn (select-keys r [:commit :path :name :class-after :class :rows-added :rows-removed :rows-changed :fields-came :fields-went :shape-before :shape-after :why])))
    (shutdown-agents)))
