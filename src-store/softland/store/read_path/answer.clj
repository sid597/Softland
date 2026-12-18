(ns softland.store.read-path.answer
  "What a read of facts gives: the layers put together (`cover`), in the words
  that a caller reads. Pure code; a read asked once and a live one use the
  same.

  It takes layers as they were read, the topmost first, each

    {:lane :part :shown :at :stale :cells {cell-text [row ...]}}

  `:shown` is whether she may see the part; where it is false nothing else of
  the layer is looked at. A cell's rows are its live rows, the oldest first
  (`softland.store.record.rows`). An answer is

    {:through [[lane part] ...]  :at {[lane part] n}
     :left-out [{:lane :part :why}]      `words/left-out-words`
     :not-whole [[lane part] ...]        when a part's index misses rows (law 14)
     :place place-answer                 of a `:place`, else
     :places {[entity key] place-answer}
     :next asks}                         when there are more places

  and a place-answer

    {:holds :value :value v}   {:holds :value :apart n}   {:holds :hide}
    {:holds :not-a-value}      {:holds :no-fact-given}

  with `:lane :part` of the layer that gave it, `:fact` the id of the row,
  which a writer names in `:replaces`, `:at` its number in the part, `:writer`,
  `:time` the door's; and where more than one row of the cell lives,
  `:conflict`, those rows in the same words, the newest last and shown, and
  `:live-rows`, how many live, which can be more than `:conflict` holds.
  `:apart` says how many characters a value has that the read did not bring: a
  read of its place alone does."
  (:require [softland.store.read-path.cover :as cover]
            [softland.store.record.rows :as rows]))

(def no-fact-given
  "What an answer says of a place at which the read gives no fact: no layer
  that the read reached holds one there. It does not say that there is none:
  `:left-out` says where the read stopped."
  {:holds :no-fact-given})

(defn row-answer [{:keys [id at who time state text apart]}]
  (merge (cond (not= :value state) {:holds state}
               text (let [[word v] (rows/value-of text)] (if (= :value word) {:holds :value :value v} {:holds :not-a-value}))
               :else {:holds :value :apart apart})
         {:fact id :at at :writer who :time time}))

(defn- place-answer [{:keys [row conflict] [lane part] :layer}]
  (cond-> (assoc (row-answer row) :lane lane :part part)
    conflict (assoc :conflict (mapv row-answer conflict) :live-rows (:beside (peek (vec conflict))))))

;; ---------------------------------------------------------------- the layers

(defn reached
  "The layers that the read gives from: with the default those above the first
  that is not shown, else all that are."
  [{:keys [past-what-is-not-shown]} layers]
  (if past-what-is-not-shown (filterv :shown layers) (vec (take-while :shown layers))))

(defn- left-out [{:keys [past-what-is-not-shown]} layers]
  (let [said (fn [why {:keys [lane part]}] {:lane lane :part part :why why})]
    (if past-what-is-not-shown
      (mapv #(said :not-shown %) (remove :shown layers))
      (let [[stop & beneath] (drop-while :shown layers)]
        (into (if stop [(said :not-shown stop)] []) (map #(said :beneath-one-not-shown %)) beneath)))))

(defn- put-together
  "cell-text -> what the read shows there, over the cells that `cells-of` gives
  of a layer. `reached` has left out what she may not see."
  [query layers cells-of]
  (:places (cover/read-stack {:may-see? (constantly true)} nil
                             (mapv (fn [layer] (assoc (select-keys layer [:lane :part]) :cells (cells-of layer))) (reached query layers)))))

(defn at-cells
  "{cell-text place-answer} for these cells, each of them in it."
  [query layers cells]
  (let [got (put-together query layers #(select-keys (:cells %) cells))]
    (into {} (map (fn [cell] [cell (if-let [x (get got cell)] (place-answer x) no-fact-given)])) cells)))

(defn- goes-on
  "The `:asks` of the rest, from a cell on."
  [[word a b] cell]
  [:range (rows/place-of-cell cell) (case word :entity [a] :range b)])

(defn whole
  "The answer of all that was read. `next-cell` is the first cell that a layer
  did not give, when the read was of a page: what stands from there on is not
  in the answer, since a layer that ended before it has not been heard."
  [{:keys [asks] :as query} layers next-cell]
  (let [shown (reached query layers)
        before? (if next-cell #(neg? (compare % next-cell)) (constantly true))
        unwhole (mapv (juxt :lane :part) (filter :stale shown))
        base (cond-> {:through (mapv (juxt :lane :part) layers)
                      :at (into {} (map (fn [{:keys [lane part at]}] [[lane part] at])) shown)
                      :left-out (left-out query layers)}
               (seq unwhole) (assoc :not-whole unwhole))]
    (if (= :place (first asks))
      (let [cell (rows/cell-text (rest asks))] (assoc base :place (get (at-cells query layers [cell]) cell)))
      (cond-> (assoc base :places
                     (into {}
                           (keep (fn [[cell x]] (when (before? cell) [(rows/place-of-cell cell) (place-answer x)])))
                           (put-together query layers :cells)))
        next-cell (assoc :next (goes-on asks next-cell))))))

(defn cells-of-rows
  "Rows of one layer as its cells."
  [rows]
  (update-vals (group-by (fn [{:keys [e k]}] (rows/cell-text [e k])) rows) #(vec (sort-by :at %))))
