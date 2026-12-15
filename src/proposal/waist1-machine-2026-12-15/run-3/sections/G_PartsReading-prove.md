# G_PartsReading: stage 2 prove (sonnet, first try, one attempt)

Frozen core `d7a609cc`. File: `proofs/Machine/Proofs/Laws/G_PartsReading_Proofs.lean`
(namespace `Machine.Proofs.GParts`; imports `Machine.Laws.G_PartsReading`, `Machine.Proofs.Chains`).
Judge `timeout 900 lake build Machine.Proofs.Laws.G_PartsReading_Proofs`: builds. No `sorry`, no
axiom, no `native_decide`.

## Proved (11 of 16)
`aPartIsServedWholeToThoseWhoMaySeeIt`, `readersWithTheSameClearanceSeeTheSame`,
`aReadOfAPastPointNeedsSeeNow`, `aReadThroughLayersServesOnlyWhatSheMaySee`, `theLayersOfARead`,
`aRowHasThreeStates`, `withoutReplacesBothWritesAreKept`, `aReceiptIsReadByItsSenderAndTheOwners`,
`herReceiptCarriesThePointSheWasJudgedAt`, `whatJudgesAWriterIsHersToLearn`, `anActHasOnePlace`.
Reusable helpers: `step_started_prefix`, `foldl_started_prefix`, `step_record`, `seenBy_receipts`,
`isLatest_nonrow`.
## Proved false: none. The break's three false statements were mended before this try; its scratch `native_decide`
negations are about the old statements. Whether the mended three are now true is not decided.
## Not closed (5)
- `aWriteThatNamesNoRowIsTaken`: not tried (budget). Run 2's `EZWrite.lean` is the skeleton, but
  `Backed`/`startBacked` now take `sent`/`outside`, `judge` reads `signInsFor`, `outsideOf`,
  `hiddenBad`, and `refuser` is longer: every `simp` is to be redone.
- `aStaleWriteIsRefusedByDefault`: first half follows `EZReading.lean:226` (`rules_pass`,
  `stale_latest_mem`; `levelAt_row`/`bySilence_row` need `s.sent` now). Second half is the
  previous proof again. Not started.
- `theCodeDoesNotCheckBasedOn`: run 2's `EZBasedOn.lean` (305 lines) is against the old core; the
  `givesExactRight` carve-out must go through `startBacked`/`Right.reaches`. Not started.
- `aVerdictNeverReadsThroughLayers`: second conjunct proved (`aVerdictNeverReadsThroughLayers_2`);
  the first needs a walk of `liveWith`, `Backed`, `refuser` over `started ++ extra`. Not started.
- `replacesNamesARowOfItsCellAndNeedsSee`: first conjunct as run 2. The second is doubtful:
  `seeOk` is also true when `outside` is not empty (agent in a draft lane), while the statement
  concludes `maySee`. Probably false; the negation needs a draft-lane fixture, not built.
