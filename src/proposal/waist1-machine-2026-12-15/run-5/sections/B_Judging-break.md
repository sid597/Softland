# B_Judging, stage 3 break (run 5, on `Frozen: 28c5f962`)

Statements read (6, those whose text changed in this run):
`theBaseJudgesAnActByItsNewestPolicy`, `anActComesThroughALiveSignInWay`,
`aTakenWriteIsWithinTheLimitInForce`, `aGlobalRuleLooksOnlyAtTheAct`,
`anIdIsMadeForItsLane`, `aVerdictReadsHerStandingOnlyFromTheIdsItNames`.

## Counts (rule 7)

- Holds: 5 (each worked by hand; none is a Lean proof).
- **The statement is weak: 2**, both of
  `aVerdictReadsHerStandingOnlyFromTheIdsItNames`: 1 checked in Lean, 1 worked
  by hand.
- **The core is wrong: 0** (0 checked in Lean, 0 by hand).
- Settled by the map, `next-edition.md` or LawsCheck's list: 0. (Not breaks,
  and not counted: run 4's K338 history is closed by D13 and the try's
  unseated-ownership history by the mend's carve-out, as
  `R5/sections/B_Judging-mend.md` says; the doc comment of `ReachedBase` that
  still says `b.length` is `next-edition.md`'s "pages … D10" line.)

Judge: `lake env lean .lake/scratch/B_Judging/r5break.lean` from `proofs/`,
no error, output quoted below. No `lake build` was run. No file of the
machine was changed.

## One row per statement

| Statement | Verdict | The way | Mark | The smallest case |
|---|---|---|---|---|
| theBaseJudgesAnActByItsNewestPolicy | holds | Both sides step the same act (`baseStep` writes the stamp `b.length - 1`, as `atBasePoint` does); they differ only in `base.at now.base`. `now.base ≥ b.length - 1`, so the left reads `b`'s last point and the right `policyOf l.state`; the two are equal by `baseStep`'s rule (a point is added exactly when a taken act changed `policyOf` or sat in the policy or a person's record). Not weak: a core that judged by the door's older stamp (`baseAtOwnPosition` off) or by `b.at 0` makes the two sides differ. | by hand (`Core.lean` 2443, 2490-2500, 2762-2775) | none |
| anActComesThroughALiveSignInWay | holds | `Backed` (`Core.lean` 2083-2091): a reaction, or `deploy` with `deployOpen` (line is the base, no sign-in way ever started) and (`firstOwner` none and `firstKey`, or `firstOwner = sender`), or the way in `si.ways`; `si` is read at the judging point (`signInAtJudging` on) and `policyFor`'s `judgingPoint .v3` is `Table.v5`'s (`blindAtOwnStamp` off in both). In a reached base `firstOwner` is none only while nothing is started (the first taken act can only be a first key), and an unsigned first key is one start (`payloadOk`, 2035). `:system`: `Backed` asks no ends and only door kinds, and only `.vault` is started by `.door` in the table. Law 23's three "only" (the base, the first owner, until a way was ever held) are each a conjunct. | by hand; seven `#eval` probes below (all refused but the first key) | none |
| aTakenWriteIsWithinTheLimitInForce | holds | The refuser (`Core.lean` 2284-2291) refuses `.limit` when `limitInForce v.limit pol.cap < v.count + counted starts` at level 2 or more; row is level 3 and given, lent, release level 2, and no act in a part is brought to level 0 (`levelAt` needs an owner act). `writesCountedTo` filters as `countFor` does with `countHeld` on (D11), and its root from the record equals the kept `it.root`: same policy point (`j.point`, a point that existed, D10), same agents, and `rootOfLend` equals `rootHolder` where a chain's top is a person's item. `own` is the refuser's term. Not weak on the cap: a core that ignored the cap or read it at another point breaks it. | by hand | none |
| aGlobalRuleLooksOnlyAtTheAct | holds | First half: `placed` (a global rule sits in the policy), `startBacked`'s `baseOnly` with `inBase … ln` (false at a line that says it is a lane), `payloadOk` 1799 (`globalByAct` on: `r.actOnly`). Second half: `judge` gives `.refused .rule` only from `refuser`'s last branch, which asks a row start. `l.state.line = .base` is true of every reached base (`Whole.empty`, and `State.take` keeps `line`). | by hand | none |
| anIdIsMadeForItsLane | holds | `Line.answer` (`Core.lean` 2676-2684): an id the line does not hold is judged only if its lane is the line's own number, the base's being `code.baseLane`; an id it holds is answered, not judged. Not for nothing: the conclusion comes from the core's gate, and a core without D2's test breaks it. `baseLane` is sitting 3's default. | by hand | none |
| aVerdictReadsHerStandingOnlyFromTheIdsItNames | **the statement is weak** (off its law: false on the frozen core for a reason that is not her standing) | The added item may sit anywhere. `firstSeat` (`Core.lean:1900`, D1) asks `!started.any (fun it => it.place == .fixed)`, "a line with nothing on its fixed path". A give of hers placed on the fixed path, which no reached state holds, turns the base's first seat act from `.taken` to `.refused .backed`. The same give placed on a part changes nothing. | **checked in Lean**: `aVerdictReadsHerStandingOnlyFromTheIdsItNames_false_r5`, axioms `[propext]` | The base after `firstKey1`; the act `seated1` stamped at point 1; `it` a `.given` held by person 1, `place := .fixed`, fresh id, `root := .system` |
| (the same) | **the statement is weak** (says less than its law) | The mend's carve-out, `it.kind = .ownership → a.place ≠ .fixed`, leaves out every act on the fixed path, where the try's break is only of an owner act (`seatsAccount` is asked only of a start of an owner state, `payloadOk` 1820). Steps: (1) take a core whose `.oneOwner` test on the fixed path reads `started.any (ownership ∧ holder = sender ∧ not ended)` in place of `ownsNow`; law 59 forbids it (a challenge or an "I am here" would pass without naming her ownership). (2) For `a.place ≠ .fixed` that core is the frozen one. (3) For `a.place = .fixed` an added ownership is left out by the carve-out, and an added give, lend, release or hand is not an ownership, so the new test does not see it. So the statement is as true of that core as of the frozen one. A narrower carve-out (the act starts no owner state) would catch it. | worked by hand; one `#eval` beside it (her voice act on the fixed path is `.taken` with and without an unseated ownership) | none (no mutant built) |

## What the mender is given (checked only)

`B_Judging.aVerdictReadsHerStandingOnlyFromTheIdsItNames: weak`. The added
item needs to sit where a reached state could hold it. The leanest hypothesis
that closes this history: an item that is not an ownership does not sit on
the fixed path (`it.kind ≠ .ownership → it.place ≠ .fixed`), or the table's
own word, `(Table.v5.entry it.kind).sits.admits it.place = true`. I read
every reader of `started` on the judge's path for another one that an added
ownership, give, lend, release or hand could move, and found none after that
hypothesis: `find`, `stood`, `chainLive`, `ancestors` and `namesSee` go by
named ids; `slotItems`, `ownerState`, `unmade`, `openOf`, `deployOpen`,
`leaveFor`, `holdsKey`, `viewOf`'s rows, limit and rules read other kinds;
`countFor` reads the root, which the statement excludes; `seatsAccount` is
the carve-out's; `maySee` and `seesItem` are no longer on the judge's path
(`blindAtOwnStamp` off, D13). That reading is by hand, not a proof.

## The Lean of the checked break

File: `proofs/.lake/scratch/B_Judging/r5break.lean` (whole file there; the
break is this part).

```lean
import Machine.Laws.B_Judging
import Machine.Reached

namespace Machine.R5BreakB
open Machine Machine.Laws Machine.ReachedExamples

def hK : List Arrival := [.base firstKey1]
def wK : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) hK
def lK : Line := wK.base.1
def bK : BaseRecord := wK.base.2

/-- her seat and the base's first owner state, stamped at the newest point -/
def seatAct : Act := { seated1 with stamp := { base := 1 } }

/-- a give held by person 1, on the fixed path, that no act of the line made -/
def extra : Item :=
  { id := ⟨.picked (.person 9) 0 999, 0⟩, kind := .given, holder := .person 1,
    payload := .body (.right ⟨5, true, false, false⟩), place := .fixed, root := .system }

/-- the same give where a give sits, on a part -/
def extraPart : Item := { extra with place := .part 5 }

#eval lK.verdicts
#eval bK.length
#eval judge .v5 bK lK.state seatAct
#eval judge .v5 bK { lK.state with started := lK.state.started ++ [extra] } seatAct
#eval judge .v5 bK { lK.state with started := lK.state.started ++ [extraPart] } seatAct

theorem nextAtBase : nextActAt Table.v5 bK lK seatAct :=
  Or.inl ⟨⟨wK, ⟨[5], hK, by decide +kernel, rfl⟩, rfl⟩, fun _ => by decide +kernel⟩

theorem aVerdictReadsHerStandingOnlyFromTheIdsItNames_false_r5 :
    ¬ Machine.Laws.aVerdictReadsHerStandingOnlyFromTheIdsItNames := by
  intro h
  have := h bK lK seatAct extra nextAtBase (by decide +kernel) (Or.inr (Or.inl rfl))
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  revert this
  decide +kernel

end Machine.R5BreakB

#print axioms Machine.R5BreakB.aVerdictReadsHerStandingOnlyFromTheIdsItNames_false_r5
```

Output of the run, in the file's order (no error line):

```
[Machine.Verdict.taken]                         -- the first key
2                                               -- the base's record
Machine.Verdict.taken                           -- the seat act
Machine.Verdict.refused (Machine.Why.backed)    -- with the give on the fixed path
Machine.Verdict.taken                           -- with the give on part 5
[Machine.Verdict.taken, Machine.Verdict.taken]  -- probe: first key, seat
Machine.Verdict.taken                           -- her voice act
Machine.Verdict.taken                           -- her voice act, one unseated ownership added
Machine.Verdict.taken                           -- empty base: firstKey1
Machine.Verdict.refused (Machine.Why.backed)    -- empty base: an empty act with the deploy's outcome
Machine.Verdict.refused (Machine.Why.backed)    -- empty base: :system's vault entry with the deploy's outcome
Machine.Verdict.refused (Machine.Why.backed)    -- empty base: two keys in the first act
Machine.Verdict.refused (Machine.Why.backed)    -- empty base: a first key held by another person
Machine.Verdict.refused (Machine.Why.backed)    -- after the first key: :system with the deploy's outcome
Machine.Verdict.refused (Machine.Why.backed)    -- after the first key: person 2's key with the deploy's outcome
'Machine.R5BreakB.aVerdictReadsHerStandingOnlyFromTheIdsItNames_false_r5' depends on axioms: [propext]
```

The reached base and each hypothesis are shown by `decide +kernel` on a
history of one act; nothing died by evaluation (the run returned in under a
second).

## The cut of 16 December

No "core wrong" in this section, so no row. For the weak statement: the
state that breaks it is not one the machine reaches (a give on the fixed
path), so no person and her agents reach it, and no act is wrongly taken and
no stored form touched.

## Recorded (rule 7)

Fable, B_Judging: weak 2 (1 checked in Lean, 1 by hand); core wrong 0
(0 checked in Lean, 0 by hand); settled by the map 0. No line appended to
`next-edition.md`: nothing found is the core's.
