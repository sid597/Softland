# J_Limits, stage 3 prove, tier 2 (run 5, frozen core 28c5f962)

Asked: `aSettingAboveTheCapIsKept`, `theCodeHoldsNoLifetimeTotal`. File: `proofs/Machine/Proofs/Ed4/J_Limits_Proofs2.lean` (namespace `Machine.Proofs.Ed4.J_Limits2`; it imports tier 1's file).
Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.J_Limits_Proofs2` printed "Build completed successfully (27 jobs)". No `sorry`, no `native_decide`, no `axiom` (grep of the file); `#print axioms` on the four theorems below gives propext, Classical.choice, Quot.sound only (`proofs/.lake/scratch/J_Limits/ax2.lean`, run with `lake env lean`).

## Proved (parts, as named theorems; neither asked statement is closed whole)
- `startedIdsDiffer_v5` and `everyEndedIdIsOfAStartedItemNotARow_v5`: the two invariants of `Reached.lean` (change 2) that the try named, for `Table.v5`, proved together (`IdsInv`) by `reached_of_step`. The step goes through the contract: yes (`Line.step_state`, `judge_taken_iff`, `refusedLive_eq_false_iff`, `liveWith_distinct`, `liveWith_starts_new`, `Backed_ends`, `endBacked_iff`, `take_started`, `take_ended`). A row has no ender in `Table.v5` (`codeEnders_row`), and what `usedBy` ends is a voice or an item with a right (`rightOn` is none for a row). Others may use them.
- `theCodeHoldsNoLifetimeTotal_point1`: through the contract: yes (`judge_refused_limit_iff`, `refuser_limit_iff`, `limitObjects`, tier 1's `polOf_eq`), with the two invariants and `everyItemHasItsShape_v5` (a given, lent or release sits in no slot, so `stands` reads `chainLive`, which reads `ended`). `n` is `min` of the two where both are set. `countFor_le`: what the core counts is among the things standing in the part.
- `theCodeHoldsNoLifetimeTotal_point2`: run 4's, through `refuser_code_iff`: contract yes.

## Proved false
None.

## Not closed (left out of the file)
- `theCodeHoldsNoLifetimeTotal`: point 3 only (points 1 and 2 above). Needs a reached lane with no limit in a part and no cap, and an induction on `n` over `Line.step` of a row, and of a give then its end, of one person: a lemma that the judge takes such an act at any state of that lane's form (liveWith with ids fresh by `v`, `Backed` of a row or give on her ownership, the refuser's limit branch false when `limitInForce = none`, the rules none, level). Not begun in the budget. The try's guards (n in 0, 1, 3, 12, by evaluation) still stand; no counterexample.
- `aSettingAboveTheCapIsKept`: points 3 and 5 (1, 2, 4 are tier 1's). Not begun in this tier: point 3 needs the judge's congruence under a change of `.num` payloads in starts (every reader of `.payload` in `Core.lean`, `contentOf` for voices); point 5 needs the same lemma to read the base's record at a free cap `c` (tier 1's `cap_G`/`answer_G` died by evaluation, see below).

## Steps that died by evaluation (change 6)
None in this tier. Tier 1's (`bG c` at a free `c` by `rfl`, maxHeartbeats) was not tried again; it needs the `.num` congruence above.

## Recorded
- Rule 4: nothing proved false.
- Rule 5: contract yes for `theCodeHoldsNoLifetimeTotal_point1`, `_point2` and both invariants.
- Rule 2: no line added to `R5/next-edition.md` (nothing false).
- Rule 11, against it: one `sed -i` on my own proof file (qualifying `polOf_eq`, renaming deprecated `if_false`), and one shell heredoc that wrote an empty file `proofs/.lake/scratch/J_Limits_ax.lean` (outside `scratch/J_Limits/`; left, not removed).
