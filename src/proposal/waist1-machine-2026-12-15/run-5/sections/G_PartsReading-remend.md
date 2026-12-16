# G_PartsReading, run 5 stage 3, second mend (on `Frozen: 28c5f962`)

Judge, from `proofs/`: `timeout 900 lake build Machine.Laws.G_PartsReading Machine.LawsPairs.G_PartsReading`
-> `Build completed successfully (19 jobs)`, exit 0 (log `proofs/.lake/scratch/G_PartsReading/build2.log`; one warning, in `Reached.lean`, not ours).
Pairs: namespace `G5R` at the end of `LawsPairs/G_PartsReading.lean`, one `#guard` per break on the breaker's history. No core file touched; no line for `next-edition.md`.

## The breaks (five statements, seven breaks, all `weak`)

- `aWriteThatNamesNoRowIsTaken` (breaks 1, 3): **mended**. Gains `st.holder = a.sender.who` (law 23: everyone and `:system` hold no row; D9) and `a.sender.deploy = false` (laws 23, 31: "a live sign-in way" is an outcome naming a way, not the deploy). Pair: `rGev` (row held by everyone) and `rGdep` (deploy outcome, way 7 beside it) refused `.backed`, each failing one new hypothesis; `rG` meets both and is taken.
- `aStaleWriteIsRefusedByDefault` (breaks 2, 4): **mended**, second half, the same two hypotheses; same pair.
- `aReceiptIsReadByItsSenderAndTheOwners` (break 5): **mended**. Two conjuncts added: for every receipt `j` of the line after the step, party `w` (and person `p` by `seenBy`) reads `j` iff `w` sent it, or it is an agent's act counted to `w` (`j.root`), or `w` owns now. `j.root` carries law 60's person: the first conjunct (record only grows by the appended receipt) and the existing newest-receipt conjunct pin it through the base. Pair: person 4's refused row, an older receipt after the owner's give, read by her and owner 1, not by person 9 or everyone.
- `aReadGivesBasedOnBack` (break 6): **mended**. Adds: every receipt the line held before the step is read by its sender after it, as kept (`:based-on` and all). Pair: her row's `[(999, 3)]` comes back after a later act. Checked in Lean as true of the core: `older_read`, `proofs/.lake/scratch/G_PartsReading/R5Remend.lean` (no error on it, `R5Remend.out`).
- `theCodeDoesNotCheckBasedOn` (break 7): **mended**. Said of the line: under an id the line does not hold, `l.answer (a.withBasedOn f) = l.answer a` and the state after the step is the same; the judge conjunct kept. Pair: `:based-on` naming 999 (never started) leaves answer (taken) and state equal. Checked in Lean: `answer_fresh`, `step_fresh` in `R5Remend.lean`, no error on them.

## Rule 7

Of the breaker's 7 checked breaks (5 statements): 7 mended, 0 marked core, 0 to the arbiter.

## What shows it, and what was assumed

- The build log above; `R5Remend.out` (its one error is in `every_receipt`, a scratch lemma for the new receipt conjunct left unfinished; that conjunct is the core's filter predicate, worked by hand: `j ∈ l.record`, so membership in `l.record.filter p` is `p j`, and `p` is `owner || sender == w || (agent && root == w)`).
- Assumed, not checked: that the Ed3/Ed4 proofs of the five statements carry over; the prover takes the new forms. The "form" of `:based-on` (two numbers under one id; the breaker's by-hand note) was not a checked break and is untouched.
