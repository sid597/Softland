# C_StoredCode, reprove tier 1 (contract road)

File: `proofs/Machine/Proofs/Ed4/C_StoredCode_Proofs.lean`, namespace `Machine.Proofs.Ed4.C_StoredCode`. Frozen core `28c5f962`.
Judge: `cd proofs; timeout 900 lake build Machine.Proofs.Ed4.C_StoredCode_Proofs` -> "Build completed successfully (17 jobs)". No `sorry`, `native_decide` or new axiom; `#print axioms` of the seven theorems (scratch `proofs/.lake/scratch/C_StoredCode/Axioms.lean`) gives only propext, Classical.choice, Quot.sound.

Brought back (7 of 7 that run 4 proved): aRunWithinItsBudgetEnds, aRunCostsNoMoreThanItsBudget, aRunGivesTheSameValueEveryTime, aLaterEditionRunsOldCodeTheSame, aStoredRuleCanOnlyRefuse_global (the second half), aRuleRefusesOnlyARowOfItsOwnPart, aRuleReadsItsPartThroughWhatTheSenderMaySee.
No statement's text changed.

- Without a mend of their text: the four Interp statements (they use no constant of the core). Contract: no.
- Through the contract (mended): aStoredRuleCanOnlyRefuse_global (`judge_eq`, `refuser_eq`), aRuleRefusesOnlyARowOfItsOwnPart (`judge_refused_rule_iff`, `Backed_placed`, `Backed_starts`, `startBacked_hangs`, `refuser_rule_iff`), aRuleReadsItsPartThroughWhatTheSenderMaySee parts 4 to 6 (`judge_taken_refusal`, `judge_refused_rule_iff`, `judge_refused_live_iff`, `refusedLive_eq_false_iff`, `liveWith_iff`); its parts 1 to 3 are definitions (contract: no).
- What moved in a step: `Body.row` has a digest and no third field (`.row v d`); `contentOf` goes through `Start.forContent` (new lemma `forContent_kind`); the judge reads the base through `Policy.atDeploy` (new `polOf_v5`, `polOf_v5_globalRules`, and `rfl` steps in `judge_global`); `State.rowsFor` takes the act (`unfold ... State.rowsFor`); `maySee` asks `holder = who ∨ holder = everyone` where `stood` asks `Item.heldBy` (part6 converts one into the other).
- Proved false: none. Sent to the full road: none. Not closed: aStoredRuleCanOnlyRefuse (stuck tier's; its first half is not here).
- Ed3's `C_StoredCode_Proofs2.lean` proves no statement (a first step toward the stuck first half); not copied.
- Recorded (change 3): 4 came back with no mend of their text, 3 through contract lemmas, 0 to the full road.
