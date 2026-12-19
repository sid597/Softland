/-
  Softland/AllTheorems.lean
  Authoritative Top-Level Theorem Index & Axiom Audit for the Softland Clean-Room
  Lean 4 Formal Verification Suite (`03-math-problem.md` rev 5).

  Imports Gear 4A (`Softland.Falsify`) and all Gear 4B modules (`TheoremsCore`,
  `TheoremsProtocol`, `TheoremsAgents`), proves the suite-wide O14 policy-update
  preservation lemma, and runs `#print axioms` on EVERY top-level theorem across
  O1–O14, M15.1–M15.9, and Gear 4A (`gear4A_all_pass`).

  Pure Lean 4 (no Mathlib, complete kernel-checked proofs only).
-/

import Softland.Falsify
import Softland.TheoremsCore
import Softland.TheoremsProtocol
import Softland.TheoremsAgents

namespace Softland.AllTheorems

open Softland

/-! ## O14 Suite-Wide Uniformity Under Arbitrary Mutable Policy Transitions -/

/- @tracks M14(O14) -> [C2, P1, P7, P9, P13, P14, P15, P20, P22, P23, P24, P30, P33, P36, P38, P42, P44] -/
theorem Safe_O14_PolicyUpdatesPreserveFullSafety
    (F : FloorConfig) (E0 : ExtWorld) (q b : Nat) (hwf : FloorWF F)
    (W W' : World) (sid : SessId) (scp : ScopeId) (upd : PolicyUpdate)
    (hReach : Reachable (genesis F E0 q b) W)
    (hUpd : step W (.ext (.updatePolicy sid scp upd)) W') :
    Reachable (genesis F E0 q b) W' ∧
    W'.F = F ∧
    LogPrefix W.logs W'.logs ∧
    phi W' = phi W ∧
    (∃ Wrec, Reachable W' Wrec ∧ TheoremsCore.ValidRootStewardAccess F Wrec) := by
  have hReach' : Reachable (genesis F E0 q b) W' := .tail hReach hUpd
  have hF : W'.F = F := TheoremsCore.reachable_preserves_F hReach'
  have hLog : LogPrefix W.logs W'.logs :=
    (TheoremsCore.Safe_LogMonotonicity_And_ReplayDeterminism F E0 q b hwf).1 W W' _ hReach hUpd
  have hPhi : phi W' = phi W :=
    (TheoremsAgents.Safe_SpectrumUniformity.1 W W' sid scp upd hUpd).2
  have hRec : ∃ Wrec, Reachable W' Wrec ∧ TheoremsCore.ValidRootStewardAccess F Wrec :=
    TheoremsCore.Reach_UniversalNonLockout F E0 q b hwf W' hReach'
  exact ⟨hReach', hF, hLog, hPhi, hRec⟩

/-! ## Exhaustive `#print axioms` Audit Across All Top-Level Theorems -/

-- Gear 4A: 22/22 Executable Trace Scenarios (H1–H12, O14, M15.1–M15.9)
#print axioms Softland.Falsify.gear4A_all_pass

-- O1–O5: Core Log, Bootstrap, Recovery, Anti-Impersonation/NI, Code-as-Data Confinement
#print axioms Softland.TheoremsCore.Safe_LogMonotonicity_And_ReplayDeterminism
#print axioms Softland.TheoremsCore.Reach_ExternalIngestAndReplay
#print axioms Softland.TheoremsCore.Safe_PostGenesisBootstrapAuthority
#print axioms Softland.TheoremsCore.Reach_PostGenesisBootstrap
#print axioms Softland.TheoremsCore.Safe_RecoveryAnchorImmutability_And_Isolation
#print axioms Softland.TheoremsCore.Reach_UniversalScopeNonLockout
#print axioms Softland.TheoremsCore.Reach_UniversalNonLockout
#print axioms Softland.TheoremsCore.Reach_LockoutThenRecover
#print axioms Softland.TheoremsCore.Safe_AntiImpersonation_And_PrivateNonInterference
#print axioms Softland.TheoremsCore.Reach_StewardAndPrivateUserCoexistence
#print axioms Softland.TheoremsCore.Safe_CodeAsData_Confinement_Taint_And_NonInterference
#print axioms Softland.TheoremsCore.Reach_UntrustedTool_DeniedAttacks_And_ExplicitDeclassify

-- O6–O11: Inbound Protocol, Promotion, Evolution, K-Deep/Cycles, Async Skew, 3-Boundary Triage
#print axioms Softland.TheoremsProtocol.Safe_InboundChannelIsolation_AntiSpoof_And_Quota
#print axioms Softland.TheoremsProtocol.Reach_DualAskTriageUnderFlood
#print axioms Softland.TheoremsProtocol.Safe_TOCTOUFree_And_DepClosedPromotion
#print axioms Softland.TheoremsProtocol.Reach_Promotion_SwapReject_CloseAndCommit
#print axioms Softland.TheoremsProtocol.Safe_PinnedStability_LiveTracking_And_LosslessOverride
#print axioms Softland.TheoremsProtocol.Reach_EvolutionSpectrum_PinLiveOverrideRetract
#print axioms Softland.TheoremsProtocol.Safe_KDeepComposition_CycleTermination_And_NoLaundering
#print axioms Softland.TheoremsProtocol.Reach_KDeepProtocol_And_ConcurrentCycleRecovery
#print axioms Softland.TheoremsProtocol.Safe_AsyncPermissionSkew_NonExposure
#print axioms Softland.TheoremsProtocol.Reach_AsyncGrantWindow_And_RevokedInFlightDrop
#print axioms Softland.TheoremsProtocol.Safe_UnfakeableExternalEscalation
#print axioms Softland.TheoremsProtocol.Reach_AllThreeBoundaries_And_ValidEscalation

-- O12–O14: Multi-Scope Delegation, Reactive Quiescence/Fuel, Uniform Spectrum Completeness
#print axioms Softland.TheoremsAgents.Safe_AccountableDelegation_Attenuation_And_Cutoff
#print axioms Softland.TheoremsAgents.Reach_MultiHopDelegation_AncestorUsage_And_MidFlightRevoke
#print axioms Softland.TheoremsAgents.Safe_ReactiveQuiescence_And_LinearFuelBound
#print axioms Softland.TheoremsAgents.Reach_CyclicAgentQuiescence_And_FreshTriggerReuse
#print axioms Softland.TheoremsAgents.Safe_SpectrumUniformity
#print axioms Softland.TheoremsAgents.Reach_SpectrumDiversity_CoexistingLayers
#print axioms Softland.AllTheorems.Safe_O14_PolicyUpdatesPreserveFullSafety

-- M15.1–M15.9: Minimal-Floor Necessity Ablation Theorems
#print axioms Softland.TheoremsAgents.Break_M15_1_ForgedExtObs
#print axioms Softland.TheoremsAgents.Break_M15_2_UnpinnedAuth
#print axioms Softland.TheoremsAgents.Break_M15_3_NoScopeTaint
#print axioms Softland.TheoremsAgents.Break_M15_4_NoAncestorUsage
#print axioms Softland.TheoremsAgents.Break_M15_5_NoGrantCut
#print axioms Softland.TheoremsAgents.Break_M15_6_NoCursorClamp
#print axioms Softland.TheoremsAgents.Break_M15_7_NoManifestCheck
#print axioms Softland.TheoremsAgents.Break_M15_8_NoReadBundleGate
#print axioms Softland.TheoremsAgents.Break_M15_9_SelfMintingFuel

end Softland.AllTheorems
