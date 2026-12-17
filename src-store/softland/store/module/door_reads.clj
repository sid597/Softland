(ns softland.store.module.door-reads
  "What the door reads of the store: three query topologies. It requires
  Rama. Each is one turn on the lane's task, so all that one of them gives
  stood there together.

    door-read         [lane] -> {:depot :base-point :rules-edition
                                 :pace-of-making-lanes :door-distances
                                 :ways}
    depot-of-lane     [lane] -> the word of the lane's depot
    answer-by-act-id  [lane act-id] -> nil, or {:verdict :reason :stamp
                                                :time :digest}

  `door-read` is the door's one read before a send (`R4/H-design.md`, 4.3).
  `:base-point` is how far that task's copy of the base is whole: an act
  stamped with it can be judged there at once. The read has to be made on the
  task of the act's own lane: another task can be ahead. The two numbers of
  the policy that a door paces by (laws 49, 55, 58) are as of that point,
  nil while the base has set none. So are `:ways`, the base's live sign-in
  ways, in the order they were added, each `{:id <the way's id> :word <the
  value its piece of the policy was given>}`, and none while it has none
  (17 December, `R5/H-design-note.md`; H4m). A copy of the base made before
  H4m holds no such entry and gives none: such a store is made again from
  its depots.

  `answer-by-act-id` reads the record of ids. It gives nil for an act that is
  not judged: none has come, or it waits in its lane
  (`softland.store.module.waiting`). The digest is of what was
  sent, so the door tells the same act from another thing under its id. A
  thing that the gate refused for its form holds no id; its sender reads the
  word from the entry that the gate keeps beside, which another thing under
  that id, once judged, stands before. `:stamp` is the point the act was
  judged at. It says no position in the line (law 36: a writer who cannot see
  a part learns what judged her and no more)."
  (:require [com.rpl.rama :refer :all]
            [com.rpl.rama.path :refer :all]
            [softland.store.door.additions :as additions]
            [softland.store.gate.rules :as rules]
            [softland.store.record.keys :as keys]))

(defn depot-word
  "The depot of a lane, from its id; nil for what is no lane. No act
  changes a lane's depot in this build."
  [lane]
  (when (uuid? lane) (additions/depot-at-making lane)))

(defn on-base-gate? [lane] (= :microbatch (depot-word lane)))

(defn- edition-in [named] (rules/newest (rules/table named)))

(defn- read-of [lane base-point edition pace distances ways]
  {:depot (depot-word lane) :base-point base-point :rules-edition edition
   :pace-of-making-lanes pace :door-distances distances :ways (vec ways)})

(defn- answer-of
  "The answer in the form that the door compares (`softland.store.door.words/
  answer`), from the entry of the record of ids or, with none, from the
  entry of a thing refused for its form."
  [held form]
  (cond
    held (let [v (:verdict held)]
           (merge {:verdict (if (= :taken v) :accepted :refused) :stamp (:point held) :time (:time held) :digest (:digest held)}
                  (when-not (= :taken v) {:reason (second v)})
                  (select-keys held [:limit])))
    form {:verdict :refused :reason (:word form) :time (:time form) :digest (:digest form)}))

(defn- form-key [lane act-id] (keys/under-lane lane [:form act-id]))

(defn add-to
  "What must hold: the module has both gates, whose tables these read, and
  `rules` is the name that the lanes' gate was given."
  [topologies {:keys [rules]}]
  (<<query-topology topologies "door-read" [*lane :> *read]
    (|hash *lane)
    (local-select> [(keypath keys/point-key) (sorted-map-range-to-end 1)] $$copy :> *last)
    (keys/last-number *last :> *point)
    (local-select> [(keypath (keys/copy-key [:pace])) (sorted-map-range-to *point {:max-amt 1 :inclusive? true})] $$copy :> *pace)
    (local-select> [(keypath (keys/copy-key [:distances])) (sorted-map-range-to *point {:max-amt 1 :inclusive? true})] $$copy :> *distances)
    (local-select> [(keypath (keys/copy-key [:ways-with-words])) (sorted-map-range-to *point {:max-amt 1 :inclusive? true})] $$copy :> *ways)
    (edition-in rules :> *edition)
    (read-of *lane *point *edition (keys/one-value *pace) (keys/one-value *distances) (keys/one-value *ways) :> *read)
    (|origin))

  (<<query-topology topologies "depot-of-lane" [*lane :> *depot]
    (|hash *lane)
    (depot-word *lane :> *depot)
    (|origin))

  (<<query-topology topologies "answer-by-act-id" [*lane *act-id :> *answer]
    (|hash *lane)
    (keys/act-key *lane *act-id :> *id-key)
    (form-key *lane *act-id :> *form-key)
    (<<if (on-base-gate? *lane)
      (local-select> (keypath *id-key) $$microbatch-ids :> *held)
      (local-select> (keypath *form-key) $$microbatch-entries :> *form)
     (else>)
      (local-select> (keypath *id-key) $$streaming-ids :> *held)
      (local-select> (keypath *form-key) $$streaming-entries :> *form))
    (answer-of *held *form :> *answer)
    (|origin)))

(defn base-point-reader
  "What a door is opened with as `:base-point` (`softland.store.door/open`):
  a function from a lane to the base point that the lane's own task holds.
  One round trip."
  [cluster module-name]
  (let [read (foreign-query cluster module-name "door-read")]
    (fn [lane] (:base-point (foreign-invoke-query read lane)))))
