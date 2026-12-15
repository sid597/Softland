import Machine.LawsDefs

namespace Machine.Laws

/-! ## F. Identity (laws 30 to 33, 56, 58) -/

/-- Laws 21, 32, 53. "A key signature, checked by fixed code, is required for
every act on the fixed path (a voice, an 'I am here' and a challenge among
them) in the base, and in lanes that opt in … the gate checks a signature
against the key the base holds at the point the act is judged at." Where
signatures are on, and for the act that makes a lane with signatures on, an
act on the fixed path that is taken and that the door did not send is sent by
a person and carries a key that the base holds for her at the point the act is
judged at. `aVoiceNeedsAKeyHeldAtTheJudgingPoint` says it of a voice. Claimed
for `Table.v3`. -/
def everyActOnTheFixedPathIsSigned : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    a.place = .fixed → a.sender.who ≠ .system →
    (signaturesOn Table.v3 s = true ∨
      (unmade s.started = true ∧ ∃ os ∈ statesOf a, os.signatures = true)) →
    ∃ p k, a.sender.who = .person p ∧ a.sender.key = some k ∧
      (p, k) ∈ (policyFor base s a).keys

/-- Law 32 (**pending L22**: the base's policy as a place is a session's).
"Every other act is unsigned." The verdict on an act that sits on
a part, or in the base's policy, is the same whatever key it carries. The act
that adds a further key sits in its person's own record and is signed
(law 56, L22): the law's "every other act" does not hold of it. Claimed for
`Table.v3`. -/
def anActOnAPartOrThePolicyIsUnsigned : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (k : Option Nat),
    (a.place.isPart = true ∨ a.place = .policy) →
    judge Table.v3 base s { a with sender := { a.sender with key := k } } =
      judge Table.v3 base s a

/-- Law 33. "Keys belong to a person … Several keys are one voice." Which of
her keys signs changes no verdict: the same act, signed with any two keys that
the base holds for its sender at the point it is judged at, gets the same
verdict. Claimed for `Table.v3`. -/
def severalKeysAreOneVoice : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (p k k' : Nat),
    a.sender.who = .person p →
    (p, k) ∈ (policyFor base s a).keys → (p, k') ∈ (policyFor base s a).keys →
    judge Table.v3 base s { a with sender := { a.sender with key := some k } } =
      judge Table.v3 base s { a with sender := { a.sender with key := some k' } }

/-- Laws 17, 33. "Weight belongs to the owner. Several keys are one voice." An
owner counts once: whether a set of owners wins depends only on who is in it,
not on how often, nor in what order. So two voices of one owner weigh what one
does. Claimed for every weighted family. -/
def anOwnerCountsOnce : Prop :=
  ∀ (ws : List (Nat × Nat)) (T : Nat) (S S' : List Nat),
    (∀ o, o ∈ S ↔ o ∈ S') →
    (Family.weighted ws T).wins S = (Family.weighted ws T).wins S'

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

/-- Laws 5, 30, 32, 56. "A key revoked in the base stops working in every
lane"; "revoking it stops sign-ins through it from that point on". The base's
record has a point for the state it began from and one for each act that
arrived, and its newest point is the policy of its line as it stands. That
policy holds a key for a person exactly while the base's line holds one that
is started and not ended, and a sign-in way likewise. So from the point of the
act that ends a key or a way, the base holds it no more;
`aRevokedKeyStopsWorkingWithinTheDoorsLag` and
`anActComesThroughALiveSignInWay` say what follows in a lane. Claimed for
`Table.v3`. -/
def theBasesRecordIsItsLinesPolicy : Prop :=
  (∀ (s : State) (h : List Act),
    (runBase Table.v3 s h).2.length = h.length + 1 ∧
    (runBase Table.v3 s h).2.at h.length = policyOf (runBase Table.v3 s h).1.state) ∧
  (∀ (s : State) (p k : Nat),
    (p, k) ∈ (policyOf s).keys ↔
      ∃ it ∈ s.started, it.kind = .key ∧ it.holder = .person p ∧
        it.payload = .body (.num k) ∧ it.id ∉ s.ended) ∧
  (∀ (s : State) (w : Nat),
    w ∈ (policyOf s).ways ↔
      ∃ it ∈ s.started, it.kind = .signInWay ∧ it.payload = .body (.num w) ∧
        it.id ∉ s.ended)

/-- Laws 17, 34, 56, 57 (**pending L22**, and **step 0: law 57**: the two
places of the base are a session's; **L27**, which would let the making act
start one lend; **L28**, where a lend of the right to make lanes sits). "A
fact sits at `[lane part entity
key]`"; "the base's policy and each person's keys are kinds of their own and
not parts". An act that is taken starts each thing where its kind sits: a row,
a permission, a release, a hold on bytes, a rule, a limit and a setting on a
part; an ownership, an owner state, a lane's "open", a voice, a challenge and
an "I am here" on the fixed path; a piece of the base's policy and a hand of
one in the policy; a key, a right to make lanes and a vault entry in the
record of the person who holds it. And a row sits in a cell.
`theFixedPathIsNotTheSendersChoice` says the second of these. Claimed for
`Table.v3`. -/
def everyKindSitsWhereTheTableSays : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts,
      (st.kind.onAPart = true → ∃ n, a.place = .part n) ∧
      (st.kind.onFixedPath = true → a.place = .fixed) ∧
      (st.kind.inThePolicy = true → a.place = .policy) ∧
      (st.kind.inAPersonsRecord = true → ∃ p, a.place = .person p ∧ st.holder = .person p) ∧
      (st.kind = .row → st.slot.isSome = true)

/-- Laws 28, 56. "… kinds of their own and not parts, so law 28 does not reach
them." No ownership and no permission gives a right on the fixed path, on the
base's policy or on a person's record: a right is on a part. So an owner's
hold on every part of the base is no hold on its policy or on anyone's keys.
Claimed for every item. -/
def noRightReachesThePolicyOrAPersonsRecord : Prop :=
  ∀ (it : Item) (pl : Place), (rightOn it pl).isSome = true → ∃ n, pl = .part n

end Machine.Laws
