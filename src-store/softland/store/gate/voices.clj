(ns softland.store.gate.voices
  "What the owners of a lane do together, judged where it lands: the owner
  state and the owner act (laws 16 to 18), voices and the acts that take T
  (laws 17, 52, 53), and what a closed lane still takes (law 20). The
  challenge, the \"I am here\" and removal by silence are in
  `softland.store.gate.silence`, signing keys in
  `softland.store.gate.signing-keys`; `judge` is the one way in for all
  three. Pure code, wired into nothing. It reads no clock and no base: what
  it needs of the base comes in as inputs.

  The forms are in memory and are not stored ones (the stored form of the
  owner state is open, `LAWS.md` section L). Besides the forms of items in
  the brief, it takes an act as

    {:id <id> :sender <party> :place <:fixed-path or a part> :stamp <point>
     :signed? <taken as given; the check of a signature is not here>
     :starts [<item, without :judged-at> …] :ends #{<id> …}
     :stands #{<id> …}}

  where `:stands` holds the ids of what the act stands on (law 59): the
  owner state it was written against and the voices it counts. A verdict
  reads her standing from those ids and nowhere else.

  and the lane's \"open\" as an item `{:id <id> :kind :open :place
  :fixed-path}`, which the close ends (`MACHINE.md` §2).

  Every reading that the laws leave open is an input in `defaults`, at its
  default. None of them is decided here. `judge` and `run` merge a caller's
  inputs over `defaults`; every other function takes them whole."
  (:require [clojure.set :as set]
            [softland.store.act :as act]
            [softland.store.gate.signing-keys :as signing-keys]
            [softland.store.gate.silence :as silence]))

;; ---------------------------------------------------------------- points

(defn later
  "The later of two points, coordinate by coordinate. Nil is no point."
  [a b]
  (cond (nil? a) b
        (nil? b) a
        :else (merge-with max a b)))

;; ------------------------------------------------------- the owner state

(defn weights-reach-T?
  "The default of the input `:wins?`: the weights of `ownerships` reach the
  owner state's T, each counted as often as `ownerships` holds it."
  [holds ownerships]
  (<= (:T holds) (silence/weight-of (:seats holds) ownerships)))

(defn- distinct-count? [xs] (= (count xs) (count (set xs))))

(def lawful-rules
  "Laws 16 to 18 on an owner state, each with the word of its refusal. The
  owners are counted by person, and \"reach\" is the input `:wins?`."
  [[:not-a-person
    (fn [_ holds] (every? #(= :person (act/party-kind (:person %))) (:seats holds)))]
   [:a-weight-below-1
    (fn [_ holds] (every? #(and (integer? (:weight %)) (<= 1 (:weight %))) (:seats holds)))]
   [:T-below-1
    (fn [_ holds] (and (integer? (:T holds)) (<= 1 (:T holds))))]
   [:an-ownership-seated-twice
    (fn [_ holds] (distinct-count? (map :ownership (:seats holds))))]
   [:two-ownerships-for-one-person
    (fn [_ holds] (distinct-count? (map :person (:seats holds))))]
   [:T-out-of-reach
    (fn [opts holds] (boolean ((:wins? opts) holds (silence/ownerships holds))))]
   [:one-owner-reaches-T-alone
    (fn [opts holds]
      (or (< (count (set (map :person (:seats holds)))) 2)
          (not-any? #((:wins? opts) holds #{(:ownership %)}) (:seats holds))))]])

(defn unlawful
  "The word of the first rule of `lawful-rules` that an owner state breaks,
  or nil when it is lawful."
  [opts holds]
  (some (fn [[word holds?]] (when-not (holds? opts holds) word)) lawful-rules))

(defn lawful-state?
  [opts holds]
  (nil? (unlawful opts holds)))

;; ------------------------------------------------------ what the judge reads

(defn item-of
  "The item that `id` names in what the judge reads, or nil."
  [judged id]
  (some #(when (= id (:id %)) %) (:started judged)))

(defn owner-states
  "Every owner state the lane has had, in order."
  [judged]
  (filter #(= :owner-state (:kind %)) (:started judged)))

(defn current-owner-state
  "The latest owner state. An owner state is a slot item and never enters
  `:ended`."
  [judged]
  (last (owner-states judged)))

(defn closed?
  [judged]
  (boolean (some #(and (= :open (:kind %)) (contains? (:ended judged) (:id %)))
                 (:started judged))))

;; ---------------------------------------------------------------- voices

(def names-its-holder
  "The kinds whose holder is what the act gives or records for someone, and
  so part of what a voice agrees to (law 53; the machine's
  `Kind.namesItsHolder`, edition 4): a permission given or lent, its
  narrowing or release, a hand, an ownership, a signing key or a leave for
  one, an agent's record, a vault entry, a right to make lanes, a hold."
  #{:given :lent :narrowing :release :hand :ownership :signing-key :keyleave
    :agentof :vault-entry :maker :hold})

(defn- for-content
  "A start as the content holds it: held by the act's sender, and of a kind
  that does not name its holder, it is written with the one placeholder
  holder `:system`, so the content is the same whoever sends the act (law
  53; laws 23 and 43: a row is its sender's; the machine's
  `Start.forContent`, D9, K347). Any other holder is kept."
  [act st]
  (if (and (= (:holder st) (:sender act)) (not (contains? names-its-holder (:kind st))))
    (assoc st :holder :system)
    st))

(defn content
  "The content of an act, which a voice agrees to: its place, what it starts
  (each start `for-content`) and what it ends. The owner state is not in it:
  a voice keeps the state it was given under apart from what it agrees to
  (law 53), and an owner act names its state in what it starts."
  [act]
  {:place (:place act) :starts (mapv #(for-content act %) (:starts act)) :ends (set (:ends act))})

(def ends-only-take-away
  "The kinds whose ending only takes away (law 19, the machine's C14): a
  permission given or lent, a release, a hold on bytes, a voice, a key, a
  hand of the policy, a right to make lanes, a vault entry. Ending anything
  else (an owner state, an ownership, a challenge, a row) changes the owners
  or the lane, so a closed lane does not take it (law 20, K293)."
  #{:given :lent :release :hold :voice :signing-key :hand :maker :vault-entry})

(defn only-takes-away?
  "An act, or the content of one, that does something and only takes away:
  each start a narrowing of a permission (law 20 at the sixth pass: \"the
  ending or the narrowing of a permission\"; law 26, a narrowing only
  lowers; the machine's table puts it at level 0, K321), and each end an
  item of `judged` whose kind only takes away when it ends."
  [judged act-or-content]
  (and (boolean (or (seq (:starts act-or-content)) (seq (:ends act-or-content))))
       (every? #(= :narrowing (:kind %)) (:starts act-or-content))
       (every? #(contains? ends-only-take-away (:kind (item-of judged %))) (:ends act-or-content))))

(defn switches-the-timer-on?
  "An act, or the content of one, that only switches the silence timer on
  (law 20, Q15; the machine's `timerOnShape`): the current owner state has
  no timer, it ends nothing, and it starts one owner state that is the
  current one with a timer set and nothing else changed."
  [holds act-or-content]
  (let [[st & more] (:starts act-or-content)
        holds' (:holds st)]
    (boolean (and holds (nil? (:timer holds)) (empty? (:ends act-or-content)) (nil? more)
                  (= :owner-state (:kind st))
                  (some? (:timer holds'))
                  (= holds' (assoc holds :timer (:timer holds')))))))

(defn counts-for
  "The ownership of `holds` that a voice speaks for, or nil. Her own voice
  speaks for her seat. A voice held by someone else speaks for the
  ownership it names at `[:holds :for]` only where the input
  `:voice-can-be-lent?` is on and the caller's `:borrows-from?` says that
  its holder borrows from that ownership."
  [opts holds voice]
  (if-let [own (silence/seat-of-person holds (:holder voice))]
    (:ownership own)
    (let [named (get-in voice [:holds :for])]
      (when (and (:voice-can-be-lent? opts)
                 (some? (silence/seat holds named))
                 ((:borrows-from? opts) (:holder voice) named))
        named))))

(defn live-voice?
  "A voice not taken back and, where the input `:voice-dies-with-its-state?`
  is on, given under the current owner state."
  [opts judged voice]
  (and (= :voice (:kind voice))
       (not (contains? (:ended judged) (:id voice)))
       (or (not (:voice-dies-with-its-state? opts))
           (= (get-in voice [:holds :given-under]) (:id (current-owner-state judged))))))

(defn cited
  "The items that `act` names in `:stands` (law 59), as the judge holds
  them."
  [judged act]
  (keep #(item-of judged %) (:stands act)))

(defn cited-voices
  "The voices among what `act` names in `:stands` (law 59)."
  [judged act]
  (filter #(= :voice (:kind %)) (cited judged act)))

(defn speaks-for
  "The ownership of the current owner state that `voice` counts for, for
  content `c`, or nil: a live voice that agrees to `c`, given from an
  ownership that the current state seats (the machine's `tBacked`). The
  voice says that ownership, `:src`. Where it outlives the state it was given
  under, it may have been given from a seat that state did not have. A voice
  that says none is read by the seat its owner had in the state it was given
  under."
  [opts judged c voice]
  (let [now (:holds (current-owner-state judged))
        under (:holds (item-of judged (get-in voice [:holds :given-under])))]
    (when (and (live-voice? opts judged voice)
               (= c (get-in voice [:holds :agrees-to])))
      (when-let [o (or (:src voice) (counts-for opts under voice))]
        (when (silence/seat now o) o)))))

(defn backers
  "The owners behind content `c`, as a set of ownership ids of the current
  owner state, so each counts once, read from `voices`: by law 59 the
  voices an act names (`cited-voices`). Without `voices`, every voice the
  judge holds (what a tool reads to fill in an act's `:stands`)."
  ([opts judged c] (backers opts judged c (:started judged)))
  ([opts judged c voices]
   (into #{} (keep #(speaks-for opts judged c %)) voices)))

(defn stands?
  "Law 59: every voice the act names counts for its content. An act that
  names a voice that does not agree to it (dead, taken back, given under
  another state, or for another act) names a right she does not hold, and
  is refused; a live voice it does not name is not read."
  [opts judged act]
  (let [c (content act)]
    (every? #(some? (speaks-for opts judged c %)) (cited-voices judged act))))

(defn backed?
  "An act that takes T is backed when it stands on what it names (law 59)
  and the owners behind the voices it names win in the current owner state
  (laws 53, 59)."
  [opts judged act]
  (boolean (and (stands? opts judged act)
                ((:wins? opts) (:holds (current-owner-state judged))
                               (backers opts judged (content act) (cited-voices judged act))))))

;; ---------------------------------------------------- what takes T

(defn takes-T-by-default?
  "The default of the input `:takes-T?`, law 52's list: the owner act, the
  close, erasing another's bytes or vault entry, a change of the base's
  policy or the handing of a piece of it, and revoking another's signing
  key. The owner act and the close take T whatever the input says."
  [act judged]
  (let [started-kinds (set (map :kind (:starts act)))
        ended (keep #(item-of judged %) (:ends act))]
    (boolean
     (or (contains? started-kinds :owner-state)
         (some #(= :open (:kind %)) ended)
         (some #(and (contains? #{:hold :vault-entry :signing-key} (:kind %))
                     (not= (:sender act) (:holder %)))
               ended)
         (some started-kinds [:policy-piece :hand])
         (some #(= :policy-piece (:kind %)) ended)))))

;; ---------------------------------------------------------------- inputs

(def defaults
  "The inputs that the laws leave open (brief C, \"What is open\"), each at
  its default. A caller merges its own over these. None is decided."
  {:wins?                      weights-reach-T?
   :answers                    :any-taken-act-on-the-fixed-path
   :takes-T?                   takes-T-by-default?
   :voice-dies-with-its-state? true
   :voice-can-be-taken-back?   true
   :voice-can-be-lent?         false
   :close-takes                #{:challenge :here :removal-by-silence
                                 ;; law 20 at the sixth pass (sitting 3, line 6;
                                 ;; K293, K341): a closed lane takes any voice; a
                                 ;; voice by itself changes nothing, and the act it
                                 ;; is for is what is judged when it lands
                                 :voice
                                 ;; law 20 (Q15, K182): the owners may still switch
                                 ;; the silence timer on, by T
                                 :switching-the-timer-on}
   :margin                     0
   :first-key-means            :first-ever
   :may-send?                  (fn [_party _act _judged] true)
   :signed-in?                 (constantly false)
   :holds-a-key?               (constantly false)
   ;; Not in the brief's table: how a lend of an ownership to an agent is
   ;; read, and whether this line is the base (where signatures are always
   ;; on, law 32). Both are given by the caller.
   :borrows-from?              (constantly false)
   :base?                      false})

;; ---------------------------------------------------------- the context

(defn what-it-is
  "What an act is, read from what it starts and ends."
  [judged act]
  (let [kinds (map :kind (:starts act))
        ended (map #(:kind (item-of judged %)) (:ends act))]
    (cond
      (= [:voice] kinds) :voice
      ;; Round 3 (rule 8): the laws do not say whether one act may start
      ;; two "I am here"s or two challenges; the frozen core takes them, each
      ;; judged as its own mark, so C does.
      (and (seq kinds) (empty? ended) (every? #{:challenge} kinds)) :challenge
      (and (seq kinds) (empty? ended) (every? #{:here} kinds)) :here
      (some #{:owner-state} kinds) :owner-act
      (some #{:signing-key} kinds) :adding-a-key
      (and (empty? kinds) (seq ended) (every? #{:voice} ended)) :taking-back-a-voice
      (and (empty? kinds) (some #{:open} ended)) :close
      (and (empty? kinds) (seq ended) (every? #{:signing-key} ended)) :revoking-a-key
      (= :fixed-path (:place act)) :other-on-the-fixed-path
      :else :elsewhere)))

(defn judging-point
  "The later of the act's own stamp and what its place has reached (law 7)."
  [judged act]
  (later (get-in judged [:reached (:place act)]) (:stamp act)))

(defn context
  "What every check reads."
  [opts judged act]
  (let [current (current-owner-state judged)
        kind (what-it-is judged act)]
    {:opts opts :judged judged :act act :kind kind
     :current current :holds (:holds current)
     :now (judging-point judged act)
     :closed? (closed? judged)
     :takes-T? (or (contains? #{:owner-act :close} kind)
                   (boolean ((:takes-T? opts) act judged)))}))

;; ------------------------------------------------------------ the checks

(defn- the-start [act] (first (:starts act)))

(defn- proposed [act] (:holds (the-start act)))

(defn signatures-on?
  "Signatures are on in the base, and in a lane whose owner state opted in
  (law 32)."
  [opts holds]
  (boolean (or (:base? opts) (:signatures holds))))

(defn- signed?
  "A voice carries its signature in the voice (brief C's form); every other
  act, on the act."
  [{:keys [act kind]}]
  (true? (if (= :voice kind) (get-in (the-start act) [:holds :signed?]) (:signed? act))))

(def ^:private on-the-fixed-path
  #{:voice :challenge :here :owner-act :close :taking-back-a-voice})

(def first-checks
  "The checks every act meets first, each with the word of its refusal."
  [[:does-nothing
    (fn [{:keys [act]}] (or (boolean (seq (:starts act))) (boolean (seq (:ends act)))))]
   [:id-used
    (fn [{:keys [act judged]}]
      (let [used (into #{} (map :id) (:started judged))]
        (not-any? #(contains? used (:id %)) (:starts act))))]
   [:not-live
    ;; An ownership is no item of its own here: it is live while it is a
    ;; seat of the current owner state.
    (fn [{:keys [act judged holds]}]
      (every? #(and (not (contains? (:ended judged) %))
                    (or (some? (item-of judged %)) (some? (silence/seat holds %))))
              (:ends act)))]
   [:not-on-the-fixed-path
    (fn [{:keys [act kind]}] (or (not (on-the-fixed-path kind)) (= :fixed-path (:place act))))]
   [:unsigned
    (fn [{:keys [opts act holds] :as ctx}]
      (or (not= :fixed-path (:place act)) (not (signatures-on? opts holds)) (signed? ctx)))]])

(def voice-checks
  "A voice is an act of its own by one owner (law 53). It names an owner
  state of the lane that it is given under. A voice given under a state that
  is no longer current is kept, not refused: it is dead, counts for nothing,
  and as a taken act of hers still stops her clock (law 53, K189). Its owner
  is an owner in the state it is given under."
  [[:not-her-voice
    (fn [{:keys [act]}] (= (:sender act) (:holder (the-start act))))]
   [:names-no-owner-state
    (fn [{:keys [act judged]}]
      (= :owner-state (:kind (item-of judged (get-in (the-start act) [:holds :given-under])))))]
   ;; Act 1, "voice on nothing" (laws 53, 59; the machine's `herself`:
   ;; `ownsNow`, or `voiceLentBy`): her voice stands on an ownership of her
   ;; own that the current owner state seats, among the ids the act names,
   ;; as an "I am here" and a challenge do. Whatever state it is given
   ;; under: a voice under a replaced state is kept, dead (K189). Where a
   ;; voice can be lent, a holder who is no owner speaks for the ownership
   ;; she borrows from (`counts-for`).
   [:not-an-owner
    (fn [{:keys [opts act judged holds]}]
      (let [under (item-of judged (get-in (the-start act) [:holds :given-under]))]
        (or (silence/stands-on-her-ownership? holds act)
            (and (nil? (silence/seat-of-person holds (:sender act)))
                 (some? (counts-for opts (or (:holds under) holds) (the-start act)))))))]])

(def taking-back-checks
  "Her owner may take a voice back before the act lands (law 53, a default)."
  [[:cannot-be-taken-back
    (fn [{:keys [opts]}] (boolean (:voice-can-be-taken-back? opts)))]
   [:not-her-voice
    (fn [{:keys [act judged]}] (every? #(= (:sender act) (:holder (item-of judged %))) (:ends act)))]])

(defn newly-seated
  "The seats of the proposed owner state that the current one does not
  have."
  [holds holds']
  (remove #(contains? (silence/ownerships holds) (:ownership %)) (:seats holds')))

(defn states-the-whole-change?
  "An owner act states the whole change (law 17): it ends exactly the
  ownerships that its state drops, a kept ownership keeps its person, and a
  new ownership has an id that no owner state ever held (law 26: ended is
  ended)."
  [{:keys [act holds judged]}]
  (let [holds' (proposed act)
        ever (into #{} (mapcat #(map :ownership (get-in % [:holds :seats]))) (owner-states judged))]
    (and (= (set (:ends act)) (set/difference (silence/ownerships holds) (silence/ownerships holds')))
         (every? (fn [s]
                   (if-let [was (silence/seat holds (:ownership s))]
                     (= (:person s) (:person was))
                     (not (contains? ever (:ownership s)))))
                 (:seats holds')))))

(def owner-act-checks
  "The owner act (laws 16 to 18). It states the whole change at once and
  names the owner state it was written against; it is refused when that is
  not the current one, so of the owner acts written against one state at
  most one is taken. A challenge or an \"I am here\" starts no owner state,
  so neither changes which state is current."
  [[:not-one-owner-state
    (fn [{:keys [act]}] (= [:owner-state] (map :kind (:starts act))))]
   [:not-the-current-owner-state
    (fn [{:keys [act current]}] (= (:id current) (:replaces (the-start act))))]
   [:does-not-state-the-whole-change states-the-whole-change?]
   [:unlawful-owner-state
    (fn [{:keys [opts act]}] (lawful-state? opts (proposed act)))]
   [:not-signed-in
    (fn [{:keys [opts act holds]}]
      (every? #(boolean ((:signed-in? opts) (:person %))) (newly-seated holds (proposed act))))]
   [:holds-no-key
    ;; Law 16: where signatures are on, an owner has registered a key. Asked
    ;; of each new owner, and of every owner when this act switches them on.
    (fn [{:keys [opts act holds]}]
      (let [holds' (proposed act)]
        (or (not (signatures-on? opts holds'))
            (every? #(boolean ((:holds-a-key? opts) (:person %)))
                    (if (signatures-on? opts holds) (newly-seated holds holds') (:seats holds'))))))]
   ;; Law 20 (Q15): in a closed lane its owners may still switch the timer
   ;; on, by T, where the input `:close-takes` names it; no other change of
   ;; the timer.
   [:timer-changes-after-close
    (fn [{:keys [opts closed? act holds]}]
      (or (not closed?) (= (:timer holds) (:timer (proposed act)))
          (and (switches-the-timer-on? holds act)
               (contains? (:close-takes opts) :switching-the-timer-on))))]])

(def close-checks
  "The close ends the lane's \"open\" and nothing else. The base never
  closes (law 20)."
  [[:ends-more-than-the-lane
    (fn [{:keys [act judged]}] (every? #(= :open (:kind (item-of judged %))) (:ends act)))]
   [:the-base-never-closes
    (fn [{:keys [opts]}] (not (:base? opts)))]])

(def other-checks
  "An act on the fixed path that is none of the owners' acts is not judged
  here as one of theirs."
  [[:not-an-act-of-the-owners (constantly false)]])

(defn kind-checks
  [kind]
  (case kind
    :voice voice-checks
    :challenge silence/challenge-checks
    :here silence/here-checks
    :taking-back-a-voice taking-back-checks
    :owner-act owner-act-checks
    :close close-checks
    :adding-a-key signing-keys/adding-checks
    :revoking-a-key signing-keys/revoking-checks
    :other-on-the-fixed-path other-checks
    :elsewhere []))

;; ------------------------------------------------- removal, and a closed lane

(defn removal-by-silence?
  "Whether this owner act is a removal by silence at its judging point. It
  starts the owner state and nothing else (the machine's `bySilence`): an act
  that starts a mark or an ownership beside it changes more than law 21 lets
  the reduced sets change. `:starts-in-all`, where the caller gives it, counts
  the starts of the act she sent, of which `act` may be a part."
  [{:keys [opts judged act holds now]}]
  (and (= 1 (:starts-in-all act (count (:starts act))))
       (silence/removal-by-silence? opts (:started judged) holds (proposed act) (set (:ends act)) now)))

(defn owner-act-backed?
  "An owner act is backed when it stands on the current owner state (it
  names it in `:stands`, law 59, beside naming it by `:replaces`, law 17),
  every voice it names counts for it, and the owners behind those voices
  win in the current state, or it is a removal by silence and they win in
  the reduced sets (law 21)."
  [{:keys [opts judged act holds current] :as ctx}]
  (let [voters (backers opts judged (content act) (cited-voices judged act))]
    (and (contains? (set (:stands act)) (:id current))
         (stands? opts judged act)
         (or (boolean ((:wins? opts) holds voters))
             (and (removal-by-silence? ctx)
                  (silence/silence-wins? (:wins? opts) holds (set (:ends act)) voters))))))

(defn- voice-for-a-removal?
  "A voice whose content has the shape of a removal by silence from the
  current owner state. Whether their time has run out is known only when
  the removal lands."
  [{:keys [current holds]} c]
  (let [[st & more] (:starts c)]
    (and (nil? more)
         (= :owner-state (:kind st))
         (= (:id current) (:replaces st))
         (silence/removal-shape? holds (:holds st) (:ends c)))))

(defn closed-word
  "What an act is, in the words of the input `:close-takes`. A voice is
  `:voice`, whatever it is for: what it agrees to is not read here (law 20
  at the sixth pass; K341, the machine's D4: a voice is at its own level)."
  [{:keys [act kind judged holds] :as ctx}]
  (case kind
    (:challenge :here :voice) kind
    :owner-act (cond (removal-by-silence? ctx) :removal-by-silence
                     (switches-the-timer-on? holds act) :switching-the-timer-on
                     :else :owner-act)
    (if (only-takes-away? judged act) :only-takes-away kind)))

(defn taken-when-closed?
  "A closed lane takes every act that only takes away (law 20), and what
  the input `:close-takes` names."
  [{:keys [opts] :as ctx}]
  (let [word (closed-word ctx)]
    (or (= :only-takes-away word) (contains? (:close-takes opts) word))))

(def last-checks
  "The checks every act meets last: the close, the voices behind an act
  that takes T, and who may send it."
  [[:closed
    (fn [ctx] (or (not (:closed? ctx)) (taken-when-closed? ctx)))]
   [:not-backed
    (fn [{:keys [opts judged act kind takes-T?] :as ctx}]
      (cond (= :owner-act kind) (owner-act-backed? ctx)
            takes-T? (backed? opts judged act)
            :else true))]
   [:may-not-send
    (fn [{:keys [opts judged act takes-T?]}]
      (or (not takes-T?) (boolean ((:may-send? opts) (:sender act) act judged))))]])

;; -------------------------------------------------------------- the judge

(defn judge
  "Judges one act against what the judge reads, under `opts` merged over
  `defaults`. Gives :taken, or the word of the first check it fails.

  For an act in a part this says only what the owners' side says: whether
  the close lets it through, and whether an act that takes T has its
  voices. The part's own checks are another gate's."
  [opts judged act]
  (let [ctx (context (merge defaults opts) judged act)
        fails (fn [checks c] (some (fn [[word holds?]] (when-not (holds? c) word)) checks))
        ;; several marks of one kind in one act: each start meets the kind's
        ;; checks as a mark of its own
        each (if (#{:here :challenge} (:kind ctx))
               (map #(assoc-in ctx [:act :starts] [%]) (:starts act))
               [ctx])]
    (or (fails first-checks ctx)
        (some #(fails (kind-checks (:kind ctx)) %) each)
        (fails last-checks ctx)
        :taken)))

(defn used-by
  "The voices a taken act uses up, which it ends with it (law 53: \"A voice
  is used up by the one act it lets through, whoever sends that act: once
  that act is taken, the voice counts for nothing more\", Q13; the
  machine's `usedBy`, part (a), D7): each voice among the ids the act
  stands on (law 59) that agrees to the act's content, in the order the act
  names them. An id the act ends by name, or one already ended, is not
  named. Given what the judge read before the act and the act; it does not
  read the verdict: call it for a taken act."
  [judged act]
  (let [c (content act)]
    (into [] (comp (filter #(let [it (item-of judged %)]
                              (and (= :voice (:kind it)) (= c (get-in it [:holds :agrees-to])))))
                   (remove #(contains? (set (:ends act)) %))
                   (remove #(contains? (:ended judged) %))
                   (distinct))
          (:stands act))))

(defn take-act
  "What the judge reads after a taken act: its items started at the point
  it was judged at, its ends ended with the voices it used up (`used-by`),
  and its place's clock moved there."
  [judged act]
  (let [at (judging-point judged act)]
    (-> judged
        (update :started (fnil into [])
                (map #(assoc % :place (:place act) :judged-at at) (:starts act)))
        (update :ended (fnil into #{}) (concat (:ends act) (used-by judged act)))
        (assoc-in [:reached (:place act)] at))))

(defn run
  "Judges `acts` one after another. Gives the verdicts in order and what the
  judge reads at the end. A refused act changes nothing."
  [opts judged acts]
  (reduce (fn [{:keys [judged] :as so-far} act]
            (let [verdict (judge opts judged act)]
              (-> so-far
                  (update :verdicts conj verdict)
                  (assoc :judged (if (= :taken verdict) (take-act judged act) judged)))))
          {:verdicts [] :judged judged}
          acts))
