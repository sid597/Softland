# G_PartsReading: stage 2 mend (opus)

Against frozen core `d7a609cc`. Judge (`lake build Machine.Laws.G_PartsReading Machine.LawsPairs.G_PartsReading`): clean. No proofs.
Files: `proofs/Machine/Laws/G_PartsReading.lean`, `proofs/Machine/LawsPairs/G_PartsReading.lean` (old guards kept; new block "Run 3, stage 2" at the end).

## Rows

| statement | laws | what was done |
|---|---|---|
| `aPartIsServedWholeToThoseWhoMaySeeIt` | 35, 37 | mended: the iff kept, plus "all it ever said": after any act, taken or refused, any table, a row she read stays read while she may see its part. Neon's "persons only": core needs (below) |
| `readersWithTheSameClearanceSeeTheSame` | 35 | unchanged (neon: holds up) |
| `aReadOfAPastPointNeedsSeeNow` | 37 | mended (neon off target): a past point is now a record point (`run … (h.take k)`), its state a prefix of now (`<+:`), and `rowsAt` cut there gives the rows held then, to exactly those who may see now |
| `aReadThroughLayersServesOnlyWhatSheMaySee` | 37 | mended: added that with the skip stand-in the read equals the read of the seen layers alone (no presence leak). Neon's leak under `hide` is the law's open choice (stop or skip), kept open, not pinned |
| `aVerdictNeverReadsThroughLayers` | 37 | new: the rows `viewOf` gives a verdict are exactly the rows of the act's own place |
| `theLayersOfARead` | 37, 38 | unchanged. Neon's "disconnected from Core" is a core need (below). F112 (repeated layer) is run 4's |
| `aRowHasThreeStates` | 38 | mended (neon empty; F059, Q11 row 1): added that a taken row carries its state in a row payload (`.body (.row v d b)`), so hide/inherit are a slot's, never a missing value |
| `replacesNamesARowOfItsCellAndNeedsSee` | 39 | unchanged (neon: holds up) |
| `aStaleWriteIsRefusedByDefault` | 39 | mended (F056): second conjunct, liveness: where the part stores its own latest stale rule and no latest rule objects, a write with see+write naming a non-latest row of its cell is taken. False on the `staleIsARule := false` mutant. Name kept; its proof in `Proofs/Laws/EZReading.lean:226` must follow |
| `aWriteThatNamesNoRowIsTaken` | 29, 39 | mended (F057): the rule hypothesis now asks only of the latest stored rules (`isLatest`), so it is stronger. Pending P18 mark kept (Q1 may have answered it: not checked). Proof in `EZWrite.lean:15` must follow |
| `withoutReplacesBothWritesAreKept` | 39 | mended: added "raised to the part's readers only": the live rows of a cell a person reads are all of them if she may see the part, none if not. Neon's "hardcodes `objects true`": neon wrong to want any Bool: with `bySee = false` and no rows, a stale rule does object (`Rule.objects`); the judge side is `aWriteThatNamesNoRowIsTaken`. Pending L29 kept |
| `theCodeDoesNotCheckBasedOn` | 39 | unchanged (neon: holds up) |
| `aReceiptIsReadByItsSenderAndTheOwners` | 40 | mended (neon off target; F060, Q12, law 60): now about one judged step and its sender: a person sender, or an agent the base (at the judging point) gives to person q: q and the live owners read it, nobody else. Uses `Line.answer`/`Line.step`, not `j.root` |
| `herReceiptCarriesThePointSheWasJudgedAt` | 36, 40 | mended: covers an agent's act too (to the person whose agent it is). Neon's "vacuous on `.used`": neon wrong: the law speaks of judged acts only |
| `whatJudgesAWriterIsHersToLearn` | 36 | mended (neon empty): added that two lines with the same non-row items give her the same, so it reads no row |
| `anActHasOnePlace` | 57 | new (F058, Q2): a place is one of four kinds; a taken act moves only its own place's clock |

Each statement has a guard pair (shown/not shown, taken/refused); the stale-liveness and agent-receipt hypotheses each have a guard that they hold together.

## What the core still needs (next edition)

- No read for an agent or run: `Line.seenBy` takes a person `Nat`.
- Receipts of a stored reaction's act, and of an agent the base gives to nobody, go to the root of the lend (`actRoot`), which is wider than law 40. The statement leaves these out.
- Law 40's "shows no hidden count" and "she can raise it": no receipt shape beyond `Judged`, and no raise.
- Layers (`RowVal.over`, `readLayers`, `readThrough`) are in `LawsDefs` only. No line read puts layers together, so law 37's layers are not tied to `maySee` in a line.
- `Line.hersToLearn` does not give the base's cap or its act-only global rules, though they judge her (law 36).
- Law 34 has no statement.

## Not done

- No guard yet for "a rule replaced by a later one of its slot is not asked" (F057's `isLatest` half): I did not read how `control` gives a rule a slot.

## After the break (fable, `G_PartsReading-break.md`): the four checked in Lean

- `aWriteThatNamesNoRowIsTaken` (break 1): mended. Asks `rightNow s.started it (.part n) = some q` and `q.reaches a`, as the judge does. A narrowed right and an exact-act right are now outside it. Guards: narrowed 301, refused; unnarrowed, taken; exact right on another row, refused.
- `aStaleWriteIsRefusedByDefault`, second half (break 2): mended the same way.
- `theCodeDoesNotCheckBasedOn` (break 3): an act standing on a right that covers one exact act is now carved out, as voices are (new `givesExactRight`). Both agree to the content by its digest. Whether the digest should hold `:based-on` is the next edition's.
- `aVerdictNeverReadsThroughLayers` (break 4): mended to the stronger sentence. The verdict (v3) is the same when only rows of other parts are added. Proviso: their ids are not named by the act and no item of the state comes from them (the id channel, `State.namesNothingHidden`; ids per part are the next edition's). The `viewOf` half is kept. Guards: a row at part 6 under id 530 changes nothing; under 520 it gives `.refused .live`.
- The by-hand breaks are not mended in this round: past point, read through layers, hers to learn, one place. Their causes are core needs already listed above, except "one place". The core refuses a lane act at the policy or at a person's keys (`.refused .code`), and no statement says so yet.
- Judge: clean.

## After the prover (`G_PartsReading-prove.md`)

- `aWriteThatNamesNoRowIsTaken` and the second half of `aStaleWriteIsRefusedByDefault`: the limit and the cap are now held against `countFor Table.v3 s a (policyFor base s a).agents`, as the judge does (law 60). Pair: agent 9, the base's for D, on C's lend from D. Its next row counts 3 against limit 3 and is refused. The old count (1) would have left room. With no agents in the base it is taken.
- `aVerdictNeverReadsThroughLayers`, first conjunct: new proviso. No lend hangs in a cycle (`hangsOnEarlier s.started []`), and ids are distinct, as in every reached state. Guards: a reached state holds it, and a self-hanging lend does not. For the next edition: the chain fuel reads `started.length`.
- `replacesNamesARowOfItsCellAndNeedsSee`: kept as the law says, now marked **false on the frozen core** in its doc. An agent in a draft lane is backed by `seeOk`'s `!outside.isEmpty`. No pair yet for the prover's history (agent's draft lane).
- Judge: clean.

## After neon (`check-neon-2.md` §3 G, rows 82-97)

- `aStaleWriteIsRefusedByDefault` (neon 63, the one checked in Lean): **3, too wide, mended.** Neon's cause is not the one `lawscheck-report.md` lists as proved false (that was the agents count, already mended). The second half asked `maySee` (see from any right). The judge's `seeOk` asks see on the right she stands on. It now also asks `q.see = true` of the right it names. Pair: write on 301 and see on 302 apart, she may see, and the replacing row on 301 is refused `.backed`. On a right with both it is taken.
- Breaks worked by hand (57-62, 64-68): not taken. Each is a core need already listed above, or one the earlier rounds answered (62 is marked false on the frozen core).
- Judge: clean. Changed: `aStaleWriteIsRefusedByDefault` (second half). Nothing new for `next-edition.md`.
