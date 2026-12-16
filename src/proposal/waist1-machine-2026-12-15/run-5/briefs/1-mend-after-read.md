# Stage 1: the mender's one return, after the reads and change 2 (opus, max; a fresh session; 40 minutes, 45 tool rounds)

Read `R5/briefs/COMMON.md` first. You are a fresh session: the first
mender's context is long by then (rule 9), so everything you need is named
here.

## Goal

The two readers, the contract's prover and the ten tries broke the mended
core. Each break **checked in Lean** comes back to the core once, here,
with a guard. After you, the runner freezes the core; what you cannot
close waits for the next edition.

## What exists

- The breaks, each marked checked in Lean or worked by hand, with its
  history or its Lean; only the checked ones are yours, and the sentence
  that started you may name them:
  - `R5/core-read-fable.md` and `R5/core-read-neon.md` (scratch under
    `proofs/.lake/scratch/read-fable5/` and `neon-read5/`);
  - `R5/contract-report.md`: a contract lemma or an invariant false of the
    mended core (scratch under `proofs/.lake/scratch/contract5/`);
  - `R5/tries/<name>.md`: a statement of run 4's ten still false, whose
    mend the map gives to the core (scratch under
    `proofs/.lake/scratch/try5/`). One still false whose mend is the
    statement's is not yours: stage 3's mender takes it from the try.
- `R5/cause-map.md` (the causes and what each must not open),
  `R5/mend-report.md` (what the mend did), `proofs/LAWS.md` at its sixth
  pass.
- `proofs/Machine/Edition4Pairs.lean`, the guards.

## The work

For each checked break, in turn:

1. Hold it against the law. If you hold the break wrong, write one line
   why, with the law's words, and go on: it is a disagreement in writing
   and goes to the arbiter (stage 4).
2. Otherwise add its guard and a twin to `Edition4Pairs.lean`, under a
   heading "After the read", keyed `read-<reader>-<n>`, `contract-<lemma>`
   or `try-<name>`, and see it fail.
3. Mend the core to the law, not to the guard.

Two tries an item. An item still open is left red, named, and written to
`R5/next-edition.md` (the form is in `COMMON.md`; "in the readers' diff"
is "yes", and the finder is named). A guard of what this edition leaves
out stays as `#guard !<name>` in a last section, with its line of
`next-edition.md`, as run 4 did.

## The judge

From `proofs/`:

```
timeout 900 lake build Machine.Core Machine.LawsDefs Machine.Reached Machine.NextAct Machine.Pairs Machine.Edition2Pairs Machine.Edition3Pairs Machine.LawsPairs
lake env lean Machine/Edition4Pairs.lean
```

Both clean but for the items you name, and no guard or twin that passed
before failing now. Then rerun the checked scratch files of the breaks you
mended and say what each now gives. The rules of `R5/briefs/1-mend.md`
("What you may change", "Rules of the mend") hold. A contract lemma you
restate is named; its proof goes back to change 2's prover for one more
build.

## Files you may write

`proofs/Machine/Core.lean`, `LawsDefs.lean`, `Reached.lean`,
`NextAct.lean`, `Contract.lean` (as `1-mend.md` says),
`proofs/Machine/Edition4Pairs.lean` (new guards only, under their
heading), forced syntax in `Laws/`, `LawsPairs/`, `Statements.lean`,
`Pairs.lean` (each named), a section "After the read" appended to
`R5/mend-report.md`, `R5/next-edition.md` (append), scratch under
`proofs/.lake/scratch/mend5/`.

## Recorded

Rule 3: for each reader, how many of its checked breaks were mended, held
wrong, or left. Change 2: of the contract's and the tries' breaks, how
many were mended, held wrong, or left. Any new field of `State`, `Item`,
`Policy`, `Act` or `Table` added to the mend-report's list.

## Reply

At most ten lines: breaks taken per finder, mended, held wrong (by name),
left red; contract lemmas restated; the judge.
