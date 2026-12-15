# Stage 2: the pages follow the frozen core (opus, medium)

Read `R3/briefs/COMMON.md` first.

## Goal

`proofs/MACHINE.md` (the machine as a page) and the words of
`src/proposal/waist1-machine-2026-12-15/statements.md` say what the frozen
core does, so that a reader of the pages is not told the old core.

## What exists

- The diff of the core: `git diff <run-start>..<frozen> --
  proofs/Machine/Core.lean`, where `<run-start>` is `9a586257` and
  `<frozen>` the commit at the top of `R3/START.md`.
- `R3/mend-report.md`: what changed, law by law.
- `R3/faults.md`, heading "Page": the pages' own faults; mend those the
  diff settles, and name the rest.

## The work

Change only the passages of the two pages that the diff makes wrong, and
the page rows of `faults.md`. Do not restate what has not changed. The
statements' words in `statements.md` change only where the core's change
changes what a statement means; the sections' sessions change the Lean of
the laws' statements, not you.

## Files you may write

`proofs/MACHINE.md`,
`src/proposal/waist1-machine-2026-12-15/statements.md`,
`R3/pages-report.md`.

## Done

`R3/pages-report.md` (at most 20 lines): passages changed, page rows
mended or not.

## Budget

30 minutes, 25 tool rounds.
