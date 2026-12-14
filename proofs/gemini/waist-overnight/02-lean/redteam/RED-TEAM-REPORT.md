# Independent Red-Team Audit Report — Round 1 → Round 2 Verification (`waist1/` & `waist2/`)

- **Auditor:** `red-team` (Round 1: strict cold-room blind audit; Round 2: independent re-verification + fresh adversarial attack pass on remediated `waist1/` and `waist2/`)
- **Toolchain:** `leanprover/lean4:v4.36.0`
- **Packages Independently Built & Audited (0 errors, 0 warnings, 0 `sorry`, 0 `native_decide`, 0 custom axioms):**
  - `/mnt/data/projects/Softland/proofs/gemini/waist-overnight/02-lean/waist1/` (`16/16` jobs, `89` `#print axioms` theorems)
  - `/mnt/data/projects/Softland/proofs/gemini/waist-overnight/02-lean/waist2/` (`24/24` jobs, `66` `#print axioms` theorems)
  - `/mnt/data/projects/Softland/proofs/gemini/waist-overnight/02-lean/redteam/` (`42/42` jobs, `36` RedTeam theorems: `24` Round-1 closure verification checks + `12` fresh Round-2 adversarial counterexamples!)
- **Suite Files (`02-lean/redteam/RedTeam/`):**
  - `AxiomAudit.lean` — independent `#print axioms` across ALL `155` headline theorems (`89` `Waist1` + `66` `Waist2`)
  - `AttackWaist1.lean` — `13` Round-1 closure checks (`closed_w1_1`..`closed_w1_13`) + `5` Round-2 counterexamples (`break_w1_new_1`..`break_w1_new_5`)
  - `AttackWaist2.lean` — `11` Round-1 closure checks (`closed_w2_1`..`closed_w2_11_12`) + `7` Round-2 counterexamples (`break_w2_new_1`..`break_w2_new_7`)
  - `VerifyRedTeam.lean` — `#print axioms` across all `36` RedTeam theorems

---

## Executive Round-2 Summary

Both `lean-waist1` and `lean-waist2` delivered substantial, genuine Round-2 remediations:
- **Mechanical Trust (`VERIFIED-SOLID`):** Across all `3` Lean packages (`155` audited `Waist1`/`Waist2` theorems + `36` `RedTeam` theorems), **0 `sorryAx`**, **0 `Lean.ofReduceBool`/`trustCompiler`**, **0 `unsafe`/`partial`/`extern`/`implemented_by`/`axiom`**, strictly `[propext, Classical.choice, Quot.sound]` (or empty). `Waist1.lean` now imports `Waist1.Verify`, closing the Round-1 Axis-1 caveat.
- **Round-1 Closure Tally (`27` itemized findings: `W1-1`..`W1-15`, `W2-1`..`W2-12`):**
  - **Fully `CLOSED`:** `17` (`W1-1..W1-7, W1-12, W1-13, W1-15`, `W2-1..W2-5, W2-9, W2-11` — note some opened adjacent new breaks on newly added mechanisms!)
  - **`PARTIALLY CLOSED` (original exploit blocked, residual/adjacent break proved):** `9` (`W1-8, W1-9, W1-10, W1-11`, `W2-6, W2-7, W2-8, W2-10, W2-12`)
  - **`INTENTIONAL-SCOPE-BOUNDARY`:** `1` (`W1-14`; plus documented single-turn hop-fuel timing in `W2-7` and `SEAM-4` host hooks)
- **Fresh Round-2 Adversarial Breaks Found (`12` compiling Lean counterexamples):**
  - **`Waist1` (`4` NEW `CRITICAL-BREAK` + `1` `SURVIVING-MINOR`):**
    1. **`W1-NEW-1` (`CRITICAL-BREAK`):** `MendedGrantSummary.authEpoch := p.permId` leaks hidden cross-lane & cross-part `grantPerm`/`makeLane` counts in `projectCoreToSlice`!
    2. **`W1-NEW-2` (`CRITICAL-BREAK`):** `issueVoucher` lets non-giver `seeWrite` mint unattenuated `["owner"]` vouchers, and `spendVoucher` lets zero-perm outsider `rtEve` steal/burn Alice's single-use voucher!
    3. **`W1-NEW-3` (`CRITICAL-BREAK`):** `MintedSlot` omits `wakingLane` -> automated bot launders cross-lane taint (`(lane 1, part 0) -> (lane 2, part 0)`) with ZERO release, AND outsider `rtEve` injects `64`-budget slots into Alice's lane 1 from her own lane 99!
    4. **`W1-NEW-4` (`CRITICAL-BREAK`):** Temporary non-owner human mints a permanent, unrevocable, lane-wide `authorizeRelease` surviving revocation that lets automated bots leak `partPrivate -> partExport` via BOTH `writeFact` and `reactiveAct` forever!
    5. **`W1-NEW-5` (`SURVIVING-MINOR` / `MODEL-GAP`):** `makeLane` still leaks existence of private lanes via `.laneAlreadyExists` (`W1-10` residual).
  - **`Waist2` (`7` NEW `CRITICAL-BREAK`):**
    1. **`W2-NEW-1` (`CRITICAL-BREAK`):** `w2_5_check_bucket3` does not deduplicate test cases (so `.lit 42` STILL falsifies `"gpu-fft"` on `[(21, 42), (21, 42)]`), AND a 4-node 2-branch lookup table falsifies any distinct 2-case suite (`[(21, 42), (10, 20)]`)!
    2. **`W2-NEW-2` (`CRITICAL-BREAK`):** `extraEval` has NO `subByteBudget` cap + `.eval (.lit bigStr)` charges `1` fuel vs `bigStr.valSize` outer bytes -> untrusted candidate with tiny `subFuel = 200` CRASHES BOTH outer `w2_5_check_bucket3` and outer `w2_7_verify_receipt` with top-level `.outOfBytes`!
    3. **`W2-NEW-3` (`CRITICAL-BREAK`):** `w2_3_compile` checks ONLY top-level `.tagOf` on `"quote"` -> nested `("quote", (0, adminVoucher))` compiles cleanly into a decodable `Expr` carrying a live `Val.voucher`!
    4. **`W2-NEW-4` (`CRITICAL-BREAK`):** (a) `w2_4_signin_check` omits `person` from `"auth-claim"` seal -> sealed claim spent on `personA` replays cleanly on `personB`; (b) `w2_4_quorum_check` (`enableFb = true, enforceS73 = true`) STILL permits a 2-of-5 minority closure/coup breaking `2k > nOrig` quorum intersection!
    5. **`W2-NEW-5` (`CRITICAL-BREAK`):** `w2_5_route_ask_mended`'s global `tSeen` aborts on revisit -> FALSE `("cycle-cut", askId)` on a 100% ACYCLIC diamond DAG where `target` is 2 hops away!
    6. **`W2-NEW-6` (`CRITICAL-BREAK`):** `w2_6_watch_splitter` does not deduplicate `watchId` -> 4 duplicate `("evil", 4)` entries 100% starve `"honest"` (`alloc = 0`) under `fairMode = true` AND emit 4 duplicate fires for `"evil"` on one `wakingEventId`!
    7. **`W2-NEW-7` (`CRITICAL-BREAK`):** (a) `w2_8_check_voucher` accepts ANY historical sealed clock tick (`t = 10`), permanently defeating voucher `leaseUntil` expiration; (b) `w2_8_replay_obs` omits `(laneId, partId)` from `"outside-obs"` seal, allowing cross-lane laundering!

---

## Round-1 → Round-2 Closure Table

### 1. Axis 1 & Axis 2 Meta-Findings

| ID | Round-1 Finding | Round-2 Status | Evidence (`file:line` & Verification) |
| :--- | :--- | :--- | :--- |
| **AX1-1** | `Waist1.lean` did not import `Waist1.Verify` | **`CLOSED`** | `Waist1/Verify.lean:10` imported by `Waist1.lean`; `lake build` runs `16/16` jobs including `Verify`; `RedTeam/AxiomAudit.lean` independently checks all `155` theorems (0 bad axioms). |
| **AX2-1** | `ReadSlice.mended_slice_noninterference` circular `LowEquiv` | **`CLOSED`** (w/ `W1-NEW-1`) | Replaced by raw non-circular `RawSecretStep`/`RawSecretEquiv` (`Waist1/ReadSlice.lean:219-310`); however `RawSecretStep` omits `shiftAuthEpoch`, missing `W1-NEW-1`. |
| **AX2-2** | `Safe_6.baseClean` skipped `reactiveAct` & `s.facts` | **`CLOSED`** | `Waist1/Safety.lean:3004-3006` quantifies over ALL `f ∈ s.facts` and ALL `e ∈ s.ledger` on `baseLaneId`. |
| **AX2-3** | `Safe_5c` omitted `s'.lanes = s.lanes` | **`CLOSED`** | `Waist1/Core.lean:753-773` & `Waist1/Safety.lean:Safe_5c` prove ALL 11 domain state fields unchanged on refusal. |
| **AX2-4** | `MeteredEvaluator` completely dead in `Waist1` | **`PARTIALLY CLOSED` (`MODEL-GAP`)** | `evalDomainValidator` + `evalDomainValidator_bounds` added (`Waist1/Interfaces.lean:528-545`), but `Core.executeAct` still takes caller-supplied `steps`/`bytes` without invoking it. |
| **AX2-5** | 9 of 20 `Waist1Config` flags dead | **`CLOSED`** | Non-gate declarations separated cleanly into `OpenCallDeclarations` (`Waist1/Interfaces.lean:595-632`); all active gate flags (`call3`, `call4_*`, `call5`, `line5`, `defaultCascadeBudget`, `maxCascadeDepth`, `minDomain*`) read in `Core`/`ReadSlice`. |
| **AX2-6** | `cascade_tier2_anonymous_watcher_quiescence` 1-branch tautology | **`CLOSED`** | Upgraded to genuine branching `Tier2BranchTree` (`Waist1/Cascade.lean:592-670`), proving `totalTurns ≤ (maxFanout + 1) ^ (maxDepth - rootDepth)`. |
| **AX2-7** | `w2_4_quorum_check_sound` hardcoded `enableFallback := false` | **`CLOSED`** | Universal `w2_4_quorum_check_sound` & `w2_4_principal_quorum_sound` (`Waist2/TheoremsA.lean:2119, 2255`) now quantify over arbitrary `enableFb : Bool` & `enforceS73 : Bool`. |
| **AX2-8** | `w2_6_watch_splitter` taint weakened to disjunction | **`CLOSED`** | `Waist2/TheoremsB.lean:1430` proves exact host-verified taint (`principal-kind = "human"` iff `0`, else `max pTaint evClr`). |
| **AX2-9** | `w2_7_overbudget_never_refuses_act` tautology | **`CLOSED`** | Replaced by `w2_7_overbudget_yields_stale_independently` (`Waist2/TheoremsB.lean:2126`) over arbitrary `EvalTo` acts. |
| **AX2-10** | `Waist2` single-witness / unproved seeds (`W2.1/W2.5/W2.7`) | **`CLOSED`** (minor residual) | Upgraded to **58/66 universal theorems** (`w2_1_discover_sound`, `w2_1_pin_drift_hides_inaccessible_channels`, `w2_5_triage_sound`, `w2_7_verify_receipt_sound`, `w2_7_unknown_op_preserves_index`, etc.). Only 3 positive theorems remain fixed-witness (`w2_2_diamond_self_pin_and_cycle_kernel_checked`, `w2_3_compile_and_run_sugar_gt`, `w2_5_mended_fresh_cycle_and_topology_opacity`); 3 fixed-witnesses are intentional counterexamples; 1 is static op census. |

### 2. `Waist1` Round-1 Findings (`W1-1` .. `W1-15`)

| ID | Round-1 Break | Round-2 Status | Fix Location & RedTeam Verification |
| :--- | :--- | :--- | :--- |
| **W1-1** | Part-scope escalation in `grantPerm` | **`CLOSED`** | `Waist1/Core.lean:199, 657, 940` (`partScopeContains`). Verified: `closed_w1_1_part_scope_escalation_blocked`. |
| **W1-2** | Loan laundering (`isLoan := false`) & non-giver root minting | **`CLOSED`** | `Waist1/Core.lean:947, 954` (`mustBeLoan`, `.a5LoanLaunderingForbidden`). Verified: `closed_w1_2_loan_laundering_and_non_giver_root_blocked`. |
| **W1-3** | `A5` bypass via loan laundering | **`CLOSED`** | `Waist1/Core.lean:947, 954, 1045`. Verified: `closed_w1_3_A5_loan_laundering_blocked`. |
| **W1-4** | Non-owner bricks sole owner via `givenBy` + `lowerPerm` | **`CLOSED`** | `Waist1/Core.lean:585-592, 1030, 1117, 1141` (`isOperableOwner`, `!isTargetOwner`). Verified: `closed_w1_4_sole_owner_bricking_blocked`. |
| **W1-5** | 1-of-5 minority DoS via `setLaneLimits 0 0` | **`CLOSED`** | `Waist1/Core.lean:1229-1235` (`minDomainSteps/Bytes` + S73/quorum). Verified: `closed_w1_5_minority_setLaneLimits_DoS_blocked`. |
| **W1-6** | Unauthenticated refusal poisons `lastBasePoint` | **`CLOSED`** | `Waist1/Core.lean:753-773` (`recordRefusal` touches ONLY `ledger`). Verified: `closed_w1_6_refusal_basePoint_poisoning_blocked`. |
| **W1-7** | `reactiveAct` smuggles live voucher into `:base` | **`CLOSED`** | `Waist1/Core.lean:1401-1402`, `Waist1/Safety.lean:3004-3006`. Verified: `closed_w1_7_reactiveAct_base_voucher_blocked`. |
| **W1-8** | Forged/expired vouchers & Call-3 grain bypass | **`PARTIALLY CLOSED` → `W1-NEW-2`** | Unissued/expired/grain closed (`Core.lean:1286-1359`, `closed_w1_8_forged_expired_grain_voucher_blocked`), **BUT** `issueVoucher` lacks rights attenuation & `spendVoucher` lacks holder binding (`break_w1_new_2_voucher_rights_escalation_and_outsider_theft`). |
| **W1-9** | Unbounded cascade & spoofed `hasRelease`/`taintedBy` | **`PARTIALLY CLOSED` → `W1-NEW-3`, `W1-NEW-4`** | Same-lane `MintedSlot` & `s.releases` wired (`Core.lean:903, 1361-1420`, `closed_w1_9_unminted_cascade_and_spoofed_release_blocked`), **BUT** cross-lane taint laundering & slot injection (`break_w1_new_3_*`) and unrevocable non-owner release (`break_w1_new_4_*`) broke! |
| **W1-10** | Global `consumedWakeIds` DoS & pre-standing refusal oracles | **`PARTIALLY CLOSED` → `W1-NEW-5`** | Per-lane `(lid, wakingActId, slotIdx)` & standing-first on `writeFact`/`reactiveAct`/governance (`closed_w1_10_wakeId_DoS_and_write_oracles_blocked`); **residual:** `makeLane` still leaks lane existence via `.laneAlreadyExists` (`break_w1_new_5_makeLane_existence_oracle`). |
| **W1-11** | `mendedFullView` leaks `startStamp`/`actId` + disconnected from `Core` | **`SURVIVING-BREAK` → `W1-NEW-1`** | `startStamp`/`endStamp` & `actId` scrubbed (`closed_w1_11_startStamp_and_actId_scrubbed`) and `projectCoreToSlice` added, **BUT** `activeGrants.authEpoch := p.permId` STILL leaks hidden cross-lane/cross-part grant counts (`break_w1_new_1_mendedView_authEpoch_leaks_hidden_grants`). |
| **W1-12** | Unauthenticated `upgradeEdition` rollback | **`CLOSED`** | `Waist1/Core.lean:779-820`. Verified: `closed_w1_12_unauth_edition_rollback_blocked`. |
| **W1-13** | `endPerm`/`lowerPerm` mutate perms on closed lanes | **`CLOSED`** | `Waist1/Core.lean:1042, 1128`. Verified: `closed_w1_13_closed_lane_perm_mutation_blocked`. |
| **W1-14** | Static `validCoreKeys` / `activeSessions` | **`INTENTIONAL-SCOPE-BOUNDARY`** | Documented model boundary (key rotation & session issuance live outside Waist-1 core state). |
| **W1-15** | `standingOwnerPerms` ignores `p.part.isNone` | **`CLOSED`** | `Waist1/Core.lean:589, 959`. Verified: `closed_w1_4_sole_owner_bricking_blocked`. |

### 3. `Waist2` Round-1 Findings (`W2-1` .. `W2-12`)

| ID | Round-1 Break | Round-2 Status | Fix Location & RedTeam Verification |
| :--- | :--- | :--- | :--- |
| **W2-1** | `Env.projectView` refused-act & cross-lane shadowing | **`CLOSED`** | `Waist2/Env.lean:275-362`, `TreeEval.lean:1123-1131`. Verified: `closed_w2_1_refused_and_cross_lane_shadowing_blocked`. |
| **W2-2** | No `byteBudget` + `O(k)`-fuel `2^k` bomb | **`CLOSED` → `W2-NEW-2`** | Dual-budget `eval` + `eval_valSize_bounded` + `eval_pair_bomb_blocked` (`TreeEval.lean:279-289, 442-462, 952-961, 1923-1967`; `closed_w2_2_pair_bomb_blocked_and_valSize_bounded`). **New break:** `extraEval` lacks `subByteBudget` (`break_w2_new_2_*`). |
| **W2-3** | Live voucher smuggled in `codeTree` of `w2_3_promote_check_mended` | **`CLOSED` → `W2-NEW-3`** | Whole-bundle strip on `(codeTree, deps, payload)` (`SeedsA.lean:475-479`; `closed_w2_3_codeTree_voucher_smuggling_blocked`). **New break:** `w2_3_compile` allows nested `quote (0, adminVoucher)` (`break_w2_new_3_*`). |
| **W2-4** | 1-of-5 coup/close via caller `inactWindow = 0` & S73 bypass | **`CLOSED` → `W2-NEW-4`** | Authoritative `(laneId, "meta", "gov-policy")`, `inactWin > 0 ∧ minWin ≤ inactWin`, default active, `enforceS73` (`SeedsA.lean:565-624`; `closed_w2_4_inact_zero_and_1of5_s73_blocked`). **New breaks:** `w2_4_signin_check` cross-person replay & 2-of-5 fallback coup (`break_w2_new_4_*`). |
| **W2-5** | `w2_2_resolve` drops diamond channel values & false self-pin cycle | **`CLOSED`** | `(curLane, curPt)`-keyed `anc` & `explored` (`SeedsA.lean:184-219`; `closed_w2_5_diamond_and_self_pin_fixed`). |
| **W2-6** | `w2_5_check_bucket3` `.lit` cheat & `extraEval` exfil | **`PARTIALLY CLOSED` → `W2-NEW-1`** | `extraEval` exfil **CLOSED** via `env.pureSandbox` (`TreeEval.lean:377, 1304`; `closed_w2_6_extraEval_exfil_blocked`). **Surviving/new break:** duplicate `cases` let `.lit 42` pass AND 4-node lookup table cheats distinct 2-case suite (`break_w2_new_1_*`). |
| **W2-7** | `w2_5_route_ask_mended` fails fresh cycles, leaks fuel, spoofed `relFlag` | **`PARTIALLY CLOSED` → `W2-NEW-5`** | Host `release-auth` & 2-node fresh cycle fixed (`SeedsB.lean:107-135`; `closed_w2_7_fresh_cycle_and_relFlag_fixed`); single-turn fuel timing documented (`INTENTIONAL-SCOPE-BOUNDARY`, `SeedsB.lean:95-97`). **New break:** global `tSeen` causes false `cycle-cut` on valid acyclic diamond DAGs (`break_w2_new_5_*`). |
| **W2-8** | `w2_6_watch_splitter` fair-mode starvation & spoofed `isHuman` | **`PARTIALLY CLOSED` → `W2-NEW-6`** | 0-cap filtering, `max 1 (rem / m)`, & host `principal-kind` fixed (`SeedsB.lean:264-301`; `closed_w2_8_zero_cap_starvation_and_taint_fixed`). **New break:** duplicate `watchId` Sybil still 100% starves `"honest"` & emits 4 duplicate fires (`break_w2_new_6_*`). |
| **W2-9** | `w2_7_index_fold` fuel leak, unknown-op delete, fake receipts | **`CLOSED`** | Explicit `"Del"` branch, `w2_7_index_fold_from_view`, & sealed/sandboxed `w2_7_verify_receipt` (`SeedsB.lean:342-397`; `closed_w2_9_unknown_op_and_fake_receipt_blocked`). |
| **W2-10** | `W2.8` unsealed seam rollback, caller `readerClearance`, missing `targetPart` | **`PARTIALLY CLOSED` → `W2-NEW-7`** | `targetPart`, authoritative `reader-clearance`/`seam-prev-ckpt`/`vault-ext-key`, & seam seal added (`SeedsB.lean:444-506`; `closed_w2_10_part_voucher_and_seam_rollback_blocked`). **New breaks:** stale sealed-clock replay permanently defeats voucher `leaseUntil`, & unbound `(laneId, partId)` in `outside-obs` seal allows cross-lane laundering (`break_w2_new_7_*`). |
| **W2-11** | `w2_1_discover` ignores deps; `w2_3_compile` bad `sym` & misses `loop`/`host` | **`CLOSED` → `W2-NEW-3`** | `deps` check, `sym` string check, and `loop`/`host` compilation added (`SeedsA.lean:63-71, 254-331`; `closed_w2_11_12_discover_deps_compile_sym_and_div0_fixed`). Residual nested `quote` voucher bug in `W2-NEW-3`. |
| **W2-12** | `div` by 0 = 0 & malformed inputs crash with `.err` | **`PARTIALLY CLOSED`** | `div` by 0 now cleanly returns `.err "div-by-zero"` (`TreeEval.lean:401-402`; `closed_w2_11_12_*`). Malformed tuple/list inputs yielding `.err` remains `INTENTIONAL-SCOPE-BOUNDARY`. |

### 4. Axis 6 · Waist-1 ↔ Waist-2 Seam Mismatch Status (`SEAM-1` .. `SEAM-6`)

| Seam ID | Round-2 Status | Current State & Remaining Gap |
| :--- | :--- | :--- |
| **SEAM-1: Voucher Shape & Clock** | **`PARTIALLY CLOSED` (`RESIDUAL-BREAK`)** | `targetPart` & `rights` fields now match across `Waist1.Voucher` (`Interfaces.lean:26-33`) and `Waist2.VoucherData` (`Env.lean:20-27`), **BUT**: (1) `Waist1.issueVoucher`/`spendVoucher` ignore `rights` attenuation and holder binding (`W1-NEW-2`), and (2) `Waist1` checks monotonic `s.currentSealedTick` whereas `Waist2.w2_8_check_voucher` accepts ANY historical sealed clock tick (`W2-NEW-7`). |
| **SEAM-2: Metered Evaluator & Byte Budget** | **`PARTIALLY CLOSED` (`MODEL-GAP`)** | `Waist2.TreeEval` now implements dual `(fuel, byteBudget)` metering with `eval_valSize_bounded`, **BUT** `Waist1.Core` still never invokes `MeteredEvaluator` / `evalDomainValidator` (`steps`/`bytes` remain caller-supplied), and `Waist2.extraEval` lacks `subByteBudget` (`W2-NEW-2`). |
| **SEAM-3: Line-4 Clearance Models** | **`PARTIALLY CLOSED` (`RESIDUAL-BREAK`)** | `Waist2/Env.lean` now isolates `Refused` acts and `(lane, part, slot)` scopes, and `Waist1/ReadSlice.lean` adds `projectCoreToSlice`; **BUT** `projectCoreToSlice` leaks `authEpoch := p.permId` (`W1-NEW-1`) and stubs `refTarget := none`, `startStamp := 0`, `endStamp := none`, `livePushes := []`, while `Core`, `ReadSlice`, and `Env` still use 3 distinct clearance representations. |
| **SEAM-4: HostHooks, Virtual Keys & `extraEval`** | **`INTENTIONAL-SCOPE-BOUNDARY` (`MODEL-GAP`)** | `Waist1.Core` still does not formalize `corePrimitives`, `digest`, generic `verifySeal`, `inspectVoucher`, `extraEval`, or W2's 16+ virtual `readSlice` keys — these remain host-layer contracts assumed by Waist-2. |
| **SEAM-5: Multi-Owner Governance & `S73`** | **`PARTIALLY CLOSED` (`RESIDUAL-GAP`)** | `Waist2` now parameterizes `enforceS73OnFallback` (matching Waist-1 `S73` on 1-of-5 when `true`), **BUT** with `enableFb = true, enforceS73 = true`, `W2.4` still permits 2-of-5 minority coups/closures (`W2-NEW-4`, contradicting Waist-1's `strictMajorityConfig`), and `gov-policy` write-auth + sign-in flow remain unmodeled in Waist-1. |
| **SEAM-6: Cascade Models** | **`PARTIALLY CLOSED` (`RESIDUAL-BREAK`)** | `Waist1.Core` and `Waist1.Cascade` now share `MintedSlot` directly, **BUT** `MintedSlot` omits `wakingLane` (`W1-NEW-3`) and `Waist2.w2_6_watch_splitter` still uses separate state shapes + suffers duplicate-`watchId` Sybil starvation (`W2-NEW-6`). |

---

## Fresh Round-2 Adversarial Breaks (All Proved in Lean 4, `0 sorry`)

### `Waist1` Fresh Breaks (`RedTeam/AttackWaist1.lean`)

1. **`NEW-BREAK` (`CRITICAL-BREAK`) W1-NEW-1 · `MendedView.activeGrants.authEpoch := p.permId` Leaks Hidden Cross-Lane/Cross-Part Grants**
   - **Code:** `Waist1/ReadSlice.lean:798-806, 1534-1546`
   - **Counterexample:** `RedTeam.Waist1Attacks.break_w1_new_1_mendedView_authEpoch_leaks_hidden_grants`
   - **Mechanism:** `projectCoreGrants` populates `MendedGrantSummary.authEpoch := p.permId` directly from `Core`'s global monotonic `s.nextPermId`. In two reachable `Core` traces differing ONLY in Alice secretly creating private lane `2` and granting Carol on `(lane 1, partPrivate)`, Bob's `mendedFullView` on `(lane 1, partExport)` exposes `authEpoch = [2]` vs `[4]` (`v1 ≠ v2`).
   - **Fix:** Replace global `p.permId` with a per-`(reader, lane, part)` monotonic grant counter (or scrub `authEpoch` from `MendedGrantSummary`) and add `shiftAuthEpoch` to `RawSecretStep` + prove `core_hidden_grant_and_makeLane_preserve_mendedView`.

2. **`NEW-BREAK` (`CRITICAL-BREAK`) W1-NEW-2 · `issueVoucher` Unattenuated Rights Minting & `spendVoucher` Outsider Voucher Theft**
   - **Code:** `Waist1/Core.lean:1286-1359`
   - **Counterexample:** `RedTeam.Waist1Attacks.break_w1_new_2_voucher_rights_escalation_and_outsider_theft`
   - **Mechanism:** (a) `issueVoucher` checks ONLY `permAllowsWriteOn`, NEVER `allowsGive` and NEVER attenuates `vc.rights` against `actPerm` — letting Bob with mere `StdRight.seeWrite` mint an officially issued `["owner", "give", "write", "see"]` voucher into `s.issuedVouchers`. (b) `spendVoucher` has NO holder check and NO right check — letting zero-perm outsider `rtEve` steal/burn Alice's single-use voucher (`rtBob` subsequently gets `.voucherInvalidOrSpent`).
   - **Fix:** Require `allowsGive` (or narrower attenuation check mapping `vc.rights` into `RightLattice` ≤ `effectiveRights s.perms actPerm`) in `issueVoucher`, and bind vouchers either to an authorized bearer/holder policy or explicit capability redemption semantics in `spendVoucher`.

3. **`NEW-BREAK` (`CRITICAL-BREAK`) W1-NEW-3 · Cross-Lane Taint Laundering (`wakingLane` Omitted from `MintedSlot`) & Unauthorized Cross-Lane Slot Injection**
   - **Code:** `Waist1/Interfaces.lean:212-219`, `Waist1/Core.lean:896-903, 1363, 1391`
   - **Counterexample:** `RedTeam.Waist1Attacks.break_w1_new_3_cross_lane_taint_launder_and_slot_injection`
   - **Mechanism:** (a) `MintedSlot` stores `wakingPart` WITHOUT `wakingLane`, and `reactiveAct` sets `isTainted := (slot.wakingPart != pid)`. Alice writes a secret on `(lane 1, partPrivate = 0)` seeding a slot for `targetLane := 2`; automated bot `rtBot1` (`isHuman = false`) redeems it on `(lane 2, part 0)` with ZERO `ReleaseRecord` (`0 != 0 = false` -> `.taken`)! (b) Zero-perm outsider `rtEve` creates lane `99` and calls `writeFact` with `seedSlots := [(1, 64)]`, injecting `64` cascade slots directly into Alice's lane `1` `unredeemedSlots`!
   - **Fix:** Add `wakingLane : LaneId` to `MintedSlot`, set `isTainted := (slot.wakingLane != lid || slot.wakingPart != pid)`, and validate cross-lane `seedSlots` targets against authorized watchers/standing (or require target-lane authorization).

4. **`NEW-BREAK` (`CRITICAL-BREAK`) W1-NEW-4 · Non-Owner Human Permanent Unrevocable Lane-Wide `authorizeRelease`**
   - **Code:** `Waist1/Core.lean:864-870, 1247-1284, 1364, 1398`
   - **Counterexample:** `RedTeam.Waist1Attacks.break_w1_new_4_nonowner_permanent_unrevocable_release`
   - **Mechanism:** Alice temporarily lends non-owner human Bob `seeOnly` on `partPrivate` + `seeWrite` on `partExport`. Bob calls `authorizeRelease 1 partPrivate partExport`. Alice then revokes BOTH of Bob's permissions (`endPerm`). Yet the permanent, unrevocable `ReleaseRecord` stays in `s.releases` forever and authorizes automated bot `rtBot1` (who has ZERO `:see` on `partPrivate`!) to execute BOTH `writeFact` with `readsFrom := [(1, partPrivate)]` AND `reactiveAct` from `partPrivate -> partExport` forever!
   - **Fix:** Require `authorizeRelease` to be either scoped to a specific act/principal, owner-gated or revocable, AND verify that `rr.authorizedBy` still holds standing `:see` on `(lid, srcPart)` (plus forbid non-`see` writers from peeking `srcPart` on `writeFact` via someone else's release!).

5. **`SURVIVING-MINOR` (`MODEL-GAP`) W1-NEW-5 · `makeLane` Private Lane Existence Oracle**
   - **Code:** `Waist1/Core.lean:832`
   - **Counterexample:** `RedTeam.Waist1Attacks.break_w1_new_5_makeLane_existence_oracle`
   - **Mechanism:** Any authenticated core-key user `rtEve` probes `makeLane 1` and gets `.laneAlreadyExists` (vs `.taken` on nonexistent lane `777`), leaking existence of private lane `1` (`W1-10` residual).
   - **Fix:** Derive lane IDs deterministically from `(creator, nonce)` / capability UUIDs rather than caller-chosen global `Nat` IDs so collisions cannot probe private lanes.

---

### `Waist2` Fresh Breaks (`RedTeam/AttackWaist2.lean`)

1. **`NEW-BREAK` (`CRITICAL-BREAK`) W2-NEW-1 · `w2_5_check_bucket3` Duplicate-Case Bypass & 4-Node Lookup-Table Cheat**
   - **Code:** `Waist2/SeedsB.lean:202-218`
   - **Counterexample:** `RedTeam.Waist2Attacks.break_w2_new_1_bucket3_dup_cases_and_lookup_table_cheat`
   - **Mechanism:** (a) `w2_5_check_bucket3` checks `eLen cases ≥ 2` without deduplicating inputs or outputs, so trivial constant `.lit (.nat 42)` STILL falsifies `"gpu-fft"` on `[(21, 42), (21, 42)]` (`("falsified-by-waist2", 2)`). (b) Even on distinct `[(21, 42), (10, 20)]`, a 4-node lookup table `.ifE (.eq (.var "input") (.lit (.nat 21))) (.lit (.nat 42)) (.lit (.nat 20))` returns `("falsified-by-waist2", 2)`!
   - **Fix:** Deduplicate test-case inputs (and require ≥ 2 distinct outputs) AND draw cases from an authoritative/private verifier-held suite rather than candidate-visible/caller-supplied input.

2. **`NEW-BREAK` (`CRITICAL-BREAK`) W2-NEW-2 · `extraEval` Lacks `subByteBudget` + 1-Fuel `.lit` Crashes Outer Callers with `.outOfBytes`**
   - **Code:** `Waist2/TreeEval.lean:280, 429-461, 478-486`
   - **Counterexample:** `RedTeam.Waist2Attacks.break_w2_new_2_extraEval_lit_byte_amplification_outer_crash`
   - **Mechanism:** `.sub` catches `subFuel` exhaustion (`("out-of-fuel", nil)`) and `.err` (`("err", msg)`), but has NO `subByteBudget` and lets `.outOfBytes` escape straight to top-level `eval`! Moreover `.eval (.lit bigStr)` charges `1` fuel vs `bigStr.valSize` outer bytes. At `(outerFuel = 5000, outerBytes = 350)`, benign `tinyCand` succeeds (`139`/`86` bytes), while a 5-iteration loop over an 80-char literal with tiny `subFuel = 200` crashes BOTH `w2_5_check_bucket3` and `w2_7_verify_receipt` with top-level `.outOfBytes`!
   - **Fix:** Add `subBytes` parameter to `Expr.extraEval` & `Config.sub`, catching `subBytes < stepBytes` inside `.sub` as `("out-of-bytes", nil)` (and charge `valSize` fuel or copy-cost on `.lit`).

3. **`NEW-BREAK` (`CRITICAL-BREAK`) W2-NEW-3 · `w2_3_compile` Nested `quote` Voucher Literal Smuggling**
   - **Code:** `Waist2/SeedsA.lean:250-253`
   - **Counterexample:** `RedTeam.Waist2Attacks.break_w2_new_3_compile_nested_quote_voucher_smuggling`
   - **Mechanism:** `w2_3_compile` checks ONLY `.eq (.tagOf (.var "args")) (eStr "voucher")` on `"quote"`, never recursing into pairs. `Val.tagged "quote" (.pair (.nat 0) adminVoucher)` compiles cleanly to `encodeExpr (.lit (.pair (.nat 0) adminVoucher))`, decodes via `decodeExpr`, and carries a live `Val.voucher` (`Val.containsVoucher = true`)!
   - **Fix:** Run `w2_3_strip_vouchers_expr` (or a recursive voucher-check loop) on `"quote"`'s `args` and reject with `("compile-err", "voucher-literal-forbidden")` if stripped ≠ original!

4. **`NEW-BREAK` (`CRITICAL-BREAK`) W2-NEW-4 · `w2_4_signin_check` Cross-Person Seal Replay & `w2_4_quorum_check` 2-of-5 Fallback Coup**
   - **Code:** `Waist2/SeedsA.lean:522, 586-624`
   - **Counterexample:** `RedTeam.Waist2Attacks.break_w2_new_4_signin_cross_person_replay_and_2of5_fallback_coup`
   - **Mechanism:** (a) `w2_4_signin_check` verifies `("auth-claim", claim)` without binding `person` (`personLane`), so a sealed claim already marked spent (`used-req`) on `"personA"` replays cleanly against `"personB"` sharing the same trusted credential. (b) Under `enableFb = true, enforceS73 = true`, 2 of 5 active owners (`o1, o2`) can STILL close the 5-owner lane (`("taken", (2, 2))`), breaking `2k > nOrig` quorum intersection against `{o3, o4, o5}`!
   - **Fix:** Bind `person` inside the operator-sealed `"auth-claim"` payload (`("auth-claim", (person, claim))`), and either require a minimum surviving fraction or explicitly document that `enableFb = true, enforceS73 = true` relaxes `2k > nOrig` down to `max(2, ⌊nActive/2⌋ + 1)`.

5. **`NEW-BREAK` (`CRITICAL-BREAK`) W2-NEW-5 · `w2_5_route_ask_mended` False-Positive `cycle-cut` Breaks Valid Acyclic Diamond DAGs**
   - **Code:** `Waist2/SeedsB.lean:133-144`
   - **Counterexample:** `RedTeam.Waist2Attacks.break_w2_new_5_route_ask_mended_diamond_false_cycle_cut`
   - **Mechanism:** `tSeen` is a global visited list across ALL DFS branches and immediately terminates with `eDone ("cycle-cut", askId)` on revisit instead of skipping `cur` and continuing `wRest` (or tracking per-path ancestors like `w2_2_resolve`). On the 100% acyclic diamond `origin -> [teamA, teamB]`, `teamA -> [shared]`, `teamB -> [shared, target]`, `shared -> []`, the router aborts with `("cycle-cut", "ask-diam")` instead of delivering to `target`!
   - **Fix:** Track per-branch `anc` (for true cycle-cut) separately from `explored` (skip & continue `wRest`), matching `w2_2_resolve`'s exact diamond fix!

6. **`NEW-BREAK` (`CRITICAL-BREAK`) W2-NEW-6 · `w2_6_watch_splitter` Duplicate `watchId` Sybil Starves Honest Watch to `0` & Multi-Fires**
   - **Code:** `Waist2/SeedsB.lean:264-309`
   - **Counterexample:** `RedTeam.Waist2Attacks.break_w2_new_6_watch_splitter_duplicate_watchId_sybil_starvation`
   - **Mechanism:** `w2_6_watch_splitter` never deduplicates `watches` by `watchId`. Under `fairMode = true` with `pBud = 5` (`rem = 4`), 4 duplicate `("evil", 4)` entries ahead of `("honest", 4)` cause `m = 5`, `fairShare = 1`, emitting **4 duplicate fires for `"evil"` (100% of remaining budget)** while **dropping `"honest"` (`alloc = 0`)**!
   - **Fix:** Deduplicate `watches` by `watchId` (retaining first or max `reqCap`) before counting `m` and allocating budget.

7. **`NEW-BREAK` (`CRITICAL-BREAK`) W2-NEW-7 · `w2_8_check_voucher` Stale Sealed-Clock Replay & `w2_8_replay_obs` Unbound `(laneId, partId)` Seal**
   - **Code:** `Waist2/SeedsB.lean:451-455, 470-477`
   - **Counterexample:** `RedTeam.Waist2Attacks.break_w2_new_7_voucher_stale_clock_replay_and_obs_cross_lane_launder`
   - **Mechanism:** (a) `w2_8_check_voucher` checks `verifySeal ("clock", nowTick) nowSeal` and `nowTick ≤ leaseUntil` WITHOUT checking `nowTick` against any stored monotonic lane clock (`(curLane, "meta", ("sealed-clock", nil))`), unlike `Waist1.Core.currentSealedTick` and `w2_8_check_seam_witness`! Replaying ANY historical operator-sealed tick (`nowTick = 10`) redeems an expired `leaseUntil = 50` voucher forever even at real time `1000`! (b) `w2_8_replay_obs` verifies `("outside-obs", (obsClr, payload))` without binding `(laneId, partId)`, letting Bob replay Alice's clearance-5 secret observation under `"bob-lane"` where Bob has clearance `5`!
   - **Fix:** Enforce `storedClock ≤ nowTick` from authoritative `(curLane, "meta", ("sealed-clock", nil))` in `w2_8_check_voucher`, and bind `(laneId, partId)` inside the `"outside-obs"` seal in `w2_8_replay_obs`!
