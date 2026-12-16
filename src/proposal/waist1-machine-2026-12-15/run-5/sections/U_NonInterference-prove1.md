# U_NonInterference: tier 1 (stage 3, step 4), on `Frozen: 28c5f962`

File: `proofs/Machine/Proofs/Ed4/U_NonInterference_Proofs.lean` (namespace `Machine.Proofs.Ed4.U_NonInterference`).
Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.U_NonInterference_Proofs` printed "Build completed successfully (25 jobs)", 1.8 s for the file. No `sorry`, no `native_decide`, no new axiom. `lake env lean .lake/scratch/U_NonInterference/ax5.lean`: both theorems depend on `[propext]` only.

Proved false (2):
- `nonInterference_false : ¬ Machine.Laws.nonInterference`
- `nonInterferenceForNamesNotHidden_false : ¬ Machine.Laws.nonInterferenceForNamesNotHidden`

Both by the one history of `LawsPairs/U_NonInterference.lean`, namespace `U5`, last guard (`hG9` against `hG`, person 7): lane 5 from `firstActs`, owner 1 gives everyone give (no see) on part 5, person 4 gives person 9 from it. The two lines are `ReachedWhole` under one base record, `differOnlyInHiddenUnder` and `Sent.butBefore` hold, and the second conclusion, `Line.rightsSeenBy (.person 7)`, differs. The proofs use that conclusion alone; the verdict conjunct is not reached. All checks are `decide +kernel` on the one closed history (no step ranges over histories); none died by evaluation (change 6: none).

Not closed: none.

Through the contract (rule 5): no, for both. They are closed histories, as run 4's U proofs were.

Rule 4: both are false at a state a lane reaches (not an unreached state): two reached lines of lane 5.

Cause: D6 (law 28; the giver branch of `Line.rightsSeenBy` and `endBacked`), already on `R5/next-edition.md` ("mend E (pilot) ... law 28 ... D6", both lines, and "mend U"), so no line added (rule 2: 0 lines). Tags there: in the readers' diff yes; one person and her agents reach it no; wrongly takes an act or touches a stored form no (the read) / yes (the verdict half, per the breaker's report).

Note: the earlier try (`R5/tries/nonInterference.md`) showed run 4's reaction history no longer breaks them on edition 4 (D12); the statements are false on edition 4 by D6 instead, not by D12.
