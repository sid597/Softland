rev: 3
depends_on_rev: 5

# 04 — Clean-Room Lean 4 Formal Verification Manifest

This manifest indexes the machine-checked pure Lean 4 verification suite for Softland's clean-room mathematical specification (`03-math-problem.md` `rev: 5`, `02-prose-axioms.md` `rev: 5`), incorporating all Wave 2D Gate G1 Round-1 (`#30`, 14 exploits + 10 theorem hardenings) AND Round-2 (`#41`, 5 additional exploits + O7/O10/O13 theorem strengthenings) remediations (`19/19` kernel exploits closed).

- **Upstream Specification:** `03-math-problem.md` (`rev: 5`, `depends_on_rev: 5`) / `02-prose-axioms.md` (`rev: 5`, `depends_on_rev: 1`)
- **Build Result:** `lake build` exits `0` (`25/25` jobs, `0` errors, `0` warnings)
- **Proof Integrity:** Pure Lean 4 (`leanprover/lean4:v4.36.0`, Lake `5.0.0`, zero Mathlib); `0` incomplete proofs, `0` custom axioms, `0` compiler-trust tactics (`ofReduceBool` / `trustCompiler`), `0` `partial`/`unsafe`/`opaque` definitions. All **41/41** top-level audited theorems depend strictly on Lean's standard logical kernel axioms `[propext, Classical.choice, Quot.sound]`.
- **Two-Gear Alignment:** Gear 4A (`Softland/Falsify.lean`, `22/22` executable scenarios verified via kernel `rfl`) and Gear 4B (`TheoremsCore.lean`, `TheoremsProtocol.lean`, `TheoremsAgents.lean`, `AllTheorems.lean`) execute and prove over the **exact same** computable transition function `execStep` and inductive relation `step W a W' := execStep W a = some W'`.

---

## 1. Toolchain & Project Configuration

| Property | Value |
|---|---|
| Lean Toolchain (`lean-toolchain`) | `leanprover/lean4:v4.36.0` |
| `lean --version` | `Lean (version 4.36.0, x86_64-unknown-linux-gnu, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, Release)` |
| `lake --version` | `Lake version 5.0.0-src+611c117 (Lean version 4.36.0)` |
| Dependencies | Zero external packages / zero Mathlib (Lean 4 core only) |
| Strict `lakefile.toml` Options | `autoImplicit = false`, `relaxedAutoImplicit = false`, `defaultTargets = ["Smoke", "Softland"]` |
| Build Command | `PATH="/home/linuxbrew/.linuxbrew/bin:$HOME/.elan/bin:$PATH" lake build` |
| Axiom Audit Command | `PATH="/home/linuxbrew/.linuxbrew/bin:$HOME/.elan/bin:$PATH" lake env lean Softland/AllTheorems.lean` |

---

## 2. Module Inventory (`19,327` Lines of Pure Lean 4)

| File | Lines | `M1–M15` Role | Description |
|---|---:|---|---|
| `Softland/Types.lean` | 842 | `M1, M2, M4, M6, M8, M9, M10, M11, M13` | Disjoint principal kinds & container handles, immutable `FloorConfig`, `AuthKey` & adversary `possesses`, 11 uniform mutable policy spectrum types (incl. multi-stream `GrantCut`/`ResolvedGrantCut`), `ApprovalKey` binding exact `(Sym × RevId)` bundles, channel-bound `FloorObstruction`, adversarial `Op`/`Prog` AST, 7-dimension `CapHandle`, 3-boundary `TriageBoundary`, `Delegation`, `World`, and `Act` (`ExtAct \| AutoAct \| DeliverAct`). |
| `Softland/Fold.lean` | 1,078 | `M3, M5, M6, M7, M9, M10` | Append-only `Logs` & `LogPrefix`, pure deterministic `fold : FloorConfig → Logs → MatState`, filtered prefix fold (`foldStreamPrefix`), unified per-stream `canReadFact` / `canReadRev` / `canReadAsk` (with non-ambient agent `Cap.readData` gates + `chainRawHasCap` preserving `committedPub` reads across `UpdatePolicy` narrowing), `isAdmittedPrincipal`, `openAskCount` charging `ask.prov.root`, multi-scope `validChain`, visited-guarded `resolveView` & single-path jointly-readable `resolveViewJoint` / `canReadPtrJoint`, `exportInventory`, `evalQuery`, `transDeps`, `canReadBundle`, `depsClosedForTarget`, channel-bound `validEscalation`, and jointly-readable `validTriageBoundary`. |
| `Softland/Exec.lean` | 322 | `M8, M10` | Non-ambient capability-scoped `execProg` with per-register scope taint propagation, explicit `Declassify` checks, `visLeq` enforcement, Floor `payloadBytes` sizing, external seam `callExternal`, unconditional refusal of `Op.forgeExtObs`, plus `isAnchorClosedForTarget`, `depsClosedForTarget` (re-anchoring promotion closure), and `revsClosedWithoutReanchor` (strict closure for non-re-anchoring `publishRev` / `setLocalBind`). |
| `Softland/Step.lean` | 1,735 | `M5, M9, M10, M11, M12, M13` | Genesis constructor `genesis`, Floor well-formedness `FloorWF`, unified computable `execStep : World → Act → Option World` (closing all 19 Round-1 + Round-2 Gate G1 exploits across both `ExtAct` and `AutoStep`, incl. multi-scope group `.forwardOnly` & live intra-tool `l.writeLogs` `resolveGrantCut`, `revsClosedWithoutReanchor` on `publishRev`/`setLocalBind`, post-effect `fold W.F l'` / `fold W.F l2` `buildReactEnvs`, and unified `canVouchBySession`), `step`, `Reachable`, fuel potential `phi` & lexicographic potential `psi`, and core fuel-descent lemmas. |
| `Softland/Falsify.lean` | 1,271 | Gear 4A (`H1–H12, O14, M15.1–9`) | Executable trace harness & `22/22` kernel `rfl` certificates covering all 12 hostile stories (`H1–H12`), 11-spectrum coexistence (`O14`), and all 9 minimal-Floor ablation counterexamples (`M15.1–M15.9`). |
| `Softland/TheoremsCore.lean` | 6,268 | Gear 4B (`O1–O5`) | Inductive `CoreInv` preservation + unbounded deductive `Safe_*` and paired `Reach_*` proofs for **O1–O5**, including full non-steward root-mutation denials (`O2`), `passesAdminLogin` non-bypassability & universal arbitrary-scope non-lockout (`Reach_UniversalScopeNonLockout` + `Reach_UniversalNonLockout`, `O3`), unconditional jointly-readable `.viewSymPtr` triage & `replyAndTriage` non-interference (`O4`), and arbitrary-`Prog` 7-dim confinement, taint NI, out-of-slice NI, & intra-step `freshIds` uniqueness (`O5`). |
| `Softland/TheoremsProtocol.lean` | 4,933 | Gear 4B (`O6–O11`) | Unbounded deductive `Safe_*` and paired `Reach_*` proofs for **O6–O11**: cross-sender non-starvation `openAskCount` + cumulative `clarifyAsk` `M_pay` + vouch/enrollment admission (`O6`), post-state `UpdatePolicy` preservation for BOTH humans AND delegated agents + one-shot exact-bundle promotion + `revsClosedWithoutReanchor_sound` on direct `publishRev`/`setLocalBind` (`O7`), pinned stability + post-`Unoverride` fall-through restoration (`O8`), real `step`-linked `StepForwardTrace` + constructive arbitrary-$K$ `Reachable` chain + cycle cutting (`O9`), multi-scope live-`wls` per-stream `GrantCut` + non-ambient agent read + async skew (`O10`), and jointly-readable `.viewSymPtr` NI + channel-bound `FloorObstruction` escalation (`O11`). |
| `Softland/TheoremsAgents.lean` | 2,671 | Gear 4B (`O12–O14`, `M15.1–M15.9`) | Unbounded deductive `Safe_*` and paired `Reach_*` proofs for **O12–O14** (constructive arbitrary-$D$ `Reachable` delegation chains, post-state ancestor usage increment across `fold`, post-state transitive revocation cutoff for both human and agent revocations, universal 45-constructor `ExtAct` & `AutoStep` **post-state `fold W'.F W'.logs`** per-scope fuel bounds, well-founded `<_lex` quiescence, uniform spectrum completeness) plus all 9 executable relaxed-transition `Break_M15_1 .. Break_M15_9` ablation theorems. |
| `Softland/AllTheorems.lean` | 99 | Suite Audit (`O14` + `#print axioms`) | Integrates `Falsify`, `TheoremsCore`, `TheoremsProtocol`, and `TheoremsAgents`, proves `Safe_O14_PolicyUpdatesPreserveFullSafety`, and executes `#print axioms` on all 41 top-level theorems. |
| `Softland.lean` | 9 | Library Root | Root module importing the full `Softland.*` suite. |
| `Smoke.lean` / `Softland/Smoke.lean` | 99 | Phase 0 Scaffold | Pre-existing minimal toolchain smoke tests (preserved untouched). |

---

## 3. Gate G1 (`#30`) Remediation Summary (`rev: 1` -> `rev: 2`)

### 3.1 All 14 Machine-Checked Kernel Exploits Closed (`Exploit_1 .. Exploit_14`)

| Exploit | Vulnerability in `rev: 1` | Kernel Remediation in `rev: 2` |
|---|---|---|
| **Exploit 1** | Dual-walk `.viewSymPtr` existence-probing side channel across disjoint private branches in `validTriageBoundary`. | Added single jointly-readable traversal `resolveViewJoint` / `canReadPtrJoint` (`Fold.lean`) enforcing shared readability at every view/edge/rev hop; proved unconditional NI in `O4` & `O11`. |
| **Exploit 2** | `forwardAsk` charged `orig.requester`'s quota instead of forwarder's, enabling cross-sender quota starvation. | `openAskCount` (`Fold.lean`) charges `ask.prov.root = .human sender`; `forwardAsk` (`Step.lean`, human + agent) requires `cSrc ≠ cDst`, `orig.status = .openAsk`, authorized forwarder, and forwarder's own quota on `cDst`; proved post-state non-starvation in `O6`. |
| **Exploit 3** | `forwardAsk` allowed promoting `.bilateral` asks to `.pub` broadcast. | Enforced `visLeq vis orig.vis` in both `ExtAct.forwardAsk` and `AgentAction.forwardAsk` (`Step.lean`); proved transitive `visLeq` in `O6` & `O9`. |
| **Exploit 4** | `clarifyAsk` only bounded `extraPayload`, allowing unbounded cumulative payload growth past `F.M_pay`. | Both human and agent `clarifyAsk` enforce cumulative `payloadBytes (.pair ask.payload extraPayload) ≤ W.F.M_pay` (`Step.lean`); proved in `O6`. |
| **Exploit 5** | Sybil vouch chain by unvouched principals & `.stewardApproved` bypassed by peer vouches. | Added `isAdmittedPrincipal` (`Fold.lean`, `.stewardApproved` ignores peer vouches) and `canVouchBySession` (`Step.lean`, only root stewards passing `passesAdminLogin` or admitted principals may vouch, with `p ≠ target`); proved in `O6`. |
| **Exploit 6** | `adminLoginMethods` bypassed via `invokeTool` (`managePolicy`) or `grantDelegation` (`isAdminCap`). | Added `isAdminCap`, `sessionCanExerciseCaps`, `capHandlePassesAdminLogin`, `canRevokeDelegationHumanSession` (`Step.lean`) enforced uniformly in `grantDelegation`, `invokeTool`, `revokeDelegation`; proved universally & concretely in `O3` (`Safe_RecoveryAnchorImmutability_And_Isolation` clause `(f)` & `Reach_LockoutThenRecover`). |
| **Exploit 7** | `commitPromotion` could hijack symbol bindings (`bundleRevs` ignored `Sym`) or replay already-committed proposals. | `ApprovalKey`, `approvePromotion`, `recordCheckPass`, and `commitPromotion` bind exact `bundle : List (Sym × RevId)` (`Types.lean`, `Step.lean`); added `ChanEvent.commitPromotion` + `MatState.committedProposals` enforcing one-shot `!(memB (c, propId) m.committedProposals)` and `prop.bundle = bundle`; proved in `O7`. |
| **Exploit 8** | Direct `publishRev` / `setLocalBind (.override r)` bypassed non-trivial `PromoGov` and `depsClosedForTarget`. | Added `isDirectCommitGov`, `isNonPrivateVis`, `localBindAllowed` (`Step.lean`); `publishRev` & `setLocalBind` enforce direct-commit `PromoGov`, `canReadBundle`, and `depsClosedForTarget` on non-private scopes; proved in `O7`. |
| **Exploit 9 & 14** | Per-scope `fuelBudget` (including `B = 0`) bypassed via `AutoStep` (`checkScopeBudgetPos = false`) or multi-target `invokeTool` (`maxTargetBudget`). | Dropped `checkScopeBudgetPos`; `buildReactEnvs` (`Step.lean`) tracks `usedByScp` and unconditionally enforces `(assocLookup usedByScp scp).getD 0 + f ≤ scopeFuelBudget m scp` alongside `used + f ≤ budgetCap` on BOTH `ExtAct` and `AutoStep`; proved in `O13`. |
| **Exploit 10** | `registerWatch` allowed registering watches on unreadable targets or hijacking another principal's delegated agent. | Added `watchTargetAllowed` and `watchModeAllowed` (`Step.lean`) enforcing target read/steward right and ancestor delegation ownership on `.autoReact`; proved in `O12`. |
| **Exploit 11** | Scalar `GrantCut` leaked pre-grant history on secondary streams in multi-stream scopes. | Replaced scalar `GrantCut` with `inductive GrantCut | fullHistory | forwardOnly | perStream ...` + `ResolvedGrantCut` + `resolveGrantCut` (`Types.lean`, `Fold.lean`, `Step.lean`) snapshotting every stream in `scp`; proved in `O10`. |
| **Exploit 12** | `applyStagedEffectsGo` allowed duplicate `freshIds` intra-step to overwrite earlier ask/delegation IDs. | Added `usedIds : List Nat` tracking in `applyStagedEffectsGo` (`Step.lean`) rejecting intra-step duplicate `idNat`; proved `applyStagedEffectsGo_consumed_nodup` in `O5`. |
| **Exploit 13** | Valid `FloorObstruction` bound to `(askId, req)` could be replayed across a different channel `c'`. | Added `boundChan : ChanId` to `FloorObstruction` (`Types.lean`) and enforced `o.boundChan = chan` in `validEscalation` (`Fold.lean`); proved in `O11`. |
| **Minor §3.10** | Agent reads on `committedPub` revs / `.pub` asks bypassed `Cap.readData ∈ lookupScopeCaps effR _`. | Added explicit `Cap.readData` check in `canReadRev` and `canReadAsk` (`Fold.lean`) for `.agt` actors; proved in `O10`. |

### 3.2 All 10 Theorem-Hardening Items (`#30` §3 #1–#10)
1. **O4 unconditional triage NI:** Removed vacuous `canReadScopeHuman m₁ ask.requester scp_i = false`; proved unconditional `indist_resolveViewJoint`, `indist_canReadPtrJoint`, `indist_validTriageBoundary`, and `replyAndTriage` step-outcome NI (`TheoremsCore.lean`).
2. **O9 real `StepForwardTrace`:** Replaced tautological `ForwardChain` with `step`-linked `StepForwardTrace` (`extHop`/`autoHop`) proving `Reachable W0 WK`, root provenance/req/payload preservation, and transitive `visLeq` (`TheoremsProtocol.lean`).
3. **O9 & O12 constructive arbitrary-$K$/$D$ `Reachable`:** Replaced synthetic `kChainMat`/`dChainMat` with constructive `Reachable Falsify.W0 WK` (`kChainWorld_reachable`, arbitrary $K$) and `Reachable Falsify.W0 WD` (`dChain_reachable_any_k`, arbitrary $D \ge 1$) (`TheoremsProtocol.lean`, `TheoremsAgents.lean`).
4. **O6 post-state cross-sender quota non-starvation:** Proved unconditional `fold_appendChan_submitAsk_openAskCount_other`, cumulative `clarifyAsk` `M_pay`, and `isAdmittedPrincipal`/`canVouchBySession` (`TheoremsProtocol.lean`).
5. **O7 post-state `UpdatePolicy` & one-shot promotion:** Proved exact post-state `revAnchors`/`canReadRev` invariance across human and agent `updatePolicy`, exact `prop.bundle = bundle`, one-shot `committedProposals` replay refusal, and direct `publishRev`/`setLocalBind` governance (`TheoremsProtocol.lean`).
6. **O8 lossless retract & O11 joint-view NI:** Proved post-state `resolveViewAux` upstream fall-through restoration after `setLocalBind .inherit` (preserving `sym' ≠ sym`) and `resolveViewJointAux_noninterference` + cross-channel obstruction refusal (`TheoremsProtocol.lean`).
7. **O12 post-state usage & revocation cutoff:** Proved genuine post-state `lookupDelUses (fold W'.F W'.logs)` increment across all links in `chain`, post-state transitive `validChain` cutoff for both human and agent `revokeDelegation`, plus `grantDelegation`/`registerWatch` gates (`TheoremsAgents.lean`).
8. **O13 universal `ExtAct` & per-scope `AutoStep` fuel bounds:** Proved `extAct_universal_fuel_bound` over all 45 `ExtAct` constructors AND per-target-scope `scopeFuelBudget` caps on every `AutoStep` (`TheoremsAgents.lean`).
9. **M15.1–M15.9 executable relaxed transitions:** Every `Break_M15_1 .. Break_M15_9` executes an explicit relaxed transition `execRelaxed_M15_k` dropping only that targeted Floor gate on a `Reachable Falsify.W0 W` where `execStep W attack = none`, proving the concrete safety violation in `W_bad` (`TheoremsAgents.lean`).
10. **O2, O3, & O10 closures:** Added non-steward denials on `setLocalBind`, `publishChannel`, `addDepEdge`, `removeDepEdge`, `commitPromotion` to `Safe_PostGenesisBootstrapAuthority` (`O2`), generalized universal non-lockout to arbitrary scopes `Reach_UniversalScopeNonLockout` (`O3`, keeping `Reach_UniversalNonLockout` as a direct corollary), and verified non-ambient agent read gating (`O10`).

### 3.3 All 5 Gate G1 Round-2 Kernel Exploits Closed (`#41`, `rev: 2` -> `rev: 3`)

| Exploit | Vulnerability in `rev: 2` | Kernel & Theorem Remediation in `rev: 3` |
|---|---|---|
| **Exploit_R2_1** | `resolveGrantCut .forwardOnly` snapshotted only `sm.scopeId = scp`, leaking pre-grant facts on `.group scp` data scopes (`defaultCut = 0`). | `resolveGrantCut` (`Step.lean`) snapshots every stream with `sm.scopeId = scp ∨ scopeVis m sm.scopeId = some (.group scp)`; strengthened `resolveGrantCut_forwardOnly_perStream` in `O10`. |
| **Exploit_R2_2** | `applyStagedEffectsGo` passed stale pre-step `m` to `resolveGrantCut`, leaking intra-tool writes placed before `.stageGrantAccess ... .forwardOnly`. | `resolveGrantCut` takes live `wls : List (StreamId × List WriteEvent)` (`l.writeLogs` in `applyStagedEffectsGo`, `m.rawWriteLogs` in `execExtAct`); proved in `O10`. |
| **Exploit_R2_3** | Narrowing `S_d` via `UpdatePolicy` stripped `Cap.readData` from `effR[S_d]` in `validChain`, breaking `committedPub` revision reads for both explicitly `S_d`-delegated reader agents and target-scope steward agents. | Added `chainRawHasCap` (`Fold.lean`); `canReadRev` for `a.committedPub = true` accepts valid agents with active `effR.any (Cap.readData)` OR `chainRawHasCap m chain a.scope Cap.readData`, keeping write-only/revoked/expired/exhausted agents blocked; proved post-state agent preservation in `O7` part 5 & `O4` NI. |
| **Exploit_R2_4** | `invokeTool` and `execAutoAct` evaluated `maxTargetBudget` / `buildReactEnvs` against stale pre-step `m`, bypassing intra-tool `UpdatePolicy(.setFuelBudget 0)`. | `invokeTool` (`m' := fold W.F l'`) and `execAutoAct` (`m' := fold W.F l2`) evaluate `maxTargetBudget`, `buildReactEnvs`, and `buildNotifyEnvs` against post-effect state; proved post-state `scopeFuelBudget (fold W'.F W'.logs)` across all 45 `ExtAct`s & `AutoStep` in `O13` (+ synced `execRelaxed_M15_3`/`M15_9`). |
| **Exploit_R2_5** | `publishRev` & `setLocalBind (.override r)` called `depsClosedForTarget` (designed for re-anchoring `commitPromotion`), never checking `r` itself and allowing dangling private deps on non-private scopes. | Added `isAnchorClosedForTarget` & `revsClosedWithoutReanchor` (`Exec.lean`) requiring both `r` itself AND every `d ∈ transDeps m r` already anchored in `scpT ∨ committedPub`, enforced in `publishRev` & `localBindAllowed`; proved `revsClosedWithoutReanchor_sound` in `O7` part 4. |
| **Hygiene** | `canVouchBySession` duplicated admission check. | Unified `canVouchBySession` (`Step.lean`) to `isAdmittedPrincipal m p` for non-root-stewards. |

---

## 4. Complete 2-Way Theorem Traceability Matrix (`41/41` Top-Level Theorems)

### 4.1 Gear 4B Paired Safety (`Safe_*`) & Non-Vacuity Reachability (`Reach_*`) Suite (`O1–O14`)

| Obligation | Hostile Story | Lean Module & Theorem Name | Tracks (`M_j -> [P_i]`) | Axioms (`#print axioms`) |
|---|---|---|---|---|
| **O1 (Safe)** | `H11` | `TheoremsCore.Safe_LogMonotonicity_And_ReplayDeterminism` | `M14(O1) -> [C1, P4, P10, P37, P38, P39]` | `[propext, Classical.choice, Quot.sound]` |
| **O1 (Reach)** | `H11` | `TheoremsCore.Reach_ExternalIngestAndReplay` | `M14(O1) -> [C1, P37, P38, P39]` | `[propext, Classical.choice, Quot.sound]` |
| **O2 (Safe)** | `H1` | `TheoremsCore.Safe_PostGenesisBootstrapAuthority` *(all 11 non-steward root mutation classes refused)* | `M14(O2) -> [P1, P2, P3, P5, P8, P16, P25]` | `[propext, Classical.choice, Quot.sound]` |
| **O2 (Reach)** | `H1` | `TheoremsCore.Reach_PostGenesisBootstrap` | `M14(O2) -> [P1, P2, P3, P5, P8, P16, P25]` | `[propext, Classical.choice, Quot.sound]` |
| **O3 (Safe)** | `H2` | `TheoremsCore.Safe_RecoveryAnchorImmutability_And_Isolation` *(incl. `adminLoginMethods` non-bypassability on `updatePolicy`, `invokeTool`, `grantDelegation`)* | `M14(O3) -> [P8, P18, P19]` | `[propext, Classical.choice, Quot.sound]` |
| **O3 (Reach ∀ scope)** | `H2` | `TheoremsCore.Reach_UniversalScopeNonLockout` *(universal $\forall W$ reachable, $\forall scp$ with valid possessed $R_{\text{scope}}(scp)$)* | `M14(O3) -> [P8, P18, P19]` | `[propext, Classical.choice, Quot.sound]` |
| **O3 (Reach ∀ root)** | `H2` | `TheoremsCore.Reach_UniversalNonLockout` *(unconditional root corollary of `Reach_UniversalScopeNonLockout`)* | `M14(O3) -> [P8, P18, P19]` | `[propext, Classical.choice, Quot.sound]` |
| **O3 (Reach ∃)** | `H2` | `TheoremsCore.Reach_LockoutThenRecover` *(incl. concrete `invokeTool` & `grantDelegation` lockout refusals)* | `M14(O3) -> [P8, P18, P19]` | `[propext, Classical.choice, Quot.sound]` |
| **O4 (Safe)** | `H3, H9` | `TheoremsCore.Safe_AntiImpersonation_And_PrivateNonInterference` *(unconditional jointly-readable `.viewSymPtr` & `replyAndTriage` step-outcome NI)* | `M14(O4) -> [P8, P16, P17, P18, P19, P24, P25, P31]` | `[propext, Classical.choice, Quot.sound]` |
| **O4 (Reach)** | `H3` | `TheoremsCore.Reach_StewardAndPrivateUserCoexistence` *(incl. concrete dual-walk `.viewSymPtr` probe refusal)* | `M14(O4) -> [P8, P16, P17, P18, P19]` | `[propext, Classical.choice, Quot.sound]` |
| **O5 (Safe)** | `H4, H11` | `TheoremsCore.Safe_CodeAsData_Confinement_Taint_And_NonInterference` *(7-dim confinement + taint NI + out-of-slice NI + intra-step `freshIds` uniqueness)* | `M14(O5) -> [P3, P4, P17, P21, P22, P37, P38, P39]` | `[propext, Classical.choice, Quot.sound]` |
| **O5 (Reach)** | `H4` | `TheoremsCore.Reach_UntrustedTool_DeniedAttacks_And_ExplicitDeclassify` | `M14(O5) -> [P3, P4, P17, P21, P22, P37, P38, P39]` | `[propext, Classical.choice, Quot.sound]` |
| **O6 (Safe)** | `H5` | `TheoremsProtocol.Safe_InboundChannelIsolation_AntiSpoof_And_Quota` | `M9 -> [C1, P2, P20, P23, P28, P29, P30, P31]` | `[propext, Classical.choice, Quot.sound]` |
| **O6 (Reach)** | `H5` | `TheoremsProtocol.Reach_DualAskTriageUnderFlood` | `M9 -> [C1, P2, P20, P23, P28, P29, P30, P31]` | `[propext, Classical.choice, Quot.sound]` |
| **O7 (Safe)** | `H6, H10` | `TheoremsProtocol.Safe_TOCTOUFree_And_DepClosedPromotion` | `M10 -> [C3, P10, P11, P28, P34, P35, P36]` | `[propext, Classical.choice, Quot.sound]` |
| **O7 (Reach)** | `H6` | `TheoremsProtocol.Reach_Promotion_SwapReject_CloseAndCommit` | `M10 -> [C3, P10, P11, P28, P34, P35, P36]` | `[propext, Classical.choice, Quot.sound]` |
| **O8 (Safe)** | `H7` | `TheoremsProtocol.Safe_PinnedStability_LiveTracking_And_LosslessOverride` | `M7 -> [C1, P6, P13, P14, P15]` | `[propext, Classical.choice, Quot.sound]` |
| **O8 (Reach)** | `H7` | `TheoremsProtocol.Reach_EvolutionSpectrum_PinLiveOverrideRetract` | `M7 -> [C1, P6, P13, P14, P15]` | `[propext, Classical.choice, Quot.sound]` |
| **O9 (Safe)** | `H10` | `TheoremsProtocol.Safe_KDeepComposition_CycleTermination_And_NoLaundering` | `M7, M9, M10 -> [C3, P11, P12, P25, P28, P29, P35]` | `[propext, Classical.choice, Quot.sound]` |
| **O9 (Reach)** | `H10` | `TheoremsProtocol.Reach_KDeepProtocol_And_ConcurrentCycleRecovery` *(constructive arbitrary-$K$ `Reachable` chain + concrete $K=3$ concurrent cycle recovery)* | `M7, M9, M10 -> [C3, P11, P12, P25, P28, P29, P35]` | `[propext, Classical.choice, Quot.sound]` |
| **O10 (Safe)** | `H8` | `TheoremsProtocol.Safe_AsyncPermissionSkew_NonExposure` | `M6, M11 -> [C3, P17, P24, P32, P33, P40, P41]` | `[propext, Classical.choice, Quot.sound]` |
| **O10 (Reach)** | `H8` | `TheoremsProtocol.Reach_AsyncGrantWindow_And_RevokedInFlightDrop` | `M6, M11 -> [C3, P17, P24, P32, P33, P40, P41]` | `[propext, Classical.choice, Quot.sound]` |
| **O11 (Safe)** | `H9` | `TheoremsProtocol.Safe_UnfakeableExternalEscalation` | `M2, M9 -> [P25, P26, P27, P29, P31, P37, P38]` | `[propext, Classical.choice, Quot.sound]` |
| **O11 (Reach)** | `H9` | `TheoremsProtocol.Reach_AllThreeBoundaries_And_ValidEscalation` | `M2, M9 -> [P25, P26, P27, P29, P31, P37, P38]` | `[propext, Classical.choice, Quot.sound]` |
| **O12 (Safe)** | `H12` | `TheoremsAgents.Safe_AccountableDelegation_Attenuation_And_Cutoff` | `M6, M11 -> [C3, P40, P41, P42]` | `[propext, Classical.choice, Quot.sound]` |
| **O12 (Reach)** | `H12` | `TheoremsAgents.Reach_MultiHopDelegation_AncestorUsage_And_MidFlightRevoke` *(constructive arbitrary-$D$ `Reachable` chain + concrete 3-hop Sub-trace A & B)* | `M6, M11 -> [C3, P40, P41, P42]` | `[propext, Classical.choice, Quot.sound]` |
| **O13 (Safe)** | `H8` | `TheoremsAgents.Safe_ReactiveQuiescence_And_LinearFuelBound` *(all-45 `ExtAct` + per-scope `AutoStep` fuel bounds + well-founded `<_lex` on `Psi`)* | `M12, M13 -> [C3, P33, P40, P43, P44]` | `[propext, Classical.choice, Quot.sound]` |
| **O13 (Reach)** | `H8` | `TheoremsAgents.Reach_CyclicAgentQuiescence_And_FreshTriggerReuse` | `M12, M13 -> [C3, P33, P40, P43, P44]` | `[propext, Classical.choice, Quot.sound]` |
| **O14 (Safe)** | `H1` | `TheoremsAgents.Safe_SpectrumUniformity` + `AllTheorems.Safe_O14_PolicyUpdatesPreserveFullSafety` | `M4, M14(O14) -> [C2, P1, P7, P9, P13..P15, P20, P22..P24, P30, P33, P36, P38, P42, P44]` | `[propext, Classical.choice, Quot.sound]` |
| **O14 (Reach)** | `H1` | `TheoremsAgents.Reach_SpectrumDiversity_CoexistingLayers` | `M4 -> [C2, P1, P9, P13..P15, P20, P22..P24, P30, P33, P36, P38, P42, P44]` | `[propext, Classical.choice, Quot.sound]` |

### 4.2 Gear 4B Executable Relaxed-Transition Minimal-Floor Ablation Theorems (`M15.1–M15.9`)

Each theorem exhibits a `Reachable Falsify.W0 W` where `execStep W attack = none`, executes an explicit relaxed transition `execRelaxed_M15_k` dropping only that targeted Floor gate to `some W_bad`, and proves the exact safety violation in `W_bad`.

| Ablation | Target Gate Relaxed | Broken Obligations | Lean Theorem (`Softland.TheoremsAgents.*`) | Axioms |
|---|---|---|---|---|
| **M15.1** | Log mutability / unattested `AttestedExtObs` | `O1` (`H11`) | `Break_M15_1_ForgedExtObs` | `[propext, Classical.choice, Quot.sound]` |
| **M15.2** | Unpinned mutable auth catalog lookup | `O3, O4` (`H2, H3`) | `Break_M15_2_UnpinnedAuth` | `[propext, Classical.choice, Quot.sound]` |
| **M15.3** | Removing scope-taint / `Declassify` check | `O4, O5` (`H4`) | `Break_M15_3_NoScopeTaint` | `[propext, Classical.choice, Quot.sound]` |
| **M15.4** | Removing ancestor usage increment across delegation chain | `O12` (`H12`) | `Break_M15_4_NoAncestorUsage` | `[propext, Classical.choice, Quot.sound]` |
| **M15.5** | Removing `GrantCut` (`k_since`) read filtering | `O4, O6, O10` (`H8`) | `Break_M15_5_NoGrantCut` | `[propext, Classical.choice, Quot.sound]` |
| **M15.6** | Removing Floor `PublishChannel` cursor clamping `k ≤ \|stream\|` | `O8, O9` (`H7, H10`) | `Break_M15_6_NoCursorClamp` | `[propext, Classical.choice, Quot.sound]` |
| **M15.7** | Removing Floor manifest check on `floorEscalation` | `O4, O11` (`H9`) | `Break_M15_7_NoManifestCheck` | `[propext, Classical.choice, Quot.sound]` |
| **M15.8** | Removing `canReadBundle` gate on `directCommit` promotion | `O7, O9` (`H6`) | `Break_M15_8_NoReadBundleGate` | `[propext, Classical.choice, Quot.sound]` |
| **M15.9** | Removing fuel conservation / allowing self-minting reactive fuel | `O13` (`H8`) | `Break_M15_9_SelfMintingFuel` | `[propext, Classical.choice, Quot.sound]` |

### 4.3 Gear 4A Executable Trace Suite (`Softland/Falsify.lean`, `22/22` Kernel `rfl`)

`Softland.Falsify.gear4A_all_pass` (`[propext, Classical.choice, Quot.sound]`) certifies all 22 executable traces in Lean's kernel via `rfl` against the hardened `rev: 3` kernel (`H1–H12`, `O14`, `M15.1–M15.9`).

---

## 5. Machine-Verified Build & Axiom Audit Log

### 5.1 Full `lake build` Verification
```text
$ cd /mnt/data/projects/Softland/proofs/gemini/04-lean
$ PATH="/home/linuxbrew/.linuxbrew/bin:$HOME/.elan/bin:$PATH" lake build
Build completed successfully (25 jobs).
Exit code: 0 (0 errors, 0 warnings, 11s)
```

### 5.2 Exact `#print axioms` Output (`lake env lean Softland/AllTheorems.lean`, `41/41` Clean)
```text
'Softland.Falsify.gear4A_all_pass' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsCore.Safe_LogMonotonicity_And_ReplayDeterminism' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsCore.Reach_ExternalIngestAndReplay' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsCore.Safe_PostGenesisBootstrapAuthority' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsCore.Reach_PostGenesisBootstrap' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsCore.Safe_RecoveryAnchorImmutability_And_Isolation' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsCore.Reach_UniversalScopeNonLockout' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsCore.Reach_UniversalNonLockout' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsCore.Reach_LockoutThenRecover' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsCore.Safe_AntiImpersonation_And_PrivateNonInterference' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsCore.Reach_StewardAndPrivateUserCoexistence' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsCore.Safe_CodeAsData_Confinement_Taint_And_NonInterference' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsCore.Reach_UntrustedTool_DeniedAttacks_And_ExplicitDeclassify' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsProtocol.Safe_InboundChannelIsolation_AntiSpoof_And_Quota' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsProtocol.Reach_DualAskTriageUnderFlood' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsProtocol.Safe_TOCTOUFree_And_DepClosedPromotion' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsProtocol.Reach_Promotion_SwapReject_CloseAndCommit' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsProtocol.Safe_PinnedStability_LiveTracking_And_LosslessOverride' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsProtocol.Reach_EvolutionSpectrum_PinLiveOverrideRetract' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsProtocol.Safe_KDeepComposition_CycleTermination_And_NoLaundering' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsProtocol.Reach_KDeepProtocol_And_ConcurrentCycleRecovery' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsProtocol.Safe_AsyncPermissionSkew_NonExposure' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsProtocol.Reach_AsyncGrantWindow_And_RevokedInFlightDrop' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsProtocol.Safe_UnfakeableExternalEscalation' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsProtocol.Reach_AllThreeBoundaries_And_ValidEscalation' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Safe_AccountableDelegation_Attenuation_And_Cutoff' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Reach_MultiHopDelegation_AncestorUsage_And_MidFlightRevoke' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Safe_ReactiveQuiescence_And_LinearFuelBound' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Reach_CyclicAgentQuiescence_And_FreshTriggerReuse' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Safe_SpectrumUniformity' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Reach_SpectrumDiversity_CoexistingLayers' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.AllTheorems.Safe_O14_PolicyUpdatesPreserveFullSafety' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Break_M15_1_ForgedExtObs' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Break_M15_2_UnpinnedAuth' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Break_M15_3_NoScopeTaint' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Break_M15_4_NoAncestorUsage' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Break_M15_5_NoGrantCut' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Break_M15_6_NoCursorClamp' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Break_M15_7_NoManifestCheck' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Break_M15_8_NoReadBundleGate' depends on axioms: [propext, Classical.choice, Quot.sound]
'Softland.TheoremsAgents.Break_M15_9_SelfMintingFuel' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### 5.3 Static Source Hygiene Audit
- Forbidden proof/escape token scan across all 12 suite `.lean` files (`Smoke.lean`, `Softland.lean`, `Softland/Smoke.lean`, `Types`, `Fold`, `Exec`, `Step`, `Falsify`, `TheoremsCore`, `TheoremsProtocol`, `TheoremsAgents`, `AllTheorems`): **`0` matches**.
- Clean-room firewall: zero repository source trees inspected or referenced; all definitions and proofs derive solely from `02-prose-axioms.md` (`rev: 5`) and `03-math-problem.md` (`rev: 5`).
- Ready for Gate G1 re-audit (`redteam-g1`).
