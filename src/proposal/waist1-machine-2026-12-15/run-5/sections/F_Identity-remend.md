# F_Identity: the second mend (stage 3, step 3), on `Frozen: 28c5f962`

Breaks taken: one, the breaker's checked break (`F_Identity-break.md`).

| Break | Kind | What was done |
|---|---|---|
| theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay | core | kept as the law's and marked: its words unchanged; its doc comment (`proofs/Machine/Laws/F_Identity.lean`, after "Claimed for `Table.v5`.") now says "False on the frozen core (breaker, checked in Lean)", names the history `hBefore` then `rxRow` of `proofs/.lake/scratch/F_Identity/break5-thm.lean` and its theorem `R5FBreakThm.…_false`. Its prover proves `_false` and writes the line for `R5/next-edition.md` |

Why core and not weak (read, not re-run): law 23, "The gate takes that outcome
only in the base"; the act is taken in lane 5 and its outcome is kept in the
lane's record. The statement says the law's sentence, so it keeps its words.
The other reading (a stored reaction signs in through nothing) would add a
hypothesis the law does not hold; I do not take it, so nothing for the arbiter.

Pairs: unchanged (no statement's text changed).

The judge, from `proofs/`:
`timeout 900 lake build Machine.Laws.F_Identity Machine.LawsPairs.F_Identity`:
"Build completed successfully (19 jobs)"; the one warning is in frozen
`Reached.lean:283` (unused simp argument), as at the first mend.

## Recorded (rule 7)

Of the breaker's checked breaks (1): mended 0, marked core 1, to the arbiter 0.
