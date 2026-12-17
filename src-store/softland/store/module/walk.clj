(ns softland.store.module.walk
  "The walk of one arrival, `decide`, for both gates: it drives the seam
  (`softland.store.gate.seam`) against a gate's tables. It requires Rama.

  One event on the lane's task (`R4/H-design.md`, section 4.1). From the
  first read to the last write there is no partitioner, no yield, no read
  that may yield, no append, no clock and no made id, and no change to this
  file may add one: the reads and the writes of one act are whole only
  because nothing comes between them.

  It knows seven tables and the shapes of a read, and none of the judge's
  keys: what is read and written is the seam's to say, and
  `softland.store.record.keys` says where it lands. So the gates and the
  record in memory cannot decide apart, and a new key of the judge changes
  nothing here."
  (:require [com.rpl.rama :refer :all]
            [com.rpl.rama.path :refer :all]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as seam]
            [softland.store.record.keys :as keys]))

(deframafn read-at
  "One read, at an address of `softland.store.record.keys/address`."
  [$$ids $$line $$entries $$runs $$copy *address]
  (identity *address :> [*table *key *n])
  (<<cond
    (case> (= *table :entry))
    (local-select> (keypath *key) $$entries :> *value)

    (case> (= *table :copy))
    (local-select> [(keypath *key) (sorted-map-range-to *n {:max-amt 1 :inclusive? true})] $$copy :> *some)
    (keys/one-value *some :> *value)

    (case> (= *table :last))
    (local-select> [(keypath *key) (sorted-map-range-to-end *n)] $$runs :> *some)
    (keys/pairs-last *some :> *value)

    (case> (= *table :first))
    (local-select> [(keypath *key) (sorted-map-range-from-start *n)] $$runs :> *some)
    (keys/pairs-first *some :> *value)

    (case> (= *table :at-or-below))
    (local-select> [(keypath *key) (sorted-map-range-to *n {:max-amt 1 :inclusive? true})] $$runs :> *some)
    (keys/one-pair *some :> *value)

    (case> (= *table :ids))
    (local-select> (keypath *key) $$ids :> *value)

    (case> (= *table :line-end))
    (local-select> [(keypath *key) (sorted-map-range-to-end 1)] $$line :> *some)
    (keys/number-after *some :> *value)

    (default>)
    (local-select> [(keypath *key) (sorted-map-range-to-end 1)] $$copy :> *some)
    (keys/last-number *some :> *value))
  (:> *value))

(deframaop put-at
  "One write, at a place of `softland.store.record.keys/placed`. No write
  reads first, but a stray's count."
  [$$ids $$line $$things $$entries $$runs $$index *placed]
  (identity *placed :> [*table *key *n *value])
  (<<cond
    (case> (and> (= *table :entry) (nil? *value)))
    (local-transform> [(keypath *key) NONE>] $$entries)

    (case> (= *table :entry))
    (local-transform> [(keypath *key) (termval *value)] $$entries)

    (case> (and> (= *table :run) (nil? *value)))
    (local-transform> [(keypath *key *n) NONE>] $$runs)

    (case> (= *table :run))
    (local-transform> [(keypath *key *n) (termval *value)] $$runs)

    (case> (and> (= *table :index) (nil? *value)))
    (local-transform> [(keypath *key *n) NONE>] $$index)

    (case> (= *table :index))
    (local-transform> [(keypath *key *n) (termval *value)] $$index)

    (case> (= *table :line))
    (local-transform> [(keypath *key *n) (termval *value)] $$line)

    (case> (= *table :things))
    (local-transform> [(keypath *key *n) (termval *value)] $$things)

    (case> (= *table :ids))
    (local-transform> [(keypath *key) (termval *value)] $$ids)

    (default>)
    (local-transform> [(keypath *key) (nil->val 0) (term inc)] $$entries))
  (:>))

(defn begun
  "An arrival at the gate, with nothing read yet. `rules` names the table of
  editions, `base?` says which gate it is."
  [rules base? thing]
  (seam/begin (rules/gate rules base?) thing))

(defn not-judged?
  "Whether what `decide` gave says that the record cannot be judged yet."
  [settled]
  (map? settled))

(deframafn decide
  "Judges an arrival, from what `begun` gave. Emits once: the places of what
  the act copies to every task, none for any arrival but an act of the base
  that made a base point; or, for a record that cannot be judged yet and for
  which nothing was written, its outcome (`not-judged?`)."
  [$$ids $$line $$things $$entries $$runs $$index $$copy *begun]
  (loop<- [*state *begun :> *settled]
    (keys/addresses *state :> *wanted)
    (<<if (empty? *wanted)
      (:> *state)
     (else>)
      (loop<- [*todo *wanted *got [] :> *round]
        (<<if (empty? *todo)
          (:> *got)
         (else>)
          (first *todo :> *address)
          (read-at $$ids $$line $$entries $$runs $$copy *address :> *value)
          (continue> (rest *todo) (conj *got *value))))
      (continue> (seam/resume *state *round))))
  (seam/outcome *settled :> *outcome)
  (keys/placed-all (get *outcome :puts) :> *puts)
  (loop<- [*left *puts :> *written]
    (<<if (empty? *left)
      (:> true)
     (else>)
      (first *left :> *placed)
      (put-at $$ids $$line $$things $$entries $$runs $$index *placed)
      (continue> (rest *left))))
  (<<if (= :waits (first (get *outcome :answer)))
    (identity *outcome :> *settled-as)
   (else>)
    (keys/placed-all (get *outcome :copies) :> *settled-as))
  (:> *settled-as))
