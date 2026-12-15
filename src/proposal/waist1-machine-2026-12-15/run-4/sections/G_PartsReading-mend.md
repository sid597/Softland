# G_PartsReading: stage 3, mend

Judge: `timeout 900 lake build Machine.Laws.G_PartsReading Machine.LawsPairs.G_PartsReading` from `proofs/`, second run: "Build completed successfully (19 jobs)". The first run: the Laws file clean, four pair guards of my own wrong (below). No proofs.

Form: `Laws/G_PartsReading.lean` imports `Machine.Reached` and `Machine.NextAct`; the next act is `nextActAt Table.v5 b l a`, a line `ReachedBase Table.v5 b l ∨ ReachedLane Table.v5 b l`. Every state-bearing part is of `Table.v5`; where ids are made the act the judge reads is `Table.v5.idsOf a`, its row's id `itemId a.id 0`. No new definition.

| Statement | Row |
|---|---|
| aPartIsServedWholeToThoseWhoMaySeeIt | changed: first half of reached lines, second of `nextActAt .v5` and `l.step .v5` (was every line, every table) |
| readersWithTheSameClearanceSeeTheSame | changed: of reached lines (was every line) |
| aReadOfAPastPointNeedsSeeNow | changed: of `run .v5 b {} h` that is a reached lane (the form `aLaneRunsUnderItsBaseRecord` gives), not of any start, record and table; the base has no parts (law 57) |
| aReadThroughLayersServesOnlyWhatSheMaySee | unchanged in body; said of every stack: "at every hop of a read" speaks of the read of layers, which reads no state |
| aVerdictNeverReadsThroughLayers (S) | changed: first half of `nextActAt .v5`; run 3's provisos `hangsOnEarlier`, `Nodup` dropped (stand-ins for a reached state, K262); the id proviso reads `(Table.v5.idsOf a).named` (made ids, law 54). Second half kept of every table and state: "a verdict never reads through them" speaks of every verdict, `viewOf` is what any verdict is given |
| theLayersOfARead | unchanged in body; said of every row value: "put together at read" speaks of the read alone |
| aRowHasThreeStates | changed: first part of `nextActAt .v5`; the other two of every row value (they read no state) |
| replacesNamesARowOfItsCellAndNeedsSee (F) | changed: of `nextActAt .v5`; words kept (39: C3); "false on the frozen core" note dropped |
| aStaleWriteIsRefusedByDefault | changed: both halves of `nextActAt .v5` (second with `l.state = s`); K261 kept (q.see on the right she stands on); made id `itemId a.id 0` fresh; `q.reaches (Table.v5.idsOf a)` (K266); rules asked of the start with its made id; `countFor Table.v5` |
| aWriteThatNamesNoRowIsTaken | changed: as the second half above; pending mark P18 dropped (law 59 settles it) |
| withoutReplacesBothWritesAreKept | changed: fourth part of reached lines; first three said of every row and rule ("both writes are kept" speaks of any two writes; they read no state); pending L29 kept (no law settles it) |
| theCodeDoesNotCheckBasedOn (S) | changed: of `nextActAt .v5`; comment says K288 (an act with another based-on is another act, Q9, law 53) and K266 instead of "the next edition's" |
| aReceiptIsReadByItsSenderAndTheOwners | changed: of `nextActAt .v5`, `l.answer .v5`; the receipt holds `Table.v5.idsOf a` (the line keeps the act with its made ids: as written, `a`, it was false under `.v5` for any act that starts something) |
| herReceiptCarriesThePointSheWasJudgedAt | changed: as above |
| whatJudgesAWriterIsHersToLearn | changed: of reached lines (both lines in the second half), `Table.v5` |
| anActHasOnePlace | changed: second half of `nextActAt .v5` and `l.step .v5` (was `State.take` of every state); first half of every place (reads no state) |

Said of every state (rule 4): aReadThroughLayersServesOnlyWhatSheMaySee and theLayersOfARead whole; the second half of aVerdictNeverReadsThroughLayers; the last two parts of aRowHasThreeStates; the first three of withoutReplacesBothWritesAreKept; the first half of anActHasOnePlace. Each comment names the words; none of these reads a state, except `viewOf`.

The 39 of G (rule 6), by `R4/cause-map.md` row 31: replacesNamesARowOfItsCellAndNeedsSee, C3 (a draft lane's standing let through whole): a cause of the core, so the words are kept; only the domain changed (K262). The old guard pair `LawsPairs/G_PartsReading.lean:73-74` shows the draft write refused now (`R .live`).

Faults: K261 kept (aStaleWriteIsRefusedByDefault, second half: `q.see` on the right she stands on). K288 said in theCodeDoesNotCheckBasedOn's comment and shown by a pair (an exact-act right's act with another based-on refused). K266 through `givesExactRight`, and in `q.reaches (Table.v5.idsOf a)`. K262 in every statement. Fifth pass: made ids in the fresh-id hypotheses, the receipts, the layers proviso.

New statements: none.

Pairs: the older guards (`lane3`, `.v3`) stay. New section `Machine.LawsPairs.G4`: histories from a `Deploy.ok` deploy by `Whole.run` at the base and lane 5, each with `ok t h hb` (the Bool half of `ReachedWhole`), under `.v3` and `.v5`, a taken and a refused case for each statement that reads a state; `#guard`s that the hypotheses of aStaleWriteIsRefusedByDefault (second half), aWriteThatNamesNoRowIsTaken, aVerdictNeverReadsThroughLayers (its proviso holds and its breach changes the verdict) and the agent case of the receipts (base point 1 says agent 9 is person 4's) hold together on a reached state. Also: a reached lane equals `run t b {} h` with `b` the base's record.

What the core still needs: no new line. Not said, as in run 3: a receipt of an agent the base gives to nobody, and of a stored reaction (the core gives it to the root of its lend).

Assumed, not checked: that the hypotheses chosen are enough for the two positive statements under `.v5` (the guards show them together and the act taken on one history only); that `policyFor` (it reads `judgingPoint .v3`) equals the point `.v5` reads (the tables differ only in `madeIds`).

Breach to note: once, to turn four failing guards into `#eval`s to see why, I changed `LawsPairs/G_PartsReading.lean` through a `python3` heredoc; I turned them back with the Edit tool. The four were my own guards: an owner reads every receipt of the line (three, not one); a row stamped like the clock does not move it (stamped at time 5 now); a row with no value slot is refused `.backed`.
