(ns softland.store.door
  "The door: the one piece of code by which a maker's act goes into the
  store and its answer comes back. Of Rama it uses four calls of the client:
  `foreign-depot`, `foreign-query`, `foreign-append!` and
  `foreign-invoke-query`.

  A gate is the authority. Before the depot the door does what laws 5, 49
  and 54 give it and nothing more (`softland.store.door.additions`): it
  turns away a thing over a ceiling of the code, which is then not an act;
  it appends no `:based-on` that is not ids to whole numbers (law 39); it
  makes the act id from her `:who`, `:lane` and `:pick`; it stamps the act
  id, the time, the rules edition, the base point and the sign-in outcome;
  and it takes law 54's digest of what she sent. It checks nothing else of
  the act's form and nothing of standing: an act that a gate will refuse
  is appended, is refused under its own act id with the gate's word, and
  leaves no fact in the record (12 October, entry 7). Anything else that
  appends to a depot is held to the same ceilings by a gate
  (`softland.store.door.declaration/check`).

  Everything goes plain into a depot: the maker's act as she gave it, her
  signature with it, and the five stamps. A depot keeps the thing for
  good, whatever a gate decides of it, and any client of the cluster that
  reads a depot reads each value.

  The sender. The door does not check that the sign-in's party is the who
  that the act names: a thing in which they differ is a stray, which a gate
  answers under no id (`softland.store.door.declaration/stray-reasons`).
  The outcome is the runtime's and Auth's, and the door stamps it as its
  caller gives it, with no token and no email: its form has no part that
  could hold one.

  The base point. The door is opened with a function that gives, for a
  lane, the base point that the lane's own task holds (law 5; brief H gives
  the real one), and stamps what it gives. That the stamp costs no extra hop
  is not shown here (`proofs/LAWS.md`, section L).

  A word is one of the door's own eleven (`softland.store.door.words`): a map
  that holds `:could-not`. No call throws for what a maker gave.

  The door keeps nothing between two calls: no act id, no thing that it
  sent, no digest, no time, no lane's depot. So any opened door serves any
  maker, and a lane, an act id and a digest that one door gave read the
  answer through another, in this process or a later one. It reads the
  answer of an act from the record, by the query, and never from a log. It
  borrows four handles of Rama's client and the opener's function for the
  base point; the opener owns the cluster handle, and nothing closes the
  door."
  (:require [com.rpl.rama :as rama]
            [softland.store.door.additions :as additions]
            [softland.store.door.wait :as wait]
            [softland.store.door.words :as words])
  (:import [java.io Writer]))

;; --------------------------------------------------------- the door as a value

(defn- printed
  "The text that a door prints as. No handle is in it, whatever prints the
  door. That is care and no guard: code of the same process can reach a
  field of any object."
  [module]
  (str "#<door " module ">"))

(deftype Door [module
               streaming-depot
               microbatch-depot
               answer-query
               depot-query
               numbers
               base-point]
  Object
  (toString [_] (printed module)))

(defmethod print-method Door [^Door door ^Writer w]
  (.write w (.toString door)))

(defmethod print-dup Door [^Door door ^Writer w]
  (.write w (.toString door)))

(alter-meta! #'->Door assoc
             :private true
             :doc "Makes an opened door: the module's name, four borrowed handles
  of Rama's client, its numbers, and the opener's function for the base
  point.")

;; ------------------------------------------------ the calls of Rama's client

(defn- what-threw
  "When the throw is an `InterruptedException`, the thread's interrupt mark
  is set again first: Rama's client clears the mark when it throws, the door
  turns the throw into a word, and without the mark the maker's thread would
  not know that it was interrupted."
  [^Throwable t]
  (when (instance? InterruptedException t)
    (.interrupt (Thread/currentThread)))
  {:threw (.getName (class t)) :said (.getMessage t)})

(defn- attempt
  "Every call of Rama's client that the door makes after its opening goes
  through here, so none of them throws out of a call of the door."
  [f]
  (try [:ok (f)]
       (catch Throwable t [:threw (what-threw t)])))

(defn- append!
  "One round trip. `depot` is the lane's depot, as `depot-of` read it.

  The streaming depot is appended to with the ack level :ack: the call
  returns when the streaming gate has processed the thing and its rows are
  visible. The microbatch depot with :append-ack: the call returns when the
  depot holds the thing. No stream topology reads that depot, so :ack would
  wait for nothing more, and the level says what is meant. The microbatch
  gate decides the thing in a batch of its own time, which the append does
  not wait for. Either return is a signal and never the answer.

  An append that threw may have gone through. Rama holds a caller in one
  append for as long as its client's own time limit
  (`foreign.depot.operation.timeout.millis`); the door sets none of Rama's
  settings."
  [^Door door depot thing]
  (let [[outcome got] (attempt (fn []
                                 (if (= :microbatch depot)
                                   (rama/foreign-append! (.-microbatch-depot door) thing :append-ack)
                                   (rama/foreign-append! (.-streaming-depot door) thing :ack))))]
    (if (= :threw outcome) [:threw got] [:ok])))

(defn- read-answer
  "One round trip, to one task, the task of the lane. What must hold: the
  lane and the act id are UUIDs (`answer-of` tests them). The query's
  arguments, the lane to route by and the act id, are brief H's to take:
  the module's query of the list before took one act id that held its
  lane."
  [^Door door lane act-id]
  (attempt (fn [] (rama/foreign-invoke-query (.-answer-query door) lane act-id))))

(defn- depot-of
  "One round trip, to the lane's task. What must hold: the lane is a UUID.

  The lane's own depot setting is the one home of a lane's depot: no act id
  says it, so the door reads it for each send. A read that gives no depot's
  word says that the lane is not made, and the depot is the one that the
  lane starts with (`softland.store.door.additions/depot-as-said`). A read
  that threw has not said \"not made\", so it gives a word and no depot. The
  door remembers no lane's depot between two calls: that would be a kept
  copy of what the cluster holds."
  [^Door door lane]
  (let [[outcome got] (attempt (fn [] (rama/foreign-invoke-query (.-depot-query door) lane)))]
    (if (= :threw outcome)
      [:word (words/word :read-the-lanes-depot (assoc got :lane lane))]
      [:ok (additions/depot-as-said lane got)])))

;; ------------------------------------------------------------------ the clock

(defn- server-clock
  "The time on the act: milliseconds since 1970. It is another clock than
  the one that the waits count with (`after`): this one says a time of day
  and can go back when the server's clock is set."
  []
  (System/currentTimeMillis))

;; ------------------------------------------------------------------ the waits

(defn- after
  "A moment and a span, both in nanoseconds of the JVM's `nanoTime`. That
  clock never goes back, its numbers mean something only as differences,
  and they may wrap round the range of a long. So moments are added and
  compared without the overflow check; a span is
  `softland.store.door.wait/longest-wait-ms` at most, which keeps each
  difference in range."
  [moment span]
  (unchecked-add (long moment) (long span)))

(defn- left
  "Nanoseconds until a moment: zero or less when it has passed."
  [moment]
  (unchecked-subtract (long moment) (System/nanoTime)))

(defn- passed?
  [moment]
  (not (pos? (left moment))))

(defn- sleep-for
  "`span` is in nanoseconds; the sleep is a millisecond at least. False says
  that the thread was interrupted in the sleep; its interrupt mark is set
  again, and a wait that gets false ends as if its time had passed."
  [span]
  (try (Thread/sleep (long (max 1 (quot (+ span 999999) 1000000))))
       true
       (catch InterruptedException _
         (.interrupt (Thread/currentThread))
         false)))

(defn- read-answer-until
  "The wait. `ends` is the moment of the `nanoTime` clock at which the door
  stops starting reads; `answer-of` says how far that reaches. A read that
  threw ends the wait at once."
  [^Door door lane act-id ends]
  (let [every (* 1000000 (long (:read-every-ms (.-numbers door))))
        nap (fn [] (sleep-for (min every (left ends))))]
    (loop []
      (let [[outcome got] (read-answer door lane act-id)]
        (cond
          (= :threw outcome) [:threw got]
          (some? got) [:answer got]
          (passed? ends) [:nothing]
          (nap) (recur)
          :else [:nothing])))))

;; ------------------------------------------------------------------ the calls

(defn open
  "`module-name` is the name that Rama gives the module `Store`. `given`,
  when the opener gives it, is a map with `:read-every-ms`
  (`softland.store.door.wait/default-numbers`) and `:base-point`, a
  function from a lane to the base point that the lane's own task holds. A
  door opened with no such function opens, and each of its sends ends in
  `:stamp-the-base-point` with nothing appended. Gives a door, or the word
  `:find-the-module`; no door is then opened.

  Four round trips, once for a process and on no act's way. The door uses
  the handles from every maker's thread. A door holds nothing that a call
  changes, so a process can open one door or several. Opening checks
  nothing of who opens it."
  ([cluster module-name] (open cluster module-name nil))
  ([cluster module-name given]
   (try
     (->Door module-name
             (rama/foreign-depot cluster module-name "*streaming-depot")
             (rama/foreign-depot cluster module-name "*microbatch-depot")
             (rama/foreign-query cluster module-name "answer-by-act-id")
             (rama/foreign-query cluster module-name "depot-of-lane")
             (wait/numbers given)
             (let [f (try (get given :base-point) (catch Throwable _ nil))]
               (when (fn? f) f)))
     (catch Throwable t
       (words/word :find-the-module (assoc (what-threw t) :module module-name))))))

(defn- send-one
  "One thing into its lane's depot; `send-act` says what it gives.
  `read-depot` takes a lane and gives what `depot-of` gives. It is called
  once, after the thing was read to its end and stamped, so a thing that
  ends in a word of the door's costs no read of a depot."
  [^Door door thing signed-in read-depot]
  (let [ready (additions/prepared thing {:signed-in signed-in
                                         :door-time (server-clock)
                                         :base-point (.-base-point door)})]
    (if (:could-not ready)
      ready
      (let [{:keys [lane act-id digest]} ready
            [outcome depot] (read-depot lane)]
        (if (= :word outcome)
          depot
          (let [[outcome threw] (append! door depot (:thing ready))]
            (if (= :threw outcome)
              (words/word :append-cleanly (assoc threw :lane lane :act-id act-id :digest digest))
              {:lane lane
               :act-id act-id
               :digest digest
               :ack (get words/acks depot)})))))))

(defn send-act
  "Takes a maker's thing into its depot: her act, with her signature beside
  it where signatures are on. `signed-in` is the outcome of her sign-in, as
  the runtime and Auth give it: `{:who :verifier :at}`, `:verifier` the id
  of the sign-in way or, for the base's first acts, `:deploy`. Gives
  {:lane :act-id :digest :ack}, or one of the door's own words.

  `:act-id` is the one made from her `:who`, `:lane` and `:pick`
  (`softland.store.door.ids/act-id`): her tool makes the same before she
  sends, so a series has all its ids before its first act is sent (6
  October, entry 5). The door makes no random id. `:digest` is law 54's
  digest of what she sent, as 64 hex characters: without the stamps and
  without her signature, so the same act through two doors, at two times,
  at two base points, signed by two of her keys, has one digest. `:ack` is
  a signal and never the answer (`softland.store.door.words/acks`).

  What the door stamps, and the order of its steps, is
  `softland.store.door.additions/prepared`. Then one round trip reads the
  depot of the act's lane, from the lane's own setting, and the thing is
  appended to that depot and to no other. A send is the function's read of
  the base point, the read of the depot and the append; `send-acts` reads
  each lane's depot once for a series.

  When the append throws, the word is `:append-cleanly`, with the lane, the
  act id and the digest: the door does not know whether the depot holds the
  thing. It is the one word of which \"nothing was appended\" cannot be
  said. The door sends nothing again; the maker reads the record.

  The time on the act. `:door-time` is the clock of the server that runs
  the door, read once in a call. It is the one read of a clock on the way
  of an act through the store. No gate reads a clock for a verdict but
  through a fact sealed into a line (law 8). A second send of one act
  carries the clock, the base point and the sign-in of the second send;
  law 54's digest leaves them out, so both sends have one digest and read
  one answer as their own.

  The order of two sends. When the call returns, its append is over: it was
  acked or it threw. So two sends that one maker makes one after the other
  reach the depot in that order. A lane is one partition of its depot, in
  the streaming depot and in the microbatch depot. So the order of the two
  sends is the order of the two decisions, without a failure.

  The call runs on the maker's thread and holds it until it returns. A
  thread whose interrupt mark is set when a call of Rama's client is made
  gets that call's throw at once, as the word of that call, with its mark
  set again; such an append can have gone through.

  Limits. The door appends nothing over a ceiling of the code
  (`softland.store.door.ceilings`): a thing with no end is turned away
  there, at the bytes ceiling. The function for the base point is the
  opener's: a call of it that does not come back holds the maker's thread."
  [^Door door thing signed-in]
  (send-one door thing signed-in (fn [lane] (depot-of door lane))))

(defn send-acts
  "A series: takes each thing of `things` into its lane's depot, in the
  order given, each under the same sign-in. Gives a vector with one result
  for each thing that was tried, each as `send-act` gives it.

  It stops at the first thing that ends in a word of the door's, which is
  then the last result: a later act of a series can rest on an earlier one,
  and the maker sends the rest again, each with its own pick, which gives
  the same act id.

  One read of a lane's depot serves every act of the series in that lane:
  n acts of one lane are one read and n appends. The depot that was read is
  held for this one call and for no longer. Each act carries the door's
  clock as it was read for that act.

  A thing that is no sequence ends in `:read-the-act`, as a thing that is
  no act does. Everything else is as `send-act` says."
  [^Door door things signed-in]
  (let [depots (volatile! {})
        read-depot (fn [lane]
                     (if-let [depot (get @depots lane)]
                       [:ok depot]
                       (let [[outcome got :as read] (depot-of door lane)]
                         (when (= :ok outcome) (vswap! depots assoc lane got))
                         read)))
        step (fn [left] (try (when-let [left (seq left)] [(first left) (rest left)])
                             (catch Throwable _ :threw)))]
    (loop [results []
           left (if (sequential? things) things [nil])]
      (let [stepped (step left)]
        (cond
          (nil? stepped) results
          (= :threw stepped) (conj results (words/word :read-the-act nil))
          :else
          (let [[thing more] stepped
                result (send-one door thing signed-in read-depot)]
            (if (:could-not result)
              (conj results result)
              (recur (conj results result) more))))))))

(defn answer-of
  "`lane`, `act-id` and `digest` are what `send-act` gave. `bound-ms`, when
  the maker wants to wait, is a bound in milliseconds. Gives one of four
  answers (`softland.store.door.words/answer`), or the word
  `:read-the-answer` when a read threw: a read that failed has not said
  \"nothing yet\".

  The door compares two hex texts: it holds no thing to take a digest of.
  So the call gives the same for a lane, an act id and a digest that a
  maker kept from a process before, or got through another door.

  \"Nothing yet\" does not mean refused, and it does not mean that nothing
  is on a depot. It is the answer in states that the door cannot tell
  apart: nothing was ever sent under the act id; a thing is on its depot
  and not decided; a microbatch act is decided and its batch is not yet
  committed on the lane's task; the thing is a stray, which the door sends
  only when the who that it names is not the party who signed in; the lane
  or the act id given is no UUID, for which the door makes no read at all.

  \"Not mine\" is said only of a thing that differs from the one that the
  answer is of in what she sent: a maker's own second send reads the answer
  as her own (`send-act`).

  The wait is one question about one act id, with no subscription. With no
  bound, or one that is not above zero: one read. It ends at the first read
  that gives an answer, \"not mine\" too, or that throws. A thread that is
  interrupted in the sleep ends the wait as if the bound had passed, with
  its mark set again.

  How far the bound reaches. It says when the door stops starting reads:
  the last read starts at the bound and none after it. A read that is on
  its way then takes its own time, and Rama decides how long that is, by
  the module's option `topology.query.timeout.millis`; the door sets none
  of Rama's settings. So a wait can outlast its bound by one read that the
  cluster does not answer."
  ([door lane act-id digest] (answer-of door lane act-id digest 0))
  ([^Door door lane act-id digest bound-ms]
   (if-not (and (uuid? lane) (uuid? act-id))
     (words/answer nil digest)
     (let [bound (if (and (number? bound-ms) (try (pos? bound-ms) (catch Throwable _ false)))
                   (try (long (min bound-ms wait/longest-wait-ms)) (catch Throwable _ 0))
                   0)
           ends (after (System/nanoTime) (* 1000000 bound))
           [outcome got] (read-answer-until door lane act-id ends)]
       (case outcome
         :threw (words/word :read-the-answer (assoc got :lane lane :act-id act-id))
         :answer (words/answer got digest)
         (words/answer nil digest))))))
