# Section C (stored code): the mend of stage 2

Against the frozen core `d7a609cc`. Judge: `lake build Machine.Laws.C_StoredCode
Machine.LawsPairs.C_StoredCode`, clean. No names changed. The proofs in
`Machine/Proofs/Laws/ADCode.lean` of the three mended statements no longer
match them and go to the prover.

## The statements

| statement | laws | what was done |
|---|---|---|
| `aRunWithinItsBudgetEnds` | 11, 12 | unchanged. Neon is right that it is off the core, and the core holds no interpreter (its rules are four closed forms), so law 11 cannot be said of the core. It stays a claim about any set of operations in `LawsDefs.Interp`. The core's need is below. |
| `aRunCostsNoMoreThanItsBudget` | 11, 12 | unchanged, for the same reason. "Bytes" are the declared cost of an operation. `Interp` has no measure of `σ`, so the bytes really held cannot be stated. That is a need of the core, not something to mend in the statement. |
| `aRunGivesTheSameValueEveryTime` | 4, 11 | unchanged. Neon is partly right: "no I/O" holds by the type of `Ops.run`, as the docstring already says. The statement says what can be said, that a run which has ended is fixed. |
| `aLaterEditionRunsOldCodeTheSame` | 6, 11 | unchanged. Neon is right that `judge` never reads `Stamp.edition`. Law 6 has nothing in the core to be said of. This is a core need, not a statement fault. |
| `aStoredRuleCanOnlyRefuse` | 13 (K083, F109) | mended. It is now said on `judge Table.v3`, not on `Allowed` with `r :: v.rules`. Storing one more rule item in a fresh slot leaves every verdict the same or turns it into `.refused .rule`. The new item has a fresh id, is not ended, and is not named by the act. One more global rule in every base point does the same. A rule on a stale write counts only beside a stored one: the part's first such rule changes the setting (K083: the default is the first value of the setting) and is not claimed. This catches neon's mutants, a `rulesOf` that drops older rules and a rule that overrides Backed/Live. |
| `aRuleRefusesOnlyARowOfItsOwnPart` | 13, 19, 36, 39 (F036) | mended as neon asked. The part rule must be `isLatest` in its slot, so a lifted rule no longer satisfies it. The stale default counts only where the part stores no latest stale rule. It now reads `Table.v3.stale`, not a hard-coded `.latest`. Added: the act's place is a part (`∃ n, a.place = .part n`), which is the law's "into its own part". This conjunct is not checked on the core. If `Backed` lets a row outside a part reach level 3, the prover will find it. |
| `aRuleReadsItsPartThroughWhatTheSenderMaySee` | 13 | mended. It now states `Table.v3.code.rulesBySee = true`. It states what `viewOf Table.v3` gives the refusers: the part's rows if `maySee`, otherwise `none`. The `Rule.objects` facts are now said under the table's own flag, not a hard-coded `true`. A `viewOf` that leaks rows, or `rulesBySee := false`, now breaks it. The whole-verdict claim that the rows don't matter stays in U's `nonInterference`. |

Pending: none. Laws 14 and 15 have no statement, as in gate 1 §2 C. They cannot be stated on this core, or lie outside a judge.

## New pairs (`LawsPairs/C_StoredCode.lean`)

- Stored rule. A rule in fresh slot (0,7) turns A's taken row into `R .rule`: added to the state by hand, and run on the machine as `ruleIn 900 7`. `freshRule` checks that the hypotheses can hold together. A global rule refuses the same row. Storing the first stale `never` lets `r3 501` through; `storesStale` is false there, so the statement does not cover that case. Beside a stored `never`, adding `stale .latest` refuses it.
- Own part. `[at5, row10]` gives `[T, R .rule]`, with the latest rule 560 objecting. `[at5, at100, row10]` gives `[T, T, T]`, with 560 no longer the latest. The stale default refuses only in `sStale`, where no stale rule is stored, and not in `sNever`.
- Sender may see. D's view after `[dWrite, bigRule]` has rows `none`; A's has rows. `rulesBySee` is guarded.

## What the core still needs (next edition)

- Law 11/12: rules, folds, verifiers and reactions as programs of one interpreter, with a cost in steps and in bytes actually held. Also what a rule run over its budget does, which no law says yet.
- Law 6: a verdict that reads the edition of the act's code (`Stamp.edition`). Then "old code runs the same" can be said of `judge`.
- Law 14: a fold that can fail, a stale mark, and one index for each part.

## After the break (`C_StoredCode-break.md`)

- Breaks on statements 1-4 (`Interp`, no core constant): left as they are. They are the next edition's (above).
- 7a, mended: the third part now ends with `objects … none = true → ∃ rs', says … rs' = true`. Without rows she is refused only on a row the rule refuses for some rows. I checked by hand, form by form, that this holds of the core. Guards: `bigRowsAtMost 5 0` on rows of 3 and 9.
- 7b, mended: added the breaker's sentence. An act that starts a row to which a latest part rule or a global rule objects is not taken by `judge Table.v3`. It is unproved; the prover checks the level-below-3 case (`levelAt`). Guard: D's row of 9 after `[dWrite, bigRule]` is `R .rule`, and her row of 3 is `T`.
- Judge: clean.

## After the prover (`C_StoredCode-prove.md`)

- `aStoredRuleCanOnlyRefuse` is false as it stood. Its counterexample is a state no lane reaches, where an item hangs on the new rule's id before that id is started. Mended with the second road: a hypothesis that no item of `s.started` has `src`, `replaces`, `givenFrom` or `lentFrom` equal to the new id. The name is kept. Pair: `sHangs`, the prover's item added to `lane3`, fails `freshRule`, and the earlier pairs still pass `freshRule`. Judge: clean.

## After neon (`check-neon-2.md`, rows 18-24, section 3 items 12-16)

- 16 `aRuleReadsItsPartThroughWhatTheSenderMaySee` (checked in Lean, `badJudgeCall4`): **3, too weak**. Mended with a fifth conjunct. On `judge Table.v3`, an act refused in a rule's name has a row to which a rule of `rulesOf` or a global rule objects, run as `Table.v3` runs it (`rulesBySee`) on what the sender may see. Statement 6 already caught this mutant; 7 now catches it alone. Pair: `rule10` (`bigRowsAtMost 10 1`). D's blind row of 5 is taken, and call 4 would refuse it. Her row of 11 is `R .rule`. Judge: clean.
- 12-15, the Interp statements (worked by hand): left as they are; the next edition's, as above.
- Counts: 1: 0, 2: 0, 3: 1, 4: 0.
