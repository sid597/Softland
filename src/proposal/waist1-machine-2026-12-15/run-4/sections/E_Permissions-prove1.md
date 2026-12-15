# E_Permissions: stage 3, prove, tier 1 (sonnet)

File: `proofs/Machine/Proofs/Ed3/E_Permissions_Proofs.lean` (namespace `Machine.Proofs.Ed3.E_Permissions`).
Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.E_Permissions_Proofs` -> "Build completed successfully (19 jobs)".
`grep -nE "sorry|native_decide|^axiom"` on the file: only the word "sorry" inside the header comment. `#print axioms` of the 11 theorems (scratch `proofs/.lake/scratch/E_Permissions/r4p-axioms.lean`): propext, Quot.sound, and for two Classical.choice; no `sorryAx`.

Over the 15 minutes and 80 rounds the brief gives I did not keep to the clock; the three not closed are the ones left.

## Proved (11), contract yes/no
- passingARightToAPersonNeedsTheRightToGive: yes (`judge_taken_live`, `Backed_starts`, `startBacked_starterOk`; `stands` from `liveWith_iff`)
- agentsRunsAndReactionsOnlyBorrow: yes (`startBacked_payloadOk`, `startBacked_starterOk`, `shapeOk_iff`)
- anOwnerHoldsEveryPartOfHerLane: partly (invariants by `reached_of_step`: distinct ids, narrowings name permissions, with `Reached_Proofs.everyItemHasItsShape_v5`; `Line.step_state`, `mem_take_started`, `Backed_starts`)
- aPermissionIsEndedByOneOfFour: yes (`Backed_ends`, `endBacked_iff`)
- eachOfTheFourCanEndAPermission: yes (`endBacked_iff`; distinct ids and shape of a reached state by `reached_of_step`)
- whoMayEndAPermissionMaySeeIt: yes (`refusedLive_eq_false_iff`, the seesItem arm)
- aPermissionIsSeenByTheSameFour: no (it is `Line.rightsSeenBy` unfolded; the reached hypothesis is not used)
- anOwnershipIsEndedOnlyByAnOwnerAct: yes (`Backed_ends`, `endBacked_iff`)
- aPermissionKeepsWhoGaveItAndWhatFrom: yes (`Line.answer_taken`, `judge_taken_live`, `liveWith_starts_new`, `take_started`, `shapeOk_iff`)
- aWriteNeedsTheRightToWrite: yes (`starterOk_write`, `judge_taken_live`)
- onlyAnOwnerSetsARuleALimitOrASetting: yes (`starterOk_oneOwner`)

## Proved false (0)
None. Nothing was added to `R4/next-edition.md` (rule 2).

## Not closed (3), none forced, none with a `sorry`
- aPermissionIsOnOnePartAndGivesWhatItSays: not begun beyond reading. Its clause (2) is an unfolding of `rightOn`; clause (1) is an invariant over reached states (run 3's `PartP`, `E_Permissions_Proofs2.lean:207-344`, to be mended: `startBacked`'s give and lend ask `r.within s` of `rightNow` on `a.place`); clause (3) needs `Content.code` one-to-one (`Core.lean:1237`, "a theorem that this file does not prove"): a prefix-free decoding over Party, ActId, Id, Place, Covers, Right, Rule, Body, OwnerState, StartOf. I looked for a field the code leaves out: `OwnerState.counting` is not in `OwnerState.code`, but `Counting` has one constructor (`weights`), so it is no counterexample; I found no other. Expected true, about 150 lines.
- aNarrowingKeepsTheIdAndCapsWhatWasLent: not begun. Needs `rightNow` after a step through `narrowedTo`'s fold (`Right.meet` only lowers see, write, give, and the cover within) and that the new narrowing is the one at `i`.
- whoMaySee: not begun. Both directions go through the folds of `rightNow` over narrowings and ancestors (a fold of `Right.meet` keeps see and a `.part` cover exactly when each step does), and the distinct-ids invariant (`distinct_reached`, in the file) to read `find`.

## Rule 4, 5, 2
- Rule 4: no statement proved false, so none at an unreached state.
- Rule 5: contract yes for 9 of the 11 proofs, partly for 1 (anOwnerHoldsEveryPartOfHerLane), no for 1 (aPermissionIsSeenByTheSameFour).
- Rule 2: no line added to `next-edition.md`.

## What shows each claim
The build line above and the `#print axioms` run; the statements are the file's own `Machine.Laws.<name>` (each theorem is stated with that full name).
Reusable in the file for a later session: `taken_start` (a taken act's start as the gate reads it), `stands_of_taken`, `end_of_taken`, `distinct_reached`, `NP_reached`, `find_of_distinct`, `codeEnders_given`/`codeEnders_lent`, `startsState_v5`, `outside_sub`.
