# Stage 1: the mender's one return after the read (opus, max; a fresh session; 30 minutes, 35 tool rounds)

Read `R4/briefs/COMMON.md` first. You are a fresh session: the first
mender's context is long by then (rule 9), so everything you need is named
here.

## Goal

The two readers broke the mended core. Each break they **checked in Lean**
comes back to the core once, here, with a guard. After you, the runner
freezes the core; what you cannot close waits for the next edition.

## What exists

- `R4/core-read-fable.md` and `R4/core-read-neon.md`: the breaks, each
  marked checked in Lean or worked by hand, with its history or its Lean
  (scratch under `proofs/.lake/scratch/read-fable/` and `neon-read/`).
  Only the checked ones are yours; the sentence that started you may name
  them.
- `R4/cause-map.md` (the causes and what each must not open),
  `R4/mend-report.md` (what the mend did), `proofs/LAWS.md` at its fifth
  pass.
- `proofs/Machine/Edition3Pairs.lean`, the guards.

## The work

For each checked break, in turn:

1. Hold it against the law. If you hold the reader wrong, write one line
   why, with the law's words, and go on: it is a disagreement in writing
   and goes to the arbiter (stage 4).
2. Otherwise add its guard and a twin to `Edition3Pairs.lean`, under a
   heading "After the read", keyed `read-<reader>-<n>`, and see it fail.
3. Mend the core to the law, not to the guard.

Two tries an item. An item still open is left red, named, and written to
`R4/next-edition.md` (the form is in `COMMON.md`; "in the readers' diff" is
"yes", and the reader is named).

## The judge

From `proofs/`:

```
timeout 900 lake build Machine.Core Machine.LawsDefs Machine.Pairs Machine.Edition2Pairs Machine.LawsPairs
lake env lean Machine/Edition3Pairs.lean
```

Both clean but for the items you name, and no guard or twin that passed
before failing now. The rules of `R4/briefs/1-mend.md` ("Rules of the
mend") hold.

## Files you may write

`proofs/Machine/Core.lean`, `proofs/Machine/LawsDefs.lean`,
`proofs/Machine/Edition3Pairs.lean` (new guards only, under their heading),
forced syntax in `Laws/`, `LawsPairs/`, `Statements.lean`, `Pairs.lean`
(each named), a section "After the read" appended to `R4/mend-report.md`,
`R4/next-edition.md` (append), scratch under `proofs/.lake/scratch/mend/`.

## Recorded

Rule 3: for each reader, how many of its checked breaks were mended, held
wrong, or left; and any new field of `State`, `Item`, `Policy` or `Act`
added to the mend-report's list.

## Reply

At most ten lines: breaks taken per reader, mended, held wrong (by name),
left red; the judge.
