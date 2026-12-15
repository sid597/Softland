(ns probe.gate
  "The stand-in gates that the probes of 15 December 2026 run, on Rama 1.6.0
  in-process, and the hand that feeds them and reads them.

  The question behind the probes. Brief H's design has a lanes' gate (a
  stream topology) that judges an act on its lane's task and reads there,
  as of the base point the door stamped on the act, a copy of the base that
  the base's gate (a microbatch topology) writes on every task. Which of the
  Rama claims under that hold when run?

  The base's gate. A microbatch topology `base-gate` over a depot `*base`
  declared `(hash-by :lane)`. A record is {:lane \"base\" :i :key :val}. On
  the base's task it gives the record the next base point p (the count of
  the base's records so far, plus one) and keeps i -> p. Then `|all`, and on
  every task, the deciding one too, it writes into `$$copy`:

      key      -> p -> val        the piece's value from point p on
      \"point\" -> p -> i          one entry for each base point

  Both runs are subindexed maps sorted by p. A task's copy is whole up to
  the last p of its run \"point\".

  The lanes' gate. A stream topology `lanes-gate` over a depot `*acts`
  declared `(hash-by :lane)`, read from its beginning, retry mode all
  after. A record is {:lane :id :stamp :key}; :stamp is the base point the
  door stamped. On the lane's task, in one event:

    1. read `$$answers` at the id: if it is there, write nothing more.
    2. read how far this task's copy is whole (the tail of the run
       \"point\" in `$$copy`, which the OTHER topology owns).
    3. the guard: when the stamp is ahead of that, do what the module's
       guard mode says: :throw (the design: fail the record, so that Rama
       runs it again), :count (note it and judge anyway) or :none.
    4. read the key's value as of the stamp: the entry of the key's run at
       the greatest point not above the stamp. One select.
    5. read the tail of the key's run and the tail of \"point\" again, so that
       a probe can hold what one event saw against what a committed copy
       can hold.
    6. n = the lane's last number + 1; write `$$last` and the answer.

  The door's read. A query topology `door-read`: on the lane's task, how far
  the copy there is whole, and the task's number.

  State outside Rama: a journal in an atom, as the probes of 13 October keep.

  A probe, not a design: no table, name or form here is a proposal for the
  store. It requires nothing outside this folder."
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [com.rpl.rama :refer :all]
            [com.rpl.rama.ops :as ops]
            [com.rpl.rama.path :refer :all]
            [com.rpl.rama.test :as rtest]))

;; ---- pure -------------------------------------------------------------------

(def n-keys "The number of pieces that the base's records write, in turn." 16)

(defn key-name [j] (format "k-%02d" j))

(defn base-record
  "The i-th record of the base, from 1: it writes piece (i mod n-keys) to i."
  [i]
  {:lane "base" :i i :key (key-name (mod i n-keys)) :val i})

(defn expected-as-of
  "What a read of `key` as of base point `stamp` must give when the base's
  records 1..N were decided in order (record i is point i): [point value] of
  the greatest i not above the stamp that wrote the key, or nil."
  [key stamp]
  (let [j (Long/parseLong (subs key 2))
        i (- stamp (mod (- stamp j) n-keys))]
    (when (and (pos? stamp) (>= i 1)) [i i])))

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

(defn ahead? [stamp whole] (> stamp whole))

;; ---- what the probe keeps outside Rama ----------------------------------------

(defonce ^{:doc "Entries [tag kind task id a b nanos]."} journal (atom []))
(defonce ^{:doc "tag -> the guard's mode: :throw, :count or :none."} guard-mode (atom {}))
(defonce ^{:doc "tag -> how many times the guard fired."} guard-fired (atom {}))
(defonce ^{:doc "tag -> {:at i :where :walk|:copy}: the base's gate throws once there."} throw-at (atom {}))
(defonce ^{:doc "The tags whose one throw has been taken."} claimed (atom #{}))
(defonce ^{:doc "tag -> milliseconds that the base's gate sleeps after each copy written on a task."} copy-sleep (atom {}))

(defn note! [tag kind task id a b]
  (swap! journal conj [tag kind task id a b (System/nanoTime)])
  nil)

(defn guard!
  "The guard of step 3. In mode :throw it throws, so that Rama fails the
  record. In mode :count it notes and gives true. Gives nil when the stamp
  is not ahead or the mode is :none."
  [tag task id stamp whole]
  (when (ahead? stamp whole)
    (case (get @guard-mode tag :throw)
      :none nil
      :count (do (swap! guard-fired update tag (fnil inc 0)) true)
      :throw (do (swap! guard-fired update tag (fnil inc 0))
                 (throw (ex-info "PROBE GUARD: the stamp is ahead of this task's copy of the base"
                                 {:tag tag :task task :id id :stamp stamp :whole whole}))))))

(defn base-throw-once!
  "Throws once, for the tag, at the base's record `i` in the place `where`."
  [tag where task i]
  (let [at (get @throw-at tag)]
    (when (and at (= i (:at at)) (= where (:where at))
               (or (nil? (:task at)) (= task (:task at))))
      (let [[before _] (swap-vals! claimed conj tag)]
        (when-not (contains? before tag)
          (note! tag :throw task i where nil)
          (Thread/sleep 300)
          (throw (ex-info "PROBE: thrown on purpose, once, by the probe" {:tag tag :i i :where where})))))))

(defn copy-sleep!
  "Sleeps on the task's thread after a copy was written there, when the tag
  asks for it: it stretches the time in which a batch is written and not
  committed."
  [tag]
  (when-let [ms (get @copy-sleep tag)]
    (when (pos? ms) (Thread/sleep ms)))
  nil)

(defn nanos [] (System/nanoTime))

;; ---- the gates ----------------------------------------------------------------

(defn add-base-gate
  "Adds the microbatch topology `base-gate` and its tables. What must hold:
  the module has a depot or a mirror of one under the name `*base`."
  [topologies tag]
  (let [mb (microbatch-topology topologies "base-gate")]
    (declare-pstate mb $$copy {String (map-schema Long Object {:subindex? true})})
    (declare-pstate mb $$base-points {Long Long})
    (declare-pstate mb $$base-last {String Long})
    (<<sources mb
      (source> *base {:start-from :beginning} :> %batch)
      (%batch :> {:keys [*i *key *val]})
      (ops/current-task-id :> *at)
      (base-throw-once! tag :walk *at *i)
      (local-select> (keypath *i) $$base-points :> *seen)
      (<<if (nil? *seen)
        (local-select> [(keypath "last") (nil->val 0)] $$base-last :> *was)
        (inc *was :> *p)
        (local-transform> [(keypath "last") (termval *p)] $$base-last)
        (local-transform> [(keypath *i) (termval *p)] $$base-points)
        (note! tag :point *at *i *p nil)
        (|all)
        (ops/current-task-id :> *here)
        (base-throw-once! tag :copy *here *i)
        (local-transform> [(keypath *key *p) (termval *val)] $$copy)
        (local-transform> [(keypath "point" *p) (termval *i)] $$copy)
        (note! tag :copy *here *i *p nil)
        (copy-sleep! tag)))))

(defn add-lanes-gate
  "Adds the stream topology `lanes-gate` and its tables. What must hold: the
  module has a depot or a mirror of one under the name `*acts`, and the
  base's gate with `$$copy`."
  [topologies tag]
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
        (guard! tag *at *id *stamp *whole :> *was-ahead)
        (nanos :> *t0)
        (local-select> [(keypath *key) (sorted-map-range-to *stamp {:max-amt 1 :inclusive? true})] $$copy :> *found)
        (nanos :> *t1)
        (local-select> [(keypath *key) (sorted-map-range-to-end 1)] $$copy :> *key-tail)
        (local-select> [(keypath "point") (sorted-map-range-to-end 1)] $$copy :> *tail1)
        (local-select> [(keypath *lane) (nil->val 0)] $$last :> *n0)
        (inc *n0 :> *n)
        (local-transform> [(keypath *lane) (termval *n)] $$last)
        ;; In three maps: a call with 20 arguments from the dataflow failed
        ;; (NoSuchMethodError on Rama's invoke, first run of probe 1).
        (hash-map :n *n :stamp *stamp :key *key :task *at :> *a1)
        (tail-entry *found :> *read)
        (tail-point *tail1 :> *whole-after)
        (tail-entry *key-tail :> *key-tail-entry)
        (hash-map :read *read :whole *whole :whole-after *whole-after :key-tail *key-tail-entry :> *a2)
        (boolean *was-ahead :> *ahead)
        (- *t1 *t0 :> *read-ns)
        (hash-map :ahead *ahead :read-ns *read-ns :> *a3)
        (merge *a1 *a2 *a3 :> *answer)
        (local-transform> [(keypath *id) (termval *answer)] $$answers)))))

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

(defmodule Live [setup topologies]
  (declare-depot setup *base (hash-by :lane))
  (declare-depot setup *acts (hash-by :lane))
  (add-ping setup topologies)
  (add-base-gate topologies "live")
  (add-lanes-gate topologies "live")
  (add-door-read topologies))

;; A second module over mirrors of the two depots, in two steps under one
;; name: first the base's gate alone, then, by a module update, the lanes'
;; gate too.
(defmodule AgainBaseOnly {:module-name "AgainStepwise"} [setup topologies]
  (mirror-depot setup *base "probe.gate/Live" "*base")
  (mirror-depot setup *acts "probe.gate/Live" "*acts")
  (add-ping setup topologies)
  (add-base-gate topologies "stepwise"))

(defmodule AgainBoth {:module-name "AgainStepwise"} [setup topologies]
  (mirror-depot setup *base "probe.gate/Live" "*base")
  (mirror-depot setup *acts "probe.gate/Live" "*acts")
  (add-ping setup topologies)
  (add-base-gate topologies "stepwise")
  (add-lanes-gate topologies "stepwise")
  (add-door-read topologies))

;; A second module over mirrors with both gates from its launch, and the
;; guard that throws.
(defmodule AgainTogether [setup topologies]
  (mirror-depot setup *base "probe.gate/Live" "*base")
  (mirror-depot setup *acts "probe.gate/Live" "*acts")
  (add-ping setup topologies)
  (add-base-gate topologies "together")
  (add-lanes-gate topologies "together")
  (add-door-read topologies))

;; The same with no guard: what the guard is for.
(defmodule AgainNoGuard [setup topologies]
  (mirror-depot setup *base "probe.gate/Live" "*base")
  (mirror-depot setup *acts "probe.gate/Live" "*acts")
  (add-ping setup topologies)
  (add-base-gate topologies "noguard")
  (add-lanes-gate topologies "noguard")
  (add-door-read topologies))

;; ---- the log ------------------------------------------------------------------

(def logs-dir "/mnt/data/projects/research/softland/path2-module/logs/")

(defonce log-writer (atom nil))

(defn say [& parts]
  (let [line (str/join " " parts)]
    (println (str "PROBE " line))
    (when-let [^java.io.Writer w @log-writer]
      (.write w line) (.write w "\n") (.flush w))))

(defn yes-no [x] (if x "yes" "NO"))

(defn run-probe!
  "Takes the name of the log file and a function of no arguments that is the
  probe. Runs it and ends the JVM: status 0 when the probe reached its end,
  1 when something threw."
  [log-name probe]
  (let [path (str logs-dir log-name ".log")]
    (io/make-parents path)
    (reset! log-writer (io/writer path))
    (let [status (try (probe) 0
                      (catch Throwable t
                        (say "THE RUN DID NOT REACH ITS END:" (str t))
                        (.printStackTrace t)
                        1))]
      (when-let [^java.io.Writer w @log-writer] (.close w))
      (shutdown-agents)
      (System/exit status))))

;; ---- the hand -------------------------------------------------------------------

(defn launch! [ipc module tasks]
  (rtest/launch-module! ipc module {:tasks tasks :threads 2 :workers 2}))

(defn- pkeys-by-task
  "Gives task -> a partitioning key that lands on it, for every task."
  [ipc module-name]
  (let [here (foreign-pstate ipc module-name "$$here")
        tasks (:num-partitions (foreign-object-info here))]
    (foreign-append! (foreign-depot ipc module-name "*ping") "ping" :ack)
    (loop [i 0 found (sorted-map)]
      (cond
        (= (count found) tasks) found
        (> i 200000) (throw (ex-info "no partitioning key found for every task" {:found (count found) :tasks tasks}))
        :else (let [k (str "pk-" i)
                    t (foreign-select-one (keypath "task") here {:pkey k})]
                (recur (inc i) (if (or (nil? t) (contains? found (long t))) found (assoc found (long t) k))))))))

(defn open-module
  "Gives what the hand needs of a launched module."
  [ipc module-name owner?]
  {:ipc ipc
   :name module-name
   :pkeys (pkeys-by-task ipc module-name)
   :base-sent (atom 0)
   :base (when owner? (foreign-depot ipc module-name "*base"))
   :acts (when owner? (foreign-depot ipc module-name "*acts"))})

(defn retrying
  "Calls `f` until it does not throw, at most `tries` times, 1 s apart."
  [tries f]
  (loop [i 1]
    (let [r (try {:ok (f)} (catch Throwable t (when (>= i tries) (throw t)) nil))]
      (if r (:ok r) (do (Thread/sleep 1000) (recur (inc i)))))))

(defn tasks-of [m] (keys (:pkeys m)))

(defn pstate [m table-name] (foreign-pstate (:ipc m) (:name m) table-name))

(defn table
  "Everything that a top-level map table holds on one task."
  [m table-name task]
  (into {} (map (fn [[k v]] [k v]))
        (foreign-select ALL (pstate m table-name) {:pkey (get (:pkeys m) task)})))

(defn copy-on
  "The whole of `$$copy` on one task, as key -> sorted map of point -> value."
  [m task]
  (let [p (pstate m "$$copy") pk (get (:pkeys m) task)
        ks (foreign-select [MAP-KEYS] p {:pkey pk})]
    (into (sorted-map)
          (for [k ks]
            [k (into (sorted-map) (foreign-select [(keypath k) ALL] p {:pkey pk}))]))))

(defn whole-on
  "How far the copy on one task is whole, read by a client."
  [m task]
  (tail-point (foreign-select-one [(keypath "point") (sorted-map-range-to-end 1)]
                                  (pstate m "$$copy") {:pkey (get (:pkeys m) task)})))

(defn union-table [m table-name]
  (apply merge (for [t (tasks-of m)] (table m table-name t))))

(defn send-base!
  "Appends the base's records from..to (inclusive), in order, from this thread."
  [m from to]
  (doseq [i (range from (inc to))]
    (foreign-append! (:base m) (base-record i) :append-ack))
  (swap! (:base-sent m) + (inc (- to from))))

(defn settle-base!
  ([m] (settle-base! m @(:base-sent m)))
  ([m n] (rtest/wait-for-microbatch-processed-count (:ipc m) (:name m) "base-gate" n 900000)))

(defn wait-until
  "Polls `f` every 20 ms until it gives a truth or `timeout-ms` has passed.
  Gives the truth, or nil."
  [timeout-ms f]
  (let [end (+ (System/currentTimeMillis) timeout-ms)]
    (loop []
      (or (f)
          (when (< (System/currentTimeMillis) end)
            (Thread/sleep 20)
            (recur))))))

(defn answers-count
  "How many acts the lanes' gate has answered: the sum of every lane's last
  number, on every task."
  [m]
  (reduce + (for [t (tasks-of m)
                  n (foreign-select MAP-VALS (pstate m "$$last") {:pkey (get (:pkeys m) t)})]
              n)))

(defn door-query [m] (foreign-query (:ipc m) (:name m) "door-read"))

(defn append-act!
  "Appends one act. A throw (a worker that is starting again) is tried again
  up to 50 times, 200 ms apart: the same id, so a second arrival is
  answered and not judged."
  [m rec ack]
  (loop [tries 0]
    (let [ok (try (foreign-append! (:acts m) rec ack) true
                  (catch Throwable t
                    (when (>= tries 50) (throw t))
                    false))]
      (when-not ok
        (Thread/sleep 200)
        (recur (inc tries))))))

(defn door-send!
  "The door: one read, on the lane's task, of how far the copy there is
  whole; then the append with that point as the stamp. Gives the record."
  [m q lane id key ack]
  (let [r (foreign-invoke-query q lane)
        rec {:lane lane :id id :stamp (:whole r) :key key}]
    (append-act! m rec ack)
    rec))

(defn lanes-on-every-task
  "Gives `per-task` lane names for every task of the module, found by asking
  where each candidate lands."
  [m per-task]
  (let [here (pstate m "$$here")
        want (count (tasks-of m))]
    (loop [i 0 got {}]
      (if (and (= want (count got)) (every? #(= per-task (count %)) (vals got)))
        (vec (mapcat val (sort got)))
        (if (> i 400000)
          (throw (ex-info "not enough lanes found" {:got (count got)}))
          (let [lane (format "lane-%06d" i)
                t (long (foreign-select-one (keypath "task") here {:pkey lane}))]
            (recur (inc i)
                   (if (< (count (get got t [])) per-task) (update got t (fnil conj []) lane) got))))))))

(defn differences
  "How many keys hold another value in one map than in the other."
  [a b]
  (count (filter (fn [k] (not= (get a k ::none) (get b k ::none)))
                 (distinct (concat (keys a) (keys b))))))

(defn answer-core
  "What of an answer must be the same in two runs: its number in the lane,
  the stamp, and what the read as of the stamp gave."
  [a]
  (select-keys a [:n :stamp :key :read]))

(defn error-text [^Throwable t]
  (str/join " | CAUSED BY: "
            (for [^Throwable c (take-while some? (iterate #(.getCause ^Throwable %) t))]
              (str (.getName (class c)) ": " (.getMessage c)))))

(defn median [xs] (let [v (vec (sort xs))] (if (seq v) (nth v (quot (count v) 2)) 0)))
(defn pct [xs q] (let [v (vec (sort xs))] (if (seq v) (nth v (min (dec (count v)) (long (* q (count v))))) 0)))
