(ns softland.store.module
  "The Rama module `Store`: its two depots of acts, the two gates, the door's
  reads and the readers'. It requires Rama. For a client the module's name is
  `(get-module-name Store)`.

  The depots hold every thing sent, as it was sent, with the door's five
  stamps; what a gate decided is in the gate's tables and in no depot. No
  topology appends to a depot and none is trimmed. Both partition by the
  hash of the thing's `:lane`, so a lane's acts are in one partition, in the
  order they were appended, on the task where its gate judges them.

  Every table is a function of the two depots and the code: a second module
  over the same depots makes the same tables (law 4; `src-store/MODEL.md` says
  how to start one).

  The number of tasks is the launch's to give and stands nowhere here. Rama
  cannot change it for a module that runs.

  An operator counts strays, the things with no line at a gate, by task:
  `strays no-lane` and `strays lane-of-the-other-gate` in `$$streaming-entries`
  and `$$microbatch-entries`. The lanes' gate's count is \"at least\": after a
  worker went down Rama runs again what it had not checkpointed, and a stray
  among it is counted twice. It is the one number of the tables that a second
  run can give otherwise."
  (:require [com.rpl.rama :refer :all]
            [softland.store.gate.rules :as rules]
            [softland.store.module.door-reads :as door-reads]
            [softland.store.module.lane-reads :as lane-reads]
            [softland.store.module.microbatch-gate :as microbatch-gate]
            [softland.store.module.streaming-gate :as streaming-gate]))

(def pushes-on-one-table
  "How many pushes Rama opens on one table on one task before it refuses the
  next; its own default is 1,000. Every table of the gates gets it, as none
  names its own. A deployment can set another. The read path opens fewer
  (`softland.store.read-path.query/default-numbers`)."
  20000)

(def given
  "What a module is made with. `:rules` names the table of rules editions.
  `:hop?` is true only for a second run on another number of tasks."
  {:rules rules/editions-name :hop? false})

(defn add-base-gate
  "The base's gate, with the copy on every task. A table of editions with a
  gap throws here, so the launch ends before a task runs."
  [setup topologies given]
  (rules/checked (:rules given))
  (set-launch-module-dynamic-option! setup "pstate.proxy.limit" pushes-on-one-table)
  (microbatch-gate/add-to topologies given))

(defn add-lanes-gate
  "The lanes' gate and what the door reads. It needs the base's gate. On a
  second run it can be added later, when the base's gate has read its depot to
  the end; started at once, its acts wait for the base's points."
  [setup topologies given]
  (rules/checked (:rules given))
  (streaming-gate/add-to setup topologies given)
  (door-reads/add-to topologies given))

(defn add-the-reads
  "What a reader asks of a lane. It needs both gates."
  [topologies given]
  (lane-reads/add-to topologies given))

(defn add-gates-and-reads
  "Everything but the depots. What must hold: the module has a depot, or a
  mirror of one, under each of the names `*streaming-depot` and
  `*microbatch-depot`, partitioned by the thing's `:lane`."
  ([setup topologies] (add-gates-and-reads setup topologies given))
  ([setup topologies given]
   (add-base-gate setup topologies given)
   (add-lanes-gate setup topologies given)
   (add-the-reads topologies given)))

;; `defmodule` takes no docstring; it is set below.
(defmodule Store [setup topologies]
  (declare-depot setup *streaming-depot (hash-by :lane))
  (declare-depot setup *microbatch-depot (hash-by :lane))
  (add-gates-and-reads setup topologies))

(alter-meta! #'Store assoc
             :doc "The store's module: the two depots of acts, the two gates, the
  door's reads and the readers'.")
