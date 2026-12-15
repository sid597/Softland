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

## Second try, after neon's remend (statement as of 71800673)

Judge: `lake build Machine.Proofs.Laws.T_NonEscalation_Proofs` clean (25 jobs); `#print axioms` shows only `propext`, `Classical.choice`, `Quot.sound`. The file now also imports `Machine.LawsPairs.T_NonEscalation` (for `b3Ag`). The old `nonEscalation_false` (a `.lent` piece in part 4) no longer elaborates: part 4 now covers rights only. It is replaced.

- **Proved false: `nonEscalation_false`, through part 3, in the begun state.** `State.wellBegun` asks nothing of who holds a hand. `agBase` is `aBase3` with one more item, a `.hand` of `.globalRule` held by `.agent 9`, and it is well begun (`decide`). With no history, beside `b3Ag`, agent 9's `agSet` (a global rule, standing on [660], no voice) is taken: `.winningOrHanded` accepts any held `.hand` of the piece. `standsOnPieceOf` is true, and the only stood item is the agent's hand, which is neither "a hand held by a person" nor a `.lent`. No reached history is needed. Within a history it cannot happen, because `payloadOk` starts a hand only for a person and a lent piece only for an agent.
  For the mender, either fix works: (a) part 3's last clause asks of hands started in the history only; (b) a hypothesis like `voicesAtTheirDefaults` says that every begun `.hand` is held by a person, and every begun `.lent` piece hangs on such a hand. (The begun state's `hangsOnEarlier` currently lets a lent piece hang on a given, lent or ownership, not on a hand.) The mend note said "a hand in the begun state is taken as begun". The statement does not say that.
- **Proved, as theorems of their own:** `nonEscalation_keys` (part 2, kept), and `nonEscalation_handsToPersons` (part 3, first clause: a taken `.hand` start goes to a person, from `payloadOk`).
- **Not closed (not tried in Lean this round):** part 1 (needs `tBacked` against `backedByTheirOwners`, and that a well-made state stays well made); part 3's lend and stands-on clauses for reached items (they look true: `liveWith` makes what an act stands on stand, and a lend of a piece needs a `.hand` or `.lent` source held by the sending person). Part 4 also looks true from `startBacked`'s `.give`/`.lend` branches, but `liveWith` accepts an `outside` id (draft standing, law 55) without `stands`. A draft agent standing on a lane item whose id coincides with a base maker id might get past the "source stands" clause. This is unchecked. Part 5: the plan above still holds.
