# The statements on the machine — for Sid to read once

Written 15 December 2026 by the session that built the Lean core. Every line
is a session's. Nothing waits for this page.

**Since then, the same day, by the session that proved them:** all 57 were
proved against the laws as they stood before your third pass
([proofs-report.md](proofs-report.md)).

**Changed the same day for your third pass**, by the session that brought the
core in line with `LAWS.md` as committed in `a1bb6a51`
([its report](run-2/mend-core-report.md)). Each of the 57 was held against the
new laws. The table has a new column, **Against the third pass**, which says
one of three things:

- **stands**: the sentence is the one it was, and it is now claimed for the
  table of the third pass where it was claimed for the machine's table before.
  43 stand.
- **restated**: the sentence changed. 13 were restated.
- **retired**: the new laws make it false, or say more. 1 was retired, and its
  row is kept.

19 statements are new: one at the end of item 9, and item 10. That makes 75.

**Nothing in this table is proved for the third pass yet.** The proofs were
written for the core as it was and have to be found again; another session
does that. Each row still has its test pair, and all 459 checks pass.

**What this is.** `proofs/Machine/Statements.lean` states items 1 to 9 of
[MACHINE.md](../../../proofs/MACHINE.md) §16 as named sentences about the
machine, and item 10 for what the third pass adds. The table gives each one in
plain words. If a sentence does not say what the law means to you, that is the
thing to tell us: a proof of the wrong sentence is worth nothing.

**How to read a row.**

- **Laws** are the numbers of [LAWS.md](../../../proofs/LAWS.md).
- **[new, unread]** marks a sentence you have not read: one that is new or
  restated in this change, or one of item 9 from the first run. **[words
  corrected]** marks a row whose words were changed to say what its Lean says;
  the Lean did not change.
- **Pending** names what the sentence rests on that is not decided, and your
  answer may change it. It is one of three kinds: a line of `LAWS.md` section
  L ("section L: …"); a question of [PASS-3.md](../../../proofs/PASS-3.md),
  "After the third pass" (P15, P16, L20 to L26); or a law that the check of
  the laws against your words failed ("step 0: law n",
  [check-laws-v3.md](run-2/check-laws-v3.md)). "no" means it waits on nothing.
- Items 1 to 4, 9 and 10 say what the machine holds under the third pass.
  Items 5 to 8 are the clashes of the laws before the third pass. They are
  kept, stated against those laws, as the record; each row says which law
  closes it now, and a test pair runs the same history under the new laws.
- Each row has a test pair in `proofs/Machine/Pairs.lean`: a short history in
  which the act in question is taken and one in which it is refused, both
  checked by running the machine.

**Words.** A *taken* act is one the lane accepted; a *refused* act is kept in
the record and changes nothing else. *T* is the number the owners' voices must
reach. An act *stands on* the ids it names as its grounds: a permission, an
ownership, voices, the owner state. The *line* is a lane or the base.

| Item | Statement | Laws | In plain words | Against the third pass | Pending |
|---|---|---|---|---|---|
| 1 | `refusedChangesNothing` | 2, 54 | **[new, unread]** An act that the line does not take leaves what was started, what was ended and every clock as they were. If it was judged and refused, the record gains that act with its refusal, so its id is used. If it was only answered, or got the word for a used id, nothing changes at all. | restated: law 54 has the line keep a refused act's id. Before, it said only that the three things a verdict reads do not change | L25 |
| 1 | `theStateOnlyGrows` | 1, 7 | An act only adds: nothing started is removed, nothing ended comes back, and no clock goes back. | stands: these three things are as they were | no |
| 1 | `theGateEndsOnlyWhatIsNamed` | 26, 27 | A taken act ends the ids it names and no others. The gate ends nothing by itself. | stands | no |
| 1 | `verdictsIgnoreBytesAndIndexes` | 13, 14, 46 | Whatever bytes sit beside a lane and whatever index is kept over it, the lane's line is the same, every verdict in it. | stands | no |
| 1 | `lanesDoNotReadEachOther` | 3, 4 | **[words corrected]** However the acts of several lanes are interleaved, each lane's line is what its own acts alone give. The base is taken as it stands: the sentence does not let it move. | stands | no |
| 1 | `oneOwnerActPerOwnerState` | 17 | Of all the owner acts that name one owner state as the one they replace, at most one is taken. That every owner act names one is `everyOwnerActHasItsOwnState`, in item 9. | stands | no |
| 1 | `anIdStartsOnce` | 26, 42 | **[words corrected]** The id of a thing (a permission, a row, a voice) is started once and never used again, in a lane whose ids differ to begin with. An act's own id is another matter: item 10. | stands | no |
| 1 | `aTakenActIsNotTakenAgain` | 2, 42 | An act that was taken, and started or ended something, is refused if it is sent again. | retired: law 54 says more, and the line now keeps its act ids (`anActIdIsUsedOnce`, `aRepeatIsAnsweredNotJudged`, item 10). As it was written it is also false now: an act whose id is used is not taken, so it is not in the line when it comes again | — |
| 2 | `silenceKeepsLaw18` | 18, 21 | **[words corrected]** After a removal by silence that leaves at least one owner, the owners left can still reach T, nobody passes an act with no voice, and with two or more left none reaches T alone. True for any way of counting voices, not only weights. | stands: the silence operation did not change | no |
| 2 | `silenceKeepsNoRace` | 21 | If no two groups of owners with no member in common could both pass an act before a removal by silence, none can after it, as long as one owner is left. | stands | no |
| 2 | `silenceIsThePagesRule` | 17, 21 | With every weight at least 1, the machine's rule for silence and law 21's "lower of T and the weight of the owners who remain" pass exactly the same acts. | stands | no |
| 2 | `theFloorOfOneIsNeeded` | 17 | With a weight of 0 allowed the two rules differ: weights 5, 0, 1 with T = 6, the first owner removed. | stands | no |
| 2 | `severalAreRemovedInOneAct` | 21 | Weights 2, 2, 2 with T = 5 and two owners silent: removing one of them leaves the third still unable to act without the other; removing both in one act lets her act. | stands | no |
| 2 | `aRaceAtFourOwnersOfOne` | 17, 18 | **[words corrected]** Four owners of weight 1 with T = 2: two pairs with no member in common can each pass an act. That these four meet law 18 is checked by a test pair; the sentence itself does not say it. | stands | no |
| 2 | `noRaceAtThreeOwnersOfTwo` | 17, 18 | Three owners of weight 2 with T = 3: any two groups that can pass an act share an owner. | stands | no |
| 2 | `noWeightsForTwoSeatKinds` | 17 | No weights and no T say "two of the three founders and two of the three investors". | stands | no |
| 3 | `anEndUnseatsExactlyWhatHangsOnIt` | 25, 27 | Ending an id takes down that id and everything lent from it, directly or through further lends, and nothing else. | stands | no |
| 3 | `soundIsKept` | — | A lane that starts well formed stays well formed. (A helper for the rows below.) | stands | no |
| 3 | `endedIsEnded` | 26 | **[words corrected]** In a well-formed lane, a permission that no longer stands never stands again, whatever is given afterwards. The same holds of a voice or a hold on bytes: of anything that is not the value of a slot. | stands | no |
| 3 | `onlyWhatHangsFalls` | 25, 26, 27 | Whatever stood before a taken act, was not ended by it, and was not lent from something it ended, still stands after it. | stands | no |
| 3 | `whatAnOwnerGaveStands` | 27 | **[words corrected]** When an owner act is taken, whatever was given to a person and is not ended by name in that act still stands. So removing an owner does not end what she gave. | stands | no |
| 3 | `noStartExceedsItsSource` | 24, 25, 45 | **[new, unread]** Every permission that is given or lent, a release among them, comes from a live permission its sender holds, and is no wider than it. This is law 24's first sentence only. It does not say "lending to one's own agent or run comes with holding it": the machine keeps no record of whose an agent is, so a holder lends to any agent, run or stored reaction without the right to give, and that sentence of law 24 is not claimed. | restated: a release (law 45) is counted with the given and the lent | no |
| 3 | `noGiveUnderALend` | 25, 26 | **[new, unread]** Whatever is passed on from something borrowed is itself lent: it falls when the borrow falls. | restated: a release is counted | no |
| 3 | `nothingLentEndsItsSource` | 25, 28 | **[new, unread]** Whoever ends a permission holds it, or holds the permission it came from, or is an owner. The power never comes from something lent below it. | restated: a release is counted | no |
| 3 | `theCleanEnd` | 26 | **[new, unread]** When a permission is ended and the same one is given again to the same holder, the lane's live permissions are as before exactly when nothing had been lent from the old one, a release included. "As before" compares who holds what, not the ids and not who gave it. | restated: a release is counted. Law 52 no longer gives "what another owner can undo" as its reason, so the row no longer speaks of it | no |
| 4 | `mustTake` | 19, 20, 21 | **[new, unread]** An act that only takes away, an "I am here", a challenge, or a voice for one of these or for a removal by silence, is taken whatever rules, limits, close or policy there are, when its sender's sign-in still holds, she has the standing for it, it is within the code's ceilings, and it starts or ends something. | restated: it now asks that the act starts or ends something, since an act that does neither is refused. A challenge is on the list now, so that a closed lane takes one (law 20) | L20 |
| 4 | `theLevelZeroLemma` | 19, 20 | **[words corrected]** Ending a permission, a release, a hold on bytes, a voice, a key, a hand of the policy or a vault entry never makes an act that was refused become taken, in a well-formed lane and as long as the act is judged at the same point. | stands. For a key it holds because "her first key" is read as first ever; on the other reading it fails (a test pair shows it) | P15 |
| 4 | `levelZeroNeedsOneLine` | 19, 21, 32 | **[new, unread]** Across two lines it fails: in the base a person revokes her own key, which only takes away, and in a lane with signatures on her "I am here" is then refused, and a removal of her that the lane had refused is taken. | restated: before, the end was one owner of the base ending a sign-in way. That takes T now and changes the policy (law 22) | no |
| 4 | `levelZeroNeedsAFixedJudgingPoint` | 7, 21 | When the end moves a clock it fails: an owner ends an old voice of her own with a later time stamp, and her refused removal of two others is taken. | stands. Law 58 bounds how far that stamp may be from the true time | no |
| 4 | `levelZeroNeedsLimitsThatCountActs` | 43, 50 | If a limit counted what is held and not what was done, it would fail: ending one permission would free room for another. | stands | no |
| 4 | `levelZeroNeedsAJudgingPointApartFromSee` | 7, 29 | If a writer who cannot see were judged at her own stamp, it would fail: ending her own see would bring back older, looser rules for her. | stands. Law 36 took the other way: she is judged at the part's clock and may learn the point | no |
| 5 | `theWriterWhoCannotSee` | 7, 29, 36, 40 | **[words corrected]** Judged at the part's clock, a writer gets a verdict that does not depend only on what she may see: two histories look the same to her, and her act gets two verdicts. "What she may see" is the rows of the parts she sees and the receipts of the acts counted to her, which are her own and those of her agents, runs and stored reactions. Law 40 says "its sender": giving an agent's receipt to the person behind it is the machine's choice, and wider than the law's word. The same for every way of judging is `noJudgeForTheWriterWhoCannotSee`, in item 9. | stands, as a fact. It was a clash of laws 7 and 36. Law 36 now says that the point she was judged at is hers to learn, so it is no longer a finding against the laws. The two verdicts still happen under the third pass | no |
| 5 | `herReceiptTellsThePartsClock` | 36, 40 | A writer who cannot see a part learns from her receipt whether someone else's act moved that part past a change in the base. (Her receipts are taken as in the row above.) | stands, as a fact. Law 36 now says she may learn it | no |
| 6 | `globalRulesChangeBelowT` | 22, 28 | **[words corrected]** Under the laws before the third pass: in the base a global rule is changed though no voice was ever given. One owner gives a fourth person write on the part that holds the global rules, and that person changes one. | stands, as the record of the old laws. Closed by laws 22 and 56: the policy is not a part, and a change takes T unless handed by T (`aPolicyChangeTakesTOrAHand`) | no |
| 6 | `anothersKeyIsWritten` | 28, 32, 33 | Under the laws before the third pass: in the base, one owner writes a key for another person. | stands, as the record. Closed by law 56 (`onlyAPersonAddsHerKey`) | no |
| 6 | `aVoiceSurvivesAChangeOfOwners` | 2, 17 | Under the laws before the third pass: A gives her voice for a close. The other two change the owner state. The close is later taken with A's old voice counted. | stands, as the record. Closed by law 53: a voice is kept with the owner state it was given under and, by default, is dead once that state is replaced | no |
| 6 | `noVoiceInAClosedLane` | 20, 47 | Under the laws before the third pass: a closed lane takes no voice. So the owners can erase another's bytes there only with voices given before the close. | stands, as the record. Under the third pass it is false, by law 20 (`aClosedLaneStillTakes`) | no |
| 6 | `onePersonReachesTAlone` | 17, 18 | Under the laws before the third pass: the owners can give one person a second ownership. Law 18, counted by ownership, passes; she then reaches T with her own two voices. | stands, as the record. Closed by law 18: owners are counted by person (`everyOwnerStateMeetsLaw18`) | no |
| 7 | `theBaseReadsItsOwnPast` | 3, 30 | Under the laws before the third pass: inside the base, a sign-in way is ended, and an act sent through it afterwards is still taken, because it was stamped with an older base point. | stands, as the record. Closed by law 7: the base judges an act at its own position | no |
| 7 | `theBaseAtItsOwnPositionDoesNot` | 3, 7, 30 | With the base judging each of its acts at the act's own position, that act is refused. | stands | no |
| 7 | `aRevokedKeyStillSigns` | 7, 32, 58 | **[words corrected]** The base has revoked a key. A voice signed with it, through a door that stamped a base point from before the change, is taken while the lane's fixed path has not moved past the change. | stands. It is what law 58's third assumption is for: a door's base point is at most a set distance behind. An "I am here" closes it in its lane (item 9) | no |
| 7 | `aVoiceNeedsAKeyHeldAtTheJudgingPoint` | 32 | **[new, unread]** Where signatures are on, a voice signed with a key the base does not hold at the point it is judged at is refused. A lane that is not made yet has no signatures on. | restated: "signatures are on" is now read for a lane that may not be made yet (law 55) | no |
| 7 | `captureByATimeStampAhead` | 5, 21 | With the timer on, acts of one owner alone can leave her the only owner. This does not say that a stamp is ahead: the same history with true stamps is a lawful removal of two silent owners. With the stamp said to be ahead it is `aStampAheadCapturesALane`, in item 9. | stands | no |
| 7 | `removalBelowTByARevokedSignInWay` | 21, 30 | **[new, unread]** After the base's owners end a sign-in way by T, two owners of a lane who sign in through it cannot answer a challenge, and the third removes both with honest time stamps. Law 30 says that ending a way ends no ownership by itself. | restated: before, one owner of the base ended the way. It takes T now (law 22). The removal still happens | section L: the ending of a sign-in way |
| 8 | `staleLatestOrNotReplaced` | 39 | With the meaning of "stale" fixed in the code, as before the third pass: a cell holds r1. Bob writes r2 without `:replaces`. Alice writes r3 with `:replaces r1`. If stale means "r1 is no longer the latest", she is refused; if it means "r1 was already replaced", she is taken. | stands, as the record. It is why law 39 now makes "stale" a rule of the part: a test pair runs the same acts with each meaning as a part's own rule | no |
| 8 | `staleLatestOrAllLive` | 39 | The same cell, and Alice names r2, the latest. If stale means "not the latest" she is taken; if a replacing write has to name every row still live, she is refused. | stands, as the record | no |
| 9 | `anIAmHereClosesTheKeyWindow` | 7, 17, 32, 54 | **[new, unread]** The base has revoked a key for good. Once the line has taken an "I am here" stamped after that, in a lane with signatures on, no voice signed with the key is taken any more, whatever place or stamp it carries. | restated: "has taken" is said of the line. By law 54 an "I am here" that would be taken on its merits is not taken when its id is used, and then it closes nothing | no |
| 9 | `theFixedPathIsNotTheSendersChoice` | 7, 17, 21 | **[new, unread]** An owner act, the making of a lane, a voice, a challenge and an "I am here" are taken only on the fixed path, and are judged at the later of their stamp and that path's clock. | stands | no |
| 9 | `anEndSitsWhereWhatItEndsSits` | 7 | **[new, unread]** An act that ends something sits where that thing sits: a close on the fixed path, the end of a permission on its part, an erase by T on the part of the bytes. | stands. Law 17 leaves open where an act that takes T sits, other than the owner act and the close | section L: where an act that takes T sits |
| 9 | `anActAddsOneItemToASlot` | 17 | **[new, unread]** One act adds at most one thing to a slot: one owner state, one row to a cell. | stands | no |
| 9 | `tIsAtLeastOneInEveryOwnerState` | 17 | **[new, unread]** T is at least 1 in every owner state that a lane or the base ever reaches, if it is in the first. | stands. A lane's first owner state is now said by the act that makes it, and is checked like any other | no |
| 9 | `everyOwnerStateMeetsLaw18` | 18 | **[new, unread]** In every owner state that is ever reached, the owners can reach T, and with two or more owners none reaches it alone, if that is so in the first. And no person holds two ownerships in any owner state that is reached, if none does in the first. | restated: the second sentence is new (law 18: owners are counted by person). Before the third pass it was false, which is `onePersonReachesTAlone` | no |
| 9 | `everyOwnerActHasItsOwnState` | 17, 54, 55 | **[new, unread]** Every owner act that is taken, the making of a lane apart, stands on the current owner state and names it as the one it replaces. And no two owner acts that the line takes had the same one. | restated: the act that makes a lane says the first owner state and has none to name (law 55). "The line takes" replaces "would be taken", for law 54 | no |
| 9 | `noJudgeForTheWriterWhoCannotSee` | 7, 36 | **[new, unread]** Take any way of judging that never takes what the judge at the part's clock refuses, and that takes what that judge takes whenever the part's clock is not past the act's own stamp. Its verdict on a writer who cannot see cannot depend only on what she may see. | stands, as a fact. Law 36 no longer asks for such a judge: the point she was judged at is hers to learn | no |
| 9 | `aStampAheadCapturesALane` | 5, 21, 58 | **[new, unread]** With the timer set to 10, one owner removes the other two in less true time than 10. Only her last stamp is ahead; every other stamp is true. | stands. It is what law 58's bound ahead is for | no |
| 9 | `aStampBehindCapturesALane` | 5, 21, 58 | **[new, unread]** No stamp has to be ahead. On a fixed path that has been quiet, she stamps her challenges in the past and removes both at once. | stands. It is what law 58's bound behind is for (your answer 15) | no |
| 9 | `silenceTakesTheSetTime` | 21, 58 | **[new, unread]** If every stamp is within law 58's two distances of the true time, an owner is removed without enough voices only after a challenge against her that is older than the set time less the sum of the two distances, and the line took no answer of hers in between: no "I am here", and no voice of hers. | restated: before, it had one distance, behind, and no stamp ahead. Law 58 bounds both sides. "No answer" now covers a voice, as law 21 has it; before it said only an "I am here" | P16; step 0: law 21 |
| 9 | `aTimerAtTheSumRemovesAtOnce` | 21, 58 | **[new, unread]** Inside both of law 58's bounds, a timer set at the sum of the two distances gives no time at all. Every door's time is within 5 of the true time. One owner sends her challenges through a door that is 5 behind and, at the same true moment, the removal through a door that is 5 ahead. With the timer at 10 the other two are removed at once. | new: the trace of P16 | P16 |
| 10 | `theRecordOnlyGrows` | 1 | **[new, unread]** The record of the acts that a line has judged never loses an act. | new: the record is now the fourth thing the judge reads | no |
| 10 | `anActIdIsUsedOnce` | 54 | **[new, unread]** No two acts in a line's record carry the same id, among the ids that carry their own sender. | new | no |
| 10 | `aRepeatIsAnsweredNotJudged` | 54 | **[new, unread]** An act that arrives under an id the line already holds is not judged and changes nothing. If it is the same act, it is answered with the verdict that was kept. If it is another thing, it gets a word of its own. "The same act" means that what was sent is equal; the door's stamp and the sign-in outcome are not part of what was sent, which is this session's reading of "the digest of what was sent". | new | no |
| 10 | `nobodyElseUsesHerIds` | 54 | **[new, unread]** An act under an id that does not carry its own sender is refused, and it uses up no id: whatever the line held under each id, it still holds. | new | no |
| 10 | `onlyAReactionCarriesACause` | 42 | **[new, unread]** An act that is taken carries a cause exactly when a stored reaction sent it. A person's act, an agent's and a run's carry none. | new | L26 |
| 10 | `aCauseFiresAReactionOnce` | 42, 54 | **[new, unread]** A line takes at most one act of one stored reaction for one cause. A second run that sends it again is answered. | new. A reaction that should send two acts for one cause cannot, as the id is made here | L26 |
| 10 | `aChainOfCausesHasAMaximum` | 44 | **[new, unread]** Whatever the maximum is, an act that the line takes carries a chain of causes no longer than it. And the chain is true to the line: where the line holds the act that fired the reaction, that act was taken, it sat where the stamp says, and its chain was one shorter. | new. The number is not chosen: the sentence holds for every number | L26; section L: the mechanisms for laws 43 and 44 |
| 10 | `aReactionWritesWhereItsCauseSat` | 45 | **[new, unread]** An act of a stored reaction that the line takes sits where the act that fired it sat, or its sender stands on a live release, which it holds. If the act that fired it is in the same lane, the release is from the part that act sat in. If it is in another lane, the release is one of the lane the act lands in, from whatever part: this gate cannot read the other lane, so it cannot ask that the release is from the source. | new. Law 45's own release for a write to another lane is lent from a see on the source and so sits in the source's lane, where no gate that judges this act can read it. The release asked here is a stand-in | L26 |
| 10 | `aReleaseIsAPersonsToAReaction` | 45 | **[new, unread]** A release is sent by a person, goes to a stored reaction, is lent, and is from a part that the release says she sees. An agent sends none, and none goes to an agent. | new | no |
| 10 | `nobodyGivesToHerself` | 24 | **[new, unread]** Nobody gives a permission to herself. A give stands on its own, so a copy she gave herself would outlive the permission she made it from, and the person who gave her that one could no longer end it. The copy is never wider than what it is made from (`noStartExceedsItsSource`); it is its lifetime that would grow. | new. That this is what "nobody raises her own standing" asks is this session's reading. Before the third pass's table the give is taken (a test pair shows the copy outliving its source) | no |
| 10 | `anActThatDoesNothingIsRefused` | 7 | **[new, unread]** An act that starts nothing and ends nothing is refused. So nobody moves a place's clock without standing there. | new. No law says it | L20 |
| 10 | `aClosedLaneKeepsItsOwnersButForSilence` | 20 | **[new, unread]** In a closed lane an owner act is taken only if it is a removal by silence: it removes only owners whose time has run out, and changes nothing else. | new | L23 |
| 10 | `aClosedLaneStillTakes` | 20 | **[new, unread]** After its close, a lane still takes the voices for an erase by T and the erase; and a challenge, a voice for a removal by silence, and the removal. | new. It is the other half of `noVoiceInAClosedLane` | L23 |
| 10 | `aLaneIsBornWithOneOwner` | 55 | **[new, unread]** The one act that a lane with nothing in it takes is its making, and it says one owner. Its sender is that person, or the base holds her as the person at the root of the sender's right to make lanes. | new. The half about an agent rests on law 55, which dropped that a lane an agent makes is a draft | step 0: law 55 |
| 10 | `onlyAPersonAddsHerKey` | 56 | **[new, unread]** An act that is taken and adds a key is sent by the person whose key it is. | new. It is the other half of `anothersKeyIsWritten` | no |
| 10 | `noKeyAfterTheLastIsRevoked` | 56 | **[new, unread]** A person who has ever had a key gets another only by an act signed with a key that the base still holds for her. So once her last key is revoked she gets none, and signing in does not help. | new. This is the stricter reading of "her first key", taken until you answer | P15 |
| 10 | `aPolicyChangeTakesTOrAHand` | 22, 52 | **[new, unread]** An act that is taken and changes a piece of the base's policy (a sign-in way, a cap, a global rule, the longest chain of lends, who may make a lane) carries voices that reach T, or its sender holds a live hand of that piece. | new. It is the other half of `globalRulesChangeBelowT`. Law 22 says this as a rule and law 52 as a default | step 0: law 52; L24 |
| 10 | `aKeyIsRevokedByItsPersonOrByT` | 52, 56 | **[new, unread]** An act that is taken and revokes a key is sent by the person whose key it is, or carries voices that reach T. | new. Law 56 says this as a rule and law 52 as a default | step 0: law 52 |

**Not in the table**, and why, is in [the report of this
change](run-2/mend-core-report.md), section 4: law 57 itself, the clause of
law 58 that no gate can check its assumptions, a lend inside the act that
makes a lane, and a lent voice.
