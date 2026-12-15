# T_NonEscalation: prove, tier 2 (run 4, stage 3). Only: nonEscalation

Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.T_NonEscalation_Proofs2` → "Build completed successfully (21 jobs)". File: `proofs/Machine/Proofs/Ed3/T_NonEscalation_Proofs2.lean`, namespace `Machine.Proofs.Ed3.T_NonEscalation2`. No sorry, native_decide or axiom in it (grep finds the words only in the header comment). `lake env lean .lake/scratch/T_NonEscalation/p2ax.lean` → `'…T_NonEscalation2.nonEscalation_false' depends on axioms: [propext, Quot.sound]`.

**Proved: none. Proved false: `nonEscalation` (`nonEscalation_false`), at a reached lane** (not only at an unreached state). Contract: no (a closed history, `decide +kernel`).

**Not closed: none.**

## The falsity (part 1, the act as sent against the act with made ids)

Part 1 asks `backedByTheirOwners l now a`, which asks each voice the act cites to name `contentOf a`, the act as sent. Under `Table.v5` the judge reads `Table.v5.idsOf a` (`judge`, Core.lean 2271-2272), and `tBacked` asks the voice to name `contentOf (Table.v5.idsOf a)` (Core.lean 1481, 1490); the voice its owner gives names that too (`LawsPairs.T4.vote`). `contentOf` keeps each start's id through `Start.inAct a.id`, so a start sent with an id other than `⟨a.id, i⟩` gives another content as sent.

History (lane 5 of `LawsPairs.T4`, deploy `tD`): `mk (pers 1) 10 1` (person 1 makes the lane, owns it alone, T = 1); `vote ownerAct`; then `ownerAct`: person 1's owner act, timer set to 5, `replaces := some OS`, standing on `[OS, V]`, its one start sent with id `⟨aid (pers 1) 999, 0⟩` (the gate makes `⟨aid (pers 1) 75, 0⟩`). What shows it (all `decide +kernel` in the file): the line is `ReachedLane` (`reached`), `nextActAt` (`next`), at law 53's defaults (`defaults`), the act is answered `.judged .taken` (`taken`; the three verdicts `[.taken, .taken, .taken]`, `takenInTheHistory`), takes T (`takesT_ownerAct`), and the voice it cites names a content other than `contentOf ownerAct` (`voiceNamesOther`), so part 1's `v.payload = .names (contentOf a) (some x)` fails.

This is the breaker's by-hand point (break report, T row 2), which the breaker and tier 1 could not make taken: their owner acts named no owner state to replace (`ownerState`'s naming is `.must`), so `.backed` refused them. With `replaces := some OS` the act is taken, with made ids and without (`.lake/scratch/T_NonEscalation/p2a.lean`, `lake env lean`: five owner acts, all `[taken, taken, taken]`, `contentOf a == contentOf (idsOf a)` false for the three with a raw id not the made one).

Cause: the statement, not the core (the record keeps `Table.v5.idsOf a`, and the judge reads it). The mend: part 1 said of `Table.v5.idsOf a` (and the content clause, `bodyOf`, the same). Not on the cause map (row 37 is K314, the begun state) nor on `next-edition.md` before this run's line.

## Rule 4, rule 5, rule 2

- Rule 4: proved false only at a state no lane reaches: 0 (the one falsity is at a reached lane, one person).
- Rule 5: `nonEscalation_false`: contract no.
- Rule 2, the line added to `next-edition.md`: "T_NonEscalation prove 2 · stage 3 · laws 53, 54 · new … · in the readers' diff: no … · one person and her agents reach it: yes (person 1 alone)".

Not looked at further: parts 2 to 5 as true (a mended part 1 would still need them; tier 1's `keys_of_taken` and `handsToPersons_of_taken` carry part 2 and part 3's first clause; by hand, part 5 looks true: every answer kind's holder is its sender by `payloadOk`, a voice taken back only by its holder, `voiceLentBy` off at the defaults).
