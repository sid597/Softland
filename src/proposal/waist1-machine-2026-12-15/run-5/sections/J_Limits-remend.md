# J_Limits, stage 3 second mend (run 5, frozen core 28c5f962)

Breaks taken: 1 (`J.aRaisedCeilingChangesNoVerdictUnderTheOld`, weak, checked in Lean by the breaker).

| Break | Outcome | What changed |
|---|---|---|
| `aRaisedCeilingChangesNoVerdictUnderTheOld` | **mended** | Part 2 drops "every act of the history is within the old ceiling": from any line, any history folds to the same line under the raised ceiling. Part 1 keeps its words. |

Why: law 49 ("never lowered while an edition that took more is read") protects what an edition took when its record is read. An edition's record keeps the acts it refused in the code's name (`Line.step` keeps every judged act), and the old hypothesis left out exactly those records. With it gone, part 2 is **false on the frozen core**. The breaker's history `hRaise` shows it (owner 1 alone: a 17-thing limit of 0, then a row; `[T, refused .code, T]` under 16, `[T, T, refused .limit]` under 20). The doc comment says so and names the history, so its prover proves `_false`.

Pairs (`LawsPairs/J_Limits.lean`, J4, run 5): `bigLim` and `hRaise` are added. The guards check, under `Table.v5` and `Table.v3`: `ok` under both ceilings; the two records above; and, from the reached line after `h0`, that the two folds differ while 16 ≤ 20 holds. Together they show the mended part 2 catches the breaker's history. The old guard "outside the statement" (a row of 17 things) is reworded as a case part 2 now covers.

Judge, from `proofs/`: `timeout 900 lake build Machine.Laws.J_Limits Machine.LawsPairs.J_Limits` printed "Build completed successfully (19 jobs)". The only warning was an unused simp argument in the frozen `Reached.lean:283`, which is not mine.

For the runner (I did not write it, because the brief does not list the file): the line "mend J · law 49 · new" in `R5/next-edition.md` needs this case. Its last tag reads "no". Across the two tables, the read under the raised ceiling takes an act that was refused and refuses a row that was taken. The breaker gives the tags for this case.

Another reading I did not take: part 2 could say only "every act the edition took stays taken". I kept whole-line equality ("read the same", the comment's own words), because the breaker's history breaks both readings.

## Recorded (rule 7)

J_Limits, second mend: breaks checked in Lean 1. Mended 1, marked core 0, for the arbiter 0.
