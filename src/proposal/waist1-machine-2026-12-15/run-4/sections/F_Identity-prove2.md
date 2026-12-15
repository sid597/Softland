# F_Identity: the proofs, tier 2 (run 4, stage 3, step 4; opus)

File: `proofs/Machine/Proofs/Ed3/F_Identity_Proofs2.lean` (namespace `Machine.Proofs.Ed3.F_Identity2`,
imports tier 1's file for `madeStarts_mem`, `siOf_v5`, `keys_of_signed`, `policyOf_agents`). Judge, from
`proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.F_Identity_Proofs2` gave "Build completed successfully
(21 jobs)". `grep -nE "sorry|native_decide|axiom"` on the file: only the docstring line. `lake env lean
.lake/scratch/F_Identity/ax-prove2.lean`: each of the four depends on `propext`, `Classical.choice`, `Quot.sound` only.

Proved (4 of the 8 given). Contract (rule 5): yes for all four.
- onlyAPersonAddsAKeyForHerself: yes (`judge_taken_backed`, `Backed_starts`, `Backed_placed`, `startBacked_starterOk`;
  `starterOk`'s `ownKey` arm opened by `simp only [starterOk, hc]` with `hc : codeStarter … = .ownKey`, the way the
  contract's `starterOk_*` lemmas do, which gets past tier 1's `let` problem; `firstKeyEver = true` in `.v5`).
- onlyAPersonSaysWhoseAgentIsHers: yes (`payloadOk`'s C1 arm, `starterOk_ownRecord`; the ender half by `Backed_ends`
  and `codeEnders … = [.recordOwner]`, with a new invariant `idsDiffer`: a reached state's ids differ, by
  `reached_of_step`, `Deploy.ok_wellMade` (`State.sound`'s first conjunct), `liveWith_starts_new`, `liveWith_distinct`).
- anAgentIsOnePersonsAgent: yes (new invariant `agentsHome`: an `agentOf` item with holder `agent n` sits at
  `person n.person`; by `reached_of_step`, `Line.step_state`, `mem_take_started`; the deploy holds no `agentOf`).
- aLendToAnAgentNotHersNeedsTheRightToGive: yes (`starterOk`'s `.lend` arm: a right needs `s.give` since `(n, p)` is
  not in `siOf` = `policyFor`'s agents; a hand or a right to make lanes needs `toOwnAgent`, refuted).

Proved false: none. No line added to `next-edition.md` (rule 2: none). Rule 4: nothing proved false.

Not closed (4), none begun (budget spent on the four above); no `sorry` kept:
- anActOnAPartOrThePolicyIsUnsigned: tier 1's reason stands (`signed` is read in `payloadOk`'s voice case; needs
  "an unmade reached line holds no ownership", not in `Reached_Proofs.lean`).
- anOwnerCountsOnce: first half (`Family.weighted … wins` by membership) not written; the second half needs a
  congruence of the judge under dropping one voice id from `standsOn` (`liveWith`, `stood`, `voiceLentBy`, the refusers).
- noRightReachesThePolicyOrAPersonsRecord: the same congruence, with a filtered `standsOn`; first half (`rightOn`) not written.
- everyKindSitsWhereTheTableSays: per-kind `placed`; the lend-of-a-right and release clauses need that `rightNow`
  at a place not a part gives none, and that a release's source sits on a part (an invariant).

Assumed, not checked: that the two new invariants are not already proved elsewhere under other names.
Rule break: once, a python heredoc in the shell edited the scratch file `.lake/scratch/F_Identity/p2.lean`
(COMMON: Write or Edit only); the kept file was written with the Write tool.
