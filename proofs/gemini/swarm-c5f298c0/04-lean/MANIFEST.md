---
artifact: 04-lean/MANIFEST.md
rev: 1
depends_on_rev: 1
toolchain: leanprover/lean4:v4.36.0
status: compiled-green (zero unproved holes, zero custom postulates, zero warnings)
---

# Softland Waist 1 + Waist 2 Lean 4 Formalization Manifest (`04-lean/`)

This directory contains the computable Lean 4 (`v4.36.0`) formalization and constructive sufficiency proof of Softland's Two-Waist architecture (`Waist1` and `Waist2`), plus the independent adversarial red-team suite (`RedTeam`).

- **Toolchain:** `leanprover/lean4:v4.36.0` (`autoImplicit = false`, `relaxedAutoImplicit = false`, zero external dependencies).
- **Proof Hygiene:** `0` unproved placeholders, `0` custom or compiler-trust postulates (every theorem depends only on a subset of `{propext, Classical.choice, Quot.sound}`), `0` non-total declarations, and `0` compiler warnings.
- **Sid's Open Calls Preserved:** Governance threshold floor `S73` (Call 4) remains explicitly parameterized via `FloorConfig.enforceS73 : Bool` (`Safe_Call4_ParameterSensitivity`); Call 6a erasable personal vault vs. deterministic line fold is proved in `Safe_W28_Call6aErasurePreservesLineFoldDeterminism`.

---

## 1. Module Inventory & Line Counts

| Library | Module | Lines | Purpose |
| :--- | :--- | ---: | :--- |
| `Waist1` | `Waist1.lean` | 8 | Root re-export for `Waist1.Eval15`, `Waist1.Floor`, and `Waist1.Safety`. |
| `Waist1` | `Waist1/Eval15.lean` | 1,352 | Exact 15-node `Expr15` AST, `Val` with `O(1)` cached `hasVoucherFlag`, bounded decimal scale (`maxDecimalScale := 1024`, Hook `H2`), open zero-I/O `HostPrimSuite` + 27-op `defaultDay1PrimSuite` (Hooks `H1`, `H3`), metered `eval15` / `runTree15`, and clearance-gated `execEnvRead` non-interference. |
| `Waist1` | `Waist1/Floor.lean` | 1,362 | Multi-part line & single-task atomic gate (`judgeAndApplyAct`, `stepWorld`) enforcing `Never 1–6`, Hooks `H1–H7`, transitive `<= 32`-hop `lentFromId` part/right narrowing, `revSeq`-gated subscription emission, fault-isolated `BucketPage` (`<= 64`) index folds, and subscriber-funded watch quotas. |
| `Waist1` | `Waist1/Safety.lean` | 1,973 | Kernel-checked `Safe_*` invariants across `Never 1–6`, `A0.1–A3.5`, `H1–H7`, `[L1]–[L4]`, paired `Reach_*` non-vacuity witnesses on `Reachable`, and executable `#eval` falsifiers. |
| `Waist2` | `Waist2.lean` | 15 | Root re-export for `Waist2.Common`, `W21`..`W28`, and `Waist2.Day1Loop`. |
| `Waist2` | `Waist2/Common.lean` | 187 | Shared `WorldReachable` multi-step trace runner (`runWorldSteps`), 15-node `Expr15` combinators, and clearance-gated view runner (`runView15`, `Safe_View15_NoHiddenPartLeak`). |
| `Waist2` | `Waist2/W21_SelfKnowledge.lean` | 336 | `W2.1` Queryable Self-Knowledge: 15-node `Expr15` bundles for `X -> Y` tool/converter discovery (`:sys/edition-manifest` primitive checks), 3-state local diff (`Value \| Hide \| Inherit`), and upstream channel drift. |
| `Waist2` | `Waist2/W22_Overlays.lean` | 450 | `W2.2` `K`-Deep Named-Channel Overlays: 15-node FIFO `:fold`-bounded DAG resolver (`:stable` / `:head` / digest pin), deterministic mutual-cycle cut diagnostic, `Un-override` (`FactOp.inherit`) restoration, and unreadable-upstream non-interference. |
| `Waist2` | `Waist2/W23_CompilerBundles.lean` | 728 | `W2.3` Self-Hosted `:base` Clojure S-Expr -> `Expr15` Compiler & Promotion Bundles: recursive `w23BaseCompilerBundleAst` running inside `Eval15`, `reifyValAstToExpr15`, `compileCljSExpr`, prefix-free bundle encoding injectivity, `O(1)` `#voucher` stripping, salted private commitments, and post-close promotion survival. |
| `Waist2` | `Waist2/W24_SignInGovernance.lean` | 449 | `W2.4` `:base` Sign-In Verifiers & `2k > n` Governance: 15-node OIDC/Passkey/Ed25519 verifier bundle (`w24SignInVerifierAst`), hostile-`:base` non-impersonation proof, non-authoritative routing hint safety, arbitrary-`N` majority quorum intersection (`2k > n`), 2-of-5 coup block, and liveness-challenged fallback safety. |
| `Waist2` | `Waist2/W25_AsksTriage.lean` | 432 | `W2.5` Bidirectional `K`-Hop Asks & Falsifiable 3-Bucket Triage: 15-node `S33` refusal-seal verifier, voucher/context-stripping `K`-hop forwarder, 3-bucket triage AST, constructive Bucket-3 falsification & deploy auto-wake, blind-`:inbox` CAS-oracle block, and root-lender quota sharing. |
| `Waist2` | `Waist2/W26_WatchReactive.lean` | 428 | `W2.6` `"Watch This State"` Reactive Multi-Agent Loop: human non-taint, tainted external-egress block (`A1.7`), single-fire wakeup consumption, arbitrary-`N` broadcast non-starvation, concrete `N = 200` watchers vs. `64` hostile griefers live gate trace, and per-epoch quiescence decrease. |
| `Waist2` | `Waist2/W27_MaterializedIndexes.lean` | 342 | `W2.7` Live Materialized Discourse-Graph Index Folds: 15-node `w27DiscourseIndexAst` (`Question \| Claim \| Evidence \| Source` + `informs \| supports \| opposes \| grounds-in`), `<= 64`-entry `BucketPage` invariant, fault isolation (`.stale` without refusing facts), and `revSeq`-gated WebGPU patch emission. |
| `Waist2` | `Waist2/W28_VouchersWorldSeams.lean` | 365 | `W2.8` Vouchers Inside Values, Forkable Sealed Outside World, & Sibling Seams: 15-node `w28ReplaySealedWorldAst`, zero-roundtrip local voucher redemption & non-escalation, `clearanceFloor` fork anti-laundering (`Hook H6`), capability-ticketed sibling seams, and Call 6a erasable personal vault determinism. |
| `Waist2` | `Waist2/Day1Loop.lean` | 304 | §3.1 Unified Day-1 End-to-End Composition Loop: composes all eight `W2.1–W2.8` capabilities into one continuous `Waist1.stepWorld` + `runView15` execution with zero extra opcodes. |

---

## 2. `Waist1` Definitions, Theorems, & `#eval` Checks

### 2.1 `Waist1/Eval15.lean`
- **Core Definitions:**
  - Identity & capability atoms: `LaneId`, `PartId`, `PartRef`, `PrincipalId`, `Holder`, `RightAtom`, `VoucherMode`, `Voucher`.
  - Value domain (`Hook H2`): `maxDecimalScale` (`1024`), `Val` (`vnil`, `vbool`, `vint`, `vdec`, `vstr`, `vkw`, `vsym`, `vuuid`, `vvoucher`, `vpair`, `vlist`, `vvec`, `vset`, `vmap`, `vreduced`, `unreadable`), `Val.hasVoucherFlag` (`O(1)` cached flag), `Val.containsVoucher`, `Val.WellFormed`, `Val.stripVouchers`, `Val.byteWeight`, `Val.canonEncode`, `Val.collGet`, `Val.toSeqItems`.
  - Store & bucketed index snapshot (`Hooks H5, H7`): `FactOp` (`value | hide | inherit`), `PlaceCell`, `IndexStatus` (`ready | stale`), `maxBucketPageItems` (`64`), `BucketPage`, `PartSnapshot`, `StoreSnapshot`, `StoreAgreesOn`.
  - Exact 15-node AST: `CollKind`, `CollUpdateOp`, `CmpOp`, `EnvReadOp` (`ctxInput | storeGet | scanRange | indexGet | partMeta`), `Expr15` (`lit`, `var`, `letBind`, `ite`, `doSeq`, `fn`, `app`, `callDigest`, `fold`, `coll`, `get`, `updateColl`, `cmp`, `prim`, `envRead`), `Expr15.canonEncode`, `Expr15.digest`.
  - Open zero-I/O primitive suite (`Hooks H1, H3`): `HostPrimSuite`, `day1PrimManifest` (27 pure primitives), `defaultDay1PrimSuite`, `expectedSigToken`, `expectedHmacToken`, `expectedBoundarySeal`, `buildManifestVal`.
  - Metered evaluator: `RtVal` (disjoint `.data` vs `.closure`), `EvalErr`, `EvalConfig`, `execEnvRead`, `eval15`, `runTree15`.
- **Theorems:**
  - `Val.hasVoucherFlag_eq_containsVoucher`
  - `Val.stripVouchers_removes_all`
  - `readFromAllowedPart_eq`
  - `execEnvRead_noninterference`
  - `Safe_Eval15_ReadNonInterference`
  - `Safe_RunTree15_ReadNonInterference`

### 2.2 `Waist1/Floor.lean`
- **Core Definitions:**
  - Configuration & causal `:base` DAG: `FloorConfig` (`enforceS73`, `hardFuelCeiling`, `hardByteCeiling`, `indexStepFuel`, `indexStepBytes`, `maxHopDepth`, `epochWatchQuota`), `BasePoint`, `BaseMergeEdge`, `basePointLe`, `ColocatedBaseHead`.
  - Permissions, loans, & releases: `PermissionRecord`, `permCoversPart`, `holderMatches`, `verifierStillActive`, `effectivePermRights`, `effectivePermCoversPart`, `effectivePermCoversAllParts`, `effectivePermCoversTargetParts`, `isLoanAncestor`, `rootAccountablePrincipal`, `ReleaseSink`, `ReleaseRecord`.
  - Fixed governance path (`A1.3`, `A1.8`, `S72`, `Call 4`): `OwnerAuth`, `InactivityFallback`, `GovState`, `GovOp`, `verifyOwnerAuth`, `validPreExistingOwnerSigners`, `requiredOwnerQuorum`, `GovState.WellFormed`, `applyGovOp`.
  - Multi-part line & single-task gate: `FactWrite`, `CasExpect`, `WakeEnvelope`, `ActAuth`, `PermMutation`, `IndexRegistration`, `WatchSub`, `ArrivedAct`, `GateVerdict`, `JudgedLineEntry`, `PartLogEntry`, `AnswerReceipt`, `PartState`, `LaneState`, `World`, `holdsDirectPartRight`, `maySeePart`, `serverProxyEmitGate`, `applyPlaceWrite`, `rebuildPlacesFromPartLog`, `actDigestOf`, `makeReceipt`, `getPrincipalTaint`, `setPrincipalTaint`, `partFlowAllowedWithoutRelease`, `releaseCoversFlow`, `checkTaintFlows`, `verifyLocalVoucher`, `applyBucketEdits`, `runPartIndexesFaultIsolated`, `GateOutcome`, `recordRefusedOnLane`, `checkAndApplyPermMutations`, `judgeAndApplyAct`, `StepEvent`, `stepWorld`.
- **Theorems:**
  - `basePointLeAux_refl`, `basePointLe_refl`

### 2.3 `Waist1/Safety.lean`
- **Theorems:**
  - **Never 1 & Pre-Gate Hygiene:** `Safe_Never1_NoMagicSystemPrincipal`, `Safe_RefusedHelper_ZeroStateChangeAndStampFree`, `Safe_Never1_UnverifiedCallerRefused`, `Safe_Never1_UnsealedOutsideObsRefused`, `Safe_Never1_UnsealedClockEpochRejected`, `Safe_Never5_OversizedDecimalBlockedPreEval`.
  - **Never 2, Monotone Causal `:base` DAG, & Verifier Revocation:** `Safe_Never2_CrossTaskWitnessSkewBlocked`, `Safe_Never2_And_A7_GateMonotoneIsolationAndAppendOnly`, `Safe_Never2_RevokedVerifierKillsSessions`.
  - **Never 3, Transitive Loans, & Vouchers:** `Safe_Never3_LoanStrictlyNarrows`, `Safe_Never3_A5_LentCannotEndAncestor`, `Safe_Never3_SubGrantUnderLoanRemainsLent`, `Safe_Never3_GrantAndLoanCannotWidenParts`, `Safe_Never3_NonOwnerGrantMustChainFromActedPerm`, `Safe_Never3_VoucherNeverGrantsOwnerAndRejectsSpent`.
  - **Never 4, Fixed Governance, & Call 4 Sensitivity:** `Safe_Never4_GovWellFormedPreserved`, `Safe_Never4_BaseNeverCloses`, `Safe_Never4_AntiSybilDilutionAndMinorityCoupBlocked`, `Safe_Call4_ParameterSensitivity`.
  - **Never 5, Rebuild, & Fault-Isolated Index Folds:** `chargeBytes_le`, `Safe_Never5_Eval15BudgetBounded`, `Safe_Never5_RunTree15BudgetBounded`, `Safe_Never5_JudgedPartLogRebuildStep`, `Safe_Never5_FaultingIndexMarksStaleAndPreservesPlaces`.
  - **Never 6, Zero-Leak Slice, `revSeq`, External Egress `∅`, Fork Floor, & `S4` Quiescence:** `Safe_Never6_HumanNeverTainted`, `Safe_Never6_RevSeqEliminatesPostRevokePushLeak`, `Safe_Never6_TaintedExternalEgressBlockedEvenInPrivatePart`, `Safe_Never6_ForkClearanceFloorBlocksUnauthorizedRead`, `Safe_Never6_ForkClearanceFloorBlocksPublicGrant`, `Safe_Never6_LocalOwnerCannotReleaseForeignClearanceFloor`, `Safe_Never6_GrantReleaseRequiresSourcePartAuthority`, `Safe_Never6_UnauthorizedCannotEndRelease`, `Safe_Never6_BlindAppendBlocksCasOracle`, `Safe_W26_ArbitraryGriefersNeverDrainSubscriberWatchQuota`, `sumNatList_append`, `sumNatList_erase_le`, `Safe_S4_AutomatedWakeStrictlyDecreasesMeasure`.
  - **Structural Helpers & Non-Vacuity (`Reachable`):** `setLane_getLane_same`, `setLane_getLane_other`, `setPrincipalTaint_getLane`, `ite_recorded_cases`, `except_recorded_cases`, `except2_recorded_cases`, `except3_recorded_cases`, `except4_recorded_cases`, `ite_ok_cases`, `except_id_match_ok`, `Reach_Never1_And_Rebuild_NonVacuous`, `Reach_BaseLimitVoucherWithoutSystem_NonVacuous`, `Reach_Never2_CrossDeployMerge_NonVacuous`, `Reach_Never4_PersonalClose_And_Quorum3of5_NonVacuous`, `Reach_ClockEpochAdvance_NonVacuous`, `Reach_OwnerGrantAndEndRelease_NonVacuous`.
- **`#eval` Checks:**
  - `#eval runFaultingIndexScenario` (`true`)
  - `#eval run200WatchersVs64Griefers` (`true`)
  - `#eval falsifyUnrepairedAndVerifyRepaired` (`A1.7`, `A1.8`, `A2.1`, `A2.3`, `A2.4`, `H6` all `(true, true)`)
  - `#eval verifyRedTeamL1ToL4Regressions` (`L1a`, `L1b`, `L2`, `L3`, `L4a`, `L4b` all `true`)

---

## 3. `Waist2` Definitions, 15-Node AST Bundles, Theorems, & `#eval` Checks

### 3.1 `Waist2/Common.lean`
- **Definitions:** `runWorldSteps`, `WorldReachable`, 15-node `Expr15` builders (`eNil`, `eBool`, `eInt`, `eStr`, `eKw`, `eSym`, `eVar`, `eVec`, `eList`, `eSet`, `ePairExpr`, `eMap`, `eGet`, `eAssoc`, `eDissoc`, `eConj`, `eEq`, `eLt`, `eLte`, `eTypeOf`, `eNot`, `eAnd`, `eOr`, `eCtxInput`, `eStoreGet`, `eScanRange`, `eIndexGet`, `ePartMeta`), `makeViewEvalConfig`, `runView15`, `mkCoreSig`, `mkOwnerGovSig`, `mkSimpleAct`.
- **Theorems:** `runWorldSteps_implies_reachable`, `find_eq_some_pred`, `Safe_View15_NoHiddenPartLeak`.

### 3.2 `Waist2/W21_SelfKnowledge.lean` (`W2.1` Queryable Self-Knowledge)
- **15-Node `Expr15` Bundles & Definitions:** `w21FindToolsAst` (`X -> Y` converter/tool discovery + `:sys/edition-manifest` primitive verification), `w21LocalDiffAst` (`Value | Hide | Inherit` range-scan partition), `w21ChannelDriftAst` (voluntary pin vs. `:stable`/`:head` drift), `w21ManifestQueryAst`, `w21SeedWorld`, `w21SetupEvents`, `w21CheckRun`.
- **Theorems:** `Safe_W21_NoHiddenLeak`, `Safe_W21_ManifestIntrospectionExact`, `Reach_W21_SelfKnowledge`.
- **Compile-Time & `#eval` Checks:** `#guard w21CheckRun == true`, `#eval ("W2.1-QueryableSelfKnowledge-DiscoverDiffDrift", w21CheckRun)`.

### 3.3 `Waist2/W22_Overlays.lean` (`W2.2` `K`-Deep Named-Channel Overlays)
- **15-Node `Expr15` Bundles & Definitions:** `w22OverlayResolveAst` (FIFO `K`-hop `:fold` DAG resolver supporting `:stable` / `:head` channels, digest pins, visited-set cycle cut, unreadable-upstream skip, and `Value | Hide | Inherit`), `OverlayDiag`, `LaneOverlaySpec`, `resolveUpstreamList`, `resolveOverlayDAG`, `w22SeedWorld`, `w22EventsPhase1`, `w22FullLoopCheck`, `w22AllReachEvents`, `isInheritOp`.
- **Theorems:** `Safe_W22_MutualCycleCutsDeterministically`, `Safe_W22_UnOverrideRestoresUpstream`, `Safe_W22_UnreadableUpstreamNonInterference`, `Safe_W22_DAGUnreadableNonInterference`, `Reach_W22_KDeepNamedChannelAndUnOverride`.
- **Compile-Time & `#eval` Checks:** `#guard w22FullLoopCheck == true`, `#eval ("W2.2-KDeepNamedChannels-CycleCut-UnOverride", w22FullLoopCheck)`.

### 3.4 `Waist2/W23_CompilerBundles.lean` (`W2.3` `:base` Clojure-to-Tree Compiler & Promotion Bundles)
- **15-Node `Expr15` Bundles & Definitions:** `w23BaseCompilerBundleAst` (self-hosted recursive S-expr compiler AST executing inside `Eval15`, stripping `#voucher`s via `:voucher/strip`, computing canonical SHA-256 digest and salted private commitments), `reifyValAstToExpr15`, `compileCljSExpr` / `compileCljList` / `compileCljPairs` / `extractParamNames`, `SelfDescribingBundle`, `BundleCanonTok`, `encodeBundlePrefixFree`, `w23SampleCljSource`, `w23HelperAst`, `w23SeedWorld`, `w23CheckCompilePromoteClose`, `w23CleanSeedWorld`, `w23ReachEvs`.
- **Theorems:** `bundle_field_map_append_inj`, `Safe_W23_PrefixFreeBundleInjective`, `Safe_W23_PromotionStripsAllVouchers`, `digitChar_ne_colon`, `toDigitsCore_no_colon`, `natRepr_no_colon`, `split_at_first_colon_eq`, `Safe_W23_SaltedCommitDistinct`, `Safe_W23_PromotionSurvivesDraftPrivacy`, `Reach_W23_CompilePromoteAndCloseDraft`.
- **Compile-Time & `#eval` Checks:** `#guard w23CheckCompilePromoteClose == true`, `#eval ("W2.3-SelfHostedRecursiveCompilePromoteClose", w23CheckCompilePromoteClose)`.

### 3.5 `Waist2/W24_SignInGovernance.lean` (`W2.4` `:base` Sign-In Verifiers & `2k > n` Governance)
- **15-Node `Expr15` Bundles & Definitions:** `w24SignInVerifierAst` (OIDC RS256 / WebAuthn P-256 / Ed25519 + operator challenge-seal check outputting `(D, Y, Z) -> K_sess`), `VerifierAssertion`, `PersonalLaneAuthState`, `verifyPersonalLaneLogin`, `loginViaBaseRoutingHint`, `majorityThreshold` (`n / 2 + 1`), `w24SeedWorld`, `w24FullCheck`, `w24CleanSeedWorld`, `w24ReachEvs`.
- **Theorems:** `Safe_W24_NoBaseImpersonation`, `Safe_W24_NoReplayRequestId`, `Safe_W24_VerifierRevocationKillsSession`, `Safe_W24_MajorityBounds`, `filter_len_partition`, `nodup_subset_len_le`, `Safe_W24_MajorityQuorumIntersection` (arbitrary-`N` strict majority intersection), `Safe_W24_TwoOfFiveCoupBlocked`, `Safe_W24_ActiveOwnerCannotBeTimedOut`, `Reach_W24_SignInRevokeAndMajorityGov`.
- **Compile-Time & `#eval` Checks:** `#guard w24FullCheck == true`, `#eval ("W2.4-SignInVerifiers-2kGtNGovernance-LivenessFallback", w24FullCheck)`.

### 3.6 `Waist2/W25_AsksTriage.lean` (`W2.5` `K`-Hop Asks & Falsifiable 3-Bucket Triage)
- **15-Node `Expr15` Bundles & Definitions:** `w25VerifyRefusalReceiptAst` (`S33` gate-sealed refusal receipt verifier), `w25ForwardAskStripAst` (`K`-hop ask sanitizer stripping private lane context & `#voucher`s), `w25ThreeBucketTriageAst` (`:sys/edition-manifest` 3-bucket triage + scoped `PartId.thread askId`), `Bucket3State`, `CandidateWaist2Solution`, `stepBucket3Claim`, `w25SeedWorld`, `w25FullCheck`, `w25ReachEvs`.
- **Theorems:** `Safe_W25_Bucket3FalsificationAndDeployAutoWake`, `recordRefused_verdict_ne_taken`, `ite_recorded_cases_w25`, `Safe_W25_BlindInboxCasOracleBlocked`, `Safe_W25_SubLoanSharesRootAccountableQuota`, `Reach_W25_RefusalRaiseAndScopedReply`.
- **Compile-Time & `#eval` Checks:** `#guard w25FullCheck == true`, `#eval ("W2.5-KHopAsks-S33Refusal-3BucketTriage-BlindInbox", w25FullCheck)`.

### 3.7 `Waist2/W26_WatchReactive.lean` (`W2.6` `"Watch This State"` Reactive Multi-Agent Loop)
- **Definitions:** `dispatchSubscriberFundedWatches`, `w26Broadcast200Check`, `w26RealGate200WatchersVs64Griefers` (live 202-lane `Waist1.judgeAndApplyAct` trace: 64 hostile griefer wakes -> `8` Taken, `56` Refused; 200 honest user lanes -> all `200` Taken), `w26SeedWorld`, `w26ReachEvs`.
- **Theorems:** `Safe_W26_HumanNeverTainted`, `Safe_W26_TaintedExternalEgressBlocked`, `Safe_W26_SingleFireNoReplay`, `lookup_filter_lane_none`, `dispatchWatchLoop_wakes_honest`, `Safe_W26_ArbitraryWatchersNoGrieferStarvation`, `Safe_W26_EpochQuiescenceDecrease`, `Reach_W26_MultiAgentWatchAndEpochRefill`.
- **Compile-Time & `#eval` Checks:** `#guard w26Broadcast200Check == true`, `#guard w26RealGate200WatchersVs64Griefers == (8, 56, 200)`, `#eval ("W2.6-200WatchersVs64Griefers-(GriefTaken,GriefRefused,HonestWoken)", w26RealGate200WatchersVs64Griefers)`.

### 3.8 `Waist2/W27_MaterializedIndexes.lean` (`W2.7` Live Materialized Discourse-Graph Index Folds)
- **15-Node `Expr15` Bundles & Definitions:** `w27DiscourseIndexAst` (incremental 15-node `indexStep` bundle indexing `Question | Claim | Evidence | Source` nodes and `informs | supports | opposes | grounds-in` edges into `BucketPage`s), `w27FaultingIndexAst`, `KeyedGpuPatch`, `streamGatedWebGpuPatches` (`revSeq` epoch fence), `applySingleBucketEditStep`, `w27SeedWorld`, `w27FullCheck`, `w27CleanSeedWorld`, `w27ReachEvs`.
- **Theorems:** `Safe_W27_FaultIsolationPreservesCommittedFacts`, `Safe_W27_FaultingIndexMarksStale`, `applySingleBucketEditStep_bound64`, `Safe_W27_BucketPageBound64`, `Safe_W27_RevSeqEliminatesA4PostRevokeLeak`, `Reach_W27_FaultIsolationAndRevSeqBump`.
- **Compile-Time & `#eval` Checks:** `#guard w27FullCheck == true`, `#eval ("W2.7-DiscourseGraphIndexFold-FaultIsolation-RevSeq", w27FullCheck)`.

### 3.9 `Waist2/W28_VouchersWorldSeams.lean` (`W2.8` Vouchers Inside Values, Forkable Outside World, & Sibling Seams)
- **15-Node `Expr15` Bundles & Definitions:** `w28ReplaySealedWorldAst` (15-node sealed outside-observation verifier & deterministic draft-lane replay), `SiblingSeamReadTicket`, `mintSiblingSeamTicket`, `ErasablePersonalVault`, `erasePersonVault`, `lookupPersonByEmail`, `lookupPersonDisplayKey`, `w28SeedWorld`, `w28TestVoucher`, `w28FullCheck`, `w28ReachEvs`.
- **Theorems:** `ite_ok_implies`, `Safe_W28_LocalVoucherSafety`, `Safe_W28_DraftForkClearanceFloorAntiLaunder`, `Safe_W28_Call6aErasurePreservesLineFoldDeterminism`, `Reach_W28_ForkFloorBlocksThirdParty`.
- **Compile-Time & `#eval` Checks:** `#guard w28FullCheck == true`, `#eval ("W2.8-VouchersInValues-ForkFloor-SiblingSeam-Call6aVault", w28FullCheck)`.

### 3.10 `Waist2/Day1Loop.lean` (§3.1 Full Day-1 Softland Composition Loop)
- **Definitions:** `day1GenesisWorld`, `day1EndToEndCheck` (end-to-end execution composing Passkey sign-in `W2.4`, tool discovery `W2.1`, `K`-hop ask + Bucket-2 triage + `#voucher` reply `W2.5`/`W2.8`, Clojure S-expr compilation `W2.3`, 3-of-5 `:base` promotion + voucher stripping `W2.3`/`W2.4`, `Un-override` fallback to `:stable` `W2.2`, single-fire agent watch wakeup `W2.6`, and Discourse-Graph `BucketPage` WebGPU patch emission `W2.7`), `day1CleanGenesis`, `day1ReachEvs`.
- **Theorems:** `Reach_Day1_FullCompositionLoop`.
- **Compile-Time & `#eval` Checks:** `#guard day1EndToEndCheck == true`, `#eval ("Day1-W2.1-to-W2.8-UnifiedCompositionLoop", day1EndToEndCheck)`.

---

## 4. Verification Commands

```bash
cd /mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/04-lean
lake build Waist1 Waist2
```
