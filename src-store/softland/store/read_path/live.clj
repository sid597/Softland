(ns softland.store.read-path.live
  "A live read as a value: what its pushes and the checks of her rights have
  said of each layer, what of it she is given, and what a step tells her.
  Pure code; `softland.store.read-path` opens the pushes, asks the checks and
  hands each event in under the read's lock.

  The fence. Every row carries the rights point of its part when it was
  written (`softland.store.gate.seam/rights-point`). A check of her right says
  at which rights point it looked. Then

    a pushed row is given only when she may see and its rights point is not
    later than the one that her right was last looked at under.

  For one that is later her right may have ended before it was written, so the
  push is held until a check says at that point or after. And when a push says
  that the part's rights moved, her right is looked at again, so that what she
  was given is taken back although nobody writes a row (laws 35, 37, 40;
  `softland.store.read-path.fence` is the same as algebra). Each layer is
  fenced by itself, and the read through them is put together from what each
  gave.

  A layer is

    {:lane :part
     :heard   the latest rights point that a push has said
     :checked {:point :sees :at :stale}, the last answer of a check, or nil
     :asked?  a check is on its way
     :given   the state of the push on its rows that she is given, or nil
     :held    a later one that waits for a check, or nil}

  and the state of a push on rows, shared by all who look at the same run,

    {:version :cells {cell-text [row ...]} :rows n :chars n
     :rights the latest rights point among its rows :come-to the latest `:at`
     :changes [[version #{cell-text}] ...]}."
  (:require [clojure.set :as set]
            [softland.store.read-path.answer :as answer]
            [softland.store.record.rows :as rows]))

;; ------------------------------------------------------- a push on some rows

(def changes-kept
  "How many of the last changes of a push are kept by name, for a reader who
  comes to more than one at once. One who is further behind compares all."
  64)

(def nothing-pushed {:version 0 :cells {} :rows 0 :chars 0 :rights -1 :come-to 0 :changes []})

(defn- in-cells [value]
  (update-vals (group-by (comp rows/cell-of-key key) value) #(mapv val (sort-by key %))))

(defn- differing [a b]
  (into #{} (filter #(not= (get a %) (get b %))) (set/union (set (keys a)) (set (keys b)))))

(defn pushed
  "The state after a push gave `value`, the whole run as `{key row}`. `named`
  is the keys that its diff names, or `:all` when it names none."
  [was value named]
  (let [was-cells (:cells was)
        ;; the rows of one cell lie together, but a diff names keys: the cells
        ;; that it names are read again from their rows and the named keys
        cells (if (= :all named)
                (in-cells value)
                (reduce (fn [cells key]
                          (let [cell (rows/cell-of-key key) row (get value key)
                                others (remove #(= key (rows/row-key [(:e %) (:k %)] (:at %))) (get cells cell))
                                now (vec (sort-by :at (cond-> others row (conj row))))]
                            (if (seq now) (assoc cells cell now) (dissoc cells cell))))
                        was-cells named))
        touched (if (= :all named) (differing was-cells cells) (into #{} (map rows/cell-of-key) named))
        rows-in (fn [cells] (mapcat #(get cells %) touched))
        chars-in (fn [cells] (transduce (map #(count (:text %))) + (rows-in cells)))
        version (inc (long (:version was)))]
    {:version version :cells cells
     :rows (+ (- (long (:rows was)) (count (rows-in was-cells))) (count (rows-in cells)))
     :chars (+ (- (long (:chars was)) (long (chars-in was-cells))) (long (chars-in cells)))
     ;; a row that has gone can leave this later than any row: it asks for a
     ;; check too many, never for one too few
     :rights (transduce (map :rights) max (:rights was) (rows-in cells))
     :come-to (transduce (map :at) max (:come-to was) (rows-in cells))
     :changes (vec (take-last changes-kept (conj (:changes was) [version touched])))}))

(defn- cells-between
  "The cells that may differ between two states of one push."
  [a b]
  (let [since (filter (fn [[version]] (< (long (:version a)) (long version) (inc (long (:version b))))) (:changes b))]
    (cond (= (:version a) (:version b)) #{}
          (= (count since) (- (long (:version b)) (long (:version a)))) (into #{} (mapcat second) since)
          :else (differing (:cells a) (:cells b)))))

;; ----------------------------------------------------------------- a layer

(defn begin [{:keys [through] :as query}]
  {:query query
   :layers (mapv (fn [{:keys [lane part]}] {:lane lane :part part :heard -1 :checked nil :asked? false :given nil :held nil}) through)})

(defn sees? [layer] (= :yes (:sees (:checked layer))))

(defn- may-be-given?
  "The fence, in one line."
  [{:keys [checked] :as layer} push]
  (and (sees? layer) (<= (long (:rights push)) (long (:point checked)))))

(defn- fenced [{:keys [held] :as layer}]
  (if (and held (may-be-given? layer held)) (assoc layer :given held :held nil) layer))

(defn heard "A push says the rights point of the part or of the lane's owners." [layer point]
  (update layer :heard max (long (or point -1))))

(defn rows-pushed "The push on her rows has come to this state." [layer push]
  (if (sees? layer) (fenced (assoc layer :held push)) layer))

(defn asked [layer] (assoc layer :asked? true))

(defn checked
  "A check has looked at her right: `{:point :sees :at :stale}`. Where she may
  not see, all that she had of the layer goes at once."
  [layer answer]
  (let [layer (assoc layer :checked answer :asked? false)]
    (if (= :yes (:sees answer)) (fenced layer) (assoc layer :given nil :held nil))))

(defn wants-a-check? [{:keys [heard checked asked? held]}]
  (and (not asked?)
       (or (nil? checked)
           (< (long (:point checked)) (long heard))
           (and held (< (long (:point checked)) (long (:rights held)))))))

(defn- settled-layer? [{:keys [checked asked? given held] :as layer}]
  (and checked (not asked?) (not (wants-a-check? layer)) (or (not (sees? layer)) (and given (nil? held)))))

(defn settled? "Whether every layer has said all that it was asked." [{:keys [layers]}] (boolean (every? settled-layer? layers)))

;; -------------------------------------------------------------- what is told

(defn- as-read
  "A layer as the answer takes it. One whose rows have not come yet is not
  shown yet: to read past it would show what it covers."
  [{:keys [lane part checked given]}]
  (if given
    {:lane lane :part part :shown true :cells (:cells given) :stale (:stale checked) :at (max (long (or (:at checked) 0)) (long (:come-to given)))}
    {:lane lane :part part :shown false}))

(defn whole [{:keys [query layers]}] (answer/whole query (mapv as-read layers) nil))

(defn- which-are-read [{:keys [query layers]}]
  (mapv (juxt :lane :part) (answer/reached query (map as-read layers))))

(defn told
  "What she is told of a step from one state of her read to the next: `{:anew
  answer}` when the layers that it reads are others, `{:changed {[entity key]
  place-answer}}` of the places whose answer is another, or nil."
  [before after]
  (if (not= (which-are-read before) (which-are-read after))
    {:anew (whole after)}
    (let [cells (into #{} (mapcat (fn [a b] (when (and (:given a) (:given b)) (cells-between (:given a) (:given b))))
                                  (:layers before) (:layers after)))
          at (fn [{:keys [query layers]}] (answer/at-cells query (map as-read layers) cells))
          [was now] (when (seq cells) [(at before) (at after)])
          changed (into {} (keep (fn [[cell x]] (when (not= x (get was cell)) [(rows/place-of-cell cell) x]))) now)]
      (when (seq changed) {:changed changed}))))
