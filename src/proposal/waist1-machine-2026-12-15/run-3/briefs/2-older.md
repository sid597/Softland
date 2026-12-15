# Stage 2: the older statements, proved again on the frozen core (sonnet first, then opus; high)

Read `R3/briefs/COMMON.md` first.

## Goal

The 75 older statements of `proofs/Machine/Statements.lean` were all
proved on the core of run 2. The new core broke some proofs. Find them
again, so that `Machine/Proofs/Check.lean` is green, or it lists what is
stuck.

## What exists

- `proofs/Machine/Statements.lean`: the statements (changed by the mend
  only where the new core's types forced it; `R3/mend-report.md` names
  each change).
- `proofs/Machine/Proofs/*.lean` (not `Laws/`): the proofs, and
  `Proofs/Check.lean`, which checks that each statement is proved.
- `R3/mend-report.md`: what changed in the core, law by law.
  `R3/core-digest.md` for the definitions.

## The work

From `proofs/`, `timeout 900 lake build Machine.Proofs.Check` and read
which proofs fail. Mend the proofs, file by file: write the mended part
whole, build, go on. A statement's text is not changed. A statement that is
false on the new core: say so, with the history, and leave its proof out;
it is listed.

## The judge

`lake build Machine.Proofs.Check` green, no `sorry`, no new `axiom`.

## Files you may write

`proofs/Machine/Proofs/*.lean` (not under `Laws/`), and
`R3/older-report.md` (a later session appends to it).

## Done

`R3/older-report.md` (at most 30 lines for your part): proofs mended by
file, statements not closed and where each stuck, statements false on the
new core.

## Budget

The minutes and tool rounds named when you were started.
