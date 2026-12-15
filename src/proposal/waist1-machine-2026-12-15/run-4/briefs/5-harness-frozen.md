# Stage 5, after the freeze: the harness on the frozen core (opus, high; 40 minutes, 45 tool rounds)

Read `R4/briefs/COMMON.md` first. You work only in the worktree
`/mnt/data/projects/Softland-path2-conformance` (branch
`path2/conformance`): every command starts with
`cd /mnt/data/projects/Softland-path2-conformance &&`. You read the main
tree; the only file you write there is `R4/harness.md`.

## Goal

Rebuild the harness's machine side from the frozen core of run 4, run it
again with the same seed, and give each builder the command that runs its
own sentence from its own worktree, so that B to F can mend to edition 3.

## What exists

- The frozen core: the commit on "Frozen core:" of `R4/START.md`. Take it
  with
  `git -C /mnt/data/projects/Softland archive <frozen> proofs/Machine proofs/Machine.lean | tar -x`
  run in the worktree (never `git checkout`). `R4/mend-report.md` (main
  tree) says what changed, cause by cause, and every new field the judge
  reads.
- `R3/harness.md`: what run 3 did to `Conform/` and the builder's command
  (`proofs/compare/run build <B|C|D|E|F> <worktree>`). `R4/harness-now.md`:
  what this run added on edition 2 (sentence 8's guards and `_false`
  histories; generated cases with agents, draft lanes and narrowings).
- `R4/builds-lists.md`, "The harness": the rows it follows.

## The work

1. Take the frozen core into the worktree as above. Bring `Conform/` to
   its types and table, each change named. The ids of the fifth pass
   (an act's, a lane's, an agent's, an item's, as the core now models them)
   are read and written by both sides of the case text.
2. E's input of whose agent an agent is comes from the base's record, as
   the frozen core reads it, never from the root of the agent's lend (laws
   40, 43, 60; K255, K310).
3. Every guard of `proofs/Machine/Edition3Pairs.lean` becomes a history of
   sentence 8, beside those of `R4/harness-now.md`, counted on their own.
4. Build: `lake build Conform machine` from `proofs/`. Try the builder's
   command on one build.
5. Run the whole harness (`proofs/compare/run conform`, seed 20261215) on
   the builds as their branches stand, and keep its output.
6. Commit in this worktree, files by name, as `COMMON.md` says.

## Files you may write

Anything under `/mnt/data/projects/Softland-path2-conformance/proofs/` that
the harness needs; in the main tree `R4/harness.md` only.

## Done

`lake build Conform machine` green on the frozen core, the command tried on
one build, the run kept. `R4/harness.md` (at most 60 lines): the command
and how to use it; what changed in `Conform/` and why; the ten sentences
with their numbers beside run 3's last (`R3/harness.md`); for each build
the differences by cause, those on cases with agents, draft lanes or
narrowings counted on their own; in the whole step (sentences 8 and 9),
the differences where a check is not built yet (the sign-in, a key's
signature, the making of a lane), counted apart; the harness rows of
`R4/builds-lists.md` mended or left.

## Reply

At most ten lines: the build, the command, the ten sentences, each
build's count, the commit.
