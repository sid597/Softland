# G_PartsReading, prove after neon (run 5, stage 4)

Frozen core `28c5f962`. File: `proofs/Machine/Proofs/Ed4/G_PartsReading_Proofs3.lean`
(namespace `Machine.Proofs.Ed4.G_PartsReading3`).

- Proved: `replacesNamesARowOfItsCellAndNeedsSee` (the old proof, with
  `stands_of_taken` for the new clause). Contract: yes (`judge_taken_live`,
  `judge_taken_backed`, `liveWith_iff`).
- Not closed: `anActHasOnePlace`. Clauses 2 and 3 are proved as
  `anActHasOnePlace_2` (the old proof) and `anActHasOnePlace_3` (through A's
  `step_cases` and `judgingPoint`'s two branches; contract: no). Clause 1
  needs: every kind that sits at the policy or a person's record is base-only
  in `Table.v5` (so `Backed` refuses its start in a lane), and an answer for an
  act with ends only, placed at the policy or a record in a lane, ending an
  item that sits `.anywhere` (`placed` lets that end through). An empty act
  there is refused by `refuseEmpty` (evaluated once, then removed).

Taken out of `G_PartsReading_Proofs.lean` (block comments, marked):
`anActHasOnePlace`, `replacesNamesARowOfItsCellAndNeedsSee`.
Steps that died by evaluation: none.
