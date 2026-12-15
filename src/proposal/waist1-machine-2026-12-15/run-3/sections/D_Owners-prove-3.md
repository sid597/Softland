# D_Owners, prove, third prover (opus): five statements

File: `proofs/Machine/Proofs/Laws/D_Owners_Proofs3.lean` (namespace `Machine.Proofs.DOwners3`, imports `D_Owners_Proofs`).
Judge: `timeout 900 lake build Machine.Proofs.Laws.D_Owners_Proofs3` builds; `#print axioms` shows only propext, Classical.choice, Quot.sound. No `sorry`, no `native_decide`. Core d7a609cc.
`D_Owners_Proofs.lean`: only `aVoiceIsItsOwnersOwnAct_false` taken out (old form; `sOdd` is no reachedLane); the file still builds.

## Proved
- `herVoiceIsTakenBack`. Key fact: `shaped_reached` — every item of a `reachedLane` state is `Item.shaped` (run_induct; a taken start passes `startBacked`'s `lasts` clause, which is `shaped` under v3; `wellBegun` gives it at the start). So the voice sits in no slot, `stands` is `chainLive`, and its id is not ended. The rest is `judge_taken_iff` unrolled: Live (no starts, no standsOn), hiddenBad (she holds it), Backed (placed on the fixed path; mustSign implies `signaturesOn` since an owner state means not unmade; `codeEnders` of a voice is `[.holder]`), refuser at level 0 (voice endLevel 0).

## Proved false
- none.

## Not closed
- `aVoiceIsItsOwnersOwnAct` (restated to `reachedLane`): looked at, not written. Parts from one step: `hangs` (shaped), the `.names c (some y)` with `y` an owner state (payloadOk, `voiceKeepsState`), and the not-lent branch (`voiceLentBy` is false where `voiceLent = false`). Still needed: (1) `ownerState s.started ≠ none` — an invariant: "owner state reads some, or every ownership is ended" (start: `ownersAsSaid`; step: `payloadOk` admits only `.owners` owner-state starts, and an ownership start needs `.ownerAct`, i.e. `startsState a` some). (2) `stands o.id`: from Live only where `o.id ∉ outsideOf` — in an agent's draft lane `liveWith` lets an id of the base's makers through without `stands`; a possible break (an ended ownership whose id is also a makers id of the policy) not probed. (3) Where `voiceLent = true`, `stands o.id` must come up the chain of the lent item (lent items have no slot by `shaped_reached`, then `chainLive` of the lend implies it of its source).
- `theOwnerStateSaysWhoOwns`: not begun; the whole-core invariant `ownersAsSaid` over every step (and `runBase`); `seatsAccount` carries ids and holders for owner acts, the making act and removals by silence need their own cases. Run 2: `ADWellMade.lean`.
- `anActThatTakesTPassesInOneWay`: not begun (`tBacked` against the statement's clauses, `standsOnHandOf` exclusion); it will want `shaped_reached` too.
- `anOwnerActIsJudgedByTheStateItLeaves`: not begun; the same unrolling as `herVoiceIsTakenBack` but with starts (namesOk, startBacked per start, refuser with `lawfulState` vs `meetsLaws17And18`).

Helpers in the file a later session can import: `shaped_reached`, `startBacked_shaped`, `startBacked_payloadOk`, `backed_starts`, `voice_slot`, `not_unmade_of_ownerState`.
