# Stage 3, step 1: mend one section's statements, on the full road (opus, high; 25 minutes, 35 tool rounds)

Read `R5/briefs/COMMON.md`, then `R5/briefs/3-sections.md`: your
section's row is where its laws, statements, false and stuck ones and
sixth-pass changes are. Your section (or two) is named in the sentence
that started you. Only a section on the full road (change 3; the map's
"The two roads") comes here.

## Goal

Make every statement of `proofs/Machine/Laws/X.lean` say what its law
asks at the sixth pass, of the frozen core, before anyone breaks it or
proves it. Only what changed: a statement whose law and whose core did not
move keeps its words.

## The work

1. **The map's restatements.** For each of your section's statements that
   `R5/cause-map.md` ("The 10") gives to "the statement": say it again as
   the map gives it (K337, K339, K342, K343; K341 by sitting 3, line 6).
   If `R5/tries/<name>.md` holds a restatement checked in Lean, start from
   it. For one the map gives to a cause of the core, the statement keeps
   its words.
2. **The sixth pass** in your section (the table's column): a law whose
   words changed is read again, and a statement that no longer says it is
   said again. Laws 16, 23, 31 and 56: the base's first acts are judged
   (road (b)); a statement that began the base from `State.base3` is said
   of reached states as `Reached.lean` now defines them.
3. **The causes the map names in your section:** a statement whose
   meaning moved with the core's change (a new field, a new party, a lock)
   is said again where it must be, and only there.
4. **Reached states.** Each statement is said of reached states
   (`Reached.lean`) and of `Table.v5` (or the table as a parameter) unless
   its law speaks of every state; then its comment says which words of
   the law do. The next act at a reached line is `NextAct.lean`'s.
5. **Pairs.** Each changed or new statement has a pair in
   `LawsPairs/X.lean`: a history run by the machine where the guarded
   thing is taken and one where it is refused; and, for a statement with
   hypotheses, a `#guard` that they can hold together on a reached state.
6. A pending mark that a law or an answer now settles is dropped, with the
   law named. No proofs.

`LawsDefs.lean` is frozen: a definition the statements need goes in your
section's file. A change the core still needs is a line in
`R5/next-edition.md`, not a change.

Write each file whole, then run the judge once; mend and run again.

## The judge

From `proofs/`:
`timeout 900 lake build Machine.Laws.X Machine.LawsPairs.X`, clean.

## Files you may write

`proofs/Machine/Laws/X.lean`, `proofs/Machine/LawsPairs/X.lean`,
`R5/sections/X-mend.md`, `R5/next-edition.md` (append, as `COMMON.md`
says), scratch under `proofs/.lake/scratch/X/`.

## Done

The judge clean. `R5/sections/X-mend.md` (at most 50 lines): one row per
statement: changed (how, in a line, and why: map / sixth pass / cause) /
unchanged / said of every state (the law's words that make it so); the
section's false and stuck ones, each with the map's verdict; new
statements; what the core still needs.

## Recorded

Change 3: the statements whose text changed, and why. Rule 4: which
statements are said of every state, and why. Rule 6: each false one
sorted by the map.

## Reply

Your reply is checked against this schema:
`{done: string, left: string[], changed?: string[], checked?: string[]}`.
`done`: at most ten lines: statements changed, new, unchanged; the judge.
`left`: statements you could not mend, each with why. `changed`: the name
of every statement whose text changed in this step, and every new one,
each as `X.name` (a breaker reads only these). `checked`: empty.
