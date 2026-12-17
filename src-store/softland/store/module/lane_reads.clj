(ns softland.store.module.lane-reads
  "What a reader asks of one lane: the query topology

    ask-a-lane  [lane question] -> answer

  It requires Rama. The questions and the answers are
  `softland.store.read-path.lanes`'s; here are only the reads that it wants,
  made against the tables of the lane's gate. One turn on the lane's task,
  with no partitioner, no yield and no read that may yield between its first
  read and its last: so whether she may see and what she is given are of one
  point of the line.

  This is the one place that reads a gate's index. As in the gates' walk
  (`softland.store.module.walk`), each read of a run says how many entries it
  takes, and none of the judge's keys is named."
  (:require [com.rpl.rama :refer :all]
            [com.rpl.rama.path :refer :all]
            [softland.store.module.door-reads :as door-reads]
            [softland.store.module.walk :as walk]
            [softland.store.read-path.lanes :as lanes]
            [softland.store.record.keys :as keys]))

(deframafn look-at
  "One read, at an address of `softland.store.record.keys/address-of-a-question`."
  [$$ids $$line $$entries $$runs $$index $$copy *address]
  (identity *address :> [*table *key *n])
  (<<cond
    (case> (= *table :index-from))
    (identity *n :> [*from *most])
    (local-select> [(keypath *key) (sorted-map-range-from *from *most)] $$index :> *some)
    (keys/texts-first *some :> *value)

    (case> (= *table :index-back))
    (identity *n :> [*to *most])
    (local-select> [(keypath *key) (sorted-map-range-to *to *most)] $$index :> *some)
    (keys/texts-back *some :> *value)

    (case> (= *table :row))
    (local-select> (keypath *key *n) $$line :> *value)

    (default>)
    (walk/read-at $$ids $$line $$entries $$runs $$copy *address :> *value))
  (:> *value))

(deframafn answer-from
  "The answer of one gate's tables."
  [$$ids $$line $$entries $$runs $$index $$copy *begun]
  (loop<- [*state *begun :> *settled]
    (lanes/addresses *state :> *wanted)
    (<<if (empty? *wanted)
      (:> *state)
     (else>)
      (loop<- [*todo *wanted *got [] :> *round]
        (<<if (empty? *todo)
          (:> *got)
         (else>)
          (first *todo :> *address)
          (look-at $$ids $$line $$entries $$runs $$index $$copy *address :> *value)
          (continue> (rest *todo) (conj *got *value))))
      (continue> (lanes/resume *state *round))))
  (lanes/answer *settled :> *answer)
  (:> *answer))

(defn add-to
  "What must hold: the module has both gates, and `rules` is the name that
  they were given."
  [topologies {:keys [rules]}]
  (<<query-topology topologies "ask-a-lane" [*lane *question :> *answer]
    (|hash *lane)
    (lanes/begin rules *lane *question :> *begun)
    (<<if (door-reads/on-base-gate? *lane)
      (answer-from $$microbatch-ids $$microbatch-line $$microbatch-entries $$microbatch-runs $$microbatch-index $$copy *begun :> *answer)
     (else>)
      (answer-from $$streaming-ids $$streaming-line $$streaming-entries $$streaming-runs $$streaming-index $$copy *begun :> *answer))
    (|origin)))
