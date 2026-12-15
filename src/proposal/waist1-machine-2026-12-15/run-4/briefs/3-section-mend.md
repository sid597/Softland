# Stage 3, step 1: mend one section's statements (opus, high; 25 minutes, 35 tool rounds)

Read `R4/briefs/COMMON.md`, then `R4/briefs/3-sections.md`: your
section's row is where its laws, statements, faults and fifth-pass changes
are. Your section (or two) is named in the sentence that started you; the
minutes, if they differ from these, too.

## Goal

Make every statement of `proofs/Machine/Laws/X.lean` say what its law
asks, of the frozen core, before anyone breaks it or proves it. At the end
of run 3, neon still found 68% of the statements weak; a statement claimed
of every state cost six sections a second loop.

## The work

1. **Reached states.** Each statement is said of reached states
   (`proofs/Machine/Reached.lean`, the one definition) unless its law
   speaks of every state; then its comment says which words of the law do.
   Run 3's local forms (`reachedLane`, `ReachedState`, `placedStart`,
   `BaseStart`) give way to it; a statement's name stays.
2. **The 39.** For each of your section's statements that LawsCheck lists
   as proved false: if `R4/cause-map.md` puts it on a cause of the core,
   the statement keeps its words (the core was mended); if it says "the
   statement", the statement is said again as the map gives it.
3. **The fifth pass** in your section (the table's last column): ids made
   as law 54 says, the one refusal of law 59, law 3's wording.
4. **Run 3's statement faults** in your section (K251, K259, K260, K261,
   K262, K266, K288, K308, as the table places them). A row of
   `R3/ledger.md` is at line 41 + its number.
5. **Pairs.** Each statement has a pair in `LawsPairs/X.lean`: a history
   run by the machine where the guarded thing is taken and one where it is
   refused; and, for a statement with hypotheses, a `#guard` that they can
   hold together on a reached state.
6. A pending mark that a law or an answer now settles is dropped, with the
   law named. No proofs.

`LawsDefs.lean` is frozen: a definition the statements need goes in your
section's file. A change the core still needs is a line in
`R4/next-edition.md`, not a change.

Write each file whole, then run the judge once; mend and run again.

## The judge

From `proofs/`:
`timeout 900 lake build Machine.Laws.X Machine.LawsPairs.X`, clean.

## Files you may write

`proofs/Machine/Laws/X.lean`, `proofs/Machine/LawsPairs/X.lean`,
`R4/sections/X-mend.md`, `R4/next-edition.md` (append, as `COMMON.md`
says), scratch under `proofs/.lake/scratch/X/`.

## Done

The judge clean. `R4/sections/X-mend.md` (at most 50 lines): one row per
statement: changed (how, in a line) / unchanged / said of every state (the
law's words that make it so); the 39 of the section, each with the map's
verdict; new statements; what the core still needs.

## Recorded

Rule 4: which statements are said of every state, and why. Rule 6: each of
the 39 sorted by the map.

## Reply

Your reply is checked against this schema:
`{done: string, left: string[], changed?: string[], checked?: string[]}`.
`done`: at most ten lines: statements changed, new, unchanged; the judge.
`left`: statements you could not mend, each with why. `changed`: the name
of every statement whose text changed in this step, and every new one,
each as `X.name` (a breaker reads only these). `checked`: empty.
