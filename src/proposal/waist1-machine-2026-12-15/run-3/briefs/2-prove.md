# Stage 2: prove statements (sonnet or opus, high)

Read `R3/briefs/COMMON.md`, then `R3/briefs/2-sections.md`. What to prove
is named in the sentence that started you: a section's statements, or a
list of names.

## Goal

A Lean proof for each statement, against the frozen core, in the budget.
What you cannot close in the budget is listed, not forced: a later session
takes it.

## What exists

- The statements: `proofs/Machine/Laws/X.lean`, mended and broken before
  you.
- Proofs of run 2 against the old core, often close to what is needed now:
  `proofs/Machine/Proofs/Laws/*.lean` (grep by the statement's name). They
  are not built any more; copy and mend what helps.
- `R3/core-digest.md` for definitions.

## The work

Write the proofs in new files `proofs/Machine/Proofs/Laws/X_Proofs.lean`
(more than one if long: `X_Proofs2.lean`), each importing what it needs.
A statement that is false on the frozen core: prove its negation in the
same file, as `theorem <name>_false : ¬ <name>`, and name it in the
report. A statement you cannot close is left out of the file (no `sorry`),
so that the file builds; a second session that takes the leftovers writes
the next file (`X_Proofs2.lean`) and does not touch the first. Write the
file whole, build, mend.

## The judge

From `proofs/`: `timeout 900 lake build Machine.Proofs.Laws.X_Proofs`.
No `sorry`, no new `axiom`.

## Files you may write

The new proof files named above, `R3/sections/X-prove.md`.

## Done

`R3/sections/X-prove.md` (at most 30 lines): proved, proved false, not
closed (with where it stuck), each by name.

## Budget

The minutes and tool rounds named when you were started.
