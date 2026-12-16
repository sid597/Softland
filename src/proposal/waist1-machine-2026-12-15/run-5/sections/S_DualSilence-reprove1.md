# S_DualSilence, reprove tier 1 (contract road)

File: `proofs/Machine/Proofs/Ed4/S_DualSilence_Proofs.lean`, namespace `Machine.Proofs.Ed4.S_DualSilence`. Frozen core `28c5f962`.
Judge: `cd proofs; timeout 900 lake build Machine.Proofs.Ed4.S_DualSilence_Proofs` -> "Build completed successfully (11 jobs)". No `sorry`, `native_decide` or new axiom; `#print axioms` of the five theorems gives only propext, Classical.choice, Quot.sound (scratch `proofs/.lake/scratch/C_StoredCode/Axioms.lean`).

Brought back (5 of 5): whoCanBlock, theBlockersOfWeightsAreANumber, theBlockersOfTheBlockersAreTheWinners, vetoesAreKeptByARemoval, removingTwoSetsIsRemovingTheirUnion. No statement's text changed; no proof step changed.

- Contract: no for all five (they read only `Family`, `weightOf`, `blockersT`, which the mend did not change).
- The one move: run 4 imported `Machine.Proofs.Silence`, which imports `Machine.Proofs.Basic`, and `Basic.lean` fails on the frozen core (errors at lines 122 and 265, outside this file). The five `weightOf` lemmas used (`foldl_weights`, `weightOf_cons`, `weightOf_congr`, `weightOf_le_total`) are copied into the file with their text, so the file imports only `Machine.LawsDefs`. A line is added to `R5/next-edition.md`.
- Proved false: none. Not closed: none. Sent to the full road: none.
- Recorded (change 3): 5 came back without a mend of their text, 0 through a contract lemma, 0 to the full road.
