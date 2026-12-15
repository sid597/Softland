# LawsCheck on edition 3 (run 4, stage 3, after the workflow)

**Count line** (printed by `timeout 1800 lake build Machine` from `proofs/`, "Build completed successfully (154 jobs)"):
`91 statements of the laws proved, 10 proved false, 20 stuck, of 121`.
121, not 120: the sections added statements. LawsCheck reads `Machine.Proofs.Ed3` (30 files imported), finds each proof by its type, and fails the build on any statement that is neither proved, proved false nor listed. Run 3's files are untouched.

**What Machine no longer builds.** Run 3's `Machine/Proofs/Laws/*.lean` (59 files, ADClock .. U_NonInterference_Proofs2) were pulled in only by LawsCheck; no longer imported. Not built on edition 3, because the build was red beyond them, and `Machine.lean` has these imports commented out (the older 75; none of these is a proof of run 4): `Grounding` (killed, exit 137, 44 GB resident alone, with `lake build Machine.Proofs.Grounding` and `lake env lean`), `Findings` (2 errors: omega at :59, kernel timeout at :167), and so `Mend`, `Timed`, `CleanEnd`, `ThirdPass`, **`Check`** (the older 75's check, which needs them). **`Check` therefore prints no count and is not green**: the older-75 tier of stage 3 did not finish (`R4/older-report.md`). Only LawsCheck prints a count. To undo: remove the `--` in `proofs/Machine.lean`. `Basic`, `Shape`, `Silence`, `Chains`, `Floor`, `Found` still build.

## Per section (proved / proved false / stuck)
A 9/0/0 · B 9/1/1 · C 6/0/1 · D 19/4/8 · E 13/0/1 · F 9/0/4 · G 15/0/1 · H 2/1/1 · I 3/0/2 · J 1/1/1 · S 5/0/0 · T 0/1/0 · U 0/2/0 (sums 91/10/20).

## Proved false (10; each at a state a lane reaches; the theorem is in `Machine.Proofs.Ed3.`)
B `B_Judging.Break.aVerdictReadsHerStandingOnlyFromTheIdsItNames_false` · D `D_Owners_Part22.aClosedLaneStaysReadable_false`, `D_Owners_Part22.whatAClosedLaneTakes_false`, `D_Owners_Part12.Close.anActThatTakesTPassesInOneWay_false`, `D_Owners_Part1.Voice.aVoiceIsUsedUpByTheActItLetsThrough_false` · H `H_Reactions2.oneCountAppliesToEveryParty_false` · J `J_Limits.theCodeHoldsNoLifetimeTotal_false` · T `T_NonEscalation2.nonEscalation_false` · U `U_NonInterference.nonInterference_false`, `U_NonInterference.nonInterferenceForNamesNotHidden_false`.

## Stuck (20; reasons as the prove reports give them, shortened)
- B aTakenWriteIsWithinTheLimitInForce: found false at a reached base line by `#eval` only (a base act is stamped at b.length); the `_false` theorem was killed for memory.
- C aStoredRuleCanOnlyRefuse: first half; needs "every lend chain ends within the line's length" then a congruence of judge over `started ++ [rule]`.
- D anOwnerActIsJudgedByTheStateItLeaves, aRemovalBySilenceIsTaken: a full positive Backed is left (startBacked by `.winning`, endBacked, `.ownerAct` starts; removal also levelAt 0 through restsOnSilence).
- D aSecondChallengeChangesNothing: needs "every fixed-path item is stamped at or before the line's reached point".
- D aWellMadeStateStaysWellMade, theOwnerStateSaysWhoOwns: need `ownersAsSaid` / `everyReachedStateIsWellMade` of reached states (not proved).
- D whoMayMakeALaneIsThePolicys: needs "every party of makers in a reached base is a person or an agent". anIAmHereIsTakenWhileSheOwns: full positive verdict, not begun. systemOwnsNothingAndWritesNoFact: needs no :system holder of an ownership/voice and the src chain of a lend.
- E aNarrowingKeepsTheIdAndCapsWhatWasLent: clauses 3, 4 need three invariants (distinct ids, hanging src earlier, lend's right on its source's part).
- F everyKindSitsWhereTheTableSays: per-kind `placed`, a release's source on a part. anOwnerCountsOnce, noRightReachesThePolicyOrAPersonsRecord: congruence of the judge under a shorter `standsOn`. anActOnAPartOrThePolicyIsUnsigned: needs "an unmade reached line holds no ownership".
- G aVerdictNeverReadsThroughLayers: first conjunct; needs congruence over `started ++ extra` and no lend cycle at a reached state (fuel).
- H storedCodeWritesOnlyWhereItsCauseSat: needs an invariant over every release of a reached state.
- I aHoldIsMadeOnlyByUploading: needs "the top of every lend chain is a person's item" and the draft's roots. bytesAndAVaultEntryAreErasedByTheirPersonOrByT: five voice/seat facts; looks true.
- J aSettingAboveTheCapIsKept: points 1, 2, 4, 5 proved as named pieces; point 3 (numbers not read) needs the judge carried through `.num` payloads.

## The three counts
**Rule 1** (read from the cause map's table of 39, joined to LawsCheck's result; "now proved" = a proof of the statement, as said now, in Ed3). 18 of the 39 are proved, 8 are proved false again, 13 are stuck (aTakenWriteIsWithinTheLimitInForce is among the 13, false by `#eval`). By cause, proved of the statements it was to turn:
C1 2 of 2 · C2 1 of 2 (aChainOfLendsHasAMaximum; aWellMadeStateStaysWellMade stuck) · C3 4 of 6 (false: anActThatTakesTPassesInOneWay; stuck: bytesAndAVault...) · C4 1 of 2 (the other false) · C6 1 of 2 (systemOwnsNothing... stuck) · C7 2 of 2 · C8 1 of 1 · C9 1 of 2 (aNarrowing... stuck) · C10 0 of 1 (stuck) · C11 1 of 1 · C12 0 of 3 (two false, one stuck) · C13 0 of 2 (one false, one stuck) · C14 1 of 2 (whatAClosedLaneTakes false) · C15 1 of 1 · C16 1 of 2 (aVoiceIsUsedUp... false) · the statement (8) 1 of 8 (onlyAnOwnerChallengesAnother proved; nonEscalation false; six stuck). C5 and C17 to C24 turned none of the 39.

**Rule 4** (proved false only at a state no lane reaches): **0 of 10.** Each of the ten reports a history reached by `ReachedLane` / `ReachedWhole` or the base's run (prove reports of B, D1, D2, H, J, T, U); the one found false by `#eval` (aTakenWriteIsWithinTheLimitInForce) is also at a reached base line.

**Rule 5** (a proof uses a constant of `Machine.Contract`), counted in Lean: `.lake/scratch/lawscheck/rule5.lean`, a `run_cmd` that walks each of the 91 proofs' constants (type and value) through every constant of `Machine.Proofs.Ed3` they use and asks whether any is defined in module `Machine.Contract` (theorem or def). **73 of 91 (80%)**; 50 use one directly in the theorem's own term, 73 directly or through a lemma of its own proof file (the same 73 when any Ed3 lemma counts). The 18 that do not: 5 of S (families only), 4 of C (run budget), 6 of G (reads of layers and receipts), and everyJudgedActIsKept, aBasePointCountsTheActsThatChangeThePolicy, aPermissionIsSeenByTheSameFour. With the `idsOf_*` lemmas of the contract not counted (`rule5b.lean`): 68 of 91. The provers' own tallies in their reports are by hand and count `idsOf_*` use as "no" in some files, so they run a little lower; the Lean count is the one to record.

Not green: `Check` (above). Not checked: `Edition3Pairs.lean` prints `info:` lines for two guards at :1475 and :1486 (`Machine.Code.turnMax` and `bytesDigest` unknown, shown as `sorry`); they are infos, not errors, and not mine.
