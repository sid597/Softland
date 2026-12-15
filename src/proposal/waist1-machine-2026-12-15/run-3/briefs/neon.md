For neon (`gemini-4-neon-xhigh`, through the `agy` command line), run 3: the second layer of breaking, after a fable breaker read each section once and its mender answered. Writes one report and changes no other file.

# Break the statements again (run 3)

## The goal

A machine under the laws of Waist 1 is written in Lean, with statements
about it that say what each law means on the machine. Another session
proves them. A proof of the wrong sentence is worth nothing. Your job is to
find the wrong sentences: break each statement, in three ways, before
anyone leans on its proof. You are asked for what is wrong, not for whether
the work looks sound.

## What exists

All paths are from `/mnt/data/projects/Softland`.

- `proofs/LAWS.md`: the laws, 1 to 60 without 10, at their fourth pass.
  This is what a statement has to say.
- `proofs/Machine/Core.lean`: the machine, as computable Lean, edition 2,
  frozen for this run. `Table.v3` is the table for the laws as they are.
  `src/proposal/waist1-machine-2026-12-15/run-3/core-digest.md` lists its
  definitions with their lines.
- `proofs/Machine/Laws/*.lean` (thirteen sections), with `LawsDefs.lean`
  and `proofs/Machine/LawsPairs/*.lean`: the statements, the definitions
  they need, and a test pair for each. Each section was mended after your
  run-2 report and broken once more by another model; its file
  `src/proposal/waist1-machine-2026-12-15/run-3/sections/<X>-break.md`
  says what that breaker found. Read it after forming your own view.
- `proofs/Machine/Statements.lean` and `Pairs.lean`: 75 older statements,
  not your target this time.
- `src/proposal/waist1-machine-2026-12-15/run-2/check-neon.md`: your own
  report of run 2. Do not repeat a break that the section's file has
  since mended; check it.
- `proofs/MACHINE.md`: the machine as a page.
- Lean 4.36.0. From `proofs/`, `lake env lean <file>` checks one file
  against the built library. Put every scratch file under
  `proofs/.lake/scratch/neon/` (git ignores it), nowhere else. Do not run
  `lake build`: other sessions are building.

## What to do

For every statement of `proofs/Machine/Laws/*.lean`, try three breaks:

1. **Too weak.** Is there a machine that breaks the law and still makes the
   statement true? Write the stronger sentence the law asks for, and a
   history that the weak one lets through.
2. **Empty.** Can its hypotheses ever hold together? Does its conclusion
   hold of anything at all? Show the hypothesis that cannot be met, or the
   trivial reason the conclusion is true.
3. **Off target.** Does it state the law it names, or a true sentence about
   something else? Put the law's sentence and the Lean side by side and say
   where they part.

## How to mark a claim

- **Checked in Lean:** you ran it. Give the scratch file's content and what
  Lean answered.
- **Worked by hand:** you reasoned it and did not run it. A claim worked by
  hand is never marked certain, however sure it seems.

## What done is

One file, `src/proposal/waist1-machine-2026-12-15/run-3/check-neon-2.md`:

- at the top, the statements you broke, worst first, one line each;
- a table of every statement you tried: its name, its law, the verdict for
  each of the three breaks (holds up, or broken), and how the claim is
  marked;
- for each break, the history or the Lean that shows it;
- what you did not get to.

## What not to touch

Change no file in the repository but `check-neon-2.md`. Never run `rm`,
`git checkout` or `git restore`. No git command that
changes anything, no commit, no push. Never read `src/app/server/env.clj` or
a `.env` file.

## The judge

Lean, for a claim checked in Lean. `proofs/LAWS.md`, for what a statement
should have said.

## Your last reply

A few lines: done or not, how many statements you tried and how many you
broke, and what stopped you if anything did.
