(ns softland.store.read-path.cover
  "What a read gives: a row's three states, the rows of a cell since its last
  replacing write, its conflict, a read through a stack of layers, and who is
  served what (laws 35 to 40, 46). Pure, and wired into no read path; brief E
  of run 2 on the machine. The forms are forms in memory, not stored forms.

  \"Layer\" is the brief's word for one part of one lane as a read meets it.
  It names an input of a read and not the store's unit.

  Each function takes `opts`. Two keys have no default: `:may-see?`, a
  function of a reader, a lane and a part, true when she may see the part now;
  and `:owner?`, a function of a party and a lane. A third, `:agent-of`, is
  read only by `read-refused` (law 40). The rest are in `defaults`.")

(def defaults
  "The open matters, each an input with its default (brief E). None is decided."
  {;; Which row of a conflict shows as newest (law 39: a default that can change).
   :newest peek
   ;; At a layer she may not see, a read goes past it or stops there. Default:
   ;; it stops, and she is told where (K092, K203, K204); her tool or the
   ;; stack's setting turns it.
   :at-a-layer-she-may-not-see :stop
   ;; Whether a rule of a part reads the part, beyond the act. There is no
   ;; shape for this yet, so every rule is taken to read it: a writer who
   ;; cannot see is then told no rule.
   :reads-the-part? (constantly true)})

(defn with-defaults [opts] (merge defaults opts))

(defn- sees? [opts reader {:keys [lane part]}]
  (boolean ((:may-see? opts) reader lane part)))

;; ## A cell

(defn live-rows
  "The rows of a cell since its last replacing write, that write included, in
  the part's order. A write that replaces supersedes every earlier row of its
  cell, whichever row it names; one that does not is kept beside the others."
  [cell]
  (let [cell (vec cell)
        last-replacing (some #(when (some? (:replaces (nth cell %))) %)
                             (range (dec (count cell)) -1 -1))]
    (if last-replacing (subvec cell last-replacing) cell)))

(defn conflict
  "The conflict of a cell: its live rows, when there is more than one."
  [cell]
  (let [live (live-rows cell)]
    (when (< 1 (count live)) live)))

(defn shown
  "The row a cell shows in its own layer: its one live row, or the one `:newest`
  picks of its conflict. Nil for a cell with no row."
  [opts cell]
  (let [live (live-rows cell)]
    (case (count live)
      0 nil
      1 (first live)
      ((:newest opts) live))))

;; ## A stack

(defn settle
  "The places at which one layer stops a read, each with the row it shows and
  its cell's conflict. A place whose row is an inherit, or that has no row, is
  left out, and a read falls through it to the layer beneath."
  [opts {:keys [lane part cells]}]
  (into {}
        (keep (fn [[place cell]]
                (let [row (shown opts cell)]
                  (when (and row (not= :inherit (:state row)))
                    [place (cond-> {:row row :layer [lane part]}
                             (conflict cell) (assoc :conflict (conflict cell)))]))))
        cells))

(defn over
  "Two settled layers put together, the upper over the lower: at each place the
  upper's, else the lower's."
  [upper lower]
  (merge lower upper))

(defn cover
  "A stack of layers put together at read, the topmost first: at each place the
  topmost row that is not an inherit."
  [opts stack]
  (reduce over {} (map #(settle opts %) stack)))

(defn as-of
  "A layer as it stood when its part had reached position `at`. Nil `at` is now."
  [layer at]
  (if (nil? at)
    layer
    (update layer :cells
            (fn [cells]
              (into {}
                    (keep (fn [[place cell]]
                            (let [then (filterv #(<= (:at %) at) cell)]
                              (when (seq then) [place then]))))
                    cells)))))

(defn reached-layers
  "The layers of a stack that a read meets for this reader, by her see now and
  the input `:at-a-layer-she-may-not-see`. Which layers these are depends only
  on her rights, never on what a layer she may not see holds: she is told no
  row and no count of it. A read that stops says at which position."
  [opts reader stack]
  (case (:at-a-layer-she-may-not-see opts)
    :go-past {:layers (filterv #(sees? opts reader %) stack)}
    :stop (let [[seen [unseen]] (split-with #(sees? opts reader %) stack)]
            (cond-> {:layers (vec seen)}
              unseen (assoc :stopped-at (count seen))))))

(defn read-stack
  "A read through a stack, now or at a past point. `points` maps a layer's
  `[lane part]` to the position in its part to read it at; a layer not in it
  is read now. Every layer is served by see now, past point or not (law 37).
  `:shows` holds the value at each place; a hide shows nothing. `:places`
  holds, for each place the read stopped at, its row, its layer and its
  conflict."
  ([opts reader stack] (read-stack opts reader stack {}))
  ([opts reader stack points]
   (let [opts (with-defaults opts)
         {:keys [layers stopped-at]} (reached-layers opts reader stack)
         places (cover opts (map #(as-of % (get points [(:lane %) (:part %)])) layers))]
     (cond-> {:places places
              :shows (into {}
                           (keep (fn [[place {:keys [row]}]]
                                   (when (= :value (:state row)) [place row])))
                           places)}
       stopped-at (assoc :stopped-at stopped-at)))))

(defn view
  "The rows a read gives, as a map from a row to +1: what it shows and the rows
  of each conflict it gives."
  [{:keys [shows places]}]
  (into {}
        (map (fn [row] [row 1]))
        (concat (vals shows) (mapcat :conflict (vals places)))))

;; ## A part

(defn rows
  "Every row a layer holds, in its part's order."
  [layer]
  (sort-by :at (mapcat val (:cells layer))))

(defn read-part
  "A part read whole (law 35): all it ever said, what each place shows, and each
  conflict. Only for a reader who may see it now; nil for anyone else."
  [opts reader layer]
  (let [opts (with-defaults opts)]
    (when (sees? opts reader layer)
      (let [places (settle opts layer)]
        {:rows (vec (rows layer))
         :shows (into {}
                      (keep (fn [[place {:keys [row]}]]
                              (when (= :value (:state row)) [place row])))
                      places)
         :conflicts (into {}
                          (keep (fn [[place cell]]
                                  (when-let [c (conflict cell)] [place c])))
                          (:cells layer))}))))

(defn read-bytes
  "The bytes a row names, for a reader with see on the row's part (law 46)."
  [opts reader layer row-id held-bytes]
  (when (and (sees? (with-defaults opts) reader layer)
             (some #(= row-id (:id %)) (rows layer)))
    (get held-bytes row-id)))

;; ## A writer and a refused act

(defn told-to-writer
  "What a writer is told of the part that judged her act, whether she sees it or
  not (law 36): its limits, its rules that look only at the act, and the point
  she was judged at. A reader of the part is told every rule of it; its rows
  she reads by `read-part`. `controls` is the part's `{:lane :part :limits
  :rules}`, and `:base`, the base's `{:cap :global-rules}` at its newest
  point, which judge her too and are hers to learn, seeing or not (K277; the
  machine's `Line.hersToLearnAt`); anything else in it is not told."
  [opts writer {:keys [limits rules base] :as controls} judged-at]
  (let [opts (with-defaults opts)]
    (cond-> {:limits limits
             :rules (if (sees? opts writer controls)
                      (vec rules)
                      (filterv (complement (:reads-the-part? opts)) rules))
             :judged-at judged-at}
      base (assoc :base (select-keys base [:cap :global-rules])))))

(def receipt-keys
  "What a receipt of a refused act holds. No lane-wide number: not its position
  in the line (law 36)."
  [:act :verdict :word :place :judged-at :who])

(defn read-refused
  "A refused act, for its sender, the lane's owners and, for an agent's act,
  the person whose agent it is; nil for anyone else (law 40, law 60).

  Whose agent it is comes from `:agent-of`, a function of a party giving the
  person whose agent it is (nil for a person): a fact of the base that another
  build keeps (law 60). Where `opts` has none, no agent's person is known and
  the receipt goes to the sender and the owners only.

  An act is counted to the root of its lend (law 43), but its receipt does not
  follow the count (edition 4, D12; K336): a stored reaction or a run is
  nobody's agent, `:agent-of` gives nil for it, and the person at the root of
  the lend it stands on reads its refusal only as one of the three. A root
  carried on `refused` is never read here."
  [opts reader {:keys [lane who] :as refused}]
  (when (or (= reader who)
            ((:owner? opts) reader lane)
            (when-let [agent-of (:agent-of opts)]
              (let [person (agent-of who)]
                (and (some? person) (= reader person)))))
    (select-keys refused receipt-keys)))

(defn raise-refused
  "Law 40, \"she can raise it\" (K209, K277): whoever may read a receipt can
  raise it to the lane's owners. The raise carries the receipt as she reads it,
  so it holds no hidden count, and who raised it; nil for a reader who may not
  read the receipt. How the owners answer a raise is not this function's."
  [opts reader refused]
  (when-let [receipt (read-refused opts reader refused)]
    {:raise receipt :by reader :to [:owners (:lane refused)]}))
