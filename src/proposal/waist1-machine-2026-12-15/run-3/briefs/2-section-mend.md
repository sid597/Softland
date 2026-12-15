# Stage 2: mend one section's statements (opus, high)

Read `R3/briefs/COMMON.md`, then `R3/briefs/2-sections.md` for where your
section's material is. Your section is named in the sentence that started
you.

## Goal

Make every statement of `proofs/Machine/Laws/X.lean` say what its law asks,
against the frozen core, before anyone tries to prove it. In run 2 neon
broke 69% of these statements as too weak, empty or off target.

## The work

1. Each statement neon broke (and each "statement" row of `faults.md` for
   your section) is mended, or you write in one line why neon is wrong.
2. Each statement has a pair in `LawsPairs/X.lean`: a history run by the
   machine where the guarded thing is taken and one where it is refused,
   and, for a statement with hypotheses, a `#guard` that they can hold
   together.
3. A statement that rests on a question no answer has reached keeps its
   pending mark. A new law with no statement (59 in B, 60 in F) gets one.
4. No proofs. Names of statements that other files use stay; a statement
   replaced by a new one keeps its name, or the report names the change.

Write each file whole, then run the judge once; mend and run again.

## The judge

From `proofs/`:
`timeout 900 lake build Machine.Laws.X Machine.LawsPairs.X`, clean.

## Files you may write

`proofs/Machine/Laws/X.lean`, `proofs/Machine/LawsPairs/X.lean`,
`R3/sections/X-mend.md`.

## Done

The judge clean. `R3/sections/X-mend.md` (at most 50 lines): one row per
statement: mended (how, in a line) / neon wrong (why) / unchanged / pending
(which question); new statements; anything the core still needs.

You may get one more message after a breaker has read your file. Then you
mend only the breaks it marks **checked in Lean**, and write one line of
disagreement for each you think wrong, in the same report.

## Budget

The minutes and tool rounds named when you were started.
