# Section T (Non-escalation): proofs, first try, frozen core d7a609cc

File: `proofs/Machine/Proofs/Laws/T_NonEscalation_Proofs.lean`.
Judge: `lake build Machine.Proofs.Laws.T_NonEscalation_Proofs` clean (23 jobs); no `sorry`, no new axiom, no `native_decide` (the three case facts are by `decide`).

## Proved false

- `nonEscalation_false : ¬ nonEscalation` (checked in Lean). **Part 4 is false on the core.**
  Part 4 says every taken start of kind `.lent` carries `st.payload = .body (.right r)` and
  comes from an item with `rightNow = some q`. But `payloadOk` takes `.lent` with
  `.body (.piece _)` (law 22: a hand lent to one's own agent), and `startBacked`'s lend branch
  takes it. The case is the base on `pieceLendPre` of `Proofs/Grounding.lean` (D hands herself
  the hand of the cap, then lends it to agent 9: `f008LendHand`): `aBase3` is well begun, at the
  voice defaults, the lend is taken at the base (`atBasePoint`), and its payload is a piece.
  The mender's note "a lend of a hand is not a kind" holds for part 3's `stood`, not for part 4's
  `st.kind = .lent`. It is the same history as `noStartExceedsItsSource_false` (section E).
  Mend for the next edition: part 4 asks `.lent` starts with a right payload only
  (`∀ r, st.payload = .body (.right r) → ...`), or names `.given ∨ (.lent with a right)`; a
  lent hand is part 3's matter (a hand lent to an agent is a piece lend, held by an agent).

## Proved (a part, as its own theorem)

- `nonEscalation_keys` (part 2): in every line of `inEveryLine`, a taken act that starts a key
  starts it for its own sender, who is a person. From `startBacked`'s `.ownKey` branch.

## Not closed (none has a proof here; with part 4 false the whole statement is out)

- Part 5 (removal by silence), as stated: not tried in Lean. Plan: the act starts no owner state
  so `ownerState` is unchanged; `since` (dropWhile at her ownership) grows by appending; the new
  items cannot answer for her (`here`/`voice`/`challenge` holders are the sender by `payloadOk`;
  `voiceLentBy` is off at the defaults), and a taken act of anyone else adds a `sent` entry with
  `who ≠ person d`, while an act of hers off the fixed path adds none. The old
  `nonEscalation_silence` (EZEscalation) is the shape; needs `openChallengesBy` append lemma with
  `stops`.
- Part 3 (hands), part 4 (gives, once mended), part 1 (backing by owners, content, signatures):
  not tried. Part 1 needs `VoicesKept` and that a well-made state stays well made
  (`aWellMadeStateStaysWellMade`, section D's proof, and the run-2 `ADWellMade`/`EZBasic` do not
  build on the frozen core); the signature clause also needs a keeping of `mustSign` at the
  voice's point.
