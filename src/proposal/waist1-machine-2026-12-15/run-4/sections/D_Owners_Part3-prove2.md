# D_Owners part 3 (laws 21, 23, 55): prove, tier 2 (opus, high)

Given: systemOwnsNothingAndWritesNoFact, whoMayMakeALaneIsThePolicys, anIAmHereIsTakenWhileSheOwns, aSecondChallengeChangesNothing, herAnswerStopsHerClock.
File: `proofs/Machine/Proofs/Ed3/D_Owners_Part3_Proofs2.lean` (namespace `Machine.Proofs.Ed3.D_Owners_Part32`).
Judge: from `proofs/`, `timeout 900 lake build Machine.Proofs.Ed3.D_Owners_Part3_Proofs2`: "Built Machine.Proofs.Ed3.D_Owners_Part3_Proofs2", "Build completed successfully (19 jobs)". `grep -nE "sorry|native_decide|axiom"` on the file: nothing.

## Proved (1; through the contract: yes)
- herAnswerStopsHerClock, both conjuncts.
  - Her act on the fixed path (`herAnswer_fixed`): every pair of `fixedActsOf` is hers (a here, challenge, owner state or voice start is held by its sender by `payloadOk` under `.v5`, `voiceLentBy` false since `os.voiceLent = false`; an ended voice is hers since `codeEnders` gives `.voice` only `[.holder]`; a close is the sender's; an empty list gives `(.other, sender)`), so the new `sent` entry, whose `before` is the old length, stops every open challenge of the old state; and no start of hers is a challenge against her (`payloadOk`: sender ≠ person p). Contract: `judge_taken_backed`, `Backed_starts`, `Backed_ends`, `startBacked_payloadOk`, `endBacked_iff`, `step_of_taken`, `take_started`, `mem_take_started`, `idsOf_place`, `idsOf_sender`.
  - An act on a part (`herAnswer_part`): refused leaves the state (`step_of_refused`); taken starts no here, voice, challenge or owner state (`Backed_placed`: those four sit `.fixed` in `.v5`, `Sits.admits .fixed (.part n)` false), adds no `sent` entry, and her clock over `started ++ M` with such quiet items is her clock over `started` (`timedOut_append_quiet`, any table with `stopsBySetting`).
  - No new reached-state invariant was needed (nextActAt is not used).

## Proved false: none. Rule 4: 0. Rule 2: no line added to `next-edition.md`.

## Not closed (4), where each stuck (budget: 50 tool rounds spent)
- aSecondChallengeChangesNothing: not written. Plan worked by hand: a taken challenge by another sits on the fixed path, its holder is its sender (≠ p), so it answers nothing of hers and adds no pair of hers to `sent`; the new challenge ch2 can only add a firing disjunct, which the open one ch1 (from the hypothesis, not stopped) covers when ch1.stamp.time ≤ ch2.stamp.time. That needs the invariant tier 1 named: every item on the fixed path is stamped at or before `reachedOf s .fixed`, and `judgingPoint` is at or after it (law 7). The lemmas `openChallengesBy_append_quiet`, `stopped_append`, `findIdx_append_of_mem` of this file carry the rest.
- anIAmHereIsTakenWhileSheOwns: not begun (a full positive verdict).
- systemOwnsNothingAndWritesNoFact, whoMayMakeALaneIsThePolicys: not begun past tier 1's reading (tier 1's report has where each sticks).

## Rule 11
The scratch `proofs/.lake/scratch/D_Owners_Part3_2/h2.lean` was mended once by a `python3` replace in the shell, and the proof file was put in place by `cp` of that scratch (its text is the scratch's, which the judge built); the rest with Write and Edit. Nothing staged or committed.
