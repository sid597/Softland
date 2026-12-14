Model fable, effort xhigh. Waits for `mend-list.md` (on disk). Reads `check-laws-v3.md` if it is on disk when the statements are reached.

# Bring the machine page and its Lean core in line with LAWS.md v3 (step 2a of run 2)

## The goal

`proofs/MACHINE.md` and the Lean core under `proofs/Machine/` state one
machine under the laws of Waist 1. They were written and proved against the
laws as they stood before Sid's third pass of 15 December. Bring the page,
`Core.lean`, `Statements.lean`, `Pairs.lean` and the table for Sid
(`statements.md`) in line with `proofs/LAWS.md` as it is now ("v3", commit
`a1bb6a51`). The list of what has to change is
`src/proposal/waist1-machine-2026-12-15/run-2/mend-list.md`: read it whole
before anything else. It says what must become true and which law forces
it; how it is written in Lean is yours.

You do not prove. A second session ("reprove") gets the proofs green after
you.

## What exists

All paths are from `/mnt/data/projects/Softland`.

- `proofs/LAWS.md`: the authority. Its last section, "The third pass", says
  what each of Sid's fifteen answers changed; section L says what is open.
- `proofs/MACHINE.md`: the machine page, 17 sections.
- `proofs/Machine/Core.lean` (1,264 lines): the machine as computable Lean.
  `Table.machine` is the table of the page's §11, `Table.page` the laws as
  written before the third pass.
- `proofs/Machine/Statements.lean`: 57 statements, each a named `Prop`.
- `proofs/Machine/Pairs.lean`: a test pair for each, 178 `#guard` checks.
- `proofs/Machine/Proofs/`: the proofs. Not yours to change.
- `src/proposal/waist1-machine-2026-12-15/statements.md`: each statement in
  plain words, for Sid to read once.
- `src/proposal/waist1-machine-2026-12-15/core-report.md` and
  `proofs-report.md`: how the core was built, what was found, and the mend of
  three holes (proofs-report, section 9).
- `src/proposal/waist1-machine-2026-12-15/run-2/`: `mend-list.md` (your
  list), `sort.md` (where each finding of the first run went, and which law
  closes each old clash), `in-symbols-draft.md` (a draft for the page's new
  last section, out of date in the places it names), `check-laws-v3.md` (if
  it exists: a check of the laws page against Sid's words).
- `proofs/PASS-3.md`, last section "After the third pass": the new questions
  P15, P16 and L20 to L26 that the mend list refers to. None is answered.
- The build: Lean 4.36.0, run from `proofs/`.
  `lake build Machine.Core Machine.Statements Machine.Pairs` builds your
  three files; `lake build Machine` builds the proofs and their check too.
  The shell is zsh.

## What done is

1. **`Table.page` is untouched** as a value, and every pair that runs on it
   still passes. It is the record of the old laws and their checked clashes.
2. **A table value for v3 exists** (`Table.v3`), and items 1 to 10 of the
   mend list are in `Core.lean`. Where v3 says a thing is data or a default,
   it is a field with that default, not a branch.
3. **Each of the 57 statements is held against v3** (mend list, item 11).
   `statements.md` gains a column that says stands, restated or retired,
   with the reason in a few words, and a pending mark only for the reasons
   the mend list names. Every new or restated statement is marked
   **[new, unread]**. The plain words of every row say what its Lean says:
   read all of them, not only the ones you change.
4. **Every new or restated statement has a test pair** in `Pairs.lean`, and
   every `#guard` passes. For each check you add to the core, weaken it in a
   scratch copy outside the repository and see a pair fail; where none
   fails, add the pair that does.
5. **`lake build Machine.Core Machine.Statements Machine.Pairs` is green**,
   with no `sorry`, no `axiom`, no `partial`, no `opaque` and no
   `native_decide` in the three files.
6. **`MACHINE.md` follows the Lean**, section by section, with a paragraph
   in its header for this change. §13 is law 58's four assumptions; §14 says
   that its own test fired and what still holds; the page gains a last
   section, "In symbols" (mend list, item 12).
7. **A report**, `src/proposal/waist1-machine-2026-12-15/run-2/mend-core-report.md`:
   - for each item of the mend list: done, done differently (how and why) or
     not done (why), with the definitions of `Core.lean` and the sections of
     `MACHINE.md` it touched;
   - every statement that changed, old sentence and new;
   - which files of `proofs/Machine/Proofs/` no longer build, and for each
     the definition whose change broke it. This is the next session's
     starting point;
   - anything in v3 that the machine could not follow, any two laws that
     clash, any question the laws do not answer. Do not settle these: say
     what you found and what the Lean does meanwhile.

The proofs will break where a definition changes. That is expected. Change
an existing definition only where the law asks for it, and add beside it
where that says the same, so that fewer proofs have to be found again. Never
keep a wrong definition to save a proof, and never weaken a statement so
that it is easier to prove.

## What comes to Sid

Every change to a statement (through `statements.md`), every clash between
two laws, and every new question (through your report; the main session
puts them to him). You write no law and decide no open question. Where a
choice of yours stands in for an unanswered one, the Lean comment and the
row say so.

## What not to touch

- `proofs/LAWS.md` and `proofs/PASS-3.md`.
- `proofs/Machine/Proofs/` and `proofs/Machine.lean`.
- Everything else under `proofs/` (`Softland/`, `sketch-2026-12-13/`,
  `gemini/`, `waist1-abstraction/`, the other pages), `src-store/`,
  `NOW.md`, and any file not named above.
- No `git add`, no commit, no push: the main session commits. Other sessions
  work in this tree, so leave every file outside your own alone.
- Never read `src/app/server/env.clj` or a `.env` file.

## The judge

`lake build` for the Lean; `proofs/LAWS.md` v3 for what the Lean should say;
the pairs for whether a check bites.

## Your last reply

At most 15 lines: done or not, the files you wrote, the count of statements
that stand, were restated and were retired, and what stopped you if anything
did. Everything else goes in the report.
