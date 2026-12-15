# S_DualSilence: prove (stage 2)

File: `proofs/Machine/Proofs/Laws/S_DualSilence_Proofs.lean` (namespace
`Machine.Proofs.SDualSilence`; imports `Machine.Laws.S_DualSilence` and
`Machine.Proofs.Silence`). Judge: `timeout 900 lake build
Machine.Proofs.Laws.S_DualSilence_Proofs` builds; no `sorry`, no new axiom
(`#print axioms` shows only propext / Classical.choice / Quot.sound).

Proved (all five, run 2's proofs of `EZSilence.lean` carried over unchanged
apart from imports, namespace, and one lemma renamed `sds_weight_split`):
- `whoCanBlock`
- `theBlockersOfWeightsAreANumber`
- `theBlockersOfTheBlockersAreTheWinners`
- `vetoesAreKeptByARemoval`
- `removingTwoSetsIsRemovingTheirUnion`

Proved false: none.
Not closed: none.
Note: one linter warning (unused simp arg `List.contains_iff_mem`, line 91), harmless.
