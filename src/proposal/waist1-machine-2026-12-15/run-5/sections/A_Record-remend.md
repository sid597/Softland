# A_Record, stage 3 second mend (run 5, on `Frozen: 28c5f962`)

Opus, 16 December 2026. Breaks taken: one, `aTakenActWritesOnlyAtItsOnePlace: weak` (the breaker's `R5BreakA.mutant_passes`, `mutant1_passes`, `mutant2_passes` in `proofs/.lake/scratch/A_Record/r5_s2_mutant.lean`).

- `aTakenActWritesOnlyAtItsOnePlace`: **mended**. The `Table.v5` conjunct now asks of each used id a per-id test, `usesUp s (Table.v5.idsOf a) u` (new definition in `Laws/A_Record.lean`): a voice it stands on whose content is the kept act (law 53), or the source of a start of the act that is a write (not a permission, not a narrowing: laws 24, 26), which it stands on, whose right now covers one exact act and reaches the act, or a right above that source in its chain of lends covering the same act (law 29). And a positive half: every `u` the test names is in `ended` after the act. Comment says it, with the break's name.
- Pairs (`LawsPairs/A_Record.lean`, all `#guard`, run by the judge): in `A5`, the voice for way 7 is named by `usesUp` and was not in `s.ended ++ a.ends`, so a step that ends nothing (mutant 2) fails the positive half; in the new namespace `A5D7` (frozen fixtures `AfterRead.Neon`, `Edition4Pairs` now imported): person 4's lend of her exact cover to her agent is taken, stands on `d7ExId`, the old disjunct held of it, `usesUp` is false, the core does not end it and then takes the agent's one exact act, so a step that ends it (mutant 1) fails the first half; and person 4's own row made from her exact cover is taken, `usesUp` names the cover, the core ends it.
- Counts (rule 7): of the breaker's one checked break, mended 1, marked core 0, for the arbiter 0.

Judge, from `proofs/`: `timeout 900 lake build Machine.Laws.A_Record Machine.LawsPairs.A_Record`: "Build completed successfully (21 jobs)", exit 0; the only warning is `Machine/Reached.lean:283` (frozen, not this step's).

Assumed, not checked: that the statement as mended holds of the frozen core. By hand: `usesUp` is `usedBy`'s two lists (`Core.lean` 2555-2583) asked one id at a time; the filter of what is already ended or named only drops ids that are in `ended` anyway, so both halves hold of `State.take`. That is the prover's.

Rules: the two Lean files edited with the Edit tool; this report with Write; one read-only `python3` print of a slice of the pairs file (no write). Nothing for `next-edition.md`.
