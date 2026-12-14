import Softland.Theorems.Common
import Softland.Theorems.ReplayExtQuiescence
import Softland.Theorems.AuthRecoveryConfinement
import Softland.Theorems.DelegationAndResolution
import Softland.Theorems.InboxTriagePromo

/-!
# Softland — Stage 4B Unbounded Deductive Theorem Suite (`M25..M35`)

Umbrella module re-exporting all 11 paired `Safe_*` and `Reach_*` theorem groups
(`M25..M35`) proved over the unified executable transition kernel `Softland.step`
and pure query surface (`evalRead`, `evalReadInbound`, `evalSelfKnowledge`, `resolve`),
followed by kernel `#print axioms` verification across every exported theorem.
-/

-- M4: Structural Collision-Free Artifact Digest Injectivity
#print axioms Softland.artifactDigest_injective

-- M25: Stream-Local Replay Determinism & Unforged Boundary Observations
#print axioms Softland.Safe_ReplayDeterminism
#print axioms Softland.Safe_ReplayDeterminism_Reachable
#print axioms Softland.Safe_ReplayDeterminism_ColdInterleaving
#print axioms Softland.Safe_UnforgedObservations
#print axioms Softland.Reach_AttestedObservationFold

-- M26: In-System Extensibility (Universal & Concrete H1 Bootstrap)
#print axioms Softland.Reach_InSystemExtension
#print axioms Softland.Reach_InSystemExtension_H1

-- M27: Anti-Impersonation & Self-Bound 2-Phase Verifier Login
#print axioms Softland.Safe_NoImpersonationByFoundationSteward
#print axioms Softland.Safe_NoImpersonationByFoundationSteward_Steps
#print axioms Softland.Safe_AuthInitReqIdPermanentAntiReplay
#print axioms Softland.Reach_SelfBoundVerifierLogin

-- M28: Universal Scoped Recovery & Scope Isolation
#print axioms Softland.Reach_UniversalScopedRecovery
#print axioms Softland.Reach_UniversalScopedRecovery_v0
#print axioms Softland.Safe_RecoveryScopeIsolation
#print axioms Softland.Safe_RecoveryScopeIsolation_RejectsOutsideScope
#print axioms Softland.Reach_LockoutAndFunctionalRepair_H2

-- M29: Adversarial Artifact Capability Confinement & 2-Run Relational Non-Interference
#print axioms Softland.Safe_ArtifactForbiddenMicroOps
#print axioms Softland.Safe_ArtifactCapabilityConfinement
#print axioms Softland.Safe_NoUnauthorizedDeclassification
#print axioms Softland.Safe_NoUnauthorizedDeclassification_TaintGate
#print axioms Softland.Safe_NoUnauthorizedDeclassification_TaintGate_Full
#print axioms Softland.Safe_NoUnauthorizedDeclassification_NonInterference
#print axioms Softland.Safe_NoUnauthorizedDeclassification_SelectiveNonInterference
#print axioms Softland.Safe_NoPolicyEscalationFromWrite
#print axioms Softland.Reach_ConfinedArtifactExecution
#print axioms Softland.Reach_ExplicitDeclassification

-- M30: Multi-Hop Delegation Attenuation, Transitive Revocation, & Watermark/Epoch Bounds
#print axioms Softland.evalChain_parentLink_provenance
#print axioms Softland.Safe_DelegatedAndReactiveRequireValidEvalChain
#print axioms Softland.Safe_AncestorDefensiveRevokeCompleteness
#print axioms Softland.Safe_DelegationAttenuation
#print axioms Softland.Safe_DelegationAttenuation_AuthAndNonce
#print axioms Softland.Safe_TransitiveRevocation
#print axioms Softland.Safe_GrantWatermarkAndRevocationEpoch
#print axioms Softland.Safe_DelegationForwardFromGrantEpochExcludesPreGrant
#print axioms Softland.Safe_DelegationForwardFromGrantEpochExcludesPreGrant_NoDup
#print axioms Softland.Reach_MultiHopDelegationAndSelectiveRevoke

-- M31: Total Cycle-Bounded Resolution, PinSnap Prefix Invariance, & OpUnoverride Restoration
#print axioms Softland.Safe_ResolutionTotalAndCycleBounded
#print axioms Softland.Safe_PinnedPrefixInvariance
#print axioms Softland.Safe_UnoverrideRestoresUpstream
#print axioms Softland.Reach_ConcurrentCycleCutWithDiagnostic
#print axioms Softland.Reach_LiveVsPinnedAndUnoverride

-- M32: Inbox Sender Isolation, Anti-Spoofing, & Per-Sender Quota Non-Starvation
#print axioms Softland.evalReadInbound_agent_respects_watermark
#print axioms Softland.Safe_InboxSenderIsolation
#print axioms Softland.Safe_NoReplySpoofing
#print axioms Softland.Safe_PerSenderQuotaNonStarvation
#print axioms Softland.Reach_ReadOnlyCrossNodeSubmission

-- M33: Bucket-1 Visible Witness & Bucket-3 ↔ Universe Obstruction Biconditional
#print axioms Softland.Safe_Bucket1ValidVisibleWitness
#print axioms Softland.Safe_Bucket3PointwiseIff
#print axioms Softland.Safe_Bucket3IffUniverseObstruction
#print axioms Softland.Safe_Bucket3RequiresUniverseObstruction
#print axioms Softland.Reach_AllThreeBuckets

-- M34: Anti-TOCTOU Digest-Bound Promotion & Post-Promotion Dependency Closure
#print axioms Softland.Safe_PromotionDigestMatchAntiTOCTOU
#print axioms Softland.Safe_PromotionDependencyClosure
#print axioms Softland.Reach_ValidPromotion

-- M35: Reactive Fuel Strict Decrease, WellFounded Quiescence, & Permanent Single-Consumption
#print axioms Softland.Safe_ReactiveFuelStrictDecrease
#print axioms Softland.Safe_ReactiveWellFoundedQuiescence
#print axioms Softland.Safe_PermanentWatchSingleConsumption
#print axioms Softland.Reach_MultiHopReactiveCascade
