Model opus, effort xhigh. Open with `claude --model opus --effort xhigh` in `/mnt/data/projects/Softland`, then type `Read and execute src/proposal/waist1-machine-2026-12-15/run-4/track-s/S2-build-A.md`. It waits on S1: `run-4/shapes.md` and `run-4/builds/A.md` must be on `main`.

# S2 · Build brief A: the act and its door

## The goal

Build what `R4/builds/A.md` says, on a branch of its own, so that the
store's act and door hold the forms Sid answered. Paths are from
`/mnt/data/projects/Softland`; `R4` is
`src/proposal/waist1-machine-2026-12-15/run-4`.

This is the first change to the store that runs since 9 December. What it
changes is kept for good from the first kept act on, so it builds his
answers and nothing he has not answered.

## Before you start

1. Read `R4/shapes.md`, its three lists at the top. If the first list
   (forms with no answer that act 1 needs) is not empty, stop and say so.
2. Read `R4/builds/A.md`. It is your brief, whole. Read
   `src-store/CLAUDE.md` before you change that tree, and the build style,
   `.claude/output-styles/build.md`.
3. Compare the brief with Sid's own words (`R3/sitting-2-answers.md`,
   `R3/replies-after-run-3.md`). If the brief builds a form he did not
   answer, or differs from an answer, stop and send one short message that
   names it.
4. Make the worktree, from the branch that brief A builds on:

       git worktree add -b path2/act-door /mnt/data/projects/Softland-path2-act-door fix/store-confirmed-bugs

   Work only there. Read the laws, the pages and the brief in the main
   tree.

## What exists

Brief A lists it. Beside that:

- `proofs/LAWS.md`, fifth pass: the authority.
- The store's proofs and the shell: the shell is zsh, so an unquoted
  variable is not split into words. Edit no source while a sequence of
  proofs still has one to start. Never open a file whose name starts with
  `raw-` under a build's `runs/`.
- A proof that needs the cluster runs behind the one lock, with `flock`:
  `src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.

## What done is

- Brief A's "What done is", sentence by sentence, with the evidence for
  each: the proof that shows it and what it printed.
- Commits on `path2/act-door`, in its worktree, by concern. Nothing merged
  and nothing pushed.
- `R4/builds/A-report.md`, committed on that branch: what was built; every
  change beyond the brief, the small ones too, from `git diff --stat`;
  each choice the build makes for someone who uses Softland, and whether
  it lives as a fact someone can set or as code only we can change; what
  could not be built as the brief says, with your position.
- A session does not judge its own build. Say in your last reply that a
  fresh session should review the diff.

## What not to touch

- The gates, the tables and the module: brief H wires what you build.
- The conformance worktree and the other `path2/*` branches. Run 4 adds
  the harness's sentence for A when it finds your branch.
- `proofs/`, `NOW.md`, `R3/ROADMAP.md`, the files of run 4's runner.
- No merge, no push, no attribution line. Never read
  `src/app/server/env.clj` or a `.env` file.
