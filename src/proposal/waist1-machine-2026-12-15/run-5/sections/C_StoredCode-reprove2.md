# C_StoredCode, reprove tier 2 (contract road). Only: aStoredRuleCanOnlyRefuse

File: `proofs/Machine/Proofs/Ed4/C_StoredCode_Proofs2.lean`, namespace `Machine.Proofs.Ed4.C_StoredCode2`. Frozen core `28c5f962`.
Judge: `cd proofs; timeout 900 lake build Machine.Proofs.Ed4.C_StoredCode_Proofs2` -> "Build completed successfully (17 jobs)" (linter warnings only). `grep -nE "sorry|native_decide|^axiom"`: only the header's sentence. `#print axioms` (scratch `proofs/.lake/scratch/C_StoredCode2/Axioms.lean`, `lake env lean`): only propext, Classical.choice, Quot.sound.

| Statement | Result | Contract |
|---|---|---|
| aStoredRuleCanOnlyRefuse | **not closed** (first half). Second half stays proved by tier 1 as `C_StoredCode.aStoredRuleCanOnlyRefuse_global` | no (nothing here reads the judge) |

Proved false: none. Sent to the full road: none. No line added to `R5/next-edition.md`. The cause map already routes this statement to the stuck tier (`R5/cause-map.md` line 489).

What the file holds, all proved:
- Run 4's helpers (`Ed3/C_StoredCode_Proofs2.lean`), copied with their text; they built on the frozen core with no mend: `find_append_ne`, `chainLive_append`, `ancestors_append`, `rootHolder_append`, `not_mem_ancestors`, `slotItems_append`, `slotItems_append_own`, `isLatest_append`.
- New, the fuel step run 4 stopped on (its point 1): `rk` (place of an id's first item), `src_earlier0` (under `hangsOnEarlier l []`, what a hanging item's `src` names has a strictly smaller `rk`), `chainLive_fuel`, `ancestors_fuel` (hangOnly = true), `rootHolder_fuel`: the walk gives one answer at every fuel above `rk`. No invariant of distinct ids is needed (the first-match place strictly falls).
- New, the reads at each one's own fuel `started.length + 1`, with `it` appended against without: `chainLive_append_len`, `stands_append`, `ancestors_append_len`, `hangsUnder_append`, `chainLength_append`, `rootHolder_append_len` (hypotheses: `srcFree l it.id`, `hangsOnEarlier l []`, `it.id ≠ i`; `stands` also the empty slot).

Where it stuck (what the stuck tier needs, in order):
1. The reached invariant `whatHangsHangsOnAnEarlierSource Table.v5` (stated in `Reached.lean` line 250, proved nowhere on edition 4): by `reached_of_step` and `mem_take_started`, with `startBacked_hangs` giving a hanging start's source among the old `started` or an earlier start of the same act (assumed, not checked in Lean). This is what feeds `H` above at the statement's `l.state.started`.
2. `ancestors _ false` (hangOnly = false) is not bounded by `hangsOnEarlier` (it follows `src` of items that do not hang); where the judge calls it at the line's fuel, it needs its own argument or a check that no such call is made.
3. The congruence of `judge` over `started ++ [it]`, read by read (run 4's report, point 2: liveWith, the voice check, seesItem, judgingPoint, draftPairs/ownerState/unmade/openOf, all of Backed, viewOf, levelAt, then `rulesOf` the one read that moves), ending through `judge_eq` and `refuser_eq`. Not begun: the budget (45 rounds, 25 minutes) went to the fuel step.

Rule 11: once, I edited a scratch file (`.lake/scratch/C_StoredCode2/Fuel.lean`) through a python one-liner; every later write used Write or Edit. No kept file was written that way.

Recorded (change 3): 0 proofs brought back (tier 1 had brought back all run 4 proved); 0 through a contract lemma; 0 to the full road.
