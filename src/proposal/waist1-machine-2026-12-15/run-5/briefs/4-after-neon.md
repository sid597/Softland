# Stage 4: a section's one return after neon (opus, high; a fresh session; 15 minutes, 20 tool rounds)

Read `R5/briefs/COMMON.md`, then `R5/briefs/3-sections.md`. Your section
is named in the sentence that started you. You are a fresh session; the
section's earlier reasons are in its reports under `R5/sections/`.

## Goal

Neon, a breaker from another vendor, read every statement that changed in
this run: `R5/check-neon-4.md`. Each of your section's breaks that neon
**checked in Lean** and did not mark settled is taken once, here. Then one
prover, also fresh, proves what you changed (`R5/briefs/3-prove.md`,
"After neon. Only: …").

## For each such break

Hold it against the cause map, `R5/next-edition.md` and LawsCheck's list
(rule 6) first, then say which it is, one line each under "After neon" in
your report:

1. **Settled after all:** its cause is on the map or in
   `next-edition.md`, or it is the falsity LawsCheck lists. Nothing to
   change; name the cause. It is not counted.
2. **The core is wrong:** the statement says what the law asks. Keep its
   words, mark it "false on the frozen core (neon, checked in Lean)" in
   its comment, and the prover proves `_false` and writes the line, with
   its two tags of the cut.
3. **The statement is weak:** mend it to its law, with a pair that catches
   neon's history.
4. **Neon is wrong:** one line why, with the law's words, under "For the
   arbiter". Change nothing for it.

Breaks marked "worked by hand" are yours to take or leave; say which you
took.

## The judge

From `proofs/`:
`timeout 900 lake build Machine.Laws.X Machine.LawsPairs.X`, clean.

## Files you may write

`proofs/Machine/Laws/X.lean`, `proofs/Machine/LawsPairs/X.lean`,
`R5/sections/X-after-neon.md`.

## Recorded

Rule 7: of neon's checked breaks in your section, how many you found
settled, core wrong, weak, or neon wrong.

## Reply

At most eight lines: the count under each of 1 to 4, and the names of the
statements you changed and of those to prove false (a prover takes those
next), and the arbiter's lines.
