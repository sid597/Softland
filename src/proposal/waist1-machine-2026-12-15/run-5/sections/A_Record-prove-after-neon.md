# A_Record, prove after neon (run 5, stage 4)

Frozen core `28c5f962`. File: `proofs/Machine/Proofs/Ed4/A_Record_Proofs3.lean`
(namespace `Machine.Proofs.Ed4.A_Record3`).

- Proved: `everyJudgedActIsKept` (the old proof, clause 2 split on the three
  cases of the new cause test; contract: no, it unfolds `Line.answer`, as before).
- Proved: `aVerdictReadsOnlyThePersonsItNames` (the old `judge_reads`, with
  `draft_congr3` on `Act.readsItsMakersByLaw3`: the draft's pairs read the
  sender's rights to make lanes only for an agent whose lane's first owner
  state is its own, which the new test names; contract: yes, `judge_eq`,
  `backed_congr`, `refuser_eqW`). Not false on the core.
- Proved false: none. Not closed: none.

Taken out of `A_Record_Proofs.lean` (put in block comments, each marked):
`everyJudgedActIsKept`, `sameByLaw3_idsOf`, `judge_reads`,
`aVerdictReadsOnlyThePersonsItNames`.

Steps that died by evaluation: none.
