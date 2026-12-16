# Run 5, stage 3: LawsCheck on edition 4 (`Frozen: 28c5f962`)

From `proofs/`: `timeout 900 lake build Machine`, "Build completed successfully (170 jobs)". Imports: every file of
`Proofs/Ed4/` including `Stuck_Proofs2` (00b621e9); `Ed3/` is on disk, imported by nothing under `Machine`.
`Machine.lean` needed no change (it reached `Ed3` only through LawsCheck).

**LawsCheck:** `98 statements of the laws proved, 9 proved false, 18 stuck, of 125`.
**Check (older 75):** `46 statements proved, 29 stuck or false, of 75` (replayed, `Machine/Proofs/Check.lean:22`).
Every proof rests on propext, Classical.choice, Quot.sound only (LawsCheck fails otherwise).

## Per section (proved / false / stuck)
A 9/0/0 · B 8/0/3 · C 6/0/1 · D 23/0/8 · E 10/5/0 · F 11/1/2 · G 16/0/1 · H 4/0/0 · I 5/0/0 · J 1/1/2 · S 5/0/0 · T 0/0/1 · U 0/2/0.
(Counted by `.lake/scratch/lawscheck5/probe.lean`, type-match of theorems of `Machine.Proofs.Ed4` against each statement.)

## Proved false (9): theorem, then its line of `next-edition.md`
- aPermissionIsEndedByOneOfFour: `E_Permissions2.…_false`, line 27 · aPermissionIsSeenByTheSameFour: `E_Permissions2.…_false`, line 28
- whoMaySee: `E_Permissions2.whoMaySee_false`, line 25 · aNarrowingKeepsTheIdAndCapsWhatWasLent: `E_Permissions2.…_false`, line 39
- aWriteNeedsTheRightToWrite: `E_PermissionsF.…_false`, line 38 · theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay: `F_Identity.…_false`, line 40
- aRaisedCeilingChangesNoVerdictUnderTheOld: `J_Limits.…_false`, line 37 · nonInterference and nonInterferenceForNamesNotHidden: `U_NonInterference.…_false`, line 33
By the lines' own attribution (not judged here): the core's 7 (D6 x5 with U's two, F's deploy test, J's missing release history);
the statement's 2 (aWriteNeeds, "the statement's, not the core's"; aNarrowing, "the core is right").

## Stuck (18), reason and need (full text in LawsCheck's `listed`)
- B: anActStandsOnlyOnRightsSheHolds (probably false/weak by hand, D6/D13; needs a reached history or a mend) · aTakenWriteIsWithinTheLimitInForce (half done; needs 4 invariants) · aVerdictReadsHerStandingOnlyFromTheIdsItNames (needs the judge's congruence over `started ++ [it]`)
- C: aStoredRuleCanOnlyRefuse (needs `whatHangsHangsOnAnEarlierSource Table.v5`, `ancestors _ false` bound, the congruence; tiers 1 and 2 of the stuck tier)
- D: anOwnerActIsJudgedByTheStateItLeaves (needs no-lane-in-reached-base, `wins` by membership, Backed's ten conjuncts) · aRemovalBySilenceIsTaken (same plus `removesBySilence`, level 0, T') · aWellMadeStateStaysWellMade (needs hanging src found, `hangsOnEarlier`, distinct seat persons) · aClosedLaneStaysReadable (needs `whatHangsHangsOnAnEarlierSource`, `stands_end_lanes`) · herAnswerStopsHerClock, aSecondChallengeChangesNothing (need the `sent` step lemma, D14) · anActThatTakesTPassesInOneWay (needs `takesT`->`tBacked`, `ownersAsSaid`, now proved) · systemOwnsNothingAndWritesNoFact (needs the port of Ed3 `Invariants`, ~400 lines)
- F: anOwnerCountsOnce, noRightReachesThePolicyOrAPersonsRecord (need the `standsOn` congruence; the first has a suspected `actRoot` gap)
- G: aVerdictNeverReadsThroughLayers (needs `whatHangsHangsOnAnEarlierSource` and the congruence)
- J: aSettingAboveTheCapIsKept (point 3 `.num` congruence, point 5) · theCodeHoldsNoLifetimeTotal (point 3, induction over `Line.step`)
- T: nonEscalation (parts 1, 3, 4, 5: invariants named in `listed`)
None is listed for memory or time. Tier 2 of the stuck tier proved none of its four (`stuck2.md`); it settled that no global rule or limit refuses an owner act.
One invariant, `whatHangsHangsOnAnEarlierSource Table.v5`, is named by 4 reports (aStoredRuleCanOnlyRefuse, aVerdictNeverReadsThroughLayers, aClosedLaneStaysReadable, aWellMadeStateStaysWellMade).

## Counts the run records
- **Rule 1** (10 false of run 4, by cause): D11 turns 2 (K334 stuck, K340 proved): 1 of 2 proved. D12 turns 2 (K336 both): 0 proved, both proved false by D6 (a cause the map did not name). D13 turns 1 (K338): stuck, 0 of 1. Statement-only restatements 5: K339, K341 proved; K337, K342, K343 stuck: 2 of 5. Total of the 10: 3 proved, 2 proved false, 5 stuck. Of the 16 stuck: D3 unblocks 1 (aHoldIsMadeOnlyByUploading): proved; D10 unblocks 1 (aTakenWrite): stuck. Of all 16: 6 proved (rows 6, 7, 10, 13, 14, 15), 1 proved false (row 8, D7), 9 stuck (rows 1, 2, 3, 4, 5, 9, 11, 12, 16). Counted from the probe's list against `cause-map.md` sections 1, 2.
- **Rule 4:** 0 of 9 proved false only at an unreached state: each report says its history is a reached lane or line (E prove 1, 2; F prove 1; J prove 1 by `#eval` from `Whole.empty`; U prove 1).
- **Rule 5:** 79 of the 98 proved go through `Machine.Contract` (80.6%), counted in Lean (`.lake/scratch/lawscheck5/rule5.lean`: walks each proof's constants through `Machine.Proofs.Ed4` for any constant under `Machine.Contract`; not through `Machine.Proofs.Basic` and the older files). The 19 not: A 1, B 2, C 4, F 1, G 6, S 5. (Stuck_Proofs2 adds no statement.)
- **Change 3:** full road 11 sections (A B D E F G H I J T U), contract road 2 (C, S). Contract road, proofs brought back: C 7 of 7 theorems of run 4 (6 statements proved, the seventh theorem is `aStoredRuleCanOnlyRefuse_global`, half of a stuck one) with no change of statement text, 4 with no mend of their text, 3 through contract lemmas; S 5 of 5 with no change of text, 0 through the contract, none sent to the full road.
- **Change 6:** the 18 stuck above, each with what it needs; none counts for "out of memory or time".
- **Against the targets:** proved false of the core: 7 by the lines' attribution (target 0; not met), 9 proved false in all. Stuck 18 (target under 8; not met).
