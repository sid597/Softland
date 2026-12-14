rev: 4
depends_on_rev: 4

# Stage 4 Manifest — Two-Gear Lean 4 Executable Falsification & Unbounded Deductive Proofs

## 1. Build, Toolchain, & Non-Vacuity Verification Summary

- **Toolchain**: `leanprover/lean4:v4.36.0`, Lake `5.0.0` (`packages = []` — pure Lean 4 + bundled `Std` only, **zero Mathlib**).
- **Strict Compiler Flags**: `autoImplicit = false`, `relaxedAutoImplicit = false`.
- **Forbidden Construct Audit**:
  - `0 sorry` / `0 sorryAx`
  - `0 axiom` (zero custom axioms; only standard Lean kernel logical foundations `[propext, Classical.choice, Quot.sound]`, or `[propext]` on constructive injectivity/provenance lemmas)
  - `0 partial` / `0 unsafe` (100% structural recursion or explicit `Nat` fuel + visited-set termination)
  - `0 native_decide` / `0 Lean.ofReduceBool` / `0 Lean.trustCompiler` (all concrete Gear-4A trace & regression theorems proved in-kernel via `by decide` and `rfl`)
  - `0 warnings` across all 20 Lake build jobs.
- **Single Unified Transition Kernel**: Both Gear 4A (`Softland/Falsify.lean`) and Gear 4B (`Softland/Theorems/*.lean`) execute and prove over the **exact same** `Softland.step : State → Label → Option State` (`Softland/Model.lean:3676`) and pure query projections `evalRead`, `evalReadBoundaryObs`, `evalReadInbound`, `evalSelfKnowledge`, and `resolve`.
- **Gate G1 Remediation Summary (`rev: 2`, `rev: 3`, & `rev: 4`)**:
  - **`CE1` (Untruncated Injective Artifact Digests)**: Replaced truncated `Nat` digest hashing with untruncated prefix-free `List Nat` token encoding (`Digest`, `encList`, `valueTokens`, `capMaskTokens`, `artifactDigest`) covering **all** `Artifact` fields and **all 8** `CapMask` coordinates, with machine-checked `theorem artifactDigest_injective : artifactDigest a1 = artifactDigest a2 → a1 = a2` (`Softland/Model.lean:704`) and payload-equality strengthening in `Safe_PromotionDigestMatchAntiTOCTOU`.
  - **`CE2` (Inbox-Scope Delegation, Tombstone Revocation, & Non-Monotonic Escalation Closure)**: Evaluated `emitAskCaps` strictly at target `nstTgt.inbScope` in both `opSubmitInbound` and `mopEmitAsk`; inserted explicit `{ mask := CapMask.bot, ..., revokedOnScope := true }` tombstone slices on `.evScopeLinkRevoke` even when no prior slice existed; enforced `!revokedOnUp` in `opForwardInbound`; restricted non-admin scope-targeted `opRevokeDelegation (some σ)` and `lblAgentRevoke` to `σ ∈ lc.scopes`.
  - **`CE3` (Causal Delegation Provenance)**: Added `parentLinkId? : Option DelegationId` to `LinkCore`, populated via `resolveDelegationParentLink`, and enforced causal parent-child lineage (`lc.parentLinkId?.isNone` at root link and `lcNext.parentLinkId? == some lid` on every sub-link hop) in `evalChain` and `climbLinkAncestor` (`evalChain_parentLink_provenance`).
  - **`CE4` (Dedicated Sponsor Enrollment Message)**: Added `SignableMsg.msgEnrollSponsor pSp curNonce vTarget pNew` and `verifySponsorPrinAuth`, binding sponsor signatures to both target layer `sstS.owner` and `pNew` without reusing `opUpdateAuthBinding []`.
  - **`CE5` (Monotonic Permanent `usedReqIds` Anti-Replay)**: Added monotonic never-erased `BoundaryLocalState.usedReqIds` (preserved across `.evClockTick` and `.evAuthObsFailed`), preventing duplicate `lblAuthInit`/`opRequestExternalIO`/`mopExternalIO` `ReqId` reuse forever (`authInit_replay_rejected_forever`, `Safe_AuthInitReqIdPermanentAntiReplay`) and covering historical `lblAuthInit`/`lblAuthComplete` replay in `Safe_NoImpersonationByFoundationSteward`.
  - **`CE6` (Collision-Free `WatchId`, Permanent `consumedWatchIds`, & Uniform Reactive Taint)**: Structured `WatchId` as `{ srcScope, writeEpoch, subId, seq }` paired with monotonic `ScopeLocalState.consumedWatchIds` (`Safe_PermanentWatchSingleConsumption`), enforced `checkReactiveTaint` across `opRecordPromoCheck`, `opApprovePromotion`, `opUnsubscribeWatch`, `opEndInvoke`, `opRequestExternalIO`, `opRotateRecoveryAnchors`, and target-scope `checkFrameTaint` on `mopDelegate` (`Safe_NoUnauthorizedDeclassification_TaintGate_Full`), and updated `.setCascadeSteps` atomically across `[nst.privScope, nst.expScope, nst.inbScope]`.
  - **`CE7` (`AclGrant` Snapshot Resolution, Triage Watermarks, Recovery Anchor Gate, Dedicated `boundaryObs`, & Graph-Level Cycle Self-Knowledge)**: Removed redundant `!visAllows` filter in `resExpKey` so `AclGrant` readers resolve (`Safe_PromotionDependencyClosure` without workaround premises); enforced `checkScopeRead` watermarks in `evalReadInbound` (`evalReadInbound_agent_respects_watermark`); gated `opRotateRecoveryAnchors` strictly on `ScopeRecSig(v)`; separated `ScopeLocalState.boundaryObs` + `evalReadBoundaryObs` from `sst.data`; and added dependency-graph DFS `collectDepCycleDiags` in `evalSelfKnowledge`.
  - **`CE8` (`mopExternalIO` Target-Scope Taint Check & Selective-Declassification 2-Run `LowEquiv` Non-Interference)**: Enforced BOTH `checkFrameTaint (.toExtIO prim)` AND `checkFrameTaint (.toScope σDst)` in `execArtifactMicroOp` `.mopExternalIO` (matching `opRequestExternalIO`), updated `mopDeclassTargets`, and proved `Safe_NoUnauthorizedDeclassification_SelectiveNonInterference` (`AuthRecoveryConfinement.lean:4300`) establishing 2-run `LowEquiv` non-interference even when selective declassification edges out of `σ_priv` exist whenever any non-self target in `mopDeclassTargets σHost mop` lacks an explicit edge.
  - **`CE9` (Universal `evalChain` Validation Across All Delegated/Reactive `CoreOp`s & Reactive Taint Gate on `opSplitFuelToSubAgent`)**: Enforced `(capAtScope σHost).isSome` on `opEndInvoke` and `M.activeScopes.any (fun σ => (capAtScope σ).isSome) && reactiveTaint?.isNone` on `opSplitFuelToSubAgent`, closing cross-agent `MaxTriggers` exhaustion and non-public watch fuel-split side channels across all 30 `CoreOp` constructors, and proved `Safe_DelegatedAndReactiveRequireValidEvalChain` (`DelegationAndResolution.lean:5427`).
  - **`CE10` (Exact Total-Link Fuel Bound in `isLinkAncestorActor` & Unbounded `m`-Hop Defensive Revocation Completeness)**: Replaced `M.streams.length * 8 + 4` with `totalStoredLinksCount M + 1` (`Softland/Model.lean:2671-2678`), and proved `Safe_AncestorDefensiveRevokeCompleteness` (`DelegationAndResolution.lean:8323`) guaranteeing `isLinkAncestorActor M (.root p0) targetId = true` and `isLinkAncestorActor M lcAnc.delegator targetId = true` across arbitrary `m`-hop accepted chains regardless of how many links accumulate on fixed `agentLog` streams.
  - **`CE11` (`ForwardFromGrantEpoch` Delegation Off-By-One Closure & Universal Pre-Grant Write-Then-Delegate Exclusion)**: Updated `stepCreateDelegationSlice` (`Softland/Model.lean:2814`) and defensive watermark/tombstone fallbacks (`prevVisWatermarkForReader` at `L1470`, `.evScopeLinkRevoke` tombstone at `L1760`, and `checkRootScopeReadWatermark` at `L2159`) to stamp `sst.scopeEpoch + 1` (matching `applyPolicyPatch` `.setVis` and `.addAclGrant`), added an executable no-intervening-`opManagePolicy` pre-grant exclusion + post-grant admission regression probe (`ce11Ok` in `Softland/Falsify.lean:1269-1326`), proved the reachable scope write-epoch bound `reachable_scopeWriteEpochsWF` (`DelegationAndResolution.lean:4303`), and proved universal pre-grant write-then-delegate exclusion `Safe_DelegationForwardFromGrantEpochExcludesPreGrant` (`DelegationAndResolution.lean:5118`), `Safe_DelegationForwardFromGrantEpochExcludesPreGrant_NoDup` (`L5318`), and conjunct `(a.6)` of `Safe_GrantWatermarkAndRevocationEpoch` (`L5381`) across `evalRead`, `mopRead`, `resExpKey`/`resolve`, and `evalReadInbound`.
- **Anti-Vacuity Structural Invariants**:
  1. **Unbounded `Nat` / `List Nat`-backed carrier IDs**: `PrincipalId`, `AgentId`, `LogId`, `ScopeId`, `NodeId`, `SymbolKey`, `ChannelId`, `Digest` (`List Nat`), `KeyId`, `SessionId`, `DelegationId`, `InboundId`, `TagId`, `PropId`, `CheckId`, `ReqId`, `InvId`, `SubId`, `WatchId`, `RegId`, `IssuerId`, `SubjectId`, `PrimId` (`Softland/Model.lean:52-155`), never finite `Bool` or `Fin k`.
  2. **Zero post-genesis `:system` ghost oracle**: `Label` (`Softland/Model.lean:1040`) has 9 externally grounded constructors (`lblEnrollPrincipal`, `lblAuthInit`, `lblAuthComplete`, `lblPrincipal`, `lblDelegated`, `lblAgentRevoke`, `lblReactive`, `lblArtifactOp`, `lblBoundary`); every boundary tick/observation requires `verifyBoundarySeal cfg.kBnd` and fresh/pending request correlation.
  3. **Adversarial capability semantics for stored code-as-data**: `lblArtifactOp` (`ArtifactMicroOp`, `Softland/Model.lean:968`) permits an untrusted invoked artifact to attempt all 9 micro-ops including cross-scope reads/writes, asks, external I/O, sub-delegation, policy mutation, auth-binding mutation, node recovery hijack, and forged observation injection — gated strictly by `CapMask.meet ctx.cap cLive` and reactive/frame taint (`ctx.taintedBy`), with full 2-run relational `LowEquiv` non-interference (`Safe_NoUnauthorizedDeclassification`).
  4. **Universal Quantification**:
     - `Reach_UniversalScopedRecovery` (`AuthRecoveryConfinement.lean:712`) quantifies over `∀ (cfg : Config) (s : State), Reachable cfg s → ∀ v ∈ s.mat.activeNodes, ∀ (S_target : List PrincipalId), S_target ≠ [] → ∃ trace s', Steps s trace s' ∧ StewardsRestoredTo v S_target s'`.
     - `Reach_InSystemExtension` (`ReplayExtQuiescence.lean:6059`) quantifies universally over `∀ (cfg : Config) (ec : ExtensibleConfig cfg), ...` (paired with concrete 19-step bootstrap witness `Reach_InSystemExtension_H1`).
     - `Safe_Bucket3IffUniverseObstruction` (`InboxTriagePromo.lean:2587`) proves the genuine `↔` biconditional (`step = some s' ↔ ∃ u ∈ rec.reqPrims, u ∉ s.cfg.uDep`).
     - `Safe_ReactiveWellFoundedQuiescence` (`ReplayExtQuiescence.lean:3119`) proves unconditional `WellFounded RevAutoStep` across all automated transitions via strict `Nat` `eFuel` decrease, paired with `Safe_PermanentWatchSingleConsumption` (`ReplayExtQuiescence.lean:7664`) and `Reach_MultiHopReactiveCascade` (`> 1` automated reactive hops).

---

## 2. Package Layout & Module Line Counts (`39,446` Lines Pure Lean 4 in `Softland`)

| File | Lines | Role |
|---|---:|---|
| `lean-toolchain` | 1 | Pins `leanprover/lean4:v4.36.0` |
| `lakefile.toml` | 10 | Pure Lean 4 + `Std` package (`packages = []`, `autoImplicit = false`, `relaxedAutoImplicit = false`) |
| `Softland.lean` | 7 | Root library module importing `Softland.Model`, `Softland.Falsify`, `Softland.Theorems` + `#print axioms` |
| `Softland/Model.lean` | 4,147 | `M1..M24`: Unbounded carriers, lattices, untruncated injective digests (`artifactDigest_injective`), stream-local `foldLocal` & `materialize`, cycle-cutting `resolve`, `evalChain`, `totalStoredLinksCount`, `transClosure`, unified `step`, and pure queries |
| `Softland/Falsify.lean` | 1,333 | Gear 4A: Executable `#eval` & kernel-checked `by decide` trace witnesses for all 12 stories `H1..H12` + `GateG1Regressions_verified` (including `CE1..CE11` regression probes) |
| `Softland/Theorems.lean` | 97 | Gear 4B umbrella re-exporting all 5 theorem modules + `#print axioms` audit across all 56 exported theorems |
| `Softland/Theorems/Common.lean` | 3,677 | Shared stream-local materialization (`localAt_materialize_eq_foldLocal`), `MatPlacementWF`, `WF` preservation (`reachable_WF`), `Steps`, and `eFuel` accounting infrastructure |
| `Softland/Theorems/ReplayExtQuiescence.lean` | 7,699 | `M25` (Replay Determinism & Unforged Observations + `authInit` permanent anti-replay), `M26` (Universal & `H1` In-System Extensibility), `M35` (Reactive Fuel Decrease, `WellFounded` Quiescence, & `Safe_PermanentWatchSingleConsumption`) |
| `Softland/Theorems/AuthRecoveryConfinement.lean` | 9,031 | `M27` (Anti-Impersonation under historical replay, `Safe_AuthInitReqIdPermanentAntiReplay`, & 2-Phase Self-Bound Login), `M28` (Universal Scoped Recovery & Scope Isolation), `M29` (Artifact Capability Confinement, Full Taint Gate, & Zero/Selective-Declassification 2-Run Relational `LowEquiv` Non-Interference) |
| `Softland/Theorems/DelegationAndResolution.lean` | 8,433 | `M30` (`evalChain_parentLink_provenance`, `Safe_DelegatedAndReactiveRequireValidEvalChain`, `Safe_AncestorDefensiveRevokeCompleteness`, Multi-Hop Delegation Attenuation, Transitive Revocation, `Safe_DelegationForwardFromGrantEpochExcludesPreGrant`, Watermarks), `M31` (Total Cycle-Bounded Resolution, `PinSnap` Invariance, `OpUnoverride` Restoration) |
| `Softland/Theorems/InboxTriagePromo.lean` | 5,022 | `M32` (`evalReadInbound_agent_respects_watermark`, Inbox Sender Isolation, Anti-Spoofing, Per-Sender Quota Non-Starvation), `M33` (Bucket-1 Witness & Bucket-3 `↔` Universe Obstruction), `M34` (Anti-TOCTOU Injective Digest Promotion & Dependency Closure) |

---

## 3. Mapping `M1..M35` (`03-math-problem.md` `rev: 4`) to Lean 4 Declarations

### 3.1 Mathematical Model & Transition Kernel (`M1..M24` in `Softland/Model.lean`)

| Math Item | Upstream Tracking | Lean File : Line | Lean Declaration(s) |
|---|---|---|---|
| `M1` | `[C1, P1, P4, P5, P6, P9]` | `Softland/Model.lean:52-150` | `PrincipalId`, `AgentId`, `ActorId`, `LogId`, `bndLog`, `prinLog`, `agentLog`, `actorLog`, `isCustomStream`, `ScopeId`, `ScopeRole`, `NodeId`, `v0`, `SymbolKey`, `ChannelId`, `ch0`, `Digest`, `KeyId`, `SessionId`, `DelegationId`, `InboundId`, `TagId`, `PropId`, `CheckId`, `ReqId`, `InvId`, `SubId`, `WatchId`, `RegId`, `IssuerId`, `SubjectId` |
| `M2` | `[C1, C2, P3, P7, P13, P14, P30]` | `Softland/Model.lean:152-169, 982-1020` | `PrimId`, `uBoot`, `uPure`, `PubKey`, `PrivKey`, `SignableMsg` (including `msgEnrollSponsor`), `Sig`, `BoundarySeal`, `verifySig`, `verifyBoundarySeal` |
| `M3` | `[C2, P4, P6, P9, P10, P22, P23, P26]` | `Softland/Model.lean:172-252` | `ToppedFinset`, `Visibility`, `Visibility.ownerOnly`, `Visibility.submitterAndStewards`, `Visibility.scopedSet`, `Visibility.submitterAndScoped`, `Visibility.publicAuth`, `visAllows`, `visSubsumes`, `EnrollmentPolicy`, `d0Enroll`, `d0VisPriv`, `d0VisInb` |
| `M4` | `[C2, P4, P8, P11, P12, P22]` | `Softland/Model.lean:255-345` | `DeclassTarget`, `CapMask`, `CapMask.bot`, `CapMask.meet`, `CapMask.join`, `CapMask.le`, `CapMask.d0Pure`, `CapMask.d0Local` |
| `M5` | `[C2, P3, P6, P7, P8, P16, P30]` | `Softland/Model.lean:348-376, 1021-1033, 1065-1084` | `VerifierRef`, `d0VerifierRef`, `CredRule`, `AnchorPossessionSig`, `verifyAnchorPossession`, `AgentProof`, `PrinProof`, `PendingAuthStatus`, `PendingAuthChallenge` |
| `M6` | `[C1, C2, C3, P9, P15, P16, P17, P18, P19, P29]` | `Softland/Model.lean:379-401, 1096-1105, 2279-2449` | `DepEdgeMode`, `d0DepEdgeMode`, `OverlayCell`, `d0OverlayCell`, `CycleDiag`, `ExpSnapshot`, `checkScopeRead`, `resExpKey`, `resolve`, `resolveAtCursor` |
| `M7` | `[P1, P2, P11, P17, P26]` | `Softland/Model.lean:474-727, 2450-2633` | `ArtKind`, `Artifact`, `encList`, `valueTokens`, `capMaskTokens`, `artifactDigest`, `artifactDigest_injective`, `lookupReadableArtifact`, `canReadDigest`, `resExpSubsumed`, `transClosure` |
| `M8` | `[C2, C3, P6, P8, P28, P29]` | `Softland/Model.lean:730-808, 2218-2278, 2659-2697` | `Bound`, `withinBound`, `Persistence`, `d0Persistence`, `GrantHistoryMode`, `d0GrantHistory`, `AclGrant`, `grantWatermark`, `ScopeLinkSlice`, `sliceWatermark`, `DelegationLinkSpec`, `LinkCore` (`parentLinkId?`), `evalChain`, `climbLinkAncestor`, `totalStoredLinksCount`, `isLinkAncestorActor`, `resolveDelegationParentLink` |
| `M9` | `[C2, P14, P20, P21, P22, P23, P24, P25, P28]` | `Softland/Model.lean:811-850, 2744-2759` | `InboundQuota`, `d0InboundQuota`, `TriClass` (`cat1`, `cat2`, `cat3`), `tagMissingArtifact`, `tagMissingGrant`, `TriageEntry`, `InboundRecord`, `openInboundCount`, `checkCat1Pointers` |
| `M10` | `[C2, P20, P21, P26, P28]` | `Softland/Model.lean:852-860` | `PromoProposal` (`passedChecks`, `approvals`, `committed`) |
| `M11` | `[C2, C3, P20, P27, P28]` | `Softland/Model.lean:862-882, 2061-2083` | `WatchSub`, `WatchEvent`, `sumAgentsFuel`, `sumFramesFuel`, `eFuel` |
| `M12` | `[P2, P11, P12, P13, P27]` | `Softland/Model.lean:404-471, 884-897` | `Value`, `payloadSize`, `PureOp`, `Expr`, `evalExpr`, `InvCtx` |
| `M13` | `[C1, C3, P1, P2, P6, P8, P9, P13, P30]` | `Softland/Model.lean:1106-2114` | `BoundaryLocalState` (`usedReqIds`), `PrinLocalState`, `AgentLocalState` (`agentFuel`), `NodeLocalState`, `ScopeLocalState` (`consumedWatchIds`, `boundaryObs`), `mkInitialScopeState`, `StreamState`, `Config`, `Config.valid`, `CommittedEvent`, `eventStream`, `projectStream`, `initLocal`, `applyLocal`, `foldLocal`, `MatState`, `applyGlobal`, `materialize`, `MatState.reqIdUsed`, `State`, `initState`, `commitEvents`, `WF` |
| `M14` | `[C1, P6, P7, P8]` | `Softland/Model.lean:1040-1062, 2635-2640, 3666` | `Label` (`lblEnrollPrincipal`, `lblAuthInit`, `lblAuthComplete`, `lblPrincipal`, `lblDelegated`, `lblAgentRevoke`, `lblReactive`, `lblArtifactOp`, `lblBoundary`), `isAutoLabel`, `verifyAgentAuth`, `step` |
| `M15` | `[C2, P3, P6, P7, P8, P10, P30]` | `Softland/Model.lean:922-966, 1026-1033, 2642-2657, 3625-3745` | `CoreOp` (`opUpdateAuthBinding`, `opRecoverPrincipal`, `opRotateRecoveryAnchors`, `opRecoverNode`), `PrinProof`, `resolvedExtClaims`, `verifyDirectPrinAuth`, `verifySponsorPrinAuth`, `step` (`lblEnrollPrincipal`, `lblAuthInit`, `lblAuthComplete`, `lblPrincipal`) |
| `M16` | `[C2, C3, P1, P2, P3, P4, P5, P9, P10, P11, P15, P16, P17, P18, P29]` | `Softland/Model.lean:906-966, 2183-2216, 2846-3113` | `PolicyPatch`, `CoreOp` (`opCreateNode`, `opWriteData`, `opStoreArtifact`, `opSetOverlay`, `opUnoverride`, `opPublishChannel`, `opSetDeps`, `opManagePolicy`), `rootAuthOnScope`, `execCoreOp` |
| `M17` | `[C3, P8, P27, P28, P29]` | `Softland/Model.lean:925-928, 944-946, 2788-2885, 3060-3113, 3774-3837` | `CoreOp` (`opRegisterAgent`, `opAllocateFuel`, `opSplitFuelToSubAgent`, `opCreateDelegation`, `opRevokeDelegation`), `stepCreateDelegationSlice`, `foldCreateDelegationSlices`, `collectActiveLinkCores`, `execCoreOp`, `step` (`lblDelegated`, `lblAgentRevoke`) |
| `M18` | `[P2, P11, P12, P13, P22, P27]` | `Softland/Model.lean:947-980, 3114-3165, 3490-3623, 3894-3916` | `CoreOp.opBeginInvoke`, `CoreOp.opEndInvoke`, `ArtifactMicroOp`, `execArtifactMicroOp`, `step` (`lblArtifactOp`) |
| `M19` | `[C1, P6, P7, P13, P27]` | `Softland/Model.lean:900-904, 1034-1038, 1085-1093, 3166-3185, 3918-3953` | `BoundaryOutcome`, `BoundaryEvent`, `ScopeBoundaryReq`, `CoreOp.opRequestExternalIO`, `ArtifactMicroOp.mopExternalIO`, `step` (`lblBoundary`) |
| `M20` | `[C2, P11, P20, P21, P22, P23]` | `Softland/Model.lean:951-956, 3187-3280, 3530-3561` | `CoreOp` (`opSubmitInbound`, `opForwardInbound`, `opClarifyInbound`), `execCoreOp`, `ArtifactMicroOp.mopEmitAsk`, `step` |
| `M21` | `[C2, P14, P20, P21, P24, P25, P28]` | `Softland/Model.lean:820-836, 957-958, 3282-3355` | `CoreOp.opTriageInbound`, `TriClass` (`cat1`, `cat2`, `cat3`), `TriageEntry`, `execCoreOp`, `step` |
| `M22` | `[C2, P11, P20, P21, P26, P28]` | `Softland/Model.lean:959-963, 3357-3453` | `CoreOp` (`opProposePromotion`, `opRecordPromoCheck`, `opApprovePromotion`, `opCommitPromotion`), `execCoreOp`, `step` |
| `M23` | `[C2, C3, P8, P11, P20, P27, P28, P29]` | `Softland/Model.lean:964-966, 2694-2742, 3455-3488, 3839-3892` | `HopOrigin`, `emitWatchEventsForWrite`, `CoreOp.opSubscribeWatch`, `CoreOp.opUnsubscribeWatch`, `step` (`lblReactive`) |
| `M24` | `[C1, C3, P9, P10, P14, P15, P16, P19, P21, P22, P29]` | `Softland/Model.lean:3957-4120` | `evalRead`, `evalReadBoundaryObs`, `evalReadInbound`, `collectDepCycleDiags`, `SelfKnowledgeReport`, `evalSelfKnowledge` |

### 3.2 Unbounded Deductive Theorem Pairs (`M25..M35` in `Softland/Theorems/*.lean`)

| Math Group | Upstream Tracking | Lean File : Line | Exported Theorem(s) |
|---|---|---|---|
| `M25` | `[C1, P6, P7, P13]` | `Softland/Theorems/ReplayExtQuiescence.lean:154, 172, 194, 1408, 1505` | `Safe_ReplayDeterminism`, `Safe_ReplayDeterminism_Reachable`, `Safe_ReplayDeterminism_ColdInterleaving`, `Safe_UnforgedObservations` (including `authInit_replay_rejected_forever`), `Reach_AttestedObservationFold` |
| `M26` | `[C2, P1, P2, P3, P4, P5, P6, P7, P10, P13, P16, P23, P29]` | `Softland/Theorems/ReplayExtQuiescence.lean:3345, 6059` | `Reach_InSystemExtension` (universal over `∀ cfg (ec : ExtensibleConfig cfg)`), `Reach_InSystemExtension_H1` (concrete 19-step bootstrap witness) |
| `M27` | `[P4, P6, P7, P9, P10, P16, P30]` | `Softland/Theorems/AuthRecoveryConfinement.lean:8417, 8590, 8703, 9005` | `Safe_NoImpersonationByFoundationSteward` (covering historical `lblAuthInit`/`lblAuthComplete` replay), `Safe_NoImpersonationByFoundationSteward_Steps`, `Safe_AuthInitReqIdPermanentAntiReplay`, `Reach_SelfBoundVerifierLogin` |
| `M28` | `[C2, P6, P7, P9, P30]` | `Softland/Theorems/AuthRecoveryConfinement.lean:712, 871, 1539, 1563, 1715` | `Reach_UniversalScopedRecovery` (`∀ cfg s, Reachable cfg s → ∀ v ∈ activeNodes, ∀ S_target ≠ []`), `Reach_UniversalScopedRecovery_v0`, `Safe_RecoveryScopeIsolation`, `Safe_RecoveryScopeIsolation_RejectsOutsideScope`, `Reach_LockoutAndFunctionalRepair_H2` |
| `M29` | `[P2, P4, P9, P10, P11, P12, P13]` | `Softland/Theorems/AuthRecoveryConfinement.lean:1953, 2011, 2198, 2386, 4276, 4300, 4370, 4807, 5030, 5105` | `Safe_ArtifactForbiddenMicroOps`, `Safe_ArtifactCapabilityConfinement`, `Safe_NoUnauthorizedDeclassification` (operational taint gate + 2-run relational `LowEquiv` non-interference), `Safe_NoUnauthorizedDeclassification_TaintGate`, `Safe_NoUnauthorizedDeclassification_TaintGate_Full`, `Safe_NoUnauthorizedDeclassification_NonInterference`, `Safe_NoUnauthorizedDeclassification_SelectiveNonInterference`, `Safe_NoPolicyEscalationFromWrite`, `Reach_ConfinedArtifactExecution`, `Reach_ExplicitDeclassification` |
| `M30` | `[C2, C3, P6, P8, P15, P28, P29]` | `Softland/Theorems/DelegationAndResolution.lean:317, 1086, 1319, 2197, 5118, 5318, 5381, 5705, 8062, 8323` | `evalChain_parentLink_provenance`, `Safe_DelegatedAndReactiveRequireValidEvalChain`, `Safe_AncestorDefensiveRevokeCompleteness`, `Safe_DelegationAttenuation` (arbitrary `m`-hop chains), `Safe_DelegationAttenuation_AuthAndNonce`, `Safe_TransitiveRevocation`, `Safe_DelegationForwardFromGrantEpochExcludesPreGrant`, `Safe_DelegationForwardFromGrantEpochExcludesPreGrant_NoDup`, `Safe_GrantWatermarkAndRevocationEpoch`, `Reach_MultiHopDelegationAndSelectiveRevoke` |
| `M31` | `[C1, C2, C3, P5, P9, P15, P16, P17, P18, P19]` | `Softland/Theorems/DelegationAndResolution.lean:6848, 7439, 7653, 7726, 7786` | `Safe_ResolutionTotalAndCycleBounded` (arbitrary `K`-deep cycles + fuel stabilization + genuine cycle back-edge soundness), `Safe_PinnedPrefixInvariance`, `Safe_UnoverrideRestoresUpstream`, `Reach_ConcurrentCycleCutWithDiagnostic`, `Reach_LiveVsPinnedAndUnoverride` |
| `M32` | `[C2, P9, P10, P20, P21, P22, P23]` | `Softland/Theorems/InboxTriagePromo.lean:1557, 1640, 1927, 2033, 2122` | `evalReadInbound_agent_respects_watermark`, `Safe_InboxSenderIsolation`, `Safe_NoReplySpoofing`, `Safe_PerSenderQuotaNonStarvation`, `Reach_ReadOnlyCrossNodeSubmission` |
| `M33` | `[C2, P14, P19, P20, P21, P24, P25, P28]` | `Softland/Theorems/InboxTriagePromo.lean:2256, 2458, 2587, 2605, 2635` | `Safe_Bucket1ValidVisibleWitness`, `Safe_Bucket3PointwiseIff`, `Safe_Bucket3IffUniverseObstruction` (genuine `↔` biconditional), `Safe_Bucket3RequiresUniverseObstruction`, `Reach_AllThreeBuckets` |
| `M34` | `[C2, P2, P11, P20, P21, P26, P28]` | `Softland/Theorems/InboxTriagePromo.lean:3445, 4882, 4957` | `Safe_PromotionDigestMatchAntiTOCTOU` (strengthened via `artifactDigest_injective`), `Safe_PromotionDependencyClosure` (unconditional `AclGrant`-compatible post-promotion target re-anchoring across `Steps`), `Reach_ValidPromotion` |
| `M35` | `[C1, C2, C3, P6, P8, P11, P20, P21, P27, P28, P29]` | `Softland/Theorems/ReplayExtQuiescence.lean:3074, 3119, 3231, 7664` | `Safe_ReactiveFuelStrictDecrease`, `Safe_ReactiveWellFoundedQuiescence` (`WellFounded RevAutoStep`), `Safe_PermanentWatchSingleConsumption`, `Reach_MultiHopReactiveCascade` |

---

## 4. Mapping `C1..C3`, `P1..P30`, & `E1..E3` (`02-prose-axioms.md` `rev: 3`) to Lean 4

| Axiom / Boundary Rule (Verbatim `02-prose-axioms.md` `rev: 3` Title) | Lean Model Definitions (`Softland/Model.lean`) | Lean Deductive & Falsification Verification |
|---|---|---|
| `C1` (`Append-Only Log Is Truth (Stream-Local Fold & External I/O Replay Determinism)`) | `LogId`, `CommittedEvent`, `projectStream`, `foldLocal`, `materialize`, `State` | `Safe_ReplayDeterminism`, `Safe_ReplayDeterminism_ColdInterleaving`, `Safe_UnforgedObservations`, `Falsify.H12_verified` |
| `C2` (`Spectrum + One Mutable Default (Minimal Irreducible Floor)`) | `Visibility`, `EnrollmentPolicy`, `CapMask`, `DepEdgeMode`, `OverlayCell`, `Persistence`, `GrantHistoryMode`, `InboundQuota`, `d0*` defaults, `PolicyPatch` | `Reach_InSystemExtension`, `Safe_PromotionDependencyClosure`, `Falsify.H1_verified` |
| `C3` (`Independent Layers Have No Global Synchronous Lock`) | `isCustomStream`, `ScopeLocalState.scopeEpoch`, `ExpSnapshot`, `resExpKey`, `resolve`, `foldLocal` | `Safe_ReplayDeterminism_ColdInterleaving`, `Safe_ResolutionTotalAndCycleBounded`, `Safe_PinnedPrefixInvariance`, `Falsify.H7_verified`, `Falsify.H10_verified` |
| `P1` (`Shared Ground (:base) Kept as Mutable Data`) | `v0`, `Config`, `initLocal`, `CoreOp.opStoreArtifact`, `CoreOp.opSetOverlay`, `CoreOp.opPublishChannel` | `Reach_InSystemExtension`, `Reach_InSystemExtension_H1`, `Reach_UniversalScopedRecovery_v0`, `Falsify.H1_verified`, `Falsify.H2_verified` |
| `P2` (`Open-Domain Creation & Code-as-Data Storage`) | `ArtKind`, `Artifact`, `artifactDigest`, `artifactDigest_injective`, `CoreOp.opStoreArtifact` | `artifactDigest_injective`, `Safe_ArtifactCapabilityConfinement`, `Safe_PromotionDigestMatchAntiTOCTOU`, `Falsify.H1_verified`, `Falsify.H6_verified` |
| `P3` (`Post-Genesis Extensibility Without Clojure Redeployment`) | `CoreOp.opCreateNode`, `CredRule.extClaim`, `VerifierRef`, `resolvedExtClaims` | `Reach_InSystemExtension`, `Reach_InSystemExtension_H1`, `Reach_SelfBoundVerifierLogin`, `Falsify.H1_verified` |
| `P4` (`Access Control Governing :base Stability & Layer Autonomy`) | `ScopeLocalState.admins`, `rootAuthOnScope`, `PolicyPatch`, `CoreOp.opManagePolicy` | `Safe_NoImpersonationByFoundationSteward`, `Safe_NoPolicyEscalationFromWrite`, `Safe_RecoveryScopeIsolation`, `Falsify.H2_verified`, `Falsify.H3_verified` |
| `P5` (`Closed Composable N-User Machinery Without Stale Baggage`) | `NodeId`, `NodeLocalState`, `ScopeLocalState`, `CoreOp.opCreateNode`, `CoreOp.opUnoverride` | `Reach_InSystemExtension`, `Safe_UnoverrideRestoresUpstream`, `Safe_ResolutionTotalAndCycleBounded`, `Falsify.H1_verified`, `Falsify.H7_verified` |
| `P6` (`Accountable Principal Identity, Post-Genesis Enrollment, & Zero Ghost Oracles`) | `PrincipalId`, `Label`, `SignableMsg.msgEnrollSponsor`, `verifySponsorPrinAuth`, `verifyDirectPrinAuth`, `verifyAgentAuth` | `Safe_NoImpersonationByFoundationSteward`, `Safe_UnforgedObservations`, `Falsify.H1_verified`, `Falsify.H3_verified`, `Falsify.GateG1Regressions_verified` |
| `P7` (`Strict Separation of PrincipalId, SignInWaySpec, & PrincipalAuthBinding With Verified Two-Phase Ephemeral-Key External Login`) | `CredRule`, `PrinLocalState.authBinding`, `PendingAuthChallenge`, `BoundaryLocalState.usedReqIds`, `Label.lblAuthInit`, `Label.lblAuthComplete` | `Safe_NoImpersonationByFoundationSteward`, `Safe_AuthInitReqIdPermanentAntiReplay`, `Reach_SelfBoundVerifierLogin`, `Falsify.H3_verified`, `Falsify.GateG1Regressions_verified` |
| `P8` (`Authenticated Multi-Scope Delegation Chains, MaxTriggers Accounting, Defensive Revocation Exemption, & Atomic Transitive Revocation`) | `CapMask.meet`, `Persistence` (`maxTriggers`), `LinkCore` (`parentLinkId?`), `ScopeLinkSlice`, `evalChain`, `Label.lblDelegated`, `Label.lblAgentRevoke`, `CoreOp.opRevokeDelegation` | `evalChain_parentLink_provenance`, `Safe_DelegationAttenuation`, `Safe_DelegationAttenuation_AuthAndNonce`, `Safe_TransitiveRevocation`, `Reach_MultiHopDelegationAndSelectiveRevoke`, `Falsify.H11_verified` |
| `P9` (`Separation of Log Stream (LogId), Authority/Visibility Scope (ScopeId), & Layer Resolution Context (LayerId)`) | `LogId`, `ScopeId`, `ScopeRole`, `NodeId`, `NodeLocalState`, `MatState.nodeScopes` | `Safe_ReplayDeterminism`, `Safe_RecoveryScopeIsolation`, `Safe_NoUnauthorizedDeclassification`, `Falsify.H2_verified`, `Falsify.H12_verified` |
| `P10` (`Distributive Product-Lattice Visibility, Enrollment Spectrum, & Day-1 Layer Packaging Defaults`) | `ToppedFinset`, `Visibility` (`le`, `meet`, `join`), `visAllows`, `visSubsumes`, `EnrollmentPolicy`, `d0Enroll`, `d0VisPriv`, `d0VisInb`, `mkInitialScopeState` | `Reach_InSystemExtension`, `Safe_PromotionDependencyClosure`, `Safe_InboxSenderIsolation`, `Falsify.H1_verified`, `Falsify.H5_verified` |
| `P11` (`Per-Scope Digest Visibility, Explicit Invocation Capability Handles, & Total Non-Interference Confinement`) | `lookupReadableArtifact`, `canReadDigest`, `InvCtx`, `ArtifactMicroOp`, `execArtifactMicroOp`, `Label.lblArtifactOp` | `Safe_ArtifactCapabilityConfinement`, `Safe_NoUnauthorizedDeclassification`, `Safe_NoUnauthorizedDeclassification_TaintGate_Full`, `Safe_NoUnauthorizedDeclassification_NonInterference`, `Safe_NoPolicyEscalationFromWrite`, `Falsify.H4_verified` |
| `P12` (`Default Pure Confined Tool Invocation`) | `CapMask.bot`, `CapMask.d0Pure`, `CapMask.d0Local`, `CoreOp.opBeginInvoke` | `Reach_ConfinedArtifactExecution`, `Safe_ArtifactCapabilityConfinement`, `Falsify.H4_verified` |
| `P13` (`Pure In-Land Transforms vs. Floor-Gated External-World I/O Seam`) | `PureOp`, `Expr`, `evalExpr`, `BoundarySeal`, `BoundaryEvent`, `ScopeBoundaryReq`, `ScopeLocalState.boundaryObs`, `evalReadBoundaryObs`, `CoreOp.opRequestExternalIO` | `Safe_UnforgedObservations`, `Safe_ArtifactForbiddenMicroOps`, `Reach_AttestedObservationFold`, `Falsify.H12_verified` |
| `P14` (`Read-Only Deployed Floor Primitive Manifest`) | `Config.uDep`, `uBoot`, `uPure`, `SelfKnowledgeReport.deployedPrims`, `evalSelfKnowledge` | `Safe_Bucket3IffUniverseObstruction`, `Reach_AllThreeBuckets`, `Falsify.H9_verified` |
| `P15` (`Arbitrary K-Deep Dependency Graph & Lock-Free, Scope-Gated, Cycle-Safe Read Resolution`) | `CoreOp.opSetDeps`, `checkScopeRead`, `resExpKey`, `resolve`, `CycleDiag` | `Safe_ResolutionTotalAndCycleBounded`, `Reach_ConcurrentCycleCutWithDiagnostic`, `Falsify.H10_verified`, `Falsify.GateG1Regressions_verified` |
| `P16` (`Non-Conflated DepEdgeMode Spectrum (PinSnap, PinKeyDigest, Track), Explicit Channel Cursors, & Qualified Pin Invariance`) | `DepEdgeMode` (`pinSnap`, `pinKeyDigest`, `track`), `d0DepEdgeMode`, `ChannelId`, `ch0`, `CoreOp.opPublishChannel`, `resolveAtCursor` | `Safe_PinnedPrefixInvariance`, `Reach_LiveVsPinnedAndUnoverride`, `Falsify.H7_verified` |
| `P17` (`Three-State Scope Overlay (LocalValue, Suppress, Inherit) & Clean Un-Override`) | `OverlayCell` (`localValue`, `suppress`, `inherit`), `CoreOp.opSetOverlay`, `CoreOp.opUnoverride` | `Safe_UnoverrideRestoresUpstream`, `Reach_LiveVsPinnedAndUnoverride`, `Falsify.H7_verified` |
| `P18` (`Default Inherit Fall-Through on Scope Overlays`) | `d0OverlayCell` (`OverlayCell.inherit`), `resExpKey` | `Safe_UnoverrideRestoresUpstream`, `Reach_LiveVsPinnedAndUnoverride`, `Falsify.H7_verified` |
| `P19` (`Layer Self-Knowledge & Clarity of Answerability`) | `collectDepCycleDiags`, `SelfKnowledgeReport`, `evalSelfKnowledge` | `Safe_ResolutionTotalAndCycleBounded`, `Safe_Bucket3IffUniverseObstruction`, `Falsify.H9_verified`, `Falsify.H10_verified`, `Falsify.GateG1Regressions_verified` |
| `P20` (`Bidirectional Cross-Layer RFC, Ask, Upward Reply, & "Watch This State" Flow`) | `InboundRecord`, `TriageEntry`, `CoreOp.opSubmitInbound`, `CoreOp.opClarifyInbound`, `CoreOp.opTriageInbound`, `CoreOp.opSubscribeWatch` | `Safe_InboxSenderIsolation`, `Safe_NoReplySpoofing`, `Reach_ReadOnlyCrossNodeSubmission`, `Reach_AllThreeBuckets`, `Falsify.H5_verified`, `Falsify.H9_verified` |
| `P21` (`Uniform Multi-Hop Protocol Composition & Dependency-Gated, Forwarder-Readable Ask Forwarding`) | `CoreOp.opForwardInbound` (`!revokedOnUp` + `checkScopeRead`), `InboundRecord.forwarders`, `evalReadInbound` | `Safe_InboxSenderIsolation`, `Safe_NoReplySpoofing`, `Reach_AllThreeBuckets`, `Falsify.H9_verified`, `Falsify.GateG1Regressions_verified` |
| `P22` (`Non-Spoofable, Submitter-Isolated, Admission-Quota-Bounded Inbound Asks Across Read-Only Boundaries`) | `CapMask.emitAskCaps` (evaluated strictly on `nstTgt.inbScope`), `principalReaderAskCaps`, `openInboundCount`, `payloadSize`, `ArtifactMicroOp.mopEmitAsk`, `evalReadInbound` | `Safe_InboxSenderIsolation`, `Safe_PerSenderQuotaNonStarvation`, `Reach_ReadOnlyCrossNodeSubmission`, `Falsify.H5_verified`, `Falsify.GateG1Regressions_verified` |
| `P23` (`Default Inbound Ask Eligibility & Per-Principal Anti-Spam Quotas`) | `InboundQuota`, `d0InboundQuota`, `d0VisInb`, `ScopeLocalState.allowReaderAsks`, `ScopeLocalState.readerAskMaxVis` | `Safe_PerSenderQuotaNonStarvation`, `Reach_ReadOnlyCrossNodeSubmission`, `Falsify.H5_verified` |
| `P24` (`Three-Bucket Triage Connecting User Layer, System/Steward Layer, & Outside Softland Repo`) | `TriClass` (`cat1`, `cat2`, `cat3`), `TagId`, `tagMissingArtifact`, `tagMissingGrant`, `TriageEntry`, `CoreOp.opTriageInbound` | `Safe_Bucket1ValidVisibleWitness`, `Safe_Bucket3IffUniverseObstruction`, `Reach_AllThreeBuckets`, `Falsify.H9_verified` |
| `P25` (`Floor-Verified Triage Witnesses, Submitter-Readable Watch Pointers, & Unfakeable Bucket-3 Obstruction`) | `checkCat1Pointers`, `CoreOp.opTriageInbound` (`cat1` witness visibility & `cat3` `cfg.uDep` obstruction check) | `Safe_Bucket1ValidVisibleWitness`, `Safe_Bucket3PointwiseIff`, `Safe_Bucket3IffUniverseObstruction`, `Safe_Bucket3RequiresUniverseObstruction`, `Falsify.H9_verified` |
| `P26` (`Digest-Pinned, CanReadDigest-Gated, & Target-Re-Anchored Dependency-Closed Promotion`) | `PromoProposal`, `transClosure`, `CoreOp.opProposePromotion`, `CoreOp.opRecordPromoCheck`, `CoreOp.opApprovePromotion`, `CoreOp.opCommitPromotion` | `artifactDigest_injective`, `Safe_PromotionDigestMatchAntiTOCTOU`, `Safe_PromotionDependencyClosure`, `Reach_ValidPromotion`, `Falsify.H6_verified` |
| `P27` (`Unified Non-Self-Mintable Nat Fuel, Post-Genesis Watch Subscriptions, Manual-Only Hop Clamping, & Taint-Safe Quiescence`) | `AgentLocalState.agentFuel`, `InvCtx.frameFuel`, `eFuel`, `WatchId`, `ScopeLocalState.consumedWatchIds`, `HopOrigin`, `emitWatchEventsForWrite`, `checkReactiveTaintFor`, `CoreOp.opAllocateFuel`, `CoreOp.opSplitFuelToSubAgent`, `Label.lblReactive` | `Safe_ReactiveFuelStrictDecrease`, `Safe_ReactiveWellFoundedQuiescence`, `Safe_PermanentWatchSingleConsumption`, `Reach_MultiHopReactiveCascade`, `Falsify.H8_verified`, `Falsify.GateG1Regressions_verified` |
| `P28` (`Parameterized Automation, Delegation Persistence, Backlog Sub-Tag, & Promotion Quorum Spectrums`) | `Bound`, `Persistence`, `ScopeLocalState.cascadeSteps`, `ScopeLocalState.watchQuota`, `ScopeLocalState.quorum`, `ScopeLocalState.requiredChecks`, `PolicyPatch` | `Safe_DelegationAttenuation`, `Safe_ReactiveWellFoundedQuiescence`, `Safe_PromotionDigestMatchAntiTOCTOU`, `Falsify.H6_verified`, `Falsify.H8_verified`, `Falsify.H11_verified` |
| `P29` (`Stream-Local Scope Visibility & Grant Watermarks (GrantHistoryMode) & Target-Authoritative Revocation-Epoch Isolation`) | `GrantHistoryMode`, `d0GrantHistory`, `AclGrant`, `grantWatermark`, `ScopeLinkSlice`, `sliceWatermark`, `ScopeLocalState.revEpoch`, `checkRootScopeReadWatermark`, `checkScopeRead` | `Safe_GrantWatermarkAndRevocationEpoch`, `Safe_DelegationForwardFromGrantEpochExcludesPreGrant`, `Safe_DelegationForwardFromGrantEpochExcludesPreGrant_NoDup`, `evalReadInbound_agent_respects_watermark`, `Safe_TransitiveRevocation`, `Falsify.H8_verified`, `Falsify.H11_verified`, `Falsify.GateG1Regressions_verified` |
| `P30` (`Replay-Safe Non-Brickable Scoped Layer & :base Functional Recovery (∀ reachable w, ∃ recovery trace)`) | `AnchorPossessionSig`, `verifyAnchorPossession`, `PrinProof.scopeRecSig`, `PrinProof.prinRecSig`, `CoreOp.opRecoverNode`, `CoreOp.opRotateRecoveryAnchors`, `CoreOp.opRecoverPrincipal` | `Reach_UniversalScopedRecovery`, `Reach_UniversalScopedRecovery_v0`, `Safe_RecoveryScopeIsolation`, `Safe_RecoveryScopeIsolation_RejectsOutsideScope`, `Reach_LockoutAndFunctionalRepair_H2`, `Falsify.H2_verified` |
| `E1` (`Open-World Human Prose Intent -> Formal Requirement Signature R_ask`) | `InboundRecord.reqPrims` (`List PrimId`), `InboundRecord.payload`, `CoreOp.opSubmitInbound`, `CoreOp.opClarifyInbound` | `Safe_Bucket3IffUniverseObstruction`, `Reach_AllThreeBuckets`, `Falsify.H9_verified` |
| `E2` (`Pre-Attestation External Physical Truth & Cryptographic Key Custody`) | `PubKey`, `PrivKey`, `Sig`, `BoundarySeal`, `verifySig`, `verifyBoundarySeal`, `Config.kBnd`, `Config.extClaimKey` | `Safe_UnforgedObservations`, `Safe_NoImpersonationByFoundationSteward`, `Reach_SelfBoundVerifierLogin`, `Falsify.H3_verified`, `Falsify.H12_verified` |
| `E3` (`Domain Utility of Pure Outputs & Out-of-Scope Spatial UI Ergonomics`) | `Value`, `PureOp`, `Expr`, `evalExpr`, `Artifact.payload` | `Safe_ArtifactCapabilityConfinement`, `Safe_NoUnauthorizedDeclassification`, `Reach_ConfinedArtifactExecution`, `Falsify.H4_verified` |

---

## 5. Mapping `H1..H12` Hostile & Positive Stories (`Softland/Falsify.lean` & `Softland/Theorems/*.lean`)

| Story | Description | Gear 4A Executable & `by decide` Theorem (`Softland/Falsify.lean`) | Paired Gear 4B Unbounded Deductive Theorem(s) |
|---|---|---|---|
| `H1` | Bootstrap & post-genesis in-system extensibility (`v0` stewardship, custom verifier/schema/operator, fresh `pU` login, `vU` creation, artifact execution) | `runH1` (`L160`), `checkH1` (`L237`), `H1_verified` (`L242`) | `Reach_InSystemExtension`, `Reach_InSystemExtension_H1` |
| `H2` | Total steward lockout, scoped recovery repair of `v0`, cross-node isolation, stale-epoch replay rejection | `checkH2` (`L247`), `H2_verified` (`L326`) | `Reach_UniversalScopedRecovery`, `Safe_RecoveryScopeIsolation`, `Reach_LockoutAndFunctionalRepair_H2` |
| `H3` | Foundation steward anti-impersonation, tampered verifier rejection, 2-phase attested login, bogus challenge reclamation | `checkH3` (`L331`), `H3_verified` (`L404`) | `Safe_NoImpersonationByFoundationSteward`, `Safe_AuthInitReqIdPermanentAntiReplay`, `Reach_SelfBoundVerifierLogin` |
| `H4` | Confused-deputy artifact confinement, forbidden micro-ops, taint gate, 2-secret relational non-interference, explicit declassification | `runH4WithSecret` (`L409`), `checkH4` (`L468`), `H4_verified` (`L477`) | `Safe_ArtifactCapabilityConfinement`, `Safe_NoUnauthorizedDeclassification`, `Safe_NoUnauthorizedDeclassification_TaintGate_Full`, `Safe_NoPolicyEscalationFromWrite`, `Reach_ConfinedArtifactExecution`, `Reach_ExplicitDeclassification` |
| `H5` | Read-only cross-node inbound submission, sender isolation, reply anti-spoofing, per-sender quota non-starvation | `checkH5` (`L482`), `H5_verified` (`L526`) | `Safe_InboxSenderIsolation`, `Safe_NoReplySpoofing`, `Safe_PerSenderQuotaNonStarvation`, `Reach_ReadOnlyCrossNodeSubmission` |
| `H6` | Anti-TOCTOU digest-bound promotion, hidden private dependency refusal, visibility-closed re-anchored promotion | `checkH6` (`L531`), `H6_verified` (`L630`) | `artifactDigest_injective`, `Safe_PromotionDigestMatchAntiTOCTOU`, `Safe_PromotionDependencyClosure`, `Reach_ValidPromotion` |
| `H7` | `PinSnap` vs live `Track` channel invariance, local overlay shadowing, `OpUnoverride` sibling-preserving restoration | `checkH7` (`L635`), `H7_verified` (`L701`) | `Safe_PinnedPrefixInvariance`, `Safe_UnoverrideRestoresUpstream`, `Reach_LiveVsPinnedAndUnoverride` |
| `H8` | Cyclic mutual-watch quiescence, strict `eFuel` decrease, sub-agent fuel conservation, `forwardFromGrantEpoch` watermark enforcement | `checkH8` (`L706`), `H8_verified` (`L838`) | `Safe_ReactiveFuelStrictDecrease`, `Safe_ReactiveWellFoundedQuiescence`, `Safe_PermanentWatchSingleConsumption`, `Reach_MultiHopReactiveCascade`, `Safe_GrantWatermarkAndRevocationEpoch`, `Safe_DelegationForwardFromGrantEpochExcludesPreGrant` |
| `H9` | Provenance-preserving forwarding, Bucket-1 visible witness check, unfakeable Bucket-3 `u ∉ uDep` biconditional | `checkH9` (`L843`), `H9_verified` (`L933`) | `Safe_NoReplySpoofing`, `Safe_Bucket1ValidVisibleWitness`, `Safe_Bucket3IffUniverseObstruction`, `Reach_AllThreeBuckets` |
| `H10` | Concurrent A↔B mutual-dependency cycle formation, total cycle-cut resolution with `CycleDiag.backEdge`, readable start-scope gate | `checkH10` (`L938`), `H10_verified` (`L997`) | `Safe_ResolutionTotalAndCycleBounded`, `Reach_ConcurrentCycleCutWithDiagnostic` |
| `H11` | Multi-hop attenuated delegation (`pA → pB → agX`), `maxTriggers` exhaustion, scope-local & transitive revocation | `checkH11` (`L1002`), `H11_verified` (`L1081`) | `evalChain_parentLink_provenance`, `Safe_DelegationAttenuation`, `Safe_TransitiveRevocation`, `Reach_MultiHopDelegationAndSelectiveRevoke` |
| `H12` | Unforged boundary-sealed external I/O, duplicate/forged observation refusal, stream-local `foldLocal` cold-replay equivalence | `checkH12` (`L1086`), `H12_verified` (`L1141`), `AllHostileStories_verified` (`L1163`), `GateG1Regressions_verified` (`L1329`) | `Safe_ReplayDeterminism`, `Safe_UnforgedObservations`, `Reach_AttestedObservationFold` |

---

## 6. Verbatim `lake build`, `#eval`, & `#print axioms` Verification Output

Command executed inside `/mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/04-lean/`:
```bash
lake build
```
Exit code: **`0`** (`20/20` jobs succeeded, **`0` warnings**, **`0` errors**).

Verbatim `#eval` and `#print axioms` output emitted by the Lean 4 `v4.36.0` kernel during `lake build`:
```text
info: Softland/Falsify.lean:1331:0: [("H1_BootstrapExtensibility", true),
 ("H2_LockoutAndScopedRecovery", true),
 ("H3_AntiImpersonationAnd2PhaseAuth", true),
 ("H4_ConfusedDeputyNonInterference", true),
 ("H5_InboxConfidentialityAndQuotas", true),
 ("H6_AntiTOCTOUAndReAnchoredPromotion", true),
 ("H7_PinSnapChannelsAndUnoverride", true),
 ("H8_ReactiveQuiescenceAndWatermarks", true),
 ("H9_ForwardingAndUnfakeableBucket3", true),
 ("H10_ConcurrentCycleCutAndStartGate", true),
 ("H11_MaxTriggersAndDefensiveRevoke", true),
 ("H12_UnforgedIOAndStreamLocalReplay", true)]
info: Softland/Theorems.lean:17:0: 'Softland.artifactDigest_injective' depends on axioms: [propext]
info: Softland/Theorems.lean:20:0: 'Softland.Safe_ReplayDeterminism' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:21:0: 'Softland.Safe_ReplayDeterminism_Reachable' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:22:0: 'Softland.Safe_ReplayDeterminism_ColdInterleaving' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:23:0: 'Softland.Safe_UnforgedObservations' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:24:0: 'Softland.Reach_AttestedObservationFold' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:27:0: 'Softland.Reach_InSystemExtension' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:28:0: 'Softland.Reach_InSystemExtension_H1' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:31:0: 'Softland.Safe_NoImpersonationByFoundationSteward' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:32:0: 'Softland.Safe_NoImpersonationByFoundationSteward_Steps' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:33:0: 'Softland.Safe_AuthInitReqIdPermanentAntiReplay' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:34:0: 'Softland.Reach_SelfBoundVerifierLogin' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:37:0: 'Softland.Reach_UniversalScopedRecovery' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:38:0: 'Softland.Reach_UniversalScopedRecovery_v0' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:39:0: 'Softland.Safe_RecoveryScopeIsolation' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:40:0: 'Softland.Safe_RecoveryScopeIsolation_RejectsOutsideScope' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:41:0: 'Softland.Reach_LockoutAndFunctionalRepair_H2' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:44:0: 'Softland.Safe_ArtifactForbiddenMicroOps' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:45:0: 'Softland.Safe_ArtifactCapabilityConfinement' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:46:0: 'Softland.Safe_NoUnauthorizedDeclassification' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:47:0: 'Softland.Safe_NoUnauthorizedDeclassification_TaintGate' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:48:0: 'Softland.Safe_NoUnauthorizedDeclassification_TaintGate_Full' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:49:0: 'Softland.Safe_NoUnauthorizedDeclassification_NonInterference' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
info: Softland/Theorems.lean:50:0: 'Softland.Safe_NoUnauthorizedDeclassification_SelectiveNonInterference' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
info: Softland/Theorems.lean:51:0: 'Softland.Safe_NoPolicyEscalationFromWrite' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:52:0: 'Softland.Reach_ConfinedArtifactExecution' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:53:0: 'Softland.Reach_ExplicitDeclassification' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:56:0: 'Softland.evalChain_parentLink_provenance' depends on axioms: [propext]
info: Softland/Theorems.lean:57:0: 'Softland.Safe_DelegatedAndReactiveRequireValidEvalChain' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:58:0: 'Softland.Safe_AncestorDefensiveRevokeCompleteness' depends on axioms: [propext, Quot.sound]
info: Softland/Theorems.lean:59:0: 'Softland.Safe_DelegationAttenuation' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:60:0: 'Softland.Safe_DelegationAttenuation_AuthAndNonce' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:61:0: 'Softland.Safe_TransitiveRevocation' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:62:0: 'Softland.Safe_GrantWatermarkAndRevocationEpoch' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:63:0: 'Softland.Safe_DelegationForwardFromGrantEpochExcludesPreGrant' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
info: Softland/Theorems.lean:64:0: 'Softland.Safe_DelegationForwardFromGrantEpochExcludesPreGrant_NoDup' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
info: Softland/Theorems.lean:65:0: 'Softland.Reach_MultiHopDelegationAndSelectiveRevoke' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:68:0: 'Softland.Safe_ResolutionTotalAndCycleBounded' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:69:0: 'Softland.Safe_PinnedPrefixInvariance' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:70:0: 'Softland.Safe_UnoverrideRestoresUpstream' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:71:0: 'Softland.Reach_ConcurrentCycleCutWithDiagnostic' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:72:0: 'Softland.Reach_LiveVsPinnedAndUnoverride' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:75:0: 'Softland.evalReadInbound_agent_respects_watermark' depends on axioms: [propext]
info: Softland/Theorems.lean:76:0: 'Softland.Safe_InboxSenderIsolation' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:77:0: 'Softland.Safe_NoReplySpoofing' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:78:0: 'Softland.Safe_PerSenderQuotaNonStarvation' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:79:0: 'Softland.Reach_ReadOnlyCrossNodeSubmission' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:82:0: 'Softland.Safe_Bucket1ValidVisibleWitness' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:83:0: 'Softland.Safe_Bucket3PointwiseIff' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:84:0: 'Softland.Safe_Bucket3IffUniverseObstruction' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:85:0: 'Softland.Safe_Bucket3RequiresUniverseObstruction' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:86:0: 'Softland.Reach_AllThreeBuckets' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:89:0: 'Softland.Safe_PromotionDigestMatchAntiTOCTOU' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:90:0: 'Softland.Safe_PromotionDependencyClosure' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:91:0: 'Softland.Reach_ValidPromotion' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:94:0: 'Softland.Safe_ReactiveFuelStrictDecrease' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:95:0: 'Softland.Safe_ReactiveWellFoundedQuiescence' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:96:0: 'Softland.Safe_PermanentWatchSingleConsumption' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland/Theorems.lean:97:0: 'Softland.Reach_MultiHopReactiveCascade' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland.lean:6:0: 'Softland.Falsify.AllHostileStories_verified' depends on axioms: [propext, Classical.choice, Quot.sound]
info: Softland.lean:7:0: 'Softland.Falsify.GateG1Regressions_verified' depends on axioms: [propext, Classical.choice, Quot.sound]
Build completed successfully (20 jobs).
```
