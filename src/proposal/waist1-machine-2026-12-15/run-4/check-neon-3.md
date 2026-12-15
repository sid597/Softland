# Run 4, Stage 4: Breaking the Statements Again (`check-neon-3`)

Second-layer audit of the Lean statements of Waist 1 laws (`proofs/Machine/Laws/*.lean`, working tree at `e00ad786`) against `proofs/LAWS.md` (fifth pass) and the frozen edition-3 core (`af839ec6`, `proofs/Machine/Core.lean` and `proofs/Machine/LawsDefs.lean`).

## Summary

- **Statements read:** 113 names from `R4/neon-3-list.md` — **109 distinct `Prop` statements**, plus **2 helper definitions** (`A_Record.Policy.sameByLaw3`, `H_Reactions.lawRoots`) and **2 duplicate annotated lines** in `B_Judging` (`aTakenWriteIsWithinTheLimitInForce (through its definition countedTo)`, `aVerdictReadsHerStandingOnlyFromTheIdsItNames (comment only: marked false on the frozen core)`).
- **The statement is weak:** **20** (**20 Checked in Lean**, 0 Worked by hand).
- **The core is wrong (unsettled):** **0** (**0 Checked in Lean**, 0 Worked by hand). Every core-wrong failure found has its cause already recorded in `R4/cause-map.md`, `R4/next-edition.md`, or `proofs/Machine/Proofs/LawsCheck.lean`.
- **Settled (not counted as breaks):** **15** purely settled distinct statements (plus separate settled falsities recorded in `R4/next-edition.md` / `LawsCheck.lean` on **3** of the 20 weak statements — `T_NonEscalation.nonEscalation`, `U_NonInterference.nonInterference`, and `U_NonInterference.nonInterferenceForNamesNotHidden` — whose *unsettled* weaknesses are counted among the 20 above; 18 distinct statements have a settled entry in total).
- **Holds (no break found):** **74** distinct statements (all Worked by hand; reading against `LAWS.md` and `Core.lean`, not proved here).

> **Notable correction to `LawsCheck.lean` (settled cause, not counted above):**
> `I_Beside.bytesAndAVaultEntryAreErasedByTheirPersonOrByT` is listed in `proofs/Machine/Proofs/LawsCheck.lean` / `R4/lawscheck-report.md` as **stuck ("looks true")** and in `R4/sections/I_Beside-break.md` as **holds**. It is **FALSE on the frozen core** at reached base `d1` (`Neon3GHIJTU.bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false`, Checked in Lean, axioms `[propext]`, zero `sorry`). Its cause is already in `R4/next-edition.md` line 29 (`(bodyOf st).isSome = true` fails when a T-act also starts a `.keyLeave` carrying a `.names` payload accepted by `payloadOk`), so it is classified **settled** and not counted as a new break. See [Notable Lean checks on settled statements](#notable-lean-checks-on-settled-statements-not-counted) below.

### The 20 breaks, worst first (all "the statement is weak", all 20 Checked in Lean)

1. **`D_Owners.anOwnerActIsJudgedByTheStateItLeaves`** (Law 18) — Law 18's two `T` rules (owners left can reach `T`; with ≥2 owners none reaches `T` alone) and Law 17's `T ≥ 1` appear only as hypotheses, never as conclusions across all of `Machine/Laws/`; mutant `judgeM_noT` takes `T=1` (2 owners) and `T=99` (unreachable) and satisfies the statement (`Break_D.lean`).
2. **`F_Identity.anActOnHerKeysIsSigned`** (Law 32) — Misses stage-1 B2: requires a signature only when sender already holds a live key or ends a key; mutant `judgeM_F_noB2` takes an unsigned act adding 2 keys at once (or 1 key + ending a vault) while sender holds no key and satisfies the statement (`Break_E_F.lean`).
3. **`F_Identity.onlyAPersonAddsAKeyForHerself`** (Law 56) — Misses stage-1 B2: checks per start that sender held no key *before* the act, so an unsigned act starting 2 keys at once satisfies the clause for both starts; mutant `judgeM_F_noB2` satisfies the statement (`Break_E_F.lean`).
4. **`D_Owners.whoMayMakeALaneIsThePolicys`** (Laws 55, 60) — Misses stage-1 B3 (`pol.agents`): checks only `(agent n, seat.person) ∈ pol.makers.map (·.2)`; mutant `judgeM_noB3` lets agent `⟨4, 9⟩` make a lane for person 4 after person 4 ends `agentOf` and satisfies the statement (`Break_D.lean`).
5. **`H_Reactions.storedCodeWritesOnlyWhereItsCauseSat`** (Laws 26, 29, 35, 42, 45) — Misses neon's stage-1 B7 (`seesPart`): lines 161 and 163 check `.see = true` instead of `seesPart`; mutant `answerM_H_B7` lets a reaction standing on a release narrowed to `.exact 5` exfiltrate from part 5 to part 6 and satisfies the statement (`Break_G_H_I_J_T_U.lean`).
6. **`B_Judging.anActStandsOnlyOnRightsSheHolds`** (Laws 55, 59) — Two holes: (a) Law 59 one-refusal hole (lines 266–267 require `.refused .live` only when `isHeldRight it.kind`, letting mutant `judgeM_B_leak` leak existence of another's `.limit`/`.row`/`.hold`/`.key`/`.vault`/uncited `.voice` via `.backed`); (b) C3 hole (lines 260–261 accept `i ∈ draftStanding` without `find l.state.started i = none`, letting mutant `judgeM_B_c3` take a draft write standing on an ended lane item on `hDraftClash`) (`Break_A_B.lean`).
7. **`E_Permissions.aWriteNeedsTheRightToWrite`** (Laws 29, 55, 59) — C3 hole: lines 303–304 accept `i ∈ draftStanding` without `find l.state.started i = none`; mutant `judgeM_E_c3` takes agent 9's draft write standing on ended lane item `lendMkId` at reached draft lane `hDraftClash` and satisfies the statement (`Break_E_F.lean`).
8. **`D_Owners.aVoiceIsItsOwnersOwnAct`** (Laws 21, 53) — Omits C18 (`a.starts.length = 1 ∧ a.ends = []`) completely despite quoting "A voice is an act of its own"; mutant `judgeM_noC18` takes an act starting a voice and an "I am here" together and satisfies the statement (`Break_D.lean`).
9. **`T_NonEscalation.nonEscalation`** (Laws 24, 55, 60) — Remend's `lendsHerMakerRight` (line 38) checks `n.person == p` instead of `(n, p) ∈ (policyFor b l.state a).agents` (violating Law 60: "the id alone makes nothing hers"), AND part 4 line 119 requires `q.give = true` only when `st.holder.isPerson = true`, passing vacuously for lends to someone else's agent or a stored reaction (`Break_G_H_I_J_T_U.lean`). *(Separate from its settled falsities on `next-edition.md` lines 23, 29, 30.)*
10. **`G_PartsReading.replacesNamesARowOfItsCellAndNeedsSee`** (Laws 39, 59) — Line 157 checks `maySee` (any see right she holds) rather than a see right named in `a.standsOn` (K261 / Law 59); mutant `judgeM_G_rep` takes a replacing row naming only a write-only give (while holding an unnamed see give) and satisfies the statement (`Break_G_H_I_J_T_U.lean`).
11. **`G_PartsReading.aReceiptIsReadByItsSenderAndTheOwners`** (Laws 40, 60) — Lines 337–338 exclude agents the base keeps for nobody (docstring lines 324–326 falsely claim the core still gives their receipts to lenders, which edition-3 C12 fixed); pre-C12 mutant `stepM_G_preC12` leaks an unrecorded agent's refused receipt to its non-owner lender and satisfies the statement (`Break_G_H_I_J_T_U.lean`).
12. **`A_Record.aVerdictReadsOnlyThePersonsItNames`** (Laws 3, 55; via helper `Policy.sameByLaw3`) — `Policy.sameByLaw3` line 225 requires `makers` agreement whenever `a.sender.who.isPerson = false`, even on a part in a non-draft lane made by a person (Law 3 allows reading `makers` only "in a lane it made while the lane is a draft"); mutant `judgeM_A` reading an agent's unrelated `makers` entry on a non-draft lane satisfies the statement (`Break_A_B.lean`).
13. **`B_Judging.nobodyElseUsesHerIds`** (Law 54) — Vacuous if `Line.answer` never returns `.used` or `.again`; mutant `ansM_noIdsOnce` that skips `idOk` and `held` (letting Bob take an act under Alice's act id and re-judging resends) satisfies the statement vacuously (`Break_A_B.lean`).
14. **`F_Identity.everyKindSitsWhereTheTableSays`** (Law 57) — Misses stage-1 B13: line 176 requires only `∃ n, a.place = .part n` for `.narrowing` instead of matching the narrowed permission's place (`Core.lean:1311`, and line 184 omits `st.holder = .person p` for `.keyLeave`); mutant `judgeM_F_noB13` takes narrowing a part-5 give on part 6 and satisfies the statement (`Break_E_F.lean`).
15. **`J_Limits.aSettingAboveTheCapIsKept`** (Law 50) — "Any one owner sets the lane's limits" is never enforced on the judge (part 1 checks the table field only; part 5 is existential and satisfied by a 1-owner lane); mutant `judgeM_J` requiring `T` for a limit in any 2+ owner lane refuses owner 1's solo limit on `hTwoOwn` yet satisfies all five conjuncts (`Break_G_H_I_J_T_U.lean`).
16. **`E_Permissions.eachOfTheFourCanEndAPermission`** (Law 28) — Checks only `endBacked`, never `judge` or `seesItem` (verified via `run_cmd`); mutant `judgeM_E_noGiver` dropping the giver arm of `seesItem` refuses every giver's end with `.live` (`hiddenIsMissing`) while `eachOfTheFourCanEndAPermission` holds untouched (`Break_E_F.lean`, `Break_G_H_I_J_T_U.lean`).
17. **`E_Permissions.aPermissionKeepsWhoGaveItAndWhatFrom`** (Laws 26, 54) — Checks only `.given` and `.lent`, omitting `.release` and `.hand` (both in `isPermission`) and `.ownership`; mutant `stepM_dropRelHand` wipes `giver`/`lentFrom` on `.release` and `.hand` and satisfies the statement (`Break_E_F.lean`).
18. **`G_PartsReading.whatJudgesAWriterIsHersToLearn`** (Law 36) — Ignores edition-3 C20's `Line.hersToLearnAt` (`Core.lean:2553`, verified via `run_cmd` + `#guard` on `hCapRule`); a broken `hersToLearnAt` returning `cap := none, globalRules := []` passes untouched (`Break_G_H_I_J_T_U.lean`).
19. **`U_NonInterference.nonInterference`** (Laws 25, 28, 35, 36) — `State.rightHiddenUnder` (lines 78–79) omits C11's `&& stands s.started s.ended j`, so it never hides a permission under a dead lender `p` (`U_rightHiddenUnder_false_of_dead_ancestor`) and `differOnlyInHiddenUnder` is `false` on `(lU1, lU2)`, leaving pre-C11 `rightsSeenBy_preC11` untested (`Break_G_H_I_J_T_U.lean`). *(Separate from its settled falsity on `next-edition.md` line 22.)*
20. **`U_NonInterference.nonInterferenceForNamesNotHidden`** (Laws 25, 28, 35, 36) — Same C11 omission in `State.rightHiddenUnder` (lines 78–79): never hides a permission under a dead lender `p`, so `differOnlyInHiddenUnder` is `false` on `(lU1, lU2)` and pre-C11 `rightsSeenBy_preC11` goes untested (`Break_G_H_I_J_T_U.lean`). *(Separate from its settled falsity on `next-edition.md` line 22.)*

---

## Verification command and verbatim Lean output

All four scratch files sit under `proofs/.lake/scratch/neon-3/` and were checked from `proofs/` with `lake env lean` (no `lake build`, no `sorry`, no `native_decide`):

```bash
cd /mnt/data/projects/Softland/proofs && \
for f in Break_A_B.lean Break_D.lean Break_E_F.lean Break_G_H_I_J_T_U.lean; do
  echo "=== $f ==="; lake env lean ".lake/scratch/neon-3/$f"; echo "EXIT=$?"
done
```

Exact output:

```text
=== Break_A_B.lean ===
'Neon3AB.aVerdictReadsOnlyThePersonsItNames_mutant' depends on axioms: [propext]
'Neon3AB.anActStandsOnlyOnRightsSheHolds_mutant_leak' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon3AB.anActStandsOnlyOnRightsSheHolds_mutant_c3' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon3AB.nobodyElseUsesHerIds_mutant' depends on axioms: [propext]
'Neon3AB.aTakenRowMeetsEveryRule_mutant_rowsFor' depends on axioms: [propext, Quot.sound]
EXIT=0
=== Break_D.lean ===
'Neon3D.anOwnerActIsJudgedByTheStateItLeaves_mutant' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon3D.whoMayMakeALaneIsThePolicys_mutant' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon3D.aVoiceIsItsOwnersOwnAct_mutant' depends on axioms: [propext, Quot.sound]
EXIT=0
=== Break_E_F.lean ===
'Neon3EF.aWriteNeedsTheRightToWrite_mutant' depends on axioms: [propext, Quot.sound]
'Neon3EF.aPermissionKeepsWhoGaveItAndWhatFrom_mutant' depends on axioms: [propext, Quot.sound]
'Neon3EF.anActOnHerKeysIsSigned_mutant' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon3EF.onlyAPersonAddsAKeyForHerself_mutant' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon3EF.everyKindSitsWhereTheTableSays_mutant' depends on axioms: [propext, Quot.sound]
EXIT=0
=== Break_G_H_I_J_T_U.lean ===
'Neon3GHIJTU.replacesNamesARowOfItsCellAndNeedsSee_mutant' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon3GHIJTU.aReceiptIsReadByItsSenderAndTheOwners_mutant' depends on axioms: [propext]
'Neon3GHIJTU.storedCodeWritesOnlyWhereItsCauseSat_mutant' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon3GHIJTU.bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false' depends on axioms: [propext]
'Neon3GHIJTU.aSettingAboveTheCapIsKept_mutant' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon3GHIJTU.T_part4_weakness' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon3GHIJTU.U_rightHiddenUnder_false_of_dead_ancestor' depends on axioms: [propext, Quot.sound]
EXIT=0
```

---

## Full table (113 rows — every entry in `R4/neon-3-list.md`)

Mark key: **Checked in Lean** (ran `lake env lean` on a file in `proofs/.lake/scratch/neon-3/`) · **Worked by hand** (reasoned from `LAWS.md`, `Core.lean`, `LawsDefs.lean`, `Laws/*.lean`, and `next-edition.md` / `LawsCheck.lean`; never marked certain).

| # | Statement | Section | Law(s) | Verdict (with cause) | Mark |
|---:|---|---|---|---|---|
| 1 | `Policy.sameByLaw3` *(helper def)* | `A_Record` | 3, 55 | **weak** (helper def; drives #4 `aVerdictReadsOnlyThePersonsItNames` — not double-counted; requires `makers` agreement for non-persons in non-draft lanes) | Checked in Lean (`Break_A_B.lean`) |
| 2 | `aResendChangesNothing` | `A_Record` | 2, 4, 42, 54 | holds | Worked by hand |
| 3 | `aTakenActWritesOnlyAtItsOnePlace` | `A_Record` | 7, 57 | holds | Worked by hand |
| 4 | `aVerdictReadsOnlyThePersonsItNames` | `A_Record` | 3, 55 | **weak** (via `Policy.sameByLaw3`: requires `makers` agreement for any non-person even in a non-draft lane; Break #12) | Checked in Lean (`Break_A_B.lean`) |
| 5 | `aVerdictReadsTheBaseAtItsJudgingPoint` | `A_Record` | 3, 7, 30, 32, 60 | holds | Worked by hand |
| 6 | `anActInTheBaseIsJudgedAtItsOwnPosition` | `A_Record` | 7 | holds | Worked by hand |
| 7 | `anActIsJudgedAtTheLaterOfItsStampAndItsPlace` | `A_Record` | 7 | holds | Worked by hand |
| 8 | `everyJudgedActIsKept` | `A_Record` | 2, 54 | holds | Worked by hand |
| 9 | `aBasePointCountsTheActsThatChangeThePolicy` | `B_Judging` | 5, 7 | holds | Worked by hand |
| 10 | `aGlobalRuleLooksOnlyAtTheAct` | `B_Judging` | 9 | holds | Worked by hand |
| 11 | `aTakenRowMeetsEveryRule` | `B_Judging` | 9, 13, 39 | **settled** (`next-edition.md` L18, C4: uses `State.rowsFor` instead of `rowsNamed`; corrects `B_Judging-break.md:52`) | Checked in Lean (`Break_A_B.lean`) |
| 12 | `aTakenWriteIsWithinTheLimitInForce` | `B_Judging` | 9, 19, 43, 50 | **settled** (`next-edition.md` L30 / `lawscheck-report.md:16`: `baseStep` stamps `b.length`, breaking `writesCountedTo` at a reached base) | Worked by hand |
| 13 | `aTakenWriteIsWithinTheLimitInForce (through its definition countedTo)` | `B_Judging` | 9, 19, 43, 50 | *(duplicate entry of row 12; settled — not double-counted)* | Worked by hand |
| 14 | `aVerdictReadsHerStandingOnlyFromTheIdsItNames` | `B_Judging` | 59 | **settled** (`next-edition.md` L24 / `LawsCheck`: `aVerdictReadsHerStandingOnlyFromTheIdsItNames_false`, `hiddenIsMissing` reads `seesItem`) | Worked by hand |
| 15 | `aVerdictReadsHerStandingOnlyFromTheIdsItNames (comment only: marked false on the frozen core)` | `B_Judging` | 59 | *(duplicate entry of row 14; settled — not double-counted)* | Worked by hand |
| 16 | `anActComesThroughALiveSignInWay` | `B_Judging` | 9, 23, 30 | holds | Worked by hand |
| 17 | `anActStandsOnlyOnRightsSheHolds` | `B_Judging` | 55, 59 | **weak** (Law 59 one-refusal hole on non-`isHeldRight` foreign items + C3 hole on `draftStanding` without `find = none`; Break #6) | Checked in Lean (`Break_A_B.lean`) |
| 18 | `anIdComesFromItsSenderAndItsCause` | `B_Judging` | 42, 54 | holds | Worked by hand |
| 19 | `anIdIsMadeForItsLane` | `B_Judging` | 54 | **settled** (`next-edition.md` L17 / `cause-map.md` C1 & §3 K280: `Line.laneOf` enforces one lane per line, not the lane's own number) | Worked by hand |
| 20 | `nobodyElseUsesHerIds` | `B_Judging` | 54 | **weak** (vacuous if `Line.answer` never returns `.used`/`.again`; mutant `ansM_noIdsOnce` passes; Break #13) | Checked in Lean (`Break_A_B.lean`) |
| 21 | `theBaseJudgesAnActByItsNewestPolicy` | `B_Judging` | 3, 7, 30 | holds | Worked by hand |
| 22 | `aRuleReadsItsPartThroughWhatTheSenderMaySee` | `C_StoredCode` | 13, 59 | holds | Worked by hand |
| 23 | `aRuleRefusesOnlyARowOfItsOwnPart` | `C_StoredCode` | 13, 19, 36, 39 | holds | Worked by hand |
| 24 | `aStoredRuleCanOnlyRefuse` | `C_StoredCode` | 13 | holds | Worked by hand |
| 25 | `aClosedLaneStaysClosed` | `D_Owners` | 17, 20 | holds | Worked by hand |
| 26 | `aClosedLaneStaysReadable` | `D_Owners` | 20 | **settled** (`next-edition.md` L28 / `LawsCheck`: `aClosedLaneStaysReadable_false`, quantified over all tables instead of `Table.v5`) | Worked by hand |
| 27 | `aLaneIsMadeOnce` | `D_Owners` | 55 | **settled** (`next-edition.md` L7 / `cause-map.md` §3 K280 second half: lanes indexed by number, not maker-derived id) | Worked by hand |
| 28 | `aLimitAppliesOnlyToWritesAndGives` | `D_Owners` | 19 | holds | Worked by hand |
| 29 | `aPersonWhoHasSignedInMakesALane` | `D_Owners` | 55 | holds | Worked by hand |
| 30 | `aRemovalBySilenceIsTaken` | `D_Owners` | 20, 21 | holds | Worked by hand |
| 31 | `aRemovalWithoutTheVoicesRestsOnSilence` | `D_Owners` | 21 | holds | Worked by hand |
| 32 | `aSecondChallengeChangesNothing` | `D_Owners` | 21 | holds | Worked by hand |
| 33 | `aVoiceIsItsOwnersOwnAct` | `D_Owners` | 21, 53 | **weak** (omits C18 `a.starts.length = 1 ∧ a.ends = []`; mutant `judgeM_noC18` takes voice + "I am here"; Break #8) | Checked in Lean (`Break_D.lean`) |
| 34 | `aVoiceIsUsedUpByTheActItLetsThrough` | `D_Owners` | 53 | **settled** (`next-edition.md` L25 / `LawsCheck`: `aVoiceIsUsedUpByTheActItLetsThrough_false`, said of any act rather than a T-act) | Worked by hand |
| 35 | `aWellMadeStateStaysWellMade` | `D_Owners` | 17, 22, 24, 60 | holds | Worked by hand |
| 36 | `anActThatTakesTPassesInOneWay` | `D_Owners` | 17, 20, 22, 47, 48, 52, 53, 56 | **settled** (`next-edition.md` L29 / `LawsCheck`: `anActThatTakesTPassesInOneWay_false`, `(bodyOf st).isSome` vs `payloadOk` `.names`) | Worked by hand |
| 37 | `anIAmHereIsTakenWhileSheOwns` | `D_Owners` | 19, 21 | holds | Worked by hand |
| 38 | `anOwnerActIsJudgedByTheStateItLeaves` | `D_Owners` | 17, 18 | **weak** (Law 18 T rules & Law 17 `T ≥ 1` appear only as hypotheses, never conclusions; mutant `judgeM_noT` passes; Break #1) | Checked in Lean (`Break_D.lean`) |
| 39 | `anOwnerMayChallengeAnother` | `D_Owners` | 21 | holds | Worked by hand |
| 40 | `everyWeightIsAtLeastOne` | `D_Owners` | 17 | holds | Worked by hand |
| 41 | `herAnswerStopsHerClock` | `D_Owners` | 21 | holds | Worked by hand |
| 42 | `herVoiceIsTakenBack` | `D_Owners` | 53 | holds | Worked by hand |
| 43 | `noSetOfOwnersGainsByAShorterTimer` | `D_Owners` | 17, 21 | holds | Worked by hand |
| 44 | `onlyAPersonIsAnOwner` | `D_Owners` | 16 | holds | Worked by hand |
| 45 | `onlyAnOwnerActChangesTheOwnerState` | `D_Owners` | 17, 21 | holds | Worked by hand |
| 46 | `onlyAnOwnerChallengesAnother` | `D_Owners` | 21 | holds | Worked by hand |
| 47 | `onlyItsOwnerTakesAVoiceBack` | `D_Owners` | 53 | holds | Worked by hand |
| 48 | `onlyTheMakingOfALaneIsJudgedByThePolicy` | `D_Owners` | 19, 55 | holds | Worked by hand |
| 49 | `systemOwnsNothingAndWritesNoFact` | `D_Owners` | 23 | holds | Worked by hand |
| 50 | `theBaseNeverCloses` | `D_Owners` | 20 | holds | Worked by hand |
| 51 | `theOwnerStateIsWhatTheActSays` | `D_Owners` | 17 | holds | Worked by hand |
| 52 | `theOwnerStateSaysWhoOwns` | `D_Owners` | 17 | holds | Worked by hand |
| 53 | `whatAClosedLaneTakes` | `D_Owners` | 19, 20 | **settled** (`next-edition.md` L27 / `LawsCheck`: `whatAClosedLaneTakes_false`, C14 `contentLevel` gives level 0 to voice for "I am here") | Worked by hand |
| 54 | `whatOnlyTakesAwayIsAtLevelZero` | `D_Owners` | 19, 20, 21 | holds | Worked by hand |
| 55 | `whoMayMakeALaneIsThePolicys` | `D_Owners` | 55, 60 | **weak** (misses stage-1 B3 `pol.agents`; mutant `judgeM_noB3` lets unrecorded agent make a lane; Break #4) | Checked in Lean (`Break_D.lean`) |
| 56 | `aNarrowingKeepsTheIdAndCapsWhatWasLent` | `E_Permissions` | 25, 26 | holds | Worked by hand |
| 57 | `aPermissionIsEndedByOneOfFour` | `E_Permissions` | 28 | holds | Worked by hand |
| 58 | `aPermissionIsOnOnePartAndGivesWhatItSays` | `E_Permissions` | 29 | holds | Worked by hand |
| 59 | `aPermissionIsSeenByTheSameFour` | `E_Permissions` | 28 | holds | Worked by hand |
| 60 | `aPermissionKeepsWhoGaveItAndWhatFrom` | `E_Permissions` | 26, 54 | **weak** (omits `.release`, `.hand`, `.ownership`; mutant `stepM_dropRelHand` wipes `giver`/`lentFrom` on `.release`/`.hand`; Break #17) | Checked in Lean (`Break_E_F.lean`) |
| 61 | `aWriteNeedsTheRightToWrite` | `E_Permissions` | 29, 55, 59 | **weak** (C3 hole: `i ∈ draftStanding` without `find = none`; mutant `judgeM_E_c3` takes write on ended lane item; Break #7) | Checked in Lean (`Break_E_F.lean`) |
| 62 | `agentsRunsAndReactionsOnlyBorrow` | `E_Permissions` | 16, 25 | holds | Worked by hand |
| 63 | `anOwnerHoldsEveryPartOfHerLane` | `E_Permissions` | 28 | holds | Worked by hand |
| 64 | `anOwnershipIsEndedOnlyByAnOwnerAct` | `E_Permissions` | 28 | holds | Worked by hand |
| 65 | `eachOfTheFourCanEndAPermission` | `E_Permissions` | 28 | **weak** (checks only `endBacked`, never `judge` or `seesItem`; mutant `judgeM_E_noGiver` refuses giver's end `.live`; Break #16) | Checked in Lean (`Break_E_F.lean`, `Break_G_H_I_J_T_U.lean`) |
| 66 | `onlyAnOwnerSetsARuleALimitOrASetting` | `E_Permissions` | 50, 52 | holds | Worked by hand |
| 67 | `passingARightToAPersonNeedsTheRightToGive` | `E_Permissions` | 24 | holds | Worked by hand |
| 68 | `whoMayEndAPermissionMaySeeIt` | `E_Permissions` | 28 | holds | Worked by hand |
| 69 | `whoMaySee` | `E_Permissions` | 25, 29, 35 | **settled** (`next-edition.md` L14, K266: core has no read of one exact act, so only the part half is stated) | Worked by hand |
| 70 | `aLendToAnAgentNotHersNeedsTheRightToGive` | `F_Identity` | 24, 60 | holds | Worked by hand |
| 71 | `aRevokedKeyStopsWorkingWithinTheDoorsLag` | `F_Identity` | 32, 58 | holds | Worked by hand |
| 72 | `anActOnAPartOrThePolicyIsUnsigned` | `F_Identity` | 32 | holds | Worked by hand |
| 73 | `anActOnHerKeysIsSigned` | `F_Identity` | 32 | **weak** (misses stage-1 B2: silent when sender holds no live key and starts 2 keys or 1 key + end vault unsigned; Break #2) | Checked in Lean (`Break_E_F.lean`) |
| 74 | `anAgentIsOnePersonsAgent` | `F_Identity` | 40, 43, 55, 60 | holds | Worked by hand |
| 75 | `anOwnerCountsOnce` | `F_Identity` | 17, 33 | holds | Worked by hand |
| 76 | `everyActOnTheFixedPathIsSigned` | `F_Identity` | 21, 32, 53 | holds | Worked by hand |
| 77 | `everyKindSitsWhereTheTableSays` | `F_Identity` | 17, 22, 24, 25, 34, 56, 57, 60 | **weak** (misses stage-1 B13: `.narrowing` only requires some `.part n`, not the narrowed item's place; Break #14) | Checked in Lean (`Break_E_F.lean`) |
| 78 | `noRightReachesThePolicyOrAPersonsRecord` | `F_Identity` | 22, 28, 56 | holds | Worked by hand |
| 79 | `onlyAPersonAddsAKeyForHerself` | `F_Identity` | 56 | **weak** (misses stage-1 B2: checks per start that sender held no key before the act, passing unsigned 2-key act; Break #3) | Checked in Lean (`Break_E_F.lean`) |
| 80 | `onlyAPersonSaysWhoseAgentIsHers` | `F_Identity` | 60 | holds | Worked by hand |
| 81 | `severalKeysAreOneVoice` | `F_Identity` | 33 | holds | Worked by hand |
| 82 | `theBasesRecordIsItsLinesPolicy` | `F_Identity` | 5, 7, 30, 32, 56, 60 | holds | Worked by hand |
| 83 | `aPartIsServedWholeToThoseWhoMaySeeIt` | `G_PartsReading` | 35, 37 | holds | Worked by hand |
| 84 | `aReadOfAPastPointNeedsSeeNow` | `G_PartsReading` | 37 | holds | Worked by hand |
| 85 | `aReadThroughLayersServesOnlyWhatSheMaySee` | `G_PartsReading` | 37 | holds | Worked by hand |
| 86 | `aReceiptIsReadByItsSenderAndTheOwners` | `G_PartsReading` | 40, 60 | **weak** (excludes unrecorded agents despite C12 fix in `Core.lean:966-969`; pre-C12 mutant `stepM_G_preC12` leaks receipt; Break #11) | Checked in Lean (`Break_G_H_I_J_T_U.lean`) |
| 87 | `aRowHasThreeStates` | `G_PartsReading` | 38 | holds | Worked by hand |
| 88 | `aStaleWriteIsRefusedByDefault` | `G_PartsReading` | 39 | holds | Worked by hand |
| 89 | `aVerdictNeverReadsThroughLayers` | `G_PartsReading` | 37 | holds | Worked by hand |
| 90 | `aWriteThatNamesNoRowIsTaken` | `G_PartsReading` | 29, 39 | holds | Worked by hand |
| 91 | `anActHasOnePlace` | `G_PartsReading` | 57 | holds | Worked by hand |
| 92 | `herReceiptCarriesThePointSheWasJudgedAt` | `G_PartsReading` | 36, 40 | holds | Worked by hand |
| 93 | `readersWithTheSameClearanceSeeTheSame` | `G_PartsReading` | 35 | holds | Worked by hand |
| 94 | `replacesNamesARowOfItsCellAndNeedsSee` | `G_PartsReading` | 39, 59 | **weak** (checks `maySee` instead of a see right named in `a.standsOn`, missing K261/Law 59; mutant `judgeM_G_rep` passes; Break #10) | Checked in Lean (`Break_G_H_I_J_T_U.lean`) |
| 95 | `theCodeDoesNotCheckBasedOn` | `G_PartsReading` | 39 | holds | Worked by hand |
| 96 | `theLayersOfARead` | `G_PartsReading` | 37, 38 | holds | Worked by hand |
| 97 | `whatJudgesAWriterIsHersToLearn` | `G_PartsReading` | 36 | **weak** (ignores edition-3 C20's `Line.hersToLearnAt`; broken `hersToLearnAt` passes untouched; Break #18) | Checked in Lean (`Break_G_H_I_J_T_U.lean`) |
| 98 | `withoutReplacesBothWritesAreKept` | `G_PartsReading` | 39 | holds | Worked by hand |
| 99 | `aChainOfLendsHasAMaximum` | `H_Reactions` | 44 | holds | Worked by hand |
| 100 | `aPersonIsNeverHeldBack` | `H_Reactions` | 42, 45 | holds | Worked by hand |
| 101 | `lawRoots (was lawRoot)` *(helper def)* | `H_Reactions` | 43, 60 | holds *(helper def used by settled #102 `oneCountAppliesToEveryParty`)* | Worked by hand |
| 102 | `oneCountAppliesToEveryParty` | `H_Reactions` | 43, 44 | **settled** (`next-edition.md` L26 / `LawsCheck`: `oneCountAppliesToEveryParty_false`, C13 refuser uses `a.starts.length`) | Worked by hand |
| 103 | `storedCodeWritesOnlyWhereItsCauseSat` | `H_Reactions` | 26, 29, 35, 42, 45 | **weak** (misses B7's `seesPart`; lines 161 & 163 check `.see = true`, letting narrowed `.exact` release exfiltrate; Break #5) | Checked in Lean (`Break_G_H_I_J_T_U.lean`) |
| 104 | `aHoldIsMadeOnlyByUploading` | `I_Beside` | 46, 47 | holds | Worked by hand |
| 105 | `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` | `I_Beside` | 47, 48, 52 | **settled** (`next-edition.md` L29, `bodyOf` vs `payloadOk` `.names`) — **PROVED FALSE in Lean** at reached base `d1`, correcting `LawsCheck` ("stuck; looks true") & `I_Beside-break.md` ("holds") | Checked in Lean (`Break_G_H_I_J_T_U.lean`) |
| 106 | `bytesAreKeptOnlyForATakenUpload` | `I_Beside` | 46 | **settled** (`cause-map.md` C21 / `next-edition.md` L5 & L16: `World.step` does not check bytes digest; no reached `World`) | Worked by hand |
| 107 | `readingBytesNeedsSee` | `I_Beside` | 46 | holds | Worked by hand |
| 108 | `aSettingAboveTheCapIsKept` | `J_Limits` | 50 | **weak** ("any one owner sets the lane's limits" never enforced on judge; mutant `judgeM_J` refusing solo owner in 2-owner lane passes all 5 parts; Break #15) | Checked in Lean (`Break_G_H_I_J_T_U.lean`) |
| 109 | `anActOverTheCeilingIsRefused` | `J_Limits` | 49 | **settled** (`cause-map.md` C22 / `next-edition.md` L6: no `Code.turnMax` ceiling on one turn) | Worked by hand |
| 110 | `theCodeHoldsNoLifetimeTotal` | `J_Limits` | 36, 50, 51 | **settled** (`next-edition.md` L19 / `LawsCheck`: `theCodeHoldsNoLifetimeTotal_false`, K270 `countFor` with `countHeld := false`) | Worked by hand |
| 111 | `nonEscalation` | `T_NonEscalation` | 17, 21, 22, 24, 32, 52, 53, 55, 56, 60 | **weak** (`lendsHerMakerRight` checks `n.person == p` against Law 60 + part 4 L119 omits non-person `give` requirement; Break #9). *(Also separately settled false on `next-edition.md` L23, L29, L30.)* | Checked in Lean (`Break_G_H_I_J_T_U.lean`) |
| 112 | `nonInterference` | `U_NonInterference` | 7, 13, 25, 28, 35, 36, 39, 40, 43, 45, 46, 54, 59 | **weak** (`State.rightHiddenUnder` L78–79 omits C11 `stands`, leaving dead-lender sub-lends untested; Break #19). *(Also separately settled false on `next-edition.md` L22 / `LawsCheck`.)* | Checked in Lean (`Break_G_H_I_J_T_U.lean`) |
| 113 | `nonInterferenceForNamesNotHidden` | `U_NonInterference` | 7, 13, 25, 28, 35, 36, 39, 40, 43, 45, 46 | **weak** (same C11 omission in `State.rightHiddenUnder` L78–79; Break #20). *(Also separately settled false on `next-edition.md` L22 / `LawsCheck`.)* | Checked in Lean (`Break_G_H_I_J_T_U.lean`) |

---

## Breaks (20, worst first)

Every break below is **the statement is weak** and **Checked in Lean**. For each break we give the law, the gap, the concrete reached-state witness, the self-contained Lean code from `proofs/.lake/scratch/neon-3/`, and the verified Lean result.

### Break 1 — `D_Owners.anOwnerActIsJudgedByTheStateItLeaves` (Law 18, Law 17)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_D.lean`, lines 10–188).
- **Law vs. statement:** Law 18 ("An owner act is judged by the state it leaves: the owners left can reach T, and with two or more owners none reaches T alone") and Law 17 ("T of at least 1"). In `proofs/Machine/Laws/D_Owners.lean:240–254`, `os'.meetsLaws17And18 = true` appears only as a hypothesis of the positive direction (`→ judge ... = .taken`). Nowhere across all thirteen files in `Machine/Laws/` does `meetsLaws17And18`, `lawfulState`, or any bound on `os'.T` appear as a conclusion (`State.wellMade` omits `T`; `everyWeightIsAtLeastOne` checks weights only). (Fable noted this by hand in `R4/sections/D_Owners-break.md:39`; it was never mended.)
- **Lean witness & mutant proof:** `judgeM_noT` replaces `lawfulState` in `refuser` with `lawfulState_noT`, dropping all checks on `T` while keeping `weight ≥ 1` and distinct persons. At reached lane 5 (`hBadT1`, `hBadT99`), owner 1 votes for and sends `badOwnerAct` adding owner 4 with `T = 1` (either owner reaches `T` alone) or `T = 99` (unreachable): the frozen core refuses `.code`, while `judgeM_noT` takes BOTH illegal states and still satisfies `anOwnerActIsJudgedByTheStateItLeaves`.
- **Scratch content (`Break_D.lean`):**
```lean
def lawfulState_noT (c : Code) (os : OwnerState) : Bool :=
  os.seats.all (fun s => 1 ≤ s.weight) &&
  (!c.perPerson || distinct (os.seats.map (·.person)))

-- refuser_noT / judgeM_noT: identical to refuser / judge with lawfulState_noT in place of lawfulState
theorem anOwnerActIsJudgedByTheStateItLeaves_mutant (H : anOwnerActIsJudgedByTheStateItLeaves) :
    stmtD_L18 (judgeM_noT Table.v5)
-- Axioms: [propext, Classical.choice, Quot.sound]

def badOwnerAct (Tbad : Nat) (v : Nat) (on : List Id) : Act :=
  let i : ActId := .picked (.person 1) 0 v
  { id := i, sender := pers 1, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨s1, 1, 1⟩, ⟨⟨i, 0⟩, 4, 1⟩], T := Tbad }),
                 slot := some (0, 0), replaces := some os1 }],
    standsOn := on }

#guard ok Table.v5 hBadT1 && allTaken (laneOf Table.v5 hBadT1)
#guard judge Table.v5 (wOf Table.v5 hBadT1).base.2 (laneOf Table.v5 hBadT1).state aBadT1 == .refused .code
#guard judgeM_noT Table.v5 (wOf Table.v5 hBadT1).base.2 (laneOf Table.v5 hBadT1).state aBadT1 == .taken
#guard ok Table.v5 hBadT99 && allTaken (laneOf Table.v5 hBadT99)
#guard judge Table.v5 (wOf Table.v5 hBadT99).base.2 (laneOf Table.v5 hBadT99).state aBadT99 == .refused .code
#guard judgeM_noT Table.v5 (wOf Table.v5 hBadT99).base.2 (laneOf Table.v5 hBadT99).state aBadT99 == .taken
```
- **Lean answered:** EXIT 0; all 6 `#guard`s pass; `Neon3D.anOwnerActIsJudgedByTheStateItLeaves_mutant` verified with axioms `[propext, Classical.choice, Quot.sound]`.

### Break 2 — `F_Identity.anActOnHerKeysIsSigned` (Law 32)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_E_F.lean`, lines 499–791).
- **Law vs. statement:** Law 32 requires a key signature "for every act on a person's keys, her first key apart (law 56)". Stage-1 B2 tightened `firstKey` (`Core.lean`) to require `a.ends.isEmpty` and `a.starts.length == 1` so an unsigned act cannot smuggle a second key or a vault erasure alongside a first key. `F_Identity.lean:42–51` requires a signature only when `(∃ it ∈ started, it.kind = .key ∧ it.holder = a.sender.who ∧ it.id ∉ ended) ∨ (∃ it ∈ started, it.id ∈ a.ends ∧ it.kind = .key)`. It is completely silent whenever the sender holds no live key and does not end a key — even if the unsigned act starts two keys at once or starts a key while ending a vault entry. (Marked `holds` by Fable.)
- **Lean witness & mutant proof:** `judgeM_F_noB2` reverts B2 in `firstKey_noB2` and `startBacked_noB2`. At the reached base `Whole.begin d1 [5]` (where person 4 holds no key and has vault `97`), person 4 sends unsigned `twoKeysUnsigned` (starting keys 41 and 42) and unsigned `keyAndEndVaultUnsigned` (starting key 41 and ending vault 97). The core refuses both `.backed`; `judgeM_F_noB2` takes BOTH and satisfies `anActOnHerKeysIsSigned`.
- **Scratch content (`Break_E_F.lean`):**
```lean
def firstKey_noB2 (a : Act) (started : List Item) (ended : List Id) : Bool :=
  !a.ends.any (fun e => started.any (fun it => it.id == e && it.kind == .key)) &&
  a.place.owner? == some a.sender.who && !holdsKey a.sender.who started ended

theorem anActOnHerKeysIsSigned_mutant : stmtF_signed (judgeM_F_noB2 Table.v5)
-- Axioms: [propext, Classical.choice, Quot.sound]

def twoKeysUnsigned : Act :=
  let i : ActId := .picked (.person 4) 0 40
  { id := i, sender := pers 4, place := .person 4, stamp := { base := 1 },
    starts := [{ id := ⟨i, 0⟩, kind := .key, holder := .person 4, payload := .body (.num 41) },
               { id := ⟨i, 1⟩, kind := .key, holder := .person 4, payload := .body (.num 42) }] }
def keyAndEndVaultUnsigned : Act :=
  let i : ActId := .picked (.person 4) 0 45
  { id := i, sender := pers 4, place := .person 4, stamp := { base := 1 },
    starts := [{ id := ⟨i, 0⟩, kind := .key, holder := .person 4, payload := .body (.num 41) }],
    ends := [⟨.picked .system 0 97, 0⟩] }

#guard judge Table.v5 bBase0 lBase0.state twoKeysUnsigned == .refused .backed
#guard judgeM_F_noB2 Table.v5 bBase0 lBase0.state twoKeysUnsigned == .taken
#guard judge Table.v5 bBase0 lBase0.state keyAndEndVaultUnsigned == .refused .backed
#guard judgeM_F_noB2 Table.v5 bBase0 lBase0.state keyAndEndVaultUnsigned == .taken
```
- **Lean answered:** EXIT 0; all `#guard`s pass; `Neon3EF.anActOnHerKeysIsSigned_mutant` verified with axioms `[propext, Classical.choice, Quot.sound]`.

### Break 3 — `F_Identity.onlyAPersonAddsAKeyForHerself` (Law 56)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_E_F.lean`, lines 499–791).
- **Law vs. statement:** Law 56 allows only *her first key* (singular) without a key signature; stage-1 B2 enforces `(a.starts.filter (·.kind == .key)).length == 1` in `startBacked`'s `.ownKey` arm and `a.starts.length == 1` in `firstKey`. `F_Identity.lean:227–238` checks per start `st ∈ a.starts` only that person `p` held no key *before* the act (`¬ ∃ it ∈ l.state.started, ...`), so an unsigned act starting two keys at once passes for every start. (Fable noted this by hand in `R4/sections/F_Identity-break.md:37`; never mended.)
- **Lean witness & mutant proof:** The same mutant `judgeM_F_noB2` takes `twoKeysUnsigned` at reached base `d1` and satisfies `onlyAPersonAddsAKeyForHerself` unconditionally:
```lean
theorem onlyAPersonAddsAKeyForHerself_mutant : stmtF_adds (judgeM_F_noB2 Table.v5)
-- Axioms: [propext, Classical.choice, Quot.sound]
```
- **Lean answered:** EXIT 0; `Neon3EF.onlyAPersonAddsAKeyForHerself_mutant` verified with axioms `[propext, Classical.choice, Quot.sound]`.

### Break 4 — `D_Owners.whoMayMakeALaneIsThePolicys` (Laws 55, 60)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_D.lean`, lines 189–503).
- **Law vs. statement:** Law 55 ("the person whose agent made it") read with Law 60 ("Until it is kept for an agent, a lend to that agent is a lend to someone else's agent"; the id alone makes nothing hers). Stage 1's last-round mend (B3, `next-edition.md` L10 & L13) added `pol.agents.contains (n, s.person)` to `mayMake`. `D_Owners.lean:531–545` still requires only `(Party.agent n, seat.person) ∈ ((policyFor b l.state a).makers.map (·.2))`, omitting `(n, seat.person) ∈ (policyFor b l.state a).agents`. (Fable noted this by hand in `R4/sections/D_Owners-break.md:56`; never mended.)
- **Lean witness & mutant proof:** `judgeM_noB3` reverts B3 in `mayMake_noB3`. At reached history `hNoAgent = [.base giveMaker, .base hers, .base lendMaker, .base endHers]`, person 4 records agent 9, lends her maker right, then ends `agentOf` (`agents == []`, while `makers` still carries agent 9 for person 4). Agent 9's `mkAg9` at lane 5 is refused `.policy` by the core, taken by `judgeM_noB3`, and `whoMayMakeALaneIsThePolicys_mutant` proves `judgeM_noB3` satisfies the statement.
- **Scratch content (`Break_D.lean`):**
```lean
def mayMake_noB3 (pol : Policy) (a : Act) : Bool :=
  (statesOf a).all (fun os => os.seats.all (fun s =>
    (a.sender.who == .person s.person ||
        ((match a.sender.who with | .agent _ => true | _ => false) &&
          (pol.makers.map (·.2)).contains (a.sender.who, s.person))) &&
      pol.signedIn.contains s.person &&
      (!pol.lanesByRight || (pol.makers.map (·.2)).contains (.person s.person, s.person))))

theorem whoMayMakeALaneIsThePolicys_mutant (H : whoMayMakeALaneIsThePolicys) :
    stmtD_make judgeM_noB3
-- Axioms: [propext, Classical.choice, Quot.sound]

def hNoAgent : List Arrival := [.base giveMaker, .base hers, .base lendMaker, .base endHers]
#guard ok Table.v5 hNoAgent && allTaken wNA.base.1
#guard (policyFor bNA lNA.state mkAg9).agents == []
#guard ((policyFor bNA lNA.state mkAg9).makers.map (·.2)).contains (.agent ⟨4, 9⟩, 4)
#guard judge Table.v5 bNA lNA.state mkAg9 == .refused .policy
#guard judgeM_noB3 bNA lNA.state mkAg9 == .taken
```
- **Lean answered:** EXIT 0; all `#guard`s pass; `Neon3D.whoMayMakeALaneIsThePolicys_mutant` verified with axioms `[propext, Classical.choice, Quot.sound]`.

### Break 5 — `H_Reactions.storedCodeWritesOnlyWhereItsCauseSat` (Laws 26, 29, 35, 42, 45)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_G_H_I_J_T_U.lean`, lines 363–1040).
- **Law vs. statement:** Law 45 read with Laws 26, 29, 35 (and stage-1 B7): a release narrowed to one exact act (`.exact p d`) no longer grants see of the part (`seesPart = false`), so it cannot release reads from part `p` to another part. `H_Reactions.lean:161,163` check `r'.see = true` and `(narrowedTo l.state.started it r).see = true`, ignoring `seesPart`. (Missed by Fable's remend.)
- **Lean witness & mutant proof:** `answerM_H_B7` reverts B7 on the release itself (`released_noB7_own` checks `(narrowedTo started it r).see` instead of `seesPart`). At reached lane 5 (`hRelB7`), owner 1 gives reaction 7 a release on part 5 and write on part 6, narrows the release to `{ covers := .exact 5 ⟨[999]⟩, see := true }`, and writes a cause row on part 5. Reaction 7's `exfilAct` writing to part 6 is refused `.backed` by the core, taken by `answerM_H_B7` (exfiltrating across parts), and `storedCodeWritesOnlyWhereItsCauseSat_mutant` proves `answerM_H_B7` satisfies the statement unconditionally.
- **Scratch content (`Break_G_H_I_J_T_U.lean`):**
```lean
def released_noB7_own (a : Act) (started : List Item) (src : Place) : Bool :=
  (stood a started).any (fun it =>
    it.kind == .release &&
      (match it.payload, src with
       | .body (.right r), .part p => r.part == p && (narrowedTo started it r).see
       | _, _ => false) &&
      it.src.any (fun j => (find started j).any (fun x => (rightNow started x src).any seesPart)))

theorem storedCodeWritesOnlyWhereItsCauseSat_mutant : stmtH_rel answerM_H_B7
-- Axioms: [propext, Classical.choice, Quot.sound]

#guard ok Table.v5 hRelB7 && allTaken lRelB7
#guard lRelB7.answer Table.v5 bRelB7 exfilAct == .judged (.refused .backed)
#guard answerM_H_B7 Table.v5 bRelB7 lRelB7 exfilAct == .judged .taken
```
- **Lean answered:** EXIT 0; `#guard`s pass; `Neon3GHIJTU.storedCodeWritesOnlyWhereItsCauseSat_mutant` verified with axioms `[propext, Classical.choice, Quot.sound]`.

### Break 6 — `B_Judging.anActStandsOnlyOnRightsSheHolds` (Laws 55, 59)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_A_B.lean`, lines 62–266).
- **Law vs. statement:** Two distinct holes in `proofs/Machine/Laws/B_Judging.lean:256–268`:
  1. **Law 59 one-refusal hole (lines 266–267):** Law 59 says "An act that names an item that is not hers is refused in the same words as one that names an item that is not there, so a refusal never says that another's item exists." Lines 266–267 require `judge ... = .refused .live` only when `isHeldRight it.kind = true ∧ it.holder ≠ a.sender.who`, omitting another's `.limit`, `.row`, `.hold`, `.key`, `.vault`, or another's uncited `.voice` (stage-1 B6c), as well as `ends`, `src`, and `replaces`. Mutant `judgeM_B_leak` leaks existence of owner 1's `.limit` on `hLimB` by answering `.refused .backed` to person 4's `probeLim` (where core answers `.refused .live`), yet satisfies `anActStandsOnlyOnRightsSheHolds` (`anActStandsOnlyOnRightsSheHolds_mutant_leak`).
  2. **C3 hole (lines 260–261):** Lines 260–261 accept `stands ... = true ∨ i ∈ draftStanding ...` without requiring `find l.state.started i = none` (edition-3 C3). At reached draft lane `hDraftClash`, person 4 starts and ends a lane item carrying the exact same `Id` as base maker-lend `lendMkId` (possible because `Store` does not bind `ActId`'s lane to the lane number). The core refuses agent 9's `agWriteClash` with `.live`; mutant `judgeM_B_c3` takes it and still satisfies `anActStandsOnlyOnRightsSheHolds` (`anActStandsOnlyOnRightsSheHolds_mutant_c3`).
- **Scratch content (`Break_A_B.lean`):**
```lean
def judgeM_B_leak (b : BaseRecord) (s : State) (a : Act) : Verdict :=
  let pol := policyFor b s a
  let outside := draftStanding pol s a
  if judge Table.v5 b s a = .refused .live ∧ foreignNonRight s a outside = true
  then .refused .backed
  else judge Table.v5 b s a

theorem anActStandsOnlyOnRightsSheHolds_mutant_leak (H : anActStandsOnlyOnRightsSheHolds) :
    stmtB_stands judgeM_B_leak
-- Axioms: [propext, Classical.choice, Quot.sound]

#guard ok Table.v5 hLimB && allTaken lLimB
#guard judge Table.v5 bLimB lLimB.state probeLim == .refused .live
#guard judgeM_B_leak bLimB lLimB.state probeLim == .refused .backed

def judgeM_B_c3 (b : BaseRecord) (s : State) (a : Act) : Verdict :=
  if judge Table.v5 b s a = .refused .live ∧ c3Bypass b s a = true
  then .taken
  else judge Table.v5 b s a

theorem anActStandsOnlyOnRightsSheHolds_mutant_c3 (H : anActStandsOnlyOnRightsSheHolds) :
    stmtB_stands judgeM_B_c3
-- Axioms: [propext, Classical.choice, Quot.sound]

#guard ok Table.v5 hDraftClash && allTaken lDC
#guard (find lDC.state.started lendMkId).isSome && !stands lDC.state.started lDC.state.ended lendMkId
#guard (draftStanding (policyFor bDC lDC.state agWriteClash) lDC.state agWriteClash).contains lendMkId
#guard judge Table.v5 bDC lDC.state agWriteClash == .refused .live
#guard judgeM_B_c3 bDC lDC.state agWriteClash == .taken
```
- **Lean answered:** EXIT 0; all `#guard`s pass; both mutant theorems verified with axioms `[propext, Classical.choice, Quot.sound]`.

### Break 7 — `E_Permissions.aWriteNeedsTheRightToWrite` (Laws 29, 55, 59)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_E_F.lean`, lines 34–337).
- **Law vs. statement:** Same C3 hole as Break 6(b). In `proofs/Machine/Laws/E_Permissions.lean:303–304`, the second disjunct accepts `∃ i, st.src = some i ∧ i ∈ a.standsOn ∧ i ∈ draftStanding ...` without `find l.state.started i = none`. (Missed by Fable.)
- **Lean witness & mutant proof:** `judgeM_E_c3` drops `(find started i).isNone` from `liveWith` and `draftNamed`. At reached draft lane `hDraftClash` (where `lendMkId` is started and ended in lane 5 AND in `draftStanding`), the core refuses agent 9's `draftWriteEnded` with `.live`; `judgeM_E_c3` takes it and satisfies `aWriteNeedsTheRightToWrite` unconditionally.
- **Scratch content (`Break_E_F.lean`):**
```lean
def draftNamed_noC3 (a : Act) (outside : List Id) : List Id :=
  outside.filter (fun o => a.standsOn.contains o)

theorem aWriteNeedsTheRightToWrite_mutant : stmtE_write (judgeM_E_c3 Table.v5)
-- Axioms: [propext, Quot.sound]

#guard ok Table.v5 hDraftClash && allTaken lDC
#guard (find lDC.state.started lendMkId).isSome && lDC.state.ended.contains lendMkId
#guard (draftStanding (bDC.at (judgingPoint Table.v5 lDC.state draftWriteEnded).base) lDC.state draftWriteEnded).contains lendMkId
#guard judge Table.v5 bDC lDC.state draftWriteEnded == .refused .live
#guard judgeM_E_c3 Table.v5 bDC lDC.state draftWriteEnded == .taken
```
- **Lean answered:** EXIT 0; all `#guard`s pass; `Neon3EF.aWriteNeedsTheRightToWrite_mutant` verified with axioms `[propext, Quot.sound]`.

### Break 8 — `D_Owners.aVoiceIsItsOwnersOwnAct` (Laws 21, 53)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_D.lean`, lines 504–956).
- **Law vs. statement:** Law 53: "A voice is an act of its own, by one owner." Edition-3 C18 enforces `(!a.starts.any (·.kind == .voice) || (a.starts.length == 1 && a.ends.isEmpty))` in `Backed` (`Core.lean:1920`). Despite quoting "A voice is an act of its own" in its docstring, `D_Owners.lean:151–160` never states `a.starts.length = 1 ∧ a.ends = []`. (Missed by Fable.)
- **Lean witness & mutant proof:** `judgeM_noC18` drops C18 from `Backed`. At reached lane 5 (`hMade5`), owner 1 sends `voiceAndHere` starting a `.voice` AND an "I am here" in the same act. The core refuses `.backed`; `judgeM_noC18` takes it and satisfies `aVoiceIsItsOwnersOwnAct` unconditionally.
- **Scratch content (`Break_D.lean`):**
```lean
-- Backed_noC18 / judgeM_noC18: drops C18's `(!a.starts.any (·.kind == .voice) || (a.starts.length == 1 && a.ends.isEmpty))`
theorem aVoiceIsItsOwnersOwnAct_mutant : stmtD_voice judgeM_noC18
-- Axioms: [propext, Quot.sound]

def voiceAndHere : Act :=
  let i : ActId := .picked (.person 1) 0 70
  { id := i, sender := pers 1, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names dummyContent (some os1), src := some s1, hangs := true },
               { id := ⟨i, 1⟩, kind := .here, holder := .person 1, payload := .body .none }],
    standsOn := [s1] }

#guard ok Table.v5 hMade5 && allTaken lMade5
#guard judge Table.v5 bMade5 lMade5.state voiceAndHere == .refused .backed
#guard judgeM_noC18 bMade5 lMade5.state voiceAndHere == .taken
```
- **Lean answered:** EXIT 0; `#guard`s pass; `Neon3D.aVoiceIsItsOwnersOwnAct_mutant` verified with axioms `[propext, Quot.sound]`.

### Break 9 — `T_NonEscalation.nonEscalation` (Laws 24, 55, 60)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_G_H_I_J_T_U.lean`, lines 1970–2053, 2124–2145).
- **Law vs. statement:** Independently of its settled part-1 falsities (`next-edition.md` L23 `idsOf`, L29 `bodyOf`, and L30 `baseStep` stamp on line 99), part 4 of `proofs/Machine/Laws/T_NonEscalation.lean` has two unsettled weaknesses:
  1. **Remend bug violating Law 60 (`lendsHerMakerRight`, line 38):** Stage 3's remend defined `lendsHerMakerRight` to test `| .person p, .agent n => n.person == p` instead of `(n, p) ∈ (policyFor b l.state a).agents`. Law 60 states: "Until it is kept for an agent, a lend to that agent is a lend to someone else's agent" (`cause-map.md` C1: "the id alone makes nothing hers"). At reached base `hNoHers = [.base giveMaker]` (with `agents == []`), person 4 lending her `.maker` right to unrecorded agent `⟨4, 9⟩` is refused `.backed` by the core, while `lendsHerMakerRight` returns `true`.
  2. **Part 4 line 119 omits `q.give = true` for non-person borrowers:** Line 119 states `st.holder.isPerson = true → st.holder ≠ a.sender.who → q.give = true`, passing vacuously whenever `st.holder` is someone else's agent or a stored reaction (Law 24 + Law 60 + `Core.lean:1600`). At reached lane `hNoGive`, person 4 holds write+see without `give` and lends to `.reaction 7`: the core refuses `.backed`, while line 119 holds vacuously.
- **Scratch content (`Break_G_H_I_J_T_U.lean`):**
```lean
#guard ok Table.v5 hNoHers && allTaken lNH
#guard (policyFor bNH lNH.state lendMakerNoHers).agents == []
#guard judge Table.v5 bNH lNH.state lendMakerNoHers == .refused .backed
#guard lendsHerMakerRight lNH.state lendMakerNoHers lendMakerSt == true

#guard ok Table.v5 hNoGive && allTaken lNoGive
#guard judge Table.v5 bNoGive lNoGive.state lendNoGiveToReact == .refused .backed
#guard !((Party.reaction 7).isPerson)

theorem T_part4_weakness :
    (∀ (s : State) (a : Act) (st : Start) (m : Item) (p : Nat) (n : AgentId),
      m ∈ s.started → st.src = some m.id → m.kind = .maker →
      m.holder = .person p → stands s.started s.ended m.id = true →
      a.sender.who = .person p → st.holder = .agent n → n.person = p →
      lendsHerMakerRight s a st = true) ∧
    (∀ (st : Start) (a : Act) (q : Right),
      st.holder.isPerson = false →
      (st.holder.isPerson = true → st.holder ≠ a.sender.who → q.give = true))
-- Axioms: [propext, Classical.choice, Quot.sound]
```
- **Lean answered:** EXIT 0; all `#guard`s pass; `Neon3GHIJTU.T_part4_weakness` verified with axioms `[propext, Classical.choice, Quot.sound]`.

### Break 10 — `G_PartsReading.replacesNamesARowOfItsCellAndNeedsSee` (Laws 39, 59)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_G_H_I_J_T_U.lean`, lines 44–213).
- **Law vs. statement:** Law 39 ("`:replaces` is optional, names one row of its cell and needs see") read with Law 59 ("A verdict reads her standing from those ids and nowhere else"; K261). `Core.lean` checks `seeOk` (a see right in `stood a started`, named in `a.standsOn`). `G_PartsReading.lean:157` checks only `maySee l.state a.sender.who a.place = true` (any see right she holds, named or unnamed). (Missed by Fable.)
- **Lean witness & mutant proof:** `judgeM_G_rep` reverts K261 in `namesHers_G_rep` and `startBacked_G_rep` to check `maySee`. At reached lane 5 (`hGRep`), person 4 holds separate write-only (`gWrId`) and see-only (`gSeeId`) gives, and sends `repUnnamedSee` replacing row `r0` while standing ONLY on `gWrId`. The core refuses `.live`; `judgeM_G_rep` takes it and satisfies `replacesNamesARowOfItsCellAndNeedsSee` unconditionally.
- **Scratch content (`Break_G_H_I_J_T_U.lean`):**
```lean
theorem replacesNamesARowOfItsCellAndNeedsSee_mutant : stmtG_rep (judgeM_G_rep Table.v5)
-- Axioms: [propext, Classical.choice, Quot.sound]

#guard ok Table.v5 hGRep && allTaken lGRep
#guard maySee lGRep.state (.person 4) (.part 5) == true
#guard judge Table.v5 bGRep lGRep.state repUnnamedSee == .refused .live
#guard judgeM_G_rep Table.v5 bGRep lGRep.state repUnnamedSee == .taken
```
- **Lean answered:** EXIT 0; `#guard`s pass; `Neon3GHIJTU.replacesNamesARowOfItsCellAndNeedsSee_mutant` verified with axioms `[propext, Classical.choice, Quot.sound]`.

### Break 11 — `G_PartsReading.aReceiptIsReadByItsSenderAndTheOwners` (Laws 40, 60)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_G_H_I_J_T_U.lean`, lines 214–314).
- **Law vs. statement:** Law 40 ("A refused act is read by its sender, the lane's owners and, for an agent's act, the person whose agent it is (law 60), and by nobody else"). Edition-3 C12 fixed `actRoot` (`Core.lean:966–969`) so an agent the base keeps for nobody gets `root := .agent n`, not its lender. Yet `G_PartsReading.lean:337–338` restricts the hypothesis to persons or agents recorded in `pol.agents` (its docstring lines 324–326 still falsely claim the core gives unrecorded agents' receipts to the lender). (Distinct from `next-edition.md` L22, which is about stored reactions; missed by Fable.)
- **Lean witness & mutant proof:** `stepM_G_preC12` reverts C12's unrecorded-agent fix in `actRoot_preC12`. At reached lane 5 (`hUnrecAg`), non-owner person 4 lends part 5 (see-only) to unrecorded agent `⟨4, 9⟩` (`agents == []`), and agent 9 sends refused row `ag9RefusedRow`. The core hides the receipt from person 4 (1 receipt); `stepM_G_preC12` leaks it to person 4 (2 receipts) and still satisfies `aReceiptIsReadByItsSenderAndTheOwners`.
- **Scratch content (`Break_G_H_I_J_T_U.lean`):**
```lean
theorem aReceiptIsReadByItsSenderAndTheOwners_mutant (H : aReceiptIsReadByItsSenderAndTheOwners) :
    stmtG_rec stepM_G_preC12
-- Axioms: [propext]

#guard ok Table.v5 hUnrecAg && allTaken lUnrec
#guard (bUnrec.at (judgingPoint Table.v5 lUnrec.state ag9RefusedRow).base).agents == []
#guard lUnrec.answer Table.v5 bUnrec ag9RefusedRow == .judged (.refused .backed)
#guard ((lUnrec.step Table.v5 bUnrec ag9RefusedRow).seenBy 4).receipts.length == 1
#guard ((stepM_G_preC12 Table.v5 bUnrec lUnrec ag9RefusedRow).seenBy 4).receipts.length == 2
```
- **Lean answered:** EXIT 0; `#guard`s pass; `Neon3GHIJTU.aReceiptIsReadByItsSenderAndTheOwners_mutant` verified with axioms `[propext]`.

### Break 12 — `A_Record.aVerdictReadsOnlyThePersonsItNames` (via `Policy.sameByLaw3`, Laws 3, 55)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_A_B.lean`, lines 12–61).
- **Law vs. statement:** Law 3 permits a verdict to read an agent's lend in `makers` ONLY "in a lane it made while the lane is a draft" (and when making an unmade lane, Law 55). Remend's `A_Record.Policy.sameByLaw3` (`A_Record.lean:225`) demands `makers` agreement whenever `a.place.isPart = false ∨ a.sender.who.isPerson = false` — i.e., for ANY non-person sender (agent, reaction, or system) even on a part in a non-draft lane made by a person.
- **Lean witness & mutant proof:** `judgeM_A` refuses `.policy` if `a.place.isPart && !a.sender.who.isPerson` and `(policyFor base s a).makers` contains an entry for `a.sender.who`. At reached non-draft lane `hNonDraft` (made by person 1, who lends part 5 to agent `⟨4, 9⟩`), the core takes `agRowND` under both `bND` and `bND_withMaker`; `judgeM_A` refuses under `bND_withMaker` yet satisfies `aVerdictReadsOnlyThePersonsItNames`.
- **Scratch content (`Break_A_B.lean`):**
```lean
def judgeM_A (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if a.place.isPart && !a.sender.who.isPerson &&
      !((policyFor base s a).makers.filter (fun m => m.2.1 == a.sender.who)).isEmpty
  then .refused .policy
  else judge Table.v5 base s a

theorem aVerdictReadsOnlyThePersonsItNames_mutant (H : aVerdictReadsOnlyThePersonsItNames) :
    ∀ (b₀ base base' : BaseRecord) (l : Line) (a : Act),
      ReachedLane Table.v5 b₀ l →
      Policy.sameByLaw3 a (policyFor base l.state a) (policyFor base' l.state a) →
      judgeM_A base l.state a = judgeM_A base' l.state a
-- Axioms: [propext]

#guard ok Table.v5 hNonDraft && allTaken lND
#guard judge Table.v5 bND lND.state agRowND == .taken
#guard judge Table.v5 bND_withMaker lND.state agRowND == .taken
#guard judgeM_A bND lND.state agRowND == .taken
#guard judgeM_A bND_withMaker lND.state agRowND == .refused .policy
```
- **Lean answered:** EXIT 0; `#guard`s pass; `Neon3AB.aVerdictReadsOnlyThePersonsItNames_mutant` verified with axioms `[propext]`.

### Break 13 — `B_Judging.nobodyElseUsesHerIds` (Law 54)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_A_B.lean`, lines 267–302).
- **Law vs. statement:** Law 54 ("The gate checks the sender's half, so nobody else can use her ids"). `B_Judging.lean:192–197` states only `(l.answer ... = .used ∨ ∃ v, l.answer ... = .again v) → ...` — a converse that says nothing when `Line.answer` accepts an act under another sender's id or never returns `.used`/`.again`.
- **Lean witness & mutant proof:** Mutant `ansM_noIdsOnce` / `stepM_noIdsOnce` skips `idOk` and `held` entirely (calling `judge` directly). On reached lane `lW` (`hWrite`), Bob (`pers 1`) writes a row under Alice's act id `.picked (.person 4) 0 99`: the core refuses `.code`, `ansM_noIdsOnce` takes it, and `nobodyElseUsesHerIds_mutant` holds vacuously.
- **Scratch content (`Break_A_B.lean`):**
```lean
def ansM_noIdsOnce (b : BaseRecord) (l : Line) (a : Act) : Answer :=
  .judged (judge Table.v5 b l.state a)

theorem nobodyElseUsesHerIds_mutant : stmtB_nobody ansM_noIdsOnce stepM_noIdsOnce := by
  intro b l a _ h
  rcases h with h | ⟨v, h⟩ <;> simp [ansM_noIdsOnce] at h
-- Axioms: [propext]

#guard lW.answer Table.v5 bW bobUnderAliceId == .judged (.refused .code)
#guard ansM_noIdsOnce bW lW bobUnderAliceId == .judged .taken
```
- **Lean answered:** EXIT 0; `#guard`s pass; `Neon3AB.nobodyElseUsesHerIds_mutant` verified with axioms `[propext]`.

### Break 14 — `F_Identity.everyKindSitsWhereTheTableSays` (Law 57)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_E_F.lean`, lines 792–1098).
- **Law vs. statement:** Law 57 with stage-1 B13 (`Core.lean:1311`): a `.narrowing` must sit at the narrowed permission's place, not just any part (and `.keyLeave` sits at its holder's person record, `st.holder = .person p`, omitted at line 184). `F_Identity.lean:176–178` requires only `∃ n, a.place = .part n` for `.narrowing`. (Missed by Fable.)
- **Lean witness & mutant proof:** `judgeM_F_noB13` drops B13 from `placed`. At reached lane 5 (`hNar`), owner 1 narrows person 4's part-5 give `g1to4Id` in an act placed on part 6 (`narWrongPart`): the core refuses `.code`; `judgeM_F_noB13` takes it and satisfies `everyKindSitsWhereTheTableSays` unconditionally.
- **Scratch content (`Break_E_F.lean`):**
```lean
theorem everyKindSitsWhereTheTableSays_mutant : stmtF_sits (judgeM_F_noB13 Table.v5)
-- Axioms: [propext, Quot.sound]

#guard ok Table.v5 hNar && allTaken lNar
#guard judge Table.v5 bNar lNar.state narWrongPart == .refused .code
#guard judgeM_F_noB13 Table.v5 bNar lNar.state narWrongPart == .taken
```
- **Lean answered:** EXIT 0; `#guard`s pass; `Neon3EF.everyKindSitsWhereTheTableSays_mutant` verified with axioms `[propext, Quot.sound]`.

### Break 15 — `J_Limits.aSettingAboveTheCapIsKept` (Law 50)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_G_H_I_J_T_U.lean`, lines 1097–1969).
- **Law vs. statement:** Law 50 ("Any one owner sets the lane's limits ... A setting above the cap is kept"). In `J_Limits.lean:52–83`, part 1 inspects only the table field `(Table.v5.entry .limit).startedBy = .oneOwner`, and part 5 is existential (`∀ c n, c < n → ∃ b l a p, ...`), which is satisfied by a 1-owner lane. Nothing enforces on `judge` that one owner alone can set a limit in a multi-owner lane. (Fable noted this by hand in `R4/sections/S_DualSilence+J_Limits-break.md:112`; never mended.)
- **Lean witness & mutant proof:** `judgeM_J` / `answerM_J` / `stepM_J` require `tBacked` whenever setting a `.limit` in a 2+ owner lane (leaving 1-owner lanes unchanged). At reached 2-owner lane `hTwoOwn` (`seats = [1, 4], T = 2`), owner 1 setting a limit alone (`oneOwnerSetsLim`) is taken by the core and refused `.backed` by `judgeM_J`, while `aSettingAboveTheCapIsKept_mutant` proves `judgeM_J`/`answerM_J`/`stepM_J` satisfy ALL FIVE CONJUNCTS of `aSettingAboveTheCapIsKept`.
- **Scratch content (`Break_G_H_I_J_T_U.lean`):**
```lean
def startBacked_J ... : Bool :=
  if st.kind == .limit then
    startBacked t a started sent ended now si st outside roots &&
    ((ownerState started).all (fun x => x.2.seats.length < 2) || tBacked t a started sent now)
  else startBacked t a started sent ended now si st outside roots

theorem aSettingAboveTheCapIsKept_mutant (H : aSettingAboveTheCapIsKept) :
    stmtJ_cap judgeM_J answerM_J stepM_J
-- Axioms: [propext, Classical.choice, Quot.sound]

#guard ok Table.v5 hTwoOwn && allTaken lTwoOwn
#guard judge Table.v5 bTwoOwn lTwoOwn.state oneOwnerSetsLim == .taken
#guard judgeM_J Table.v5 bTwoOwn lTwoOwn.state oneOwnerSetsLim == .refused .backed
```
- **Lean answered:** EXIT 0; `#guard`s pass; `Neon3GHIJTU.aSettingAboveTheCapIsKept_mutant` verified with axioms `[propext, Classical.choice, Quot.sound]`.

### Break 16 — `E_Permissions.eachOfTheFourCanEndAPermission` (Law 28)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_E_F.lean`, lines 338–402, and `Break_G_H_I_J_T_U.lean`, lines 358–361).
- **Law vs. statement:** Law 28 ("A permission can be ended by its holder, by its giver while the right she gave it from stands, by a lender above it, or by an owner"). `E_Permissions.lean:104–116` checks only the internal helper `endBacked = true`, never `judge = .taken` or `seesItem` (verified syntactically by `run_cmd`: `Machine.Laws.eachOfTheFourCanEndAPermission` uses neither `Machine.judge` nor `Machine.seesItem`). (Fable noted this by hand in `R4/sections/E_Permissions-break.md:57`; never mended.)
- **Lean witness & mutant proof:** Because `Table.v5.hiddenIsMissing = true`, `judge` refuses an end with `.live` if `seesItem` is false before ever reaching `endBacked`. Mutant `judgeM_E_noGiver` drops the giver arm from `seesItem_noGiver`: at reached lane `hGiver` (owner 1 gives to 4, 4 gives to 5), giver 4 ending 5's give (`giverEnds`) has `endBacked == true` (so `eachOfTheFourCanEndAPermission` holds verbatim), core returns `.taken`, and `judgeM_E_noGiver` refuses `.live`.
- **Scratch content (`Break_E_F.lean` + `Break_G_H_I_J_T_U.lean`):**
```lean
#guard ok Table.v5 hGiver && allTaken lG
#guard endBacked Table.v5 (Table.v5.idsOf giverEnds) lG.state.started lG.state.sent lG.state.ended
         (judgingPoint Table.v5 lG.state giverEnds) g4to5Id == true
#guard judge Table.v5 bG lG.state giverEnds == .taken
#guard judgeM_E_noGiver Table.v5 bG lG.state giverEnds == .refused .live

-- In Break_G_H_I_J_T_U.lean:
run_cmd do
  let env ← getEnv
  let some dE := env.find? `Machine.Laws.eachOfTheFourCanEndAPermission | throwError "missing"
  let usedE := (dE.value?.getD default).getUsedConstants
  if usedE.contains `Machine.judge || usedE.contains `Machine.seesItem then
    throwError "unexpectedly uses judge or seesItem"
```
- **Lean answered:** EXIT 0; all `#guard`s and `run_cmd` check pass.

### Break 17 — `E_Permissions.aPermissionKeepsWhoGaveItAndWhatFrom` (Laws 26, 54)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_E_F.lean`, lines 403–498).
- **Law vs. statement:** Law 26 ("Every permission, an ownership among them, has its own id (made as law 54 says), and keeps the name of who gave it and the id of the permission it was given from and, when it is lent, the id of the permission it is lent from"). `E_Permissions.lean:200–210` restricts to `st.kind = .given ∨ st.kind = .lent`, omitting `.release` and `.hand` (both in `isPermission`) as well as `.ownership`. (Fable noted this by hand in `R4/sections/E_Permissions-break.md:62`; never mended.)
- **Lean witness & mutant proof:** Mutant `stepM_dropRelHand` wipes `giver`, `givenFrom`, and `lentFrom` to `none` on `.release` and `.hand`. At reached lane 5 (`hRelBase`), owner 1 starts `relAct` (`.release` to reaction 7): core stores `(some (.person 1), some s1E)`, mutant stores `(none, none)`, and `aPermissionKeepsWhoGaveItAndWhatFrom_mutant` proves `stepM_dropRelHand` satisfies the statement.
- **Scratch content (`Break_E_F.lean`):**
```lean
theorem aPermissionKeepsWhoGaveItAndWhatFrom_mutant (H : aPermissionKeepsWhoGaveItAndWhatFrom) :
    stmtE_keeps stepM_dropRelHand
-- Axioms: [propext, Quot.sound]

#guard lRel.answer Table.v5 bRel relAct == .judged .taken
#guard (find (lRel.step Table.v5 bRel relAct).state.started relId).map (fun x => (x.giver, x.lentFrom))
        == some (some (.person 1), some s1E)
#guard (find (stepM_dropRelHand Table.v5 bRel lRel relAct).state.started relId).map (fun x => (x.giver, x.lentFrom))
        == some (none, none)
```
- **Lean answered:** EXIT 0; `#guard`s pass; `Neon3EF.aPermissionKeepsWhoGaveItAndWhatFrom_mutant` verified with axioms `[propext, Quot.sound]`.

### Break 18 — `G_PartsReading.whatJudgesAWriterIsHersToLearn` (Law 36)
- **Kind & Mark:** The statement is weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_G_H_I_J_T_U.lean`, lines 315–362).
- **Law vs. statement:** Law 36 ("What judges a writer is hers to learn, whether she sees the part or not: the part's limit, the base's cap, the global rules, the part's act-only rules, the point she was judged at"). Edition-3 C20 added `Line.hersToLearnAt` (`Core.lean:2553`) to return the base's `cap` and `globalRules`. `G_PartsReading.lean:373–388` never mentions `hersToLearnAt` (its docstring lines 370–372 still carry the stale edition-2 note that cap and global rules are absent), so any broken `hersToLearnAt` returning `(none, [])` passes untouched. (Missed by Fable.)
- **Lean witness & verification:** At reached history `hCapRule` (base sets `cap = 3` and `globalRule = .valueAtMost 10`, lane 5 made), `hersToLearnAt` returns `{ limit := none, rules := [], cap := some 3, globalRules := [.valueAtMost 10] }` while `hersToLearn` returns `(none, [])`; `run_cmd` proves `Machine.Laws.whatJudgesAWriterIsHersToLearn` does not reference `Machine.Line.hersToLearnAt`.
- **Scratch content (`Break_G_H_I_J_T_U.lean`):**
```lean
#guard ok Table.v5 hCapRule && allTaken wCR.base.1 && allTaken lCR
#guard lCR.hersToLearnAt Table.v5 bCR (.part 5) ==
         { limit := none, rules := [], cap := some 3, globalRules := [.valueAtMost 10] }
#guard lCR.hersToLearn Table.v5 (.part 5) == (none, [])

run_cmd do
  let env ← getEnv
  let some d := env.find? `Machine.Laws.whatJudgesAWriterIsHersToLearn | throwError "missing"
  let used := (d.value?.getD default).getUsedConstants
  if used.contains `Machine.Line.hersToLearnAt then
    throwError "unexpectedly uses Line.hersToLearnAt"
```
- **Lean answered:** EXIT 0; all `#guard`s and `run_cmd` check pass.

### Breaks 19 & 20 — `U_NonInterference.nonInterference` and `U_NonInterference.nonInterferenceForNamesNotHidden` (Laws 25, 28, 35, 36)
- **Kind & Mark:** Both statements are weak · **Checked in Lean** (`proofs/.lake/scratch/neon-3/Break_G_H_I_J_T_U.lean`, lines 2054–2165).
- **Law vs. statement:** Independently of their settled C12 falsity (`next-edition.md` L22 / `LawsCheck`: `nonInterference_false`, `nonInterferenceForNamesNotHidden_false`), both statements share the hypothesis `Line.differOnlyInHiddenUnder ... = true`, built on `State.rightHiddenUnder` (`U_NonInterference.lean:69–81`). Lines 78–79 copy edition 2's pre-C11 test:
  `(ancestors s.started true (s.started.length + 1) it.id).any (fun j => (find s.started j).any (fun x => x.holder == who))`
  omitting `&& stands s.started s.ended j` (edition-3 C11). Thus `State.rightHiddenUnder` NEVER considers a sub-lend under a *dead* lender `p` to be hidden from `p`, so neither `nonInterference` nor `nonInterferenceForNamesNotHidden` can catch a pre-C11 `Line.rightsSeenBy` leaking that sub-lend.
- **Lean witness & universal proof:** At reached lane pairs `hU1` vs `hU2` (`1 → 2 → 4 → 5 → 6`, then owner 1 ends `2 → 4`, killing 4's lend; `hU2` omits `5 → 6`), `Line.rightsSeenBy` (with C11) hides `l5to6Id` from dead lender person 4 (`lU1.rightsSeenBy (.person 4) == lU2.rightsSeenBy (.person 4)`), while pre-C11 `rightsSeenBy_preC11` leaks `l5to6Id` and distinguishes `lU1` from `lU2`. Yet `State.rightHiddenUnder` returns `false` on `l5to6Id` and `Line.differOnlyInHiddenUnder [] 4 lU1 lU2 == false`. `U_rightHiddenUnder_false_of_dead_ancestor` proves universally that `rightHiddenUnder` is always `false` whenever `p` holds any ancestor `j` (live or ended).
- **Scratch content (`Break_G_H_I_J_T_U.lean`):**
```lean
#guard ok Table.v5 hU1 && allTaken lU1 && ok Table.v5 hU2 && allTaken lU2
#guard !(lU1.rightsSeenBy (.person 4)).any (·.id == l5to6Id)
#guard lU1.rightsSeenBy (.person 4) == lU2.rightsSeenBy (.person 4)
#guard (rightsSeenBy_preC11 lU1 (.person 4)).any (·.id == l5to6Id)
#guard rightsSeenBy_preC11 lU1 (.person 4) != rightsSeenBy_preC11 lU2 (.person 4)
#guard (find lU1.state.started l5to6Id).map (fun it => lU1.state.rightHiddenUnder [] 4 it) == some false
#guard Line.differOnlyInHiddenUnder [] 4 lU1 lU2 == false

theorem U_rightHiddenUnder_false_of_dead_ancestor (agents : List (AgentId × Nat)) (s : State)
    (p : Nat) (it j : Item)
    (hj : j.id ∈ ancestors s.started true (s.started.length + 1) it.id)
    (hfind : find s.started j.id = some j) (hhold : j.holder = .person p) :
    s.rightHiddenUnder agents p it = false
-- Axioms: [propext, Quot.sound]
```
- **Lean answered:** EXIT 0; all `#guard`s pass; `Neon3GHIJTU.U_rightHiddenUnder_false_of_dead_ancestor` verified with axioms `[propext, Quot.sound]`.

---

## Notable Lean checks on settled statements (not counted)

Three statements whose causes are already in `R4/next-edition.md` were checked in Lean and sharpen the existing stage-3 record:

1. **`I_Beside.bytesAndAVaultEntryAreErasedByTheirPersonOrByT` — PROVED FALSE ON THE FROZEN CORE** (`next-edition.md` L29, correcting `LawsCheck.lean` "stuck; looks true" and `R4/sections/I_Beside-break.md:47` "holds").
   - In `proofs/.lake/scratch/neon-3/Break_G_H_I_J_T_U.lean` (lines 1041–1096), at reached base `hEraseVault = [.base voteEraseVault]` on `d1`, owner 1 sends `eraseVaultWithNames` at `.person 4` ending person 4's vault `97` while also starting a `.keyLeave` whose payload is `.names dummyC none`. `payloadOk` accepts `.names` on `.keyLeave` (`next-edition.md` L29), so `judge` returns `.taken`, contradicting `I_Beside.lean:142` (`∀ st ∈ a.starts, (bodyOf st).isSome = true`).
   ```lean
   theorem bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false :
       ¬ bytesAndAVaultEntryAreErasedByTheirPersonOrByT
   -- Axioms: [propext]
   ```
   - **Lean answered:** EXIT 0; `Neon3GHIJTU.bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false` verified with axioms `[propext]`.

2. **`B_Judging.aTakenRowMeetsEveryRule` — pre-C4 `rowsFor` mutant verified in Lean** (`next-edition.md` L18, correcting `R4/sections/B_Judging-break.md:52`, which claimed "The `rowsFor` line of `next-edition.md` is no break in B").
   - In `proofs/.lake/scratch/neon-3/Break_A_B.lean` (lines 303–565), `judgeM_rowsFor` replaces `viewOf.rows` with `s.rowsFor a.sender.who a.place` (edition-2 pre-C4). On `Machine.LawsPairs.C4.hM`, person 4 writing a row naming only write give `GW` (while holding unnamed see give `GS`) under `rowsAtMost 5` is refused `.rule` by the core and taken by `judgeM_rowsFor`, while `aTakenRowMeetsEveryRule_mutant_rowsFor` proves `judgeM_rowsFor` satisfies `aTakenRowMeetsEveryRule` unconditionally (`[propext, Quot.sound]`).

3. **`T_NonEscalation.nonEscalation` (line 99) — `next-edition.md` L30 independently falsifies line 99.**
   - In `proofs/.lake/scratch/neon-3/Break_G_H_I_J_T_U.lean` (lines 2018–2053), on reached base `hRevokeVoice = [.base addKey12, .base voiceKey11, .base revokeKey11]`, `baseStep` stamps `voiceKey11` with `j.point.base = 2` (`b.length`) while `b` only has indices 0 and 1. After `revokeKey11` appends point 2 without key 11, `bRV.at j.point.base` reads point 2 (`signed == false`), breaking `T_NonEscalation.lean:99` even when `idsOf` (L23) and `bodyOf` (L29) are respected.

---

## What we did not get to

- **Statements outside `R4/neon-3-list.md`:** Did not re-audit the unchanged statements not on `R4/neon-3-list.md` (such as `S_DualSilence` and the three older voice statements in `proofs/Machine/Statements.lean`), per the brief's scope.
- **Formal proofs for `holds` rows:** The 74 `holds` verdicts were checked by reading `LAWS.md`, `Core.lean`, `LawsDefs.lean`, and `Machine/Laws/*.lean` and cross-checking against stage-3 break reports; none was formally proved in Lean here (marked **Worked by hand** and not claimed certain).
- **Full mutant theorems for Breaks 16 and 18:** For `E_Permissions.eachOfTheFourCanEndAPermission` and `G_PartsReading.whatJudgesAWriterIsHersToLearn`, the Lean checks prove syntactic non-reference to `judge`/`seesItem` and `Line.hersToLearnAt` via `run_cmd` paired with concrete reached-state `#guard` witnesses, rather than constructing a parametric wrapper `stmt` theorem (which holds trivially by non-reference).
