# Stage 1: the mend of the core, edition 3 (opus, max; 90 minutes, 90 tool rounds)

Read `R4/briefs/COMMON.md` first.

## Goal

Change `proofs/Machine/Core.lean` and, where the map says so,
`proofs/Machine/LawsDefs.lean`, cause by cause in the order of
`R4/cause-map.md`, until every guard of `proofs/Machine/Edition3Pairs.lean`
passes. After two readers read your diff, the core is frozen for the run,
so what you leave out waits for the next edition.

## What exists

- `R4/cause-map.md`: each cause with its id, the change, its laws, what it
  must not open, the `_false` theorems it must turn, its guards; the order
  of mending; what is left out.
- `proofs/Machine/Edition3Pairs.lean` and `R4/red-report.md`: the red
  guards and twins, keyed by ledger id.
- `proofs/LAWS.md` at its fifth pass, for what each law says.
- `R4/core-digest.md` (edition 2's definitions with their lines);
  `R3/mend-report.md` (how edition 2 was mended), if you need it.

## The judge

From `proofs/`:

```
timeout 900 lake build Machine.Core Machine.LawsDefs Machine.Pairs Machine.Edition2Pairs Machine.LawsPairs
lake env lean Machine/Edition3Pairs.lean
```

Done when both are clean.

## Rules of the mend

- Change the core to what the law asks, not to what makes a guard true: a
  special case for a guard's fixture is a break. The two causes of rule 1
  (a hand lent to her own agent; a draft lane counting an ended right) are
  read against every change that touches a lend, a draft lane or a hand.
- It touches no statement and writes no proof. Where a new type stops a
  file of `Laws/`, `LawsPairs/`, `Statements.lean` or `Pairs.lean` from
  compiling, change only the syntax the type forces (a field, a
  constructor's arguments), never a hypothesis or a conclusion, and name
  each change with its file and line. Files under `Proofs/` may go red:
  stage 3 proves again.
- A guard of `Edition2Pairs.lean`, `Pairs.lean` or `LawsPairs/` that a law
  of the fifth pass now turns is changed, and named with the law. No other
  guard is changed. In `Edition3Pairs.lean` only the syntax of a guard with
  a `proposed shape` may change, never what it checks.
- An item you cannot close in two tries: stop on it, leave its guard red,
  name it. It goes alone, with its guard, to another session.
- Create `R4/next-edition.md` with the Write tool, with a heading and one
  line saying what it is (the changes the frozen core still needs, in the
  form `R4/briefs/COMMON.md` gives), and a line for each cause the map
  leaves out of this edition.

## Files you may write

`proofs/Machine/Core.lean`, `proofs/Machine/LawsDefs.lean`, the files above
under their rule, `R4/mend-report.md`, `R4/next-edition.md`, scratch under
`proofs/.lake/scratch/mend/`.

## Done

The judge clean, or every red item named. `R4/mend-report.md` (at most 90
lines):

- each cause of the map: closed or not, the guards it turns, the
  `_false` theorems its change is meant to turn;
- **what the judge now reads that it did not:** every new field of `State`,
  `Item`, `Policy` and `Act`, with its type and the law that asks for it
  (stage 6 holds the act's fields against the store's act form);
- every changed guard of the older files and the law that turned it;
- every forced change in `Laws/`, `LawsPairs/`, `Statements.lean`,
  `Pairs.lean`;
- what is left red and why, and what you would change next.

## Recorded

Rule 1: the causes closed and not closed, by id.

## Reply

At most ten lines: causes closed of the map's count, guards passing of the
file's count, items left red by name, forced changes in number.
