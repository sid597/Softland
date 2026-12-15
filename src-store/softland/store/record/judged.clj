(ns softland.store.record.judged
  "The line's record of arrivals and its record of act ids (laws 1, 2, 54),
  as forms in memory. Pure code. Neither record is read by a verdict
  function: the step reads the record of ids before it judges.

  A row is kept for every arrival that is judged, and for one whose id is
  not made from its sender. An arrival under an id the line holds adds no
  row. The record of ids keeps, for each id that was judged, the digest of
  what was sent and the verdict.")

(def empty-line
  {:record  []
   :ids     {}
   :started []
   :ended   #{}
   :reached {}})

(defn held
  "What the line keeps under an act id: `{:digest … :verdict …}`, or nil."
  [line id]
  (get (:ids line) id))

(defn held-row
  "The row of the act the line holds under `id`. A row of a thing whose id
  was not its sender's own carries the same id and is not this row: its
  verdict is not the one kept under the id."
  [line id]
  (when-let [{:keys [digest verdict]} (held line id)]
    (some (fn [row]
            (when (and (= id (:act row)) (= digest (:digest row)) (= verdict (:verdict row)))
              row))
          (:record line))))

(defn row
  "A row keeps the act's chain of causes where it has a cause (law 44), so
  that the stamp of a later act caused by it can be held to it. A row with no
  `:chain` is of an act with no cause: its chain is 0."
  [act verdict point]
  (cond-> {:act       (:id act)
           :digest    (:digest act)
           :verdict   verdict
           :place     (:place act)
           :judged-at point
           :door-time (get-in act [:stamp :time])
           :who       (:sender act)}
    (:cause act) (assoc :chain (get-in act [:cause :chain]))))

(defn chain-of
  "The chain of causes of the act a row keeps: 0 for an act with no cause."
  [row]
  (or (:chain row) 0))

(defn add-row
  "Adds a row and nothing else: an arrival whose id is not its sender's own
  does not use that id (law 54), or anyone who learned one of her ids could
  use it up before she sends."
  [line act verdict point]
  (update line :record conj (row act verdict point)))

(defn keep-judged
  "Adds the row and keeps the id with its digest and verdict, taken or
  refused (laws 2, 54)."
  [line act verdict point]
  (-> (add-row line act verdict point)
      (assoc-in [:ids (:id act)] {:digest (:digest act) :verdict verdict})))
