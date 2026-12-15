# B_Judging: stage 3, break

Statements read (11, all changed in this run): theBaseJudgesAnActByItsNewestPolicy,
anActComesThroughALiveSignInWay, aTakenRowMeetsEveryRule,
aTakenWriteIsWithinTheLimitInForce, aGlobalRuleLooksOnlyAtTheAct,
anIdComesFromItsSenderAndItsCause, nobodyElseUsesHerIds, anIdIsMadeForItsLane,
aBasePointCountsTheActsThatChangeThePolicy, anActStandsOnlyOnRightsSheHolds,
aVerdictReadsHerStandingOnlyFromTheIdsItNames.

| Count (rule 7) | All | Checked in Lean | Worked by hand |
|---|---|---|---|
| Holds | 8 | | |
| The statement is weak | 2 | 1 | 1 |
| The core is wrong | 1 | 1 | 0 |
| Settled by the map or `next-edition.md` (not counted) | 3 | | |

Judge: `lake env lean .lake/scratch/B_Judging/r4break.lean` from `proofs/`: no
error; both theorems "depends on axioms: [propext]". The values were first read
with `.lake/scratch/B_Judging/r4break-probe.lean` (`#eval` only). No
`lake build` was run. The built `Machine.Laws.B_Judging` and
`Machine.LawsPairs.B_Judging` (21:27) are what both files import.

Only the two rows marked "checked in Lean" go back to the mender.

## One row per statement

| Statement | Verdict | The way | Mark | Smallest case |
|---|---|---|---|---|
| theBaseJudgesAnActByItsNewestPolicy | holds | by hand | | `baseStep` stamps the act at `b.length`; `judge` and `Line.step` read the record only through `b.at n` with `n ≥ b.length`, which is `b`'s last point; `theBaseStaysPlacedAndSound` (`Reached.lean`, stated, its proof is the contract's) gives that point as `policyOf l.state`. A core that judged at the door's stamp breaks it once two points differ. |
| anActComesThroughALiveSignInWay | holds | probes, by hand | | `:system`'s vault act through way 99 is `.refused .backed`, through way 7 taken; `:system`'s key and `:system`'s rows in lane 5 are refused (probe file, "the door's own act"). `signInAtJudging` is on, so the ways are those of `policyFor`. |
| aTakenRowMeetsEveryRule | holds | by hand | | It reads `State.rowsFor` (every see she holds), which is off the judge (`viewOf` gives rows by a see the act names; C's line of `next-edition.md`). Here that does not break: a named see that sees the part stands (`liveWith`), so judge-rows `some` gives `rowsFor` `some`, the same rows; with judge-rows `none` a taken row means no rule of the part reads it (`Rule.objects` on `none` is `Rule.reads`), and a rule that does not read says the same on any rows (`Rule.says`, the four cases). |
| aTakenWriteIsWithinTheLimitInForce | **weak** (off law 43) | **checked in Lean** | new; not C13 | Limit 1 on part 5; person 1 lends her right there to agent ⟨4, 9⟩, kept for nobody; the agent's first row is taken; the statement counts it to person 1: 1 + 1 > 1. Below, 1. |
| aGlobalRuleLooksOnlyAtTheAct | holds | by hand, pairs | | Second conjunct: `refuser` gives `.rule` only under `a.starts.any (·.kind == .row)`. First: the pairs' guards (a global rule in a lane, and `rowsAtMost` in the base, refused). |
| anIdComesFromItsSenderAndItsCause | holds | probe, by hand | | A person's act with a cause and a caused id is `.refused .backed` (`caused`, read by `Backed` under `t.causes`); `idOk` gives the sender's half; `State.take` keeps `idsOf a`'s starts. The second part reads `madeStarts` alone and would catch a gate that made ids from a stamp. |
| nobodyElseUsesHerIds | holds | by hand | note | `Line.held` asks `idOk` of the kept act and `Line.answer` of the new one, so both carry their sender in the id. Note, not counted: the statement says nothing where the core never answers `.again` or `.used` (a table with `idsOnce` off passes it); "the same act arriving again … is answered and not judged again" is then carried only by A's `aResendChangesNothing` (named for law 54 in `3-sections.md`; A was not read here). |
| anIdIsMadeForItsLane | holds, as far as it says | by hand | settled: C1, B mend's line of `next-edition.md` | `Line.laneOf` is the lane of the first taken picked id, and `Line.answer` refuses another. "This lane" cannot be said: lane 5's acts are taken under ids picked for lane 0. |
| aBasePointCountsTheActsThatChangeThePolicy | holds | by hand | | The statement's `changes` is `baseStep`'s own test with `pointsOnChange` on; a refused or answered act leaves the state. It still catches a core that adds a point for every taken act, or none for a lend of a right to make lanes on a part. |
| anActStandsOnlyOnRightsSheHolds | **weak** (says less than law 59) | by hand | not sent back | Both conjuncts follow from `liveWith`'s test of `standsOn`. The second says "a right" (`isHeldRight`) where law 59 says "an item that is not hers": a core that answered `.backed` to an act standing on another's limit, lane item or key would pass it. The frozen core does not: person 4 standing on person 1's limit or lane item is `.refused .live`, as for an id not there (probe file, last `#eval`); on the owner state `.backed`, which law 59 lets an act name. Whether U's statement of the one refusal carries this was not read. |
| aVerdictReadsHerStandingOnlyFromTheIdsItNames | **the core is wrong** (law 59) | **checked in Lean** | new; beside C5, not C4, not L1 | Person 4 holds write of part 5 and names it; she ends person 1's row: `.refused .live`. One more right of hers the act does not name, a see of part 5: `.refused .backed`. Below, 2. |

## Settled, not counted

1. **C1, the lane's own number** (`next-edition.md`, "B_Judging mend · stage 3 ·
   law 54"): `anIdIsMadeForItsLane` says "one lane per line", not "this lane".
2. **K270 / C13, the lifetime count** (`next-edition.md`, "S_DualSilence+J_Limits
   mend · stage 3 · laws 50, 51"): `writesCountedTo` counts an ended write, as
   `countFor` does with `countHeld` off; the statement's own pending mark says so.
3. **L1, `seatsAccount`** (`next-edition.md`, "law 59 against law 17"): neon's
   second negation of `aVerdictReadsHerStandingOnlyFromTheIdsItNames`, at an
   unreached state. Named from the list; not run again here.

The `rowsFor` line of `next-edition.md` (C's) is no break in B: row 3 above.

## The checked breaks

File: `proofs/.lake/scratch/B_Judging/r4break.lean` (whole; fixtures are the
pairs' `Machine.LawsPairs.B4`: `Table.v5`, deploy `bD`, lane 5 made by person 1,
`S` her ownership, `full` every right on part 5).

### 1. aTakenWriteIsWithinTheLimitInForce: the statement is weak

Law 43: "For an agent she is the person whose agent it is (law 60), not the
person at the root of a lend it uses; for a run or a stored reaction, the person
at the root of its lend." The statement's `countedTo` (`Laws/B_Judging.lean`,
the `.agent n` arm, `none => byLend`) counts an agent the base keeps for nobody
to the person at the root of its lend: edition 2's reading, which the map's C12
took out of `actRoot` ("an agent: the person the base keeps it for, else the
agent itself"). So the statement is off its law and false on the frozen core.
The mend is the statement's: that arm gives the agent itself. The model has one
party for an agent and a run; if a run is to keep "the root of its lend", the
model has to tell the two apart first.

```lean
def ag : Sender := { who := .agent ⟨4, 9⟩, verifier := 7 }
def lim1 : Act := bControl (pers 1) 60 S 5 .limit (.num 1)
def lend9 : Act :=
  { id := aid (pers 1) 61, sender := pers 1, place := .part 5,
    starts := [{ id := mid (pers 1) 61, kind := .lent, holder := .agent ⟨4, 9⟩,
                 payload := .body (.right full), src := some S, hangs := true }],
    standsOn := [S] }
def Lnd : Id := mid (pers 1) 61
def hLim : List Arrival := L (h0 ++ [lim1, lend9])
def rowAg : Act := bRow ag 62 [Lnd]

example : vs (hLim ++ L [rowAg]) = [T, T, T, T] := by decide +kernel
example : actRoot rowAg (lineOf hLim).state.started
    (policyFor (baseOf hLim) (lineOf hLim).state rowAg).agents = .agent ⟨4, 9⟩ := by
  decide +kernel
example : countedTo (policyFor (baseOf hLim) (lineOf hLim).state rowAg)
    (lineOf hLim).state.started rowAg = .person 1 := by decide +kernel

theorem aTakenWriteIsWithinTheLimitInForce_false :
    ¬ Machine.Laws.aTakenWriteIsWithinTheLimitInForce := by
  intro h
  have hr : nextActAt Table.v5 (baseOf hLim) (lineOf hLim) rowAg :=
    nextAtLane hLim rowAg (by decide +kernel) (by decide +kernel) (by decide +kernel)
  have := (h (baseOf hLim) (lineOf hLim) rowAg hr (by decide +kernel) ⟨5, rfl⟩
    ⟨_, List.mem_singleton.2 rfl, Or.inl rfl⟩).2 1 (by decide +kernel)
  revert this
  decide +kernel
```

### 2. aVerdictReadsHerStandingOnlyFromTheIdsItNames: the core is wrong

Law 59: "A verdict reads her standing from those ids and nowhere else." The
statement says that. In `judge`, the test of what an act ends
(`t.hiddenIsMissing && !a.ends.all (… seesItem s a.sender.who)`) reads
`seesItem`, which reads every live right she holds (`maySee`, and any live
ownership of hers), named or not. So a see she holds and does not name moves
the verdict from `.live` to `.backed`. `namesHers` reads `seesItem` the same way
for a start's source and for the slot item a start replaces: read, not run.
The same holds with an unnamed ownership in place of the see (probe file:
`ownIt`, `.live` to `.backed`).

It shows at lines that are reached whole, with nothing added by hand: person 1
gives person 4 the write and, in a second give, the see; her end of the row that
names only the write is `.refused .backed`; without the second give `.refused
.live`.

```lean
def writeOnly : Right := { full with see := false, give := false }
def seeOnly : Right := { full with write := false, give := false }
def giveW : Act := bGive (pers 1) 70 S (.person 4) writeOnly
def W : Id := mid (pers 1) 70
def row1 : Act := bRow (pers 1) 71 [S]
def R1 : Id := mid (pers 1) 71
def hStand : List Arrival := L (h0 ++ [giveW, row1])
def endRow : Act :=
  { id := aid (pers 4) 72, sender := pers 4, place := .part 5, ends := [R1], standsOn := [W] }
def seeIt : Item :=
  { id := mid (pers 1) 999, kind := .given, holder := .person 4, payload := .body (.right seeOnly),
    src := some S, place := .part 5, root := .system }

theorem aVerdictReadsHerStandingOnlyFromTheIdsItNames_false :
    ¬ Machine.Laws.aVerdictReadsHerStandingOnlyFromTheIdsItNames := by
  intro h
  have hr : nextActAt Table.v5 (baseOf hStand) (lineOf hStand) endRow :=
    nextAtLane hStand endRow (by decide +kernel) (by decide +kernel) (by decide +kernel)
  have := h (baseOf hStand) (lineOf hStand) endRow seeIt hr (by decide +kernel)
    (Or.inr (Or.inl rfl)) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  revert this
  decide +kernel

def giveSee : Act := bGive (pers 1) 73 S (.person 4) seeOnly
example : ok (hStand ++ L [endRow]) = true ∧ ok (hStand ++ L [giveSee, endRow]) = true := by
  decide +kernel
example : (vs (hStand ++ L [endRow])).getLast? = some (R .live) := by decide +kernel
example : (vs (hStand ++ L [giveSee, endRow])).getLast? = some (R .backed) := by decide +kernel
```

Both use this, for the reached lane and its next act:

```lean
theorem nextAtLane (h : List Arrival) (a : Act)
    (hok : Whole.pointsExist Table.v5 (Whole.begin bD [5]) h = true)
    (hl : (wOf h).lanes.line 5 = some (lineOf h))
    (hp : (judgingPoint Table.v5 (lineOf h).state a).base < (baseOf h).length) :
    nextActAt Table.v5 (baseOf h) (lineOf h) a :=
  Or.inr ⟨⟨wOf h, 5, ⟨bD, [5], h, by decide +kernel, hok, rfl⟩, rfl, hl⟩, hp⟩
```

## A line for `next-edition.md` (not written: this brief lists two files)

The core is frozen, so break 2 is a line of the next edition. In COMMON's form,
for the mender or the runner to add:

`- B_Judging break · stage 3 · law 59 · new (beside C5) · judge's test of what an act ends (hiddenIsMissing) reads seesItem, every right she holds, so a see she holds and does not name changes the words of a refusal: at reached lane 5 person 4, given the write and the see of part 5 in two gives, ends person 1's row naming only the write and is refused .backed, and without the see .live (proofs/.lake/scratch/B_Judging/r4break.lean) · in the readers' diff: no for the test of ends (edition 2 had it), yes for namesHers, which reads seesItem the same way (read, not run) · one person and her agents reach it: not checked`

What shows the tags: `git diff d7a609cc af839ec6 -- proofs/Machine/Core.lean`
has `namesHers` as added lines and no changed line of the `hiddenIsMissing`
test (grep of the diff's `+`/`-` lines); "not checked" is as it says.

## Recorded (rule 7)

B, fable: weak 2 (1 checked in Lean, 1 by hand); core wrong 1 (1 checked in
Lean); settled 3 (C1's lane, K270/C13's lifetime count, L1's `seatsAccount`).

## Not done

- The by-hand weakness of `anActStandsOnlyOnRightsSheHolds` has no mutant in
  Lean (it would need a second `judge`).
- Law 30's "revoking a way ends no ownership and no permission" has no
  statement (the mend report says so); a missing statement is not one of the
  eleven.
