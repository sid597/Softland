# D_Owners: stage 3, break

Statements read: 31 (all of `proofs/Machine/Laws/D_Owners.lean`; every one changed in this run).

| Count (rule 7) | Checked in Lean | Worked by hand |
|---|---|---|
| The statement is weak: 5 | 3 | 2 |
| The core is wrong: 0 | 0 | 0 |
| Settled by the map or `next-edition.md` (not counted): 1 | | |
| Holds (no break found): 26 | 6 probed in Lean, no break | 20 by reading |

"Holds" means no break was found in this step: a reading against the law and the frozen core, and for six a probe run in Lean. It is not a proof.

Judge: `lake env lean .lake/scratch/D_Owners/r4-break.lean` from `proofs/`: exit 0, every `#guard` passes, the theorem `whatOnlyTakesAwayIsAtLevelZero_false` compiles; the `#eval`s of the witness print as quoted in its row. Probes: `r4-break-probe.lean`, `r4-break-probe2.lean` in the same folder (exit 0). No `lake build` was run. No file of the machine was changed.

## The three checked breaks, in short

1. **`aVoiceIsUsedUpByTheActItLetsThrough` is false at a reached line.** Its hypothesis is the judge's verdict (`judge … a = .taken`), and it moves the line on by `Line.step`, which reads the record before the judge (`Line.answer`, law 54). An act under an id the line already holds is not judged (`.used`) and the line stays as it was. With `c := a`, `h := []` every hypothesis holds and the conclusion `judge … c ≠ .taken` fails. The core does what laws 2 and 54 say; the statement mixes two verdicts. A mend: ask that the line took `a` (its answer is `.judged .taken`), or move on by `step`.
2. **`whatOnlyTakesAwayIsAtLevelZero` is false** (it is said of every state, and proved false as a theorem). A voice for an act that starts nothing and ends nothing meets its hypothesis and is at level 1 (`contentLevel`); an act that ends an id the state does not hold meets it and is at level 1 (`endLevel`). Both are the stage 1 mend "after the read, B12b" (law 20: such an act does not only take away). The statement did not follow it: its hypotheses are empty over an empty `c.ends` and over an id not there.
3. **`aSecondChallengeChangesNothing` is false at a reached line.** "Already challenged" is said as `openChallenges … ≠ []`, which reads only the items she holds after the challenge. The clock (`timedOut`, cause C15) also reads the taken acts (`stoppedBySent`): the taking back of a voice of hers stops her clock and leaves no item. After that answer `openChallenges` still holds the first challenge, her time has not run out, and a second challenge starts a new clock: `timedOut` goes from false to true. The core does what law 21 says (her clock was stopped, so she is not "already challenged"); the hypothesis is off the clock. A mend: say "already challenged" by the clock (an open challenge not stopped by `sent`, under the owner state's `stops`, since her seat).

## One row per statement

Mark: **L** checked in Lean, **H** worked by hand, **P** probed in Lean with no break, **R** by reading.

| Statement | Verdict | The way | Mark | Smallest case |
|---|---|---|---|---|
| aWellMadeStateStaysWellMade | holds | reading; the pairs' reached lines are well made | R | |
| onlyAPersonIsAnOwner | holds | reading against `refuser`'s law 16 clause (signed in; a key in the base or where a proposed state has signatures on) | R | |
| everyWeightIsAtLeastOne | holds | reading against `lawfulState`, `Deploy.ok`. It says the weights only; T is in the row of anOwnerActIsJudgedByTheStateItLeaves | R | |
| theOwnerStateSaysWhoOwns | holds | reading (`seatsAccount`); run 3's stuck, not broken here | R | |
| theOwnerStateIsWhatTheActSays | holds | reading (`State.take`, `ownerState` reads the last) | R | |
| onlyAnOwnerActChangesTheOwnerState | holds | reading (`tBacked` asks the current state in `standsOn` for an owner act) | R | |
| anActThatTakesTPassesInOneWay | holds | reading against `tBacked`, the judge's voice clause | R | |
| aVoiceIsUsedUpByTheActItLetsThrough | **weak** (false; off its law) | a history the hypotheses admit | **L** | lane 5: `hO`; person 4's row on owner 1's seat, refused `.live` under id `picked 4 0 34`; `a = c =` her "I am here" under the same id: the judge takes it, `Line.step` leaves the line (`.used`), the judge takes `c` again. Also, by hand: at the base the statement is empty, since `Line.after` steps by `Line.step` under one `b` and a base act is stamped at `b.length` of a record that grows by the act (the mender's "assumed, not checked") |
| aVoiceIsItsOwnersOwnAct | holds | reading; run 3's stuck, not broken here | R | |
| onlyItsOwnerTakesAVoiceBack | holds | probe: owner 1 ending 4's voice is refused `.backed`, and `.live` when she names it | P | |
| herVoiceIsTakenBack | holds | reading; the pair takes it with `standsOn = []` | R | |
| anOwnerActIsJudgedByTheStateItLeaves | **weak** (says less than law 18) | a mutant, by hand | **H** | Law 18's two points ("the owners left can reach T; with two or more owners, none reaches T alone") and law 17's "T of at least 1" are here only as a hypothesis of "then it is taken". No statement of D says that a taken owner act leaves such a state: `State.wellMade` holds no T (`State.sound` asks ids, ends, hangs; `wellMade` adds shapes, one slot, `ownersAsSaid`, one seat a person), and everyWeightIsAtLeastOne says the weights only. A core whose `refuser` drops `lawfulState`'s T clauses takes an owner act that leaves T out of reach, and every statement of D is still true. Steps: read each of the 31 for a conclusion on `os'.T`; none has one. |
| aLimitAppliesOnlyToWritesAndGives | holds | probe: with part 5's limit under the count, ending a give, setting a rule, setting a limit are taken; none refused `.limit`. The refuser's `a.starts.length` counts a hold beside its row (C13's note, left by the map): the row is there, so the conclusion holds | P | |
| onlyTheMakingOfALaneIsJudgedByThePolicy | holds | reading against `refuser` (`.policy` only at `.unmade` with a lane start; limit only on a part) | R | |
| whatOnlyTakesAwayIsAtLevelZero | **weak** (false; off the core's mend B12b) | a case the hypotheses admit; proved false | **L** | `s = {}`: a voice with `payload = .names ⟨.fixed, [], []⟩ none` is at level 1; an act with `ends = [an id not there]` is at level 1. The same at the reached lane `hO` |
| theBaseNeverCloses | holds | reading | R | |
| aClosedLaneStaysClosed | holds | reading | R | |
| whatAClosedLaneTakes | holds | reading against `contentLevel`, `levelAt`, `refuser`'s close | R | |
| aClosedLaneStaysReadable | holds | reading. It says the close itself changes no read, which is near what the definitions give (`seenBy` reads no "open") | R | |
| aRemovalBySilenceIsTaken | holds | probe under made ids: two owners, timer 5 by both voices, 1 challenges 4, 1's voice, the removal at time 100: all nine taken, the hypotheses hold together (`seatsAccount`, `timedOut`, `meetsLaws17And18`) | P | |
| aRemovalWithoutTheVoicesRestsOnSilence | holds | reading against `tBacked`'s last line | R | |
| onlyAnOwnerChallengesAnother | holds | reading; the pairs refuse a non-owner and a challenge of herself | R | |
| anOwnerMayChallengeAnother | holds | reading; run 3's stuck, not broken here | R | |
| aSecondChallengeChangesNothing | **weak** (false; off its law) | a history the hypotheses admit | **L** | lane 5: `hO`; 4 gives a voice; 1 challenges 4; 4 takes her voice back; then 1 challenges 4 again: `openChallenges` not empty, `timedOut (some 0) {time := 1000} 4` false before and true after |
| herAnswerStopsHerClock | holds | probe: an "I am here" or a challenge of hers held by another is refused `.backed`, so no taken act of hers leaves her out of `sent` | P | |
| anIAmHereIsTakenWhileSheOwns | holds | probe: in a draft lane (`ReachedExamples.hDraft`) person 4's "I am here" is taken | P | |
| noSetOfOwnersGainsByAShorterTimer | holds | reading (a removal by silence keeps the timer) | R | |
| systemOwnsNothingAndWritesNoFact | holds | reading | R | |
| whoMayMakeALaneIsThePolicys | **weak** (says less than law 55 with 60) | a mutant, by hand; one step witnessed in Lean | **H** | The conclusion says of an agent only `(agent n, person) ∈ makers`. Law 55: "the person whose agent made it". Witness (`r4-break.lean`, the `#eval`s): base of `ReachedExamples.d1` takes giveMaker, hers, lendMaker and person 4's ending of "agent 9 is hers" (`[taken, taken, taken, taken]`, record of 5 points, `agents = []`, `makers` still holds agent ⟨4, 9⟩ for 4); agent 9's making at lane 5 is `refused policy`, and the statement's conclusion, as a Bool, is `true` of it. So the core before the last round's mend (fable's B3, `mayMake` without `pol.agents`) makes the statement true. The mutant itself is not built in Lean. |
| aPersonWhoHasSignedInMakesALane | holds | probe: a making whose owner state has weight 3, T 2, timer 0, `stops = []`, each voice default turned, is taken | P | |
| aLaneIsMadeOnce | holds; one half **settled** | reading; "nobody else can make it first" is not said, and is the line of `next-edition.md` "law 55 · new (map section 3, K280 second half)": a lane's id is not made from its maker | R | |

## What is known and not counted (rule 6)

- aLaneIsMadeOnce, "nobody else can make it first": `next-edition.md`, the line of law 55 (K280, second half). Settled, 1.
- The three checked breaks are not on `cause-map.md`: row 9 of the map (aSecondChallengeChangesNothing, "the statement") is run 3's wording, mended in this run; break 3 is a new one beside cause C15. Row 14 (aVoiceIsUsedUp…, C16) is the content of two voice acts; break 1 is the judge against `Line.step`. Break 2 follows the stage 1 mend B12b, which the map does not hold.

## The Lean of each checked break

`proofs/.lake/scratch/D_Owners/r4-break.lean` (namespace `R4BreakD`; fixtures of `LawsPairs/D_Owners.lean`, namespace `D4`; `t := Table.v5`).

```lean
-- Break 1
def refusedFirst : Act := row (pers 4) 34 S
def h1 : List Act := hO ++ [refusedFirst]
def l1 : Line := lineOf t h1
def b1 : BaseRecord := (wOf t h1).base.2
def a1 : Act := here 4 34 S4
#guard ok t h1 && vs t h1 == [.taken, .taken, .taken, .refused .live]
#guard decide ((judgingPoint t l1.state a1).base < b1.length)
#guard judge t b1 l1.state a1 == .taken && a1.starts != []
#guard decide (l1.step t b1 a1 = l1)
#guard judge t b1 (Machine.Laws.Line.after b1 (l1.step t b1 a1) []).state a1 == .taken

-- Break 2
def emptyC : Content := { place := .fixed, starts := [], ends := [] }
def vEmpty : Act :=
  { id := aid (pers 1) 70, sender := pers 1, place := .fixed,
    starts := [{ id := mid (pers 1) 70, kind := .voice, holder := .person 1,
                 payload := .names emptyC none, src := some S, hangs := true }],
    standsOn := [S] }
def endsGhost : Act := endOf (pers 1) 71 .fixed [mid (pers 1) 999] []
#guard vEmpty.level t [] == 1 && levelAt t {} {} vEmpty == 1
#guard endsGhost.level t [] == 1 && levelAt t {} {} endsGhost == 1
theorem whatOnlyTakesAwayIsAtLevelZero_false : ¬ Machine.Laws.whatOnlyTakesAwayIsAtLevelZero := by
  intro h
  have h1 := (h {} {} vEmpty
    (by
      intro st hst
      simp [vEmpty] at hst
      subst hst
      exact Or.inr (Or.inr ⟨rfl, emptyC, none, rfl, rfl, by intro e he; simp [emptyC] at he⟩))
    (by intro e he; simp [vEmpty] at he)).1
  revert h1
  decide

-- Break 3
def h3 : List Act := hO ++ [vc 4 70 S4 (cl 41 X1 []) X1, chal 1 30 S 4,
  endOf (pers 4) 72 .fixed [mid (pers 4) 70] []]
def l3 : Line := lineOf t h3
def b3 : BaseRecord := (wOf t h3).base.2
def a3 : Act := chal 1 32 S 4
#guard ok t h3 && (vs t h3).all (· == .taken)
#guard decide ((judgingPoint t l3.state a3).base < b3.length)
#guard openChallenges t 4 l3.state.started != [] && a3.sender.who != .person 4 &&
  a3.starts.length == 1 && a3.ends == [] &&
  a3.starts.all (fun st => st.kind == .challenge && st.payload == .body (.person 4))
#guard timedOut t l3.state.started l3.state.sent (some 0) { time := 1000 } 4 == false
#guard judge t b3 l3.state a3 == .taken
#guard timedOut t (step t b3 l3.state a3).1.started (step t b3 l3.state a3).1.sent (some 0)
  { time := 1000 } 4 == true
```

The reached line is shown by `ok` (the Bool half of `ReachedWhole`: `dD.ok` and `Whole.pointsExist`) and by the base point of the act (`< b.length`), as `LawsPairs/D_Owners.lean` shows its own; no proof term of `ReachedLane` is built.

## Assumed, not checked

- That a `#guard` on `Whole.run` with `ok` stands for `nextActAt`'s lane half (the pairs use the same form).
- Break 2's theorem is of every state; breaks 1 and 3 are guards on one history each.
- The 20 "holds" by reading were not probed; the three stuck of run 3 among them (theOwnerStateSaysWhoOwns, aVoiceIsItsOwnersOwnAct, anOwnerMayChallengeAnother) got no more than a reading.
