(ns softland.store.gate.walk
  "The walk of one thing: the decision of one thing that arrived on a gate's
  depot, as a pure function of the thing and of the rows that it asks for.
  It reads nothing and writes nothing itself.

  Anything can arrive: the door is not the only sender. A decision is made
  of the thing, the gate's word, and rows of the gate's record. The walk
  does not know beforehand which rows: a permission names the one that it
  is lent from, and a row must be read to learn it. So it is a walk in
  steps. `begin` takes the gate's word and the thing; `reads` says what the
  walk wants read now; `resume` takes what those reads gave. When `reads`
  is empty the walk is done, and `outcome` says what happened and which
  rows to write. Whoever drives it, a gate against its tables or a proof
  against a map (`softland.store.record.in-memory`), does nothing but read
  what is asked and write what is given, so the two cannot decide apart.

  A read is `[which key]`:

    [:answer key]         the row of the answers under that key
    [:fact key]           the row of the facts at that place
    [:owners lane-text]   how many owner permissions of the lane stand on
                          their own (`softland.store.gate.decision/owners-key`)
    [:holder-run from to limit]
                          one holder's run in the order by holder,
                          `[from, to)`, its first `limit` keys at most, as
                          a map from each key to its stamp
                          (`softland.store.gate.decision/holder-run-key`)
    [:last-stamp lane-text]

  `resume` takes a map from each read to what it gave, nil for nothing
  there.

  The order. A stray gets no answer. An act-id that has an answer is not
  decided again: one act-id has one answer, that of the first thing that
  the gate decided under it, whether a later thing is the same act again
  or a different one. A thing for a lane of the other gate is a stray
  too, `:lane-of-the-other-gate`, and is told with the answer's read
  (`begin`). Then the door's declaration, held to the store's
  ceiling, and the time on the thing; the digest and the weight in one
  walk of the thing; the standing; the lane's limits, and the declaration
  held to them; the places; whether the gate can keep the act whole, by
  its weight; the lane's marked keys, only for an act that no check
  refused; the stamp; the writes. A later stage's rows are read only when
  the earlier checks passed. A thing over the ceiling is refused
  before a row of its lane is read, and the lane's limits are read only
  for a sender with standing: so the answer to a sender with none says
  nothing of them. An act that makes its lane is held to the limits that
  it writes (`softland.store.gate.first-act/limits-at-making`); any other,
  to those that stood before it.

  No function that it calls throws on what arrives, so no thing can stop a
  partition: a refusal is data, an answer with a reason word. It reads no
  clock and takes no random number. So the same thing against the same
  rows gives the same rows, with the same stamp, whenever it is decided.

  What a driver must hold, and this code cannot: that it reads on the task
  that holds the lane's rows; that it decides the things of a partition in
  the depot's order, each against the rows that the things before it
  wrote; and that between the first read and the last write of one thing
  it gives its task to no other event."
  (:require [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.store.gate.decision :as decision]
            [softland.store.gate.first-act :as first-act]
            [softland.store.gate.stamp :as stamp]
            [softland.store.record.rows :as record]))

(defn- read-of
  "The read of a key that a check of `softland.store.gate.decision` wants.
  The key of a holder's count is its read."
  [lane-text k]
  (cond
    (= decision/owners-key k) [:owners lane-text]
    (decision/holder-run-key? k) k
    :else [:fact k]))

(defn- key-of
  "The key under which the checks hold what a read gave."
  [[which k :as read]]
  (case which
    :owners decision/owners-key
    :holder-run read
    k))

(defn- done
  [state outcome]
  (assoc state :reads [] :outcome outcome))

(defn- asking
  "The state that waits for the reads of some keys of the checks."
  [state ks]
  (assoc state :reads (mapv #(read-of (:lane-text state) %) ks)))

(declare step)

(defn- to-stage
  [state stage]
  (step (assoc state :stage stage)))

(defn- finish
  "The stamp and the writes: the last stage. The lane's line is written
  first."
  [{:keys [gate thing act-id act lane rows refused refused-standing declarations-reason
           digest weight time last-stamp since-by-place makes?] :as state}]
  (let [stamp (stamp/next-stamp last-stamp)
        in-hand (if refused
                  {}
                  {:since-by-place (or since-by-place {})
                   :place-rows rows
                   :level-from stamp})
        record-writes (decision/writes act-id act refused stamp time digest in-hand)
        line-writes (decision/line-writes act-id thing refused stamp time digest weight
                                          (decision/kept-bound declarations-reason refused-standing refused
                                                               (boolean (and act (decision/held-through-everyone? act rows)))))]
    (done state {:verdict (or refused :accepted)
                 :stamp stamp
                 :act act
                 :makes? (boolean (and makes? (nil? refused)))
                 :writes (into (vec line-writes) record-writes)})))

(defn- declared
  "Goes on with what the declaration gave the thing, `{:ok act :measured
  counts}` or `{:refuse reason}`: the digest and the weight, then the
  standing, or the stamp of a refusal."
  [{:keys [thing] :as state} {act :ok declarations-reason :refuse :as checked}]
  (let [{:keys [digest weight]} (digest/weighed thing (decision/weighing-bound declarations-reason)
                                                (nil? declarations-reason))
        state (assoc state
                     :act act
                     :checked checked
                     :declarations-reason declarations-reason
                     :digest digest
                     :weight weight)]
    (if declarations-reason
      (to-stage (assoc state :refused declarations-reason :refused-standing declarations-reason) :stamp)
      (to-stage state :standing))))

(defn- held
  "Goes on with the declaration held to the numbers of the lane: the
  places, or the stamp of a refusal."
  [state limits]
  (if-let [word (:refuse (declaration/held-to (:checked state) limits))]
    (to-stage (assoc state :refused word) :stamp)
    (to-stage state :places)))

(defn- step
  "Goes on from the state's stage until the walk wants a read or is done."
  [{:keys [gate thing act rows] :as state}]
  (case (:stage state)
    :declaration
    (declared (assoc state :time (decision/time-on thing)) (declaration/check thing))

    :standing
    (let [wanted (decision/standing-wanted act rows)]
      (if (seq wanted)
        (asking state wanted)
        (let [word (decision/standing gate act rows (decision/hex-for-its-permission thing act rows))]
          (if word
            (to-stage (assoc state :refused word :refused-standing word) :stamp)
            (to-stage (assoc state :makes? (decision/makes-the-lane? gate act rows)) :limits)))))

    ;; The numbers that stood before this act, read once its sender has
    ;; standing; the act that makes the lane is held to its own, and the act
    ;; that writes the lane's limits again to the ones before it.
    :limits
    (if (:makes? state)
      (held state (first-act/limits-at-making act))
      (let [limits-key (decision/limits-place (:lane state))]
        (if-not (contains? rows limits-key)
          (asking state [limits-key])
          (held state (decision/limits-of (get rows limits-key))))))

    ;; The places, and then the weight: an act that every check took and
    ;; that the gate could not keep whole is refused, before a row of its
    ;; marked keys is read.
    :places
    (let [wanted (decision/places-wanted gate act rows)]
      (if (seq wanted)
        (asking state wanted)
        (let [word (or (decision/places gate act rows)
                       (decision/not-kept-whole (:weight state)))]
          (cond
            word (to-stage (assoc state :refused word) :stamp)
            (decision/reads-marked-keys? act) (to-stage state :marks)
            :else (to-stage state :stamp)))))

    ;; The lane's marked keys, and the row before of each place under one:
    ;; each row is read once, since an earlier stage may have read it.
    :marks
    (let [marks-key (decision/marked-keys-place act)]
      (if-not (contains? rows marks-key)
        (asking state [marks-key])
        (let [since (decision/since-by-place act (get rows marks-key))
              before (decision/rows-before-needed since rows)]
          (if (seq before)
            (asking state before)
            (to-stage (assoc state :since-by-place since) :stamp)))))

    :stamp
    (if (contains? state :last-stamp)
      (finish state)
      (assoc state :reads [[:last-stamp (:lane-text state)]]))))

(def other-gates-stray
  "The word of a stray that is a thing for a lane of the other gate
  (`softland.store.door.declaration/stray-reasons`)."
  :lane-of-the-other-gate)

(defn begin
  "Takes the gate's depot word, `:streaming` or `:microbatch`, and a thing
  as it arrived on that gate's depot. Gives the walk's state. An act-id
  names no depot, so the first read is the same for both gates: the answer
  under the thing's act-id in this gate's own record.

  The other gate. For a thing whose lane starts with the other gate's
  depot (`softland.store.gate.first-act/starts-with-the-other-gates-depot?`,
  read from the lane's id alone) the row of the lane's depot is read too,
  from this gate's own record. When this gate holds no such row, the lane
  is the other gate's, and the thing is a stray (`resume`): the door sends
  nothing to the gate that does not have the lane, so only another
  appender put it here. This gate then keeps the thing's digest under the
  word and nothing under the lane's keys: no answer, no row of the line
  and no stamp.

  Why no answer. An act-id names no depot, so both gates keep an answer
  under one key (`softland.store.record.rows/answer-key`). When this gate
  refused such a thing by a word of its own, the same thing on both depots
  had two answers under one act-id with one digest, an accept and that
  refusal, and this gate kept a line and a count of stamps for a lane that
  it never had. No table of the other gate is read for it: the test is
  this gate's own row and the lane's id, so a second run gives it again.
  Asking the row leaves room for a lane whose depot can change."
  [gate-depot thing]
  (if-let [stray (declaration/stray-reason thing)]
    (done {:gate gate-depot :thing thing}
          {:stray stray :writes [[:stray stray (digest/hex-of thing)]]})
    (let [[lane act-uuid :as act-id] (:act-id thing)]
      {:gate gate-depot
       :thing thing
       :act-id act-id
       :lane lane
       :lane-text (declaration/id-text lane)
       :rows {}
       :stage :answer
       :reads (cond-> [[:answer (record/answer-key lane act-uuid)]]
                (first-act/starts-with-the-other-gates-depot? gate-depot lane)
                (conj [:fact (decision/depot-place {:lane lane})]))})))

(defn reads
  "What the walk wants read now, each as `[which key]`. Empty when the walk
  is done."
  [state]
  (:reads state))

(defn resume
  "Takes the state and a map from each read that `reads` named to what it
  gave. Gives the state after: one that wants more reads, or one that is
  done."
  [state got]
  (case (:stage state)
    :answer
    (let [[answer-read depot-read] (:reads state)]
      (cond
        (some? (get got answer-read))
        (done state {:repeat true :writes []})

        (and depot-read (nil? (get got depot-read)))
        (done state {:stray other-gates-stray
                     :writes [[:stray other-gates-stray (digest/hex-of (:thing state))]]})

        depot-read
        (to-stage (assoc-in state [:rows (nth depot-read 1)] (get got depot-read)) :declaration)

        :else
        (to-stage state :declaration)))

    :stamp
    (step (assoc state :last-stamp (get got (first (:reads state)))))

    (step (update state :rows into
                  (map (fn [[which k :as read]]
                         [(key-of read)
                          (cond
                            (= :holder-run which) (decision/run-as-read (get got read))
                            (record/permission-place? k) (record/read-as-a-permission (get got read))
                            :else (get got read))]))
                  (:reads state)))))

(defn outcome
  "What happened, for a walk that is done; nil for one that is not. One of:

    {:stray word :writes [[:stray word hex]]}
        the thing got no answer; the one write keeps its digest under its
        word, and is the same write however often it runs. A thing for a
        lane of the other gate among them (`begin`)
    {:repeat true :writes []}
        its act-id has an answer; nothing is decided and nothing is
        written, whether the thing is the one that the answer is of or
        another
    {:verdict :accepted :stamp n :act act :makes? b :writes [...]}
    {:verdict word :stamp n :act act-or-nil :makes? false :writes [...]}
        the act was taken, or refused with its word; `:act` is nil when
        the declaration refused the thing

  `:writes` is each row to write, as `[which key row]`, in the order given
  (`softland.store.gate.decision`, `writes` and `line-writes`): nothing
  stands behind the last write."
  [state]
  (:outcome state))
