# T_NonEscalation: tier 1 (stage 3, step 4), on `Frozen: 28c5f962`

File: `proofs/Machine/Proofs/Ed4/T_NonEscalation_Proofs.lean` (namespace `Machine.Proofs.Ed4.T_NonEscalation`).
Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.T_NonEscalation_Proofs` printed "Build completed successfully (17 jobs)". No `sorry`, no `native_decide`, no new axiom (`keys_of_taken`: propext, Quot.sound).

Proved: nothing of the statement. `nonEscalation` is the only statement of T.
Proved false: none. After the second mend (part 1 said of the act as kept, K337) no history breaks it: run 4's history and the breaker's `Break5T` history (both checked by the try and the mender) are turned, and no other was found. Not shown false, not proved.
Not closed: `nonEscalation`, at all five parts. In the file, as lemmas of the judge and not the statement (stronger than `nextActAt`): `keys_of_taken` (part 2) and `handsToPersons_of_taken` (part 3, first clause), with `madeStarts_mem` and `idsOf_starts_mem`; copied from `Ed3/T_NonEscalation_Proofs.lean` and mended to build on the frozen core. Both go through the contract (yes: `judge_taken_backed`, `Backed_starts`, `startBacked_starterOk`, `startBacked_payloadOk`).

Where it sticks (budget: 15 minutes and the statement is five parts; I wrote the contract-carried clauses and did not begin the rest):
- Part 1: the invariant "every started item has a taken act of the record that started it" (induction on `Line.step`; the base begins empty, D1; not among `Reached.lean`'s), `tBacked_iff` (named by the map, not in `Contract.lean`), and `mustSign` at that act's point for the signature clause. The set-owners-win and removal-by-silence parts of `backedByTheirOwners` need `Backed`'s voices carried through `judge_taken_backed`.
- Part 3, the other two clauses: `stood`/`standsOnHandOf` for a lent hand, and a lend's src being a live hand of a person (an invariant on lends).
- Part 4: `rightNow`, `within`, `heldBy` read through `startBacked`'s given and lent rows; the give-to-everyone clause needs the source an ownership of the sender; the maker clause needs `lendsHerMakerRight` from the maker rows. Invariants as in E's stuck `aNarrowingKeepsTheIdAndCapsWhatWasLent` (distinct ids, a hanging item's src found earlier, a lend's right on its source's part).
- Part 5: the clock's items (`answers`, `openChallengesBy`) followed through `Line.step`; no lemma for it yet.

Steps that died by evaluation (change 6): none tried.
Through the contract (rule 5): the two lemmas, yes; the statement, not proved.
Rule 4: no statement proved false here. Rule 2: no line added to `R5/next-edition.md`.
Open (the breaker's second break, by hand): part 4 says nothing of a lend to everyone (law 24); the frozen core refuses such a lend, so it is a weak statement and not a falsity, and stays with the breaker's report.
