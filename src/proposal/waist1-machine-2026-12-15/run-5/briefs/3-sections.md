# The thirteen sections: where each one's material is (run 5)

Every brief of stage 3 runs for one pipeline, named in the sentence that
starts it: on the full road `3-section-mend.md`, `3-section-break.md`,
`3-section-remend.md`, `3-prove.md`; on the contract road `3-reprove.md`.
The stuck statements go to `3-stuck.md`. `X` below is a section's file name.

Line ranges are of `proofs/LAWS.md` at its sixth pass (1,005 lines), each
read again at that range on 16 December. A law's range runs from its
number to the line before the next law or heading ("Added in the … pass"
counts as a heading). Every range of run 4's table moved: the page before
section A grew, and laws 16, 20, 23, 24, 31, 39, 47, 49, 53, 56 and 57
changed.

## For every section

- Statements: `proofs/Machine/Laws/X.lean`; pairs:
  `proofs/Machine/LawsPairs/X.lean` (fixtures in `LawsPairs/Fixtures.lean`).
- Run 4's proofs, on edition 3, to copy from and never change:
  `proofs/Machine/Proofs/Ed3/X_Proofs*.lean` (the table names them). Run 5's
  proofs go in new files under `proofs/Machine/Proofs/Ed4/`, namespace
  `Machine.Proofs.Ed4.<X…>` (`3-prove.md` and `3-reprove.md` name them).
- Four Ed3 files serve more than their name: `Invariants.lean` and
  `Reached_Proofs.lean` prove no statement of a section; they prove the
  invariants of a reached state (`sound_reached_of`, `stamped_reached`,
  `reached_of_step`, `aLaneRunsUnderItsBaseRecord_holds`,
  `everyItemHasItsShape_v5`, `ownershipsSitOnTheFixedPath_v5`, and others)
  that every section's proofs use. `Stuck_Proofs.lean` proves D's
  `whoMayMakeALaneIsThePolicys` and `systemOwnsNothingAndWritesNoFact`;
  `Stuck_Proofs2.lean` proves D's `aSecondChallengeChangesNothing`.
- Run 4's reports: `R4/sections/X-{mend,break,remend,prove1,prove2,after-neon,prove-after-neon}.md`
  (D's prove reports are `D_Owners_PartN-prove{1,2}.md`, and
  `D_Owners-stuck.md`, `-stuck2.md`; `stuck-invariants.md`), and neon's rows
  in `R4/check-neon-3.md` (grep by name).
- What is known (rule 6): `R5/cause-map.md` (each cause, each of the 10
  proved false and the 16 stuck with its route, and "The two roads"),
  `R5/next-edition.md`, LawsCheck's list
  (`proofs/Machine/Proofs/LawsCheck.lean`, and `R4/lawscheck-report.md`).
- The frozen core: the id on the first line of `R5/START.md`, written
  `Frozen: <id>`. The cause map says what changed;
  `proofs/Machine/Reached.lean` the one reached state;
  `proofs/Machine/Contract.lean` the judge's contract, proved again on the
  mended core before the freeze, in stage 1 (`R5/contract-report.md`).
- Reports go under `R5/sections/`.

**The road.** The runner reads each section's road from `R5/cause-map.md`,
"The two roads", and writes it into the last column below. The full road
is mend, break, mend, prove. The contract road is `R5/briefs/3-reprove.md`:
the section's proofs are brought back through `Contract.lean`, with no mend
and no breaker. Until the map is on disk the column holds "—".

**Statements said again.** K337, K339, K342 and K343, and K341 by sitting
3's line 6 ("A closed lane takes any voice"; `R5/sitting-3-answers.md`),
are statements to be said again as `R5/cause-map.md` gives them. A section
that holds one of them is on the full road.

**The sixth pass** (`LAWS.md` 943-1005), one line each, with where it falls:

- Law 16, 23, 31, 56 (3rd B, road (b)): the base's first owner sends the
  base's first acts herself, at deploy; her sign-in outcome names the deploy
  until the policy has ever held a sign-in way, a lock that closes once
  (law 23); law 31 says "the id of who signed in" for "person id". Falls in
  D (16, 23) and F (31, 56); read by A's aVerdictReadsOnlyThePersonsItNames
  (16), B's anActComesThroughALiveSignInWay (23), E's
  agentsRunsAndReactionsOnlyBorrow (16), T (56).
- Law 20 (3rd line 6): a closed lane takes any voice, and a voice gains no
  field; a closed lane also takes the narrowing of a permission (K321).
  Falls in D, part 2.
- Law 24 (3rd line 7): the right to give reaches named parties; only an
  owner gives to everyone. Falls in E; read by F and T.
- Law 39 (3rd line 2): `:based-on` holds pairs of an id and a whole number,
  per act, and nothing else; "points inside the part" is dropped. Falls in
  G; read by B's aTakenRowMeetsEveryRule, C's
  aRuleRefusesOnlyARowOfItsOwnPart, U.
- Law 47 (3rd A, K318): the writer of bytes an agent uploads is the person
  whose agent it is; a run's bytes stay with the person at the root of its
  lend. Falls in I.
- Law 49 (3rd line 3): ceilings set for about a tenth of a second a thing,
  never lowered while an edition that took more is read. Falls in J.
- Law 53 (3rd line 4): inside what a voice agrees to, an act's own items are
  named by their place. Falls in D, parts 1 and 3; read by F, G, I, J, T.
- Law 57: "one person's record" for "one person's keys". Falls in G; read
  by A and F.
- Section K (3rd C2, the readers' copy later) and section L (3rd C1, 32
  tasks; 3rd line 5, a lane's size numbers later, as data): no section's
  statements. S's line of section L (634-635) did not change.

## The table

**F** proved false, **S** stuck, as `LawsCheck.lean` lists them; every other
statement is proved on edition 3.

| X | Laws (`LAWS.md` lines) | Statements | Run 4's proof files (`Ed3/`) | False: ledger row, whose mend | Sixth pass | Run 4's rows | Road (the cause map's) |
|---|---|---|---|---|---|---|---|
| `A_Record` | 1-4 (71-84); its statements also cite 7 (96-101), 16 (173-177), 54 (120-136), 57 (451-455) | everyJudgedActIsKept, theStateIsAFoldOfTheTakenActs, aTakenActWritesOnlyAtItsOnePlace, anActIsJudgedAtTheLaterOfItsStampAndItsPlace, anActInTheBaseIsJudgedAtItsOwnPosition, aVerdictReadsTheBaseAtItsJudgingPoint, aVerdictReadsOnlyThePersonsItNames, aSecondRunGivesTheSameTables, aResendChangesNothing | `A_Record_Proofs`, `3` (`A_Record_Proofs2` is on disk, not imported by LawsCheck) | none | none of 1-4; cites 57 (aTakenActWritesOnlyAtItsOnePlace, anActIsJudgedAtTheLaterOfItsStampAndItsPlace), 16 (aVerdictReadsOnlyThePersonsItNames) | K335; by its laws K324, K330, K344, K345 | — |
| `B_Judging` | 5-9, 54, 59 (88-149; law 10 removed, 113-116) | theBaseJudgesAnActByItsNewestPolicy, anActComesThroughALiveSignInWay, aTakenRowMeetsEveryRule, aTakenWriteIsWithinTheLimitInForce **S**, aGlobalRuleLooksOnlyAtTheAct, anIdComesFromItsSenderAndItsCause, nobodyElseUsesHerIds, anIdIsMadeForItsLane, aBasePointCountsTheActsThatChangeThePolicy, anActStandsOnlyOnRightsSheHolds, aVerdictReadsHerStandingOnlyFromTheIdsItNames **F** | `B_Judging_Proofs`, `2` | aVerdictReadsHerStandingOnlyFromTheIdsItNames (`B_Judging.Break.…_false`): K338, core | none of B's; cites 23 (anActComesThroughALiveSignInWay), 39 (aTakenRowMeetsEveryRule) | K332, K333, K338, K344, K350; by its laws K316, K317, K324, K327, K328, K329, K346-K348 | — |
| `C_StoredCode` | 6 (94-95), 11-15 (153-169) | aRunWithinItsBudgetEnds, aRunCostsNoMoreThanItsBudget, aRunGivesTheSameValueEveryTime, aLaterEditionRunsOldCodeTheSame, aStoredRuleCanOnlyRefuse **S**, aRuleRefusesOnlyARowOfItsOwnPart, aRuleReadsItsPartThroughWhatTheSenderMaySee | `C_StoredCode_Proofs`, `2` | none | cites 39 (aRuleRefusesOnlyARowOfItsOwnPart) | K333; the interpreters stay off the core (K274, K278, later) | — |
| `D_Owners` | 16-23 (173-266), 52 (270-280), 53 (284-302), 55 (303-316); all of D is 171-316 | 31, in three parts below; **F** 4, **S** 5 | `D_Owners_Part{1,2,3}_Proofs`, `2`; `D_Owners_Proofs3`, `D_Owners_Stuck`, `D_Owners_Stuck2`, `Stuck_Proofs`, `Stuck_Proofs2` | anActThatTakesTPassesInOneWay: K343, statement (by kind; the core's half the arbiter's); aVoiceIsUsedUpByTheActItLetsThrough: K339, statement; whatAClosedLaneTakes: K341, core (said again by line 6); aClosedLaneStaysReadable: K342, statement | 16, 20, 23, 53 (the parts below say which statements) | K323, K339, K341, K342, K343; by its laws K316, K319, K321, K322, K324, K326, K327, K345-K349 | — |
| `E_Permissions` | 24-29 (320-352), 50 (513-516); onlyAnOwnerSets… also cites 52 (270-280) | passingARightToAPersonNeedsTheRightToGive, agentsRunsAndReactionsOnlyBorrow, anOwnerHoldsEveryPartOfHerLane, aPermissionIsEndedByOneOfFour, eachOfTheFourCanEndAPermission, whoMayEndAPermissionMaySeeIt, aPermissionIsSeenByTheSameFour, anOwnershipIsEndedOnlyByAnOwnerAct, aPermissionIsOnOnePartAndGivesWhatItSays, aPermissionKeepsWhoGaveItAndWhatFrom, aNarrowingKeepsTheIdAndCapsWhatWasLent **S**, whoMaySee, aWriteNeedsTheRightToWrite, onlyAnOwnerSetsARuleALimitOrASetting | `E_Permissions_Proofs`, `2` | none | 24 (passingARightToAPersonNeedsTheRightToGive); cites 16 (agentsRunsAndReactionsOnlyBorrow) | K329, K330, K350; by its laws K317, K319, K321, K322, K334 | — |
| `F_Identity` | 30-33 (356-378), 56 (382-390), 60 (394-410), 58 (521-529) | everyActOnTheFixedPathIsSigned, anActOnHerKeysIsSigned, anActOnAPartOrThePolicyIsUnsigned **S**, severalKeysAreOneVoice, anOwnerCountsOnce **S**, aRevokedKeyStopsWorkingWithinTheDoorsLag, theBasesRecordIsItsLinesPolicy, everyKindSitsWhereTheTableSays, noRightReachesThePolicyOrAPersonsRecord **S**, onlyAPersonAddsAKeyForHerself, onlyAPersonSaysWhoseAgentIsHers, anAgentIsOnePersonsAgent, aLendToAnAgentNotHersNeedsTheRightToGive | `F_Identity_Proofs`, `2`, `3` | none | 31, 56: everyActOnTheFixedPathIsSigned (53, 56), theBasesRecordIsItsLinesPolicy (56), onlyAPersonAddsAKeyForHerself (56), everyKindSitsWhereTheTableSays (24, 56, 57), noRightReachesThePolicyOrAPersonsRecord (24, 56), aLendToAnAgentNotHersNeedsTheRightToGive (24) | by its laws K320, K325, K326, K335, K349 | — |
| `G_PartsReading` | 34-40 (414-447), 57 (451-455) | aPartIsServedWholeToThoseWhoMaySeeIt, readersWithTheSameClearanceSeeTheSame, aReadOfAPastPointNeedsSeeNow, aReadThroughLayersServesOnlyWhatSheMaySee, aVerdictNeverReadsThroughLayers **S**, theLayersOfARead, aRowHasThreeStates, replacesNamesARowOfItsCellAndNeedsSee, aStaleWriteIsRefusedByDefault, aWriteThatNamesNoRowIsTaken, withoutReplacesBothWritesAreKept, theCodeDoesNotCheckBasedOn, aReceiptIsReadByItsSenderAndTheOwners, herReceiptCarriesThePointSheWasJudgedAt, whatJudgesAWriterIsHersToLearn, anActHasOnePlace | `G_PartsReading_Proofs`, `2` | none | 39: replacesNamesARowOfItsCellAndNeedsSee, aStaleWriteIsRefusedByDefault, aWriteThatNamesNoRowIsTaken, withoutReplacesBothWritesAreKept, theCodeDoesNotCheckBasedOn (39, 53); 57: aPartIsServedWholeToThoseWhoMaySeeIt, aReadOfAPastPointNeedsSeeNow, anActHasOnePlace | K333; by its laws K317, K327, K336, K348 | — |
| `H_Reactions` | 41-45 (459-483) | aPersonIsNeverHeldBack, oneCountAppliesToEveryParty **F**, aChainOfLendsHasAMaximum, storedCodeWritesOnlyWhereItsCauseSat **S** | `H_Reactions_Proofs`, `2` | oneCountAppliesToEveryParty (`H_Reactions2.…_false`): K340, core | none | K340; by its laws K318, K336, K344, K347, K349 | — |
| `I_Beside` | 46-48 (487-503) | readingBytesNeedsSee, aHoldIsMadeOnlyByUploading **S**, bytesAreKeptOnlyForATakenUpload, erasingOneHoldRemovesNoOther, bytesAndAVaultEntryAreErasedByTheirPersonOrByT **S** | `I_Beside_Proofs` | none | 47: aHoldIsMadeOnlyByUploading, erasingOneHoldRemovesNoOther; cites 53 (bytesAndAVaultEntryAreErasedByTheirPersonOrByT) | K331; K318 (his, answered by 3rd A) | — |
| `J_Limits` | 49-51 (507-517), 58 (521-529) | anActOverTheCeilingIsRefused, aSettingAboveTheCapIsKept **S**, theCodeHoldsNoLifetimeTotal **F** | `J_Limits_Proofs`, `2`, `3` | theCodeHoldsNoLifetimeTotal (`J_Limits.…_false`): K334, core (the tables' `countHeld`) | 49: anActOverTheCeilingIsRefused; cites 53 (aSettingAboveTheCapIsKept) | K334 | — |
| `S_DualSilence` | 17 (178-198), 18 (199-209), 21 (230-250); section L, "who could then block every change" (634-635) | whoCanBlock, theBlockersOfWeightsAreANumber, theBlockersOfTheBlockersAreTheWinners, vetoesAreKeptByARemoval, removingTwoSetsIsRemovingTheirUnion | `S_DualSilence_Proofs` | none | none | by its laws K316, K319, K323, K349 | — |
| `T_NonEscalation` | 17 (178-198), 21 (230-250), 22 (251-255), 24 (320-326), 32 (365-376), 52 (270-280), 53 (284-302), 56 (382-390) | nonEscalation **F** | `T_NonEscalation_Proofs`, `2` | nonEscalation (`T_NonEscalation2.…_false`): K337, statement (part 1 said of `Table.v5.idsOf a`) | 24, 53, 56 (nonEscalation reads all three) | K337; by its laws K320, K324, K325, K346-K348 | — |
| `U_NonInterference` | 7 (96-101), 13 (159-164), 35 (416-417), 36 (418-424), 39 (432-443), 40 (444-447), 43 (466-473), 45 (478-483), 46 (487-494); 54 (120-136), 59 (140-149) | nonInterference **F**, nonInterferenceForNamesNotHidden **F** | `U_NonInterference_Proofs` | both (`U_NonInterference.…_false`): K336, core (`Line.seenBy` / `actRoot`; the arbiter's) | 39 (nonInterference) | K336; by its laws K328, K332, K348 | — |

"Run 4's rows" are of `R3/ledger.md`, K316 to K350 (row K*n* at line
41 + *n*): first the rows that name the section, its statements or its
prover; then, "by its laws", rows whose laws fall in the section. The
statements a section "cites" are read from the doc comments of
`Laws/X.lean`.

Count: 9 + 11 + 7 + 31 + 14 + 13 + 16 + 4 + 5 + 3 + 5 + 1 + 2 = 121, as
`LawsCheck.lean` names; proved 95, proved false 10, stuck 16
(`LawsCheck.lean`, which is the authority; `R4/lawscheck-report.md` holds
an earlier count of 20 stuck). Proved, by section: A 9, B 9, C 6, D 22,
E 13, F 10, G 15, H 2, I 3, J 1, S 5, T 0, U 0.

## D's owner statements, in three parts

The mend, break and second mend take D whole. Its proving runs in three
parts, each a prover of its own (`3-prove.md` or `3-reprove.md`, "Section:
D_Owners, part N"); D's five stuck go to the stuck tier, not to a part.

| Part | Laws | `Laws/D_Owners.lean` lines (now) | Statements | Run 4's proof files |
|---|---|---|---|---|
| 1 | 16, 17, 18, 53 | 18-266 | aWellMadeStateStaysWellMade **S**, onlyAPersonIsAnOwner, everyWeightIsAtLeastOne, theOwnerStateSaysWhoOwns **S**, theOwnerStateIsWhatTheActSays, onlyAnOwnerActChangesTheOwnerState, anActThatTakesTPassesInOneWay **F**, aVoiceIsUsedUpByTheActItLetsThrough **F**, aVoiceIsItsOwnersOwnAct, onlyItsOwnerTakesAVoiceBack, herVoiceIsTakenBack, anOwnerActIsJudgedByTheStateItLeaves **S** | `D_Owners_Part1_Proofs`, `2`; `D_Owners_Stuck2` (aVoiceIsItsOwnersOwnAct); `D_Owners_Proofs3` (the first half of anOwnerActIsJudgedByTheStateItLeaves, `_taken`) |
| 2 | 19, 20 | 267-388 | aLimitAppliesOnlyToWritesAndGives, onlyTheMakingOfALaneIsJudgedByThePolicy, whatOnlyTakesAwayIsAtLevelZero, theBaseNeverCloses, aClosedLaneStaysClosed, whatAClosedLaneTakes **F**, aClosedLaneStaysReadable **F**, aRemovalBySilenceIsTaken **S** | `D_Owners_Part2_Proofs`, `2` |
| 3 | 21, 23, 55 | 389-600 | aRemovalWithoutTheVoicesRestsOnSilence, onlyAnOwnerChallengesAnother, anOwnerMayChallengeAnother, aSecondChallengeChangesNothing, herAnswerStopsHerClock, anIAmHereIsTakenWhileSheOwns **S**, noSetOfOwnersGainsByAShorterTimer, systemOwnsNothingAndWritesNoFact, whoMayMakeALaneIsThePolicys, aPersonWhoHasSignedInMakesALane, aLaneIsMadeOnce | `D_Owners_Part3_Proofs`, `2`; `D_Owners_Stuck` (anOwnerMayChallengeAnother, aPersonWhoHasSignedInMakesALane); `Stuck_Proofs` (whoMayMakeALaneIsThePolicys, systemOwnsNothingAndWritesNoFact); `Stuck_Proofs2` (aSecondChallengeChangesNothing) |

Sixth-pass laws by part: part 1 reads 16 (onlyAPersonIsAnOwner,
aWellMadeStateStaysWellMade, anOwnerActIsJudgedByTheStateItLeaves) and 53
(theOwnerStateIsWhatTheActSays, anActThatTakesTPassesInOneWay, the four
voice statements, anOwnerActIsJudgedByTheStateItLeaves); part 2 reads 20
(whatOnlyTakesAwayIsAtLevelZero, theBaseNeverCloses, aClosedLaneStaysClosed,
whatAClosedLaneTakes, aClosedLaneStaysReadable, aRemovalBySilenceIsTaken);
part 3 reads 23 (systemOwnsNothingAndWritesNoFact), 16
(aPersonWhoHasSignedInMakesALane) and 53 (herAnswerStopsHerClock).

A statement the mender adds goes to the part of its law.

## The sixteen stuck

They go to the stuck tier, `R5/briefs/3-stuck.md` (opus at max, then fable
once), not to a section's prover, unless `R5/cause-map.md` routes one
elsewhere. Each reason is `LawsCheck.lean`'s, shortened. By change 6, one
whose proof died by evaluation is not tried the same way again.

- B `aTakenWriteIsWithinTheLimitInForce`: found false at a reached base
  line by `#eval` only (a base act is stamped at `b.length`; a later point
  makes the record read another policy); the theorem was killed for memory
  (K344). Change 6: through the contract or an invariant.
- C `aStoredRuleCanOnlyRefuse`: first half not closed (second proved as
  `_global`); needs that every lend chain ends within the line's length,
  then a congruence of judge over `started ++ [rule]`; no counterexample in
  90,576 cases.
- D `anOwnerActIsJudgedByTheStateItLeaves`: first half proved
  (`D_Owners3.…_taken`); second half not closed: a full positive Backed
  (startBacked of the owner state by `.winning`, endBacked of each ended
  ownership, ownership starts by `.ownerAct`).
- D `aWellMadeStateStaysWellMade`: not begun; needs `ownersAsSaid` of every
  reached state and what a taken act keeps of `State.sound`;
  `everyReachedStateIsWellMade` is not proved.
- D `aRemovalBySilenceIsTaken`: not closed; the same full positive Backed
  plus `levelAt 0` through `restsOnSilence`.
- D `theOwnerStateSaysWhoOwns`: not closed; the invariant `ownersAsSaid` by
  `reached_of_step` (`statesHoldOwners_reached` is its first part).
- D `anIAmHereIsTakenWhileSheOwns`: not begun; a full positive verdict
  (liveWith, Backed, refuser none at level 0).
- E `aNarrowingKeepsTheIdAndCapsWhatWasLent`: not written; clauses 3 and 4
  need three invariants (distinct ids, a hanging item's src found earlier,
  a lend's right on its source's part); no counterexample seen.
- F `anOwnerCountsOnce`: not written; first half weighted by membership,
  and a congruence of the judge under dropping one voice id from
  `standsOn`.
- F `anActOnAPartOrThePolicyIsUnsigned`: not begun; `signed` is read in
  payloadOk's voice case; needs that an unmade reached line holds no
  ownership.
- F `noRightReachesThePolicyOrAPersonsRecord`: not written; the same
  congruence with a filtered `standsOn`, and the first half (`rightOn`).
- G `aVerdictNeverReadsThroughLayers`: first conjunct not closed (second
  proved as `_2`); needs the congruence of judge over `started ++ extra`
  and that no lend hangs in a cycle at a reached state (fuel); no break in
  19,440 rows.
- H `storedCodeWritesOnlyWhereItsCauseSat`: not begun after neon's mend; a
  reached-state invariant (a release hangs, its giver is a person, its src
  an item of hers in no slot), `chainLive` monotone in fuel, and `causeOk`
  for the held cause.
- I `aHoldIsMadeOnlyByUploading`: not closed; needs that the top of every
  lend chain is a person's item and a draft's roots are the agent's makers.
- I `bytesAndAVaultEntryAreErasedByTheirPersonOrByT`: not begun, looks
  true; needs five facts about voices, seats, bySilence and votersOf.
- J `aSettingAboveTheCapIsKept`: points 1, 2, 4 and 5 proved; point 3
  (numbers are not read) needs the judge carried through an act whose
  starts differ only in `.num` payloads; believed true.

By section: B 1, C 1, D 5, E 1, F 3, G 1, H 1, I 2, J 1.

## The ten pipelines

The names as the workflow passes them: `A_Record`, `B_Judging`,
`C_StoredCode`, `D_Owners`, `E_Permissions`, `F_Identity`,
`G_PartsReading`, `H_Reactions+I_Beside`, `S_DualSilence+J_Limits`,
`T_NonEscalation+U_NonInterference`. A session given two sections does
each in turn and writes a report for each. A pipeline of two sections takes
the full road if either of its sections does.

Agents at the worst case, with every section on the full road: nine
pipelines of five steps (mend, break, mend again, prove 1, prove 2) 45; D's
mend, break and mend again 3; D's three parts, two tiers each, 6; the stuck
tier, opus at max then fable once, 2; the older 75, two tiers, 2. That is
58. The contract is proved in stage 1 and is not in the workflow. A
pipeline on the contract road takes two (reprove tier 1 and tier 2), and D
on it takes its three parts' two tiers, 6, with no mend or breaker; with
every section on it the count is 9 × 2 + 6 + 2 + 2 = 28. The roads are not
known yet: the runner recounts from `R5/cause-map.md` ("The two roads")
before it starts stage 3. LawsCheck after the workflow is a subagent, not
in it.
