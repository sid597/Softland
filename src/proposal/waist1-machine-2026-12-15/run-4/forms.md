# Stage 6: the forms, what the frozen core reads against what the store keeps

Opus 5.5, 15 December 2026. Core: `af839ec6` (`git show af839ec6:proofs/Machine/Core.lean`, read in windows; lines below are of that file). Store's page: `git show main:…/run-4/shapes.md`, **on `main`** at `46c31779` (S1). Laws held of `Table.v5` (`Core.lean:2755`, `.v3` with `madeIds`). Nothing here was checked in Lean: every line is worked by hand from the source lines cited.

**The act's fields read: 34. Kept: 18. Kept otherwise: 11. Not kept: 5** (four wait by `shapes.md`'s own word, refused for their form in edition 1; one is a gap the page does not list: a voice's whole content).
**The laws (1 to 60, not 10; 59): stated 54, not stated 5** (8, 14, 15, 31, 41). Of the 54, eight read a field not kept (9, 13, 20, 42, 44, 45, 46, 47), one of them (20) on the new gap. Not read, so not counted: `sender.signedAt` (only cleared in `Act.sent`, :509; "No check reads `signedAt`", :462).

## 1. The act's fields (`structure Act`, :487)

| # | Field (frozen core) | Read by (line) | Laws | Store (`shapes.md`) | Verdict |
|---|---|---|---|---|---|
| 1 | `id` `.picked` sender | `Act.idOk` :513; `Line.answer` via `Act.sent` :2408 | 54 | `:who`, in `:act-id`'s hash (§4) | kept |
| 2 | `id` `.picked` lane | `ActId.lane?` :230, the lane check of `Line.answer` | 54, 55 | `:lane` | kept |
| 3 | `id` `.picked` value | `ActId.code`, `Act.sent` | 54 | `:pick` | kept |
| 4 | `id` `.caused`, and a sender `.reaction` | `Act.idOk` :515, `Line.causeOk` :2380 | 42 | none: a cause waits (§"Forms that wait") | **not kept** (waits) |
| 5 | `sender.who`, a person or `:system` | `Backed` :1905, `payloadOk`, `startBacked`, `actRoot` | 23, 24, 25 | `:who` | kept |
| 6 | `sender.who` `.agent ⟨person, value⟩` (new, C1) | `payloadOk` `.agentOf` :1676 reads `n.person`; `Party.code` :1166; `toOwnAgent` :1779 | 54, 60 | `:who` is a 16-byte hash of the kind word, person and pick (§4); the person is not readable from it, and "whose agent" `{:agent :pick}` (§6) lets the gate make the hash again from the sender and the pick | kept otherwise |
| 7 | `sender.verifier` | `Backed` :1910 (`si.ways.contains`) | 30, 31 | `:signed-in :verifier`, an item id, not a number (§3) | kept |
| 8 | `sender.key` | `signed` :1137 | 32, 33 | `:signature :key` beside the act, outside law 54's digest (§2); the core keeps no signature bytes | kept |
| 9 | `place` | `placed` :1302, `writerOf`, `rightNow`, `mustSign` :1534 | 7, 34, 56, 57 | `:place`, four kinds; a part's id a keyword or UUID, not a number | kept |
| 10 | `stamp.base` | `judgingPoint` :2179; sign-in base :2275 | 3, 5, 7 | `:base-point` | kept |
| 11 | `stamp.edition` | carried by `Stamp.later` into the judging point and every item's stamp; no verdict branches on it | 5, 6 | `:rules-edition` | kept |
| 12 | `stamp.time` | `timedOut` :1410 (`now.time`, `ch.stamp.time`) | 21, 58 | `:door-time` | kept |
| 13 | `starts`, as a list in order | `madeStarts` :519 (index), every fold | 54 | `:facts`, index is the place in the list (line 3) | kept |
| 14 | `starts[i].id` (`Id ⟨act, index⟩`, new, C1) | under `.v5` made by `madeStarts`, not read from the act; the record keeps `t.idsOf a` :801 | 54, 59 | made by the gate, hash of `:act-id` and index, never sent (§4) | kept otherwise: one hash, not a pair; see **D1** |
| 15 | `starts[i].kind` | `t.entry st.kind` throughout | 57 and the table | the entry's kind, a store key (§6) | kept |
| 16 | `starts[i].holder` | `payloadOk` :1650-1700, `toOwnAgent`, `bodyAll` (into the content) | 24, 25, 43, 53, 60 | written for a permission, a hand, a right to make lanes, "whose agent" (`:agent`); not written for a row (the sender), an ownership (`:person`), a voice (its ownership), a challenge or "here" (the sender), a key or the leave (the record's person) | kept otherwise; see **D2** |
| 17 | `starts[i].slot` | `startBacked` :1789, `slotItems`, `oncePerSlot` | 34, 38, 36 | a row's `:e :k`, a setting's or piece's name (§1 table) | kept otherwise (names, not `Nat × Nat`) |
| 18 | `starts[i].src` | `startBacked` :1760, `placed`, `payloadOk` (narrowing, voice) | 24, 26, 53 | a permission's `:from`, a narrowing's `:of`; a voice's ownership is in `:stands-on`, not in the voice | kept otherwise |
| 19 | `starts[i].hangs` | `startBacked` :1786 (`e.lasts`) | 25, 26 | the kind, given or lent (§1 table) | kept otherwise (drawn from the kind) |
| 20 | `starts[i].replaces` | `startBacked` :1790, `viewOf` :1118 | 39, 17, 59 | a row's `:replaces`; an owner state's in `:stands-on` | kept otherwise (owner state) |
| 21 | payload `.right` | `startBacked` `.give`/`.lend`, `Right.reaches` :1287 | 24 to 29 | `{:covers :see :write :give}`, a narrowing's `:to` | kept |
| 22 | payload `.row` value | `payloadOk`, the read | 38 | `:v`, or `:is :hide`/`:inherit` | kept |
| 23 | `.row` `digest` | `holdRow` :1745 | 46, 47 | none: bytes wait | **not kept** (waits) |
| 24 | `.row` `basedOn` | only inside `Content.code` :1227 | 39, 53 | `:based-on`, once per act, outside the content digest (line 4) | kept otherwise; see **D3** |
| 25 | payload `.owners` | `seatsAccount`, `tBacked`, `OwnerState.family`, `timedOut` | 17, 18, 21, 53 | `{:seats :T :counting :timer :signatures :voice :stops-clock}` | kept otherwise: `stops` is a list of `FixedAct` (:364), the form shows one value, the default |
| 26 | payload `.num` | `payloadOk` :1661-1668; `signed` (a key is a number) | 30, 32, 43, 44, 50, 55 | limit `{:counts :at-most}`, piece `{:piece :value}`, setting `{:name :value}`, key `{:public :scheme}` named by its id | kept otherwise |
| 27 | payload `.person p` (a challenge) | `payloadOk` :1683 | 21 | `{:against <ownership id>}` | kept otherwise (the person through her seat) |
| 28 | payload `.piece k` (a hand) | `payloadOk` :1671 | 22, 52 | `{:holder :piece}` | kept |
| 29 | payload `.rule` | `payloadOk` :1660, `refuser` | 9, 13 | none: stored rules wait | **not kept** (waits) |
| 30 | payload `.names c _` (a voice's content, new form, C16) | `Act.level` :2153 (`contentLevel`); `voiceSigned` :1520 (`tActsOnState` off); `answers` :1356 (off under `stopsBySetting`); equality at :1490 and :2285 | 19, 20, 32, 53 | `{:agrees-to <content digest>}`: the digest only | **not kept: gap**, see **G1** |
| 31 | payload `.names _ under` | `tBacked` :1491, `payloadOk` :1692 | 53 | `:under` | kept |
| 32 | `ends` | `Backed` :1924, the fold | 17, 26, 28 | `:ends` | kept |
| 33 | `standsOn` | `stood` :957, `viewOf`, `draftNamed` | 17, 53, 59 | `:stands-on` | kept |
| 34 | `cause` (`act`, `place`, `depth`) | `caused` :1572, `Line.causeOk`, `Act.depth` | 42, 44, 45 | none: a cause waits | **not kept** (waits) |

**G1, the gap.** The core's voice holds the whole content it agrees to; the store keeps its digest. Equality is the same either way (rows 30's :1490, :2285). Three reads are not: `Act.level` gives a voice the level of what it names (`contentLevel`, :2136; law 20: a closed lane takes a voice for a removal by silence and nothing above level 0), `voiceSigned` asks whether the named content starts an owner state or ends a lane (law 32; in `.v5` `mustSign` with `signFixed` already asks a key of every fixed-path act where signatures are on, so this read is covered there: by hand, not in Lean), and `answers` (law 21, not read under `stopsBySetting`, on in `.v3`/`.v5`). The voice comes before the act it lets through, so the gate cannot find the content by its digest. The level is the one read that `.v5` needs: the store's voice needs the level it is for (or the content whole), or law 20 is judged on a field the depot does not hold.

**D1.** The core names an act's own items inside a content by index alone (`Id.inAct`, :1252; after-read B3: "an exact cover does not pin the act's id"). The store's content digest covers `:facts` and `:ends` (§5), and an own item is named there by its hash id, made from `:act-id`, so from `:who` and `:pick`: a content that names its own items (an owner state's seats, a lend from a permission it starts) would differ by sender, against line 4 and law 53 ("whoever sends that act"). `shapes.md` does not say how an own item is written inside the content digest; it needs a line that names it by index there.

**D2.** The core's content holds each start's holder (`bodyAll`, :1265); the store's row has none (the sender). A voice for a row the core reads as agreeing to holder A; the store's digest agrees to "a row of whoever sends". By hand only: whether the core lets a row's holder differ from its sender was not checked. **D3.** The core keeps `basedOn` per row, inside the content (`Body.code`, :1227); the store per act, outside it (line 4). Two acts that differ only in `basedOn` are one content to the store and two to the core. `R3/next-edition.md` already asks the core to take it out (line 4 says so).

## 2. The laws (statements of `Machine/Laws/` at `af839ec6`)

Found by a script over each `def … : Prop`'s doc comment, by the laws it names (so a statement that names a law only lower in its comment is missed). "On a field not kept" names row of section 1.

| Law | Statements | Stated? |
|---|---|---|
| 1 · 2 · 3 | **1:** theStateIsAFoldOfTheTakenActs; **2:** everyJudgedActIsKept, theStateIsAFoldOfTheTakenActs; **3:** aVerdictReadsTheBaseAtItsJudgingPoint, aVerdictReadsOnlyThePersonsItNames, aSecondRunGivesTheSameTables | yes |
| 4 | theStateIsAFoldOfTheTakenActs, aSecondRunGivesTheSameTables, aResendChangesNothing, aRunGivesTheSameValueEveryTime | yes (the base's first acts: F1 of `shapes.md`, the core begins from `State.base3`) |
| 5 · 6 | **5:** aSecondRunGivesTheSameTables, aBasePointCountsTheActsThatChangeThePolicy, theBasesRecordIsItsLinesPolicy; **6:** aLaterEditionRunsOldCodeTheSame | yes |
| 7 | aTakenActWritesOnlyAtItsOnePlace, anActIsJudgedAtTheLaterOfItsStampAndItsPlace, aVerdictReadsTheBaseAtItsJudgingPoint, aBasePointCountsTheActsThatChangeThePolicy, nonInterferenceForNamesNotHidden | yes |
| 8 | none | **not stated**: the core has no form of an outside fact sealed into a line, only the door's stamps |
| 9 | anActComesThroughALiveSignInWay, aTakenRowMeetsEveryRule, aGlobalRuleLooksOnlyAtTheAct | yes; the global rule on a field not kept (29) |
| 11, 12 | aRunWithinItsBudgetEnds, aRunCostsNoMoreThanItsBudget (11 also aRunGivesTheSameValueEveryTime, aLaterEditionRunsOldCodeTheSame) | yes |
| 13 | aTakenRowMeetsEveryRule, aVerdictReadsHerStandingOnlyFromTheIdsItNames, aRuleRefusesOnlyARowOfItsOwnPart, aRuleReadsItsPartThroughWhatTheSenderMaySee, nonInterferenceForNamesNotHidden | yes; on a field not kept (29) |
| 14 | none | **not stated**: no form of an index fold in the core |
| 15 | none | **not stated**: no form of a call out or of a worker; an intent is only a row (`H_Reactions.lean:126` names it in prose) |
| 16 | agentsRunsAndReactionsOnlyBorrow | yes (base's first owner: F1) |
| 17 | everyWeightIsAtLeastOne, theOwnerStateSaysWhoOwns, theOwnerStateIsWhatTheActSays, onlyAnOwnerActChangesTheOwnerState, anActThatTakesTPassesInOneWay, anOwnerActIsJudgedByTheStateItLeaves, aClosedLaneStaysClosed, aRemovalBySilenceIsTaken, noSetOfOwnersGainsByAShorterTimer, aPersonWhoHasSignedInMakesALane, anOwnerCountsOnce, everyKindSitsWhereTheTableSays, whoCanBlock, theBlockersOfWeightsAreANumber, theBlockersOfTheBlockersAreTheWinners; **18:** whoCanBlock, vetoesAreKeptByARemoval | yes |
| 19 | aRuleRefusesOnlyARowOfItsOwnPart, aLimitAppliesOnlyToWritesAndGives, onlyTheMakingOfALaneIsJudgedByThePolicy, whatOnlyTakesAwayIsAtLevelZero, whatAClosedLaneTakes, anIAmHereIsTakenWhileSheOwns, oneCountAppliesToEveryParty | yes |
| 20 | anActThatTakesTPassesInOneWay, whatOnlyTakesAwayIsAtLevelZero, theBaseNeverCloses, aClosedLaneStaysClosed, whatAClosedLaneTakes, aClosedLaneStaysReadable, aRemovalBySilenceIsTaken | yes; a voice's level on the gap (30, G1) |
| 21 | aTakenActWritesOnlyAtItsOnePlace, onlyAnOwnerActChangesTheOwnerState, anActThatTakesTPassesInOneWay, aVoiceIsItsOwnersOwnAct, whatOnlyTakesAwayIsAtLevelZero, aRemovalBySilenceIsTaken, aRemovalWithoutTheVoicesRestsOnSilence, onlyAnOwnerChallengesAnother, anOwnerMayChallengeAnother, aSecondChallengeChangesNothing, herAnswerStopsHerClock, anIAmHereIsTakenWhileSheOwns, noSetOfOwnersGainsByAShorterTimer, vetoesAreKeptByARemoval, removingTwoSetsIsRemovingTheirUnion | yes |
| 22 | anActThatTakesTPassesInOneWay, whatOnlyTakesAwayIsAtLevelZero | yes |
| 23 | anActComesThroughALiveSignInWay, systemOwnsNothingAndWritesNoFact | yes (as written: F1) |
| 24 · 25 · 26 | **24:** passingARightToAPersonNeedsTheRightToGive, aLendToAnAgentNotHersNeedsTheRightToGive; **25:** agentsRunsAndReactionsOnlyBorrow, aNarrowingKeepsTheIdAndCapsWhatWasLent, whoMaySee; **26:** aPermissionKeepsWhoGaveItAndWhatFrom, aNarrowingKeepsTheIdAndCapsWhatWasLent, whoMaySee | yes |
| 27 | none in `Laws/`; `Statements.lean:240` states it of `Table.v3`, outside LawsCheck's 121 | yes, outside LawsCheck |
| 28 | anOwnerHoldsEveryPartOfHerLane, aPermissionIsEndedByOneOfFour, eachOfTheFourCanEndAPermission, whoMayEndAPermissionMaySeeIt, aPermissionIsSeenByTheSameFour, anOwnershipIsEndedOnlyByAnOwnerAct, noRightReachesThePolicyOrAPersonsRecord | yes |
| 29 | aPermissionIsOnOnePartAndGivesWhatItSays, whoMaySee, aWriteNeedsTheRightToWrite, aWriteThatNamesNoRowIsTaken, theCodeDoesNotCheckBasedOn | yes; the exact cover's digest: D1, D2, D3 |
| 30 | aVerdictReadsTheBaseAtItsJudgingPoint, anActComesThroughALiveSignInWay, theBasesRecordIsItsLinesPolicy | yes |
| 31 | none | **not stated**: the core has no form of a token or an email, so "never enters" is true of its forms and unsaid; the outcome's person for an agent (F3) has no field |
| 32 | aVerdictReadsTheBaseAtItsJudgingPoint, aResendChangesNothing, anActOnHerKeysIsSigned, anActOnAPartOrThePolicyIsUnsigned, aRevokedKeyStopsWorkingWithinTheDoorsLag, theBasesRecordIsItsLinesPolicy | yes |
| 33 · 34 · 35 | **33:** severalKeysAreOneVoice, anOwnerCountsOnce; **34:** everyKindSitsWhereTheTableSays, aReadOfAPastPointNeedsSeeNow; **35:** whoMaySee, aPartIsServedWholeToThoseWhoMaySeeIt, readersWithTheSameClearanceSeeTheSame, nonInterferenceForNamesNotHidden | yes |
| 36 · 37 · 38 | **36:** aVerdictReadsHerStandingOnlyFromTheIdsItNames, aRuleRefusesOnlyARowOfItsOwnPart, herReceiptCarriesThePointSheWasJudgedAt, whatJudgesAWriterIsHersToLearn, theCodeHoldsNoLifetimeTotal, nonInterferenceForNamesNotHidden; **37:** aPartIsServedWholeToThoseWhoMaySeeIt, aReadOfAPastPointNeedsSeeNow, aReadThroughLayersServesOnlyWhatSheMaySee, aVerdictNeverReadsThroughLayers, theLayersOfARead; **38:** theLayersOfARead, aRowHasThreeStates | yes |
| 39 · 40 | **39:** aTakenRowMeetsEveryRule, aRuleRefusesOnlyARowOfItsOwnPart, replacesNamesARowOfItsCellAndNeedsSee, aStaleWriteIsRefusedByDefault, aWriteThatNamesNoRowIsTaken, withoutReplacesBothWritesAreKept, theCodeDoesNotCheckBasedOn, nonInterferenceForNamesNotHidden; **40:** anAgentIsOnePersonsAgent, aReceiptIsReadByItsSenderAndTheOwners, herReceiptCarriesThePointSheWasJudgedAt, nonInterference, nonInterferenceForNamesNotHidden | yes |
| 41 | none | **not stated**: only the heading of `H_Reactions.lean:7`; no form of where a reaction runs |
| 42 | aResendChangesNothing, anIdComesFromItsSenderAndItsCause, aPersonIsNeverHeldBack, storedCodeWritesOnlyWhereItsCauseSat | yes; on fields not kept (4, 34) |
| 43 | anAgentIsOnePersonsAgent, oneCountAppliesToEveryParty, aChainOfLendsHasAMaximum, nonInterference, nonInterferenceForNamesNotHidden | yes |
| 44 | aChainOfLendsHasAMaximum | yes; chains of causes on a field not kept (34) |
| 45 | aPersonIsNeverHeldBack, oneCountAppliesToEveryParty, storedCodeWritesOnlyWhereItsCauseSat, nonInterferenceForNamesNotHidden | yes; on fields not kept (34; a release is kept as a lend's kind only when ways are stored code) |
| 46 | readingBytesNeedsSee, aHoldIsMadeOnlyByUploading, bytesAreKeptOnlyForATakenUpload, nonInterferenceForNamesNotHidden | yes; on a field not kept (23) |
| 47 | anActThatTakesTPassesInOneWay, aHoldIsMadeOnlyByUploading, erasingOneHoldRemovesNoOther, bytesAndAVaultEntryAreErasedByTheirPersonOrByT | yes; on a field not kept (23) |
| 48 · 49 · 50 · 51 | **48:** anActThatTakesTPassesInOneWay, bytesAndAVaultEntryAreErasedByTheirPersonOrByT; **49:** anActOverTheCeilingIsRefused; **50:** onlyAnOwnerSetsARuleALimitOrASetting, aSettingAboveTheCapIsKept, theCodeHoldsNoLifetimeTotal; **51:** theCodeHoldsNoLifetimeTotal | yes |
| 52 | anActThatTakesTPassesInOneWay, whatOnlyTakesAwayIsAtLevelZero, whoMayMakeALaneIsThePolicys, anOwnerHoldsEveryPartOfHerLane, aPermissionIsEndedByOneOfFour, onlyAnOwnerSetsARuleALimitOrASetting, bytesAndAVaultEntryAreErasedByTheirPersonOrByT, aSettingAboveTheCapIsKept | yes |
| 53 | theOwnerStateIsWhatTheActSays, anActThatTakesTPassesInOneWay, aVoiceIsUsedUpByTheActItLetsThrough, aVoiceIsItsOwnersOwnAct, onlyItsOwnerTakesAVoiceBack, herVoiceIsTakenBack, aRemovalBySilenceIsTaken, herAnswerStopsHerClock, nonEscalation | yes; its equality reads hold on the digest, "whoever sends" on D1, D2 |
| 54 · 55 | **54:** everyJudgedActIsKept, aResendChangesNothing, anIdComesFromItsSenderAndItsCause, nobodyElseUsesHerIds, anIdIsMadeForItsLane; **55:** anActStandsOnlyOnRightsSheHolds, onlyTheMakingOfALaneIsJudgedByThePolicy, whoMayMakeALaneIsThePolicys, aPersonWhoHasSignedInMakesALane, aLaneIsMadeOnce, anAgentIsOnePersonsAgent, replacesNamesARowOfItsCellAndNeedsSee | yes |
| 56 | theBasesRecordIsItsLinesPolicy, everyKindSitsWhereTheTableSays, noRightReachesThePolicyOrAPersonsRecord, onlyAPersonAddsAKeyForHerself | yes (base's first owner: F1) |
| 57 · 58 · 59 | **57:** aTakenActWritesOnlyAtItsOnePlace, everyKindSitsWhereTheTableSays, anActHasOnePlace; **58:** aRevokedKeyStopsWorkingWithinTheDoorsLag; **59:** anActStandsOnlyOnRightsSheHolds, aVerdictReadsHerStandingOnlyFromTheIdsItNames, anActThatTakesTPassesInOneWay | yes |
| 60 | everyJudgedActIsKept, theBasesRecordIsItsLinesPolicy, everyKindSitsWhereTheTableSays, onlyAPersonSaysWhoseAgentIsHers, anAgentIsOnePersonsAgent, aLendToAnAgentNotHersNeedsTheRightToGive, aReceiptIsReadByItsSenderAndTheOwners, herReceiptCarriesThePointSheWasJudgedAt, oneCountAppliesToEveryParty | yes |
