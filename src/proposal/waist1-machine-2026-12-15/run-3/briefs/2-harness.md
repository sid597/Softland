# Stage 2: refresh the harness on the frozen core (opus, high)

Read `R3/briefs/COMMON.md` first. You work only in the worktree
`/mnt/data/projects/Softland-path2-conformance` (branch
`path2/conformance`): every command starts with
`cd /mnt/data/projects/Softland-path2-conformance &&`, since the shell goes
back to the main tree after each command. You read the main tree; the only
file you write there is `R3/harness.md`.

## Goal

The harness of run 2 holds the five builds B to F against the machine. It
was built on the core of run 2. Rebuild its machine side from the frozen
core of run 3, run it again with the same seed, and give each builder one
command that runs its own sentence from its own worktree.

## What exists

- The frozen core: the commit at the top of `R3/START.md`. Take it with
  `git -C /mnt/data/projects/Softland archive <commit> proofs/Machine proofs/Machine.lean | tar -x`
  run in the worktree (never `git checkout`, which waits on an approval).
  `R3/mend-report.md` (main tree) says what changed in the core, law by law.
- On the branch, `src/proposal/waist1-machine-2026-12-15/run-2/builds/G-report.md`:
  sections "The files" (lines 31-67), "What I ran" (101-115), "The ten
  sentences" (117-138). The Lean side is `proofs/Conform.lean` and
  `proofs/Conform/`; the program is `machine`; the run is
  `proofs/compare/run conform`, its output `proofs/compare/conform-run.txt`;
  the copies of the builds come from `proofs/compare/builds.edn`.
- `R3/faults.md` (main tree), heading "Harness": the harness's own faults.
  Mend those that are the harness's to mend; name the rest.

## The work

1. Take the frozen core into the worktree as above. Bring `Conform/` to
   the new core's types and table (each change named), and build:
   `lake build Conform machine` from `proofs/`.
2. Mend the harness's own rows of `faults.md`.
3. One command for a builder:
   `<command> <B|C|D|E|F> <path of the build's worktree>` copies that
   build's files from the given worktree as it stands (not from a commit),
   runs that build's sentence (3 to 7) and prints PASSED or FAILED with its
   differences by cause. It writes only under `proofs/compare/out/<X>/` of
   this worktree, so five builders can run it at once. Try it on one build.
4. Run the whole harness again (`proofs/compare/run conform`, seed
   20261215) on the builds as their branches stand, and keep its output.
5. Commit in this worktree, files by name, on `path2/conformance`, no
   attribution line. No `git merge`, no push.

## Files you may write

Anything under `/mnt/data/projects/Softland-path2-conformance/proofs/`
that the harness needs, and in the main tree `R3/harness.md` only.

## Done

`lake build Conform machine` green on the frozen core, the command tried on
one build, the run kept. `R3/harness.md` (at most 60 lines): the command
and how to use it; what changed in `Conform/` and why; the ten sentences
with their numbers beside run 2's; for each build the differences by cause;
the harness rows mended or not.

## Budget

40 minutes, 45 tool rounds.
