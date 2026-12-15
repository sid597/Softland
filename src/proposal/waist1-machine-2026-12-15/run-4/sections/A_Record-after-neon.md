# A_Record after neon (stage 4)

## After neon

- Break 12, `aVerdictReadsOnlyThePersonsItNames` through `Policy.sameByLaw3` (neon, checked in Lean, `Break_A_B.lean` `judgeM_A`): **3, the statement is weak.** Not on the map: `next-edition.md` line 20 (C19, K275) is the frozen `Policy.sameFor` asking every agent; this is A's own relation asking an agent's rights to make lanes at any place. Law 3: "for an agent in a lane it made while the lane is a draft, its lend in the base (law 55)". Mended: new `Laws.Act.readsItsMakers s a` (off a part; or a sender not a person, in a lane whose first owner state is the sender's own, or a lane not yet made); `Policy.sameByLaw3` now takes the state, `sameByLaw3 s a x y`, and asks the sender's makers only where `readsItsMakers` holds. The core's reading (`draftPairs`, `Core.lean:2251`: makers of the sender agent only when the first owner state's holder is that agent) sits inside it.
- Pair: `LawsPairs/A_Record.lean`, namespace `AAfterNeon`, neon's history (lane 5 made by person 1, lend of part 5 to agent ⟨4, 9⟩, the agent's row): `readsItsMakers` false, `sameByLaw3` holds of `bND` and `bND_withMaker`, the core takes both, `judgeM_A` takes one and refuses the other.

## Changed text

- `Machine.Laws.Act.readsItsMakers` (new), `Machine.Laws.Policy.sameByLaw3` (new first argument `s : State`, last conjunct), `Machine.Laws.aVerdictReadsOnlyThePersonsItNames` (passes `l.state`).
- Pairs: the decidable instance and three `#guard`s of the older namespaces take the new argument.
- Not in the judge: `Proofs/Ed3/A_Record_Proofs2.lean` (`sameByLaw3_idsOf`, line 99; line 316) uses the old signature and the old last conjunct; the prover after redoes it.

## Judge

`timeout 900 lake build Machine.Laws.A_Record Machine.LawsPairs.A_Record`: "Build completed successfully (19 jobs)."

## Recorded (rule 7)

Of neon's checked breaks in A: settled 0, core wrong 0, weak 1, neon wrong 0.
