# The thirteen sections: where each one's material is (run 4)

Every brief of stage 3 (`3-section-mend.md`, `3-section-break.md`,
`3-section-remend.md`, `3-prove.md`) runs for one pipeline, named in the
sentence that starts it. `X` below is a section's file name.

Line ranges are of `proofs/LAWS.md` at its fifth pass (879 lines), each
read again at that range on 15 December. A law's range runs from its
number to the line before the next law or heading.

## For every section

- Statements: `proofs/Machine/Laws/X.lean`; pairs:
  `proofs/Machine/LawsPairs/X.lean` (fixtures in `LawsPairs/Fixtures.lean`).
- Run 3's proofs, not built on edition 3, to copy from:
  `proofs/Machine/Proofs/Laws/X_Proofs*.lean`. Run 4's proofs go in new
  files under `proofs/Machine/Proofs/Ed3/` (`3-prove.md` names them).
- Run 3's reports: `R3/sections/X-{mend,break,prove}*.md`, and neon's rows
  in `R3/check-neon-2.md` (grep by name).
- What is known (rule 6): `R4/cause-map.md` (each of the 39 with its cause
  or "the statement"), LawsCheck's list (`R3/lawscheck-report.md`, and
  `proofs/Machine/Proofs/LawsCheck.lean`), `R4/next-edition.md`.
- The frozen core: the commit on "Frozen core:" of `R4/START.md`;
  `R4/mend-report.md` says what changed; `proofs/Machine/Reached.lean` the
  one reached state; `proofs/Machine/Contract.lean` the judge's contract.
- Reports go under `R4/sections/`.

**The nine statement faults of run 3** (rows of `R3/ledger.md`, line 41 +
*n*): K251 (A), K257 (the older 75, not a section here: `3-older.md`), K259
(F), K260 (U), K261 (G), K262 (every section: the reached-state form),
K266 (E, and G), K288 (G), K308 (D and T; with K311). K308's change to
`LawsDefs.lean` (`takesT` reads a lent hand as its hand and the owners'
leave for a new first key; `standsOnHandOf` reads a lend of a hand) is a
cause of stage 1, since that file freezes with the core: D and T then use
`LawsDefs`' definitions and drop their own.

**The fifth pass** (`LAWS.md` 848-879): ids in B, E and F; the one refusal
in B and U (law 59: an item not hers and an item not there get the same
words); and law 3's wording (K250), which falls in A though the opener does
not name it.

## The table

| X | Laws (`LAWS.md` lines) | Statements (LawsCheck at the end of run 3: **F** proved false, **S** stuck) | Run 3's proof files | Faults and fifth pass |
|---|---|---|---|---|
| `A_Record` | 1-4 (61-76); its statements also cite 7 (88-93), 54 (112-128), 57 (422-424) | everyJudgedActIsKept, theStateIsAFoldOfTheTakenActs, aTakenActWritesOnlyAtItsOnePlace, anActIsJudgedAtTheLaterOfItsStampAndItsPlace, aVerdictReadsTheBaseAtItsJudgingPoint, aVerdictReadsOnlyThePersonsItNames, aSecondRunGivesTheSameTables, aResendChangesNothing **F** | `A_Record_Proofs`, `2`, `3`, `4` | K251: law 7's "in the base, an act is judged at its own position in the base's line" has no statement: a new one. K262. Fifth pass: law 3 names the base's record of whose agent an agent is (K250; the core's half K275): aVerdictReadsOnlyThePersonsItNames, aVerdictReadsTheBaseAtItsJudgingPoint. |
| `B_Judging` | 5-9, 54, 59 (78-141; law 10 removed, 105-108) | theBaseJudgesAnActByItsNewestPolicy, anActComesThroughALiveSignInWay **F**, aTakenRowMeetsEveryRule, aTakenWriteIsWithinTheLimitInForce **F**, aGlobalRuleLooksOnlyAtTheAct, anIdComesFromItsSenderAndItsCause, nobodyElseUsesHerIds, anIdIsMadeForItsLane **F**, aBasePointCountsTheActsThatChangeThePolicy, anActStandsOnlyOnRightsSheHolds **F**, aVerdictReadsHerStandingOnlyFromTheIdsItNames **F** (`BaseStart` is a definition: it gives way to `Reached.lean`) | `B_Judging_Proofs`, `2`, `3`, `4` | K262. Fifth pass, ids (law 54: an act's id a hash of sender, lane and pick; an item's a hash of the act's id and its index, the same act again giving the same ids; a lane's and an agent's made the same way): anIdComesFromItsSenderAndItsCause, nobodyElseUsesHerIds, anIdIsMadeForItsLane. The one refusal (law 59): anActStandsOnlyOnRightsSheHolds, aVerdictReadsHerStandingOnlyFromTheIdsItNames (its pending mark is settled: K252, law 59). |
| `C_StoredCode` | 6 (86-87), 11-15 (143-161) | aRunWithinItsBudgetEnds, aRunCostsNoMoreThanItsBudget, aRunGivesTheSameValueEveryTime, aLaterEditionRunsOldCodeTheSame, aStoredRuleCanOnlyRefuse **F**, aRuleRefusesOnlyARowOfItsOwnPart, aRuleReadsItsPartThroughWhatTheSenderMaySee | `C_StoredCode_Proofs`, `2`, `3` | K262: aStoredRuleCanOnlyRefuse is false only at a state no lane reaches (a lend hanging on itself). The four Interp statements stand off the core until the interpreters (K274, later). |
| `D_Owners` | 16-23 (165-246), 52 (250-260), 53 (264-280), 55 (281-294); all of D is 163-294 | 31, in three parts below; **F** 10, **S** 6 | `D_Owners_Proofs`, `2` to `6` (reports `D_Owners-prove-1` to `-6`) | K308 (D's own clause on `takesT` in anActThatTakesTPassesInOneWay; `takesT` in onlyAnOwnerActChangesTheOwnerState). K262 (`reachedLane` gives way to `Reached.lean`; onlyAnOwnerChallengesAnother is false only at a hand-made state). |
| `E_Permissions` | 24-29 (296-327), 50 (478-481); onlyAnOwnerSets… also cites 52 (250-260) | passingARightToAPersonNeedsTheRightToGive **F**, agentsRunsAndReactionsOnlyBorrow **F**, anOwnerHoldsEveryPartOfHerLane, aPermissionIsEndedByOneOfFour **F**, eachOfTheFourCanEndAPermission, whoMayEndAPermissionMaySeeIt, aPermissionIsSeenByTheSameFour **F**, anOwnershipIsEndedOnlyByAnOwnerAct, aPermissionIsOnOnePartAndGivesWhatItSays, aPermissionKeepsWhoGaveItAndWhatFrom, aNarrowingKeepsTheIdAndCapsWhatWasLent **F**, whoMaySee **F**, aWriteNeedsTheRightToWrite **F**, onlyAnOwnerSetsARuleALimitOrASetting | `E_Permissions_Proofs`, `2`, `3` | K266: a cover of one exact act covers that act's id (laws 29, 54): aPermissionIsOnOnePartAndGivesWhatItSays, whoMaySee. K262. Fifth pass, ids (law 26: a permission's id made as law 54 says): aPermissionKeepsWhoGaveItAndWhatFrom, aNarrowingKeepsTheIdAndCapsWhatWasLent. |
| `F_Identity` | 30-33, 56, 60 (329-383), 58 (486-494) | everyActOnTheFixedPathIsSigned **F**, anActOnHerKeysIsSigned **F**, anActOnAPartOrThePolicyIsUnsigned, severalKeysAreOneVoice, anOwnerCountsOnce **F**, aRevokedKeyStopsWorkingWithinTheDoorsLag, theBasesRecordIsItsLinesPolicy, everyKindSitsWhereTheTableSays **F**, noRightReachesThePolicyOrAPersonsRecord **F**, onlyAPersonAddsAKeyForHerself, onlyAPersonSaysWhoseAgentIsHers, anAgentIsOnePersonsAgent **F**, aLendToAnAgentNotHersNeedsTheRightToGive (`ReachedState`, `placedStart` give way to `Reached.lean`) | `F_Identity_Proofs`, `2` to `6` | K259: a lend of a hand to her own agent sits in the policy and is taken (laws 22, 24, 57, 60): everyKindSitsWhereTheTableSays, noRightReachesThePolicyOrAPersonsRecord; their pending marks are settled. K262. Fifth pass, ids (law 60, R1: an agent's id a hash of its person and her pick; a record under an id not made from her refused): onlyAPersonSaysWhoseAgentIsHers, anAgentIsOnePersonsAgent, aLendToAnAgentNotHersNeedsTheRightToGive. |
| `G_PartsReading` | 34-40 (385-418), 57 (422-424) | aPartIsServedWholeToThoseWhoMaySeeIt, readersWithTheSameClearanceSeeTheSame, aReadOfAPastPointNeedsSeeNow, aReadThroughLayersServesOnlyWhatSheMaySee, aVerdictNeverReadsThroughLayers **S**, theLayersOfARead, aRowHasThreeStates, replacesNamesARowOfItsCellAndNeedsSee **F**, aStaleWriteIsRefusedByDefault, aWriteThatNamesNoRowIsTaken, withoutReplacesBothWritesAreKept, theCodeDoesNotCheckBasedOn **S**, aReceiptIsReadByItsSenderAndTheOwners, herReceiptCarriesThePointSheWasJudgedAt, whatJudgesAWriterIsHersToLearn, anActHasOnePlace | `G_PartsReading_Proofs`, `2`, `3`, `4` | K261: aStaleWriteIsRefusedByDefault asks see on the right she stands on (mended after neon in run 3 and proved; keep it so). K288: the digest holds `:based-on` (Q9), so an act with another based-on is another act; theCodeDoesNotCheckBasedOn says so. K266 through `givesExactRight`. K262. |
| `H_Reactions` | 41-45 (426-452) | aPersonIsNeverHeldBack, oneCountAppliesToEveryParty **F**, aChainOfLendsHasAMaximum **F**, storedCodeWritesOnlyWhereItsCauseSat **F** | `H_Reactions_Proofs` | K262. |
| `I_Beside` | 46-48 (454-471) | readingBytesNeedsSee, aHoldIsMadeOnlyByUploading **F**, bytesAreKeptOnlyForATakenUpload, erasingOneHoldRemovesNoOther, bytesAndAVaultEntryAreErasedByTheirPersonOrByT **F** | `I_Beside_Proofs`, `2` | K262. |
| `J_Limits` | 49-51 (473-482), 58 (486-494) | anActOverTheCeilingIsRefused, aSettingAboveTheCapIsKept, theCodeHoldsNoLifetimeTotal | `J_Limits_Proofs`, `2` | K270's statement half (not one of the nine): theCodeHoldsNoLifetimeTotal must refuse a lifetime count as a witness (law 51). K262. |
| `S_DualSilence` | 17 (169-189), 18 (190-200), 21 (218-238); section L, "who could then block every change" (587-588) | whoCanBlock, theBlockersOfWeightsAreANumber, theBlockersOfTheBlockersAreTheWinners, vetoesAreKeptByARemoval, removingTwoSetsIsRemovingTheirUnion (all proved) | `S_DualSilence_Proofs` | None. |
| `T_NonEscalation` | 17 (169-189), 21 (218-238), 22 (239-243), 24 (298-301), 32 (338-349), 52 (250-260), 53 (264-280), 56 (355-363) | nonEscalation **F** (false at the end of run 3 only at a begun state no history reaches) | `T_NonEscalation_Proofs` | K308 with K311: `takesTHere` gives way to `LawsDefs`' `takesT`. K314 (as K262): the begun state agrees with what a history can start. |
| `U_NonInterference` | 7 (88-93), 13 (151-156), 35 (389-390), 36 (391-397), 39 (405-414), 40 (415-418), 43 (435-442), 45 (447-452), 46 (456-463); fifth pass: 54 (112-128), 59 (132-141) | nonInterference **F**, nonInterferenceForNamesNotHidden **F** | `U_NonInterference_Proofs`, `2` | K260: the hypothesis holds `sent` equal (law 36: the senders of the fixed path's taken acts judge her, so they are not hidden). K268 is stage 1's (`State.hides` reads the record's count; U's local definitions fold back into `LawsDefs`). Fifth pass, the one refusal and opaque item ids: a verdict never says that another's item exists. |

Count: 8 + 11 + 7 + 31 + 14 + 13 + 16 + 4 + 5 + 3 + 5 + 1 + 2 = 120; proved
false 39, stuck 8 (`R3/lawscheck-report.md`).

## D's owner statements, in three parts

The mend, break and second mend take D whole. Its proving runs in three
parts, each a prover of its own (`3-prove.md`, "Section: D_Owners, part
N"); the six stuck go to `3-D-stuck.md`, not to a part.

| Part | Laws | `Laws/D_Owners.lean` lines (end of run 3) | Statements |
|---|---|---|---|
| 1 | 16, 17, 18, 53 | 17-261 | aWellMadeStateStaysWellMade **F**, onlyAPersonIsAnOwner, everyWeightIsAtLeastOne, theOwnerStateSaysWhoOwns **S**, theOwnerStateIsWhatTheActSays, onlyAnOwnerActChangesTheOwnerState, anActThatTakesTPassesInOneWay **F**, aVoiceIsUsedUpByTheActItLetsThrough **F**, aVoiceIsItsOwnersOwnAct **S**, onlyItsOwnerTakesAVoiceBack, herVoiceIsTakenBack, anOwnerActIsJudgedByTheStateItLeaves **S** |
| 2 | 19, 20 | 262-388 | aLimitAppliesOnlyToWritesAndGives **F**, onlyTheMakingOfALaneIsJudgedByThePolicy, whatOnlyTakesAwayIsAtLevelZero, theBaseNeverCloses, aClosedLaneStaysClosed, whatAClosedLaneTakes **F**, aClosedLaneStaysReadable, aRemovalBySilenceIsTaken **S** |
| 3 | 21, 23, 55 | 389-602 | aRemovalWithoutTheVoicesRestsOnSilence, onlyAnOwnerChallengesAnother **F**, anOwnerMayChallengeAnother **S**, aSecondChallengeChangesNothing **F**, herAnswerStopsHerClock **F**, anIAmHereIsTakenWhileSheOwns, noSetOfOwnersGainsByAShorterTimer, systemOwnsNothingAndWritesNoFact **F**, whoMayMakeALaneIsThePolicys **F**, aPersonWhoHasSignedInMakesALane **S**, aLaneIsMadeOnce |

A statement the mender adds goes to the part of its law.

**D's six stuck**, each with its reason from `R3/lawscheck-report.md`:

- `anOwnerMayChallengeAnother`: not begun; needs a full positive verdict
  (liveWith, Backed, startBacked, refuser at level 0).
- `aPersonWhoHasSignedInMakesALane`: not begun (out of rounds); a full
  unfolding of judge, payloadOk, lawfulState, mayMake, mustSign; no
  counterexample seen.
- `anOwnerActIsJudgedByTheStateItLeaves`: not closed; probes all taken, no
  counterexample; a full positive Backed is left (prove 6).
- `aRemovalBySilenceIsTaken`: not closed, no counterexample; the same
  positive Backed plus levelAt 0 through restsOnSilence (prove 6).
- `theOwnerStateSaysWhoOwns`: not begun; needs the whole-core invariant
  `ownersAsSaid` over every taken act.
- `aVoiceIsItsOwnersOwnAct`: looked at, not written; needs an
  owner-state-exists invariant, `stands o.id` in a draft lane, the lent
  chain.

**G's two stuck** go to G's prover, with their reasons:

- `theCodeDoesNotCheckBasedOn`: not started (budget); looks true; run 2's
  `contentOf` congruence to be redone through liveWith/Backed/refuser.
- `aVerdictNeverReadsThroughLayers`: first conjunct not closed, no break
  found; needs the congruence over `started ++ extra` and acyclic fuel;
  second conjunct proved.

## The ten pipelines

The names as the workflow passes them: `A_Record`, `B_Judging`,
`C_StoredCode`, `D_Owners`, `E_Permissions`, `F_Identity`,
`G_PartsReading`, `H_Reactions+I_Beside`, `S_DualSilence+J_Limits`,
`T_NonEscalation+U_NonInterference`. A session given two sections does
each in turn and writes a report for each.

Agents at the worst case, as these briefs set the steps: nine pipelines of
five steps (mend, break, mend again, prove 1, prove 2) 45; D's mend, break
and mend again 3; D's three parts, two tiers each, 6; the contract 1; D's
six stuck, two tiers, 2; the older 75, two tiers, 2. That is 59.
LawsCheck after the workflow is a subagent, not in it.
