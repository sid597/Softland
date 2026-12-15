# Stage 1d: the two items the mend left (fable, xhigh)

Read `R3/briefs/COMMON.md` first.

## Goal

The mend of the core (`R3/mend-report.md`) closed every guard of
`proofs/Machine/Edition2Pairs.lean` but two. Close these two in the core,
as the law asks, in 30 minutes. What is still open then is left out of
this edition and written down. After you, the core is frozen for the run.

## The two items

1. **`f020Red`** (`Edition2Pairs.lean` around line 665; laws 17 and 21 of
   `proofs/LAWS.md`): any act of hers stops her clock. Today a challenge
   or an owner act of hers stops it; taking back a voice and sending a
   close do not, because those acts leave nothing of hers in the state and
   the clock reads only the state. The mender's view: the clock should
   read the line's record.
2. **`f025Red`** (`Edition2Pairs.lean` around lines 850-880; laws 26 and
   29): the proposed `Right.covers` holds a whole act's content, which
   makes the core's types refer to themselves in a loop. Ways out the
   mender saw: one combined type definition, or `covers` holding the act's
   id or digest instead. Choose what the law asks; if the law leaves the
   choice open, take the one that pins less and say so.

Read the two laws' text, the mend-report's lines on each item, the two
guards and their twins, and `Core.lean` only in the windows you need
(`R3/core-digest.md` gives definitions by line; it is of the core before
the mend, so check lines against the file).

## The judge

From `proofs/`:

```
timeout 900 lake build Machine.Core Machine.LawsDefs Machine.Pairs Machine.LawsPairs Machine.Laws
lake env lean Machine/Edition2Pairs.lean
```

Both clean, with no guard or twin that passed before failing now.

## Rules

- Change the core to what the law asks, not to what makes a guard true.
- In `Edition2Pairs.lean` only the syntax of `f025`'s guards may change,
  never what they check. `Statements.lean`, `LawsDefs.lean`, `Laws/`,
  `Pairs.lean` and `LawsPairs/` only where the core's new types force them
  to compile, meaning kept.

## Files you may write

`proofs/Machine/Core.lean`, the files above under their rule, and a
section "The two items" appended to `R3/mend-report.md`.

## Done

The judge clean, or what is left named in that section with what the next
edition should do. Each forced change named.

## Budget

30 minutes, 30 tool rounds.
