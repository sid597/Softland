For carbon (`gemini-4-carbon-high`, through the `agy` command line). Waits for the reply of mend-core (`proofs/Machine/Core.lean` at v3). Works in `proofs/Fusion/` and changes nothing in `proofs/Machine/`.

# Fusion and replay: the fold machine against a store with bounded tables (run 2)

## The goal

The machine under the laws of Waist 1 is a fold: its state is what you get
by running every act of a line, in order, from the first. A store cannot
work that way. It keeps tables and, for each act, reads and writes a few
rows. Two theorems connect them, and Lean is the judge of both:

1. **Fusion.** The fold machine equals a store with bounded tables. Define
   such a store, in which the work for one act is bounded by the size of
   that act and not by the length of the history, and prove that for every
   history it gives the same verdicts as the fold machine and that its
   tables are the folds.
2. **Replay.** Lanes, the base and the core's runner can be interleaved in
   any order that keeps each line's own order, with each act's base point
   existing when it is judged. Every such interleaving gives every line the
   same record.

The idea of fusion is yours (carbon's) and the footprints are neon's; both
are from 14 December. This is the step that states them on the machine as
it now is and proves them.

## What exists

All paths are from `/mnt/data/projects/Softland`.

- `proofs/Machine/Core.lean`: the machine. `State` holds what the judge
  reads; `judge`, `step` and `run` are the fold; `Line` keeps every act with
  its verdict; `runBase` runs the base as a line that reads its own record;
  `Store.run` runs several lanes; `Table.v3` is the table for the laws as
  they are. Read-only.
- `proofs/MACHINE.md`: the machine as a page, with a last section in
  symbols. §16 ends with the sentence this step makes good on: "the
  refinement from this fold machine to a store with bounded tables. That
  last step is where Rama enters."
- `proofs/LAWS.md`: the laws. Law 3 (lanes have no order between them, and
  what a verdict may read), law 4 (a second run gives the same tables),
  law 5 (the door stamps only a base point that exists), law 7 (the judging
  point).
- `src/proposal/waist1-machine-2026-12-15/run-2/math-sources.md`, section 4:
  the passages of 14 December, word for word. Carbon's fusion is there only
  as a goal. Neon's footprints `wr(g)`, `rd(g)` and `obs(φ)` are there, and
  a bisimulation of neon's that was proved before the papers, on an older
  model. No frame lemma is stated anywhere: stating it is part of this
  work.
- `src/proposal/waist1-machine-2026-12-15/audit-module-rama.md`, section 4.1:
  the tables that the store has today, for a sense of what a table is
  there.
- `proofs/Fusion.lean` and the folder `proofs/Fusion/`: a Lake library of
  its own, already in `proofs/lakefile.toml`. Build it with
  `lake build Fusion`, from `proofs/`. Lean 4.36.0. The shell is zsh.

## What to build

- **The table store.** Tables with keys that a point read can answer: an
  item by its id; the latest item of a slot; whether an id is ended; what a
  place has reached; the count for a root person and a part; the line's
  record of act ids; whatever else the judge asks. One step reads and writes
  rows. Say in a definition what "bounded" means: what is counted, and
  against what.
- **The footprints.** For an act and a state: the rows it reads and the
  rows it writes. One frame lemma: an act's verdict and its writes depend
  only on the rows of its read footprint. From it, two acts whose
  footprints do not meet give the same result in either order.
- **Fusion.** For every history: the table store and the fold machine give
  the same verdicts, and each table holds what the fold over that history
  gives.
- **Replay.** From the frame lemma: every interleaving that keeps each
  line's order gives each line the same record. Say exactly which
  interleavings are meant, and what is assumed of the base points.

Where the fold machine cannot be met with bounded work (a walk up a chain of
lends, a scan of open challenges), say so, show it, and say what the store
would have to keep to bound it. That is a finding, and it is as useful as a
proof.

## What done is

- `lake build Fusion` is green, with no `sorry`, no `axiom`, no `partial`,
  no `opaque` and no `native_decide`. What is not proved is left as a named
  `Prop` with no proof, never as a `sorry`.
- A report, `src/proposal/waist1-machine-2026-12-15/run-2/fusion-report.md`:
  each theorem in plain words with its Lean name; what is proved for every
  history and what only by running examples; each named goal that is not
  proved, and how far it got; where the fold cannot be bounded.
- Each claim in the report is marked "checked in Lean" or "worked by hand".
  A claim worked by hand is not marked certain.

A theorem here is about these two models. It does not say that the store on
`main` does what the table store does.

## What not to touch

- `proofs/Machine/` and `proofs/Machine.lean`: nothing there changes. Other
  sessions are building it; run `lake build Fusion` and not
  `lake build Machine`.
- Everything else in the repository but `proofs/Fusion/`,
  `proofs/Fusion.lean` and your report.
- No git command that changes anything, no commit, no push. Never read
  `src/app/server/env.clj` or a `.env` file.

## The judge

Lean: `lake build Fusion`.

## Your last reply

A few lines: green or not, the theorems proved by name, the goals left
open, and what stopped you if anything did.
