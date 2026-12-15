# G_PartsReading, prove after neon (run 4, stage 4; opus, a fresh session)

Only: the three statements the mender after neon changed
(`R4/sections/G_PartsReading-after-neon.md`). All three were proved before in
`proofs/Machine/Proofs/Ed3/G_PartsReading_Proofs.lean` (tier 1) and, as the
brief that started me said, their proofs were mended there in place; no
`_Proofs3.lean` was written.

## Proved (3 of 3)

- `replacesNamesARowOfItsCellAndNeedsSee` (laws 39, 59). The new last
  conjunct comes from the item `namesHers`'s see test already gave: it is in
  `stood`, so its id is in `a.standsOn`, `find` gives it, its holder is the
  sender, and `rightNow … a.place = some q` with `seesPart q`. Contract: yes
  (`judge_taken_live`, `liveWith_iff`, `judge_taken_iff`,
  `refusedLive_eq_false_iff`).
- `aReceiptIsReadByItsSenderAndTheOwners` (laws 40, 60). Old conjunct: the old
  proof. New conjunct: `actRoot_of_nobody` (sender `.agent n`, `find?` none,
  so the root is `.agent n`), then `step_record` and the filters of
  `Line.seenBy` / `Line.seenByParty` (in the party read the root and the
  sender are both the agent, two equal disjuncts). Contract: no (unfolds
  `Line.step`, `actRoot`, the two reads).
- `whatJudgesAWriterIsHersToLearn` (laws 36, 40). Conjuncts 1–2: the old proof
  (2 now the lemma `whatJudgesAWriterIsHersToLearn_2`). Conjunct 3:
  `at_length_of_newest` (`b.length ≤ n + 1 → b.at b.length = b.at n`, by
  `min` and `omega`), then `rfl`. Conjunct 4: conjunct 2 with `b' = b`; the
  cap and global rules do not depend on the line. Contract: no.

## Proved false

None (the mender expected all three true; none is).

## Not closed

None. LawsCheck's list is unchanged: nothing of G is listed.

## Lines added to `next-edition.md`

None.

## The judge

From `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.G_PartsReading_Proofs`
gave "Build completed successfully (19 jobs)"; `timeout 1800 lake build
Machine.Proofs.LawsCheck` gave "Build completed successfully (133 jobs)".
No `sorry`, no `native_decide`, no new `axiom` (LawsCheck checks the axioms).
Scratch: `proofs/.lake/scratch/G_PartsReading/T1.lean` (a trace of the party
read's goal, not kept in the build).
