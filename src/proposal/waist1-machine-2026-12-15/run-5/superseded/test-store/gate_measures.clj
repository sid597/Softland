(ns softland.store.gate-measures
  "The measures of the gates: a run that is no proof. It prints what it
  measured and holds nothing to a number. One command, from the repository
  root, while no proof and no other measure runs on the machine:

    clojure -M:store-module -m softland.store.gate-measures

  It takes about twelve minutes, and more when a gate holds less of D3's
  rates: every send of a rate is waited for before the next rate begins.
  With the one argument `small` it runs each shape with a small load, in
  a few minutes, to see that the run works:

    clojure -M:store-module -m softland.store.gate-measures small

  D4 runs alone with `ceiling`, and D5 alone with `nesting`, best with the
  interpreter alone, as D5 says below:

    clojure -M:store-module -m softland.store.gate-measures ceiling
    clojure -J-Xint -M:store-module -m softland.store.gate-measures nesting

  Each line of it starts with MEASURED. The first lines say which tree is
  measured: what `git rev-parse --short HEAD` gives, and how many paths
  under `src-store` differ from that commit. A set of times is printed as
  its count, its least, its middle, the time that 9 of 10 are not above,
  and its most, in milliseconds. It exits 0 unless it cannot run.

  No live read is open in any measure: the run opens doors and no read path
  (`softland.store.read-path`), and each line of a number says so.

  Where an answer is, and when. Each gate keeps what it decided in its own
  tables. No gate appends an answer to a depot: the module's two depots
  hold what clients appended and nothing else (`softland.store.module`).
  The run sends acts through the door and reads answers back through the
  door, and times that. The append of a streaming act returns when the
  streaming gate has run, so a time of the streaming gate is to the return
  of `send-act`. The append of an act of the base returns when the depot
  holds the thing, and its answer is there when the batch that decided it
  is committed on the base's task; nothing waits for a later batch. So a
  time of the base is to the read of the door's wait that gave the answer:
  it can be one sleep of that wait and one read later than the commit.

  What is run, on Rama's in-process cluster with 4 tasks, 2 threads and 2
  workers. Every act goes in through the door.

    D1  an act through the door and a gate: one maker sends acts of one
        fact, a string of 100 bytes under a plain key, each to another place
        of one lane, 100 a second. The streaming gate, timed to the return
        of `send-act`, which is the streaming depot's ack: once with the key
        not marked and once with it marked. And the base, timed to the
        moment at which the door's wait gives \"accepted\": once through a
        door whose wait reads every 200 ms, the door's own number, and once
        through a door whose wait reads every 5 ms. The two streaming
        shapes and the first shape of the base are those of M1 of
        `softland.store.read-measures`. The lines of the streaming gate
        stand beside the M1 lines of the streaming gate in
        `src/proposal/backend-on-rama-2026-10-02/reads/runs/measures-final.txt`;
        the lines of the base stand beside no line of that file, whose
        base gave an answer only for a closed batch
    D2  the same act sent a second time under its act-id, into a streaming
        lane: the gate finds the answer that it gave the first time and
        decides nothing. One maker asks for the act-ids of a series ahead,
        sends each act under its act-id, and then sends each again; both
        sends are timed to the return of `send-act`
    D3  Rama's setting `topology.stream.max.executing.per.task`, at Rama's
        default and at 1. D1's first shape at 1. And the most acts a second
        that one maker holds, in both readings: acts sent at fixed rates
        with no wait for the one before, each rate for some seconds, with
        whether the last was answered within a second of its due moment;
        and one maker that sends each act when the one before is answered
    D4  the ceiling of a lane's limits
        (`softland.store.door.declaration/ceiling`): the least act, one
        fact; then for each limit, the act that is the heaviest for it
        alone, at the default and at powers of two about the ceiling, each
        in a lane whose limits name that number, sent through the door into
        the streaming gate; the door's own part of it, its digest and
        Rama's serializer, timed alone; the gate's work, the middle of the
        sends less the middles of the door's part, and less the least act's
        middle as well; and of a value, EDN's reader of its text alone. The
        ceiling is lifted for D4 alone, so that a lane can name a number
        over it. The test of a ceiling is that one act stays under about
        100 ms of a gate's work. Then five shapes through the base's gate
        as well, each act timed to the moment at which the door's wait,
        reading every 5 ms, gives its answer: an act of 4,096 entries of
        based-on, one of a string of 1 MiB, one of 1,024 gives of a
        permission, one of 1,024 facts under marked keys, and one of a
        plain fact after the base marks 512 keys (each shape is timed in a
        streaming lane too)
    D5  how deep a value can nest (`softland.store.act/max-depth`): for each
        walk that a value passes through, the store's, the wire's, Clojure's
        printer and reader and Rama's serializer, its freeze and its thaw,
        the greatest depth at which it runs whole on a thread of 1 MiB of
        stack, the JVM's default, of vectors, maps, sets and maps as keys.
        With `-Xint` frames are at their largest, as on a cold start. D5
        runs in no cluster

  The setting at 1. The module `Store` does not name the setting and keeps
  Rama's default. This file holds a second module, `StoreAtOne`: it calls
  the definition of `Store` and sets the option for the topology
  `streaming-gate` at the launch. The in-process cluster has no call that
  changes an option of a launched module, so the half of D3 at 1 runs in a
  second cluster, started after the first is closed.

  What a number here is. The cluster runs in the process of the measure, on
  one machine, with every row in memory and no network. So a time is a floor
  for a round trip and says little of a disk, of a network or of a second
  node. One run is an order of size. D3's half at Rama's default runs in the
  first cluster after D1 and D2; its half at 1 runs in a cluster that held
  nothing before it.

  State. The run starts one in-process cluster, launches the module `Store`
  in it and closes it; then it starts a second, launches `StoreAtOne` in it
  and closes it. In the first it opens two doors, the second with a wait
  that reads every 5 ms; in the second, one door. It opens no depot and no
  table itself. It starts `git` twice to say which tree it is on. It reads
  the clock. D4 changes the root of the var of the store's ceiling while it
  runs, and writes the base's limits and marks; D5 changes those of the two
  bounds on depth and of the store's bounds of bytes, and starts a thread
  of 1 GiB of stack for each freeze whose thaw it measures."
  (:require [clojure.edn :as edn]
            [clojure.java.shell :as shell]
            [clojure.string :as str]
            [com.rpl.rama :as rama]
            [com.rpl.rama.test :as rtest]
            [softland.store.act :as act]
            [softland.store.door :as door]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.store.door.text :as text]
            [softland.store.gate.first-act :as first-act]
            [softland.store.module :as module]
            [softland.store.permissions :as perm]
            [softland.store.record.in-memory :as memory]
            [taoensso.nippy :as nippy])
  (:import [com.rpl.rama RamaModule]
           [java.lang.management ManagementFactory]
           [java.util UUID]
           [java.util.concurrent ExecutorService Executors LinkedBlockingQueue ThreadFactory
            ThreadPoolExecutor TimeUnit]
           [java.util.concurrent.atomic AtomicLong]))

(def ^:private loads
  "The loads of the measures, by their names: the plan's own, and a small
  one for a first try. `:acts` and `:warm` are the acts of a shape at 100 a
  second and those before them that are not counted; `:again` is how many
  acts D2 sends a second time; `:rates` are D3's rates in acts a second,
  each held for `:rate-seconds`; `:one-by-one-seconds` is how long D3's
  maker sends one act after the other; `:limit-acts` is how many acts D4
  times at each number."
  {:full  {:acts 3000 :warm 500 :again 1000 :rates [200 400 800 1600] :rate-seconds 10 :one-by-one-seconds 10
           :limit-acts 15}
   :small {:acts 200 :warm 50 :again 100 :rates [200 400 800 1600] :rate-seconds 2 :one-by-one-seconds 2
           :limit-acts 2}})

(def ^:private most-senders
  "The most sends that D3's sender holds in `send-act` at once: each is a
  thread that waits there. A send that is due while that many wait is held
  until a thread is free, and its time from its due moment counts that. So
  a gate is never offered more than this many acts at once, and a rate that
  the gate does not hold shows as times that grow, and not as more load."
  2000)

(def ^:private setting
  "The name of Rama's setting that D3 measures."
  "topology.stream.max.executing.per.task")

;; The module `Store` with Rama's setting at 1 for the streaming gate, for
;; D3 only. Its docstring is set below: `defmodule` takes none.
(rama/defmodule StoreAtOne [setup topologies]
  (.define ^RamaModule module/Store setup topologies)
  (rama/set-launch-topology-dynamic-option! setup "streaming-gate" setting 1))

(alter-meta! #'StoreAtOne assoc
             :doc "The module `Store` by its own definition, with one option of Rama set at
  the launch: the streaming gate runs one event of a task at a time. It
  calls the definition of `softland.store.module/Store` with its own
  `setup` and `topologies`. So it declares the two depots of acts as
  `Store` does, each partitioned by the thing's `:lane`, and adds the two
  gates and the door's two reads by `Store`'s one call; this file writes
  none of that a second time. It has a name of its own, and a door opens on
  that name. Nothing of the store's code names the option.")

;; ---------------------------------------------------------------- what is printed

(defn- said
  "Prints one line that holds no number of a measure."
  [& xs]
  (println (apply print-str "MEASURED" xs))
  (flush))

(defn- measured
  "Prints one line of what was measured, with the words that no live read
  was open."
  [& xs]
  (println (apply print-str "MEASURED" (concat xs ["| no live read open"])))
  (flush))

(defn- ms
  "Takes a span in nanoseconds. Gives it in milliseconds, with three
  decimals."
  [nanos]
  (/ (Math/round (/ (double nanos) 1000.0)) 1000.0))

(defn- times
  "Takes times in nanoseconds. Gives their count, their least, their middle,
  the time that 9 of 10 are not above, and their most, as text."
  [nanos]
  (if (empty? nanos)
    "count 0"
    (let [sorted (vec (sort nanos))
          n (count sorted)
          at (fn [share] (nth sorted (max 0 (dec (long (Math/ceil (* share n)))))))]
      (str "count " n " | least " (ms (first sorted)) " ms | middle " (ms (at 0.5)) " ms | 9 of 10 "
           (ms (at 0.9)) " ms | most " (ms (peek sorted)) " ms"))))

(defn- git-says
  "Starts `git` with the arguments given, in the directory of the run. Gives
  what it printed, trimmed, or \"not told\" when it could not be started or
  did not end well."
  [& args]
  (try (let [{:keys [exit out]} (apply shell/sh "git" args)]
         (if (zero? exit) (str/trim out) "not told"))
       (catch Throwable _ "not told")))

;; ------------------------------------------------------------- through the door

(def ^:private maker (perm/person :maker))

(defn- send!
  "Sends one act of a who into a lane through a door, under a permission (or
  none when `permission` is nil); under an act-id when one is given. Gives
  what `send-act` gave."
  ([door who lane permission facts] (send! door who lane permission facts nil))
  ([door who lane permission facts act-id]
   (door/send-act door
                  (cond-> {:version 1 :who who :lane lane :facts facts}
                    (some? permission) (assoc :permission (perm/permission-id permission)))
                  act-id)))

(defn- accepted!
  "Sends one act and waits until the door's wait gives its answer. Gives
  the answer. It stops the run when the act is not accepted: the measures
  cannot run on a lane that is not as they made it."
  [door who lane permission facts]
  (let [sent (send! door who lane permission facts)
        answer (when-not (:could-not sent)
                 (door/answer-of door (:act-id sent) (:digest sent) 60000))]
    (when-not (= :accepted (:answer answer))
      (throw (ex-info "the measures: an act of the set-up was not accepted" {:sent sent :answer answer})))
    answer))

(def ^:private system-own "The id of the system's permission in the base." (first-act/first-permission-id :base))

(defn- set-up!
  "Makes the base through a door and gives the maker a permission in it: the
  set-up of the read build's measures."
  [door]
  (accepted! door :system :base nil (perm/making-facts :base :system :system {:open? true}))
  (accepted! door :system :base system-own
             [(perm/permission-fact (perm/given-permission maker :base (perm/first-permission :system :base)))]))

(defn- make!
  "Makes a streaming lane whose holder is `maker`. Gives the id of the
  maker's permission in it."
  [door lane]
  (let [own (perm/first-permission maker lane)]
    (accepted! door maker lane nil (perm/making-facts lane maker))
    (perm/permission-id own)))

(defn- answer-word
  "Reads the answer of what a send gave, once, through a door. Gives the
  answer's word, `:accepted` for an accepted act; the door's word for a send
  that came back with one; nil for no send."
  [door sent]
  (cond
    (nil? sent) nil
    (:could-not sent) (:could-not sent)
    :else (let [answer (door/answer-of door (:act-id sent) (:digest sent))]
            (or (:answer answer) (:could-not answer)))))

(defn- text-of-100-bytes
  "A string of 100 bytes that says which act it is of."
  [i]
  (let [head (str "act " i " ")]
    (str head (apply str (repeat (- 100 (count head)) "x")))))

(defn- another-place
  "The fact of an act of a measure: a string of 100 bytes at a place of its
  own."
  [i]
  {:e (keyword (str "p" (+ 100000 i))) :k :text :v (text-of-100-bytes i)})

(defn- paced
  "Calls f once for each i below n, at start + i x every-nanos and no
  sooner, with i and the moment at which the call was due, in nanoseconds.
  One thread: a call that is late makes the next ones late."
  [n every-nanos f]
  (let [start (System/nanoTime)]
    (dotimes [i n]
      (let [due (+ start (* (long i) (long every-nanos)))
            wait (- due (System/nanoTime))]
        (when (pos? wait)
          (Thread/sleep (quot wait 1000000) (int (rem wait 1000000))))
        (f i due)))))

(def ^:private every-10-ms "The span between two acts at 100 a second, in nanoseconds." 10000000)

;; ------------------------------------------------------------------------ D1

(defn- streaming-gate-times
  "One maker sends acts of one fact into a streaming lane, 100 a second,
  after acts that are not counted. Takes a door, the lane, the maker's
  permission, how many acts, how many are not counted, and a function from
  the act's number to its fact. Gives {:from-due :from-call :last}: the
  times to the return of `send-act`, in nanoseconds, and the word of the
  last act's answer, read once after the last return."
  [door lane permission n warm fact-of]
  (dotimes [i warm]
    (send! door maker lane permission [(fact-of (- i warm))]))
  (let [from-due (atom []) from-call (atom []) last-sent (atom nil)]
    (paced n every-10-ms
           (fn [i due]
             (let [called (System/nanoTime)
                   sent (send! door maker lane permission [(fact-of i)])
                   returned (System/nanoTime)]
               (reset! last-sent sent)
               (when-not (:could-not sent)
                 (swap! from-due conj (- returned due))
                 (swap! from-call conj (- returned called))))))
    {:from-due @from-due :from-call @from-call :last (answer-word door @last-sent)}))

(defn- print-streaming-shape
  "Prints the two lines of one shape of `streaming-gate-times`: from the due
  moment, and from the call. Takes the name of the measure, what the shape
  is, and what `streaming-gate-times` gave."
  [measure what got]
  (measured measure "the streaming gate, 100 acts a second, one fact of 100 bytes each to another place," what
            "| from the act's due moment to the return of send-act:" (times (:from-due got)))
  (measured measure "the streaming gate, the same," what "| from the call of send-act to its return:" (times (:from-call got))
            "| the last act's answer, read once:" (pr-str (:last got))))

(defn- d1-streaming
  "D1, the streaming gate: once with the key not marked, once with it
  marked."
  [{:keys [door]} {:keys [acts warm]}]
  (let [lane :d1
        own (make! door lane)
        plain (streaming-gate-times door lane own acts warm another-place)
        _ (accepted! door maker lane own [{:e lane :k :softland.store/marked-keys :v #{:text}}])
        marked (streaming-gate-times door lane own acts warm (fn [i] (another-place (+ 50000 i))))]
    (print-streaming-shape "D1" "the key not marked" plain)
    (print-streaming-shape "D1" "the key marked, so each act also writes a row of the facts by value" marked)))

(defn- d1-base
  "D1, the base: the same acts into the base, each timed to the moment at
  which the door's wait gives \"accepted\". Takes a door, how often its
  wait reads, in milliseconds, for the printed line, the number of the
  first act's place, and the load. The sender sends at its pace; each act's
  answer is waited for on a thread of its own, by the door's wait. The
  answer is there when the act's batch is committed on the base's task, and
  the wait reads at its own pace: a time can be one sleep of the wait and
  one read later than that commit. The reads are a load of their own on the
  base's task, the more the more often the wait reads."
  [door every-ms first-number {:keys [acts warm]}]
  (let [^ExecutorService waiters (Executors/newCachedThreadPool)
        from-due (atom []) from-call (atom []) not-accepted (atom 0)
        send-one (fn [i due count?]
                   (let [called (System/nanoTime)
                         sent (send! door :system :base system-own [(another-place (+ first-number i))])]
                     (if (:could-not sent)
                       (swap! not-accepted inc)
                       (.submit waiters
                                ^Runnable
                                (fn []
                                  (let [answer (door/answer-of door (:act-id sent) (:digest sent) 120000)
                                        now (System/nanoTime)]
                                    (if (= :accepted (:answer answer))
                                      (when count?
                                        (swap! from-due conj (- now due))
                                        (swap! from-call conj (- now called)))
                                      (swap! not-accepted inc))))))))]
    (paced warm every-10-ms (fn [i due] (send-one (- i warm) due false)))
    (paced acts every-10-ms (fn [i due] (send-one i due true)))
    (.shutdown waiters)
    (.awaitTermination waiters 180 TimeUnit/SECONDS)
    (measured "D1 the base, 100 acts a second, the same acts, the door's wait reads every" every-ms
              "ms | from the act's due moment to the moment at which the door's wait gives accepted, which is the commit of the act's batch on the base's task and then one sleep of the wait and one read at most:"
              (times @from-due))
    (measured "D1 the base, the same, the door's wait reads every" every-ms "ms | from the call of send-act to that moment:" (times @from-call)
              "| acts that got no accepted answer:" @not-accepted)))

;; ------------------------------------------------------------------------ D2

(defn- d2-again
  "D2, the streaming gate: the same act sent a second time. One maker asks
  for the act-ids of the series ahead, sends each act under its act-id,
  100 a second, and then sends each again under the same act-id, 100 a
  second. A second send of one act under one act-id is the
  same thing but for the time that the door writes on it, and has the
  digest of the first (`softland.store.door/send-act`); the door appends it
  with `:ack`, and the gate finds the answer that it gave the first time
  and decides nothing. Both sends are timed from the call of `send-act` to its
  return. Neither reads the lane's depot, since the act-id is given: so the
  first sends are not D1's shape, and they are printed to stand beside the
  second ones."
  [{:keys [door]} {:keys [again warm]}]
  (let [lane :d2-again
        own (make! door lane)
        fact-of (fn [i] (another-place (+ 200000 i)))
        ids (door/act-ids-for door lane again)]
    (when (:could-not ids)
      (throw (ex-info "the measures: the door gave no act-ids for D2" {:word ids})))
    (dotimes [i warm]
      (send! door maker lane own [(another-place (- i warm))]))
    (let [round (fn []
                  (let [took (atom []) words (atom 0) last-sent (atom nil)]
                    (paced again every-10-ms
                           (fn [i _]
                             (let [called (System/nanoTime)
                                   sent (send! door maker lane own [(fact-of i)] (nth ids i))
                                   returned (System/nanoTime)]
                               (reset! last-sent sent)
                               (if (:could-not sent)
                                 (swap! words inc)
                                 (swap! took conj (- returned called))))))
                    {:took @took :words @words :last (answer-word door @last-sent)}))
          first-time (round)
          second-time (round)]
      (measured "D2 the streaming gate, 100 acts a second, each act sent under an act-id asked for ahead; the send reads the lane's depot, as every send does | the first send | from the call of send-act to its return:"
                (times (:took first-time)) "| sends that came back with a word of the door:" (:words first-time)
                "| the last act's answer, read once:" (pr-str (:last first-time)))
      (measured "D2 the streaming gate, the same acts sent a second time under the same act-ids, each with the door's time of its second send, appended with :ack, so the gate finds each answer there | from the call of send-act to its return:"
                (times (:took second-time)) "| sends that came back with a word of the door:" (:words second-time)
                "| the last act's answer, read once:" (pr-str (:last second-time))))))

;; ------------------------------------------------------------------------ D3

(defn- senders
  "Gives a pool of `most-senders` threads, all started, for sends that are
  not waited for. Each thread has a stack of 1 MB whatever the JVM's
  setting is, and is a daemon."
  ^ThreadPoolExecutor []
  (doto (ThreadPoolExecutor. (int most-senders) (int most-senders) 10 TimeUnit/SECONDS
                             (LinkedBlockingQueue.)
                             (reify ThreadFactory
                               (newThread [_ r]
                                 (doto (Thread. nil r "gate-measures-sender" (* 1024 1024))
                                   (.setDaemon true)))))
    (.prestartAllCoreThreads)))

(defn- at-a-rate
  "One maker sends acts of one fact into a streaming lane at a rate for
  some seconds, with no wait for the one before: each send is given to a
  thread of `senders` at its due moment. Then it waits until every send has
  returned, for 300 s at most. Takes a door, the lane, the maker's
  permission, the rate in acts a second, the seconds, and the number of the
  first act's place. Gives {:from-due :from-call :words :most-on-way
  :last-took :last :all-returned?}: the times to the return of `send-act`
  in nanoseconds; the sends that came back with a word of the door, as how
  many came back with each [word, class of what threw]; the most sends
  that were due and had not returned at one moment; the last act's time
  from its due moment, or nil; the word of its answer, read once after
  every send returned; and whether every send returned in the 300 s."
  [door lane permission rate seconds first-number]
  (let [n (* (long rate) (long seconds))
        pool (senders)
        from-due (atom []) from-call (atom []) words (atom [])
        on-way (AtomicLong.) most-on-way (AtomicLong.)
        last-took (atom nil) last-sent (atom nil)]
    (paced n (quot 1000000000 (long rate))
           (fn [i due]
             (let [now-on (.incrementAndGet on-way)]
               (when (< (.get most-on-way) now-on) (.set most-on-way now-on)))
             (.execute pool
                       (fn []
                         (let [called (System/nanoTime)
                               sent (send! door maker lane permission [(another-place (+ first-number i))])
                               returned (System/nanoTime)]
                           (.decrementAndGet on-way)
                           (if (:could-not sent)
                             (swap! words conj [(:could-not sent) (:threw sent)])
                             (do (swap! from-due conj (- returned due))
                                 (swap! from-call conj (- returned called))))
                           (when (= i (dec n))
                             (reset! last-sent sent)
                             (when-not (:could-not sent) (reset! last-took (- returned due)))))))))
    (.shutdown pool)
    (let [all-returned? (.awaitTermination pool 300 TimeUnit/SECONDS)]
      (when-not all-returned? (.shutdownNow pool))
      {:from-due @from-due :from-call @from-call :words (frequencies @words) :most-on-way (.get most-on-way)
       :last-took @last-took :last (answer-word door @last-sent) :all-returned? all-returned?})))

(defn- one-by-one
  "One maker sends acts of one fact into a streaming lane, each when the
  one before is answered: it sends, reads the answer back through the door,
  and sends the next, for some seconds. Takes a door, the lane, the maker's
  permission, the seconds, and the number of the first act's place. Gives
  {:to-return :to-answer :other :seconds}: the times from the call of
  `send-act` to its return and to the moment at which the answer was read
  as accepted, in nanoseconds, of the accepted acts; how many acts were not
  read as accepted; and how long the sending took."
  [door lane permission seconds first-number]
  (let [began (System/nanoTime)
        ends (+ began (* 1000000000 (long seconds)))]
    (loop [i 0 to-return [] to-answer [] other 0]
      (if (<= ends (System/nanoTime))
        {:to-return to-return :to-answer to-answer :other other
         :seconds (/ (double (- (System/nanoTime) began)) 1.0e9)}
        (let [called (System/nanoTime)
              sent (send! door maker lane permission [(another-place (+ first-number i))])
              returned (System/nanoTime)
              answer (when-not (:could-not sent)
                       (door/answer-of door (:act-id sent) (:digest sent) 60000))
              read (System/nanoTime)]
          (if (= :accepted (:answer answer))
            (recur (inc i) (conj to-return (- returned called)) (conj to-answer (- read called)) other)
            (recur (inc i) to-return to-answer (inc other))))))))

(defn- d3-most
  "D3, the most acts a second that one maker holds, in both readings, for
  one setting: the rates of `at-a-rate`, one after the other, each begun
  when every send of the one before has returned; and `one-by-one`. Takes a
  door, a streaming lane that is made and warm, the maker's permission,
  what the setting is, as text, and the load."
  [door lane permission at {:keys [rates rate-seconds one-by-one-seconds]}]
  (let [held (atom [])]
    (doseq [[r rate] (map-indexed vector rates)]
      (let [got (at-a-rate door lane permission rate rate-seconds (* 1000000 (inc r)))
            in-a-second? (and (:last-took got) (<= (:last-took got) 1000000000))]
        (when in-a-second? (swap! held conj rate))
        (measured "D3 the streaming gate, the setting" at "| one maker sends" rate "acts a second for" rate-seconds
                  "s with no wait for the one before, one fact of 100 bytes each to another place | from the act's due moment to the return of send-act:"
                  (times (:from-due got))
                  "| the last act answered within a second of its due moment:"
                  (if in-a-second? "yes" "no") (if (:last-took got) (str "(" (ms (:last-took got)) " ms)") "(it did not return with an act-id)")
                  "| its answer, read once:" (pr-str (:last got)))
        (measured "D3 the same," rate "acts a second, the setting" at "| from the call of send-act to its return:" (times (:from-call got))
                  "| the most sends due and not returned at one moment:" (:most-on-way got)
                  "| the sender holds" most-senders "in send-act at once, and a send that is due over that waits for a thread"
                  "| sends that came back with a word of the door:" (reduce + (vals (:words got)))
                  (if (seq (:words got))
                    (str "| how many with each word and class of what threw: " (pr-str (:words got)))
                    "")
                  "| every send returned within 300 s of the last due moment:" (if (:all-returned? got) "yes" "no"))))
    (measured "D3 the streaming gate, the setting" at "| the rates of this run at which the last act was answered within a second of its due moment:"
              (pr-str @held) "of" (pr-str rates) "acts a second")
    (let [got (one-by-one door lane permission one-by-one-seconds 9000000)
          n (count (:to-answer got))]
      (measured "D3 the streaming gate, the setting" at "| one maker sends each act when the one before is answered, for" one-by-one-seconds
                "s: it sends, reads the answer through the door, and sends the next |" n "acts in" (ms (* 1.0e9 (:seconds got)))
                "ms, which is" (/ (Math/round (* 10.0 (/ n (:seconds got)))) 10.0)
                "acts a second | from the call of send-act to the answer read as accepted:" (times (:to-answer got))
                "| acts not read as accepted:" (:other got))
      (measured "D3 the same, one by one, the setting" at "| from the call of send-act to its return:" (times (:to-return got))))))

(defn- d3-default
  "D3's half at Rama's default, in the first cluster: a streaming lane of
  its own, warmed with acts that are not counted, and then `d3-most`."
  [{:keys [door]} {:keys [warm] :as load}]
  (let [lane :d3
        own (make! door lane)]
    (dotimes [i warm]
      (send! door maker lane own [(another-place (- i warm))]))
    (d3-most door lane own "at Rama's default" load)))

(defn- d3-at-one
  "D3's half at 1, in a cluster of its own with the module `StoreAtOne`:
  D1's first shape, and then `d3-most` in the same lane. Takes a door that
  is opened on `StoreAtOne`."
  [door {:keys [acts warm] :as load}]
  (set-up! door)
  (let [lane :d3
        own (make! door lane)
        plain (streaming-gate-times door lane own acts warm another-place)]
    (print-streaming-shape "D3 the setting at 1," "the key not marked" plain)
    (d3-most door lane own "at 1" load)))


;; ------------------------------------------------------------------------ D4

(def ^:private letter-of-three-bytes "A letter that UTF-8 writes in three bytes." "\u1100")

(defn- id-at-its-limit
  "A keyword whose text is `softland.store.door.declaration/max-id-text`
  characters: the colon, the tag, and letters of three bytes."
  [tag]
  (keyword (str tag (apply str (repeat (- declaration/max-id-text 1 (count tag)) letter-of-three-bytes)))))

(defn- text-of-bytes
  "A string whose text, quoted, is n bytes."
  [n]
  (apply str (repeat (- n 2) "x")))

(def ^:private whole-number-of-bytes
  "A whole number whose text is n bytes, the N of a big integer its last
  letter. Made once for each n: reading the digits is itself slow."
  (memoize (fn [n] (bigint (BigInteger. (str "1" (apply str (repeat (- n 2) "0"))))))))

(def ^:private marked-32
  "The keys that a lane of D4 marks before its acts of facts under marked
  keys: as many as the default lets a lane mark, each at the limit of an
  id."
  (mapv (fn [j] (id-at-its-limit (str "m" j "-"))) (range 32)))

(defn- facts-under-marked-keys
  "n facts of the act numbered i, each on an entity of its own and under
  one of `marked-32` in turn: each writes a row of the facts by value too."
  [n i]
  (mapv (fn [j] {:e (id-at-its-limit (str "e" i "-" j "-")) :k (nth marked-32 (mod j 32)) :v "0123456789"})
        (range n)))

(defn- permission-gives
  "n facts of the act numbered i, each giving a permission in `lane` to a
  person of its own, one that may see, lent from `own`, the permission of
  the giver."
  [lane own n i]
  (mapv (fn [j] (perm/permission-fact (perm/given-permission (perm/person (str "h" i "-" j)) lane own {:allows :see :salt [i j]})))
        (range n)))

(def ^:private limit-shapes
  "D4's shapes: for each limit, the act that is the heaviest for it alone,
  each other part small, as a function of the lane, the number and the
  act's own count, so that no two acts write one place; for the two limits
  of bytes, with strings and with whole numbers, whose text costs more for
  each byte. Each id is at its limit in letters of three bytes. `:at` holds
  the numbers that D4 times: the default, and powers of two about the
  ceiling. `:before` gives facts that the lane is given before the shape's
  first act, `:then` an act that D4 times after the last act of the shape,
  in the same lane. `:read` gives the text that a frame holds for the
  value, which D4 reads alone with EDN's reader, the reader of a frame. A
  whole number is one token, which no lane lets be longer than
  `softland.store.door.declaration/max-token-text`, so its shape stops at
  that bound."
  [{:limit :facts :at [256 512 1024]
    :act (fn [_ n i] {:facts (mapv (fn [j] {:e (id-at-its-limit (str "e" i "-" j "-")) :k (id-at-its-limit "k") :v "0123456789"})
                                   (range n))})}
   {:limit :facts :what "under marked keys, each fact on an entity of its own under one of the 32 keys that the lane marks first" :at [1024]
    :before (fn [lane] [{:e lane :k :softland.store/marked-keys :v (set marked-32)}])
    :act (fn [_ n i] {:facts (facts-under-marked-keys n i)})}
   {:limit :facts :what "each a give of a permission that may see, to a person of its own, lent from the maker's" :at [1024]
    :act (fn [lane n i] {:facts (permission-gives lane (perm/first-permission maker lane) n i)})}
   {:limit :based-on :at [1024 2048 4096]
    :act (fn [_ n i] {:facts [{:e (keyword (str "p" i)) :k :text :v "x"}]
                      :based-on (into {} (map (fn [j] [[[(id-at-its-limit "l") (UUID/randomUUID)] 0] j])) (range n))})}
   {:limit :builds-on :at [64 1024 2048 4096]
    :act (fn [lane n i] {:facts [{:e lane :k :softland.store/builds-on
                                  :v (mapv (fn [j] (id-at-its-limit (str "b" i "-" j "-"))) (range n))}]})}
   {:limit :marked-keys :at [32 512 1024 2048]
    :act (fn [lane n i] {:facts [{:e lane :k :softland.store/marked-keys
                                  :v (into #{} (map (fn [j] (id-at-its-limit (str "m" i "-" j "-")))) (range n))}]})
    :then ["an act of one fact under a plain key that is not marked, after the lane marks that many keys"
           (fn [_ i] {:facts [{:e (keyword (str "p" i)) :k :text :v "x"}]})]}
   {:limit :value-bytes :what "a string" :at [65536 1048576]
    :act (fn [_ n i] {:facts [{:e (keyword (str "p" i)) :k :text :v (text-of-bytes n)}]})
    :read (fn [n] (pr-str (text-of-bytes n)))}
   {:limit :value-bytes :what "a whole number whose text is that many bytes, its last letter the N of a big integer" :at [65536]
    :act (fn [_ n i] {:facts [{:e (keyword (str "p" i)) :k :text :v (whole-number-of-bytes n)}]})
    :read (fn [n] (pr-str (whole-number-of-bytes n)))}
   {:limit :act-bytes :what "strings of 64 KiB, as many as fit" :at [2097152 16777216]
    :act (fn [_ n i] {:facts (mapv (fn [j] {:e (keyword (str "p" i "-" j)) :k :text :v (text-of-bytes 65536)}) (range (quot n 65536)))})}
   {:limit :act-bytes :what "whole numbers of 64 KiB, as many as fit" :at [2097152 16777216]
    :act (fn [_ n i] {:facts (mapv (fn [j] {:e (keyword (str "p" i "-" j)) :k :text :v (whole-number-of-bytes 65536)}) (range (quot n 65536)))})}])

(defn- the-doors-part
  "The door's own part of a send of a thing, measured alone, n times each:
  the digest that the door takes, and Rama's serializer (Nippy's freeze), as
  times in nanoseconds."
  [thing n]
  (let [timed (fn [f] (f) (vec (repeatedly n (fn [] (let [t (System/nanoTime)] (f) (- (System/nanoTime) t))))))]
    {:digest (timed #(digest/readable-hex-of thing)) :freeze (timed #(nippy/freeze thing))}))

(defn- middle
  "The middle of times in nanoseconds."
  [nanos]
  (nth (vec (sort nanos)) (quot (count nanos) 2)))

(defn- base-shapes
  "D4's five shapes in the base, in the order in which they run there, each
  `{:what :act}` and `:before`, facts that the system writes in the base
  before the shape's first act; `act` is a function of the act's own count.
  `own` is the system's permission in the base, which lends each give. The
  marks of 512 keys come last but one, since every later act of the base
  reads them."
  [own]
  [{:what "4,096 entries of based-on, with one fact"
    :act (fn [i] {:facts [{:e (keyword (str "q" i)) :k :text :v "x"}]
                  :based-on (into {} (map (fn [j] [[[(id-at-its-limit "l") (UUID/randomUUID)] 0] j])) (range 4096))})}
   {:what "one string of 1 MiB, 1,048,576 bytes quoted"
    :act (fn [i] {:facts [{:e (keyword (str "q" i)) :k :text :v (text-of-bytes 1048576)}]})}
   {:what "1,024 facts, each a give of a permission that may see, to a person of its own, lent from the system's"
    :act (fn [i] {:facts (permission-gives :base own 1024 i)})}
   {:what "1,024 facts under marked keys, each on an entity of its own under one of the 32 keys that the base marks first"
    :before [{:e :base :k :softland.store/marked-keys :v (set marked-32)}]
    :act (fn [i] {:facts (facts-under-marked-keys 1024 i)})}
   {:what "a fact that marks 512 keys, each at the limit of an id"
    :act (fn [i] {:facts [{:e :base :k :softland.store/marked-keys
                           :v (into #{} (map (fn [j] (id-at-its-limit (str "m" i "-" j "-")))) (range 512))}]})}
   {:what "then an act of one fact under a plain key that is not marked, after the base marks 512 keys"
    :act (fn [i] {:facts [{:e (keyword (str "q" i)) :k :text :v "x"}]})}])

(declare d4-base)

(defn- d4-limits
  "D4, the ceiling of a lane's limits: first the least act, one fact under
  a plain key, in a lane at the default; then for each shape of
  `limit-shapes`, at each of its numbers, a lane of its own whose limits
  name that number where it is above the default. In each lane one act
  that is not counted, and then `:limit-acts` acts, each sent through the
  door into the streaming gate and timed from the call of `send-act` to its
  return. The door's own part of the last act, its digest and Rama's
  serializer, is timed alone, and the gate's work is the middle of the
  sends less the middles of those two: a bound from above, for it holds the
  cluster's own way to the gate and back. Less the least act's middle as
  well, which is that way and the least work of a gate, it is a bound from
  below. The store's ceiling is lifted for D4 alone, to four times its
  numbers, so that a lane can name a number over it. Then the five shapes
  of the ceiling's numbers through the base's gate (`d4-base`)."
  [{:keys [door door-5ms]} {:keys [limit-acts]}]
  (let [the-ceiling declaration/ceiling]
   (with-redefs [declaration/ceiling (update-vals the-ceiling (fn [n] (* 4 n)))]
    (let [least (let [lane :d4-least
                      own (make! door lane)
                      one-fact (fn [i] {:version 1 :who maker :lane lane :permission own :facts [{:e (keyword (str "p" i)) :k :text :v "x"}]})
                      _ (door/send-act door (one-fact 0))
                      sends (vec (map (fn [i] (let [t (System/nanoTime) sent (door/send-act door (one-fact i))] [(- (System/nanoTime) t) sent]))
                                      (range 1 (inc limit-acts))))]
                  (said "D4 the least act, one fact under a plain key, in a lane at the default | the streaming gate, through the door | from the call of send-act to its return:"
                        (times (map first sends)) "| the last act's answer, read once:" (pr-str (answer-word door (second (peek sends)))) "| no live read open")
                  (middle (map first sends)))]
    (doseq [[s {:keys [limit what at act before then read]}] (map-indexed vector limit-shapes)
            n at]
      (let [lane (keyword (str "d4-" s "-" n))
            own (make! door lane)
            _ (when (< (get declaration/default-limits limit) n)
                (accepted! door first-act/system lane nil [{:e lane :k declaration/limits-key :v {limit n}}]))
            _ (when before (accepted! door maker lane own (before lane)))
            counter (atom 0)
            next-act (fn [] (merge {:version 1 :who maker :lane lane :permission (perm/permission-id own)}
                                   (act lane n (swap! counter inc))))
            send-one (fn [a] (let [t (System/nanoTime) sent (door/send-act door a) took (- (System/nanoTime) t)]
                               [took sent a]))
            _ (send-one (next-act))
            sends (vec (repeatedly limit-acts (fn [] (send-one (next-act)))))
            [_ last-sent last-act] (peek sends)
            word (answer-word door last-sent)
            parts (the-doors-part (assoc last-act :act-id [lane (UUID/randomUUID)] declaration/time-part 1) limit-acts)
            work (- (middle (map first sends)) (middle (:digest parts)) (middle (:freeze parts)))
            mark (str/join " and " (keep (fn [[says holds?]] (when holds? says))
                                         [["the default" (= n (get declaration/default-limits limit))]
                                          ["the ceiling" (= n (get the-ceiling limit))]
                                          ["over the ceiling" (< (get the-ceiling limit) n)]
                                          ["under the ceiling, over the default" (< (get declaration/default-limits limit) n (get the-ceiling limit))]
                                          ["under the default" (< n (get declaration/default-limits limit))]]))]
        (said "D4" (name limit) (or what "") n (str "(" mark ")")
              "| the streaming gate, through the door | from the call of send-act to its return:" (times (map first sends))
              "| the door's own part, timed alone: its digest" (times (:digest parts))
              "| Rama's serializer, Nippy's freeze:" (times (:freeze parts))
              "| the gate's work, the middle less the two middles:" (ms work) "ms"
              "| less the least act's middle as well:" (ms (- work least)) "ms"
              (if read
                (let [text (read n)]
                  (str "| EDN's reader, the reader of a frame, of the value's text alone: "
                       (times (vec (repeatedly limit-acts (fn [] (let [t (System/nanoTime)] (edn/read-string text) (- (System/nanoTime) t))))))))
                "")
              "| the last act's answer, read once:" (pr-str word) "| no live read open")
        (when then
          (let [[says act-of] then
                sends (vec (repeatedly limit-acts
                                       (fn [] (send-one (merge {:version 1 :who maker :lane lane :permission (perm/permission-id own)}
                                                               (act-of lane (swap! counter inc)))))))]
            (said "D4" (name limit) n "| then" says "| from the call of send-act to its return:" (times (map first sends))
                  "| the last act's answer, read once:" (pr-str (answer-word door (second (peek sends)))) "| no live read open")))))
    (d4-base door-5ms limit-acts)))))

(defn- d4-base
  "D4 through the base's gate: the five shapes of the ceiling's numbers of 7
  December 2026, each in the base, one after the other, as `base-shapes`
  names them. Each act is sent by the system through a door whose wait
  reads every 5 ms, and timed from the call of `send-act` to the moment at
  which the door's wait gives the answer: the commit of the act's batch on
  the base's task, and then one sleep of the wait and one read at most.
  One act of each shape is not counted. The door's own part of the last
  act is timed alone, as for the streaming gate, and the gate's work is
  the middle less the two middles of the door's part, and less the middle
  of the least act of the base as well: the batch's own round, the wait's
  sleep and the least work of a gate."
  [door limit-acts]
  (let [own (perm/first-permission :system :base)
        counter (atom 0)
        send-one (fn [part-of]
                   (let [a (merge {:version 1 :who :system :lane :base :permission (perm/permission-id own)}
                                  (part-of (swap! counter inc)))
                         t (System/nanoTime)
                         sent (door/send-act door a)
                         answer (when-not (:could-not sent)
                                  (door/answer-of door (:act-id sent) (:digest sent) 120000))]
                     [(- (System/nanoTime) t) (or (:answer answer) (:could-not answer) (:could-not sent)) a]))
        timed (fn [part-of]
                (send-one part-of)
                (vec (repeatedly limit-acts #(send-one part-of))))
        plain (fn [i] {:facts [{:e (keyword (str "q" i)) :k :text :v "x"}]})
        least (timed plain)
        least-middle (middle (map first least))
        setting! (fn [facts] (accepted! door :system :base own facts))]
    (said "D4 the base, the least act, one fact under a plain key, in the base at the default | through the door into the base's gate, the door's wait reading every 5 ms | from the call of send-act to the moment at which the door's wait gives the answer:"
          (times (map first least)) "| the last act's answer:" (pr-str (second (peek least))) "| no live read open")
    (setting! [{:e :base :k declaration/limits-key :v {:facts 1024 :based-on 4096 :value-bytes 1048576 :marked-keys 512}}])
    (said "D4 the base | the system writes the base's limits:" (pr-str {:facts 1024 :based-on 4096 :value-bytes 1048576 :marked-keys 512}))
    (doseq [{:keys [what before act]} (base-shapes own)]
      (when before (setting! before))
      (let [sends (timed act)
            [_ word last-act] (peek sends)
            parts (the-doors-part (assoc last-act :act-id [:base (UUID/randomUUID)] declaration/time-part 1) limit-acts)
            work (- (middle (map first sends)) (middle (:digest parts)) (middle (:freeze parts)))]
        (said "D4 the base," what
              "| through the door into the base's gate | from the call of send-act to the moment at which the door's wait gives the answer:" (times (map first sends))
              "| the door's own part, timed alone: its digest" (times (:digest parts))
              "| Rama's serializer, Nippy's freeze:" (times (:freeze parts))
              "| the gate's work, the middle less the two middles:" (ms work) "ms"
              "| less the base's least act's middle as well:" (ms (- work least-middle)) "ms"
              "| the last act's answer:" (pr-str word) "| no live read open")))))

;; ------------------------------------------------------------------------ D5

(def ^:private stack-of-a-thread
  "The stack of each thread of D5, in bytes: 1 MiB, the JVM's default, which
  a thread gets when no `-Xss` names another."
  1048576)

(defn- on-a-thread
  "Calls f on a new thread with `stack-of-a-thread`. Gives :ok, :overflow
  for a stack that ran out, or what else threw."
  [f]
  (let [result (promise)
        thread (Thread. nil
                        (fn [] (deliver result (try (f) :ok
                                                    (catch StackOverflowError _ :overflow)
                                                    (catch Throwable t [:threw (.getName (class t))]))))
                        "d5" (long stack-of-a-thread))]
    (.start thread)
    (.join thread)
    @result))

(defn- nested
  "A value inside d collections, each made by `wrap` around the one inside."
  [wrap d]
  (loop [v 1 i 0] (if (< i d) (recur (wrap v) (inc i)) v)))

(defn- whole!
  "Throws for a text that is not whole: one that holds #too-deep, or the
  word for a text that could not be made."
  [t]
  (when (or (= t "#unreadable") (str/includes? t "#too-deep"))
    (throw (ex-info "not whole" {})))
  t)

(defn- frozen-on-a-large-stack
  "Nippy's freeze of v, made on a thread of 1 GiB of stack: what D5 thaws,
  so that the depth of the thaw is not bounded by that of the freeze."
  [v]
  (let [result (promise)
        thread (Thread. nil
                        (fn [] (deliver result (try (nippy/freeze v) (catch Throwable t t))))
                        "d5-freeze" (long (* 1024 1024 1024)))]
    (.start thread)
    (.join thread)
    (let [r @result]
      (if (instance? Throwable r) (throw r) r))))

(defn- deepest
  "The greatest depth in [low, high] at which (probe d) is :ok, by halving,
  with :ok at low taken as given."
  [probe low high]
  (loop [low low high high]
    (if (>= low high)
      low
      (let [mid (quot (+ low high 1) 2)]
        (if (= :ok (probe mid)) (recur mid high) (recur low (dec mid)))))))

(defn- d5-nesting
  "D5, how deep a value can nest: for each walk that a value of a fact passes
  through, the greatest depth at which it runs whole on a thread of
  `stack-of-a-thread`, of vectors, maps, sets and maps as keys. The
  store's two bounds on depth are lifted for D5, and its bounds of bytes,
  so that a gate's walk of a deep value is not refused for its size. The
  text that the EDN reader reads is made first, by the store's writer,
  which does not recurse on depth. Each walk runs warm first unless the
  JVM runs with the interpreter alone (`-Xint`), where nothing warms and
  frames are at their largest."
  []
  (let [interpreter? (some #{"-Xint"} (.getInputArguments (ManagementFactory/getRuntimeMXBean)))
        maker (perm/person :maker)
        lane :d5
        own (perm/permission-id (perm/first-permission maker lane))
        thing (fn [v] {:act-id [lane (UUID/randomUUID)] declaration/time-part 1
                       :version 1 :who maker :lane lane :permission own :facts [{:e :p :k :n :v v}]})
        record (:record (memory/decide memory/empty-record :streaming
                                       (assoc (perm/making-act lane maker maker) :act-id [lane (UUID/randomUUID)] declaration/time-part 1)))
        decided! (fn [v] (let [{:keys [outcome]} (memory/decide record :streaming (thing v))]
                           (when-not (= :accepted (:verdict outcome)) (throw (ex-info "not accepted" {})))))
        vectors (partial nested vector)
        maps (partial nested (fn [v] {:a v}))
        sets (partial nested hash-set)
        maps-as-keys (partial nested (fn [v] {v 1}))
        nests [["vectors" vectors] ["maps" maps] ["sets" sets] ["maps as keys" maps-as-keys]]
        each-nest (fn [what walk-of]
                    (mapv (fn [[kind nest]] [(str what ", " kind) (fn [d] (walk-of (nest d)))]) nests))
        walks (concat
               (each-nest "act/value?" (fn [v] (when-not (act/value? v) (throw (ex-info "no" {})))))
               (each-nest "act/normal-value" act/normal-value)
               (each-nest "the one text" (fn [v] (whole! (text/text v))))
               (each-nest "the digest of a thing that holds it" (fn [v] (digest/hex-of (thing v))))
               (each-nest "a gate's whole walk in memory" decided!)
               (each-nest "Clojure's printer, the wire's write" pr-str)
               (each-nest "the EDN reader, the wire's read, of the one text" (fn [v] (edn/read-string (text/text v))))
               (each-nest "Rama's serializer, Nippy's freeze" nippy/freeze)
               (each-nest "Rama's serializer, Nippy's thaw of what a thread of 1 GiB of stack froze"
                          (fn [v] (nippy/thaw (frozen-on-a-large-stack v)))))]
    (said "D5 how deep a value can nest | each walk on a new thread of" stack-of-a-thread "bytes of stack"
          "| the JVM" (System/getProperty "java.version") (if interpreter? "with the interpreter alone (-Xint)" "with its compilers")
          "| the store's bound today:" act/max-depth "collections")
    (with-redefs [act/max-depth 1000000000 text/max-depth 1000000000
                  declaration/default-limits (assoc declaration/default-limits :value-bytes 1000000000 :act-bytes 1000000000)
                  declaration/ceiling (assoc declaration/ceiling :value-bytes 1000000000 :act-bytes 1000000000)]
      (doseq [[what f] walks]
        (when-not interpreter? (dotimes [_ 300] (on-a-thread #(f 40))))
        (said "D5" what "| the greatest depth that runs whole:" (deepest (fn [d] (on-a-thread #(f d))) 40 200000))))))

;; ----------------------------------------------------------------------- the run

(defn- open-door
  "Opens a door on a module of a cluster, with the door's numbers when some
  are given. Gives the door. It stops the run when the door gives a word."
  [cluster module-name numbers]
  (let [door (door/open cluster module-name numbers)]
    (when (:could-not door)
      (throw (ex-info "the measures: the door did not open" {:word door})))
    door))

(defn -main
  "Runs the measures and exits. It starts a cluster, launches `Store`, says
  which tree it measures, runs D1, D2, D3's half at Rama's default and D4,
  and closes the cluster; then it starts a second cluster, launches
  `StoreAtOne`, runs D3's half at 1, and closes it. With the argument
  `small` each shape has a small load. With `ceiling` it runs D4 alone, in
  the first cluster; with `nesting`, D5 alone, in no cluster."
  [& args]
  (let [mode (first args)
        load-name (if (= "small" mode) :small :full)
        load (get loads load-name)
        launch {:tasks 4 :threads 2 :workers 2}]
    (when (= "nesting" mode)
      (d5-nesting)
      (shutdown-agents)
      (System/exit 0))
    (with-open [ipc (rtest/create-ipc)]
      (rtest/launch-module! ipc module/Store launch)
      (let [m (rama/get-module-name module/Store)
            hold {:door (open-door ipc m nil)
                  :door-5ms (open-door ipc m {:read-every-ms 5})}]
        (said "the measures of the gates, with the load" (pr-str load-name) (pr-str load)
              "| no live read is open in any measure: the run opens doors and no read path"
              "| Rama's in-process cluster, 4 tasks, 2 threads, 2 workers, one machine, every row in memory, no network: a time is a floor for a round trip and says little of a disk or a network | JVM heap limit"
              (quot (.maxMemory (Runtime/getRuntime)) (* 1024 1024)) "MB")
        (said "the tree | git rev-parse --short HEAD:" (git-says "rev-parse" "--short" "HEAD")
              "| paths under src-store that differ from that commit:"
              (let [status (git-says "status" "--porcelain" "--" "src-store")]
                (cond (= "not told" status) status
                      (str/blank? status) 0
                      :else (count (str/split-lines status))))
              "| the module" m "| each gate keeps its answers in its own tables, and no gate appends an answer to a depot")
        (said "a time of the streaming gate is to the return of send-act, which is the streaming depot's ack | a time of the base is to the read of the door's wait that gave accepted: the answer is there when the act's batch is committed on the base's task, and nothing waits for a later batch")
        (said "D1's lines of the streaming gate stand beside the M1 lines of the streaming gate in reads/runs/measures-final.txt; those are of the tree of the read build, whose door took the locks of a send from a stock that it kept, so a request's round is not in their middle | D1's lines of the base stand beside no line of that file: its lines of the base are to an answer that the door's read gave only for a closed batch, and this store closes no batch")
        (set-up! (:door hold))
        (when-not (= "ceiling" mode)
          (d1-streaming hold load)
          (d1-base (:door hold) 200 0 load)
          (d1-base (:door-5ms hold) 5 300000 load)
          (d2-again hold load)
          (d3-default hold load))
        (d4-limits hold load)))
    (when (= "ceiling" mode)
      (shutdown-agents)
      (System/exit 0))
    (with-open [ipc (rtest/create-ipc)]
      (rtest/launch-module! ipc StoreAtOne launch)
      (let [m (rama/get-module-name StoreAtOne)]
        (said "D3 at 1 | a second cluster of the same shape, with the module" m
              "| it is the module Store by its own definition, with" setting "set to 1 for the topology streaming-gate at the launch")
        (d3-at-one (open-door ipc m nil) load)))
    (said "not measured here: a real cluster, the base on one, a disk, a network, a second node, a gate with a live read open")
    (println (str/join " " ["the measures ran to their end;" "they prove nothing"]))
    (shutdown-agents)
    (System/exit 0)))
