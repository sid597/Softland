# T_NonEscalation: prove, tier 1 (run 4, stage 3)

Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.T_NonEscalation_Proofs` → "Build completed successfully (17 jobs)"; no sorry, native_decide or axiom in the file. File: `proofs/Machine/Proofs/Ed3/T_NonEscalation_Proofs.lean`.

**Proved (statement): none. Proved false: none.**

**Not closed: `nonEscalation`.** Kept out of the file. Where it stuck:
- Part 1 needs an invariant of the whole record that the contract does not give: every voice in the state has a taken act in `l.record` by the seat's person that started it, under the current owner state; plus `tBacked`'s reading of the voices against `backedByTheirOwners` (and `contentOf a` of the raw act against the voice's `contentOf (idsOf a)`).
- Part 5 needs the clock (`openChallengesBy`, `answers`, `since`) followed through `Line.step`, with `stoppedBySent` on a longer `sent`.
- Parts 3 (the lent hand) and 4 (the right within `rightNow`, and the lend of a maker right) were not started.
- I looked for a falsity by hand: part 1 with a raw start id other than the made one (the breaker's by-hand point). Probes `proofs/.lake/scratch/T_NonEscalation/t1.lean`, `t2.lean`, `t3.lean` (`lake env lean`): every T-taking act I built (owner state, global rule, hand, in lane 5 of `tD`) is refused `.backed` or `.code` even with made ids, so no reached line shows it. Not settled.

**Two clauses of it proved as theorems of their own** (not statements of the section; each of the judge for `Table.v5`, so stronger than `nextActAt`), both through the contract (`judge_taken_backed`, `Backed_starts`, `startBacked_starterOk`/`startBacked_payloadOk`): `keys_of_taken` (part 2) and `handsToPersons_of_taken` (part 3, first clause), with `idsOf_starts_mem` carrying a start through made ids.

No line added to `next-edition.md` for T.
