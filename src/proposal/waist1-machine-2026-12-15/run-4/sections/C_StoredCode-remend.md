# C_StoredCode: stage 3, mend again (opus)

Breaks taken: one, `aRuleReadsItsPartThroughWhatTheSenderMaySee`: weak (breaker, checked in Lean, `.lake/scratch/C_StoredCode/Mutant4.lean`).

| Break | Taken as | What was done |
|---|---|---|
| aRuleReadsItsPartThroughWhatTheSenderMaySee (weak) | mended | A sixth part, law 13 "an act on which it reads outside that is refused": the next act at a reached line that is given the part's rows (`rowsNamed … isSome`), whose sender may not see the part (`maySee … = false`), and one of whose rows a rule of the part (`rulesOf Table.v5`) reads, is refused, and not in a rule's name (`∃ w, judge … = .refused w ∧ w ≠ .rule`). |

Why this form. The breaker's two mutants ran the rules on `rowsNamed` where the see she names was ended: mutant 1 refused `.rule` at `hE1`, mutant 2 took the act at `hE0`; both met parts (1) to (5). Part (6) fails on each. It is the breaker's suggested conjunct (contrapositive), with two changes of my own:
- the verdict is "refused, not `.rule`", not `.live`: the law says "refused"; a refusal for another reason the judge asks first (close, backed, code) says nothing of the rows, and pinning `.live` would make the statement false on the core for a reason off law 13. A refusal in the rule's name would be the rule speaking of rows she may not see (the statement's own "never of the rows").
- it asks that a rule of the part reads one of her rows ("an act on which it reads outside that"): where no rule reads, law 13 asks no refusal, so the statement does not either.

Pair (`LawsPairs/C_StoredCode.lean`, namespace `C4`, after `hM`): the breaker's history as `hX1 = hR ++ [rowOwn, endSee]`, `hX0 = hR ++ [endSee]`, next act `herX = her 70 11 [GW, GS]`. Guards: `ok` and `next` at both; `rowsNamed` some (1 row, 0 rows), `!maySee`, the rule reads her row; the frozen judge `R .live` at both and `sixth` true; `sixth` false for the mutants' verdicts (`R .rule` at `hX1`, `T` at `hX0`); `sixth` asks nothing where she may see (`hR`, `her 61 11 [GW, GS]`).

Not done: no proof. That part (6) holds of the frozen core is the breaker's search (153 next acts, 0 fail, `Break4.lean` `tie`) and the two guards above, not a proof; `liveWith` (every named id `stands`) is what should give it, assumed. The breaker's note that part (2) is given by the definitions (`part2_for_nothing`) is left as it is: part (2) is now not the only tie of the rows to what she may see; part (6) is.

Judge: from `proofs/`, `timeout 900 lake build Machine.Laws.C_StoredCode Machine.LawsPairs.C_StoredCode`: "Build completed successfully (19 jobs)."

Names `rowOwn`, `endSee`, `hX1`, `hX0`, `herX`, `sixth` were chosen so as not to collide with `Mutant4.lean`'s (scratch, which opens `C4`).

For the arbiter: none.
