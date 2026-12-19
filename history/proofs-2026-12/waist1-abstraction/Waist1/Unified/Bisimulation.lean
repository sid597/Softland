/-
  Waist1/Unified/Bisimulation.lean
  -----------------------------------------------------------------------------
  Candidate-independent Strong Bisimulation Refinement (`SystemBisim S1 S2`)
  between any two `W1System`s, together with the Universal Functorial Transfer
  Theorems:
    - `bisim_transfers_all51     : SystemBisim S1 S2 → All51Laws S1 → All51Laws S2`
    - `bisim_transfers_witnesses : SystemBisim S1 S2 → AllWitnesses S1 → AllWitnesses S2`
    - `bisim_transfers_attacks   : SystemBisim S1 S2 → AllAntiAttacks S1 → AllAntiAttacks S2`

  Zero `sorry`, zero custom axioms, Lean 4.36.0 (`Init`/`Std` only).
-/
import Waist1.Courtroom.Witnesses

namespace Waist1.Unified

open Waist1.Courtroom

/-! ### 1. Candidate-Independent Strong Bisimulation Relation (`SystemBisim`) -/

/--
  Strong bisimulation refinement from specification system `S1` to engine
  system `S2`. Relates world states via `R` and lane states via a right-unique
  correspondence `RL` (such as fold-fusion materialization `ls2 = materialize ls1`),
  commuting with `deploy`, all 7 `Reachable` operations, `stepLaneLocal`,
  `replayLane`, and agreeing identically on every observational query.
-/
structure SystemBisim (S1 S2 : W1System) where
  -- Fixed cryptographic, ceiling, and VM equivalence
  crypto_eq        : S1.crypto = S2.crypto
  ceilings_eq      : S1.ceilings = S2.ceilings
  runVM_eq         : S1.runVM = S2.runVM
  editionOpCost_eq : S1.editionOpCost = S2.editionOpCost

  -- World-state and lane-state bisimulation relations
  R                : S1.State → S2.State → Prop
  R_right_unique   : ∀ s1 s2a s2b, R s1 s2a → R s1 s2b → s2a = s2b
  RL               : S1.LaneState → S2.LaneState → Prop
  RL_right_unique  : ∀ ls1 ls2a ls2b, RL ls1 ls2a → RL ls1 ls2b → ls2a = ls2b

  -- Genesis & all 7 `Reachable` transition commutations
  deploy_rel       : ∀ p0 k0, R (S1.deploy p0 k0) (S2.deploy p0 k0)
  applyLaneStep_rel : ∀ s1 s2 l a, R s1 s2 →
    R (S1.applyLaneStep s1 l a).1 (S2.applyLaneStep s2 l a).1 ∧
    (S1.applyLaneStep s1 l a).2 = (S2.applyLaneStep s2 l a).2
  stepReaction_rel : ∀ s1 s2 l rid tr, R s1 s2 →
    R (S1.stepReaction s1 l rid tr).1 (S2.stepReaction s2 l rid tr).1 ∧
    (S1.stepReaction s1 l rid tr).2 = (S2.stepReaction s2 l rid tr).2
  blobPut_rel      : ∀ s1 s2 l p b, R s1 s2 →
    R (S1.blobPut s1 l p b).1 (S2.blobPut s2 l p b).1 ∧
    (S1.blobPut s1 l p b).2 = (S2.blobPut s2 l p b).2
  blobErase_rel    : ∀ s1 s2 u l p d, R s1 s2 →
    R (S1.blobErase s1 u l p d) (S2.blobErase s2 u l p d)
  emailStore_rel   : ∀ s1 s2 p e, R s1 s2 →
    R (S1.emailStore s1 p e) (S2.emailStore s2 p e)
  emailErase_rel   : ∀ s1 s2 p, R s1 s2 →
    R (S1.emailErase s1 p) (S2.emailErase s2 p)

  -- Local gate & deterministic replay commutations via `RL`
  laneState_rel     : ∀ s1 s2 l, R s1 s2 → RL (S1.laneState s1 l) (S2.laneState s2 l)
  stepLaneLocal_rel : ∀ ed ls1 ls2 bp a, RL ls1 ls2 →
    RL (S1.stepLaneLocal ed ls1 bp a).1 (S2.stepLaneLocal ed ls2 bp a).1 ∧
    (S1.stepLaneLocal ed ls1 bp a).2 = (S2.stepLaneLocal ed ls2 bp a).2
  replayLane_rel    : ∀ baseD l laneD gen,
    RL (S1.replayLane baseD l laneD gen) (S2.replayLane baseD l laneD gen)

  -- Faithful singleton-replay separation on non-base lanes (`l ≠ baseLane`)
  replay_singleton_reflect_ne : ∀ base1 base2 l a gen,
    l ≠ baseLane →
    S1.replayLane base1 l [a] gen ≠ S1.replayLane base2 l [a] gen →
    S2.replayLane base1 l [a] gen ≠ S2.replayLane base2 l [a] gen

  -- Exact observational agreement across every `W1System` observer
  genesisCfg_eq       : ∀ s1 s2, R s1 s2 → S1.genesisCfg s1 = S2.genesisCfg s2
  doorStamp_eq        : ∀ s1 s2 l raw aid t ed tok, R s1 s2 →
    S1.doorStamp s1 l raw aid t ed tok = S2.doorStamp s2 l raw aid t ed tok
  basePolicyAt_eq     : ∀ s1 s2 bp, R s1 s2 → S1.basePolicyAt s1 bp = S2.basePolicyAt s2 bp
  laneLog_eq          : ∀ s1 s2 l, R s1 s2 → S1.laneLog s1 l = S2.laneLog s2 l
  laneBasePt_eq       : ∀ s1 s2 l, R s1 s2 → S1.laneBasePt s1 l = S2.laneBasePt s2 l
  laneGov_eq          : ∀ s1 s2 l, R s1 s2 → S1.laneGov s1 l = S2.laneGov s2 l
  laneLimits_eq       : ∀ s1 s2 l, R s1 s2 → S1.laneLimits s1 l = S2.laneLimits s2 l
  parentLayer_eq      : ∀ s1 s2 l, R s1 s2 → S1.parentLayer s1 l = S2.parentLayer s2 l
  canSee_eq           : ∀ s1 s2 u l p, R s1 s2 → S1.canSee s1 u l p = S2.canSee s2 u l p
  canWrite_eq         : ∀ s1 s2 u l p, R s1 s2 → S1.canWrite s1 u l p = S2.canWrite s2 u l p
  hasPerm_eq          : ∀ s1 s2 pid, R s1 s2 → S1.hasPerm s1 pid = S2.hasPerm s2 pid
  permGiver_eq        : ∀ s1 s2 pid, R s1 s2 → S1.permGiver s1 pid = S2.permGiver s2 pid
  permKind_eq         : ∀ s1 s2 pid, R s1 s2 → S1.permKind s1 pid = S2.permKind s2 pid
  permParent_eq       : ∀ s1 s2 pid, R s1 s2 → S1.permParent s1 pid = S2.permParent s2 pid
  permHolder_eq       : ∀ s1 s2 pid, R s1 s2 → S1.permHolder s1 pid = S2.permHolder s2 pid
  permLane_eq         : ∀ s1 s2 pid, R s1 s2 → S1.permLane s1 pid = S2.permLane s2 pid
  readPart_eq         : ∀ s1 s2 u l p idx, R s1 s2 →
    S1.readPart s1 u l p idx = S2.readPart s2 u l p idx
  readRefused_eq      : ∀ s1 s2 u l aid, R s1 s2 →
    S1.readRefused s1 u l aid = S2.readRefused s2 u l aid
  indexIsStale_eq     : ∀ s1 s2 l p idx, R s1 s2 →
    S1.indexIsStale s1 l p idx = S2.indexIsStale s2 l p idx
  activeReleases_eq   : ∀ s1 s2, R s1 s2 → S1.activeReleases s1 = S2.activeReleases s2
  partyCount_eq       : ∀ s1 s2 u l p, R s1 s2 → S1.partyCount s1 u l p = S2.partyCount s2 u l p
  blobRead_eq         : ∀ s1 s2 u l p d, R s1 s2 →
    S1.blobRead s1 u l p d = S2.blobRead s2 u l p d
  emailRead_eq        : ∀ s1 s2 p, R s1 s2 → S1.emailRead s1 p = S2.emailRead s2 p
  ownerHasKey_eq      : ∀ s1 s2 p k, R s1 s2 → S1.ownerHasKey s1 p k = S2.ownerHasKey s2 p k
  hasSignedIn_eq      : ∀ s1 s2 p, R s1 s2 → S1.hasSignedIn s1 p = S2.hasSignedIn s2 p
  isActiveVerifier_eq : ∀ s1 s2 bp v, R s1 s2 →
    S1.isActiveVerifier s1 bp v = S2.isActiveVerifier s2 bp v
  isOptInSigLane_eq   : ∀ s1 s2 l, R s1 s2 → S1.isOptInSigLane s1 l = S2.isOptInSigLane s2 l

/-! ### 2. Reachability Lifting & Derived Helper Lemmas -/

namespace SystemBisim

variable {S1 S2 : W1System} (B : SystemBisim S1 S2)
include B

theorem exists_left : ∀ s2, Reachable S2 s2 → ∃ s1, Reachable S1 s1 ∧ B.R s1 s2 := by
  intro s2 h
  induction h with
  | deploy p0 k0 =>
      exact ⟨S1.deploy p0 k0, .deploy p0 k0, B.deploy_rel p0 k0⟩
  | laneStep _ l a hbp ih =>
      obtain ⟨s1, hr1, hR⟩ := ih
      have hbp1 : a.basePt ≤ (S1.laneLog s1 baseLane).length := by
        rw [B.laneLog_eq s1 _ baseLane hR]; exact hbp
      exact ⟨(S1.applyLaneStep s1 l a).1, .laneStep hr1 l a hbp1, (B.applyLaneStep_rel _ _ l a hR).1⟩
  | reactionStep _ l rid tr ih =>
      obtain ⟨s1, hr1, hR⟩ := ih
      exact ⟨(S1.stepReaction s1 l rid tr).1, .reactionStep hr1 l rid tr,
        (B.stepReaction_rel _ _ l rid tr hR).1⟩
  | blobPut _ l p b ih =>
      obtain ⟨s1, hr1, hR⟩ := ih
      exact ⟨(S1.blobPut s1 l p b).1, .blobPut hr1 l p b, (B.blobPut_rel _ _ l p b hR).1⟩
  | blobErase _ u l p d ih =>
      obtain ⟨s1, hr1, hR⟩ := ih
      exact ⟨S1.blobErase s1 u l p d, .blobErase hr1 u l p d, B.blobErase_rel _ _ u l p d hR⟩
  | emailStore _ p e ih =>
      obtain ⟨s1, hr1, hR⟩ := ih
      exact ⟨S1.emailStore s1 p e, .emailStore hr1 p e, B.emailStore_rel _ _ p e hR⟩
  | emailErase _ p ih =>
      obtain ⟨s1, hr1, hR⟩ := ih
      exact ⟨S1.emailErase s1 p, .emailErase hr1 p, B.emailErase_rel _ _ p hR⟩

theorem exists_right : ∀ s1, Reachable S1 s1 → ∃ s2, Reachable S2 s2 ∧ B.R s1 s2 := by
  intro s1 h
  induction h with
  | deploy p0 k0 =>
      exact ⟨S2.deploy p0 k0, .deploy p0 k0, B.deploy_rel p0 k0⟩
  | laneStep _ l a hbp ih =>
      obtain ⟨s2, hr2, hR⟩ := ih
      have hbp2 : a.basePt ≤ (S2.laneLog s2 baseLane).length := by
        rw [← B.laneLog_eq _ s2 baseLane hR]; exact hbp
      exact ⟨(S2.applyLaneStep s2 l a).1, .laneStep hr2 l a hbp2, (B.applyLaneStep_rel _ _ l a hR).1⟩
  | reactionStep _ l rid tr ih =>
      obtain ⟨s2, hr2, hR⟩ := ih
      exact ⟨(S2.stepReaction s2 l rid tr).1, .reactionStep hr2 l rid tr,
        (B.stepReaction_rel _ _ l rid tr hR).1⟩
  | blobPut _ l p b ih =>
      obtain ⟨s2, hr2, hR⟩ := ih
      exact ⟨(S2.blobPut s2 l p b).1, .blobPut hr2 l p b, (B.blobPut_rel _ _ l p b hR).1⟩
  | blobErase _ u l p d ih =>
      obtain ⟨s2, hr2, hR⟩ := ih
      exact ⟨S2.blobErase s2 u l p d, .blobErase hr2 u l p d, B.blobErase_rel _ _ u l p d hR⟩
  | emailStore _ p e ih =>
      obtain ⟨s2, hr2, hR⟩ := ih
      exact ⟨S2.emailStore s2 p e, .emailStore hr2 p e, B.emailStore_rel _ _ p e hR⟩
  | emailErase _ p ih =>
      obtain ⟨s2, hr2, hR⟩ := ih
      exact ⟨S2.emailErase s2 p, .emailErase hr2 p, B.emailErase_rel _ _ p hR⟩

theorem laneActs_eq {s1 s2} (hR : B.R s1 s2) (l : LaneId) :
    S1.laneActs s1 l = S2.laneActs s2 l := by
  simp only [W1System.laneActs, B.laneLog_eq s1 s2 l hR]

theorem hasAcceptedIntent_iff {s1 s2} (hR : B.R s1 s2) (l : LaneId) (id : ActId) :
    hasAcceptedIntent S1 s1 l id ↔ hasAcceptedIntent S2 s2 l id := by
  simp only [hasAcceptedIntent, B.laneLog_eq s1 s2 l hR]

theorem holdsRights_iff {s1 s2} (hR : B.R s1 s2) (u : Party) (l : LaneId) (p : PartId)
    (rs : List Right) :
    holdsRights S1 s1 u l p rs ↔ holdsRights S2 s2 u l p rs := by
  constructor <;> intro h r hr
  · have := h r hr
    cases r with
    | see => rw [← B.canSee_eq s1 s2 u l p hR]; exact this
    | write => rw [← B.canWrite_eq s1 s2 u l p hR]; exact this
  · have := h r hr
    cases r with
    | see => rw [B.canSee_eq s1 s2 u l p hR]; exact this
    | write => rw [B.canWrite_eq s1 s2 u l p hR]; exact this

theorem verdict_eq {s1 s2} (hR : B.R s1 s2) (l : LaneId) (a : StampedAct) :
    (S1.applyLaneStep s1 l a).2.1 = (S2.applyLaneStep s2 l a).2.1 :=
  congrArg Prod.fst (B.applyLaneStep_rel s1 s2 l a hR).2

theorem receipt_eq {s1 s2} (hR : B.R s1 s2) (l : LaneId) (a : StampedAct) :
    (S1.applyLaneStep s1 l a).2.2 = (S2.applyLaneStep s2 l a).2.2 :=
  congrArg Prod.snd (B.applyLaneStep_rel s1 s2 l a hR).2

theorem replay_eq_laneState {s1 s2 s1' s2'} (hR : B.R s1 s2) (hR' : B.R s1' s2') (l : LaneId)
    (h1 : S1.replayLane (S1.laneActs s1 baseLane) l (S1.laneActs s1 l) (S1.genesisCfg s1) =
          S1.laneState s1' l) :
    S2.replayLane (S2.laneActs s2 baseLane) l (S2.laneActs s2 l) (S2.genesisCfg s2) =
      S2.laneState s2' l := by
  rw [← B.laneActs_eq hR baseLane, ← B.laneActs_eq hR l, ← B.genesisCfg_eq s1 s2 hR]
  have hrep := B.replayLane_rel (S1.laneActs s1 baseLane) l (S1.laneActs s1 l) (S1.genesisCfg s1)
  rw [h1] at hrep
  exact B.RL_right_unique _ _ _ hrep (B.laneState_rel s1' s2' l hR')

/-! ### 3. Universal Functorial Transfer of ALL 51 Laws -/

theorem transfer_law_1 (h : Law_1 S1) : Law_1 S2 := by
  intro s2 hr2 l
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  obtain ⟨h1, h2, h3, h4, h5, h6, h7⟩ := h s1 hr1 l
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro a
    rw [← B.laneLog_eq _ _ l hR, ← B.laneLog_eq _ _ l (B.applyLaneStep_rel _ _ l a hR).1]
    exact h1 a
  · intro l2 a hne
    rw [← B.laneLog_eq _ _ l hR, ← B.laneLog_eq _ _ l (B.applyLaneStep_rel _ _ l2 a hR).1]
    exact h2 l2 a hne
  · intro rid tr
    rw [← B.laneLog_eq _ _ l hR, ← B.laneLog_eq _ _ l (B.stepReaction_rel _ _ l rid tr hR).1]
    exact h3 rid tr
  · intro l2 p b
    rw [← B.laneLog_eq _ _ l hR, ← B.laneLog_eq _ _ l (B.blobPut_rel _ _ l2 p b hR).1]
    exact h4 l2 p b
  · intro u l2 p d
    rw [← B.laneLog_eq _ _ l hR, ← B.laneLog_eq _ _ l (B.blobErase_rel _ _ u l2 p d hR)]
    exact h5 u l2 p d
  · intro p e
    rw [← B.laneLog_eq _ _ l hR, ← B.laneLog_eq _ _ l (B.emailStore_rel _ _ p e hR)]
    exact h6 p e
  · intro p
    rw [← B.laneLog_eq _ _ l hR, ← B.laneLog_eq _ _ l (B.emailErase_rel _ _ p hR)]
    exact h7 p

theorem transfer_law_2 (h : Law_2 S1) : Law_2 S2 := by
  intro s2 hr2 l a
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have hstep := B.applyLaneStep_rel s1 s2 l a hR
  have hR' := hstep.1
  have hv := congrArg Prod.fst hstep.2
  have hrc := congrArg Prod.snd hstep.2
  obtain ⟨hlog, href⟩ := h s1 hr1 l a
  refine ⟨?_, ?_⟩
  · rw [← B.laneLog_eq _ _ l hR', ← B.laneLog_eq _ _ l hR, ← hv, ← hrc]
    exact hlog
  · intro hfa
    rw [← hv] at hfa
    obtain ⟨hgov, hlim, hbp, hsw, hperm, hread⟩ := href hfa
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
    · rw [← B.laneGov_eq _ _ l hR', ← B.laneGov_eq _ _ l hR]; exact hgov
    · rw [← B.laneLimits_eq _ _ l hR', ← B.laneLimits_eq _ _ l hR]; exact hlim
    · rw [← B.laneBasePt_eq _ _ l hR', ← B.laneBasePt_eq _ _ l hR]; exact hbp
    · intro u p
      rw [← B.canSee_eq _ _ u l p hR', ← B.canSee_eq _ _ u l p hR,
          ← B.canWrite_eq _ _ u l p hR', ← B.canWrite_eq _ _ u l p hR]
      exact hsw u p
    · intro pid
      rw [← B.hasPerm_eq _ _ pid hR', ← B.hasPerm_eq _ _ pid hR]
      exact hperm pid
    · intro u p idx
      rw [← B.readPart_eq _ _ u l p idx hR', ← B.readPart_eq _ _ u l p idx hR]
      exact hread u p idx

theorem transfer_law_3a (h : Law_3 S1) :
    ∀ s2, Reachable S2 s2 → ∀ l a,
      let loc := S2.stepLaneLocal a.edition (S2.laneState s2 l) (S2.basePolicyAt s2 a.basePt) a
      let wrd := S2.applyLaneStep s2 l a
      S2.laneState wrd.1 l = loc.1 ∧ wrd.2.1 = loc.2.1 ∧ wrd.2.2 = loc.2.2 := by
  intro s2 hr2 l a
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  obtain ⟨hloc1, hv1, hrc1⟩ := h.1 s1 hr1 l a
  have hstep := B.applyLaneStep_rel s1 s2 l a hR
  have hloc := B.stepLaneLocal_rel a.edition _ _ (S1.basePolicyAt s1 a.basePt) a
    (B.laneState_rel s1 s2 l hR)
  have hbp := B.basePolicyAt_eq s1 s2 a.basePt hR
  refine ⟨?_, ?_, ?_⟩
  · rw [← hbp]
    have h1 := B.laneState_rel _ _ l hstep.1
    rw [hloc1] at h1
    exact B.RL_right_unique _ _ _ h1 hloc.1
  · rw [← hbp, ← congrArg Prod.fst hstep.2, ← congrArg Prod.fst hloc.2]
    exact hv1
  · rw [← hbp, ← congrArg Prod.snd hstep.2, ← congrArg Prod.snd hloc.2]
    exact hrc1

theorem transfer_law_3 (h : Law_3 S1) : Law_3 S2 := by
  have h3a := B.transfer_law_3a h
  refine ⟨h3a, ?_, ?_⟩
  · intro s2 hr2 l1 l2 a1 a2 hne h1b h2b
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    have hR1 := (B.applyLaneStep_rel s1 s2 l1 a1 hR).1
    have hR12 := (B.applyLaneStep_rel _ _ l2 a2 hR1).1
    have hR2 := (B.applyLaneStep_rel s1 s2 l2 a2 hR).1
    have hR21 := (B.applyLaneStep_rel _ _ l1 a1 hR2).1
    obtain ⟨hst1, hst2, hlg1, hlg2⟩ := h.2.1 s1 hr1 l1 l2 a1 a2 hne h1b h2b
    refine ⟨?_, ?_, ?_, ?_⟩
    · have hl := B.laneState_rel _ _ l1 hR12
      rw [hst1] at hl
      exact B.RL_right_unique _ _ _ hl (B.laneState_rel _ _ l1 hR21)
    · have hl := B.laneState_rel _ _ l2 hR12
      rw [hst2] at hl
      exact B.RL_right_unique _ _ _ hl (B.laneState_rel _ _ l2 hR21)
    · rw [← B.laneLog_eq _ _ l1 hR12, ← B.laneLog_eq _ _ l1 hR21]; exact hlg1
    · rw [← B.laneLog_eq _ _ l2 hR12, ← B.laneLog_eq _ _ l2 hR21]; exact hlg2
  · intro s2a s2b hra hrb l a hls hbp
    obtain ⟨_, hva, hrca⟩ := h3a s2a hra l a
    obtain ⟨_, hvb, hrcb⟩ := h3a s2b hrb l a
    apply Prod.ext
    · rw [hva, hvb, hls, hbp]
    · rw [hrca, hrcb, hls, hbp]

theorem transfer_law_4 (h : Law_4 S1) : Law_4 S2 := by
  intro s2 hr2 l
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  exact B.replay_eq_laneState hR hR l (h s1 hr1 l)

theorem transfer_law_5 (h : Law_5 S1) : Law_5 S2 := by
  intro s2 hr2 l raw aid t ed tok
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have h1 := h s1 hr1 l raw aid t ed tok
  rw [B.doorStamp_eq s1 s2 l raw aid t ed tok hR] at h1
  refine ⟨h1.1, h1.2.1, h1.2.2.1, h1.2.2.2.1, ?_⟩
  intro vp'
  have h2 := h1.2.2.2.2 vp'
  rw [B.doorStamp_eq s1 s2 l { raw with versionParts := vp' } aid t ed tok hR] at h2
  exact h2

theorem transfer_law_6 (h : Law_6 S1) : Law_6 S2 := by
  intro s2 hr2 l a_old a_new hbp1 hgt
  dsimp only
  intro hbp2
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have hstep1 := B.applyLaneStep_rel s1 s2 l a_old hR
  have hstep2 := B.applyLaneStep_rel _ _ l a_new hstep1.1
  have hbp1' : a_old.basePt ≤ (S1.laneLog s1 baseLane).length := by
    rw [B.laneLog_eq s1 s2 baseLane hR]; exact hbp1
  have hbp2' : a_new.basePt ≤ (S1.laneLog (S1.applyLaneStep s1 l a_old).1 baseLane).length := by
    rw [B.laneLog_eq _ _ baseLane hstep1.1]; exact hbp2
  obtain ⟨hrep, hmem⟩ := h s1 hr1 l a_old a_new hbp1' hgt hbp2'
  refine ⟨B.replay_eq_laneState hstep2.1 hstep2.1 l hrep, ?_⟩
  rw [← B.laneLog_eq _ _ l hstep2.1, ← congrArg Prod.fst hstep1.2]
  exact hmem

theorem transfer_law_7 (h : Law_7 S1) : Law_7 S2 := by
  intro s2 hr2 l a
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  rw [← B.laneBasePt_eq _ _ l hR, ← B.laneBasePt_eq _ _ l (B.applyLaneStep_rel _ _ l a hR).1]
  exact h s1 hr1 l a

theorem transfer_law_8 (h3 : Law_3 S1) : Law_8 S2 := by
  have h3_2 := B.transfer_law_3 h3
  intro s2a s2b hra hrb l a hls hbp
  exact congrArg Prod.fst (h3_2.2.2 s2a s2b hra hrb l a hls hbp)

theorem transfer_law_9 (h : Law_9 S1) : Law_9 S2 := by
  intro s2 hr2 a p hne hp
  dsimp only
  intro bp
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have hR' := (B.applyLaneStep_rel s1 s2 baseLane a hR).1
  rw [← B.basePolicyAt_eq _ _ bp hR', ← B.basePolicyAt_eq _ _ bp hR]
  exact h s1 hr1 a p hne hp bp

theorem transfer_law_10 (h : Law_10 S1) : Law_10 S2 := by
  intro s2 hr2 l a part rid prog voices hpay
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have ⟨h1, h2⟩ := h s1 hr1 l a part rid prog voices hpay
  rw [← B.verdict_eq hR l a, ← B.basePolicyAt_eq s1 s2 a.basePt hR]
  exact ⟨h1, h2⟩

theorem transfer_law_11 (h : Law_11 S1) : Law_11 S2 := by
  unfold Law_11 at h ⊢
  rw [← B.runVM_eq, ← B.editionOpCost_eq]; exact h

theorem transfer_law_12 (h : Law_12 S1) : Law_12 S2 := by
  unfold Law_12 at h ⊢
  rw [← B.runVM_eq]; exact h

theorem transfer_law_13 (h : Law_13 S1) : Law_13 S2 := by
  constructor
  · intro s2 hr2 l aRule rid p prog lperm a hpay
    dsimp only
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    have hR' := (B.applyLaneStep_rel s1 s2 l aRule hR).1
    rw [← B.verdict_eq hR l a, ← B.verdict_eq hR' l a]
    exact h.1 s1 hr1 l aRule rid p prog lperm a hpay
  · intro s2 hr2 l p_sec p_rule a_sec a hsec ha hcond hrep
    dsimp only
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    have hR' := (B.applyLaneStep_rel s1 s2 l a_sec hR).1
    rw [← B.canSee_eq s1 s2 a.raw.sender l p_sec hR] at hcond
    have hrep1 : match a.raw.payload with
        | .writeFact _ _ _ _ none => True
        | _ => S1.canSee s1 a.raw.sender l p_rule = false := by
      cases hp : a.raw.payload with
      | writeFact p e k rv r =>
          cases r with
          | none => trivial
          | some tid =>
              rw [hp] at hrep
              rw [B.canSee_eq s1 s2 a.raw.sender l p_rule hR]
              exact hrep
      | _ =>
          rw [hp] at hrep
          rw [B.canSee_eq s1 s2 a.raw.sender l p_rule hR]
          exact hrep
    rw [← B.verdict_eq hR' l a, ← B.verdict_eq hR l a]
    exact h.2 s1 hr1 l p_sec p_rule a_sec a hsec ha hcond hrep1

theorem transfer_law_14 (h : Law_14 S1) : Law_14 S2 := by
  intro s2 hr2 l aFold idxId p prog lperm hpay
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have hR' := (B.applyLaneStep_rel s1 s2 l aFold hR).1
  obtain ⟨h1, h2⟩ := h s1 hr1 l aFold idxId p prog lperm hpay
  refine ⟨?_, ?_⟩
  · intro a pW hpW
    rw [← B.verdict_eq hR' l a, ← B.verdict_eq hR l a]
    exact h1 a pW hpW
  · intro p2 idx2 hne
    rw [← B.indexIsStale_eq _ _ l p2 idx2 hR', ← B.indexIsStale_eq _ _ l p2 idx2 hR]
    exact h2 p2 idx2 hne

theorem transfer_law_15 (h : Law_15 S1) : Law_15 S2 := by
  intro s2 hr2 l a p intentId val hpay hacc
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  rw [← B.verdict_eq hR l a] at hacc
  rw [← B.hasAcceptedIntent_iff hR l intentId]
  exact h s1 hr1 l a p intentId val hpay hacc

theorem transfer_law_16 (h : Law_16 S1) : Law_16 S2 := by
  intro s2 hr2 l pid w hmem
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  rw [← B.laneGov_eq s1 s2 l hR] at hmem
  obtain ⟨h1, h2⟩ := h s1 hr1 l pid w hmem
  refine ⟨?_, ?_⟩
  · intro hb
    obtain ⟨k, hk⟩ := h1 hb
    exact ⟨k, by rw [← B.ownerHasKey_eq s1 s2 pid k hR]; exact hk⟩
  · intro hne
    rw [← B.genesisCfg_eq s1 s2 hR] at hne
    rw [← B.hasSignedIn_eq s1 s2 pid hR]
    exact h2 hne

theorem transfer_law_17 (h : Law_17 S1) : Law_17 S2 := by
  intro s2 hr2 l a act voices hpay hfive hacc
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  rw [← B.verdict_eq hR l a] at hacc
  rw [← B.laneGov_eq s1 s2 l hR]
  exact h s1 hr1 l a act voices hpay hfive hacc

theorem transfer_law_18 (h : Law_18 S1) : Law_18 S2 := by
  intro s2 hr2 l hne
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  rw [← B.laneGov_eq s1 s2 l hR] at hne ⊢
  exact h s1 hr1 l hne

theorem transfer_law_19 (h : Law_19 S1) : Law_19 S2 := by
  intro s2 hr2 l aLim lim voices a hpay hrec
  dsimp only
  intro hacc
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have hR' := (B.applyLaneStep_rel s1 s2 l aLim hR).1
  rw [← B.verdict_eq hR l a] at hacc
  rw [← B.verdict_eq hR' l a]
  exact h s1 hr1 l aLim lim voices a hpay hrec hacc

theorem transfer_law_20 (h : Law_20 S1) : Law_20 S2 := by
  constructor
  · intro s2 hr2
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.laneGov_eq s1 s2 baseLane hR]
    exact h.1 s1 hr1
  · intro s2 hr2 l hcl
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.laneGov_eq s1 s2 l hR] at hcl
    obtain ⟨h1, h2⟩ := h.2 s1 hr1 l hcl
    refine ⟨?_, ?_⟩
    · intro a p hp
      rw [← B.verdict_eq hR l a]
      exact h1 a p hp
    · intro u p idx hsee
      rw [← B.canSee_eq s1 s2 u l p hR] at hsee
      rw [← B.readPart_eq s1 s2 u l p idx hR]
      exact h2 u p idx hsee

theorem transfer_law_21 (h : Law_21 S1) : Law_21 S2 := by
  refine ⟨?_, ?_, ?_⟩
  · intro p0 k0
    rw [← B.laneGov_eq _ _ baseLane (B.deploy_rel p0 k0)]
    exact h.1 p0 k0
  · intro s2 hr2 l a cfg voices hpay hacc
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.verdict_eq hR l a] at hacc
    rw [← B.laneGov_eq s1 s2 l hR]
    exact h.2.1 s1 hr1 l a cfg voices hpay hacc
  · intro s2 hr2 l a target projT voices hpay hacc
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    have hR' := (B.applyLaneStep_rel s1 s2 l a hR).1
    rw [← B.verdict_eq hR l a] at hacc
    rw [← B.laneGov_eq s1 s2 l hR, ← B.laneGov_eq _ _ l hR']
    exact h.2.2 s1 hr1 l a target projT voices hpay hacc

theorem transfer_law_22 (h : Law_22 S1) : Law_22 S2 := by
  intro s2 hr2 a part rid prog w voices hpay hacc
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  rw [← B.verdict_eq hR baseLane a] at hacc
  rw [← B.laneGov_eq s1 s2 baseLane hR, ← B.basePolicyAt_eq s1 s2 a.basePt hR]
  exact h s1 hr1 a part rid prog w voices hpay hacc

theorem transfer_law_23 (h : Law_23 S1) : Law_23 S2 := by
  constructor
  · intro p0 k0
    have hR := B.deploy_rel p0 k0
    rw [← B.laneGov_eq _ _ baseLane hR, ← B.ownerHasKey_eq _ _ p0 k0 hR]
    exact h.1 p0 k0
  · intro s2 hr2
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    obtain ⟨h1, h2⟩ := h.2 s1 hr1
    refine ⟨?_, ?_⟩
    · intro pid hp
      rw [← B.hasPerm_eq s1 s2 pid hR] at hp
      rw [← B.permHolder_eq s1 s2 pid hR]
      exact h1 pid hp
    · intro l p
      rw [← B.canSee_eq s1 s2 .system l p hR, ← B.canWrite_eq s1 s2 .system l p hR]
      exact h2 l p

theorem transfer_law_24 (h : Law_24 S1) : Law_24 S2 := by
  intro s2 hr2 l a spec hpay hacc
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  rw [← B.verdict_eq hR l a] at hacc
  obtain ⟨hg, hr⟩ := h s1 hr1 l a spec hpay hacc
  exact ⟨hg, (B.holdsRights_iff hR spec.giver l spec.part spec.rights).mp hr⟩

theorem transfer_law_25 (h : Law_25 S1) : Law_25 S2 := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro s2 hr2 l a spec hpay hnp hg
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.verdict_eq hR l a]
    exact h.1 s1 hr1 l a spec hpay hnp hg
  · intro s2 hr2 l a spec usedPid hpay hu hkind hg
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.permKind_eq s1 s2 usedPid hR] at hkind
    rw [← B.verdict_eq hR l a]
    exact h.2.1 s1 hr1 l a spec usedPid hpay hu hkind hg
  · intro s2 hr2 pid hp hkind
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.hasPerm_eq s1 s2 pid hR] at hp
    rw [← B.permKind_eq s1 s2 pid hR] at hkind
    obtain ⟨par, hpar, hparp⟩ := h.2.2.1 s1 hr1 pid hp hkind
    exact ⟨par, by rw [← B.permParent_eq s1 s2 pid hR]; exact hpar,
                by rw [← B.hasPerm_eq s1 s2 par hR]; exact hparp⟩
  · intro s2 hr2 l a usedPid targetPid hpay hu hkind hcond
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.permKind_eq s1 s2 usedPid hR] at hkind
    rw [← B.permParent_eq s1 s2 usedPid hR] at hcond
    rw [← B.verdict_eq hR l a]
    exact h.2.2.2 s1 hr1 l a usedPid targetPid hpay hu hkind hcond

theorem transfer_law_26 (h : Law_26 S1) : Law_26 S2 := by
  constructor
  · intro s2 hr2 pid hp
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.hasPerm_eq s1 s2 pid hR] at hp
    rw [← B.permGiver_eq s1 s2 pid hR]
    exact h.1 s1 hr1 pid hp
  · intro s2 hr2 l a giverPid givePid p hpay hne hp hkind hhold
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    have hR' := (B.applyLaneStep_rel s1 s2 l a hR).1
    rw [← B.hasPerm_eq s1 s2 givePid hR] at hp
    rw [← B.permKind_eq s1 s2 givePid hR] at hkind
    rw [← B.permHolder_eq s1 s2 givePid hR] at hhold
    rw [← B.hasPerm_eq _ _ givePid hR']
    exact h.2 s1 hr1 l a giverPid givePid p hpay hne hp hkind hhold

theorem transfer_law_27 (h : Law_27 S1) : Law_27 S2 := by
  intro s2 hr2 l a target givePid hpay hp hkind hhold
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have hR' := (B.applyLaneStep_rel s1 s2 l a hR).1
  rw [← B.hasPerm_eq s1 s2 givePid hR] at hp
  rw [← B.permKind_eq s1 s2 givePid hR] at hkind
  rw [← B.permHolder_eq s1 s2 givePid hR] at hhold
  rw [← B.hasPerm_eq _ _ givePid hR']
  exact h s1 hr1 l a target givePid hpay hp hkind hhold

theorem transfer_law_28 (h : Law_28 S1) : Law_28 S2 := by
  intro s2 hr2 l a ownerPid permId hsend hpay hown hp hlane hc hu hauth hst hby hopt
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have hR' := (B.applyLaneStep_rel s1 s2 l a hR).1
  rw [← B.laneGov_eq s1 s2 l hR] at hown
  rw [← B.hasPerm_eq s1 s2 permId hR] at hp
  rw [← B.permLane_eq s1 s2 permId hR] at hlane
  have hauth1 : ∀ auth, a.raw.auth = some auth →
      S1.isActiveVerifier s1 a.basePt auth.verifier = true := by
    intro auth ha
    rw [B.isActiveVerifier_eq s1 s2 a.basePt auth.verifier hR]
    exact hauth auth ha
  rw [← B.ceilings_eq] at hst hby
  rw [← B.basePolicyAt_eq s1 s2 a.basePt hR] at hopt
  obtain ⟨hacc, hgone⟩ :=
    h s1 hr1 l a ownerPid permId hsend hpay hown hp hlane hc hu hauth1 hst hby hopt
  exact ⟨by rw [← B.verdict_eq hR l a]; exact hacc,
         by rw [← B.hasPerm_eq _ _ permId hR']; exact hgone⟩

theorem transfer_law_29 (h : Law_29 S1) : Law_29 S2 := by
  intro s2 hr2 l a spec hpay hacc
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have hR' := (B.applyLaneStep_rel s1 s2 l a hR).1
  rw [← B.verdict_eq hR l a] at hacc
  obtain ⟨h1, h2⟩ := h s1 hr1 l a spec hpay hacc
  refine ⟨?_, ?_⟩
  · intro hr hs
    rw [← B.canSee_eq s1 s2 spec.holder l spec.part hR] at hs
    rw [← B.canSee_eq _ _ spec.holder l spec.part hR']
    exact h1 hr hs
  · intro hr hw
    rw [← B.canWrite_eq s1 s2 spec.holder l spec.part hR] at hw
    rw [← B.canWrite_eq _ _ spec.holder l spec.part hR']
    exact h2 hr hw

theorem transfer_law_30 (h : Law_30 S1) : Law_30 S2 := by
  intro s2 hr2 l a auth ha hv
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  rw [← B.isActiveVerifier_eq s1 s2 a.basePt auth.verifier hR] at hv
  rw [← B.verdict_eq hR l a]
  exact h s1 hr1 l a auth ha hv

theorem transfer_law_31 (h : Law_31 S1) : Law_31 S2 := by
  intro s2 hr2 l raw aid t ed tok1 tok2
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  rw [← B.doorStamp_eq s1 s2 l raw aid t ed tok1 hR,
      ← B.doorStamp_eq s1 s2 l raw aid t ed tok2 hR]
  exact h s1 hr1 l raw aid t ed tok1 tok2

theorem transfer_law_32 (h : Law_32 S1) : Law_32 S2 := by
  constructor
  · intro s2 hr2 l a act voices hcond hpay hfive hacc
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.basePolicyAt_eq s1 s2 a.basePt hR] at hcond
    rw [← B.verdict_eq hR l a] at hacc
    obtain ⟨pid, sig, hmem, hkey, hvs⟩ := h.1 s1 hr1 l a act voices hcond hpay hfive hacc
    exact ⟨pid, sig, hmem,
           by rw [← B.basePolicyAt_eq s1 s2 a.basePt hR]; exact hkey,
           by rw [← B.crypto_eq]; exact hvs⟩
  · intro s2 hr2 l a p hne hopt hp
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.basePolicyAt_eq s1 s2 a.basePt hR] at hopt
    rw [← B.verdict_eq hR l a, ← B.verdict_eq hR l _]
    exact h.2 s1 hr1 l a p hne hopt hp

theorem transfer_law_33 (h : Law_33 S1) : Law_33 S2 := by
  intro s2 hr2 l a act pid s1k s2k rest hk1 hk2 hv1 hv2 hpay
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  rw [← B.basePolicyAt_eq s1 s2 a.basePt hR] at hk1 hk2
  rw [← B.crypto_eq] at hv1 hv2
  rw [← B.verdict_eq hR l a, ← B.verdict_eq hR l _]
  exact h s1 hr1 l a act pid s1k s2k rest hk1 hk2 hv1 hv2 hpay

theorem transfer_law_34 (h : Law_34 S1) : Law_34 S2 := by
  intro s2 hr2 l a p1 p2 u idx hne hp
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have hR' := (B.applyLaneStep_rel s1 s2 l a hR).1
  rw [← B.readPart_eq _ _ u l p2 idx hR', ← B.readPart_eq s1 s2 u l p2 idx hR]
  exact h s1 hr1 l a p1 p2 u idx hne hp

theorem transfer_law_35 (h : Law_35 S1) : Law_35 S2 := by
  intro s2 hr2 l p u1 u2 idx hs1 hs2 hpar
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  rw [← B.canSee_eq s1 s2 u1 l p hR] at hs1
  rw [← B.canSee_eq s1 s2 u2 l p hR] at hs2
  have hpar1 : ∀ par, S1.parentLayer s1 l = some par →
      S1.canSee s1 u1 par p = S1.canSee s1 u2 par p := by
    intro par hp
    rw [B.parentLayer_eq s1 s2 l hR] at hp
    rw [B.canSee_eq s1 s2 u1 par p hR, B.canSee_eq s1 s2 u2 par p hR]
    exact hpar par hp
  rw [← B.readPart_eq s1 s2 u1 l p idx hR, ← B.readPart_eq s1 s2 u2 l p idx hR]
  exact h s1 hr1 l p u1 u2 idx hs1 hs2 hpar1

theorem transfer_law_36 (h : Law_36 S1) : Law_36 S2 := by
  intro s2 hr2 l u p_sec p_pub a_sec idx idxId hne hns hp
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have hR' := (B.applyLaneStep_rel s1 s2 l a_sec hR).1
  rw [← B.canSee_eq s1 s2 u l p_sec hR] at hns
  obtain ⟨h1, h2, h3⟩ := h s1 hr1 l u p_sec p_pub a_sec idx idxId hne hns hp
  exact ⟨by rw [← B.readPart_eq _ _ u l p_pub idx hR', ← B.readPart_eq _ _ u l p_pub idx hR]; exact h1,
         by rw [← B.partyCount_eq _ _ u l p_pub hR', ← B.partyCount_eq _ _ u l p_pub hR]; exact h2,
         by rw [← B.indexIsStale_eq _ _ l p_pub idxId hR', ← B.indexIsStale_eq _ _ l p_pub idxId hR]; exact h3⟩

theorem transfer_law_37 (h : Law_37 S1) : Law_37 S2 := by
  constructor
  · intro s2 hr2 u l p idx hsome
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.readPart_eq s1 s2 u l p idx hR] at hsome
    rw [← B.canSee_eq s1 s2 u l p hR]
    exact h.1 s1 hr1 u l p idx hsome
  · intro s2 hr2 u l par p a_par idx hpar hns hp
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    have hR' := (B.applyLaneStep_rel s1 s2 par a_par hR).1
    rw [← B.parentLayer_eq s1 s2 l hR] at hpar
    rw [← B.canSee_eq s1 s2 u par p hR] at hns
    rw [← B.readPart_eq _ _ u l p idx hR', ← B.readPart_eq s1 s2 u l p idx hR]
    exact h.2 s1 hr1 u l par p a_par idx hpar hns hp

theorem transfer_law_38 (h : Law_38 S1) : Law_38 S2 := by
  intro s2 hr2 u l par p e k a_par v_par hpar hsl hsp hpay hrd
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have hR' := (B.applyLaneStep_rel s1 s2 par a_par hR).1
  rw [← B.parentLayer_eq s1 s2 l hR] at hpar
  rw [← B.canSee_eq s1 s2 u l p hR] at hsl
  rw [← B.canSee_eq s1 s2 u par p hR] at hsp
  rw [← B.readPart_eq s1 s2 u l p none hR] at hrd
  rw [← B.readPart_eq _ _ u l p none hR']
  exact h s1 hr1 u l par p e k a_par v_par hpar hsl hsp hpay hrd

theorem transfer_law_39 (h : Law_39 S1) : Law_39 S2 := by
  constructor
  · intro s2 hr2 l a p e k rv tid hpay hns
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.canSee_eq s1 s2 a.raw.sender l p hR] at hns
    rw [← B.verdict_eq hR l a]
    exact h.1 s1 hr1 l a p e k rv tid hpay hns
  · intro s2 hr2 l a p e k rv rep u hpay hacc
    dsimp only
    intro hsee
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    have hR' := (B.applyLaneStep_rel s1 s2 l a hR).1
    rw [← B.verdict_eq hR l a] at hacc
    rw [← B.canSee_eq _ _ u l p hR'] at hsee
    rw [← B.readPart_eq _ _ u l p none hR']
    exact h.2 s1 hr1 l a p e k rv rep u hpay hacc hsee

theorem transfer_law_40 (h : Law_40 S1) : Law_40 S2 := by
  constructor
  · intro s2 hr2 u l aid rcpt hread
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.readRefused_eq s1 s2 u l aid hR] at hread
    rw [← B.laneGov_eq s1 s2 l hR]
    exact h.1 s1 hr1 u l aid rcpt hread
  · intro s2 hr2 l p_sec p_pub a_sec a_u hne hns hsec hu
    dsimp only
    intro href
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    have hR' := (B.applyLaneStep_rel s1 s2 l a_sec hR).1
    rw [← B.canSee_eq s1 s2 a_u.raw.sender l p_sec hR] at hns
    rw [← B.verdict_eq hR l a_u] at href
    rw [← B.receipt_eq hR' l a_u, ← B.receipt_eq hR l a_u]
    exact h.2 s1 hr1 l p_sec p_pub a_sec a_u hne hns hsec hu href

theorem transfer_law_41 (h : Law_41 S1) : Law_41 S2 := by
  intro s2 hr2 l rid tr em hem
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  rw [← (B.stepReaction_rel s1 s2 l rid tr hR).2] at hem
  exact h s1 hr1 l rid tr em hem

theorem transfer_law_42 (h : Law_42 S1) : Law_42 S2 := by
  refine ⟨?_, ?_, ?_⟩
  · intro s2 hr2 l rid tr s2' em hsr
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    have hrel := B.stepReaction_rel s1 s2 l rid tr hR
    have hs2' : (S2.stepReaction s2 l rid tr).1 = s2' := congrArg Prod.fst hsr
    have hem2 : (S2.stepReaction s2 l rid tr).2 = some em := congrArg Prod.snd hsr
    have hR' : B.R (S1.stepReaction s1 l rid tr).1 s2' := hs2' ▸ hrel.1
    have hsr1 : S1.stepReaction s1 l rid tr = ((S1.stepReaction s1 l rid tr).1, some em) := by
      apply Prod.ext
      · rfl
      · rw [hrel.2, hem2]
    obtain ⟨hc, hdedup⟩ := h.1 s1 hr1 l rid tr _ em hsr1
    exact ⟨hc, by rw [← (B.stepReaction_rel _ s2' l rid tr hR').2]; exact hdedup⟩
  · intro s2 hr2 l a pid hs hacc
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.verdict_eq hR l a] at hacc
    exact h.2.1 s1 hr1 l a pid hs hacc
  · intro s2 hr2 l rid tr em pid hem hu
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← (B.stepReaction_rel s1 s2 l rid tr hR).2] at hem
    rw [← B.hasPerm_eq s1 s2 pid hR]
    exact h.2.2 s1 hr1 l rid tr em pid hem hu

theorem transfer_law_43 (h : Law_43 S1) : Law_43 S2 := by
  intro s2 hr2 l a p1 p2 who hne hp
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have hR' := (B.applyLaneStep_rel s1 s2 l a hR).1
  rw [← B.partyCount_eq _ _ who l p2 hR', ← B.partyCount_eq s1 s2 who l p2 hR]
  exact h s1 hr1 l a p1 p2 who hne hp

theorem transfer_law_44 (h : Law_44 S1) : Law_44 S2 := by
  refine ⟨?_, ?_, ?_⟩
  · intro s2 hr2 l rid tr em c hem hc
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← (B.stepReaction_rel s1 s2 l rid tr hR).2] at hem
    rw [← B.ceilings_eq]
    exact h.1 s1 hr1 l rid tr em c hem hc
  · intro s2 hr2 l a c hc hgt
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.ceilings_eq] at hgt
    rw [← B.verdict_eq hR l a]
    exact h.2.1 s1 hr1 l a c hc hgt
  · intro s2 hr2 l p_a p_b a_other a_me hne hpne hpa hpb
    dsimp only
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    have hR' := (B.applyLaneStep_rel s1 s2 l a_other hR).1
    rw [← B.partyCount_eq _ _ a_me.raw.sender l p_b hR',
        ← B.partyCount_eq s1 s2 a_me.raw.sender l p_b hR]
    exact h.2.2 s1 hr1 l p_a p_b a_other a_me hne hpne hpa hpb

theorem transfer_law_45 (h : Law_45 S1) : Law_45 S2 := by
  constructor
  · intro s2 hr2 l rid tr em hem
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← (B.stepReaction_rel s1 s2 l rid tr hR).2] at hem
    have h1 := h.1 s1 hr1 l rid tr em hem
    cases ht : tr.raw.payload.targetPart? with
    | none => simp
    | some p_src =>
        rw [ht] at h1
        cases hp : em.raw.payload with
        | callOutIntent p d =>
            rw [hp] at h1
            obtain ⟨rel, hmem, hsrc, hnet, hsee, hperm⟩ := h1
            exact ⟨rel, by rw [← B.activeReleases_eq s1 s2 hR]; exact hmem, hsrc, hnet,
                   by rw [← B.canSee_eq s1 s2 (.person rel.grantor) l p_src hR]; exact hsee,
                   by rw [← B.hasPerm_eq s1 s2 rel.fromPerm hR]; exact hperm⟩
        | _ =>
            rw [hp] at h1
            dsimp only [ActPayload.targetPart?] at h1 ⊢
            try exact trivial
            try exact h1.imp id (fun ⟨rel, hmem, hsrc, hdst, hsee, hperm⟩ =>
              ⟨rel, by rw [← B.activeReleases_eq s1 s2 hR]; exact hmem, hsrc, hdst,
               by rw [← B.canSee_eq s1 s2 (.person rel.grantor) l p_src hR]; exact hsee,
               by rw [← B.hasPerm_eq s1 s2 rel.fromPerm hR]; exact hperm⟩)
  · intro s2 hr2 l a aRel pid p e k rv rel hs hp hrel
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    have hR' := (B.applyLaneStep_rel s1 s2 l aRel hR).1
    rw [← B.verdict_eq hR' l a, ← B.verdict_eq hR l a]
    exact h.2 s1 hr1 l a aRel pid p e k rv rel hs hp hrel

theorem transfer_law_46 (h : Law_46 S1) : Law_46 S2 := by
  constructor
  · intro s2 hr2 l p b
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← (B.blobPut_rel s1 s2 l p b hR).2, ← B.crypto_eq]
    exact h.1 s1 hr1 l p b
  · intro s2 hr2 u l p d hsome
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.blobRead_eq s1 s2 u l p d hR] at hsome
    rw [← B.canSee_eq s1 s2 u l p hR]
    exact h.2 s1 hr1 u l p d hsome

theorem transfer_law_47 (h : Law_47 S1) : Law_47 S2 := by
  intro s2 hr2 caller l1 p1 l2 p2 d u hne
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  have hR' := B.blobErase_rel s1 s2 caller l1 p1 d hR
  obtain ⟨h1, h2⟩ := h s1 hr1 caller l1 p1 l2 p2 d u hne
  exact ⟨by rw [← B.laneLog_eq _ _ l1 hR', ← B.laneLog_eq _ _ l1 hR]; exact h1,
         by rw [← B.blobRead_eq _ _ u l2 p2 d hR', ← B.blobRead_eq _ _ u l2 p2 d hR]; exact h2⟩

theorem transfer_law_48 (h : Law_48 S1) : Law_48 S2 := by
  intro s2 hr2 l
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  obtain ⟨hb, he⟩ := h s1 hr1 l
  refine ⟨?_, ?_⟩
  · intro caller l2 p2 d
    have hR' := B.blobErase_rel s1 s2 caller l2 p2 d hR
    obtain ⟨hlg, hrep⟩ := hb caller l2 p2 d
    exact ⟨by rw [← B.laneLog_eq _ _ l hR', ← B.laneLog_eq _ _ l hR]; exact hlg,
           B.replay_eq_laneState hR' hR l hrep⟩
  · intro pid
    have hR' := B.emailErase_rel s1 s2 pid hR
    obtain ⟨hlg, hrep⟩ := he pid
    exact ⟨by rw [← B.laneLog_eq _ _ l hR', ← B.laneLog_eq _ _ l hR]; exact hlg,
           B.replay_eq_laneState hR' hR l hrep⟩

theorem transfer_law_49 (h : Law_49 S1) : Law_49 S2 := by
  intro s2 hr2 l a hgt
  obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
  rw [← B.ceilings_eq] at hgt
  rw [← B.verdict_eq hR l a]
  exact h s1 hr1 l a hgt

theorem transfer_law_50 (h : Law_50 S1) : Law_50 S2 := by
  constructor
  · intro s2 hr2 l a lim voices hpay hacc
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.verdict_eq hR l a] at hacc
    rw [← B.laneGov_eq s1 s2 l hR, ← B.basePolicyAt_eq s1 s2 a.basePt hR]
    exact h.1 s1 hr1 l a lim voices hpay hacc
  · intro s2 hr2 l
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.laneLimits_eq s1 s2 l hR, ← B.laneBasePt_eq s1 s2 l hR,
        ← B.basePolicyAt_eq s1 s2 (S1.laneBasePt s1 l) hR]
    exact h.2 s1 hr1 l

theorem transfer_law_51 (h3 : Law_3 S1) : Law_51 S2 := by
  have h3_2 := B.transfer_law_3 h3
  intro s2a s2b hra hrb l a hls hbp _
  exact congrArg Prod.fst (h3_2.2.2 s2a s2b hra hrb l a hls hbp)

end SystemBisim

/-- **Universal Functorial Transfer Theorem I**:
    Any strong bisimulation `SystemBisim S1 S2` transfers ALL 51 Waist 1 laws
    automatically from `S1` to `S2`. -/
theorem bisim_transfers_all51 {S1 S2 : W1System} (B : SystemBisim S1 S2) (h : All51Laws S1) :
    All51Laws S2 where
  law_1  := B.transfer_law_1 h.law_1
  law_2  := B.transfer_law_2 h.law_2
  law_3  := B.transfer_law_3 h.law_3
  law_4  := B.transfer_law_4 h.law_4
  law_5  := B.transfer_law_5 h.law_5
  law_6  := B.transfer_law_6 h.law_6
  law_7  := B.transfer_law_7 h.law_7
  law_8  := B.transfer_law_8 h.law_3
  law_9  := B.transfer_law_9 h.law_9
  law_10 := B.transfer_law_10 h.law_10
  law_11 := B.transfer_law_11 h.law_11
  law_12 := B.transfer_law_12 h.law_12
  law_13 := B.transfer_law_13 h.law_13
  law_14 := B.transfer_law_14 h.law_14
  law_15 := B.transfer_law_15 h.law_15
  law_16 := B.transfer_law_16 h.law_16
  law_17 := B.transfer_law_17 h.law_17
  law_18 := B.transfer_law_18 h.law_18
  law_19 := B.transfer_law_19 h.law_19
  law_20 := B.transfer_law_20 h.law_20
  law_21 := B.transfer_law_21 h.law_21
  law_22 := B.transfer_law_22 h.law_22
  law_23 := B.transfer_law_23 h.law_23
  law_24 := B.transfer_law_24 h.law_24
  law_25 := B.transfer_law_25 h.law_25
  law_26 := B.transfer_law_26 h.law_26
  law_27 := B.transfer_law_27 h.law_27
  law_28 := B.transfer_law_28 h.law_28
  law_29 := B.transfer_law_29 h.law_29
  law_30 := B.transfer_law_30 h.law_30
  law_31 := B.transfer_law_31 h.law_31
  law_32 := B.transfer_law_32 h.law_32
  law_33 := B.transfer_law_33 h.law_33
  law_34 := B.transfer_law_34 h.law_34
  law_35 := B.transfer_law_35 h.law_35
  law_36 := B.transfer_law_36 h.law_36
  law_37 := B.transfer_law_37 h.law_37
  law_38 := B.transfer_law_38 h.law_38
  law_39 := B.transfer_law_39 h.law_39
  law_40 := B.transfer_law_40 h.law_40
  law_41 := B.transfer_law_41 h.law_41
  law_42 := B.transfer_law_42 h.law_42
  law_43 := B.transfer_law_43 h.law_43
  law_44 := B.transfer_law_44 h.law_44
  law_45 := B.transfer_law_45 h.law_45
  law_46 := B.transfer_law_46 h.law_46
  law_47 := B.transfer_law_47 h.law_47
  law_48 := B.transfer_law_48 h.law_48
  law_49 := B.transfer_law_49 h.law_49
  law_50 := B.transfer_law_50 h.law_50
  law_51 := B.transfer_law_51 h.law_3

/-! ### 4. Universal Functorial Transfer of ALL 20 Positive Witnesses (`W+1..W+20`) -/

namespace SystemBisim

variable {S1 S2 : W1System} (B : SystemBisim S1 S2)
include B

theorem transfer_w1 (h : Witness_GenesisTo3Weighted S1) : Witness_GenesisTo3Weighted S2 := by
  obtain ⟨p0, p1, p2, k0, h01, h12, h02, s1, s2, s3, hs1, hr2, hr3, hlen1, hlen2, hown3, hT3, hv1, hv2, hv3⟩ := h
  obtain ⟨t2, htr2, hR2⟩ := B.exists_right s2 hr2
  obtain ⟨t3, htr3, hR3⟩ := B.exists_right s3 hr3
  have hR1 : B.R s1 (S2.deploy p0 k0) := hs1 ▸ B.deploy_rel p0 k0
  refine ⟨p0, p1, p2, k0, h01, h12, h02, S2.deploy p0 k0, t2, t3, rfl, htr2, htr3, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [← B.laneGov_eq _ _ baseLane hR1]; exact hlen1
  · rw [← B.laneGov_eq _ _ baseLane hR2]; exact hlen2
  · rw [← B.laneGov_eq _ _ baseLane hR3]; exact hown3
  · rw [← B.laneGov_eq _ _ baseLane hR3]; exact hT3
  · rw [← B.laneGov_eq _ _ baseLane hR1]; exact hv1
  · rw [← B.laneGov_eq _ _ baseLane hR2]; exact hv2
  · rw [← B.laneGov_eq _ _ baseLane hR3]; exact hv3

theorem transfer_w2 (h : Witness_MultiKeyOneVoice S1) : Witness_MultiKeyOneVoice S2 := by
  obtain ⟨s, p0, k1, k2, hr, hne, hk1, hk2, hlen, hvw, hlt⟩ := h
  obtain ⟨t, htr, hR⟩ := B.exists_right s hr
  refine ⟨t, p0, k1, k2, htr, hne, ?_, ?_, ?_, ?_, ?_⟩
  · rw [← B.ownerHasKey_eq s t p0 k1 hR]; exact hk1
  · rw [← B.ownerHasKey_eq s t p0 k2 hR]; exact hk2
  · rw [← B.laneGov_eq s t baseLane hR]; exact hlen
  · rw [← B.laneGov_eq s t baseLane hR]; exact hvw
  · rw [← B.laneGov_eq s t baseLane hR]; exact hlt

theorem transfer_w3 (h : Witness_SilenceRecovery S1) : Witness_SilenceRecovery S2 := by
  obtain ⟨s0, sOn, sChal, sAfter, l, target, aSet, aChal, aRem, cfg, voices, vChal, projT, vRem,
    hr0, hrOn, hrChal, hoff, hsetp, hcfge, hset, hon, hown, hchalp, hchal, htime, hremp, hrem, hnotown, hval⟩ := h
  obtain ⟨t0, htr0, hR0⟩ := B.exists_right s0 hr0
  have hst1 := B.applyLaneStep_rel s0 t0 l aSet hR0
  have hsOn_eq : (S1.applyLaneStep s0 l aSet).1 = sOn := congrArg Prod.fst hset
  have hv1 : (S2.applyLaneStep t0 l aSet).2.1 = .accept := by
    rw [← congrArg Prod.fst hst1.2]; exact congrArg (fun x => x.2.1) hset
  let tOn := (S2.applyLaneStep t0 l aSet).1
  have hROn : B.R sOn tOn := hsOn_eq ▸ hst1.1
  obtain ⟨tOn', htrOn', hROn'⟩ := B.exists_right sOn hrOn
  have htrOn : Reachable S2 tOn := B.R_right_unique sOn tOn' tOn hROn' hROn ▸ htrOn'
  have hst2 := B.applyLaneStep_rel sOn tOn l aChal hROn
  have hsChal_eq : (S1.applyLaneStep sOn l aChal).1 = sChal := congrArg Prod.fst hchal
  have hv2 : (S2.applyLaneStep tOn l aChal).2.1 = .accept := by
    rw [← congrArg Prod.fst hst2.2]; exact congrArg (fun x => x.2.1) hchal
  let tChal := (S2.applyLaneStep tOn l aChal).1
  have hRChal : B.R sChal tChal := hsChal_eq ▸ hst2.1
  obtain ⟨tChal', htrChal', hRChal'⟩ := B.exists_right sChal hrChal
  have htrChal : Reachable S2 tChal := B.R_right_unique sChal tChal' tChal hRChal' hRChal ▸ htrChal'
  have hst3 := B.applyLaneStep_rel sChal tChal l aRem hRChal
  have hsAfter_eq : (S1.applyLaneStep sChal l aRem).1 = sAfter := congrArg Prod.fst hrem
  have hv3 : (S2.applyLaneStep tChal l aRem).2.1 = .accept := by
    rw [← congrArg Prod.fst hst3.2]; exact congrArg (fun x => x.2.1) hrem
  let tAfter := (S2.applyLaneStep tChal l aRem).1
  have hRAfter : B.R sAfter tAfter := hsAfter_eq ▸ hst3.1
  refine ⟨t0, tOn, tChal, tAfter, l, target, aSet, aChal, aRem, cfg, voices, vChal, projT, vRem,
    htr0, htrOn, htrChal, ?_, hsetp, hcfge, ?_, ?_, ?_, hchalp, ?_, htime, hremp, ?_, ?_, ?_⟩
  · rw [← B.laneGov_eq s0 t0 l hR0]; exact hoff
  · exact Prod.ext rfl (Prod.ext hv1 rfl)
  · rw [← B.laneGov_eq sOn tOn l hROn]; exact hon
  · rw [← B.laneGov_eq sOn tOn l hROn]; exact hown
  · exact Prod.ext rfl (Prod.ext hv2 rfl)
  · exact Prod.ext rfl (Prod.ext hv3 rfl)
  · rw [← B.laneGov_eq sAfter tAfter l hRAfter]; exact hnotown
  · rw [← B.laneGov_eq sAfter tAfter l hRAfter]; exact hval

theorem transfer_w4 (h : Witness_GiveSurvivesBorrowCascades S1) :
    Witness_GiveSurvivesBorrowCascades S2 := by
  obtain ⟨s, l, aRev, gPid, gvPid, bPid, bob, hr, h1, h2, h3, hp1, hp2, hp3, hk1, hh1, hk2, hpar,
    hpay, hacc, hg1, hg2, hg3⟩ := h
  obtain ⟨t, htr, hR⟩ := B.exists_right s hr
  have hR' := (B.applyLaneStep_rel s t l aRev hR).1
  refine ⟨t, l, aRev, gPid, gvPid, bPid, bob, htr, h1, h2, h3, ?_, ?_, ?_, ?_, ?_, ?_, ?_,
    hpay, ?_, ?_, ?_, ?_⟩
  · rw [← B.hasPerm_eq s t gPid hR]; exact hp1
  · rw [← B.hasPerm_eq s t gvPid hR]; exact hp2
  · rw [← B.hasPerm_eq s t bPid hR]; exact hp3
  · rw [← B.permKind_eq s t gvPid hR]; exact hk1
  · rw [← B.permHolder_eq s t gvPid hR]; exact hh1
  · rw [← B.permKind_eq s t bPid hR]; exact hk2
  · rw [← B.permParent_eq s t bPid hR]; exact hpar
  · rw [← B.verdict_eq hR l aRev]; exact hacc
  · rw [← B.hasPerm_eq _ _ gPid hR']; exact hg1
  · rw [← B.hasPerm_eq _ _ gvPid hR']; exact hg2
  · rw [← B.hasPerm_eq _ _ bPid hR']; exact hg3

theorem transfer_w5 (h : Witness_ThreeStateLayerHop S1) : Witness_ThreeStateLayerHop S2 := by
  obtain ⟨s, child, par, p, u, e1, e2, k, v1, rd, hr, hpar, hs1, hs2, hrd, hm1, hm2⟩ := h
  obtain ⟨t, htr, hR⟩ := B.exists_right s hr
  refine ⟨t, child, par, p, u, e1, e2, k, v1, rd, htr, ?_, ?_, ?_, ?_, hm1, hm2⟩
  · rw [← B.parentLayer_eq s t child hR]; exact hpar
  · rw [← B.canSee_eq s t u child p hR]; exact hs1
  · rw [← B.canSee_eq s t u par p hR]; exact hs2
  · rw [← B.readPart_eq s t u child p none hR]; exact hrd

theorem transfer_w6 (h : Witness_ReplacesOkAndStale S1) : Witness_ReplacesOkAndStale S2 := by
  obtain ⟨s, l, p, e, k, v1, v2, v3, aF, aS, aP1, aP2, tid, hr,
    hpF, haF, hpS, haS, hpP1, hpP2, haP1, haP2⟩ := h
  obtain ⟨t, htr, hR⟩ := B.exists_right s hr
  have hR1 := (B.applyLaneStep_rel s t l aF hR).1
  have hR2 := (B.applyLaneStep_rel _ _ l aP1 hR1).1
  refine ⟨t, l, p, e, k, v1, v2, v3, aF, aS, aP1, aP2, tid, htr, hpF, ?_, hpS, ?_, hpP1, hpP2, ?_, ?_⟩
  · rw [← B.verdict_eq hR l aF]; exact haF
  · rw [← B.verdict_eq hR1 l aS]; exact haS
  · rw [← B.verdict_eq hR1 l aP1]; exact haP1
  · rw [← B.verdict_eq hR2 l aP2]; exact haP2

theorem transfer_w7 (h : Witness_StoredRuleRefuse S1) : Witness_StoredRuleRefuse S2 := by
  obtain ⟨s, l, aW, aR, p, hr, hpW, hcW, href, hrec, hacc⟩ := h
  obtain ⟨t, htr, hR⟩ := B.exists_right s hr
  refine ⟨t, l, aW, aR, p, htr, hpW, ?_, ?_, hrec, ?_⟩
  · rw [← B.canWrite_eq s t aW.raw.sender l p hR]; exact hcW
  · rw [← B.verdict_eq hR l aW]; exact href
  · rw [← B.verdict_eq hR l aR]; exact hacc

theorem transfer_w8 (h : Witness_StaleIndexIsolation S1) : Witness_StaleIndexIsolation S2 := by
  obtain ⟨s, l, p, idx1, idx2, aW, hr, hne, hpW, hs1, hs2, hacc, hst1, hst2⟩ := h
  obtain ⟨t, htr, hR⟩ := B.exists_right s hr
  have hR' := (B.applyLaneStep_rel s t l aW hR).1
  refine ⟨t, l, p, idx1, idx2, aW, htr, hne, hpW, ?_, ?_, ?_, ?_, ?_⟩
  · rw [← B.indexIsStale_eq s t l p idx1 hR]; exact hs1
  · rw [← B.indexIsStale_eq s t l p idx2 hR]; exact hs2
  · rw [← B.verdict_eq hR l aW]; exact hacc
  · rw [← B.indexIsStale_eq _ _ l p idx1 hR']; exact hst1
  · rw [← B.indexIsStale_eq _ _ l p idx2 hR']; exact hst2

theorem transfer_w9 (h : Witness_ReactionDedupAndIFCRelease S1) :
    Witness_ReactionDedupAndIFCRelease S2 := by
  obtain ⟨s, s1, l, rid, tr, em, c, pSrc, pDst, rel, hr, hne, htp, hrel, hsrc, hdst,
    hsee, hp, hsr, hc, htp2, hdedup⟩ := h
  obtain ⟨t, htr, hR⟩ := B.exists_right s hr
  have hstep := B.stepReaction_rel s t l rid tr hR
  have hs1_eq : (S1.stepReaction s l rid tr).1 = s1 := congrArg Prod.fst hsr
  have hem_eq : (S2.stepReaction t l rid tr).2 = some em := by
    rw [← hstep.2]; exact congrArg Prod.snd hsr
  let t1 := (S2.stepReaction t l rid tr).1
  have hR1 : B.R s1 t1 := hs1_eq ▸ hstep.1
  refine ⟨t, t1, l, rid, tr, em, c, pSrc, pDst, rel, htr, hne, htp, ?_, hsrc, hdst,
    ?_, ?_, ?_, hc, htp2, ?_⟩
  · rw [← B.activeReleases_eq s t hR]; exact hrel
  · rw [← B.canSee_eq s t (.person rel.grantor) l pSrc hR]; exact hsee
  · rw [← B.hasPerm_eq s t rel.fromPerm hR]; exact hp
  · exact Prod.ext rfl hem_eq
  · rw [← (B.stepReaction_rel s1 t1 l rid tr hR1).2]; exact hdedup

theorem transfer_w10 (h : Witness_BlobIsolationAndReplay S1) :
    Witness_BlobIsolationAndReplay S2 := by
  obtain ⟨s, l1, p1, l2, p2, bytes, u1, u2, caller, hr, hne, hs1, hs2,
    hdeq, hbr1, hbr2, hbr3, hbr4, hrep⟩ := h
  obtain ⟨t, htr, hR⟩ := B.exists_right s hr
  have hp1 := B.blobPut_rel s t l1 p1 bytes hR
  have hp2 := B.blobPut_rel _ _ l2 p2 bytes hp1.1
  have he3 := B.blobErase_rel _ _ caller l1 p1 (S1.blobPut s l1 p1 bytes).2 hp2.1
  refine ⟨t, l1, p1, l2, p2, bytes, u1, u2, caller, htr, hne, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [← B.canSee_eq s t u1 l1 p1 hR]; exact hs1
  · rw [← B.canSee_eq s t u2 l2 p2 hR]; exact hs2
  · rw [← hp1.2, ← hp2.2]; exact hdeq
  · rw [← hp1.2, ← B.blobRead_eq _ _ u1 l1 p1 _ hp2.1]; exact hbr1
  · rw [← hp1.2, ← B.blobRead_eq _ _ u2 l2 p2 _ hp2.1]; exact hbr2
  · rw [← hp1.2, ← B.blobRead_eq _ _ u1 l1 p1 _ he3]; exact hbr3
  · rw [← hp1.2, ← B.blobRead_eq _ _ u2 l2 p2 _ he3]; exact hbr4
  · rw [← hp1.2]
    exact B.replay_eq_laneState he3 hp2.1 l1 hrep

theorem transfer_w11 (h : Witness_EmailEraseAndReplay S1) :
    Witness_EmailEraseAndReplay S2 := by
  obtain ⟨s, pid, email, l, hr, hread1, hread2, hrep⟩ := h
  obtain ⟨t, htr, hR⟩ := B.exists_right s hr
  have hR1 := B.emailStore_rel s t pid email hR
  have hR2 := B.emailErase_rel _ _ pid hR1
  refine ⟨t, pid, email, l, htr, ?_, ?_, ?_⟩
  · rw [← B.emailRead_eq _ _ pid hR1]; exact hread1
  · rw [← B.emailRead_eq _ _ pid hR2]; exact hread2
  · exact B.replay_eq_laneState hR2 hR l hrep

theorem transfer_w12 (h : Witness_ParametricWeightedGov S1) :
    Witness_ParametricWeightedGov S2 := by
  intro ws hnd hlen hpos hnomaj
  obtain ⟨s, T, hr, hown, hT, hv⟩ := h ws hnd hlen hpos hnomaj
  obtain ⟨t, htr, hR⟩ := B.exists_right s hr
  refine ⟨t, T, htr, ?_, ?_, ?_⟩
  · rw [← B.laneGov_eq s t baseLane hR]; exact hown
  · rw [← B.laneGov_eq s t baseLane hR]; exact hT
  · rw [← B.laneGov_eq s t baseLane hR]; exact hv

theorem transfer_w13 (h : Witness_LiveVerifierRevocationAcrossLanes S1) :
    Witness_LiveVerifierRevocationAcrossLanes S2 := by
  obtain ⟨s0, sAlt, l, vid, aRev, aProbe, auth, hr0, hrAlt, hne, hbpRev, hpay, hrevAcc,
    hgenEq, hbpAlt, hbp1, hauth, hvid, hactAlt, hact1, hpAcc, hpRef, hrep1, hrepNe⟩ := h
  obtain ⟨t0, htr0, hR0⟩ := B.exists_right s0 hr0
  obtain ⟨tAlt, htrAlt, hRAlt⟩ := B.exists_right sAlt hrAlt
  have hR1 := (B.applyLaneStep_rel s0 t0 baseLane aRev hR0).1
  have hR1A := (B.applyLaneStep_rel _ _ l aProbe hR1).1
  refine ⟨t0, tAlt, l, vid, aRev, aProbe, auth, htr0, htrAlt, hne,
    by rw [← B.laneLog_eq s0 t0 baseLane hR0]; exact hbpRev, hpay,
    by rw [← B.verdict_eq hR0 baseLane aRev]; exact hrevAcc,
    by rw [← B.genesisCfg_eq sAlt tAlt hRAlt, ← B.genesisCfg_eq _ _ hR1]; exact hgenEq,
    by rw [← B.laneLog_eq sAlt tAlt baseLane hRAlt]; exact hbpAlt,
    by rw [← B.laneLog_eq _ _ baseLane hR1]; exact hbp1,
    hauth, hvid,
    by rw [← B.isActiveVerifier_eq sAlt tAlt aProbe.basePt vid hRAlt]; exact hactAlt,
    by rw [← B.isActiveVerifier_eq _ _ aProbe.basePt vid hR1]; exact hact1,
    by rw [← B.verdict_eq hRAlt l aProbe]; exact hpAcc,
    by rw [← B.verdict_eq hR1 l aProbe]; exact hpRef,
    B.replay_eq_laneState hR1A hR1A l hrep1, ?_⟩
  rw [← B.laneActs_eq hRAlt baseLane, ← B.genesisCfg_eq sAlt tAlt hRAlt,
      ← B.laneActs_eq hR1 baseLane, ← B.genesisCfg_eq _ _ hR1, ← hgenEq]
  rw [← hgenEq] at hrepNe
  exact B.replay_singleton_reflect_ne _ _ l aProbe _ hne hrepNe

theorem transfer_w14 (h : Witness_LiveDelegateBaseRule S1) :
    Witness_LiveDelegateBaseRule S2 := by
  obtain ⟨s0, aDel, aUpd, part, del, voices, rid, prog, hr0, hpay1, hacc1, hs, hpay2, hlt, hacc2⟩ := h
  obtain ⟨t0, htr0, hR0⟩ := B.exists_right s0 hr0
  have hR1 := (B.applyLaneStep_rel s0 t0 baseLane aDel hR0).1
  refine ⟨t0, aDel, aUpd, part, del, voices, rid, prog, htr0, hpay1, ?_, hs, hpay2, ?_, ?_⟩
  · rw [← B.verdict_eq hR0 baseLane aDel]; exact hacc1
  · rw [← B.laneGov_eq _ _ baseLane hR1]; exact hlt
  · rw [← B.verdict_eq hR1 baseLane aUpd]; exact hacc2

theorem transfer_w15 (h : Witness_VMReactionReadsFactAndCallOut S1) :
    Witness_VMReactionReadsFactAndCallOut S2 := by
  obtain ⟨sA, sB, l, rid, tr, pSrc, e, k, vA, vB, rdA, rdB, sA', sB', emA, emB, dA, dB, rel, u,
    hrA, hrB, hvne, htp, hrdA, hmA, hrdB, hmB, hrelA, hrelB, hsrc, hnet,
    hseeA, hpA, hseeB, hpB, hsrA, hsrB, hpemA, hpemB, hdne, hintA, hintB⟩ := h
  obtain ⟨tA, htrA, hRA⟩ := B.exists_right sA hrA
  obtain ⟨tB, htrB, hRB⟩ := B.exists_right sB hrB
  have hstA := B.stepReaction_rel sA tA l rid tr hRA
  have hstB := B.stepReaction_rel sB tB l rid tr hRB
  have hsA'_eq : (S1.stepReaction sA l rid tr).1 = sA' := congrArg Prod.fst hsrA
  have hsB'_eq : (S1.stepReaction sB l rid tr).1 = sB' := congrArg Prod.fst hsrB
  let tA' := (S2.stepReaction tA l rid tr).1
  let tB' := (S2.stepReaction tB l rid tr).1
  have hRA' : B.R sA' tA' := hsA'_eq ▸ hstA.1
  have hRB' : B.R sB' tB' := hsB'_eq ▸ hstB.1
  have hemA2 : (S2.stepReaction tA l rid tr).2 = some emA := by
    rw [← hstA.2]; exact congrArg Prod.snd hsrA
  have hemB2 : (S2.stepReaction tB l rid tr).2 = some emB := by
    rw [← hstB.2]; exact congrArg Prod.snd hsrB
  refine ⟨tA, tB, l, rid, tr, pSrc, e, k, vA, vB, rdA, rdB, tA', tB', emA, emB, dA, dB, rel, u,
    htrA, htrB, hvne, htp, ?_, hmA, ?_, hmB, ?_, ?_, hsrc, hnet,
    ?_, ?_, ?_, ?_, Prod.ext rfl hemA2, Prod.ext rfl hemB2, hpemA, hpemB, hdne, ?_, ?_⟩
  · rw [← B.readPart_eq sA tA u l pSrc none hRA]; exact hrdA
  · rw [← B.readPart_eq sB tB u l pSrc none hRB]; exact hrdB
  · rw [← B.activeReleases_eq sA tA hRA]; exact hrelA
  · rw [← B.activeReleases_eq sB tB hRB]; exact hrelB
  · rw [← B.canSee_eq sA tA (.person rel.grantor) l pSrc hRA]; exact hseeA
  · rw [← B.hasPerm_eq sA tA rel.fromPerm hRA]; exact hpA
  · rw [← B.canSee_eq sB tB (.person rel.grantor) l pSrc hRB]; exact hseeB
  · rw [← B.hasPerm_eq sB tB rel.fromPerm hRB]; exact hpB
  · exact (B.hasAcceptedIntent_iff hRA' l emA.actId).mp hintA
  · exact (B.hasAcceptedIntent_iff hRB' l emB.actId).mp hintB

theorem transfer_w16 (h : Witness_SilenceProject5511 S1) :
    Witness_SilenceProject5511 S2 := by
  obtain ⟨s0, sChal, sAfter, p0, p1, p2, p3, aChal, aRem, vChal, projT, vRem,
    hr0, hrChal, h01, h02, h03, h12, h13, h23, hown0, hT0, hsil0,
    hchalp, hchal, htime, hremp, hrem, hnotown, hval⟩ := h
  obtain ⟨t0, htr0, hR0⟩ := B.exists_right s0 hr0
  have hst1 := B.applyLaneStep_rel s0 t0 baseLane aChal hR0
  have hsChal_eq : (S1.applyLaneStep s0 baseLane aChal).1 = sChal := congrArg Prod.fst hchal
  have hv1 : (S2.applyLaneStep t0 baseLane aChal).2.1 = .accept := by
    rw [← congrArg Prod.fst hst1.2]; exact congrArg (fun x => x.2.1) hchal
  let tChal := (S2.applyLaneStep t0 baseLane aChal).1
  have hRChal : B.R sChal tChal := hsChal_eq ▸ hst1.1
  obtain ⟨tChal', htrChal', hRChal'⟩ := B.exists_right sChal hrChal
  have htrChal : Reachable S2 tChal := B.R_right_unique sChal tChal' tChal hRChal' hRChal ▸ htrChal'
  have hst2 := B.applyLaneStep_rel sChal tChal baseLane aRem hRChal
  have hsAfter_eq : (S1.applyLaneStep sChal baseLane aRem).1 = sAfter := congrArg Prod.fst hrem
  have hv2 : (S2.applyLaneStep tChal baseLane aRem).2.1 = .accept := by
    rw [← congrArg Prod.fst hst2.2]; exact congrArg (fun x => x.2.1) hrem
  let tAfter := (S2.applyLaneStep tChal baseLane aRem).1
  have hRAfter : B.R sAfter tAfter := hsAfter_eq ▸ hst2.1
  refine ⟨t0, tChal, tAfter, p0, p1, p2, p3, aChal, aRem, vChal, projT, vRem,
    htr0, htrChal, h01, h02, h03, h12, h13, h23,
    ?_, ?_, ?_, hchalp, Prod.ext rfl (Prod.ext hv1 rfl), ?_, hremp,
    Prod.ext rfl (Prod.ext hv2 rfl), ?_, ?_⟩
  · rw [← B.laneGov_eq s0 t0 baseLane hR0]; exact hown0
  · rw [← B.laneGov_eq s0 t0 baseLane hR0]; exact hT0
  · rw [← B.laneGov_eq s0 t0 baseLane hR0]; exact hsil0
  · rw [← B.laneGov_eq s0 t0 baseLane hR0]; exact htime
  · rw [← B.laneGov_eq sAfter tAfter baseLane hRAfter]; exact hnotown
  · rw [← B.laneGov_eq sAfter tAfter baseLane hRAfter]; exact hval

theorem transfer_w17 (h : Witness_NonBaseMultiOwner S1) :
    Witness_NonBaseMultiOwner S2 := by
  obtain ⟨s, l, p1, w1, hr, hne, hlen, hmem, hpne, hv⟩ := h
  obtain ⟨t, htr, hR⟩ := B.exists_right s hr
  refine ⟨t, l, p1, w1, htr, hne, ?_, ?_, ?_, ?_⟩
  · rw [← B.laneGov_eq s t l hR]; exact hlen
  · rw [← B.laneGov_eq s t l hR]; exact hmem
  · rw [← B.genesisCfg_eq s t hR]; exact hpne
  · rw [← B.laneGov_eq s t l hR]; exact hv

theorem transfer_w18 (h : Witness_BlobRefPoPAndDigestRow S1) :
    Witness_BlobRefPoPAndDigestRow S2 := by
  obtain ⟨s, l, p, e, k, d, dBad, u, aGood, aBad, rd, hr, hne, hw, hs,
    hsg, hsb, hpg, hpb, hacc, hrd, hmem, href⟩ := h
  obtain ⟨t, htr, hR⟩ := B.exists_right s hr
  have hR' := (B.applyLaneStep_rel s t l aGood hR).1
  refine ⟨t, l, p, e, k, d, dBad, u, aGood, aBad, rd, htr, hne, ?_, ?_,
    hsg, hsb, hpg, hpb, ?_, ?_, hmem, ?_⟩
  · rw [← B.canWrite_eq s t u l p hR]; exact hw
  · rw [← B.canSee_eq s t u l p hR]; exact hs
  · rw [← B.verdict_eq hR l aGood]; exact hacc
  · rw [← B.readPart_eq _ _ u l p none hR']; exact hrd
  · rw [← B.verdict_eq hR l aBad]; exact href

theorem transfer_w19 (h : Witness_BaseGlobalRuleRefusesNonBaseWrite S1) :
    Witness_BaseGlobalRuleRefusesNonBaseWrite S2 := by
  obtain ⟨s0, sAlt, l, p, aRule, aWrite, rid, prog, voices, hr0, hrAlt, hne, hpw,
    hbpR, hpr, haccR, hgenEq, hbpAlt, hbp1, haccW, hrefW, hrep, hrepNe⟩ := h
  obtain ⟨t0, htr0, hR0⟩ := B.exists_right s0 hr0
  obtain ⟨tAlt, htrAlt, hRAlt⟩ := B.exists_right sAlt hrAlt
  have hR1 := (B.applyLaneStep_rel s0 t0 baseLane aRule hR0).1
  have hR2 := (B.applyLaneStep_rel _ _ l aWrite hR1).1
  refine ⟨t0, tAlt, l, p, aRule, aWrite, rid, prog, voices, htr0, htrAlt, hne, hpw,
    by rw [← B.laneLog_eq s0 t0 baseLane hR0]; exact hbpR, hpr,
    by rw [← B.verdict_eq hR0 baseLane aRule]; exact haccR,
    by rw [← B.genesisCfg_eq sAlt tAlt hRAlt, ← B.genesisCfg_eq _ _ hR1]; exact hgenEq,
    by rw [← B.laneLog_eq sAlt tAlt baseLane hRAlt]; exact hbpAlt,
    by rw [← B.laneLog_eq _ _ baseLane hR1]; exact hbp1,
    by rw [← B.verdict_eq hRAlt l aWrite]; exact haccW,
    by rw [← B.verdict_eq hR1 l aWrite]; exact hrefW,
    B.replay_eq_laneState hR2 hR2 l hrep, ?_⟩
  rw [← B.laneActs_eq hRAlt baseLane, ← B.genesisCfg_eq sAlt tAlt hRAlt,
      ← B.laneActs_eq hR1 baseLane, ← B.genesisCfg_eq _ _ hR1, ← hgenEq]
  rw [← hgenEq] at hrepNe
  exact B.replay_singleton_reflect_ne _ _ l aWrite _ hne hrepNe

theorem transfer_w20 (h : Witness_OptInSigLaneEnforced S1) :
    Witness_OptInSigLaneEnforced S2 := by
  obtain ⟨s0, l, aOpt, aUnsig, aSig, act, voicesOpt, pid, sig, hr0, hne, hbpO, hpo, haccO,
    hopt, hfive, hpu, hps, hbpeq, hbpU, hrefU, haccS⟩ := h
  obtain ⟨t0, htr0, hR0⟩ := B.exists_right s0 hr0
  have hR1 := (B.applyLaneStep_rel s0 t0 baseLane aOpt hR0).1
  refine ⟨t0, l, aOpt, aUnsig, aSig, act, voicesOpt, pid, sig, htr0, hne,
    by rw [← B.laneLog_eq s0 t0 baseLane hR0]; exact hbpO, hpo,
    by rw [← B.verdict_eq hR0 baseLane aOpt]; exact haccO,
    by rw [← B.isOptInSigLane_eq _ _ l hR1]; exact hopt,
    hfive, hpu, hps, hbpeq,
    by rw [← B.laneLog_eq _ _ baseLane hR1]; exact hbpU,
    by rw [← B.verdict_eq hR1 l aUnsig]; exact hrefU,
    by rw [← B.verdict_eq hR1 l aSig]; exact haccS⟩

end SystemBisim

/-- **Universal Functorial Transfer Theorem II**:
    Any strong bisimulation `SystemBisim S1 S2` transfers ALL 20 Positive
    Realizability Witnesses (`W+1..W+20`) automatically from `S1` to `S2`. -/
theorem bisim_transfers_witnesses {S1 S2 : W1System} (B : SystemBisim S1 S2)
    (h : AllWitnesses S1) : AllWitnesses S2 where
  w_genesis_to_3_weighted                 := B.transfer_w1 h.w_genesis_to_3_weighted
  w_multikey_one_voice                    := B.transfer_w2 h.w_multikey_one_voice
  w_silence_recovery                      := B.transfer_w3 h.w_silence_recovery
  w_give_survives_borrow_cascades         := B.transfer_w4 h.w_give_survives_borrow_cascades
  w_three_state_layer_hop                 := B.transfer_w5 h.w_three_state_layer_hop
  w_replaces_ok_and_stale                 := B.transfer_w6 h.w_replaces_ok_and_stale
  w_stored_rule_refuse                    := B.transfer_w7 h.w_stored_rule_refuse
  w_stale_index_isolation                 := B.transfer_w8 h.w_stale_index_isolation
  w_reaction_dedup_and_ifc_release        := B.transfer_w9 h.w_reaction_dedup_and_ifc_release
  w_blob_isolation_and_replay             := B.transfer_w10 h.w_blob_isolation_and_replay
  w_email_erase_and_replay                := B.transfer_w11 h.w_email_erase_and_replay
  w_parametric_weighted_gov               := B.transfer_w12 h.w_parametric_weighted_gov
  w_live_verifier_revocation_across_lanes := B.transfer_w13 h.w_live_verifier_revocation_across_lanes
  w_live_delegate_base_rule               := B.transfer_w14 h.w_live_delegate_base_rule
  w_vm_reaction_reads_fact_and_callout    := B.transfer_w15 h.w_vm_reaction_reads_fact_and_callout
  w_silence_project_5511                  := B.transfer_w16 h.w_silence_project_5511
  w_non_base_multi_owner                  := B.transfer_w17 h.w_non_base_multi_owner
  w_blob_ref_pop_and_digest_row           := B.transfer_w18 h.w_blob_ref_pop_and_digest_row
  w_base_global_rule_refuses_non_base     := B.transfer_w19 h.w_base_global_rule_refuses_non_base
  w_opt_in_sig_lane_enforced              := B.transfer_w20 h.w_opt_in_sig_lane_enforced

/-! ### 5. Universal Functorial Transfer of ALL 12 Adversarial Anti-Attacks (`W-1..W-12`) -/

/-- **Universal Functorial Transfer Theorem III**:
    Any strong bisimulation `SystemBisim S1 S2` transfers ALL 12 Adversarial
    Attack Immunity Theorems (`W-1..W-12`) automatically from `S1` to `S2`. -/
theorem bisim_transfers_attacks {S1 S2 : W1System} (B : SystemBisim S1 S2)
    (h : AllAntiAttacks S1) : AllAntiAttacks S2 where
  a_sybil_2step_owner_inflation := by
    intro s2 l a act voices hr2 hpay hfive hlt
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.laneGov_eq s1 s2 l hR] at hlt
    rw [← B.verdict_eq hR l a]
    exact h.a_sybil_2step_owner_inflation s1 l a act voices hr1 hpay hfive hlt
  a_multikey_solo_coup := by
    intro s2 l a act pid s1k s2k hr2 hlen hpay hfive
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.laneGov_eq s1 s2 l hR] at hlen
    rw [← B.verdict_eq hR l a]
    exact h.a_multikey_solo_coup s1 l a act pid s1k s2k hr1 hlen hpay hfive
  a_borrow_to_give_laundering := by
    intro s2 l a spec usedPid hr2 hpay hu hkind hg
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.permKind_eq s1 s2 usedPid hR] at hkind
    rw [← B.verdict_eq hR l a]
    exact h.a_borrow_to_give_laundering s1 l a spec usedPid hr1 hpay hu hkind hg
  a_borrow_ends_lender := by
    intro s2 l a usedPid parPid hr2 hpay hu hkind hpar
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.permKind_eq s1 s2 usedPid hR] at hkind
    rw [← B.permParent_eq s1 s2 usedPid hR] at hpar
    rw [← B.verdict_eq hR l a]
    exact h.a_borrow_ends_lender s1 l a usedPid parPid hr1 hpay hu hkind hpar
  a_write_only_oracle := by
    constructor
    · intro s2 l a p e k rv tid hr2 hns hpay
      obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
      rw [← B.canSee_eq s1 s2 a.raw.sender l p hR] at hns
      rw [← B.verdict_eq hR l a]
      exact h.a_write_only_oracle.1 s1 l a p e k rv tid hr1 hns hpay
    · intro s2 l p a_sec a_probe hr2 hns hne hu1 hu2 hp1 hp2
      obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
      have hR' := (B.applyLaneStep_rel s1 s2 l a_sec hR).1
      rw [← B.canSee_eq s1 s2 a_probe.raw.sender l p hR] at hns
      rw [← B.verdict_eq hR' l a_probe, ← B.verdict_eq hR l a_probe]
      exact h.a_write_only_oracle.2 s1 l p a_sec a_probe hr1 hns hne hu1 hu2 hp1 hp2
  a_cross_part_quota_probe := by
    intro s2 l pA pB aSec who hr2 hne hp
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    have hR' := (B.applyLaneStep_rel s1 s2 l aSec hR).1
    rw [← B.partyCount_eq _ _ who l pA hR', ← B.partyCount_eq s1 s2 who l pA hR]
    exact h.a_cross_part_quota_probe s1 l pA pB aSec who hr1 hne hp
  a_reaction_unreleased_leak := by
    intro s2 l rid tr em pSrc hr2 hnil htp hem
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.activeReleases_eq s1 s2 hR] at hnil
    rw [← (B.stepReaction_rel s1 s2 l rid tr hR).2] at hem
    exact h.a_reaction_unreleased_leak s1 l rid tr em pSrc hr1 hnil htp hem
  a_cross_part_blob_probe := by
    intro s2 u l p d hr2 hns
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.canSee_eq s1 s2 u l p hR] at hns
    rw [← B.blobRead_eq s1 s2 u l p d hR]
    exact h.a_cross_part_blob_probe s1 u l p d hr1 hns
  a_byte_limit_ram_bomb := by
    intro s2 l a hr2 hst hby
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.ceilings_eq] at hst hby
    rw [← B.verdict_eq hR l a]
    exact h.a_byte_limit_ram_bomb s1 l a hr1 hst hby
  a_cause_chain_bomb := by
    intro s2 l a c hr2 hc hgt
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.ceilings_eq] at hgt
    rw [← B.verdict_eq hR l a]
    exact h.a_cause_chain_bomb s1 l a c hr1 hc hgt
  a_unauth_register_key := by
    intro s2 l a targetOwner k hr2 hpay hne hno
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.laneGov_eq s1 s2 l hR] at hno
    rw [← B.verdict_eq hR l a]
    exact h.a_unauth_register_key s1 l a targetOwner k hr1 hpay hne hno
  a_unchallenged_or_early_remove_silent := by
    intro s2 l a target projT voices hr2 hpay hnc
    obtain ⟨s1, hr1, hR⟩ := B.exists_left s2 hr2
    rw [← B.laneLog_eq s1 s2 l hR, ← B.laneGov_eq s1 s2 l hR] at hnc
    rw [← B.verdict_eq hR l a]
    exact h.a_unchallenged_or_early_remove_silent s1 l a target projT voices hr1 hpay hnc

end Waist1.Unified

