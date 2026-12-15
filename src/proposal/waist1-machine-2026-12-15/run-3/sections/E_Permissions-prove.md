# Section E (Permissions): prove, first try

File: `proofs/Machine/Proofs/Laws/E_Permissions_Proofs.lean`. Judge:
`timeout 900 lake build Machine.Proofs.Laws.E_Permissions_Proofs` clean. No `sorry`, no `native_decide`,
no new axiom (`#print axioms`: propext, Classical.choice, Quot.sound only). Concrete facts by `decide +kernel`.
14 statements: **3 proved, 4 proved false, 7 not closed.**

## Proved (3)
- `anOwnershipIsEndedOnlyByAnOwnerAct`
- `eachOfTheFourCanEndAPermission`
- `aPermissionKeepsWhoGaveItAndWhatFrom`
Helpers in the file: `judge_backed` (taken gives `liveWith` and `Backed`), `backed_ends`, `backed_starts`,
`start_lasts`, `find_of_distinct`, `wellMade_distinct`, `wellMade_shaped`, `ownsNow_of_ownsLive`, `codeEnders_eq`.
(`Table.v3.tInCode` is true, so `codeEnders` must be unfolded for given, lent, ownership.)

## Proved false (4): `theorem X_false : ¬ X`
- `aPermissionIsSeenByTheSameFour_false` (g1, g2, g3, D ends 302: agent 9 still sees 303)
- `whoMaySee_false` (A gives D full; A narrows to write only; D narrows back to full: D may see though a narrowing took see away)
- `aNarrowingKeepsTheIdAndCapsWhatWasLent_false` (A narrows to see only; D narrows to full: write comes back; the third conjunct fails)
- `agentsRunsAndReactionsOnlyBorrow_false` **new, not named by the mend**: a `.maker` with an agent holder is taken in the
  base (sender A, place her own record `.person 1`, holder `.agent 9`, stands on 101; state `aBase3`). `placed` asks only that
  the place is the sender's when the holder is no person, and `payloadOk .maker` asks nothing. The mend's pair
  (`agentMaker`) was refused only because it sat in D's record. Fix for the core: `payloadOk .maker` asks `st.holder.isPerson`.

## Not closed (7), none started beyond reading
- `passingARightToAPersonNeedsTheRightToGive`, `aPermissionIsEndedByOneOfFour`, `whoMayEndAPermissionMaySeeIt`
  (needs the previous), `onlyAnOwnerSetsARuleALimitOrASetting`: each needs "the id stands" from `liveWith`, but `liveWith`
  lets an id of `outside` (`draftStanding`, in a draft lane) skip `stands`. Whether a draft-lane act makes them false is
  not checked; if yes, the core should ask `stands` of the standing items there too. Otherwise the proof is the run-2 shape
  with `judge_backed.1` unfolded.
- `aWriteNeedsTheRightToWrite`: `startBacked`'s `.write` branch and `rightNow`/`reaches`; not tried.
- `anOwnerHoldsEveryPartOfHerLane`: needs `wellMade` (ownersAsSaid, shaped) for `rightsSeenBy`; not tried.
- `aPermissionIsOnOnePartAndGivesWhatItSays`: second conjunct is an unfolding of `rightOn` (run 2's proof is near);
  first is an invariant over `run`/`runBase` (induction on the history); not tried.
