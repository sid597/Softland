# B_Judging, stage 3 prove, tier 1 (run 5, frozen core 28c5f962)

File: `proofs/Machine/Proofs/Ed4/B_Judging_Proofs.lean` (namespace `Machine.Proofs.Ed4.B_Judging`), from `Ed3/B_Judging_Proofs` and `…Proofs2`, mended.
Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.B_Judging_Proofs` printed "Build completed successfully (25 jobs)". No `sorry`, no `native_decide`, no new `axiom` (`#print axioms` on the seven theorems and `taken_write_core`: propext, Classical.choice, Quot.sound only). Budget: over on minutes, about 65 of 80 tool rounds.

## Proved (7; contract yes/no)
- `theBaseJudgesAnActByItsNewestPolicy` (D10, stamp `b.length - 1`): contract yes (`stamp_base_le_judgingPoint`), plus `lastIsPolicy` by induction over `ReachedBase` from `Whole.empty`.
- `aBasePointCountsTheActsThatChangeThePolicy`: no (`baseStep` unfolded; `baseStep_split` on the new stamp).
- `anIdComesFromItsSenderAndItsCause`: yes (`judge_taken_backed`, `Backed_iff`; the conjunct index moved by one, the new `!= .everyone`).
- `nobodyElseUsesHerIds`: no (`Line.answer`, `Line.step`), copied unchanged.
- `anIdIsMadeForItsLane` (D2): no. Shorter than run 4's: the gate in `Line.answer` says it, no record invariant (`LaneKept` is kept commented).
- `aGlobalRuleLooksOnlyAtTheAct` (D2): yes (`Backed_starts`, `startBacked_iff`, `inBase` read from `nextAct_line`, new, a reached line says `.base` or `.lane n`).
- `aTakenRowMeetsEveryRule`: yes (`judge_taken_refusal`, `refuser_none_iff`, `startBacked_payloadOk`); `rowsFor a` is now `viewOf`'s rows (D15), so the old `maySee_of_view` is not needed.
New helpers: `policyFor_eq` restated (`polOf = (policyFor …).atDeploy s`, with `_ways/_agents/_cap/_globalRules`), `level_ge` (run 4's `level_ge3` for any start that is not an owner state: row 3, given, lent, release 2), `taken_write_core`.

## Proved false: none.

## Not closed (left out of the file, no `sorry`)
- `aTakenWriteIsWithinTheLimitInForce` (mine from the stuck, cause map section 2 row 1). **Half done:** `taken_write_core` (contract: `judge_taken_refusal`, `refuser_none_iff`, `limitObjects`, `level_ge`) gives, for a taken write in a part, `countFor … + counted starts ≤ limitInForce`; D10 and D11 make it the core's honest count. The statement says it of `writesCountedTo`, read from the record. What is missing (the route's "one invariant" is four): (1) for each started item `it` and the taken record entry `j` that started it, `it.root = countedTo (b.at j.point.base) started j.act` (the item keeps `actRoot` at its step; needs `j.point.base < b.length` at the time, so `b.at` reads the same later: `Reached_Proofs.BaseRecord.at_append` has the append half; the point-existed invariant is not proved); (2) started ids differ (`startedIdsDiffer`, stated, not proved), so `find` on the later state finds the same item; (3) `countedTo = actRoot` needs, for a run or reaction, that the top of a lend chain is held by a person (`rootOfLend` gives `none` for another holder, `rootHolder` gives it), the same invariant as I_Beside's `aHoldIsMadeOnlyByUploading`; (4) `countedTo` takes `holder == sender` where `stood` takes `heldBy` (equal for non-persons). With (1) to (4), `writesCountedTo ≤ countFor` is a `List.length_filter` monotone step (the `none` branch of the record read is `it.root == root`, as `countFor`). I did not try `decide` on a history (change 6): none died by evaluation.
- `anActComesThroughALiveSignInWay`: run 4's proof does not build (commented in the file). Needs: the first item a reached base starts is a key (so `firstOwner = none` with the first-key act means `started = []`), by `reachedBase_inv`; then `Backed_deploy`/`Backed_iff` as run 4. Believed true.
- `anActStandsOnlyOnRightsSheHolds`: not proved, and **probably false or weak on the frozen core, worked by hand, not checked in Lean**: `liveWith` now passes an item held by everyone (D6) but `namesAsHers` does not (its first clause, taken, then fails for an act that stands on a give to everyone), and `namesSee` (D13) replaces `seesItem` in clauses 3 to 5 (it needs `namesSee ⇒ seesItem`). The mend marked it unchanged. No line added to `next-edition.md`, since no Lean shows it.
- `aVerdictReadsHerStandingOnlyFromTheIdsItNames` (mended, so no `_false`): not begun. Needs the judge carried through `started ++ [it]` for an item of hers that no named id reads: the congruence the stuck tier needs for `aStoredRuleCanOnlyRefuse`.

## Recorded
- Rule 4: no statement proved false.
- Rule 5: contract yes for 4 (`theBaseJudges…`, `anIdComesFrom…`, `aGlobalRule…`, `aTakenRow…`), no for 3.
- Rule 2: no line added to `R5/next-edition.md`.
- Change 6: no step died by evaluation. Rule 11: one scratch file under `proofs/.lake/scratch/B_Judging5/` was written with a shell heredoc (the axiom check); nothing else.
