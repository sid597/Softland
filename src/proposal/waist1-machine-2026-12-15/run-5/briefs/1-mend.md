# Stage 1: the mend of the core, edition 4 (opus, max; 60 minutes, 70 tool rounds)

Read `R5/briefs/COMMON.md` first.

## Goal

Change the core, cause by cause in the order of `R5/cause-map.md`, until
every guard of `proofs/Machine/Edition4Pairs.lean` passes. After two
readers read your diff and the contract is proved again on it, the core is
frozen for the run, so what you leave out waits for the next edition.

## What exists

- `R5/cause-map.md`: each cause with its id, the change, its laws, what it
  must not open, the `_false` theorems it must turn, the contract lemmas
  it touches; the order of mending; what is left out.
- `proofs/Machine/Edition4Pairs.lean` and `R5/red-report.md`: the red
  guards and twins.
- `proofs/LAWS.md` at its sixth pass, for what each law says;
  `R5/sitting-3-answers.md`, "B (questions 1 and 2)" and "For the core's
  fourth edition".
- `R5/core-digest.md` (edition 3's definitions with their lines);
  `R4/mend-report.md` (how edition 3 was mended), if you need it.

## What you may change

- `proofs/Machine/Core.lean` and `LawsDefs.lean`, as the map says.
- `proofs/Machine/Reached.lean` and `NextAct.lean`, where the base's first
  acts make it: a reached state starts from the empty base and the first
  acts as the core now judges them, not from `State.base3`. Prefer the
  change that moves fewer guards and fixtures: if `State.base3` is the
  state the first acts reach, keep it as that, with a guard that it is
  reached.
- `proofs/Machine/Contract.lean`, only where a definition one of its
  lemmas unfolds changed: change that lemma's statement to the new
  definition, keep its name, and name it in your report. Its proofs may
  be left red: change 2 proves the contract again (`1-contract.md`).

## The judge

From `proofs/`:

```
timeout 900 lake build Machine.Core Machine.LawsDefs Machine.Reached Machine.NextAct Machine.Pairs Machine.Edition2Pairs Machine.Edition3Pairs Machine.LawsPairs
lake env lean Machine/Edition4Pairs.lean
```

Done when both are clean.

## Rules of the mend

- Change the core to what the law asks, not to what makes a guard true: a
  special case for a guard's fixture is a break. The two causes of run 3's
  rule 1 (a hand lent to her own agent; a draft lane counting an ended
  right) are read against every change that touches a lend, a draft lane
  or a hand. The deploy's lock is read against every change that touches
  the base's start or the sign-in.
- It touches no statement and writes no proof. Where a new type stops a
  file of `Laws/`, `LawsPairs/`, `Statements.lean` or `Pairs.lean` from
  compiling, change only the syntax the type forces (a field, a
  constructor's arguments), never a hypothesis or a conclusion, and name
  each change with its file and line. Files under `Proofs/` may go red:
  stage 3 proves again.
- A guard of `Edition2Pairs.lean`, `Edition3Pairs.lean`, `Pairs.lean` or
  `LawsPairs/` that a law of the sixth pass or road (b) now turns is
  changed, and named with the law. No other guard is changed. In
  `Edition4Pairs.lean` only the syntax of a guard with a `proposed shape`
  may change, never what it checks.
- An item you cannot close in two tries: stop on it, leave its guard red,
  name it. It goes alone, with its guard, to another session
  (`1-item-fable.md`).
- Create `R5/next-edition.md` with the Write tool: a heading, one line
  saying what it is (the changes the frozen core still needs, in the form
  `R5/briefs/COMMON.md` gives), and a line for each cause the map leaves
  out of this edition.

## Files you may write

`proofs/Machine/Core.lean`, `LawsDefs.lean`, `Reached.lean`,
`NextAct.lean`, `Contract.lean` (as above), the files above under their
rule, `R5/mend-report.md`, `R5/next-edition.md`, scratch under
`proofs/.lake/scratch/mend5/`.

## Done

The judge clean, or every red item named. `R5/mend-report.md` (at most 90
lines):

- each cause of the map: closed or not, the guards it turns, the
  `_false` theorems its change is meant to turn;
- the base's first acts as the core now judges them, in order, with who
  sends each and the law;
- **what the judge now reads that it did not:** every new field of
  `State`, `Item`, `Policy`, `Act` and `Table`, with its type and the law
  that asks for it (stage 6 holds the act's fields against `act.clj` and
  `R4/shapes.md`);
- every contract lemma whose statement changed, by name;
- every changed guard of the older files and the law that turned it;
- every forced change in `Laws/`, `LawsPairs/`, `Statements.lean`,
  `Pairs.lean`;
- what is left red and why, and what you would change next.

## Recorded

Rule 1: the causes closed and not closed, by id. Change 8: the act's new
fields.

## Reply

At most ten lines: causes closed of the map's count, guards passing of the
file's count, items left red by name, forced changes and changed guards in
number, contract lemmas restated.
