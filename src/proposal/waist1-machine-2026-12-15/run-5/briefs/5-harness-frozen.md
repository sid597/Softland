# Stage 5, after the freeze: the harness on the frozen core (opus, high; 40 minutes, 60 tool rounds)

Read `R5/briefs/COMMON.md` first. You work only in the worktree
`/mnt/data/projects/Softland-path2-conformance` (branch
`path2/conformance`): every command starts with
`cd /mnt/data/projects/Softland-path2-conformance &&`, since the shell
goes back to the main tree after each command. You read the main tree;
the only file you write there is `R5/harness.md`.

## Goal

Rebuild the harness's machine side from the frozen core of run 5 (edition
4), run it again with the same seed, and give each builder the command
that runs its own sentence from its own worktree, so that B to F can mend
to edition 4. The table the builds are held under does not change in this
step; change 7 (`5-table.md`) does that next.

## What exists

- The frozen core: the id on the first line of `R5/START.md`
  (`Frozen: <id>`). Take it with
  `git -C /mnt/data/projects/Softland archive <frozen> proofs/Machine proofs/Machine.lean | tar -x`
  run in the worktree (never `git checkout`). `R5/mend-report.md` (main
  tree) says what changed, cause by cause, the base's first acts as the
  core judges them, and every new field the judge reads.
- `R4/harness.md`: the harness as run 4 left it (seven rounds; the
  builder's command `proofs/compare/run build <B|C|D|E|F> <worktree>`;
  sentence 11, A's door). `R3/harness.md`: what `Conform/` is and how
  the core was taken in by `git archive`. `R4/night/sign-in.md`: the
  sign-in check in the whole step.
- `R5/builds-lists.md`, "The harness": the rows it follows.

## The work

1. Take the frozen core into the worktree as above. Bring `Conform/` to
   its types and table, each change named. New fields of the act and the
   state (the mend report's list) are read and written by both sides of
   the case text.
2. **The base's first acts.** A case now starts from the empty base and
   the first owner's acts at deploy, as the core judges them (road (b)),
   not from a given start: both sides of the case text, and the
   generator. Cases that ask the deploy's lock (outside the base, from
   another sender, after a sign-in way was ever held) are drawn and
   counted on their own.
3. Every guard of `proofs/Machine/Edition4Pairs.lean`, and the history of
   each `_false` theorem of run 5's stage 3 (`R5/lawscheck-report.md`),
   become histories of sentence 8, beside the earlier ones, counted on
   their own.
4. Build: `lake build Conform machine` from `proofs/`. Try the builder's
   command on one build.
5. Run the whole harness (`proofs/compare/run conform 20261215`) on the
   builds as their branches stand, and keep its output under
   `proofs/.lake/scratch/` in the worktree.
6. Commit in this worktree, files by name, as `COMMON.md` says.

## Files you may write

Anything under `/mnt/data/projects/Softland-path2-conformance/proofs/`
that the harness needs; in the main tree `R5/harness.md` only.

## Done

`lake build Conform machine` green on the frozen core, the command tried
on one build, the run kept. `R5/harness.md` (at most 60 lines): the
command and how to use it; what changed in `Conform/` and why; the eleven
sentences with their numbers beside run 4's last (`R4/harness.md`); for
each build the differences by cause, those on new kinds of case counted
on their own; in the whole step, the differences where a check is not
built yet (the sign-in, a key's signature, the making of a lane), counted
apart; the harness rows of `R5/builds-lists.md` mended or left.

## Recorded

Change 4: this is the harness's round on the frozen core; the rounds it
takes are counted. Rule 8: the harness's rows, done or left.

## Reply

At most ten lines: the build, the command, the eleven sentences, each
build's count, the commit.
