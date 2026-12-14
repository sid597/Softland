/-
  Softland Clean-Room Formal Kernel — Stage 4, Gear 4B (`Theorems/InboxTriagePromo.lean`)
  Machine-checked deductive proofs for `M32`, `M33`, and `M34`:
  - `M32`: Cross-Boundary Partitioned Inbox Integrity, Forwarder-Aware Confidentiality,
           Anti-Spoofing, & Per-Sender Quota Non-Starvation (`H5`)
  - `M33`: Proof-Carrying Tripartite Classification & Unfakeable Universe-Obstruction (`H9`)
  - `M34`: Content-Addressed, Anti-TOCTOU, & Target-Re-Anchored Dependency-Closed Promotion (`H6`)
  Fully constructive Lean 4 kernel proofs (`autoImplicit = false`).
-/
import Softland.Model
import Softland.Falsify
import Softland.Theorems.Common

namespace Softland

/-! ## 1. Foundational Map, Placement, Event-Origin, & Trace Extraction Lemmas -/

def MapUniqueKeys {κ ν : Type} [DecidableEq κ] (m : List (κ × ν)) : Prop :=
  ∀ k v, (k, v) ∈ m → mapLookup k m = some v

def FunctionalPairs {κ ν : Type} [DecidableEq κ] (m : List (κ × ν)) : Prop :=
  ∀ k v1 v2, (k, v1) ∈ m → (k, v2) ∈ m → v1 = v2

theorem MapUniqueKeys_nil {κ ν : Type} [DecidableEq κ] :
    MapUniqueKeys ([] : List (κ × ν)) := by
  intro _ _ h
  cases h

theorem MapUniqueKeys_erase {κ ν : Type} [DecidableEq κ] (k0 : κ)
    {m : List (κ × ν)} (h : MapUniqueKeys m) :
    MapUniqueKeys (mapErase k0 m) := by
  intro k v hMem
  obtain ⟨hm, hne⟩ := mem_mapErase_sub k0 hMem
  rw [mapLookup_erase_ne hne]
  exact h k v hm

theorem MapUniqueKeys_set {κ ν : Type} [DecidableEq κ] (k0 : κ) (v0 : ν)
    {m : List (κ × ν)} (h : MapUniqueKeys m) :
    MapUniqueKeys (mapSet k0 v0 m) := by
  intro k v hMem
  unfold mapSet at hMem
  cases List.mem_cons.mp hMem with
  | inl hHead =>
    injection hHead with hk hv
    subst hk hv
    exact mapLookup_set_self k v m
  | inr hTail =>
    obtain ⟨hm, hne⟩ := mem_mapErase_sub k0 hTail
    rw [mapLookup_set_ne hne]
    exact h k v hm

theorem FunctionalPairs_of_unique {κ ν : Type} [DecidableEq κ] {m : List (κ × ν)}
    (h : MapUniqueKeys m) : FunctionalPairs m := by
  intro k v1 v2 h1 h2
  have e1 := h k v1 h1
  have e2 := h k v2 h2
  rw [e1] at e2
  injection e2

theorem FunctionalPairs_tail {κ ν : Type} [DecidableEq κ] {hd : κ × ν} {tl : List (κ × ν)}
    (h : FunctionalPairs (hd :: tl)) : FunctionalPairs tl := by
  intro k v1 v2 h1 h2
  exact h k v1 v2 (List.Mem.tail hd h1) (List.Mem.tail hd h2)

theorem mapLookup_foldr_mapSet_of_functional {κ ν ω : Type} [DecidableEq κ]
    (f : ν → ω) (init : List (κ × ω)) {pairs : List (κ × ν)}
    (hFunc : FunctionalPairs pairs) {k : κ} {v : ν} (hMem : (k, v) ∈ pairs) :
    mapLookup k (pairs.foldr (fun (k', v') acc => mapSet k' (f v') acc) init) = some (f v) := by
  induction pairs with
  | nil => cases hMem
  | cons hd tl ih =>
    rcases hd with ⟨k', v'⟩
    simp only [List.foldr_cons]
    by_cases hEq : k = k'
    · subst hEq
      have hvEq : v = v' := hFunc k v v' hMem (List.Mem.head tl)
      subst hvEq
      exact mapLookup_set_self k (f v) _
    · cases List.mem_cons.mp hMem with
      | inl hHead =>
        injection hHead with hk _
        exfalso
        exact hEq hk
      | inr hTail =>
        rw [mapLookup_set_ne hEq]
        exact ih (FunctionalPairs_tail hFunc) hTail

theorem isSome_false_eq_none {α : Type} {o : Option α} (h : o.isSome = false) : o = none := by
  cases o with
  | none => rfl
  | some _ => simp at h

theorem ite_false_eq_true {α : Type} (a b : α) : (if false = true then a else b) = b := rfl

theorem nodeState_some_to_stream {M : MatState} {v : NodeId} {nst : NodeLocalState}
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
      rw [hLook] at h
      obtain ⟨st', hMem, hN⟩ := ih h
      exact ⟨st', List.Mem.tail _ hMem, hN⟩
    | some nst0 =>
      rw [hLook] at h
      dsimp only at h
      by_cases hHome : (ℓ == nst0.homeLog) = true
      · simp only [hHome, ↓reduceIte] at h
        injection h with hEq
        subst hEq
        have hLEq : ℓ = nst0.homeLog := beq_iff_eq.mp hHome
        subst hLEq
        exact ⟨st, List.Mem.head tl, hLook⟩
      · have hHomeF : (ℓ == nst0.homeLog) = false := Bool.eq_false_iff.mpr hHome
        simp only [hHomeF, Bool.false_eq_true, ↓reduceIte] at h
        obtain ⟨st', hMem, hN⟩ := ih h
        exact ⟨st', List.Mem.tail _ hMem, hN⟩

theorem scopeState_some_to_stream {M : MatState} {σ : ScopeId} {sst : ScopeLocalState}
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
      rw [hLook] at h
      obtain ⟨st', hMem, hS⟩ := ih h
      exact ⟨st', List.Mem.tail _ hMem, hS⟩
    | some sst0 =>
      rw [hLook] at h
      dsimp only at h
      by_cases hHome : (ℓ == sst0.homeLog) = true
      · simp only [hHome, ↓reduceIte] at h
        injection h with hEq
        subst hEq
        have hLEq : ℓ = sst0.homeLog := beq_iff_eq.mp hHome
        subst hLEq
        exact ⟨st, List.Mem.head tl, hLook⟩
      · have hHomeF : (ℓ == sst0.homeLog) = false := Bool.eq_false_iff.mpr hHome
        simp only [hHomeF, Bool.false_eq_true, ↓reduceIte] at h
        obtain ⟨st', hMem, hS⟩ := ih h
        exact ⟨st', List.Mem.tail _ hMem, hS⟩

theorem scopeState_mem_activeScopes {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) {σ : ScopeId} {sst : ScopeLocalState}
    (hS : M.scopeState σ = some sst) : σ ∈ M.activeScopes := by
  obtain ⟨st, hMem, hLookS⟩ := scopeState_some_to_stream hS
  have hLookL := (SortedStreams_mem_iff_lookup hP.sorted).mp hMem
  exact (activeScopes_iff_lookup hP σ).mpr ⟨sst.homeLog, st, sst, hLookL, hLookS⟩

theorem nodeState_expScope_props {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) {v : NodeId} {nst : NodeLocalState} {sstExp : ScopeLocalState}
    (hN : M.nodeState v = some nst)
    (hE : M.scopeState nst.expScope = some sstExp) :
    v ∈ M.activeNodes ∧
    nst.expScope ∈ M.activeScopes ∧
    sstExp.owner = v ∧
    sstExp.role = .exp := by
  obtain ⟨st, hMem, hLookN⟩ := nodeState_some_to_stream hN
  have hLookL := (SortedStreams_mem_iff_lookup hP.sorted).mp hMem
  have hvAct : v ∈ M.activeNodes := (activeNodes_iff_lookup hP v).mpr ⟨nst.homeLog, st, nst, hLookL, hLookN⟩
  obtain ⟨_, _, _, ⟨stE, sExp0, hLE, hSE, hOwE, hRlE⟩, _⟩ :=
    hP.nodeHome nst.homeLog st v nst hLookL hLookN
  have hE0 : M.scopeState nst.expScope = some sExp0 := scopeState_eq_of_placement hP hLE hSE
  rw [hE] at hE0
  injection hE0 with hEq
  subst hEq
  exact ⟨hvAct, scopeState_mem_activeScopes hP hE, hOwE, hRlE⟩

theorem emitWatchEventsForWrite_only_watchEmitted (cfg : Config) (M : MatState)
    (σSrc : ScopeId) (kSrc : SymbolKey) (eWrite : Nat) (origin : HopOrigin) :
    ∀ ev ∈ emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin,
      ∃ ℓ σ wev, ev = .evWatchEmitted ℓ σ wev := by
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
        (∀ e ∈ acc, ∃ ℓ σ wev, e = .evWatchEmitted ℓ σ wev) →
        ∀ ev ∈ (subs.foldl stepFn (acc, seq)).1, ∃ ℓ σ wev, ev = .evWatchEmitted ℓ σ wev by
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
        | inr hSingle =>
          simp only [List.mem_singleton] at hSingle
          exact ⟨_, _, _, hSingle⟩
      · have hCondF := Bool.eq_false_iff.mpr hCond
        simp only [hCondF, Bool.false_eq_true, ↓reduceIte]
        exact ih acc seq hAcc

theorem foldCreateDelegationSlices_only_linkSlice
    {cfg : Config} {M : MatState} {caller : ActorId}
    {capAtScope : ScopeId → Option CapMask} {reactiveTaint? : Option ScopeId}
    {linkId : DelegationId} {entries : List (ScopeId × (CapMask × GrantHistoryMode))}
    {sliceEvs : List CommittedEvent} {domScopes : List ScopeId}
    (h : foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId entries =
      some (sliceEvs, domScopes)) :
    ∀ e ∈ sliceEvs, ∃ ℓ σ lid sl, e = .evScopeLinkSlice ℓ σ lid sl := by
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
      | some _ =>
        cases hCC : capAtScope σ with
        | none => rw [hRec, hSc, hCC] at h; simp at h
        | some _ =>
          rw [hRec, hSc, hCC] at h
          dsimp only at h
          obtain ⟨_, h⟩ := ite_some_none_eq_some h
          injection h with hP
          injection hP with h1 _
          subst h1
          intro e he
          cases List.mem_cons.mp he with
          | inl hHead => exact ⟨_, _, _, _, hHead⟩
          | inr hTail => exact ih hRec e hTail

def IsBookkeepingWrapperEvent : CommittedEvent → Prop
  | .evClockTick _ _ => True
  | .evBndEnroll _ _ => True
  | .evAuthReq _ _ => True
  | .evAuthObsVerified _ _ => True
  | .evAuthObsFailed _ _ => True
  | .evAuthConsumed _ _ => True
  | .evInitPrincipal _ _ _ _ => True
  | .evIncPrinNonce _ _ => True
  | .evRecoverPrincipal _ _ _ _ => True
  | .evSessionMinted _ _ _ _ => True
  | .evIncAgentNonce _ _ => True
  | .evSpendAgentFuel _ _ _ => True
  | .evLinkTriggerInc _ _ _ => True
  | .evLinkGlobalRevoked _ _ _ => True
  | .evIncRecoveryEpoch _ _ => True
  | .evScopeLinkRevoke _ _ _ => True
  | .evWatchEmitted _ _ _ => True
  | .evWatchConsumed _ _ _ => True
  | .evScopeBoundaryObs _ _ _ _ => True
  | _ => False

theorem verifyDirectPrinAuth_bookkeeping {cfg : Config} {M : MatState}
    {p : PrincipalId} {auth : PrinProof} {op : CoreOp} {evs : List CommittedEvent}
    (h : verifyDirectPrinAuth cfg M p auth op = some evs) :
    ∀ e ∈ evs, IsBookkeepingWrapperEvent e := by
  unfold verifyDirectPrinAuth at h
  split at h <;> try contradiction
  split at h <;> try contradiction
  · split at h <;> try contradiction
    split at h <;> try contradiction
    injection h with hEq; subst hEq
    intro _ he; cases he
  · split at h <;> try contradiction
    injection h with hEq; subst hEq
    intro e he
    simp only [List.mem_singleton] at he
    subst he
    trivial

theorem verifySponsorPrinAuth_bookkeeping {cfg : Config} {M : MatState}
    {pSp : PrincipalId} {auth : PrinProof} {vTarget : NodeId} {pNew : PrincipalId}
    {evs : List CommittedEvent}
    (h : verifySponsorPrinAuth cfg M pSp auth vTarget pNew = some evs) :
    ∀ e ∈ evs, IsBookkeepingWrapperEvent e := by
  unfold verifySponsorPrinAuth at h
  split at h <;> try contradiction
  split at h <;> try contradiction
  · split at h <;> try contradiction
    split at h <;> try contradiction
    injection h with hEq; subst hEq
    intro _ he; cases he
  · split at h <;> try contradiction
    injection h with hEq; subst hEq
    intro e he
    simp only [List.mem_singleton] at he
    subst he
    trivial

theorem chainRootCapFn_to_liveAuth {cfg : Config} {M : MatState}
    {a : AgentId} {p0 : PrincipalId} {ch : List DelegationId} {σ : ScopeId} {cEff : CapMask}
    (hCR : chainRootCapFn cfg M a p0 ch σ = some cEff) :
    liveAuthOnScope cfg M (.agent a) (some ch) σ = some (p0, cEff) := by
  unfold chainRootCapFn at hCR
  unfold liveAuthOnScope
  cases hEC : evalChain cfg M (.agent a) ch σ with
  | none => rw [hEC] at hCR; simp at hCR
  | some triple =>
    rcases triple with ⟨pRoot, cE, _⟩
    rw [hEC] at hCR
    dsimp only at hCR
    obtain ⟨hPEq, hCEq⟩ := ite_some_none_eq_some hCR
    have hp : pRoot = p0 := beq_iff_eq.mp hPEq
    injection hCEq with hc
    subst hp hc
    dsimp only
    rw [hEC]

/-- Reusable `step` event-origin decomposition for any newly committed event `(ℓ, ev)`. -/
theorem step_new_event_origin {s s' : State} {lbl : Label} {ℓ : LogId} {ev : CommittedEvent}
    (hStep : step s lbl = some s')
    (hInNew : (ℓ, ev) ∈ s'.log)
    (hNotOld : (ℓ, ev) ∉ s.log) :
    IsBookkeepingWrapperEvent ev ∨
    (∃ invId ℓHost σHost ctx mop evs,
      lbl = .lblArtifactOp invId mop ∧
      execArtifactMicroOp s ℓHost σHost ctx mop = some evs ∧
      ev ∈ evs) ∨
    (∃ p v pkRec sig op evs extra,
      lbl = .lblPrincipal p (.scopeRecSig v pkRec sig) op ∧
      execCoreOp s (.root p) p none
        (fun σ0 => if σ0 ∈ s.mat.nodeScopes v then some (recoveryMaskForNode s.mat v) else none)
        true (some v) none .directOrDelegated op = some (evs, extra) ∧
      ev ∈ evs) ∨
    (∃ p auth authEvs op evs extra,
      lbl = .lblPrincipal p auth op ∧
      verifyDirectPrinAuth s.cfg s.mat p auth op = some authEvs ∧
      execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
        true none none .directOrDelegated op = some (evs, extra) ∧
      ev ∈ evs) ∨
    (∃ a chain sess p0 op evs extra,
      lbl = .lblDelegated a chain sess op ∧
      execCoreOp s (.agent a) p0 (some chain) (chainRootCapFn s.cfg s.mat a p0 chain)
        false none none .directOrDelegated op = some (evs, extra) ∧
      ev ∈ evs) ∨
    (∃ evId a chainAct sess pWatch sstSrc σSrc, ∃ (wev : WatchEvent), ∃ rop evs extra,
      lbl = .lblReactive evId a chainAct sess rop ∧
      execCoreOp s (.agent a) pWatch (some chainAct) (chainRootCapFn s.cfg s.mat a pWatch chainAct)
        false none (reactiveTaintOpt sstSrc σSrc) (.reactive wev.hopsRem) rop = some (evs, extra) ∧
      ev ∈ evs) := by
  have hNewEv : ∀ (evs : List CommittedEvent), s' = commitEvents s evs → ev ∈ evs := by
    intro evs hEq
    rw [hEq] at hInNew
    simp only [commitEvents, List.mem_append, List.mem_map] at hInNew
    cases hInNew with
    | inl hOld => exfalso; exact hNotOld hOld
    | inr hTagged =>
      obtain ⟨e, heMem, heEq⟩ := hTagged
      injection heEq with _ hEvEq
      subst hEvEq
      exact heMem
  unfold step at hStep
  cases lbl with
  | lblEnrollPrincipal pNew initBind pkPrec sigSelf sponsor? =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hPol : (s.mat.bnd s.cfg).enrollPolicy with
    | openSelfEnrollment =>
      rw [hPol] at hStep; dsimp only at hStep
      injection hStep with hEq
      have hm := hNewEv _ hEq.symm
      simp only [List.nil_append, List.mem_cons, List.not_mem_nil, or_false] at hm
      rcases hm with rfl | rfl <;> exact Or.inl trivial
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
              injection hStep with hEq
              have hm := hNewEv _ hEq.symm
              cases List.mem_append.mp hm with
              | inl h1 => exact Or.inl (verifySponsorPrinAuth_bookkeeping hAuth ev h1)
              | inr h2 =>
                simp only [List.mem_cons, List.not_mem_nil, or_false] at h2
                rcases h2 with rfl | rfl <;> exact Or.inl trivial
          · simp [hAdm] at hStep
  | lblAuthInit _ _ _ _ _ _ _ _ =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    split at hStep <;> try contradiction
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    split at hStep <;> try contradiction
    injection hStep with hEq
    have hm := hNewEv _ hEq.symm
    simp only [List.mem_singleton] at hm
    subst hm
    exact Or.inl trivial
  | lblAuthComplete p reqId _ _ =>
    dsimp only at hStep
    cases h1 : mapLookup reqId (s.mat.bnd s.cfg).pendingAuth with
    | none => simp [h1] at hStep
    | some _ =>
      cases h2 : s.mat.prinState s.cfg p with
      | none => simp [h1, h2] at hStep
      | some _ =>
        simp only [h1, h2] at hStep
        obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
        injection hStep with hEq
        have hm := hNewEv _ hEq.symm
        simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
        rcases hm with rfl | rfl <;> exact Or.inl trivial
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
          injection hStep with hEq
          have hm := hNewEv _ hEq.symm
          simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
          rcases hm with rfl | rfl <;> exact Or.inl trivial
      | _ => simp at hStep
    | scopeRecSig v pkRec sig =>
      dsimp only at hStep
      cases hNV : s.mat.nodeState v with
      | none => simp [hNV] at hStep
      | some nst =>
        simp only [hNV] at hStep
        obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
        cases hEx : execCoreOp s (.root p) p none
            (fun σ0 => if σ0 ∈ s.mat.nodeScopes v then some (recoveryMaskForNode s.mat v) else none)
            true (some v) none .directOrDelegated op with
        | none => rw [hEx] at hStep; simp at hStep
        | some pair =>
          rcases pair with ⟨opEvs, extra⟩
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq
          have hm := hNewEv _ hEq.symm
          cases List.mem_cons.mp hm with
          | inl hH => subst hH; exact Or.inl trivial
          | inr hT => exact Or.inr (Or.inr (Or.inl ⟨p, v, pkRec, sig, op, opEvs, extra, rfl, hEx, hT⟩))
    | activeSess tok =>
      dsimp only at hStep
      cases hAuth : verifyDirectPrinAuth s.cfg s.mat p (.activeSess tok) op with
      | none => rw [hAuth] at hStep; simp at hStep
      | some authEvs =>
        rw [hAuth] at hStep; dsimp only at hStep
        cases hEx : execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
            true none none .directOrDelegated op with
        | none => rw [hEx] at hStep; simp at hStep
        | some pair =>
          rcases pair with ⟨opEvs, extra⟩
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq
          have hm := hNewEv _ hEq.symm
          cases List.mem_append.mp hm with
          | inl hA => exact Or.inl (verifyDirectPrinAuth_bookkeeping hAuth ev hA)
          | inr hB => exact Or.inr (Or.inr (Or.inr (Or.inl ⟨p, .activeSess tok, authEvs, op, opEvs, extra, rfl, hAuth, hEx, hB⟩)))
    | bootSig pk sig =>
      dsimp only at hStep
      cases hAuth : verifyDirectPrinAuth s.cfg s.mat p (.bootSig pk sig) op with
      | none => rw [hAuth] at hStep; simp at hStep
      | some authEvs =>
        rw [hAuth] at hStep; dsimp only at hStep
        cases hEx : execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
            true none none .directOrDelegated op with
        | none => rw [hEx] at hStep; simp at hStep
        | some pair =>
          rcases pair with ⟨opEvs, extra⟩
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq
          have hm := hNewEv _ hEq.symm
          cases List.mem_append.mp hm with
          | inl hA => exact Or.inl (verifyDirectPrinAuth_bookkeeping hAuth ev hA)
          | inr hB => exact Or.inr (Or.inr (Or.inr (Or.inl ⟨p, .bootSig pk sig, authEvs, op, opEvs, extra, rfl, hAuth, hEx, hB⟩)))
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
              cases hLcs : collectActiveLinkCores s.cfg s.mat (firstId :: restChain) with
              | none => rw [hLcs] at hStep; simp at hStep
              | some lcs =>
                cases hEx : execCoreOp s (.agent a) p0 (some (firstId :: restChain))
                    (chainRootCapFn s.cfg s.mat a p0 (firstId :: restChain))
                    false none none .directOrDelegated op with
                | none => rw [hLcs, hEx] at hStep; simp at hStep
                | some pair =>
                  rcases pair with ⟨opEvs, extra⟩
                  rw [hLcs, hEx] at hStep; dsimp only at hStep
                  obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                  injection hStep with hEq
                  have hm := hNewEv _ hEq.symm
                  rcases List.mem_append.mp hm with hPre | hOp
                  · rcases List.mem_append.mp hPre with h1 | h2
                    · simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
                      rcases h1 with rfl | rfl <;> exact Or.inl trivial
                    · rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2; exact Or.inl trivial
                  · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl ⟨a, firstId :: restChain, sess, p0, op, opEvs, extra, rfl, hEx, hOp⟩))))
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
        | some _ =>
          simp only [hLC] at hStep
          obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
          cases σ? with
          | some σ0 =>
            dsimp only at hStep
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases hSc : s.mat.scopeState σ0 with
            | none => simp [hSc] at hStep
            | some _ =>
              simp only [hSc] at hStep
              injection hStep with hEq
              have hm := hNewEv _ hEq.symm
              simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
              rcases hm with rfl | rfl | rfl <;> exact Or.inl trivial
          | none =>
            dsimp only at hStep
            injection hStep with hEq
            have hm := hNewEv _ hEq.symm
            cases List.mem_append.mp hm with
            | inl h1 =>
              simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
              rcases h1 with rfl | rfl | rfl <;> exact Or.inl trivial
            | inr h2 =>
              rw [List.mem_filterMap] at h2
              obtain ⟨σ0, _, hOpt⟩ := h2
              cases hSc0 : s.mat.scopeState σ0 with
              | none => simp [hSc0] at hOpt
              | some _ =>
                simp only [hSc0] at hOpt
                injection hOpt with hE; subst hE; exact Or.inl trivial
  | lblReactive evId a chainAct sess rop =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => simp [hStA] at hStep
    | some stAg =>
      cases hWE : s.mat.findWatchEvent evId with
      | none => simp [hStA, hWE] at hStep
      | some triple =>
        rcases triple with ⟨ℓSrc, σSrc, wev⟩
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
            | some wTriple =>
              rcases wTriple with ⟨pWatch, _, _⟩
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
                    rcases pair with ⟨opEvs, extra⟩
                    rw [hLcs, hEx] at hStep; dsimp only at hStep
                    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                    injection hStep with hEq
                    have hm := hNewEv _ hEq.symm
                    rcases List.mem_append.mp hm with hPre | hOp
                    · rcases List.mem_append.mp hPre with h1 | h2
                      · simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
                        rcases h1 with rfl | rfl | rfl <;> exact Or.inl trivial
                      · rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2; exact Or.inl trivial
                    · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr ⟨evId, a, chainAct, sess, pWatch, sstSrc, σSrc, wev, rop, opEvs, extra, rfl, hEx, hOp⟩))))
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
            injection hStep with hEq
            have hm := hNewEv _ hEq.symm
            exact Or.inr (Or.inl ⟨invId, ℓHost, σHost, ctx, mop, evs, rfl, hMop, hm⟩)
  | lblBoundary bev =>
    cases bev with
    | clockTick _ _ =>
      dsimp only at hStep
      split at hStep <;> try contradiction
      injection hStep with hEq
      have hm := hNewEv _ hEq.symm
      simp only [List.mem_singleton] at hm
      subst hm
      exact Or.inl trivial
    | boundaryObs _ reqId _ outcome =>
      dsimp only at hStep
      split at hStep <;> try contradiction
      split at hStep
      · split at hStep <;> try contradiction
        cases outcome <;> dsimp only at hStep
        · contradiction
        · split at hStep <;> try contradiction
          injection hStep with hEq
          have hm := hNewEv _ hEq.symm
          simp only [List.mem_singleton] at hm
          subst hm
          exact Or.inl trivial
        · injection hStep with hEq
          have hm := hNewEv _ hEq.symm
          simp only [List.mem_singleton] at hm
          subst hm
          exact Or.inl trivial
      · split at hStep <;> try contradiction
        split at hStep <;> try contradiction
        split at hStep <;> try contradiction
        injection hStep with hEq
        have hm := hNewEv _ hEq.symm
        simp only [List.mem_singleton] at hm
        subst hm
        exact Or.inl trivial

theorem runTrace_append {s1 s2 s3 : State} {t1 t2 : List Label}
    (h1 : runTrace s1 t1 = some s2) (h2 : runTrace s2 t2 = some s3) :
    runTrace s1 (t1 ++ t2) = some s3 := by
  induction t1 generalizing s1 with
  | nil =>
    simp only [runTrace] at h1
    injection h1 with hEq
    subst hEq
    exact h2
  | cons lbl rest ih =>
    simp only [List.cons_append, runTrace]
    unfold runTrace at h1
    cases hStep : step s1 lbl with
    | none => rw [hStep] at h1; cases h1
    | some sMid =>
      rw [hStep] at h1
      dsimp only at h1
      exact ih h1

theorem step_to_runTrace {s1 s2 : State} {lbl : Label}
    (h : step s1 lbl = some s2) : runTrace s1 [lbl] = some s2 := by
  simp [runTrace, h]

theorem applyBootSteps_to_runTrace {s0 s1 : State}
    {ops : List (PrincipalId × PrivKey × CoreOp)}
    (h : Falsify.applyBootSteps s0 ops = some s1) :
    ∃ t : List Label, runTrace s0 t = some s1 := by
  unfold Falsify.applyBootSteps at h
  suffices ∀ (xs : List (PrincipalId × PrivKey × CoreOp)) (st0 : State),
      xs.foldl (fun s? (p, sk, op) =>
        match s? with
        | none => none
        | some st => step st (Falsify.mkBootLbl st p sk op)) (some st0) = some s1 →
      ∃ t, runTrace st0 t = some s1 by
    exact this ops s0 h
  intro xs
  induction xs with
  | nil =>
    intro st0 h0
    simp only [List.foldl_nil] at h0
    injection h0 with hEq
    subst hEq
    exact ⟨[], rfl⟩
  | cons hd tl ih =>
    rcases hd with ⟨p, sk, op⟩
    intro st0 h0
    simp only [List.foldl_cons] at h0
    cases hStep : step st0 (Falsify.mkBootLbl st0 p sk op) with
    | none =>
      rw [hStep] at h0
      have hNone : ∀ (ys : List (PrincipalId × PrivKey × CoreOp)),
          ys.foldl (fun s? (p, sk, op) =>
            match s? with
            | none => none
            | some st => step st (Falsify.mkBootLbl st p sk op)) none = none := by
        intro ys
        induction ys with
        | nil => rfl
        | cons _ _ ihN => exact ihN
      rw [hNone tl] at h0
      cases h0
    | some stMid =>
      rw [hStep] at h0
      obtain ⟨tRest, hRest⟩ := ih stMid h0
      exact ⟨Falsify.mkBootLbl st0 p sk op :: tRest,
        runTrace_append (step_to_runTrace hStep) hRest⟩

theorem foldl_step_to_runTrace {α : Type} (f : State → α → Label)
    (xs : List α) {s0 s1 : State}
    (h : xs.foldl (fun st? x =>
      match st? with
      | none => none
      | some st => step st (f st x)) (some s0) = some s1) :
    ∃ t : List Label, runTrace s0 t = some s1 := by
  induction xs generalizing s0 with
  | nil =>
    simp only [List.foldl_nil] at h
    injection h with hEq
    subst hEq
    exact ⟨[], rfl⟩
  | cons x rest ih =>
    simp only [List.foldl_cons] at h
    cases hStep : step s0 (f s0 x) with
    | none =>
      rw [hStep] at h
      have hNone : ∀ (ys : List α),
          ys.foldl (fun st? y =>
            match st? with
            | none => none
            | some st => step st (f st y)) none = none := by
        intro ys
        induction ys with
        | nil => rfl
        | cons _ _ ihN => exact ihN
      rw [hNone rest] at h
      cases h
    | some _ =>
      rw [hStep] at h
      obtain ⟨tRest, hRest⟩ := ih h
      exact ⟨f s0 x :: tRest, runTrace_append (step_to_runTrace hStep) hRest⟩

theorem option_bind_some {α β : Type} {x : Option α} {f : α → Option β} {y : β}
    (h : (x >>= f) = some y) : ∃ a, x = some a ∧ f a = some y := by
  cases x with
  | none => cases h
  | some a => exact ⟨a, rfl, h⟩

private theorem baseConfig_valid : Falsify.baseConfig.valid = true := by decide

/-! ## 2. `M32` · Cross-Boundary Partitioned Inbox Integrity, Confidentiality, & Quota Non-Starvation -/

/- @tracks M32 -> [C2, P9, P10, P20, P21, P22, P23] -/
theorem opSubmitInbound_provenance_and_quota
    {s : State} {caller : ActorId} {rootPrin : PrincipalId}
    {chain? : Option (List DelegationId)} {capAtScope : ScopeId → Option CapMask}
    {isDirectHuman : Bool} {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {vTgt : NodeId} {reqId : InboundId} {reqPrims : List PrimId}
    {payload : Value} {declaredSizeHint : Nat} {visAskRaw : Visibility} {allowFwd : Bool}
    {evs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
      reactiveTaint? hopOrigin
      (.opSubmitInbound vTgt reqId reqPrims payload declaredSizeHint visAskRaw allowFwd) =
      some (evs, extra)) :
    ∃ nstTgt sstInb maxVis inbRec,
      scopeRecNode? = none ∧
      s.mat.nodeState vTgt = some nstTgt ∧
      s.mat.scopeState nstTgt.inbScope = some sstInb ∧
      Visibility.le visAskRaw.norm maxVis = true ∧
      mapLookup (rootPrin, reqId) sstInb.inbox = none ∧
      withinBound (openInboundCount sstInb rootPrin + 1) sstInb.quota.maxOpenPerSender = true ∧
      withinBound (payloadSize payload) sstInb.quota.maxPayloadUnits = true ∧
      evs = [.evInboundSubmitted sstInb.homeLog nstTgt.inbScope rootPrin reqId inbRec] ∧
      inbRec.rootSubmitter = rootPrin ∧
      inbRec.quotaSender = rootPrin ∧
      inbRec.forwarders = [] ∧
      inbRec.reqPrims = dedup reqPrims ∧
      inbRec.payload = payload ∧
      inbRec.vis = visAskRaw.norm ∧
      inbRec.isOpen = true := by
  unfold execCoreOp at hExec
  dsimp only at hExec
  obtain ⟨hNoRec, hExec⟩ := ite_none_eq_some hExec
  have hRecNone : scopeRecNode? = none := isSome_false_eq_none hNoRec
  cases hNT : s.mat.nodeState vTgt with
  | none => simp [hNT] at hExec
  | some nstTgt =>
    simp only [hNT] at hExec
    cases hSc : s.mat.scopeState nstTgt.inbScope with
    | none => simp [hSc] at hExec
    | some sstInb =>
      simp only [hSc] at hExec
      split at hExec <;> try contradiction
      rename_i sstInb' maxVis hEqS _
      injection hEqS with hEqS'; subst hEqS'
      obtain ⟨hVisTaint, hExec⟩ := ite_none_eq_some hExec
      obtain ⟨hFresh, hExec⟩ := ite_none_eq_some hExec
      obtain ⟨hQuota, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hPair
      injection hPair with hEvs _
      simp only [Bool.or_eq_false_iff, Bool.not_eq_false'] at hVisTaint
      simp only [Bool.and_eq_true] at hQuota
      exact ⟨nstTgt, sstInb, maxVis, _, hRecNone, rfl, hSc, hVisTaint.1,
        isSome_false_eq_none hFresh, hQuota.1, hQuota.2, hEvs.symm,
        rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/- @tracks M32 -> [C2, P9, P10, P20, P21, P22, P23] -/
theorem opSubmitInbound_ignores_sizeHint
    (s : State) (caller : ActorId) (rootPrin : PrincipalId)
    (chain? : Option (List DelegationId)) (capAtScope : ScopeId → Option CapMask)
    (isDirectHuman : Bool) (scopeRecNode? : Option NodeId) (reactiveTaint? : Option ScopeId)
    (hopOrigin : HopOrigin) (vTgt : NodeId) (reqId : InboundId) (reqPrims : List PrimId)
    (payload : Value) (hint1 hint2 : Nat) (visAskRaw : Visibility) (allowFwd : Bool) :
    execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
      reactiveTaint? hopOrigin
      (.opSubmitInbound vTgt reqId reqPrims payload hint1 visAskRaw allowFwd) =
    execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
      reactiveTaint? hopOrigin
      (.opSubmitInbound vTgt reqId reqPrims payload hint2 visAskRaw allowFwd) := rfl

/- @tracks M32 -> [C2, P9, P10, P20, P21, P22, P23] -/
theorem mopEmitAsk_provenance_and_quota
    {s : State} {ℓHost : LogId} {σHost : ScopeId} {ctx : InvCtx}
    {vTgt : NodeId} {reqId : InboundId} {reqPrims : List PrimId}
    {visAskRaw : Visibility} {allowFwd : Bool} {expr : Expr}
    {evs : List CommittedEvent}
    (hMop : execArtifactMicroOp s ℓHost σHost ctx
      (.mopEmitAsk vTgt reqId reqPrims visAskRaw allowFwd expr) = some evs) :
    ∃ nstTgt sstInb maxVis inbRec,
      s.mat.nodeState vTgt = some nstTgt ∧
      s.mat.scopeState nstTgt.inbScope = some sstInb ∧
      Visibility.le visAskRaw.norm maxVis = true ∧
      mapLookup (ctx.rootPrin, reqId) sstInb.inbox = none ∧
      withinBound (openInboundCount sstInb ctx.rootPrin + 1) sstInb.quota.maxOpenPerSender = true ∧
      withinBound (payloadSize (evalExpr expr ctx.readBuf)) sstInb.quota.maxPayloadUnits = true ∧
      evs = [ .evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy
            , .evInboundSubmitted sstInb.homeLog nstTgt.inbScope ctx.rootPrin reqId inbRec ] ∧
      inbRec.rootSubmitter = ctx.rootPrin ∧
      inbRec.quotaSender = ctx.rootPrin ∧
      inbRec.forwarders = [] ∧
      inbRec.reqPrims = dedup reqPrims ∧
      inbRec.payload = evalExpr expr ctx.readBuf ∧
      inbRec.vis = visAskRaw.norm ∧
      inbRec.isOpen = true := by
  unfold execArtifactMicroOp at hMop
  dsimp only at hMop
  cases hNT : s.mat.nodeState vTgt with
  | none => simp [hNT] at hMop
  | some nstTgt =>
    simp only [hNT] at hMop
    cases hSc : s.mat.scopeState nstTgt.inbScope with
    | none => simp [hSc] at hMop
    | some sstInb =>
      simp only [hSc] at hMop
      split at hMop <;> try contradiction
      rename_i sstInb' maxVis hEqS _
      injection hEqS with hEqS'; subst hEqS'
      obtain ⟨hVisTaint, hMop⟩ := ite_none_eq_some hMop
      obtain ⟨hFresh, hMop⟩ := ite_none_eq_some hMop
      obtain ⟨hQuota, hMop⟩ := ite_some_none_eq_some hMop
      injection hMop with hEvs
      simp only [Bool.or_eq_false_iff, Bool.not_eq_false'] at hVisTaint
      simp only [Bool.and_eq_true] at hQuota
      exact ⟨nstTgt, sstInb, maxVis, _, rfl, hSc, hVisTaint.1,
        isSome_false_eq_none hFresh, hQuota.1, hQuota.2, hEvs.symm,
        rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/- @tracks M32 -> [C2, P9, P10, P20, P21, P22, P23] -/
theorem opForwardInbound_provenance_dep_and_quota
    {s : State} {caller : ActorId} {rootPrin : PrincipalId}
    {chain? : Option (List DelegationId)} {capAtScope : ScopeId → Option CapMask}
    {isDirectHuman : Bool} {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {vMid : NodeId} {pQSender : PrincipalId} {origId : InboundId}
    {vUp : NodeId} {newId : InboundId} {evs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
      reactiveTaint? hopOrigin (.opForwardInbound vMid pQSender origId vUp newId) =
      some (evs, extra)) :
    ∃ nstMid nstUp sstMidInb sstMidExp sstUpInb cMid orig maxVisUp fwdRec,
      scopeRecNode? = none ∧
      s.mat.nodeState vMid = some nstMid ∧
      s.mat.nodeState vUp = some nstUp ∧
      s.mat.scopeState nstMid.inbScope = some sstMidInb ∧
      s.mat.scopeState nstMid.expScope = some sstMidExp ∧
      s.mat.scopeState nstUp.inbScope = some sstUpInb ∧
      capAtScope nstMid.inbScope = some cMid ∧
      mapLookup (pQSender, origId) sstMidInb.inbox = some orig ∧
      orig.isOpen = true ∧
      vMid ∈ cMid.triageNodes ∧
      Visibility.le orig.vis maxVisUp = true ∧
      sstMidExp.deps.any (fun (vDep, _) => vDep == vUp) = true ∧
      (Visibility.isPublic orig.vis = true ∨ isDirectHuman = true ∨
       orig.allowUpstreamForward = true ∨
       (nstMid.inbScope, DeclassTarget.toInbox vUp) ∈ cMid.declassifyEdges) ∧
      mapLookup (rootPrin, newId) sstUpInb.inbox = none ∧
      withinBound (openInboundCount sstUpInb rootPrin + 1) sstUpInb.quota.maxOpenPerSender = true ∧
      withinBound (payloadSize orig.payload) sstUpInb.quota.maxPayloadUnits = true ∧
      evs = [.evInboundSubmitted sstUpInb.homeLog nstUp.inbScope rootPrin newId fwdRec] ∧
      fwdRec.rootSubmitter = orig.rootSubmitter ∧
      fwdRec.reqPrims = orig.reqPrims ∧
      fwdRec.forwarders = setInsert rootPrin orig.forwarders ∧
      fwdRec.quotaSender = rootPrin ∧
      fwdRec.payload = orig.payload ∧
      fwdRec.vis = orig.vis := by
  unfold execCoreOp at hExec
  dsimp only at hExec
  obtain ⟨hNoRec, hExec⟩ := ite_none_eq_some hExec
  have hRecNone : scopeRecNode? = none := isSome_false_eq_none hNoRec
  cases hNM : s.mat.nodeState vMid with
  | none => simp [hNM] at hExec
  | some nstMid =>
    cases hNU : s.mat.nodeState vUp with
    | none => simp [hNM, hNU] at hExec
    | some nstUp =>
      simp only [hNM, hNU] at hExec
      cases hS1 : s.mat.scopeState nstMid.inbScope with
      | none => simp [hS1] at hExec
      | some sstMidInb =>
        cases hS2 : s.mat.scopeState nstMid.expScope with
        | none => simp [hS1, hS2] at hExec
        | some sstMidExp =>
          cases hS3 : s.mat.scopeState nstUp.inbScope with
          | none => simp [hS1, hS2, hS3] at hExec
          | some sstUpInb =>
            cases hC1 : capAtScope nstMid.inbScope with
            | none => simp [hS1, hS2, hS3, hC1] at hExec
            | some cMid =>
              simp only [hS1, hS2, hS3, hC1] at hExec
              cases hOrig : mapLookup (pQSender, origId) sstMidInb.inbox with
              | none => simp [hOrig] at hExec
              | some orig =>
                simp only [hOrig] at hExec
                split at hExec <;> try contradiction
                rename_i orig' maxVisUp hEqO _
                injection hEqO with hEqO'; subst hEqO'
                obtain ⟨hGuards, hExec⟩ := ite_none_eq_some hExec
                obtain ⟨hFresh, hExec⟩ := ite_none_eq_some hExec
                obtain ⟨hQuota, hExec⟩ := ite_some_none_eq_some hExec
                injection hExec with hPair
                injection hPair with hEvs _
                simp only [Bool.or_eq_false_iff, Bool.not_eq_false', decide_eq_true_eq] at hGuards
                rcases hGuards with ⟨⟨⟨⟨⟨⟨hOpen, hTri⟩, hVisLe⟩, _⟩, hDep⟩, hConsent⟩, _⟩
                simp only [Bool.and_eq_true] at hQuota
                have hConsentOr :
                    Visibility.isPublic orig.vis = true ∨ isDirectHuman = true ∨
                    orig.allowUpstreamForward = true ∨
                    (nstMid.inbScope, DeclassTarget.toInbox vUp) ∈ cMid.declassifyEdges := by
                  by_cases hPubOrHum : (Visibility.isPublic orig.vis || isDirectHuman) = true
                  · cases Bool.or_eq_true_iff.mp hPubOrHum with
                    | inl h1 => exact Or.inl h1
                    | inr h2 => exact Or.inr (Or.inl h2)
                  · have hF : (Visibility.isPublic orig.vis || isDirectHuman) = false :=
                      Bool.eq_false_iff.mpr hPubOrHum
                    rw [hF] at hConsent
                    simp only [Bool.false_eq_true, ↓reduceIte] at hConsent
                    cases Bool.or_eq_true_iff.mp hConsent with
                    | inl h3 => exact Or.inr (Or.inr (Or.inl h3))
                    | inr h4 => exact Or.inr (Or.inr (Or.inr (decide_eq_true_eq.mp h4)))
                exact ⟨nstMid, nstUp, sstMidInb, sstMidExp, sstUpInb, cMid, orig, maxVisUp, _,
                  hRecNone, rfl, rfl, hS1, hS2, hS3, hC1, hOrig, hOpen, hTri, hVisLe, hDep,
                  hConsentOr, isSome_false_eq_none hFresh, hQuota.1, hQuota.2, hEvs.symm,
                  rfl, rfl, rfl, rfl, rfl, rfl⟩

/- @tracks M32 -> [C2, P9, P10, P20, P21, P22, P23] -/
theorem opClarifyInbound_only_directHuman_rootSubmitter
    {s : State} {caller : ActorId} {rootPrin : PrincipalId}
    {chain? : Option (List DelegationId)} {capAtScope : ScopeId → Option CapMask}
    {isDirectHuman : Bool} {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {vTgt : NodeId} {pQSender : PrincipalId} {reqId : InboundId}
    {newReqPrims : List PrimId} {newPayload : Value} {evs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
      reactiveTaint? hopOrigin
      (.opClarifyInbound vTgt pQSender reqId newReqPrims newPayload) = some (evs, extra)) :
    ∃ nstTgt sstInb rec,
      isDirectHuman = true ∧
      scopeRecNode? = none ∧
      s.mat.nodeState vTgt = some nstTgt ∧
      s.mat.scopeState nstTgt.inbScope = some sstInb ∧
      mapLookup (pQSender, reqId) sstInb.inbox = some rec ∧
      rec.isOpen = true ∧
      rec.rootSubmitter = rootPrin ∧
      withinBound (payloadSize newPayload) sstInb.quota.maxPayloadUnits = true ∧
      evs = [.evInboundClarified sstInb.homeLog nstTgt.inbScope pQSender reqId newReqPrims newPayload] := by
  unfold execCoreOp at hExec
  dsimp only at hExec
  obtain ⟨hHumRec, hExec⟩ := ite_none_eq_some hExec
  simp only [Bool.or_eq_false_iff, Bool.not_eq_false'] at hHumRec
  have hRecNone : scopeRecNode? = none := isSome_false_eq_none hHumRec.2
  cases hNT : s.mat.nodeState vTgt with
  | none => simp [hNT] at hExec
  | some nstTgt =>
    simp only [hNT] at hExec
    cases hSc : s.mat.scopeState nstTgt.inbScope with
    | none => simp [hSc] at hExec
    | some sstInb =>
      simp only [hSc] at hExec
      cases hRec : mapLookup (pQSender, reqId) sstInb.inbox with
      | none => simp [hRec] at hExec
      | some rec =>
        simp only [hRec] at hExec
        obtain ⟨hGuards, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hPair
        injection hPair with hEvs _
        simp only [Bool.and_eq_true, beq_iff_eq] at hGuards
        exact ⟨nstTgt, sstInb, rec, hHumRec.1, hRecNone, rfl, hSc, hRec,
          hGuards.1.1, hGuards.1.2, hGuards.2, hEvs.symm⟩

theorem execCoreOp_nonClarify_nonTriage_events
    {s : State} {caller : ActorId} {rootPrin : PrincipalId}
    {chain? : Option (List DelegationId)} {capAtScope : ScopeId → Option CapMask}
    {isDirectHuman : Bool} {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {op : CoreOp} {evs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
      reactiveTaint? hopOrigin op = some (evs, extra)) :
    (∀ ℓ σ q r nrp np, CommittedEvent.evInboundClarified ℓ σ q r nrp np ∈ evs →
      ∃ vTgt, op = .opClarifyInbound vTgt q r nrp np) ∧
    (∀ ℓ σ q r ent, CommittedEvent.evInboundTriaged ℓ σ q r ent ∈ evs →
      ∃ vTgt tc cf, op = .opTriageInbound vTgt q r tc cf) := by
  have hNotWatchC : ∀ cfg M σ0 k0 ew orig ℓ σ q r nrp np,
      CommittedEvent.evInboundClarified ℓ σ q r nrp np ∉
        emitWatchEventsForWrite cfg M σ0 k0 ew orig := by
    intro cfg M σ0 k0 ew orig _ _ _ _ _ _ hW
    obtain ⟨_, _, _, hEq⟩ := emitWatchEventsForWrite_only_watchEmitted cfg M σ0 k0 ew orig _ hW
    cases hEq
  have hNotWatchT : ∀ cfg M σ0 k0 ew orig ℓ σ q r ent,
      CommittedEvent.evInboundTriaged ℓ σ q r ent ∉
        emitWatchEventsForWrite cfg M σ0 k0 ew orig := by
    intro cfg M σ0 k0 ew orig _ _ _ _ _ hW
    obtain ⟨_, _, _, hEq⟩ := emitWatchEventsForWrite_only_watchEmitted cfg M σ0 k0 ew orig _ hW
    cases hEq
  cases op with
  | opClarifyInbound vTgt pQSender reqId newReqPrims newPayload =>
    obtain ⟨_, _, _, _, _, _, _, _, _, _, _, hEvs⟩ :=
      opClarifyInbound_only_directHuman_rootSubmitter hExec
    subst hEvs
    refine ⟨fun ℓ σ q r nrp np hm => ?_, fun ℓ σ q r ent hm => ?_⟩
    · simp only [List.mem_singleton] at hm
      injection hm with _ _ hq hr hnrp hnp
      subst hq hr hnrp hnp
      exact ⟨vTgt, rfl⟩
    · simp at hm
  | opTriageInbound vTgt pQSender reqId triClass closeFlag =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hExec
    | some nstTgt =>
      simp only [hNT] at hExec
      cases hSc : s.mat.scopeState nstTgt.inbScope with
      | none => simp [hSc] at hExec
      | some sstInb =>
        cases hCC : capAtScope nstTgt.inbScope with
        | none => simp [hSc, hCC] at hExec
        | some _ =>
          simp only [hSc, hCC] at hExec
          obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
          cases hInb : mapLookup (pQSender, reqId) sstInb.inbox with
          | none => simp [hInb] at hExec
          | some _ =>
            simp only [hInb] at hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            refine ⟨fun ℓ σ q r nrp np hm => ?_, fun ℓ σ q r ent hm => ?_⟩
            · cases List.mem_cons.mp hm with
              | inl hH => cases hH
              | inr hW => exfalso; exact hNotWatchC _ _ _ _ _ _ _ _ _ _ _ _ hW
            · cases List.mem_cons.mp hm with
              | inl hH =>
                injection hH with _ _ hq hr _
                subst hq hr
                exact ⟨vTgt, triClass, closeFlag, rfl⟩
              | inr hW => exfalso; exact hNotWatchT _ _ _ _ _ _ _ _ _ _ _ hW
  | opCreateDelegation spec =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSl : foldCreateDelegationSlices s.cfg s.mat caller capAtScope reactiveTaint? spec.id spec.scopeCapMap with
    | none => rw [hSl] at hExec; simp at hExec
    | some pair =>
      rcases pair with ⟨sliceEvs, _⟩
      rw [hSl] at hExec; dsimp only at hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      refine ⟨fun _ _ _ _ _ _ hm => ?_, fun _ _ _ _ _ hm => ?_⟩
      · cases List.mem_cons.mp hm with
        | inl hH => cases hH
        | inr hT => obtain ⟨_, _, _, _, hE⟩ := foldCreateDelegationSlices_only_linkSlice hSl _ hT; cases hE
      · cases List.mem_cons.mp hm with
        | inl hH => cases hH
        | inr hT => obtain ⟨_, _, _, _, hE⟩ := foldCreateDelegationSlices_only_linkSlice hSl _ hT; cases hE
  | opRevokeDelegation σ? targetLinkId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hLC : s.mat.findLinkCore targetLinkId with
    | none => simp [hLC] at hExec
    | some _ =>
      simp only [hLC] at hExec
      cases σ? with
      | some σ0 =>
        dsimp only at hExec
        cases hSc : s.mat.scopeState σ0 with
        | none => simp [hSc] at hExec
        | some _ =>
          simp only [hSc] at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          exact ⟨fun _ _ _ _ _ _ hm => by simp at hm, fun _ _ _ _ _ hm => by simp at hm⟩
      | none =>
        dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        refine ⟨fun _ _ _ _ _ _ hm => ?_, fun _ _ _ _ _ hm => ?_⟩
        · cases List.mem_cons.mp hm with
          | inl hH => cases hH
          | inr hT =>
            rw [List.mem_filterMap] at hT; obtain ⟨σ0, _, hOpt⟩ := hT
            cases hSc0 : s.mat.scopeState σ0 with
            | none => simp [hSc0] at hOpt
            | some _ => simp only [hSc0] at hOpt; injection hOpt with hE; cases hE
        · cases List.mem_cons.mp hm with
          | inl hH => cases hH
          | inr hT =>
            rw [List.mem_filterMap] at hT; obtain ⟨σ0, _, hOpt⟩ := hT
            cases hSc0 : s.mat.scopeState σ0 with
            | none => simp [hSc0] at hOpt
            | some _ => simp only [hSc0] at hOpt; injection hOpt with hE; cases hE
  | opWriteData σ0 k val =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ0 with
    | none => simp [hSc] at hExec
    | some _ =>
      cases hCC : capAtScope σ0 with
      | none => simp [hSc, hCC] at hExec
      | some _ =>
        simp only [hSc, hCC] at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        refine ⟨fun _ _ _ _ _ _ hm => ?_, fun _ _ _ _ _ hm => ?_⟩
        · cases List.mem_cons.mp hm with
          | inl hH => cases hH
          | inr hT => exfalso; exact hNotWatchC _ _ _ _ _ _ _ _ _ _ _ _ hT
        · cases List.mem_cons.mp hm with
          | inl hH => cases hH
          | inr hT => exfalso; exact hNotWatchT _ _ _ _ _ _ _ _ _ _ _ hT
  | opSetOverlay σ0 k cell =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ0 with
    | none => simp [hSc] at hExec
    | some _ =>
      cases hCC : capAtScope σ0 with
      | none => simp [hSc, hCC] at hExec
      | some _ =>
        simp only [hSc, hCC] at hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        cases cell with
        | inherit =>
          dsimp only at hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          refine ⟨fun _ _ _ _ _ _ hm => ?_, fun _ _ _ _ _ hm => ?_⟩
          · cases List.mem_cons.mp hm with
            | inl hH => cases hH
            | inr hT => exfalso; exact hNotWatchC _ _ _ _ _ _ _ _ _ _ _ _ hT
          · cases List.mem_cons.mp hm with
            | inl hH => cases hH
            | inr hT => exfalso; exact hNotWatchT _ _ _ _ _ _ _ _ _ _ _ hT
        | suppress =>
          dsimp only at hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          refine ⟨fun _ _ _ _ _ _ hm => ?_, fun _ _ _ _ _ hm => ?_⟩
          · cases List.mem_cons.mp hm with
            | inl hH => cases hH
            | inr hT => exfalso; exact hNotWatchC _ _ _ _ _ _ _ _ _ _ _ _ hT
          · cases List.mem_cons.mp hm with
            | inl hH => cases hH
            | inr hT => exfalso; exact hNotWatchT _ _ _ _ _ _ _ _ _ _ _ hT
        | localValue d =>
          dsimp only at hExec
          cases hA : lookupReadableArtifact s.cfg s.mat caller chain? d with
          | none => rw [hA] at hExec; simp at hExec
          | some _ =>
            rw [hA] at hExec; dsimp only at hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            refine ⟨fun _ _ _ _ _ _ hm => ?_, fun _ _ _ _ _ hm => ?_⟩
            · cases List.mem_cons.mp hm with
              | inl hH => cases hH
              | inr hT => exfalso; exact hNotWatchC _ _ _ _ _ _ _ _ _ _ _ _ hT
            · cases List.mem_cons.mp hm with
              | inl hH => cases hH
              | inr hT => exfalso; exact hNotWatchT _ _ _ _ _ _ _ _ _ _ _ hT
  | opUnoverride σ0 k =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ0 with
    | none => simp [hSc] at hExec
    | some _ =>
      cases hCC : capAtScope σ0 with
      | none => simp [hSc, hCC] at hExec
      | some _ =>
        simp only [hSc, hCC] at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        refine ⟨fun _ _ _ _ _ _ hm => ?_, fun _ _ _ _ _ hm => ?_⟩
        · cases List.mem_cons.mp hm with
          | inl hH => cases hH
          | inr hT => exfalso; exact hNotWatchC _ _ _ _ _ _ _ _ _ _ _ _ hT
        · cases List.mem_cons.mp hm with
          | inl hH => cases hH
          | inr hT => exfalso; exact hNotWatchT _ _ _ _ _ _ _ _ _ _ _ hT
  | opCommitPromotion vT pid pays =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vT with
    | none => simp [hNT] at hExec
    | some nstT =>
      simp only [hNT] at hExec
      cases hSc : s.mat.scopeState nstT.expScope with
      | none => simp [hSc] at hExec
      | some sstE =>
        cases hCC : capAtScope nstT.expScope with
        | none => simp [hSc, hCC] at hExec
        | some _ =>
          simp only [hSc, hCC] at hExec
          cases hPr : mapLookup pid sstE.proposals with
          | none => simp [hPr] at hExec
          | some prop =>
            simp only [hPr] at hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            cases hTC : transClosure s.cfg s.mat vT caller chain? prop.bundle pays with
            | none => simp [hTC] at hExec
            | some pair =>
              rcases pair with ⟨_, _⟩
              simp only [hTC] at hExec
              injection hExec with hP; injection hP with hEvs _; subst hEvs
              refine ⟨fun _ _ _ _ _ _ hm => ?_, fun _ _ _ _ _ hm => ?_⟩
              · cases List.mem_cons.mp hm with
                | inl hH => cases hH
                | inr hT =>
                  rw [List.mem_flatMap] at hT; obtain ⟨⟨_, _⟩, _, hW⟩ := hT
                  exfalso; exact hNotWatchC _ _ _ _ _ _ _ _ _ _ _ _ hW
              · cases List.mem_cons.mp hm with
                | inl hH => cases hH
                | inr hT =>
                  rw [List.mem_flatMap] at hT; obtain ⟨⟨_, _⟩, _, hW⟩ := hT
                  exfalso; exact hNotWatchT _ _ _ _ _ _ _ _ _ _ _ hW
  | _ =>
    unfold execCoreOp at hExec
    dsimp only at hExec
    repeat (first
      | contradiction
      | (injection hExec with hP; injection hP with hEvs _; subst hEvs;
         exact ⟨fun _ _ _ _ _ _ hm => by simp at hm, fun _ _ _ _ _ hm => by simp at hm⟩)
      | split at hExec)

theorem execArtifactMicroOp_never_clarifies_or_triages
    {s : State} {ℓHost : LogId} {σHost : ScopeId} {ctx : InvCtx}
    {mop : ArtifactMicroOp} {evs : List CommittedEvent}
    (hMop : execArtifactMicroOp s ℓHost σHost ctx mop = some evs) :
    (∀ ℓ σ q r nrp np, CommittedEvent.evInboundClarified ℓ σ q r nrp np ∉ evs) ∧
    (∀ ℓ σ q r ent, CommittedEvent.evInboundTriaged ℓ σ q r ent ∉ evs) := by
  have hNotWatchT : ∀ cfg M σ0 k0 ew orig ℓ σ q r ent,
      CommittedEvent.evInboundTriaged ℓ σ q r ent ∉ emitWatchEventsForWrite cfg M σ0 k0 ew orig := by
    intro cfg M σ0 k0 ew orig _ _ _ _ _ hW
    obtain ⟨_, _, _, hEq⟩ := emitWatchEventsForWrite_only_watchEmitted cfg M σ0 k0 ew orig _ hW
    cases hEq
  have hNotWatchC : ∀ cfg M σ0 k0 ew orig ℓ σ q r nrp np,
      CommittedEvent.evInboundClarified ℓ σ q r nrp np ∉ emitWatchEventsForWrite cfg M σ0 k0 ew orig := by
    intro cfg M σ0 k0 ew orig _ _ _ _ _ _ hW
    obtain ⟨_, _, _, hEq⟩ := emitWatchEventsForWrite_only_watchEmitted cfg M σ0 k0 ew orig _ hW
    cases hEq
  cases mop with
  | mopWrite σDst k expr =>
    unfold execArtifactMicroOp at hMop; dsimp only at hMop
    cases h1 : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst with
    | none => simp [h1] at hMop
    | some pL =>
      cases pL with | mk _ _ =>
      cases h2 : s.mat.scopeState σDst with
      | none => simp [h1, h2] at hMop
      | some _ =>
        simp only [h1, h2] at hMop
        obtain ⟨_, hMop⟩ := ite_some_none_eq_some hMop
        injection hMop with hEvs; subst hEvs
        refine ⟨fun ℓ σ q r nrp np h => ?_, fun ℓ σ q r ent h => ?_⟩
        · rcases List.mem_cons.mp h with h1 | h2
          · cases h1
          · rcases List.mem_cons.mp h2 with h3 | h4
            · cases h3
            · exact hNotWatchC _ _ _ _ _ _ _ _ _ _ _ _ h4
        · rcases List.mem_cons.mp h with h1 | h2
          · cases h1
          · rcases List.mem_cons.mp h2 with h3 | h4
            · cases h3
            · exact hNotWatchT _ _ _ _ _ _ _ _ _ _ _ h4
  | mopDelegate spec =>
    unfold execArtifactMicroOp at hMop; dsimp only at hMop
    split at hMop
    · rename_i dEvs _ hEx
      obtain ⟨_, hMop⟩ := ite_some_none_eq_some hMop
      injection hMop with hEvs; subst hEvs
      have hNon := execCoreOp_nonClarify_nonTriage_events hEx
      refine ⟨fun ℓ σ q r nrp np h => ?_, fun ℓ σ q r ent h => ?_⟩
      · cases List.mem_cons.mp h with
        | inl hH => cases hH
        | inr hT => obtain ⟨_, hEq⟩ := hNon.1 ℓ σ q r nrp np hT; cases hEq
      · cases List.mem_cons.mp h with
        | inl hH => cases hH
        | inr hT => obtain ⟨_, _, _, hEq⟩ := hNon.2 ℓ σ q r ent hT; cases hEq
    · contradiction
  | _ =>
    unfold execArtifactMicroOp at hMop; dsimp only at hMop
    repeat (first
      | contradiction
      | (injection hMop with hEvs; subst hEvs; simp)
      | split at hMop)

theorem step_evInboundClarified_only_rootSubmitter
    {s s' : State} {lbl : Label} {ℓ : LogId} {σ : ScopeId}
    {qS : PrincipalId} {rId : InboundId} {nrp : List PrimId} {np : Value}
    (hStep : step s lbl = some s')
    (hInNew : (ℓ, CommittedEvent.evInboundClarified ℓ σ qS rId nrp np) ∈ s'.log)
    (hNotOld : (ℓ, CommittedEvent.evInboundClarified ℓ σ qS rId nrp np) ∉ s.log) :
    ∃ p auth vTgt nstTgt sstInb rec,
      lbl = .lblPrincipal p auth (.opClarifyInbound vTgt qS rId nrp np) ∧
      s.mat.nodeState vTgt = some nstTgt ∧
      nstTgt.inbScope = σ ∧
      s.mat.scopeState σ = some sstInb ∧
      mapLookup (qS, rId) sstInb.inbox = some rec ∧
      rec.rootSubmitter = p := by
  rcases step_new_event_origin hStep hInNew hNotOld with
    hBk | ⟨_, _, _, _, _, _, _, hMop, hMem⟩ |
    ⟨_, _, _, _, op, _, _, _, hEx, hMem⟩ |
    ⟨p, auth, _, op, _, _, hLbl, _, hEx, hMem⟩ |
    ⟨_, _, _, _, op, _, _, _, hEx, hMem⟩ |
    ⟨_, _, _, _, _, _, _, _, rop, _, _, _, hEx, hMem⟩
  · cases hBk
  · exfalso; exact (execArtifactMicroOp_never_clarifies_or_triages hMop).1 _ _ _ _ _ _ hMem
  · obtain ⟨vTgt, hOp⟩ := (execCoreOp_nonClarify_nonTriage_events hEx).1 _ _ _ _ _ _ hMem
    subst hOp
    obtain ⟨_, _, _, _, hRecN, _⟩ := opClarifyInbound_only_directHuman_rootSubmitter hEx
    cases hRecN
  · obtain ⟨vTgt, hOp⟩ := (execCoreOp_nonClarify_nonTriage_events hEx).1 _ _ _ _ _ _ hMem
    subst hOp
    obtain ⟨nstTgt, sstInb, rec, _, _, hNT, hSc, hLook, _, hSub, _, hEvs⟩ :=
      opClarifyInbound_only_directHuman_rootSubmitter hEx
    rw [hEvs, List.mem_singleton] at hMem
    injection hMem with _ hSig _ _ _ _
    subst hSig
    exact ⟨p, auth, vTgt, nstTgt, sstInb, rec, hLbl, hNT, rfl, hSc, hLook, hSub⟩
  · obtain ⟨vTgt, hOp⟩ := (execCoreOp_nonClarify_nonTriage_events hEx).1 _ _ _ _ _ _ hMem
    subst hOp
    obtain ⟨_, _, _, hHum, _⟩ := opClarifyInbound_only_directHuman_rootSubmitter hEx
    cases hHum
  · obtain ⟨vTgt, hOp⟩ := (execCoreOp_nonClarify_nonTriage_events hEx).1 _ _ _ _ _ _ hMem
    subst hOp
    obtain ⟨_, _, _, hHum, _⟩ := opClarifyInbound_only_directHuman_rootSubmitter hEx
    cases hHum

/- @tracks M32 -> [C2, P9, P10, P20, P21, P22, P23] -/
theorem evalReadInbound_submitterAndStewards_only_authorized
    {s : State} {caller : ActorId} {chain? : Option (List DelegationId)}
    {vTgt : NodeId} {pQSender : PrincipalId} {reqId : InboundId} {rec : InboundRecord}
    (hRead : evalReadInbound s caller chain? vTgt pQSender reqId = some rec)
    (hVis : rec.vis = Visibility.submitterAndStewards) :
    ∃ nstTgt sstInb pRead cEff,
      s.mat.nodeState vTgt = some nstTgt ∧
      s.mat.scopeState nstTgt.inbScope = some sstInb ∧
      mapLookup (pQSender, reqId) sstInb.inbox = some rec ∧
      liveAuthOnScope s.cfg s.mat caller chain? nstTgt.inbScope = some (pRead, cEff) ∧
      (pRead ∈ sstInb.admins ∨ vTgt ∈ cEff.triageNodes ∨
       pRead = rec.rootSubmitter ∨ pRead ∈ rec.forwarders) := by
  unfold evalReadInbound at hRead
  cases hNT : s.mat.nodeState vTgt with
  | none => simp [hNT] at hRead
  | some nstTgt =>
    simp only [hNT] at hRead
    cases hSc : s.mat.scopeState nstTgt.inbScope with
    | none => simp [hSc] at hRead
    | some sstInb =>
      cases hLA : liveAuthOnScope s.cfg s.mat caller chain? nstTgt.inbScope with
      | none => simp [hSc, hLA] at hRead
      | some authPair =>
        rcases authPair with ⟨pRead, cEff⟩
        simp only [hSc, hLA] at hRead
        cases hLook : mapLookup (pQSender, reqId) sstInb.inbox with
        | none => simp [hLook] at hRead
        | some rec0 =>
          simp only [hLook] at hRead
          have hExtract :
              rec0 = rec ∧
              (vTgt ∈ cEff.triageNodes ∨
               visAllows rec0.vis sstInb.admins (setInsert rec0.rootSubmitter rec0.forwarders) pRead = true) := by
            cases caller with
            | root _ =>
              cases chain? with
              | none =>
                dsimp only at hRead
                by_cases hVis0 : visAllows rec0.vis sstInb.admins (setInsert rec0.rootSubmitter rec0.forwarders) pRead = true
                · simp only [hVis0, ↓reduceIte] at hRead
                  injection hRead with hRecEq
                  exact ⟨hRecEq, Or.inr hVis0⟩
                · have hVisF := Bool.eq_false_iff.mpr hVis0
                  simp only [hVisF, Bool.false_eq_true, ↓reduceIte] at hRead
                  by_cases hTri0 : vTgt ∈ cEff.triageNodes
                  · simp only [hTri0, decide_true, ↓reduceIte] at hRead
                    cases hCR : checkScopeRead s.cfg s.mat (.root pRead) none nstTgt.inbScope with
                    | none => rw [hCR] at hRead; simp at hRead
                    | some eMin =>
                      rw [hCR] at hRead; dsimp only at hRead
                      obtain ⟨_, hEq⟩ := ite_some_none_eq_some hRead
                      injection hEq with hRecEq
                      exact ⟨hRecEq, Or.inl hTri0⟩
                  · simp [hTri0] at hRead
              | some _ => simp at hRead
            | agent a =>
              cases chain? with
              | none => simp at hRead
              | some C =>
                dsimp only at hRead
                cases hCR : checkScopeRead s.cfg s.mat (.agent a) (some C) nstTgt.inbScope with
                | none => rw [hCR] at hRead; simp at hRead
                | some eMin =>
                  rw [hCR] at hRead; dsimp only at hRead
                  obtain ⟨hConj, hEq⟩ := ite_some_none_eq_some hRead
                  injection hEq with hRecEq
                  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hConj
                  exact ⟨hRecEq, hConj.1⟩
          rcases hExtract with ⟨hRecEq, hTriOrVis⟩
          subst hRecEq
          cases hTriOrVis with
          | inl hTri =>
            exact ⟨nstTgt, sstInb, pRead, cEff, rfl, hSc, hLook, hLA, Or.inr (Or.inl hTri)⟩
          | inr hVisOk =>
            rw [hVis] at hVisOk
            unfold Visibility.submitterAndStewards visAllows at hVisOk
            simp only [Bool.true_and, List.not_mem_nil, decide_false, Bool.or_false,
              Bool.or_eq_true, decide_eq_true_eq] at hVisOk
            cases hVisOk with
            | inl hAdm =>
              exact ⟨nstTgt, sstInb, pRead, cEff, rfl, hSc, hLook, hLA, Or.inl hAdm⟩
            | inr hLin =>
              cases (mem_setInsert rec0.rootSubmitter pRead rec0.forwarders).mp hLin with
              | inl hRoot =>
                exact ⟨nstTgt, sstInb, pRead, cEff, rfl, hSc, hLook, hLA, Or.inr (Or.inr (Or.inl hRoot))⟩
              | inr hFwd =>
                exact ⟨nstTgt, sstInb, pRead, cEff, rfl, hSc, hLook, hLA, Or.inr (Or.inr (Or.inr hFwd))⟩

/- @tracks M32 -> [C2, P9, P10, P20, P21, P22, P23] -/
theorem evalReadInbound_agent_respects_watermark
    {s : State} {a : AgentId} {C : List DelegationId}
    {vTgt : NodeId} {pQSender : PrincipalId} {reqId : InboundId} {rec : InboundRecord}
    (hRead : evalReadInbound s (.agent a) (some C) vTgt pQSender reqId = some rec) :
    ∃ nstTgt eMin,
      s.mat.nodeState vTgt = some nstTgt ∧
      checkScopeRead s.cfg s.mat (.agent a) (some C) nstTgt.inbScope = some eMin ∧
      rec.writeEpoch ≥ eMin := by
  unfold evalReadInbound at hRead
  cases hNT : s.mat.nodeState vTgt with
  | none => simp [hNT] at hRead
  | some nstTgt =>
    simp only [hNT] at hRead
    cases hSc : s.mat.scopeState nstTgt.inbScope with
    | none => simp [hSc] at hRead
    | some sstInb =>
      cases hLA : liveAuthOnScope s.cfg s.mat (.agent a) (some C) nstTgt.inbScope with
      | none => simp [hSc, hLA] at hRead
      | some authPair =>
        rcases authPair with ⟨_, _⟩
        simp only [hSc, hLA] at hRead
        cases hLook : mapLookup (pQSender, reqId) sstInb.inbox with
        | none => simp [hLook] at hRead
        | some rec0 =>
          simp only [hLook] at hRead
          cases hCR : checkScopeRead s.cfg s.mat (.agent a) (some C) nstTgt.inbScope with
          | none => rw [hCR] at hRead; simp at hRead
          | some eMin =>
            rw [hCR] at hRead; dsimp only at hRead
            obtain ⟨hConj, hEq⟩ := ite_some_none_eq_some hRead
            injection hEq with hRecEq; subst hRecEq
            simp only [Bool.and_eq_true, decide_eq_true_eq] at hConj
            exact ⟨nstTgt, eMin, rfl, hCR, hConj.2⟩

/- @tracks M32 -> [C2, P9, P10, P20, P21, P22, P23] -/
theorem evalReadInbound_submitterAndStewards_unrelated_none
    {s : State} {caller : ActorId} {chain? : Option (List DelegationId)}
    {vTgt : NodeId} {pQSender : PrincipalId} {reqId : InboundId}
    {nstTgt : NodeLocalState} {sstInb : ScopeLocalState} {rec : InboundRecord}
    {p_j : PrincipalId} {cEff : CapMask}
    (hNT : s.mat.nodeState vTgt = some nstTgt)
    (hSc : s.mat.scopeState nstTgt.inbScope = some sstInb)
    (hLook : mapLookup (pQSender, reqId) sstInb.inbox = some rec)
    (hVis : rec.vis = Visibility.submitterAndStewards)
    (hLA : liveAuthOnScope s.cfg s.mat caller chain? nstTgt.inbScope = some (p_j, cEff))
    (hNotAdm : p_j ∉ sstInb.admins)
    (hNotTri : vTgt ∉ cEff.triageNodes)
    (hNotSub : p_j ≠ rec.rootSubmitter)
    (hNotFwd : p_j ∉ rec.forwarders) :
    evalReadInbound s caller chain? vTgt pQSender reqId = none := by
  cases hRes : evalReadInbound s caller chain? vTgt pQSender reqId with
  | none => rfl
  | some recOut =>
    have hRecEq : recOut = rec := by
      unfold evalReadInbound at hRes
      simp only [hNT, hSc, hLA, hLook] at hRes
      cases caller <;> cases chain? <;> dsimp only at hRes <;> try contradiction
      · split at hRes
        · injection hRes with hE'; exact hE'.symm
        · split at hRes <;> try contradiction
          split at hRes <;> try contradiction
          obtain ⟨_, hE⟩ := ite_some_none_eq_some hRes; injection hE with hE'; exact hE'.symm
      · split at hRes <;> try contradiction
        obtain ⟨_, hE⟩ := ite_some_none_eq_some hRes; injection hE with hE'; exact hE'.symm
    subst hRecEq
    obtain ⟨nst1, sst1, pR, cE, hN1, hS1, _, hL1, hOr⟩ :=
      evalReadInbound_submitterAndStewards_only_authorized hRes hVis
    rw [hNT] at hN1; injection hN1 with hNEq; subst hNEq
    rw [hSc] at hS1; injection hS1 with hSEq; subst hSEq
    rw [hLA] at hL1; injection hL1 with hPairEq
    injection hPairEq with hpEq hcEq; subst hpEq hcEq
    rcases hOr with hA | hT | hSub | hFwd
    · exfalso; exact hNotAdm hA
    · exfalso; exact hNotTri hT
    · exfalso; exact hNotSub hSub
    · exfalso; exact hNotFwd hFwd

/-- `Safe_InboxSenderIsolation` (`M32`):
    (a) Submitter provenance & immutability across `opSubmitInbound`, `mopEmitAsk`,
        dependency- & consent-gated `opForwardInbound`, and direct-human-root-exclusive
        `opClarifyInbound` (over both `execCoreOp` and full `step`);
    (b) Forwarder-aware confidentiality under `Visibility.submitterAndStewards`. -/
/- @tracks M32 -> [C2, P9, P10, P20, P21, P22, P23] -/
theorem Safe_InboxSenderIsolation (s : State) :
    (∀ caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
       vTgt reqId reqPrims payload dsh visAskRaw allowFwd evs extra,
       execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
         reactiveTaint? hopOrigin
         (.opSubmitInbound vTgt reqId reqPrims payload dsh visAskRaw allowFwd) = some (evs, extra) →
       ∃ nstTgt sstInb inbRec,
         s.mat.nodeState vTgt = some nstTgt ∧
         s.mat.scopeState nstTgt.inbScope = some sstInb ∧
         evs = [.evInboundSubmitted sstInb.homeLog nstTgt.inbScope rootPrin reqId inbRec] ∧
         inbRec.rootSubmitter = rootPrin ∧
         inbRec.quotaSender = rootPrin ∧
         inbRec.forwarders = [] ∧
         inbRec.reqPrims = dedup reqPrims) ∧
    (∀ ℓHost σHost ctx vTgt reqId reqPrims visAskRaw allowFwd expr evs,
       execArtifactMicroOp s ℓHost σHost ctx
         (.mopEmitAsk vTgt reqId reqPrims visAskRaw allowFwd expr) = some evs →
       ∃ nstTgt sstInb inbRec,
         s.mat.nodeState vTgt = some nstTgt ∧
         s.mat.scopeState nstTgt.inbScope = some sstInb ∧
         evs = [ .evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy
               , .evInboundSubmitted sstInb.homeLog nstTgt.inbScope ctx.rootPrin reqId inbRec ] ∧
         inbRec.rootSubmitter = ctx.rootPrin ∧
         inbRec.quotaSender = ctx.rootPrin ∧
         inbRec.forwarders = [] ∧
         inbRec.reqPrims = dedup reqPrims) ∧
    (∀ caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
       vMid pQSender origId vUp newId evs extra,
       execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
         reactiveTaint? hopOrigin
         (.opForwardInbound vMid pQSender origId vUp newId) = some (evs, extra) →
       ∃ nstMid nstUp sstMidInb sstMidExp sstUpInb cMid orig fwdRec,
         s.mat.nodeState vMid = some nstMid ∧
         s.mat.nodeState vUp = some nstUp ∧
         s.mat.scopeState nstMid.inbScope = some sstMidInb ∧
         s.mat.scopeState nstMid.expScope = some sstMidExp ∧
         s.mat.scopeState nstUp.inbScope = some sstUpInb ∧
         capAtScope nstMid.inbScope = some cMid ∧
         mapLookup (pQSender, origId) sstMidInb.inbox = some orig ∧
         evs = [.evInboundSubmitted sstUpInb.homeLog nstUp.inbScope rootPrin newId fwdRec] ∧
         fwdRec.rootSubmitter = orig.rootSubmitter ∧
         fwdRec.reqPrims = orig.reqPrims ∧
         fwdRec.forwarders = setInsert rootPrin orig.forwarders ∧
         sstMidExp.deps.any (fun (vDep, _) => vDep == vUp) = true ∧
         (Visibility.isPublic orig.vis = true ∨ isDirectHuman = true ∨
          orig.allowUpstreamForward = true ∨
          (nstMid.inbScope, DeclassTarget.toInbox vUp) ∈ cMid.declassifyEdges)) ∧
    (∀ caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
       vTgt pQSender reqId newReqPrims newPayload evs extra,
       execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
         reactiveTaint? hopOrigin
         (.opClarifyInbound vTgt pQSender reqId newReqPrims newPayload) = some (evs, extra) →
       ∃ nstTgt sstInb rec,
         isDirectHuman = true ∧
         scopeRecNode? = none ∧
         s.mat.nodeState vTgt = some nstTgt ∧
         s.mat.scopeState nstTgt.inbScope = some sstInb ∧
         mapLookup (pQSender, reqId) sstInb.inbox = some rec ∧
         rec.rootSubmitter = rootPrin) ∧
    (∀ lbl s' ℓ σ qS rId nrp np,
       step s lbl = some s' →
       (ℓ, .evInboundClarified ℓ σ qS rId nrp np) ∈ s'.log →
       (ℓ, .evInboundClarified ℓ σ qS rId nrp np) ∉ s.log →
       ∃ p auth vTgt nstTgt sstInb rec,
         lbl = .lblPrincipal p auth (.opClarifyInbound vTgt qS rId nrp np) ∧
         s.mat.nodeState vTgt = some nstTgt ∧
         nstTgt.inbScope = σ ∧
         s.mat.scopeState σ = some sstInb ∧
         mapLookup (qS, rId) sstInb.inbox = some rec ∧
         rec.rootSubmitter = p) ∧
    (∀ caller chain? vTgt pQSender reqId rec,
       evalReadInbound s caller chain? vTgt pQSender reqId = some rec →
       rec.vis = Visibility.submitterAndStewards →
       ∃ nstTgt sstInb pRead cEff,
         s.mat.nodeState vTgt = some nstTgt ∧
         s.mat.scopeState nstTgt.inbScope = some sstInb ∧
         mapLookup (pQSender, reqId) sstInb.inbox = some rec ∧
         liveAuthOnScope s.cfg s.mat caller chain? nstTgt.inbScope = some (pRead, cEff) ∧
         (pRead ∈ sstInb.admins ∨ vTgt ∈ cEff.triageNodes ∨
          pRead = rec.rootSubmitter ∨ pRead ∈ rec.forwarders)) ∧
    (∀ caller chain? vTgt pQSender reqId nstTgt sstInb rec p_j cEff,
       s.mat.nodeState vTgt = some nstTgt →
       s.mat.scopeState nstTgt.inbScope = some sstInb →
       mapLookup (pQSender, reqId) sstInb.inbox = some rec →
       rec.vis = Visibility.submitterAndStewards →
       liveAuthOnScope s.cfg s.mat caller chain? nstTgt.inbScope = some (p_j, cEff) →
       p_j ∉ sstInb.admins →
       vTgt ∉ cEff.triageNodes →
       p_j ≠ rec.rootSubmitter →
       p_j ∉ rec.forwarders →
       evalReadInbound s caller chain? vTgt pQSender reqId = none) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
      vTgt reqId reqPrims payload dsh visAskRaw allowFwd evs extra hExec
    obtain ⟨nstTgt, sstInb, _, inbRec, _, hNT, hSc, _, _, _, _, hEvs, hR, hQ, hF, hP, _⟩ :=
      opSubmitInbound_provenance_and_quota hExec
    exact ⟨nstTgt, sstInb, inbRec, hNT, hSc, hEvs, hR, hQ, hF, hP⟩
  · intro ℓHost σHost ctx vTgt reqId reqPrims visAskRaw allowFwd expr evs hMop
    obtain ⟨nstTgt, sstInb, _, inbRec, hNT, hSc, _, _, _, _, hEvs, hR, hQ, hF, hP, _⟩ :=
      mopEmitAsk_provenance_and_quota hMop
    exact ⟨nstTgt, sstInb, inbRec, hNT, hSc, hEvs, hR, hQ, hF, hP⟩
  · intro caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
      vMid pQSender origId vUp newId evs extra hExec
    obtain ⟨nstMid, nstUp, sstMidInb, sstMidExp, sstUpInb, cMid, orig, _, fwdRec,
      _, hNM, hNU, hS1, hS2, hS3, hC1, hOrig, _, _, _, hDep, hCons, _, _, _, hEvs, hR, hP, hF, _⟩ :=
      opForwardInbound_provenance_dep_and_quota hExec
    exact ⟨nstMid, nstUp, sstMidInb, sstMidExp, sstUpInb, cMid, orig, fwdRec,
      hNM, hNU, hS1, hS2, hS3, hC1, hOrig, hEvs, hR, hP, hF, hDep, hCons⟩
  · intro caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
      vTgt pQSender reqId newReqPrims newPayload evs extra hExec
    obtain ⟨nstTgt, sstInb, rec, hHum, hRecN, hNT, hSc, hLook, _, hSub, _, _⟩ :=
      opClarifyInbound_only_directHuman_rootSubmitter hExec
    exact ⟨nstTgt, sstInb, rec, hHum, hRecN, hNT, hSc, hLook, hSub⟩
  · intro lbl s' ℓ σ qS rId nrp np hStep hIn hNot
    exact step_evInboundClarified_only_rootSubmitter hStep hIn hNot
  · intro caller chain? vTgt pQSender reqId rec hRead hVis
    exact evalReadInbound_submitterAndStewards_only_authorized hRead hVis
  · intro caller chain? vTgt pQSender reqId nstTgt sstInb rec p_j cEff
      hNT hSc hLook hVis hLA hNA hNTr hNS hNF
    exact evalReadInbound_submitterAndStewards_unrelated_none
      hNT hSc hLook hVis hLA hNA hNTr hNS hNF

/-! ### `Safe_NoReplySpoofing` (`M32`) -/

def triageWitnessCheck (cfg : Config) (M : MatState) (vTgt : NodeId)
    (rec : InboundRecord) (triClass : TriClass) : Bool :=
  match triClass with
  | .cat1 ptrs => (!ptrs.isEmpty) && checkCat1Pointers cfg M vTgt rec.rootSubmitter ptrs
  | .cat2 _ foundPtrs watchPtr? =>
    subsetOf rec.reqPrims cfg.uDep &&
    checkCat1Pointers cfg M vTgt rec.rootSubmitter foundPtrs &&
    (match watchPtr? with
     | none => true
     | some (σW, _) =>
       match M.scopeState σW with
       | some sstW => (sstW.owner == vTgt) && (checkScopeRead cfg M (.root rec.rootSubmitter) none σW).isSome
       | none => false)
  | .cat3 uObs => decide (uObs ∈ rec.reqPrims) && (!decide (uObs ∈ cfg.uDep))

theorem opTriageInbound_inv
    {s : State} {caller : ActorId} {rootPrin : PrincipalId}
    {chain? : Option (List DelegationId)} {capAtScope : ScopeId → Option CapMask}
    {isDirectHuman : Bool} {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {vTgt : NodeId} {pQSender : PrincipalId} {reqId : InboundId}
    {triClass : TriClass} {closeFlag : Bool} {evs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
      reactiveTaint? hopOrigin
      (.opTriageInbound vTgt pQSender reqId triClass closeFlag) = some (evs, extra)) :
    ∃ nstTgt sstInb cEff rec,
      scopeRecNode? = none ∧
      s.mat.nodeState vTgt = some nstTgt ∧
      s.mat.scopeState nstTgt.inbScope = some sstInb ∧
      capAtScope nstTgt.inbScope = some cEff ∧
      vTgt ∈ cEff.triageNodes ∧
      mapLookup (pQSender, reqId) sstInb.inbox = some rec ∧
      rec.isOpen = true ∧
      extra = 0 ∧
      evs = .evInboundTriaged sstInb.homeLog nstTgt.inbScope pQSender reqId
              { responderRoot := rootPrin
                triClass := triClass
                replyEpoch := sstInb.scopeEpoch + 1
                closedAsk := closeFlag } ::
            emitWatchEventsForWrite s.cfg s.mat nstTgt.inbScope ⟨reqId.val⟩
              (sstInb.scopeEpoch + 1) hopOrigin ∧
      triageWitnessCheck s.cfg s.mat vTgt rec triClass = true := by
  unfold execCoreOp at hExec
  dsimp only at hExec
  obtain ⟨hNoRec, hExec⟩ := ite_none_eq_some hExec
  have hRecNone : scopeRecNode? = none := isSome_false_eq_none hNoRec
  cases hNT : s.mat.nodeState vTgt with
  | none => simp [hNT] at hExec
  | some nstTgt =>
    simp only [hNT] at hExec
    cases hSc : s.mat.scopeState nstTgt.inbScope with
    | none => simp [hSc] at hExec
    | some sstInb =>
      cases hCap : capAtScope nstTgt.inbScope with
      | none => simp [hSc, hCap] at hExec
      | some cEff =>
        simp only [hSc, hCap] at hExec
        obtain ⟨hTriTaint, hExec⟩ := ite_none_eq_some hExec
        simp only [Bool.or_eq_false_iff, Bool.not_eq_false', decide_eq_true_eq] at hTriTaint
        cases hLook : mapLookup (pQSender, reqId) sstInb.inbox with
        | none => simp [hLook] at hExec
        | some rec =>
          simp only [hLook] at hExec
          obtain ⟨hOpen, hExec⟩ := ite_none_eq_some hExec
          simp only [Bool.not_eq_false'] at hOpen
          obtain ⟨hWit, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hPair
          injection hPair with hEvs hExtra
          exact ⟨nstTgt, sstInb, cEff, rec, hRecNone, rfl, hSc, hCap, hTriTaint.1,
            hLook, hOpen, hExtra.symm, hEvs.symm, hWit⟩

theorem execCoreOp_evInboundTriaged_inv
    {s : State} {caller : ActorId} {rootPrin : PrincipalId}
    {chain? : Option (List DelegationId)} {capAtScope : ScopeId → Option CapMask}
    {isDirectHuman : Bool} {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {op : CoreOp} {evs : List CommittedEvent} {extra : Nat}
    {ℓ : LogId} {σ : ScopeId} {pQSender : PrincipalId} {reqId : InboundId} {entry : TriageEntry}
    (hExec : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
      reactiveTaint? hopOrigin op = some (evs, extra))
    (hMem : .evInboundTriaged ℓ σ pQSender reqId entry ∈ evs) :
    ∃ vTgt triClass closeFlag nstTgt sstInb cEff rec,
      op = .opTriageInbound vTgt pQSender reqId triClass closeFlag ∧
      scopeRecNode? = none ∧
      s.mat.nodeState vTgt = some nstTgt ∧
      nstTgt.inbScope = σ ∧
      s.mat.scopeState σ = some sstInb ∧
      capAtScope nstTgt.inbScope = some cEff ∧
      vTgt ∈ cEff.triageNodes ∧
      mapLookup (pQSender, reqId) sstInb.inbox = some rec ∧
      rec.isOpen = true ∧
      entry.responderRoot = rootPrin ∧
      entry.triClass = triClass ∧
      entry.closedAsk = closeFlag ∧
      triageWitnessCheck s.cfg s.mat vTgt rec triClass = true := by
  obtain ⟨vTgt, tc, cf, hOp⟩ := (execCoreOp_nonClarify_nonTriage_events hExec).2 _ _ _ _ _ hMem
  subst hOp
  obtain ⟨nstTgt, sstInb, cEff, rec, hRecN, hNT, hSc, hCap, hTri, hLook, hOpen, _, hEvs, hWit⟩ :=
    opTriageInbound_inv hExec
  rw [hEvs] at hMem
  cases List.mem_cons.mp hMem with
  | inr hW =>
    obtain ⟨_, _, _, hEq⟩ := emitWatchEventsForWrite_only_watchEmitted _ _ _ _ _ _ _ hW
    cases hEq
  | inl hHead =>
    injection hHead with _ hSig _ _ hEnt
    subst hSig hEnt
    exact ⟨vTgt, tc, cf, nstTgt, sstInb, cEff, rec, rfl, hRecN, hNT, rfl, hSc, hCap,
      hTri, hLook, hOpen, rfl, rfl, rfl, hWit⟩

theorem step_evInboundTriaged_inv
    {s s' : State} {lbl : Label} {ℓ : LogId} {σ : ScopeId}
    {pQSender : PrincipalId} {reqId : InboundId} {entry : TriageEntry}
    (hStep : step s lbl = some s')
    (hInNew : (ℓ, CommittedEvent.evInboundTriaged ℓ σ pQSender reqId entry) ∈ s'.log)
    (hNotOld : (ℓ, CommittedEvent.evInboundTriaged ℓ σ pQSender reqId entry) ∉ s.log) :
    ∃ caller chain? vTgt nstTgt sstInb rec cEff,
      s.mat.nodeState vTgt = some nstTgt ∧
      nstTgt.inbScope = σ ∧
      s.mat.scopeState σ = some sstInb ∧
      mapLookup (pQSender, reqId) sstInb.inbox = some rec ∧
      rec.isOpen = true ∧
      liveAuthOnScope s.cfg s.mat caller chain? nstTgt.inbScope = some (entry.responderRoot, cEff) ∧
      vTgt ∈ cEff.triageNodes ∧
      triageWitnessCheck s.cfg s.mat vTgt rec entry.triClass = true := by
  rcases step_new_event_origin hStep hInNew hNotOld with
    hBk | ⟨_, _, _, _, _, _, _, hMop, hMem⟩ |
    ⟨_, _, _, _, _, _, _, _, hEx, hMem⟩ |
    ⟨p, _, _, _, _, _, _, _, hEx, hMem⟩ |
    ⟨a, chain, _, p0, _, _, _, _, hEx, hMem⟩ |
    ⟨_, a, chainAct, _, pWatch, _, _, _, _, _, _, _, hEx, hMem⟩
  · cases hBk
  · exfalso; exact (execArtifactMicroOp_never_clarifies_or_triages hMop).2 _ _ _ _ _ hMem
  · obtain ⟨_, _, _, _, _, _, _, _, hRecN, _⟩ := execCoreOp_evInboundTriaged_inv hEx hMem
    cases hRecN
  · obtain ⟨vTgt, tc, cf, nstTgt, sstInb, cEff, rec, _, _, hNT, hSig, hSc, hCap, hTri, hLook, hOpen, hResp, hTc, _, hWit⟩ :=
      execCoreOp_evInboundTriaged_inv hEx hMem
    injection hCap with hcEq; subst hcEq
    rw [hTc]
    refine ⟨.root p, none, vTgt, nstTgt, sstInb, rec, rootAuthOnScope s.cfg s.mat p nstTgt.inbScope,
      hNT, hSig, hSc, hLook, hOpen, ?_, hTri, hWit⟩
    rw [hResp]; rfl
  · obtain ⟨vTgt, tc, cf, nstTgt, sstInb, cEff, rec, _, _, hNT, hSig, hSc, hCap, hTri, hLook, hOpen, hResp, hTc, _, hWit⟩ :=
      execCoreOp_evInboundTriaged_inv hEx hMem
    rw [hTc]
    refine ⟨.agent a, some chain, vTgt, nstTgt, sstInb, rec, cEff,
      hNT, hSig, hSc, hLook, hOpen, ?_, hTri, hWit⟩
    rw [hResp]
    exact chainRootCapFn_to_liveAuth hCap
  · obtain ⟨vTgt, tc, cf, nstTgt, sstInb, cEff, rec, _, _, hNT, hSig, hSc, hCap, hTri, hLook, hOpen, hResp, hTc, _, hWit⟩ :=
      execCoreOp_evInboundTriaged_inv hEx hMem
    rw [hTc]
    refine ⟨.agent a, some chainAct, vTgt, nstTgt, sstInb, rec, cEff,
      hNT, hSig, hSc, hLook, hOpen, ?_, hTri, hWit⟩
    rw [hResp]
    exact chainRootCapFn_to_liveAuth hCap

/-- `Safe_NoReplySpoofing` (`M32`):
    (1) `execArtifactMicroOp` never emits `.evInboundTriaged`;
    (2) Every `execCoreOp` transition emitting `.evInboundTriaged` must be `.opTriageInbound vTgt ...`
        with `capAtScope nstTgt.inbScope = some cEff` and `vTgt ∈ cEff.triageNodes`;
    (3) Across ALL `step` labels, appending `.evInboundTriaged` requires live
        `liveAuthOnScope ... nstTgt.inbScope = some (entry.responderRoot, cEff)` with
        `vTgt ∈ cEff.triageNodes`. -/
/- @tracks M32 -> [C2, P9, P10, P20, P21, P22, P23] -/
theorem Safe_NoReplySpoofing (s : State) :
    (∀ ℓHost σHost ctx mop evs,
       execArtifactMicroOp s ℓHost σHost ctx mop = some evs →
       ∀ ℓ σ q r ent, CommittedEvent.evInboundTriaged ℓ σ q r ent ∉ evs) ∧
    (∀ caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
       op evs extra ℓ σ pQSender reqId entry,
       execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
         reactiveTaint? hopOrigin op = some (evs, extra) →
       CommittedEvent.evInboundTriaged ℓ σ pQSender reqId entry ∈ evs →
       ∃ vTgt triClass closeFlag nstTgt cEff,
         op = .opTriageInbound vTgt pQSender reqId triClass closeFlag ∧
         s.mat.nodeState vTgt = some nstTgt ∧
         nstTgt.inbScope = σ ∧
         capAtScope nstTgt.inbScope = some cEff ∧
         vTgt ∈ cEff.triageNodes) ∧
    (∀ lbl s' ℓ σ pQSender reqId entry,
       step s lbl = some s' →
       (ℓ, CommittedEvent.evInboundTriaged ℓ σ pQSender reqId entry) ∈ s'.log →
       (ℓ, CommittedEvent.evInboundTriaged ℓ σ pQSender reqId entry) ∉ s.log →
       ∃ caller chain? vTgt nstTgt cEff,
         s.mat.nodeState vTgt = some nstTgt ∧
         nstTgt.inbScope = σ ∧
         liveAuthOnScope s.cfg s.mat caller chain? nstTgt.inbScope = some (entry.responderRoot, cEff) ∧
         vTgt ∈ cEff.triageNodes) := by
  refine ⟨?_, ?_, ?_⟩
  · intro ℓHost σHost ctx mop evs hMop
    exact (execArtifactMicroOp_never_clarifies_or_triages hMop).2
  · intro caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
      op evs extra ℓ σ pQSender reqId entry hExec hMem
    obtain ⟨vTgt, tc, cf, nstTgt, _, cEff, _, hOp, _, hNT, hSig, _, hCap, hTri, _⟩ :=
      execCoreOp_evInboundTriaged_inv hExec hMem
    exact ⟨vTgt, tc, cf, nstTgt, cEff, hOp, hNT, hSig, hCap, hTri⟩
  · intro lbl s' ℓ σ pQSender reqId entry hStep hIn hNot
    obtain ⟨caller, chain?, vTgt, nstTgt, _, _, cEff, hNT, hSig, _, _, _, hLA, hTri, _⟩ :=
      step_evInboundTriaged_inv hStep hIn hNot
    exact ⟨caller, chain?, vTgt, nstTgt, cEff, hNT, hSig, hLA, hTri⟩

/-! ### `Safe_PerSenderQuotaNonStarvation` & `Reach_ReadOnlyCrossNodeSubmission` (`M32`) -/

theorem filter_openSender_mapErase_ne {qFlood p_k : PrincipalId} (hNe : qFlood ≠ p_k)
    (reqId : InboundId) (inbox : List ((PrincipalId × InboundId) × InboundRecord)) :
    (mapErase (qFlood, reqId) inbox).filter (fun ((ps, _), rec) => (ps == p_k) && rec.isOpen) =
    inbox.filter (fun ((ps, _), rec) => (ps == p_k) && rec.isOpen) := by
  induction inbox with
  | nil => rfl
  | cons hd tl ih =>
    rcases hd with ⟨⟨ps, rid⟩, rec⟩
    unfold mapErase
    by_cases hKey : (qFlood, reqId) = (ps, rid)
    · simp only [hKey, ↓reduceIte]
      injection hKey with hPs hRid
      subst hPs hRid
      have hBeqF : (qFlood == p_k) = false := beq_eq_false_iff_ne.mpr hNe
      rw [List.filter_cons]
      simp only [hBeqF, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
      exact ih
    · simp only [hKey, ↓reduceIte, List.filter_cons]
      by_cases hKeep : ((ps == p_k) && rec.isOpen) = true
      · simp only [hKeep, ↓reduceIte, ih]
      · have hKeepF : ((ps == p_k) && rec.isOpen) = false := Bool.eq_false_iff.mpr hKeep
        simp only [hKeepF, Bool.false_eq_true, ↓reduceIte, ih]

theorem filter_openSender_mapSet_ne {qFlood p_k : PrincipalId} (hNe : qFlood ≠ p_k)
    (reqId : InboundId) (inbRec : InboundRecord)
    (inbox : List ((PrincipalId × InboundId) × InboundRecord)) :
    (mapSet (qFlood, reqId) inbRec inbox).filter (fun ((ps, _), rec) => (ps == p_k) && rec.isOpen) =
    inbox.filter (fun ((ps, _), rec) => (ps == p_k) && rec.isOpen) := by
  unfold mapSet
  have hBeqF : (qFlood == p_k) = false := beq_eq_false_iff_ne.mpr hNe
  rw [List.filter_cons]
  simp only [hBeqF, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
  exact filter_openSender_mapErase_ne hNe reqId inbox

theorem bumpScopeEpoch_inbox (sst : ScopeLocalState) :
    (bumpScopeEpoch sst).inbox = sst.inbox := by
  by_cases hR : sst.role == .exp <;> simp [bumpScopeEpoch, hR]

theorem openInboundCount_submit_other_sender_invariant
    (sstInb : ScopeLocalState) {qFlood p_k : PrincipalId} (hNe : qFlood ≠ p_k)
    (reqId : InboundId) (inbRec : InboundRecord) :
    openInboundCount
      (bumpScopeEpoch { sstInb with inbox := mapSet (qFlood, reqId) inbRec sstInb.inbox })
      p_k =
    openInboundCount sstInb p_k := by
  unfold openInboundCount
  rw [bumpScopeEpoch_inbox]
  dsimp only
  rw [filter_openSender_mapSet_ne hNe]

theorem applyPolicyPatch_setQuota_preserves_inbox (sst : ScopeLocalState) (newQuota : InboundQuota) :
    (applyPolicyPatch sst (.setQuota newQuota)).quota = newQuota ∧
    (applyPolicyPatch sst (.setQuota newQuota)).inbox = sst.inbox := by
  unfold applyPolicyPatch
  dsimp only
  refine ⟨?_, bumpScopeEpoch_inbox _⟩
  by_cases hR : sst.role == .exp <;> simp [bumpScopeEpoch, hR]

/-- `Safe_PerSenderQuotaNonStarvation` (`M32`):
    (a) Every accepted `opSubmitInbound`, `opForwardInbound`, and `mopEmitAsk` enforces
        `withinBound (openInboundCount + 1) maxOpenPerSender` and Floor-computed
        `withinBound (payloadSize payload) maxPayloadUnits` (ignoring `_declaredSizeHint`),
        and dynamic quota updates via `opManagePolicy` preserve `MatPlacementWF`, `WF`, and
        existing inbox records;
    (b) Submissions (even unbounded flooding) by any `qFlood ≠ p_k` leave `openInboundCount _ p_k`
        strictly invariant across `mapSet` and `applyLocal (.evInboundSubmitted ...)`. -/
/- @tracks M32 -> [C2, P9, P10, P20, P21, P22, P23] -/
theorem Safe_PerSenderQuotaNonStarvation :
    (∀ s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
       vTgt reqId reqPrims payload hint visAskRaw allowFwd evs extra,
       execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
         reactiveTaint? hopOrigin
         (.opSubmitInbound vTgt reqId reqPrims payload hint visAskRaw allowFwd) = some (evs, extra) →
       (∀ hint2,
          execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
            reactiveTaint? hopOrigin
            (.opSubmitInbound vTgt reqId reqPrims payload hint2 visAskRaw allowFwd) = some (evs, extra)) ∧
       ∃ nstTgt sstInb,
         s.mat.nodeState vTgt = some nstTgt ∧
         s.mat.scopeState nstTgt.inbScope = some sstInb ∧
         withinBound (openInboundCount sstInb rootPrin + 1) sstInb.quota.maxOpenPerSender = true ∧
         withinBound (payloadSize payload) sstInb.quota.maxPayloadUnits = true) ∧
    (∀ s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
       vMid pQSender origId vUp newId evs extra,
       execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
         reactiveTaint? hopOrigin
         (.opForwardInbound vMid pQSender origId vUp newId) = some (evs, extra) →
       ∃ nstMid nstUp sstMidInb sstUpInb orig,
         s.mat.nodeState vMid = some nstMid ∧
         s.mat.nodeState vUp = some nstUp ∧
         s.mat.scopeState nstMid.inbScope = some sstMidInb ∧
         s.mat.scopeState nstUp.inbScope = some sstUpInb ∧
         mapLookup (pQSender, origId) sstMidInb.inbox = some orig ∧
         withinBound (openInboundCount sstUpInb rootPrin + 1) sstUpInb.quota.maxOpenPerSender = true ∧
         withinBound (payloadSize orig.payload) sstUpInb.quota.maxPayloadUnits = true) ∧
    (∀ s ℓHost σHost ctx vTgt reqId reqPrims visAskRaw allowFwd expr evs,
       execArtifactMicroOp s ℓHost σHost ctx
         (.mopEmitAsk vTgt reqId reqPrims visAskRaw allowFwd expr) = some evs →
       ∃ nstTgt sstInb,
         s.mat.nodeState vTgt = some nstTgt ∧
         s.mat.scopeState nstTgt.inbScope = some sstInb ∧
         withinBound (openInboundCount sstInb ctx.rootPrin + 1) sstInb.quota.maxOpenPerSender = true ∧
         withinBound (payloadSize (evalExpr expr ctx.readBuf)) sstInb.quota.maxPayloadUnits = true) ∧
    (∀ cfg s s' lbl,
       Reachable cfg s →
       step s lbl = some s' →
       MatPlacementWF s'.cfg s'.mat ∧ WF s' ∧
       ∀ sst newQ,
         (applyPolicyPatch sst (.setQuota newQ)).quota = newQ ∧
         (applyPolicyPatch sst (.setQuota newQ)).inbox = sst.inbox) ∧
    (∀ cfg ℓ st σ sstInb qFlood p_k reqId inbRec,
       qFlood ≠ p_k →
       mapLookup σ st.scopes = some sstInb →
       ∃ sstInb',
         mapLookup σ (applyLocal cfg ℓ st (.evInboundSubmitted ℓ σ qFlood reqId inbRec)).scopes =
           some sstInb' ∧
         openInboundCount sstInb' p_k = openInboundCount sstInb p_k) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
      vTgt reqId reqPrims payload hint visAskRaw allowFwd evs extra hExec
    obtain ⟨nstTgt, sstInb, _, _, _, hNT, hSc, _, _, hQ1, hQ2, _⟩ :=
      opSubmitInbound_provenance_and_quota hExec
    refine ⟨fun hint2 => ?_, nstTgt, sstInb, hNT, hSc, hQ1, hQ2⟩
    rw [← opSubmitInbound_ignores_sizeHint s caller rootPrin chain? capAtScope isDirectHuman
          scopeRecNode? reactiveTaint? hopOrigin vTgt reqId reqPrims payload hint hint2 visAskRaw allowFwd]
    exact hExec
  · intro s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
      vMid pQSender origId vUp newId evs extra hExec
    obtain ⟨nstMid, nstUp, sstMidInb, _, sstUpInb, _, orig, _, _,
      _, hNM, hNU, hS1, _, hS3, _, hOrig, _, _, _, _, _, _, hQ1, hQ2, _⟩ :=
      opForwardInbound_provenance_dep_and_quota hExec
    exact ⟨nstMid, nstUp, sstMidInb, sstUpInb, orig, hNM, hNU, hS1, hS3, hOrig, hQ1, hQ2⟩
  · intro s ℓHost σHost ctx vTgt reqId reqPrims visAskRaw allowFwd expr evs hMop
    obtain ⟨nstTgt, sstInb, _, _, hNT, hSc, _, _, hQ1, hQ2, _⟩ :=
      mopEmitAsk_provenance_and_quota hMop
    exact ⟨nstTgt, sstInb, hNT, hSc, hQ1, hQ2⟩
  · intro cfg s s' lbl hReach hStep
    obtain ⟨hValid, trace, hSteps0⟩ := hReach
    have hReach' : Reachable cfg s' :=
      ⟨hValid, trace ++ [lbl], Steps_append hSteps0 (Steps.cons hStep (Steps.nil s'))⟩
    obtain ⟨_, hPs', hWFs'⟩ := reachable_placement_and_WF hReach'
    exact ⟨hPs', hWFs', applyPolicyPatch_setQuota_preserves_inbox⟩
  · intro cfg ℓ st σ sstInb qFlood p_k reqId inbRec hNe hLook
    unfold applyLocal
    dsimp only [eventStream]
    simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte, hLook]
    refine ⟨bumpScopeEpoch { sstInb with inbox := mapSet (qFlood, reqId) inbRec sstInb.inbox },
      mapLookup_set_self σ _ st.scopes,
      openInboundCount_submit_other_sender_invariant sstInb hNe reqId inbRec⟩

/-- `Reach_ReadOnlyCrossNodeSubmission` (`M32`):
    Genuine multi-step `Steps` reachability witness deduced from `Falsify.H5_verified`
    via `runTrace_to_Steps`, establishing read-only cross-node submission, peer isolation,
    anti-spoofing, Floor-sized payload quota enforcement, dynamic quota lowering `16 -> 8`,
    and peer non-starvation. -/
/- @tracks M32 -> [C2, P9, P10, P20, P21, P22, P23] -/
theorem Reach_ReadOnlyCrossNodeSubmission :
    ∃ (traceFull : List Label) (s1 sAfter16 sLowered sPeerOk : State),
      Falsify.baseConfig.valid = true ∧
      Steps (initState Falsify.baseConfig) traceFull sPeerOk ∧
      WF sPeerOk ∧
      (evalReadInbound s1 (.root Falsify.pM1) none v0 Falsify.pU2 ⟨1⟩).isSome = true ∧
      (evalReadInbound s1 (.root Falsify.pU2) none v0 Falsify.pU2 ⟨1⟩).isSome = true ∧
      evalReadInbound s1 (.root Falsify.pU3) none v0 Falsify.pU2 ⟨1⟩ = none ∧
      step s1 (Falsify.mkBootLbl s1 Falsify.pU3 Falsify.skU3Boot
        (.opClarifyInbound v0 Falsify.pU2 ⟨1⟩ [Falsify.uGpuShader] (.valNat 0))) = none ∧
      step s1 (Falsify.mkBootLbl s1 Falsify.pU3 Falsify.skU3Boot
        (.opTriageInbound v0 Falsify.pU2 ⟨1⟩ (.cat2 tagMissingArtifact [] none) true)) = none ∧
      step s1 (Falsify.mkBootLbl s1 Falsify.pU3 Falsify.skU3Boot
        (.opSubmitInbound v0 ⟨999⟩ [uPure] (.valBytes 1 5000) 0 Visibility.submitterAndStewards true)) = none ∧
      step sAfter16 (Falsify.mkBootLbl sAfter16 Falsify.pU3 Falsify.skU3Boot
        (.opSubmitInbound v0 ⟨17⟩ [uPure] (.valNat 17) 1 Visibility.submitterAndStewards true)) = none ∧
      step sLowered (Falsify.mkBootLbl sLowered Falsify.pU3 Falsify.skU3Boot
        (.opSubmitInbound v0 ⟨18⟩ [uPure] (.valNat 18) 1 Visibility.submitterAndStewards true)) = none ∧
      step sLowered (Falsify.mkBootLbl sLowered Falsify.pSG Falsify.skSGBoot
        (.opSubmitInbound v0 ⟨1⟩ [uPure] (.valNat 888) 1 Visibility.submitterAndStewards true)) = some sPeerOk ∧
      (evalReadInbound sPeerOk (.root Falsify.pM1) none v0 Falsify.pU3 ⟨16⟩).isSome = true := by
  have hH5 : Falsify.checkH5 = true := Falsify.H5_verified
  unfold Falsify.checkH5 at hH5
  have hRes : _ = some true := beq_iff_eq.mp hH5
  obtain ⟨s1, hs1, hRest1⟩ := option_bind_some hRes
  obtain ⟨sAfter16, hs16, hRest2⟩ := option_bind_some hRest1
  obtain ⟨sLowered, hsLow, hRest3⟩ := option_bind_some hRest2
  obtain ⟨sPeerOk, hsPeer, hChecks⟩ := option_bind_some hRest3
  injection hChecks with hBool
  simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hBool
  rcases hBool with ⟨⟨⟨⟨⟨⟨⟨⟨hStw, hSub⟩, hSnoop⟩, hClar⟩, hSpoof⟩, hFake⟩, h17⟩, h18⟩, hIntact⟩
  have rt1 := step_to_runTrace hs1
  obtain ⟨t16, rt16⟩ := foldl_step_to_runTrace
    (fun st (idx : Nat) => Falsify.mkBootLbl st Falsify.pU3 Falsify.skU3Boot
      (.opSubmitInbound v0 ⟨idx⟩ [uPure] (.valNat idx) 1 Visibility.submitterAndStewards true))
    [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16] hs16
  have rtLow := step_to_runTrace hsLow
  have rtPeer := step_to_runTrace hsPeer
  have rtFull :=
    runTrace_append (runTrace_append (runTrace_append rt1 rt16) rtLow) rtPeer
  have hStepsFull : Steps (initState Falsify.baseConfig) _ sPeerOk := runTrace_to_Steps rtFull
  have hWF : WF sPeerOk := reachable_WF ⟨baseConfig_valid, _, hStepsFull⟩
  exact ⟨_, s1, sAfter16, sLowered, sPeerOk, baseConfig_valid, hStepsFull, hWF,
    hStw, hSub, hSnoop, hClar, hSpoof, hFake, h17, h18, hsPeer, hIntact⟩

/-! ## 3. `M33` · Proof-Carrying Tripartite Classification & Unfakeable Universe-Obstruction -/

theorem checkCat1Pointers_iff {cfg : Config} {M : MatState} {vTgt : NodeId}
    {nstTgt : NodeLocalState} {pSub : PrincipalId}
    {ptrs : List (ScopeId × SymbolKey × Digest)}
    (hNT : M.nodeState vTgt = some nstTgt) :
    checkCat1Pointers cfg M vTgt pSub ptrs = true ↔
      ∀ σWit kWit dWit, (σWit, kWit, dWit) ∈ ptrs →
        (checkScopeRead cfg M (.root pSub) none σWit).isSome = true ∧
        (resolve cfg M (.root pSub) none nstTgt.expScope kWit).1 = some dWit ∧
        canReadDigest cfg M (.root pSub) none dWit = true := by
  unfold checkCat1Pointers
  simp only [hNT, List.all_eq_true]
  constructor
  · intro hAll σWit kWit dWit hMem
    have h1 := hAll (σWit, kWit, dWit) hMem
    dsimp only at h1
    simp only [Bool.and_eq_true, beq_iff_eq] at h1
    exact ⟨h1.1.1, h1.1.2, h1.2⟩
  · intro hAll entry hMem
    rcases entry with ⟨σWit, kWit, dWit⟩
    obtain ⟨c1, c2, c3⟩ := hAll σWit kWit dWit hMem
    dsimp only
    simp only [Bool.and_eq_true, beq_iff_eq]
    exact ⟨⟨c1, c2⟩, c3⟩

theorem bumpScopeEpoch_preserves_policy (sst : ScopeLocalState) :
    (bumpScopeEpoch sst).vis = sst.vis ∧
    (bumpScopeEpoch sst).admins = sst.admins ∧
    (bumpScopeEpoch sst).aclGrants = sst.aclGrants := by
  by_cases hR : sst.role == .exp <;> simp [bumpScopeEpoch, hR]

theorem applyLocal_triageOrWatch_preserves_scope_policy
    (cfg : Config) (ℓ : LogId) (st : StreamState) (ev : CommittedEvent)
    (hEv : (∃ s0 σ0 q0 r0 ent, ev = .evInboundTriaged s0 σ0 q0 r0 ent) ∨
           (∃ s0 σ0 wev, ev = .evWatchEmitted s0 σ0 wev))
    (σ : ScopeId) (sst : ScopeLocalState)
    (hLook : mapLookup σ st.scopes = some sst) :
    ∃ sst', mapLookup σ (applyLocal cfg ℓ st ev).scopes = some sst' ∧
      sst'.vis = sst.vis ∧ sst'.admins = sst.admins ∧ sst'.aclGrants = sst.aclGrants := by
  unfold applyLocal
  by_cases hNe : (eventStream ev != ℓ) = true
  · simp only [hNe, ↓reduceIte]
    exact ⟨sst, hLook, rfl, rfl, rfl⟩
  · have hNeF : (eventStream ev != ℓ) = false := Bool.eq_false_iff.mpr hNe
    simp only [hNeF, Bool.false_eq_true, ↓reduceIte]
    rcases hEv with ⟨s0, σ0, q0, r0, ent, rfl⟩ | ⟨s0, σ0, wev, rfl⟩
    · dsimp only
      cases hS0 : mapLookup σ0 st.scopes with
      | none => exact ⟨sst, hLook, rfl, rfl, rfl⟩
      | some sst0 =>
        dsimp only
        cases hI0 : mapLookup (q0, r0) sst0.inbox with
        | none => exact ⟨sst, hLook, rfl, rfl, rfl⟩
        | some rec0 =>
          dsimp only
          by_cases hEq : σ = σ0
          · subst hEq
            rw [hLook] at hS0; injection hS0 with hSstEq; subst hSstEq
            let rec' : InboundRecord :=
              { rec0 with
                isOpen := if ent.closedAsk then false else rec0.isOpen
                replies := rec0.replies ++ [ent] }
            refine ⟨_, mapLookup_set_self σ _ st.scopes, ?_⟩
            exact bumpScopeEpoch_preserves_policy
              { sst with inbox := mapSet (q0, r0) rec' sst.inbox }
          · rw [mapLookup_set_ne hEq]
            exact ⟨sst, hLook, rfl, rfl, rfl⟩
    · dsimp only
      cases hS0 : mapLookup σ0 st.scopes with
      | none => exact ⟨sst, hLook, rfl, rfl, rfl⟩
      | some sst0 =>
        dsimp only
        by_cases hEq : σ = σ0
        · subst hEq
          rw [hLook] at hS0; injection hS0 with hSstEq; subst hSstEq
          exact ⟨_, mapLookup_set_self σ _ st.scopes, rfl, rfl, rfl⟩
        · rw [mapLookup_set_ne hEq]
          exact ⟨sst, hLook, rfl, rfl, rfl⟩

/-- `Safe_Bucket1ValidVisibleWitness` (`M33`):
    (a) Every accepted `Cat_1(ptrs)` triage checks `ptrs ≠ []` and live `checkScopeRead`,
        `resolve` at `nstTgt.expScope`, and `canReadDigest` for `rec.rootSubmitter` on every pointer;
    (b) Every accepted `Cat_2(subTag, foundPtrs, watchPtr?)` triage checks `rec.reqPrims ⊆ s.cfg.uDep`,
        validates all `foundPtrs` for `rec.rootSubmitter`, verifies `sstW.owner = vTgt` and live
        `checkScopeRead` for `rec.rootSubmitter` whenever `watchPtr? = some (σW, kW)`, and emits
        exclusively `.evInboundTriaged` / `.evWatchEmitted` events (never `.evManagePolicy`, leaving
        all scope `vis`, `admins`, and `aclGrants` strictly unmutated). -/
/- @tracks M33 -> [C2, P14, P19, P20, P21, P24, P25, P28] -/
theorem Safe_Bucket1ValidVisibleWitness (s : State) :
    -- (a) Cat_1 non-empty visible & resolvable witnesses for rootSubmitter
    (∀ caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
       vTgt pQSender reqId ptrs closeFlag evs extra,
       execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
         reactiveTaint? hopOrigin
         (.opTriageInbound vTgt pQSender reqId (.cat1 ptrs) closeFlag) = some (evs, extra) →
       ∃ nstTgt sstInb rec,
         s.mat.nodeState vTgt = some nstTgt ∧
         s.mat.scopeState nstTgt.inbScope = some sstInb ∧
         mapLookup (pQSender, reqId) sstInb.inbox = some rec ∧
         ptrs ≠ [] ∧
         (∀ σWit kWit dWit, (σWit, kWit, dWit) ∈ ptrs →
            (checkScopeRead s.cfg s.mat (.root rec.rootSubmitter) none σWit).isSome = true ∧
            (resolve s.cfg s.mat (.root rec.rootSubmitter) none nstTgt.expScope kWit).1 = some dWit ∧
            canReadDigest s.cfg s.mat (.root rec.rootSubmitter) none dWit = true)) ∧
    -- (b) Cat_2 primitive subset, foundPtrs check, submitter-readable watchPtr?, and zero ACL/policy mutation
    (∀ caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
       vTgt pQSender reqId subTag foundPtrs watchPtr? closeFlag evs extra,
       execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
         reactiveTaint? hopOrigin
         (.opTriageInbound vTgt pQSender reqId (.cat2 subTag foundPtrs watchPtr?) closeFlag) =
         some (evs, extra) →
       ∃ nstTgt sstInb rec,
         s.mat.nodeState vTgt = some nstTgt ∧
         s.mat.scopeState nstTgt.inbScope = some sstInb ∧
         mapLookup (pQSender, reqId) sstInb.inbox = some rec ∧
         subsetOf rec.reqPrims s.cfg.uDep = true ∧
         checkCat1Pointers s.cfg s.mat vTgt rec.rootSubmitter foundPtrs = true ∧
         (∀ σWit kWit dWit, (σWit, kWit, dWit) ∈ foundPtrs →
            (checkScopeRead s.cfg s.mat (.root rec.rootSubmitter) none σWit).isSome = true ∧
            (resolve s.cfg s.mat (.root rec.rootSubmitter) none nstTgt.expScope kWit).1 = some dWit ∧
            canReadDigest s.cfg s.mat (.root rec.rootSubmitter) none dWit = true) ∧
         (∀ σW kW, watchPtr? = some (σW, kW) →
            ∃ sstW, s.mat.scopeState σW = some sstW ∧
              sstW.owner = vTgt ∧
              (checkScopeRead s.cfg s.mat (.root rec.rootSubmitter) none σW).isSome = true) ∧
         (∀ e ∈ evs,
            ((∃ ℓ0 σ0 q0 r0 ent, e = .evInboundTriaged ℓ0 σ0 q0 r0 ent) ∨
             (∃ ℓ0 σ0 wev, e = .evWatchEmitted ℓ0 σ0 wev)) ∧
            (∀ ℓ0 σ0 patch, e ≠ .evManagePolicy ℓ0 σ0 patch))) := by
  refine ⟨?_, ?_⟩
  · intro caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
      vTgt pQSender reqId ptrs closeFlag evs extra hExec
    obtain ⟨nstTgt, sstInb, _, rec, _, hNT, hSc, _, _, hLook, _, _, _, hWit⟩ :=
      opTriageInbound_inv hExec
    unfold triageWitnessCheck at hWit
    dsimp only at hWit
    simp only [Bool.and_eq_true] at hWit
    have hNonEmpty : ptrs ≠ [] := by
      intro hNil; subst hNil; simp at hWit
    have hPtrs := (checkCat1Pointers_iff hNT).mp hWit.2
    exact ⟨nstTgt, sstInb, rec, hNT, hSc, hLook, hNonEmpty, hPtrs⟩
  · intro caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin
      vTgt pQSender reqId subTag foundPtrs watchPtr? closeFlag evs extra hExec
    obtain ⟨nstTgt, sstInb, _, rec, _, hNT, hSc, _, _, hLook, _, _, hEvs, hWit⟩ :=
      opTriageInbound_inv hExec
    unfold triageWitnessCheck at hWit
    dsimp only at hWit
    simp only [Bool.and_eq_true] at hWit
    rcases hWit with ⟨⟨hSubPrims, hFound⟩, hWatch⟩
    have hFoundAll := (checkCat1Pointers_iff hNT).mp hFound
    refine ⟨nstTgt, sstInb, rec, hNT, hSc, hLook, hSubPrims, hFound, hFoundAll, ?_, ?_⟩
    · intro σW kW hEqW
      rw [hEqW] at hWatch
      dsimp only at hWatch
      cases hSW : s.mat.scopeState σW with
      | none => rw [hSW] at hWatch; simp at hWatch
      | some sstW =>
        rw [hSW] at hWatch
        simp only [Bool.and_eq_true, beq_iff_eq] at hWatch
        exact ⟨sstW, rfl, hWatch.1, hWatch.2⟩
    · intro e he
      rw [hEvs] at he
      cases List.mem_cons.mp he with
      | inl hHead =>
        subst hHead
        exact ⟨Or.inl ⟨_, _, _, _, _, rfl⟩, fun _ _ _ => CommittedEvent.noConfusion⟩
      | inr hTail =>
        obtain ⟨ℓ0, σ0, wev, hEq⟩ := emitWatchEventsForWrite_only_watchEmitted _ _ _ _ _ _ e hTail
        subst hEq
        exact ⟨Or.inr ⟨_, _, _, rfl⟩, fun _ _ _ => CommittedEvent.noConfusion⟩

/-! ### `StepReadyTriageCaller`, `Safe_Bucket3IffUniverseObstruction`, & `Safe_Bucket3RequiresUniverseObstruction` -/

/-- `StepReadyTriageCaller` (`M33`):
    Captures an authenticated caller ready to invoke `.opTriageInbound vTgt pQSender reqId tc closeFlag`
    on open `rec` via either:
    - Direct principal (`ActiveSess` or `BootSig`) holding `vTgt ∈ (rootAuthOnScope ...).triageNodes`, or
    - Delegated agent (`AgentKeySig` at current `agentNonce`, `agentFuel ≥ 1`, valid active chain)
      holding `vTgt ∈ cEff.triageNodes`. -/
/- @tracks M33 -> [C2, P14, P19, P20, P21, P24, P25, P28] -/
def StepReadyTriageCaller (s : State) (vTgt : NodeId) (pQSender : PrincipalId)
    (reqId : InboundId) (closeFlag : Bool) (rec : InboundRecord)
    (mkTriageLbl : TriClass → Label) : Prop :=
  ∃ nstTgt sstInb,
    s.mat.nodeState vTgt = some nstTgt ∧
    s.mat.scopeState nstTgt.inbScope = some sstInb ∧
    mapLookup (pQSender, reqId) sstInb.inbox = some rec ∧
    rec.isOpen = true ∧
    ( (∃ (p : PrincipalId) (mkAuth : TriClass → PrinProof)
         (mkAuthEvs : TriClass → List CommittedEvent),
        mkTriageLbl = (fun tc => .lblPrincipal p (mkAuth tc)
          (.opTriageInbound vTgt pQSender reqId tc closeFlag)) ∧
        (∀ tc,
          (∀ pk sig, mkAuth tc ≠ .prinRecSig pk sig) ∧
          (∀ v pk sig, mkAuth tc ≠ .scopeRecSig v pk sig) ∧
          verifyDirectPrinAuth s.cfg s.mat p (mkAuth tc)
            (.opTriageInbound vTgt pQSender reqId tc closeFlag) = some (mkAuthEvs tc)) ∧
        vTgt ∈ (rootAuthOnScope s.cfg s.mat p nstTgt.inbScope).triageNodes) ∨
      (∃ (a : AgentId) (firstId : DelegationId) (restChain : List DelegationId)
         (mkSess : TriClass → AgentProof) (stAg : StreamState) (ast : AgentLocalState)
         (firstCore : LinkCore) (p0 : PrincipalId) (lcs : List LinkCore) (cEff : CapMask),
        mkTriageLbl = (fun tc => .lblDelegated a (firstId :: restChain) (mkSess tc)
          (.opTriageInbound vTgt pQSender reqId tc closeFlag)) ∧
        mapLookup (agentLog a) s.mat.streams = some stAg ∧
        mapLookup a stAg.agents = some ast ∧
        (∀ tc, verifyAgentAuth s.cfg s.mat a (mkSess tc)
          (.msgAgentOp a ast.agentNonce (firstId :: restChain)
            (.opTriageInbound vTgt pQSender reqId tc closeFlag)) = true) ∧
        noDupList (firstId :: restChain) = true ∧
        ast.agentFuel ≥ 1 ∧
        s.mat.findLinkCore firstId = some firstCore ∧
        firstCore.delegator = .root p0 ∧
        collectActiveLinkCores s.cfg s.mat (firstId :: restChain) = some lcs ∧
        chainRootCapFn s.cfg s.mat a p0 (firstId :: restChain) nstTgt.inbScope = some cEff ∧
        vTgt ∈ cEff.triageNodes) )

theorem agentState_eq_of_stream_lookup {cfg : Config} {M : MatState} {a : AgentId}
    {stAg : StreamState} {ast : AgentLocalState}
    (hSt : mapLookup (agentLog a) M.streams = some stAg)
    (hAst : mapLookup a stAg.agents = some ast) :
    M.agentState cfg a = some ast := by
  unfold MatState.agentState localAt
  rw [hSt]
  exact hAst

theorem StepReadyTriageCaller_of_bootKey
    {s : State} {p : PrincipalId} {sk : PrivKey} {pst : PrinLocalState}
    {vTgt : NodeId} {nstTgt : NodeLocalState} {sstInb : ScopeLocalState}
    {pQSender : PrincipalId} {reqId : InboundId} {closeFlag : Bool} {rec : InboundRecord}
    (hActP : p ∈ s.mat.activePrincipals s.cfg)
    (hPst : s.mat.prinState s.cfg p = some pst)
    (hBoot : CredRule.bootKey ⟨sk.id⟩ ∈ pst.authBinding)
    (hNT : s.mat.nodeState vTgt = some nstTgt)
    (hSc : s.mat.scopeState nstTgt.inbScope = some sstInb)
    (hLook : mapLookup (pQSender, reqId) sstInb.inbox = some rec)
    (hOpen : rec.isOpen = true)
    (hTri : vTgt ∈ (rootAuthOnScope s.cfg s.mat p nstTgt.inbScope).triageNodes) :
    StepReadyTriageCaller s vTgt pQSender reqId closeFlag rec
      (fun tc => Falsify.mkBootLbl s p sk (.opTriageInbound vTgt pQSender reqId tc closeFlag)) := by
  refine ⟨nstTgt, sstInb, hNT, hSc, hLook, hOpen, Or.inl ?_⟩
  refine ⟨p,
    fun tc => .bootSig ⟨sk.id⟩ ⟨sk, .msgBoot p pst.prinNonce (.opTriageInbound vTgt pQSender reqId tc closeFlag)⟩,
    fun _ => [.evIncPrinNonce (prinLog p) p], ?_, ?_, hTri⟩
  · funext tc
    unfold Falsify.mkBootLbl
    rw [hPst]
  · intro tc
    refine ⟨fun _ _ => PrinProof.noConfusion, fun _ _ _ => PrinProof.noConfusion, ?_⟩
    unfold verifyDirectPrinAuth
    simp [hActP, hPst, hBoot, verifySig]

theorem StepReadyTriageCaller_of_delegatedKey
    {s : State} {a : AgentId} {skA : PrivKey}
    {firstId : DelegationId} {restChain : List DelegationId}
    {stAg : StreamState} {ast : AgentLocalState} {firstCore : LinkCore}
    {p0 : PrincipalId} {lcs : List LinkCore} {cEff : CapMask}
    {vTgt : NodeId} {nstTgt : NodeLocalState} {sstInb : ScopeLocalState}
    {pQSender : PrincipalId} {reqId : InboundId} {closeFlag : Bool} {rec : InboundRecord}
    (hSt : mapLookup (agentLog a) s.mat.streams = some stAg)
    (hAst : mapLookup a stAg.agents = some ast)
    (hKey : ast.agentPubKey = ⟨skA.id⟩)
    (hNoDup : noDupList (firstId :: restChain) = true)
    (hFuel : ast.agentFuel ≥ 1)
    (hFC : s.mat.findLinkCore firstId = some firstCore)
    (hDel : firstCore.delegator = .root p0)
    (hLcs : collectActiveLinkCores s.cfg s.mat (firstId :: restChain) = some lcs)
    (hCap : chainRootCapFn s.cfg s.mat a p0 (firstId :: restChain) nstTgt.inbScope = some cEff)
    (hTri : vTgt ∈ cEff.triageNodes)
    (hNT : s.mat.nodeState vTgt = some nstTgt)
    (hSc : s.mat.scopeState nstTgt.inbScope = some sstInb)
    (hLook : mapLookup (pQSender, reqId) sstInb.inbox = some rec)
    (hOpen : rec.isOpen = true) :
    StepReadyTriageCaller s vTgt pQSender reqId closeFlag rec
      (fun tc => Falsify.mkDelegatedLbl s a skA (firstId :: restChain)
        (.opTriageInbound vTgt pQSender reqId tc closeFlag)) := by
  have hAgState := agentState_eq_of_stream_lookup (cfg := s.cfg) hSt hAst
  refine ⟨nstTgt, sstInb, hNT, hSc, hLook, hOpen, Or.inr ?_⟩
  refine ⟨a, firstId, restChain,
    fun tc => .agentKeySig ⟨skA.id⟩ ⟨skA, .msgAgentOp a ast.agentNonce (firstId :: restChain)
      (.opTriageInbound vTgt pQSender reqId tc closeFlag)⟩,
    stAg, ast, firstCore, p0, lcs, cEff, ?_, hSt, hAst, ?_, hNoDup, hFuel,
    hFC, hDel, hLcs, hCap, hTri⟩
  · funext tc
    unfold Falsify.mkDelegatedLbl
    rw [hAgState]
  · intro tc
    unfold verifyAgentAuth
    simp [hAgState, hKey, verifySig]

/- @tracks M33 -> [C2, P14, P19, P20, P21, P24, P25, P28] -/
theorem Safe_Bucket3PointwiseIff
    {s : State} {vTgt : NodeId} {pQSender : PrincipalId} {reqId : InboundId}
    {closeFlag : Bool} {rec : InboundRecord} {mkTriageLbl : TriClass → Label}
    (hReady : StepReadyTriageCaller s vTgt pQSender reqId closeFlag rec mkTriageLbl)
    (u0 : PrimId) :
    step s (mkTriageLbl (.cat3 u0)) ≠ none ↔ (u0 ∈ rec.reqPrims ∧ u0 ∉ s.cfg.uDep) := by
  obtain ⟨nstTgt, sstInb, hNT, hSc, hLook, hOpen, hCaller⟩ := hReady
  rcases hCaller with
    ⟨p, mkAuth, mkAuthEvs, hLbl, hAuthAll, hTri⟩ |
    ⟨a, firstId, restChain, mkSess, stAg, ast, firstCore, p0, lcs, cEff,
     hLbl, hSt, hAst, hVerAll, hNoDup, hFuel, hFC, hDel, hLcs, hCap, hTri⟩
  · -- Branch 1: Direct principal caller
    rw [hLbl]
    obtain ⟨hNotPrinRec, hNotScopeRec, hVer⟩ := hAuthAll (.cat3 u0)
    have hStepEval :
        step s (.lblPrincipal p (mkAuth (.cat3 u0))
          (.opTriageInbound vTgt pQSender reqId (.cat3 u0) closeFlag)) =
        if decide (u0 ∈ rec.reqPrims) && (!decide (u0 ∈ s.cfg.uDep)) then
          some (commitEvents s (mkAuthEvs (.cat3 u0) ++
            (.evInboundTriaged sstInb.homeLog nstTgt.inbScope pQSender reqId
              { responderRoot := p
                triClass := .cat3 u0
                replyEpoch := sstInb.scopeEpoch + 1
                closedAsk := closeFlag } ::
             emitWatchEventsForWrite s.cfg s.mat nstTgt.inbScope ⟨reqId.val⟩
               (sstInb.scopeEpoch + 1) .directOrDelegated)))
        else none := by
      unfold step
      cases hA : mkAuth (.cat3 u0) with
      | prinRecSig pk sig => exfalso; exact hNotPrinRec pk sig hA
      | scopeRecSig v pk sig => exfalso; exact hNotScopeRec v pk sig hA
      | activeSess tok =>
        rw [hA] at hVer
        dsimp only
        rw [hVer]
        dsimp only
        unfold execCoreOp
        dsimp only [checkReactiveTaintFor]
        simp only [Option.isSome_none, Bool.false_eq_true, ↓reduceIte, hNT, hSc,
          hTri, decide_true, Bool.not_true, Bool.false_or, hLook, hOpen]
        by_cases hW : (decide (u0 ∈ rec.reqPrims) && (!decide (u0 ∈ s.cfg.uDep))) = true
        · simp [hW]
        · have hWF := Bool.eq_false_iff.mpr hW
          simp [hWF]
      | bootSig pk sig =>
        rw [hA] at hVer
        dsimp only
        rw [hVer]
        dsimp only
        unfold execCoreOp
        dsimp only [checkReactiveTaintFor]
        simp only [Option.isSome_none, Bool.false_eq_true, ↓reduceIte, hNT, hSc,
          hTri, decide_true, Bool.not_true, Bool.false_or, hLook, hOpen]
        by_cases hW : (decide (u0 ∈ rec.reqPrims) && (!decide (u0 ∈ s.cfg.uDep))) = true
        · simp [hW]
        · have hWF := Bool.eq_false_iff.mpr hW
          simp [hWF]
    rw [hStepEval]
    constructor
    · intro hNeNone
      by_cases hW : (decide (u0 ∈ rec.reqPrims) && (!decide (u0 ∈ s.cfg.uDep))) = true
      · simp only [Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq,
          decide_eq_false_iff_not] at hW
        exact hW
      · have hWF := Bool.eq_false_iff.mpr hW
        rw [hWF] at hNeNone
        simp at hNeNone
    · intro ⟨hIn, hNotDep⟩
      have hW : (decide (u0 ∈ rec.reqPrims) && (!decide (u0 ∈ s.cfg.uDep))) = true := by
        simp [hIn, hNotDep]
      simp [hW]
  · -- Branch 2: Delegated agent caller
    rw [hLbl]
    have hAgState := agentState_eq_of_stream_lookup (cfg := s.cfg) hSt hAst
    have hVer := hVerAll (.cat3 u0)
    have hNotLt1 : decide (ast.agentFuel < 1) = false :=
      decide_eq_false_iff_not.mpr (by omega)
    have hStepEval :
        step s (.lblDelegated a (firstId :: restChain) (mkSess (.cat3 u0))
          (.opTriageInbound vTgt pQSender reqId (.cat3 u0) closeFlag)) =
        if decide (u0 ∈ rec.reqPrims) && (!decide (u0 ∈ s.cfg.uDep)) then
          let opEvs :=
            CommittedEvent.evInboundTriaged sstInb.homeLog nstTgt.inbScope pQSender reqId
              { responderRoot := p0
                triClass := .cat3 u0
                replyEpoch := sstInb.scopeEpoch + 1
                closedAsk := closeFlag } ::
            emitWatchEventsForWrite s.cfg s.mat nstTgt.inbScope ⟨reqId.val⟩
              (sstInb.scopeEpoch + 1) .directOrDelegated
          let trigEvs := lcs.map fun lc =>
            CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id
          some (commitEvents s
            ([ .evIncAgentNonce (agentLog a) a
             , .evSpendAgentFuel (agentLog a) a 1 ] ++ trigEvs ++ opEvs))
        else none := by
      unfold step
      dsimp only
      rw [hAgState]
      dsimp only
      simp only [hVer, Bool.not_true, Bool.false_eq_true, ↓reduceIte, hSt, hAst,
        List.isEmpty_cons, hNoDup, Bool.false_or, hNotLt1, hFC, hDel, hLcs]
      unfold execCoreOp
      dsimp only [checkReactiveTaintFor]
      simp only [Option.isSome_none, Bool.false_eq_true, ↓reduceIte, hNT, hSc, hCap,
        hTri, decide_true, Bool.not_true, Bool.false_or, hLook, hOpen]
      by_cases hW : (decide (u0 ∈ rec.reqPrims) && (!decide (u0 ∈ s.cfg.uDep))) = true
      · simp [hW]; omega
      · have hWF := Bool.eq_false_iff.mpr hW
        simp [hWF]
    rw [hStepEval]
    constructor
    · intro hNeNone
      by_cases hW : (decide (u0 ∈ rec.reqPrims) && (!decide (u0 ∈ s.cfg.uDep))) = true
      · simp only [Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq,
          decide_eq_false_iff_not] at hW
        exact hW
      · have hWF := Bool.eq_false_iff.mpr hW
        rw [hWF] at hNeNone
        simp at hNeNone
    · intro ⟨hIn, hNotDep⟩
      have hW : (decide (u0 ∈ rec.reqPrims) && (!decide (u0 ∈ s.cfg.uDep))) = true := by
        simp [hIn, hNotDep]
      simp [hW]

/-- `Safe_Bucket3IffUniverseObstruction` (`M33`):
    Genuine biconditional (`↔`) over `step`: for any `StepReadyTriageCaller` on open record `rec`,
    `Cat_3(u0)` succeeds for some `u0` IF AND ONLY IF `rec.reqPrims` genuinely demands an
    undeployed primitive `u ∉ s.cfg.uDep`. -/
/- @tracks M33 -> [C2, P14, P19, P20, P21, P24, P25, P28] -/
theorem Safe_Bucket3IffUniverseObstruction
    {s : State} {vTgt : NodeId} {pQSender : PrincipalId} {reqId : InboundId}
    {closeFlag : Bool} {rec : InboundRecord} {mkTriageLbl : TriClass → Label}
    (hReady : StepReadyTriageCaller s vTgt pQSender reqId closeFlag rec mkTriageLbl) :
    (∃ u0 : PrimId, step s (mkTriageLbl (.cat3 u0)) ≠ none) ↔
    (∃ u ∈ rec.reqPrims, u ∉ s.cfg.uDep) := by
  constructor
  · intro ⟨u0, hStepNe⟩
    obtain ⟨hIn, hNotDep⟩ := (Safe_Bucket3PointwiseIff hReady u0).mp hStepNe
    exact ⟨u0, hIn, hNotDep⟩
  · intro ⟨u, hIn, hNotDep⟩
    exact ⟨u, (Safe_Bucket3PointwiseIff hReady u).mpr ⟨hIn, hNotDep⟩⟩

/-- `Safe_Bucket3RequiresUniverseObstruction` (`M33`):
    Universal label-agnostic forward direction across ALL `lbl : Label` (including `lblReactive`):
    any `step s lbl = some s'` committing `.evInboundTriaged ... entry` with `entry.triClass = .cat3 u0`
    on `(pQSender, reqId)` requires `u0 ∈ rec.reqPrims ∧ u0 ∉ s.cfg.uDep`. -/
/- @tracks M33 -> [C2, P14, P19, P20, P21, P24, P25, P28] -/
theorem Safe_Bucket3RequiresUniverseObstruction
    {s s' : State} {lbl : Label} {ℓ : LogId} {σ : ScopeId}
    {pQSender : PrincipalId} {reqId : InboundId} {entry : TriageEntry} {u0 : PrimId}
    (hStep : step s lbl = some s')
    (hInNew : (ℓ, CommittedEvent.evInboundTriaged ℓ σ pQSender reqId entry) ∈ s'.log)
    (hNotOld : (ℓ, CommittedEvent.evInboundTriaged ℓ σ pQSender reqId entry) ∉ s.log)
    (hCat3 : entry.triClass = .cat3 u0) :
    ∃ vTgt nstTgt sstInb rec,
      s.mat.nodeState vTgt = some nstTgt ∧
      nstTgt.inbScope = σ ∧
      s.mat.scopeState σ = some sstInb ∧
      mapLookup (pQSender, reqId) sstInb.inbox = some rec ∧
      u0 ∈ rec.reqPrims ∧
      u0 ∉ s.cfg.uDep := by
  obtain ⟨_, _, vTgt, nstTgt, sstInb, rec, _, hNT, hSig, hSc, hLook, _, _, _, hWit⟩ :=
    step_evInboundTriaged_inv hStep hInNew hNotOld
  rw [hCat3] at hWit
  unfold triageWitnessCheck at hWit
  dsimp only at hWit
  simp only [Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq,
    decide_eq_false_iff_not] at hWit
  exact ⟨vTgt, nstTgt, sstInb, rec, hNT, hSig, hSc, hLook, hWit.1, hWit.2⟩

/-- `Reach_AllThreeBuckets` (`M33`):
    Genuine multi-step `Steps` reachability witness deduced from `Falsify.H9_verified`
    via `runTrace_to_Steps`, establishing dependency-gated forwarding (`v1 -> v0`), refusal of
    non-dependency exfiltration forwarding (`v1 -> vEvil`), refusal of unreadable `Cat_1`/`Cat_2`
    and fake `Cat_3` classifications, valid `Cat_1`/`Cat_2`/`Cat_3` acceptance, and upward reply
    visibility to both `rootSubmitter` and intermediate forwarder. -/
/- @tracks M33 -> [C2, P14, P19, P20, P21, P24, P25, P28] -/
theorem Reach_AllThreeBuckets :
    ∃ (traceFull : List Label) (s1 s2 s3 s4 s5 s6 : State),
      Falsify.baseConfig.valid = true ∧
      Steps (initState Falsify.baseConfig) traceFull s6 ∧
      WF s6 ∧
      -- Non-dependency exfiltration forward (v1 -> vEvil) refused
      step s1 (Falsify.mkDelegatedLbl s1 ⟨10⟩ (Falsify.skOf 810) [⟨10⟩]
        (.opForwardInbound ⟨20⟩ Falsify.pU3 ⟨1⟩ ⟨40⟩ ⟨101⟩)) = none ∧
      -- Declared upstream dependency forwards (v1 -> v0) succeed
      step s1 (Falsify.mkDelegatedLbl s1 ⟨10⟩ (Falsify.skOf 810) [⟨10⟩]
        (.opForwardInbound ⟨20⟩ Falsify.pU3 ⟨1⟩ v0 ⟨101⟩)) = some s2 ∧
      step s2 (Falsify.mkDelegatedLbl s2 ⟨10⟩ (Falsify.skOf 810) [⟨10⟩]
        (.opForwardInbound ⟨20⟩ Falsify.pU3 ⟨2⟩ v0 ⟨102⟩)) = some s3 ∧
      -- Unreadable Cat_1, OwnerOnly watch Cat_2, and fake Cat_3 classifications refused
      step s3 (Falsify.mkDelegatedLbl s3 ⟨11⟩ (Falsify.skOf 811) [⟨11⟩]
        (.opTriageInbound v0 Falsify.pU2 ⟨101⟩ (.cat2 ⟨5⟩ [] (some (Falsify.v0Priv, ⟨1⟩))) false)) = none ∧
      step s3 (Falsify.mkDelegatedLbl s3 ⟨11⟩ (Falsify.skOf 811) [⟨11⟩]
        (.opTriageInbound v0 Falsify.pU2 ⟨101⟩ (.cat3 Falsify.uByteIngest) false)) = none ∧
      step s3 (Falsify.mkDelegatedLbl s3 ⟨11⟩ (Falsify.skOf 811) [⟨11⟩]
        (.opTriageInbound v0 Falsify.pU2 ⟨101⟩ (.cat3 Falsify.uGpuShader) false)) = none ∧
      -- Valid Cat_1, Cat_2, and Cat_3 succeed across s3 -> s4 -> s5 -> s6
      step s4 (Falsify.mkDelegatedLbl s4 ⟨11⟩ (Falsify.skOf 811) [⟨11⟩]
        (.opTriageInbound v0 Falsify.pU2 ⟨101⟩
          (.cat2 ⟨42⟩ [(Falsify.v0Exp, ⟨1⟩,
            artifactDigest { kind := .document, author := Falsify.pM1, reqPrims := [uPure],
                             declCaps := CapMask.bot, depRefs := [], payload := .valNat 505 })]
            (some (Falsify.v0Exp, ⟨77⟩))) true)) = some s5 ∧
      step s5 (Falsify.mkDelegatedLbl s5 ⟨11⟩ (Falsify.skOf 811) [⟨11⟩]
        (.opTriageInbound v0 Falsify.pU2 ⟨102⟩ (.cat3 Falsify.uGpuShader) true)) = some s6 ∧
      -- Both rootSubmitter pU3 and intermediate forwarder pU2 read replies; stranger pSG gets none
      (evalReadInbound s6 (.root Falsify.pU3) none v0 Falsify.pU2 ⟨101⟩).isSome = true ∧
      (evalReadInbound s6 (.root Falsify.pU2) none v0 Falsify.pU2 ⟨102⟩).isSome = true ∧
      evalReadInbound s6 (.root Falsify.pSG) none v0 Falsify.pU2 ⟨101⟩ = none := by
  have hH9 : Falsify.checkH9 = true := Falsify.H9_verified
  unfold Falsify.checkH9 at hH9
  have hRes : _ = some true := beq_iff_eq.mp hH9
  obtain ⟨s1, hs1, hRest1⟩ := option_bind_some hRes
  obtain ⟨s2, hs2, hRest2⟩ := option_bind_some hRest1
  obtain ⟨s3, hs3, hRest3⟩ := option_bind_some hRest2
  obtain ⟨s4, hs4, hRest4⟩ := option_bind_some hRest3
  obtain ⟨s5, hs5, hRest5⟩ := option_bind_some hRest4
  obtain ⟨s6, hs6, hChecks⟩ := option_bind_some hRest5
  injection hChecks with hBool
  simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hBool
  rcases hBool with ⟨⟨⟨⟨⟨⟨⟨⟨hExfil, _⟩, _⟩, hBadCat2⟩, hFakeDep⟩, hFakeFab⟩, hRootR⟩, hFwdR⟩, hStranger⟩
  have hRootSome : (evalReadInbound s6 (.root Falsify.pU3) none v0 Falsify.pU2 ⟨101⟩).isSome = true := by
    cases hR : evalReadInbound s6 (.root Falsify.pU3) none v0 Falsify.pU2 ⟨101⟩ with
    | none => rw [hR] at hRootR; simp at hRootR
    | some _ => rfl
  have hFwdSome : (evalReadInbound s6 (.root Falsify.pU2) none v0 Falsify.pU2 ⟨102⟩).isSome = true := by
    cases hR : evalReadInbound s6 (.root Falsify.pU2) none v0 Falsify.pU2 ⟨102⟩ with
    | none => rw [hR] at hFwdR; simp at hFwdR
    | some _ => rfl
  obtain ⟨t1, rt1⟩ := applyBootSteps_to_runTrace hs1
  have rtFull :=
    runTrace_append
      (runTrace_append
        (runTrace_append
          (runTrace_append
            (runTrace_append rt1 (step_to_runTrace hs2))
            (step_to_runTrace hs3))
          (step_to_runTrace hs4))
        (step_to_runTrace hs5))
      (step_to_runTrace hs6)
  have hStepsFull : Steps (initState Falsify.baseConfig) _ s6 := runTrace_to_Steps rtFull
  have hWF : WF s6 := reachable_WF ⟨baseConfig_valid, _, hStepsFull⟩
  exact ⟨_, s1, s2, s3, s4, s5, s6, baseConfig_valid, hStepsFull, hWF,
    hExfil, hs2, hs3, hBadCat2, hFakeDep, hFakeFab, hs5, hs6,
    hRootSome, hFwdSome, hStranger⟩

/-! ## 4. `M34` · Anti-TOCTOU, Visibility-Subsumed Closure, & Target-Re-Anchored Promotion -/

/-! ### Export Snapshot Well-Formedness (`ExpSnapsWF`) Across Reachable States -/

def ScopeExpSnapOK (sst : ScopeLocalState) : Prop :=
  sst.role = .exp → mapLookup sst.scopeEpoch sst.expSnaps = some (mkExpSnapshot sst)

def StreamExpSnapsWF (st : StreamState) : Prop :=
  ∀ σ sst, mapLookup σ st.scopes = some sst → ScopeExpSnapOK sst

def ExpSnapsWF (M : MatState) : Prop :=
  ∀ ℓ st, mapLookup ℓ M.streams = some st → StreamExpSnapsWF st

theorem StreamExpSnapsWF_set {σ0 : ScopeId} {sst0 : ScopeLocalState}
    {scopes : List (ScopeId × ScopeLocalState)}
    (hBase : ∀ σ sst, mapLookup σ scopes = some sst → ScopeExpSnapOK sst)
    (hNew : ScopeExpSnapOK sst0) :
    ∀ σ sst, mapLookup σ (mapSet σ0 sst0 scopes) = some sst → ScopeExpSnapOK sst := by
  intro σ sst hLook
  by_cases hEq : σ = σ0
  · subst hEq
    rw [mapLookup_set_self] at hLook
    injection hLook with hSst
    subst hSst
    exact hNew
  · rw [mapLookup_set_ne hEq] at hLook
    exact hBase σ sst hLook

theorem mkInitialScopeState_expSnapOK (homeLog : LogId) (owner : NodeId) (role : ScopeRole)
    (initVis : Visibility) (initVisPub : Option Nat) (admins : List PrincipalId)
    (initDeps : List (NodeId × DepEdgeMode)) :
    ScopeExpSnapOK (mkInitialScopeState homeLog owner role initVis initVisPub admins initDeps) := by
  unfold ScopeExpSnapOK mkInitialScopeState
  intro hRole
  by_cases hExp : (role == .exp) = true
  · simp [hExp, mapLookup, mkExpSnapshot]
  · simp only [hExp, Bool.false_eq_true, ↓reduceIte] at hRole
    exact absurd (beq_iff_eq.mpr hRole) hExp

theorem bumpScopeEpoch_expSnapOK (sst : ScopeLocalState) :
    ScopeExpSnapOK (bumpScopeEpoch sst) := by
  unfold ScopeExpSnapOK bumpScopeEpoch
  intro hRole
  by_cases hExp : (sst.role == .exp) = true
  · simp [hExp, mkExpSnapshot]
  · simp only [hExp, Bool.false_eq_true, ↓reduceIte] at hRole
    exact absurd (beq_iff_eq.mpr hRole) hExp

theorem applyPolicyPatch_expSnapOK (sst : ScopeLocalState) (patch : PolicyPatch) :
    ScopeExpSnapOK (applyPolicyPatch sst patch) :=
  bumpScopeEpoch_expSnapOK _

theorem initLocal_expSnapsWF (cfg : Config) (ℓ : LogId) :
    StreamExpSnapsWF (initLocal cfg ℓ) := by
  unfold StreamExpSnapsWF initLocal
  dsimp only
  have hEmpty : ∀ σ sst, mapLookup σ ([] : List (ScopeId × ScopeLocalState)) = some sst → ScopeExpSnapOK sst := by
    intro _ _ h; simp [mapLookup] at h
  have h1 : ∀ σ sst, mapLookup σ
      (if cfg.v0PrivLog == ℓ then
        mapSet cfg.v0PrivScope (mkInitialScopeState cfg.v0PrivLog v0 .priv d0VisPriv none cfg.initV0Admins []) []
       else []) = some sst → ScopeExpSnapOK sst := by
    split
    · exact StreamExpSnapsWF_set hEmpty (mkInitialScopeState_expSnapOK _ _ _ _ _ _ _)
    · exact hEmpty
  have h2 : ∀ σ sst, mapLookup σ
      (if cfg.v0ExpLog == ℓ then
        mapSet cfg.v0ExpScope (mkInitialScopeState cfg.v0ExpLog v0 .exp Visibility.publicAuth (some 0) cfg.initV0Admins [])
          (if cfg.v0PrivLog == ℓ then
            mapSet cfg.v0PrivScope (mkInitialScopeState cfg.v0PrivLog v0 .priv d0VisPriv none cfg.initV0Admins []) []
           else [])
       else
         (if cfg.v0PrivLog == ℓ then
            mapSet cfg.v0PrivScope (mkInitialScopeState cfg.v0PrivLog v0 .priv d0VisPriv none cfg.initV0Admins []) []
          else [])) = some sst → ScopeExpSnapOK sst := by
    split
    · exact StreamExpSnapsWF_set h1 (mkInitialScopeState_expSnapOK _ _ _ _ _ _ _)
    · exact h1
  split
  · exact StreamExpSnapsWF_set h2 (mkInitialScopeState_expSnapOK _ _ _ _ _ _ _)
  · exact h2

theorem initMat_expSnapsWF (cfg : Config) : ExpSnapsWF (initMat cfg) := by
  intro ℓ st hLook
  rw [mapLookup_initMat] at hLook
  split at hLook <;> try contradiction
  injection hLook with hEq
  subst hEq
  exact initLocal_expSnapsWF cfg ℓ

def EventInitScopesOK (ev : CommittedEvent) : Prop :=
  ∀ s σ sst, ev = .evInitScope s σ sst → ScopeExpSnapOK sst

theorem applyLocal_preserves_StreamExpSnapsWF (cfg : Config) (ℓ : LogId) (st : StreamState)
    (ev : CommittedEvent) (hSt : StreamExpSnapsWF st) (hEv : EventInitScopesOK ev) :
    StreamExpSnapsWF (applyLocal cfg ℓ st ev) := by
  have hUnchanged : ∀ (st' : StreamState), st'.scopes = st.scopes → StreamExpSnapsWF st' := by
    intro st' hEq σ sst hL
    rw [hEq] at hL
    exact hSt σ sst hL
  unfold applyLocal
  by_cases hNe : (eventStream ev != ℓ) = true
  · simp only [hNe, ↓reduceIte]; exact hSt
  · have hNeF : (eventStream ev != ℓ) = false := Bool.eq_false_iff.mpr hNe
    simp only [hNeF, Bool.false_eq_true, ↓reduceIte]
    cases ev with
    | evInitScope s0 σ0 sst0 =>
      exact StreamExpSnapsWF_set hSt (hEv s0 σ0 sst0 rfl)
    | evRecoverScope _ σ0 _ _ =>
      dsimp only; cases mapLookup σ0 st.scopes with
      | none => exact hSt
      | some _ => exact StreamExpSnapsWF_set hSt (bumpScopeEpoch_expSnapOK _)
    | evDataWrite _ σ0 _ _ =>
      dsimp only; cases mapLookup σ0 st.scopes with
      | none => exact hSt
      | some _ => exact StreamExpSnapsWF_set hSt (bumpScopeEpoch_expSnapOK _)
    | evStoreArtifact _ σ0 _ _ =>
      dsimp only; cases mapLookup σ0 st.scopes with
      | none => exact hSt
      | some _ => exact StreamExpSnapsWF_set hSt (bumpScopeEpoch_expSnapOK _)
    | evSetOverlay _ σ0 _ _ _ =>
      dsimp only; cases mapLookup σ0 st.scopes with
      | none => exact hSt
      | some _ => exact StreamExpSnapsWF_set hSt (bumpScopeEpoch_expSnapOK _)
    | evUnoverride _ σ0 _ =>
      dsimp only; cases mapLookup σ0 st.scopes with
      | none => exact hSt
      | some _ => exact StreamExpSnapsWF_set hSt (bumpScopeEpoch_expSnapOK _)
    | evPublishChannel _ σ0 _ _ =>
      dsimp only; cases mapLookup σ0 st.scopes with
      | none => exact hSt
      | some _ => exact StreamExpSnapsWF_set hSt (bumpScopeEpoch_expSnapOK _)
    | evSetDeps _ σ0 _ =>
      dsimp only; cases mapLookup σ0 st.scopes with
      | none => exact hSt
      | some _ => exact StreamExpSnapsWF_set hSt (bumpScopeEpoch_expSnapOK _)
    | evManagePolicy _ σ0 patch =>
      dsimp only; cases mapLookup σ0 st.scopes with
      | none => exact hSt
      | some _ => exact StreamExpSnapsWF_set hSt (applyPolicyPatch_expSnapOK _ patch)
    | evScopeLinkSlice _ σ0 _ _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 => exact StreamExpSnapsWF_set hSt (hSt σ0 sst0 hS)
    | evScopeLinkRevoke _ σ0 _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 => exact StreamExpSnapsWF_set hSt (hSt σ0 sst0 hS)
    | evInboundSubmitted _ σ0 _ _ _ =>
      dsimp only; cases mapLookup σ0 st.scopes with
      | none => exact hSt
      | some _ => exact StreamExpSnapsWF_set hSt (bumpScopeEpoch_expSnapOK _)
    | evInboundClarified _ σ0 q0 r0 _ _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 =>
        dsimp only; cases mapLookup (q0, r0) sst0.inbox with
        | none => exact hSt
        | some _ => exact StreamExpSnapsWF_set hSt (bumpScopeEpoch_expSnapOK _)
    | evInboundTriaged _ σ0 q0 r0 _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 =>
        dsimp only; cases mapLookup (q0, r0) sst0.inbox with
        | none => exact hSt
        | some _ => exact StreamExpSnapsWF_set hSt (bumpScopeEpoch_expSnapOK _)
    | evProposePromo _ σ0 _ _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 => exact StreamExpSnapsWF_set hSt (hSt σ0 sst0 hS)
    | evRecordPromoCheck _ σ0 pid _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 =>
        dsimp only; cases mapLookup pid sst0.proposals with
        | none => exact hSt
        | some _ => exact StreamExpSnapsWF_set hSt (hSt σ0 sst0 hS)
    | evApprovePromo _ σ0 pid _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 =>
        dsimp only; cases mapLookup pid sst0.proposals with
        | none => exact hSt
        | some _ => exact StreamExpSnapsWF_set hSt (hSt σ0 sst0 hS)
    | evCommitPromo _ σ0 _ _ _ _ =>
      dsimp only; cases mapLookup σ0 st.scopes with
      | none => exact hSt
      | some _ => exact StreamExpSnapsWF_set hSt (bumpScopeEpoch_expSnapOK _)
    | evSubscribeWatch _ σ0 _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 => exact StreamExpSnapsWF_set hSt (hSt σ0 sst0 hS)
    | evUnsubscribeWatch _ σ0 _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 => exact StreamExpSnapsWF_set hSt (hSt σ0 sst0 hS)
    | evWatchEmitted _ σ0 _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 => exact StreamExpSnapsWF_set hSt (hSt σ0 sst0 hS)
    | evWatchConsumed _ σ0 _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 => exact StreamExpSnapsWF_set hSt (hSt σ0 sst0 hS)
    | evOpenFrame _ σ0 _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 => exact StreamExpSnapsWF_set hSt (hSt σ0 sst0 hS)
    | evFrameStep _ σ0 iid _ _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 =>
        dsimp only; cases mapLookup iid sst0.invFrames with
        | none => exact hSt
        | some _ => exact StreamExpSnapsWF_set hSt (hSt σ0 sst0 hS)
    | evCloseFrame _ σ0 _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 => exact StreamExpSnapsWF_set hSt (hSt σ0 sst0 hS)
    | evScopeBoundaryReq _ σ0 _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 => exact StreamExpSnapsWF_set hSt (hSt σ0 sst0 hS)
    | evScopeBoundaryObs _ σ0 rid _ =>
      dsimp only; cases hS : mapLookup σ0 st.scopes with
      | none => exact hSt
      | some sst0 =>
        dsimp only; cases mapLookup rid sst0.boundaryReqs with
        | none => exact hSt
        | some _ => exact StreamExpSnapsWF_set hSt (bumpScopeEpoch_expSnapOK _)
    | _ =>
      dsimp only
      apply hUnchanged
      repeat (first | rfl | split)

theorem applyGlobal_preserves_ExpSnapsWF (cfg : Config) (M : MatState) (ev : CommittedEvent)
    (hM : ExpSnapsWF M) (hEv : EventInitScopesOK ev) :
    ExpSnapsWF (applyGlobal cfg M (eventStream ev, ev)) := by
  intro ℓ st' hLook'
  unfold applyGlobal at hLook'
  dsimp only at hLook'
  by_cases hEq : ℓ = eventStream ev
  · subst hEq
    rw [mapLookup_streamMapSet_self] at hLook'
    injection hLook' with hStEq
    subst hStEq
    have hCur : StreamExpSnapsWF (localAt cfg M (eventStream ev)) := by
      unfold localAt
      cases hLM : mapLookup (eventStream ev) M.streams with
      | some st0 => exact hM (eventStream ev) st0 hLM
      | none => exact initLocal_expSnapsWF cfg (eventStream ev)
    exact applyLocal_preserves_StreamExpSnapsWF cfg (eventStream ev)
      (localAt cfg M (eventStream ev)) ev hCur hEv
  · rw [mapLookup_streamMapSet_ne hEq] at hLook'
    exact hM ℓ st' hLook'

theorem foldEvents_preserves_ExpSnapsWF (cfg : Config) (M : MatState) (evs : List CommittedEvent)
    (hM : ExpSnapsWF M) (hAll : ∀ e ∈ evs, EventInitScopesOK e) :
    ExpSnapsWF ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M) := by
  induction evs generalizing M with
  | nil => exact hM
  | cons ev rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    exact ih _ (applyGlobal_preserves_ExpSnapsWF cfg M ev hM (hAll ev (List.Mem.head rest)))
      (fun e he => hAll e (List.Mem.tail _ he))

theorem EventInitScopesOK_of_nonInit {ev : CommittedEvent} (h : IsNonInitWellFormedEvent ev) :
    EventInitScopesOK ev := by
  intro s0 σ0 sst0 hEq
  exfalso
  exact h.2.1 s0 σ0 sst0 hEq

theorem execCoreOp_EventInitScopesOK
    {s : State} {caller : ActorId} {rootPrin : PrincipalId}
    {chain? : Option (List DelegationId)} {capAtScope : ScopeId → Option CapMask}
    {isDirectHuman : Bool} {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {op : CoreOp} {evs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
      reactiveTaint? hopOrigin op = some (evs, extra)) :
    ∀ e ∈ evs, EventInitScopesOK e := by
  cases execCoreOp_events_characterization hExec with
  | inl hNonInit =>
    intro e he
    exact EventInitScopesOK_of_nonInit (hNonInit e he)
  | inr hBatch =>
    obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, _, _, hEvsEq⟩ := hBatch
    subst hEvsEq
    intro e he s0 σ0 sst0 hEq
    subst hEq
    simp only [List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with h0 | h1 | h2 | h3
    · cases h0
    · injection h1 with _ _ hS; subst hS; exact mkInitialScopeState_expSnapOK _ _ _ _ _ _ _
    · injection h2 with _ _ hS; subst hS; exact mkInitialScopeState_expSnapOK _ _ _ _ _ _ _
    · injection h3 with _ _ hS; subst hS; exact mkInitialScopeState_expSnapOK _ _ _ _ _ _ _

theorem step_preserves_ExpSnapsWF {s s' : State} {lbl : Label}
    (hSnap : ExpSnapsWF s.mat) (hStep : step s lbl = some s') :
    ExpSnapsWF s'.mat := by
  unfold step at hStep
  cases lbl with
  | lblEnrollPrincipal pNew _ _ _ sponsor? =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hPol : (s.mat.bnd s.cfg).enrollPolicy with
    | openSelfEnrollment =>
      rw [hPol] at hStep; dsimp only at hStep
      injection hStep with hEq; subst hEq
      apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
      intro e he s0 σ0 sst0 hE; subst hE; simp at he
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
              apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
              intro e he
              cases List.mem_append.mp he with
              | inl h1 => exact EventInitScopesOK_of_nonInit (verifySponsorPrinAuth_nonInit hAuth e h1)
              | inr h2 => intro s0 σ0 sst0 hE; subst hE; simp at h2
          · simp [hAdm] at hStep
  | lblAuthInit _ _ _ _ _ _ _ _ =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    split at hStep <;> try contradiction
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    split at hStep <;> try contradiction
    injection hStep with hEq; subst hEq
    apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
    intro e he s0 σ0 sst0 hE; subst hE; simp at he
  | lblAuthComplete p reqId _ _ =>
    dsimp only at hStep
    cases h1 : mapLookup reqId (s.mat.bnd s.cfg).pendingAuth with
    | none => simp [h1] at hStep
    | some _ =>
      cases h2 : s.mat.prinState s.cfg p with
      | none => simp [h1, h2] at hStep
      | some _ =>
        simp only [h1, h2] at hStep
        obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
        injection hStep with hEq; subst hEq
        apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
        intro e he s0 σ0 sst0 hE; subst hE; simp at he
  | lblPrincipal p auth op =>
    cases auth with
    | prinRecSig _ _ =>
      dsimp only at hStep
      cases op with
      | opRecoverPrincipal _ _ =>
        cases hPS : s.mat.prinState s.cfg p with
        | none => rw [hPS] at hStep; simp at hStep
        | some _ =>
          rw [hPS] at hStep; dsimp only at hStep
          obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
          injection hStep with hEq; subst hEq
          apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
          intro e he s0 σ0 sst0 hE; subst hE; simp at he
      | _ => simp at hStep
    | scopeRecSig v _ _ =>
      dsimp only at hStep
      cases hNV : s.mat.nodeState v with
      | none => simp [hNV] at hStep
      | some nst =>
        simp only [hNV] at hStep
        obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
        cases hEx : execCoreOp s (.root p) p none
            (fun σ0 => if σ0 ∈ s.mat.nodeScopes v then some (recoveryMaskForNode s.mat v) else none)
            true (some v) none .directOrDelegated op with
        | none => rw [hEx] at hStep; simp at hStep
        | some pair =>
          rcases pair with ⟨opEvs, _⟩
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq; subst hEq
          apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
          intro e he
          cases List.mem_cons.mp he with
          | inl hH => subst hH; intro _ _ _ hc; cases hc
          | inr hT => exact execCoreOp_EventInitScopesOK hEx e hT
    | activeSess tok =>
      dsimp only at hStep
      cases hAuth : verifyDirectPrinAuth s.cfg s.mat p (.activeSess tok) op with
      | none => rw [hAuth] at hStep; simp at hStep
      | some authEvs =>
        rw [hAuth] at hStep; dsimp only at hStep
        cases hEx : execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
            true none none .directOrDelegated op with
        | none => rw [hEx] at hStep; simp at hStep
        | some pair =>
          rcases pair with ⟨opEvs, _⟩
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq; subst hEq
          apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
          intro e he
          cases List.mem_append.mp he with
          | inl hA => exact EventInitScopesOK_of_nonInit (verifyDirectPrinAuth_nonInit hAuth e hA)
          | inr hB => exact execCoreOp_EventInitScopesOK hEx e hB
    | bootSig pk sig =>
      dsimp only at hStep
      cases hAuth : verifyDirectPrinAuth s.cfg s.mat p (.bootSig pk sig) op with
      | none => rw [hAuth] at hStep; simp at hStep
      | some authEvs =>
        rw [hAuth] at hStep; dsimp only at hStep
        cases hEx : execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
            true none none .directOrDelegated op with
        | none => rw [hEx] at hStep; simp at hStep
        | some pair =>
          rcases pair with ⟨opEvs, _⟩
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq; subst hEq
          apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
          intro e he
          cases List.mem_append.mp he with
          | inl hA => exact EventInitScopesOK_of_nonInit (verifyDirectPrinAuth_nonInit hAuth e hA)
          | inr hB => exact execCoreOp_EventInitScopesOK hEx e hB
  | lblDelegated a chain _ op =>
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
              cases hLcs : collectActiveLinkCores s.cfg s.mat (firstId :: restChain) with
              | none => rw [hLcs] at hStep; simp at hStep
              | some _ =>
                cases hEx : execCoreOp s (.agent a) p0 (some (firstId :: restChain))
                    (chainRootCapFn s.cfg s.mat a p0 (firstId :: restChain))
                    false none none .directOrDelegated op with
                | none => rw [hLcs, hEx] at hStep; simp at hStep
                | some pair =>
                  rcases pair with ⟨opEvs, _⟩
                  rw [hLcs, hEx] at hStep; dsimp only at hStep
                  obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                  injection hStep with hEq; subst hEq
                  apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
                  intro e he
                  rcases List.mem_append.mp he with hPre | hOp
                  · rcases List.mem_append.mp hPre with h1 | h2
                    · intro _ _ _ hc; subst hc; simp at h1
                    · rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2
                      intro _ _ _ hc; cases hc
                  · exact execCoreOp_EventInitScopesOK hEx e hOp
  | lblAgentRevoke a _ σ? targetLinkId =>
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
        | some _ =>
          simp only [hLC] at hStep
          obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
          cases σ? with
          | some σ0 =>
            dsimp only at hStep
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases hSc : s.mat.scopeState σ0 with
            | none => simp [hSc] at hStep
            | some _ =>
              simp only [hSc] at hStep
              injection hStep with hEq; subst hEq
              apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
              intro _ he _ _ _ hc; subst hc; simp at he
          | none =>
            dsimp only at hStep
            injection hStep with hEq; subst hEq
            apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
            intro e he
            cases List.mem_append.mp he with
            | inl h1 => intro _ _ _ hc; subst hc; simp at h1
            | inr h2 =>
              rw [List.mem_filterMap] at h2; obtain ⟨σ0, _, hOpt⟩ := h2
              cases hSc0 : s.mat.scopeState σ0 with
              | none => simp [hSc0] at hOpt
              | some _ =>
                simp only [hSc0] at hOpt; injection hOpt with hE; subst hE
                intro _ _ _ hc; cases hc
  | lblReactive evId a chainAct _ rop =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => simp [hStA] at hStep
    | some stAg =>
      cases hWE : s.mat.findWatchEvent evId with
      | none => simp [hStA, hWE] at hStep
      | some triple =>
        rcases triple with ⟨_, σSrc, wev⟩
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
            | some wTriple =>
              rcases wTriple with ⟨pWatch, _, _⟩
              cases hCR : checkScopeRead s.cfg s.mat (.agent a) (some wev.watchChain) σSrc with
              | none => simp [hEC, hCR] at hStep
              | some _ =>
                simp only [hEC, hCR] at hStep
                obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                cases hLcs : collectActiveLinkCores s.cfg s.mat chainAct with
                | none => rw [hLcs] at hStep; simp at hStep
                | some _ =>
                  cases hEx : execCoreOp s (.agent a) pWatch (some chainAct)
                      (chainRootCapFn s.cfg s.mat a pWatch chainAct)
                      false none (reactiveTaintOpt sstSrc σSrc)
                      (.reactive wev.hopsRem) rop with
                  | none => rw [hLcs, hEx] at hStep; simp at hStep
                  | some pair =>
                    rcases pair with ⟨opEvs, _⟩
                    rw [hLcs, hEx] at hStep; dsimp only at hStep
                    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                    injection hStep with hEq; subst hEq
                    apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
                    intro e he
                    rcases List.mem_append.mp he with hPre | hOp
                    · rcases List.mem_append.mp hPre with h1 | h2
                      · intro _ _ _ hc; subst hc; simp at h1
                      · rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2
                        intro _ _ _ hc; cases hc
                    · exact execCoreOp_EventInitScopesOK hEx e hOp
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
            apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat evs hSnap
            intro e he
            exact EventInitScopesOK_of_nonInit (execArtifactMicroOp_nonInit hMop e he)
  | lblBoundary bev =>
    cases bev with
    | clockTick _ _ =>
      dsimp only at hStep
      split at hStep <;> try contradiction
      injection hStep with hEq; subst hEq
      apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
      intro _ he _ _ _ hc; subst hc; simp at he
    | boundaryObs _ _ _ outcome =>
      dsimp only at hStep
      split at hStep <;> try contradiction
      split at hStep
      · split at hStep <;> try contradiction
        cases outcome <;> dsimp only at hStep
        · contradiction
        · split at hStep <;> try contradiction
          injection hStep with hEq; subst hEq
          apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
          intro _ he _ _ _ hc; subst hc; simp at he
        · injection hStep with hEq; subst hEq
          apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
          intro _ he _ _ _ hc; subst hc; simp at he
      · split at hStep <;> try contradiction
        split at hStep <;> try contradiction
        split at hStep <;> try contradiction
        injection hStep with hEq; subst hEq
        apply foldEvents_preserves_ExpSnapsWF s.cfg s.mat _ hSnap
        intro _ he _ _ _ hc; subst hc; simp at he

theorem Steps_preserves_ExpSnapsWF {s s' : State} {trace : List Label}
    (hSnap : ExpSnapsWF s.mat) (hSteps : Steps s trace s') :
    ExpSnapsWF s'.mat := by
  induction hSteps with
  | nil _ => exact hSnap
  | cons hStep _ ih => exact ih (step_preserves_ExpSnapsWF hSnap hStep)

theorem reachable_expSnapsWF {cfg : Config} {s : State} (hReach : Reachable cfg s) :
    ExpSnapsWF s.mat := by
  obtain ⟨_, trace, hSteps⟩ := hReach
  exact Steps_preserves_ExpSnapsWF (initMat_expSnapsWF cfg) hSteps

theorem scopeState_expSnap_of_WF {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) (hSnap : ExpSnapsWF M)
    {σ : ScopeId} {sst : ScopeLocalState}
    (hSc : M.scopeState σ = some sst) (hRole : sst.role = .exp) :
    mapLookup sst.scopeEpoch sst.expSnaps = some (mkExpSnapshot sst) := by
  obtain ⟨st, hMem, hLookS⟩ := scopeState_some_to_stream hSc
  have hLookL := (SortedStreams_mem_iff_lookup hP.sorted).mp hMem
  exact hSnap sst.homeLog st hLookL σ sst hLookS hRole

/-! ### `Safe_PromotionDigestMatchAntiTOCTOU` (`M34`) -/

theorem promoBundleInitFold_inv (cfg : Config) (M : MatState)
    (α : ActorId) (chain? : Option (List DelegationId))
    (bundle : List (SymbolKey × Digest)) (payloads : List (SymbolKey × Artifact))
    (initArts : List (Digest × Artifact))
    (hFold : bundle.foldr (fun (k, d) acc? =>
      match acc?, mapLookup k payloads with
      | some acc, some art =>
        if artifactDigest art == d &&
           canReadDigest cfg M α chain? d &&
           subsetOf art.reqPrims cfg.uDep then
          some (mapSet d art acc)
        else none
      | _, _ => none) (some []) = some initArts) :
    MapUniqueKeys initArts ∧
    (∀ k d, (k, d) ∈ bundle →
      canReadDigest cfg M α chain? d = true ∧
      (∃ art, mapLookup k payloads = some art ∧
        artifactDigest art = d ∧
        subsetOf art.reqPrims cfg.uDep = true) ∧
      (∃ art0, mapLookup d initArts = some art0)) ∧
    (∀ d art, (d, art) ∈ initArts →
      artifactDigest art = d ∧
      canReadDigest cfg M α chain? d = true ∧
      subsetOf art.reqPrims cfg.uDep = true) := by
  let stepInit := fun (kd : SymbolKey × Digest) (acc? : Option (List (Digest × Artifact))) =>
    let (k, d) := kd
    match acc?, mapLookup k payloads with
    | some acc, some art =>
      if artifactDigest art == d &&
         canReadDigest cfg M α chain? d &&
         subsetOf art.reqPrims cfg.uDep then
        some (mapSet d art acc)
      else none
    | _, _ => none
  change bundle.foldr stepInit (some []) = some initArts at hFold
  induction bundle generalizing initArts with
  | nil =>
    simp only [List.foldr_nil] at hFold
    injection hFold with hEq
    subst hEq
    refine ⟨MapUniqueKeys_nil, ?_, ?_⟩
    · intro _ _ h; cases h
    · intro _ _ h; cases h
  | cons hd tl ih =>
    rcases hd with ⟨k0, d0⟩
    rw [List.foldr_cons] at hFold
    cases hRec : tl.foldr stepInit (some []) with
    | none =>
      rw [hRec] at hFold
      dsimp only [stepInit] at hFold
      cases hFold
    | some accRest =>
      rw [hRec] at hFold
      dsimp only [stepInit] at hFold
      cases hPay : mapLookup k0 payloads with
      | none => rw [hPay] at hFold; simp at hFold
      | some art0 =>
        rw [hPay] at hFold
        dsimp only at hFold
        obtain ⟨hGuards, hEq⟩ := ite_some_none_eq_some hFold
        injection hEq with hInitEq
        subst hInitEq
        simp only [Bool.and_eq_true, beq_iff_eq] at hGuards
        rcases hGuards with ⟨⟨hDig0, hRead0⟩, hSub0⟩
        obtain ⟨hUniqR, hBundR, hArtsR⟩ := ih accRest hRec
        refine ⟨MapUniqueKeys_set d0 art0 hUniqR, ?_, ?_⟩
        · intro k d hMem
          cases List.mem_cons.mp hMem with
          | inl hHead =>
            injection hHead with hk hd
            subst hk hd
            exact ⟨hRead0, ⟨art0, hPay, hDig0, hSub0⟩,
              ⟨art0, mapLookup_set_self _ art0 accRest⟩⟩
          | inr hTail =>
            obtain ⟨hR, hPayK, ⟨artR, hLookR⟩⟩ := hBundR k d hTail
            refine ⟨hR, hPayK, ?_⟩
            by_cases hDEq : d = d0
            · subst hDEq
              exact ⟨art0, mapLookup_set_self d art0 accRest⟩
            · rw [mapLookup_set_ne hDEq]
              exact ⟨artR, hLookR⟩
        · intro d art hMem
          unfold mapSet at hMem
          cases List.mem_cons.mp hMem with
          | inl hHead =>
            injection hHead with hd ha
            subst hd ha
            exact ⟨hDig0, hRead0, hSub0⟩
          | inr hTail =>
            exact hArtsR d art (mem_mapErase_sub d0 hTail).1

/-- `Safe_PromotionDigestMatchAntiTOCTOU` (`M34`):
    Every accepted `opCommitPromotion vTgt propId payloads` verifies:
    (a) `prop.committed = false`, active admin quorum `(dedup (setInter prop.approvals sstExp.admins)).length ≥ sstExp.quorum`
        (for arbitrary `sstExp.quorum : Nat`, `0` included), and `subsetOf sstExp.requiredChecks prop.passedChecks = true`;
    (b) For every `(k, d) ∈ prop.bundle`, live `canReadDigest s.cfg s.mat caller chain? d = true` AND
        `∃ art, mapLookup k payloads = some art ∧ artifactDigest art = d ∧ subsetOf art.reqPrims s.cfg.uDep = true`
        (preventing any mid-review TOCTOU swap or private digest theft). -/
/- @tracks M34 -> [C2, P2, P11, P20, P21, P26, P28] -/
theorem Safe_PromotionDigestMatchAntiTOCTOU
    {s : State} {caller : ActorId} {rootPrin : PrincipalId}
    {chain? : Option (List DelegationId)} {capAtScope : ScopeId → Option CapMask}
    {isDirectHuman : Bool} {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {vTgt : NodeId} {propId : PropId}
    {payloads : List (SymbolKey × Artifact)} {evs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
      reactiveTaint? hopOrigin (.opCommitPromotion vTgt propId payloads) = some (evs, extra)) :
    ∃ nstTgt sstExp prop,
      s.mat.nodeState vTgt = some nstTgt ∧
      s.mat.scopeState nstTgt.expScope = some sstExp ∧
      mapLookup propId sstExp.proposals = some prop ∧
      prop.committed = false ∧
      (dedup (setInter prop.approvals sstExp.admins)).length ≥ sstExp.quorum ∧
      subsetOf sstExp.requiredChecks prop.passedChecks = true ∧
      (∀ k d, (k, d) ∈ prop.bundle →
        canReadDigest s.cfg s.mat caller chain? d = true ∧
        ∃ art, mapLookup k payloads = some art ∧
          artifactDigest art = d ∧
          (∀ artApproved, artifactDigest artApproved = d → art = artApproved) ∧
          subsetOf art.reqPrims s.cfg.uDep = true) := by
  unfold execCoreOp at hExec
  dsimp only at hExec
  obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
  cases hNT : s.mat.nodeState vTgt with
  | none => simp [hNT] at hExec
  | some nstTgt =>
    simp only [hNT] at hExec
    cases hSc : s.mat.scopeState nstTgt.expScope with
    | none => simp [hSc] at hExec
    | some sstExp =>
      cases hCap : capAtScope nstTgt.expScope with
      | none => simp [hSc, hCap] at hExec
      | some cExp =>
        simp only [hSc, hCap] at hExec
        cases hProp : mapLookup propId sstExp.proposals with
        | none => simp [hProp] at hExec
        | some prop =>
          simp only [hProp] at hExec
          obtain ⟨hCommCap, hExec⟩ := ite_none_eq_some hExec
          simp only [Bool.or_eq_false_iff] at hCommCap
          obtain ⟨hQuorumChecks, hExec⟩ := ite_none_eq_some hExec
          simp only [Bool.or_eq_false_iff, Bool.not_eq_false', decide_eq_true_eq] at hQuorumChecks
          cases hTC : transClosure s.cfg s.mat vTgt caller chain? prop.bundle payloads with
          | none => simp [hTC] at hExec
          | some tcPair =>
            rcases tcPair with ⟨aClos, kExt⟩
            unfold transClosure at hTC
            obtain ⟨_, hTC⟩ := ite_none_eq_some hTC
            rw [hNT] at hTC; dsimp only at hTC
            rw [hSc] at hTC; dsimp only at hTC
            obtain ⟨_, hTC⟩ := ite_none_eq_some hTC
            split at hTC
            · contradiction
            · rename_i initArts hInit
              have ⟨_, hBundAll, _⟩ :=
                promoBundleInitFold_inv s.cfg s.mat caller chain? prop.bundle payloads initArts hInit
              refine ⟨nstTgt, sstExp, prop, rfl, hSc, hProp, hCommCap.1.1,
                hQuorumChecks.1, hQuorumChecks.2, ?_⟩
              intro k d hMem
              obtain ⟨hR, ⟨art, hPayK, hDig, hSub⟩, _⟩ := hBundAll k d hMem
              exact ⟨hR, art, hPayK, hDig,
                fun artApproved hApp => artifactDigest_injective (hDig.trans hApp.symm), hSub⟩

/-! ### `Safe_PromotionDependencyClosure` (`M34`) -/

theorem visSubsumes_implies_visAllows
    {vis1 : Visibility} {adm1 sub1 : List PrincipalId}
    {vis2 : Visibility} {adm2 sub2 : List PrincipalId}
    (hSub : visSubsumes vis1 adm1 sub1 vis2 adm2 sub2 = true)
    (p : PrincipalId)
    (hAllow1 : visAllows vis1 adm1 sub1 p = true) :
    visAllows vis2 adm2 sub2 p = true := by
  cases vis1 with
  | mk b1 r1 =>
    cases vis2 with
    | mk b2 r2 =>
      unfold visSubsumes at hSub
      unfold visAllows at hAllow1 ⊢
      cases r1 with
      | allPrin =>
        cases r2 with
        | allPrin => rfl
        | finSet _ => simp at hSub
      | finSet p1 =>
        cases r2 with
        | allPrin => rfl
        | finSet p2 =>
          dsimp only at hSub hAllow1 ⊢
          have hSubIff := (subsetOf_iff _ _).mp hSub
          simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hAllow1 ⊢
          have hIn1 : p ∈ setUnion adm1 (setUnion (if b1 then sub1 else []) p1) := by
            rw [mem_setUnion, mem_setUnion]
            rcases hAllow1 with (hAdm | ⟨hInc, hS⟩) | hP1
            · exact Or.inl hAdm
            · apply Or.inr; apply Or.inl; simp [hInc, hS]
            · exact Or.inr (Or.inr hP1)
          have hIn2 := hSubIff p hIn1
          rw [mem_setUnion, mem_setUnion] at hIn2
          rcases hIn2 with hAdm2 | hMid2 | hP2
          · exact Or.inl (Or.inl hAdm2)
          · cases b2 with
            | true =>
              simp only [↓reduceIte] at hMid2
              exact Or.inl (Or.inr ⟨rfl, hMid2⟩)
            | false =>
              simp at hMid2
          · exact Or.inr hP2

theorem resExpSubsumed_some_inv (cfg : Config) (M : MatState)
    (α : ActorId) (chain? : Option (List DelegationId))
    (tgtVis : Visibility) (tgtAdmins : List PrincipalId)
    (k : SymbolKey) (fuel : Nat) (v : NodeId) (t : Nat)
    (ancestors : List NodeId) (visited : List (NodeId × Nat)) (dRes : Digest)
    (hRes : (resExpSubsumed cfg M α chain? tgtVis tgtAdmins k fuel v t ancestors visited).1 = some dRes) :
    ∃ vSrc nstSrc sstSrc tSrc eMinSrc snapSrc,
      M.nodeState vSrc = some nstSrc ∧
      M.scopeState nstSrc.expScope = some sstSrc ∧
      tSrc ≤ sstSrc.scopeEpoch ∧
      checkScopeRead cfg M α chain? nstSrc.expScope = some eMinSrc ∧
      mapLookup tSrc sstSrc.expSnaps = some snapSrc ∧
      visSubsumes tgtVis tgtAdmins [] sstSrc.vis sstSrc.admins [] = true ∧
      visSubsumes tgtVis tgtAdmins [] snapSrc.vis snapSrc.admins [] = true := by
  induction fuel generalizing v t ancestors visited dRes with
  | zero => simp [resExpSubsumed] at hRes
  | succ fuel' ih =>
    unfold resExpSubsumed at hRes
    cases hNV : M.nodeState v with
    | none => simp [hNV] at hRes
    | some nst =>
      simp only [hNV] at hRes
      cases hSc : M.scopeState nst.expScope with
      | none => simp [hSc] at hRes
      | some sst =>
        simp only [hSc] at hRes
        by_cases hGt : t > sst.scopeEpoch
        · simp [hGt] at hRes
        · have hGtF : decide (t > sst.scopeEpoch) = false := decide_eq_false_iff_not.mpr hGt
          have hLe : t ≤ sst.scopeEpoch := by omega
          simp only [hGtF, Bool.false_eq_true, ↓reduceIte] at hRes
          by_cases hSubSst : visSubsumes tgtVis tgtAdmins [] sst.vis sst.admins [] = true
          · simp only [hSubSst, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hRes
            cases hCR : checkScopeRead cfg M α chain? nst.expScope with
            | none => simp [hCR] at hRes
            | some eMin =>
              cases hSnap : mapLookup t sst.expSnaps with
              | none => simp [hCR, hSnap] at hRes
              | some snap =>
                simp only [hCR, hSnap] at hRes
                by_cases hSubSnap : visSubsumes tgtVis tgtAdmins [] snap.vis snap.admins [] = true
                · simp only [hSubSnap, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hRes
                  have hSelf : ∃ vSrc nstSrc sstSrc tSrc eMinSrc snapSrc,
                      M.nodeState vSrc = some nstSrc ∧
                      M.scopeState nstSrc.expScope = some sstSrc ∧
                      tSrc ≤ sstSrc.scopeEpoch ∧
                      checkScopeRead cfg M α chain? nstSrc.expScope = some eMinSrc ∧
                      mapLookup tSrc sstSrc.expSnaps = some snapSrc ∧
                      visSubsumes tgtVis tgtAdmins [] sstSrc.vis sstSrc.admins [] = true ∧
                      visSubsumes tgtVis tgtAdmins [] snapSrc.vis snapSrc.admins [] = true :=
                    ⟨v, nst, sst, t, eMin, snap, hNV, hSc, hLe, hCR, hSnap, hSubSst, hSubSnap⟩
                  cases hLocal : (match mapLookup k snap.ov with
                    | some (.localValue d, ew) => if decide (ew ≥ eMin) then some (some d) else none
                    | some (.suppress, ew) => if decide (ew ≥ eMin) then some none else none
                    | _ => none) with
                  | some _ => exact hSelf
                  | none =>
                    -- Either resolved by local PinKeyDigest/anchoredClosure (hSelf holds!), or recursively!
                    exact hSelf
                · have hSubSnapF := Bool.eq_false_iff.mpr hSubSnap
                  simp [hSubSnapF] at hRes
          · have hSubSstF := Bool.eq_false_iff.mpr hSubSst
            simp [hSubSstF] at hRes

/-- Wait: let's ALSO prove the stronger ALL-HOPS subsumption invariant on `resExpSubsumed`:
    Not only does the starting node `v` pass `visSubsumes`, EVERY upstream node consulted along
    the winning resolution path in `resExpSubsumed` passes `visSubsumes`! -/
theorem resExpSubsumed_winningLeaf_inv (cfg : Config) (M : MatState)
    (α : ActorId) (chain? : Option (List DelegationId))
    (tgtVis : Visibility) (tgtAdmins : List PrincipalId)
    (k : SymbolKey) (fuel : Nat) (v : NodeId) (t : Nat)
    (ancestors : List NodeId) (visited : List (NodeId × Nat)) (dRes : Digest)
    (hRes : (resExpSubsumed cfg M α chain? tgtVis tgtAdmins k fuel v t ancestors visited).1 = some dRes) :
    ∃ vWin nstWin sstWin tWin eMinWin snapWin,
      M.nodeState vWin = some nstWin ∧
      M.scopeState nstWin.expScope = some sstWin ∧
      tWin ≤ sstWin.scopeEpoch ∧
      checkScopeRead cfg M α chain? nstWin.expScope = some eMinWin ∧
      mapLookup tWin sstWin.expSnaps = some snapWin ∧
      visSubsumes tgtVis tgtAdmins [] sstWin.vis sstWin.admins [] = true ∧
      visSubsumes tgtVis tgtAdmins [] snapWin.vis snapWin.admins [] = true ∧
      ((∃ ew, mapLookup k snapWin.ov = some (.localValue dRes, ew) ∧ ew ≥ eMinWin) ∨
       (∃ mode ∈ snapWin.deps.map Prod.snd, ∃ ewA,
          mode = .pinKeyDigest k dRes ∧
          (∃ art0, mapLookup dRes snapWin.scopeArtifacts = some (art0, ewA)) ∧ ewA ≥ eMinWin) ∨
       (∃ ewa, mapLookup k snapWin.anchoredClosure = some (dRes, ewa) ∧ ewa ≥ eMinWin)) := by
  induction fuel generalizing v t ancestors visited dRes with
  | zero => simp [resExpSubsumed] at hRes
  | succ fuel' ih =>
    unfold resExpSubsumed at hRes
    cases hNV : M.nodeState v with
    | none => simp [hNV] at hRes
    | some nst =>
      simp only [hNV] at hRes
      cases hSc : M.scopeState nst.expScope with
      | none => simp [hSc] at hRes
      | some sst =>
        simp only [hSc] at hRes
        by_cases hGt : t > sst.scopeEpoch
        · simp [hGt] at hRes
        · have hGtF : decide (t > sst.scopeEpoch) = false := decide_eq_false_iff_not.mpr hGt
          have hLe : t ≤ sst.scopeEpoch := by omega
          simp only [hGtF, Bool.false_eq_true, ↓reduceIte] at hRes
          by_cases hSubSst : visSubsumes tgtVis tgtAdmins [] sst.vis sst.admins [] = true
          · simp only [hSubSst, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hRes
            cases hCR : checkScopeRead cfg M α chain? nst.expScope with
            | none => simp [hCR] at hRes
            | some eMin =>
              cases hSnap : mapLookup t sst.expSnaps with
              | none => simp [hCR, hSnap] at hRes
              | some snap =>
                rw [hCR, hSnap] at hRes
                dsimp only at hRes
                by_cases hSubSnap : visSubsumes tgtVis tgtAdmins [] snap.vis snap.admins [] = true
                · have hNotSubF : (!visSubsumes tgtVis tgtAdmins [] snap.vis snap.admins []) = false := by
                    simp [hSubSnap]
                  rw [hNotSubF, ite_false_eq_true] at hRes
                  split at hRes
                  · rename_i resOpt hLocal
                    dsimp only at hRes
                    subst hRes
                    cases hOv : mapLookup k snap.ov with
                    | none => rw [hOv] at hLocal; simp at hLocal
                    | some pair =>
                      rcases pair with ⟨cell, ew⟩
                      rw [hOv] at hLocal
                      cases cell with
                      | inherit => simp at hLocal
                      | suppress =>
                        dsimp only at hLocal
                        split at hLocal <;> simp at hLocal
                      | localValue d0 =>
                        dsimp only at hLocal
                        obtain ⟨hGe, hEqD⟩ := ite_some_none_eq_some hLocal
                        injection hEqD with hEqD'
                        injection hEqD' with hd0
                        subst hd0
                        exact ⟨v, nst, sst, t, eMin, snap, hNV, hSc, hLe, hCR, hSnap,
                          hSubSst, hSubSnap, Or.inl ⟨ew, hOv, decide_eq_true_eq.mp hGe⟩⟩
                  · rename_i hLocal
                    let stepEdge := fun (acc : Option Digest × List (NodeId × Nat))
                        (edge : NodeId × DepEdgeMode) =>
                      let (found?, visAcc) := acc
                      let (vUp, mode) := edge
                      match found? with
                      | some dDone => (some dDone, visAcc)
                      | none =>
                        match mode with
                        | .pinKeyDigest k0 d0 =>
                          if k == k0 then
                            match mapLookup d0 snap.scopeArtifacts with
                            | some (_, ewA) =>
                              if decide (ewA ≥ eMin) then (some d0, visAcc) else (none, visAcc)
                            | none => (none, visAcc)
                          else (none, visAcc)
                        | .track ch =>
                          if vUp ∈ ancestors then (none, visAcc)
                          else
                            match M.nodeState vUp with
                            | none => (none, visAcc)
                            | some nstUp =>
                              match M.scopeState nstUp.expScope with
                              | none => (none, visAcc)
                              | some sstUp =>
                                match mapLookup ch sstUp.chanCursor with
                                | none => (none, visAcc)
                                | some tUp =>
                                  if (vUp, tUp) ∈ visAcc then (none, visAcc)
                                  else
                                    resExpSubsumed cfg M α chain? tgtVis tgtAdmins k fuel'
                                      vUp tUp (vUp :: ancestors) ((vUp, tUp) :: visAcc)
                        | .pinSnap t0 =>
                          if vUp ∈ ancestors then (none, visAcc)
                          else
                            match M.nodeState vUp with
                            | none => (none, visAcc)
                            | some nstUp =>
                              match M.scopeState nstUp.expScope with
                              | none => (none, visAcc)
                              | some sstUp =>
                                if decide (t0 ≤ sstUp.scopeEpoch) && !decide ((vUp, t0) ∈ visAcc) then
                                  resExpSubsumed cfg M α chain? tgtVis tgtAdmins k fuel'
                                    vUp t0 (vUp :: ancestors) ((vUp, t0) :: visAcc)
                                else (none, visAcc)
                    have hFoldInv : ∀ (edges : List (NodeId × DepEdgeMode))
                        (f0 : Option Digest) (vis0 : List (NodeId × Nat)) (dF : Digest),
                        (∀ e ∈ edges, e ∈ snap.deps) →
                        (edges.foldl stepEdge (f0, vis0)).1 = some dF →
                        f0 = some dF ∨
                        (∃ ewA art0, DepEdgeMode.pinKeyDigest k dF ∈ snap.deps.map Prod.snd ∧
                          mapLookup dF snap.scopeArtifacts = some (art0, ewA) ∧ ewA ≥ eMin) ∨
                        (∃ vUp tUp ancUp visUp,
                          (resExpSubsumed cfg M α chain? tgtVis tgtAdmins k fuel'
                            vUp tUp ancUp visUp).1 = some dF) := by
                      intro edges
                      induction edges with
                      | nil =>
                        intro f0 _ dF _ hF
                        simp only [List.foldl_nil] at hF
                        exact Or.inl hF
                      | cons hd tl ihE =>
                        rcases hd with ⟨vUp, mode⟩
                        intro f0 vis0 dF hSubE hF
                        rw [List.foldl_cons] at hF
                        have hSubTl : ∀ e ∈ tl, e ∈ snap.deps :=
                          fun e he => hSubE e (List.Mem.tail _ he)
                        have hHeadMem : (vUp, mode) ∈ snap.deps :=
                          hSubE (vUp, mode) (List.Mem.head tl)
                        cases f0 with
                        | some dAlready =>
                          dsimp only [stepEdge] at hF
                          cases ihE (some dAlready) vis0 dF hSubTl hF with
                          | inl hEq => exact Or.inl hEq
                          | inr hRest => exact Or.inr hRest
                        | none =>
                          dsimp only [stepEdge] at hF
                          cases mode with
                          | pinKeyDigest k0 d0 =>
                            dsimp only at hF
                            by_cases hkEq : (k == k0) = true
                            · simp only [hkEq, ↓reduceIte] at hF
                              have hkEq' : k = k0 := beq_iff_eq.mp hkEq
                              subst hkEq'
                              cases hSA : mapLookup d0 snap.scopeArtifacts with
                              | none =>
                                rw [hSA] at hF
                                cases ihE none vis0 dF hSubTl hF with
                                | inl hC => cases hC
                                | inr hR => exact Or.inr hR
                              | some artPair =>
                                rcases artPair with ⟨art0, ewA⟩
                                rw [hSA] at hF
                                dsimp only at hF
                                by_cases hGeA : ewA ≥ eMin
                                · simp only [hGeA, decide_true, ↓reduceIte] at hF
                                  cases ihE (some d0) vis0 dF hSubTl hF with
                                  | inl hEq =>
                                    injection hEq with hdEq; subst hdEq
                                    refine Or.inr (Or.inl ⟨ewA, art0, ?_, hSA, hGeA⟩)
                                    exact List.mem_map.mpr ⟨(vUp, .pinKeyDigest k d0), hHeadMem, rfl⟩
                                  | inr hR => exact Or.inr hR
                                · simp only [hGeA, decide_false, Bool.false_eq_true, ↓reduceIte] at hF
                                  cases ihE none vis0 dF hSubTl hF with
                                  | inl hC => cases hC
                                  | inr hR => exact Or.inr hR
                            · have hkF := Bool.eq_false_iff.mpr hkEq
                              simp only [hkF, Bool.false_eq_true, ↓reduceIte] at hF
                              cases ihE none vis0 dF hSubTl hF with
                              | inl hC => cases hC
                              | inr hR => exact Or.inr hR
                          | track ch =>
                            dsimp only at hF
                            by_cases hAnc : vUp ∈ ancestors
                            · simp only [hAnc, ↓reduceIte] at hF
                              cases ihE none vis0 dF hSubTl hF with
                              | inl hC => cases hC
                              | inr hR => exact Or.inr hR
                            · simp only [hAnc, ↓reduceIte] at hF
                              cases h1 : M.nodeState vUp with
                              | none =>
                                rw [h1] at hF
                                cases ihE none vis0 dF hSubTl hF with
                                | inl hC => cases hC
                                | inr hR => exact Or.inr hR
                              | some nstUp =>
                                rw [h1] at hF; dsimp only at hF
                                cases h2 : M.scopeState nstUp.expScope with
                                | none =>
                                  rw [h2] at hF
                                  cases ihE none vis0 dF hSubTl hF with
                                  | inl hC => cases hC
                                  | inr hR => exact Or.inr hR
                                | some sstUp =>
                                  rw [h2] at hF; dsimp only at hF
                                  cases h3 : mapLookup ch sstUp.chanCursor with
                                  | none =>
                                    rw [h3] at hF
                                    cases ihE none vis0 dF hSubTl hF with
                                    | inl hC => cases hC
                                    | inr hR => exact Or.inr hR
                                  | some tUp =>
                                    rw [h3] at hF; dsimp only at hF
                                    by_cases hVis : (vUp, tUp) ∈ vis0
                                    · simp only [hVis, ↓reduceIte] at hF
                                      cases ihE none vis0 dF hSubTl hF with
                                      | inl hC => cases hC
                                      | inr hR => exact Or.inr hR
                                    · simp only [hVis, ↓reduceIte] at hF
                                      cases hRecRes : resExpSubsumed cfg M α chain? tgtVis tgtAdmins k fuel'
                                          vUp tUp (vUp :: ancestors) ((vUp, tUp) :: vis0) with
                                      | mk rOpt vNext =>
                                        rw [hRecRes] at hF
                                        cases ihE rOpt vNext dF hSubTl hF with
                                        | inl hEq =>
                                          subst hEq
                                          refine Or.inr (Or.inr ⟨vUp, tUp, vUp :: ancestors, (vUp, tUp) :: vis0, ?_⟩)
                                          rw [hRecRes]
                                        | inr hR => exact Or.inr hR
                          | pinSnap t0 =>
                            dsimp only at hF
                            by_cases hAnc : vUp ∈ ancestors
                            · simp only [hAnc, ↓reduceIte] at hF
                              cases ihE none vis0 dF hSubTl hF with
                              | inl hC => cases hC
                              | inr hR => exact Or.inr hR
                            · simp only [hAnc, ↓reduceIte] at hF
                              cases h1 : M.nodeState vUp with
                              | none =>
                                rw [h1] at hF
                                cases ihE none vis0 dF hSubTl hF with
                                | inl hC => cases hC
                                | inr hR => exact Or.inr hR
                              | some nstUp =>
                                rw [h1] at hF; dsimp only at hF
                                cases h2 : M.scopeState nstUp.expScope with
                                | none =>
                                  rw [h2] at hF
                                  cases ihE none vis0 dF hSubTl hF with
                                  | inl hC => cases hC
                                  | inr hR => exact Or.inr hR
                                | some sstUp =>
                                  rw [h2] at hF; dsimp only at hF
                                  by_cases hCondP : (decide (t0 ≤ sstUp.scopeEpoch) && !decide ((vUp, t0) ∈ vis0)) = true
                                  · simp only [hCondP, ↓reduceIte] at hF
                                    cases hRecRes : resExpSubsumed cfg M α chain? tgtVis tgtAdmins k fuel'
                                        vUp t0 (vUp :: ancestors) ((vUp, t0) :: vis0) with
                                    | mk rOpt vNext =>
                                      rw [hRecRes] at hF
                                      cases ihE rOpt vNext dF hSubTl hF with
                                      | inl hEq =>
                                        subst hEq
                                        refine Or.inr (Or.inr ⟨vUp, t0, vUp :: ancestors, (vUp, t0) :: vis0, ?_⟩)
                                        rw [hRecRes]
                                      | inr hR => exact Or.inr hR
                                  · have hCondPF := Bool.eq_false_iff.mpr hCondP
                                    simp only [hCondPF, Bool.false_eq_true, ↓reduceIte] at hF
                                    cases ihE none vis0 dF hSubTl hF with
                                    | inl hC => cases hC
                                    | inr hR => exact Or.inr hR
                    split at hRes
                    · rename_i dF hFold1
                      injection hRes with hdEq; subst hdEq
                      rcases hFoldInv snap.deps none visited dF (fun _ h => h) hFold1 with
                        hImpossible | ⟨ewA, art0, hPinMem, hSA, hGeA⟩ | ⟨vUp, tUp, ancUp, visUp, hRecWin⟩
                      · cases hImpossible
                      · exact ⟨v, nst, sst, t, eMin, snap, hNV, hSc, hLe, hCR, hSnap,
                          hSubSst, hSubSnap,
                          Or.inr (Or.inl ⟨.pinKeyDigest k dF, hPinMem, ewA, rfl, ⟨art0, hSA⟩, hGeA⟩)⟩
                      · exact ih vUp tUp ancUp visUp dF hRecWin
                    · rename_i hFoldNone
                      cases hAnc : mapLookup k snap.anchoredClosure with
                      | none => rw [hAnc] at hRes; simp at hRes
                      | some ancPair =>
                        rcases ancPair with ⟨dAnc, ewa⟩
                        rw [hAnc] at hRes; dsimp only at hRes
                        by_cases hGeAnc : ewa ≥ eMin
                        · simp only [hGeAnc, decide_true, ↓reduceIte] at hRes
                          injection hRes with hdEq; subst hdEq
                          exact ⟨v, nst, sst, t, eMin, snap, hNV, hSc, hLe, hCR, hSnap,
                            hSubSst, hSubSnap, Or.inr (Or.inr ⟨ewa, hAnc, hGeAnc⟩)⟩
                        · simp [hGeAnc] at hRes
                · have hSubSnapF := Bool.eq_false_iff.mpr hSubSnap
                  simp [hSubSnapF] at hRes
          · have hSubSstF := Bool.eq_false_iff.mpr hSubSst
            simp [hSubSstF] at hRes

/-- Dependency reference check property verified by `transClosure` on every `(kDep, dOpt) ∈ art.depRefs`
    of every artifact `(d, art) ∈ aClos`. -/
def PromoDepRefChecked (cfg : Config) (M : MatState) (vTgt : NodeId)
    (sstTgt : ScopeLocalState) (α : ActorId) (chain? : Option (List DelegationId))
    (bundle : List (SymbolKey × Digest))
    (aClos : List (Digest × Artifact)) (kExt : List (SymbolKey × Digest))
    (kDep : SymbolKey) (dOpt : Option Digest) : Prop :=
  (∃ dBund artBund,
    mapLookup kDep bundle = some dBund ∧
    (match dOpt with | none => true | some dReq => dBund == dReq) = true ∧
    mapLookup dBund aClos = some artBund) ∨
  (mapLookup kDep bundle = none ∧
   ∃ dRes artDep,
    (resExpSubsumed cfg M α chain? sstTgt.vis sstTgt.admins
       kDep (M.activeNodes.length + 1) vTgt sstTgt.scopeEpoch
       [vTgt] [(vTgt, sstTgt.scopeEpoch)]).1 = some dRes ∧
    (match dOpt with | none => true | some dReq => dRes == dReq) = true ∧
    mapLookup kDep kExt = some dRes ∧
    mapLookup dRes aClos = some artDep ∧
    ∃ vWin nstWin sstWin tWin eMinWin snapWin,
      M.nodeState vWin = some nstWin ∧
      M.scopeState nstWin.expScope = some sstWin ∧
      tWin ≤ sstWin.scopeEpoch ∧
      checkScopeRead cfg M α chain? nstWin.expScope = some eMinWin ∧
      mapLookup tWin sstWin.expSnaps = some snapWin ∧
      visSubsumes sstTgt.vis sstTgt.admins [] sstWin.vis sstWin.admins [] = true ∧
      visSubsumes sstTgt.vis sstTgt.admins [] snapWin.vis snapWin.admins [] = true ∧
      ((∃ ew, mapLookup kDep snapWin.ov = some (.localValue dRes, ew) ∧ ew ≥ eMinWin) ∨
       (∃ mode ∈ snapWin.deps.map Prod.snd, ∃ ewA,
          mode = .pinKeyDigest kDep dRes ∧
          (∃ art0, mapLookup dRes snapWin.scopeArtifacts = some (art0, ewA)) ∧ ewA ≥ eMinWin) ∨
       (∃ ewa, mapLookup kDep snapWin.anchoredClosure = some (dRes, ewa) ∧ ewa ≥ eMinWin)))

theorem PromoDepRefChecked_mono {cfg : Config} {M : MatState} {vTgt : NodeId}
    {sstTgt : ScopeLocalState} {α : ActorId} {chain? : Option (List DelegationId)}
    {bundle : List (SymbolKey × Digest)}
    {a1 a2 : List (Digest × Artifact)} {k1 k2 : List (SymbolKey × Digest)}
    {kDep : SymbolKey} {dOpt : Option Digest}
    (hMonoA : ∀ d a, mapLookup d a1 = some a → mapLookup d a2 = some a)
    (hMonoK : ∀ k d, mapLookup k k1 = some d → mapLookup k k2 = some d)
    (h : PromoDepRefChecked cfg M vTgt sstTgt α chain? bundle a1 k1 kDep dOpt) :
    PromoDepRefChecked cfg M vTgt sstTgt α chain? bundle a2 k2 kDep dOpt := by
  rcases h with ⟨dBund, artBund, hB, hOpt, hLA⟩ | ⟨hNoB, dRes, artDep, hRes, hOpt, hLK, hLA, hWin⟩
  · exact Or.inl ⟨dBund, artBund, hB, hOpt, hMonoA dBund artBund hLA⟩
  · exact Or.inr ⟨hNoB, dRes, artDep, hRes, hOpt, hMonoK kDep dRes hLK, hMonoA dRes artDep hLA, hWin⟩

theorem transClosure_inv
    {cfg : Config} {M : MatState} {vTgt : NodeId}
    {α : ActorId} {chain? : Option (List DelegationId)}
    {bundle : List (SymbolKey × Digest)}
    {payloads : List (SymbolKey × Artifact)}
    {aClos : List (Digest × Artifact)} {kExt : List (SymbolKey × Digest)}
    (hTC : transClosure cfg M vTgt α chain? bundle payloads = some (aClos, kExt)) :
    ∃ nstTgt sstTgt,
      bundle ≠ [] ∧
      M.nodeState vTgt = some nstTgt ∧
      M.scopeState nstTgt.expScope = some sstTgt ∧
      MapUniqueKeys aClos ∧
      MapUniqueKeys kExt ∧
      (∀ k d, (k, d) ∈ bundle →
        canReadDigest cfg M α chain? d = true ∧
        (∃ art, mapLookup k payloads = some art ∧
          artifactDigest art = d ∧
          subsetOf art.reqPrims cfg.uDep = true) ∧
        (∃ artB, (d, artB) ∈ aClos ∧ mapLookup d aClos = some artB)) ∧
      (∀ k d, (k, d) ∈ kExt →
        mapLookup k bundle = none ∧
        (resExpSubsumed cfg M α chain? sstTgt.vis sstTgt.admins
          k (M.activeNodes.length + 1) vTgt sstTgt.scopeEpoch
          [vTgt] [(vTgt, sstTgt.scopeEpoch)]).1 = some d ∧
        (∃ artD, (d, artD) ∈ aClos ∧ mapLookup d aClos = some artD)) ∧
      (∀ d art, (d, art) ∈ aClos →
        artifactDigest art = d ∧
        canReadDigest cfg M α chain? d = true ∧
        subsetOf art.reqPrims cfg.uDep = true ∧
        ∀ kDep dOpt, (kDep, dOpt) ∈ art.depRefs →
          PromoDepRefChecked cfg M vTgt sstTgt α chain? bundle aClos kExt kDep dOpt) := by
  unfold transClosure at hTC
  obtain ⟨hNotEmpty, hTC⟩ := ite_none_eq_some hTC
  have hBundNe : bundle ≠ [] := by
    intro hNil; subst hNil; simp at hNotEmpty
  cases hNT : M.nodeState vTgt with
  | none => simp [hNT] at hTC
  | some nstTgt =>
    rw [hNT] at hTC; dsimp only at hTC
    cases hST : M.scopeState nstTgt.expScope with
    | none => simp [hST] at hTC
    | some sstTgt =>
      rw [hST] at hTC; dsimp only at hTC
      obtain ⟨_, hTC⟩ := ite_none_eq_some hTC
      split at hTC
      · contradiction
      · rename_i initArts hInit
        obtain ⟨hUniqInit, hBundInit, hArtsInit⟩ :=
          promoBundleInitFold_inv cfg M α chain? bundle payloads initArts hInit
        let stepDep := fun
            (st? : Option (List (Digest × Artifact) × List (Digest × Artifact) × List (SymbolKey × Digest)))
            (dep : SymbolKey × Option Digest) =>
          let (kDep, dOpt) := dep
          match st? with
          | none => none
          | some (qAcc, aAcc, kAcc) =>
            match mapLookup kDep bundle with
            | some dBund =>
              let matchOpt := match dOpt with | none => true | some dReq => dBund == dReq
              if matchOpt then some (qAcc, aAcc, kAcc) else none
            | none =>
              match (resExpSubsumed cfg M α chain? sstTgt.vis sstTgt.admins
                  kDep (M.activeNodes.length + 1) vTgt sstTgt.scopeEpoch
                  [vTgt] [(vTgt, sstTgt.scopeEpoch)]).1 with
              | none => none
              | some dRes =>
                let matchOpt := match dOpt with | none => true | some dReq => dRes == dReq
                let consistentExt :=
                  match mapLookup kDep kAcc with
                  | none => true
                  | some dPrev => dPrev == dRes
                if !matchOpt || !consistentExt then none
                else
                  match mapLookup dRes aAcc with
                  | some _ => some (qAcc, aAcc, mapSet kDep dRes kAcc)
                  | none =>
                    match lookupReadableArtifact cfg M α chain? dRes with
                    | some artDep =>
                      if artifactDigest artDep == dRes && subsetOf artDep.reqPrims cfg.uDep then
                        some (qAcc ++ [(dRes, artDep)], mapSet dRes artDep aAcc, mapSet kDep dRes kAcc)
                      else none
                    | none => none
        have hStepDepOne : ∀ (q0 a0 : List (Digest × Artifact)) (k0 : List (SymbolKey × Digest))
            (kDep : SymbolKey) (dOpt : Option Digest)
            (q1 a1 : List (Digest × Artifact)) (k1 : List (SymbolKey × Digest)),
            MapUniqueKeys a0 →
            MapUniqueKeys k0 →
            (∀ k d, (k, d) ∈ bundle → ∃ artB, mapLookup d a0 = some artB) →
            (∀ d art, (d, art) ∈ q0 → mapLookup d a0 = some art) →
            (∀ k d, (k, d) ∈ k0 →
              mapLookup k bundle = none ∧
              (resExpSubsumed cfg M α chain? sstTgt.vis sstTgt.admins
                k (M.activeNodes.length + 1) vTgt sstTgt.scopeEpoch
                [vTgt] [(vTgt, sstTgt.scopeEpoch)]).1 = some d ∧
              ∃ artD, mapLookup d a0 = some artD) →
            (∀ d art, (d, art) ∈ a0 →
              artifactDigest art = d ∧
              canReadDigest cfg M α chain? d = true ∧
              subsetOf art.reqPrims cfg.uDep = true) →
            stepDep (some (q0, a0, k0)) (kDep, dOpt) = some (q1, a1, k1) →
            MapUniqueKeys a1 ∧
            MapUniqueKeys k1 ∧
            (∀ d art, mapLookup d a0 = some art → mapLookup d a1 = some art) ∧
            (∀ k d, mapLookup k k0 = some d → mapLookup k k1 = some d) ∧
            (∀ p ∈ q0, p ∈ q1) ∧
            (∀ d art, (d, art) ∈ q1 → mapLookup d a1 = some art) ∧
            (∀ d art, (d, art) ∈ a1 → (d, art) ∈ a0 ∨ (d, art) ∈ q1) ∧
            (∀ k d, (k, d) ∈ k1 →
              mapLookup k bundle = none ∧
              (resExpSubsumed cfg M α chain? sstTgt.vis sstTgt.admins
                k (M.activeNodes.length + 1) vTgt sstTgt.scopeEpoch
                [vTgt] [(vTgt, sstTgt.scopeEpoch)]).1 = some d ∧
              ∃ artD, mapLookup d a1 = some artD) ∧
            (∀ d art, (d, art) ∈ a1 →
              artifactDigest art = d ∧
              canReadDigest cfg M α chain? d = true ∧
              subsetOf art.reqPrims cfg.uDep = true) ∧
            PromoDepRefChecked cfg M vTgt sstTgt α chain? bundle a1 k1 kDep dOpt := by
          intro q0 a0 k0 kDep dOpt q1 a1 k1 hUA hUK hBA hQA hKA hAA hOne
          dsimp only [stepDep] at hOne
          cases hB : mapLookup kDep bundle with
          | some dBund =>
            rw [hB] at hOne
            dsimp only at hOne
            obtain ⟨hMatch, hEq⟩ := ite_some_none_eq_some hOne
            injection hEq with hT
            injection hT with hq hAK
            injection hAK with ha hk
            subst hq ha hk
            obtain ⟨artBund, hLookAB⟩ := hBA kDep dBund (mapLookup_some_mem hB)
            exact ⟨hUA, hUK, fun _ _ h => h, fun _ _ h => h, fun _ h => h, hQA,
              fun _ _ h => Or.inl h, hKA, hAA,
              Or.inl ⟨dBund, artBund, hB, hMatch, hLookAB⟩⟩
          | none =>
            rw [hB] at hOne
            dsimp only at hOne
            cases hRes : (resExpSubsumed cfg M α chain? sstTgt.vis sstTgt.admins
                kDep (M.activeNodes.length + 1) vTgt sstTgt.scopeEpoch
                [vTgt] [(vTgt, sstTgt.scopeEpoch)]).1 with
            | none => rw [hRes] at hOne; simp at hOne
            | some dRes =>
              rw [hRes] at hOne
              dsimp only at hOne
              obtain ⟨hMC, hOne⟩ := ite_none_eq_some hOne
              simp only [Bool.or_eq_false_iff, Bool.not_eq_false'] at hMC
              rcases hMC with ⟨hMatch, hConsist⟩
              have hWin := resExpSubsumed_winningLeaf_inv cfg M α chain? sstTgt.vis sstTgt.admins
                kDep (M.activeNodes.length + 1) vTgt sstTgt.scopeEpoch
                [vTgt] [(vTgt, sstTgt.scopeEpoch)] dRes hRes
              have hMonoK : ∀ k d, mapLookup k k0 = some d → mapLookup k (mapSet kDep dRes k0) = some d := by
                intro k d hkLook
                by_cases hkEq : k = kDep
                · subst hkEq
                  rw [hkLook] at hConsist
                  dsimp only at hConsist
                  have hdEq : d = dRes := beq_iff_eq.mp hConsist
                  subst hdEq
                  exact mapLookup_set_self k d k0
                · rw [mapLookup_set_ne hkEq]
                  exact hkLook
              cases hA0 : mapLookup dRes a0 with
              | some artExisting =>
                rw [hA0] at hOne
                dsimp only at hOne
                injection hOne with hT
                injection hT with hq hAK
                injection hAK with ha hk
                subst hq ha hk
                refine ⟨hUA, MapUniqueKeys_set kDep dRes hUK, fun _ _ h => h, hMonoK,
                  fun _ h => h, hQA, fun _ _ h => Or.inl h, ?_, hAA,
                  Or.inr ⟨hB, dRes, artExisting, hRes, hMatch,
                    mapLookup_set_self kDep dRes k0, hA0, hWin⟩⟩
                intro k d hkMem
                unfold mapSet at hkMem
                cases List.mem_cons.mp hkMem with
                | inl hHead =>
                  injection hHead with hk hd
                  subst hk hd
                  exact ⟨hB, hRes, ⟨artExisting, hA0⟩⟩
                | inr hTail =>
                  exact hKA k d (mem_mapErase_sub kDep hTail).1
              | none =>
                rw [hA0] at hOne
                dsimp only at hOne
                cases hReadA : lookupReadableArtifact cfg M α chain? dRes with
                | none => rw [hReadA] at hOne; simp at hOne
                | some artDep =>
                  rw [hReadA] at hOne
                  dsimp only at hOne
                  obtain ⟨hDigSub, hEq⟩ := ite_some_none_eq_some hOne
                  injection hEq with hT
                  injection hT with hq hAK
                  injection hAK with ha hk
                  subst hq ha hk
                  simp only [Bool.and_eq_true, beq_iff_eq] at hDigSub
                  rcases hDigSub with ⟨hDigDep, hSubDep⟩
                  have hCanReadDep : canReadDigest cfg M α chain? dRes = true := by
                    unfold canReadDigest; rw [hReadA]; rfl
                  have hMonoA : ∀ d art, mapLookup d a0 = some art →
                      mapLookup d (mapSet dRes artDep a0) = some art := by
                    intro d art haLook
                    have hdNe : d ≠ dRes := by
                      intro hEqD; subst hEqD; rw [hA0] at haLook; cases haLook
                    rw [mapLookup_set_ne hdNe]
                    exact haLook
                  refine ⟨MapUniqueKeys_set dRes artDep hUA,
                    MapUniqueKeys_set kDep dRes hUK, hMonoA, hMonoK,
                    fun p hp => List.mem_append_left _ hp, ?_, ?_, ?_, ?_,
                    Or.inr ⟨hB, dRes, artDep, hRes, hMatch,
                      mapLookup_set_self kDep dRes k0,
                      mapLookup_set_self dRes artDep a0, hWin⟩⟩
                  · intro d art hqMem
                    cases List.mem_append.mp hqMem with
                    | inl hOldQ => exact hMonoA d art (hQA d art hOldQ)
                    | inr hNewQ =>
                      simp only [List.mem_singleton] at hNewQ
                      injection hNewQ with hd ha; subst hd ha
                      exact mapLookup_set_self d art a0
                  · intro d art haMem
                    unfold mapSet at haMem
                    cases List.mem_cons.mp haMem with
                    | inl hHead =>
                      injection hHead with hd ha; subst hd ha
                      exact Or.inr (List.mem_append_right _ (List.Mem.head []))
                    | inr hTail =>
                      exact Or.inl (mem_mapErase_sub dRes hTail).1
                  · intro k d hkMem
                    unfold mapSet at hkMem
                    cases List.mem_cons.mp hkMem with
                    | inl hHead =>
                      injection hHead with hk hd; subst hk hd
                      exact ⟨hB, hRes, ⟨artDep, mapLookup_set_self d artDep a0⟩⟩
                    | inr hTail =>
                      obtain ⟨hNB, hR0, ⟨artD0, hLD0⟩⟩ := hKA k d (mem_mapErase_sub kDep hTail).1
                      exact ⟨hNB, hR0, ⟨artD0, hMonoA d artD0 hLD0⟩⟩
                  · intro d art haMem
                    unfold mapSet at haMem
                    cases List.mem_cons.mp haMem with
                    | inl hHead =>
                      injection hHead with hd ha; subst hd ha
                      exact ⟨hDigDep, hCanReadDep, hSubDep⟩
                    | inr hTail =>
                      exact hAA d art (mem_mapErase_sub dRes hTail).1
        have hStepDepsFold : ∀ (deps : List (SymbolKey × Option Digest))
            (q0 a0 : List (Digest × Artifact)) (k0 : List (SymbolKey × Digest))
            (q1 a1 : List (Digest × Artifact)) (k1 : List (SymbolKey × Digest)),
            MapUniqueKeys a0 →
            MapUniqueKeys k0 →
            (∀ k d, (k, d) ∈ bundle → ∃ artB, mapLookup d a0 = some artB) →
            (∀ d art, (d, art) ∈ q0 → mapLookup d a0 = some art) →
            (∀ k d, (k, d) ∈ k0 →
              mapLookup k bundle = none ∧
              (resExpSubsumed cfg M α chain? sstTgt.vis sstTgt.admins
                k (M.activeNodes.length + 1) vTgt sstTgt.scopeEpoch
                [vTgt] [(vTgt, sstTgt.scopeEpoch)]).1 = some d ∧
              ∃ artD, mapLookup d a0 = some artD) →
            (∀ d art, (d, art) ∈ a0 →
              artifactDigest art = d ∧
              canReadDigest cfg M α chain? d = true ∧
              subsetOf art.reqPrims cfg.uDep = true) →
            deps.foldl stepDep (some (q0, a0, k0)) = some (q1, a1, k1) →
            MapUniqueKeys a1 ∧
            MapUniqueKeys k1 ∧
            (∀ d art, mapLookup d a0 = some art → mapLookup d a1 = some art) ∧
            (∀ k d, mapLookup k k0 = some d → mapLookup k k1 = some d) ∧
            (∀ p ∈ q0, p ∈ q1) ∧
            (∀ d art, (d, art) ∈ q1 → mapLookup d a1 = some art) ∧
            (∀ d art, (d, art) ∈ a1 → (d, art) ∈ a0 ∨ (d, art) ∈ q1) ∧
            (∀ k d, (k, d) ∈ k1 →
              mapLookup k bundle = none ∧
              (resExpSubsumed cfg M α chain? sstTgt.vis sstTgt.admins
                k (M.activeNodes.length + 1) vTgt sstTgt.scopeEpoch
                [vTgt] [(vTgt, sstTgt.scopeEpoch)]).1 = some d ∧
              ∃ artD, mapLookup d a1 = some artD) ∧
            (∀ d art, (d, art) ∈ a1 →
              artifactDigest art = d ∧
              canReadDigest cfg M α chain? d = true ∧
              subsetOf art.reqPrims cfg.uDep = true) ∧
            (∀ kDep dOpt, (kDep, dOpt) ∈ deps →
              PromoDepRefChecked cfg M vTgt sstTgt α chain? bundle a1 k1 kDep dOpt) := by
          intro deps
          induction deps with
          | nil =>
            intro q0 a0 k0 q1 a1 k1 hUA hUK _ hQA hKA hAA hF
            simp only [List.foldl_nil] at hF
            injection hF with hT
            injection hT with hq hAK
            injection hAK with ha hk
            subst hq ha hk
            exact ⟨hUA, hUK, fun _ _ h => h, fun _ _ h => h, fun _ h => h, hQA,
              fun _ _ h => Or.inl h, hKA, hAA, fun _ _ h => by cases h⟩
          | cons hd tl ihD =>
            rcases hd with ⟨kDep, dOpt⟩
            intro q0 a0 k0 q2 a2 k2 hUA hUK hBA hQA hKA hAA hF
            rw [List.foldl_cons] at hF
            cases hMid : stepDep (some (q0, a0, k0)) (kDep, dOpt) with
            | none =>
              rw [hMid] at hF
              have hFoldNone : ∀ (ds : List (SymbolKey × Option Digest)),
                  ds.foldl stepDep none = none := by
                intro ds
                induction ds with
                | nil => rfl
                | cons d' rest ihN =>
                  cases d' with | mk _ _ => exact ihN
              rw [hFoldNone tl] at hF
              cases hF
            | some midT =>
              rcases midT with ⟨q1, a1, k1⟩
              rw [hMid] at hF
              obtain ⟨hUA1, hUK1, hMA01, hMK01, hMQ01, hQA1, hNewA1, hKA1, hAA1, hChkHead⟩ :=
                hStepDepOne q0 a0 k0 kDep dOpt q1 a1 k1 hUA hUK hBA hQA hKA hAA hMid
              have hBA1 : ∀ k d, (k, d) ∈ bundle → ∃ artB, mapLookup d a1 = some artB := by
                intro k d hbm
                obtain ⟨artB, hL0⟩ := hBA k d hbm
                exact ⟨artB, hMA01 d artB hL0⟩
              obtain ⟨hUA2, hUK2, hMA12, hMK12, hMQ12, hQA2, hNewA2, hKA2, hAA2, hChkTail⟩ :=
                ihD q1 a1 k1 q2 a2 k2 hUA1 hUK1 hBA1 hQA1 hKA1 hAA1 hF
              refine ⟨hUA2, hUK2,
                fun d a h => hMA12 d a (hMA01 d a h),
                fun k d h => hMK12 k d (hMK01 k d h),
                fun p h => hMQ12 p (hMQ01 p h),
                hQA2, ?_, hKA2, hAA2, ?_⟩
              · intro d art ha2
                cases hNewA2 d art ha2 with
                | inr hq2 => exact Or.inr hq2
                | inl ha1 =>
                  cases hNewA1 d art ha1 with
                  | inl ha0 => exact Or.inl ha0
                  | inr hq1 => exact Or.inr (hMQ12 (d, art) hq1)
              · intro kD dO hMemD
                cases List.mem_cons.mp hMemD with
                | inl hEqD =>
                  injection hEqD with hkD hdO; subst hkD hdO
                  exact PromoDepRefChecked_mono hMA12 hMK12 hChkHead
                | inr hTlD =>
                  exact hChkTail kD dO hTlD
        let BfsInv (queue aCur : List (Digest × Artifact)) (kCur : List (SymbolKey × Digest)) : Prop :=
          MapUniqueKeys aCur ∧
          MapUniqueKeys kCur ∧
          (∀ k d, (k, d) ∈ bundle → ∃ artB, mapLookup d aCur = some artB) ∧
          (∀ d art, (d, art) ∈ queue → mapLookup d aCur = some art) ∧
          (∀ k d, (k, d) ∈ kCur →
            mapLookup k bundle = none ∧
            (resExpSubsumed cfg M α chain? sstTgt.vis sstTgt.admins
              k (M.activeNodes.length + 1) vTgt sstTgt.scopeEpoch
              [vTgt] [(vTgt, sstTgt.scopeEpoch)]).1 = some d ∧
            ∃ artD, mapLookup d aCur = some artD) ∧
          (∀ d art, (d, art) ∈ aCur →
            artifactDigest art = d ∧
            canReadDigest cfg M α chain? d = true ∧
            subsetOf art.reqPrims cfg.uDep = true ∧
            ((d, art) ∈ queue ∨
              ∀ kDep dOpt, (kDep, dOpt) ∈ art.depRefs →
                PromoDepRefChecked cfg M vTgt sstTgt α chain? bundle aCur kCur kDep dOpt))
        have hBfsInit : BfsInv initArts initArts [] := by
          refine ⟨hUniqInit, MapUniqueKeys_nil, ?_, hUniqInit, ?_, ?_⟩
          · intro k d hbm
            exact (hBundInit k d hbm).2.2
          · intro _ _ h; cases h
          · intro d art hm
            obtain ⟨c1, c2, c3⟩ := hArtsInit d art hm
            exact ⟨c1, c2, c3, Or.inl hm⟩
        have hBfsRun : ∀ (fuel : Nat) (queue aCur : List (Digest × Artifact))
            (kCur : List (SymbolKey × Digest)),
            BfsInv queue aCur kCur →
            transClosure.bfs cfg M vTgt α chain? bundle sstTgt (M.activeNodes.length + 1)
              fuel queue aCur kCur = some (aClos, kExt) →
            BfsInv [] aClos kExt := by
          intro fuel
          induction fuel with
          | zero =>
            intro queue aCur kCur hInv hBfs
            unfold transClosure.bfs at hBfs
            cases queue with
            | nil =>
              dsimp only at hBfs
              injection hBfs with hPair
              injection hPair with ha hk
              subst ha hk
              exact hInv
            | cons _ _ => simp at hBfs
          | succ fuel' ihF =>
            intro queue aCur kCur hInv hBfs
            unfold transClosure.bfs at hBfs
            cases queue with
            | nil =>
              dsimp only at hBfs
              injection hBfs with hPair
              injection hPair with ha hk
              subst ha hk
              exact hInv
            | cons hdQ restQ =>
              rcases hdQ with ⟨dCur, artCur⟩
              dsimp only at hBfs
              change (match artCur.depRefs.foldl stepDep (some (restQ, aCur, kCur)) with
                | none => none
                | some (qNext, aNext, kNext) =>
                  transClosure.bfs cfg M vTgt α chain? bundle sstTgt (M.activeNodes.length + 1)
                    fuel' qNext aNext kNext) = some (aClos, kExt) at hBfs
              cases hSD : artCur.depRefs.foldl stepDep (some (restQ, aCur, kCur)) with
              | none => rw [hSD] at hBfs; simp at hBfs
              | some nextT =>
                rcases nextT with ⟨qNext, aNext, kNext⟩
                rw [hSD] at hBfs
                dsimp only at hBfs
                rcases hInv with ⟨hUA, hUK, hBA, hQA, hKA, hAA⟩
                have hQRest : ∀ d art, (d, art) ∈ restQ → mapLookup d aCur = some art :=
                  fun d art hm => hQA d art (List.Mem.tail _ hm)
                have hABase : ∀ d art, (d, art) ∈ aCur →
                    artifactDigest art = d ∧
                    canReadDigest cfg M α chain? d = true ∧
                    subsetOf art.reqPrims cfg.uDep = true := by
                  intro d art hm
                  obtain ⟨c1, c2, c3, _⟩ := hAA d art hm
                  exact ⟨c1, c2, c3⟩
                obtain ⟨hUAN, hUKN, hMA, hMK, hMQ, hQAN, hNewA, hKAN, hAAN, hCurChecked⟩ :=
                  hStepDepsFold artCur.depRefs restQ aCur kCur qNext aNext kNext
                    hUA hUK hBA hQRest hKA hABase hSD
                apply ihF qNext aNext kNext _ hBfs
                refine ⟨hUAN, hUKN, ?_, hQAN, hKAN, ?_⟩
                · intro k d hbm
                  obtain ⟨artB, hL⟩ := hBA k d hbm
                  exact ⟨artB, hMA d artB hL⟩
                · intro d art haNext
                  obtain ⟨c1, c2, c3⟩ := hAAN d art haNext
                  refine ⟨c1, c2, c3, ?_⟩
                  cases hNewA d art haNext with
                  | inr hInQNext => exact Or.inl hInQNext
                  | inl hInACur =>
                    obtain ⟨_, _, _, hQOrDone⟩ := hAA d art hInACur
                    cases hQOrDone with
                    | inr hDone =>
                      exact Or.inr (fun kD dO hm => PromoDepRefChecked_mono hMA hMK (hDone kD dO hm))
                    | inl hInQ =>
                      cases List.mem_cons.mp hInQ with
                      | inl hEqCur =>
                        injection hEqCur with hdEq haEq
                        subst hdEq haEq
                        exact Or.inr hCurChecked
                      | inr hInRestQ =>
                        exact Or.inl (hMQ (d, art) hInRestQ)
        obtain ⟨hUniqClos, hUniqExt, hBundClos, _, hExtClos, hAllClos⟩ :=
          hBfsRun (totalStoredArtifactsCount M + bundle.length + 1) initArts initArts [] hBfsInit hTC
        refine ⟨nstTgt, sstTgt, hBundNe, rfl, hST, hUniqClos, hUniqExt, ?_, ?_, ?_⟩
        · intro k d hbm
          obtain ⟨hR, hPay, _⟩ := hBundInit k d hbm
          obtain ⟨artB, hLB⟩ := hBundClos k d hbm
          exact ⟨hR, hPay, ⟨artB, mapLookup_some_mem hLB, hLB⟩⟩
        · intro k d hkm
          obtain ⟨hNB, hRes, ⟨artD, hLD⟩⟩ := hExtClos k d hkm
          exact ⟨hNB, hRes, ⟨artD, mapLookup_some_mem hLD, hLD⟩⟩
        · intro d art ham
          obtain ⟨c1, c2, c3, hNilOrDone⟩ := hAllClos d art ham
          cases hNilOrDone with
          | inl hInNil => cases hInNil
          | inr hDone => exact ⟨c1, c2, c3, hDone⟩

/-! ### Post-Promotion Target Re-Anchoring & Immunity to `OwnerOnly` Narrowing -/

theorem findSome_isSome_of_mem {α β : Type} (f : α → Option β) (xs : List α) {x : α}
    (hMem : x ∈ xs) (hSome : (f x).isSome = true) :
    (xs.findSome? f).isSome = true := by
  induction xs with
  | nil => cases hMem
  | cons y ys ih =>
    rw [List.findSome?_cons]
    cases hFy : f y with
    | some _ => rfl
    | none =>
      cases List.mem_cons.mp hMem with
      | inl hEq =>
        subst hEq
        rw [hFy] at hSome
        cases hSome
      | inr hTail =>
        exact ih hTail

theorem postPromo_canReadDigest_all_aClos
    {cfg : Config} {s'' : State} {vTgt : NodeId} {nstTgt : NodeLocalState}
    {sstTgt'' : ScopeLocalState} {aClos : List (Digest × Artifact)} {ePromo : Nat}
    {callerR : ActorId} {chainR? : Option (List DelegationId)} {eMin : Nat}
    (hCfg : s''.cfg = cfg)
    (hP : MatPlacementWF cfg s''.mat)
    (hNT : s''.mat.nodeState vTgt = some nstTgt)
    (hST : s''.mat.scopeState nstTgt.expScope = some sstTgt'')
    (hArts : ∀ d art, (d, art) ∈ aClos → mapLookup d sstTgt''.scopeArtifacts = some (art, ePromo))
    (hReadTgt : checkScopeRead cfg s''.mat callerR chainR? nstTgt.expScope = some eMin)
    (hWm : eMin ≤ ePromo) :
    ∀ d art, (d, art) ∈ aClos → canReadDigest cfg s''.mat callerR chainR? d = true := by
  have _ := hCfg
  obtain ⟨_, hExpAct, _, _⟩ := nodeState_expScope_props hP hNT hST
  intro d art hMem
  have hLookD := hArts d art hMem
  unfold canReadDigest lookupReadableArtifact
  apply findSome_isSome_of_mem _ s''.mat.activeScopes hExpAct
  simp only [hReadTgt, hST, hLookD]
  have hGe : decide (ePromo ≥ eMin) = true := decide_eq_true_eq.mpr (by omega)
  simp [hGe]

theorem callerRootPrincipal_of_checkScopeRead
    {cfg : Config} {M : MatState} {callerR : ActorId}
    {chainR? : Option (List DelegationId)} {σ : ScopeId} {eMin : Nat}
    (hRead : checkScopeRead cfg M callerR chainR? σ = some eMin) :
    ∃ pRoot, callerRootPrincipal cfg M callerR chainR? σ = some pRoot := by
  unfold checkScopeRead at hRead
  unfold callerRootPrincipal
  cases callerR with
  | root p =>
    cases chainR? with
    | none => exact ⟨p, rfl⟩
    | some _ => simp at hRead
  | agent a =>
    cases chainR? with
    | none => simp at hRead
    | some C =>
      dsimp only at hRead ⊢
      cases hEC : evalChain cfg M (.agent a) C σ with
      | none => rw [hEC] at hRead; simp at hRead
      | some triple =>
        rcases triple with ⟨p0, _, _⟩
        exact ⟨p0, rfl⟩

/-- Predicate characterizing when `snap.deps` at target node `vTgt` does not shadow `k`
    (and emits no cycle diagnostic) for reader `(callerR, chainR?)` at watermark `eMin`. -/
def DepsDoNotShadowKey (cfg : Config) (M : MatState) (callerR : ActorId)
    (chainR? : Option (List DelegationId)) (vTgt : NodeId) (sstTgt : ScopeLocalState)
    (eMin : Nat) (snap : ExpSnapshot) (k : SymbolKey) : Prop :=
  let (edgeFound?, diagsOut, _) :=
    snap.deps.foldl (fun (found?, diagsAcc, visAcc) (vUp, mode) =>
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
          if vUp ∈ [vTgt] then
            (none, diagsAcc ++ [CycleDiag.backEdge vTgt vUp], visAcc)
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
                  if (vUp, tUp) ∈ visAcc then
                    (none, diagsAcc, visAcc)
                  else
                    let (resUp, dUp, visNext) :=
                      resExpKey cfg M callerR chainR? k M.activeNodes.length vUp tUp
                        (vUp :: [vTgt]) ((vUp, tUp) :: visAcc)
                    (resUp, diagsAcc ++ dUp, visNext)
        | .pinSnap t0 =>
          if vUp ∈ [vTgt] then
            (none, diagsAcc ++ [CycleDiag.backEdge vTgt vUp], visAcc)
          else
            match M.nodeState vUp with
            | none => (none, diagsAcc, visAcc)
            | some nstUp =>
              match M.scopeState nstUp.expScope with
              | none => (none, diagsAcc, visAcc)
              | some sstUp =>
                if decide (t0 ≤ sstUp.scopeEpoch) then
                  if (vUp, t0) ∈ visAcc then
                    (none, diagsAcc, visAcc)
                  else
                    let (resUp, dUp, visNext) :=
                      resExpKey cfg M callerR chainR? k M.activeNodes.length vUp t0
                        (vUp :: [vTgt]) ((vUp, t0) :: visAcc)
                    (resUp, diagsAcc ++ dUp, visNext)
                else
                  (none, diagsAcc, visAcc))
      ((none : Option Digest), ([] : List CycleDiag), [(vTgt, sstTgt.scopeEpoch)])
  edgeFound? = none ∧ diagsOut = []

theorem resExpKey_unreadable_none (cfg : Config) (M : MatState) (callerR : ActorId)
    (chainR? : Option (List DelegationId)) (k : SymbolKey) (fuel : Nat)
    (vUp : NodeId) (tUp : Nat) (ancestors : List NodeId) (visited : List (NodeId × Nat))
    (nstUp : NodeLocalState)
    (hNU : M.nodeState vUp = some nstUp)
    (hUnreadable : checkScopeRead cfg M callerR chainR? nstUp.expScope = none) :
    (resExpKey cfg M callerR chainR? k fuel vUp tUp ancestors visited).1 = none ∧
    (resExpKey cfg M callerR chainR? k fuel vUp tUp ancestors visited).2.1 = [] := by
  cases fuel with
  | zero => simp [resExpKey]
  | succ fuel' =>
    unfold resExpKey
    simp only [hNU]
    cases hSU : M.scopeState nstUp.expScope with
    | none => simp
    | some sstUp =>
      dsimp only
      split
      · simp
      · simp [hUnreadable]

/-- Whenever every upstream dependency `(vUp, mode) ∈ snap.deps` is narrowed to `OwnerOnly`
    (or otherwise unreadable by `(callerR, chainR?)`, with `vUp ≠ vTgt` and no matching local
    `PinKeyDigest k _`), `DepsDoNotShadowKey` holds unconditionally. -/
theorem DepsDoNotShadowKey_of_upstream_unreadable
    {cfg : Config} {M : MatState} {callerR : ActorId}
    {chainR? : Option (List DelegationId)} {vTgt : NodeId} {sstTgt : ScopeLocalState}
    {eMin : Nat} {snap : ExpSnapshot} {k : SymbolKey}
    (hDeps : ∀ vUp mode, (vUp, mode) ∈ snap.deps →
      vUp ≠ vTgt ∧
      (∀ d0, mode ≠ .pinKeyDigest k d0) ∧
      (∀ nstUp, M.nodeState vUp = some nstUp →
        checkScopeRead cfg M callerR chainR? nstUp.expScope = none)) :
    DepsDoNotShadowKey cfg M callerR chainR? vTgt sstTgt eMin snap k := by
  unfold DepsDoNotShadowKey
  let stepFn := fun (acc : Option Digest × List CycleDiag × List (NodeId × Nat))
      (edge : NodeId × DepEdgeMode) =>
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
        if vUp ∈ [vTgt] then
          (none, diagsAcc ++ [CycleDiag.backEdge vTgt vUp], visAcc)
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
                if (vUp, tUp) ∈ visAcc then
                  (none, diagsAcc, visAcc)
                else
                  let (resUp, dUp, visNext) :=
                    resExpKey cfg M callerR chainR? k M.activeNodes.length vUp tUp
                      (vUp :: [vTgt]) ((vUp, tUp) :: visAcc)
                  (resUp, diagsAcc ++ dUp, visNext)
      | .pinSnap t0 =>
        if vUp ∈ [vTgt] then
          (none, diagsAcc ++ [CycleDiag.backEdge vTgt vUp], visAcc)
        else
          match M.nodeState vUp with
          | none => (none, diagsAcc, visAcc)
          | some nstUp =>
            match M.scopeState nstUp.expScope with
            | none => (none, diagsAcc, visAcc)
            | some sstUp =>
              if decide (t0 ≤ sstUp.scopeEpoch) then
                if (vUp, t0) ∈ visAcc then
                  (none, diagsAcc, visAcc)
                else
                  let (resUp, dUp, visNext) :=
                    resExpKey cfg M callerR chainR? k M.activeNodes.length vUp t0
                      (vUp :: [vTgt]) ((vUp, t0) :: visAcc)
                  (resUp, diagsAcc ++ dUp, visNext)
              else
                (none, diagsAcc, visAcc)
  suffices ∀ (edges : List (NodeId × DepEdgeMode)) (vis0 : List (NodeId × Nat)),
      (∀ vUp mode, (vUp, mode) ∈ edges →
        vUp ≠ vTgt ∧
        (∀ d0, mode ≠ .pinKeyDigest k d0) ∧
        (∀ nstUp, M.nodeState vUp = some nstUp →
          checkScopeRead cfg M callerR chainR? nstUp.expScope = none)) →
      (edges.foldl stepFn (none, [], vis0)).1 = none ∧
      (edges.foldl stepFn (none, [], vis0)).2.1 = [] by
    exact this snap.deps [(vTgt, sstTgt.scopeEpoch)] hDeps
  intro edges
  induction edges with
  | nil => intro _; simp
  | cons hd tl ih =>
    rcases hd with ⟨vUp, mode⟩
    intro vis0 hAll
    obtain ⟨hNeV, hNoPin, hUnr⟩ := hAll vUp mode (List.Mem.head tl)
    have hAllTl : ∀ vU m, (vU, m) ∈ tl → _ :=
      fun vU m hm => hAll vU m (List.Mem.tail _ hm)
    have hNotInSing : vUp ∉ [vTgt] := by simp [hNeV]
    rw [List.foldl_cons]
    dsimp only [stepFn]
    cases mode with
    | pinKeyDigest k0 d0 =>
      have hkNe : (k == k0) = false :=
        beq_eq_false_iff_ne.mpr (fun hEq => by subst hEq; exact hNoPin d0 rfl)
      simp only [hkNe, Bool.false_eq_true, ↓reduceIte]
      exact ih vis0 hAllTl
    | track ch =>
      simp only [hNotInSing, ↓reduceIte]
      cases hNU : M.nodeState vUp with
      | none => exact ih vis0 hAllTl
      | some nstUp =>
        dsimp only
        cases hSU : M.scopeState nstUp.expScope with
        | none => exact ih vis0 hAllTl
        | some sstUp =>
          dsimp only
          cases hCh : mapLookup ch sstUp.chanCursor with
          | none => exact ih vis0 hAllTl
          | some tUp =>
            dsimp only
            by_cases hVis : (vUp, tUp) ∈ vis0
            · simp only [hVis, ↓reduceIte]; exact ih vis0 hAllTl
            · simp only [hVis, ↓reduceIte]
              obtain ⟨hR1, hR2⟩ :=
                resExpKey_unreadable_none cfg M callerR chainR? k M.activeNodes.length
                  vUp tUp (vUp :: [vTgt]) ((vUp, tUp) :: vis0) nstUp hNU (hUnr nstUp hNU)
              cases hCall : resExpKey cfg M callerR chainR? k M.activeNodes.length
                  vUp tUp (vUp :: [vTgt]) ((vUp, tUp) :: vis0) with
              | mk rU restU =>
                rcases restU with ⟨dU, vNext⟩
                rw [hCall] at hR1 hR2
                dsimp only at hR1 hR2
                subst hR1 hR2
                dsimp only [List.nil_append]
                exact ih vNext hAllTl
    | pinSnap t0 =>
      simp only [hNotInSing, ↓reduceIte]
      cases hNU : M.nodeState vUp with
      | none => exact ih vis0 hAllTl
      | some nstUp =>
        dsimp only
        cases hSU : M.scopeState nstUp.expScope with
        | none => exact ih vis0 hAllTl
        | some sstUp =>
          dsimp only
          by_cases hT0 : decide (t0 ≤ sstUp.scopeEpoch) = true
          · simp only [hT0, ↓reduceIte]
            by_cases hVis : (vUp, t0) ∈ vis0
            · simp only [hVis, ↓reduceIte]; exact ih vis0 hAllTl
            · simp only [hVis, ↓reduceIte]
              obtain ⟨hR1, hR2⟩ :=
                resExpKey_unreadable_none cfg M callerR chainR? k M.activeNodes.length
                  vUp t0 (vUp :: [vTgt]) ((vUp, t0) :: vis0) nstUp hNU (hUnr nstUp hNU)
              cases hCall : resExpKey cfg M callerR chainR? k M.activeNodes.length
                  vUp t0 (vUp :: [vTgt]) ((vUp, t0) :: vis0) with
              | mk rU restU =>
                rcases restU with ⟨dU, vNext⟩
                rw [hCall] at hR1 hR2
                dsimp only at hR1 hR2
                subst hR1 hR2
                dsimp only [List.nil_append]
                exact ih vNext hAllTl
          · have hT0F := Bool.eq_false_iff.mpr hT0
            simp only [hT0F, Bool.false_eq_true, ↓reduceIte]
            exact ih vis0 hAllTl

theorem postPromo_resolve_bundle
    {cfg : Config} {s'' : State} {vTgt : NodeId} {nstTgt : NodeLocalState}
    {sstTgt'' : ScopeLocalState} {ePromo : Nat}
    {callerR : ActorId} {chainR? : Option (List DelegationId)} {eMin : Nat}
    {k : SymbolKey} {d : Digest}
    (hP : MatPlacementWF cfg s''.mat)
    (hNT : s''.mat.nodeState vTgt = some nstTgt)
    (hST : s''.mat.scopeState nstTgt.expScope = some sstTgt'')
    (hSnap : mapLookup sstTgt''.scopeEpoch sstTgt''.expSnaps = some (mkExpSnapshot sstTgt''))
    (hOv : mapLookup k sstTgt''.ov = some (.localValue d, ePromo))
    (hReadTgt : checkScopeRead cfg s''.mat callerR chainR? nstTgt.expScope = some eMin)
    (hWm : eMin ≤ ePromo) :
    vTgt ∈ s''.mat.activeNodes ∧
    resolve cfg s''.mat callerR chainR? nstTgt.expScope k = (some d, []) := by
  obtain ⟨hvAct, _, hOwner, hRole⟩ := nodeState_expScope_props hP hNT hST
  obtain ⟨pRoot, hPRoot⟩ := callerRootPrincipal_of_checkScopeRead hReadTgt
  refine ⟨hvAct, ?_⟩
  unfold resolve
  simp only [hReadTgt, hST, hRole, hOwner]
  unfold resExpKey
  have hNotGt : decide (sstTgt''.scopeEpoch > sstTgt''.scopeEpoch) = false :=
    decide_eq_false_iff_not.mpr (by omega)
  have hGe : decide (ePromo ≥ eMin) = true := decide_eq_true_eq.mpr (by omega)
  simp only [hNT, hST, hNotGt, Bool.false_eq_true, ↓reduceIte, hReadTgt, hPRoot, hSnap]
  dsimp only [mkExpSnapshot]
  simp [hOv, hGe]

theorem postPromo_resolve_anchored_kExt
    {cfg : Config} {s'' : State} {vTgt : NodeId} {nstTgt : NodeLocalState}
    {sstTgt'' : ScopeLocalState} {ePromo : Nat}
    {callerR : ActorId} {chainR? : Option (List DelegationId)} {eMin : Nat}
    {k : SymbolKey} {d : Digest}
    (hP : MatPlacementWF cfg s''.mat)
    (hNT : s''.mat.nodeState vTgt = some nstTgt)
    (hST : s''.mat.scopeState nstTgt.expScope = some sstTgt'')
    (hSnap : mapLookup sstTgt''.scopeEpoch sstTgt''.expSnaps = some (mkExpSnapshot sstTgt''))
    (hOvNoneOrInh : mapLookup k sstTgt''.ov = none ∨ ∃ ew, mapLookup k sstTgt''.ov = some (.inherit, ew))
    (hNoShadow : DepsDoNotShadowKey cfg s''.mat callerR chainR? vTgt sstTgt'' eMin (mkExpSnapshot sstTgt'') k)
    (hAnc : mapLookup k sstTgt''.anchoredClosure = some (d, ePromo))
    (hReadTgt : checkScopeRead cfg s''.mat callerR chainR? nstTgt.expScope = some eMin)
    (hWm : eMin ≤ ePromo) :
    resolve cfg s''.mat callerR chainR? nstTgt.expScope k = (some d, []) := by
  obtain ⟨_, _, hOwner, hRole⟩ := nodeState_expScope_props hP hNT hST
  obtain ⟨pRoot, hPRoot⟩ := callerRootPrincipal_of_checkScopeRead hReadTgt
  unfold resolve
  rw [hReadTgt, hST]
  dsimp only
  rw [hRole]
  dsimp only
  rw [hOwner]
  unfold resExpKey
  have hNotGt : decide (sstTgt''.scopeEpoch > sstTgt''.scopeEpoch) = false :=
    decide_eq_false_iff_not.mpr (by omega)
  have hGe : decide (ePromo ≥ eMin) = true := decide_eq_true_eq.mpr (by omega)
  rw [hNT]; dsimp only
  rw [hST]; dsimp only
  rw [hNotGt, ite_false_eq_true]
  rw [hReadTgt, hPRoot, hSnap]; dsimp only
  split
  · rename_i res? hLocSome
    dsimp only [mkExpSnapshot] at hLocSome
    rcases hOvNoneOrInh with hN | ⟨ew, hI⟩
    · rw [hN] at hLocSome; cases hLocSome
    · rw [hI] at hLocSome; cases hLocSome
  · unfold DepsDoNotShadowKey at hNoShadow
    rcases hNoShadow with ⟨hEdgeNone, hDiagsNil⟩
    revert hEdgeNone hDiagsNil
    generalize (mkExpSnapshot sstTgt'').deps.foldl _ (none, [], [(vTgt, sstTgt''.scopeEpoch)]) = foldRes
    cases foldRes with
    | mk ef restF =>
      rcases restF with ⟨dO, vO⟩
      dsimp only
      intro hE hD
      subst hE hD
      dsimp only [mkExpSnapshot]
      simp [hAnc, hGe]

/-- `evCommitPromo` directly stamps `scopeArtifacts`, `ov`, `anchoredClosure`, and `expSnaps`
    at `ePromo = sst.scopeEpoch + 1` on `sst1` for all `(d, art) ∈ aClos`, `(k, d) ∈ bundle`,
    and `(k, d) ∈ kExt`. -/
theorem commitPromo_establishes_reanchored_bindings
    {cfg : Config} {M : MatState} {vTgt : NodeId}
    {α : ActorId} {chain? : Option (List DelegationId)}
    {bundle : List (SymbolKey × Digest)} {payloads : List (SymbolKey × Artifact)}
    {aClos : List (Digest × Artifact)} {kExt : List (SymbolKey × Digest)}
    (sst : ScopeLocalState) (propId : PropId)
    (hTC : transClosure cfg M vTgt α chain? bundle payloads = some (aClos, kExt)) :
    let ePromo := sst.scopeEpoch + 1
    let props' :=
      match mapLookup propId sst.proposals with
      | some prop => mapSet propId { prop with committed := true } sst.proposals
      | none => sst.proposals
    let arts' := aClos.foldr (fun (d, art) acc => mapSet d (art, ePromo) acc) sst.scopeArtifacts
    let ov' := bundle.foldr (fun (k, d) acc => mapSet k (.localValue d, ePromo) acc) sst.ov
    let anc' := kExt.foldr (fun (k, d) acc => mapSet k (d, ePromo) acc) sst.anchoredClosure
    let sst' := bumpScopeEpoch
      { sst with proposals := props', scopeArtifacts := arts', ov := ov', anchoredClosure := anc' }
    ScopeExpSnapOK sst' ∧
    (∀ d art, (d, art) ∈ aClos → mapLookup d sst'.scopeArtifacts = some (art, ePromo)) ∧
    (∀ k d, (k, d) ∈ bundle → mapLookup k sst'.ov = some (.localValue d, ePromo)) ∧
    (∀ k d, (k, d) ∈ kExt → mapLookup k sst'.anchoredClosure = some (d, ePromo)) := by
  obtain ⟨_, _, _, _, _, hUniqClos, hUniqExt, hBundAll, _, _⟩ := transClosure_inv hTC
  have hFuncBund : FunctionalPairs bundle := by
    intro k d1 d2 h1 h2
    obtain ⟨_, ⟨art1, hP1, hD1, _⟩, _⟩ := hBundAll k d1 h1
    obtain ⟨_, ⟨art2, hP2, hD2, _⟩, _⟩ := hBundAll k d2 h2
    rw [hP1] at hP2
    injection hP2 with hArtEq
    subst hArtEq
    exact hD1.symm.trans hD2
  intro ePromo props' arts' ov' anc' sst'
  have hBumpFields :
      sst'.scopeArtifacts = arts' ∧ sst'.ov = ov' ∧ sst'.anchoredClosure = anc' := by
    dsimp only [sst']
    by_cases hR : sst.role == .exp <;> simp [bumpScopeEpoch, hR]
  refine ⟨bumpScopeEpoch_expSnapOK _, ?_, ?_, ?_⟩
  · intro d art hMem
    rw [hBumpFields.1]
    exact mapLookup_foldr_mapSet_of_functional (fun a => (a, ePromo)) sst.scopeArtifacts
      (FunctionalPairs_of_unique hUniqClos) hMem
  · intro k d hMem
    rw [hBumpFields.2.1]
    exact mapLookup_foldr_mapSet_of_functional (fun d0 => (OverlayCell.localValue d0, ePromo)) sst.ov
      hFuncBund hMem
  · intro k d hMem
    rw [hBumpFields.2.2]
    exact mapLookup_foldr_mapSet_of_functional (fun d0 => (d0, ePromo)) sst.anchoredClosure
      (FunctionalPairs_of_unique hUniqExt) hMem

/-- `Safe_PromotionDependencyClosure` (`M34`):
    (1) At `transClosure` acceptance: every `(d, art) ∈ aClos` has `artifactDigest art = d`,
        `subsetOf art.reqPrims cfg.uDep = true`, and every `(kDep, dOpt) ∈ art.depRefs` passed
        either target-bundle inclusion or `VisSubsumes`-gated upstream export resolution
        (`PromoDepRefChecked`, guaranteeing zero dangling non-subsuming `OwnerOnly` dependency);
    (2) Post-promotion target re-anchoring & immunity to upstream/contributor `OwnerOnly` narrowing:
        in ANY state `s''` (`s''.cfg = cfg`, `MatPlacementWF cfg s''.mat`) where `nstTgt.expScope`
        holds the promoted `aClos` / `bundle` / `kExt` bindings at `ePromo`, EVERY reader
        `(callerR, chainR?)` with `checkScopeRead cfg s''.mat callerR chainR? nstTgt.expScope = some eMin`
        (`eMin ≤ ePromo`) satisfies:
        - `canReadDigest cfg s''.mat callerR chainR? d = true` for ALL `(d, art) ∈ aClos`
          **regardless of the visibility (`OwnerOnly` or otherwise) of every other scope
          `σSrc ≠ nstTgt.expScope` in `s''.mat`**;
        - `resolve cfg s''.mat callerR chainR? nstTgt.expScope k = (some d, [])` for every
          `(k, d) ∈ bundle`, and for every `(k, d) ∈ kExt` anchored at `ePromo` whenever
          `sstTgt''.ov` is `none`/`.inherit` on `k` and `sstTgt''.deps` does not shadow `k`
          (including whenever contributor upstream scopes are narrowed to `OwnerOnly`!). -/
theorem Reachable_of_Steps {cfg : Config} {s' s'' : State} {τ : List Label}
    (hReach : Reachable cfg s') (hPost : Steps s' τ s'') :
    Reachable cfg s'' := by
  obtain ⟨hValid, tr0, h0⟩ := hReach
  exact ⟨hValid, tr0 ++ τ, Steps_append h0 hPost⟩

/- @tracks M34 -> [C2, P2, P11, P20, P21, P26, P28] -/
theorem Safe_PromotionDependencyClosure (cfg : Config) :
    -- (1) Transitive dependency & VisSubsumes closure at transClosure acceptance
    (∀ M vTgt caller chain? bundle payloads aClos kExt,
       transClosure cfg M vTgt caller chain? bundle payloads = some (aClos, kExt) →
       ∃ nstTgt sstTgt,
         M.nodeState vTgt = some nstTgt ∧
         M.scopeState nstTgt.expScope = some sstTgt ∧
         (∀ k d, (k, d) ∈ bundle → ∃ artB, (d, artB) ∈ aClos) ∧
         (∀ k d, (k, d) ∈ kExt → ∃ artD, (d, artD) ∈ aClos) ∧
         (∀ d art, (d, art) ∈ aClos →
            artifactDigest art = d ∧
            subsetOf art.reqPrims cfg.uDep = true ∧
            ∀ kDep dOpt, (kDep, dOpt) ∈ art.depRefs →
              PromoDepRefChecked cfg M vTgt sstTgt caller chain? bundle aClos kExt kDep dOpt)) ∧
    -- (2) Post-promotion target re-anchoring & immunity to contributor OwnerOnly narrowing across Steps s' τ s''
    (∀ (s' s'' : State) (τ : List Label)
       (vTgt : NodeId) (nstTgt : NodeLocalState) (sstTgt'' : ScopeLocalState)
       (bundle : List (SymbolKey × Digest)) (aClos : List (Digest × Artifact))
       (kExt : List (SymbolKey × Digest)) (ePromo : Nat)
       (callerR : ActorId) (chainR? : Option (List DelegationId)) (eMin : Nat),
       Reachable cfg s' →
       Steps s' τ s'' →
       s''.mat.nodeState vTgt = some nstTgt →
       s''.mat.scopeState nstTgt.expScope = some sstTgt'' →
       (∀ d art, (d, art) ∈ aClos → mapLookup d sstTgt''.scopeArtifacts = some (art, ePromo)) →
       (∀ k d, (k, d) ∈ bundle → mapLookup k sstTgt''.ov = some (.localValue d, ePromo)) →
       checkScopeRead cfg s''.mat callerR chainR? nstTgt.expScope = some eMin →
       eMin ≤ ePromo →
       -- (2.a) Universal digest readability on aClos regardless of OwnerOnly on all σSrc ≠ nstTgt.expScope
       (∀ d art, (d, art) ∈ aClos → canReadDigest cfg s''.mat callerR chainR? d = true) ∧
       -- (2.b) Direct bundle & re-anchored kExt resolution at nstTgt.expScope (including AclGrant readers!)
       (vTgt ∈ s''.mat.activeNodes ∧
        (∀ k d, (k, d) ∈ bundle →
          resolve cfg s''.mat callerR chainR? nstTgt.expScope k = (some d, [])) ∧
        (∀ k d, (k, d) ∈ kExt →
          mapLookup k sstTgt''.anchoredClosure = some (d, ePromo) →
          (mapLookup k sstTgt''.ov = none ∨ ∃ ew, mapLookup k sstTgt''.ov = some (.inherit, ew)) →
          DepsDoNotShadowKey cfg s''.mat callerR chainR? vTgt sstTgt'' eMin (mkExpSnapshot sstTgt'') k →
          resolve cfg s''.mat callerR chainR? nstTgt.expScope k = (some d, [])))) := by
  refine ⟨?_, ?_⟩
  · intro M vTgt caller chain? bundle payloads aClos kExt hTC
    obtain ⟨nstTgt, sstTgt, _, hNT, hST, _, _, hBund, hExt, hClos⟩ := transClosure_inv hTC
    refine ⟨nstTgt, sstTgt, hNT, hST, ?_, ?_, ?_⟩
    · intro k d hbm
      obtain ⟨_, _, ⟨artB, hIn, _⟩⟩ := hBund k d hbm
      exact ⟨artB, hIn⟩
    · intro k d hkm
      obtain ⟨_, _, ⟨artD, hIn, _⟩⟩ := hExt k d hkm
      exact ⟨artD, hIn⟩
    · intro d art ham
      obtain ⟨hDig, _, hSub, hDeps⟩ := hClos d art ham
      exact ⟨hDig, hSub, hDeps⟩
  · intro s' s'' τ vTgt nstTgt sstTgt'' bundle aClos kExt ePromo callerR chainR? eMin
      hReach' hPost hNT hST hArts hOvBund hReadTgt hWm
    have hReach'' : Reachable cfg s'' := Reachable_of_Steps hReach' hPost
    obtain ⟨hCfg, hPraw, _⟩ := reachable_placement_and_WF hReach''
    have hP : MatPlacementWF cfg s''.mat := hCfg ▸ hPraw
    have hExpWF : ExpSnapsWF s''.mat := reachable_expSnapsWF hReach''
    refine ⟨postPromo_canReadDigest_all_aClos hCfg hP hNT hST hArts hReadTgt hWm, ?_⟩
    obtain ⟨hvAct, _, _, hRoleExp⟩ := nodeState_expScope_props hP hNT hST
    have hSnap : mapLookup sstTgt''.scopeEpoch sstTgt''.expSnaps = some (mkExpSnapshot sstTgt'') :=
      scopeState_expSnap_of_WF hP hExpWF hST hRoleExp
    refine ⟨hvAct, ?_, ?_⟩
    · intro k d hbm
      exact (postPromo_resolve_bundle hP hNT hST hSnap (hOvBund k d hbm) hReadTgt hWm).2
    · intro k d _ hAnc hOvNI hNoShad
      exact postPromo_resolve_anchored_kExt hP hNT hST hSnap hOvNI hNoShad hAnc hReadTgt hWm

/-- `Reach_ValidPromotion` (`M34`):
    Genuine multi-step `Steps` reachability witness deduced from `Falsify.H6_verified`
    via `runTrace_to_Steps`, establishing `0`- and `1`-quorum promotions, refusal of private
    digest theft (`H6A`), refusal of mid-review TOCTOU payload swaps (`H6B`), refusal of
    dangling private dependencies (`H6C`), and unbroken target resolution & `canReadDigest`
    after upstream contributor `sExpU3` narrows to `OwnerOnly` (`H6D`). -/
/- @tracks M34 -> [C2, P2, P11, P20, P21, P26, P28] -/
theorem Reach_ValidPromotion :
    let artSec : Artifact :=
      { kind := .operator, author := Falsify.pU2, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 9090 }
    let dSec := artifactDigest artSec
    let artClean : Artifact :=
      { kind := .operator, author := Falsify.pU3, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 100 }
    let dClean := artifactDigest artClean
    let artBackdoor : Artifact :=
      { kind := .operator, author := Falsify.pU3, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 999 }
    let artHelper : Artifact :=
      { kind := .operator, author := Falsify.pU3, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 200 }
    let dHelper := artifactDigest artHelper
    let artToolB : Artifact :=
      { kind := .operator, author := Falsify.pU3, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [(⟨20⟩, some dHelper)], payload := .valNat 201 }
    let dToolB := artifactDigest artToolB
    ∃ (traceFull : List Label) (s1 s2 s3 s4 : State),
      Falsify.baseConfig.valid = true ∧
      Steps (initState Falsify.baseConfig) traceFull s4 ∧
      WF s4 ∧
      ExpSnapsWF s4.mat ∧
      -- H6A: Private digest theft via overlay or promotion proposal is refused
      step s1 (Falsify.mkBootLbl s1 Falsify.pU3 Falsify.skU3Boot
        (.opSetOverlay ⟨302⟩ ⟨1⟩ (.localValue dSec))) = none ∧
      step s1 (Falsify.mkBootLbl s1 Falsify.pU3 Falsify.skU3Boot
        (.opProposePromotion ⟨40⟩ ⟨1⟩ [(⟨1⟩, dSec)])) = none ∧
      -- H6B: TOCTOU swap (artBackdoor supplied against dClean-approved proposal) is refused
      step s2 (Falsify.mkBootLbl s2 Falsify.pSG Falsify.skSGBoot
        (.opCommitPromotion ⟨40⟩ ⟨2⟩ [(⟨10⟩, artBackdoor)])) = none ∧
      -- H6C: Dangling private dependency (Helper in OwnerOnly sPrivU3) is refused
      step s3 (Falsify.mkBootLbl s3 Falsify.pSG Falsify.skSGBoot
        (.opCommitPromotion ⟨40⟩ ⟨3⟩ [(⟨21⟩, artToolB)])) = none ∧
      -- H6D: Contributor sExpU3 narrowed to OwnerOnly (pU2 blocked from sExpU3), yet pU2 resolves & reads BOTH promoted kToolB and re-anchored kHelper in vG, plus 0-quorum vLib succeeds!
      checkScopeRead s4.cfg s4.mat (.root Falsify.pU2) none ⟨302⟩ = none ∧
      (resolve s4.cfg s4.mat (.root Falsify.pU2) none ⟨402⟩ ⟨21⟩).1 = some dToolB ∧
      (resolve s4.cfg s4.mat (.root Falsify.pU2) none ⟨402⟩ ⟨20⟩).1 = some dHelper ∧
      canReadDigest s4.cfg s4.mat (.root Falsify.pU2) none dToolB = true ∧
      canReadDigest s4.cfg s4.mat (.root Falsify.pU2) none dHelper = true ∧
      (resolve s4.cfg s4.mat (.root Falsify.pSG) none ⟨502⟩ ⟨10⟩).1 = some dClean := by
  intro artSec dSec artClean dClean artBackdoor artHelper dHelper artToolB dToolB
  have hH6 : Falsify.checkH6 = true := Falsify.H6_verified
  unfold Falsify.checkH6 at hH6
  have hRes : _ = some true := beq_iff_eq.mp hH6
  obtain ⟨s1, hs1, hRest1⟩ := option_bind_some hRes
  obtain ⟨s2, hs2, hRest2⟩ := option_bind_some hRest1
  obtain ⟨s3, hs3, hRest3⟩ := option_bind_some hRest2
  obtain ⟨s4, hs4, hChecks⟩ := option_bind_some hRest3
  injection hChecks with hBool
  simp only [Bool.and_eq_true, Option.isNone_iff_eq_none, beq_iff_eq] at hBool
  rcases hBool with ⟨⟨⟨⟨⟨⟨⟨⟨hTheftOv, hTheftProp⟩, hToctou⟩, hDangling⟩, hBlockedU3⟩, hResB⟩, hResH⟩, hReadBoth⟩, hZeroQ⟩
  obtain ⟨t1, rt1⟩ := applyBootSteps_to_runTrace hs1
  obtain ⟨t2, rt2⟩ := applyBootSteps_to_runTrace hs2
  obtain ⟨t3, rt3⟩ := applyBootSteps_to_runTrace hs3
  obtain ⟨t4, rt4⟩ := applyBootSteps_to_runTrace hs4
  have rtFull := runTrace_append (runTrace_append (runTrace_append rt1 rt2) rt3) rt4
  have hStepsFull : Steps (initState Falsify.baseConfig) _ s4 := runTrace_to_Steps rtFull
  have hReach4 : Reachable Falsify.baseConfig s4 := ⟨baseConfig_valid, _, hStepsFull⟩
  exact ⟨_, s1, s2, s3, s4, baseConfig_valid, hStepsFull, reachable_WF hReach4,
    reachable_expSnapsWF hReach4, hTheftOv, hTheftProp, hToctou, hDangling,
    hBlockedU3, hResB, hResH, hReadBoth.1, hReadBoth.2, hZeroQ⟩

end Softland
