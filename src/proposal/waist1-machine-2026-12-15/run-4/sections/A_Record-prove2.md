# A_Record: stage 3, step 4, tier 2 (opus, high)

Only: aVerdictReadsOnlyThePersonsItNames. File: `proofs/Machine/Proofs/Ed3/A_Record_Proofs2.lean` (namespace `Machine.Proofs.Ed3.A_Record2`, imports tier 1's file). Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.A_Record_Proofs2`: "Build completed successfully (25 jobs)". `grep -n "sorry\|native_decide\|axiom"` on the file: only the comment line 16. `#print axioms` (`.lake/scratch/A_Record/Axioms2.lean`, run with `lake env lean`): propext, Classical.choice, Quot.sound only.

## Proved (1 of 1)

| Statement | Through the contract? |
|---|---|
| aVerdictReadsOnlyThePersonsItNames | yes (`judge_eq` into `refusedLive`, `backedOk`, `refusal`; `polOf`, `siOf`, `rootsOf`, `outsideOf`, `nowOf`; `Backed_placed`; `judgingPoint_idsOf`, `idsOf_place`, `idsOf_sender`; tier 1's `siOf_eq_pol`) |

How: `judge_reads` proves the judge equal on two bases whose policies at the judging point agree as `Policy.sameByLaw3` of the act as the gate reads it (`Table.v5.idsOf a`); `sameByLaw3_idsOf` carries the hypothesis from `a` to `idsOf a` (made ids change only the starts' ids: `madeStarts_filterMap`, so `Act.persons`, `Act.agentsNamed`, `statesOf` are unchanged). Then: `draftPairs` reads only the sender's makers, and only for an agent sender (the last clause, by `isPerson = false`); `Backed` reads the keys only through `signed`, the agents only as `contains (n, p)` for an agent `n` the act names (`named_holder`), and the longest chain; `refuser` reads the persons through the ownership test and `mayMake`, the agents through `actRoot` (`find?` of the sender agent, `find_of_filter`). Run 3's congruences (`payloadOk_congr`, `startBacked_congr`, `backed_congr`, `draft_congr`, `refuserW`) copied and mended for the new `Backed` (C7, C8, `roots`) and `draftPairs`.

**The statement holds of every state, not only of reached lanes** (shown by: the proof binds the `ReachedLane` hypothesis as `_` and never uses it; the build above). Run 3 needed `NoOwnPart` because `placed` let a voice hang at a part from a source there; on the frozen core `placed`'s hanging branch is only for a lend or a release (`Core.lean` 1298-1316), so a voice, an ownership or a lane on a part is not placed (`placed_part`, `v5_sits_part` by `rfl`), and an own-key kind sits on a person's record, which a part is not (`v5_ownKey` by `decide`). The mender's choice of a reached lane (rule 4) is therefore stronger than needed; nothing to change in the core.

## Proved false: none (rule 4: 0 of 0 at an unreached state)

## Not closed: none

## Recorded

Rule 5: 1 proof, through the contract: yes. Rule 2: no line added to `next-edition.md` (nothing false). Scratch: `.lake/scratch/A_Record/t2probe.lean` (three lemmas checked with `lake env lean` before the file took them), `t2build.log`, `Axioms2.lean`. Not read: `env.clj`, any `.env`. No staging, no commit; every file written with Write or Edit.
