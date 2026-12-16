import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct

namespace Machine.Laws

/-! ## F. Identity (laws 30 to 33, 56, 58, 60)

Run 4 (rule 4, K262): every statement is said of reached states
(`Machine/Reached.lean`), unless its comment names the words of its law that
speak of every state. Run 3's `ReachedState` and `placedStart` give way to
it. Every statement is said of `Table.v5`, the table of the fifth pass (`.v5`
is not a restriction of `.v3`, so nothing of `.v3` carries). The next act at a
reached line is `nextActAt` (`Machine/NextAct.lean`).

**Run 5** (edition 4, `Frozen: 28c5f962`): the base begins as an empty line
that says it is the base, and its first acts are judged (law 23, road (b);
the cause map's D1 and D2). A test of "the base" is read from which line it
is (`State.line`), never from what the line holds: before its first owner act
the base holds no owner state and, read as edition 3 read it (`inBase`,
`signaturesOn` with the line not said), it is a lane not made yet. -/

/-- Law 32: "in the base, and in lanes that opt in". Signatures are on at a
line that is the base, and at a lane whose owner state turns them on. Read
from which line it is (D2); a reached line says it. -/
def signaturesAreOnAt (s : State) : Bool :=
  s.line == .base || (ownerState s.started).any (fun x => x.2.signatures)

/-- Law 32, "her first key apart (law 56)": the act ends nothing and starts
one thing, a key of its sender's, in her own record, and she holds no live
key. The same test `anActOnHerKeysIsSigned` spells out. **(Run 5, after
neon)** Named so that the unsigned acts and a revoked key's acts read it. -/
def isHerFirstKey (s : State) (a : Act) : Prop :=
  a.ends = [] ∧
    (∃ st, a.starts = [st] ∧ st.kind = .key ∧ st.holder = a.sender.who) ∧
    a.place.owner? = some a.sender.who ∧
    ¬ ∃ it ∈ s.started, it.kind = .key ∧ it.holder = a.sender.who ∧ it.id ∉ s.ended

/-- Laws 21, 32, 53. "A key signature, checked by fixed code, is required for
every act on the fixed path (a voice, an 'I am here' and a challenge among
them) in the base, and in lanes that opt in … the gate checks a signature
against the key the base holds at the point the act is judged at." Where
signatures are on, and for the act that makes a lane with signatures on, an
act on the fixed path that is taken at a reached line is sent by a person and
carries a key that the base holds for her at the point the act is judged at.
No sender is let off: the door starts nothing on the fixed path, so `:system`
signs as anyone does. Run 3 found it false through `:system`; the core is
mended (C7). **Run 5** (sixth pass, laws 16, 23, 56; D1, D2): "in the base"
is read from which line it is (`signaturesAreOnAt`), so the base's first
owner act at deploy, "her seat and the base's first owner state, signed with
that key" (law 23), is asked a key whatever its owner state says of
signatures; run 4's text read the empty base as a lane not made yet and let
such an act off unless its owner state turned signatures on. Claimed for
`Table.v5`. -/
def everyActOnTheFixedPathIsSigned : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    a.place = .fixed →
    (signaturesAreOnAt l.state = true ∨
      (unmade l.state.started l.state.line = true ∧ ∃ os ∈ statesOf a, os.signatures = true)) →
    ∃ p k, a.sender.who = .person p ∧ a.sender.key = some k ∧
      (p, k) ∈ (policyFor b l.state a).keys

/-- Law 32 (Q2). "A key signature … is required … for every act on a person's
keys, her first key apart." An act in a person's record that starts or ends a
key, and is taken at a reached line, carries a key that the base holds for its
sender at the point it is judged at; unless it is her first key: the act
ends nothing and starts one thing, a key of its sender's, in her own record,
and she holds no live key. Run 3 found it false through a keyless sender's
revoking; the core is mended (C8, `firstKey`). **After neon** (check-neon-3,
break 2, checked in Lean: `Neon3EF.anActOnHerKeysIsSigned_mutant`, a judge
without stage 1's B2 takes person 4's unsigned act that starts two keys, and
one that starts a key and ends her record's entry 97): the exception was read
as "she holds no live key and ends no key", which lets a second key or another
end ride unsigned beside a first key; it is now her first key alone. Claimed
for `Table.v5`. -/
def anActOnHerKeysIsSigned : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    onKeys a l.state.started = true →
    ¬ (a.ends = [] ∧
        (∃ st, a.starts = [st] ∧ st.kind = .key ∧ st.holder = a.sender.who) ∧
        a.place.owner? = some a.sender.who ∧
        ¬ ∃ it ∈ l.state.started, it.kind = .key ∧ it.holder = a.sender.who ∧
          it.id ∉ l.state.ended) →
    ∃ p k, a.sender.who = .person p ∧ a.sender.key = some k ∧
      (p, k) ∈ (policyFor b l.state a).keys

/-- Law 32. "Every other act is unsigned." At a reached line, every act that
is neither on the fixed path where signatures are on (or making a lane born
with them) nor on a person's keys gets the same verdict whatever key it
carries: a row, an act in the policy, an act on the fixed path of a lane with
signatures off, a right to make lanes or a vault entry in a person's record.
**Run 5** (D1, D2): which acts are signed is read as in
`everyActOnTheFixedPathIsSigned`, from which line it is. Run 4's text is
false on the frozen core at the base's second act (checked in Lean, `F5`
below): after her first key, her seat with an owner state that leaves
signatures off is taken signed with key 11 and refused unsigned, as law 32
asks ("in the base"), and run 4's text called it unsigned. Claimed for
`Table.v5`. **(Run 5, after neon, W8)** Neon (checked in Lean,
`WeakABEFG.lean`, `W8_F_FirstKeyUnsigned`): every act on a person's keys was
left out, her first key with them, so a judge refusing her first key unless
it carried key 99 passed. Law 32 sets her first key apart from the signed
acts ("her first key apart (law 56). Every other act is unsigned"): it is
among the unsigned. -/
def anActOnAPartOrThePolicyIsUnsigned : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (k : Option Nat), nextActAt Table.v5 b l a →
    ¬ (a.place = .fixed ∧ (signaturesAreOnAt l.state = true ∨
        (unmade l.state.started l.state.line = true ∧ ∃ os ∈ statesOf a, os.signatures = true))) →
    (onKeys a l.state.started = false ∨ isHerFirstKey l.state a) →
    judge Table.v5 b l.state { a with sender := { a.sender with key := k } } =
      judge Table.v5 b l.state a

/-- Law 33. "Keys belong to a person … Several keys are one voice." At a
reached line, which of her keys signs changes no verdict: the same act, signed
with any two keys that the base holds for its sender at the point it is judged
at, gets the same verdict. That two voices of hers weigh as one is
`anOwnerCountsOnce`. Claimed for `Table.v5`. -/
def severalKeysAreOneVoice : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (p k k' : Nat), nextActAt Table.v5 b l a →
    a.sender.who = .person p →
    (p, k) ∈ (policyFor b l.state a).keys → (p, k') ∈ (policyFor b l.state a).keys →
    judge Table.v5 b l.state { a with sender := { a.sender with key := some k } } =
      judge Table.v5 b l.state { a with sender := { a.sender with key := some k' } }

/-- Laws 17, 33. "Weight belongs to the owner. Several keys are one voice." An
owner counts once. The first half is said of every weighted family: whether a
set of owners wins depends only on who is in it, not on how often, nor in what
order (law 17's "weight belongs to the owner" is said of the count itself, not
of a state). The second half, on the judge, of a reached line (run 4: the
cause map's row 27, "the statement"; run 3's form held a state with a
permission given from a voice, which no act can start): an act that is taken
citing two voices on one ownership is taken citing the first of them, the
later one dropped; so two voices of one owner weigh what one does. The later
one, since the head of what an act stands on also names whom it is counted
to (law 43). Claimed for every weighted family, and for `Table.v5`. -/
def anOwnerCountsOnce : Prop :=
  (∀ (ws : List (Nat × Nat)) (T : Nat) (S S' : List Nat),
    (∀ o, o ∈ S ↔ o ∈ S') →
    (Family.weighted ws T).wins S = (Family.weighted ws T).wins S') ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act) (v v' : Id) (it it' : Item),
    nextActAt Table.v5 b l a → judge Table.v5 b l.state a = .taken →
    v ∈ a.standsOn → v' ∈ a.standsOn → v ≠ v' →
    a.standsOn.idxOf v < a.standsOn.idxOf v' →
    it ∈ l.state.started → it' ∈ l.state.started → it.id = v → it'.id = v' →
    it.kind = .voice → it'.kind = .voice → it.src.isSome → it'.src = it.src →
    judge Table.v5 b l.state { a with standsOn := a.standsOn.filter (· ≠ v') } = .taken)

/-- Laws 32, 58. "A key revoked in the base stops working in every lane"; "the
base point a door stamps is at most a set distance behind". Under law 58's
third assumption, with its distance `lag`: once the base has moved `lag`
points past the point from which it holds a key no more, no act on the fixed
path that is signed with that key is taken where signatures are on, at any
reached line. The distance is data, and the statement holds for every value
of it (D8 puts the door's distances in the base's policy; no verdict reads
them, and a statement for every value says no less). **Run 5** (D1, D2):
"where signatures are on" is read from which line it is
(`signaturesAreOnAt`), as in `everyActOnTheFixedPathIsSigned`; run 4's text
let off the base before its first owner act, where her key can already be
revoked (`F5` below). Claimed for `Table.v5`. **(Run 5, after neon, W19)**
Neon (checked in Lean, `WeakExtra.lean`, `W19_F_RevokedKeyOnKeys`): only acts
on the fixed path were asked, so a judge taking person 1's new key signed
with her revoked key passed. Law 32: a revoked key "stops working in every
lane", for every act a signature is required of: on the fixed path where
signatures are on, the making of a lane born with them, and every act on a
person's keys, her first key apart (as `everyActOnTheFixedPathIsSigned` and
`anActOnHerKeysIsSigned` read them). -/
def aRevokedKeyStopsWorkingWithinTheDoorsLag : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (p k n : Nat) (d : Door), nextActAt Table.v5 b l a →
    (∀ m, n ≤ m → (p, k) ∉ (b.at m).keys) →
    b.length - 1 ≤ a.stamp.base + d.lag →
    n + d.lag ≤ b.length - 1 →
    a.sender.who = .person p → a.sender.key = some k →
    ((a.place = .fixed ∧ (signaturesAreOnAt l.state = true ∨
        (unmade l.state.started l.state.line = true ∧ ∃ os ∈ statesOf a, os.signatures = true))) ∨
      (onKeys a l.state.started = true ∧ ¬ isHerFirstKey l.state a)) →
    judge Table.v5 b l.state a ≠ .taken

/-- Laws 5, 7, 30, 32, 56, 60. "A key revoked in the base stops working in
every lane"; "revoking it stops sign-ins through it from that point on";
"whose agent an agent is is a fact of the base … apart from anything she lends
the agent". At a reached line of the base, the newest point of its record is
the policy of its line as it stands; the next act only adds a point, never
rewrites one (the count of points is law 7's, `pointsOnChange`, and is not
said here). In a reached state, the policy holds a key for a person exactly
while the line holds one that is started and not ended; a sign-in way
likewise; and that agent `n` is person `p`'s exactly while her record holds
such a fact, started and not ended (no lend enters it). So from the point of
the act that ends a key, a way or that fact, the base holds it no more;
`aRevokedKeyStopsWorkingWithinTheDoorsLag` and
`anActComesThroughALiveSignInWay` say what follows in a lane. Run 3's first
conjunct, of a placed and sound first state, gives way to `ReachedBase`.
Claimed for `Table.v5`. -/
def theBasesRecordIsItsLinesPolicy : Prop :=
  (∀ (b : BaseRecord) (l : Line), ReachedBase Table.v5 b l →
    b.getLast? = some (policyOf l.state)) ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act), ReachedBase Table.v5 b l →
    b <+: (baseStep Table.v5 (l, b) a).2) ∧
  (∀ (s : State) (p k : Nat), Reached Table.v5 s →
    ((p, k) ∈ (policyOf s).keys ↔
      ∃ it ∈ s.started, it.kind = .key ∧ it.holder = .person p ∧
        it.payload = .body (.num k) ∧ it.id ∉ s.ended)) ∧
  (∀ (s : State) (w : Nat), Reached Table.v5 s →
    (w ∈ (policyOf s).ways ↔
      ∃ it ∈ s.started, it.kind = .signInWay ∧ it.payload = .body (.num w) ∧
        it.id ∉ s.ended)) ∧
  (∀ (s : State) (n : AgentId) (p : Nat), Reached Table.v5 s →
    ((n, p) ∈ (policyOf s).agents ↔
      ∃ it ∈ s.started, it.kind = .agentOf ∧ it.holder = .agent n ∧
        it.place = .person p ∧ it.id ∉ s.ended))

/-- Laws 17, 22, 24, 25, 34, 56, 57, 60 (Q2; L27; L28; K259). "A fact sits at
`[lane part entity key]`"; "the base's policy and each person's keys are kinds
of their own and not parts". An act that is taken at a reached line starts
each thing where its kind sits: a row, a permission given, a release, a hold
on bytes, a rule, a limit, a setting and a narrowing on a part; an ownership,
an owner state, a lane's "open", a voice, a challenge and an "I am here" on
the fixed path; a piece of the base's policy and a hand of one in the policy;
a key, a right to make lanes and a vault entry in the record of the person who
holds it; whose agent an agent is, and the owners' leave for a new first key,
in a person's record. A lend of a right sits on a part, as every right does
(laws 29, 34, 56: "a right is on a part"), whatever it is lent from: a right
lent from an ownership, which sits on the fixed path, sits on the part. A lend
of anything else sits where what it is lent from sits (laws 24, 25, 57; K259):
a hand lent to her own agent in the policy, a right to make lanes lent in her
record. And a row sits in a cell. What sits in the policy or in a person's
record is started only in the base. **Run 4** (the cause map's row 25, "the
statement"): the lend's clauses are new; run 3's pending mark (whether the
lend of a hand is taken, and where it sits) is settled by laws 24, 57 and 60,
and dropped. **Second mend** (the break, checked in Lean:
`R4F.everyKindSitsWhereTheTableSays_false`, person 1's right on part 5 lent
from her ownership to agent ⟨1, 9⟩): "where its source sits" was said of every
lend, so it is now said only of a lend that carries no right; a lend of a
right is on a part. **After neon** (check-neon-3, break 14, checked in Lean:
`Neon3EF.everyKindSitsWhereTheTableSays_mutant`, a judge without stage 1's B13
takes owner 1's narrowing of person 4's give on part 5 in an act placed on
part 6): a narrowing was asked only to sit on some part; law 57 ("each is
judged at its own place") puts it where the permission it narrows sits. And
the owners' leave for a new first key sits in the record of the person it is
for, as a key does (law 56). **Run 5** (D8, laws 9, 55, 58): the pieces of
the base's policy now count the door's pace of making lanes and its
distances (`Kind.inThePolicy`, frozen), so both sit in the policy and are
started only in the base; the words stand. (D1, D2, sixth pass, law 23):
"started only in the base" is read from which line it is, `l.state.line =
.base`; run 4's text read it as `inBase` with the line not said, which is
false of the empty base, so it was false on the frozen core at the base's
first act, her first key in her record (checked in Lean, `F5` below). Claimed
for `Table.v5`. -/
def everyKindSitsWhereTheTableSays : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts,
      (((st.kind.onAPart = true ∧ st.kind ≠ .lent) ∨ st.kind = .narrowing ∨
          (st.kind = .lent ∧ ∃ r, st.payload = .body (.right r))) →
        ∃ n, a.place = .part n) ∧
      (st.kind = .lent → (∀ r, st.payload ≠ .body (.right r)) →
        ∃ it ∈ l.state.started, st.src = some it.id ∧ it.place = a.place) ∧
      (st.kind = .narrowing →
        ∃ it ∈ l.state.started, st.src = some it.id ∧ it.place = a.place) ∧
      (st.kind.onFixedPath = true → a.place = .fixed) ∧
      (st.kind.inThePolicy = true → a.place = .policy) ∧
      (st.kind.inAPersonsRecord = true → ∃ p, a.place = .person p ∧ st.holder = .person p) ∧
      (st.kind = .agentOf → ∃ p, a.place = .person p) ∧
      (st.kind = .keyLeave → ∃ p, a.place = .person p ∧ st.holder = .person p) ∧
      ((st.kind.inThePolicy = true ∨ st.kind.inAPersonsRecord = true ∨
          st.kind = .agentOf ∨ st.kind = .keyLeave) → l.state.line = .base) ∧
      (st.kind = .row → st.slot.isSome = true)

/-- A right on a part that an item carries (law 28): a permission given or
lent whose payload is a right. A lend of a hand is a hand of a piece
(`handOf`, law 22), and a lend of the right to make lanes carries no right on
a part. -/
def carriesARight (it : Item) : Bool :=
  (it.kind == .given || it.kind == .lent) &&
    (match it.payload with
     | .body (.right _) => true
     | _ => false)

/-- Laws 22, 28, 56. "… kinds of their own and not parts, so law 28 does not
reach them." No ownership and no permission gives a right on the fixed path,
on the base's policy or on a person's record: a right is on a part. The first
half is said of every item (law 56: "law 28 does not reach them" is said of
the kinds, not of a state). The second, of a reached line: an act in the
policy or in a person's record that is taken is taken with every permission
that carries a right taken away from what it stands on, so no right does
anything there. A hand, and a hand lent to her own agent, are not rights of
law 28 but pieces held by T (law 22), and stay. **Run 4** (the cause map's
row 30, "the statement"; K259): run 3 took away every `lent`, a lent hand
among them; its pending mark is settled by laws 22, 24 and 60, and dropped.
Claimed for every item, and for `Table.v5`. -/
def noRightReachesThePolicyOrAPersonsRecord : Prop :=
  (∀ (it : Item) (pl : Place), (rightOn it pl).isSome = true → ∃ n, pl = .part n) ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    (a.place = .policy ∨ ∃ q, a.place = .person q) →
    judge Table.v5 b l.state a = .taken →
    judge Table.v5 b l.state { a with standsOn := a.standsOn.filter (fun i =>
      !l.state.started.any (fun it => it.id == i && carriesARight it)) } = .taken)

/-- Law 56 (Q14). "Only a person adds a key for herself … Until stored rules
run, the code's default is: her first key by signing in, and any further key
signed by a key she already has. A person who holds no key may add a new
first key once the base's owners allow it, by T." A key that a taken act
starts at a reached line is the sender's own, in her own record, and either
the act is signed by a key the base holds for her, or the act starts one key
and she holds no live key and has never held one, or the act starts one key
and she holds no live key and the owners' leave, not yet used (`leaveFor`).
**After neon** (check-neon-3, break 3, checked in Lean:
`Neon3EF.onlyAPersonAddsAKeyForHerself_mutant`, a judge without stage 1's B2
takes person 4's unsigned act that starts two keys while she holds none): each
key was checked against the state before the act, so two first keys in one act
passed; law 56's "her first key" is one key, and a second is a further key,
signed. Claimed for `Table.v5`. -/
def onlyAPersonAddsAKeyForHerself : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts, st.kind = .key →
      ∃ p, st.holder = .person p ∧ a.sender.who = .person p ∧ a.place = .person p ∧
        ((∃ k, a.sender.key = some k ∧ (p, k) ∈ (policyFor b l.state a).keys) ∨
          ((a.starts.filter (fun x => x.kind == .key)).length = 1 ∧
            ((¬ ∃ it ∈ l.state.started, it.kind = .key ∧ it.holder = .person p) ∨
              ((¬ ∃ it ∈ l.state.started, it.kind = .key ∧ it.holder = .person p ∧
                  it.id ∉ l.state.ended) ∧
                leaveFor l.state.started l.state.ended p = true))))

/-- Law 60 (Q5; R1). "Whose agent an agent is is a fact of the base that only
that person sets, as only she adds a key for herself"; "An agent's id is made
like a lane's: one 16-byte hash of its person and a value she picks … the gate
checks the id against the person who records the fact, and a record under an
id not made from her is refused." A taken act at a reached line that starts
such a fact starts it in its sender's own record, of an agent whose id is made
from her; a taken act that ends one is sent by the person in whose record it
sits. **Run 4** (fifth pass): the agent's id `⟨p, v⟩`. That the fact is of
the base is `everyKindSitsWhereTheTableSays`; that an agent is one person's is
`anAgentIsOnePersonsAgent`. Claimed for `Table.v5`. -/
def onlyAPersonSaysWhoseAgentIsHers : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    (∀ st ∈ a.starts, st.kind = .agentOf →
      ∃ p v, a.sender.who = .person p ∧ a.place = .person p ∧ st.holder = .agent ⟨p, v⟩) ∧
    (∀ it ∈ l.state.started, it.id ∈ a.ends → it.kind = .agentOf →
      ∃ p, it.place = .person p ∧ a.sender.who = .person p)

/-- Laws 40, 43, 55, 60 (Q5, Q12; R1). "For an agent she is the person whose
agent it is" (law 43); "the person whose agent made it" (law 55); "So an agent
is one person's by its id … Nobody records another person's agent as hers"
(law 60, fifth pass). In a reached state the base's policy holds at most one
person for an agent, and she is the person its id is made from. Run 3 found
it false (two persons each kept agent 9); the core is mended where ids are
made (C1): a second person's record is refused. **Run 4**: run 3's hypotheses
(a sound state whose policy holds one person, and a history from it) give way
to `Reached`. Claimed for `Table.v5`. -/
def anAgentIsOnePersonsAgent : Prop :=
  ∀ (s : State) (n : AgentId) (p q : Nat), Reached Table.v5 s →
    (n, p) ∈ (policyOf s).agents → (n, q) ∈ (policyOf s).agents →
    p = q ∧ p = n.person

/-- Laws 24, 60 (Q5). "'One's own agent' (law 24) … read[s] that fact. Until
it is kept for an agent, a lend to that agent is a lend to someone else's
agent." A taken lend at a reached line to agent `n` by a party whom the base,
at the point it is judged at, does not hold `n` to be the agent of, lends a
right and stands on a source that she holds and that gives the right to give
on its part, as it stands now (after narrowing and the lends above it). The
fact is read, not the id: an agent whose id is made from her, with no fact
kept, is still someone else's (law 60: "the id alone makes nothing hers").
Claimed for `Table.v5`. -/
def aLendToAnAgentNotHersNeedsTheRightToGive : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (st : Start) (n : AgentId),
    nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken → st ∈ a.starts → st.kind = .lent →
    st.holder = .agent n →
    (∀ p, a.sender.who = .person p → (n, p) ∉ (policyFor b l.state a).agents) →
    ∃ r, st.payload = .body (.right r) ∧
      ∃ it ∈ l.state.started, st.src = some it.id ∧ it.id ∈ a.standsOn ∧
        it.holder = a.sender.who ∧
        ∃ g, rightNow l.state.started it a.place = some g ∧ g.give = true

/-- Laws 16, 23, 31, 56 at the sixth pass (3rd B, road (b); the cause map's
D1, "a new statement"). "Until the base's policy first holds a sign-in way,
her acts in the base carry a sign-in outcome that names the deploy in place
of a sign-in way (law 31). The gate takes that outcome only in the base, only
from the base's first owner, and only until its policy has ever held a
sign-in way: once one is added, the deploy's outcome is refused for good"
(law 23); "her first key by signing in (the base's first owner's at deploy,
law 23)" (law 56). An act whose sign-in outcome names the deploy
(`Sender.deploy`) and that is taken at a reached line is at the base; the
base's line has never started a sign-in way (an ended way stays among what it
started, so "ever held" is read there, not from the policy's live ways); and
either the base holds no key yet and the act is the first key of its sender,
a person (it ends nothing and starts one key, held by her, in her own
record), or its sender holds the first key the base started: the base's first
owner is the person whose first key the base took first ("whoever deploys
names the base's first owner, with her key"). What she may do with the
outcome (her seat, her voice, the first sign-in way) is the other statements'
and the judge's; this says only where and from whom it is taken. Claimed for
`Table.v5`.

False on the frozen core (breaker, checked in Lean): the history `hBefore`
then `rxRow` of `proofs/.lake/scratch/F_Identity/break5-thm.lean`
(`R5FBreakThm.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false`). After
the base's first acts (way 7 among them), person 1 makes lane 5, writes a row
there and lends write on part 5 to stored reaction 3; the reaction's row,
caused by hers and sent with `deploy := true`, is taken at lane 5. `Backed`'s
sign-in test lets a stored reaction through before it reads
`a.sender.deploy`. The words stay the law's; the prover proves `_false`. -/
def theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken → a.sender.deploy = true →
    l.state.line = .base ∧
    (∀ it ∈ l.state.started, it.kind ≠ .signInWay) ∧
    (((∀ it ∈ l.state.started, it.kind ≠ .key) ∧ a.ends = [] ∧
        ∃ p st, a.sender.who = .person p ∧ a.starts = [st] ∧ st.kind = .key ∧
          st.holder = .person p ∧ a.place = .person p) ∨
      (l.state.started.find? (fun it => it.kind == .key)).map (·.holder) = some a.sender.who)

end Machine.Laws
