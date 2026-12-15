# Stage 2: the fusion on the frozen core (opus, high)

Read `R3/briefs/COMMON.md` first.

## Goal

`proofs/Fusion/` was proved of the core of run 2 (commit `c6c7deb5`). Make
`lake build Fusion` green on the frozen core, changing the fusion's proofs
and only as much of its definitions as the core's new types force.

## What exists

- The errors: `R3/fusion-errors.txt` (the runner's build after the
  freeze).
- `R3/mend-report.md`: what changed in the core, law by law.
- `R3/check-fusion.md`: what a breaker found in the fusion's statements.
  Do not mend those statements here; keep them as they are.

## The judge

From `proofs/`: `timeout 900 lake build Fusion`, green, no `sorry`, no new
`axiom`.

## Files you may write

`proofs/Fusion/*.lean`, `R3/fusion-mend.md`.

## Done

`R3/fusion-mend.md` (at most 30 lines): what changed, file by file, and
what is left red if anything.

## Budget

45 minutes, 45 tool rounds.
