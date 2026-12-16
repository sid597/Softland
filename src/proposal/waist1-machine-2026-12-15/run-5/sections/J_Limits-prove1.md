# J_Limits, stage 3 prove, tier 1 (run 5, frozen core 28c5f962)

File: `proofs/Machine/Proofs/Ed4/J_Limits_Proofs.lean` (namespace `Machine.Proofs.Ed4.J_Limits`).
Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.J_Limits_Proofs` printed "Build completed successfully (25 jobs)". No `sorry`, no `native_decide`, no new `axiom` (`#print axioms` on four theorems: propext, Classical.choice, Quot.sound only). Budget: over on minutes (Lean runs of 70 s while a symbolic `rfl` was tried), within on tool rounds.

## Proved
- `anActOverTheCeilingIsRefused`: through the contract (`judge_taken_refusal`, `refuser_none_iff`): yes. Copied from Ed3, builds on the frozen core unchanged.
- `aSettingAboveTheCapIsKept_point1`: by `rfl`. Contract: no.
- `aSettingAboveTheCapIsKept_point2`: through the contract (`judge_eq`, `refusedLive`, `backedOk`, `refusal`): yes. Mended: `polOf` now reads `(base.at n).atDeploy s` and `Policy` has more fields (`pol_cap_eq`, `polOf_eq`, `judge_cap_congr` restated on `polOf`).
- `aSettingAboveTheCapIsKept_point4`: by `Line.step`, `take` and `limitOf`: contract no (copied, builds unchanged).

## Proved false
- `aRaisedCeilingChangesNoVerdictUnderTheOld_false` (part 2, by the breaker's `hRaise`): cause "mend J · law 49" (new); line appended to `R5/next-edition.md`, since the existing line did not hold this case. Proof: two `decide +kernel` of the verdicts of the two folds (`raise_verdicts_16`, `raise_verdicts_20`) from the pairs' reached-by-deploy line, then `List.append_cancel_left`. Contract: no. **Rule 4: false at a reached line**, not only at an unreached one: the pairs' line starts from `Whole.begin jD` (not a reached start from edition 4), so I re-ran the same history from `Whole.empty` and `firstActs` (lane 5 made at base point 4, ids picked at lane 5): `[taken, refused .code, taken]` under 16 and `[taken, taken, refused .limit]` under 20, `pointsExist` true under both (checked by `#eval`, `proofs/.lake/scratch/J_Limits5/f4.lean`).

## Not closed (by name, left out of the file)
- `aSettingAboveTheCapIsKept` (the whole statement): points 1, 2 and 4 are proved above as named theorems. **Point 3** (numbers are not read) needs the judge carried through an act whose starts differ only in `.num` payloads: `payloadOk`, `startBacked`, `liveWith`, `idsOf`, `levelAt`, the refuser's `limitObjects`/`ruleObjects`, and the many readers of `.payload` (Core.lean 866 to 2558), with `contentOf` for the voices; not begun beyond reading them, no counterexample seen. **Point 5** is not closed either: run 4's witness lane ran beside `Whole.begin` (not a reached start from edition 4). I rebuilt the fixture from `Whole.empty` and `firstActs` (lane 5's four acts with ids picked at lane 5 and base stamp 4; then the base's hand voice on `seat1`/`state1`, the hand, and the cap `c`): for `c = 3` all 9 base verdicts and the lane's four are taken, `pointsExist` is true, and the limit `aH n` at base point 6 is taken for `n` = 9 and 4 (`#eval`, `f2.lean`). The fixture, with the lemmas that are c-free (`lanes_run_base`, `pointsExist_append`, `pointsExist_base`, `pointsExist_P`, `line5G`, `reached_G`) is kept as a comment in the file and whole in `proofs/.lake/scratch/J_Limits5/with-point5-fixture.lean`.
- `theCodeHoldsNoLifetimeTotal` (not stuck; I did not reach it): run 4's `_false` does not hold on the frozen core (D11, `countHeld := true`; `LawsPairs` J4 `hLife` is `[T, T, T, T, T, T, T]`). Point 2 is run 4's `theCodeHoldsNoLifetimeTotal_point2` through `refuser_code_iff`, not copied here. Points 1 and 3 need the invariant of `R5/tries/theCodeHoldsNoLifetimeTotal.md` (ids of `started` distinct, every id of `ended` a started item that is not a row), by `reached_of_step`, which no proof of `Reached_Proofs.lean` gives yet.

## Steps that died by evaluation (change 6)
- With the cap `c` free, `(bG c).length = 7`, `cap_G` and `answer_G` (`rfl` on `Whole.run` over the base's three acts after `firstActs`): timeout at `maxHeartbeats` 2000000 (about 30 s each), not tried again. They need the congruence of the judge under a change of `.num` payload (the cap act `capH c` against `capH 0`), the same lemma as point 3, so the base's record can be read without running the judge at a free `c`.
- Everything with `c` concrete runs by `decide +kernel` in under a second (`raise_verdicts_16`, `raise_verdicts_20`).

## Recorded
- Rule 5: contract yes for `anActOverTheCeilingIsRefused` and `_point2`; no for the others.
- Rule 2: one line added to `R5/next-edition.md` (part 2 of the raised ceiling, cause "mend J · law 49").
- Rule 4: one statement proved false, at a reached line (checked by `#eval` from the empty machine).
- Run by shell, not the Edit tool, against rule 11: two small scratch edits (`sed -i` on `f2.lean`, and a python rewrite of three lemmas in the proofs file before the Edit tool took over).
