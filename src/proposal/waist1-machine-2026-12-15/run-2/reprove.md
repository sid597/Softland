Model opus, effort high. Waits for the reply of mend-core and its report, `mend-core-report.md`.

# Get `lake build Machine` green again (step 2b of run 2)

## The goal

The Lean core of the machine (`proofs/Machine/Core.lean`) and its statements
were changed to follow the laws of the third pass. The proofs under
`proofs/Machine/Proofs/` were written for the core before that change, and
some no longer build. Find the proofs again, so that every statement in
`proofs/Machine/Statements.lean` has a theorem of exactly its type and
`lake build Machine` is green.

## What exists

All paths are from `/mnt/data/projects/Softland`.

- `proofs/Machine/Core.lean`, `Statements.lean`, `Pairs.lean`: the machine,
  its statements and a test pair for each. Read-only for you.
- `proofs/Machine/Proofs/`: twelve files. `Basic.lean` and `Chains.lean`
  hold the lemmas; `Check.lean` fails the build unless each statement has a
  theorem of its exact type, under `Machine.Proofs`, that rests on no axiom
  but Lean's three (`propext`, `Classical.choice`, `Quot.sound`), and unless
  the count is the number it names.
- `src/proposal/waist1-machine-2026-12-15/run-2/mend-core-report.md`: what
  changed in the core, which statements were restated or retired, and which
  proof files broke and why. Start there.
- `src/proposal/waist1-machine-2026-12-15/proofs-report.md`, sections 6 to 9:
  how each statement was proved the first time.
- `src/proposal/waist1-machine-2026-12-15/statements.md`: each statement in
  plain words.
- The build: Lean 4.36.0, from `proofs/`: `lake build Machine`. The shell is
  zsh.

## The rules

- `Core.lean`, `Statements.lean` and `Pairs.lean` are read-only. If a
  statement cannot be proved as it stands, it is not yours to change.
- No `sorry`. No `axiom`. `decide` and `decide +kernel` yes; `native_decide`
  no.
- Three attempts at a statement, each a different approach. Then record it
  and move on.
- A statement that is stuck goes into a list in `Check.lean`, by name, with
  one line saying why. `Check.lean` then passes when every statement is
  either proved or in that list, and prints the two counts. A statement that
  you show to be false is listed with the name of a checked theorem that
  holds the history against it.
- A theorem for a statement that was retired is kept under a name of its own
  if it still holds and says something about the old laws; otherwise it is
  taken out, and the report says so.

## What done is

- `lake build Machine` is green, from `proofs/`, and again in a fresh copy
  outside the repository.
- `#print axioms` on each proved statement shows nothing beyond Lean's
  three.
- A report, `src/proposal/waist1-machine-2026-12-15/run-2/reprove-report.md`:
  a table of every statement (proved, proved again after the change, stuck,
  false), why each new proof holds in one line, and for each stuck or false
  one the three attempts and what a mend would have to change.

## What comes to Sid

Nothing directly. A stuck or false statement goes to the main session
through the report; it decides whether the core or the statement goes back
to be mended.

## What not to touch

- `Core.lean`, `Statements.lean`, `Pairs.lean`, `proofs/MACHINE.md`,
  `proofs/LAWS.md`, `proofs/PASS-3.md`, `statements.md`.
- Everything under `proofs/` outside `proofs/Machine/Proofs/` and the import
  lines of `proofs/Machine.lean`.
- No `git add`, no commit, no push: the main session commits. Other sessions
  work in this tree, so leave every file outside your own alone.
- Never read `src/app/server/env.clj` or a `.env` file.

## The judge

`lake build Machine`, and `Check.lean` inside it.

## Your last reply

At most 15 lines: green or not, how many statements are proved and how many
are stuck or false (by name), the files you wrote, and what stopped you if
anything did. Everything else goes in the report.
