# D_Owners, prove, first half (lines 17 to 256 of `Laws/D_Owners.lean`)

File: `proofs/Machine/Proofs/Laws/D_Owners_Proofs.lean` (namespace `Machine.Proofs.DOwners1`).
Judge: `timeout 900 lake build Machine.Proofs.Laws.D_Owners_Proofs` builds. No `sorry`, no
`native_decide`, no new axiom (concrete facts by `decide +kernel`). Core d7a609cc. Sonnet, one try.

## Proved
- `onlyAPersonIsAnOwner`, `everyWeightIsAtLeastOne`, `onlyItsOwnerTakesAVoiceBack`
- `theOwnerStateIsWhatTheActSays`
- `onlyAnOwnerActChangesTheOwnerState` (both parts, part 2 by `owner_act_stands` of `Proofs/Mend`)

## Proved false (`_false`)
- `aWellMadeStateStaysWellMade_false` (break b4a), `aLimitAppliesOnlyToWritesAndGives_false` (b1)
- `aVoiceIsItsOwnersOwnAct_false` (new): the statement has no `wellMade` or `reachedLane`. In a
  hand-made state whose last `ownerState` item has a payload that is not `.owners` (`sOdd`),
  `ownerState` reads `none` yet a voice is taken. Fix: say it of `reachedLane base s`.
- `aVoiceIsUsedUpByTheActItLetsThrough_false` (new): `contentOf` keeps only starts with a body
  (`bodyOf`), so two voices in one lane (`voice 351` by owner 1, then `voice 352` by owner 2, both
  for `cl []`) have the same content and the second is taken after the first (`lane3`, `h = []`).
  Fix: a voice's content should carry its own id/holder, or the statement should be said so.

## Not closed (left out of the file)
- `theOwnerStateSaysWhoOwns`: needs the invariant that every taken act keeps `ownersAsSaid`
  (`seatsAccount`, the making act); not begun. The old proof is `ADWellMade.lean` (old core).
- `anActThatTakesTPassesInOneWay`: needs `reachedLane` unrolled and the `tBacked`/`citedVoices`
  match plus the `standsOnHandOf` exclusion; not begun.
- `herVoiceIsTakenBack`: probes in an open and a closed lane give `.taken`, so it looks true; the
  proof must build `liveWith`, `Backed`, `refuser = none`, `hiddenBad = false`; not begun.
- `anOwnerActIsJudgedByTheStateItLeaves`: same kind, larger; not begun.
