# F_Identity: prove after neon (run 4, stage 4, opus, high)

The three statements the mender after neon changed (`F_Identity-after-neon.md`),
on the frozen core `af839ec6`, `Table.v5`.

## Proved (3)

- **anActOnHerKeysIsSigned**: redone in place, `Proofs/Ed3/F_Identity_Proofs.lean:146`.
  Backed's C8 clause gives `signed ∨ firstKey`. The new hypothesis is
  `¬ firstKey` read as a Prop. `firstKey (idsOf a) = true` gives each conjunct
  of it: the one start is mapped back through `madeStarts`, and the sender is
  a person through `Place.owner?`, so `holdsKey`'s `isPerson` holds. Contract: yes.
- **onlyAPersonAddsAKeyForHerself**: redone in place, `Proofs/Ed3/F_Identity_Proofs2.lean:62`.
  The new one-key conjunct comes from the length clause of `.ownKey`'s
  unsigned arm. A new lemma `madeStarts_filter_length` carries it from the act
  as made to the act as sent. Contract: yes.
- **everyKindSitsWhereTheTableSays** (stuck at the end of stage 3): new file
  `Proofs/Ed3/F_Identity_Proofs3.lean`, namespace `Machine.Proofs.Ed3.F_Identity3`.
  Each clause is read off the parts of `placed`: its sits clause, the lend
  clause, B13's narrowing clause and the `.person` clause. The rest come from
  the start's `baseOnly` (the base-only clause) and its shape (a row's slot).
  A lend or a release of a right is on a part for this reason: off a part,
  `rightOn` gives none, so the `.lend` starter's match finds no right to lend
  from (`lend_right_on_part`). A release's payload is a right by `payloadOk`.
  Contract: yes (`judge_taken_backed`, `Backed_placed`, `startBacked_iff`,
  `shapeOk_iff`, `startBacked_payloadOk`, `startBacked_starterOk`).

## Proved false: none. Not closed: none.

## The judge

From `proofs/`:
- `timeout 900 lake build Machine.Proofs.Ed3.F_Identity_Proofs2`: "Build completed successfully (21 jobs)".
- `timeout 900 lake build Machine.Proofs.Ed3.F_Identity_Proofs3`: "Build completed successfully (23 jobs)".
- `timeout 1800 lake build Machine.Proofs.LawsCheck`: "95 statements of the laws
  proved, 10 proved false, 16 stuck, of 121", "Build completed successfully
  (137 jobs)".

LawsCheck changes: it imports `F_Identity_Proofs3`, and the stuck entry for
`everyKindSitsWhereTheTableSays` is gone. The two files of earlier tiers were
edited in place because the brief that started this session said so.

## Recorded

- Rule 4: no statement proved false.
- Rule 5: all three proofs go through the contract.
- Rule 2: no line added to `next-edition.md`.
- A slip of rule 11: one edit of `F_Identity_Proofs3.lean` (five text
  replacements) was made by a Python script run from the shell rather than
  the Edit tool. The file's later edits were made with the Edit tool.
- A scratch probe: `proofs/.lake/scratch/F_Identity/Probe.lean` (`#print placed`).
  It showed that `placed`'s lend test is a real match on the payload, so the
  core is right there.
