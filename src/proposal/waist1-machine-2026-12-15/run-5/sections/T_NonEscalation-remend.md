# T_NonEscalation: the second mend (stage 3, step 3), on `Frozen: 28c5f962`

Breaks taken: one, `nonEscalation: weak` (the breaker's `Break5T.nonEscalation_false`, checked in Lean).

- **nonEscalation, part 1: mended.** `takesT l.state a` became `takesT l.state (Table.v5.idsOf a)`, the act as kept, as the judge (`Core.lean:2491`) and part 1's own `backedByTheirOwners … (Table.v5.idsOf a)` read it (laws 53 and 54: an act's own items are named by their place, the gate makes each id; laws 16, 23: the first owner's seat act at deploy is taken with no voice). Doc comment, part 1, says why.
  - Checked, by reading `Core.lean:1900` and `:2475`: `firstSeat` reads only `deployOpen` and `firstOwner` of its sign-ins, and both `takesT`'s `({} : SignIns).atDeploy s` and the judge's `….toSignIns.atDeploy s` set them from the state. So the two agree on the act as kept.
  - Pair: `LawsPairs/T_NonEscalation.lean`, namespace `T7`, has the breaker's history (the base after `firstKey1`, `seatRaw`). The guards show that the hypotheses hold, the act is taken, `takesT` of the act as sent is `true` and of the act as kept is `false`, so the history falls outside part 1. The made-id act (`seatMade`) reads `false` both ways. `T6`'s hypothesis guard now reads `takesT` of `Table.v5.idsOf (ownerAct [V])` and still holds: an owner act after the seat takes T as kept.
- Not taken: the breaker's second break (part 4 says nothing of a lend to everyone, against law 24). The breaker worked it by hand and did not check it in Lean, and this step takes only the checked ones. The frozen core refuses such a lend (the breaker's probe (d)). It stays with the breaker's report.
- For the arbiter: none.

Judge, from `proofs/`: `timeout 900 lake build Machine.Laws.T_NonEscalation Machine.LawsPairs.T_NonEscalation Machine.Laws.U_NonInterference Machine.LawsPairs.U_NonInterference` printed "Build completed successfully (23 jobs)". It ran twice: the first run failed on my own `seated1` guard, which had no stamp; I replaced it with the breaker's `seatMade`.

Recorded (rule 7): of 1 checked break, 1 mended, 0 marked core, 0 to the arbiter.

Statement changed: `nonEscalation`.
