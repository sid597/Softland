# I_Beside, prove2 (tier 2, frozen core 28c5f962)

File: `proofs/Machine/Proofs/Ed4/I_Beside_Proofs2.lean` (namespace `Machine.Proofs.Ed4.I_Beside2`). Only: `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` (stuck row 15).

Judge: `cd proofs && timeout 900 lake build Machine.Proofs.Ed4.I_Beside_Proofs2` gives "Build completed successfully (43 jobs)". `grep -c "sorry\|native_decide\|^axiom"` on the file: 0. `lake env lean .lake/scratch/I_Beside/ax2.lean` (`#print axioms`): propext, Classical.choice, Quot.sound. `git diff --stat 28c5f962 -- Core.lean LawsDefs.lean Contract.lean`: empty.

## Proved (1 of 1)

- `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` (`…_holds`). Contract: yes. `judge_taken_backed`, `Backed_ends`, `endBacked_iff`; the enders of a hold or vault entry in `Table.v5` are `[.holder, .winning]` (`codeEnders_hv`, by `rfl`). `.holder` gives the first disjunct. `.winning` goes through `tBacked_iff`, with these steps:
  - The bySilence disjunct cannot hold. Its ends are seat ids. By `Stuck.inv_reached` (ids differ, `ownersAsSaid`), a seat id is the id of a live ownership, and `find` of e returns that ownership, which is not a hold or vault entry.
  - `stands` for each cited voice: `liveWith_iff`'s standsOn clause. Its `outside` disjunct asks `find = none`, but a cited voice is found.
  - Content and state: the voice clause of `tBacked` with `voiceKeepsState = voiceDiesWithState = true` in v5.
  - Holder is the seat's person: a new invariant `VoiceHeld` (every voice hangs on a started ownership with its holder), proved on reached states by `reached_of_step`. Each step uses `payloadOk_voice` of D part 1, tier 1. Ids differ, and `ownersAsSaid_some` gives the seat's live ownership as that same item.
  - Bodies: `payloadOk` holds `.names` only for a voice, and `tBacked` starts no voice (`body_of_payloadOk`, `mem_idsOfId`).
  - Wins: `personsOf srcs ⊆ votersOf` with `wins_mono` of D part 3. A seat id names one person (`seat_person`, from `ownersAsSaid` and ids that differ).

Tier 1's four gaps, as closed here: (1) `startedIdsDiffer` and `ownersAsSaid` on reached states were already proved in `Stuck_Proofs` (`inv_reached`). (2) No lemma was needed. (3) `payloadOk`'s `| _, _ => false`. (4) `VoiceHeld`.

## Proved false

None. Rule 4: none at an unreached state.

## Not closed

None.

## Recorded

- Rule 5: the one proof goes through the contract (yes), with two invariants over reached states (`Inv` of `Stuck_Proofs`, `VoiceHeld` new here).
- Rule 2: no line added to `next-edition.md`. Nothing in the core was found wrong.
- Change 6: no step died by evaluation. The only `rfl` on table entries is `codeEnders_hv` (two kinds).
- Rule 11: files were written only by Write and Edit. One shell python call opened the file to read it and wrote nothing.
