# U_NonInterference, prove after neon (run 5, stage 4; opus, one session for E, H, T, U)

Frozen core `28c5f962`. File `proofs/Machine/Proofs/Ed4/U_NonInterference_Proofs3.lean`
(namespace `Machine.Proofs.Ed4.U_NonInterference3`), neon's two histories from
`proofs/.lake/scratch/neon-4/CoreBugs.lean` copied; builds alone.

- Proved false, by cause, each at a reached line (two reached lines of lane 5 after
  `firstActs`), not only at an unreached state, with `seenBy`, `rightsSeenBy` and `hersToLearn`
  alike in the two lines (so apart from D6):
  - `countFor`/`liveRows`: `Bug1_LiveRows.nonInterference_false_by_liveRows`,
    `Bug1_LiveRows.nonInterferenceForNamesNotHidden_false_by_liveRows`.
  - `actRoot` across parts: `Bug2_ActRootHijack.nonInterference_false_by_actRoot`,
    `Bug2_ActRootHijack.nonInterferenceForNamesNotHidden_false_by_actRoot`.
  By `decide +kernel` on closed histories, not through the contract. LawsCheck keeps D6's
  `_false` as each statement's witness and names these in its line.
- Lines added to `R5/next-edition.md`: "after neon U" (two). Steps that died by evaluation: none.
