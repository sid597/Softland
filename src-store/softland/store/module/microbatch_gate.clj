(ns softland.store.module.microbatch-gate
  "The base's gate: a microbatch topology over `*microbatch-depot`, for the
  acts of the base. It requires Rama.

  An act is judged in one event on the base's task
  (`softland.store.module.walk`), at its own position: from the base's own
  tables as they stand when it comes, so this gate never reads the copy and
  has no guard on it. A taken act that changed the policy or a person's
  record made the next base point. Only then, and after the last write of
  the act, the gate goes to every task and writes there what the act
  changed, under that point: the deciding task too, since a lane can live on
  the base's own task.

  The copies of one act and its point are one event on each task, and a
  batch becomes visible on a task at once; so a lanes' gate sees a copy
  whole up to its last point, and never a point without its values. Two
  tasks do not commit at one moment: a lane on one can hold a point some
  milliseconds before a lane on another.

  Failure. When anything throws in a batch, Rama sets every table of this
  topology back to what it was before the batch, on every task, and runs the
  same records again. They write the same entries under the same points: a
  base point counts the base's own acts, and nothing of an attempt is in
  it.

  A record at a rules edition that the module does not hold cannot be judged.
  Its batch is failed and run again, so the base stands still until a module
  that holds the edition is deployed. It is failed without a throw, which
  would end the worker and with it the lanes' gate.

  An append acked at `:append-ack` is in the depot and may not be judged
  yet."
  (:require [com.rpl.rama :refer :all]
            [com.rpl.rama.ops :as ops]
            [com.rpl.rama.path :refer :all]
            [softland.store.gate.seam :as seam]
            [softland.store.module.walk :as walk]
            [softland.store.record.tables :as tables])
  (:import [java.util.concurrent CompletableFuture]))

(defn never
  "A future that no one completes. Rama fails the batch that waits for it when
  its time is up."
  [_settled]
  (CompletableFuture.))

(defn add-to
  "What must hold: the module has `*microbatch-depot`, or a mirror of one
  under that name, partitioned by the thing's `:lane`, and `rules` names a
  table of editions. `hop?` is as in the lanes' gate.

  The steps after the judged act stand in both sources and in no operation
  of their own: a table that is an argument of an operation cannot cross a
  partitioner (Rama then tries to send the table)."
  [topologies {:keys [rules hop?]}]
  (let [gate (microbatch-topology topologies "microbatch-gate")]
    (declare-pstate gate $$microbatch-ids tables/ids)
    (declare-pstate gate $$microbatch-line tables/line)
    (declare-pstate gate $$microbatch-things tables/things)
    (declare-pstate gate $$microbatch-entries tables/entries)
    (declare-pstate gate $$microbatch-runs tables/runs)
    (declare-pstate gate $$microbatch-index tables/index)
    (declare-pstate gate $$copy tables/copy)
    (if hop?
      (<<sources gate
        (source> *microbatch-depot {:start-from :beginning} :> %things)
        (%things :> *thing)
        (seam/lane-of *thing :> *lane)
        (|hash *lane)
        (walk/decide $$microbatch-ids $$microbatch-line $$microbatch-things $$microbatch-entries $$microbatch-runs
                     $$microbatch-index $$copy (walk/begun rules true *thing) :> *settled)
        (<<cond
          (case> (walk/not-judged? *settled))
          (completable-future> (never *settled) :> *never)

          (case> (seq *settled))
          (|all)
          (ops/explode *settled :> [_ *key *base-point *value])
          (local-transform> [(keypath *key *base-point) (termval *value)] $$copy)))
      (<<sources gate
        (source> *microbatch-depot {:start-from :beginning} :> %things)
        (%things :> *thing)
        (walk/decide $$microbatch-ids $$microbatch-line $$microbatch-things $$microbatch-entries $$microbatch-runs
                     $$microbatch-index $$copy (walk/begun rules true *thing) :> *settled)
        (<<cond
          (case> (walk/not-judged? *settled))
          (completable-future> (never *settled) :> *never)

          (case> (seq *settled))
          (|all)
          (ops/explode *settled :> [_ *key *base-point *value])
          (local-transform> [(keypath *key *base-point) (termval *value)] $$copy))))))
