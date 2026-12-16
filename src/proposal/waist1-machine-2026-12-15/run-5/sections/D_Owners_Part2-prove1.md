# D_Owners part 2: tier 1 prove (stage 3, step 4), on `Frozen: 28c5f962`

File: `proofs/Machine/Proofs/Ed4/D_Owners_Part2_Proofs.lean`, namespace `Machine.Proofs.Ed4.DOwnersPart2`.
Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.D_Owners_Part2_Proofs` gives
"Build completed successfully (19 jobs)." No `sorry`, no `native_decide`, no new `axiom`
(`#print axioms` of the five, `.lake/scratch/D_Owners_Part2/ax.lean`: propext, Classical.choice, Quot.sound only).

Proved (5), each copied from run 4's `Ed3/D_Owners_Part2_Proofs.lean` and mended for edition 4:
- `aLimitAppliesOnlyToWritesAndGives`: through the contract, yes (`judge_refused_limit_iff`, `Backed_placed`, `startBacked_iff`; the sixth conjunct index moved).
- `onlyTheMakingOfALaneIsJudgedByThePolicy`: through the contract, yes. Changed: edition 4's `openOf` reads a lane line with no "open" as `.unmade` whatever its owner state, so `openFor = .unmade` no longer gives `unmade started line`. Both halves now take "unmade" from `Backed` (new `lane_start_backed`: a lane start in a backed act means the line is unmade and the act holds one lane start), and the second half's verdicts agree because a backed lane start forces `unmade`, which `hnot` denies. `polOf` now reads `.atDeploy s`; `e_pol` closes by `rfl`.
- `whatOnlyTakesAwayIsAtLevelZero`: through the contract, no (it unfolds `Act.level`; every kind of the new premise, voice included, is `.is 0` in `Table.v5`, `level_zero_kind`; `contentLevel` is gone with D4).
- `theBaseNeverCloses`: through the contract, yes (`lane_start_backed`, `Line.step_state`) plus the Ed4 invariants `aReachedBaseSaysItIsTheBase`, `aReachedBaseIsNeverClosed`, `whole_inv2` (invariant: the base's started holds no lane item).
- `aClosedLaneStaysClosed` (both halves): through the contract, yes (`Line.step_state`, `take_started`, `take_ended` with `usedBy`, `lane_start_backed`); the second half also uses `atMostOneLane_reached` by `reached_of_step`. New: `openOf_closed_iff`, `unmade_iff`.

Proved false: none.

Not closed (not attempted past reading; the budget went to the five above and the port of their lemmas), each stated in the form the mend left:
- `whatAClosedLaneTakes` (K341, restated): no counterexample known (`tries/whatAClosedLaneTakes.md`). Needs `State.ownersAsSaid` of a reached state as a theorem (a seat's id is no lane, so a taken removal by silence ends no lane's "open"), the `closeObjects_iff`/`levelAt_eq` step to `levelZero` or `a.level = 0`, and `removesBySilence` read with `Table.v5` where the statement says `timedOut .v3` (equal on the fields, to show). The vault-at-a-lane case now has `aReachedLaneIsALane` and `lines_say`.
- `aClosedLaneStaysReadable` (K342, restated for `Table.v5`): needs the invariant that every started given or lent that hangs has a source of kind ownership, given, lent, hand or maker (`whatHangsHangsOnAnEarlierSource`, stated in `Reached.lean`, not proved), then run 3's `stands_end_lanes` (`chainLive` unchanged by ending lane items).

Rule 4: no statement proved false. Rule 5: contract yes for four, no for one (above). Rule 2: no line added to `next-edition.md`.
Change 6: no step died by evaluation; no `decide +kernel` was used. Rule 13: what shows each claim is the build line above and the axioms output.
