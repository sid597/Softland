For neon (`gemini-4-neon-xhigh`, through the `agy` command line), run 5, stage 1: read the mended core of a Lean machine before it is frozen. This brief is whole in itself. You write one report and change no other file.

# Read the mended core before the freeze (run 5)

## The goal

A machine under the laws of Waist 1 is written in Lean. Its core (edition
3) was frozen in the last run; after that freeze, ten statements about it
were still proved false and 27 changes were listed. It has just been
mended again, cause by cause, by another session, into edition 4. Edition
4 also judges, for the first time, the base's first acts: the first owner
sends them herself at deploy. Before the core is frozen, two readers who
did not write it look for what the mend got wrong: you, and a reader from
another vendor, side by side. A fault found now costs one fix; found after
the freeze, it costs a loop in every section of statements that touches
it. You are asked for what is wrong, not for whether the work looks sound.

## What exists

All paths are from `/mnt/data/projects/Softland`. `R5` is
`src/proposal/waist1-machine-2026-12-15/run-5`.

- `proofs/LAWS.md`: the laws, 1 to 60 without 10, at their sixth pass.
  This is what the core has to do. The sixth pass (its last section,
  "The sixth pass, 16 December") changed laws 16, 20, 23, 24, 31, 39, 47,
  49, 53, 56 and 57.
- The change to read:
  `git diff af839ec6 -- proofs/Machine/Core.lean proofs/Machine/LawsDefs.lean proofs/Machine/Reached.lean proofs/Machine/NextAct.lean`.
  `af839ec6` is the core before the mend (edition 3); the files on disk
  are the mended core. `Reached.lean` defines the states the machine
  reaches.
- `R5/cause-map.md`: every known fault, sorted by its cause, with the
  change each cause asks for and what it must not open. This is what the
  mend was meant to do.
- `R5/mend-report.md`: what the mender says it did. Read it after forming
  your own view.
- `proofs/Machine/Edition4Pairs.lean`: the checks the mend was held to,
  each a `#guard` on a history.
- **The base's first acts, as the owner of the project decided them:**
  the first owner sends them herself, at deploy: her first key, unsigned
  as any first key is; then her seat and the base's first owner state,
  signed with that key. Until the base's policy holds a sign-in way, her
  acts in the base carry a sign-in outcome that names the deploy in place
  of a sign-in way. That outcome is a lock that closes once: it is taken
  only in the base, only from the base's first owner, and only until the
  base's policy has ever held a sign-in way; once one is added, it is
  refused for good. The party `:system` sends nothing.
- Lean 4. From `proofs/`, `lake env lean <file>` checks one file against
  the built library. Put every scratch file under
  `proofs/.lake/scratch/neon-read5/` (git ignores it), nowhere else. Do
  not run `lake build`: other sessions are building.

## What to do

For each change of the diff:

1. **Off its law.** Does it do what its law asks, as `LAWS.md` words it?
   Put the law's sentence and the Lean side by side and say where they
   part.
2. **A road opened.** Is there a history the mended core takes, that the
   core before took no part in and the law refuses? Look hardest at every
   change that touches a lend, a draft lane (a lane an agent made) or a
   hand (a permission on a piece of the base's policy), and at the base's
   first acts and the deploy's lock: can anyone but the first owner, or
   anything after the first sign-in way, pass through it?
3. **A special case.** Does the change pass a `#guard` of
   `Edition4Pairs.lean` only for that guard's history?

And over the whole: is a cause of the cause map left standing?

## How to mark a claim

- **Checked in Lean:** you ran it. Give the scratch file's content and
  what Lean answered. Write each such break as a `#guard` that fails on
  the mended core: it goes back to the mender as it is.
- **Worked by hand:** you reasoned it and did not run it. A claim worked
  by hand is never marked certain, however sure it seems.

## What done is

One file, `src/proposal/waist1-machine-2026-12-15/run-5/core-read-neon.md`:

- at the top: the changes you read, the count of breaks (checked in Lean /
  by hand), the causes of the map left standing, worst first, one line
  each;
- one row per change: holds, or broken (off its law / a road opened / a
  special case), with the law's words;
- for each break, the history or the Lean that shows it;
- what you did not get to.

## What not to touch

Change no file in the repository but `core-read-neon.md`, and nothing
outside `proofs/.lake/scratch/neon-read5/` for scratch. Never run `rm`,
`rmdir`, `unlink`, `git checkout`, `git restore`, `git reset`,
`git clean`; no git command that changes anything, no commit, no push.
Never read `src/app/server/env.clj` or a `.env` file. Read nothing wider
than this brief names, beyond what the repository's `CLAUDE.md` asks of
every session.

## The judge

Lean, for a claim checked in Lean. `proofs/LAWS.md`, for what the core
should do.

## Your last reply

A few lines: done or not, how many changes you read, how many breaks
(checked in Lean, by hand), and what stopped you if anything did.
