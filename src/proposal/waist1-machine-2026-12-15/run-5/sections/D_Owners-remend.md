# D_Owners: the second mend (stage 3, step 3; opus), on `Frozen: 28c5f962`

Breaks taken: one, the breaker's one checked in Lean (`D_Owners-break.md`, break 1).

- **anActThatTakesTPassesInOneWay (weak): mended.** The hypothesis reads
  `takesT l.state (Table.v5.idsOf a)` for `takesT l.state a`, as the judge of `Table.v5`
  reads `firstSeat` (`next-edition.md`'s line of neon's B13 says the table's ids are the
  statement's to say; T's second mend made the same change). Doc comment says why.
  Pair (`LawsPairs/D_Owners.lean`, `D5.seatRaw`, the breaker's history): her seat at
  deploy with placeholder ids 77, 78 is taken (`[T, T]`); `takesT` of it as sent is true,
  of `Table.v5.idsOf` false, it ends nothing and the base holds no owner state, so the
  mended statement asks nothing of it. A second pair keeps the positive side: `way8`
  read through `Table.v5.idsOf` still takes T.

Not taken (the brief names only the checked break): the breaker's six by-hand weak rows
(aVoiceIsUsedUpByTheActItLetsThrough at the base, the lock's window in herVoiceIsTakenBack,
anIAmHereIsTakenWhileSheOwns and `votedAsSaid`, `votedAsSaid`'s seat, half 2 of
onlyTheMakingOfALaneIsJudgedByThePolicy, whatOnlyTakesAwayIsAtLevelZero). Also seen, not
changed: onlyAnOwnerActChangesTheOwnerState's third disjunct still reads `takesT l.state a`
(in its conclusion; the breaker holds the statement true through its second disjunct).

For the arbiter: none.

Judge, from `proofs/`: `timeout 900 lake build Machine.Laws.D_Owners Machine.LawsPairs.D_Owners`:
"Build completed successfully (19 jobs)"; the one warning is in frozen `Reached.lean:283`.

Recorded (rule 7): of the breaker's 1 checked break, mended 1, marked core 0, to the arbiter 0.
The statement goes to its prover (part 1) as before; the breaker's `_false` no longer applies.
