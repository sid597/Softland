Model fable, effort high. Waits for `math-sources.md` (on disk). Writes one page.

# Write the seeds page, in symbols (finding m of run 2)

## The goal

Part of the math that two other models and four blind papers found in the
laws of Waist 1 never reached the machine page. Sid asked where it went. Run
2 placed each piece ([sort.md](sort.md), the table under "Finding m"): some
become statements for the Lean, some a step of the run, and the rest belong
on a page of their own. Write that page,
`src/proposal/waist1-machine-2026-12-15/run-2/seeds-in-symbols.md`: each seed
in symbols, with plain words beside the symbols, marked **forming** or
**seed**.

- **forming**: a law of `proofs/LAWS.md` already asks for it, or run 2 gives
  it a place (a gate-1 statement, the fusion step). Say which law and which
  place.
- **seed**: no law asks for it. It is a longer road.

## What exists

All paths are from `/mnt/data/projects/Softland`.

- `src/proposal/waist1-machine-2026-12-15/run-2/math-sources.md`: the source
  passages, copied word for word from the record, in eight sections, each
  passage with its author and record id. Three passages are marked "copied
  as written" because other sources call them wrong. Section 7 holds a
  disagreement on which resolvers commute with overlay: both sides are there.
- `src/proposal/waist1-machine-2026-12-15/run-2/sort.md`: where each piece
  goes, and what was dropped on purpose and why.
- `src/proposal/waist1-machine-2026-12-15/run-2/in-symbols-draft.md`: the
  notation of the machine page's coming last section. Use the same letters
  for the same things.
- `proofs/MACHINE.md`, §17 "Seeds": seven seeds in one line each. Another
  session is editing this file now; read it, do not change it.
- `proofs/LAWS.md`: the laws, with section L for what is open. Laws 11, 12
  and 44 (the interpreter), 37 to 39 (reading, rows, conflict), 21 (silence).
- `proofs/PASS-3.md`, last section: the questions open after the third pass.

## What goes on the page

1. **The dual game**: who can block. `W*`, `T*`, veto players, silence in
   dual form. Forming.
2. **The metered evaluator**: one evaluator, `⟨c, σ⟩ ⇓ v` at a cost in steps,
   bytes and depth, and its four roles (a sign-in verifier at the door, a
   lane rule and an index fold in the gate, a stored reaction in the core's
   runner) as four limits on it. Forming: laws 11, 12 and 44 have no object
   in the machine yet, and the exact operations are open in section L.
3. **The read side**: the laws of `(M, ▷, inherit)`; the conflict of a cell
   as a set, not a winner; which ways of picking a winner commute with
   putting layers together, with both sides of the record's disagreement.
4. **The store-level theorems and the two global ones** (replay under every
   interleaving, fusion to bounded tables, footprints; non-interference;
   non-escalation): one short entry each that states the theorem in symbols
   and points to where run 2 takes it. They are not seeds; they are here so
   that the page shows the whole of what was left out.
5. **The seeds of the sources**: fractional and time-bounded leases,
   encrypted parts, the map of information flow, proof-carrying editions or
   rules, and any other that the sources mark as a seed.
6. **The seeds of `MACHINE.md` §17**: seat kinds as stored winning sets; a
   threshold for each owner power; a root of identity in the policy with
   proofs on acts; time read from the base point; groups as lenders; a second
   base as a second coordinate of the stamp; a retention label; and layers as
   gluing, with the conflict as what stops the gluing.

For each entry:

- what it would give a person or an agent who uses Softland, in one or two
  plain sentences;
- the math: the definitions and the statement, in symbols, as its source
  wrote it, with the record id. Where you tidy the notation to match the
  machine's, say so; where two sources differ, show both;
- how it would attach to the machine: a value of the table, a column of the
  measure, a new thing the judge reads, or the read side only;
- **forming** or **seed**, and for forming: the law and the place;
- what is known to be wrong or unsettled about it.

## What done is

- The page exists, reads top to bottom without the sources open, and is not
  longer than it needs to be: about 300 lines at most.
- Every formula has a source id or is marked as yours.
- A name of known math is used only where it says which facts come free, and
  the fact is said beside it. A symbol is defined where it first appears.
- Nothing on the page is presented as decided, proved or built unless the
  sources show a proof, and then it says where.
- The page's header says: every line is a session's or a quoted source's,
  nothing here is Sid's decision, and nothing here is proved unless marked.

## What comes to Sid

The page, to read when he wants the math that was left out. It asks him
nothing.

## What not to touch

Change no file but `seeds-in-symbols.md`. No `git add`, no commit, no push.
Never read `src/app/server/env.clj` or a `.env` file. The shell is zsh.

## The judge

The sources: a formula on the page must be findable in `math-sources.md`
under the id given, or be marked as yours.

## Your last reply

At most 15 lines: done or not, the file you wrote, how many entries are
forming and how many are seeds, and what stopped you if anything did.
