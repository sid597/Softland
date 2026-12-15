# Stage 5: the act door's sentence, if brief A's build is there (opus, high; 30 minutes, 35 tool rounds)

Read `R4/briefs/COMMON.md` first. You work in the conformance worktree
`/mnt/data/projects/Softland-path2-conformance` (every command starts with
`cd /mnt/data/projects/Softland-path2-conformance &&`). The branch
`path2/act-door` is the store track's: you read it, and change nothing on
it. Its worktree is not among this run's working directories.

## First, whether it is there

From the main tree: `git -C /mnt/data/projects/Softland log --oneline -10 path2/act-door`
and
`git -C /mnt/data/projects/Softland show path2/act-door:src/proposal/waist1-machine-2026-12-15/run-4/builds/A-report.md`.
If the branch or its report is missing, or the report does not say that
brief A's build is done, stop: write `R4/harness-act-door.md` with one
paragraph saying that A's sentence is still to come and what you saw, and
reply.

## Goal

The harness gains a sentence for brief A's build, the act door: held to the
frozen machine on three things.

- **The id's check:** the gate checks the sender's half of an act's id, so
  nobody else can use her ids (law 54).
- **What was sent:** the digest kept beside the id covers what she sent,
  without the door's stamps (law 54, Q9).
- **A resend:** the same act arriving again under its id is answered and
  not judged again; another thing under it gets a word and changes nothing
  (law 54).

## What exists

- A's report and code, read only with
  `git -C /mnt/data/projects/Softland show path2/act-door:<path>`; the
  report names its files. Copy a file into the harness with that command's
  output into `proofs/compare/out/A/<path>` (the `out/` folder is ignored
  by git).
- `R4/harness.md`: the harness on the frozen core, and how a sentence is
  built (`main.clj`, `builds.edn`, `one.clj`).
- The machine's side: the frozen core's record of ids and its answers to a
  resend (`R4/mend-report.md`; `Core.lean` by `R4/core-digest.md`).

## The work

Add A to `builds.edn` at the branch's head commit, an adapter `a.clj`, and
a sentence of its own in `main.clj` that asks the three things on the
generated cases and on the histories of sentence 8 that hold a resend or a
foreign id. Build, run A's sentence, and the whole harness once. Commit in
the worktree, files by name.

## Files you may write

Under `/mnt/data/projects/Softland-path2-conformance/proofs/` what A's
sentence needs; in the main tree `R4/harness-act-door.md` only. Nothing on
`path2/act-door`.

## Done

`R4/harness-act-door.md` (at most 30 lines): the commit of A read, the
sentence and its result, the differences by cause with the smallest case,
what of A's the harness could not ask.

## Reply

At most ten lines.
