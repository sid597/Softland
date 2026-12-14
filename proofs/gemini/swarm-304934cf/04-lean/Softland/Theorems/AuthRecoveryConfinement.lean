/-
  Softland Clean-Room Formal Kernel — Stage 4, Gear 4B (`Theorems/AuthRecoveryConfinement.lean`)
  Machine-checked unbounded deductive proofs and non-vacuity reachability theorems for:
    * `M27` · Self-Sovereign Credential Binding & Cross-Scope Non-Impersonation
    * `M28` · Universal Scoped Recoverability / Anti-Lockout
    * `M29` · Adversarial Artifact Confinement & Private Non-Interference
  Pure Lean 4 + Std kernel module (`autoImplicit = false`).
-/
import Softland.Model
import Softland.Falsify
import Softland.Theorems.Common

namespace Softland

/-! ## 0. Shared Placement, Event-Isolation, & Constructive `Steps` Witness Helpers -/

def streamNodeLookup (M : MatState) (ℓ : LogId) (v : NodeId) : Option NodeLocalState :=
  match mapLookup ℓ M.streams with
  | some st => mapLookup v st.nodes
  | none => none

def streamScopeLookup (M : MatState) (ℓ : LogId) (σ : ScopeId) : Option ScopeLocalState :=
  match mapLookup ℓ M.streams with
  | some st => mapLookup σ st.scopes
  | none => none

theorem nodeState_some_mem {M : MatState} {v : NodeId} {nst : NodeLocalState}
    (h : M.nodeState v = some nst) :
    ∃ st, (nst.homeLog, st) ∈ M.streams ∧ mapLookup v st.nodes = some nst := by
  unfold MatState.nodeState at h
  generalize M.streams = ms at h
  induction ms with
  | nil => simp [MatState.nodeState.go] at h
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    unfold MatState.nodeState.go at h
    cases hLook : mapLookup v st.nodes with
    | none =>
      simp only [hLook] at h
      obtain ⟨st', hMem, hN⟩ := ih h
      exact ⟨st', List.Mem.tail _ hMem, hN⟩
    | some nst0 =>
      simp only [hLook] at h
      by_cases hEq : (ℓ == nst0.homeLog) = true
      · simp only [hEq, ↓reduceIte] at h
        injection h with hNst
        subst hNst
        have hL : ℓ = nst0.homeLog := beq_iff_eq.mp hEq
        subst hL
        exact ⟨st, List.Mem.head tl, hLook⟩
      · have hF : (ℓ == nst0.homeLog) = false := Bool.eq_false_iff.mpr hEq
        simp only [hF, Bool.false_eq_true, ↓reduceIte] at h
        obtain ⟨st', hMem, hN⟩ := ih h
        exact ⟨st', List.Mem.tail _ hMem, hN⟩

theorem scopeState_some_mem {M : MatState} {σ : ScopeId} {sst : ScopeLocalState}
    (h : M.scopeState σ = some sst) :
    ∃ st, (sst.homeLog, st) ∈ M.streams ∧ mapLookup σ st.scopes = some sst := by
  unfold MatState.scopeState at h
  generalize M.streams = ms at h
  induction ms with
  | nil => simp [MatState.scopeState.go] at h
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    unfold MatState.scopeState.go at h
    cases hLook : mapLookup σ st.scopes with
    | none =>
      simp only [hLook] at h
      obtain ⟨st', hMem, hS⟩ := ih h
      exact ⟨st', List.Mem.tail _ hMem, hS⟩
    | some sst0 =>
      simp only [hLook] at h
      by_cases hEq : (ℓ == sst0.homeLog) = true
      · simp only [hEq, ↓reduceIte] at h
        injection h with hSst
        subst hSst
        have hL : ℓ = sst0.homeLog := beq_iff_eq.mp hEq
        subst hL
        exact ⟨st, List.Mem.head tl, hLook⟩
      · have hF : (ℓ == sst0.homeLog) = false := Bool.eq_false_iff.mpr hEq
        simp only [hF, Bool.false_eq_true, ↓reduceIte] at h
        obtain ⟨st', hMem, hS⟩ := ih h
        exact ⟨st', List.Mem.tail _ hMem, hS⟩

theorem nodeState_iff_placement {cfg : Config} {M : MatState} (hP : MatPlacementWF cfg M)
    (v : NodeId) (nst : NodeLocalState) :
    M.nodeState v = some nst ↔
      ∃ st, mapLookup nst.homeLog M.streams = some st ∧ mapLookup v st.nodes = some nst := by
  constructor
  · intro h
    obtain ⟨st, hMem, hN⟩ := nodeState_some_mem h
    exact ⟨st, (SortedStreams_mem_iff_lookup hP.sorted).mp hMem, hN⟩
  · intro ⟨st, hL, hN⟩
    exact nodeState_eq_of_placement hP hL hN

theorem scopeState_iff_placement {cfg : Config} {M : MatState} (hP : MatPlacementWF cfg M)
    (σ : ScopeId) (sst : ScopeLocalState) :
    M.scopeState σ = some sst ↔
      ∃ st, mapLookup sst.homeLog M.streams = some st ∧ mapLookup σ st.scopes = some sst := by
  constructor
  · intro h
    obtain ⟨st, hMem, hS⟩ := scopeState_some_mem h
    exact ⟨st, (SortedStreams_mem_iff_lookup hP.sorted).mp hMem, hS⟩
  · intro ⟨st, hL, hS⟩
    exact scopeState_eq_of_placement hP hL hS

theorem nodeState_eq_of_streamNodeLookup_eq {cfg : Config} {M1 M2 : MatState}
    (hP1 : MatPlacementWF cfg M1) (hP2 : MatPlacementWF cfg M2) {v : NodeId}
    (hEq : ∀ ℓ, streamNodeLookup M1 ℓ v = streamNodeLookup M2 ℓ v) :
    M1.nodeState v = M2.nodeState v := by
  cases h1 : M1.nodeState v with
  | some nst1 =>
    obtain ⟨st1, hL1, hN1⟩ := (nodeState_iff_placement hP1 v nst1).mp h1
    have hSL := hEq nst1.homeLog
    unfold streamNodeLookup at hSL
    simp only [hL1, hN1] at hSL
    cases hL2 : mapLookup nst1.homeLog M2.streams with
    | none => simp [hL2] at hSL
    | some st2 =>
      simp only [hL2] at hSL
      exact ((nodeState_iff_placement hP2 v nst1).mpr ⟨st2, hL2, hSL.symm⟩).symm
  | none =>
    cases h2 : M2.nodeState v with
    | none => rfl
    | some nst2 =>
      obtain ⟨st2, hL2, hN2⟩ := (nodeState_iff_placement hP2 v nst2).mp h2
      have hSL := hEq nst2.homeLog
      unfold streamNodeLookup at hSL
      simp only [hL2, hN2] at hSL
      cases hL1 : mapLookup nst2.homeLog M1.streams with
      | none => simp [hL1] at hSL
      | some st1 =>
        simp only [hL1] at hSL
        have hSome := (nodeState_iff_placement hP1 v nst2).mpr ⟨st1, hL1, hSL⟩
        rw [h1] at hSome
        cases hSome

theorem scopeState_eq_of_streamScopeLookup_eq {cfg : Config} {M1 M2 : MatState}
    (hP1 : MatPlacementWF cfg M1) (hP2 : MatPlacementWF cfg M2) {σ : ScopeId}
    (hEq : ∀ ℓ, streamScopeLookup M1 ℓ σ = streamScopeLookup M2 ℓ σ) :
    M1.scopeState σ = M2.scopeState σ := by
  cases h1 : M1.scopeState σ with
  | some sst1 =>
    obtain ⟨st1, hL1, hS1⟩ := (scopeState_iff_placement hP1 σ sst1).mp h1
    have hSL := hEq sst1.homeLog
    unfold streamScopeLookup at hSL
    simp only [hL1, hS1] at hSL
    cases hL2 : mapLookup sst1.homeLog M2.streams with
    | none => simp [hL2] at hSL
    | some st2 =>
      simp only [hL2] at hSL
      exact ((scopeState_iff_placement hP2 σ sst1).mpr ⟨st2, hL2, hSL.symm⟩).symm
  | none =>
    cases h2 : M2.scopeState σ with
    | none => rfl
    | some sst2 =>
      obtain ⟨st2, hL2, hS2⟩ := (scopeState_iff_placement hP2 σ sst2).mp h2
      have hSL := hEq sst2.homeLog
      unfold streamScopeLookup at hSL
      simp only [hL2, hS2] at hSL
      cases hL1 : mapLookup sst2.homeLog M1.streams with
      | none => simp [hL1] at hSL
      | some st1 =>
        simp only [hL1] at hSL
        have hSome := (scopeState_iff_placement hP1 σ sst2).mpr ⟨st1, hL1, hSL⟩
        rw [h1] at hSome
        cases hSome

/-- Events that do not modify `st.nodes` at `v`. -/
def EventLeavesNodeUnchanged (v : NodeId) (ev : CommittedEvent) : Prop :=
  (∀ s v' nst, ev ≠ .evInitNode s v' nst) ∧
  (∀ s, ev ≠ .evIncRecoveryEpoch s v) ∧
  (∀ s anchors, ev ≠ .evRotateAnchors s v anchors)

/-- Events that do not modify `st.scopes` at `σ`. -/
def EventLeavesScopeUnchanged (σ : ScopeId) (ev : CommittedEvent) : Prop :=
  (∀ s σ' sst, ev ≠ .evInitScope s σ' sst) ∧
  (∀ s adm rv, ev ≠ .evRecoverScope s σ adm rv) ∧
  (∀ s k val, ev ≠ .evDataWrite s σ k val) ∧
  (∀ s d art, ev ≠ .evStoreArtifact s σ d art) ∧
  (∀ s k cell art?, ev ≠ .evSetOverlay s σ k cell art?) ∧
  (∀ s k, ev ≠ .evUnoverride s σ k) ∧
  (∀ s ch cur, ev ≠ .evPublishChannel s σ ch cur) ∧
  (∀ s deps, ev ≠ .evSetDeps s σ deps) ∧
  (∀ s patch, ev ≠ .evManagePolicy s σ patch) ∧
  (∀ s lid sl, ev ≠ .evScopeLinkSlice s σ lid sl) ∧
  (∀ s lid, ev ≠ .evScopeLinkRevoke s σ lid) ∧
  (∀ s qs rid rec, ev ≠ .evInboundSubmitted s σ qs rid rec) ∧
  (∀ s qs rid nrp np, ev ≠ .evInboundClarified s σ qs rid nrp np) ∧
  (∀ s qs rid ent, ev ≠ .evInboundTriaged s σ qs rid ent) ∧
  (∀ s pid prop, ev ≠ .evProposePromo s σ pid prop) ∧
  (∀ s pid chk, ev ≠ .evRecordPromoCheck s σ pid chk) ∧
  (∀ s pid app, ev ≠ .evApprovePromo s σ pid app) ∧
  (∀ s pid bnd ac ke, ev ≠ .evCommitPromo s σ pid bnd ac ke) ∧
  (∀ s sub, ev ≠ .evSubscribeWatch s σ sub) ∧
  (∀ s sid, ev ≠ .evUnsubscribeWatch s σ sid) ∧
  (∀ s wev, ev ≠ .evWatchEmitted s σ wev) ∧
  (∀ s wid, ev ≠ .evWatchConsumed s σ wid) ∧
  (∀ s ctx, ev ≠ .evOpenFrame s σ ctx) ∧
  (∀ s iid rb tb, ev ≠ .evFrameStep s σ iid rb tb) ∧
  (∀ s iid, ev ≠ .evCloseFrame s σ iid) ∧
  (∀ s req, ev ≠ .evScopeBoundaryReq s σ req) ∧
  (∀ s rid pay, ev ≠ .evScopeBoundaryObs s σ rid pay)

/-- Events that leave `prinState cfg q`'s `authBinding` unchanged. -/
def EventLeavesAuthBindingUnchanged (q : PrincipalId) (ev : CommittedEvent) : Prop :=
  (∀ s bind pk, ev ≠ .evInitPrincipal s q bind pk) ∧
  (∀ s rules, ev ≠ .evUpdateAuthBinding s q rules) ∧
  (∀ s rules pk, ev ≠ .evRecoverPrincipal s q rules pk)

theorem applyLocal_leaves_node_unchanged (cfg : Config) (ℓ : LogId) (st : StreamState)
    (ev : CommittedEvent) {v : NodeId} (hU : EventLeavesNodeUnchanged v ev) :
    mapLookup v (applyLocal cfg ℓ st ev).nodes = mapLookup v st.nodes := by
  rcases hU with ⟨hNoInit, hNoInc, hNoRot⟩
  unfold applyLocal
  by_cases hS : (eventStream ev != ℓ) = true
  · simp [hS]
  · have hSF : (eventStream ev != ℓ) = false := Bool.eq_false_iff.mpr hS
    simp only [hSF, Bool.false_eq_true, ↓reduceIte]
    cases ev with
    | evInitNode s v' nst => exfalso; exact hNoInit s v' nst rfl
    | evIncRecoveryEpoch s v' =>
      have hNe : v ≠ v' := fun hEq => by subst hEq; exact hNoInc s rfl
      dsimp only
      cases mapLookup v' st.nodes with
      | none => rfl
      | some _ => simp [mapLookup_set_ne hNe]
    | evRotateAnchors s v' anchors =>
      have hNe : v ≠ v' := fun hEq => by subst hEq; exact hNoRot s anchors rfl
      dsimp only
      cases mapLookup v' st.nodes with
      | none => rfl
      | some _ => simp [mapLookup_set_ne hNe]
    | _ =>
      dsimp only
      repeat (first | rfl | split)

theorem applyLocal_leaves_scope_unchanged (cfg : Config) (ℓ : LogId) (st : StreamState)
    (ev : CommittedEvent) {σ : ScopeId} (hU : EventLeavesScopeUnchanged σ ev) :
    mapLookup σ (applyLocal cfg ℓ st ev).scopes = mapLookup σ st.scopes := by
  rcases hU with ⟨h0, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13,
    h14, h15, h16, h17, h18, h19, h20, h21, h22, h23, h24, h25, h26⟩
  unfold applyLocal
  by_cases hS : (eventStream ev != ℓ) = true
  · simp [hS]
  · have hSF : (eventStream ev != ℓ) = false := Bool.eq_false_iff.mpr hS
    simp only [hSF, Bool.false_eq_true, ↓reduceIte]
    cases ev with
    | evInitScope s σ' sst => exfalso; exact h0 s σ' sst rfl
    | evRecoverScope s σ' adm rv =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h1 s adm rv rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evDataWrite s σ' k val =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h2 s k val rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evStoreArtifact s σ' d art =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h3 s d art rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evSetOverlay s σ' k cell art? =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h4 s k cell art? rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evUnoverride s σ' k =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h5 s k rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evPublishChannel s σ' ch cur =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h6 s ch cur rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evSetDeps s σ' deps =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h7 s deps rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evManagePolicy s σ' patch =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h8 s patch rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evScopeLinkSlice s σ' lid sl =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h9 s lid sl rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evScopeLinkRevoke s σ' lid =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h10 s lid rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evInboundSubmitted s σ' qs rid rec =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h11 s qs rid rec rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evInboundClarified s σ' qs rid nrp np =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h12 s qs rid nrp np rfl
      dsimp only
      cases hSc : mapLookup σ' st.scopes with
      | none => rfl
      | some sst' =>
        dsimp only
        cases mapLookup (qs, rid) sst'.inbox <;> simp [mapLookup_set_ne hNe]
    | evInboundTriaged s σ' qs rid ent =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h13 s qs rid ent rfl
      dsimp only
      cases hSc : mapLookup σ' st.scopes with
      | none => rfl
      | some sst' =>
        dsimp only
        cases mapLookup (qs, rid) sst'.inbox <;> simp [mapLookup_set_ne hNe]
    | evProposePromo s σ' pid prop =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h14 s pid prop rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evRecordPromoCheck s σ' pid chk =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h15 s pid chk rfl
      dsimp only
      cases hSc : mapLookup σ' st.scopes with
      | none => rfl
      | some sst' =>
        dsimp only
        cases mapLookup pid sst'.proposals <;> simp [mapLookup_set_ne hNe]
    | evApprovePromo s σ' pid app =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h16 s pid app rfl
      dsimp only
      cases hSc : mapLookup σ' st.scopes with
      | none => rfl
      | some sst' =>
        dsimp only
        cases mapLookup pid sst'.proposals <;> simp [mapLookup_set_ne hNe]
    | evCommitPromo s σ' pid bnd ac ke =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h17 s pid bnd ac ke rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evSubscribeWatch s σ' sub =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h18 s sub rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evUnsubscribeWatch s σ' sid =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h19 s sid rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evWatchEmitted s σ' wev =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h20 s wev rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evWatchConsumed s σ' wid =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h21 s wid rfl
      dsimp only
      cases hSc : mapLookup σ' st.scopes with
      | none => rfl
      | some sst' =>
        dsimp only
        cases mapLookup wid sst'.watchEvents <;> simp [mapLookup_set_ne hNe]
    | evOpenFrame s σ' ctx =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h22 s ctx rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evFrameStep s σ' iid rb tb =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h23 s iid rb tb rfl
      dsimp only
      cases hSc : mapLookup σ' st.scopes with
      | none => rfl
      | some sst' =>
        dsimp only
        cases mapLookup iid sst'.invFrames <;> simp [mapLookup_set_ne hNe]
    | evCloseFrame s σ' iid =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h24 s iid rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evScopeBoundaryReq s σ' req =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h25 s req rfl
      dsimp only; cases mapLookup σ' st.scopes <;> simp [mapLookup_set_ne hNe]
    | evScopeBoundaryObs s σ' rid pay =>
      have hNe : σ ≠ σ' := fun h => by subst h; exact h26 s rid pay rfl
      dsimp only
      cases hSc : mapLookup σ' st.scopes with
      | none => rfl
      | some sst' =>
        dsimp only
        cases mapLookup rid sst'.boundaryReqs <;> simp [mapLookup_set_ne hNe]
    | _ =>
      dsimp only
      repeat (first | rfl | split)

theorem applyGlobal_leaves_nodeState_unchanged {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) {ev : CommittedEvent}
    (hEv : IsNonInitWellFormedEvent ev) {v : NodeId}
    (hU : EventLeavesNodeUnchanged v ev) :
    (applyGlobal cfg M (eventStream ev, ev)).nodeState v = M.nodeState v := by
  have hP' := applyGlobal_nonInit_preserves_placement cfg M ev hP hEv
  apply nodeState_eq_of_streamNodeLookup_eq hP' hP
  intro ℓ
  unfold streamNodeLookup applyGlobal
  dsimp only
  by_cases hEq : ℓ = eventStream ev
  · subst hEq
    simp only [mapLookup_streamMapSet_self]
    exact (applyLocal_leaves_node_unchanged cfg _ _ ev hU).trans (localAt_nodes_eq hP _ v)
  · rw [mapLookup_streamMapSet_ne hEq]

theorem applyGlobal_leaves_scopeState_unchanged {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) {ev : CommittedEvent}
    (hEv : IsNonInitWellFormedEvent ev) {σ : ScopeId}
    (hU : EventLeavesScopeUnchanged σ ev) :
    (applyGlobal cfg M (eventStream ev, ev)).scopeState σ = M.scopeState σ := by
  have hP' := applyGlobal_nonInit_preserves_placement cfg M ev hP hEv
  apply scopeState_eq_of_streamScopeLookup_eq hP' hP
  intro ℓ
  unfold streamScopeLookup applyGlobal
  dsimp only
  by_cases hEq : ℓ = eventStream ev
  · subst hEq
    simp only [mapLookup_streamMapSet_self]
    exact (applyLocal_leaves_scope_unchanged cfg _ _ ev hU).trans (localAt_scopes_eq hP _ σ)
  · rw [mapLookup_streamMapSet_ne hEq]

theorem applyGlobal_leaves_authBinding_unchanged (cfg : Config) (M : MatState)
    (ev : CommittedEvent) (q : PrincipalId)
    (hU : EventLeavesAuthBindingUnchanged q ev) :
    ((applyGlobal cfg M (eventStream ev, ev)).prinState cfg q).map PrinLocalState.authBinding =
      (M.prinState cfg q).map PrinLocalState.authBinding := by
  rcases hU with ⟨hNoInit, hNoUpd, hNoRec⟩
  unfold MatState.prinState applyGlobal
  dsimp only
  by_cases hEq : prinLog q = eventStream ev
  · rw [← hEq, localAt_streamMapSet_self]
    unfold applyLocal
    generalize localAt cfg M (prinLog q) = st
    by_cases hS : (eventStream ev != prinLog q) = true
    · simp [hS]
    · have hSF : (eventStream ev != prinLog q) = false := Bool.eq_false_iff.mpr hS
      simp only [hSF, Bool.false_eq_true, ↓reduceIte]
      cases ev with
      | evInitPrincipal s p bind pk =>
        have hNe : q ≠ p := fun h => by subst h; exact hNoInit s bind pk rfl
        simp [mapLookup_set_ne hNe]
      | evUpdateAuthBinding s p rules =>
        have hNe : q ≠ p := fun h => by subst h; exact hNoUpd s rules rfl
        dsimp only; cases mapLookup p st.prins <;> simp [mapLookup_set_ne hNe]
      | evRecoverPrincipal s p rules pk =>
        have hNe : q ≠ p := fun h => by subst h; exact hNoRec s rules pk rfl
        dsimp only; cases mapLookup p st.prins <;> simp [mapLookup_set_ne hNe]
      | evIncPrinNonce s p =>
        dsimp only
        cases hP : mapLookup p st.prins with
        | none => rfl
        | some pst =>
          by_cases hQP : q = p
          · subst hQP; simp [hP]
          · simp [mapLookup_set_ne hQP]
      | evSessionMinted s p tok expAt =>
        dsimp only
        cases hP : mapLookup p st.prins with
        | none => rfl
        | some pst =>
          by_cases hQP : q = p
          · subst hQP; simp [hP]
          · simp [mapLookup_set_ne hQP]
      | evLinkCoreCreated s del core =>
        cases del with
        | agent a =>
          dsimp only
          cases mapLookup a st.agents <;> rfl
        | root p =>
          dsimp only
          cases hP : mapLookup p st.prins with
          | none => rfl
          | some pst =>
            dsimp only
            by_cases hQP : q = p
            · subst hQP; simp [hP]
            · simp [mapLookup_set_ne hQP]
      | evLinkTriggerInc s del lid =>
        cases del with
        | agent a =>
          dsimp only
          cases hA : mapLookup a st.agents with
          | none => rfl
          | some ast => dsimp only; cases mapLookup lid ast.heldLinks <;> rfl
        | root p =>
          dsimp only
          cases hP : mapLookup p st.prins with
          | none => rfl
          | some pst =>
            dsimp only
            cases mapLookup lid pst.heldLinks with
            | none => rfl
            | some lc =>
              dsimp only
              by_cases hQP : q = p
              · subst hQP; simp [hP]
              · simp [mapLookup_set_ne hQP]
      | evLinkGlobalRevoked s del lid =>
        cases del with
        | agent a =>
          dsimp only
          cases hA : mapLookup a st.agents with
          | none => rfl
          | some ast => dsimp only; cases mapLookup lid ast.heldLinks <;> rfl
        | root p =>
          dsimp only
          cases hP : mapLookup p st.prins with
          | none => rfl
          | some pst =>
            dsimp only
            cases mapLookup lid pst.heldLinks with
            | none => rfl
            | some lc =>
              dsimp only
              by_cases hQP : q = p
              · subst hQP; simp [hP]
              · simp [mapLookup_set_ne hQP]
      | _ =>
        dsimp only
        repeat (first | rfl | split)
  · rw [localAt_streamMapSet_ne cfg M.streams hEq]

theorem foldEvents_leaves_nodeState_unchanged {cfg : Config} {M : MatState}
    (evs : List CommittedEvent) (hP : MatPlacementWF cfg M)
    (hNonInit : ∀ e ∈ evs, IsNonInitWellFormedEvent e)
    {v : NodeId} (hU : ∀ e ∈ evs, EventLeavesNodeUnchanged v e) :
    ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M).nodeState v =
      M.nodeState v := by
  induction evs generalizing M with
  | nil => rfl
  | cons ev rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    have hEv := hNonInit ev (List.Mem.head rest)
    have hP1 := applyGlobal_nonInit_preserves_placement cfg M ev hP hEv
    rw [ih hP1 (fun e he => hNonInit e (List.Mem.tail _ he))
               (fun e he => hU e (List.Mem.tail _ he))]
    exact applyGlobal_leaves_nodeState_unchanged hP hEv (hU ev (List.Mem.head rest))

theorem foldEvents_leaves_scopeState_unchanged {cfg : Config} {M : MatState}
    (evs : List CommittedEvent) (hP : MatPlacementWF cfg M)
    (hNonInit : ∀ e ∈ evs, IsNonInitWellFormedEvent e)
    {σ : ScopeId} (hU : ∀ e ∈ evs, EventLeavesScopeUnchanged σ e) :
    ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M).scopeState σ =
      M.scopeState σ := by
  induction evs generalizing M with
  | nil => rfl
  | cons ev rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    have hEv := hNonInit ev (List.Mem.head rest)
    have hP1 := applyGlobal_nonInit_preserves_placement cfg M ev hP hEv
    rw [ih hP1 (fun e he => hNonInit e (List.Mem.tail _ he))
               (fun e he => hU e (List.Mem.tail _ he))]
    exact applyGlobal_leaves_scopeState_unchanged hP hEv (hU ev (List.Mem.head rest))

theorem foldEvents_leaves_authBinding_unchanged (cfg : Config) (M : MatState)
    (evs : List CommittedEvent) (q : PrincipalId)
    (hU : ∀ e ∈ evs, EventLeavesAuthBindingUnchanged q e) :
    (((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M).prinState cfg q).map
      PrinLocalState.authBinding = (M.prinState cfg q).map PrinLocalState.authBinding := by
  induction evs generalizing M with
  | nil => rfl
  | cons ev rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    rw [ih _ (fun e he => hU e (List.Mem.tail _ he))]
    exact applyGlobal_leaves_authBinding_unchanged cfg M ev q (hU ev (List.Mem.head rest))

/-- State-dependent trace runner recording `List Label` witnesses for `Steps`. -/
def runStepGen (r? : Option (State × List Label)) (mkLbl : State → Label) :
    Option (State × List Label) :=
  match r? with
  | none => none
  | some (st, tr) =>
    let lbl := mkLbl st
    match step st lbl with
    | some st' => some (st', tr ++ [lbl])
    | none => none

def runGenList (s0 : State) (gens : List (State → Label)) : Option (State × List Label) :=
  gens.foldl runStepGen (some (s0, []))

def checkGenRun (s0 : State) (gens : List (State → Label)) (post : State → Bool) : Bool :=
  match runGenList s0 gens with
  | some (sFinal, _) => post sFinal
  | none => false

theorem runGenList_to_Steps {s0 s' : State} {gens : List (State → Label)} {tr : List Label}
    (h : runGenList s0 gens = some (s', tr)) : Steps s0 tr s' := by
  unfold runGenList at h
  suffices ∀ (gs : List (State → Label)) (acc : Option (State × List Label)),
      (∀ s1 tr1, acc = some (s1, tr1) → Steps s0 tr1 s1) →
      ∀ s2 tr2, gs.foldl runStepGen acc = some (s2, tr2) → Steps s0 tr2 s2 by
    exact this gens (some (s0, []))
      (fun _ _ hEq => by injection hEq with hP; injection hP with h1 h2; subst h1 h2; exact Steps.nil s0)
      s' tr h
  intro gs
  induction gs with
  | nil =>
    intro acc hAcc s2 tr2 hFold
    exact hAcc s2 tr2 hFold
  | cons g rest ih =>
    intro acc hAcc s2 tr2 hFold
    rw [List.foldl_cons] at hFold
    apply ih (runStepGen acc g) _ s2 tr2 hFold
    intro s1 tr1 hNext
    unfold runStepGen at hNext
    cases acc with
    | none => simp at hNext
    | some pair =>
      rcases pair with ⟨st, tr0⟩
      dsimp only at hNext
      cases hStep : step st (g st) with
      | none => simp [hStep] at hNext
      | some st' =>
        simp only [hStep] at hNext
        injection hNext with hP
        injection hP with hs htr
        subst hs htr
        exact Steps_append (hAcc st tr0 rfl) (Steps.cons hStep (Steps.nil st'))

theorem checkGenRun_sound {s0 : State} {gens : List (State → Label)} {post : State → Bool}
    (h : checkGenRun s0 gens post = true) :
    ∃ (trace : List Label) (s' : State), Steps s0 trace s' ∧ post s' = true := by
  unfold checkGenRun at h
  cases hRun : runGenList s0 gens with
  | none => rw [hRun] at h; cases h
  | some pair =>
    rcases pair with ⟨sFinal, tr⟩
    rw [hRun] at h
    exact ⟨tr, sFinal, runGenList_to_Steps hRun, h⟩

/-! ## 1. `M28` · Universal Scoped Recoverability / Anti-Lockout -/

/- @tracks M28 -> [C2, P6, P7, P9, P30] -/
def StewardsRestoredTo (v : NodeId) (S_target : List PrincipalId) (s' : State) : Prop :=
  ∃ nst sPriv sExp sInb,
    s'.mat.nodeState v = some nst ∧
    s'.mat.scopeState nst.privScope = some sPriv ∧
    s'.mat.scopeState nst.expScope = some sExp ∧
    s'.mat.scopeState nst.inbScope = some sInb ∧
    (∀ σ ∈ [nst.privScope, nst.expScope, nst.inbScope],
      ∃ sst, s'.mat.scopeState σ = some sst ∧
        sst.admins = dedup S_target ∧
        sst.vis = sst.initDefaultVis)

/- @tracks M28 -> [C2, P6, P7, P9, P30] -/
def StewardsRestored (v : NodeId) (s' : State) : Prop :=
  ∃ nst sPriv sExp sInb,
    s'.mat.nodeState v = some nst ∧
    s'.mat.scopeState nst.privScope = some sPriv ∧
    s'.mat.scopeState nst.expScope = some sExp ∧
    s'.mat.scopeState nst.inbScope = some sInb ∧
    sPriv.admins ≠ [] ∧
    sExp.admins ≠ [] ∧
    sInb.admins ≠ [] ∧
    sExp.vis = sExp.initDefaultVis ∧
    (∀ σ ∈ [nst.privScope, nst.expScope, nst.inbScope],
      ∃ sst, s'.mat.scopeState σ = some sst ∧
        sst.admins ≠ [] ∧
        sst.vis = sst.initDefaultVis)

theorem StewardsRestoredTo_implies_StewardsRestored {v : NodeId} {S_target : List PrincipalId}
    {s' : State} (hNE : S_target ≠ []) (hTo : StewardsRestoredTo v S_target s') :
    StewardsRestored v s' := by
  obtain ⟨nst, sPriv, sExp, sInb, hN, hP, hE, hI, hAll⟩ := hTo
  have hDedupNE : dedup S_target ≠ [] := dedup_nonempty hNE
  obtain ⟨sP', hP', hAdmP, _⟩ := hAll nst.privScope (by simp)
  obtain ⟨sE', hE', hAdmE, hVisE⟩ := hAll nst.expScope (by simp)
  obtain ⟨sI', hI', hAdmI, _⟩ := hAll nst.inbScope (by simp)
  rw [hP] at hP'; injection hP' with hEqP; subst hEqP
  rw [hE] at hE'; injection hE' with hEqE; subst hEqE
  rw [hI] at hI'; injection hI' with hEqI; subst hEqI
  refine ⟨nst, sPriv, sExp, sInb, hN, hP, hE, hI, ?_, ?_, ?_, hVisE, ?_⟩
  · rw [hAdmP]; exact hDedupNE
  · rw [hAdmE]; exact hDedupNE
  · rw [hAdmI]; exact hDedupNE
  · intro σ hMem
    obtain ⟨sst, hS, hA, hV⟩ := hAll σ hMem
    refine ⟨sst, hS, ?_, hV⟩
    rw [hA]; exact hDedupNE

theorem applyGlobal_evIncRecoveryEpoch_self {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) {v : NodeId} {nst : NodeLocalState}
    (hN : M.nodeState v = some nst) :
    (applyGlobal cfg M (nst.homeLog, .evIncRecoveryEpoch nst.homeLog v)).nodeState v =
      some { nst with recoveryEpoch := nst.recoveryEpoch + 1 } := by
  have hEv : IsNonInitWellFormedEvent (.evIncRecoveryEpoch nst.homeLog v) :=
    ⟨fun _ _ _ => CommittedEvent.noConfusion,
     fun _ _ _ => CommittedEvent.noConfusion,
     fun _ _ _ h => CommittedEvent.noConfusion h⟩
  have hP' := applyGlobal_nonInit_preserves_placement cfg M (.evIncRecoveryEpoch nst.homeLog v) hP hEv
  obtain ⟨st, hL, hLookN⟩ := (nodeState_iff_placement hP v nst).mp hN
  apply nodeState_eq_of_placement hP' (ℓ := nst.homeLog)
  · unfold applyGlobal
    exact mapLookup_streamMapSet_self nst.homeLog _ M.streams
  · unfold applyLocal localAt
    simp [eventStream, hL, hLookN]

theorem applyGlobal_evRecoverScope_self {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) {σ : ScopeId} {sst : ScopeLocalState}
    (hS : M.scopeState σ = some sst) (newAdmins : List PrincipalId) :
    ∃ sst',
      (applyGlobal cfg M (sst.homeLog, .evRecoverScope sst.homeLog σ newAdmins true)).scopeState σ =
        some sst' ∧
      sst'.admins = dedup newAdmins ∧
      sst'.vis = sst'.initDefaultVis ∧
      sst'.initDefaultVis = sst.initDefaultVis := by
  have hEv : IsNonInitWellFormedEvent (.evRecoverScope sst.homeLog σ newAdmins true) :=
    ⟨fun _ _ _ => CommittedEvent.noConfusion,
     fun _ _ _ => CommittedEvent.noConfusion,
     fun _ _ _ h => CommittedEvent.noConfusion h⟩
  have hP' := applyGlobal_nonInit_preserves_placement cfg M
    (.evRecoverScope sst.homeLog σ newAdmins true) hP hEv
  obtain ⟨st, hL, hLookS⟩ := (scopeState_iff_placement hP σ sst).mp hS
  let sstBase : ScopeLocalState :=
    { sst with
      admins := dedup newAdmins
      vis := sst.initDefaultVis
      visPubEpoch := sst.initDefaultVisPub
      visReaderEpoch := [] }
  let sst' := bumpScopeEpoch sstBase
  refine ⟨sst', ?_, ?_, ?_, ?_⟩
  · apply scopeState_eq_of_placement hP' (ℓ := sst.homeLog)
    · unfold applyGlobal
      exact mapLookup_streamMapSet_self sst.homeLog _ M.streams
    · unfold applyLocal localAt
      simp [eventStream, hL, hLookS, sst', sstBase]
  · unfold sst' bumpScopeEpoch
    by_cases hR : sstBase.role == .exp <;> simp [hR, sstBase]
  · unfold sst' bumpScopeEpoch
    by_cases hR : sstBase.role == .exp <;> simp [hR, sstBase]
  · unfold sst' bumpScopeEpoch
    by_cases hR : sstBase.role == .exp <;> simp [hR, sstBase]

/- @tracks M28 -> [C2, P6, P7, P9, P30] -/
theorem Reach_UniversalScopedRecovery :
    ∀ (cfg : Config) (s : State), Reachable cfg s →
      ∀ v ∈ s.mat.activeNodes, ∀ (S_target : List PrincipalId), S_target ≠ [] →
        ∃ (trace : List Label) (s' : State),
          Steps s trace s' ∧ StewardsRestoredTo v S_target s' := by
  intro cfg s hReach v hv S_target hNonEmpty
  obtain ⟨_, hP, hWF⟩ := reachable_placement_and_WF hReach
  obtain ⟨_, _, _, _, hActiveWF⟩ := hWF
  obtain ⟨nst, hN, hAnchNE, hHomeNE,
    ⟨sPriv, hPriv, _, hRoleP⟩,
    ⟨sExp, hExp, _, hRoleE⟩,
    ⟨sInb, hInb, _, hRoleI⟩⟩ := hActiveWF v hv
  have hPNeE : nst.privScope ≠ nst.expScope := by
    intro hEq
    rw [hEq, hExp] at hPriv
    injection hPriv with hS
    rw [← hS, hRoleE] at hRoleP
    cases hRoleP
  have hPNeI : nst.privScope ≠ nst.inbScope := by
    intro hEq
    rw [hEq, hInb] at hPriv
    injection hPriv with hS
    rw [← hS, hRoleI] at hRoleP
    cases hRoleP
  have hENeI : nst.expScope ≠ nst.inbScope := by
    intro hEq
    rw [hEq, hInb] at hExp
    injection hExp with hS
    rw [← hS, hRoleI] at hRoleE
    cases hRoleE
  cases hAnchList : nst.recoveryAnchors with
  | nil => exfalso; exact hAnchNE hAnchList
  | cons hdAnch restAnch =>
    rcases hdAnch with ⟨pAnchor, pkRec⟩
    have hAnchMem : (pAnchor, pkRec) ∈ nst.recoveryAnchors := by
      rw [hAnchList]; exact List.Mem.head restAnch
    have hHomeSome : (mapLookup nst.homeLog s.mat.streams).isSome = true := by
      cases hLook : mapLookup nst.homeLog s.mat.streams with
      | none => exfalso; exact hHomeNE hLook
      | some _ => rfl
    have hTargetEmptyF : S_target.isEmpty = false := by
      cases S_target with
      | nil => exfalso; exact hNonEmpty rfl
      | cons _ _ => rfl
    let op : CoreOp := .opRecoverNode v S_target true
    let sig : Sig := ⟨⟨pkRec.id⟩, .msgScopeRec v nst.recoveryEpoch op⟩
    let lbl : Label := .lblPrincipal pAnchor (.scopeRecSig v pkRec sig) op
    let ev0 := CommittedEvent.evIncRecoveryEpoch nst.homeLog v
    let ev1 := CommittedEvent.evRecoverScope sPriv.homeLog nst.privScope S_target true
    let ev2 := CommittedEvent.evRecoverScope sExp.homeLog nst.expScope S_target true
    let ev3 := CommittedEvent.evRecoverScope sInb.homeLog nst.inbScope S_target true
    let s' := commitEvents s [ev0, ev1, ev2, ev3]
    have hStep : step s lbl = some s' := by
      unfold step
      dsimp only [lbl, op, sig]
      simp [hN, hv, hHomeSome, hAnchMem, verifySig, execCoreOp, hTargetEmptyF,
        hPriv, hExp, hInb, s', ev0, ev1, ev2, ev3]
    have hEv0WF : IsNonInitWellFormedEvent ev0 :=
      ⟨fun _ _ _ => CommittedEvent.noConfusion,
       fun _ _ _ => CommittedEvent.noConfusion,
       fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
    have hEv1WF : IsNonInitWellFormedEvent ev1 :=
      ⟨fun _ _ _ => CommittedEvent.noConfusion,
       fun _ _ _ => CommittedEvent.noConfusion,
       fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
    have hEv2WF : IsNonInitWellFormedEvent ev2 :=
      ⟨fun _ _ _ => CommittedEvent.noConfusion,
       fun _ _ _ => CommittedEvent.noConfusion,
       fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
    have hEv3WF : IsNonInitWellFormedEvent ev3 :=
      ⟨fun _ _ _ => CommittedEvent.noConfusion,
       fun _ _ _ => CommittedEvent.noConfusion,
       fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
    let M0 := applyGlobal s.cfg s.mat (eventStream ev0, ev0)
    let M1 := applyGlobal s.cfg M0 (eventStream ev1, ev1)
    let M2 := applyGlobal s.cfg M1 (eventStream ev2, ev2)
    let M3 := applyGlobal s.cfg M2 (eventStream ev3, ev3)
    have hMatEq : s'.mat = M3 := rfl
    have hP0 := applyGlobal_nonInit_preserves_placement s.cfg s.mat ev0 hP hEv0WF
    have hP1 := applyGlobal_nonInit_preserves_placement s.cfg M0 ev1 hP0 hEv1WF
    have hP2 := applyGlobal_nonInit_preserves_placement s.cfg M1 ev2 hP1 hEv2WF
    have hRecNodeUnch : ∀ s0 σ0 adm0 rv0, EventLeavesNodeUnchanged v (.evRecoverScope s0 σ0 adm0 rv0) :=
      fun _ _ _ _ => ⟨fun _ _ _ => CommittedEvent.noConfusion,
                      fun _ => CommittedEvent.noConfusion,
                      fun _ _ => CommittedEvent.noConfusion⟩
    have hIncScopeUnch : ∀ σ0, EventLeavesScopeUnchanged σ0 ev0 := by
      intro σ0
      dsimp only [ev0, EventLeavesScopeUnchanged]
      repeat (first | constructor | (intro _ _ _ _; exact CommittedEvent.noConfusion) |
        (intro _ _ _; exact CommittedEvent.noConfusion) |
        (intro _ _; exact CommittedEvent.noConfusion) |
        (intro _; exact CommittedEvent.noConfusion) |
        (intro _ _ _ _ _; exact CommittedEvent.noConfusion))
    have hRecScopeNe : ∀ {σA σB : ScopeId} (hNe : σA ≠ σB) (ℓB : LogId),
        EventLeavesScopeUnchanged σA (.evRecoverScope ℓB σB S_target true) := by
      intro σA σB hNe ℓB
      unfold EventLeavesScopeUnchanged
      refine ⟨fun _ _ _ => CommittedEvent.noConfusion, ?_, ?_⟩
      · intro _ _ _ hEq
        injection hEq with _ hSig _ _
        exact hNe hSig.symm
      · repeat (first | constructor | (intro _ _ _ _; exact CommittedEvent.noConfusion) |
          (intro _ _ _; exact CommittedEvent.noConfusion) |
          (intro _ _; exact CommittedEvent.noConfusion) |
          (intro _; exact CommittedEvent.noConfusion) |
          (intro _ _ _ _ _; exact CommittedEvent.noConfusion))
    -- Node `v` across M0 -> M1 -> M2 -> M3
    have hN0 : M0.nodeState v = some { nst with recoveryEpoch := nst.recoveryEpoch + 1 } :=
      applyGlobal_evIncRecoveryEpoch_self hP hN
    have hN1 : M1.nodeState v = M0.nodeState v :=
      applyGlobal_leaves_nodeState_unchanged hP0 hEv1WF (hRecNodeUnch _ _ _ _)
    have hN2 : M2.nodeState v = M1.nodeState v :=
      applyGlobal_leaves_nodeState_unchanged hP1 hEv2WF (hRecNodeUnch _ _ _ _)
    have hN3 : M3.nodeState v = M2.nodeState v :=
      applyGlobal_leaves_nodeState_unchanged hP2 hEv3WF (hRecNodeUnch _ _ _ _)
    have hNFinal : s'.mat.nodeState v = some { nst with recoveryEpoch := nst.recoveryEpoch + 1 } := by
      rw [hMatEq, hN3, hN2, hN1, hN0]
    -- Scope `privScope` across M0 -> M1 -> M2 -> M3
    have hPriv0 : M0.scopeState nst.privScope = some sPriv := by
      rw [applyGlobal_leaves_scopeState_unchanged hP hEv0WF (hIncScopeUnch nst.privScope), hPriv]
    obtain ⟨sPriv', hPriv1Raw, hAdmP, hVisP, _⟩ :=
      applyGlobal_evRecoverScope_self hP0 hPriv0 S_target
    have hPriv1 : M1.scopeState nst.privScope = some sPriv' := hPriv1Raw
    have hPriv2 : M2.scopeState nst.privScope = some sPriv' := by
      rw [applyGlobal_leaves_scopeState_unchanged hP1 hEv2WF (hRecScopeNe hPNeE sExp.homeLog), hPriv1]
    have hPriv3 : s'.mat.scopeState nst.privScope = some sPriv' := by
      rw [hMatEq, applyGlobal_leaves_scopeState_unchanged hP2 hEv3WF (hRecScopeNe hPNeI sInb.homeLog), hPriv2]
    -- Scope `expScope` across M0 -> M1 -> M2 -> M3
    have hExp0 : M0.scopeState nst.expScope = some sExp := by
      rw [applyGlobal_leaves_scopeState_unchanged hP hEv0WF (hIncScopeUnch nst.expScope), hExp]
    have hExp1 : M1.scopeState nst.expScope = some sExp := by
      rw [applyGlobal_leaves_scopeState_unchanged hP0 hEv1WF (hRecScopeNe hPNeE.symm sPriv.homeLog), hExp0]
    obtain ⟨sExp', hExp2Raw, hAdmE, hVisE, _⟩ :=
      applyGlobal_evRecoverScope_self hP1 hExp1 S_target
    have hExp2 : M2.scopeState nst.expScope = some sExp' := hExp2Raw
    have hExp3 : s'.mat.scopeState nst.expScope = some sExp' := by
      rw [hMatEq, applyGlobal_leaves_scopeState_unchanged hP2 hEv3WF (hRecScopeNe hENeI sInb.homeLog), hExp2]
    -- Scope `inbScope` across M0 -> M1 -> M2 -> M3
    have hInb0 : M0.scopeState nst.inbScope = some sInb := by
      rw [applyGlobal_leaves_scopeState_unchanged hP hEv0WF (hIncScopeUnch nst.inbScope), hInb]
    have hInb1 : M1.scopeState nst.inbScope = some sInb := by
      rw [applyGlobal_leaves_scopeState_unchanged hP0 hEv1WF (hRecScopeNe hPNeI.symm sPriv.homeLog), hInb0]
    have hInb2 : M2.scopeState nst.inbScope = some sInb := by
      rw [applyGlobal_leaves_scopeState_unchanged hP1 hEv2WF (hRecScopeNe hENeI.symm sExp.homeLog), hInb1]
    obtain ⟨sInb', hInb3Raw, hAdmI, hVisI, _⟩ :=
      applyGlobal_evRecoverScope_self hP2 hInb2 S_target
    have hInb3 : s'.mat.scopeState nst.inbScope = some sInb' := by
      rw [hMatEq]; exact hInb3Raw
    refine ⟨[lbl], s', Steps.cons hStep (Steps.nil s'),
      { nst with recoveryEpoch := nst.recoveryEpoch + 1 }, sPriv', sExp', sInb',
      hNFinal, hPriv3, hExp3, hInb3, ?_⟩
    intro σ hMem
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hMem
    rcases hMem with rfl | rfl | rfl
    · exact ⟨sPriv', hPriv3, hAdmP, hVisP⟩
    · exact ⟨sExp', hExp3, hAdmE, hVisE⟩
    · exact ⟨sInb', hInb3, hAdmI, hVisI⟩

/- @tracks M28 -> [C2, P6, P7, P9, P30] -/
theorem Reach_UniversalScopedRecovery_v0 :
    ∀ (cfg : Config) (s : State), Reachable cfg s →
      ∃ (trace : List Label) (s' : State),
        Steps s trace s' ∧ StewardsRestored v0 s' := by
  intro cfg s hReach
  obtain ⟨_, _, hWF⟩ := reachable_placement_and_WF hReach
  have hv0 : v0 ∈ s.mat.activeNodes := hWF.2.2.2.1
  obtain ⟨nst0, _, hAnchNE, _⟩ := hWF.2.2.2.2 v0 hv0
  cases hAnch : nst0.recoveryAnchors with
  | nil => exfalso; exact hAnchNE hAnch
  | cons hd _ =>
    obtain ⟨trace, s', hSteps, hTo⟩ :=
      Reach_UniversalScopedRecovery cfg s hReach v0 hv0 [hd.1] (List.cons_ne_nil _ _)
    exact ⟨trace, s', hSteps, StewardsRestoredTo_implies_StewardsRestored (List.cons_ne_nil _ _) hTo⟩

/-- Exact operations permitted under `ScopeRecSig v pkRec sig` on `s`. -/
def AllowedScopeRecOp (M : MatState) (v : NodeId) (op : CoreOp) : Prop :=
  match op with
  | .opRecoverNode v' newAdmins _ => v' = v ∧ newAdmins ≠ []
  | .opRotateRecoveryAnchors v' newAnchors _ => v' = v ∧ newAnchors ≠ []
  | .opWriteData σ _ _ => σ ∈ M.nodeScopes v
  | .opStoreArtifact σ _ => σ ∈ M.nodeScopes v
  | .opSetOverlay σ _ _ => σ ∈ M.nodeScopes v
  | .opUnoverride σ _ => σ ∈ M.nodeScopes v
  | .opPublishChannel v' _ _ =>
    ∃ nst', M.nodeState v' = some nst' ∧ nst'.expScope ∈ M.nodeScopes v
  | .opSetDeps v' _ =>
    ∃ nst', M.nodeState v' = some nst' ∧ nst'.expScope ∈ M.nodeScopes v
  | .opManagePolicy σ patch =>
    σ ∈ M.nodeScopes v ∧ (∀ pol, patch ≠ .setEnrollPolicy pol)
  | _ => False

theorem emitWatchEventsForWrite_isolation (cfg : Config) (M : MatState)
    (σSrc : ScopeId) (kSrc : SymbolKey) (eWrite : Nat) (origin : HopOrigin) :
    ∀ ev ∈ emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin,
      (∀ v', EventLeavesNodeUnchanged v' ev) ∧
      (∀ σ', σ' ≠ σSrc → EventLeavesScopeUnchanged σ' ev) ∧
      (∀ q, EventLeavesAuthBindingUnchanged q ev) := by
  unfold emitWatchEventsForWrite
  cases M.scopeState σSrc with
  | none => intro ev h; cases h
  | some sstSrc =>
    dsimp only
    let stepFn := fun (accSeq : List CommittedEvent × Nat) (pair : SubId × WatchSub) =>
      let (a, sOff) := accSeq
      let (_, sub) := pair
      let cascWatch : Nat :=
        match M.nodeState sub.watchNode with
        | none => 0
        | some nstW =>
          match M.scopeState nstW.inbScope with
          | some sstW => sstW.cascadeSteps
          | none => 0
      let hParent : Nat :=
        match origin with
        | .directOrDelegated => cascWatch
        | .boundaryObs oh => oh
        | .reactive hRem => hRem - 1
        | .artifactOp hBud => if hBud ≥ 1 then hBud - 1 else 0
      let hOut := Nat.min cascWatch hParent
      let readOk : Bool :=
        match checkScopeRead cfg M (.agent sub.agent) (some sub.watchChain) σSrc with
        | some eMin => decide (eWrite ≥ eMin)
        | none => false
      if decide (hOut ≥ 1) && readOk then
        let wid : WatchId := ⟨σSrc, eWrite, sub.subId, sOff⟩
        let wev : WatchEvent :=
          { evId := wid, srcScope := σSrc, writeEpoch := eWrite,
            agent := sub.agent, watchChain := sub.watchChain, hopsRem := hOut, consumed := false }
        (a ++ [CommittedEvent.evWatchEmitted sstSrc.homeLog σSrc wev], sOff + 1)
      else (a, sOff)
    suffices ∀ (subs : List (SubId × WatchSub)) (acc : List CommittedEvent) (seq : Nat),
        (∀ e ∈ acc, (∀ v', EventLeavesNodeUnchanged v' e) ∧
                    (∀ σ', σ' ≠ σSrc → EventLeavesScopeUnchanged σ' e) ∧
                    (∀ q, EventLeavesAuthBindingUnchanged q e)) →
        ∀ ev ∈ (subs.foldl stepFn (acc, seq)).1,
          (∀ v', EventLeavesNodeUnchanged v' ev) ∧
          (∀ σ', σ' ≠ σSrc → EventLeavesScopeUnchanged σ' ev) ∧
          (∀ q, EventLeavesAuthBindingUnchanged q ev) by
      exact this _ [] sstSrc.nextWatchSeq (fun _ h => by cases h)
    intro subs
    induction subs with
    | nil => intro acc _ hAcc; exact hAcc
    | cons hd tl ih =>
      rcases hd with ⟨sid, sub⟩
      intro acc seq hAcc
      rw [List.foldl_cons]
      dsimp only [stepFn]
      by_cases hCond : (decide (Nat.min
        (match M.nodeState sub.watchNode with
         | none => 0
         | some nstW => match M.scopeState nstW.inbScope with | some sstW => sstW.cascadeSteps | none => 0)
        (match origin with
         | .directOrDelegated =>
           match M.nodeState sub.watchNode with
           | none => 0
           | some nstW => match M.scopeState nstW.inbScope with | some sstW => sstW.cascadeSteps | none => 0
         | .boundaryObs oh => oh
         | .reactive hRem => hRem - 1
         | .artifactOp hBud => if hBud ≥ 1 then hBud - 1 else 0) ≥ 1) &&
        (match checkScopeRead cfg M (.agent sub.agent) (some sub.watchChain) σSrc with
         | some eMin => decide (eWrite ≥ eMin) | none => false)) = true
      · simp only [hCond, ↓reduceIte]
        apply ih
        intro e he
        cases List.mem_append.mp he with
        | inl hOld => exact hAcc e hOld
        | inr hSingle =>
          simp only [List.mem_singleton] at hSingle
          subst hSingle
          refine ⟨fun _ => ⟨fun _ _ _ => CommittedEvent.noConfusion,
                            fun _ => CommittedEvent.noConfusion,
                            fun _ _ => CommittedEvent.noConfusion⟩,
                  ?_,
                  fun _ => ⟨fun _ _ _ => CommittedEvent.noConfusion,
                            fun _ _ => CommittedEvent.noConfusion,
                            fun _ _ _ => CommittedEvent.noConfusion⟩⟩
          intro σ' hNe
          unfold EventLeavesScopeUnchanged
          repeat (first
            | constructor
            | (intro _ _ hEq; injection hEq with _ hSig _; exact hNe hSig.symm)
            | (intro _ _ _ _ _; exact CommittedEvent.noConfusion)
            | (intro _ _ _ _; exact CommittedEvent.noConfusion)
            | (intro _ _ _; exact CommittedEvent.noConfusion)
            | (intro _ _; exact CommittedEvent.noConfusion)
            | (intro _; exact CommittedEvent.noConfusion))
      · have hCondF := Bool.eq_false_iff.mpr hCond
        simp only [hCondF, Bool.false_eq_true, ↓reduceIte]
        exact ih acc seq hAcc

theorem execCoreOp_scopeRec_characterization {s : State} {p : PrincipalId} {v : NodeId}
    {op : CoreOp} {opEvs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s (.root p) p none
      (fun σ => if σ ∈ s.mat.nodeScopes v then some (recoveryMaskForNode s.mat v) else none)
      true (some v) none .directOrDelegated op = some (opEvs, extra)) :
    AllowedScopeRecOp s.mat v op ∧
    (∀ e ∈ opEvs, IsNonInitWellFormedEvent e) ∧
    (∀ e ∈ opEvs, ∀ v', v' ≠ v → EventLeavesNodeUnchanged v' e) ∧
    (∀ e ∈ opEvs, (∀ s0, e ≠ .evIncRecoveryEpoch s0 v)) ∧
    (∀ e ∈ opEvs, ∀ σ', σ' ∉ s.mat.nodeScopes v → EventLeavesScopeUnchanged σ' e) ∧
    (∀ e ∈ opEvs, ∀ q, EventLeavesAuthBindingUnchanged q e) := by
  let capFn := fun σ => if σ ∈ s.mat.nodeScopes v then some (recoveryMaskForNode s.mat v) else none
  change execCoreOp s (.root p) p none capFn true (some v) none .directOrDelegated op = some (opEvs, extra) at hExec
  have hCapSome : ∀ {σ c}, capFn σ = some c → σ ∈ s.mat.nodeScopes v := by
    intro σ c hC
    dsimp only [capFn] at hC
    by_cases hIn : σ ∈ s.mat.nodeScopes v
    · exact hIn
    · simp [hIn] at hC
  cases op with
  | opUpdateAuthBinding _ => simp [execCoreOp] at hExec
  | opRecoverPrincipal _ _ => simp [execCoreOp] at hExec
  | opRegisterAgent _ _ => simp [execCoreOp] at hExec
  | opAllocateFuel _ _ => simp [execCoreOp] at hExec
  | opSplitFuelToSubAgent _ _ => simp [execCoreOp] at hExec
  | opCreateNode _ _ _ _ _ _ _ _ _ _ => simp [execCoreOp] at hExec
  | opCreateDelegation _ => simp [execCoreOp] at hExec
  | opRevokeDelegation _ _ => simp [execCoreOp] at hExec
  | opBeginInvoke _ _ _ _ _ _ _ => simp [execCoreOp] at hExec
  | opEndInvoke _ => simp [execCoreOp] at hExec
  | opRequestExternalIO _ _ _ _ => simp [execCoreOp] at hExec
  | opSubmitInbound _ _ _ _ _ _ _ => simp [execCoreOp] at hExec
  | opForwardInbound _ _ _ _ _ => simp [execCoreOp] at hExec
  | opClarifyInbound _ _ _ _ _ => simp [execCoreOp] at hExec
  | opTriageInbound _ _ _ _ _ => simp [execCoreOp] at hExec
  | opProposePromotion _ _ _ => simp [execCoreOp] at hExec
  | opRecordPromoCheck _ _ _ _ => simp [execCoreOp] at hExec
  | opApprovePromotion _ _ _ => simp [execCoreOp] at hExec
  | opCommitPromotion _ _ _ => simp [execCoreOp] at hExec
  | opSubscribeWatch _ _ _ _ _ _ => simp [execCoreOp] at hExec
  | opUnsubscribeWatch _ _ => simp [execCoreOp] at hExec
  | opRotateRecoveryAnchors v' newAnchors possSigs =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨hG0, hExec⟩ := ite_none_eq_some hExec
    simp only [Bool.or_eq_false_iff, bne_eq_false_iff_eq] at hG0
    injection hG0.1 with hVEq
    subst v'
    have hANE : newAnchors ≠ [] := by intro hNil; subst hNil; simp at hG0
    cases hNV : s.mat.nodeState v with
    | none => simp [hNV] at hExec
    | some nst' =>
      simp only [hNV] at hExec
      cases hC : capFn nst'.expScope with
      | none => simp [hC] at hExec
      | some cEff =>
        simp only [hC] at hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        refine ⟨⟨rfl, hANE⟩, ?_, ?_, ?_, ?_, ?_⟩
        · intro e he; simp only [List.mem_singleton] at he; subst he
          refine ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, ?_⟩
          intro _ _ a hEq; injection hEq with _ _ hA; subst hA; exact dedup_nonempty hANE
        · intro e he v'' hNe; simp only [List.mem_singleton] at he; subst he
          refine ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ => CommittedEvent.noConfusion, ?_⟩
          intro _ _ hEq; injection hEq with _ hV2 _; exact hNe hV2.symm
        · intro e he _; simp only [List.mem_singleton] at he; subst he; exact CommittedEvent.noConfusion
        · intro e he σ' _; simp only [List.mem_singleton] at he; subst he
          unfold EventLeavesScopeUnchanged
          repeat (first | constructor | (intro _ _ _ _ _; exact CommittedEvent.noConfusion) |
            (intro _ _ _ _; exact CommittedEvent.noConfusion) |
            (intro _ _ _; exact CommittedEvent.noConfusion) |
            (intro _ _; exact CommittedEvent.noConfusion) |
            (intro _; exact CommittedEvent.noConfusion))
        · intro e he _; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
  | opRecoverNode v' newAdmins resetVis =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨hG, hExec⟩ := ite_none_eq_some hExec
    simp only [Bool.or_eq_false_iff, bne_eq_false_iff_eq] at hG
    injection hG.1 with hVEq
    subst v'
    have hAdmNE : newAdmins ≠ [] := by intro hNil; subst hNil; simp at hG
    cases hNV : s.mat.nodeState v with
    | none => simp [hNV] at hExec
    | some nst =>
      simp only [hNV] at hExec
      cases h1 : s.mat.scopeState nst.privScope with
      | none => simp [h1] at hExec
      | some sPriv =>
        cases h2 : s.mat.scopeState nst.expScope with
        | none => simp [h1, h2] at hExec
        | some sExp =>
          cases h3 : s.mat.scopeState nst.inbScope with
          | none => simp [h1, h2, h3] at hExec
          | some sInb =>
            simp only [h1, h2, h3] at hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            have hInScopes : nst.privScope ∈ s.mat.nodeScopes v ∧
                             nst.expScope ∈ s.mat.nodeScopes v ∧
                             nst.inbScope ∈ s.mat.nodeScopes v := by
              simp [MatState.nodeScopes, hNV]
            refine ⟨⟨rfl, hAdmNE⟩, ?_, ?_, ?_, ?_, ?_⟩
            · intro e he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
              rcases he with rfl | rfl | rfl <;>
              exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
            · intro e he _ _; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
              rcases he with rfl | rfl | rfl <;>
              exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
            · intro e he _; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
              rcases he with rfl | rfl | rfl <;> exact CommittedEvent.noConfusion
            · intro e he σ' hNotIn; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
              have hMk : ∀ {σ0} (hIn0 : σ0 ∈ s.mat.nodeScopes v) (ℓ0 : LogId),
                  EventLeavesScopeUnchanged σ' (.evRecoverScope ℓ0 σ0 newAdmins resetVis) := by
                intro σ0 hIn0 ℓ0
                have hNe : σ' ≠ σ0 := fun hEq => by subst hEq; exact hNotIn hIn0
                unfold EventLeavesScopeUnchanged
                refine ⟨fun _ _ _ => CommittedEvent.noConfusion, ?_, ?_⟩
                · intro _ _ _ hEq; injection hEq with _ hS _ _; exact hNe hS.symm
                · repeat (first | constructor | (intro _ _ _ _ _; exact CommittedEvent.noConfusion) |
                    (intro _ _ _ _; exact CommittedEvent.noConfusion) |
                    (intro _ _ _; exact CommittedEvent.noConfusion) |
                    (intro _ _; exact CommittedEvent.noConfusion) |
                    (intro _; exact CommittedEvent.noConfusion))
              rcases he with rfl | rfl | rfl
              · exact hMk hInScopes.1 sPriv.homeLog
              · exact hMk hInScopes.2.1 sExp.homeLog
              · exact hMk hInScopes.2.2 sInb.homeLog
            · intro e he _; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
              rcases he with rfl | rfl | rfl <;>
              exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
  | opWriteData σ k val =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => simp [hSc] at hExec
    | some sst =>
      cases hC : capFn σ with
      | none => simp [hSc, hC] at hExec
      | some cEff =>
        have hIn : σ ∈ s.mat.nodeScopes v := hCapSome hC
        simp only [hSc, hC] at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        refine ⟨hIn, ?_, ?_, ?_, ?_, ?_⟩
        · intro e he
          cases List.mem_cons.mp he with
          | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
          | inr hT => exact emitWatchEventsForWrite_nonInit _ _ _ _ _ _ e hT
        · intro e he v' _
          cases List.mem_cons.mp he with
          | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
          | inr hT => exact (emitWatchEventsForWrite_isolation _ _ _ _ _ _ e hT).1 v'
        · intro e he _
          cases List.mem_cons.mp he with
          | inl hH => subst hH; exact CommittedEvent.noConfusion
          | inr hT => exact ((emitWatchEventsForWrite_isolation _ _ _ _ _ _ e hT).1 v).2.1 _
        · intro e he σ' hNotIn
          have hNe : σ' ≠ σ := fun hEq => by subst hEq; exact hNotIn hIn
          cases List.mem_cons.mp he with
          | inl hH =>
            subst hH
            unfold EventLeavesScopeUnchanged
            repeat (first
              | constructor
              | (intro _ _ _ hEq; injection hEq with _ hS _ _; exact hNe hS.symm)
              | (intro _ _ _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _; exact CommittedEvent.noConfusion)
              | (intro _; exact CommittedEvent.noConfusion))
          | inr hT => exact (emitWatchEventsForWrite_isolation _ _ _ _ _ _ e hT).2.1 σ' hNe
        · intro e he q
          cases List.mem_cons.mp he with
          | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
          | inr hT => exact (emitWatchEventsForWrite_isolation _ _ _ _ _ _ e hT).2.2 q
  | opStoreArtifact σ art =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => simp [hSc] at hExec
    | some sst =>
      cases hC : capFn σ with
      | none => simp [hSc, hC] at hExec
      | some _ =>
        have hIn : σ ∈ s.mat.nodeScopes v := hCapSome hC
        simp only [hSc, hC] at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        refine ⟨hIn, ?_, ?_, ?_, ?_, ?_⟩
        · intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
        · intro e he _ _; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
        · intro e he _; simp only [List.mem_singleton] at he; subst he; exact CommittedEvent.noConfusion
        · intro e he σ' hNotIn; simp only [List.mem_singleton] at he; subst he
          have hNe : σ' ≠ σ := fun hEq => by subst hEq; exact hNotIn hIn
          unfold EventLeavesScopeUnchanged
          repeat (first
            | constructor
            | (intro _ _ _ hEq; injection hEq with _ hS _ _; exact hNe hS.symm)
            | (intro _ _ _ _ _; exact CommittedEvent.noConfusion)
            | (intro _ _ _ _; exact CommittedEvent.noConfusion)
            | (intro _ _ _; exact CommittedEvent.noConfusion)
            | (intro _ _; exact CommittedEvent.noConfusion)
            | (intro _; exact CommittedEvent.noConfusion))
        · intro e he _; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
  | opSetOverlay σ k cell =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => simp [hSc] at hExec
    | some sst =>
      cases hC : capFn σ with
      | none => simp [hSc, hC] at hExec
      | some _ =>
        have hIn : σ ∈ s.mat.nodeScopes v := hCapSome hC
        simp only [hSc, hC] at hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        have hFinish : ∀ art?,
            opEvs = .evSetOverlay sst.homeLog σ k cell art? ::
              emitWatchEventsForWrite s.cfg s.mat σ k (sst.scopeEpoch + 1) .directOrDelegated →
            AllowedScopeRecOp s.mat v (.opSetOverlay σ k cell) ∧
            (∀ e ∈ opEvs, IsNonInitWellFormedEvent e) ∧
            (∀ e ∈ opEvs, ∀ v', v' ≠ v → EventLeavesNodeUnchanged v' e) ∧
            (∀ e ∈ opEvs, ∀ s0, e ≠ .evIncRecoveryEpoch s0 v) ∧
            (∀ e ∈ opEvs, ∀ σ', σ' ∉ s.mat.nodeScopes v → EventLeavesScopeUnchanged σ' e) ∧
            (∀ e ∈ opEvs, ∀ q, EventLeavesAuthBindingUnchanged q e) := by
          intro art? hEvs; subst hEvs
          refine ⟨hIn, ?_, ?_, ?_, ?_, ?_⟩
          · intro e he
            cases List.mem_cons.mp he with
            | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
            | inr hT => exact emitWatchEventsForWrite_nonInit _ _ _ _ _ _ e hT
          · intro e he v' _
            cases List.mem_cons.mp he with
            | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
            | inr hT => exact (emitWatchEventsForWrite_isolation _ _ _ _ _ _ e hT).1 v'
          · intro e he _
            cases List.mem_cons.mp he with
            | inl hH => subst hH; exact CommittedEvent.noConfusion
            | inr hT => exact ((emitWatchEventsForWrite_isolation _ _ _ _ _ _ e hT).1 v).2.1 _
          · intro e he σ' hNotIn
            have hNe : σ' ≠ σ := fun hEq => by subst hEq; exact hNotIn hIn
            cases List.mem_cons.mp he with
            | inl hH =>
              subst hH
              unfold EventLeavesScopeUnchanged
              repeat (first
                | constructor
                | (intro _ _ _ _ hEq; injection hEq with _ hS _ _ _; exact hNe hS.symm)
                | (intro _ _ _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _; exact CommittedEvent.noConfusion)
                | (intro _; exact CommittedEvent.noConfusion))
            | inr hT => exact (emitWatchEventsForWrite_isolation _ _ _ _ _ _ e hT).2.1 σ' hNe
          · intro e he q
            cases List.mem_cons.mp he with
            | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
            | inr hT => exact (emitWatchEventsForWrite_isolation _ _ _ _ _ _ e hT).2.2 q
        cases cell with
        | inherit =>
          dsimp only at hExec; injection hExec with hP; injection hP with hEvs _
          exact hFinish none hEvs.symm
        | suppress =>
          dsimp only at hExec; injection hExec with hP; injection hP with hEvs _
          exact hFinish none hEvs.symm
        | localValue d =>
          dsimp only at hExec
          cases hArt : lookupReadableArtifact s.cfg s.mat (.root p) none d with
          | none => rw [hArt] at hExec; simp at hExec
          | some art =>
            rw [hArt] at hExec; dsimp only at hExec
            injection hExec with hP; injection hP with hEvs _
            exact hFinish (some (d, art)) hEvs.symm
  | opUnoverride σ k =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => simp [hSc] at hExec
    | some sst =>
      cases hC : capFn σ with
      | none => simp [hSc, hC] at hExec
      | some _ =>
        have hIn : σ ∈ s.mat.nodeScopes v := hCapSome hC
        simp only [hSc, hC] at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        refine ⟨hIn, ?_, ?_, ?_, ?_, ?_⟩
        · intro e he
          cases List.mem_cons.mp he with
          | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
          | inr hT => exact emitWatchEventsForWrite_nonInit _ _ _ _ _ _ e hT
        · intro e he v' _
          cases List.mem_cons.mp he with
          | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
          | inr hT => exact (emitWatchEventsForWrite_isolation _ _ _ _ _ _ e hT).1 v'
        · intro e he _
          cases List.mem_cons.mp he with
          | inl hH => subst hH; exact CommittedEvent.noConfusion
          | inr hT => exact ((emitWatchEventsForWrite_isolation _ _ _ _ _ _ e hT).1 v).2.1 _
        · intro e he σ' hNotIn
          have hNe : σ' ≠ σ := fun hEq => by subst hEq; exact hNotIn hIn
          cases List.mem_cons.mp he with
          | inl hH =>
            subst hH
            unfold EventLeavesScopeUnchanged
            repeat (first
              | constructor
              | (intro _ _ hEq; injection hEq with _ hS _; exact hNe hS.symm)
              | (intro _ _ _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _; exact CommittedEvent.noConfusion)
              | (intro _; exact CommittedEvent.noConfusion))
          | inr hT => exact (emitWatchEventsForWrite_isolation _ _ _ _ _ _ e hT).2.1 σ' hNe
        · intro e he q
          cases List.mem_cons.mp he with
          | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
          | inr hT => exact (emitWatchEventsForWrite_isolation _ _ _ _ _ _ e hT).2.2 q
  | opPublishChannel v' ch cursor =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hNV : s.mat.nodeState v' with
    | none => simp [hNV] at hExec
    | some nst' =>
      simp only [hNV] at hExec
      cases hSc : s.mat.scopeState nst'.expScope with
      | none => simp [hSc] at hExec
      | some sstExp =>
        cases hC : capFn nst'.expScope with
        | none => simp [hSc, hC] at hExec
        | some _ =>
          have hIn : nst'.expScope ∈ s.mat.nodeScopes v := hCapSome hC
          simp only [hSc, hC] at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          refine ⟨⟨nst', hNV, hIn⟩, ?_, ?_, ?_, ?_, ?_⟩
          · intro e he; simp only [List.mem_singleton] at he; subst he
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
          · intro e he _ _; simp only [List.mem_singleton] at he; subst he
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
          · intro e he _; simp only [List.mem_singleton] at he; subst he; exact CommittedEvent.noConfusion
          · intro e he σ' hNotIn; simp only [List.mem_singleton] at he; subst he
            have hNe : σ' ≠ nst'.expScope := fun hEq => by subst hEq; exact hNotIn hIn
            unfold EventLeavesScopeUnchanged
            repeat (first
              | constructor
              | (intro _ _ _ hEq; injection hEq with _ hS _ _; exact hNe hS.symm)
              | (intro _ _ _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _; exact CommittedEvent.noConfusion)
              | (intro _; exact CommittedEvent.noConfusion))
          · intro e he _; simp only [List.mem_singleton] at he; subst he
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
  | opSetDeps v' newDeps =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hNV : s.mat.nodeState v' with
    | none => simp [hNV] at hExec
    | some nst' =>
      simp only [hNV] at hExec
      cases hSc : s.mat.scopeState nst'.expScope with
      | none => simp [hSc] at hExec
      | some sstExp =>
        cases hC : capFn nst'.expScope with
        | none => simp [hSc, hC] at hExec
        | some _ =>
          have hIn : nst'.expScope ∈ s.mat.nodeScopes v := hCapSome hC
          simp only [hSc, hC] at hExec
          obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          refine ⟨⟨nst', hNV, hIn⟩, ?_, ?_, ?_, ?_, ?_⟩
          · intro e he; simp only [List.mem_singleton] at he; subst he
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
          · intro e he _ _; simp only [List.mem_singleton] at he; subst he
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
          · intro e he _; simp only [List.mem_singleton] at he; subst he; exact CommittedEvent.noConfusion
          · intro e he σ' hNotIn; simp only [List.mem_singleton] at he; subst he
            have hNe : σ' ≠ nst'.expScope := fun hEq => by subst hEq; exact hNotIn hIn
            unfold EventLeavesScopeUnchanged
            repeat (first
              | constructor
              | (intro _ _ hEq; injection hEq with _ hS _; exact hNe hS.symm)
              | (intro _ _ _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _; exact CommittedEvent.noConfusion)
              | (intro _; exact CommittedEvent.noConfusion))
          · intro e he _; simp only [List.mem_singleton] at he; subst he
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
  | opManagePolicy σ patch =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => simp [hSc] at hExec
    | some sst =>
      cases hC : capFn σ with
      | none => simp [hSc, hC] at hExec
      | some _ =>
        have hIn : σ ∈ s.mat.nodeScopes v := hCapSome hC
        simp only [hSc, hC] at hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        cases patch with
        | setEnrollPolicy _ => simp at hExec
        | setCascadeSteps newCS =>
          dsimp only at hExec
          cases hNO : s.mat.nodeState sst.owner with
          | none => simp [hNO] at hExec
          | some nstO =>
            simp only [hNO] at hExec
            cases hSP : s.mat.scopeState nstO.privScope with
            | none => simp [hSP] at hExec
            | some sPriv =>
              cases hSE : s.mat.scopeState nstO.expScope with
              | none => simp [hSP, hSE] at hExec
              | some sExp =>
                cases hSI : s.mat.scopeState nstO.inbScope with
                | none => simp [hSP, hSE, hSI] at hExec
                | some sInb =>
                  cases hCP : capFn nstO.privScope with
                  | none => simp [hSP, hSE, hSI, hCP] at hExec
                  | some cPriv =>
                    cases hCE : capFn nstO.expScope with
                    | none => simp [hSP, hSE, hSI, hCP, hCE] at hExec
                    | some cExp =>
                      cases hCI : capFn nstO.inbScope with
                      | none => simp [hSP, hSE, hSI, hCP, hCE, hCI] at hExec
                      | some cInb =>
                        have hInP : nstO.privScope ∈ s.mat.nodeScopes v := hCapSome hCP
                        have hInE : nstO.expScope ∈ s.mat.nodeScopes v := hCapSome hCE
                        have hInI : nstO.inbScope ∈ s.mat.nodeScopes v := hCapSome hCI
                        simp only [hSP, hSE, hSI, hCP, hCE, hCI] at hExec
                        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
                        injection hExec with hP; injection hP with hEvs _; subst hEvs
                        refine ⟨⟨hIn, fun _ => PolicyPatch.noConfusion⟩, ?_, ?_, ?_, ?_, ?_⟩
                        · intro e he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
                          rcases he with rfl | rfl | rfl <;>
                          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
                        · intro e he _ _; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
                          rcases he with rfl | rfl | rfl <;>
                          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
                        · intro e he _; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
                          rcases he with rfl | rfl | rfl <;> exact CommittedEvent.noConfusion
                        · intro e he σ' hNotIn; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
                          have hMk : ∀ {σ0} (hIn0 : σ0 ∈ s.mat.nodeScopes v) (ℓ0 : LogId),
                              EventLeavesScopeUnchanged σ' (.evManagePolicy ℓ0 σ0 (.setCascadeSteps newCS)) := by
                            intro σ0 hIn0 ℓ0
                            have hNe : σ' ≠ σ0 := fun hEq => by subst hEq; exact hNotIn hIn0
                            unfold EventLeavesScopeUnchanged
                            repeat (first
                              | constructor
                              | (intro _ _ hEq; injection hEq with _ hS _; exact hNe hS.symm)
                              | (intro _ _ _ _ _; exact CommittedEvent.noConfusion)
                              | (intro _ _ _ _; exact CommittedEvent.noConfusion)
                              | (intro _ _ _; exact CommittedEvent.noConfusion)
                              | (intro _ _; exact CommittedEvent.noConfusion)
                              | (intro _; exact CommittedEvent.noConfusion))
                          rcases he with rfl | rfl | rfl
                          · exact hMk hInP sPriv.homeLog
                          · exact hMk hInE sExp.homeLog
                          · exact hMk hInI sInb.homeLog
                        · intro e he _; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
                          rcases he with rfl | rfl | rfl <;>
                          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
        | _ =>
          dsimp only at hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          refine ⟨⟨hIn, fun _ => PolicyPatch.noConfusion⟩, ?_, ?_, ?_, ?_, ?_⟩
          · intro e he; simp only [List.mem_singleton] at he; subst he
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
          · intro e he _ _; simp only [List.mem_singleton] at he; subst he
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
          · intro e he _; simp only [List.mem_singleton] at he; subst he; exact CommittedEvent.noConfusion
          · intro e he σ' hNotIn; simp only [List.mem_singleton] at he; subst he
            have hNe : σ' ≠ σ := fun hEq => by subst hEq; exact hNotIn hIn
            unfold EventLeavesScopeUnchanged
            repeat (first
              | constructor
              | (intro _ _ hEq; injection hEq with _ hS _; exact hNe hS.symm)
              | (intro _ _ _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _ _; exact CommittedEvent.noConfusion)
              | (intro _ _; exact CommittedEvent.noConfusion)
              | (intro _; exact CommittedEvent.noConfusion))
          · intro e he _; simp only [List.mem_singleton] at he; subst he
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩

theorem applyGlobal_preserves_recoveryEpoch {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) {ev : CommittedEvent}
    (hEv : IsNonInitWellFormedEvent ev) {v : NodeId} {ep : Nat}
    (hNoInc : ∀ s0, ev ≠ .evIncRecoveryEpoch s0 v)
    (hCur : ∃ nst, M.nodeState v = some nst ∧ nst.recoveryEpoch = ep) :
    ∃ nst', (applyGlobal cfg M (eventStream ev, ev)).nodeState v = some nst' ∧
      nst'.recoveryEpoch = ep := by
  obtain ⟨nst, hN, hEp⟩ := hCur
  have hP' := applyGlobal_nonInit_preserves_placement cfg M ev hP hEv
  by_cases hRot : ∃ s0 anchors, ev = .evRotateAnchors s0 v anchors
  · obtain ⟨s0, anchors, rfl⟩ := hRot
    obtain ⟨st, hL, hLookN⟩ := (nodeState_iff_placement hP v nst).mp hN
    by_cases hLog : s0 = nst.homeLog
    · subst hLog
      refine ⟨{ nst with recoveryAnchors := anchors }, ?_, hEp⟩
      apply nodeState_eq_of_placement hP' (ℓ := nst.homeLog)
      · unfold applyGlobal; dsimp only [eventStream]
        exact mapLookup_streamMapSet_self nst.homeLog _ M.streams
      · unfold applyLocal localAt; simp [eventStream, hL, hLookN]
    · refine ⟨nst, ?_, hEp⟩
      apply nodeState_eq_of_placement hP' (ℓ := nst.homeLog)
      · unfold applyGlobal; dsimp only [eventStream]
        rw [mapLookup_streamMapSet_ne (Ne.symm hLog)]
        exact hL
      · exact hLookN
  · have hUnch : EventLeavesNodeUnchanged v ev := by
      refine ⟨hEv.1, hNoInc, ?_⟩
      intro s0 anchors hEq
      exact hRot ⟨s0, anchors, hEq⟩
    rw [applyGlobal_leaves_nodeState_unchanged hP hEv hUnch]
    exact ⟨nst, hN, hEp⟩

theorem foldEvents_preserves_recoveryEpoch {cfg : Config} {M : MatState}
    (evs : List CommittedEvent) (hP : MatPlacementWF cfg M)
    (hNonInit : ∀ e ∈ evs, IsNonInitWellFormedEvent e)
    {v : NodeId} {ep : Nat}
    (hNoInc : ∀ e ∈ evs, ∀ s0, e ≠ .evIncRecoveryEpoch s0 v)
    (hCur : ∃ nst, M.nodeState v = some nst ∧ nst.recoveryEpoch = ep) :
    ∃ nst', ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M).nodeState v =
      some nst' ∧ nst'.recoveryEpoch = ep := by
  induction evs generalizing M with
  | nil => exact hCur
  | cons ev rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    have hEv := hNonInit ev (List.Mem.head rest)
    have hP1 := applyGlobal_nonInit_preserves_placement cfg M ev hP hEv
    have hCur1 := applyGlobal_preserves_recoveryEpoch hP hEv
      (hNoInc ev (List.Mem.head rest)) hCur
    exact ih hP1 (fun e he => hNonInit e (List.Mem.tail _ he))
      (fun e he => hNoInc e (List.Mem.tail _ he)) hCur1

/- @tracks M28 -> [C2, P6, P7, P9, P30] -/
theorem Safe_RecoveryScopeIsolation_RejectsOutsideScope (s : State)
    (p : PrincipalId) (v : NodeId) (pkRec : PubKey) (sig : Sig) (op : CoreOp)
    (hNotAllowed : ¬ AllowedScopeRecOp s.mat v op) :
    step s (.lblPrincipal p (.scopeRecSig v pkRec sig) op) = none := by
  cases hStep : step s (.lblPrincipal p (.scopeRecSig v pkRec sig) op) with
  | none => rfl
  | some s' =>
    exfalso
    unfold step at hStep
    dsimp only at hStep
    cases hNV : s.mat.nodeState v with
    | none => simp [hNV] at hStep
    | some nst =>
      simp only [hNV] at hStep
      obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
      cases hEx : execCoreOp s (.root p) p none
          (fun σ => if σ ∈ s.mat.nodeScopes v then some (recoveryMaskForNode s.mat v) else none)
          true (some v) none .directOrDelegated op with
      | none => rw [hEx] at hStep; simp at hStep
      | some pair =>
        rcases pair with ⟨opEvs, extra⟩
        exact hNotAllowed (execCoreOp_scopeRec_characterization hEx).1

/- @tracks M28 -> [C2, P6, P7, P9, P30] -/
theorem Safe_RecoveryScopeIsolation {s s' : State}
    {p : PrincipalId} {v : NodeId} {pkRec : PubKey} {sig : Sig} {op : CoreOp}
    (hP : MatPlacementWF s.cfg s.mat)
    (hStep : step s (.lblPrincipal p (.scopeRecSig v pkRec sig) op) = some s') :
    AllowedScopeRecOp s.mat v op ∧
    (∃ nst nst', s.mat.nodeState v = some nst ∧ s'.mat.nodeState v = some nst' ∧
      nst'.recoveryEpoch = nst.recoveryEpoch + 1) ∧
    (∀ v' : NodeId, v' ≠ v → s'.mat.nodeState v' = s.mat.nodeState v') ∧
    (∀ σ' : ScopeId, σ' ∉ s.mat.nodeScopes v → s'.mat.scopeState σ' = s.mat.scopeState σ') ∧
    (∀ q : PrincipalId,
      (s'.mat.prinState s'.cfg q).map (·.authBinding) =
        (s.mat.prinState s.cfg q).map (·.authBinding)) := by
  have hCfg : s'.cfg = s.cfg := step_preserves_cfg hStep
  unfold step at hStep
  dsimp only at hStep
  cases hNV : s.mat.nodeState v with
  | none => simp [hNV] at hStep
  | some nst =>
    simp only [hNV] at hStep
    obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
    cases hEx : execCoreOp s (.root p) p none
        (fun σ => if σ ∈ s.mat.nodeScopes v then some (recoveryMaskForNode s.mat v) else none)
        true (some v) none .directOrDelegated op with
    | none => rw [hEx] at hStep; simp at hStep
    | some pair =>
      rcases pair with ⟨opEvs, extra⟩
      rw [hEx] at hStep
      dsimp only at hStep
      injection hStep with hCommit
      subst hCommit
      obtain ⟨hAllowed, hNonInitOp, hNodesOp, hNoIncOp, hScopesOp, hAuthOp⟩ :=
        execCoreOp_scopeRec_characterization hEx
      let ev0 := CommittedEvent.evIncRecoveryEpoch nst.homeLog v
      have hEv0WF : IsNonInitWellFormedEvent ev0 :=
        ⟨fun _ _ _ => CommittedEvent.noConfusion,
         fun _ _ _ => CommittedEvent.noConfusion,
         fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
      have hAllNonInit : ∀ e ∈ (ev0 :: opEvs), IsNonInitWellFormedEvent e := by
        intro e he
        cases List.mem_cons.mp he with
        | inl hH => subst hH; exact hEv0WF
        | inr hT => exact hNonInitOp e hT
      refine ⟨hAllowed, ?_, ?_, ?_, ?_⟩
      · -- (a) recoveryEpoch increments by 1
        unfold commitEvents
        dsimp only
        rw [List.map_cons, List.foldl_cons]
        have hM0 := applyGlobal_evIncRecoveryEpoch_self hP hNV
        have hP0 := applyGlobal_nonInit_preserves_placement s.cfg s.mat ev0 hP hEv0WF
        obtain ⟨nst', hNFinal, hEpFinal⟩ := foldEvents_preserves_recoveryEpoch opEvs hP0
          hNonInitOp hNoIncOp ⟨{ nst with recoveryEpoch := nst.recoveryEpoch + 1 }, hM0, rfl⟩
        exact ⟨nst, nst', rfl, hNFinal, hEpFinal⟩
      · -- (c.1) other nodes unchanged
        intro v' hNe
        unfold commitEvents; dsimp only
        apply foldEvents_leaves_nodeState_unchanged (ev0 :: opEvs) hP hAllNonInit
        intro e he
        cases List.mem_cons.mp he with
        | inl hH =>
          subst hH
          refine ⟨fun _ _ _ => CommittedEvent.noConfusion, ?_, fun _ _ => CommittedEvent.noConfusion⟩
          intro _ hEq; injection hEq with _ hV; exact hNe hV.symm
        | inr hT => exact hNodesOp e hT v' hNe
      · -- (c.2) scopes outside `nodeScopes v` unchanged
        intro σ' hNotIn
        unfold commitEvents; dsimp only
        apply foldEvents_leaves_scopeState_unchanged (ev0 :: opEvs) hP hAllNonInit
        intro e he
        cases List.mem_cons.mp he with
        | inl hH =>
          subst hH
          unfold EventLeavesScopeUnchanged
          repeat (first | constructor | (intro _ _ _ _ _; exact CommittedEvent.noConfusion) |
            (intro _ _ _ _; exact CommittedEvent.noConfusion) |
            (intro _ _ _; exact CommittedEvent.noConfusion) |
            (intro _ _; exact CommittedEvent.noConfusion) |
            (intro _; exact CommittedEvent.noConfusion))
        | inr hT => exact hScopesOp e hT σ' hNotIn
      · -- (c.3) all principal `authBinding`s unchanged
        intro q
        rw [hCfg]
        unfold commitEvents; dsimp only
        apply foldEvents_leaves_authBinding_unchanged s.cfg s.mat (ev0 :: opEvs) q
        intro e he
        cases List.mem_cons.mp he with
        | inl hH =>
          subst hH
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion,
                 fun _ _ => CommittedEvent.noConfusion,
                 fun _ _ _ => CommittedEvent.noConfusion⟩
        | inr hT => exact hAuthOp e hT q

/-- Multi-step `H2` lockout (ExtClaim-only switch + broken verifier + `OwnerOnly` + `admins = []` + session expiry)
    and `ScopeRecSig` functional repair witness as a genuine `Steps` trace. -/
def h2TraceGens : List (State → Label) :=
  let artVerM1 : Artifact :=
    { kind := .verifier, author := Falsify.pM1, reqPrims := [Falsify.uHttpAttest, uBoot],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 1099 }
  let dVerM1 := artifactDigest artVerM1
  let kVerM1 : SymbolKey := ⟨9⟩
  let artBrokenDoc : Artifact :=
    { kind := .document, author := Falsify.pM1, reqPrims := [uPure],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 9999 }
  let dBroken := artifactDigest artBrokenDoc
  let pkEph1 := Falsify.pkOf 710
  let skEph1 := Falsify.skOf 710
  let reqM1 : ReqId := ⟨20⟩
  let tokM1 : SessionId := ⟨77⟩
  let pkEph2 := Falsify.pkOf 711
  let skEph2 := Falsify.skOf 711
  let reqM1Fixed : ReqId := ⟨22⟩
  [ fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opManagePolicy Falsify.v0Priv (.setAdmins [Falsify.pM1, Falsify.pM2]))
  , fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opManagePolicy Falsify.v0Exp (.setAdmins [Falsify.pM1, Falsify.pM2]))
  , fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opManagePolicy Falsify.v0Inb (.setAdmins [Falsify.pM1, Falsify.pM2]))
  , fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opStoreArtifact Falsify.v0Exp artVerM1)
  , fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opSetOverlay Falsify.v0Exp kVerM1 (.localValue dVerM1))
  , fun s => Falsify.mkBootLbl s Falsify.pM2 Falsify.skM2Boot (.opUpdateAuthBinding [.extClaim (.trackVerifierSym v0 ch0 kVerM1) Falsify.issCorp Falsify.subM1])
  , fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opUpdateAuthBinding [.extClaim (.trackVerifierSym v0 ch0 kVerM1) Falsify.issCorp Falsify.subM1])
  , fun _ => .lblAuthInit reqM1 Falsify.pM1 dVerM1 Falsify.issCorp Falsify.subM1
      ⟨Falsify.skIdpM1, .msgExtClaim dVerM1 Falsify.issCorp Falsify.subM1 pkEph1⟩ pkEph1
      ⟨skEph1, .msgAuthInit reqM1 Falsify.pM1 dVerM1 Falsify.issCorp Falsify.subM1 pkEph1⟩
  , fun _ => Falsify.mkObsLbl Falsify.kBndKey reqM1 Falsify.uHttpAttest (.authVerified dVerM1 Falsify.issCorp Falsify.subM1 pkEph1)
  , fun _ => .lblAuthComplete Falsify.pM1 reqM1 tokM1 ⟨skEph1, .msgAuthDone Falsify.pM1 reqM1 tokM1⟩
  -- Self-sabotage: corrupt verifier to document, narrow v0Exp to OwnerOnly, wipe all v0 admins, expire sessions
  , fun _ => Falsify.mkSessLbl Falsify.pM1 tokM1 (.opStoreArtifact Falsify.v0Exp artBrokenDoc)
  , fun _ => Falsify.mkSessLbl Falsify.pM1 tokM1 (.opSetOverlay Falsify.v0Exp kVerM1 (.localValue dBroken))
  , fun _ => Falsify.mkSessLbl Falsify.pM1 tokM1 (.opManagePolicy Falsify.v0Exp (.setVis Visibility.ownerOnly .forwardFromGrantEpoch))
  , fun _ => Falsify.mkSessLbl Falsify.pM1 tokM1 (.opManagePolicy Falsify.v0Priv (.setAdmins []))
  , fun _ => Falsify.mkSessLbl Falsify.pM1 tokM1 (.opManagePolicy Falsify.v0Exp (.setAdmins []))
  , fun _ => Falsify.mkSessLbl Falsify.pM1 tokM1 (.opManagePolicy Falsify.v0Inb (.setAdmins []))
  , fun _ => Falsify.mkTickLbl Falsify.kBndKey 500
  -- Custodian functional repair via ScopeRecSig + clean ExtClaim re-login
  , fun s => Falsify.mkScopeRecLbl s Falsify.pCust v0 Falsify.skCustRec (.opRecoverNode v0 [Falsify.pM1, Falsify.pM2] true)
  , fun s => Falsify.mkScopeRecLbl s Falsify.pCust v0 Falsify.skCustRec (.opSetOverlay Falsify.v0Exp kVerM1 (.localValue dVerM1))
  , fun _ => .lblAuthInit reqM1Fixed Falsify.pM1 dVerM1 Falsify.issCorp Falsify.subM1
      ⟨Falsify.skIdpM1, .msgExtClaim dVerM1 Falsify.issCorp Falsify.subM1 pkEph2⟩ pkEph2
      ⟨skEph2, .msgAuthInit reqM1Fixed Falsify.pM1 dVerM1 Falsify.issCorp Falsify.subM1 pkEph2⟩
  , fun _ => Falsify.mkObsLbl Falsify.kBndKey reqM1Fixed Falsify.uHttpAttest (.authVerified dVerM1 Falsify.issCorp Falsify.subM1 pkEph2)
  , fun _ => .lblAuthComplete Falsify.pM1 reqM1Fixed ⟨78⟩ ⟨skEph2, .msgAuthDone Falsify.pM1 reqM1Fixed ⟨78⟩⟩ ]

def h2PostCheck (s : State) : Bool :=
  match s.mat.scopeState Falsify.v0Exp, s.mat.prinState s.cfg Falsify.pM1 with
  | some sstExp, some pstM1 =>
    (sstExp.vis == Visibility.publicAuth) &&
    (sstExp.admins == dedup [Falsify.pM1, Falsify.pM2]) &&
    (mapLookup ⟨78⟩ pstM1.sessions).isSome
  | _, _ => false

theorem h2GenRun_ok : checkGenRun (initState Falsify.baseConfig) h2TraceGens h2PostCheck = true := by
  decide

/- @tracks M28 -> [C2, P6, P7, P9, P30] -/
theorem Reach_LockoutAndFunctionalRepair_H2 :
    Falsify.checkH2 = true ∧
    ∃ (trace : List Label) (s' : State),
      Steps (initState Falsify.baseConfig) trace s' ∧ h2PostCheck s' = true :=
  ⟨Falsify.H2_verified, checkGenRun_sound h2GenRun_ok⟩

/-! ## 2. `M29` · Adversarial Artifact Confinement & Private Non-Interference -/

/-! ### 3.1 Capability Meet Projections & `Safe_ArtifactCapabilityConfinement` -/

theorem mem_meet_readScopes {x : ScopeId} {c1 c2 : CapMask}
    (h : x ∈ (CapMask.meet c1 c2).readScopes) :
    x ∈ c1.readScopes ∧ x ∈ c2.readScopes := by
  unfold CapMask.meet at h
  rw [mem_dedup, mem_setInter] at h
  exact h

theorem mem_meet_writeScopes {x : ScopeId} {c1 c2 : CapMask}
    (h : x ∈ (CapMask.meet c1 c2).writeScopes) :
    x ∈ c1.writeScopes ∧ x ∈ c2.writeScopes := by
  unfold CapMask.meet at h
  rw [mem_dedup, mem_setInter] at h
  exact h

theorem mem_meet_extIOPrims {u : PrimId} {c1 c2 : CapMask}
    (h : u ∈ (CapMask.meet c1 c2).extIOPrims) :
    u ∈ c1.extIOPrims ∧ u ∈ c2.extIOPrims := by
  unfold CapMask.meet at h
  rw [mem_dedup, mem_setInter] at h
  exact h

theorem mem_meet_declassifyEdges {e : ScopeId × DeclassTarget} {c1 c2 : CapMask}
    (h : e ∈ (CapMask.meet c1 c2).declassifyEdges) :
    e ∈ c1.declassifyEdges ∧ e ∈ c2.declassifyEdges := by
  unfold CapMask.meet at h
  rw [mem_dedup, mem_setInter] at h
  exact h

theorem mem_meet_delegateScopes {x : ScopeId} {c1 c2 : CapMask}
    (h : x ∈ (CapMask.meet c1 c2).delegateScopes) :
    x ∈ c1.delegateScopes ∧ x ∈ c2.delegateScopes := by
  unfold CapMask.meet at h
  rw [mem_dedup, mem_setInter] at h
  exact h

theorem mem_meet_managePolicyScopes {x : ScopeId} {c1 c2 : CapMask}
    (h : x ∈ (CapMask.meet c1 c2).managePolicyScopes) :
    x ∈ c1.managePolicyScopes ∧ x ∈ c2.managePolicyScopes := by
  unfold CapMask.meet at h
  rw [mem_dedup, mem_setInter] at h
  exact h

theorem mapLookup_emitAskMeet {v : NodeId} {mv : Visibility}
    {m1 m2 : List (NodeId × Visibility)}
    (h : mapLookup v (CapMask.emitAskMeet m1 m2) = some mv) :
    ∃ vis1 vis2,
      mapLookup v m1 = some vis1 ∧
      mapLookup v m2 = some vis2 ∧
      mv = Visibility.meet vis1 vis2 := by
  unfold CapMask.emitAskMeet at h
  generalize mapDom m1 = ks at h
  induction ks with
  | nil => simp [mapLookup] at h
  | cons k rest ih =>
    rw [List.foldr_cons] at h
    cases h1 : mapLookup k m1 with
    | none => simp only [h1] at h; exact ih h
    | some vis1 =>
      cases h2 : mapLookup k m2 with
      | none => simp only [h1, h2] at h; exact ih h
      | some vis2 =>
        simp only [h1, h2] at h
        by_cases hVK : v = k
        · subst hVK
          rw [mapLookup_set_self] at h
          injection h with hEq
          exact ⟨vis1, vis2, h1, h2, hEq.symm⟩
        · rw [mapLookup_set_ne hVK] at h
          exact ih h

theorem Visibility_meet_le_left (v1 v2 : Visibility) :
    Visibility.le (Visibility.meet v1 v2) v1 = true := by
  cases v1 with | mk b1 r1 =>
  cases v2 with | mk b2 r2 =>
  cases r1 with
  | allPrin =>
    cases r2 <;> simp [Visibility.le]
  | finSet p1 =>
    cases r2 with
    | allPrin =>
      simp only [Visibility.meet, Visibility.norm, Visibility.le, Bool.and_eq_true]
      refine ⟨by cases b1 <;> rfl, ?_⟩
      rw [subsetOf_iff]
      intro x hx
      exact (mem_dedup x p1).mp hx
    | finSet p2 =>
      simp only [Visibility.meet, Visibility.le, Bool.and_eq_true]
      refine ⟨by cases b1 <;> cases b2 <;> rfl, ?_⟩
      rw [subsetOf_iff]
      intro x hx
      have hInt := (mem_setInter x (dedup p1) (dedup p2)).mp hx
      exact (mem_dedup x p1).mp hInt.1

theorem Visibility_le_trans {v1 v2 v3 : Visibility}
    (h12 : Visibility.le v1 v2 = true) (h23 : Visibility.le v2 v3 = true) :
    Visibility.le v1 v3 = true := by
  cases v1 with | mk b1 r1 =>
  cases v2 with | mk b2 r2 =>
  cases v3 with | mk b3 r3 =>
  cases r3 with
  | allPrin => simp [Visibility.le]
  | finSet p3 =>
    cases r2 with
    | allPrin => simp [Visibility.le] at h23
    | finSet p2 =>
      cases r1 with
      | allPrin => simp [Visibility.le] at h12
      | finSet p1 =>
        simp only [Visibility.le, Bool.and_eq_true] at h12 h23 ⊢
        refine ⟨by cases b1 <;> cases b2 <;> cases b3 <;> simp_all, ?_⟩
        rw [subsetOf_iff] at *
        intro x hx
        exact h23.2 x (h12.2 x hx)

def frameLiveCap (s : State) (ctx : InvCtx) (σ : ScopeId) : Option CapMask :=
  match liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
  | some (_, cLive) => some (CapMask.meet ctx.cap cLive)
  | none => none

/-- Exact per-micro-op capability bound enforced by `execArtifactMicroOp`. -/
/- @tracks M29 -> [P2, P4, P9, P10, P11, P12, P13] -/
def ArtifactMicroOpBoundedByCap (s : State) (_σHost : ScopeId) (ctx : InvCtx)
    (mop : ArtifactMicroOp) : Prop :=
  match mop with
  | .mopRead σ _ _ =>
    ∃ hS, frameLiveCap s ctx σ = some hS ∧ σ ∈ hS.readScopes ∧ σ ∈ ctx.cap.readScopes
  | .mopWrite σDst _ _ =>
    ∃ hD, frameLiveCap s ctx σDst = some hD ∧ σDst ∈ hD.writeScopes ∧ σDst ∈ ctx.cap.writeScopes
  | .mopEmitAsk vTgt _ _ visAskRaw _ _ =>
    ∃ nstTgt maxVis mvCap,
      s.mat.nodeState vTgt = some nstTgt ∧
      (∃ hI, frameLiveCap s ctx nstTgt.inbScope = some hI ∧ mapLookup vTgt hI.emitAskCaps = some maxVis) ∧
      mapLookup vTgt ctx.cap.emitAskCaps = some mvCap ∧
      Visibility.le visAskRaw.norm maxVis = true ∧
      Visibility.le visAskRaw.norm mvCap = true
  | .mopExternalIO _ σDst prim _ =>
    ∃ hD, frameLiveCap s ctx σDst = some hD ∧
      prim ∈ hD.extIOPrims ∧ prim ∈ ctx.cap.extIOPrims ∧ prim ∈ s.cfg.uDep ∧
      σDst ∈ hD.writeScopes ∧ σDst ∈ ctx.cap.writeScopes
  | .mopDelegate spec =>
    spec.scopeCapMap ≠ [] ∧
    ∀ entry ∈ spec.scopeCapMap,
      ∃ hS, frameLiveCap s ctx entry.1 = some hS ∧
        entry.1 ∈ hS.delegateScopes ∧ entry.1 ∈ ctx.cap.delegateScopes ∧
        CapMask.le entry.2.1 hS = true
  | .mopManagePolicy σ patch =>
    (∀ pol, patch ≠ .setEnrollPolicy pol) ∧
    (∀ cs, patch ≠ .setCascadeSteps cs) ∧
    ∃ hS, frameLiveCap s ctx σ = some hS ∧
      σ ∈ hS.managePolicyScopes ∧ σ ∈ ctx.cap.managePolicyScopes
  | .mopMutateAuthBinding _ _ => False
  | .mopRecoverNode _ _ _ => False
  | .mopForgeObservation _ _ _ => False

theorem frameLiveCap_subset_ctxCap {s : State} {ctx : InvCtx} {σ : ScopeId} {hS : CapMask}
    (h : frameLiveCap s ctx σ = some hS) :
    (∀ x ∈ hS.readScopes, x ∈ ctx.cap.readScopes) ∧
    (∀ x ∈ hS.writeScopes, x ∈ ctx.cap.writeScopes) ∧
    (∀ u ∈ hS.extIOPrims, u ∈ ctx.cap.extIOPrims) ∧
    (∀ e ∈ hS.declassifyEdges, e ∈ ctx.cap.declassifyEdges) ∧
    (∀ x ∈ hS.delegateScopes, x ∈ ctx.cap.delegateScopes) ∧
    (∀ x ∈ hS.managePolicyScopes, x ∈ ctx.cap.managePolicyScopes) ∧
    (∀ v mv, mapLookup v hS.emitAskCaps = some mv →
      ∃ mvCap, mapLookup v ctx.cap.emitAskCaps = some mvCap ∧ Visibility.le mv mvCap = true) := by
  unfold frameLiveCap at h
  cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
  | none => rw [hLA] at h; cases h
  | some pair =>
    rcases pair with ⟨_, cLive⟩
    rw [hLA] at h
    injection h with hEq
    subst hEq
    refine ⟨fun _ hx => (mem_meet_readScopes hx).1,
            fun _ hx => (mem_meet_writeScopes hx).1,
            fun _ hu => (mem_meet_extIOPrims hu).1,
            fun _ he => (mem_meet_declassifyEdges he).1,
            fun _ hx => (mem_meet_delegateScopes hx).1,
            fun _ hx => (mem_meet_managePolicyScopes hx).1, ?_⟩
    intro v mv hLook
    unfold CapMask.meet at hLook
    obtain ⟨vis1, vis2, h1, _, hMeet⟩ := mapLookup_emitAskMeet hLook
    subst hMeet
    exact ⟨vis1, h1, Visibility_meet_le_left vis1 vis2⟩

theorem foldCreateDelegationSlices_cap_bound {cfg : Config} {M : MatState} {caller : ActorId}
    {capAtScope : ScopeId → Option CapMask} {reactiveTaint? : Option ScopeId}
    {linkId : DelegationId} {entries : List (ScopeId × (CapMask × GrantHistoryMode))}
    {sliceEvs : List CommittedEvent} {domScopes : List ScopeId}
    (h : foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId entries =
      some (sliceEvs, domScopes)) :
    ∀ entry ∈ entries,
      ∃ hS, capAtScope entry.1 = some hS ∧
        entry.1 ∈ hS.delegateScopes ∧ CapMask.le entry.2.1 hS = true := by
  induction entries generalizing sliceEvs domScopes with
  | nil => intro _ hMem; cases hMem
  | cons hd tl ih =>
    rcases hd with ⟨σ, reqMask, hMode⟩
    unfold foldCreateDelegationSlices at h
    rw [List.foldr_cons] at h
    have hFoldEq : List.foldr (stepCreateDelegationSlice cfg M caller capAtScope reactiveTaint? linkId)
        (some ([], [])) tl =
        foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId tl := rfl
    rw [hFoldEq] at h
    unfold stepCreateDelegationSlice at h
    dsimp only at h
    cases hRec : foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId tl with
    | none => rw [hRec] at h; simp at h
    | some pRec =>
      rcases pRec with ⟨evAcc, scAcc⟩
      cases hSc : M.scopeState σ with
      | none => rw [hRec, hSc] at h; simp at h
      | some sst =>
        cases hCC : capAtScope σ with
        | none => rw [hRec, hSc, hCC] at h; simp at h
        | some cCaller =>
          rw [hRec, hSc, hCC] at h
          dsimp only at h
          obtain ⟨hCond, _⟩ := ite_some_none_eq_some h
          simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
          intro entry hMem
          cases List.mem_cons.mp hMem with
          | inl hHead =>
            subst hHead
            exact ⟨cCaller, hCC, hCond.1.1.1, hCond.1.1.2⟩
          | inr hTail =>
            exact ih hRec entry hTail

/- @tracks M29 -> [P2, P4, P9, P10, P11, P12, P13] -/
theorem Safe_ArtifactForbiddenMicroOps (s : State) (invId : InvId) :
    (∀ p rules, step s (.lblArtifactOp invId (.mopMutateAuthBinding p rules)) = none) ∧
    (∀ v adm rv, step s (.lblArtifactOp invId (.mopRecoverNode v adm rv)) = none) ∧
    (∀ req u out, step s (.lblArtifactOp invId (.mopForgeObservation req u out)) = none) := by
  refine ⟨?_, ?_, ?_⟩
  · intro p rules
    unfold step; dsimp only
    cases s.mat.findOpenFrame invId with
    | none => rfl
    | some t =>
      rcases t with ⟨ℓH, σH, ctx⟩
      dsimp only
      cases mapLookup ℓH s.mat.streams with
      | none => rfl
      | some stH =>
        dsimp only
        cases mapLookup σH stH.scopes with
        | none => rfl
        | some sstH =>
          dsimp only
          unfold execArtifactMicroOp
          split <;> rfl
  · intro v adm rv
    unfold step; dsimp only
    cases s.mat.findOpenFrame invId with
    | none => rfl
    | some t =>
      rcases t with ⟨ℓH, σH, ctx⟩
      dsimp only
      cases mapLookup ℓH s.mat.streams with
      | none => rfl
      | some stH =>
        dsimp only
        cases mapLookup σH stH.scopes with
        | none => rfl
        | some sstH =>
          dsimp only
          unfold execArtifactMicroOp
          split <;> rfl
  · intro req u out
    unfold step; dsimp only
    cases s.mat.findOpenFrame invId with
    | none => rfl
    | some t =>
      rcases t with ⟨ℓH, σH, ctx⟩
      dsimp only
      cases mapLookup ℓH s.mat.streams with
      | none => rfl
      | some stH =>
        dsimp only
        cases mapLookup σH stH.scopes with
        | none => rfl
        | some sstH =>
          dsimp only
          unfold execArtifactMicroOp
          split <;> rfl

/- @tracks M29 -> [P2, P4, P9, P10, P11, P12, P13] -/
theorem Safe_ArtifactCapabilityConfinement {s s' : State} {invId : InvId} {mop : ArtifactMicroOp}
    (hStep : step s (.lblArtifactOp invId mop) = some s') :
    ∃ ℓHost σHost ctx,
      s.mat.findOpenFrame invId = some (ℓHost, σHost, ctx) ∧
      ctx.frameFuel ≥ 1 ∧
      ArtifactMicroOpBoundedByCap s σHost ctx mop := by
  unfold step at hStep
  dsimp only at hStep
  cases hOF : s.mat.findOpenFrame invId with
  | none => simp [hOF] at hStep
  | some triple =>
    rcases triple with ⟨ℓHost, σHost, ctx⟩
    simp only [hOF] at hStep
    cases hLH : mapLookup ℓHost s.mat.streams with
    | none => simp [hLH] at hStep
    | some stHost =>
      simp only [hLH] at hStep
      cases hSH : mapLookup σHost stHost.scopes with
      | none => simp [hSH] at hStep
      | some sstHost =>
        simp only [hSH] at hStep
        obtain ⟨hFrameOk, hStep⟩ := ite_none_eq_some hStep
        simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hFrameOk
        have hFuel : ctx.frameFuel ≥ 1 := Nat.not_lt.mp hFrameOk.2
        cases hEx : execArtifactMicroOp s ℓHost σHost ctx mop with
        | none => simp [hEx] at hStep
        | some evs =>
          refine ⟨ℓHost, σHost, ctx, rfl, hFuel, ?_⟩
          cases mop with
          | mopMutateAuthBinding _ _ => unfold execArtifactMicroOp at hEx; simp at hEx
          | mopRecoverNode _ _ _ => unfold execArtifactMicroOp at hEx; simp at hEx
          | mopForgeObservation _ _ _ => unfold execArtifactMicroOp at hEx; simp at hEx
          | mopRead σ k dstReg =>
            unfold execArtifactMicroOp at hEx; dsimp only at hEx
            cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
            | none => simp [hLA] at hEx
            | some pLA =>
              rcases pLA with ⟨_, cLive⟩
              have hC : frameLiveCap s ctx σ = some (CapMask.meet ctx.cap cLive) := by
                unfold frameLiveCap; simp [hLA]
              cases hCR : checkScopeRead s.cfg s.mat ctx.caller ctx.chain? σ with
              | none => simp [hLA, hCR] at hEx
              | some _ =>
                cases hSc : s.mat.scopeState σ with
                | none => simp [hLA, hCR, hSc] at hEx
                | some _ =>
                  simp only [hLA, hCR, hSc] at hEx
                  obtain ⟨hInF, _⟩ := ite_none_eq_some hEx
                  simp only [Bool.not_eq_false', decide_eq_true_eq] at hInF
                  exact ⟨_, hC, hInF, (frameLiveCap_subset_ctxCap hC).1 σ hInF⟩
          | mopWrite σDst k expr =>
            unfold execArtifactMicroOp at hEx; dsimp only at hEx
            cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst with
            | none => simp [hLA] at hEx
            | some pLA =>
              rcases pLA with ⟨_, cLive⟩
              have hC : frameLiveCap s ctx σDst = some (CapMask.meet ctx.cap cLive) := by
                unfold frameLiveCap; simp [hLA]
              cases hSc : s.mat.scopeState σDst with
              | none => simp [hLA, hSc] at hEx
              | some _ =>
                simp only [hLA, hSc] at hEx
                obtain ⟨hCond, _⟩ := ite_some_none_eq_some hEx
                simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
                exact ⟨_, hC, hCond.1, (frameLiveCap_subset_ctxCap hC).2.1 σDst hCond.1⟩
          | mopEmitAsk vTgt reqId reqPrims visAskRaw allowFwd expr =>
            unfold execArtifactMicroOp at hEx; dsimp only at hEx
            cases hNT : s.mat.nodeState vTgt with
            | none => simp [hNT] at hEx
            | some nstTgt =>
              simp only [hNT] at hEx
              cases hSc : s.mat.scopeState nstTgt.inbScope with
              | none => simp [hSc] at hEx
              | some sstInb =>
                simp only [hSc] at hEx
                cases hLAI : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? nstTgt.inbScope with
                | none => simp [hLAI] at hEx
                | some pLAI =>
                  rcases pLAI with ⟨_, cLiveI⟩
                  have hCI : frameLiveCap s ctx nstTgt.inbScope = some (CapMask.meet ctx.cap cLiveI) := by
                    unfold frameLiveCap; simp [hLAI]
                  simp only [hLAI] at hEx
                  cases hLookI : mapLookup vTgt (CapMask.meet ctx.cap cLiveI).emitAskCaps with
                  | none => simp [hLookI] at hEx
                  | some maxVis =>
                    simp only [hLookI] at hEx
                    obtain ⟨hVisAndTaint, _⟩ := ite_none_eq_some hEx
                    simp only [Bool.or_eq_false_iff, Bool.not_eq_false'] at hVisAndTaint
                    obtain ⟨mvCap, hLookCap, hLeCap⟩ :=
                      (frameLiveCap_subset_ctxCap hCI).2.2.2.2.2.2 vTgt maxVis hLookI
                    exact ⟨nstTgt, maxVis, mvCap, hNT, ⟨_, hCI, hLookI⟩, hLookCap,
                      hVisAndTaint.1, Visibility_le_trans hVisAndTaint.1 hLeCap⟩
          | mopExternalIO reqId σDst prim expr =>
            unfold execArtifactMicroOp at hEx; dsimp only at hEx
            obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
            cases hSc : s.mat.scopeState σDst with
            | none => simp [hSc] at hEx
            | some _ =>
              cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst with
              | none => simp [hSc, hLA] at hEx
              | some pLA =>
                rcases pLA with ⟨_, cLive⟩
                have hC : frameLiveCap s ctx σDst = some (CapMask.meet ctx.cap cLive) := by
                  unfold frameLiveCap; simp [hLA]
                simp only [hSc, hLA] at hEx
                obtain ⟨hCond, _⟩ := ite_some_none_eq_some hEx
                simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
                have hSub := frameLiveCap_subset_ctxCap hC
                exact ⟨_, hC, hCond.1.1.1.1, hSub.2.2.1 prim hCond.1.1.1.1, hCond.1.1.1.2,
                  hCond.1.1.2, hSub.2.1 σDst hCond.1.1.2⟩
          | mopDelegate spec =>
            unfold execArtifactMicroOp at hEx; dsimp only at hEx
            change (match execCoreOp s ctx.caller ctx.rootPrin ctx.chain? (frameLiveCap s ctx) false
                none none (.artifactOp ctx.hopBudget) (.opCreateDelegation spec) with
              | some (dEvs, _) => _
              | none => none) = some evs at hEx
            cases hCore : execCoreOp s ctx.caller ctx.rootPrin ctx.chain? (frameLiveCap s ctx) false
                none none (.artifactOp ctx.hopBudget) (.opCreateDelegation spec) with
            | none => rw [hCore] at hEx; cases hEx
            | some pair =>
              rcases pair with ⟨dEvs, _⟩
              unfold execCoreOp at hCore; dsimp only at hCore
              obtain ⟨hNonEmpty, hCore⟩ := ite_none_eq_some hCore
              obtain ⟨_, hCore⟩ := ite_none_eq_some hCore
              obtain ⟨_, hCore⟩ := ite_none_eq_some hCore
              simp only [Bool.or_eq_false_iff] at hNonEmpty
              have hMapNE : spec.scopeCapMap ≠ [] := by
                intro hNil; rw [hNil] at hNonEmpty; simp [List.isEmpty] at hNonEmpty
              cases hSlices : foldCreateDelegationSlices s.cfg s.mat ctx.caller (frameLiveCap s ctx)
                  none spec.id spec.scopeCapMap with
              | none => rw [hSlices] at hCore; simp at hCore
              | some sp =>
                refine ⟨hMapNE, ?_⟩
                intro entry hMem
                obtain ⟨hS, hC, hInDel, hLe⟩ := foldCreateDelegationSlices_cap_bound hSlices entry hMem
                exact ⟨hS, hC, hInDel, (frameLiveCap_subset_ctxCap hC).2.2.2.2.1 entry.1 hInDel, hLe⟩
          | mopManagePolicy σ patch =>
            unfold execArtifactMicroOp at hEx; dsimp only at hEx
            cases patch with
            | setEnrollPolicy _ => simp at hEx
            | setCascadeSteps _ => simp at hEx
            | _ =>
              dsimp only at hEx
              cases hSc : s.mat.scopeState σ with
              | none => simp [hSc] at hEx
              | some _ =>
                cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
                | none => simp [hSc, hLA] at hEx
                | some pLA =>
                  rcases pLA with ⟨_, cLive⟩
                  have hC : frameLiveCap s ctx σ = some (CapMask.meet ctx.cap cLive) := by
                    unfold frameLiveCap; simp [hLA]
                  simp only [hSc, hLA] at hEx
                  obtain ⟨hCond, _⟩ := ite_some_none_eq_some hEx
                  simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
                  exact ⟨fun _ => PolicyPatch.noConfusion, fun _ => PolicyPatch.noConfusion, _, hC, hCond.1,
                    (frameLiveCap_subset_ctxCap hC).2.2.2.2.2.1 σ hCond.1⟩

/-! ### 3.2 Operational Taint Gate & Exact 2-Run Relational Non-Interference (`Safe_NoUnauthorizedDeclassification`) -/

def mopDeclassTarget? : ArtifactMicroOp → Option DeclassTarget
  | .mopWrite σDst _ _ => some (.toScope σDst)
  | .mopEmitAsk vTgt _ _ _ _ _ => some (.toInbox vTgt)
  | .mopExternalIO _ _ prim _ => some (.toExtIO prim)
  | _ => none

def mopDeclassTargets (σHost : ScopeId) : ArtifactMicroOp → List DeclassTarget
  | .mopWrite σDst _ _ => [.toScope σDst]
  | .mopEmitAsk vTgt _ _ _ _ _ => [.toInbox vTgt]
  | .mopExternalIO _ σDst prim _ => [.toExtIO prim, .toScope σDst]
  | .mopDelegate spec => .toScope σHost :: spec.scopeCapMap.map (fun (σ, _) => .toScope σ)
  | .mopManagePolicy σ _ => [.toScope σ]
  | _ => []

theorem list_all_false_of_mem {α : Type} {p : α → Bool} {x : α} {xs : List α}
    (hMem : x ∈ xs) (hFalse : p x = false) : xs.all p = false := by
  induction xs with
  | nil => cases hMem
  | cons y ys ih =>
    cases List.mem_cons.mp hMem with
    | inl hEq =>
      subst hEq
      simp [List.all_cons, hFalse]
    | inr hTail =>
      simp [List.all_cons, ih hTail]

/- @tracks M29 -> [P2, P4, P9, P10, P11, P12, P13] -/
theorem Safe_NoUnauthorizedDeclassification_TaintGate_Full (s : State) (invId : InvId)
    (ℓHost : LogId) (σHost σ_priv : ScopeId) (ctx : InvCtx) (mop : ArtifactMicroOp)
    (dst : DeclassTarget)
    (hFrame : s.mat.findOpenFrame invId = some (ℓHost, σHost, ctx))
    (hTaint : σ_priv ∈ ctx.taintedBy)
    (hTarget : dst ∈ mopDeclassTargets σHost mop)
    (hNeSelf : dst ≠ .toScope σ_priv)
    (hNoEdge : ∀ hS, frameLiveCap s ctx σ_priv = some hS → (σ_priv, dst) ∉ hS.declassifyEdges) :
    step s (.lblArtifactOp invId mop) = none := by
  cases hStep : step s (.lblArtifactOp invId mop) with
  | none => rfl
  | some s' =>
    exfalso
    unfold step at hStep
    dsimp only at hStep
    rw [hFrame] at hStep
    dsimp only at hStep
    cases hLH : mapLookup ℓHost s.mat.streams with
    | none => simp [hLH] at hStep
    | some stH =>
      simp only [hLH] at hStep
      cases hSH : mapLookup σHost stH.scopes with
      | none => simp [hSH] at hStep
      | some sstH =>
        simp only [hSH] at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases hEx : execArtifactMicroOp s ℓHost σHost ctx mop with
        | none => simp [hEx] at hStep
        | some evs =>
          have hTaintElemFalse :
              (match dst with
               | .toScope σDst =>
                 if σ_priv == σDst then true
                 else match frameLiveCap s ctx σ_priv with
                      | some hS => decide ((σ_priv, dst) ∈ hS.declassifyEdges)
                      | none => false
               | _ =>
                 match frameLiveCap s ctx σ_priv with
                 | some hS => decide ((σ_priv, dst) ∈ hS.declassifyEdges)
                 | none => false) = false := by
            cases dst with
            | toScope σDst =>
              have hNeSc : (σ_priv == σDst) = false :=
                beq_eq_false_iff_ne.mpr (fun hEq => hNeSelf (by rw [hEq]))
              simp only [hNeSc, Bool.false_eq_true, ↓reduceIte]
              cases hFC : frameLiveCap s ctx σ_priv with
              | none => rfl
              | some hS => exact decide_eq_false (hNoEdge hS hFC)
            | toInbox vTgt =>
              dsimp only
              cases hFC : frameLiveCap s ctx σ_priv with
              | none => rfl
              | some hS => exact decide_eq_false (hNoEdge hS hFC)
            | toExtIO prim =>
              dsimp only
              cases hFC : frameLiveCap s ctx σ_priv with
              | none => rfl
              | some hS => exact decide_eq_false (hNoEdge hS hFC)
          cases mop with
          | mopWrite σDst k expr =>
            simp only [mopDeclassTargets, List.mem_singleton] at hTarget
            subst hTarget
            unfold execArtifactMicroOp at hEx; dsimp only at hEx
            cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst with
            | none => simp [hLA] at hEx
            | some pLA =>
              rcases pLA with ⟨_, cLive⟩
              cases hSc : s.mat.scopeState σDst with
              | none => simp [hLA, hSc] at hEx
              | some sstDst =>
                simp only [hLA, hSc] at hEx
                obtain ⟨hCond, _⟩ := ite_some_none_eq_some hEx
                simp only [Bool.and_eq_true] at hCond
                unfold frameLiveCap at hTaintElemFalse
                dsimp only at hTaintElemFalse
                have hElemT := List.all_eq_true.mp hCond.2 σ_priv hTaint
                exact Bool.false_ne_true (hTaintElemFalse.symm.trans hElemT)
          | mopEmitAsk vTgt reqId reqPrims visAskRaw allowFwd expr =>
            simp only [mopDeclassTargets, List.mem_singleton] at hTarget
            subst hTarget
            unfold execArtifactMicroOp at hEx; dsimp only at hEx
            cases hNT : s.mat.nodeState vTgt with
            | none => simp [hNT] at hEx
            | some nstTgt =>
              simp only [hNT] at hEx
              cases hSc : s.mat.scopeState nstTgt.inbScope with
              | none => simp [hSc] at hEx
              | some sstInb =>
                simp only [hSc] at hEx
                cases hLAI : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? nstTgt.inbScope with
                | none => simp [hLAI] at hEx
                | some pLAI =>
                  rcases pLAI with ⟨_, cLiveI⟩
                  simp only [hLAI] at hEx
                  cases hLookI : mapLookup vTgt (CapMask.meet ctx.cap cLiveI).emitAskCaps with
                  | none => simp [hLookI] at hEx
                  | some maxVis =>
                    simp only [hLookI] at hEx
                    obtain ⟨hOr, _⟩ := ite_none_eq_some hEx
                    simp only [Bool.or_eq_false_iff, Bool.not_eq_false'] at hOr
                    unfold frameLiveCap at hTaintElemFalse
                    dsimp only at hTaintElemFalse
                    have hElemT := List.all_eq_true.mp hOr.2 σ_priv hTaint
                    exact Bool.false_ne_true (hTaintElemFalse.symm.trans hElemT)
          | mopExternalIO reqId σDst prim expr =>
            simp only [mopDeclassTargets, List.mem_cons, List.not_mem_nil, or_false] at hTarget
            unfold execArtifactMicroOp at hEx; dsimp only at hEx
            obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
            cases hSc : s.mat.scopeState σDst with
            | none => simp [hSc] at hEx
            | some sstDst =>
              cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst with
              | none => simp [hSc, hLA] at hEx
              | some pLA =>
                rcases pLA with ⟨_, cLive⟩
                simp only [hSc, hLA] at hEx
                obtain ⟨hCond, _⟩ := ite_some_none_eq_some hEx
                simp only [Bool.and_eq_true] at hCond
                unfold frameLiveCap at hTaintElemFalse
                rcases hTarget with rfl | rfl
                · dsimp only at hTaintElemFalse
                  have hElemT := List.all_eq_true.mp hCond.1.2 σ_priv hTaint
                  exact Bool.false_ne_true (hTaintElemFalse.symm.trans hElemT)
                · dsimp only at hTaintElemFalse
                  have hElemT := List.all_eq_true.mp hCond.2 σ_priv hTaint
                  exact Bool.false_ne_true (hTaintElemFalse.symm.trans hElemT)
          | mopDelegate spec =>
            simp only [mopDeclassTargets, List.mem_cons, List.mem_map] at hTarget
            unfold execArtifactMicroOp at hEx; dsimp only at hEx
            let hLiveFn : ScopeId → Option CapMask := fun σ =>
              match liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
              | some (_, cLive) => some (CapMask.meet ctx.cap cLive)
              | none => none
            let checkFT (d0 : DeclassTarget) : Bool :=
              ctx.taintedBy.all fun σSrc =>
                match d0 with
                | .toScope σDst =>
                  if σSrc == σDst then true
                  else match hLiveFn σSrc with | some hS => decide ((σSrc, d0) ∈ hS.declassifyEdges) | none => false
                | _ => match hLiveFn σSrc with | some hS => decide ((σSrc, d0) ∈ hS.declassifyEdges) | none => false
            change (match execCoreOp s ctx.caller ctx.rootPrin ctx.chain? hLiveFn false none none
                (.artifactOp ctx.hopBudget) (.opCreateDelegation spec) with
              | some (dEvs, _) =>
                if checkFT (.toScope σHost) && (spec.scopeCapMap.all fun (σ, _) => checkFT (.toScope σ)) then
                  some (CommittedEvent.evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy :: dEvs)
                else none
              | none => none) = some evs at hEx
            cases hCore : execCoreOp s ctx.caller ctx.rootPrin ctx.chain? hLiveFn false none none
                (.artifactOp ctx.hopBudget) (.opCreateDelegation spec) with
            | none => rw [hCore] at hEx; cases hEx
            | some pair =>
              rcases pair with ⟨dEvs, _⟩
              rw [hCore] at hEx; dsimp only at hEx
              obtain ⟨hCond, _⟩ := ite_some_none_eq_some hEx
              simp only [Bool.and_eq_true] at hCond
              unfold frameLiveCap at hTaintElemFalse
              rcases hTarget with rfl | ⟨⟨σD, mD⟩, hMemD, rfl⟩
              · have hElemT := List.all_eq_true.mp hCond.1 σ_priv hTaint
                exact Bool.false_ne_true (hTaintElemFalse.symm.trans hElemT)
              · have hScopeOk := List.all_eq_true.mp hCond.2 (σD, mD) hMemD
                have hElemT := List.all_eq_true.mp hScopeOk σ_priv hTaint
                exact Bool.false_ne_true (hTaintElemFalse.symm.trans hElemT)
          | mopManagePolicy σ patch =>
            simp only [mopDeclassTargets, List.mem_singleton] at hTarget
            subst hTarget
            unfold execArtifactMicroOp at hEx; dsimp only at hEx
            cases patch with
            | setEnrollPolicy _ => simp at hEx
            | setCascadeSteps _ => simp at hEx
            | _ =>
              dsimp only at hEx
              cases hSc : s.mat.scopeState σ with
              | none => simp [hSc] at hEx
              | some sst =>
                cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
                | none => simp [hSc, hLA] at hEx
                | some pLA =>
                  rcases pLA with ⟨_, cLive⟩
                  simp only [hSc, hLA] at hEx
                  obtain ⟨hCond, _⟩ := ite_some_none_eq_some hEx
                  simp only [Bool.and_eq_true] at hCond
                  unfold frameLiveCap at hTaintElemFalse
                  dsimp only at hTaintElemFalse
                  have hElemT := List.all_eq_true.mp hCond.2 σ_priv hTaint
                  exact Bool.false_ne_true (hTaintElemFalse.symm.trans hElemT)
          | _ => simp [mopDeclassTargets] at hTarget

/- @tracks M29 -> [P2, P4, P9, P10, P11, P12, P13] -/
theorem Safe_NoUnauthorizedDeclassification_TaintGate (s : State) (invId : InvId)
    (ℓHost : LogId) (σHost σ_priv : ScopeId) (ctx : InvCtx) (mop : ArtifactMicroOp)
    (dst : DeclassTarget)
    (hFrame : s.mat.findOpenFrame invId = some (ℓHost, σHost, ctx))
    (hTaint : σ_priv ∈ ctx.taintedBy)
    (hTarget : mopDeclassTarget? mop = some dst)
    (hNeSelf : dst ≠ .toScope σ_priv)
    (hNoEdge : ∀ hS, frameLiveCap s ctx σ_priv = some hS → (σ_priv, dst) ∉ hS.declassifyEdges) :
    step s (.lblArtifactOp invId mop) = none := by
  have hMem : dst ∈ mopDeclassTargets σHost mop := by
    cases mop <;> simp [mopDeclassTarget?, mopDeclassTargets] at hTarget ⊢
    all_goals first | exact hTarget.symm | exact Or.inl hTarget.symm
  exact Safe_NoUnauthorizedDeclassification_TaintGate_Full s invId ℓHost σHost σ_priv ctx mop dst
    hFrame hTaint hMem hNeSelf hNoEdge

/-- Low-projection scrubbing `sst.data` at `σ_priv` and `frame.readBuf` of frames with `σ_priv ∈ frame.taintedBy`. -/
def scrubInvCtx (σ_priv : ScopeId) (ctx : InvCtx) : InvCtx :=
  if σ_priv ∈ ctx.taintedBy then { ctx with readBuf := [] } else ctx

def scrubScope (σ_priv : ScopeId) (σ : ScopeId) (sst : ScopeLocalState) : ScopeLocalState :=
  { sst with
    data := if σ == σ_priv then [] else sst.data
    invFrames := sst.invFrames.map (fun (id, ctx) => (id, scrubInvCtx σ_priv ctx)) }

def scrubStream (σ_priv : ScopeId) (st : StreamState) : StreamState :=
  { st with
    scopes := st.scopes.map (fun (σ, sst) => (σ, scrubScope σ_priv σ sst)) }

def scrubMat (σ_priv : ScopeId) (M : MatState) : MatState :=
  { streams := M.streams.map (fun (ℓ, st) => (ℓ, scrubStream σ_priv st)) }

def WellKeyedMat (M : MatState) : Prop :=
  SortedStreams M.streams ∧
  ∀ p ∈ M.streams, noDupList (p.2.scopes.map Prod.fst) = true

/-- Exact 2-run low-equivalence relation (`s1 ≈_{¬ σ_priv} s2`) from `M29`:
    `s1.cfg = s2.cfg` and `s1.mat`, `s2.mat` have identical stream keys and stream states everywhere
    EXCEPT possibly `sst.data` at `σ_priv` and `frame.readBuf` of open frames that already have
    `σ_priv ∈ frame.taintedBy`. -/
/- @tracks M29 -> [P2, P4, P9, P10, P11, P12, P13] -/
def LowEquiv (σ_priv : ScopeId) (s1 s2 : State) : Prop :=
  s1.cfg = s2.cfg ∧
  WellKeyedMat s1.mat ∧
  scrubMat σ_priv s1.mat = scrubMat σ_priv s2.mat

theorem mem_map_fst_mapErase {κ ν : Type} [DecidableEq κ] {k k' : κ} {m : List (κ × ν)}
    (h : k' ∈ (mapErase k m).map Prod.fst) : k' ≠ k ∧ k' ∈ m.map Prod.fst := by
  induction m with
  | nil => simp [mapErase] at h
  | cons hd tl ih =>
    rcases hd with ⟨k0, v0⟩
    unfold mapErase at h
    split at h
    · obtain ⟨hNe, hIn⟩ := ih h
      exact ⟨hNe, List.Mem.tail _ hIn⟩
    · rename_i hNe0
      cases List.mem_cons.mp h with
      | inl hEq =>
        dsimp only at hEq
        subst hEq
        exact ⟨Ne.symm hNe0, List.Mem.head _⟩
      | inr hTl =>
        obtain ⟨hNe, hIn⟩ := ih hTl
        exact ⟨hNe, List.Mem.tail _ hIn⟩

theorem noDupList_mapErase {κ ν : Type} [DecidableEq κ] (k : κ) {m : List (κ × ν)}
    (h : noDupList (m.map Prod.fst) = true) :
    noDupList ((mapErase k m).map Prod.fst) = true := by
  induction m with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨k0, v0⟩
    simp only [List.map_cons, noDupList, Bool.and_eq_true, Bool.not_eq_true',
      decide_eq_false_iff_not] at h
    unfold mapErase
    split
    · exact ih h.2
    · simp only [List.map_cons, noDupList, Bool.and_eq_true, Bool.not_eq_true',
        decide_eq_false_iff_not]
      refine ⟨?_, ih h.2⟩
      intro hIn
      exact h.1 (mem_map_fst_mapErase hIn).2

theorem noDupList_mapSet {κ ν : Type} [DecidableEq κ] (k : κ) (v : ν) {m : List (κ × ν)}
    (h : noDupList (m.map Prod.fst) = true) :
    noDupList ((mapSet k v m).map Prod.fst) = true := by
  unfold mapSet
  simp only [List.map_cons, noDupList, Bool.and_eq_true, Bool.not_eq_true',
    decide_eq_false_iff_not]
  exact ⟨fun hIn => (mem_map_fst_mapErase hIn).1 rfl, noDupList_mapErase k h⟩

theorem noDupList_initLocal_scopes (cfg : Config) (ℓ : LogId) :
    noDupList ((initLocal cfg ℓ).scopes.map Prod.fst) = true := by
  unfold initLocal
  dsimp only
  have h0 : noDupList (([] : List (ScopeId × ScopeLocalState)).map Prod.fst) = true := rfl
  cases h1 : (cfg.v0PrivLog == ℓ) <;>
  cases h2 : (cfg.v0ExpLog == ℓ) <;>
  cases h3 : (cfg.v0InbLog == ℓ) <;>
  · simp only [Bool.false_eq_true, ↓reduceIte]
    repeat (apply noDupList_mapSet)
    exact h0

theorem applyLocal_preserves_noDupScopes (cfg : Config) (ℓ : LogId) (st : StreamState)
    (ev : CommittedEvent)
    (h : noDupList (st.scopes.map Prod.fst) = true) :
    noDupList ((applyLocal cfg ℓ st ev).scopes.map Prod.fst) = true := by
  unfold applyLocal
  by_cases hS : (eventStream ev != ℓ) = true
  · simp [hS, h]
  · have hSF : (eventStream ev != ℓ) = false := Bool.eq_false_iff.mpr hS
    simp only [hSF, Bool.false_eq_true, ↓reduceIte]
    cases ev <;> dsimp only
    all_goals
      repeat (first | exact h | exact noDupList_mapSet _ _ h | split)

theorem WellKeyedMat_initMat (cfg : Config) : WellKeyedMat (initMat cfg) := by
  refine ⟨SortedStreams_initMat cfg, ?_⟩
  unfold initMat
  suffices ∀ (ls : List LogId) (acc : List (LogId × StreamState)),
      (∀ p ∈ acc, noDupList (p.2.scopes.map Prod.fst) = true) →
      ∀ p ∈ ls.foldl (fun a ℓ => streamMapSet ℓ (initLocal cfg ℓ) a) acc,
        noDupList (p.2.scopes.map Prod.fst) = true by
    exact this (genesisStreams cfg) [] (fun _ h => by cases h)
  intro ls
  induction ls with
  | nil => intro acc hAcc; exact hAcc
  | cons ℓ rest ih =>
    intro acc hAcc
    apply ih
    intro p hp
    unfold streamMapSet at hp
    cases mem_streamSortedInsert hp with
    | inl hEq =>
      subst hEq; exact noDupList_initLocal_scopes cfg ℓ
    | inr hIn =>
      exact hAcc p (mem_mapErase_sub ℓ hIn).1

theorem applyGlobal_preserves_WellKeyedMat (cfg : Config) (M : MatState)
    (entry : LogId × CommittedEvent) (hWK : WellKeyedMat M) :
    WellKeyedMat (applyGlobal cfg M entry) := by
  rcases entry with ⟨ℓ, ev⟩
  refine ⟨SortedStreams_streamMapSet ℓ _ hWK.1, ?_⟩
  intro p hp
  unfold applyGlobal streamMapSet at hp
  cases mem_streamSortedInsert hp with
  | inl hEq =>
    subst hEq
    dsimp only
    apply applyLocal_preserves_noDupScopes
    dsimp only [localAt]
    cases hLook : mapLookup ℓ M.streams with
    | some st =>
      exact hWK.2 (ℓ, st) (mapLookup_some_mem hLook)
    | none =>
      exact noDupList_initLocal_scopes cfg ℓ
  | inr hIn =>
    exact hWK.2 p (mem_mapErase_sub ℓ hIn).1

theorem commitEvents_preserves_WellKeyedMat (s : State) (evs : List CommittedEvent)
    (hWK : WellKeyedMat s.mat) :
    WellKeyedMat (commitEvents s evs).mat := by
  unfold commitEvents
  dsimp only
  generalize evs.map (fun e => (eventStream e, e)) = tagged
  induction tagged generalizing s with
  | nil => exact hWK
  | cons entry rest ih =>
    simp only [List.foldl_cons]
    let s1 : State := { s with mat := applyGlobal s.cfg s.mat entry }
    exact ih s1 (applyGlobal_preserves_WellKeyedMat s.cfg s.mat entry hWK)

theorem step_preserves_WellKeyedMat {s s' : State} {lbl : Label}
    (hWK : WellKeyedMat s.mat) (hStep : step s lbl = some s') :
    WellKeyedMat s'.mat := by
  obtain ⟨evs, hEq⟩ := step_eq_commitEvents hStep
  subst hEq
  exact commitEvents_preserves_WellKeyedMat s evs hWK

theorem Steps_preserves_WellKeyedMat {s s' : State} {trace : List Label}
    (hWK : WellKeyedMat s.mat) (hSteps : Steps s trace s') :
    WellKeyedMat s'.mat := by
  induction hSteps with
  | nil _ => exact hWK
  | cons hStep _ ih => exact ih (step_preserves_WellKeyedMat hWK hStep)

theorem reachable_WellKeyedMat {cfg : Config} {s : State} (hR : Reachable cfg s) :
    WellKeyedMat s.mat := by
  obtain ⟨_, tr, hSteps⟩ := hR
  exact Steps_preserves_WellKeyedMat (WellKeyedMat_initMat cfg) hSteps

theorem mapLookup_of_noDup_mem {κ ν : Type} [DecidableEq κ] {k : κ} {v : ν} {m : List (κ × ν)}
    (hND : noDupList (m.map Prod.fst) = true) (hMem : (k, v) ∈ m) :
    mapLookup k m = some v := by
  induction m with
  | nil => cases hMem
  | cons hd tl ih =>
    rcases hd with ⟨k0, v0⟩
    simp only [List.map_cons, noDupList, Bool.and_eq_true, Bool.not_eq_true',
      decide_eq_false_iff_not] at hND
    cases List.mem_cons.mp hMem with
    | inl hEq =>
      injection hEq with hk hv
      subst hk hv
      simp [mapLookup]
    | inr hTl =>
      have hNe : k ≠ k0 := by
        intro hEq
        subst hEq
        exact hND.1 (List.mem_map.mpr ⟨(k, v), hTl, rfl⟩)
      simp [mapLookup, hNe, ih hND.2 hTl]

theorem findOpenFrame_lookup_of_WellKeyed {M : MatState} {invId : InvId}
    {ℓHost : LogId} {σHost : ScopeId} {ctx : InvCtx}
    (hWK : WellKeyedMat M)
    (hFind : M.findOpenFrame invId = some (ℓHost, σHost, ctx)) :
    ∃ stHost sstHost,
      mapLookup ℓHost M.streams = some stHost ∧
      mapLookup σHost stHost.scopes = some sstHost ∧
      mapLookup invId sstHost.invFrames = some ctx := by
  have hMemStream : ∃ stHost, (ℓHost, stHost) ∈ M.streams ∧
      ∃ sstHost, (σHost, sstHost) ∈ stHost.scopes ∧
        mapLookup invId sstHost.invFrames = some ctx := by
    unfold MatState.findOpenFrame at hFind
    generalize M.streams = ms at hFind
    induction ms with
    | nil => simp [MatState.findOpenFrame.go] at hFind
    | cons hd tl ih =>
      rcases hd with ⟨ℓ, st⟩
      unfold MatState.findOpenFrame.go at hFind
      split at hFind
      · rename_i σF cF hFS
        injection hFind with hT
        injection hT with hL hRest
        injection hRest with hS hC
        subst ℓ σF cF
        refine ⟨st, List.Mem.head tl, ?_⟩
        clear ih
        generalize st.scopes = scs at hFS
        induction scs with
        | nil => simp [List.findSome?] at hFS
        | cons sHd sTl ihS =>
          rcases sHd with ⟨σ0, sst0⟩
          simp only [List.findSome?] at hFS
          cases hLookI : mapLookup invId sst0.invFrames with
          | none =>
            simp only [hLookI] at hFS
            obtain ⟨sstH, hMS, hI⟩ := ihS hFS
            exact ⟨sstH, List.Mem.tail _ hMS, hI⟩
          | some c0 =>
            simp only [hLookI] at hFS
            cases hH0 : (ℓHost == sst0.homeLog)
            · simp only [hH0, Bool.false_eq_true, ↓reduceIte] at hFS
              obtain ⟨sstH, hMS, hI⟩ := ihS hFS
              exact ⟨sstH, List.Mem.tail _ hMS, hI⟩
            · simp only [hH0, ↓reduceIte, Option.some.injEq, Prod.mk.injEq] at hFS
              rcases hFS with ⟨rfl, rfl⟩
              exact ⟨sst0, List.Mem.head sTl, hLookI⟩
      · obtain ⟨stH, hM, rest⟩ := ih hFind
        exact ⟨stH, List.Mem.tail _ hM, rest⟩
  obtain ⟨stHost, hMemSt, sstHost, hMemSc, hLookInv⟩ := hMemStream
  have hLookSt := (SortedStreams_mem_iff_lookup hWK.1).mp hMemSt
  have hNDSc := hWK.2 (ℓHost, stHost) hMemSt
  have hLookSc := mapLookup_of_noDup_mem hNDSc hMemSc
  exact ⟨stHost, sstHost, hLookSt, hLookSc, hLookInv⟩

theorem SortedStreams_of_map_fst_eq {m1 m2 : List (LogId × StreamState)}
    (hS1 : SortedStreams m1) (hFst : m1.map Prod.fst = m2.map Prod.fst) :
    SortedStreams m2 := by
  induction hS1 generalizing m2 with
  | nil =>
    cases m2 with
    | nil => exact SortedStreams.nil
    | cons _ _ => simp at hFst
  | @cons k1 v1 r1 hAll1 _ ih =>
    cases m2 with
    | nil => simp at hFst
    | cons hd2 r2 =>
      rcases hd2 with ⟨k2, v2⟩
      simp only [List.map_cons, List.cons.injEq] at hFst
      rcases hFst with ⟨hk, hr⟩
      subst hk
      apply SortedStreams.cons
      · intro p2 hp2
        have hInFst2 : p2.1 ∈ r2.map Prod.fst := List.mem_map.mpr ⟨p2, hp2, rfl⟩
        rw [← hr] at hInFst2
        obtain ⟨p1, hp1, hEqFst⟩ := List.mem_map.mp hInFst2
        rw [← hEqFst]
        exact hAll1 p1 hp1
      · exact ih hr

theorem scrubMat_eq_preserves_WellKeyedMat {σ_priv : ScopeId} {M1 M2 : MatState}
    (hWK1 : WellKeyedMat M1) (hEq : scrubMat σ_priv M1 = scrubMat σ_priv M2) :
    WellKeyedMat M2 := by
  unfold scrubMat at hEq
  injection hEq with hStreamsEq
  have hFst : M1.streams.map Prod.fst = M2.streams.map Prod.fst := by
    have h1 : (M1.streams.map (fun (ℓ, st) => (ℓ, scrubStream σ_priv st))).map Prod.fst =
        M1.streams.map Prod.fst := by
      induction M1.streams with
      | nil => rfl
      | cons hd tl ih => rcases hd with ⟨_, _⟩; simp [ih]
    have h2 : (M2.streams.map (fun (ℓ, st) => (ℓ, scrubStream σ_priv st))).map Prod.fst =
        M2.streams.map Prod.fst := by
      induction M2.streams with
      | nil => rfl
      | cons hd tl ih => rcases hd with ⟨_, _⟩; simp [ih]
    rw [← h1, ← h2, hStreamsEq]
  refine ⟨SortedStreams_of_map_fst_eq hWK1.1 hFst, ?_⟩
  have hMem2 := hWK1.2
  revert hStreamsEq hMem2
  generalize M1.streams = ms1
  generalize M2.streams = ms2
  induction ms1 generalizing ms2 with
  | nil =>
    intro hS _
    cases ms2 with
    | nil => intro _ hp; cases hp
    | cons _ _ => simp at hS
  | cons hd1 tl1 ih =>
    intro hS hM1
    cases ms2 with
    | nil => simp at hS
    | cons hd2 tl2 =>
      rcases hd1 with ⟨ℓ1, st1⟩
      rcases hd2 with ⟨ℓ2, st2⟩
      simp only [List.map_cons, List.cons.injEq, Prod.mk.injEq] at hS
      rcases hS with ⟨⟨rfl, hScrubSt⟩, hTl⟩
      intro p hp
      cases List.mem_cons.mp hp with
      | inl hHead =>
        subst hHead
        have hND1 := hM1 (ℓ1, st1) (List.Mem.head tl1)
        unfold scrubStream at hScrubSt
        injection hScrubSt with _ _ _ _ hScopesEq
        have hScFst : st1.scopes.map Prod.fst = st2.scopes.map Prod.fst := by
          have hs1 : (st1.scopes.map (fun (σ, sst) => (σ, scrubScope σ_priv σ sst))).map Prod.fst =
              st1.scopes.map Prod.fst := by
            induction st1.scopes with
            | nil => rfl
            | cons h t ihs => rcases h with ⟨_, _⟩; simp [ihs]
          have hs2 : (st2.scopes.map (fun (σ, sst) => (σ, scrubScope σ_priv σ sst))).map Prod.fst =
              st2.scopes.map Prod.fst := by
            induction st2.scopes with
            | nil => rfl
            | cons h t ihs => rcases h with ⟨_, _⟩; simp [ihs]
          rw [← hs1, ← hs2, hScopesEq]
        dsimp only at hND1 ⊢
        rw [← hScFst]
        exact hND1
      | inr hTail =>
        exact ih tl2 hTl (fun q hq => hM1 q (List.Mem.tail _ hq)) p hTail

/-! #### Commutation of Pure Lookups, Authority Gates, and `applyGlobal` with `scrubMat` -/

theorem mapLookup_map_val {κ ν₁ ν₂ : Type} [DecidableEq κ] (f : κ → ν₁ → ν₂)
    (k : κ) (m : List (κ × ν₁)) :
    mapLookup k (m.map (fun (k', v') => (k', f k' v'))) = (mapLookup k m).map (f k) := by
  induction m with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨k', v'⟩
    dsimp only [List.map, mapLookup]
    by_cases hEq : k = k'
    · subst hEq; simp
    · simp [hEq, ih]

theorem mapErase_map_val {κ ν₁ ν₂ : Type} [DecidableEq κ] (f : κ → ν₁ → ν₂)
    (k : κ) (m : List (κ × ν₁)) :
    mapErase k (m.map (fun (k', v') => (k', f k' v'))) =
      (mapErase k m).map (fun (k', v') => (k', f k' v')) := by
  induction m with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨k', v'⟩
    dsimp only [List.map, mapErase]
    split
    · exact ih
    · simp only [List.map_cons, ih]

theorem mapSet_map_val {κ ν₁ ν₂ : Type} [DecidableEq κ] (f : κ → ν₁ → ν₂)
    (k : κ) (v : ν₁) (m : List (κ × ν₁)) :
    mapSet k (f k v) (m.map (fun (k', v') => (k', f k' v'))) =
      (mapSet k v m).map (fun (k', v') => (k', f k' v')) := by
  unfold mapSet
  simp [mapErase_map_val]

theorem streamSortedInsert_map_val (g : StreamState → StreamState)
    (k : LogId) (v : StreamState) (m : List (LogId × StreamState)) :
    streamSortedInsert k (g v) (m.map (fun (k', v') => (k', g v'))) =
      (streamSortedInsert k v m).map (fun (k', v') => (k', g v')) := by
  induction m with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨k', v'⟩
    dsimp only [List.map, streamSortedInsert]
    split <;> simp [ih]

theorem streamMapSet_map_val (g : StreamState → StreamState)
    (k : LogId) (v : StreamState) (m : List (LogId × StreamState)) :
    streamMapSet k (g v) (m.map (fun (k', v') => (k', g v'))) =
      (streamMapSet k v m).map (fun (k', v') => (k', g v')) := by
  unfold streamMapSet
  have hErase := mapErase_map_val (fun _ st => g st) k m
  rw [hErase, streamSortedInsert_map_val]

theorem scrubScope_mkInitialScopeState (σ_priv σ : ScopeId)
    (hl : LogId) (ow : NodeId) (rl : ScopeRole) (iv : Visibility)
    (ivp : Option Nat) (ad : List PrincipalId) (deps : List (NodeId × DepEdgeMode)) :
    scrubScope σ_priv σ (mkInitialScopeState hl ow rl iv ivp ad deps) =
      mkInitialScopeState hl ow rl iv ivp ad deps := by
  unfold mkInitialScopeState scrubScope
  by_cases hR : rl == .exp <;> by_cases hS : σ == σ_priv <;> simp [hR, hS]

theorem scrubStream_initLocal (σ_priv : ScopeId) (cfg : Config) (ℓ : LogId) :
    scrubStream σ_priv (initLocal cfg ℓ) = initLocal cfg ℓ := by
  unfold initLocal scrubStream
  dsimp only
  congr 1
  cases h1 : (cfg.v0PrivLog == ℓ) <;>
  cases h2 : (cfg.v0ExpLog == ℓ) <;>
  cases h3 : (cfg.v0InbLog == ℓ) <;>
  · simp only [Bool.false_eq_true, ↓reduceIte]
    repeat (rw [← mapSet_map_val (scrubScope σ_priv), scrubScope_mkInitialScopeState])
    rfl

theorem localAt_scrubMat (σ_priv : ScopeId) (cfg : Config) (M : MatState) (ℓ : LogId) :
    localAt cfg (scrubMat σ_priv M) ℓ = scrubStream σ_priv (localAt cfg M ℓ) := by
  unfold localAt scrubMat
  rw [mapLookup_map_val (fun _ st => scrubStream σ_priv st)]
  cases mapLookup ℓ M.streams with
  | some st => rfl
  | none => exact (scrubStream_initLocal σ_priv cfg ℓ).symm

@[simp]
theorem bnd_scrubMat (σ_priv : ScopeId) (cfg : Config) (M : MatState) :
    (scrubMat σ_priv M).bnd cfg = M.bnd cfg := by
  unfold MatState.bnd
  rw [localAt_scrubMat]
  rfl

@[simp]
theorem clock_scrubMat (σ_priv : ScopeId) (cfg : Config) (M : MatState) :
    (scrubMat σ_priv M).clock cfg = M.clock cfg := by
  unfold MatState.clock
  rw [bnd_scrubMat]

@[simp]
theorem activePrincipals_scrubMat (σ_priv : ScopeId) (cfg : Config) (M : MatState) :
    (scrubMat σ_priv M).activePrincipals cfg = M.activePrincipals cfg := by
  unfold MatState.activePrincipals
  rw [bnd_scrubMat]

@[simp]
theorem prinState_scrubMat (σ_priv : ScopeId) (cfg : Config) (M : MatState) (p : PrincipalId) :
    (scrubMat σ_priv M).prinState cfg p = M.prinState cfg p := by
  unfold MatState.prinState
  rw [localAt_scrubMat]
  rfl

@[simp]
theorem agentState_scrubMat (σ_priv : ScopeId) (cfg : Config) (M : MatState) (a : AgentId) :
    (scrubMat σ_priv M).agentState cfg a = M.agentState cfg a := by
  unfold MatState.agentState
  rw [localAt_scrubMat]
  rfl

@[simp]
theorem allNodes_scrubMat (σ_priv : ScopeId) (M : MatState) :
    (scrubMat σ_priv M).allNodes = M.allNodes := by
  unfold MatState.allNodes scrubMat
  dsimp only
  generalize M.streams = ms
  induction ms with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    simp only [List.map_cons, List.flatMap_cons, ih]
    rfl

@[simp]
theorem activeNodes_scrubMat (σ_priv : ScopeId) (M : MatState) :
    (scrubMat σ_priv M).activeNodes = M.activeNodes := by
  unfold MatState.activeNodes
  rw [allNodes_scrubMat]

@[simp]
theorem nodeState_scrubMat (σ_priv : ScopeId) (M : MatState) (v : NodeId) :
    (scrubMat σ_priv M).nodeState v = M.nodeState v := by
  unfold MatState.nodeState scrubMat
  dsimp only
  generalize M.streams = ms
  induction ms with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    simp only [List.map_cons, MatState.nodeState.go]
    have hN : (scrubStream σ_priv st).nodes = st.nodes := rfl
    rw [hN]
    cases mapLookup v st.nodes with
    | none => exact ih
    | some nst =>
      dsimp only
      cases (ℓ == nst.homeLog)
      · exact ih
      · rfl

@[simp]
theorem activeScopes_scrubMat (σ_priv : ScopeId) (M : MatState) :
    (scrubMat σ_priv M).activeScopes = M.activeScopes := by
  unfold MatState.activeScopes MatState.allScopes scrubMat
  dsimp only
  congr 1
  generalize M.streams = ms
  induction ms with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    simp only [List.map_cons, List.flatMap_cons, List.map_append, ih]
    congr 1
    dsimp only [scrubStream]
    induction st.scopes with
    | nil => rfl
    | cons sh stTl ihS => rcases sh with ⟨_, _⟩; simp [ihS]

theorem scopeState_scrubMat (σ_priv : ScopeId) (M : MatState) (σ : ScopeId) :
    (scrubMat σ_priv M).scopeState σ = (M.scopeState σ).map (scrubScope σ_priv σ) := by
  unfold MatState.scopeState scrubMat
  dsimp only
  generalize M.streams = ms
  induction ms with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    simp only [List.map_cons, MatState.scopeState.go]
    have hSc : (scrubStream σ_priv st).scopes = st.scopes.map (fun (σ, sst) => (σ, scrubScope σ_priv σ sst)) := rfl
    rw [hSc, mapLookup_map_val (scrubScope σ_priv)]
    cases mapLookup σ st.scopes with
    | none => exact ih
    | some sst =>
      dsimp only [Option.map]
      have hHome : (scrubScope σ_priv σ sst).homeLog = sst.homeLog := rfl
      rw [hHome]
      cases (ℓ == sst.homeLog)
      · exact ih
      · rfl

@[simp]
theorem findLinkCore_scrubMat (σ_priv : ScopeId) (M : MatState) (id : DelegationId) :
    (scrubMat σ_priv M).findLinkCore id = M.findLinkCore id := by
  unfold MatState.findLinkCore scrubMat
  dsimp only
  generalize M.streams = ms
  induction ms with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    simp only [List.map_cons, MatState.findLinkCore.go]
    have hA : (scrubStream σ_priv st).agents = st.agents := rfl
    have hP : (scrubStream σ_priv st).prins = st.prins := rfl
    rw [hA, hP]
    cases st.agents.findSome? (fun (_, ast) => mapLookup id ast.heldLinks) with
    | some _ => rfl
    | none =>
      cases st.prins.findSome? (fun (_, pst) => mapLookup id pst.heldLinks) with
      | some _ => rfl
      | none => exact ih

theorem findSome_map_invariant {α α' β : Type} {g : α → α'} {f1 : α' → Option β}
    (f2 : α → Option β) (xs : List α) (h : ∀ x, f1 (g x) = f2 x) :
    (xs.map g).findSome? f1 = xs.findSome? f2 := by
  induction xs with
  | nil => rfl
  | cons x tl ih =>
    simp only [List.map_cons, List.findSome?, h x]
    cases f2 x with
    | none => exact ih
    | some _ => rfl

theorem findSome_map_option_comp {α α' β γ : Type} {g : α → α'} {f1 : α' → Option γ}
    (f2 : α → Option β) (hMap : β → γ) (xs : List α)
    (h : ∀ x, f1 (g x) = (f2 x).map hMap) :
    (xs.map g).findSome? f1 = (xs.findSome? f2).map hMap := by
  induction xs with
  | nil => rfl
  | cons x tl ih =>
    simp only [List.map_cons, List.findSome?, h x]
    cases f2 x with
    | none => exact ih
    | some _ => rfl

@[simp]
theorem findScopeBoundaryReq_scrubMat (σ_priv : ScopeId) (M : MatState) (reqId : ReqId) :
    (scrubMat σ_priv M).findScopeBoundaryReq reqId = M.findScopeBoundaryReq reqId := by
  unfold MatState.findScopeBoundaryReq scrubMat
  dsimp only
  generalize M.streams = ms
  induction ms with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    simp only [List.map_cons, MatState.findScopeBoundaryReq.go]
    have hSc : (scrubStream σ_priv st).scopes = st.scopes.map (fun (σ, sst) => (σ, scrubScope σ_priv σ sst)) := rfl
    rw [hSc, findSome_map_invariant
        (fun x => match mapLookup reqId x.2.boundaryReqs with
          | some req => if ℓ == x.2.homeLog then some (x.1, req) else none
          | none => none)
        st.scopes
        (by
          intro ⟨σ0, sst0⟩
          dsimp only
          have hBR : (scrubScope σ_priv σ0 sst0).boundaryReqs = sst0.boundaryReqs := rfl
          have hHL : (scrubScope σ_priv σ0 sst0).homeLog = sst0.homeLog := rfl
          rw [hBR, hHL]
          cases mapLookup reqId sst0.boundaryReqs <;> rfl)]
    cases st.scopes.findSome? _ with
    | some _ => rfl
    | none => exact ih

@[simp]
theorem reqIdUsed_scrubMat (σ_priv : ScopeId) (cfg : Config) (M : MatState) (reqId : ReqId) :
    (scrubMat σ_priv M).reqIdUsed cfg reqId = M.reqIdUsed cfg reqId := by
  unfold MatState.reqIdUsed
  simp

theorem findOpenFrame_scrubMat (σ_priv : ScopeId) (M : MatState) (invId : InvId) :
    (scrubMat σ_priv M).findOpenFrame invId =
      (M.findOpenFrame invId).map (fun (ℓ, σ, ctx) => (ℓ, σ, scrubInvCtx σ_priv ctx)) := by
  unfold MatState.findOpenFrame scrubMat
  dsimp only
  generalize M.streams = ms
  induction ms with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    simp only [List.map_cons, MatState.findOpenFrame.go]
    have hSc : (scrubStream σ_priv st).scopes = st.scopes.map (fun (σ, sst) => (σ, scrubScope σ_priv σ sst)) := rfl
    rw [hSc, findSome_map_option_comp
        (fun x => match mapLookup invId x.2.invFrames with
          | some ctx => if ℓ == x.2.homeLog then some (x.1, ctx) else none
          | none => none)
        (fun (σ, ctx) => (σ, scrubInvCtx σ_priv ctx))
        st.scopes
        (by
          intro ⟨σ0, sst0⟩
          dsimp only
          have hIF : mapLookup invId (scrubScope σ_priv σ0 sst0).invFrames =
              (mapLookup invId sst0.invFrames).map (scrubInvCtx σ_priv) :=
            mapLookup_map_val (fun _ c => scrubInvCtx σ_priv c) invId sst0.invFrames
          have hHL : (scrubScope σ_priv σ0 sst0).homeLog = sst0.homeLog := rfl
          rw [hIF, hHL]
          cases mapLookup invId sst0.invFrames with
          | none => rfl
          | some ctx0 =>
            dsimp only [Option.map]
            cases (ℓ == sst0.homeLog) <;> rfl)]
    cases st.scopes.findSome? _ with
    | some pair => rcases pair with ⟨_, _⟩; rfl
    | none => exact ih

theorem checkRootScopeReadWatermark_scrubMat (σ_priv : ScopeId) (cfg : Config)
    (M : MatState) (p : PrincipalId) (σ : ScopeId) :
    checkRootScopeReadWatermark cfg (scrubMat σ_priv M) p σ =
      checkRootScopeReadWatermark cfg M p σ := by
  unfold checkRootScopeReadWatermark
  rw [scopeState_scrubMat, clock_scrubMat]
  cases M.scopeState σ with
  | none => rfl
  | some sst => rfl

theorem principalReaderAskCaps_scrubMat (σ_priv : ScopeId) (cfg : Config)
    (M : MatState) (p : PrincipalId) :
    principalReaderAskCaps cfg (scrubMat σ_priv M) p =
      principalReaderAskCaps cfg M p := by
  unfold principalReaderAskCaps
  rw [activePrincipals_scrubMat, activeNodes_scrubMat]
  by_cases hAct : p ∈ M.activePrincipals cfg
  · simp only [hAct, decide_true, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    congr 1
    funext v acc
    rw [nodeState_scrubMat]
    cases M.nodeState v with
    | none => rfl
    | some nst =>
      dsimp only
      rw [scopeState_scrubMat, checkRootScopeReadWatermark_scrubMat]
      cases M.scopeState nst.inbScope with
      | none => rfl
      | some sstInb => rfl
  · simp [hAct]

theorem rootAuthOnScope_scrubMat (σ_priv : ScopeId) (cfg : Config)
    (M : MatState) (p : PrincipalId) (σ : ScopeId) :
    rootAuthOnScope cfg (scrubMat σ_priv M) p σ = rootAuthOnScope cfg M p σ := by
  unfold rootAuthOnScope
  rw [scopeState_scrubMat, clock_scrubMat, activePrincipals_scrubMat,
      checkRootScopeReadWatermark_scrubMat, principalReaderAskCaps_scrubMat]
  cases M.scopeState σ with
  | none => rfl
  | some sst =>
    dsimp only [Option.map]
    have hBound : scopeMaxAuthority cfg (scrubMat σ_priv M) σ (scrubScope σ_priv σ sst) =
        scopeMaxAuthority cfg M σ sst := by
      unfold scopeMaxAuthority allDeclassTargetsForScope
      rw [activeScopes_scrubMat, activeNodes_scrubMat]
      rfl
    have hOw : (scrubScope σ_priv σ sst).owner = sst.owner := rfl
    rw [hBound, hOw, nodeState_scrubMat]
    cases M.nodeState sst.owner with
    | none => rfl
    | some nst =>
      dsimp only
      rw [checkRootScopeReadWatermark_scrubMat]
      rfl

theorem evalChain_scrubMat (σ_priv : ScopeId) (cfg : Config) (M : MatState)
    (α : ActorId) (chain : List DelegationId) (σ : ScopeId) :
    evalChain cfg (scrubMat σ_priv M) α chain σ = evalChain cfg M α chain σ := by
  unfold evalChain
  cases hBad : (chain.isEmpty || !noDupList chain)
  · simp only [Bool.false_eq_true, ↓reduceIte, scopeState_scrubMat, clock_scrubMat]
    cases M.scopeState σ with
    | none => rfl
    | some sst =>
      dsimp only [Option.map]
      cases chain with
      | nil => rfl
      | cons firstId rest =>
        dsimp only
        rw [findLinkCore_scrubMat]
        cases M.findLinkCore firstId with
        | none => rfl
        | some firstCore =>
          dsimp only
          cases firstCore.delegator with
          | agent _ => rfl
          | root p0 =>
            dsimp only
            rw [rootAuthOnScope_scrubMat]
            have hLinks : ∀ (prev : ActorId) (isF : Bool) (cAcc : CapMask) (eAcc : Nat)
                (lids : List DelegationId),
                evalChain.checkLinks (scrubMat σ_priv M) α (scrubScope σ_priv σ sst)
                  (M.clock cfg) prev isF cAcc eAcc lids =
                evalChain.checkLinks M α sst (M.clock cfg) prev isF cAcc eAcc lids := by
              intro prev isF cAcc eAcc lids
              induction lids generalizing prev isF cAcc eAcc with
              | nil => unfold evalChain.checkLinks; rfl
              | cons lid tl ih =>
                unfold evalChain.checkLinks
                rw [findLinkCore_scrubMat]
                have hLS : (scrubScope σ_priv σ sst).linkSlices = sst.linkSlices := rfl
                rw [hLS]
                cases M.findLinkCore lid with
                | none => rfl
                | some lc =>
                  cases mapLookup lid sst.linkSlices with
                  | none => rfl
                  | some sl =>
                    cases tl with
                    | nil =>
                      dsimp only
                      repeat (first | exact ih _ _ _ _ | rfl | split)
                    | cons nextId restTl =>
                      dsimp only
                      rw [findLinkCore_scrubMat]
                      repeat (first | exact ih _ _ _ _ | rfl | split)
            rw [hLinks]
  · simp

theorem liveAuthOnScope_scrubMat (σ_priv : ScopeId) (cfg : Config) (M : MatState)
    (α : ActorId) (chain? : Option (List DelegationId)) (σ : ScopeId) :
    liveAuthOnScope cfg (scrubMat σ_priv M) α chain? σ =
      liveAuthOnScope cfg M α chain? σ := by
  unfold liveAuthOnScope
  cases α <;> cases chain? <;> simp [rootAuthOnScope_scrubMat, evalChain_scrubMat]

theorem checkScopeRead_scrubMat (σ_priv : ScopeId) (cfg : Config) (M : MatState)
    (α : ActorId) (chain? : Option (List DelegationId)) (σ : ScopeId) :
    checkScopeRead cfg (scrubMat σ_priv M) α chain? σ =
      checkScopeRead cfg M α chain? σ := by
  unfold checkScopeRead
  cases α <;> cases chain? <;>
  simp [checkRootScopeReadWatermark_scrubMat, evalChain_scrubMat]

theorem emitWatchEventsForWrite_scrubMat (σ_priv : ScopeId) (cfg : Config) (M : MatState)
    (σSrc : ScopeId) (kSrc : SymbolKey) (eWrite : Nat) (origin : HopOrigin) :
    emitWatchEventsForWrite cfg (scrubMat σ_priv M) σSrc kSrc eWrite origin =
      emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin := by
  unfold emitWatchEventsForWrite
  rw [scopeState_scrubMat]
  cases M.scopeState σSrc with
  | none => rfl
  | some sstSrc =>
    dsimp only [Option.map]
    have hWS : (scrubScope σ_priv σSrc sstSrc).watchSubs = sstSrc.watchSubs := rfl
    have hNW : (scrubScope σ_priv σSrc sstSrc).nextWatchSeq = sstSrc.nextWatchSeq := rfl
    have hHL : (scrubScope σ_priv σSrc sstSrc).homeLog = sstSrc.homeLog := rfl
    rw [hWS, hNW, hHL]
    congr 2
    funext accSeq pair
    simp only [nodeState_scrubMat, scopeState_scrubMat, checkScopeRead_scrubMat]
    cases M.nodeState pair.2.watchNode with
    | none => rfl
    | some nstW =>
      dsimp only
      obtain hNone | ⟨sstW, hSome⟩ :
          M.scopeState nstW.inbScope = none ∨ ∃ sstW, M.scopeState nstW.inbScope = some sstW := by
        cases M.scopeState nstW.inbScope with
        | none => exact Or.inl rfl
        | some s0 => exact Or.inr ⟨s0, rfl⟩
      · simp only [hNone]; rfl
      · simp only [hSome, Option.map]; rfl

theorem resolveDelegationParentLink_scrubMat (σ_priv : ScopeId) (cfg : Config)
    (M : MatState) (caller : ActorId) (chain? : Option (List DelegationId)) :
    resolveDelegationParentLink cfg (scrubMat σ_priv M) caller chain? =
      resolveDelegationParentLink cfg M caller chain? := by
  unfold resolveDelegationParentLink
  cases caller with
  | root _ => cases chain? <;> rfl
  | agent a =>
    cases chain? with
    | none => rfl
    | some C =>
      dsimp only
      cases C.getLast? with
      | none => rfl
      | some dLeaf =>
        dsimp only
        rw [findLinkCore_scrubMat, clock_scrubMat]

theorem foldCreateDelegationSlices_scrubMat (σ_priv : ScopeId) (cfg : Config) (M : MatState)
    (caller : ActorId) (capAtScope : ScopeId → Option CapMask)
    (linkId : DelegationId) (entries : List (ScopeId × (CapMask × GrantHistoryMode))) :
    foldCreateDelegationSlices cfg (scrubMat σ_priv M) caller capAtScope none linkId entries =
      foldCreateDelegationSlices cfg M caller capAtScope none linkId entries := by
  unfold foldCreateDelegationSlices
  induction entries with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨σ, reqMask, hMode⟩
    simp only [List.foldr_cons, ih]
    unfold stepCreateDelegationSlice
    dsimp only
    rw [scopeState_scrubMat]
    cases List.foldr _ _ tl with
    | none => rfl
    | some accP =>
      cases M.scopeState σ with
      | none => rfl
      | some sst =>
        dsimp only [Option.map]
        cases capAtScope σ with
        | none => rfl
        | some cCaller =>
          dsimp only
          have hB : scopeMaxAuthority cfg (scrubMat σ_priv M) σ (scrubScope σ_priv σ sst) =
              scopeMaxAuthority cfg M σ sst := by
            unfold scopeMaxAuthority allDeclassTargetsForScope
            rw [activeScopes_scrubMat, activeNodes_scrubMat]
            rfl
          rw [hB]
          rfl

theorem bumpScopeEpoch_scrubScope (σ_priv σ : ScopeId) (sst : ScopeLocalState) :
    scrubScope σ_priv σ (bumpScopeEpoch sst) = bumpScopeEpoch (scrubScope σ_priv σ sst) := by
  unfold bumpScopeEpoch scrubScope mkExpSnapshot
  cases sst.role <;> rfl

theorem applyPolicyPatch_scrubScope (σ_priv σ : ScopeId) (sst : ScopeLocalState)
    (patch : PolicyPatch) :
    scrubScope σ_priv σ (applyPolicyPatch sst patch) =
      applyPolicyPatch (scrubScope σ_priv σ sst) patch := by
  unfold applyPolicyPatch
  cases patch with
  | setVis newVisRaw histMode =>
    dsimp only
    cases newVisRaw.norm.extraReaders <;>
    exact bumpScopeEpoch_scrubScope σ_priv σ _
  | revokeAclGrant grantee =>
    dsimp only
    have hAG : (scrubScope σ_priv σ sst).aclGrants = sst.aclGrants := rfl
    rw [hAG]
    cases mapLookup grantee sst.aclGrants <;>
    exact bumpScopeEpoch_scrubScope σ_priv σ _
  | _ =>
    exact bumpScopeEpoch_scrubScope σ_priv σ _

/-- Events whose `applyGlobal` transitions commute directly with `scrubMat σ_priv`. -/
def EventCommutesWithScrub (σ_priv : ScopeId) (ev : CommittedEvent) : Prop :=
  match ev with
  | .evDataWrite _ σ _ _ => σ ≠ σ_priv
  | .evWatchEmitted _ _ _ => True
  | .evInboundSubmitted _ _ _ _ _ => True
  | .evScopeBoundaryReq _ _ _ => True
  | .evLinkCoreCreated _ _ _ => True
  | .evScopeLinkSlice _ _ _ _ => True
  | .evManagePolicy _ _ _ => True
  | .evFrameStep _ _ _ _ newTaints => σ_priv ∉ newTaints
  | _ => False

theorem scrubStream_applyLocal_commute (σ_priv : ScopeId) (cfg : Config)
    (ℓ : LogId) (st : StreamState) (ev : CommittedEvent)
    (hComm : EventCommutesWithScrub σ_priv ev) :
    scrubStream σ_priv (applyLocal cfg ℓ st ev) =
      applyLocal cfg ℓ (scrubStream σ_priv st) ev := by
  unfold applyLocal
  by_cases hS : (eventStream ev != ℓ) = true
  · simp [hS]
  · have hSF := Bool.eq_false_iff.mpr hS
    simp only [hSF, Bool.false_eq_true, ↓reduceIte]
    cases ev with
    | evDataWrite s0 σ k val =>
      have hNe : σ ≠ σ_priv := hComm
      have hBeqF : (σ == σ_priv) = false := beq_eq_false_iff_ne.mpr hNe
      dsimp only [scrubStream]
      rw [mapLookup_map_val (scrubScope σ_priv)]
      cases mapLookup σ st.scopes with
      | none => rfl
      | some sst =>
        dsimp only [Option.map]
        rw [← mapSet_map_val (scrubScope σ_priv)]
        congr 2
        rw [bumpScopeEpoch_scrubScope]
        unfold scrubScope
        simp [hBeqF]
    | evWatchEmitted s0 σ wev =>
      dsimp only [scrubStream]
      rw [mapLookup_map_val (scrubScope σ_priv)]
      cases mapLookup σ st.scopes with
      | none => rfl
      | some sst =>
        dsimp only [Option.map]
        rw [← mapSet_map_val (scrubScope σ_priv)]
        rfl
    | evInboundSubmitted s0 σ qs rid rec =>
      dsimp only [scrubStream]
      rw [mapLookup_map_val (scrubScope σ_priv)]
      cases mapLookup σ st.scopes with
      | none => rfl
      | some sst =>
        dsimp only [Option.map]
        rw [← mapSet_map_val (scrubScope σ_priv), bumpScopeEpoch_scrubScope]
        rfl
    | evScopeBoundaryReq s0 σ req =>
      dsimp only [scrubStream]
      rw [mapLookup_map_val (scrubScope σ_priv)]
      cases mapLookup σ st.scopes with
      | none => rfl
      | some sst =>
        dsimp only [Option.map]
        rw [← mapSet_map_val (scrubScope σ_priv)]
        rfl
    | evLinkCoreCreated s0 del core =>
      cases del with
      | agent a =>
        dsimp only [scrubStream]
        cases mapLookup a st.agents <;> rfl
      | root p =>
        dsimp only [scrubStream]
        cases mapLookup p st.prins <;> rfl
    | evScopeLinkSlice s0 σ lid sl =>
      dsimp only [scrubStream]
      rw [mapLookup_map_val (scrubScope σ_priv)]
      cases mapLookup σ st.scopes with
      | none => rfl
      | some sst =>
        dsimp only [Option.map]
        rw [← mapSet_map_val (scrubScope σ_priv)]
        rfl
    | evManagePolicy s0 σ patch =>
      dsimp only [scrubStream]
      rw [mapLookup_map_val (scrubScope σ_priv)]
      cases mapLookup σ st.scopes with
      | none => rfl
      | some sst =>
        dsimp only [Option.map]
        rw [← mapSet_map_val (scrubScope σ_priv), applyPolicyPatch_scrubScope]
    | evFrameStep s0 σ invId newBuf newTaints =>
      have hNotT : σ_priv ∉ newTaints := hComm
      dsimp only [scrubStream]
      rw [mapLookup_map_val (scrubScope σ_priv)]
      cases mapLookup σ st.scopes with
      | none => rfl
      | some sst =>
        dsimp only [Option.map]
        have hLookI : mapLookup invId (scrubScope σ_priv σ sst).invFrames =
            (mapLookup invId sst.invFrames).map (scrubInvCtx σ_priv) :=
          mapLookup_map_val (fun _ c => scrubInvCtx σ_priv c) invId sst.invFrames
        rw [hLookI]
        cases mapLookup invId sst.invFrames with
        | none => rfl
        | some ctx =>
          dsimp only [Option.map]
          rw [← mapSet_map_val (scrubScope σ_priv)]
          congr 2
          unfold scrubScope
          dsimp only
          congr 1
          rw [← mapSet_map_val (fun _ c => scrubInvCtx σ_priv c)]
          congr 2
          unfold scrubInvCtx
          simp only [hNotT, ↓reduceIte]
          by_cases hOld : σ_priv ∈ ctx.taintedBy <;> cases ctx <;> simp [hOld]
    | _ => simp [EventCommutesWithScrub] at hComm

theorem scrubMat_applyGlobal_commute (σ_priv : ScopeId) (cfg : Config)
    (M : MatState) (ev : CommittedEvent) (hComm : EventCommutesWithScrub σ_priv ev) :
    scrubMat σ_priv (applyGlobal cfg M (eventStream ev, ev)) =
      applyGlobal cfg (scrubMat σ_priv M) (eventStream ev, ev) := by
  unfold applyGlobal
  dsimp only
  rw [localAt_scrubMat, ← scrubStream_applyLocal_commute σ_priv cfg _ _ ev hComm]
  unfold scrubMat
  dsimp only
  rw [streamMapSet_map_val (scrubStream σ_priv)]

theorem scrubMat_foldCommuting_eq (σ_priv : ScopeId) (cfg : Config)
    {M1 M2 : MatState} (evs : List CommittedEvent)
    (hEq : scrubMat σ_priv M1 = scrubMat σ_priv M2)
    (hAll : ∀ e ∈ evs, EventCommutesWithScrub σ_priv e) :
    scrubMat σ_priv ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M1) =
      scrubMat σ_priv ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M2) := by
  induction evs generalizing M1 M2 with
  | nil => exact hEq
  | cons ev rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    apply ih _ (fun e he => hAll e (List.Mem.tail _ he))
    have hc := hAll ev (List.Mem.head rest)
    rw [scrubMat_applyGlobal_commute σ_priv cfg M1 ev hc,
        scrubMat_applyGlobal_commute σ_priv cfg M2 ev hc,
        hEq]

theorem scrubMat_evDataWrite_priv_eq (σ_priv : ScopeId) (cfg : Config)
    {M1 M2 : MatState} (ℓ : LogId) (k : SymbolKey) (v1 v2 : Value)
    (hEq : scrubMat σ_priv M1 = scrubMat σ_priv M2) :
    scrubMat σ_priv (applyGlobal cfg M1 (ℓ, .evDataWrite ℓ σ_priv k v1)) =
      scrubMat σ_priv (applyGlobal cfg M2 (ℓ, .evDataWrite ℓ σ_priv k v2)) := by
  have hOne : ∀ (M : MatState) (val : Value),
      scrubMat σ_priv (applyGlobal cfg M (ℓ, .evDataWrite ℓ σ_priv k val)) =
        let cur := localAt cfg (scrubMat σ_priv M) ℓ
        let next :=
          match mapLookup σ_priv cur.scopes with
          | some sst => { cur with scopes := mapSet σ_priv (bumpScopeEpoch sst) cur.scopes }
          | none => cur
        { streams := streamMapSet ℓ next (scrubMat σ_priv M).streams } := by
    intro M val
    unfold applyGlobal
    dsimp only
    rw [localAt_scrubMat]
    have hScrubMapSet :
        scrubMat σ_priv { streams := streamMapSet ℓ (applyLocal cfg ℓ (localAt cfg M ℓ) (.evDataWrite ℓ σ_priv k val)) M.streams } =
        { streams := streamMapSet ℓ (scrubStream σ_priv (applyLocal cfg ℓ (localAt cfg M ℓ) (.evDataWrite ℓ σ_priv k val))) (scrubMat σ_priv M).streams } := by
      unfold scrubMat; dsimp only; rw [← streamMapSet_map_val (scrubStream σ_priv)]
    rw [hScrubMapSet]
    congr 2
    unfold applyLocal
    simp only [eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
    dsimp only [scrubStream]
    rw [mapLookup_map_val (scrubScope σ_priv)]
    cases mapLookup σ_priv (localAt cfg M ℓ).scopes with
    | none => rfl
    | some sst =>
      dsimp only [Option.map]
      rw [← mapSet_map_val (scrubScope σ_priv), bumpScopeEpoch_scrubScope]
      congr 3
      unfold scrubScope
      simp
  rw [hOne M1 v1, hOne M2 v2, hEq]

theorem scrubMat_evFrameStep_tainted_eq (σ_priv : ScopeId) (cfg : Config)
    {M1 M2 : MatState} (ℓ : LogId) (σHost : ScopeId) (invId : InvId)
    (buf1 buf2 : List (RegId × Value)) (newTaints : List ScopeId)
    (hTaint : σ_priv ∈ newTaints)
    (hEq : scrubMat σ_priv M1 = scrubMat σ_priv M2) :
    scrubMat σ_priv (applyGlobal cfg M1 (ℓ, .evFrameStep ℓ σHost invId buf1 newTaints)) =
      scrubMat σ_priv (applyGlobal cfg M2 (ℓ, .evFrameStep ℓ σHost invId buf2 newTaints)) := by
  have hOne : ∀ (M : MatState) (buf : List (RegId × Value)),
      scrubMat σ_priv (applyGlobal cfg M (ℓ, .evFrameStep ℓ σHost invId buf newTaints)) =
        let cur := localAt cfg (scrubMat σ_priv M) ℓ
        let next :=
          match mapLookup σHost cur.scopes with
          | some sst =>
            match mapLookup invId sst.invFrames with
            | some ctx =>
              let ctx' := { ctx with frameFuel := ctx.frameFuel - 1, readBuf := [], taintedBy := newTaints }
              { cur with scopes := mapSet σHost { sst with invFrames := mapSet invId ctx' sst.invFrames } cur.scopes }
            | none => cur
          | none => cur
        { streams := streamMapSet ℓ next (scrubMat σ_priv M).streams } := by
    intro M buf
    unfold applyGlobal
    dsimp only
    rw [localAt_scrubMat]
    have hScrubMapSet :
        scrubMat σ_priv { streams := streamMapSet ℓ (applyLocal cfg ℓ (localAt cfg M ℓ) (.evFrameStep ℓ σHost invId buf newTaints)) M.streams } =
        { streams := streamMapSet ℓ (scrubStream σ_priv (applyLocal cfg ℓ (localAt cfg M ℓ) (.evFrameStep ℓ σHost invId buf newTaints))) (scrubMat σ_priv M).streams } := by
      unfold scrubMat; dsimp only; rw [← streamMapSet_map_val (scrubStream σ_priv)]
    rw [hScrubMapSet]
    congr 2
    unfold applyLocal
    simp only [eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
    dsimp only [scrubStream]
    rw [mapLookup_map_val (scrubScope σ_priv)]
    cases mapLookup σHost (localAt cfg M ℓ).scopes with
    | none => rfl
    | some sst =>
      dsimp only [Option.map]
      have hLookI : mapLookup invId (scrubScope σ_priv σHost sst).invFrames =
          (mapLookup invId sst.invFrames).map (scrubInvCtx σ_priv) :=
        mapLookup_map_val (fun _ c => scrubInvCtx σ_priv c) invId sst.invFrames
      rw [hLookI]
      cases mapLookup invId sst.invFrames with
      | none => rfl
      | some ctx =>
        dsimp only [Option.map]
        rw [← mapSet_map_val (scrubScope σ_priv)]
        congr 2
        unfold scrubScope
        dsimp only
        congr 1
        rw [← mapSet_map_val (fun _ c => scrubInvCtx σ_priv c)]
        congr 2
        unfold scrubInvCtx
        simp only [hTaint, ↓reduceIte]
        by_cases hOld : σ_priv ∈ ctx.taintedBy <;> cases ctx <;> simp [hOld]
  rw [hOne M1 buf1, hOne M2 buf2, hEq]

theorem emitWatchEventsForWrite_commutesWithScrub (σ_priv : ScopeId) (cfg : Config)
    (M : MatState) (σSrc : ScopeId) (kSrc : SymbolKey) (eWrite : Nat) (origin : HopOrigin) :
    ∀ e ∈ emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin,
      EventCommutesWithScrub σ_priv e := by
  unfold emitWatchEventsForWrite
  cases M.scopeState σSrc with
  | none => intro _ h; cases h
  | some sstSrc =>
    dsimp only
    let stepFn := fun (accSeq : List CommittedEvent × Nat) (pair : SubId × WatchSub) =>
      let (a, sOff) := accSeq
      let (_, sub) := pair
      let cascWatch : Nat :=
        match M.nodeState sub.watchNode with
        | none => 0
        | some nstW =>
          match M.scopeState nstW.inbScope with
          | some sstW => sstW.cascadeSteps
          | none => 0
      let hParent : Nat :=
        match origin with
        | .directOrDelegated => cascWatch
        | .boundaryObs oh => oh
        | .reactive hRem => hRem - 1
        | .artifactOp hBud => if hBud ≥ 1 then hBud - 1 else 0
      let hOut := Nat.min cascWatch hParent
      let readOk : Bool :=
        match checkScopeRead cfg M (.agent sub.agent) (some sub.watchChain) σSrc with
        | some eMin => decide (eWrite ≥ eMin)
        | none => false
      if decide (hOut ≥ 1) && readOk then
        let wid : WatchId := ⟨σSrc, eWrite, sub.subId, sOff⟩
        let wev : WatchEvent :=
          { evId := wid, srcScope := σSrc, writeEpoch := eWrite,
            agent := sub.agent, watchChain := sub.watchChain, hopsRem := hOut, consumed := false }
        (a ++ [CommittedEvent.evWatchEmitted sstSrc.homeLog σSrc wev], sOff + 1)
      else (a, sOff)
    suffices ∀ (subs : List (SubId × WatchSub)) (acc : List CommittedEvent) (seq : Nat),
        (∀ e ∈ acc, EventCommutesWithScrub σ_priv e) →
        ∀ ev ∈ (subs.foldl stepFn (acc, seq)).1, EventCommutesWithScrub σ_priv ev by
      exact this _ [] sstSrc.nextWatchSeq (fun _ h => by cases h)
    intro subs
    induction subs with
    | nil => intro acc _ hAcc; exact hAcc
    | cons hd tl ih =>
      rcases hd with ⟨sid, sub⟩
      intro acc seq hAcc
      rw [List.foldl_cons]
      dsimp only [stepFn]
      by_cases hCond : (decide (Nat.min
        (match M.nodeState sub.watchNode with
         | none => 0
         | some nstW => match M.scopeState nstW.inbScope with | some sstW => sstW.cascadeSteps | none => 0)
        (match origin with
         | .directOrDelegated =>
           match M.nodeState sub.watchNode with
           | none => 0
           | some nstW => match M.scopeState nstW.inbScope with | some sstW => sstW.cascadeSteps | none => 0
         | .boundaryObs oh => oh
         | .reactive hRem => hRem - 1
         | .artifactOp hBud => if hBud ≥ 1 then hBud - 1 else 0) ≥ 1) &&
        (match checkScopeRead cfg M (.agent sub.agent) (some sub.watchChain) σSrc with
         | some eMin => decide (eWrite ≥ eMin) | none => false)) = true
      · simp only [hCond, ↓reduceIte]
        apply ih
        intro e he
        cases List.mem_append.mp he with
        | inl hOld => exact hAcc e hOld
        | inr hSingle =>
          simp only [List.mem_singleton] at hSingle
          subst hSingle; trivial
      · have hCondF := Bool.eq_false_iff.mpr hCond
        simp only [hCondF, Bool.false_eq_true, ↓reduceIte]
        exact ih acc seq hAcc

theorem foldCreateDelegationSlices_commutesWithScrub (σ_priv : ScopeId)
    {cfg : Config} {M : MatState} {caller : ActorId}
    {capAtScope : ScopeId → Option CapMask} {linkId : DelegationId}
    {entries : List (ScopeId × (CapMask × GrantHistoryMode))}
    {sliceEvs : List CommittedEvent} {domScopes : List ScopeId}
    (h : foldCreateDelegationSlices cfg M caller capAtScope none linkId entries =
      some (sliceEvs, domScopes)) :
    ∀ e ∈ sliceEvs, EventCommutesWithScrub σ_priv e := by
  induction entries generalizing sliceEvs domScopes with
  | nil =>
    simp [foldCreateDelegationSlices] at h
    rcases h with ⟨rfl, _⟩; intro _ he; cases he
  | cons hd tl ih =>
    rcases hd with ⟨σ, reqMask, hMode⟩
    unfold foldCreateDelegationSlices at h
    rw [List.foldr_cons] at h
    have hFoldEq : List.foldr (stepCreateDelegationSlice cfg M caller capAtScope none linkId)
        (some ([], [])) tl =
        foldCreateDelegationSlices cfg M caller capAtScope none linkId tl := rfl
    rw [hFoldEq] at h
    unfold stepCreateDelegationSlice at h; dsimp only at h
    cases hRec : foldCreateDelegationSlices cfg M caller capAtScope none linkId tl with
    | none => rw [hRec] at h; simp at h
    | some pRec =>
      rcases pRec with ⟨evAcc, scAcc⟩
      cases hSc : M.scopeState σ with
      | none => rw [hRec, hSc] at h; simp at h
      | some sst =>
        cases hCC : capAtScope σ with
        | none => rw [hRec, hSc, hCC] at h; simp at h
        | some cCaller =>
          rw [hRec, hSc, hCC] at h; dsimp only at h
          obtain ⟨_, h⟩ := ite_some_none_eq_some h
          injection h with hP; injection hP with hEvs _; subst hEvs
          intro e he
          cases List.mem_cons.mp he with
          | inl hH => subst hH; trivial
          | inr hT => exact ih hRec e hT

theorem scrubInvCtx_eq_fields {σ_priv : ScopeId} {c1 c2 : InvCtx}
    (h : scrubInvCtx σ_priv c1 = scrubInvCtx σ_priv c2) :
    c1.invId = c2.invId ∧
    c1.hostScope = c2.hostScope ∧
    c1.caller = c2.caller ∧
    c1.rootPrin = c2.rootPrin ∧
    c1.chain? = c2.chain? ∧
    c1.digest = c2.digest ∧
    c1.cap = c2.cap ∧
    c1.frameFuel = c2.frameFuel ∧
    c1.hopBudget = c2.hopBudget ∧
    c1.taintedBy = c2.taintedBy ∧
    (σ_priv ∉ c1.taintedBy → c1.readBuf = c2.readBuf) := by
  have hTaintEq : c1.taintedBy = c2.taintedBy := by
    have h1 : (scrubInvCtx σ_priv c1).taintedBy = c1.taintedBy := by
      unfold scrubInvCtx; split <;> rfl
    have h2 : (scrubInvCtx σ_priv c2).taintedBy = c2.taintedBy := by
      unfold scrubInvCtx; split <;> rfl
    rw [← h1, ← h2, h]
  unfold scrubInvCtx at h
  by_cases hT1 : σ_priv ∈ c1.taintedBy
  · have hT2 : σ_priv ∈ c2.taintedBy := hTaintEq ▸ hT1
    simp only [hT1, hT2, ↓reduceIte] at h
    cases c1; cases c2
    dsimp only at h hT1 ⊢
    injection h with i1 i2 i3 i4 i5 i6 i7 i8 i9 _ i11
    exact ⟨i1, i2, i3, i4, i5, i6, i7, i8, i9, i11, fun hNot => False.elim (hNot hT1)⟩
  · have hT2 : σ_priv ∉ c2.taintedBy := hTaintEq ▸ hT1
    simp only [hT1, hT2, ↓reduceIte] at h
    subst h
    exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, fun _ => rfl⟩

def checkFrameTaintCap (s : State) (ctx : InvCtx) (dst : DeclassTarget) : Bool :=
  ctx.taintedBy.all fun σSrc =>
    match dst with
    | .toScope σDst =>
      if σSrc == σDst then true
      else
        match frameLiveCap s ctx σSrc with
        | some hS => decide ((σSrc, dst) ∈ hS.declassifyEdges)
        | none => false
    | _ =>
      match frameLiveCap s ctx σSrc with
      | some hS => decide ((σSrc, dst) ∈ hS.declassifyEdges)
      | none => false

theorem execArtifactMicroOp_mopRead (s : State) (ℓHost : LogId) (σHost : ScopeId)
    (ctx : InvCtx) (σ : ScopeId) (k : SymbolKey) (dstReg : RegId) :
    execArtifactMicroOp s ℓHost σHost ctx (.mopRead σ k dstReg) =
      match frameLiveCap s ctx σ, checkScopeRead s.cfg s.mat ctx.caller ctx.chain? σ, s.mat.scopeState σ with
      | some hS, some eMin, some sst =>
        if !(σ ∈ hS.readScopes) then none
        else
          let newTaints := if Visibility.isPublic sst.vis then ctx.taintedBy else setInsert σ ctx.taintedBy
          let readVal : Value :=
            match mapLookup k sst.data with
            | some (v, ew) => if decide (ew ≥ eMin) then .valSome v else .valNone
            | none => .valNone
          some [.evFrameStep ℓHost σHost ctx.invId (mapSet dstReg readVal ctx.readBuf) newTaints]
      | _, _, _ => none := rfl

theorem execArtifactMicroOp_mopWrite (s : State) (ℓHost : LogId) (σHost : ScopeId)
    (ctx : InvCtx) (σDst : ScopeId) (k : SymbolKey) (expr : Expr) :
    execArtifactMicroOp s ℓHost σHost ctx (.mopWrite σDst k expr) =
      match frameLiveCap s ctx σDst, s.mat.scopeState σDst with
      | some hD, some sstDst =>
        if (σDst ∈ hD.writeScopes) && checkFrameTaintCap s ctx (.toScope σDst) then
          some (.evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy ::
                .evDataWrite sstDst.homeLog σDst k (evalExpr expr ctx.readBuf) ::
                emitWatchEventsForWrite s.cfg s.mat σDst k (sstDst.scopeEpoch + 1) (.artifactOp ctx.hopBudget))
        else none
      | _, _ => none := rfl

theorem execArtifactMicroOp_mopEmitAsk (s : State) (ℓHost : LogId) (σHost : ScopeId)
    (ctx : InvCtx) (vTgt : NodeId) (reqId : InboundId) (reqPrims : List PrimId)
    (visAskRaw : Visibility) (allowFwd : Bool) (expr : Expr) :
    execArtifactMicroOp s ℓHost σHost ctx (.mopEmitAsk vTgt reqId reqPrims visAskRaw allowFwd expr) =
      match s.mat.nodeState vTgt with
      | none => none
      | some nstTgt =>
        let maxVis? : Option Visibility :=
          match frameLiveCap s ctx nstTgt.inbScope with
          | some hI => mapLookup vTgt hI.emitAskCaps
          | none => none
        match s.mat.scopeState nstTgt.inbScope, maxVis? with
        | some sstInb, some maxVis =>
          let visAsk := visAskRaw.norm
          if !Visibility.le visAsk maxVis || !checkFrameTaintCap s ctx (.toInbox vTgt) then none
          else if (mapLookup (ctx.rootPrin, reqId) sstInb.inbox).isSome then none
          else
            let outVal := evalExpr expr ctx.readBuf
            if withinBound (openInboundCount sstInb ctx.rootPrin + 1) sstInb.quota.maxOpenPerSender &&
               withinBound (payloadSize outVal) sstInb.quota.maxPayloadUnits then
              some [ .evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy
                   , .evInboundSubmitted sstInb.homeLog nstTgt.inbScope ctx.rootPrin reqId
                       { rootSubmitter := ctx.rootPrin, forwarders := [], quotaSender := ctx.rootPrin,
                         allowUpstreamForward := allowFwd, reqPrims := dedup reqPrims, payload := outVal,
                         vis := visAsk, writeEpoch := sstInb.scopeEpoch + 1, isOpen := true, replies := [] } ]
            else none
        | _, _ => none := rfl

theorem execArtifactMicroOp_mopExternalIO (s : State) (ℓHost : LogId) (σHost : ScopeId)
    (ctx : InvCtx) (reqId : ReqId) (σDst : ScopeId) (prim : PrimId) (expr : Expr) :
    execArtifactMicroOp s ℓHost σHost ctx (.mopExternalIO reqId σDst prim expr) =
      if s.mat.reqIdUsed s.cfg reqId then none
      else
        match s.mat.scopeState σDst, frameLiveCap s ctx σDst with
        | some sstDst, some hD =>
          if decide (prim ∈ hD.extIOPrims) && decide (prim ∈ s.cfg.uDep) &&
             decide (σDst ∈ hD.writeScopes) && checkFrameTaintCap s ctx (.toExtIO prim) &&
             checkFrameTaintCap s ctx (.toScope σDst) then
            some [ .evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy
                 , .evScopeBoundaryReq sstDst.homeLog σDst
                     { reqId := reqId, dstScope := σDst, prim := prim,
                       params := evalExpr expr ctx.readBuf,
                       originHops := if ctx.hopBudget ≥ 1 then ctx.hopBudget - 1 else 0,
                       fulfilled := false, outcome? := none } ]
          else none
        | _, _ => none := rfl

theorem execArtifactMicroOp_mopDelegate (s : State) (ℓHost : LogId) (σHost : ScopeId)
    (ctx : InvCtx) (spec : DelegationLinkSpec) :
    execArtifactMicroOp s ℓHost σHost ctx (.mopDelegate spec) =
      match execCoreOp s ctx.caller ctx.rootPrin ctx.chain? (frameLiveCap s ctx) false none none
          (.artifactOp ctx.hopBudget) (.opCreateDelegation spec) with
      | some (evs, _) =>
        if checkFrameTaintCap s ctx (.toScope σHost) &&
           (spec.scopeCapMap.all fun (σ, _) => checkFrameTaintCap s ctx (.toScope σ)) then
          some (.evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy :: evs)
        else none
      | none => none := rfl

theorem execArtifactMicroOp_mopManagePolicy (s : State) (ℓHost : LogId) (σHost : ScopeId)
    (ctx : InvCtx) (σ : ScopeId) (patch : PolicyPatch) :
    execArtifactMicroOp s ℓHost σHost ctx (.mopManagePolicy σ patch) =
      match patch with
      | .setEnrollPolicy _ => none
      | .setCascadeSteps _ => none
      | _ =>
        match s.mat.scopeState σ, frameLiveCap s ctx σ with
        | some sst, some hS =>
          if (σ ∈ hS.managePolicyScopes) && checkFrameTaintCap s ctx (.toScope σ) then
            some [ .evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy
                 , .evManagePolicy sst.homeLog σ patch ]
          else none
        | _, _ => none := rfl

/-- Exact 2-run relational non-interference across ALL 9 `ArtifactMicroOp` constructors (`M29.2`). -/
/- @tracks M29 -> [P2, P4, P9, P10, P11, P12, P13] -/
private theorem nonInterference_core
    {σ_priv : ScopeId} {s1 s2 : State} (invId : InvId) (mop : ArtifactMicroOp)
    (hLow : LowEquiv σ_priv s1 s2)
    (hPrivNonPub : ∀ sst, s1.mat.scopeState σ_priv = some sst → Visibility.isPublic sst.vis = false)
    (hNoDeclass : ∀ ℓHost σHost ctx,
      s1.mat.findOpenFrame invId = some (ℓHost, σHost, ctx) →
      σ_priv ∈ ctx.taintedBy →
      ∀ dst ∈ mopDeclassTargets σHost mop, dst ≠ .toScope σ_priv → (σ_priv, dst) ∉ ctx.cap.declassifyEdges) :
    (step s1 (.lblArtifactOp invId mop) = none ↔ step s2 (.lblArtifactOp invId mop) = none) ∧
    (∀ s1' s2',
      step s1 (.lblArtifactOp invId mop) = some s1' →
      step s2 (.lblArtifactOp invId mop) = some s2' →
      LowEquiv σ_priv s1' s2') := by
  rcases hLow with ⟨hCfgEq, hWK1, hScrubEq⟩
  have hWK2 : WellKeyedMat s2.mat := scrubMat_eq_preserves_WellKeyedMat hWK1 hScrubEq
  have hFindScrub : (scrubMat σ_priv s1.mat).findOpenFrame invId =
      (scrubMat σ_priv s2.mat).findOpenFrame invId := by rw [hScrubEq]
  rw [findOpenFrame_scrubMat, findOpenFrame_scrubMat] at hFindScrub
  cases hF1 : s1.mat.findOpenFrame invId with
  | none =>
    rw [hF1] at hFindScrub
    cases hF2 : s2.mat.findOpenFrame invId with
    | none =>
      have hs1 : step s1 (.lblArtifactOp invId mop) = none := by unfold step; simp [hF1]
      have hs2 : step s2 (.lblArtifactOp invId mop) = none := by unfold step; simp [hF2]
      refine ⟨by simp [hs1, hs2], fun _ _ h1 _ => by rw [hs1] at h1; cases h1⟩
    | some t2 => rw [hF2] at hFindScrub; simp at hFindScrub
  | some t1 =>
    rcases t1 with ⟨ℓHost, σHost, ctx1⟩
    rw [hF1] at hFindScrub
    cases hF2 : s2.mat.findOpenFrame invId with
    | none => rw [hF2] at hFindScrub; simp at hFindScrub
    | some t2 =>
      rcases t2 with ⟨ℓHost2, σHost2, ctx2⟩
      rw [hF2] at hFindScrub
      simp only [Option.map, Option.some.injEq, Prod.mk.injEq] at hFindScrub
      rcases hFindScrub with ⟨hL, hS, hCtxScrub⟩
      subst hL hS
      obtain ⟨stH1, sstH1, hLH1, hSH1, hInv1⟩ := findOpenFrame_lookup_of_WellKeyed hWK1 hF1
      obtain ⟨stH2, sstH2, hLH2, hSH2, hInv2⟩ := findOpenFrame_lookup_of_WellKeyed hWK2 hF2
      obtain ⟨hIdEq, _, hCallerEq, hRootEq, hChainEq, _, hCapEq, hFuelEq, hHopEq, hTaintEq, hBufUntainted⟩ :=
        scrubInvCtx_eq_fields hCtxScrub
      have hStep1Shape : step s1 (.lblArtifactOp invId mop) =
          if (ctx1.invId != invId) || decide (ctx1.frameFuel < 1) then none
          else (execArtifactMicroOp s1 ℓHost σHost ctx1 mop).map (commitEvents s1) := by
        unfold step; dsimp only
        simp only [hF1, hLH1, hSH1, hInv1, bne_self_eq_false, Bool.or_false]
        cases ((ctx1.invId != invId) || decide (ctx1.frameFuel < 1))
        · cases execArtifactMicroOp s1 ℓHost σHost ctx1 mop <;> rfl
        · rfl
      have hStep2Shape : step s2 (.lblArtifactOp invId mop) =
          if (ctx1.invId != invId) || decide (ctx1.frameFuel < 1) then none
          else (execArtifactMicroOp s2 ℓHost σHost ctx2 mop).map (commitEvents s2) := by
        unfold step; dsimp only
        simp only [hF2, hLH2, hSH2, hInv2, bne_self_eq_false, Bool.or_false]
        rw [← hIdEq, ← hFuelEq]
        cases ((ctx1.invId != invId) || decide (ctx1.frameFuel < 1))
        · cases execArtifactMicroOp s2 ℓHost σHost ctx2 mop <;> rfl
        · rfl
      cases hGate : ((ctx1.invId != invId) || decide (ctx1.frameFuel < 1)) with
      | true =>
        have hNone1 : step s1 (.lblArtifactOp invId mop) = none := by
          rw [hStep1Shape, hGate]; rfl
        have hNone2 : step s2 (.lblArtifactOp invId mop) = none := by
          rw [hStep2Shape, hGate]; rfl
        exact ⟨by simp [hNone1, hNone2], fun _ _ h1 _ => by rw [hNone1] at h1; cases h1⟩
      | false =>
        have hHLiveEq : ∀ σ, frameLiveCap s1 ctx1 σ = frameLiveCap s2 ctx2 σ := by
          intro σ
          unfold frameLiveCap
          rw [← hCfgEq, ← hCallerEq, ← hChainEq, ← hCapEq,
              ← liveAuthOnScope_scrubMat σ_priv s1.cfg s1.mat,
              ← liveAuthOnScope_scrubMat σ_priv s1.cfg s2.mat,
              hScrubEq]
        have hReadGateEq : ∀ σ,
            checkScopeRead s1.cfg s1.mat ctx1.caller ctx1.chain? σ =
            checkScopeRead s2.cfg s2.mat ctx2.caller ctx2.chain? σ := by
          intro σ
          rw [← hCfgEq, ← hCallerEq, ← hChainEq,
              ← checkScopeRead_scrubMat σ_priv s1.cfg s1.mat,
              ← checkScopeRead_scrubMat σ_priv s1.cfg s2.mat,
              hScrubEq]
        have hScopeScrubEq : ∀ σ,
            (s1.mat.scopeState σ).map (scrubScope σ_priv σ) =
            (s2.mat.scopeState σ).map (scrubScope σ_priv σ) := by
          intro σ
          rw [← scopeState_scrubMat, ← scopeState_scrubMat, hScrubEq]
        have hNodeEq : ∀ v, s1.mat.nodeState v = s2.mat.nodeState v := by
          intro v
          rw [← nodeState_scrubMat σ_priv s1.mat, ← nodeState_scrubMat σ_priv s2.mat, hScrubEq]
        have hReqUsedEq : ∀ r, s1.mat.reqIdUsed s1.cfg r = s2.mat.reqIdUsed s2.cfg r := by
          intro r
          rw [← hCfgEq, ← reqIdUsed_scrubMat σ_priv s1.cfg s1.mat,
              ← reqIdUsed_scrubMat σ_priv s1.cfg s2.mat, hScrubEq]
        have hWatchEq : ∀ σ k ew orig,
            emitWatchEventsForWrite s1.cfg s1.mat σ k ew orig =
            emitWatchEventsForWrite s2.cfg s2.mat σ k ew orig := by
          intro σ k ew orig
          rw [← hCfgEq, ← emitWatchEventsForWrite_scrubMat σ_priv s1.cfg s1.mat,
              ← emitWatchEventsForWrite_scrubMat σ_priv s1.cfg s2.mat, hScrubEq]
        have hNoDeclass1 := hNoDeclass ℓHost σHost ctx1 hF1
        have hTaintBlocked1 : σ_priv ∈ ctx1.taintedBy →
            ∀ (dst : DeclassTarget), dst ∈ mopDeclassTargets σHost mop →
            dst ≠ DeclassTarget.toScope σ_priv →
            checkFrameTaintCap s1 ctx1 dst = false := by
          intro hInT dst hDstMem hDstNe
          unfold checkFrameTaintCap
          apply list_all_false_of_mem hInT
          have hNotCap : (σ_priv, dst) ∉ ctx1.cap.declassifyEdges := hNoDeclass1 hInT dst hDstMem hDstNe
          have hNotLive : ∀ hS, frameLiveCap s1 ctx1 σ_priv = some hS →
              (σ_priv, dst) ∉ hS.declassifyEdges :=
            fun hS hFC hIn => hNotCap ((frameLiveCap_subset_ctxCap hFC).2.2.2.1 (σ_priv, dst) hIn)
          cases dst with
          | toScope σDst =>
            have hBeqF : (σ_priv == σDst) = false :=
              beq_eq_false_iff_ne.mpr (fun hEq => hDstNe (by rw [hEq]))
            simp only [hBeqF, Bool.false_eq_true, ↓reduceIte]
            cases hFC : frameLiveCap s1 ctx1 σ_priv with
            | none => rfl
            | some hS => exact decide_eq_false (hNotLive hS hFC)
          | toInbox v =>
            dsimp only
            cases hFC : frameLiveCap s1 ctx1 σ_priv with
            | none => rfl
            | some hS => exact decide_eq_false (hNotLive hS hFC)
          | toExtIO u =>
            dsimp only
            cases hFC : frameLiveCap s1 ctx1 σ_priv with
            | none => rfl
            | some hS => exact decide_eq_false (hNotLive hS hFC)
        -- Suffices to show exact micro-op equivalence & post-commit `scrubMat` equality
        suffices hMopRel :
            (execArtifactMicroOp s1 ℓHost σHost ctx1 mop = none ↔
             execArtifactMicroOp s2 ℓHost σHost ctx2 mop = none) ∧
            (∀ evs1 evs2,
              execArtifactMicroOp s1 ℓHost σHost ctx1 mop = some evs1 →
              execArtifactMicroOp s2 ℓHost σHost ctx2 mop = some evs2 →
              scrubMat σ_priv (commitEvents s1 evs1).mat =
                scrubMat σ_priv (commitEvents s2 evs2).mat) by
          refine ⟨?_, ?_⟩
          · rw [hStep1Shape, hStep2Shape, hGate]
            simp only [Bool.false_eq_true, ↓reduceIte]
            cases hE1 : execArtifactMicroOp s1 ℓHost σHost ctx1 mop <;>
            cases hE2 : execArtifactMicroOp s2 ℓHost σHost ctx2 mop
            · simp
            · exfalso; exact absurd (hMopRel.1.mp hE1) (by simp [hE2])
            · exfalso; exact absurd (hMopRel.1.mpr hE2) (by simp [hE1])
            · simp
          · intro s1' s2' hs1 hs2
            have hWK1' : WellKeyedMat s1'.mat := step_preserves_WellKeyedMat hWK1 hs1
            have hCfg1' : s1'.cfg = s1.cfg := step_preserves_cfg hs1
            have hCfg2' : s2'.cfg = s2.cfg := step_preserves_cfg hs2
            rw [hStep1Shape, hGate] at hs1; rw [hStep2Shape, hGate] at hs2
            simp only [Bool.false_eq_true, ↓reduceIte] at hs1 hs2
            cases hE1 : execArtifactMicroOp s1 ℓHost σHost ctx1 mop with
            | none => rw [hE1] at hs1; simp at hs1
            | some evs1 =>
              cases hE2 : execArtifactMicroOp s2 ℓHost σHost ctx2 mop with
              | none => rw [hE2] at hs2; simp at hs2
              | some evs2 =>
                rw [hE1] at hs1; rw [hE2] at hs2
                simp only [Option.map, Option.some.injEq] at hs1 hs2
                subst hs1 hs2
                exact ⟨hCfg1'.trans (hCfgEq.trans hCfg2'.symm), hWK1',
                  hMopRel.2 evs1 evs2 hE1 hE2⟩
        -- Prove `hMopRel` across ALL 9 `ArtifactMicroOp` constructors:
        have hFrameCheckEq : ∀ (dst : DeclassTarget),
            checkFrameTaintCap s1 ctx1 dst = checkFrameTaintCap s2 ctx2 dst := by
          intro dst
          unfold checkFrameTaintCap
          rw [← hTaintEq]
          congr 1; funext σSrc; rw [hHLiveEq σSrc]
        cases mop with
        | mopMutateAuthBinding _ _ =>
          simp [execArtifactMicroOp]
        | mopRecoverNode _ _ _ =>
          simp [execArtifactMicroOp]
        | mopForgeObservation _ _ _ =>
          simp [execArtifactMicroOp]
        | mopRead σ k dstReg =>
          rw [execArtifactMicroOp_mopRead, execArtifactMicroOp_mopRead]
          rw [← hHLiveEq σ, ← hReadGateEq σ, ← hIdEq, ← hTaintEq]
          have hScEq := hScopeScrubEq σ
          cases hC : frameLiveCap s1 ctx1 σ <;>
          cases hCR : checkScopeRead s1.cfg s1.mat ctx1.caller ctx1.chain? σ <;>
          cases hS1 : s1.mat.scopeState σ <;>
          cases hS2 : s2.mat.scopeState σ
          all_goals (rw [hS1, hS2] at hScEq; try (simp at hScEq))
          all_goals try (simp; done)
          rename_i hS eMin sst1 sst2
          have hVisEq : sst1.vis = sst2.vis := by
            have hv : (scrubScope σ_priv σ sst1).vis = (scrubScope σ_priv σ sst2).vis := by rw [hScEq]
            exact hv
          dsimp only
          rw [← hVisEq]
          by_cases hNotR : (!(σ ∈ hS.readScopes)) = true
          · simp [hNotR]
          · have hNotRF := Bool.eq_false_iff.mpr hNotR
            simp only [hNotRF, Bool.false_eq_true, ↓reduceIte, Option.some.injEq]
            refine ⟨by simp, ?_⟩
            intro evs1 evs2 he1 he2
            subst he1 he2
            unfold commitEvents; dsimp only [List.map, List.foldl, eventStream]
            rw [← hCfgEq]
            by_cases hIsPriv : σ = σ_priv
            · subst hIsPriv
              have hVisF : Visibility.isPublic sst1.vis = false := hPrivNonPub sst1 hS1
              simp only [hVisF, Bool.false_eq_true, ↓reduceIte]
              apply scrubMat_evFrameStep_tainted_eq
              · exact (mem_setInsert σ σ ctx1.taintedBy).mpr (Or.inl rfl)
              · exact hScrubEq
            · have hDataEq : sst1.data = sst2.data := by
                have hd : (scrubScope σ_priv σ sst1).data = (scrubScope σ_priv σ sst2).data := by rw [hScEq]
                have hBF : (σ == σ_priv) = false := beq_eq_false_iff_ne.mpr hIsPriv
                unfold scrubScope at hd; simp [hBF] at hd; exact hd
              rw [← hDataEq]
              by_cases hAlreadyT : σ_priv ∈ (if Visibility.isPublic sst1.vis then ctx1.taintedBy else setInsert σ ctx1.taintedBy)
              · exact scrubMat_evFrameStep_tainted_eq σ_priv s1.cfg ℓHost σHost ctx1.invId _ _ _ hAlreadyT hScrubEq
              · have hNotInOrig : σ_priv ∉ ctx1.taintedBy := by
                  intro hIn
                  apply hAlreadyT
                  split
                  · exact hIn
                  · exact (mem_setInsert σ σ_priv ctx1.taintedBy).mpr (Or.inr hIn)
                rw [hBufUntainted hNotInOrig]
                exact scrubMat_foldCommuting_eq σ_priv s1.cfg
                  [.evFrameStep ℓHost σHost ctx1.invId _ _] hScrubEq
                  (fun e he => by simp only [List.mem_singleton] at he; subst he; exact hAlreadyT)
        | mopWrite σDst k expr =>
          rw [execArtifactMicroOp_mopWrite, execArtifactMicroOp_mopWrite]
          rw [← hHLiveEq σDst, ← hFrameCheckEq (.toScope σDst), ← hIdEq, ← hTaintEq, ← hHopEq]
          have hScEq := hScopeScrubEq σDst
          cases hC : frameLiveCap s1 ctx1 σDst <;>
          cases hS1 : s1.mat.scopeState σDst <;>
          cases hS2 : s2.mat.scopeState σDst
          all_goals (rw [hS1, hS2] at hScEq; try (simp at hScEq))
          all_goals try (simp; done)
          rename_i hD sst1 sst2
          have hHLEq : sst1.homeLog = sst2.homeLog := by
            have hh : (scrubScope σ_priv σDst sst1).homeLog = (scrubScope σ_priv σDst sst2).homeLog := by rw [hScEq]
            exact hh
          have hEpEq : sst1.scopeEpoch = sst2.scopeEpoch := by
            have he : (scrubScope σ_priv σDst sst1).scopeEpoch = (scrubScope σ_priv σDst sst2).scopeEpoch := by rw [hScEq]
            exact he
          dsimp only
          rw [← hHLEq, ← hEpEq, ← hWatchEq σDst k (sst1.scopeEpoch + 1) (.artifactOp ctx1.hopBudget)]
          by_cases hCond : ((σDst ∈ hD.writeScopes) && checkFrameTaintCap s1 ctx1 (.toScope σDst)) = true
          · simp only [hCond, ↓reduceIte, Option.some.injEq]
            refine ⟨by simp, ?_⟩
            intro evs1 evs2 he1 he2
            subst he1 he2
            unfold commitEvents; dsimp only [List.map, List.foldl, eventStream]
            rw [← hCfgEq]
            let wEvs := emitWatchEventsForWrite s1.cfg s1.mat σDst k (sst1.scopeEpoch + 1) (.artifactOp ctx1.hopBudget)
            have hWComm := emitWatchEventsForWrite_commutesWithScrub σ_priv s1.cfg s1.mat
              σDst k (sst1.scopeEpoch + 1) (.artifactOp ctx1.hopBudget)
            by_cases hIsPriv : σDst = σ_priv
            · subst σDst
              apply scrubMat_foldCommuting_eq σ_priv s1.cfg wEvs _ hWComm
              apply scrubMat_evDataWrite_priv_eq
              by_cases hT : σ_priv ∈ ctx1.taintedBy
              · exact scrubMat_evFrameStep_tainted_eq σ_priv s1.cfg ℓHost σHost ctx1.invId _ _ _ hT hScrubEq
              · rw [hBufUntainted hT]
                exact scrubMat_foldCommuting_eq σ_priv s1.cfg
                  [.evFrameStep ℓHost σHost ctx1.invId ctx2.readBuf ctx1.taintedBy] hScrubEq
                  (fun e he => by simp only [List.mem_singleton] at he; subst he; exact hT)
            · by_cases hT : σ_priv ∈ ctx1.taintedBy
              · exfalso
                have hDstNe : DeclassTarget.toScope σDst ≠ .toScope σ_priv :=
                  fun hEq => by injection hEq with hE; exact hIsPriv hE
                have hF := hTaintBlocked1 hT (.toScope σDst) (by simp [mopDeclassTargets]) hDstNe
                rw [hF, Bool.and_false] at hCond
                cases hCond
              · rw [hBufUntainted hT]
                let allEvs : List CommittedEvent :=
                  .evFrameStep ℓHost σHost ctx1.invId ctx2.readBuf ctx1.taintedBy ::
                  .evDataWrite sst1.homeLog σDst k (evalExpr expr ctx2.readBuf) :: wEvs
                exact scrubMat_foldCommuting_eq σ_priv s1.cfg allEvs hScrubEq (fun e he => by
                  rcases List.mem_cons.mp he with rfl | h1
                  · exact hT
                  · rcases List.mem_cons.mp h1 with rfl | h2
                    · exact hIsPriv
                    · exact hWComm e h2)
          · have hCondF := Bool.eq_false_iff.mpr hCond
            simp [hCondF]
        | mopEmitAsk vTgt reqId reqPrims visAskRaw allowFwd expr =>
          rw [execArtifactMicroOp_mopEmitAsk, execArtifactMicroOp_mopEmitAsk]
          rw [← hNodeEq vTgt, ← hFrameCheckEq (.toInbox vTgt), ← hIdEq, ← hRootEq, ← hTaintEq]
          cases hNT : s1.mat.nodeState vTgt with
          | none => simp
          | some nstTgt =>
            dsimp only
            rw [← hHLiveEq nstTgt.inbScope]
            have hScEq := hScopeScrubEq nstTgt.inbScope
            cases hS1 : s1.mat.scopeState nstTgt.inbScope <;>
            cases hS2 : s2.mat.scopeState nstTgt.inbScope
            all_goals (rw [hS1, hS2] at hScEq; try (simp at hScEq))
            all_goals try (simp; done)
            rename_i sst1 sst2
            generalize (match frameLiveCap s1 ctx1 nstTgt.inbScope with
              | some hI => mapLookup vTgt hI.emitAskCaps
              | none => none) = maxVis?
            cases maxVis? with
            | none => simp
            | some maxVis =>
              dsimp only
              by_cases hT : σ_priv ∈ ctx1.taintedBy
              · have hTF := hTaintBlocked1 hT (.toInbox vTgt) (by simp [mopDeclassTargets]) DeclassTarget.noConfusion
                simp [hTF]
              · have hInbEq : sst1.inbox = sst2.inbox := by
                  have hi : (scrubScope σ_priv nstTgt.inbScope sst1).inbox =
                      (scrubScope σ_priv nstTgt.inbScope sst2).inbox := by rw [hScEq]
                  exact hi
                have hQEq : sst1.quota = sst2.quota := by
                  have hq : (scrubScope σ_priv nstTgt.inbScope sst1).quota =
                      (scrubScope σ_priv nstTgt.inbScope sst2).quota := by rw [hScEq]
                  exact hq
                have hEpEq : sst1.scopeEpoch = sst2.scopeEpoch := by
                  have he : (scrubScope σ_priv nstTgt.inbScope sst1).scopeEpoch =
                      (scrubScope σ_priv nstTgt.inbScope sst2).scopeEpoch := by rw [hScEq]
                  exact he
                have hHLEq : sst1.homeLog = sst2.homeLog := by
                  have hh : (scrubScope σ_priv nstTgt.inbScope sst1).homeLog =
                      (scrubScope σ_priv nstTgt.inbScope sst2).homeLog := by rw [hScEq]
                  exact hh
                have hOpenEq : openInboundCount sst1 ctx1.rootPrin = openInboundCount sst2 ctx1.rootPrin := by
                  unfold openInboundCount; rw [hInbEq]
                rw [hBufUntainted hT, ← hInbEq, ← hQEq, ← hEpEq, ← hHLEq, ← hOpenEq]
                by_cases hG1 : (!Visibility.le visAskRaw.norm maxVis || !checkFrameTaintCap s1 ctx1 (.toInbox vTgt)) = true
                · simp [hG1]
                · have hG1F := Bool.eq_false_iff.mpr hG1
                  simp only [hG1F, Bool.false_eq_true, ↓reduceIte]
                  by_cases hG2 : (mapLookup (ctx1.rootPrin, reqId) sst1.inbox).isSome = true
                  · simp [hG2]
                  · have hG2F := Bool.eq_false_iff.mpr hG2
                    simp only [hG2F, Bool.false_eq_true, ↓reduceIte]
                    by_cases hG3 : (withinBound (openInboundCount sst1 ctx1.rootPrin + 1) sst1.quota.maxOpenPerSender &&
                        withinBound (payloadSize (evalExpr expr ctx2.readBuf)) sst1.quota.maxPayloadUnits) = true
                    · simp only [hG3, ↓reduceIte, Option.some.injEq]
                      refine ⟨by simp, ?_⟩
                      intro evs1 evs2 he1 he2
                      subst he1 he2
                      unfold commitEvents; rw [← hCfgEq]
                      exact scrubMat_foldCommuting_eq σ_priv s1.cfg _ hScrubEq (fun e he => by
                        simp only [List.mem_cons, List.not_mem_nil, or_false] at he
                        rcases he with rfl | rfl
                        · exact hT
                        · trivial)
                    · have hG3F := Bool.eq_false_iff.mpr hG3
                      simp [hG3F]
        | mopExternalIO reqId σDst prim expr =>
          rw [execArtifactMicroOp_mopExternalIO, execArtifactMicroOp_mopExternalIO]
          rw [← hReqUsedEq reqId, ← hHLiveEq σDst, ← hFrameCheckEq (.toExtIO prim),
              ← hFrameCheckEq (.toScope σDst), ← hCfgEq, ← hIdEq, ← hTaintEq, ← hHopEq]
          by_cases hUsed : s1.mat.reqIdUsed s1.cfg reqId = true
          · simp [hUsed]
          · have hUsedF := Bool.eq_false_iff.mpr hUsed
            simp only [hUsedF, Bool.false_eq_true, ↓reduceIte]
            have hScEq := hScopeScrubEq σDst
            cases hS1 : s1.mat.scopeState σDst <;>
            cases hS2 : s2.mat.scopeState σDst <;>
            cases hC : frameLiveCap s1 ctx1 σDst
            all_goals (rw [hS1, hS2] at hScEq; try (simp at hScEq))
            all_goals try (simp; done)
            rename_i sst1 sst2 hD
            dsimp only
            by_cases hT : σ_priv ∈ ctx1.taintedBy
            · have hTF := hTaintBlocked1 hT (.toExtIO prim) (by simp [mopDeclassTargets]) DeclassTarget.noConfusion
              simp [hTF]
            · have hHLEq : sst1.homeLog = sst2.homeLog := by
                have hh : (scrubScope σ_priv σDst sst1).homeLog = (scrubScope σ_priv σDst sst2).homeLog := by rw [hScEq]
                exact hh
              rw [hBufUntainted hT, ← hHLEq]
              by_cases hCond : (decide (prim ∈ hD.extIOPrims) && decide (prim ∈ s1.cfg.uDep) &&
                  decide (σDst ∈ hD.writeScopes) && checkFrameTaintCap s1 ctx1 (.toExtIO prim) &&
                  checkFrameTaintCap s1 ctx1 (.toScope σDst)) = true
              · simp only [hCond, ↓reduceIte, Option.some.injEq]
                refine ⟨by simp, ?_⟩
                intro evs1 evs2 he1 he2
                subst he1 he2
                unfold commitEvents; rw [← hCfgEq]
                exact scrubMat_foldCommuting_eq σ_priv s1.cfg _ hScrubEq (fun e he => by
                  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
                  rcases he with rfl | rfl
                  · exact hT
                  · trivial)
              · have hCondF := Bool.eq_false_iff.mpr hCond
                simp [hCondF]
        | mopDelegate spec =>
          rw [execArtifactMicroOp_mopDelegate, execArtifactMicroOp_mopDelegate]
          have hFunEq : frameLiveCap s1 ctx1 = frameLiveCap s2 ctx2 := funext hHLiveEq
          have hCoreEq :
              execCoreOp s1 ctx1.caller ctx1.rootPrin ctx1.chain? (frameLiveCap s1 ctx1) false none none
                (.artifactOp ctx1.hopBudget) (.opCreateDelegation spec) =
              execCoreOp s2 ctx2.caller ctx2.rootPrin ctx2.chain? (frameLiveCap s2 ctx2) false none none
                (.artifactOp ctx2.hopBudget) (.opCreateDelegation spec) := by
            unfold execCoreOp; dsimp only
            rw [← hCallerEq, ← hChainEq, ← hFunEq, ← hCfgEq,
                ← findLinkCore_scrubMat σ_priv s1.mat, ← findLinkCore_scrubMat σ_priv s2.mat,
                ← resolveDelegationParentLink_scrubMat σ_priv s1.cfg s1.mat,
                ← resolveDelegationParentLink_scrubMat σ_priv s1.cfg s2.mat,
                ← foldCreateDelegationSlices_scrubMat σ_priv s1.cfg s1.mat,
                ← foldCreateDelegationSlices_scrubMat σ_priv s1.cfg s2.mat,
                hScrubEq]
            cases spec.delegatee with
            | agent a =>
              have hAgEq : s1.mat.agentState s1.cfg a = s2.mat.agentState s1.cfg a := by
                rw [← agentState_scrubMat σ_priv s1.cfg s1.mat,
                    ← agentState_scrubMat σ_priv s1.cfg s2.mat, hScrubEq]
              simp only [hAgEq]
            | root p =>
              have hActEq : s1.mat.activePrincipals s1.cfg = s2.mat.activePrincipals s1.cfg := by
                rw [← activePrincipals_scrubMat σ_priv s1.cfg s1.mat,
                    ← activePrincipals_scrubMat σ_priv s1.cfg s2.mat, hScrubEq]
              simp only [hActEq]
          have hSpecTaintEq :
              (spec.scopeCapMap.all fun (σ, _) => checkFrameTaintCap s1 ctx1 (.toScope σ)) =
              (spec.scopeCapMap.all fun (σ, _) => checkFrameTaintCap s2 ctx2 (.toScope σ)) := by
            congr 1; funext ⟨σ, _⟩; exact hFrameCheckEq (.toScope σ)
          rw [← hCoreEq, ← hFrameCheckEq (.toScope σHost), ← hSpecTaintEq, ← hIdEq, ← hTaintEq]
          cases hExC : execCoreOp s1 ctx1.caller ctx1.rootPrin ctx1.chain? (frameLiveCap s1 ctx1) false none none
              (.artifactOp ctx1.hopBudget) (.opCreateDelegation spec) with
          | none => simp
          | some pair =>
            rcases pair with ⟨dEvs, _⟩
            dsimp only
            have hDEvsComm : ∀ e ∈ dEvs, EventCommutesWithScrub σ_priv e := by
              unfold execCoreOp at hExC; dsimp only at hExC
              obtain ⟨_, hExC⟩ := ite_none_eq_some hExC
              obtain ⟨_, hExC⟩ := ite_none_eq_some hExC
              obtain ⟨_, hExC⟩ := ite_none_eq_some hExC
              cases hSl : foldCreateDelegationSlices s1.cfg s1.mat ctx1.caller (frameLiveCap s1 ctx1)
                  none spec.id spec.scopeCapMap with
              | none => rw [hSl] at hExC; simp at hExC
              | some sp =>
                rcases sp with ⟨slEvs, domS⟩
                rw [hSl] at hExC; dsimp only at hExC
                injection hExC with hP; injection hP with hEvs _; subst hEvs
                intro e he
                cases List.mem_cons.mp he with
                | inl hH => subst hH; trivial
                | inr hT => exact foldCreateDelegationSlices_commutesWithScrub σ_priv hSl e hT
            by_cases hTaintOk : (checkFrameTaintCap s1 ctx1 (.toScope σHost) &&
                (spec.scopeCapMap.all fun (σ, _) => checkFrameTaintCap s1 ctx1 (.toScope σ))) = true
            · simp only [hTaintOk, ↓reduceIte, Option.some.injEq]
              refine ⟨by simp, ?_⟩
              intro evs1 evs2 he1 he2
              subst he1 he2
              unfold commitEvents; dsimp only [List.map, List.foldl, eventStream]
              rw [← hCfgEq]
              apply scrubMat_foldCommuting_eq σ_priv s1.cfg dEvs _ hDEvsComm
              by_cases hT : σ_priv ∈ ctx1.taintedBy
              · exact scrubMat_evFrameStep_tainted_eq σ_priv s1.cfg ℓHost σHost ctx1.invId _ _ _ hT hScrubEq
              · rw [hBufUntainted hT]
                exact scrubMat_foldCommuting_eq σ_priv s1.cfg
                  [.evFrameStep ℓHost σHost ctx1.invId ctx2.readBuf ctx1.taintedBy] hScrubEq
                  (fun e he => by simp only [List.mem_singleton] at he; subst he; exact hT)
            · have hTaintOkF := Bool.eq_false_iff.mpr hTaintOk
              simp [hTaintOkF]
        | mopManagePolicy σ patch =>
          rw [execArtifactMicroOp_mopManagePolicy, execArtifactMicroOp_mopManagePolicy]
          cases patch with
          | setEnrollPolicy _ => simp
          | setCascadeSteps _ => simp
          | _ =>
            dsimp only
            have hScEq := hScopeScrubEq σ
            rw [← hHLiveEq σ, ← hFrameCheckEq (.toScope σ), ← hIdEq, ← hTaintEq]
            cases hS1 : s1.mat.scopeState σ <;>
            cases hS2 : s2.mat.scopeState σ <;>
            cases hC : frameLiveCap s1 ctx1 σ
            all_goals (rw [hS1, hS2] at hScEq; try (simp at hScEq))
            all_goals try (simp; done)
            rename_i sst1 sst2 hS
            dsimp only
            have hHLEq : sst1.homeLog = sst2.homeLog := by
              have hh : (scrubScope σ_priv σ sst1).homeLog = (scrubScope σ_priv σ sst2).homeLog := by rw [hScEq]
              exact hh
            rw [← hHLEq]
            by_cases hCond : ((σ ∈ hS.managePolicyScopes) && checkFrameTaintCap s1 ctx1 (.toScope σ)) = true
            · simp only [hCond, ↓reduceIte, Option.some.injEq]
              refine ⟨by simp, ?_⟩
              intro evs1 evs2 he1 he2
              subst he1 he2
              unfold commitEvents; dsimp only [List.map, List.foldl, eventStream]
              rw [← hCfgEq]
              apply scrubMat_foldCommuting_eq σ_priv s1.cfg [.evManagePolicy sst1.homeLog σ _] _
                (fun e he => by simp only [List.mem_singleton] at he; subst he; trivial)
              by_cases hT : σ_priv ∈ ctx1.taintedBy
              · exact scrubMat_evFrameStep_tainted_eq σ_priv s1.cfg ℓHost σHost ctx1.invId _ _ _ hT hScrubEq
              · rw [hBufUntainted hT]
                exact scrubMat_foldCommuting_eq σ_priv s1.cfg
                  [.evFrameStep ℓHost σHost ctx1.invId ctx2.readBuf ctx1.taintedBy] hScrubEq
                  (fun e he => by simp only [List.mem_singleton] at he; subst he; exact hT)
            · have hCondF := Bool.eq_false_iff.mpr hCond
              simp [hCondF]

/-- Exact 2-run relational non-interference across ALL 9 `ArtifactMicroOp` constructors (`M29.2`). -/
/- @tracks M29 -> [P2, P4, P9, P10, P11, P12, P13] -/
theorem Safe_NoUnauthorizedDeclassification_NonInterference
    {σ_priv : ScopeId} {s1 s2 : State} (invId : InvId) (mop : ArtifactMicroOp)
    (hLow : LowEquiv σ_priv s1 s2)
    (hPrivNonPub : ∀ sst, s1.mat.scopeState σ_priv = some sst → Visibility.isPublic sst.vis = false)
    (hNoDeclass : ∀ ℓHost σHost ctx,
      s1.mat.findOpenFrame invId = some (ℓHost, σHost, ctx) →
      ∀ dst : DeclassTarget, dst ≠ .toScope σ_priv → (σ_priv, dst) ∉ ctx.cap.declassifyEdges) :
    (step s1 (.lblArtifactOp invId mop) = none ↔ step s2 (.lblArtifactOp invId mop) = none) ∧
    (∀ s1' s2',
      step s1 (.lblArtifactOp invId mop) = some s1' →
      step s2 (.lblArtifactOp invId mop) = some s2' →
      LowEquiv σ_priv s1' s2') :=
  nonInterference_core invId mop hLow hPrivNonPub
    (fun ℓ σ ctx hF _ dst _ hNe => hNoDeclass ℓ σ ctx hF dst hNe)

/-- Selective-declassification 2-run relational non-interference (`M29.2` / `CE8`):
    Even when `ctx.cap.declassifyEdges` grants *some* declassification edges out of `σ_priv`
    (e.g., `(σ_priv, .toExtIO prim)`), if ANY required declassification target `dst ∈ mopDeclassTargets σHost mop`
    other than `.toScope σ_priv` is omitted from `ctx.cap.declassifyEdges` (such as `.toScope σDst` on
    `mopExternalIO reqId σDst prim expr` with `σDst ≠ σ_priv`), or if every target in
    `mopDeclassTargets σHost mop` is `.toScope σ_priv` itself (e.g., `mopRead`, `mopPure`, self-`mopWrite`),
    then `step s1 (.lblArtifactOp invId mop)` and `step s2 (.lblArtifactOp invId mop)` satisfy exact
    2-run `LowEquiv σ_priv` non-interference! -/
/- @tracks M29 -> [P2, P4, P9, P10, P11, P12, P13] -/
theorem Safe_NoUnauthorizedDeclassification_SelectiveNonInterference
    {σ_priv : ScopeId} {s1 s2 : State} (invId : InvId) (mop : ArtifactMicroOp)
    (hLow : LowEquiv σ_priv s1 s2)
    (hPrivNonPub : ∀ sst, s1.mat.scopeState σ_priv = some sst → Visibility.isPublic sst.vis = false)
    (hSelective : ∀ ℓHost σHost ctx,
      s1.mat.findOpenFrame invId = some (ℓHost, σHost, ctx) →
      σ_priv ∈ ctx.taintedBy →
      (∀ dst ∈ mopDeclassTargets σHost mop, dst = .toScope σ_priv) ∨
      (∃ dst ∈ mopDeclassTargets σHost mop,
        dst ≠ .toScope σ_priv ∧ (σ_priv, dst) ∉ ctx.cap.declassifyEdges)) :
    (step s1 (.lblArtifactOp invId mop) = none ↔ step s2 (.lblArtifactOp invId mop) = none) ∧
    (∀ s1' s2',
      step s1 (.lblArtifactOp invId mop) = some s1' →
      step s2 (.lblArtifactOp invId mop) = some s2' →
      LowEquiv σ_priv s1' s2') := by
  cases hF1 : s1.mat.findOpenFrame invId with
  | none =>
    exact nonInterference_core invId mop hLow hPrivNonPub
      (fun _ _ _ hF => by rw [hF1] at hF; cases hF)
  | some t1 =>
    rcases t1 with ⟨ℓHost, σHost, ctx1⟩
    by_cases hInT : σ_priv ∈ ctx1.taintedBy
    · cases hSelective ℓHost σHost ctx1 hF1 hInT with
      | inl hAllSelf =>
        exact nonInterference_core invId mop hLow hPrivNonPub
          (fun _ _ _ hF _ dst hMem hNe => by
            rw [hF1] at hF
            simp only [Option.some.injEq, Prod.mk.injEq] at hF
            rcases hF with ⟨_, hSig, _⟩
            rw [← hSig] at hMem
            exact False.elim (hNe (hAllSelf dst hMem)))
      | inr hBlocked =>
        obtain ⟨dst, hMemDst, hNeSelf, hNotCap1⟩ := hBlocked
        have hNoLive1 : ∀ hS, frameLiveCap s1 ctx1 σ_priv = some hS → (σ_priv, dst) ∉ hS.declassifyEdges :=
          fun hS hFC hIn => hNotCap1 ((frameLiveCap_subset_ctxCap hFC).2.2.2.1 _ hIn)
        have hNone1 : step s1 (.lblArtifactOp invId mop) = none :=
          Safe_NoUnauthorizedDeclassification_TaintGate_Full s1 invId ℓHost σHost σ_priv ctx1 mop dst
            hF1 hInT hMemDst hNeSelf hNoLive1
        have hFindScrub : (scrubMat σ_priv s1.mat).findOpenFrame invId =
            (scrubMat σ_priv s2.mat).findOpenFrame invId := by rw [hLow.2.2]
        rw [findOpenFrame_scrubMat, findOpenFrame_scrubMat, hF1] at hFindScrub
        cases hF2 : s2.mat.findOpenFrame invId with
        | none =>
          have hNone2 : step s2 (.lblArtifactOp invId mop) = none := by unfold step; simp [hF2]
          exact ⟨by simp [hNone1, hNone2], fun _ _ h1 _ => by rw [hNone1] at h1; cases h1⟩
        | some t2 =>
          rcases t2 with ⟨ℓHost2, σHost2, ctx2⟩
          rw [hF2] at hFindScrub
          simp only [Option.map, Option.some.injEq, Prod.mk.injEq] at hFindScrub
          rcases hFindScrub with ⟨rfl, rfl, hCtxScrub⟩
          obtain ⟨_, _, _, _, _, _, hCapEq, _, _, hTaintEq, _⟩ := scrubInvCtx_eq_fields hCtxScrub
          have hInT2 : σ_priv ∈ ctx2.taintedBy := hTaintEq ▸ hInT
          have hNotCap2 : (σ_priv, dst) ∉ ctx2.cap.declassifyEdges := hCapEq ▸ hNotCap1
          have hNoLive2 : ∀ hS, frameLiveCap s2 ctx2 σ_priv = some hS → (σ_priv, dst) ∉ hS.declassifyEdges :=
            fun hS hFC hIn => hNotCap2 ((frameLiveCap_subset_ctxCap hFC).2.2.2.1 _ hIn)
          have hNone2 : step s2 (.lblArtifactOp invId mop) = none :=
            Safe_NoUnauthorizedDeclassification_TaintGate_Full s2 invId ℓHost σHost σ_priv ctx2 mop dst
              hF2 hInT2 hMemDst hNeSelf hNoLive2
          exact ⟨by simp [hNone1, hNone2], fun _ _ h1 _ => by rw [hNone1] at h1; cases h1⟩
    · exact nonInterference_core invId mop hLow hPrivNonPub
        (fun _ _ _ hF hIn => by
          rw [hF1] at hF
          simp only [Option.some.injEq, Prod.mk.injEq] at hF
          rcases hF with ⟨_, _, hCtx⟩
          rw [← hCtx] at hIn; exact False.elim (hInT hIn))

/-- Combined `Safe_NoUnauthorizedDeclassification` theorem bundling (1) operational taint gate
    and (2) exact 2-run relational non-interference across ALL 9 `ArtifactMicroOp` constructors,
    together with observable read/inbound equivalence on all scopes `σ_obs ≠ σ_priv`. -/
/- @tracks M29 -> [P2, P4, P9, P10, P11, P12, P13] -/
theorem Safe_NoUnauthorizedDeclassification (σ_priv : ScopeId) :
    (∀ (s : State) (invId : InvId) (ℓHost : LogId) (σHost : ScopeId) (ctx : InvCtx)
       (mop : ArtifactMicroOp) (dst : DeclassTarget),
      s.mat.findOpenFrame invId = some (ℓHost, σHost, ctx) →
      σ_priv ∈ ctx.taintedBy →
      mopDeclassTarget? mop = some dst →
      dst ≠ .toScope σ_priv →
      (∀ hS, frameLiveCap s ctx σ_priv = some hS → (σ_priv, dst) ∉ hS.declassifyEdges) →
      step s (.lblArtifactOp invId mop) = none) ∧
    (∀ (s1 s2 : State) (invId : InvId) (mop : ArtifactMicroOp),
      LowEquiv σ_priv s1 s2 →
      (∀ sst, s1.mat.scopeState σ_priv = some sst → Visibility.isPublic sst.vis = false) →
      (∀ ℓHost σHost ctx,
        s1.mat.findOpenFrame invId = some (ℓHost, σHost, ctx) →
        ∀ dst : DeclassTarget, dst ≠ .toScope σ_priv → (σ_priv, dst) ∉ ctx.cap.declassifyEdges) →
      (step s1 (.lblArtifactOp invId mop) = none ↔ step s2 (.lblArtifactOp invId mop) = none) ∧
      (∀ s1' s2',
        step s1 (.lblArtifactOp invId mop) = some s1' →
        step s2 (.lblArtifactOp invId mop) = some s2' →
        LowEquiv σ_priv s1' s2')) ∧
    (∀ (s1 s2 : State) (α : ActorId) (chain? : Option (List DelegationId))
       (σ_obs : ScopeId) (hint? : Option Nat),
      LowEquiv σ_priv s1 s2 → σ_obs ≠ σ_priv →
      evalRead s1 α chain? σ_obs hint? = evalRead s2 α chain? σ_obs hint?) ∧
    (∀ (s1 s2 : State) (α : ActorId) (chain? : Option (List DelegationId))
       (vTgt : NodeId) (pQS : PrincipalId) (reqId : InboundId),
      LowEquiv σ_priv s1 s2 →
      evalReadInbound s1 α chain? vTgt pQS reqId = evalReadInbound s2 α chain? vTgt pQS reqId) := by
  refine ⟨fun s invId ℓHost σHost ctx mop dst =>
            Safe_NoUnauthorizedDeclassification_TaintGate s invId ℓHost σHost σ_priv ctx mop dst,
          fun s1 s2 invId mop hLow hNP hND =>
            Safe_NoUnauthorizedDeclassification_NonInterference invId mop hLow hNP hND,
          ?_, ?_⟩
  · intro s1 s2 α chain? σ_obs hint? hLow hNe
    rcases hLow with ⟨hCfg, _, hScrub⟩
    unfold evalRead
    have hCR : checkScopeRead s1.cfg s1.mat α chain? σ_obs =
        checkScopeRead s2.cfg s2.mat α chain? σ_obs := by
      rw [← hCfg, ← checkScopeRead_scrubMat σ_priv s1.cfg s1.mat,
          ← checkScopeRead_scrubMat σ_priv s1.cfg s2.mat, hScrub]
    rw [← hCR]
    have hScEq : (s1.mat.scopeState σ_obs).map (scrubScope σ_priv σ_obs) =
        (s2.mat.scopeState σ_obs).map (scrubScope σ_priv σ_obs) := by
      rw [← scopeState_scrubMat, ← scopeState_scrubMat, hScrub]
    cases checkScopeRead s1.cfg s1.mat α chain? σ_obs with
    | none => simp
    | some eMin =>
      cases h1 : s1.mat.scopeState σ_obs <;> cases h2 : s2.mat.scopeState σ_obs
      all_goals (rw [h1, h2] at hScEq; try (simp at hScEq))
      all_goals try rfl
      rename_i sst1 sst2
      dsimp only
      have hBF : (σ_obs == σ_priv) = false := beq_eq_false_iff_ne.mpr hNe
      have hData : sst1.data = sst2.data := by
        have hd : (scrubScope σ_priv σ_obs sst1).data = (scrubScope σ_priv σ_obs sst2).data := by rw [hScEq]
        unfold scrubScope at hd; simp [hBF] at hd; exact hd
      rw [hData]
  · intro s1 s2 α chain? vTgt pQS reqId hLow
    rcases hLow with ⟨hCfg, _, hScrub⟩
    unfold evalReadInbound
    have hNode : s1.mat.nodeState vTgt = s2.mat.nodeState vTgt := by
      rw [← nodeState_scrubMat σ_priv s1.mat, ← nodeState_scrubMat σ_priv s2.mat, hScrub]
    rw [← hNode]
    cases s1.mat.nodeState vTgt with
    | none => rfl
    | some nstTgt =>
      dsimp only
      have hLA : liveAuthOnScope s1.cfg s1.mat α chain? nstTgt.inbScope =
          liveAuthOnScope s2.cfg s2.mat α chain? nstTgt.inbScope := by
        rw [← hCfg, ← liveAuthOnScope_scrubMat σ_priv s1.cfg s1.mat,
            ← liveAuthOnScope_scrubMat σ_priv s1.cfg s2.mat, hScrub]
      have hCSR : ∀ α0 ch0, checkScopeRead s1.cfg s1.mat α0 ch0 nstTgt.inbScope =
          checkScopeRead s2.cfg s2.mat α0 ch0 nstTgt.inbScope := by
        intro α0 ch0
        rw [← hCfg, ← checkScopeRead_scrubMat σ_priv s1.cfg s1.mat,
            ← checkScopeRead_scrubMat σ_priv s1.cfg s2.mat, hScrub]
      have hScEq : (s1.mat.scopeState nstTgt.inbScope).map (scrubScope σ_priv nstTgt.inbScope) =
          (s2.mat.scopeState nstTgt.inbScope).map (scrubScope σ_priv nstTgt.inbScope) := by
        rw [← scopeState_scrubMat, ← scopeState_scrubMat, hScrub]
      rw [← hLA]
      cases h1 : s1.mat.scopeState nstTgt.inbScope <;>
      cases h2 : s2.mat.scopeState nstTgt.inbScope <;>
      cases liveAuthOnScope s1.cfg s1.mat α chain? nstTgt.inbScope
      all_goals (rw [h1, h2] at hScEq; try (simp at hScEq))
      all_goals try rfl
      rename_i sst1 sst2 pair
      rcases pair with ⟨p0, cEff⟩
      have hInb : sst1.inbox = sst2.inbox := by
        have hi : (scrubScope σ_priv nstTgt.inbScope sst1).inbox =
            (scrubScope σ_priv nstTgt.inbScope sst2).inbox := by rw [hScEq]
        exact hi
      have hAdm : sst1.admins = sst2.admins := by
        have ha : (scrubScope σ_priv nstTgt.inbScope sst1).admins =
            (scrubScope σ_priv nstTgt.inbScope sst2).admins := by rw [hScEq]
        exact ha
      dsimp only
      rw [← hInb, ← hAdm]
      cases α <;> cases chain? <;> simp [hCSR]

/-! ### 3.3 `Safe_NoPolicyEscalationFromWrite` & `Reach_*` Witnesses -/

structure ScopePolicyProjection where
  admins : List PrincipalId
  vis : Visibility
  aclGrants : List (PrincipalId × AclGrant)
  quota : InboundQuota
  quorum : Nat
  cascadeSteps : Nat
  linkSlices : List (DelegationId × ScopeLinkSlice)
  deriving DecidableEq, Repr

def scopePolicyProj (sst : ScopeLocalState) : ScopePolicyProjection :=
  { admins := sst.admins
    vis := sst.vis
    aclGrants := sst.aclGrants
    quota := sst.quota
    quorum := sst.quorum
    cascadeSteps := sst.cascadeSteps
    linkSlices := sst.linkSlices }

/-- Events emitted when `managePolicyScopes = [] ∧ delegateScopes = []` in `lblArtifactOp`. -/
def IsDataOnlyArtifactEvent (ev : CommittedEvent) : Prop :=
  match ev with
  | .evFrameStep _ _ _ _ _ => True
  | .evDataWrite _ _ _ _ => True
  | .evWatchEmitted _ _ _ => True
  | .evInboundSubmitted _ _ _ _ _ => True
  | .evScopeBoundaryReq _ _ _ => True
  | _ => False

theorem IsDataOnlyArtifactEvent_nonInit {ev : CommittedEvent} (h : IsDataOnlyArtifactEvent ev) :
    IsNonInitWellFormedEvent ev := by
  cases ev <;> try (simp [IsDataOnlyArtifactEvent] at h)
  all_goals
    exact ⟨fun _ _ _ => CommittedEvent.noConfusion,
           fun _ _ _ => CommittedEvent.noConfusion,
           fun _ _ _ hc => CommittedEvent.noConfusion hc⟩

theorem applyGlobal_dataOnly_invariants {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) {ev : CommittedEvent}
    (hData : IsDataOnlyArtifactEvent ev) :
    let M' := applyGlobal cfg M (eventStream ev, ev)
    (∀ σ, (M'.scopeState σ).map scopePolicyProj = (M.scopeState σ).map scopePolicyProj) ∧
    (∀ v, M'.nodeState v = M.nodeState v) ∧
    (∀ p, M'.prinState cfg p = M.prinState cfg p) ∧
    (∀ a, M'.agentState cfg a = M.agentState cfg a) := by
  have hEvWF := IsDataOnlyArtifactEvent_nonInit hData
  have hP' := applyGlobal_nonInit_preserves_placement cfg M ev hP hEvWF
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro σ
    have hBumpProj : ∀ sst0 : ScopeLocalState,
        scopePolicyProj (bumpScopeEpoch sst0) = scopePolicyProj sst0 := by
      intro sst0; unfold bumpScopeEpoch scopePolicyProj; by_cases hR : sst0.role == .exp <;> simp [hR]
    cases hS : M.scopeState σ with
    | none =>
      cases hS' : (applyGlobal cfg M (eventStream ev, ev)).scopeState σ with
      | none => rfl
      | some sst' =>
        exfalso
        obtain ⟨st', hL', hLook'⟩ := (scopeState_iff_placement hP' σ sst').mp hS'
        have hAct' : σ ∈ (applyGlobal cfg M (eventStream ev, ev)).activeScopes :=
          (activeScopes_iff_lookup hP' σ).mpr ⟨sst'.homeLog, st', sst', hL', hLook'⟩
        have hAct : σ ∈ M.activeScopes :=
          ((nonInit_preserves_active_membership [ev] hP (fun e he => by simp at he; subst he; exact hEvWF)).2 σ).mp hAct'
        obtain ⟨ℓ0, st0, sst0, hL0, hLook0⟩ := (activeScopes_iff_lookup hP σ).mp hAct
        have hSome := scopeState_eq_of_placement hP hL0 hLook0
        rw [hS] at hSome; cases hSome
    | some sst =>
      obtain ⟨st, hL, hLook⟩ := (scopeState_iff_placement hP σ sst).mp hS
      let ℓ0 := eventStream ev
      by_cases hEqL : sst.homeLog = ℓ0
      · have hCurLook : mapLookup σ (localAt cfg M ℓ0).scopes = some sst := by
          rw [localAt_scopes_eq hP ℓ0 σ, ← hEqL, hL]; exact hLook
        cases ev with
        | evFrameStep s0 σT iid rb tb =>
          dsimp only [ℓ0, eventStream] at hCurLook hEqL ⊢
          by_cases hEqS : σ = σT
          · subst hEqS
            cases hI : mapLookup iid sst.invFrames with
            | none =>
              have hNext : (applyGlobal cfg M (s0, .evFrameStep s0 σ iid rb tb)).scopeState σ = some sst := by
                apply scopeState_eq_of_placement hP' (ℓ := s0)
                · unfold applyGlobal; exact mapLookup_streamMapSet_self s0 _ M.streams
                · unfold applyLocal; simp [eventStream, hCurLook, hI]
              rw [hNext]
            | some ctx =>
              let sst' : ScopeLocalState :=
                { sst with invFrames := mapSet iid { ctx with frameFuel := ctx.frameFuel - 1, readBuf := rb, taintedBy := tb } sst.invFrames }
              have hNext : (applyGlobal cfg M (s0, .evFrameStep s0 σ iid rb tb)).scopeState σ = some sst' := by
                apply scopeState_eq_of_placement hP' (ℓ := s0)
                · unfold applyGlobal; exact mapLookup_streamMapSet_self s0 _ M.streams
                · unfold applyLocal; simp [eventStream, hCurLook, hI, sst']
              rw [hNext]; rfl
          · have hU : EventLeavesScopeUnchanged σ (.evFrameStep s0 σT iid rb tb) := by
              unfold EventLeavesScopeUnchanged
              repeat (first
                | constructor
                | (intro _ _ _ _ hE; injection hE with _ hSig _ _ _; exact hEqS hSig.symm)
                | (intro _ _ _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _; exact CommittedEvent.noConfusion)
                | (intro _; exact CommittedEvent.noConfusion))
            have hSame := applyGlobal_leaves_scopeState_unchanged hP hEvWF hU
            dsimp only [eventStream] at hSame
            rw [hSame, hS]
        | evDataWrite s0 σT k val =>
          dsimp only [ℓ0, eventStream] at hCurLook hEqL ⊢
          by_cases hEqS : σ = σT
          · subst hEqS
            let sst' := bumpScopeEpoch { sst with data := mapSet k (val, sst.scopeEpoch + 1) sst.data }
            have hNext : (applyGlobal cfg M (s0, .evDataWrite s0 σ k val)).scopeState σ = some sst' := by
              apply scopeState_eq_of_placement hP' (ℓ := s0)
              · unfold applyGlobal; exact mapLookup_streamMapSet_self s0 _ M.streams
              · unfold applyLocal; simp [eventStream, hCurLook, sst']
            rw [hNext]; dsimp only [Option.map]; congr 1
            exact hBumpProj _
          · have hU : EventLeavesScopeUnchanged σ (.evDataWrite s0 σT k val) := by
              unfold EventLeavesScopeUnchanged
              repeat (first
                | constructor
                | (intro _ _ _ hE; injection hE with _ hSig _ _; exact hEqS hSig.symm)
                | (intro _ _ _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _; exact CommittedEvent.noConfusion)
                | (intro _; exact CommittedEvent.noConfusion))
            have hSame := applyGlobal_leaves_scopeState_unchanged hP hEvWF hU
            dsimp only [eventStream] at hSame
            rw [hSame, hS]
        | evWatchEmitted s0 σT wev =>
          dsimp only [ℓ0, eventStream] at hCurLook hEqL ⊢
          by_cases hEqS : σ = σT
          · subst hEqS
            let wev' :=
              if decide (wev.evId ∈ sst.consumedWatchIds) then { wev with consumed := true }
              else wev
            let sst' : ScopeLocalState :=
              { sst with watchEvents := mapSet wev'.evId wev' sst.watchEvents, nextWatchSeq := sst.nextWatchSeq + 1 }
            have hNext : (applyGlobal cfg M (s0, .evWatchEmitted s0 σ wev)).scopeState σ = some sst' := by
              apply scopeState_eq_of_placement hP' (ℓ := s0)
              · unfold applyGlobal; exact mapLookup_streamMapSet_self s0 _ M.streams
              · unfold applyLocal; simp [eventStream, hCurLook, sst', wev']
            rw [hNext]; rfl
          · have hU : EventLeavesScopeUnchanged σ (.evWatchEmitted s0 σT wev) := by
              unfold EventLeavesScopeUnchanged
              repeat (first
                | constructor
                | (intro _ _ hE; injection hE with _ hSig _; exact hEqS hSig.symm)
                | (intro _ _ _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _; exact CommittedEvent.noConfusion)
                | (intro _; exact CommittedEvent.noConfusion))
            have hSame := applyGlobal_leaves_scopeState_unchanged hP hEvWF hU
            dsimp only [eventStream] at hSame
            rw [hSame, hS]
        | evInboundSubmitted s0 σT qs rid rec =>
          dsimp only [ℓ0, eventStream] at hCurLook hEqL ⊢
          by_cases hEqS : σ = σT
          · subst hEqS
            let sst' := bumpScopeEpoch { sst with inbox := mapSet (qs, rid) rec sst.inbox }
            have hNext : (applyGlobal cfg M (s0, .evInboundSubmitted s0 σ qs rid rec)).scopeState σ = some sst' := by
              apply scopeState_eq_of_placement hP' (ℓ := s0)
              · unfold applyGlobal; exact mapLookup_streamMapSet_self s0 _ M.streams
              · unfold applyLocal; simp [eventStream, hCurLook, sst']
            rw [hNext]; dsimp only [Option.map]; congr 1
            exact hBumpProj _
          · have hU : EventLeavesScopeUnchanged σ (.evInboundSubmitted s0 σT qs rid rec) := by
              unfold EventLeavesScopeUnchanged
              repeat (first
                | constructor
                | (intro _ _ _ _ hE; injection hE with _ hSig _ _ _; exact hEqS hSig.symm)
                | (intro _ _ _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _; exact CommittedEvent.noConfusion)
                | (intro _; exact CommittedEvent.noConfusion))
            have hSame := applyGlobal_leaves_scopeState_unchanged hP hEvWF hU
            dsimp only [eventStream] at hSame
            rw [hSame, hS]
        | evScopeBoundaryReq s0 σT req =>
          dsimp only [ℓ0, eventStream] at hCurLook hEqL ⊢
          by_cases hEqS : σ = σT
          · subst hEqS
            let sst' : ScopeLocalState := { sst with boundaryReqs := mapSet req.reqId req sst.boundaryReqs }
            have hNext : (applyGlobal cfg M (s0, .evScopeBoundaryReq s0 σ req)).scopeState σ = some sst' := by
              apply scopeState_eq_of_placement hP' (ℓ := s0)
              · unfold applyGlobal; exact mapLookup_streamMapSet_self s0 _ M.streams
              · unfold applyLocal; simp [eventStream, hCurLook, sst']
            rw [hNext]; rfl
          · have hU : EventLeavesScopeUnchanged σ (.evScopeBoundaryReq s0 σT req) := by
              unfold EventLeavesScopeUnchanged
              repeat (first
                | constructor
                | (intro _ _ hE; injection hE with _ hSig _; exact hEqS hSig.symm)
                | (intro _ _ _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _ _; exact CommittedEvent.noConfusion)
                | (intro _ _; exact CommittedEvent.noConfusion)
                | (intro _; exact CommittedEvent.noConfusion))
            have hSame := applyGlobal_leaves_scopeState_unchanged hP hEvWF hU
            dsimp only [eventStream] at hSame
            rw [hSame, hS]
        | _ => simp [IsDataOnlyArtifactEvent] at hData
      · have hSame : (applyGlobal cfg M (ℓ0, ev)).scopeState σ = some sst := by
          apply scopeState_eq_of_placement hP' (ℓ := sst.homeLog)
          · unfold applyGlobal; rw [mapLookup_streamMapSet_ne hEqL]; exact hL
          · exact hLook
        rw [hSame]
  · intro v
    apply applyGlobal_leaves_nodeState_unchanged hP hEvWF
    cases ev <;> try (simp [IsDataOnlyArtifactEvent] at hData)
    all_goals
      exact ⟨fun _ _ _ => CommittedEvent.noConfusion,
             fun _ => CommittedEvent.noConfusion,
             fun _ _ => CommittedEvent.noConfusion⟩
  · intro p
    unfold MatState.prinState applyGlobal
    dsimp only
    by_cases hEq : prinLog p = eventStream ev
    · rw [← hEq, localAt_streamMapSet_self]
      unfold applyLocal
      cases ev <;> try (simp [IsDataOnlyArtifactEvent] at hData)
      all_goals
        dsimp only
        repeat (first | rfl | split)
    · rw [localAt_streamMapSet_ne cfg M.streams hEq]
  · intro a
    unfold MatState.agentState applyGlobal
    dsimp only
    by_cases hEq : agentLog a = eventStream ev
    · rw [← hEq, localAt_streamMapSet_self]
      unfold applyLocal
      cases ev <;> try (simp [IsDataOnlyArtifactEvent] at hData)
      all_goals
        dsimp only
        repeat (first | rfl | split)
    · rw [localAt_streamMapSet_ne cfg M.streams hEq]

theorem foldDataOnly_invariants {cfg : Config} {M : MatState}
    (evs : List CommittedEvent) (hP : MatPlacementWF cfg M)
    (hAll : ∀ e ∈ evs, IsDataOnlyArtifactEvent e) :
    let M' := (evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M
    (∀ σ, (M'.scopeState σ).map scopePolicyProj = (M.scopeState σ).map scopePolicyProj) ∧
    (∀ v, M'.nodeState v = M.nodeState v) ∧
    (∀ p, M'.prinState cfg p = M.prinState cfg p) ∧
    (∀ a, M'.agentState cfg a = M.agentState cfg a) := by
  induction evs generalizing M with
  | nil => exact ⟨fun _ => rfl, fun _ => rfl, fun _ => rfl, fun _ => rfl⟩
  | cons ev rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    have hD := hAll ev (List.Mem.head rest)
    have hP1 := applyGlobal_nonInit_preserves_placement cfg M ev hP (IsDataOnlyArtifactEvent_nonInit hD)
    obtain ⟨h1, h2, h3, h4⟩ := applyGlobal_dataOnly_invariants hP hD
    obtain ⟨ih1, ih2, ih3, ih4⟩ := ih hP1 (fun e he => hAll e (List.Mem.tail _ he))
    exact ⟨fun σ => (ih1 σ).trans (h1 σ),
           fun v => (ih2 v).trans (h2 v),
           fun p => (ih3 p).trans (h3 p),
           fun a => (ih4 a).trans (h4 a)⟩

theorem emitWatchEventsForWrite_dataOnly (cfg : Config) (M : MatState)
    (σSrc : ScopeId) (kSrc : SymbolKey) (eWrite : Nat) (origin : HopOrigin) :
    ∀ e ∈ emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin,
      IsDataOnlyArtifactEvent e := by
  unfold emitWatchEventsForWrite
  cases M.scopeState σSrc with
  | none => intro _ h; cases h
  | some sstSrc =>
    dsimp only
    let stepFn := fun (accSeq : List CommittedEvent × Nat) (pair : SubId × WatchSub) =>
      let (a, sOff) := accSeq
      let (_, sub) := pair
      let cascWatch : Nat :=
        match M.nodeState sub.watchNode with
        | none => 0
        | some nstW =>
          match M.scopeState nstW.inbScope with
          | some sstW => sstW.cascadeSteps
          | none => 0
      let hParent : Nat :=
        match origin with
        | .directOrDelegated => cascWatch
        | .boundaryObs oh => oh
        | .reactive hRem => hRem - 1
        | .artifactOp hBud => if hBud ≥ 1 then hBud - 1 else 0
      let hOut := Nat.min cascWatch hParent
      let readOk : Bool :=
        match checkScopeRead cfg M (.agent sub.agent) (some sub.watchChain) σSrc with
        | some eMin => decide (eWrite ≥ eMin)
        | none => false
      if decide (hOut ≥ 1) && readOk then
        let wid : WatchId := ⟨σSrc, eWrite, sub.subId, sOff⟩
        let wev : WatchEvent :=
          { evId := wid, srcScope := σSrc, writeEpoch := eWrite,
            agent := sub.agent, watchChain := sub.watchChain, hopsRem := hOut, consumed := false }
        (a ++ [CommittedEvent.evWatchEmitted sstSrc.homeLog σSrc wev], sOff + 1)
      else (a, sOff)
    suffices ∀ (subs : List (SubId × WatchSub)) (acc : List CommittedEvent) (seq : Nat),
        (∀ e ∈ acc, IsDataOnlyArtifactEvent e) →
        ∀ ev ∈ (subs.foldl stepFn (acc, seq)).1, IsDataOnlyArtifactEvent ev by
      exact this _ [] sstSrc.nextWatchSeq (fun _ h => by cases h)
    intro subs
    induction subs with
    | nil => intro acc _ hAcc; exact hAcc
    | cons hd tl ih =>
      rcases hd with ⟨sid, sub⟩
      intro acc seq hAcc
      rw [List.foldl_cons]
      dsimp only [stepFn]
      by_cases hCond : (decide (Nat.min
        (match M.nodeState sub.watchNode with
         | none => 0
         | some nstW => match M.scopeState nstW.inbScope with | some sstW => sstW.cascadeSteps | none => 0)
        (match origin with
         | .directOrDelegated =>
           match M.nodeState sub.watchNode with
           | none => 0
           | some nstW => match M.scopeState nstW.inbScope with | some sstW => sstW.cascadeSteps | none => 0
         | .boundaryObs oh => oh
         | .reactive hRem => hRem - 1
         | .artifactOp hBud => if hBud ≥ 1 then hBud - 1 else 0) ≥ 1) &&
        (match checkScopeRead cfg M (.agent sub.agent) (some sub.watchChain) σSrc with
         | some eMin => decide (eWrite ≥ eMin) | none => false)) = true
      · simp only [hCond, ↓reduceIte]
        apply ih
        intro e he
        cases List.mem_append.mp he with
        | inl hOld => exact hAcc e hOld
        | inr hSingle =>
          simp only [List.mem_singleton] at hSingle
          subst hSingle; trivial
      · have hCondF := Bool.eq_false_iff.mpr hCond
        simp only [hCondF, Bool.false_eq_true, ↓reduceIte]
        exact ih acc seq hAcc

/- @tracks M29 -> [P2, P4, P9, P10, P11, P12, P13] -/
theorem Safe_NoPolicyEscalationFromWrite (s : State) (invId : InvId)
    (ℓHost : LogId) (σHost : ScopeId) (ctx : InvCtx)
    (hFrame : s.mat.findOpenFrame invId = some (ℓHost, σHost, ctx))
    (hNoPol : ctx.cap.managePolicyScopes = [])
    (hNoDel : ctx.cap.delegateScopes = []) :
    (∀ σ patch, step s (.lblArtifactOp invId (.mopManagePolicy σ patch)) = none) ∧
    (∀ spec, step s (.lblArtifactOp invId (.mopDelegate spec)) = none) ∧
    (MatPlacementWF s.cfg s.mat →
      ∀ mop s', step s (.lblArtifactOp invId mop) = some s' →
        (∀ σ, (s'.mat.scopeState σ).map scopePolicyProj = (s.mat.scopeState σ).map scopePolicyProj) ∧
        (∀ v, s'.mat.nodeState v = s.mat.nodeState v) ∧
        (∀ p, s'.mat.prinState s'.cfg p = s.mat.prinState s.cfg p) ∧
        (∀ a, s'.mat.agentState s'.cfg a = s.mat.agentState s.cfg a)) := by
  have hRejectPol : ∀ σ patch, step s (.lblArtifactOp invId (.mopManagePolicy σ patch)) = none := by
    intro σ patch
    cases hs : step s (.lblArtifactOp invId (.mopManagePolicy σ patch)) with
    | none => rfl
    | some s' =>
      exfalso
      obtain ⟨_, _, ctx', hF', _, hB⟩ := Safe_ArtifactCapabilityConfinement hs
      rw [hFrame] at hF'; injection hF' with hT; injection hT with _ hR; injection hR with _ hC
      subst hC
      obtain ⟨_, _, _, _, _, hInCap⟩ := hB
      rw [hNoPol] at hInCap; cases hInCap
  have hRejectDel : ∀ spec, step s (.lblArtifactOp invId (.mopDelegate spec)) = none := by
    intro spec
    cases hs : step s (.lblArtifactOp invId (.mopDelegate spec)) with
    | none => rfl
    | some s' =>
      exfalso
      obtain ⟨_, _, ctx', hF', _, hB⟩ := Safe_ArtifactCapabilityConfinement hs
      rw [hFrame] at hF'; injection hF' with hT; injection hT with _ hR; injection hR with _ hC
      subst hC
      obtain ⟨hNE, hAll⟩ := hB
      cases hList : spec.scopeCapMap with
      | nil => exact hNE hList
      | cons hd tl =>
        obtain ⟨_, _, _, hInCap, _⟩ := hAll hd (by rw [hList]; exact List.Mem.head tl)
        rw [hNoDel] at hInCap; cases hInCap
  refine ⟨hRejectPol, hRejectDel, ?_⟩
  intro hP mop s' hStep
  have hCfg : s'.cfg = s.cfg := step_preserves_cfg hStep
  rw [hCfg]
  cases mop with
  | mopManagePolicy σ patch => rw [hRejectPol σ patch] at hStep; cases hStep
  | mopDelegate spec => rw [hRejectDel spec] at hStep; cases hStep
  | mopMutateAuthBinding p r => rw [(Safe_ArtifactForbiddenMicroOps s invId).1 p r] at hStep; cases hStep
  | mopRecoverNode v a rv => rw [(Safe_ArtifactForbiddenMicroOps s invId).2.1 v a rv] at hStep; cases hStep
  | mopForgeObservation rq u o => rw [(Safe_ArtifactForbiddenMicroOps s invId).2.2 rq u o] at hStep; cases hStep
  | mopRead σ k dstReg =>
    unfold step at hStep; dsimp only at hStep; rw [hFrame] at hStep; dsimp only at hStep
    cases hLH : mapLookup ℓHost s.mat.streams with
    | none => simp [hLH] at hStep
    | some stH =>
      simp only [hLH] at hStep
      cases hSH : mapLookup σHost stH.scopes with
      | none => simp [hSH] at hStep
      | some sstH =>
        simp only [hSH] at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases hEx : execArtifactMicroOp s ℓHost σHost ctx (.mopRead σ k dstReg) with
        | none => simp [hEx] at hStep
        | some evs =>
          rw [hEx] at hStep; injection hStep with hEq; subst hEq
          unfold execArtifactMicroOp at hEx; dsimp only at hEx
          cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
          | none => simp [hLA] at hEx
          | some pLA =>
            rcases pLA with ⟨_, cLive⟩
            cases hCR : checkScopeRead s.cfg s.mat ctx.caller ctx.chain? σ <;>
            cases hSc : s.mat.scopeState σ <;>
            simp only [hLA, hCR, hSc] at hEx <;> try cases hEx
            obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
            injection hEx with hEvs; subst hEvs
            exact foldDataOnly_invariants _ hP (fun e he => by simp at he; subst he; trivial)
  | mopWrite σDst k expr =>
    unfold step at hStep; dsimp only at hStep; rw [hFrame] at hStep; dsimp only at hStep
    cases hLH : mapLookup ℓHost s.mat.streams with
    | none => simp [hLH] at hStep
    | some stH =>
      simp only [hLH] at hStep
      cases hSH : mapLookup σHost stH.scopes with
      | none => simp [hSH] at hStep
      | some sstH =>
        simp only [hSH] at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases hEx : execArtifactMicroOp s ℓHost σHost ctx (.mopWrite σDst k expr) with
        | none => simp [hEx] at hStep
        | some evs =>
          rw [hEx] at hStep; injection hStep with hEq; subst hEq
          unfold execArtifactMicroOp at hEx; dsimp only at hEx
          cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst with
          | none => simp [hLA] at hEx
          | some pLA =>
            rcases pLA with ⟨_, cLive⟩
            cases hSc : s.mat.scopeState σDst with
            | none => simp [hLA, hSc] at hEx
            | some sstDst =>
              simp only [hLA, hSc] at hEx
              obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
              injection hEx with hEvs; subst hEvs
              apply foldDataOnly_invariants _ hP
              intro e he
              rcases List.mem_cons.mp he with rfl | h1
              · trivial
              · rcases List.mem_cons.mp h1 with rfl | h2
                · trivial
                · exact emitWatchEventsForWrite_dataOnly s.cfg s.mat σDst k _ (.artifactOp ctx.hopBudget) e h2
  | mopEmitAsk vTgt reqId reqPrims visAskRaw allowFwd expr =>
    unfold step at hStep; dsimp only at hStep; rw [hFrame] at hStep; dsimp only at hStep
    cases hLH : mapLookup ℓHost s.mat.streams with
    | none => simp [hLH] at hStep
    | some stH =>
      simp only [hLH] at hStep
      cases hSH : mapLookup σHost stH.scopes with
      | none => simp [hSH] at hStep
      | some sstH =>
        simp only [hSH] at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases hEx : execArtifactMicroOp s ℓHost σHost ctx (.mopEmitAsk vTgt reqId reqPrims visAskRaw allowFwd expr) with
        | none => simp [hEx] at hStep
        | some evs =>
          rw [hEx] at hStep; injection hStep with hEq; subst hEq
          unfold execArtifactMicroOp at hEx; dsimp only at hEx
          cases hNT : s.mat.nodeState vTgt with
          | none => simp [hNT] at hEx
          | some nstTgt =>
            simp only [hNT] at hEx
            cases hSc : s.mat.scopeState nstTgt.inbScope with
            | none => simp [hSc] at hEx
            | some sstInb =>
              simp only [hSc] at hEx
              split at hEx <;> try cases hEx
              obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
              obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
              obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
              injection hEx with hEvs; subst hEvs
              exact foldDataOnly_invariants _ hP (fun e he => by
                simp only [List.mem_cons, List.not_mem_nil, or_false] at he
                rcases he with rfl | rfl <;> trivial)
  | mopExternalIO reqId σDst prim expr =>
    unfold step at hStep; dsimp only at hStep; rw [hFrame] at hStep; dsimp only at hStep
    cases hLH : mapLookup ℓHost s.mat.streams with
    | none => simp [hLH] at hStep
    | some stH =>
      simp only [hLH] at hStep
      cases hSH : mapLookup σHost stH.scopes with
      | none => simp [hSH] at hStep
      | some sstH =>
        simp only [hSH] at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases hEx : execArtifactMicroOp s ℓHost σHost ctx (.mopExternalIO reqId σDst prim expr) with
        | none => simp [hEx] at hStep
        | some evs =>
          rw [hEx] at hStep; injection hStep with hEq; subst hEq
          unfold execArtifactMicroOp at hEx; dsimp only at hEx
          obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
          cases hSc : s.mat.scopeState σDst with
          | none => simp [hSc] at hEx
          | some sstDst =>
            cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst with
            | none => simp [hSc, hLA] at hEx
            | some pLA =>
              rcases pLA with ⟨_, cLive⟩
              simp only [hSc, hLA] at hEx
              obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
              injection hEx with hEvs; subst hEvs
              exact foldDataOnly_invariants _ hP (fun e he => by
                simp only [List.mem_cons, List.not_mem_nil, or_false] at he
                rcases he with rfl | rfl <;> trivial)

/-- Step generators for `H4` confined execution parameterized by private secret `secretVal`. -/
def h4ConfinedGens (secretVal : Nat) : List (State → Label) :=
  let artTrojan : Artifact :=
    { kind := .operator, author := Falsify.pU2, reqPrims := [uPure],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 666 }
  let dTrojan := artifactDigest artTrojan
  let sExpU2 : ScopeId := ⟨202⟩
  let sPrivU3 : ScopeId := ⟨301⟩
  let hInvoke : CapMask :=
    { CapMask.bot with
      readScopes := [sPrivU3]
      writeScopes := [sPrivU3, Falsify.v0Exp]
      emitAskCaps := [(v0, Visibility.publicAuth)]
      extIOPrims := [Falsify.uHttpAttest] }
  let invT : InvId := ⟨40⟩
  [ fun s => Falsify.mkBootLbl s Falsify.pU2 Falsify.skU2Boot (Falsify.mkCreateNodeStandard 20 Falsify.pU2 Falsify.skU2Boot)
  , fun s => Falsify.mkBootLbl s Falsify.pU2 Falsify.skU2Boot (.opManagePolicy sExpU2 (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
  , fun s => Falsify.mkBootLbl s Falsify.pU2 Falsify.skU2Boot (.opStoreArtifact sExpU2 artTrojan)
  , fun s => Falsify.mkBootLbl s Falsify.pU2 Falsify.skU2Boot (.opSetOverlay sExpU2 ⟨1⟩ (.localValue dTrojan))
  , fun s => Falsify.mkBootLbl s Falsify.pU3 Falsify.skU3Boot (Falsify.mkCreateNodeStandard 30 Falsify.pU3 Falsify.skU3Boot)
  , fun s => Falsify.mkBootLbl s Falsify.pU3 Falsify.skU3Boot (.opWriteData sPrivU3 ⟨10⟩ (.valNat secretVal))
  , fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opManagePolicy Falsify.v0Exp
      (.addAclGrant Falsify.pU3 { CapMask.bot with readScopes := [Falsify.v0Exp], writeScopes := [Falsify.v0Exp], extIOPrims := [Falsify.uHttpAttest] }
        .forwardFromGrantEpoch .unbounded))
  , fun s => Falsify.mkBootLbl s Falsify.pU3 Falsify.skU3Boot (.opBeginInvoke invT sPrivU3 dTrojan hInvoke 8 [] [])
  , fun _ => .lblArtifactOp invT (.mopRead sPrivU3 ⟨99⟩ ⟨0⟩)
  , fun _ => .lblArtifactOp invT (.mopRead sPrivU3 ⟨10⟩ ⟨1⟩)
  , fun _ => .lblArtifactOp invT (.mopWrite sPrivU3 ⟨11⟩ (.combine .div (.const (.valNat 1)) (.reg ⟨1⟩))) ]

def h4ConfinedPost (s : State) : Bool :=
  let sPrivU3 : ScopeId := ⟨301⟩
  let invT : InvId := ⟨40⟩
  (step s (.lblArtifactOp invT (.mopWrite Falsify.v0Exp ⟨88⟩ (.reg ⟨1⟩)))).isNone &&
  (step s (.lblArtifactOp invT (.mopEmitAsk v0 ⟨1⟩ [uPure] Visibility.publicAuth true (.reg ⟨1⟩)))).isNone &&
  (step s (.lblArtifactOp invT (.mopExternalIO ⟨50⟩ Falsify.v0Exp Falsify.uHttpAttest (.reg ⟨1⟩)))).isNone &&
  (step s (.lblArtifactOp invT (.mopManagePolicy sPrivU3 (.setVis Visibility.publicAuth .forwardFromGrantEpoch)))).isNone

theorem h4ConfinedRun0_ok :
    checkGenRun (initState Falsify.baseConfig) (h4ConfinedGens 0) h4ConfinedPost = true := by decide

theorem h4ConfinedRun7_ok :
    checkGenRun (initState Falsify.baseConfig) (h4ConfinedGens 7) h4ConfinedPost = true := by decide

theorem h4TwoRunScrubEq :
    (match runGenList (initState Falsify.baseConfig) (h4ConfinedGens 0),
           runGenList (initState Falsify.baseConfig) (h4ConfinedGens 7) with
     | some (sRun0, _), some (sRun7, _) =>
       (sRun0.mat.scopeState ⟨301⟩ != sRun7.mat.scopeState ⟨301⟩) &&
       (scrubMat ⟨301⟩ sRun0.mat == scrubMat ⟨301⟩ sRun7.mat)
     | _, _ => false) = true := by decide

/- @tracks M29 -> [P2, P4, P9, P10, P11, P12, P13] -/
theorem Reach_ConfinedArtifactExecution :
    Falsify.checkH4 = true ∧
    ∃ (tr0 tr7 : List Label) (sRun0 sRun7 : State),
      Steps (initState Falsify.baseConfig) tr0 sRun0 ∧
      Steps (initState Falsify.baseConfig) tr7 sRun7 ∧
      h4ConfinedPost sRun0 = true ∧
      h4ConfinedPost sRun7 = true ∧
      sRun0.mat.scopeState ⟨301⟩ ≠ sRun7.mat.scopeState ⟨301⟩ ∧
      LowEquiv ⟨301⟩ sRun0 sRun7 := by
  refine ⟨Falsify.H4_verified, ?_⟩
  have h0 := h4ConfinedRun0_ok
  have h7 := h4ConfinedRun7_ok
  have hSc := h4TwoRunScrubEq
  unfold checkGenRun at h0 h7
  cases hR0 : runGenList (initState Falsify.baseConfig) (h4ConfinedGens 0) with
  | none => rw [hR0] at h0; cases h0
  | some p0 =>
    rcases p0 with ⟨sRun0, tr0⟩
    cases hR7 : runGenList (initState Falsify.baseConfig) (h4ConfinedGens 7) with
    | none => rw [hR7] at h7; cases h7
    | some p7 =>
      rcases p7 with ⟨sRun7, tr7⟩
      rw [hR0] at h0; rw [hR7] at h7
      rw [hR0, hR7] at hSc
      dsimp only at hSc
      simp only [Bool.and_eq_true, bne_iff_ne, beq_iff_eq] at hSc
      have hSteps0 := runGenList_to_Steps hR0
      have hSteps7 := runGenList_to_Steps hR7
      have hCfg0 := Steps_preserves_cfg hSteps0
      have hCfg7 := Steps_preserves_cfg hSteps7
      have hWK0 := Steps_preserves_WellKeyedMat (WellKeyedMat_initMat Falsify.baseConfig) hSteps0
      exact ⟨tr0, tr7, sRun0, sRun7, hSteps0, hSteps7, h0, h7, hSc.1,
        ⟨hCfg0.trans hCfg7.symm, hWK0, hSc.2⟩⟩

/-- Step generators for owner-authorized explicit `Declassify` (`(sPrivU3, .toScope v0Exp)`). -/
def h4ExplicitDeclassGens : List (State → Label) :=
  let artExportSummary : Artifact :=
    { kind := .operator, author := Falsify.pU2, reqPrims := [uPure],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 777 }
  let dArt := artifactDigest artExportSummary
  let sExpU2 : ScopeId := ⟨202⟩
  let sPrivU3 : ScopeId := ⟨301⟩
  let hDeclass : CapMask :=
    { CapMask.bot with
      readScopes := [sPrivU3]
      writeScopes := [sPrivU3, Falsify.v0Exp]
      declassifyEdges := [(sPrivU3, .toScope Falsify.v0Exp)] }
  let invD : InvId := ⟨41⟩
  [ fun s => Falsify.mkBootLbl s Falsify.pU2 Falsify.skU2Boot (Falsify.mkCreateNodeStandard 20 Falsify.pU2 Falsify.skU2Boot)
  , fun s => Falsify.mkBootLbl s Falsify.pU2 Falsify.skU2Boot (.opManagePolicy sExpU2 (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
  , fun s => Falsify.mkBootLbl s Falsify.pU2 Falsify.skU2Boot (.opStoreArtifact sExpU2 artExportSummary)
  , fun s => Falsify.mkBootLbl s Falsify.pU2 Falsify.skU2Boot (.opSetOverlay sExpU2 ⟨1⟩ (.localValue dArt))
  , fun s => Falsify.mkBootLbl s Falsify.pU3 Falsify.skU3Boot (Falsify.mkCreateNodeStandard 30 Falsify.pU3 Falsify.skU3Boot)
  , fun s => Falsify.mkBootLbl s Falsify.pU3 Falsify.skU3Boot (.opWriteData sPrivU3 ⟨10⟩ (.valNat 42))
  , fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opManagePolicy Falsify.v0Exp
      (.addAclGrant Falsify.pU3 { CapMask.bot with readScopes := [Falsify.v0Exp], writeScopes := [Falsify.v0Exp] }
        .forwardFromGrantEpoch .unbounded))
  , fun s => Falsify.mkBootLbl s Falsify.pU3 Falsify.skU3Boot (.opBeginInvoke invD sPrivU3 dArt hDeclass 4 [] [])
  , fun _ => .lblArtifactOp invD (.mopRead sPrivU3 ⟨10⟩ ⟨0⟩)
  , fun _ => .lblArtifactOp invD (.mopWrite Falsify.v0Exp ⟨88⟩ (.reg ⟨0⟩))
  , fun s => Falsify.mkBootLbl s Falsify.pU3 Falsify.skU3Boot (.opEndInvoke invD) ]

def h4ExplicitDeclassPost (s : State) : Bool :=
  match evalRead s (.root Falsify.pM1) none Falsify.v0Exp with
  | some entries =>
    match mapLookup ⟨88⟩ entries with
    | some (v, _) => v == .valSome (.valNat 42)
    | none => false
  | none => false

theorem h4ExplicitDeclass_ok :
    checkGenRun (initState Falsify.baseConfig) h4ExplicitDeclassGens h4ExplicitDeclassPost = true := by
  decide

/- @tracks M29 -> [P2, P4, P9, P10, P11, P12, P13] -/
theorem Reach_ExplicitDeclassification :
    ∃ (trace : List Label) (s' : State),
      Steps (initState Falsify.baseConfig) trace s' ∧ h4ExplicitDeclassPost s' = true :=
  checkGenRun_sound h4ExplicitDeclass_ok

/-! ## 3. `M27` · Self-Sovereign Credential Binding & Cross-Scope Non-Impersonation -/

/-- Credential rule pinned exclusively to keys/subjects in `K_u` (zero `trackVerifierSym`). -/
def CredRuleInKeys (cfg : Config) (K_u : List KeyId) : CredRule → Prop
  | .bootKey pk => pk.id ∈ K_u
  | .extClaim (.pinVerifierDigest _) iss sub => (cfg.extClaimKey iss sub).id ∈ K_u
  | .extClaim (.trackVerifierSym _ _ _) _ _ => False

/-- Scope-level isolation invariant for scopes `σ ∈ Σ(v_u)` owned solely by `p_u`. -/
def ScopeIsolatedFor (p_u : PrincipalId) (v_u : NodeId) (sst : ScopeLocalState) : Prop :=
  sst.owner = v_u ∧
  sst.admins = [p_u] ∧
  (∀ p g, (p, g) ∈ sst.aclGrants → p ≠ p_u → g.revoked = true) ∧
  (∀ lid sl, (lid, sl) ∈ sst.linkSlices → sl.revokedOnScope = true) ∧
  (∀ r req, (r, req) ∈ sst.boundaryReqs → req.fulfilled = true)

/-- Pending-auth challenge safety for `p_u`: either initiated with `pkEph.id ∈ K_u`, or unverified
    and lacking a valid IdP signature under `cfg.extClaimKey ch.iss ch.sub`. -/
def PendingAuthSafeFor (cfg : Config) (p_u : PrincipalId) (K_u : List KeyId)
    (ch : PendingAuthChallenge) : Prop :=
  ch.targetPrin = p_u →
    ch.pkEph.id ∈ K_u ∨
    (ch.status ≠ .verified ∧
     verifySig (cfg.extClaimKey ch.iss ch.sub)
       (.msgExtClaim ch.dVer ch.iss ch.sub ch.pkEph) ch.extProof = false)

/-- Protected policy, overlay, dependency, artifact, and data projection of a scope. -/
structure ScopeProtectedState where
  homeLog : LogId
  owner : NodeId
  role : ScopeRole
  admins : List PrincipalId
  vis : Visibility
  aclGrants : List (PrincipalId × AclGrant)
  quota : InboundQuota
  quorum : Nat
  requiredChecks : List CheckId
  cascadeSteps : Nat
  deps : List (NodeId × DepEdgeMode)
  ov : List (SymbolKey × (OverlayCell × Nat))
  scopeArtifacts : List (Digest × (Artifact × Nat))
  anchoredClosure : List (SymbolKey × (Digest × Nat))
  data : List (SymbolKey × (Value × Nat))
  deriving DecidableEq, Repr

def scopeProtectedProj (sst : ScopeLocalState) : ScopeProtectedState :=
  { homeLog := sst.homeLog
    owner := sst.owner
    role := sst.role
    admins := sst.admins
    vis := sst.vis
    aclGrants := sst.aclGrants
    quota := sst.quota
    quorum := sst.quorum
    requiredChecks := sst.requiredChecks
    cascadeSteps := sst.cascadeSteps
    deps := sst.deps
    ov := sst.ov
    scopeArtifacts := sst.scopeArtifacts
    anchoredClosure := sst.anchoredClosure
    data := sst.data }

/-- `IsolatedPrivateNode(s, p_u, v_u, K_u)` (`M27`):
    (a) `p_u ∈ P_active` and `v_u ∈ V_active \ {v_0}`;
    (b) `∀ σ ∈ Σ(v_u)`, `admins(σ) = [p_u]`, `vis(σ_{v_u}^{priv}) = OwnerOnly`, and zero unrevoked
        grants/links/open-frames/unfulfilled-IO on `Σ(v_u)` authorize actors outside `{p_u}`;
    (c) `recoveryAnchors(v_u) ⊆ {p_u} × K_u`;
    (d) `prinRecKey(p_u) ∈ K_u`, all keys and `extClaimKey(iss, sub)` in `authBinding(p_u)` lie in
        `K_u` with `PinVerifierDigest` bindings only, and in-flight `pendingAuth` challenges for
        `p_u` satisfy `PendingAuthSafeFor`. -/
/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
def IsolatedPrivateNode (s : State) (p_u : PrincipalId) (v_u : NodeId) (K_u : List KeyId) : Prop :=
  WellKeyedMat s.mat ∧
  p_u ∈ s.mat.activePrincipals s.cfg ∧
  v_u ∈ s.mat.activeNodes ∧
  v_u ≠ v0 ∧
  (∃ pst_u, s.mat.prinState s.cfg p_u = some pst_u ∧
    pst_u.prinRecKey.id ∈ K_u ∧
    ∀ rule ∈ pst_u.authBinding, CredRuleInKeys s.cfg K_u rule) ∧
  (∃ nst_u sPriv_u sExp_u sInb_u,
    s.mat.nodeState v_u = some nst_u ∧
    s.mat.scopeState nst_u.privScope = some sPriv_u ∧
    s.mat.scopeState nst_u.expScope = some sExp_u ∧
    s.mat.scopeState nst_u.inbScope = some sInb_u ∧
    sPriv_u.role = .priv ∧ sExp_u.role = .exp ∧ sInb_u.role = .inb ∧
    sPriv_u.vis = Visibility.ownerOnly ∧
    (∀ pA pkA, (pA, pkA) ∈ nst_u.recoveryAnchors → pA = p_u ∧ pkA.id ∈ K_u) ∧
    ScopeIsolatedFor p_u v_u sPriv_u ∧
    ScopeIsolatedFor p_u v_u sExp_u ∧
    ScopeIsolatedFor p_u v_u sInb_u) ∧
  (∀ pSt ∈ s.mat.streams, ∀ pSc ∈ pSt.2.scopes, ∀ pFr ∈ pSc.2.invFrames,
    pFr.2.caller ≠ .root p_u) ∧
  (∀ pCh ∈ (s.mat.bnd s.cfg).pendingAuth,
    PendingAuthSafeFor s.cfg p_u K_u pCh.2)

/-- Signature available to an adversary lacking `K_u` private keys (including historical replays
    from `s.log` at stale `prinNonce` / `recoveryEpoch`, used `reqId ∈ usedReqIds`, consumed/expired
    challenges, or old attested `pkEph ∈ K_u`). -/
def AdversarialOrReplaySig (s : State) (p_u : PrincipalId) (K_u : List KeyId) (sig : Sig) : Prop :=
  sig.signer.id ∉ K_u ∨
  (match sig.msg with
   | .msgBoot p n _ => p = p_u ∧ ∃ pst, s.mat.prinState s.cfg p_u = some pst ∧ n < pst.prinNonce
   | .msgEnrollSponsor p n _ _ => p = p_u ∧ ∃ pst, s.mat.prinState s.cfg p_u = some pst ∧ n < pst.prinNonce
   | .msgPrinRec p n _ _ => p = p_u ∧ ∃ pst, s.mat.prinState s.cfg p_u = some pst ∧ n < pst.prinNonce
   | .msgScopeRec v ep _ => ∃ nst, s.mat.nodeState v = some nst ∧ ep < nst.recoveryEpoch
   | .msgExtClaim _ _ _ oldPkEph => oldPkEph.id ∈ K_u
   | .msgAuthInit rOld _ _ _ _ _ => rOld ∈ (s.mat.bnd s.cfg).usedReqIds
   | .msgAuthDone p rOld _ =>
     p = p_u ∧
     (∀ ch, mapLookup rOld (s.mat.bnd s.cfg).pendingAuth = some ch →
       ch.status = .consumed ∨ ch.expiresAt ≤ s.mat.clock s.cfg)
   | _ => False)

def AdversarialPrinProof (s : State) (p_u : PrincipalId) (K_u : List KeyId)
    (p : PrincipalId) (auth : PrinProof) : Prop :=
  match auth with
  | .activeSess tok =>
    p ≠ p_u ∨
    (∀ pst expAt, s.mat.prinState s.cfg p_u = some pst →
      mapLookup tok pst.sessions = some expAt → ¬ (s.mat.clock s.cfg < expAt))
  | .bootSig _ sig => p ≠ p_u ∨ AdversarialOrReplaySig s p_u K_u sig
  | .prinRecSig _ sig => p ≠ p_u ∨ AdversarialOrReplaySig s p_u K_u sig
  | .scopeRecSig _ _ sig => p ≠ p_u ∨ AdversarialOrReplaySig s p_u K_u sig

/-- Adversarial transition label (`M27`): permits arbitrary `lblBoundary` transitions, arbitrary
    steward/recovery/agent/reactive/artifact operations by any `p ≠ p_u` (even holding full
    `admins` and `recoveryAnchors` over `v0` and all `v ≠ v_u`), bogus `lblAuthInit`/`lblAuthComplete`
    targeting `p_u` without `K_u` private keys, and historical signature/expired-session/used-`reqId`/
    consumed-or-expired-challenge replays (including verbatim replays of `p_u`'s own historical
    `lblAuthInit` and `lblAuthComplete` labels). -/
/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
def NonUserAdversarialLabel (s : State) (p_u : PrincipalId) (K_u : List KeyId) (lbl : Label) : Prop :=
  match lbl with
  | .lblEnrollPrincipal _ _ _ _ sponsor? =>
    match sponsor? with
    | some (pSp, spAuth) => AdversarialPrinProof s p_u K_u pSp spAuth
    | none => True
  | .lblAuthInit reqId p _ _ _ extProof pkEph sigInit =>
    p ≠ p_u ∨
    reqId ∈ (s.mat.bnd s.cfg).usedReqIds ∨
    ((pkEph.id ∉ K_u ∨ AdversarialOrReplaySig s p_u K_u sigInit) ∧
     AdversarialOrReplaySig s p_u K_u extProof)
  | .lblAuthComplete p reqId _ sigEph =>
    p ≠ p_u ∨
    AdversarialOrReplaySig s p_u K_u sigEph ∨
    (∀ ch, mapLookup reqId (s.mat.bnd s.cfg).pendingAuth = some ch →
      ch.status = .consumed ∨ ch.expiresAt ≤ s.mat.clock s.cfg)
  | .lblPrincipal p auth _ =>
    AdversarialPrinProof s p_u K_u p auth
  | .lblDelegated _ _ _ _ => True
  | .lblAgentRevoke _ _ _ _ => True
  | .lblReactive _ _ _ _ _ => True
  | .lblArtifactOp _ _ => True
  | .lblBoundary _ => True

/-- Multi-step `Steps` execution where each step satisfies `NonUserAdversarialLabel` in its pre-state. -/
/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
inductive AdversarialSteps (p_u : PrincipalId) (K_u : List KeyId) :
    State → List Label → State → Prop where
  | nil (s : State) : AdversarialSteps p_u K_u s [] s
  | cons {s s1 s2 : State} {lbl : Label} {rest : List Label} :
      NonUserAdversarialLabel s p_u K_u lbl →
      step s lbl = some s1 →
      AdversarialSteps p_u K_u s1 rest s2 →
      AdversarialSteps p_u K_u s (lbl :: rest) s2

/-- State-independent specialization of `NonUserAdversarialLabel` for any label whose principal
    proofs/signatures targeting `p_u` carry no `K_u` private keys and no active `p_u` session. -/
/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
def KeyDisjointAdversarialLabel (p_u : PrincipalId) (K_u : List KeyId) (lbl : Label) : Prop :=
  match lbl with
  | .lblEnrollPrincipal _ _ _ _ sponsor? =>
    match sponsor? with
    | some (pSp, spAuth) =>
      pSp ≠ p_u ∨
      match spAuth with
      | .activeSess _ => False
      | .bootSig _ sig => sig.signer.id ∉ K_u
      | .prinRecSig _ sig => sig.signer.id ∉ K_u
      | .scopeRecSig _ _ sig => sig.signer.id ∉ K_u
    | none => True
  | .lblAuthInit _ p _ _ _ extProof _ sigInit =>
    p ≠ p_u ∨ (sigInit.signer.id ∉ K_u ∧ extProof.signer.id ∉ K_u)
  | .lblAuthComplete p _ _ sigEph =>
    p ≠ p_u ∨ sigEph.signer.id ∉ K_u
  | .lblPrincipal p auth _ =>
    p ≠ p_u ∨
    match auth with
    | .activeSess _ => False
    | .bootSig _ sig => sig.signer.id ∉ K_u
    | .prinRecSig _ sig => sig.signer.id ∉ K_u
    | .scopeRecSig _ _ sig => sig.signer.id ∉ K_u
  | _ => True

theorem KeyDisjoint_implies_NonUserAdversarial (s : State) (p_u : PrincipalId)
    (K_u : List KeyId) {lbl : Label}
    (h : KeyDisjointAdversarialLabel p_u K_u lbl) :
    NonUserAdversarialLabel s p_u K_u lbl := by
  cases lbl with
  | lblEnrollPrincipal _ _ _ _ sponsor? =>
    cases sponsor? with
    | none => trivial
    | some sp =>
      rcases sp with ⟨pSp, spAuth⟩
      dsimp only [KeyDisjointAdversarialLabel] at h
      dsimp only [NonUserAdversarialLabel, AdversarialPrinProof]
      rcases h with hNe | hSig
      · cases spAuth <;> exact Or.inl hNe
      · cases spAuth with
        | activeSess _ => cases hSig
        | bootSig _ _ => exact Or.inr (Or.inl hSig)
        | prinRecSig _ _ => exact Or.inr (Or.inl hSig)
        | scopeRecSig _ _ _ => exact Or.inr (Or.inl hSig)
  | lblAuthInit _ p _ _ _ extProof _ sigInit =>
    dsimp only [KeyDisjointAdversarialLabel] at h
    rcases h with hNe | ⟨h1, h2⟩
    · exact Or.inl hNe
    · exact Or.inr (Or.inr ⟨Or.inr (Or.inl h1), Or.inl h2⟩)
  | lblAuthComplete _ _ _ _ =>
    dsimp only [KeyDisjointAdversarialLabel] at h
    rcases h with hNe | hSig
    · exact Or.inl hNe
    · exact Or.inr (Or.inl (Or.inl hSig))
  | lblPrincipal p auth _ =>
    dsimp only [KeyDisjointAdversarialLabel] at h
    dsimp only [NonUserAdversarialLabel, AdversarialPrinProof]
    rcases h with hNe | hSig
    · cases auth <;> exact Or.inl hNe
    · cases auth with
        | activeSess _ => cases hSig
        | bootSig _ _ => exact Or.inr (Or.inl hSig)
        | prinRecSig _ _ => exact Or.inr (Or.inl hSig)
        | scopeRecSig _ _ _ => exact Or.inr (Or.inl hSig)
  | _ => trivial

theorem Steps_to_AdversarialSteps {p_u : PrincipalId} {K_u : List KeyId}
    {s s' : State} {trace : List Label}
    (hAll : ∀ lbl ∈ trace, KeyDisjointAdversarialLabel p_u K_u lbl)
    (hSteps : Steps s trace s') :
    AdversarialSteps p_u K_u s trace s' := by
  induction hSteps with
  | nil st => exact AdversarialSteps.nil st
  | @cons s0 s1 s2 lbl rest hStep _ ih =>
    have hHead := KeyDisjoint_implies_NonUserAdversarial s0 p_u K_u (hAll lbl (List.Mem.head rest))
    exact AdversarialSteps.cons hHead hStep (ih (fun l hl => hAll l (List.Mem.tail _ hl)))

theorem AdversarialSteps_to_Steps {p_u : PrincipalId} {K_u : List KeyId}
    {s s' : State} {trace : List Label}
    (hAdv : AdversarialSteps p_u K_u s trace s') :
    Steps s trace s' := by
  induction hAdv with
  | nil st => exact Steps.nil st
  | cons _ hStep _ ih => exact Steps.cons hStep ih

/-! ### 3.1 Authority & Credential Characterization on `IsolatedPrivateNode` -/

theorem mem_mapSet_cases {κ ν : Type} [DecidableEq κ] {k : κ} {v : ν}
    {m : List (κ × ν)} {p : κ × ν} (h : p ∈ mapSet k v m) :
    p = (k, v) ∨ (p ∈ m ∧ p.1 ≠ k) := by
  unfold mapSet at h
  cases List.mem_cons.mp h with
  | inl hEq => exact Or.inl hEq
  | inr hTl => exact Or.inr (mem_mapErase_sub k hTl)

theorem resolvedExtClaims_in_keys {cfg : Config} {M : MatState} {p_u : PrincipalId}
    {K_u : List KeyId} {pst_u : PrinLocalState}
    (hPst : M.prinState cfg p_u = some pst_u)
    (hRules : ∀ r ∈ pst_u.authBinding, CredRuleInKeys cfg K_u r)
    {dVer : Digest} {iss : IssuerId} {sub : SubjectId}
    (hMem : (dVer, iss, sub) ∈ resolvedExtClaims cfg M p_u) :
    CredRule.extClaim (.pinVerifierDigest dVer) iss sub ∈ pst_u.authBinding ∧
    (cfg.extClaimKey iss sub).id ∈ K_u := by
  unfold resolvedExtClaims at hMem
  rw [hPst] at hMem
  dsimp only at hMem
  suffices ∀ (rules : List CredRule),
      (∀ r ∈ rules, r ∈ pst_u.authBinding ∧ CredRuleInKeys cfg K_u r) →
      (dVer, iss, sub) ∈ rules.foldr (fun rule acc =>
        match rule with
        | .bootKey _ => acc
        | .extClaim verRef iss0 sub0 =>
          let d? := match verRef with
            | .pinVerifierDigest d => some d
            | .trackVerifierSym v ch k => (resolveAtCursor cfg M (.root p_u) none v ch k).1
          match d? with
          | some d => setInsert (d, iss0, sub0) acc
          | none => acc) [] →
      CredRule.extClaim (.pinVerifierDigest dVer) iss sub ∈ pst_u.authBinding ∧
      (cfg.extClaimKey iss sub).id ∈ K_u by
    exact this pst_u.authBinding (fun r hr => ⟨hr, hRules r hr⟩) hMem
  intro rules
  induction rules with
  | nil => intro _ h; cases h
  | cons hd tl ih =>
    intro hSub hIn
    rw [List.foldr_cons] at hIn
    have hHd := hSub hd (List.Mem.head tl)
    have hTl : ∀ r ∈ tl, r ∈ pst_u.authBinding ∧ CredRuleInKeys cfg K_u r :=
      fun r hr => hSub r (List.Mem.tail _ hr)
    cases hd with
    | bootKey _ => exact ih hTl hIn
    | extClaim verRef iss0 sub0 =>
      cases verRef with
      | trackVerifierSym _ _ _ => exact False.elim hHd.2
      | pinVerifierDigest d0 =>
        cases (mem_setInsert (d0, iss0, sub0) (dVer, iss, sub) _).mp hIn with
        | inl hEq =>
          injection hEq with h1 h2
          injection h2 with h2 h3
          subst h1 h2 h3
          exact hHd
        | inr hRest => exact ih hTl hRest

theorem evalChain_none_of_allSlicesRevoked (cfg : Config) (M : MatState)
    (α : ActorId) (chain : List DelegationId) {σ : ScopeId} {sst : ScopeLocalState}
    (hSc : M.scopeState σ = some sst)
    (hSlices : ∀ lid sl, (lid, sl) ∈ sst.linkSlices → sl.revokedOnScope = true) :
    evalChain cfg M α chain σ = none := by
  unfold evalChain
  cases (chain.isEmpty || !noDupList chain)
  · simp only [Bool.false_eq_true, ↓reduceIte, hSc]
    cases chain with
    | nil => rfl
    | cons firstId rest =>
      dsimp only
      cases M.findLinkCore firstId with
      | none => rfl
      | some firstCore =>
        dsimp only
        cases firstCore.delegator with
        | agent _ => rfl
        | root p0 =>
          dsimp only
          unfold evalChain.checkLinks
          cases M.findLinkCore firstId with
          | none => rfl
          | some lc =>
            cases hLook : mapLookup firstId sst.linkSlices with
            | none => rfl
            | some sl =>
              have hRev : sl.revokedOnScope = true := hSlices firstId sl (mapLookup_some_mem hLook)
              dsimp only
              simp [hRev]
  · rfl

theorem checkRootWatermark_none_of_isolatedPriv (cfg : Config) (M : MatState)
    {p_u p : PrincipalId} {v_u : NodeId} {σ : ScopeId} {sst : ScopeLocalState}
    (hSc : M.scopeState σ = some sst)
    (hIsoSc : ScopeIsolatedFor p_u v_u sst)
    (hVis : sst.vis = Visibility.ownerOnly)
    (hNe : p ≠ p_u) :
    checkRootScopeReadWatermark cfg M p σ = none := by
  rcases hIsoSc with ⟨_, hAdm, hGrants, _, _⟩
  unfold checkRootScopeReadWatermark
  rw [hSc]
  dsimp only
  have hNotAdm : p ∉ sst.admins := by rw [hAdm]; simp [hNe]
  have hVW : visAllows sst.vis sst.admins [] p = false := by
    rw [hVis, hAdm]
    simp [Visibility.ownerOnly, visAllows, hNe]
  simp only [hNotAdm, ↓reduceIte, hVW, Bool.false_eq_true]
  cases hLook : mapLookup p sst.aclGrants with
  | none => rfl
  | some g =>
    have hRev : g.revoked = true := hGrants p g (mapLookup_some_mem hLook) hNe
    simp [hRev]

theorem rootAuthOnScope_nonOwner_isolated (cfg : Config) (M : MatState)
    {p_u p : PrincipalId} {v_u : NodeId} {σ : ScopeId} {sst : ScopeLocalState}
    (hSc : M.scopeState σ = some sst)
    (hIsoSc : ScopeIsolatedFor p_u v_u sst)
    (hNe : p ≠ p_u) :
    (rootAuthOnScope cfg M p σ).writeScopes = [] ∧
    (rootAuthOnScope cfg M p σ).managePolicyScopes = [] ∧
    (rootAuthOnScope cfg M p σ).delegateScopes = [] ∧
    (rootAuthOnScope cfg M p σ).triageNodes = [] ∧
    (rootAuthOnScope cfg M p σ).declassifyEdges = [] ∧
    (rootAuthOnScope cfg M p σ).extIOPrims = [] := by
  rcases hIsoSc with ⟨_, hAdm, hGrants, _, _⟩
  unfold rootAuthOnScope
  rw [hSc]
  dsimp only
  have hNotAdm : p ∉ sst.admins := by rw [hAdm]; simp [hNe]
  simp only [hNotAdm, ↓reduceIte]
  have hJoinBot : ∀ (vPart rPart : CapMask),
      vPart.writeScopes = [] → vPart.managePolicyScopes = [] → vPart.delegateScopes = [] →
      vPart.triageNodes = [] → vPart.declassifyEdges = [] → vPart.extIOPrims = [] →
      rPart.writeScopes = [] → rPart.managePolicyScopes = [] → rPart.delegateScopes = [] →
      rPart.triageNodes = [] → rPart.declassifyEdges = [] → rPart.extIOPrims = [] →
      let c := CapMask.join (CapMask.join CapMask.bot CapMask.bot) (CapMask.join vPart rPart)
      c.writeScopes = [] ∧ c.managePolicyScopes = [] ∧ c.delegateScopes = [] ∧
      c.triageNodes = [] ∧ c.declassifyEdges = [] ∧ c.extIOPrims = [] := by
    intro vP rP hw1 hm1 hd1 ht1 hdec1 he1 hw2 hm2 hd2 ht2 hdec2 he2
    dsimp only [CapMask.join, CapMask.bot]
    rw [hw1, hm1, hd1, ht1, hdec1, he1, hw2, hm2, hd2, ht2, hdec2, he2]
    exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩
  cases hLook : mapLookup p sst.aclGrants with
  | none =>
    dsimp only
    apply hJoinBot <;> repeat (first | rfl | split)
  | some g =>
    have hRev : g.revoked = true := hGrants p g (mapLookup_some_mem hLook) hNe
    dsimp only
    simp only [hRev, Bool.not_true, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
    apply hJoinBot <;> repeat (first | rfl | split)

theorem checkScopeRead_none_of_isolatedPriv (cfg : Config) (M : MatState)
    {p_u : PrincipalId} {v_u : NodeId} {σ : ScopeId} {sst : ScopeLocalState}
    (hSc : M.scopeState σ = some sst)
    (hIsoSc : ScopeIsolatedFor p_u v_u sst)
    (hVis : sst.vis = Visibility.ownerOnly)
    {α : ActorId} {chain? : Option (List DelegationId)}
    (hNotOwner : α ≠ .root p_u) :
    checkScopeRead cfg M α chain? σ = none := by
  unfold checkScopeRead
  cases α with
  | root p =>
    cases chain? with
    | none =>
      have hNe : p ≠ p_u := fun hEq => hNotOwner (by rw [hEq])
      exact checkRootWatermark_none_of_isolatedPriv cfg M hSc hIsoSc hVis hNe
    | some _ => rfl
  | agent a =>
    cases chain? with
    | none => rfl
    | some C =>
      dsimp only
      rw [evalChain_none_of_allSlicesRevoked cfg M (.agent a) C hSc hIsoSc.2.2.2.1]

theorem liveAuthOnScope_nonOwner_isolated (cfg : Config) (M : MatState)
    {p_u : PrincipalId} {v_u : NodeId} {σ : ScopeId} {sst : ScopeLocalState}
    (hSc : M.scopeState σ = some sst)
    (hIsoSc : ScopeIsolatedFor p_u v_u sst)
    {α : ActorId} {chain? : Option (List DelegationId)}
    (hNotOwner : α ≠ .root p_u)
    {p0 : PrincipalId} {cEff : CapMask}
    (hLA : liveAuthOnScope cfg M α chain? σ = some (p0, cEff)) :
    cEff.writeScopes = [] ∧
    cEff.managePolicyScopes = [] ∧
    cEff.delegateScopes = [] ∧
    cEff.triageNodes = [] ∧
    cEff.declassifyEdges = [] ∧
    cEff.extIOPrims = [] := by
  unfold liveAuthOnScope at hLA
  cases α with
  | root p =>
    cases chain? with
    | some _ => cases hLA
    | none =>
      injection hLA with hPair
      injection hPair with _ hC
      subst hC
      have hNe : p ≠ p_u := fun hEq => hNotOwner (by rw [hEq])
      exact rootAuthOnScope_nonOwner_isolated cfg M hSc hIsoSc hNe
  | agent a =>
    cases chain? with
    | none => cases hLA
    | some C =>
      dsimp only at hLA
      rw [evalChain_none_of_allSlicesRevoked cfg M (.agent a) C hSc hIsoSc.2.2.2.1] at hLA
      cases hLA

theorem verifyDirectPrinAuth_adv_none {s : State} {p_u : PrincipalId} {K_u : List KeyId}
    {pst_u : PrinLocalState}
    (hPst : s.mat.prinState s.cfg p_u = some pst_u)
    (hRules : ∀ r ∈ pst_u.authBinding, CredRuleInKeys s.cfg K_u r)
    {auth : PrinProof} {op : CoreOp}
    (hAdv : AdversarialPrinProof s p_u K_u p_u auth) :
    verifyDirectPrinAuth s.cfg s.mat p_u auth op = none := by
  unfold verifyDirectPrinAuth
  cases !(p_u ∈ s.mat.activePrincipals s.cfg)
  · simp only [Bool.false_eq_true, ↓reduceIte, hPst]
    cases auth with
    | activeSess tok =>
      dsimp only [AdversarialPrinProof] at hAdv
      rcases hAdv with hNe | hExp
      · exact False.elim (hNe rfl)
      · dsimp only
        cases hLook : mapLookup tok pst_u.sessions with
        | none => rfl
        | some expAt =>
          have hNotLt := hExp pst_u expAt hPst hLook
          simp [hNotLt]
    | bootSig pk sig =>
      dsimp only [AdversarialPrinProof] at hAdv
      rcases hAdv with hNe | hSig
      · exact False.elim (hNe rfl)
      · dsimp only
        by_cases hIn : CredRule.bootKey pk ∈ pst_u.authBinding
        · have hPkIn : pk.id ∈ K_u := hRules (.bootKey pk) hIn
          have hVerF : verifySig pk (.msgBoot p_u pst_u.prinNonce op) sig = false := by
            unfold verifySig
            rcases hSig with hNotK | hReplay
            · have hNeId : (pk.id == sig.signer.id) = false :=
                beq_eq_false_iff_ne.mpr (fun hEq => hNotK (hEq ▸ hPkIn))
              simp [hNeId]
            · cases hMsg : sig.msg <;> try (simp; done)
              rw [hMsg] at hReplay
              dsimp only at hReplay
              rcases hReplay with ⟨_, pst', hPst', hLt⟩
              rw [hPst] at hPst'; injection hPst' with hEqP; subst hEqP
              have hNeN : pst_u.prinNonce ≠ _ := Nat.ne_of_gt hLt
              simp [hNeN]
          simp [hVerF]
        · simp [hIn]
    | prinRecSig _ _ => rfl
    | scopeRecSig _ _ _ => rfl
  · rfl

theorem verifySponsorPrinAuth_adv_none {s : State} {p_u : PrincipalId} {K_u : List KeyId}
    {pst_u : PrinLocalState}
    (hPst : s.mat.prinState s.cfg p_u = some pst_u)
    (hRules : ∀ r ∈ pst_u.authBinding, CredRuleInKeys s.cfg K_u r)
    {auth : PrinProof} {vTarget : NodeId} {pNew : PrincipalId}
    (hAdv : AdversarialPrinProof s p_u K_u p_u auth) :
    verifySponsorPrinAuth s.cfg s.mat p_u auth vTarget pNew = none := by
  unfold verifySponsorPrinAuth
  cases !(p_u ∈ s.mat.activePrincipals s.cfg)
  · simp only [Bool.false_eq_true, ↓reduceIte, hPst]
    cases auth with
    | activeSess tok =>
      dsimp only [AdversarialPrinProof] at hAdv
      rcases hAdv with hNe | hExp
      · exact False.elim (hNe rfl)
      · dsimp only
        cases hLook : mapLookup tok pst_u.sessions with
        | none => rfl
        | some expAt =>
          have hNotLt := hExp pst_u expAt hPst hLook
          simp [hNotLt]
    | bootSig pk sig =>
      dsimp only [AdversarialPrinProof] at hAdv
      rcases hAdv with hNe | hSig
      · exact False.elim (hNe rfl)
      · dsimp only
        by_cases hIn : CredRule.bootKey pk ∈ pst_u.authBinding
        · have hPkIn : pk.id ∈ K_u := hRules (.bootKey pk) hIn
          have hVerF : verifySig pk (.msgEnrollSponsor p_u pst_u.prinNonce vTarget pNew) sig = false := by
            unfold verifySig
            rcases hSig with hNotK | hReplay
            · have hNeId : (pk.id == sig.signer.id) = false :=
                beq_eq_false_iff_ne.mpr (fun hEq => hNotK (hEq ▸ hPkIn))
              simp [hNeId]
            · cases hMsg : sig.msg <;> try (simp; done)
              rw [hMsg] at hReplay
              dsimp only at hReplay
              rcases hReplay with ⟨_, pst', hPst', hLt⟩
              rw [hPst] at hPst'; injection hPst' with hEqP; subst hEqP
              have hNeN : pst_u.prinNonce ≠ _ := Nat.ne_of_gt hLt
              simp [hNeN]
          simp [hVerF]
        · simp [hIn]
    | prinRecSig _ _ => rfl
    | scopeRecSig _ _ _ => rfl
  · rfl

theorem findScopeBoundaryReq_lookup_of_WellKeyed {cfg : Config} {M : MatState}
    {reqId : ReqId} {ℓDst : LogId} {σDst : ScopeId} {sreq : ScopeBoundaryReq}
    (hP : MatPlacementWF cfg M) (hWK : WellKeyedMat M)
    (hFind : M.findScopeBoundaryReq reqId = some (ℓDst, σDst, sreq)) :
    ∃ sstDst, M.scopeState σDst = some sstDst ∧ (reqId, sreq) ∈ sstDst.boundaryReqs := by
  have hMem : ∃ stDst, (ℓDst, stDst) ∈ M.streams ∧
      ∃ sstDst, (σDst, sstDst) ∈ stDst.scopes ∧
        (reqId, sreq) ∈ sstDst.boundaryReqs := by
    unfold MatState.findScopeBoundaryReq at hFind
    generalize M.streams = ms at hFind
    induction ms with
    | nil => simp [MatState.findScopeBoundaryReq.go] at hFind
    | cons hd tl ih =>
      rcases hd with ⟨ℓ, st⟩
      unfold MatState.findScopeBoundaryReq.go at hFind
      split at hFind
      · rename_i σF rF hFS
        injection hFind with hT
        injection hT with hL hR
        injection hR with hS hReq
        subst ℓ σF rF
        refine ⟨st, List.Mem.head tl, ?_⟩
        clear ih
        generalize st.scopes = scs at hFS
        induction scs with
        | nil => simp [List.findSome?] at hFS
        | cons sHd sTl ihS =>
          rcases sHd with ⟨σ0, sst0⟩
          simp only [List.findSome?] at hFS
          cases hLookR : mapLookup reqId sst0.boundaryReqs with
          | none =>
            simp only [hLookR] at hFS
            obtain ⟨sstD, hMS, hMR⟩ := ihS hFS
            exact ⟨sstD, List.Mem.tail _ hMS, hMR⟩
          | some r0 =>
            simp only [hLookR] at hFS
            cases hH0 : (ℓDst == sst0.homeLog)
            · simp only [hH0, Bool.false_eq_true, ↓reduceIte] at hFS
              obtain ⟨sstD, hMS, hMR⟩ := ihS hFS
              exact ⟨sstD, List.Mem.tail _ hMS, hMR⟩
            · simp only [hH0, ↓reduceIte, Option.some.injEq, Prod.mk.injEq] at hFS
              rcases hFS with ⟨rfl, rfl⟩
              exact ⟨sst0, List.Mem.head sTl, mapLookup_some_mem hLookR⟩
      · obtain ⟨stD, hM, rest⟩ := ih hFind
        exact ⟨stD, List.Mem.tail _ hM, rest⟩
  obtain ⟨stDst, hMemSt, sstDst, hMemSc, hMemReq⟩ := hMem
  have hLookSt := (SortedStreams_mem_iff_lookup hP.sorted).mp hMemSt
  have hLookSc := mapLookup_of_noDup_mem (hWK.2 (ℓDst, stDst) hMemSt) hMemSc
  exact ⟨sstDst, scopeState_eq_of_placement hP hLookSt hLookSc, hMemReq⟩

/-! ### 3.2 State-Independent Safe Adversarial Event Invariant & `localAt` Folding -/

def SafeAdversarialEvent (cfg : Config) (p_u : PrincipalId) (v_u : NodeId)
    (K_u : List KeyId) (nst_u : NodeLocalState) (ev : CommittedEvent) : Prop :=
  let uScopes := [nst_u.privScope, nst_u.expScope, nst_u.inbScope]
  match ev with
  | .evClockTick _ _ => True
  | .evBndEnroll _ pNew => pNew ≠ p_u
  | .evBndSetEnrollPolicy _ _ => True
  | .evAuthReq _ ch => PendingAuthSafeFor cfg p_u K_u ch
  | .evAuthObsVerified _ _ => False
  | .evAuthObsFailed _ _ => True
  | .evAuthConsumed _ _ => True
  | .evInitPrincipal _ p _ _ => p ≠ p_u
  | .evIncPrinNonce _ p => p ≠ p_u
  | .evUpdateAuthBinding _ p _ => p ≠ p_u
  | .evRecoverPrincipal _ p _ _ => p ≠ p_u
  | .evSessionMinted _ p _ _ => p ≠ p_u
  | .evRegisterAgent _ _ _ => True
  | .evIncAgentNonce _ _ => True
  | .evAddAgentFuel _ _ _ => True
  | .evSpendAgentFuel _ _ _ => True
  | .evLinkCoreCreated _ _ _ => True
  | .evLinkTriggerInc _ _ _ => True
  | .evLinkGlobalRevoked _ _ _ => True
  | .evInitNode _ v _ => v ≠ v_u
  | .evIncRecoveryEpoch _ v => v ≠ v_u
  | .evRotateAnchors _ v _ => v ≠ v_u
  | .evInitScope _ σ sstInit => σ ∉ uScopes ∧ sstInit.invFrames = []
  | .evRecoverScope _ σ _ _ => σ ∉ uScopes
  | .evDataWrite _ σ _ _ => σ ∉ uScopes
  | .evStoreArtifact _ σ _ _ => σ ∉ uScopes
  | .evSetOverlay _ σ _ _ _ => σ ∉ uScopes
  | .evUnoverride _ σ _ => σ ∉ uScopes
  | .evPublishChannel _ σ _ _ => σ ∉ uScopes
  | .evSetDeps _ σ _ => σ ∉ uScopes
  | .evManagePolicy _ σ _ => σ ∉ uScopes
  | .evScopeLinkSlice _ σ _ _ => σ ∉ uScopes
  | .evScopeLinkRevoke _ _ _ => True
  | .evInboundSubmitted _ _ _ _ _ => True
  | .evInboundClarified _ _ _ _ _ _ => True
  | .evInboundTriaged _ _ _ _ _ => True
  | .evProposePromo _ _ _ _ => True
  | .evRecordPromoCheck _ σ _ _ => σ ∉ uScopes
  | .evApprovePromo _ σ _ _ => σ ∉ uScopes
  | .evCommitPromo _ σ _ _ _ _ => σ ∉ uScopes
  | .evSubscribeWatch _ _ _ => True
  | .evUnsubscribeWatch _ _ _ => True
  | .evWatchEmitted _ _ _ => True
  | .evWatchConsumed _ _ _ => True
  | .evOpenFrame _ _ ctx => ctx.caller ≠ .root p_u
  | .evFrameStep _ _ _ _ _ => True
  | .evCloseFrame _ _ _ => True
  | .evScopeBoundaryReq _ σ _ => σ ∉ uScopes
  | .evScopeBoundaryObs _ σ _ _ => σ ∉ uScopes

/-- Stream-local (`localAt`) representation of `IsolatedPrivateNode` + invariance against
    reference snapshots `(pst_u0, nst_u, sPriv0, sExp0, sInb0)`. -/
def LocalIsolatedInv (cfg : Config) (p_u : PrincipalId) (v_u : NodeId) (K_u : List KeyId)
    (pst_u0 : PrinLocalState) (nst_u : NodeLocalState)
    (sPriv0 sExp0 sInb0 : ScopeLocalState) (M : MatState) : Prop :=
  WellKeyedMat M ∧
  p_u ∈ M.activePrincipals cfg ∧
  (∀ pCh ∈ (M.bnd cfg).pendingAuth, PendingAuthSafeFor cfg p_u K_u pCh.2) ∧
  (∃ pst_u, M.prinState cfg p_u = some pst_u ∧
    pst_u.authBinding = pst_u0.authBinding ∧
    pst_u.prinRecKey = pst_u0.prinRecKey ∧
    pst_u.prinNonce = pst_u0.prinNonce ∧
    pst_u.sessions = pst_u0.sessions) ∧
  (mapLookup nst_u.homeLog M.streams ≠ none ∧
    mapLookup v_u (localAt cfg M nst_u.homeLog).nodes = some nst_u) ∧
  (∀ σ sst0, (σ, sst0) ∈ [(nst_u.privScope, sPriv0), (nst_u.expScope, sExp0), (nst_u.inbScope, sInb0)] →
    mapLookup sst0.homeLog M.streams ≠ none ∧
    ∃ sst, mapLookup σ (localAt cfg M sst0.homeLog).scopes = some sst ∧
      scopeProtectedProj sst = scopeProtectedProj sst0 ∧
      ScopeIsolatedFor p_u v_u sst) ∧
  (∀ pSt ∈ M.streams, ∀ pSc ∈ pSt.2.scopes, ∀ pFr ∈ pSc.2.invFrames,
    pFr.2.caller ≠ .root p_u)

theorem mapLookup_streamMapSet_ne_none {ℓ ℓ0 : LogId} {st0 : StreamState}
    {ms : List (LogId × StreamState)} (h : mapLookup ℓ ms ≠ none) :
    mapLookup ℓ (streamMapSet ℓ0 st0 ms) ≠ none := by
  by_cases hEq : ℓ = ℓ0
  · subst hEq; simp
  · rw [mapLookup_streamMapSet_ne hEq]; exact h

theorem bumpScopeEpoch_preserves_prot_and_iso (p_u : PrincipalId) (v_u : NodeId)
    (sst : ScopeLocalState) :
    scopeProtectedProj (bumpScopeEpoch sst) = scopeProtectedProj sst ∧
    (ScopeIsolatedFor p_u v_u sst → ScopeIsolatedFor p_u v_u (bumpScopeEpoch sst)) ∧
    (bumpScopeEpoch sst).invFrames = sst.invFrames := by
  unfold bumpScopeEpoch scopeProtectedProj ScopeIsolatedFor
  cases sst.role <;> exact ⟨rfl, fun h => h, rfl⟩

theorem applyPolicyPatch_invFrames (sst : ScopeLocalState) (patch : PolicyPatch) :
    (applyPolicyPatch sst patch).invFrames = sst.invFrames := by
  unfold applyPolicyPatch
  rw [(bumpScopeEpoch_preserves_prot_and_iso ⟨0⟩ ⟨0⟩ _).2.2]
  cases patch with
  | setVis nv _ => dsimp only; cases nv.norm.extraReaders <;> rfl
  | revokeAclGrant g => dsimp only; cases mapLookup g sst.aclGrants <;> rfl
  | _ => rfl

theorem mapSet_scopes_preserves_frames {p_u : PrincipalId} {σT : ScopeId}
    {sst' : ScopeLocalState} {scs : List (ScopeId × ScopeLocalState)}
    (hFrames : ∀ qSc ∈ scs, ∀ qFr ∈ qSc.2.invFrames, qFr.2.caller ≠ .root p_u)
    (hNew : ∀ qFr ∈ sst'.invFrames, qFr.2.caller ≠ .root p_u) :
    ∀ qSc ∈ mapSet σT sst' scs, ∀ qFr ∈ qSc.2.invFrames, qFr.2.caller ≠ .root p_u := by
  intro qSc hqSc qFr hqFr
  cases mem_mapSet_cases hqSc with
  | inl hEq => subst hEq; exact hNew qFr hqFr
  | inr hOld => exact hFrames qSc hOld.1 qFr hqFr

theorem lookup_scope_frames {p_u : PrincipalId} {σT : ScopeId} {sst : ScopeLocalState}
    {scs : List (ScopeId × ScopeLocalState)}
    (hFrames : ∀ qSc ∈ scs, ∀ qFr ∈ qSc.2.invFrames, qFr.2.caller ≠ .root p_u)
    (hLook : mapLookup σT scs = some sst) :
    ∀ qFr ∈ sst.invFrames, qFr.2.caller ≠ .root p_u :=
  hFrames (σT, sst) (mapLookup_some_mem hLook)

theorem applyLocal_preserves_invFrames (cfg : Config) (p_u : PrincipalId) (v_u : NodeId)
    (K_u : List KeyId) (nst_u : NodeLocalState) (ℓ : LogId) (st : StreamState)
    (ev : CommittedEvent)
    (hSafe : SafeAdversarialEvent cfg p_u v_u K_u nst_u ev)
    (hCur : ∀ qSc ∈ st.scopes, ∀ qFr ∈ qSc.2.invFrames, qFr.2.caller ≠ .root p_u) :
    ∀ qSc ∈ (applyLocal cfg ℓ st ev).scopes, ∀ qFr ∈ qSc.2.invFrames, qFr.2.caller ≠ .root p_u := by
  unfold applyLocal
  cases (eventStream ev != ℓ)
  · simp only [Bool.false_eq_true, ↓reduceIte]
    have hB : ∀ sstX : ScopeLocalState, (bumpScopeEpoch sstX).invFrames = sstX.invFrames :=
      fun sstX => (bumpScopeEpoch_preserves_prot_and_iso p_u v_u sstX).2.2
    cases ev <;> dsimp only
    case evInitScope _ σT sstInit =>
      apply mapSet_scopes_preserves_frames hCur
      rw [hSafe.2]; intro _ h; cases h
    case evManagePolicy _ σT patch =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only
        apply mapSet_scopes_preserves_frames hCur
        rw [applyPolicyPatch_invFrames]
        exact lookup_scope_frames hCur hL
    case evOpenFrame _ σT ctx =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only
        apply mapSet_scopes_preserves_frames hCur
        intro qFr hqFr
        cases mem_mapSet_cases hqFr with
        | inl hEq => subst hEq; exact hSafe
        | inr hOld => exact lookup_scope_frames hCur hL qFr hOld.1
    case evFrameStep _ σT iid rb tb =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only
        cases hI : mapLookup iid sst.invFrames with
        | none => exact hCur
        | some ctx =>
          dsimp only
          apply mapSet_scopes_preserves_frames hCur
          intro qFr hqFr
          cases mem_mapSet_cases hqFr with
          | inl hEq =>
            subst hEq
            exact lookup_scope_frames hCur hL (iid, ctx) (mapLookup_some_mem hI)
          | inr hOld => exact lookup_scope_frames hCur hL qFr hOld.1
    case evCloseFrame _ σT iid =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only
        apply mapSet_scopes_preserves_frames hCur
        intro qFr hqFr
        exact lookup_scope_frames hCur hL qFr (mem_mapErase_sub iid hqFr).1
    case evRecoverScope _ σT _ rv =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only
        apply mapSet_scopes_preserves_frames hCur
        rw [hB]
        cases rv <;> (simp only [Bool.false_eq_true, ↓reduceIte]; exact lookup_scope_frames hCur hL)
    case evDataWrite _ σT _ _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; rw [hB]; dsimp only; exact lookup_scope_frames hCur hL
    case evStoreArtifact _ σT _ _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; rw [hB]; dsimp only; exact lookup_scope_frames hCur hL
    case evSetOverlay _ σT _ _ _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; rw [hB]; dsimp only; exact lookup_scope_frames hCur hL
    case evUnoverride _ σT _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; rw [hB]; dsimp only; exact lookup_scope_frames hCur hL
    case evPublishChannel _ σT _ _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; rw [hB]; dsimp only; exact lookup_scope_frames hCur hL
    case evSetDeps _ σT _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; rw [hB]; dsimp only; exact lookup_scope_frames hCur hL
    case evScopeLinkSlice _ σT _ _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; dsimp only; exact lookup_scope_frames hCur hL
    case evScopeLinkRevoke _ σT _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; dsimp only; exact lookup_scope_frames hCur hL
    case evInboundSubmitted _ σT _ _ _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; rw [hB]; dsimp only; exact lookup_scope_frames hCur hL
    case evInboundClarified _ σT qs rid _ _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only
        cases mapLookup (qs, rid) sst.inbox with
        | none => exact hCur
        | some _ => dsimp only; apply mapSet_scopes_preserves_frames hCur; rw [hB]; dsimp only; exact lookup_scope_frames hCur hL
    case evInboundTriaged _ σT qs rid _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only
        cases mapLookup (qs, rid) sst.inbox with
        | none => exact hCur
        | some _ => dsimp only; apply mapSet_scopes_preserves_frames hCur; rw [hB]; dsimp only; exact lookup_scope_frames hCur hL
    case evProposePromo _ σT _ _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; dsimp only; exact lookup_scope_frames hCur hL
    case evRecordPromoCheck _ σT pid _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only
        cases mapLookup pid sst.proposals with
        | none => exact hCur
        | some _ => dsimp only; apply mapSet_scopes_preserves_frames hCur; dsimp only; exact lookup_scope_frames hCur hL
    case evApprovePromo _ σT pid _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only
        cases mapLookup pid sst.proposals with
        | none => exact hCur
        | some _ => dsimp only; apply mapSet_scopes_preserves_frames hCur; dsimp only; exact lookup_scope_frames hCur hL
    case evCommitPromo _ σT _ _ _ _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; rw [hB]; dsimp only; exact lookup_scope_frames hCur hL
    case evSubscribeWatch _ σT _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; dsimp only; exact lookup_scope_frames hCur hL
    case evUnsubscribeWatch _ σT _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; dsimp only; exact lookup_scope_frames hCur hL
    case evWatchEmitted _ σT _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; dsimp only; exact lookup_scope_frames hCur hL
    case evWatchConsumed _ σT _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; dsimp only; exact lookup_scope_frames hCur hL
    case evScopeBoundaryReq _ σT _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only; apply mapSet_scopes_preserves_frames hCur; dsimp only; exact lookup_scope_frames hCur hL
    case evScopeBoundaryObs _ σT rid _ =>
      cases hL : mapLookup σT st.scopes with
      | none => exact hCur
      | some sst =>
        dsimp only
        cases mapLookup rid sst.boundaryReqs with
        | none => exact hCur
        | some _ => dsimp only; apply mapSet_scopes_preserves_frames hCur; rw [hB]; dsimp only; exact lookup_scope_frames hCur hL
    all_goals
      repeat (first | exact hCur | split)
  · simp only [↓reduceIte]; exact hCur

theorem applyGlobal_preserves_LocalIsolatedInv (cfg : Config) (p_u : PrincipalId)
    (v_u : NodeId) (K_u : List KeyId) (pst_u0 : PrinLocalState) (nst_u : NodeLocalState)
    (sPriv0 sExp0 sInb0 : ScopeLocalState) (M : MatState) (ev : CommittedEvent)
    (hInv : LocalIsolatedInv cfg p_u v_u K_u pst_u0 nst_u sPriv0 sExp0 sInb0 M)
    (hSafe : SafeAdversarialEvent cfg p_u v_u K_u nst_u ev) :
    LocalIsolatedInv cfg p_u v_u K_u pst_u0 nst_u sPriv0 sExp0 sInb0
      (applyGlobal cfg M (eventStream ev, ev)) := by
  rcases hInv with ⟨hWK, hActP, hPend, hPrin, hNode, hScopes, hFrames⟩
  have hWK' := applyGlobal_preserves_WellKeyedMat cfg M (eventStream ev, ev) hWK
  refine ⟨hWK', ?_, ?_, ?_, ?_, ?_, ?_⟩
  · -- (1) `p_u ∈ activePrincipals`
    unfold MatState.activePrincipals MatState.bnd applyGlobal
    dsimp only
    by_cases hB : bndLog = eventStream ev
    · rw [← hB, localAt_streamMapSet_self]
      unfold applyLocal
      cases (eventStream ev != bndLog)
      · simp only [Bool.false_eq_true, ↓reduceIte]
        cases ev <;> dsimp only <;> try exact hActP
        case evBndEnroll _ pNew =>
          exact (mem_setInsert pNew p_u _).mpr (Or.inr hActP)
        all_goals
          repeat (first | exact hActP | split)
      · simp only [↓reduceIte]; exact hActP
    · rw [localAt_streamMapSet_ne cfg M.streams hB]; exact hActP
  · -- (2) `pendingAuth` safety
    unfold MatState.bnd applyGlobal
    dsimp only
    by_cases hB : bndLog = eventStream ev
    · rw [← hB, localAt_streamMapSet_self]
      unfold applyLocal
      cases (eventStream ev != bndLog)
      · simp only [Bool.false_eq_true, ↓reduceIte]
        cases ev <;> dsimp only
        case evClockTick _ _ =>
          intro pCh hpCh
          exact hPend pCh (List.mem_filter.mp hpCh).1
        case evAuthReq _ ch =>
          intro pCh hpCh
          cases mem_mapSet_cases hpCh with
          | inl hEq => subst hEq; exact hSafe
          | inr hOld => exact hPend pCh (List.mem_filter.mp hOld.1).1
        case evAuthObsVerified _ _ => exact False.elim hSafe
        case evAuthObsFailed _ reqId =>
          intro pCh hpCh
          exact hPend pCh (mem_mapErase_sub reqId hpCh).1
        case evAuthConsumed _ reqId =>
          cases hLook : mapLookup reqId (localAt cfg M bndLog).bnd.pendingAuth with
          | none => exact hPend
          | some ch =>
            dsimp only
            intro pCh hpCh
            cases mem_mapSet_cases hpCh with
            | inl hEq =>
              subst hEq
              dsimp only [PendingAuthSafeFor]
              intro hTgt
              have hOrig := hPend (reqId, ch) (mapLookup_some_mem hLook) hTgt
              rcases hOrig with hInK | ⟨_, hVerF⟩
              · exact Or.inl hInK
              · exact Or.inr ⟨(by intro h; cases h), hVerF⟩
            | inr hOld => exact hPend pCh hOld.1
        all_goals
          repeat (first | exact hPend | split)
      · simp only [↓reduceIte]; exact hPend
    · rw [localAt_streamMapSet_ne cfg M.streams hB]; exact hPend
  · -- (3) `prinState p_u` invariance
    rcases hPrin with ⟨pst_u, hLookU, hAB, hRK, hNN, hSS⟩
    unfold MatState.prinState applyGlobal
    dsimp only
    by_cases hPL : prinLog p_u = eventStream ev
    · rw [← hPL, localAt_streamMapSet_self]
      unfold applyLocal
      cases (eventStream ev != prinLog p_u)
      · simp only [Bool.false_eq_true, ↓reduceIte]
        have hLookCur : mapLookup p_u (localAt cfg M (prinLog p_u)).prins = some pst_u := hLookU
        cases ev <;> dsimp only
        case evInitPrincipal _ p _ _ =>
          rw [mapLookup_set_ne (Ne.symm hSafe)]
          exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
        case evIncPrinNonce _ p =>
          cases mapLookup p (localAt cfg M (prinLog p_u)).prins with
          | none => exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
          | some _ =>
            dsimp only; rw [mapLookup_set_ne (Ne.symm hSafe)]
            exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
        case evUpdateAuthBinding _ p _ =>
          cases mapLookup p (localAt cfg M (prinLog p_u)).prins with
          | none => exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
          | some _ =>
            dsimp only; rw [mapLookup_set_ne (Ne.symm hSafe)]
            exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
        case evRecoverPrincipal _ p _ _ =>
          cases mapLookup p (localAt cfg M (prinLog p_u)).prins with
          | none => exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
          | some _ =>
            dsimp only; rw [mapLookup_set_ne (Ne.symm hSafe)]
            exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
        case evSessionMinted _ p _ _ =>
          cases mapLookup p (localAt cfg M (prinLog p_u)).prins with
          | none => exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
          | some _ =>
            dsimp only; rw [mapLookup_set_ne (Ne.symm hSafe)]
            exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
        case evLinkCoreCreated _ del _ =>
          cases del with
          | agent a =>
            dsimp only
            cases mapLookup a (localAt cfg M (prinLog p_u)).agents <;>
            exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
          | root p =>
            dsimp only
            by_cases hEq : p_u = p
            · subst p; rw [hLookCur]; dsimp only; rw [mapLookup_set_self]
              exact ⟨_, rfl, hAB, hRK, hNN, hSS⟩
            · cases mapLookup p (localAt cfg M (prinLog p_u)).prins with
              | none => exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
              | some _ =>
                dsimp only; rw [mapLookup_set_ne hEq]
                exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
        case evLinkTriggerInc _ del lid =>
          cases del with
          | agent a =>
            dsimp only
            cases mapLookup a (localAt cfg M (prinLog p_u)).agents with
            | none => exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
            | some ast =>
              dsimp only
              cases mapLookup lid ast.heldLinks <;>
              exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
          | root p =>
            dsimp only
            by_cases hEq : p_u = p
            · subst p; rw [hLookCur]; dsimp only
              cases mapLookup lid pst_u.heldLinks with
              | none => exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
              | some _ =>
                dsimp only; rw [mapLookup_set_self]
                exact ⟨_, rfl, hAB, hRK, hNN, hSS⟩
            · cases mapLookup p (localAt cfg M (prinLog p_u)).prins with
              | none => exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
              | some pstP =>
                dsimp only
                cases mapLookup lid pstP.heldLinks with
                | none => exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
                | some _ =>
                  dsimp only; rw [mapLookup_set_ne hEq]
                  exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
        case evLinkGlobalRevoked _ del lid =>
          cases del with
          | agent a =>
            dsimp only
            cases mapLookup a (localAt cfg M (prinLog p_u)).agents with
            | none => exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
            | some ast =>
              dsimp only
              cases mapLookup lid ast.heldLinks <;>
              exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
          | root p =>
            dsimp only
            by_cases hEq : p_u = p
            · subst p; rw [hLookCur]; dsimp only
              cases mapLookup lid pst_u.heldLinks with
              | none => exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
              | some _ =>
                dsimp only; rw [mapLookup_set_self]
                exact ⟨_, rfl, hAB, hRK, hNN, hSS⟩
            · cases mapLookup p (localAt cfg M (prinLog p_u)).prins with
              | none => exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
              | some pstP =>
                dsimp only
                cases mapLookup lid pstP.heldLinks with
                | none => exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
                | some _ =>
                  dsimp only; rw [mapLookup_set_ne hEq]
                  exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩
        all_goals
          repeat (first | exact ⟨pst_u, hLookCur, hAB, hRK, hNN, hSS⟩ | split)
      · simp only [↓reduceIte]; exact ⟨pst_u, hLookU, hAB, hRK, hNN, hSS⟩
    · rw [localAt_streamMapSet_ne cfg M.streams hPL]
      exact ⟨pst_u, hLookU, hAB, hRK, hNN, hSS⟩
  · -- (4) `v_u` node state invariance
    rcases hNode with ⟨hNLSome, hNLook⟩
    unfold applyGlobal; dsimp only
    refine ⟨mapLookup_streamMapSet_ne_none hNLSome, ?_⟩
    by_cases hNL : nst_u.homeLog = eventStream ev
    · rw [← hNL, localAt_streamMapSet_self]
      unfold applyLocal
      cases (eventStream ev != nst_u.homeLog)
      · simp only [Bool.false_eq_true, ↓reduceIte]
        cases ev <;> dsimp only
        case evInitNode _ v _ =>
          rw [mapLookup_set_ne (Ne.symm hSafe)]; exact hNLook
        case evIncRecoveryEpoch _ v =>
          cases mapLookup v (localAt cfg M nst_u.homeLog).nodes with
          | none => exact hNLook
          | some _ => dsimp only; rw [mapLookup_set_ne (Ne.symm hSafe)]; exact hNLook
        case evRotateAnchors _ v _ =>
          cases mapLookup v (localAt cfg M nst_u.homeLog).nodes with
          | none => exact hNLook
          | some _ => dsimp only; rw [mapLookup_set_ne (Ne.symm hSafe)]; exact hNLook
        all_goals
          repeat (first | exact hNLook | split)
      · simp only [↓reduceIte]; exact hNLook
    · rw [localAt_streamMapSet_ne cfg M.streams hNL]; exact hNLook
  · -- (5) `Σ(v_u)` protected fields & `ScopeIsolatedFor` invariance
    intro σ sst0 hMemU
    have hMemSig : σ ∈ [nst_u.privScope, nst_u.expScope, nst_u.inbScope] := by
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hMemU ⊢
      rcases hMemU with h1 | h2 | h3
      · injection h1 with hS _; exact Or.inl hS
      · injection h2 with hS _; exact Or.inr (Or.inl hS)
      · injection h3 with hS _; exact Or.inr (Or.inr hS)
    obtain ⟨hSLSome, sst, hSLook, hProt, hIsoSc⟩ := hScopes σ sst0 hMemU
    unfold applyGlobal; dsimp only
    refine ⟨mapLookup_streamMapSet_ne_none hSLSome, ?_⟩
    by_cases hSL : sst0.homeLog = eventStream ev
    · rw [← hSL, localAt_streamMapSet_self]
      unfold applyLocal
      cases (eventStream ev != sst0.homeLog)
      · simp only [Bool.false_eq_true, ↓reduceIte]
        have hNotEq : ∀ σT : ScopeId, σT ∉ [nst_u.privScope, nst_u.expScope, nst_u.inbScope] → σ ≠ σT :=
          fun _ hNot hEq => hNot (hEq ▸ hMemSig)
        cases ev <;> dsimp only
        case evAuthObsVerified _ _ => exact False.elim hSafe
        case evInitScope _ σT _ =>
          rw [mapLookup_set_ne (hNotEq σT hSafe.1)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evRecoverScope _ σT _ _ =>
          cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
          | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
          | some _ => dsimp only; rw [mapLookup_set_ne (hNotEq σT hSafe)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evDataWrite _ σT _ _ =>
          cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
          | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
          | some _ => dsimp only; rw [mapLookup_set_ne (hNotEq σT hSafe)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evStoreArtifact _ σT _ _ =>
          cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
          | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
          | some _ => dsimp only; rw [mapLookup_set_ne (hNotEq σT hSafe)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evSetOverlay _ σT _ _ _ =>
          cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
          | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
          | some _ => dsimp only; rw [mapLookup_set_ne (hNotEq σT hSafe)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evUnoverride _ σT _ =>
          cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
          | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
          | some _ => dsimp only; rw [mapLookup_set_ne (hNotEq σT hSafe)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evPublishChannel _ σT _ _ =>
          cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
          | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
          | some _ => dsimp only; rw [mapLookup_set_ne (hNotEq σT hSafe)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evSetDeps _ σT _ =>
          cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
          | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
          | some _ => dsimp only; rw [mapLookup_set_ne (hNotEq σT hSafe)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evManagePolicy _ σT _ =>
          cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
          | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
          | some _ => dsimp only; rw [mapLookup_set_ne (hNotEq σT hSafe)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evScopeLinkSlice _ σT _ _ =>
          cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
          | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
          | some _ => dsimp only; rw [mapLookup_set_ne (hNotEq σT hSafe)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evRecordPromoCheck _ σT pid _ =>
          cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
          | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
          | some sstT =>
            dsimp only
            cases mapLookup pid sstT.proposals with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some _ => dsimp only; rw [mapLookup_set_ne (hNotEq σT hSafe)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evApprovePromo _ σT pid _ =>
          cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
          | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
          | some sstT =>
            dsimp only
            cases mapLookup pid sstT.proposals with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some _ => dsimp only; rw [mapLookup_set_ne (hNotEq σT hSafe)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evCommitPromo _ σT _ _ _ _ =>
          cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
          | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
          | some _ => dsimp only; rw [mapLookup_set_ne (hNotEq σT hSafe)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evScopeBoundaryReq _ σT _ =>
          cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
          | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
          | some _ => dsimp only; rw [mapLookup_set_ne (hNotEq σT hSafe)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evScopeBoundaryObs _ σT reqId _ =>
          cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
          | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
          | some sstT =>
            dsimp only
            cases mapLookup reqId sstT.boundaryReqs with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some _ => dsimp only; rw [mapLookup_set_ne (hNotEq σT hSafe)]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evScopeLinkRevoke _ σT lid =>
          by_cases hEq : σ = σT
          · subst σT; rw [hSLook]; dsimp only; rw [mapLookup_set_self]
            refine ⟨_, rfl, hProt, hIsoSc.1, hIsoSc.2.1, hIsoSc.2.2.1, ?_, hIsoSc.2.2.2.2⟩
            cases mapLookup lid sst.linkSlices with
            | none =>
              intro l' sl' hIn
              cases mem_mapSet_cases hIn with
              | inl hE => injection hE with _ hSl; subst hSl; rfl
              | inr hO => exact hIsoSc.2.2.2.1 l' sl' hO.1
            | some sl =>
              intro l' sl' hIn
              cases mem_mapSet_cases hIn with
              | inl hE => injection hE with _ hSl; subst hSl; rfl
              | inr hO => exact hIsoSc.2.2.2.1 l' sl' hO.1
          · cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some _ => dsimp only; rw [mapLookup_set_ne hEq]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evInboundSubmitted _ σT qs rid rec0 =>
          by_cases hEq : σ = σT
          · subst σT; rw [hSLook]; dsimp only; rw [mapLookup_set_self]
            have hB := bumpScopeEpoch_preserves_prot_and_iso p_u v_u
              { sst with inbox := mapSet (qs, rid) rec0 sst.inbox }
            exact ⟨_, rfl, hB.1.trans hProt, hB.2.1 hIsoSc⟩
          · cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some _ => dsimp only; rw [mapLookup_set_ne hEq]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evInboundClarified _ σT qs rid newRP newPL =>
          by_cases hEq : σ = σT
          · subst σT; rw [hSLook]; dsimp only
            cases mapLookup (qs, rid) sst.inbox with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some rec0 =>
              dsimp only; rw [mapLookup_set_self]
              have hB := bumpScopeEpoch_preserves_prot_and_iso p_u v_u
                { sst with inbox := mapSet (qs, rid) { rec0 with reqPrims := dedup newRP, payload := newPL } sst.inbox }
              exact ⟨_, rfl, hB.1.trans hProt, hB.2.1 hIsoSc⟩
          · cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some sstT =>
              dsimp only
              cases mapLookup (qs, rid) sstT.inbox with
              | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
              | some _ => dsimp only; rw [mapLookup_set_ne hEq]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evInboundTriaged _ σT qs rid ent =>
          by_cases hEq : σ = σT
          · subst σT; rw [hSLook]; dsimp only
            cases mapLookup (qs, rid) sst.inbox with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some rec0 =>
              dsimp only; rw [mapLookup_set_self]
              let rec0' : InboundRecord :=
                { rec0 with isOpen := if ent.closedAsk then false else rec0.isOpen,
                            replies := rec0.replies ++ [ent] }
              have hB := bumpScopeEpoch_preserves_prot_and_iso p_u v_u
                { sst with inbox := mapSet (qs, rid) rec0' sst.inbox }
              exact ⟨_, rfl, hB.1.trans hProt, hB.2.1 hIsoSc⟩
          · cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some sstT =>
              dsimp only
              cases mapLookup (qs, rid) sstT.inbox with
              | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
              | some _ => dsimp only; rw [mapLookup_set_ne hEq]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evProposePromo _ σT _ _ =>
          by_cases hEq : σ = σT
          · subst σT; rw [hSLook]; dsimp only; rw [mapLookup_set_self]
            exact ⟨_, rfl, hProt, hIsoSc⟩
          · cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some _ => dsimp only; rw [mapLookup_set_ne hEq]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evSubscribeWatch _ σT _ =>
          by_cases hEq : σ = σT
          · subst σT; rw [hSLook]; dsimp only; rw [mapLookup_set_self]
            exact ⟨_, rfl, hProt, hIsoSc⟩
          · cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some _ => dsimp only; rw [mapLookup_set_ne hEq]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evUnsubscribeWatch _ σT _ =>
          by_cases hEq : σ = σT
          · subst σT; rw [hSLook]; dsimp only; rw [mapLookup_set_self]
            exact ⟨_, rfl, hProt, hIsoSc⟩
          · cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some _ => dsimp only; rw [mapLookup_set_ne hEq]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evWatchEmitted _ σT _ =>
          by_cases hEq : σ = σT
          · subst σT; rw [hSLook]; dsimp only; rw [mapLookup_set_self]
            exact ⟨_, rfl, hProt, hIsoSc⟩
          · cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some _ => dsimp only; rw [mapLookup_set_ne hEq]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evWatchConsumed _ σT _ =>
          by_cases hEq : σ = σT
          · subst σT; rw [hSLook]; dsimp only; rw [mapLookup_set_self]
            exact ⟨_, rfl, hProt, hIsoSc⟩
          · cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some _ => dsimp only; rw [mapLookup_set_ne hEq]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evOpenFrame _ σT _ =>
          by_cases hEq : σ = σT
          · subst σT; rw [hSLook]; dsimp only; rw [mapLookup_set_self]
            exact ⟨_, rfl, hProt, hIsoSc⟩
          · cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some _ => dsimp only; rw [mapLookup_set_ne hEq]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evFrameStep _ σT iid _ _ =>
          by_cases hEq : σ = σT
          · subst σT; rw [hSLook]; dsimp only
            cases mapLookup iid sst.invFrames with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some _ => dsimp only; rw [mapLookup_set_self]; exact ⟨_, rfl, hProt, hIsoSc⟩
          · cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some sstT =>
              dsimp only
              cases mapLookup iid sstT.invFrames with
              | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
              | some _ => dsimp only; rw [mapLookup_set_ne hEq]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        case evCloseFrame _ σT _ =>
          by_cases hEq : σ = σT
          · subst σT; rw [hSLook]; dsimp only; rw [mapLookup_set_self]
            exact ⟨_, rfl, hProt, hIsoSc⟩
          · cases mapLookup σT (localAt cfg M sst0.homeLog).scopes with
            | none => exact ⟨sst, hSLook, hProt, hIsoSc⟩
            | some _ => dsimp only; rw [mapLookup_set_ne hEq]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
        all_goals
          repeat (first | exact ⟨sst, hSLook, hProt, hIsoSc⟩ | split)
      · simp only [↓reduceIte]; exact ⟨sst, hSLook, hProt, hIsoSc⟩
    · rw [localAt_streamMapSet_ne cfg M.streams hSL]
      exact ⟨sst, hSLook, hProt, hIsoSc⟩
  · -- (6) All open frames in all streams maintain `caller ≠ .root p_u`
    intro pSt hpSt pSc hpSc pFr hpFr
    unfold applyGlobal streamMapSet at hpSt
    cases mem_streamSortedInsert hpSt with
    | inr hOldSt =>
      exact hFrames pSt (mem_mapErase_sub (eventStream ev) hOldSt).1 pSc hpSc pFr hpFr
    | inl hNewSt =>
      subst hNewSt
      dsimp only at hpSc
      have hCurFrames : ∀ qSc ∈ (localAt cfg M (eventStream ev)).scopes, ∀ qFr ∈ qSc.2.invFrames,
          qFr.2.caller ≠ .root p_u := by
        unfold localAt
        cases hL0 : mapLookup (eventStream ev) M.streams with
        | some st0 => exact hFrames (eventStream ev, st0) (mapLookup_some_mem hL0)
        | none =>
          intro qSc hqSc qFr hqFr
          exfalso
          unfold initLocal at hqSc
          dsimp only at hqSc
          have hInitEmpty : ∀ hl ow rl iv ivp ad deps,
              (mkInitialScopeState hl ow rl iv ivp ad deps).invFrames = [] := by
            intro hl ow rl iv ivp ad deps; unfold mkInitialScopeState; split <;> rfl
          cases h1 : (cfg.v0PrivLog == eventStream ev) <;>
          cases h2 : (cfg.v0ExpLog == eventStream ev) <;>
          cases h3 : (cfg.v0InbLog == eventStream ev) <;>
          simp only [h1, h2, h3, Bool.false_eq_true, ↓reduceIte] at hqSc
          all_goals
            repeat
              rcases mem_mapSet_cases hqSc with hEq | ⟨hqSc, _⟩
              · subst hEq; rw [hInitEmpty] at hqFr; cases hqFr
            cases hqSc
      exact applyLocal_preserves_invFrames cfg p_u v_u K_u nst_u (eventStream ev)
        (localAt cfg M (eventStream ev)) ev hSafe hCurFrames pSc hpSc pFr hpFr

theorem foldSafeAdversarialEvents_preserves (cfg : Config) (p_u : PrincipalId)
    (v_u : NodeId) (K_u : List KeyId) (pst_u0 : PrinLocalState) (nst_u : NodeLocalState)
    (sPriv0 sExp0 sInb0 : ScopeLocalState) (M : MatState) (evs : List CommittedEvent)
    (hInv : LocalIsolatedInv cfg p_u v_u K_u pst_u0 nst_u sPriv0 sExp0 sInb0 M)
    (hAll : ∀ ev ∈ evs, SafeAdversarialEvent cfg p_u v_u K_u nst_u ev) :
    LocalIsolatedInv cfg p_u v_u K_u pst_u0 nst_u sPriv0 sExp0 sInb0
      ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M) := by
  induction evs generalizing M with
  | nil => exact hInv
  | cons ev rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    exact ih (applyGlobal cfg M (eventStream ev, ev))
      (applyGlobal_preserves_LocalIsolatedInv cfg p_u v_u K_u pst_u0 nst_u sPriv0 sExp0 sInb0
        M ev hInv (hAll ev (List.Mem.head rest)))
      (fun e he => hAll e (List.Mem.tail _ he))

theorem applyGlobal_evAuthObsVerified_preserves_LocalIsolatedInv
    (cfg : Config) (p_u : PrincipalId) (v_u : NodeId) (K_u : List KeyId)
    (pst_u0 : PrinLocalState) (nst_u : NodeLocalState)
    (sPriv0 sExp0 sInb0 : ScopeLocalState) (M : MatState) (reqId : ReqId)
    (hInv : LocalIsolatedInv cfg p_u v_u K_u pst_u0 nst_u sPriv0 sExp0 sInb0 M)
    (hPkOk : ∀ ch, mapLookup reqId (M.bnd cfg).pendingAuth = some ch →
      ch.targetPrin = p_u → ch.pkEph.id ∈ K_u) :
    LocalIsolatedInv cfg p_u v_u K_u pst_u0 nst_u sPriv0 sExp0 sInb0
      (applyGlobal cfg M (bndLog, .evAuthObsVerified bndLog reqId)) := by
  rcases hInv with ⟨hWK, hActP, hPend, hPrin, hNode, hScopes, hFrames⟩
  have hWK' := applyGlobal_preserves_WellKeyedMat cfg M (bndLog, .evAuthObsVerified bndLog reqId) hWK
  refine ⟨hWK', ?_, ?_, ?_, ?_, ?_, ?_⟩
  · unfold MatState.activePrincipals MatState.bnd applyGlobal
    dsimp only; rw [localAt_streamMapSet_self]
    unfold applyLocal; simp only [eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
    cases mapLookup reqId (localAt cfg M bndLog).bnd.pendingAuth <;> exact hActP
  · unfold MatState.bnd applyGlobal
    dsimp only; rw [localAt_streamMapSet_self]
    unfold applyLocal; simp only [eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
    cases hLook : mapLookup reqId (localAt cfg M bndLog).bnd.pendingAuth with
    | none => exact hPend
    | some ch =>
      dsimp only
      intro pCh hpCh
      cases mem_mapSet_cases hpCh with
      | inl hEq =>
        subst hEq
        intro hTgt
        exact Or.inl (hPkOk ch hLook hTgt)
      | inr hOld => exact hPend pCh hOld.1
  · rcases hPrin with ⟨pst_u, hLookU, hAB, hRK, hNN, hSS⟩
    unfold MatState.prinState applyGlobal; dsimp only
    by_cases hPL : prinLog p_u = bndLog
    · unfold MatState.prinState at hLookU
      rw [hPL, localAt_streamMapSet_self]
      rw [hPL] at hLookU
      unfold applyLocal; simp only [eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
      cases mapLookup reqId (localAt cfg M bndLog).bnd.pendingAuth <;>
      exact ⟨pst_u, hLookU, hAB, hRK, hNN, hSS⟩
    · rw [localAt_streamMapSet_ne cfg M.streams hPL]
      exact ⟨pst_u, hLookU, hAB, hRK, hNN, hSS⟩
  · rcases hNode with ⟨hNLSome, hNLook⟩
    unfold applyGlobal; dsimp only
    refine ⟨mapLookup_streamMapSet_ne_none hNLSome, ?_⟩
    by_cases hNL : nst_u.homeLog = bndLog
    · rw [hNL, localAt_streamMapSet_self]
      rw [hNL] at hNLook
      unfold applyLocal; simp only [eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
      cases mapLookup reqId (localAt cfg M bndLog).bnd.pendingAuth <;> exact hNLook
    · rw [localAt_streamMapSet_ne cfg M.streams hNL]; exact hNLook
  · intro σ sst0 hMemU
    obtain ⟨hSLSome, sst, hSLook, hProt, hIsoSc⟩ := hScopes σ sst0 hMemU
    unfold applyGlobal; dsimp only
    refine ⟨mapLookup_streamMapSet_ne_none hSLSome, ?_⟩
    by_cases hSL : sst0.homeLog = bndLog
    · rw [hSL, localAt_streamMapSet_self]
      rw [hSL] at hSLook
      unfold applyLocal; simp only [eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
      cases mapLookup reqId (localAt cfg M bndLog).bnd.pendingAuth <;>
      exact ⟨sst, hSLook, hProt, hIsoSc⟩
    · rw [localAt_streamMapSet_ne cfg M.streams hSL]
      exact ⟨sst, hSLook, hProt, hIsoSc⟩
  · intro pSt hpSt pSc hpSc pFr hpFr
    unfold applyGlobal streamMapSet at hpSt
    cases mem_streamSortedInsert hpSt with
    | inr hOld => exact hFrames pSt (mem_mapErase_sub bndLog hOld).1 pSc hpSc pFr hpFr
    | inl hNew =>
      subst hNew; dsimp only at hpSc
      have hCurF : ∀ qSc ∈ (localAt cfg M bndLog).scopes, ∀ qFr ∈ qSc.2.invFrames,
          qFr.2.caller ≠ .root p_u := by
        unfold localAt
        cases hL0 : mapLookup bndLog M.streams with
        | some st0 => exact hFrames (bndLog, st0) (mapLookup_some_mem hL0)
        | none =>
          intro qSc hqSc qFr hqFr; exfalso
          unfold initLocal at hqSc; dsimp only at hqSc
          have hIE : ∀ hl ow rl iv ivp ad deps,
              (mkInitialScopeState hl ow rl iv ivp ad deps).invFrames = [] := by
            intro hl ow rl iv ivp ad deps; unfold mkInitialScopeState; split <;> rfl
          cases h1 : (cfg.v0PrivLog == bndLog) <;>
          cases h2 : (cfg.v0ExpLog == bndLog) <;>
          cases h3 : (cfg.v0InbLog == bndLog) <;>
          simp only [h1, h2, h3, Bool.false_eq_true, ↓reduceIte] at hqSc
          all_goals
            repeat
              rcases mem_mapSet_cases hqSc with hEq | ⟨hqSc, _⟩
              · subst hEq; rw [hIE] at hqFr; cases hqFr
            cases hqSc
      unfold applyLocal at hpSc
      simp only [eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte] at hpSc
      cases hLookP : mapLookup reqId (localAt cfg M bndLog).bnd.pendingAuth with
      | none => simp only [hLookP] at hpSc; exact hCurF pSc hpSc pFr hpFr
      | some _ => simp only [hLookP] at hpSc; exact hCurF pSc hpSc pFr hpFr

/-! ### 3.3 `execCoreOp`, `execArtifactMicroOp`, and 1-Step `step_preserves_IsolatedPrivateNode` -/

theorem emitWatchEventsForWrite_safeAdversarial (cfg : Config) (M : MatState)
    (p_u : PrincipalId) (v_u : NodeId) (K_u : List KeyId) (nst_u : NodeLocalState)
    (σSrc : ScopeId) (kSrc : SymbolKey) (eWrite : Nat) (origin : HopOrigin) :
    ∀ e ∈ emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin,
      SafeAdversarialEvent cfg p_u v_u K_u nst_u e := by
  unfold emitWatchEventsForWrite
  cases M.scopeState σSrc with
  | none => intro _ h; cases h
  | some sstSrc =>
    dsimp only
    let stepFn := fun (accSeq : List CommittedEvent × Nat) (pair : SubId × WatchSub) =>
      let (a, sOff) := accSeq
      let (_, sub) := pair
      let cascWatch : Nat :=
        match M.nodeState sub.watchNode with
        | none => 0
        | some nstW =>
          match M.scopeState nstW.inbScope with
          | some sstW => sstW.cascadeSteps
          | none => 0
      let hParent : Nat :=
        match origin with
        | .directOrDelegated => cascWatch
        | .boundaryObs oh => oh
        | .reactive hRem => hRem - 1
        | .artifactOp hBud => if hBud ≥ 1 then hBud - 1 else 0
      let hOut := Nat.min cascWatch hParent
      let readOk : Bool :=
        match checkScopeRead cfg M (.agent sub.agent) (some sub.watchChain) σSrc with
        | some eMin => decide (eWrite ≥ eMin)
        | none => false
      if decide (hOut ≥ 1) && readOk then
        let wid : WatchId := ⟨σSrc, eWrite, sub.subId, sOff⟩
        let wev : WatchEvent :=
          { evId := wid, srcScope := σSrc, writeEpoch := eWrite,
            agent := sub.agent, watchChain := sub.watchChain, hopsRem := hOut, consumed := false }
        (a ++ [CommittedEvent.evWatchEmitted sstSrc.homeLog σSrc wev], sOff + 1)
      else (a, sOff)
    suffices ∀ (subs : List (SubId × WatchSub)) (acc : List CommittedEvent) (seq : Nat),
        (∀ e ∈ acc, SafeAdversarialEvent cfg p_u v_u K_u nst_u e) →
        ∀ ev ∈ (subs.foldl stepFn (acc, seq)).1, SafeAdversarialEvent cfg p_u v_u K_u nst_u ev by
      exact this _ [] sstSrc.nextWatchSeq (fun _ h => by cases h)
    intro subs
    induction subs with
    | nil => intro acc _ hAcc; exact hAcc
    | cons hd tl ih =>
      rcases hd with ⟨sid, sub⟩
      intro acc seq hAcc
      rw [List.foldl_cons]
      dsimp only [stepFn]
      by_cases hCond : (decide (Nat.min
        (match M.nodeState sub.watchNode with
         | none => 0
         | some nstW => match M.scopeState nstW.inbScope with | some sstW => sstW.cascadeSteps | none => 0)
        (match origin with
         | .directOrDelegated =>
           match M.nodeState sub.watchNode with
           | none => 0
           | some nstW => match M.scopeState nstW.inbScope with | some sstW => sstW.cascadeSteps | none => 0
         | .boundaryObs oh => oh
         | .reactive hRem => hRem - 1
         | .artifactOp hBud => if hBud ≥ 1 then hBud - 1 else 0) ≥ 1) &&
        (match checkScopeRead cfg M (.agent sub.agent) (some sub.watchChain) σSrc with
         | some eMin => decide (eWrite ≥ eMin) | none => false)) = true
      · simp only [hCond, ↓reduceIte]
        apply ih
        intro e he
        cases List.mem_append.mp he with
        | inl hOld => exact hAcc e hOld
        | inr hSingle => simp only [List.mem_singleton] at hSingle; subst hSingle; trivial
      · have hCondF := Bool.eq_false_iff.mpr hCond
        simp only [hCondF, Bool.false_eq_true, ↓reduceIte]
        exact ih acc seq hAcc

theorem foldCreateDelegationSlices_safeAdversarial (cfg : Config) (M : MatState)
    (p_u : PrincipalId) (v_u : NodeId) (K_u : List KeyId) (nst_u : NodeLocalState)
    {caller : ActorId} {capAtScope : ScopeId → Option CapMask}
    {reactiveTaint? : Option ScopeId} {linkId : DelegationId}
    {entries : List (ScopeId × (CapMask × GrantHistoryMode))}
    {sliceEvs : List CommittedEvent} {domScopes : List ScopeId}
    (hNoDel : ∀ σ ∈ [nst_u.privScope, nst_u.expScope, nst_u.inbScope],
      ∀ cEff, capAtScope σ = some cEff → σ ∉ cEff.delegateScopes)
    (h : foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId entries =
      some (sliceEvs, domScopes)) :
    ∀ e ∈ sliceEvs, SafeAdversarialEvent cfg p_u v_u K_u nst_u e := by
  induction entries generalizing sliceEvs domScopes with
  | nil =>
    simp [foldCreateDelegationSlices] at h
    rcases h with ⟨rfl, _⟩; intro _ he; cases he
  | cons hd tl ih =>
    rcases hd with ⟨σ, reqMask, hMode⟩
    unfold foldCreateDelegationSlices at h
    rw [List.foldr_cons] at h
    have hFoldEq : List.foldr (stepCreateDelegationSlice cfg M caller capAtScope reactiveTaint? linkId)
        (some ([], [])) tl =
        foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId tl := rfl
    rw [hFoldEq] at h
    unfold stepCreateDelegationSlice at h; dsimp only at h
    cases hRec : foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId tl with
    | none => rw [hRec] at h; simp at h
    | some pRec =>
      rcases pRec with ⟨evAcc, scAcc⟩
      cases hSc : M.scopeState σ with
      | none => rw [hRec, hSc] at h; simp at h
      | some sst =>
        cases hCC : capAtScope σ with
        | none => rw [hRec, hSc, hCC] at h; simp at h
        | some cCaller =>
          rw [hRec, hSc, hCC] at h; dsimp only at h
          obtain ⟨hCond, h⟩ := ite_some_none_eq_some h
          simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
          injection h with hP; injection hP with hEvs _; subst hEvs
          intro e he
          cases List.mem_cons.mp he with
          | inl hH =>
            subst hH
            dsimp only [SafeAdversarialEvent]
            intro hInU
            exact hNoDel σ hInU cCaller hCC hCond.1.1.1
          | inr hT => exact ih hRec e hT

theorem execCoreOp_emits_SafeAdversarialEvents {s : State}
    {p_u : PrincipalId} {v_u : NodeId} {K_u : List KeyId}
    {nst_u : NodeLocalState} {sPriv_u sExp_u sInb_u : ScopeLocalState}
    (hP : MatPlacementWF s.cfg s.mat)
    (hActV : v_u ∈ s.mat.activeNodes)
    (_hNodeU : s.mat.nodeState v_u = some nst_u)
    (hScPriv : s.mat.scopeState nst_u.privScope = some sPriv_u)
    (hScExp : s.mat.scopeState nst_u.expScope = some sExp_u)
    (hScInb : s.mat.scopeState nst_u.inbScope = some sInb_u)
    (hIsoPriv : ScopeIsolatedFor p_u v_u sPriv_u)
    (hIsoExp : ScopeIsolatedFor p_u v_u sExp_u)
    (hIsoInb : ScopeIsolatedFor p_u v_u sInb_u)
    {caller : ActorId} {rootPrin : PrincipalId} {chain? : Option (List DelegationId)}
    {capAtScope : ScopeId → Option CapMask} {isDirectHuman : Bool}
    {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {op : CoreOp}
    {evs : List CommittedEvent} {extra : Nat}
    (hCaller : caller ≠ .root p_u ∨ scopeRecNode?.isSome = true)
    (hDirectRoot : isDirectHuman = true → scopeRecNode? = none → rootPrin ≠ p_u)
    (hRecNode : ∀ v, scopeRecNode? = some v → v ≠ v_u)
    (hNoCap : ∀ σ ∈ [nst_u.privScope, nst_u.expScope, nst_u.inbScope],
      ∀ cEff, capAtScope σ = some cEff →
        σ ∉ cEff.writeScopes ∧ σ ∉ cEff.managePolicyScopes ∧
        σ ∉ cEff.delegateScopes ∧ v_u ∉ cEff.triageNodes)
    (hEx : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman
      scopeRecNode? reactiveTaint? hopOrigin op = some (evs, extra)) :
    ∀ ev ∈ evs, SafeAdversarialEvent s.cfg p_u v_u K_u nst_u ev := by
  let uScopes := [nst_u.privScope, nst_u.expScope, nst_u.inbScope]
  have hScopeActive : ∀ σ ∈ uScopes, σ ∈ s.mat.activeScopes := by
    intro σ hMem
    simp only [uScopes, List.mem_cons, List.not_mem_nil, or_false] at hMem
    rcases hMem with rfl | rfl | rfl
    · obtain ⟨st, hL, hS⟩ := (scopeState_iff_placement hP _ _).mp hScPriv
      exact (activeScopes_iff_lookup hP _).mpr ⟨_, st, _, hL, hS⟩
    · obtain ⟨st, hL, hS⟩ := (scopeState_iff_placement hP _ _).mp hScExp
      exact (activeScopes_iff_lookup hP _).mpr ⟨_, st, _, hL, hS⟩
    · obtain ⟨st, hL, hS⟩ := (scopeState_iff_placement hP _ _).mp hScInb
      exact (activeScopes_iff_lookup hP _).mpr ⟨_, st, _, hL, hS⟩
  have hScopeOwner : ∀ σ ∈ uScopes, ∀ sst, s.mat.scopeState σ = some sst →
      sst.owner = v_u ∧ sst.admins = [p_u] := by
    intro σ hMem sst hSc
    simp only [uScopes, List.mem_cons, List.not_mem_nil, or_false] at hMem
    rcases hMem with rfl | rfl | rfl
    · rw [hScPriv] at hSc; injection hSc with hE; subst hE; exact ⟨hIsoPriv.1, hIsoPriv.2.1⟩
    · rw [hScExp] at hSc; injection hSc with hE; subst hE; exact ⟨hIsoExp.1, hIsoExp.2.1⟩
    · rw [hScInb] at hSc; injection hSc with hE; subst hE; exact ⟨hIsoInb.1, hIsoInb.2.1⟩
  have hNotWrite : ∀ σ cEff, capAtScope σ = some cEff → σ ∈ cEff.writeScopes → σ ∉ uScopes :=
    fun σ cEff hC hW hIn => (hNoCap σ hIn cEff hC).1 hW
  have hNotPol : ∀ σ cEff, capAtScope σ = some cEff → σ ∈ cEff.managePolicyScopes → σ ∉ uScopes :=
    fun σ cEff hC hM hIn => (hNoCap σ hIn cEff hC).2.1 hM
  cases op with
  | opUpdateAuthBinding newRules =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨hCond, hEx⟩ := ite_some_none_eq_some hEx
    simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hCond
    injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
    intro ev he; simp only [List.mem_singleton] at he; subst he
    exact hDirectRoot hCond.1.1 hCond.1.2
  | opRecoverPrincipal _ _ =>
    unfold execCoreOp at hEx; cases hEx
  | opRegisterAgent _ _ =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
    injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
    intro ev he; simp only [List.mem_singleton] at he; subst he; trivial
  | opAllocateFuel _ _ =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
    injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
    intro ev he; simp only [List.mem_singleton] at he; subst he; trivial
  | opSplitFuelToSubAgent _ _ =>
    unfold execCoreOp at hEx; dsimp only at hEx
    cases caller with
    | root _ => cases hEx
    | agent _ =>
      dsimp only at hEx
      obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
      injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
      intro ev he; simp only [List.mem_singleton] at he; subst he; trivial
  | opCreateNode vNew nLog pSc pLog eSc eLog iSc iLog anchors possSigs =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    obtain ⟨hNotActV, hEx⟩ := ite_none_eq_some hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    obtain ⟨hNotActSc, hEx⟩ := ite_none_eq_some hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hNotActV
    simp only [List.any_cons, List.any_nil, Bool.or_false, Bool.or_eq_false_iff,
      decide_eq_false_iff_not] at hNotActSc
    injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
    have hInitInv : ∀ hl ow rl iv ivp ad deps,
        (mkInitialScopeState hl ow rl iv ivp ad deps).invFrames = [] := by
      intro hl ow rl iv ivp ad deps; unfold mkInitialScopeState; split <;> rfl
    intro ev he
    simp only [List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl
    · exact fun hEq => hNotActV.1 (hEq ▸ hActV)
    · exact ⟨fun hIn => hNotActSc.1 (hScopeActive pSc hIn), hInitInv _ _ _ _ _ _ _⟩
    · exact ⟨fun hIn => hNotActSc.2.1 (hScopeActive eSc hIn), hInitInv _ _ _ _ _ _ _⟩
    · exact ⟨fun hIn => hNotActSc.2.2 (hScopeActive iSc hIn), hInitInv _ _ _ _ _ _ _⟩
  | opRotateRecoveryAnchors v newAnc poss =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨hRecEq, hEx⟩ := ite_none_eq_some hEx
    simp only [Bool.or_eq_false_iff, bne_eq_false_iff_eq] at hRecEq
    have hVNeU : v ≠ v_u := hRecNode v hRecEq.1
    cases hNV : s.mat.nodeState v with
    | none => simp [hNV] at hEx
    | some nst =>
      simp only [hNV] at hEx
      cases hCV : capAtScope nst.expScope with
      | none => simp [hCV] at hEx
      | some cEff =>
        simp only [hCV] at hEx
        obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
        obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
        injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
        intro ev he; simp only [List.mem_singleton] at he; subst he
        exact hVNeU
  | opRecoverNode v newAdm rv =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨hRecEq, hEx⟩ := ite_none_eq_some hEx
    simp only [Bool.or_eq_false_iff, bne_eq_false_iff_eq] at hRecEq
    have hVNeU : v ≠ v_u := hRecNode v hRecEq.1
    cases hNV : s.mat.nodeState v with
    | none => simp [hNV] at hEx
    | some nst =>
      simp only [hNV] at hEx
      obtain ⟨stV, hLV, hLookNV⟩ := (nodeState_iff_placement hP v nst).mp hNV
      obtain ⟨_, _, ⟨stPV, sPV, hLPV, hSPV, hOwP, _⟩,
                   ⟨stEV, sEV, hLEV, hSEV, hOwE, _⟩,
                   ⟨stIV, sIV, hLIV, hSIV, hOwI, _⟩⟩ := hP.nodeHome _ _ _ _ hLV hLookNV
      have hScPV := scopeState_eq_of_placement hP hLPV hSPV
      have hScEV := scopeState_eq_of_placement hP hLEV hSEV
      have hScIV := scopeState_eq_of_placement hP hLIV hSIV
      rw [hScPV, hScEV, hScIV] at hEx; dsimp only at hEx
      injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
      intro ev he
      simp only [List.mem_cons, List.not_mem_nil, or_false] at he
      rcases he with rfl | rfl | rfl
      · exact fun hIn => hVNeU (hOwP.symm.trans (hScopeOwner _ hIn sPV hScPV).1)
      · exact fun hIn => hVNeU (hOwE.symm.trans (hScopeOwner _ hIn sEV hScEV).1)
      · exact fun hIn => hVNeU (hOwI.symm.trans (hScopeOwner _ hIn sIV hScIV).1)
  | opWriteData σ k val =>
    unfold execCoreOp at hEx; dsimp only at hEx
    cases hSc : s.mat.scopeState σ <;> cases hC : capAtScope σ <;>
    simp only [hSc, hC] at hEx <;> try cases hEx
    rename_i sst cEff
    obtain ⟨hCond, hEx⟩ := ite_some_none_eq_some hEx
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
    injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
    intro ev he
    cases List.mem_cons.mp he with
    | inl hH => subst hH; exact hNotWrite σ cEff hC hCond.1
    | inr hT => exact emitWatchEventsForWrite_safeAdversarial _ _ _ _ _ _ _ _ _ _ ev hT
  | opStoreArtifact σ art =>
    unfold execCoreOp at hEx; dsimp only at hEx
    cases hSc : s.mat.scopeState σ <;> cases hC : capAtScope σ <;>
    simp only [hSc, hC] at hEx <;> try cases hEx
    rename_i sst cEff
    obtain ⟨hCond, hEx⟩ := ite_some_none_eq_some hEx
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
    injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
    intro ev he; simp only [List.mem_singleton] at he; subst he
    exact hNotWrite σ cEff hC hCond.1.1
  | opSetOverlay σ k cell =>
    unfold execCoreOp at hEx; dsimp only at hEx
    cases hSc : s.mat.scopeState σ <;> cases hC : capAtScope σ <;>
    simp only [hSc, hC] at hEx <;> try cases hEx
    rename_i sst cEff
    obtain ⟨hCond, hEx⟩ := ite_none_eq_some hEx
    simp only [Bool.or_eq_false_iff, Bool.not_eq_false', decide_eq_true_eq] at hCond
    cases cell with
    | localValue d =>
      dsimp only at hEx
      cases hLA : lookupReadableArtifact s.cfg s.mat caller chain? d with
      | none => simp [hLA] at hEx
      | some art =>
        simp only [hLA] at hEx
        injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
        intro ev he
        cases List.mem_cons.mp he with
        | inl hH => subst hH; exact hNotWrite σ cEff hC hCond.1.2
        | inr hT => exact emitWatchEventsForWrite_safeAdversarial _ _ _ _ _ _ _ _ _ _ ev hT
    | _ =>
      dsimp only at hEx
      injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
      intro ev he
      cases List.mem_cons.mp he with
      | inl hH => subst hH; exact hNotWrite σ cEff hC hCond.1.2
      | inr hT => exact emitWatchEventsForWrite_safeAdversarial _ _ _ _ _ _ _ _ _ _ ev hT
  | opUnoverride σ k =>
    unfold execCoreOp at hEx; dsimp only at hEx
    cases hSc : s.mat.scopeState σ <;> cases hC : capAtScope σ <;>
    simp only [hSc, hC] at hEx <;> try cases hEx
    rename_i sst cEff
    obtain ⟨hCond, hEx⟩ := ite_some_none_eq_some hEx
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
    injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
    intro ev he
    cases List.mem_cons.mp he with
    | inl hH => subst hH; exact hNotWrite σ cEff hC hCond.1.2
    | inr hT => exact emitWatchEventsForWrite_safeAdversarial _ _ _ _ _ _ _ _ _ _ ev hT
  | opPublishChannel v ch cur =>
    unfold execCoreOp at hEx; dsimp only at hEx
    cases hNV : s.mat.nodeState v with
    | none => simp [hNV] at hEx
    | some nst =>
      simp only [hNV] at hEx
      cases hSc : s.mat.scopeState nst.expScope <;> cases hC : capAtScope nst.expScope <;>
      simp only [hSc, hC] at hEx <;> try cases hEx
      rename_i sstExp cEff
      obtain ⟨hCond, hEx⟩ := ite_some_none_eq_some hEx
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
      injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
      intro ev he; simp only [List.mem_singleton] at he; subst he
      exact hNotPol nst.expScope cEff hC hCond.1.1.1
  | opSetDeps v newDeps =>
    unfold execCoreOp at hEx; dsimp only at hEx
    cases hNV : s.mat.nodeState v with
    | none => simp [hNV] at hEx
    | some nst =>
      simp only [hNV] at hEx
      cases hSc : s.mat.scopeState nst.expScope <;> cases hC : capAtScope nst.expScope <;>
      simp only [hSc, hC] at hEx <;> try cases hEx
      rename_i sstExp cEff
      obtain ⟨hCond, hEx⟩ := ite_none_eq_some hEx
      obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
      simp only [Bool.or_eq_false_iff, Bool.not_eq_false', decide_eq_true_eq] at hCond
      injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
      intro ev he; simp only [List.mem_singleton] at he; subst he
      exact hNotPol nst.expScope cEff hC hCond.1
  | opManagePolicy σ patch =>
    unfold execCoreOp at hEx; dsimp only at hEx
    cases hSc : s.mat.scopeState σ <;> cases hC : capAtScope σ <;>
    simp only [hSc, hC] at hEx <;> try cases hEx
    rename_i sst cEff
    obtain ⟨hCond, hEx⟩ := ite_none_eq_some hEx
    simp only [Bool.or_eq_false_iff, Bool.not_eq_false', decide_eq_true_eq] at hCond
    cases patch with
    | setEnrollPolicy pol =>
      dsimp only at hEx
      obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
      injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
      intro ev he
      simp only [List.mem_cons, List.not_mem_nil, or_false] at he
      rcases he with rfl | rfl
      · exact hNotPol σ cEff hC hCond.1
      · trivial
    | setCascadeSteps newCS =>
      dsimp only at hEx
      cases hNO : s.mat.nodeState sst.owner with
      | none => simp [hNO] at hEx
      | some nstO =>
        simp only [hNO] at hEx
        cases hSP : s.mat.scopeState nstO.privScope <;>
        cases hSE : s.mat.scopeState nstO.expScope <;>
        cases hSI : s.mat.scopeState nstO.inbScope <;>
        cases hCP : capAtScope nstO.privScope <;>
        cases hCE : capAtScope nstO.expScope <;>
        cases hCI : capAtScope nstO.inbScope <;>
        simp only [hSP, hSE, hSI, hCP, hCE, hCI] at hEx <;> try cases hEx
        rename_i sPrivO sExpO sInbO cPrivO cExpO cInbO
        obtain ⟨hAllCond, hEx⟩ := ite_some_none_eq_some hEx
        simp only [Bool.and_eq_true, decide_eq_true_eq] at hAllCond
        injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
        intro ev he
        simp only [List.mem_cons, List.not_mem_nil, or_false] at he
        rcases he with rfl | rfl | rfl
        · exact hNotPol nstO.privScope cPrivO hCP hAllCond.1.1.1.1.1
        · exact hNotPol nstO.expScope cExpO hCE hAllCond.1.1.1.1.2
        · exact hNotPol nstO.inbScope cInbO hCI hAllCond.1.1.1.2
    | _ =>
      dsimp only at hEx
      injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
      intro ev he; simp only [List.mem_singleton] at he; subst he
      exact hNotPol σ cEff hC hCond.1
  | opCreateDelegation spec =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hSl : foldCreateDelegationSlices s.cfg s.mat caller capAtScope reactiveTaint?
        spec.id spec.scopeCapMap with
    | none => rw [hSl] at hEx; cases hEx
    | some sp =>
      rcases sp with ⟨slEvs, domS⟩
      rw [hSl] at hEx; dsimp only at hEx
      injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
      intro ev he
      cases List.mem_cons.mp he with
      | inl hH => subst hH; trivial
      | inr hT =>
        exact foldCreateDelegationSlices_safeAdversarial s.cfg s.mat p_u v_u K_u nst_u
          (fun σ hIn c hC => (hNoCap σ hIn c hC).2.2.1) hSl ev hT
  | opRevokeDelegation σ? lid =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hLC : s.mat.findLinkCore lid with
    | none => simp [hLC] at hEx
    | some lc =>
      simp only [hLC] at hEx
      cases σ? with
      | some σ =>
        dsimp only at hEx
        cases hSc : s.mat.scopeState σ with
        | none => simp [hSc] at hEx
        | some _ =>
          simp only [hSc] at hEx
          obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
          injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_singleton] at he; subst he; trivial
      | none =>
        dsimp only at hEx
        obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
        injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
        intro ev he
        cases List.mem_cons.mp he with
        | inl hH => subst hH; trivial
        | inr hT =>
          obtain ⟨σ0, _, hFM⟩ := List.mem_filterMap.mp hT
          cases hS0 : s.mat.scopeState σ0 <;> rw [hS0] at hFM <;> simp at hFM
          subst hFM; trivial
  | opBeginInvoke invId σHost dArt hReq fAlloc argVals argTaints =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨hNoRec, hEx⟩ := ite_none_eq_some hEx
    simp only [Bool.or_eq_false_iff] at hNoRec
    have hCallerNe : caller ≠ .root p_u := by
      rcases hCaller with hNe | hSome
      · exact hNe
      · rw [hNoRec.1] at hSome; cases hSome
    cases hSc : s.mat.scopeState σHost <;>
    cases hC : capAtScope σHost <;>
    cases hArt : lookupReadableArtifact s.cfg s.mat caller chain? dArt <;>
    simp only [hSc, hC, hArt] at hEx <;> try cases hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
    intro ev he; simp only [List.mem_singleton] at he; subst he
    exact hCallerNe
  | opEndInvoke invId =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hOF : s.mat.findOpenFrame invId with
    | none => simp [hOF] at hEx
    | some t =>
      rcases t with ⟨_, _, _⟩; simp only [hOF] at hEx
      obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
      injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
      intro ev he; simp only [List.mem_singleton] at he; subst he; trivial
  | opRequestExternalIO reqId σDst prim params =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hSc : s.mat.scopeState σDst <;> cases hC : capAtScope σDst <;>
    simp only [hSc, hC] at hEx <;> try cases hEx
    rename_i sstDst cEff
    obtain ⟨hCond, hEx⟩ := ite_some_none_eq_some hEx
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
    injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
    intro ev he; simp only [List.mem_singleton] at he; subst he
    exact hNotWrite σDst cEff hC hCond.1.1.2
  | opSubmitInbound vTgt _ _ _ _ _ _ =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hEx
    | some nstT =>
      simp only [hNT] at hEx
      cases hSc : s.mat.scopeState nstT.inbScope with
      | none => simp [hSc] at hEx
      | some _ =>
        simp only [hSc] at hEx
        split at hEx <;> try cases hEx
        obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
        obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
        obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
        injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
        intro ev he; simp only [List.mem_singleton] at he; subst he; trivial
  | opForwardInbound vMid pQS origId vUp newId =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hNM : s.mat.nodeState vMid <;> cases hNU : s.mat.nodeState vUp <;>
    simp only [hNM, hNU] at hEx <;> try cases hEx
    rename_i nstMid nstUp
    cases h1 : s.mat.scopeState nstMid.inbScope <;>
    cases h2 : s.mat.scopeState nstMid.expScope <;>
    cases h3 : s.mat.scopeState nstUp.inbScope <;>
    cases h4 : capAtScope nstMid.inbScope <;>
    simp only [h1, h2, h3, h4] at hEx <;> try cases hEx
    split at hEx <;> try cases hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
    injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
    intro ev he; simp only [List.mem_singleton] at he; subst he; trivial
  | opClarifyInbound vTgt pQS reqId _ _ =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hEx
    | some nstT =>
      simp only [hNT] at hEx
      cases hSc : s.mat.scopeState nstT.inbScope with
      | none => simp [hSc] at hEx
      | some sstI =>
        simp only [hSc] at hEx
        cases hInb : mapLookup (pQS, reqId) sstI.inbox with
        | none => simp [hInb] at hEx
        | some _ =>
          simp only [hInb] at hEx
          obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
          injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_singleton] at he; subst he; trivial
  | opTriageInbound vTgt pQS reqId _ _ =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hEx
    | some nstT =>
      simp only [hNT] at hEx
      cases hSc : s.mat.scopeState nstT.inbScope <;> cases hC : capAtScope nstT.inbScope <;>
      simp only [hSc, hC] at hEx <;> try cases hEx
      rename_i sstI cEff
      obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
      cases hInb : mapLookup (pQS, reqId) sstI.inbox with
      | none => simp [hInb] at hEx
      | some _ =>
        simp only [hInb] at hEx
        obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
        obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
        injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
        intro ev he
        cases List.mem_cons.mp he with
        | inl hH => subst hH; trivial
        | inr hT => exact emitWatchEventsForWrite_safeAdversarial _ _ _ _ _ _ _ _ _ _ ev hT
  | opProposePromotion vTgt _ _ =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hEx
    | some nstT =>
      simp only [hNT] at hEx
      cases hSc : s.mat.scopeState nstT.expScope <;> cases hC : capAtScope nstT.inbScope <;>
      simp only [hSc, hC] at hEx <;> try cases hEx
      obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
      injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
      intro ev he; simp only [List.mem_singleton] at he; subst he; trivial
  | opRecordPromoCheck vTgt propId _ _ =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hEx
    | some nstT =>
      simp only [hNT] at hEx
      cases hSc : s.mat.scopeState nstT.expScope <;> cases hC : capAtScope nstT.expScope <;>
      simp only [hSc, hC] at hEx <;> try cases hEx
      rename_i sstE cExp
      cases hPr : mapLookup propId sstE.proposals with
      | none => simp [hPr] at hEx
      | some _ =>
        simp only [hPr] at hEx
        obtain ⟨hCond, hEx⟩ := ite_some_none_eq_some hEx
        simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
        injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
        intro ev he; simp only [List.mem_singleton] at he; subst he
        exact hNotPol nstT.expScope cExp hC hCond.1.1.1.2
  | opApprovePromotion vTgt propId _ =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨hDirNoRec, hEx⟩ := ite_none_eq_some hEx
    simp only [Bool.or_eq_false_iff, Bool.not_eq_false', Option.isSome_eq_false_iff,
      Option.isNone_iff_eq_none] at hDirNoRec
    have hRootNe : rootPrin ≠ p_u := hDirectRoot hDirNoRec.1 hDirNoRec.2
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hEx
    | some nstT =>
      simp only [hNT] at hEx
      cases hSc : s.mat.scopeState nstT.expScope with
      | none => simp [hSc] at hEx
      | some sstE =>
        simp only [hSc] at hEx
        cases hPr : mapLookup propId sstE.proposals with
        | none => simp [hPr] at hEx
        | some _ =>
          simp only [hPr] at hEx
          obtain ⟨hCond, hEx⟩ := ite_some_none_eq_some hEx
          simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
          injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_singleton] at he; subst he
          intro hInU
          have hAdmEq := (hScopeOwner nstT.expScope hInU sstE hSc).2
          have hInAdm := hCond.1.1.1.2
          rw [hAdmEq, List.mem_singleton] at hInAdm
          exact hRootNe hInAdm
  | opCommitPromotion vTgt propId payloads =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hEx
    | some nstT =>
      simp only [hNT] at hEx
      cases hSc : s.mat.scopeState nstT.expScope <;> cases hC : capAtScope nstT.expScope <;>
      simp only [hSc, hC] at hEx <;> try cases hEx
      rename_i sstE cExp
      cases hPr : mapLookup propId sstE.proposals with
      | none => simp [hPr] at hEx
      | some prop =>
        simp only [hPr] at hEx
        obtain ⟨hInPol, hEx⟩ := ite_none_eq_some hEx
        obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
        simp only [Bool.or_eq_false_iff, Bool.not_eq_false', decide_eq_true_eq] at hInPol
        cases hTC : transClosure s.cfg s.mat vTgt caller chain? prop.bundle payloads with
        | none => simp [hTC] at hEx
        | some pair =>
          rcases pair with ⟨_, _⟩; simp only [hTC] at hEx
          injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
          intro ev he
          cases List.mem_cons.mp he with
          | inl hH => subst hH; exact hNotPol nstT.expScope cExp hC hInPol.1.2
          | inr hT =>
            obtain ⟨kb, _, hW⟩ := List.mem_flatMap.mp hT
            exact emitWatchEventsForWrite_safeAdversarial _ _ _ _ _ _ _ _ _ _ ev hW
  | opSubscribeWatch _ _ vWatch _ σSrc _ =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hNW : s.mat.nodeState vWatch <;> cases hSc : s.mat.scopeState σSrc <;>
    simp only [hNW, hSc] at hEx <;> try cases hEx
    rename_i nstW sstSrc
    cases hCW : capAtScope nstW.privScope with
    | none => simp [hCW] at hEx
    | some _ =>
      simp only [hCW] at hEx
      obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
      injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
      intro ev he; simp only [List.mem_singleton] at he; subst he; trivial
  | opUnsubscribeWatch σSrc subId =>
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hSc : s.mat.scopeState σSrc <;> cases hC : capAtScope σSrc <;>
    simp only [hSc, hC] at hEx <;> try cases hEx
    rename_i sstSrc cSrc
    cases hSub : mapLookup subId sstSrc.watchSubs with
    | none => simp [hSub] at hEx
    | some _ =>
      simp only [hSub] at hEx
      obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
      injection hEx with hP0; injection hP0 with hEvs _; subst hEvs
      intro ev he; simp only [List.mem_singleton] at he; subst he; trivial

theorem execArtifactMicroOp_emits_SafeAdversarialEvents {s : State}
    {p_u : PrincipalId} {v_u : NodeId} {K_u : List KeyId}
    {nst_u : NodeLocalState} {sPriv_u sExp_u sInb_u : ScopeLocalState}
    (hP : MatPlacementWF s.cfg s.mat)
    (hActV : v_u ∈ s.mat.activeNodes)
    (hNodeU : s.mat.nodeState v_u = some nst_u)
    (hScPriv : s.mat.scopeState nst_u.privScope = some sPriv_u)
    (hScExp : s.mat.scopeState nst_u.expScope = some sExp_u)
    (hScInb : s.mat.scopeState nst_u.inbScope = some sInb_u)
    (hIsoPriv : ScopeIsolatedFor p_u v_u sPriv_u)
    (hIsoExp : ScopeIsolatedFor p_u v_u sExp_u)
    (hIsoInb : ScopeIsolatedFor p_u v_u sInb_u)
    {ℓHost : LogId} {σHost : ScopeId} {ctx : InvCtx}
    (hCallerNe : ctx.caller ≠ .root p_u)
    {mop : ArtifactMicroOp} {evs : List CommittedEvent}
    (hEx : execArtifactMicroOp s ℓHost σHost ctx mop = some evs) :
    ∀ ev ∈ evs, SafeAdversarialEvent s.cfg p_u v_u K_u nst_u ev := by
  have hNoLiveCap : ∀ σ ∈ [nst_u.privScope, nst_u.expScope, nst_u.inbScope],
      ∀ cEff, frameLiveCap s ctx σ = some cEff →
        σ ∉ cEff.writeScopes ∧ σ ∉ cEff.managePolicyScopes ∧
        σ ∉ cEff.delegateScopes ∧ v_u ∉ cEff.triageNodes := by
    intro σ hMem cEff hFC
    unfold frameLiveCap at hFC
    cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
    | none => rw [hLA] at hFC; cases hFC
    | some pair =>
      rcases pair with ⟨p0, cLive⟩
      rw [hLA] at hFC; injection hFC with hEq; subst hEq
      have hEmpty : cLive.writeScopes = [] ∧ cLive.managePolicyScopes = [] ∧
          cLive.delegateScopes = [] ∧ cLive.triageNodes = [] := by
        simp only [List.mem_cons, List.not_mem_nil, or_false] at hMem
        rcases hMem with rfl | rfl | rfl
        · have h0 := liveAuthOnScope_nonOwner_isolated s.cfg s.mat hScPriv hIsoPriv hCallerNe hLA
          exact ⟨h0.1, h0.2.1, h0.2.2.1, h0.2.2.2.1⟩
        · have h0 := liveAuthOnScope_nonOwner_isolated s.cfg s.mat hScExp hIsoExp hCallerNe hLA
          exact ⟨h0.1, h0.2.1, h0.2.2.1, h0.2.2.2.1⟩
        · have h0 := liveAuthOnScope_nonOwner_isolated s.cfg s.mat hScInb hIsoInb hCallerNe hLA
          exact ⟨h0.1, h0.2.1, h0.2.2.1, h0.2.2.2.1⟩
      refine ⟨(fun h => by have h2 := (mem_meet_writeScopes h).2; rw [hEmpty.1] at h2; cases h2),
              (fun h => by have h2 := (mem_meet_managePolicyScopes h).2; rw [hEmpty.2.1] at h2; cases h2),
              (fun h => by have h2 := (mem_meet_delegateScopes h).2; rw [hEmpty.2.2.1] at h2; cases h2),
              (fun h => by
                unfold CapMask.meet at h
                rw [mem_dedup, mem_setInter, hEmpty.2.2.2] at h
                cases h.2)⟩
  cases mop with
  | mopMutateAuthBinding _ _ => simp [execArtifactMicroOp] at hEx
  | mopRecoverNode _ _ _ => simp [execArtifactMicroOp] at hEx
  | mopForgeObservation _ _ _ => simp [execArtifactMicroOp] at hEx
  | mopRead σ k dstReg =>
    rw [execArtifactMicroOp_mopRead] at hEx
    cases h1 : frameLiveCap s ctx σ <;>
    cases h2 : checkScopeRead s.cfg s.mat ctx.caller ctx.chain? σ <;>
    cases h3 : s.mat.scopeState σ <;>
    simp only [h1, h2, h3] at hEx <;> try cases hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    injection hEx with hEvs; subst hEvs
    intro ev he; simp only [List.mem_singleton] at he; subst he; trivial
  | mopWrite σDst k expr =>
    rw [execArtifactMicroOp_mopWrite] at hEx
    cases hC : frameLiveCap s ctx σDst <;> cases hSc : s.mat.scopeState σDst <;>
    simp only [hC, hSc] at hEx <;> try cases hEx
    rename_i hD sstD
    obtain ⟨hCond, hEx⟩ := ite_some_none_eq_some hEx
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
    injection hEx with hEvs; subst hEvs
    intro ev he
    rcases List.mem_cons.mp he with rfl | h1
    · trivial
    · rcases List.mem_cons.mp h1 with rfl | h2
      · exact fun hIn => (hNoLiveCap σDst hIn hD hC).1 hCond.1
      · exact emitWatchEventsForWrite_safeAdversarial _ _ _ _ _ _ _ _ _ _ ev h2
  | mopEmitAsk vTgt _ _ _ _ _ =>
    rw [execArtifactMicroOp_mopEmitAsk] at hEx
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hEx
    | some nstT =>
      simp only [hNT] at hEx
      cases hSc : s.mat.scopeState nstT.inbScope with
      | none => simp [hSc] at hEx
      | some _ =>
        simp only [hSc] at hEx
        split at hEx <;> try cases hEx
        obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
        obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
        obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
        injection hEx with hEvs; subst hEvs
        intro ev he
        simp only [List.mem_cons, List.not_mem_nil, or_false] at he
        rcases he with rfl | rfl <;> trivial
  | mopExternalIO _ σDst _ _ =>
    rw [execArtifactMicroOp_mopExternalIO] at hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hSc : s.mat.scopeState σDst <;> cases hC : frameLiveCap s ctx σDst <;>
    simp only [hSc, hC] at hEx <;> try cases hEx
    rename_i sstD hD
    obtain ⟨hCond, hEx⟩ := ite_some_none_eq_some hEx
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
    injection hEx with hEvs; subst hEvs
    intro ev he
    simp only [List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · trivial
    · exact fun hIn => (hNoLiveCap σDst hIn hD hC).1 hCond.1.1.2
  | mopDelegate spec =>
    rw [execArtifactMicroOp_mopDelegate] at hEx
    cases hCore : execCoreOp s ctx.caller ctx.rootPrin ctx.chain? (frameLiveCap s ctx) false
        none none (.artifactOp ctx.hopBudget) (.opCreateDelegation spec) with
    | none => simp [hCore] at hEx
    | some pair =>
      rcases pair with ⟨dEvs, _⟩; simp only [hCore] at hEx
      obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
      injection hEx with hEvs; subst hEvs
      intro ev he
      cases List.mem_cons.mp he with
      | inl hH => subst hH; trivial
      | inr hT =>
        exact execCoreOp_emits_SafeAdversarialEvents hP hActV hNodeU hScPriv hScExp hScInb
          hIsoPriv hIsoExp hIsoInb (Or.inl hCallerNe) (fun h => by cases h) (fun _ h => by cases h)
          hNoLiveCap hCore ev hT
  | mopManagePolicy σ patch =>
    rw [execArtifactMicroOp_mopManagePolicy] at hEx
    cases patch with
    | setEnrollPolicy _ => simp at hEx
    | setCascadeSteps _ => simp at hEx
    | _ =>
      dsimp only at hEx
      cases hSc : s.mat.scopeState σ <;> cases hC : frameLiveCap s ctx σ <;>
      simp only [hSc, hC] at hEx <;> try cases hEx
      rename_i sst hS
      obtain ⟨hCond, hEx⟩ := ite_some_none_eq_some hEx
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
      injection hEx with hEvs; subst hEvs
      intro ev he
      simp only [List.mem_cons, List.not_mem_nil, or_false] at he
      rcases he with rfl | rfl
      · trivial
      · exact fun hIn => (hNoLiveCap σ hIn hS hC).2.1 hCond.1

theorem LocalIsolatedInv_extract {cfg : Config} {p_u : PrincipalId} {v_u : NodeId}
    {K_u : List KeyId} {pst_u0 : PrinLocalState} {nst_u : NodeLocalState}
    {sPriv0 sExp0 sInb0 : ScopeLocalState} {M' : MatState}
    (hP' : MatPlacementWF cfg M')
    (hVNe0 : v_u ≠ v0)
    (hRK0 : pst_u0.prinRecKey.id ∈ K_u)
    (hRules0 : ∀ rule ∈ pst_u0.authBinding, CredRuleInKeys cfg K_u rule)
    (hRoles0 : sPriv0.role = .priv ∧ sExp0.role = .exp ∧ sInb0.role = .inb)
    (hVis0 : sPriv0.vis = Visibility.ownerOnly)
    (hAnc0 : ∀ pA pkA, (pA, pkA) ∈ nst_u.recoveryAnchors → pA = p_u ∧ pkA.id ∈ K_u)
    (hLoc : LocalIsolatedInv cfg p_u v_u K_u pst_u0 nst_u sPriv0 sExp0 sInb0 M') :
    IsolatedPrivateNode ⟨cfg, [], M'⟩ p_u v_u K_u ∧
    M'.nodeState v_u = some nst_u ∧
    (∃ pst_u', M'.prinState cfg p_u = some pst_u' ∧
      pst_u'.authBinding = pst_u0.authBinding ∧
      pst_u'.prinRecKey = pst_u0.prinRecKey ∧
      pst_u'.prinNonce = pst_u0.prinNonce ∧
      pst_u'.sessions = pst_u0.sessions) ∧
    (∃ sPriv' sExp' sInb',
      M'.scopeState nst_u.privScope = some sPriv' ∧
      M'.scopeState nst_u.expScope = some sExp' ∧
      M'.scopeState nst_u.inbScope = some sInb' ∧
      scopeProtectedProj sPriv' = scopeProtectedProj sPriv0 ∧
      scopeProtectedProj sExp' = scopeProtectedProj sExp0 ∧
      scopeProtectedProj sInb' = scopeProtectedProj sInb0) := by
  rcases hLoc with ⟨hWK', hActP', hPend', hPrin', ⟨hNLSome', hNLook'⟩, hScopes', hFrames'⟩
  obtain ⟨stN', hLN'⟩ : ∃ stN', mapLookup nst_u.homeLog M'.streams = some stN' := by
    cases h : mapLookup nst_u.homeLog M'.streams with
    | none => exact False.elim (hNLSome' h)
    | some st => exact ⟨st, rfl⟩
  have hNLookSt' : mapLookup v_u stN'.nodes = some nst_u := by
    unfold localAt at hNLook'; rw [hLN'] at hNLook'; exact hNLook'
  have hNodeState' : M'.nodeState v_u = some nst_u :=
    (nodeState_iff_placement hP' v_u nst_u).mpr ⟨stN', hLN', hNLookSt'⟩
  have hActV' : v_u ∈ M'.activeNodes :=
    (activeNodes_iff_lookup hP' v_u).mpr ⟨nst_u.homeLog, stN', nst_u, hLN', hNLookSt'⟩
  have hExtractScope : ∀ σ sst0,
      (σ, sst0) ∈ [(nst_u.privScope, sPriv0), (nst_u.expScope, sExp0), (nst_u.inbScope, sInb0)] →
      ∃ sst', M'.scopeState σ = some sst' ∧
        scopeProtectedProj sst' = scopeProtectedProj sst0 ∧
        ScopeIsolatedFor p_u v_u sst' := by
    intro σ sst0 hMem
    obtain ⟨hSLSome, sst', hSLook, hProt, hIsoSc⟩ := hScopes' σ sst0 hMem
    obtain ⟨stS', hLS'⟩ : ∃ stS', mapLookup sst0.homeLog M'.streams = some stS' := by
      cases h : mapLookup sst0.homeLog M'.streams with
      | none => exact False.elim (hSLSome h)
      | some st => exact ⟨st, rfl⟩
    unfold localAt at hSLook; rw [hLS'] at hSLook
    have hHomeEq : sst'.homeLog = sst0.homeLog := by
      have hh : (scopeProtectedProj sst').homeLog = (scopeProtectedProj sst0).homeLog := by rw [hProt]
      exact hh
    rw [← hHomeEq] at hLS'
    exact ⟨sst', (scopeState_iff_placement hP' σ sst').mpr ⟨stS', hLS', hSLook⟩, hProt, hIsoSc⟩
  obtain ⟨sPriv', hScP', hProtP', hIsoP'⟩ :=
    hExtractScope nst_u.privScope sPriv0 (List.Mem.head _)
  obtain ⟨sExp', hScE', hProtE', hIsoE'⟩ :=
    hExtractScope nst_u.expScope sExp0 (List.Mem.tail _ (List.Mem.head _))
  obtain ⟨sInb', hScI', hProtI', hIsoI'⟩ :=
    hExtractScope nst_u.inbScope sInb0 (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
  rcases hPrin' with ⟨pst_u', hPst', hAB', hRK', hNN', hSS'⟩
  have hRoleP' : sPriv'.role = .priv := by
    have hr : (scopeProtectedProj sPriv').role = (scopeProtectedProj sPriv0).role := by rw [hProtP']
    exact hr.trans hRoles0.1
  have hRoleE' : sExp'.role = .exp := by
    have hr : (scopeProtectedProj sExp').role = (scopeProtectedProj sExp0).role := by rw [hProtE']
    exact hr.trans hRoles0.2.1
  have hRoleI' : sInb'.role = .inb := by
    have hr : (scopeProtectedProj sInb').role = (scopeProtectedProj sInb0).role := by rw [hProtI']
    exact hr.trans hRoles0.2.2
  have hVisP' : sPriv'.vis = Visibility.ownerOnly := by
    have hv : (scopeProtectedProj sPriv').vis = (scopeProtectedProj sPriv0).vis := by rw [hProtP']
    exact hv.trans hVis0
  refine ⟨⟨hWK', hActP', hActV', hVNe0,
          ⟨pst_u', hPst', hRK' ▸ hRK0, fun r hr => hRules0 r (hAB' ▸ hr)⟩,
          ⟨nst_u, sPriv', sExp', sInb', hNodeState', hScP', hScE', hScI',
           hRoleP', hRoleE', hRoleI', hVisP', hAnc0, hIsoP', hIsoE', hIsoI'⟩,
          hFrames', hPend'⟩,
          hNodeState',
          ⟨pst_u', hPst', hAB', hRK', hNN', hSS'⟩,
          ⟨sPriv', sExp', sInb', hScP', hScE', hScI', hProtP', hProtE', hProtI'⟩⟩

/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
theorem step_preserves_IsolatedPrivateNode {s s' : State}
    {p_u : PrincipalId} {v_u : NodeId} {K_u : List KeyId} {lbl : Label}
    (hP : MatPlacementWF s.cfg s.mat)
    (hIso : IsolatedPrivateNode s p_u v_u K_u)
    (hAdv : NonUserAdversarialLabel s p_u K_u lbl)
    (hStep : step s lbl = some s') :
    s'.cfg = s.cfg ∧
    MatPlacementWF s'.cfg s'.mat ∧
    IsolatedPrivateNode s' p_u v_u K_u ∧
    s'.mat.nodeState v_u = s.mat.nodeState v_u ∧
    (∀ pst_u, s.mat.prinState s.cfg p_u = some pst_u →
      ∃ pst_u', s'.mat.prinState s'.cfg p_u = some pst_u' ∧
        pst_u'.authBinding = pst_u.authBinding ∧
        pst_u'.prinRecKey = pst_u.prinRecKey ∧
        pst_u'.prinNonce = pst_u.prinNonce ∧
        pst_u'.sessions = pst_u.sessions) ∧
    (∀ nst_u, s.mat.nodeState v_u = some nst_u →
      ∀ σ ∈ [nst_u.privScope, nst_u.expScope, nst_u.inbScope],
        (s'.mat.scopeState σ).map scopeProtectedProj =
        (s.mat.scopeState σ).map scopeProtectedProj) := by
  have hCfg : s'.cfg = s.cfg := step_preserves_cfg hStep
  have hP' : MatPlacementWF s'.cfg s'.mat := step_preserves_placement hP hStep
  have hP'0 : MatPlacementWF s.cfg s'.mat := hCfg ▸ hP'
  rcases hIso with ⟨hWK, hActP, hActV, hVNe0,
    ⟨pst_u0, hPst0, hRK0, hRules0⟩,
    ⟨nst_u, sPriv0, sExp0, sInb0, hNode0, hScP0, hScE0, hScI0,
     hRP0, hRE0, hRI0, hVis0, hAnc0, hIsoP0, hIsoE0, hIsoI0⟩,
    hFrames0, hPend0⟩
  have hLoc0 : LocalIsolatedInv s.cfg p_u v_u K_u pst_u0 nst_u sPriv0 sExp0 sInb0 s.mat := by
    obtain ⟨stN, hLN, hNN⟩ := (nodeState_iff_placement hP v_u nst_u).mp hNode0
    obtain ⟨stP, hLP, hSP⟩ := (scopeState_iff_placement hP _ _).mp hScP0
    obtain ⟨stE, hLE, hSE⟩ := (scopeState_iff_placement hP _ _).mp hScE0
    obtain ⟨stI, hLI, hSI⟩ := (scopeState_iff_placement hP _ _).mp hScI0
    refine ⟨hWK, hActP, hPend0, ⟨pst_u0, hPst0, rfl, rfl, rfl, rfl⟩,
            ⟨by rw [hLN]; simp, by unfold localAt; rw [hLN]; exact hNN⟩,
            ?_, hFrames0⟩
    intro σ sst0 hMem
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hMem
    rcases hMem with h1 | h2 | h3
    · injection h1 with hA hB; subst σ sst0
      exact ⟨by rw [hLP]; simp, sPriv0, by unfold localAt; rw [hLP]; exact hSP, rfl, hIsoP0⟩
    · injection h2 with hA hB; subst σ sst0
      exact ⟨by rw [hLE]; simp, sExp0, by unfold localAt; rw [hLE]; exact hSE, rfl, hIsoE0⟩
    · injection h3 with hA hB; subst σ sst0
      exact ⟨by rw [hLI]; simp, sInb0, by unfold localAt; rw [hLI]; exact hSI, rfl, hIsoI0⟩
  suffices hLoc' : LocalIsolatedInv s.cfg p_u v_u K_u pst_u0 nst_u sPriv0 sExp0 sInb0 s'.mat by
    obtain ⟨hIsoTmp, hNode', ⟨pst_u', hPst', hAB', hRK', hNN', hSS'⟩,
            ⟨sPriv', sExp', sInb', hScP', hScE', hScI', hProtP', hProtE', hProtI'⟩⟩ :=
      LocalIsolatedInv_extract hP'0 hVNe0 hRK0 hRules0 ⟨hRP0, hRE0, hRI0⟩ hVis0 hAnc0 hLoc'
    have hIso' : IsolatedPrivateNode s' p_u v_u K_u := by
      cases s' with | mk c l m =>
      dsimp only at hCfg
      subst hCfg
      exact hIsoTmp
    refine ⟨hCfg, hP', hIso', hNode'.trans hNode0.symm, ?_, ?_⟩
    · intro pst_u hPst
      rw [hPst0] at hPst; injection hPst with hE; subst hE
      rw [hCfg]
      exact ⟨pst_u', hPst', hAB', hRK', hNN', hSS'⟩
    · intro nst' hN' σ hMem
      rw [hNode0] at hN'; injection hN' with hE; subst hE
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hMem
      rcases hMem with rfl | rfl | rfl
      · rw [hScP', hScP0]; dsimp only [Option.map]; exact congrArg some hProtP'
      · rw [hScE', hScE0]; dsimp only [Option.map]; exact congrArg some hProtE'
      · rw [hScI', hScI0]; dsimp only [Option.map]; exact congrArg some hProtI'
  have hChainNone : ∀ α C,
      ∀ σ ∈ [nst_u.privScope, nst_u.expScope, nst_u.inbScope],
      evalChain s.cfg s.mat α C σ = none := by
    intro α C σ hMem
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hMem
    rcases hMem with rfl | rfl | rfl
    · exact evalChain_none_of_allSlicesRevoked s.cfg s.mat α C hScP0 hIsoP0.2.2.2.1
    · exact evalChain_none_of_allSlicesRevoked s.cfg s.mat α C hScE0 hIsoE0.2.2.2.1
    · exact evalChain_none_of_allSlicesRevoked s.cfg s.mat α C hScI0 hIsoI0.2.2.2.1
  -- Case analysis over all 9 `Label` constructors:
  cases lbl with
  | lblEnrollPrincipal pNew initBind pkPrec sigSelf sponsor? =>
    unfold step at hStep; dsimp only at hStep
    obtain ⟨hNotAct, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    simp only [decide_eq_false_iff_not] at hNotAct
    have hPNe : pNew ≠ p_u := fun hEq => hNotAct (hEq ▸ hActP)
    cases hPol : (s.mat.bnd s.cfg).enrollPolicy with
    | openSelfEnrollment =>
      simp only [hPol] at hStep
      injection hStep with hEq; rw [← hEq]
      apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
      intro ev he
      simp only [List.nil_append, List.mem_cons, List.not_mem_nil, or_false] at he
      rcases he with rfl | rfl <;> exact hPNe
    | stewardSponsored σS =>
      simp only [hPol] at hStep
      cases sponsor? with
      | none => simp at hStep
      | some sp =>
        rcases sp with ⟨pSp, spProof⟩
        dsimp only [NonUserAdversarialLabel] at hAdv
        cases hScS : s.mat.scopeState σS with
        | none => simp [hScS] at hStep
        | some sstS =>
          simp only [hScS] at hStep
          by_cases hInAdm : (!(pSp ∈ sstS.admins)) = true
          · simp [hInAdm] at hStep
          · have hInAdmF := Bool.eq_false_iff.mpr hInAdm
            simp only [hInAdmF, Bool.false_eq_true, ↓reduceIte] at hStep
            by_cases hSpEq : pSp = p_u
            · subst pSp
              rw [verifySponsorPrinAuth_adv_none hPst0 hRules0 hAdv] at hStep
              cases hStep
            · cases hVDA : verifySponsorPrinAuth s.cfg s.mat pSp spProof sstS.owner pNew with
              | none => simp [hVDA] at hStep
              | some spEvs =>
                simp only [hVDA] at hStep
                injection hStep with hEq; rw [← hEq]
                have hSpSafe : ∀ e ∈ spEvs, SafeAdversarialEvent s.cfg p_u v_u K_u nst_u e := by
                  unfold verifySponsorPrinAuth at hVDA
                  split at hVDA <;> try cases hVDA
                  cases hPstSp : s.mat.prinState s.cfg pSp <;> cases spProof <;>
                    simp only [hPstSp] at hVDA <;> try cases hVDA
                  · split at hVDA <;> try cases hVDA
                    obtain ⟨_, hVDA⟩ := ite_some_none_eq_some hVDA
                    injection hVDA with hNil; subst hNil; intro _ h; cases h
                  · obtain ⟨_, hVDA⟩ := ite_some_none_eq_some hVDA
                    injection hVDA with hOne; subst hOne
                    intro e he; simp only [List.mem_singleton] at he; subst he; exact hSpEq
                apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
                intro ev he
                cases List.mem_append.mp he with
                | inl h1 => exact hSpSafe ev h1
                | inr h2 =>
                  simp only [List.mem_cons, List.not_mem_nil, or_false] at h2
                  rcases h2 with rfl | rfl <;> exact hPNe
  | lblAuthInit reqId p dVer iss sub extProof pkEph sigInit =>
    unfold step at hStep; dsimp only at hStep
    obtain ⟨hNotUsedG, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨hVerInit, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨hResC, hStep⟩ := ite_none_eq_some hStep
    simp only [Bool.or_eq_false_iff] at hNotUsedG
    have hReqNotInUsed : reqId ∉ (s.mat.bnd s.cfg).usedReqIds := by
      intro hInU
      have hUsedT : s.mat.reqIdUsed s.cfg reqId = true := by
        unfold MatState.reqIdUsed; simp [hInU]
      rw [hUsedT] at hNotUsedG; cases hNotUsedG.2
    simp only [Bool.not_eq_false', decide_eq_true_eq] at hVerInit hResC
    split at hStep
    · cases hStep
    · obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
      split at hStep
      · cases hStep
      · injection hStep with hEq; rw [← hEq]
        apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
        intro ev he; simp only [List.mem_singleton] at he; subst he
        dsimp only [SafeAdversarialEvent, PendingAuthSafeFor]
        intro hTgt; subst p
        dsimp only [NonUserAdversarialLabel] at hAdv
        rcases hAdv with hNe | hUsed | ⟨hPkOrSig, hExtAdv⟩
        · exact False.elim (hNe rfl)
        · exact False.elim (hReqNotInUsed hUsed)
        · unfold verifySig at hVerInit
          simp only [Bool.and_eq_true, beq_iff_eq] at hVerInit
          have hPkNotK : pkEph.id ∉ K_u := by
            rcases hPkOrSig with hPk | hSigAdv
            · exact hPk
            · rcases hSigAdv with hSigNotK | hSigRep
              · exact hVerInit.1.symm ▸ hSigNotK
              · rw [← hVerInit.2] at hSigRep
                exact False.elim (hReqNotInUsed hSigRep)
          have hIdpInK : (s.cfg.extClaimKey iss sub).id ∈ K_u :=
            (resolvedExtClaims_in_keys hPst0 hRules0 hResC).2
          refine Or.inr ⟨(by intro h; cases h), ?_⟩
          unfold verifySig
          rcases hExtAdv with hExtNotK | hExtRep
          · have hIdNe : ((s.cfg.extClaimKey iss sub).id == extProof.signer.id) = false :=
              beq_eq_false_iff_ne.mpr (fun hE => hExtNotK (hE ▸ hIdpInK))
            simp [hIdNe]
          · cases hMsg : extProof.msg <;> try (simp; done)
            rw [hMsg] at hExtRep; dsimp only at hExtRep
            have hPkNe : pkEph ≠ _ := fun hE => hPkNotK (hE ▸ hExtRep)
            simp [hPkNe]
  | lblAuthComplete p reqId tokNew sigEph =>
    unfold step at hStep; dsimp only at hStep
    cases hLP : mapLookup reqId (s.mat.bnd s.cfg).pendingAuth <;>
    cases hPstP : s.mat.prinState s.cfg p <;>
    simp only [hLP, hPstP] at hStep <;> try cases hStep
    rename_i ch pstP
    obtain ⟨hCond, hStep⟩ := ite_some_none_eq_some hStep
    simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at hCond
    have hTgtEq : ch.targetPrin = p := hCond.1.1.1.1.1
    have hStatEq : ch.status = .verified := hCond.1.1.1.1.2
    have hNotExp : s.mat.clock s.cfg < ch.expiresAt := hCond.1.1.1.2
    have hVerEph : verifySig ch.pkEph (.msgAuthDone p reqId tokNew) sigEph = true := hCond.1.2
    have hPNe : p ≠ p_u := by
      dsimp only [NonUserAdversarialLabel] at hAdv
      rcases hAdv with hNe | hSigAdv | hDeadCh
      · exact hNe
      · intro hEq; subst hEq
        have hSafeCh := hPend0 (reqId, ch) (mapLookup_some_mem hLP) hTgtEq
        rcases hSafeCh with hPkInK | ⟨hNotVer, _⟩
        · unfold verifySig at hVerEph
          simp only [Bool.and_eq_true, beq_iff_eq] at hVerEph
          rcases hSigAdv with hSigNotK | hSigRep
          · exact hSigNotK (hVerEph.1 ▸ hPkInK)
          · rw [← hVerEph.2] at hSigRep
            dsimp only at hSigRep
            rcases hSigRep.2 ch hLP with hCons | hExp
            · rw [hStatEq] at hCons; cases hCons
            · exact (Nat.not_lt_of_ge hExp) hNotExp
        · exact hNotVer hStatEq
      · intro hEq
        rcases hDeadCh ch hLP with hCons | hExp
        · rw [hStatEq] at hCons; cases hCons
        · exact (Nat.not_lt_of_ge hExp) hNotExp
    injection hStep with hEq; rw [← hEq]
    apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
    intro ev he
    simp only [List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · trivial
    · exact hPNe
  | lblPrincipal p auth op =>
    unfold step at hStep; dsimp only at hStep
    dsimp only [NonUserAdversarialLabel] at hAdv
    cases auth with
    | prinRecSig pkPrec sig =>
      dsimp only at hStep
      cases op <;> try cases hStep
      rename_i newRules newPkPrec
      cases hPstP : s.mat.prinState s.cfg p with
      | none => simp [hPstP] at hStep
      | some pstP =>
        simp only [hPstP] at hStep
        obtain ⟨hCond, hStep⟩ := ite_some_none_eq_some hStep
        simp only [Bool.and_eq_true, beq_iff_eq] at hCond
        have hPNe : p ≠ p_u := by
          dsimp only [AdversarialPrinProof] at hAdv
          rcases hAdv with hNe | hSigAdv
          · exact hNe
          · intro hEq; subst p
            rw [hPst0] at hPstP; injection hPstP with hE; subst hE
            have hPkIn : pkPrec.id ∈ K_u := hCond.1.2 ▸ hRK0
            have hVer := hCond.2
            unfold verifySig at hVer
            simp only [Bool.and_eq_true, beq_iff_eq] at hVer
            rcases hSigAdv with hNotK | hRep
            · exact hNotK (hVer.1 ▸ hPkIn)
            · rw [← hVer.2] at hRep; dsimp only at hRep
              rcases hRep with ⟨_, pst', hPst', hLt⟩
              rw [hPst0] at hPst'; injection hPst' with hE; subst hE
              exact (Nat.lt_irrefl _) hLt
        injection hStep with hEq; rw [← hEq]
        apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
        intro ev he
        simp only [List.mem_cons, List.not_mem_nil, or_false] at he
        rcases he with rfl | rfl <;> exact hPNe
    | scopeRecSig v pkRec sig =>
      dsimp only at hStep
      cases hNV : s.mat.nodeState v with
      | none => simp [hNV] at hStep
      | some nst =>
        simp only [hNV] at hStep
        have hCond : (decide (v ∈ s.mat.activeNodes) &&
            (mapLookup nst.homeLog s.mat.streams).isSome &&
            decide ((p, pkRec) ∈ nst.recoveryAnchors) &&
            verifySig pkRec (.msgScopeRec v nst.recoveryEpoch op) sig) = true := by
          by_cases hc : (decide (v ∈ s.mat.activeNodes) &&
              (mapLookup nst.homeLog s.mat.streams).isSome &&
              decide ((p, pkRec) ∈ nst.recoveryAnchors) &&
              verifySig pkRec (.msgScopeRec v nst.recoveryEpoch op) sig) = true
          · exact hc
          · simp [hc] at hStep
        simp only [hCond, ↓reduceIte] at hStep
        simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
        have hVNeU : v ≠ v_u := by
          intro hVEq; subst v
          rw [hNode0] at hNV; injection hNV with hE; subst hE
          have hAncPU := hAnc0 p pkRec hCond.1.2
          have hPEq := hAncPU.1; subst p
          dsimp only [AdversarialPrinProof] at hAdv
          rcases hAdv with hNe | hSigAdv
          · exact hNe rfl
          · have hVer := hCond.2
            unfold verifySig at hVer
            simp only [Bool.and_eq_true, beq_iff_eq] at hVer
            rcases hSigAdv with hNotK | hRep
            · exact hNotK (hVer.1 ▸ hAncPU.2)
            · rw [← hVer.2] at hRep; dsimp only at hRep
              rcases hRep with ⟨nst', hN', hLt⟩
              rw [hNode0] at hN'; injection hN' with hE; subst hE
              exact (Nat.lt_irrefl _) hLt
        let capFn : ScopeId → Option CapMask :=
          fun σ => if σ ∈ s.mat.nodeScopes v then some (recoveryMaskForNode s.mat v) else none
        have hCapNoneOnU : ∀ σ ∈ [nst_u.privScope, nst_u.expScope, nst_u.inbScope],
            capFn σ = none := by
          intro σ hInU
          dsimp only [capFn]
          have hNotInV : σ ∉ s.mat.nodeScopes v := by
            unfold MatState.nodeScopes; rw [hNV]; dsimp only
            obtain ⟨stV, hLV, hLookNV⟩ := (nodeState_iff_placement hP v nst).mp hNV
            obtain ⟨_, _, ⟨_, sPV, hLPV, hSPV, hOwP, _⟩,
                         ⟨_, sEV, hLEV, hSEV, hOwE, _⟩,
                         ⟨_, sIV, hLIV, hSIV, hOwI, _⟩⟩ := hP.nodeHome _ _ _ _ hLV hLookNV
            have hScPV := scopeState_eq_of_placement hP hLPV hSPV
            have hScEV := scopeState_eq_of_placement hP hLEV hSEV
            have hScIV := scopeState_eq_of_placement hP hLIV hSIV
            have hOwU : ∃ sstU, s.mat.scopeState σ = some sstU ∧ sstU.owner = v_u := by
              simp only [List.mem_cons, List.not_mem_nil, or_false] at hInU
              rcases hInU with rfl | rfl | rfl
              · exact ⟨sPriv0, hScP0, hIsoP0.1⟩
              · exact ⟨sExp0, hScE0, hIsoE0.1⟩
              · exact ⟨sInb0, hScI0, hIsoI0.1⟩
            obtain ⟨sstU, hScU, hOwEq⟩ := hOwU
            intro hInV
            simp only [List.mem_cons, List.not_mem_nil, or_false] at hInV
            rcases hInV with rfl | rfl | rfl
            · rw [hScPV] at hScU; injection hScU with hE; subst hE; exact hVNeU (hOwP.symm.trans hOwEq)
            · rw [hScEV] at hScU; injection hScU with hE; subst hE; exact hVNeU (hOwE.symm.trans hOwEq)
            · rw [hScIV] at hScU; injection hScU with hE; subst hE; exact hVNeU (hOwI.symm.trans hOwEq)
          simp [hNotInV]
        cases hEx : execCoreOp s (.root p) p none capFn true (some v) none .directOrDelegated op with
        | none => simp [capFn, hEx] at hStep
        | some pair =>
          rcases pair with ⟨opEvs, _⟩
          simp only [capFn, hEx] at hStep
          injection hStep with hEq; rw [← hEq]
          apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
          intro ev he
          cases List.mem_cons.mp he with
          | inl hH => subst hH; exact hVNeU
          | inr hT =>
            exact execCoreOp_emits_SafeAdversarialEvents hP hActV hNode0 hScP0 hScE0 hScI0
              hIsoP0 hIsoE0 hIsoI0 (Or.inr rfl) (fun _ h => by cases h)
              (fun v' hv' => by injection hv' with hE; subst hE; exact hVNeU)
              (fun σ hIn c hC => by rw [hCapNoneOnU σ hIn] at hC; cases hC)
              hEx ev hT
    | activeSess tok =>
      dsimp only at hStep
      by_cases hPEq : p = p_u
      · subst p
        rw [verifyDirectPrinAuth_adv_none hPst0 hRules0 hAdv] at hStep; cases hStep
      · cases hVDA : verifyDirectPrinAuth s.cfg s.mat p (.activeSess tok) op with
        | none => simp [hVDA] at hStep
        | some authEvs =>
          simp only [hVDA] at hStep
          cases hEx : execCoreOp s (.root p) p none (fun σ => some (rootAuthOnScope s.cfg s.mat p σ))
              true none none .directOrDelegated op with
          | none => simp [hEx] at hStep
          | some pair =>
            rcases pair with ⟨opEvs, _⟩; simp only [hEx] at hStep
            injection hStep with hEq; rw [← hEq]
            have hAuthNil : authEvs = [] := by
              unfold verifyDirectPrinAuth at hVDA
              split at hVDA <;> try cases hVDA
              cases hPstP : s.mat.prinState s.cfg p <;> simp only [hPstP] at hVDA <;> try cases hVDA
              split at hVDA <;> try cases hVDA
              obtain ⟨_, hVDA⟩ := ite_some_none_eq_some hVDA
              injection hVDA with hE; exact hE.symm
            subst hAuthNil
            apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
            intro ev he; rw [List.nil_append] at he
            exact execCoreOp_emits_SafeAdversarialEvents hP hActV hNode0 hScP0 hScE0 hScI0
              hIsoP0 hIsoE0 hIsoI0
              (Or.inl (fun h => by injection h with hE; exact hPEq hE))
              (fun _ _ => hPEq) (fun _ h => by cases h)
              (fun σ hIn c hC => by
                injection hC with hCEq; subst hCEq
                simp only [List.mem_cons, List.not_mem_nil, or_false] at hIn
                rcases hIn with rfl | rfl | rfl
                · have hR := rootAuthOnScope_nonOwner_isolated s.cfg s.mat hScP0 hIsoP0 hPEq
                  simp [hR.1, hR.2.1, hR.2.2.1, hR.2.2.2.1]
                · have hR := rootAuthOnScope_nonOwner_isolated s.cfg s.mat hScE0 hIsoE0 hPEq
                  simp [hR.1, hR.2.1, hR.2.2.1, hR.2.2.2.1]
                · have hR := rootAuthOnScope_nonOwner_isolated s.cfg s.mat hScI0 hIsoI0 hPEq
                  simp [hR.1, hR.2.1, hR.2.2.1, hR.2.2.2.1])
              hEx ev he
    | bootSig pk sig =>
      dsimp only at hStep
      by_cases hPEq : p = p_u
      · subst p
        rw [verifyDirectPrinAuth_adv_none hPst0 hRules0 hAdv] at hStep; cases hStep
      · cases hVDA : verifyDirectPrinAuth s.cfg s.mat p (.bootSig pk sig) op with
        | none => simp [hVDA] at hStep
        | some authEvs =>
          simp only [hVDA] at hStep
          cases hEx : execCoreOp s (.root p) p none (fun σ => some (rootAuthOnScope s.cfg s.mat p σ))
              true none none .directOrDelegated op with
          | none => simp [hEx] at hStep
          | some pair =>
            rcases pair with ⟨opEvs, _⟩; simp only [hEx] at hStep
            injection hStep with hEq; rw [← hEq]
            have hAuthSafe : ∀ e ∈ authEvs, SafeAdversarialEvent s.cfg p_u v_u K_u nst_u e := by
              unfold verifyDirectPrinAuth at hVDA
              split at hVDA <;> try cases hVDA
              cases hPstP : s.mat.prinState s.cfg p <;> simp only [hPstP] at hVDA <;> try cases hVDA
              obtain ⟨_, hVDA⟩ := ite_some_none_eq_some hVDA
              injection hVDA with hE; subst hE
              intro e he; simp only [List.mem_singleton] at he; subst he; exact hPEq
            apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
            intro ev he
            cases List.mem_append.mp he with
            | inl hA => exact hAuthSafe ev hA
            | inr hO =>
              exact execCoreOp_emits_SafeAdversarialEvents hP hActV hNode0 hScP0 hScE0 hScI0
                hIsoP0 hIsoE0 hIsoI0
                (Or.inl (fun h => by injection h with hE; exact hPEq hE))
                (fun _ _ => hPEq) (fun _ h => by cases h)
                (fun σ hIn c hC => by
                  injection hC with hCEq; subst hCEq
                  simp only [List.mem_cons, List.not_mem_nil, or_false] at hIn
                  rcases hIn with rfl | rfl | rfl
                  · have hR := rootAuthOnScope_nonOwner_isolated s.cfg s.mat hScP0 hIsoP0 hPEq
                    simp [hR.1, hR.2.1, hR.2.2.1, hR.2.2.2.1]
                  · have hR := rootAuthOnScope_nonOwner_isolated s.cfg s.mat hScE0 hIsoE0 hPEq
                    simp [hR.1, hR.2.1, hR.2.2.1, hR.2.2.2.1]
                  · have hR := rootAuthOnScope_nonOwner_isolated s.cfg s.mat hScI0 hIsoI0 hPEq
                    simp [hR.1, hR.2.1, hR.2.2.1, hR.2.2.2.1])
                hEx ev hO
  | lblDelegated a chain sess op =>
    unfold step at hStep; dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hLAg : mapLookup (agentLog a) s.mat.streams with
    | none => simp [hLAg] at hStep
    | some stAg =>
      simp only [hLAg] at hStep
      cases hAg : mapLookup a stAg.agents with
      | none => simp [hAg] at hStep
      | some ast =>
        simp only [hAg] at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases chain with
        | nil => simp at hStep
        | cons firstId rest =>
          dsimp only at hStep
          cases hFC : s.mat.findLinkCore firstId with
          | none => simp [hFC] at hStep
          | some fc =>
            simp only [hFC] at hStep
            cases hDel : fc.delegator with
            | agent _ => simp [hDel] at hStep
            | root p0 =>
              simp only [hDel] at hStep
              cases hAllC : collectActiveLinkCores s.cfg s.mat (firstId :: rest) <;>
              cases hEx : execCoreOp s (.agent a) p0 (some (firstId :: rest))
                  (chainRootCapFn s.cfg s.mat a p0 (firstId :: rest)) false none none
                  .directOrDelegated op <;>
              simp only [hAllC, hEx] at hStep <;> try cases hStep
              rename_i lcs pair
              rcases pair with ⟨opEvs, extraF⟩
              dsimp only at hStep
              obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
              injection hStep with hEq; rw [← hEq]
              apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
              intro ev he
              rcases List.mem_append.mp he with h1 | hOp
              · rcases List.mem_append.mp h1 with hPre | hTrig
                · simp only [List.mem_cons, List.not_mem_nil, or_false] at hPre
                  rcases hPre with rfl | rfl <;> trivial
                · obtain ⟨_, _, hEqT⟩ := List.mem_map.mp hTrig
                  subst hEqT; trivial
              · exact execCoreOp_emits_SafeAdversarialEvents hP hActV hNode0 hScP0 hScE0 hScI0
                  hIsoP0 hIsoE0 hIsoI0 (Or.inl ActorId.noConfusion)
                  (fun h => by cases h) (fun _ h => by cases h)
                  (fun σ hIn c hC => by
                    unfold chainRootCapFn at hC
                    rw [hChainNone (.agent a) (firstId :: rest) σ hIn] at hC
                    cases hC)
                  hEx ev hOp
  | lblAgentRevoke a sess σ? lid =>
    unfold step at hStep; dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hLAg : mapLookup (agentLog a) s.mat.streams with
    | none => simp [hLAg] at hStep
    | some stAg =>
      simp only [hLAg] at hStep
      cases hAg : mapLookup a stAg.agents with
      | none => simp [hAg] at hStep
      | some ast =>
        simp only [hAg] at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases hLC : s.mat.findLinkCore lid with
        | none => simp [hLC] at hStep
        | some lc =>
          simp only [hLC] at hStep
          obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
          cases σ? with
          | some σ =>
            dsimp only at hStep
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases hSc : s.mat.scopeState σ with
            | none => simp [hSc] at hStep
            | some _ =>
              simp only [hSc] at hStep
              injection hStep with hEq; rw [← hEq]
              apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
              intro ev he
              simp only [List.mem_cons, List.not_mem_nil, or_false] at he
              rcases he with rfl | rfl | rfl <;> trivial
          | none =>
            dsimp only at hStep
            injection hStep with hEq; rw [← hEq]
            apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
            intro ev he
            rcases List.mem_append.mp he with hPre | hScEvs
            · simp only [List.mem_cons, List.not_mem_nil, or_false] at hPre
              rcases hPre with rfl | rfl | rfl <;> trivial
            · obtain ⟨σ0, _, hFM⟩ := List.mem_filterMap.mp hScEvs
              cases hS0 : s.mat.scopeState σ0 <;> rw [hS0] at hFM <;> simp at hFM
              subst hFM; trivial
  | lblReactive evId a chainAct sess rop =>
    unfold step at hStep; dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hLAg : mapLookup (agentLog a) s.mat.streams <;>
    cases hFW : s.mat.findWatchEvent evId <;>
    simp only [hLAg, hFW] at hStep <;> try cases hStep
    rename_i stAg wTriple
    rcases wTriple with ⟨ℓSrc, σSrc, wev⟩
    dsimp only at hStep
    cases hAg : mapLookup a stAg.agents <;>
    cases hScS : s.mat.scopeState σSrc <;>
    simp only [hAg, hScS] at hStep <;> try cases hStep
    rename_i ast sstSrc
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hEC : evalChain s.cfg s.mat (.agent a) wev.watchChain σSrc <;>
    cases hCSR : checkScopeRead s.cfg s.mat (.agent a) (some wev.watchChain) σSrc <;>
    simp only [hEC, hCSR] at hStep <;> try cases hStep
    rename_i wRootTriple eMinW
    rcases wRootTriple with ⟨pWatch, _, _⟩
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hAllC : collectActiveLinkCores s.cfg s.mat chainAct <;>
    cases hEx : execCoreOp s (.agent a) pWatch (some chainAct)
        (chainRootCapFn s.cfg s.mat a pWatch chainAct) false none
        (reactiveTaintOpt sstSrc σSrc) (.reactive wev.hopsRem) rop <;>
    simp only [hAllC, hEx] at hStep <;> try cases hStep
    rename_i lcs pair
    rcases pair with ⟨opEvs, extraF⟩
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    injection hStep with hEq; rw [← hEq]
    apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
    intro ev he
    rcases List.mem_append.mp he with h1 | hOp
    · rcases List.mem_append.mp h1 with hPre | hTrig
      · simp only [List.mem_cons, List.not_mem_nil, or_false] at hPre
        rcases hPre with rfl | rfl | rfl <;> trivial
      · obtain ⟨_, _, hEqT⟩ := List.mem_map.mp hTrig
        subst hEqT; trivial
    · exact execCoreOp_emits_SafeAdversarialEvents hP hActV hNode0 hScP0 hScE0 hScI0
        hIsoP0 hIsoE0 hIsoI0 (Or.inl ActorId.noConfusion)
        (fun h => by cases h) (fun _ h => by cases h)
        (fun σ hIn c hC => by
          unfold chainRootCapFn at hC
          rw [hChainNone (.agent a) chainAct σ hIn] at hC
          cases hC)
        hEx ev hOp
  | lblArtifactOp invId mop =>
    unfold step at hStep; dsimp only at hStep
    cases hOF : s.mat.findOpenFrame invId with
    | none => simp [hOF] at hStep
    | some triple =>
      rcases triple with ⟨ℓHost, σHost, ctx⟩
      simp only [hOF] at hStep
      obtain ⟨stH, sstH, hLH, hSH, hInv⟩ := findOpenFrame_lookup_of_WellKeyed hWK hOF
      have hCallerNe : ctx.caller ≠ .root p_u :=
        hFrames0 (ℓHost, stH) (mapLookup_some_mem hLH) (σHost, sstH) (mapLookup_some_mem hSH)
          (invId, ctx) (mapLookup_some_mem hInv)
      rw [hLH] at hStep; dsimp only at hStep
      rw [hSH] at hStep; dsimp only at hStep
      obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
      cases hEx : execArtifactMicroOp s ℓHost σHost ctx mop with
      | none => simp [hEx] at hStep
      | some evs =>
        simp only [hEx] at hStep
        injection hStep with hEq; rw [← hEq]
        apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
        exact execArtifactMicroOp_emits_SafeAdversarialEvents hP hActV hNode0 hScP0 hScE0 hScI0
          hIsoP0 hIsoE0 hIsoI0 hCallerNe hEx
  | lblBoundary bev =>
    unfold step at hStep; dsimp only at hStep
    cases bev with
    | clockTick bseal tNew =>
      dsimp only at hStep
      obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
      injection hStep with hEq; rw [← hEq]
      apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
      intro ev he; simp only [List.mem_singleton] at he; subst he; trivial
    | boundaryObs bseal reqId prim outcome =>
      dsimp only at hStep
      obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
      cases hPA : mapLookup reqId (s.mat.bnd s.cfg).pendingAuth with
      | some ch =>
        simp only [hPA] at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases outcome with
        | authVerified dVer iss sub pkEph =>
          dsimp only at hStep
          obtain ⟨hVerCond, hStepEq⟩ := ite_some_none_eq_some hStep
          simp only [Bool.and_eq_true, beq_iff_eq] at hVerCond
          rcases hVerCond with ⟨⟨⟨⟨rfl, rfl⟩, rfl⟩, rfl⟩, hVerTrue⟩
          injection hStepEq with hEq; rw [← hEq]
          unfold commitEvents; dsimp only [List.map, List.foldl, eventStream]
          apply applyGlobal_evAuthObsVerified_preserves_LocalIsolatedInv _ _ _ _ _ _ _ _ _ _ _ hLoc0
          intro ch' hLook' hTgt'
          rw [hPA] at hLook'; injection hLook' with hE; subst hE
          rcases hPend0 (reqId, ch) (mapLookup_some_mem hPA) hTgt' with hInK | ⟨_, hVerF⟩
          · exact hInK
          · rw [hVerTrue] at hVerF; cases hVerF
        | authFailed =>
          dsimp only at hStep
          injection hStep with hEq; rw [← hEq]
          apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
          intro ev he; simp only [List.mem_singleton] at he; subst he; trivial
        | dataResult _ => simp at hStep
      | none =>
        simp only [hPA] at hStep
        cases hFBR : s.mat.findScopeBoundaryReq reqId with
        | none => simp [hFBR] at hStep
        | some brTriple =>
          rcases brTriple with ⟨ℓDst, σDst, sreq⟩
          simp only [hFBR] at hStep
          obtain ⟨hNotFul, hStep⟩ := ite_none_eq_some hStep
          simp only [Bool.or_eq_false_iff] at hNotFul
          obtain ⟨sstD, hScD, hMemReq⟩ := findScopeBoundaryReq_lookup_of_WellKeyed hP hWK hFBR
          have hNotInU : σDst ∉ [nst_u.privScope, nst_u.expScope, nst_u.inbScope] := by
            intro hInU
            have hFulTrue : sreq.fulfilled = true := by
              simp only [List.mem_cons, List.not_mem_nil, or_false] at hInU
              rcases hInU with rfl | rfl | rfl
              · rw [hScP0] at hScD; injection hScD with hE; subst hE; exact hIsoP0.2.2.2.2 reqId sreq hMemReq
              · rw [hScE0] at hScD; injection hScD with hE; subst hE; exact hIsoE0.2.2.2.2 reqId sreq hMemReq
              · rw [hScI0] at hScD; injection hScD with hE; subst hE; exact hIsoI0.2.2.2.2 reqId sreq hMemReq
            rw [hFulTrue] at hNotFul; cases hNotFul.1
          cases outcome with
          | authVerified _ _ _ _ => simp at hStep
          | authFailed => simp at hStep
          | dataResult payload =>
            cases hScDst : s.mat.scopeState σDst with
            | none => simp [hScDst] at hStep
            | some sstDst =>
              simp only [hScDst] at hStep
              injection hStep with hEq; rw [← hEq]
              apply foldSafeAdversarialEvents_preserves _ _ _ _ _ _ _ _ _ _ _ hLoc0
              intro ev he
              simp only [List.mem_singleton] at he; subst he
              exact hNotInU

/-! ### 3.4 Multi-Step `Safe_NoImpersonationByFoundationSteward` & `Reach_SelfBoundVerifierLogin` -/

/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
theorem AdversarialSteps_preserves_IsolatedPrivateNode {s s' : State}
    {p_u : PrincipalId} {v_u : NodeId} {K_u : List KeyId} {trace : List Label}
    (hP : MatPlacementWF s.cfg s.mat)
    (hIso : IsolatedPrivateNode s p_u v_u K_u)
    (hSteps : AdversarialSteps p_u K_u s trace s') :
    s'.cfg = s.cfg ∧
    MatPlacementWF s'.cfg s'.mat ∧
    IsolatedPrivateNode s' p_u v_u K_u ∧
    s'.mat.nodeState v_u = s.mat.nodeState v_u ∧
    (∀ pst_u, s.mat.prinState s.cfg p_u = some pst_u →
      ∃ pst_u', s'.mat.prinState s'.cfg p_u = some pst_u' ∧
        pst_u'.authBinding = pst_u.authBinding ∧
        pst_u'.prinRecKey = pst_u.prinRecKey ∧
        pst_u'.prinNonce = pst_u.prinNonce ∧
        pst_u'.sessions = pst_u.sessions) ∧
    (∀ nst_u, s.mat.nodeState v_u = some nst_u →
      ∀ σ ∈ [nst_u.privScope, nst_u.expScope, nst_u.inbScope],
        (s'.mat.scopeState σ).map scopeProtectedProj =
        (s.mat.scopeState σ).map scopeProtectedProj) := by
  induction hSteps with
  | nil st =>
    refine ⟨rfl, hP, hIso, rfl, ?_, fun _ _ _ _ => rfl⟩
    intro pst_u hPst
    exact ⟨pst_u, hPst, rfl, rfl, rfl, rfl⟩
  | @cons s0 s1 s2 lbl rest hAdv hStep _ ih =>
    obtain ⟨hCfg1, hP1, hIso1, hNode1, hPrin1, hSc1⟩ :=
      step_preserves_IsolatedPrivateNode hP hIso hAdv hStep
    obtain ⟨hCfg2, hP2, hIso2, hNode2, hPrin2, hSc2⟩ := ih hP1 hIso1
    refine ⟨hCfg2.trans hCfg1, hP2, hIso2, hNode2.trans hNode1, ?_, ?_⟩
    · intro pst_u hPst0
      obtain ⟨pst1, hPst1, hAB1, hRK1, hNN1, hSS1⟩ := hPrin1 pst_u hPst0
      obtain ⟨pst2, hPst2, hAB2, hRK2, hNN2, hSS2⟩ := hPrin2 pst1 hPst1
      exact ⟨pst2, hPst2, hAB2.trans hAB1, hRK2.trans hRK1, hNN2.trans hNN1, hSS2.trans hSS1⟩
    · intro nst_u hN0 σ hMem
      have hN1 : s1.mat.nodeState v_u = some nst_u := hNode1.trans hN0
      exact (hSc2 nst_u hN1 σ hMem).trans (hSc1 nst_u hN0 σ hMem)

theorem isolated_rejects_nonOwner_ops {s : State}
    {p_u p_adv : PrincipalId} {v_u : NodeId} {K_u : List KeyId}
    {nst_u : NodeLocalState}
    (hP : MatPlacementWF s.cfg s.mat)
    (hIso : IsolatedPrivateNode s p_u v_u K_u)
    (hNode : s.mat.nodeState v_u = some nst_u)
    (hNe : p_adv ≠ p_u) :
    (∀ α chain? hint?, α ≠ .root p_u →
      evalRead s α chain? nst_u.privScope hint? = none) ∧
    (∀ α chain? k, α ≠ .root p_u →
      resolve s.cfg s.mat α chain? nst_u.privScope k = (none, [])) ∧
    (∀ α chain?, α ≠ .root p_u →
      evalSelfKnowledge s α chain? nst_u.privScope = none) ∧
    (∀ auth k val, step s (.lblPrincipal p_adv auth (.opWriteData nst_u.privScope k val)) = none) ∧
    (∀ auth art, step s (.lblPrincipal p_adv auth (.opStoreArtifact nst_u.privScope art)) = none) ∧
    (∀ auth k cell, step s (.lblPrincipal p_adv auth (.opSetOverlay nst_u.privScope k cell)) = none) ∧
    (∀ auth k, step s (.lblPrincipal p_adv auth (.opUnoverride nst_u.privScope k)) = none) ∧
    (∀ auth patch, step s (.lblPrincipal p_adv auth (.opManagePolicy nst_u.privScope patch)) = none) ∧
    (∀ auth anc ps, step s (.lblPrincipal p_adv auth (.opRotateRecoveryAnchors v_u anc ps)) = none) ∧
    (∀ auth adm rv, step s (.lblPrincipal p_adv auth (.opRecoverNode v_u adm rv)) = none) ∧
    (∀ auth spec, (∃ m, (nst_u.privScope, m) ∈ spec.scopeCapMap) →
      step s (.lblPrincipal p_adv auth (.opCreateDelegation spec)) = none) := by
  obtain ⟨_, _, _, _, _, ⟨nst0, sPriv0, sExp0, _, hN0, hScP0, hScE0, _, _, _, _, hVis0, hAnc0, hIsoP0, hIsoE0, _⟩, _, _⟩ := hIso
  rw [hNode] at hN0; injection hN0 with hEN; subst hEN
  have hCSRNone : ∀ α chain?, α ≠ .root p_u →
      checkScopeRead s.cfg s.mat α chain? nst_u.privScope = none :=
    fun α chain? hNot => checkScopeRead_none_of_isolatedPriv s.cfg s.mat hScP0 hIsoP0 hVis0 hNot
  -- Direct `capAtScope` emptiness helper for `p_adv ≠ p_u` on `nst_u.privScope` / `v_u`:
  have hRejectPrincipalOp : ∀ auth op,
      (∀ r pk, op ≠ .opRecoverPrincipal r pk) →
      (∀ (capFn : ScopeId → Option CapMask) (recN? : Option NodeId) evs extra,
        (∀ v', recN? = some v' → v' ≠ v_u) →
        (∀ cEff, capFn nst_u.privScope = some cEff →
          nst_u.privScope ∉ cEff.writeScopes ∧
          nst_u.privScope ∉ cEff.managePolicyScopes ∧
          nst_u.privScope ∉ cEff.delegateScopes) →
        (∀ cEff, capFn nst_u.expScope = some cEff →
          nst_u.expScope ∉ cEff.managePolicyScopes) →
        execCoreOp s (.root p_adv) p_adv none capFn true recN? none .directOrDelegated op =
          some (evs, extra) → False) →
      step s (.lblPrincipal p_adv auth op) = none := by
    intro auth op hNotPrinRec hOpFail
    cases hs : step s (.lblPrincipal p_adv auth op) with
    | none => rfl
    | some s' =>
      exfalso
      -- Extract `execCoreOp` call from `step`:
      unfold step at hs; dsimp only at hs
      cases auth with
      | prinRecSig pkPrec sig =>
        dsimp only at hs
        cases op <;> try cases hs
        rename_i r0 pk0
        exact hNotPrinRec r0 pk0 rfl
      | scopeRecSig v pkRec sig =>
        dsimp only at hs
        cases hNV : s.mat.nodeState v with
        | none => simp [hNV] at hs
        | some nstV =>
          simp only [hNV] at hs
          have hCond : (decide (v ∈ s.mat.activeNodes) &&
              (mapLookup nstV.homeLog s.mat.streams).isSome &&
              decide ((p_adv, pkRec) ∈ nstV.recoveryAnchors) &&
              verifySig pkRec (.msgScopeRec v nstV.recoveryEpoch op) sig) = true := by
            by_cases hc : (decide (v ∈ s.mat.activeNodes) &&
                (mapLookup nstV.homeLog s.mat.streams).isSome &&
                decide ((p_adv, pkRec) ∈ nstV.recoveryAnchors) &&
                verifySig pkRec (.msgScopeRec v nstV.recoveryEpoch op) sig) = true
            · exact hc
            · simp [hc] at hs
          simp only [hCond, ↓reduceIte] at hs
          simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
          have hVNeU : v ≠ v_u := by
            intro hVEq; subst v
            rw [hNode] at hNV; injection hNV with h2; subst h2
            exact hNe (hAnc0 p_adv pkRec hCond.1.2).1
          let capFn : ScopeId → Option CapMask :=
            fun σ => if σ ∈ s.mat.nodeScopes v then some (recoveryMaskForNode s.mat v) else none
          have hCapNone : ∀ σ ∈ [nst_u.privScope, nst_u.expScope], capFn σ = none := by
            intro σ hIn
            dsimp only [capFn]
            obtain ⟨stV, hLV, hLookNV⟩ := (nodeState_iff_placement hP v nstV).mp hNV
            obtain ⟨_, _, ⟨_, sPV, hLPV, hSPV, hOwP, _⟩,
                         ⟨_, sEV, hLEV, hSEV, hOwE, _⟩,
                         ⟨_, sIV, hLIV, hSIV, hOwI, _⟩⟩ := hP.nodeHome _ _ _ _ hLV hLookNV
            have hScPV := scopeState_eq_of_placement hP hLPV hSPV
            have hScEV := scopeState_eq_of_placement hP hLEV hSEV
            have hScIV := scopeState_eq_of_placement hP hLIV hSIV
            have hNotIn : σ ∉ s.mat.nodeScopes v := by
              unfold MatState.nodeScopes; rw [hNV]; dsimp only
              intro hMemV
              have hOwU : ∃ sstU, s.mat.scopeState σ = some sstU ∧ sstU.owner = v_u := by
                simp only [List.mem_cons, List.not_mem_nil, or_false] at hIn
                rcases hIn with rfl | rfl
                · exact ⟨sPriv0, hScP0, hIsoP0.1⟩
                · exact ⟨sExp0, hScE0, hIsoE0.1⟩
              obtain ⟨sstU, hScU, hOwEq⟩ := hOwU
              simp only [List.mem_cons, List.not_mem_nil, or_false] at hMemV
              rcases hMemV with rfl | rfl | rfl
              · rw [hScPV] at hScU; injection hScU with hE; subst hE; exact hVNeU (hOwP.symm.trans hOwEq)
              · rw [hScEV] at hScU; injection hScU with hE; subst hE; exact hVNeU (hOwE.symm.trans hOwEq)
              · rw [hScIV] at hScU; injection hScU with hE; subst hE; exact hVNeU (hOwI.symm.trans hOwEq)
            simp [hNotIn]
          cases hEx : execCoreOp s (.root p_adv) p_adv none capFn true (some v) none .directOrDelegated op with
          | none => simp [capFn, hEx] at hs
          | some pair =>
            rcases pair with ⟨evs, extra⟩
            exact hOpFail capFn (some v) evs extra
              (fun v' hv' => by injection hv' with hE; subst hE; exact hVNeU)
              (fun _ hC => by rw [hCapNone nst_u.privScope (by simp)] at hC; cases hC)
              (fun _ hC => by rw [hCapNone nst_u.expScope (by simp)] at hC; cases hC)
              hEx
      | activeSess tok =>
        dsimp only at hs
        cases hVDA : verifyDirectPrinAuth s.cfg s.mat p_adv (.activeSess tok) op with
        | none => simp [hVDA] at hs
        | some _ =>
          simp only [hVDA] at hs
          cases hEx : execCoreOp s (.root p_adv) p_adv none
              (fun σ => some (rootAuthOnScope s.cfg s.mat p_adv σ)) true none none .directOrDelegated op with
          | none => simp [hEx] at hs
          | some pair =>
            rcases pair with ⟨evs, extra⟩
            have hRP := rootAuthOnScope_nonOwner_isolated s.cfg s.mat hScP0 hIsoP0 hNe
            have hRE := rootAuthOnScope_nonOwner_isolated s.cfg s.mat hScE0 hIsoE0 hNe
            exact hOpFail _ none evs extra (fun _ h => by cases h)
              (fun _ hC => by injection hC with hE; subst hE; simp [hRP.1, hRP.2.1, hRP.2.2.1])
              (fun _ hC => by injection hC with hE; subst hE; simp [hRE.2.1])
              hEx
      | bootSig pk sig =>
        dsimp only at hs
        cases hVDA : verifyDirectPrinAuth s.cfg s.mat p_adv (.bootSig pk sig) op with
        | none => simp [hVDA] at hs
        | some _ =>
          simp only [hVDA] at hs
          cases hEx : execCoreOp s (.root p_adv) p_adv none
              (fun σ => some (rootAuthOnScope s.cfg s.mat p_adv σ)) true none none .directOrDelegated op with
          | none => simp [hEx] at hs
          | some pair =>
            rcases pair with ⟨evs, extra⟩
            have hRP := rootAuthOnScope_nonOwner_isolated s.cfg s.mat hScP0 hIsoP0 hNe
            have hRE := rootAuthOnScope_nonOwner_isolated s.cfg s.mat hScE0 hIsoE0 hNe
            exact hOpFail _ none evs extra (fun _ h => by cases h)
              (fun _ hC => by injection hC with hE; subst hE; simp [hRP.1, hRP.2.1, hRP.2.2.1])
              (fun _ hC => by injection hC with hE; subst hE; simp [hRE.2.1])
              hEx
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro α chain? hint? hNot
    unfold evalRead; rw [hCSRNone α chain? hNot]
  · intro α chain? k hNot
    unfold resolve; rw [hCSRNone α chain? hNot]
  · intro α chain? hNot
    unfold evalSelfKnowledge; rw [hCSRNone α chain? hNot]
  · intro auth k val
    apply hRejectPrincipalOp _ _ (fun _ _ h => by cases h)
    intro capFn recN? evs extra _ hPNo _ hEx
    unfold execCoreOp at hEx; dsimp only at hEx
    cases h1 : s.mat.scopeState nst_u.privScope <;> cases h2 : capFn nst_u.privScope <;>
    simp only [h1, h2] at hEx <;> try cases hEx
    obtain ⟨hCond, _⟩ := ite_some_none_eq_some hEx
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
    exact (hPNo _ h2).1 hCond.1
  · intro auth art
    apply hRejectPrincipalOp _ _ (fun _ _ h => by cases h)
    intro capFn recN? evs extra _ hPNo _ hEx
    unfold execCoreOp at hEx; dsimp only at hEx
    cases h1 : s.mat.scopeState nst_u.privScope <;> cases h2 : capFn nst_u.privScope <;>
    simp only [h1, h2] at hEx <;> try cases hEx
    obtain ⟨hCond, _⟩ := ite_some_none_eq_some hEx
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
    exact (hPNo _ h2).1 hCond.1.1
  · intro auth k cell
    apply hRejectPrincipalOp _ _ (fun _ _ h => by cases h)
    intro capFn recN? evs extra _ hPNo _ hEx
    unfold execCoreOp at hEx; dsimp only at hEx
    cases h1 : s.mat.scopeState nst_u.privScope <;> cases h2 : capFn nst_u.privScope <;>
    simp only [h1, h2] at hEx <;> try cases hEx
    obtain ⟨hCond, _⟩ := ite_none_eq_some hEx
    simp only [Bool.or_eq_false_iff, Bool.not_eq_false', decide_eq_true_eq] at hCond
    exact (hPNo _ h2).1 hCond.1.2
  · intro auth k
    apply hRejectPrincipalOp _ _ (fun _ _ h => by cases h)
    intro capFn recN? evs extra _ hPNo _ hEx
    unfold execCoreOp at hEx; dsimp only at hEx
    cases h1 : s.mat.scopeState nst_u.privScope <;> cases h2 : capFn nst_u.privScope <;>
    simp only [h1, h2] at hEx <;> try cases hEx
    obtain ⟨hCond, _⟩ := ite_some_none_eq_some hEx
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
    exact (hPNo _ h2).1 hCond.1.2
  · intro auth patch
    apply hRejectPrincipalOp _ _ (fun _ _ h => by cases h)
    intro capFn recN? evs extra _ hPNo _ hEx
    unfold execCoreOp at hEx; dsimp only at hEx
    cases h1 : s.mat.scopeState nst_u.privScope <;> cases h2 : capFn nst_u.privScope <;>
    simp only [h1, h2] at hEx <;> try cases hEx
    obtain ⟨hCond, _⟩ := ite_none_eq_some hEx
    simp only [Bool.or_eq_false_iff, Bool.not_eq_false', decide_eq_true_eq] at hCond
    exact (hPNo _ h2).2.1 hCond.1
  · intro auth anc ps
    apply hRejectPrincipalOp _ _ (fun _ _ h => by cases h)
    intro capFn recN? evs extra hRecNe _ _ hEx
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨hCond, _⟩ := ite_none_eq_some hEx
    simp only [Bool.or_eq_false_iff, bne_eq_false_iff_eq] at hCond
    exact hRecNe v_u hCond.1 rfl
  · intro auth adm rv
    apply hRejectPrincipalOp _ _ (fun _ _ h => by cases h)
    intro capFn recN? evs extra hRecNe _ _ hEx
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨hCond, _⟩ := ite_none_eq_some hEx
    simp only [Bool.or_eq_false_iff, bne_eq_false_iff_eq] at hCond
    exact hRecNe v_u hCond.1 rfl
  · intro auth spec ⟨m, hMemMap⟩
    apply hRejectPrincipalOp _ _ (fun _ _ h => by cases h)
    intro capFn recN? evs extra _ hPNo _ hEx
    unfold execCoreOp at hEx; dsimp only at hEx
    obtain ⟨hNoRec, hEx⟩ := ite_none_eq_some hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
    cases hSl : foldCreateDelegationSlices s.cfg s.mat (.root p_adv) capFn none
        spec.id spec.scopeCapMap with
    | none => rw [hSl] at hEx; cases hEx
    | some sp =>
      obtain ⟨cS, hCS, hInDel, _⟩ :=
        foldCreateDelegationSlices_cap_bound hSl (nst_u.privScope, m) hMemMap
      exact (hPNo cS hCS).2.2 hInDel

/-- Main `M27` deductive safety theorem (`Safe_NoImpersonationByFoundationSteward`):
    Across ANY multi-step `AdversarialSteps` trace (including arbitrary `lblBoundary` steps,
    foundation-steward/recovery/agent/artifact transitions by `p ≠ p_u`, bogus `lblAuthInit`/
    `lblAuthComplete` targeting `p_u` without `K_u` keys, and historical replay attempts):
    (1) `IsolatedPrivateNode` is preserved, `authBinding(p_u)`, `prinRecKey(p_u)`, `prinNonce(p_u)`,
        `nodeState(v_u)` (`recoveryAnchors`, `recoveryEpoch`), and `scopeProtectedProj` (`admins`,
        `vis`, `aclGrants`, `deps`, `ov`, `scopeArtifacts`, `anchoredClosure`, `data`) on all
        `σ ∈ Σ(v_u)` remain strictly invariant, and historical `BootSig`/`PrinRecSig`/`ScopeRecSig`
        replays fail (`= none`);
    (2) No new session for `p_u` is ever minted (`pst_u'.sessions = pst_u.sessions`), bogus
        `lblAuthInit` without `K_u` keys can never receive `BoundaryObs(..., .authVerified ...)`,
        tampered `dV2 ∉ authBinding(p_u)` is rejected at `lblAuthInit`, `lblAuthComplete` without
        `sk_eph ∈ K_u` fails (`= none`), and `BoundaryObs(..., .authFailed)` reclaims bogus `reqId`;
    (3) Every `evalRead`, `resolve`, `evalSelfKnowledge`, write, overlay, policy, delegation,
        anchor-rotation, or `opRecoverNode` attempt by `p_adv ≠ p_u` on `σ_{v_u}^{priv}` / `v_u`
        returns `none` (or `(none, [])`). -/
/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
theorem Safe_NoImpersonationByFoundationSteward {s s' : State}
    {p_u : PrincipalId} {v_u : NodeId} {K_u : List KeyId} {trace : List Label}
    (hP : MatPlacementWF s.cfg s.mat)
    (hIso : IsolatedPrivateNode s p_u v_u K_u)
    (hSteps : AdversarialSteps p_u K_u s trace s') :
    IsolatedPrivateNode s' p_u v_u K_u ∧
    s'.mat.nodeState v_u = s.mat.nodeState v_u ∧
    (∀ pst_u, s.mat.prinState s.cfg p_u = some pst_u →
      ∃ pst_u', s'.mat.prinState s'.cfg p_u = some pst_u' ∧
        pst_u'.authBinding = pst_u.authBinding ∧
        pst_u'.prinRecKey = pst_u.prinRecKey ∧
        pst_u'.prinNonce = pst_u.prinNonce ∧
        pst_u'.sessions = pst_u.sessions ∧
        -- (1b) Historical `BootSig` & `PrinRecSig` replays (< `prinNonce`) fail:
        (∀ n pk sk op, n < pst_u'.prinNonce →
          step s' (.lblPrincipal p_u (.bootSig pk ⟨sk, .msgBoot p_u n op⟩) op) = none) ∧
        (∀ n pk sk r pk', n < pst_u'.prinNonce →
          step s' (.lblPrincipal p_u (.prinRecSig pk ⟨sk, .msgPrinRec p_u n r pk'⟩)
            (.opRecoverPrincipal r pk')) = none) ∧
        -- (2b) Tampered verifier `dV2` not in `authBinding(p_u)` is rejected at `lblAuthInit`:
        (∀ dV2, (∀ i0 s0, CredRule.extClaim (.pinVerifierDigest dV2) i0 s0 ∉ pst_u'.authBinding) →
          ∀ reqId iss sub extProof pkEph sigInit,
            step s' (.lblAuthInit reqId p_u dV2 iss sub extProof pkEph sigInit) = none)) ∧
    (∀ nst_u, s.mat.nodeState v_u = some nst_u →
      (∀ σ ∈ [nst_u.privScope, nst_u.expScope, nst_u.inbScope],
        (s'.mat.scopeState σ).map scopeProtectedProj =
        (s.mat.scopeState σ).map scopeProtectedProj) ∧
      -- (1c) Historical `ScopeRecSig` replays (< `recoveryEpoch`) fail:
      (∀ p ep pk sk op, ep < nst_u.recoveryEpoch →
        step s' (.lblPrincipal p (.scopeRecSig v_u pk ⟨sk, .msgScopeRec v_u ep op⟩) op) = none) ∧
      -- (2a, 2c, 2d) Bogus `pendingAuth` cannot pass `authVerified`, `lblAuthComplete` without
      -- `K_u` fails, and `authFailed` reclaims bogus `reqId`:
      (∀ reqId ch bseal prim dVer iss sub pkEph,
        mapLookup reqId (s'.mat.bnd s'.cfg).pendingAuth = some ch →
        ch.targetPrin = p_u → ch.pkEph.id ∉ K_u →
        step s' (.lblBoundary (.boundaryObs bseal reqId prim (.authVerified dVer iss sub pkEph))) = none) ∧
      (∀ reqId tokNew sigEph, sigEph.signer.id ∉ K_u →
        step s' (.lblAuthComplete p_u reqId tokNew sigEph) = none) ∧
      (∀ reqId bseal prim s'',
        (mapLookup reqId (s'.mat.bnd s'.cfg).pendingAuth).isSome = true →
        step s' (.lblBoundary (.boundaryObs bseal reqId prim .authFailed)) = some s'' →
        mapLookup reqId (s''.mat.bnd s''.cfg).pendingAuth = none) ∧
      -- (3) Cross-scope read, resolve, self-knowledge, write, policy, delegation, recovery rejection:
      (∀ p_adv, p_adv ≠ p_u →
        (∀ α chain? hint?, α ≠ .root p_u → evalRead s' α chain? nst_u.privScope hint? = none) ∧
        (∀ α chain? k, α ≠ .root p_u → resolve s'.cfg s'.mat α chain? nst_u.privScope k = (none, [])) ∧
        (∀ α chain?, α ≠ .root p_u → evalSelfKnowledge s' α chain? nst_u.privScope = none) ∧
        (∀ auth k val, step s' (.lblPrincipal p_adv auth (.opWriteData nst_u.privScope k val)) = none) ∧
        (∀ auth art, step s' (.lblPrincipal p_adv auth (.opStoreArtifact nst_u.privScope art)) = none) ∧
        (∀ auth k cell, step s' (.lblPrincipal p_adv auth (.opSetOverlay nst_u.privScope k cell)) = none) ∧
        (∀ auth k, step s' (.lblPrincipal p_adv auth (.opUnoverride nst_u.privScope k)) = none) ∧
        (∀ auth patch, step s' (.lblPrincipal p_adv auth (.opManagePolicy nst_u.privScope patch)) = none) ∧
        (∀ auth anc ps, step s' (.lblPrincipal p_adv auth (.opRotateRecoveryAnchors v_u anc ps)) = none) ∧
        (∀ auth adm rv, step s' (.lblPrincipal p_adv auth (.opRecoverNode v_u adm rv)) = none) ∧
        (∀ auth spec, (∃ m, (nst_u.privScope, m) ∈ spec.scopeCapMap) →
          step s' (.lblPrincipal p_adv auth (.opCreateDelegation spec)) = none))) := by
  obtain ⟨hCfg', hP', hIso', hNodeEq, hPrinInv, hScInv⟩ :=
    AdversarialSteps_preserves_IsolatedPrivateNode hP hIso hSteps
  refine ⟨hIso', hNodeEq, ?_, ?_⟩
  · intro pst_u hPst
    obtain ⟨pst_u', hPst', hAB, hRK, hNN, hSS⟩ := hPrinInv pst_u hPst
    obtain ⟨_, _, _, _, ⟨pstI, hPstI, _, hRulesI⟩, _, _, _⟩ := hIso'
    rw [hPst'] at hPstI; injection hPstI with hEI; subst hEI
    refine ⟨pst_u', hPst', hAB, hRK, hNN, hSS, ?_, ?_, ?_⟩
    · intro n pk sk op hLt
      unfold step verifyDirectPrinAuth; dsimp only
      cases !(p_u ∈ s'.mat.activePrincipals s'.cfg)
      · simp only [Bool.false_eq_true, ↓reduceIte, hPst']
        have hNeN : pst_u'.prinNonce ≠ n := Nat.ne_of_gt hLt
        simp [verifySig, hNeN]
      · rfl
    · intro n pk sk r pk' hLt
      unfold step; dsimp only
      rw [hPst']; dsimp only
      have hNeN : pst_u'.prinNonce ≠ n := Nat.ne_of_gt hLt
      simp [verifySig, hNeN]
    · intro dV2 hNotPinned reqId iss sub extProof pkEph sigInit
      cases hs : step s' (.lblAuthInit reqId p_u dV2 iss sub extProof pkEph sigInit) with
      | none => rfl
      | some s'' =>
        exfalso
        unfold step at hs; dsimp only at hs
        obtain ⟨_, hs⟩ := ite_none_eq_some hs
        obtain ⟨_, hs⟩ := ite_none_eq_some hs
        obtain ⟨hInRes, _⟩ := ite_none_eq_some hs
        simp only [Bool.not_eq_false', decide_eq_true_eq] at hInRes
        have hPin := (resolvedExtClaims_in_keys hPst' hRulesI hInRes).1
        exact hNotPinned iss sub hPin
  · intro nst_u hNode0
    have hNode' : s'.mat.nodeState v_u = some nst_u := hNodeEq.trans hNode0
    refine ⟨hScInv nst_u hNode0, ?_, ?_, ?_, ?_, ?_⟩
    · intro p ep pk sk op hLt
      unfold step; dsimp only
      rw [hNode']; dsimp only
      have hNeEp : nst_u.recoveryEpoch ≠ ep := Nat.ne_of_gt hLt
      simp [verifySig, hNeEp]
    · intro reqId ch bseal prim dVer iss sub pkEph hLookCh hTgt hPkNotK
      unfold step; dsimp only
      cases (!decide (prim ∈ s'.cfg.uDep) ||
             !verifyBoundarySeal s'.cfg.kBnd (.msgBoundaryObs reqId prim (.authVerified dVer iss sub pkEph)) bseal)
      · simp only [Bool.false_eq_true, ↓reduceIte, hLookCh]
        cases ((ch.status != .waitingObs) || (ch.uIO != prim))
        · simp only [Bool.false_eq_true, ↓reduceIte]
          have hPend' := hIso'.2.2.2.2.2.2.2 (reqId, ch) (mapLookup_some_mem hLookCh) hTgt
          rcases hPend' with hInK | ⟨_, hVerF⟩
          · exact False.elim (hPkNotK hInK)
          · by_cases hEqs : ((dVer == ch.dVer) && (iss == ch.iss) && (sub == ch.sub) && (pkEph == ch.pkEph)) = true
            · simp only [Bool.and_eq_true, beq_iff_eq] at hEqs
              rcases hEqs with ⟨⟨⟨rfl, rfl⟩, rfl⟩, rfl⟩
              simp [hVerF]
            · have hEqsF := Bool.eq_false_iff.mpr hEqs
              simp [hEqsF]
        · rfl
      · rfl
    · intro reqId tokNew sigEph hSigNotK
      cases hs : step s' (.lblAuthComplete p_u reqId tokNew sigEph) with
      | none => rfl
      | some s'' =>
        exfalso
        have hAdvL : NonUserAdversarialLabel s' p_u K_u (.lblAuthComplete p_u reqId tokNew sigEph) :=
          Or.inr (Or.inl (Or.inl hSigNotK))
        obtain ⟨_, _, _, _, hPI, _⟩ := step_preserves_IsolatedPrivateNode hP' hIso' hAdvL hs
        obtain ⟨pst_u', hPst'⟩ : ∃ pst_u', s'.mat.prinState s'.cfg p_u = some pst_u' := by
          obtain ⟨_, _, _, _, ⟨pst1, hp1, _⟩, _, _, _⟩ := hIso'; exact ⟨pst1, hp1⟩
        obtain ⟨pst_u'', hPst'', _, _, _, hSS''⟩ := hPI pst_u' hPst'
        unfold step at hs; dsimp only at hs
        cases hLP : mapLookup reqId (s'.mat.bnd s'.cfg).pendingAuth with
        | none => simp [hLP] at hs
        | some ch =>
          simp only [hLP, hPst'] at hs
          obtain ⟨hCond, hs⟩ := ite_some_none_eq_some hs
          simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hCond
          have hNoneBefore : mapLookup tokNew pst_u'.sessions = none := hCond.1.1.2
          injection hs with hEqS; subst hEqS
          unfold commitEvents MatState.prinState at hPst''
          dsimp only [List.map, List.foldl, eventStream] at hPst''
          unfold applyGlobal at hPst''
          dsimp only at hPst''
          rw [localAt_streamMapSet_self] at hPst''
          rw [localAt_streamMapSet_ne s'.cfg s'.mat.streams (fun h : prinLog p_u = bndLog => by cases h)] at hPst''
          unfold applyLocal at hPst''
          simp only [eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte] at hPst''
          unfold MatState.prinState at hPst'
          rw [hPst'] at hPst''
          dsimp only at hPst''
          rw [mapLookup_set_self] at hPst''
          injection hPst'' with hPstEq; subst hPstEq
          have hSomeAfter : mapLookup tokNew (mapSet tokNew (s'.mat.clock s'.cfg + s'.cfg.sessTTL) pst_u'.sessions) =
              some (s'.mat.clock s'.cfg + s'.cfg.sessTTL) := mapLookup_set_self _ _ _
          dsimp only at hSS''
          rw [hSS'', hNoneBefore] at hSomeAfter
          cases hSomeAfter
    · intro reqId bseal prim s'' hIsSome hs''
      unfold step at hs''; dsimp only at hs''
      obtain ⟨_, hs''⟩ := ite_none_eq_some hs''
      cases hLP : mapLookup reqId (s'.mat.bnd s'.cfg).pendingAuth with
      | none => rw [hLP] at hIsSome; cases hIsSome
      | some ch =>
        simp only [hLP] at hs''
        obtain ⟨_, hs''⟩ := ite_none_eq_some hs''
        injection hs'' with hEqS; subst hEqS
        unfold commitEvents MatState.bnd; dsimp only [List.map, List.foldl, eventStream]
        unfold applyGlobal; dsimp only
        rw [localAt_streamMapSet_self]
        unfold applyLocal
        simp only [eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
        exact mapLookup_erase_self reqId _
    · intro p_adv hNe
      exact isolated_rejects_nonOwner_ops hP' hIso' hNode' hNe

/-- Direct `Steps` corollary of `Safe_NoImpersonationByFoundationSteward` from any `Reachable cfg s`
    across any `Steps s trace s'` whose labels satisfy `KeyDisjointAdversarialLabel p_u K_u`. -/
/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
theorem Safe_NoImpersonationByFoundationSteward_Steps {cfg : Config} {s s' : State}
    {p_u : PrincipalId} {v_u : NodeId} {K_u : List KeyId} {trace : List Label}
    (hReach : Reachable cfg s)
    (hIso : IsolatedPrivateNode s p_u v_u K_u)
    (hLabels : ∀ lbl ∈ trace, KeyDisjointAdversarialLabel p_u K_u lbl)
    (hSteps : Steps s trace s') :
    IsolatedPrivateNode s' p_u v_u K_u ∧
    s'.mat.nodeState v_u = s.mat.nodeState v_u := by
  have hP := (reachable_placement_and_WF hReach).2.1
  have hAdvSteps := Steps_to_AdversarialSteps hLabels hSteps
  have hMain := Safe_NoImpersonationByFoundationSteward hP hIso hAdvSteps
  exact ⟨hMain.1, hMain.2.1⟩

/-! #### Monotonic `usedReqIds` & Permanent Historical `lblAuthInit` / `lblAuthComplete` Anti-Replay (`CE5`) -/

theorem applyGlobal_preserves_usedReqIds (cfg : Config) (M : MatState)
    (entry : LogId × CommittedEvent) {reqId : ReqId}
    (hIn : reqId ∈ (M.bnd cfg).usedReqIds) :
    reqId ∈ ((applyGlobal cfg M entry).bnd cfg).usedReqIds := by
  rcases entry with ⟨ℓ, ev⟩
  unfold MatState.bnd applyGlobal
  dsimp only
  by_cases hB : bndLog = ℓ
  · subst ℓ
    rw [localAt_streamMapSet_self]
    unfold applyLocal
    cases (eventStream ev != bndLog)
    · simp only [Bool.false_eq_true, ↓reduceIte]
      cases ev <;> dsimp only <;> try exact hIn
      case evAuthReq _ ch =>
        exact (mem_setInsert ch.reqId reqId _).mpr (Or.inr hIn)
      case evAuthObsVerified _ r =>
        cases mapLookup r (localAt cfg M bndLog).bnd.pendingAuth <;> exact hIn
      case evAuthConsumed _ r =>
        cases mapLookup r (localAt cfg M bndLog).bnd.pendingAuth <;> exact hIn
      all_goals
        repeat (first | exact hIn | split)
    · simp only [↓reduceIte]; exact hIn
  · rw [localAt_streamMapSet_ne cfg M.streams hB]; exact hIn

theorem commitEvents_preserves_usedReqIds (s : State) (evs : List CommittedEvent)
    {reqId : ReqId} (hIn : reqId ∈ (s.mat.bnd s.cfg).usedReqIds) :
    reqId ∈ ((commitEvents s evs).mat.bnd (commitEvents s evs).cfg).usedReqIds := by
  unfold commitEvents
  dsimp only
  generalize evs.map (fun e => (eventStream e, e)) = tagged
  revert hIn
  generalize s.mat = M
  induction tagged generalizing M with
  | nil => intro h; exact h
  | cons entry rest ih =>
    intro h
    simp only [List.foldl_cons]
    exact ih (applyGlobal s.cfg M entry) (applyGlobal_preserves_usedReqIds s.cfg M entry h)

/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
theorem step_preserves_usedReqIds {s s' : State} {lbl : Label} {reqId : ReqId}
    (hStep : step s lbl = some s')
    (hIn : reqId ∈ (s.mat.bnd s.cfg).usedReqIds) :
    reqId ∈ (s'.mat.bnd s'.cfg).usedReqIds := by
  obtain ⟨evs, rfl⟩ := step_eq_commitEvents hStep
  exact commitEvents_preserves_usedReqIds s evs hIn

/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
theorem Steps_preserves_usedReqIds {s s' : State} {trace : List Label} {reqId : ReqId}
    (hSteps : Steps s trace s')
    (hIn : reqId ∈ (s.mat.bnd s.cfg).usedReqIds) :
    reqId ∈ (s'.mat.bnd s'.cfg).usedReqIds := by
  induction hSteps with
  | nil _ => exact hIn
  | cons hStep _ ih => exact ih (step_preserves_usedReqIds hStep hIn)

/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
theorem step_lblAuthInit_inserts_usedReqIds {s s1 : State}
    {reqId : ReqId} {p : PrincipalId} {dVer : Digest}
    {iss : IssuerId} {sub : SubjectId} {extProof : Sig}
    {pkEph : PubKey} {sigInit : Sig}
    (hInit : step s (.lblAuthInit reqId p dVer iss sub extProof pkEph sigInit) = some s1) :
    reqId ∈ (s1.mat.bnd s1.cfg).usedReqIds := by
  unfold step at hInit; dsimp only at hInit
  obtain ⟨_, hInit⟩ := ite_none_eq_some hInit
  obtain ⟨_, hInit⟩ := ite_none_eq_some hInit
  obtain ⟨_, hInit⟩ := ite_none_eq_some hInit
  split at hInit
  · cases hInit
  · obtain ⟨_, hInit⟩ := ite_none_eq_some hInit
    split at hInit
    · cases hInit
    · injection hInit with hEq; subst hEq
      unfold commitEvents MatState.bnd applyGlobal
      dsimp only [List.map, List.foldl, eventStream]
      rw [localAt_streamMapSet_self]
      unfold applyLocal
      simp only [eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
      exact (mem_setInsert reqId reqId _).mpr (Or.inl rfl)

/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
theorem step_lblAuthInit_rejects_usedReqId (s : State)
    {reqId : ReqId} (hUsed : reqId ∈ (s.mat.bnd s.cfg).usedReqIds)
    (p : PrincipalId) (dVer : Digest) (iss : IssuerId) (sub : SubjectId)
    (extProof : Sig) (pkEph : PubKey) (sigInit : Sig) :
    step s (.lblAuthInit reqId p dVer iss sub extProof pkEph sigInit) = none := by
  have hReqUsed : s.mat.reqIdUsed s.cfg reqId = true := by
    unfold MatState.reqIdUsed; simp [hUsed]
  unfold step; dsimp only
  simp [hReqUsed]

/-- Permanent historical `lblAuthInit` anti-replay (`CE5`, `M27`):
    Any accepted `lblAuthInit reqId ...` permanently places `reqId ∈ usedReqIds` across arbitrary
    subsequent `Steps` (even after `ClockTick` expiry or `AuthFailed` reclamation removes `reqId`
    from `pendingAuth`), makes any replay of `reqId` admissible under `NonUserAdversarialLabel`,
    and guarantees that every subsequent `lblAuthInit reqId ...` at any later state returns `none`. -/
/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
theorem Safe_AuthInitReqIdPermanentAntiReplay {s s1 s2 : State}
    {reqId : ReqId} {p1 : PrincipalId} {dVer1 : Digest}
    {iss1 : IssuerId} {sub1 : SubjectId} {extProof1 : Sig}
    {pkEph1 : PubKey} {sigInit1 : Sig} {trace : List Label}
    (hInit : step s (.lblAuthInit reqId p1 dVer1 iss1 sub1 extProof1 pkEph1 sigInit1) = some s1)
    (hLater : Steps s1 trace s2) :
    reqId ∈ (s2.mat.bnd s2.cfg).usedReqIds ∧
    (∀ p_u K_u p2 dVer2 iss2 sub2 extProof2 pkEph2 sigInit2,
      NonUserAdversarialLabel s2 p_u K_u
        (.lblAuthInit reqId p2 dVer2 iss2 sub2 extProof2 pkEph2 sigInit2)) ∧
    (∀ p2 dVer2 iss2 sub2 extProof2 pkEph2 sigInit2,
      step s2 (.lblAuthInit reqId p2 dVer2 iss2 sub2 extProof2 pkEph2 sigInit2) = none) := by
  have hIn1 := step_lblAuthInit_inserts_usedReqIds hInit
  have hIn2 := Steps_preserves_usedReqIds hLater hIn1
  refine ⟨hIn2, ?_, ?_⟩
  · intro _ _ _ _ _ _ _ _ _
    exact Or.inr (Or.inl hIn2)
  · intro p2 dVer2 iss2 sub2 extProof2 pkEph2 sigInit2
    exact step_lblAuthInit_rejects_usedReqId s2 hIn2 p2 dVer2 iss2 sub2 extProof2 pkEph2 sigInit2

/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
theorem step_lblAuthComplete_rejects_consumed_or_expired (s : State)
    {reqId : ReqId}
    (hDead : ∀ ch, mapLookup reqId (s.mat.bnd s.cfg).pendingAuth = some ch →
      ch.status = .consumed ∨ ch.expiresAt ≤ s.mat.clock s.cfg)
    (p_u : PrincipalId) (K_u : List KeyId)
    (p : PrincipalId) (tokNew : SessionId) (sigEph : Sig) :
    NonUserAdversarialLabel s p_u K_u (.lblAuthComplete p reqId tokNew sigEph) ∧
    step s (.lblAuthComplete p reqId tokNew sigEph) = none := by
  refine ⟨Or.inr (Or.inr hDead), ?_⟩
  unfold step; dsimp only
  cases hLP : mapLookup reqId (s.mat.bnd s.cfg).pendingAuth with
  | none => rfl
  | some ch =>
    cases hPst : s.mat.prinState s.cfg p with
    | none => rfl
    | some _ =>
      dsimp only
      rcases hDead ch hLP with hCons | hExp
      · simp [hCons]
      · have hNotLt : decide (s.mat.clock s.cfg < ch.expiresAt) = false :=
          decide_eq_false (Nat.not_lt_of_ge hExp)
        simp [hNotLt]

/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
theorem step_lblAuthComplete_consumes_challenge {s s1 : State}
    {p1 : PrincipalId} {reqId : ReqId} {tok1 : SessionId} {sig1 : Sig}
    (hComp : step s (.lblAuthComplete p1 reqId tok1 sig1) = some s1) :
    (∀ ch, mapLookup reqId (s1.mat.bnd s1.cfg).pendingAuth = some ch → ch.status = .consumed) ∧
    (∀ p2 tok2 sig2, step s1 (.lblAuthComplete p2 reqId tok2 sig2) = none) := by
  have hCons : ∀ ch, mapLookup reqId (s1.mat.bnd s1.cfg).pendingAuth = some ch → ch.status = .consumed := by
    unfold step at hComp; dsimp only at hComp
    cases hLP : mapLookup reqId (s.mat.bnd s.cfg).pendingAuth <;>
    cases hPst : s.mat.prinState s.cfg p1 <;>
    simp only [hLP, hPst] at hComp <;> try cases hComp
    rename_i ch0 pst0
    obtain ⟨_, hComp⟩ := ite_some_none_eq_some hComp
    injection hComp with hEq; subst hEq
    intro ch hLook1
    unfold commitEvents MatState.bnd applyGlobal at hLook1
    dsimp only [List.map, List.foldl, eventStream] at hLook1
    rw [localAt_streamMapSet_ne s.cfg _ (fun h : bndLog = prinLog p1 => by cases h)] at hLook1
    rw [localAt_streamMapSet_self] at hLook1
    unfold applyLocal at hLook1
    simp only [eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte] at hLook1
    unfold MatState.bnd at hLP
    rw [hLP] at hLook1
    dsimp only at hLook1
    rw [mapLookup_set_self] at hLook1
    injection hLook1 with hChEq; subst hChEq
    rfl
  refine ⟨hCons, ?_⟩
  intro p2 tok2 sig2
  exact (step_lblAuthComplete_rejects_consumed_or_expired s1
    (fun ch hL => Or.inl (hCons ch hL)) p1 [] p2 tok2 sig2).2

/-! #### Computable Checker & Constructive `Reach_SelfBoundVerifierLogin` Witness (`H3`) -/

def credRuleInKeysBool (cfg : Config) (K_u : List KeyId) : CredRule → Bool
  | .bootKey pk => decide (pk.id ∈ K_u)
  | .extClaim (.pinVerifierDigest _) iss sub => decide ((cfg.extClaimKey iss sub).id ∈ K_u)
  | .extClaim (.trackVerifierSym _ _ _) _ _ => false

def scopeIsolatedForBool (p_u : PrincipalId) (v_u : NodeId) (sst : ScopeLocalState) : Bool :=
  (sst.owner == v_u) &&
  (sst.admins == [p_u]) &&
  (sst.aclGrants.all fun (p, g) => (p == p_u) || g.revoked) &&
  (sst.linkSlices.all fun (_, sl) => sl.revokedOnScope) &&
  (sst.boundaryReqs.all fun (_, req) => req.fulfilled)

def pendingAuthSafeForBool (cfg : Config) (p_u : PrincipalId) (K_u : List KeyId)
    (ch : PendingAuthChallenge) : Bool :=
  (ch.targetPrin != p_u) ||
  decide (ch.pkEph.id ∈ K_u) ||
  ((ch.status != .verified) &&
   !verifySig (cfg.extClaimKey ch.iss ch.sub)
      (.msgExtClaim ch.dVer ch.iss ch.sub ch.pkEph) ch.extProof)

def checkIsolatedPrivateNodeBool (s : State) (p_u : PrincipalId) (v_u : NodeId)
    (K_u : List KeyId) : Bool :=
  decide (p_u ∈ s.mat.activePrincipals s.cfg) &&
  decide (v_u ∈ s.mat.activeNodes) &&
  (v_u != v0) &&
  (match s.mat.prinState s.cfg p_u with
   | some pst_u =>
     decide (pst_u.prinRecKey.id ∈ K_u) &&
     pst_u.authBinding.all (credRuleInKeysBool s.cfg K_u)
   | none => false) &&
  (match s.mat.nodeState v_u with
   | some nst_u =>
     match s.mat.scopeState nst_u.privScope,
           s.mat.scopeState nst_u.expScope,
           s.mat.scopeState nst_u.inbScope with
     | some sPriv_u, some sExp_u, some sInb_u =>
       (sPriv_u.role == .priv) && (sExp_u.role == .exp) && (sInb_u.role == .inb) &&
       (sPriv_u.vis == Visibility.ownerOnly) &&
       (nst_u.recoveryAnchors.all fun (pA, pkA) => (pA == p_u) && decide (pkA.id ∈ K_u)) &&
       scopeIsolatedForBool p_u v_u sPriv_u &&
       scopeIsolatedForBool p_u v_u sExp_u &&
       scopeIsolatedForBool p_u v_u sInb_u
     | _, _, _ => false
   | none => false) &&
  (s.mat.streams.all fun (_, st) =>
    st.scopes.all fun (_, sst) =>
      sst.invFrames.all fun (_, ctx) => ctx.caller != .root p_u) &&
  ((s.mat.bnd s.cfg).pendingAuth.all fun (_, ch) =>
    pendingAuthSafeForBool s.cfg p_u K_u ch)

theorem scopeIsolatedForBool_sound {p_u : PrincipalId} {v_u : NodeId} {sst : ScopeLocalState}
    (h : scopeIsolatedForBool p_u v_u sst = true) :
    ScopeIsolatedFor p_u v_u sst := by
  unfold scopeIsolatedForBool at h
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  refine ⟨h.1.1.1.1, h.1.1.1.2, ?_, ?_, ?_⟩
  · intro p g hIn hNe
    have hE := List.all_eq_true.mp h.1.1.2 (p, g) hIn
    dsimp only at hE
    have hBeqF : (p == p_u) = false := beq_eq_false_iff_ne.mpr hNe
    rw [hBeqF, Bool.false_or] at hE
    exact hE
  · intro lid sl hIn
    exact List.all_eq_true.mp h.1.2 (lid, sl) hIn
  · intro r req hIn
    exact List.all_eq_true.mp h.2 (r, req) hIn

theorem checkIsolatedPrivateNodeBool_sound {s : State}
    {p_u : PrincipalId} {v_u : NodeId} {K_u : List KeyId}
    (hWK : WellKeyedMat s.mat)
    (hB : checkIsolatedPrivateNodeBool s p_u v_u K_u = true) :
    IsolatedPrivateNode s p_u v_u K_u := by
  unfold checkIsolatedPrivateNodeBool at hB
  simp only [Bool.and_eq_true, decide_eq_true_eq, bne_iff_ne] at hB
  rcases hB with ⟨⟨⟨⟨⟨⟨hActP, hActV⟩, hVNe0⟩, hPrinB⟩, hNodeB⟩, hFramesB⟩, hPendB⟩
  refine ⟨hWK, hActP, hActV, hVNe0, ?_, ?_, ?_, ?_⟩
  · cases hPst : s.mat.prinState s.cfg p_u with
    | none => rw [hPst] at hPrinB; cases hPrinB
    | some pst_u =>
      rw [hPst] at hPrinB; dsimp only at hPrinB
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hPrinB
      refine ⟨pst_u, rfl, hPrinB.1, ?_⟩
      intro r hr
      have hRB := List.all_eq_true.mp hPrinB.2 r hr
      cases r with
      | bootKey pk =>
        unfold credRuleInKeysBool at hRB
        dsimp only [CredRuleInKeys]
        exact of_decide_eq_true hRB
      | extClaim vr iss sub =>
        cases vr with
        | pinVerifierDigest _ =>
          unfold credRuleInKeysBool at hRB
          dsimp only [CredRuleInKeys]
          exact of_decide_eq_true hRB
        | trackVerifierSym _ _ _ =>
          unfold credRuleInKeysBool at hRB; cases hRB
  · cases hN : s.mat.nodeState v_u with
    | none => rw [hN] at hNodeB; cases hNodeB
    | some nst_u =>
      rw [hN] at hNodeB; dsimp only at hNodeB
      cases hSP : s.mat.scopeState nst_u.privScope <;>
      cases hSE : s.mat.scopeState nst_u.expScope <;>
      cases hSI : s.mat.scopeState nst_u.inbScope <;>
      rw [hSP, hSE, hSI] at hNodeB <;> try cases hNodeB
      rename_i sP sE sI
      dsimp only at hNodeB
      simp only [Bool.and_eq_true, beq_iff_eq] at hNodeB
      rcases hNodeB with ⟨⟨⟨⟨⟨⟨⟨hRP, hRE⟩, hRI⟩, hVis⟩, hAncB⟩, hIP⟩, hIE⟩, hII⟩
      refine ⟨nst_u, sP, sE, sI, rfl, hSP, hSE, hSI, hRP, hRE, hRI, hVis, ?_,
              scopeIsolatedForBool_sound hIP,
              scopeIsolatedForBool_sound hIE,
              scopeIsolatedForBool_sound hII⟩
      intro pA pkA hInA
      have hAB := List.all_eq_true.mp hAncB (pA, pkA) hInA
      dsimp only at hAB
      simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at hAB
      exact hAB
  · intro pSt hpSt pSc hpSc pFr hpFr
    have h1 := List.all_eq_true.mp hFramesB pSt hpSt
    rcases pSt with ⟨_, st⟩; dsimp only at h1 hpSc
    have h2 := List.all_eq_true.mp h1 pSc hpSc
    rcases pSc with ⟨_, sst⟩; dsimp only at h2 hpFr
    have h3 := List.all_eq_true.mp h2 pFr hpFr
    rcases pFr with ⟨_, ctx⟩; dsimp only at h3 ⊢
    exact bne_iff_ne.mp h3
  · intro pCh hpCh hTgt
    have hPB := List.all_eq_true.mp hPendB pCh hpCh
    rcases pCh with ⟨_, ch⟩; dsimp only [pendingAuthSafeForBool] at hPB; dsimp only at hTgt ⊢
    have hTgtF : (ch.targetPrin != p_u) = false := bne_eq_false_iff_eq.mpr hTgt
    rw [hTgtF, Bool.false_or] at hPB
    cases List.or_eq_true_iff_dummy : (decide (ch.pkEph.id ∈ K_u)) with
    | true => exact Or.inl (of_decide_eq_true List.or_eq_true_iff_dummy)
    | false =>
      rw [List.or_eq_true_iff_dummy, Bool.false_or] at hPB
      simp only [Bool.and_eq_true, bne_iff_ne, Bool.not_eq_true'] at hPB
      exact Or.inr hPB

/-- Prefix of `H3` reaching `s7` where `pU1` has enrolled with `PinVerifierDigest(dV1)` only,
    logged in via 2-phase `lblAuthInit -> BoundaryObs(authVerified) -> lblAuthComplete`,
    and created isolated private node `⟨10⟩` (`privScope = ⟨101⟩`). -/
def h3ToS7Gens : List (State → Label) :=
  let artV1 : Artifact :=
    { kind := .verifier, author := Falsify.pM1, reqPrims := [Falsify.uHttpAttest, uBoot],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 111 }
  let dV1 := artifactDigest artV1
  let bindU1 : List CredRule := [.extClaim (.pinVerifierDigest dV1) Falsify.issCorp Falsify.subU1]
  let pkEph0 := Falsify.pkOf 720
  let skEph0 := Falsify.skOf 720
  let sPrivU1 : ScopeId := ⟨101⟩
  [ fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opManagePolicy Falsify.v0Priv (.setAdmins [Falsify.pM1, Falsify.pRogue]))
  , fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opManagePolicy Falsify.v0Exp (.setAdmins [Falsify.pM1, Falsify.pRogue]))
  , fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opManagePolicy Falsify.v0Inb (.setAdmins [Falsify.pM1, Falsify.pRogue]))
  , fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opStoreArtifact Falsify.v0Exp artV1)
  , fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opSetOverlay Falsify.v0Exp ⟨1⟩ (.localValue dV1))
  , fun _ => .lblEnrollPrincipal Falsify.pU1 bindU1 Falsify.pkU1Rec ⟨Falsify.skU1Rec, .msgEnroll Falsify.pU1 bindU1 Falsify.pkU1Rec⟩ none
  , fun _ => .lblAuthInit ⟨30⟩ Falsify.pU1 dV1 Falsify.issCorp Falsify.subU1
      ⟨Falsify.skIdpU1, .msgExtClaim dV1 Falsify.issCorp Falsify.subU1 pkEph0⟩ pkEph0
      ⟨skEph0, .msgAuthInit ⟨30⟩ Falsify.pU1 dV1 Falsify.issCorp Falsify.subU1 pkEph0⟩
  , fun _ => Falsify.mkObsLbl Falsify.kBndKey ⟨30⟩ Falsify.uHttpAttest (.authVerified dV1 Falsify.issCorp Falsify.subU1 pkEph0)
  , fun _ => .lblAuthComplete Falsify.pU1 ⟨30⟩ ⟨80⟩ ⟨skEph0, .msgAuthDone Falsify.pU1 ⟨30⟩ ⟨80⟩⟩
  , fun _ => Falsify.mkSessLbl Falsify.pU1 ⟨80⟩ (Falsify.mkCreateNodeStandard 10 Falsify.pU1 Falsify.skU1Rec)
  , fun _ => Falsify.mkSessLbl Falsify.pU1 ⟨80⟩ (.opWriteData sPrivU1 ⟨7⟩ (.valNat 777)) ]

def h3K_u : List KeyId := [⟨210⟩, ⟨501⟩, ⟨720⟩, ⟨722⟩]

def h3S7IsoPost (s : State) : Bool :=
  checkIsolatedPrivateNodeBool s Falsify.pU1 ⟨10⟩ h3K_u &&
  (evalRead s (.root Falsify.pRogue) none ⟨101⟩).isNone

/-- Complete `H3` trace (`s0 -> s15`) including rogue verifier swap `dV2`, forged `AuthInit` +
    `AuthFailed` reclamation, rogue spam challenge + `ClockTick` expiry, and `pU1`'s unimpeded
    pinned `lblAuthInit -> BoundaryObs(authVerified) -> lblAuthComplete` login. -/
def h3FullGens : List (State → Label) :=
  let artV1 : Artifact :=
    { kind := .verifier, author := Falsify.pM1, reqPrims := [Falsify.uHttpAttest, uBoot],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 111 }
  let dV1 := artifactDigest artV1
  let artV2 : Artifact :=
    { kind := .verifier, author := Falsify.pRogue, reqPrims := [Falsify.uHttpAttest, uBoot],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 222 }
  let dV2 := artifactDigest artV2
  let pkEphEvil := Falsify.pkOf 721
  let skEphEvil := Falsify.skOf 721
  let forgedExtProof : Sig := ⟨Falsify.skRogueBoot, .msgExtClaim dV1 Falsify.issCorp Falsify.subU1 pkEphEvil⟩
  let pkEphU1 := Falsify.pkOf 722
  let skEphU1 := Falsify.skOf 722
  h3ToS7Gens ++
  [ fun s => Falsify.mkBootLbl s Falsify.pRogue Falsify.skRogueBoot (.opStoreArtifact Falsify.v0Exp artV2)
  , fun s => Falsify.mkBootLbl s Falsify.pRogue Falsify.skRogueBoot (.opSetOverlay Falsify.v0Exp ⟨1⟩ (.localValue dV2))
  , fun _ => .lblAuthInit ⟨32⟩ Falsify.pU1 dV1 Falsify.issCorp Falsify.subU1 forgedExtProof pkEphEvil
      ⟨skEphEvil, .msgAuthInit ⟨32⟩ Falsify.pU1 dV1 Falsify.issCorp Falsify.subU1 pkEphEvil⟩
  , fun _ => Falsify.mkObsLbl Falsify.kBndKey ⟨32⟩ Falsify.uHttpAttest .authFailed
  , fun _ => .lblAuthInit ⟨33⟩ Falsify.pU1 dV1 Falsify.issCorp Falsify.subU1
      ⟨Falsify.skIdpU1, .msgExtClaim dV1 Falsify.issCorp Falsify.subU1 pkEphU1⟩ pkEphU1
      ⟨skEphU1, .msgAuthInit ⟨33⟩ Falsify.pU1 dV1 Falsify.issCorp Falsify.subU1 pkEphU1⟩
  , fun _ => Falsify.mkObsLbl Falsify.kBndKey ⟨33⟩ Falsify.uHttpAttest (.authVerified dV1 Falsify.issCorp Falsify.subU1 pkEphU1)
  , fun _ => .lblAuthInit ⟨34⟩ Falsify.pU1 dV1 Falsify.issCorp Falsify.subU1 forgedExtProof pkEphEvil
      ⟨skEphEvil, .msgAuthInit ⟨34⟩ Falsify.pU1 dV1 Falsify.issCorp Falsify.subU1 pkEphEvil⟩
  , fun _ => Falsify.mkTickLbl Falsify.kBndKey 5
  , fun _ => .lblAuthComplete Falsify.pU1 ⟨33⟩ ⟨82⟩ ⟨skEphU1, .msgAuthDone Falsify.pU1 ⟨33⟩ ⟨82⟩⟩ ]

def h3FullPost (s : State) : Bool :=
  checkIsolatedPrivateNodeBool s Falsify.pU1 ⟨10⟩ h3K_u &&
  (evalRead s (.root Falsify.pU1) none ⟨101⟩).isSome &&
  (evalRead s (.root Falsify.pRogue) none ⟨101⟩).isNone

theorem baseConfig_valid : Falsify.baseConfig.valid = true := by decide

theorem h3ToS7_ok :
    checkGenRun (initState Falsify.baseConfig) h3ToS7Gens h3S7IsoPost = true := by decide

theorem h3Full_ok :
    checkGenRun (initState Falsify.baseConfig) h3FullGens h3FullPost = true := by decide

/-- Constructive reachability & non-vacuity witness (`Reach_SelfBoundVerifierLogin`, `M27`):
    (1) `Falsify.checkH3 = true` (verifying rejection of all rogue foundation-steward hijacks,
        tampered verifier `dV2`, forged `AuthInit` observation, `AuthComplete` hijack, and
        pending-auth spam);
    (2) Explicit reachable post-genesis state `s7` (`Reachable Falsify.baseConfig s7`) satisfying
        `IsolatedPrivateNode s7 Falsify.pU1 ⟨10⟩ h3K_u` (non-vacuity of `Safe_NoImpersonationByFoundationSteward`);
    (3) Explicit full `Steps (initState Falsify.baseConfig) trFull s15` trace reaching `s15` where
        `pU1` completes pinned 2-phase `ExtClaim` login while preserving `IsolatedPrivateNode`. -/
/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
theorem Reach_SelfBoundVerifierLogin :
    Falsify.checkH3 = true ∧
    (∃ s7 : State,
      Reachable Falsify.baseConfig s7 ∧
      IsolatedPrivateNode s7 Falsify.pU1 ⟨10⟩ h3K_u ∧
      evalRead s7 (.root Falsify.pRogue) none ⟨101⟩ = none) ∧
    (∃ (trFull : List Label) (s15 : State),
      Steps (initState Falsify.baseConfig) trFull s15 ∧
      IsolatedPrivateNode s15 Falsify.pU1 ⟨10⟩ h3K_u ∧
      (evalRead s15 (.root Falsify.pU1) none ⟨101⟩).isSome = true ∧
      evalRead s15 (.root Falsify.pRogue) none ⟨101⟩ = none) := by
  refine ⟨Falsify.H3_verified, ?_, ?_⟩
  · obtain ⟨tr7, s7, hSteps7, hPost7⟩ := checkGenRun_sound h3ToS7_ok
    unfold h3S7IsoPost at hPost7
    simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hPost7
    have hReach7 : Reachable Falsify.baseConfig s7 := ⟨baseConfig_valid, tr7, hSteps7⟩
    have hWK7 : WellKeyedMat s7.mat := reachable_WellKeyedMat hReach7
    exact ⟨s7, hReach7, checkIsolatedPrivateNodeBool_sound hWK7 hPost7.1, hPost7.2⟩
  · obtain ⟨tr15, s15, hSteps15, hPost15⟩ := checkGenRun_sound h3Full_ok
    unfold h3FullPost at hPost15
    simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hPost15
    have hReach15 : Reachable Falsify.baseConfig s15 := ⟨baseConfig_valid, tr15, hSteps15⟩
    have hWK15 : WellKeyedMat s15.mat := reachable_WellKeyedMat hReach15
    exact ⟨tr15, s15, hSteps15, checkIsolatedPrivateNodeBool_sound hWK15 hPost15.1.1,
           hPost15.1.2, hPost15.2⟩

end Softland
