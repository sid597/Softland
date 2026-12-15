# A_Record: prove after neon. Only: aVerdictReadsOnlyThePersonsItNames

File: `proofs/Machine/Proofs/Ed3/A_Record_Proofs3.lean` (namespace `Machine.Proofs.Ed3.A_Record3`, imports tier 1's `A_Record_Proofs`). Tier 2's `A_Record_Proofs2.lean` is not touched; it no longer builds against the mended `Policy.sameByLaw3 s a` and LawsCheck now imports `A_Record_Proofs3` in its place (the one import line changed).

Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.A_Record_Proofs3`: "Build completed successfully (25 jobs)". `timeout 1800 lake build Machine.Proofs.LawsCheck`: "94 statements of the laws proved, 10 proved false, 17 stuck, of 121" and "Build completed successfully (135 jobs)" (LawsCheck checks the axioms: Lean's three only). No `sorry`, `native_decide` or axiom in the file.

## Proved (1)

- **aVerdictReadsOnlyThePersonsItNames**, of every state (the reached-lane hypothesis is not used). Contract: yes (`judge_eq`, `Backed_placed`, `siOf_eq_pol`, `idsOf_place`, `idsOf_sender`, `judgingPoint_idsOf`). Tier 2's proof copied, mended in two places:
  - `sameByLaw3_idsOf` takes the state, with a new `readsItsMakers_idsOf` (`readsItsMakers s (idsOf a) = readsItsMakers s a`, through `idsOf_place`, `idsOf_sender`).
  - `draft_congr` now asks the makers' agreement only under `Act.readsItsMakers s a = true`. In the case where `draftPairs` reads the makers (the first owner state is `first`, the sender is `.agent n`, `first.holder == .agent n`), `readsItsMakers` holds by its second disjunct; when `first.holder ≠ .agent n` both sides are `[]`. So the core's reading (`draftPairs`, `Core.lean:2251`) sits inside the new relation, as the mender said.

## Proved false: none. Not closed: none.

## Recorded

- Rule 4: none proved false. Rule 5: the one proof goes through the contract. Rule 2: no line added to `next-edition.md`.
- Scratch: `proofs/.lake/scratch/A_Record/A3.lean` (checked with `lake env lean`, no errors), `lawscheck.log`.
