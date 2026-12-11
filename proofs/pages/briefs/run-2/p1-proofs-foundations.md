# Brief p1 — a prover: seven sentences of M1 proved for every history

RUN 2, 11 December 2026. For one prover. Your whole brief is this page. Work
in `/mnt/data/projects/Softland/proofs`.

## What the work is

`Softland/Theory.lean` holds 72 sentences that a design must hold
(`Theory.Holds`). M1 is a design built as a machine in `Softland/M1/`
(`Basic.lean`: the state, the verdict `judge`, what a heard act does
`effect`, the step; `Design.lean`: M1 as a `Theory.Design`, `design c` for a
code `c`, with `d0` and `d1`). A search in small worlds says each sentence
stands on M1 (`pages/6-m1-against-the-theory.md`). A search is not a proof:
its worlds have a few parties and three or four acts.

Your job is the first proofs for **every** history: the sentences that rest
on the shape of the step and on no rule of who may what. They are the ones
that no open choice of the product can turn, and every later proof stands on
their lemmas.

## Read

1. `pages/joint-check-m1.md`, section 4 ("The map for the proofs"): the
   invariants I1 to I15 in words. Yours are **I1** (the frame), **I2** (what
   a layer says is its line replayed), **I10** (points) as far as you need
   it. The page was written of d4; the machine is now d5 (`pages/m1.md`,
   "What changed from d4": each act has an id and a repeat is refused; what
   a "may" hangs on). Where the page and the Lean differ, the Lean is what
   you prove about, and you say where they differ.
2. `Softland/Machine.lean`, `Softland/Theory.lean` (the seven sentences
   below and the words they use), `Softland/M1/Basic.lean`,
   `Softland/M1/Design.lean`.
3. `proofs/README.md` for how to build.

## What to prove

For every code `c`, of `design c`:

| Sentence | What it needs, as the map has it |
|---|---|
| `RecordGrows` | I1 |
| `EveryActKept` | I1 |
| `RefusedChangesNothing` | I1, and that no answer but the lines reads a line's end |
| `NamesOnlyEarlier` | the verdict asks that each named act is on its line |
| `OnlyWithStanding L`, for every `L` | only a write changes what a layer says, and a write is heard only from one who may change each thing it says |
| `PointsKeep` | I2, I1 |
| `ActsChangeOnlyTheirLayer` | I1, and I12 for "who answers for G" (an entry is on the person's own line and makes her here: prove that it does not make her answer for G, which needs "a person who holds G or was given anything in G is here") |

Take them in that order. `ActsChangeOnlyTheirLayer` is last because one
clause of it leans on an invariant about who is here; if that invariant is
out of reach in the time you have, prove every other clause as a theorem of
its own, and say exactly what is missing.

## How

- New files only, under `Softland/M1/Proofs/`: for instance `State.lean`
  (the lemmas on `St.get`, `St.set`, `insertL`, `setSays`, `lookupS`,
  `applyCh`, the lines), `Frame.lean` (I1, I2), `Foundations.lean` (the
  seven theorems, each named after its sentence, e.g.
  `theorem recordGrows (c : Code) : (design c).RecordGrows`). Add them to
  what `lake build` builds, the way the tree does it for its other files.
- **Do not change** `Softland/M1/Basic.lean`, `Design.lean` or
  `Theory.lean`. If a definition makes a proof much harder than it should
  be, say so in your report with what you would change; do not change it.
- No `sorry`, no `native_decide`, no new axiom. End `Foundations.lean` with
  `#print axioms` for each theorem. No library beyond Lean's own.
- Write each file as soon as it builds, and build often. A theorem that is
  not finished is left out of the file, not left with a hole.
- **If a sentence turns out to be false of M1 as built**, that is a finding
  and worth more than a proof: stop on that sentence, write the shortest
  history, and go on with the next.

## Done is

- `lake build` passes for the whole tree, with the theorems you finished.
- `pages/7-m1-proofs.md` is written: for each of the seven, proved (the
  theorem's name and the axioms it rests on) or not (what is missing); the
  lemmas that later proofs can stand on, by name; and where the Lean of d5
  differs from the map of joint-check-m1.md.
- Your last message, in at most 30 lines, says the same.

## Rules of this machine

- Write only under `proofs/`. Leave `proofs/gemini/` and `Softland/M0/`
  alone. Never read `src/app/server/env.clj` or a `.env` file.
- **No command that deletes or overwrites a file**: no `rm`, no `mv` onto an
  existing file, no `git clean`, no `git checkout` of a file, no `git
  stash`. Such a command waits for an approval that nobody is there to
  give. A file you no longer need stays where it is; say so in your report.
- The shell is zsh. Do not commit: the orchestrator commits. No attribution
  line anywhere.
- A long build goes in the background with its output to a file; do not
  wait on it with `sleep`.
