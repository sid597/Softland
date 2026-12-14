Model fable, effort xhigh, with the `rama` skill loaded before any Rama is read or written. Starts on `mend-list.md` and `check-laws-v3.md`, both on disk; before it ends it holds its shapes against `mend-core-report.md` and the mended `proofs/MACHINE.md`.

# Reconcile the build spec and briefs A to H with the laws of the third pass (run 2)

## The goal

`proofs/PATH2-BUILD-SPEC.md` (13 December) says how `src-store` is to be
built from the mathematics, and holds eight briefs, A to H, in its §5. It
was written before the laws of Waist 1 had their present form. It still says
a digest for an act's id, one task and one depot, and Sid has since answered
otherwise. Hold the spec and its briefs against the laws as they are now,
write the eight briefs again, one file each, and write one page of every
stored shape for Sid to read once.

You write pages and briefs. You write no store code.

## What exists

All paths are from `/mnt/data/projects/Softland`.

- `proofs/LAWS.md`: the laws ("v3", commit `a1bb6a51`), the authority on
  what the store must do. Its last section holds Sid's fifteen answers of
  15 December; answers 8 to 11 are the four Path-2 calls that were open (the
  act's id, several tasks, two depots and two gates, each task holding the
  people's standing and keys by base point). Section K: older rulings that
  stand, are retired or changed. Section L: what is open.
- `proofs/PATH2-BUILD-SPEC.md`: §1 the record, §2 the topology with its
  PStates and 21 traps, §3 the Lean it expected, §4 the nine calls, §5 the
  briefs and what every brief carries.
- `proofs/MACHINE.md` and `proofs/Machine/Core.lean`: one machine under the
  laws, as a page and as computable Lean. What the judge reads, what an act
  carries, the table of kinds, where each kind sits. A session's proposal,
  not Sid's decision. **Another session is bringing both in line with v3
  while you work,** so either may be half changed when you read it.
  `src/proposal/waist1-machine-2026-12-15/run-2/mend-list.md` says what the
  mended machine will hold: read that first, and take the machine from it.
  When `run-2/mend-core-report.md` exists, the mend is done: read it and the
  page again, hold your shapes and briefs against them, and say in your
  report that you did, or that the mend had not ended when you finished.
- `src/proposal/waist1-machine-2026-12-15/run-2/reconcile-inputs.md`: 27
  matters for the store build, one line each, from run 1's findings.
- `src/proposal/waist1-machine-2026-12-15/run-2/check-laws-v3.md`: the laws
  held against the record of what was put to Sid. **Laws 21, 52, 55, 57 and
  58 fail** (each says more or less than he was asked), and so do five lines
  of sections K and L. The page is unchanged until he says. A brief that
  builds on a failed part names it and takes that part as an input.
- `proofs/PASS-3.md`, last section, "After the third pass": two choices and
  seven lines that are not answered (P15, P16, L20 to L26). L22 and L26 are
  marked [shape].
- `src/proposal/waist1-machine-2026-12-15/audit-act-door.md` and
  `audit-module-rama.md`: the store on `main` as read on 15 December, with
  file and line. The second ends with a `rama-pitfalls` verdict of
  NEEDS-REVISION and "the four needs" of the machine against today.
- `NOW.md`: section 2 holds Sid's locked rulings in short and the nine
  Path-2 calls with their answers; section 4 the build queue with who owns
  which file. `src-store/README.md`, its "Decisions of …" sections, is the
  authority on what he ruled: read the ruling there before you lean on its
  short form. `src-store/CLAUDE.md` and `src-store/OPEN-QUESTIONS-rama.md`.
- The skills `rama` (Rama's API, schemas, costs) and `rama-pitfalls` (the
  foot-guns), and `design-pitfalls` for a stored shape: one id, key or
  record doing two jobs; a thing fixed at write that could be drawn at read.
- Branches not on `main`: `fix/store-confirmed-bugs`,
  `fix/auth-before-first-act`, `fix/auth-and-deploy-readiness`. Read them if
  a brief leans on one; change none.

## How to think about it

Design the store the laws ask for. The code on `main` says what exists and
what changing it costs, not what should exist. Reason first in what Rama
gives: depots, topologies, PStates. Rama is truth: every writer streams
events in and every reader reads materialized state out. Keep jobs apart
that only coincide in the first use: an order of writes and a grouping of
reads, an identity and a state that changes, are not one key. Where a
simple first form is enough, make it a default value and not a fused
structure. Judge each part at its full life: many writers, many readers,
years of data.

A stored shape is Sid's to decide. Where a ruling of his gives it, cite the
ruling. Where none does, show the forms and what each costs, recommend one,
and do not build on it as if it were chosen.

## What done is

1. **`src/proposal/waist1-machine-2026-12-15/run-2/reconcile-report.md`.**
   Every section and row of the spec (§1.1 to §1.3, §2.1 to §2.3 with each
   trap, §3, §4, §5) held against v3: stands, changes (to what, by which law
   or answer) or gone. Every line of `reconcile-inputs.md`: which brief
   carries it, or why none does.
2. **Eight briefs,** `src/proposal/waist1-machine-2026-12-15/run-2/builds/A.md`
   to `H.md`. Each is plain and stands alone: a fresh session with only that
   file can do the work. Its first line gives the model, the effort and what
   it waits for. Then: the goal; what exists, with paths; the files it owns;
   what done is, as sentences a check prints after PASSED or FAILED, each
   shown red once; what comes to Sid; what not to touch; the judge.
   - **B to F** (opus, high) are built tonight, each in a worktree of its
     own, as new pure files. They must not wait on anything unanswered:
     where a build needs a shape or a rule that is open (section L, the last
     section of `PASS-3.md`, a law that step 0 failed), the brief makes it
     an input with a default and says so, or tells the builder to stop and
     report "missing shape".
   - **G**, the harness (opus, max), runs after B to F. Say what it compares
     the store's code against now that the machine exists as computable Lean
     (`reconcile-inputs.md`, line 24), and how it reaches the five builds,
     which sit on five branches that nobody merges: by their paths, or by
     copying the files each build's report names and saying which commit
     they came from. It runs no `git merge`.
   - **A and H** are written and wait. A waits for Sid to read `shapes.md`:
     the act's stored form is his. H waits for A to F on `main`, for
     `shapes.md`, and for the number of tasks to be shown to him.
   - Every brief carries what a builder cannot work out: a worktree
     (`git worktree add -b <branch> /mnt/data/projects/Softland-<name> main`),
     commits there and only there, no push and no merge, no attribution line
     in a commit, the shell is zsh, never read `src/app/server/env.clj` or a
     `.env` file, the `rama` skill before any Rama, cluster checks behind
     `flock` on
     `src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`,
     a last reply of at most 15 lines with everything else in a report file
     under `run-2/builds/`.
3. **`src/proposal/waist1-machine-2026-12-15/run-2/shapes.md`,** for Sid to
   read once. Every stored shape and what an act carries: the act as its
   sender sends it; what the door stamps; what the core stamps on a stored
   reaction's act; the depot's record; the line's record of act ids; each
   table with its key and value; the kinds of item; the owner state; a
   permission; the policy; a person's standing and keys by base point; bytes
   beside the line; the vault. For each: what it is on `main` today, what
   the laws ask, and its standing, one of: his ruling (cited), a session's
   proposal, or open (then every form is shown and none is picked). One-way
   doors are marked: the number of tasks, with the number you recommend from
   Rama's guidance and its grounds, and the bytes of an act id. Words he can
   read cold, an example row for each shape.
4. **`proofs/PATH2-BUILD-SPEC.md` gains one paragraph at its top:** that it
   is of 13 December, which parts the laws have turned, and where the
   reconciled briefs are. Its body stays as the record.

## What comes to Sid

`shapes.md`. Any stored shape that a brief needs and no ruling gives. Any
clash between two laws, or between a law and a ruling of his. The number of
tasks. You settle none of these.

## What not to touch

- `proofs/LAWS.md`, `proofs/PASS-3.md`, `proofs/MACHINE.md`,
  `proofs/Machine/`, `NOW.md`.
- `src-store/` and every other source tree: no code, no README, and never a
  "Decisions of …" section.
- The three branches named above, and every worktree but none of yours: you
  make no worktree.
- No `git add`, no commit, no push: the main session commits. Other sessions
  work in this tree, so leave every file outside your own alone.
- Never read `src/app/server/env.clj` or a `.env` file. Name an environment
  symbol; never its value.

## The judge

`proofs/LAWS.md` for what the store must do. Sid's rulings in
`src-store/README.md` for a stored shape. Rama's own documents, through the
`rama` skill, for what Rama gives and costs. `rama-pitfalls` for the
topology.

## Your last reply

At most 15 lines: done or not, the files you wrote, which of B to G are
ready to run and which are not and why, and what stopped you if anything
did. Everything else goes in the report.
