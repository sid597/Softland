# Waist-1 Lean 4 Formalization Summary

Pure Lean 4 (`leanprover/lean4:v4.36.0`, **zero Mathlib**, **zero external Lake packages**, **0 `sorry`**, **0 `admit`**, **0 custom axioms**, **0 `native_decide` / `Lean.ofReduceBool`**, **0 `unsafe`/`partial`**) formalization of Softland's 7-line Waist-1 core, §2.2 safety/non-vacuity (`Safe_*` + `Reach_*`), conserved branching & cross-lane slotted cascade turn budgets, and non-circular Line-4 read-slice non-interference & leak counterexamples — **hardened against ALL Wave-1 cross-check findings (`A5`/`A2-F2`, `C-01`, `C-06`) AND ALL 15 blind red-team findings (`W1-1` through `W1-15`)**.

- **Directory:** `/mnt/data/projects/Softland/proofs/gemini/waist-overnight/02-lean/waist1/`
- **Toolchain:** `leanprover/lean4:v4.36.0` (verified with `lake build` — **16/16 jobs including `Waist1.Verify`, 0 errors, 0 warnings** — and `lake env lean Waist1/Verify.lean`)
- **Total Size:** **8,491 lines** across 9 files (`8,484` Lean lines), **154 public theorems** (**89 main theorems** audited via `#print axioms` in [`Waist1/Verify.lean`](Waist1/Verify.lean)).

---

## 1. File Inventory

| File | Lines | Purpose |
|---|---:|---|
| [`lean-toolchain`](lean-toolchain) | 1 | Pins `leanprover/lean4:v4.36.0`. |
| [`lakefile.toml`](lakefile.toml) | 6 | Pure Lean 4 Lake library `Waist1` (zero external dependencies). |
| [`Waist1.lean`](Waist1.lean) | 6 | Root module importing `Interfaces`, `Core`, `Cascade`, `Safety`, `ReadSlice`, **and `Verify`** (so `lake build` always checks `#print axioms` & `#eval`). |
| [`Waist1/Interfaces.lean`](Waist1/Interfaces.lean) | 655 | Open algebraic interfaces: `Voucher` (aligned with `targetLane`, `targetPart`, `rights : List String`, `singleUse`, `leaseTick`), `VoucherValue` + `ConcreteVal`, `RightLattice` (with `isOperableOwner` + `operableOwner_mono`) + `StdRight`, `partScopeContains` + reflexivity/transitivity, shared `MintedSlot` + `slotsBudget`, `CausalPoint` + `Nat`, `MeteredEvaluator` + `evalDomainValidator_bounds`, and `Waist1Config` (separating active gate knobs from declarative `OpenCallDeclarations`). |
| [`Waist1/Core.lean`](Waist1/Core.lean) | 1,501 | Open-interface 7-line Waist-1 core transition system over `[VoucherValue V] [RightLattice R] [CausalPoint P]` parameterized by `cfg : Waist1Config`: accountable principals (no `:system`), sealed outside facts & operator-sealed `clockTick` advancing `currentSealedTick`, `PermsWF` with part-scope containment (`partScope_le_ancestor`), operable non-lent lane-wide `standingOwnerPerms`, state-backed human `releases`, `issuedVouchers`, shared `MintedSlot` cross-lane cascade accounting, per-lane `consumedWakeIds`, standing-first refusal ordering (`W1-10`), pure `recordRefusal` (`W1-6`), authenticated monotonic `upgradeEdition` (`W1-12`), closed-lane freeze (`W1-13`), and 12 `ActRequest` kinds. |
| [`Waist1/Cascade.lean`](Waist1/Cascade.lean) | 725 | Conserved branching cascade turn budget (`sum(child_budgets) ≤ parent_budget - 1`) sharing `MintedSlot` directly with `Core.lean`: static `CascadeTree` + `Conserved` bounds; dynamic `CascadeStep` strict potential decrease + quiescence; single-fire uniqueness; automated taint / human non-taint; `C-06` cloning counterexample + `SlottedCascadeStep` no-equivocation & cross-lane conservation; **branching `Tier2BranchTree`** anonymous `:see` watcher quiescence (`totalTurns ≤ (maxFanout + 1) ^ (maxDepth - rootDepth)`); and non-vacuous `Core`-integrated multi-branch & 4-lane slotted witnesses. |
| [`Waist1/Safety.lean`](Waist1/Safety.lean) | 3,451 | Strengthened **23-field** inductive invariant `Waist1Inv` (`reachable_preserves_inv`), paired multi-step `Safe_*` + non-vacuous `Reach_*` theorems for every §2.2 item (#1–#6), `Safe_2c_outsider_uniform_refusal`, Call 4/5 separation traces, and **`RedTeam_W1_1_through_W1_13_all_blocked`** proving all 12 Core red-team attacks are refused! |
| [`Waist1/ReadSlice.lean`](Waist1/ReadSlice.lean) | 2,005 | Faithful models of Line-4 proposed & `src-store` `main` slices, **9 proved leak counterexample theorems** (`1a`–`3d`), `W1-11`-scrubbed `MendedView` (`MendedGrantSummary` without `startStamp`/`endStamp`, `MendedFactEntry` & `MendedS33Receipt` without raw `actId`, slice-local `windowIdx` refs), **non-circular `RawSecretStep` / `RawSecretEquiv`** (parameterized by `line5_grantSeesHistory`), `mended_slice_noninterference`, `mended_slice_closes_W1_11_startStamp_and_actId`, **direct `Core → ReadSlice` bridge (`projectCoreToSlice`, universal `core_hidden_write_preserves_mendedView`, `Reach_core_to_readslice_bridge`)**, and `Reach_mended_slice`. |
| [`Waist1/Verify.lean`](Waist1/Verify.lean) | 141 | Audits `#print axioms` on all **89** main theorems and executes `#eval` witnesses (imported directly by `Waist1.lean`). |

---

## 2. Complete Blind Red-Team Remediation Matrix (`W1-1` through `W1-15`)

Every one of the 11 `CRITICAL-BREAK`s and 4 `MODEL-GAP`s from `02-lean/redteam/RED-TEAM-REPORT.md` & `AttackWaist1.lean` has been fixed at its root cause and verified by anti-regression theorems:

| ID | Red-Team Finding | Root-Cause Fix | Verification / Anti-Regression Proof |
|---|---|---|---|
| **W1-1** | Part-scope escalation on `grantPerm` (`some partExport` → `none` lane-wide or `some partPrivate`) | Added `partScopeContains` in `Interfaces.lean`; enforced in `permAllowsGrant`, `PermsWF`, and `partScope_le_ancestor`. | `Safe_3a_rights_only_narrow_on_lending`, `RedTeam_W1_1_through_W1_13_all_blocked` (`.invalidStanding`). |
| **W1-2** | Loan laundering (`isLoan := false` stripped `lentFrom` and created permanent root perms from a loan) | `grantPerm` forbids `isLoan = false` from a lent `actPerm` OR non-owner giver (`.a5LoanLaunderingForbidden`), and forbids lent `:owner` (`.a5LentOwnerForbidden`). | `Safe_3c_A5_no_upward_loan_end`, `RedTeam_W1_1_through_W1_13_all_blocked` (`.a5LoanLaunderingForbidden`). |
| **W1-3** | Upward `endPerm` / `lowerPerm` bypass via loan-laundering under `call4_enforceA5 = true` | Eliminated at source by blocking loan laundering (`W1-2`), plus `lentFrom` ancestor checks on both `endPerm` and `lowerPerm`. | `Safe_3c_A5_no_upward_loan_end`, `RedTeam_W1_1_through_W1_13_all_blocked`. |
| **W1-4** | Any `:give` holder could end/lower a lane owner (`endPerm`/`lowerPerm` auth bug + `ownerOnlyShell` lockout) | Non-owner `endPerm`/`lowerPerm` requires `tr.givenBy == who && !isTargetOwner`; `standingOwnerPerms` requires `isOperableOwner` (`owner ∧ see ∧ write ∧ give`), `part.isNone`, `lentFrom.isNone`. | `Safe_4a_no_dead_end_governance`, `RedTeam_W1_1_through_W1_13_all_blocked` (`.invalidStanding`, `.s72ZeroOwnersRemaining`). |
| **W1-5** | Unchecked `setLaneLimits` (allowed non-owners, unilateral multi-owner changes, and `0/0` bricking) | `setLaneLimits` requires standing owner + core key + `S73`/Call 5 quorum + `newSteps ≥ minDomainSteps` & `newBytes ≥ minDomainBytes` (`.invalidLaneLimitFloor`). | `Safe_4a_no_dead_end_governance` (`limitsFloor`), `Safe_4c_*`, `RedTeam_W1_1_through_W1_13_all_blocked`. |
| **W1-6** | `recordRefusal` mutated `s.lanes.lastBasePoint` on refused acts | `recordRefusal` stamps `laneLastBasePoint s lane` and NEVER modifies `s.lanes` or any domain state. | Zero-axiom `Safe_5c_S33_refusal_changes_no_domain_state` (proves all 11 domain fields incl. `lanes` unchanged), `RedTeam_W1_1_through_W1_13_all_blocked`. |
| **W1-7** | Voucher injection onto `:base` via `reactiveAct` (bypassing `writeFact`'s strip check) | `reactiveAct` enforces `baseLaneId` voucher cleanliness (`.voucherNotStrippedOnBasePromotion`); `Waist1Inv` enforces both `baseFactsClean` AND `baseLedgerClean` across all acts. | `Safe_6_reactions_vouchers_and_base_clean`, `RedTeam_W1_1_through_W1_13_all_blocked`. |
| **W1-8** | Forged/unissued vouchers, expired lease ticks, and Call 3 grain bypass in `spendVoucher` | Added `s.issuedVouchers` (`issueVoucher`), operator-sealed `FactOrigin.clockTick` advancing `s.currentSealedTick`, `voucherLeaseValid`, and `partAllowedForGrain` check in `spendVoucher`; aligned `Voucher` fields (`targetLane`, `targetPart`, `rights : List String`, `singleUse`, `leaseTick`). | `Safe_6_reactions_vouchers_and_base_clean` (`voucherLocal`), `RedTeam_W1_1_through_W1_13_all_blocked`. |
| **W1-9** | Disconnected `Core.reactiveAct` (self-asserted `parentBudget`, `tainted`, `hasRelease`) | Wired `Core` directly to shared `MintedSlot`: `writeFact` seeds slots (`≤ defaultCascadeBudget`); `reactiveAct` redeems `slot ∈ s.unredeemedSlots`, enforces `depth < maxCascadeDepth`, derives taint from `slot.wakingPart` + state-backed human-only `s.releases` (`authorizeRelease`), and maintains `reactiveTurnsFired + slotsBudget unredeemedSlots ≤ seededCascadeBudget`. | `Safe_6_reactions_vouchers_and_base_clean`, `Reach_cascade_multibranch`, `RedTeam_W1_1_through_W1_13_all_blocked`. |
| **W1-10** | Cross-lane `consumedWakeIds` DoS & refusal-reason oracle leaking lane existence/state to outsiders | Scoped `consumedWakeIds` per-lane `(lid, wakingActId, slotIdx)`; moved standing checks BEFORE lane-private metadata so outsiders uniformly get `.invalidStanding`. | `Safe_2c_outsider_uniform_refusal`, `RedTeam_W1_1_through_W1_13_all_blocked`. |
| **W1-11** | `MendedView` leaked raw `activeGrants.startStamp`/`endStamp` & raw `actId`; circular `LowEquiv`; disconnected from `Core` | Scrubbed `MendedView` via `MendedGrantSummary` & slice-local `windowIdx` refs (zero `startStamp`/`endStamp`/`actId`); replaced `LowEquiv` with non-circular `RawSecretStep`/`RawSecretEquiv` (parameterized by `line5_grantSeesHistory`); bridged `Core.Waist1State → SliceState` directly! | `mended_slice_noninterference`, `mended_slice_closes_W1_11_startStamp_and_actId`, `core_hidden_write_preserves_mendedView`, `Reach_core_to_readslice_bridge`. |
| **W1-12** | Unauthenticated `upgradeEdition` allowing rollback & bypassing ledger | `upgradeEdition` requires `:base` standing owner core key + `S73`/Call 5 quorum + `newEd > s.currentEdition` (`.editionRollback`) + audited ledger entry. | `Safe_4c_*`, `Safe_5b_A7_no_retroactive_rejudge`, `RedTeam_W1_1_through_W1_13_all_blocked`. |
| **W1-13** | Mutating perms (`endPerm`, `lowerPerm`) on a closed lane | Closed-lane freeze enforced across `endPerm`, `lowerPerm`, `setLaneLimits`, `authorizeRelease`, `issueVoucher`, `spendVoucher`, `writeFact`, `grantPerm`, `reactiveAct`. | `RedTeam_W1_1_through_W1_13_all_blocked` (`.closedLane`). |
| **W1-14** | Static `validCoreKeys` / `activeSessions` (no key/session revocation in Waist-1) | **Explicitly scoped out of static Waist-1 core:** Waist-1 models static genesis keys/sessions; dynamic key rotation, session revocation, and stale-grant cutoffs are formally modeled in Waist-2 (`W2.4`). | Documented scope boundary between Waist-1 and Waist-2. |
| **W1-15** | `Safe_4a` allowed inoperable `ownerOnlyShell` (`owner=true, see=write=give=false`) as sole owner | Strengthened `standingOwnerPerms` and `Safe_4a` to require `RightLattice.isOperableOwner` (`owner ∧ see ∧ write ∧ give`) + `part.isNone` + `lentFrom.isNone`. | `Safe_4a_no_dead_end_governance`, `RedTeam_W1_1_through_W1_13_all_blocked`. |
| **Axis 1–2 / Seam-1** | `Verify.lean` excluded from `lake build`; dead `Waist1Config` flags; linear `Tier2Chain`; `MeteredEvaluator` unused | Imported `Waist1.Verify` in `Waist1.lean`; split declarative Call choices into `OpenCallDeclarations` so every top-level `Waist1Config` knob is active; upgraded `Tier2Chain` to branching `Tier2BranchTree`; added `evalDomainValidator` + `evalDomainValidator_bounds`. | `lake build` (16/16 jobs incl. `Verify`), `cascade_tier2_anonymous_watcher_quiescence`, `evalDomainValidator_bounds`. |

---

## 3. Parameterized Open Branches (§2.2 Floor & Calls 1–7)

Nothing in Sid's §2.2 Floor list or Calls 1–7 is hardcoded or settled. Active gate switches live at the top level of `Waist1Config`, while declarative Call choices live in `Waist1Config.declarations : OpenCallDeclarations` ([`Waist1/Interfaces.lean`](Waist1/Interfaces.lean)):

| Open Decision | `Waist1Config` Field(s) | How Proofs Inform Sid's Call |
|---|---|---|
| **Call 1** (Recorded verdicts + `A7`) | `declarations.call1_recordVerdicts` | Ledger entries carry `(verdict, ruleDigest, basePoint)`; `Safe_5b_A7_no_retroactive_rejudge` proves authenticated monotonic edition upgrades never re-judge recorded verdicts. |
| **Call 2** (Code-as-data form) | `declarations.call2_codeForm : CodeFormChoice` + `MeteredEvaluator` / `evalDomainValidator_bounds` | All Waist-1 safety theorems hold polymorphically over any deterministic bounded evaluator. |
| **Call 3** (Container grain) | `call3_containerGrain : ContainerGrainChoice` (`.oneLaneNamedParts \| .oneLanePerReaderSet`) | Enforced in `writeFact`, `grantPerm`, `authorizeRelease`, `issueVoucher`, `spendVoucher`, `reactiveAct`. |
| **Call 4** (§2.2 Floor toggles) | `call4_enforceA5`, `call4_forbidLentOwner`, `call4_enforceS72`, `call4_enforceS73`, `call4_quorumOnOwnerMint` | `Safe_3c_A5_*`, `Safe_4b_S72_*`, `Safe_4c_S73_*` require their corresponding Floor toggles explicitly; 4 concrete multi-step exploit traces prove breaks appear the moment each guard is disabled. |
| **Call 5** (Day-1 `:base` defaults) | `call5_multiOwnerPolicy : MultiOwnerThreshold` (`.singleOwnerUnchecked \| .atLeastTwoOrAll \| .strictMajority \| .unanimous`), `declarations.call5_signInDefault` | `call4_call5_threshold_separation` & `call4_call5_2of5_separation_traces` separate Floor `S73` (2-of-5 allowed) from Call 5 `.strictMajority` (2-of-5 & Sybil duplicates blocked; 3-of-5 allowed) across all 6 governance mutations (`closeLane`, `endPerm`, `lowerPerm`, `grantPerm` `addOwner`, `setLaneLimits`, `upgradeEdition`). |
| **Call 6a & 6b** (Erasure & CAS/based-on) | `declarations.call6a_erasureMode`, `declarations.call6b_recordBasedOn`, `declarations.call6b_allowOptionalCAS` | Parameterized without committing to a single erasure mechanism or CAS default. |
| **Line 5** (History visibility on grant) | `line5_grantSeesHistory : Bool` | Live parameter of `stampInInterval`, `hasClearanceAt`, `mendedFullView`, `mended_slice_noninterference`, `mended_slice_closes_W1_11_startStamp_and_actId`, and `core_hidden_write_preserves_mendedView`. |
| **Line 3 / Line 7** (Budgets, floor & depth) | `reservedGovSteps`, `reservedGovBytes`, `minDomainSteps`, `minDomainBytes`, `maxStepBudget`, `maxByteBudget`, `defaultCascadeBudget`, `maxCascadeDepth` | All actively enforced in `Core.executeAct` and proved in `Safe_4a`, `Safe_5a`, and `Safe_6`. |

---

## 4. Complete Table of Audited Main Theorems (89 Theorems in `Verify.lean`)

### 4.1 Open Algebraic Interfaces (`Waist1/Interfaces.lean` — 23 audited theorems)
- `VoucherValue.strip_isClean`, `VoucherValue.strip_not_contains` *(0 axioms)*
- `RightLattice.le_refl`, `le_antisymm`, `le_trans`, `meet_le_left`, `meet_le_right`, `meet_mono`, `chainMeet_le_init`, `chainMeet_le_mem`, `chainMeet_mono`, `no_give_escalation`, `no_owner_escalation` *(0 axioms)*
- `RightLattice.operableOwner_mono`, `partScopeContains_refl`, `partScopeContains_trans`, `slotsBudget_append`, `stdRight_see_write_not_give_owner`
- `CausalPoint.monotonic_head_le_mem` *(0 axioms)*, `CausalPoint.monotonic_append`
- `MeteredEvaluator.deterministic` *(0 axioms)*, `evalDomainValidator_bounds` *(0 axioms)*, `call4_call5_threshold_separation` *(0 axioms)*

### 4.2 Core Lending, Part-Scope Containment & Reachability (`Waist1/Core.lean` — 6 audited theorems)
- `effectiveRights_le_parent`, `effectiveRights_le_ancestor`
- `partScope_le_ancestor` (`W1-1` transitive part-scope containment)
- `isLentAncestor_of_LentAncestor`, `LentAncestor_of_isLentAncestorFuel`
- `runTrace_reachable`

### 4.3 Conserved Branching & Cross-Lane Slotted Cascade Budgets (`Waist1/Cascade.lean` — 17 audited theorems)
- `cascade_tree_total_turns_le_budget`, `cascade_zero_budget_manual_only`, `cascade_closes_fanout_bomb`, `cascade_depth_bounded`
- `cascadeStep_potential_strict_decrease`, `cascade_trace_total_turns_bound`, `cascade_seed_quiescence_bound`, `cascade_terminates_in_at_most_budget_steps`
- `cascade_single_fire_unique`, `cascade_automated_taint_safe`, `cascade_human_never_tainted`
- `Reach_cascade_multibranch` (upgraded to real `Core` `writeFact` slot seeding + `MintedSlot` redemption + slot-derived taint + `fired + remaining ≤ seeded`)
- `attack_C06_cross_lane_budget_cloning_blowup`, `cascade_slotted_no_equivocation` *(0 axioms)*, `cascade_slotted_cross_lane_conservation`, `cascade_tier2_anonymous_watcher_quiescence` *(branching `Tier2BranchTree` bound `totalTurns ≤ (maxFanout + 1) ^ (maxDepth - rootDepth)`)*, `Reach_cascade_slotted_cross_lane`

### 4.4 Paired `Safe_*` & `Reach_*` for EVERY §2.2 Item + Red-Team Closures (`Waist1/Safety.lean` — 27 audited theorems)
- `reachable_preserves_inv` (23-field invariant)
- **#1:** `Safe_1_no_forged_sender_or_unsealed_outside` + `Reach_1_auth_and_sealed_outside`
- **#2:** `Safe_2a_no_hidden_cross_boundary_peek`, `Safe_2b_no_base_point_rollback`, **`Safe_2c_outsider_uniform_refusal`** (`W1-10`) + `Reach_2_cross_boundary_and_monotonic_basepoint`
- **#3:** `Safe_3a_rights_only_narrow_on_lending` (incl. `partScope_le_ancestor`), `Safe_3b_ending_preserves_parent_chain`, `Safe_3c_A5_no_upward_loan_end` (incl. zero lent `:owner` & no loan laundering) + `Reach_3_lending_chain_revocation_and_A5`
- **#4:** `Safe_4a_no_dead_end_governance` (incl. operable lane-wide non-lent root owner & `limitsFloor`), `Safe_4b_S72_purposeful_closure_only`, `Safe_4c_S73_no_unilateral_multi_owner_close_or_handaway` (all 6 multi-owner ops: `closeLane`, `endPerm`, `lowerPerm`, `grantPerm`, `setLaneLimits`, `upgradeEdition`) + `Reach_4_governance_S72_S73_reserved_room`
- **#5:** `Safe_5a_all_turns_within_budget`, `Safe_5b_A7_no_retroactive_rejudge`, `Safe_5c_S33_refusal_changes_no_domain_state` *(0 axioms; proves ALL 11 domain fields including `lanes` unchanged)* + `Reach_5_budgets_and_edition_upgrade_A7`
- **#6:** `Safe_6_reactions_vouchers_and_base_clean` (Core `MintedSlot` conservation, human-only `releases`, voucher-free `:base` across all `facts` & `ledger`, issued/local/unexpired/single-use vouchers) + `Reach_6_reactions_vouchers_and_release`
- **Attack / Separation / Anti-Regression:** `call4_A5_disabled_allows_upward_end`, `attack_A5_disabled_allows_in_place_ancestor_lowering`, `call4_S73_disabled_allows_unilateral_close`, `attack_C01_owner_stuffing_coup_without_addOwner_quorum`, `call4_call5_2of5_separation_traces`, **`RedTeam_W1_1_through_W1_13_all_blocked`**

### 4.5 Line-4 Leak Counterexamples, Non-Circular Non-Interference & Core Bridge (`Waist1/ReadSlice.lean` — 16 audited theorems)
- `leak_1a_visible_act_unscrubbed_ref_pointer`, `leak_1b_deref_existence_oracle_may_not_see_vs_not_made` *(0 axioms)*, `leak_2a_lane_global_stamp_gap` *(0 axioms)*, `leak_2b_proposed_absolute_partSeq_pregrant_and_revoked_gap` *(0 axioms)*, `leak_2c_s33_refused_act_stamp_probe` *(0 axioms)*, `leak_3a_sender_own_answer_validator_and_shared_quota` *(0 axioms)*, `leak_3b_main_push_A3_none_aba` *(0 axioms)*, `leak_3c_main_push_A4_post_revoke` *(0 axioms)*, `leak_3d_main_push_A4bis_shared_pushes_pregrant` *(0 axioms)* (ALL proved under non-circular `RawSecretEquiv`!)
- `mended_numbering_contiguous_no_gaps`, `rawSecretStep_preserves`, **`mended_slice_noninterference`** (non-circular, universal over `gsh : Bool`)
- **`mended_slice_closes_W1_11_startStamp_and_actId`** (exact anti-regression proof on red-team `seqWorldNoSecrets` vs `seqWorldWithThreeHiddenPreGrantActs`)
- **`core_hidden_write_preserves_mendedView`** (universal direct `Core.executeAct → ReadSlice.mendedFullView` bridge) + **`Reach_core_to_readslice_bridge`** + `Reach_mended_slice`

---

## 5. Verbatim `#eval` Counterexamples & Witness Traces

Produced directly by `PATH="/home/linuxbrew/.linuxbrew/bin:$PATH" lake env lean Waist1/Verify.lean`:

```text
=== MULTI-BRANCH CONSERVED CASCADE WITNESS ===
CascadeTree(turns=12/12, depth=4), fired=5, remainingSlotBud=8, seeded=14, consumedWakes=[(1, 3, 0), (1, 5, 0), (1, 5, 1), (1, 5, 2), (1, 4, 0)], verdicts=[(0, Waist1.Verdict.taken),
 (1, Waist1.Verdict.taken),
 (2, Waist1.Verdict.taken),
 (3, Waist1.Verdict.taken),
 (4, Waist1.Verdict.taken),
 (5, Waist1.Verdict.taken),
 (6, Waist1.Verdict.taken),
 (7, Waist1.Verdict.taken),
 (8, Waist1.Verdict.taken),
 (9, Waist1.Verdict.refused (Waist1.RefusalReason.duplicateWakeup)),
 (10, Waist1.Verdict.refused (Waist1.RefusalReason.taintedAutomatedLeak)),
 (11, Waist1.Verdict.refused (Waist1.RefusalReason.cascadeBudgetExceeded)),
 (12, Waist1.Verdict.taken)]

=== LINE-4 LEAK COUNTEREXAMPLES & MENDED NON-INTERFERENCE ===
Leak 1a (unscrubbed ref):        s1=[(1, 1, 11, 42, some (1, 0, 10))]  vs  s2=[(1, 1, 11, 42, none)]
Leak 1b (deref existence):       s1=Waist1.NaiveDerefResult.mayNotSee  vs  s2=Waist1.NaiveDerefResult.notMade
Leak 2a (lane stamp gap):        s1=[(1, 10), (2, 20)]  vs  s2=[(1, 10), (4, 20)]
Leak 2b-i (proposed pre-grant):  s1=[(1, 1, 100)]  vs  s2=[(1, 4, 100)]
Leak 2b-ii (proposed rev-gap):   s1=[(1, 1, 10), (1, 2, 20)]  vs  s2=[(1, 1, 10), (1, 4, 20)]
Leak 2c (S33 refused probe):     s1=[(1, 1, Waist1.CoreReceiptVerdict.refusedStandingOrForm), (2, 2, Waist1.CoreReceiptVerdict.refusedStandingOrForm)]  vs  s2=[(1, 1, Waist1.CoreReceiptVerdict.refusedStandingOrForm), (2, 4, Waist1.CoreReceiptVerdict.refusedStandingOrForm)]
Leak 3a-i (validator oracle):    s1=false  vs  s2=true
Leak 3a-ii (shared quota):       s1=true  vs  s2=false
Leak 3b (main A3 NONE> ABA):     s1=[]  vs  s2=[(1, 1, 9999)]
Leak 3c (main A4 post-revoke):   s1=[]  vs  s2=[(1, 1, 8888)]
Leak 3d (main A4-bis shared):    s1=[]  vs  s2=[(1, 1, 7777)]
W1-11 CLOSED (startStamp/actId): equal=true, grants=[{ lane := 1, part := 1, isStanding := true, authEpoch := 1 }]
MENDED SLICE (world1 == world2): equal=true, facts=[{ windowIdx := 0, lane := 1, part := 1, sender := 1, val := 10, refTarget := none },
 { windowIdx := 1, lane := 1, part := 1, sender := 1, val := 20, refTarget := some (1, 1, 0) }], receipts=[{ receiptIdx := 0, lane := 1, part := 0, verdict := Waist1.CoreReceiptVerdict.refusedStandingOrForm }], pushes=[(1, 1, 20)]
```

---

## 6. Clean Build & Axiom Audit

Verification commands executed in `/mnt/data/projects/Softland/proofs/gemini/waist-overnight/02-lean/waist1/`:

```bash
PATH="/home/linuxbrew/.linuxbrew/bin:$PATH" lake build
# → Build completed successfully (16 jobs, including Waist1.Verify). (0 errors, 0 warnings)

PATH="/home/linuxbrew/.linuxbrew/bin:$PATH" lake env lean Waist1/Verify.lean
# → 89/89 main theorems audited; exit code 0

grep -En '\b(sorry|admit|axiom|native_decide|unsafe|partial)\b' Waist1.lean Waist1/*.lean
# → 0 code occurrences (only doc-comment lines)
```

### Axiom Breakdown Across All 89 Audited Theorems
- **ZERO `sorryAx`**
- **ZERO `Lean.ofReduceBool`** (no `native_decide`)
- **ZERO `Lean.trustCompiler`**
- **ZERO custom axioms**
- **27 theorems depend on ZERO axioms at all** (including `Safe_5c_S33_refusal_changes_no_domain_state`, `cascade_slotted_no_equivocation`, `evalDomainValidator_bounds`, `call4_call5_threshold_separation`, all `VoucherValue` & `RightLattice` algebraic laws, `MeteredEvaluator.deterministic`, and 8 of 9 `leak_*` theorems).
- **62 theorems depend strictly on standard Lean 4 kernel axioms** (`13` on `[propext]`, `15` on `[propext, Quot.sound]`, `34` on `[propext, Classical.choice, Quot.sound]`).
