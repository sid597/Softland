# The proof loop, run 2: sections A to D of `Laws.lean` — report

Written 15 December 2026 by the session that proved the first half of
`proofs/Machine/Laws.lean` (sections A, B, C, D: from "A. The record" up to
"E. Permissions"), from [proofs.md](proofs.md) as the main session split it.
Every line is a session's. A theorem here is about the model of
`proofs/Machine/Core.lean`. It does not say that the store does what the
model does.

## 1. Result

- **48 statements** in sections A to D. **45 proved, 0 stuck, 3 false.**
- Each file builds green with `lake build Machine.Proofs.Laws.<File>`, from
  `proofs/`. `LawsCheck.lean` and `Machine.lean` were not written or touched,
  as the split asked; the whole build is the main session's.
- `#print axioms` on all 48 theorems (45 statements and 3 refutations), run
  through `lake env lean --stdin` (no file written): 9 rest on `propext`
  alone, 8 on `propext, Quot.sound`, 31 on `propext, Classical.choice,
  Quot.sound`. Nothing else. No `sorry`, `axiom`, `admit` or `native_decide`
  in the files; `decide +kernel` runs the three histories.
- `Laws.lean`, `LawsDefs.lean`, `LawsPairs.lean`, `Core.lean`,
  `Statements.lean`, `Pairs.lean` were read only. None of gate 1's three
  files changed while this ran (last written 09:46 and 09:47, before the
  start).
- A theorem for `Machine.Laws.x` is `Machine.Proofs.Laws.x`, of exactly that
  type. A false statement has `Machine.Proofs.Laws.x_false : ¬ Machine.Laws.x`.
  Helpers sit in `Machine.Proofs.Laws.AD`, so that they meet no name of the
  other half.

## 2. Files

All under `proofs/Machine/Proofs/Laws/`:

| File | Holds |
|---|---|
| `ADCode.lean` | Section C; the refusers taken apart by the branch that refused (`refuser_eq`, `refuser_rule`, `refuser_policy`, `refuser_limit`, `judge_refuser`) |
| `ADRecord.lean` | Sections A and B but one; `judgeWith` (the verdict of `Table.v3` as a function of the policy it reads); the refutation of `aSecondRunGivesTheSameTables` |
| `ADPersons.lean` | `aVerdictReadsOnlyThePersonsItNames` |
| `ADOwners.lean` | Section D, the statements that hold by what one step checks; the two refutations gate 1 named |
| `ADMustTake.lean` | Section D, the statements that say an act is taken, and `whatAClosedLaneTakes` |
| `ADClock.lean` | `herAnswerStopsHerClock`, `aSecondChallengeChangesNothing`, `aClosedLaneStaysReadable` |
| `ADWellMade.lean` | `aWellMadeStateStaysWellMade`, `theOwnerStateSaysWhoOwns` |

The import order is `ADCode` ← `ADRecord` ← `ADOwners` ← (`ADMustTake`,
`ADClock`, `ADWellMade`, `ADPersons`). The check needs all seven.

## 3. Every statement

### A. The record

| Statement | Verdict | Why it holds, or the history |
|---|---|---|
| `everyJudgedActIsKept` | proved | `Line.step` on a judged answer appends exactly that entry (`lineStep_record`) |
| `theStateIsAFoldOfTheTakenActs` | proved | Induction along the line: a taken entry's step is `take` at the point the entry keeps; a refused or answered one changes no state and adds no taken entry |
| `aTakenActWritesOnlyAtItsOnePlace` | proved | `take` appends the starts at the act's place and point; its place's clock is `point.later clock`, which is `point` when the point is already the later of stamp and clock; other clocks are untouched (`reachedOf_take_ne`) |
| `anActIsJudgedAtTheLaterOfItsStampAndItsPlace` | proved | `Table.v3.blindAtOwnStamp` is off, so `judgingPoint` is the later of the two |
| `aVerdictReadsTheBaseAtItsJudgingPoint` | proved | On `Table.v3` the policy and the sign-ins are both read at the judging point: `judge = judgeWith s a (policyFor base s a)`, by `rfl` |
| `aVerdictReadsOnlyThePersonsItNames` | proved | `Backed` reads the policy only through its ways, longest chain of lends and `signed a si`; the refusers through cap, global rules, `addsOwners` and `mayMake`. Off a part, each person read is in `a.persons`. On a part, `placed` admits only kinds that sit on a part, which start no voice, key, ownership or lane, and `mustSign` asks the fixed path, so no person is read |
| `aSecondRunGivesTheSameTables` | **false** | See section 4 |
| `aResendChangesNothing` | proved | Once an act with its own id is in the history, the line holds that id (`held_of_mem`; `held` keeps what it found); the resend is answered `again` or `used`, and `Line.step` leaves the line |

### B. Judging

| Statement | Verdict | Why it holds |
|---|---|---|
| `theBaseJudgesAnActByItsNewestPolicy` | proved | The base's record ends with the policy of its line's state (`runBase_last`); the act's base point is at least the record's length, so `BaseRecord.at` reads that last policy, which is what `[policyOf …]` gives at any point |
| `anActComesThroughALiveSignInWay` | proved | `Backed`'s sender clause, with `signInsFor` at the judging point |
| `aTakenRowMeetsEveryRule` | proved | A row is at level 3 and does not rest on silence (`levelAt_of_start`: a removal by silence starts one thing, an owner state), so `ruled` is false: no latest stored rule of the part, no default stale rule (present when the part stores no stale rule), no global rule objects |
| `aTakenWriteIsWithinTheLimitInForce` | proved | A row, give, lend or release is at level 2 or more and does not rest on silence; the limit refuser then bounds the count by `limitInForce`, which is the lower of the part's last limit and the cap |
| `aGlobalRuleLooksOnlyAtTheAct` | proved | `payloadOk` of a global rule asks `actOnly` where `globalByAct` is on |
| `anIdComesFromItsSenderAndItsCause` | proved | A taken answer has `idOk` (`answer_taken_parts`), which says exactly the three parts |

### C. Stored code

| Statement | Verdict | Why it holds |
|---|---|---|
| `aRunWithinItsBudgetEnds` | proved | A running state with `spent.steps ≤ budget.steps < spent.steps + n` has ended after `n` operations, since each operation that fits costs at least a step |
| `aRunCostsNoMoreThanItsBudget` | proved | An operation is charged only if it fits; every other status keeps what was spent |
| `aRunGivesTheSameValueEveryTime` | proved | An ended status is a fixed point of `step`, and `runFor (n + m) = runFor m ∘ runFor n` |
| `aLaterEditionRunsOldCodeTheSame` | proved | `(code.map f)[pc]? = (code[pc]?).map f`, and the mapped operation has the same meaning and cost, so each step is the same |
| `aStoredRuleCanOnlyRefuse` | proved | Only `ruled` reads the rules and the global rules, and a longer list objects whenever the shorter one does |
| `aRuleRefusesOnlyARowOfItsOwnPart` | proved | A refusal in a rule's name comes from the last refuser (`refuser_rule`); the rules it reads are the part's latest stored rules, the default stale rule, and the base's global rules at the judging point |
| `aRuleReadsItsPartThroughWhatTheSenderMaySee` | proved | Case by case on the four forms of `Rule` |

### D. Owners

| Statement | Verdict | Why it holds, or the history |
|---|---|---|
| `aWellMadeStateStaysWellMade` | proved | One step of `Table.v3`, in any base, keeps each part: sound (`soundIsKept`), shaped (the `lasts` check of `startBacked`), what hangs hangs on an earlier ownership or right (a lend's source has a right on the part; a voice's an ownership), one slot for owner states (`oneOwnerSlot_step`), and the owner state says who owns (below). Then `run_induct` and `runBase_induct` |
| `onlyAPersonIsAnOwner` | proved | `addsOwners` in the refusers; `openFor … == .base` is `inBase` (`openFor_base`) |
| `everyWeightIsAtLeastOne` | proved | Every started owner state passed `lawfulState` (`start_lawful`) |
| `theOwnerStateSaysWhoOwns` | proved | From the invariant. The step: without an owner state start no ownership starts or ends (both need `startsState`); with one, the new owner state is one the act starts, and its `seatsAccount` says its seats are the kept live ownerships and the new ones, with ids that differ |
| `onlyAnOwnerActChangesTheOwnerState` | proved | The filter of owner states gains nothing |
| `anActThatTakesTPassesInOneWay` | proved | Each case of `takesT` is backed only by `tBacked` (`takesT_tBacked`: `winning` with no `makes`; a piece with no hand; an end whose `endedBy` holds `winning` and the holder or the hand fails); `tBacked` on `Table.v3` gives the rest; `bySilence` is `removesBySilence` (`bySilence_iff`) |
| `aVoiceIsItsOwnersOwnAct` | proved | `payloadOk` of a voice, with `voiceKeepsState`; a voice lasts while its source, so it hangs |
| `onlyItsOwnerTakesAVoiceBack` | proved | A voice's `endedBy` is `[holder]` |
| `anOwnerActIsJudgedByTheStateItLeaves` | proved | Each refuser checked: one start into a slot (only the owner state has a slot, and `statesOf a = [os']`), `lawfulState` from `meetsLaws17And18`, law 16 from the hypothesis, the policy and close refusers do not fire in a made lane that is not closed, and the act is at level 1 |
| `aLimitAppliesOnlyToWritesAndGives` | **false** | See section 4 |
| `onlyTheMakingOfALaneIsJudgedByThePolicy` | proved | The policy refuser fires only when `openFor` is `unmade` and a lane is started |
| `whatOnlyTakesAwayIsAtLevelZero` | proved | Every start and end listed has level 0 on `Table.v3`, a voice's by `contentLevel` of what it names |
| `theBaseNeverCloses` | proved | Only `making` starts a lane, and it needs an unmade line |
| `aClosedLaneStaysClosed` | proved | The first lane item stays first and ended only grows; for every table |
| `whatAClosedLaneTakes` | proved | Close forces level 0. Either the act rests on silence (then it ends seats, which are ownerships in a well-made state), or its level is 0: its starts are voices, challenges, "I am here"s or vault entries (a vault entry is the base's alone), and it ends nothing of level 1 |
| `aClosedLaneStaysReadable` | proved | Ending lane items changes no right's standing in a sound state where what hangs hangs on an ownership or right (`stands_end_lanes`); for every table |
| `aRemovalBySilenceIsTaken` | proved | Each refuser checked as for the owner act; the new state is lawful (`silence_lawful`: T is the lower of T and the weight left, which is at least 1 and above each weight when two or more remain); it rests on silence, so its level is 0 |
| `aRemovalWithoutTheVoicesRestsOnSilence` | proved | An owner act in a made lane is `tBacked`; voices that do not win leave `bySilence` |
| `onlyAnOwnerChallengesAnother` | proved | A challenge is started by `oneOwner`, and its `payloadOk` |
| `aSecondChallengeChangesNothing` | proved | In a lane from `State.lane`, every challenge's time is at most the fixed path's clock (invariant). An act of another adds no answer of hers, so the open challenges are the old ones and the new; a new one is stamped at least the clock, so it runs out no sooner than an open one already there |
| `herAnswerStopsHerClock` | proved | Her "I am here" or voice is an answer after every challenge, and nobody's taken act challenges its own sender |
| `anIAmHereIsTakenWhileSheOwns` | proved | `Live`, `Backed` and the nine refusers checked on the act as spelled out; `mustSign` is `signaturesOn` in a made line |
| `noSetOfOwnersGainsByAShorterTimer` | proved | Its `tBacked` wins, or rests on silence, and a removal by silence starts one owner state with the old timer |
| `systemOwnsNothingAndWritesNoFact` | **false** | See section 4 |
| `whoMayMakeALaneIsThePolicys` | proved | In an empty line an owner state start is backed only by `makes`, so a lane is started and `mayMake` was asked |
| `aPersonWhoHasSignedInMakesALane` | proved | `Live`, `Backed` and the refusers checked on the act as spelled out |
| `aLaneIsMadeOnce` | proved | `making` asks `makes` and one lane start; the new lane's id is fresh, so neither ended nor ended by the act |

## 4. The three that are false

Each is a checked theorem `¬ Machine.Laws.x` in the file named. Which of law,
statement and core is at fault is said as far as I can tell; none of the three
is for me to decide.

1. **`aSecondRunGivesTheSameTables`** (laws 3, 4, 5) —
   `aSecondRunGivesTheSameTables_false`, `ADRecord.lean`. **New: gate 1 did
   not list it.** History: the base `aBase3`, and a store that holds *two lanes
   under the number 2*: `lane3`, and `lane3` with part 6's clock at base point
   9 (`AD.twoUnderOne`). The base ends way 8 by T (`passBase endWay`, three
   acts); A's row `early8` (way 8, stamp at base point 0) goes to lane 2. Row
   first (`AD.rowFirst`) or row last (`AD.rowLast`): the base's acts and each
   lane's acts are in the same order, and `pointsExist` holds for both. The
   second lane judges the row at base point 9, which the base does not have:
   before the base's acts it reads point 0 and takes the row, after them it
   reads the newest point, where way 8 is ended, and refuses it. The two runs
   differ. Fault, as far as I can tell: **the statement**, not the law.
   `Store.step` steps every lane under a number and `Whole.pointsExist` asks
   the base point of the first (`Store.line`) alone. A hypothesis that the
   store's lane numbers differ, or `pointsExist` over every lane under the
   number, would close the gap. I did not prove the statement with that
   hypothesis added; gate 1's sketch (steps of different lines commute where
   the base point exists) is what that proof would be.
2. **`aLimitAppliesOnlyToWritesAndGives`** (law 19) —
   `aLimitAppliesOnlyToWritesAndGives_false`, `ADOwners.lean`. Gate 1's
   break: with the cap at 0, `voice 811 1 101 g1 (some 100)` in `lane3` is
   refused in a limit's name, and it sits on the fixed path. Fault per gate 1:
   the core (a voice takes the level of what it names, so the cap reaches it).
3. **`systemOwnsNothingAndWritesNoFact`** (law 23) —
   `systemOwnsNothingAndWritesNoFact_false`, `ADOwners.lean`. Gate 1's break:
   after `lendSys` in `lane3`, `sysRow` sent under `:system` is taken and
   starts a row. Fault per gate 1: the core (a lend to any agent-like party,
   and `:system` signs in through no way).

## 5. Notes for the main session

- **Nothing stuck**, so no attempt record is needed; every statement was
  proved on the first or second build of its approach.
- **The two "live and backed" must-takes** (`anOwnerActIsJudgedByTheStateItLeaves`,
  `aRemovalBySilenceIsTaken`) are proved as stated: they say the refusers do
  not refuse, and say nothing of whether `Backed` backs such an act (gate 1,
  section 10).
- **`aWellMadeStateStaysWellMade`** is now a lemma the other half can use
  (`Machine.Proofs.Laws.AD.wellMade_step` is the one-step form), which gate 1
  expected `nonInterference` to need.
- **`whatAClosedLaneTakes`** uses the well-made state only for one thing: that
  the ids a removal by silence ends are ownerships (`ownersAsSaid`).
- Helper names that the other half might also want: `judgeWith`, `judge_v3`,
  `refuser_eq`, `judge_refuser`, `levelAt_of_start`, `bySilence_iff`,
  `restsOnSilence_iff`, `tBacked_parts`, `takesT_tBacked`, `openFor_base`,
  `backed_congr`, `refuser_congr`, `stands_end_lanes`, `openChallenges_append`.
- The build was run only per file, inside the repository. No fresh copy was
  made, as the main session asked; the build in a fresh copy is not done.
