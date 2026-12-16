import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct

namespace Machine.Laws

/-! ## H. Reactions (laws 41 to 45)

Run 4 (rule 4, K262): every statement is said of reached lines
(`Machine/Reached.lean`) and of the next act at one (`nextActAt`,
`Machine/NextAct.lean`), unless its comment names the words of its law that
speak of every state. Every statement is said of `Table.v5`, the table of the
fifth pass (`.v5` is not a restriction of `.v3`, so nothing of `.v3` carries);
law 44's ceiling is a parameter over `Table.v5`. -/

/-- Laws 42, 45. "A person is never held back by this." An act that carries no
cause and is not a stored reaction's gets, from the line, the answer it would
get if no cause were ever checked: no release is asked of a person, an agent
or a run. Said of every line (rule 4): "never" in "a person is never held
back" is said of every state the act may meet, and the answer compares one
table with itself, the check of causes off. Claimed for `Table.v5`. -/
def aPersonIsNeverHeldBack : Prop :=
  ∀ (base : BaseRecord) (l : Line) (a : Act),
    a.cause = none → a.sender.who.isReaction = false →
    l.answer Table.v5 base a = l.answer { Table.v5 with causes := false } base a

/-- The kinds a lane limit counts (laws 19, 43): ordinary writes into a part,
and the giving of permissions, given or lent, a release among them (a release
is lent, law 45). -/
def countedKind (k : Kind) : Bool :=
  k == .row || k == .given || k == .lent || k == .release

/-- The persons an act may be counted to, in law 43's words: a person herself;
an agent, the person whose agent the base says it is (law 60), and an agent of
whom the base says nothing is counted to itself ("until it is kept for an
agent, a lend to that agent is a lend to someone else's agent", law 60; not
the person at the root of a lend it uses, law 43); a run or a stored reaction,
the person at the root of a lend it stands on and holds. Which lend, when it
stands on several, law 43 leaves to section L ("finer counts stay open"), so
each is offered and none is pinned. Run 4's second mend: run 3's `lawRoot`
took the lend's root for an agent of whom the base says nothing (the break of
stage 3, checked in Lean). Run 5, stage 4, after neon (W20, checked in Lean:
an answer that counted a stored reaction's write into part 5 to person 4, by a
lend of hers on part 6 the act also stood on, passed the statement, so owner
1's limit was passed and person 4's drained): "its lend" is a lend the act
writes under, so what is offered is a lend that sits on the act's place, or a
release (law 45: a release lets it write into another part); a lend on
another part is not its lend, and law 44 has no shared pool. Only when it
stands on none of those is everything it stands on offered. -/
def lawRoots (a : Act) (started : List Item) (agents : List (AgentId × Nat)) : List Party :=
  match a.sender.who with
  | .person p => [.person p]
  | .agent n =>
    (match agents.find? (·.1 == n) with
     | some (_, p) => [.person p]
     | none => [.agent n])
  | w =>
    let its := (stood a started).filter (fun it => it.place == a.place || it.kind == .release)
    (match (if its.isEmpty then stood a started else its) with
     | [] => [w]
     | xs => xs.map (fun it => (rootHolder started (started.length + 1) it.id).getD w))

/-- What of an item a lane limit still counts (law 51: "the code holds no
lifetime total for a lane"): a row while its cell keeps it (law 39: a write
with `:replaces` supersedes every earlier row of its cell; without it both
writes are kept, so another's write into the cell does not drop hers), and
any other counted thing while it stands (not ended, laws 25 to 28). -/
def stillCounted (s : State) (it : Item) : Bool :=
  if it.kind == .row then
    (liveRows (slotItems s.started .row it.place it.slot)).any (·.id == it.id)
  else stands s.started s.ended it.id

/-- What the line holds counted to `root` in the place `pl`, of what still
counts (law 51). Run 5 (edition 4, D11): run 4's count took every item ever
started, a lifetime total, so the statement asked a limit to hold against
permissions already ended (the try of K340, checked in Lean,
`proofs/.lake/scratch/try5/oneCountAppliesToEveryParty.lean`). -/
def heldCount (s : State) (pl : Place) (root : Party) : Nat :=
  (s.started.filter (fun it => it.place == pl && countedKind it.kind && it.root == root &&
    stillCounted s it)).length

/-- Laws 43, 44 (**pending section L**: "finer counts stay open", law 43, and
"the mechanisms for laws 43 and 44", `LAWS.md` 577). "One count applies to
every party … What a person's agents, runs and stored reactions do counts
against her … per part. For an agent she is the person whose agent it is
(law 60) …; for a run or a stored reaction, the person at the root of its
lend"; "no shared pool exists that one party can drain for the others".

For the next act at a reached line, there is a root among `lawRoots` at the
act's judging point (one, unless a run or a stored reaction stands on several
lends) such that:
1. an act the line takes in a part (a limit is per part, law 19) that starts
   a counted thing has the count held to its root in that part, with what it
   starts, within the limit in force;
2. an act the line refuses by the limit has that count, with what it starts,
   over the limit in force: what is counted to another root never refuses it
   (law 44's "no shared pool");
3. what a taken act starts of the counted kinds is counted to that root.

Proved false at the end of run 3 (C13 of `R4/cause-map.md`: the core's
counts, mended in edition 3) and at the end of run 4 (K340: the refuser added
every start; the core's, D11 of `R5/cause-map.md`). Run 5: the words are kept;
the count it reads (`heldCount`) is said again of what still counts, law 51,
since D11 turns the core's count to what stands and the old `heldCount` held
a lifetime total (checked in Lean by the try of K340). Run 5, stage 4,
after neon (W20): `lawRoots` offers only the lends the act writes under (see
there); false on the frozen core (neon, checked in Lean,
`proofs/.lake/scratch/neon-4/WeakExtra.lean`, `rxWriteP4First`): `actRoot`
reads the head of what a stored reaction stands on, whatever its part, so the
reaction's write into part 5 is counted to person 4 by her lend on part 6, and
taken while owner 1, whose lend it writes under, holds 3 under a limit of 1.
Claimed for `Table.v5`. -/
def oneCountAppliesToEveryParty : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    let agents := (b.at (judgingPoint Table.v5 l.state a).base).agents
    ∃ root ∈ lawRoots a l.state.started agents,
    let k := (a.starts.filter (fun st => countedKind st.kind)).length
    let inForce := limitInForce (viewOf Table.v5 l.state a agents).limit
      (policyFor b l.state a).cap
    (l.answer Table.v5 b a = .judged .taken →
      (∀ n, a.place.isPart = true → 0 < k → inForce = some n →
        heldCount l.state a.place root + k ≤ n) ∧
      ((l.step Table.v5 b a).state.started.drop l.state.started.length).all
        (fun it => !countedKind it.kind || it.root == root) = true) ∧
    (l.answer Table.v5 b a = .judged (.refused .limit) →
      ∃ n, inForce = some n ∧ n < heldCount l.state a.place root + k)

/-- The table of the fifth pass with the code's ceiling on a chain of lends
set to `c` (law 44). -/
def v5WithMaxChain (c : Nat) : Table := { Table.v5 with maxChain := some c }

/-- Law 44. "A chain of lends has a maximum length too: its number is data in
the base's policy, under a ceiling in the code." Whatever the ceiling is, the
next act at a reached line that is taken and lends a right, a release among
them, or a piece (a hand lent to one's own agent), makes a chain of lends no
longer than the ceiling, and no longer than the number in the base's policy at
the point the act is judged at, where the policy holds one. Run 3's pending
mark is dropped: law 44 says where the number is and what bounds it; only
"the mechanisms" stay in section L, and the statement asks none.

Proved false at the end of run 3 (C2 of `R4/cause-map.md`: a lend of a piece
held against nothing, mended in edition 3); the words are kept. Claimed for
`Table.v5` with every ceiling. -/
def aChainOfLendsHasAMaximum : Prop :=
  ∀ (c : Nat) (b : BaseRecord) (l : Line) (a : Act), nextActAt (v5WithMaxChain c) b l a →
    judge (v5WithMaxChain c) b l.state a = .taken →
    ∀ st ∈ a.starts, (st.kind = .lent ∨ st.kind = .release) →
      ∃ it ∈ l.state.started, st.src = some it.id ∧
        chainLength l.state.started it.id + 1 ≤ c ∧
        ∀ n, (policyFor b l.state a).maxLends = some n → chainLength l.state.started it.id + 1 ≤ n

/-- Laws 42, 45 (fourth pass, Q7, forced). "Stored code run by the core writes
only into the part it read, and only inside its lane. Writing to another part
… needs a release from a person who may see the source; a write into another
lane goes as an intent … The release is lent, and ends when the see it was
lent from ends."

The next act at a reached line that has a cause and that the line takes is a
stored reaction's; its cause sat in this lane (a cause in another lane is
never taken: such a write goes as an intent, law 15); and the act sits in the
place of its cause, or its sender stands on a release that she holds, that is
live, that hangs (is lent), that a person gave who may see that part now, that
is from a see on it, and whose source right still gives see on it after every
narrowing (law 45: the release "ends when the see it was lent from ends"). The
line holds the cause, taken, in that part. Run 3 asked the state the line
began in to hold only releases that hang and that a person gave; a reached
line holds no other, since a release is started only by a taken act
(`payloadOk`), so the hypothesis is gone.

And a stored reaction's act that the line takes carries a cause (law 42: "the
core stamps the cause on each act it sends"; law 45: stored code writes only
into the part it read, and an act with no cause read none), and the release it
stands on still sees as its own narrowings leave it (laws 25, 26). Run 4's
second mend: both were missing (the break of stage 3, checked in Lean: an
answer taking a stored reaction's act with no cause left the statement true).
After neon (break 5, checked in Lean: `answerM_H_B7`, an answer that reads
the release's narrowed `see` alone takes a reaction's write into part 6 on a
release narrowed to one exact act of part 5): the release and its source
right must see the part whole (`seesPart`, laws 26, 35; B7), as the core's
`released` asks; a see of one exact act releases nothing of the part.

The core holds no record of what a reaction read: the part of its cause is
the part it read. Proved false at the end of run 3 (C10 of `R4/cause-map.md`:
`released` read the release's payload only, mended in edition 3); the words
are kept. Claimed for `Table.v5`. -/
def storedCodeWritesOnlyWhereItsCauseSat : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    l.answer Table.v5 b a = .judged .taken →
    (a.sender.who.isReaction = true → a.cause.isSome = true) ∧
    ∀ c : Cause, a.cause = some c →
    a.sender.who.isReaction = true ∧
    ∃ pl, c.place = some pl ∧
      (∃ j, l.held c.act = some j ∧ j.verdict = .taken ∧ j.act.place = pl) ∧
      (a.place = pl ∨
        ∃ it ∈ l.state.started, it.id ∈ a.standsOn ∧ it.holder = a.sender.who ∧
          it.kind = .release ∧ it.hangs = true ∧
          stands l.state.started l.state.ended it.id = true ∧
          (∃ p, it.giver = some (.person p) ∧ maySee l.state (.person p) pl = true) ∧
          (∃ j x r', it.src = some j ∧ find l.state.started j = some x ∧
            rightNow l.state.started x pl = some r' ∧ seesPart r' = true) ∧
          ∃ r : Right, it.payload = .body (.right r) ∧ r.see = true ∧ pl = .part r.part ∧
            seesPart (narrowedTo l.state.started it r) = true)

end Machine.Laws
