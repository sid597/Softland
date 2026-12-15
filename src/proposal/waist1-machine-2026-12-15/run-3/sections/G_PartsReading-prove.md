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

# Second try (opus): `G_PartsReading_Proofs2.lean` (namespace `Machine.Proofs.GParts2`), judge builds; no `sorry`, no axiom beyond propext/choice/Quot.sound, no `native_decide`
## Proved false (4), each by `decide +kernel` on a fixture
- `replacesNamesARowOfItsCellAndNeedsSee_false` (all acts taken): agent 9 makes D's lane (draft), D sets the part's stale rule to `never`, agent 9 writes 500, then 501 replacing 500: taken, `maySee` false. Cause: `startBacked`'s `seeOk` is `… || !outside.isEmpty`. With the default rule the same row is refused `.rule` (rows `none`, `rulesBySee`).
- `aWriteThatNamesNoRowIsTaken_false`, `aStaleWriteIsRefusedByDefault_false` (second half; all acts taken): the statements hold the limit against `countFor Table.v3 s a` (no agents), the judge against `countFor … pol.agents` (law 60). D gives C a right, C lends it to agent 9, base says agent 9 is D's; D's limit 2, D has 2 counted items: statement count 1, judge count 2, refused `.limit`. Mend: write `countFor Table.v3 s a (policyFor base s a).agents` in both. The first half of the stale law is not decided.
- `aVerdictNeverReadsThroughLayers_false` (first conjunct; state no history reaches): a self-hanging lend 77 that is also the draft's outside id; `chainLength` is fuelled by `started.length + 1`, so three rows of part 6 push the cycle past `maxChain` 8 and the lend goes from taken to refused `.backed`. For the next edition: fuel that reads `started.length` makes verdicts read unrelated rows on cyclic states; a sound-state proviso (no hang cycle) or acyclicity in `State.sound` would let the conjunct be proved.
## Not closed (1)
- `theCodeDoesNotCheckBasedOn`: not started (budget). Looks true: `contentOf a` is read only by `Right.reaches` on stood rights and by `tBacked` on stood voices (both excluded), and by `silentShape`/`timerOnShape` (shape only); needs run 2's congruence (`EZBasedOn.lean`) redone through `liveWith`/`Backed`/`refuser`.

# Third try (opus): `G_PartsReading_Proofs3.lean` (namespace `Machine.Proofs.GParts3`), after the remend's "After the prover"
Judge `timeout 900 lake build Machine.Proofs.Laws.G_PartsReading_Proofs3`: builds; axioms propext/choice/Quot.sound only; no `sorry`, no `native_decide`.
`G_PartsReading_Proofs2.lean`: the three negations of the old forms (`aWriteThatNamesNoRowIsTaken_false`, `aStaleWriteIsRefusedByDefault_false`, `aVerdictNeverReadsThroughLayers_false`) taken out with their `#print axioms`; fixtures, `rules_of_sW` and `replacesNamesARowOfItsCellAndNeedsSee_false` kept. Its judge builds.
## Proved (1)
- `aWriteThatNamesNoRowIsTaken`: straight through `judge` (any `draftStanding`: `liveWith` and `writeOk` hold by their right-hand sides; `naming .may` holds by `replaces = none`); the limit and the cap now match the judge's count with the base's agents. Reuses `GParts.withoutReplacesBothWritesAreKept`.
## Proved false (1)
- `aStaleWriteIsRefusedByDefault_false` (second half; all five acts of the history taken): D gives C (person 3) a write-only right 30 and a see-only right 32 on part 5, sets the part's stale rule to `never`; C's row naming D's row 500, standing on 30, is refused `.backed`. The statement asks `maySee` (any right she holds); `startBacked`'s `seeOk` asks see of a right she stands on (`mine`). Mend: ask `q.see = true` (see on the right stood on), or the core reads `maySee`. The first half is not decided (the whole statement is false by the second).
## Not closed (2)
- `aVerdictNeverReadsThroughLayers` (first conjunct; `_2` stays proved in the first file): not started. Looked for a break and found none: `Act.named` leaves out a voice's `.names c under` ids, but `under` asks `kind = ownerState`, `endLevel` of a row is 0 as of a missing id, and `voiceSigned` asks `kind = lane`, so extra rows do not move them. Needs the congruence of `liveWith`, `Backed`, `refuser` over `started ++ extra`, plus acyclic fuel (`ancestors`, `rootHolder`, `chainLength` at `started.length + 1`) from `hangsOnEarlier`.
- `theCodeDoesNotCheckBasedOn`: not started (budget). Still looks true; run 2's `EZBasedOn.lean` congruence to be redone through `liveWith`/`Backed`/`refuser`.

# Fourth try (opus): `G_PartsReading_Proofs4.lean` (namespace `Machine.Proofs.GParts4`), after the remend's "After neon"
Judge `timeout 900 lake build Machine.Proofs.Laws.G_PartsReading_Proofs4`: builds; axioms propext/choice/Quot.sound only; no `sorry`, no `native_decide`.
`G_PartsReading_Proofs3.lean`: `aStaleWriteIsRefusedByDefault_false` (the old form's negation, which no longer built) taken out; its fixtures (`hX`, `sX`, `aX`, `stX`, the two `example`s, `rules_of_sX`) and the rest kept; a line in its header says so. Its judge builds.
## Proved (1)
- `aStaleWriteIsRefusedByDefault`, both halves (`_1`, `_2`).
  - First half (never decided before): true. Run 2's `EZReading` route, mended: `stale_latest_mem` (the default `.stale .latest` is among `rulesOf`), `rules_pass` (refuser passed level 3 via `refuser_none_iff`/`ruled`; `level_ge3` copied from `C_StoredCode_Proofs2`, now with `s.sent`), then if she may see the part the rule said "not stale"; if not, `rulesBySee` refused her since the rule reads the part, so that case cannot be.
  - Second half: straight through `judge` as `aWriteThatNamesNoRowIsTaken` (third try), plus `namesOk` from the named row of the cell and `seeOk` from `q.see = true`; the part's own stale rule (`hru`) keeps the default out of `rulesOf`, so `hrules` covers every rule. The `maySee` hypothesis is not used.
## Not closed (unchanged, not tried here)
- `aVerdictNeverReadsThroughLayers` (first conjunct), `theCodeDoesNotCheckBasedOn`.
