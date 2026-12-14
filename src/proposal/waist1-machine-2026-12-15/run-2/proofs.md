Model opus, effort high. Waits for the reply of gate-1 (`proofs/Machine/Laws.lean`) and for the reply of the reprove (`lake build Machine` green).

# The proof loop: prove the laws of v3 on the machine (run 2)

## The goal

Gate 1 wrote a statement for every law of `proofs/LAWS.md` that had none,
in `proofs/Machine/Laws.lean`, with a test pair for each. Prove them, one
after another, on the machine of `proofs/Machine/Core.lean`.

## What exists

All paths are from `/mnt/data/projects/Softland`.

- `proofs/Machine/Core.lean`: the machine. `proofs/Machine/Laws.lean`,
  `LawsDefs.lean`, `LawsPairs.lean`: the new statements, their definitions
  and their pairs. `proofs/Machine/Statements.lean` and `Pairs.lean`: the 57
  older statements. All read-only for you.
- `proofs/Machine/Proofs/`: the proofs of the 57, with their lemmas in
  `Basic.lean` and `Chains.lean`, and `Check.lean`, which fails the build
  unless every statement of `Statements.lean` has a theorem of exactly its
  type that rests on no axiom but Lean's three.
- `src/proposal/waist1-machine-2026-12-15/run-2/gate-1-report.md`: which
  statement states which law, which are pending and why, and what gate 1
  expects to be hard.
- `src/proposal/waist1-machine-2026-12-15/run-2/reprove-report.md` and
  `src/proposal/waist1-machine-2026-12-15/proofs-report.md`: how the older
  statements were proved.
- `src/proposal/waist1-machine-2026-12-15/statements.md`: every statement in
  plain words.
- The build: Lean 4.36.0, from `proofs/`: `lake build Machine`. The shell is
  zsh.

## The rules

- Statements and pairs are read-only: `Laws.lean`, `LawsDefs.lean`,
  `LawsPairs.lean`, `Statements.lean`, `Pairs.lean`, and `Core.lean` with
  them. If a statement cannot be proved as it stands, it is not yours to
  change.
- No `sorry`. No `axiom`. `decide` and `decide +kernel` yes; `native_decide`
  no.
- Three attempts at a statement, each a different approach. Then record it
  and move on. Come back only when a later proof gives a lemma that the
  stuck one lacked.
- A pending statement is proved like any other: it is stated for the law as
  it stands.
- Take the cheap ones first (what holds by the shape of the step), then the
  rest, and leave non-interference, non-escalation and law 4 under every
  interleaving for when their lemmas exist.

## The files you write

- `proofs/Machine/Proofs/Laws/`: the proofs, in as many files as read well.
  A theorem for the statement `Machine.Laws.x` is `Machine.Proofs.Laws.x`.
- `proofs/Machine/Proofs/LawsCheck.lean`: as `Check.lean`, for the
  statements of `Laws.lean`. It passes when every statement is either
  proved, by a theorem of exactly its type on no axiom but Lean's three, or
  named in a list in that file with one line saying why it is stuck. It
  prints both counts. A statement that you show to be false is in the list
  with the name of a checked theorem that holds the history against it.
- The import lines of `proofs/Machine.lean`, for the new files.
- `src/proposal/waist1-machine-2026-12-15/run-2/proofs-report-2.md`.

## What done is

- `lake build Machine` is green, from `proofs/` and again in a fresh copy
  outside the repository, with both checks in it.
- The report has a table of every statement of `Laws.lean`: proved, stuck or
  false; for a proved one, why it holds in one line; for a stuck one, the
  three attempts and what is missing; for a false one, the history, and
  whether the law, the statement or the core is at fault as far as you can
  tell.
- `#print axioms` on each proved statement shows nothing beyond `propext`,
  `Classical.choice` and `Quot.sound`.

A theorem here is about this model. It does not say that the store does what
the model does, and the report does not say so either.

## What comes to Sid

A statement that is false: it means that a law, its sentence or the machine
is wrong, and the main session takes it to him. You decide none of the
three.

## What not to touch

- The read-only files above, `proofs/Machine/Proofs/Check.lean` and the
  proofs of the 57 (use their lemmas; add new lemmas in your own files).
- `proofs/LAWS.md`, `proofs/PASS-3.md`, `proofs/MACHINE.md`, `statements.md`,
  and everything else under `proofs/`.
- No `git add`, no commit, no push: the main session commits. Other sessions
  work in this tree, so leave every file outside your own alone.
- Never read `src/app/server/env.clj` or a `.env` file.

## The judge

`lake build Machine`, with `LawsCheck.lean` inside it.

## Your last reply

At most 15 lines: green or not, how many statements are proved, stuck and
false (the stuck and the false by name), the files you wrote, and what
stopped you if anything did. Everything else goes in the report.
