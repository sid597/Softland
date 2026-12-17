(ns softland.store.module.streaming-gate
  "The lanes' gate: the topology over `*streaming-depot`, for the acts of
  every lane but the base. It requires Rama.

  One record is one event on its lane's task (`softland.store.module.walk`).
  The gate is the one writer of its tables, and reads the base's copy, which
  the base's gate writes on every task. An act that it cannot judge yet waits
  in its lane (`softland.store.module.waiting`); the gate fails no record of
  its own will.

  In a store it is a stream topology. What one event wrote is visible whole or
  not at all. Rama runs a record again when its batch failed or its worker went
  down, with what stands behind it on its partition (`:all-after`); one whose
  rows were committed is found in the record of ids and writes nothing.

  A lane's acts are judged in their order in the depot. That rests on no event
  of this gate ever waiting for anything: Rama fails a batch that holds such
  an event after 5 seconds, keeps the worker, and runs the record again after
  later ones of its lane. A slow event keeps the order (4 seconds each, in
  process), and so did batches that failed for want of a copy on another node
  (`R4/night/two-nodes.md`, question 11).

  An append acked at `:ack` was processed here: its answer is visible, or its
  act waits."
  (:require [com.rpl.rama :refer :all]
            [softland.store.gate.seam :as seam]
            [softland.store.module.waiting :as waiting]
            [softland.store.record.tables :as tables]))

(defn add-to
  "What must hold: the module has `*streaming-depot`, or a mirror of one
  under that name, partitioned by the thing's `:lane`; the base's gate, whose
  table `$$copy` is; and `rules`, the name of a table of editions.

  `hop?` is for a second run on another number of tasks: a mirrored
  partition is then not on its lanes' tasks, so each record goes to its
  lane's task before the first read. That run is a microbatch topology, which
  fails and runs again whole: behind a hop a stream's failed record is run
  again after later ones of its lane."
  [setup topologies {:keys [rules hop?]}]
  (declare-tick-depot setup *waiting-tick waiting/wake-every-ms)
  (let [gate (if hop? (microbatch-topology topologies "streaming-gate") (stream-topology topologies "streaming-gate"))]
    (declare-pstate gate $$streaming-ids tables/ids)
    (declare-pstate gate $$streaming-line tables/line)
    (declare-pstate gate $$streaming-things tables/things)
    (declare-pstate gate $$streaming-entries tables/entries)
    (declare-pstate gate $$streaming-runs tables/runs)
    (declare-pstate gate $$streaming-index tables/index)
    (declare-pstate gate $$streaming-waiting tables/waiting)
    (declare-pstate gate $$streaming-waiting-lanes tables/waiting-lanes)
    (if hop?
      (<<sources gate
        (source> *streaming-depot {:start-from :beginning} :> %things)
        (%things :> *thing)
        (seam/lane-of *thing :> *lane)
        (|hash *lane)
        (waiting/arrive $$streaming-ids $$streaming-line $$streaming-things $$streaming-entries $$streaming-runs
                        $$streaming-index $$copy $$streaming-waiting $$streaming-waiting-lanes rules *thing)

        (source> *waiting-tick :> %tick)
        (%tick)
        (|all)
        (waiting/wake $$streaming-ids $$streaming-line $$streaming-things $$streaming-entries $$streaming-runs
                      $$streaming-index $$copy $$streaming-waiting $$streaming-waiting-lanes rules))
      (<<sources gate
        (source> *streaming-depot {:start-from :beginning :retry-mode :all-after} :> *thing)
        (waiting/arrive $$streaming-ids $$streaming-line $$streaming-things $$streaming-entries $$streaming-runs
                        $$streaming-index $$copy $$streaming-waiting $$streaming-waiting-lanes rules *thing)

        (source> *waiting-tick {:retry-mode :none})
        (|all)
        (waiting/wake $$streaming-ids $$streaming-line $$streaming-things $$streaming-entries $$streaming-runs
                      $$streaming-index $$copy $$streaming-waiting $$streaming-waiting-lanes rules)))))
