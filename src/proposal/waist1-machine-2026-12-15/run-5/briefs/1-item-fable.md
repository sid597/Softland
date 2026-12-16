# Stage 1: an item the mend could not close in two tries (fable, xhigh; 30 minutes, 30 tool rounds)

Read `R5/briefs/COMMON.md` first. The item, its guard and its cause are
named in the sentence that started you.

## Goal

The mend of the core (`R5/mend-report.md`) left this item red after two
tries. Close it in the core, as the law asks, in 30 minutes. What is still
open then is left out of this edition and written down. After you, the
core goes to its readers and change 2, and is then frozen.

## What exists

- The item's guard and twin in `proofs/Machine/Edition4Pairs.lean`.
- Its cause in `R5/cause-map.md`: the change, the laws, what it must not
  open. The mender's lines on it in `R5/mend-report.md`.
- `proofs/LAWS.md` at its sixth pass. `Core.lean` only in the windows you
  need; `R5/core-digest.md` is of edition 3, so check lines against the
  file.

## The judge

From `proofs/`:

```
timeout 900 lake build Machine.Core Machine.LawsDefs Machine.Reached Machine.NextAct Machine.Pairs Machine.Edition2Pairs Machine.Edition3Pairs Machine.LawsPairs
lake env lean Machine/Edition4Pairs.lean
```

Both clean, with no guard or twin that passed before failing now.

## Rules

- Change the core to what the law asks, not to what makes the guard true.
  If the law leaves the choice open, take the one that pins less, and say
  so; if it is a choice for those who use Softland, it is a default kept
  as data, and you say what the default is.
- In `Edition4Pairs.lean` only the syntax of your item's guard may change,
  never what it checks. `Reached.lean`, `NextAct.lean` and `Contract.lean`
  under the rules of `R5/briefs/1-mend.md`. `Laws/`, `LawsPairs/`,
  `Statements.lean` and `Pairs.lean` only where the core's new types force
  them to compile, meaning kept, each change named.

## Files you may write

`proofs/Machine/Core.lean`, `LawsDefs.lean`, `Reached.lean`,
`NextAct.lean`, `Contract.lean` (as `1-mend.md` says), the files above
under their rule, a section "The item: <guard>" appended to
`R5/mend-report.md`, a line in `R5/next-edition.md` if the item stays open
(the form is in `COMMON.md`; "in the readers' diff" is "not frozen yet"),
scratch under `proofs/.lake/scratch/item5/`.

## Recorded

Rule 1: the item closed or not, by cause.

## Reply

At most ten lines: closed or not, what changed in the core, every forced
change, what the next edition should do if it stays open.
