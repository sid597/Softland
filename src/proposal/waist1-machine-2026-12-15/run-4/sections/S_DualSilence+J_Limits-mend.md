# S_DualSilence and J_Limits: stage 3, mend

Judges, from `proofs/`: `timeout 900 lake build Machine.Laws.J_Limits Machine.LawsPairs.J_Limits`: "Build completed successfully (19 jobs)", first run. `timeout 900 lake build Machine.Laws.S_DualSilence Machine.LawsPairs.S_DualSilence`: "Build completed successfully (15 jobs)". No proofs.

Form (J): the next act at a reached line is `Machine.Laws.nextActAt` (`NextAct.lean`, imported, no other defined); a lane line is `ReachedLane`; table `Table.v5`, except where the law speaks of the code itself.

## S_DualSilence: unchanged, file and pairs

| Statement | Row |
|---|---|
| whoCanBlock | unchanged: said of every monotone family; it names no state and no table (laws 17, 18, section L speak of the family of winning sets) |
| theBlockersOfWeightsAreANumber | unchanged: every weighted family that can reach T; no state |
| theBlockersOfTheBlockersAreTheWinners | unchanged: every weighted family; no state |
| vetoesAreKeptByARemoval | unchanged: every monotone family; no state |
| removingTwoSetsIsRemovingTheirUnion | unchanged: every family; no state |

Pairs already run the machine (`offVia` over `lane311`, `hVeto` over `lane3111`, `.v3`, hand-made lanes): kept as older guards. None of S is among the 39; no fault or fifth-pass change falls in S.

## J_Limits

| Statement | Row |
|---|---|
| anActOverTheCeilingIsRefused | changed in its comment only: Lean kept; said of every state and every table (law 49, "the code holds ceilings on one act": the ceiling reads the act alone); the pending P18 mark dropped, settled by law 59 (standing read only from the ids the act names, so they are counted) |
| aSettingAboveTheCapIsKept | changed: of `nextActAt .v5` (and `ReachedLane .v5` for "kept"), table `.v5`; new point 3: the act's numbers are not read (any `f` on its `.num` payloads gives the same verdict); "kept" reads the line (`Line.answer … = .judged .taken`, `Line.step` from the reached line); point 5 "taken" now of a reached lane under a base whose record holds the cap and whose part already holds a row (neon's "existential" row 79, half answered) |
| theCodeHoldsNoLifetimeTotal | changed: point 1 of `nextActAt .v5`, and the count that `n` must pass is what stands in the part now (started there, not ended), so a lifetime count is no witness (K270's statement half, law 51); point 2 kept, of every code and view ("the code holds no lifetime total" speaks of the code, whatever a lane holds); point 3 turned: one reached lane fixed before `n`, then every `n` rows taken (run 3's form chose the state after `n`, so a bound read from the state passed) |

Said of every state (rule 4): anActOverTheCeilingIsRefused (law 49's "the code holds ceilings on one act"); point 2 of theCodeHoldsNoLifetimeTotal (law 51's "the code holds", of the code's refuser, which takes no state); point 1 of aSettingAboveTheCapIsKept is the table's data, no state.

The 39 (rule 6): none in J or S (`3-sections.md`: J's three and S's five were not proved false; `R4/cause-map.md` has no row for them).

Faults: K270's statement half in theCodeHoldsNoLifetimeTotal (point 1's count; point 3's order of quantifiers). K262 in every J statement but the ceiling. No fifth-pass change falls in J or S.

New statements: none. New definitions: none.

Pairs (`LawsPairs/J_Limits.lean`): run 3's guards kept as older guards; new namespace `Machine.LawsPairs.J4`: histories from a `Deploy.ok` deploy at lane 5, each with `ok t h`, under `.v5` and `.v3`. Ceiling: 16 things taken, 17 refused `code`. Cap: the base takes a voice and a cap of 1 by T (`setCap`), the lane takes owner 1's limit of 9 over a part with a row, keeps 9, and refuses the next row by the cap; person 4's limit refused `live`; 9 and 0 judged alike; kept through a row and a limit on part 6, replaced by a limit on part 5. Point 5's hypotheses checked together on the reached line before the limit. Lifetime: 0, 3 and 30 rows taken with no limit and no cap; with a limit of 2 the third row refused, and point 1's count passes 2.

What the core still needs (one line in `R4/next-edition.md`): `countFor` counts things started and ended since (`countHeld := false`): limit 2, give, end, give, end, give: the third give is refused `limit` with only the limit standing in part 5 (guard `hLife` in J4, run in the judge's build; also `proofs/.lake/scratch/S_DualSilence+J_Limits/probe.lean` with `lake env lean`). So point 1 of theCodeHoldsNoLifetimeTotal is false on the frozen core: "the core is wrong", checked in Lean.

Assumed, not checked: that reading "lifetime" as "counts what was ended since" is what K270 asks (a row taken over by a later row is not ended, so the statement does not say whether it counts; section L's "what a limit may count" stays pending); that a universal "an owner's limit is taken" is left out rightly (a whole verdict also reads sign-in, signatures, ids and close; points 2, 3 and 5 say the cap and the number are not read and one reached case is taken).

Breach to note: the import `Machine.Laws.J_Limits` was added to the pairs file with `sed -i`, not the Edit tool; one line.
