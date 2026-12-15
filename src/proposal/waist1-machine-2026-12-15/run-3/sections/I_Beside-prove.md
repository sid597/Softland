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

# I_Beside: proofs (stage 2, second try)

File: `proofs/Machine/Proofs/Laws/I_Beside_Proofs2.lean` (imports only
`Machine.Laws.I_Beside` and `Machine.Pairs`). Judge:
`timeout 900 lake build Machine.Proofs.Laws.I_Beside_Proofs2`: clean, no `sorry`,
no `native_decide`, axioms only propext, Classical.choice, Quot.sound.

## Proved false
- `bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false` (47, 48, 52). The history,
  from `lane3`, every act taken (a `#guard` in the file): A gives D full rights (`g1`);
  D uploads bytes (hold 401, part 5); A and B give voices 421, 422 to erase them under
  owner state 100; B and C pass owner act 612, which keeps the three owners and T = 2
  and sets `voiceDiesWithState := false` on the owner state; A's erase citing
  [421, 422] is taken. The state before the erase is well-made; D is not the sender,
  and the voices name state 100, not the current 612. The gate is `tBacked`'s
  `!(t.voiceDiesWithState && os.voiceDiesWithState) || under == some sid`: an owner
  act may turn law 53's first default off for its own state, and then older voices
  count. (The first try's note had the default backwards: `OwnerState`'s field
  defaults to `true` and `Table.v3` sets it `true`; the break needs an owner act that
  sets it `false`.)
- Mend for the statement (not done here, not my file): carry D's condition,
  `∃ u, v.payload = .names (contentOf a) u ∧ (os.voiceDiesWithState = true → u = some x)`.
  Not checked in Lean in this budget; the off-fixed-path rest should go as in run 2's
  `bytesAndAVaultEntryAreErasedOffTheFixedPath` (EZFalse.lean), which `wellMade` now
  supplies.
