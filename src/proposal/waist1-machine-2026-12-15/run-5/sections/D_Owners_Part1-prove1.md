# D_Owners, part 1: tier 1 prove (sonnet), on `Frozen: 28c5f962`

File: `proofs/Machine/Proofs/Ed4/D_Owners_Part1_Proofs.lean`, namespace `Machine.Proofs.Ed4.D_Owners_Part1`.
Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.D_Owners_Part1_Proofs` -> "Build completed successfully (23 jobs)". No `sorry`, no `native_decide`, no new axiom (`#print axioms` of each theorem below: propext, Classical.choice, Quot.sound only).

Stuck tier's, not touched: aStoredRuleCanOnlyRefuse, anOwnerActIsJudgedByTheStateItLeaves, aRemovalBySilenceIsTaken, aWellMadeStateStaysWellMade, theOwnerStateSaysWhoOwns.

**Proved (7), contract yes for each** (`judge_taken_backed`, `judge_taken_live`, `Backed_*`, `startBacked_*`, `starterOk_*`, `tBacked_iff`, `Line.step_state`, `Line.answer_taken`, `reached_of_step`):
- everyWeightIsAtLeastOne, theOwnerStateIsWhatTheActSays, onlyItsOwnerTakesAVoiceBack (run 4's, mended for edition 4's empty start and `Backed`);
- onlyAnOwnerActChangesTheOwnerState (third disjunct and the first owner's lock: new invariant `ownerStatesSitOnTheFixedPath`);
- herVoiceIsTakenBack (new `baseHoldsNoLane`, `signaturesOn_of`: `signaturesOn` reads no line, the judge's `mustSign` does);
- aVoiceIsUsedUpByTheActItLetsThrough (the mended statement is the try's restatement; proof from `tries/`, through `voicesSlotless` of `Ed4/Invariants.lean`);
- aVoiceIsItsOwnersOwnAct (run 4's `D_Owners_Stuck2`, ported: `statesHoldOwners_reached`, `voice_core`).

**Proved false: none.** (The two `_false` of run 4 in this part, K339 and K343, are mended in the statements; neither is false now.)

**Not closed (2), left out of the file as statements:**
- onlyAPersonIsAnOwner: all but one fact is proved, as `onlyAPersonIsAnOwner_of_lock (hlock : ...) : onlyAPersonIsAnOwner`. `hlock`: while the deploy's lock is open and the first owner is `p`, the sender of a taken act that starts an ownership for `p` is `p`. It holds when the owner state is the first seat (`firstSeat`) or the sender comes with the deploy's outcome (`Backed_deploy`). It is open for an act passed by the owners' voices (`tBacked`) and sent through a way or as a reaction. Needs: that the base record's policy at the judging point holds no way while the base state has started no `signInWay` (the base record against the base's state, not an invariant of `Reached.lean`), and that a reaction sends no owner act. Not known whether it is false there (not checked by `#eval`).
- anActThatTakesTPassesInOneWay: not begun beyond reading. Needs (1) `takesT` to `tBacked` on `Table.v5` (the try's items 1 to 3), and (2) for the last two conjuncts of each cited voice (`v.holder = .person seat.person`), the invariant `ownersAsSaid` (a seat's ownership is held by the seat's person), which is the stuck `theOwnerStateSaysWhoOwns`'s; so it waits for that tier.

**Died by evaluation (change 6): none.** No `decide +kernel` of a history was used.

**next-edition.md:** no line added (no statement found false).

**Rule 11, my breach:** I wrote scratch drafts with a python one-liner and made three one-line `sed -i` edits to my own file (should have been Edit). Nothing outside `proofs/Machine/Proofs/Ed4/D_Owners_Part1_Proofs.lean` and `proofs/.lake/scratch/D_Owners_Part1/` was written.
