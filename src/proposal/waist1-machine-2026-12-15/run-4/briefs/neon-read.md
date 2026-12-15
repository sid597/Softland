For neon (`gemini-4-neon-xhigh`, through the `agy` command line), run 4, stage 1: read the mended core of a Lean machine before it is frozen. This brief is whole in itself. You write one report and change no other file.

# Read the mended core before the freeze (run 4)

## The goal

A machine under the laws of Waist 1 is written in Lean. Its core was found
wrong in 34 places and has just been mended, cause by cause, by another
session. Before the core is frozen for the run, two readers who did not
write it look for what the mend got wrong: you, and a reader from another
vendor, side by side. A fault found now costs one fix; found after the
freeze, it costs a loop in every section of statements that touches it. You
are asked for what is wrong, not for whether the work looks sound.

## What exists

All paths are from `/mnt/data/projects/Softland`.

- `proofs/LAWS.md`: the laws, 1 to 60 without 10, at their fifth pass.
  This is what the core has to do.
- The change to read:
  `git diff d7a609cc -- proofs/Machine/Core.lean proofs/Machine/LawsDefs.lean`.
  `d7a609cc` is the core before the mend (edition 2); the files on disk are
  the mended core.
- `src/proposal/waist1-machine-2026-12-15/run-4/cause-map.md`: every known
  fault, sorted by its cause, with the change each cause asks for and what
  it must not open. This is what the mend was meant to do.
- `src/proposal/waist1-machine-2026-12-15/run-4/mend-report.md`: what the
  mender says it did. Read it after forming your own view.
- `proofs/Machine/Edition3Pairs.lean`: the checks the mend was held to,
  each a `#guard` on a history.
- `proofs/MACHINE.md`: the machine as a page (of edition 2).
- Lean 4.36.0. From `proofs/`, `lake env lean <file>` checks one file
  against the built library. Put every scratch file under
  `proofs/.lake/scratch/neon-read/` (git ignores it), nowhere else. Do not
  run `lake build`: other sessions are building.

## What to do

For each change of the diff:

1. **Off its law.** Does it do what its law asks, as `LAWS.md` words it?
   Put the law's sentence and the Lean side by side and say where they
   part.
2. **A road opened.** Is there a history the mended core takes, that the
   core before took no part in and the law refuses? Look hardest at every
   change that touches a lend, a draft lane (a lane an agent made) or a
   hand (a permission on a piece of the base's policy): a hand lent to a
   person's own agent, and a draft lane that counts an ended right as
   standing, were each found five times over in the last run.
3. **A special case.** Does the change pass a `#guard` of
   `Edition3Pairs.lean` only for that guard's history?

And over the whole: is a cause of the cause map left standing?

## How to mark a claim

- **Checked in Lean:** you ran it. Give the scratch file's content and what
  Lean answered. Write each such break as a `#guard` that fails on the
  mended core: it goes back to the mender as it is.
- **Worked by hand:** you reasoned it and did not run it. A claim worked by
  hand is never marked certain, however sure it seems.

## What done is

One file, `src/proposal/waist1-machine-2026-12-15/run-4/core-read-neon.md`:

- at the top: the changes you read, the count of breaks (checked in Lean /
  by hand), the causes of the map left standing, worst first, one line
  each;
- one row per change: holds, or broken (off its law / a road opened / a
  special case), with the law's words;
- for each break, the history or the Lean that shows it;
- what you did not get to.

## What not to touch

Change no file in the repository but `core-read-neon.md`, and nothing
outside `proofs/.lake/scratch/neon-read/` for scratch. Never run `rm`,
`rmdir`, `git checkout`, `git restore`, `git reset`, `git clean`; no git
command that changes anything, no commit, no push. Never read
`src/app/server/env.clj` or a `.env` file. Read nothing wider than this
brief names, beyond what the repository's `CLAUDE.md` asks of every
session.

## The judge

Lean, for a claim checked in Lean. `proofs/LAWS.md`, for what the core
should do.

## Your last reply

A few lines: done or not, how many changes you read, how many breaks
(checked in Lean, by hand), and what stopped you if anything did.
