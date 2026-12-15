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
