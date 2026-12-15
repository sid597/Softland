# D_Owners: prove after neon (run 4, stage 4)

Names: anOwnerActIsJudgedByTheStateItLeaves, whoMayMakeALaneIsThePolicys,
aVoiceIsItsOwnersOwnAct, as `Laws/D_Owners.lean` holds them after neon
(`D_Owners-after-neon.md`).

## Proved

- **whoMayMakeALaneIsThePolicys**: `whoMayMakeALaneIsThePolicys_holds`, mended
  in place (`Proofs/Ed3/Stuck_Proofs.lean`). `mayMake_seat` now also returns
  the core's `pol.agents.contains (n, s.person)` clause (fable's B3, already in
  the frozen core's `mayMake`, `Core.lean:2063-2068`; the old proof dropped it
  with `-`). Contract: yes (`judge_taken_*`, `Backed_starts`,
  `startBacked_starterOk`, `starterOk_making`, `refuser_none_iff`), and
  `Invariants.makers_of_reached` as before.
- **aVoiceIsItsOwnersOwnAct**: `aVoiceIsItsOwnersOwnAct_holds`, mended in
  place (`Proofs/Ed3/D_Owners_Stuck2.lean`). The new conjunct
  `a.starts = [st] ∧ a.ends = []` is `voice_alone`: C18 read off `Backed_iff`'s
  seventh conjunct, carried across `Table.v5.idsOf` (start count kept,
  `idsOf_starts_len`; ends kept, `idsOf_ends`). Contract: yes.

## Not closed

- **anOwnerActIsJudgedByTheStateItLeaves**: its new first half is proved,
  `D_Owners3.anOwnerActIsJudgedByTheStateItLeaves_taken`
  (`Proofs/Ed3/D_Owners_Proofs3.lean`), through the contract
  (`judge_taken_refusal`, `refuser_none_iff` via tier 1's
  `D_Owners_Part1.taken_lawful`, `statesOf_idsOf`); `lawfulState` with
  `perPerson` on is `meetsLaws17And18` (`lawfulState_v5_meets`, one `simpa`).
  `anOwnerActIsJudgedByTheStateItLeaves_of_second` shows that the statement now
  needs only the old positive half. That half is still stuck where D stuck 2
  left it: a full positive `Backed` (the owner state's `startBacked` by
  `.winning`, `endBacked` of each ended ownership, ownership starts by
  `.ownerAct`). Not tried in this budget. LawsCheck's line for it is updated
  to say this.

## Proved false

None. No line added to `next-edition.md`.

## Files

Written: `Proofs/Ed3/D_Owners_Proofs3.lean` (new), and in place
`Proofs/Ed3/Stuck_Proofs.lean`, `Proofs/Ed3/D_Owners_Stuck2.lean`;
`Proofs/LawsCheck.lean` (imports `D_Owners_Proofs3`, the stuck reason).

## The judge

`timeout 900 lake build Machine.Proofs.Ed3.Stuck_Proofs Machine.Proofs.Ed3.D_Owners_Stuck2 Machine.Proofs.Ed3.D_Owners_Proofs3`:
"Build completed successfully (35 jobs)".
`timeout 1800 lake build Machine.Proofs.LawsCheck`: "build failed", and not
green. Every error is in another section's file: A_Record_Proofs2 (99, 316,
446), B_Judging_Proofs (95, 253-272), E_Permissions_Proofs (457-605),
F_Identity_Proofs (154), G_PartsReading_Proofs (285-1015). Those statements
were changed after neon and their provers are working on them at the same
time. No D file is in the list, so LawsCheck itself was not reached. It goes
green once those sections build.
