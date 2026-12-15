# LawsCheck, run 3 (stage 2, last; redone after neon's round and the arbiter's two statements)

Count line, from `timeout 900 lake build Machine` (green, 178 jobs):

`73 statements of the laws proved, 39 proved false, 8 stuck, of 120`

`proofs/Machine/Proofs/LawsCheck.lean` imports every run-3 proof file (`Machine/Proofs/Laws/<X>_Proofs*.lean`, including B_Judging_Proofs3, D_Owners_Proofs6, F_Identity_Proofs5, G_PartsReading_Proofs4); run 2's `AD*`/`EZ*` are not imported or built. It finds a statement's proof, or its `_false : ¬ S`, by the theorem's type among the modules under `Machine.Proofs.Laws` (the proof files keep their results in their own namespaces). It fails the build if a statement is neither proved nor listed, if a listed statement has a proof, if a statement with a negation is not listed, if a `_false` theorem is not of type `¬ S`, if any rests on an axiom beyond the three, or if the statement count is not 120 (named in the file).

Per section, proved / proved false / stuck (120 = 8+11+7+31+14+13+16+4+5+3+5+1+2):

- A_Record 7 / 1 / 0
- B_Judging 6 / 5 / 0
- C_StoredCode 6 / 1 / 0
- D_Owners 15 / 10 / 6
- E_Permissions 7 / 7 / 0
- F_Identity 7 / 6 / 0
- G_PartsReading 13 / 1 / 2
- H_Reactions 1 / 3 / 0
- I_Beside 3 / 2 / 0
- J_Limits 3 / 0 / 0
- S_DualSilence 5 / 0 / 0
- T_NonEscalation 0 / 1 / 0
- U_NonInterference 0 / 2 / 0

Stuck (8), reason in one line, from the last try in each section's prove report:

- `anOwnerMayChallengeAnother` (D): not begun; needs a full positive verdict (liveWith, Backed, startBacked, refuser at level 0).
- `aPersonWhoHasSignedInMakesALane` (D): not begun (out of rounds); full unfolding of judge, payloadOk, lawfulState, mayMake, mustSign; no counterexample seen.
- `anOwnerActIsJudgedByTheStateItLeaves` (D): not closed; probes all taken, no counterexample; a full positive Backed is left (prove 6).
- `aRemovalBySilenceIsTaken` (D): not closed, no counterexample; the same positive Backed plus levelAt 0 through restsOnSilence (prove 6).
- `theOwnerStateSaysWhoOwns` (D): not begun; needs the whole-core invariant `ownersAsSaid` over every taken act.
- `aVoiceIsItsOwnersOwnAct` (D): looked at, not written; needs an owner-state-exists invariant, `stands o.id` in a draft lane, the lent chain.
- `theCodeDoesNotCheckBasedOn` (G): not started (budget); looks true; run 2's `contentOf` congruence to be redone through liveWith/Backed/refuser.
- `aVerdictNeverReadsThroughLayers` (G): first conjunct not closed, no break found; needs the congruence over `started ++ extra` and acyclic fuel; second conjunct proved.

Proved false (39), each listed in LawsCheck with its theorem. A: aResendChangesNothing. B: anActStandsOnlyOnRightsSheHolds, aTakenWriteIsWithinTheLimitInForce, aVerdictReadsHerStandingOnlyFromTheIdsItNames, anActComesThroughALiveSignInWay, anIdIsMadeForItsLane. C: aStoredRuleCanOnlyRefuse. D: herAnswerStopsHerClock, aSecondChallengeChangesNothing, aWellMadeStateStaysWellMade, aLimitAppliesOnlyToWritesAndGives, anActThatTakesTPassesInOneWay, whoMayMakeALaneIsThePolicys, aVoiceIsUsedUpByTheActItLetsThrough, onlyAnOwnerChallengesAnother, whatAClosedLaneTakes, systemOwnsNothingAndWritesNoFact. E: aPermissionIsEndedByOneOfFour, passingARightToAPersonNeedsTheRightToGive, whoMaySee, agentsRunsAndReactionsOnlyBorrow, aPermissionIsSeenByTheSameFour, aNarrowingKeepsTheIdAndCapsWhatWasLent, aWriteNeedsTheRightToWrite. F: everyKindSitsWhereTheTableSays, anAgentIsOnePersonsAgent, anOwnerCountsOnce, anActOnHerKeysIsSigned, everyActOnTheFixedPathIsSigned, noRightReachesThePolicyOrAPersonsRecord. G: replacesNamesARowOfItsCellAndNeedsSee. H: oneCountAppliesToEveryParty, storedCodeWritesOnlyWhereItsCauseSat, aChainOfLendsHasAMaximum. I: aHoldIsMadeOnlyByUploading (two negations exist; the `IBeside` one is listed), bytesAndAVaultEntryAreErasedByTheirPersonOrByT. T: nonEscalation. U: nonInterference, nonInterferenceForNamesNotHidden (each also has `_clash` or `_bySent` negations; the `_false` one is listed).
