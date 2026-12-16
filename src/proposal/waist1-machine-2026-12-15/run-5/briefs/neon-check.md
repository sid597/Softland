For neon (`gemini-4-neon-xhigh`, through the `agy` command line), run 5, stage 4: the second layer of breaking, after a breaker of another vendor read each changed section once and its mender answered. This brief is whole in itself. You write one report and change no other file.

# Break the statements again (run 5)

## The goal

A machine under the laws of Waist 1 is written in Lean, with statements
about it that say what each law means on the machine. Other sessions prove
them. A proof of the wrong sentence is worth nothing. Your job is to find
the wrong sentences before anyone leans on their proofs. You are asked for
what is wrong, not for whether the work looks sound. In the last run your
check found 20 of 109 statements weak, all checked in Lean; that share,
under 20%, is the number this check measures.

Every break is one of two kinds, and you say which:

- **The statement is weak:** it says less than its law (a machine that
  breaks the law still makes it true, or its conclusion holds of
  anything), it is empty (its hypotheses can never hold together, or only
  of a history too narrow to say anything), or it is off its law (it
  states something other than the law it names, or pins a choice the law
  leaves open).
- **The core is wrong:** the statement says what the law says, and the
  machine breaks it.

## What exists

All paths are from `/mnt/data/projects/Softland`. `R5` is
`src/proposal/waist1-machine-2026-12-15/run-5`.

- `proofs/LAWS.md`: the laws, 1 to 60 without 10, at their sixth pass.
  This is what a statement has to say.
- `proofs/Machine/Core.lean` and `LawsDefs.lean`: the machine, edition 4,
  frozen for this run at the commit on the first line of `R5/START.md`
  (`Frozen: <id>`). `R5/core-digest.md` lists its definitions with their
  lines. `proofs/Machine/Reached.lean`: the one definition of a state the
  machine reaches, from the base's first acts, which the first owner sends
  herself at deploy; a statement is said of reached states unless its law
  speaks of every state. `proofs/Machine/Contract.lean`: lemmas on when
  the judge answers what.
- `proofs/Machine/Laws/*.lean` (thirteen sections) with
  `proofs/Machine/LawsPairs/*.lean`: the statements and a test pair for
  each. Some older statements in `proofs/Machine/Statements.lean` may also
  be on your list.
- **Which statements to read:** `R5/neon-4-list.md`, written by the
  runner: every statement whose text changed in this run, and every new
  one. If that file is missing, take every statement that
  `git diff 10603f31 -- proofs/Machine/Laws/` shows changed or added. Read
  the rest of a file only as context.
- **What is already known, and is not a break:**
  - `R5/cause-map.md`: every fault of the core known before this edition,
    sorted by cause, each with an id;
  - `R5/next-edition.md`: the changes the frozen core still needs, found
    in this run;
  - `proofs/Machine/Proofs/LawsCheck.lean` and `R5/lawscheck-report.md`:
    each statement proved, proved false (with its theorem), or stuck.
  A break whose cause is there is **settled**: name it with the cause and
  do not count it.
- `R5/sections/<X>-break.md`: what the first breaker found in each
  section. Read it after forming your own view, and do not repeat a break
  the section has since mended: check it.
- Lean 4. From `proofs/`, `lake env lean <file>` checks one file against
  the built library. Put every scratch file under
  `proofs/.lake/scratch/neon-4/` (git ignores it), nowhere else. Do not
  run `lake build`: other sessions are building.

## How to mark a claim

- **Checked in Lean:** you ran it. Give the scratch file's content and
  what Lean answered.
- **Worked by hand:** you reasoned it and did not run it. A claim worked
  by hand is never marked certain, however sure it seems.

## What done is

One file, `R5/check-neon-4.md`:

- at the top: statements read; the count of each kind, "the statement is
  weak" and "the core is wrong", each with how many were checked in Lean;
  the count settled; then the breaks, worst first, one line each;
- a table, one row per statement read: its name, its section, its law,
  the verdict (holds / weak / core wrong / settled, with the cause), the
  mark;
- for each "core wrong": whether one person and her agents reach it, and
  whether it wrongly takes an act or touches a stored form;
- for each break, the history or the Lean that shows it;
- what you did not get to.

## What not to touch

Change no file in the repository but `R5/check-neon-4.md`, and nothing
outside `proofs/.lake/scratch/neon-4/` for scratch. Never run `rm`,
`rmdir`, `unlink`, `git checkout`, `git restore`, `git reset`,
`git clean`; no git command that changes anything, no commit, no push.
Never read `src/app/server/env.clj` or a `.env` file. Read nothing wider
than this brief names, beyond what the repository's `CLAUDE.md` asks of
every session.

## The judge

Lean, for a claim checked in Lean. `proofs/LAWS.md`, for what a statement
should have said.

## Your last reply

A few lines: done or not, how many statements you read, the two counts
with their Lean-checked counts, how many settled, and what stopped you if
anything did.
