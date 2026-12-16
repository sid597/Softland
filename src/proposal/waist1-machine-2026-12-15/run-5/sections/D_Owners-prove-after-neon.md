# D_Owners, after neon: prove (run 5, stage 3; `Frozen: 28c5f962`)

File: `proofs/Machine/Proofs/Ed4/D_Owners_Proofs3.lean` (namespaces `D_Owners3`, `DStuck3`).
Judge: `timeout 900 lake build Machine.Proofs.Ed4.D_Owners_Proofs3`: built, no `sorry`,
no `native_decide`, no axiom. With it, all eight D and Stuck files build (51 jobs).

## Proved (6), each through the contract (yes)

- `aVoiceIsUsedUpByTheActItLetsThrough` (W12): new `afterAt_mono`, `baseFold_mono`: at the
  base, `nextActAt` stamps `a` at the newest point, so the base's own step of `a` is `l.step b a`.
- `herVoiceIsTakenBack`, `anIAmHereIsTakenWhileSheOwns` (as `DStuck3.…_holds3`) (W17): the
  sign-in conjunct of `Backed` split on `comesThroughASignIn`; the deploy case by
  `deployOpen_of`, `firstOwner_of`.
- `whatOnlyTakesAwayIsAtLevelZero` (W14): second conjunct from the first at `idsOf a`, then
  `judge_refused_close_iff`, `refuser_ne_close_of_level_zero`.
- `onlyTheMakingOfALaneIsJudgedByThePolicy` (W13): `refuser_congr_pol'` with `lanesPace`;
  the core reads no policy's `lanesPace`.
- `whatAClosedLaneTakes` (W15): the claim the after-neon note left not checked is not
  needed. At a closed lane a taken act is at level 0 (`closeObjects`), and `endLevel` of a
  found item that is not `endsFreely` is at least 1, so each end is `endsFreely`. In a
  removal by silence each end is a seat, and so an ownership (`silence_ends_ownership`:
  `inv_reached`, `ownersAsSaid_some`, `find_of_mem`).

## Not closed (3), all stuck before neon, not taken up in this budget

`anOwnerActIsJudgedByTheStateItLeaves`, `aRemovalBySilenceIsTaken`, `aClosedLaneStaysReadable`.
LawsCheck's lines for them now also say what neon added (the deploy's window; `seenByParty`).

## Taken out of earlier files

`D_Owners_Part1_Proofs.lean`: `herVoiceIsTakenBack`, `aVoiceIsUsedUpByTheActItLetsThrough`.
`D_Owners_Part2_Proofs.lean`: `whatOnlyTakesAwayIsAtLevelZero`, `onlyTheMakingOfALaneIsJudgedByThePolicy`.
`D_Owners_Part2_Proofs2.lean`: `whatAClosedLaneTakes`. `D_Owners_Part3_Proofs.lean`:
`DStuck.anIAmHereIsTakenWhileSheOwns_holds`. `Stuck_Proofs*.lean` needed no change.

Proved false: none. Lines added to `next-edition.md`: none. No step died by evaluation.

## After the arbiter (rulings 2, 3)

`onlyTheMakingOfALaneIsJudgedByThePolicy` now varies `maxLends` (part 2) and has a part 3
(`distances`). My proof of it is taken out. Parts 1 and 3 are proved as
`D_Owners3.onlyTheMakingOfALaneIsJudgedByThePolicy_first` and `_third`, both through the contract.
Part 3 holds because no part of the core reads a policy's `distances`, and `SignIns` does not carry them.
Part 2 is not closed, and the statement is listed stuck in LawsCheck. `siOf` carries `maxLends`,
and `Backed`'s `underMax` reads it for a lend of a hand, a piece or a right to make lanes. `placed` lets
such a lend onto the fixed path when its source sits at `.fixed`. Part 2 quantifies over every state,
not only reached ones, so the arbiter's "no fixed act reaches `underMax`" is not shown, and at a
state no lane reaches it may be false. Closing part 2 needs a `Backed` congruence over `maxLends`,
and either a proof that no fixed act starts a lend or part 2 stated of reached lines only.
`timeout 900 lake build Machine`: green; "46 statements proved, 29 stuck or false, of 75";
"92 statements of the laws proved, 12 proved false, 21 stuck, of 125".
