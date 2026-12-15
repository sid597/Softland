# F_Identity: the second mend (run 4, stage 3, step 3)

Breaks taken: one, `everyKindSitsWhereTheTableSays` (weak, checked in Lean by the breaker).

| Break | Done |
|---|---|
| everyKindSitsWhereTheTableSays (weak) | **mended.** "Sits where its source sits" is now said only of a lend that carries no right (a hand, a right to make lanes); a lend of a right joins the on-a-part clause (laws 29, 34, 56: "a right is on a part"). Comment says so, and drops "a voice's ownership lent on the fixed path" (no taken case: the breaker's `example`). |

What shows it:

- Judge, from `proofs/`: `timeout 900 lake build Machine.Laws.F_Identity Machine.LawsPairs.F_Identity`
  gave "Build completed successfully (19 jobs)."
- Pair (`LawsPairs/F_Identity.lean`, after "a lend of a right sits on the part its source sits on"):
  the breaker's history (lane 5 made by person 1, then her right on part 5 lent from her
  ownership `S` to agent ⟨1, 9⟩) is taken, the lend sits on `.part 5` and `S` on `.fixed`;
  the same lend placed on `.fixed` is refused. Both guards pass in the judge's build.
- `lake env lean .lake/scratch/F_Identity/r4-break.lean` against the mended statement:
  `R4F.everyKindSitsWhereTheTableSays_false` no longer closes (line 47: the lend's clause
  now needs a payload that is not a right), so it depends on `sorryAx`; the file's other
  theorems are unchanged (`[propext]`).

Not taken here (the breaker's note, by hand, not a checked break): `onlyAPersonAddsAKeyForHerself`
could say a taken unsigned act starts one key. Left as it is.

Assumed, not checked: that the mended statement holds of the frozen core (its prover's work).
For the arbiter: none.
