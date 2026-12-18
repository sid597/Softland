(ns softland.compare.conform.engine
  "Level 1's engine: the same cases through a build and through the machine,
  answer for answer, the differences sorted by kind, and the smallest case of
  each kind found by taking things out of it one at a time while the same
  difference stays.

  A build's side is a map:

    :cases    (fn [seed n]) the generated cases, each with its questions
    :answers  (fn [case lean]) tag -> {:answer text :why word}; `lean` is the
              machine's answers to the case, of which a build reads only the
              tags that start with `x`: inputs that the machine gives for a
              function that is not this build's (see each build's namespace)
    :kind     (fn [difference]) the kind a difference is sorted under
    :smaller  (fn [case tag]) cases one step smaller, the question `tag` kept

  Every tag that a build answers is compared; a tag that starts with `x` is
  an input and is not."
  (:require [clojure.string :as str]
            [softland.compare.conform.machine :as machine]
            [softland.compare.conform.text :as t]))

(defn input-tag? [tag] (str/starts-with? tag "x"))

(defn differences
  "The differences of a batch of cases: one for each question that the build
  answers otherwise than the machine."
  [side cases]
  (let [lean (machine/ask cases)]
    (vec
     (for [c cases
           :let [la (get lean (:name c))
                 _ (when (:error la) (throw (ex-info (str "the machine cannot read case " (:name c) ": " (:error la)) {:case c})))
                 ba (try ((:answers side) c la)
                         (catch Exception ex
                           (into {} (for [[tag] (:questions c)] [tag {:answer "throws" :why (.getMessage ex)}]))))]
           [tag & q] (:questions c)
           :when (and (not (input-tag? tag)) (contains? ba tag))
           :let [l (if-let [lv (:lean-view side)] (lv c (vec q) (get la tag)) (get la tag))
                 b (get ba tag)]
           :when (not= l (:answer b))]
       {:case c :tag tag :q (vec q) :lean l :build (:answer b) :why (:why b)}))))

(defn shrink
  "The smallest case found for a difference: candidates one step smaller are
  tried, all of a step in one call of the machine, and the first that keeps the
  same kind of difference at the same question is kept. `diffs` gives the
  differences of a batch (by default `differences`; a red run gives only those
  that the build itself does not show)."
  ([side d] (shrink side d #(differences side %)))
  ([side d diffs]
  (let [k ((:kind side) d)]
    (loop [d d rounds 0]
      (let [cands (vec (map-indexed (fn [i c] (assoc c :name (str (:name (:case d)) "~" rounds "." i)))
                                    ((:smaller side) (:case d) (:tag d))))]
        (if (or (empty? cands) (< 200 rounds))
          d
          (if-let [d' (let [ds (diffs cands)]
                        (first (for [c cands
                                     x ds
                                     :when (and (= (:name c) (:name (:case x))) (= (:tag d) (:tag x))
                                                (= k ((:kind side) x)))]
                                 x)))]
            (recur d' (inc rounds))
            d)))))))

(defn parties
  "The parties a case names in its line: holders, senders, the persons of
  owner states' seats, the persons challenged, the roots of its record.
  `:system`, the name the software writes under (law 23), is not counted, and
  neither is the base's policy."
  [c]
  (let [xs (tree-seq coll? seq [(:items c) (:acts c) (:record c)])]
    (disj (set (concat (filter #(and (keyword? %) (re-matches #"(person|agent|reaction)\.\d+" (name %))) xs)
                       (keep #(when (and (vector? %) (= 2 (count %)) (= :person (first %)) (number? (second %)))
                                (t/person (second %)))
                             xs)))
          :system)))

(defn parts-of
  "The parts a case names: where its items sit, where its acts and the acts
  its voices name sit."
  [c]
  (let [xs (tree-seq coll? seq [(:items c) (:acts c)])]
    (set (filter #(and (vector? %) (= 2 (count %)) (= :part (first %)) (number? (second %))) xs))))

(defn small?
  "Brief G's bound on a case: at most four parties, three parts and twelve
  items."
  [c]
  (and (<= (count (:items c)) 12) (<= (count (parties c)) 4) (<= (count (parts-of c)) 3)))

(defn small-cases
  "The first `n` cases from `seed` that are small. The generators draw a little
  wider than the bound, and the cases over it are left out."
  [side seed n]
  (loop [m (* 2 n)]
    (let [all ((:cases side) seed m)
          idx (vec (keep-indexed (fn [i c] (when (small? c) i)) all))]
      (if (<= n (count idx))
        (with-meta (mapv all (subvec idx 0 n)) {:drawn (inc (idx (dec n)))})
        (recur (* 2 m))))))

(defn run-level
  "Generates `n` small cases from `seed` in batches, compares them, and sorts
  the differences by kind. Gives {:cases :questions :differences :kinds {kind
  {:count :first}} :ds [difference]}."
  [side seed n]
  (let [cases (small-cases side seed n)
        ;; run 5, change 7: `:to-table` turns each small case into the case the
        ;; machine's table reads (`v5/case->v5` under `Table.v5`)
        cases (if-let [f (:to-table side)] (with-meta (mapv f cases) (meta cases)) cases)
        batches (partition-all 1000 cases)
        ds (vec (mapcat #(differences side %) batches))
        kinds (reduce (fn [m d] (let [k ((:kind side) d)]
                                  (if (contains? m k) (update-in m [k :count] inc)
                                      (assoc m k {:count 1 :first d}))))
                      (array-map) ds)]
    {:cases (count cases)
     :new-cases (count (filter :new cases))
     :new-kinds (frequencies (mapcat :new cases))
     :drawn (:drawn (meta cases))
     :questions (reduce + (map (fn [c] (count (remove #(input-tag? (first %)) (:questions c)))) cases))
     :differences (count ds)
     :kinds kinds
     :ds ds}))

(defn case-text [c] (str/join "\n" (t/case-lines c)))

;; ------------------------------------------------------- smaller, soundly

(defn- drop-nth [v i] (vec (concat (subvec v 0 i) (subvec v (inc i)))))

(defn referred
  "Every id that an item names, that an act asked about names, or that a
  question (not an input) names."
  [c]
  (let [words (keep parse-long (mapcat next (remove #(input-tag? (first %)) (:questions c))))
        asked (filter #(some #{(:n %)} words) (:acts c))]
    (set (concat (mapcat (fn [it] (keep it [:src :replaces])) (:items c))
                 (mapcat (fn [a] (concat (:stands a) (:ends a) (mapcat #(keep % [:src :replaces]) (:starts a))))
                         asked)
                 words))))

(defn keep-question
  "The case with only the question `tag` and the inputs, and only the acts
  that they or the record name."
  [c tag]
  (let [c (update c :questions (fn [qs] (filterv #(or (= tag (first %)) (input-tag? (first %))) qs)))
        named (set (concat (keep parse-long (mapcat next (:questions c))) (map :act (:record c))))]
    (update c :acts (fn [as] (filterv #(named (:n %)) as)))))

(defn sound-smaller
  "Cases one step smaller that stay as sound as the case was: an item that
  nothing names, an ended id, a reached clock, a record entry, or a policy
  that is not the first one's plain form. The lane's latest owner state is
  kept: a lane always has one."
  [c plain-policy]
  (let [named (into (referred c)
                    (keep :id [(last (filter #(= :ownerstate (:kind %)) (:items c)))]))]
    (concat
     (for [i (range (count (:items c)))
           :let [id (:id (nth (:items c) i))]
           :when (not (contains? named id))]
       (-> c (update :items drop-nth i) (update :ended (fn [e] (vec (remove #{id} e))))))
     (for [i (range (count (:ended c)))] (update c :ended drop-nth i))
     (for [i (range (count (:reached c)))] (update c :reached drop-nth i))
     (for [i (range (count (:record c)))] (update c :record drop-nth i))
     (when (and plain-policy (not= [plain-policy] (:policies c)))
       [(assoc c :policies [plain-policy])]))))

(defn report-kinds
  "Prints each kind of difference with its count and its smallest case. Gives
  the kinds with their smallest differences."
  ([side result label] (report-kinds side result label #(differences side %)))
  ([side result label diffs]
  (let [cf (or (:cause side) (constantly nil))]
  (vec
   (for [[k {n :count d0 :first}] (sort-by (fn [[_ v]] [(str (cf (:first v))) (- (:count v))]) (:kinds result))]
     (let [small (shrink side d0 diffs)]
       (println (str "  " label " difference " (pr-str k) (when-let [c (cf d0)] (str " (" (name c) ")"))
                     ": " n " question" (when (< 1 n) "s") "; smallest case:"))
       (println (str "    question " (:tag small) " " (str/join " " (:q small))
                     ": the machine says " (pr-str (:lean small)) ", the build says "
                     (pr-str (:build small)) (when (:why small) (str " (" (pr-str (:why small)) ")"))))
       (doseq [l (t/case-lines (update (:case small) :questions (fn [qs] (filterv #(or (= (:tag small) (first %)) (input-tag? (first %))) qs))))]
         (println (str "      " l)))
       {:kind k :count n :smallest small}))))))
