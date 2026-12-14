# The statements on the machine — for Sid to read once

Written 15 December 2026 by the session that built the Lean core. Every line
is a session's. Nothing here is proved: a second session proves these, and it
starts on them as provisional. Nothing waits for this page.

**What this is.** `proofs/Machine/Statements.lean` states items 1 to 8 of
[MACHINE.md](../../../proofs/MACHINE.md) §16 as 46 named sentences about the
machine. The table gives each one in plain words. If a sentence does not say
what the law means to you, that is the thing to tell us: a proof of the wrong
sentence is worth nothing.

**How to read a row.**

- **Laws** are the numbers of [LAWS.md](../../../proofs/LAWS.md).
- **Pending** names the open question of
  [PASS-3.md](../../../proofs/PASS-3.md) the sentence rests on. It is then
  stated for the page as written, and your answer may change it. "no" means it
  waits on nothing.
- Items 1 to 4 say what the machine holds. Items 5 to 8 are findings about the
  page: each says that something unwanted can happen under the laws as they
  are written today.
- Each row has a test pair in `proofs/Machine/Pairs.lean`: a short history in
  which the act in question is taken and one in which it is refused, both
  checked by running the machine.

**Words.** A *taken* act is one the lane accepted; a *refused* act is kept in
the record and changes nothing. *T* is the number the owners' voices must
reach. An act *stands on* the ids it names as its grounds: a permission, an
ownership, voices, the owner state.

| Item | Statement | Laws | In plain words | Pending |
|---|---|---|---|---|
| 1 | `refusedChangesNothing` | 2 | A refused act changes nothing that a later verdict reads. | no |
| 1 | `theStateOnlyGrows` | 1, 7 | An act only adds: nothing started is removed, nothing ended comes back, and no clock goes back. | no |
| 1 | `theGateEndsOnlyWhatIsNamed` | 26, 27 | A taken act ends the ids it names and no others. The gate ends nothing by itself. | no |
| 1 | `verdictsIgnoreBytesAndIndexes` | 13, 14, 46 | Whatever bytes sit beside a lane and whatever index is kept over it, every verdict is the same. | no |
| 1 | `lanesDoNotReadEachOther` | 3, 4 | However the acts of several lanes are interleaved, each lane's record is what its own acts alone give. | no |
| 1 | `oneOwnerActPerOwnerState` | 17 | Of all the owner acts written against one owner state, at most one is taken. | no |
| 1 | `anIdStartsOnce` | 26, 42 | An id is started once and never used again. | no |
| 1 | `aTakenActIsNotTakenAgain` | 2, 42 | An act that was taken, and started or ended something, is refused if it is sent again. This is weaker than "an act id is used once", which the machine cannot hold (see the report). | L18 |
| 2 | `silenceKeepsLaw18` | 18, 21 | After a removal by silence the owners left can still reach T, and with two or more left none reaches it alone. True for any way of counting voices, not only weights. | no |
| 2 | `silenceKeepsNoRace` | 21 | If no two groups of owners with no member in common could both pass an act before a removal by silence, none can after it. | no |
| 2 | `silenceIsThePagesRule` | 17, 21 | With every weight at least 1, the machine's rule for silence and law 21's "lower of T and the weight of the owners who remain" pass exactly the same acts. | no |
| 2 | `theFloorOfOneIsNeeded` | 17 | With a weight of 0 allowed the two rules differ: weights 5, 0, 1 with T = 6, the first owner removed. | no |
| 2 | `severalAreRemovedInOneAct` | 21 | Weights 2, 2, 2 with T = 5 and two owners silent: removing one of them leaves the third still unable to act without the other; removing both in one act lets her act. | no |
| 2 | `aRaceAtFourOwnersOfOne` | 17, 18 | Four owners of weight 1 with T = 2 meet law 18, and two pairs with no member in common can each pass an act. | no |
| 2 | `noRaceAtThreeOwnersOfTwo` | 17, 18 | Three owners of weight 2 with T = 3: any two groups that can pass an act share an owner. | no |
| 2 | `noWeightsForTwoSeatKinds` | 17 | No weights and no T say "two of the three founders and two of the three investors". | no |
| 3 | `anEndUnseatsExactlyWhatHangsOnIt` | 25, 27 | Ending an id takes down that id and everything lent from it, directly or through further lends, and nothing else. | no |
| 3 | `soundIsKept` | — | A lane that starts well formed stays well formed. (A helper for the rows below.) | no |
| 3 | `endedIsEnded` | 26 | A permission that no longer stands never stands again, whatever is given afterwards. | no |
| 3 | `onlyWhatHangsFalls` | 25, 26, 27 | Whatever stood before a taken act, was not ended by it, and was not lent from something it ended, still stands after it. | no |
| 3 | `whatAnOwnerGaveStands` | 27 | When an owner is removed, what she gave to a person still stands. | no |
| 3 | `noStartExceedsItsSource` | 24, 25 | Every permission that is given or lent comes from a live permission its sender holds, and is no wider than it. | no |
| 3 | `noGiveUnderALend` | 25, 26 | Whatever is passed on from something borrowed is itself lent: it falls when the borrow falls. | no |
| 3 | `nothingLentEndsItsSource` | 25, 28 | Whoever ends a permission holds it, or holds the permission it came from, or is an owner. The power never comes from something lent below it. | no |
| 3 | `theCleanEnd` | 26, 52 | When a permission is ended and the same one is given again to the same holder, the lane's live permissions are as before exactly when nothing had been lent from the old one. This is the case where law 52's "what another owner can undo" is true. | L9 |
| 4 | `mustTake` | 19, 20, 21 | An act that only takes away, or an "I am here", sent by someone whose sign-in still holds and who has the standing for it, and within the code's ceilings, is taken whatever rules, limits or close the lane has. | L14 |
| 4 | `theLevelZeroLemma` | 19, 20 | Ending a permission, a hold on bytes, a voice or a vault entry never makes an act that was refused become taken, in a well-formed lane and as long as the act is judged at the same point. | no |
| 4 | `levelZeroNeedsOneLine` | 21, 30 | Across two lines it fails: one base owner ends a sign-in way, and a removal that the lane had refused is taken. | P7 |
| 4 | `levelZeroNeedsAFixedJudgingPoint` | 7, 21 | When the end moves a clock it fails: an owner ends an old voice of her own with a later time stamp, and her refused removal of two others is taken. | no |
| 4 | `levelZeroNeedsLimitsThatCountActs` | 43, 50 | If a limit counted what is held and not what was done, it would fail: ending one permission would free room for another. | no |
| 4 | `levelZeroNeedsAJudgingPointApartFromSee` | 7, 29 | If a writer who cannot see were judged at her own stamp, it would fail: ending her own see would bring back older, looser rules for her. | no (it is P1's option B) |
| 5 | `theWriterWhoCannotSee` | 7, 29, 36, 40 | No way of judging gives all three: a writer judged at her part's clock, a writer told her verdict, and a verdict that depends only on what she may see. | P1 |
| 5 | `herReceiptTellsThePartsClock` | 36, 40 | A writer who cannot see a part learns from her receipt whether someone else's act moved that part past a change in the base. | P1 |
| 6 | `globalRulesChangeBelowT` | 22, 28 | In the base, one owner gives a fourth person write on the part that holds the global rules, and that person changes a global rule. No voice is given. | P7 |
| 6 | `anothersKeyIsWritten` | 28, 32, 33 | In the base, one owner writes a key for another person. | P7 |
| 6 | `aVoiceSurvivesAChangeOfOwners` | 2, 17 | A gives her voice for a close. The other two change the owner state. The close is later taken with A's old voice counted. | P2 |
| 6 | `noVoiceInAClosedLane` | 20, 47 | A closed lane takes no voice. So the owners can erase another's bytes there only with voices given before the close. | P6, P2 |
| 6 | `onePersonReachesTAlone` | 17, 18 | The owners can give one person a second ownership. Law 18, counted by ownership, passes; she then reaches T with her own two voices. | L4 |
| 7 | `theBaseReadsItsOwnPast` | 3, 30 | Inside the base, a sign-in way is ended, and an act sent through it afterwards is still taken, because it was stamped with an older base point. | L2, P7 |
| 7 | `theBaseAtItsOwnPositionDoesNot` | 3, 30 | With the base judging each of its acts at the act's own position, that act is refused. | L2 |
| 7 | `aRevokedKeyStillSigns` | 7, 32 | The base has revoked a key. A voice signed with it, through a door that has not heard, is taken while the lane's fixed path has not moved past the change. | P3, P14 |
| 7 | `aVoiceNeedsAKeyHeldAtTheJudgingPoint` | 32 | Where signatures are on, a voice signed with a key the base does not hold at the point it is judged at is refused. So one newer act on the fixed path, an "I am here", closes the window above. | no |
| 7 | `captureByATimeStampAhead` | 5, 21 | With the timer on, one owner challenges the other two and sends their removal with a time stamp one set time ahead. She is the only owner left. Every act is hers. | P14 |
| 7 | `removalBelowTByARevokedSignInWay` | 21, 30 | After one base owner ends a sign-in way, two owners of a lane who sign in through it cannot answer a challenge, and the third removes both with honest time stamps. | P7, P14 |
| 8 | `staleLatestOrNotReplaced` | 39 | A cell holds r1. Bob writes r2 without `:replaces`. Alice writes r3 with `:replaces r1`. If stale means "r1 is no longer the latest", she is refused; if it means "r1 was already replaced", she is taken. | P5 |
| 8 | `staleLatestOrAllLive` | 39 | The same cell, and Alice names r2, the latest. If stale means "not the latest" she is taken; if a replacing write has to name every row still live, she is refused. | P5 |

**Not in the table**, and why, is in
[core-report.md](core-report.md): "an act id is used once" as the page says it,
and laws 44 and 45.
