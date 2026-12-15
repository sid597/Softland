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

# Second try (opus): the seven left, all settled

File: `proofs/Machine/Proofs/Laws/E_Permissions_Proofs2.lean` (imports the first; judge clean; no `sorry`, no `native_decide`,
axioms propext, Classical.choice, Quot.sound only). **4 proved, 3 proved false, 0 not closed.**
- Proved: `whoMayEndAPermissionMaySeeIt` (from `hiddenIsMissing`: `seesItem` on a right is the filter of `rightsSeenBy`),
  `aWriteNeedsTheRightToWrite` (an id in `draftStanding` falls to the second disjunct), `anOwnerHoldsEveryPartOfHerLane`,
  `aPermissionIsOnOnePartAndGivesWhatItSays` (the invariant over `run`/`runBase`: `startBacked`'s give/lend asks `r.within s`
  of a right read by `rightNow` on `a.place`, so the part is the place's). Helper: `judge_v3` keeps `outside = draftStanding`.
- **The fault is real** (`liveWith` lets an id in `draftStanding` skip `stands`). Draft lane, base makers `[(77, agent 9, 4)]`:
  agent 9 makes it for D; D lends 77 to agent 9 from her ownership 11; agent 9 lends 78 from 77 to C; D ends 77. All taken.
  - `passingARightToAPersonNeedsTheRightToGive_false`: agent 9 lends 80 from the ended 77 to C: taken.
  - `aPermissionIsEndedByOneOfFour_false`: agent 9 ends 78 standing on the ended 77: taken (`.lenderAbove` asks no `stands`).
  - `onlyAnOwnerSetsARuleALimitOrASetting_false`: on a state no history reaches (agent 9 holds the ended ownership 11, which
    is the base's maker id): it sets a rule. On reached states agents hold no ownership, so this one is the statement's
    "every state" as much as the core's.
- For the next edition of the core: in `liveWith`, an id of `outside` counts only if it is not also a started id of the lane
  (or `draftStanding` returns ids the lane cannot start); and `.lenderAbove` in `endBacked` could ask `stands` of `j`, as
  `.giverById` does. Either closes the two reached counterexamples.

# Third try (opus): `onlyAnOwnerSetsARuleALimitOrASetting` restated over reached states: proved

The statement now reads `(run Table.v3 b₀ {} h).state`. In `E_Permissions_Proofs2.lean` only its old negation was taken out
(`dBase2`, `s0D`, `sO`, `aR`, `stR`, the theorem, its `#print axioms`, one header sentence). File:
`proofs/Machine/Proofs/Laws/E_Permissions_Proofs3.lean` (imports the second). Judge
`timeout 900 lake build Machine.Proofs.Laws.E_Permissions_Proofs3`: clean, the second builds too; no `sorry`, no
`native_decide`, axioms propext, Classical.choice, Quot.sound. **1 proved.**
- Proof: invariant `OwnP` (every ownership in started is held by a person) over `run` (as `run_P`: `take_O`, `lstep_O`,
  `run_O`); an ownership starts only by `.ownerAct`, whose seat names `.person`. `ownsNow` gives an ownership the sender
  holds and stands on; `liveWith` gives `stands` or the id is in `draftStanding`, which is non-empty only for an agent
  sender (`ds_agent`), and no agent holds an ownership. The second prover's note holds.

# Fourth try (opus): the three restated after neon's second check, all proved false

Statements changed by the remend (E_Permissions-mend.md, "After neon"). Each negation edited in place, built from the
refused half the mender left as a comment in `LawsPairs/E_Permissions.lean`; nothing else in the files changed but the
headers and the `#print axioms` lines. Judge `timeout 900 lake build Machine.Proofs.Laws.E_Permissions_Proofs
Machine.Proofs.Laws.E_Permissions_Proofs2 Machine.Proofs.Laws.E_Permissions_Proofs3`: clean; no `sorry`, no
`native_decide`, axioms within propext, Classical.choice, Quot.sound. **3 proved false, 0 not closed.**
- `whoMaySee_false` (Proofs.lean): `stateOf [eGiveExactSee]`, A gives D see on the one exact act `eActA`; `maySee` D
  part 5 is true, yet no item of D's carries a right on part 5 that covers the whole part (`decide +kernel` over started).
- `aNarrowingKeepsTheIdAndCapsWhatWasLent_false` (Proofs.lean): `stateOf [g1]`, act `eNarrowToA` narrows 301 to
  `eActA` alone; taken, and `rightNow` of 301 on part 5 still covers `.part 5`, not within `.act`: the fourth conjunct's
  cover clause fails (`Right.meet` keeps the first cover). Note: `List.mem_singleton.2 rfl` and `rfl` for the start's
  membership and payload, since kernel `decide` sticks on `contentOf` (`repr` strings).
- `aWriteNeedsTheRightToWrite_false` (Proofs2.lean, replaces the earlier proof): `judge eDraftBase eDraft
  (eDraftWrite [])` is taken; both disjuncts now ask the id in `a.standsOn = []`.
- The run's first counterexamples to the first two (a later narrowing widening back: `hWide`, `hN`/`aN`) still hold on
  the core; their defs are kept, unused. `Proofs/LawsCheck.lean` names no entry for `aWriteNeedsTheRightToWrite`; if it
  should, the name is `Machine.Proofs.E2.aWriteNeedsTheRightToWrite_false` (not my file to change).
