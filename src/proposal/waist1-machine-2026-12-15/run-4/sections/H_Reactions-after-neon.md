# H_Reactions after neon (stage 4)

## After neon

- Break 5, `storedCodeWritesOnlyWhereItsCauseSat` (neon, checked in Lean, `Break_G_H_I_J_T_U.lean` `answerM_H_B7`): **3, the statement is weak.** C10 of the cause map is the core's half (`released` read the payload only, mended in edition 3 by B7); this is the statement's own text, which kept `.see` where the core asks `seesPart`. Laws 26, 35, 45: a release narrowed to one exact act does not see the part, so it releases nothing of it. Mended: the source right's clause asks `seesPart r' = true` and the narrowed release's clause asks `seesPart (narrowedTo l.state.started it r) = true` (as `released`, `Core.lean:1542`).
- Pair: `LawsPairs/H_Reactions.lean`, namespace `HAfterNeon`, neon's history (release on part 5 to reaction 7, lend of write on part 6, the release narrowed to `.exact 5`, a row on part 5): the core refuses the reaction's row into part 6 `.backed`; the narrowed release has `see` true (old words held) and `seesPart` false (new words fail); it is the one release the act stands on, and the act is not in its cause's place.

## Changed text

- `Machine.Laws.storedCodeWritesOnlyWhereItsCauseSat` (two clauses and its comment).

## Judge

`timeout 900 lake build Machine.Laws.H_Reactions Machine.LawsPairs.H_Reactions`: "Build completed successfully (19 jobs)."

## Recorded (rule 7)

Of neon's checked breaks in H: settled 0, core wrong 0, weak 1, neon wrong 0.
