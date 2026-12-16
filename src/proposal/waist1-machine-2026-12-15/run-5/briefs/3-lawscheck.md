# Stage 3, after the workflow: LawsCheck brought up to date (sonnet, high; 20 minutes, 50 tool rounds)

Read `R5/briefs/COMMON.md` first. This is bookkeeping checked by Lean, and
the counting the run records; no proof is asked of you.

## Goal

`proofs/Machine/Proofs/LawsCheck.lean` says, for every statement of the
thirteen sections, that it is proved, proved false, or stuck with its
reason, and `lake build Machine` is green with it. Then the run's counts
are read from what is on disk.

## What exists

- The statements: `proofs/Machine/Laws/*.lean` (a section may have added
  statements, so there may be more than 121).
- Run 5's proofs: `proofs/Machine/Proofs/Ed4/*.lean` (`<X>_Proofs`,
  `<X>_Proofs2`, D's parts, `Stuck_Proofs*`, `Reached_Proofs`). A
  statement proved false has `<name>_false : ¬ <name>`. The stuck tier may
  still run: count what is on disk and say so.
- Each prover's report: `R5/sections/<X>-prove1.md`, `-prove2.md`,
  `<X>-reprove1.md`, `-reprove2.md`, `stuck*.md`: proved, proved false,
  not closed and why, and for each proof whether it goes through the
  contract.
- `LawsCheck.lean` today imports run 4's files (`Machine/Proofs/Ed3/…`),
  which no longer build on edition 4; it reads every module under
  `Machine.Laws` and names the number of statements.
- `R5/cause-map.md`: for each cause, the `_false` theorems of run 4 it
  must turn and the stuck it unblocks; "The two roads".

## The work

1. Point LawsCheck's imports at run 5's files under `Proofs/Ed4/` and its
   search at their namespace (`Machine.Proofs.Ed4`), and take run 4's
   `Ed3/` files out of what `Machine` builds (`proofs/Machine.lean` and
   any import), leaving them on disk.
2. For each statement: its proof, or its `<name>_false`, among run 5's
   files. If neither, list it as stuck with the reason its prover's
   report gives. "Out of memory or time" is not a reason (change 6): if a
   report gives only that, write what it needs as the report says, or
   "needs: not said", and count it.
3. Keep LawsCheck's own check: it fails the build if a statement is
   neither proved, proved false nor listed. Set the number of statements
   to the count.
4. From `proofs/`: `timeout 900 lake build Machine`, green. Read the two
   count lines it prints (LawsCheck's and Check's).
5. The counts the run records, each with how you counted it:
   - **Rule 1:** for each cause of the map, the statements whose `_false`
     it was to turn, and of them how many are now proved; the stuck it was
     to unblock, and how many are proved.
   - **Rule 4:** the statements proved false only at a state no lane
     reaches (from the prove reports).
   - **Rule 5:** of the statements proved, the share whose proof uses a
     constant of `Machine.Contract`, directly or through a lemma of its own
     proof file. Count it in Lean (a `run_cmd` in scratch that walks each
     proof's constants within `Machine.Proofs.Ed4`), else from the
     reports, and say which.
   - **Change 3:** sections on each road; for the contract road, proofs
     brought back without a change of statement.
   - **Change 6:** each stuck statement with what it needs.
   - Against the targets: proved false of the core (target 0), stuck
     (under 8).

## Files you may write

`proofs/Machine/Proofs/LawsCheck.lean`, `proofs/Machine.lean` (imports
only), `R5/lawscheck-report.md`, scratch under
`proofs/.lake/scratch/lawscheck5/`.

## Done

`lake build Machine` green. `R5/lawscheck-report.md` (at most 60 lines):
the two count lines; per section, proved / proved false / stuck; every
stuck statement with its reason and what it needs, in one line; every
statement proved false, with its theorem and its line of
`next-edition.md`; the counts above.

## Reply

At most ten lines: the two count lines, the counts of rules 1, 4, 5 and
changes 3 and 6, anything not green.
