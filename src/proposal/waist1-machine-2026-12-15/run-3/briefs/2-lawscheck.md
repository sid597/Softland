# Stage 2, last: LawsCheck brought up to date (sonnet, high)

Read `R3/briefs/COMMON.md` first. This is bookkeeping checked by Lean; no
proof is asked of you.

## Goal

`proofs/Machine/Proofs/LawsCheck.lean` says, for every statement of the
thirteen sections, that it is proved, proved false, or stuck with its
reason, and `lake build Machine` is green with it.

## What exists

- The statements: `proofs/Machine/Laws/*.lean` (thirteen files). Some
  sections added statements, so there are more than 99 now.
- The proofs of run 3: `proofs/Machine/Proofs/Laws/<X>_Proofs*.lean`, one
  or more per section. A statement proved false has a theorem
  `<name>_false : ¬ <name>`.
- Each section's prove report, `R3/sections/<X>-prove.md`, names what is
  proved, what is proved false and what is not closed, and why.
- `proofs/Machine/Proofs/LawsCheck.lean` today: it imports the proof files
  of run 2 (`ADClock`, `EZBasic` and the rest), which no longer build on
  the frozen core, and it reads the constants of every module under
  `Machine.Laws`.

## The work

1. Point LawsCheck's imports at the proof files of run 3 instead of run
   2's. Leave run 2's files where they are; they are no longer built.
2. For each statement: find its proof (`<name>`) or its negation
   (`<name>_false`) among the run-3 files. If it has neither, list it in
   LawsCheck's stuck list with the reason its section's prove report gives.
   A statement proved false is counted as settled and listed as false with
   its theorem's name.
3. Keep LawsCheck's own check working: it fails the build if a statement
   is neither proved, proved false nor listed.
4. From `proofs/`: `timeout 900 lake build Machine`, green. Read the
   count line LawsCheck prints.

## Files you may write

`proofs/Machine/Proofs/LawsCheck.lean` and `R3/lawscheck-report.md`.

## Done

`lake build Machine` green. `R3/lawscheck-report.md` (at most 40 lines):
the count line; per section, proved / proved false / stuck; every stuck
statement with its reason in one line.

## Budget

25 minutes, 35 tool rounds.
