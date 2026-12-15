# S_DualSilence: stage 3, prove 1 (tier 1)

File: `proofs/Machine/Proofs/Ed3/S_DualSilence_Proofs.lean` (namespace `Machine.Proofs.Ed3.S_DualSilence`).
Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.S_DualSilence_Proofs` gave "Build completed successfully (17 jobs)". `grep -nE "sorry|native_decide|^axiom"` finds only the header comment's words. `#print axioms` of three of them: `propext`, `Classical.choice`, `Quot.sound` only.

Proved (all five, run 3's proofs of edition 2 copied; none of S's statements or definitions changed, so no mend was needed):
- whoCanBlock, theBlockersOfWeightsAreANumber, theBlockersOfTheBlockersAreTheWinners, vetoesAreKeptByARemoval, removingTwoSetsIsRemovingTheirUnion

Proved false: none. Not closed: none.

Contract (rule 5): no for all five. Each is said of a family (`Family`), with no state, table, judge or line, so the contract (`Machine.Contract`) has nothing to carry; they go through `Machine.Proofs.Silence` (run 1's lemmas on `Family.silence`), which `Core.lean`'s `Family` definitions did not change.

Rule 4: no statement was proved false, so none at an unreached state. Rule 2: no line added to `next-edition.md`.
