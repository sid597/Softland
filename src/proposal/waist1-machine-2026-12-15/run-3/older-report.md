# Stage 2, the older statements (first try, sonnet; budget spent, Check is NOT green)

Judge: `lake build Machine.Proofs.Check` fails. Built clean now: `Basic`, `Chains`, `Silence`, `Found`.
Failing: `Shape` (6 errors), `Grounding` (19), `Floor` (26). Everything downstream of those
(`Findings`, `Mend`, `Timed`, `CleanEnd`, `ThirdPass`, `Check`) is not yet reached. No `sorry`, no new `axiom`.
No statement text changed; no statement found false yet.

## Mended
- `Basic.lean`: `judge` now has a draft `outside` list, a `hiddenIsMissing` test and `agents` in `viewOf`.
  New `outsideOf`, `hiddenBad`; `judge_taken_iff` is `(live ∧ Backed ∧ refuser = none) ∧ hiddenBad = false`;
  `judge_taken` keeps its three-part shape (with `outside`, `sent`); `judge_taken_hidden` added.
  `live_parts` now gives `i ∈ outside ∨ (stands ∧ not a row)` (law 59, 55); `live_parts_standsOn` is the old form for `outside = []`.
  `newItems a now root` writes `root`, `giver`, `givenFrom`, `lentFrom` as `State.take` does; `take_started/take_ended/
  reachedOf_take_*` take `root`; `step_taken`, `lineStep_record`, `lineStep_cases` carry `actRoot ... agents`.
- `Chains.lean`: `startBacked/endBacked/Backed` lemmas take `sent` (and `outside`); `backed_all` reads the new
  `signFixed` conjunct; `Sourced.covers` reads `rightNow` (law 26 narrowing), not `rightOn`;
  `placed_parts` now says `admits ∨ (lend sits where its source sits)` and the owner is `if holder.isPerson then holder else sender`;
  `nobody_start`, `give_start`, `lend_start` take `codeStarter t st.kind X = X` (law 52 makes an owner state, hand or piece `.winning`
  whatever the table's row, so "startedBy = nobody ⇒ false" is false for those kinds); `codeStarter_kind` proves it for given, lent, release on `Two`.
  `lend_start`, `lent_start`, `release_start` take `hnp : ∀ k, st.payload ≠ .body (.piece k)`: a lend of a hand as a piece (laws 22, 24) is no longer a right.

## Stuck, in order of the next fix
- `Shape`: `lineStep_record` shape (rfl needs the `agents` root now); line 146 `hst` must state `take ... (actRoot ... agents)`;
  lines 210, 249 `newItems a now` needs the root argument; 295, 298 unsolved (not read).
- `Grounding` (19) and `Floor` (26): not read. Expected causes: callers of `lent_start`/`release_start` now owe `hnp`
  (the statements about lends may need "the lend is of a right, not of a piece" or be false of a piece lend: check
  `nobodyGivesToHerself`-style statements of law 24/22 against `.lent, .body (.piece _)`); callers of `placed_parts` owe the lend-sits-with-source case;
  `Floor` rebuilds `judge_taken_iff.2` and now owes `hiddenBad = false` for the act with more ended ids (law 36: more ended ids
  can only make `seesItem` fail for the new act, so state it for the ends of the act itself).
- Not yet looked at: `Silence`/`Timed` bodies on `timedOut`/`bySilence` with `sent` (they build, but `Timed` is downstream of `Mend`).

## False on the new core
None established. Candidates to check once `Floor` and `Mend` build: statements about who may start a lent right (piece lends, law 24),
about `Backed` implying `stands` for everything the act stands on (draft `outside`, law 55), about what `placed` says of a lend's place.

# Stage 2, second try (opus, with one fork for Floor; budget spent, Check is NOT green)

Judge: `lake build Machine.Proofs.Check` fails in `Findings` (3 errors: `State.mk` now has 4 fields, `sent`; line 117
unsolved). Clean now: Basic, Chains, Silence, Found, Shape, Grounding, Floor, CleanEnd. Not reached: Findings, Mend, Timed,
ThirdPass (ThirdPass edited, not yet compiled). No `sorry`, no new axiom; Check's `stuck` list now has 5 entries.

## Mended
- `Shape`: roots (`actRoot … agents`) in `take`/`newItems`/`lineStep_onX`; the true record form is `refusedChangesNothingWithAgents`.
- `Grounding`: `stands_take`/`stands_of_take` take `root`; new `lend_src` (a lend's source is found, right or piece);
  `start_sound` no longer goes through `lent_start` (so owes no `hnp`); `noGiveUnderALend` proved directly (lent and
  release last `whileSource`, so they hang); `nothingLentEndsItsSource` reads `codeEnders` (= `endedBy` for rights on Two),
  `giverById`/`lenderAbove` now name `standsOn`, `holder` asks the voice clause. `right_start` removed.
- `CleanEnd`: roots generalized (`r1`, `r2`); `new` written as `newItems` writes it.
- `Floor` (fork): `levelZeroNeedsOneLine` uses `dropKeyS` (unsigned `dropKey` is refused under law 32); `refuser_none_iff`'s
  8th conjunct now asks `a.place` is a part (the limit check reads only parts) — Findings, Mend, ThirdPass destructure it
  and owe that premise. `no_slot_start`, `live_of_more_ended` take `sent`/`outside`.

## False on the new core (each with a checked theorem, listed in Check)
- `refusedChangesNothing`: the record keeps a refused act's root counted with the base's agents (law 60); the statement
  names `actRoot a l.state.started` with the default `[]`. `refusedChangesNothing_false` (Shape): agent 1 of person 7.
  A forced syntax change the mend missed; the statement should read `… (base.at (judgingPoint …).base).agents`.
- `noStartExceedsItsSource`: a hand lent to one's own agent is a `.lent` start with a piece payload (laws 22, 24).
  `noStartExceedsItsSource_false` (Grounding), from guard `f008RedBorrow`.
- `noKeyAfterTheLastIsRevoked`: by T the owners give leave for a new first key (law 56). `noKeyAfterTheLastIsRevoked_false`
  (ThirdPass), from guard `f029Red`: B revokes her only key, gets leave, adds a key unsigned.

## Stuck (listed in Check, no proof)
- `mustTake`: `judge` also asks `hiddenBad = false` (law 36); live+backed+level 0 do not obviously give it (an end backed
  by `giverByName` does not ask that the giver's source stands; `seesItem` does). May be false; no counterexample built.
- `theLevelZeroLemma`: `sent`, `holdsKey` under `signFixed`, and `hiddenBad` differ before/after `e`; the run-2 proof is
  kept in a block comment in Floor.lean with notes. No counterexample from `aBase3`+`dropKeyS`+`addKey`.

## Next
Findings (State literals take `sent := []`; line 117), then Mend, Timed, ThirdPass, against the changed `refuser_none_iff`.

# Stage 2, third try (opus; budget spent, Check is NOT green)

Judge: `lake build Machine.Proofs.Check` fails in `Timed` (3 errors, all in `silenceTakesTheSetTime`). Clean now, in
addition: `Findings`, `Mend` (both checked with `lake env lean`; Findings and Mend built by `lake build`). Not reached:
`ThirdPass` (edited by the second try, never compiled). No `sorry`, no new axiom. Check's `stuck` list now has 8 entries.

## Mended
- `Findings`: `State.mk` literals take `sent` (witnesses as metavariables, closed by `rw`); `hways` ranges over `sent`.
- `Mend`: `place_fixed` asks `st.hangs = false` (new `hangs_false`: a start of a kind not lasting `whileSource` does not
  hang, from `startBacked_parts`); `newItems_kind`; `ownerState_take` generalized over the root; `owner_act_stands` reads
  `tBacked … s.sent …` and simplifies `codeStarter` for owner states (law 52: `.winning`); law 18 reads `seatsAccount`'s
  new last conjunct (`h4.1.2`); `everyOwnerActHasItsOwnState` carries the root in `take`.
- `Timed` (partial): `stepRoot` (the root `step` counts an act to) threaded through `lineStep_taken`, `runL_started_mid`,
  `trace`; `openChallenges_spec` generalized to `openChallengesBy … stops` (answers now read the stops).

## Stuck (new, listed in Check, no proof)
- `aVoiceNeedsAKeyHeldAtTheJudgingPoint` (Findings): `placed` now admits a start that hangs where its source sits
  (lends sit with what they are lent from), and a voice lasts `whileSource`, so it hangs; for an arbitrary state the
  ownership item it hangs on may sit in a part, and there `mustSign` is false. Likely false over arbitrary states, true
  over reachable ones if an ownership never sits in a part; no counterexample built. Run-2 proof kept in a comment.
- `theFixedPathIsNotTheSendersChoice` (Mend): same cause (a voice is on the fixed path and hangs).
- `anIAmHereClosesTheKeyWindow` (Mend): its proof rests on the first; kept in a comment.

## Next
- `Timed.silenceTakesTheSetTime` (lines ~207–270): `timedOut` now reads `openChallengesBy` with the owner state's
  `stops` (when `stopsBySetting`) over a list filtered by `challengesOwnership`; `hsplit`/`hno` must be taken over that
  list, not `s₁.started`, and `answers … stops`. Then `ThirdPass` against `place_fixed`'s new `hh` (line ~503, kind?
  supply `hangs_false`) and `refuser_none_iff`'s part premise.
- Decide whether the three voice statements should read "over a history from a lane's first state" (an invariant that
  ownership items sit on the fixed path), which would close them.

# Stage 2, fourth try (opus; Check is green)

Judge: `lake build Machine.Proofs.Check` green: "58 statements proved, 17 stuck or false, of 75". No `sorry`, no new
axiom (Check's axiom test passes). Mending was traded for green: nine statements were taken out, eight of them only
because the budget ran out, not because they are known false. Their proofs are kept in block comments, so a later
session can mend them. A copy of ThirdPass before this try is at `proofs/.lake/scratch/ThirdPass.before-older4.lean`.

## Mended
- `ThirdPass.answer_taken_parts`: on the frozen core a bad cause refuses only a reaction's act; the clause now reads
  `t.causes → a.sender.who.isReaction → l.causeOk a`. `aChainOfCausesHasAMaximum` gets `isReaction` from `caused`
  (cause some) or `causeOk` holds outright (cause none). `taken_idOk` and the id statements build unchanged.
- `ThirdPass.keyLeavePre` builds again (its `open … in` had been swallowed by a comment), so the witness
  `noKeyAfterTheLastIsRevoked_false` checks.

## Stuck, possibly false (listed in Check, no proof, no counterexample built)
- `silenceTakesTheSetTime` (Timed): on v3 (`stopsBySetting`), `timedOut` counts as answers only the kinds in the
  owner state's `stops`. The statement's last clause reads `answers` under the default `FixedAct.all`. Where `stops`
  leaves a kind out (say `.here`), a later I-am-here answers by the statement but does not stop the clock. It would
  close with `answers … os.stops`, which is a change to the statement text, so not ours to make. Two mechanical gaps are
  also left, both written in the note above the commented proof: `hsplit` over the `dropWhile` suffix, and `hle` is
  now a conjunction.
- `aClosedLaneKeepsItsOwnersButForSilence` (ThirdPass): `levelAt` also gives level 0 on a closed lane to a timer-on
  shape (`closedTakesTimerOn`). The statement's only exception is silence.

## Stuck, only for lack of budget (listed in Check; proofs kept commented in ThirdPass)
- `aLaneIsBornWithOneOwner`, `onlyAPersonAddsHerKey`, `aPolicyChangeTakesTOrAHand`, `aKeyIsRevokedByItsPersonOrByT`:
  they rest on the helpers `ownKey_start`, `winningOrHanded_start`, `winning_start`, `making_start`, `tBacked_wins`,
  `startsState_none_of_place`, `v3_starter`, `start_in_empty`, also taken out. Each needs `{sent}` / `{outside}`
  passed to `startBacked`/`tBacked`, and its starter hypothesis read through `codeStarter` (v3 has `tInCode`).
  `startsState_none_of_place` also needs `place_fixed`'s new `hh`. This is mechanical; start with the helpers.
- `nobodyGivesToHerself`: `give_start` asks `codeStarter … = .give`.
- `aReleaseIsAPersonsToAReaction`: `startBacked` arguments.
- `aReactionWritesWhereItsCauseSat`: `stands`/`live_parts` and `rightOn` changed shape (lines ~301, ~329).
- Note: `Laws/EZFalse`, `Laws/EZEscalation` and `Laws/ADOwners` call these helpers too. They are not in Check's
  build and were not touched.

# Stage 2, fifth try (opus; Check is green)

Judge: `lake build Machine.Proofs.Check` green: "64 statements proved, 11 stuck or false, of 75". No `sorry`, no new
axiom. Of the seven statements the fourth try took out for budget, six are proved again and one is false. A copy of
ThirdPass before this try is at `proofs/.lake/scratch/older5/ThirdPass.before-older5.lean`.

## Mended (all in `ThirdPass`)
- Helpers brought back: `ownKey_start`, `winning_start`, `making_start` now take
  `codeStarter t st.kind (t.entry st.kind).startedBy = …` (v3 has `tInCode`); `ownKey_start` now says only
  "holder and sender are one person" (the third way, the owners' leave, is not needed). `tBacked_wins` passes `sent`.
  `startsState_none_of_place` is now for `Table.v3` and takes the act's backed starts, to get `hangs = false` for
  `place_fixed` from `hangs_false`. `v3_starter` reads through `codeStarter` and adds `.winningOrHanded`, `.mayEnd`.
  `start_in_empty` takes `sent`/`outside` empty (new `any_contains_nil`). New `rightNow_part` (a right covers its own
  part, through narrowing and the chain's meets).
- `aLaneIsBornWithOneOwner`: `outsideOf` of the empty state is `[]` (no owner state yet, so no draft).
- `onlyAPersonAddsHerKey`, `nobodyGivesToHerself` (`give_start` with its `codeStarter` premise),
  `aReleaseIsAPersonsToAReaction` (`release_start`'s no-piece premise from `payloadOk`; `rightNow_part`).
- `aKeyIsRevokedByItsPersonOrByT`: `codeEnders` for another's key is `[.winning]`, for her own `[.holder, .winning]`.
- `aReactionWritesWhereItsCauseSat`: `isReaction` read from `caused` to open `answer_taken_parts`; a reaction is no
  agent, so `outside` is `[]` and `live_parts_standsOn` gives `stands`; the release is read through `released`; a cause
  that the line does not hold has no place, which `caused` now refuses, so that branch is empty.

## False on the frozen core (listed in Check with its witness)
- `aPolicyChangeTakesTOrAHand`: `winningOrHanded` now also passes on a lend of a hand (laws 22, 24, 60). D is handed
  the cap by T, lends the hand to her agent 9, and agent 9 sets the cap standing on that lend: taken, no voices win,
  and agent 9 holds no hand. `aPolicyChangeTakesTOrAHand_false` checks it on the history of guard `f008RedBorrow`.
  It would hold with "a hand, or a lend of one" in its last clause; that is a change to the statement text.

## Left as before
- Stuck: `mustTake`, `theLevelZeroLemma`, the three voice statements, `silenceTakesTheSetTime`,
  `aClosedLaneKeepsItsOwnersButForSilence` (see the fourth try). `Laws/EZFalse`, `Laws/EZEscalation`, `Laws/ADOwners`
  call the helpers whose signatures changed here; they are not in Check's build and were not touched.
