(ns twonode.module
  "The stand-in module of probe 4 (`probe.gate`, `probe.p4-tasks`), written
  again so that it can run in the worker processes of a real cluster.

  The dataflow is the stand-in's: a base's gate (microbatch) that gives each
  record of the base the next base point and writes, on every task, the
  record's piece at that point and one entry of the run \"point\"; a lanes'
  gate (stream) that reads on its lane's task how far that copy is whole and
  the act's piece as of its stamp; the door's read (a query on the lane's
  task); and tables that nothing writes, to make up the design's 13.

  What differs from `probe.gate`, and why:

  - No state outside Rama. The in-process probes kept a journal and the
    guard's mode in atoms of the one JVM. Here the module's code runs in
    worker processes on two nodes, and the hand that measures is a third
    process.
  - The run \"point\" keeps, for each base point, the wall-clock millisecond
    at which THIS task wrote its copy, where the stand-in kept the record's
    number. The hand reads it afterwards to say when every task had written.
    The three processes are on one machine and so read one clock. A time
    taken inside a topology is not the same on a second attempt: it is an
    instrument of the probe, and no part of a design.
  - The guard counts and never throws: an answer says whether its stamp was
    ahead of the copy.
  - `Q11` is the lanes' gate with one line written to a file of the worker
    for every attempt of an act, for question 11 (the order of a lane's acts
    when a batch fails).

  A probe, not a design: no table, name or form here is a proposal for the
  store. It requires nothing outside this folder, and nothing of Rama's test
  namespace, which a worker need not have."
  (:require [com.rpl.rama :refer :all]
            [com.rpl.rama.ops :as ops]
            [com.rpl.rama.path :refer :all]))

;; ---- pure -------------------------------------------------------------------

(def n-keys "The number of pieces that the base's records write, in turn." 16)

(defn key-name [j] (format "k-%02d" j))

(defn base-record
  "The i-th record of the base, from 1: it writes piece (i mod n-keys) to i."
  [i]
  {:lane "base" :i i :key (key-name (mod i n-keys)) :val i})

(defn tail-point
  "Takes what a select of the last entry of a run gave (a sorted map of at
  most one entry, or nil). Gives its point, or 0."
  [m]
  (if (seq m) (long (key (first m))) 0))

(defn tail-entry
  "Takes what a select of at most one entry of a run gave. Gives [point
  value], or nil."
  [m]
  (when (seq m) (let [e (first m)] [(long (key e)) (val e)])))

(defn ahead? [stamp whole] (> (long stamp) (long whole)))

(defn now-ms [] (System/currentTimeMillis))

;; ---- the attempts of question 11, kept in a file of the worker ------------------

(defonce ^{:doc "The writer of this worker's file of attempts, made at the first attempt."}
  attempts-writer (atom nil))

(defn- attempts-file []
  (str (System/getProperty "rama.home" "/tmp") "/logs/q11-attempts-" (.pid (java.lang.ProcessHandle/current)) ".txt"))

(defn attempt!
  "Writes one line for one attempt of an act: the nanosecond clock, the
  wall-clock millisecond, the task, the lane, the id, whether the act had
  its answer already, and the number this attempt gives it. The line is
  written when the event runs; the event's rows may still be dropped."
  [task lane id seen n]
  (let [^java.io.Writer w (or @attempts-writer
                              (locking attempts-writer
                                (or @attempts-writer
                                    (reset! attempts-writer
                                            (java.io.BufferedWriter. (java.io.FileWriter. ^String (attempts-file) true))))))]
    (locking w
      (.write w (str (System/nanoTime) " " (System/currentTimeMillis) " " task " " lane " " id " " (if seen "seen" "new") " " n "\n"))
      (.flush w)))
  nil)

;; ---- the gates ----------------------------------------------------------------

(defn add-base-gate
  "Adds the microbatch topology `base-gate` and its tables. What must hold:
  the module has a depot `*base`."
  [topologies]
  (let [mb (microbatch-topology topologies "base-gate")]
    (declare-pstate mb $$copy {String (map-schema Long Object {:subindex? true})})
    (declare-pstate mb $$base-points {Long Long})
    (declare-pstate mb $$base-last {String Long})
    (<<sources mb
      (source> *base {:start-from :beginning} :> %batch)
      (%batch :> {:keys [*i *key *val]})
      (local-select> (keypath *i) $$base-points :> *seen)
      (<<if (nil? *seen)
        (local-select> [(keypath "last") (nil->val 0)] $$base-last :> *was)
        (inc *was :> *p)
        (local-transform> [(keypath "last") (termval *p)] $$base-last)
        (local-transform> [(keypath *i) (termval *p)] $$base-points)
        (|all)
        (local-transform> [(keypath *key *p) (termval *val)] $$copy)
        (now-ms :> *ms)
        (local-transform> [(keypath "point" *p) (termval *ms)] $$copy)))))

(defn add-lanes-gate
  "Adds the stream topology `lanes-gate` and its tables. What must hold: the
  module has a depot `*acts`, and the base's gate with `$$copy`. With
  `journal?` every attempt writes its line (question 11)."
  [topologies journal?]
  (let [s (stream-topology topologies "lanes-gate")]
    (declare-pstate s $$answers {String Object})
    (declare-pstate s $$last {String Long})
    (<<sources s
      (source> *acts {:start-from :beginning :retry-mode :all-after} :> {:keys [*lane *id *stamp *key]})
      (ops/current-task-id :> *at)
      (local-select> (keypath *id) $$answers :> *seen)
      (<<if (nil? *seen)
        (local-select> [(keypath "point") (sorted-map-range-to-end 1)] $$copy :> *tail0)
        (tail-point *tail0 :> *whole)
        (ahead? *stamp *whole :> *ahead)
        (local-select> [(keypath *key) (sorted-map-range-to *stamp {:max-amt 1 :inclusive? true})] $$copy :> *found)
        (local-select> [(keypath *key) (sorted-map-range-to-end 1)] $$copy :> *key-tail)
        (local-select> [(keypath "point") (sorted-map-range-to-end 1)] $$copy :> *tail1)
        (local-select> [(keypath *lane) (nil->val 0)] $$last :> *n0)
        (inc *n0 :> *n)
        (<<if journal? (attempt! *at *lane *id false *n))
        (local-transform> [(keypath *lane) (termval *n)] $$last)
        ;; in three maps: a call with 20 arguments from the dataflow fails
        ;; at run time (probe 1, first run)
        (hash-map :n *n :stamp *stamp :key *key :task *at :> *a1)
        (tail-entry *found :> *read)
        (tail-point *tail1 :> *whole-after)
        (tail-entry *key-tail :> *key-tail-entry)
        (hash-map :read *read :whole *whole :whole-after *whole-after :key-tail *key-tail-entry :ahead *ahead :> *a2)
        (merge *a1 *a2 :> *answer)
        (local-transform> [(keypath *id) (termval *answer)] $$answers)
        (else>)
        (<<if journal? (attempt! *at *lane *id true -1))))))

(defn add-door-read
  "Adds the query topology `door-read`: on the lane's task, how far the copy
  of the base there is whole."
  [topologies]
  (<<query-topology topologies "door-read" [*lane :> *res]
    (|hash *lane)
    (local-select> [(keypath "point") (sorted-map-range-to-end 1)] $$copy :> *tail)
    (ops/current-task-id :> *t)
    (hash-map :whole (tail-point *tail) :task *t :> *res)
    (|origin)))

(defn add-ping
  "Adds a depot `*ping`, a stream topology `ping` and the table `$$here`,
  which holds each task's own number, so that a client can find a key that
  lands on a given task."
  [setup topologies]
  (declare-depot setup *ping :random)
  (let [s (stream-topology topologies "ping")]
    (declare-pstate s $$here {String Object})
    (<<sources s
      (source> *ping :> *p)
      (|all)
      (ops/current-task-id :> *t)
      (local-transform> [(keypath "task") (termval *t)] $$here))))

(defmacro declare-idle
  "Declares `n` tables that nothing writes on the topology `topo`: by turns
  a top-level map of plain rows and one of subindexed runs."
  [topo prefix n]
  `(do ~@(for [i (range n)]
           (let [sym (symbol (str "$$" prefix i))]
             (if (even? i)
               `(declare-pstate ~topo ~sym {String Object})
               `(declare-pstate ~topo ~sym {String (map-schema Long Object {:subindex? true})}))))))

;; The stand-in with 6 tables and one microbatch topology, as the design has.
(defmodule Sized0 [setup topologies]
  (declare-depot setup *base (hash-by :lane))
  (declare-depot setup *acts (hash-by :lane))
  (add-ping setup topologies)
  (add-base-gate topologies)
  (add-lanes-gate topologies false)
  (add-door-read topologies))

;; The stand-in with 7 more tables that nothing writes (13 in all: what the
;; design page counts), on two more topologies, one stream and one microbatch.
(defmodule Sized7 [setup topologies]
  (declare-depot setup *base (hash-by :lane))
  (declare-depot setup *acts (hash-by :lane))
  (add-ping setup topologies)
  (add-base-gate topologies)
  (add-lanes-gate topologies false)
  (add-door-read topologies)
  (let [idle-mb (microbatch-topology topologies "idle-mb")
        idle-s (stream-topology topologies "idle-s")]
    (declare-idle idle-mb "idlemb" 3)
    (declare-idle idle-s "idles" 4)
    (<<sources idle-s (source> *ping :> *p) (identity *p :> *x))
    (<<sources idle-mb (source> *ping :> %b) (%b :> *y))))

;; Question 11: the 6 tables, and a line in a file of the worker for every
;; attempt of an act.
(defmodule Q11 [setup topologies]
  (declare-depot setup *base (hash-by :lane))
  (declare-depot setup *acts (hash-by :lane))
  (add-ping setup topologies)
  (add-base-gate topologies)
  (add-lanes-gate topologies true)
  (add-door-read topologies))
