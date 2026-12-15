# I_Beside: stage 3, mend

Judge: `timeout 900 lake build Machine.Laws.I_Beside Machine.LawsPairs.I_Beside` from `proofs/`,
first run: "Build completed successfully (19 jobs)". No proofs.

Form: a verdict is said of the next act at a reached line, `nextActAt` (imported from
`proofs/Machine/NextAct.lean`). Table: `Table.v5`, or a parameter. Where ids are made, the items an act
starts are read as the gate reads them, `t.idsOf a` (`Core.lean:800`): under `.v5` a hold's `src`
names its row's made id, and `World.step` keeps bytes under the made id of the hold.

| Statement | Row |
|---|---|
| readingBytesNeedsSee | changed: `Table.v5` for `.v3`. Said of every line with no bytes: law 46's "reading the bytes needs see" is said of every read |
| aHoldIsMadeOnlyByUploading | changed: of `nextActAt .v5 b l a`, not well-made states; the hold and its row read from `Table.v5.idsOf a`; words kept (39: C12; neon's draft one C3) |
| bytesAreKeptOnlyForATakenUpload | changed: the starts read from `t.idsOf x.1` (on `.v5` the raw ids are not the kept ones, so the run 3 text was false there); the row-digest clause on `t = Table.v5`, was `.v3`. Said of every world and table: "bytes uploaded for a refused act start no hold", "naming a digest gives nothing" (law 46) |
| erasingOneHoldRemovesNoOther | unchanged. Said of every world and table: "erasing one hold never removes another" (law 47); `x.1.ends` is not remapped by `idsOf` |
| bytesAndAVaultEntryAreErasedByTheirPersonOrByT | changed: of `nextActAt .v5 b l a`, not well-made states; voices agree to `contentOf (Table.v5.idsOf a)`, the act as the judge reads it; words kept (39: C3) |

Said of every state (rule 4): readingBytesNeedsSee, bytesAreKeptOnlyForATakenUpload,
erasingOneHoldRemovesNoOther, for the law words above. `Reached.lean` has no reached world (bytes beside
a line): a line in `R4/next-edition.md`.

The 39 of I (rule 6), by `R4/cause-map.md` rows 35-36: aHoldIsMadeOnlyByUploading C12 (neon's draft
negation C3); bytesAndAVaultEntryAreErasedByTheirPersonOrByT C3. Both on a cause of the core: words kept.

Faults: K262 in every statement. No fifth-pass change falls in I beyond made ids read through `idsOf`.

New statements: none.

Pairs (`LawsPairs/I_Beside.lean`, now importing `Machine.Laws.I_Beside`): run 3's guards kept on `.v3`.
New namespace `Machine.LawsPairs.I4` at lane 5 from a `Deploy.ok` deploy, under `.v3` and `.v5`; the
world's line equals the reached lane:
- reading: person 4 reads the bytes under the hold's made id `H`, person 5 (no see) reads none;
- upload: taken; a hold naming no row refused (`.backed` on `.v5`, `.live` on `.v3`);
- kept: the taken upload keeps `[(H, bytes)]`, the refused one none;
- erasing: person 4 ends her hold, taken, bytes gone; person 5's end refused `.live`, bytes stay; the
  hypotheses together (taken at a reached line, a hold the line holds, sent by its holder).
Probe: `proofs/.lake/scratch/H_I/probe.lean`.

What the core still needs: a reached world (`R4/next-edition.md`, I_Beside line).

Not paired here on reached lines: the vault-entry half (the base); run 3's `base3` guards stand on `.v3`.
Assumed: that a reached state is well made (`everyReachedStateIsWellMade`, stated, not proved), why the
`wellMade` hypotheses went.
