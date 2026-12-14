For neon (`gemini-4-neon-xhigh`, through the `agy` command line). Waits for the reply of gate-1 (`proofs/Machine/Laws.lean` on disk and built). Writes one report and changes no other file.

# Break the new statements (run 2)

## The goal

A machine under the laws of Waist 1 is written in Lean, with statements
about it that say what each law means on the machine. Another session
proves them. A proof of the wrong sentence is worth nothing. Your job is to
find the wrong sentences: break each statement, in three ways, before
anyone leans on its proof. You are asked for what is wrong, not for whether
the work looks sound.

## What exists

All paths are from `/mnt/data/projects/Softland`.

- `proofs/LAWS.md`: the laws, 1 to 58 without 10. This is what a statement
  has to say.
- `proofs/Machine/Core.lean`: the machine, as computable Lean. `Table.v3` is
  the table for the laws as they are; `Table.page` is the laws before the
  third pass.
- `proofs/Machine/Laws.lean`, with `LawsDefs.lean` and `LawsPairs.lean`: the
  new statements, the definitions they need, and a test pair for each.
- `proofs/Machine/Statements.lean` and `Pairs.lean`: 57 older statements,
  held against the laws again in this run. Some were restated.
- `src/proposal/waist1-machine-2026-12-15/statements.md`: every statement,
  old and new, in plain words, with its laws. A row marked **[new, unread]**
  is new or changed.
- `src/proposal/waist1-machine-2026-12-15/run-2/gate-1-report.md` and
  `mend-core-report.md`: what the two writing sessions say they did.
- `proofs/MACHINE.md`: the machine as a page.
- Lean 4.36.0. From `proofs/`, `lake env lean <file>` checks one file
  against the built library. Put every scratch file under
  `/tmp/check-neon/`, never in the repository. Do not run `lake build`:
  other sessions are building.

## What to do

For every statement of `Laws.lean`, and for every statement of
`Statements.lean` whose row is marked **[new, unread]**, try three breaks:

1. **Too weak.** Is there a machine that breaks the law and still makes the
   statement true? Write the stronger sentence the law asks for, and a
   history that the weak one lets through.
2. **Empty.** Can its hypotheses ever hold together? Does its conclusion
   hold of anything at all? Show the hypothesis that cannot be met, or the
   trivial reason the conclusion is true.
3. **Off target.** Does it state the law it names, or a true sentence about
   something else? Put the law's sentence and the Lean side by side and say
   where they part.

Then, for every row of `statements.md`, old and new: do the plain words say
what the Lean says? Name each row whose words say more, or less.

## How to mark a claim

- **Checked in Lean:** you ran it. Give the scratch file's content and what
  Lean answered.
- **Worked by hand:** you reasoned it and did not run it. A claim worked by
  hand is never marked certain, however sure it seems.

## What done is

One file, `src/proposal/waist1-machine-2026-12-15/run-2/check-neon.md`:

- at the top, the statements you broke, worst first, one line each;
- a table of every statement you tried: its name, its law, the verdict for
  each of the three breaks (holds up, or broken), and how the claim is
  marked;
- for each break, the history or the Lean that shows it;
- the rows of `statements.md` whose words and Lean differ;
- what you did not get to.

## What not to touch

Change no file in the repository but `check-neon.md`. No git command that
changes anything, no commit, no push. Never read `src/app/server/env.clj` or
a `.env` file.

## The judge

Lean, for a claim checked in Lean. `proofs/LAWS.md`, for what a statement
should have said.

## Your last reply

A few lines: done or not, how many statements you tried and how many you
broke, and what stopped you if anything did.
