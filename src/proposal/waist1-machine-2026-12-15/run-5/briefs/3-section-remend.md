# Stage 3, step 3: mend once more, after the break (opus, high; a fresh session; 10 minutes, 15 tool rounds)

Read `R5/briefs/COMMON.md`, then `R5/briefs/3-sections.md`. Your section
and the breaks you take ("Breaks checked in Lean: …") are named in the
sentence that started you. You are a fresh session: the first mender's
reasons are in its report.

## Goal

Each break the breaker checked in Lean is taken once, here, and the
statement goes to its prover.

## What exists

`R5/sections/X-break.md` (the breaks, their histories, their Lean under
`proofs/.lake/scratch/X/`); `R5/sections/X-mend.md` (what the first
mender did and why); the statements and pairs; the laws in
`proofs/LAWS.md` at its sixth pass.

## For each break named

- **`weak`**: mend the statement to what its law asks, with a pair that
  shows the breaker's history is now caught.
- **`core`**: the statement keeps its words. Write in its comment "false
  on the frozen core (breaker, checked in Lean)" and the history's name,
  so its prover proves `_false`; the prover writes the line for the next
  edition.
- If you hold the breaker wrong: one line why, with the law's words, under
  a heading "For the arbiter" in your report. That is a disagreement in
  writing; the runner puts it on the arbiter's page. Change nothing for
  it.

## The judge

From `proofs/`:
`timeout 900 lake build Machine.Laws.X Machine.LawsPairs.X`, clean.

## Files you may write

`proofs/Machine/Laws/X.lean`, `proofs/Machine/LawsPairs/X.lean`,
`R5/sections/X-remend.md`.

## Done

`R5/sections/X-remend.md` (at most 25 lines): each break: mended / kept as
the law's and marked / for the arbiter, one line each.

## Recorded

Rule 7: of the breaker's checked breaks, how many were mended, marked
core, or sent to the arbiter.

## Reply

Your reply is checked against this schema:
`{done: string, left: string[], changed?: string[], checked?: string[]}`.
`done`: at most ten lines: breaks taken, mended, marked, for the arbiter;
the judge. `left`: each break for the arbiter, as `arbiter: X.name`.
`changed`: every statement whose text changed in this step. `checked`:
empty.
