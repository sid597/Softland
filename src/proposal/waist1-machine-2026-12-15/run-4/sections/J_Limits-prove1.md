# J_Limits: stage 3, prove 1 (tier 1)

File: `proofs/Machine/Proofs/Ed3/J_Limits_Proofs.lean` (namespace `Machine.Proofs.Ed3.J_Limits`).
Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.J_Limits_Proofs` gave "Build completed successfully (23 jobs)". No `sorry`, no `native_decide`, no `axiom` in the file. `#print axioms`: the ceiling, point 2 and point 4 use `propext`, `Quot.sound` (and `Classical.choice` for two); `theCodeHoldsNoLifetimeTotal_false` only `propext`.

Proved:
- anActOverTheCeilingIsRefused: contract yes (`judge_taken_refusal`, `refuser_none_iff`, `codeObjects`, `idsOf_*`).
- theCodeHoldsNoLifetimeTotal_false (`¬ theCodeHoldsNoLifetimeTotal`): by its first point, at the reached line of `LawsPairs/J_Limits.lean` J4 `hLife` (limit 2, give, end, give, end, third give refused `limit`; `ReachedLane` by `decide +kernel` on `Deploy.ok` and `pointsExist`). Contract no (evaluation). Cause: K270's line already in `next-edition.md` ("S_DualSilence+J_Limits mend", `countFor` counts what was ended). It is false at a state a lane reaches (one owner alone), not only at an unreached one.
- Of aSettingAboveTheCapIsKept, as named pieces (the statement itself is not in the file): `_point1` (the table: rfl), `_point2` (cap not read; contract yes: `judge_eq`, `refusedLive`, `backedOk`, `refusal`, `judgingPoint_idsOf`), `_point4` (kept; contract yes: `Line.step_state`, `take_started`).
- Of theCodeHoldsNoLifetimeTotal, `_point2` (the code's refusal reads no view; contract yes: `refuser_code_iff`). Its point 3 was not looked at (the statement is false by point 1).

Not closed:
- aSettingAboveTheCapIsKept: point 3 (the number is not read) not begun: needs the judge's reads of a limit start's payload shown to stop at `.num _` (`payloadOk`, `namingOk`, `contentOf` under the timer-on shape, `startBacked` over `madeStarts`), by the contract's `refusedLive_eq_false_iff` and `Backed_iff`; point 5 (a reached lane for every cap `c`) stuck: the cap act's voice names `contentOf` of the act, whose code holds `c`, and the base's `tBacked` compares it with itself, which `decide +kernel` cannot do for a free `c` (`Nat.beq c c` does not reduce). It wants `simp` through `Whole.run` with `beq_self_eq_true`, or a lemma that the digest compares equal. Both are true by the guards of `LawsPairs/J_Limits.lean` J4 for c = 0, 1.
- Neither is false that I know: no counterexample was sought.

Rule 4: one statement proved false, at a reached line. Rule 2: no line added to `next-edition.md` (K270's is there). Rule 11: I changed two scratch files (`proofs/.lake/scratch/S_DualSilence+J_Limits/j1.lean`, `j2.lean`) with `python3` in the shell, not the Edit tool; nothing else outside my file and reports.
