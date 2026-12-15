# LawsCheck, run 3 (stage 2, last)

Count line, from `timeout 900 lake build Machine` (green, 166 jobs):

`74 statements of the laws proved, 33 proved false, 10 stuck, of 117`

`proofs/Machine/Proofs/LawsCheck.lean` imports the run-3 proof files (every `Machine/Proofs/Laws/<X>_Proofs*.lean`; run 2's `AD*`/`EZ*` are no longer imported or built). It finds a statement's proof or its `_false` by type (`S` or `¬ S`) among the modules under `Machine.Proofs.Laws`, because the proof files keep their results in their own namespaces. It fails the build if a statement is neither proved nor listed, if a listed statement has a proof, if a statement with a negation is not listed, if a `_false` theorem is not of type `¬ S`, or if any of them rests on an axiom beyond the three. The statement count (117) is named in the file.

Per section, proved / proved false / stuck (117 = 8+9+7+31+14+12+16+4+5+3+5+1+2):

- A_Record 8 / 0 / 0 (`aVerdictReadsOnlyThePersonsItNames` proved in the third try, of a reached state)
- B_Judging 5 / 4 / 0
- C_StoredCode 6 / 1 / 0
- D_Owners 15 / 9 / 7
- E_Permissions 8 / 6 / 0
- F_Identity 7 / 4 / 1
- G_PartsReading 12 / 2 / 2
- H_Reactions 2 / 2 / 0
- I_Beside 3 / 2 / 0
- J_Limits 3 / 0 / 0
- S_DualSilence 5 / 0 / 0
- T_NonEscalation 0 / 1 / 0
- U_NonInterference 0 / 2 / 0

Stuck (10), reason in one line, each from its section's last prove report:

- `anOwnerMayChallengeAnother` (D): not begun; needs a full positive verdict (liveWith, Backed, startBacked, refuser at level 0).
- `aPersonWhoHasSignedInMakesALane` (D): not begun (out of rounds); the full unfolding of judge, payloadOk, lawfulState, mayMake, mustSign; no counterexample seen.
- `anOwnerActIsJudgedByTheStateItLeaves` (D): not begun; unrolling of `herVoiceIsTakenBack` with starts.
- `anActThatTakesTPassesInOneWay` (D): not begun; needs reachedLane unrolled, tBacked/citedVoices, the standsOnHandOf exclusion.
- `aRemovalBySilenceIsTaken` (D): not begun beyond reading; full positive verdict, levelAt 0, tBacked from votedAsSaid, lawfulState.
- `theOwnerStateSaysWhoOwns` (D): not begun; needs the whole-core invariant `ownersAsSaid` over every taken act.
- `aVoiceIsItsOwnersOwnAct` (D): looked at, not written; needs an owner-state-exists invariant, `stands o.id` in a draft lane (possible break, not probed), the lent chain.
- `anOwnerCountsOnce` (F): second conjunct not closed; dropping a voice must leave liveWith, tBacked, refuser unchanged; may fail on an unplaced state.
- `theCodeDoesNotCheckBasedOn` (G): not started (budget); looks true; run 2's `contentOf` congruence to be redone.
- `aVerdictNeverReadsThroughLayers` (G): first conjunct not closed (a cyclic-hang state breaks it, fuel reads `started.length`); second conjunct proved.

Proved false (33): each is listed in LawsCheck with its theorem; the reasons are in the prove reports. B: anActStandsOnlyOnRightsSheHolds, aTakenWriteIsWithinTheLimitInForce, aVerdictReadsHerStandingOnlyFromTheIdsItNames, anActComesThroughALiveSignInWay. C: aStoredRuleCanOnlyRefuse. D: herAnswerStopsHerClock, aSecondChallengeChangesNothing, aWellMadeStateStaysWellMade, aLimitAppliesOnlyToWritesAndGives, whoMayMakeALaneIsThePolicys, aVoiceIsUsedUpByTheActItLetsThrough, onlyAnOwnerChallengesAnother, whatAClosedLaneTakes, systemOwnsNothingAndWritesNoFact. E: six. F: everyKindSitsWhereTheTableSays, anActOnHerKeysIsSigned, everyActOnTheFixedPathIsSigned, noRightReachesThePolicyOrAPersonsRecord. G: replacesNamesARowOfItsCellAndNeedsSee, aStaleWriteIsRefusedByDefault. H: oneCountAppliesToEveryParty, aChainOfLendsHasAMaximum. I: aHoldIsMadeOnlyByUploading (two negations exist; the `IBeside` one is listed), bytesAndAVaultEntryAreErasedByTheirPersonOrByT. T: nonEscalation. U: nonInterference, nonInterferenceForNamesNotHidden.

Note: run 2's list had six false and no stuck; its `aSecondRunGivesTheSameTables` is now proved (A's normal-form theorem), so it left the list.
