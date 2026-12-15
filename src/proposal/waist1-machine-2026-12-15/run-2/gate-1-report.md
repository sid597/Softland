# Gate 1 of run 2: a statement and a test pair for every law — report

15 December 2026. Written by the session that carried out
[gate-1.md](gate-1.md). Every line is a session's. Nothing here is decided,
and nothing was proved.

## 1. The result

Done. Every law of `proofs/LAWS.md` (the third pass, `a1bb6a51`; laws 1 to 58
without 10) has a row in section 2.

- **99 new statements**, in `proofs/Machine/Laws.lean`, each with its law's
  words above it and with what it is claimed for. With the 75 of
  `Statements.lean` that makes 174.
- **30 of the 99 are pending**, each with its reason (section 5).
- **3 of the 99 are false of the core as it stands.** They say what their law
  says, the core breaks them, and a test pair runs the history (section 3).
  Whether the law or the core gives way is Sid's.
- **446 checks** in `proofs/Machine/LawsPairs.lean`, all passing. Every
  statement has a history where the guarded act is taken and one where it is
  refused, and for a statement with hypotheses a check that a history meets
  them.
- **The pairs bite.** 124 breaks of the core were built, each in a copy
  outside the repository; for each, a pair of the statement it aims at fails
  (section 7).
- `lake build Machine.Laws Machine.LawsPairs` is green, with no `sorry`,
  `axiom`, `partial`, `opaque` or `native_decide` in the three files.
- No law could not be stated in whole. Laws 8, 15, 31 and 41 are outside a
  judge. Single sentences of 20 laws cannot be stated on this core; section 2
  says for each what the core would need, and section 4 lists them.

The files:

| File | What it holds |
|---|---|
| `proofs/Machine/Laws.lean` | the 99 statements |
| `proofs/Machine/LawsDefs.lean` | what they need and the core lacks (section 8) |
| `proofs/Machine/LawsPairs.lean` | the test pairs |
| `src/proposal/waist1-machine-2026-12-15/statements.md` | a new section at its end, one row for each new statement; no row above it was touched |
| this report | |

Nothing was staged or committed. No other file of the repository was changed.
`LawsPairs.lean` imports `Machine/Pairs.lean` for its fixtures and changes
nothing in it.

## 2. Every law

**Old** are the statements of `Statements.lean`; **new** those of `Laws.lean`.
A sentence that has neither says why: **outside a judge** (it is about a door,
a runner, a worker, a tool or a person, and no verdict reads it); **by
construction** (it is the type of `judge` or of an act, so no statement could
fail); or **cannot be stated**, with what the core would need.

### A. The record

| Law | Sentence | Old | New | Otherwise |
|---|---|---|---|---|
| 1 | A line only grows; an act is never erased; an undo is a new act | `theStateOnlyGrows`, `theRecordOnlyGrows`, `theGateEndsOnlyWhatIsNamed` | `everyJudgedActIsKept`, `theStateIsAFoldOfTheTakenActs` | |
| 1 | What can be erased sits beside the lines | `verdictsIgnoreBytesAndIndexes` | `bytesAreKeptOnlyForATakenUpload`, `erasingOneHoldRemovesNoOther` | |
| 2 | Every act is judged once | `aRepeatIsAnsweredNotJudged`, `anActIdIsUsedOnce`, `aTakenActIsNotTakenAgain` | `aResendChangesNothing` | |
| 2 | … by the state before it | | `theStateIsAFoldOfTheTakenActs` | by construction: `judge` is given that state and nothing later |
| 2 | … and is kept whether taken or refused | | `everyJudgedActIsKept` | |
| 2 | A refused act changes nothing | `refusedChangesNothing` | `theStateIsAFoldOfTheTakenActs` | |
| 3 | Lanes have no order between them | `lanesDoNotReadEachOther` | `aSecondRunGivesTheSameTables` | |
| 3 | A verdict reads only its own lane's past | | | by construction: `judge` is given one line's state |
| 3 | … the base's policy at the point the act is judged at | `theBaseReadsItsOwnPast`, `theBaseAtItsOwnPositionDoesNot` | `aVerdictReadsTheBaseAtItsJudgingPoint` | |
| 3 | … and, for a person who signs or is named on the fixed path, her standing, her keys and any right to make lanes | | `aVerdictReadsOnlyThePersonsItNames` | |
| 4 | A second run gives the same tables | `lanesDoNotReadEachOther`, `aCauseFiresAReactionOnce` | `aSecondRunGivesTheSameTables`, `theStateIsAFoldOfTheTakenActs`, `aResendChangesNothing`, `aRunGivesTheSameValueEveryTime` | |

### B. Judging

| Law | Sentence | Old | New | Otherwise |
|---|---|---|---|---|
| 5 | The door stamps four things: the act id, the time, the rules edition, the base point | | | outside a judge: the machine takes the stamp as given |
| 5 | It stamps only a base point that exists | `captureByATimeStampAhead`, `aStampAheadCapturesALane`, `aStampBehindCapturesALane` (what a wrong stamp does) | `aSecondRunGivesTheSameTables` (asks it as a hypothesis; a pair shows the two runs differ without it), `theBasesRecordIsItsLinesPolicy` (which points exist) | |
| 5 | The maker's `:version` names only the act's list of fields | | | cannot be stated: the core's act has no `:version`. It would need the field; no verdict would read it |
| 6 | An old act keeps its answer when the code changes; every shipped rules edition stays runnable | | `aLaterEditionRunsOldCodeTheSame` (of an interpreter only) | cannot be stated of the judge: it takes one table, and no verdict reads the stamp's rules edition. The core would need a table for each edition, chosen by the act's stamp (and L31) |
| 7 | Each part keeps the newest base point and rules edition it has judged by | `theStateOnlyGrows` | `aTakenActWritesOnlyAtItsOnePlace` | |
| 7 | … and never judges below them: an act is judged at the later of its own stamps and what its part has reached | `theWriterWhoCannotSee`, `noJudgeForTheWriterWhoCannotSee`, `levelZeroNeedsAFixedJudgingPoint`, `levelZeroNeedsAJudgingPointApartFromSee` | `anActIsJudgedAtTheLaterOfItsStampAndItsPlace` | |
| 7 | The fixed path keeps its own | `theFixedPathIsNotTheSendersChoice`, `anEndSitsWhereWhatItEndsSits` | `anActIsJudgedAtTheLaterOfItsStampAndItsPlace`, `aTakenActWritesOnlyAtItsOnePlace` | |
| 7 | Only a taken act moves them | `refusedChangesNothing`, `anActThatDoesNothingIsRefused` | `theStateIsAFoldOfTheTakenActs` | |
| 7 | In the base, an act is judged at its own position | `theBaseAtItsOwnPositionDoesNot`, `aRevokedKeyStillSigns`, `anIAmHereClosesTheKeyWindow` | `theBaseJudgesAnActByItsNewestPolicy` | |
| 8 | Anything from outside that a verdict needs enters as a fact sealed into a line; no verdict reads anything outside a line | `verdictsIgnoreBytesAndIndexes` | | by construction: `judge` is given the table, the base's record, one line's state and the act. How a provider's keys enter is outside a judge |
| 9 | The base's policy reaches every lane, and a lane can lift none of it | `aPolicyChangeTakesTOrAHand` | `anActComesThroughALiveSignInWay`, `aTakenRowMeetsEveryRule`, `aTakenWriteIsWithinTheLimitInForce` | |
| 9 | The policy holds sign-in ways, caps and global rules | | `theBasesRecordIsItsLinesPolicy`, `everyKindSitsWhereTheTableSays` | |
| 9 | … and does not grow with the number of people | | | cannot be stated: a claim about size. The core's `Policy` carries the record of the persons beside the policy; it would need the two apart, each with a size |
| 9 | A global rule judges rows only, and looks only at the act | | `aGlobalRuleLooksOnlyAtTheAct`, `aTakenRowMeetsEveryRule`, `aRuleRefusesOnlyARowOfItsOwnPart` | |
| 54 | An act's id is made from its sender and a value she picks; for a stored reaction from its cause | | `anIdComesFromItsSenderAndItsCause` | |
| 54 | The gate checks the sender's half, so nobody else can use her ids | `nobodyElseUsesHerIds` | | |
| 54 | An id is used once: the same act again is answered, another thing gets a word | `anActIdIsUsedOnce`, `aRepeatIsAnsweredNotJudged` | `aResendChangesNothing` | |
| 54 | The digest of what was sent is kept beside the id | `aRepeatIsAnsweredNotJudged` | `everyJudgedActIsKept` (the record keeps the act whole, which stands for both) | |
| 54 | The id is opaque: it shows no position and no sender | | | cannot be stated: the core keeps the id in two halves so that the gate's check can be written. It would need the id as bytes, and a claim about what bytes tell |
| 54 | A lane's id is made the same way, from its maker | | | cannot be stated: the core's lanes have no id (a `Store` numbers them). It would need one |

### C. Stored code

| Law | Sentence | Old | New | Otherwise |
|---|---|---|---|---|
| 11 | The core holds one small interpreter with a fixed set of operations | | | cannot be stated: the core holds none; its stored rules are a closed list of four forms. `LawsDefs.lean` has an interpreter over any set of operations, and the four statements below are said of every set |
| 11 | Each has a bounded cost in steps and bytes | | `aRunWithinItsBudgetEnds`, `aRunCostsNoMoreThanItsBudget` | |
| 11 | None does I/O | | `aRunGivesTheSameValueEveryTime` | |
| 11 | An edition's operations keep their meaning and cost for good | | `aLaterEditionRunsOldCodeTheSame` | |
| 12 | The interpreter runs lane rules and index folds in the gate, sign-in verifiers at the door, stored reactions in the runner | | the four of law 11, for any use of the interpreter | cannot be stated: that the core's rules and folds are programs of it. The core would need its rules as programs, and what a rule's run over its budget does, which no law says. Verifiers and reactions are outside a judge |
| 13 | A stored rule can only refuse | | `aStoredRuleCanOnlyRefuse` (of the refusers; see section 4, clash 2) | |
| 13 | … and it judges only ordinary writes into its own part | | `aRuleRefusesOnlyARowOfItsOwnPart`, `aTakenRowMeetsEveryRule` | |
| 13 | A rule reads its part only through what the act's sender may see; a rule that looks only at the act runs for every sender | `theWriterWhoCannotSee` | `aRuleReadsItsPartThroughWhatTheSenderMaySee`, `nonInterference` | |
| 13 | No rule reads an index | `verdictsIgnoreBytesAndIndexes` | | |
| 14 | An index fold never refuses a write, and a write never fails because of one | `verdictsIgnoreBytesAndIndexes` | | "never delays", "never waits": outside a judge |
| 14 | A fold that fails marks only its own index stale; folds are per part | | | cannot be stated: the core's fold is a total function over the whole record. It would need a fold that can fail, a stale mark, and an index for each part |
| 15 | The gate makes no calls out; a call out is an intent on a line, performed by a worker outside | | | by construction (`judge` is a function), and outside a judge (the worker) |

### D. Owners — the fixed path

| Law | Sentence | Old | New | Otherwise |
|---|---|---|---|---|
| 16 | Only a person is an owner | | `onlyAPersonIsAnOwner`, `agentsRunsAndReactionsOnlyBorrow` | |
| 16 | She must have signed in first | | `onlyAPersonIsAnOwner` | |
| 16 | The base's first owner, named at deploy, is the one exception | | | by construction: the base's first state is given, not judged |
| 16 | In the base, and in a lane that has opted in, she must have registered a key | | `onlyAPersonIsAnOwner` (for an owner who is added) | not stated for an owner whom a lane keeps when it opts in: section 4, question 4 |
| 17 | Each voice has a weight of at least 1, and each lane a T of at least 1 | `tIsAtLeastOneInEveryOwnerState`, `theFloorOfOneIsNeeded` | `everyWeightIsAtLeastOne` | |
| 17 | Two acts pass only when the voices behind them reach T | `onePersonReachesTAlone`, `aVoiceSurvivesAChangeOfOwners` | `anActThatTakesTPassesInOneWay`, `nonEscalation`, `anOwnerCountsOnce` | |
| 17 | The owner act states the whole change at once | `oneOwnerActPerOwnerState`, `anActAddsOneItemToASlot` | `theOwnerStateSaysWhoOwns`, `anOwnershipIsEndedOnlyByAnOwnerAct`, `aWellMadeStateStaysWellMade` | |
| 17 | It names the owner state it was written against, and is refused if that state has changed | `oneOwnerActPerOwnerState`, `everyOwnerActHasItsOwnState` | | |
| 17 | A challenge or an "I am here" does not change that state | | `onlyAnOwnerActChangesTheOwnerState` | |
| 17 | The close, which closes the lane for good | `aClosedLaneKeepsItsOwnersButForSilence` | `aClosedLaneStaysClosed` | |
| 17 | The fixed path is these two acts, the voices, the making of the lane, the challenge and the "I am here" | `theFixedPathIsNotTheSendersChoice` | `everyKindSitsWhereTheTableSays` | where the other acts that take T sit is section L's; `anEndSitsWhereWhatItEndsSits` (old, pending) |
| 18 | An owner act is judged by the state it leaves: the owners left can reach T; with two or more, none reaches T alone | `everyOwnerStateMeetsLaw18`, `silenceKeepsLaw18`, `aRaceAtFourOwnersOfOne`, `noRaceAtThreeOwnersOfTwo` | `anOwnerActIsJudgedByTheStateItLeaves` | |
| 18 | Whether one owner's voice is needed for every change is the owners' choice; the code holds no rule on it | | `anOwnerActIsJudgedByTheStateItLeaves`, `whoCanBlock`, `theBlockersOfWeightsAreANumber`, `theBlockersOfTheBlockersAreTheWinners`, `vetoesAreKeptByARemoval` | |
| 18 | Owners are counted by person; a person holds one ownership in a lane | `everyOwnerStateMeetsLaw18` | `anOwnerCountsOnce` | |
| 19 | A lane limit applies only to ordinary writes and to the giving of permissions | | `aLimitAppliesOnlyToWritesAndGives` (**false of the core**), `theCodeHoldsNoLifetimeTotal` | |
| 19 | … and a stored rule only to ordinary writes into its own part | | `aRuleRefusesOnlyARowOfItsOwnPart` | |
| 19 | Neither applies to the fixed path, to an act that only takes away, or to the setting of rules, limits and settings | `mustTake`, `theLevelZeroLemma`, `levelZeroNeedsOneLine` | `whatOnlyTakesAwayIsAtLevelZero` | |
| 19 | The making of a lane is judged by the base's policy; nothing else on a fixed path is | | `onlyTheMakingOfALaneIsJudgedByThePolicy` | |
| 19 | "Nothing can refuse" means no limit, stored rule or close: the ceilings, the sign-in check and the signature check still apply | `mustTake` | `anIAmHereIsTakenWhileSheOwns`, `anActOverTheCeilingIsRefused` | |
| 20 | Closing takes T | | `anActThatTakesTPassesInOneWay`, `nonEscalation` | |
| 20 | A closed lane stays readable | | `aClosedLaneStaysReadable` | |
| 20 | … and still takes acts that only take away, with the voices that an erase by T needs | `mustTake`, `aClosedLaneStillTakes`, `noVoiceInAClosedLane` | `whatOnlyTakesAwayIsAtLevelZero` | |
| 20 | Removal by silence still works in it | `aClosedLaneStillTakes` | `aRemovalBySilenceIsTaken` | |
| 20 | Nothing else changes its owners | `aClosedLaneKeepsItsOwnersButForSilence` | `whatAClosedLaneTakes` | |
| 20 | The base never closes | | `theBaseNeverCloses` | |
| 21 | By T, a lane's owners may switch on a silence timer with a set time | | `noSetOfOwnersGainsByAShorterTimer` | "off by default": outside a judge; the making act says the setting (`aPersonWhoHasSignedInMakesALane` takes any) |
| 21 | Any one owner may challenge another; nobody else may | `mustTake` (she can) | `onlyAnOwnerChallengesAnother` | |
| 21 | A challenge against an owner already challenged changes nothing | | `aSecondChallengeChangesNothing` | |
| 21 | Only a taken act of hers on the fixed path stops the clock: an "I am here", which nothing can refuse while she is an owner, or a voice of hers | `silenceTakesTheSetTime` | `herAnswerStopsHerClock`, `nonEscalation` (third part), `anIAmHereIsTakenWhileSheOwns` | |
| 21 | An owner may send an "I am here" whether the timer is on or off; it and a challenge are signed where signatures are on | `anIAmHereClosesTheKeyWindow` | `anIAmHereIsTakenWhileSheOwns`, `everyActOnTheFixedPathIsSigned` | |
| 21 | Once her time has run out, an owner act may remove her, and any other owner whose time has run out, without their voices | `severalAreRemovedInOneAct`, `silenceTakesTheSetTime`, `aTimerAtTheSumRemovesAtOnce` | `aRemovalBySilenceIsTaken`, `removingTwoSetsIsRemovingTheirUnion` | |
| 21 | It needs the lower of T and the weight of those who remain; T becomes that number; it changes nothing else | `silenceIsThePagesRule`, `silenceKeepsLaw18`, `silenceKeepsNoRace` | `aRemovalWithoutTheVoicesRestsOnSilence`, `vetoesAreKeptByARemoval` | |
| 21 | The fixed path's clock only moves forward; a challenge starts at the later of that clock and its own stamp | `theStateOnlyGrows`, `theFixedPathIsNotTheSendersChoice`, `captureByATimeStampAhead`, `aStampAheadCapturesALane`, `aStampBehindCapturesALane` | `aTakenActWritesOnlyAtItsOnePlace`, `anActIsJudgedAtTheLaterOfItsStampAndItsPlace` | |
| 22 | A change to the base's policy takes T, unless by T the owners handed that piece to someone | `aPolicyChangeTakesTOrAHand`, `globalRulesChangeBelowT` | `anActThatTakesTPassesInOneWay`, `nonEscalation` | |
| 23 | Whoever deploys names the base's first owner, with her key | | | outside a judge: the base's first state is given |
| 23 | `:system` owns nothing and holds nothing, and never writes a fact into a part | | `systemOwnsNothingAndWritesNoFact` (**false of the core**) | |
| 52 | The owner act and the close take T, in the code | | `anActThatTakesTPassesInOneWay`, `nonEscalation` | |
| 52 | By default one owner alone writes settings and limits, sets and lifts rules, ends an ordinary permission, gives a permission | | `onlyAnOwnerSetsARuleALimitOrASetting`, `aPermissionIsEndedByOneOfFour`, `anOwnerHoldsEveryPartOfHerLane` | that one owner alone *can* give from her ownership is not stated (section 6) |
| 52 | By default these take T: erasing another's bytes or vault entry, a change to the policy or the handing of a piece, revoking another's key | `aPolicyChangeTakesTOrAHand`, `aKeyIsRevokedByItsPersonOrByT` | `bytesAndAVaultEntryAreErasedByTheirPersonOrByT`, `anActThatTakesTPassesInOneWay` | |
| 52 | A number for each power stays open as data | | | cannot be stated: in the core a power takes one owner or T, as a column of the table. It would need a number for each power in the owner state |
| 53 | Every act that takes T passes in one way | | `anActThatTakesTPassesInOneWay`, `nonEscalation` | |
| 53 | A voice is an act of its own, by one owner; it lands before the act and says what she agrees to | | `aVoiceIsItsOwnersOwnAct`, `anActThatTakesTPassesInOneWay` | |
| 53 | The act lands after, and is taken only if the live voices that name it reach T, or the lower number for a removal by silence | | `anActThatTakesTPassesInOneWay`, `nonEscalation` | |
| 53 | A voice is signed wherever signatures are on | `aVoiceNeedsAKeyHeldAtTheJudgingPoint` | `everyActOnTheFixedPathIsSigned` | |
| 53 | A voice is kept with the owner state it was given under, apart from what it agrees to | | `aVoiceIsItsOwnersOwnAct`, `anActThatTakesTPassesInOneWay` | |
| 53 | Three defaults: dead once its owner state is replaced; its owner can take it back; it cannot be lent | `aVoiceSurvivesAChangeOfOwners` (before the third pass) | `anActThatTakesTPassesInOneWay`, `onlyItsOwnerTakesAVoiceBack`, `aVoiceIsItsOwnersOwnAct` | "may become settings of the owner state": cannot be stated; they are fields of the table, and would have to be in the owner state |
| 55 | Who may make a lane is the base's policy, as data; by default any person who has signed in; the owners can narrow it to persons who hold a right | | `whoMayMakeALaneIsThePolicys`, `aPersonWhoHasSignedInMakesALane`, `onlyTheMakingOfALaneIsJudgedByThePolicy` | |
| 55 | A lane is born with one owner: the person who made it, or the person whose agent made it | `aLaneIsBornWithOneOwner` | | |
| 55 | Its id is made from its maker, so nobody else can make it first | | `aLaneIsMadeOnce` (made once, and not taken over) | the id: cannot be stated, as for law 54 |
| 55 | The making act may also lend to the agent that asked, and say the lane's settings | | `aPersonWhoHasSignedInMakesALane` (the settings) | the lend: cannot be stated. The core's making act lends nothing: a lend sits on a part and the making act on the fixed path (L27) |
| 55 | No count of lanes per person is part of a verdict; the door paces the making of lanes | | `aVerdictReadsOnlyThePersonsItNames` | outside a judge (the door) |

### E. Permissions

| Law | Sentence | Old | New | Otherwise |
|---|---|---|---|---|
| 24 | A permission comes only from someone who holds it | `noStartExceedsItsSource` | `passingARightToAPersonNeedsTheRightToGive`, `aWriteNeedsTheRightToWrite` | |
| 24 | Nobody raises her own standing | `nobodyGivesToHerself`, `noStartExceedsItsSource` | | |
| 24 | Passing a right to another person needs the right to give it | | `passingARightToAPersonNeedsTheRightToGive` | |
| 24 | Lending what one holds to one's own agent or run comes with holding it | | | cannot be stated: no record says whose an agent is, and the core lets a holder lend to any agent, run or stored reaction. It would need that record |
| 25 | What is lent only narrows, is capped by what its lenders hold now, and falls when a lender ends | `noStartExceedsItsSource`, `anEndUnseatsExactlyWhatHangsOnIt`, `onlyWhatHangsFalls` | `whoMaySee` | |
| 25 | Agents, runs and stored reactions only borrow | | `agentsRunsAndReactionsOnlyBorrow` | |
| 25 | What a borrower passes on is lent from her borrow | `noGiveUnderALend` | | |
| 25 | Nothing lent can end what it was lent from | `nothingLentEndsItsSource` | | |
| 26 | A give stands on its own unless it was lent; the gate never ends it because its giver ended | `whatAnOwnerGaveStands`, `onlyWhatHangsFalls`, `theGateEndsOnlyWhatIsNamed` | | |
| 26 | Every permission has its own id, and keeps the name of who gave it and the id it was given from | `anIdStartsOnce`, `soundIsKept` | `passingARightToAPersonNeedsTheRightToGive`, `aWriteNeedsTheRightToWrite` (the id it comes from) | "the name of who gave it": the core keeps no such field; the giver is the holder of the id it came from |
| 26 | Ended is ended: giving again is a new permission | `endedIsEnded`, `theCleanEnd`, `anIdStartsOnce` | | |
| 27 | Removing an owner ends her ownership only: what she lent falls, what she gave stands, any other permission she holds stays | `anEndUnseatsExactlyWhatHangsOnIt`, `whatAnOwnerGaveStands`, `onlyWhatHangsFalls`, `theGateEndsOnlyWhatIsNamed` | | |
| 28 | An owner sees, writes and can give on every part of her lane, and sees every permission in it | | `anOwnerHoldsEveryPartOfHerLane` | |
| 28 | A permission can be ended by its holder, by its giver while the permission she gave it from still stands, by a lender above it, and by any one owner | `nothingLentEndsItsSource`, `mustTake` (each can) | `aPermissionIsEndedByOneOfFour` (nobody else) | |
| 28 | The same four can see it | | `aPermissionIsSeenByTheSameFour`, `whoMayEndAPermissionMaySeeIt` | |
| 28 | An ownership is ended only by an owner act | | `anOwnershipIsEndedOnlyByAnOwnerAct` | |
| 29 | See and write are separate rights, per part | `theWriterWhoCannotSee`, `levelZeroNeedsAJudgingPointApartFromSee` | `aPermissionIsOnOnePartAndGivesWhatItSays`, `whoMaySee`, `aWriteNeedsTheRightToWrite`, `aWriteThatNamesNoRowIsTaken` | |

### F. Identity

| Law | Sentence | Old | New | Otherwise |
|---|---|---|---|---|
| 30 | A sign-in way is stored code in the base, run at the door | | | outside a judge: the machine takes the outcome |
| 30 | It establishes who you are as of the point the act is judged at | `theBaseReadsItsOwnPast`, `theBaseAtItsOwnPositionDoesNot` | `anActComesThroughALiveSignInWay`, `aVerdictReadsTheBaseAtItsJudgingPoint` | |
| 30 | Revoking it stops sign-ins through it from that point on | | `anActComesThroughALiveSignInWay`, `theBasesRecordIsItsLinesPolicy`, `theBaseJudgesAnActByItsNewestPolicy` | |
| 30 | It ends no ownership and no permission by itself | `theGateEndsOnlyWhatIsNamed`, `removalBelowTByARevokedSignInWay` (what follows) | | |
| 31 | A provider's token or an email never enters a line; only the outcome does | | | by construction: the act's sender holds a party, a verifier, a base point and a key. Otherwise outside a judge |
| 32 | A key signature is required for every act on the fixed path, in the base and in lanes that opt in, which takes T | `aVoiceNeedsAKeyHeldAtTheJudgingPoint`, `anIAmHereClosesTheKeyWindow` | `everyActOnTheFixedPathIsSigned`, `anActThatTakesTPassesInOneWay` (opting in is an owner act) | |
| 32 | Every other act is unsigned | | `anActOnAPartOrThePolicyIsUnsigned` | clashes with law 56: section 4, clash 1 |
| 32 | The gate checks a signature against the key the base holds at the point the act is judged at, never on a door's word | | `everyActOnTheFixedPathIsSigned`, `aVerdictReadsOnlyThePersonsItNames`, `aVerdictReadsTheBaseAtItsJudgingPoint` | |
| 32 | A key revoked in the base stops working in every lane | `aRevokedKeyStillSigns`, `anIAmHereClosesTheKeyWindow` | `aRevokedKeyStopsWorkingWithinTheDoorsLag`, `theBasesRecordIsItsLinesPolicy` | |
| 33 | Keys belong to a person | `onlyAPersonAddsHerKey` | `nonEscalation` (second part) | |
| 33 | Weight belongs to the owner; several keys are one voice | | `severalKeysAreOneVoice`, `anOwnerCountsOnce` | |
| 56 | The policy and each person's keys are kinds of their own and not parts, so law 28 does not reach them | `anothersKeyIsWritten`, `globalRulesChangeBelowT` (before the third pass) | `noRightReachesThePolicyOrAPersonsRecord`, `everyKindSitsWhereTheTableSays` | |
| 56 | Only a person adds a key for herself | `onlyAPersonAddsHerKey` | `nonEscalation` (second part) | |
| 56 | What more that takes is a rule of the base, as data | | | cannot be stated: the rule is a field of the table. It would need stored rules of the base |
| 56 | The code's default: her first key by signing in, any further key signed by a key she already has | `noKeyAfterTheLastIsRevoked` | | |
| 56 | A key is revoked by its person, or by the base's owners by T | `aKeyIsRevokedByItsPersonOrByT` | `anActThatTakesTPassesInOneWay` | |

### G. Parts and reading

| Law | Sentence | Old | New | Otherwise |
|---|---|---|---|---|
| 34 | A fact sits at `[lane part entity key]` | | `everyKindSitsWhereTheTableSays` | |
| 34 | The lane is the one order, and a part is the unit of audience | | `aPartIsServedWholeToThoseWhoMaySeeIt`, `whoMaySee` | the one order: by construction, a line is a list |
| 35 | A part is read whole; whoever may see it reads all it ever said | | `aPartIsServedWholeToThoseWhoMaySeeIt` | |
| 35 | Readers with the same clearance see the same thing | | `readersWithTheSameClearanceSeeTheSame` | |
| 36 | Every lane-wide number is per part or hidden: stamps, base points, counts, limits, refusal receipts | `theWriterWhoCannotSee`, `herReceiptTellsThePartsClock`, `noJudgeForTheWriterWhoCannotSee` | `nonInterference`, `anActIsJudgedAtTheLaterOfItsStampAndItsPlace`, `aTakenActWritesOnlyAtItsOnePlace`, `theCodeHoldsNoLifetimeTotal`, `aReceiptIsReadByItsSenderAndTheOwners` | "reverse indexes": cannot be stated; the core's index is one value over the whole record. It would need an index for each part |
| 36 | Every control that a verdict reads is in the owner state or belongs to one part | | `aRuleRefusesOnlyARowOfItsOwnPart`, `theCodeHoldsNoLifetimeTotal`, `everyKindSitsWhereTheTableSays` | the base's policy is neither (L22) |
| 36 | What judges a writer is hers to learn: its limits, its rules that look only at the act, the point she was judged at | `herReceiptTellsThePartsClock` | `whatJudgesAWriterIsHersToLearn`, `herReceiptCarriesThePointSheWasJudgedAt` | |
| 37 | The store serves a part only to those who may see it | | `aPartIsServedWholeToThoseWhoMaySeeIt` | |
| 37 | … at every hop of a read through layers | | `aReadThroughLayersServesOnlyWhatSheMaySee` | |
| 37 | … and at any past point; a read of a past point needs see now | | `aReadOfAPastPointNeedsSeeNow` | |
| 37 | Layers are put together at read | | `theLayersOfARead` | |
| 37 | A verdict never reads through them | | | by construction: `judge` is given one lane and no layers |
| 37 | A holder can still retell what she read | | | outside a judge |
| 38 | A fact row has three states: value, hide, inherit | | `aRowHasThreeStates`, `theLayersOfARead` | |
| 39 | `:replaces` is optional, names one row of its cell and needs see | | `replacesNamesARowOfItsCellAndNeedsSee`, `aWriteThatNamesNoRowIsTaken` | |
| 39 | Whether a write with it is refused as stale is a rule of its part, as data | `staleLatestOrNotReplaced`, `staleLatestOrAllLive` | `aTakenRowMeetsEveryRule` | |
| 39 | The default: refused unless the row it names is the latest of its cell | | `aStaleWriteIsRefusedByDefault` | |
| 39 | Once taken it supersedes every earlier row of that cell | | `withoutReplacesBothWritesAreKept` (third part; L29) | |
| 39 | The code holds this default only until stored rules run | | | cannot be stated: it is about a later edition of the code |
| 39 | Without `:replaces`, both writes are kept and the conflict is raised, to the part's readers only | | `aWriteThatNamesNoRowIsTaken`, `withoutReplacesBothWritesAreKept`, `aPartIsServedWholeToThoseWhoMaySeeIt` | "raised" as a signal: outside a judge |
| 39 | Which one shows as newest is worked out at read, as a default that can change | | | cannot be stated: the core has no "newest" and no such default as data. It would need both |
| 39 | `:based-on` is kept on every act, points inside the part, and a read can give it back | | `everyJudgedActIsKept`, `aTakenActWritesOnlyAtItsOnePlace`, `aPartIsServedWholeToThoseWhoMaySeeIt` | "points inside the part" is what the writer means; the code does not check it |
| 39 | The code does not check it | | `theCodeDoesNotCheckBasedOn` | |
| 39 | A part's rule may read it | | | cannot be stated: none of the core's four forms of rule reads `:based-on`. It would need rules as programs |
| 40 | A refused act is read by its sender and the lane's owners and by nobody else | | `aReceiptIsReadByItsSenderAndTheOwners` | |
| 40 | Her receipt shows no hidden count | | `nonInterference` | by construction: a receipt holds the act, the verdict, the point and the root person |
| 40 | She can raise it | | | outside a judge |
| 57 | An act has one place: one part of its lane, or the fixed path | `anEndSitsWhereWhatItEndsSits`, `theFixedPathIsNotTheSendersChoice` | `aTakenActWritesOnlyAtItsOnePlace`, `everyKindSitsWhereTheTableSays` | by construction: an act has one `place`. The base's two other places are L22's |

### H. Reactions

| Law | Sentence | Old | New | Otherwise |
|---|---|---|---|---|
| 41 | Reactions run outside, as any party with a lent permission, and inside, where the core runs a stored reaction when an act lands | | `agentsRunsAndReactionsOnlyBorrow` | outside a judge: when a reaction runs, and what runs it |
| 42 | A stored reaction is a party that someone installed and lent to, and it falls with its lender | `onlyWhatHangsFalls`, `anEndUnseatsExactlyWhatHangsOnIt` | `agentsRunsAndReactionsOnlyBorrow` | "installed": cannot be stated; in the core a reaction is a name with no code and no act that installs it. It would need the reaction as an item of the line |
| 42 | The core stamps the cause on each act it sends | `onlyAReactionCarriesACause`, `aChainOfCausesHasAMaximum` (the gate's check of it) | | outside a judge (the runner) |
| 42 | The act's id comes from that cause, so a second run does not fire it twice | `aCauseFiresAReactionOnce`, `aTakenActIsNotTakenAgain` | `anIdComesFromItsSenderAndItsCause`, `aResendChangesNothing` | |
| 42 | A person's own acts carry no cause part | `onlyAReactionCarriesACause` | `aPersonIsNeverHeldBack` | |
| 43 | One count applies to every party; what a person's agents, runs and stored reactions do counts against her, per part | `levelZeroNeedsLimitsThatCountActs` | `oneCountAppliesToEveryParty` (**false of the core**) | |
| 43 | … and she answers for it | | `everyJudgedActIsKept` (the record keeps the root person), `aReceiptIsReadByItsSenderAndTheOwners`, `aHoldIsMadeOnlyByUploading` | |
| 44 | A chain of causes has a maximum length | `aChainOfCausesHasAMaximum` | | |
| 44 | No shared pool exists that one party can drain for the others | | `oneCountAppliesToEveryParty` (**false of the core**: a borrower drains her lender's count), `theCodeHoldsNoLifetimeTotal` | |
| 44 | A chain of lends has a maximum length: its number is data in the base's policy, under a ceiling in the code | | `aChainOfLendsHasAMaximum` | |
| 45 | Stored code run by the core writes only into the part it read | `aReactionWritesWhereItsCauseSat` | | |
| 45 | Writing to another part, another lane or the network needs a release from a person who may see the source | `aReactionWritesWhereItsCauseSat`, `aReleaseIsAPersonsToAReaction` | | another lane: P17. The network: outside a judge |
| 45 | The release is lent, and ends when the see it was lent from ends | `aReleaseIsAPersonsToAReaction`, `onlyWhatHangsFalls` | `agentsRunsAndReactionsOnlyBorrow` | |
| 45 | A person is never held back by this | | `aPersonIsNeverHeldBack` | |

### I. Beside the lines

| Law | Sentence | Old | New | Otherwise |
|---|---|---|---|---|
| 46 | A writer may put bytes beside the line and write only their digest into the line | | `aHoldIsMadeOnlyByUploading` | |
| 46 | Reading the bytes needs see on the fact that names them | | `readingBytesNeedsSee` | |
| 46 | A hold is per part and is made only by uploading: naming a digest gives nothing | | `aHoldIsMadeOnlyByUploading`, `bytesAreKeptOnlyForATakenUpload`, `everyKindSitsWhereTheTableSays` | |
| 46 | The digest is salted, so that once the bytes are gone it cannot confirm a guess | | | cannot be stated: the core's digest is a number. It would need the digest as a function, and a claim about what it tells |
| 46 | No verdict reads the bytes | `verdictsIgnoreBytesAndIndexes` | | |
| 46 | Bytes uploaded for a refused act start no hold | `refusedChangesNothing` | `bytesAreKeptOnlyForATakenUpload` | "the door may keep them for a set time": outside a judge |
| 47 | The writer can erase her own bytes, and the lane's owners can erase anyone's by T | `mustTake`, `noVoiceInAClosedLane`, `aClosedLaneStillTakes` | `bytesAndAVaultEntryAreErasedByTheirPersonOrByT`, `anActThatTakesTPassesInOneWay` | |
| 47 | The writer of bytes that an agent or a run uploaded is the person at the root of its lend | | `aHoldIsMadeOnlyByUploading` | |
| 47 | The digest stays | `theStateOnlyGrows` | `theStateIsAFoldOfTheTakenActs` | |
| 47 | Erasing one hold never removes another, in another part or in another lane | `lanesDoNotReadEachOther` | `erasingOneHoldRemovesNoOther` | bytes that two holds share: cannot be stated; the core keeps bytes for each hold, so nothing is shared. It would need a byte store keyed by digest |
| 48 | Two stores can erase: this one and the email vault; nothing else can | `theStateOnlyGrows`, `theRecordOnlyGrows` | `erasingOneHoldRemovesNoOther` | the vault's content is outside a judge: the core's vault entry holds nothing and stands for "she has signed in" |
| 48 | A person erases her own entry in the vault, and the base's owners can erase another's by T | | `bytesAndAVaultEntryAreErasedByTheirPersonOrByT`, `anActThatTakesTPassesInOneWay` | |

### J. Limits

| Law | Sentence | Old | New | Otherwise |
|---|---|---|---|---|
| 49 | The code holds ceilings on one act | | `anActOverTheCeilingIsRefused` | |
| 49 | … and one turn | | | cannot be stated: the core has no turn. It would need acts judged together, and what a refusal costs (L21) |
| 49 | The door turns a flood away before the depot, and what it turns away is not an act | | | outside a judge |
| 50 | Any one owner sets the lane's limits, under a cap from the base's policy | | `onlyAnOwnerSetsARuleALimitOrASetting` | |
| 50 | The limit in force is the lower of the lane's limit and the base's cap at the point the act is judged at | `levelZeroNeedsLimitsThatCountActs` | `aTakenWriteIsWithinTheLimitInForce`, `theCodeHoldsNoLifetimeTotal` | |
| 50 | A setting above the cap is kept and not refused | | `aSettingAboveTheCapIsKept` | |
| 51 | The code holds no lifetime total for a lane | | `theCodeHoldsNoLifetimeTotal` | |
| 58 | The laws assume four things of a door | `silenceTakesTheSetTime`, `aTimerAtTheSumRemovesAtOnce`, `aStampAheadCapturesALane`, `aStampBehindCapturesALane`, `aRevokedKeyStillSigns` | `aRevokedKeyStopsWorkingWithinTheDoorsLag`, `aSecondRunGivesTheSameTables` | they are hypotheses of these statements. "Only a door appends" and the door's pacing are outside a judge; the gate's half of the fourth is `mustTake` and `anIAmHereIsTakenWhileSheOwns` |
| 58 | … and no gate can check them | | | cannot be stated: a claim about every possible gate (the mend's report, section 4; step 0) |

## 3. Three statements that the core breaks

Each says what its law says. The pair marked **the break** in
`LawsPairs.lean` runs the history. I settled none of them.

1. **`oneCountAppliesToEveryParty`** (laws 43, 44). The judge counts a thing to
   the root of the right it was written under, and holds an act against the
   count of its sender's own root. For a person who writes on a right of her
   own these are the same person. They differ in two cases.
   - A person who borrows. A lends D write on part 5, with a limit of 2 there.
     D writes four rows: all taken. The record counts them to D; the judge
     counts them to A, and holds D against her own count, which stays 0. A's
     own row is then refused by the limit. So D is never limited, and she
     uses up A's count: the "shared pool that one party can drain for the
     others" of law 44.
   - An agent that stands on rights from two lenders: it is held against the
     first and counted to the second.
2. **`systemOwnsNothingAndWritesNoFact`** (law 23). A holder lends a right to
   `:system`, as to any agent: taken. An act sent under `:system`, which
   signs in through no way, then writes a row on it: taken.
3. **`aLimitAppliesOnlyToWritesAndGives`** (law 19). A voice takes the level of
   the act it names. With the base's cap at 0, a voice that names a give is
   refused in a limit's name, on the fixed path. The mend's report names the
   seam (section 5, O).

## 4. What goes to Sid

### Two laws that clash

1. **Laws 32 and 56.** Law 32: a signature is required on the fixed path, and
   "every other act is unsigned". Law 56: a further key is "signed by a key
   she already has", and that act sits in her own record, not on the fixed
   path (L22). `anActOnAPartOrThePolicyIsUnsigned` is said of a part and of
   the policy only.
2. **Laws 13 and 39.** Law 13: "a stored rule can only refuse". Law 39: what
   "stale" means is a rule of the part, and the code holds a default. A part
   that stores its own rule on a stale write replaces the default, so storing
   a rule can let a write through that was refused before (a pair runs it).
   `aStoredRuleCanOnlyRefuse` is therefore said of the refusers, and not of a
   part's line. L29 is beside this, and does not settle it.

Known before, and already on the list: laws 36 and 56 (L22), laws 55 and 57
(L27), laws 22 and 56 against law 52 (step 0).

### Questions that the laws do not answer

Each was found by running the core. The pair is in `LawsPairs.lean`, marked
"Not a statement", where one is named.

3. **Whose count** (law 43). See section 3, 1. The law says "counts against
   her, the person at the root of the lend". It does not say whose count a
   person's own write on a *borrowed* right goes to: hers, or her lender's.
4. **A lane that opts in to signatures and keeps an owner with no key**
   (law 16). The owner act is taken. That owner can then send no voice and no
   "I am here" there. The law's sentence can be read to ask a key of every
   owner the lane keeps. (Pair.)
5. **The ids of things are plain numbers.** An act can name the id of a thing
   in a part its sender may not see, as something it stands on, ends or
   replaces. Its verdict then tells her whether that id is started there.
   `nonInterference` asks that her act "names nothing that is hidden from
   her". (Pair.)
6. **A person's act that carries a cause** is refused in two names: `Backed`'s
   where the cause is true to the record, the code's where it is not. So it
   tells her whether an act she names was taken, and where. `nonInterference`
   asks that her act carries no cause. A mend, not mine to make: check "only
   a stored reaction carries a cause" before the cause is held against the
   record. (Pair.)
7. **What else a verdict on her act depends on, and whether she may learn
   it.** `nonInterference` keeps more the same than she may see: every
   permission, every rule, limit and setting, and the whole fixed path. The
   judge reads for her act the chain of lends above her permission (its
   length), the lane's "open", and the owner state. No law says who may read
   the fixed path, or what a borrower may learn of the chain above her.
8. **A hand of the policy given to an agent** is taken, and the agent then
   changes that piece alone. Law 25 says that agents only borrow; L24 says
   that a hand is a permission. (Found by a probe; no pair.)
9. **Ending** (law 11). "Bounded cost" does not make a run end if an
   operation may cost nothing. `aRunWithinItsBudgetEnds` asks that every
   operation costs at least one step. And no law says what a rule's run over
   its budget does: refuse the act, or let it pass.
10. **A read through layers** (law 37). At a layer the reader may not see: does
    the read stop, or skip it? `aReadThroughLayersServesOnlyWhatSheMaySee`
    holds for both.
11. **A receipt of an agent's act** goes to the person at the root of its lend
    (law 40 says "its sender"). It is the first session's choice, kept, and
    wider than the law's word.

### Sentences that cannot be stated on this core

From section 2, with what the core would need: law 5 (`:version`); law 6 (a
table for each edition); law 9 ("does not grow"); laws 11 and 12 (an
interpreter in the core, with rules as its programs); law 14 (a fold that can
fail; an index for each part); law 24 (whose an agent is); law 26 (the
giver's name); law 36 (reverse indexes); law 39 (three sentences); law 42
("installed"); law 46 (the salted digest); law 47 (bytes that two holds
share); law 49 (one turn); law 52 (a number for each power); law 53 (defaults
as settings); law 54 (an opaque id, a lane's id); law 55 (a lend in the
making act); law 56 (the rule on adding a key as data); law 58 ("no gate can
check them").

## 5. Pending

The brief's rule: a statement is pending only if it rests on something that
section L of `LAWS.md` lists as open, that the last section of `PASS-3.md`
asks, or on a law that step 0 failed. I marked a statement only where the
open matter bears on what the statement says, as the mend did, and not every
statement of a law that step 0 failed. For the five laws that failed:

- law 21 says less (which acts answer a challenge): none of mine rests on it;
- law 52 says more (the defaults): five statements;
- law 55 says less (an agent's lane as a draft): one;
- law 57 says more ("or the fixed path"): two;
- law 58 says more ("no gate can check them"): none.

`PASS-3.md` grew while this was written (P17, P18, L27 to L32). **P18**, "what
an act stands on", is behind 11 statements: every one whose sentence says
"stands on", or names what an act names. Three more only count or exclude
what an act stands on (`anOwnerActIsJudgedByTheStateItLeaves`,
`aRemovalBySilenceIsTaken`, `theCodeDoesNotCheckBasedOn`) and are not marked.
**L32** (a challenge is against a person in the core, not against one
ownership) is marked on two; the other statements on silence read a challenge
the same way.

| Statement | Rests on |
|---|---|
| `aTakenActWritesOnlyAtItsOnePlace` | step 0: law 57; L27 |
| `anActIsJudgedAtTheLaterOfItsStampAndItsPlace` | L22 |
| `aResendChangesNothing` | L25 |
| `aTakenWriteIsWithinTheLimitInForce` | section L: finer counts, and what a limit may count |
| `anIdComesFromItsSenderAndItsCause` | L26; L30 |
| `anActThatTakesTPassesInOneWay` | step 0: law 52; L24; section L: the three defaults of law 53; P18 |
| `aVoiceIsItsOwnersOwnAct` | section L: the three defaults of law 53; P18 |
| `onlyItsOwnerTakesAVoiceBack` | section L: the three defaults of law 53 |
| `anOwnerActIsJudgedByTheStateItLeaves` | section L: whether starting an ownership needs the new owner's own voice |
| `whatOnlyTakesAwayIsAtLevelZero` | L24; L28 |
| `whatAClosedLaneTakes` | L23 |
| `aRemovalBySilenceIsTaken` | L23 |
| `onlyAnOwnerChallengesAnother` | L32; P18 |
| `aSecondChallengeChangesNothing` | L32 |
| `anIAmHereIsTakenWhileSheOwns` | P18 |
| `whoMayMakeALaneIsThePolicys` | step 0: law 55; L28 |
| `aPermissionIsEndedByOneOfFour` | step 0: law 52; P18 |
| `aWriteNeedsTheRightToWrite` | P18 |
| `onlyAnOwnerSetsARuleALimitOrASetting` | step 0: law 52; P18 |
| `anActOnAPartOrThePolicyIsUnsigned` | L22 |
| `everyKindSitsWhereTheTableSays` | L22; step 0: law 57; L27; L28 |
| `aWriteThatNamesNoRowIsTaken` | P18 |
| `withoutReplacesBothWritesAreKept` | L29 |
| `oneCountAppliesToEveryParty` | section L: finer counts; the mechanisms for laws 43 and 44 |
| `aChainOfLendsHasAMaximum` | section L: the mechanisms for laws 43 and 44 |
| `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` | step 0: law 52 |
| `anActOverTheCeilingIsRefused` | P18 |
| `theCodeHoldsNoLifetimeTotal` | section L: finer counts, and what a limit may count |
| `nonEscalation` | step 0: law 52; L24; section L: the three defaults of law 53; P18 |
| `nonInterference` | P18; section L: finer counts |

## 6. The two that were asked for by name, and what the statements lean on

**`nonEscalation`** is one statement in three parts, said of every history of
every line that begins well, and of every sender: an agent, a run and a
stored reaction are senders like any other, so whatever a set of owners lends
to is covered. (1) An act that takes T is taken only on voices that their
owners sent themselves, and those owners win, or the act is a removal by
silence and they reach the lower number. (2) Nobody adds a key for another
person. (3) Once an owner's time has run out, no act that she did not send
herself changes that. What "takes T" and "a removal by silence" mean is said
in `LawsDefs.lean` in the statement's own words, not with the core's
functions.

**`nonInterference`** is one statement. Its six parts are the obligations
that the laws carry, each a statement of its own, listed above it in
`Laws.lean`. The blanket form is false, and the one thing let through is
named in it: the clock of a part she writes to and may not see. Her answer is
the same where the later of her own stamp and the clock of her act's own
place is the same. That is said with law 7's words and not with the core's
`judgingPoint`, so a core that judged her by the clock of another part would
break it (a break of that kind was built, and a pair fails). Law 13 is in it
as answer 13 left it. It says what the content of a part she may not see
cannot do. It does not say that her verdict depends only on what she may see
(section 4, question 7).

**What every statement leans on.** A statement reads a state through the
core's own readers: `stands`, `ownerState`, `find`, `actRoot`, `countFor`,
`timedOut` and the like. If such a reader were wrong, a statement that uses it
could hold while its law is broken. Working out what each break of section 7
does, before any was run, showed this for twelve statements, which were said
through `maySee`, `rulesOf`, `viewOf`, `limitInForce`, `lawfulState`,
`bySilence` or `judgingPoint`. They were restated, or a statement about the
reader itself was added:

- added: `anActIsJudgedAtTheLaterOfItsStampAndItsPlace`, `whoMaySee`,
  `aPermissionIsOnOnePartAndGivesWhatItSays`, `aPermissionIsSeenByTheSameFour`,
  `theBasesRecordIsItsLinesPolicy`, `aWriteThatNamesNoRowIsTaken`;
- restated in their own words: `nonInterference`, `nonEscalation`,
  `anActThatTakesTPassesInOneWay`, `whatAClosedLaneTakes`,
  `aRemovalBySilenceIsTaken`, `aRemovalWithoutTheVoicesRestsOnSilence`,
  `anOwnerActIsJudgedByTheStateItLeaves`, `aTakenRowMeetsEveryRule`,
  `aRuleRefusesOnlyARowOfItsOwnPart`, `aStaleWriteIsRefusedByDefault`,
  `aTakenWriteIsWithinTheLimitInForce`, `theCodeHoldsNoLifetimeTotal`.

What still leans: the count is the judge's own (`countFor`) in
`aTakenWriteIsWithinTheLimitInForce` and `theCodeHoldsNoLifetimeTotal`, which
say so; `oneCountAppliesToEveryParty` is the one that does not, and it is
false. And `stands`, `ownerState`, `timedOut` and `actRoot` are used as they
are; the old statements on live chains and on silence
(`silenceTakesTheSetTime`) are what holds them.

**What the statements do not say.** Three sentences that say "is taken" are
said as `mustTake` is, of an act that is live and backed:
`anOwnerActIsJudgedByTheStateItLeaves`, `aRemovalBySilenceIsTaken`, and
`mustTake` itself. They say what the refusers may not do. They do not say
that `Backed` backs an owner act on voices that reach T, a removal by silence
on the lower number, a close, or a give from an ownership by one owner alone.
Three statements spell the act out and do say it:
`anIAmHereIsTakenWhileSheOwns`, `aPersonWhoHasSignedInMakesALane` and
`aWriteThatNamesNoRowIsTaken`. A statement of that kind for the owner act and
for the removal by silence is the next thing I would write. It is not here.

`aLaterEditionRunsOldCodeTheSame` holds of any interpreter that reads an
operation only through its meaning and its cost, so nothing in the
interpreter can break it. It says what law 6 asks of an edition, not that the
judge keeps old editions.

## 7. How it was checked

Nothing here is a proof.

**The pairs.** 446 `#guard` lines. A comment `-- name` opens the checks of
each statement. For a statement with hypotheses, one check shows a history
that meets them.

**Searches for a case against a statement.** A checker outside the
repository, built from the same Lean files, with a hand-written mirror of each
statement:

| Search | Size | Against it |
|---|---|---|
| lines after each step of about 75 test histories, each with every act of a pool drawn from them | 1,422,630 pairs of a line and an act | none, for the 66 statements that have a mirror there. The three that are false: 4,045 breaks, which shows that the search finds a break |
| `aWriteThatNamesNoRowIsTaken`, in the same search | what it asks was met 44,970 times | none |
| two histories that are alike for a person (`nonInterference`) | 20,074 pairs of lines, 12,492 with hidden writes, 9,555 with clocks that differ; 7,647,525 acts compared | none |
| orders of a base and two lanes (`aSecondRunGivesTheSameTables`) | 6,240, of which 3,568 with every base point there | none |
| weights and sets of owners (the dual game and silence) | 11,232 | none |
| the refusers with one more rule, the interpreter, a rule on a row, live rows, layers, bytes, reads | 141,312 cases of the refusers, and the others in full over small ranges | none |
| the making of a lane | 2,916, of which 936 meet what is asked | none |

Of the 99: 66 have a mirror in the first search and 23 in the others. The
three that are false are the control. The other 7 have no search: six of them
were proved in a scratch copy (below), and `theBasesRecordIsItsLinesPolicy`
was tested by its pairs, with one of its three parts proved.

The search for `nonInterference` was run with its last hypothesis said through
`judgingPoint`. It is now said with law 7's words. The two are the same on the
core (`anActIsJudgedAtTheLaterOfItsStampAndItsPlace`), and the search was not
run again. The mirrors were written by hand from the statements; nothing
checks a mirror against its statement.

**Scratch proofs.** Seven statements that say again what a function of the
core computes were proved in a scratch copy, to see that they are true:
`anActIsJudgedAtTheLaterOfItsStampAndItsPlace`, `whoMaySee`,
`aPermissionIsOnOnePartAndGivesWhatItSays`, `aPermissionIsSeenByTheSameFour`,
`aRowHasThreeStates`, `noRightReachesThePolicyOrAPersonsRecord`,
`readersWithTheSameClearanceSeeTheSame`; and the part of
`theBasesRecordIsItsLinesPolicy` on sign-in ways. The proofs were not kept in
the repository. `theBasesRecordIsItsLinesPolicy` is otherwise tested by its
pairs alone.

**The breaks.** For each new statement the core, or a definition of
`LawsDefs.lean` that the statement is about, was changed in a copy outside the
repository in the way the statement forbids, and the pairs were built against
it. The guards of the old `Pairs.lean` were stripped in the copy, so that the
build reaches `LawsPairs.lean`. A break counts only if a pair of the statement
it aims at fails. With no break, every pair passes.

- 124 breaks, run on the three files as they stand on disk. Each is caught by
  a pair of each statement it aims at.
- **For each statement: shown to bite, or not tried.** 95 of the 99 were
  shown to bite: each is named at least once under "Aims at" in the table
  below, and a pair of its own fails there. The other 4 were **not tried**:
  `aLimitAppliesOnlyToWritesAndGives`, `systemOwnsNothingAndWritesNoFact`,
  `oneCountAppliesToEveryParty` and `aLaterEditionRunsOldCodeTheSame`. For the
  first three the core as it stands is the break, and the pair that runs it
  would fail on a core that kept the law; no core that keeps the law was
  built to see that. `aLaterEditionRunsOldCodeTheSame` cannot be broken by a
  change to the interpreter (section 6); its pair shows an edition that
  changed a cost.
- The first run caught 109 of 123. Of the 14 it did not catch, one break was
  written wrongly, and one (an agent as an owner) needs three checks of the
  core dropped and not one. For the other 12 no pair of the statement failed,
  and pairs were added, for 11 statements: `everyJudgedActIsKept`,
  `aVerdictReadsOnlyThePersonsItNames`, `aSecondRunGivesTheSameTables`,
  `aWellMadeStateStaysWellMade`, `everyWeightIsAtLeastOne`,
  `aVoiceIsItsOwnersOwnAct`, `whoMaySee`,
  `aRemovalWithoutTheVoicesRestsOnSilence`, `aLaneIsMadeOnce`,
  `readersWithTheSameClearanceSeeTheSame` and `nonEscalation`. Three more
  pairs were added before the first run, on working out what a break does:
  for `theStateIsAFoldOfTheTakenActs`, `aTakenActWritesOnlyAtItsOnePlace` and
  `aTakenWriteIsWithinTheLimitInForce`.
- A break is one change to the core. A statement was shown to bite against
  the breaks in the table and against no others.

The breaks, by name, with the statements whose pair fails:

| Break | Aims at | Checks that fail |
|---|---|---|
| the record keeps only taken acts | `everyJudgedActIsKept` | 101 |
| the record keeps the stamp, not the judging point | `herReceiptCarriesThePointSheWasJudgedAt`, `everyJudgedActIsKept` | 2 |
| a refused act moves its place's clock | `theStateIsAFoldOfTheTakenActs` | 2 |
| a taken act moves every clock | `aTakenActWritesOnlyAtItsOnePlace` | 1 |
| things carry the act's stamp, not the judging point | `aTakenActWritesOnlyAtItsOnePlace` | 1 |
| an act is judged at the latest clock of the lane | `anActIsJudgedAtTheLaterOfItsStampAndItsPlace`, `nonInterference` | 5 |
| a writer who may not see is judged at her own stamp | `anActIsJudgedAtTheLaterOfItsStampAndItsPlace` | 9 |
| the base is read at the act's own stamp | `aVerdictReadsTheBaseAtItsJudgingPoint` | 7 |
| any person's key signs | `aVerdictReadsOnlyThePersonsItNames`, `everyActOnTheFixedPathIsSigned` | 2 |
| a writer of a row must have signed in | `aVerdictReadsOnlyThePersonsItNames` | 1 |
| a lane reads the base's newest point | `aSecondRunGivesTheSameTables` | 14 |
| only a taken act uses up its id | `aResendChangesNothing` | 2 |
| the base judges at the stamped point | `theBaseJudgesAnActByItsNewestPolicy` | 2 |
| no check of the sign-in way | `anActComesThroughALiveSignInWay` | 10 |
| rules reach no act | `aTakenRowMeetsEveryRule` | 10 |
| a part's stored rules are dropped | `aTakenRowMeetsEveryRule` | 7 |
| the limit in force is the higher of the two | `aTakenWriteIsWithinTheLimitInForce` | 2 |
| the limit is the last one set anywhere | `theCodeHoldsNoLifetimeTotal`, `aTakenWriteIsWithinTheLimitInForce` | 2 |
| the base takes any global rule | `aGlobalRuleLooksOnlyAtTheAct` | 1 |
| an id's cause is not checked | `anIdComesFromItsSenderAndItsCause` | 1 |
| an id's sender is not checked | `anIdComesFromItsSenderAndItsCause` | 2 |
| an operation is not charged | `aRunWithinItsBudgetEnds` | 4 |
| an operation is charged after it runs | `aRunCostsNoMoreThanItsBudget` | 4 |
| an ended run goes on spending | `aRunGivesTheSameValueEveryTime` | 3 |
| a row passes if one rule lets it | `aStoredRuleCanOnlyRefuse` | 6 |
| the rules of every part judge every part | `aRuleRefusesOnlyARowOfItsOwnPart` | 1 |
| a sender who may not see is refused by every rule that is not on the act alone | `aRuleReadsItsPartThroughWhatTheSenderMaySee` | 19 |
| an owner state need not say who owns | `aWellMadeStateStaysWellMade`, `theOwnerStateSaysWhoOwns` | 2 |
| an owner need not have signed in | `onlyAPersonIsAnOwner` | 3 |
| an agent may be an owner | `onlyAPersonIsAnOwner` | 2 |
| an owner needs no key | `onlyAPersonIsAnOwner` | 1 |
| a weight of 0 passes | `everyWeightIsAtLeastOne` | 1 |
| a challenge takes the place of the owner state | `onlyAnOwnerActChangesTheOwnerState` | 19 |
| a voice for any act counts | `anActThatTakesTPassesInOneWay`, `nonEscalation` | 3 |
| the voices need not win | `anActThatTakesTPassesInOneWay`, `nonEscalation` | 19 |
| a voice outlives its owner state | `anActThatTakesTPassesInOneWay` | 1 |
| a voice may be sent for another | `aVoiceIsItsOwnersOwnAct`, `nonEscalation` | 2 |
| a voice may come from another's ownership | `aVoiceIsItsOwnersOwnAct` | 1 |
| a voice may be given under any owner state | `aVoiceIsItsOwnersOwnAct` | 1 |
| any one owner ends a voice | `onlyItsOwnerTakesAVoiceBack` | 1 |
| the code forbids an owner who can block alone | `anOwnerActIsJudgedByTheStateItLeaves` | 12 |
| the policy on making a lane judges every act | `onlyTheMakingOfALaneIsJudgedByThePolicy` | 19 |
| revoking a key is at level 1 | `whatOnlyTakesAwayIsAtLevelZero` | 1 |
| the base gets an "open" by T | `theBaseNeverCloses` | 16 |
| a lane is closed only while the close was its last end | `aClosedLaneStaysClosed` | 2 |
| close reaches level 1 only | `whatAClosedLaneTakes` | 2 |
| seeing needs an open lane | `aClosedLaneStaysReadable`, `whoMaySee` | 2 |
| write lets her see | `whoMaySee` | 12 |
| an ended right still lets her see | `whoMaySee` | 5 |
| a closed lane takes no removal by silence | `aRemovalBySilenceIsTaken` | 2 |
| a removal by silence may leave any state with the right seats | `aRemovalWithoutTheVoicesRestsOnSilence`, `noSetOfOwnersGainsByAShorterTimer` | 3 |
| a removal by silence need not wait for the time | `aRemovalWithoutTheVoicesRestsOnSilence`, `nonEscalation` | 5 |
| an owner challenges herself | `onlyAnOwnerChallengesAnother` | 1 |
| what takes one owner takes nobody | `onlyAnOwnerChallengesAnother`, `onlyAnOwnerSetsARuleALimitOrASetting` | 2 |
| a challenge against someone who is no owner | `onlyAnOwnerChallengesAnother` | 1 |
| only the latest challenge counts | `aSecondChallengeChangesNothing` | 2 |
| an "I am here" answers nothing | `herAnswerStopsHerClock` | 2 |
| an "I am here" is at level 1 | `anIAmHereIsTakenWhileSheOwns` | 3 |
| a lane is made without the right | `whoMayMakeALaneIsThePolicys` | 2 |
| no lane is made by an act | `aPersonWhoHasSignedInMakesALane` | 15 |
| a lane may be made again | `aLaneIsMadeOnce` | 1 |
| a give without the right to give | `passingARightToAPersonNeedsTheRightToGive` | 1 |
| a lend to a person without the right to give | `passingARightToAPersonNeedsTheRightToGive` | 1 |
| a give to an agent | `agentsRunsAndReactionsOnlyBorrow` | 2 |
| a lend that does not hang | `agentsRunsAndReactionsOnlyBorrow`, `aWellMadeStateStaysWellMade` | 2 |
| an ownership gives no see | `anOwnerHoldsEveryPartOfHerLane` | 87 |
| an owner sees no permission but her own | `anOwnerHoldsEveryPartOfHerLane`, `aPermissionIsSeenByTheSameFour` | 3 |
| a giver ends a give after her own permission ended | `aPermissionIsEndedByOneOfFour` | 1 |
| a giver does not see what she gave | `whoMayEndAPermissionMaySeeIt`, `aPermissionIsSeenByTheSameFour` | 2 |
| a holder ends her own ownership | `anOwnershipIsEndedOnlyByAnOwnerAct` | 1 |
| see backs a write | `aWriteNeedsTheRightToWrite` | 2 |
| a right holds on every part | `aPermissionIsOnOnePartAndGivesWhatItSays`, `aWriteNeedsTheRightToWrite` | 5 |
| a release is a right | `aPermissionIsOnOnePartAndGivesWhatItSays` | 1 |
| everyone sees every permission | `aPermissionIsSeenByTheSameFour` | 5 |
| nothing on the fixed path is signed | `everyActOnTheFixedPathIsSigned` | 12 |
| a row is signed where signatures are on | `anActOnAPartOrThePolicyIsUnsigned` | 1 |
| only her first key signs | `severalKeysAreOneVoice` | 1 |
| an owner counts as often as she is named | `anOwnerCountsOnce` | 2 |
| the base keeps a revoked key | `theBasesRecordIsItsLinesPolicy` | 3 |
| the base keeps an ended sign-in way | `theBasesRecordIsItsLinesPolicy` | 4 |
| a lane reads keys at the base's first point | `aRevokedKeyStopsWorkingWithinTheDoorsLag` | 9 |
| a limit sits anywhere | `everyKindSitsWhereTheTableSays` | 1 |
| a row needs no cell | `everyKindSitsWhereTheTableSays` | 1 |
| a key sits in another's record | `everyKindSitsWhereTheTableSays` | 1 |
| an ownership gives a right on the policy | `noRightReachesThePolicyOrAPersonsRecord` | 2 |
| only the latest row of a cell is served | `aPartIsServedWholeToThoseWhoMaySeeIt` | 2 |
| rows are served without see | `aPartIsServedWholeToThoseWhoMaySeeIt`, `nonInterference` | 4 |
| a reader is served only what was said since she could see | `readersWithTheSameClearanceSeeTheSame`, `aPartIsServedWholeToThoseWhoMaySeeIt` | 3 |
| a past point is served without see now | `aReadOfAPastPointNeedsSeeNow` | 1 |
| a read through layers reads a layer she may not see | `aReadThroughLayersServesOnlyWhatSheMaySee` | 3 |
| `hide` shows what lies below | `theLayersOfARead`, `aRowHasThreeStates` | 3 |
| the bottom layer wins | `theLayersOfARead` | 4 |
| `:replaces` without see | `replacesNamesARowOfItsCellAndNeedsSee` | 1 |
| `:replaces` names a row of another cell | `replacesNamesARowOfItsCellAndNeedsSee` | 1 |
| the default is that nothing is stale | `aStaleWriteIsRefusedByDefault` | 1 |
| a row that names none is stale in a cell that holds one | `withoutReplacesBothWritesAreKept`, `aWriteThatNamesNoRowIsTaken` | 13 |
| a replacing row is not live | `withoutReplacesBothWritesAreKept` | 1 |
| a row must name the latest unless its cell is empty | `aWriteThatNamesNoRowIsTaken` | 17 |
| `:based-on` must name a thing that exists | `theCodeDoesNotCheckBasedOn` | 2 |
| everyone reads every receipt | `aReceiptIsReadByItsSenderAndTheOwners` | 9 |
| she learns the rules that read the part | `whatJudgesAWriterIsHersToLearn` | 2 |
| an agent's act with no cause is held back | `aPersonIsNeverHeldBack` | 9 |
| the longest chain of lends is the higher of the two numbers | `aChainOfLendsHasAMaximum` | 1 |
| no ceiling where the policy holds no number | `aChainOfLendsHasAMaximum` | 2 |
| bytes are read without see | `readingBytesNeedsSee` | 1 |
| a hold without its row | `aHoldIsMadeOnlyByUploading` | 3 |
| the writer of bytes is the sender | `aHoldIsMadeOnlyByUploading` | 2 |
| a hold on a row with no digest | `aHoldIsMadeOnlyByUploading` | 1 |
| bytes are kept for a refused act | `bytesAreKeptOnlyForATakenUpload` | 1 |
| erasing one hold erases all bytes | `erasingOneHoldRemovesNoOther` | 1 |
| any one owner erases another's bytes | `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` | 3 |
| any one owner erases another's vault entry | `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` | 1 |
| the ceiling does not count what an act stands on | `anActOverTheCeilingIsRefused` | 1 |
| a limit above the cap is refused | `aSettingAboveTheCapIsKept` | 6 |
| the code refuses the eleventh thing of a person in a part | `theCodeHoldsNoLifetimeTotal` | 1 |
| the blockers are the winners | `whoCanBlock` | 8 |
| the blockers' number is one less | `theBlockersOfWeightsAreANumber` | 3 |
| the blockers leave one owner out | `theBlockersOfTheBlockersAreTheWinners` | 7 |
| after a removal any one owner wins | `vetoesAreKeptByARemoval` | 3 |
| a removal still asks for all the first owners | `removingTwoSetsIsRemovingTheirUnion` | 10 |
| a key is added for another person | `nonEscalation` | 1 |
| anyone's "I am here" answers for her | `nonEscalation` | 8 |
| a rule reads rows that its sender may not see | `nonInterference` | 1 |
| a limit counts everyone's rows | `nonInterference` | 11 |

**The build.** `cd proofs && lake build Machine.Laws Machine.LawsPairs`:
"Build completed successfully (13 jobs)". The three files hold none of
`sorry`, `axiom`, `partial`, `opaque`, `native_decide`. They are not imported
by `proofs/Machine.lean`.

**Where the scratch tools are.** The checker, the breaks and the scratch
proofs were copied to
`/mnt/data/projects/research/softland/waist1-gate-1-2026-12-15/`, outside the
repository, with a note on how to run them. The session's scratch folder is
lost at a restart.

## 8. What `LawsDefs.lean` adds

Nothing in it changes what the judge does: every definition reads the core,
or stands beside it.

- **Small readers**: `Place.isPart`, `Act.atBasePoint`, `policyFor` (the
  base's policy at the point an act is judged at), `everyStateReached`,
  `ownsLive`, `v3WithMaxChain`, and where a kind sits (`Kind.onAPart`,
  `Kind.inThePolicy`, `Kind.inAPersonsRecord`, `Kind.endsFreely`).
- **A well-made state** (`State.wellMade`, `State.wellBegun`): what every
  first state of the pairs is, and what every act of the third pass keeps.
- **Said again, in the statements' own words**: `takesT` (law 52's column),
  `removesBySilence` and `isRemovalBySilence` (the core's `bySilence`),
  `OwnerState.meetsLaws17And18` (`lawfulState`), `State.rowsFor` and
  `State.limitOf` (two fields of `viewOf`), `citedVoices`,
  `backedByTheirOwners`, `inEveryLine`.
- **Not in the core at all, because no verdict reads them**: the base and the
  lanes run together (`Arrival`, `Whole`, law 4); the three states of a row
  put together at read (`RowVal.over`, `readLayers`, `readThrough`, laws 37
  and 38); a read of a past point (`Line.rowsAt`, law 37); an interpreter over
  any set of operations (`Interp`, laws 11 and 12).
- **For `nonInterference`**: `Act.named`, `State.hides`,
  `State.namesNothingHidden`, `Line.alikeFor`; and `Line.countedTo`,
  `Act.withBasedOn`, `Family.Monotone`, `Act.persons`, `Policy.sameFor`.

## 9. For the proof loop

- The three of section 3 are false. The history is in `LawsPairs.lean`.
- The others were searched, not proved. If one is false, the proof loop will
  find the history; I found none.
- What I expect to be hard: `nonInterference` (it is said of two runs, but
  its hypothesis is on the two lines they end in, so it needs
  `aWellMadeStateStaysWellMade` and then a lemma on two alike states);
  `nonEscalation` (it needs, along every history, that each voice a line holds
  was started by a taken act of its holder); `aSecondRunGivesTheSameTables`
  (steps of different lines commute, where the base point exists);
  `aWellMadeStateStaysWellMade` (every kind's start); `aSecondChallengeChangesNothing`
  (a lane from its first state); and the three statements that spell an act
  out.
- `aWellMadeStateStaysWellMade` is a helper with no law of its own. Six
  statements ask a well-made state and rest on it.

## 10. What is left undone

The main session stopped this work at five and a half hours, with the proof
loop starting on the three Lean files as they stand. This is what was not
done.

- **No statement is proved.** That was the brief. Seven short ones were
  proved in a scratch copy and the proofs were not kept in the repository.
- **The three statements of section 3 are not settled**, and nothing in the
  core was changed for them.
- **A statement that spells out the act and says "is taken"** is missing for
  the owner act on voices that reach T, for the removal by silence, for the
  close, and for a give from an ownership by one owner alone (section 6). The
  three statements that are said of an act that is "live and backed" do not
  say that such an act is backed.
- **Four statements were not tried against a break** (section 7).
- **`theBasesRecordIsItsLinesPolicy`** has no search, and two of its three
  parts were neither searched nor proved; its pairs pass.
- **The search for `nonInterference` was not run again** after its last
  hypothesis was reworded. The two wordings are the same on the core.
- **The mirrors of the searches** were written by hand and were not checked
  against the statements by anyone else.
- **The rows of `statements.md`** were written by hand from the Lean and were
  not read against it by another session. The check session reads them next.
- **The 75 old rows of `statements.md`** were not held against what
  `PASS-3.md` gained during the run (P17, P18, L27 to L32). They are not mine
  to touch. P18 bears on every old statement that says "stands on".
- **Three statements that only count or exclude what an act stands on** are
  not marked pending P18 (section 5).
- **Question 8 of section 4** (a hand given to an agent) has no pair: it was
  found by a probe in the scratch folder.
- **If a statement is wrong as it stands**, I do not know of it: none was
  found false but the three of section 3. The Lean files were not changed
  after the last build and the last run of the breaks.
