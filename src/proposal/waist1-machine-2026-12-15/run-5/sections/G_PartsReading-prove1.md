# G_PartsReading, run 5, stage 3, prove tier 1 (sonnet, on `Frozen: 28c5f962`)

Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.G_PartsReading_Proofs`
-> `Build completed successfully (19 jobs)`. No `sorry`, no `native_decide`, no new `axiom`
(grep of the file). File: `proofs/Machine/Proofs/Ed4/G_PartsReading_Proofs.lean`. Scratch:
`proofs/.lake/scratch/G_PartsReading/` (`S1.lean` is the file; `T2.lean` the `:based-on` part).
Run 4's two files (`Ed3/G_PartsReading_Proofs`, `..._Proofs2`) were copied and mended; the
congruence of Proofs2 (about 500 lines) is gone, since `:based-on` is now an act field no
definition of the judge reads.

## Proved (16 theorems, 16 statements)

All through the contract unless marked no:
aPartIsServedWholeToThoseWhoMaySeeIt (no: by `Line.seenByParty`), readersWithTheSameClearanceSeeTheSame (no),
aReadOfAPastPointNeedsSeeNow (no), aReadThroughLayersServesOnlyWhatSheMaySee (no), theLayersOfARead (no),
aRowHasThreeStates (yes: `judge_taken_backed`, `startBacked_payloadOk`), replacesNamesARowOfItsCellAndNeedsSee (yes),
aStaleWriteIsRefusedByDefault (yes: `judge_taken_iff`, `liveWith_iff`, `Backed_iff`, `refuser_none_iff`),
aWriteThatNamesNoRowIsTaken (yes, same), withoutReplacesBothWritesAreKept (no),
theCodeDoesNotCheckBasedOn (no: `judge_wbo`, `answer_wbo`, `step_wbo`; `judge` reads `a` only through
`Table.idsOf`, which is `generalize`d, then `rfl`), aReadGivesBasedOnBack (no: `step_record`,
`mem_receipts_party`), aReceiptIsReadByItsSenderAndTheOwners (no: `step_record`, `mem_receipts_party`,
`mem_receipts_person`, `root_iff`, `root_iff_person`), herReceiptCarriesThePointSheWasJudgedAt (no),
whatJudgesAWriterIsHersToLearn (no), anActHasOnePlace (no).
Contract yes: 4 (aRowHasThreeStates, replacesNames..., aStale..., aWriteThatNamesNoRow...).
Also in the file: `aVerdictNeverReadsThroughLayers_2` (second conjunct of the stuck statement, by `viewOf_rows`).

## Proved false: none. Lines added to `next-edition.md`: none.
Rule 4: no falsity, so none at an unreached state.

## Not closed
- `aVerdictNeverReadsThroughLayers`, first conjunct (cause-map section 2, row 12; mine). Not begun in Lean this
  session: the budget went to the 15 statements that broke on edition 4. It needs the lemma of row 2: the judge is
  unchanged by an added item the act does not name and nothing started hangs on (the walks `rightNow`/`ancestors`/
  `chainLength`/`rootHolder` run on fuel `started.length + 1`, so `chainLive` unchanged by more fuel, and no lend
  cycle at a reached state: `sound_reached_of_v5`), a congruence through `liveWith`, `Backed`, `viewOf`
  (`countFor`, rows by place) and `levelAt`. Nothing here died by evaluation (change 6).

## Edition 4 facts met (what the copy needed), each worked in Lean
- `Body.row v d` has two fields; every `bo` is gone (D5).
- Policy and sign-ins the judge reads are `(policyFor b s a).atDeploy s` and `.toSignIns.atDeploy s`
  (`polOf_eq`, `siOf_eq`; `dsimp only [Policy.atDeploy]` after `refuser_none_iff`).
- `Backed` has ten conjuncts (`everyone` first, the deploy outcome in the sign-in conjunct); the new hypotheses of
  `aWriteThatNamesNoRowIsTaken` (`st.holder = a.sender.who`, `deploy = false`, `who != everyone`) feed them.
- `refusedLive` is `tBacked ∨ namesHers`: an act the owners' voices pass skips `namesHers`. So
  `replacesNamesARowOfItsCellAndNeedsSee` reads the see from `startBacked`'s `namingOk` (`seeOk`), not `namesHers`.
- `limitObjects` counts `Kind.counted` starts; `maySee` and `stood` use `Item.heldBy` (D6).
- `Start.forContent` sits in `contentOf` (`forContent_kind`).

## What shows each claim
The judge line above (command output); the file itself for the list; the grep for `sorry`/`native_decide`/`axiom`
returned nothing. "Through the contract" is read off the theorem proofs (the names above), not a separate check.
