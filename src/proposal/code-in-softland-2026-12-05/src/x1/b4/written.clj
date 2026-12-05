(ns x1.b4.written
  "Builder 4, section 9: for each commit of the history, the text that each
  grain of cut would write into an append-only store, counted from the texts
  alone (nothing is sent; keys, ids and the acts' own parts are not counted).

  Grains: the diff (bytes of the lines git says were added, with -M), whole
  files (cut A), parts with gaps (cut B), and parts with the docstring as a
  place of its own. Files added whole are counted apart."
  (:require [clojure.pprint :as pp]
            [clojure.string :as str]
            [x1.b4.change-rate :as cr]
            [x1.cut.clojure :as cut]
            [x1.git :as git]))

(def subject-bytes 836406)

(defn diff-added-bytes
  "Bytes of the lines that git's diff adds, each with its newline, the `+`
  left out; headers (`+++`) are not lines."
  [base sha paths]
  (let [out (apply git/sh "diff" "-U0" "--no-color" "-M" base sha "--" paths)]
    (reduce + 0 (for [l (str/split out #"\n" -1)
                      :when (and (str/starts-with? l "+") (not (str/starts-with? l "+++")))]
                  (inc (cr/utf8-len (subs l 1)))))))

(defn keyed-gaps
  "Gaps keyed by the key of the part before them ([kind name nth]), or
  :start for a gap before the first form."
  [parts]
  (loop [[p & more] parts seen {} prev :start acc {}]
    (if-not p
      acc
      (if (= :gap (:kind p))
        (recur more seen prev (assoc acc prev p))
        (let [k [(:kind p) (:name p)] i (get seen k 0)]
          (recur more (assoc seen k (inc i)) (conj k i) acc))))))

(defn doc-text [part]
  (let [form (#'cr/form-node (:text part))
        d (cr/docstring-node form (:kind part))]
    (when d (rewrite-clj.node/string d))))

(defn grains
  "For one changed file that was there before: bytes of parts (gaps too)
  and of parts with the docstring apart."
  [before after]
  (let [kb (cr/keyed before) ka (cr/keyed after)
        gb (keyed-gaps before) ga (keyed-gaps after)
        forms (for [[k a] ka
                    :let [b (get kb k)]
                    :when (or (nil? b) (not= (:text a) (:text b)))]
                (let [all (cr/utf8-len (:text a))]
                  (if-not b
                    [all all]
                    (let [da (doc-text a) db (doc-text b)
                          dbytes (if da (cr/utf8-len da) 0)
                          sa (cr/shapes a) sb (cr/shapes b)]
                      [all (+ (if (not= da db) dbytes 0)
                              (if (not= (:no-doc sa) (:no-doc sb)) (- all dbytes) 0))]))))
        gaps (for [[k a] ga
                   :let [b (get gb k)]
                   :when (or (nil? b) (not= (:text a) (:text b)))]
               (cr/utf8-len (:text a)))]
    {:parts (+ (reduce + 0 (map first forms)) (reduce + 0 gaps))
     :parts-doc-apart (+ (reduce + 0 (map second forms)) (reduce + 0 gaps))}))

(defn commit-row [sha]
  (let [c (cr/commit-info sha)
        boundary (or (nil? (:parent c)) (not (cr/parent-present? (:parent c))))
        base (if boundary cr/empty-tree (:parent c))
        files (cr/changed-files base sha)]
    (when (seq files)
      (reduce
       (fn [acc {:keys [status path from] :as f}]
         (let [st (first status)
               paths (if from [from path] [path])
               diff (diff-added-bytes base sha paths)]
           (case st
             \A (let [b (cr/utf8-len (cr/text-at sha path))]
                  (-> acc (update :added-files inc) (update :added-diff + diff)
                      (update :added-bytes + b)))
             \D (-> acc (update :files inc) (update :diff + diff))
             (let [bt (cr/text-at base (or from path))
                   at (cr/text-at sha path)
                   g (grains (cut/parts bt) (cut/parts at))]
               (-> acc (update :files inc) (update :diff + diff)
                   (update :whole-files + (cr/utf8-len at))
                   (update :parts + (:parts g))
                   (update :parts-doc-apart + (:parts-doc-apart g)))))))
       {:commit (subs sha 0 8) :date (:date c) :files 0 :diff 0 :whole-files 0 :parts 0 :parts-doc-apart 0
        :added-files 0 :added-diff 0 :added-bytes 0}
       files))))

(defn median [xs]
  (let [v (vec (sort xs)) n (count v)]
    (when (pos? n)
      (if (odd? n) (v (quot n 2)) (/ (+ (v (dec (quot n 2))) (v (quot n 2))) 2.0)))))

(def grain-keys [:diff :whole-files :parts :parts-doc-apart])

(defn summary [all-rows]
  (let [all-rows (filter #(pos? (:files %)) all-rows)
        rows (filter #(pos? (:diff %)) all-rows)]
    {:commits-with-files-there-before (count all-rows)
     :commits-with-added-lines (count rows)
     :sums (into {} (for [k grain-keys] [k (reduce + (map k all-rows))]))
     :ratio-of-sums (into {} (for [k grain-keys]
                               [k (double (/ (reduce + (map k all-rows)) (reduce + (map :diff all-rows))))]))
     :medians (into {} (for [k grain-keys] [k (median (map k rows))]))
     :median-ratio (into {} (for [k grain-keys] [k (median (map #(double (/ (k %) (:diff %))) rows))]))}))

(defn -main [& _]
  (let [rows (vec (keep commit-row (cr/commits)))
        big3 (set (map :commit (take 3 (sort-by (comp - :diff) rows))))
        all (summary rows)
        rest (summary (remove #(big3 (:commit %)) rows))
        added {:commits (count (filter #(pos? (:added-files %)) rows))
               :files (reduce + (map :added-files rows))
               :diff (reduce + (map :added-diff rows))
               :bytes (reduce + (map :added-bytes rows))}]
    (spit (str cr/out-dir "/written.edn")
          (with-out-str
            (println ";; one row per commit: bytes each grain would write; made by x1.b4.written")
            (pp/pprint {:rows rows :largest-three-by-diff (sort big3) :all all :without-largest-three rest
                        :files-added-whole added :subject-bytes subject-bytes})))
    (pp/pprint {:all all :without rest :big3 (sort big3) :added added})
    (shutdown-agents)))
