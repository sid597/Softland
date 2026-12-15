# B_Judging: stage 3, prove 2 (opus, high)

File: `proofs/Machine/Proofs/Ed3/B_Judging_Proofs2.lean` (namespace `Machine.Proofs.Ed3.B_Judging2`; imports `B_Judging_Proofs`).
Judge: `timeout 900 lake build Machine.Proofs.Ed3.B_Judging_Proofs2` from `proofs/`: "Build completed successfully (27 jobs)". `grep -nE "sorry|native_decide|axiom"` on the file: only the header's words. `#print axioms` not run.

## Proved (1)
- `aTakenRowMeetsEveryRule`. Contract: yes (`judge_taken_backed`, `Backed_starts`, `startBacked_payloadOk`, `judge_taken_refusal`, `refuser_none_iff`, `judge_taken_live`, `liveWith_iff`, `idsOf_place`, `idsOf_sender`; B prove 1's `policyFor_eq`, `idsOf_starts`). The tools are its own: the start with its made id is a start of `idsOf a` (`madeStarts_with`); level at least 3 (C prove 1's `level_ge3`, copied and mended for C16's `contentOf`); the judge's rows (`viewOf`: by a see the act names) against `State.rowsFor` (every see she holds): a named see that sees the part stands (`liveWith`'s standsOn conjunct), so she may see it (`maySee_of_view`), and with no rows a rule that objects to nothing objects to nothing given any rows (`objects_none_some`, the four kinds of rule). The breaker's hand argument, now in Lean.

## Proved false: none in the file. Found false, not closed as a theorem (1)
- `aTakenWriteIsWithinTheLimitInForce`: false at a reached line of the base (not only at an unreached state). History `hB` at the base (`B_Judging_Proofs2.lean`, `Break`, and `proofs/.lake/scratch/B_Judging/p2base.lean`): person 4 adds a key; person 1 lends her ownership's right on part 5 to agent ⟨4, 9⟩, kept for nobody; gives person 4 the right; the agent writes a row (root: the agent, judged at point 2 while the record had 2 points); person 4 records the agent as hers (a third point); limit 1 on part 5. Then person 4's row `row4`, stamped at 3: the core takes it (`countFor` 0); `writesCountedTo` reads `base.at 2` in the longer record, now the policy after her record, so counts the agent's row to her: 1 + 1 > 1. What shows it: `lake env lean .lake/scratch/B_Judging/p2base.lean` prints verdicts all `taken`, and `(person 4, person 4, 1, some 1, none, judged taken, taken, [(1, person 4), (2, person 1), (2, person 1), (2, agent 4/9), (2, person 4), (3, person 1)])` (countedTo, actRoot, held, limitOf, cap, answer, judge, the record's points and roots). This is `#eval` only: the theorem `_false` by `decide +kernel` on the base history was killed for memory (Lean exit 137) and is left out. A later session: a lighter history, or the evaluation split into `decide +kernel` steps on the base line.
- Cause: new (not C13: the kinds counted agree). A base act is stamped at `b.length`, a point not yet in the record (`BaseRecord.at` clamps it to the newest), and the record keeps that number; a later point makes it read another policy. Mend: the statement reads `j.root` (the root the record keeps), or the core keeps the point the verdict read.
- On the way, ruled out: a stored reaction on a lend from an agent (rootOfLend vs rootHolder): a give to a non-person is refused `.backed` (`p2lim.lean`), so the top of a chain is a person's.

## Not closed (1)
- `aTakenWriteIsWithinTheLimitInForce_false` (as a theorem): above.

## Recorded
- Rule 4: the false statement is false at a reached base line (by `#eval`, not by a theorem).
- Rule 5: `aTakenRowMeetsEveryRule`: contract yes.
- Rule 2: one line appended to `R4/next-edition.md` ("B_Judging prove 2 · stage 3 · laws 7, 43 · new"); readers' diff: no; one person and her agents: not checked.
- Rule 11: no breach known; files written with Write/Edit only.
