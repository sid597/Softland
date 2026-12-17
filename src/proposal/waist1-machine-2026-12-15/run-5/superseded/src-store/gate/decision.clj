(ns softland.store.gate.decision
  "The checks of the decision of one act, after the door's declaration, as
  functions of an act and of rows; and the rows that a decision writes, as
  data. Pure code. No function reads a PState, a clock or a random source:
  a walk reads the rows, calls these, and writes what they give
  (`softland.store.gate.walk`). So the same checks serve each gate, and a
  function gives the same answer when Rama runs an event again.

  An act is an act in its one form on arrival
  (`softland.store.door.declaration/check`). `rows` is a map from the key
  of a place of the facts to its row; a key that was read is in it also
  when its place is empty, with nil. Under `owners-key` it holds a number
  when one was asked for, and under the key of a holder's run
  (`holder-run-key`) what that run held. A gate's depot is `:streaming` or
  `:microbatch`.

  The checks do not know beforehand which rows they need: a permission
  names the one that it is lent from, and a row must be read to learn it.
  So each of the two steps says what it wants next of rows that `rows` does
  not hold (`standing-wanted`, `places-wanted`), a walk reads those and
  asks again, and when a step wants nothing its check gives the word
  (`standing`, `places`). `standing-wanted` wants no row above a
  permission that already refuses the act for its holder, and
  `places-wanted` asks the run of a holder only of an act that the rows
  in hand do not refuse; its other reads are asked whatever the other
  facts of the act hold.

  The order of the checks is the order of the reasons: when an act has two
  faults, the check that comes first gives the recorded word. A check that
  examines facts takes them in the act's order.

  One act is one moment. Each fact is held against the rows as they were
  before the act, and so against what its author held just before it; no
  fact is held against what an earlier fact of the same act writes. Then
  the result is held as a whole (`whole-fault`). All of an act is taken,
  or none of it is written.

  No check reads a row of the other gate's record, the time on the act, or
  a stamp that the act carries. No check reads a lane's marked keys, so a
  refused act pays nothing for them.

  The lane's depot is this gate's with no read, for a lane that is made
  here. A gate's record holds rows only for lanes of its depot: a row is
  written only by an accept; an accept happens in a lane that is made here,
  or makes it; a making act is right only for the gate of the depot that
  the lane starts with; and no act changes a depot. So a row at the place
  of the act's permission, or at the lane's depot place, says that the
  lane is this gate's."
  (:require [clojure.set :as set]
            [softland.store.act :as act]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.store.gate.chain :as chain]
            [softland.store.gate.first-act :as first-act]
            [softland.store.record.rows :as record]))

;; -------------------------------------------------------- the time on the act

(defn time-on
  "Milliseconds since 1970: what the door wrote from the clock of its
  server, or whatever else appended the thing wrote there. This code knows
  only that it is a whole number not below zero. Nil for a thing with no
  usable time, which the declaration refuses `:no-door-time`. A label
  beside the stamp: no check reads it, and no stamp holds it."
  [thing]
  (declaration/usable-time thing))

;; ------------------------------------------------------------ what is in hand

(def owners-key
  "Under this key `rows` holds how many owner permissions of the act's lane
  stand on their own: those that allow owning, cover the lane's default
  group, are lent from nothing, and were not ended. A gate
  keeps them as a set for each lane and reads its size. The check of the
  whole asks for it only for an act that takes an owner away and makes
  none."
  :owners)

(defn holder-run-key
  "Under this key `rows` holds one holder's run in the order by holder as it
  was before the act, in the act's lane, its first `limit` keys at most:
  `{:count n :ids [id ...]}`, how many keys, and the id of the permission
  that each names (`run-as-read`). The key is the walk's read of it
  (`softland.store.gate.walk`): the two ends of the run
  (`softland.store.record.rows/by-holder-run`) and the limit."
  [lane holder limit]
  (let [[from to] (record/by-holder-run lane holder)]
    [:holder-run from to limit]))

(defn holder-run-key?
  [k]
  (and (vector? k) (= :holder-run (first k))))

(defn run-as-read
  "What the checks hold of a holder's run, from what a read of it gave: a
  map from each key of the run to its stamp, or nil. nil stays nil: a run
  that was not read."
  [run]
  (when (some? run)
    {:count (count run)
     :ids (into [] (keep record/permission-of-by-holder-key) (keys run))}))

(defn- place-of
  [act fact]
  (record/place-key (:lane act) (:e fact) (:k fact)))

(defn permission-place
  "nil for an act that names no permission."
  [act]
  (when-let [id (:permission act)]
    (chain/place (:lane act) id)))

(defn depot-place
  [act]
  (record/place-key (:lane act) (:lane act) :softland.store/depot))

(defn- lane-is-the-other-gates?
  [gate-depot act]
  (first-act/starts-with-the-other-gates-depot? gate-depot (:lane act)))

(defn- permission-fact?
  [fact]
  (= declaration/permission-key (:k fact)))

(defn- end-fact?
  [fact]
  (and (permission-fact? fact) (nil? (:v fact))))

(defn- missing
  "Of some keys, each once, those that `rows` does not hold."
  [rows ks]
  (into [] (comp (remove nil?) (remove #(contains? rows %)) (distinct)) ks))

(defn- under
  "What the checks of an act's facts hold of the permission that the act
  names, or nil for an act that names none: `:id`; `:says`, what the
  permission says; `:allows`, what it allows at this moment
  (`softland.store.gate.chain/allows-now`); `:depth`, how many
  permissions its chain holds, its own counted; and `:top`, the id of the
  permission at the top of its chain, which stands on its own, with
  `:through-everyone?`, whether everyone holds that one. What must hold:
  `standing` gave nil for the act."
  [act rows]
  (when-let [id (:permission act)]
    (let [{:keys [values ids]} (chain/climb (:lane act) id rows)]
      {:id id :says (first values) :allows (chain/allows-now values) :depth (count values)
       :top (peek ids)
       :through-everyone? (contains? act/everyone (:holder (peek values)))})))

;; ----------------------------------------------------------------- standing

(defn- holder-fault
  "What the act's permission says against the act, read from the act and
  the one row."
  [act says]
  (when-not (chain/held-by? (:holder says) (:who act))
    :who-not-the-permissions-holder))

(defn- ends-only-her-own?
  "True for an act all of whose facts end a permission whose holder is the
  act's author: the party that the permission names, and nobody who holds
  it through everyone. What must hold: the rows of the act's places are in
  `rows`."
  [act rows]
  (every? (fn [fact]
            (and (end-fact? fact)
                 (= (:who act) (:holder (record/held-permission (get rows (place-of act fact)))))))
          (:facts act)))

(defn- system-writes-only-the-limits?
  "True for an act of the system whose one fact is a valued fact under the
  limits key on the act's own lane. In a lane that is made it needs no
  permission: only the system writes a lane's limits, and it holds no
  permission in a lane that it made for a person. A gate checks the act's
  `:who` and no sender, so who may send an act in the system's name is the
  runtime's part, as of every act."
  [act]
  (let [[fact & more] (:facts act)]
    (boolean (and (= first-act/system (:who act))
                  fact
                  (empty? more)
                  (= declaration/limits-key (:k fact))
                  (= (:lane act) (:e fact))
                  (some? (:v fact))))))

(defn standing-wanted
  "The keys that `standing` wants next and `rows` does not hold; empty when
  it has what it needs.

  For an act that names a permission: the row at that permission's place;
  the lane's depot, when that place is empty, to tell a lane that is not
  made from a permission that was never given; and the rows above the
  permission, one at a time, since each names the next. No row above is
  wanted when the first row already refuses the act for its holder. For an
  act that names none: the lane's depot; and, in a lane
  that is made, the place of each fact when every fact is an end, to learn
  whether the ended permissions are its author's own."
  [act rows]
  (let [lane (:lane act)]
    (if-let [id (:permission act)]
      (let [k (chain/place lane id)]
        (cond
          (not (contains? rows k)) [k]
          (nil? (get rows k)) (missing rows [(depot-place act)])
          :else (let [says (record/held-permission (get rows k))]
                  (if (or (nil? says) (holder-fault act says))
                    []
                    (missing rows [(:wants (chain/climb lane id rows))])))))
      (let [depot (depot-place act)]
        (cond
          (not (contains? rows depot)) [depot]
          (and (some? (get rows depot)) (every? end-fact? (:facts act)))
          (missing rows (map #(place-of act %) (:facts act)))
          :else [])))))

(defn hex-for-its-permission
  "The digest of the act as its maker made it: in its one form, without its
  act-id, its time and its permission. A maker makes the same
  text with `softland.store.door.digest/hex-for-a-yes`, for every act that
  the declaration takes, so the two agree under any act-id that she sends
  it under. What must hold: the declaration took the thing. The thing is
  read and not the act, whose facts under a plain key hold their value as
  text alone. nil when the row of the act's permission does not say that
  it covers one exact act, so that no other act pays for the digest."
  [thing act rows]
  (when-let [k (permission-place act)]
    (when (= :exact-act (first (:covers (record/held-permission (get rows k)))))
      (digest/hex-of-the-act thing))))

(defn makes-the-lane?
  "`standing` gives nil for such an act, for an act whose permission
  stands, for an act that ends only its author's own, and for the system's
  act that writes only the lane's limits; this tells the first from the
  others. What must hold: the row of the lane's depot was
  read."
  [gate-depot act rows]
  (boolean (and (nil? (:permission act))
                (nil? (get rows (depot-place act)))
                (not (lane-is-the-other-gates? gate-depot act))
                (first-act/making-act? gate-depot act))))

(defn standing
  "Whether the act may be heard at all: nil, or the first word that holds.
  What must hold: `standing-wanted` gave nothing for these rows, and
  `hex-of-the-act` is what `hex-for-its-permission` gave.

  An act is heard under a permission that stood just before it, held by
  its author; or it makes its lane; or all it does is end permissions that
  its author holds, for which it names none; or it is the system's and all
  it does is write the lane's limits, for which it names none
  (`system-writes-only-the-limits?`). What the permission allows is not
  asked here: a holder who may only see is heard, and writes nothing
  (`places`).

  `:only-the-system-writes-limits`, for an act that names no permission in
  a lane that is not made: it would make the lane but for the limits that
  it holds, and the system did not send it
  (`softland.store.gate.first-act/making-act-but-for-its-limits?`). The
  lane is not made.

  The words of an act that names a permission, in the order of the checks.
  `:permission-never-given`: the place of the id that the act names is
  empty, or holds what no gate wrote there. `:permission-ended`: an act
  ended that permission. `:permission-used-up`: it covered one exact act,
  and that act was taken. These three are answered apart, each by what the
  place holds: an id takes one permission for good, so an end at a place
  ended the permission of that id and no other. A place that holds an end
  or a use says nothing more of the permission, so an act under such a one
  gets that word whoever sent it. Then, for a place that holds what a
  permission says: `:who-not-the-permissions-holder`, when the act's
  author is not its holder and does not hold it through everyone
  (`softland.store.gate.chain/held-by?`); `:act-not-the-one-permitted`,
  for a permission that covers one exact act and an act that is not that
  act, part for part, its who among them;
  `:permission-above-ended`, when a permission that it is lent from,
  however far up, holds no permission any more.

  The other gate. Whether the lane is the other gate's counts only when
  the record holds nothing of the lane, and no table of the other gate is
  read for it. So an act for a lane that starts with the other depot gets
  `:lane-belongs-to-the-other-gate` here whether or not the other gate has
  made the lane, and never `:lane-not-made`. The word cannot follow the
  other gate's record: it would follow an order across two depots, which
  no second run gives again. A gate's walk does not come here with such a
  thing: it tells it before, by the same test, and keeps it as a stray
  with no answer (`softland.store.gate.walk/begin`), so the word is in no
  record that a gate writes from 13 December 2026 on.

  A permission for one exact act covers the one act whose digest it names,
  the act as its maker made it, sent under any act-id of hers. It covers
  that act once: the accept writes its use at its place (`writes`), and
  from then it covers nothing, also the same act under another act-id. A
  try that is refused writes no use, and is sent again under a new act-id,
  since an act-id keeps its first answer. The who is what the sending
  program said: a gate checks no sender. A run is a who like any other: a
  give for one run is a give whose holder is the run, and so its acts are
  held to that give, its end among them.

  An act that was taken under a permission stays taken when the permission
  ends. An act that is decided after the end is refused, the holder's own
  and that of each holder who borrowed beneath her. The end has a stamp in
  the lane's one order, so which acts came before it is the same at each
  run of the gates."
  [gate-depot act rows hex-of-the-act]
  (let [lane (:lane act)
        lane-made? (some? (get rows (depot-place act)))
        not-made-word (fn [] (if (lane-is-the-other-gates? gate-depot act)
                               :lane-belongs-to-the-other-gate
                               :lane-not-made))]
    (if-let [id (:permission act)]
      (let [row (get rows (chain/place lane id))
            says (record/held-permission row)]
        (cond
          (and (nil? row) (not lane-made?)) (not-made-word)
          (nil? row) :permission-never-given
          (record/ended? row) :permission-ended
          (record/used? row) :permission-used-up
          (nil? says) :permission-never-given
          :else
          (or (holder-fault act says)
              (let [[kind hex] (:covers says)]
                (when (and (= :exact-act kind) (not= hex hex-of-the-act))
                  :act-not-the-one-permitted))
              (when-not (chain/stands? lane id rows)
                :permission-above-ended))))
      (cond
        (and (not lane-made?) (lane-is-the-other-gates? gate-depot act)) :lane-belongs-to-the-other-gate
        (and (not lane-made?) (first-act/making-act? gate-depot act)) nil
        (and (not lane-made?) (first-act/making-act-but-for-its-limits? gate-depot act)) :only-the-system-writes-limits
        (not lane-made?) :lane-not-made
        (ends-only-her-own? act rows) nil
        (system-writes-only-the-limits? act) nil
        :else :no-permission))))

;; ------------------------------------------------- what a permission lets do

(defn- within-scope?
  "True when what one permission covers reaches no further than what
  another covers: the same cover, or one exact act where the other is a
  default group."
  [inner outer]
  (let [[inner-kind :as inner-covers] (:covers inner)
        [outer-kind :as outer-covers] (:covers outer)]
    (boolean (and inner-covers outer-covers
                  (or (= inner-covers outer-covers)
                      (and (= :default-group outer-kind) (= :exact-act inner-kind)))))))

(defn- allows-within?
  "True when one set of rights allows nothing that another does not."
  [inner outer]
  (every? (fn [[right value]]
            (if (= :give right)
              (set/subset? value (:give outer #{}))
              (some? (get outer right))))
          inner))

(defn- allows-added
  "What one set of rights allows that another does not, in the same form."
  [now before]
  (into {}
        (keep (fn [[right value]]
                (if (= :give right)
                  (let [more (set/difference value (:give before #{}))]
                    (when (seq more) [:give more]))
                  (when-not (get before right) [right value]))))
        now))

(defn- may-pass?
  "Whether one who holds `held` at this moment may pass `rights` on to `to`.
  To see and to write: she holds it, and `to` is an agent or a run, which
  only borrows; or her right to give names it. Passing to everyone, anyone
  at all or anyone signed in, also needs `:everyone` in her right to give.
  The right to give: her own names the right to give, and names everything
  that the new one names, `:everyone` among them. To own: she is an owner,
  and her right to give names owning. So nobody gives what she does not
  hold, and what a holder may pass to another person or to everyone is what
  her right to give says."
  [held rights to]
  (let [may-give (:give held #{})]
    (boolean
     (and (seq rights)
          (or (not (contains? act/everyone to))
              (contains? may-give :everyone))
          (every? (fn [[right value]]
                    (case right
                      (:see :write) (and (get held right)
                                         (or (act/borrower? to) (contains? may-give right)))
                      :give (and (contains? may-give :give) (set/subset? value may-give))
                      :owner (and (:owner held) (contains? may-give :owner))
                      false))
                  rights)))))

(defn- owner-over?
  "True when the act's own permission makes its author an owner over what
  another permission covers."
  [acts-own target]
  (boolean (and acts-own
                (:owner (:allows acts-own))
                (within-scope? target (:says acts-own)))))

(defn- ends-with-no-chain?
  "Three of the four who may end a permission, each read from what the
  permission says and from the act's own: its holder, the party that it
  names, whatever the act names; whoever gave it, in an act under the
  permission that she gave it under, while it stands and still lets her
  pass what the permission holds to its holder; an owner over what it
  covers, in an act under her owner's permission."
  [act acts-own target]
  (let [who (:who act)]
    (boolean (or (= who (:holder target))
                 (and acts-own
                      (= who (:given-by target))
                      (= (:id acts-own) (:under target))
                      (may-pass? (:allows acts-own) (:allows target) (:holder target)))
                 (owner-over? acts-own target)))))

(defn- lender-above
  "The fourth: the holder of a permission that it is lent from, directly or
  further up, in an act under that permission. true, false, or
  `{:wants key}` for a row of the way up that is not read. Whoever holds
  the upper permission through everyone is not its holder. False for a
  permission that fell with an end above it, when the act's own is above
  that end: a row with no value does not say what it was lent from
  (`softland.store.gate.chain`)."
  [act acts-own target-id rows]
  (if (and acts-own (= (:who act) (:holder (:says acts-own))))
    (chain/above? (:lane act) (:id acts-own) target-id rows)
    false))

(defn- may-end?
  [act acts-own target-id target rows]
  (or (ends-with-no-chain? act acts-own target)
      (true? (lender-above act acts-own target-id rows))))

(defn- takes-away?
  "True for a change that takes something away from what a permission
  allows: it then needs what an end needs."
  [target fact]
  (not (allows-within? (:allows target) (:allows (:v fact)))))

(defn- owner-of-the-lane?
  "True for what an owner's permission that stands on its own says."
  [lane says]
  (boolean (and says
                (:owner (:allows says))
                (not (contains? act/everyone (:holder says)))
                (nil? (:lent-from says))
                (= [:default-group lane] (:covers says)))))

(defn- kept-by-holder?
  "True for what a permission says when the order by holder keeps its key:
  it covers a lane's default group."
  [says]
  (= :default-group (first (:covers says))))

;; ------------------------------------------------------------------- places

(defn- owners-moved
  "The ids of the owner permissions of the lane that the act takes away, by
  an end or by a change that leaves no owner's, and of those that it makes,
  by a give or by a change: {:out [id ...] :in [id ...]}. `rows` holds the
  row of each place of the act that was read; a place that it does not
  hold reads as empty, as every place of a lane that the act makes."
  [act rows]
  (let [lane (:lane act)]
    (reduce (fn [moved fact]
              (if-not (permission-fact? fact)
                moved
                (let [was? (owner-of-the-lane? lane (record/held-permission (get rows (place-of act fact))))
                      is? (owner-of-the-lane? lane (:v fact))]
                  (cond (and was? (not is?)) (update moved :out conj (:e fact))
                        (and is? (not was?)) (update moved :in conj (:e fact))
                        :else moved))))
            {:out [] :in []}
            (:facts act))))

(declare fault-before-the-bound by-holder-moves holder-runs-wanted)

(defn places-wanted
  "The keys that `places` wants next and `rows` does not hold; empty when
  it has what it needs. What must hold: `standing` gave nil for the act.

  None for an act that makes its lane: the record holds nothing of a lane
  that is not made. Else the place of each fact that names something to
  replace, and of each fact under the permission key. Then, for an end or
  a change that takes away, by an author who is neither the holder, nor
  the giver under the right permission, nor an owner: the rows above the
  permission that it names, one at a time, up to the act's own permission
  or to the top. Then `owners-key`, for an act that takes an owner of the
  lane away and makes none. Last, the run of each holder that the act
  gives a permission over the lane's default group, only when every other
  check of `places` lets the act through: so an act that writes plain
  facts, changes permissions in place, ends them or gives one for one
  exact act reads no run, and neither does a refused act. Of a run that
  `examined?` names, then, the row of each permission in it and the rows
  above each, one at a time (`holder-runs-wanted`)."
  [gate-depot act rows]
  (if (makes-the-lane? gate-depot act rows)
    []
    (let [facts (:facts act)
          first-keys (missing rows (keep (fn [fact]
                                           (when (or (:replaces fact) (permission-fact? fact))
                                             (place-of act fact)))
                                         facts))]
      (if (seq first-keys)
        first-keys
        (let [acts-own (under act rows)
              chain-keys (missing rows
                                  (keep (fn [fact]
                                          (when (permission-fact? fact)
                                            (when-let [target (record/held-permission (get rows (place-of act fact)))]
                                              (when (and (or (end-fact? fact) (takes-away? target fact))
                                                         (not (ends-with-no-chain? act acts-own target)))
                                                (:wants (lender-above act acts-own (:e fact) rows))))))
                                        facts))]
          (if (seq chain-keys)
            chain-keys
            (let [{:keys [out in]} (owners-moved act rows)
                  owners (when (and (seq out) (empty? in)) (missing rows [owners-key]))]
              (cond
                (seq owners) owners
                (empty? (by-holder-moves act rows)) []
                (fault-before-the-bound gate-depot act rows) []
                :else (holder-runs-wanted act rows)))))))))

(defn- replaced-fact-fault
  "Stale when the place is empty, another fact wrote its row, or the fact
  named is of another lane."
  [act rows fact]
  (when-let [replaces (:replaces fact)]
    (when-not (record/written-by? (:lane act) (get rows (place-of act fact)) replaces)
      :replaced-fact-not-current)))

(defn- setting-fault
  [act fact]
  (when (and (contains? declaration/setting-keys (:k fact))
             (not= (:e fact) (:lane act)))
    :setting-not-on-the-lane))

(defn- give-fault
  "For a fact that gives a permission: a value at an id whose place is
  empty. `acts-own` is `under`'s.

  A give says who gave it, the act's author, and under what, the
  permission that the act names: so both are in what the permission says
  from the start, and a change after leaves them readable. It is lent from
  the permission that it is made under, or it stands on its own; from no
  third one. What is made under a lent permission is lent from it, and a
  give to an agent or a run is always lent: so every chain ends at a
  permission that a person, the system or everyone holds, and only a
  permission that stands on its own makes another that does. Anyone at all
  holds seeing and nothing more, and anyone signed in holds seeing and
  writing and nothing more: everyone holds no right to give and never owns.
  A give covers no more than the
  permission that it is made under, and allows no more than that one
  allows at this moment (`may-pass?`). A chain of lent permissions is no
  longer than `softland.store.gate.chain/max-lent-depth`."
  [act acts-own fact]
  (let [says (:v fact)
        lent-from (:lent-from says)]
    (cond
      (not= (:who act) (:given-by says)) :permission-not-given-by-the-acts-who
      (not= (:id acts-own) (:under says)) :permission-not-under-the-acts-own
      (and lent-from (not= lent-from (:id acts-own))) :permission-not-lent-from-the-acts-own
      (and (:lent-from (:says acts-own)) (nil? lent-from)) :made-under-a-lent-permission-is-lent
      (and (act/borrower? (:holder says)) (nil? lent-from)) :an-agent-or-a-run-only-borrows
      (and (= :anyone (:holder says)) (not= {:see true} (:allows says))) :anyone-only-sees
      (and (= :anyone-signed-in (:holder says)) (not-every? #{:see :write} (keys (:allows says)))) :anyone-signed-in-only-sees-and-writes
      (not (within-scope? says (:says acts-own))) :permission-covers-more-than-the-acts-own
      (not (may-pass? (:allows acts-own) (:allows says) (:holder says))) :permission-gives-more-than-its-giver-may
      (and lent-from (<= chain/max-lent-depth (:depth acts-own))) :permission-lent-too-deep
      :else nil)))

(defn- change-fault
  "For a fact with a value at an id that holds a permission: a change of
  what that permission allows. The id, the holder, the giver, the
  permission that it was given under and the one that it is lent from stay.
  So its holder stays in throughout, and nothing that she lent is ended:
  what she lent is capped by what she holds at each moment
  (`softland.store.gate.chain/allows-now`).

  To take something away needs what an end needs. To add something needs
  what a give of what is added, to that holder, in that permission's place,
  needs: a right is added to a lent permission only in an act under the
  permission that it is lent from, and to one that stands on its own only
  in an act under one that stands on its own; the permission covers no
  more than the act's own; and the act's own lets its author pass on what
  is added (`may-pass?`). Without the first two a holder would move what a
  lent permission allows her into a permission that outlives the lender.
  A change that does both needs both.

  Not built: a change of what a permission covers. What is lent from it
  would have to be capped by what it covers at each moment, and its key by
  holder put in or taken out. A change that changes nothing is
  refused: it would write a row, and name a new writer of it, for one who
  was held to nothing."
  [act acts-own target fact rows]
  (let [says (:v fact)
        kept [:holder :given-by :under :lent-from]]
    (cond
      (not= (mapv #(get target %) kept) (mapv #(get says %) kept))
      :a-change-keeps-holder-giver-and-lender

      (not= (:covers target) (:covers says))
      :changing-what-a-permission-covers-not-built

      (= (:allows target) (:allows says))
      :change-changes-nothing

      (and (= :anyone (:holder says)) (not= {:see true} (:allows says)))
      :anyone-only-sees

      (and (= :anyone-signed-in (:holder says)) (not-every? #{:see :write} (keys (:allows says))))
      :anyone-signed-in-only-sees-and-writes

      (and (takes-away? target fact) (not (may-end? act acts-own (:e fact) target rows)))
      :may-not-lower-the-permission

      :else
      (let [added (allows-added (:allows says) (:allows target))
            lender (:lent-from target)]
        (cond
          (empty? added) nil
          (and lender (not= lender (:id acts-own))) :permission-not-lent-from-the-acts-own
          (and (nil? lender) (:lent-from (:says acts-own))) :made-under-a-lent-permission-is-lent
          (not (within-scope? target (:says acts-own))) :permission-covers-more-than-the-acts-own
          (not (may-pass? (:allows acts-own) added (:holder says))) :permission-gives-more-than-its-giver-may
          :else nil)))))

(defn- end-fault
  "For a fact with no value under the permission key: the end of the
  permission at that id. `row` is the row at the fact's place.

  `:no-permission-to-end`: the id holds no permission and never did.
  `:permission-already-ended` and `:permission-already-used`: an end is
  final, and a use leaves nothing to end. The three are answered apart.

  Four may end a permission, and nobody else: its holder, whatever it
  allows and whatever her act names; whoever gave it, in an act under the
  permission that she gave it under, while it still lets her pass what the
  permission holds to its holder; the holder of a permission that it is
  lent from, directly or further up, in an act under that permission; an
  owner over what it covers, in an act under her owner's permission. The
  act's own permission has passed its standing, so each of the last three
  still holds what she ends by. A permission that fell with one above it
  is ended by the same four, as far as the rows say who they are
  (`lender-above`).

  The fact needs no `:replaces`. With one, the check of replaced facts
  holds it to the fact that it names: an end that was sent for a
  permission as one act left it is then refused when another act has
  changed it since."
  [act acts-own row fact rows]
  (let [target (record/held-permission row)]
    (cond
      (nil? row) :no-permission-to-end
      (record/ended? row) :permission-already-ended
      (record/used? row) :permission-already-used
      (nil? target) :no-permission-to-end
      (may-end? act acts-own (:e fact) target rows) nil
      :else :may-not-end-the-permission)))

(defn- fact-fault
  "What one fact of an act in a lane that is made is refused for, or nil.

  Under a plain key: a fact is written only under a permission that allows
  writing at this moment. The lane's limits: the system writes them, and
  nobody else, an owner of the lane and an act under a yes for that exact
  act among them (`:only-the-system-writes-limits`); the check reads the
  act's `:who` and nothing of its permission. Each other setting that
  takes a second write: any owner of the lane writes it, and nobody else
  (`:only-an-owner-writes-a-setting`). A lane's depot takes one write: in a
  lane that is made, a depot fact is refused with the other depot and with
  the lane's own. A retract under a store key other than a permission's is
  not built. An id takes one permission for good: a value at an id whose
  permission was ended or used is refused, and given again a permission
  has another id.

  Whether a fact has a value is asked of a fact under a store key alone,
  whose `:v` the act's one form keeps. What must hold: the lane is made by
  this gate, so its depot is the gate's."
  [gate-depot act acts-own rows fact]
  (let [k (:k fact)
        retract? (nil? (:v fact))
        row (get rows (place-of act fact))]
    (cond
      (and (permission-fact? fact) retract?) (end-fault act acts-own row fact rows)
      (and (permission-fact? fact) (nil? acts-own)) :no-permission
      (and (permission-fact? fact) (nil? row)) (give-fault act acts-own fact)
      (permission-fact? fact) (if-let [target (record/held-permission row)]
                                (change-fault act acts-own target fact rows)
                                :a-permission-id-takes-one-permission)
      (and (declaration/store-key? k) retract?) :store-key-retract-not-built
      (and (= :softland.store/depot k) (not= gate-depot (:v fact))) :changing-a-depot-not-decided
      (= :softland.store/depot k) :store-key-takes-one-write
      (= declaration/limits-key k)
      (when-not (= first-act/system (:who act))
        :only-the-system-writes-limits)
      (contains? declaration/second-write-settings k)
      (when-not (owner-over? acts-own {:covers [:default-group (:lane act)]})
        :only-an-owner-writes-a-setting)
      (not (:write (:allows acts-own))) :permission-does-not-allow-writing
      :else nil)))

(defn- whole-fault
  "The result of an act, held as a whole.

  No permission that the act gives is left lent from one that the same act
  ends: it would be dead as it is made.

  A lane always has an owner: an act that would leave it with no owner's
  permission that stands on its own is refused. So the lane's first
  permission ends like any other, in an act that leaves an owner, and a
  whole lane is handed over in one act, which gives the new owner hers and
  ends the old one's. `rows` holds the count of the owners only when the
  act takes one away and makes none (`places-wanted`); a count that is not
  there, or that a reader gave as nil, reads as none."
  [act rows]
  (let [ended-here (into #{} (comp (filter end-fact?) (map :e)) (:facts act))
        {:keys [out in]} (owners-moved act rows)]
    (cond
      (some (fn [fact]
              (and (permission-fact? fact)
                   (some? (:v fact))
                   (nil? (get rows (place-of act fact)))
                   (contains? ended-here (:lent-from (:v fact)))))
            (:facts act))
      :permission-lent-from-one-the-act-ends

      (and (seq out) (empty? in) (<= (long (or (get rows owners-key) 0)) (count out)))
      :lane-would-have-no-owner

      :else nil)))

(defn- fault-before-the-bound
  "Every check of `places` but those of a holder's run, in their order: a
  setting that is not on the lane; what the act's author may do with each
  fact (`fact-fault`); then each fact that names something to replace; and
  the two of the act's result as a whole (`whole-fault`).

  Why what its author may do comes before what a fact replaces. Whether a
  named fact is current is read from the record. Asked first, it gave
  `:replaced-fact-not-current` to an author who may not write when the
  fact that she named was not current, and the word of what she may not do
  when it was: so anyone with standing in the lane, one who may neither
  see nor write among them, learned from the word whether a fact was still
  the one at its place. Asked after, her word says nothing of the place."
  [gate-depot act rows]
  (let [facts (:facts act)
        made? (not (makes-the-lane? gate-depot act rows))]
    (or (some #(setting-fault act %) facts)
        (when made?
          (let [acts-own (under act rows)]
            (some #(fact-fault gate-depot act acts-own rows %) facts)))
        (some #(replaced-fact-fault act rows %) facts)
        (when made?
          (whole-fault act rows)))))

(defn- by-holder-moves
  "For each holder that the act gives a permission over the lane's default
  group, in the order of its gives: `[holder {:in n :out m}]`, how many
  keys its gives put into the holder's run in the order by holder, and how
  many of the holder's keys its ends take out. A change keeps the key that
  it had (`permission-writes`). `rows` holds the row of each place of the
  act; a place that it does not hold reads as empty, as every place of a
  lane that the act makes."
  [act rows]
  (let [moved (keep (fn [fact]
                      (when (permission-fact? fact)
                        (let [was (record/held-permission (get rows (place-of act fact)))
                              is (:v fact)]
                          (cond
                            (and is (nil? was) (kept-by-holder? is)) [(:holder is) :in]
                            (and (nil? is) was (kept-by-holder? was)) [(:holder was) :out]))))
                    (:facts act))
        tally (frequencies moved)]
    (mapv (fn [holder] [holder {:in (get tally [holder :in] 0) :out (get tally [holder :out] 0)}])
          (distinct (keep (fn [[holder move]] (when (= :in move) holder)) moved)))))

(defn- count-limit
  "How far a holder's run is counted: one key past the bound, and one more
  for each of the holder's keys that the act takes out. So the count is the
  run's whole size whenever the act leaves the run within the bound, and
  says that the act takes it past whenever it would."
  [out]
  (+ record/max-holder-permissions 1 (long out)))

(defn- run-before
  "What `rows` holds of a holder's run as it was before the act, or nil."
  [act rows holder out]
  (get rows (holder-run-key (:lane act) holder (count-limit out))))

(defn- ended-here
  "The ids of the permissions that the act ends."
  [act]
  (into #{} (comp (filter end-fact?) (map :e)) (:facts act)))

(defn- past-the-bound?
  "Whether the act would leave the holder past the bound, by the count of
  the keys of its run alone. A run that was not read, or that a reader
  gave as nil, counts as its limit."
  [act rows holder {:keys [in out]}]
  (let [before (long (or (:count (run-before act rows holder out)) (count-limit out)))]
    (< record/max-holder-permissions (+ (- before out) in))))

(defn- examined?
  "Whether the checks read the permissions of a holder's run, and not its
  count alone: for an act through everyone, to know what the holder
  already borrows from the same permission (`lends-nothing-more`); and for
  an act that the count alone would refuse, to know which of the run's
  permissions fell (`fallen`)."
  [act rows acts-own holder move]
  (boolean (or (:through-everyone? acts-own)
               (past-the-bound? act rows holder move))))

(defn- holder-runs-wanted
  "The keys that the checks of the holders' runs want next and `rows` does
  not hold: the run of each holder that the act gives a permission over
  the lane's default group; then, of each run that `examined?` names, the
  row of each permission in it and the rows above each, one at a time.

  Cost. A run is read to one key past the bound, and one more for each of
  the holder's keys that the act ends. A run that is examined costs a row
  for each permission of the chain of each of its keys,
  `softland.store.gate.chain/max-lent-depth` at most: 1,056 rows for a
  holder at the bound whose every permission is lent 32 deep, which only
  one who may give in the lane can build."
  [act rows]
  (let [lane (:lane act)
        moves (by-holder-moves act rows)
        runs (missing rows (map (fn [[holder {:keys [out]}]] (holder-run-key lane holder (count-limit out)))
                                moves))]
    (if (seq runs)
      runs
      (let [acts-own (under act rows)]
        (missing rows
                 (for [[holder {:keys [out] :as move}] moves
                       :when (examined? act rows acts-own holder move)
                       id (:ids (run-before act rows holder out))]
                   (:wants (chain/climb lane id rows))))))))

(defn- fallen
  "Of a holder's run before the act, the ids of the permissions that hold
  no permission any more and that the act does not end: each fell with an
  end above it, and an end is for good, so it never stands again. What
  must hold: `holder-runs-wanted` gave nothing for these rows."
  [act rows holder out]
  (let [ended (ended-here act)]
    (into []
          (remove (fn [id] (or (contains? ended id) (chain/stands? (:lane act) id rows))))
          (:ids (run-before act rows holder out)))))

(defn- join
  "What either of two sets of rights allows."
  [a b]
  (merge-with (fn [x y] (if (set? x) (set/union x y) x)) a b))

(defn- lends-nothing-more
  "For an act through everyone, whose own permission is one that everyone
  holds or is lent from one: the word when a lend of the act gives its
  holder nothing that the holder does not already borrow, at this moment,
  from the same permission at the top; nil else, and for every other act.

  What the holder already borrows from it: what each permission of its
  run that stands, that the act does not end, and whose chain ends at the
  same permission allows at this moment; and what each earlier lend of
  the same act to the holder allows.

  Why. Whoever holds a permission through everyone may lend what it
  allows to any agent or run, her own or another's, with no right to give
  (`may-pass?`): that is how an agent comes into a lane that is open. Each
  lend took a key of the borrower's run, so one stranger filled another's
  run with 32 lends of seeing, and from then on no give to that holder
  was taken. A second lend of what the holder already borrows from the
  same permission lets it do nothing more. So through one permission of
  everyone's a holder's run takes a key for each right that it allows,
  two at most: seeing and writing.

  What it does not hold: a lane with sixteen permissions that everyone
  holds, which only one who may give to everyone makes, lets 32 such keys
  into one run. And a lend that is refused so stands on another's: when
  that one ends, the holder is lent to again."
  [act rows acts-own]
  (when (:through-everyone? acts-own)
    (let [lane (:lane act)
          ended (ended-here act)
          top (:top acts-own)
          borrowed (fn [holder out]
                     (reduce (fn [held id]
                               (let [{:keys [values ids whole?]} (chain/climb lane id rows)]
                                 (if (and whole? (= top (peek ids)) (not (contains? ended id)))
                                   (join held (chain/allows-now values))
                                   held)))
                             {}
                             (:ids (run-before act rows holder out))))
          outs (into {} (map (fn [[holder {:keys [out]}]] [holder out])) (by-holder-moves act rows))]
      (loop [facts (:facts act)
             held {}]
        (when-let [fact (first facts)]
          (let [says (:v fact)
                holder (:holder says)]
            (if-not (and (permission-fact? fact)
                         says
                         (kept-by-holder? says)
                         (nil? (record/held-permission (get rows (place-of act fact)))))
              (recur (rest facts) held)
              (let [so-far (or (get held holder) (borrowed holder (get outs holder 0)))
                    lent (chain/allows-now [says {:allows (:allows acts-own)}])]
                (if (allows-within? lent so-far)
                  :lend-through-everyone-gives-nothing-more
                  (recur (rest facts) (assoc held holder (join so-far lent))))))))))))

(defn- holders-fault
  "The checks of the runs of the holders that the act gives a permission
  over the lane's default group: `lends-nothing-more`, and then the bound.

  The bound. No act leaves a holder with more than
  `softland.store.record.rows/max-holder-permissions` keys in its run in
  the order by holder: the most that a read of the holder's run reads
  whole (`softland.store.read-path.lanes`). The keys of the holder's run
  after the act are those before it, less the ones that the act takes out,
  and with the ones that it puts in; so an act that ends one of a holder's
  and gives her one at the bound leaves her at the bound. A lane that the
  act makes holds no key before it. A give for one exact act has no key by
  holder, and is not counted.

  A permission that fell with one above it was not ended, and keeps its
  key: a read examines it, and finds that it does not stand. It holds no
  give back. When the count of the run alone would refuse the act, the
  run's permissions are read (`holder-runs-wanted`), and those that fell
  do not count: an accept takes their keys out (`fallen-writes`). Before,
  they counted until their holder or an owner of the lane ended each, and
  their lender could not, once her own had ended: so a person whose
  permission was ended and given again could lend her own agent nothing.

  A run that was not read, or that a reader gave as nil, reads as its
  limit with no permission known, so the act is refused. What must hold:
  each permission over the lane's default group that was not ended and
  whose key no accept took out as fallen has its key in the order by
  holder, which `permission-writes` puts there at its give and takes out
  at its end."
  [gate-depot act rows]
  (when (seq (by-holder-moves act rows))
    (let [making? (makes-the-lane? gate-depot act rows)]
      (or (when-not making?
            (lends-nothing-more act rows (under act rows)))
          (when (some (fn [[holder {:keys [in out] :as move}]]
                        (and (not making?)
                             (past-the-bound? act rows holder move)
                             (let [before (long (or (:count (run-before act rows holder out)) (count-limit out)))]
                               (< record/max-holder-permissions
                                  (+ (- before out (count (fallen act rows holder out))) in)))))
                      (by-holder-moves act rows))
            :holder-would-hold-too-many-permissions)
          (when (and making?
                     (some (fn [[_ {:keys [in]}]] (< record/max-holder-permissions in))
                           (by-holder-moves act rows)))
            :holder-would-hold-too-many-permissions)))))

(defn places
  "The checks of an act's facts and of its result as a whole: nil, or the
  first word that holds. What must hold: `standing` gave nil for the act,
  and `places-wanted` gave nothing for these rows.

  A fact that names something to replace, and a setting that is not on the
  lane, are refused in every act. An act that makes its lane is held to
  nothing more but the bound of a holder: its facts are the lane's first,
  and `softland.store.gate.first-act/making-act?` held their form. The
  checks of a holder's run are the last (`holders-fault`)."
  [gate-depot act rows]
  (or (fault-before-the-bound gate-depot act rows)
      (holders-fault gate-depot act rows)))

;; ---------------------------------------------------- the limits of the lane

(defn limits-place
  "Its row holds the numbers that the lane holds its acts to, when a fact
  is there (`softland.store.door.declaration/lane-limits`)."
  [lane]
  (record/place-key lane lane declaration/limits-key))

(defn limits-of
  "The numbers of a lane, from the row at its limits place: what the fact
  there names, and the default of each other; every default when no fact
  is there. It never throws."
  [row]
  (declaration/lane-limits (record/value-of row)))

;; ---------------------------------------------- the marked keys of the lane

(defn marked-keys-place
  "Its row says which keys the lane marks, and since which stamp each
  (`softland.store.record.rows/marked-keys-of`)."
  [act]
  (record/place-key (:lane act) (:lane act) :softland.store/marked-keys))

(defn reads-marked-keys?
  "A fact under a plain key may be under a marked one. A fact under
  `:softland.store/marked-keys` needs the row before, which gives the
  stamps that its keys keep."
  [act]
  (boolean (some (fn [fact]
                   (or (= :softland.store/marked-keys (:k fact))
                       (not (declaration/store-key? (:k fact)))))
                 (:facts act))))

(defn since-by-place
  "From the key of each place of the act whose key the lane marks to that
  key's stamp: the stamp since which the order of the key is level. A
  retract is in it too: it takes the entry of the value before out. The act
  is decided with the marks as they were before it, so a fact of the act
  that writes the mark of its own key is not in it."
  [act marks-row]
  (let [marked (record/marked-keys-of marks-row)]
    (if (empty? marked)
      {}
      (into {}
            (keep (fn [fact]
                    (when-let [since (get marked (:k fact))]
                      [(place-of act fact) since])))
            (:facts act)))))

(defn rows-before-needed
  "`place-rows` holds a key that was read also when its place is empty. The
  row before of a place under a marked key gives the entry to take out of
  the order by value: that entry's key holds the digest of the value
  before, so it cannot be found without the row."
  [since-by-place place-rows]
  (into [] (remove #(contains? place-rows %)) (sort (keys since-by-place))))

;; --------------------------------------------------------------- the writes

(defn- level-since-after
  "A key that stays marked keeps its stamp, and so its order. A key whose
  mark is taken off and that is marked again later gets another stamp, and
  with it other keys in the order by value."
  [row-before new-keys level-from]
  (let [before (record/marked-keys-of row-before)]
    (into {} (map (fn [k] [k (get before k level-from)])) new-keys)))

(defn- by-value-writes
  "`value-bytes` is nil for a retract; `since` is the stamp since which the
  fact's key is marked.

  The entry of the value before goes out only when the row before has a
  value, its stamp is later than the key's stamp, and its digest is not the
  digest of the new value. A row before whose stamp is not later was
  written before the mark, or with it, and has no entry. A fact that is
  written again with the same value has one digest: its entry is written
  over, and nothing goes out.

  Every value is kept, whatever it is, by the digest of its bytes: a gate
  does not judge what an id is. Cost: one SHA-256 over the new value's
  bytes and one over the bytes of the value before."
  [act fact value-bytes row-before since entry]
  (let [digest-now (when value-bytes (record/value-digest value-bytes))
        before (record/plain-bytes-of row-before)
        digest-before (when (and before (< (long since) (long (:stamp row-before))))
                        (record/value-digest before))
        key-of (fn [digest] (record/by-value-key (:lane act) (:k fact) since digest (:e fact)))]
    (cond-> []
      (and digest-before (not= digest-before digest-now))
      (conj [:by-value (key-of digest-before) nil])

      digest-now
      (conj [:by-value (key-of digest-now) entry]))))

(defn- use-of-its-permission
  "The row by which an accept uses up the permission for one exact act that
  the act was taken under: a row with no value at the permission's place,
  which no fact wrote (`softland.store.record.rows/use-row`). So the
  permission stands no more, an act under it is refused
  `:permission-used-up`, it has nothing left to end, and its id takes no
  permission again.

  No fact of the act wrote the row, so it names the act and no fact of it:
  every fact id that a row of the facts table names is the id of a fact
  that its act holds, which a reader of the act finds at that index. [] for
  an act that ends the permission itself: its own row at the place is that
  end. An act that changes it writes the change's row and then this one at
  the same place, which is the one that stays.

  The row is made of the act and its stamp alone, so a second run of the
  gates writes it again, the same, on both gates."
  [act act-uuid stamp time-millis who-text permission-text rows]
  (let [k (permission-place act)]
    (if (and k
             (= :exact-act (first (:covers (record/held-permission (get rows k)))))
             (not-any? #(and (end-fact? %) (= k (place-of act %))) (:facts act)))
      [[:fact k (record/use-row act-uuid stamp time-millis who-text permission-text)]]
      [])))

(defn- permission-writes
  "What a give, a change and an end write beside the fact's own row, in the
  act's order.

  `[:holder-permission key stamp]` puts a permission that covers a lane's
  default group in the order by holder
  (`softland.store.record.rows/by-holder-key`), with the decision's stamp
  at both its give and each change of it, and `[:holder-permission key nil]`
  takes it out at its end. So a read finds the permissions of a holder that
  were not ended with no id in hand, and a push on the holder's run sees an
  in-place change too.

  `[:owner id true]` puts a permission among the owners of the act's lane
  and `[:owner id nil]` takes it out (`owners-key`). Each is the same write
  however often it runs."
  [act stamp rows]
  (let [lane (:lane act)]
    (into []
          (mapcat (fn [fact]
                    (when (permission-fact? fact)
                      (let [row (get rows (place-of act fact))
                            was (record/held-permission row)
                            is (:v fact)
                            by-holder (fn [says] (record/by-holder-key lane (:holder says) (:e fact)))
                            was-owner? (owner-of-the-lane? lane was)
                            is-owner? (owner-of-the-lane? lane is)]
                        (cond-> []
                          (and is (kept-by-holder? is)) (conj [:holder-permission (by-holder is) (long stamp)])
                          (and was (nil? is) (kept-by-holder? was)) (conj [:holder-permission (by-holder was) nil])
                          (and is-owner? (not was-owner?)) (conj [:owner (:e fact) true])
                          (and was-owner? (not is-owner?)) (conj [:owner (:e fact) nil]))))))
          (:facts act))))

(defn- fallen-writes
  "For each holder whose run the checks examined (`examined?`): the key of
  each permission of the run that fell goes out of the order by holder
  (`fallen`). Such a permission never stands again, so no read misses its
  key; its row stays as it is, and it is ended as before by whoever may
  end it, which takes out a key that is not there. Written after
  `permission-writes`: a change of a fallen permission puts its key in,
  and this takes it out again. What must hold: the act is no making act,
  and `places` gave nil for it."
  [act rows]
  (let [lane (:lane act)
        acts-own (under act rows)]
    (into []
          (mapcat (fn [[holder {:keys [out] :as move}]]
                    (when (examined? act rows acts-own holder move)
                      (map (fn [id] [:holder-permission (record/by-holder-key lane holder id) nil])
                           (fallen act rows holder out)))))
          (by-holder-moves act rows))))

(defn- accept-writes
  "In the act's order; then what its gives, changes and ends write beside
  their rows, and the keys of fallen permissions that go out; then the use
  of its permission. Each fact holds the text of
  its value, from the declaration's check. `in-hand` is what `writes`
  takes."
  [act act-uuid stamp time-millis {:keys [since-by-place place-rows level-from]}]
  (let [lane (:lane act)
        who-text (declaration/id-text (:who act))
        permission-text (some-> (:permission act) declaration/id-text)]
    (-> []
        (into (comp
               (map-indexed
                (fn [index fact]
                  (let [place (record/place-key lane (:e fact) (:k fact))
                        row (cond-> (record/fact-row fact act-uuid index stamp time-millis who-text permission-text)
                              (and (= :softland.store/marked-keys (:k fact)) (some? (:v fact)))
                              (record/with-level-since
                                (level-since-after (get place-rows place) (:v fact) level-from)))
                        since (get since-by-place place)]
                    (concat
                     [[:fact place row]]
                     (when since
                       (by-value-writes act fact (record/plain-bytes-of row) (get place-rows place) since
                                        (record/by-value-row who-text permission-text act-uuid index stamp time-millis)))))))
               cat)
              (:facts act))
        (into (permission-writes act stamp place-rows))
        (into (when (:permission act) (fallen-writes act place-rows)))
        (into (use-of-its-permission act act-uuid stamp time-millis who-text permission-text place-rows)))))

(defn writes
  "Each row that one decision writes in the record, as [which key row].
  `act` is nil for a thing that the declaration refused; `refused` is nil
  for an accept; `digest` is 32 bytes; `in-hand` is read only for an
  accept:

    :since-by-place  what `since-by-place` gave
    :place-rows      every row that the checks read for the act, the row
                     at the place of its permission among them; and the
                     row before of each place of `:since-by-place`, and of
                     the marked-keys place when the act writes it
    :level-from      the stamp that a newly marked key gets: the stamp of
                     the act, in both gates. So a mark holds from the next
                     act of the lane

  A `:by-value` or `:holder-permission` row that is nil says that the key
  is to be taken out. `[:last-stamp nil n]` names no key, and `[:owner id
  true-or-nil]` names a permission: the walk writes each for the act's
  lane.

  The answer holds the time when the thing has a usable one, a refused
  thing too. Each row of a fact and of the facts by value holds the time of
  the act that wrote it, so a read gives a fact's time with no second read.

  Every row is whole, at a fixed key, and a key that is taken out is fixed
  too; so each write needs no read. An accept under a permission for one
  exact act can write two rows at that permission's place, and the walk
  writes them in the order given. No row holds anything but what the
  thing, the rows read and the stamp give: a second run of the same
  decision with the same stamp writes the same rows at the same keys.

  What must hold: the thing is no stray; for an accept, each check gave nil
  for the act, each fact of the act holds its `:text` as the declaration's
  check gave it, `:place-rows` holds what the list above says, and the
  time is there."
  [act-id act refused stamp time-millis digest in-hand]
  (let [[lane act-uuid] act-id]
    (conj (if refused [] (accept-writes act act-uuid stamp time-millis in-hand))
          [:answer (record/answer-key lane act-uuid) (record/answer-row refused stamp time-millis digest)]
          [:last-stamp nil (long stamp)])))

;; ----------------------------------------------------------------- the line

(def max-kept-weight
  "32 MiB, in weight (`softland.store.door.digest/weighed`): the heaviest
  thing that a gate keeps a second time, for the read by stamp, when its
  sender has standing (`kept-bound`). A gate takes no act that it could not
  keep whole (`not-kept-whole`), so this is also the heaviest act that a
  gate takes.

  What the number promises: no act in its normal form
  (`softland.store.act/normal-value`) within the store's ceiling
  (`softland.store.door.declaration/ceiling`) is over it, by whatever road
  the act came. Such an act weighs the bytes of its one text, and that is
  23.7 MiB at most: 18 MiB of values (`:act-bytes`), 5,978,837 bytes around
  them (1,024 facts that each replace a fact, 4,096 entries of based-on,
  each id at its longest; the arithmetic is beside
  `softland.wire.words/max-frame-bytes`), and the door's act-id and time,
  under 1 KiB.

  An act that is not in its normal form can weigh more, and no limit of a
  lane counts by how much: the limits count the normal form, which is what
  the rows of the facts hold, and the weight counts the thing as it
  arrived, which is what the line keeps. A decimal with trailing zeros
  weighs the bytes of its unscaled value where those are more than its
  text; a whole number with an `N` that fits in a long, a byte more than
  its normal form. A gate refuses such an act when it is over the number,
  through the wire too, and its writer can send the normal form, as for
  the wire's own frame.

  The number is not worked out from the frame. On 8 December 2026 it was,
  twice, and an act through the wire passed each number: a frame can write
  a value in far fewer bytes than its one text (EDN's namespaced map, 170
  times fewer in a run), so the frame bounds neither the text nor what a
  decimal holds
  (`/mnt/data/projects/research/softland/decimal-weight-2026-12-08/`).

  Relied on and not checked: that no act which the declaration takes has
  more around its values than the act of the arithmetic above. The pure
  proof builds that act, with a value in each fact and with none, and
  holds its weight to the number.

  So a thing over its bound is one that a gate refused: it is in its depot,
  and in no read by stamp."
  33554432)

(def max-kept-weight-with-no-standing
  "256 KiB: the heaviest thing that a gate keeps a second time when its
  sender has no standing in the lane, or the declaration refused it. So a
  sender with no standing cannot make the task write and hold the bytes of
  a large thing twice."
  262144)

(defn weighing-bound
  "The smaller bound for a thing that the declaration refused, since no
  standing is read for it; else the larger, the most that the standing can
  give. The weighing stops at the bound and one, so a thing that is too
  heavy keeps no exact weight."
  [declarations-reason]
  (if declarations-reason max-kept-weight-with-no-standing max-kept-weight))

(defn held-through-everyone?
  "True for an act under a permission whose holder is everyone: its author
  is no party that the permission names. What must hold: the row at the
  place of the act's permission is in `rows`."
  [act rows]
  (boolean (when-let [k (permission-place act)]
             (contains? act/everyone (:holder (record/held-permission (get rows k)))))))

(defn kept-bound
  "A sender has standing when the declaration took the thing and `standing`
  gave nil: the act's permission stands and is hers, a holder's who may
  only see among them, or the act makes its lane, ends only her own, or is
  the system's and writes only the lane's limits.

  Whoever holds a permission through everyone has that standing only for
  an act that is taken. A gate checks no sender, so on a lane that is open
  to everyone any program holds everyone's permission: were a refused act
  of such a sender kept at the larger bound, anybody could make the task
  write and hold the bytes of a large thing twice."
  [declarations-reason refused-standing refused through-everyone?]
  (if (and (nil? declarations-reason)
           (nil? refused-standing)
           (or (nil? refused) (not through-everyone?)))
    max-kept-weight
    max-kept-weight-with-no-standing))

(defn not-kept-whole
  "The word of an act that every other check took and whose thing a gate
  could not keep whole, `:too-heavy-to-keep`; nil for one that it keeps
  whole: whose weight is a long within `max-kept-weight`. So a gate keeps
  each act that it takes, and no line row of a taken act says
  `:too-heavy`. Sid's rule and word, of 8 December 2026.

  A weight of `:not-weighed` gets the word too. No act that the declaration
  took can have one: its parts are values, keywords and UUIDs, each of a
  class that the weight knows (`softland.store.act/value?`), and the
  declaration read each of them without a throw."
  [weight]
  (when-not (and (int? weight) (<= (long weight) (long max-kept-weight)))
    :too-heavy-to-keep))

(defn line-writes
  "The rows that one decision writes into the lane's line, as [which key
  row]. `weight` is what `softland.store.door.digest/weighed` gave: a long,
  `:too-heavy` or `:not-weighed`. `bound` is what `kept-bound` gave. A thing
  that is not kept has no weight in its row, only the word; it is a refused
  one (`not-kept-whole`).

  Each row is made of the thing, the stamp and the digest, and of nothing
  else: no task, no position in a depot, no clock. So a second run of the
  gates writes the same rows at the same keys, on a store of any number of
  tasks.

  What must hold: the thing is no stray, and no answer was under its
  act-id."
  [act-id thing refused stamp time-millis digest weight bound]
  (let [[lane act-uuid] act-id
        who (declaration/usable-who thing)
        kept? (and (int? weight) (<= (long weight) (long bound)))
        not-kept (cond kept? nil (= :not-weighed weight) :not-weighed :else :too-heavy)
        k (record/line-key lane stamp)]
    (cond-> [[:line k (record/line-row act-uuid refused time-millis digest who (when kept? weight) not-kept)]]
      kept? (conj [:thing k thing])
      (some? who) (conj [:by-who (record/by-who-key lane who stamp) (long stamp)]))))
