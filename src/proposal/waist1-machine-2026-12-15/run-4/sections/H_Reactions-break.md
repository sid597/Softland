# H_Reactions: stage 3, break (fable)

Read: the four statements of `proofs/Machine/Laws/H_Reactions.lean` as the
file stands (aPersonIsNeverHeldBack, oneCountAppliesToEveryParty,
aChainOfLendsHasAMaximum, storedCodeWritesOnlyWhereItsCauseSat), the pairs'
first 140 lines (`LawsPairs/H_Reactions.lean`), laws 41 to 45
(`LAWS.md` 426-452), `Reached.lean`, `NextAct.lean`, and the frozen core
(`af839ec6`) in the windows the statements read (`caused`, `released`,
`Backed`, `startBacked`, `payloadOk`, `actRoot`, `countFor`, `refuser`,
`judge`, `Line.answer`, `Line.step`). `H_Reactions-mend.md` was read after
the views below were formed.

## Counts (rule 7)

| | Count | Checked in Lean | By hand |
|---|---|---|---|
| Read | 4 | | |
| Holds (no break found) | 2 | 0 | 2 |
| The statement is weak | 2 | 2 | 0 |
| The core is wrong | 0 | 0 | 0 |
| Settled by the map, `next-edition.md` or LawsCheck | 1 | 1 | |

Of the two checked: one is false at a line a history reaches (a theorem
`¬ statement`); one says nothing of an act its law speaks of (a lemma: the
statement is unchanged when the line's answer to that act is changed). Each
weak row also holds a second way that was worked by hand and is not counted.

What shows the checked claims: from `proofs/`,
`lake env lean .lake/scratch/H_Reactions/Break4.lean`, exit 0, no error
line, every `#guard` passing. The three `#print axioms` lines:

```
'Break4H.oneCount_false_agentOfNobody' depends on axioms: [propext, … native_decide …]
'Break4H.oneCount_false_startsLength' depends on axioms: [propext, … native_decide …]
'Break4H.storedG_mut' depends on axioms: [propext]
```

The two `¬ statement` theorems evaluate the machine by `native_decide` (the
reached whole, the verdict, the roots); the scratch is not kept. Each value
they lean on is also a `#guard` of the file. `decide` was not tried.

## The statements

| Statement | Verdict | The way | Mark | The smallest case |
|---|---|---|---|---|
| aPersonIsNeverHeldBack | holds | by hand | | `Table.causes` is read in three places (`Core.lean:1910`, `:1917`, `:2415`). With `a.cause = none` and a sender that is no stored reaction, `caused` is `true` (`:1574`), `:1910` falls to the sign-in way as with causes off, and `:2415` is not entered. Both answers are the same term. |
| oneCountAppliesToEveryParty | **weak** (off its law: `lawRoot` pins a root the law does not give) | false at a reached line | checked in Lean | Lane 5 of owner 1; she lends write on part 5 to agent ⟨4, 9⟩, of whom the base says nothing; the agent's row is taken. `lawRoot` = person 1; the core counts the row to the agent. Clause 3 fails. |
| aChainOfLendsHasAMaximum | holds | by hand | | The table gives `.lent` and `.release` the starter `.lend` (`Core.lean:2669-2672`; neither is a piece, so `codeStarter` leaves it). Each of `.lend`'s three branches (`:1803-1825`) asks `srcItem = some it`, an item the lane started and the sender holds, and `underMax it`: `chainLength started it.id + 1 ≤ min c n` (`lendMax`, `:1585`). `si` is the base's policy at the judging point, which `policyFor` reads (`blindAtOwnStamp` is off in both tables). |
| storedCodeWritesOnlyWhereItsCauseSat | **weak** (says less than laws 42 and 45: silent on a stored reaction's act with no cause) | a mutant of the line's answer under which it still holds | checked in Lean, with the limit said below | Reaction 7 on owner 1's lend writes into part 6 with no cause and no release. The core refuses it `.backed`; an answer that takes it leaves the statement as true as it was. |

### oneCountAppliesToEveryParty

`lawRoot` (`Laws/H_Reactions.lean:39-46`) gives, for "an agent of whom the
base says nothing", the top of the chain of the lend it writes under. Law 43
says the opposite of an agent: "the person whose agent it is (law 60), not
the person at the root of a lend it uses", and law 60: "Until it is kept for
an agent, a lend to that agent is a lend to someone else's agent." The map's
C12 (`cause-map.md` 626-661) names the fall-back to the lend's root as what
was wrong in edition 2, and edition 3's `actRoot` counts such an agent to
itself (`Core.lean:963-973`). So the statement kept the definition the map
turned, and is false on the frozen core. The section's own pairs hold the
disagreement on a `.v3` lane: `LawsPairs/H_Reactions.lean:71-74`,
`Laws.lawRoot … == .person 1` beside record roots `[.agent 9, .agent 9, …]`.

Not settled: LawsCheck lists this name false by C13 (a release not
counted), mended in edition 3; this falsity is by `lawRoot`, which no line
of the map or of `next-edition.md` names as the statement's.

Second way, by hand, not counted: for a run or a stored reaction `lawRoot`
takes the root of the lend its first counted start names; the core takes the
first right it stands on. On two lends from two persons the two differ
(`standsOn := [B's, A's]`, the row under A's). The map says section L leaves
that open and does not settle it (`cause-map.md` 659-661, 945-947), so the
statement pins a choice the law leaves open. Not run on a reached line.

**Settled, C13** (counted as settled, not as a break): the refuser holds
the limit against `v.count + a.starts.length` (`Core.lean:2102`), every
start, where the count and the statement count only the counted kinds. The
map leaves it: "The refuser's own `a.starts.length` is not a ledger row and
is left" (`cause-map.md` 686-687). So clause 2 is false at a reached line:
lane 5 of owner 1, limit 1 on part 5, nothing counted there; her upload (a
row and its hold) is refused `.limit` with `heldCount + k = 1`, not over 1
(`oneCount_false_startsLength`). `next-edition.md` has no line for it, and
this brief may not write there.

### storedCodeWritesOnlyWhereItsCauseSat

Law 42: "The core stamps the cause on each act it sends". Law 45: "Stored
code run by the core writes only into the part it read". The statement's
hypothesis is `a.cause = some c`, so it says nothing of a stored reaction's
act that carries no cause: an act that read no part. The core refuses such
an act by one line (`caused`, `Core.lean:1574`), and no statement of H
asks for it.

What is checked, and its limit: `storedG` is the statement with the line's
answer as a parameter (`storedG_core`: it is the statement, by `Iff.rfl`).
`mutAns` takes every stored reaction's act with no cause and answers every
other act as the core does. `storedG_mut`: if the statement holds, it holds
of `mutAns`. The mutant is of the answer to the next act only: the reached
lines stay the core's. A mutant of the whole core (`caused` giving `true` to
a stored reaction with no cause) was not built.

Known beside it: `onlyAReactionCarriesACause` (`Statements.lean:880`, one of
the older 75) says the missing half, of `Table.v3` and of every state. H's
header says nothing of `.v3` carries to `.v5`. If the older 75 are said of
`.v5`, that statement closes this and the mender may answer so.

Second way, by hand, not counted: the statement asks `r.see` of the
release's payload and see of its source "after every narrowing", but not
that the release itself still sees as its own narrowings leave it. The core
asks it (`released`, `Core.lean:1549`, B7). A core without that line
makes the statement true and lets a reaction write on a release its giver
narrowed to no see.

## The Lean of each checked break

`proofs/.lake/scratch/H_Reactions/Break4.lean` (whole file there).

```lean
import Machine.Laws.H_Reactions
namespace Break4H
open Machine Machine.Laws Machine.ReachedExamples

def seat1 : Id := seatOf (pers 1) 10
def ag49 : Party := .agent ⟨4, 9⟩
def lendId : Id := ⟨.picked (.person 1) 0 30, 0⟩
def lendAg : Act :=
  { id := .picked (.person 1) 0 30, sender := pers 1, place := .part 5,
    starts := [{ id := lendId, kind := .lent, holder := ag49,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some seat1,
                 hangs := true }],
    standsOn := [seat1] }
def agRow : Act := wr ag9 40 lendId
def hist : List Arrival := [.lane 5 (mk (pers 1) 10 1), .lane 5 lendAg]
def w0 : Whole := Whole.run Table.v5 (Whole.begin d1 [5]) hist
def b0 : BaseRecord := w0.base.2
def l0 : Line := (w0.lanes.line 5).getD ⟨{}, []⟩

#guard l0.record.map (·.verdict) == [.taken, .taken]
#guard l0.answer Table.v5 b0 agRow == .judged .taken
#guard lawRoot agRow l0.state.started (b0.at (judgingPoint Table.v5 l0.state agRow).base).agents
  == .person 1
#guard ((l0.step Table.v5 b0 agRow).state.started.drop l0.state.started.length).map (·.root)
  == [ag49]

theorem reached0 : nextActAt Table.v5 b0 l0 agRow := by
  unfold nextActAt
  exact Or.inr ⟨⟨w0, 5, ⟨d1, [5], hist, d1_ok, by native_decide, rfl⟩, rfl, by native_decide⟩,
    by native_decide⟩

theorem oneCount_false_agentOfNobody : ¬ oneCountAppliesToEveryParty := by
  intro h
  have h1 := (h b0 l0 agRow reached0).1 (by native_decide)
  exact absurd h1.2 (by native_decide)

-- settled, C13: the refuser's own `a.starts.length`
def limit1 : Act :=
  { id := .picked (.person 1) 0 20, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨.picked (.person 1) 0 20, 0⟩, kind := .limit, holder := .person 1,
                 payload := .body (.num 1), slot := some (0, 0) }],
    standsOn := [seat1] }
def upId : ActId := .picked (.person 1) 0 50
def upO : Act :=
  { id := upId, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨upId, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1) (some 77)), slot := some (1, 1),
                 src := some seat1 },
               { id := ⟨upId, 1⟩, kind := .hold, holder := .person 1, payload := .body .none,
                 src := some ⟨upId, 0⟩ }],
    standsOn := [seat1] }
def histC : List Arrival := [.lane 5 (mk (pers 1) 10 1), .lane 5 limit1]
def wC : Whole := Whole.run Table.v5 (Whole.begin d1 [5]) histC
def bC : BaseRecord := wC.base.2
def lC : Line := (wC.lanes.line 5).getD ⟨{}, []⟩
-- #eval: lC.answer Table.v5 bC upO = judged (refused limit); heldCount … = 0

theorem oneCount_false_startsLength : ¬ oneCountAppliesToEveryParty := by
  intro h
  obtain ⟨n, hn, hlt⟩ := (h bC lC upO reachedC).2 (by native_decide)
  have h1 : (some n : Option Nat) = some 1 := hn.symm.trans (by native_decide)
  cases h1
  exact absurd hlt (by native_decide)

-- storedCodeWritesOnlyWhereItsCauseSat: silent on an act with no cause
def storedG (ans : BaseRecord → Line → Act → Answer) : Prop :=
  -- the statement's text, with `ans b l a` for `l.answer Table.v5 b a`
  …
theorem storedG_core :
    storedG (fun b l a => l.answer Table.v5 b a) ↔ storedCodeWritesOnlyWhereItsCauseSat :=
  Iff.rfl
def mutAns (b : BaseRecord) (l : Line) (a : Act) : Answer :=
  if a.cause.isNone && a.sender.who.isReaction then .judged .taken else l.answer Table.v5 b a
theorem storedG_mut : storedCodeWritesOnlyWhereItsCauseSat → storedG mutAns := by
  intro h b l a c hn hc ht
  have he : mutAns b l a = l.answer Table.v5 b a := by simp [mutAns, hc]
  exact h b l a c hn hc (he ▸ ht)

-- at a reached line (reachedR): owner 1 lends reaction 7 see and write on
-- part 6; the reaction's row into part 6, no cause, no release
#guard lR.answer Table.v5 bR uncaused == .judged (.refused .backed)
#guard mutAns bR lR uncaused == .judged .taken
end Break4H
```
