# Run 5, stage 1, change 2: the contract and the invariants on the mended core

The judge, run from `proofs/` on 16 December 2026, after the last edit:
`timeout 900 lake build Machine.Contract Machine.Proofs.Ed4.Reached_Proofs Machine.Proofs.Ed4.Invariants`
→ `Build completed successfully (19 jobs).` No `sorry`, no `native_decide`, no
new `axiom` in the three files. `Core.lean` was unchanged in the working tree
at that build (`git status --short proofs/Machine/Core.lean` empty); the
mender working beside this step for D6, D7, D9, D13 had not yet written. **A
build after that mender lands is still owed**, and what it breaks is not
known here.

Marks: **kept** (builds as it stood, statement as the mender left it),
**restated** (statement changed in this step, name kept), **mended** (proof
only), **new**.

## The six red proofs, and why each was red

| Line (before) | Lemma | What broke | Mark |
|---|---|---|---|
| 240 | `startBacked_payloadOk` | `startBacked` gained a sixth conjunct (everyone holds a give only, law 24); projection index | mended, and restated over every line `ln` |
| 246 | `startBacked_starterOk` | same | mended, and restated over every `ln` |
| 456 | `Backed_starts` | `Backed` gained a conjunct (a deploy's outcome, laws 23, 31); index | mended, and restated over every `ln` |
| 462 | `Backed_ends` | same | mended, and restated over every `ln` |
| 468 | `Backed_signed_in` | **false of edition 4 as stated**: a backed act sent with the deploy's outcome while the lock is open need not come through a sign-in way | restated (conclusion is now the sign-in conjunct as `Backed` says it); run 4's meaning kept as `Backed_signed_in_of_notDeploy` |
| 815 | `judge_congr_base` | `polOf` now reads `(base.at n).atDeploy s`; `exact` became `rw` | mended |

What shows `Backed_signed_in` (run 4's form) false: `Reached.lean`'s
`#guard` on `firstActs` (`ReachedExamples`): `firstKey1` is sent with
`deploy := true`, verifier 0, at the empty base whose one point holds no way,
and the base takes it (`allTaken (wE t []).base.1`). Worked by hand from that
guard; no separate scratch file.

**Restated over every line (`ln`).** `startBacked_shapeOk`, `_payloadOk`,
`_starterOk`, `startBacked_hangs`, `Backed_placed`, `Backed_starts`,
`Backed_ends`, `Backed_signed_in` were said only at the default line
`.notSaid` (`Backed … ln := .notSaid`), so no proof could apply them to
`judge_taken_backed`, which gives `Backed … l.state.line`. Each now takes
`{ln : LineOf}`: stronger, the old form is the case `ln := .notSaid`.

## The contract (`proofs/Machine/Contract.lean`), every lemma by name

Ids (`t.idsOf`), kept: `idsOf_place`, `idsOf_stamp`, `idsOf_sender`,
`idsOf_ends`, `idsOf_standsOn` (making ids changes none of these),
`idsOf_id`, `idsOf_of_not_madeIds` (the id is the act's own unless ids are
made), `judgingPoint_idsOf` (the judging point does not see the made ids),
`stamp_base_le_judgingPoint` (the act's own base point is at or before its
judging point).

Live, kept: `liveWith_iff` (its conjuncts), `liveWith_starts_new` (each start
id is new), `liveWith_ends_live` (each end is started and not ended),
`liveWith_distinct` (its start ids differ).

Starts: `startBacked_eq`, `startBacked_iff` (its six conjuncts; kept as the
mender restated them), `startBacked_shapeOk`, `startBacked_payloadOk`,
`startBacked_starterOk` (restated over `ln`), `shapeOk_iff` (shape by how a
kind lasts, kept), `startBacked_hangs` (what hangs lasts while its source,
restated over `ln`); by starter, kept: `starterOk_write`, `_mayEnd`,
`_oneOwner`, `_ownerAct`, `_winning`, `_herself`, `_ownRecord`, `_door`,
`_nobody`, `_making` (what each kind of starter asks).

Ends, kept: `endBacked_iff`, `endBacked_none` (no ender, no end),
`endBacked_started` (an end names a started item).

Backed: `Backed_iff` (its ten conjuncts; kept as the mender restated it),
`Backed_placed`, `Backed_starts`, `Backed_ends` (restated over `ln`),
`Backed_signed_in` (restated, above), **new** `Backed_signed_in_of_notDeploy`
(an act not sent with the deploy's outcome is a reaction or came through a
way), **new** `Backed_deploy` (an act sent with the deploy's outcome finds the
lock open and is the first key while no first owner stands, or is the first
owner's).

T, **new**: `tBacked_iff` (what takes T in its parts: an owner state stands;
the act stands on it or need not; it starts no voice; every voice it stands
on names its content, and the state as the table says, and hangs on a seat;
the seats' persons win or the silence removes), `tBacked_ownerState` (what
takes T needs an owner state).

Refuser, kept: `refuser_eq`, `refuser_none_iff`, `refuser_code_iff`,
`refuser_policy_iff`, `refuser_close_iff`, `refuser_limit_iff`,
`refuser_rule_iff` (each refusal by its test), `refuser_ne_live`,
`refuser_ne_backed` (the refuser never says live or backed),
`closeObjects_iff`, `refuser_ne_close_of_level_zero` (a level-0 act is never
refused for the close).

Level, kept: `levelAt_eq`, `levelAt_of_levelZero`, `levelAt_of_not_levelZero`,
`levelAt_zero_iff`, `levelAt_le`, `levelAt_pos_iff`, `levelAt_of_off`.

Judge, kept: `judge_eq`, `judge_taken_iff`, `judge_refused_live_iff`,
`judge_refused_backed_iff`, `judge_refused_code_iff`,
`judge_refused_by_refuser_iff`, `judge_refused_policy_iff`,
`judge_refused_close_iff`, `judge_refused_limit_iff`,
`judge_refused_rule_iff`, `refusedLive_eq_false_iff`, `judge_taken_live`,
`judge_taken_backed`, `judge_taken_refusal`, `judge_refused_of_refusal`;
`judge_congr_base` (mended: the judge reads the base's record only at points
at or before the judging point).

Step, kept: `step_of_taken`, `step_of_refused`, `take_started`,
`take_ended` (with what the act used, D7), `mem_take_started`,
`Line.answer_taken`, `Line.step_state`, `Line.step_congr_base`.

Not added (budget): the brief's `judge_deploy_…` lemmas (a deploy's first acts
taken; the deploy's outcome refused once the policy has ever held a way).
`Backed_deploy` gives the gate's half; the "ever held a way" half needs
`State.deployOpen` followed along the base's run.

## The invariants

Proved, in `proofs/Machine/Proofs/Ed4/Reached_Proofs.lean`
(`Machine.Proofs.Ed4.Reached`), from edition 4's reached definition (the empty
machine, D1, D2), for the tables named:

- `aLaneRunsUnderItsBaseRecord_holds` (every table): a reached lane is
  `run t b { line := .lane n } h` under the base's newest record.
- `everyItemHasItsShape_v3`, `_v5`.
- `ownershipsSitOnTheFixedPath_v3`, `_v5`.
- **new** `aReachedBaseSaysItIsTheBase` (`l.state.line = .base`),
  `aReachedLaneSaysItsNumber` (lane `n` of a reached whole says `.lane n`),
  `aReachedLaneIsALane`, `aReachedBaseIsNeverClosed` (`openOf = .base` and
  `openFor ≠ .closed`). These are the two that `tries/whatAClosedLaneTakes.md`
  asked for.
- The tools: `reached_of_step` (now from the two empty lines) and
  `whole_inv2` (a property of the base and one of each lane `n`).

Proved, in `proofs/Machine/Proofs/Ed4/Invariants.lean`:

- **new** `voicesSitInNoSlot_v3`, `_v5` (stated in `Reached.lean`):
  everything follows from the shape, since a voice lasts while its source does.
- `voicesSlotless`: K339's invariant under the try's name and statement
  (`nextActAt Table.v5 b l a → ∀ it ∈ l.state.started, it.kind = .voice →
  it.slot = none`). It is proved here through `voicesSitInNoSlot_v5`, so it no
  longer needs the scratch induction in
  `.lake/scratch/try5/K339inv.lean`.

Stated in `proofs/Machine/Reached.lean` (as `def … : Prop`, like run 4's six),
**not proved**:

- `startedIdsDiffer` (J): started ids differ.
- `everyEndedIdIsOfAStartedItemNotARow` (J): every ended id is of a started
  item that is not a row. Not checked: D7's `usedBy` ends what an act used,
  and whether a row can be among that was not checked.
- `everyStartedItemHasItsTakenAct` (T): every started item of a reached line
  has an act its record keeps as taken that started it (by the started id;
  the record keeps the act with the made ids, B4a).
- `whatHangsHangsOnAnEarlierSource` (D): `hangsOnEarlier s.started []`. A
  given or lent that hangs has an earlier source that is an ownership, given,
  lent, hand or maker.
- `everyReachedStateHasItsOwnersAsSaid`: `State.ownersAsSaid` of every
  reached state, said as its own invariant. `everyReachedStateIsWellMade` is
  still only a `def`.
- `anOwnershipSitsBesideAnOwnerState`: an ownership in `started` means
  `ownerState started` is some.

Stated in `Ed4/Invariants.lean`, **not proved**: `judgeReadsOnlyWhatSheSees`.
Two reached lanes under one base record that differ only in what is hidden
from person `p` (`Line.differOnlyInHiddenUnder`, `Sent.butBefore` equal) give
the same verdict to her act when it names nothing hidden in either. It is
said with U's definitions (`Laws/U_NonInterference.lean`), since
`Contract.lean` imports only the core. It is not checked against any history.
The `maySee`/`rightsSeenBy` half of the try's lemma 1 is not stated.

Run 4's three still open: `theBaseStaysPlacedAndSound`,
`aPersonHoldsOneOwnership`, `everyReachedStateIsWellMade`. Run 4's
`Ed3/Invariants.lean` (`sound_step`, 1 to 420) is the road for J and D,
through `State.sound`. It was not ported: there was no budget for it.

## Found false (change 2)

- `Backed_signed_in` as run 4 stated it: false of edition 4 by design (D1, the
  deploy's outcome). It was restated, not sent back: the core is right and
  the lemma was behind it.
- No invariant was found false. The stated, unproved ones were not checked
  against histories.

## Files written

`proofs/Machine/Contract.lean`, `proofs/Machine/Reached.lean` (statements
only; the runner widened the brief to allow this),
`proofs/Machine/Proofs/Ed4/Reached_Proofs.lean`,
`proofs/Machine/Proofs/Ed4/Invariants.lean`, this page. Nothing was staged
or committed.

## Round 2 (after the second mend, `b580ee4b`)

The mender's changes to `Core.lean` left four places in `Contract.lean` whose
copied text lagged the core. I brought each in line with the core under its
own name:

- `starterOk`, `.making`: now `makes t a started ln` (neon B12). So
  `startBacked_eq` (by `rfl`) and `startBacked_iff` build again.
  `starterOk_making` is **restated** over every `ln`.
- `startBacked_eq`, `startBacked_iff` **restated**: their fourth conjunct is
  now `st.holder != .everyone || st.kind == .given || st.kind == .narrowing`.
  A give to everyone can be narrowed by its giver (neon B8, law 26).
- `enderOk`, `.giverById`: now `x.heldBy a.sender.who` (neon B6). So
  `endBacked_iff` builds again, its statement unchanged.
- `refusedLive`, the contract's copy of the judge's first test: now with
  `voiced := tBacked t a s.started s.sent (nowOf t s a₀)`. A voiced act skips
  `namesHers` and D13's ends test (fable R3, neon B11). So `judge_eq` (by
  `rfl`) builds again.
- `refusedLive_eq_false_iff` **restated** to match: `tBacked … = true ∨
  namesHers … = true`, and the `hiddenIsMissing` clause holds only where
  `tBacked … = false`. Its proof is a case split on `hiddenIsMissing` and
  `tBacked`.

No other lemma was touched. Everything listed above still holds as marked.

**The judge.** Run from `proofs/` after these edits,
`timeout 900 lake build Machine.Contract Machine.Proofs.Ed4.Reached_Proofs Machine.Proofs.Ed4.Invariants Machine.Laws Machine.Edition4Pairs`
printed `Build completed successfully (51 jobs).` This was a real rebuild:
the Ed4 files were rebuilt against the new `Contract`. No proof in the Ed4
files needed a change.

**The seven stated invariants, by evaluation.**
`proofs/.lake/scratch/contract5/inv7.lean` (`lake env lean`, no error) says
each invariant as a `Bool`. The checks:

- `startedIdsDiffer`
- `everyEndedIdIsOfAStartedItemNotARow`
- `everyStartedItemHasItsTakenAct`, by started id in the record's acts
- `whatHangsHangsOnAnEarlierSource`
- `everyReachedStateHasItsOwnersAsSaid`
- `anOwnershipSitsBesideAnOwnerState`
- `voicesSitInNoSlot`

It ran them on every reached line within reach:

- Edition4Pairs' base runs from the empty base: `rb first2` (2 acts),
  `rb withWay` (4), `rb wayGone` (6).
- `ReachedExamples`' `firstActs` base, under v3 and v5 (6 acts).
- The lane-5 making plus a write after `firstActs`, under v3 and v5 (2 acts).

Output: `true` for all seven on all seven lines. **None is shown false.** The
histories are thin, and that limits what this shows. No reached lane in them
holds a voice, a lend, a give or an ended row, so J's "not a row" clause, D
and the voice invariant are barely exercised. Most of Edition4Pairs' lane
guards run from hand-written states (`lane3`, `oldStart`), which are not
reached, so I did not use them. `judgeReadsOnlyWhatSheSees` is not decidable
as stated and was not evaluated.
