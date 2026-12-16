# I_Beside, stage 3 mend (run 5, edition 4, frozen 28c5f962)

Opus, 16 December 2026. Files: `proofs/Machine/Laws/I_Beside.lean` (written
whole), `proofs/Machine/LawsPairs/I_Beside.lean` (new namespace `I5`).

**The judge:** `timeout 900 lake build Machine.Laws.I_Beside Machine.LawsPairs.I_Beside`
(run with H's two): "Build completed successfully (23 jobs)". The first run
failed on one guard of mine (a twin stamped at a base point that does not
exist without `hers1`); restamped at point 4, clean.

## Statements

| Statement | Row | Why |
|---|---|---|
| `readingBytesNeedsSee` | changed: said of a `ReachedWorld Table.v5` (`Reached.lean`), where run 4 said it of any line with no bytes and any history | cause D15 / K331 (the map's road for I: "D15 says its three of a reached world") |
| `aHoldIsMadeOnlyByUploading` | changed: for an agent the base keeps for a person at the judging point (new `keptFor`), the hold is that person's; the root-of-lend clause now only for a sender that is no person and no kept agent (a run, a stored reaction, an agent kept for nobody) | sixth pass, law 47 (3rd A, K318); cause D3 |
| `bytesAreKeptOnlyForATakenUpload` | changed: a step from a `ReachedWorld t` by the next act at its line (`nextActAt t`), table still a parameter | D15 / K331; "said of every table" kept: "bytes uploaded for a refused act start no hold" is said of every upload |
| `erasingOneHoldRemovesNoOther` | changed: as above | D15 / K331; every table: "never removes another" is said of every erasure |
| `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` | unchanged (comment only: "her own bytes" reads the hold's holder, now the agent's person) | laws 47, 48, 52 kept their erase words; law 53's place-naming is in `contentOf`, the core's |

Rule 4: no statement is said of every state any more; two are said of every
table (the words above). The new pending mark: an agent kept for nobody
(**pending section L**; law 47 names no person, the map's ledger line 3).

## False and stuck (rule 6)

None of I is false. Stuck: `aHoldIsMadeOnlyByUploading`, the map's route 14
(D3, `rootHolder_person_reached`, the reached world), I's prover;
`bytesAndAVaultEntryAreErasedByTheirPersonOrByT`, route 15 (`endBacked_iff`
with `tBacked_iff`), I's prover.

## Pairs (`LawsPairs.I5`, the machine begun empty, `firstActs`, `Table.v5`)

- Person 1 keeps agent ⟨1, 9⟩ (a base act); person 4 lends it write on
  part 5. Its upload with the hold held by person 1 taken, by person 4
  refused `.backed`. Twin, the agent kept for nobody: person 4 taken,
  person 1 refused.
- Hypotheses together: reached, point exists, judge `.taken`, a hold among
  the made starts, `keptFor … = some 1`; twin `keptFor … = none`.
- Reached world: the lane's acts run by `World.step` from `World.emptyLane 5`
  equal the reached lane; the bytes sit under the hold, read by persons 1
  and 4; person 1's erase taken and the bytes gone.

## New statements

None. New definition: `keptFor`.

## What the core still needs

Nothing found; no line added to `R5/next-edition.md`.
