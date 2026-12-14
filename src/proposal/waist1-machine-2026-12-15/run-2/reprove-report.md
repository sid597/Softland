# The machine's proofs found again for the third pass — report

Written 15 December 2026 by the session that did step 2b of run 2, from
[reprove.md](reprove.md), after the mend of `74459f92`
([mend-core-report.md](mend-core-report.md)). Every line is a session's.

## 1. Result

**Green.** `lake build Machine`, from `proofs/`, ends with
`75 statements proved, 0 stuck or false, of 75`. The same build in a fresh
copy of `proofs/` outside the repository, with no `.lake`, is green too
(36 jobs, about 7 seconds).

- Every one of the 75 statements of `Machine/Statements.lean` has a theorem of
  its exact type under `Machine.Proofs`. `Check.lean` reads them from the
  compiled files.
- `#print axioms`, run over all 75 in a scratch file: the union of the axioms
  is `propext`, `Classical.choice` and `Quot.sound`, and nothing else. No
  `sorry`, `axiom`, `admit` or `native_decide` is in the proof files.
- Nothing is stuck and nothing was found false. So the stuck list in
  `Check.lean` is empty.
- `Core.lean`, `Statements.lean` and `Pairs.lean` were not touched.

## 2. What changed under the proofs, and how it was met

1. **A run's state now depends on its record.** With `idsOnce`, `Line.step`
   reads the record before it judges. So the old lemma "the state after
   `h ++ h'` is the state after `h'` from the state after `h`" is false in
   general, and so is `foldl_record`. They were replaced by runs from a line
   (`runL`, `runL_append`, `runL_cons`) and by one fact of a step:
   `lineStep_state`, the state after a step of the line is the three
   functions' step when the line takes the act, and the state as it was
   otherwise. `run_induct` keeps its statement: an invariant of the three
   functions' step is an invariant of every run. Every proof that walked a
   history (`oneOwnerActPerOwnerState`, the key window, the owner states, the
   `trace` lemma of `silenceTakesTheSetTime`) now walks lines.
2. **`judge` reads `staleInLive`, `openFor` and `levelAt`.**
   `judge_taken_iff` says so; `refuser_none_iff` has nine parts now (the
   empty act and the policy on a making act are new).
3. **`Backed` has three new lines** (signature on the fixed path, the cause,
   the place's owner for a person's record). `backed_all` takes it apart.
4. **New kinds.** A release is lent as a lent right is (`release_start`).
   `Kind.isRight` counts it in the four statements of item 3 that count it.

## 3. Every statement

"Stands": the proof is the text it had (some rest on lemmas that were proved
again underneath). "Again": proved again after the change. "New": a statement
that the third pass added. None is stuck or false.

| # | Statement | Table | State | Why the new proof holds |
|---|---|---|---|---|
| 1 | `refusedChangesNothing` | all | again | A step the line does not take leaves the state; the record gains `⟨a, refused w, …⟩` when judged, nothing when answered |
| 2 | `theStateOnlyGrows` | all | stands | |
| 3 | `theGateEndsOnlyWhatIsNamed` | all | stands | |
| 4 | `verdictsIgnoreBytesAndIndexes` | all | stands | |
| 5 | `lanesDoNotReadEachOther` | all | stands | |
| 6 | `oneOwnerActPerOwnerState` | all | again | A taken entry on `x` needs `x` latest before and passed after, and "passed" survives every later step of the line |
| 7 | `anIdStartsOnce` | all | stands | |
| 8–15 | the eight of item 2 (silence) | — | stand | |
| 16 | `anEndUnseatsExactlyWhatHangsOnIt` | — | stands | |
| 17 | `soundIsKept` | v3, page | again | A start that hangs is a lent right, a release or a voice, each with a started source |
| 18 | `endedIsEnded` | all | stands | |
| 19 | `onlyWhatHangsFalls` | all | stands | |
| 20 | `whatAnOwnerGaveStands` | all | stands | |
| 21 | `noStartExceedsItsSource` | v3, page | again | A release is started by `.lend` on `Table.v3` and by nobody on the page, so it is `Sourced` as a lent right |
| 22 | `noGiveUnderALend` | v3, page | again | A give asks a source that does not hang; a lent right and a release hang |
| 23 | `nothingLentEndsItsSource` | v3, page | again | A release is ended by holder, lender above or one owner on `Table.v3`, and by nobody on the page |
| 24 | `theCleanEnd` | v3, page | again | As before, with a release counted; a release that a sound state holds in a slot hangs on nothing and stands as it stood |
| 25 | `mustTake` | v3, page | again | Level 0 starts no slot item, owner state, ownership or lane, so no refuser fires; "starts or ends something" meets the empty-act refuser |
| 26 | `theLevelZeroLemma` | v3, page | again | More ended ids only shrink what passes; the one check that could grow, a person's first key, reads no ended id where "first" is "first ever" (P15), and a level-0 end touches no lane |
| 27 | `levelZeroNeedsOneLine` | v3 | again | New witness: `dropKey`, `lane2`, `hDrop`, `removeB [363] 10`, run by the kernel |
| 28 | `levelZeroNeedsAFixedJudgingPoint` | v3 | stands | |
| 29 | `levelZeroNeedsLimitsThatCountActs` | v3 | stands | |
| 30 | `levelZeroNeedsAJudgingPointApartFromSee` | v3 | stands | |
| 31 | `theWriterWhoCannotSee` | page | stands | |
| 32 | `herReceiptTellsThePartsClock` | page | stands | |
| 33 | `globalRulesChangeBelowT` | page | stands | |
| 34 | `anothersKeyIsWritten` | page | stands | |
| 35 | `aVoiceSurvivesAChangeOfOwners` | page | stands | |
| 36 | `noVoiceInAClosedLane` | page | again | Close is the seventh refuser now; on the page `openFor` is `openOf` and `levelAt` is the act's level |
| 37 | `onePersonReachesTAlone` | page | stands | |
| 38 | `theBaseReadsItsOwnPast` | page | stands | |
| 39 | `theBaseAtItsOwnPositionDoesNot` | page | again | `Backed`'s sender clause has a third case, a stored reaction, which the page (no `causes`) never meets |
| 40 | `aRevokedKeyStillSigns` | v3 | stands | |
| 41 | `aVoiceNeedsAKeyHeldAtTheJudgingPoint` | v3 | again | A voice sits on the fixed path, and there `mustSign` is "signatures are on" whenever the line is made (law 32) |
| 42 | `captureByATimeStampAhead` | v3 | stands | |
| 43 | `removalBelowTByARevokedSignInWay` | v3 | again | New witness: `passBase endWay`, then `hRevoked ++ [removeBC [363] 10]` |
| 44 | `staleLatestOrNotReplaced` | page | stands | |
| 45 | `staleLatestOrAllLive` | page | stands | |
| 46 | `anIAmHereClosesTheKeyWindow` | v3 | again | The line took the "I am here", so the state after it is the three functions' step; the fixed path's clock only grows along the line |
| 47 | `theFixedPathIsNotTheSendersChoice` | v3, page | again | The six kinds sit on the fixed path in both tables, and `placed` admits only it |
| 48 | `anEndSitsWhereWhatItEndsSits` | v3, page | stands | |
| 49 | `anActAddsOneItemToASlot` | v3, page | again | Only the refuser's index moved |
| 50 | `tIsAtLeastOneInEveryOwnerState` | v3, page | stands | |
| 51 | `everyOwnerStateMeetsLaw18` | v3, page; v3 | again | First half as before; second half: `lawfulState` with `perPerson` on `Table.v3` asks distinct persons of every owner state started |
| 52 | `everyOwnerActHasItsOwnState` | v3, page | again | A non-making owner act stands on the current state and names it; after an owner act the line took, every owner state has an id the line did not hold before it |
| 53 | `noJudgeForTheWriterWhoCannotSee` | page | stands | |
| 54 | `aStampAheadCapturesALane` | v3 | stands | |
| 55 | `aStampBehindCapturesALane` | v3 | stands | |
| 56 | `silenceTakesTheSetTime` | v3, page | again | The removal rests on silence; its open challenge was started by an act the line took, stamped at least its true time less `behind`; the judging point is at most `now + ahead` |
| 57 | `aTimerAtTheSumRemovesAtOnce` | v3 | new | Witness: distances 5 and 5, `allAt 5 (timedRemoval 0 10)`, run by the kernel |
| 58 | `theRecordOnlyGrows` | all | new | `Line.step` appends one entry or none |
| 59 | `anActIdIsUsedOnce` | idsOnce | new | An entry with its sender's own id is added only when the line holds nothing under that id |
| 60 | `aRepeatIsAnsweredNotJudged` | idsOnce | new | `Line.answer` returns `again` or `used` for a held id, and `Line.step` leaves the line |
| 61 | `nobodyElseUsesHerIds` | idsOnce | new | Such an act is not `idOk`: it is refused in the code's name, and `held` skips entries that are not `idOk` |
| 62 | `onlyAReactionCarriesACause` | v3 | new | `caused`, which `Backed` asks on `Table.v3`, says exactly this |
| 63 | `aCauseFiresAReactionOnce` | v3 | new | Every such taken entry carries the id `caused r x`, every taken entry is `idOk`, and those ids are distinct (item 59) |
| 64 | `aChainOfCausesHasAMaximum` | every n | new | `caused` bounds the depth by `maxCauses`; `causeOk`, which the line asks first, is the rest |
| 65 | `aReactionWritesWhereItsCauseSat` | v3 | new | `causeOk` gives the cause's place from the record; `caused` gives the same place or a release from it, or for a cause elsewhere a release of this lane |
| 66 | `aReleaseIsAPersonsToAReaction` | v3 | new | `payloadOk` for a release, and its source right is on the act's own part |
| 67 | `nobodyGivesToHerself` | v3 | new | `noSelfGive` in `startBacked` for `.give` |
| 68 | `anActThatDoesNothingIsRefused` | v3 | new | `refuseEmpty` |
| 69 | `aClosedLaneKeepsItsOwnersButForSilence` | v3 | new | A closed lane is made, close reaches level 1, and an owner act is at level 0 only when it rests on silence |
| 70 | `aClosedLaneStillTakes` | v3 | new | Witness: timer `some 10`, `hShut`, `hStill`, run by the kernel |
| 71 | `aLaneIsBornWithOneOwner` | v3 | new | In an empty line no start is backed but those of a making act, which says one owner state of one seat; the policy refuser then asks `mayMake` of the base at the judging point |
| 72 | `onlyAPersonAddsHerKey` | v3 | new | `.ownKey` asks a person holder who is the sender |
| 73 | `noKeyAfterTheLastIsRevoked` | v3 | new | With `firstKeyEver`, a person who ever had a key passes `.ownKey` only signed, at the judging point's base |
| 74 | `aPolicyChangeTakesTOrAHand` | v3 | new | A piece is started `winningOrHanded` and ended `[winning, handed]` or by nobody; a removal by silence starts an owner state, which sits on the fixed path while the act sits in the policy, so T means voices that win |
| 75 | `aKeyIsRevokedByItsPersonOrByT` | v3 | new | A key is ended by its holder or `winning`; the act sits in her record, so it starts no owner state and its voices win |

Counted: 36 stand, 20 proved again, 19 new, 0 stuck, 0 false (75). The 13
statements that the mend restated are all among the 20 proved again; the other
seven in that column are statements whose words did not change but whose
proof met a changed definition.

## 4. The retired statement and the other theorems

- **`aTakenActIsNotTakenAgain`** (retired). It still holds, and is proved, on
  every table that does not read the record first, `Table.page` among them:
  kept as `aTakenActIsNotTakenAgainWithoutIds` in `Shape.lean` (hypothesis
  `t.idsOnce = false`). On such a table the three components alone keep an act
  from being taken twice. On `Table.v3` it is false as it was written, as the
  mend report says, and the line's ids say more (items 59 to 61).
- **`Found.lean`** (the three holes of the first mend) and
  **`theCleanEnd_was_false`** in `CleanEnd.lean` are not statements. They ran
  on `Table.machine`; they now run on `Table.v3`, with `old` as
  `beforeMend .v3`, and every verdict is the one they had.

## 5. Notes for the main session

None of these blocks anything. They are what the proofs showed.

- **P15 sits in one line of the proof.** The level-0 lemma's proof needs
  "first key" to read no ended id. It is the only place where it does; with
  `firstKeyEver` off on a table whose key is `.ownKey`, that step fails, which
  is the mend report's finding (section 1) seen from the proof.
- **`aPolicyChangeTakesTOrAHand` and `aKeyIsRevokedByItsPersonOrByT` rest on
  placement.** `tBacked` passes on winning voices or on a removal by silence.
  What rules out the second is that a removal starts an owner state, which
  sits on the fixed path, while a change of the policy or of a person's record
  sits there and not on the fixed path. If the table ever let one act sit in
  two places, these two would need another argument.
- **`State.sound` names given and lent rights, not releases.** It says that
  neither sits in a slot; it says nothing of a release. No table can start a
  release in a slot (it lasts `whileSource`), so nothing is false, but
  `theCleanEnd`, said for any sound state, needed a case for a release that a
  state made by hand holds in a slot.
- **`aLaneIsBornWithOneOwner`** is proved by a walk over every kind's row of
  `Table.v3` in an empty line (`start_in_empty`). A new kind, or a new
  starter, means that walk has to be extended; the build will say so.

## 6. Files

Written: `proofs/Machine/Proofs/ThirdPass.lean` (the eighteen of item 10 and
`aTimerAtTheSumRemovesAtOnce`), this report.

Changed: `proofs/Machine/Proofs/Basic.lean`, `Shape.lean`, `Chains.lean`,
`Grounding.lean`, `CleanEnd.lean`, `Floor.lean`, `Findings.lean`,
`Found.lean`, `Mend.lean`, `Timed.lean`, `Check.lean`; one import line in
`proofs/Machine.lean`. `Silence.lean` is unchanged.

`Check.lean` now holds a list `stuck` of (statement, why, theorem against it)
and the number of statements, 75. It fails the build when a statement has
neither a proof nor a row, when a listed one has a proof, when a theorem named
against one is missing or rests on another axiom, and when the counts do not
add up to 75; it prints the two counts. Two mutants in the fresh copy were
refused: a proof renamed (`no proof of Machine.nobodyGivesToHerself`) and a
proved statement listed as stuck.

Nothing was staged or committed. Files of other sessions in the tree
(`proofs/Fusion*`, `proofs/Softland/M1/Scratch.lean`, the `Laws*` files) were
not touched.
