# I_Beside: proofs (stage 2, first try)

File: `proofs/Machine/Proofs/Laws/I_Beside_Proofs.lean`. Judge:
`timeout 900 lake build Machine.Proofs.Laws.I_Beside_Proofs`: clean, no `sorry`,
no `native_decide`, axioms only propext, Classical.choice, Quot.sound (the false
theorem uses propext only). Imports only `Machine.Proofs.Chains` and the fixtures
(the run-2 `EZBasic` chain no longer builds: `ThirdPass` fails).

## Proved
- `readingBytesNeedsSee` (46): by an invariant `BytesOk` kept by every `World.step`
  under `Table.v3` (bytes sit under a live hold whose `src` is a row of the same
  place with a digest), from the empty start; `find_new` gives the ids of a taken
  act's new items (fresh and distinct, from `liveWith`).
- `bytesAreKeptOnlyForATakenUpload` (46): from the filter of `World.step` and the
  upload check of `startBacked` (`hold_upload`).
- `erasingOneHoldRemovesNoOther` (47): both halves, from `lineStep_state` and `take_ended`.

## Proved false
- `aHoldIsMadeOnlyByUploading_false : ¬ aHoldIsMadeOnlyByUploading`: the breaker's
  history (agent 9 on lends 304 and 302, two persons), with `decide +kernel` in
  place of `native_decide`; the work is in `namespace FalseCore`.

## Not closed
- `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` (47, 48, 52): not attempted in
  the budget. Not a direct corollary of D's `anActThatTakesTPassesInOneWay`, and
  suspect: it asks every cited voice to name `some x` (the current owner state),
  but `tBacked` accepts a voice given under an older owner state when
  `os.voiceDiesWithState` is `false` (the field's default; D's statement says
  `os.voiceDiesWithState = true → u = some x`, this one lacks the condition), and
  `payloadOk` only asks that a voice name some owner state. A history with an owner
  act between the voice and the erase would probably make it false. Not checked.
  The rest (`hold`/`vault` ended by a non-holder takes `tBacked`; voices in a seat)
  is `endBacked` with `Ender.winning`, as in D's proof.
