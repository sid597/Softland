(ns softland.store.gate.sight
  "What a reader may see, as a rules edition answers it (laws 28, 35 to 37,
  40): whether a party may see a part, whether she owns the lane, and what a
  party holds there. Pure code.

  A read is no act and carries no stamp, so it is answered by the newest
  edition that its task holds (`R4/H-design.md`, section 8), which has these
  three functions under `:sight`. What stands and what it lets is build B's
  (`softland.store.gate.stands`), on the line as the join hands it to the
  judge: so a read and a verdict cannot part on a right.

  Each takes `rd` first, a function from a read of the seam's shapes to what
  it gave. Where a read is not made yet `rd` gives nil and notes it, the answer
  is thrown away, and the function is asked again when the read is there
  (`softland.store.read-path.lanes`). `(rd :waits?)` says whether one is
  missing so far, so that no more is read than the last answer needed.

  An asker is a party, or `:not-signed-in`: who holds nothing, and whom only
  what is given to `:anyone` reaches. To whoever signed in, an agent too, a
  give to either word for everyone reaches (the machine's `maySee`)."
  (:require [softland.store.gate.join :as join]
            [softland.store.gate.stands :as stands]))

(def first-look
  "How many of the latest permissions that may let a party see a part are read
  first. Mostly one of them does."
  16)

(def permissions-read
  "How many of them are read at most, for her and for everyone each, before
  the answer is `:too-many-permissions` and not a false no. What is ended by
  name is in no run, so only what still stands, and what fell with what it
  hangs on, counts here."
  256)

(defn- started [rd id] (rd [:entry [:started id]]))

(defn- items-up-from
  "What the judge would have read of these ids and of all that they hang on:
  a map from reads to what they gave, the form that `join/view` takes."
  [rd ids]
  (loop [[id & more] (seq ids) have {}]
    (cond
      (nil? id) have
      (contains? have [:entry [:started id]]) (recur more have)
      :else
      (let [it (started rd id)]
        (recur (if (:hangs it) (cons (:src it) more) more)
               (cond-> (assoc have [:entry [:started id]] it)
                 it (assoc [:entry [:ended id]] (rd [:entry [:ended id]])
                           [:entry [:narrowed id]] (rd [:entry [:narrowed id]]))))))))

(defn- line-for
  "The line that B reads, for this asker: one who has not signed in is not
  reached by what is given to whoever has."
  [have asker]
  (join/view (if (= :not-signed-in asker)
               (into {} (remove (fn [[_ it]] (and (map? it) (= :anyone-signed-in (:everyone-as it))))) have)
               have)))

(defn- seats [rd]
  (let [state (when-let [id (rd [:entry [:owners]])] (started rd id))]
    (:seats (second (second (:payload state))))))

(defn- ownerships-of
  "The ids of what a party owns the lane by: her seats in the owner state."
  [rd party]
  (keep #(when (= party (:person %)) (:id %)) (seats rd)))

(defn owner?
  "An owner reads every refused act of her lane (law 40)."
  [rd party]
  (boolean (seq (ownerships-of rd party))))

(defn sees
  "Whether an asker may see a part now: `:yes`, `:no`, or
  `:too-many-permissions`. With `:a-first-look` it reads no more than the first
  look, and says `:look-further` where that did not settle it: so that of
  several askers in one question none can make it dear for the others."
  [rd part asker & [how-far]]
  (let [pl [:part part]
        own (vec (ownerships-of rd asker))
        look (fn [most]
               (let [runs (for [h (distinct [asker :everyone])] (rd [:last [:sees h pl] most]))
                     have (items-up-from rd (into own (mapcat #(map second %)) runs))]
                 {:yes? (and (not (rd :waits?)) (#'stands/may-see-part? (:b-ctx (line-for have asker)) asker pl))
                  :more? (boolean (some #(= most (count %)) runs))}))
        {:keys [yes? more?]} (look first-look)]
    (cond yes? :yes
          (or (not more?) (rd :waits?)) :no
          (= :a-first-look how-far) :look-further
          :else (let [{:keys [yes? more?]} (look permissions-read)]
                  (cond yes? :yes more? :too-many-permissions :else :no)))))

(defn- as-told
  "A permission as a reader is told it: what it lets now, with what narrows it
  and all that it hangs on."
  [line {:keys [id kind holder everyone-as src hangs payload place]}]
  (let [[_ [word {:keys [part]}]] payload
        pl (if part [:part part] place)]
    (cond-> {:id id :kind kind :holder (or everyone-as holder) (if hangs :lent-from :given-from) src}
      (= :right word)
      (merge (let [r (#'stands/right-now (:b-ctx line) (get (:idx (:b-ctx line)) id) pl)]
               (cond-> {:part (second pl) :see (boolean (:see r)) :write (boolean (:write r)) :give (boolean (seq (:give r)))}
                 (:exact r) (assoc :exact (:exact r)))))
      (not= :right word) (assoc :to-make-lanes true))))

(defn held
  "What a party holds in the lane and the asker may see (law 28): her
  ownerships, and of her latest `most` permissions those that stand, the
  latest first. The holder can be a word for everyone. `:more` says that she
  has permissions before those. A giver is not told it: to her it would be a
  count of what others gave (law 36)."
  [rd holder asker most]
  (let [everyone? (contains? #{:anyone :anyone-signed-in} holder)
        found (rd [:last [:holds (if everyone? :everyone holder)] (inc (long most))])
        run (take most found)
        own (ownerships-of rd asker)]
    {:held (vec
            (concat
             (for [{:keys [id person weight]} (seats rd) :when (= person holder)] {:id id :kind :ownership :holder person :weight weight})
             (keep (fn [[_ id]]
                     (let [it (started rd id)
                           have (items-up-from rd (concat [id (:src it)] own))
                           line (when-not (rd :waits?) (line-for have asker))]
                       (when (and line (get (:by-id line) id) (or (not everyone?) (= holder (:everyone-as it)))
                                  ((:stands? line) id) (stands/sees-item? (:seen line) asker id))
                         (as-told line it))))
                   run)))
     :more (and (< (long most) (count found)) (or everyone? (= holder asker) (boolean (seq own))))}))

(defn limit
  "The limit in force on a part, or nil: what judges a writer is hers to learn
  (law 36)."
  [rd part]
  (let [pl [:part part] latest [:entry [:slot :limit pl [0 0]]] id (rd latest)]
    (#'join/limit-value {latest id [:entry [:started id]] (when id (started rd id))} pl)))

(def edition-1 {:sees sees :owner? owner? :held held :limit limit})
