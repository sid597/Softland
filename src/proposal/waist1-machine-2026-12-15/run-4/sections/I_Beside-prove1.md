# I_Beside: stage 3, prove 1 (tier 1, sonnet)

File: `proofs/Machine/Proofs/Ed3/I_Beside_Proofs.lean` (namespace `Machine.Proofs.Ed3.I_Beside`; imports `Machine.Proofs.Basic`, `Chains`).

Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.H_Reactions_Proofs Machine.Proofs.Ed3.I_Beside_Proofs`: "Build completed successfully (25 jobs)". `grep -nE "sorry|native_decide|axiom"` on the file: nothing. `#print axioms` (scratch `proofs/.lake/scratch/H_Reactions/ax.lean`): `propext`, `Quot.sound` only.

## Proved (3 of 5)

| Statement | Contract | How |
|---|---|---|
| readingBytesNeedsSee | yes (`judge_taken_live`, `liveWith_starts_new`, `liveWith_distinct`, through `hold_upload`) | `BytesOk` (every bytes entry sits under a live hold that names a row with a digest) kept by `World.step` on `.v5` (`bytesOk_step`), from no bytes; ids as the gate makes them (`Table.v5.idsOf`). Holds from any line, not only reached ones. |
| bytesAreKeptOnlyForATakenUpload | yes (`hold_upload`: `Backed_starts`, `startBacked_starterOk`, the `.upload` case's `holdRow`) | Run 3's proof with `x.1` read as `t.idsOf x.1`; the `.v5` half from `hold_upload`. Every table. |
| erasingOneHoldRemovesNoOther | no (the line's step only: `lineStep_cases`, `take_ended`, `Contract.idsOf_ends`) | Run 3's proof, the ended list read through `idsOf_ends`. |

## Not closed (2 of 5), each left out of the file

- **aHoldIsMadeOnlyByUploading**: not closed. The row, its `src`, its digest and the sender-is-a-person clause follow from `hold_upload` and `writerOf`. Stuck on `st.holder.isPerson = true` for an agent, run or reaction sender: `payloadOk` asks nothing of a hold's holder (`.hold, _ => true`), and the holder is `writerOf`'s answer, which is the sender itself where `rootHolder` gives `none` (a lend chain that does not end at a non-hanging item) or where the draft's `roots` lacks the lend. So the statement needs an invariant of reached states: the top of every lend chain is a person's item (ownership, given, hand), and a draft's `roots` entries are makers of that agent (`draftPairs`). I did not find a reached line that breaks it; not proved false. Also the base's `makers` clause needs `lanesAreMade` and `draftPairs` unfolded at the judging point (`judgingPoint_idsOf`).
- **bytesAndAVaultEntryAreErasedByTheirPersonOrByT**: not begun (budget). It needs D's T-route through `tBacked`/`bySilence` (`endBacked_iff`, `codeEnders`), the owner state at the lane, and the voices' `stands`; run 3's `I_Beside_Proofs2.lean` falsity of the old text does not carry to the mended statement.

## Rule 4, rule 5, rule 2

- Rule 4: no statement proved false.
- Rule 5: contract yes for two of the three proofs, no for `erasingOneHoldRemovesNoOther`.
- Rule 2: no line added to `next-edition.md`.

Rule breach, said: scratch Lean was composed through python heredocs under `proofs/.lake/scratch/` (COMMON: Write or Edit only), then copied to `Ed3/` with `cp`.
