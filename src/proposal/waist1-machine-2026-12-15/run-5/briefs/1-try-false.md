# Stage 1, change 2: try one of run 4's ten false statements on the mended core (sonnet, high; 15 minutes, 50 tool rounds)

Read `R5/briefs/COMMON.md` first. The statement is named in the sentence
that started you. You change no file of the machine.

## Goal

Run 4 left ten statements proved false of its frozen core, found only
after the freeze. Before this freeze, each is tried against the mended
core (change 2): proved, or still false with the history that shows it.
What is still false goes back to the mender once, while one fix closes it.

## What exists

- The statement: `proofs/Machine/Laws/<X>.lean`; its `_false` theorem of
  run 4, whose proof holds the history, in `proofs/Machine/Proofs/Ed3/`
  (`R4/lawscheck-report.md`, "Proved false", gives the file); its row in
  `R4/MORNING.md` section 4 and in `R3/ledger.md` (K334, K336, K337 to
  K343; row K*n* at line 41 + *n*).
- `R5/cause-map.md`, "The 10": whether its mend is a cause of the core
  (and which) or the statement's, with **the restatement in one line**.
- The mended core on disk; `R5/mend-report.md`. `proofs/Machine/Contract.lean`
  and `R5/contract-report.md`, if they are in yet (change 2 runs beside
  you): use what builds.

## The work

1. If the map says the mend is the statement's, write the restatement as
   the map gives it, in your scratch file, under the same name with
   `'` (`nonEscalation'`). Do not change `Laws/`: stage 3's mender writes
   the statement there, and copies yours.
2. Run run 4's history against the mended core (`#eval` or `#guard` of
   the history's verdicts): does it still break the statement (or the
   restatement)?
3. If it does not, try a proof, through the contract where it can carry a
   step. If it does, or you find another history that breaks it, write
   `<name>_false` checked in Lean.

Change 6: if a step dies by evaluation (`decide +kernel`, out of memory,
the kernel's deadline), do not try it the same way again: say what lemma
or invariant it needs.

## The judge

From `proofs/`: `lake env lean proofs/.lake/scratch/try5/<name>.lean`
(no `lake build`). No `sorry` in what you call proved.

## Files you may write

`proofs/.lake/scratch/try5/<name>.lean`, `R5/tries/<name>.md`.

## Done

`R5/tries/<name>.md` (at most 20 lines): the statement and its
restatement if any; run 4's history on the mended core (taken / refused,
and what that means for the statement); the verdict: **proved**, **still
false** (with the history, checked in Lean), or **not closed** (where it
stuck); the scratch file. A proof here is copied by stage 3's prover.

## Recorded

Change 2: for this statement, what the try found before the freeze.

## Reply

At most five lines: the verdict, the history if still false, the scratch
file.
