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
