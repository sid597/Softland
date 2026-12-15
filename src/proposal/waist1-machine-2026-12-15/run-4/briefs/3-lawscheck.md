# Stage 3, after the workflow: LawsCheck brought up to date (sonnet, high; 25 minutes, 50 tool rounds)

Read `R4/briefs/COMMON.md` first. This is bookkeeping checked by Lean, and
the counting the run records; no proof is asked of you.

## Goal

`proofs/Machine/Proofs/LawsCheck.lean` says, for every statement of the
thirteen sections, that it is proved, proved false, or stuck with its
reason, and `lake build Machine` is green with it. Then the run's counts of
rules 1, 4 and 5 are read from what is on disk.

## What exists

- The statements: `proofs/Machine/Laws/*.lean` (some sections added
  statements, so there may be more than 120).
- Run 4's proofs: `proofs/Machine/Proofs/Ed3/*.lean` (`<X>_Proofs`,
  `<X>_Proofs2`, D's parts, `D_Owners_Stuck*`, `Reached_Proofs`). A
  statement proved false has `<name>_false : ¬ <name>`.
- Each prover's report, `R4/sections/<X>-prove1.md`, `-prove2.md`,
  `D_Owners-stuck*.md`: proved, proved false, not closed and why, and for
  each proof whether it goes through the contract.
- `LawsCheck.lean` today imports run 3's proof files
  (`Machine/Proofs/Laws/<X>_Proofs*.lean`), which no longer build on the
  frozen core; it reads every module under `Machine.Laws` and names the
  number of statements.
- `R4/cause-map.md`: for each cause, the `_false` theorems of run 3 it must
  turn.

## The work

1. Point LawsCheck's imports at run 4's files under `Proofs/Ed3/` instead
   of run 3's, and its search at their namespace (`Machine.Proofs.Ed3`).
   Leave run 3's files where they are.
2. For each statement: its proof, or its `<name>_false`, among run 4's
   files. If neither, list it as stuck with the reason its prover's report
   gives. Set the number of statements to the count.
3. Keep LawsCheck's own check: it fails the build if a statement is neither
   proved, proved false nor listed.
4. From `proofs/`: `timeout 900 lake build Machine`, green. Read the count
   line LawsCheck prints.
5. The counts the run records, each with how you counted it:
   - **Rule 1:** for each cause of the map, the statements whose `_false`
     it was to turn, and of them how many are now proved.
   - **Rule 4:** the statements proved false only at a state no lane
     reaches (from the prove reports).
   - **Rule 5:** of the statements proved, the share whose proof uses a
     constant of `Machine.Contract`, directly or through a lemma of its own
     proof file. Count it in Lean if you can (a `run_cmd` that walks each
     proof's constants within `Machine.Proofs.Ed3`, in scratch), else from
     the reports, and say which.

## Files you may write

`proofs/Machine/Proofs/LawsCheck.lean`, `R4/lawscheck-report.md`, scratch
under `proofs/.lake/scratch/lawscheck/`.

## Done

`lake build Machine` green. `R4/lawscheck-report.md` (at most 60 lines):
the count line; per section, proved / proved false / stuck; every stuck
statement with its reason in one line; every statement proved false, with
its theorem; the three counts above.

## Reply

At most ten lines: the count line, the three counts, anything not green.
