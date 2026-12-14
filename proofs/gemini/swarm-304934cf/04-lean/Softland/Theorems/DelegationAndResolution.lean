/-
  Softland Clean-Room Formal Kernel — Stage 4, Gear 4B (`Theorems/DelegationAndResolution.lean`)
  Unbounded deductive proofs for `M30` (Multi-Scope Delegation, `MaxTriggers` & Defensive Revoke,
  Transitive Revocation, & Epoch-Watermark Isolation) and `M31` (Cycle-Safe K-Deep Resolution,
  Export-Epoch Pin/Channel Invariance, & Scope-Separated Un-Override).
  Pure kernel-checked deductive proofs (`autoImplicit = false`).
-/
import Softland.Model
import Softland.Falsify
import Softland.Theorems.Common

namespace Softland

/-! ## 1. Distributive Product-Lattice Lemmas for `Visibility` and `CapMask` (`M3`, `M4`, `M8`) -/

theorem subsetOf_refl {α : Type} [DecidableEq α] (s : List α) :
    subsetOf s s = true := by
  rw [subsetOf_iff]
  intro x hx
  exact hx

theorem subsetOf_trans {α : Type} [DecidableEq α] {s1 s2 s3 : List α}
    (h12 : subsetOf s1 s2 = true) (h23 : subsetOf s2 s3 = true) :
    subsetOf s1 s3 = true := by
  rw [subsetOf_iff] at *
  intro x hx
  exact h23 x (h12 x hx)

theorem subsetOf_dedup_inter_left {α : Type} [DecidableEq α] (s1 s2 : List α) :
    subsetOf (dedup (setInter s1 s2)) s1 = true := by
  rw [subsetOf_iff]
  intro x hx
  rw [mem_dedup, mem_setInter] at hx
  exact hx.1

theorem subsetOf_dedup_inter_right {α : Type} [DecidableEq α] (s1 s2 : List α) :
    subsetOf (dedup (setInter s1 s2)) s2 = true := by
  rw [subsetOf_iff]
  intro x hx
  rw [mem_dedup, mem_setInter] at hx
  exact hx.2

theorem subsetOf_dedup_self {α : Type} [DecidableEq α] (s : List α) :
    subsetOf (dedup s) s = true := by
  rw [subsetOf_iff]
  intro x hx
  exact (mem_dedup x s).mp hx

theorem Visibility.le_refl (v : Visibility) : Visibility.le v v = true := by
  cases v with | mk inc ext =>
  unfold Visibility.le
  cases ext with
  | allPrin => rfl
  | finSet ps =>
    dsimp only
    cases inc <;> simp [subsetOf_refl]

theorem Visibility.le_trans {v1 v2 v3 : Visibility}
    (h12 : Visibility.le v1 v2 = true) (h23 : Visibility.le v2 v3 = true) :
    Visibility.le v1 v3 = true := by
  rcases v1 with ⟨b1, r1⟩
  rcases v2 with ⟨b2, r2⟩
  rcases v3 with ⟨b3, r3⟩
  unfold Visibility.le at *
  dsimp only at *
  cases r3 with
  | allPrin => cases r1 <;> rfl
  | finSet p3 =>
    cases r2 with
    | allPrin => simp at h23
    | finSet p2 =>
      cases r1 with
      | allPrin => simp at h12
      | finSet p1 =>
        simp only [Bool.and_eq_true] at h12 h23 ⊢
        refine ⟨?_, subsetOf_trans h12.2 h23.2⟩
        cases b1 <;> cases b2 <;> cases b3 <;> simp_all

theorem Visibility.le_meet_left (v1 v2 : Visibility) :
    Visibility.le (Visibility.meet v1 v2) v1 = true := by
  rcases v1 with ⟨b1, r1⟩
  rcases v2 with ⟨b2, r2⟩
  unfold Visibility.meet Visibility.norm Visibility.le
  cases r1 with
  | allPrin =>
    cases r2 <;> simp
  | finSet p1 =>
    cases r2 with
    | allPrin =>
      dsimp only
      cases b1 <;> simp [subsetOf_dedup_self]
    | finSet p2 =>
      dsimp only
      simp only [Bool.and_eq_true]
      refine ⟨by cases b1 <;> cases b2 <;> rfl, ?_⟩
      rw [subsetOf_iff]
      intro x hx
      rw [mem_setInter, mem_dedup] at hx
      exact hx.1

theorem Visibility.le_meet_right (v1 v2 : Visibility) :
    Visibility.le (Visibility.meet v1 v2) v2 = true := by
  rcases v1 with ⟨b1, r1⟩
  rcases v2 with ⟨b2, r2⟩
  unfold Visibility.meet Visibility.norm Visibility.le
  cases r1 with
  | allPrin =>
    cases r2 with
    | allPrin => rfl
    | finSet p2 =>
      dsimp only
      cases b2 <;> simp [subsetOf_dedup_self]
  | finSet p1 =>
    cases r2 with
    | allPrin => rfl
    | finSet p2 =>
      dsimp only
      simp only [Bool.and_eq_true]
      refine ⟨by cases b1 <;> cases b2 <;> rfl, ?_⟩
      rw [subsetOf_iff]
      intro x hx
      rw [mem_setInter, mem_dedup, mem_dedup] at hx
      exact hx.2

theorem mem_mapDom_of_mapLookup_some {κ ν : Type} [DecidableEq κ] {k : κ} {v : ν}
    {m : List (κ × ν)} (h : mapLookup k m = some v) : k ∈ mapDom m := by
  unfold mapDom
  rw [mem_dedup, List.mem_map]
  exact ⟨(k, v), mapLookup_some_mem h, rfl⟩

theorem CapMask.emitAskLe_iff (m1 m2 : List (NodeId × Visibility)) :
    CapMask.emitAskLe m1 m2 = true ↔
      ∀ v vis1, mapLookup v m1 = some vis1 →
        ∃ vis2, mapLookup v m2 = some vis2 ∧ Visibility.le vis1 vis2 = true := by
  unfold CapMask.emitAskLe
  rw [List.all_eq_true]
  constructor
  · intro hAll v vis1 h1
    have hDom : v ∈ mapDom m1 := mem_mapDom_of_mapLookup_some h1
    have hv := hAll v hDom
    rw [h1] at hv
    cases h2 : mapLookup v m2 with
    | none => rw [h2] at hv; simp at hv
    | some vis2 =>
      rw [h2] at hv
      exact ⟨vis2, rfl, hv⟩
  · intro hImp v _
    cases h1 : mapLookup v m1 with
    | none => rfl
    | some vis1 =>
      obtain ⟨vis2, h2, hle⟩ := hImp v vis1 h1
      rw [h2]
      exact hle

theorem mapLookup_emitAskMeet_some {m1 m2 : List (NodeId × Visibility)}
    {v : NodeId} {vis : Visibility}
    (h : mapLookup v (CapMask.emitAskMeet m1 m2) = some vis) :
    ∃ vis1 vis2, mapLookup v m1 = some vis1 ∧ mapLookup v m2 = some vis2 ∧
      vis = Visibility.meet vis1 vis2 := by
  unfold CapMask.emitAskMeet at h
  generalize mapDom m1 = ks at h
  induction ks with
  | nil => simp [mapLookup] at h
  | cons k rest ih =>
    simp only [List.foldr_cons] at h
    by_cases hvk : v = k
    · subst hvk
      cases h1 : mapLookup v m1 with
      | none =>
        simp only [h1] at h
        obtain ⟨vis1, _, hv1, _⟩ := ih h
        rw [h1] at hv1; cases hv1
      | some vis1 =>
        cases h2 : mapLookup v m2 with
        | none =>
          simp only [h1, h2] at h
          obtain ⟨_, vis2, _, hv2, _⟩ := ih h
          rw [h2] at hv2; cases hv2
        | some vis2 =>
          simp only [h1, h2, mapLookup_set_self] at h
          injection h with hEq
          exact ⟨vis1, vis2, rfl, rfl, hEq.symm⟩
    · cases h1 : mapLookup k m1 with
      | none =>
        simp only [h1] at h
        exact ih h
      | some vis1 =>
        cases h2 : mapLookup k m2 with
        | none =>
          simp only [h1, h2] at h
          exact ih h
        | some vis2 =>
          simp only [h1, h2, mapLookup_set_ne hvk] at h
          exact ih h

theorem CapMask.emitAskLe_refl (m : List (NodeId × Visibility)) :
    CapMask.emitAskLe m m = true := by
  rw [CapMask.emitAskLe_iff]
  intro v vis1 h1
  exact ⟨vis1, h1, Visibility.le_refl vis1⟩

theorem CapMask.emitAskLe_trans {m1 m2 m3 : List (NodeId × Visibility)}
    (h12 : CapMask.emitAskLe m1 m2 = true) (h23 : CapMask.emitAskLe m2 m3 = true) :
    CapMask.emitAskLe m1 m3 = true := by
  rw [CapMask.emitAskLe_iff] at *
  intro v vis1 h1
  obtain ⟨vis2, h2, hle12⟩ := h12 v vis1 h1
  obtain ⟨vis3, h3, hle23⟩ := h23 v vis2 h2
  exact ⟨vis3, h3, Visibility.le_trans hle12 hle23⟩

theorem CapMask.emitAskLe_meet_left (m1 m2 : List (NodeId × Visibility)) :
    CapMask.emitAskLe (CapMask.emitAskMeet m1 m2) m1 = true := by
  rw [CapMask.emitAskLe_iff]
  intro v vis h
  obtain ⟨vis1, vis2, h1, _, rfl⟩ := mapLookup_emitAskMeet_some h
  exact ⟨vis1, h1, Visibility.le_meet_left vis1 vis2⟩

theorem CapMask.emitAskLe_meet_right (m1 m2 : List (NodeId × Visibility)) :
    CapMask.emitAskLe (CapMask.emitAskMeet m1 m2) m2 = true := by
  rw [CapMask.emitAskLe_iff]
  intro v vis h
  obtain ⟨vis1, vis2, _, h2, rfl⟩ := mapLookup_emitAskMeet_some h
  exact ⟨vis2, h2, Visibility.le_meet_right vis1 vis2⟩

/- @tracks M30 -> [C2, C3, P6, P8, P15, P28, P29] -/
theorem CapMask.le_refl (c : CapMask) : CapMask.le c c = true := by
  unfold CapMask.le
  simp [subsetOf_refl, CapMask.emitAskLe_refl]

/- @tracks M30 -> [C2, C3, P6, P8, P15, P28, P29] -/
theorem CapMask.le_trans {c1 c2 c3 : CapMask}
    (h12 : CapMask.le c1 c2 = true) (h23 : CapMask.le c2 c3 = true) :
    CapMask.le c1 c3 = true := by
  unfold CapMask.le at *
  simp only [Bool.and_eq_true] at h12 h23 ⊢
  rcases h12 with ⟨⟨⟨⟨⟨⟨⟨r12, w12⟩, e12⟩, x12⟩, d12⟩, del12⟩, m12⟩, t12⟩
  rcases h23 with ⟨⟨⟨⟨⟨⟨⟨r23, w23⟩, e23⟩, x23⟩, d23⟩, del23⟩, m23⟩, t23⟩
  exact ⟨⟨⟨⟨⟨⟨⟨subsetOf_trans r12 r23, subsetOf_trans w12 w23⟩,
    CapMask.emitAskLe_trans e12 e23⟩, subsetOf_trans x12 x23⟩,
    subsetOf_trans d12 d23⟩, subsetOf_trans del12 del23⟩,
    subsetOf_trans m12 m23⟩, subsetOf_trans t12 t23⟩

/- @tracks M30 -> [C2, C3, P6, P8, P15, P28, P29] -/
theorem CapMask.le_meet_left (c1 c2 : CapMask) :
    CapMask.le (CapMask.meet c1 c2) c1 = true := by
  unfold CapMask.le CapMask.meet
  simp [subsetOf_dedup_inter_left, CapMask.emitAskLe_meet_left]

/- @tracks M30 -> [C2, C3, P6, P8, P15, P28, P29] -/
theorem CapMask.le_meet_right (c1 c2 : CapMask) :
    CapMask.le (CapMask.meet c1 c2) c2 = true := by
  unfold CapMask.le CapMask.meet
  simp [subsetOf_dedup_inter_right, CapMask.emitAskLe_meet_right]

/-! ## 2. Structural Lemmas on `evalChain`, `collectActiveLinkCores`, Agent Nonces, & Link Placement -/

theorem evalChain_checkLinks_attenuation (M : MatState) (α : ActorId)
    (sst : ScopeLocalState) (clk : Nat)
    (prevDelegatee : ActorId) (isFirst : Bool) (cAcc : CapMask) (eAcc : Nat)
    (links : List DelegationId) {cEff : CapMask} {eMin : Nat}
    (h : evalChain.checkLinks M α sst clk prevDelegatee isFirst cAcc eAcc links = some (cEff, eMin)) :
    CapMask.le cEff cAcc = true ∧
    eAcc ≤ eMin ∧
    (∀ lid ∈ links, ∃ lc sl,
      M.findLinkCore lid = some lc ∧
      mapLookup lid sst.linkSlices = some sl ∧
      CapMask.le cEff sl.mask = true ∧
      sliceWatermark sl ≤ eMin ∧
      lc.globalRevoked = false ∧
      sl.revokedOnScope = false ∧
      withinBound (clk + 1) lc.leaseExpiry = true ∧
      (∀ b, lc.persistence = .maxTriggers b → lc.triggersUsed < b)) := by
  induction links generalizing prevDelegatee isFirst cAcc eAcc with
  | nil =>
    unfold evalChain.checkLinks at h
    obtain ⟨_, hSome⟩ := ite_some_none_eq_some h
    injection hSome with hPair
    injection hPair with hc he
    subst hc he
    exact ⟨CapMask.le_refl cAcc, Nat.le_refl eAcc, fun _ hMem => by cases hMem⟩
  | cons lid rest ih =>
    unfold evalChain.checkLinks at h
    cases hLC : M.findLinkCore lid with
    | none => simp [hLC] at h
    | some lc =>
      cases hSL : mapLookup lid sst.linkSlices with
      | none => simp [hLC, hSL] at h
      | some sl =>
        simp only [hLC, hSL] at h
        obtain ⟨hGuards, hRec⟩ := ite_some_none_eq_some h
        obtain ⟨hLeMeet, hMaxLe, hRest⟩ := ih _ _ _ _ hRec
        have hEffLeAcc : CapMask.le cEff cAcc = true :=
          CapMask.le_trans hLeMeet (CapMask.le_meet_left cAcc sl.mask)
        have hEffLeSl : CapMask.le cEff sl.mask = true :=
          CapMask.le_trans hLeMeet (CapMask.le_meet_right cAcc sl.mask)
        have hAccLe : eAcc ≤ eMin := Nat.le_trans (Nat.le_max_left eAcc (sliceWatermark sl)) hMaxLe
        have hSlLe : sliceWatermark sl ≤ eMin :=
          Nat.le_trans (Nat.le_max_right eAcc (sliceWatermark sl)) hMaxLe
        simp only [Bool.and_eq_true, Bool.not_eq_true'] at hGuards
        rcases hGuards with ⟨⟨⟨⟨⟨_, _⟩, hNotGlob⟩, hNotScope⟩, hLease⟩, hTrig⟩
        have hTrigProp : ∀ b, lc.persistence = .maxTriggers b → lc.triggersUsed < b := by
          intro b hPers
          rw [hPers] at hTrig
          exact of_decide_eq_true hTrig
        refine ⟨hEffLeAcc, hAccLe, ?_⟩
        intro lid0 hMem0
        cases List.mem_cons.mp hMem0 with
        | inl hEq =>
          subst hEq
          exact ⟨lc, sl, hLC, hSL, hEffLeSl, hSlLe, hNotGlob, hNotScope, hLease, hTrigProp⟩
        | inr hTail =>
          exact hRest lid0 hTail

/-- Causal parent-link provenance along any accepted `evalChain` (`P8.3`):
    the root link has `parentLinkId? = none`, and every sub-delegated hop `lid :: nextId :: _`
    satisfies `lc.canSubdelegate = true` and `lcNext.parentLinkId? = some lid`. -/
theorem evalChain_parentLink_provenance {cfg : Config} {M : MatState}
    {α : ActorId} {firstId : DelegationId} {rest : List DelegationId} {σ : ScopeId}
    {p0 : PrincipalId} {cEff : CapMask} {eMin : Nat}
    (hEval : evalChain cfg M α (firstId :: rest) σ = some (p0, cEff, eMin)) :
    (∃ fc, M.findLinkCore firstId = some fc ∧ fc.delegator = .root p0 ∧ fc.parentLinkId? = none) ∧
    (∀ pre lid nextId suf, firstId :: rest = pre ++ lid :: nextId :: suf →
      ∃ lc lcNext, M.findLinkCore lid = some lc ∧ M.findLinkCore nextId = some lcNext ∧
        lc.canSubdelegate = true ∧ lcNext.parentLinkId? = some lid) := by
  unfold evalChain at hEval
  obtain ⟨_, hEval⟩ := ite_none_eq_some hEval
  cases hSc : M.scopeState σ with
  | none => rw [hSc] at hEval; simp at hEval
  | some sst =>
    rw [hSc] at hEval; dsimp only at hEval
    cases hFC : M.findLinkCore firstId with
    | none => rw [hFC] at hEval; simp at hEval
    | some fc =>
      rw [hFC] at hEval; dsimp only at hEval
      cases hDel : fc.delegator with
      | agent _ => rw [hDel] at hEval; simp at hEval
      | root pRoot =>
        rw [hDel] at hEval; dsimp only at hEval
        cases hChk : evalChain.checkLinks M α sst (M.clock cfg) (.root pRoot) true
            (rootAuthOnScope cfg M pRoot σ) 0 (firstId :: rest) with
        | none => rw [hChk] at hEval; simp at hEval
        | some pair =>
          rcases pair with ⟨cOut, eOut⟩
          rw [hChk] at hEval; dsimp only at hEval
          injection hEval with hTri
          injection hTri with hpEq _
          subst hpEq
          have hHeadNone : fc.parentLinkId? = none := by
            have hChk0 := hChk
            unfold evalChain.checkLinks at hChk0
            rw [hFC] at hChk0
            cases hSL0 : mapLookup firstId sst.linkSlices with
            | none => rw [hSL0] at hChk0; simp at hChk0
            | some sl0 =>
              rw [hSL0] at hChk0; dsimp only at hChk0
              obtain ⟨hG0, _⟩ := ite_some_none_eq_some hChk0
              simp only [Bool.and_eq_true, ↓reduceIte, Option.isNone_iff_eq_none] at hG0
              exact hG0.1.1.1.1.1
          have hAdj : ∀ (links : List DelegationId) prev isF cA eA,
              evalChain.checkLinks M α sst (M.clock cfg) prev isF cA eA links = some (cOut, eOut) →
              ∀ pre lid nextId suf, links = pre ++ lid :: nextId :: suf →
                ∃ lc lcNext, M.findLinkCore lid = some lc ∧ M.findLinkCore nextId = some lcNext ∧
                  lc.canSubdelegate = true ∧ lcNext.parentLinkId? = some lid := by
            intro links
            induction links with
            | nil =>
              intro _ _ _ _ _ pre _ _ _ hEq
              cases pre <;> simp at hEq
            | cons hd tl ih =>
              intro prev isF cA eA hC pre lid nextId suf hEq
              unfold evalChain.checkLinks at hC
              cases hL : M.findLinkCore hd with
              | none => simp [hL] at hC
              | some lc =>
                cases hS : mapLookup hd sst.linkSlices with
                | none => simp [hL, hS] at hC
                | some sl =>
                  simp only [hL, hS] at hC
                  obtain ⟨hG, hRec⟩ := ite_some_none_eq_some hC
                  cases pre with
                  | nil =>
                    simp only [List.nil_append, List.cons.injEq] at hEq
                    rcases hEq with ⟨rfl, rfl⟩
                    simp only [Bool.and_eq_true] at hG
                    have hSub := hG.1.1.1.1.2
                    cases hLN : M.findLinkCore nextId with
                    | none => rw [hLN] at hSub; simp at hSub
                    | some lcNext =>
                      rw [hLN] at hSub
                      simp only [beq_iff_eq] at hSub
                      exact ⟨lc, lcNext, hL, rfl, hSub.1, hSub.2⟩
                  | cons pHd pTl =>
                    simp only [List.cons_append, List.cons.injEq] at hEq
                    exact ih _ _ _ _ hRec pTl lid nextId suf hEq.2
          exact ⟨⟨fc, rfl, hDel, hHeadNone⟩, hAdj (firstId :: rest) _ _ _ _ hChk⟩

theorem collectActiveLinkCores_iff (cfg : Config) (M : MatState) (chain : List DelegationId) :
    (∃ lcs, collectActiveLinkCores cfg M chain = some lcs) ↔
      (∀ lid ∈ chain, ∃ lc, M.findLinkCore lid = some lc ∧
        lc.globalRevoked = false ∧
        withinBound (M.clock cfg + 1) lc.leaseExpiry = true ∧
        (∀ b, lc.persistence = .maxTriggers b → lc.triggersUsed < b)) := by
  induction chain with
  | nil =>
    simp [collectActiveLinkCores]
  | cons lid rest ih =>
    have hCons : collectActiveLinkCores cfg M (lid :: rest) =
        match collectActiveLinkCores cfg M rest, M.findLinkCore lid with
        | some acc, some lc =>
          let trigOk := match lc.persistence with
            | .maxTriggers b => decide (lc.triggersUsed < b)
            | .standingUntilRevoked => true
          if (!lc.globalRevoked) && withinBound (M.clock cfg + 1) lc.leaseExpiry && trigOk then
            some (lc :: acc)
          else none
        | _, _ => none := rfl
    rw [hCons]
    constructor
    · intro ⟨lcs, hSome⟩
      cases hRest : collectActiveLinkCores cfg M rest with
      | none => simp [hRest] at hSome
      | some acc =>
        cases hLC : M.findLinkCore lid with
        | none => simp [hRest, hLC] at hSome
        | some lc =>
          simp only [hRest, hLC] at hSome
          obtain ⟨hG, _⟩ := ite_some_none_eq_some hSome
          simp only [Bool.and_eq_true, Bool.not_eq_true'] at hG
          rcases hG with ⟨⟨hNG, hWB⟩, hTr⟩
          have hRestProp := ih.mp ⟨acc, hRest⟩
          intro lid0 hMem0
          cases List.mem_cons.mp hMem0 with
          | inl hEq =>
            subst hEq
            refine ⟨lc, hLC, hNG, hWB, ?_⟩
            intro b hP; rw [hP] at hTr; exact of_decide_eq_true hTr
          | inr hTl => exact hRestProp lid0 hTl
    · intro hAll
      have hHead := hAll lid (List.Mem.head rest)
      obtain ⟨lc, hLC, hNG, hWB, hTrP⟩ := hHead
      obtain ⟨acc, hRest⟩ := ih.mpr (fun lid0 hTl => hAll lid0 (List.Mem.tail _ hTl))
      rw [hRest, hLC]
      have hTr : (match lc.persistence with
          | .maxTriggers b => decide (lc.triggersUsed < b)
          | .standingUntilRevoked => true) = true := by
        cases hP : lc.persistence with
        | standingUntilRevoked => rfl
        | maxTriggers b => exact decide_eq_true (hTrP b hP)
      simp [hNG, hWB, hTr]

theorem collectActiveLinkCores_none_of_exhausted (cfg : Config) (M : MatState)
    (chain : List DelegationId) {lid : DelegationId} {lc : LinkCore} {b : Nat}
    (hMem : lid ∈ chain) (hLC : M.findLinkCore lid = some lc)
    (hPers : lc.persistence = .maxTriggers b) (hExh : lc.triggersUsed ≥ b) :
    collectActiveLinkCores cfg M chain = none := by
  cases hOut : collectActiveLinkCores cfg M chain with
  | none => rfl
  | some lcs =>
    exfalso
    have hAll := (collectActiveLinkCores_iff cfg M chain).mp ⟨lcs, hOut⟩
    obtain ⟨lc', hLC', _, _, hLtP⟩ := hAll lid hMem
    rw [hLC] at hLC'
    injection hLC' with hEq
    subst hEq
    have hLt := hLtP b hPers
    omega

def PreservesAgentNonceEvent (ev : CommittedEvent) : Prop :=
  (∀ s a pk, ev ≠ .evRegisterAgent s a pk) ∧
  (∀ s a, ev ≠ .evIncAgentNonce s a)

theorem not_bool_eq_false {b : Bool} (h : (!b) = false) : b = true := by
  cases b <;> simp_all

theorem ite_none_left_eq_none {α : Type} {c : Bool} {x : Option α}
    (h : x = none) : (if c then none else x) = none := by
  cases c <;> simp [h]

theorem applyLocal_preserves_agentNonce (cfg : Config) (ℓ : LogId) (st : StreamState)
    (ev : CommittedEvent) (hEv : PreservesAgentNonceEvent ev) (a : AgentId) {ast : AgentLocalState}
    (hAst : mapLookup a st.agents = some ast) :
    ∃ ast', mapLookup a (applyLocal cfg ℓ st ev).agents = some ast' ∧
      ast'.agentNonce = ast.agentNonce := by
  rcases hEv with ⟨hNoReg, hNoInc⟩
  unfold applyLocal
  split
  · exact ⟨ast, hAst, rfl⟩
  · cases ev with
    | evRegisterAgent s a' pk' => exfalso; exact hNoReg s a' pk' rfl
    | evIncAgentNonce s a' => exfalso; exact hNoInc s a' rfl
    | evAddAgentFuel s aT delta =>
      dsimp only
      cases hT : mapLookup aT st.agents with
      | none => exact ⟨ast, hAst, rfl⟩
      | some astT =>
        by_cases hA : a = aT
        · subst hA
          rw [hAst] at hT; injection hT with hE; subst hE
          exact ⟨_, mapLookup_set_self a _ _, rfl⟩
        · rw [mapLookup_set_ne hA]
          exact ⟨ast, hAst, rfl⟩
    | evSpendAgentFuel s aT cost =>
      dsimp only
      cases hT : mapLookup aT st.agents with
      | none => exact ⟨ast, hAst, rfl⟩
      | some astT =>
        by_cases hA : a = aT
        · subst hA
          rw [hAst] at hT; injection hT with hE; subst hE
          exact ⟨_, mapLookup_set_self a _ _, rfl⟩
        · rw [mapLookup_set_ne hA]
          exact ⟨ast, hAst, rfl⟩
    | evLinkCoreCreated s del core =>
      cases del with
      | root p =>
        dsimp only
        cases mapLookup p st.prins <;> exact ⟨ast, hAst, rfl⟩
      | agent aT =>
        dsimp only
        cases hT : mapLookup aT st.agents with
        | none => exact ⟨ast, hAst, rfl⟩
        | some astT =>
          by_cases hA : a = aT
          · subst hA
            rw [hAst] at hT; injection hT with hE; subst hE
            exact ⟨_, mapLookup_set_self a _ _, rfl⟩
          · rw [mapLookup_set_ne hA]
            exact ⟨ast, hAst, rfl⟩
    | evLinkTriggerInc s del linkId =>
      cases del with
      | root p =>
        dsimp only
        cases mapLookup p st.prins with
        | none => dsimp only; exact ⟨ast, hAst, rfl⟩
        | some pst =>
          dsimp only
          cases mapLookup linkId pst.heldLinks <;> (dsimp only; exact ⟨ast, hAst, rfl⟩)
      | agent aT =>
        dsimp only
        cases hT : mapLookup aT st.agents with
        | none => dsimp only; exact ⟨ast, hAst, rfl⟩
        | some astT =>
          dsimp only
          cases mapLookup linkId astT.heldLinks with
          | none => dsimp only; exact ⟨ast, hAst, rfl⟩
          | some lc =>
            dsimp only
            by_cases hA : a = aT
            · subst hA
              rw [hAst] at hT; injection hT with hE; subst hE
              exact ⟨_, mapLookup_set_self a _ _, rfl⟩
            · rw [mapLookup_set_ne hA]
              exact ⟨ast, hAst, rfl⟩
    | evLinkGlobalRevoked s del linkId =>
      cases del with
      | root p =>
        dsimp only
        cases mapLookup p st.prins with
        | none => dsimp only; exact ⟨ast, hAst, rfl⟩
        | some pst =>
          dsimp only
          cases mapLookup linkId pst.heldLinks <;> (dsimp only; exact ⟨ast, hAst, rfl⟩)
      | agent aT =>
        dsimp only
        cases hT : mapLookup aT st.agents with
        | none => dsimp only; exact ⟨ast, hAst, rfl⟩
        | some astT =>
          dsimp only
          cases mapLookup linkId astT.heldLinks with
          | none => dsimp only; exact ⟨ast, hAst, rfl⟩
          | some lc =>
            dsimp only
            by_cases hA : a = aT
            · subst hA
              rw [hAst] at hT; injection hT with hE; subst hE
              exact ⟨_, mapLookup_set_self a _ _, rfl⟩
            · rw [mapLookup_set_ne hA]
              exact ⟨ast, hAst, rfl⟩
    | _ =>
      dsimp only
      repeat (first | exact ⟨ast, hAst, rfl⟩ | split)

theorem applyGlobal_preserves_agentNonce (cfg : Config) (M : MatState) (ev : CommittedEvent)
    (hEv : PreservesAgentNonceEvent ev) (a : AgentId) {ast : AgentLocalState}
    (hAst : M.agentState cfg a = some ast) :
    ∃ ast', (applyGlobal cfg M (eventStream ev, ev)).agentState cfg a = some ast' ∧
      ast'.agentNonce = ast.agentNonce := by
  unfold MatState.agentState at hAst ⊢
  dsimp only [applyGlobal]
  by_cases hEq : agentLog a = eventStream ev
  · rw [hEq, localAt_streamMapSet_self]
    rw [hEq] at hAst
    exact applyLocal_preserves_agentNonce cfg (eventStream ev) (localAt cfg M (eventStream ev)) ev hEv a hAst
  · rw [localAt_streamMapSet_ne cfg M.streams hEq]
    exact ⟨ast, hAst, rfl⟩

theorem foldPreservesAgentNonce (cfg : Config) (M : MatState) (evs : List CommittedEvent)
    (hAll : ∀ e ∈ evs, PreservesAgentNonceEvent e) (a : AgentId) {ast : AgentLocalState}
    (hAst : M.agentState cfg a = some ast) :
    ∃ ast', ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M).agentState cfg a = some ast' ∧
      ast'.agentNonce = ast.agentNonce := by
  induction evs generalizing M ast with
  | nil => exact ⟨ast, hAst, rfl⟩
  | cons ev rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    obtain ⟨ast1, hAst1, hEq1⟩ :=
      applyGlobal_preserves_agentNonce cfg M ev (hAll ev (List.Mem.head rest)) a hAst
    obtain ⟨ast2, hAst2, hEq2⟩ :=
      ih _ (fun e he => hAll e (List.Mem.tail _ he)) hAst1
    exact ⟨ast2, hAst2, hEq2.trans hEq1⟩

theorem emitWatchEventsForWrite_preservesAgentNonce (cfg : Config) (M : MatState)
    (σSrc : ScopeId) (kSrc : SymbolKey) (eWrite : Nat) (origin : HopOrigin) :
    ∀ ev ∈ emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin, PreservesAgentNonceEvent ev := by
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
        (∀ e ∈ acc, PreservesAgentNonceEvent e) →
        ∀ ev ∈ (subs.foldl stepFn (acc, seq)).1, PreservesAgentNonceEvent ev by
      exact this _ [] sstSrc.nextWatchSeq (fun _ h => by cases h)
    intro subs
    induction subs with
    | nil => intro acc _ hAcc; exact hAcc
    | cons hd tl ih =>
      rcases hd with ⟨_, sub⟩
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
        | inr hNew =>
          simp only [List.mem_singleton] at hNew
          subst hNew
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
      · have hCondF := Bool.eq_false_iff.mpr hCond
        simp only [hCondF, Bool.false_eq_true, ↓reduceIte]
        exact ih acc seq hAcc

theorem foldCreateDelegationSlices_preservesAgentNonce {cfg : Config} {M : MatState}
    {caller : ActorId} {capAtScope : ScopeId → Option CapMask} {reactiveTaint? : Option ScopeId}
    {linkId : DelegationId} {entries : List (ScopeId × (CapMask × GrantHistoryMode))}
    {sliceEvs : List CommittedEvent} {domScopes : List ScopeId}
    (h : foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId entries =
      some (sliceEvs, domScopes)) :
    ∀ e ∈ sliceEvs, PreservesAgentNonceEvent e := by
  induction entries generalizing sliceEvs domScopes with
  | nil =>
    simp [foldCreateDelegationSlices] at h
    rcases h with ⟨rfl, _⟩
    intro _ he; cases he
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
          obtain ⟨_, h⟩ := ite_some_none_eq_some h
          injection h with hP; injection hP with h1 _; subst h1
          intro e he
          cases List.mem_cons.mp he with
          | inl hH =>
            subst hH
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
          | inr hT => exact ih hRec e hT

theorem execCoreOp_nonDirect_preservesAgentNonce {s : State} {caller : ActorId}
    {rootPrin : PrincipalId} {chain? : Option (List DelegationId)}
    {capAtScope : ScopeId → Option CapMask} {scopeRecNode? : Option NodeId}
    {reactiveTaint? : Option ScopeId} {hopOrigin : HopOrigin} {op : CoreOp}
    {evs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s caller rootPrin chain? capAtScope false scopeRecNode? reactiveTaint? hopOrigin op =
      some (evs, extra)) :
    ∀ e ∈ evs, PreservesAgentNonceEvent e := by
  have hSingle : ∀ {e0 : CommittedEvent},
      PreservesAgentNonceEvent e0 → ∀ e ∈ [e0], PreservesAgentNonceEvent e := by
    intro e0 h0 e he; simp only [List.mem_singleton] at he; subst he; exact h0
  cases op with
  | opUpdateAuthBinding _ => simp [execCoreOp] at hExec
  | opRecoverPrincipal _ _ => simp [execCoreOp] at hExec
  | opRegisterAgent _ _ => simp [execCoreOp] at hExec
  | opAllocateFuel _ _ => simp [execCoreOp] at hExec
  | opCreateNode _ _ _ _ _ _ _ _ _ _ => simp [execCoreOp] at hExec
  | opRevokeDelegation _ _ => simp [execCoreOp] at hExec
  | opClarifyInbound _ _ _ _ _ => simp [execCoreOp] at hExec
  | opApprovePromotion _ _ _ => simp [execCoreOp] at hExec
  | opSplitFuelToSubAgent aChild fSub =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases caller with
    | root _ => simp at hExec
    | agent _ =>
      dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opRotateRecoveryAnchors v newAnchors possSigs =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases h1 : s.mat.nodeState v <;> simp only [h1] at hExec
    · contradiction
    · rename_i nst
      cases h2 : capAtScope nst.expScope <;> simp only [h2] at hExec
      · contradiction
      · obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opRecoverNode v newAdmins resetVis =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases h1 : s.mat.nodeState v <;> simp only [h1] at hExec
    · contradiction
    · rename_i nst
      cases h2 : s.mat.scopeState nst.privScope <;>
      cases h3 : s.mat.scopeState nst.expScope <;>
      cases h4 : s.mat.scopeState nst.inbScope <;>
      simp only [h2, h3, h4] at hExec <;> try contradiction
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      intro e he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
      rcases he with rfl | rfl | rfl <;>
      exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opWriteData σ k val =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases h1 : s.mat.scopeState σ <;> cases h2 : capAtScope σ <;>
      simp only [h1, h2] at hExec <;> try contradiction
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    intro e he
    cases List.mem_cons.mp he with
    | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
    | inr hT => exact emitWatchEventsForWrite_preservesAgentNonce _ _ _ _ _ _ e hT
  | opStoreArtifact σ art =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases h1 : s.mat.scopeState σ <;> cases h2 : capAtScope σ <;>
      simp only [h1, h2] at hExec <;> try contradiction
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opSetOverlay σ k cell =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases h1 : s.mat.scopeState σ <;> cases h2 : capAtScope σ <;>
      simp only [h1, h2] at hExec <;> try contradiction
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases cell with
    | localValue d =>
      dsimp only at hExec
      cases h3 : lookupReadableArtifact s.cfg s.mat caller chain? d <;> simp only [h3] at hExec
      · contradiction
      · injection hExec with hP; injection hP with hEvs _; subst hEvs
        intro e he
        cases List.mem_cons.mp he with
        | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
        | inr hT => exact emitWatchEventsForWrite_preservesAgentNonce _ _ _ _ _ _ e hT
    | inherit =>
      dsimp only at hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      intro e he
      cases List.mem_cons.mp he with
      | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
      | inr hT => exact emitWatchEventsForWrite_preservesAgentNonce _ _ _ _ _ _ e hT
    | suppress =>
      dsimp only at hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      intro e he
      cases List.mem_cons.mp he with
      | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
      | inr hT => exact emitWatchEventsForWrite_preservesAgentNonce _ _ _ _ _ _ e hT
  | opUnoverride σ k =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases h1 : s.mat.scopeState σ <;> cases h2 : capAtScope σ <;>
      simp only [h1, h2] at hExec <;> try contradiction
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    intro e he
    cases List.mem_cons.mp he with
    | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
    | inr hT => exact emitWatchEventsForWrite_preservesAgentNonce _ _ _ _ _ _ e hT
  | opPublishChannel v ch cursor =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases h1 : s.mat.nodeState v <;> simp only [h1] at hExec
    · contradiction
    · rename_i nst
      cases h2 : s.mat.scopeState nst.expScope <;> cases h3 : capAtScope nst.expScope <;>
        simp only [h2, h3] at hExec <;> try contradiction
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opSetDeps v newDeps =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases h1 : s.mat.nodeState v <;> simp only [h1] at hExec
    · contradiction
    · rename_i nst
      cases h2 : s.mat.scopeState nst.expScope <;> cases h3 : capAtScope nst.expScope <;>
        simp only [h2, h3] at hExec <;> try contradiction
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opManagePolicy σ patch =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases h1 : s.mat.scopeState σ <;> cases h2 : capAtScope σ <;>
      simp only [h1, h2] at hExec <;> try contradiction
    rename_i sst _
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases patch with
    | setEnrollPolicy pol =>
      dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      intro e he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
      rcases he with rfl | rfl <;>
      exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
    | setCascadeSteps newCS =>
      dsimp only at hExec
      cases hN : s.mat.nodeState sst.owner <;> simp only [hN] at hExec
      · contradiction
      · rename_i nst
        cases hS1 : s.mat.scopeState nst.privScope <;>
        cases hS2 : s.mat.scopeState nst.expScope <;>
        cases hS3 : s.mat.scopeState nst.inbScope <;>
        cases hC1 : capAtScope nst.privScope <;>
        cases hC2 : capAtScope nst.expScope <;>
        cases hC3 : capAtScope nst.inbScope <;>
        simp only [hS1, hS2, hS3, hC1, hC2, hC3] at hExec <;> try contradiction
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        intro e he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
        rcases he with rfl | rfl | rfl <;>
        exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
    | _ =>
      dsimp only at hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opCreateDelegation spec =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSl : foldCreateDelegationSlices s.cfg s.mat caller capAtScope reactiveTaint? spec.id spec.scopeCapMap with
    | none => rw [hSl] at hExec; simp at hExec
    | some pair =>
      rcases pair with ⟨sliceEvs, domScopes⟩
      rw [hSl] at hExec; dsimp only at hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      intro e he
      cases List.mem_cons.mp he with
      | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
      | inr hT => exact foldCreateDelegationSlices_preservesAgentNonce hSl e hT
  | opBeginInvoke invId σHost dArt hReq fAlloc argVals argTaints =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases h1 : s.mat.scopeState σHost <;> cases h2 : capAtScope σHost <;>
      cases h3 : lookupReadableArtifact s.cfg s.mat caller chain? dArt <;>
      simp only [h1, h2, h3] at hExec <;> try contradiction
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opEndInvoke invId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases h1 : s.mat.findOpenFrame invId <;> simp only [h1] at hExec
    · contradiction
    · rename_i tr; rcases tr with ⟨_, _, _⟩
      dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opRequestExternalIO reqId σDst prim params =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases h1 : s.mat.scopeState σDst <;> cases h2 : capAtScope σDst <;>
      simp only [h1, h2] at hExec <;> try contradiction
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opSubmitInbound vTgt reqId reqPrims payload dsh visAskRaw allowFwd =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases h1 : s.mat.nodeState vTgt <;> simp only [h1] at hExec
    · contradiction
    · rename_i nstTgt
      cases h2 : s.mat.scopeState nstTgt.inbScope <;> simp only [h2] at hExec
      · contradiction
      · split at hExec <;> try contradiction
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opForwardInbound vMid pQSender origId vUp newId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases h1 : s.mat.nodeState vMid <;> cases h2 : s.mat.nodeState vUp <;>
      simp only [h1, h2] at hExec <;> try contradiction
    rename_i nstMid nstUp
    cases h3 : s.mat.scopeState nstMid.inbScope <;>
    cases h4 : s.mat.scopeState nstMid.expScope <;>
    cases h5 : s.mat.scopeState nstUp.inbScope <;>
    cases h6 : capAtScope nstMid.inbScope <;>
      simp only [h3, h4, h5, h6] at hExec <;> try contradiction
    split at hExec <;> try contradiction
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opTriageInbound vTgt pQSender reqId triClass closeFlag =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases h1 : s.mat.nodeState vTgt <;> simp only [h1] at hExec
    · contradiction
    · rename_i nstTgt
      cases h2 : s.mat.scopeState nstTgt.inbScope <;> cases h3 : capAtScope nstTgt.inbScope <;>
        simp only [h2, h3] at hExec <;> try contradiction
      rename_i sstInb _
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      cases h4 : mapLookup (pQSender, reqId) sstInb.inbox <;> simp only [h4] at hExec
      · contradiction
      · obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        intro e he
        cases List.mem_cons.mp he with
        | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
        | inr hT => exact emitWatchEventsForWrite_preservesAgentNonce _ _ _ _ _ _ e hT
  | opProposePromotion vTgt propId bundle =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases h1 : s.mat.nodeState vTgt <;> simp only [h1] at hExec
    · contradiction
    · rename_i nstTgt
      cases h2 : s.mat.scopeState nstTgt.expScope <;> cases h3 : capAtScope nstTgt.inbScope <;>
        simp only [h2, h3] at hExec <;> try contradiction
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opRecordPromoCheck vTgt propId expectedBundle chk =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases h1 : s.mat.nodeState vTgt <;> simp only [h1] at hExec
    · contradiction
    · rename_i nstTgt
      cases h2 : s.mat.scopeState nstTgt.expScope <;> cases h3 : capAtScope nstTgt.expScope <;>
        simp only [h2, h3] at hExec <;> try contradiction
      rename_i sstExp _
      cases h4 : mapLookup propId sstExp.proposals <;> simp only [h4] at hExec
      · contradiction
      · obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opCommitPromotion vTgt propId payloads =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases h1 : s.mat.nodeState vTgt <;> simp only [h1] at hExec
    · contradiction
    · rename_i nstTgt
      cases h2 : s.mat.scopeState nstTgt.expScope <;> cases h3 : capAtScope nstTgt.expScope <;>
        simp only [h2, h3] at hExec <;> try contradiction
      rename_i sstExp _
      cases h4 : mapLookup propId sstExp.proposals <;> simp only [h4] at hExec
      · contradiction
      · rename_i prop
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        cases h5 : transClosure s.cfg s.mat vTgt caller chain? prop.bundle payloads <;> simp only [h5] at hExec
        · contradiction
        · rename_i tcPair; rcases tcPair with ⟨_, _⟩
          dsimp only at hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro e he
          cases List.mem_cons.mp he with
          | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
          | inr hT =>
            rw [List.mem_flatMap] at hT
            obtain ⟨⟨kB, _⟩, _, hW⟩ := hT
            exact emitWatchEventsForWrite_preservesAgentNonce _ _ _ _ _ _ e hW
  | opSubscribeWatch subId agent vWatch watchChain σSrc kSrc =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases h1 : s.mat.nodeState vWatch <;> cases h2 : s.mat.scopeState σSrc <;>
      simp only [h1, h2] at hExec <;> try contradiction
    rename_i nstWatch _
    cases h3 : capAtScope nstWatch.privScope <;> simp only [h3] at hExec
    · contradiction
    · obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
  | opUnsubscribeWatch σSrc subId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases h1 : s.mat.scopeState σSrc <;> cases h2 : capAtScope σSrc <;>
      simp only [h1, h2] at hExec <;> try contradiction
    rename_i sstSrc _
    cases h3 : mapLookup subId sstSrc.watchSubs <;> simp only [h3] at hExec
    · contradiction
    · obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      exact hSingle ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩

theorem applyGlobal_evIncAgentNonce (cfg : Config) (M : MatState) (a : AgentId)
    {stAg : StreamState} {ast : AgentLocalState}
    (hStA : mapLookup (agentLog a) M.streams = some stAg)
    (hAst : mapLookup a stAg.agents = some ast) :
    (applyGlobal cfg M (agentLog a, .evIncAgentNonce (agentLog a) a)).agentState cfg a =
      some { ast with agentNonce := ast.agentNonce + 1 } := by
  unfold MatState.agentState applyGlobal
  rw [localAt_streamMapSet_self]
  have hLoc : localAt cfg M (agentLog a) = stAg := by
    unfold localAt; rw [hStA]
  rw [hLoc]
  unfold applyLocal
  have hBne : (eventStream (.evIncAgentNonce (agentLog a) a) != agentLog a) = false :=
    bne_self_eq_false (agentLog a)
  simp [hBne, hAst]

/-! ## 3. `M30` Theorems — Multi-Scope Delegation, `MaxTriggers` & Defensive Revoke,
    Transitive Revocation, & Epoch-Watermark Isolation -/

/-- `M30` (`Safe_DelegationAttenuation` Part a):
    Every accepted `lblDelegated`, `lblReactive`, or `lblAgentRevoke` step verifies
    `verifyAgentAuth` at the agent's current `agentNonce` and strictly increments `agentNonce` by `1`. -/
/- @tracks M30 -> [C2, C3, P6, P8, P15, P28, P29] -/
theorem Safe_DelegationAttenuation_AuthAndNonce :
    (∀ (s s' : State) (a : AgentId) (chain : List DelegationId) (sess : AgentProof) (op : CoreOp),
      step s (.lblDelegated a chain sess op) = some s' →
      ∃ ast ast',
        s.mat.agentState s.cfg a = some ast ∧
        verifyAgentAuth s.cfg s.mat a sess (.msgAgentOp a ast.agentNonce chain op) = true ∧
        s'.mat.agentState s'.cfg a = some ast' ∧
        ast'.agentNonce = ast.agentNonce + 1) ∧
    (∀ (s s' : State) (evId : WatchId) (a : AgentId) (chainAct : List DelegationId)
        (sess : AgentProof) (rop : CoreOp),
      step s (.lblReactive evId a chainAct sess rop) = some s' →
      ∃ ast ast',
        s.mat.agentState s.cfg a = some ast ∧
        verifyAgentAuth s.cfg s.mat a sess (.msgAgentReactive a ast.agentNonce evId chainAct rop) = true ∧
        s'.mat.agentState s'.cfg a = some ast' ∧
        ast'.agentNonce = ast.agentNonce + 1) ∧
    (∀ (s s' : State) (a : AgentId) (sess : AgentProof) (σ? : Option ScopeId)
        (targetLinkId : DelegationId),
      step s (.lblAgentRevoke a sess σ? targetLinkId) = some s' →
      ∃ ast ast',
        s.mat.agentState s.cfg a = some ast ∧
        verifyAgentAuth s.cfg s.mat a sess (.msgAgentRevoke a ast.agentNonce σ? targetLinkId) = true ∧
        s'.mat.agentState s'.cfg a = some ast' ∧
        ast'.agentNonce = ast.agentNonce + 1) := by
  refine ⟨?_, ?_, ?_⟩
  · intro s s' a chain sess op hStep
    unfold step at hStep; dsimp only at hStep
    obtain ⟨hAuthNot, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => rw [hStA] at hStep; simp at hStep
    | some stAg =>
      rw [hStA] at hStep; dsimp only at hStep
      cases hAst : mapLookup a stAg.agents with
      | none => rw [hAst] at hStep; simp at hStep
      | some ast =>
        rw [hAst] at hStep; dsimp only at hStep
        have hAgState : s.mat.agentState s.cfg a = some ast := by
          unfold MatState.agentState localAt; rw [hStA, hAst]
        rw [hAgState] at hAuthNot
        dsimp only at hAuthNot
        have hAuth : verifyAgentAuth s.cfg s.mat a sess (.msgAgentOp a ast.agentNonce chain op) = true :=
          not_bool_eq_false hAuthNot
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases chain with
        | nil => simp at hStep
        | cons firstId restChain =>
          dsimp only at hStep
          cases hFC : s.mat.findLinkCore firstId with
          | none => rw [hFC] at hStep; simp at hStep
          | some firstCore =>
            rw [hFC] at hStep; dsimp only at hStep
            cases hDel : firstCore.delegator with
            | agent _ => rw [hDel] at hStep; simp at hStep
            | root p0 =>
              rw [hDel] at hStep; dsimp only at hStep
              cases hLcs : collectActiveLinkCores s.cfg s.mat (firstId :: restChain) with
              | none => rw [hLcs] at hStep; simp at hStep
              | some lcs =>
                cases hEx : execCoreOp s (.agent a) p0 (some (firstId :: restChain))
                    (chainRootCapFn s.cfg s.mat a p0 (firstId :: restChain))
                    false none none .directOrDelegated op with
                | none => rw [hLcs, hEx] at hStep; simp at hStep
                | some pair =>
                  rcases pair with ⟨opEvs, extraFuel⟩
                  rw [hLcs, hEx] at hStep; dsimp only at hStep
                  obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                  injection hStep with hS'
                  subst hS'
                  have hInc := applyGlobal_evIncAgentNonce s.cfg s.mat a hStA hAst
                  let tailEvs : List CommittedEvent :=
                    [.evSpendAgentFuel (agentLog a) a (1 + extraFuel)] ++
                    lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id) ++
                    opEvs
                  have hTailPres : ∀ e ∈ tailEvs, PreservesAgentNonceEvent e := by
                    intro e he
                    rcases List.mem_append.mp he with h12 | hOp
                    · rcases List.mem_append.mp h12 with h1 | h2
                      · simp only [List.mem_singleton] at h1; subst h1
                        exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
                      · rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2
                        exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
                    · exact execCoreOp_nonDirect_preservesAgentNonce hEx e hOp
                  obtain ⟨ast', hAst', hNonceEq⟩ :=
                    foldPreservesAgentNonce s.cfg _ tailEvs hTailPres a hInc
                  exact ⟨ast, ast', hAgState, hAuth, hAst', hNonceEq⟩
  · intro s s' evId a chainAct sess rop hStep
    unfold step at hStep; dsimp only at hStep
    obtain ⟨hAuthNot, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => simp [hStA] at hStep
    | some stAg =>
      cases hWE : s.mat.findWatchEvent evId with
      | none => simp [hStA, hWE] at hStep
      | some wTr =>
        rcases wTr with ⟨ℓSrc, σSrc, wev⟩
        simp only [hStA, hWE] at hStep
        cases hAst : mapLookup a stAg.agents with
        | none => simp [hAst] at hStep
        | some ast =>
          cases hSS : s.mat.scopeState σSrc with
          | none => simp [hAst, hSS] at hStep
          | some sstSrc =>
            simp only [hAst, hSS] at hStep
            have hAgState : s.mat.agentState s.cfg a = some ast := by
              unfold MatState.agentState localAt; rw [hStA, hAst]
            rw [hAgState] at hAuthNot
            dsimp only at hAuthNot
            have hAuth : verifyAgentAuth s.cfg s.mat a sess
                (.msgAgentReactive a ast.agentNonce evId chainAct rop) = true :=
              not_bool_eq_false hAuthNot
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases hEC : evalChain s.cfg s.mat (.agent a) wev.watchChain σSrc with
            | none => simp [hEC] at hStep
            | some ecTr =>
              rcases ecTr with ⟨pWatch, _, _⟩
              cases hCR : checkScopeRead s.cfg s.mat (.agent a) (some wev.watchChain) σSrc with
              | none => simp [hEC, hCR] at hStep
              | some _ =>
                simp only [hEC, hCR] at hStep
                obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                cases hLcs : collectActiveLinkCores s.cfg s.mat chainAct with
                | none => rw [hLcs] at hStep; simp at hStep
                | some lcs =>
                  cases hEx : execCoreOp s (.agent a) pWatch (some chainAct)
                      (chainRootCapFn s.cfg s.mat a pWatch chainAct)
                      false none (reactiveTaintOpt sstSrc σSrc)
                      (.reactive wev.hopsRem) rop with
                  | none => rw [hLcs, hEx] at hStep; simp at hStep
                  | some pair =>
                    rcases pair with ⟨opEvs, extraFuel⟩
                    rw [hLcs, hEx] at hStep; dsimp only at hStep
                    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                    injection hStep with hS'
                    subst hS'
                    have hInc := applyGlobal_evIncAgentNonce s.cfg s.mat a hStA hAst
                    let tailEvs : List CommittedEvent :=
                      [.evSpendAgentFuel (agentLog a) a (1 + extraFuel),
                       .evWatchConsumed ℓSrc σSrc evId] ++
                      lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id) ++
                      opEvs
                    have hTailPres : ∀ e ∈ tailEvs, PreservesAgentNonceEvent e := by
                      intro e he
                      rcases List.mem_append.mp he with h12 | hOp
                      · rcases List.mem_append.mp h12 with h1 | h2
                        · simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
                          rcases h1 with rfl | rfl <;>
                          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
                        · rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2
                          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
                      · exact execCoreOp_nonDirect_preservesAgentNonce hEx e hOp
                    obtain ⟨ast', hAst', hNonceEq⟩ :=
                      foldPreservesAgentNonce s.cfg _ tailEvs hTailPres a hInc
                    exact ⟨ast, ast', hAgState, hAuth, hAst', hNonceEq⟩
  · intro s s' a sess σ? targetLinkId hStep
    unfold step at hStep; dsimp only at hStep
    obtain ⟨hAuthNot, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => simp [hStA] at hStep
    | some stAg =>
      simp only [hStA] at hStep
      cases hAst : mapLookup a stAg.agents with
      | none => simp [hAst] at hStep
      | some ast =>
        simp only [hAst] at hStep
        have hAgState : s.mat.agentState s.cfg a = some ast := by
          unfold MatState.agentState localAt; rw [hStA, hAst]
        rw [hAgState] at hAuthNot
        dsimp only at hAuthNot
        have hAuth : verifyAgentAuth s.cfg s.mat a sess
            (.msgAgentRevoke a ast.agentNonce σ? targetLinkId) = true :=
          not_bool_eq_false hAuthNot
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases hLC : s.mat.findLinkCore targetLinkId with
        | none => simp [hLC] at hStep
        | some lc =>
          simp only [hLC] at hStep
          obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
          have hInc := applyGlobal_evIncAgentNonce s.cfg s.mat a hStA hAst
          cases σ? with
          | some σ =>
            dsimp only at hStep
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases hSc : s.mat.scopeState σ with
            | none => simp [hSc] at hStep
            | some sst =>
              simp only [hSc] at hStep
              injection hStep with hS'; subst hS'
              let tailEvs : List CommittedEvent :=
                [.evSpendAgentFuel (agentLog a) a 1,
                 .evScopeLinkRevoke sst.homeLog σ targetLinkId]
              have hTailPres : ∀ e ∈ tailEvs, PreservesAgentNonceEvent e := by
                intro e he; simp only [tailEvs, List.mem_cons, List.not_mem_nil, or_false] at he
                rcases he with rfl | rfl <;>
                exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
              obtain ⟨ast', hAst', hNonceEq⟩ :=
                foldPreservesAgentNonce s.cfg _ tailEvs hTailPres a hInc
              exact ⟨ast, ast', hAgState, hAuth, hAst', hNonceEq⟩
          | none =>
            dsimp only at hStep
            injection hStep with hS'; subst hS'
            let scEvs := lc.scopes.filterMap fun σ =>
              match s.mat.scopeState σ with
              | some sst => some (CommittedEvent.evScopeLinkRevoke sst.homeLog σ targetLinkId)
              | none => none
            let tailEvs : List CommittedEvent :=
              [.evSpendAgentFuel (agentLog a) a 1,
               .evLinkGlobalRevoked (actorLog lc.delegatee) lc.delegatee targetLinkId] ++ scEvs
            have hTailPres : ∀ e ∈ tailEvs, PreservesAgentNonceEvent e := by
              intro e he
              rcases List.mem_append.mp he with h1 | h2
              · simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
                rcases h1 with rfl | rfl <;>
                exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
              · rw [List.mem_filterMap] at h2; obtain ⟨σ0, _, hOpt⟩ := h2
                cases hSc0 : s.mat.scopeState σ0 with
                | none => simp [hSc0] at hOpt
                | some _ =>
                  simp only [hSc0] at hOpt; injection hOpt with hE; subst hE
                  exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion⟩
            obtain ⟨ast', hAst', hNonceEq⟩ :=
              foldPreservesAgentNonce s.cfg _ tailEvs hTailPres a hInc
            exact ⟨ast, ast', hAgState, hAuth, hAst', hNonceEq⟩

/-- `M30` (`Safe_DelegationAttenuation` Parts b & c, unified):
    (b) Unbounded `m`-hop `evalChain` capability attenuation & watermark monotonicity (`cEff ⊑ rootAuth`,
        and for every `lid ∈ chain`, `cEff ⊑ sl.mask`, `sliceWatermark sl ≤ eMin`, unrevoked, within lease,
        and below `MaxTriggers`);
    (c) Every accepted `lblDelegated` or `lblReactive` step checks `collectActiveLinkCores` (enforcing
        `triggersUsed < b` on all `MaxTriggers b` links in `chain` and refusing `= none` when `triggersUsed ≥ b`),
        whereas defensive `lblAgentRevoke` by direct delegator `a` does not call `collectActiveLinkCores`
        and succeeds even when ancestor or target `MaxTriggers` is exhausted. -/
/- @tracks M30 -> [C2, C3, P6, P8, P15, P28, P29] -/
theorem Safe_DelegationAttenuation :
    -- (a) Agent cryptographic authentication & strict nonce increment (`+1`) on all 3 agent labels
    ((∀ (s s' : State) (a : AgentId) (chain : List DelegationId) (sess : AgentProof) (op : CoreOp),
        step s (.lblDelegated a chain sess op) = some s' →
        ∃ ast ast',
          s.mat.agentState s.cfg a = some ast ∧
          verifyAgentAuth s.cfg s.mat a sess (.msgAgentOp a ast.agentNonce chain op) = true ∧
          s'.mat.agentState s'.cfg a = some ast' ∧
          ast'.agentNonce = ast.agentNonce + 1) ∧
     (∀ (s s' : State) (evId : WatchId) (a : AgentId) (chainAct : List DelegationId)
          (sess : AgentProof) (rop : CoreOp),
        step s (.lblReactive evId a chainAct sess rop) = some s' →
        ∃ ast ast',
          s.mat.agentState s.cfg a = some ast ∧
          verifyAgentAuth s.cfg s.mat a sess (.msgAgentReactive a ast.agentNonce evId chainAct rop) = true ∧
          s'.mat.agentState s'.cfg a = some ast' ∧
          ast'.agentNonce = ast.agentNonce + 1) ∧
     (∀ (s s' : State) (a : AgentId) (sess : AgentProof) (σ? : Option ScopeId)
          (targetLinkId : DelegationId),
        step s (.lblAgentRevoke a sess σ? targetLinkId) = some s' →
        ∃ ast ast',
          s.mat.agentState s.cfg a = some ast ∧
          verifyAgentAuth s.cfg s.mat a sess (.msgAgentRevoke a ast.agentNonce σ? targetLinkId) = true ∧
          s'.mat.agentState s'.cfg a = some ast' ∧
          ast'.agentNonce = ast.agentNonce + 1)) ∧
    -- (b) Unbounded `m`-hop `evalChain` attenuation & watermark monotonicity
    (∀ (cfg : Config) (M : MatState) (targetActor : ActorId) (chain : List DelegationId)
        (σ : ScopeId) (p0 : PrincipalId) (cEff : CapMask) (eMin : Nat),
      evalChain cfg M targetActor chain σ = some (p0, cEff, eMin) →
      CapMask.le cEff (rootAuthOnScope cfg M p0 σ) = true ∧
      ∃ sst, M.scopeState σ = some sst ∧
        ∀ lid ∈ chain, ∃ lc sl,
          M.findLinkCore lid = some lc ∧
          mapLookup lid sst.linkSlices = some sl ∧
          CapMask.le cEff sl.mask = true ∧
          sliceWatermark sl ≤ eMin ∧
          lc.globalRevoked = false ∧
          sl.revokedOnScope = false ∧
          (∀ b, lc.persistence = .maxTriggers b → lc.triggersUsed < b)) ∧
    -- (c.1) Accepted `lblDelegated` / `lblReactive` enforces `MaxTriggers` across `chain`; exhaustion refuses (`= none`)
    (∀ (s s' : State) (a : AgentId) (chain : List DelegationId) (sess : AgentProof) (op : CoreOp),
      step s (.lblDelegated a chain sess op) = some s' →
      ∀ lid ∈ chain, ∃ lc, s.mat.findLinkCore lid = some lc ∧
        (∀ b, lc.persistence = .maxTriggers b → lc.triggersUsed < b)) ∧
    (∀ (s : State) (a : AgentId) (chain : List DelegationId) (sess : AgentProof) (op : CoreOp)
        (evId : WatchId) (lid : DelegationId) (lc : LinkCore) (b : Nat),
      lid ∈ chain → s.mat.findLinkCore lid = some lc →
      lc.persistence = .maxTriggers b → lc.triggersUsed ≥ b →
      step s (.lblDelegated a chain sess op) = none ∧
      step s (.lblReactive evId a chain sess op) = none) ∧
    -- (c.2) Defensive `lblAgentRevoke` by direct delegator `a` succeeds even when ancestor/target `MaxTriggers` is exhausted
    (∀ (s : State) (a : AgentId) (sess : AgentProof) (σ? : Option ScopeId)
        (targetLinkId : DelegationId) (stAg : StreamState) (ast : AgentLocalState) (lc : LinkCore),
      mapLookup (agentLog a) s.mat.streams = some stAg →
      mapLookup a stAg.agents = some ast →
      verifyAgentAuth s.cfg s.mat a sess (.msgAgentRevoke a ast.agentNonce σ? targetLinkId) = true →
      ast.agentFuel ≥ 1 →
      s.mat.findLinkCore targetLinkId = some lc →
      lc.delegator = .agent a →
      (∀ σ, σ? = some σ → σ ∈ lc.scopes ∧ (s.mat.scopeState σ).isSome = true) →
      ∃ s', step s (.lblAgentRevoke a sess σ? targetLinkId) = some s') := by
  refine ⟨Safe_DelegationAttenuation_AuthAndNonce, ?_, ?_, ?_, ?_⟩
  · intro cfg M targetActor chain σ p0 cEff eMin hEval
    unfold evalChain at hEval
    obtain ⟨_, hEval⟩ := ite_none_eq_some hEval
    cases hSc : M.scopeState σ with
    | none => rw [hSc] at hEval; simp at hEval
    | some sst =>
      rw [hSc] at hEval; dsimp only at hEval
      cases chain with
      | nil => simp at hEval
      | cons firstId rest =>
        dsimp only at hEval
        cases hFC : M.findLinkCore firstId with
        | none => rw [hFC] at hEval; simp at hEval
        | some firstCore =>
          rw [hFC] at hEval; dsimp only at hEval
          cases hDel : firstCore.delegator with
          | agent _ => rw [hDel] at hEval; simp at hEval
          | root pRoot =>
            rw [hDel] at hEval; dsimp only at hEval
            cases hChk : evalChain.checkLinks M targetActor sst (M.clock cfg) (.root pRoot) true
                (rootAuthOnScope cfg M pRoot σ) 0 (firstId :: rest) with
            | none => rw [hChk] at hEval; simp at hEval
            | some pair =>
              rcases pair with ⟨cOut, eOut⟩
              rw [hChk] at hEval; dsimp only at hEval
              cases hEval
              obtain ⟨hLeRoot, _, hLinks⟩ :=
                evalChain_checkLinks_attenuation M targetActor sst (M.clock cfg)
                  _ true _ 0 (firstId :: rest) hChk
              refine ⟨hLeRoot, sst, rfl, ?_⟩
              intro lid hMem
              obtain ⟨lc, sl, h1, h2, h3, h4, h5, h6, _, h8⟩ := hLinks lid hMem
              exact ⟨lc, sl, h1, h2, h3, h4, h5, h6, h8⟩
  · intro s s' a chain sess op hStep lid hMem
    unfold step at hStep; dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => rw [hStA] at hStep; simp at hStep
    | some stAg =>
      rw [hStA] at hStep; dsimp only at hStep
      cases hAst : mapLookup a stAg.agents with
      | none => rw [hAst] at hStep; simp at hStep
      | some ast =>
        rw [hAst] at hStep; dsimp only at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases chain with
        | nil => cases hMem
        | cons firstId restChain =>
          dsimp only at hStep
          cases hFC : s.mat.findLinkCore firstId with
          | none => rw [hFC] at hStep; simp at hStep
          | some firstCore =>
            rw [hFC] at hStep; dsimp only at hStep
            cases hDel : firstCore.delegator with
            | agent _ => rw [hDel] at hStep; simp at hStep
            | root p0 =>
              rw [hDel] at hStep; dsimp only at hStep
              cases hLcs : collectActiveLinkCores s.cfg s.mat (firstId :: restChain) with
              | none => rw [hLcs] at hStep; simp at hStep
              | some lcs =>
                have hAll := (collectActiveLinkCores_iff s.cfg s.mat (firstId :: restChain)).mp ⟨lcs, hLcs⟩
                obtain ⟨lc, hLC, _, _, hTr⟩ := hAll lid hMem
                exact ⟨lc, hLC, hTr⟩
  · intro s a chain sess op evId lid lc b hMem hLC hPers hExh
    have hNone : collectActiveLinkCores s.cfg s.mat chain = none :=
      collectActiveLinkCores_none_of_exhausted s.cfg s.mat chain hMem hLC hPers hExh
    constructor
    · unfold step; dsimp only
      apply ite_none_left_eq_none
      cases mapLookup (agentLog a) s.mat.streams with
      | none => rfl
      | some stAg =>
        dsimp only
        cases mapLookup a stAg.agents with
        | none => rfl
        | some ast =>
          dsimp only
          apply ite_none_left_eq_none
          cases chain with
          | nil => cases hMem
          | cons firstId rest =>
            dsimp only
            cases s.mat.findLinkCore firstId with
            | none => rfl
            | some fc =>
              dsimp only
              cases fc.delegator with
              | agent _ => rfl
              | root p0 =>
                dsimp only
                rw [hNone]
    · unfold step; dsimp only
      apply ite_none_left_eq_none
      cases mapLookup (agentLog a) s.mat.streams with
      | none => simp
      | some stAg =>
        cases s.mat.findWatchEvent evId with
        | none => simp
        | some wTr =>
          rcases wTr with ⟨ℓSrc, σSrc, wev⟩
          dsimp only
          cases mapLookup a stAg.agents with
          | none => simp
          | some ast =>
            cases s.mat.scopeState σSrc with
            | none => simp
            | some sstSrc =>
              dsimp only
              apply ite_none_left_eq_none
              cases evalChain s.cfg s.mat (.agent a) wev.watchChain σSrc with
              | none => simp
              | some ecTr =>
                rcases ecTr with ⟨pWatch, _, _⟩
                cases checkScopeRead s.cfg s.mat (.agent a) (some wev.watchChain) σSrc with
                | none => simp
                | some eMinW =>
                  dsimp only
                  apply ite_none_left_eq_none
                  apply ite_none_left_eq_none
                  rw [hNone]
  · intro s a sess σ? targetLinkId stAg ast lc hStA hAst hAuth hFuel hLC hDel hScope
    unfold step; dsimp only
    have hAgState : s.mat.agentState s.cfg a = some ast := by
      unfold MatState.agentState localAt; rw [hStA, hAst]
    have hFuelF : decide (ast.agentFuel < 1) = false :=
      decide_eq_false (by omega)
    have hDelT : (lc.delegator == .agent a) = true := beq_iff_eq.mpr hDel
    simp only [hAgState, hAuth, Bool.not_true, Bool.false_eq_true, ↓reduceIte,
      hStA, hAst, hFuelF, hLC, hDelT, Bool.true_or]
    cases σ? with
    | none => exact ⟨_, rfl⟩
    | some σ =>
      obtain ⟨hInSc, hSome⟩ := hScope σ rfl
      cases hSc : s.mat.scopeState σ with
      | none => rw [hSc] at hSome; simp at hSome
      | some sst => simp [hInSc, hSc]

/-! ### Transitive Revocation & Post-Revocation Placement Helpers (`Safe_TransitiveRevocation`) -/

theorem placement_of_scopeState {cfg : Config} {M : MatState} (hP : MatPlacementWF cfg M)
    {σ : ScopeId} {sst : ScopeLocalState} (hS : M.scopeState σ = some sst) :
    ∃ st, mapLookup sst.homeLog M.streams = some st ∧ mapLookup σ st.scopes = some sst := by
  unfold MatState.scopeState at hS
  suffices ∀ ms, MatState.scopeState.go σ ms = some sst →
      ∃ ℓ st, (ℓ, st) ∈ ms ∧ mapLookup σ st.scopes = some sst ∧ ℓ = sst.homeLog by
    obtain ⟨ℓ, st, hMem, hLookS, rfl⟩ := this M.streams hS
    exact ⟨st, (SortedStreams_mem_iff_lookup hP.sorted).mp hMem, hLookS⟩
  intro ms
  induction ms with
  | nil => intro h; simp [MatState.scopeState.go] at h
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    intro h
    unfold MatState.scopeState.go at h
    cases hLook : mapLookup σ st.scopes with
    | none =>
      rw [hLook] at h
      obtain ⟨ℓ', st', hM, hS', hEq⟩ := ih h
      exact ⟨ℓ', st', List.Mem.tail _ hM, hS', hEq⟩
    | some sst0 =>
      rw [hLook] at h
      dsimp only at h
      by_cases hEq : (ℓ == sst0.homeLog) = true
      · simp only [hEq, ↓reduceIte] at h
        injection h with hSstEq
        subst hSstEq
        exact ⟨ℓ, st, List.Mem.head tl, hLook, beq_iff_eq.mp hEq⟩
      · have hEqF : (ℓ == sst0.homeLog) = false := Bool.eq_false_iff.mpr hEq
        simp only [hEqF, Bool.false_eq_true, ↓reduceIte] at h
        obtain ⟨ℓ', st', hM, hS', hHome⟩ := ih h
        exact ⟨ℓ', st', List.Mem.tail _ hM, hS', hHome⟩

theorem placement_of_nodeState {cfg : Config} {M : MatState} (hP : MatPlacementWF cfg M)
    {v : NodeId} {nst : NodeLocalState} (hN : M.nodeState v = some nst) :
    ∃ st, mapLookup nst.homeLog M.streams = some st ∧ mapLookup v st.nodes = some nst := by
  unfold MatState.nodeState at hN
  suffices ∀ ms, MatState.nodeState.go v ms = some nst →
      ∃ ℓ st, (ℓ, st) ∈ ms ∧ mapLookup v st.nodes = some nst ∧ ℓ = nst.homeLog by
    obtain ⟨ℓ, st, hMem, hLookN, rfl⟩ := this M.streams hN
    exact ⟨st, (SortedStreams_mem_iff_lookup hP.sorted).mp hMem, hLookN⟩
  intro ms
  induction ms with
  | nil => intro h; simp [MatState.nodeState.go] at h
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    intro h
    unfold MatState.nodeState.go at h
    cases hLook : mapLookup v st.nodes with
    | none =>
      rw [hLook] at h
      obtain ⟨ℓ', st', hM, hN', hEq⟩ := ih h
      exact ⟨ℓ', st', List.Mem.tail _ hM, hN', hEq⟩
    | some nst0 =>
      rw [hLook] at h
      dsimp only at h
      by_cases hEq : (ℓ == nst0.homeLog) = true
      · simp only [hEq, ↓reduceIte] at h
        injection h with hNstEq
        subst hNstEq
        exact ⟨ℓ, st, List.Mem.head tl, hLook, beq_iff_eq.mp hEq⟩
      · have hEqF : (ℓ == nst0.homeLog) = false := Bool.eq_false_iff.mpr hEq
        simp only [hEqF, Bool.false_eq_true, ↓reduceIte] at h
        obtain ⟨ℓ', st', hM, hN', hHome⟩ := ih h
        exact ⟨ℓ', st', List.Mem.tail _ hM, hN', hHome⟩

theorem evalChain_none_of_link_revoked_or_missing (cfg : Config) (M : MatState)
    (α : ActorId) (chain : List DelegationId) (σ : ScopeId) (lid : DelegationId)
    (hMem : lid ∈ chain)
    (hRev : (M.findLinkCore lid).map (·.globalRevoked) ≠ some false ∨
            ((M.scopeState σ).bind (fun sst => (mapLookup lid sst.linkSlices).map (·.revokedOnScope))) ≠ some false) :
    evalChain cfg M α chain σ = none := by
  cases hEval : evalChain cfg M α chain σ with
  | none => rfl
  | some tr =>
    rcases tr with ⟨p0, cEff, eMin⟩
    exfalso
    obtain ⟨_, sst, hSc, hLinks⟩ := Safe_DelegationAttenuation.2.1 cfg M α chain σ p0 cEff eMin hEval
    obtain ⟨lc, sl, hLC, hSL, _, _, hNotGlob, hNotScope, _⟩ := hLinks lid hMem
    cases hRev with
    | inl hG =>
      apply hG
      simp [hLC, hNotGlob]
    | inr hS =>
      apply hS
      simp [hSc, hSL, hNotScope]

theorem foldEvents_preserves_stream_scopes (cfg : Config) (M : MatState)
    (evs : List CommittedEvent)
    (hPres : ∀ e ∈ evs, ∀ ℓ st, (applyLocal cfg ℓ st e).scopes = st.scopes)
    {ℓ : LogId} {st : StreamState} (hL : mapLookup ℓ M.streams = some st) :
    ∃ st', mapLookup ℓ ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M).streams = some st' ∧
      st'.scopes = st.scopes := by
  induction evs generalizing M st with
  | nil => exact ⟨st, hL, rfl⟩
  | cons ev rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    let ℓ0 := eventStream ev
    have h1 : ∃ st1, mapLookup ℓ (applyGlobal cfg M (ℓ0, ev)).streams = some st1 ∧ st1.scopes = st.scopes := by
      dsimp only [applyGlobal]
      by_cases hEq : ℓ = ℓ0
      · subst hEq
        refine ⟨_, mapLookup_streamMapSet_self _ _ M.streams, ?_⟩
        rw [hPres ev (List.Mem.head rest)]
        unfold localAt; rw [hL]
      · rw [mapLookup_streamMapSet_ne hEq]
        exact ⟨st, hL, rfl⟩
    obtain ⟨st1, hL1, hScEq1⟩ := h1
    obtain ⟨st2, hL2, hScEq2⟩ := ih _ (fun e he => hPres e (List.Mem.tail _ he)) hL1
    exact ⟨st2, hL2, hScEq2.trans hScEq1⟩

theorem applyGlobal_evScopeLinkRevoke_marks_revoked (cfg : Config) (M : MatState)
    {σ : ScopeId} {sst : ScopeLocalState} {st : StreamState} (lid : DelegationId)
    (hP : MatPlacementWF cfg M)
    (hL : mapLookup sst.homeLog M.streams = some st)
    (hS : mapLookup σ st.scopes = some sst) :
    let M' := applyGlobal cfg M (sst.homeLog, .evScopeLinkRevoke sst.homeLog σ lid)
    ((M'.scopeState σ).bind (fun sst' => (mapLookup lid sst'.linkSlices).map (·.revokedOnScope))) ≠ some false := by
  let ev := CommittedEvent.evScopeLinkRevoke sst.homeLog σ lid
  have hEv : IsNonInitWellFormedEvent ev :=
    ⟨fun _ _ _ => CommittedEvent.noConfusion,
     fun _ _ _ => CommittedEvent.noConfusion,
     fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  let M' := applyGlobal cfg M (sst.homeLog, ev)
  have hP' : MatPlacementWF cfg M' := applyGlobal_nonInit_preserves_placement cfg M ev hP hEv
  have hL' : mapLookup sst.homeLog M'.streams =
      some (applyLocal cfg sst.homeLog (localAt cfg M sst.homeLog) ev) :=
    mapLookup_streamMapSet_self sst.homeLog _ M.streams
  have hLoc : localAt cfg M sst.homeLog = st := by unfold localAt; rw [hL]
  let slices' :=
    match mapLookup lid sst.linkSlices with
    | some sl => mapSet lid { sl with revokedOnScope := true } sst.linkSlices
    | none =>
      mapSet lid
        { mask := CapMask.bot
          grantEpoch := sst.scopeEpoch + 1
          historyMode := .forwardFromGrantEpoch
          revokedOnScope := true }
        sst.linkSlices
  let sst' : ScopeLocalState := { sst with linkSlices := slices', revEpoch := sst.revEpoch + 1 }
  have hS' : mapLookup σ (applyLocal cfg sst.homeLog (localAt cfg M sst.homeLog) ev).scopes = some sst' := by
    rw [hLoc]
    unfold applyLocal
    have hBne : (eventStream ev != sst.homeLog) = false := bne_self_eq_false sst.homeLog
    simp only [hBne, Bool.false_eq_true, ↓reduceIte, ev, hS, mapLookup_set_self]
    rfl
  have hScState' : M'.scopeState σ = some sst' := scopeState_eq_of_placement hP' hL' hS'
  change ((M'.scopeState σ).bind (fun sst0 => (mapLookup lid sst0.linkSlices).map (·.revokedOnScope))) ≠ some false
  rw [hScState']
  dsimp only [Option.bind, sst', slices']
  cases hSl : mapLookup lid sst.linkSlices <;> simp [mapLookup_set_self]

/-- Invariant tracking that every stored `LinkCore` in `M` resides solely at stream `actorLog lc.delegatee`
    under `lc.delegatee`'s `heldLinks` with duplicate-free actor maps, enabling global (`σ? = none`)
    revocation on `Reachable` states to invalidate `lid` across all scopes simultaneously. -/
def LinkCorePlacedWF (M : MatState) : Prop :=
  (∀ ℓ st, (ℓ, st) ∈ M.streams →
    noDupList (st.agents.map Prod.fst) = true ∧
    noDupList (st.prins.map Prod.fst) = true) ∧
  (∀ ℓ st lid, (ℓ, st) ∈ M.streams →
    (∀ a ast lc, (a, ast) ∈ st.agents → mapLookup lid ast.heldLinks = some lc →
      ℓ = agentLog a ∧ lc.delegatee = .agent a) ∧
    (∀ p pst lc, (p, pst) ∈ st.prins → mapLookup lid pst.heldLinks = some lc →
      ℓ = prinLog p ∧ lc.delegatee = .root p)) ∧
  (∀ lid ℓ1 st1 ℓ2 st2 lc1 lc2,
    (ℓ1, st1) ∈ M.streams → (ℓ2, st2) ∈ M.streams →
    ((∃ a ast, (a, ast) ∈ st1.agents ∧ mapLookup lid ast.heldLinks = some lc1) ∨
     (∃ p pst, (p, pst) ∈ st1.prins ∧ mapLookup lid pst.heldLinks = some lc1)) →
    ((∃ a ast, (a, ast) ∈ st2.agents ∧ mapLookup lid ast.heldLinks = some lc2) ∨
     (∃ p pst, (p, pst) ∈ st2.prins ∧ mapLookup lid pst.heldLinks = some lc2)) →
    lc1.delegatee = lc2.delegatee)

theorem not_mem_fst_mapErase {κ ν : Type} [DecidableEq κ] (k : κ) (m : List (κ × ν)) :
    k ∉ (mapErase k m).map Prod.fst := by
  intro hMem
  rw [List.mem_map] at hMem
  obtain ⟨p, hp, hEq⟩ := hMem
  exact (mem_mapErase_sub k hp).2 hEq

theorem noDupList_fst_mapErase {κ ν : Type} [DecidableEq κ] (k : κ) {m : List (κ × ν)}
    (h : noDupList (m.map Prod.fst) = true) :
    noDupList ((mapErase k m).map Prod.fst) = true := by
  induction m with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨k', v'⟩
    simp only [List.map_cons, noDupList, Bool.and_eq_true, Bool.not_eq_true',
      decide_eq_false_iff_not] at h
    unfold mapErase
    split
    · exact ih h.2
    · simp only [List.map_cons, noDupList, Bool.and_eq_true, Bool.not_eq_true',
        decide_eq_false_iff_not]
      refine ⟨?_, ih h.2⟩
      intro hIn
      rw [List.mem_map] at hIn
      obtain ⟨p, hp, hEq⟩ := hIn
      apply h.1
      rw [List.mem_map]
      exact ⟨p, (mem_mapErase_sub k hp).1, hEq⟩

theorem noDupList_fst_mapSet {κ ν : Type} [DecidableEq κ] (k : κ) (v : ν) {m : List (κ × ν)}
    (h : noDupList (m.map Prod.fst) = true) :
    noDupList ((mapSet k v m).map Prod.fst) = true := by
  unfold mapSet
  simp only [List.map_cons, noDupList, Bool.and_eq_true, Bool.not_eq_true',
    decide_eq_false_iff_not]
  exact ⟨not_mem_fst_mapErase k m, noDupList_fst_mapErase k h⟩

theorem mem_of_noDupList_fst_eq_mapLookup {κ ν : Type} [DecidableEq κ] {k : κ} {v : ν}
    {m : List (κ × ν)} (hND : noDupList (m.map Prod.fst) = true) (hMem : (k, v) ∈ m) :
    mapLookup k m = some v := by
  induction m with
  | nil => cases hMem
  | cons hd tl ih =>
    rcases hd with ⟨k', v'⟩
    simp only [List.map_cons, noDupList, Bool.and_eq_true, Bool.not_eq_true',
      decide_eq_false_iff_not] at hND
    cases List.mem_cons.mp hMem with
    | inl hEq =>
      injection hEq with hk hv; subst hk hv
      simp [mapLookup]
    | inr hTl =>
      have hkNe : k ≠ k' := by
        intro hEq; subst hEq
        apply hND.1
        rw [List.mem_map]
        exact ⟨(k, v), hTl, rfl⟩
      simp [mapLookup, hkNe, ih hND.2 hTl]

theorem mem_mapSet_iff {κ ν : Type} [DecidableEq κ] {k : κ} {v : ν} {p : κ × ν}
    {m : List (κ × ν)} :
    p ∈ mapSet k v m ↔ p = (k, v) ∨ (p ∈ m ∧ p.1 ≠ k) := by
  unfold mapSet
  rw [List.mem_cons]
  constructor
  · intro h
    cases h with
    | inl hEq => exact Or.inl hEq
    | inr hEr => exact Or.inr (mem_mapErase_sub k hEr)
  · intro h
    cases h with
    | inl hEq => exact Or.inl hEq
    | inr hSub =>
      apply Or.inr
      rcases hSub with ⟨hIn, hNe⟩
      induction m with
      | nil => cases hIn
      | cons hd tl ih =>
        rcases hd with ⟨k', v'⟩
        unfold mapErase
        by_cases hk : k = k'
        · subst hk
          simp only [↓reduceIte]
          cases List.mem_cons.mp hIn with
          | inl hEq => subst hEq; exfalso; exact hNe rfl
          | inr hTl => exact ih hTl
        · simp only [hk, ↓reduceIte]
          cases List.mem_cons.mp hIn with
          | inl hEq => subst hEq; exact List.Mem.head _
          | inr hTl => exact List.Mem.tail _ (ih hTl)

theorem findSome_eq_some_exists {α β : Type} {xs : List α} {f : α → Option β} {y : β}
    (h : xs.findSome? f = some y) : ∃ x ∈ xs, f x = some y := by
  induction xs with
  | nil => simp at h
  | cons hd tl ih =>
    simp only [List.findSome?_cons] at h
    cases hHd : f hd with
    | some y0 =>
      rw [hHd] at h
      injection h with hEq; subst hEq
      exact ⟨hd, List.Mem.head tl, hHd⟩
    | none =>
      rw [hHd] at h
      obtain ⟨x, hx, hf⟩ := ih h
      exact ⟨x, List.Mem.tail _ hx, hf⟩

theorem findSome_eq_none_forall {α β : Type} {xs : List α} {f : α → Option β} :
    xs.findSome? f = none ↔ ∀ x ∈ xs, f x = none := by
  induction xs with
  | nil => simp
  | cons hd tl ih =>
    simp only [List.findSome?_cons]
    constructor
    · intro h x hx
      cases hHd : f hd with
      | some _ => rw [hHd] at h; simp at h
      | none =>
        rw [hHd] at h
        cases List.mem_cons.mp hx with
        | inl hEq => subst hEq; exact hHd
        | inr hTl => exact ih.mp h x hTl
    · intro hAll
      rw [hAll hd (List.Mem.head tl)]
      exact ih.mpr (fun x hx => hAll x (List.Mem.tail _ hx))

theorem findLinkCore_some_witness (M : MatState) {lid : DelegationId} {lc : LinkCore}
    (h : M.findLinkCore lid = some lc) :
    ∃ ℓ st, (ℓ, st) ∈ M.streams ∧
      ((∃ a ast, (a, ast) ∈ st.agents ∧ mapLookup lid ast.heldLinks = some lc) ∨
       (∃ p pst, (p, pst) ∈ st.prins ∧ mapLookup lid pst.heldLinks = some lc)) := by
  unfold MatState.findLinkCore at h
  suffices ∀ ms, MatState.findLinkCore.go lid ms = some lc →
      ∃ ℓ st, (ℓ, st) ∈ ms ∧
        ((∃ a ast, (a, ast) ∈ st.agents ∧ mapLookup lid ast.heldLinks = some lc) ∨
         (∃ p pst, (p, pst) ∈ st.prins ∧ mapLookup lid pst.heldLinks = some lc)) by
    exact this M.streams h
  intro ms
  induction ms with
  | nil => intro h0; simp [MatState.findLinkCore.go] at h0
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    intro h0
    unfold MatState.findLinkCore.go at h0
    cases hA : st.agents.findSome? (fun (_, ast) => mapLookup lid ast.heldLinks) with
    | some lcA =>
      rw [hA] at h0; injection h0 with hEq; subst hEq
      obtain ⟨⟨a, ast⟩, hMemA, hLook⟩ := findSome_eq_some_exists hA
      exact ⟨ℓ, st, List.Mem.head tl, Or.inl ⟨a, ast, hMemA, hLook⟩⟩
    | none =>
      rw [hA] at h0
      cases hP : st.prins.findSome? (fun (_, pst) => mapLookup lid pst.heldLinks) with
      | some lcP =>
        rw [hP] at h0; injection h0 with hEq; subst hEq
        obtain ⟨⟨p, pst⟩, hMemP, hLook⟩ := findSome_eq_some_exists hP
        exact ⟨ℓ, st, List.Mem.head tl, Or.inr ⟨p, pst, hMemP, hLook⟩⟩
      | none =>
        rw [hP] at h0
        obtain ⟨ℓ', st', hM, hDisj⟩ := ih h0
        exact ⟨ℓ', st', List.Mem.tail _ hM, hDisj⟩

theorem findLinkCore_eq_none_iff (M : MatState) (lid : DelegationId) :
    M.findLinkCore lid = none ↔
      ∀ ℓ st, (ℓ, st) ∈ M.streams →
        (∀ a ast, (a, ast) ∈ st.agents → mapLookup lid ast.heldLinks = none) ∧
        (∀ p pst, (p, pst) ∈ st.prins → mapLookup lid pst.heldLinks = none) := by
  constructor
  · intro hNone
    cases hCheck : M.findLinkCore lid with
    | some _ => rw [hCheck] at hNone; cases hNone
    | none =>
      clear hNone
      unfold MatState.findLinkCore at hCheck
      suffices ∀ ms, MatState.findLinkCore.go lid ms = none →
          ∀ ℓ st, (ℓ, st) ∈ ms →
            (∀ a ast, (a, ast) ∈ st.agents → mapLookup lid ast.heldLinks = none) ∧
            (∀ p pst, (p, pst) ∈ st.prins → mapLookup lid pst.heldLinks = none) by
        exact this M.streams hCheck
      intro ms
      induction ms with
      | nil => intro _ _ _ hM; cases hM
      | cons hd tl ih =>
        rcases hd with ⟨ℓ0, st0⟩
        intro hGo ℓ st hMem
        unfold MatState.findLinkCore.go at hGo
        cases hA : st0.agents.findSome? (fun (_, ast) => mapLookup lid ast.heldLinks) with
        | some _ => rw [hA] at hGo; simp at hGo
        | none =>
          rw [hA] at hGo
          cases hP : st0.prins.findSome? (fun (_, pst) => mapLookup lid pst.heldLinks) with
          | some _ => rw [hP] at hGo; simp at hGo
          | none =>
            rw [hP] at hGo
            cases List.mem_cons.mp hMem with
            | inl hEq =>
              injection hEq with h1 h2; subst h1 h2
              exact ⟨fun a ast hm => (findSome_eq_none_forall.mp hA) (a, ast) hm,
                     fun p pst hm => (findSome_eq_none_forall.mp hP) (p, pst) hm⟩
            | inr hTl => exact ih hGo ℓ st hTl
  · intro hAll
    cases hOut : M.findLinkCore lid with
    | none => rfl
    | some lc =>
      exfalso
      obtain ⟨ℓ, st, hMem, hDisj⟩ := findLinkCore_some_witness M hOut
      obtain ⟨hA, hP⟩ := hAll ℓ st hMem
      cases hDisj with
      | inl hAg =>
        obtain ⟨a, ast, hm, hL⟩ := hAg
        rw [hA a ast hm] at hL; cases hL
      | inr hPr =>
        obtain ⟨p, pst, hm, hL⟩ := hPr
        rw [hP p pst hm] at hL; cases hL

theorem applyGlobal_globalRevoke_marks_all (cfg : Config) (M : MatState)
    {lid : DelegationId} {lc : LinkCore}
    (hSort : SortedStreams M.streams)
    (hPlaced : LinkCorePlacedWF M)
    (hFind : M.findLinkCore lid = some lc)
    (scEvs : List CommittedEvent)
    (hScOnly : ∀ e ∈ scEvs, ∀ ℓ st,
      (applyLocal cfg ℓ st e).agents = st.agents ∧ (applyLocal cfg ℓ st e).prins = st.prins) :
    let evs := CommittedEvent.evLinkGlobalRevoked (actorLog lc.delegatee) lc.delegatee lid :: scEvs
    let M' := (evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M
    (M'.findLinkCore lid).map (·.globalRevoked) ≠ some false := by
  intro evs M'
  obtain ⟨hND, hHome, hUniq⟩ := hPlaced
  obtain ⟨ℓW, stW, hMemW, hWitW⟩ := findLinkCore_some_witness M hFind
  let ℓ0 := actorLog lc.delegatee
  let M1 := applyGlobal cfg M (ℓ0, .evLinkGlobalRevoked ℓ0 lc.delegatee lid)
  have hEveryInM1 : ∀ ℓ st1, (ℓ, st1) ∈ M1.streams →
      (∀ a ast lc', (a, ast) ∈ st1.agents → mapLookup lid ast.heldLinks = some lc' → lc'.globalRevoked = true) ∧
      (∀ p pst lc', (p, pst) ∈ st1.prins → mapLookup lid pst.heldLinks = some lc' → lc'.globalRevoked = true) := by
    intro ℓ st1 hMem1
    have hSort1 : SortedStreams M1.streams := SortedStreams_streamMapSet ℓ0 _ hSort
    have hLook1 := (SortedStreams_mem_iff_lookup hSort1).mp hMem1
    dsimp only [M1, applyGlobal] at hLook1
    by_cases hEqL : ℓ = ℓ0
    · subst hEqL
      rw [mapLookup_streamMapSet_self] at hLook1
      injection hLook1 with hSt1Eq; subst hSt1Eq
      cases hLook0 : mapLookup ℓ0 M.streams with
      | none =>
        -- Impossible since witness `(ℓW, stW)` must have `ℓW = ℓ0`
        exfalso
        have hEqW : ℓW = ℓ0 := by
          cases hWitW with
          | inl hAg =>
            obtain ⟨a, ast, hm, hL⟩ := hAg
            have h1 := (hHome ℓW stW lid hMemW).1 a ast lc hm hL
            dsimp only [ℓ0]; rw [h1.1, h1.2]; rfl
          | inr hPr =>
            obtain ⟨p, pst, hm, hL⟩ := hPr
            have h1 := (hHome ℓW stW lid hMemW).2 p pst lc hm hL
            dsimp only [ℓ0]; rw [h1.1, h1.2]; rfl
        subst hEqW
        have hLW := (SortedStreams_mem_iff_lookup hSort).mp hMemW
        rw [hLook0] at hLW; cases hLW
      | some st0 =>
        have hMem0 : (ℓ0, st0) ∈ M.streams := (SortedStreams_mem_iff_lookup hSort).mpr hLook0
        have hLoc0 : localAt cfg M ℓ0 = st0 := by unfold localAt; rw [hLook0]
        rw [hLoc0]
        unfold applyLocal
        have hBne : (eventStream (.evLinkGlobalRevoked ℓ0 lc.delegatee lid) != ℓ0) = false :=
          bne_self_eq_false ℓ0
        simp only [hBne, Bool.false_eq_true, ↓reduceIte]
        cases hDel : lc.delegatee with
        | agent a0 =>
          dsimp only
          have hℓ0Eq : ℓ0 = agentLog a0 := by dsimp only [ℓ0]; rw [hDel]; rfl
          constructor
          · intro a ast lc' hMemA hLookLc'
            cases hA0 : mapLookup a0 st0.agents with
            | none =>
              simp only [hA0] at hMemA
              have hDelEq := hUniq lid ℓ0 st0 ℓW stW lc' lc hMem0 hMemW (Or.inl ⟨a, ast, hMemA, hLookLc'⟩) hWitW
              have hHomeA := (hHome ℓ0 st0 lid hMem0).1 a ast lc' hMemA hLookLc'
              rw [hDel, hHomeA.2] at hDelEq
              injection hDelEq with haEq; subst haEq
              have hLA := mem_of_noDupList_fst_eq_mapLookup (hND ℓ0 st0 hMem0).1 hMemA
              rw [hA0] at hLA; cases hLA
            | some ast0 =>
              simp only [hA0] at hMemA
              cases hL0 : mapLookup lid ast0.heldLinks with
              | none =>
                simp only [hL0] at hMemA
                have hDelEq := hUniq lid ℓ0 st0 ℓW stW lc' lc hMem0 hMemW (Or.inl ⟨a, ast, hMemA, hLookLc'⟩) hWitW
                have hHomeA := (hHome ℓ0 st0 lid hMem0).1 a ast lc' hMemA hLookLc'
                rw [hDel, hHomeA.2] at hDelEq
                injection hDelEq with haEq; subst haEq
                have hLA := mem_of_noDupList_fst_eq_mapLookup (hND ℓ0 st0 hMem0).1 hMemA
                rw [hA0] at hLA; injection hLA with hAstEq; subst hAstEq
                rw [hL0] at hLookLc'; cases hLookLc'
              | some lcOld =>
                simp only [hL0] at hMemA
                cases mem_mapSet_iff.mp hMemA with
                | inl hHead =>
                  injection hHead with haEq hAstEq; subst haEq hAstEq
                  rw [mapLookup_set_self] at hLookLc'
                  injection hLookLc' with hLcEq; subst hLcEq; rfl
                | inr hOther =>
                  rcases hOther with ⟨hIn0, hNeA⟩
                  exfalso
                  have hDelEq := hUniq lid ℓ0 st0 ℓW stW lc' lc hMem0 hMemW (Or.inl ⟨a, ast, hIn0, hLookLc'⟩) hWitW
                  have hHomeA := (hHome ℓ0 st0 lid hMem0).1 a ast lc' hIn0 hLookLc'
                  rw [hDel, hHomeA.2] at hDelEq
                  injection hDelEq with haEq
                  exact hNeA haEq
          · intro p pst lc' hMemP hLookLc'
            have hMemP0 : (p, pst) ∈ st0.prins := by
              cases h1 : mapLookup a0 st0.agents with
              | none => simp only [h1] at hMemP; exact hMemP
              | some ast =>
                simp only [h1] at hMemP
                cases h2 : mapLookup lid ast.heldLinks <;> (simp only [h2] at hMemP; exact hMemP)
            exfalso
            have hDelEq := hUniq lid ℓ0 st0 ℓW stW lc' lc hMem0 hMemW (Or.inr ⟨p, pst, hMemP0, hLookLc'⟩) hWitW
            have hHomeP := (hHome ℓ0 st0 lid hMem0).2 p pst lc' hMemP0 hLookLc'
            rw [hDel, hHomeP.2] at hDelEq
            cases hDelEq
        | root p0 =>
          dsimp only
          constructor
          · intro a ast lc' hMemA hLookLc'
            have hMemA0 : (a, ast) ∈ st0.agents := by
              cases h1 : mapLookup p0 st0.prins with
              | none => simp only [h1] at hMemA; exact hMemA
              | some pst =>
                simp only [h1] at hMemA
                cases h2 : mapLookup lid pst.heldLinks <;> (simp only [h2] at hMemA; exact hMemA)
            exfalso
            have hDelEq := hUniq lid ℓ0 st0 ℓW stW lc' lc hMem0 hMemW (Or.inl ⟨a, ast, hMemA0, hLookLc'⟩) hWitW
            have hHomeA := (hHome ℓ0 st0 lid hMem0).1 a ast lc' hMemA0 hLookLc'
            rw [hDel, hHomeA.2] at hDelEq
            cases hDelEq
          · intro p pst lc' hMemP hLookLc'
            cases hP0 : mapLookup p0 st0.prins with
            | none =>
              simp only [hP0] at hMemP
              have hDelEq := hUniq lid ℓ0 st0 ℓW stW lc' lc hMem0 hMemW (Or.inr ⟨p, pst, hMemP, hLookLc'⟩) hWitW
              have hHomeP := (hHome ℓ0 st0 lid hMem0).2 p pst lc' hMemP hLookLc'
              rw [hDel, hHomeP.2] at hDelEq
              injection hDelEq with hpEq; subst hpEq
              have hLP := mem_of_noDupList_fst_eq_mapLookup (hND ℓ0 st0 hMem0).2 hMemP
              rw [hP0] at hLP; cases hLP
            | some pst0 =>
              simp only [hP0] at hMemP
              cases hL0 : mapLookup lid pst0.heldLinks with
              | none =>
                simp only [hL0] at hMemP
                have hDelEq := hUniq lid ℓ0 st0 ℓW stW lc' lc hMem0 hMemW (Or.inr ⟨p, pst, hMemP, hLookLc'⟩) hWitW
                have hHomeP := (hHome ℓ0 st0 lid hMem0).2 p pst lc' hMemP hLookLc'
                rw [hDel, hHomeP.2] at hDelEq
                injection hDelEq with hpEq; subst hpEq
                have hLP := mem_of_noDupList_fst_eq_mapLookup (hND ℓ0 st0 hMem0).2 hMemP
                rw [hP0] at hLP; injection hLP with hPstEq; subst hPstEq
                rw [hL0] at hLookLc'; cases hLookLc'
              | some lcOld =>
                simp only [hL0] at hMemP
                cases mem_mapSet_iff.mp hMemP with
                | inl hHead =>
                  injection hHead with hpEq hPstEq; subst hpEq hPstEq
                  rw [mapLookup_set_self] at hLookLc'
                  injection hLookLc' with hLcEq; subst hLcEq; rfl
                | inr hOther =>
                  rcases hOther with ⟨hIn0, hNeP⟩
                  exfalso
                  have hDelEq := hUniq lid ℓ0 st0 ℓW stW lc' lc hMem0 hMemW (Or.inr ⟨p, pst, hIn0, hLookLc'⟩) hWitW
                  have hHomeP := (hHome ℓ0 st0 lid hMem0).2 p pst lc' hIn0 hLookLc'
                  rw [hDel, hHomeP.2] at hDelEq
                  injection hDelEq with hpEq
                  exact hNeP hpEq
    · rw [mapLookup_streamMapSet_ne hEqL] at hLook1
      have hMem0 : (ℓ, st1) ∈ M.streams := (SortedStreams_mem_iff_lookup hSort).mpr hLook1
      constructor
      · intro a ast lc' hMemA hLookLc'
        exfalso
        have hDelEq := hUniq lid ℓ st1 ℓW stW lc' lc hMem0 hMemW (Or.inl ⟨a, ast, hMemA, hLookLc'⟩) hWitW
        have hHomeA := (hHome ℓ st1 lid hMem0).1 a ast lc' hMemA hLookLc'
        apply hEqL
        rw [hHomeA.1]
        dsimp only [ℓ0]
        rw [← hDelEq, hHomeA.2]; rfl
      · intro p pst lc' hMemP hLookLc'
        exfalso
        have hDelEq := hUniq lid ℓ st1 ℓW stW lc' lc hMem0 hMemW (Or.inr ⟨p, pst, hMemP, hLookLc'⟩) hWitW
        have hHomeP := (hHome ℓ st1 lid hMem0).2 p pst lc' hMemP hLookLc'
        apply hEqL
        rw [hHomeP.1]
        dsimp only [ℓ0]
        rw [← hDelEq, hHomeP.2]; rfl
  -- Now show `scEvs` preserves `hEveryInM1` and `SortedStreams`
  have hPreserveScEvs : ∀ (es : List CommittedEvent) (Ma : MatState),
      SortedStreams Ma.streams →
      (∀ e ∈ es, ∀ ℓ st,
        (applyLocal cfg ℓ st e).agents = st.agents ∧ (applyLocal cfg ℓ st e).prins = st.prins) →
      (∀ ℓ stA, (ℓ, stA) ∈ Ma.streams →
        (∀ a ast lc', (a, ast) ∈ stA.agents → mapLookup lid ast.heldLinks = some lc' → lc'.globalRevoked = true) ∧
        (∀ p pst lc', (p, pst) ∈ stA.prins → mapLookup lid pst.heldLinks = some lc' → lc'.globalRevoked = true)) →
      ∀ ℓ stB, (ℓ, stB) ∈ ((es.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) Ma).streams →
        (∀ a ast lc', (a, ast) ∈ stB.agents → mapLookup lid ast.heldLinks = some lc' → lc'.globalRevoked = true) ∧
        (∀ p pst lc', (p, pst) ∈ stB.prins → mapLookup lid pst.heldLinks = some lc' → lc'.globalRevoked = true) := by
    intro es
    induction es with
    | nil => intro Ma _ _ hInv; exact hInv
    | cons e rest ih =>
      intro Ma hSortA hSc hInv
      simp only [List.map_cons, List.foldl_cons]
      let Mb := applyGlobal cfg Ma (eventStream e, e)
      have hSortB : SortedStreams Mb.streams := SortedStreams_streamMapSet _ _ hSortA
      apply ih Mb hSortB (fun e' he' => hSc e' (List.Mem.tail _ he'))
      intro ℓ stB hMemB
      have hLB := (SortedStreams_mem_iff_lookup hSortB).mp hMemB
      dsimp only [Mb, applyGlobal] at hLB
      by_cases hEq : ℓ = eventStream e
      · rw [hEq, mapLookup_streamMapSet_self] at hLB
        injection hLB with hStEq; subst hStEq
        rw [← hEq]
        obtain ⟨hAgEq, hPrEq⟩ := hSc e (List.Mem.head rest) ℓ (localAt cfg Ma ℓ)
        rw [hAgEq, hPrEq]
        unfold localAt
        cases hLA : mapLookup ℓ Ma.streams with
        | some stA => exact hInv ℓ stA ((SortedStreams_mem_iff_lookup hSortA).mpr hLA)
        | none =>
          -- `initLocal` has `agents = []` and `heldLinks = []` on all `prins`
          constructor
          · intro a ast _ hm; unfold initLocal at hm; cases hm
          · intro p pst lc' hm hL
            unfold initLocal at hm
            dsimp only at hm
            have hEmptyPrins : ∀ (ps : List (PrincipalId × List CredRule × PubKey)),
                ∀ p0 pst0, (p0, pst0) ∈ ps.foldr (fun (p1, bind, pkRec) acc =>
                  if prinLog p1 == ℓ then
                    mapSet p1 ({ authBinding := dedup bind, prinRecKey := pkRec, prinNonce := 0, sessions := [], heldLinks := [] } : PrinLocalState) acc
                  else acc) [] → pst0.heldLinks = [] := by
              intro ps
              induction ps with
              | nil => intro _ _ h; cases h
              | cons hd tl ihP =>
                rcases hd with ⟨p1, bind, pkRec⟩
                intro p0 pst0 hM
                simp only [List.foldr_cons] at hM
                split at hM
                · cases mem_mapSet_iff.mp hM with
                  | inl hEq0 => injection hEq0 with _ hPst; subst hPst; rfl
                  | inr hSub => exact ihP p0 pst0 hSub.1
                · exact ihP p0 pst0 hM
            rw [hEmptyPrins _ p pst hm] at hL
            cases hL
      · rw [mapLookup_streamMapSet_ne hEq] at hLB
        exact hInv ℓ stB ((SortedStreams_mem_iff_lookup hSortA).mpr hLB)
  have hM'Inv := hPreserveScEvs scEvs M1 (SortedStreams_streamMapSet ℓ0 _ hSort) hScOnly hEveryInM1
  cases hFind' : M'.findLinkCore lid with
  | none => simp
  | some lc' =>
    obtain ⟨ℓ', st', hMem', hDisj'⟩ := findLinkCore_some_witness M' hFind'
    have hRevTrue : lc'.globalRevoked = true := by
      cases hDisj' with
      | inl hAg =>
        obtain ⟨a, ast, hm, hL⟩ := hAg
        exact (hM'Inv ℓ' st' hMem').1 a ast lc' hm hL
      | inr hPr =>
        obtain ⟨p, pst, hm, hL⟩ := hPr
        exact (hM'Inv ℓ' st' hMem').2 p pst lc' hm hL
    simp [hRevTrue]

theorem verifyDirectPrinAuth_evs_shape {cfg : Config} {M : MatState} {p : PrincipalId}
    {auth : PrinProof} {op : CoreOp} {evs : List CommittedEvent}
    (h : verifyDirectPrinAuth cfg M p auth op = some evs) :
    (∀ tok, auth = .activeSess tok → evs = []) ∧
    (∀ pk sig, auth = .bootSig pk sig → evs = [.evIncPrinNonce (prinLog p) p]) := by
  unfold verifyDirectPrinAuth at h
  split at h
  · simp at h
  · constructor
    · intro tok hA
      subst hA
      cases hPS : M.prinState cfg p with
      | none => rw [hPS] at h; simp at h
      | some pst =>
        rw [hPS] at h; dsimp only at h
        cases hT : mapLookup tok pst.sessions with
        | none => rw [hT] at h; simp at h
        | some expAt =>
          rw [hT] at h; dsimp only at h
          obtain ⟨_, h⟩ := ite_some_none_eq_some h
          injection h with hEq; exact hEq.symm
    · intro pk sig hA
      subst hA
      cases hPS : M.prinState cfg p with
      | none => rw [hPS] at h; simp at h
      | some pst =>
        rw [hPS] at h; dsimp only at h
        obtain ⟨_, h⟩ := ite_some_none_eq_some h
        injection h with hEq; exact hEq.symm

/-- `M30` (`Safe_TransitiveRevocation`):
    (a) For ANY chain `chain` of arbitrary length `m` and ANY intermediate link `lid ∈ chain`,
        if `lid` is globally revoked (or missing) OR revoked (or missing) on `σ`, then
        `evalChain`, `checkScopeRead`, `evalRead`, `resolve` (`= (none, [])`), and `evalSelfKnowledge`
        all fail immediately;
    (b) Immediately after an accepted scope-targeted `opRevokeDelegation (some σ) lid` or
        `lblAgentRevoke a sess (some σ) lid` (under `MatPlacementWF`), OR global `opRevokeDelegation none lid`
        / `lblAgentRevoke a sess none lid` (under `MatPlacementWF` + `LinkCorePlacedWF`),
        `evalChain s'.cfg s'.mat (.agent a') chain σ = none` for EVERY `a'` and EVERY `chain` containing `lid`. -/
/- @tracks M30 -> [C2, C3, P6, P8, P15, P28, P29] -/
theorem Safe_TransitiveRevocation :
    -- (a) Immediate multi-hop chain invalidation across all read/resolution evaluators
    (∀ (s : State) (a : AgentId) (chain : List DelegationId) (lid : DelegationId)
        (σ : ScopeId) (k : SymbolKey) (hint? : Option Nat),
      lid ∈ chain →
      ((s.mat.findLinkCore lid).map (·.globalRevoked) ≠ some false ∨
       ((s.mat.scopeState σ).bind (fun sst => (mapLookup lid sst.linkSlices).map (·.revokedOnScope))) ≠ some false) →
      evalChain s.cfg s.mat (.agent a) chain σ = none ∧
      checkScopeRead s.cfg s.mat (.agent a) (some chain) σ = none ∧
      evalRead s (.agent a) (some chain) σ hint? = none ∧
      resolve s.cfg s.mat (.agent a) (some chain) σ k = (none, []) ∧
      evalSelfKnowledge s (.agent a) (some chain) σ = none) ∧
    -- (b.1) Post-state of scope-specific `opRevokeDelegation (some σ) lid` or `lblAgentRevoke a sess (some σ) lid`
    (∀ (s s' : State) (σ : ScopeId) (lid : DelegationId) (a' : AgentId) (chain : List DelegationId),
      MatPlacementWF s.cfg s.mat →
      lid ∈ chain →
      ((∃ p auth, step s (.lblPrincipal p auth (.opRevokeDelegation (some σ) lid)) = some s') ∨
       (∃ a sess, step s (.lblAgentRevoke a sess (some σ) lid) = some s')) →
      evalChain s'.cfg s'.mat (.agent a') chain σ = none) ∧
    -- (b.2) Post-state of global `opRevokeDelegation none lid` or `lblAgentRevoke a sess none lid` across ALL `σ`
    (∀ (s s' : State) (σ : ScopeId) (lid : DelegationId) (a' : AgentId) (chain : List DelegationId),
      MatPlacementWF s.cfg s.mat →
      LinkCorePlacedWF s.mat →
      lid ∈ chain →
      ((∃ p auth, step s (.lblPrincipal p auth (.opRevokeDelegation none lid)) = some s') ∨
       (∃ a sess, step s (.lblAgentRevoke a sess none lid) = some s')) →
      evalChain s'.cfg s'.mat (.agent a') chain σ = none) := by
  refine ⟨?_, ?_, ?_⟩
  · intro s a chain lid σ k hint? hMem hRev
    have hEC : evalChain s.cfg s.mat (.agent a) chain σ = none :=
      evalChain_none_of_link_revoked_or_missing s.cfg s.mat (.agent a) chain σ lid hMem hRev
    have hCR : checkScopeRead s.cfg s.mat (.agent a) (some chain) σ = none := by
      simp [checkScopeRead, hEC]
    have hER : evalRead s (.agent a) (some chain) σ hint? = none := by
      simp [evalRead, hCR]
    have hRes : resolve s.cfg s.mat (.agent a) (some chain) σ k = (none, []) := by
      simp [resolve, hCR]
    have hSK : evalSelfKnowledge s (.agent a) (some chain) σ = none := by
      simp [evalSelfKnowledge, hCR]
    exact ⟨hEC, hCR, hER, hRes, hSK⟩
  · intro s s' σ lid a' chain hP hMem hStepOr
    have hPreAndCommit :
        ∃ (preEvs : List CommittedEvent) (sst : ScopeLocalState),
          s.mat.scopeState σ = some sst ∧
          (∀ e ∈ preEvs, (∀ ℓ st, (applyLocal s.cfg ℓ st e).scopes = st.scopes) ∧ IsNonInitWellFormedEvent e) ∧
          s' = commitEvents s (preEvs ++ [.evScopeLinkRevoke sst.homeLog σ lid]) := by
      cases hStepOr with
      | inl hPrin =>
        obtain ⟨p, auth, hStep⟩ := hPrin
        unfold step at hStep
        cases auth with
        | prinRecSig _ _ => simp at hStep
        | scopeRecSig v pkRec sig =>
          dsimp only at hStep
          cases hNV : s.mat.nodeState v with
          | none => simp [hNV] at hStep
          | some nst =>
            simp only [hNV] at hStep
            obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
            unfold execCoreOp at hStep; simp at hStep
        | activeSess tok =>
          dsimp only at hStep
          cases hAuth : verifyDirectPrinAuth s.cfg s.mat p (.activeSess tok) (.opRevokeDelegation (some σ) lid) with
          | none => rw [hAuth] at hStep; simp at hStep
          | some authEvs =>
            rw [hAuth] at hStep; dsimp only at hStep
            cases hEx : execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
                true none none .directOrDelegated (.opRevokeDelegation (some σ) lid) with
            | none => rw [hEx] at hStep; simp at hStep
            | some pair =>
              rcases pair with ⟨opEvs, _⟩
              rw [hEx] at hStep; dsimp only at hStep
              injection hStep with hS'Eq; subst hS'Eq
              unfold execCoreOp at hEx; dsimp only at hEx
              cases hLC : s.mat.findLinkCore lid with
              | none => rw [hLC] at hEx; simp at hEx
              | some lc =>
                rw [hLC] at hEx; dsimp only at hEx
                cases hSc : s.mat.scopeState σ with
                | none => rw [hSc] at hEx; simp at hEx
                | some sst =>
                  rw [hSc] at hEx; dsimp only at hEx
                  obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
                  injection hEx with hP0; injection hP0 with hOpEvs _; subst hOpEvs
                  have hNil := (verifyDirectPrinAuth_evs_shape hAuth).1 tok rfl
                  subst hNil
                  exact ⟨[], sst, rfl, (fun _ h => by cases h), rfl⟩
        | bootSig pk sig =>
          dsimp only at hStep
          cases hAuth : verifyDirectPrinAuth s.cfg s.mat p (.bootSig pk sig) (.opRevokeDelegation (some σ) lid) with
          | none => rw [hAuth] at hStep; simp at hStep
          | some authEvs =>
            rw [hAuth] at hStep; dsimp only at hStep
            cases hEx : execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
                true none none .directOrDelegated (.opRevokeDelegation (some σ) lid) with
            | none => rw [hEx] at hStep; simp at hStep
            | some pair =>
              rcases pair with ⟨opEvs, _⟩
              rw [hEx] at hStep; dsimp only at hStep
              injection hStep with hS'Eq; subst hS'Eq
              unfold execCoreOp at hEx; dsimp only at hEx
              cases hLC : s.mat.findLinkCore lid with
              | none => rw [hLC] at hEx; simp at hEx
              | some lc =>
                rw [hLC] at hEx; dsimp only at hEx
                cases hSc : s.mat.scopeState σ with
                | none => rw [hSc] at hEx; simp at hEx
                | some sst =>
                  rw [hSc] at hEx; dsimp only at hEx
                  obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
                  injection hEx with hP0; injection hP0 with hOpEvs _; subst hOpEvs
                  have hSing := (verifyDirectPrinAuth_evs_shape hAuth).2 pk sig rfl
                  subst hSing
                  refine ⟨[.evIncPrinNonce (prinLog p) p], sst, rfl, ?_, rfl⟩
                  intro e he
                  simp only [List.mem_singleton] at he; subst he
                  refine ⟨?_, fun _ _ _ => CommittedEvent.noConfusion,
                    fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
                  intro ℓ st; unfold applyLocal
                  split
                  · rfl
                  · dsimp only; cases mapLookup p st.prins <;> rfl
      | inr hAg =>
        obtain ⟨a, sess, hStep⟩ := hAg
        unfold step at hStep; dsimp only at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases hStA : mapLookup (agentLog a) s.mat.streams with
        | none => simp [hStA] at hStep
        | some stAg =>
          simp only [hStA] at hStep
          cases hAst : mapLookup a stAg.agents with
          | none => simp [hAst] at hStep
          | some ast =>
            simp only [hAst] at hStep
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases hLC : s.mat.findLinkCore lid with
            | none => simp [hLC] at hStep
            | some lc =>
              simp only [hLC] at hStep
              obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
              obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
              cases hSc : s.mat.scopeState σ with
              | none => simp [hSc] at hStep
              | some sst =>
                simp only [hSc] at hStep
                injection hStep with hEq; subst hEq
                refine ⟨[.evIncAgentNonce (agentLog a) a, .evSpendAgentFuel (agentLog a) a 1], sst, rfl, ?_, rfl⟩
                intro e he
                simp only [List.mem_cons, List.not_mem_nil, or_false] at he
                rcases he with rfl | rfl
                · refine ⟨?_, fun _ _ _ => CommittedEvent.noConfusion,
                    fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
                  intro ℓ st; unfold applyLocal; split
                  · rfl
                  · dsimp only; cases mapLookup a st.agents <;> rfl
                · refine ⟨?_, fun _ _ _ => CommittedEvent.noConfusion,
                    fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
                  intro ℓ st; unfold applyLocal; split
                  · rfl
                  · dsimp only; cases mapLookup a st.agents <;> rfl
    obtain ⟨preEvs, sst, hSc, hPreProps, hS'Eq⟩ := hPreAndCommit
    obtain ⟨st0, hL0, hS0⟩ := placement_of_scopeState hP hSc
    let Mpre := (preEvs.map (fun e => (eventStream e, e))).foldl (applyGlobal s.cfg) s.mat
    have hPpre : MatPlacementWF s.cfg Mpre :=
      foldNonInitEvents_preserves_placement s.cfg s.mat preEvs hP (fun e he => (hPreProps e he).2)
    obtain ⟨st1, hL1, hScEq1⟩ :=
      foldEvents_preserves_stream_scopes s.cfg s.mat preEvs (fun e he => (hPreProps e he).1) hL0
    have hS1 : mapLookup σ st1.scopes = some sst := by rw [hScEq1]; exact hS0
    have hRevokedPost := applyGlobal_evScopeLinkRevoke_marks_revoked s.cfg Mpre lid hPpre hL1 hS1
    have hMat' : s'.mat = applyGlobal s.cfg Mpre (sst.homeLog, .evScopeLinkRevoke sst.homeLog σ lid) := by
      rw [hS'Eq]
      unfold commitEvents
      simp [Mpre, List.map_append, List.foldl_append, eventStream]
    have hCfg' : s'.cfg = s.cfg := by rw [hS'Eq]; rfl
    rw [hCfg', hMat']
    exact evalChain_none_of_link_revoked_or_missing s.cfg _ (.agent a') chain σ lid hMem (Or.inr hRevokedPost)
  · intro s s' σ lid a' chain hP hPlaced hMem hStepOr
    have hInitLocalNDAndEmpty : ∀ (ℓ : LogId),
        noDupList ((initLocal s.cfg ℓ).agents.map Prod.fst) = true ∧
        noDupList ((initLocal s.cfg ℓ).prins.map Prod.fst) = true ∧
        (∀ a ast, (a, ast) ∈ (initLocal s.cfg ℓ).agents → ast.heldLinks = []) ∧
        (∀ p pst, (p, pst) ∈ (initLocal s.cfg ℓ).prins → pst.heldLinks = []) := by
      intro ℓ
      unfold initLocal; dsimp only
      refine ⟨rfl, ?_, (fun _ _ h => by cases h), ?_⟩
      · suffices ∀ (ps : List (PrincipalId × List CredRule × PubKey)),
            noDupList ((ps.foldr (fun (p1, bind, pkRec) acc =>
              if prinLog p1 == ℓ then
                mapSet p1 ({ authBinding := dedup bind, prinRecKey := pkRec, prinNonce := 0, sessions := [], heldLinks := [] } : PrinLocalState) acc
              else acc) []).map Prod.fst) = true by
          exact this s.cfg.initPrincipals
        intro ps; induction ps with
        | nil => rfl
        | cons hd tl ih =>
          rcases hd with ⟨p1, b1, k1⟩
          simp only [List.foldr_cons]
          split
          · exact noDupList_fst_mapSet p1 _ ih
          · exact ih
      · suffices ∀ (ps : List (PrincipalId × List CredRule × PubKey)) (p0 : PrincipalId) (pst0 : PrinLocalState),
            (p0, pst0) ∈ ps.foldr (fun (p1, bind, pkRec) acc =>
              if prinLog p1 == ℓ then
                mapSet p1 ({ authBinding := dedup bind, prinRecKey := pkRec, prinNonce := 0, sessions := [], heldLinks := [] } : PrinLocalState) acc
              else acc) [] → pst0.heldLinks = [] by
          exact this s.cfg.initPrincipals
        intro ps; induction ps with
        | nil => intro _ _ h; cases h
        | cons hd tl ih =>
          rcases hd with ⟨p1, b1, k1⟩
          intro p0 pst0 hm
          simp only [List.foldr_cons] at hm
          split at hm
          · cases mem_mapSet_iff.mp hm with
            | inl hEq => injection hEq with _ hPst; subst hPst; rfl
            | inr hSub => exact ih p0 pst0 hSub.1
          · exact ih p0 pst0 hm
    have hPresStep : ∀ (Ma : MatState) (ev : CommittedEvent),
        SortedStreams Ma.streams →
        LinkCorePlacedWF Ma →
        ((∃ p, ev = .evIncPrinNonce (prinLog p) p) ∨
         (∃ a, ev = .evIncAgentNonce (agentLog a) a) ∨
         (∃ a c, ev = .evSpendAgentFuel (agentLog a) a c)) →
        let Mb := applyGlobal s.cfg Ma (eventStream ev, ev)
        SortedStreams Mb.streams ∧
        LinkCorePlacedWF Mb ∧
        (∀ {lc0 : LinkCore}, Ma.findLinkCore lid = some lc0 →
          ∃ lc1, Mb.findLinkCore lid = some lc1 ∧ lc1.delegatee = lc0.delegatee) := by
      intro Ma ev hSortA hPlA hKind
      let ℓ0 := eventStream ev
      let cur := localAt s.cfg Ma ℓ0
      let next := applyLocal s.cfg ℓ0 cur ev
      let Mb := applyGlobal s.cfg Ma (ℓ0, ev)
      have hSortB : SortedStreams Mb.streams := SortedStreams_streamMapSet ℓ0 next hSortA
      have hCurND : noDupList (cur.agents.map Prod.fst) = true ∧
                    noDupList (cur.prins.map Prod.fst) = true := by
        dsimp only [cur, localAt]
        cases hLA : mapLookup ℓ0 Ma.streams with
        | some stA => exact hPlA.1 ℓ0 stA ((SortedStreams_mem_iff_lookup hSortA).mpr hLA)
        | none => exact ⟨(hInitLocalNDAndEmpty ℓ0).1, (hInitLocalNDAndEmpty ℓ0).2.1⟩
      have hCurHome : (∀ a ast lc, (a, ast) ∈ cur.agents → mapLookup lid ast.heldLinks = some lc →
                        ℓ0 = agentLog a ∧ lc.delegatee = .agent a) ∧
                      (∀ p pst lc, (p, pst) ∈ cur.prins → mapLookup lid pst.heldLinks = some lc →
                        ℓ0 = prinLog p ∧ lc.delegatee = .root p) := by
        -- More generally for ANY `lid1`:
        dsimp only [cur, localAt]
        cases hLA : mapLookup ℓ0 Ma.streams with
        | some stA => exact hPlA.2.1 ℓ0 stA lid ((SortedStreams_mem_iff_lookup hSortA).mpr hLA)
        | none =>
          constructor
          · intro a ast _ hm hL
            rw [(hInitLocalNDAndEmpty ℓ0).2.2.1 a ast hm] at hL; cases hL
          · intro p pst _ hm hL
            rw [(hInitLocalNDAndEmpty ℓ0).2.2.2 p pst hm] at hL; cases hL
      have hNextRel :
          noDupList (next.agents.map Prod.fst) = true ∧
          noDupList (next.prins.map Prod.fst) = true ∧
          (∀ a ast, (a, ast) ∈ next.agents → ∃ ast0, (a, ast0) ∈ cur.agents ∧ ast.heldLinks = ast0.heldLinks) ∧
          (∀ a ast0, (a, ast0) ∈ cur.agents → ∃ ast, (a, ast) ∈ next.agents ∧ ast.heldLinks = ast0.heldLinks) ∧
          (∀ p pst, (p, pst) ∈ next.prins → ∃ pst0, (p, pst0) ∈ cur.prins ∧ pst.heldLinks = pst0.heldLinks) ∧
          (∀ p pst0, (p, pst0) ∈ cur.prins → ∃ pst, (p, pst) ∈ next.prins ∧ pst.heldLinks = pst0.heldLinks) := by
        rcases hKind with ⟨p, rfl⟩ | ⟨a, rfl⟩ | ⟨a, c, rfl⟩
        · dsimp only [next, ℓ0, eventStream]
          unfold applyLocal
          have hBne : (eventStream (.evIncPrinNonce (prinLog p) p) != prinLog p) = false := bne_self_eq_false _
          simp only [hBne, Bool.false_eq_true, ↓reduceIte]
          cases hLP : mapLookup p cur.prins with
          | none =>
            exact ⟨hCurND.1, hCurND.2,
              fun a ast h => ⟨ast, h, rfl⟩, fun a ast h => ⟨ast, h, rfl⟩,
              fun q pst h => ⟨pst, h, rfl⟩, fun q pst h => ⟨pst, h, rfl⟩⟩
          | some pstP =>
            refine ⟨hCurND.1, noDupList_fst_mapSet p _ hCurND.2,
              fun a ast h => ⟨ast, h, rfl⟩, fun a ast h => ⟨ast, h, rfl⟩, ?_, ?_⟩
            · intro q pst hm
              cases mem_mapSet_iff.mp hm with
              | inl hEq => injection hEq with hq hp; subst hq hp; exact ⟨pstP, mapLookup_some_mem hLP, rfl⟩
              | inr hSub => exact ⟨pst, hSub.1, rfl⟩
            · intro q pst0 hm
              by_cases hqp : q = p
              · subst hqp
                have hLookEq := mem_of_noDupList_fst_eq_mapLookup hCurND.2 hm
                rw [hLP] at hLookEq; injection hLookEq with hEqP; subst hEqP
                exact ⟨_, mem_mapSet_iff.mpr (Or.inl rfl), rfl⟩
              · exact ⟨pst0, mem_mapSet_iff.mpr (Or.inr ⟨hm, hqp⟩), rfl⟩
        · dsimp only [next, ℓ0, eventStream]
          unfold applyLocal
          have hBne : (eventStream (.evIncAgentNonce (agentLog a) a) != agentLog a) = false := bne_self_eq_false _
          simp only [hBne, Bool.false_eq_true, ↓reduceIte]
          cases hLA : mapLookup a cur.agents with
          | none =>
            exact ⟨hCurND.1, hCurND.2,
              fun b ast h => ⟨ast, h, rfl⟩, fun b ast h => ⟨ast, h, rfl⟩,
              fun q pst h => ⟨pst, h, rfl⟩, fun q pst h => ⟨pst, h, rfl⟩⟩
          | some astA =>
            refine ⟨noDupList_fst_mapSet a _ hCurND.1, hCurND.2, ?_, ?_,
              fun q pst h => ⟨pst, h, rfl⟩, fun q pst h => ⟨pst, h, rfl⟩⟩
            · intro b ast hm
              cases mem_mapSet_iff.mp hm with
              | inl hEq => injection hEq with hb ha; subst hb ha; exact ⟨astA, mapLookup_some_mem hLA, rfl⟩
              | inr hSub => exact ⟨ast, hSub.1, rfl⟩
            · intro b ast0 hm
              by_cases hba : b = a
              · subst hba
                have hLookEq := mem_of_noDupList_fst_eq_mapLookup hCurND.1 hm
                rw [hLA] at hLookEq; injection hLookEq with hEqA; subst hEqA
                exact ⟨_, mem_mapSet_iff.mpr (Or.inl rfl), rfl⟩
              · exact ⟨ast0, mem_mapSet_iff.mpr (Or.inr ⟨hm, hba⟩), rfl⟩
        · dsimp only [next, ℓ0, eventStream]
          unfold applyLocal
          have hBne : (eventStream (.evSpendAgentFuel (agentLog a) a c) != agentLog a) = false := bne_self_eq_false _
          simp only [hBne, Bool.false_eq_true, ↓reduceIte]
          cases hLA : mapLookup a cur.agents with
          | none =>
            exact ⟨hCurND.1, hCurND.2,
              fun b ast h => ⟨ast, h, rfl⟩, fun b ast h => ⟨ast, h, rfl⟩,
              fun q pst h => ⟨pst, h, rfl⟩, fun q pst h => ⟨pst, h, rfl⟩⟩
          | some astA =>
            refine ⟨noDupList_fst_mapSet a _ hCurND.1, hCurND.2, ?_, ?_,
              fun q pst h => ⟨pst, h, rfl⟩, fun q pst h => ⟨pst, h, rfl⟩⟩
            · intro b ast hm
              cases mem_mapSet_iff.mp hm with
              | inl hEq => injection hEq with hb ha; subst hb ha; exact ⟨astA, mapLookup_some_mem hLA, rfl⟩
              | inr hSub => exact ⟨ast, hSub.1, rfl⟩
            · intro b ast0 hm
              by_cases hba : b = a
              · subst hba
                have hLookEq := mem_of_noDupList_fst_eq_mapLookup hCurND.1 hm
                rw [hLA] at hLookEq; injection hLookEq with hEqA; subst hEqA
                exact ⟨_, mem_mapSet_iff.mpr (Or.inl rfl), rfl⟩
              · exact ⟨ast0, mem_mapSet_iff.mpr (Or.inr ⟨hm, hba⟩), rfl⟩
      rcases hNextRel with ⟨hNDAgNext, hNDPrNext, hAgBwd, hAgFwd, hPrBwd, hPrFwd⟩
      have hBackStream : ∀ ℓ stB lid1 lc1, (ℓ, stB) ∈ Mb.streams →
          ((∃ a ast, (a, ast) ∈ stB.agents ∧ mapLookup lid1 ast.heldLinks = some lc1) ∨
           (∃ p pst, (p, pst) ∈ stB.prins ∧ mapLookup lid1 pst.heldLinks = some lc1)) →
          ∃ stA, (ℓ, stA) ∈ Ma.streams ∧
            ((∃ a ast0, (a, ast0) ∈ stA.agents ∧ mapLookup lid1 ast0.heldLinks = some lc1) ∨
             (∃ p pst0, (p, pst0) ∈ stA.prins ∧ mapLookup lid1 pst0.heldLinks = some lc1)) := by
        intro ℓ stB lid1 lc1 hMemB hDisjB
        have hLB := (SortedStreams_mem_iff_lookup hSortB).mp hMemB
        dsimp only [Mb, applyGlobal] at hLB
        by_cases hEq : ℓ = ℓ0
        · rw [hEq, mapLookup_streamMapSet_self] at hLB
          injection hLB with hStEq; subst hStEq
          cases hDisjB with
          | inl hAg =>
            obtain ⟨a, ast, hm, hL⟩ := hAg
            obtain ⟨ast0, hm0, hHl⟩ := hAgBwd a ast hm
            rw [hHl] at hL
            dsimp only [cur, localAt] at hm0
            rw [← hEq] at hm0
            cases hLA : mapLookup ℓ Ma.streams with
            | some stA =>
              rw [hLA] at hm0
              exact ⟨stA, (SortedStreams_mem_iff_lookup hSortA).mpr hLA, Or.inl ⟨a, ast0, hm0, hL⟩⟩
            | none =>
              rw [hLA] at hm0
              rw [(hInitLocalNDAndEmpty ℓ).2.2.1 a ast0 hm0] at hL; cases hL
          | inr hPr =>
            obtain ⟨p, pst, hm, hL⟩ := hPr
            obtain ⟨pst0, hm0, hHl⟩ := hPrBwd p pst hm
            rw [hHl] at hL
            dsimp only [cur, localAt] at hm0
            rw [← hEq] at hm0
            cases hLA : mapLookup ℓ Ma.streams with
            | some stA =>
              rw [hLA] at hm0
              exact ⟨stA, (SortedStreams_mem_iff_lookup hSortA).mpr hLA, Or.inr ⟨p, pst0, hm0, hL⟩⟩
            | none =>
              rw [hLA] at hm0
              rw [(hInitLocalNDAndEmpty ℓ).2.2.2 p pst0 hm0] at hL; cases hL
        · rw [mapLookup_streamMapSet_ne hEq] at hLB
          exact ⟨stB, (SortedStreams_mem_iff_lookup hSortA).mpr hLB, hDisjB⟩
      have hPlB : LinkCorePlacedWF Mb := by
        refine ⟨?_, ?_, ?_⟩
        · intro ℓ stB hMemB
          have hLB := (SortedStreams_mem_iff_lookup hSortB).mp hMemB
          dsimp only [Mb, applyGlobal] at hLB
          by_cases hEq : ℓ = ℓ0
          · rw [hEq, mapLookup_streamMapSet_self] at hLB
            injection hLB with hStEq; subst hStEq; exact ⟨hNDAgNext, hNDPrNext⟩
          · rw [mapLookup_streamMapSet_ne hEq] at hLB
            exact hPlA.1 ℓ stB ((SortedStreams_mem_iff_lookup hSortA).mpr hLB)
        · intro ℓ stB lid1 hMemB
          constructor
          · intro a ast lc1 hm hL
            obtain ⟨stA, hMemA, _⟩ := hBackStream ℓ stB lid1 lc1 hMemB (Or.inl ⟨a, ast, hm, hL⟩)
            have hLB := (SortedStreams_mem_iff_lookup hSortB).mp hMemB
            dsimp only [Mb, applyGlobal] at hLB
            by_cases hEq : ℓ = ℓ0
            · rw [hEq, mapLookup_streamMapSet_self] at hLB
              injection hLB with hStEq; subst hStEq
              obtain ⟨ast0, hm0, hHl⟩ := hAgBwd a ast hm
              rw [hHl] at hL
              dsimp only [cur, localAt] at hm0
              rw [← hEq] at hm0
              have hLA := (SortedStreams_mem_iff_lookup hSortA).mp hMemA
              rw [hLA] at hm0
              exact (hPlA.2.1 ℓ stA lid1 hMemA).1 a ast0 lc1 hm0 hL
            · rw [mapLookup_streamMapSet_ne hEq] at hLB
              exact (hPlA.2.1 ℓ stB lid1 ((SortedStreams_mem_iff_lookup hSortA).mpr hLB)).1 a ast lc1 hm hL
          · intro p pst lc1 hm hL
            obtain ⟨stA, hMemA, _⟩ := hBackStream ℓ stB lid1 lc1 hMemB (Or.inr ⟨p, pst, hm, hL⟩)
            have hLB := (SortedStreams_mem_iff_lookup hSortB).mp hMemB
            dsimp only [Mb, applyGlobal] at hLB
            by_cases hEq : ℓ = ℓ0
            · rw [hEq, mapLookup_streamMapSet_self] at hLB
              injection hLB with hStEq; subst hStEq
              obtain ⟨pst0, hm0, hHl⟩ := hPrBwd p pst hm
              rw [hHl] at hL
              dsimp only [cur, localAt] at hm0
              rw [← hEq] at hm0
              have hLA := (SortedStreams_mem_iff_lookup hSortA).mp hMemA
              rw [hLA] at hm0
              exact (hPlA.2.1 ℓ stA lid1 hMemA).2 p pst0 lc1 hm0 hL
            · rw [mapLookup_streamMapSet_ne hEq] at hLB
              exact (hPlA.2.1 ℓ stB lid1 ((SortedStreams_mem_iff_lookup hSortA).mpr hLB)).2 p pst lc1 hm hL
        · intro lid1 ℓ1 st1 ℓ2 st2 lc1 lc2 hM1 hM2 hD1 hD2
          obtain ⟨stA1, hMA1, hDA1⟩ := hBackStream ℓ1 st1 lid1 lc1 hM1 hD1
          obtain ⟨stA2, hMA2, hDA2⟩ := hBackStream ℓ2 st2 lid1 lc2 hM2 hD2
          exact hPlA.2.2 lid1 ℓ1 stA1 ℓ2 stA2 lc1 lc2 hMA1 hMA2 hDA1 hDA2
      refine ⟨hSortB, hPlB, ?_⟩
      intro lc0 hFindA
      obtain ⟨ℓW, stW, hMemW, hWitW⟩ := findLinkCore_some_witness Ma hFindA
      have hExistsInB : ∃ stWB, (ℓW, stWB) ∈ Mb.streams ∧
          ((∃ a ast, (a, ast) ∈ stWB.agents ∧ mapLookup lid ast.heldLinks = some lc0) ∨
           (∃ p pst, (p, pst) ∈ stWB.prins ∧ mapLookup lid pst.heldLinks = some lc0)) := by
        have hLW := (SortedStreams_mem_iff_lookup hSortA).mp hMemW
        by_cases hEq : ℓW = ℓ0
        · refine ⟨next, (SortedStreams_mem_iff_lookup hSortB).mpr ?_, ?_⟩
          · dsimp only [Mb, applyGlobal]; rw [hEq]; exact mapLookup_streamMapSet_self ℓ0 next Ma.streams
          · have hCurEq : cur = stW := by dsimp only [cur, localAt]; rw [← hEq, hLW]
            cases hWitW with
            | inl hAg =>
              obtain ⟨a, ast0, hm0, hL0⟩ := hAg
              rw [← hCurEq] at hm0
              obtain ⟨ast1, hm1, hHl1⟩ := hAgFwd a ast0 hm0
              exact Or.inl ⟨a, ast1, hm1, by rw [hHl1]; exact hL0⟩
            | inr hPr =>
              obtain ⟨p, pst0, hm0, hL0⟩ := hPr
              rw [← hCurEq] at hm0
              obtain ⟨pst1, hm1, hHl1⟩ := hPrFwd p pst0 hm0
              exact Or.inr ⟨p, pst1, hm1, by rw [hHl1]; exact hL0⟩
        · refine ⟨stW, (SortedStreams_mem_iff_lookup hSortB).mpr ?_, hWitW⟩
          dsimp only [Mb, applyGlobal]
          rw [mapLookup_streamMapSet_ne hEq]
          exact hLW
      obtain ⟨stWB, hMemWB, hWitWB⟩ := hExistsInB
      cases hFindB : Mb.findLinkCore lid with
      | none =>
        exfalso
        have hNoneAll := (findLinkCore_eq_none_iff Mb lid).mp hFindB ℓW stWB hMemWB
        cases hWitWB with
        | inl hAg => obtain ⟨a, ast, hm, hL⟩ := hAg; rw [hNoneAll.1 a ast hm] at hL; cases hL
        | inr hPr => obtain ⟨p, pst, hm, hL⟩ := hPr; rw [hNoneAll.2 p pst hm] at hL; cases hL
      | some lc1 =>
        obtain ⟨ℓ1, st1, hMem1, hWit1⟩ := findLinkCore_some_witness Mb hFindB
        have hDelEq := hPlB.2.2 lid ℓ1 st1 ℓW stWB lc1 lc0 hMem1 hMemWB hWit1 hWitWB
        exact ⟨lc1, rfl, hDelEq⟩
    have hScEvsProp : ∀ (lcs : LinkCore),
        ∀ e ∈ (lcs.scopes.filterMap fun σ0 =>
          match s.mat.scopeState σ0 with
          | some sst0 => some (CommittedEvent.evScopeLinkRevoke sst0.homeLog σ0 lid)
          | none => none),
        ∀ ℓ st, (applyLocal s.cfg ℓ st e).agents = st.agents ∧ (applyLocal s.cfg ℓ st e).prins = st.prins := by
      intro lcs e he ℓ st
      rw [List.mem_filterMap] at he
      obtain ⟨σ0, _, hOpt⟩ := he
      cases hSc0 : s.mat.scopeState σ0 with
      | none => simp [hSc0] at hOpt
      | some sst0 =>
        simp only [hSc0] at hOpt; injection hOpt with hE; subst hE
        unfold applyLocal
        split
        · exact ⟨rfl, rfl⟩
        · dsimp only; cases mapLookup σ0 st.scopes <;> exact ⟨rfl, rfl⟩
    have hDecomp :
        ∃ (Mpre : MatState) (lc : LinkCore) (lcPre : LinkCore) (scEvs : List CommittedEvent),
          SortedStreams Mpre.streams ∧
          LinkCorePlacedWF Mpre ∧
          Mpre.findLinkCore lid = some lcPre ∧
          lcPre.delegatee = lc.delegatee ∧
          (∀ e ∈ scEvs, ∀ ℓ st,
            (applyLocal s.cfg ℓ st e).agents = st.agents ∧ (applyLocal s.cfg ℓ st e).prins = st.prins) ∧
          s'.cfg = s.cfg ∧
          s'.mat = ((CommittedEvent.evLinkGlobalRevoked (actorLog lc.delegatee) lc.delegatee lid :: scEvs).map
            (fun e => (eventStream e, e))).foldl (applyGlobal s.cfg) Mpre := by
      cases hStepOr with
      | inl hPrin =>
        obtain ⟨p, auth, hStep⟩ := hPrin
        unfold step at hStep
        cases auth with
        | prinRecSig _ _ => simp at hStep
        | scopeRecSig v _ _ =>
          dsimp only at hStep
          cases hNV : s.mat.nodeState v with
          | none => simp [hNV] at hStep
          | some _ =>
            simp only [hNV] at hStep
            obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
            unfold execCoreOp at hStep; simp at hStep
        | activeSess tok =>
          dsimp only at hStep
          cases hAuth : verifyDirectPrinAuth s.cfg s.mat p (.activeSess tok) (.opRevokeDelegation none lid) with
          | none => rw [hAuth] at hStep; simp at hStep
          | some authEvs =>
            rw [hAuth] at hStep; dsimp only at hStep
            cases hEx : execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
                true none none .directOrDelegated (.opRevokeDelegation none lid) with
            | none => rw [hEx] at hStep; simp at hStep
            | some pair =>
              rcases pair with ⟨opEvs, _⟩
              rw [hEx] at hStep; dsimp only at hStep
              injection hStep with hS'Eq; subst hS'Eq
              unfold execCoreOp at hEx; dsimp only at hEx
              cases hLC : s.mat.findLinkCore lid with
              | none => rw [hLC] at hEx; simp at hEx
              | some lc =>
                rw [hLC] at hEx; dsimp only at hEx
                obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
                injection hEx with hP0; injection hP0 with hOpEvs _; subst hOpEvs
                have hAuthNil := (verifyDirectPrinAuth_evs_shape hAuth).1 tok rfl
                subst hAuthNil
                exact ⟨s.mat, lc, lc, _, hP.sorted, hPlaced, hLC, rfl, hScEvsProp lc, rfl, rfl⟩
        | bootSig pk sig =>
          dsimp only at hStep
          cases hAuth : verifyDirectPrinAuth s.cfg s.mat p (.bootSig pk sig) (.opRevokeDelegation none lid) with
          | none => rw [hAuth] at hStep; simp at hStep
          | some authEvs =>
            rw [hAuth] at hStep; dsimp only at hStep
            cases hEx : execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
                true none none .directOrDelegated (.opRevokeDelegation none lid) with
            | none => rw [hEx] at hStep; simp at hStep
            | some pair =>
              rcases pair with ⟨opEvs, _⟩
              rw [hEx] at hStep; dsimp only at hStep
              injection hStep with hS'Eq; subst hS'Eq
              unfold execCoreOp at hEx; dsimp only at hEx
              cases hLC : s.mat.findLinkCore lid with
              | none => rw [hLC] at hEx; simp at hEx
              | some lc =>
                rw [hLC] at hEx; dsimp only at hEx
                obtain ⟨_, hEx⟩ := ite_some_none_eq_some hEx
                injection hEx with hP0; injection hP0 with hOpEvs _; subst hOpEvs
                have hAuthSing := (verifyDirectPrinAuth_evs_shape hAuth).2 pk sig rfl
                subst hAuthSing
                obtain ⟨hSort1, hPl1, hFind1⟩ :=
                  hPresStep s.mat (.evIncPrinNonce (prinLog p) p) hP.sorted hPlaced (Or.inl ⟨p, rfl⟩)
                obtain ⟨lc1, hF1, hDel1⟩ := hFind1 hLC
                exact ⟨_, lc, lc1, _, hSort1, hPl1, hF1, hDel1, hScEvsProp lc, rfl, rfl⟩
      | inr hAg =>
        obtain ⟨a, sess, hStep⟩ := hAg
        unfold step at hStep; dsimp only at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases hStA : mapLookup (agentLog a) s.mat.streams with
        | none => simp [hStA] at hStep
        | some stAg =>
          simp only [hStA] at hStep
          cases hAst : mapLookup a stAg.agents with
          | none => simp [hAst] at hStep
          | some _ =>
            simp only [hAst] at hStep
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases hLC : s.mat.findLinkCore lid with
            | none => simp [hLC] at hStep
            | some lc =>
              simp only [hLC] at hStep
              obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
              injection hStep with hEq; subst hEq
              obtain ⟨hSort1, hPl1, hFind1⟩ :=
                hPresStep s.mat (.evIncAgentNonce (agentLog a) a) hP.sorted hPlaced (Or.inr (Or.inl ⟨a, rfl⟩))
              obtain ⟨lc1, hF1, hDel1⟩ := hFind1 hLC
              obtain ⟨hSort2, hPl2, hFind2⟩ :=
                hPresStep _ (.evSpendAgentFuel (agentLog a) a 1) hSort1 hPl1 (Or.inr (Or.inr ⟨a, 1, rfl⟩))
              obtain ⟨lc2, hF2, hDel2⟩ := hFind2 hF1
              exact ⟨_, lc, lc2, _, hSort2, hPl2, hF2, hDel2.trans hDel1, hScEvsProp lc, rfl, rfl⟩
    obtain ⟨Mpre, lc, lcPre, scEvs, hSortPre, hPlPre, hFindPre, hDelEq, hScProp, hCfg', hMat'⟩ := hDecomp
    rw [hCfg', hMat', ← hDelEq]
    have hGlobRev := applyGlobal_globalRevoke_marks_all s.cfg Mpre hSortPre hPlPre hFindPre scEvs hScProp
    exact evalChain_none_of_link_revoked_or_missing s.cfg _ (.agent a') chain σ lid hMem (Or.inl hGlobRev)

/-! ### Epoch-Watermark Isolation & Revocation Exclusion (`Safe_GrantWatermarkAndRevocationEpoch`) -/

/-- Reachable scope invariant (`CE11` / `M30`): on every reachable state, `sst.data` has
    duplicate-free keys and every committed datum, artifact, overlay entry, export snapshot
    overlay/closure entry, anchored closure entry, and inbound ask record on `sst` has write
    epoch `≤ sst.scopeEpoch`. -/
def ScopeWriteEpochsWF (sst : ScopeLocalState) : Prop :=
  noDupList (sst.data.map Prod.fst) = true ∧
  (∀ k v ew, (k, (v, ew)) ∈ sst.data → ew ≤ sst.scopeEpoch) ∧
  (∀ d art ew, (d, (art, ew)) ∈ sst.scopeArtifacts → ew ≤ sst.scopeEpoch) ∧
  (∀ k cell ew, (k, (cell, ew)) ∈ sst.ov → ew ≤ sst.scopeEpoch) ∧
  (∀ t snap, (t, snap) ∈ sst.expSnaps →
    (∀ k cell ew, (k, (cell, ew)) ∈ snap.ov → ew ≤ sst.scopeEpoch) ∧
    (∀ k d ew, (k, (d, ew)) ∈ snap.anchoredClosure → ew ≤ sst.scopeEpoch)) ∧
  (∀ k d ew, (k, (d, ew)) ∈ sst.anchoredClosure → ew ≤ sst.scopeEpoch) ∧
  (∀ q rec, (q, rec) ∈ sst.inbox → rec.writeEpoch ≤ sst.scopeEpoch)

def MatScopeWriteEpochsWF (M : MatState) : Prop :=
  ∀ ℓ st σ sst, mapLookup ℓ M.streams = some st → (σ, sst) ∈ st.scopes → ScopeWriteEpochsWF sst

/-- Predicate characterizing every label that creates delegation `spec` (direct principal,
    delegated agent, reactive agent, or invoked artifact `.mopDelegate`). -/
def IsCreateDelegationFor (spec : DelegationLinkSpec) : Label → Prop
  | .lblPrincipal _ _ (.opCreateDelegation sp) => sp = spec
  | .lblDelegated _ _ _ (.opCreateDelegation sp) => sp = spec
  | .lblReactive _ _ _ _ (.opCreateDelegation sp) => sp = spec
  | .lblArtifactOp _ (.mopDelegate sp) => sp = spec
  | _ => False

private theorem scopeState_some_lookup_ce11 {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) {σ : ScopeId} {sst : ScopeLocalState}
    (hSc : M.scopeState σ = some sst) :
    ∃ st, mapLookup sst.homeLog M.streams = some st ∧ mapLookup σ st.scopes = some sst := by
  unfold MatState.scopeState at hSc
  suffices ∀ ms, MatState.scopeState.go σ ms = some sst →
      ∃ st, (sst.homeLog, st) ∈ ms ∧ mapLookup σ st.scopes = some sst by
    obtain ⟨st, hMem, hLook⟩ := this M.streams hSc
    exact ⟨st, (SortedStreams_mem_iff_lookup hP.sorted).mp hMem, hLook⟩
  intro ms
  induction ms with
  | nil => intro h0; simp [MatState.scopeState.go] at h0
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    intro h0
    unfold MatState.scopeState.go at h0
    cases hL : mapLookup σ st.scopes with
    | none =>
      rw [hL] at h0
      obtain ⟨st', hM, hLk⟩ := ih h0
      exact ⟨st', List.Mem.tail _ hM, hLk⟩
    | some s0 =>
      rw [hL] at h0
      by_cases hEq : (ℓ == s0.homeLog) = true
      · simp only [hEq, ↓reduceIte] at h0
        injection h0 with hS; subst hS
        have hEqL : ℓ = s0.homeLog := eq_of_beq hEq
        subst hEqL
        exact ⟨st, List.Mem.head tl, hL⟩
      · have hEqF := Bool.eq_false_iff.mpr hEq
        simp only [hEqF, Bool.false_eq_true, ↓reduceIte] at h0
        obtain ⟨st', hM, hLk⟩ := ih h0
        exact ⟨st', List.Mem.tail _ hM, hLk⟩

private theorem nodeState_some_lookup_ce11 {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) {v : NodeId} {nst : NodeLocalState}
    (hNd : M.nodeState v = some nst) :
    ∃ st, mapLookup nst.homeLog M.streams = some st ∧ mapLookup v st.nodes = some nst := by
  unfold MatState.nodeState at hNd
  suffices ∀ ms, MatState.nodeState.go v ms = some nst →
      ∃ st, (nst.homeLog, st) ∈ ms ∧ mapLookup v st.nodes = some nst by
    obtain ⟨st, hMem, hLook⟩ := this M.streams hNd
    exact ⟨st, (SortedStreams_mem_iff_lookup hP.sorted).mp hMem, hLook⟩
  intro ms
  induction ms with
  | nil => intro h0; simp [MatState.nodeState.go] at h0
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    intro h0
    unfold MatState.nodeState.go at h0
    cases hL : mapLookup v st.nodes with
    | none =>
      rw [hL] at h0
      obtain ⟨st', hM, hLk⟩ := ih h0
      exact ⟨st', List.Mem.tail _ hM, hLk⟩
    | some n0 =>
      rw [hL] at h0
      by_cases hEq : (ℓ == n0.homeLog) = true
      · simp only [hEq, ↓reduceIte] at h0
        injection h0 with hN; subst hN
        have hEqL : ℓ = n0.homeLog := eq_of_beq hEq
        subst hEqL
        exact ⟨st, List.Mem.head tl, hL⟩
      · have hEqF := Bool.eq_false_iff.mpr hEq
        simp only [hEqF, Bool.false_eq_true, ↓reduceIte] at h0
        obtain ⟨st', hM, hLk⟩ := ih h0
        exact ⟨st', List.Mem.tail _ hM, hLk⟩

private theorem mkInitialScopeState_writeEpochsWF (homeLog : LogId) (owner : NodeId)
    (role : ScopeRole) (initVis : Visibility) (initVisPub : Option Nat)
    (admins : List PrincipalId) (initDeps : List (NodeId × DepEdgeMode)) :
    ScopeWriteEpochsWF (mkInitialScopeState homeLog owner role initVis initVisPub admins initDeps) := by
  unfold mkInitialScopeState
  dsimp only
  by_cases hExp : (role == .exp) = true
  · simp only [hExp, ↓reduceIte]
    refine ⟨by rfl, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · intro _ _ _ h; cases h
    · intro _ _ _ h; cases h
    · intro _ _ _ h; cases h
    · intro t snap hMem
      simp only [List.mem_singleton] at hMem
      injection hMem with _ hSnap; subst hSnap
      exact ⟨fun _ _ _ h => (by cases h), fun _ _ _ h => (by cases h)⟩
    · intro _ _ _ h; cases h
    · intro _ _ h; cases h
  · have hExpF := Bool.eq_false_iff.mpr hExp
    simp only [hExpF, Bool.false_eq_true, ↓reduceIte]
    refine ⟨by rfl, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · intro _ _ _ h; cases h
    · intro _ _ _ h; cases h
    · intro _ _ _ h; cases h
    · intro _ _ h; cases h
    · intro _ _ _ h; cases h
    · intro _ _ h; cases h

private theorem mem_mapSet_scopeWriteEpochsWF {σNew : ScopeId} {sstNew : ScopeLocalState}
    {m : List (ScopeId × ScopeLocalState)}
    (hNew : ScopeWriteEpochsWF sstNew)
    (hBase : ∀ σ sst, (σ, sst) ∈ m → ScopeWriteEpochsWF sst) :
    ∀ σ sst, (σ, sst) ∈ mapSet σNew sstNew m → ScopeWriteEpochsWF sst := by
  intro σ sst hMem
  cases mem_mapSet_iff.mp hMem with
  | inl hEq => injection hEq with _ hS; subst hS; exact hNew
  | inr hTl => exact hBase σ sst hTl.1

private theorem initLocal_writeEpochsWF (cfg : Config) (ℓ : LogId) :
    ∀ σ sst, (σ, sst) ∈ (initLocal cfg ℓ).scopes → ScopeWriteEpochsWF sst := by
  unfold initLocal
  dsimp only
  have h0 : ∀ σ sst, (σ, sst) ∈ ([] : List (ScopeId × ScopeLocalState)) → ScopeWriteEpochsWF sst :=
    fun _ _ h => by cases h
  have h1 : ∀ σ sst, (σ, sst) ∈
      (if cfg.v0PrivLog == ℓ then
         mapSet cfg.v0PrivScope (mkInitialScopeState cfg.v0PrivLog v0 .priv d0VisPriv none cfg.initV0Admins []) []
       else []) → ScopeWriteEpochsWF sst := by
    split
    · exact mem_mapSet_scopeWriteEpochsWF (mkInitialScopeState_writeEpochsWF _ _ _ _ _ _ _) h0
    · exact h0
  have h2 : ∀ σ sst, (σ, sst) ∈
      (if cfg.v0ExpLog == ℓ then
         mapSet cfg.v0ExpScope (mkInitialScopeState cfg.v0ExpLog v0 .exp Visibility.publicAuth (some 0) cfg.initV0Admins [])
           (if cfg.v0PrivLog == ℓ then
              mapSet cfg.v0PrivScope (mkInitialScopeState cfg.v0PrivLog v0 .priv d0VisPriv none cfg.initV0Admins []) []
            else [])
       else
         (if cfg.v0PrivLog == ℓ then
            mapSet cfg.v0PrivScope (mkInitialScopeState cfg.v0PrivLog v0 .priv d0VisPriv none cfg.initV0Admins []) []
          else [])) → ScopeWriteEpochsWF sst := by
    split
    · exact mem_mapSet_scopeWriteEpochsWF (mkInitialScopeState_writeEpochsWF _ _ _ _ _ _ _) h1
    · exact h1
  split
  · exact mem_mapSet_scopeWriteEpochsWF (mkInitialScopeState_writeEpochsWF _ _ _ _ _ _ _) h2
  · exact h2

private theorem initMat_scopeWriteEpochsWF (cfg : Config) :
    MatScopeWriteEpochsWF (initMat cfg) := by
  unfold initMat MatScopeWriteEpochsWF
  dsimp only
  suffices ∀ (ls : List LogId) (acc : List (LogId × StreamState)),
      (∀ ℓ st σ sst, mapLookup ℓ acc = some st → (σ, sst) ∈ st.scopes → ScopeWriteEpochsWF sst) →
      ∀ ℓ st σ sst,
        mapLookup ℓ (ls.foldl (fun a ℓ0 => streamMapSet ℓ0 (initLocal cfg ℓ0) a) acc) = some st →
        (σ, sst) ∈ st.scopes → ScopeWriteEpochsWF sst by
    exact this (genesisStreams cfg) [] (fun _ _ _ _ h => by simp [mapLookup] at h)
  intro ls
  induction ls with
  | nil => intro acc hAcc; exact hAcc
  | cons ℓ0 rest ih =>
    intro acc hAcc
    simp only [List.foldl_cons]
    apply ih
    intro ℓ st σ sst hLook hMem
    by_cases hEq : ℓ = ℓ0
    · subst hEq
      rw [mapLookup_streamMapSet_self] at hLook
      injection hLook with hSt; subst hSt
      exact initLocal_writeEpochsWF cfg ℓ σ sst hMem
    · rw [mapLookup_streamMapSet_ne hEq] at hLook
      exact hAcc ℓ st σ sst hLook hMem

private theorem bumpScopeEpoch_writeEpochsWF {sst : ScopeLocalState}
    (hND : noDupList (sst.data.map Prod.fst) = true)
    (hData : ∀ k v ew, (k, (v, ew)) ∈ sst.data → ew ≤ sst.scopeEpoch + 1)
    (hArts : ∀ d art ew, (d, (art, ew)) ∈ sst.scopeArtifacts → ew ≤ sst.scopeEpoch + 1)
    (hOv : ∀ k cell ew, (k, (cell, ew)) ∈ sst.ov → ew ≤ sst.scopeEpoch + 1)
    (hSnaps : ∀ t snap, (t, snap) ∈ sst.expSnaps →
      (∀ k cell ew, (k, (cell, ew)) ∈ snap.ov → ew ≤ sst.scopeEpoch + 1) ∧
      (∀ k d ew, (k, (d, ew)) ∈ snap.anchoredClosure → ew ≤ sst.scopeEpoch + 1))
    (hAnc : ∀ k d ew, (k, (d, ew)) ∈ sst.anchoredClosure → ew ≤ sst.scopeEpoch + 1)
    (hInb : ∀ q rec, (q, rec) ∈ sst.inbox → rec.writeEpoch ≤ sst.scopeEpoch + 1) :
    ScopeWriteEpochsWF (bumpScopeEpoch sst) := by
  unfold bumpScopeEpoch
  dsimp only
  by_cases hExp : (sst.role == .exp) = true
  · simp only [hExp, ↓reduceIte]
    refine ⟨hND, hData, hArts, hOv, ?_, hAnc, hInb⟩
    intro t snap hMem
    cases mem_mapSet_iff.mp hMem with
    | inl hEq =>
      injection hEq with _ hSnap; subst hSnap
      exact ⟨hOv, hAnc⟩
    | inr hTl => exact hSnaps t snap hTl.1
  · have hExpF := Bool.eq_false_iff.mpr hExp
    simp only [hExpF, Bool.false_eq_true, ↓reduceIte]
    exact ⟨hND, hData, hArts, hOv, hSnaps, hAnc, hInb⟩

private theorem bumpScopeEpoch_writeEpochsWF_of_prev {sst : ScopeLocalState}
    (h : ScopeWriteEpochsWF sst) :
    ScopeWriteEpochsWF (bumpScopeEpoch sst) := by
  rcases h with ⟨hND, hD, hA, hO, hS, hC, hI⟩
  apply bumpScopeEpoch_writeEpochsWF hND
  · intro k v ew hm; exact Nat.le_succ_of_le (hD k v ew hm)
  · intro d art ew hm; exact Nat.le_succ_of_le (hA d art ew hm)
  · intro k c ew hm; exact Nat.le_succ_of_le (hO k c ew hm)
  · intro t snap hm
    obtain ⟨hSO, hSC⟩ := hS t snap hm
    exact ⟨fun k c ew h1 => Nat.le_succ_of_le (hSO k c ew h1),
           fun k d ew h2 => Nat.le_succ_of_le (hSC k d ew h2)⟩
  · intro k d ew hm; exact Nat.le_succ_of_le (hC k d ew hm)
  · intro q rec hm; exact Nat.le_succ_of_le (hI q rec hm)

private theorem applyPolicyPatch_writeEpochsWF (sst : ScopeLocalState) (patch : PolicyPatch)
    (h : ScopeWriteEpochsWF sst) :
    ScopeWriteEpochsWF (applyPolicyPatch sst patch) := by
  unfold applyPolicyPatch
  dsimp only
  cases patch with
  | setAdmins _ => exact bumpScopeEpoch_writeEpochsWF_of_prev h
  | setVis newVisRaw histMode =>
    dsimp only
    cases (newVisRaw.norm).extraReaders <;> exact bumpScopeEpoch_writeEpochsWF_of_prev h
  | addAclGrant _ _ _ _ => exact bumpScopeEpoch_writeEpochsWF_of_prev h
  | revokeAclGrant grantee =>
    dsimp only
    cases mapLookup grantee sst.aclGrants <;> exact bumpScopeEpoch_writeEpochsWF_of_prev h
  | setQuota _ => exact bumpScopeEpoch_writeEpochsWF_of_prev h
  | setAllowReaderAsks _ _ => exact bumpScopeEpoch_writeEpochsWF_of_prev h
  | setWatchQuota _ => exact bumpScopeEpoch_writeEpochsWF_of_prev h
  | setQuorum _ => exact bumpScopeEpoch_writeEpochsWF_of_prev h
  | setRequiredChecks _ => exact bumpScopeEpoch_writeEpochsWF_of_prev h
  | setCascadeSteps _ => exact bumpScopeEpoch_writeEpochsWF_of_prev h
  | setEnrollPolicy _ => exact bumpScopeEpoch_writeEpochsWF_of_prev h

private theorem foldr_mapSet_epoch_le {α κ ν : Type} [DecidableEq κ]
    (keyOf : α → κ) (valOf : α → ν) (ep bound : Nat) (hEp : ep ≤ bound)
    (items : List α) (base : List (κ × (ν × Nat)))
    (hBase : ∀ k v ew, (k, (v, ew)) ∈ base → ew ≤ bound) :
    ∀ k v ew, (k, (v, ew)) ∈ items.foldr (fun x acc => mapSet (keyOf x) (valOf x, ep) acc) base → ew ≤ bound := by
  induction items with
  | nil => exact hBase
  | cons hd tl ih =>
    intro k v ew hMem
    simp only [List.foldr_cons] at hMem
    cases mem_mapSet_iff.mp hMem with
    | inl hEq =>
      injection hEq with _ hPair
      injection hPair with _ hEw
      omega
    | inr hTl => exact ih k v ew hTl.1

private def EventWriteEpochSafe (cfg : Config) (M : MatState) : CommittedEvent → Prop
  | .evInitScope _ _ sst => ScopeWriteEpochsWF sst
  | .evInboundSubmitted ℓ σ _ _ rec =>
    ∀ sst, mapLookup σ (localAt cfg M ℓ).scopes = some sst → rec.writeEpoch ≤ sst.scopeEpoch + 1
  | _ => True

private theorem applyLocal_preserves_scopeWriteEpochsWF (cfg : Config) (M : MatState)
    (ℓ : LogId) (ev : CommittedEvent)
    (hCur : ∀ σ sst, (σ, sst) ∈ (localAt cfg M ℓ).scopes → ScopeWriteEpochsWF sst)
    (hSafe : EventWriteEpochSafe cfg M ev) :
    ∀ σ sst, (σ, sst) ∈ (applyLocal cfg ℓ (localAt cfg M ℓ) ev).scopes → ScopeWriteEpochsWF sst := by
  unfold applyLocal
  by_cases hBne : (eventStream ev != ℓ) = true
  · simp only [hBne, ↓reduceIte]; exact hCur
  · have hBneF := Bool.eq_false_iff.mpr hBne
    have hStreamEq : eventStream ev = ℓ := by
      cases hBeq : (eventStream ev == ℓ)
      · exfalso; apply hBne; unfold bne; simp [hBeq]
      · exact eq_of_beq hBeq
    simp only [hBneF, Bool.false_eq_true, ↓reduceIte]
    cases ev with
    | evInitScope s0 σT sstT =>
      dsimp only [EventWriteEpochSafe] at hSafe
      exact mem_mapSet_scopeWriteEpochsWF hSafe hCur
    | evRecoverScope s0 σT newAdmins resetVis =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        have hW := hCur σT sstT (mapLookup_some_mem hT)
        have hW1 : ScopeWriteEpochsWF
            (if resetVis then
               { sstT with
                 admins := dedup newAdmins
                 vis := sstT.initDefaultVis
                 visPubEpoch := sstT.initDefaultVisPub
                 visReaderEpoch := [] }
             else { sstT with admins := dedup newAdmins }) := by
          split <;> exact hW
        exact mem_mapSet_scopeWriteEpochsWF (bumpScopeEpoch_writeEpochsWF_of_prev hW1) hCur
    | evDataWrite s0 σT k val =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        obtain ⟨hND, hD, hA, hO, hS, hC, hI⟩ := hCur σT sstT (mapLookup_some_mem hT)
        apply mem_mapSet_scopeWriteEpochsWF _ hCur
        apply bumpScopeEpoch_writeEpochsWF
        · exact noDupList_fst_mapSet k (val, sstT.scopeEpoch + 1) hND
        · intro k' v' ew' hm
          cases mem_mapSet_iff.mp hm with
          | inl hEq => injection hEq with _ hp; injection hp with _ he; subst he; exact Nat.le_refl _
          | inr hTl => exact Nat.le_succ_of_le (hD k' v' ew' hTl.1)
        · intro d a ew hm; exact Nat.le_succ_of_le (hA d a ew hm)
        · intro k' c ew hm; exact Nat.le_succ_of_le (hO k' c ew hm)
        · intro t snap hm
          obtain ⟨hSO, hSC⟩ := hS t snap hm
          exact ⟨fun k' c ew h1 => Nat.le_succ_of_le (hSO k' c ew h1),
                 fun k' d ew h2 => Nat.le_succ_of_le (hSC k' d ew h2)⟩
        · intro k' d ew hm; exact Nat.le_succ_of_le (hC k' d ew hm)
        · intro q r hm; exact Nat.le_succ_of_le (hI q r hm)
    | evStoreArtifact s0 σT d art =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        obtain ⟨hND, hD, hA, hO, hS, hC, hI⟩ := hCur σT sstT (mapLookup_some_mem hT)
        apply mem_mapSet_scopeWriteEpochsWF _ hCur
        apply bumpScopeEpoch_writeEpochsWF
        · exact hND
        · intro k' v' ew hm; exact Nat.le_succ_of_le (hD k' v' ew hm)
        · intro d' a' ew' hm
          cases mem_mapSet_iff.mp hm with
          | inl hEq => injection hEq with _ hp; injection hp with _ he; subst he; exact Nat.le_refl _
          | inr hTl => exact Nat.le_succ_of_le (hA d' a' ew' hTl.1)
        · intro k' c ew hm; exact Nat.le_succ_of_le (hO k' c ew hm)
        · intro t snap hm
          obtain ⟨hSO, hSC⟩ := hS t snap hm
          exact ⟨fun k' c ew h1 => Nat.le_succ_of_le (hSO k' c ew h1),
                 fun k' d' ew h2 => Nat.le_succ_of_le (hSC k' d' ew h2)⟩
        · intro k' d' ew hm; exact Nat.le_succ_of_le (hC k' d' ew hm)
        · intro q r hm; exact Nat.le_succ_of_le (hI q r hm)
    | evSetOverlay s0 σT k cell art? =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        obtain ⟨hND, hD, hA, hO, hS, hC, hI⟩ := hCur σT sstT (mapLookup_some_mem hT)
        apply mem_mapSet_scopeWriteEpochsWF _ hCur
        apply bumpScopeEpoch_writeEpochsWF
        · exact hND
        · intro k' v' ew hm; exact Nat.le_succ_of_le (hD k' v' ew hm)
        · intro d' a' ew' hm
          cases art? with
          | none => exact Nat.le_succ_of_le (hA d' a' ew' hm)
          | some da =>
            rcases da with ⟨d0, art0⟩
            cases mem_mapSet_iff.mp hm with
            | inl hEq => injection hEq with _ hp; injection hp with _ he; subst he; exact Nat.le_refl _
            | inr hTl => exact Nat.le_succ_of_le (hA d' a' ew' hTl.1)
        · intro k' c' ew' hm
          cases mem_mapSet_iff.mp hm with
          | inl hEq => injection hEq with _ hp; injection hp with _ he; subst he; exact Nat.le_refl _
          | inr hTl => exact Nat.le_succ_of_le (hO k' c' ew' hTl.1)
        · intro t snap hm
          obtain ⟨hSO, hSC⟩ := hS t snap hm
          exact ⟨fun k' c ew h1 => Nat.le_succ_of_le (hSO k' c ew h1),
                 fun k' d' ew h2 => Nat.le_succ_of_le (hSC k' d' ew h2)⟩
        · intro k' d' ew hm; exact Nat.le_succ_of_le (hC k' d' ew hm)
        · intro q r hm; exact Nat.le_succ_of_le (hI q r hm)
    | evUnoverride s0 σT k =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        obtain ⟨hND, hD, hA, hO, hS, hC, hI⟩ := hCur σT sstT (mapLookup_some_mem hT)
        apply mem_mapSet_scopeWriteEpochsWF _ hCur
        apply bumpScopeEpoch_writeEpochsWF
        · exact hND
        · intro k' v' ew hm; exact Nat.le_succ_of_le (hD k' v' ew hm)
        · intro d' a' ew hm; exact Nat.le_succ_of_le (hA d' a' ew hm)
        · intro k' c' ew' hm
          cases mem_mapSet_iff.mp hm with
          | inl hEq => injection hEq with _ hp; injection hp with _ he; subst he; exact Nat.le_refl _
          | inr hTl => exact Nat.le_succ_of_le (hO k' c' ew' hTl.1)
        · intro t snap hm
          obtain ⟨hSO, hSC⟩ := hS t snap hm
          exact ⟨fun k' c ew h1 => Nat.le_succ_of_le (hSO k' c ew h1),
                 fun k' d' ew h2 => Nat.le_succ_of_le (hSC k' d' ew h2)⟩
        · intro k' d' ew hm; exact Nat.le_succ_of_le (hC k' d' ew hm)
        · intro q r hm; exact Nat.le_succ_of_le (hI q r hm)
    | evPublishChannel s0 σT ch cursor =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        exact mem_mapSet_scopeWriteEpochsWF (bumpScopeEpoch_writeEpochsWF_of_prev (hCur σT sstT (mapLookup_some_mem hT))) hCur
    | evSetDeps s0 σT newDeps =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        exact mem_mapSet_scopeWriteEpochsWF (bumpScopeEpoch_writeEpochsWF_of_prev (hCur σT sstT (mapLookup_some_mem hT))) hCur
    | evManagePolicy s0 σT patch =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        exact mem_mapSet_scopeWriteEpochsWF (applyPolicyPatch_writeEpochsWF sstT patch (hCur σT sstT (mapLookup_some_mem hT))) hCur
    | evScopeLinkSlice s0 σT linkId slice =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        exact mem_mapSet_scopeWriteEpochsWF (hCur σT sstT (mapLookup_some_mem hT)) hCur
    | evScopeLinkRevoke s0 σT linkId =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        exact mem_mapSet_scopeWriteEpochsWF (hCur σT sstT (mapLookup_some_mem hT)) hCur
    | evInboundSubmitted s0 σT qs rid rec =>
      dsimp only [EventWriteEpochSafe] at hSafe
      dsimp only [eventStream] at hStreamEq
      subst hStreamEq
      dsimp only
      cases hT : mapLookup σT (localAt cfg M s0).scopes with
      | none => exact hCur
      | some sstT =>
        obtain ⟨hND, hD, hA, hO, hS, hC, hI⟩ := hCur σT sstT (mapLookup_some_mem hT)
        have hRecLe : rec.writeEpoch ≤ sstT.scopeEpoch + 1 := hSafe sstT hT
        apply mem_mapSet_scopeWriteEpochsWF _ hCur
        apply bumpScopeEpoch_writeEpochsWF
        · exact hND
        · intro k' v' ew hm; exact Nat.le_succ_of_le (hD k' v' ew hm)
        · intro d' a' ew hm; exact Nat.le_succ_of_le (hA d' a' ew hm)
        · intro k' c' ew hm; exact Nat.le_succ_of_le (hO k' c' ew hm)
        · intro t snap hm
          obtain ⟨hSO, hSC⟩ := hS t snap hm
          exact ⟨fun k' c ew h1 => Nat.le_succ_of_le (hSO k' c ew h1),
                 fun k' d' ew h2 => Nat.le_succ_of_le (hSC k' d' ew h2)⟩
        · intro k' d' ew hm; exact Nat.le_succ_of_le (hC k' d' ew hm)
        · intro q' r' hm
          cases mem_mapSet_iff.mp hm with
          | inl hEq => injection hEq with _ hr; subst hr; exact hRecLe
          | inr hTl => exact Nat.le_succ_of_le (hI q' r' hTl.1)
    | evInboundClarified s0 σT qs rid nrp np =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        dsimp only
        cases hI0 : mapLookup (qs, rid) sstT.inbox with
        | none => exact hCur
        | some r0 =>
          obtain ⟨hND, hD, hA, hO, hS, hC, hI⟩ := hCur σT sstT (mapLookup_some_mem hT)
          have hR0 : r0.writeEpoch ≤ sstT.scopeEpoch := hI (qs, rid) r0 (mapLookup_some_mem hI0)
          apply mem_mapSet_scopeWriteEpochsWF _ hCur
          apply bumpScopeEpoch_writeEpochsWF
          · exact hND
          · intro k' v' ew hm; exact Nat.le_succ_of_le (hD k' v' ew hm)
          · intro d' a' ew hm; exact Nat.le_succ_of_le (hA d' a' ew hm)
          · intro k' c' ew hm; exact Nat.le_succ_of_le (hO k' c' ew hm)
          · intro t snap hm
            obtain ⟨hSO, hSC⟩ := hS t snap hm
            exact ⟨fun k' c ew h1 => Nat.le_succ_of_le (hSO k' c ew h1),
                   fun k' d' ew h2 => Nat.le_succ_of_le (hSC k' d' ew h2)⟩
          · intro k' d' ew hm; exact Nat.le_succ_of_le (hC k' d' ew hm)
          · intro q' r' hm
            cases mem_mapSet_iff.mp hm with
            | inl hEq => injection hEq with _ hr; subst hr; exact Nat.le_succ_of_le hR0
            | inr hTl => exact Nat.le_succ_of_le (hI q' r' hTl.1)
    | evInboundTriaged s0 σT qs rid ent =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        dsimp only
        cases hI0 : mapLookup (qs, rid) sstT.inbox with
        | none => exact hCur
        | some r0 =>
          obtain ⟨hND, hD, hA, hO, hS, hC, hI⟩ := hCur σT sstT (mapLookup_some_mem hT)
          have hR0 : r0.writeEpoch ≤ sstT.scopeEpoch := hI (qs, rid) r0 (mapLookup_some_mem hI0)
          apply mem_mapSet_scopeWriteEpochsWF _ hCur
          apply bumpScopeEpoch_writeEpochsWF
          · exact hND
          · intro k' v' ew hm; exact Nat.le_succ_of_le (hD k' v' ew hm)
          · intro d' a' ew hm; exact Nat.le_succ_of_le (hA d' a' ew hm)
          · intro k' c' ew hm; exact Nat.le_succ_of_le (hO k' c' ew hm)
          · intro t snap hm
            obtain ⟨hSO, hSC⟩ := hS t snap hm
            exact ⟨fun k' c ew h1 => Nat.le_succ_of_le (hSO k' c ew h1),
                   fun k' d' ew h2 => Nat.le_succ_of_le (hSC k' d' ew h2)⟩
          · intro k' d' ew hm; exact Nat.le_succ_of_le (hC k' d' ew hm)
          · intro q' r' hm
            cases mem_mapSet_iff.mp hm with
            | inl hEq => injection hEq with _ hr; subst hr; exact Nat.le_succ_of_le hR0
            | inr hTl => exact Nat.le_succ_of_le (hI q' r' hTl.1)
    | evProposePromo s0 σT _ _ =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        exact mem_mapSet_scopeWriteEpochsWF (hCur σT sstT (mapLookup_some_mem hT)) hCur
    | evRecordPromoCheck s0 σT pid _ =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        dsimp only
        cases mapLookup pid sstT.proposals with
        | none => exact hCur
        | some _ =>
          exact mem_mapSet_scopeWriteEpochsWF (hCur σT sstT (mapLookup_some_mem hT)) hCur
    | evApprovePromo s0 σT pid _ =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        dsimp only
        cases mapLookup pid sstT.proposals with
        | none => exact hCur
        | some _ =>
          exact mem_mapSet_scopeWriteEpochsWF (hCur σT sstT (mapLookup_some_mem hT)) hCur
    | evCommitPromo s0 σT pid bnd ac ke =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        obtain ⟨hND, hD, hA, hO, hS, hC, hI⟩ := hCur σT sstT (mapLookup_some_mem hT)
        apply mem_mapSet_scopeWriteEpochsWF _ hCur
        apply bumpScopeEpoch_writeEpochsWF
        · exact hND
        · intro k' v' ew hm; exact Nat.le_succ_of_le (hD k' v' ew hm)
        · exact foldr_mapSet_epoch_le Prod.fst Prod.snd (sstT.scopeEpoch + 1) (sstT.scopeEpoch + 1) (Nat.le_refl _)
            ac sstT.scopeArtifacts (fun d' a' ew hm => Nat.le_succ_of_le (hA d' a' ew hm))
        · exact foldr_mapSet_epoch_le Prod.fst (fun x => OverlayCell.localValue x.2) (sstT.scopeEpoch + 1) (sstT.scopeEpoch + 1) (Nat.le_refl _)
            bnd sstT.ov (fun k' c' ew hm => Nat.le_succ_of_le (hO k' c' ew hm))
        · intro t snap hm
          obtain ⟨hSO, hSC⟩ := hS t snap hm
          exact ⟨fun k' c ew h1 => Nat.le_succ_of_le (hSO k' c ew h1),
                 fun k' d' ew h2 => Nat.le_succ_of_le (hSC k' d' ew h2)⟩
        · exact foldr_mapSet_epoch_le Prod.fst Prod.snd (sstT.scopeEpoch + 1) (sstT.scopeEpoch + 1) (Nat.le_refl _)
            ke sstT.anchoredClosure (fun k' d' ew hm => Nat.le_succ_of_le (hC k' d' ew hm))
        · intro q r hm; exact Nat.le_succ_of_le (hI q r hm)
    | evSubscribeWatch s0 σT _ =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT => exact mem_mapSet_scopeWriteEpochsWF (hCur σT sstT (mapLookup_some_mem hT)) hCur
    | evUnsubscribeWatch s0 σT _ =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT => exact mem_mapSet_scopeWriteEpochsWF (hCur σT sstT (mapLookup_some_mem hT)) hCur
    | evWatchEmitted s0 σT _ =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT => exact mem_mapSet_scopeWriteEpochsWF (hCur σT sstT (mapLookup_some_mem hT)) hCur
    | evWatchConsumed s0 σT _ =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT => exact mem_mapSet_scopeWriteEpochsWF (hCur σT sstT (mapLookup_some_mem hT)) hCur
    | evOpenFrame s0 σT _ =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT => exact mem_mapSet_scopeWriteEpochsWF (hCur σT sstT (mapLookup_some_mem hT)) hCur
    | evFrameStep s0 σT iid _ _ =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        dsimp only
        cases mapLookup iid sstT.invFrames with
        | none => exact hCur
        | some _ => exact mem_mapSet_scopeWriteEpochsWF (hCur σT sstT (mapLookup_some_mem hT)) hCur
    | evCloseFrame s0 σT _ =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT => exact mem_mapSet_scopeWriteEpochsWF (hCur σT sstT (mapLookup_some_mem hT)) hCur
    | evScopeBoundaryReq s0 σT _ =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT => exact mem_mapSet_scopeWriteEpochsWF (hCur σT sstT (mapLookup_some_mem hT)) hCur
    | evScopeBoundaryObs s0 σT rid _ =>
      dsimp only
      cases hT : mapLookup σT (localAt cfg M ℓ).scopes with
      | none => exact hCur
      | some sstT =>
        dsimp only
        cases mapLookup rid sstT.boundaryReqs with
        | none => exact hCur
        | some _ =>
          exact mem_mapSet_scopeWriteEpochsWF (bumpScopeEpoch_writeEpochsWF_of_prev (hCur σT sstT (mapLookup_some_mem hT))) hCur
    | _ =>
      dsimp only
      repeat (first | exact hCur | split)

private theorem applyGlobal_preserves_scopeWriteEpochsWF (cfg : Config) (M : MatState)
    (ev : CommittedEvent) (hM : MatScopeWriteEpochsWF M) (hSafe : EventWriteEpochSafe cfg M ev) :
    MatScopeWriteEpochsWF (applyGlobal cfg M (eventStream ev, ev)) := by
  intro ℓ st σ sst hLook hMem
  unfold applyGlobal at hLook
  dsimp only at hLook
  by_cases hEq : ℓ = eventStream ev
  · rw [hEq, mapLookup_streamMapSet_self] at hLook
    injection hLook with hSt; subst hSt
    rw [← hEq] at hMem
    have hCur : ∀ σ' sst', (σ', sst') ∈ (localAt cfg M ℓ).scopes → ScopeWriteEpochsWF sst' := by
      unfold localAt
      cases hL0 : mapLookup ℓ M.streams with
      | some st0 => exact fun σ' sst' hm => hM ℓ st0 σ' sst' hL0 hm
      | none => exact initLocal_writeEpochsWF cfg ℓ
    exact applyLocal_preserves_scopeWriteEpochsWF cfg M ℓ ev hCur hSafe σ sst hMem
  · rw [mapLookup_streamMapSet_ne hEq] at hLook
    exact hM ℓ st σ sst hLook hMem

private theorem foldUncondSafe_preserves_scopeWriteEpochsWF (cfg : Config) (M : MatState)
    (evs : List CommittedEvent)
    (hM : MatScopeWriteEpochsWF M)
    (hAll : ∀ Ma, ∀ e ∈ evs, EventWriteEpochSafe cfg Ma e) :
    MatScopeWriteEpochsWF ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M) := by
  induction evs generalizing M with
  | nil => exact hM
  | cons e rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    apply ih (applyGlobal cfg M (eventStream e, e))
    · exact applyGlobal_preserves_scopeWriteEpochsWF cfg M e hM (hAll M e (List.Mem.head rest))
    · intro Ma e' he'; exact hAll Ma e' (List.Mem.tail _ he')

private def PreservesAllScopeEpochs : CommittedEvent → Prop
  | .evIncPrinNonce _ _ => True
  | .evIncRecoveryEpoch _ _ => True
  | .evIncAgentNonce _ _ => True
  | .evSpendAgentFuel _ _ _ => True
  | .evWatchConsumed _ _ _ => True
  | .evLinkTriggerInc _ _ _ => True
  | .evFrameStep _ _ _ _ _ => True
  | _ => False

private theorem preservesAllScopeEpochs_uncondSafe (cfg : Config) (M : MatState)
    {e : CommittedEvent} (h : PreservesAllScopeEpochs e) :
    EventWriteEpochSafe cfg M e := by
  cases e <;> simp [PreservesAllScopeEpochs, EventWriteEpochSafe] at h ⊢

private theorem applyGlobal_preserves_scopeEpoch_of_flag (cfg : Config) (M : MatState)
    {e : CommittedEvent} (h : PreservesAllScopeEpochs e) (ℓ : LogId) (σ : ScopeId) :
    ((mapLookup σ (localAt cfg (applyGlobal cfg M (eventStream e, e)) ℓ).scopes).map (·.scopeEpoch)) =
    ((mapLookup σ (localAt cfg M ℓ).scopes).map (·.scopeEpoch)) := by
  unfold applyGlobal
  dsimp only
  by_cases hEq : ℓ = eventStream e
  · rw [hEq, localAt_streamMapSet_self]
    unfold applyLocal
    have hBneF : (eventStream e != eventStream e) = false := bne_self_eq_false (eventStream e)
    simp only [hBneF, Bool.false_eq_true, ↓reduceIte]
    cases e <;> simp [PreservesAllScopeEpochs] at h
    case evWatchConsumed s0 σT wid =>
      dsimp only [eventStream]
      cases hT : mapLookup σT (localAt cfg M s0).scopes with
      | none => rfl
      | some sstT =>
        dsimp only
        by_cases hS : σ = σT
        · subst hS; rw [mapLookup_set_self, hT]; rfl
        · rw [mapLookup_set_ne hS]
    case evFrameStep s0 σT iid rb tb =>
      dsimp only [eventStream]
      cases hT : mapLookup σT (localAt cfg M s0).scopes with
      | none => rfl
      | some sstT =>
        dsimp only
        cases hF : mapLookup iid sstT.invFrames with
        | none => rfl
        | some _ =>
          dsimp only
          by_cases hS : σ = σT
          · subst hS; rw [mapLookup_set_self, hT]; rfl
          · rw [mapLookup_set_ne hS]
    all_goals
      dsimp only
      repeat (first | rfl | split)
  · rw [localAt_streamMapSet_ne cfg M.streams hEq]

private theorem foldFlagged_preserves_scopeEpoch (cfg : Config) (M : MatState)
    (evs : List CommittedEvent)
    (hAll : ∀ e ∈ evs, PreservesAllScopeEpochs e) (ℓ : LogId) (σ : ScopeId) :
    ((mapLookup σ (localAt cfg ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M) ℓ).scopes).map (·.scopeEpoch)) =
    ((mapLookup σ (localAt cfg M ℓ).scopes).map (·.scopeEpoch)) := by
  induction evs generalizing M with
  | nil => rfl
  | cons e rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    rw [ih _ (fun e' he' => hAll e' (List.Mem.tail _ he'))]
    exact applyGlobal_preserves_scopeEpoch_of_flag cfg M (hAll e (List.Mem.head rest)) ℓ σ

private theorem verifyDirectPrinAuth_preservesScopeEpochs {cfg : Config} {M : MatState}
    {p : PrincipalId} {auth : PrinProof} {op : CoreOp} {evs : List CommittedEvent}
    (h : verifyDirectPrinAuth cfg M p auth op = some evs) :
    ∀ e ∈ evs, PreservesAllScopeEpochs e := by
  unfold verifyDirectPrinAuth at h
  obtain ⟨_, h⟩ := ite_none_eq_some h
  cases hP : M.prinState cfg p <;> cases auth <;> simp only [hP] at h <;> try contradiction
  · split at h <;> try contradiction
    obtain ⟨_, h⟩ := ite_some_none_eq_some h
    injection h with hEq; subst hEq
    intro _ hm; cases hm
  · obtain ⟨_, h⟩ := ite_some_none_eq_some h
    injection h with hEq; subst hEq
    intro e hm; simp only [List.mem_singleton] at hm; subst hm
    trivial

private theorem verifySponsorPrinAuth_uncondSafe {cfg : Config} {M : MatState}
    {pSp : PrincipalId} {auth : PrinProof} {vTarget : NodeId} {pNew : PrincipalId}
    {evs : List CommittedEvent}
    (h : verifySponsorPrinAuth cfg M pSp auth vTarget pNew = some evs) :
    ∀ Ma, ∀ e ∈ evs, EventWriteEpochSafe cfg Ma e := by
  unfold verifySponsorPrinAuth at h
  obtain ⟨_, h⟩ := ite_none_eq_some h
  cases hP : M.prinState cfg pSp <;> cases auth <;> simp only [hP] at h <;> try contradiction
  · split at h <;> try contradiction
    obtain ⟨_, h⟩ := ite_some_none_eq_some h
    injection h with hEq; subst hEq
    intro _ _ hm; cases hm
  · obtain ⟨_, h⟩ := ite_some_none_eq_some h
    injection h with hEq; subst hEq
    intro _ e hm; simp only [List.mem_singleton] at hm; subst hm
    trivial

private theorem emitWatchEventsForWrite_uncondSafe (cfg : Config) (M : MatState)
    (σSrc : ScopeId) (kSrc : SymbolKey) (eWrite : Nat) (origin : HopOrigin) :
    ∀ Ma, ∀ e ∈ emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin, EventWriteEpochSafe cfg Ma e := by
  unfold emitWatchEventsForWrite
  cases M.scopeState σSrc with
  | none => intro _ _ hm; cases hm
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
    have hIteMem : ∀ (c : Bool) (p1 p2 : List CommittedEvent × Nat) (e : CommittedEvent),
        e ∈ (if c then p1 else p2).1 → e ∈ p1.1 ∨ e ∈ p2.1 := by
      intro c p1 p2 e hm
      cases c <;> simp only [Bool.false_eq_true, ↓reduceIte] at hm
      · exact Or.inr hm
      · exact Or.inl hm
    have hStepSafe : ∀ (p : List CommittedEvent × Nat) (x : SubId × WatchSub),
        (∀ Ma, ∀ e ∈ p.1, EventWriteEpochSafe cfg Ma e) →
        ∀ Ma, ∀ e ∈ (stepFn p x).1, EventWriteEpochSafe cfg Ma e := by
      intro p x hP
      rcases p with ⟨a, sOff⟩
      rcases x with ⟨_, sub⟩
      intro Ma e hm
      dsimp only [stepFn] at hm
      cases hIteMem _ _ _ e hm with
      | inl h1 =>
        cases List.mem_append.mp h1 with
        | inl ha => exact hP Ma e ha
        | inr hw => simp only [List.mem_singleton] at hw; subst hw; trivial
      | inr h2 => exact hP Ma e h2
    suffices ∀ (subs : List (SubId × WatchSub)) (p : List CommittedEvent × Nat),
        (∀ Ma, ∀ e ∈ p.1, EventWriteEpochSafe cfg Ma e) →
        ∀ Ma, ∀ e ∈ (subs.foldl stepFn p).1, EventWriteEpochSafe cfg Ma e by
      exact this _ ([], sstSrc.nextWatchSeq) (fun _ _ hm => by cases hm)
    intro subs
    induction subs with
    | nil => intro p hP; exact hP
    | cons hd tl ih =>
      intro p hP
      rw [List.foldl_cons]
      exact ih (stepFn p hd) (hStepSafe p hd hP)

private theorem foldCreateDelegationSlices_uncondSafe {cfg : Config} {M : MatState}
    {caller : ActorId} {capAtScope : ScopeId → Option CapMask} {reactiveTaint? : Option ScopeId}
    {linkId : DelegationId} {entries : List (ScopeId × (CapMask × GrantHistoryMode))}
    {sliceEvs : List CommittedEvent} {domScopes : List ScopeId}
    (h : foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId entries = some (sliceEvs, domScopes)) :
    ∀ Ma, ∀ e ∈ sliceEvs, EventWriteEpochSafe cfg Ma e := by
  induction entries generalizing sliceEvs domScopes with
  | nil =>
    unfold foldCreateDelegationSlices at h; simp only [List.foldr_nil, Option.some.injEq, Prod.mk.injEq] at h
    rcases h with ⟨hNil, _⟩; subst hNil
    intro _ _ hm; cases hm
  | cons hd tl ih =>
    rcases hd with ⟨σ, reqMask, hMode⟩
    unfold foldCreateDelegationSlices at h; rw [List.foldr_cons] at h
    have hFE : List.foldr (stepCreateDelegationSlice cfg M caller capAtScope reactiveTaint? linkId)
        (some ([], [])) tl =
        foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId tl := rfl
    rw [hFE] at h
    unfold stepCreateDelegationSlice at h; dsimp only at h
    cases hRec : foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId tl with
    | none => rw [hRec] at h; simp at h
    | some pRec =>
      rcases pRec with ⟨evAcc, scAcc⟩
      cases hSc : M.scopeState σ <;> cases hCC : capAtScope σ <;>
        simp only [hRec, hSc, hCC] at h <;> try contradiction
      obtain ⟨_, h⟩ := ite_some_none_eq_some h
      injection h with hP; injection hP with hEvs _; subst hEvs
      intro Ma e hm
      cases List.mem_cons.mp hm with
      | inl hH => subst hH; trivial
      | inr hT => exact ih hRec Ma e hT

private theorem execCoreOp_writeEpoch_characterization {s : State} {caller : ActorId}
    {rootPrin : PrincipalId} {chain? : Option (List DelegationId)}
    {capAtScope : ScopeId → Option CapMask} {isDirectHuman : Bool}
    {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {op : CoreOp} {opEvs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
      reactiveTaint? hopOrigin op = some (opEvs, extra)) :
    (∀ Ma, ∀ e ∈ opEvs, EventWriteEpochSafe s.cfg Ma e) ∨
    (∃ σInb sstInb qs rid rec,
      s.mat.scopeState σInb = some sstInb ∧
      rec.writeEpoch = sstInb.scopeEpoch + 1 ∧
      opEvs = [.evInboundSubmitted sstInb.homeLog σInb qs rid rec]) := by
  cases op with
  | opCreateNode vNew nodeLog privScope privLog expScope expLog inbScope inbLog anchors possSigs =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    apply Or.inl
    intro Ma e hm
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
    rcases hm with rfl | rfl | rfl | rfl
    · trivial
    · exact mkInitialScopeState_writeEpochsWF _ _ _ _ _ _ _
    · exact mkInitialScopeState_writeEpochsWF _ _ _ _ _ _ _
    · exact mkInitialScopeState_writeEpochsWF _ _ _ _ _ _ _
  | opSubmitInbound vTgt reqId reqPrims payload proofRef visAskRaw allowFwd =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hExec
    | some nstTgt =>
      simp only [hNT] at hExec
      cases hSc : s.mat.scopeState nstTgt.inbScope with
      | none => simp [hSc] at hExec
      | some sstInb =>
        simp only [hSc] at hExec
        cases hCap : capAtScope nstTgt.inbScope with
        | none => simp [hCap] at hExec
        | some cEff =>
          simp only [hCap] at hExec
          cases hEmit : mapLookup vTgt cEff.emitAskCaps with
          | none => simp [hEmit] at hExec
          | some maxVis =>
            simp only [hEmit] at hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            exact Or.inr ⟨nstTgt.inbScope, sstInb, rootPrin, reqId, _, hSc, rfl, rfl⟩
  | opForwardInbound vMid pQSender origId vUp newId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNM : s.mat.nodeState vMid <;> cases hNU : s.mat.nodeState vUp <;>
      simp only [hNM, hNU] at hExec <;> try contradiction
    rename_i nstMid nstUp
    cases h1 : s.mat.scopeState nstMid.inbScope <;>
      cases h2 : s.mat.scopeState nstMid.expScope <;>
      cases h3 : s.mat.scopeState nstUp.inbScope <;>
      cases h4 : capAtScope nstMid.inbScope <;>
      simp only [h1, h2, h3, h4] at hExec <;> try contradiction
    rename_i sstMidInb sstMidExp sstUpInb cMid
    cases hOrig : mapLookup (pQSender, origId) sstMidInb.inbox with
    | none => simp [hOrig] at hExec
    | some _ =>
      simp only [hOrig] at hExec
      split at hExec <;> try contradiction
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      exact Or.inr ⟨nstUp.inbScope, sstUpInb, rootPrin, newId, _, h3, rfl, rfl⟩
  | opCreateDelegation spec =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSl : foldCreateDelegationSlices s.cfg s.mat caller capAtScope reactiveTaint? spec.id spec.scopeCapMap with
    | none => rw [hSl] at hExec; simp at hExec
    | some pSl =>
      rcases pSl with ⟨sliceEvs, domScopes⟩
      rw [hSl] at hExec; dsimp only at hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      apply Or.inl
      intro Ma e hm
      cases List.mem_cons.mp hm with
      | inl hH => subst hH; trivial
      | inr hT => exact foldCreateDelegationSlices_uncondSafe hSl Ma e hT
  | opRevokeDelegation σ? targetLinkId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hLC : s.mat.findLinkCore targetLinkId with
    | none => simp [hLC] at hExec
    | some lc =>
      simp only [hLC] at hExec
      cases σ? with
      | some σ =>
        dsimp only at hExec
        cases hSc : s.mat.scopeState σ with
        | none => simp [hSc] at hExec
        | some _ =>
          simp only [hSc] at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro _ e hm; simp only [List.mem_singleton] at hm; subst hm; trivial
      | none =>
        dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        apply Or.inl
        intro _ e hm
        cases List.mem_cons.mp hm with
        | inl hH => subst hH; trivial
        | inr hT =>
          rw [List.mem_filterMap] at hT; obtain ⟨σ0, _, hOpt⟩ := hT
          cases hSc0 : s.mat.scopeState σ0 with
          | none => simp [hSc0] at hOpt
          | some _ => simp only [hSc0] at hOpt; injection hOpt with hE; subst hE; trivial
  | opWriteData σ k val =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ <;> cases hCC : capAtScope σ <;>
      simp only [hSc, hCC] at hExec <;> try contradiction
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    apply Or.inl; intro Ma e hm
    cases List.mem_cons.mp hm with
    | inl hH => subst hH; trivial
    | inr hT => exact emitWatchEventsForWrite_uncondSafe _ _ _ _ _ _ Ma e hT
  | opSetOverlay σ k cell =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ <;> cases hCC : capAtScope σ <;>
      simp only [hSc, hCC] at hExec <;> try contradiction
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases cell with
    | localValue d =>
      dsimp only at hExec
      cases hArt : lookupReadableArtifact s.cfg s.mat caller chain? d with
      | none => simp [hArt] at hExec
      | some _ =>
        simp only [hArt] at hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        apply Or.inl; intro Ma e hm
        cases List.mem_cons.mp hm with
        | inl hH => subst hH; trivial
        | inr hT => exact emitWatchEventsForWrite_uncondSafe _ _ _ _ _ _ Ma e hT
    | _ =>
      dsimp only at hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      apply Or.inl; intro Ma e hm
      cases List.mem_cons.mp hm with
      | inl hH => subst hH; trivial
      | inr hT => exact emitWatchEventsForWrite_uncondSafe _ _ _ _ _ _ Ma e hT
  | opUnoverride σ k =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ <;> cases hCC : capAtScope σ <;>
      simp only [hSc, hCC] at hExec <;> try contradiction
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    apply Or.inl; intro Ma e hm
    cases List.mem_cons.mp hm with
    | inl hH => subst hH; trivial
    | inr hT => exact emitWatchEventsForWrite_uncondSafe _ _ _ _ _ _ Ma e hT
  | opTriageInbound vTgt pQSender reqId triClass closeFlag =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hExec
    | some nstTgt =>
      simp only [hNT] at hExec
      cases h1 : s.mat.scopeState nstTgt.inbScope with
      | none => simp [h1] at hExec
      | some sstInb =>
        cases h2 : capAtScope nstTgt.inbScope with
        | none => simp [h1, h2] at hExec
        | some _ =>
          simp only [h1, h2] at hExec
          obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
          cases hRec : mapLookup (pQSender, reqId) sstInb.inbox with
          | none => simp [hRec] at hExec
          | some _ =>
            simp only [hRec] at hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            apply Or.inl; intro Ma e hm
            cases List.mem_cons.mp hm with
            | inl hH => subst hH; trivial
            | inr hT => exact emitWatchEventsForWrite_uncondSafe _ _ _ _ _ _ Ma e hT
  | opCommitPromotion vTgt propId payloads =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hExec
    | some nstTgt =>
      simp only [hNT] at hExec
      cases h1 : s.mat.scopeState nstTgt.expScope <;>
        cases h2 : capAtScope nstTgt.expScope <;>
        simp only [h1, h2] at hExec <;> try contradiction
      rename_i sstExp _
      cases hPr : mapLookup propId sstExp.proposals with
      | none => simp [hPr] at hExec
      | some prop =>
        simp only [hPr] at hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        cases hTC : transClosure s.cfg s.mat vTgt caller chain? prop.bundle payloads with
        | none => simp [hTC] at hExec
        | some pTC =>
          rcases pTC with ⟨aClos, kExt⟩
          simp only [hTC] at hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro Ma e hm
          cases List.mem_cons.mp hm with
          | inl hH => subst hH; trivial
          | inr hT =>
            rw [List.mem_flatMap] at hT
            obtain ⟨⟨kB, _⟩, _, hInW⟩ := hT
            exact emitWatchEventsForWrite_uncondSafe _ _ _ _ _ _ Ma e hInW
  | _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    repeat (first
      | contradiction
      | (injection hExec with hP; injection hP with hEvs _; subst hEvs;
         apply Or.inl; intro _ e hm;
         simp only [List.mem_cons, List.not_mem_nil, or_false] at hm;
         (first
           | (subst hm; trivial)
           | (rcases hm with rfl | rfl <;> trivial)
           | (rcases hm with rfl | rfl | rfl <;> trivial)))
      | split at hExec)

private theorem applyCoreOpWithPrefix_preserves_scopeWriteEpochsWF {s : State}
    (preEvs opEvs : List CommittedEvent) {caller : ActorId} {rootPrin : PrincipalId}
    {chain? : Option (List DelegationId)} {capAtScope : ScopeId → Option CapMask}
    {isDirectHuman : Bool} {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {op : CoreOp} {extra : Nat}
    (hP : MatPlacementWF s.cfg s.mat)
    (hM : MatScopeWriteEpochsWF s.mat)
    (hPreFlag : ∀ e ∈ preEvs, PreservesAllScopeEpochs e)
    (hExec : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
      reactiveTaint? hopOrigin op = some (opEvs, extra)) :
    MatScopeWriteEpochsWF ((commitEvents s (preEvs ++ opEvs)).mat) := by
  unfold commitEvents; dsimp only
  rw [List.map_append, List.foldl_append]
  let Mpre := (preEvs.map (fun e => (eventStream e, e))).foldl (applyGlobal s.cfg) s.mat
  have hMpre : MatScopeWriteEpochsWF Mpre :=
    foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat preEvs hM
      (fun Ma e he => preservesAllScopeEpochs_uncondSafe s.cfg Ma (hPreFlag e he))
  cases execCoreOp_writeEpoch_characterization hExec with
  | inl hOpSafe =>
    exact foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg Mpre opEvs hMpre hOpSafe
  | inr hInb =>
    obtain ⟨σInb, sstInb, qs, rid, rec, hScInb, hRecEp, hOpEq⟩ := hInb
    subst hOpEq
    simp only [List.map_singleton, List.foldl_cons, List.foldl_nil]
    apply applyGlobal_preserves_scopeWriteEpochsWF s.cfg Mpre _ hMpre
    dsimp only [EventWriteEpochSafe]
    intro sstMid hLookMid
    have hEpPres := foldFlagged_preserves_scopeEpoch s.cfg s.mat preEvs hPreFlag sstInb.homeLog σInb
    obtain ⟨st0, hL0, hS0⟩ := scopeState_some_lookup_ce11 hP hScInb
    have hLoc0 : mapLookup σInb (localAt s.cfg s.mat sstInb.homeLog).scopes = some sstInb := by
      unfold localAt; rw [hL0]; exact hS0
    change ((mapLookup σInb (localAt s.cfg Mpre sstInb.homeLog).scopes).map (·.scopeEpoch)) =
      ((mapLookup σInb (localAt s.cfg s.mat sstInb.homeLog).scopes).map (·.scopeEpoch)) at hEpPres
    rw [hLookMid, hLoc0] at hEpPres
    simp only [Option.map, Option.some.injEq] at hEpPres
    omega

private theorem step_preserves_scopeWriteEpochsWF {s s' : State} {lbl : Label}
    (hP : MatPlacementWF s.cfg s.mat)
    (hM : MatScopeWriteEpochsWF s.mat)
    (hStep : step s lbl = some s') :
    MatScopeWriteEpochsWF s'.mat := by
  unfold step at hStep
  cases lbl with
  | lblEnrollPrincipal pNew initBind pkPrec sigSelf sponsor? =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hPol : (s.mat.bnd s.cfg).enrollPolicy with
    | openSelfEnrollment =>
      rw [hPol] at hStep; dsimp only at hStep
      injection hStep with hEq; subst hEq
      apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
      intro _ e hm; simp only [List.nil_append, List.mem_cons, List.not_mem_nil, or_false] at hm
      rcases hm with rfl | rfl <;> trivial
    | stewardSponsored σS =>
      rw [hPol] at hStep; dsimp only at hStep
      cases hSP : sponsor? with
      | none => rw [hSP] at hStep; simp at hStep
      | some spPair =>
        rcases spPair with ⟨pSp, spProof⟩
        cases hSS : s.mat.scopeState σS with
        | none => rw [hSP, hSS] at hStep; simp at hStep
        | some sstS =>
          rw [hSP, hSS] at hStep; dsimp only at hStep
          by_cases hAdm : pSp ∈ sstS.admins
          · simp only [hAdm, decide_true, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hStep
            cases hAuth : verifySponsorPrinAuth s.cfg s.mat pSp spProof sstS.owner pNew with
            | none => rw [hAuth] at hStep; simp at hStep
            | some spEvs =>
              rw [hAuth] at hStep; dsimp only at hStep
              injection hStep with hEq; subst hEq
              apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
              intro Ma e hm
              cases List.mem_append.mp hm with
              | inl h1 => exact verifySponsorPrinAuth_uncondSafe hAuth Ma e h1
              | inr h2 =>
                simp only [List.mem_cons, List.not_mem_nil, or_false] at h2
                rcases h2 with rfl | rfl <;> trivial
          · simp [hAdm] at hStep
  | lblAuthInit reqId p dVer iss sub extProof pkEph sigInit =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    split at hStep <;> try contradiction
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    split at hStep <;> try contradiction
    injection hStep with hEq; subst hEq
    apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
    intro _ e hm; simp only [List.mem_singleton] at hm; subst hm; trivial
  | lblAuthComplete p reqId tokNew sigEph =>
    dsimp only at hStep
    cases hPA : mapLookup reqId (s.mat.bnd s.cfg).pendingAuth <;>
      cases hPS : s.mat.prinState s.cfg p <;>
      simp only [hPA, hPS] at hStep <;> try contradiction
    obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
    injection hStep with hEq; subst hEq
    apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
    intro _ e hm; simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
    rcases hm with rfl | rfl <;> trivial
  | lblPrincipal p auth op =>
    cases auth with
    | prinRecSig pkPrec sig =>
      dsimp only at hStep
      cases op with
      | opRecoverPrincipal newRules newPkPrec =>
        cases hPS : s.mat.prinState s.cfg p with
        | none => rw [hPS] at hStep; simp at hStep
        | some _ =>
          rw [hPS] at hStep; dsimp only at hStep
          obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
          injection hStep with hEq; subst hEq
          apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
          intro _ e hm; simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
          rcases hm with rfl | rfl <;> trivial
      | _ => simp at hStep
    | scopeRecSig v pkRec sig =>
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
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq; subst hEq
          exact applyCoreOpWithPrefix_preserves_scopeWriteEpochsWF
            [CommittedEvent.evIncRecoveryEpoch nst.homeLog v] opEvs hP hM
            (fun e he => by simp only [List.mem_singleton] at he; subst he; trivial) hEx
    | activeSess tok =>
      dsimp only at hStep
      cases hAuth : verifyDirectPrinAuth s.cfg s.mat p (.activeSess tok) op with
      | none => rw [hAuth] at hStep; simp at hStep
      | some authEvs =>
        rw [hAuth] at hStep; dsimp only at hStep
        cases hEx : execCoreOp s (.root p) p none (fun σ => some (rootAuthOnScope s.cfg s.mat p σ))
            true none none .directOrDelegated op with
        | none => rw [hEx] at hStep; simp at hStep
        | some pair =>
          rcases pair with ⟨opEvs, extra⟩
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq; subst hEq
          exact applyCoreOpWithPrefix_preserves_scopeWriteEpochsWF authEvs opEvs hP hM
            (verifyDirectPrinAuth_preservesScopeEpochs hAuth) hEx
    | bootSig pk sig =>
      dsimp only at hStep
      cases hAuth : verifyDirectPrinAuth s.cfg s.mat p (.bootSig pk sig) op with
      | none => rw [hAuth] at hStep; simp at hStep
      | some authEvs =>
        rw [hAuth] at hStep; dsimp only at hStep
        cases hEx : execCoreOp s (.root p) p none (fun σ => some (rootAuthOnScope s.cfg s.mat p σ))
            true none none .directOrDelegated op with
        | none => rw [hEx] at hStep; simp at hStep
        | some pair =>
          rcases pair with ⟨opEvs, extra⟩
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq; subst hEq
          exact applyCoreOpWithPrefix_preserves_scopeWriteEpochsWF authEvs opEvs hP hM
            (verifyDirectPrinAuth_preservesScopeEpochs hAuth) hEx
  | lblDelegated a chain sess op =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => rw [hStA] at hStep; simp at hStep
    | some stAg =>
      rw [hStA] at hStep; dsimp only at hStep
      cases hAst : mapLookup a stAg.agents with
      | none => rw [hAst] at hStep; simp at hStep
      | some _ =>
        rw [hAst] at hStep; dsimp only at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases chain with
        | nil => simp at hStep
        | cons firstId restChain =>
          dsimp only at hStep
          cases hFC : s.mat.findLinkCore firstId with
          | none => rw [hFC] at hStep; simp at hStep
          | some firstCore =>
            rw [hFC] at hStep; dsimp only at hStep
            cases hDel : firstCore.delegator with
            | agent _ => rw [hDel] at hStep; simp at hStep
            | root p0 =>
              rw [hDel] at hStep; dsimp only at hStep
              cases hLcs : collectActiveLinkCores s.cfg s.mat (firstId :: restChain) <;>
                cases hEx : execCoreOp s (.agent a) p0 (some (firstId :: restChain))
                    (chainRootCapFn s.cfg s.mat a p0 (firstId :: restChain))
                    false none none .directOrDelegated op <;>
                simp only [hLcs, hEx] at hStep <;> try contradiction
              rename_i lcs pair
              rcases pair with ⟨opEvs, extra⟩
              obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
              injection hStep with hEq; subst hEq
              have hPre : ∀ e ∈ ([CommittedEvent.evIncAgentNonce (agentLog a) a,
                  CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extra)] ++
                  lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id)),
                  PreservesAllScopeEpochs e := by
                intro e he
                cases List.mem_append.mp he with
                | inl h1 =>
                  simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
                  rcases h1 with rfl | rfl <;> trivial
                | inr h2 =>
                  rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2; trivial
              have hAssoc : ([CommittedEvent.evIncAgentNonce (agentLog a) a,
                  CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extra)] ++
                  lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id) ++ opEvs) =
                  (([CommittedEvent.evIncAgentNonce (agentLog a) a,
                    CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extra)] ++
                    lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id)) ++ opEvs) := rfl
              rw [hAssoc]
              exact applyCoreOpWithPrefix_preserves_scopeWriteEpochsWF _ opEvs hP hM hPre hEx
  | lblAgentRevoke a sess σ? targetLinkId =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => simp [hStA] at hStep
    | some stAg =>
      simp only [hStA] at hStep
      cases hAst : mapLookup a stAg.agents with
      | none => simp [hAst] at hStep
      | some _ =>
        simp only [hAst] at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases hLC : s.mat.findLinkCore targetLinkId with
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
              injection hStep with hEq; subst hEq
              apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
              intro _ e hm; simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
              rcases hm with rfl | rfl | rfl <;> trivial
          | none =>
            dsimp only at hStep
            injection hStep with hEq; subst hEq
            apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
            intro _ e hm
            cases List.mem_append.mp hm with
            | inl h1 =>
              simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
              rcases h1 with rfl | rfl | rfl <;> trivial
            | inr h2 =>
              rw [List.mem_filterMap] at h2; obtain ⟨σ0, _, hOpt⟩ := h2
              cases hSc0 : s.mat.scopeState σ0 with
              | none => simp [hSc0] at hOpt
              | some _ => simp only [hSc0] at hOpt; injection hOpt with hE; subst hE; trivial
  | lblReactive evId a chainAct sess rop =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => simp [hStA] at hStep
    | some stAg =>
      cases hWE : s.mat.findWatchEvent evId with
      | none => simp [hStA, hWE] at hStep
      | some weTriple =>
        rcases weTriple with ⟨ℓSrc, σSrc, wev⟩
        simp only [hStA, hWE] at hStep
        cases hAst : mapLookup a stAg.agents with
        | none => simp [hAst] at hStep
        | some _ =>
          cases hSS : s.mat.scopeState σSrc with
          | none => simp [hAst, hSS] at hStep
          | some sstSrc =>
            simp only [hAst, hSS] at hStep
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases hEC : evalChain s.cfg s.mat (.agent a) wev.watchChain σSrc with
            | none => simp [hEC] at hStep
            | some ecTriple =>
              rcases ecTriple with ⟨pWatch, _, _⟩
              cases hCR : checkScopeRead s.cfg s.mat (.agent a) (some wev.watchChain) σSrc with
              | none => simp [hEC, hCR] at hStep
              | some _ =>
                simp only [hEC, hCR] at hStep
                obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                cases hLcs : collectActiveLinkCores s.cfg s.mat chainAct with
                | none => rw [hLcs] at hStep; simp at hStep
                | some lcs =>
                  cases hEx : execCoreOp s (.agent a) pWatch (some chainAct)
                      (chainRootCapFn s.cfg s.mat a pWatch chainAct) false none
                      (reactiveTaintOpt sstSrc σSrc) (.reactive wev.hopsRem) rop with
                  | none => rw [hLcs, hEx] at hStep; simp at hStep
                  | some pair =>
                    rcases pair with ⟨opEvs, extra⟩
                    rw [hLcs, hEx] at hStep; dsimp only at hStep
                    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                    injection hStep with hEq; subst hEq
                    have hPre : ∀ e ∈ ([CommittedEvent.evIncAgentNonce (agentLog a) a,
                        CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extra),
                        CommittedEvent.evWatchConsumed ℓSrc σSrc evId] ++
                        lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id)),
                        PreservesAllScopeEpochs e := by
                      intro e he
                      cases List.mem_append.mp he with
                      | inl h1 =>
                        simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
                        rcases h1 with rfl | rfl | rfl <;> trivial
                      | inr h2 =>
                        rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2; trivial
                    have hAssoc : ([CommittedEvent.evIncAgentNonce (agentLog a) a,
                        CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extra),
                        CommittedEvent.evWatchConsumed ℓSrc σSrc evId] ++
                        lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id) ++ opEvs) =
                        (([CommittedEvent.evIncAgentNonce (agentLog a) a,
                          CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extra),
                          CommittedEvent.evWatchConsumed ℓSrc σSrc evId] ++
                          lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id)) ++ opEvs) := rfl
                    rw [hAssoc]
                    exact applyCoreOpWithPrefix_preserves_scopeWriteEpochsWF _ opEvs hP hM hPre hEx
  | lblArtifactOp invId mop =>
    dsimp only at hStep
    cases hOF : s.mat.findOpenFrame invId with
    | none => simp [hOF] at hStep
    | some fTriple =>
      rcases fTriple with ⟨ℓHost, σHost, ctx⟩
      simp only [hOF] at hStep
      cases hLH : mapLookup ℓHost s.mat.streams with
      | none => simp [hLH] at hStep
      | some stHost =>
        simp only [hLH] at hStep
        cases hSH : mapLookup σHost stHost.scopes with
        | none => simp [hSH] at hStep
        | some _ =>
          simp only [hSH] at hStep
          obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
          cases hMop : execArtifactMicroOp s ℓHost σHost ctx mop with
          | none => simp [hMop] at hStep
          | some evs =>
            simp only [hMop] at hStep
            injection hStep with hEq; subst hEq
            cases mop with
            | mopRead σ k dstReg =>
              unfold execArtifactMicroOp at hMop; dsimp only at hMop
              cases h1 : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ <;>
                cases h2 : checkScopeRead s.cfg s.mat ctx.caller ctx.chain? σ <;>
                cases h3 : s.mat.scopeState σ <;>
                simp only [h1, h2, h3] at hMop <;> try contradiction
              obtain ⟨_, hMop⟩ := ite_none_eq_some hMop
              injection hMop with hE; subst hE
              apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
              intro _ e hm; simp only [List.mem_singleton] at hm; subst hm; trivial
            | mopWrite σDst k expr =>
              unfold execArtifactMicroOp at hMop; dsimp only at hMop
              cases h1 : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst <;>
                cases h2 : s.mat.scopeState σDst <;>
                simp only [h1, h2] at hMop <;> try contradiction
              obtain ⟨_, hMop⟩ := ite_some_none_eq_some hMop
              injection hMop with hE; subst hE
              apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
              intro Ma e hm
              simp only [List.mem_cons] at hm
              rcases hm with rfl | rfl | hm
              · trivial
              · trivial
              · exact emitWatchEventsForWrite_uncondSafe _ _ _ _ _ _ Ma e hm
            | mopEmitAsk vTgt reqId reqPrims visAskRaw allowFwd expr =>
              unfold execArtifactMicroOp at hMop; dsimp only at hMop
              cases hNT : s.mat.nodeState vTgt with
              | none => simp [hNT] at hMop
              | some nstTgt =>
                simp only [hNT] at hMop
                cases hSc : s.mat.scopeState nstTgt.inbScope with
                | none => simp [hSc] at hMop
                | some sstInb =>
                  simp only [hSc] at hMop
                  cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? nstTgt.inbScope with
                  | none => simp [hLA] at hMop
                  | some lp =>
                    rcases lp with ⟨_, cLive⟩
                    simp only [hLA] at hMop
                    cases hEmit : mapLookup vTgt (ctx.cap.meet cLive).emitAskCaps with
                    | none => simp [hEmit] at hMop
                    | some maxVis =>
                      simp only [hEmit] at hMop
                      obtain ⟨_, hMop⟩ := ite_none_eq_some hMop
                      obtain ⟨_, hMop⟩ := ite_none_eq_some hMop
                      obtain ⟨_, hMop⟩ := ite_some_none_eq_some hMop
                      injection hMop with hE; subst hE
                      unfold commitEvents; dsimp only
                      simp only [List.map_cons, List.map_nil, List.foldl_cons, List.foldl_nil]
                      let eFrame := CommittedEvent.evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy
                      let M1 := applyGlobal s.cfg s.mat (eventStream eFrame, eFrame)
                      have hM1 : MatScopeWriteEpochsWF M1 :=
                        applyGlobal_preserves_scopeWriteEpochsWF s.cfg s.mat eFrame hM trivial
                      apply applyGlobal_preserves_scopeWriteEpochsWF s.cfg M1 _ hM1
                      dsimp only [EventWriteEpochSafe]
                      intro sstMid hLookMid
                      have hEpPres := applyGlobal_preserves_scopeEpoch_of_flag s.cfg s.mat
                        (e := eFrame) trivial sstInb.homeLog nstTgt.inbScope
                      obtain ⟨st0, hL0, hS0⟩ := scopeState_some_lookup_ce11 hP hSc
                      have hLoc0 : mapLookup nstTgt.inbScope (localAt s.cfg s.mat sstInb.homeLog).scopes = some sstInb := by
                        unfold localAt; rw [hL0]; exact hS0
                      have hLookMid' :
                          mapLookup nstTgt.inbScope
                            (localAt s.cfg (applyGlobal s.cfg s.mat (eventStream eFrame, eFrame)) sstInb.homeLog).scopes =
                          some sstMid := hLookMid
                      rw [hLookMid', hLoc0] at hEpPres
                      simp only [Option.map, Option.some.injEq] at hEpPres
                      omega
            | mopExternalIO reqId σDst prim expr =>
              unfold execArtifactMicroOp at hMop; dsimp only at hMop
              obtain ⟨_, hMop⟩ := ite_none_eq_some hMop
              cases h1 : s.mat.scopeState σDst <;>
                cases h2 : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst <;>
                simp only [h1, h2] at hMop <;> try contradiction
              obtain ⟨_, hMop⟩ := ite_some_none_eq_some hMop
              injection hMop with hE; subst hE
              apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
              intro _ e hm; simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
              rcases hm with rfl | rfl <;> trivial
            | mopDelegate spec =>
              unfold execArtifactMicroOp at hMop; dsimp only at hMop
              let hLiveFn : ScopeId → Option CapMask := fun σ0 =>
                match liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ0 with
                | some (_, cLive) => some (CapMask.meet ctx.cap cLive)
                | none => none
              let checkFT (dst : DeclassTarget) : Bool :=
                ctx.taintedBy.all fun σSrc =>
                  match dst with
                  | .toScope σDst =>
                    if σSrc == σDst then true
                    else match hLiveFn σSrc with | some hS => decide ((σSrc, dst) ∈ hS.declassifyEdges) | none => false
                  | _ => match hLiveFn σSrc with | some hS => decide ((σSrc, dst) ∈ hS.declassifyEdges) | none => false
              change (match execCoreOp s ctx.caller ctx.rootPrin ctx.chain? hLiveFn false none none (.artifactOp ctx.hopBudget) (.opCreateDelegation spec) with
                | some (dEvs, _) =>
                  if checkFT (.toScope σHost) && (spec.scopeCapMap.all fun (σ0, _) => checkFT (.toScope σ0)) then
                    some (CommittedEvent.evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy :: dEvs)
                  else none
                | none => none) = some evs at hMop
              cases hEx : execCoreOp s ctx.caller ctx.rootPrin ctx.chain? hLiveFn false none none (.artifactOp ctx.hopBudget) (.opCreateDelegation spec) with
              | none => simp [hEx] at hMop
              | some pair =>
                rcases pair with ⟨opEvs, extra⟩
                simp only [hEx] at hMop
                obtain ⟨_, hMop⟩ := ite_some_none_eq_some hMop
                injection hMop with hE; subst hE
                have hSplit : CommittedEvent.evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy :: opEvs =
                    [CommittedEvent.evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy] ++ opEvs := rfl
                rw [hSplit]
                exact applyCoreOpWithPrefix_preserves_scopeWriteEpochsWF _ opEvs hP hM
                  (fun e he => by simp only [List.mem_singleton] at he; subst he; trivial) hEx
            | mopManagePolicy σ patch =>
              unfold execArtifactMicroOp at hMop; dsimp only at hMop
              cases patch <;> try (simp at hMop; done)
              all_goals
                dsimp only at hMop
                cases h1 : s.mat.scopeState σ <;>
                  cases h2 : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ <;>
                  simp only [h1, h2] at hMop <;> try contradiction
                obtain ⟨_, hMop⟩ := ite_some_none_eq_some hMop
                injection hMop with hE; subst hE
                apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
                intro _ e hm; simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
                rcases hm with rfl | rfl <;> trivial
            | mopMutateAuthBinding _ _ => simp [execArtifactMicroOp] at hMop
            | mopRecoverNode _ _ _ => simp [execArtifactMicroOp] at hMop
            | mopForgeObservation _ _ _ => simp [execArtifactMicroOp] at hMop
  | lblBoundary bev =>
    cases bev with
    | clockTick bseal tNew =>
      dsimp only at hStep
      obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
      injection hStep with hEq; subst hEq
      apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
      intro _ e hm; simp only [List.mem_singleton] at hm; subst hm; trivial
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
          obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
          injection hStep with hEq; subst hEq
          apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
          intro _ e hm; simp only [List.mem_singleton] at hm; subst hm; trivial
        | authFailed =>
          dsimp only at hStep
          injection hStep with hEq; subst hEq
          apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
          intro _ e hm; simp only [List.mem_singleton] at hm; subst hm; trivial
        | dataResult _ => simp at hStep
      | none =>
        simp only [hPA] at hStep
        cases hBR : s.mat.findScopeBoundaryReq reqId with
        | none => simp [hBR] at hStep
        | some bTriple =>
          rcases bTriple with ⟨ℓDst, σDst, sreq⟩
          simp only [hBR] at hStep
          obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
          cases outcome <;> cases hSD : s.mat.scopeState σDst <;>
            simp only [hSD] at hStep <;> try contradiction
          injection hStep with hEq; subst hEq
          apply foldUncondSafe_preserves_scopeWriteEpochsWF s.cfg s.mat _ hM
          intro _ e hm; simp only [List.mem_singleton] at hm; subst hm; trivial

theorem reachable_scopeWriteEpochsWF {cfg : Config} {s : State}
    (hReach : Reachable cfg s) :
    MatScopeWriteEpochsWF s.mat ∧
    (∀ σ sst, s.mat.scopeState σ = some sst → ScopeWriteEpochsWF sst) := by
  obtain ⟨hValid, trace, hSteps⟩ := hReach
  have hP0 : MatPlacementWF cfg (initState cfg).mat := initMat_placementWF cfg hValid
  have hM0 : MatScopeWriteEpochsWF (initState cfg).mat := initMat_scopeWriteEpochsWF cfg
  have hInd : ∀ {sa sb : State} {tr : List Label},
      MatPlacementWF sa.cfg sa.mat → MatScopeWriteEpochsWF sa.mat → Steps sa tr sb →
      MatPlacementWF sb.cfg sb.mat ∧ MatScopeWriteEpochsWF sb.mat := by
    intro sa sb tr hPa hMa hSt
    induction hSt with
    | nil _ => exact ⟨hPa, hMa⟩
    | @cons s0 s1 s2 lbl rest hStep _ ih =>
      have hP1 := step_preserves_placement hPa hStep
      have hM1 := step_preserves_scopeWriteEpochsWF hPa hMa hStep
      exact ih hP1 hM1
  obtain ⟨hPs, hMs⟩ := hInd hP0 hM0 hSteps
  refine ⟨hMs, ?_⟩
  intro σ sst hSc
  obtain ⟨st, hL, hS⟩ := scopeState_some_lookup_ce11 hPs hSc
  exact hMs sst.homeLog st σ sst hL (mapLookup_some_mem hS)

private def ScopePayloadPreserved (sst1 sst2 : ScopeLocalState) : Prop :=
  sst2.homeLog = sst1.homeLog ∧
  sst2.owner = sst1.owner ∧
  sst2.role = sst1.role ∧
  sst2.scopeEpoch = sst1.scopeEpoch ∧
  sst2.data = sst1.data ∧
  sst2.scopeArtifacts = sst1.scopeArtifacts ∧
  sst2.ov = sst1.ov ∧
  sst2.deps = sst1.deps ∧
  sst2.expSnaps = sst1.expSnaps ∧
  sst2.anchoredClosure = sst1.anchoredClosure ∧
  sst2.inbox = sst1.inbox

private theorem scopePayloadPreserved_refl (sst : ScopeLocalState) :
    ScopePayloadPreserved sst sst :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

private theorem scopePayloadPreserved_trans {a b c : ScopeLocalState}
    (h1 : ScopePayloadPreserved a b) (h2 : ScopePayloadPreserved b c) :
    ScopePayloadPreserved a c :=
  ⟨h2.1.trans h1.1, h2.2.1.trans h1.2.1, h2.2.2.1.trans h1.2.2.1,
   h2.2.2.2.1.trans h1.2.2.2.1, h2.2.2.2.2.1.trans h1.2.2.2.2.1,
   h2.2.2.2.2.2.1.trans h1.2.2.2.2.2.1, h2.2.2.2.2.2.2.1.trans h1.2.2.2.2.2.2.1,
   h2.2.2.2.2.2.2.2.1.trans h1.2.2.2.2.2.2.2.1,
   h2.2.2.2.2.2.2.2.2.1.trans h1.2.2.2.2.2.2.2.2.1,
   h2.2.2.2.2.2.2.2.2.2.1.trans h1.2.2.2.2.2.2.2.2.2.1,
   h2.2.2.2.2.2.2.2.2.2.2.trans h1.2.2.2.2.2.2.2.2.2.2⟩

private def IsCreateDelegationPrefixEvent : CommittedEvent → Prop
  | .evIncPrinNonce _ _ => True
  | .evIncAgentNonce _ _ => True
  | .evSpendAgentFuel _ _ _ => True
  | .evWatchConsumed _ _ _ => True
  | .evLinkTriggerInc _ _ _ => True
  | .evFrameStep _ _ _ _ _ => True
  | .evLinkCoreCreated _ _ _ => True
  | _ => False

private theorem createDelegationPrefixEvent_nonInit {e : CommittedEvent}
    (h : IsCreateDelegationPrefixEvent e) : IsNonInitWellFormedEvent e := by
  cases e <;> simp [IsCreateDelegationPrefixEvent] at h <;>
    exact ⟨fun _ _ _ => CommittedEvent.noConfusion,
           fun _ _ _ => CommittedEvent.noConfusion,
           fun _ _ _ hc => CommittedEvent.noConfusion hc⟩

private theorem applyGlobal_nonNode_preserves_nodeState (cfg : Config) (M : MatState)
    {e : CommittedEvent} (hP : MatPlacementWF cfg M) (hEv : IsNonInitWellFormedEvent e)
    (hNodes : ∀ ℓ st, (applyLocal cfg ℓ st e).nodes = st.nodes) :
    ∀ v, (applyGlobal cfg M (eventStream e, e)).nodeState v = M.nodeState v := by
  let M' := applyGlobal cfg M (eventStream e, e)
  have hP' : MatPlacementWF cfg M' := applyGlobal_nonInit_preserves_placement cfg M e hP hEv
  intro v
  cases hN : M.nodeState v with
  | some nst =>
    obtain ⟨st, hL, hLookN⟩ := nodeState_some_lookup_ce11 hP hN
    by_cases hEq : nst.homeLog = eventStream e
    · have hL' : mapLookup nst.homeLog M'.streams =
          some (applyLocal cfg (eventStream e) (localAt cfg M (eventStream e)) e) := by
        dsimp only [M', applyGlobal]; rw [hEq]; exact mapLookup_streamMapSet_self _ _ _
      have hLoc : localAt cfg M (eventStream e) = st := by
        unfold localAt; rw [← hEq, hL]
      have hLookN' : mapLookup v (applyLocal cfg (eventStream e) (localAt cfg M (eventStream e)) e).nodes = some nst := by
        rw [hNodes, hLoc]; exact hLookN
      exact nodeState_eq_of_placement hP' hL' hLookN'
    · have hL' : mapLookup nst.homeLog M'.streams = some st := by
        dsimp only [M', applyGlobal]; rw [mapLookup_streamMapSet_ne hEq]; exact hL
      exact nodeState_eq_of_placement hP' hL' hLookN
  | none =>
    cases hN' : M'.nodeState v with
    | none => rfl
    | some nst' =>
      exfalso
      obtain ⟨st', hL', hLookN'⟩ := nodeState_some_lookup_ce11 hP' hN'
      dsimp only [M', applyGlobal] at hL'
      by_cases hEq : nst'.homeLog = eventStream e
      · rw [hEq, mapLookup_streamMapSet_self] at hL'
        injection hL' with hSt; subst hSt
        rw [hNodes, localAt_nodes_eq hP] at hLookN'
        cases hL0 : mapLookup (eventStream e) M.streams with
        | none => rw [hL0] at hLookN'; cases hLookN'
        | some st0 =>
          rw [hL0] at hLookN'
          have hSome := nodeState_eq_of_placement hP hL0 hLookN'
          rw [hN] at hSome; cases hSome
      · rw [mapLookup_streamMapSet_ne hEq] at hL'
        have hSome := nodeState_eq_of_placement hP hL' hLookN'
        rw [hN] at hSome; cases hSome

private theorem applyGlobal_prefix_preserves_scopePayload (cfg : Config) (M : MatState)
    {e : CommittedEvent} {σ : ScopeId} {sst : ScopeLocalState}
    (hP : MatPlacementWF cfg M) (hFlag : IsCreateDelegationPrefixEvent e)
    (hSc : M.scopeState σ = some sst) :
    let M' := applyGlobal cfg M (eventStream e, e)
    MatPlacementWF cfg M' ∧
    (∀ v, M'.nodeState v = M.nodeState v) ∧
    ∃ sst', M'.scopeState σ = some sst' ∧ ScopePayloadPreserved sst sst' := by
  have hEv := createDelegationPrefixEvent_nonInit hFlag
  let M' := applyGlobal cfg M (eventStream e, e)
  have hP' : MatPlacementWF cfg M' := applyGlobal_nonInit_preserves_placement cfg M e hP hEv
  have hNodesEq : ∀ ℓ st, (applyLocal cfg ℓ st e).nodes = st.nodes := by
    intro ℓ st; unfold applyLocal
    by_cases hb : (eventStream e != ℓ) = true
    · simp [hb]
    · have hbF := Bool.eq_false_iff.mpr hb
      simp only [hbF, Bool.false_eq_true, ↓reduceIte]
      cases e <;> simp [IsCreateDelegationPrefixEvent] at hFlag
      all_goals (dsimp only; repeat (first | rfl | split))
  have hNdPres := applyGlobal_nonNode_preserves_nodeState cfg M hP hEv hNodesEq
  obtain ⟨st0, hL0, hS0⟩ := scopeState_some_lookup_ce11 hP hSc
  refine ⟨hP', hNdPres, ?_⟩
  by_cases hEq : sst.homeLog = eventStream e
  · have hL' : mapLookup sst.homeLog M'.streams =
        some (applyLocal cfg (eventStream e) (localAt cfg M (eventStream e)) e) := by
      dsimp only [M', applyGlobal]; rw [hEq]; exact mapLookup_streamMapSet_self _ _ _
    have hLoc : localAt cfg M (eventStream e) = st0 := by
      unfold localAt; rw [← hEq, hL0]
    rw [hLoc] at hL'
    have hBneF : (eventStream e != eventStream e) = false := bne_self_eq_false (eventStream e)
    cases e <;> simp [IsCreateDelegationPrefixEvent] at hFlag
    case evWatchConsumed s0 σT wid =>
      dsimp only [eventStream] at hL' hBneF
      by_cases hS : σ = σT
      · subst hS
        let evsUpd := match mapLookup wid sst.watchEvents with
          | some wev => mapSet wid { wev with consumed := true } sst.watchEvents
          | none => sst.watchEvents
        have hS' : mapLookup σ (applyLocal cfg s0 st0 (.evWatchConsumed s0 σ wid)).scopes =
            some { sst with watchEvents := evsUpd, consumedWatchIds := setInsert wid sst.consumedWatchIds } := by
          unfold applyLocal
          simp only [eventStream, hBneF, Bool.false_eq_true, ↓reduceIte, hS0]
          exact mapLookup_set_self _ _ _
        exact ⟨_, scopeState_eq_of_placement hP' hL' hS', scopePayloadPreserved_refl sst⟩
      · have hS' : mapLookup σ (applyLocal cfg s0 st0 (.evWatchConsumed s0 σT wid)).scopes = some sst := by
          unfold applyLocal; simp only [eventStream, hBneF, Bool.false_eq_true, ↓reduceIte]
          cases mapLookup σT st0.scopes with
          | none => exact hS0
          | some _ => rw [mapLookup_set_ne hS]; exact hS0
        exact ⟨sst, scopeState_eq_of_placement hP' hL' hS', scopePayloadPreserved_refl sst⟩
    case evFrameStep s0 σT iid rb tb =>
      dsimp only [eventStream] at hL' hBneF
      by_cases hS : σ = σT
      · subst hS
        cases hF : mapLookup iid sst.invFrames with
        | none =>
          have hS' : mapLookup σ (applyLocal cfg s0 st0 (.evFrameStep s0 σ iid rb tb)).scopes = some sst := by
            unfold applyLocal
            simp only [eventStream, hBneF, Bool.false_eq_true, ↓reduceIte, hS0, hF]
          exact ⟨sst, scopeState_eq_of_placement hP' hL' hS', scopePayloadPreserved_refl sst⟩
        | some ctx0 =>
          have hS' : mapLookup σ (applyLocal cfg s0 st0 (.evFrameStep s0 σ iid rb tb)).scopes =
              some { sst with invFrames := mapSet iid { ctx0 with frameFuel := ctx0.frameFuel - 1, readBuf := rb, taintedBy := tb } sst.invFrames } := by
            unfold applyLocal
            simp only [eventStream, hBneF, Bool.false_eq_true, ↓reduceIte, hS0, hF, mapLookup_set_self]
          exact ⟨_, scopeState_eq_of_placement hP' hL' hS', scopePayloadPreserved_refl sst⟩
      · have hS' : mapLookup σ (applyLocal cfg s0 st0 (.evFrameStep s0 σT iid rb tb)).scopes = some sst := by
          unfold applyLocal; simp only [eventStream, hBneF, Bool.false_eq_true, ↓reduceIte]
          cases mapLookup σT st0.scopes with
          | none => exact hS0
          | some sstT =>
            dsimp only
            cases mapLookup iid sstT.invFrames with
            | none => exact hS0
            | some _ => rw [mapLookup_set_ne hS]; exact hS0
        exact ⟨sst, scopeState_eq_of_placement hP' hL' hS', scopePayloadPreserved_refl sst⟩
    all_goals
      refine ⟨sst, scopeState_eq_of_placement hP' hL' ?_, scopePayloadPreserved_refl sst⟩
      unfold applyLocal
      dsimp only [eventStream] at hBneF ⊢
      simp only [hBneF, Bool.false_eq_true, ↓reduceIte]
      repeat (first | exact hS0 | split)
  · have hL' : mapLookup sst.homeLog M'.streams = some st0 := by
      dsimp only [M', applyGlobal]; rw [mapLookup_streamMapSet_ne hEq]; exact hL0
    exact ⟨sst, scopeState_eq_of_placement hP' hL' hS0, scopePayloadPreserved_refl sst⟩

private theorem foldPrefix_preserves_scopePayload (cfg : Config) (M : MatState)
    (evs : List CommittedEvent) {σ : ScopeId} {sst1 : ScopeLocalState}
    (hP : MatPlacementWF cfg M)
    (hAll : ∀ e ∈ evs, IsCreateDelegationPrefixEvent e)
    (hSc : M.scopeState σ = some sst1) :
    let M' := (evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M
    MatPlacementWF cfg M' ∧
    (∀ v, M'.nodeState v = M.nodeState v) ∧
    ∃ sst', M'.scopeState σ = some sst' ∧ ScopePayloadPreserved sst1 sst' := by
  induction evs generalizing M sst1 with
  | nil =>
    exact ⟨hP, fun _ => rfl, sst1, hSc, scopePayloadPreserved_refl sst1⟩
  | cons e rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    obtain ⟨hP1, hNd1, sstMid, hSc1, hPres1⟩ :=
      applyGlobal_prefix_preserves_scopePayload cfg M hP (hAll e (List.Mem.head rest)) hSc
    obtain ⟨hP2, hNd2, sstEnd, hSc2, hPres2⟩ :=
      ih _ hP1 (fun e' he' => hAll e' (List.Mem.tail _ he')) hSc1
    exact ⟨hP2, fun v => (hNd2 v).trans (hNd1 v), sstEnd, hSc2,
      scopePayloadPreserved_trans hPres1 hPres2⟩

private theorem foldCreateDelegationSlices_forwardSlice_spec {cfg : Config} {M : MatState}
    {caller : ActorId} {capAtScope : ScopeId → Option CapMask} {reactiveTaint? : Option ScopeId}
    {linkId : DelegationId} {entries : List (ScopeId × (CapMask × GrantHistoryMode))}
    {sliceEvs : List CommittedEvent} {domScopes : List ScopeId}
    {σ : ScopeId} {sst1 : ScopeLocalState}
    (hFold : foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId entries = some (sliceEvs, domScopes))
    (hSc1 : M.scopeState σ = some sst1)
    (hAllMode : ∀ m hm, (σ, (m, hm)) ∈ entries → hm = .forwardFromGrantEpoch) :
    (∀ e ∈ sliceEvs, ∃ ℓ' σ' sl', e = .evScopeLinkSlice ℓ' σ' linkId sl' ∧
      (σ' = σ → ℓ' = sst1.homeLog ∧ sl'.grantEpoch = sst1.scopeEpoch + 1 ∧ sl'.historyMode = .forwardFromGrantEpoch)) ∧
    ((∃ reqMask, (σ, (reqMask, .forwardFromGrantEpoch)) ∈ entries) →
      ∃ sl, CommittedEvent.evScopeLinkSlice sst1.homeLog σ linkId sl ∈ sliceEvs) := by
  induction entries generalizing sliceEvs domScopes with
  | nil =>
    unfold foldCreateDelegationSlices at hFold
    simp only [List.foldr_nil, Option.some.injEq, Prod.mk.injEq] at hFold
    rcases hFold with ⟨hNil, _⟩; subst hNil
    refine ⟨fun _ hm => (by cases hm), ?_⟩
    intro ⟨_, hm⟩; cases hm
  | cons hd tl ih =>
    rcases hd with ⟨σ0, m0, hm0⟩
    unfold foldCreateDelegationSlices at hFold; rw [List.foldr_cons] at hFold
    have hFE : List.foldr (stepCreateDelegationSlice cfg M caller capAtScope reactiveTaint? linkId)
        (some ([], [])) tl =
        foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId tl := rfl
    rw [hFE] at hFold
    unfold stepCreateDelegationSlice at hFold; dsimp only at hFold
    cases hRec : foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId tl with
    | none => rw [hRec] at hFold; simp at hFold
    | some pRec =>
      rcases pRec with ⟨evAcc, scAcc⟩
      cases hS0 : M.scopeState σ0 <;> cases hC0 : capAtScope σ0 <;>
        simp only [hRec, hS0, hC0] at hFold <;> try contradiction
      rename_i sst0 c0
      obtain ⟨_, hFold⟩ := ite_some_none_eq_some hFold
      injection hFold with hP; injection hP with hEvs _; subst hEvs
      obtain ⟨ihAll, ihEx⟩ := ih hRec (fun m hm hIn => hAllMode m hm (List.Mem.tail _ hIn))
      refine ⟨?_, ?_⟩
      · intro e hm
        cases List.mem_cons.mp hm with
        | inl hH =>
          subst hH
          refine ⟨sst0.homeLog, σ0, _, rfl, ?_⟩
          intro hEqS; subst hEqS
          rw [hSc1] at hS0; injection hS0 with hSstEq; subst hSstEq
          have hHm := hAllMode m0 hm0 (List.Mem.head tl)
          exact ⟨rfl, rfl, hHm⟩
        | inr hT => exact ihAll e hT
      · intro ⟨reqMask, hMem⟩
        cases List.mem_cons.mp hMem with
        | inl hEq =>
          injection hEq with hEqS _
          subst hEqS
          rw [hSc1] at hS0; injection hS0 with hSstEq; subst hSstEq
          exact ⟨_, List.Mem.head evAcc⟩
        | inr hTl =>
          obtain ⟨sl, hSlMem⟩ := ihEx ⟨reqMask, hTl⟩
          exact ⟨sl, List.Mem.tail _ hSlMem⟩

private theorem applyGlobal_slice_step (cfg : Config) (M : MatState)
    {ℓ' : LogId} {σ' σ : ScopeId} {linkId : DelegationId} {sl' : ScopeLinkSlice}
    {sst1 sstCur : ScopeLocalState}
    (hP : MatPlacementWF cfg M)
    (hSc : M.scopeState σ = some sstCur)
    (hPres : ScopePayloadPreserved sst1 sstCur)
    (hMatch : σ' = σ → ℓ' = sst1.homeLog ∧ sl'.grantEpoch = sst1.scopeEpoch + 1 ∧ sl'.historyMode = .forwardFromGrantEpoch) :
    let e := CommittedEvent.evScopeLinkSlice ℓ' σ' linkId sl'
    let M' := applyGlobal cfg M (eventStream e, e)
    MatPlacementWF cfg M' ∧
    (∀ v, M'.nodeState v = M.nodeState v) ∧
    ∃ sstNext, M'.scopeState σ = some sstNext ∧ ScopePayloadPreserved sst1 sstNext ∧
      ((σ' = σ → mapLookup linkId sstNext.linkSlices = some sl' ∧
         sl'.grantEpoch = sst1.scopeEpoch + 1 ∧ sl'.historyMode = .forwardFromGrantEpoch) ∧
       ((∃ sl0, mapLookup linkId sstCur.linkSlices = some sl0 ∧
          sl0.grantEpoch = sst1.scopeEpoch + 1 ∧ sl0.historyMode = .forwardFromGrantEpoch) →
        ∃ sl1, mapLookup linkId sstNext.linkSlices = some sl1 ∧
          sl1.grantEpoch = sst1.scopeEpoch + 1 ∧ sl1.historyMode = .forwardFromGrantEpoch)) := by
  let e := CommittedEvent.evScopeLinkSlice ℓ' σ' linkId sl'
  have hEv : IsNonInitWellFormedEvent e :=
    ⟨fun _ _ _ => CommittedEvent.noConfusion,
     fun _ _ _ => CommittedEvent.noConfusion,
     fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  let M' := applyGlobal cfg M (eventStream e, e)
  have hP' : MatPlacementWF cfg M' := applyGlobal_nonInit_preserves_placement cfg M e hP hEv
  have hNodesEq : ∀ ℓ st, (applyLocal cfg ℓ st e).nodes = st.nodes := by
    intro ℓ st; unfold applyLocal
    by_cases hb : (eventStream e != ℓ) = true
    · simp [hb]
    · have hbF := Bool.eq_false_iff.mpr hb
      simp only [hbF, Bool.false_eq_true, ↓reduceIte, e]
      cases mapLookup σ' st.scopes <;> rfl
  have hNdPres := applyGlobal_nonNode_preserves_nodeState cfg M hP hEv hNodesEq
  obtain ⟨st0, hL0, hS0⟩ := scopeState_some_lookup_ce11 hP hSc
  refine ⟨hP', hNdPres, ?_⟩
  by_cases hEqS : σ' = σ
  · subst hEqS
    obtain ⟨hEqL, hGe, hHm⟩ := hMatch rfl
    subst hEqL
    have hHomeEq : sstCur.homeLog = sst1.homeLog := hPres.1
    have hL' : mapLookup sstCur.homeLog M'.streams =
        some (applyLocal cfg sst1.homeLog (localAt cfg M sst1.homeLog) e) := by
      dsimp only [M', applyGlobal, e, eventStream]
      rw [hHomeEq]; exact mapLookup_streamMapSet_self _ _ _
    have hLoc : localAt cfg M sst1.homeLog = st0 := by
      unfold localAt; rw [← hHomeEq, hL0]
    rw [hLoc] at hL'
    have hBneF : (sst1.homeLog != sst1.homeLog) = false := bne_self_eq_false sst1.homeLog
    have hS' : mapLookup σ' (applyLocal cfg sst1.homeLog st0 e).scopes =
        some { sstCur with linkSlices := mapSet linkId sl' sstCur.linkSlices } := by
      unfold applyLocal
      simp only [e, eventStream, hBneF, Bool.false_eq_true, ↓reduceIte, hS0, mapLookup_set_self]
    refine ⟨_, scopeState_eq_of_placement hP' hL' hS', hPres, ?_, ?_⟩
    · intro _; exact ⟨mapLookup_set_self linkId sl' sstCur.linkSlices, hGe, hHm⟩
    · intro _; exact ⟨sl', mapLookup_set_self linkId sl' sstCur.linkSlices, hGe, hHm⟩
  · by_cases hEqL : sstCur.homeLog = ℓ'
    · subst hEqL
      have hL' : mapLookup sstCur.homeLog M'.streams =
          some (applyLocal cfg sstCur.homeLog (localAt cfg M sstCur.homeLog) e) := by
        dsimp only [M', applyGlobal, e, eventStream]
        exact mapLookup_streamMapSet_self _ _ _
      have hLoc : localAt cfg M sstCur.homeLog = st0 := by
        unfold localAt; rw [hL0]
      rw [hLoc] at hL'
      have hBneF : (sstCur.homeLog != sstCur.homeLog) = false := bne_self_eq_false sstCur.homeLog
      have hS' : mapLookup σ (applyLocal cfg sstCur.homeLog st0 e).scopes = some sstCur := by
        unfold applyLocal; simp only [e, eventStream, hBneF, Bool.false_eq_true, ↓reduceIte]
        cases mapLookup σ' st0.scopes with
        | none => exact hS0
        | some _ => simp [mapLookup_set_ne (Ne.symm hEqS), hS0]
      exact ⟨sstCur, scopeState_eq_of_placement hP' hL' hS', hPres,
        ⟨fun h => False.elim (hEqS h), id⟩⟩
    · have hL' : mapLookup sstCur.homeLog M'.streams = some st0 := by
        dsimp only [M', applyGlobal, e, eventStream]
        rw [mapLookup_streamMapSet_ne hEqL]; exact hL0
      exact ⟨sstCur, scopeState_eq_of_placement hP' hL' hS0, hPres,
        ⟨fun h => False.elim (hEqS h), id⟩⟩

private theorem foldSliceEvs_establishes_forwardSlice (cfg : Config) (M : MatState)
    (sliceEvs : List CommittedEvent) {σ : ScopeId} {linkId : DelegationId}
    {sst1 sstCur : ScopeLocalState}
    (hP : MatPlacementWF cfg M)
    (hSc : M.scopeState σ = some sstCur)
    (hPres : ScopePayloadPreserved sst1 sstCur)
    (hSpec : ∀ e ∈ sliceEvs, ∃ ℓ' σ' sl', e = .evScopeLinkSlice ℓ' σ' linkId sl' ∧
      (σ' = σ → ℓ' = sst1.homeLog ∧ sl'.grantEpoch = sst1.scopeEpoch + 1 ∧ sl'.historyMode = .forwardFromGrantEpoch))
    (hReadyOrMem :
      (∃ sl0, mapLookup linkId sstCur.linkSlices = some sl0 ∧
        sl0.grantEpoch = sst1.scopeEpoch + 1 ∧ sl0.historyMode = .forwardFromGrantEpoch) ∨
      (∃ sl, CommittedEvent.evScopeLinkSlice sst1.homeLog σ linkId sl ∈ sliceEvs)) :
    let M' := (sliceEvs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M
    MatPlacementWF cfg M' ∧
    (∀ v, M'.nodeState v = M.nodeState v) ∧
    ∃ sstEnd slEnd, M'.scopeState σ = some sstEnd ∧
      ScopePayloadPreserved sst1 sstEnd ∧
      mapLookup linkId sstEnd.linkSlices = some slEnd ∧
      slEnd.grantEpoch = sst1.scopeEpoch + 1 ∧
      slEnd.historyMode = .forwardFromGrantEpoch := by
  induction sliceEvs generalizing M sstCur with
  | nil =>
    cases hReadyOrMem with
    | inl hHas =>
      obtain ⟨sl0, hLk, hGe, hHm⟩ := hHas
      exact ⟨hP, fun _ => rfl, sstCur, sl0, hSc, hPres, hLk, hGe, hHm⟩
    | inr hMem => obtain ⟨_, hm⟩ := hMem; cases hm
  | cons e rest ih =>
    obtain ⟨ℓ', σ', sl', rfl, hMatch⟩ := hSpec e (List.Mem.head rest)
    simp only [List.map_cons, List.foldl_cons]
    obtain ⟨hP1, hNd1, sstNext, hSc1, hPres1, hHit, hKeep⟩ :=
      applyGlobal_slice_step cfg M hP hSc hPres hMatch
    have hNextOr :
        (∃ sl0, mapLookup linkId sstNext.linkSlices = some sl0 ∧
          sl0.grantEpoch = sst1.scopeEpoch + 1 ∧ sl0.historyMode = .forwardFromGrantEpoch) ∨
        (∃ sl, CommittedEvent.evScopeLinkSlice sst1.homeLog σ linkId sl ∈ rest) := by
      cases hReadyOrMem with
      | inl hHas => exact Or.inl (hKeep hHas)
      | inr hMem =>
        obtain ⟨slW, hmW⟩ := hMem
        cases List.mem_cons.mp hmW with
        | inl hEq =>
          injection hEq with _ hEqS _ _
          exact Or.inl ⟨sl', (hHit hEqS.symm).1, (hHit hEqS.symm).2.1, (hHit hEqS.symm).2.2⟩
        | inr hTl => exact Or.inr ⟨slW, hTl⟩
    obtain ⟨hP2, hNd2, sstEnd, slEnd, hScEnd, hPresEnd, hLkEnd, hGeEnd, hHmEnd⟩ :=
      ih _ hP1 hSc1 hPres1 (fun e' he' => hSpec e' (List.Mem.tail _ he')) hNextOr
    exact ⟨hP2, fun v => (hNd2 v).trans (hNd1 v), sstEnd, slEnd, hScEnd, hPresEnd, hLkEnd, hGeEnd, hHmEnd⟩

private theorem step_createDelegation_forwardSlice_post {s1 s2 : State}
    {spec : DelegationLinkSpec} {lbl : Label} {σ : ScopeId} {sst1 : ScopeLocalState}
    {reqMask : CapMask}
    (hP1 : MatPlacementWF s1.cfg s1.mat)
    (hSc1 : s1.mat.scopeState σ = some sst1)
    (hCreate : IsCreateDelegationFor spec lbl)
    (hMem : (σ, (reqMask, .forwardFromGrantEpoch)) ∈ spec.scopeCapMap)
    (hAllMode : ∀ m hm, (σ, (m, hm)) ∈ spec.scopeCapMap → hm = .forwardFromGrantEpoch)
    (hStep : step s1 lbl = some s2) :
    s2.cfg = s1.cfg ∧
    (∀ v, s2.mat.nodeState v = s1.mat.nodeState v) ∧
    ∃ sst2 sl, s2.mat.scopeState σ = some sst2 ∧
      ScopePayloadPreserved sst1 sst2 ∧
      mapLookup spec.id sst2.linkSlices = some sl ∧
      sl.grantEpoch = sst1.scopeEpoch + 1 ∧
      sl.historyMode = .forwardFromGrantEpoch := by
  have hCfgEq : s2.cfg = s1.cfg := step_preserves_cfg hStep
  have hDecomp :
      ∃ preEvs caller capAtScope reactiveTaint? sliceEvs domScopes,
        (∀ e ∈ preEvs, IsCreateDelegationPrefixEvent e) ∧
        foldCreateDelegationSlices s1.cfg s1.mat caller capAtScope reactiveTaint? spec.id spec.scopeCapMap =
          some (sliceEvs, domScopes) ∧
        s2 = commitEvents s1 (preEvs ++ sliceEvs) := by
    have hAuthPrefix : ∀ {p auth op evs},
        verifyDirectPrinAuth s1.cfg s1.mat p auth op = some evs →
        ∀ e ∈ evs, IsCreateDelegationPrefixEvent e := by
      intro p auth op evs hA
      unfold verifyDirectPrinAuth at hA
      obtain ⟨_, hA⟩ := ite_none_eq_some hA
      cases hPS : s1.mat.prinState s1.cfg p <;> cases auth <;> simp only [hPS] at hA <;> try contradiction
      · split at hA <;> try contradiction
        obtain ⟨_, hA⟩ := ite_some_none_eq_some hA
        injection hA with hEq; subst hEq; intro _ hm; cases hm
      · obtain ⟨_, hA⟩ := ite_some_none_eq_some hA
        injection hA with hEq; subst hEq
        intro e hm; simp only [List.mem_singleton] at hm; subst hm; trivial
    have hCoreExtract : ∀ {caller rootPrin chain? capAtScope isDH reactiveTaint? hopOrigin opEvs extra},
        execCoreOp s1 caller rootPrin chain? capAtScope isDH none reactiveTaint? hopOrigin
          (.opCreateDelegation spec) = some (opEvs, extra) →
        ∃ lc sliceEvs domScopes,
          foldCreateDelegationSlices s1.cfg s1.mat caller capAtScope reactiveTaint? spec.id spec.scopeCapMap =
            some (sliceEvs, domScopes) ∧
          opEvs = .evLinkCoreCreated (actorLog spec.delegatee) spec.delegatee lc :: sliceEvs := by
      intro caller rootPrin chain? capAtScope isDH reactiveTaint? hopOrigin opEvs extra hEx
      unfold execCoreOp at hEx; dsimp only at hEx
      obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
      obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
      obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
      cases hSl : foldCreateDelegationSlices s1.cfg s1.mat caller capAtScope reactiveTaint? spec.id spec.scopeCapMap with
      | none => rw [hSl] at hEx; simp at hEx
      | some pSl =>
        rcases pSl with ⟨sliceEvs, domScopes⟩
        rw [hSl] at hEx; dsimp only at hEx
        injection hEx with hPair; injection hPair with hEvs _
        exact ⟨_, sliceEvs, domScopes, rfl, hEvs.symm⟩
    unfold step at hStep
    cases lbl with
    | lblPrincipal p auth op =>
      cases op with
      | opCreateDelegation sp =>
        dsimp only [IsCreateDelegationFor] at hCreate
        subst sp
        cases auth with
        | prinRecSig _ _ => simp at hStep
        | scopeRecSig v pkRec sig =>
          dsimp only at hStep
          cases hNV : s1.mat.nodeState v with
          | none => simp [hNV] at hStep
          | some _ =>
            simp only [hNV] at hStep
            obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
            unfold execCoreOp at hStep; simp at hStep
        | activeSess tok =>
          dsimp only at hStep
          cases hAuth : verifyDirectPrinAuth s1.cfg s1.mat p (.activeSess tok) (.opCreateDelegation spec) with
          | none => rw [hAuth] at hStep; simp at hStep
          | some authEvs =>
            rw [hAuth] at hStep; dsimp only at hStep
            cases hEx : execCoreOp s1 (.root p) p none (fun σ0 => some (rootAuthOnScope s1.cfg s1.mat p σ0))
                true none none .directOrDelegated (.opCreateDelegation spec) with
            | none => rw [hEx] at hStep; simp at hStep
            | some pair =>
              rcases pair with ⟨opEvs, extra⟩
              rw [hEx] at hStep; dsimp only at hStep
              injection hStep with hEq
              obtain ⟨lc, sliceEvs, domScopes, hFold, hOpEq⟩ := hCoreExtract hEx
              subst hOpEq
              refine ⟨authEvs ++ [.evLinkCoreCreated (actorLog spec.delegatee) spec.delegatee lc],
                .root p, _, none, sliceEvs, domScopes, ?_, hFold, ?_⟩
              · intro e hm
                cases List.mem_append.mp hm with
                | inl h1 => exact hAuthPrefix hAuth e h1
                | inr h2 => simp only [List.mem_singleton] at h2; subst h2; trivial
              · simpa [List.append_assoc] using hEq.symm
        | bootSig pk sig =>
          dsimp only at hStep
          cases hAuth : verifyDirectPrinAuth s1.cfg s1.mat p (.bootSig pk sig) (.opCreateDelegation spec) with
          | none => rw [hAuth] at hStep; simp at hStep
          | some authEvs =>
            rw [hAuth] at hStep; dsimp only at hStep
            cases hEx : execCoreOp s1 (.root p) p none (fun σ0 => some (rootAuthOnScope s1.cfg s1.mat p σ0))
                true none none .directOrDelegated (.opCreateDelegation spec) with
            | none => rw [hEx] at hStep; simp at hStep
            | some pair =>
              rcases pair with ⟨opEvs, extra⟩
              rw [hEx] at hStep; dsimp only at hStep
              injection hStep with hEq
              obtain ⟨lc, sliceEvs, domScopes, hFold, hOpEq⟩ := hCoreExtract hEx
              subst hOpEq
              refine ⟨authEvs ++ [.evLinkCoreCreated (actorLog spec.delegatee) spec.delegatee lc],
                .root p, _, none, sliceEvs, domScopes, ?_, hFold, ?_⟩
              · intro e hm
                cases List.mem_append.mp hm with
                | inl h1 => exact hAuthPrefix hAuth e h1
                | inr h2 => simp only [List.mem_singleton] at h2; subst h2; trivial
              · simpa [List.append_assoc] using hEq.symm
      | _ => simp [IsCreateDelegationFor] at hCreate
    | lblDelegated a chain sess op =>
      cases op with
      | opCreateDelegation sp =>
        dsimp only [IsCreateDelegationFor] at hCreate
        subst sp
        dsimp only at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases hStA : mapLookup (agentLog a) s1.mat.streams with
        | none => rw [hStA] at hStep; simp at hStep
        | some stAg =>
          rw [hStA] at hStep; dsimp only at hStep
          cases hAst : mapLookup a stAg.agents with
          | none => rw [hAst] at hStep; simp at hStep
          | some _ =>
            rw [hAst] at hStep; dsimp only at hStep
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases chain with
            | nil => simp at hStep
            | cons firstId restChain =>
              dsimp only at hStep
              cases hFC : s1.mat.findLinkCore firstId with
              | none => rw [hFC] at hStep; simp at hStep
              | some firstCore =>
                rw [hFC] at hStep; dsimp only at hStep
                cases hDel : firstCore.delegator with
                | agent _ => rw [hDel] at hStep; simp at hStep
                | root p0 =>
                  rw [hDel] at hStep; dsimp only at hStep
                  cases hLcs : collectActiveLinkCores s1.cfg s1.mat (firstId :: restChain) with
                  | none => rw [hLcs] at hStep; simp at hStep
                  | some lcs =>
                    cases hEx : execCoreOp s1 (.agent a) p0 (some (firstId :: restChain))
                        (chainRootCapFn s1.cfg s1.mat a p0 (firstId :: restChain))
                        false none none .directOrDelegated (.opCreateDelegation spec) with
                    | none => rw [hLcs, hEx] at hStep; simp at hStep
                    | some pair =>
                      rcases pair with ⟨opEvs, extra⟩
                      rw [hLcs, hEx] at hStep; dsimp only at hStep
                      obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                      injection hStep with hEq
                      obtain ⟨lc, sliceEvs, domScopes, hFold, hOpEq⟩ := hCoreExtract hEx
                      subst hOpEq
                      refine ⟨[ .evIncAgentNonce (agentLog a) a
                              , .evSpendAgentFuel (agentLog a) a (1 + extra) ] ++
                              lcs.map (fun lc0 => CommittedEvent.evLinkTriggerInc (actorLog lc0.delegatee) lc0.delegatee lc0.id) ++
                              [.evLinkCoreCreated (actorLog spec.delegatee) spec.delegatee lc],
                        .agent a, _, none, sliceEvs, domScopes, ?_, hFold, ?_⟩
                      · intro e hm
                        cases List.mem_append.mp hm with
                        | inl h12 =>
                          cases List.mem_append.mp h12 with
                          | inl h1 =>
                            simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
                            rcases h1 with rfl | rfl <;> trivial
                          | inr h2 =>
                            rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2; trivial
                        | inr h3 => simp only [List.mem_singleton] at h3; subst h3; trivial
                      · simpa [List.append_assoc] using hEq.symm
      | _ => simp [IsCreateDelegationFor] at hCreate
    | lblReactive evId a chainAct sess rop =>
      cases rop with
      | opCreateDelegation sp =>
        dsimp only [IsCreateDelegationFor] at hCreate
        subst sp
        dsimp only at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases hStA : mapLookup (agentLog a) s1.mat.streams with
        | none => simp [hStA] at hStep
        | some stAg =>
          cases hWE : s1.mat.findWatchEvent evId with
          | none => simp [hStA, hWE] at hStep
          | some weTriple =>
            rcases weTriple with ⟨ℓSrc, σSrc, wev⟩
            simp only [hStA, hWE] at hStep
            cases hAst : mapLookup a stAg.agents with
            | none => simp [hAst] at hStep
            | some _ =>
              cases hSS : s1.mat.scopeState σSrc with
              | none => simp [hAst, hSS] at hStep
              | some sstSrc =>
                simp only [hAst, hSS] at hStep
                obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                cases hEC : evalChain s1.cfg s1.mat (.agent a) wev.watchChain σSrc with
                | none => simp [hEC] at hStep
                | some ecTriple =>
                  rcases ecTriple with ⟨pWatch, _, _⟩
                  cases hCR : checkScopeRead s1.cfg s1.mat (.agent a) (some wev.watchChain) σSrc with
                  | none => simp [hEC, hCR] at hStep
                  | some _ =>
                    simp only [hEC, hCR] at hStep
                    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                    cases hLcs : collectActiveLinkCores s1.cfg s1.mat chainAct with
                    | none => rw [hLcs] at hStep; simp at hStep
                    | some lcs =>
                      cases hEx : execCoreOp s1 (.agent a) pWatch (some chainAct)
                          (chainRootCapFn s1.cfg s1.mat a pWatch chainAct) false none
                          (reactiveTaintOpt sstSrc σSrc) (.reactive wev.hopsRem) (.opCreateDelegation spec) with
                      | none => rw [hLcs, hEx] at hStep; simp at hStep
                      | some pair =>
                        rcases pair with ⟨opEvs, extra⟩
                        rw [hLcs, hEx] at hStep; dsimp only at hStep
                        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                        injection hStep with hEq
                        obtain ⟨lc, sliceEvs, domScopes, hFold, hOpEq⟩ := hCoreExtract hEx
                        subst hOpEq
                        refine ⟨[ .evIncAgentNonce (agentLog a) a
                                , .evSpendAgentFuel (agentLog a) a (1 + extra)
                                , .evWatchConsumed ℓSrc σSrc evId ] ++
                                lcs.map (fun lc0 => CommittedEvent.evLinkTriggerInc (actorLog lc0.delegatee) lc0.delegatee lc0.id) ++
                                [.evLinkCoreCreated (actorLog spec.delegatee) spec.delegatee lc],
                          .agent a, _, _, sliceEvs, domScopes, ?_, hFold, ?_⟩
                        · intro e hm
                          cases List.mem_append.mp hm with
                          | inl h12 =>
                            cases List.mem_append.mp h12 with
                            | inl h1 =>
                              simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
                              rcases h1 with rfl | rfl | rfl <;> trivial
                            | inr h2 =>
                              rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2; trivial
                          | inr h3 => simp only [List.mem_singleton] at h3; subst h3; trivial
                        · simpa [List.append_assoc] using hEq.symm
      | _ => simp [IsCreateDelegationFor] at hCreate
    | lblArtifactOp invId mop =>
      cases mop with
      | mopDelegate sp =>
        dsimp only [IsCreateDelegationFor] at hCreate
        subst sp
        dsimp only at hStep
        cases hOF : s1.mat.findOpenFrame invId with
        | none => simp [hOF] at hStep
        | some fTriple =>
          rcases fTriple with ⟨ℓHost, σHost, ctx⟩
          simp only [hOF] at hStep
          cases hLH : mapLookup ℓHost s1.mat.streams with
          | none => simp [hLH] at hStep
          | some stHost =>
            simp only [hLH] at hStep
            cases hSH : mapLookup σHost stHost.scopes with
            | none => simp [hSH] at hStep
            | some _ =>
              simp only [hSH] at hStep
              obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
              cases hMop : execArtifactMicroOp s1 ℓHost σHost ctx (.mopDelegate spec) with
              | none => rw [hMop] at hStep; simp at hStep
              | some mEvs =>
                rw [hMop] at hStep; dsimp only at hStep
                injection hStep with hStepEq
                unfold execArtifactMicroOp at hMop; dsimp only at hMop
                let hLiveFn : ScopeId → Option CapMask := fun σ0 =>
                  match liveAuthOnScope s1.cfg s1.mat ctx.caller ctx.chain? σ0 with
                  | some (_, cLive) => some (CapMask.meet ctx.cap cLive)
                  | none => none
                let checkFT (dst : DeclassTarget) : Bool :=
                  ctx.taintedBy.all fun σSrc =>
                    match dst with
                    | .toScope σDst =>
                      if σSrc == σDst then true
                      else match hLiveFn σSrc with | some hS => decide ((σSrc, dst) ∈ hS.declassifyEdges) | none => false
                    | _ => match hLiveFn σSrc with | some hS => decide ((σSrc, dst) ∈ hS.declassifyEdges) | none => false
                change (match execCoreOp s1 ctx.caller ctx.rootPrin ctx.chain? hLiveFn false none none (.artifactOp ctx.hopBudget) (.opCreateDelegation spec) with
                  | some (dEvs, _) =>
                    if checkFT (.toScope σHost) && (spec.scopeCapMap.all fun (σ0, _) => checkFT (.toScope σ0)) then
                      some (CommittedEvent.evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy :: dEvs)
                    else none
                  | none => none) = some mEvs at hMop
                cases hEx : execCoreOp s1 ctx.caller ctx.rootPrin ctx.chain? hLiveFn false none none (.artifactOp ctx.hopBudget) (.opCreateDelegation spec) with
                | none => simp [hEx] at hMop
                | some pair =>
                  rcases pair with ⟨opEvs, extra⟩
                  simp only [hEx] at hMop
                  obtain ⟨_, hMop⟩ := ite_some_none_eq_some hMop
                  injection hMop with hMEq
                  have hEq : commitEvents s1 (CommittedEvent.evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy :: opEvs) = s2 := by
                    rw [hMEq]; exact hStepEq
                  obtain ⟨lc, sliceEvs, domScopes, hFold, hOpEq⟩ := hCoreExtract hEx
                  subst hOpEq
                  refine ⟨[ .evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy
                          , .evLinkCoreCreated (actorLog spec.delegatee) spec.delegatee lc ],
                    ctx.caller, _, none, sliceEvs, domScopes, ?_, hFold, ?_⟩
                  · intro e hm
                    simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
                    rcases hm with rfl | rfl <;> trivial
                  · exact hEq.symm
      | _ => simp [IsCreateDelegationFor] at hCreate
    | _ => simp [IsCreateDelegationFor] at hCreate
  obtain ⟨preEvs, caller, capAtScope, reactiveTaint?, sliceEvs, domScopes, hPreFlag, hFold, hCommit⟩ := hDecomp
  have hMat2 : s2.mat =
      (sliceEvs.map (fun e => (eventStream e, e))).foldl (applyGlobal s1.cfg)
        ((preEvs.map (fun e => (eventStream e, e))).foldl (applyGlobal s1.cfg) s1.mat) := by
    rw [hCommit]; unfold commitEvents; dsimp only; rw [List.map_append, List.foldl_append]
  obtain ⟨hPpre, hNdPre, sstMid, hScMid, hPresMid⟩ :=
    foldPrefix_preserves_scopePayload s1.cfg s1.mat preEvs hP1 hPreFlag hSc1
  obtain ⟨hSpec, hExSl⟩ := foldCreateDelegationSlices_forwardSlice_spec hFold hSc1 hAllMode
  obtain ⟨_, hNdSl, sst2, sl2, hSc2, hPres2, hLk2, hGe2, hHm2⟩ :=
    foldSliceEvs_establishes_forwardSlice s1.cfg _ sliceEvs hPpre hScMid hPresMid hSpec
      (Or.inr (hExSl ⟨reqMask, hMem⟩))
  rw [← hMat2] at hNdSl hSc2
  exact ⟨hCfgEq, fun v => (hNdSl v).trans (hNdPre v), sst2, sl2, hSc2, hPres2, hLk2, hGe2, hHm2⟩

/-- `M30` (`Safe_DelegationForwardFromGrantEpochExcludesPreGrant`, `CE11`):
    On ANY reachable state `s1` (`Reachable cfg s1`) with `s1.mat.scopeState σ = some sst1`,
    if a delegation `spec` granting `(σ, (reqMask, .forwardFromGrantEpoch))` (with no overriding
    historical entry for `σ` in `spec.scopeCapMap`) is created via `step s1 lbl = some s2`
    (`IsCreateDelegationFor spec lbl` — covering direct principal `.lblPrincipal`, delegated
    `.lblDelegated`, reactive `.lblReactive`, and artifact `.mopDelegate`), then the committed
    slice on `σ` stamps `sl.grantEpoch = sst1.scopeEpoch + 1`, and for EVERY agent `a` and EVERY
    delegation chain `chain` containing `spec.id`:
    (1) Strict watermark bound: `checkScopeRead s2.cfg s2.mat (.agent a) (some chain) σ = some eMin`
        implies `sst1.scopeEpoch + 1 ≤ eMin`;
    (2) Pre-grant data exclusion (`evalRead`): for every pre-grant datum `mapLookup k sst1.data = some (val, ew)`,
        every `hint?`, and every `evalRead s2 (.agent a) (some chain) σ hint? = some entries`,
        `mapLookup k entries = none`;
    (3) Pre-grant micro-op read exclusion (`mopRead`): for every pre-grant datum `mapLookup k sst1.data = some (val, ew)`
        and open frame `ctx` with `ctx.caller = .agent a` and `ctx.chain? = some chain`,
        `execArtifactMicroOp s2 ℓHost σHost ctx (.mopRead σ k dstReg) = some evs` binds `dstReg` to `.valNone`;
    (4) Pre-grant export overlay exclusion (`resExpKey` & `resolve`): whenever `s1.mat.nodeState v = some nst`
        with `nst.expScope = σ`, for every snapshot `mapLookup t sst1.expSnaps = some snap` with
        `snap.deps = []` and every pre-grant overlay `mapLookup k snap.ov = some (cell, ew)`,
        `(resExpKey s2.cfg s2.mat (.agent a) (some chain) k (fuel' + 1) v t ancestors visited).1 = none`
        (and when `mapLookup sst1.scopeEpoch sst1.expSnaps = some snap` with `snap.deps = []` and
        `mapLookup k snap.ov = some (cell, ew)`, `(resolve s2.cfg s2.mat (.agent a) (some chain) σ k).1 = none`);
    (5) Pre-grant inbound ask exclusion (`evalReadInbound`): whenever `s1.mat.nodeState v = some nst`
        with `nst.inbScope = σ`, for every pre-grant ask `mapLookup (pQS, rid) sst1.inbox = some rec`,
        `evalReadInbound s2 (.agent a) (some chain) v pQS rid = none`. -/
/- @tracks M30 -> [C2, C3, P6, P8, P15, P28, P29] -/
theorem Safe_DelegationForwardFromGrantEpochExcludesPreGrant :
    ∀ (cfg : Config) (s1 s2 : State) (spec : DelegationLinkSpec) (lbl : Label)
      (σ : ScopeId) (sst1 : ScopeLocalState) (reqMask : CapMask),
      Reachable cfg s1 →
      s1.mat.scopeState σ = some sst1 →
      IsCreateDelegationFor spec lbl →
      (σ, (reqMask, .forwardFromGrantEpoch)) ∈ spec.scopeCapMap →
      (∀ m hm, (σ, (m, hm)) ∈ spec.scopeCapMap → hm = .forwardFromGrantEpoch) →
      step s1 lbl = some s2 →
      (∃ sst2 sl, s2.mat.scopeState σ = some sst2 ∧
        mapLookup spec.id sst2.linkSlices = some sl ∧
        sl.grantEpoch = sst1.scopeEpoch + 1 ∧
        sl.historyMode = .forwardFromGrantEpoch) ∧
      ∀ (a : AgentId) (chain : List DelegationId),
        spec.id ∈ chain →
        (∀ eMin, checkScopeRead s2.cfg s2.mat (.agent a) (some chain) σ = some eMin →
          sst1.scopeEpoch + 1 ≤ eMin) ∧
        (∀ k val ew hint? entries,
          mapLookup k sst1.data = some (val, ew) →
          evalRead s2 (.agent a) (some chain) σ hint? = some entries →
          mapLookup k entries = none) ∧
        (∀ ℓHost σHost ctx k val ew dstReg evs,
          ctx.caller = .agent a →
          ctx.chain? = some chain →
          mapLookup k sst1.data = some (val, ew) →
          execArtifactMicroOp s2 ℓHost σHost ctx (.mopRead σ k dstReg) = some evs →
          ∃ newTaints, evs = [.evFrameStep ℓHost σHost ctx.invId (mapSet dstReg .valNone ctx.readBuf) newTaints]) ∧
        (∀ v nst t snap k cell ew,
          s1.mat.nodeState v = some nst →
          nst.expScope = σ →
          mapLookup t sst1.expSnaps = some snap →
          snap.deps = [] →
          mapLookup k snap.ov = some (cell, ew) →
          (∀ fuel' ancestors visited,
            (resExpKey s2.cfg s2.mat (.agent a) (some chain) k (fuel' + 1) v t ancestors visited).1 = none) ∧
          (t = sst1.scopeEpoch →
            (resolve s2.cfg s2.mat (.agent a) (some chain) σ k).1 = none)) ∧
        (∀ v nst pQS rid rec,
          s1.mat.nodeState v = some nst →
          nst.inbScope = σ →
          mapLookup (pQS, rid) sst1.inbox = some rec →
          evalReadInbound s2 (.agent a) (some chain) v pQS rid = none) := by
  intro cfg s1 s2 spec lbl σ sst1 reqMask hReach1 hSc1 hCreate hMem hAllMode hStep
  obtain ⟨_, hP1, hWF1⟩ := reachable_placement_and_WF hReach1
  obtain ⟨_, hScopeWF1⟩ := reachable_scopeWriteEpochsWF hReach1
  obtain ⟨hND1, hData1, _, _, hSnaps1, _, hInb1⟩ := hScopeWF1 σ sst1 hSc1
  obtain ⟨hCfgEq, hNdEq, sst2, sl, hSc2, hPres, hLkSl, hGeSl, hHmSl⟩ :=
    step_createDelegation_forwardSlice_post hP1 hSc1 hCreate hMem hAllMode hStep
  rcases hPres with ⟨_, hOwnerEq, hRoleEq, hEpEq, hDataEq, _, _, _, hSnapsEq, _, hInbEq⟩
  refine ⟨⟨sst2, sl, hSc2, hLkSl, hGeSl, hHmSl⟩, ?_⟩
  intro a chain hInChain
  have hWmBound : ∀ eMin, checkScopeRead s2.cfg s2.mat (.agent a) (some chain) σ = some eMin →
      sst1.scopeEpoch + 1 ≤ eMin := by
    intro eMin hCR
    unfold checkScopeRead at hCR; dsimp only at hCR
    cases hEC : evalChain s2.cfg s2.mat (.agent a) chain σ with
    | none => rw [hEC] at hCR; simp at hCR
    | some tr =>
      rcases tr with ⟨p0, cEff, eChain⟩
      rw [hEC] at hCR; dsimp only at hCR
      by_cases hInR : σ ∈ cEff.readScopes
      · simp only [hInR, ↓reduceIte] at hCR
        cases hRoot : checkRootScopeReadWatermark s2.cfg s2.mat p0 σ with
        | none => rw [hRoot] at hCR; simp at hCR
        | some eRoot =>
          rw [hRoot] at hCR; injection hCR with hEq
          obtain ⟨_, sst', hSc', hLinks⟩ :=
            Safe_DelegationAttenuation.2.1 s2.cfg s2.mat (.agent a) chain σ p0 cEff eChain hEC
          rw [hSc2] at hSc'; injection hSc' with hSstEq; subst hSstEq
          obtain ⟨_, sl', _, hSL', _, hWmLe, _⟩ := hLinks spec.id hInChain
          rw [hLkSl] at hSL'; injection hSL' with hSlEq; subst hSlEq
          have hSlWm : sliceWatermark sl = sst1.scopeEpoch + 1 := by
            unfold sliceWatermark; rw [hHmSl, hGeSl]
          rw [hSlWm] at hWmLe
          have hMaxR : eChain ≤ Nat.max eRoot eChain := Nat.le_max_right eRoot eChain
          omega
      · simp [hInR] at hCR
  refine ⟨hWmBound, ?_, ?_, ?_, ?_⟩
  · -- (2) `evalRead` excludes pre-grant `k`
    intro k val ew hint? entries hLook1 hER
    have hEwLe : ew ≤ sst1.scopeEpoch := hData1 k val ew (mapLookup_some_mem hLook1)
    unfold evalRead at hER
    cases hCR : checkScopeRead s2.cfg s2.mat (.agent a) (some chain) σ with
    | none => rw [hCR] at hER; simp at hER
    | some eMin =>
      have hMinGe := hWmBound eMin hCR
      rw [hCR, hSc2] at hER; dsimp only at hER
      injection hER with hEntEq; subst hEntEq
      apply mapLookup_none_of_not_mem_fst
      intro p hp hKeyEq
      rcases p with ⟨k', val', ew'⟩
      dsimp only at hKeyEq; subst hKeyEq
      rw [List.mem_filter, hDataEq] at hp
      have hLook' := mem_of_noDupList_fst_eq_mapLookup hND1 hp.1
      rw [hLook1] at hLook'
      injection hLook' with hPair; injection hPair with _ hEwEq; subst hEwEq
      have hGe : ew ≥ eMin := of_decide_eq_true hp.2
      omega
  · -- (3) `mopRead` binds `.valNone` on pre-grant `k`
    intro ℓHost σHost ctx k val ew dstReg evs hCal hCh hLook1 hExec
    have hEwLe : ew ≤ sst1.scopeEpoch := hData1 k val ew (mapLookup_some_mem hLook1)
    unfold execArtifactMicroOp at hExec; dsimp only at hExec
    rw [hCal, hCh] at hExec
    cases hLA : liveAuthOnScope s2.cfg s2.mat (.agent a) (some chain) σ <;>
      cases hCR : checkScopeRead s2.cfg s2.mat (.agent a) (some chain) σ <;>
      simp only [hLA, hCR, hSc2] at hExec <;> try contradiction
    rename_i _ eMin
    have hMinGe := hWmBound eMin hCR
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    rw [hDataEq, hLook1] at hExec
    have hDecF : decide (ew ≥ eMin) = false := decide_eq_false (by omega)
    simp only [hDecF, Bool.false_eq_true, ↓reduceIte] at hExec
    injection hExec with hEq
    exact ⟨_, hEq.symm⟩
  · -- (4) `resExpKey` & `resolve` exclude pre-grant overlays (even with `anchoredClosure`)
    intro v nst t snap k cell ew hNd1 hExpEq hSnap1 hDeps hOv1
    subst hExpEq
    have hNd2 : s2.mat.nodeState v = some nst := by rw [hNdEq]; exact hNd1
    obtain ⟨hSnapOvBound, hSnapAncBound⟩ := hSnaps1 t snap (mapLookup_some_mem hSnap1)
    have hEwLe : ew ≤ sst1.scopeEpoch := hSnapOvBound k cell ew (mapLookup_some_mem hOv1)
    have hResKey : ∀ fuel' ancestors visited,
        (resExpKey s2.cfg s2.mat (.agent a) (some chain) k (fuel' + 1) v t ancestors visited).1 = none := by
      intro fuel' ancestors visited
      unfold resExpKey
      simp only [hNd2, hSc2, hEpEq, hSnapsEq]
      split
      · rfl
      · cases hCR : checkScopeRead s2.cfg s2.mat (.agent a) (some chain) nst.expScope with
        | none => rfl
        | some eMin =>
          have hMinGe := hWmBound eMin hCR
          rw [hSnap1]
          cases callerRootPrincipal s2.cfg s2.mat (.agent a) (some chain) nst.expScope with
          | none => rfl
          | some _ =>
            dsimp only
            have hDecOv : decide (ew ≥ eMin) = false := decide_eq_false (by omega)
            rw [hOv1]
            have hAncExclude :
                (match mapLookup k snap.anchoredClosure with
                 | some (dAnc, ewa) =>
                   if decide (ewa ≥ eMin) then (some dAnc, ([] : List CycleDiag), visited)
                   else (none, [], visited)
                 | none => (none, [], visited)).1 = none := by
              cases hAncL : mapLookup k snap.anchoredClosure with
              | none => rfl
              | some pair =>
                rcases pair with ⟨dAnc, ewa⟩
                have hEwaLe : ewa ≤ sst1.scopeEpoch := hSnapAncBound k dAnc ewa (mapLookup_some_mem hAncL)
                have hDecAnc : decide (ewa ≥ eMin) = false := decide_eq_false (by omega)
                simp [hDecAnc]
            cases cell with
            | localValue _ =>
              simp only [hDecOv, Bool.false_eq_true, ↓reduceIte, hDeps, List.foldl_nil]
              exact hAncExclude
            | suppress =>
              simp only [hDecOv, Bool.false_eq_true, ↓reduceIte, hDeps, List.foldl_nil]
              exact hAncExclude
            | inherit =>
              simp only [hDeps, List.foldl_nil]
              exact hAncExclude
    refine ⟨hResKey, ?_⟩
    intro hTEq; subst hTEq
    obtain ⟨stN, hLN, hLookN⟩ := nodeState_some_lookup_ce11 hP1 hNd1
    have hVAct : v ∈ s1.mat.activeNodes :=
      (activeNodes_iff_lookup hP1 v).mpr ⟨nst.homeLog, stN, nst, hLN, hLookN⟩
    obtain ⟨nstW, hNdW, _, _, _, ⟨sExpW, hScExpW, hOwnW, hRoleW⟩, _⟩ := hWF1.2.2.2.2 v hVAct
    rw [hNd1] at hNdW; injection hNdW with hNstEq; subst hNstEq
    rw [hSc1] at hScExpW; injection hScExpW with hSstEq; subst hSstEq
    unfold resolve
    cases hCR : checkScopeRead s2.cfg s2.mat (.agent a) (some chain) nst.expScope with
    | none => rfl
    | some _ =>
      simp only [hSc2, hRoleEq, hRoleW, hOwnerEq, hOwnW, hEpEq]
      exact hResKey s2.mat.activeNodes.length [v] [(v, sst1.scopeEpoch)]
  · -- (5) `evalReadInbound` excludes pre-grant inbound asks
    intro v nst pQS rid rec hNd1 hInbScopeEq hLookInb1
    subst hInbScopeEq
    have hNd2 : s2.mat.nodeState v = some nst := by rw [hNdEq]; exact hNd1
    have hRecLe : rec.writeEpoch ≤ sst1.scopeEpoch := hInb1 (pQS, rid) rec (mapLookup_some_mem hLookInb1)
    unfold evalReadInbound
    rw [hNd2]; dsimp only
    rw [hSc2]
    cases liveAuthOnScope s2.cfg s2.mat (.agent a) (some chain) nst.inbScope with
    | none => rfl
    | some lp =>
      rcases lp with ⟨p0, cEff⟩
      dsimp only
      rw [hInbEq, hLookInb1]; dsimp only
      cases hCR : checkScopeRead s2.cfg s2.mat (.agent a) (some chain) nst.inbScope with
      | none => rfl
      | some eMin =>
        have hMinGe := hWmBound eMin hCR
        have hDecF : decide (rec.writeEpoch ≥ eMin) = false := decide_eq_false (by omega)
        simp only [hDecF, Bool.and_false, Bool.false_eq_true, ↓reduceIte]

/-- Duplicate-free `spec.scopeCapMap` corollary of `Safe_DelegationForwardFromGrantEpochExcludesPreGrant`:
    when `noDupList (spec.scopeCapMap.map Prod.fst) = true`, `(σ, (reqMask, .forwardFromGrantEpoch)) ∈ spec.scopeCapMap`
    automatically guarantees that no duplicate entry overrides `σ`'s `GrantHistoryMode`. -/
/- @tracks M30 -> [C2, C3, P6, P8, P15, P28, P29] -/
theorem Safe_DelegationForwardFromGrantEpochExcludesPreGrant_NoDup
    (cfg : Config) (s1 s2 : State) (spec : DelegationLinkSpec) (lbl : Label)
    (σ : ScopeId) (sst1 : ScopeLocalState) (reqMask : CapMask)
    (hReach1 : Reachable cfg s1)
    (hSc1 : s1.mat.scopeState σ = some sst1)
    (hCreate : IsCreateDelegationFor spec lbl)
    (hNDMap : noDupList (spec.scopeCapMap.map Prod.fst) = true)
    (hMem : (σ, (reqMask, .forwardFromGrantEpoch)) ∈ spec.scopeCapMap)
    (hStep : step s1 lbl = some s2) :
    (∃ sst2 sl, s2.mat.scopeState σ = some sst2 ∧
      mapLookup spec.id sst2.linkSlices = some sl ∧
      sl.grantEpoch = sst1.scopeEpoch + 1 ∧
      sl.historyMode = .forwardFromGrantEpoch) ∧
    ∀ (a : AgentId) (chain : List DelegationId),
      spec.id ∈ chain →
      (∀ eMin, checkScopeRead s2.cfg s2.mat (.agent a) (some chain) σ = some eMin →
        sst1.scopeEpoch + 1 ≤ eMin) ∧
      (∀ k val ew hint? entries,
        mapLookup k sst1.data = some (val, ew) →
        evalRead s2 (.agent a) (some chain) σ hint? = some entries →
        mapLookup k entries = none) ∧
      (∀ ℓHost σHost ctx k val ew dstReg evs,
        ctx.caller = .agent a →
        ctx.chain? = some chain →
        mapLookup k sst1.data = some (val, ew) →
        execArtifactMicroOp s2 ℓHost σHost ctx (.mopRead σ k dstReg) = some evs →
        ∃ newTaints, evs = [.evFrameStep ℓHost σHost ctx.invId (mapSet dstReg .valNone ctx.readBuf) newTaints]) ∧
      (∀ v nst t snap k cell ew,
        s1.mat.nodeState v = some nst →
        nst.expScope = σ →
        mapLookup t sst1.expSnaps = some snap →
        snap.deps = [] →
        mapLookup k snap.ov = some (cell, ew) →
        (∀ fuel' ancestors visited,
          (resExpKey s2.cfg s2.mat (.agent a) (some chain) k (fuel' + 1) v t ancestors visited).1 = none) ∧
        (t = sst1.scopeEpoch →
          (resolve s2.cfg s2.mat (.agent a) (some chain) σ k).1 = none)) ∧
      (∀ v nst pQS rid rec,
        s1.mat.nodeState v = some nst →
        nst.inbScope = σ →
        mapLookup (pQS, rid) sst1.inbox = some rec →
        evalReadInbound s2 (.agent a) (some chain) v pQS rid = none) := by
  apply Safe_DelegationForwardFromGrantEpochExcludesPreGrant cfg s1 s2 spec lbl σ sst1 reqMask
    hReach1 hSc1 hCreate hMem _ hStep
  intro m hm hIn
  have h1 := mem_of_noDupList_fst_eq_mapLookup hNDMap hMem
  have h2 := mem_of_noDupList_fst_eq_mapLookup hNDMap hIn
  rw [h1] at h2
  injection h2 with hPair; injection hPair with _ hHm
  exact hHm.symm

/-- `M30` (`Safe_GrantWatermarkAndRevocationEpoch`):
    (a) Pre-watermark exclusion across `evalRead` (all returned entries satisfy `ew ≥ eMin`, and when
        `sst.data` has duplicate-free keys or all pairs for `k` have `ew < eMin`, `mapLookup k entries = none`,
        including under `ForwardFromGrantEpoch` where `eMin ≥ grantEpoch > ew`), `mopRead` (`readVal = .valNone`),
        `lblReactive` (`wev.writeEpoch < eMinWatch` refuses with `step = none`), and `resExpKey` (an overlay
        entry `(cell, ew)` with `ew < eMin` is NOT decided locally and returns `none` when no upstream/closure
        provides `k`);
    (b) Revocation exclusion: once a principal's grant on `σ` is revoked (and principal is not admin, public,
        or extraReader) or any link in a delegated chain is revoked, `checkScopeRead = none`, so `evalRead`
        (even with arbitrary `_staleEpochHint?`), `resolve`, `evalSelfKnowledge`, and `lblReactive` all return
        `none` / `(none, [])` regardless of epoch. -/
/- @tracks M30 -> [C2, C3, P6, P8, P15, P28, P29] -/
theorem Safe_GrantWatermarkAndRevocationEpoch :
    -- (a.1) `ForwardFromGrantEpoch` watermark lower bounds for delegated slices & direct ACL grants
    (∀ (cfg : Config) (M : MatState) (a : AgentId) (chain : List DelegationId)
        (σ : ScopeId) (sst : ScopeLocalState) (lid : DelegationId) (sl : ScopeLinkSlice) (eMin : Nat),
      M.scopeState σ = some sst →
      lid ∈ chain →
      mapLookup lid sst.linkSlices = some sl →
      sl.historyMode = .forwardFromGrantEpoch →
      checkScopeRead cfg M (.agent a) (some chain) σ = some eMin →
      sl.grantEpoch ≤ eMin) ∧
    (∀ (cfg : Config) (M : MatState) (p : PrincipalId) (σ : ScopeId)
        (sst : ScopeLocalState) (g : AclGrant) (eMin : Nat),
      M.scopeState σ = some sst →
      p ∉ sst.admins →
      visAllows sst.vis sst.admins [] p = false →
      mapLookup p sst.aclGrants = some g →
      g.historyMode = .forwardFromGrantEpoch →
      checkScopeRead cfg M (.root p) none σ = some eMin →
      eMin = g.grantEpoch) ∧
    -- (a.2) `evalRead` excludes every datum with `ew < eMin` (ignoring any `_staleEpochHint?`)
    (∀ (s : State) (caller : ActorId) (chain? : Option (List DelegationId))
        (σ : ScopeId) (hint? : Option Nat) (eMin : Nat) (entries : List (SymbolKey × (Value × Nat))),
      checkScopeRead s.cfg s.mat caller chain? σ = some eMin →
      evalRead s caller chain? σ hint? = some entries →
      (∀ k val ew, (k, (val, ew)) ∈ entries → ew ≥ eMin) ∧
      (∀ sst k val ew, s.mat.scopeState σ = some sst →
        noDupList (sst.data.map Prod.fst) = true →
        mapLookup k sst.data = some (val, ew) →
        ew < eMin →
        mapLookup k entries = none)) ∧
    -- (a.3) `mopRead` binds `.valNone` whenever `mapLookup k sst.data = some (val, ew)` has `ew < eMin`
    (∀ (s : State) (ℓHost : LogId) (σHost : ScopeId) (ctx : InvCtx)
        (σ : ScopeId) (k : SymbolKey) (dstReg : RegId)
        (eMin : Nat) (sst : ScopeLocalState) (val : Value) (ew : Nat) (evs : List CommittedEvent),
      checkScopeRead s.cfg s.mat ctx.caller ctx.chain? σ = some eMin →
      s.mat.scopeState σ = some sst →
      mapLookup k sst.data = some (val, ew) →
      ew < eMin →
      execArtifactMicroOp s ℓHost σHost ctx (.mopRead σ k dstReg) = some evs →
      ∃ newTaints, evs = [.evFrameStep ℓHost σHost ctx.invId (mapSet dstReg .valNone ctx.readBuf) newTaints]) ∧
    -- (a.4) `lblReactive` refuses (`step = none`) whenever `wev.writeEpoch < eMinWatch`
    (∀ (s : State) (evId : WatchId) (a : AgentId) (chainAct : List DelegationId)
        (sess : AgentProof) (rop : CoreOp) (ℓSrc : LogId) (σSrc : ScopeId)
        (wev : WatchEvent) (eMinWatch : Nat),
      s.mat.findWatchEvent evId = some (ℓSrc, σSrc, wev) →
      checkScopeRead s.cfg s.mat (.agent a) (some wev.watchChain) σSrc = some eMinWatch →
      wev.writeEpoch < eMinWatch →
      step s (.lblReactive evId a chainAct sess rop) = none) ∧
    -- (a.5) `resExpKey` excludes pre-watermark overlay entry `(cell, ew)` with `ew < eMin` (even at `PinSnap 0`)
    (∀ (cfg : Config) (M : MatState) (caller : ActorId) (chain? : Option (List DelegationId))
        (k : SymbolKey) (fuel' : Nat) (v : NodeId) (t : Nat)
        (ancestors : List NodeId) (visited : List (NodeId × Nat))
        (nst : NodeLocalState) (sst : ScopeLocalState) (snap : ExpSnapshot)
        (eMin : Nat) (cell : OverlayCell) (ew : Nat),
      M.nodeState v = some nst →
      M.scopeState nst.expScope = some sst →
      checkScopeRead cfg M caller chain? nst.expScope = some eMin →
      mapLookup t sst.expSnaps = some snap →
      mapLookup k snap.ov = some (cell, ew) →
      ew < eMin →
      snap.deps = [] →
      mapLookup k snap.anchoredClosure = none →
      (resExpKey cfg M caller chain? k (fuel' + 1) v t ancestors visited).1 = none) ∧
    -- (b) Revocation exclusion: revoked ACL grant (for non-admin/non-vis reader) yields `checkScopeRead = none`,
    --     and `checkScopeRead = none` blocks `evalRead` (for all `hint?`), `resolve`, `evalSelfKnowledge`, and `lblReactive`
    (∀ (s : State) (p : PrincipalId) (σ : ScopeId) (sst : ScopeLocalState),
      s.mat.scopeState σ = some sst →
      p ∉ sst.admins →
      visAllows sst.vis sst.admins [] p = false →
      (mapLookup p sst.aclGrants = none ∨ ∃ g, mapLookup p sst.aclGrants = some g ∧ g.revoked = true) →
      checkScopeRead s.cfg s.mat (.root p) none σ = none) ∧
    (∀ (s : State) (caller : ActorId) (chain? : Option (List DelegationId)) (σ : ScopeId),
      checkScopeRead s.cfg s.mat caller chain? σ = none →
      (∀ hint?, evalRead s caller chain? σ hint? = none) ∧
      (∀ k, resolve s.cfg s.mat caller chain? σ k = (none, [])) ∧
      evalSelfKnowledge s caller chain? σ = none ∧
      (∀ evId a chainAct sess rop ℓSrc wev,
        caller = .agent a → chain? = some wev.watchChain →
        s.mat.findWatchEvent evId = some (ℓSrc, σ, wev) →
        step s (.lblReactive evId a chainAct sess rop) = none)) ∧
    -- (a.6 / CE11) Pre-grant write-then-delegate exclusion on ANY reachable state `s1`: creating a
    --     `ForwardFromGrantEpoch` delegation `spec` on `σ` stamps `sl.grantEpoch = sst1.scopeEpoch + 1`
    --     and excludes every pre-grant datum (`evalRead`, `mopRead`), pre-grant overlay (`resExpKey`,
    --     `resolve`), and pre-grant inbound ask (`evalReadInbound`) committed in `s1`
    (∀ (cfg : Config) (s1 s2 : State) (spec : DelegationLinkSpec) (lbl : Label)
        (σ : ScopeId) (sst1 : ScopeLocalState) (reqMask : CapMask),
      Reachable cfg s1 →
      s1.mat.scopeState σ = some sst1 →
      IsCreateDelegationFor spec lbl →
      (σ, (reqMask, .forwardFromGrantEpoch)) ∈ spec.scopeCapMap →
      (∀ m hm, (σ, (m, hm)) ∈ spec.scopeCapMap → hm = .forwardFromGrantEpoch) →
      step s1 lbl = some s2 →
      (∃ sst2 sl, s2.mat.scopeState σ = some sst2 ∧
        mapLookup spec.id sst2.linkSlices = some sl ∧
        sl.grantEpoch = sst1.scopeEpoch + 1 ∧
        sl.historyMode = .forwardFromGrantEpoch) ∧
      ∀ (a : AgentId) (chain : List DelegationId),
        spec.id ∈ chain →
        (∀ eMin, checkScopeRead s2.cfg s2.mat (.agent a) (some chain) σ = some eMin →
          sst1.scopeEpoch + 1 ≤ eMin) ∧
        (∀ k val ew hint? entries,
          mapLookup k sst1.data = some (val, ew) →
          evalRead s2 (.agent a) (some chain) σ hint? = some entries →
          mapLookup k entries = none) ∧
        (∀ ℓHost σHost ctx k val ew dstReg evs,
          ctx.caller = .agent a →
          ctx.chain? = some chain →
          mapLookup k sst1.data = some (val, ew) →
          execArtifactMicroOp s2 ℓHost σHost ctx (.mopRead σ k dstReg) = some evs →
          ∃ newTaints, evs = [.evFrameStep ℓHost σHost ctx.invId (mapSet dstReg .valNone ctx.readBuf) newTaints]) ∧
        (∀ v nst t snap k cell ew,
          s1.mat.nodeState v = some nst →
          nst.expScope = σ →
          mapLookup t sst1.expSnaps = some snap →
          snap.deps = [] →
          mapLookup k snap.ov = some (cell, ew) →
          (∀ fuel' ancestors visited,
            (resExpKey s2.cfg s2.mat (.agent a) (some chain) k (fuel' + 1) v t ancestors visited).1 = none) ∧
          (t = sst1.scopeEpoch →
            (resolve s2.cfg s2.mat (.agent a) (some chain) σ k).1 = none)) ∧
        (∀ v nst pQS rid rec,
          s1.mat.nodeState v = some nst →
          nst.inbScope = σ →
          mapLookup (pQS, rid) sst1.inbox = some rec →
          evalReadInbound s2 (.agent a) (some chain) v pQS rid = none)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, Safe_DelegationForwardFromGrantEpochExcludesPreGrant⟩
  · intro cfg M a chain σ sst lid sl eMin hSc hMem hSL hHist hCR
    unfold checkScopeRead at hCR
    dsimp only at hCR
    cases hEC : evalChain cfg M (.agent a) chain σ with
    | none => rw [hEC] at hCR; simp at hCR
    | some tr =>
      rcases tr with ⟨p0, cEff, eChain⟩
      rw [hEC] at hCR; dsimp only at hCR
      by_cases hInRead : σ ∈ cEff.readScopes
      · simp only [hInRead, ↓reduceIte] at hCR
        cases hRoot : checkRootScopeReadWatermark cfg M p0 σ with
        | none => rw [hRoot] at hCR; simp at hCR
        | some eRoot =>
          rw [hRoot] at hCR; injection hCR with hEq
          obtain ⟨_, sst', hSc', hLinks⟩ := Safe_DelegationAttenuation.2.1 cfg M (.agent a) chain σ p0 cEff eChain hEC
          rw [hSc] at hSc'; injection hSc' with hSstEq; subst hSstEq
          obtain ⟨_, sl', _, hSL', _, hWmLe, _⟩ := hLinks lid hMem
          rw [hSL] at hSL'; injection hSL' with hSlEq; subst hSlEq
          have hSlWm : sliceWatermark sl = sl.grantEpoch := by
            unfold sliceWatermark; rw [hHist]
          rw [hSlWm] at hWmLe
          have hMaxR : eChain ≤ Nat.max eRoot eChain := Nat.le_max_right eRoot eChain
          omega
      · simp [hInRead] at hCR
  · intro cfg M p σ sst g eMin hSc hNotAdm hVisF hGrant hHist hCR
    unfold checkScopeRead checkRootScopeReadWatermark at hCR
    simp only [hSc, hNotAdm, ↓reduceIte, hGrant, hVisF, Bool.false_eq_true, List.append_nil] at hCR
    by_cases hC : ((!g.revoked) && withinBound (M.clock cfg + 1) g.leaseExpiry && decide (σ ∈ g.mask.readScopes)) = true
    · simp only [hC, ↓reduceIte, List.foldl_nil] at hCR
      injection hCR with hEq
      rw [← hEq]
      unfold grantWatermark; rw [hHist]
    · have hCF := Bool.eq_false_iff.mpr hC
      simp [hCF] at hCR
  · intro s caller chain? σ hint? eMin entries hCR hER
    unfold evalRead at hER
    rw [hCR] at hER
    cases hSc : s.mat.scopeState σ with
    | none => rw [hSc] at hER; simp at hER
    | some sst0 =>
      rw [hSc] at hER; dsimp only at hER
      injection hER with hEntEq; subst hEntEq
      refine ⟨?_, ?_⟩
      · intro k val ew hMem
        rw [List.mem_filter] at hMem
        exact of_decide_eq_true hMem.2
      · intro sst k val ew hSc2 hND hLook hLt
        injection hSc2 with hEqS; subst hEqS
        apply mapLookup_none_of_not_mem_fst
        intro p hp hKeyEq
        rcases p with ⟨k', val', ew'⟩
        dsimp only at hKeyEq; subst hKeyEq
        rw [List.mem_filter] at hp
        have hLook' := mem_of_noDupList_fst_eq_mapLookup hND hp.1
        rw [hLook] at hLook'
        injection hLook' with hPairEq
        injection hPairEq with _ hEwEq
        subst hEwEq
        have hGe : ew ≥ eMin := of_decide_eq_true hp.2
        omega
  · intro s ℓHost σHost ctx σ k dstReg eMin sst val ew evs hCR hSc hLook hLt hExec
    unfold execArtifactMicroOp at hExec; dsimp only at hExec
    cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
    | none => simp [hLA] at hExec
    | some lp =>
      rcases lp with ⟨_, cLive⟩
      simp only [hLA, hCR, hSc] at hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      have hDecF : decide (ew ≥ eMin) = false := decide_eq_false (by omega)
      simp only [hLook, hDecF, Bool.false_eq_true, ↓reduceIte] at hExec
      injection hExec with hEq
      exact ⟨_, hEq.symm⟩
  · intro s evId a chainAct sess rop ℓSrc σSrc wev eMinWatch hWE hCR hLt
    unfold step; dsimp only
    apply ite_none_left_eq_none
    cases mapLookup (agentLog a) s.mat.streams with
    | none => simp
    | some stAg =>
      rw [hWE]; dsimp only
      cases mapLookup a stAg.agents with
      | none => simp
      | some ast =>
        cases s.mat.scopeState σSrc with
        | none => simp
        | some sstSrc =>
          dsimp only
          apply ite_none_left_eq_none
          cases evalChain s.cfg s.mat (.agent a) wev.watchChain σSrc with
          | none => simp
          | some ecTr =>
            rcases ecTr with ⟨pWatch, _, _⟩
            rw [hCR]; dsimp only
            have hLtT : decide (wev.writeEpoch < eMinWatch) = true := decide_eq_true hLt
            simp [hLtT]
  · intro cfg M caller chain? k fuel' v t ancestors visited nst sst snap eMin cell ew
      hN hS hCR hSnap hOv hLt hDeps hAnc
    unfold resExpKey
    simp only [hN, hS]
    split
    · rfl
    · rw [hCR, hSnap]
      cases callerRootPrincipal cfg M caller chain? nst.expScope with
      | none => rfl
      | some pRoot =>
        dsimp only
        have hDecF : decide (ew ≥ eMin) = false := decide_eq_false (by omega)
        rw [hOv]
        cases cell <;> simp [hDecF, hDeps, hAnc]
  · intro s p σ sst hSc hNotAdm hVisF hRevOrNone
    unfold checkScopeRead checkRootScopeReadWatermark
    simp only [hSc, hNotAdm, ↓reduceIte, hVisF, Bool.false_eq_true, List.append_nil]
    cases hRevOrNone with
    | inl hNone => simp [hNone]
    | inr hSome =>
      obtain ⟨g, hLook, hRev⟩ := hSome
      simp [hLook, hRev]
  · intro s caller chain? σ hCR
    refine ⟨?_, ?_, ?_, ?_⟩
    · intro hint?; unfold evalRead; rw [hCR]
    · intro k; unfold resolve; rw [hCR]
    · unfold evalSelfKnowledge; rw [hCR]
    · intro evId a chainAct sess rop ℓSrc wev hCal hCh hWE
      subst hCal hCh
      unfold step; dsimp only
      apply ite_none_left_eq_none
      cases mapLookup (agentLog a) s.mat.streams with
      | none => simp
      | some stAg =>
        rw [hWE]; dsimp only
        cases mapLookup a stAg.agents with
        | none => simp
        | some ast =>
          cases s.mat.scopeState σ with
          | none => simp
          | some sstSrc =>
            dsimp only
            apply ite_none_left_eq_none
            cases evalChain s.cfg s.mat (.agent a) wev.watchChain σ with
            | none => simp
            | some ecTr =>
              rcases ecTr with ⟨pWatch, _, _⟩
              rw [hCR]

/-! ### Reachability Witness Helpers & `Reach_MultiHopDelegationAndSelectiveRevoke` (`H11`) -/

theorem option_bind_eq_some {α β : Type} {x : Option α} {f : α → Option β} {y : β}
    (h : (x >>= f) = some y) : ∃ a, x = some a ∧ f a = some y := by
  cases x with
  | none => cases h
  | some a => exact ⟨a, rfl, h⟩

theorem applyBootSteps_to_Steps {s0 s1 : State} {ops : List (PrincipalId × PrivKey × CoreOp)}
    (h : Falsify.applyBootSteps s0 ops = some s1) :
    ∃ trace : List Label, Steps s0 trace s1 := by
  unfold Falsify.applyBootSteps at h
  suffices ∀ (xs : List (PrincipalId × PrivKey × CoreOp)) (sCur : State),
      xs.foldl (fun s? (p, sk, op) =>
        match s? with
        | none => none
        | some st => step st (Falsify.mkBootLbl st p sk op)) (some sCur) = some s1 →
      ∃ trace : List Label, Steps sCur trace s1 by
    exact this ops s0 h
  intro xs
  induction xs with
  | nil =>
    intro sCur hEq
    injection hEq with hS; subst hS
    exact ⟨[], Steps.nil sCur⟩
  | cons hd tl ih =>
    rcases hd with ⟨p, sk, op⟩
    intro sCur hFold
    simp only [List.foldl_cons] at hFold
    cases hStep : step sCur (Falsify.mkBootLbl sCur p sk op) with
    | none =>
      rw [hStep] at hFold
      have hNoneFold : ∀ (ys : List (PrincipalId × PrivKey × CoreOp)),
          ys.foldl (fun s? (p, sk, op) =>
            match s? with
            | none => none
            | some st => step st (Falsify.mkBootLbl st p sk op)) none = none := by
        intro ys; induction ys <;> simp_all
      rw [hNoneFold tl] at hFold; cases hFold
    | some sNext =>
      rw [hStep] at hFold
      obtain ⟨trRest, hRest⟩ := ih sNext hFold
      exact ⟨Falsify.mkBootLbl sCur p sk op :: trRest, Steps.cons hStep hRest⟩

private theorem baseConfig_valid : Falsify.baseConfig.valid = true := by decide

/-- `M30` (`Reach_MultiHopDelegationAndSelectiveRevoke`):
    Non-vacuous `Steps` reachability witness deduced from `Falsify.H11_verified`, verifying:
    - 3-hop multi-scope delegation (`pU2 -> ag1 -> ag2 -> ag3` under `[d1, d2, d3]`, `d1 : MaxTriggers 4`),
    - Stale-nonce replay refusal and wrong-key forged signature refusal (`= none`),
    - Branch A: `d1` hits `triggersUsed = 4 == MaxTriggers 4` blocking both `ag3` and `ag2`, while
      direct delegator `ag1`'s defensive `lblAgentRevoke` on `d2` STILL succeeds and invalidates `[d1, d2, d3]`,
    - Branch B: from `triggersUsed = 3 < 4`, `ag1` defensively revokes `d2` on `sExp2`, immediately blocking
      `ag3` mid-flight while `ag1`'s own `[d1]` execution succeeds (`3 -> 4`). -/
/- @tracks M30 -> [C2, C3, P6, P8, P15, P28, P29] -/
theorem Reach_MultiHopDelegationAndSelectiveRevoke :
    ∃ (tr4 : List Label) (s4 sBranchA1 sBranchA2 sBranchB1 sBranchB2 : State),
      let s0 := initState Falsify.baseConfig
      let sPriv2 : ScopeId := ⟨201⟩
      let sExp2 : ScopeId := ⟨202⟩
      let ag1 : AgentId := ⟨21⟩
      let skAg1 := Falsify.skOf 821
      let ag2 : AgentId := ⟨22⟩
      let skAg2 := Falsify.skOf 822
      let ag3 : AgentId := ⟨23⟩
      let skAg3 := Falsify.skOf 823
      let d1 : DelegationId := ⟨101⟩
      let d2 : DelegationId := ⟨102⟩
      let d3 : DelegationId := ⟨103⟩
      Steps s0 tr4 s4 ∧
      Reachable Falsify.baseConfig s4 ∧
      -- `triggersUsed` after 3-hop setup + op #1 (`d1: 3, d2: 2, d3: 1`)
      (s4.mat.findLinkCore d1).map (·.triggersUsed) = some 3 ∧
      (s4.mat.findLinkCore d2).map (·.triggersUsed) = some 2 ∧
      (s4.mat.findLinkCore d3).map (·.triggersUsed) = some 1 ∧
      -- Forged key signature refused (`= none`)
      step s4 (.lblDelegated ag3 [d1, d2, d3]
        (.agentKeySig ⟨skAg3.id⟩ ⟨Falsify.skRogueBoot, .msgAgentOp ag3 1 [d1, d2, d3] (.opWriteData sExp2 ⟨1⟩ (.valNat 11))⟩)
        (.opWriteData sExp2 ⟨1⟩ (.valNat 11))) = none ∧
      -- Branch A: exhaustion at `4 == 4` + defensive `lblAgentRevoke` exemption
      step s4 (Falsify.mkDelegatedLbl s4 ag3 skAg3 [d1, d2, d3] (.opWriteData sExp2 ⟨2⟩ (.valNat 20))) = some sBranchA1 ∧
      step sBranchA1 (Falsify.mkDelegatedLbl sBranchA1 ag3 skAg3 [d1, d2, d3] (.opWriteData sExp2 ⟨3⟩ (.valNat 30))) = none ∧
      step sBranchA1 (Falsify.mkDelegatedLbl sBranchA1 ag2 skAg2 [d1, d2] (.opWriteData sExp2 ⟨3⟩ (.valNat 30))) = none ∧
      step sBranchA1 (Falsify.mkAgentRevokeLbl sBranchA1 ag1 skAg1 (some sPriv2) d2) = some sBranchA2 ∧
      Reachable Falsify.baseConfig sBranchA2 ∧
      evalChain sBranchA2.cfg sBranchA2.mat (.agent ag3) [d1, d2, d3] sPriv2 = none ∧
      -- Branch B: mid-flight selective revoke of `d2` blocks `ag3` while `ag1` (`[d1]`) advances `3 -> 4`
      step s4 (Falsify.mkAgentRevokeLbl s4 ag1 skAg1 (some sExp2) d2) = some sBranchB1 ∧
      step sBranchB1 (Falsify.mkDelegatedLbl sBranchB1 ag3 skAg3 [d1, d2, d3] (.opWriteData sExp2 ⟨4⟩ (.valNat 40))) = none ∧
      step sBranchB1 (Falsify.mkDelegatedLbl sBranchB1 ag1 skAg1 [d1] (.opWriteData sExp2 ⟨5⟩ (.valNat 50))) = some sBranchB2 ∧
      Reachable Falsify.baseConfig sBranchB2 ∧
      (sBranchB2.mat.findLinkCore d1).map (·.triggersUsed) = some 4 := by
  have h11 := Falsify.H11_verified
  unfold Falsify.checkH11 at h11
  have hRes : _ = some true := beq_iff_eq.mp h11
  obtain ⟨s1, hs1, hRest1⟩ := option_bind_eq_some hRes
  obtain ⟨s2, hs2, hRest2⟩ := option_bind_eq_some hRest1
  obtain ⟨s3, hs3, hRest3⟩ := option_bind_eq_some hRest2
  obtain ⟨s4, hs4, hRest4⟩ := option_bind_eq_some hRest3
  obtain ⟨sBA1, hsBA1, hRest5⟩ := option_bind_eq_some hRest4
  obtain ⟨sBA2, hsBA2, hRest6⟩ := option_bind_eq_some hRest5
  obtain ⟨sBB1, hsBB1, hRest7⟩ := option_bind_eq_some hRest6
  obtain ⟨sBB2, hsBB2, hPure⟩ := option_bind_eq_some hRest7
  injection hPure with hFlags
  simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hFlags
  rcases hFlags with ⟨⟨⟨⟨⟨⟨⟨hReplay, hWrongKey⟩, hCounters⟩, hExhOp⟩, hExhAg2⟩, hDefRevOk⟩, hAg3Blk⟩, hD1Four⟩
  obtain ⟨tr1, hSteps1⟩ := applyBootSteps_to_Steps hs1
  have hSteps2 := Steps_append hSteps1 (Steps.cons hs2 (Steps.nil s2))
  have hSteps3 := Steps_append hSteps2 (Steps.cons hs3 (Steps.nil s3))
  have hSteps4 := Steps_append hSteps3 (Steps.cons hs4 (Steps.nil s4))
  have hStepsBA2 := Steps_append hSteps4 (Steps.cons hsBA1 (Steps.cons hsBA2 (Steps.nil sBA2)))
  have hStepsBB2 := Steps_append hSteps4 (Steps.cons hsBB1 (Steps.cons hsBB2 (Steps.nil sBB2)))
  have hC123 :
      (s4.mat.findLinkCore ⟨101⟩).map (·.triggersUsed) = some 3 ∧
      (s4.mat.findLinkCore ⟨102⟩).map (·.triggersUsed) = some 2 ∧
      (s4.mat.findLinkCore ⟨103⟩).map (·.triggersUsed) = some 1 := by
    cases hL1 : s4.mat.findLinkCore ⟨101⟩ <;>
    cases hL2 : s4.mat.findLinkCore ⟨102⟩ <;>
    cases hL3 : s4.mat.findLinkCore ⟨103⟩ <;>
    simp only [hL1, hL2, hL3] at hCounters <;> try contradiction
    simp only [Bool.and_eq_true, beq_iff_eq] at hCounters
    simp [hCounters.1.1, hCounters.1.2, hCounters.2]
  have hC1Four : (sBB2.mat.findLinkCore ⟨101⟩).map (·.triggersUsed) = some 4 := by
    cases hL1 : sBB2.mat.findLinkCore ⟨101⟩ with
    | none => simp [hL1] at hD1Four
    | some c1 =>
      simp only [hL1, beq_iff_eq] at hD1Four
      simp [hD1Four]
  exact ⟨_, s4, sBA1, sBA2, sBB1, sBB2,
    hSteps4, ⟨baseConfig_valid, _, hSteps4⟩,
    hC123.1, hC123.2.1, hC123.2.2,
    hWrongKey,
    hsBA1, hExhOp, hExhAg2, hsBA2, ⟨baseConfig_valid, _, hStepsBA2⟩, hDefRevOk,
    hsBB1, hAg3Blk, hsBB2, ⟨baseConfig_valid, _, hStepsBB2⟩, hC1Four⟩

/-! ## 4. `M31` Theorems — Cycle-Safe K-Deep Resolution, Export-Epoch Pin/Channel Invariance,
    & Scope-Separated Un-Override -/

/-! ### Cycle-Bounded Fuel Stabilization, Active Dependency Paths, & Ancestor Isolation Helpers -/

theorem nodeState_some_mem_activeNodes (M : MatState) {v : NodeId} {nst : NodeLocalState}
    (h : M.nodeState v = some nst) : v ∈ M.activeNodes := by
  unfold MatState.nodeState at h
  suffices ∀ ms, MatState.nodeState.go v ms = some nst →
      ∃ ℓ st, (ℓ, st) ∈ ms ∧ (v, nst) ∈ st.nodes by
    obtain ⟨ℓ, st, hMemS, hMemN⟩ := this M.streams h
    unfold MatState.activeNodes MatState.allNodes
    rw [mem_dedup, List.mem_map]
    refine ⟨(v, nst), ?_, rfl⟩
    rw [List.mem_flatMap]
    exact ⟨(ℓ, st), hMemS, hMemN⟩
  intro ms
  induction ms with
  | nil => intro h0; simp [MatState.nodeState.go] at h0
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    intro h0
    unfold MatState.nodeState.go at h0
    cases hLook : mapLookup v st.nodes with
    | none =>
      rw [hLook] at h0
      obtain ⟨ℓ', st', hm1, hm2⟩ := ih h0
      exact ⟨ℓ', st', List.Mem.tail _ hm1, hm2⟩
    | some nst0 =>
      rw [hLook] at h0
      dsimp only at h0
      split at h0
      · injection h0 with hEq; subst hEq
        exact ⟨ℓ, st, List.Mem.head tl, mapLookup_some_mem hLook⟩
      · obtain ⟨ℓ', st', hm1, hm2⟩ := ih h0
        exact ⟨ℓ', st', List.Mem.tail _ hm1, hm2⟩

theorem noDupList_dedup {α : Type} [DecidableEq α] (xs : List α) :
    noDupList (dedup xs) = true := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    unfold dedup
    split
    · exact ih
    · rename_i hNotIn
      unfold noDupList
      rw [Bool.and_eq_true]
      refine ⟨?_, ih⟩
      rw [Bool.not_eq_true', decide_eq_false_iff_not]
      intro hInDedup
      exact hNotIn ((mem_dedup x rest).mp hInDedup)

theorem filter_not_mem_cons_le {α : Type} [DecidableEq α] (ys : List α) (x : α) (anc : List α) :
    (ys.filter (fun u => !decide (u ∈ (x :: anc)))).length ≤
      (ys.filter (fun u => !decide (u ∈ anc))).length := by
  induction ys with
  | nil => simp
  | cons y rest ih =>
    rw [List.filter_cons, List.filter_cons]
    by_cases hyx : y = x
    · have h1 : (!decide (y ∈ (x :: anc))) = false := by simp [hyx]
      rw [h1]
      cases hB : (!decide (y ∈ anc))
      · simp only [Bool.false_eq_true, ↓reduceIte]; exact ih
      · simp only [Bool.false_eq_true, ↓reduceIte, List.length_cons]; omega
    · have h1 : (!decide (y ∈ (x :: anc))) = (!decide (y ∈ anc)) := by simp [hyx]
      rw [h1]
      cases hB : (!decide (y ∈ anc))
      · simp only [Bool.false_eq_true, ↓reduceIte]; exact ih
      · simp only [↓reduceIte, List.length_cons]; omega

theorem filter_not_mem_cons_lt {α : Type} [DecidableEq α] {univ : List α}
    (hND : noDupList univ = true) {x : α} (hx : x ∈ univ) {anc : List α} (hNotAnc : x ∉ anc) :
    (univ.filter (fun u => !decide (u ∈ (x :: anc)))).length <
      (univ.filter (fun u => !decide (u ∈ anc))).length := by
  induction univ with
  | nil => cases hx
  | cons y ys ih =>
    simp only [noDupList, Bool.and_eq_true, Bool.not_eq_true', decide_eq_false_iff_not] at hND
    rw [List.filter_cons, List.filter_cons]
    by_cases hxy : x = y
    · subst hxy
      have h1 : (!decide (x ∈ (x :: anc))) = false := by simp
      have h2 : (!decide (x ∈ anc)) = true := by simp [hNotAnc]
      rw [h1, h2]
      simp only [Bool.false_eq_true, ↓reduceIte, List.length_cons]
      have hLe := filter_not_mem_cons_le ys x anc
      omega
    · have hxYs : x ∈ ys := by
        cases List.mem_cons.mp hx with
        | inl hEq => exfalso; exact hxy hEq
        | inr hTl => exact hTl
      have hLt := ih hND.2 hxYs
      have hyx : y ≠ x := Ne.symm hxy
      have h1 : (!decide (y ∈ (x :: anc))) = (!decide (y ∈ anc)) := by simp [hyx]
      rw [h1]
      cases hB : (!decide (y ∈ anc))
      · simp only [Bool.false_eq_true, ↓reduceIte]; exact hLt
      · simp only [↓reduceIte, List.length_cons]; omega

def finishResExpKey (ov : List (SymbolKey × (OverlayCell × Nat)))
    (anc : List (SymbolKey × (Digest × Nat))) (k : SymbolKey) (eMin : Nat)
    (visited : List (NodeId × Nat))
    (r : Option Digest × List CycleDiag × List (NodeId × Nat)) :
    Option Digest × List CycleDiag × List (NodeId × Nat) :=
  let localCellDecided : Option (Option Digest) :=
    match mapLookup k ov with
    | some (.localValue d, ew) => if decide (ew ≥ eMin) then some (some d) else none
    | some (.suppress, ew) => if decide (ew ≥ eMin) then some none else none
    | _ => none
  match localCellDecided with
  | some res? => (res?, [], visited)
  | none =>
    match r.1 with
    | some dFound => (some dFound, r.2.1, r.2.2)
    | none =>
      match mapLookup k anc with
      | some (dAnc, ewa) =>
        if decide (ewa ≥ eMin) then (some dAnc, r.2.1, r.2.2)
        else (none, r.2.1, r.2.2)
      | none => (none, r.2.1, r.2.2)

def unvisitedActiveCount (M : MatState) (ancestors : List NodeId) : Nat :=
  (M.activeNodes.filter (fun u => !decide (u ∈ ancestors))).length

theorem resExpKey_fuel_stabilizes_aux (cfg : Config) (M : MatState) (caller : ActorId)
    (chain? : Option (List DelegationId)) (k : SymbolKey) :
    ∀ (bound : Nat) (fuel1 fuel2 : Nat) (v : NodeId) (t : Nat)
      (ancestors : List NodeId) (visited : List (NodeId × Nat)),
      unvisitedActiveCount M ancestors ≤ bound →
      fuel1 ≥ bound + 1 →
      fuel2 ≥ bound + 1 →
      resExpKey cfg M caller chain? k fuel1 v t ancestors visited =
        resExpKey cfg M caller chain? k fuel2 v t ancestors visited := by
  intro bound
  induction bound with
  | zero =>
    intro fuel1 fuel2 v t ancestors visited hUnvis hF1 hF2
    cases fuel1 with
    | zero => omega
    | succ f1 =>
      cases fuel2 with
      | zero => omega
      | succ f2 =>
        unfold resExpKey
        cases M.nodeState v with
        | none => rfl
        | some nst =>
          dsimp only
          cases M.scopeState nst.expScope with
          | none => rfl
          | some sst =>
            dsimp only
            split
            · rfl
            · cases checkScopeRead cfg M caller chain? nst.expScope with
              | none => rfl
              | some eMin =>
                cases callerRootPrincipal cfg M caller chain? nst.expScope with
                | none => rfl
                | some pRoot =>
                  cases mapLookup t sst.expSnaps with
                  | none => rfl
                  | some snap =>
                    dsimp only
                    have hFoldEq : ∀ (deps : List (NodeId × DepEdgeMode))
                            (acc : Option Digest × List CycleDiag × List (NodeId × Nat)),
                            deps.foldl (fun (found?, diagsAcc, visAcc) (vUp, mode) =>
                              match found? with
                              | some dDone => (some dDone, diagsAcc, visAcc)
                              | none =>
                                match mode with
                                | .pinKeyDigest k0 d0 =>
                                  if k == k0 then
                                    match mapLookup d0 snap.scopeArtifacts with
                                    | some (_, ewArt) =>
                                      if decide (ewArt ≥ eMin) then (some d0, diagsAcc, visAcc)
                                      else (none, diagsAcc, visAcc)
                                    | none => (none, diagsAcc, visAcc)
                                  else (none, diagsAcc, visAcc)
                                | .track ch =>
                                  if vUp ∈ ancestors then (none, diagsAcc ++ [.backEdge v vUp], visAcc)
                                  else
                                    match M.nodeState vUp with
                                    | none => (none, diagsAcc, visAcc)
                                    | some nstUp =>
                                      match M.scopeState nstUp.expScope with
                                      | none => (none, diagsAcc, visAcc)
                                      | some sstUp =>
                                        match mapLookup ch sstUp.chanCursor with
                                        | none => (none, diagsAcc, visAcc)
                                        | some tUp =>
                                          if (vUp, tUp) ∈ visAcc then (none, diagsAcc, visAcc)
                                          else
                                            let (resUp, dUp, visNext) :=
                                              resExpKey cfg M caller chain? k f1 vUp tUp
                                                (vUp :: ancestors) ((vUp, tUp) :: visAcc)
                                            (resUp, diagsAcc ++ dUp, visNext)
                                | .pinSnap t0 =>
                                  if vUp ∈ ancestors then (none, diagsAcc ++ [.backEdge v vUp], visAcc)
                                  else
                                    match M.nodeState vUp with
                                    | none => (none, diagsAcc, visAcc)
                                    | some nstUp =>
                                      match M.scopeState nstUp.expScope with
                                      | none => (none, diagsAcc, visAcc)
                                      | some sstUp =>
                                        if decide (t0 ≤ sstUp.scopeEpoch) then
                                          if (vUp, t0) ∈ visAcc then (none, diagsAcc, visAcc)
                                          else
                                            let (resUp, dUp, visNext) :=
                                              resExpKey cfg M caller chain? k f1 vUp t0
                                                (vUp :: ancestors) ((vUp, t0) :: visAcc)
                                            (resUp, diagsAcc ++ dUp, visNext)
                                        else (none, diagsAcc, visAcc)) acc =
                            deps.foldl (fun (found?, diagsAcc, visAcc) (vUp, mode) =>
                              match found? with
                              | some dDone => (some dDone, diagsAcc, visAcc)
                              | none =>
                                match mode with
                                | .pinKeyDigest k0 d0 =>
                                  if k == k0 then
                                    match mapLookup d0 snap.scopeArtifacts with
                                    | some (_, ewArt) =>
                                      if decide (ewArt ≥ eMin) then (some d0, diagsAcc, visAcc)
                                      else (none, diagsAcc, visAcc)
                                    | none => (none, diagsAcc, visAcc)
                                  else (none, diagsAcc, visAcc)
                                | .track ch =>
                                  if vUp ∈ ancestors then (none, diagsAcc ++ [.backEdge v vUp], visAcc)
                                  else
                                    match M.nodeState vUp with
                                    | none => (none, diagsAcc, visAcc)
                                    | some nstUp =>
                                      match M.scopeState nstUp.expScope with
                                      | none => (none, diagsAcc, visAcc)
                                      | some sstUp =>
                                        match mapLookup ch sstUp.chanCursor with
                                        | none => (none, diagsAcc, visAcc)
                                        | some tUp =>
                                          if (vUp, tUp) ∈ visAcc then (none, diagsAcc, visAcc)
                                          else
                                            let (resUp, dUp, visNext) :=
                                              resExpKey cfg M caller chain? k f2 vUp tUp
                                                (vUp :: ancestors) ((vUp, tUp) :: visAcc)
                                            (resUp, diagsAcc ++ dUp, visNext)
                                | .pinSnap t0 =>
                                  if vUp ∈ ancestors then (none, diagsAcc ++ [.backEdge v vUp], visAcc)
                                  else
                                    match M.nodeState vUp with
                                    | none => (none, diagsAcc, visAcc)
                                    | some nstUp =>
                                      match M.scopeState nstUp.expScope with
                                      | none => (none, diagsAcc, visAcc)
                                      | some sstUp =>
                                        if decide (t0 ≤ sstUp.scopeEpoch) then
                                          if (vUp, t0) ∈ visAcc then (none, diagsAcc, visAcc)
                                          else
                                            let (resUp, dUp, visNext) :=
                                              resExpKey cfg M caller chain? k f2 vUp t0
                                                (vUp :: ancestors) ((vUp, t0) :: visAcc)
                                            (resUp, diagsAcc ++ dUp, visNext)
                                        else (none, diagsAcc, visAcc)) acc := by
                          intro deps
                          induction deps with
                          | nil => intro acc; rfl
                          | cons hd tl ihD =>
                            rcases hd with ⟨vUp, mode⟩
                            intro acc
                            rcases acc with ⟨found?, diagsAcc, visAcc⟩
                            simp only [List.foldl_cons]
                            cases found? with
                            | some _ => exact ihD _
                            | none =>
                              cases mode with
                              | pinKeyDigest k0 d0 => exact ihD _
                              | track ch =>
                                dsimp only
                                by_cases hAnc : vUp ∈ ancestors
                                · simp only [hAnc, ↓reduceIte]; exact ihD _
                                · simp only [hAnc, ↓reduceIte]
                                  cases hNUp : M.nodeState vUp with
                                  | none => exact ihD _
                                  | some nstUp =>
                                    exfalso
                                    have hAct := nodeState_some_mem_activeNodes M hNUp
                                    have hND : noDupList M.activeNodes = true :=
                                      noDupList_dedup (M.allNodes.map Prod.fst)
                                    have hLt := filter_not_mem_cons_lt hND hAct hAnc
                                    unfold unvisitedActiveCount at hUnvis
                                    omega
                              | pinSnap t0 =>
                                dsimp only
                                by_cases hAnc : vUp ∈ ancestors
                                · simp only [hAnc, ↓reduceIte]; exact ihD _
                                · simp only [hAnc, ↓reduceIte]
                                  cases hNUp : M.nodeState vUp with
                                  | none => exact ihD _
                                  | some nstUp =>
                                    exfalso
                                    have hAct := nodeState_some_mem_activeNodes M hNUp
                                    have hND : noDupList M.activeNodes = true :=
                                      noDupList_dedup (M.allNodes.map Prod.fst)
                                    have hLt := filter_not_mem_cons_lt hND hAct hAnc
                                    unfold unvisitedActiveCount at hUnvis
                                    omega
                    exact congrArg (finishResExpKey snap.ov snap.anchoredClosure k eMin visited)
                      (hFoldEq snap.deps (none, [], visited))
  | succ bound' ihB =>
    intro fuel1 fuel2 v t ancestors visited hUnvis hF1 hF2
    cases fuel1 with
    | zero => omega
    | succ f1 =>
      cases fuel2 with
      | zero => omega
      | succ f2 =>
        unfold resExpKey
        cases M.nodeState v with
        | none => rfl
        | some nst =>
          dsimp only
          cases M.scopeState nst.expScope with
          | none => rfl
          | some sst =>
            dsimp only
            split
            · rfl
            · cases checkScopeRead cfg M caller chain? nst.expScope with
              | none => rfl
              | some eMin =>
                cases callerRootPrincipal cfg M caller chain? nst.expScope with
                | none => rfl
                | some pRoot =>
                  cases mapLookup t sst.expSnaps with
                  | none => rfl
                  | some snap =>
                    dsimp only
                    have hFoldEq : ∀ (deps : List (NodeId × DepEdgeMode))
                            (acc : Option Digest × List CycleDiag × List (NodeId × Nat)),
                            deps.foldl (fun (found?, diagsAcc, visAcc) (vUp, mode) =>
                              match found? with
                              | some dDone => (some dDone, diagsAcc, visAcc)
                              | none =>
                                match mode with
                                | .pinKeyDigest k0 d0 =>
                                  if k == k0 then
                                    match mapLookup d0 snap.scopeArtifacts with
                                    | some (_, ewArt) =>
                                      if decide (ewArt ≥ eMin) then (some d0, diagsAcc, visAcc)
                                      else (none, diagsAcc, visAcc)
                                    | none => (none, diagsAcc, visAcc)
                                  else (none, diagsAcc, visAcc)
                                | .track ch =>
                                  if vUp ∈ ancestors then (none, diagsAcc ++ [.backEdge v vUp], visAcc)
                                  else
                                    match M.nodeState vUp with
                                    | none => (none, diagsAcc, visAcc)
                                    | some nstUp =>
                                      match M.scopeState nstUp.expScope with
                                      | none => (none, diagsAcc, visAcc)
                                      | some sstUp =>
                                        match mapLookup ch sstUp.chanCursor with
                                        | none => (none, diagsAcc, visAcc)
                                        | some tUp =>
                                          if (vUp, tUp) ∈ visAcc then (none, diagsAcc, visAcc)
                                          else
                                            let (resUp, dUp, visNext) :=
                                              resExpKey cfg M caller chain? k f1 vUp tUp
                                                (vUp :: ancestors) ((vUp, tUp) :: visAcc)
                                            (resUp, diagsAcc ++ dUp, visNext)
                                | .pinSnap t0 =>
                                  if vUp ∈ ancestors then (none, diagsAcc ++ [.backEdge v vUp], visAcc)
                                  else
                                    match M.nodeState vUp with
                                    | none => (none, diagsAcc, visAcc)
                                    | some nstUp =>
                                      match M.scopeState nstUp.expScope with
                                      | none => (none, diagsAcc, visAcc)
                                      | some sstUp =>
                                        if decide (t0 ≤ sstUp.scopeEpoch) then
                                          if (vUp, t0) ∈ visAcc then (none, diagsAcc, visAcc)
                                          else
                                            let (resUp, dUp, visNext) :=
                                              resExpKey cfg M caller chain? k f1 vUp t0
                                                (vUp :: ancestors) ((vUp, t0) :: visAcc)
                                            (resUp, diagsAcc ++ dUp, visNext)
                                        else (none, diagsAcc, visAcc)) acc =
                            deps.foldl (fun (found?, diagsAcc, visAcc) (vUp, mode) =>
                              match found? with
                              | some dDone => (some dDone, diagsAcc, visAcc)
                              | none =>
                                match mode with
                                | .pinKeyDigest k0 d0 =>
                                  if k == k0 then
                                    match mapLookup d0 snap.scopeArtifacts with
                                    | some (_, ewArt) =>
                                      if decide (ewArt ≥ eMin) then (some d0, diagsAcc, visAcc)
                                      else (none, diagsAcc, visAcc)
                                    | none => (none, diagsAcc, visAcc)
                                  else (none, diagsAcc, visAcc)
                                | .track ch =>
                                  if vUp ∈ ancestors then (none, diagsAcc ++ [.backEdge v vUp], visAcc)
                                  else
                                    match M.nodeState vUp with
                                    | none => (none, diagsAcc, visAcc)
                                    | some nstUp =>
                                      match M.scopeState nstUp.expScope with
                                      | none => (none, diagsAcc, visAcc)
                                      | some sstUp =>
                                        match mapLookup ch sstUp.chanCursor with
                                        | none => (none, diagsAcc, visAcc)
                                        | some tUp =>
                                          if (vUp, tUp) ∈ visAcc then (none, diagsAcc, visAcc)
                                          else
                                            let (resUp, dUp, visNext) :=
                                              resExpKey cfg M caller chain? k f2 vUp tUp
                                                (vUp :: ancestors) ((vUp, tUp) :: visAcc)
                                            (resUp, diagsAcc ++ dUp, visNext)
                                | .pinSnap t0 =>
                                  if vUp ∈ ancestors then (none, diagsAcc ++ [.backEdge v vUp], visAcc)
                                  else
                                    match M.nodeState vUp with
                                    | none => (none, diagsAcc, visAcc)
                                    | some nstUp =>
                                      match M.scopeState nstUp.expScope with
                                      | none => (none, diagsAcc, visAcc)
                                      | some sstUp =>
                                        if decide (t0 ≤ sstUp.scopeEpoch) then
                                          if (vUp, t0) ∈ visAcc then (none, diagsAcc, visAcc)
                                          else
                                            let (resUp, dUp, visNext) :=
                                              resExpKey cfg M caller chain? k f2 vUp t0
                                                (vUp :: ancestors) ((vUp, t0) :: visAcc)
                                            (resUp, diagsAcc ++ dUp, visNext)
                                        else (none, diagsAcc, visAcc)) acc := by
                          intro deps
                          induction deps with
                          | nil => intro acc; rfl
                          | cons hd tl ihD =>
                            rcases hd with ⟨vUp, mode⟩
                            intro acc
                            rcases acc with ⟨found?, diagsAcc, visAcc⟩
                            simp only [List.foldl_cons]
                            cases found? with
                            | some _ => exact ihD _
                            | none =>
                              cases mode with
                              | pinKeyDigest k0 d0 => exact ihD _
                              | track ch =>
                                dsimp only
                                by_cases hAnc : vUp ∈ ancestors
                                · simp only [hAnc, ↓reduceIte]; exact ihD _
                                · simp only [hAnc, ↓reduceIte]
                                  cases hNUp : M.nodeState vUp with
                                  | none => exact ihD _
                                  | some nstUp =>
                                    dsimp only
                                    have hAct := nodeState_some_mem_activeNodes M hNUp
                                    have hND : noDupList M.activeNodes = true :=
                                      noDupList_dedup (M.allNodes.map Prod.fst)
                                    have hLt := filter_not_mem_cons_lt hND hAct hAnc
                                    have hSubB : unvisitedActiveCount M (vUp :: ancestors) ≤ bound' := by
                                      unfold unvisitedActiveCount at hUnvis ⊢; omega
                                    cases M.scopeState nstUp.expScope with
                                    | none => exact ihD _
                                    | some sstUp =>
                                      dsimp only
                                      cases mapLookup ch sstUp.chanCursor with
                                      | none => exact ihD _
                                      | some tUp =>
                                        dsimp only
                                        split
                                        · exact ihD _
                                        · rw [ihB f1 f2 vUp tUp (vUp :: ancestors) ((vUp, tUp) :: visAcc)
                                                hSubB (by omega) (by omega)]
                                          exact ihD _
                              | pinSnap t0 =>
                                dsimp only
                                by_cases hAnc : vUp ∈ ancestors
                                · simp only [hAnc, ↓reduceIte]; exact ihD _
                                · simp only [hAnc, ↓reduceIte]
                                  cases hNUp : M.nodeState vUp with
                                  | none => exact ihD _
                                  | some nstUp =>
                                    dsimp only
                                    have hAct := nodeState_some_mem_activeNodes M hNUp
                                    have hND : noDupList M.activeNodes = true :=
                                      noDupList_dedup (M.allNodes.map Prod.fst)
                                    have hLt := filter_not_mem_cons_lt hND hAct hAnc
                                    have hSubB : unvisitedActiveCount M (vUp :: ancestors) ≤ bound' := by
                                      unfold unvisitedActiveCount at hUnvis ⊢; omega
                                    cases M.scopeState nstUp.expScope with
                                    | none => exact ihD _
                                    | some sstUp =>
                                      dsimp only
                                      split
                                      · split
                                        · exact ihD _
                                        · rw [ihB f1 f2 vUp t0 (vUp :: ancestors) ((vUp, t0) :: visAcc)
                                                hSubB (by omega) (by omega)]
                                          exact ihD _
                                      · exact ihD _
                    exact congrArg (finishResExpKey snap.ov snap.anchoredClosure k eMin visited)
                      (hFoldEq snap.deps (none, [], visited))

theorem resExpKey_fuel_stabilizes (cfg : Config) (M : MatState) (caller : ActorId)
    (chain? : Option (List DelegationId)) (k : SymbolKey)
    (v : NodeId) (t : Nat) (ancestors : List NodeId) (visited : List (NodeId × Nat))
    {fuel1 fuel2 : Nat}
    (hF1 : fuel1 ≥ M.activeNodes.length + 1)
    (hF2 : fuel2 ≥ M.activeNodes.length + 1) :
    resExpKey cfg M caller chain? k fuel1 v t ancestors visited =
      resExpKey cfg M caller chain? k fuel2 v t ancestors visited := by
  have hUnvis : unvisitedActiveCount M ancestors ≤ M.activeNodes.length :=
    List.length_filter_le _ M.activeNodes
  exact resExpKey_fuel_stabilizes_aux cfg M caller chain? k M.activeNodes.length
    fuel1 fuel2 v t ancestors visited hUnvis hF1 hF2

/-- Cycle-capable upstream dependency binding modes (`.track` and `.pinSnap`; `.pinKeyDigest` resolves locally). -/
def isCycleCapableEdgeMode : DepEdgeMode → Bool
  | .track _ => true
  | .pinSnap _ => true
  | .pinKeyDigest _ _ => false

/-- Readable active export dependency edge `u → w` at some valid snapshot `t ≤ sst.scopeEpoch` (`AclGrant` readers included!). -/
def ActiveExpEdge (cfg : Config) (M : MatState) (caller : ActorId)
    (chain? : Option (List DelegationId)) (u w : NodeId) : Prop :=
  ∃ nst sst t snap eMin pRoot mode,
    M.nodeState u = some nst ∧
    M.scopeState nst.expScope = some sst ∧
    t ≤ sst.scopeEpoch ∧
    checkScopeRead cfg M caller chain? nst.expScope = some eMin ∧
    callerRootPrincipal cfg M caller chain? nst.expScope = some pRoot ∧
    mapLookup t sst.expSnaps = some snap ∧
    (w, mode) ∈ snap.deps ∧
    isCycleCapableEdgeMode mode = true

/-- Reflexive-transitive readable active export dependency path `x →* y`. -/
inductive ActiveExpPath (cfg : Config) (M : MatState) (caller : ActorId)
    (chain? : Option (List DelegationId)) : NodeId → NodeId → Prop where
  | refl (v : NodeId) : ActiveExpPath cfg M caller chain? v v
  | step {x y z : NodeId} :
      ActiveExpPath cfg M caller chain? x y →
      ActiveExpEdge cfg M caller chain? y z →
      ActiveExpPath cfg M caller chain? x z

theorem ActiveExpPath.trans {cfg : Config} {M : MatState} {caller : ActorId}
    {chain? : Option (List DelegationId)} {x y z : NodeId}
    (h1 : ActiveExpPath cfg M caller chain? x y)
    (h2 : ActiveExpPath cfg M caller chain? y z) :
    ActiveExpPath cfg M caller chain? x z := by
  induction h2 with
  | refl => exact h1
  | step _ hEdge ih => exact ActiveExpPath.step ih hEdge

theorem resExpKey_backEdge_sound (cfg : Config) (M : MatState) (caller : ActorId)
    (chain? : Option (List DelegationId)) (k : SymbolKey) :
    ∀ (fuel : Nat) (v : NodeId) (t : Nat)
      (ancestors : List NodeId) (visited : List (NodeId × Nat)),
      ∀ u w, CycleDiag.backEdge u w ∈ (resExpKey cfg M caller chain? k fuel v t ancestors visited).2.1 →
        ActiveExpPath cfg M caller chain? v u ∧
        ActiveExpEdge cfg M caller chain? u w ∧
        (w ∈ ancestors ∨ (ActiveExpPath cfg M caller chain? v w ∧ ActiveExpPath cfg M caller chain? w u)) := by
  intro fuel
  induction fuel with
  | zero =>
    intro v t ancestors visited u w hMem
    simp [resExpKey] at hMem
  | succ fuel' ih =>
    intro v t ancestors visited u w hMem
    cases hNV : M.nodeState v with
    | none => simp [resExpKey, hNV] at hMem
    | some nst =>
      cases hSV : M.scopeState nst.expScope with
      | none => simp [resExpKey, hNV, hSV] at hMem
      | some sst =>
        by_cases hGt : decide (t > sst.scopeEpoch) = true
        · simp [resExpKey, hNV, hSV, hGt] at hMem
        · have hGtF : decide (t > sst.scopeEpoch) = false := Bool.eq_false_iff.mpr hGt
          have hLeEp : t ≤ sst.scopeEpoch := by
            have hNotGt := of_decide_eq_false hGtF; omega
          cases hCR : checkScopeRead cfg M caller chain? nst.expScope with
          | none => simp [resExpKey, hNV, hSV, hGtF, hCR] at hMem
          | some eMin =>
            cases hPR : callerRootPrincipal cfg M caller chain? nst.expScope with
            | none => simp [resExpKey, hNV, hSV, hGtF, hCR, hPR] at hMem
            | some pRoot =>
              cases hSn : mapLookup t sst.expSnaps with
              | none => simp [resExpKey, hNV, hSV, hGtF, hCR, hPR, hSn] at hMem
              | some snap =>
                  let stepDep : (Option Digest × List CycleDiag × List (NodeId × Nat)) →
                      (NodeId × DepEdgeMode) → (Option Digest × List CycleDiag × List (NodeId × Nat)) :=
                    fun acc edge =>
                      let (found?, diagsAcc, visAcc) := acc
                      let (vUp, mode) := edge
                      match found? with
                      | some dDone => (some dDone, diagsAcc, visAcc)
                      | none =>
                        match mode with
                        | .pinKeyDigest k0 d0 =>
                          if k == k0 then
                            match mapLookup d0 snap.scopeArtifacts with
                            | some (_, ewArt) =>
                              if decide (ewArt ≥ eMin) then (some d0, diagsAcc, visAcc)
                              else (none, diagsAcc, visAcc)
                            | none => (none, diagsAcc, visAcc)
                          else (none, diagsAcc, visAcc)
                        | .track ch =>
                          if vUp ∈ ancestors then (none, diagsAcc ++ [CycleDiag.backEdge v vUp], visAcc)
                          else
                            match M.nodeState vUp with
                            | none => (none, diagsAcc, visAcc)
                            | some nstUp =>
                              match M.scopeState nstUp.expScope with
                              | none => (none, diagsAcc, visAcc)
                              | some sstUp =>
                                match mapLookup ch sstUp.chanCursor with
                                | none => (none, diagsAcc, visAcc)
                                | some tUp =>
                                  if (vUp, tUp) ∈ visAcc then (none, diagsAcc, visAcc)
                                  else
                                    let (resUp, dUp, visNext) :=
                                      resExpKey cfg M caller chain? k fuel' vUp tUp
                                        (vUp :: ancestors) ((vUp, tUp) :: visAcc)
                                    (resUp, diagsAcc ++ dUp, visNext)
                        | .pinSnap t0 =>
                          if vUp ∈ ancestors then (none, diagsAcc ++ [CycleDiag.backEdge v vUp], visAcc)
                          else
                            match M.nodeState vUp with
                            | none => (none, diagsAcc, visAcc)
                            | some nstUp =>
                              match M.scopeState nstUp.expScope with
                              | none => (none, diagsAcc, visAcc)
                              | some sstUp =>
                                if decide (t0 ≤ sstUp.scopeEpoch) then
                                  if (vUp, t0) ∈ visAcc then (none, diagsAcc, visAcc)
                                  else
                                    let (resUp, dUp, visNext) :=
                                      resExpKey cfg M caller chain? k fuel' vUp t0
                                        (vUp :: ancestors) ((vUp, t0) :: visAcc)
                                    (resUp, diagsAcc ++ dUp, visNext)
                                else (none, diagsAcc, visAcc)
                  have hMemFold : CycleDiag.backEdge u w ∈ (snap.deps.foldl stepDep (none, [], visited)).2.1 := by
                    dsimp only [stepDep]
                    unfold resExpKey at hMem
                    simp only [hNV, hSV, hGtF, Bool.false_eq_true, ↓reduceIte, hCR, hPR, hSn] at hMem
                    cases hOv : mapLookup k snap.ov with
                    | none =>
                      simp only [hOv] at hMem
                      split at hMem
                      · exact hMem
                      · split at hMem
                        · split at hMem <;> exact hMem
                        · exact hMem
                    | some pOv =>
                      rcases pOv with ⟨cell, ew⟩
                      cases cell with
                      | inherit =>
                        simp only [hOv] at hMem
                        split at hMem
                        · exact hMem
                        · split at hMem
                          · split at hMem <;> exact hMem
                          · exact hMem
                      | localValue d =>
                        by_cases hG : decide (ew ≥ eMin) = true
                        · simp [hOv, hG] at hMem
                        · have hGF : decide (ew ≥ eMin) = false := Bool.eq_false_iff.mpr hG
                          simp only [hOv, hGF, Bool.false_eq_true, ↓reduceIte] at hMem
                          split at hMem
                          · exact hMem
                          · split at hMem
                            · split at hMem <;> exact hMem
                            · exact hMem
                      | suppress =>
                        by_cases hG : decide (ew ≥ eMin) = true
                        · simp [hOv, hG] at hMem
                        · have hGF : decide (ew ≥ eMin) = false := Bool.eq_false_iff.mpr hG
                          simp only [hOv, hGF, Bool.false_eq_true, ↓reduceIte] at hMem
                          split at hMem
                          · exact hMem
                          · split at hMem
                            · split at hMem <;> exact hMem
                            · exact hMem
                  suffices ∀ (deps : List (NodeId × DepEdgeMode))
                      (acc : Option Digest × List CycleDiag × List (NodeId × Nat)),
                      (∀ p ∈ deps, p ∈ snap.deps) →
                      (∀ u0 w0, CycleDiag.backEdge u0 w0 ∈ acc.2.1 →
                        ActiveExpPath cfg M caller chain? v u0 ∧
                        ActiveExpEdge cfg M caller chain? u0 w0 ∧
                        (w0 ∈ ancestors ∨ (ActiveExpPath cfg M caller chain? v w0 ∧ ActiveExpPath cfg M caller chain? w0 u0))) →
                      ∀ u0 w0, CycleDiag.backEdge u0 w0 ∈ (deps.foldl stepDep acc).2.1 →
                        ActiveExpPath cfg M caller chain? v u0 ∧
                        ActiveExpEdge cfg M caller chain? u0 w0 ∧
                        (w0 ∈ ancestors ∨ (ActiveExpPath cfg M caller chain? v w0 ∧ ActiveExpPath cfg M caller chain? w0 u0)) by
                    exact this snap.deps (none, [], visited) (fun _ hp => hp) (fun _ _ h => by cases h) u w hMemFold
                  intro deps
                  induction deps with
                  | nil => intro acc _ hAcc; exact hAcc
                  | cons hd tl ihD =>
                    rcases hd with ⟨vUp, mode⟩
                    intro acc hSub hAcc
                    rcases acc with ⟨found?, diagsAcc, visAcc⟩
                    rw [List.foldl_cons]
                    have hHeadIn : (vUp, mode) ∈ snap.deps := hSub (vUp, mode) (List.Mem.head tl)
                    have hSubTl : ∀ p ∈ tl, p ∈ snap.deps := fun p hp => hSub p (List.Mem.tail _ hp)
                    cases found? with
                    | some dDone => exact ihD (some dDone, diagsAcc, visAcc) hSubTl hAcc
                    | none =>
                      cases mode with
                      | pinKeyDigest k0 d0 =>
                        dsimp only [stepDep]
                        split
                        · cases mapLookup d0 snap.scopeArtifacts with
                          | none => exact ihD _ hSubTl hAcc
                          | some artP =>
                            rcases artP with ⟨_, ewArt⟩
                            dsimp only; split <;> exact ihD _ hSubTl hAcc
                        · exact ihD _ hSubTl hAcc
                      | track ch =>
                        have hEdgeV : ActiveExpEdge cfg M caller chain? v vUp :=
                          ⟨nst, sst, t, snap, eMin, pRoot, .track ch,
                            hNV, hSV, hLeEp, hCR, hPR, hSn, hHeadIn, rfl⟩
                        have hPathV : ActiveExpPath cfg M caller chain? v vUp :=
                          ActiveExpPath.step (.refl v) hEdgeV
                        dsimp only [stepDep]
                        by_cases hAnc : vUp ∈ ancestors
                        · simp only [hAnc, ↓reduceIte]
                          apply ihD _ hSubTl
                          intro u0 w0 hm
                          cases List.mem_append.mp hm with
                          | inl hOld => exact hAcc u0 w0 hOld
                          | inr hSing =>
                            simp only [List.mem_singleton] at hSing
                            injection hSing with hu hw; rw [hu, hw]
                            exact ⟨.refl v, hEdgeV, Or.inl hAnc⟩
                        · simp only [hAnc, ↓reduceIte]
                          cases M.nodeState vUp with
                          | none => exact ihD _ hSubTl hAcc
                          | some nstUp =>
                            dsimp only
                            cases M.scopeState nstUp.expScope with
                            | none => exact ihD _ hSubTl hAcc
                            | some sstUp =>
                              dsimp only
                              cases mapLookup ch sstUp.chanCursor with
                              | none => exact ihD _ hSubTl hAcc
                              | some tUp =>
                                dsimp only
                                split
                                · exact ihD _ hSubTl hAcc
                                · apply ihD _ hSubTl
                                  intro u0 w0 hm
                                  dsimp only at hm
                                  cases List.mem_append.mp hm with
                                  | inl hOld => exact hAcc u0 w0 hOld
                                  | inr hSubCall =>
                                    obtain ⟨hPU, hEUW, hDisjU⟩ :=
                                      ih vUp tUp (vUp :: ancestors) ((vUp, tUp) :: visAcc) u0 w0 hSubCall
                                    refine ⟨hPathV.trans hPU, hEUW, ?_⟩
                                    cases hDisjU with
                                    | inl hInCons =>
                                      cases List.mem_cons.mp hInCons with
                                      | inl hEqUp =>
                                        subst hEqUp
                                        exact Or.inr ⟨hPathV, hPU⟩
                                      | inr hInOrig => exact Or.inl hInOrig
                                    | inr hPaths =>
                                      exact Or.inr ⟨hPathV.trans hPaths.1, hPaths.2⟩
                      | pinSnap t0 =>
                        have hEdgeV : ActiveExpEdge cfg M caller chain? v vUp :=
                          ⟨nst, sst, t, snap, eMin, pRoot, .pinSnap t0,
                            hNV, hSV, hLeEp, hCR, hPR, hSn, hHeadIn, rfl⟩
                        have hPathV : ActiveExpPath cfg M caller chain? v vUp :=
                          ActiveExpPath.step (.refl v) hEdgeV
                        dsimp only [stepDep]
                        by_cases hAnc : vUp ∈ ancestors
                        · simp only [hAnc, ↓reduceIte]
                          apply ihD _ hSubTl
                          intro u0 w0 hm
                          cases List.mem_append.mp hm with
                          | inl hOld => exact hAcc u0 w0 hOld
                          | inr hSing =>
                            simp only [List.mem_singleton] at hSing
                            injection hSing with hu hw; rw [hu, hw]
                            exact ⟨.refl v, hEdgeV, Or.inl hAnc⟩
                        · simp only [hAnc, ↓reduceIte]
                          cases M.nodeState vUp with
                          | none => exact ihD _ hSubTl hAcc
                          | some nstUp =>
                            dsimp only
                            cases M.scopeState nstUp.expScope with
                            | none => exact ihD _ hSubTl hAcc
                            | some sstUp =>
                              dsimp only
                              split
                              · split
                                · exact ihD _ hSubTl hAcc
                                · apply ihD _ hSubTl
                                  intro u0 w0 hm
                                  dsimp only at hm
                                  cases List.mem_append.mp hm with
                                  | inl hOld => exact hAcc u0 w0 hOld
                                  | inr hSubCall =>
                                    obtain ⟨hPU, hEUW, hDisjU⟩ :=
                                      ih vUp t0 (vUp :: ancestors) ((vUp, t0) :: visAcc) u0 w0 hSubCall
                                    refine ⟨hPathV.trans hPU, hEUW, ?_⟩
                                    cases hDisjU with
                                    | inl hInCons =>
                                      cases List.mem_cons.mp hInCons with
                                      | inl hEqUp =>
                                        subst hEqUp
                                        exact Or.inr ⟨hPathV, hPU⟩
                                      | inr hInOrig => exact Or.inl hInOrig
                                    | inr hPaths =>
                                      exact Or.inr ⟨hPathV.trans hPaths.1, hPaths.2⟩
                              · exact ihD _ hSubTl hAcc

/-- Relational export-only & outside-`ancestors` invariance for `resExpKey`:
    1. `resExpKey` NEVER reads any private scope (`privScope`), and
    2. `resExpKey` checks `vUp ∈ ancestors` BEFORE reading `M.scopeState nstUp.expScope`,
       so mutations to nodes already in `ancestors` have zero effect on downstream traversal. -/
theorem resExpKey_agree_outside_ancestors (cfg : Config) (M1 M2 : MatState)
    (caller : ActorId) (chain? : Option (List DelegationId)) (k : SymbolKey)
    (hNodes : ∀ u, M1.nodeState u = M2.nodeState u) :
    ∀ (fuel : Nat) (v : NodeId) (t : Nat)
      (ancestors : List NodeId) (visited : List (NodeId × Nat)),
      (∀ nst, M1.nodeState v = some nst →
        M1.scopeState nst.expScope = M2.scopeState nst.expScope ∧
        checkScopeRead cfg M1 caller chain? nst.expScope = checkScopeRead cfg M2 caller chain? nst.expScope ∧
        callerRootPrincipal cfg M1 caller chain? nst.expScope = callerRootPrincipal cfg M2 caller chain? nst.expScope) →
      (∀ w nstW, w ∉ ancestors → M1.nodeState w = some nstW →
        M1.scopeState nstW.expScope = M2.scopeState nstW.expScope ∧
        checkScopeRead cfg M1 caller chain? nstW.expScope = checkScopeRead cfg M2 caller chain? nstW.expScope ∧
        callerRootPrincipal cfg M1 caller chain? nstW.expScope = callerRootPrincipal cfg M2 caller chain? nstW.expScope) →
      resExpKey cfg M1 caller chain? k fuel v t ancestors visited =
        resExpKey cfg M2 caller chain? k fuel v t ancestors visited := by
  intro fuel
  induction fuel with
  | zero => intro _ _ _ _ _ _; rfl
  | succ fuel' ih =>
    intro v t ancestors visited hSelf hOutside
    unfold resExpKey
    rw [← hNodes v]
    cases hNV : M1.nodeState v with
    | none => rfl
    | some nst =>
      dsimp only
      obtain ⟨hScEq, hCREq, hPREq⟩ := hSelf nst hNV
      rw [← hScEq, ← hCREq, ← hPREq]
      cases M1.scopeState nst.expScope with
      | none => rfl
      | some sst =>
        dsimp only
        split
        · rfl
        · cases checkScopeRead cfg M1 caller chain? nst.expScope with
          | none => rfl
          | some eMin =>
            cases callerRootPrincipal cfg M1 caller chain? nst.expScope with
            | none => rfl
            | some pRoot =>
              cases mapLookup t sst.expSnaps with
              | none => rfl
              | some snap =>
                dsimp only
                have hFoldEq : ∀ (deps : List (NodeId × DepEdgeMode))
                        (acc : Option Digest × List CycleDiag × List (NodeId × Nat)),
                        deps.foldl (fun (found?, diagsAcc, visAcc) (vUp, mode) =>
                          match found? with
                          | some dDone => (some dDone, diagsAcc, visAcc)
                          | none =>
                            match mode with
                            | .pinKeyDigest k0 d0 =>
                              if k == k0 then
                                match mapLookup d0 snap.scopeArtifacts with
                                | some (_, ewArt) =>
                                  if decide (ewArt ≥ eMin) then (some d0, diagsAcc, visAcc)
                                  else (none, diagsAcc, visAcc)
                                | none => (none, diagsAcc, visAcc)
                              else (none, diagsAcc, visAcc)
                            | .track ch =>
                              if vUp ∈ ancestors then (none, diagsAcc ++ [.backEdge v vUp], visAcc)
                              else
                                match M1.nodeState vUp with
                                | none => (none, diagsAcc, visAcc)
                                | some nstUp =>
                                  match M1.scopeState nstUp.expScope with
                                  | none => (none, diagsAcc, visAcc)
                                  | some sstUp =>
                                    match mapLookup ch sstUp.chanCursor with
                                    | none => (none, diagsAcc, visAcc)
                                    | some tUp =>
                                      if (vUp, tUp) ∈ visAcc then (none, diagsAcc, visAcc)
                                      else
                                        let (resUp, dUp, visNext) :=
                                          resExpKey cfg M1 caller chain? k fuel' vUp tUp
                                            (vUp :: ancestors) ((vUp, tUp) :: visAcc)
                                        (resUp, diagsAcc ++ dUp, visNext)
                            | .pinSnap t0 =>
                              if vUp ∈ ancestors then (none, diagsAcc ++ [.backEdge v vUp], visAcc)
                              else
                                match M1.nodeState vUp with
                                | none => (none, diagsAcc, visAcc)
                                | some nstUp =>
                                  match M1.scopeState nstUp.expScope with
                                  | none => (none, diagsAcc, visAcc)
                                  | some sstUp =>
                                    if decide (t0 ≤ sstUp.scopeEpoch) then
                                      if (vUp, t0) ∈ visAcc then (none, diagsAcc, visAcc)
                                      else
                                        let (resUp, dUp, visNext) :=
                                          resExpKey cfg M1 caller chain? k fuel' vUp t0
                                            (vUp :: ancestors) ((vUp, t0) :: visAcc)
                                        (resUp, diagsAcc ++ dUp, visNext)
                                    else (none, diagsAcc, visAcc)) acc =
                        deps.foldl (fun (found?, diagsAcc, visAcc) (vUp, mode) =>
                          match found? with
                          | some dDone => (some dDone, diagsAcc, visAcc)
                          | none =>
                            match mode with
                            | .pinKeyDigest k0 d0 =>
                              if k == k0 then
                                match mapLookup d0 snap.scopeArtifacts with
                                | some (_, ewArt) =>
                                  if decide (ewArt ≥ eMin) then (some d0, diagsAcc, visAcc)
                                  else (none, diagsAcc, visAcc)
                                | none => (none, diagsAcc, visAcc)
                              else (none, diagsAcc, visAcc)
                            | .track ch =>
                              if vUp ∈ ancestors then (none, diagsAcc ++ [.backEdge v vUp], visAcc)
                              else
                                match M2.nodeState vUp with
                                | none => (none, diagsAcc, visAcc)
                                | some nstUp =>
                                  match M2.scopeState nstUp.expScope with
                                  | none => (none, diagsAcc, visAcc)
                                  | some sstUp =>
                                    match mapLookup ch sstUp.chanCursor with
                                    | none => (none, diagsAcc, visAcc)
                                    | some tUp =>
                                      if (vUp, tUp) ∈ visAcc then (none, diagsAcc, visAcc)
                                      else
                                        let (resUp, dUp, visNext) :=
                                          resExpKey cfg M2 caller chain? k fuel' vUp tUp
                                            (vUp :: ancestors) ((vUp, tUp) :: visAcc)
                                        (resUp, diagsAcc ++ dUp, visNext)
                            | .pinSnap t0 =>
                              if vUp ∈ ancestors then (none, diagsAcc ++ [.backEdge v vUp], visAcc)
                              else
                                match M2.nodeState vUp with
                                | none => (none, diagsAcc, visAcc)
                                | some nstUp =>
                                  match M2.scopeState nstUp.expScope with
                                  | none => (none, diagsAcc, visAcc)
                                  | some sstUp =>
                                    if decide (t0 ≤ sstUp.scopeEpoch) then
                                      if (vUp, t0) ∈ visAcc then (none, diagsAcc, visAcc)
                                      else
                                        let (resUp, dUp, visNext) :=
                                          resExpKey cfg M2 caller chain? k fuel' vUp t0
                                            (vUp :: ancestors) ((vUp, t0) :: visAcc)
                                        (resUp, diagsAcc ++ dUp, visNext)
                                    else (none, diagsAcc, visAcc)) acc := by
                      intro deps
                      induction deps with
                      | nil => intro acc; rfl
                      | cons hd tl ihD =>
                        rcases hd with ⟨vUp, mode⟩
                        intro acc
                        rcases acc with ⟨found?, diagsAcc, visAcc⟩
                        simp only [List.foldl_cons]
                        cases found? with
                        | some _ => exact ihD _
                        | none =>
                          cases mode with
                          | pinKeyDigest k0 d0 => exact ihD _
                          | track ch =>
                            dsimp only
                            by_cases hAnc : vUp ∈ ancestors
                            · simp only [hAnc, ↓reduceIte]; exact ihD _
                            · simp only [hAnc, ↓reduceIte, ← hNodes vUp]
                              cases hNU : M1.nodeState vUp with
                              | none => exact ihD _
                              | some nstUp =>
                                dsimp only
                                obtain ⟨hScU, _, _⟩ := hOutside vUp nstUp hAnc hNU
                                rw [← hScU]
                                cases M1.scopeState nstUp.expScope with
                                | none => exact ihD _
                                | some sstUp =>
                                  dsimp only
                                  cases mapLookup ch sstUp.chanCursor with
                                  | none => exact ihD _
                                  | some tUp =>
                                    dsimp only
                                    split
                                    · exact ihD _
                                    · have hRec := ih vUp tUp (vUp :: ancestors) ((vUp, tUp) :: visAcc)
                                        (fun n0 hn0 => hOutside vUp n0 hAnc hn0)
                                        (fun w nW hwNot =>
                                          hOutside w nW (fun hwIn => hwNot (List.Mem.tail _ hwIn)))
                                      rw [hRec]
                                      exact ihD _
                          | pinSnap t0 =>
                            dsimp only
                            by_cases hAnc : vUp ∈ ancestors
                            · simp only [hAnc, ↓reduceIte]; exact ihD _
                            · simp only [hAnc, ↓reduceIte, ← hNodes vUp]
                              cases hNU : M1.nodeState vUp with
                              | none => exact ihD _
                              | some nstUp =>
                                dsimp only
                                obtain ⟨hScU, _, _⟩ := hOutside vUp nstUp hAnc hNU
                                rw [← hScU]
                                cases M1.scopeState nstUp.expScope with
                                | none => exact ihD _
                                | some sstUp =>
                                  dsimp only
                                  split
                                  · split
                                    · exact ihD _
                                    · have hRec := ih vUp t0 (vUp :: ancestors) ((vUp, t0) :: visAcc)
                                        (fun n0 hn0 => hOutside vUp n0 hAnc hn0)
                                        (fun w nW hwNot =>
                                          hOutside w nW (fun hwIn => hwNot (List.Mem.tail _ hwIn)))
                                      rw [hRec]
                                      exact ihD _
                                  · exact ihD _
                exact congrArg (finishResExpKey snap.ov snap.anchoredClosure k eMin visited)
                  (hFoldEq snap.deps (none, [], visited))

/-- Under `MatPlacementWF`, no active node's `expScope` ever aliases a `.priv` scope (`privScope ≠ expScope`). -/
theorem privScope_ne_any_expScope {cfg : Config} {M : MatState} (hP : MatPlacementWF cfg M)
    {σPriv : ScopeId} {sPriv : ScopeLocalState}
    (hPriv : M.scopeState σPriv = some sPriv) (hRole : sPriv.role = .priv)
    {v : NodeId} {nst : NodeLocalState} (hN : M.nodeState v = some nst) :
    nst.expScope ≠ σPriv := by
  intro hEq
  obtain ⟨stN, hLN, hNN⟩ := placement_of_nodeState hP hN
  obtain ⟨_, _, _, ⟨stE, sExp, hLE, hSE, _, hRoleExp⟩, _⟩ := hP.nodeHome nst.homeLog stN v nst hLN hNN
  have hScExp : M.scopeState nst.expScope = some sExp := scopeState_eq_of_placement hP hLE hSE
  rw [hEq, hPriv] at hScExp
  injection hScExp with hSstEq
  rw [hSstEq] at hRole
  rw [hRoleExp] at hRole
  cases hRole

/-- `M31` (`Safe_ResolutionTotalAndCycleBounded`):
    (a) `resolve` is total and cycle-bounded at fuel `M.activeNodes.length + 1` (adding arbitrary `extraFuel`
        to `resExpKey` yields the identical result and diagnostics — zero artificial fuel truncation across
        arbitrary `K`-deep cyclic graphs);
    (b) Unconditional starting-scope read gate: `checkScopeRead cfg M caller chain? σStart = none`
        immediately returns `resolve = (none, [])` with zero diagnostic leak;
    (c) Private/export isolation: `resExpKey` and `resolve` on export scopes depend ONLY on `expScope`
        states (never `privScope`, which under `MatPlacementWF` never aliases any `expScope`), so arbitrary
        mutations to private scopes (`sPriv.ov`, `sPriv.data`, etc.) have zero effect;
    (d) Genuine back-edge diagnostic soundness: every `CycleDiag.backEdge u w` emitted in `resExpKey`
        hits an ancestor `w ∈ ancestors` or active target along readable active edges `v →* u → w`,
        and every `CycleDiag.backEdge u w` emitted by `resolve` witnesses a genuine readable active
        dependency cycle `vStart →* w →* u → w`. -/
/- @tracks M31 -> [C1, C2, C3, P5, P9, P15, P16, P17, P18, P19] -/
theorem Safe_ResolutionTotalAndCycleBounded :
    -- (a) Totality & exact fuel stabilization at `M.activeNodes.length + 1` for arbitrary `K`-deep cycles
    (∀ (cfg : Config) (M : MatState) (caller : ActorId) (chain? : Option (List DelegationId))
        (σStart : ScopeId) (k : SymbolKey),
      (∃ out, resolve cfg M caller chain? σStart k = out) ∧
      (∀ v t ancestors visited extraFuel,
        resExpKey cfg M caller chain? k (M.activeNodes.length + 1 + extraFuel) v t ancestors visited =
          resExpKey cfg M caller chain? k (M.activeNodes.length + 1) v t ancestors visited)) ∧
    -- (b) Start-scope read gate (zero diagnostic leak)
    (∀ (cfg : Config) (M : MatState) (caller : ActorId) (chain? : Option (List DelegationId))
        (σStart : ScopeId) (k : SymbolKey),
      checkScopeRead cfg M caller chain? σStart = none →
      resolve cfg M caller chain? σStart k = (none, [])) ∧
    -- (c) Private/export isolation (disjointness under `MatPlacementWF` + invariance of `resExpKey` and `resolve`)
    (∀ (cfg : Config) (M : MatState) (σPriv : ScopeId) (sPriv : ScopeLocalState)
        (v : NodeId) (nst : NodeLocalState),
      MatPlacementWF cfg M →
      M.scopeState σPriv = some sPriv → sPriv.role = .priv →
      M.nodeState v = some nst →
      nst.expScope ≠ σPriv) ∧
    (∀ (cfg : Config) (M1 M2 : MatState) (caller : ActorId) (chain? : Option (List DelegationId))
        (k : SymbolKey),
      (∀ u, M1.nodeState u = M2.nodeState u) →
      (∀ u nst, M1.nodeState u = some nst →
        M1.scopeState nst.expScope = M2.scopeState nst.expScope ∧
        checkScopeRead cfg M1 caller chain? nst.expScope = checkScopeRead cfg M2 caller chain? nst.expScope ∧
        callerRootPrincipal cfg M1 caller chain? nst.expScope = callerRootPrincipal cfg M2 caller chain? nst.expScope) →
      (∀ fuel v t ancestors visited,
        resExpKey cfg M1 caller chain? k fuel v t ancestors visited =
          resExpKey cfg M2 caller chain? k fuel v t ancestors visited) ∧
      (∀ vStart nstStart, M1.nodeState vStart = some nstStart →
        resolve cfg M1 caller chain? nstStart.expScope k =
          resolve cfg M2 caller chain? nstStart.expScope k)) ∧
    -- (d) Genuine back-edge diagnostic soundness (`resExpKey` & `resolve`)
    (∀ (cfg : Config) (M : MatState) (caller : ActorId) (chain? : Option (List DelegationId))
        (k : SymbolKey) (fuel : Nat) (v : NodeId) (t : Nat)
        (ancestors : List NodeId) (visited : List (NodeId × Nat)) (u w : NodeId),
      CycleDiag.backEdge u w ∈ (resExpKey cfg M caller chain? k fuel v t ancestors visited).2.1 →
      ActiveExpPath cfg M caller chain? v u ∧
      ActiveExpEdge cfg M caller chain? u w ∧
      (w ∈ ancestors ∨ (ActiveExpPath cfg M caller chain? v w ∧ ActiveExpPath cfg M caller chain? w u))) ∧
    (∀ (cfg : Config) (M : MatState) (caller : ActorId) (chain? : Option (List DelegationId))
        (σStart : ScopeId) (k : SymbolKey) (u w : NodeId),
      CycleDiag.backEdge u w ∈ (resolve cfg M caller chain? σStart k).2 →
      ∃ vStart,
        ActiveExpPath cfg M caller chain? vStart w ∧
        ActiveExpPath cfg M caller chain? w u ∧
        ActiveExpEdge cfg M caller chain? u w) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro cfg M caller chain? σStart k
    refine ⟨⟨resolve cfg M caller chain? σStart k, rfl⟩, ?_⟩
    intro v t ancestors visited extraFuel
    exact resExpKey_fuel_stabilizes cfg M caller chain? k v t ancestors visited
      (by omega) (Nat.le_refl _)
  · intro cfg M caller chain? σStart k hNone
    unfold resolve; rw [hNone]
  · intro cfg M σPriv sPriv v nst hP hPriv hRole hN
    exact privScope_ne_any_expScope hP hPriv hRole hN
  · intro cfg M1 M2 caller chain? k hNodes hExpAgree
    have hResKey : ∀ fuel v t ancestors visited,
        resExpKey cfg M1 caller chain? k fuel v t ancestors visited =
          resExpKey cfg M2 caller chain? k fuel v t ancestors visited := by
      intro fuel v t ancestors visited
      exact resExpKey_agree_outside_ancestors cfg M1 M2 caller chain? k hNodes fuel v t ancestors visited
        (fun nst hN => hExpAgree v nst hN)
        (fun w nstW _ hNW => hExpAgree w nstW hNW)
    refine ⟨hResKey, ?_⟩
    intro vStart nstStart hNS
    unfold resolve
    obtain ⟨hScS, hCRS, _⟩ := hExpAgree vStart nstStart hNS
    rw [← hCRS, ← hScS]
    cases checkScopeRead cfg M1 caller chain? nstStart.expScope with
    | none => rfl
    | some eMinStart =>
      cases M1.scopeState nstStart.expScope with
      | none => rfl
      | some sstStart =>
        dsimp only
        cases sstStart.role with
        | inb => rfl
        | exp =>
          let F := max M1.activeNodes.length M2.activeNodes.length + 1
          have hStab1 : resExpKey cfg M1 caller chain? k (M1.activeNodes.length + 1)
              sstStart.owner sstStart.scopeEpoch [sstStart.owner] [(sstStart.owner, sstStart.scopeEpoch)] =
            resExpKey cfg M1 caller chain? k F
              sstStart.owner sstStart.scopeEpoch [sstStart.owner] [(sstStart.owner, sstStart.scopeEpoch)] :=
            resExpKey_fuel_stabilizes cfg M1 caller chain? k _ _ _ _ (Nat.le_refl _)
              (by dsimp only [F]; have := Nat.le_max_left M1.activeNodes.length M2.activeNodes.length; omega)
          have hStab2 : resExpKey cfg M2 caller chain? k (M2.activeNodes.length + 1)
              sstStart.owner sstStart.scopeEpoch [sstStart.owner] [(sstStart.owner, sstStart.scopeEpoch)] =
            resExpKey cfg M2 caller chain? k F
              sstStart.owner sstStart.scopeEpoch [sstStart.owner] [(sstStart.owner, sstStart.scopeEpoch)] :=
            resExpKey_fuel_stabilizes cfg M2 caller chain? k _ _ _ _ (Nat.le_refl _)
              (by dsimp only [F]; have := Nat.le_max_right M1.activeNodes.length M2.activeNodes.length; omega)
          dsimp only
          rw [hStab1, hStab2, hResKey F]
        | priv =>
          dsimp only
          rw [← hNodes sstStart.owner]
          cases hNO : M1.nodeState sstStart.owner with
          | none => rfl
          | some nstO =>
            dsimp only
            obtain ⟨hScO, _, _⟩ := hExpAgree sstStart.owner nstO hNO
            rw [← hScO]
            cases M1.scopeState nstO.expScope with
            | none => rfl
            | some sstExp =>
              let F := max M1.activeNodes.length M2.activeNodes.length + 1
              have hStab1 : resExpKey cfg M1 caller chain? k (M1.activeNodes.length + 1)
                  sstStart.owner sstExp.scopeEpoch [sstStart.owner] [(sstStart.owner, sstExp.scopeEpoch)] =
                resExpKey cfg M1 caller chain? k F
                  sstStart.owner sstExp.scopeEpoch [sstStart.owner] [(sstStart.owner, sstExp.scopeEpoch)] :=
                resExpKey_fuel_stabilizes cfg M1 caller chain? k _ _ _ _ (Nat.le_refl _)
                  (by dsimp only [F]; have := Nat.le_max_left M1.activeNodes.length M2.activeNodes.length; omega)
              have hStab2 : resExpKey cfg M2 caller chain? k (M2.activeNodes.length + 1)
                  sstStart.owner sstExp.scopeEpoch [sstStart.owner] [(sstStart.owner, sstExp.scopeEpoch)] =
                resExpKey cfg M2 caller chain? k F
                  sstStart.owner sstExp.scopeEpoch [sstStart.owner] [(sstStart.owner, sstExp.scopeEpoch)] :=
                resExpKey_fuel_stabilizes cfg M2 caller chain? k _ _ _ _ (Nat.le_refl _)
                  (by dsimp only [F]; have := Nat.le_max_right M1.activeNodes.length M2.activeNodes.length; omega)
              dsimp only
              rw [hStab1, hStab2, hResKey F]
  · intro cfg M caller chain? k fuel v t ancestors visited u w hMem
    exact resExpKey_backEdge_sound cfg M caller chain? k fuel v t ancestors visited u w hMem
  · intro cfg M caller chain? σStart k u w hMem
    unfold resolve at hMem
    cases hCR : checkScopeRead cfg M caller chain? σStart with
    | none => simp [hCR] at hMem
    | some eMinStart =>
      cases hSc : M.scopeState σStart with
      | none => simp [hCR, hSc] at hMem
      | some sstStart =>
        simp only [hCR, hSc] at hMem
        cases hRl : sstStart.role with
        | inb => simp [hRl] at hMem
        | exp =>
          simp only [hRl] at hMem
          obtain ⟨hPVU, hEUW, hDisj⟩ :=
            resExpKey_backEdge_sound cfg M caller chain? k (M.activeNodes.length + 1)
              sstStart.owner sstStart.scopeEpoch [sstStart.owner]
              [(sstStart.owner, sstStart.scopeEpoch)] u w hMem
          refine ⟨sstStart.owner, ?_⟩
          cases hDisj with
          | inl hInSing =>
            simp only [List.mem_singleton] at hInSing
            subst hInSing
            exact ⟨.refl sstStart.owner, hPVU, hEUW⟩
          | inr hPaths =>
            exact ⟨hPaths.1, hPaths.2, hEUW⟩
        | priv =>
          simp only [hRl] at hMem
          cases hNO : M.nodeState sstStart.owner with
          | none =>
            rw [hNO] at hMem
            cases hOv : mapLookup k sstStart.ov with
            | none => simp [hOv] at hMem
            | some pOv =>
              rcases pOv with ⟨c, ew⟩
              cases c <;> by_cases hG : decide (ew ≥ eMinStart) = true <;> simp [hOv, hG] at hMem
          | some nst =>
            rw [hNO] at hMem; dsimp only at hMem
            cases hSE : M.scopeState nst.expScope with
            | none =>
              rw [hSE] at hMem; dsimp only at hMem
              cases hOv : mapLookup k sstStart.ov with
              | none => simp [hOv] at hMem
              | some pOv =>
                rcases pOv with ⟨c, ew⟩
                cases c <;> by_cases hG : decide (ew ≥ eMinStart) = true <;> simp [hOv, hG] at hMem
            | some sstExp =>
              have hMemKey : CycleDiag.backEdge u w ∈
                  (resExpKey cfg M caller chain? k (M.activeNodes.length + 1)
                    sstStart.owner sstExp.scopeEpoch [sstStart.owner]
                    [(sstStart.owner, sstExp.scopeEpoch)]).2.1 := by
                rw [hSE] at hMem; dsimp only at hMem
                cases hOv : mapLookup k sstStart.ov with
                | none => simpa [hOv] using hMem
                | some pOv =>
                  rcases pOv with ⟨c, ew⟩
                  cases c <;> by_cases hG : decide (ew ≥ eMinStart) = true <;>
                    simp [hOv, hG] at hMem <;> exact hMem
              obtain ⟨hPVU, hEUW, hDisj⟩ :=
                resExpKey_backEdge_sound cfg M caller chain? k (M.activeNodes.length + 1)
                  sstStart.owner sstExp.scopeEpoch [sstStart.owner]
                  [(sstStart.owner, sstExp.scopeEpoch)] u w hMemKey
              refine ⟨sstStart.owner, ?_⟩
              cases hDisj with
              | inl hInSing =>
                simp only [List.mem_singleton] at hInSing
                subst hInSing
                exact ⟨.refl sstStart.owner, hPVU, hEUW⟩
              | inr hPaths =>
                exact ⟨hPaths.1, hPaths.2, hEUW⟩

/-! ### `PinSnap` Prefix Preservation & Invariance (`Safe_PinnedPrefixInvariance`) -/

theorem bumpScopeEpoch_preserves_expSnaps_le (sst : ScopeLocalState) {t1 : Nat}
    (hLe : t1 ≤ sst.scopeEpoch) :
    t1 ≤ (bumpScopeEpoch sst).scopeEpoch ∧
    mapLookup t1 (bumpScopeEpoch sst).expSnaps = mapLookup t1 sst.expSnaps := by
  unfold bumpScopeEpoch
  have hNe : t1 ≠ sst.scopeEpoch + 1 := by omega
  by_cases hR : (sst.role == .exp) = true
  · simp [hR, mapLookup_set_ne hNe]
    omega
  · have hRF : (sst.role == .exp) = false := Bool.eq_false_iff.mpr hR
    simp [hRF]
    omega

theorem resExpKey_pinned_upstream_eq
    (cfg : Config) (M1 M2 : MatState) (caller : ActorId) (chain? : Option (List DelegationId))
    (k : SymbolKey) (F0 : Nat) (vPin vUp : NodeId) (t1 : Nat)
    (visInit : List (NodeId × Nat))
    (nstUp : NodeLocalState) (sstUp1 sstUp2 : ScopeLocalState) (snap1 : ExpSnapshot)
    (hNodes : ∀ u, M1.nodeState u = M2.nodeState u)
    (hNUp1 : M1.nodeState vUp = some nstUp)
    (hNUp2 : M2.nodeState vUp = some nstUp)
    (hSUp1 : M1.scopeState nstUp.expScope = some sstUp1)
    (hSUp2 : M2.scopeState nstUp.expScope = some sstUp2)
    (hLe1 : t1 ≤ sstUp1.scopeEpoch)
    (hLe2 : t1 ≤ sstUp2.scopeEpoch)
    (hSnap1_1 : mapLookup t1 sstUp1.expSnaps = some snap1)
    (hSnap1_2 : mapLookup t1 sstUp2.expSnaps = some snap1)
    (hCRUp : checkScopeRead cfg M1 caller chain? nstUp.expScope =
      checkScopeRead cfg M2 caller chain? nstUp.expScope)
    (hPRUp : callerRootPrincipal cfg M1 caller chain? nstUp.expScope =
      callerRootPrincipal cfg M2 caller chain? nstUp.expScope)
    (hCases :
      (checkScopeRead cfg M1 caller chain? nstUp.expScope = none) ∨
      (∃ eMinUp, checkScopeRead cfg M1 caller chain? nstUp.expScope = some eMinUp ∧
        ((∃ ew, mapLookup k snap1.ov = some (.suppress, ew) ∧ ew ≥ eMinUp) ∨
         (∃ d ew, mapLookup k snap1.ov = some (.localValue d, ew) ∧ ew ≥ eMinUp))) ∨
      (∀ p ∈ snap1.deps, ∃ k0 d0, p.2 = .pinKeyDigest k0 d0) ∨
      (∀ w nstW, w ≠ vPin → w ≠ vUp → M1.nodeState w = some nstW →
        M1.scopeState nstW.expScope = M2.scopeState nstW.expScope ∧
        checkScopeRead cfg M1 caller chain? nstW.expScope =
          checkScopeRead cfg M2 caller chain? nstW.expScope ∧
        callerRootPrincipal cfg M1 caller chain? nstW.expScope =
          callerRootPrincipal cfg M2 caller chain? nstW.expScope)) :
    resExpKey cfg M1 caller chain? k (F0 + 1) vUp t1 [vUp, vPin] visInit =
      resExpKey cfg M2 caller chain? k (F0 + 1) vUp t1 [vUp, vPin] visInit := by
  unfold resExpKey
  have hNotGt1 : decide (t1 > sstUp1.scopeEpoch) = false := decide_eq_false (by omega)
  have hNotGt2 : decide (t1 > sstUp2.scopeEpoch) = false := decide_eq_false (by omega)
  simp only [hNUp1, hNUp2, hSUp1, hSUp2, hNotGt1, hNotGt2, Bool.false_eq_true, ↓reduceIte,
    ← hCRUp, ← hPRUp, hSnap1_1, hSnap1_2]
  rcases hCases with hCRNone | hDecided | hOnlyPinKey | hAgreeOut
  · rw [hCRNone]
  · obtain ⟨eMinUp, hCRSome, hCell⟩ := hDecided
    rw [hCRSome]
    cases callerRootPrincipal cfg M1 caller chain? nstUp.expScope with
    | none => rfl
    | some pRootUp =>
      dsimp only
      cases hCell with
      | inl hSup =>
        obtain ⟨ew, hOvS, hGe⟩ := hSup
        have hGeT : decide (ew ≥ eMinUp) = true := decide_eq_true hGe
        simp [hOvS, hGeT]
      | inr hVal =>
        obtain ⟨d, ew, hOvV, hGe⟩ := hVal
        have hGeT : decide (ew ≥ eMinUp) = true := decide_eq_true hGe
        simp [hOvV, hGeT]
  · cases checkScopeRead cfg M1 caller chain? nstUp.expScope with
    | none => rfl
    | some eMinUp =>
      cases callerRootPrincipal cfg M1 caller chain? nstUp.expScope with
      | none => rfl
      | some pRootUp =>
        dsimp only
        have hFoldPinKey : ∀ (deps : List (NodeId × DepEdgeMode))
              (acc : Option Digest × List CycleDiag × List (NodeId × Nat)),
              (∀ p ∈ deps, ∃ k0 d0, p.2 = .pinKeyDigest k0 d0) →
              deps.foldl (fun (found?, diagsAcc, visAcc) (vNext, mode) =>
                match found? with
                | some dDone => (some dDone, diagsAcc, visAcc)
                | none =>
                  match mode with
                  | .pinKeyDigest k0 d0 =>
                    if k == k0 then
                      match mapLookup d0 snap1.scopeArtifacts with
                      | some (_, ewArt) =>
                        if decide (ewArt ≥ eMinUp) then (some d0, diagsAcc, visAcc)
                        else (none, diagsAcc, visAcc)
                      | none => (none, diagsAcc, visAcc)
                    else (none, diagsAcc, visAcc)
                  | .track ch =>
                    if vNext ∈ [vUp, vPin] then (none, diagsAcc ++ [.backEdge vUp vNext], visAcc)
                    else
                      match M1.nodeState vNext with
                      | none => (none, diagsAcc, visAcc)
                      | some nstN =>
                        match M1.scopeState nstN.expScope with
                        | none => (none, diagsAcc, visAcc)
                        | some sstN =>
                          match mapLookup ch sstN.chanCursor with
                          | none => (none, diagsAcc, visAcc)
                          | some tN =>
                            if (vNext, tN) ∈ visAcc then (none, diagsAcc, visAcc)
                            else
                              let (resN, dN, visN) :=
                                resExpKey cfg M1 caller chain? k F0 vNext tN
                                  (vNext :: [vUp, vPin]) ((vNext, tN) :: visAcc)
                              (resN, diagsAcc ++ dN, visN)
                  | .pinSnap t0 =>
                    if vNext ∈ [vUp, vPin] then (none, diagsAcc ++ [.backEdge vUp vNext], visAcc)
                    else
                      match M1.nodeState vNext with
                      | none => (none, diagsAcc, visAcc)
                      | some nstN =>
                        match M1.scopeState nstN.expScope with
                        | none => (none, diagsAcc, visAcc)
                        | some sstN =>
                          if decide (t0 ≤ sstN.scopeEpoch) then
                            if (vNext, t0) ∈ visAcc then (none, diagsAcc, visAcc)
                            else
                              let (resN, dN, visN) :=
                                resExpKey cfg M1 caller chain? k F0 vNext t0
                                  (vNext :: [vUp, vPin]) ((vNext, t0) :: visAcc)
                              (resN, diagsAcc ++ dN, visN)
                          else (none, diagsAcc, visAcc)) acc =
              deps.foldl (fun (found?, diagsAcc, visAcc) (vNext, mode) =>
                match found? with
                | some dDone => (some dDone, diagsAcc, visAcc)
                | none =>
                  match mode with
                  | .pinKeyDigest k0 d0 =>
                    if k == k0 then
                      match mapLookup d0 snap1.scopeArtifacts with
                      | some (_, ewArt) =>
                        if decide (ewArt ≥ eMinUp) then (some d0, diagsAcc, visAcc)
                        else (none, diagsAcc, visAcc)
                      | none => (none, diagsAcc, visAcc)
                    else (none, diagsAcc, visAcc)
                  | .track ch =>
                    if vNext ∈ [vUp, vPin] then (none, diagsAcc ++ [.backEdge vUp vNext], visAcc)
                    else
                      match M2.nodeState vNext with
                      | none => (none, diagsAcc, visAcc)
                      | some nstN =>
                        match M2.scopeState nstN.expScope with
                        | none => (none, diagsAcc, visAcc)
                        | some sstN =>
                          match mapLookup ch sstN.chanCursor with
                          | none => (none, diagsAcc, visAcc)
                          | some tN =>
                            if (vNext, tN) ∈ visAcc then (none, diagsAcc, visAcc)
                            else
                              let (resN, dN, visN) :=
                                resExpKey cfg M2 caller chain? k F0 vNext tN
                                  (vNext :: [vUp, vPin]) ((vNext, tN) :: visAcc)
                              (resN, diagsAcc ++ dN, visN)
                  | .pinSnap t0 =>
                    if vNext ∈ [vUp, vPin] then (none, diagsAcc ++ [.backEdge vUp vNext], visAcc)
                    else
                      match M2.nodeState vNext with
                      | none => (none, diagsAcc, visAcc)
                      | some nstN =>
                        match M2.scopeState nstN.expScope with
                        | none => (none, diagsAcc, visAcc)
                        | some sstN =>
                          if decide (t0 ≤ sstN.scopeEpoch) then
                            if (vNext, t0) ∈ visAcc then (none, diagsAcc, visAcc)
                            else
                              let (resN, dN, visN) :=
                                resExpKey cfg M2 caller chain? k F0 vNext t0
                                  (vNext :: [vUp, vPin]) ((vNext, t0) :: visAcc)
                              (resN, diagsAcc ++ dN, visN)
                          else (none, diagsAcc, visAcc)) acc := by
            intro deps
            induction deps with
            | nil => intro _ _; rfl
            | cons hd tl ihD =>
              rcases hd with ⟨vNext, mode⟩
              intro acc hAllPK
              obtain ⟨k0, d0, hModeEq⟩ := hAllPK (vNext, mode) (List.Mem.head tl)
              dsimp only at hModeEq; subst hModeEq
              rcases acc with ⟨found?, diagsAcc, visAcc⟩
              simp only [List.foldl_cons]
              exact ihD _ (fun p hp => hAllPK p (List.Mem.tail _ hp))
        exact congrArg (finishResExpKey snap1.ov snap1.anchoredClosure k eMinUp visInit)
          (hFoldPinKey snap1.deps (none, [], visInit) hOnlyPinKey)
  · cases checkScopeRead cfg M1 caller chain? nstUp.expScope with
    | none => rfl
    | some eMinUp =>
      cases callerRootPrincipal cfg M1 caller chain? nstUp.expScope with
      | none => rfl
      | some pRootUp =>
        dsimp only
        have hFoldOut : ∀ (deps : List (NodeId × DepEdgeMode))
              (acc : Option Digest × List CycleDiag × List (NodeId × Nat)),
              deps.foldl (fun (found?, diagsAcc, visAcc) (vNext, mode) =>
                match found? with
                | some dDone => (some dDone, diagsAcc, visAcc)
                | none =>
                  match mode with
                  | .pinKeyDigest k0 d0 =>
                    if k == k0 then
                      match mapLookup d0 snap1.scopeArtifacts with
                      | some (_, ewArt) =>
                        if decide (ewArt ≥ eMinUp) then (some d0, diagsAcc, visAcc)
                        else (none, diagsAcc, visAcc)
                      | none => (none, diagsAcc, visAcc)
                    else (none, diagsAcc, visAcc)
                  | .track ch =>
                    if vNext ∈ [vUp, vPin] then (none, diagsAcc ++ [.backEdge vUp vNext], visAcc)
                    else
                      match M1.nodeState vNext with
                      | none => (none, diagsAcc, visAcc)
                      | some nstN =>
                        match M1.scopeState nstN.expScope with
                        | none => (none, diagsAcc, visAcc)
                        | some sstN =>
                          match mapLookup ch sstN.chanCursor with
                          | none => (none, diagsAcc, visAcc)
                          | some tN =>
                            if (vNext, tN) ∈ visAcc then (none, diagsAcc, visAcc)
                            else
                              let (resN, dN, visN) :=
                                resExpKey cfg M1 caller chain? k F0 vNext tN
                                  (vNext :: [vUp, vPin]) ((vNext, tN) :: visAcc)
                              (resN, diagsAcc ++ dN, visN)
                  | .pinSnap t0 =>
                    if vNext ∈ [vUp, vPin] then (none, diagsAcc ++ [.backEdge vUp vNext], visAcc)
                    else
                      match M1.nodeState vNext with
                      | none => (none, diagsAcc, visAcc)
                      | some nstN =>
                        match M1.scopeState nstN.expScope with
                        | none => (none, diagsAcc, visAcc)
                        | some sstN =>
                          if decide (t0 ≤ sstN.scopeEpoch) then
                            if (vNext, t0) ∈ visAcc then (none, diagsAcc, visAcc)
                            else
                              let (resN, dN, visN) :=
                                resExpKey cfg M1 caller chain? k F0 vNext t0
                                  (vNext :: [vUp, vPin]) ((vNext, t0) :: visAcc)
                              (resN, diagsAcc ++ dN, visN)
                          else (none, diagsAcc, visAcc)) acc =
              deps.foldl (fun (found?, diagsAcc, visAcc) (vNext, mode) =>
                match found? with
                | some dDone => (some dDone, diagsAcc, visAcc)
                | none =>
                  match mode with
                  | .pinKeyDigest k0 d0 =>
                    if k == k0 then
                      match mapLookup d0 snap1.scopeArtifacts with
                      | some (_, ewArt) =>
                        if decide (ewArt ≥ eMinUp) then (some d0, diagsAcc, visAcc)
                        else (none, diagsAcc, visAcc)
                      | none => (none, diagsAcc, visAcc)
                    else (none, diagsAcc, visAcc)
                  | .track ch =>
                    if vNext ∈ [vUp, vPin] then (none, diagsAcc ++ [.backEdge vUp vNext], visAcc)
                    else
                      match M2.nodeState vNext with
                      | none => (none, diagsAcc, visAcc)
                      | some nstN =>
                        match M2.scopeState nstN.expScope with
                        | none => (none, diagsAcc, visAcc)
                        | some sstN =>
                          match mapLookup ch sstN.chanCursor with
                          | none => (none, diagsAcc, visAcc)
                          | some tN =>
                            if (vNext, tN) ∈ visAcc then (none, diagsAcc, visAcc)
                            else
                              let (resN, dN, visN) :=
                                resExpKey cfg M2 caller chain? k F0 vNext tN
                                  (vNext :: [vUp, vPin]) ((vNext, tN) :: visAcc)
                              (resN, diagsAcc ++ dN, visN)
                  | .pinSnap t0 =>
                    if vNext ∈ [vUp, vPin] then (none, diagsAcc ++ [.backEdge vUp vNext], visAcc)
                    else
                      match M2.nodeState vNext with
                      | none => (none, diagsAcc, visAcc)
                      | some nstN =>
                        match M2.scopeState nstN.expScope with
                        | none => (none, diagsAcc, visAcc)
                        | some sstN =>
                          if decide (t0 ≤ sstN.scopeEpoch) then
                            if (vNext, t0) ∈ visAcc then (none, diagsAcc, visAcc)
                            else
                              let (resN, dN, visN) :=
                                resExpKey cfg M2 caller chain? k F0 vNext t0
                                  (vNext :: [vUp, vPin]) ((vNext, t0) :: visAcc)
                              (resN, diagsAcc ++ dN, visN)
                          else (none, diagsAcc, visAcc)) acc := by
            intro deps
            induction deps with
            | nil => intro _; rfl
            | cons hd tl ihD =>
              rcases hd with ⟨vNext, mode⟩
              intro acc
              rcases acc with ⟨found?, diagsAcc, visAcc⟩
              simp only [List.foldl_cons]
              cases found? with
              | some _ => exact ihD _
              | none =>
                cases mode with
                | pinKeyDigest k0 d0 => exact ihD _
                | track ch =>
                  dsimp only
                  by_cases hAnc : vNext ∈ [vUp, vPin]
                  · simp only [hAnc, ↓reduceIte]; exact ihD _
                  · have hNeU : vNext ≠ vUp := fun h => hAnc (by simp [h])
                    have hNeP : vNext ≠ vPin := fun h => hAnc (by simp [h])
                    simp only [hAnc, ↓reduceIte, ← hNodes vNext]
                    cases hNN : M1.nodeState vNext with
                    | none => exact ihD _
                    | some nstN =>
                      dsimp only
                      obtain ⟨hScN, _, _⟩ := hAgreeOut vNext nstN hNeP hNeU hNN
                      rw [← hScN]
                      cases M1.scopeState nstN.expScope with
                      | none => exact ihD _
                      | some sstN =>
                        dsimp only
                        cases mapLookup ch sstN.chanCursor with
                        | none => exact ihD _
                        | some tN =>
                          dsimp only
                          by_cases hVis : (vNext, tN) ∈ visAcc
                          · simp only [hVis, ↓reduceIte]; exact ihD _
                          · simp only [hVis, ↓reduceIte]
                            have hRec := resExpKey_agree_outside_ancestors cfg M1 M2 caller chain? k
                              hNodes F0 vNext tN (vNext :: [vUp, vPin]) ((vNext, tN) :: visAcc)
                              (fun n0 hn0 => hAgreeOut vNext n0 hNeP hNeU hn0)
                              (fun w nW hwNot =>
                                hAgreeOut w nW
                                  (fun hwp => hwNot (by simp [hwp]))
                                  (fun hwu => hwNot (by simp [hwu])))
                            rw [hRec]
                            exact ihD _
                | pinSnap t0 =>
                  dsimp only
                  by_cases hAnc : vNext ∈ [vUp, vPin]
                  · simp only [hAnc, ↓reduceIte]; exact ihD _
                  · have hNeU : vNext ≠ vUp := fun h => hAnc (by simp [h])
                    have hNeP : vNext ≠ vPin := fun h => hAnc (by simp [h])
                    simp only [hAnc, ↓reduceIte, ← hNodes vNext]
                    cases hNN : M1.nodeState vNext with
                    | none => exact ihD _
                    | some nstN =>
                      dsimp only
                      obtain ⟨hScN, _, _⟩ := hAgreeOut vNext nstN hNeP hNeU hNN
                      rw [← hScN]
                      cases M1.scopeState nstN.expScope with
                      | none => exact ihD _
                      | some sstN =>
                        dsimp only
                        by_cases hEp : decide (t0 ≤ sstN.scopeEpoch) = true
                        · simp only [hEp, ↓reduceIte]
                          by_cases hVis : (vNext, t0) ∈ visAcc
                          · simp only [hVis, ↓reduceIte]; exact ihD _
                          · simp only [hVis, ↓reduceIte]
                            have hRec := resExpKey_agree_outside_ancestors cfg M1 M2 caller chain? k
                              hNodes F0 vNext t0 (vNext :: [vUp, vPin]) ((vNext, t0) :: visAcc)
                              (fun n0 hn0 => hAgreeOut vNext n0 hNeP hNeU hn0)
                              (fun w nW hwNot =>
                                hAgreeOut w nW
                                  (fun hwp => hwNot (by simp [hwp]))
                                  (fun hwu => hwNot (by simp [hwu])))
                            rw [hRec]
                            exact ihD _
                        · simp only [hEp]; exact ihD _
        exact congrArg (finishResExpKey snap1.ov snap1.anchoredClosure k eMinUp visInit)
          (hFoldOut snap1.deps (none, [], visInit))

/-- `M31` (`Safe_PinnedPrefixInvariance`):
    (a) Future-pin rejection, no-clamping on `PinSnap`, & `PinKeyDigest` exactness:
        1. `execCoreOp ... (.opSetDeps v newDeps)` returns `none` whenever any `(vUp, .pinSnap t0) ∈ newDeps`
           has `t0 > sstUp.scopeEpoch`;
        2. `resExpKey` at `(v, t)` returns `(none, [], visited)` whenever `t > sst.scopeEpoch` or
           `mapLookup t sst.expSnaps = none` (never clamping to live `scopeEpoch`), and on an upstream edge
           `[(vUp, .pinSnap t0)]` with `t0 > sstUp.scopeEpoch` returns `(none, [], visited)`;
        3. `resExpKey` on `[(vUp, .pinKeyDigest k0 d0)]` with `k ≠ k0` returns `(none, [], visited)`;
    (b) Snapshot persistence & export-epoch `PinSnap(t1)` invariance under post-`t1` upstream mutations:
        1. `bumpScopeEpoch` writes solely at `sstUp.scopeEpoch + 1 > t1`, preserving `mapLookup t1 expSnaps`
           across arbitrary post-`t1` `evSetOverlay`, `evUnoverride`, `evSetDeps`, `evPublishChannel`,
           `evStoreArtifact`, `evCommitPromo`, and `evManagePolicy` mutations on `vUp`;
        2. For `vPin` whose export snapshot `snapPin` at `sstPin.scopeEpoch` has `k` unset/`.inherit` and
           `snapPin.deps = [(vUp, .pinSnap t1)]` (`vUp ≠ vPin`), across ANY two materialized states `M1`, `M2`
           agreeing on `nodeState`, `sstPin`, `checkScopeRead`/`callerRootPrincipal` on consulted export scopes,
           and `mapLookup t1 sstUp_i.expSnaps = some snap1` (`t1 ≤ sstUp_i.scopeEpoch`), where EITHER `k` is
           locally decided at `snap1` (`.suppress` or `.localValue d` with `ew ≥ eMinUp`), OR `snap1.deps`
           contains only `.pinKeyDigest` edges (`snap1.deps = []` included!), OR `M1` and `M2` agree on export
           scopes of nodes outside `{vPin, vUp}`,
           `resolve cfg M1 caller chain? nstPin.expScope k = resolve cfg M2 caller chain? nstPin.expScope k` —
           even if `M2` arbitrarily mutates `sstUp.ov`, `sstUp.deps`, and `sstUp.chanCursor` at epochs `> t1`! -/
/- @tracks M31 -> [C1, C2, C3, P5, P9, P15, P16, P17, P18, P19] -/
theorem Safe_PinnedPrefixInvariance :
    -- (a.1) Future-pin rejection in `opSetDeps`
    (∀ (s : State) (caller : ActorId) (rootPrin : PrincipalId)
        (chain? : Option (List DelegationId)) (capAtScope : ScopeId → Option CapMask)
        (isDirectHuman : Bool) (scopeRecNode? : Option NodeId) (reactiveTaint? : Option ScopeId)
        (hopOrigin : HopOrigin) (v vUp : NodeId) (t0 : Nat)
        (newDeps : List (NodeId × DepEdgeMode)) (nstUp : NodeLocalState) (sstUp : ScopeLocalState),
      (vUp, .pinSnap t0) ∈ newDeps →
      s.mat.nodeState vUp = some nstUp →
      s.mat.scopeState nstUp.expScope = some sstUp →
      t0 > sstUp.scopeEpoch →
      execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint?
        hopOrigin (.opSetDeps v newDeps) = none) ∧
    -- (a.2) No clamping on missing/future snapshot in `resExpKey`
    (∀ (cfg : Config) (M : MatState) (caller : ActorId) (chain? : Option (List DelegationId))
        (k : SymbolKey) (fuel' : Nat) (v : NodeId) (t : Nat)
        (ancestors : List NodeId) (visited : List (NodeId × Nat))
        (nst : NodeLocalState) (sst : ScopeLocalState),
      M.nodeState v = some nst →
      M.scopeState nst.expScope = some sst →
      (t > sst.scopeEpoch ∨ mapLookup t sst.expSnaps = none) →
      resExpKey cfg M caller chain? k (fuel' + 1) v t ancestors visited = (none, [], visited)) ∧
    -- (a.3) `PinKeyDigest` exactness when `k ≠ k0`
    (∀ (cfg : Config) (M : MatState) (caller : ActorId) (chain? : Option (List DelegationId))
        (k k0 : SymbolKey) (d0 : Digest) (fuel' : Nat) (v vUp : NodeId) (t : Nat)
        (ancestors : List NodeId) (visited : List (NodeId × Nat))
        (nst : NodeLocalState) (sst : ScopeLocalState) (snap : ExpSnapshot),
      k ≠ k0 →
      M.nodeState v = some nst →
      M.scopeState nst.expScope = some sst →
      mapLookup t sst.expSnaps = some snap →
      (mapLookup k snap.ov = none ∨ ∃ ew, mapLookup k snap.ov = some (.inherit, ew)) →
      snap.deps = [(vUp, .pinKeyDigest k0 d0)] →
      mapLookup k snap.anchoredClosure = none →
      resExpKey cfg M caller chain? k (fuel' + 1) v t ancestors visited = (none, [], visited)) ∧
    -- (b.1) Snapshot persistence at `t1 ≤ sstUp.scopeEpoch` across `bumpScopeEpoch`
    (∀ (sstUp : ScopeLocalState) (t1 : Nat),
      t1 ≤ sstUp.scopeEpoch →
      t1 ≤ (bumpScopeEpoch sstUp).scopeEpoch ∧
      mapLookup t1 (bumpScopeEpoch sstUp).expSnaps = mapLookup t1 sstUp.expSnaps) ∧
    -- (b.2) Export-epoch `PinSnap(t1)` invariance under arbitrary post-`t1` upstream mutations on `vUp`
    (∀ (cfg : Config) (M1 M2 : MatState) (caller : ActorId) (chain? : Option (List DelegationId))
        (k : SymbolKey) (vPin vUp : NodeId) (t1 : Nat)
        (nstPin nstUp : NodeLocalState) (sstPin sstUp1 sstUp2 : ScopeLocalState)
        (snapPin snap1 : ExpSnapshot),
      vUp ≠ vPin →
      (∀ u, M1.nodeState u = M2.nodeState u) →
      M1.nodeState vPin = some nstPin →
      M1.scopeState nstPin.expScope = some sstPin →
      M2.scopeState nstPin.expScope = some sstPin →
      sstPin.owner = vPin →
      sstPin.role = .exp →
      mapLookup sstPin.scopeEpoch sstPin.expSnaps = some snapPin →
      (mapLookup k snapPin.ov = none ∨ ∃ ew, mapLookup k snapPin.ov = some (.inherit, ew)) →
      snapPin.deps = [(vUp, .pinSnap t1)] →
      checkScopeRead cfg M1 caller chain? nstPin.expScope =
        checkScopeRead cfg M2 caller chain? nstPin.expScope →
      callerRootPrincipal cfg M1 caller chain? nstPin.expScope =
        callerRootPrincipal cfg M2 caller chain? nstPin.expScope →
      M1.nodeState vUp = some nstUp →
      M1.scopeState nstUp.expScope = some sstUp1 →
      M2.scopeState nstUp.expScope = some sstUp2 →
      t1 ≤ sstUp1.scopeEpoch →
      t1 ≤ sstUp2.scopeEpoch →
      mapLookup t1 sstUp1.expSnaps = some snap1 →
      mapLookup t1 sstUp2.expSnaps = some snap1 →
      checkScopeRead cfg M1 caller chain? nstUp.expScope =
        checkScopeRead cfg M2 caller chain? nstUp.expScope →
      callerRootPrincipal cfg M1 caller chain? nstUp.expScope =
        callerRootPrincipal cfg M2 caller chain? nstUp.expScope →
      -- Either `k` is locally decided / unreadable at `snap1`, OR `snap1.deps` is `[]` / `PinKeyDigest`-only,
      -- OR `M1` and `M2` agree on export scopes of nodes outside `{vPin, vUp}`:
      ((checkScopeRead cfg M1 caller chain? nstUp.expScope = none) ∨
       (∃ eMinUp, checkScopeRead cfg M1 caller chain? nstUp.expScope = some eMinUp ∧
         ((∃ ew, mapLookup k snap1.ov = some (.suppress, ew) ∧ ew ≥ eMinUp) ∨
          (∃ d ew, mapLookup k snap1.ov = some (.localValue d, ew) ∧ ew ≥ eMinUp))) ∨
       (∀ p ∈ snap1.deps, ∃ k0 d0, p.2 = .pinKeyDigest k0 d0) ∨
       (∀ w nstW, w ≠ vPin → w ≠ vUp → M1.nodeState w = some nstW →
         M1.scopeState nstW.expScope = M2.scopeState nstW.expScope ∧
         checkScopeRead cfg M1 caller chain? nstW.expScope =
           checkScopeRead cfg M2 caller chain? nstW.expScope ∧
         callerRootPrincipal cfg M1 caller chain? nstW.expScope =
           callerRootPrincipal cfg M2 caller chain? nstW.expScope)) →
      resolve cfg M1 caller chain? nstPin.expScope k =
        resolve cfg M2 caller chain? nstPin.expScope k) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint?
      hopOrigin v vUp t0 newDeps nstUp sstUp hMem hNUp hSUp hGt
    unfold execCoreOp; dsimp only
    cases s.mat.nodeState v with
    | none => rfl
    | some nst =>
      dsimp only
      cases s.mat.scopeState nst.expScope with
      | none => simp
      | some sstExp =>
        cases capAtScope nst.expScope with
        | none => simp
        | some cEff =>
          dsimp only
          apply ite_none_left_eq_none
          split
          · next hAllTrue =>
            exfalso
            have hx := (List.all_eq_true.mp hAllTrue) (vUp, .pinSnap t0) hMem
            simp only [hNUp, hSUp, decide_eq_true_eq] at hx
            omega
          · rfl
  · intro cfg M caller chain? k fuel' v t ancestors visited nst sst hN hS hBad
    unfold resExpKey
    simp only [hN, hS]
    cases hBad with
    | inl hGt =>
      have hGtT : decide (t > sst.scopeEpoch) = true := decide_eq_true hGt
      simp [hGtT]
    | inr hNone =>
      split
      · rfl
      · rw [hNone]
        cases checkScopeRead cfg M caller chain? nst.expScope <;>
        cases callerRootPrincipal cfg M caller chain? nst.expScope <;>
        rfl
  · intro cfg M caller chain? k k0 d0 fuel' v vUp t ancestors visited nst sst snap
      hNe hN hS hSn hOv hDeps hAnc
    unfold resExpKey
    simp only [hN, hS]
    split
    · rfl
    · rw [hSn]
      cases checkScopeRead cfg M caller chain? nst.expScope with
      | none => rfl
      | some eMin =>
        cases callerRootPrincipal cfg M caller chain? nst.expScope with
        | none => rfl
        | some pRoot =>
          dsimp only
          rcases hOv with hN0 | ⟨ew, hE⟩
          · simp [hN0, hDeps, hNe, hAnc]
          · simp [hE, hDeps, hNe, hAnc]
  · intro sstUp t1 hLe
    exact bumpScopeEpoch_preserves_expSnaps_le sstUp hLe
  · intro cfg M1 M2 caller chain? k vPin vUp t1 nstPin nstUp sstPin sstUp1 sstUp2
      snapPin snap1 hNeUpPin hNodes hNPin1 hSPin1 hSPin2 hOwPin hRlPin hSnapPin hOvPin hDepsPin
      hCRPin hPRPin hNUp1 hSUp1 hSUp2 hLe1 hLe2 hSnap1_1 hSnap1_2 hCRUp hPRUp hCases
    have hNPin2 : M2.nodeState vPin = some nstPin := by rw [← hNodes vPin]; exact hNPin1
    have hNUp2 : M2.nodeState vUp = some nstUp := by rw [← hNodes vUp]; exact hNUp1
    unfold resolve
    rw [← hCRPin, hSPin1, hSPin2]
    cases hCRP : checkScopeRead cfg M1 caller chain? nstPin.expScope with
    | none => rfl
    | some eMinPin =>
      dsimp only
      rw [hRlPin, hOwPin]
      dsimp only
      let Fmax := max M1.activeNodes.length M2.activeNodes.length
      have hStab1 : resExpKey cfg M1 caller chain? k (M1.activeNodes.length + 1)
          vPin sstPin.scopeEpoch [vPin] [(vPin, sstPin.scopeEpoch)] =
        resExpKey cfg M1 caller chain? k (Fmax + 2)
          vPin sstPin.scopeEpoch [vPin] [(vPin, sstPin.scopeEpoch)] :=
        resExpKey_fuel_stabilizes cfg M1 caller chain? k _ _ _ _ (Nat.le_refl _)
          (by dsimp only [Fmax]; have := Nat.le_max_left M1.activeNodes.length M2.activeNodes.length; omega)
      have hStab2 : resExpKey cfg M2 caller chain? k (M2.activeNodes.length + 1)
          vPin sstPin.scopeEpoch [vPin] [(vPin, sstPin.scopeEpoch)] =
        resExpKey cfg M2 caller chain? k (Fmax + 2)
          vPin sstPin.scopeEpoch [vPin] [(vPin, sstPin.scopeEpoch)] :=
        resExpKey_fuel_stabilizes cfg M2 caller chain? k _ _ _ _ (Nat.le_refl _)
          (by dsimp only [Fmax]; have := Nat.le_max_right M1.activeNodes.length M2.activeNodes.length; omega)
      suffices hEqForAll : ∀ (F0 : Nat),
          resExpKey cfg M1 caller chain? k (F0 + 2)
            vPin sstPin.scopeEpoch [vPin] [(vPin, sstPin.scopeEpoch)] =
          resExpKey cfg M2 caller chain? k (F0 + 2)
            vPin sstPin.scopeEpoch [vPin] [(vPin, sstPin.scopeEpoch)] by
        rw [hStab1, hStab2, hEqForAll Fmax]
      intro F0
      -- Unfold top-level `resExpKey` at `(vPin, sstPin.scopeEpoch)` with fuel `(F0 + 1) + 1`
      unfold resExpKey
      have hNotGtPin : decide (sstPin.scopeEpoch > sstPin.scopeEpoch) = false :=
        decide_eq_false (by omega)
      simp only [hNPin1, hNPin2, hSPin1, hSPin2, hNotGtPin, Bool.false_eq_true, ↓reduceIte,
        ← hCRPin, hCRP, ← hPRPin, hSnapPin]
      cases hPRP : callerRootPrincipal cfg M1 caller chain? nstPin.expScope with
      | none => rfl
      | some pRootPin =>
        dsimp only
        -- Reduce solely to equality of `resExpKey` at `(vUp, t1)` with fuel `F0 + 1`!
        have hUpEq :=
          resExpKey_pinned_upstream_eq cfg M1 M2 caller chain? k F0 vPin vUp t1
            [(vUp, t1), (vPin, sstPin.scopeEpoch)]
            nstUp sstUp1 sstUp2 snap1
            hNodes hNUp1 hNUp2 hSUp1 hSUp2 hLe1 hLe2 hSnap1_1 hSnap1_2 hCRUp hPRUp hCases
        have hUpNotInAnc : vUp ∉ [vPin] := by simp [hNeUpPin]
        have hLe1T : decide (t1 ≤ sstUp1.scopeEpoch) = true := decide_eq_true hLe1
        have hLe2T : decide (t1 ≤ sstUp2.scopeEpoch) = true := decide_eq_true hLe2
        have hPairNotVis : (vUp, t1) ∉ [(vPin, sstPin.scopeEpoch)] := by simp [hNeUpPin]
        rcases hOvPin with hN0 | ⟨ew, hE⟩
        · simp only [hN0, hDepsPin, List.foldl_cons, List.foldl_nil,
            hUpNotInAnc, ↓reduceIte, hNUp1, hNUp2, hSUp1, hSUp2, hLe1T, hLe2T,
            hPairNotVis, hUpEq]
        · simp only [hE, hDepsPin, List.foldl_cons, List.foldl_nil,
            hUpNotInAnc, ↓reduceIte, hNUp1, hNUp2, hSUp1, hSUp2, hLe1T, hLe2T,
            hPairNotVis, hUpEq]

/-! ### Scope-Separated Un-Override (`Safe_UnoverrideRestoresUpstream`) -/

/-- `M31` (`Safe_UnoverrideRestoresUpstream`):
    (a) `applyLocal` on `.evUnoverride ℓ σ k` sets `mapLookup k sst'.ov = some (.inherit, sst.scopeEpoch + 1)`
        (and updates `expSnaps` at `sst.scopeEpoch + 1` when `sst.role = .exp`) while preserving
        `mapLookup kOther sst'.ov = mapLookup kOther sst.ov` for every `kOther ≠ k` (so any suppressed key
        `kSup ≠ k` remains `.suppress`);
    (b) In `resolve`, once `mapLookup k sst'.ov = some (.inherit, ew)` on a private scope `σ`
        (`sst'.role = .priv`), `k` immediately falls through to upstream export resolution on `nst.expScope`
        while every suppressed sibling key `kSup ≠ k` (`mapLookup kSup sst'.ov = some (.suppress, ewSup)`
        with `ewSup ≥ eMin`) continues returning `(none, [])`. -/
/- @tracks M31 -> [C1, C2, C3, P5, P9, P15, P16, P17, P18, P19] -/
theorem Safe_UnoverrideRestoresUpstream :
    -- (a) Exact overlay cell update & sibling key preservation under `.evUnoverride`
    (∀ (cfg : Config) (ℓ : LogId) (st : StreamState) (σ : ScopeId) (k : SymbolKey)
        (sst : ScopeLocalState),
      mapLookup σ st.scopes = some sst →
      ∃ sst',
        mapLookup σ (applyLocal cfg ℓ st (.evUnoverride ℓ σ k)).scopes = some sst' ∧
        sst'.scopeEpoch = sst.scopeEpoch + 1 ∧
        mapLookup k sst'.ov = some (.inherit, sst.scopeEpoch + 1) ∧
        (∀ kOther, kOther ≠ k → mapLookup kOther sst'.ov = mapLookup kOther sst.ov) ∧
        (sst.role = .exp →
          ∃ snap',
            mapLookup sst'.scopeEpoch sst'.expSnaps = some snap' ∧
            mapLookup k snap'.ov = some (.inherit, sst.scopeEpoch + 1) ∧
            (∀ kOther, kOther ≠ k → mapLookup kOther snap'.ov = mapLookup kOther sst.ov))) ∧
    -- (b) Immediate upstream fall-through for `k` & preserved suppression for `kSup ≠ k` in `resolve`
    (∀ (cfg : Config) (M : MatState) (caller : ActorId) (chain? : Option (List DelegationId))
        (σ : ScopeId) (k : SymbolKey) (sst' : ScopeLocalState) (nst : NodeLocalState)
        (sstExp : ScopeLocalState) (eMin ew : Nat),
      checkScopeRead cfg M caller chain? σ = some eMin →
      M.scopeState σ = some sst' →
      sst'.role = .priv →
      M.nodeState sst'.owner = some nst →
      M.scopeState nst.expScope = some sstExp →
      mapLookup k sst'.ov = some (.inherit, ew) →
      resolve cfg M caller chain? σ k =
        (let (res, diags, _) :=
          resExpKey cfg M caller chain? k (M.activeNodes.length + 1)
            sst'.owner sstExp.scopeEpoch [sst'.owner] [(sst'.owner, sstExp.scopeEpoch)]
         (res, diags)) ∧
      (∀ kSup ewSup, mapLookup kSup sst'.ov = some (.suppress, ewSup) → ewSup ≥ eMin →
        resolve cfg M caller chain? σ kSup = (none, []))) := by
  refine ⟨?_, ?_⟩
  · intro cfg ℓ st σ k sst hLook
    unfold applyLocal
    have hBne : (eventStream (.evUnoverride ℓ σ k) != ℓ) = false := bne_self_eq_false ℓ
    simp only [hBne, Bool.false_eq_true, ↓reduceIte, hLook]
    let sst1 := bumpScopeEpoch { sst with ov := mapSet k (.inherit, sst.scopeEpoch + 1) sst.ov }
    refine ⟨sst1, mapLookup_set_self σ sst1 st.scopes, ?_, ?_, ?_, ?_⟩
    · dsimp only [sst1]; unfold bumpScopeEpoch
      by_cases hR : (sst.role == .exp) = true <;> simp [hR]
    · dsimp only [sst1]; unfold bumpScopeEpoch
      by_cases hR : (sst.role == .exp) = true <;> simp [hR, mapLookup_set_self]
    · intro kOther hNe
      dsimp only [sst1]; unfold bumpScopeEpoch
      by_cases hR : (sst.role == .exp) = true <;> simp [hR, mapLookup_set_ne hNe]
    · intro hRoleExp
      dsimp only [sst1]; unfold bumpScopeEpoch
      simp only [hRoleExp, beq_self_eq_true, ↓reduceIte, mapLookup_set_self]
      refine ⟨_, rfl, mapLookup_set_self k _ sst.ov, ?_⟩
      intro kOther hNe
      exact mapLookup_set_ne hNe _ sst.ov
  · intro cfg M caller chain? σ k sst' nst sstExp eMin ew hCR hSc hRl hN hSE hOvK
    constructor
    · unfold resolve
      simp [hCR, hSc, hRl, hOvK, hN, hSE]
    · intro kSup ewSup hOvSup hGe
      unfold resolve
      have hGeT : decide (ewSup ≥ eMin) = true := decide_eq_true hGe
      simp [hCR, hSc, hRl, hOvSup, hGeT]

/-! ### `M31` Reachability Witnesses (`H10` & `H7`) -/

/-- `M31` (`Reach_ConcurrentCycleCutWithDiagnostic`):
    Non-vacuous `Steps` reachability witness deduced from `Falsify.H10_verified`, verifying:
    - Concurrent lock-free formation of 4-node cycle `v3 -> v2 -> v1 -> v3` (with fallback edge `v1 -> v0`),
    - Deterministic cycle-cutting resolution on `v3`: `kMid` resolves to `some dMid`, `kBase` traverses
      the cycle cut with `[.backEdge v1 v3]` and resolves to `some dBase` in `v0`, and `kUnbound` terminates
      with `(none, [.backEdge v1 v3])`,
    - `evalSelfKnowledge` reports `CycleDiag.backEdge v1 v3`,
    - Start-scope `OwnerOnly` gate on `sExpSecret` returns `(none, [])` for `resolve` and `none` for
      `evalSelfKnowledge` to unauthorized caller `pRogue` (zero diagnostic leak). -/
/- @tracks M31 -> [C1, C2, C3, P5, P9, P15, P16, P17, P18, P19] -/
theorem Reach_ConcurrentCycleCutWithDiagnostic :
    ∃ (trace : List Label) (s1 : State),
      let v1 : NodeId := ⟨20⟩
      let v3 : NodeId := ⟨40⟩
      let sExp3 : ScopeId := ⟨402⟩
      let sExpSecret : ScopeId := ⟨502⟩
      let kBase : SymbolKey := ⟨1⟩
      let kMid : SymbolKey := ⟨2⟩
      let kUnbound : SymbolKey := ⟨3⟩
      let artBase : Artifact :=
        { kind := .operator, author := Falsify.pM1, reqPrims := [uPure],
          declCaps := CapMask.bot, depRefs := [], payload := .valNat 10 }
      let artMid : Artifact :=
        { kind := .operator, author := Falsify.pU2, reqPrims := [uPure],
          declCaps := CapMask.bot, depRefs := [], payload := .valNat 20 }
      Steps (initState Falsify.baseConfig) trace s1 ∧
      Reachable Falsify.baseConfig s1 ∧
      (resolve s1.cfg s1.mat (.root Falsify.pU3) none sExp3 kMid).1 = some (artifactDigest artMid) ∧
      resolve s1.cfg s1.mat (.root Falsify.pU3) none sExp3 kBase =
        (some (artifactDigest artBase), [.backEdge v1 v3]) ∧
      resolve s1.cfg s1.mat (.root Falsify.pU3) none sExp3 kUnbound =
        (none, [.backEdge v1 v3]) ∧
      (∃ rep, evalSelfKnowledge s1 (.root Falsify.pU3) none sExp3 = some rep ∧
        CycleDiag.backEdge v1 v3 ∈ rep.cycleDiagnostics) ∧
      resolve s1.cfg s1.mat (.root Falsify.pRogue) none sExpSecret kBase = (none, []) ∧
      evalSelfKnowledge s1 (.root Falsify.pRogue) none sExpSecret = none := by
  have h10 := Falsify.H10_verified
  unfold Falsify.checkH10 at h10
  have hRes : _ = some true := beq_iff_eq.mp h10
  obtain ⟨s1, hs1, hPure⟩ := option_bind_eq_some hRes
  injection hPure with hFlags
  simp only [Bool.and_eq_true, beq_iff_eq, Option.isNone_iff_eq_none] at hFlags
  rcases hFlags with ⟨⟨⟨⟨⟨⟨⟨hMid, hBase⟩, hDiagBase⟩, hUnb⟩, hDiagUnb⟩, hSk⟩, hStrRes⟩, hStrSk⟩
  obtain ⟨trace, hSteps⟩ := applyBootSteps_to_Steps hs1
  have hBasePair : resolve s1.cfg s1.mat (.root Falsify.pU3) none ⟨402⟩ ⟨1⟩ =
      (some (artifactDigest { kind := .operator, author := Falsify.pM1, reqPrims := [uPure],
                              declCaps := CapMask.bot, depRefs := [], payload := .valNat 10 }),
       [.backEdge ⟨20⟩ ⟨40⟩]) :=
    Prod.ext hBase hDiagBase
  have hUnbPair : resolve s1.cfg s1.mat (.root Falsify.pU3) none ⟨402⟩ ⟨3⟩ =
      (none, [.backEdge ⟨20⟩ ⟨40⟩]) :=
    Prod.ext hUnb hDiagUnb
  have hSkWit : ∃ rep, evalSelfKnowledge s1 (.root Falsify.pU3) none ⟨402⟩ = some rep ∧
      CycleDiag.backEdge ⟨20⟩ ⟨40⟩ ∈ rep.cycleDiagnostics := by
    cases hSK : evalSelfKnowledge s1 (.root Falsify.pU3) none ⟨402⟩ with
    | none => rw [hSK] at hSk; simp at hSk
    | some rep =>
      rw [hSK] at hSk; dsimp only at hSk
      exact ⟨rep, rfl, of_decide_eq_true hSk⟩
  exact ⟨trace, s1, hSteps, ⟨baseConfig_valid, trace, hSteps⟩,
    hMid, hBasePair, hUnbPair, hSkWit, hStrRes, hStrSk⟩

/-- `M31` (`Reach_LiveVsPinnedAndUnoverride`):
    Non-vacuous `Steps` reachability witness deduced from `Falsify.H7_verified`, verifying:
    - Refusal of future `PinSnap (t1 + 999)` in `opSetDeps` (`= none`),
    - Private/export isolation (`pU3` sees live `dV2` on `sExpWork` and `(none, _)` on `sPrivWork`,
      while owner `pU2` sees private `dDraft` on `kConv` and suppressed `none` on `kHelp`),
    - `PinSnap t1` stability vs. `Track chStable` advancement when `:stable` cursor advances `t1 -> t2`,
    - `opUnoverride sPrivWork kConv` immediately restoring live upstream `dV2` while `kHelp` stays suppressed. -/
/- @tracks M31 -> [C1, C2, C3, P5, P9, P15, P16, P17, P18, P19] -/
theorem Reach_LiveVsPinnedAndUnoverride :
    ∃ (tr2 tr3 : List Label) (s2 s3 s4 s5 : State) (t1 t2 : Nat),
      let vPin : NodeId := ⟨20⟩
      let sExpPin : ScopeId := ⟨202⟩
      let sExpChan : ScopeId := ⟨302⟩
      let sPrivWork : ScopeId := ⟨401⟩
      let sExpWork : ScopeId := ⟨402⟩
      let kConv : SymbolKey := ⟨1⟩
      let kHelp : SymbolKey := ⟨2⟩
      let chStable : ChannelId := ⟨1⟩
      let dV1 := artifactDigest
        { kind := .operator, author := Falsify.pM1, reqPrims := [uPure],
          declCaps := CapMask.bot, depRefs := [], payload := .valNat 1 }
      let dV2 := artifactDigest
        { kind := .operator, author := Falsify.pM1, reqPrims := [uPure],
          declCaps := CapMask.bot, depRefs := [], payload := .valNat 2 }
      let dDraft := artifactDigest
        { kind := .operator, author := Falsify.pU2, reqPrims := [uPure],
          declCaps := CapMask.bot, depRefs := [], payload := .valNat 4 }
      Steps (initState Falsify.baseConfig) tr2 s2 ∧
      -- 1. Future pin rejected
      step s2 (Falsify.mkBootLbl s2 Falsify.pU2 Falsify.skU2Boot
        (.opSetDeps vPin [(v0, .pinSnap (t1 + 999))])) = none ∧
      -- 2. Private/export isolation & initial pin/channel parity at `s3`
      Steps s2 tr3 s3 ∧
      (resolve s3.cfg s3.mat (.root Falsify.pU3) none sExpWork kConv).1 = some dV2 ∧
      (resolve s3.cfg s3.mat (.root Falsify.pU3) none sPrivWork kConv).1 = none ∧
      (resolve s3.cfg s3.mat (.root Falsify.pU2) none sPrivWork kConv).1 = some dDraft ∧
      (resolve s3.cfg s3.mat (.root Falsify.pU2) none sPrivWork kHelp).1 = none ∧
      (resolve s3.cfg s3.mat (.root Falsify.pU2) none sExpPin kConv).1 = some dV1 ∧
      (resolve s3.cfg s3.mat (.root Falsify.pU2) none sExpChan kConv).1 = some dV1 ∧
      -- 3. Channel cursor advance `t1 -> t2` moves `sExpChan` to `dV2` while `sExpPin` stays at `dV1`
      step s3 (Falsify.mkBootLbl s3 Falsify.pM1 Falsify.skM1Boot
        (.opPublishChannel v0 chStable t2)) = some s4 ∧
      (resolve s4.cfg s4.mat (.root Falsify.pU2) none sExpChan kConv).1 = some dV2 ∧
      (resolve s4.cfg s4.mat (.root Falsify.pU2) none sExpPin kConv).1 = some dV1 ∧
      -- 4. `opUnoverride` restores `kConv -> dV2` while `kHelp` stays suppressed
      step s4 (Falsify.mkBootLbl s4 Falsify.pU2 Falsify.skU2Boot
        (.opUnoverride sPrivWork kConv)) = some s5 ∧
      Reachable Falsify.baseConfig s5 ∧
      (resolve s5.cfg s5.mat (.root Falsify.pU2) none sPrivWork kConv).1 = some dV2 ∧
      (resolve s5.cfg s5.mat (.root Falsify.pU2) none sPrivWork kHelp).1 = none := by
  have h7 := Falsify.H7_verified
  unfold Falsify.checkH7 at h7
  have hRes : _ = some true := beq_iff_eq.mp h7
  obtain ⟨s1, hs1, hRest1⟩ := option_bind_eq_some hRes
  obtain ⟨s2, hs2, hRest2⟩ := option_bind_eq_some hRest1
  obtain ⟨s3, hs3, hRest3⟩ := option_bind_eq_some hRest2
  obtain ⟨s4, hs4, hRest4⟩ := option_bind_eq_some hRest3
  obtain ⟨s5, hs5, hPure⟩ := option_bind_eq_some hRest4
  injection hPure with hFlags
  simp only [Bool.and_eq_true, beq_iff_eq, Option.isNone_iff_eq_none] at hFlags
  rcases hFlags with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hFutPin, hExtLive⟩, hExtPriv⟩, hOwnDraft⟩,
    hOwnSup⟩, hPinV1⟩, hChanV1⟩, hChanV2⟩, hPinStillV1⟩, hUnovV2⟩, hHelpSup⟩
  obtain ⟨tr1, hSteps1⟩ := applyBootSteps_to_Steps hs1
  obtain ⟨tr12, hSteps12⟩ := applyBootSteps_to_Steps hs2
  obtain ⟨tr23, hSteps23⟩ := applyBootSteps_to_Steps hs3
  have hSteps02 := Steps_append hSteps1 hSteps12
  have hSteps03 := Steps_append hSteps02 hSteps23
  have hSteps05 := Steps_append hSteps03 (Steps.cons hs4 (Steps.cons hs5 (Steps.nil s5)))
  let t1 := match s1.mat.scopeState Falsify.v0Exp with | some sst => sst.scopeEpoch | none => 0
  let t2 := match s3.mat.scopeState Falsify.v0Exp with | some sst => sst.scopeEpoch | none => 0
  exact ⟨_, tr23, s2, s3, s4, s5, t1, t2,
    hSteps02, hFutPin, hSteps23, hExtLive, hExtPriv, hOwnDraft, hOwnSup, hPinV1, hChanV1,
    hs4, hChanV2, hPinStillV1, hs5, ⟨baseConfig_valid, _, hSteps05⟩, hUnovV2, hHelpSup⟩

/-! ## 5. Gate G1 Round-2 Strengthening (`CE9` & `CE10`): Universal `evalChain` Requirement on
    Delegated/Reactive Steps & Unbounded `m`-Hop Ancestor Defensive Revocation Completeness -/

private theorem execCoreOp_agent_requires_capAtScope
    {s : State} {a : AgentId} {rootPrin : PrincipalId} {chain? : Option (List DelegationId)}
    {capAtScope : ScopeId → Option CapMask} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {op : CoreOp} {evs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s (.agent a) rootPrin chain? capAtScope false none
      reactiveTaint? hopOrigin op = some (evs, extra)) :
    (∃ σ, (capAtScope σ).isSome = true) ∧
    (∀ aChild fSub, op = .opSplitFuelToSubAgent aChild fSub → reactiveTaint? = none) := by
  refine ⟨?_, ?_⟩
  · cases op with
    | opUpdateAuthBinding _ => simp [execCoreOp] at hExec
    | opRecoverPrincipal _ _ => simp [execCoreOp] at hExec
    | opRegisterAgent _ _ => simp [execCoreOp] at hExec
    | opAllocateFuel _ _ => simp [execCoreOp] at hExec
    | opCreateNode _ _ _ _ _ _ _ _ _ _ => simp [execCoreOp] at hExec
    | opRotateRecoveryAnchors _ _ _ => simp [execCoreOp] at hExec
    | opRecoverNode _ _ _ => simp [execCoreOp] at hExec
    | opRevokeDelegation _ _ => simp [execCoreOp] at hExec
    | opClarifyInbound _ _ _ _ _ => simp [execCoreOp] at hExec
    | opApprovePromotion _ _ _ => simp [execCoreOp] at hExec
    | opSplitFuelToSubAgent aChild fSub =>
      unfold execCoreOp at hExec; dsimp only at hExec
      obtain ⟨hCond, _⟩ := ite_some_none_eq_some hExec
      simp only [Bool.and_eq_true, List.any_eq_true] at hCond
      obtain ⟨σ, _, hSome⟩ := hCond.2
      exact ⟨σ, hSome⟩
    | opEndInvoke invId =>
      unfold execCoreOp at hExec; dsimp only at hExec
      cases hOF : s.mat.findOpenFrame invId with
      | none => simp [hOF] at hExec
      | some tr =>
        rcases tr with ⟨_, σHost, _⟩
        simp only [hOF] at hExec
        obtain ⟨hCond, _⟩ := ite_some_none_eq_some hExec
        simp only [Bool.and_eq_true] at hCond
        exact ⟨σHost, hCond.1.1⟩
    | opCreateDelegation spec =>
      unfold execCoreOp at hExec; dsimp only at hExec
      obtain ⟨hG1, hExec⟩ := ite_none_eq_some hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      simp only [Bool.or_eq_false_iff] at hG1
      cases hEntries : spec.scopeCapMap with
      | nil => rw [hEntries] at hG1; simp [List.isEmpty] at hG1
      | cons hd tl =>
        rcases hd with ⟨σ0, m0, hm0⟩
        rw [hEntries] at hExec
        cases hSl : foldCreateDelegationSlices s.cfg s.mat (.agent a) capAtScope reactiveTaint?
            spec.id ((σ0, m0, hm0) :: tl) with
        | none => rw [hSl] at hExec; simp at hExec
        | some _ =>
          unfold foldCreateDelegationSlices at hSl; rw [List.foldr_cons] at hSl
          unfold stepCreateDelegationSlice at hSl; dsimp only at hSl
          cases hCC0 : capAtScope σ0 with
          | some _ => exact ⟨σ0, by simp [hCC0]⟩
          | none =>
            cases hRec : List.foldr (stepCreateDelegationSlice s.cfg s.mat (.agent a) capAtScope reactiveTaint? spec.id) (some ([], [])) tl with
            | none => simp [hCC0] at hSl
            | some pRec =>
              rcases pRec with ⟨_, _⟩
              cases hSc0 : s.mat.scopeState σ0 <;> simp [hSc0, hCC0] at hSl
    | opWriteData σ _ _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      cases h1 : s.mat.scopeState σ <;> cases h2 : capAtScope σ <;>
        simp only [h1, h2] at hExec <;> try contradiction
      exact ⟨σ, by simp [h2]⟩
    | opStoreArtifact σ _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      cases h1 : s.mat.scopeState σ <;> cases h2 : capAtScope σ <;>
        simp only [h1, h2] at hExec <;> try contradiction
      exact ⟨σ, by simp [h2]⟩
    | opSetOverlay σ _ _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      cases h1 : s.mat.scopeState σ <;> cases h2 : capAtScope σ <;>
        simp only [h1, h2] at hExec <;> try contradiction
      exact ⟨σ, by simp [h2]⟩
    | opUnoverride σ _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      cases h1 : s.mat.scopeState σ <;> cases h2 : capAtScope σ <;>
        simp only [h1, h2] at hExec <;> try contradiction
      exact ⟨σ, by simp [h2]⟩
    | opPublishChannel v _ _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      cases hN : s.mat.nodeState v with
      | none => simp [hN] at hExec
      | some nst =>
        simp only [hN] at hExec
        cases h1 : s.mat.scopeState nst.expScope <;> cases h2 : capAtScope nst.expScope <;>
          simp only [h1, h2] at hExec <;> try contradiction
        exact ⟨nst.expScope, by simp [h2]⟩
    | opSetDeps v _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      cases hN : s.mat.nodeState v with
      | none => simp [hN] at hExec
      | some nst =>
        simp only [hN] at hExec
        cases h1 : s.mat.scopeState nst.expScope <;> cases h2 : capAtScope nst.expScope <;>
          simp only [h1, h2] at hExec <;> try contradiction
        exact ⟨nst.expScope, by simp [h2]⟩
    | opManagePolicy σ _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      cases h1 : s.mat.scopeState σ <;> cases h2 : capAtScope σ <;>
        simp only [h1, h2] at hExec <;> try contradiction
      exact ⟨σ, by simp [h2]⟩
    | opBeginInvoke _ σHost dArt _ _ _ _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      cases h1 : s.mat.scopeState σHost <;>
      cases h2 : capAtScope σHost <;>
      cases h3 : lookupReadableArtifact s.cfg s.mat (.agent a) chain? dArt <;>
        simp only [h1, h2, h3] at hExec <;> try contradiction
      exact ⟨σHost, by simp [h2]⟩
    | opRequestExternalIO _ σDst _ _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      cases h1 : s.mat.scopeState σDst <;> cases h2 : capAtScope σDst <;>
        simp only [h1, h2] at hExec <;> try contradiction
      exact ⟨σDst, by simp [h2]⟩
    | opSubmitInbound vTgt _ _ _ _ _ _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      cases hN : s.mat.nodeState vTgt with
      | none => simp [hN] at hExec
      | some nst =>
        simp only [hN] at hExec
        cases h1 : s.mat.scopeState nst.inbScope <;> cases h2 : capAtScope nst.inbScope <;>
          simp only [h1, h2] at hExec <;> try contradiction
        exact ⟨nst.inbScope, by simp [h2]⟩
    | opForwardInbound vMid _ _ vUp _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      cases hNM : s.mat.nodeState vMid <;> cases hNU : s.mat.nodeState vUp <;>
        simp only [hNM, hNU] at hExec <;> try contradiction
      rename_i nstM nstU
      cases h4 : capAtScope nstM.inbScope with
      | some _ => exact ⟨nstM.inbScope, by simp [h4]⟩
      | none =>
        cases h1 : s.mat.scopeState nstM.inbScope <;>
        cases h2 : s.mat.scopeState nstM.expScope <;>
        cases h3 : s.mat.scopeState nstU.inbScope <;>
        simp [h1, h2, h3, h4] at hExec
    | opTriageInbound vTgt _ _ _ _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      cases hN : s.mat.nodeState vTgt with
      | none => simp [hN] at hExec
      | some nst =>
        simp only [hN] at hExec
        cases h1 : s.mat.scopeState nst.inbScope <;> cases h2 : capAtScope nst.inbScope <;>
          simp only [h1, h2] at hExec <;> try contradiction
        exact ⟨nst.inbScope, by simp [h2]⟩
    | opProposePromotion vTgt _ _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      cases hN : s.mat.nodeState vTgt with
      | none => simp [hN] at hExec
      | some nst =>
        simp only [hN] at hExec
        cases h1 : s.mat.scopeState nst.expScope <;> cases h2 : capAtScope nst.inbScope <;>
          simp only [h1, h2] at hExec <;> try contradiction
        exact ⟨nst.inbScope, by simp [h2]⟩
    | opRecordPromoCheck vTgt _ _ _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      cases hN : s.mat.nodeState vTgt with
      | none => simp [hN] at hExec
      | some nst =>
        simp only [hN] at hExec
        cases h1 : s.mat.scopeState nst.expScope <;> cases h2 : capAtScope nst.expScope <;>
          simp only [h1, h2] at hExec <;> try contradiction
        exact ⟨nst.expScope, by simp [h2]⟩
    | opCommitPromotion vTgt _ _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      cases hN : s.mat.nodeState vTgt with
      | none => simp [hN] at hExec
      | some nst =>
        simp only [hN] at hExec
        cases h1 : s.mat.scopeState nst.expScope <;> cases h2 : capAtScope nst.expScope <;>
          simp only [h1, h2] at hExec <;> try contradiction
        exact ⟨nst.expScope, by simp [h2]⟩
    | opSubscribeWatch _ _ vWatch _ σSrc _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      cases h1 : s.mat.nodeState vWatch <;> cases h2 : s.mat.scopeState σSrc <;>
        simp only [h1, h2] at hExec <;> try contradiction
      rename_i nstW _
      cases h3 : capAtScope nstW.privScope <;> simp only [h3] at hExec <;> try contradiction
      exact ⟨nstW.privScope, by simp [h3]⟩
    | opUnsubscribeWatch σSrc _ =>
      unfold execCoreOp at hExec; dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      cases h1 : s.mat.scopeState σSrc <;> cases h2 : capAtScope σSrc <;>
        simp only [h1, h2] at hExec <;> try contradiction
      exact ⟨σSrc, by simp [h2]⟩
  · intro aChild fSub hOp
    subst hOp
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨hCond, _⟩ := ite_some_none_eq_some hExec
    simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hCond
    exact hCond.1.1.1.2

/-- Every accepted `lblDelegated` or `lblReactive` transition requires a live, causally-connected,
    unrevoked `evalChain` terminating at `last.delegatee = .agent a` on at least one active scope
    (`CE9a`/`CE9b` closure across ALL 30 `CoreOp` constructors), and reactive `opSplitFuelToSubAgent`
    is strictly refused unless the watch source scope is public (`Visibility.isPublic sstSrc.vis = true`). -/
/- @tracks M30 -> [C2, C3, P6, P8, P15, P27, P28, P29] -/
theorem Safe_DelegatedAndReactiveRequireValidEvalChain :
    (∀ {s s' : State} {a : AgentId} {chain : List DelegationId} {sess : AgentProof} {op : CoreOp},
      step s (.lblDelegated a chain sess op) = some s' →
      ∃ σ p0 cEff eMin, evalChain s.cfg s.mat (.agent a) chain σ = some (p0, cEff, eMin)) ∧
    (∀ {s s' : State} {evId : WatchId} {a : AgentId} {chainAct : List DelegationId}
       {sess : AgentProof} {rop : CoreOp},
      step s (.lblReactive evId a chainAct sess rop) = some s' →
      (∃ σ pWatch cEff eMin, evalChain s.cfg s.mat (.agent a) chainAct σ = some (pWatch, cEff, eMin)) ∧
      (∀ aChild fSub, rop = .opSplitFuelToSubAgent aChild fSub →
        ∃ sstSrc, s.mat.scopeState evId.srcScope = some sstSrc ∧ Visibility.isPublic sstSrc.vis = true)) := by
  constructor
  · intro s s' a chain sess op hStep
    unfold step at hStep; dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hSt : mapLookup (agentLog a) s.mat.streams <;> simp only [hSt] at hStep <;> try contradiction
    rename_i stAg
    cases hAst : mapLookup a stAg.agents <;> simp only [hAst] at hStep <;> try contradiction
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases chain with
    | nil => simp at hStep
    | cons firstId restChain =>
      dsimp only at hStep
      cases hFC : s.mat.findLinkCore firstId <;> simp only [hFC] at hStep <;> try contradiction
      rename_i fc
      cases hDel : fc.delegator <;> simp only [hDel] at hStep <;> try contradiction
      rename_i p0
      cases hLcs : collectActiveLinkCores s.cfg s.mat (firstId :: restChain) <;>
      cases hEx : execCoreOp s (.agent a) p0 (some (firstId :: restChain))
        (chainRootCapFn s.cfg s.mat a p0 (firstId :: restChain)) false none none .directOrDelegated op <;>
      simp only [hLcs, hEx] at hStep <;> try contradiction
      obtain ⟨⟨σ, hCapSome⟩, _⟩ := execCoreOp_agent_requires_capAtScope hEx
      unfold chainRootCapFn at hCapSome
      cases hEC : evalChain s.cfg s.mat (.agent a) (firstId :: restChain) σ with
      | none => rw [hEC] at hCapSome; simp at hCapSome
      | some tri =>
        rcases tri with ⟨pRoot, cEff, eMin⟩
        rw [hEC] at hCapSome; dsimp only at hCapSome
        by_cases hPEq : (pRoot == p0) = true
        · rw [beq_iff_eq.mp hPEq] at hEC
          exact ⟨σ, p0, cEff, eMin, hEC⟩
        · have hPF := Bool.eq_false_iff.mpr hPEq
          simp [hPF] at hCapSome
  · intro s s' evId a chainAct sess rop hStep
    unfold step at hStep; dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hSt : mapLookup (agentLog a) s.mat.streams <;>
    cases hWE : s.mat.findWatchEvent evId <;>
    simp only [hSt, hWE] at hStep <;> try contradiction
    rename_i stAg wevTri; rcases wevTri with ⟨ℓSrc, σSrc, wev⟩
    cases hAst : mapLookup a stAg.agents <;>
    cases hSS : s.mat.scopeState σSrc <;>
    simp only [hAst, hSS] at hStep <;> try contradiction
    rename_i ast sstSrc
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hECW : evalChain s.cfg s.mat (.agent a) wev.watchChain σSrc <;>
    cases hCRW : checkScopeRead s.cfg s.mat (.agent a) (some wev.watchChain) σSrc <;>
    simp only [hECW, hCRW] at hStep <;> try contradiction
    rename_i wTri _; rcases wTri with ⟨pWatch, _, _⟩
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hLcs : collectActiveLinkCores s.cfg s.mat chainAct <;>
    cases hEx : execCoreOp s (.agent a) pWatch (some chainAct)
      (chainRootCapFn s.cfg s.mat a pWatch chainAct) false none (reactiveTaintOpt sstSrc σSrc)
      (.reactive wev.hopsRem) rop <;>
    simp only [hLcs, hEx] at hStep <;> try contradiction
    obtain ⟨⟨σ, hCapSome⟩, hSplitNoTaint⟩ := execCoreOp_agent_requires_capAtScope hEx
    refine ⟨?_, ?_⟩
    · unfold chainRootCapFn at hCapSome
      cases hECA : evalChain s.cfg s.mat (.agent a) chainAct σ with
      | none => rw [hECA] at hCapSome; simp at hCapSome
      | some tri =>
        rcases tri with ⟨pRoot, cEff, eMin⟩
        rw [hECA] at hCapSome; dsimp only at hCapSome
        by_cases hPEq : (pRoot == pWatch) = true
        · rw [beq_iff_eq.mp hPEq] at hECA
          exact ⟨σ, pWatch, cEff, eMin, hECA⟩
        · have hPF := Bool.eq_false_iff.mpr hPEq
          simp [hPF] at hCapSome
    · intro aChild fSub hOp
      have hNone := hSplitNoTaint aChild fSub hOp
      have hSigEq : σSrc = evId.srcScope := by
        unfold MatState.findWatchEvent at hWE
        cases hS0 : s.mat.scopeState evId.srcScope with
        | none => rw [hS0] at hWE; simp at hWE
        | some sst0 =>
          rw [hS0] at hWE; dsimp only at hWE
          cases hW0 : mapLookup evId sst0.watchEvents with
          | none => rw [hW0] at hWE; simp at hWE
          | some _ =>
            rw [hW0] at hWE; injection hWE with hT; injection hT with _ hP2; injection hP2 with hS _
            exact hS.symm
      subst hSigEq
      unfold reactiveTaintOpt at hNone
      cases hPub : Visibility.isPublic sstSrc.vis
      · rw [hPub] at hNone; simp at hNone
      · exact ⟨sstSrc, hSS, hPub⟩

private def removeFirstEq {α : Type} [DecidableEq α] (x : α) : List α → List α
  | [] => []
  | y :: ys => if y == x then ys else y :: removeFirstEq x ys

private theorem removeFirstEq_length {α : Type} [DecidableEq α] {x : α} :
    ∀ {ys : List α}, x ∈ ys → (removeFirstEq x ys).length + 1 = ys.length
  | [], h => by cases h
  | y :: ys, h => by
    unfold removeFirstEq
    by_cases hEq : (y == x) = true
    · simp [hEq]
    · have hF := Bool.eq_false_iff.mpr hEq
      have hNe : x ≠ y := fun hE => hEq (beq_iff_eq.mpr hE.symm)
      cases List.mem_cons.mp h with
      | inl hHead => exact False.elim (hNe hHead)
      | inr hTail =>
        simp only [hF, Bool.false_eq_true, ↓reduceIte, List.length_cons]
        have ih := removeFirstEq_length hTail
        omega

private theorem mem_removeFirstEq_of_ne {α : Type} [DecidableEq α] {x z : α} (hNe : z ≠ x) :
    ∀ {ys : List α}, z ∈ ys → z ∈ removeFirstEq x ys
  | [], h => h
  | y :: ys, h => by
    unfold removeFirstEq
    by_cases hEq : (y == x) = true
    · have hyx : y = x := beq_iff_eq.mp hEq
      simp only [hEq, ↓reduceIte]
      cases List.mem_cons.mp h with
      | inl hzy => exact False.elim (hNe (hzy.trans hyx))
      | inr hTail => exact hTail
    · have hF := Bool.eq_false_iff.mpr hEq
      simp only [hF, Bool.false_eq_true, ↓reduceIte]
      cases List.mem_cons.mp h with
      | inl hzy => subst hzy; exact List.Mem.head _
      | inr hTail => exact List.Mem.tail _ (mem_removeFirstEq_of_ne hNe hTail)

private theorem noDupList_length_le_of_subset {α : Type} [DecidableEq α] :
    ∀ (xs ys : List α), noDupList xs = true → (∀ x ∈ xs, x ∈ ys) → xs.length ≤ ys.length
  | [], _, _, _ => Nat.zero_le _
  | x :: rest, ys, hND, hSub => by
    unfold noDupList at hND
    by_cases hIn : x ∈ rest
    · simp [hIn] at hND
    · simp only [hIn] at hND
      have hx : x ∈ ys := hSub x (List.Mem.head rest)
      have hSub' : ∀ z ∈ rest, z ∈ removeFirstEq x ys := by
        intro z hz
        have hNe : z ≠ x := fun hEq => hIn (hEq ▸ hz)
        exact mem_removeFirstEq_of_ne hNe (hSub z (List.Mem.tail _ hz))
      have ih := noDupList_length_le_of_subset rest (removeFirstEq x ys) hND hSub'
      have hLen := removeFirstEq_length hx
      simp only [List.length_cons]
      omega

private def allStoredLinkIds (M : MatState) : List DelegationId :=
  M.streams.flatMap fun p =>
    p.2.agents.flatMap (fun q => q.2.heldLinks.map Prod.fst) ++
    p.2.prins.flatMap (fun q => q.2.heldLinks.map Prod.fst)

private theorem foldl_add_length_eq {α β : Type} (f : α → List β) (xs : List α) (init : Nat) :
    xs.foldl (fun acc x => acc + (f x).length) init = init + (xs.flatMap f).length := by
  induction xs generalizing init with
  | nil => simp
  | cons hd tl ih =>
    simp only [List.foldl_cons, List.flatMap_cons, List.length_append]
    rw [ih (init + (f hd).length)]
    omega

private theorem allStoredLinkIds_length_eq (M : MatState) :
    (allStoredLinkIds M).length = totalStoredLinksCount M := by
  unfold allStoredLinkIds totalStoredLinksCount
  have hStream : ∀ (p : LogId × StreamState),
      p.2.agents.foldl (fun a (_, ast) => a + ast.heldLinks.length) 0 +
      p.2.prins.foldl (fun a (_, pst) => a + pst.heldLinks.length) 0 =
      (p.2.agents.flatMap (fun q => q.2.heldLinks.map Prod.fst) ++
       p.2.prins.flatMap (fun q => q.2.heldLinks.map Prod.fst)).length := by
    intro ⟨ℓ, st⟩
    have hAg := foldl_add_length_eq (fun (q : AgentId × AgentLocalState) => q.2.heldLinks.map Prod.fst) st.agents 0
    have hPr := foldl_add_length_eq (fun (q : PrincipalId × PrinLocalState) => q.2.heldLinks.map Prod.fst) st.prins 0
    simp only [List.length_map, Nat.zero_add] at hAg hPr
    have hAg' : st.agents.foldl (fun a (_, ast) => a + ast.heldLinks.length) 0 =
        st.agents.foldl (fun a q => a + q.2.heldLinks.length) 0 := rfl
    have hPr' : st.prins.foldl (fun a (_, pst) => a + pst.heldLinks.length) 0 =
        st.prins.foldl (fun a q => a + q.2.heldLinks.length) 0 := rfl
    rw [hAg', hPr', hAg, hPr, List.length_append]
  have hMain := foldl_add_length_eq
    (fun (p : LogId × StreamState) =>
      p.2.agents.flatMap (fun q => q.2.heldLinks.map Prod.fst) ++
      p.2.prins.flatMap (fun q => q.2.heldLinks.map Prod.fst))
    M.streams 0
  simp only [Nat.zero_add] at hMain
  rw [← hMain]
  congr 1
  funext acc ⟨ℓ, st⟩
  dsimp only
  have hs := hStream (ℓ, st)
  dsimp only at hs
  omega

private theorem mapLookup_mem_fst {κ ν : Type} [DecidableEq κ] {k : κ} {v : ν} :
    ∀ {m : List (κ × ν)}, mapLookup k m = some v → k ∈ m.map Prod.fst
  | [], h => by cases h
  | (k', v') :: tl, h => by
    unfold mapLookup at h
    split at h
    · rename_i hEq
      subst hEq
      exact List.Mem.head _
    · exact List.Mem.tail _ (mapLookup_mem_fst h)

private theorem findSome_heldLinks_mem {ι α : Type} {lid : DelegationId} {lc : LinkCore}
    (proj : α → List (DelegationId × LinkCore)) :
    ∀ {xs : List (ι × α)},
      (xs.findSome? fun (_, x) => mapLookup lid (proj x)) = some lc →
      lid ∈ xs.flatMap fun q => (proj q.2).map Prod.fst
  | [], h => by simp at h
  | (i, x) :: tl, h => by
    simp only [List.findSome?_cons, List.flatMap_cons, List.mem_append] at h ⊢
    cases hLook : mapLookup lid (proj x) with
    | some _ => exact Or.inl (mapLookup_mem_fst hLook)
    | none =>
      rw [hLook] at h
      exact Or.inr (findSome_heldLinks_mem proj h)

private theorem findLinkCore_mem_allStoredLinkIds (M : MatState) {lid : DelegationId} {lc : LinkCore}
    (h : M.findLinkCore lid = some lc) : lid ∈ allStoredLinkIds M := by
  unfold MatState.findLinkCore at h
  unfold allStoredLinkIds
  suffices ∀ (ms : List (LogId × StreamState)),
      MatState.findLinkCore.go lid ms = some lc →
      lid ∈ ms.flatMap fun p =>
        p.2.agents.flatMap (fun q => q.2.heldLinks.map Prod.fst) ++
        p.2.prins.flatMap (fun q => q.2.heldLinks.map Prod.fst) by
    exact this M.streams h
  intro ms
  induction ms with
  | nil => intro h0; simp [MatState.findLinkCore.go] at h0
  | cons hd tl ih =>
    rcases hd with ⟨ℓ, st⟩
    intro h0
    unfold MatState.findLinkCore.go at h0
    simp only [List.flatMap_cons, List.mem_append]
    cases hAg : (st.agents.findSome? fun (_, ast) => mapLookup lid ast.heldLinks) with
    | some _ =>
      exact Or.inl (Or.inl (findSome_heldLinks_mem (fun (ast : AgentLocalState) => ast.heldLinks) hAg))
    | none =>
      rw [hAg] at h0; dsimp only at h0
      cases hPr : (st.prins.findSome? fun (_, pst) => mapLookup lid pst.heldLinks) with
      | some _ =>
        exact Or.inl (Or.inr (findSome_heldLinks_mem (fun (pst : PrinLocalState) => pst.heldLinks) hPr))
      | none =>
        rw [hPr] at h0; dsimp only at h0
        exact Or.inr (ih h0)

/-- Unbounded `m`-hop defensive revocation completeness (`M30` / `CE10`):
    For ANY `m`-hop delegation chain `firstId :: rest` accepted by `evalChain cfg M α (firstId :: rest) σ = some (p0, cEff, eMin)`
    (regardless of how many `LinkCore` records accumulate on a fixed number of `agentLog` streams):
    1. `(firstId :: rest).length ≤ totalStoredLinksCount M`, and
    2. For EVERY prefix `pre ++ [targetId]` of `firstId :: rest` (`firstId :: rest = pre ++ targetId :: suf`)
       and EVERY ancestor link `ancId ∈ pre ++ [targetId]` with `M.findLinkCore ancId = some lcAnc`,
       `isLinkAncestorActor M lcAnc.delegator targetId = true` (including `lcAnc.delegator = .root p0`
       at `ancId = firstId` and every intermediate sub-delegating agent `lcAnc.delegator = .agent a_k`). -/
/- @tracks M30 -> [C2, C3, P6, P8, P15, P28, P29] -/
theorem Safe_AncestorDefensiveRevokeCompleteness {cfg : Config} {M : MatState}
    {α : ActorId} {firstId : DelegationId} {rest : List DelegationId} {σ : ScopeId}
    {p0 : PrincipalId} {cEff : CapMask} {eMin : Nat}
    (hEval : evalChain cfg M α (firstId :: rest) σ = some (p0, cEff, eMin)) :
    (firstId :: rest).length ≤ totalStoredLinksCount M ∧
    (∀ pre targetId suf,
      firstId :: rest = pre ++ targetId :: suf →
      (isLinkAncestorActor M (.root p0) targetId = true) ∧
      (∀ ancId ∈ pre ++ [targetId], ∀ lcAnc,
        M.findLinkCore ancId = some lcAnc →
        isLinkAncestorActor M lcAnc.delegator targetId = true)) := by
  obtain ⟨⟨fc, hFC, hFcDel, _⟩, hAdj⟩ := evalChain_parentLink_provenance hEval
  -- Extract `noDupList` and `findLinkCore` membership for every `lid ∈ firstId :: rest`
  have hNDAndMem : noDupList (firstId :: rest) = true ∧
      ∀ lid ∈ firstId :: rest, lid ∈ allStoredLinkIds M := by
    unfold evalChain at hEval
    obtain ⟨hG, hEval⟩ := ite_none_eq_some hEval
    simp only [Bool.or_eq_false_iff, Bool.not_eq_false'] at hG
    cases hSc : M.scopeState σ with
    | none => rw [hSc] at hEval; simp at hEval
    | some sst =>
      rw [hSc] at hEval; dsimp only at hEval
      rw [hFC] at hEval; dsimp only at hEval
      rw [hFcDel] at hEval; dsimp only at hEval
      cases hChk : evalChain.checkLinks M α sst (M.clock cfg) (.root p0) true
          (rootAuthOnScope cfg M p0 σ) 0 (firstId :: rest) with
      | none => rw [hChk] at hEval; simp at hEval
      | some pair =>
        obtain ⟨_, _, hLinks⟩ := evalChain_checkLinks_attenuation M α sst (M.clock cfg)
          (.root p0) true (rootAuthOnScope cfg M p0 σ) 0 (firstId :: rest) hChk
        refine ⟨hG.2, ?_⟩
        intro lid hIn
        obtain ⟨lc, _, hLC, _⟩ := hLinks lid hIn
        exact findLinkCore_mem_allStoredLinkIds M hLC
  have hLenBound : (firstId :: rest).length ≤ totalStoredLinksCount M := by
    rw [← allStoredLinkIds_length_eq M]
    exact noDupList_length_le_of_subset (firstId :: rest) (allStoredLinkIds M)
      hNDAndMem.1 hNDAndMem.2
  -- Prove `climbLinkAncestor` reaches any `ancId ∈ pre ++ [targetId]` whenever `fuel ≥ (pre ++ [targetId]).length`
  have hClimb : ∀ (pre : List DelegationId),
      ∀ targetId suf,
        firstId :: rest = pre ++ targetId :: suf →
        ∀ ancId ∈ pre ++ [targetId], ∀ lcAnc,
          M.findLinkCore ancId = some lcAnc →
          ∀ fuel, fuel ≥ (pre ++ [targetId]).length →
          climbLinkAncestor M lcAnc.delegator fuel targetId = true := by
    apply listReverseInd
    · intro targetId suf hEq ancId hMemAnc lcAnc hLCAnc fuel hFuel
      simp only [List.nil_append, List.mem_singleton] at hMemAnc hFuel
      subst hMemAnc
      cases fuel with
      | zero => simp at hFuel
      | succ fuel' =>
        unfold climbLinkAncestor
        simp [hLCAnc]
    · intro pre0 parentId ih targetId suf hEq ancId hMemAnc lcAnc hLCAnc fuel hFuel
      have hAdjPair : firstId :: rest = pre0 ++ parentId :: targetId :: suf := by
        simpa [List.append_assoc] using hEq
      obtain ⟨lcParent, lcTarget, hLCParent, hLCTarget, _, hParentEq⟩ :=
        hAdj pre0 parentId targetId suf hAdjPair
      have hLenPre : ((pre0 ++ [parentId]) ++ [targetId]).length = (pre0 ++ [parentId]).length + 1 := by
        simp
      cases fuel with
      | zero => omega
      | succ fuel' =>
        unfold climbLinkAncestor
        rw [hLCTarget]; dsimp only
        by_cases hDelEq : (lcTarget.delegator == lcAnc.delegator) = true
        · simp [hDelEq]
        · have hDelF := Bool.eq_false_iff.mpr hDelEq
          simp only [hDelF, Bool.false_eq_true, ↓reduceIte, hParentEq]
          have hAncInPre : ancId ∈ pre0 ++ [parentId] := by
            rw [List.mem_append] at hMemAnc
            cases hMemAnc with
            | inl hInP => exact hInP
            | inr hSingleton =>
              simp only [List.mem_singleton] at hSingleton
              subst hSingleton
              rw [hLCTarget] at hLCAnc; injection hLCAnc with hSame; subst hSame
              simp at hDelEq
          have hFuel' : fuel' ≥ (pre0 ++ [parentId]).length := by omega
          exact ih parentId (targetId :: suf) hAdjPair ancId hAncInPre lcAnc hLCAnc fuel' hFuel'
  refine ⟨hLenBound, ?_⟩
  intro pre targetId suf hEq
  have hSubLen : (pre ++ [targetId]).length ≤ totalStoredLinksCount M + 1 := by
    have hL := congrArg List.length hEq
    simp only [List.length_append, List.length_cons, List.length_nil] at hL hLenBound ⊢
    omega
  have hGeneral : ∀ ancId ∈ pre ++ [targetId], ∀ lcAnc,
      M.findLinkCore ancId = some lcAnc →
      isLinkAncestorActor M lcAnc.delegator targetId = true := by
    intro ancId hMemAnc lcAnc hLCAnc
    unfold isLinkAncestorActor
    exact hClimb pre targetId suf hEq ancId hMemAnc lcAnc hLCAnc (totalStoredLinksCount M + 1) hSubLen
  refine ⟨?_, hGeneral⟩
  have hFirstIn : firstId ∈ pre ++ [targetId] := by
    cases pre with
    | nil =>
      simp only [List.nil_append, List.cons.injEq] at hEq
      rcases hEq with ⟨rfl, _⟩
      exact List.Mem.head []
    | cons pHd pTl =>
      simp only [List.cons_append, List.cons.injEq] at hEq
      rcases hEq with ⟨rfl, _⟩
      exact List.Mem.head _
  have hRoot := hGeneral firstId hFirstIn fc hFC
  rw [hFcDel] at hRoot
  exact hRoot

end Softland

