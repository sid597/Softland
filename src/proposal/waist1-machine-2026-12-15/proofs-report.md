# The statements on the machine, proved — report

Written 15 December 2026 by the session that proved them, from a brief that
Sid pasted. Every line is a session's. The base was commit `68963eb0`:
[Core.lean](../../../proofs/Machine/Core.lean),
[Statements.lean](../../../proofs/Machine/Statements.lean),
[Pairs.lean](../../../proofs/Machine/Pairs.lean), and
[statements.md](statements.md) for the plain words.

## 1. Result

**All 46 statements are proved. None is stuck.** One of them, `theCleanEnd`,
was false as first defined, and one definition in `Core.lean` was changed for
it. Four are proved but say less than their plain words (section 4).

`lake build Machine` is green. `Statements.lean`, `Pairs.lean` and `LAWS.md`
are unchanged.

A theorem here is about this model. It does not say that the store does what
the model does.

**For Sid:** the change to the core (section 2), the laws that clash (3), the
statements that say less than they seem to (4), and three holes in the core
that no statement covers (5).

**Later the same day** the three holes were mended and eleven statements added:
section 9. Sections 1 to 8 are as they stood before that, at commit `94f01af1`.

## 2. The one change to `Core.lean`

**What changed.** `State.sound`, the test for a well-formed state, now also
asks that only ids that were started are ended.

**The statement that forced it.** `theCleanEnd`: end a right, give the same
right again, and the live rights are as before exactly when nothing had been
lent under the old one.

**The history that broke it.** D holds right 301. The state also lists id 305
as ended, though nothing with that id ever started. B ends 301. A gives D the
same right again, as 305. Both acts are taken and nothing was lent, but the new
right is dead at once, because its id is already on the ended list. D is left
with nothing.

**Why this change.** Law 26 is clear: a new give is a new permission. No
history from a well-formed start reaches such a state (`soundIsKept`, on the
two tables), so the test for a well-formed state was too loose, not the judge.

**What it touches.** No check of the judge reads `State.sound`, so no verdict
changes. All 138 pair checks pass. `endedIsEnded` and `theLevelZeroLemma` also
assume a sound state; their proofs do not use the new clause. The old failure
is kept as a checked theorem, `theCleanEnd_was_false`.

## 3. Laws that clash, with the checked history

In every lane here A, B and C own with weight 1 each and T is 2. D owns
nothing. "Clash" means that the two laws as written cannot both hold on the
history. "Gap" means that no law speaks to it, or that one law has two
readings. Which of the two it is, is this session's reading.

| Laws | What was run | Verdicts | Kind | Open as |
|---|---|---|---|---|
| 7 and 36 | The base caps a part at 5, and at 0 from its next point. D may write on part 5 and cannot see it. In the second history A also changes a setting there, stamped with the newer point. D reads the same in both, then writes. | first history: D's write taken; second: refused (limit) | clash; law 40's receipt then tells her which | P1 |
| 28 and 22, 52 | In the base, A alone gives D write on the part with the global rules. D changes a rule. Nobody gave a voice. | taken, taken | clash, if one owner's give counts as "handed" in law 22 | P7 |
| 28 and 32, 33 | In the base, A writes a key for B. | taken | clash, if keys sit in an ordinary part; the page does not say where they sit | P7 |
| 20 and 47 | D uploads bytes. A and B close the lane, then give voices to erase D's bytes. | the close taken; both voices refused (close); the erase refused | clash: erasing needs T, and no voice can be given after the close | P6, P2 |
| 32 and 3, 7 | The base has revoked B's key. B's voice, signed with it, comes through a door that has not heard. | taken | clash, for as long as the door is behind | P3, P14 |
| 30 and 3 | In the base, A ends a sign-in way. B then sends an act through it, stamped with the older point. | taken, taken | clash | L2, P7 |
| 21 and 30 | A base owner ends the way that B and C sign in through. In a lane with the timer on, A challenges both. | their "I am here" refused, twice; A's removal of both taken | clash: law 30 says that ending a way ends no ownership by itself | P7, P14 |
| 21 and 5 | With the timer on, A challenges B and C and sends their removal stamped one set time ahead. | all four taken; B's "I am here" after it, stamped 1, refused | gap: no law bounds how far ahead a door's time may be | P14 |
| 17 | A gives a voice for a close. B and C change the owner state. The close then cites A's old voice. | all six taken | gap: only the owner act names the owner state | P2 |
| 18 | A and B give A a second ownership. A closes the lane with her own two voices. | all six taken | gap: "owner" can be read as an ownership or as a person | L4 |
| 39 | A cell holds r1. B writes r2. A writes r3 in place of r1; in a second run, in place of r2. | r3 for r1: refused if stale means "not the latest", taken if it means "already replaced". r3 for r2: taken if it means "not the latest", refused if every live row has to be named | gap: three readings | P5 |

Two notes on the page's table, `Table.page`:

- The rows on keys and on ending a sign-in way rest on its reading that these
  sit in ordinary parts of the base, which one owner may write.
- It is looser than law 22 in one more place: one owner can change a global
  rule directly, with no hand at all. The history above does not use that.

## 4. Proved, but saying less than the plain words

- **`aVoiceNeedsAKeyHeldAtTheJudgingPoint`.** The Lean says that a voice signed
  with a key the base does not hold *at the point it is judged at* is refused.
  Its row in `statements.md` adds: "So one newer act on the fixed path, an 'I
  am here', closes the window above." That is not in the Lean, and on the core
  as it stands it is **false** (section 5, hole 1).
- **`captureByATimeStampAhead`.** The Lean says that acts of A alone leave her
  the only owner. It does not say that her stamp is ahead, and cannot: the
  machine has no true time. With honest stamps and two silent owners, the same
  history is law 21 working as it should.
- **`theWriterWhoCannotSee`.** The row says "no way of judging". The Lean fixes
  the judge to the page's own, so it says that *this* judge's verdict does not
  depend only on what she may see. It also does not need the receipt: laws 7
  and 36 clash by themselves.
- **`oneOwnerActPerOwnerState`.** The Lean counts the owner acts that name the
  state they replace. An owner act can avoid naming one by starting its state
  in an empty slot. The law still held where this was tried, because Backed
  asks the act to stand on the current state: the second act was refused. That
  was run once, not proved.

Two smaller limits:

- `lanesDoNotReadEachOther` takes the base as fixed. An act stamped at a base
  point that does not exist yet changes its verdict when the base grows (run:
  taken, then refused). Law 5 forbids such a stamp, at the door.
- `theCleanEnd` compares holders and rights, not who gave them. Who may end the
  new right can differ from who could end the old one.

## 5. Three holes in the core

Each breaks a law that is clear, on `Table.machine`. No statement is false
because of them, so under the brief's rule the core was left as it is. Each is
a checked theorem in
[Found.lean](../../../proofs/Machine/Proofs/Found.lean).

1. **A voice can leave the fixed path** (laws 7, 17, 32;
   `aVoiceCanLeaveTheFixedPath`). The base has revoked B's key, and A's "I am
   here" has moved the fixed path past that. B's voice signed with the old key
   is refused there. Sent to a part that nobody uses, it is judged at its own
   old stamp and taken, and a close that needs it is taken.
2. **A challenge can leave it too** (laws 7, 21;
   `aChallengeCanLeaveTheFixedPath`). The set time is 10 and the fixed path's
   clock is at 100. A's challenges of B and C are stamped 0. On the fixed path
   they start at 100 and her removal is refused. Sent to an unused part they
   start at 0, and she removes both at once. No stamp is ahead, so P14's bound
   would not stop it.
3. **A second owner state is not checked** (laws 17, 18;
   `aSecondOwnerStateIsNotChecked`). An owner act may start two owner states.
   The code checks the first, and the last is the one that counts. A and B pass
   such an act, T becomes 0, and D, who owns nothing, closes the lane with no
   voice.

**Recommended.** For 1 and 2, the table of kinds says where each kind sits, and
an owner state, an ownership, a voice, a challenge and an "I am here" are taken
only on the fixed path. `MACHINE.md` §11 has no such column, so the page needs
it as well. For 3, the code checks every owner state that an act starts. Each
fix should come with a statement that would have caught it: "every owner state
a lane reaches meets law 18", and "a voice or a challenge is judged at the
fixed path's clock".

## 6. The 46 statements

"Proved" means a theorem of that exact type in `proofs/Machine/Proofs/`, under
the same name. "Run" means that the statement says a history exists, and the
kernel ran the one from `Pairs.lean`.

| Item | Statement | Result | Why it holds |
|---|---|---|---|
| 1 | `refusedChangesNothing` | proved | The step returns the same state. |
| 1 | `theStateOnlyGrows` | proved | A taken act only appends, and the new clock is the later of two. |
| 1 | `theGateEndsOnlyWhatIsNamed` | proved | By the definition of a taken act. |
| 1 | `verdictsIgnoreBytesAndIndexes` | proved | The step reads neither. |
| 1 | `lanesDoNotReadEachOther` | proved; limit in section 4 | An act changes only its own lane's line. |
| 1 | `oneOwnerActPerOwnerState` | proved; says less (section 4) | The act that replaces a state is the latest of its slot from then on, and ids are new. |
| 1 | `anIdStartsOnce` | proved | Live refuses an id that was started. |
| 1 | `aTakenActIsNotTakenAgain` | proved | What it started is started, and what it ended is ended, for good. |
| 2 | `silenceKeepsLaw18` | proved | For every winning family. With two or more left, one owner never holds all of them. |
| 2 | `silenceKeepsNoRace` | proved | For every winning family. A winning set always has a member among those left. |
| 2 | `silenceIsThePagesRule` | proved | With weights of at least 1, only everybody has the whole weight. That owners differ is not needed. |
| 2 | `theFloorOfOneIsNeeded` | proved, by evaluation | Weights 5, 0, 1 with T = 6. |
| 2 | `severalAreRemovedInOneAct` | proved, by evaluation | Weights 2, 2, 2 with T = 5. |
| 2 | `aRaceAtFourOwnersOfOne` | proved | Owners 1 and 2, and owners 3 and 4. |
| 2 | `noRaceAtThreeOwnersOfTwo` | proved | A winning set has two of the three. |
| 2 | `noWeightsForTwoSeatKinds` | proved | Two winning and two losing sets have the same members between them, so the same total weight. |
| 3 | `anEndUnseatsExactlyWhatHangsOnIt` | proved | Step by step up the chain of lends. |
| 3 | `soundIsKept` | proved | For the changed definition (section 2). |
| 3 | `endedIsEnded` | proved | A live chain has no circle and is no longer than the list of items, so new items revive nothing. |
| 3 | `onlyWhatHangsFalls` | proved | The same chain is there after the act. |
| 3 | `whatAnOwnerGaveStands` | proved | What is given hangs on nothing. |
| 3 | `noStartExceedsItsSource` | proved | Read off the two tables' rows for given and lent. |
| 3 | `noGiveUnderALend` | proved | A give from a borrow is refused; a lend always hangs. |
| 3 | `nothingLentEndsItsSource` | proved | Read off who may end a right in the two tables. |
| 3 | `theCleanEnd` | **was false; proved after the change to the core** (section 2) | Before and after differ by the old right, the new one, and what was lent under the old one. |
| 4 | `mustTake` | proved | At level 0 no close, limit or rule applies, and the act starts no owner state. |
| 4 | `theLevelZeroLemma` | proved | With fewer ids ended, every check that passed still passes. |
| 4 | `levelZeroNeedsOneLine` | proved, run | Way 8 is ended in the base; A's removal of B and C is then taken. |
| 4 | `levelZeroNeedsAFixedJudgingPoint` | proved, run | A ends an old voice of her own, stamped later. |
| 4 | `levelZeroNeedsLimitsThatCountActs` | proved, run | D ends the right she holds, and there is room for another. |
| 4 | `levelZeroNeedsAJudgingPointApartFromSee` | proved, run | D ends her own see and is judged at her older stamp. |
| 5 | `theWriterWhoCannotSee` | proved; says less (section 4) | Two histories that look the same to her, two verdicts. |
| 5 | `herReceiptTellsThePartsClock` | proved, run | The same two histories. |
| 6 | `globalRulesChangeBelowT` | proved, run | Section 3. |
| 6 | `anothersKeyIsWritten` | proved, run | Section 3. |
| 6 | `aVoiceSurvivesAChangeOfOwners` | proved, run | Section 3. |
| 6 | `noVoiceInAClosedLane` | proved | For every state: on the page a voice has level 1, and close reaches level 1. |
| 6 | `onePersonReachesTAlone` | proved, run | Section 3. |
| 7 | `theBaseReadsItsOwnPast` | proved, run | Section 3. |
| 7 | `theBaseAtItsOwnPositionDoesNot` | proved | For every two acts: the point the second is judged at no longer holds way 8. |
| 7 | `aRevokedKeyStillSigns` | proved, run | Section 3. |
| 7 | `aVoiceNeedsAKeyHeldAtTheJudgingPoint` | proved; its row claims more, and the extra is false (section 4) | Backed asks for a key that the base holds at that point. |
| 7 | `captureByATimeStampAhead` | proved, run; says less (section 4) | Section 3. |
| 7 | `removalBelowTByARevokedSignInWay` | proved, run | Section 3. |
| 8 | `staleLatestOrNotReplaced` | proved, run | Section 3. |
| 8 | `staleLatestOrAllLive` | proved, run | Section 3. |

## 7. How it was checked

- `lake build Machine` is green in the repo, and from scratch in a fresh copy.
  `lake build`, the old targets, is green too.
- **The build now checks the proofs' completeness.**
  [Check.lean](../../../proofs/Machine/Proofs/Check.lean) reads the statements
  from the compiled file and fails unless each has a theorem of exactly its
  type that rests on no axiom but Lean's three (`propext`, `Classical.choice`,
  `Quot.sound`). Tried in a scratch copy: a `sorry`, a `native_decide` and a
  missing theorem each fail the build.
- `#print axioms` was also run on all 46 and on the four theorems beside them:
  nothing beyond those three.
- The histories use `decide +kernel`: Lean's kernel runs them, and no axiom is
  added.
- **Not checked:** nobody but this session has read the statements against the
  laws this time. Section 4 is one session's reading.

## 8. Files

| File in `proofs/Machine/Proofs/` | What it holds |
|---|---|
| `Basic.lean`, `Chains.lean` | Lemmas: the step taken apart, chains of lends, what the tables ask of a right. |
| `Shape.lean`, `Silence.lean` | Items 1 and 2. |
| `Grounding.lean`, `CleanEnd.lean` | Item 3. `CleanEnd.lean` also holds the history of section 2. |
| `Floor.lean`, `Findings.lean` | Item 4, and items 5 to 8. |
| `Found.lean` | The three holes of section 5. |
| `Check.lean` | The check of section 7. |

Beyond the brief: `Found.lean`, `Check.lean`, the imports in
`proofs/Machine.lean`, and the status lines in `proofs/MACHINE.md` and
`NOW.md`. `statements.md` still says that nothing is proved; it was left as the
earlier session wrote it.

## 9. The mend of 15 December

The go and its five conditions came to this session as a paste. The laws it
was made against are those committed in `4f2c7972`.

**All three holes are closed, all 57 statements are proved, and nothing is
stuck.** `lake build` is green, with no `sorry` and no axiom beyond the same
three. `Statements.lean` and `Pairs.lean` only gained lines.

### What comes to Sid

1. **The new law 17 and this mend disagree.** The third pass of the laws was
   being written while this was built, and was not committed. Its law 17 puts
   every act that takes T on the fixed path. By the go's condition, an end sits
   where the thing it ends sits, so erasing another's bytes by T sits on the
   part of the bytes. Both cannot hold. *Position:* follow law 17 once it is
   committed. An end that W backs would then sit on the fixed path, and one
   that the holder sends would stay on the part. `anEndSitsWhereWhatItEndsSits`
   would change its words, and a change to a global rule would move to the
   fixed path.
2. **The new law 58 leaves a gap.** It bounds how far ahead a door's time may
   be, and how far behind its base point may be, but not how far behind its
   *time* may be. `aStampBehindCapturesALane` shows what that allows: on a
   quiet fixed path, one owner stamps two challenges in the past and removes
   both other owners at once, with no stamp ahead. *Position:* add that bound.
   `silenceTakesTheSetTime` says what it gives: a removal can come early by at
   most that distance.
3. **An "I am here" does close the window of a revoked key now.** The third
   pass says in two places that it does not (`LAWS.md` section L, and the
   status of P3 in `PASS-3.md`). That was true of the core before this mend,
   and came from hole 1. It is now proved that it does, with keys read at the
   point an act is judged at, as the new laws 7 and 32 say. Law 58's bound on
   a door's lag still closes it where no newer act comes.
4. **One condition was met in another way than it was written.** The place was
   to be asked by the code's refuser. There it makes the old statement
   `mustTake` false: an "I am here" sent to the wrong place met every
   hypothesis of it (checked in `Pairs.lean`). So the place is asked in Backed,
   which already reads what it needs, and the verdict still says that the code
   refused.
5. **One tightening beyond the three holes.** An owner state in an empty slot
   used to name nothing. It must now always name the one it replaces, as law 17
   says. Without this, `everyOwnerActHasItsOwnState` is false.

### What changed in the core

| Change | Closes |
|---|---|
| Each entry of the table says where its kind sits: the fixed path or a part. What is started sits there, and what is ended sits at the act's place. | holes 1 and 2 |
| An act starts at most one item into a slot, of any kind. | hole 3 |
| Every owner state that an act starts is checked against laws 16, 17 and 18, and not the first alone. | hole 3 |
| An owner state always names the one it replaces. | the empty slot |

Hole 3 was wider than section 5 says: it also let law 16 be passed by. A person
with no key could join a lane whose second owner state turned signatures on.

A vault entry sits on the fixed path in the model, as in the base's first
state, so that no reader of a part sees it. No law says where it sits. That is
this session's choice.

### The holes, before and after

Run on the table as the core had it (`beforeMend`), then on the table as it is.
`Found.lean` holds the same as theorems.

| Hole | Before | After |
|---|---|---|
| 1. A voice with a revoked key, sent to an unused part; a close cites it | taken; the close is taken | refused (code); the close is refused |
| 2. Two challenges sent to an unused part; a removal follows at once | all taken; A owns alone | both challenges refused (code); the removal refused; three owners |
| 3. A second owner state sets T to 0; D, who owns nothing, closes the lane | both taken | the owner act refused (code); the close refused |

### The eleven new statements

The four strong forms that were asked for:

| Plain words of | Strong form | Result |
|---|---|---|
| `aVoiceNeedsAKeyHeldAtTheJudgingPoint` | `anIAmHereClosesTheKeyWindow` | proved, on the machine's table. On the page's table it is false: the voice is taken (run), because a key is read at the voice's own stamp (L1). |
| `captureByATimeStampAhead` | `aStampAheadCapturesALane` | proved, run. The converse, "only with a stamp ahead", is false: `aStampBehindCapturesALane`. What does hold is `silenceTakesTheSetTime`. |
| `theWriterWhoCannotSee` | `noJudgeForTheWriterWhoCannotSee` | proved, for every judge that is never looser than the page and takes what the clock does not touch. |
| `oneOwnerActPerOwnerState` | `everyOwnerActHasItsOwnState` | proved, from any state with one slot for owner states, as every first state has. |

What the mend makes hold, all proved:

| Statement | Hole |
|---|---|
| `theFixedPathIsNotTheSendersChoice` | 1 and 2 |
| `anEndSitsWhereWhatItEndsSits` | the same, for ends |
| `anActAddsOneItemToASlot` | 3 |
| `tIsAtLeastOneInEveryOwnerState` | 3 |
| `everyOwnerStateMeetsLaw18` | 3 |

### How the mend was checked

- **Nothing else moved.** The committed core before the mend and the new one
  were run side by side in a scratch copy. On 2,700 random histories of 30
  well-placed acts they give the same verdicts. On 2,700 with misplaced acts
  and the acts of hole 3, `beforeMend` gives exactly the old core's verdicts.
- **The pairs bite.** Each part of the mend was taken out in a scratch copy.
  Four failed the pairs at once. One, checking the first owner state alone,
  passed them, because the rule of one item per slot caught its history first;
  a pair was added for it, and it then failed.
- 40 pair checks are new, 178 in all. `Check.lean` now asks for 57 proofs.
- **Not checked:** the statements of item 9 are read by nobody but this
  session, and the third pass of the laws has not been held against the
  machine.

### Files

`Core.lean`, `Statements.lean` (item 9), `Pairs.lean` (item 9), the proofs that
the new definitions touched, and two new files in `proofs/Machine/Proofs/`:
`Mend.lean`, and `Timed.lean` for the three statements about true time.
`Found.lean` was rewritten from "a hole is there" to "before and after".
`MACHINE.md` §5, §6, §7, §11, §13 and §16 follow the core. Beyond the go: the
bound on a late stamp in §13.
