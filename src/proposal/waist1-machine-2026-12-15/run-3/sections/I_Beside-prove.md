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

# I_Beside: proofs (stage 2, third try; the statement restated with D's condition)

File: `proofs/Machine/Proofs/Laws/I_Beside_Proofs2.lean`, written anew (imports `Machine.Laws.I_Beside`,
`Machine.Pairs`). Judge: `timeout 900 lake build Machine.Proofs.Laws.I_Beside_Proofs2`: clean, no `sorry`,
no `native_decide`; axioms propext, Classical.choice, Quot.sound.

## Proved false
- `bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false` (47, 48, 52): **still false with D's condition**, by a
  different history than the second try's (that one is gone: the condition shuts it). The statement asks every cited
  voice to `stands`. `liveWith` skips `stands` for an id of `outside`, and in a draft lane (first owner state held by an
  agent, law 55) `outside` is `draftStanding`: the base's maker ids for that agent whose person holds a seat. `tBacked`
  asks nothing of a voice's standing, only that `find` gives a voice item. The state (well-made, `#guard`ed): `lane3`
  after `[g1, D lends full on part 5 to agent 9, D uploads hold 401, voices 421 (A) and 422 (B) naming agent 9's erase
  under owner state 100]`, with the owner state's holder set to agent 9 and 421 put in `ended`. The base has a maker
  `(421, .agent 9, 1)`. Agent 9's erase of 401 in part 5, standing on [100, 421, 422], is taken (`#guard`); D is not
  its sender and cited voice 421 does not stand. The state is a literal, not reached by a history of taken acts; the
  statement is claimed of every well-made state, so that is enough, but a reached one would need a taken act to end a
  voice while the owner state is a draft's (not tried).
- Same family as the E section's open note (`E_Permissions-prove.md`: "`liveWith` lets an id of `outside` skip
  `stands`"): D's `anActThatTakesTPassesInOneWay` (also asks `stands` of cited voices) and the four E statements that
  need "the id stands" very probably meet it too; not checked.

## For the next edition
- Mend options: the core asks `stands` of the standing items in `liveWith` (`i ∈ outside` should still have to stand
  when `find` gives a started item), or the statements say "every cited voice that is not in `outside`".
- The off-fixed-path rest of the proof is not written: with a mend in place, `endBacked` with `codeEnders` for
  hold/vault gives `[.holder, .winning]`; `tBacked` gives the voices' names, seats and `wins || bySilence`; the silence
  branch is shut by `ownersAsSaid` (the ended id would be a seat, hence an ownership item, not a hold).

# I_Beside: proofs (stage 2, after neon: three statements changed by the remend)

Files edited in place: `I_Beside_Proofs.lean` (two theorems), `I_Beside_Proofs2.lean` (no change needed). Judge:
`timeout 900 lake build Machine.Proofs.Laws.I_Beside_Proofs Machine.Proofs.Laws.I_Beside_Proofs2`: clean, no `sorry`,
no `native_decide`; axioms propext, Classical.choice, Quot.sound (`aHoldIsMadeOnlyByUploading_false`: propext only).

## Proved
- `readingBytesNeedsSee` (46), with neon 2's converse: the first half as before (`BytesOk` invariant); the converse
  straight from `World.read`: `find` gives the hold, `maySee` is true, and `find?` on the bytes cannot be `none`
  since `(hold, b)` is in them.
- `bytesAreKeptOnlyForATakenUpload` (46), with neon 2's positive half: a taken act's hold is in `added`
  (`filter` by kind, `map` with `x.2`), and the bytes filter keeps it since its id is not in the new `ended`.
- `erasingOneHoldRemovesNoOther` (47): unchanged.

## Proved false
- `aHoldIsMadeOnlyByUploading_false`: unchanged (the agent on two lends). The draft-lane falsity of neon 2 (74,
  break 2) is not proved in Lean here; one counterexample is enough for the negation.
- `bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false` (47, 48, 52): the proof in `I_Beside_Proofs2.lean` builds
  unchanged against the restated statement (each voice held by its seat's person, every start has a body): it
  uses only the `stands` conjunct of the cited voice 421, which the new conjuncts do not touch. Still false on the
  frozen core by the ended voice in a draft lane.

## Not closed
- None in this section's list.
