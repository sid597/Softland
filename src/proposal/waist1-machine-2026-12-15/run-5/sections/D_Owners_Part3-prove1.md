# D_Owners, part 3, tier 1: the proofs (run 5, frozen core 28c5f962)

File: `proofs/Machine/Proofs/Ed4/D_Owners_Part3_Proofs.lean` (namespaces `Machine.Proofs.Ed4.D_Owners_Part3` and `Machine.Proofs.Ed4.DStuck`).
Judge: `cd proofs; timeout 900 lake build Machine.Proofs.Ed4.D_Owners_Part3_Proofs` -> `Build completed successfully (31 jobs)`. `#print axioms` of each of the seven (scratch `proofs/.lake/scratch/D_Owners_Part3/Axioms.lean`): propext, Classical.choice, Quot.sound only. No sorry, no native_decide, no new axiom.
The session ran out of its budget (time and tool rounds) with four statements not closed; the file was built from run 4's Ed3 files by `cp`/`cat` into scratch and then the Edit tool (rule 11: a copy, not a rewrite).

## Proved (7), all through the contract (yes)
- `aLaneIsMadeOnce` (contract: `judge_taken_backed`, `judge_taken_live`, `starterOk_making`, `Line.step_state`, `take_started`, `take_ended`). New: `openOf_lane_start`; the ended-ids invariant now comes from J tier 2 (`J_Limits2.everyEndedIdIsOfAStartedItemNotARow_v5`, `usedBy_not_row`), since D7's `usedBy` ends more than the act names.
- `onlyAnOwnerChallengesAnother` (contract; `Backed_iff`, `startBacked_payloadOk` over `ln`). New: `ownershipNotEveryone_reached` (D6: `heldBy` reads "everyone"; the invariant comes from `startBacked_iff` conjunct 4 by `reached_of_step`).
- `noSetOfOwnersGainsByAShorterTimer`, `aRemovalWithoutTheVoicesRestsOnSilence` (contract; `tBacked_of_ownerState`, now needing `firstSeat` false at a state with an owner state: new `ownerStatesSitFixed_reached`, `firstSeat_false_of_ownerState`). `timedOut_v5` still holds by `rfl` after `openChallengesBy_v5` was given `begun`.
- `anOwnerMayChallengeAnother_holds`, `aPersonWhoHasSignedInMakesALane_holds` (contract: `judge_taken_iff`, `Backed_iff`, `levelAt_le`, `refuser`); the deploy hypothesis, the line (`{ line := .lane n }`) and `atDeploy` handled by `atD_*` lemmas.
- `anIAmHereIsTakenWhileSheOwns_holds` (cause map section 2 row 7): `judge_taken_iff` built forward, `Backed_iff` (ten conjuncts), `refuser` at level 0. New: `noLaneInBase_reached` (a reached line that says it is the base has no lane item; needed so `signaturesOn` of the statement, which reads `inBase` with no line, gives the key `mustSign` asks for at the base), `signaturesOn_of'`.

## Proved false: none. No `_false` theorem, no line added to `next-edition.md`.
Rule 4: none.

## Not closed (4), none dies by evaluation
- `herAnswerStopsHerClock`: run 4's proof does not stand. `timedOut` now reads `openChallengesBy t p stops begun` with `begun` (the acts taken before the state began) and `stoppedBySent started sent stops p ch` (D14: an item a taken act started is read by that act's sender in `sent`). Needs: a lemma that `step` appends `{who, ends, before}` to `sent` and that an act of hers on the fixed path with `os.stops = FixedAct.all` makes `stoppedBySent` true for every challenge before it (part 1); and that an act on a part changes `sent` and the open challenges not at all (part 2: `openChallengesBy_append_quiet` re-said with `begun`).
- `aSecondChallengeChangesNothing`: same cause (run 4: `Ed3/Stuck_Proofs2.lean`, `second_aux`, `core`); needs `stoppedBySent`, `begun` and `sent` carried through a second challenge by another (that adds an item and a `sent` row, `before = started.length`).
- `whoMayMakeALaneIsThePolicys`, `systemOwnsNothingAndWritesNoFact`: run 4 closed them on Ed3 `Invariants.lean` (`makers_of_reached`, `noSystemRight_reached`, `sound_reached_v5`, `start_holder`, `sound_parts`), which was not ported to Ed4 (`R5/contract-report.md`: "Run 4's `Ed3/Invariants.lean` (`sound_step`) was not ported"). Needs that port, or the invariants stated and proved over `reached_of_step`: every `makers` row of a reached base is a person's own or an agent's; no right, ownership, hold, key or vault entry of a reached state is `:system`'s. The part of `whoMayMakeALaneIsThePolicys` about `l.state = { line := .lane n }` follows `aPersonWhoHasSignedInMakesALane_holds`' bookkeeping (the refuser's `mayMake`, the `atDeploy` policy).

## Remarks (what shows each: the file, line numbers are of the Ed4 file)
- `signaturesOn` (`Statements.lean:549`) reads `inBase t s.started` with no line, while `mustSign` reads the line. At a reached line they agree (`signaturesOn_of'`, by `noLaneInBase_reached`); at an unreached state that says `.base` and holds a lane item they differ. Not a fault of a lane a person reaches; not added to `next-edition.md`.
- Ed3 `D_Owners_Part3_Proofs2.lean` and the Ed3 `Stuck_Proofs*.lean` were copied to scratch (`proofs/.lake/scratch/D_Owners_Part3/`) and not built further; their `Ed3.Reached_Proofs` does not build on the frozen core.
- Step that died by evaluation (change 6): none.
