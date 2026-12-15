import Machine.LawsDefs

namespace Machine.Laws

/-! ## F. Identity (laws 30 to 33, 56, 58, 60) -/

/-- A first state whose every item sits where its kind sits: a piece of the
policy in the policy, a key, a right to make lanes, a vault entry, whose agent
an agent is and a leave for a key in a person's record; an ownership, an owner
state and the rest of the fixed path on it; a row and a permission on a part.
A deploy writes the base's first state so. -/
def placedStart (s : State) : Bool :=
  s.started.all (fun it =>
    (!(it.kind.inThePolicy || it.kind.inAPersonsRecord || it.kind == .agentOf ||
        it.kind == .keyLeave) || it.place == .policy || it.place.owner?.isSome) &&
    (!it.kind.onFixedPath || it.place == .fixed) &&
    (!it.kind.onAPart || it.place.isPart))

/-- A state the machine reaches: a lane from its empty line, beside any base,
or the base from a first state whose items are placed (`placedStart`); and
sound, so that one id names one item (after the second prover, run 3). -/
def ReachedState (s : State) : Prop :=
  s.sound = true ∧
  ((∃ (b₀ : BaseRecord) (h : List Act), s = (run Table.v3 b₀ {} h).state) ∨
  (∃ (s₀ : State) (h : List Act), placedStart s₀ = true ∧ s = (runBase Table.v3 s₀ h).1.state))

/-- Laws 21, 32, 53. "A key signature, checked by fixed code, is required for
every act on the fixed path (a voice, an 'I am here' and a challenge among
them) in the base, and in lanes that opt in … the gate checks a signature
against the key the base holds at the point the act is judged at." Where
signatures are on, and for the act that makes a lane with signatures on, an
act on the fixed path that is taken is sent by a person and carries a key that
the base holds for her at the point the act is judged at. **Mended (run 3):**
no sender is let off. The law exempts only the door's own acts, and the door
starts nothing on the fixed path (its one kind, a vault entry, sits in a
person's record), so `:system` signs as anyone does. **False on the frozen
core** (proved; `mustSign`, Core:1233, still lets `:system` off): kept as the
law's sentence. Claimed for `Table.v3`. -/
def everyActOnTheFixedPathIsSigned : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    a.place = .fixed →
    (signaturesOn Table.v3 s = true ∨
      (unmade s.started = true ∧ ∃ os ∈ statesOf a, os.signatures = true)) →
    ∃ p k, a.sender.who = .person p ∧ a.sender.key = some k ∧
      (p, k) ∈ (policyFor base s a).keys

/-- Law 32 (Q2). "A key signature … is required … for every act on a person's
keys, her first key apart." An act in a person's record that starts or ends a
key, and is taken, carries a key that the base holds for its sender at the
point it is judged at; unless it is her first key: the act ends no key, and
its sender holds no live key. **False on the frozen core** (breaker, checked
in Lean): `Backed` (Core:1554) lets off any sender who holds no live key, so a
keyless owner's unsigned revoking of another's key by T is taken. The sentence
is the law's; the core's guard should let off only an act that starts her
first key. Claimed for `Table.v3`. -/
def anActOnHerKeysIsSigned : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    onKeys a s.started = true →
    ((∃ it ∈ s.started, it.kind = .key ∧ it.holder = a.sender.who ∧ it.id ∉ s.ended) ∨
      (∃ it ∈ s.started, it.id ∈ a.ends ∧ it.kind = .key)) →
    ∃ p k, a.sender.who = .person p ∧ a.sender.key = some k ∧
      (p, k) ∈ (policyFor base s a).keys

/-- Law 32. "Every other act is unsigned." **Mended (run 3):** every act that
is neither on the fixed path where signatures are on (or making a lane born
with them) nor on a person's keys gets the same verdict whatever key it
carries: a row, an act in the policy, an act on the fixed path of a lane with
signatures off, a right to make lanes or a vault entry in a person's record.
The name is kept. **After the prover (run 3):** of a reached state; of any
state it was false (an ownership sitting on a part lets a voice start there,
where `voiceSigned` reads the key). Claimed for `Table.v3`. -/
def anActOnAPartOrThePolicyIsUnsigned : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (k : Option Nat), ReachedState s →
    ¬ (a.place = .fixed ∧ (signaturesOn Table.v3 s = true ∨
        (unmade s.started = true ∧ ∃ os ∈ statesOf a, os.signatures = true))) →
    onKeys a s.started = false →
    judge Table.v3 base s { a with sender := { a.sender with key := k } } =
      judge Table.v3 base s a

/-- Law 33. "Keys belong to a person … Several keys are one voice." Which of
her keys signs changes no verdict: the same act, signed with any two keys that
the base holds for its sender at the point it is judged at, gets the same
verdict. That two voices of hers weigh as one is `anOwnerCountsOnce`. Claimed
for `Table.v3`. -/
def severalKeysAreOneVoice : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (p k k' : Nat),
    a.sender.who = .person p →
    (p, k) ∈ (policyFor base s a).keys → (p, k') ∈ (policyFor base s a).keys →
    judge Table.v3 base s { a with sender := { a.sender with key := some k } } =
      judge Table.v3 base s { a with sender := { a.sender with key := some k' } }

/-- Laws 17, 33. "Weight belongs to the owner. Several keys are one voice." An
owner counts once: whether a set of owners wins depends only on who is in it,
not on how often, nor in what order. **Mended (run 3)**, on the judge: an act
that is taken citing two voices on one ownership (signed with any keys) is
taken citing the first of them, the later one dropped; so two voices of one
owner weigh what one does. **After neon:** the later one, since the head of
what an act stands on also names whom it is counted to (law 43), which is not
law 33's matter.
Of a sound state (after the second prover: two items under one id broke it).
Claimed for every weighted family, and for `Table.v3`. -/
def anOwnerCountsOnce : Prop :=
  (∀ (ws : List (Nat × Nat)) (T : Nat) (S S' : List Nat),
    (∀ o, o ∈ S ↔ o ∈ S') →
    (Family.weighted ws T).wins S = (Family.weighted ws T).wins S') ∧
  (∀ (base : BaseRecord) (s : State) (a : Act) (v v' : Id) (it it' : Item),
    s.sound = true → judge Table.v3 base s a = .taken →
    v ∈ a.standsOn → v' ∈ a.standsOn → v ≠ v' →
    a.standsOn.idxOf v < a.standsOn.idxOf v' →
    it ∈ s.started → it' ∈ s.started → it.id = v → it'.id = v' →
    it.kind = .voice → it'.kind = .voice → it.src.isSome → it'.src = it.src →
    judge Table.v3 base s { a with standsOn := a.standsOn.filter (· ≠ v') } = .taken)

/-- Laws 32, 58. "A key revoked in the base stops working in every lane"; "the
base point a door stamps is at most a set distance behind". Under law 58's
third assumption, with its distance `lag`: once the base has moved `lag`
points past the point from which it holds a key no more, no act on the fixed
path that is signed with that key is taken where signatures are on, in any
state of any lane. The distance is data, and the statement holds for every
value of it. Claimed for `Table.v3`. -/
def aRevokedKeyStopsWorkingWithinTheDoorsLag : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (p k n : Nat) (d : Door),
    (∀ m, n ≤ m → (p, k) ∉ (base.at m).keys) →
    base.length - 1 ≤ a.stamp.base + d.lag →
    n + d.lag ≤ base.length - 1 →
    a.sender.who = .person p → a.sender.key = some k →
    a.place = .fixed → signaturesOn Table.v3 s = true →
    judge Table.v3 base s a ≠ .taken

/-- Laws 5, 30, 32, 56, 60. "A key revoked in the base stops working in every
lane"; "revoking it stops sign-ins through it from that point on"; "whose
agent an agent is is a fact of the base … apart from anything she lends the
agent". The base's record has a point for the state it began from and one for
each act that arrived, and its newest point is the policy of its line as it
stands; a later act only adds points, never rewrites one. **Mended after the
break (run 3):** the count of points is not said here: under law 7
(`pointsOnChange`) a point is added only for a taken act that changed the
policy or a person's record. **After the prover:** the first conjunct is of a
placed and sound first state; a key sitting on a part, ended there, changed the policy
with no point. That policy holds a key for a person exactly while the base's line
holds one that is started and not ended; a sign-in way likewise; and that
agent `n` is person `p`'s exactly while her record holds such a fact, started
and not ended (no lend enters it). So from the point of the act that ends a
key, a way or that fact, the base holds it no more;
`aRevokedKeyStopsWorkingWithinTheDoorsLag` and
`anActComesThroughALiveSignInWay` say what follows in a lane. Claimed for
`Table.v3`. -/
def theBasesRecordIsItsLinesPolicy : Prop :=
  (∀ (s : State) (h : List Act), placedStart s = true → s.sound = true →
    (runBase Table.v3 s h).2.getLast? = some (policyOf (runBase Table.v3 s h).1.state)) ∧
  (∀ (s : State) (h : List Act) (a : Act),
    (runBase Table.v3 s h).2 <+: (runBase Table.v3 s (h ++ [a])).2) ∧
  (∀ (s : State) (p k : Nat),
    (p, k) ∈ (policyOf s).keys ↔
      ∃ it ∈ s.started, it.kind = .key ∧ it.holder = .person p ∧
        it.payload = .body (.num k) ∧ it.id ∉ s.ended) ∧
  (∀ (s : State) (w : Nat),
    w ∈ (policyOf s).ways ↔
      ∃ it ∈ s.started, it.kind = .signInWay ∧ it.payload = .body (.num w) ∧
        it.id ∉ s.ended) ∧
  (∀ (s : State) (n : AgentId) (p : Nat),
    (n, p) ∈ (policyOf s).agents ↔
      ∃ it ∈ s.started, it.kind = .agentOf ∧ it.holder = .agent n ∧
        it.place = .person p ∧ it.id ∉ s.ended)

/-- Laws 17, 34, 56, 57, 60 (Q2; **L27**, which would let the making act start
one lend; **L28**, where a lend of the right to make lanes sits). "A fact sits
at `[lane part entity key]`"; "the base's policy and each person's keys are
kinds of their own and not parts". An act that is taken starts each thing
where its kind sits: a row, a permission, a release, a hold on bytes, a rule,
a limit, a setting and a narrowing on a part; an ownership, an owner state, a
lane's "open", a voice, a challenge and an "I am here" on the fixed path; a
piece of the base's policy and a hand of one in the policy; a key, a right to
make lanes and a vault entry in the record of the person who holds it; whose
agent an agent is, and the owners' leave for a new first key, in a person's
record. And a row sits in a cell. **Mended (run 3):** what sits in the policy
or in a person's record is started only in the base. **False on the frozen
core** (breaker, checked in Lean): a hand lent to one's own agent is a `lent`
that sits in the policy and is taken. The sentence is kept as the law's,
**pending** the question put to Sid whether that lend is to be taken, and
where it sits. **Also false on the frozen core** (neon, checked in Lean): an
owner starts a right to make lanes held by an agent in the base, so the right
is not in the record of a person who holds it; the core's change is in
`next-edition.md` (`payloadOk .maker`, law 22). Claimed for `Table.v3`. -/
def everyKindSitsWhereTheTableSays : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts,
      ((st.kind.onAPart = true ∨ st.kind = .narrowing) → ∃ n, a.place = .part n) ∧
      (st.kind.onFixedPath = true → a.place = .fixed) ∧
      (st.kind.inThePolicy = true → a.place = .policy) ∧
      (st.kind.inAPersonsRecord = true → ∃ p, a.place = .person p ∧ st.holder = .person p) ∧
      ((st.kind = .agentOf ∨ st.kind = .keyLeave) → ∃ p, a.place = .person p) ∧
      ((st.kind.inThePolicy = true ∨ st.kind.inAPersonsRecord = true ∨
          st.kind = .agentOf ∨ st.kind = .keyLeave) → inBase Table.v3 s.started = true) ∧
      (st.kind = .row → st.slot.isSome = true)

/-- Laws 28, 56. "… kinds of their own and not parts, so law 28 does not reach
them." No ownership and no permission gives a right on the fixed path, on the
base's policy or on a person's record: a right is on a part. **Mended
(run 3)**, on the judge: an act in the policy or in a person's record that is
taken is taken with every permission it stands on taken away from it, so no
permission does anything there. (An owner's power alone, law 52, is not a right
of law 28.) **The second conjunct is false on the frozen core** (breaker,
checked in Lean): an agent sets a global rule standing only on a hand lent to
it, which is a `lent`. Kept as the law's sentence, **pending** the same
question as `everyKindSitsWhereTheTableSays`. Claimed for every item, and for
`Table.v3`. -/
def noRightReachesThePolicyOrAPersonsRecord : Prop :=
  (∀ (it : Item) (pl : Place), (rightOn it pl).isSome = true → ∃ n, pl = .part n) ∧
  (∀ (base : BaseRecord) (s : State) (a : Act),
    (a.place = .policy ∨ ∃ q, a.place = .person q) →
    judge Table.v3 base s a = .taken →
    judge Table.v3 base s { a with standsOn := a.standsOn.filter (fun i =>
      !s.started.any (fun it => it.id == i && (it.kind == .given || it.kind == .lent))) } =
      .taken)

/-- Law 56 (Q14). "Only a person adds a key for herself … Until stored rules
run, the code's default is: her first key by signing in, and any further key
signed by a key she already has. A person who holds no key may add a new
first key once the base's owners allow it, by T." A key that a taken act
starts is the sender's own, in her own record, and either the act is signed by
a key the base holds for her, or she holds no live key and has never held one,
or she holds no live key and the owners' leave, not yet used (`leaveFor`).
**After neon:** "who holds no key" added to the leave. Claimed for
`Table.v3`. -/
def onlyAPersonAddsAKeyForHerself : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .key →
      ∃ p, st.holder = .person p ∧ a.sender.who = .person p ∧ a.place = .person p ∧
        ((∃ k, a.sender.key = some k ∧ (p, k) ∈ (policyFor base s a).keys) ∨
          ((¬ ∃ it ∈ s.started, it.kind = .key ∧ it.holder = .person p) ∨
            ((¬ ∃ it ∈ s.started, it.kind = .key ∧ it.holder = .person p ∧ it.id ∉ s.ended) ∧
              leaveFor s.started s.ended p = true)))

/-- Law 60 (Q5). "Whose agent an agent is is a fact of the base that only that
person sets, as only she adds a key for herself." A taken act that starts such
a fact starts it in its sender's own record, of an agent; a taken act that ends
one is sent by the person in whose record it sits. **Mended after the break
(run 3):** of a sound state, where one id names one item. That the fact is
of the base is `everyKindSitsWhereTheTableSays`; that an agent is one
person's is `anAgentIsOnePersonsAgent`. Claimed for `Table.v3`. -/
def onlyAPersonSaysWhoseAgentIsHers : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), s.sound = true →
    judge Table.v3 base s a = .taken →
    (∀ st ∈ a.starts, st.kind = .agentOf →
      ∃ p n, a.sender.who = .person p ∧ a.place = .person p ∧ st.holder = .agent n) ∧
    (∀ it ∈ s.started, it.id ∈ a.ends → it.kind = .agentOf →
      ∃ p, it.place = .person p ∧ a.sender.who = .person p)

/-- Laws 40, 43, 55, 60 (Q5, Q12; the arbiter of run 3). "For an agent she is
the person whose agent it is" (law 43); "the person whose agent it is" (law
40); "the person whose agent made it" (law 55); "whose agent an agent is is a
fact of the base that only that person sets" (law 60). The laws that read the
fact read one person, so the base's policy never holds two persons for one
agent. Said of what is read, from any sound state whose policy holds it. How
a claim is made good (the agent's side), and what a second person's claim
gets, the laws do not say, and this pins neither: Sid's, for the next pass.
**False on the frozen core** (not yet proved; the pair in
`LawsPairs/F_Identity.lean`, and neon's `baseTwoClaims`): two persons each
keep that agent 9 is theirs, both acts are taken, and the policy holds
`(9, 1)` and `(9, 2)`. Claimed for `Table.v3`. -/
def anAgentIsOnePersonsAgent : Prop :=
  ∀ (s : State) (h : List Act) (n : AgentId) (p q : Nat), s.sound = true →
    (∀ (m : AgentId) (x y : Nat), (m, x) ∈ (policyOf s).agents → (m, y) ∈ (policyOf s).agents → x = y) →
    (n, p) ∈ (policyOf (runBase Table.v3 s h).1.state).agents →
    (n, q) ∈ (policyOf (runBase Table.v3 s h).1.state).agents → p = q

/-- Laws 24, 60 (Q5). "'One's own agent' (law 24) … read[s] that fact. Until
it is kept for an agent, a lend to that agent is a lend to someone else's
agent." A taken lend to agent `n` by a person whom the base, at the point it is
judged at, does not hold `n` to be the agent of, lends a right and stands on a
source that she holds and that gives the right to give on its part, as it
stands now (after narrowing and the lends above it). **After neon:** stands
on, holds, and `rightNow` in place of `rightOn`. Claimed for `Table.v3`. -/
def aLendToAnAgentNotHersNeedsTheRightToGive : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (st : Start) (n : AgentId),
    judge Table.v3 base s a = .taken → st ∈ a.starts → st.kind = .lent →
    st.holder = .agent n →
    (∀ p, a.sender.who = .person p → (n, p) ∉ (policyFor base s a).agents) →
    ∃ r, st.payload = .body (.right r) ∧
      ∃ it ∈ s.started, st.src = some it.id ∧ it.id ∈ a.standsOn ∧
        it.holder = a.sender.who ∧
        ∃ g, rightNow s.started it a.place = some g ∧ g.give = true

end Machine.Laws
