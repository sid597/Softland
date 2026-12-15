# Stage 3, one more tier: the invariants the stuck wait on (fable, high)

**Judge.** From `proofs/`, `timeout 1800 lake build Machine.Proofs.LawsCheck`: "info: Machine/Proofs/LawsCheck.lean:68:0: 93 statements of the laws proved, 10 proved false, 18 stuck, of 121", "Build completed successfully (129 jobs)" (91 / 10 / 20 at e00ad786). `grep -nE "sorry|native_decide|axiom"` on both new files: only each docstring's "No `sorry` …" line. `lake env lean .lake/scratch/stuck-invariants/ax.lean` (`#print axioms` of the two statements and nine invariants; `sys3.lean` for two more): only `propext`, `Classical.choice`, `Quot.sound`. `git diff --stat` on `Core.lean`, `LawsDefs.lean`, `Reached.lean`, `Edition3Pairs.lean`, `Laws/`, `Contract.lean`: empty.

**Files.** New: `proofs/Machine/Proofs/Ed3/Invariants.lean` (1206 lines, `Machine.Proofs.Ed3.Invariants`), `proofs/Machine/Proofs/Ed3/Stuck_Proofs.lean` (329 lines, `Machine.Proofs.Ed3.Stuck`). Changed: `proofs/Machine/Proofs/LawsCheck.lean` (two imports added; the `listed` rows of the two statements closed taken out; nothing else). No statement changed. Written with Write/Edit only; scratch under `proofs/.lake/scratch/stuck-invariants/`.

## Invariants proved (each by `reached_of_step`; each through the contract: yes)
Said for every table whose kinds last, sit and are started as in `.v3`, so for `.v3` and `.v5`, unless marked.
- **A taken act keeps `State.sound`** (`sound_take`), so every reached state is sound: `sound_reached_of`, `_v3`, `_v5`. The crux is `hang_source`: what hangs (a lend, a release, a voice) names an item of the line that `hangsOnEarlier` admits.
- **`theBaseStaysPlacedAndSound`** (`Reached.lean`), whole: `theBaseStaysPlacedAndSound_v3`, `_v5` (`policyPlaced_reached`, soundness, and `baseLast_inv`: the record's newest point is the policy the state holds).
- **Every fixed-path item is stamped at or before the line's reached point**: `stamped_reached` (every place, every table), `fixedStamped_reached`.
- **Every party of `makers` in a reached base's record is a person or an agent**: `reachedWhole_points` (each point is `policyOf` of a state, every table), `makers_of_reached`.
- **The top of every lend chain is a person's item**: `rootHolder_person_reached`, `_v5` (through `rootHolder_top`, `hangs_member`, `distinct_id_inj`), for any fuel; `noSystemRight_reached` and `rootHolder_notSystem` beside it.
- **An unmade reached line holds no ownership**: `unmadeNoOwnership_reached` (F's `anActOnAPartOrThePolicyIsUnsigned` names it).

## Invariants not proved
- `aPersonHoldsOneOwnership`, `everyReachedStateIsWellMade`: not begun. Both wait on the owner state (`ownersAsSaid`, `oneOwnerSlot`, distinct seat persons under `lawfulState` and `seatsAccount`); soundness, shapes and `hangsOnEarlier` of `wellMade` are now had.
- "Every lend chain ends within the line's length" as a bound on the fuel of `ancestors`/`chainLive`: not proved. `hangs_member` and `distinct_id_inj` are its pieces; `rootHolder_top` did not need it.
- None was found false at a reached state: no `_false`, no line added to `R4/next-edition.md` (rule 2: 0; rule 4: 0 of 0).

## Stuck statements closed (2; contract: yes for both)
- `whoMayMakeALaneIsThePolicys` (`Stuck.whoMayMakeALaneIsThePolicys_holds`): on `makers_of_reached`; tier 1's scratch lemmas for a line with nothing in it, `starterOk_making`, `refuser_none_iff`, `mayMake`.
- `systemOwnsNothingAndWritesNoFact` (`Stuck.systemOwnsNothingAndWritesNoFact_holds`): on soundness, `noSystemRight_reached` and `rootHolder_notSystem` (the hold's `writerOf`), `payloadOk` kind by kind.

## Left stuck (18), and what each still needs after this tier
- Need the owner-state invariants above: `aWellMadeStateStaysWellMade`, `theOwnerStateSaysWhoOwns`.
- Need a congruence of `judge` (over `started ++ extra`, a shorter `standsOn`, another key, `.num` payloads), not an invariant: `aStoredRuleCanOnlyRefuse`, `aVerdictNeverReadsThroughLayers` (both also the fuel bound), `anOwnerCountsOnce`, `noRightReachesThePolicyOrAPersonsRecord`, `anActOnAPartOrThePolicyIsUnsigned`, `aSettingAboveTheCapIsKept`.
- Need a full positive verdict, not begun here: `anOwnerActIsJudgedByTheStateItLeaves`, `aRemovalBySilenceIsTaken`, `anIAmHereIsTakenWhileSheOwns`.
- Invariant now had, proof not written (read, judged too long for the budget): `aSecondChallengeChangesNothing` (`fixedStamped_reached`; `timedOut` over an appended challenge is left), `aHoldIsMadeOnlyByUploading` (`rootHolder_person_reached`; the draft's roots against `makers` are left), `aNarrowingKeepsTheIdAndCapsWhatWasLent` (two of its three invariants are in `sound_parts`).
- Not looked at: `everyKindSitsWhereTheTableSays`, `storedCodeWritesOnlyWhereItsCauseSat`, `bytesAndAVaultEntryAreErasedByTheirPersonOrByT`; `aTakenWriteIsWithinTheLimitInForce` (false by `#eval` only, no `_false` tried).
- **Not checked.** No other target than `Machine.Proofs.LawsCheck` was built; `R4/lawscheck-report.md` is not brought up to the new count (not my file). Budget: about 33 of 45 minutes, about 38 of 60 tool rounds.
