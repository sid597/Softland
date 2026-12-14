/-
  Softland Clean-Room Formal Kernel — Stage 4, Gear 4B (`Theorems/ReplayExtQuiescence.lean`)
  Unbounded machine-checked deductive proofs for:
  - `M25` (`Thm 1`: Stream-Local Replay Determinism & Unforged External Observation Seam)
  - `M26` (`Thm 2`: Post-Genesis Extensibility Without Primitive Universe Expansion)
  - `M35` (`Thm 11`: Unified Well-Founded Automated Quiescence & Manual-Only Hop Clamping)
  Invariants: `0 sorry`, `0 axiom`, `0 partial`, `0 unsafe`, `autoImplicit = false`.
-/
import Softland.Model
import Softland.Falsify
import Softland.Theorems.Common

namespace Softland

/-! ===========================================================================
    Shared Watch-Emission Characterization Lemma (`M23` / `M25` / `M35`)
    =========================================================================== -/

def watchCascFor (M : MatState) (sub : WatchSub) : Nat :=
  match M.nodeState sub.watchNode with
  | none => 0
  | some nstW =>
    match M.scopeState nstW.inbScope with
    | some sstW => sstW.cascadeSteps
    | none => 0

def watchParentFor (origin : HopOrigin) (cascWatch : Nat) : Nat :=
  match origin with
  | .directOrDelegated => cascWatch
  | .boundaryObs oh => oh
  | .reactive hRem => hRem - 1
  | .artifactOp hBud => if hBud ≥ 1 then hBud - 1 else 0

theorem mem_emitWatchEventsForWrite {cfg : Config} {M : MatState}
    {σSrc : ScopeId} {kSrc : SymbolKey} {eWrite : Nat} {origin : HopOrigin}
    {ev : CommittedEvent}
    (hMem : ev ∈ emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin) :
    ∃ sstSrc sid sub cascWatch hParent,
      M.scopeState σSrc = some sstSrc ∧
      (sid, sub) ∈ sstSrc.watchSubs ∧
      sub.srcScope = σSrc ∧
      sub.srcKey = kSrc ∧
      cascWatch = watchCascFor M sub ∧
      hParent = watchParentFor origin cascWatch ∧
      Nat.min cascWatch hParent ≥ 1 ∧
      ∃ wid, ev = .evWatchEmitted sstSrc.homeLog σSrc
        { evId := wid
          srcScope := σSrc
          writeEpoch := eWrite
          agent := sub.agent
          watchChain := sub.watchChain
          hopsRem := Nat.min cascWatch hParent
          consumed := false } := by
  revert ev hMem
  unfold emitWatchEventsForWrite
  cases hSS : M.scopeState σSrc with
  | none => intro _ h; cases h
  | some sstSrc =>
    dsimp only
    let stepFn := fun (accSeq : List CommittedEvent × Nat) (pair : SubId × WatchSub) =>
      let (acc, seqOffset) := accSeq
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
        let wid : WatchId := ⟨σSrc, eWrite, sub.subId, seqOffset⟩
        let wev : WatchEvent :=
          { evId := wid, srcScope := σSrc, writeEpoch := eWrite,
            agent := sub.agent, watchChain := sub.watchChain, hopsRem := hOut, consumed := false }
        (acc ++ [CommittedEvent.evWatchEmitted sstSrc.homeLog σSrc wev], seqOffset + 1)
      else (acc, seqOffset)
    let GoodEv (e : CommittedEvent) : Prop :=
      ∃ sstSrc0 sid sub cascWatch hParent,
        some sstSrc = some sstSrc0 ∧
        (sid, sub) ∈ sstSrc0.watchSubs ∧
        sub.srcScope = σSrc ∧
        sub.srcKey = kSrc ∧
        cascWatch = watchCascFor M sub ∧
        hParent = watchParentFor origin cascWatch ∧
        Nat.min cascWatch hParent ≥ 1 ∧
        ∃ wid, e = .evWatchEmitted sstSrc0.homeLog σSrc
          { evId := wid, srcScope := σSrc, writeEpoch := eWrite,
            agent := sub.agent, watchChain := sub.watchChain,
            hopsRem := Nat.min cascWatch hParent, consumed := false }
    have hSubFilt : ∀ p ∈ sstSrc.watchSubs.filter (fun (_, sub) => (sub.srcScope == σSrc) && (sub.srcKey == kSrc)),
        p ∈ sstSrc.watchSubs ∧ p.2.srcScope = σSrc ∧ p.2.srcKey = kSrc := by
      intro ⟨sid, sub⟩ hp
      rw [List.mem_filter] at hp
      simp only [Bool.and_eq_true, beq_iff_eq] at hp
      exact ⟨hp.1, hp.2.1, hp.2.2⟩
    suffices ∀ (subs : List (SubId × WatchSub)) (acc : List CommittedEvent) (seq : Nat),
        (∀ p ∈ subs, p ∈ sstSrc.watchSubs ∧ p.2.srcScope = σSrc ∧ p.2.srcKey = kSrc) →
        (∀ e ∈ acc, GoodEv e) →
        ∀ ev ∈ (subs.foldl stepFn (acc, seq)).1, GoodEv ev by
      exact this _ [] sstSrc.nextWatchSeq hSubFilt (fun _ h => by cases h)
    intro subs
    induction subs with
    | nil => intro acc _ _ hAcc; exact hAcc
    | cons hd tl ih =>
      rcases hd with ⟨sid, sub⟩
      intro acc seq hSubInv hAcc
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
        apply ih _ _ (fun p hp0 => hSubInv p (List.Mem.tail _ hp0))
        intro e0 he0
        cases List.mem_append.mp he0 with
        | inl hOld => exact hAcc e0 hOld
        | inr hNew =>
          simp only [List.mem_singleton] at hNew
          subst hNew
          simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
          have hHead := hSubInv (sid, sub) (List.Mem.head tl)
          exact ⟨sstSrc, sid, sub, watchCascFor M sub, watchParentFor origin (watchCascFor M sub),
            rfl, hHead.1, hHead.2.1, hHead.2.2, rfl, rfl, hCond.1, _, rfl⟩
      · simp only [hCond, Bool.false_eq_true, ↓reduceIte]
        exact ih acc seq (fun p hp0 => hSubInv p (List.Mem.tail _ hp0)) hAcc

/-! ===========================================================================
    `M25` · `Thm 1`: Stream-Local Replay Determinism & Unforged External I/O Seam
    =========================================================================== -/

/- @tracks M25 -> [C1, P6, P7, P13] -/
theorem Safe_ReplayDeterminism_Reachable :
    ∀ (cfg : Config) (s : State),
      Reachable cfg s →
      WF s ∧
      s.mat = materialize cfg s.log ∧
      (∀ ℓ : LogId, localAt cfg s.mat ℓ = foldLocal cfg ℓ (projectStream ℓ s.log)) := by
  intro cfg s hReach
  obtain ⟨hCfg, _, hWF⟩ := reachable_placement_and_WF hReach
  have hMat : s.mat = materialize cfg s.log := by
    rw [← hCfg]
    exact hWF.2.1
  have hTag : ∀ p ∈ s.log, p.1 = eventStream p.2 := hWF.2.2.1
  refine ⟨hWF, hMat, ?_⟩
  intro ℓ
  rw [hMat]
  exact localAt_materialize_eq_foldLocal cfg s.log hTag ℓ

/- @tracks M25 -> [C1, P6, P7, P13] -/
theorem Safe_ReplayDeterminism_ColdInterleaving :
    ∀ (s1 s2 : State),
      s1.cfg = s2.cfg →
      WF s1 →
      WF s2 →
      (∀ ℓ : LogId, projectStream ℓ s1.log = projectStream ℓ s2.log) →
      s1.mat = s2.mat ∧
      (∀ α ch? σ hint?, evalRead s1 α ch? σ hint? = evalRead s2 α ch? σ hint?) ∧
      (∀ α ch? v ps rid, evalReadInbound s1 α ch? v ps rid = evalReadInbound s2 α ch? v ps rid) ∧
      (∀ α ch? σ k, resolve s1.cfg s1.mat α ch? σ k = resolve s2.cfg s2.mat α ch? σ k) ∧
      (∀ α ch? σ, evalSelfKnowledge s1 α ch? σ = evalSelfKnowledge s2 α ch? σ) := by
  intro s1 s2 hCfg hWF1 hWF2 hProj
  have hMat : s1.mat = s2.mat := by
    rw [hWF1.2.1, hWF2.2.1, hCfg]
    exact materialize_eq_of_projectStream_eq s2.cfg hWF1.2.2.1 hWF2.2.2.1 hProj
  refine ⟨hMat, ?_, ?_, ?_, ?_⟩
  · intro α ch? σ hint?; unfold evalRead; rw [hCfg, hMat]
  · intro α ch? v ps rid; unfold evalReadInbound; rw [hCfg, hMat]
  · intro α ch? σ k; rw [hCfg, hMat]
  · intro α ch? σ; unfold evalSelfKnowledge; rw [hCfg, hMat]

/- @tracks M25 -> [C1, P6, P7, P13] -/
theorem Safe_ReplayDeterminism :
    (∀ (cfg : Config) (s : State),
      Reachable cfg s →
      WF s ∧
      s.mat = materialize cfg s.log ∧
      (∀ ℓ : LogId, localAt cfg s.mat ℓ = foldLocal cfg ℓ (projectStream ℓ s.log))) ∧
    (∀ (s1 s2 : State),
      s1.cfg = s2.cfg →
      WF s1 →
      WF s2 →
      (∀ ℓ : LogId, projectStream ℓ s1.log = projectStream ℓ s2.log) →
      s1.mat = s2.mat ∧
      (∀ α ch? σ hint?, evalRead s1 α ch? σ hint? = evalRead s2 α ch? σ hint?) ∧
      (∀ α ch? v ps rid, evalReadInbound s1 α ch? v ps rid = evalReadInbound s2 α ch? v ps rid) ∧
      (∀ α ch? σ k, resolve s1.cfg s1.mat α ch? σ k = resolve s2.cfg s2.mat α ch? σ k) ∧
      (∀ α ch? σ, evalSelfKnowledge s1 α ch? σ = evalSelfKnowledge s2 α ch? σ)) :=
  ⟨Safe_ReplayDeterminism_Reachable, Safe_ReplayDeterminism_ColdInterleaving⟩

/-- Events reserved exclusively for Floor-sealed `LblBoundary` transitions. -/
def IsBoundaryOnlyEvent : CommittedEvent → Prop
  | .evClockTick _ _ => True
  | .evAuthObsVerified _ _ => True
  | .evAuthObsFailed _ _ => True
  | .evScopeBoundaryObs _ _ _ _ => True
  | _ => False

theorem emitWatchEventsForWrite_not_boundaryOnly (cfg : Config) (M : MatState)
    (σSrc : ScopeId) (kSrc : SymbolKey) (eWrite : Nat) (origin : HopOrigin) :
    ∀ ev ∈ emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin, ¬IsBoundaryOnlyEvent ev := by
  intro ev hMem
  obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, rfl⟩ := mem_emitWatchEventsForWrite hMem
  simp [IsBoundaryOnlyEvent]

theorem verifyDirectPrinAuth_not_boundaryOnly {cfg : Config} {M : MatState}
    {p : PrincipalId} {auth : PrinProof} {op : CoreOp} {evs : List CommittedEvent}
    (h : verifyDirectPrinAuth cfg M p auth op = some evs) :
    ∀ ev ∈ evs, ¬IsBoundaryOnlyEvent ev := by
  unfold verifyDirectPrinAuth at h
  split at h <;> try contradiction
  split at h <;> try contradiction
  · split at h <;> try contradiction
    split at h <;> try contradiction
    injection h with hEq; subst hEq; intro ev he; cases he
  · split at h <;> try contradiction
    injection h with hEq; subst hEq; intro ev he
    simp only [List.mem_singleton] at he; subst he
    simp [IsBoundaryOnlyEvent]

theorem verifySponsorPrinAuth_not_boundaryOnly {cfg : Config} {M : MatState} {pSp : PrincipalId}
    {auth : PrinProof} {vTarget : NodeId} {pNew : PrincipalId} {evs : List CommittedEvent}
    (h : verifySponsorPrinAuth cfg M pSp auth vTarget pNew = some evs) :
    ∀ ev ∈ evs, ¬IsBoundaryOnlyEvent ev := by
  unfold verifySponsorPrinAuth at h
  split at h <;> try contradiction
  split at h <;> try contradiction
  · split at h <;> try contradiction
    split at h <;> try contradiction
    injection h with hEq; subst hEq; intro ev he; cases he
  · split at h <;> try contradiction
    injection h with hEq; subst hEq; intro ev he
    simp only [List.mem_singleton] at he; subst he
    simp [IsBoundaryOnlyEvent]

theorem foldCreateDelegationSlices_not_boundaryOnly {cfg : Config} {M : MatState} {caller : ActorId}
    {capAtScope : ScopeId → Option CapMask} {reactiveTaint? : Option ScopeId}
    {linkId : DelegationId} {entries : List (ScopeId × (CapMask × GrantHistoryMode))}
    {sliceEvs : List CommittedEvent} {domScopes : List ScopeId}
    (h : foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId entries =
      some (sliceEvs, domScopes)) :
    ∀ ev ∈ sliceEvs, ¬IsBoundaryOnlyEvent ev := by
  induction entries generalizing sliceEvs domScopes with
  | nil =>
    simp [foldCreateDelegationSlices] at h
    rcases h with ⟨rfl, _⟩
    intro ev he; cases he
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
          rw [hRec, hSc, hCC] at h; dsimp only at h
          obtain ⟨_, h⟩ := ite_some_none_eq_some h
          injection h with hP; injection hP with h1 _; subst h1
          intro ev he
          cases List.mem_cons.mp he with
          | inl hHead => subst hHead; simp [IsBoundaryOnlyEvent]
          | inr hTail => exact ih hRec ev hTail

theorem execCoreOp_not_boundaryOnly {s : State} {caller : ActorId} {rootPrin : PrincipalId}
    {chain? : Option (List DelegationId)} {capAtScope : ScopeId → Option CapMask}
    {isDirectHuman : Bool} {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {op : CoreOp} {evs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
      reactiveTaint? hopOrigin op = some (evs, extra)) :
    ∀ ev ∈ evs, ¬IsBoundaryOnlyEvent ev := by
  cases op with
  | opUpdateAuthBinding _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opRecoverPrincipal _ _ => unfold execCoreOp at hExec; simp at hExec
  | opRegisterAgent _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opAllocateFuel _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opSplitFuelToSubAgent _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases caller with
    | root _ => simp at hExec
    | agent _ =>
      dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opCreateNode _ _ _ _ _ _ _ _ _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    intro ev he
    simp only [List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl <;> simp [IsBoundaryOnlyEvent]
  | opRotateRecoveryAnchors v _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNV : s.mat.nodeState v with
    | none => simp [hNV] at hExec
    | some nst =>
      rw [hNV] at hExec; dsimp only at hExec
      cases hCC : capAtScope nst.expScope with
      | none => rw [hCC] at hExec; simp at hExec
      | some _ =>
        rw [hCC] at hExec; dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opRecoverNode v _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNV : s.mat.nodeState v with
    | none => rw [hNV] at hExec; simp at hExec
    | some nst =>
      rw [hNV] at hExec; dsimp only at hExec
      cases h1 : s.mat.scopeState nst.privScope with
      | none => rw [h1] at hExec; simp at hExec
      | some _ =>
        cases h2 : s.mat.scopeState nst.expScope with
        | none => rw [h1, h2] at hExec; simp at hExec
        | some _ =>
          cases h3 : s.mat.scopeState nst.inbScope with
          | none => rw [h1, h2, h3] at hExec; simp at hExec
          | some _ =>
            rw [h1, h2, h3] at hExec; dsimp only at hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            intro ev he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
            rcases he with rfl | rfl | rfl <;> simp [IsBoundaryOnlyEvent]
  | opWriteData σ _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => rw [hSc] at hExec; simp at hExec
    | some _ =>
      cases hCC : capAtScope σ with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        rw [hSc, hCC] at hExec; dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        intro ev he
        cases List.mem_cons.mp he with
        | inl hH => subst hH; simp [IsBoundaryOnlyEvent]
        | inr hT => exact emitWatchEventsForWrite_not_boundaryOnly _ _ _ _ _ _ ev hT
  | opStoreArtifact σ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => rw [hSc] at hExec; simp at hExec
    | some _ =>
      cases hCC : capAtScope σ with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        rw [hSc, hCC] at hExec; dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opSetOverlay σ _ cell =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => rw [hSc] at hExec; simp at hExec
    | some _ =>
      cases hCC : capAtScope σ with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        rw [hSc, hCC] at hExec; dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        cases cell with
        | inherit =>
          dsimp only at hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro ev he; cases List.mem_cons.mp he with
          | inl hH => subst hH; simp [IsBoundaryOnlyEvent]
          | inr hT => exact emitWatchEventsForWrite_not_boundaryOnly _ _ _ _ _ _ ev hT
        | suppress =>
          dsimp only at hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro ev he; cases List.mem_cons.mp he with
          | inl hH => subst hH; simp [IsBoundaryOnlyEvent]
          | inr hT => exact emitWatchEventsForWrite_not_boundaryOnly _ _ _ _ _ _ ev hT
        | localValue d =>
          dsimp only at hExec
          cases hArt : lookupReadableArtifact s.cfg s.mat caller chain? d with
          | none => rw [hArt] at hExec; simp at hExec
          | some _ =>
            rw [hArt] at hExec; dsimp only at hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            intro ev he; cases List.mem_cons.mp he with
            | inl hH => subst hH; simp [IsBoundaryOnlyEvent]
            | inr hT => exact emitWatchEventsForWrite_not_boundaryOnly _ _ _ _ _ _ ev hT
  | opUnoverride σ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => rw [hSc] at hExec; simp at hExec
    | some _ =>
      cases hCC : capAtScope σ with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        rw [hSc, hCC] at hExec; dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        intro ev he; cases List.mem_cons.mp he with
        | inl hH => subst hH; simp [IsBoundaryOnlyEvent]
        | inr hT => exact emitWatchEventsForWrite_not_boundaryOnly _ _ _ _ _ _ ev hT
  | opPublishChannel v _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hNV : s.mat.nodeState v with
    | none => rw [hNV] at hExec; simp at hExec
    | some nst =>
      rw [hNV] at hExec; dsimp only at hExec
      cases hSc : s.mat.scopeState nst.expScope with
      | none => rw [hSc] at hExec; simp at hExec
      | some _ =>
        cases hCC : capAtScope nst.expScope with
        | none => rw [hSc, hCC] at hExec; simp at hExec
        | some _ =>
          rw [hSc, hCC] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opSetDeps v _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hNV : s.mat.nodeState v with
    | none => rw [hNV] at hExec; simp at hExec
    | some nst =>
      rw [hNV] at hExec; dsimp only at hExec
      cases hSc : s.mat.scopeState nst.expScope with
      | none => rw [hSc] at hExec; simp at hExec
      | some _ =>
        cases hCC : capAtScope nst.expScope with
        | none => rw [hSc, hCC] at hExec; simp at hExec
        | some _ =>
          rw [hSc, hCC] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opManagePolicy σ patch =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => rw [hSc] at hExec; simp at hExec
    | some _ =>
      cases hCC : capAtScope σ with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        rw [hSc, hCC] at hExec; dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        cases patch with
        | setEnrollPolicy _ =>
          dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
          rcases he with rfl | rfl <;> simp [IsBoundaryOnlyEvent]
        | setCascadeSteps _ =>
          dsimp only at hExec
          split at hExec <;> try contradiction
          split at hExec <;> try contradiction
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
          rcases he with rfl | rfl | rfl <;> simp [IsBoundaryOnlyEvent]
        | _ =>
          dsimp only at hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opCreateDelegation spec =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSlices : foldCreateDelegationSlices s.cfg s.mat caller capAtScope reactiveTaint? spec.id spec.scopeCapMap with
    | none => rw [hSlices] at hExec; simp at hExec
    | some pair =>
      rcases pair with ⟨sliceEvs, _⟩
      rw [hSlices] at hExec; dsimp only at hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      intro ev he; cases List.mem_cons.mp he with
      | inl hH => subst hH; simp [IsBoundaryOnlyEvent]
      | inr hT => exact foldCreateDelegationSlices_not_boundaryOnly hSlices ev hT
  | opRevokeDelegation σ? targetLinkId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hLC : s.mat.findLinkCore targetLinkId with
    | none => rw [hLC] at hExec; simp at hExec
    | some _ =>
      rw [hLC] at hExec; dsimp only at hExec
      cases σ? with
      | some σ =>
        dsimp only at hExec
        cases hSc : s.mat.scopeState σ with
        | none => rw [hSc] at hExec; simp at hExec
        | some _ =>
          rw [hSc] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
      | none =>
        dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        intro ev he; cases List.mem_cons.mp he with
        | inl hH => subst hH; simp [IsBoundaryOnlyEvent]
        | inr hT =>
          rw [List.mem_filterMap] at hT; obtain ⟨σ0, _, hOpt⟩ := hT
          cases hSc0 : s.mat.scopeState σ0 with
          | none => rw [hSc0] at hOpt; simp at hOpt
          | some _ => rw [hSc0] at hOpt; injection hOpt with hE; subst hE; simp [IsBoundaryOnlyEvent]
  | opBeginInvoke _ σHost dArt _ _ _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSc : s.mat.scopeState σHost with
    | none => rw [hSc] at hExec; simp at hExec
    | some _ =>
      cases hCC : capAtScope σHost with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        cases hArt : lookupReadableArtifact s.cfg s.mat caller chain? dArt with
        | none => rw [hSc, hCC, hArt] at hExec; simp at hExec
        | some _ =>
          rw [hSc, hCC, hArt] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opEndInvoke invId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hOF : s.mat.findOpenFrame invId with
    | none => rw [hOF] at hExec; simp at hExec
    | some triple =>
      rcases triple with ⟨_, _, _⟩
      rw [hOF] at hExec; dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opRequestExternalIO _ σDst _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSc : s.mat.scopeState σDst with
    | none => rw [hSc] at hExec; simp at hExec
    | some _ =>
      cases hCC : capAtScope σDst with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        rw [hSc, hCC] at hExec; dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opSubmitInbound vTgt _ _ _ _ _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => rw [hNT] at hExec; simp at hExec
    | some nstTgt =>
      rw [hNT] at hExec; dsimp only at hExec
      cases hSc : s.mat.scopeState nstTgt.inbScope with
      | none => rw [hSc] at hExec; simp at hExec
      | some _ =>
        rw [hSc] at hExec
        split at hExec <;> try contradiction
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opForwardInbound vMid _ _ vUp _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hM1 : s.mat.nodeState vMid with
    | none => rw [hM1] at hExec; simp at hExec
    | some nstMid =>
      cases hM2 : s.mat.nodeState vUp with
      | none => rw [hM1, hM2] at hExec; simp at hExec
      | some nstUp =>
        rw [hM1, hM2] at hExec; dsimp only at hExec
        cases hS1 : s.mat.scopeState nstMid.inbScope with
        | none => rw [hS1] at hExec; simp at hExec
        | some _ =>
          cases hS2 : s.mat.scopeState nstMid.expScope with
          | none => rw [hS1, hS2] at hExec; simp at hExec
          | some _ =>
            cases hS3 : s.mat.scopeState nstUp.inbScope with
            | none => rw [hS1, hS2, hS3] at hExec; simp at hExec
            | some _ =>
              cases hC1 : capAtScope nstMid.inbScope with
              | none => rw [hS1, hS2, hS3, hC1] at hExec; simp at hExec
              | some _ =>
                rw [hS1, hS2, hS3, hC1] at hExec; dsimp only at hExec
                split at hExec <;> try contradiction
                obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
                obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
                obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
                injection hExec with hP; injection hP with hEvs _; subst hEvs
                intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opClarifyInbound vTgt pQSender reqId _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => rw [hNT] at hExec; simp at hExec
    | some nstTgt =>
      rw [hNT] at hExec; dsimp only at hExec
      cases hSc : s.mat.scopeState nstTgt.inbScope with
      | none => rw [hSc] at hExec; simp at hExec
      | some sstInb =>
        rw [hSc] at hExec; dsimp only at hExec
        cases hInb : mapLookup (pQSender, reqId) sstInb.inbox with
        | none => rw [hInb] at hExec; simp at hExec
        | some _ =>
          rw [hInb] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opTriageInbound vTgt pQSender reqId _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => rw [hNT] at hExec; simp at hExec
    | some nstTgt =>
      rw [hNT] at hExec; dsimp only at hExec
      cases hSc : s.mat.scopeState nstTgt.inbScope with
      | none => rw [hSc] at hExec; simp at hExec
      | some sstInb =>
        cases hCC : capAtScope nstTgt.inbScope with
        | none => rw [hSc, hCC] at hExec; simp at hExec
        | some _ =>
          rw [hSc, hCC] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
          cases hInb : mapLookup (pQSender, reqId) sstInb.inbox with
          | none => rw [hInb] at hExec; simp at hExec
          | some _ =>
            rw [hInb] at hExec; dsimp only at hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            intro ev he; cases List.mem_cons.mp he with
            | inl hH => subst hH; simp [IsBoundaryOnlyEvent]
            | inr hT => exact emitWatchEventsForWrite_not_boundaryOnly _ _ _ _ _ _ ev hT
  | opProposePromotion vTgt _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => rw [hNT] at hExec; simp at hExec
    | some nstTgt =>
      rw [hNT] at hExec; dsimp only at hExec
      cases hS1 : s.mat.scopeState nstTgt.expScope with
      | none => rw [hS1] at hExec; simp at hExec
      | some _ =>
        cases hC1 : capAtScope nstTgt.inbScope with
        | none => rw [hS1, hC1] at hExec; simp at hExec
        | some _ =>
          rw [hS1, hC1] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opRecordPromoCheck vTgt propId _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => rw [hNT] at hExec; simp at hExec
    | some nstTgt =>
      rw [hNT] at hExec; dsimp only at hExec
      cases hSc : s.mat.scopeState nstTgt.expScope with
      | none => rw [hSc] at hExec; simp at hExec
      | some sstExp =>
        cases hCC : capAtScope nstTgt.expScope with
        | none => rw [hSc, hCC] at hExec; simp at hExec
        | some _ =>
          rw [hSc, hCC] at hExec; dsimp only at hExec
          cases hPr : mapLookup propId sstExp.proposals with
          | none => rw [hPr] at hExec; simp at hExec
          | some _ =>
            rw [hPr] at hExec; dsimp only at hExec
            obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opApprovePromotion vTgt propId _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => rw [hNT] at hExec; simp at hExec
    | some nstTgt =>
      rw [hNT] at hExec; dsimp only at hExec
      cases hSc : s.mat.scopeState nstTgt.expScope with
      | none => rw [hSc] at hExec; simp at hExec
      | some sstExp =>
        rw [hSc] at hExec; dsimp only at hExec
        cases hPr : mapLookup propId sstExp.proposals with
        | none => rw [hPr] at hExec; simp at hExec
        | some _ =>
          rw [hPr] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opCommitPromotion vTgt propId payloads =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => rw [hNT] at hExec; simp at hExec
    | some nstTgt =>
      rw [hNT] at hExec; dsimp only at hExec
      cases hSc : s.mat.scopeState nstTgt.expScope with
      | none => rw [hSc] at hExec; simp at hExec
      | some sstExp =>
        cases hCC : capAtScope nstTgt.expScope with
        | none => rw [hSc, hCC] at hExec; simp at hExec
        | some _ =>
          rw [hSc, hCC] at hExec; dsimp only at hExec
          cases hPr : mapLookup propId sstExp.proposals with
          | none => rw [hPr] at hExec; simp at hExec
          | some prop =>
            rw [hPr] at hExec; dsimp only at hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            cases hTC : transClosure s.cfg s.mat vTgt caller chain? prop.bundle payloads with
            | none => rw [hTC] at hExec; simp at hExec
            | some pair =>
              rcases pair with ⟨_, _⟩
              rw [hTC] at hExec; dsimp only at hExec
              injection hExec with hP; injection hP with hEvs _; subst hEvs
              intro ev he; cases List.mem_cons.mp he with
              | inl hH => subst hH; simp [IsBoundaryOnlyEvent]
              | inr hT =>
                rw [List.mem_flatMap] at hT; obtain ⟨⟨_, _⟩, _, hW⟩ := hT
                exact emitWatchEventsForWrite_not_boundaryOnly _ _ _ _ _ _ ev hW
  | opSubscribeWatch _ _ vWatch _ σSrc _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNW : s.mat.nodeState vWatch with
    | none => rw [hNW] at hExec; simp at hExec
    | some nstWatch =>
      cases hSc : s.mat.scopeState σSrc with
      | none => rw [hNW, hSc] at hExec; simp at hExec
      | some _ =>
        rw [hNW, hSc] at hExec; dsimp only at hExec
        cases hCC : capAtScope nstWatch.privScope with
        | none => rw [hCC] at hExec; simp at hExec
        | some _ =>
          rw [hCC] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | opUnsubscribeWatch σSrc subId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSc : s.mat.scopeState σSrc with
    | none => rw [hSc] at hExec; simp at hExec
    | some sstSrc =>
      cases hCC : capAtScope σSrc with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        rw [hSc, hCC] at hExec; dsimp only at hExec
        cases hSub : mapLookup subId sstSrc.watchSubs with
        | none => rw [hSub] at hExec; simp at hExec
        | some _ =>
          rw [hSub] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]

theorem mopForgeObservation_eq_none (s : State) (invId : InvId)
    (reqId : ReqId) (prim : PrimId) (outcome : BoundaryOutcome) :
    step s (.lblArtifactOp invId (.mopForgeObservation reqId prim outcome)) = none := by
  unfold step
  dsimp only
  cases s.mat.findOpenFrame invId with
  | none => rfl
  | some triple =>
    rcases triple with ⟨ℓHost, σHost, ctx⟩
    dsimp only
    cases mapLookup ℓHost s.mat.streams with
    | none => rfl
    | some stHost =>
      dsimp only
      cases mapLookup σHost stHost.scopes with
      | none => rfl
      | some sstHost =>
        dsimp only
        split
        · rfl
        · rfl

theorem execArtifactMicroOp_not_boundaryOnly {s : State} {ℓHost : LogId} {σHost : ScopeId}
    {ctx : InvCtx} {mop : ArtifactMicroOp} {evs : List CommittedEvent}
    (h : execArtifactMicroOp s ℓHost σHost ctx mop = some evs) :
    ∀ ev ∈ evs, ¬IsBoundaryOnlyEvent ev := by
  cases mop with
  | mopRead σ _ _ =>
    unfold execArtifactMicroOp at h; dsimp only at h
    cases h1 : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
    | none => rw [h1] at h; simp at h
    | some pL =>
      rcases pL with ⟨_, _⟩
      cases h2 : checkScopeRead s.cfg s.mat ctx.caller ctx.chain? σ with
      | none => rw [h1, h2] at h; simp at h
      | some _ =>
        cases h3 : s.mat.scopeState σ with
        | none => rw [h1, h2, h3] at h; simp at h
        | some _ =>
          rw [h1, h2, h3] at h; dsimp only at h
          obtain ⟨_, h⟩ := ite_none_eq_some h
          injection h with hEq; subst hEq
          intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | mopWrite σDst _ _ =>
    unfold execArtifactMicroOp at h; dsimp only at h
    cases h1 : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst with
    | none => rw [h1] at h; simp at h
    | some pL =>
      rcases pL with ⟨_, _⟩
      cases h2 : s.mat.scopeState σDst with
      | none => rw [h1, h2] at h; simp at h
      | some _ =>
        rw [h1, h2] at h; dsimp only at h
        obtain ⟨_, h⟩ := ite_some_none_eq_some h
        injection h with hEq; subst hEq
        intro ev he
        rcases List.mem_cons.mp he with rfl | hTl
        · simp [IsBoundaryOnlyEvent]
        · rcases List.mem_cons.mp hTl with rfl | hW
          · simp [IsBoundaryOnlyEvent]
          · exact emitWatchEventsForWrite_not_boundaryOnly _ _ _ _ _ _ ev hW
  | mopEmitAsk vTgt _ _ _ _ _ =>
    unfold execArtifactMicroOp at h; dsimp only at h
    cases hNT : s.mat.nodeState vTgt with
    | none => rw [hNT] at h; simp at h
    | some nstTgt =>
      rw [hNT] at h; dsimp only at h
      cases hSc : s.mat.scopeState nstTgt.inbScope with
      | none => rw [hSc] at h; simp at h
      | some _ =>
        rw [hSc] at h
        split at h <;> try contradiction
        obtain ⟨_, h⟩ := ite_none_eq_some h
        obtain ⟨_, h⟩ := ite_none_eq_some h
        obtain ⟨_, h⟩ := ite_some_none_eq_some h
        injection h with hEq; subst hEq
        intro ev he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
        rcases he with rfl | rfl <;> simp [IsBoundaryOnlyEvent]
  | mopExternalIO _ σDst _ _ =>
    unfold execArtifactMicroOp at h; dsimp only at h
    obtain ⟨_, h⟩ := ite_none_eq_some h
    cases hSc : s.mat.scopeState σDst with
    | none => rw [hSc] at h; simp at h
    | some _ =>
      cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst with
      | none => rw [hSc, hLA] at h; simp at h
      | some pL =>
        rcases pL with ⟨_, _⟩
        rw [hSc, hLA] at h; dsimp only at h
        obtain ⟨_, h⟩ := ite_some_none_eq_some h
        injection h with hEq; subst hEq
        intro ev he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
        rcases he with rfl | rfl <;> simp [IsBoundaryOnlyEvent]
  | mopDelegate spec =>
    unfold execArtifactMicroOp at h; dsimp only at h
    split at h
    · rename_i delEvs _ hEx
      obtain ⟨_, h⟩ := ite_some_none_eq_some h
      injection h with hEq; subst hEq
      intro ev he; cases List.mem_cons.mp he with
      | inl hH => subst hH; simp [IsBoundaryOnlyEvent]
      | inr hT => exact execCoreOp_not_boundaryOnly hEx ev hT
    · simp at h
  | mopManagePolicy σ patch =>
    unfold execArtifactMicroOp at h; dsimp only at h
    cases patch with
    | setEnrollPolicy _ => simp at h
    | setCascadeSteps _ => simp at h
    | _ =>
      dsimp only at h
      cases hSc : s.mat.scopeState σ with
      | none => rw [hSc] at h; simp at h
      | some _ =>
        cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
        | none => rw [hSc, hLA] at h; simp at h
        | some pL =>
          rcases pL with ⟨_, _⟩
          rw [hSc, hLA] at h; dsimp only at h
          obtain ⟨_, h⟩ := ite_some_none_eq_some h
          injection h with hEq; subst hEq
          intro ev he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
          rcases he with rfl | rfl <;> simp [IsBoundaryOnlyEvent]
  | mopMutateAuthBinding _ _ => simp [execArtifactMicroOp] at h
  | mopRecoverNode _ _ _ => simp [execArtifactMicroOp] at h
  | mopForgeObservation _ _ _ => simp [execArtifactMicroOp] at h

theorem nonBoundary_step_no_boundaryOnly {s s' : State} {lbl : Label}
    (hNotBnd : ∀ bev, lbl ≠ .lblBoundary bev)
    (hStep : step s lbl = some s') :
    ∀ entry ∈ s'.log, IsBoundaryOnlyEvent entry.2 → entry ∈ s.log := by
  have hCommitHelper : ∀ (evs : List CommittedEvent),
      s' = commitEvents s evs →
      (∀ ev ∈ evs, ¬IsBoundaryOnlyEvent ev) →
      ∀ entry ∈ s'.log, IsBoundaryOnlyEvent entry.2 → entry ∈ s.log := by
    intro evs hEq hNo entry hMem hBnd
    subst hEq
    simp only [commitEvents, List.mem_append, List.mem_map] at hMem
    cases hMem with
    | inl hOld => exact hOld
    | inr hNew =>
      obtain ⟨ev, hEvMem, rfl⟩ := hNew
      exfalso
      exact hNo ev hEvMem hBnd
  unfold step at hStep
  cases lbl with
  | lblBoundary bev => exfalso; exact hNotBnd bev rfl
  | lblEnrollPrincipal pNew initBind pkPrec sigSelf sponsor? =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hPol : (s.mat.bnd s.cfg).enrollPolicy with
    | openSelfEnrollment =>
      rw [hPol] at hStep; dsimp only at hStep
      injection hStep with hEq
      apply hCommitHelper _ hEq.symm
      intro ev he
      simp only [List.nil_append, List.mem_cons, List.not_mem_nil, or_false] at he
      rcases he with rfl | rfl <;> simp [IsBoundaryOnlyEvent]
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
              apply hCommitHelper _ hEq.symm
              intro ev he
              cases List.mem_append.mp he with
              | inl h1 => exact verifySponsorPrinAuth_not_boundaryOnly hAuth ev h1
              | inr h2 =>
                simp only [List.mem_cons, List.not_mem_nil, or_false] at h2
                rcases h2 with rfl | rfl <;> simp [IsBoundaryOnlyEvent]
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
    apply hCommitHelper _ hEq.symm
    intro ev he; simp only [List.mem_singleton] at he; subst he; simp [IsBoundaryOnlyEvent]
  | lblAuthComplete p reqId _ _ =>
    dsimp only at hStep
    cases hPA : mapLookup reqId (s.mat.bnd s.cfg).pendingAuth with
    | none => rw [hPA] at hStep; simp at hStep
    | some _ =>
      cases hPS : s.mat.prinState s.cfg p with
      | none => rw [hPA, hPS] at hStep; simp at hStep
      | some _ =>
        rw [hPA, hPS] at hStep; dsimp only at hStep
        obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
        injection hStep with hEq
        apply hCommitHelper _ hEq.symm
        intro ev he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
        rcases he with rfl | rfl <;> simp [IsBoundaryOnlyEvent]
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
          injection hStep with hEq
          apply hCommitHelper _ hEq.symm
          intro ev he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
          rcases he with rfl | rfl <;> simp [IsBoundaryOnlyEvent]
      | _ => simp at hStep
    | scopeRecSig v _ _ =>
      dsimp only at hStep
      cases hNV : s.mat.nodeState v with
      | none => rw [hNV] at hStep; simp at hStep
      | some _ =>
        rw [hNV] at hStep; dsimp only at hStep
        obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
        cases hEx : execCoreOp s (.root p) p none
            (fun σ => if σ ∈ s.mat.nodeScopes v then some (recoveryMaskForNode s.mat v) else none)
            true (some v) none .directOrDelegated op with
        | none => rw [hEx] at hStep; simp at hStep
        | some pair =>
          rcases pair with ⟨opEvs, _⟩
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq
          apply hCommitHelper _ hEq.symm
          intro ev he; cases List.mem_cons.mp he with
          | inl hH => subst hH; simp [IsBoundaryOnlyEvent]
          | inr hT => exact execCoreOp_not_boundaryOnly hEx ev hT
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
          rcases pair with ⟨opEvs, _⟩
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq
          apply hCommitHelper _ hEq.symm
          intro ev he; cases List.mem_append.mp he with
          | inl h1 => exact verifyDirectPrinAuth_not_boundaryOnly hAuth ev h1
          | inr h2 => exact execCoreOp_not_boundaryOnly hEx ev h2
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
          rcases pair with ⟨opEvs, _⟩
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq
          apply hCommitHelper _ hEq.symm
          intro ev he; cases List.mem_append.mp he with
          | inl h1 => exact verifyDirectPrinAuth_not_boundaryOnly hAuth ev h1
          | inr h2 => exact execCoreOp_not_boundaryOnly hEx ev h2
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
                  injection hStep with hEq
                  apply hCommitHelper _ hEq.symm
                  intro ev he
                  cases List.mem_append.mp he with
                  | inl hPre =>
                    cases List.mem_append.mp hPre with
                    | inl h1 =>
                      simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
                      rcases h1 with rfl | rfl <;> simp [IsBoundaryOnlyEvent]
                    | inr h2 =>
                      rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2; simp [IsBoundaryOnlyEvent]
                  | inr hOp => exact execCoreOp_not_boundaryOnly hEx ev hOp
  | lblAgentRevoke a _ σ? targetLinkId =>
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
        cases hLC : s.mat.findLinkCore targetLinkId with
        | none => rw [hLC] at hStep; simp at hStep
        | some _ =>
          rw [hLC] at hStep; dsimp only at hStep
          obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
          cases σ? with
          | some σ =>
            dsimp only at hStep
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases hSc : s.mat.scopeState σ with
            | none => rw [hSc] at hStep; simp at hStep
            | some _ =>
              rw [hSc] at hStep; dsimp only at hStep
              injection hStep with hEq
              apply hCommitHelper _ hEq.symm
              intro ev he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
              rcases he with rfl | rfl | rfl <;> simp [IsBoundaryOnlyEvent]
          | none =>
            dsimp only at hStep
            injection hStep with hEq
            apply hCommitHelper _ hEq.symm
            intro ev he
            cases List.mem_append.mp he with
            | inl h1 =>
              simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
              rcases h1 with rfl | rfl | rfl <;> simp [IsBoundaryOnlyEvent]
            | inr h2 =>
              rw [List.mem_filterMap] at h2; obtain ⟨σ0, _, hOpt⟩ := h2
              cases hSc0 : s.mat.scopeState σ0 with
              | none => rw [hSc0] at hOpt; simp at hOpt
              | some _ => rw [hSc0] at hOpt; injection hOpt with hE; subst hE; simp [IsBoundaryOnlyEvent]
  | lblReactive evId a chainAct _ rop =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => rw [hStA] at hStep; simp at hStep
    | some stAg =>
      cases hWE : s.mat.findWatchEvent evId with
      | none => rw [hStA, hWE] at hStep; simp at hStep
      | some triple =>
        rcases triple with ⟨_, σSrc, wev⟩
        rw [hStA, hWE] at hStep; dsimp only at hStep
        cases hAst : mapLookup a stAg.agents with
        | none => rw [hAst] at hStep; simp at hStep
        | some _ =>
          cases hSS : s.mat.scopeState σSrc with
          | none => rw [hAst, hSS] at hStep; simp at hStep
          | some sstSrc =>
            rw [hAst, hSS] at hStep; dsimp only at hStep
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases hEC : evalChain s.cfg s.mat (.agent a) wev.watchChain σSrc with
            | none => rw [hEC] at hStep; simp at hStep
            | some wTriple =>
              rcases wTriple with ⟨pWatch, _, _⟩
              cases hCR : checkScopeRead s.cfg s.mat (.agent a) (some wev.watchChain) σSrc with
              | none => rw [hEC, hCR] at hStep; simp at hStep
              | some _ =>
                rw [hEC, hCR] at hStep; dsimp only at hStep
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
                    injection hStep with hEq
                    apply hCommitHelper _ hEq.symm
                    intro ev he
                    cases List.mem_append.mp he with
                    | inl hPre =>
                      cases List.mem_append.mp hPre with
                      | inl h1 =>
                        simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
                        rcases h1 with rfl | rfl | rfl <;> simp [IsBoundaryOnlyEvent]
                      | inr h2 =>
                        rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2; simp [IsBoundaryOnlyEvent]
                    | inr hOp => exact execCoreOp_not_boundaryOnly hEx ev hOp
  | lblArtifactOp invId mop =>
    dsimp only at hStep
    cases hOF : s.mat.findOpenFrame invId with
    | none => rw [hOF] at hStep; simp at hStep
    | some fTriple =>
      rcases fTriple with ⟨ℓHost, σHost, ctx⟩
      rw [hOF] at hStep; dsimp only at hStep
      cases hLH : mapLookup ℓHost s.mat.streams with
      | none => rw [hLH] at hStep; simp at hStep
      | some stHost =>
        rw [hLH] at hStep; dsimp only at hStep
        cases hSH : mapLookup σHost stHost.scopes with
        | none => rw [hSH] at hStep; simp at hStep
        | some _ =>
          rw [hSH] at hStep; dsimp only at hStep
          obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
          cases hMop : execArtifactMicroOp s ℓHost σHost ctx mop with
          | none => rw [hMop] at hStep; simp at hStep
          | some evs =>
            rw [hMop] at hStep; dsimp only at hStep
            injection hStep with hEq
            exact hCommitHelper evs hEq.symm (execArtifactMicroOp_not_boundaryOnly hMop)

theorem boundaryObs_requires_seal_and_matching_req {s s' : State}
    {bseal : BoundarySeal} {reqId : ReqId} {prim : PrimId} {outcome : BoundaryOutcome}
    (hStep : step s (.lblBoundary (.boundaryObs bseal reqId prim outcome)) = some s') :
    prim ∈ s.cfg.uDep ∧
    verifyBoundarySeal s.cfg.kBnd (.msgBoundaryObs reqId prim outcome) bseal = true ∧
    ((∃ ch,
        mapLookup reqId (s.mat.bnd s.cfg).pendingAuth = some ch ∧
        ch.status = .waitingObs ∧
        ch.uIO = prim ∧
        (outcome = .authFailed ∨
          ∃ dVer iss sub pkEph,
            outcome = .authVerified dVer iss sub pkEph ∧
            dVer = ch.dVer ∧ iss = ch.iss ∧ sub = ch.sub ∧ pkEph = ch.pkEph ∧
            verifySig (s.cfg.extClaimKey iss sub) (.msgExtClaim dVer iss sub pkEph) ch.extProof = true)) ∨
     (∃ ℓDst σDst sreq payload,
        mapLookup reqId (s.mat.bnd s.cfg).pendingAuth = none ∧
        s.mat.findScopeBoundaryReq reqId = some (ℓDst, σDst, sreq) ∧
        sreq.fulfilled = false ∧
        sreq.prim = prim ∧
        outcome = .dataResult payload)) := by
  unfold step at hStep
  dsimp only at hStep
  obtain ⟨hGuard, hStep⟩ := ite_none_eq_some hStep
  simp only [Bool.or_eq_false_iff, Bool.not_eq_false', decide_eq_true_eq] at hGuard
  refine ⟨hGuard.1, hGuard.2, ?_⟩
  cases hPA : mapLookup reqId (s.mat.bnd s.cfg).pendingAuth with
  | some ch =>
    rw [hPA] at hStep; dsimp only at hStep
    obtain ⟨hChG, hStep⟩ := ite_none_eq_some hStep
    simp only [Bool.or_eq_false_iff, bne_eq_false_iff_eq] at hChG
    apply Or.inl
    refine ⟨ch, rfl, hChG.1, hChG.2, ?_⟩
    cases outcome with
    | dataResult _ => simp at hStep
    | authFailed => exact Or.inl rfl
    | authVerified dVer iss sub pkEph =>
      dsimp only at hStep
      obtain ⟨hVer, _⟩ := ite_some_none_eq_some hStep
      simp only [Bool.and_eq_true, beq_iff_eq] at hVer
      exact Or.inr ⟨dVer, iss, sub, pkEph, rfl,
        hVer.1.1.1.1, hVer.1.1.1.2, hVer.1.1.2, hVer.1.2, hVer.2⟩
  | none =>
    rw [hPA] at hStep; dsimp only at hStep
    cases hSR : s.mat.findScopeBoundaryReq reqId with
    | none => rw [hSR] at hStep; simp at hStep
    | some triple =>
      rcases triple with ⟨ℓDst, σDst, sreq⟩
      rw [hSR] at hStep; dsimp only at hStep
      obtain ⟨hReqG, hStep⟩ := ite_none_eq_some hStep
      simp only [Bool.or_eq_false_iff, bne_eq_false_iff_eq] at hReqG
      cases outcome with
      | authVerified _ _ _ _ => simp at hStep
      | authFailed => simp at hStep
      | dataResult payload =>
        exact Or.inr ⟨ℓDst, σDst, sreq, payload, rfl, rfl, hReqG.1, hReqG.2, rfl⟩

theorem clockTick_requires_seal_and_monotonic {s s' : State}
    {bseal : BoundarySeal} {tNew : Nat}
    (hStep : step s (.lblBoundary (.clockTick bseal tNew)) = some s') :
    verifyBoundarySeal s.cfg.kBnd (.msgClockTick tNew) bseal = true ∧
    tNew > s.mat.clock s.cfg := by
  unfold step at hStep
  dsimp only at hStep
  obtain ⟨hG, _⟩ := ite_some_none_eq_some hStep
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hG
  exact hG

theorem usedReqIds_applyLocal_mono (cfg : Config) (ℓ : LogId) (st : StreamState)
    (ev : CommittedEvent) {reqId : ReqId} (hMem : reqId ∈ st.bnd.usedReqIds) :
    reqId ∈ (applyLocal cfg ℓ st ev).bnd.usedReqIds := by
  unfold applyLocal
  by_cases hNe : (eventStream ev != ℓ) = true
  · simp [hNe, hMem]
  · have hF : (eventStream ev != ℓ) = false := Bool.eq_false_iff.mpr hNe
    simp only [hF, Bool.false_eq_true, ↓reduceIte]
    cases ev <;> simp only <;> try exact hMem
    case evAuthReq _ ch =>
      exact (mem_setInsert ch.reqId reqId st.bnd.usedReqIds).mpr (Or.inr hMem)
    case evAuthObsVerified _ r =>
      cases mapLookup r st.bnd.pendingAuth <;> exact hMem
    case evAuthConsumed _ r =>
      cases mapLookup r st.bnd.pendingAuth <;> exact hMem
    all_goals (repeat (first | exact hMem | split))

theorem usedReqIds_applyGlobal_mono (cfg : Config) (M : MatState)
    (entry : LogId × CommittedEvent) {reqId : ReqId}
    (hMem : reqId ∈ (M.bnd cfg).usedReqIds) :
    reqId ∈ ((applyGlobal cfg M entry).bnd cfg).usedReqIds := by
  rcases entry with ⟨ℓ, ev⟩
  unfold MatState.bnd applyGlobal
  by_cases hEq : bndLog = ℓ
  · subst hEq
    rw [localAt_streamMapSet_self]
    exact usedReqIds_applyLocal_mono cfg bndLog (localAt cfg M bndLog) ev hMem
  · rw [localAt_streamMapSet_ne cfg M.streams hEq]
    exact hMem

theorem usedReqIds_step_mono {s s' : State} {lbl : Label} {reqId : ReqId}
    (hStep : step s lbl = some s') (hMem : reqId ∈ (s.mat.bnd s.cfg).usedReqIds) :
    reqId ∈ (s'.mat.bnd s'.cfg).usedReqIds := by
  have hCfg := step_preserves_cfg hStep
  rw [hCfg]
  obtain ⟨evs, hCommit⟩ := step_eq_commitEvents hStep
  rw [hCommit]
  unfold commitEvents; dsimp only
  suffices ∀ (es : List CommittedEvent) (M : MatState),
      reqId ∈ (M.bnd s.cfg).usedReqIds →
      reqId ∈ (((es.map (fun e => (eventStream e, e))).foldl (applyGlobal s.cfg) M).bnd s.cfg).usedReqIds by
    exact this evs s.mat hMem
  intro es
  induction es with
  | nil => intro M hM; exact hM
  | cons e rest ih =>
    intro M hM
    simp only [List.map_cons, List.foldl_cons]
    exact ih _ (usedReqIds_applyGlobal_mono s.cfg M (eventStream e, e) hM)

theorem usedReqIds_Steps_mono {s s' : State} {trace : List Label} {reqId : ReqId}
    (hSteps : Steps s trace s') (hMem : reqId ∈ (s.mat.bnd s.cfg).usedReqIds) :
    reqId ∈ (s'.mat.bnd s'.cfg).usedReqIds := by
  induction hSteps with
  | nil _ => exact hMem
  | cons hStep _ ih => exact ih (usedReqIds_step_mono hStep hMem)

theorem authInit_inserts_usedReqId {s s' : State}
    {reqId : ReqId} {p : PrincipalId} {dVer : Digest} {iss : IssuerId} {sub : SubjectId}
    {extProof : Sig} {pkEph : PubKey} {sigInit : Sig}
    (hStep : step s (.lblAuthInit reqId p dVer iss sub extProof pkEph sigInit) = some s') :
    reqId ∈ (s'.mat.bnd s'.cfg).usedReqIds := by
  unfold step at hStep; dsimp only at hStep
  obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
  obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
  obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
  split at hStep <;> try contradiction
  obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
  split at hStep <;> try contradiction
  injection hStep with hEq; subst hEq
  unfold commitEvents MatState.bnd applyGlobal; dsimp only [List.map, List.foldl, eventStream]
  rw [localAt_streamMapSet_self]
  unfold applyLocal
  simp only [eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
  exact (mem_setInsert reqId reqId _).mpr (Or.inl rfl)

theorem authInit_replay_rejected_forever {s0 s1 s2 : State} {trace : List Label}
    {reqId : ReqId} {p p2 : PrincipalId} {dVer dVer2 : Digest}
    {iss iss2 : IssuerId} {sub sub2 : SubjectId}
    {extProof extProof2 : Sig} {pkEph pkEph2 : PubKey} {sigInit sigInit2 : Sig}
    (hInit : step s0 (.lblAuthInit reqId p dVer iss sub extProof pkEph sigInit) = some s1)
    (hSteps : Steps s1 trace s2) :
    step s2 (.lblAuthInit reqId p2 dVer2 iss2 sub2 extProof2 pkEph2 sigInit2) = none := by
  have hUsed : reqId ∈ (s2.mat.bnd s2.cfg).usedReqIds :=
    usedReqIds_Steps_mono hSteps (authInit_inserts_usedReqId hInit)
  have hReqU : s2.mat.reqIdUsed s2.cfg reqId = true := by
    unfold MatState.reqIdUsed
    simp [hUsed]
  unfold step; dsimp only
  simp [hReqU]

/- @tracks M25 -> [C1, P6, P7, P13] -/
theorem Safe_UnforgedObservations :
    (∀ s invId reqId prim outcome,
      step s (.lblArtifactOp invId (.mopForgeObservation reqId prim outcome)) = none) ∧
    (∀ s s' lbl,
      (∀ bev, lbl ≠ .lblBoundary bev) →
      step s lbl = some s' →
      ∀ entry ∈ s'.log, IsBoundaryOnlyEvent entry.2 → entry ∈ s.log) ∧
    (∀ s s' bseal reqId prim outcome,
      step s (.lblBoundary (.boundaryObs bseal reqId prim outcome)) = some s' →
      prim ∈ s.cfg.uDep ∧
      verifyBoundarySeal s.cfg.kBnd (.msgBoundaryObs reqId prim outcome) bseal = true ∧
      ((∃ ch,
          mapLookup reqId (s.mat.bnd s.cfg).pendingAuth = some ch ∧
          ch.status = .waitingObs ∧
          ch.uIO = prim ∧
          (outcome = .authFailed ∨
            ∃ dVer iss sub pkEph,
              outcome = .authVerified dVer iss sub pkEph ∧
              dVer = ch.dVer ∧ iss = ch.iss ∧ sub = ch.sub ∧ pkEph = ch.pkEph ∧
              verifySig (s.cfg.extClaimKey iss sub) (.msgExtClaim dVer iss sub pkEph) ch.extProof = true)) ∨
       (∃ ℓDst σDst sreq payload,
          mapLookup reqId (s.mat.bnd s.cfg).pendingAuth = none ∧
          s.mat.findScopeBoundaryReq reqId = some (ℓDst, σDst, sreq) ∧
          sreq.fulfilled = false ∧
          sreq.prim = prim ∧
          outcome = .dataResult payload))) ∧
    (∀ s s' bseal tNew,
      step s (.lblBoundary (.clockTick bseal tNew)) = some s' →
      verifyBoundarySeal s.cfg.kBnd (.msgClockTick tNew) bseal = true ∧
      tNew > s.mat.clock s.cfg) ∧
    (∀ (s0 s1 s2 : State) (trace : List Label) (reqId : ReqId)
       (p p2 : PrincipalId) (dVer dVer2 : Digest) (iss iss2 : IssuerId) (sub sub2 : SubjectId)
       (extProof extProof2 : Sig) (pkEph pkEph2 : PubKey) (sigInit sigInit2 : Sig),
      step s0 (.lblAuthInit reqId p dVer iss sub extProof pkEph sigInit) = some s1 →
      Steps s1 trace s2 →
      step s2 (.lblAuthInit reqId p2 dVer2 iss2 sub2 extProof2 pkEph2 sigInit2) = none) :=
  ⟨mopForgeObservation_eq_none,
   fun _ _ _ => nonBoundary_step_no_boundaryOnly,
   fun _ _ _ _ _ _ => boundaryObs_requires_seal_and_matching_req,
   fun _ _ _ _ => clockTick_requires_seal_and_monotonic,
   fun _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ => authInit_replay_rejected_forever⟩

/-- Helper turning a list of `(PrincipalId × PrivKey × CoreOp)` boot actions into an explicit `List Label`. -/
def buildBootLabels (s0 : State) : List (PrincipalId × PrivKey × CoreOp) → List Label × State
  | [] => ([], s0)
  | (p, sk, op) :: rest =>
    let lbl := Falsify.mkBootLbl s0 p sk op
    let s1 := (step s0 lbl).getD s0
    let (tl, sEnd) := buildBootLabels s1 rest
    (lbl :: tl, sEnd)

def buildH12Trace : List Label :=
  let s0 := initState Falsify.baseConfig
  let artOidc : Artifact :=
    { kind := .verifier, author := Falsify.pM1, reqPrims := [Falsify.uHttpAttest, uBoot],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 1212 }
  let dOidc := artifactDigest artOidc
  let artTool : Artifact :=
    { kind := .operator, author := Falsify.pU2, reqPrims := [uPure],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 1213 }
  let dTool := artifactDigest artTool
  let sPriv2 : ScopeId := ⟨201⟩
  let (tBoot, _) := buildBootLabels s0
    [ (Falsify.pM1, Falsify.skM1Boot, .opStoreArtifact Falsify.v0Exp artOidc)
    , (Falsify.pM1, Falsify.skM1Boot, .opSetOverlay Falsify.v0Exp ⟨1⟩ (.localValue dOidc))
    , (Falsify.pU2, Falsify.skU2Boot, Falsify.mkCreateNodeStandard 20 Falsify.pU2 Falsify.skU2Boot)
    , (Falsify.pU2, Falsify.skU2Boot, .opStoreArtifact sPriv2 artTool)
    , (Falsify.pU2, Falsify.skU2Boot, .opRequestExternalIO ⟨7⟩ sPriv2 Falsify.uByteIngest (.valBytes 7 64))
    , (Falsify.pU2, Falsify.skU2Boot, .opBeginInvoke ⟨12⟩ sPriv2 dTool (CapMask.d0Local sPriv2) 2 [] []) ]
  let bindU1 : List CredRule := [.extClaim (.pinVerifierDigest dOidc) Falsify.issCorp Falsify.subU1]
  let lblEnroll := Label.lblEnrollPrincipal Falsify.pU1 bindU1 Falsify.pkU1Rec
    ⟨Falsify.skU1Rec, .msgEnroll Falsify.pU1 bindU1 Falsify.pkU1Rec⟩ none
  let pkEph := Falsify.pkOf 799
  let skEph := Falsify.skOf 799
  let lblAuth := Label.lblAuthInit ⟨8⟩ Falsify.pU1 dOidc Falsify.issCorp Falsify.subU1
    ⟨Falsify.skIdpU1, .msgExtClaim dOidc Falsify.issCorp Falsify.subU1 pkEph⟩ pkEph
    ⟨skEph, .msgAuthInit ⟨8⟩ Falsify.pU1 dOidc Falsify.issCorp Falsify.subU1 pkEph⟩
  let lblObs7 := Falsify.mkObsLbl Falsify.kBndKey ⟨7⟩ Falsify.uByteIngest (.dataResult (.valNat 4242))
  let lblObs8 := Falsify.mkObsLbl Falsify.kBndKey ⟨8⟩ Falsify.uHttpAttest
    (.authVerified dOidc Falsify.issCorp Falsify.subU1 pkEph)
  let lblTick := Falsify.mkTickLbl Falsify.kBndKey 15
  tBoot ++ [lblEnroll, lblAuth, lblObs7, lblObs8, lblTick]

def verifyH12Post (sLive : State) : Bool :=
  (sLive.mat.clock sLive.cfg == 15) &&
  (step sLive (Falsify.mkObsLbl Falsify.kBndKey ⟨7⟩ Falsify.uByteIngest (.dataResult (.valNat 4242)))).isNone &&
  (step sLive (.lblArtifactOp ⟨12⟩ (.mopForgeObservation ⟨7⟩ Falsify.uByteIngest (.dataResult (.valNat 0))))).isNone &&
  (materialize sLive.cfg sLive.log == sLive.mat)

theorem h12Trace_exec_ok :
    (match runTrace (initState Falsify.baseConfig) buildH12Trace with
     | some sLive => verifyH12Post sLive
     | none => false) = true := by decide

theorem baseConfig_valid_true : Falsify.baseConfig.valid = true := by decide

/- @tracks M25 -> [C1, P6, P7, P13] -/
theorem Reach_AttestedObservationFold :
    ∃ (trace : List Label) (sLive : State),
      Steps (initState Falsify.baseConfig) trace sLive ∧
      Reachable Falsify.baseConfig sLive ∧
      sLive.mat.clock sLive.cfg = 15 ∧
      step sLive (Falsify.mkObsLbl Falsify.kBndKey ⟨7⟩ Falsify.uByteIngest (.dataResult (.valNat 4242))) = none ∧
      step sLive (.lblArtifactOp ⟨12⟩ (.mopForgeObservation ⟨7⟩ Falsify.uByteIngest (.dataResult (.valNat 0)))) = none ∧
      (∀ ℓ : LogId, localAt Falsify.baseConfig sLive.mat ℓ =
        foldLocal Falsify.baseConfig ℓ (projectStream ℓ sLive.log)) := by
  have hOk := h12Trace_exec_ok
  cases hRun : runTrace (initState Falsify.baseConfig) buildH12Trace with
  | none => rw [hRun] at hOk; cases hOk
  | some sLive =>
    rw [hRun] at hOk
    have hSteps : Steps (initState Falsify.baseConfig) buildH12Trace sLive := runTrace_to_Steps hRun
    have hReach : Reachable Falsify.baseConfig sLive := ⟨baseConfig_valid_true, buildH12Trace, hSteps⟩
    unfold verifyH12Post at hOk
    simp only [Bool.and_eq_true, beq_iff_eq, Option.isNone_iff_eq_none] at hOk
    refine ⟨buildH12Trace, sLive, hSteps, hReach, hOk.1.1.1, hOk.1.1.2, hOk.1.2, ?_⟩
    exact (Safe_ReplayDeterminism_Reachable Falsify.baseConfig sLive hReach).2.2

/-! ===========================================================================
    `M35` · `Thm 11`: Unified Well-Founded Automated Quiescence & Hop Clamping
    =========================================================================== -/

/- @tracks M35 -> [C1, C2, C3, P6, P8, P11, P20, P21, P27, P28, P29] -/
def AutoStep (s s' : State) : Prop :=
  ∃ lbl : Label, isAutoLabel lbl = true ∧ step s lbl = some s'

/- @tracks M35 -> [C1, C2, C3, P6, P8, P11, P20, P21, P27, P28, P29] -/
def RevAutoStep (s' s : State) : Prop :=
  AutoStep s s'

def eventFuelMint : CommittedEvent → Nat
  | .evAddAgentFuel _ _ delta => delta
  | .evOpenFrame _ _ ctx => ctx.frameFuel
  | .evInitScope _ _ sst => sumFramesFuel sst.invFrames
  | _ => 0

theorem bumpScopeEpoch_invFrames (sst : ScopeLocalState) :
    (bumpScopeEpoch sst).invFrames = sst.invFrames := by
  unfold bumpScopeEpoch
  by_cases hR : sst.role == .exp <;> simp [hR]

private theorem applyPolicyPatch_invFrames (sst : ScopeLocalState) (patch : PolicyPatch) :
    (applyPolicyPatch sst patch).invFrames = sst.invFrames := by
  unfold applyPolicyPatch
  rw [bumpScopeEpoch_invFrames]
  cases patch with
  | setVis newVisRaw _ =>
    dsimp only
    cases newVisRaw.norm.extraReaders <;> rfl
  | revokeAclGrant grantee =>
    dsimp only
    cases mapLookup grantee sst.aclGrants <;> rfl
  | _ => rfl

theorem streamFuel_applyLocal_le (cfg : Config) (ℓ : LogId) (st : StreamState) (ev : CommittedEvent) :
    streamFuel (applyLocal cfg ℓ st ev) ≤ streamFuel st + eventFuelMint ev := by
  unfold applyLocal
  by_cases hNe : (eventStream ev != ℓ) = true
  · simp only [hNe, ↓reduceIte]; omega
  · have hF : (eventStream ev != ℓ) = false := Bool.eq_false_iff.mpr hNe
    simp only [hF, Bool.false_eq_true, ↓reduceIte]
    have hScopeSameFrames : ∀ (σ : ScopeId) (sst sst1 : ScopeLocalState),
        mapLookup σ st.scopes = some sst →
        sst1.invFrames = sst.invFrames →
        streamFuel { st with scopes := mapSet σ sst1 st.scopes } ≤ streamFuel st := by
      intro σ sst sst1 hLook hInv
      simp only [streamFuel, sumScopesFrameFuel_set, hInv]
      have hLe := sumScopesFrameFuel_lookup_erase σ sst st.scopes hLook
      omega
    have hAgentSameFuel : ∀ (a : AgentId) (ast ast1 : AgentLocalState),
        mapLookup a st.agents = some ast →
        ast1.agentFuel = ast.agentFuel →
        streamFuel { st with agents := mapSet a ast1 st.agents } ≤ streamFuel st := by
      intro a ast ast1 hLook hFuelEq
      simp only [streamFuel, sumAgentsFuel_set, hFuelEq]
      have hLe := sumAgentsFuel_lookup_erase a ast st.agents hLook
      omega
    cases ev with
    | evClockTick _ _ => simp [streamFuel, eventFuelMint]
    | evBndEnroll _ _ => simp [streamFuel, eventFuelMint]
    | evBndSetEnrollPolicy _ _ => simp [streamFuel, eventFuelMint]
    | evAuthReq _ _ => simp [streamFuel, eventFuelMint]
    | evAuthObsVerified _ reqId =>
      cases hC : mapLookup reqId st.bnd.pendingAuth <;> simp [hC, streamFuel, eventFuelMint]
    | evAuthObsFailed _ _ => simp [streamFuel, eventFuelMint]
    | evAuthConsumed _ reqId =>
      cases hC : mapLookup reqId st.bnd.pendingAuth <;> simp [hC, streamFuel, eventFuelMint]
    | evInitPrincipal _ _ _ _ => simp [streamFuel, eventFuelMint]
    | evIncPrinNonce _ p => cases hC : mapLookup p st.prins <;> simp [hC, streamFuel, eventFuelMint]
    | evUpdateAuthBinding _ p _ => cases hC : mapLookup p st.prins <;> simp [hC, streamFuel, eventFuelMint]
    | evRecoverPrincipal _ p _ _ => cases hC : mapLookup p st.prins <;> simp [hC, streamFuel, eventFuelMint]
    | evSessionMinted _ p _ _ => cases hC : mapLookup p st.prins <;> simp [hC, streamFuel, eventFuelMint]
    | evRegisterAgent _ a _ =>
      simp only [streamFuel, sumAgentsFuel_set, Nat.zero_add, eventFuelMint, Nat.add_zero]
      have hLe := sumAgentsFuel_erase_le a st.agents
      omega
    | evIncAgentNonce _ a =>
      cases hA : mapLookup a st.agents with
      | none => simp [hA, eventFuelMint]
      | some ast =>
        simp only [hA, eventFuelMint, Nat.add_zero]
        exact hAgentSameFuel a ast _ hA rfl
    | evAddAgentFuel _ a delta =>
      cases hA : mapLookup a st.agents with
      | none => simp [hA, eventFuelMint]
      | some ast =>
        simp only [hA, streamFuel, sumAgentsFuel_set, eventFuelMint]
        have hLe := sumAgentsFuel_lookup_erase a ast st.agents hA
        omega
    | evSpendAgentFuel _ a cost =>
      cases hA : mapLookup a st.agents with
      | none => simp [hA, eventFuelMint]
      | some ast =>
        simp only [hA, streamFuel, sumAgentsFuel_set, eventFuelMint, Nat.add_zero]
        have hLe := sumAgentsFuel_lookup_erase a ast st.agents hA
        omega
    | evLinkCoreCreated _ delegatee _ =>
      cases delegatee with
      | root p => cases hC : mapLookup p st.prins <;> simp [hC, streamFuel, eventFuelMint]
      | agent a =>
        cases hA : mapLookup a st.agents with
        | none => simp [hA, eventFuelMint]
        | some ast =>
          simp only [hA, eventFuelMint, Nat.add_zero]
          exact hAgentSameFuel a ast _ hA rfl
    | evLinkTriggerInc _ delegatee linkId =>
      cases delegatee with
      | root p =>
        cases hP : mapLookup p st.prins with
        | none => simp [hP, eventFuelMint]
        | some pst => cases hC : mapLookup linkId pst.heldLinks <;> simp [hP, hC, streamFuel, eventFuelMint]
      | agent a =>
        cases hA : mapLookup a st.agents with
        | none => simp [hA, eventFuelMint]
        | some ast =>
          cases hL : mapLookup linkId ast.heldLinks with
          | none => simp [hA, hL, eventFuelMint]
          | some _ =>
            simp only [hA, hL, eventFuelMint, Nat.add_zero]
            exact hAgentSameFuel a ast _ hA rfl
    | evLinkGlobalRevoked _ delegatee linkId =>
      cases delegatee with
      | root p =>
        cases hP : mapLookup p st.prins with
        | none => simp [hP, eventFuelMint]
        | some pst => cases hC : mapLookup linkId pst.heldLinks <;> simp [hP, hC, streamFuel, eventFuelMint]
      | agent a =>
        cases hA : mapLookup a st.agents with
        | none => simp [hA, eventFuelMint]
        | some ast =>
          cases hL : mapLookup linkId ast.heldLinks with
          | none => simp [hA, hL, eventFuelMint]
          | some _ =>
            simp only [hA, hL, eventFuelMint, Nat.add_zero]
            exact hAgentSameFuel a ast _ hA rfl
    | evInitNode _ _ _ => simp [streamFuel, eventFuelMint]
    | evIncRecoveryEpoch _ v => cases hC : mapLookup v st.nodes <;> simp [hC, streamFuel, eventFuelMint]
    | evRotateAnchors _ v _ => cases hC : mapLookup v st.nodes <;> simp [hC, streamFuel, eventFuelMint]
    | evInitScope _ σ sst =>
      simp only [streamFuel, sumScopesFrameFuel_set, eventFuelMint]
      have hLe := sumScopesFrameFuel_erase_le σ st.scopes
      omega
    | evRecoverScope _ σ newAdmins resetVis =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        apply hScopeSameFrames σ sst _ hS
        rw [bumpScopeEpoch_invFrames]
        cases resetVis <;> rfl
    | evDataWrite _ σ _ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS (bumpScopeEpoch_invFrames _)
    | evStoreArtifact _ σ _ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS (bumpScopeEpoch_invFrames _)
    | evSetOverlay _ σ _ _ art? =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        apply hScopeSameFrames σ sst _ hS
        cases art? <;> exact bumpScopeEpoch_invFrames _
    | evUnoverride _ σ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS (bumpScopeEpoch_invFrames _)
    | evPublishChannel _ σ _ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS (bumpScopeEpoch_invFrames _)
    | evSetDeps _ σ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS (bumpScopeEpoch_invFrames _)
    | evManagePolicy _ σ patch =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS (applyPolicyPatch_invFrames sst patch)
    | evScopeLinkSlice _ σ _ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS rfl
    | evScopeLinkRevoke _ σ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS rfl
    | evInboundSubmitted _ σ _ _ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS (bumpScopeEpoch_invFrames _)
    | evInboundClarified _ σ qs rid _ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        cases hI : mapLookup (qs, rid) sst.inbox with
        | none => simp [hS, hI, eventFuelMint]
        | some _ =>
          simp only [hS, hI, eventFuelMint, Nat.add_zero]
          exact hScopeSameFrames σ sst _ hS (bumpScopeEpoch_invFrames _)
    | evInboundTriaged _ σ qs rid _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        cases hI : mapLookup (qs, rid) sst.inbox with
        | none => simp [hS, hI, eventFuelMint]
        | some _ =>
          simp only [hS, hI, eventFuelMint, Nat.add_zero]
          exact hScopeSameFrames σ sst _ hS (bumpScopeEpoch_invFrames _)
    | evProposePromo _ σ _ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS rfl
    | evRecordPromoCheck _ σ pid _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        cases hP : mapLookup pid sst.proposals with
        | none => simp [hS, hP, eventFuelMint]
        | some _ =>
          simp only [hS, hP, eventFuelMint, Nat.add_zero]
          exact hScopeSameFrames σ sst _ hS rfl
    | evApprovePromo _ σ pid _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        cases hP : mapLookup pid sst.proposals with
        | none => simp [hS, hP, eventFuelMint]
        | some _ =>
          simp only [hS, hP, eventFuelMint, Nat.add_zero]
          exact hScopeSameFrames σ sst _ hS rfl
    | evCommitPromo _ σ _ _ _ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS (bumpScopeEpoch_invFrames _)
    | evSubscribeWatch _ σ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS rfl
    | evUnsubscribeWatch _ σ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS rfl
    | evWatchEmitted _ σ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS rfl
    | evWatchConsumed _ σ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS rfl
    | evOpenFrame _ σ ctx =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, streamFuel, sumScopesFrameFuel_set, sumFramesFuel_set, eventFuelMint]
        have h1 := sumFramesFuel_erase_le ctx.invId sst.invFrames
        have h2 := sumScopesFrameFuel_lookup_erase σ sst st.scopes hS
        omega
    | evFrameStep _ σ iid _ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        cases hF : mapLookup iid sst.invFrames with
        | none => simp [hS, hF, eventFuelMint]
        | some ctx =>
          simp only [hS, hF, streamFuel, sumScopesFrameFuel_set, sumFramesFuel_set,
            eventFuelMint, Nat.add_zero]
          have h1 := sumFramesFuel_lookup_erase iid ctx sst.invFrames hF
          have h2 := sumScopesFrameFuel_lookup_erase σ sst st.scopes hS
          omega
    | evCloseFrame _ σ iid =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, streamFuel, sumScopesFrameFuel_set, eventFuelMint, Nat.add_zero]
        have h1 := sumFramesFuel_erase_le iid sst.invFrames
        have h2 := sumScopesFrameFuel_lookup_erase σ sst st.scopes hS
        omega
    | evScopeBoundaryReq _ σ _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        simp only [hS, eventFuelMint, Nat.add_zero]
        exact hScopeSameFrames σ sst _ hS rfl
    | evScopeBoundaryObs _ σ rid _ =>
      cases hS : mapLookup σ st.scopes with
      | none => simp [hS, eventFuelMint]
      | some sst =>
        cases hB : mapLookup rid sst.boundaryReqs with
        | none => simp [hS, hB, eventFuelMint]
        | some _ =>
          simp only [hS, hB, eventFuelMint, Nat.add_zero]
          exact hScopeSameFrames σ sst _ hS (bumpScopeEpoch_invFrames _)

theorem eFuel_applyGlobal_le (cfg : Config) (M : MatState) (ev : CommittedEvent) :
    eFuel (applyGlobal cfg M (eventStream ev, ev)) ≤ eFuel M + eventFuelMint ev := by
  let ℓ := eventStream ev
  have hEq : eFuel (applyGlobal cfg M (ℓ, ev)) =
      streamFuel (applyLocal cfg ℓ (localAt cfg M ℓ) ev) +
      sumStreamsFuel (mapErase ℓ M.streams) := by
    unfold eFuel applyGlobal
    exact sumStreamsFuel_streamMapSet ℓ _ M.streams
  rw [hEq]
  have h1 := streamFuel_applyLocal_le cfg ℓ (localAt cfg M ℓ) ev
  have h2 := streamFuel_localAt_le_erase cfg M ℓ
  omega

def sumFuelMint : List CommittedEvent → Nat
  | [] => 0
  | ev :: rest => eventFuelMint ev + sumFuelMint rest

@[simp]
theorem sumFuelMint_append (l1 l2 : List CommittedEvent) :
    sumFuelMint (l1 ++ l2) = sumFuelMint l1 + sumFuelMint l2 := by
  induction l1 with
  | nil => simp [sumFuelMint]
  | cons hd tl ih => simp only [List.cons_append, sumFuelMint, ih]; omega

theorem eFuel_foldEvents_le (cfg : Config) (M : MatState) (evs : List CommittedEvent) :
    eFuel ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M) ≤
      eFuel M + sumFuelMint evs := by
  induction evs generalizing M with
  | nil => simp [sumFuelMint]
  | cons ev rest ih =>
    simp only [List.map_cons, List.foldl_cons, sumFuelMint]
    have h1 := eFuel_applyGlobal_le cfg M ev
    have h2 := ih (applyGlobal cfg M (eventStream ev, ev))
    omega

theorem sumFuelMint_emitWatchEvents_zero (cfg : Config) (M : MatState)
    (σSrc : ScopeId) (kSrc : SymbolKey) (eWrite : Nat) (origin : HopOrigin) :
    sumFuelMint (emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin) = 0 := by
  have hAll : ∀ ev ∈ emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin, eventFuelMint ev = 0 := by
    intro ev hMem
    obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, rfl⟩ := mem_emitWatchEventsForWrite hMem
    rfl
  generalize emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin = ws at hAll
  induction ws with
  | nil => rfl
  | cons hd tl ih =>
    simp only [sumFuelMint]
    rw [hAll hd (List.Mem.head tl), ih (fun e he => hAll e (List.Mem.tail _ he))]

theorem sumFuelMint_foldCreateDelegationSlices_zero {cfg : Config} {M : MatState} {caller : ActorId}
    {capAtScope : ScopeId → Option CapMask} {reactiveTaint? : Option ScopeId}
    {linkId : DelegationId} {entries : List (ScopeId × (CapMask × GrantHistoryMode))}
    {sliceEvs : List CommittedEvent} {domScopes : List ScopeId}
    (h : foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId entries =
      some (sliceEvs, domScopes)) :
    sumFuelMint sliceEvs = 0 := by
  induction entries generalizing sliceEvs domScopes with
  | nil =>
    simp [foldCreateDelegationSlices] at h
    rcases h with ⟨rfl, _⟩; rfl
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
          obtain ⟨_, h⟩ := ite_some_none_eq_some h
          injection h with hP; injection hP with h1 _; subst h1
          simp only [sumFuelMint, eventFuelMint, Nat.zero_add]
          exact ih hRec

theorem execCoreOp_agent_fuelMint_le_extra {s : State} {caller : ActorId} {rootPrin : PrincipalId}
    {chain? : Option (List DelegationId)} {capAtScope : ScopeId → Option CapMask}
    {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {op : CoreOp} {evs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s caller rootPrin chain? capAtScope false scopeRecNode?
      reactiveTaint? hopOrigin op = some (evs, extra)) :
    sumFuelMint evs ≤ extra := by
  cases op with
  | opUpdateAuthBinding _ => unfold execCoreOp at hExec; simp at hExec
  | opRecoverPrincipal _ _ => unfold execCoreOp at hExec; simp at hExec
  | opRegisterAgent _ _ => unfold execCoreOp at hExec; simp at hExec
  | opAllocateFuel _ _ => unfold execCoreOp at hExec; simp at hExec
  | opCreateNode _ _ _ _ _ _ _ _ _ _ => unfold execCoreOp at hExec; simp at hExec
  | opRevokeDelegation _ _ => unfold execCoreOp at hExec; simp at hExec
  | opClarifyInbound _ _ _ _ _ => unfold execCoreOp at hExec; simp at hExec
  | opApprovePromotion _ _ _ => unfold execCoreOp at hExec; simp at hExec
  | opSplitFuelToSubAgent _ fSub =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases caller with
    | root _ => simp at hExec
    | agent _ =>
      dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs hEx; subst hEvs hEx
      simp [sumFuelMint, eventFuelMint]
  | opBeginInvoke _ σHost dArt _ fAlloc _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSc : s.mat.scopeState σHost with
    | none => rw [hSc] at hExec; simp at hExec
    | some _ =>
      cases hCC : capAtScope σHost with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        cases hArt : lookupReadableArtifact s.cfg s.mat caller chain? dArt with
        | none => rw [hSc, hCC, hArt] at hExec; simp at hExec
        | some _ =>
          rw [hSc, hCC, hArt] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs hEx; subst hEvs hEx
          simp [sumFuelMint, eventFuelMint]
  | opRotateRecoveryAnchors v _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNV : s.mat.nodeState v with
    | none => rw [hNV] at hExec; simp at hExec
    | some nst =>
      rw [hNV] at hExec; dsimp only at hExec
      cases hCC : capAtScope nst.expScope with
      | none => rw [hCC] at hExec; simp at hExec
      | some _ =>
        rw [hCC] at hExec; dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        simp [sumFuelMint, eventFuelMint]
  | opRecoverNode v _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNV : s.mat.nodeState v with
    | none => rw [hNV] at hExec; simp at hExec
    | some nst =>
      rw [hNV] at hExec; dsimp only at hExec
      cases h1 : s.mat.scopeState nst.privScope with
      | none => rw [h1] at hExec; simp at hExec
      | some _ =>
        cases h2 : s.mat.scopeState nst.expScope with
        | none => rw [h1, h2] at hExec; simp at hExec
        | some _ =>
          cases h3 : s.mat.scopeState nst.inbScope with
          | none => rw [h1, h2, h3] at hExec; simp at hExec
          | some _ =>
            rw [h1, h2, h3] at hExec; dsimp only at hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            simp [sumFuelMint, eventFuelMint]
  | opWriteData σ _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => rw [hSc] at hExec; simp at hExec
    | some _ =>
      cases hCC : capAtScope σ with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        rw [hSc, hCC] at hExec; dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        simp [sumFuelMint, eventFuelMint, sumFuelMint_emitWatchEvents_zero]
  | opStoreArtifact σ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => rw [hSc] at hExec; simp at hExec
    | some _ =>
      cases hCC : capAtScope σ with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        rw [hSc, hCC] at hExec; dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        simp [sumFuelMint, eventFuelMint]
  | opSetOverlay σ _ cell =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => rw [hSc] at hExec; simp at hExec
    | some _ =>
      cases hCC : capAtScope σ with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        rw [hSc, hCC] at hExec; dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        cases cell with
        | inherit =>
          dsimp only at hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          simp [sumFuelMint, eventFuelMint, sumFuelMint_emitWatchEvents_zero]
        | suppress =>
          dsimp only at hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          simp [sumFuelMint, eventFuelMint, sumFuelMint_emitWatchEvents_zero]
        | localValue d =>
          dsimp only at hExec
          cases hArt : lookupReadableArtifact s.cfg s.mat caller chain? d with
          | none => rw [hArt] at hExec; simp at hExec
          | some _ =>
            rw [hArt] at hExec; dsimp only at hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            simp [sumFuelMint, eventFuelMint, sumFuelMint_emitWatchEvents_zero]
  | opUnoverride σ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => rw [hSc] at hExec; simp at hExec
    | some _ =>
      cases hCC : capAtScope σ with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        rw [hSc, hCC] at hExec; dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        simp [sumFuelMint, eventFuelMint, sumFuelMint_emitWatchEvents_zero]
  | opPublishChannel v _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hNV : s.mat.nodeState v with
    | none => rw [hNV] at hExec; simp at hExec
    | some nst =>
      rw [hNV] at hExec; dsimp only at hExec
      cases hSc : s.mat.scopeState nst.expScope with
      | none => rw [hSc] at hExec; simp at hExec
      | some _ =>
        cases hCC : capAtScope nst.expScope with
        | none => rw [hSc, hCC] at hExec; simp at hExec
        | some _ =>
          rw [hSc, hCC] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          simp [sumFuelMint, eventFuelMint]
  | opSetDeps v _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hNV : s.mat.nodeState v with
    | none => rw [hNV] at hExec; simp at hExec
    | some nst =>
      rw [hNV] at hExec; dsimp only at hExec
      cases hSc : s.mat.scopeState nst.expScope with
      | none => rw [hSc] at hExec; simp at hExec
      | some _ =>
        cases hCC : capAtScope nst.expScope with
        | none => rw [hSc, hCC] at hExec; simp at hExec
        | some _ =>
          rw [hSc, hCC] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          simp [sumFuelMint, eventFuelMint]
  | opManagePolicy σ patch =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => rw [hSc] at hExec; simp at hExec
    | some _ =>
      cases hCC : capAtScope σ with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        rw [hSc, hCC] at hExec; dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        cases patch with
        | setEnrollPolicy _ =>
          dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          simp [sumFuelMint, eventFuelMint]
        | setCascadeSteps _ =>
          dsimp only at hExec
          split at hExec <;> try contradiction
          split at hExec <;> try contradiction
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          simp [sumFuelMint, eventFuelMint]
        | _ =>
          dsimp only at hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          simp [sumFuelMint, eventFuelMint]
  | opCreateDelegation spec =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSlices : foldCreateDelegationSlices s.cfg s.mat caller capAtScope reactiveTaint? spec.id spec.scopeCapMap with
    | none => rw [hSlices] at hExec; simp at hExec
    | some pair =>
      rcases pair with ⟨sliceEvs, _⟩
      rw [hSlices] at hExec; dsimp only at hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      simp [sumFuelMint, eventFuelMint, sumFuelMint_foldCreateDelegationSlices_zero hSlices]
  | opEndInvoke invId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hOF : s.mat.findOpenFrame invId with
    | none => rw [hOF] at hExec; simp at hExec
    | some triple =>
      rcases triple with ⟨_, _, _⟩
      rw [hOF] at hExec; dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      simp [sumFuelMint, eventFuelMint]
  | opRequestExternalIO _ σDst _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSc : s.mat.scopeState σDst with
    | none => rw [hSc] at hExec; simp at hExec
    | some _ =>
      cases hCC : capAtScope σDst with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        rw [hSc, hCC] at hExec; dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        simp [sumFuelMint, eventFuelMint]
  | opSubmitInbound vTgt _ _ _ _ _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => rw [hNT] at hExec; simp at hExec
    | some nstTgt =>
      rw [hNT] at hExec; dsimp only at hExec
      cases hSc : s.mat.scopeState nstTgt.inbScope with
      | none => rw [hSc] at hExec; simp at hExec
      | some _ =>
        rw [hSc] at hExec
        split at hExec <;> try contradiction
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        simp [sumFuelMint, eventFuelMint]
  | opForwardInbound vMid _ _ vUp _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hM1 : s.mat.nodeState vMid with
    | none => rw [hM1] at hExec; simp at hExec
    | some nstMid =>
      cases hM2 : s.mat.nodeState vUp with
      | none => rw [hM1, hM2] at hExec; simp at hExec
      | some nstUp =>
        rw [hM1, hM2] at hExec; dsimp only at hExec
        cases hS1 : s.mat.scopeState nstMid.inbScope with
        | none => rw [hS1] at hExec; simp at hExec
        | some _ =>
          cases hS2 : s.mat.scopeState nstMid.expScope with
          | none => rw [hS1, hS2] at hExec; simp at hExec
          | some _ =>
            cases hS3 : s.mat.scopeState nstUp.inbScope with
            | none => rw [hS1, hS2, hS3] at hExec; simp at hExec
            | some _ =>
              cases hC1 : capAtScope nstMid.inbScope with
              | none => rw [hS1, hS2, hS3, hC1] at hExec; simp at hExec
              | some _ =>
                rw [hS1, hS2, hS3, hC1] at hExec; dsimp only at hExec
                split at hExec <;> try contradiction
                obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
                obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
                obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
                injection hExec with hP; injection hP with hEvs _; subst hEvs
                simp [sumFuelMint, eventFuelMint]
  | opTriageInbound vTgt pQSender reqId _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => rw [hNT] at hExec; simp at hExec
    | some nstTgt =>
      rw [hNT] at hExec; dsimp only at hExec
      cases hSc : s.mat.scopeState nstTgt.inbScope with
      | none => rw [hSc] at hExec; simp at hExec
      | some sstInb =>
        cases hCC : capAtScope nstTgt.inbScope with
        | none => rw [hSc, hCC] at hExec; simp at hExec
        | some _ =>
          rw [hSc, hCC] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
          cases hInb : mapLookup (pQSender, reqId) sstInb.inbox with
          | none => rw [hInb] at hExec; simp at hExec
          | some _ =>
            rw [hInb] at hExec; dsimp only at hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            simp [sumFuelMint, eventFuelMint, sumFuelMint_emitWatchEvents_zero]
  | opProposePromotion vTgt _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => rw [hNT] at hExec; simp at hExec
    | some nstTgt =>
      rw [hNT] at hExec; dsimp only at hExec
      cases hS1 : s.mat.scopeState nstTgt.expScope with
      | none => rw [hS1] at hExec; simp at hExec
      | some _ =>
        cases hC1 : capAtScope nstTgt.inbScope with
        | none => rw [hS1, hC1] at hExec; simp at hExec
        | some _ =>
          rw [hS1, hC1] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          simp [sumFuelMint, eventFuelMint]
  | opRecordPromoCheck vTgt propId _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => rw [hNT] at hExec; simp at hExec
    | some nstTgt =>
      rw [hNT] at hExec; dsimp only at hExec
      cases hSc : s.mat.scopeState nstTgt.expScope with
      | none => rw [hSc] at hExec; simp at hExec
      | some sstExp =>
        cases hCC : capAtScope nstTgt.expScope with
        | none => rw [hSc, hCC] at hExec; simp at hExec
        | some _ =>
          rw [hSc, hCC] at hExec; dsimp only at hExec
          cases hPr : mapLookup propId sstExp.proposals with
          | none => rw [hPr] at hExec; simp at hExec
          | some _ =>
            rw [hPr] at hExec; dsimp only at hExec
            obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            simp [sumFuelMint, eventFuelMint]
  | opCommitPromotion vTgt propId payloads =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => rw [hNT] at hExec; simp at hExec
    | some nstTgt =>
      rw [hNT] at hExec; dsimp only at hExec
      cases hSc : s.mat.scopeState nstTgt.expScope with
      | none => rw [hSc] at hExec; simp at hExec
      | some sstExp =>
        cases hCC : capAtScope nstTgt.expScope with
        | none => rw [hSc, hCC] at hExec; simp at hExec
        | some _ =>
          rw [hSc, hCC] at hExec; dsimp only at hExec
          cases hPr : mapLookup propId sstExp.proposals with
          | none => rw [hPr] at hExec; simp at hExec
          | some prop =>
            rw [hPr] at hExec; dsimp only at hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            cases hTC : transClosure s.cfg s.mat vTgt caller chain? prop.bundle payloads with
            | none => rw [hTC] at hExec; simp at hExec
            | some pair =>
              rcases pair with ⟨_, _⟩
              rw [hTC] at hExec; dsimp only at hExec
              injection hExec with hP; injection hP with hEvs _; subst hEvs
              simp only [sumFuelMint, eventFuelMint, Nat.zero_add]
              have hFlatZero : ∀ bs : List (SymbolKey × Digest),
                  sumFuelMint (bs.flatMap fun (kB, _) =>
                    emitWatchEventsForWrite s.cfg s.mat nstTgt.expScope kB (sstExp.scopeEpoch + 1) hopOrigin) = 0 := by
                intro bs
                induction bs with
                | nil => rfl
                | cons b rest ih =>
                  rcases b with ⟨kB, _⟩
                  simp [List.flatMap_cons, sumFuelMint_append, sumFuelMint_emitWatchEvents_zero, ih]
              rw [hFlatZero]; omega
  | opSubscribeWatch _ _ vWatch _ σSrc _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNW : s.mat.nodeState vWatch with
    | none => rw [hNW] at hExec; simp at hExec
    | some nstWatch =>
      cases hSc : s.mat.scopeState σSrc with
      | none => rw [hNW, hSc] at hExec; simp at hExec
      | some _ =>
        rw [hNW, hSc] at hExec; dsimp only at hExec
        cases hCC : capAtScope nstWatch.privScope with
        | none => rw [hCC] at hExec; simp at hExec
        | some _ =>
          rw [hCC] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          simp [sumFuelMint, eventFuelMint]
  | opUnsubscribeWatch σSrc subId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSc : s.mat.scopeState σSrc with
    | none => rw [hSc] at hExec; simp at hExec
    | some sstSrc =>
      cases hCC : capAtScope σSrc with
      | none => rw [hSc, hCC] at hExec; simp at hExec
      | some _ =>
        rw [hSc, hCC] at hExec; dsimp only at hExec
        cases hSub : mapLookup subId sstSrc.watchSubs with
        | none => rw [hSub] at hExec; simp at hExec
        | some _ =>
          rw [hSub] at hExec; dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          simp [sumFuelMint, eventFuelMint]

theorem eFuel_incNonce_spendFuel_le (cfg : Config) (M : MatState)
    (a : AgentId) (stAg : StreamState) (ast : AgentLocalState) (cost : Nat)
    (hStA : mapLookup (agentLog a) M.streams = some stAg)
    (hAst : mapLookup a stAg.agents = some ast)
    (hCost : cost ≤ ast.agentFuel) :
    let M1 := applyGlobal cfg M (agentLog a, .evIncAgentNonce (agentLog a) a)
    let M2 := applyGlobal cfg M1 (agentLog a, .evSpendAgentFuel (agentLog a) a cost)
    eFuel M2 + cost ≤ eFuel M := by
  intro M1 M2
  have hM1L : mapLookup (agentLog a) M1.streams =
      some { stAg with agents := mapSet a { ast with agentNonce := ast.agentNonce + 1 } stAg.agents } := by
    dsimp only [M1, applyGlobal, localAt]
    rw [hStA]
    dsimp only [applyLocal, eventStream]
    simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte, hAst]
    exact mapLookup_streamMapSet_self _ _ _
  have hM1Fuel : eFuel M1 ≤ eFuel M := by
    have h := eFuel_applyGlobal_le cfg M (.evIncAgentNonce (agentLog a) a)
    simp only [eventStream, eventFuelMint, Nat.add_zero] at h
    exact h
  let stAg1 : StreamState :=
    { stAg with agents := mapSet a { ast with agentNonce := ast.agentNonce + 1 } stAg.agents }
  let ast1 : AgentLocalState := { ast with agentNonce := ast.agentNonce + 1 }
  have hAst1 : mapLookup a stAg1.agents = some ast1 :=
    mapLookup_set_self a ast1 stAg.agents
  have hM2Eq : eFuel M2 =
      streamFuel (applyLocal cfg (agentLog a) (localAt cfg M1 (agentLog a))
        (.evSpendAgentFuel (agentLog a) a cost)) +
      sumStreamsFuel (mapErase (agentLog a) M1.streams) := by
    dsimp only [M2]
    unfold eFuel applyGlobal
    exact sumStreamsFuel_streamMapSet _ _ _
  have hLoc1 : localAt cfg M1 (agentLog a) = stAg1 := by
    unfold localAt; rw [hM1L]
  rw [hLoc1] at hM2Eq
  have hApp2 : applyLocal cfg (agentLog a) stAg1 (.evSpendAgentFuel (agentLog a) a cost) =
      { stAg1 with agents := mapSet a { ast1 with agentFuel := ast1.agentFuel - cost } stAg1.agents } := by
    unfold applyLocal
    simp [eventStream, hAst1]
  rw [hApp2] at hM2Eq
  have hSF2 : streamFuel { stAg1 with agents := mapSet a { ast1 with agentFuel := ast1.agentFuel - cost } stAg1.agents } + cost ≤
      streamFuel stAg1 := by
    simp only [streamFuel, sumAgentsFuel_set]
    have hA1 := sumAgentsFuel_lookup_erase a ast1 stAg1.agents hAst1
    have hFuel1 : ast1.agentFuel = ast.agentFuel := rfl
    omega
  have hS1 : sumStreamsFuel (mapErase (agentLog a) M1.streams) + streamFuel stAg1 ≤ eFuel M1 :=
    sumStreamsFuel_lookup_erase (agentLog a) stAg1 M1.streams hM1L
  omega

theorem eFuel_frameStep_le (cfg : Config) (M : MatState)
    (ℓHost : LogId) (stHost : StreamState) (σHost : ScopeId) (sstHost : ScopeLocalState)
    (invId : InvId) (ctx : InvCtx) (newBuf : List (RegId × Value)) (newTaints : List ScopeId)
    (hLH : mapLookup ℓHost M.streams = some stHost)
    (hSH : mapLookup σHost stHost.scopes = some sstHost)
    (hInv : mapLookup invId sstHost.invFrames = some ctx)
    (hFuel : ctx.frameFuel ≥ 1) :
    eFuel (applyGlobal cfg M (ℓHost, .evFrameStep ℓHost σHost invId newBuf newTaints)) + 1 ≤
      eFuel M := by
  have hEq : eFuel (applyGlobal cfg M (ℓHost, .evFrameStep ℓHost σHost invId newBuf newTaints)) =
      streamFuel (applyLocal cfg ℓHost (localAt cfg M ℓHost)
        (.evFrameStep ℓHost σHost invId newBuf newTaints)) +
      sumStreamsFuel (mapErase ℓHost M.streams) := by
    unfold eFuel applyGlobal
    exact sumStreamsFuel_streamMapSet _ _ _
  have hLoc : localAt cfg M ℓHost = stHost := by unfold localAt; rw [hLH]
  rw [hLoc] at hEq
  let ctx' : InvCtx :=
    { ctx with frameFuel := ctx.frameFuel - 1, readBuf := newBuf, taintedBy := newTaints }
  let sstHost' : ScopeLocalState :=
    { sstHost with invFrames := mapSet invId ctx' sstHost.invFrames }
  have hApp : applyLocal cfg ℓHost stHost (.evFrameStep ℓHost σHost invId newBuf newTaints) =
      { stHost with scopes := mapSet σHost sstHost' stHost.scopes } := by
    unfold applyLocal
    simp [eventStream, hSH, hInv, sstHost', ctx']
  rw [hApp] at hEq
  simp only [streamFuel, sumScopesFrameFuel_set, sstHost', sumFramesFuel_set, ctx'] at hEq
  rw [hEq]
  have h1 := sumFramesFuel_lookup_erase invId ctx sstHost.invFrames hInv
  have h2 := sumScopesFrameFuel_lookup_erase σHost sstHost stHost.scopes hSH
  have h3 := sumStreamsFuel_lookup_erase ℓHost stHost M.streams hLH
  have hSF : streamFuel stHost = sumAgentsFuel stHost.agents + sumScopesFrameFuel stHost.scopes := rfl
  unfold eFuel
  omega

theorem execArtifactMicroOp_head_and_zero_mint {s : State} {ℓHost : LogId} {σHost : ScopeId}
    {ctx : InvCtx} {mop : ArtifactMicroOp} {evs : List CommittedEvent}
    (h : execArtifactMicroOp s ℓHost σHost ctx mop = some evs) :
    ∃ newBuf newTaints tailEvs,
      evs = .evFrameStep ℓHost σHost ctx.invId newBuf newTaints :: tailEvs ∧
      sumFuelMint tailEvs = 0 := by
  cases mop with
  | mopRead σ _ _ =>
    unfold execArtifactMicroOp at h; dsimp only at h
    cases h1 : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
    | none => rw [h1] at h; simp at h
    | some pL =>
      rcases pL with ⟨_, _⟩
      cases h2 : checkScopeRead s.cfg s.mat ctx.caller ctx.chain? σ with
      | none => rw [h1, h2] at h; simp at h
      | some _ =>
        cases h3 : s.mat.scopeState σ with
        | none => rw [h1, h2, h3] at h; simp at h
        | some _ =>
          rw [h1, h2, h3] at h; dsimp only at h
          obtain ⟨_, h⟩ := ite_none_eq_some h
          injection h with hEq
          exact ⟨_, _, [], hEq.symm, rfl⟩
  | mopWrite σDst _ _ =>
    unfold execArtifactMicroOp at h; dsimp only at h
    cases h1 : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst with
    | none => rw [h1] at h; simp at h
    | some pL =>
      rcases pL with ⟨_, _⟩
      cases h2 : s.mat.scopeState σDst with
      | none => rw [h1, h2] at h; simp at h
      | some _ =>
        rw [h1, h2] at h; dsimp only at h
        obtain ⟨_, h⟩ := ite_some_none_eq_some h
        injection h with hEq
        refine ⟨_, _, _, hEq.symm, ?_⟩
        simp [sumFuelMint, eventFuelMint, sumFuelMint_emitWatchEvents_zero]
  | mopEmitAsk vTgt _ _ _ _ _ =>
    unfold execArtifactMicroOp at h; dsimp only at h
    cases hNT : s.mat.nodeState vTgt with
    | none => rw [hNT] at h; simp at h
    | some nstTgt =>
      rw [hNT] at h; dsimp only at h
      cases hSc : s.mat.scopeState nstTgt.inbScope with
      | none => rw [hSc] at h; simp at h
      | some _ =>
        rw [hSc] at h
        split at h <;> try contradiction
        obtain ⟨_, h⟩ := ite_none_eq_some h
        obtain ⟨_, h⟩ := ite_none_eq_some h
        obtain ⟨_, h⟩ := ite_some_none_eq_some h
        injection h with hEq
        exact ⟨_, _, _, hEq.symm, rfl⟩
  | mopExternalIO _ σDst _ _ =>
    unfold execArtifactMicroOp at h; dsimp only at h
    obtain ⟨_, h⟩ := ite_none_eq_some h
    cases hSc : s.mat.scopeState σDst with
    | none => rw [hSc] at h; simp at h
    | some _ =>
      cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst with
      | none => rw [hSc, hLA] at h; simp at h
      | some pL =>
        rcases pL with ⟨_, _⟩
        rw [hSc, hLA] at h; dsimp only at h
        obtain ⟨_, h⟩ := ite_some_none_eq_some h
        injection h with hEq
        exact ⟨_, _, _, hEq.symm, rfl⟩
  | mopDelegate spec =>
    unfold execArtifactMicroOp at h; dsimp only at h
    split at h
    · rename_i delEvs extra hEx
      obtain ⟨_, h⟩ := ite_some_none_eq_some h
      injection h with hEq
      have hExtraZero : extra = 0 := by
        unfold execCoreOp at hEx; dsimp only at hEx
        obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
        obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
        obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
        cases hS : foldCreateDelegationSlices _ _ _ _ _ _ _ with
        | none => rw [hS] at hEx; simp at hEx
        | some pS =>
          rcases pS with ⟨_, _⟩
          rw [hS] at hEx; dsimp only at hEx
          injection hEx with hP; injection hP with _ hE; exact hE.symm
      have hMintLe := execCoreOp_agent_fuelMint_le_extra hEx
      rw [hExtraZero] at hMintLe
      exact ⟨_, _, delEvs, hEq.symm, Nat.eq_zero_of_le_zero hMintLe⟩
    · simp at h
  | mopManagePolicy σ patch =>
    unfold execArtifactMicroOp at h; dsimp only at h
    cases patch with
    | setEnrollPolicy _ => simp at h
    | setCascadeSteps _ => simp at h
    | _ =>
      dsimp only at h
      cases hSc : s.mat.scopeState σ with
      | none => rw [hSc] at h; simp at h
      | some _ =>
        cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
        | none => rw [hSc, hLA] at h; simp at h
        | some pL =>
          rcases pL with ⟨_, _⟩
          rw [hSc, hLA] at h; dsimp only at h
          obtain ⟨_, h⟩ := ite_some_none_eq_some h
          injection h with hEq
          exact ⟨_, _, _, hEq.symm, rfl⟩
  | mopMutateAuthBinding _ _ => simp [execArtifactMicroOp] at h
  | mopRecoverNode _ _ _ => simp [execArtifactMicroOp] at h
  | mopForgeObservation _ _ _ => simp [execArtifactMicroOp] at h

theorem sumFuelMint_trigEvs_zero (lcs : List LinkCore) :
    sumFuelMint (lcs.map fun lc =>
      CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id) = 0 := by
  induction lcs with
  | nil => rfl
  | cons _ tl ih => simp [sumFuelMint, eventFuelMint, ih]

theorem sumFuelMint_all_zero {evs : List CommittedEvent}
    (h : ∀ e ∈ evs, eventFuelMint e = 0) : sumFuelMint evs = 0 := by
  induction evs with
  | nil => rfl
  | cons hd tl ih =>
    simp only [sumFuelMint]
    rw [h hd (List.Mem.head tl), ih (fun e he => h e (List.Mem.tail _ he))]

theorem eFuel_foldZeroEvents_le {cfg : Config} {M : MatState} {evs : List CommittedEvent}
    (h : ∀ e ∈ evs, eventFuelMint e = 0) :
    eFuel ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M) ≤ eFuel M := by
  have h1 := eFuel_foldEvents_le cfg M evs
  rw [sumFuelMint_all_zero h, Nat.add_zero] at h1
  exact h1

@[simp] private theorem evStream_incAg (s : LogId) (a : AgentId) :
    eventStream (.evIncAgentNonce s a) = s := rfl
@[simp] private theorem evStream_spendAg (s : LogId) (a : AgentId) (c : Nat) :
    eventStream (.evSpendAgentFuel s a c) = s := rfl
@[simp] private theorem evStream_scLinkRev (s : LogId) (σ : ScopeId) (id : DelegationId) :
    eventStream (.evScopeLinkRevoke s σ id) = s := rfl
@[simp] private theorem evStream_glLinkRev (s : LogId) (d : ActorId) (id : DelegationId) :
    eventStream (.evLinkGlobalRevoked s d id) = s := rfl
@[simp] private theorem evStream_frameSt (s : LogId) (σ : ScopeId) (id : InvId)
    (b : List (RegId × Value)) (t : List ScopeId) :
    eventStream (.evFrameStep s σ id b t) = s := rfl

theorem autoStep_fuel_strict_decrease {s s' : State} (hAuto : AutoStep s s') :
    eFuel s'.mat < eFuel s.mat := by
  obtain ⟨lbl, hIsAuto, hStep⟩ := hAuto
  unfold step at hStep
  cases lbl with
  | lblEnrollPrincipal _ _ _ _ _ => simp [isAutoLabel] at hIsAuto
  | lblAuthInit _ _ _ _ _ _ _ _ => simp [isAutoLabel] at hIsAuto
  | lblAuthComplete _ _ _ _ => simp [isAutoLabel] at hIsAuto
  | lblPrincipal _ _ _ => simp [isAutoLabel] at hIsAuto
  | lblBoundary _ => simp [isAutoLabel] at hIsAuto
  | lblDelegated a chain _ op =>
    dsimp only at hStep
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
                  obtain ⟨hCostOk, hStep⟩ := ite_none_eq_some hStep
                  simp only [decide_eq_false_iff_not, Nat.not_lt] at hCostOk
                  injection hStep with hEq; subst hEq
                  unfold commitEvents; dsimp only
                  let restEvs := lcs.map (fun lc =>
                    CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id) ++ opEvs
                  have hListEq : [CommittedEvent.evIncAgentNonce (agentLog a) a,
                      CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extraFuel)] ++
                      lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id) ++ opEvs =
                      CommittedEvent.evIncAgentNonce (agentLog a) a ::
                      CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extraFuel) :: restEvs := by
                    simp [restEvs]
                  rw [hListEq]
                  simp only [List.map_cons, List.foldl_cons, evStream_incAg, evStream_spendAg]
                  have hSpend := eFuel_incNonce_spendFuel_le s.cfg s.mat a stAg ast (1 + extraFuel) hStA hAst hCostOk
                  have hRest := eFuel_foldEvents_le s.cfg
                    (applyGlobal s.cfg (applyGlobal s.cfg s.mat (agentLog a, .evIncAgentNonce (agentLog a) a))
                      (agentLog a, .evSpendAgentFuel (agentLog a) a (1 + extraFuel))) restEvs
                  have hMint : sumFuelMint restEvs ≤ extraFuel := by
                    dsimp only [restEvs]
                    rw [sumFuelMint_append, sumFuelMint_trigEvs_zero, Nat.zero_add]
                    exact execCoreOp_agent_fuelMint_le_extra hEx
                  omega
  | lblAgentRevoke a _ σ? targetLinkId =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => rw [hStA] at hStep; simp at hStep
    | some stAg =>
      rw [hStA] at hStep; dsimp only at hStep
      cases hAst : mapLookup a stAg.agents with
      | none => rw [hAst] at hStep; simp at hStep
      | some ast =>
        rw [hAst] at hStep; dsimp only at hStep
        obtain ⟨hFuelOk, hStep⟩ := ite_none_eq_some hStep
        simp only [decide_eq_false_iff_not, Nat.not_lt] at hFuelOk
        cases hLC : s.mat.findLinkCore targetLinkId with
        | none => rw [hLC] at hStep; simp at hStep
        | some lc =>
          rw [hLC] at hStep; dsimp only at hStep
          obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
          cases σ? with
          | some σ =>
            dsimp only at hStep
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases hSc : s.mat.scopeState σ with
            | none => rw [hSc] at hStep; simp at hStep
            | some sst =>
              rw [hSc] at hStep; dsimp only at hStep
              injection hStep with hEq; subst hEq
              unfold commitEvents; dsimp only
              simp only [List.map_cons, List.foldl_cons, evStream_incAg, evStream_spendAg, evStream_scLinkRev]
              have hSpend := eFuel_incNonce_spendFuel_le s.cfg s.mat a stAg ast 1 hStA hAst hFuelOk
              have hRest := eFuel_applyGlobal_le s.cfg
                (applyGlobal s.cfg (applyGlobal s.cfg s.mat (agentLog a, .evIncAgentNonce (agentLog a) a))
                  (agentLog a, .evSpendAgentFuel (agentLog a) a 1))
                (.evScopeLinkRevoke sst.homeLog σ targetLinkId)
              simp only [List.map_nil, List.foldl_nil]
              simp only [evStream_scLinkRev, eventFuelMint, Nat.add_zero] at hRest
              omega
          | none =>
            dsimp only at hStep
            injection hStep with hEq; subst hEq
            unfold commitEvents; dsimp only
            simp only [List.cons_append, List.nil_append, List.map_cons, List.foldl_cons,
              evStream_incAg, evStream_spendAg, evStream_glLinkRev]
            have hSpend := eFuel_incNonce_spendFuel_le s.cfg s.mat a stAg ast 1 hStA hAst hFuelOk
            have hRev1 := eFuel_applyGlobal_le s.cfg
              (applyGlobal s.cfg (applyGlobal s.cfg s.mat (agentLog a, .evIncAgentNonce (agentLog a) a))
                (agentLog a, .evSpendAgentFuel (agentLog a) a 1))
              (.evLinkGlobalRevoked (actorLog lc.delegatee) lc.delegatee targetLinkId)
            simp only [evStream_glLinkRev, eventFuelMint, Nat.add_zero] at hRev1
            refine Nat.lt_of_le_of_lt (eFuel_foldZeroEvents_le ?_)
              (show eFuel (applyGlobal s.cfg
                (applyGlobal s.cfg (applyGlobal s.cfg s.mat (agentLog a, .evIncAgentNonce (agentLog a) a))
                  (agentLog a, .evSpendAgentFuel (agentLog a) a 1))
                (actorLog lc.delegatee, .evLinkGlobalRevoked (actorLog lc.delegatee) lc.delegatee targetLinkId)) <
                eFuel s.mat by omega)
            intro e he
            rw [List.mem_filterMap] at he
            obtain ⟨σ0, _, hOpt⟩ := he
            cases hSc0 : s.mat.scopeState σ0 with
            | none => rw [hSc0] at hOpt; simp at hOpt
            | some _ => rw [hSc0] at hOpt; injection hOpt with hE; subst hE; rfl
  | lblReactive evId a chainAct _ rop =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => rw [hStA] at hStep; simp at hStep
    | some stAg =>
      cases hWE : s.mat.findWatchEvent evId with
      | none => rw [hStA, hWE] at hStep; simp at hStep
      | some triple =>
        rcases triple with ⟨ℓSrc, σSrc, wev⟩
        rw [hStA, hWE] at hStep; dsimp only at hStep
        cases hAst : mapLookup a stAg.agents with
        | none => rw [hAst] at hStep; simp at hStep
        | some ast =>
          cases hSS : s.mat.scopeState σSrc with
          | none => rw [hAst, hSS] at hStep; simp at hStep
          | some sstSrc =>
            rw [hAst, hSS] at hStep; dsimp only at hStep
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases hEC : evalChain s.cfg s.mat (.agent a) wev.watchChain σSrc with
            | none => rw [hEC] at hStep; simp at hStep
            | some wTriple =>
              rcases wTriple with ⟨pWatch, _, _⟩
              cases hCR : checkScopeRead s.cfg s.mat (.agent a) (some wev.watchChain) σSrc with
              | none => rw [hEC, hCR] at hStep; simp at hStep
              | some _ =>
                rw [hEC, hCR] at hStep; dsimp only at hStep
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
                    obtain ⟨hCostOk, hStep⟩ := ite_none_eq_some hStep
                    simp only [decide_eq_false_iff_not, Nat.not_lt] at hCostOk
                    injection hStep with hEq; subst hEq
                    unfold commitEvents; dsimp only
                    let restEvs := CommittedEvent.evWatchConsumed ℓSrc σSrc evId ::
                      (lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id) ++ opEvs)
                    have hListEq : [CommittedEvent.evIncAgentNonce (agentLog a) a,
                        CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extraFuel),
                        CommittedEvent.evWatchConsumed ℓSrc σSrc evId] ++
                        lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id) ++ opEvs =
                        CommittedEvent.evIncAgentNonce (agentLog a) a ::
                        CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extraFuel) :: restEvs := by
                      simp [restEvs]
                    rw [hListEq]
                    simp only [List.map_cons, List.foldl_cons, evStream_incAg, evStream_spendAg]
                    have hSpend := eFuel_incNonce_spendFuel_le s.cfg s.mat a stAg ast (1 + extraFuel) hStA hAst hCostOk
                    have hRest := eFuel_foldEvents_le s.cfg
                      (applyGlobal s.cfg (applyGlobal s.cfg s.mat (agentLog a, .evIncAgentNonce (agentLog a) a))
                        (agentLog a, .evSpendAgentFuel (agentLog a) a (1 + extraFuel))) restEvs
                    have hMint : sumFuelMint restEvs ≤ extraFuel := by
                      dsimp only [restEvs]
                      simp only [sumFuelMint, eventFuelMint, Nat.zero_add,
                        sumFuelMint_append, sumFuelMint_trigEvs_zero]
                      exact execCoreOp_agent_fuelMint_le_extra hEx
                    omega
  | lblArtifactOp invId mop =>
    dsimp only at hStep
    cases hOF : s.mat.findOpenFrame invId with
    | none => rw [hOF] at hStep; simp at hStep
    | some fTriple =>
      rcases fTriple with ⟨ℓHost, σHost, ctx⟩
      rw [hOF] at hStep; dsimp only at hStep
      cases hLH : mapLookup ℓHost s.mat.streams with
      | none => rw [hLH] at hStep; simp at hStep
      | some stHost =>
        rw [hLH] at hStep; dsimp only at hStep
        cases hSH : mapLookup σHost stHost.scopes with
        | none => rw [hSH] at hStep; simp at hStep
        | some sstHost =>
          rw [hSH] at hStep; dsimp only at hStep
          obtain ⟨hGuard, hStep⟩ := ite_none_eq_some hStep
          simp only [Bool.or_eq_false_iff, bne_eq_false_iff_eq,
            decide_eq_false_iff_not, Nat.not_lt] at hGuard
          rcases hGuard with ⟨⟨hIdEq, hInvLook⟩, hFuelGe1⟩
          cases hMop : execArtifactMicroOp s ℓHost σHost ctx mop with
          | none => rw [hMop] at hStep; simp at hStep
          | some evs =>
            rw [hMop] at hStep; dsimp only at hStep
            injection hStep with hEq; subst hEq
            obtain ⟨newBuf, newTaints, tailEvs, hEvsEq, hTailMint⟩ :=
              execArtifactMicroOp_head_and_zero_mint hMop
            rw [hIdEq] at hEvsEq
            subst hEvsEq
            unfold commitEvents; dsimp only
            simp only [List.map_cons, List.foldl_cons, evStream_frameSt]
            have hHead := eFuel_frameStep_le s.cfg s.mat ℓHost stHost σHost sstHost invId ctx
              newBuf newTaints hLH hSH hInvLook hFuelGe1
            have hTail := eFuel_foldEvents_le s.cfg
              (applyGlobal s.cfg s.mat (ℓHost, .evFrameStep ℓHost σHost invId newBuf newTaints))
              tailEvs
            omega

/-- Boundary steps never mint fuel (`eFuel s'.mat ≤ eFuel s.mat` unconditionally). -/
theorem boundaryStep_fuel_nonincreasing {s s' : State} {bev : BoundaryEvent}
    (hStep : step s (.lblBoundary bev) = some s') :
    eFuel s'.mat ≤ eFuel s.mat := by
  unfold step at hStep
  cases bev with
  | clockTick bseal tNew =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
    injection hStep with hEq; subst hEq
    unfold commitEvents; dsimp only
    have h := eFuel_foldEvents_le s.cfg s.mat [.evClockTick bndLog tNew]
    simp only [sumFuelMint, eventFuelMint, Nat.add_zero] at h
    exact h
  | boundaryObs bseal reqId prim outcome =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hPA : mapLookup reqId (s.mat.bnd s.cfg).pendingAuth with
    | some ch =>
      rw [hPA] at hStep; dsimp only at hStep
      obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
      cases outcome with
      | dataResult _ => simp at hStep
      | authFailed =>
        dsimp only at hStep
        injection hStep with hEq; subst hEq
        unfold commitEvents; dsimp only
        have h := eFuel_foldEvents_le s.cfg s.mat [.evAuthObsFailed bndLog reqId]
        simp only [sumFuelMint, eventFuelMint, Nat.add_zero] at h
        exact h
      | authVerified _ _ _ _ =>
        dsimp only at hStep
        obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
        injection hStep with hEq; subst hEq
        unfold commitEvents; dsimp only
        have h := eFuel_foldEvents_le s.cfg s.mat [.evAuthObsVerified bndLog reqId]
        simp only [sumFuelMint, eventFuelMint, Nat.add_zero] at h
        exact h
    | none =>
      rw [hPA] at hStep; dsimp only at hStep
      cases hSR : s.mat.findScopeBoundaryReq reqId with
      | none => rw [hSR] at hStep; simp at hStep
      | some triple =>
        rcases triple with ⟨ℓDst, σDst, sreq⟩
        rw [hSR] at hStep; dsimp only at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases outcome with
        | authVerified _ _ _ _ => simp at hStep
        | authFailed => simp at hStep
        | dataResult payload =>
          cases hSc : s.mat.scopeState σDst with
          | none => rw [hSc] at hStep; simp at hStep
          | some _ =>
            rw [hSc] at hStep; dsimp only at hStep
            injection hStep with hEq; subst hEq
            unfold commitEvents; dsimp only
            have h := eFuel_foldEvents_le s.cfg s.mat
              [.evScopeBoundaryObs ℓDst σDst reqId payload]
            simp only [sumFuelMint, eventFuelMint, Nat.add_zero] at h
            exact h

/-- On states with unique stream & scope keys (preserved by all reachable states), `lblBoundary` satisfies exact `Δ eFuel = 0`. -/
def NoDupKeys {κ ν : Type} : List (κ × ν) → Prop
  | [] => True
  | (k, _) :: rest => (∀ pair ∈ rest, pair.1 ≠ k) ∧ NoDupKeys rest

theorem sumStreamsFuel_lookup_erase_eq {ℓ : LogId} {st : StreamState}
    {m : List (LogId × StreamState)}
    (hS : SortedStreams m) (hL : mapLookup ℓ m = some st) :
    sumStreamsFuel (mapErase ℓ m) + streamFuel st = sumStreamsFuel m := by
  induction hS with
  | nil => simp [mapLookup] at hL
  | @cons k v rest hAll hSRest ih =>
    simp only [mapLookup] at hL
    unfold mapErase
    by_cases hEq : ℓ = k
    · subst hEq
      simp only [↓reduceIte] at hL ⊢
      injection hL with hSt; subst hSt
      have hEraseId : mapErase ℓ rest = rest := by
        clear ih hSRest
        induction rest with
        | nil => rfl
        | cons p tl ihR =>
          rcases p with ⟨k2, v2⟩
          have hLt : LogId.lt ℓ k2 = true := hAll (k2, v2) (List.Mem.head tl)
          have hNe : ℓ ≠ k2 := LogId.lt_ne hLt
          unfold mapErase
          simp only [hNe, ↓reduceIte]
          rw [ihR (fun q hq => hAll q (List.Mem.tail _ hq))]
      rw [hEraseId]
      simp only [sumStreamsFuel]; omega
    · simp only [hEq, ↓reduceIte] at hL ⊢
      simp only [sumStreamsFuel]
      have hRec := ih hL
      omega

theorem sumScopesFrameFuel_lookup_erase_eq {σ : ScopeId} {sst : ScopeLocalState}
    {m : List (ScopeId × ScopeLocalState)}
    (hND : NoDupKeys m) (hL : mapLookup σ m = some sst) :
    sumScopesFrameFuel (mapErase σ m) + sumFramesFuel sst.invFrames = sumScopesFrameFuel m := by
  induction m with
  | nil => simp [mapLookup] at hL
  | cons hd tl ih =>
    rcases hd with ⟨σ', sst'⟩
    rcases hND with ⟨hFresh, hNDTl⟩
    simp only [mapLookup] at hL
    unfold mapErase
    by_cases hEq : σ = σ'
    · subst hEq
      simp only [↓reduceIte] at hL ⊢
      injection hL with hSst; subst hSst
      have hEraseId : mapErase σ tl = tl := by
        clear ih hNDTl
        induction tl with
        | nil => rfl
        | cons p rest ihT =>
          rcases p with ⟨k2, v2⟩
          have hNe : σ ≠ k2 := (hFresh (k2, v2) (List.Mem.head rest)).symm
          unfold mapErase
          simp only [hNe, ↓reduceIte]
          rw [ihT (fun q hq => hFresh q (List.Mem.tail _ hq))]
      rw [hEraseId]
      simp only [sumScopesFrameFuel]; omega
    · simp only [hEq, ↓reduceIte] at hL ⊢
      simp only [sumScopesFrameFuel]
      have hRec := ih hNDTl hL
      omega

/-- Manual-only `cascadeSteps = 0` suppression (`M35.3`): zero `WatchEvent` is ever emitted for any subscription whose `watchNode` has `cascadeSteps = 0`. -/
theorem manualOnly_zero_watchEvents {cfg : Config} {M : MatState}
    {σSrc : ScopeId} {kSrc : SymbolKey} {eWrite : Nat} {origin : HopOrigin}
    {vWatch : NodeId} {nstW : NodeLocalState} {sstW : ScopeLocalState} {agM : AgentId}
    (hNW : M.nodeState vWatch = some nstW)
    (hSW : M.scopeState nstW.inbScope = some sstW)
    (hZero : sstW.cascadeSteps = 0)
    (hAllSubForAgentOnManual : ∀ sstSrc, M.scopeState σSrc = some sstSrc →
      ∀ sid sub, (sid, sub) ∈ sstSrc.watchSubs → sub.agent = agM → sub.watchNode = vWatch) :
    ∀ ℓ σ wev,
      CommittedEvent.evWatchEmitted ℓ σ wev ∈ emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin →
      wev.agent ≠ agM := by
  intro ℓ σ wev hMem hEqAg
  obtain ⟨sstSrc, sid, sub, cw, hp, hSS, hSubMem, _, _, hCwEq, _, hMinGe1, wid, hEvEq⟩ :=
    mem_emitWatchEventsForWrite hMem
  injection hEvEq with _ _ hWevEq
  have hSubAg : sub.agent = agM := by
    have h1 : wev.agent = sub.agent := by rw [hWevEq]
    exact h1.symm.trans hEqAg
  have hWN : sub.watchNode = vWatch := hAllSubForAgentOnManual sstSrc hSS sid sub hSubMem hSubAg
  unfold watchCascFor at hCwEq
  rw [hWN, hNW] at hCwEq
  dsimp only at hCwEq
  rw [hSW] at hCwEq
  dsimp only at hCwEq
  rw [hZero] at hCwEq
  subst hCwEq
  simp at hMinGe1

/-- Single-use `WatchEvent` guard & non-public reactive taint gate (`M35.3`). -/
theorem reactiveStep_singleUse_and_taint {s s' : State}
    {evId : WatchId} {a : AgentId} {chainAct : List DelegationId}
    {sess : AgentProof} {rop : CoreOp}
    (hStep : step s (.lblReactive evId a chainAct sess rop) = some s') :
    ∃ ℓSrc σSrc wev sstSrc pWatch,
      s.mat.findWatchEvent evId = some (ℓSrc, σSrc, wev) ∧
      wev.consumed = false ∧
      wev.hopsRem ≥ 1 ∧
      s.mat.scopeState σSrc = some sstSrc ∧
      CommittedEvent.evWatchConsumed ℓSrc σSrc evId ∈ s'.log.map Prod.snd ∧
      (∀ σDst k val,
        rop = .opWriteData σDst k val →
        Visibility.isPublic sstSrc.vis = false →
        σDst ≠ σSrc →
        ∃ cT, chainRootCapFn s.cfg s.mat a pWatch chainAct σSrc = some cT ∧
              (σSrc, DeclassTarget.toScope σDst) ∈ cT.declassifyEdges) := by
  unfold step at hStep; dsimp only at hStep
  obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
  cases hStA : mapLookup (agentLog a) s.mat.streams with
  | none => rw [hStA] at hStep; simp at hStep
  | some stAg =>
    cases hWE : s.mat.findWatchEvent evId with
    | none => rw [hStA, hWE] at hStep; simp at hStep
    | some triple =>
      rcases triple with ⟨ℓSrc, σSrc, wev⟩
      rw [hStA, hWE] at hStep; dsimp only at hStep
      cases hAst : mapLookup a stAg.agents with
      | none => rw [hAst] at hStep; simp at hStep
      | some ast =>
        cases hSS : s.mat.scopeState σSrc with
        | none => rw [hAst, hSS] at hStep; simp at hStep
        | some sstSrc =>
          rw [hAst, hSS] at hStep; dsimp only at hStep
          obtain ⟨hWGuard, hStep⟩ := ite_none_eq_some hStep
          simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not, Nat.not_lt] at hWGuard
          have hUnconsumed : wev.consumed = false := hWGuard.1.1.1.1.1.1
          have hHopsGe1 : wev.hopsRem ≥ 1 := hWGuard.1.1.1.2
          cases hEC : evalChain s.cfg s.mat (.agent a) wev.watchChain σSrc with
          | none => rw [hEC] at hStep; simp at hStep
          | some wTriple =>
            rcases wTriple with ⟨pWatch, _, _⟩
            cases hCR : checkScopeRead s.cfg s.mat (.agent a) (some wev.watchChain) σSrc with
            | none => rw [hEC, hCR] at hStep; simp at hStep
            | some _ =>
              rw [hEC, hCR] at hStep; dsimp only at hStep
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
                  injection hStep with hEq
                  refine ⟨ℓSrc, σSrc, wev, sstSrc, pWatch, rfl, hUnconsumed, hHopsGe1, hSS, ?_, ?_⟩
                  · subst hEq
                    simp [commitEvents]
                  · intro σDst k val hRop hNotPub hNe
                    subst hRop
                    unfold execCoreOp at hEx; dsimp only at hEx
                    cases hSD : s.mat.scopeState σDst with
                    | none => rw [hSD] at hEx; simp at hEx
                    | some _ =>
                      cases hCD : chainRootCapFn s.cfg s.mat a pWatch chainAct σDst with
                      | none => rw [hSD, hCD] at hEx; simp at hEx
                      | some _ =>
                        rw [hSD, hCD] at hEx; dsimp only at hEx
                        obtain ⟨hWrAndTaint, _⟩ := ite_some_none_eq_some hEx
                        simp only [Bool.and_eq_true] at hWrAndTaint
                        have hTaint := hWrAndTaint.2
                        unfold reactiveTaintOpt checkReactiveTaintFor at hTaint
                        have hNeBeq : (σDst == σSrc) = false := beq_eq_false_iff_ne.mpr hNe
                        simp only [hNotPub, Bool.false_eq_true, ↓reduceIte, hNeBeq] at hTaint
                        cases hCT : chainRootCapFn s.cfg s.mat a pWatch chainAct σSrc with
                        | none => rw [hCT] at hTaint; simp at hTaint
                        | some cT =>
                          rw [hCT] at hTaint
                          simp only [decide_eq_true_eq] at hTaint
                          exact ⟨cT, rfl, hTaint⟩

/-- Causal hop-budget clamping (`M35.2` & `M35.3`): `boundaryObs` never raises hop budgets and `reactive` strictly decrements `hopsRem`. -/
theorem watchEmission_hop_bounds {cfg : Config} {M : MatState}
    {σSrc : ScopeId} {kSrc : SymbolKey} {eWrite : Nat} {origin : HopOrigin}
    {ℓ : LogId} {σ : ScopeId} {wev : WatchEvent}
    (hMem : CommittedEvent.evWatchEmitted ℓ σ wev ∈ emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin) :
    (∀ oh, origin = .boundaryObs oh → wev.hopsRem ≤ oh) ∧
    (∀ hRem, origin = .reactive hRem → hRem ≥ 1 → wev.hopsRem < hRem) := by
  obtain ⟨_, _, _, cw, hp, _, _, _, _, _, hHpEq, _, _, hEvEq⟩ := mem_emitWatchEventsForWrite hMem
  injection hEvEq with _ _ hWevEq
  have hHops : wev.hopsRem = Nat.min cw hp := by rw [hWevEq]
  refine ⟨?_, ?_⟩
  · intro oh hOrig; subst hOrig; unfold watchParentFor at hHpEq; dsimp only at hHpEq; rw [hHops, hHpEq]; exact Nat.min_le_right cw oh
  · intro hRem hOrig hGe1; subst hOrig; unfold watchParentFor at hHpEq; dsimp only at hHpEq; rw [hHops, hHpEq]
    have hLe : Nat.min cw (hRem - 1) ≤ hRem - 1 := Nat.min_le_right cw (hRem - 1)
    omega

/- @tracks M35 -> [C1, C2, C3, P6, P8, P11, P20, P21, P27, P28, P29] -/
theorem Safe_ReactiveFuelStrictDecrease :
    (∀ (s s' : State), AutoStep s s' → eFuel s'.mat < eFuel s.mat) ∧
    (∀ (s s' : State) (bev : BoundaryEvent),
      step s (.lblBoundary bev) = some s' → eFuel s'.mat ≤ eFuel s.mat) ∧
    (∀ (cfg : Config) (M : MatState) (σSrc : ScopeId) (kSrc : SymbolKey) (eWrite : Nat)
       (origin : HopOrigin) (vWatch : NodeId) (nstW : NodeLocalState) (sstW : ScopeLocalState)
       (agM : AgentId),
      M.nodeState vWatch = some nstW →
      M.scopeState nstW.inbScope = some sstW →
      sstW.cascadeSteps = 0 →
      (∀ sstSrc, M.scopeState σSrc = some sstSrc →
        ∀ sid sub, (sid, sub) ∈ sstSrc.watchSubs → sub.agent = agM → sub.watchNode = vWatch) →
      ∀ ℓ σ wev,
        CommittedEvent.evWatchEmitted ℓ σ wev ∈ emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin →
        wev.agent ≠ agM) :=
  ⟨fun _ _ => autoStep_fuel_strict_decrease,
   fun _ _ _ => boundaryStep_fuel_nonincreasing,
   fun _ _ _ _ _ _ _ _ _ _ => manualOnly_zero_watchEvents⟩

def IsAutoOrBoundary (lbl : Label) : Prop :=
  isAutoLabel lbl = true ∨ ∃ bev, lbl = .lblBoundary bev

theorem interleaved_auto_trace_length_bound {s0 sFinal : State} {trace : List Label}
    (hTrace : ∀ lbl ∈ trace, IsAutoOrBoundary lbl)
    (hSteps : Steps s0 trace sFinal) :
    (trace.filter isAutoLabel).length + eFuel sFinal.mat ≤ eFuel s0.mat := by
  induction hSteps with
  | nil _ => simp
  | @cons s s1 s2 lbl rest hStep _ ih =>
    have hHead := hTrace lbl (List.Mem.head rest)
    have hTail := ih (fun l hl => hTrace l (List.Mem.tail _ hl))
    cases hHead with
    | inl hAuto =>
      have hLt : eFuel s1.mat < eFuel s.mat :=
        autoStep_fuel_strict_decrease ⟨lbl, hAuto, hStep⟩
      simp only [List.filter_cons_of_pos hAuto, List.length_cons]
      omega
    | inr hBnd =>
      obtain ⟨bev, rfl⟩ := hBnd
      have hNotAuto : ¬(isAutoLabel (.lblBoundary bev) = true) := by simp [isAutoLabel]
      have hLe : eFuel s1.mat ≤ eFuel s.mat := boundaryStep_fuel_nonincreasing hStep
      simp only [List.filter_cons_of_neg hNotAuto]
      omega

/- @tracks M35 -> [C1, C2, C3, P6, P8, P11, P20, P21, P27, P28, P29] -/
theorem Safe_ReactiveWellFoundedQuiescence :
    WellFounded RevAutoStep ∧
    (∀ (s0 sFinal : State) (trace : List Label),
      (∀ lbl ∈ trace, IsAutoOrBoundary lbl) →
      Steps s0 trace sFinal →
      (trace.filter isAutoLabel).length ≤ eFuel s0.mat) ∧
    (∀ (cfg : Config) (M : MatState) (σSrc : ScopeId) (kSrc : SymbolKey) (eWrite : Nat)
       (hRem : Nat) (ℓ : LogId) (σ : ScopeId) (wev : WatchEvent),
      hRem ≥ 1 →
      CommittedEvent.evWatchEmitted ℓ σ wev ∈
        emitWatchEventsForWrite cfg M σSrc kSrc eWrite (.reactive hRem) →
      wev.hopsRem < hRem) := by
  refine ⟨?_, ?_, ?_⟩
  · apply Subrelation.wf (r := InvImage (· < ·) (fun s : State => eFuel s.mat))
    · intro s' s hRev
      exact autoStep_fuel_strict_decrease hRev
    · exact InvImage.wf (fun s : State => eFuel s.mat) Nat.lt_wfRel.wf
  · intro s0 sFinal trace hTr hSt
    have hB := interleaved_auto_trace_length_bound hTr hSt
    omega
  · intro cfg M σSrc kSrc eWrite hRem ℓ σ wev hGe1 hMem
    exact (watchEmission_hop_bounds hMem).2 hRem rfl hGe1

def buildH8Trace : List Label :=
  let s0 := initState Falsify.baseConfig
  let vA : NodeId := ⟨20⟩
  let sPrivA : ScopeId := ⟨201⟩
  let sExpA : ScopeId := ⟨202⟩
  let vB : NodeId := ⟨30⟩
  let sExpB : ScopeId := ⟨302⟩
  let vM : NodeId := ⟨40⟩
  let sInbM : ScopeId := ⟨403⟩
  let agA : AgentId := ⟨1⟩
  let skAgA := Falsify.skOf 801
  let agB : AgentId := ⟨2⟩
  let skAgB := Falsify.skOf 802
  let agM : AgentId := ⟨3⟩
  let skAgM := Falsify.skOf 803
  let agSub : AgentId := ⟨4⟩
  let skAgSub := Falsify.skOf 804
  let kOld : SymbolKey := ⟨1⟩
  let kFeed : SymbolKey := ⟨2⟩
  let artOld : Artifact :=
    { kind := .document, author := Falsify.pU2, reqPrims := [uPure],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 77 }
  let dOld := artifactDigest artOld
  let (t1, s1) := buildBootLabels s0
    [ (Falsify.pU2, Falsify.skU2Boot, Falsify.mkCreateNodeStandard 20 Falsify.pU2 Falsify.skU2Boot)
    , (Falsify.pU3, Falsify.skU3Boot, Falsify.mkCreateNodeStandard 30 Falsify.pU3 Falsify.skU3Boot)
    , (Falsify.pSG, Falsify.skSGBoot, Falsify.mkCreateNodeStandard 40 Falsify.pSG Falsify.skSGBoot)
    , (Falsify.pSG, Falsify.skSGBoot, .opManagePolicy sInbM (.setCascadeSteps 0))
    , (Falsify.pU2, Falsify.skU2Boot, .opWriteData sExpA kOld (.valNat 111))
    , (Falsify.pU2, Falsify.skU2Boot, .opStoreArtifact sExpA artOld)
    , (Falsify.pU2, Falsify.skU2Boot, .opSetOverlay sExpA kOld (.localValue dOld)) ]
  let e0 := match s1.mat.scopeState sExpA with | some sst => sst.scopeEpoch | none => 0
  let readExpAMask : CapMask := { CapMask.bot with readScopes := [sExpA], delegateScopes := [sExpA] }
  let readExpBMask : CapMask := { CapMask.bot with readScopes := [sExpB], delegateScopes := [sExpB] }
  let (t2, s2) := buildBootLabels s1
    [ (Falsify.pU2, Falsify.skU2Boot, .opManagePolicy sExpA (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
    , (Falsify.pU3, Falsify.skU3Boot, .opManagePolicy sExpB (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
    , (Falsify.pU2, Falsify.skU2Boot, .opManagePolicy sExpA (.addAclGrant Falsify.pU3 readExpAMask .forwardFromGrantEpoch .unbounded))
    , (Falsify.pU2, Falsify.skU2Boot, .opManagePolicy sExpA (.addAclGrant Falsify.pSG readExpAMask .forwardFromGrantEpoch .unbounded))
    , (Falsify.pU3, Falsify.skU3Boot, .opManagePolicy sExpB (.addAclGrant Falsify.pU2 readExpBMask .forwardFromGrantEpoch .unbounded))
    , (Falsify.pU2, Falsify.skU2Boot, .opRegisterAgent agA ⟨skAgA.id⟩)
    , (Falsify.pU3, Falsify.skU3Boot, .opRegisterAgent agB ⟨skAgB.id⟩)
    , (Falsify.pSG, Falsify.skSGBoot, .opRegisterAgent agM ⟨skAgM.id⟩)
    , (Falsify.pU3, Falsify.skU3Boot, .opRegisterAgent agSub ⟨skAgSub.id⟩)
    , (Falsify.pU2, Falsify.skU2Boot, .opAllocateFuel agA 4)
    , (Falsify.pU3, Falsify.skU3Boot, .opAllocateFuel agB 4)
    , (Falsify.pU2, Falsify.skU2Boot, .opCreateDelegation
        { id := ⟨1⟩, delegator := .root Falsify.pU2, delegatee := .agent agA,
          scopeCapMap := [(sExpA, (CapMask.d0Local sExpA, .forwardFromGrantEpoch)),
                          (sPrivA, (CapMask.d0Local sPrivA, .forwardFromGrantEpoch)),
                          (sExpB, (CapMask.d0Pure [sExpB], .forwardFromGrantEpoch))],
          canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
    , (Falsify.pU3, Falsify.skU3Boot, .opCreateDelegation
        { id := ⟨2⟩, delegator := .root Falsify.pU3, delegatee := .agent agB,
          scopeCapMap := [(sExpA, (CapMask.d0Pure [sExpA], .forwardFromGrantEpoch)),
                          (sExpB, (CapMask.d0Local sExpB, .forwardFromGrantEpoch))],
          canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
    , (Falsify.pSG, Falsify.skSGBoot, .opCreateDelegation
        { id := ⟨3⟩, delegator := .root Falsify.pSG, delegatee := .agent agM,
          scopeCapMap := [(sExpA, (CapMask.d0Pure [sExpA], .forwardFromGrantEpoch))],
          canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
    , (Falsify.pU3, Falsify.skU3Boot, .opSubscribeWatch ⟨1⟩ agB vB [⟨2⟩] sExpA kFeed)
    , (Falsify.pSG, Falsify.skSGBoot, .opSubscribeWatch ⟨2⟩ agM vM [⟨3⟩] sExpA kFeed)
    , (Falsify.pU2, Falsify.skU2Boot, .opSubscribeWatch ⟨3⟩ agA vA [⟨1⟩] sExpB kFeed)
    , (Falsify.pU2, Falsify.skU2Boot, .opSubscribeWatch ⟨4⟩ agA vA [⟨1⟩] sPrivA kFeed)
    , (Falsify.pU3, Falsify.skU3Boot, .opSetDeps vB [(vA, .pinSnap e0), (v0, .track ch0)]) ]
  let lblWrite0 := Falsify.mkBootLbl s2 Falsify.pU2 Falsify.skU2Boot (.opWriteData sExpA kFeed (.valNat 1))
  let s3 := (step s2 lblWrite0).getD s2
  let wEvsA := match s3.mat.scopeState sExpA with | some sst => sst.watchEvents | none => []
  let ev1Id := (wEvsA.findSome? fun (wid, wev) => if wev.agent == agB && !wev.consumed then some wid else none).getD default
  let lblHop1 := Falsify.mkReactiveLbl s3 ev1Id agB skAgB [⟨2⟩] (.opWriteData sExpB kFeed (.valNat 2))
  let s4 := (step s3 lblHop1).getD s3
  let wEvsB := match s4.mat.scopeState sExpB with | some sst => sst.watchEvents | none => []
  let ev2Id := (wEvsB.findSome? fun (wid, wev) => if wev.agent == agA && !wev.consumed then some wid else none).getD default
  let lblHop2 := Falsify.mkReactiveLbl s4 ev2Id agA skAgA [⟨1⟩] (.opWriteData sExpA kFeed (.valNat 3))
  let s5 := (step s4 lblHop2).getD s4
  let lblSplit := Falsify.mkDelegatedLbl s5 agB skAgB [⟨2⟩] (.opSplitFuelToSubAgent agSub 1)
  let lblTick := Falsify.mkTickLbl Falsify.kBndKey 2
  t1 ++ t2 ++ [lblWrite0, lblHop1, lblHop2, lblSplit, lblTick]

theorem h8Trace_exec_ok :
    (match runTrace (initState Falsify.baseConfig) buildH8Trace with
     | some sEnd =>
       decide ((buildH8Trace.filter isAutoLabel).length ≥ 3) &&
       decide ((buildH8Trace.filter fun l => match l with | .lblReactive _ _ _ _ _ => true | _ => false).length ≥ 2) &&
       (eFuel sEnd.mat == 5)
     | none => false) = true := by decide

/- @tracks M35 -> [C1, C2, C3, P6, P8, P11, P20, P21, P27, P28, P29] -/
theorem Reach_MultiHopReactiveCascade :
    ∃ (trace : List Label) (sEnd : State),
      Steps (initState Falsify.baseConfig) trace sEnd ∧
      Reachable Falsify.baseConfig sEnd ∧
      (trace.filter fun l => match l with | .lblReactive _ _ _ _ _ => true | _ => false).length > 1 ∧
      (trace.filter isAutoLabel).length ≥ 3 ∧
      eFuel sEnd.mat = 5 ∧
      Falsify.checkH8 = true := by
  have hOk := h8Trace_exec_ok
  cases hRun : runTrace (initState Falsify.baseConfig) buildH8Trace with
  | none => rw [hRun] at hOk; cases hOk
  | some sEnd =>
    rw [hRun] at hOk
    have hSteps := runTrace_to_Steps hRun
    simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hOk
    exact ⟨buildH8Trace, sEnd, hSteps, ⟨baseConfig_valid_true, buildH8Trace, hSteps⟩,
      by omega, hOk.1.1, hOk.2, Falsify.H8_verified⟩

/-! ===========================================================================
    `M26` · `Thm 2`: Post-Genesis Extensibility Without Primitive Universe Expansion
    =========================================================================== -/

def buildH1Trace : List Label :=
  let s0 := initState Falsify.baseConfig
  let (t1, s1) := buildBootLabels s0
    [ (Falsify.pM1, Falsify.skM1Boot, .opManagePolicy Falsify.v0Priv (.setAdmins [Falsify.pM1, Falsify.pM2]))
    , (Falsify.pM1, Falsify.skM1Boot, .opManagePolicy Falsify.v0Exp (.setAdmins [Falsify.pM1, Falsify.pM2]))
    , (Falsify.pM1, Falsify.skM1Boot, .opManagePolicy Falsify.v0Inb (.setAdmins [Falsify.pM1, Falsify.pM2])) ]
  let artOidc : Artifact :=
    { kind := .verifier, author := Falsify.pM2, reqPrims := [Falsify.uHttpAttest, uBoot],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 1001 }
  let dOidc := artifactDigest artOidc
  let artSchema : Artifact :=
    { kind := .schema, author := Falsify.pM2, reqPrims := [uPure],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 2001 }
  let dSchema := artifactDigest artSchema
  let artTool : Artifact :=
    { kind := .operator, author := Falsify.pM2, reqPrims := [uPure],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 3001 }
  let dTool := artifactDigest artTool
  let (t2, s2) := buildBootLabels s1
    [ (Falsify.pM2, Falsify.skM2Boot, .opStoreArtifact Falsify.v0Exp artOidc)
    , (Falsify.pM2, Falsify.skM2Boot, .opSetOverlay Falsify.v0Exp ⟨1⟩ (.localValue dOidc))
    , (Falsify.pM2, Falsify.skM2Boot, .opStoreArtifact Falsify.v0Exp artSchema)
    , (Falsify.pM2, Falsify.skM2Boot, .opSetOverlay Falsify.v0Exp ⟨2⟩ (.localValue dSchema))
    , (Falsify.pM2, Falsify.skM2Boot, .opStoreArtifact Falsify.v0Exp artTool)
    , (Falsify.pM2, Falsify.skM2Boot, .opSetOverlay Falsify.v0Exp ⟨3⟩ (.localValue dTool))
    , (Falsify.pM2, Falsify.skM2Boot, .opManagePolicy Falsify.v0Inb
        (.setQuota { maxOpenPerSender := .finite 24, maxPayloadUnits := .finite 1024 })) ]
  let expEpochBeforeChan := match s2.mat.scopeState Falsify.v0Exp with | some sst => sst.scopeEpoch | none => 0
  let lblPubChan := Falsify.mkBootLbl s2 Falsify.pM2 Falsify.skM2Boot
    (.opPublishChannel v0 ⟨1⟩ expEpochBeforeChan)
  let bindU1 : List CredRule := [.extClaim (.pinVerifierDigest dOidc) Falsify.issCorp Falsify.subU1]
  let lblEnroll := Label.lblEnrollPrincipal Falsify.pU1 bindU1 Falsify.pkU1Rec
    ⟨Falsify.skU1Rec, .msgEnroll Falsify.pU1 bindU1 Falsify.pkU1Rec⟩ none
  let pkEph := Falsify.pkOf 701
  let skEph := Falsify.skOf 701
  let reqLogin : ReqId := ⟨1⟩
  let lblAuthInit := Label.lblAuthInit reqLogin Falsify.pU1 dOidc Falsify.issCorp Falsify.subU1
    ⟨Falsify.skIdpU1, .msgExtClaim dOidc Falsify.issCorp Falsify.subU1 pkEph⟩ pkEph
    ⟨skEph, .msgAuthInit reqLogin Falsify.pU1 dOidc Falsify.issCorp Falsify.subU1 pkEph⟩
  let lblAuthObs := Falsify.mkObsLbl Falsify.kBndKey reqLogin Falsify.uHttpAttest
    (.authVerified dOidc Falsify.issCorp Falsify.subU1 pkEph)
  let tokU1 : SessionId := ⟨55⟩
  let lblAuthDone := Label.lblAuthComplete Falsify.pU1 reqLogin tokU1
    ⟨skEph, .msgAuthDone Falsify.pU1 reqLogin tokU1⟩
  let sPrivU1 : ScopeId := ⟨101⟩
  let lblCreate := Falsify.mkSessLbl Falsify.pU1 tokU1
    (Falsify.mkCreateNodeStandard 10 Falsify.pU1 Falsify.skU1Rec)
  let lblWriteIn := Falsify.mkSessLbl Falsify.pU1 tokU1 (.opWriteData sPrivU1 ⟨50⟩ (.valNat 40))
  let lblBegin := Falsify.mkSessLbl Falsify.pU1 tokU1
    (.opBeginInvoke ⟨1⟩ sPrivU1 dTool (CapMask.d0Local sPrivU1) 3 [] [])
  let lblRead := Label.lblArtifactOp ⟨1⟩ (.mopRead sPrivU1 ⟨50⟩ ⟨0⟩)
  let lblWriteOut := Label.lblArtifactOp ⟨1⟩
    (.mopWrite sPrivU1 ⟨51⟩ (.combine .add (.reg ⟨0⟩) (.const (.valNat 2))))
  let lblEnd := Falsify.mkSessLbl Falsify.pU1 tokU1 (.opEndInvoke ⟨1⟩)
  t1 ++ t2 ++ [lblPubChan, lblEnroll, lblAuthInit, lblAuthObs, lblAuthDone,
    lblCreate, lblWriteIn, lblBegin, lblRead, lblWriteOut, lblEnd]

def verifyH1Post (sExt : State) : Bool :=
  let artOidc : Artifact :=
    { kind := .verifier, author := Falsify.pM2, reqPrims := [Falsify.uHttpAttest, uBoot],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 1001 }
  let dOidc := artifactDigest artOidc
  let artSchema : Artifact :=
    { kind := .schema, author := Falsify.pM2, reqPrims := [uPure],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 2001 }
  let dSchema := artifactDigest artSchema
  let artTool : Artifact :=
    { kind := .operator, author := Falsify.pM2, reqPrims := [uPure],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 3001 }
  let dTool := artifactDigest artTool
  let sPrivU1 : ScopeId := ⟨101⟩
  (sExt.cfg.uDep == Falsify.baseConfig.uDep) &&
  decide (Falsify.pU1 ∈ sExt.mat.activePrincipals sExt.cfg) &&
  (match sExt.mat.prinState sExt.cfg Falsify.pU1 with
   | some pst => pst.authBinding == [.extClaim (.pinVerifierDigest dOidc) Falsify.issCorp Falsify.subU1]
   | none => false) &&
  decide (⟨10⟩ ∈ sExt.mat.activeNodes) &&
  ((resolve sExt.cfg sExt.mat (.root Falsify.pU1) none sPrivU1 ⟨2⟩).1 == some dSchema) &&
  ((resolve sExt.cfg sExt.mat (.root Falsify.pU1) none sPrivU1 ⟨3⟩).1 == some dTool) &&
  (match evalRead sExt (.root Falsify.pU1) none sPrivU1 with
   | some entries =>
     match mapLookup ⟨51⟩ entries with
     | some (v, _) => v == .valNat 42
     | none => false
   | none => false)

theorem h1Trace_exec_ok :
    (match runTrace (initState Falsify.baseConfig) buildH1Trace with
     | some sExt => verifyH1Post sExt
     | none => false) = true := by decide

/- @tracks M26 -> [C2, P1, P2, P3, P4, P5, P6, P7, P10, P13, P16, P23, P29] -/
theorem Reach_InSystemExtension_H1 :
    ∃ (trace : List Label) (sExt : State),
      Steps (initState Falsify.baseConfig) trace sExt ∧
      Reachable Falsify.baseConfig sExt ∧
      sExt.cfg.uDep = Falsify.baseConfig.uDep ∧
      Falsify.pU1 ∈ sExt.mat.activePrincipals sExt.cfg ∧
      ⟨10⟩ ∈ sExt.mat.activeNodes ∧
      verifyH1Post sExt = true := by
  have hOk := h1Trace_exec_ok
  cases hRun : runTrace (initState Falsify.baseConfig) buildH1Trace with
  | none => rw [hRun] at hOk; cases hOk
  | some sExt =>
    rw [hRun] at hOk
    have hSteps := runTrace_to_Steps hRun
    have hCopy := hOk
    unfold verifyH1Post at hOk
    simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at hOk
    exact ⟨buildH1Trace, sExt, hSteps, ⟨baseConfig_valid_true, buildH1Trace, hSteps⟩,
      hOk.1.1.1.1.1.1, hOk.1.1.1.1.1.2, hOk.1.1.1.2, hCopy⟩

/-! ### Universal `Reach_InSystemExtension` Over Arbitrary Valid `Config` (`M26`) -/

/-- Valid deployment configurations supporting post-genesis multi-steward extension
    over fixed `U_dep ⊇ {uBoot, uPure, uClaim, uObs}` (`M26`). -/
structure ExtensibleConfig (cfg : Config) where
  valid : cfg.valid = true
  uClaim : PrimId
  uObs : PrimId
  hClaim : uClaim ∈ cfg.uDep
  hObs : uObs ∈ cfg.uDep
  pM1 : PrincipalId
  skM1 : PrivKey
  bindM1 : List CredRule
  pkRecM1 : PubKey
  pM2 : PrincipalId
  skM2 : PrivKey
  bindM2 : List CredRule
  pkRecM2 : PubKey
  hNeM : pM1 ≠ pM2
  hM1Admin : pM1 ∈ cfg.initV0Admins
  hM1Init : (pM1, bindM1, pkRecM1) ∈ cfg.initPrincipals
  hM1Boot : CredRule.bootKey ⟨skM1.id⟩ ∈ bindM1
  hM2Init : (pM2, bindM2, pkRecM2) ∈ cfg.initPrincipals
  hM2Boot : CredRule.bootKey ⟨skM2.id⟩ ∈ bindM2

/-- Non-vacuity witness showing `Falsify.baseConfig` inhabits `ExtensibleConfig`. -/
def baseExtensibleConfig : ExtensibleConfig Falsify.baseConfig where
  valid := baseConfig_valid_true
  uClaim := Falsify.uHttpAttest
  uObs := Falsify.uByteIngest
  hClaim := by decide
  hObs := by decide
  pM1 := Falsify.pM1
  skM1 := Falsify.skM1Boot
  bindM1 := [.bootKey Falsify.pkM1Boot]
  pkRecM1 := Falsify.pkM1Rec
  pM2 := Falsify.pM2
  skM2 := Falsify.skM2Boot
  bindM2 := [.bootKey Falsify.pkM2Boot]
  pkRecM2 := Falsify.pkM2Rec
  hNeM := by decide
  hM1Admin := by decide
  hM1Init := by decide
  hM1Boot := by decide
  hM2Init := by decide
  hM2Boot := by decide

private theorem ext_noDupKeys_mapErase {κ ν : Type} [DecidableEq κ] (k : κ)
    {m : List (κ × ν)} (hND : NoDupKeys m) : NoDupKeys (mapErase k m) := by
  induction m with
  | nil => trivial
  | cons hd tl ih =>
    rcases hd with ⟨k', v'⟩
    rcases hND with ⟨hFresh, hNDTl⟩
    unfold mapErase
    split
    · exact ih hNDTl
    · refine ⟨?_, ih hNDTl⟩
      intro pair hMem
      exact hFresh pair (mem_mapErase_sub k hMem).1

private theorem ext_noDupKeys_mapSet {κ ν : Type} [DecidableEq κ] (k : κ) (v : ν)
    {m : List (κ × ν)} (hND : NoDupKeys m) : NoDupKeys (mapSet k v m) := by
  unfold mapSet
  refine ⟨?_, ext_noDupKeys_mapErase k hND⟩
  intro pair hMem
  exact (mem_mapErase_sub k hMem).2

private theorem ext_noDupKeys_mem_lookup {κ ν : Type} [DecidableEq κ] {k : κ} {v : ν}
    {m : List (κ × ν)} (hND : NoDupKeys m) (hMem : (k, v) ∈ m) :
    mapLookup k m = some v := by
  induction m with
  | nil => cases hMem
  | cons hd tl ih =>
    rcases hd with ⟨k', v'⟩
    rcases hND with ⟨hFresh, hNDTl⟩
    cases List.mem_cons.mp hMem with
    | inl hEq =>
      injection hEq with hk hv
      subst hk hv
      simp [mapLookup]
    | inr hTl =>
      have hNe : k ≠ k' := hFresh (k, v) hTl
      simp [mapLookup, hNe, ih hNDTl hTl]

private def ExtNoDupScopes (M : MatState) : Prop :=
  ∀ ℓ st, mapLookup ℓ M.streams = some st → NoDupKeys st.scopes

private theorem ext_noDupKeys_initLocal_scopes (cfg : Config) (ℓ : LogId) :
    NoDupKeys (initLocal cfg ℓ).scopes := by
  unfold initLocal
  dsimp only
  let s1 :=
    if cfg.v0PrivLog == ℓ then
      mapSet cfg.v0PrivScope (mkInitialScopeState cfg.v0PrivLog v0 .priv d0VisPriv none cfg.initV0Admins []) []
    else []
  have h1 : NoDupKeys s1 := by
    dsimp only [s1]
    split
    · exact ext_noDupKeys_mapSet _ _ trivial
    · trivial
  let s2 :=
    if cfg.v0ExpLog == ℓ then
      mapSet cfg.v0ExpScope (mkInitialScopeState cfg.v0ExpLog v0 .exp Visibility.publicAuth (some 0) cfg.initV0Admins []) s1
    else s1
  have h2 : NoDupKeys s2 := by
    dsimp only [s2]
    split
    · exact ext_noDupKeys_mapSet _ _ h1
    · exact h1
  change NoDupKeys
    (if cfg.v0InbLog == ℓ then
      mapSet cfg.v0InbScope (mkInitialScopeState cfg.v0InbLog v0 .inb d0VisInb none cfg.initV0Admins []) s2
    else s2)
  split
  · exact ext_noDupKeys_mapSet _ _ h2
  · exact h2

private theorem ext_applyLocal_preserves_noDupScopes (cfg : Config) (ℓ : LogId)
    (st : StreamState) (ev : CommittedEvent) (hND : NoDupKeys st.scopes) :
    NoDupKeys (applyLocal cfg ℓ st ev).scopes := by
  unfold applyLocal
  by_cases hNe : (eventStream ev != ℓ) = true
  · simp [hNe, hND]
  · have hF : (eventStream ev != ℓ) = false := Bool.eq_false_iff.mpr hNe
    simp only [hF, Bool.false_eq_true, ↓reduceIte]
    cases ev <;> simp only
    all_goals
      repeat (first
        | exact hND
        | exact ext_noDupKeys_mapSet _ _ hND
        | split)

private theorem ext_initMat_noDupScopes (cfg : Config) : ExtNoDupScopes (initMat cfg) := by
  intro ℓ st hL
  rw [mapLookup_initMat] at hL
  split at hL
  · injection hL with hSt; subst hSt
    exact ext_noDupKeys_initLocal_scopes cfg ℓ
  · cases hL

private theorem ext_applyGlobal_preserves_noDupScopes (cfg : Config) (M : MatState)
    (entry : LogId × CommittedEvent) (hND : ExtNoDupScopes M) :
    ExtNoDupScopes (applyGlobal cfg M entry) := by
  rcases entry with ⟨ℓ0, ev⟩
  intro ℓ st hL
  unfold applyGlobal at hL
  dsimp only at hL
  by_cases hEq : ℓ = ℓ0
  · subst hEq
    rw [mapLookup_streamMapSet_self] at hL
    injection hL with hSt; subst hSt
    apply ext_applyLocal_preserves_noDupScopes
    unfold localAt
    cases hOld : mapLookup ℓ M.streams with
    | some stOld => exact hND ℓ stOld hOld
    | none => exact ext_noDupKeys_initLocal_scopes cfg ℓ
  · rw [mapLookup_streamMapSet_ne hEq] at hL
    exact hND ℓ st hL

private theorem ext_scopeState_some_iff {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) (σ : ScopeId) (sst : ScopeLocalState) :
    M.scopeState σ = some sst ↔
      ∃ ℓ st, mapLookup ℓ M.streams = some st ∧ mapLookup σ st.scopes = some sst := by
  constructor
  · intro hSS
    unfold MatState.scopeState at hSS
    have hGo : ∀ ms, (∀ p ∈ ms, p ∈ M.streams) →
        MatState.scopeState.go σ ms = some sst →
        ∃ ℓ st, mapLookup ℓ M.streams = some st ∧ mapLookup σ st.scopes = some sst := by
      intro ms
      induction ms with
      | nil => intro _ h; simp [MatState.scopeState.go] at h
      | cons hd tl ih =>
        rcases hd with ⟨ℓ, st⟩
        intro hSub h
        unfold MatState.scopeState.go at h
        cases hLook : mapLookup σ st.scopes with
        | none =>
          rw [hLook] at h
          exact ih (fun p hp => hSub p (List.Mem.tail _ hp)) h
        | some s0 =>
          rw [hLook] at h
          dsimp only at h
          by_cases hEq : (ℓ == s0.homeLog) = true
          · rw [hEq] at h
            simp only [↓reduceIte] at h
            injection h with hS; subst hS
            exact ⟨ℓ, st, (SortedStreams_mem_iff_lookup hP.sorted).mp (hSub (ℓ, st) (List.Mem.head tl)), hLook⟩
          · have hF : (ℓ == s0.homeLog) = false := Bool.eq_false_iff.mpr hEq
            rw [hF] at h
            simp only [Bool.false_eq_true, ↓reduceIte] at h
            exact ih (fun p hp => hSub p (List.Mem.tail _ hp)) h
    exact hGo M.streams (fun _ hp => hp) hSS
  · intro ⟨ℓ, st, hL, hS⟩
    exact scopeState_eq_of_placement hP hL hS

private theorem ext_scopeState_none_iff {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) (σ : ScopeId) :
    M.scopeState σ = none ↔
      ∀ ℓ st, mapLookup ℓ M.streams = some st → mapLookup σ st.scopes = none := by
  constructor
  · intro hNone ℓ st hL
    cases hS : mapLookup σ st.scopes with
    | none => rfl
    | some sst =>
      have hSome := scopeState_eq_of_placement hP hL hS
      rw [hNone] at hSome; cases hSome
  · intro hAll
    cases hSS : M.scopeState σ with
    | none => rfl
    | some sst =>
      obtain ⟨ℓ, st, hL, hS⟩ := (ext_scopeState_some_iff hP σ sst).mp hSS
      rw [hAll ℓ st hL] at hS; cases hS

private theorem ext_nodeState_some_iff {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) (v : NodeId) (nst : NodeLocalState) :
    M.nodeState v = some nst ↔
      ∃ ℓ st, mapLookup ℓ M.streams = some st ∧ mapLookup v st.nodes = some nst := by
  constructor
  · intro hNS
    unfold MatState.nodeState at hNS
    have hGo : ∀ ms, (∀ p ∈ ms, p ∈ M.streams) →
        MatState.nodeState.go v ms = some nst →
        ∃ ℓ st, mapLookup ℓ M.streams = some st ∧ mapLookup v st.nodes = some nst := by
      intro ms
      induction ms with
      | nil => intro _ h; simp [MatState.nodeState.go] at h
      | cons hd tl ih =>
        rcases hd with ⟨ℓ, st⟩
        intro hSub h
        unfold MatState.nodeState.go at h
        cases hLook : mapLookup v st.nodes with
        | none =>
          rw [hLook] at h
          exact ih (fun p hp => hSub p (List.Mem.tail _ hp)) h
        | some n0 =>
          rw [hLook] at h
          dsimp only at h
          by_cases hEq : (ℓ == n0.homeLog) = true
          · rw [hEq] at h
            simp only [↓reduceIte] at h
            injection h with hN; subst hN
            exact ⟨ℓ, st, (SortedStreams_mem_iff_lookup hP.sorted).mp (hSub (ℓ, st) (List.Mem.head tl)), hLook⟩
          · have hF : (ℓ == n0.homeLog) = false := Bool.eq_false_iff.mpr hEq
            rw [hF] at h
            simp only [Bool.false_eq_true, ↓reduceIte] at h
            exact ih (fun p hp => hSub p (List.Mem.tail _ hp)) h
    exact hGo M.streams (fun _ hp => hp) hNS
  · intro ⟨ℓ, st, hL, hN⟩
    exact nodeState_eq_of_placement hP hL hN

private theorem ext_nodeState_none_iff {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) (v : NodeId) :
    M.nodeState v = none ↔
      ∀ ℓ st, mapLookup ℓ M.streams = some st → mapLookup v st.nodes = none := by
  constructor
  · intro hNone ℓ st hL
    cases hN : mapLookup v st.nodes with
    | none => rfl
    | some nst =>
      have hSome := nodeState_eq_of_placement hP hL hN
      rw [hNone] at hSome; cases hSome
  · intro hAll
    cases hNS : M.nodeState v with
    | none => rfl
    | some nst =>
      obtain ⟨ℓ, st, hL, hN⟩ := (ext_nodeState_some_iff hP v nst).mp hNS
      rw [hAll ℓ st hL] at hN; cases hN

private theorem ext_mem_allScopes_scopeState {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) (hND : ExtNoDupScopes M)
    {σ : ScopeId} {sst : ScopeLocalState} (hMem : (σ, sst) ∈ M.allScopes) :
    M.scopeState σ = some sst := by
  unfold MatState.allScopes at hMem
  rw [List.mem_flatMap] at hMem
  obtain ⟨⟨ℓ, st⟩, hSMem, hScMem⟩ := hMem
  have hL := (SortedStreams_mem_iff_lookup hP.sorted).mp hSMem
  have hS := ext_noDupKeys_mem_lookup (hND ℓ st hL) hScMem
  exact scopeState_eq_of_placement hP hL hS

private theorem ext_list_findSome_consistent {α β : Type} (xs : List α) (f : α → Option β) (y : β)
    (hEx : ∃ x ∈ xs, f x = some y)
    (hCons : ∀ x ∈ xs, f x = none ∨ f x = some y) :
    xs.findSome? f = some y := by
  induction xs with
  | nil => obtain ⟨_, hM, _⟩ := hEx; cases hM
  | cons hd tl ih =>
    cases hCons hd (List.Mem.head tl) with
    | inr hSome => simp [List.findSome?, hSome]
    | inl hNone =>
      simp only [List.findSome?, hNone]
      obtain ⟨x0, hM0, hF0⟩ := hEx
      cases List.mem_cons.mp hM0 with
      | inl hEq => subst hEq; rw [hF0] at hNone; cases hNone
      | inr hTl =>
        exact ih ⟨x0, hTl, hF0⟩ (fun x hx => hCons x (List.Mem.tail _ hx))

private theorem ext_list_findSome_none {α β : Type} (xs : List α) (f : α → Option β)
    (hAll : ∀ x ∈ xs, f x = none) :
    xs.findSome? f = none := by
  induction xs with
  | nil => rfl
  | cons hd tl ih =>
    simp [List.findSome?, hAll hd (List.Mem.head tl),
      ih (fun x hx => hAll x (List.Mem.tail _ hx))]

private theorem ext_valid_customStreams {cfg : Config} (hValid : cfg.valid = true) :
    isCustomStream cfg.v0NodeLog = true ∧
    isCustomStream cfg.v0PrivLog = true ∧
    isCustomStream cfg.v0ExpLog = true ∧
    isCustomStream cfg.v0InbLog = true ∧
    uBoot ∈ cfg.uDep ∧
    uPure ∈ cfg.uDep ∧
    cfg.authTTL ≥ 1 ∧
    cfg.sessTTL ≥ 1 ∧
    noDupList (cfg.initPrincipals.map (·.1)) = true ∧
    noDupList [cfg.v0PrivScope, cfg.v0ExpScope, cfg.v0InbScope] = true := by
  unfold Config.valid at hValid
  simp only [Bool.and_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff,
    decide_eq_true_eq] at hValid
  rcases hValid with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hUB, hUP⟩, _⟩, hAT⟩, hST⟩, hNDP⟩, _⟩, _⟩, _⟩, hCN⟩, hCP⟩, hCE⟩, hCI⟩, hNDS⟩
  exact ⟨hCN, hCP, hCE, hCI, hUB, hUP, hAT, hST, hNDP, hNDS⟩

private theorem ext_customStream_ne_bnd {ℓ : LogId} (hC : isCustomStream ℓ = true) :
    ℓ ≠ bndLog := by
  unfold isCustomStream at hC
  simp only [decide_eq_true_eq] at hC
  intro hEq; subst hEq; simp [bndLog] at hC

private theorem ext_customStream_ne_prin {ℓ : LogId} (hC : isCustomStream ℓ = true) (q : PrincipalId) :
    ℓ ≠ prinLog q := by
  unfold isCustomStream at hC
  simp only [decide_eq_true_eq] at hC
  intro hEq; subst hEq; simp [prinLog] at hC

private theorem ext_initLocal_nonCustom_nodes_scopes {cfg : Config} (hValid : cfg.valid = true)
    {ℓ : LogId} (hKind : ℓ.kind < 3) :
    (initLocal cfg ℓ).nodes = [] ∧ (initLocal cfg ℓ).scopes = [] := by
  obtain ⟨hCN, hCP, hCE, hCI, _⟩ := ext_valid_customStreams hValid
  unfold isCustomStream at hCN hCP hCE hCI
  simp only [decide_eq_true_eq] at hCN hCP hCE hCI
  have hNeN : (cfg.v0NodeLog == ℓ) = false := beq_eq_false_iff_ne.mpr (by intro h; subst h; omega)
  have hNeP : (cfg.v0PrivLog == ℓ) = false := beq_eq_false_iff_ne.mpr (by intro h; subst h; omega)
  have hNeE : (cfg.v0ExpLog == ℓ) = false := beq_eq_false_iff_ne.mpr (by intro h; subst h; omega)
  have hNeI : (cfg.v0InbLog == ℓ) = false := beq_eq_false_iff_ne.mpr (by intro h; subst h; omega)
  unfold initLocal
  simp [hNeN, hNeP, hNeE, hNeI]

private theorem ext_customScope_effect {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) (hND : ExtNoDupScopes M)
    {ev : CommittedEvent} (hEv : IsNonInitWellFormedEvent ev)
    {σ : ScopeId} {sst sst' : ScopeLocalState}
    (hSc : M.scopeState σ = some sst)
    (hStream : eventStream ev = sst.homeLog)
    (hCust : isCustomStream sst.homeLog = true)
    (hApply : applyLocal cfg sst.homeLog (localAt cfg M sst.homeLog) ev =
      { localAt cfg M sst.homeLog with scopes := mapSet σ sst' (localAt cfg M sst.homeLog).scopes }) :
    let M' := applyGlobal cfg M (eventStream ev, ev)
    MatPlacementWF cfg M' ∧
    ExtNoDupScopes M' ∧
    M'.bnd cfg = M.bnd cfg ∧
    (∀ q, M'.prinState cfg q = M.prinState cfg q) ∧
    (∀ v, M'.nodeState v = M.nodeState v) ∧
    (∀ v, v ∈ M'.activeNodes ↔ v ∈ M.activeNodes) ∧
    (∀ σ', M'.scopeState σ' = if σ' = σ then some sst' else M.scopeState σ') := by
  intro M'
  have hP' : MatPlacementWF cfg M' := applyGlobal_nonInit_preserves_placement cfg M ev hP hEv
  have hND' : ExtNoDupScopes M' := ext_applyGlobal_preserves_noDupScopes cfg M (eventStream ev, ev) hND
  let ℓ := sst.homeLog
  obtain ⟨ℓs, sts, hLs, hSs⟩ := (ext_scopeState_some_iff hP σ sst).mp hSc
  have hHomeEq : sst.homeLog = ℓs := hP.scopeHome ℓs sts σ sst hLs hSs
  have hL : mapLookup ℓ M.streams = some sts := by dsimp only [ℓ]; rw [hHomeEq]; exact hLs
  have hCurEq : localAt cfg M ℓ = sts := by simp [localAt, hL]
  let next : StreamState := { sts with scopes := mapSet σ sst' sts.scopes }
  have hM'Eq : M' = { streams := streamMapSet ℓ next M.streams } := by
    dsimp only [M', applyGlobal]
    rw [hStream]
    dsimp only [ℓ] at hCurEq ⊢
    rw [hApply, hCurEq]
  refine ⟨hP', hND', ?_, ?_, ?_, ?_, ?_⟩
  · unfold MatState.bnd
    rw [hM'Eq, localAt_streamMapSet_ne cfg M.streams (ext_customStream_ne_bnd hCust).symm]
  · intro q
    unfold MatState.prinState
    rw [hM'Eq, localAt_streamMapSet_ne cfg M.streams (ext_customStream_ne_prin hCust q).symm]
  · intro v
    cases hNV : M.nodeState v with
    | some nst =>
      obtain ⟨ℓv, stv, hLv, hNv⟩ := (ext_nodeState_some_iff hP v nst).mp hNV
      apply (ext_nodeState_some_iff hP' v nst).mpr
      by_cases hEq : ℓv = ℓ
      · subst hEq
        rw [hL] at hLv; injection hLv with hStEq; subst hStEq
        refine ⟨ℓ, next, ?_, hNv⟩
        rw [hM'Eq]; exact mapLookup_streamMapSet_self ℓ next M.streams
      · refine ⟨ℓv, stv, ?_, hNv⟩
        rw [hM'Eq, mapLookup_streamMapSet_ne hEq]; exact hLv
    | none =>
      apply (ext_nodeState_none_iff hP' v).mpr
      intro ℓv stv' hLv'
      rw [hM'Eq] at hLv'
      by_cases hEq : ℓv = ℓ
      · subst hEq
        rw [mapLookup_streamMapSet_self] at hLv'
        injection hLv' with hStEq; subst hStEq
        exact (ext_nodeState_none_iff hP v).mp hNV ℓ sts hL
      · rw [mapLookup_streamMapSet_ne hEq] at hLv'
        exact (ext_nodeState_none_iff hP v).mp hNV ℓv stv' hLv'
  · intro v
    rw [activeNodes_iff_lookup hP', activeNodes_iff_lookup hP]
    constructor
    · intro ⟨ℓv, stv', nst, hLv', hNv'⟩
      rw [hM'Eq] at hLv'
      by_cases hEq : ℓv = ℓ
      · subst hEq
        rw [mapLookup_streamMapSet_self] at hLv'
        injection hLv' with hStEq; subst hStEq
        exact ⟨ℓ, sts, nst, hL, hNv'⟩
      · rw [mapLookup_streamMapSet_ne hEq] at hLv'
        exact ⟨ℓv, stv', nst, hLv', hNv'⟩
    · intro ⟨ℓv, stv, nst, hLv, hNv⟩
      by_cases hEq : ℓv = ℓ
      · subst hEq
        rw [hL] at hLv; injection hLv with hStEq; subst hStEq
        refine ⟨ℓ, next, nst, ?_, hNv⟩
        rw [hM'Eq]; exact mapLookup_streamMapSet_self ℓ next M.streams
      · refine ⟨ℓv, stv, nst, ?_, hNv⟩
        rw [hM'Eq, mapLookup_streamMapSet_ne hEq]; exact hLv
  · intro σ'
    by_cases hSig : σ' = σ
    · subst hSig
      simp only [↓reduceIte]
      apply (ext_scopeState_some_iff hP' σ' sst').mpr
      refine ⟨ℓ, next, ?_, mapLookup_set_self σ' sst' sts.scopes⟩
      rw [hM'Eq]; exact mapLookup_streamMapSet_self ℓ next M.streams
    · simp only [hSig, ↓reduceIte]
      cases hSS2 : M.scopeState σ' with
      | some sst2 =>
        obtain ⟨ℓ2, st2, hL2, hS2⟩ := (ext_scopeState_some_iff hP σ' sst2).mp hSS2
        apply (ext_scopeState_some_iff hP' σ' sst2).mpr
        by_cases hEq : ℓ2 = ℓ
        · subst hEq
          rw [hL] at hL2; injection hL2 with hStEq; subst hStEq
          refine ⟨ℓ, next, ?_, ?_⟩
          · rw [hM'Eq]; exact mapLookup_streamMapSet_self ℓ next M.streams
          · dsimp only [next]; rw [mapLookup_set_ne hSig]; exact hS2
        · refine ⟨ℓ2, st2, ?_, hS2⟩
          rw [hM'Eq, mapLookup_streamMapSet_ne hEq]; exact hL2
      | none =>
        apply (ext_scopeState_none_iff hP' σ').mpr
        intro ℓ2 st2' hL2'
        rw [hM'Eq] at hL2'
        by_cases hEq : ℓ2 = ℓ
        · subst hEq
          rw [mapLookup_streamMapSet_self] at hL2'
          injection hL2' with hStEq; subst hStEq
          dsimp only [next]; rw [mapLookup_set_ne hSig]
          exact (ext_scopeState_none_iff hP σ').mp hSS2 ℓ sts hL
        · rw [mapLookup_streamMapSet_ne hEq] at hL2'
          exact (ext_scopeState_none_iff hP σ').mp hSS2 ℓ2 st2' hL2'

private theorem ext_bnd_effect {cfg : Config} {M : MatState}
    (hValid : cfg.valid = true) (hP : MatPlacementWF cfg M) (hND : ExtNoDupScopes M)
    {ev : CommittedEvent} (hEv : IsNonInitWellFormedEvent ev)
    {bnd' : BoundaryLocalState}
    (hStream : eventStream ev = bndLog)
    (hApply : applyLocal cfg bndLog (localAt cfg M bndLog) ev =
      { localAt cfg M bndLog with bnd := bnd' }) :
    let M' := applyGlobal cfg M (eventStream ev, ev)
    MatPlacementWF cfg M' ∧
    ExtNoDupScopes M' ∧
    M'.bnd cfg = bnd' ∧
    (∀ q, M'.prinState cfg q = M.prinState cfg q) ∧
    (∀ v, M'.nodeState v = M.nodeState v) ∧
    (∀ v, v ∈ M'.activeNodes ↔ v ∈ M.activeNodes) ∧
    (∀ σ', M'.scopeState σ' = M.scopeState σ') := by
  intro M'
  have hP' : MatPlacementWF cfg M' := applyGlobal_nonInit_preserves_placement cfg M ev hP hEv
  have hND' : ExtNoDupScopes M' := ext_applyGlobal_preserves_noDupScopes cfg M (eventStream ev, ev) hND
  let cur := localAt cfg M bndLog
  let next : StreamState := { cur with bnd := bnd' }
  have hM'Eq : M' = { streams := streamMapSet bndLog next M.streams } := by
    dsimp only [M', applyGlobal]; rw [hStream, hApply]
  have hCurEmpty : ( mapLookup bndLog M.streams = none → cur.nodes = [] ∧ cur.scopes = [] ) := by
    intro hNone
    dsimp only [cur]; unfold localAt; rw [hNone]
    exact ext_initLocal_nonCustom_nodes_scopes hValid (by simp [bndLog])
  refine ⟨hP', hND', ?_, ?_, ?_, ?_, ?_⟩
  · unfold MatState.bnd
    rw [hM'Eq, localAt_streamMapSet_self]
  · intro q
    unfold MatState.prinState
    have hNe : prinLog q ≠ bndLog := by intro h; cases h
    rw [hM'Eq, localAt_streamMapSet_ne cfg M.streams hNe]
  · intro v
    cases hNV : M.nodeState v with
    | some nst =>
      obtain ⟨ℓv, stv, hLv, hNv⟩ := (ext_nodeState_some_iff hP v nst).mp hNV
      apply (ext_nodeState_some_iff hP' v nst).mpr
      by_cases hEq : ℓv = bndLog
      · subst hEq
        have hCur : cur = stv := by dsimp only [cur]; simp [localAt, hLv]
        refine ⟨bndLog, next, ?_, ?_⟩
        · rw [hM'Eq]; exact mapLookup_streamMapSet_self bndLog next M.streams
        · dsimp only [next]; rw [hCur]; exact hNv
      · refine ⟨ℓv, stv, ?_, hNv⟩
        rw [hM'Eq, mapLookup_streamMapSet_ne hEq]; exact hLv
    | none =>
      apply (ext_nodeState_none_iff hP' v).mpr
      intro ℓv stv' hLv'
      rw [hM'Eq] at hLv'
      by_cases hEq : ℓv = bndLog
      · subst hEq
        rw [mapLookup_streamMapSet_self] at hLv'
        injection hLv' with hStEq; subst hStEq
        dsimp only [next]
        cases hLB : mapLookup bndLog M.streams with
        | some stB =>
          have hCur : cur = stB := by dsimp only [cur]; simp [localAt, hLB]
          rw [hCur]; exact (ext_nodeState_none_iff hP v).mp hNV bndLog stB hLB
        | none =>
          rw [(hCurEmpty hLB).1]; rfl
      · rw [mapLookup_streamMapSet_ne hEq] at hLv'
        exact (ext_nodeState_none_iff hP v).mp hNV ℓv stv' hLv'
  · intro v
    rw [activeNodes_iff_lookup hP', activeNodes_iff_lookup hP]
    constructor
    · intro ⟨ℓv, stv', nst, hLv', hNv'⟩
      rw [hM'Eq] at hLv'
      by_cases hEq : ℓv = bndLog
      · subst hEq
        rw [mapLookup_streamMapSet_self] at hLv'
        injection hLv' with hStEq; subst hStEq
        cases hLB : mapLookup bndLog M.streams with
        | some stB =>
          have hCur : cur = stB := by dsimp only [cur]; simp [localAt, hLB]
          dsimp only [next] at hNv'; rw [hCur] at hNv'
          exact ⟨bndLog, stB, nst, hLB, hNv'⟩
        | none =>
          dsimp only [next] at hNv'; rw [(hCurEmpty hLB).1] at hNv'; simp [mapLookup] at hNv'
      · rw [mapLookup_streamMapSet_ne hEq] at hLv'
        exact ⟨ℓv, stv', nst, hLv', hNv'⟩
    · intro ⟨ℓv, stv, nst, hLv, hNv⟩
      by_cases hEq : ℓv = bndLog
      · subst hEq
        have hCur : cur = stv := by dsimp only [cur]; simp [localAt, hLv]
        refine ⟨bndLog, next, nst, ?_, ?_⟩
        · rw [hM'Eq]; exact mapLookup_streamMapSet_self bndLog next M.streams
        · dsimp only [next]; rw [hCur]; exact hNv
      · refine ⟨ℓv, stv, nst, ?_, hNv⟩
        rw [hM'Eq, mapLookup_streamMapSet_ne hEq]; exact hLv
  · intro σ'
    cases hSS : M.scopeState σ' with
    | some sst =>
      obtain ⟨ℓs, sts, hLs, hSs⟩ := (ext_scopeState_some_iff hP σ' sst).mp hSS
      apply (ext_scopeState_some_iff hP' σ' sst).mpr
      by_cases hEq : ℓs = bndLog
      · subst hEq
        have hCur : cur = sts := by dsimp only [cur]; simp [localAt, hLs]
        refine ⟨bndLog, next, ?_, ?_⟩
        · rw [hM'Eq]; exact mapLookup_streamMapSet_self bndLog next M.streams
        · dsimp only [next]; rw [hCur]; exact hSs
      · refine ⟨ℓs, sts, ?_, hSs⟩
        rw [hM'Eq, mapLookup_streamMapSet_ne hEq]; exact hLs
    | none =>
      apply (ext_scopeState_none_iff hP' σ').mpr
      intro ℓs sts' hLs'
      rw [hM'Eq] at hLs'
      by_cases hEq : ℓs = bndLog
      · subst hEq
        rw [mapLookup_streamMapSet_self] at hLs'
        injection hLs' with hStEq; subst hStEq
        dsimp only [next]
        cases hLB : mapLookup bndLog M.streams with
        | some stB =>
          have hCur : cur = stB := by dsimp only [cur]; simp [localAt, hLB]
          rw [hCur]; exact (ext_scopeState_none_iff hP σ').mp hSS bndLog stB hLB
        | none =>
          rw [(hCurEmpty hLB).2]; rfl
      · rw [mapLookup_streamMapSet_ne hEq] at hLs'
        exact (ext_scopeState_none_iff hP σ').mp hSS ℓs sts' hLs'

private theorem ext_prin_effect {cfg : Config} {M : MatState}
    (hValid : cfg.valid = true) (hP : MatPlacementWF cfg M) (hND : ExtNoDupScopes M)
    {ev : CommittedEvent} (hEv : IsNonInitWellFormedEvent ev)
    {p : PrincipalId} {pst' : PrinLocalState}
    (hStream : eventStream ev = prinLog p)
    (hApply : applyLocal cfg (prinLog p) (localAt cfg M (prinLog p)) ev =
      { localAt cfg M (prinLog p) with prins := mapSet p pst' (localAt cfg M (prinLog p)).prins }) :
    let M' := applyGlobal cfg M (eventStream ev, ev)
    MatPlacementWF cfg M' ∧
    ExtNoDupScopes M' ∧
    M'.bnd cfg = M.bnd cfg ∧
    (∀ q, M'.prinState cfg q = if q = p then some pst' else M.prinState cfg q) ∧
    (∀ v, M'.nodeState v = M.nodeState v) ∧
    (∀ v, v ∈ M'.activeNodes ↔ v ∈ M.activeNodes) ∧
    (∀ σ', M'.scopeState σ' = M.scopeState σ') := by
  intro M'
  have hP' : MatPlacementWF cfg M' := applyGlobal_nonInit_preserves_placement cfg M ev hP hEv
  have hND' : ExtNoDupScopes M' := ext_applyGlobal_preserves_noDupScopes cfg M (eventStream ev, ev) hND
  let cur := localAt cfg M (prinLog p)
  let next : StreamState := { cur with prins := mapSet p pst' cur.prins }
  have hM'Eq : M' = { streams := streamMapSet (prinLog p) next M.streams } := by
    dsimp only [M', applyGlobal]; rw [hStream, hApply]
  have hCurEmpty : ( mapLookup (prinLog p) M.streams = none → cur.nodes = [] ∧ cur.scopes = [] ) := by
    intro hNone
    dsimp only [cur]; unfold localAt; rw [hNone]
    exact ext_initLocal_nonCustom_nodes_scopes hValid (by simp [prinLog])
  refine ⟨hP', hND', ?_, ?_, ?_, ?_, ?_⟩
  · unfold MatState.bnd
    have hNe : bndLog ≠ prinLog p := by intro h; cases h
    rw [hM'Eq, localAt_streamMapSet_ne cfg M.streams hNe]
  · intro q
    unfold MatState.prinState
    by_cases hEq : q = p
    · subst hEq
      simp only [↓reduceIte]
      rw [hM'Eq, localAt_streamMapSet_self]
      dsimp only [next]; exact mapLookup_set_self q pst' cur.prins
    · simp only [hEq, ↓reduceIte]
      have hNeL : prinLog q ≠ prinLog p := by
        cases q; cases p; intro h; simp [prinLog] at h; subst h; exact hEq rfl
      rw [hM'Eq, localAt_streamMapSet_ne cfg M.streams hNeL]
  · intro v
    cases hNV : M.nodeState v with
    | some nst =>
      obtain ⟨ℓv, stv, hLv, hNv⟩ := (ext_nodeState_some_iff hP v nst).mp hNV
      apply (ext_nodeState_some_iff hP' v nst).mpr
      by_cases hEq : ℓv = prinLog p
      · subst hEq
        have hCur : cur = stv := by dsimp only [cur]; simp [localAt, hLv]
        refine ⟨prinLog p, next, ?_, ?_⟩
        · rw [hM'Eq]; exact mapLookup_streamMapSet_self (prinLog p) next M.streams
        · dsimp only [next]; rw [hCur]; exact hNv
      · refine ⟨ℓv, stv, ?_, hNv⟩
        rw [hM'Eq, mapLookup_streamMapSet_ne hEq]; exact hLv
    | none =>
      apply (ext_nodeState_none_iff hP' v).mpr
      intro ℓv stv' hLv'
      rw [hM'Eq] at hLv'
      by_cases hEq : ℓv = prinLog p
      · subst hEq
        rw [mapLookup_streamMapSet_self] at hLv'
        injection hLv' with hStEq; subst hStEq
        dsimp only [next]
        cases hLP : mapLookup (prinLog p) M.streams with
        | some stP =>
          have hCur : cur = stP := by dsimp only [cur]; simp [localAt, hLP]
          rw [hCur]; exact (ext_nodeState_none_iff hP v).mp hNV (prinLog p) stP hLP
        | none =>
          rw [(hCurEmpty hLP).1]; rfl
      · rw [mapLookup_streamMapSet_ne hEq] at hLv'
        exact (ext_nodeState_none_iff hP v).mp hNV ℓv stv' hLv'
  · intro v
    rw [activeNodes_iff_lookup hP', activeNodes_iff_lookup hP]
    constructor
    · intro ⟨ℓv, stv', nst, hLv', hNv'⟩
      rw [hM'Eq] at hLv'
      by_cases hEq : ℓv = prinLog p
      · subst hEq
        rw [mapLookup_streamMapSet_self] at hLv'
        injection hLv' with hStEq; subst hStEq
        cases hLP : mapLookup (prinLog p) M.streams with
        | some stP =>
          have hCur : cur = stP := by dsimp only [cur]; simp [localAt, hLP]
          dsimp only [next] at hNv'; rw [hCur] at hNv'
          exact ⟨prinLog p, stP, nst, hLP, hNv'⟩
        | none =>
          dsimp only [next] at hNv'; rw [(hCurEmpty hLP).1] at hNv'; simp [mapLookup] at hNv'
      · rw [mapLookup_streamMapSet_ne hEq] at hLv'
        exact ⟨ℓv, stv', nst, hLv', hNv'⟩
    · intro ⟨ℓv, stv, nst, hLv, hNv⟩
      by_cases hEq : ℓv = prinLog p
      · subst hEq
        have hCur : cur = stv := by dsimp only [cur]; simp [localAt, hLv]
        refine ⟨prinLog p, next, nst, ?_, ?_⟩
        · rw [hM'Eq]; exact mapLookup_streamMapSet_self (prinLog p) next M.streams
        · dsimp only [next]; rw [hCur]; exact hNv
      · refine ⟨ℓv, stv, nst, ?_, hNv⟩
        rw [hM'Eq, mapLookup_streamMapSet_ne hEq]; exact hLv
  · intro σ'
    cases hSS : M.scopeState σ' with
    | some sst =>
      obtain ⟨ℓs, sts, hLs, hSs⟩ := (ext_scopeState_some_iff hP σ' sst).mp hSS
      apply (ext_scopeState_some_iff hP' σ' sst).mpr
      by_cases hEq : ℓs = prinLog p
      · subst hEq
        have hCur : cur = sts := by dsimp only [cur]; simp [localAt, hLs]
        refine ⟨prinLog p, next, ?_, ?_⟩
        · rw [hM'Eq]; exact mapLookup_streamMapSet_self (prinLog p) next M.streams
        · dsimp only [next]; rw [hCur]; exact hSs
      · refine ⟨ℓs, sts, ?_, hSs⟩
        rw [hM'Eq, mapLookup_streamMapSet_ne hEq]; exact hLs
    | none =>
      apply (ext_scopeState_none_iff hP' σ').mpr
      intro ℓs sts' hLs'
      rw [hM'Eq] at hLs'
      by_cases hEq : ℓs = prinLog p
      · subst hEq
        rw [mapLookup_streamMapSet_self] at hLs'
        injection hLs' with hStEq; subst hStEq
        dsimp only [next]
        cases hLP : mapLookup (prinLog p) M.streams with
        | some stP =>
          have hCur : cur = stP := by dsimp only [cur]; simp [localAt, hLP]
          rw [hCur]; exact (ext_scopeState_none_iff hP σ').mp hSS (prinLog p) stP hLP
        | none =>
          rw [(hCurEmpty hLP).2]; rfl
      · rw [mapLookup_streamMapSet_ne hEq] at hLs'
        exact (ext_scopeState_none_iff hP σ').mp hSS ℓs sts' hLs'

private theorem ext_findSome_eq_some_mem {α β : Type} {xs : List α} {f : α → Option β} {y : β}
    (h : xs.findSome? f = some y) : ∃ x ∈ xs, f x = some y := by
  induction xs with
  | nil => simp [List.findSome?] at h
  | cons hd tl ih =>
    simp only [List.findSome?] at h
    cases hHd : f hd with
    | some v =>
      rw [hHd] at h; injection h with hV; subst hV
      exact ⟨hd, List.Mem.head tl, hHd⟩
    | none =>
      rw [hHd] at h
      obtain ⟨x, hx, hfx⟩ := ih h
      exact ⟨x, List.Mem.tail _ hx, hfx⟩

private theorem ext_findSome_eq_none_forall {α β : Type} {xs : List α} {f : α → Option β}
    (h : xs.findSome? f = none) : ∀ x ∈ xs, f x = none := by
  induction xs with
  | nil => intro _ hm; cases hm
  | cons hd tl ih =>
    simp only [List.findSome?] at h
    cases hHd : f hd with
    | some _ => rw [hHd] at h; cases h
    | none =>
      rw [hHd] at h
      intro x hx
      cases List.mem_cons.mp hx with
      | inl hEq => subst hEq; exact hHd
      | inr hTl => exact ih h x hTl

private theorem ext_findScopeBoundaryReq_none {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) (hND : ExtNoDupScopes M)
    (reqId : ReqId)
    (hEmpty : ∀ σ sst, M.scopeState σ = some sst → sst.boundaryReqs = []) :
    M.findScopeBoundaryReq reqId = none := by
  unfold MatState.findScopeBoundaryReq
  have hGo : ∀ ms, (∀ p ∈ ms, p ∈ M.streams) →
      MatState.findScopeBoundaryReq.go reqId ms = none := by
    intro ms
    induction ms with
    | nil => intro _; rfl
    | cons hd tl ih =>
      rcases hd with ⟨ℓ, st⟩
      intro hSub
      unfold MatState.findScopeBoundaryReq.go
      have hL := (SortedStreams_mem_iff_lookup hP.sorted).mp (hSub (ℓ, st) (List.Mem.head tl))
      split
      · rename_i σ req hFS
        obtain ⟨⟨σ', sst'⟩, hMemSc, hF⟩ := ext_findSome_eq_some_mem hFS
        dsimp only at hF
        have hS := ext_noDupKeys_mem_lookup (hND ℓ st hL) hMemSc
        have hSS := scopeState_eq_of_placement hP hL hS
        rw [hEmpty σ' sst' hSS] at hF
        simp [mapLookup] at hF
      · exact ih (fun p hp => hSub p (List.Mem.tail _ hp))
  exact hGo M.streams (fun _ hp => hp)

private theorem ext_findOpenFrame_none {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) (hND : ExtNoDupScopes M)
    (invId : InvId)
    (hEmpty : ∀ σ sst, M.scopeState σ = some sst → mapLookup invId sst.invFrames = none) :
    M.findOpenFrame invId = none := by
  unfold MatState.findOpenFrame
  have hGo : ∀ ms, (∀ p ∈ ms, p ∈ M.streams) →
      MatState.findOpenFrame.go invId ms = none := by
    intro ms
    induction ms with
    | nil => intro _; rfl
    | cons hd tl ih =>
      rcases hd with ⟨ℓ, st⟩
      intro hSub
      unfold MatState.findOpenFrame.go
      have hL := (SortedStreams_mem_iff_lookup hP.sorted).mp (hSub (ℓ, st) (List.Mem.head tl))
      split
      · rename_i σ ctx hFS
        obtain ⟨⟨σ', sst'⟩, hMemSc, hF⟩ := ext_findSome_eq_some_mem hFS
        dsimp only at hF
        have hS := ext_noDupKeys_mem_lookup (hND ℓ st hL) hMemSc
        have hSS := scopeState_eq_of_placement hP hL hS
        rw [hEmpty σ' sst' hSS] at hF
        cases hF
      · exact ih (fun p hp => hSub p (List.Mem.tail _ hp))
  exact hGo M.streams (fun _ hp => hp)

private theorem ext_findOpenFrame_some {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) (hND : ExtNoDupScopes M)
    {invId : InvId} {σH : ScopeId} {sstH : ScopeLocalState} {ctx : InvCtx}
    (hSH : M.scopeState σH = some sstH)
    (hLookF : mapLookup invId sstH.invFrames = some ctx)
    (hOther : ∀ σ sst, σ ≠ σH → M.scopeState σ = some sst → mapLookup invId sst.invFrames = none) :
    M.findOpenFrame invId = some (sstH.homeLog, σH, ctx) := by
  obtain ⟨ℓH, stH, hLH, hScH⟩ := (ext_scopeState_some_iff hP σH sstH).mp hSH
  have hHomeH : sstH.homeLog = ℓH := hP.scopeHome ℓH stH σH sstH hLH hScH
  have hMemH : (ℓH, stH) ∈ M.streams := (SortedStreams_mem_iff_lookup hP.sorted).mpr hLH
  have hMemScH : (σH, sstH) ∈ stH.scopes := mapLookup_some_mem hScH
  unfold MatState.findOpenFrame
  rw [hHomeH]
  have hGo : ∀ ms, (∀ p ∈ ms, p ∈ M.streams) → (ℓH, stH) ∈ ms →
      MatState.findOpenFrame.go invId ms = some (ℓH, σH, ctx) := by
    intro ms
    induction ms with
    | nil => intro _ hM; cases hM
    | cons hd tl ih =>
      rcases hd with ⟨ℓ, st⟩
      intro hSub hM
      unfold MatState.findOpenFrame.go
      have hL := (SortedStreams_mem_iff_lookup hP.sorted).mp (hSub (ℓ, st) (List.Mem.head tl))
      by_cases hEqL : ℓ = ℓH
      · subst hEqL
        rw [hLH] at hL; injection hL with hStEq; subst hStEq
        split
        · rename_i σ c hFS
          obtain ⟨⟨σ', sst'⟩, hMemSc, hF⟩ := ext_findSome_eq_some_mem hFS
          dsimp only at hF
          have hS := ext_noDupKeys_mem_lookup (hND ℓ stH hLH) hMemSc
          have hSS := scopeState_eq_of_placement hP hLH hS
          by_cases hEqS : σ' = σH
          · subst hEqS
            rw [hSH] at hSS; injection hSS with hSstEq; subst hSstEq
            simp [hLookF, hHomeH] at hF
            rcases hF with ⟨rfl, rfl⟩
            rfl
          · rw [hOther σ' sst' hEqS hSS] at hF; cases hF
        · rename_i hFSNone
          have hCon := ext_findSome_eq_none_forall hFSNone (σH, sstH) hMemScH
          dsimp only at hCon
          simp [hLookF, hHomeH] at hCon
      · split
        · rename_i σ c hFS
          obtain ⟨⟨σ', sst'⟩, hMemSc, hF⟩ := ext_findSome_eq_some_mem hFS
          dsimp only at hF
          have hS := ext_noDupKeys_mem_lookup (hND ℓ st hL) hMemSc
          have hSS := scopeState_eq_of_placement hP hL hS
          have hNeS : σ' ≠ σH := by
            intro hEqS; subst hEqS
            rw [hSH] at hSS; injection hSS with hSstEq; subst hSstEq
            have hH2 := hP.scopeHome ℓ st σ' sstH hL hS
            exact hEqL (hH2.symm.trans hHomeH)
          rw [hOther σ' sst' hNeS hSS] at hF; cases hF
        · cases List.mem_cons.mp hM with
          | inl hEqP => injection hEqP with h1 _; exact absurd h1.symm hEqL
          | inr hTl => exact ih (fun p hp => hSub p (List.Mem.tail _ hp)) hTl
  exact hGo M.streams (fun _ hp => hp) hMemH

private theorem ext_lookupReadableArtifact_some {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M)
    {α : ActorId} {chain? : Option (List DelegationId)}
    {σ0 : ScopeId} {sst0 : ScopeLocalState} {eMin ew : Nat} {d : Digest} {art : Artifact}
    (hS0 : M.scopeState σ0 = some sst0)
    (hRead0 : checkScopeRead cfg M α chain? σ0 = some eMin)
    (hArt0 : mapLookup d sst0.scopeArtifacts = some (art, ew))
    (hGe : ew ≥ eMin)
    (hOther : ∀ σ sst, σ ≠ σ0 → M.scopeState σ = some sst → mapLookup d sst.scopeArtifacts = none) :
    lookupReadableArtifact cfg M α chain? d = some art := by
  unfold lookupReadableArtifact
  obtain ⟨ℓ0, st0, hL0, hSc0⟩ := (ext_scopeState_some_iff hP σ0 sst0).mp hS0
  have hMem0 : σ0 ∈ M.activeScopes := (activeScopes_iff_lookup hP σ0).mpr ⟨ℓ0, st0, sst0, hL0, hSc0⟩
  apply ext_list_findSome_consistent
  · refine ⟨σ0, hMem0, ?_⟩
    simp [hRead0, hS0, hArt0, hGe]
  · intro σ hMem
    by_cases hEq : σ = σ0
    · subst hEq
      exact Or.inr (by simp [hRead0, hS0, hArt0, hGe])
    · obtain ⟨ℓ, st, sst, hL, hSc⟩ := (activeScopes_iff_lookup hP σ).mp hMem
      have hSS := scopeState_eq_of_placement hP hL hSc
      rw [hSS]
      cases checkScopeRead cfg M α chain? σ with
      | none => exact Or.inl rfl
      | some _ =>
        dsimp only
        rw [hOther σ sst hEq hSS]
        exact Or.inl rfl

private theorem ext_verArt_findSome {cfg : Config} {M : MatState}
    (hP : MatPlacementWF cfg M) (hND : ExtNoDupScopes M)
    {σ0 : ScopeId} {sst0 : ScopeLocalState} {dVer : Digest} {artVer : Artifact} {ew : Nat}
    (hS0 : M.scopeState σ0 = some sst0)
    (hArt0 : mapLookup dVer sst0.scopeArtifacts = some (artVer, ew))
    (hKind : artVer.kind = .verifier)
    (hOther : ∀ σ sst, σ ≠ σ0 → M.scopeState σ = some sst → mapLookup dVer sst.scopeArtifacts = none) :
    (M.allScopes.findSome? fun (_, sst) =>
      match mapLookup dVer sst.scopeArtifacts with
      | some (art, _) => if art.kind == .verifier then some art else none
      | none => none) = some artVer := by
  obtain ⟨ℓ0, st0, hL0, hSc0⟩ := (ext_scopeState_some_iff hP σ0 sst0).mp hS0
  have hMemAll0 : (σ0, sst0) ∈ M.allScopes := by
    unfold MatState.allScopes
    rw [List.mem_flatMap]
    exact ⟨(ℓ0, st0), (SortedStreams_mem_iff_lookup hP.sorted).mpr hL0, mapLookup_some_mem hSc0⟩
  apply ext_list_findSome_consistent
  · refine ⟨(σ0, sst0), hMemAll0, ?_⟩
    dsimp only; simp [hArt0, hKind]
  · intro ⟨σ, sst⟩ hMemAll
    dsimp only
    have hSS := ext_mem_allScopes_scopeState hP hND hMemAll
    by_cases hEq : σ = σ0
    · subst hEq
      rw [hS0] at hSS; injection hSS with hSstEq; subst hSstEq
      exact Or.inr (by simp [hArt0, hKind])
    · rw [hOther σ sst hEq hSS]
      exact Or.inl rfl

private theorem ext_mem_setUnion_left {α : Type} [DecidableEq α] {x : α} {l1 l2 : List α}
    (h : x ∈ l1) : x ∈ setUnion l1 l2 :=
  (mem_setUnion x l1 l2).mpr (Or.inl h)

private theorem ext_admin_rootAuth {cfg : Config} {M : MatState}
    {p : PrincipalId} {σ : ScopeId} {sst : ScopeLocalState}
    (hSc : M.scopeState σ = some sst) (hAdm : p ∈ sst.admins) :
    σ ∈ (rootAuthOnScope cfg M p σ).readScopes ∧
    σ ∈ (rootAuthOnScope cfg M p σ).writeScopes ∧
    σ ∈ (rootAuthOnScope cfg M p σ).managePolicyScopes := by
  unfold rootAuthOnScope
  rw [hSc]
  dsimp only
  simp only [hAdm, ↓reduceIte, CapMask.join, mem_dedup]
  refine ⟨?_, ?_, ?_⟩
  · apply ext_mem_setUnion_left; rw [mem_dedup]; apply ext_mem_setUnion_left; simp [scopeMaxAuthority]
  · apply ext_mem_setUnion_left; rw [mem_dedup]; apply ext_mem_setUnion_left; simp [scopeMaxAuthority]
  · apply ext_mem_setUnion_left; rw [mem_dedup]; apply ext_mem_setUnion_left; simp [scopeMaxAuthority]

private theorem ext_initMat_bnd (cfg : Config) :
    (initMat cfg).bnd cfg =
      { clock := 0
        enrolledPrincipals := dedup (cfg.initPrincipals.map (·.1))
        enrollPolicy := d0Enroll
        pendingAuth := []
        usedReqIds := [] } := by
  unfold MatState.bnd
  rw [localAt_initMat]
  simp [initLocal]

private theorem ext_foldr_initPrin {ps : List (PrincipalId × List CredRule × PubKey)}
    (hND : noDupList (ps.map (·.1)) = true)
    {p : PrincipalId} {bind : List CredRule} {pkRec : PubKey}
    (hMem : (p, bind, pkRec) ∈ ps) :
    mapLookup p
      (ps.foldr (fun (q, b, k) (acc : List (PrincipalId × PrinLocalState)) =>
        if prinLog q == prinLog p then
          mapSet q ({ authBinding := dedup b, prinRecKey := k, prinNonce := 0, sessions := [], heldLinks := [] } : PrinLocalState) acc
        else acc) []) =
      some ({ authBinding := dedup bind, prinRecKey := pkRec, prinNonce := 0, sessions := [], heldLinks := [] } : PrinLocalState) := by
  induction ps with
  | nil => cases hMem
  | cons hd tl ih =>
    rcases hd with ⟨q, b, k⟩
    simp only [List.map_cons, noDupList, Bool.and_eq_true, Bool.not_eq_true',
      decide_eq_false_iff_not] at hND
    rcases hND with ⟨hNotInTl, hNDTl⟩
    cases List.mem_cons.mp hMem with
    | inl hEq =>
      injection hEq with h1 h2; injection h2 with h2 h3
      subst h1 h2 h3
      simp
    | inr hTl =>
      have hNe : q ≠ p := by
        intro hEq; subst hEq
        exact hNotInTl (List.mem_map.mpr ⟨(q, bind, pkRec), hTl, rfl⟩)
      have hNeLog : (prinLog q == prinLog p) = false := by
        apply beq_eq_false_iff_ne.mpr
        cases q; cases p; intro h; simp [prinLog] at h; subst h; exact hNe rfl
      dsimp only [List.foldr]
      rw [hNeLog]
      simp only [Bool.false_eq_true, ↓reduceIte]
      exact ih hNDTl hTl

private theorem ext_initMat_prinState_mem {cfg : Config} (hValid : cfg.valid = true)
    {p : PrincipalId} {bind : List CredRule} {pkRec : PubKey}
    (hMem : (p, bind, pkRec) ∈ cfg.initPrincipals) :
    (initMat cfg).prinState cfg p =
      some { authBinding := dedup bind, prinRecKey := pkRec, prinNonce := 0, sessions := [], heldLinks := [] } ∧
    p ∈ (initMat cfg).activePrincipals cfg := by
  obtain ⟨_, _, _, _, _, _, _, _, hNDP, _⟩ := ext_valid_customStreams hValid
  refine ⟨?_, ?_⟩
  · unfold MatState.prinState
    rw [localAt_initMat]
    unfold initLocal
    dsimp only
    exact ext_foldr_initPrin hNDP hMem
  · unfold MatState.activePrincipals
    rw [ext_initMat_bnd, mem_dedup]
    exact List.mem_map.mpr ⟨(p, bind, pkRec), hMem, rfl⟩

private theorem ext_initMat_node_and_scopes {cfg : Config} (hValid : cfg.valid = true) :
    let M0 := initMat cfg
    (∀ v, M0.nodeState v =
      if v = v0 then
        some { homeLog := cfg.v0NodeLog
               privScope := cfg.v0PrivScope
               expScope := cfg.v0ExpScope
               inbScope := cfg.v0InbScope
               recoveryAnchors := cfg.initV0Anchors
               recoveryEpoch := 0 }
      else none) ∧
    (∀ v, v ∈ M0.activeNodes ↔ v = v0) ∧
    M0.scopeState cfg.v0PrivScope =
      some (mkInitialScopeState cfg.v0PrivLog v0 .priv d0VisPriv none cfg.initV0Admins []) ∧
    M0.scopeState cfg.v0ExpScope =
      some (mkInitialScopeState cfg.v0ExpLog v0 .exp Visibility.publicAuth (some 0) cfg.initV0Admins []) ∧
    M0.scopeState cfg.v0InbScope =
      some (mkInitialScopeState cfg.v0InbLog v0 .inb d0VisInb none cfg.initV0Admins []) ∧
    (∀ σ, σ ≠ cfg.v0PrivScope → σ ≠ cfg.v0ExpScope → σ ≠ cfg.v0InbScope →
      M0.scopeState σ = none) := by
  intro M0
  have hP0 : MatPlacementWF cfg M0 := initMat_placementWF cfg hValid
  obtain ⟨_, _, _, _, _, _, _, _, _, hNDS⟩ := ext_valid_customStreams hValid
  obtain ⟨hPrivNeExp, hPrivNeInb, hExpNeInb⟩ := noDupList3_distinct hNDS
  have hGenNode : cfg.v0NodeLog ∈ genesisStreams cfg := by
    unfold genesisStreams; rw [mem_dedup, List.mem_append]; exact Or.inl (by simp)
  have hGenPriv : cfg.v0PrivLog ∈ genesisStreams cfg := by
    unfold genesisStreams; rw [mem_dedup, List.mem_append]; exact Or.inl (by simp)
  have hGenExp : cfg.v0ExpLog ∈ genesisStreams cfg := by
    unfold genesisStreams; rw [mem_dedup, List.mem_append]; exact Or.inl (by simp)
  have hGenInb : cfg.v0InbLog ∈ genesisStreams cfg := by
    unfold genesisStreams; rw [mem_dedup, List.mem_append]; exact Or.inl (by simp)
  have hLookNodeStream : mapLookup cfg.v0NodeLog M0.streams = some (initLocal cfg cfg.v0NodeLog) := by
    dsimp only [M0]; rw [mapLookup_initMat]; simp [hGenNode]
  have hLookPrivStream : mapLookup cfg.v0PrivLog M0.streams = some (initLocal cfg cfg.v0PrivLog) := by
    dsimp only [M0]; rw [mapLookup_initMat]; simp [hGenPriv]
  have hLookExpStream : mapLookup cfg.v0ExpLog M0.streams = some (initLocal cfg cfg.v0ExpLog) := by
    dsimp only [M0]; rw [mapLookup_initMat]; simp [hGenExp]
  have hLookInbStream : mapLookup cfg.v0InbLog M0.streams = some (initLocal cfg cfg.v0InbLog) := by
    dsimp only [M0]; rw [mapLookup_initMat]; simp [hGenInb]
  have hNodeOnlyV0 : ∀ ℓ st v nst,
      mapLookup ℓ M0.streams = some st → mapLookup v st.nodes = some nst → v = v0 := by
    intro ℓ st v nst hL hN
    dsimp only [M0] at hL
    rw [mapLookup_initMat] at hL
    split at hL
    · injection hL with hSt; subst hSt
      unfold initLocal at hN; dsimp only at hN
      split at hN
      · simp [mapLookup] at hN
        exact hN.1
      · simp [mapLookup] at hN
    · cases hL
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro v
    by_cases hv : v = v0
    · subst hv
      simp only [↓reduceIte]
      apply nodeState_eq_of_placement hP0 hLookNodeStream
      simp [initLocal, mapLookup]
    · simp only [hv, ↓reduceIte]
      apply (ext_nodeState_none_iff hP0 v).mpr
      intro ℓ st hL
      cases hN : mapLookup v st.nodes with
      | none => rfl
      | some nst => exact absurd (hNodeOnlyV0 ℓ st v nst hL hN) hv
  · intro v
    rw [activeNodes_iff_lookup hP0]
    constructor
    · intro ⟨ℓ, st, nst, hL, hN⟩
      exact hNodeOnlyV0 ℓ st v nst hL hN
    · intro hv; subst hv
      obtain ⟨st0, nst0, hL0, hN0⟩ := hP0.v0Present
      exact ⟨nst0.homeLog, st0, nst0, hL0, hN0⟩
  · apply scopeState_eq_of_placement hP0 hLookPrivStream
    unfold initLocal; simp only [beq_self_eq_true, ↓reduceIte]
    by_cases hE : (cfg.v0ExpLog == cfg.v0PrivLog) = true
    · by_cases hI : (cfg.v0InbLog == cfg.v0PrivLog) = true
      · simp [hE, hI, mapLookup_set_ne hPrivNeInb, mapLookup_set_ne hPrivNeExp]
      · have hIF : (cfg.v0InbLog == cfg.v0PrivLog) = false := Bool.eq_false_iff.mpr hI
        simp [hE, hIF, mapLookup_set_ne hPrivNeExp]
    · have hEF : (cfg.v0ExpLog == cfg.v0PrivLog) = false := Bool.eq_false_iff.mpr hE
      by_cases hI : (cfg.v0InbLog == cfg.v0PrivLog) = true
      · simp [hEF, hI, mapLookup_set_ne hPrivNeInb]
      · have hIF : (cfg.v0InbLog == cfg.v0PrivLog) = false := Bool.eq_false_iff.mpr hI
        simp [hEF, hIF]
  · apply scopeState_eq_of_placement hP0 hLookExpStream
    unfold initLocal; simp only [beq_self_eq_true, ↓reduceIte]
    by_cases hI : (cfg.v0InbLog == cfg.v0ExpLog) = true
    · simp [hI, mapLookup_set_ne hExpNeInb]
    · have hIF : (cfg.v0InbLog == cfg.v0ExpLog) = false := Bool.eq_false_iff.mpr hI
      simp [hIF]
  · apply scopeState_eq_of_placement hP0 hLookInbStream
    unfold initLocal; simp
  · intro σ hNeP hNeE hNeI
    apply (ext_scopeState_none_iff hP0 σ).mpr
    intro ℓ st hL
    dsimp only [M0] at hL
    rw [mapLookup_initMat] at hL
    split at hL
    · injection hL with hSt; subst hSt
      unfold initLocal; dsimp only
      by_cases hI : (cfg.v0InbLog == ℓ) = true
      · simp only [hI, ↓reduceIte, mapLookup_set_ne hNeI]
        by_cases hE : (cfg.v0ExpLog == ℓ) = true
        · simp only [hE, ↓reduceIte, mapLookup_set_ne hNeE]
          by_cases hP : (cfg.v0PrivLog == ℓ) = true
          · simp [hP, mapLookup_set_ne hNeP, mapLookup]
          · have hPF : (cfg.v0PrivLog == ℓ) = false := Bool.eq_false_iff.mpr hP
            simp [hPF, mapLookup]
        · have hEF : (cfg.v0ExpLog == ℓ) = false := Bool.eq_false_iff.mpr hE
          simp only [hEF, Bool.false_eq_true, ↓reduceIte]
          by_cases hP : (cfg.v0PrivLog == ℓ) = true
          · simp [hP, mapLookup_set_ne hNeP, mapLookup]
          · have hPF : (cfg.v0PrivLog == ℓ) = false := Bool.eq_false_iff.mpr hP
            simp [hPF, mapLookup]
      · have hIF : (cfg.v0InbLog == ℓ) = false := Bool.eq_false_iff.mpr hI
        simp only [hIF, Bool.false_eq_true, ↓reduceIte]
        by_cases hE : (cfg.v0ExpLog == ℓ) = true
        · simp only [hE, ↓reduceIte, mapLookup_set_ne hNeE]
          by_cases hP : (cfg.v0PrivLog == ℓ) = true
          · simp [hP, mapLookup_set_ne hNeP, mapLookup]
          · have hPF : (cfg.v0PrivLog == ℓ) = false := Bool.eq_false_iff.mpr hP
            simp [hPF, mapLookup]
        · have hEF : (cfg.v0ExpLog == ℓ) = false := Bool.eq_false_iff.mpr hE
          simp only [hEF, Bool.false_eq_true, ↓reduceIte]
          by_cases hP : (cfg.v0PrivLog == ℓ) = true
          · simp [hP, mapLookup_set_ne hNeP, mapLookup]
          · have hPF : (cfg.v0PrivLog == ℓ) = false := Bool.eq_false_iff.mpr hP
            simp [hPF, mapLookup]
    · cases hL

private theorem ext_bootOp_step {s : State}
    (hValid : s.cfg.valid = true) (hP : MatPlacementWF s.cfg s.mat) (hND : ExtNoDupScopes s.mat)
    {p : PrincipalId} {sk : PrivKey} {pst : PrinLocalState}
    (hAct : p ∈ s.mat.activePrincipals s.cfg)
    (hPrin : s.mat.prinState s.cfg p = some pst)
    (hBoot : CredRule.bootKey ⟨sk.id⟩ ∈ pst.authBinding)
    {op : CoreOp} {σ : ScopeId} {sst sst' : ScopeLocalState} {ev : CommittedEvent}
    (hExec : execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
      true none none .directOrDelegated op = some ([ev], 0))
    (hEvWF : IsNonInitWellFormedEvent ev)
    (hSc : s.mat.scopeState σ = some sst)
    (hStream : eventStream ev = sst.homeLog)
    (hCust : isCustomStream sst.homeLog = true)
    (hApplyEv : ∀ M1 : MatState, M1.scopeState σ = some sst → MatPlacementWF s.cfg M1 →
      applyLocal s.cfg sst.homeLog (localAt s.cfg M1 sst.homeLog) ev =
        { localAt s.cfg M1 sst.homeLog with scopes := mapSet σ sst' (localAt s.cfg M1 sst.homeLog).scopes }) :
    let lbl := Label.lblPrincipal p (.bootSig ⟨sk.id⟩ ⟨sk, .msgBoot p pst.prinNonce op⟩) op
    ∃ s' : State,
      step s lbl = some s' ∧
      s'.cfg = s.cfg ∧
      MatPlacementWF s'.cfg s'.mat ∧
      ExtNoDupScopes s'.mat ∧
      s'.mat.bnd s'.cfg = s.mat.bnd s.cfg ∧
      (∀ q, s'.mat.prinState s'.cfg q =
        if q = p then some { pst with prinNonce := pst.prinNonce + 1 } else s.mat.prinState s.cfg q) ∧
      (∀ v, s'.mat.nodeState v = s.mat.nodeState v) ∧
      (∀ v, v ∈ s'.mat.activeNodes ↔ v ∈ s.mat.activeNodes) ∧
      (∀ σ', s'.mat.scopeState σ' = if σ' = σ then some sst' else s.mat.scopeState σ') := by
  intro lbl
  let evN := CommittedEvent.evIncPrinNonce (prinLog p) p
  have hStep : step s lbl = some (commitEvents s [evN, ev]) := by
    dsimp only [lbl]; unfold step; dsimp only
    have hAuth : verifyDirectPrinAuth s.cfg s.mat p
        (.bootSig ⟨sk.id⟩ ⟨sk, .msgBoot p pst.prinNonce op⟩) op = some [evN] := by
      unfold verifyDirectPrinAuth
      simp [hAct, hPrin, hBoot, verifySig, evN]
    rw [hAuth]; dsimp only
    rw [hExec]; rfl
  let s' := commitEvents s [evN, ev]
  have hMatSplit : s'.mat =
      applyGlobal s.cfg (applyGlobal s.cfg s.mat (eventStream evN, evN)) (eventStream ev, ev) := rfl
  have hEvNWF : IsNonInitWellFormedEvent evN := by
    refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; dsimp only [evN] at h; cases h)
  have hApplyN : applyLocal s.cfg (prinLog p) (localAt s.cfg s.mat (prinLog p)) evN =
      { localAt s.cfg s.mat (prinLog p) with
        prins := mapSet p { pst with prinNonce := pst.prinNonce + 1 } (localAt s.cfg s.mat (prinLog p)).prins } := by
    unfold MatState.prinState at hPrin
    dsimp only [evN]
    unfold applyLocal
    simp [eventStream, hPrin]
  obtain ⟨hP1, hND1, hBnd1, hPrin1, hNode1, hActN1, hSc1⟩ :=
    ext_prin_effect hValid hP hND hEvNWF (p := p) (pst' := { pst with prinNonce := pst.prinNonce + 1 }) rfl hApplyN
  let M1 := applyGlobal s.cfg s.mat (eventStream evN, evN)
  have hScM1 : M1.scopeState σ = some sst := (hSc1 σ).trans hSc
  obtain ⟨hP2, hND2, hBnd2, hPrin2, hNode2, hActN2, hSc2⟩ :=
    ext_customScope_effect hP1 hND1 hEvWF hScM1 hStream hCust (hApplyEv M1 hScM1 hP1)
  refine ⟨s', hStep, rfl, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [commitEvents_cfg, hMatSplit]; exact hP2
  · rw [hMatSplit]; exact hND2
  · rw [commitEvents_cfg, hMatSplit]; exact hBnd2.trans hBnd1
  · intro q; rw [commitEvents_cfg, hMatSplit]; exact (hPrin2 q).trans (hPrin1 q)
  · intro v; rw [hMatSplit]; exact (hNode2 v).trans (hNode1 v)
  · intro v; rw [hMatSplit]; exact (hActN2 v).trans (hActN1 v)
  · intro σ'; rw [hMatSplit, hSc2 σ']
    split
    · rfl
    · exact hSc1 σ'

private def ExtStreamBound (B : Nat) (M : MatState) : Prop :=
  ∀ ℓ st, mapLookup ℓ M.streams = some st → ℓ.kind ≤ B

private theorem ext_initMat_streamBound {cfg : Config} {B : Nat}
    (hB3 : 3 ≤ B)
    (hBN : cfg.v0NodeLog.kind ≤ B)
    (hBP : cfg.v0PrivLog.kind ≤ B)
    (hBE : cfg.v0ExpLog.kind ≤ B)
    (hBI : cfg.v0InbLog.kind ≤ B) :
    ExtStreamBound B (initMat cfg) := by
  intro ℓ st hL
  rw [mapLookup_initMat] at hL
  split at hL
  · rename_i hGen
    unfold genesisStreams at hGen
    rw [mem_dedup, List.mem_append] at hGen
    cases hGen with
    | inl hHead =>
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hHead
      rcases hHead with rfl | rfl | rfl | rfl | rfl
      · simp [bndLog]
      · exact hBN
      · exact hBP
      · exact hBE
      · exact hBI
    | inr hPrin =>
      rw [List.mem_map] at hPrin
      obtain ⟨⟨p, _, _⟩, _, hEq⟩ := hPrin
      subst hEq; simp [prinLog]; omega
  · cases hL

private theorem ext_applyGlobal_streamBound {cfg : Config} {B : Nat} {M : MatState}
    (hSB : ExtStreamBound B M) {ℓ0 : LogId} {ev : CommittedEvent} (hL0 : ℓ0.kind ≤ B) :
    ExtStreamBound B (applyGlobal cfg M (ℓ0, ev)) := by
  intro ℓ st hL
  unfold applyGlobal at hL; dsimp only at hL
  by_cases hEq : ℓ = ℓ0
  · subst hEq; exact hL0
  · rw [mapLookup_streamMapSet_ne hEq] at hL
    exact hSB ℓ st hL

private theorem ext_commitEvents_streamBound {s : State} {B : Nat}
    (hSB : ExtStreamBound B s.mat) {evs : List CommittedEvent}
    (hAll : ∀ e ∈ evs, (eventStream e).kind ≤ B) :
    ExtStreamBound B (commitEvents s evs).mat := by
  unfold commitEvents; dsimp only
  suffices ∀ (es : List CommittedEvent) (M : MatState),
      ExtStreamBound B M → (∀ e ∈ es, (eventStream e).kind ≤ B) →
      ExtStreamBound B ((es.map (fun e => (eventStream e, e))).foldl (applyGlobal s.cfg) M) by
    exact this evs s.mat hSB hAll
  intro es
  induction es with
  | nil => intro M hM _; exact hM
  | cons e rest ih =>
    intro M hM hA
    simp only [List.map_cons, List.foldl_cons]
    exact ih _ (ext_applyGlobal_streamBound hM (hA e (List.Mem.head rest)))
      (fun x hx => hA x (List.Mem.tail _ hx))

private theorem ext_bootOp_step_sb {s : State} {B : Nat}
    (hValid : s.cfg.valid = true) (hP : MatPlacementWF s.cfg s.mat) (hND : ExtNoDupScopes s.mat)
    (hSB : ExtStreamBound B s.mat) (hB1 : 1 ≤ B)
    {p : PrincipalId} {sk : PrivKey} {pst : PrinLocalState}
    (hAct : p ∈ s.mat.activePrincipals s.cfg)
    (hPrin : s.mat.prinState s.cfg p = some pst)
    (hBoot : CredRule.bootKey ⟨sk.id⟩ ∈ pst.authBinding)
    {op : CoreOp} {σ : ScopeId} {sst sst' : ScopeLocalState} {ev : CommittedEvent}
    (hExec : execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
      true none none .directOrDelegated op = some ([ev], 0))
    (hEvWF : IsNonInitWellFormedEvent ev)
    (hSc : s.mat.scopeState σ = some sst)
    (hStream : eventStream ev = sst.homeLog)
    (hCust : isCustomStream sst.homeLog = true)
    (hApplyEv : ∀ M1 : MatState, M1.scopeState σ = some sst → MatPlacementWF s.cfg M1 →
      applyLocal s.cfg sst.homeLog (localAt s.cfg M1 sst.homeLog) ev =
        { localAt s.cfg M1 sst.homeLog with scopes := mapSet σ sst' (localAt s.cfg M1 sst.homeLog).scopes }) :
    let lbl := Label.lblPrincipal p (.bootSig ⟨sk.id⟩ ⟨sk, .msgBoot p pst.prinNonce op⟩) op
    ∃ s' : State,
      step s lbl = some s' ∧
      s'.cfg = s.cfg ∧
      MatPlacementWF s'.cfg s'.mat ∧
      ExtNoDupScopes s'.mat ∧
      ExtStreamBound B s'.mat ∧
      s'.mat.bnd s'.cfg = s.mat.bnd s.cfg ∧
      (∀ q, s'.mat.prinState s'.cfg q =
        if q = p then some { pst with prinNonce := pst.prinNonce + 1 } else s.mat.prinState s.cfg q) ∧
      (∀ v, s'.mat.nodeState v = s.mat.nodeState v) ∧
      (∀ v, v ∈ s'.mat.activeNodes ↔ v ∈ s.mat.activeNodes) ∧
      (∀ σ', s'.mat.scopeState σ' = if σ' = σ then some sst' else s.mat.scopeState σ') := by
  intro lbl
  obtain ⟨s', hStep, hCfg, hP', hND', hBnd', hPrin', hNode', hActN', hSc'⟩ :=
    ext_bootOp_step hValid hP hND hAct hPrin hBoot hExec hEvWF hSc hStream hCust hApplyEv
  have hHomeB : sst.homeLog.kind ≤ B := by
    obtain ⟨ℓs, sts, hLs, hSs⟩ := (ext_scopeState_some_iff hP σ sst).mp hSc
    have hEq := hP.scopeHome ℓs sts σ sst hLs hSs
    rw [hEq]; exact hSB ℓs sts hLs
  have hSB' : ExtStreamBound B s'.mat := by
    have hStepEq : step s lbl = some (commitEvents s [.evIncPrinNonce (prinLog p) p, ev]) := by
      dsimp only [lbl]; unfold step; dsimp only
      have hAuth : verifyDirectPrinAuth s.cfg s.mat p
          (.bootSig ⟨sk.id⟩ ⟨sk, .msgBoot p pst.prinNonce op⟩) op = some [.evIncPrinNonce (prinLog p) p] := by
        unfold verifyDirectPrinAuth; simp [hAct, hPrin, hBoot, verifySig]
      rw [hAuth]; dsimp only; rw [hExec]; rfl
    rw [hStep] at hStepEq; injection hStepEq with hSEq; subst hSEq
    apply ext_commitEvents_streamBound hSB
    intro e he
    simp only [List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [eventStream, prinLog]; exact hB1
    · rw [hStream]; exact hHomeB
  exact ⟨s', hStep, hCfg, hP', hND', hSB', hBnd', hPrin', hNode', hActN', hSc'⟩

private theorem ext_boot_managePolicy {s : State} {B : Nat}
    (hValid : s.cfg.valid = true) (hP : MatPlacementWF s.cfg s.mat) (hND : ExtNoDupScopes s.mat)
    (hSB : ExtStreamBound B s.mat) (hB1 : 1 ≤ B)
    {p : PrincipalId} {sk : PrivKey} {pst : PrinLocalState}
    (hAct : p ∈ s.mat.activePrincipals s.cfg)
    (hPrin : s.mat.prinState s.cfg p = some pst)
    (hBoot : CredRule.bootKey ⟨sk.id⟩ ∈ pst.authBinding)
    {σ : ScopeId} {sst : ScopeLocalState} {patch : PolicyPatch}
    (hSc : s.mat.scopeState σ = some sst)
    (hAdm : p ∈ sst.admins)
    (hCust : isCustomStream sst.homeLog = true)
    (hNotEnroll : ∀ pol, patch ≠ .setEnrollPolicy pol)
    (hNotCascade : ∀ cs, patch ≠ .setCascadeSteps cs) :
    let op := CoreOp.opManagePolicy σ patch
    let lbl := Label.lblPrincipal p (.bootSig ⟨sk.id⟩ ⟨sk, .msgBoot p pst.prinNonce op⟩) op
    ∃ s' : State,
      step s lbl = some s' ∧
      s'.cfg = s.cfg ∧
      MatPlacementWF s'.cfg s'.mat ∧
      ExtNoDupScopes s'.mat ∧
      ExtStreamBound B s'.mat ∧
      s'.mat.bnd s'.cfg = s.mat.bnd s.cfg ∧
      (∀ q, s'.mat.prinState s'.cfg q =
        if q = p then some { pst with prinNonce := pst.prinNonce + 1 } else s.mat.prinState s.cfg q) ∧
      (∀ v, s'.mat.nodeState v = s.mat.nodeState v) ∧
      (∀ v, v ∈ s'.mat.activeNodes ↔ v ∈ s.mat.activeNodes) ∧
      (∀ σ', s'.mat.scopeState σ' = if σ' = σ then some (applyPolicyPatch sst patch) else s.mat.scopeState σ') := by
  have hRootM := (ext_admin_rootAuth (cfg := s.cfg) hSc hAdm).2.2
  have hExec : execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
      true none none .directOrDelegated (.opManagePolicy σ patch) =
      some ([.evManagePolicy sst.homeLog σ patch], 0) := by
    unfold execCoreOp; dsimp only [checkReactiveTaintFor]
    rw [hSc]; dsimp only
    simp only [hRootM]
    cases patch <;> first | rfl | (exfalso; exact hNotEnroll _ rfl) | (exfalso; exact hNotCascade _ rfl)
  have hEvWF : IsNonInitWellFormedEvent (.evManagePolicy sst.homeLog σ patch) := by
    refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; cases h)
  have hApp : ∀ M1 : MatState, M1.scopeState σ = some sst → MatPlacementWF s.cfg M1 →
      applyLocal s.cfg sst.homeLog (localAt s.cfg M1 sst.homeLog) (.evManagePolicy sst.homeLog σ patch) =
        { localAt s.cfg M1 sst.homeLog with scopes := mapSet σ (applyPolicyPatch sst patch) (localAt s.cfg M1 sst.homeLog).scopes } := by
    intro M1 hSc1 hP1
    obtain ⟨ℓ1, st1, hL1, hS1⟩ := (ext_scopeState_some_iff hP1 σ sst).mp hSc1
    have hHEq := hP1.scopeHome ℓ1 st1 σ sst hL1 hS1
    rw [← hHEq] at hL1
    have hLoc : localAt s.cfg M1 sst.homeLog = st1 := by simp [localAt, hL1]
    rw [hLoc]; unfold applyLocal; simp [eventStream, hS1]
  exact ext_bootOp_step_sb hValid hP hND hSB hB1 hAct hPrin hBoot hExec hEvWF hSc rfl hCust hApp

private theorem ext_boot_storeArtifact {s : State} {B : Nat}
    (hValid : s.cfg.valid = true) (hP : MatPlacementWF s.cfg s.mat) (hND : ExtNoDupScopes s.mat)
    (hSB : ExtStreamBound B s.mat) (hB1 : 1 ≤ B)
    {p : PrincipalId} {sk : PrivKey} {pst : PrinLocalState}
    (hAct : p ∈ s.mat.activePrincipals s.cfg)
    (hPrin : s.mat.prinState s.cfg p = some pst)
    (hBoot : CredRule.bootKey ⟨sk.id⟩ ∈ pst.authBinding)
    {σ : ScopeId} {sst : ScopeLocalState} {art : Artifact}
    (hSc : s.mat.scopeState σ = some sst)
    (hAdm : p ∈ sst.admins)
    (hCust : isCustomStream sst.homeLog = true)
    (hAuthor : art.author = p) :
    let d := artifactDigest art
    let sst' := bumpScopeEpoch { sst with scopeArtifacts := mapSet d (art, sst.scopeEpoch + 1) sst.scopeArtifacts }
    let op := CoreOp.opStoreArtifact σ art
    let lbl := Label.lblPrincipal p (.bootSig ⟨sk.id⟩ ⟨sk, .msgBoot p pst.prinNonce op⟩) op
    ∃ s' : State,
      step s lbl = some s' ∧
      s'.cfg = s.cfg ∧
      MatPlacementWF s'.cfg s'.mat ∧
      ExtNoDupScopes s'.mat ∧
      ExtStreamBound B s'.mat ∧
      s'.mat.bnd s'.cfg = s.mat.bnd s.cfg ∧
      (∀ q, s'.mat.prinState s'.cfg q =
        if q = p then some { pst with prinNonce := pst.prinNonce + 1 } else s.mat.prinState s.cfg q) ∧
      (∀ v, s'.mat.nodeState v = s.mat.nodeState v) ∧
      (∀ v, v ∈ s'.mat.activeNodes ↔ v ∈ s.mat.activeNodes) ∧
      (∀ σ', s'.mat.scopeState σ' = if σ' = σ then some sst' else s.mat.scopeState σ') := by
  have hRootW := (ext_admin_rootAuth (cfg := s.cfg) hSc hAdm).2.1
  have hExec : execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
      true none none .directOrDelegated (.opStoreArtifact σ art) =
      some ([.evStoreArtifact sst.homeLog σ (artifactDigest art) art], 0) := by
    unfold execCoreOp; dsimp only [checkReactiveTaintFor]
    rw [hSc]; dsimp only
    simp [hRootW, hAuthor]
  have hEvWF : IsNonInitWellFormedEvent (.evStoreArtifact sst.homeLog σ (artifactDigest art) art) := by
    refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; cases h)
  have hApp : ∀ M1 : MatState, M1.scopeState σ = some sst → MatPlacementWF s.cfg M1 →
      applyLocal s.cfg sst.homeLog (localAt s.cfg M1 sst.homeLog) (.evStoreArtifact sst.homeLog σ (artifactDigest art) art) =
        { localAt s.cfg M1 sst.homeLog with
          scopes := mapSet σ (bumpScopeEpoch { sst with scopeArtifacts := mapSet (artifactDigest art) (art, sst.scopeEpoch + 1) sst.scopeArtifacts }) (localAt s.cfg M1 sst.homeLog).scopes } := by
    intro M1 hSc1 hP1
    obtain ⟨ℓ1, st1, hL1, hS1⟩ := (ext_scopeState_some_iff hP1 σ sst).mp hSc1
    have hHEq := hP1.scopeHome ℓ1 st1 σ sst hL1 hS1
    rw [← hHEq] at hL1
    have hLoc : localAt s.cfg M1 sst.homeLog = st1 := by simp [localAt, hL1]
    rw [hLoc]; unfold applyLocal; simp [eventStream, hS1]
  exact ext_bootOp_step_sb hValid hP hND hSB hB1 hAct hPrin hBoot hExec hEvWF hSc rfl hCust hApp

private theorem ext_boot_setOverlay {s : State} {B : Nat}
    (hValid : s.cfg.valid = true) (hP : MatPlacementWF s.cfg s.mat) (hND : ExtNoDupScopes s.mat)
    (hSB : ExtStreamBound B s.mat) (hB1 : 1 ≤ B)
    {p : PrincipalId} {sk : PrivKey} {pst : PrinLocalState}
    (hAct : p ∈ s.mat.activePrincipals s.cfg)
    (hPrin : s.mat.prinState s.cfg p = some pst)
    (hBoot : CredRule.bootKey ⟨sk.id⟩ ∈ pst.authBinding)
    {σ : ScopeId} {sst : ScopeLocalState} {k : SymbolKey} {d : Digest} {art : Artifact} {ew : Nat}
    (hSc : s.mat.scopeState σ = some sst)
    (hAdm : p ∈ sst.admins)
    (hRole : sst.role = .exp)
    (hNoWatches : sst.watchSubs = [])
    (hCust : isCustomStream sst.homeLog = true)
    (hArt : mapLookup d sst.scopeArtifacts = some (art, ew))
    (hOther : ∀ σ2 sst2, σ2 ≠ σ → s.mat.scopeState σ2 = some sst2 → mapLookup d sst2.scopeArtifacts = none) :
    let sst' := bumpScopeEpoch
      { sst with
        ov := mapSet k (.localValue d, sst.scopeEpoch + 1) sst.ov
        scopeArtifacts := mapSet d (art, sst.scopeEpoch + 1) sst.scopeArtifacts }
    let op := CoreOp.opSetOverlay σ k (.localValue d)
    let lbl := Label.lblPrincipal p (.bootSig ⟨sk.id⟩ ⟨sk, .msgBoot p pst.prinNonce op⟩) op
    ∃ s' : State,
      step s lbl = some s' ∧
      s'.cfg = s.cfg ∧
      MatPlacementWF s'.cfg s'.mat ∧
      ExtNoDupScopes s'.mat ∧
      ExtStreamBound B s'.mat ∧
      s'.mat.bnd s'.cfg = s.mat.bnd s.cfg ∧
      (∀ q, s'.mat.prinState s'.cfg q =
        if q = p then some { pst with prinNonce := pst.prinNonce + 1 } else s.mat.prinState s.cfg q) ∧
      (∀ v, s'.mat.nodeState v = s.mat.nodeState v) ∧
      (∀ v, v ∈ s'.mat.activeNodes ↔ v ∈ s.mat.activeNodes) ∧
      (∀ σ', s'.mat.scopeState σ' = if σ' = σ then some sst' else s.mat.scopeState σ') := by
  have hRootW := (ext_admin_rootAuth (cfg := s.cfg) hSc hAdm).2.1
  have hRead0 : checkScopeRead s.cfg s.mat (.root p) none σ = some 0 := by
    unfold checkScopeRead checkRootScopeReadWatermark
    simp [hSc, hAdm]
  have hLookArt : lookupReadableArtifact s.cfg s.mat (.root p) none d = some art :=
    ext_lookupReadableArtifact_some hP hSc hRead0 hArt (Nat.zero_le ew) hOther
  have hWEmpty : emitWatchEventsForWrite s.cfg s.mat σ k (sst.scopeEpoch + 1) .directOrDelegated = [] := by
    unfold emitWatchEventsForWrite
    simp [hSc, hNoWatches]
  have hExec : execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
      true none none .directOrDelegated (.opSetOverlay σ k (.localValue d)) =
      some ([.evSetOverlay sst.homeLog σ k (.localValue d) (some (d, art))], 0) := by
    unfold execCoreOp; dsimp only [checkReactiveTaintFor]
    rw [hSc]; dsimp only
    simp [hRole, hRootW, hLookArt, hWEmpty]
  have hEvWF : IsNonInitWellFormedEvent (.evSetOverlay sst.homeLog σ k (.localValue d) (some (d, art))) := by
    refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; cases h)
  have hApp : ∀ M1 : MatState, M1.scopeState σ = some sst → MatPlacementWF s.cfg M1 →
      applyLocal s.cfg sst.homeLog (localAt s.cfg M1 sst.homeLog)
        (.evSetOverlay sst.homeLog σ k (.localValue d) (some (d, art))) =
        { localAt s.cfg M1 sst.homeLog with
          scopes := mapSet σ (bumpScopeEpoch
            { sst with
              ov := mapSet k (.localValue d, sst.scopeEpoch + 1) sst.ov
              scopeArtifacts := mapSet d (art, sst.scopeEpoch + 1) sst.scopeArtifacts })
            (localAt s.cfg M1 sst.homeLog).scopes } := by
    intro M1 hSc1 hP1
    obtain ⟨ℓ1, st1, hL1, hS1⟩ := (ext_scopeState_some_iff hP1 σ sst).mp hSc1
    have hHEq := hP1.scopeHome ℓ1 st1 σ sst hL1 hS1
    rw [← hHEq] at hL1
    have hLoc : localAt s.cfg M1 sst.homeLog = st1 := by simp [localAt, hL1]
    rw [hLoc]; unfold applyLocal; simp [eventStream, hS1]
  exact ext_bootOp_step_sb hValid hP hND hSB hB1 hAct hPrin hBoot hExec hEvWF hSc rfl hCust hApp

private theorem ext_boot_publishChannel {s : State} {B : Nat}
    (hValid : s.cfg.valid = true) (hP : MatPlacementWF s.cfg s.mat) (hND : ExtNoDupScopes s.mat)
    (hSB : ExtStreamBound B s.mat) (hB1 : 1 ≤ B)
    {p : PrincipalId} {sk : PrivKey} {pst : PrinLocalState}
    (hAct : p ∈ s.mat.activePrincipals s.cfg)
    (hPrin : s.mat.prinState s.cfg p = some pst)
    (hBoot : CredRule.bootKey ⟨sk.id⟩ ∈ pst.authBinding)
    {v : NodeId} {nst : NodeLocalState} {sstExp : ScopeLocalState} {ch : ChannelId} {cursor : Nat}
    (hNV : s.mat.nodeState v = some nst)
    (hSc : s.mat.scopeState nst.expScope = some sstExp)
    (hAdm : p ∈ sstExp.admins)
    (hCust : isCustomStream sstExp.homeLog = true)
    (hChNe : ch ≠ ch0)
    (hCurLe : cursor ≤ sstExp.scopeEpoch) :
    let sst' := bumpScopeEpoch { sstExp with chanCursor := mapSet ch cursor sstExp.chanCursor }
    let op := CoreOp.opPublishChannel v ch cursor
    let lbl := Label.lblPrincipal p (.bootSig ⟨sk.id⟩ ⟨sk, .msgBoot p pst.prinNonce op⟩) op
    ∃ s' : State,
      step s lbl = some s' ∧
      s'.cfg = s.cfg ∧
      MatPlacementWF s'.cfg s'.mat ∧
      ExtNoDupScopes s'.mat ∧
      ExtStreamBound B s'.mat ∧
      s'.mat.bnd s'.cfg = s.mat.bnd s.cfg ∧
      (∀ q, s'.mat.prinState s'.cfg q =
        if q = p then some { pst with prinNonce := pst.prinNonce + 1 } else s.mat.prinState s.cfg q) ∧
      (∀ v', s'.mat.nodeState v' = s.mat.nodeState v') ∧
      (∀ v', v' ∈ s'.mat.activeNodes ↔ v' ∈ s.mat.activeNodes) ∧
      (∀ σ', s'.mat.scopeState σ' = if σ' = nst.expScope then some sst' else s.mat.scopeState σ') := by
  have hRootM := (ext_admin_rootAuth (cfg := s.cfg) hSc hAdm).2.2
  have hExec : execCoreOp s (.root p) p none (fun σ0 => some (rootAuthOnScope s.cfg s.mat p σ0))
      true none none .directOrDelegated (.opPublishChannel v ch cursor) =
      some ([.evPublishChannel sstExp.homeLog nst.expScope ch cursor], 0) := by
    unfold execCoreOp; dsimp only [checkReactiveTaintFor]
    rw [hNV]; dsimp only
    rw [hSc]; dsimp only
    simp [hRootM, hChNe, hCurLe]
  have hEvWF : IsNonInitWellFormedEvent (.evPublishChannel sstExp.homeLog nst.expScope ch cursor) := by
    refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; cases h)
  have hApp : ∀ M1 : MatState, M1.scopeState nst.expScope = some sstExp → MatPlacementWF s.cfg M1 →
      applyLocal s.cfg sstExp.homeLog (localAt s.cfg M1 sstExp.homeLog)
        (.evPublishChannel sstExp.homeLog nst.expScope ch cursor) =
        { localAt s.cfg M1 sstExp.homeLog with
          scopes := mapSet nst.expScope (bumpScopeEpoch { sstExp with chanCursor := mapSet ch cursor sstExp.chanCursor })
            (localAt s.cfg M1 sstExp.homeLog).scopes } := by
    intro M1 hSc1 hP1
    obtain ⟨ℓ1, st1, hL1, hS1⟩ := (ext_scopeState_some_iff hP1 nst.expScope sstExp).mp hSc1
    have hHEq := hP1.scopeHome ℓ1 st1 nst.expScope sstExp hL1 hS1
    rw [← hHEq] at hL1
    have hLoc : localAt s.cfg M1 sstExp.homeLog = st1 := by simp [localAt, hL1]
    rw [hLoc]; unfold applyLocal; simp [eventStream, hS1]
  exact ext_bootOp_step_sb hValid hP hND hSB hB1 hAct hPrin hBoot hExec hEvWF hSc rfl hCust hApp

private theorem ext_foldl_add_ge (xs : List Nat) (init : Nat) :
    init ≤ xs.foldl (· + ·) init ∧ ∀ x ∈ xs, x ≤ xs.foldl (· + ·) init := by
  induction xs generalizing init with
  | nil => exact ⟨Nat.le_refl init, fun _ h => by cases h⟩
  | cons hd tl ih =>
    dsimp only [List.foldl]
    obtain ⟨hInitLe, hMemLe⟩ := ih (init + hd)
    refine ⟨by omega, ?_⟩
    intro x hx
    cases List.mem_cons.mp hx with
    | inl hEq => subst hEq; omega
    | inr hTl => exact hMemLe x hTl

private theorem ext_length_ge_two {α : Type} {xs : List α} {a b : α}
    (ha : a ∈ xs) (hb : b ∈ xs) (hNe : a ≠ b) : xs.length ≥ 2 := by
  cases xs with
  | nil => cases ha
  | cons x rest =>
    cases rest with
    | nil =>
      simp at ha hb
      exact absurd (ha.trans hb.symm) hNe
    | cons _ _ => simp

private theorem ext_initLocal_freshCustom_empty {cfg : Config} {B : Nat}
    (hBN : cfg.v0NodeLog.kind ≤ B)
    (hBP : cfg.v0PrivLog.kind ≤ B)
    (hBE : cfg.v0ExpLog.kind ≤ B)
    (hBI : cfg.v0InbLog.kind ≤ B)
    {ℓ : LogId} (hGt : B < ℓ.kind) :
    (initLocal cfg ℓ).nodes = [] ∧ (initLocal cfg ℓ).scopes = [] := by
  have hNeN : (cfg.v0NodeLog == ℓ) = false := beq_eq_false_iff_ne.mpr (by intro h; rw [← h] at hGt; omega)
  have hNeP : (cfg.v0PrivLog == ℓ) = false := beq_eq_false_iff_ne.mpr (by intro h; rw [← h] at hGt; omega)
  have hNeE : (cfg.v0ExpLog == ℓ) = false := beq_eq_false_iff_ne.mpr (by intro h; rw [← h] at hGt; omega)
  have hNeI : (cfg.v0InbLog == ℓ) = false := beq_eq_false_iff_ne.mpr (by intro h; rw [← h] at hGt; omega)
  unfold initLocal
  simp [hNeN, hNeP, hNeE, hNeI]

private theorem ext_createNode_step {s : State} {B : Nat}
    (hP : MatPlacementWF s.cfg s.mat) (hND : ExtNoDupScopes s.mat)
    (hSB : ExtStreamBound B s.mat) (_hB3 : 3 ≤ B)
    (hBN : s.cfg.v0NodeLog.kind ≤ B) (hBP : s.cfg.v0PrivLog.kind ≤ B)
    (hBE : s.cfg.v0ExpLog.kind ≤ B) (hBI : s.cfg.v0InbLog.kind ≤ B)
    {pU : PrincipalId} {tok : SessionId} {expAt : Nat} {pstU : PrinLocalState} {pkURec : PubKey} {skURec : PrivKey}
    (hPkEq : pkURec = ⟨skURec.id⟩)
    (hActU : pU ∈ s.mat.activePrincipals s.cfg)
    (hPrinU : s.mat.prinState s.cfg pU = some pstU)
    (hSess : mapLookup tok pstU.sessions = some expAt)
    (hClk : s.mat.clock s.cfg < expAt)
    {vU : NodeId} (hNotActV : vU ∉ s.mat.activeNodes)
    {sPrivU sExpU sInbU : ScopeId}
    (hDistinctU : noDupList [sPrivU, sExpU, sInbU] = true)
    (hNonePriv : s.mat.scopeState sPrivU = none)
    (hNoneExp : s.mat.scopeState sExpU = none)
    (hNoneInb : s.mat.scopeState sInbU = none) :
    let ℓN : LogId := ⟨B + 1, 0⟩
    let ℓP : LogId := ⟨B + 2, 0⟩
    let ℓE : LogId := ⟨B + 3, 0⟩
    let ℓI : LogId := ⟨B + 4, 0⟩
    let sigPoss : AnchorPossessionSig :=
      { signer := skURec, targetNode := vU, recEpoch := 0, custodian := pU, pubKey := pkURec }
    let op := CoreOp.opCreateNode vU ℓN sPrivU ℓP sExpU ℓE sInbU ℓI [(pU, pkURec)] [sigPoss]
    let lbl := Label.lblPrincipal pU (.activeSess tok) op
    let nstU : NodeLocalState :=
      { homeLog := ℓN, privScope := sPrivU, expScope := sExpU, inbScope := sInbU,
        recoveryAnchors := dedup [(pU, pkURec)], recoveryEpoch := 0 }
    let sstPU := mkInitialScopeState ℓP vU .priv d0VisPriv none [pU] []
    let sstEU := mkInitialScopeState ℓE vU .exp Visibility.ownerOnly none [pU] [(v0, d0DepEdgeMode)]
    let sstIU := mkInitialScopeState ℓI vU .inb d0VisInb none [pU] []
    ∃ s' : State,
      step s lbl = some s' ∧
      s'.cfg = s.cfg ∧
      MatPlacementWF s'.cfg s'.mat ∧
      ExtNoDupScopes s'.mat ∧
      s'.mat.bnd s'.cfg = s.mat.bnd s.cfg ∧
      (∀ q, s'.mat.prinState s'.cfg q = s.mat.prinState s.cfg q) ∧
      (∀ v, s'.mat.nodeState v = if v = vU then some nstU else s.mat.nodeState v) ∧
      (∀ v, v ∈ s'.mat.activeNodes ↔ v = vU ∨ v ∈ s.mat.activeNodes) ∧
      (∀ σ', s'.mat.scopeState σ' =
        if σ' = sPrivU then some sstPU
        else if σ' = sExpU then some sstEU
        else if σ' = sInbU then some sstIU
        else s.mat.scopeState σ') := by
  intro ℓN ℓP ℓE ℓI sigPoss op lbl nstU sstPU sstEU sstIU
  obtain ⟨hPNeE, hPNeI, hENeI⟩ := noDupList3_distinct hDistinctU
  have hNotInActSc : ∀ σ0, s.mat.scopeState σ0 = none → decide (σ0 ∈ s.mat.activeScopes) = false := by
    intro σ0 hNone0
    apply decide_eq_false_iff_not.mpr
    intro hMem0
    obtain ⟨ℓ0, st0, sst0, hL0, hS0⟩ := (activeScopes_iff_lookup hP σ0).mp hMem0
    have hSome := scopeState_eq_of_placement hP hL0 hS0
    rw [hNone0] at hSome; cases hSome
  have hCustN : isCustomStream ℓN = true := by unfold isCustomStream; dsimp only [ℓN]; simp; omega
  have hCustP : isCustomStream ℓP = true := by unfold isCustomStream; dsimp only [ℓP]; simp; omega
  have hCustE : isCustomStream ℓE = true := by unfold isCustomStream; dsimp only [ℓE]; simp
  have hCustI : isCustomStream ℓI = true := by unfold isCustomStream; dsimp only [ℓI]; simp
  have hAuth : verifyDirectPrinAuth s.cfg s.mat pU (.activeSess tok) op = some [] := by
    unfold verifyDirectPrinAuth
    simp [hActU, hPrinU, hSess, hClk]
  have hPoss : verifyAnchorPossession vU 0 pU pkURec sigPoss = true := by
    unfold verifyAnchorPossession; dsimp only [sigPoss]; simp [hPkEq]
  have hExec : execCoreOp s (.root pU) pU none (fun σ0 => some (rootAuthOnScope s.cfg s.mat pU σ0))
      true none none .directOrDelegated op =
      some ([ .evInitNode ℓN vU nstU
            , .evInitScope ℓP sPrivU sstPU
            , .evInitScope ℓE sExpU sstEU
            , .evInitScope ℓI sInbU sstIU ], 0) := by
    dsimp only [op]; unfold execCoreOp
    simp [hNotActV, hCustN, hCustP, hCustE, hCustI, hDistinctU,
      hNotInActSc sPrivU hNonePriv, hNotInActSc sExpU hNoneExp, hNotInActSc sInbU hNoneInb,
      hActU, hPoss, nstU, sstPU, sstEU, sstIU]
  let evs := [ CommittedEvent.evInitNode ℓN vU nstU
             , CommittedEvent.evInitScope ℓP sPrivU sstPU
             , CommittedEvent.evInitScope ℓE sExpU sstEU
             , CommittedEvent.evInitScope ℓI sInbU sstIU ]
  have hStep : step s lbl = some (commitEvents s evs) := by
    dsimp only [lbl]; unfold step; dsimp only
    rw [hAuth]; dsimp only
    rw [hExec]; rfl
  let s' := commitEvents s evs
  have hP' : MatPlacementWF s'.cfg s'.mat := step_preserves_placement hP hStep
  have hND' : ExtNoDupScopes s'.mat := by
    dsimp only [s', commitEvents, evs, List.map, List.foldl]
    exact ext_applyGlobal_preserves_noDupScopes s.cfg _ _
      (ext_applyGlobal_preserves_noDupScopes s.cfg _ _
        (ext_applyGlobal_preserves_noDupScopes s.cfg _ _
          (ext_applyGlobal_preserves_noDupScopes s.cfg _ _ hND)))
  have hNoneStream : ∀ ℓ : LogId, B < ℓ.kind → mapLookup ℓ s.mat.streams = none := by
    intro ℓ hGt
    cases hL : mapLookup ℓ s.mat.streams with
    | none => rfl
    | some st => have hLe := hSB ℓ st hL; omega
  have hNeNP : ℓN ≠ ℓP := by dsimp only [ℓN, ℓP]; intro h; injection h with hk _; omega
  have hNeNE : ℓN ≠ ℓE := by dsimp only [ℓN, ℓE]; intro h; injection h with hk _; omega
  have hNeNI : ℓN ≠ ℓI := by dsimp only [ℓN, ℓI]; intro h; injection h with hk _; omega
  have hNePE : ℓP ≠ ℓE := by dsimp only [ℓP, ℓE]; intro h; injection h with hk _; omega
  have hNePI : ℓP ≠ ℓI := by dsimp only [ℓP, ℓI]; intro h; injection h with hk _; omega
  have hNeEI : ℓE ≠ ℓI := by dsimp only [ℓE, ℓI]; intro h; injection h with hk _; omega
  have hEmptyN := ext_initLocal_freshCustom_empty hBN hBP hBE hBI (ℓ := ℓN) (by dsimp only [ℓN]; omega)
  have hEmptyP := ext_initLocal_freshCustom_empty hBN hBP hBE hBI (ℓ := ℓP) (by dsimp only [ℓP]; omega)
  have hEmptyE := ext_initLocal_freshCustom_empty hBN hBP hBE hBI (ℓ := ℓE) (by dsimp only [ℓE]; omega)
  have hEmptyI := ext_initLocal_freshCustom_empty hBN hBP hBE hBI (ℓ := ℓI) (by dsimp only [ℓI]; omega)
  let stN' : StreamState := { initLocal s.cfg ℓN with nodes := mapSet vU nstU [] }
  let stP' : StreamState := { initLocal s.cfg ℓP with scopes := mapSet sPrivU sstPU [] }
  let stE' : StreamState := { initLocal s.cfg ℓE with scopes := mapSet sExpU sstEU [] }
  let stI' : StreamState := { initLocal s.cfg ℓI with scopes := mapSet sInbU sstIU [] }
  have hStreamsEq : s'.mat.streams =
      streamMapSet ℓI stI' (streamMapSet ℓE stE' (streamMapSet ℓP stP' (streamMapSet ℓN stN' s.mat.streams))) := by
    dsimp only [s', commitEvents, evs, List.map, List.foldl, applyGlobal, eventStream]
    have hLocN : localAt s.cfg s.mat ℓN = initLocal s.cfg ℓN := by
      unfold localAt; rw [hNoneStream ℓN (by dsimp only [ℓN]; omega)]
    have hAppN : applyLocal s.cfg ℓN (localAt s.cfg s.mat ℓN) (.evInitNode ℓN vU nstU) = stN' := by
      rw [hLocN]; unfold applyLocal; simp [eventStream, hEmptyN.1, stN']
    rw [hAppN]
    have hLocP : localAt s.cfg { streams := streamMapSet ℓN stN' s.mat.streams } ℓP = initLocal s.cfg ℓP := by
      unfold localAt; rw [mapLookup_streamMapSet_ne hNeNP.symm, hNoneStream ℓP (by dsimp only [ℓP]; omega)]
    have hAppP : applyLocal s.cfg ℓP (localAt s.cfg { streams := streamMapSet ℓN stN' s.mat.streams } ℓP)
        (.evInitScope ℓP sPrivU sstPU) = stP' := by
      rw [hLocP]; unfold applyLocal; simp [eventStream, hEmptyP.2, stP']
    rw [hAppP]
    have hLocE : localAt s.cfg { streams := streamMapSet ℓP stP' (streamMapSet ℓN stN' s.mat.streams) } ℓE =
        initLocal s.cfg ℓE := by
      unfold localAt
      rw [mapLookup_streamMapSet_ne hNePE.symm, mapLookup_streamMapSet_ne hNeNE.symm,
          hNoneStream ℓE (by dsimp only [ℓE]; omega)]
    have hAppE : applyLocal s.cfg ℓE
        (localAt s.cfg { streams := streamMapSet ℓP stP' (streamMapSet ℓN stN' s.mat.streams) } ℓE)
        (.evInitScope ℓE sExpU sstEU) = stE' := by
      rw [hLocE]; unfold applyLocal; simp [eventStream, hEmptyE.2, stE']
    rw [hAppE]
    have hLocI : localAt s.cfg
        { streams := streamMapSet ℓE stE' (streamMapSet ℓP stP' (streamMapSet ℓN stN' s.mat.streams)) } ℓI =
        initLocal s.cfg ℓI := by
      unfold localAt
      rw [mapLookup_streamMapSet_ne hNeEI.symm, mapLookup_streamMapSet_ne hNePI.symm,
          mapLookup_streamMapSet_ne hNeNI.symm, hNoneStream ℓI (by dsimp only [ℓI]; omega)]
    have hAppI : applyLocal s.cfg ℓI
        (localAt s.cfg { streams := streamMapSet ℓE stE' (streamMapSet ℓP stP' (streamMapSet ℓN stN' s.mat.streams)) } ℓI)
        (.evInitScope ℓI sInbU sstIU) = stI' := by
      rw [hLocI]; unfold applyLocal; simp [eventStream, hEmptyI.2, stI']
    rw [hAppI]
  have hLookStream' : ∀ ℓ, mapLookup ℓ s'.mat.streams =
      if ℓ = ℓI then some stI'
      else if ℓ = ℓE then some stE'
      else if ℓ = ℓP then some stP'
      else if ℓ = ℓN then some stN'
      else mapLookup ℓ s.mat.streams := by
    intro ℓ
    rw [hStreamsEq]
    by_cases hI : ℓ = ℓI
    · subst hI; simp
    · simp only [hI, ↓reduceIte]; rw [mapLookup_streamMapSet_ne hI]
      by_cases hE : ℓ = ℓE
      · subst hE; simp
      · simp only [hE, ↓reduceIte]; rw [mapLookup_streamMapSet_ne hE]
        by_cases hPl : ℓ = ℓP
        · subst hPl; simp
        · simp only [hPl, ↓reduceIte]; rw [mapLookup_streamMapSet_ne hPl]
          by_cases hNl : ℓ = ℓN
          · subst hNl; simp
          · simp only [hNl, ↓reduceIte]; rw [mapLookup_streamMapSet_ne hNl]
  have hNonCustLook : ∀ ℓ : LogId, ℓ.kind < 3 → mapLookup ℓ s'.mat.streams = mapLookup ℓ s.mat.streams := by
    intro ℓ hLt
    rw [hLookStream' ℓ]
    have h1 : ℓ ≠ ℓI := by intro h; rw [h] at hLt; dsimp only [ℓI] at hLt; omega
    have h2 : ℓ ≠ ℓE := by intro h; rw [h] at hLt; dsimp only [ℓE] at hLt; omega
    have h3 : ℓ ≠ ℓP := by intro h; rw [h] at hLt; dsimp only [ℓP] at hLt; omega
    have h4 : ℓ ≠ ℓN := by intro h; rw [h] at hLt; dsimp only [ℓN] at hLt; omega
    simp [h1, h2, h3, h4]
  refine ⟨s', hStep, rfl, hP', hND', ?_, ?_, ?_, ?_, ?_⟩
  · unfold MatState.bnd localAt
    rw [commitEvents_cfg, hNonCustLook bndLog (by simp [bndLog])]
  · intro q
    unfold MatState.prinState localAt
    rw [commitEvents_cfg, hNonCustLook (prinLog q) (by simp [prinLog])]
  · intro v
    by_cases hv : v = vU
    · subst hv; simp only [↓reduceIte]
      apply (ext_nodeState_some_iff hP' v nstU).mpr
      refine ⟨ℓN, stN', ?_, by simp [stN']⟩
      rw [hLookStream' ℓN]; simp [hNeNI, hNeNE, hNeNP]
    · simp only [hv, ↓reduceIte]
      cases hNV : s.mat.nodeState v with
      | some nst =>
        obtain ⟨ℓv, stv, hLv, hNv⟩ := (ext_nodeState_some_iff hP v nst).mp hNV
        have hLeB := hSB ℓv stv hLv
        apply (ext_nodeState_some_iff hP' v nst).mpr
        refine ⟨ℓv, stv, ?_, hNv⟩
        rw [hLookStream' ℓv]
        have h1 : ℓv ≠ ℓI := by intro h; rw [h] at hLeB; dsimp only [ℓI] at hLeB; omega
        have h2 : ℓv ≠ ℓE := by intro h; rw [h] at hLeB; dsimp only [ℓE] at hLeB; omega
        have h3 : ℓv ≠ ℓP := by intro h; rw [h] at hLeB; dsimp only [ℓP] at hLeB; omega
        have h4 : ℓv ≠ ℓN := by intro h; rw [h] at hLeB; dsimp only [ℓN] at hLeB; omega
        simp [h1, h2, h3, h4, hLv]
      | none =>
        apply (ext_nodeState_none_iff hP' v).mpr
        intro ℓv stv' hLv'
        rw [hLookStream' ℓv] at hLv'
        by_cases h1 : ℓv = ℓI
        · simp only [h1, ↓reduceIte] at hLv'; injection hLv' with hEq; subst hEq
          dsimp only [stI']; rw [hEmptyI.1]; rfl
        · simp only [h1, ↓reduceIte] at hLv'
          by_cases h2 : ℓv = ℓE
          · simp only [h2, ↓reduceIte] at hLv'; injection hLv' with hEq; subst hEq
            dsimp only [stE']; rw [hEmptyE.1]; rfl
          · simp only [h2, ↓reduceIte] at hLv'
            by_cases h3 : ℓv = ℓP
            · simp only [h3, ↓reduceIte] at hLv'; injection hLv' with hEq; subst hEq
              dsimp only [stP']; rw [hEmptyP.1]; rfl
            · simp only [h3, ↓reduceIte] at hLv'
              by_cases h4 : ℓv = ℓN
              · simp only [h4, ↓reduceIte] at hLv'; injection hLv' with hEq; subst hEq
                dsimp only [stN']; simp [mapLookup_set_ne hv, mapLookup]
              · simp only [h4, ↓reduceIte] at hLv'
                exact (ext_nodeState_none_iff hP v).mp hNV ℓv stv' hLv'
  · intro v
    rw [activeNodes_iff_lookup hP', activeNodes_iff_lookup hP]
    constructor
    · intro ⟨ℓv, stv', nst, hLv', hNv'⟩
      rw [hLookStream' ℓv] at hLv'
      by_cases h1 : ℓv = ℓI
      · simp only [h1, ↓reduceIte] at hLv'; injection hLv' with hEq; subst hEq
        dsimp only [stI'] at hNv'; rw [hEmptyI.1] at hNv'; simp [mapLookup] at hNv'
      · simp only [h1, ↓reduceIte] at hLv'
        by_cases h2 : ℓv = ℓE
        · simp only [h2, ↓reduceIte] at hLv'; injection hLv' with hEq; subst hEq
          dsimp only [stE'] at hNv'; rw [hEmptyE.1] at hNv'; simp [mapLookup] at hNv'
        · simp only [h2, ↓reduceIte] at hLv'
          by_cases h3 : ℓv = ℓP
          · simp only [h3, ↓reduceIte] at hLv'; injection hLv' with hEq; subst hEq
            dsimp only [stP'] at hNv'; rw [hEmptyP.1] at hNv'; simp [mapLookup] at hNv'
          · simp only [h3, ↓reduceIte] at hLv'
            by_cases h4 : ℓv = ℓN
            · simp only [h4, ↓reduceIte] at hLv'; injection hLv' with hEq; subst hEq
              dsimp only [stN'] at hNv'
              by_cases hv : v = vU
              · exact Or.inl hv
              · rw [mapLookup_set_ne hv] at hNv'; simp [mapLookup] at hNv'
            · simp only [h4, ↓reduceIte] at hLv'
              exact Or.inr ⟨ℓv, stv', nst, hLv', hNv'⟩
    · intro hOr
      cases hOr with
      | inl hv =>
        subst hv
        refine ⟨ℓN, stN', nstU, ?_, by simp [stN']⟩
        rw [hLookStream' ℓN]; simp [hNeNI, hNeNE, hNeNP]
      | inr hOld =>
        obtain ⟨ℓv, stv, nst, hLv, hNv⟩ := hOld
        have hLeB := hSB ℓv stv hLv
        refine ⟨ℓv, stv, nst, ?_, hNv⟩
        rw [hLookStream' ℓv]
        have h1 : ℓv ≠ ℓI := by intro h; rw [h] at hLeB; dsimp only [ℓI] at hLeB; omega
        have h2 : ℓv ≠ ℓE := by intro h; rw [h] at hLeB; dsimp only [ℓE] at hLeB; omega
        have h3 : ℓv ≠ ℓP := by intro h; rw [h] at hLeB; dsimp only [ℓP] at hLeB; omega
        have h4 : ℓv ≠ ℓN := by intro h; rw [h] at hLeB; dsimp only [ℓN] at hLeB; omega
        simp [h1, h2, h3, h4, hLv]
  · intro σ'
    by_cases hSP : σ' = sPrivU
    · subst hSP; simp only [↓reduceIte]
      apply (ext_scopeState_some_iff hP' σ' sstPU).mpr
      refine ⟨ℓP, stP', ?_, by simp [stP']⟩
      rw [hLookStream' ℓP]; simp [hNePI, hNePE]
    · simp only [hSP, ↓reduceIte]
      by_cases hSE : σ' = sExpU
      · subst hSE; simp only [↓reduceIte]
        apply (ext_scopeState_some_iff hP' σ' sstEU).mpr
        refine ⟨ℓE, stE', ?_, by simp [stE']⟩
        rw [hLookStream' ℓE]; simp [hNeEI]
      · simp only [hSE, ↓reduceIte]
        by_cases hSI : σ' = sInbU
        · subst hSI; simp only [↓reduceIte]
          apply (ext_scopeState_some_iff hP' σ' sstIU).mpr
          refine ⟨ℓI, stI', ?_, by simp [stI']⟩
          rw [hLookStream' ℓI]; simp
        · simp only [hSI, ↓reduceIte]
          cases hSS : s.mat.scopeState σ' with
          | some sst =>
            obtain ⟨ℓs, sts, hLs, hSs⟩ := (ext_scopeState_some_iff hP σ' sst).mp hSS
            have hLeB := hSB ℓs sts hLs
            apply (ext_scopeState_some_iff hP' σ' sst).mpr
            refine ⟨ℓs, sts, ?_, hSs⟩
            rw [hLookStream' ℓs]
            have h1 : ℓs ≠ ℓI := by intro h; rw [h] at hLeB; dsimp only [ℓI] at hLeB; omega
            have h2 : ℓs ≠ ℓE := by intro h; rw [h] at hLeB; dsimp only [ℓE] at hLeB; omega
            have h3 : ℓs ≠ ℓP := by intro h; rw [h] at hLeB; dsimp only [ℓP] at hLeB; omega
            have h4 : ℓs ≠ ℓN := by intro h; rw [h] at hLeB; dsimp only [ℓN] at hLeB; omega
            simp [h1, h2, h3, h4, hLs]
          | none =>
            apply (ext_scopeState_none_iff hP' σ').mpr
            intro ℓs sts' hLs'
            rw [hLookStream' ℓs] at hLs'
            by_cases h1 : ℓs = ℓI
            · simp only [h1, ↓reduceIte] at hLs'; injection hLs' with hEq; subst hEq
              dsimp only [stI']; simp [mapLookup_set_ne hSI, mapLookup]
            · simp only [h1, ↓reduceIte] at hLs'
              by_cases h2 : ℓs = ℓE
              · simp only [h2, ↓reduceIte] at hLs'; injection hLs' with hEq; subst hEq
                dsimp only [stE']; simp [mapLookup_set_ne hSE, mapLookup]
              · simp only [h2, ↓reduceIte] at hLs'
                by_cases h3 : ℓs = ℓP
                · simp only [h3, ↓reduceIte] at hLs'; injection hLs' with hEq; subst hEq
                  dsimp only [stP']; simp [mapLookup_set_ne hSP, mapLookup]
                · simp only [h3, ↓reduceIte] at hLs'
                  by_cases h4 : ℓs = ℓN
                  · simp only [h4, ↓reduceIte] at hLs'; injection hLs' with hEq; subst hEq
                    dsimp only [stN']; rw [hEmptyN.2]; rfl
                  · simp only [h4, ↓reduceIte] at hLs'
                    exact (ext_scopeState_none_iff hP σ').mp hSS ℓs sts' hLs'

private def ext_scMap3 (σP : ScopeId) (sP : ScopeLocalState)
    (σE : ScopeId) (sE : ScopeLocalState)
    (σI : ScopeId) (sI : ScopeLocalState)
    (σ : ScopeId) : Option ScopeLocalState :=
  if σ = σP then some sP
  else if σ = σE then some sE
  else if σ = σI then some sI
  else none

private theorem ext_scMap3_updP {σP σE σI : ScopeId} {sP sP' sE sI : ScopeLocalState}
    (σ : ScopeId) :
    (if σ = σP then some sP' else ext_scMap3 σP sP σE sE σI sI σ) =
      ext_scMap3 σP sP' σE sE σI sI σ := by
  unfold ext_scMap3
  by_cases h : σ = σP <;> simp [h]

private theorem ext_scMap3_updE {σP σE σI : ScopeId} {sP sE sE' sI : ScopeLocalState}
    (hPE : σP ≠ σE) (σ : ScopeId) :
    (if σ = σE then some sE' else ext_scMap3 σP sP σE sE σI sI σ) =
      ext_scMap3 σP sP σE sE' σI sI σ := by
  unfold ext_scMap3
  by_cases hE : σ = σE
  · subst hE; simp [hPE.symm]
  · simp [hE]

private theorem ext_scMap3_updI {σP σE σI : ScopeId} {sP sE sI sI' : ScopeLocalState}
    (hPI : σP ≠ σI) (hEI : σE ≠ σI) (σ : ScopeId) :
    (if σ = σI then some sI' else ext_scMap3 σP sP σE sE σI sI σ) =
      ext_scMap3 σP sP σE sE σI sI' σ := by
  unfold ext_scMap3
  by_cases hI : σ = σI
  · subst hI; simp [hPI.symm, hEI.symm]
  · simp [hI]

@[simp] private theorem ext_bump_homeLog (s : ScopeLocalState) : (bumpScopeEpoch s).homeLog = s.homeLog := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_owner (s : ScopeLocalState) : (bumpScopeEpoch s).owner = s.owner := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_role (s : ScopeLocalState) : (bumpScopeEpoch s).role = s.role := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_scopeEpoch (s : ScopeLocalState) : (bumpScopeEpoch s).scopeEpoch = s.scopeEpoch + 1 := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_vis (s : ScopeLocalState) : (bumpScopeEpoch s).vis = s.vis := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_visPubEpoch (s : ScopeLocalState) : (bumpScopeEpoch s).visPubEpoch = s.visPubEpoch := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_visReaderEpoch (s : ScopeLocalState) : (bumpScopeEpoch s).visReaderEpoch = s.visReaderEpoch := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_admins (s : ScopeLocalState) : (bumpScopeEpoch s).admins = s.admins := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_aclGrants (s : ScopeLocalState) : (bumpScopeEpoch s).aclGrants = s.aclGrants := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_data (s : ScopeLocalState) : (bumpScopeEpoch s).data = s.data := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_ov (s : ScopeLocalState) : (bumpScopeEpoch s).ov = s.ov := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_scopeArtifacts (s : ScopeLocalState) : (bumpScopeEpoch s).scopeArtifacts = s.scopeArtifacts := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_quota (s : ScopeLocalState) : (bumpScopeEpoch s).quota = s.quota := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_watchSubs (s : ScopeLocalState) : (bumpScopeEpoch s).watchSubs = s.watchSubs := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_invFrames (s : ScopeLocalState) : (bumpScopeEpoch s).invFrames = s.invFrames := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
@[simp] private theorem ext_bump_boundaryReqs (s : ScopeLocalState) : (bumpScopeEpoch s).boundaryReqs = s.boundaryReqs := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl
private theorem ext_bump_chanCursor (s : ScopeLocalState) :
    (bumpScopeEpoch s).chanCursor = if s.role == .exp then mapSet ch0 (s.scopeEpoch + 1) s.chanCursor else s.chanCursor := by
  unfold bumpScopeEpoch; dsimp only; split <;> rfl

private theorem ext_ite_self_eq {α : Type} (p : PrincipalId) (a b : α) :
    (if p = p then a else b) = a := by
  simp

private def ext_artVer {cfg : Config} (ec : ExtensibleConfig cfg) : Artifact :=
  { kind := .verifier, author := ec.pM2, reqPrims := [ec.uClaim, uBoot],
    declCaps := CapMask.bot, depRefs := [], payload := .valNat 1 }

private def ext_artSch {cfg : Config} (ec : ExtensibleConfig cfg) : Artifact :=
  { kind := .schema, author := ec.pM2, reqPrims := [uPure],
    declCaps := CapMask.bot, depRefs := [], payload := .valNat 2 }

private def ext_artOp {cfg : Config} (ec : ExtensibleConfig cfg) : Artifact :=
  { kind := .operator, author := ec.pM2, reqPrims := [uPure],
    declCaps := CapMask.bot, depRefs := [], payload := .valNat 3 }

private theorem ext_phase_boot (cfg : Config) (ec : ExtensibleConfig cfg) :
    let B : Nat := 3 + cfg.v0NodeLog.kind + cfg.v0PrivLog.kind + cfg.v0ExpLog.kind + cfg.v0InbLog.kind
    let artVer := ext_artVer ec
    let artSch := ext_artSch ec
    let artOp := ext_artOp ec
    let dVer := artifactDigest artVer
    let dSch := artifactDigest artSch
    let dOp := artifactDigest artOp
    ∃ (trBoot : List Label) (s11 : State) (sstP1 sstE8 sstI2 : ScopeLocalState) (snap8 : ExpSnapshot),
      Steps (initState cfg) trBoot s11 ∧
      s11.cfg = cfg ∧
      MatPlacementWF cfg s11.mat ∧
      ExtNoDupScopes s11.mat ∧
      ExtStreamBound B s11.mat ∧
      s11.mat.bnd cfg =
        { clock := 0, enrolledPrincipals := dedup (cfg.initPrincipals.map (·.1)),
          enrollPolicy := d0Enroll, pendingAuth := [], usedReqIds := [] } ∧
      (∀ v, s11.mat.nodeState v = (initMat cfg).nodeState v) ∧
      (∀ v, v ∈ s11.mat.activeNodes ↔ v = v0) ∧
      (∀ σ, s11.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP1 cfg.v0ExpScope sstE8 cfg.v0InbScope sstI2 σ) ∧
      dVer ≠ dSch ∧ dVer ≠ dOp ∧ dSch ≠ dOp ∧
      ec.pM2 ∈ sstP1.admins ∧
      sstP1.scopeArtifacts = [] ∧ sstP1.invFrames = [] ∧ sstP1.boundaryReqs = [] ∧
      ec.pM2 ∈ sstI2.admins ∧
      sstI2.scopeArtifacts = [] ∧ sstI2.invFrames = [] ∧ sstI2.boundaryReqs = [] ∧
      sstI2.quota = { maxOpenPerSender := .finite 24, maxPayloadUnits := .finite 1024 } ∧
      ec.pM2 ∈ sstE8.admins ∧
      sstE8.role = .exp ∧
      sstE8.scopeEpoch = 8 ∧
      sstE8.vis = Visibility.publicAuth ∧
      sstE8.visPubEpoch = some 0 ∧
      sstE8.visReaderEpoch = [] ∧
      sstE8.aclGrants = [] ∧
      sstE8.invFrames = [] ∧
      sstE8.boundaryReqs = [] ∧
      mapLookup dVer sstE8.scopeArtifacts = some (artVer, 3) ∧
      mapLookup dSch sstE8.scopeArtifacts = some (artSch, 5) ∧
      mapLookup dOp sstE8.scopeArtifacts = some (artOp, 7) ∧
      mapLookup ⟨2⟩ sstE8.ov = some (.localValue dSch, 5) ∧
      mapLookup ⟨3⟩ sstE8.ov = some (.localValue dOp, 7) ∧
      mapLookup ch0 sstE8.chanCursor = some 8 ∧
      mapLookup ⟨1⟩ sstE8.chanCursor = some 7 ∧
      mapLookup 8 sstE8.expSnaps = some snap8 ∧
      snap8.vis = Visibility.publicAuth ∧
      snap8.ov = sstE8.ov := by
  intro B artVer artSch artOp dVer dSch dOp
  have hValid := ec.valid
  obtain ⟨_hCN, hCP, hCE, hCI, _hUBoot, _hUPure, _hATTL, _hSTTL, _, hNDS0⟩ :=
    ext_valid_customStreams hValid
  obtain ⟨hPNeE0, hPNeI0, hENeI0⟩ := noDupList3_distinct hNDS0
  have hB3 : 3 ≤ B := by dsimp only [B]; omega
  have hB1 : 1 ≤ B := by omega
  have hBN : cfg.v0NodeLog.kind ≤ B := by dsimp only [B]; omega
  have hBP : cfg.v0PrivLog.kind ≤ B := by dsimp only [B]; omega
  have hBE : cfg.v0ExpLog.kind ≤ B := by dsimp only [B]; omega
  have hBI : cfg.v0InbLog.kind ≤ B := by dsimp only [B]; omega
  let s0 := initState cfg
  have hP0 : MatPlacementWF cfg s0.mat := initMat_placementWF cfg hValid
  have hND0 : ExtNoDupScopes s0.mat := ext_initMat_noDupScopes cfg
  have hSB0 : ExtStreamBound B s0.mat := ext_initMat_streamBound hB3 hBN hBP hBE hBI
  have hBnd0 := ext_initMat_bnd cfg
  obtain ⟨hPrinM1_0, hActM1_0⟩ := ext_initMat_prinState_mem hValid ec.hM1Init
  obtain ⟨hPrinM2_0, hActM2_0⟩ := ext_initMat_prinState_mem hValid ec.hM2Init
  have hBootM1 : CredRule.bootKey ⟨ec.skM1.id⟩ ∈ dedup ec.bindM1 := (mem_dedup _ _).mpr ec.hM1Boot
  have hBootM2 : CredRule.bootKey ⟨ec.skM2.id⟩ ∈ dedup ec.bindM2 := (mem_dedup _ _).mpr ec.hM2Boot
  obtain ⟨hNode0, hActN0, hScP0, hScE0, hScI0, hScOther0⟩ := ext_initMat_node_and_scopes hValid
  let sstP_0 := mkInitialScopeState cfg.v0PrivLog v0 .priv d0VisPriv none cfg.initV0Admins []
  let sstE_0 := mkInitialScopeState cfg.v0ExpLog v0 .exp Visibility.publicAuth (some 0) cfg.initV0Admins []
  let sstI_0 := mkInitialScopeState cfg.v0InbLog v0 .inb d0VisInb none cfg.initV0Admins []
  have hSc0 : ∀ σ, s0.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP_0 cfg.v0ExpScope sstE_0 cfg.v0InbScope sstI_0 σ := by
    intro σ; unfold ext_scMap3
    by_cases h1 : σ = cfg.v0PrivScope
    · subst h1; simp [s0, initState]; exact hScP0
    · simp only [h1, ↓reduceIte]
      by_cases h2 : σ = cfg.v0ExpScope
      · subst h2; simp [s0, initState]; exact hScE0
      · simp only [h2, ↓reduceIte]
        by_cases h3 : σ = cfg.v0InbScope
        · subst h3; simp [s0, initState]; exact hScI0
        · simp only [h3, ↓reduceIte]; exact hScOther0 σ h1 h2 h3
  have hM1InInitAdm : ec.pM1 ∈ dedup cfg.initV0Admins := (mem_dedup _ _).mpr ec.hM1Admin
  let patchAdm := PolicyPatch.setAdmins [ec.pM1, ec.pM2]
  have hNotEnrAdm : ∀ pol, patchAdm ≠ .setEnrollPolicy pol := fun _ h => by dsimp only [patchAdm] at h; cases h
  have hNotCascAdm : ∀ cs, patchAdm ≠ .setCascadeSteps cs := fun _ h => by dsimp only [patchAdm] at h; cases h
  obtain ⟨s1, hSt1, hCfg1, hP1, hND1, hSB1, hBnd1, hPr1, hNd1, hAn1, hSc1_raw⟩ :=
    ext_boot_managePolicy (s := s0) hValid hP0 hND0 hSB0 hB1 hActM1_0 hPrinM1_0 hBootM1
      (σ := cfg.v0PrivScope) (sst := sstP_0) (patch := patchAdm)
      (by rw [hSc0]; simp [ext_scMap3]) hM1InInitAdm hCP hNotEnrAdm hNotCascAdm
  let sstP_1 := applyPolicyPatch sstP_0 patchAdm
  have hSc1 : ∀ σ, s1.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP_1 cfg.v0ExpScope sstE_0 cfg.v0InbScope sstI_0 σ :=
    fun σ => (hSc1_raw σ).trans (by rw [hSc0 σ]; exact ext_scMap3_updP σ)
  have hActM1_1 : ec.pM1 ∈ s1.mat.activePrincipals s1.cfg := by unfold MatState.activePrincipals at hActM1_0 ⊢; rw [hBnd1]; exact hActM1_0
  have hPrinM1_1 := (hPr1 ec.pM1).trans (ext_ite_self_eq ec.pM1 _ _)
  obtain ⟨s2, hSt2, hCfg2, hP2, hND2, hSB2, hBnd2, hPr2, hNd2, hAn2, hSc2_raw⟩ :=
    ext_boot_managePolicy (s := s1) (by rw [hCfg1]; exact hValid) hP1 hND1 hSB1 hB1 hActM1_1 hPrinM1_1 hBootM1
      (σ := cfg.v0ExpScope) (sst := sstE_0) (patch := patchAdm)
      (by rw [hSc1]; simp [ext_scMap3, hPNeE0.symm]) hM1InInitAdm hCE hNotEnrAdm hNotCascAdm
  let sstE_1 := applyPolicyPatch sstE_0 patchAdm
  have hSc2 : ∀ σ, s2.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP_1 cfg.v0ExpScope sstE_1 cfg.v0InbScope sstI_0 σ :=
    fun σ => (hSc2_raw σ).trans (by rw [hSc1 σ]; exact ext_scMap3_updE hPNeE0 σ)
  have hActM1_2 : ec.pM1 ∈ s2.mat.activePrincipals s2.cfg := by unfold MatState.activePrincipals at hActM1_1 ⊢; rw [hBnd2]; exact hActM1_1
  have hPrinM1_2 := (hPr2 ec.pM1).trans (ext_ite_self_eq ec.pM1 _ _)
  obtain ⟨s3, hSt3, hCfg3, hP3, hND3, hSB3, hBnd3, hPr3, hNd3, hAn3, hSc3_raw⟩ :=
    ext_boot_managePolicy (s := s2) (by rw [hCfg2, hCfg1]; exact hValid) hP2 hND2 hSB2 hB1 hActM1_2 hPrinM1_2 hBootM1
      (σ := cfg.v0InbScope) (sst := sstI_0) (patch := patchAdm)
      (by rw [hSc2]; simp [ext_scMap3, hPNeI0.symm, hENeI0.symm]) hM1InInitAdm hCI hNotEnrAdm hNotCascAdm
  let sstI_1 := applyPolicyPatch sstI_0 patchAdm
  have hSc3 : ∀ σ, s3.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP_1 cfg.v0ExpScope sstE_1 cfg.v0InbScope sstI_1 σ :=
    fun σ => (hSc3_raw σ).trans (by rw [hSc2 σ]; exact ext_scMap3_updI hPNeI0 hENeI0 σ)
  have hCfg30 : s3.cfg = cfg := hCfg3.trans (hCfg2.trans hCfg1)
  have hBnd30 : s3.mat.bnd s3.cfg = s0.mat.bnd cfg := hBnd3.trans (hBnd2.trans hBnd1)
  have hActM2_3 : ec.pM2 ∈ s3.mat.activePrincipals s3.cfg := by
    unfold MatState.activePrincipals at hActM2_0 ⊢; rw [hBnd30]; exact hActM2_0
  have hPrinM2_3 : s3.mat.prinState s3.cfg ec.pM2 =
      some { authBinding := dedup ec.bindM2, prinRecKey := ec.pkRecM2, prinNonce := 0, sessions := [], heldLinks := [] } := by
    rw [hPr3 ec.pM2]; simp only [ec.hNeM.symm, ↓reduceIte]
    rw [hPr2 ec.pM2]; simp only [ec.hNeM.symm, ↓reduceIte]
    rw [hPr1 ec.pM2]; simp only [ec.hNeM.symm, ↓reduceIte]
    exact hPrinM2_0
  have hM2AdmE1 : ec.pM2 ∈ sstE_1.admins := by
    dsimp only [sstE_1, sstE_0, patchAdm, applyPolicyPatch, mkInitialScopeState]; simp [mem_dedup]
  have hM2AdmP1 : ec.pM2 ∈ sstP_1.admins := by
    dsimp only [sstP_1, sstP_0, patchAdm, applyPolicyPatch, mkInitialScopeState]; simp [mem_dedup]
  have hM2AdmI1 : ec.pM2 ∈ sstI_1.admins := by
    dsimp only [sstI_1, sstI_0, patchAdm, applyPolicyPatch, mkInitialScopeState]; simp [mem_dedup]
  have hVerNeSch : dVer ≠ dSch := by
    intro h
    have hEq := artifactDigest_injective h
    dsimp only [artVer, artSch, ext_artVer, ext_artSch] at hEq
    cases hEq
  have hVerNeOp : dVer ≠ dOp := by
    intro h
    have hEq := artifactDigest_injective h
    dsimp only [artVer, artOp, ext_artVer, ext_artOp] at hEq
    cases hEq
  have hSchNeOp : dSch ≠ dOp := by
    intro h
    have hEq := artifactDigest_injective h
    dsimp only [artSch, artOp, ext_artSch, ext_artOp] at hEq
    cases hEq
  have hOtherArtEmpty : ∀ (sP sE sI : ScopeLocalState) (d0 : Digest),
      sP.scopeArtifacts = [] → sI.scopeArtifacts = [] →
      ∀ σ2 sst2, σ2 ≠ cfg.v0ExpScope →
        ext_scMap3 cfg.v0PrivScope sP cfg.v0ExpScope sE cfg.v0InbScope sI σ2 = some sst2 →
        mapLookup d0 sst2.scopeArtifacts = none := by
    intro sP sE sI d0 hEP hEI σ2 sst2 hNeE hLook2
    unfold ext_scMap3 at hLook2
    by_cases h1 : σ2 = cfg.v0PrivScope
    · simp only [h1, ↓reduceIte] at hLook2; injection hLook2 with hEq; rw [← hEq, hEP]; rfl
    · simp only [h1, ↓reduceIte, hNeE] at hLook2
      by_cases h3 : σ2 = cfg.v0InbScope
      · simp only [h3, ↓reduceIte] at hLook2; injection hLook2 with hEq; rw [← hEq, hEI]; rfl
      · simp [h3] at hLook2
  have hE1_props : sstE_1.homeLog = cfg.v0ExpLog ∧ sstE_1.role = .exp ∧ sstE_1.watchSubs = [] ∧
      sstE_1.scopeEpoch = 1 ∧ sstE_1.scopeArtifacts = [] ∧ sstE_1.ov = [] ∧
      sstE_1.vis = Visibility.publicAuth ∧ sstE_1.visPubEpoch = some 0 ∧
      sstE_1.visReaderEpoch = [] ∧ sstE_1.aclGrants = [] ∧
      sstE_1.invFrames = [] ∧ sstE_1.boundaryReqs = [] := by
    dsimp only [sstE_1, sstE_0, patchAdm, applyPolicyPatch, mkInitialScopeState]; simp
  obtain ⟨s4, hSt4, hCfg4, hP4, hND4, hSB4, hBnd4, hPr4, hNd4, hAn4, hSc4_raw⟩ :=
    ext_boot_storeArtifact (s := s3) (by rw [hCfg30]; exact hValid) hP3 hND3 hSB3 hB1 hActM2_3 hPrinM2_3 hBootM2
      (σ := cfg.v0ExpScope) (sst := sstE_1) (art := artVer)
      (by rw [hSc3]; simp [ext_scMap3, hPNeE0.symm]) hM2AdmE1 (by rw [hE1_props.1]; exact hCE) rfl
  let sstE_2 := bumpScopeEpoch { sstE_1 with scopeArtifacts := mapSet dVer (artVer, sstE_1.scopeEpoch + 1) sstE_1.scopeArtifacts }
  have hSc4 : ∀ σ, s4.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP_1 cfg.v0ExpScope sstE_2 cfg.v0InbScope sstI_1 σ :=
    fun σ => (hSc4_raw σ).trans (by rw [hSc3 σ]; exact ext_scMap3_updE hPNeE0 σ)
  have hCfg40 : s4.cfg = cfg := hCfg4.trans hCfg30
  have hActM2_4 : ec.pM2 ∈ s4.mat.activePrincipals s4.cfg := by unfold MatState.activePrincipals at hActM2_3 ⊢; rw [hBnd4]; exact hActM2_3
  have hPrinM2_4 := (hPr4 ec.pM2).trans (ext_ite_self_eq ec.pM2 _ _)
  obtain ⟨s5, hSt5, hCfg5, hP5, hND5, hSB5, hBnd5, hPr5, hNd5, hAn5, hSc5_raw⟩ :=
    ext_boot_setOverlay (s := s4) (by rw [hCfg40]; exact hValid) hP4 hND4 hSB4 hB1 hActM2_4 hPrinM2_4 hBootM2
      (σ := cfg.v0ExpScope) (sst := sstE_2) (k := ⟨1⟩) (d := dVer) (art := artVer) (ew := 2)
      (by rw [hSc4]; simp [ext_scMap3, hPNeE0.symm])
      (by simp [sstE_2, hM2AdmE1])
      (by simp [sstE_2, hE1_props.2.1]) (by simp [sstE_2, hE1_props.2.2.1])
      (by simp [sstE_2, hE1_props.1, hCE])
      (by simp [sstE_2, hE1_props.2.2.2.1])
      (fun σ2 sst2 hNe hL => hOtherArtEmpty sstP_1 sstE_2 sstI_1 dVer (by simp [sstP_1, sstP_0, patchAdm, applyPolicyPatch, mkInitialScopeState]) (by simp [sstI_1, sstI_0, patchAdm, applyPolicyPatch, mkInitialScopeState]) σ2 sst2 hNe ((hSc4 σ2).symm.trans hL))
  let sstE_3 := bumpScopeEpoch
    { sstE_2 with
      ov := mapSet ⟨1⟩ (.localValue dVer, sstE_2.scopeEpoch + 1) sstE_2.ov
      scopeArtifacts := mapSet dVer (artVer, sstE_2.scopeEpoch + 1) sstE_2.scopeArtifacts }
  have hSc5 : ∀ σ, s5.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP_1 cfg.v0ExpScope sstE_3 cfg.v0InbScope sstI_1 σ :=
    fun σ => (hSc5_raw σ).trans (by rw [hSc4 σ]; exact ext_scMap3_updE hPNeE0 σ)
  have hCfg50 : s5.cfg = cfg := hCfg5.trans hCfg40
  have hActM2_5 : ec.pM2 ∈ s5.mat.activePrincipals s5.cfg := by unfold MatState.activePrincipals at hActM2_4 ⊢; rw [hBnd5]; exact hActM2_4
  have hPrinM2_5 := (hPr5 ec.pM2).trans (ext_ite_self_eq ec.pM2 _ _)
  obtain ⟨s6, hSt6, hCfg6, hP6, hND6, hSB6, hBnd6, hPr6, hNd6, hAn6, hSc6_raw⟩ :=
    ext_boot_storeArtifact (s := s5) (by rw [hCfg50]; exact hValid) hP5 hND5 hSB5 hB1 hActM2_5 hPrinM2_5 hBootM2
      (σ := cfg.v0ExpScope) (sst := sstE_3) (art := artSch)
      (by rw [hSc5]; simp [ext_scMap3, hPNeE0.symm])
      (by simp [sstE_3, sstE_2, hM2AdmE1])
      (by simp [sstE_3, sstE_2, hE1_props.1, hCE]) rfl
  let sstE_4 := bumpScopeEpoch { sstE_3 with scopeArtifacts := mapSet dSch (artSch, sstE_3.scopeEpoch + 1) sstE_3.scopeArtifacts }
  have hSc6 : ∀ σ, s6.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP_1 cfg.v0ExpScope sstE_4 cfg.v0InbScope sstI_1 σ :=
    fun σ => (hSc6_raw σ).trans (by rw [hSc5 σ]; exact ext_scMap3_updE hPNeE0 σ)
  have hCfg60 : s6.cfg = cfg := hCfg6.trans hCfg50
  have hActM2_6 : ec.pM2 ∈ s6.mat.activePrincipals s6.cfg := by unfold MatState.activePrincipals at hActM2_5 ⊢; rw [hBnd6]; exact hActM2_5
  have hPrinM2_6 := (hPr6 ec.pM2).trans (ext_ite_self_eq ec.pM2 _ _)
  obtain ⟨s7, hSt7, hCfg7, hP7, hND7, hSB7, hBnd7, hPr7, hNd7, hAn7, hSc7_raw⟩ :=
    ext_boot_setOverlay (s := s6) (by rw [hCfg60]; exact hValid) hP6 hND6 hSB6 hB1 hActM2_6 hPrinM2_6 hBootM2
      (σ := cfg.v0ExpScope) (sst := sstE_4) (k := ⟨2⟩) (d := dSch) (art := artSch) (ew := 4)
      (by rw [hSc6]; simp [ext_scMap3, hPNeE0.symm])
      (by simp [sstE_4, sstE_3, sstE_2, hM2AdmE1])
      (by simp [sstE_4, sstE_3, sstE_2, hE1_props.2.1]) (by simp [sstE_4, sstE_3, sstE_2, hE1_props.2.2.1])
      (by simp [sstE_4, sstE_3, sstE_2, hE1_props.1, hCE])
      (by simp [sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.1])
      (fun σ2 sst2 hNe hL => hOtherArtEmpty sstP_1 sstE_4 sstI_1 dSch (by simp [sstP_1, sstP_0, patchAdm, applyPolicyPatch, mkInitialScopeState]) (by simp [sstI_1, sstI_0, patchAdm, applyPolicyPatch, mkInitialScopeState]) σ2 sst2 hNe ((hSc6 σ2).symm.trans hL))
  let sstE_5 := bumpScopeEpoch
    { sstE_4 with
      ov := mapSet ⟨2⟩ (.localValue dSch, sstE_4.scopeEpoch + 1) sstE_4.ov
      scopeArtifacts := mapSet dSch (artSch, sstE_4.scopeEpoch + 1) sstE_4.scopeArtifacts }
  have hSc7 : ∀ σ, s7.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP_1 cfg.v0ExpScope sstE_5 cfg.v0InbScope sstI_1 σ :=
    fun σ => (hSc7_raw σ).trans (by rw [hSc6 σ]; exact ext_scMap3_updE hPNeE0 σ)
  have hCfg70 : s7.cfg = cfg := hCfg7.trans hCfg60
  have hActM2_7 : ec.pM2 ∈ s7.mat.activePrincipals s7.cfg := by unfold MatState.activePrincipals at hActM2_6 ⊢; rw [hBnd7]; exact hActM2_6
  have hPrinM2_7 := (hPr7 ec.pM2).trans (ext_ite_self_eq ec.pM2 _ _)
  obtain ⟨s8, hSt8, hCfg8, hP8, hND8, hSB8, hBnd8, hPr8, hNd8, hAn8, hSc8_raw⟩ :=
    ext_boot_storeArtifact (s := s7) (by rw [hCfg70]; exact hValid) hP7 hND7 hSB7 hB1 hActM2_7 hPrinM2_7 hBootM2
      (σ := cfg.v0ExpScope) (sst := sstE_5) (art := artOp)
      (by rw [hSc7]; simp [ext_scMap3, hPNeE0.symm])
      (by simp [sstE_5, sstE_4, sstE_3, sstE_2, hM2AdmE1])
      (by simp [sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.1, hCE]) rfl
  let sstE_6 := bumpScopeEpoch { sstE_5 with scopeArtifacts := mapSet dOp (artOp, sstE_5.scopeEpoch + 1) sstE_5.scopeArtifacts }
  have hSc8 : ∀ σ, s8.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP_1 cfg.v0ExpScope sstE_6 cfg.v0InbScope sstI_1 σ :=
    fun σ => (hSc8_raw σ).trans (by rw [hSc7 σ]; exact ext_scMap3_updE hPNeE0 σ)
  have hCfg80 : s8.cfg = cfg := hCfg8.trans hCfg70
  have hActM2_8 : ec.pM2 ∈ s8.mat.activePrincipals s8.cfg := by unfold MatState.activePrincipals at hActM2_7 ⊢; rw [hBnd8]; exact hActM2_7
  have hPrinM2_8 := (hPr8 ec.pM2).trans (ext_ite_self_eq ec.pM2 _ _)
  obtain ⟨s9, hSt9, hCfg9, hP9, hND9, hSB9, hBnd9, hPr9, hNd9, hAn9, hSc9_raw⟩ :=
    ext_boot_setOverlay (s := s8) (by rw [hCfg80]; exact hValid) hP8 hND8 hSB8 hB1 hActM2_8 hPrinM2_8 hBootM2
      (σ := cfg.v0ExpScope) (sst := sstE_6) (k := ⟨3⟩) (d := dOp) (art := artOp) (ew := 6)
      (by rw [hSc8]; simp [ext_scMap3, hPNeE0.symm])
      (by simp [sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hM2AdmE1])
      (by simp [sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.1]) (by simp [sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.1])
      (by simp [sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.1, hCE])
      (by simp [sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.1])
      (fun σ2 sst2 hNe hL => hOtherArtEmpty sstP_1 sstE_6 sstI_1 dOp (by simp [sstP_1, sstP_0, patchAdm, applyPolicyPatch, mkInitialScopeState]) (by simp [sstI_1, sstI_0, patchAdm, applyPolicyPatch, mkInitialScopeState]) σ2 sst2 hNe ((hSc8 σ2).symm.trans hL))
  let sstE_7 := bumpScopeEpoch
    { sstE_6 with
      ov := mapSet ⟨3⟩ (.localValue dOp, sstE_6.scopeEpoch + 1) sstE_6.ov
      scopeArtifacts := mapSet dOp (artOp, sstE_6.scopeEpoch + 1) sstE_6.scopeArtifacts }
  have hSc9 : ∀ σ, s9.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP_1 cfg.v0ExpScope sstE_7 cfg.v0InbScope sstI_1 σ :=
    fun σ => (hSc9_raw σ).trans (by rw [hSc8 σ]; exact ext_scMap3_updE hPNeE0 σ)
  have hCfg90 : s9.cfg = cfg := hCfg9.trans hCfg80
  have hActM2_9 : ec.pM2 ∈ s9.mat.activePrincipals s9.cfg := by unfold MatState.activePrincipals at hActM2_8 ⊢; rw [hBnd9]; exact hActM2_8
  have hPrinM2_9 := (hPr9 ec.pM2).trans (ext_ite_self_eq ec.pM2 _ _)
  have hNd9_v0 : s9.mat.nodeState v0 = some
      { homeLog := cfg.v0NodeLog, privScope := cfg.v0PrivScope, expScope := cfg.v0ExpScope,
        inbScope := cfg.v0InbScope, recoveryAnchors := cfg.initV0Anchors, recoveryEpoch := 0 } := by
    rw [hNd9, hNd8, hNd7, hNd6, hNd5, hNd4, hNd3, hNd2, hNd1]
    dsimp only [s0, initState]
    simpa using hNode0 v0
  obtain ⟨s10, hSt10, hCfg10, hP10, hND10, hSB10, hBnd10, hPr10, hNd10, hAn10, hSc10_raw⟩ :=
    ext_boot_publishChannel (s := s9) (by rw [hCfg90]; exact hValid) hP9 hND9 hSB9 hB1 hActM2_9 hPrinM2_9 hBootM2
      (v := v0) (sstExp := sstE_7) (ch := ⟨1⟩) (cursor := 7) hNd9_v0
      (by dsimp only; rw [hSc9]; simp [ext_scMap3, hPNeE0.symm])
      (by simp [sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hM2AdmE1])
      (by simp [sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.1, hCE])
      (by decide)
      (by simp [sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.1])
  let sstE_8 := bumpScopeEpoch { sstE_7 with chanCursor := mapSet ⟨1⟩ 7 sstE_7.chanCursor }
  have hSc10 : ∀ σ, s10.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP_1 cfg.v0ExpScope sstE_8 cfg.v0InbScope sstI_1 σ :=
    fun σ => (hSc10_raw σ).trans (by dsimp only; rw [hSc9 σ]; exact ext_scMap3_updE hPNeE0 σ)
  have hCfg10_0 : s10.cfg = cfg := hCfg10.trans hCfg90
  have hActM2_10 : ec.pM2 ∈ s10.mat.activePrincipals s10.cfg := by unfold MatState.activePrincipals at hActM2_9 ⊢; rw [hBnd10]; exact hActM2_9
  have hPrinM2_10 := (hPr10 ec.pM2).trans (ext_ite_self_eq ec.pM2 _ _)
  let newQ : InboundQuota := { maxOpenPerSender := .finite 24, maxPayloadUnits := .finite 1024 }
  obtain ⟨s11, hSt11, hCfg11, hP11, hND11, hSB11, hBnd11, _hPr11, hNd11, hAn11, hSc11_raw⟩ :=
    ext_boot_managePolicy (s := s10) (by rw [hCfg10_0]; exact hValid) hP10 hND10 hSB10 hB1 hActM2_10 hPrinM2_10 hBootM2
      (σ := cfg.v0InbScope) (sst := sstI_1) (patch := .setQuota newQ)
      (by rw [hSc10]; simp [ext_scMap3, hPNeI0.symm, hENeI0.symm])
      hM2AdmI1
      (by simp [sstI_1, sstI_0, patchAdm, applyPolicyPatch, mkInitialScopeState, hCI])
      (fun _ h => by cases h)
      (fun _ h => by cases h)
  let sstI_2 := applyPolicyPatch sstI_1 (.setQuota newQ)
  have hCfg11_0 : s11.cfg = cfg := hCfg11.trans hCfg10_0
  have hBnd11_0 : s11.mat.bnd cfg =
      { clock := 0, enrolledPrincipals := dedup (cfg.initPrincipals.map (·.1)),
        enrollPolicy := d0Enroll, pendingAuth := [], usedReqIds := [] } := by
    have hChain := hBnd11.trans (hBnd10.trans (hBnd9.trans (hBnd8.trans (hBnd7.trans (hBnd6.trans (hBnd5.trans (hBnd4.trans hBnd30)))))))
    rw [hCfg11_0] at hChain
    exact hChain.trans hBnd0
  have h1Ne0 : (⟨1⟩ : ChannelId) ≠ ch0 := by decide
  have h2Ne3 : (⟨2⟩ : SymbolKey) ≠ ⟨3⟩ := by decide
  have hR7 : sstE_7.role = .exp := by simp [sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.1]
  have hE7 : sstE_7.scopeEpoch = 7 := by simp [sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.1]
  have hV7 : sstE_7.vis = Visibility.publicAuth := by simp [sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.2.2.2.1]
  let snap8 := mkExpSnapshot { { sstE_7 with chanCursor := mapSet ⟨1⟩ 7 sstE_7.chanCursor } with
    scopeEpoch := 8, chanCursor := mapSet ch0 8 (mapSet ⟨1⟩ 7 sstE_7.chanCursor) }
  refine ⟨_, s11, sstP_1, sstE_8, sstI_2, snap8,
    Steps.cons hSt1 (Steps.cons hSt2 (Steps.cons hSt3 (Steps.cons hSt4 (Steps.cons hSt5
      (Steps.cons hSt6 (Steps.cons hSt7 (Steps.cons hSt8 (Steps.cons hSt9 (Steps.cons hSt10
      (Steps.cons hSt11 (Steps.nil s11))))))))))),
    hCfg11_0, by rw [← hCfg11_0]; exact hP11, hND11, hSB11, hBnd11_0,
    fun v => by rw [hNd11, hNd10, hNd9, hNd8, hNd7, hNd6, hNd5, hNd4, hNd3, hNd2, hNd1]; rfl,
    fun v => by rw [hAn11, hAn10, hAn9, hAn8, hAn7, hAn6, hAn5, hAn4, hAn3, hAn2, hAn1]; exact hActN0 v,
    fun σ => (hSc11_raw σ).trans (by rw [hSc10 σ]; exact ext_scMap3_updI hPNeI0 hENeI0 σ),
    hVerNeSch, hVerNeOp, hSchNeOp,
    hM2AdmP1,
    by simp [sstP_1, sstP_0, patchAdm, applyPolicyPatch, mkInitialScopeState],
    by simp [sstP_1, sstP_0, patchAdm, applyPolicyPatch, mkInitialScopeState],
    by simp [sstP_1, sstP_0, patchAdm, applyPolicyPatch, mkInitialScopeState],
    by simp [sstI_2, sstI_1, sstI_0, patchAdm, applyPolicyPatch, mkInitialScopeState, mem_dedup],
    by simp [sstI_2, sstI_1, sstI_0, patchAdm, applyPolicyPatch, mkInitialScopeState],
    by simp [sstI_2, sstI_1, sstI_0, patchAdm, applyPolicyPatch, mkInitialScopeState],
    by simp [sstI_2, sstI_1, sstI_0, patchAdm, applyPolicyPatch, mkInitialScopeState],
    by simp [sstI_2, applyPolicyPatch, newQ],
    by simp [sstE_8, sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hM2AdmE1],
    by simp [sstE_8, hR7],
    by simp [sstE_8, hE7],
    by simp [sstE_8, hV7],
    by simp [sstE_8, sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.2.2.2.2.1],
    by simp [sstE_8, sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.2.2.2.2.2.1],
    by simp [sstE_8, sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.2.2.2.2.2.2.1],
    by simp [sstE_8, sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.2.2.2.2.2.2.2.1],
    by simp [sstE_8, sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.2.2.2.2.2.2.2.2],
    by simp [sstE_8, sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.1,
         mapLookup_set_ne hVerNeOp, mapLookup_set_ne hVerNeSch],
    by simp [sstE_8, sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.1,
         mapLookup_set_ne hSchNeOp],
    by simp [sstE_8, sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.1],
    by simp [sstE_8, sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.1,
         mapLookup_set_ne h2Ne3],
    by simp [sstE_8, sstE_7, sstE_6, sstE_5, sstE_4, sstE_3, sstE_2, hE1_props.2.2.2.1],
    by dsimp only [sstE_8]; rw [ext_bump_chanCursor]; simp [hR7, hE7],
    by dsimp only [sstE_8]; rw [ext_bump_chanCursor]; simp [hR7, mapLookup_set_ne h1Ne0],
    by dsimp only [sstE_8, snap8]; unfold bumpScopeEpoch; simp [hR7, hE7],
    by dsimp only [snap8, mkExpSnapshot]; exact hV7,
    by simp [sstE_8, snap8, mkExpSnapshot]⟩

private theorem ext_phase_login_node (cfg : Config) (ec : ExtensibleConfig cfg)
    {s11 : State} {sstP1 sstE8 sstI2 : ScopeLocalState}
    (hCfg11 : s11.cfg = cfg)
    (hP11 : MatPlacementWF cfg s11.mat)
    (hND11 : ExtNoDupScopes s11.mat)
    (hSB11 : ExtStreamBound (3 + cfg.v0NodeLog.kind + cfg.v0PrivLog.kind + cfg.v0ExpLog.kind + cfg.v0InbLog.kind) s11.mat)
    (hBnd11 : s11.mat.bnd cfg =
      { clock := 0, enrolledPrincipals := dedup (cfg.initPrincipals.map (·.1)),
        enrollPolicy := d0Enroll, pendingAuth := [], usedReqIds := [] })
    (hNd11 : ∀ v, s11.mat.nodeState v = (initMat cfg).nodeState v)
    (hAn11 : ∀ v, v ∈ s11.mat.activeNodes ↔ v = v0)
    (hSc11 : ∀ σ, s11.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP1 cfg.v0ExpScope sstE8 cfg.v0InbScope sstI2 σ)
    (hP1_arts : sstP1.scopeArtifacts = [])
    (hP1_breqs : sstP1.boundaryReqs = [])
    (hI2_arts : sstI2.scopeArtifacts = [])
    (hI2_breqs : sstI2.boundaryReqs = [])
    (hE8_breqs : sstE8.boundaryReqs = [])
    (hE8_artVer : mapLookup (artifactDigest (ext_artVer ec)) sstE8.scopeArtifacts = some (ext_artVer ec, 3)) :
    ∃ (trMid : List Label) (s16 : State)
      (pU : PrincipalId) (iss : IssuerId) (subU : SubjectId) (tokU : SessionId) (pkURec : PubKey)
      (pstU1 : PrinLocalState)
      (vU : NodeId) (sPrivU sExpU sInbU : ScopeId) (ℓUNode ℓUPriv ℓUExp ℓUInb : LogId),
      Steps s11 trMid s16 ∧
      s16.cfg = cfg ∧
      MatPlacementWF cfg s16.mat ∧
      ExtNoDupScopes s16.mat ∧
      vU ≠ v0 ∧
      isCustomStream ℓUPriv = true ∧
      noDupList [sPrivU, sExpU, sInbU] = true ∧
      (cfg.v0PrivScope ≠ sPrivU ∧ cfg.v0PrivScope ≠ sExpU ∧ cfg.v0PrivScope ≠ sInbU) ∧
      (cfg.v0ExpScope ≠ sPrivU ∧ cfg.v0ExpScope ≠ sExpU ∧ cfg.v0ExpScope ≠ sInbU) ∧
      (cfg.v0InbScope ≠ sPrivU ∧ cfg.v0InbScope ≠ sExpU ∧ cfg.v0InbScope ≠ sInbU) ∧
      pU ∉ cfg.initPrincipals.map (·.1) ∧
      pU ∈ s16.mat.activePrincipals cfg ∧
      s16.mat.prinState cfg pU = some pstU1 ∧
      (s16.mat.bnd cfg).clock = 0 ∧
      pstU1.authBinding = [.extClaim (.pinVerifierDigest (artifactDigest (ext_artVer ec))) iss subU] ∧
      mapLookup tokU pstU1.sessions = some cfg.sessTTL ∧
      pstU1.sessions ≠ [] ∧
      (∀ v, s16.mat.nodeState v =
        if v = vU then some
          { homeLog := ℓUNode, privScope := sPrivU, expScope := sExpU, inbScope := sInbU,
            recoveryAnchors := dedup [(pU, pkURec)], recoveryEpoch := 0 }
        else (initMat cfg).nodeState v) ∧
      (∀ v, v ∈ s16.mat.activeNodes ↔ v = vU ∨ v = v0) ∧
      (∀ σ, s16.mat.scopeState σ =
        if σ = sPrivU then some (mkInitialScopeState ℓUPriv vU .priv d0VisPriv none [pU] [])
        else if σ = sExpU then some (mkInitialScopeState ℓUExp vU .exp Visibility.ownerOnly none [pU] [(v0, d0DepEdgeMode)])
        else if σ = sInbU then some (mkInitialScopeState ℓUInb vU .inb d0VisInb none [pU] [])
        else ext_scMap3 cfg.v0PrivScope sstP1 cfg.v0ExpScope sstE8 cfg.v0InbScope sstI2 σ) := by
  let B : Nat := 3 + cfg.v0NodeLog.kind + cfg.v0PrivLog.kind + cfg.v0ExpLog.kind + cfg.v0InbLog.kind
  let maxSc : Nat := cfg.v0PrivScope.val + cfg.v0ExpScope.val + cfg.v0InbScope.val
  let pU : PrincipalId := ⟨1 + (cfg.initPrincipals.map (·.1.val)).foldl (· + ·) 0⟩
  let iss : IssuerId := ⟨1⟩
  let subU : SubjectId := ⟨1⟩
  let tokU : SessionId := ⟨55⟩
  let pkURec : PubKey := ⟨⟨901⟩⟩
  let vU : NodeId := ⟨1⟩
  let sPrivU : ScopeId := ⟨maxSc + 1⟩
  let sExpU  : ScopeId := ⟨maxSc + 2⟩
  let sInbU  : ScopeId := ⟨maxSc + 3⟩
  let ℓUNode : LogId := ⟨B + 1, 0⟩
  let ℓUPriv : LogId := ⟨B + 2, 0⟩
  let ℓUExp  : LogId := ⟨B + 3, 0⟩
  let ℓUInb  : LogId := ⟨B + 4, 0⟩
  have hValid := ec.valid
  obtain ⟨_hCN, _hCP, _hCE, _hCI, hUBoot, _hUPure, hATTL, _hSTTL, _, hNDS0⟩ :=
    ext_valid_customStreams hValid
  obtain ⟨hPNeE0, _hPNeI0, _hENeI0⟩ := noDupList3_distinct hNDS0
  have hB3 : 3 ≤ B := by dsimp only [B]; omega
  have hBN : cfg.v0NodeLog.kind ≤ B := by dsimp only [B]; omega
  have hBP : cfg.v0PrivLog.kind ≤ B := by dsimp only [B]; omega
  have hBE : cfg.v0ExpLog.kind ≤ B := by dsimp only [B]; omega
  have hBI : cfg.v0InbLog.kind ≤ B := by dsimp only [B]; omega
  let artVer := ext_artVer ec
  let dVer := artifactDigest artVer
  have hOtherArtEmpty : ∀ (d0 : Digest) (σ2 : ScopeId) (sst2 : ScopeLocalState),
      σ2 ≠ cfg.v0ExpScope →
      ext_scMap3 cfg.v0PrivScope sstP1 cfg.v0ExpScope sstE8 cfg.v0InbScope sstI2 σ2 = some sst2 →
      mapLookup d0 sst2.scopeArtifacts = none := by
    intro d0 σ2 sst2 hNeE hLook2
    unfold ext_scMap3 at hLook2
    by_cases h1 : σ2 = cfg.v0PrivScope
    · simp only [h1, ↓reduceIte] at hLook2; rw [← Option.some.inj hLook2, hP1_arts]; rfl
    · simp only [h1, ↓reduceIte, hNeE] at hLook2
      by_cases h3 : σ2 = cfg.v0InbScope
      · simp only [h3, ↓reduceIte] at hLook2; rw [← Option.some.inj hLook2, hI2_arts]; rfl
      · simp [h3] at hLook2
  -- Step 12: Post-genesis enrollment of fresh `pU` (`ExtClaim(PinVerifierDigest dVer)` only)
  have hPUNotInit : pU ∉ cfg.initPrincipals.map (·.1) := by
    intro hMem
    have hMemVal : pU.val ∈ cfg.initPrincipals.map (·.1.val) := by
      rw [List.mem_map] at hMem ⊢
      obtain ⟨x, hx, hEq⟩ := hMem
      exact ⟨x, hx, by rw [hEq]⟩
    have hLe := (ext_foldl_add_ge (cfg.initPrincipals.map (·.1.val)) 0).2 pU.val hMemVal
    dsimp only [pU] at hLe; omega
  have hPUNotAct11 : pU ∉ s11.mat.activePrincipals s11.cfg := by
    unfold MatState.activePrincipals; rw [hCfg11, hBnd11, mem_dedup]; exact hPUNotInit
  let skURec : PrivKey := ⟨⟨901⟩⟩
  let bindU : List CredRule := [.extClaim (.pinVerifierDigest dVer) iss subU]
  let lbl12 := Label.lblEnrollPrincipal pU bindU pkURec ⟨skURec, .msgEnroll pU bindU pkURec⟩ none
  let ev12a := CommittedEvent.evBndEnroll bndLog pU
  let ev12b := CommittedEvent.evInitPrincipal (prinLog pU) pU bindU pkURec
  obtain ⟨s12, hSt12, hCfg12, h12_split, hSB12⟩ :
      ∃ s12 : State,
        step s11 lbl12 = some s12 ∧
        s12.cfg = cfg ∧
        s12.mat = applyGlobal cfg (applyGlobal cfg s11.mat (eventStream ev12a, ev12a)) (eventStream ev12b, ev12b) ∧
        ExtStreamBound B s12.mat := by
    refine ⟨commitEvents s11 [ev12a, ev12b], ?_, hCfg11, ?_, ?_⟩
    · dsimp only [lbl12, ev12a, ev12b]; unfold step; dsimp only
      have hEnrPol : (s11.mat.bnd s11.cfg).enrollPolicy = .openSelfEnrollment := by rw [hCfg11, hBnd11]; rfl
      simp [hPUNotAct11, verifySig, pkURec, skURec, hEnrPol]
    · dsimp only [commitEvents, List.map, List.foldl]; rw [hCfg11]
    · apply ext_commitEvents_streamBound hSB11
      intro e he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
      rcases he with rfl | rfl
      · simp [ev12a, eventStream, bndLog]
      · simp [ev12b, eventStream, prinLog]; omega
  let bnd12 : BoundaryLocalState :=
    { clock := 0, enrolledPrincipals := setInsert pU (dedup (cfg.initPrincipals.map (·.1))),
      enrollPolicy := d0Enroll, pendingAuth := [], usedReqIds := [] }
  let pstU0 : PrinLocalState :=
    { authBinding := dedup bindU, prinRecKey := pkURec, prinNonce := 0, sessions := [], heldLinks := [] }
  obtain ⟨hP12a, hND12a, hBnd12a, _hPr12a, hNd12a, hAn12a, hSc12a⟩ :=
    ext_bnd_effect hValid hP11 hND11 (ev := ev12a)
      (by dsimp only [ev12a]; refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; cases h))
      (bnd' := bnd12) rfl
      (by
        have hLocB : (localAt cfg s11.mat bndLog).bnd = s11.mat.bnd cfg := rfl
        unfold applyLocal; simp only [ev12a, eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
        rw [hLocB, hBnd11])
  obtain ⟨hP12, hND12, hBnd12, hPr12, hNd12, hAn12, hSc12⟩ :=
    ext_prin_effect hValid hP12a hND12a (ev := ev12b)
      (by dsimp only [ev12b]; refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; cases h))
      (p := pU) (pst' := pstU0) rfl
      (by unfold applyLocal; simp [ev12b, eventStream, pstU0])
  have hP12_s : MatPlacementWF cfg s12.mat := by rw [h12_split]; exact hP12
  have hND12_s : ExtNoDupScopes s12.mat := by rw [h12_split]; exact hND12
  have hBnd12_s : s12.mat.bnd cfg = bnd12 := by rw [h12_split]; exact hBnd12.trans hBnd12a
  have hPrinU12 : s12.mat.prinState cfg pU = some pstU0 := by rw [h12_split, hPr12 pU]; exact ext_ite_self_eq pU _ _
  have hSc12_s : ∀ σ, s12.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP1 cfg.v0ExpScope sstE8 cfg.v0InbScope sstI2 σ :=
    fun σ => by rw [h12_split, hSc12, hSc12a]; exact hSc11 σ
  -- Step 13: `lblAuthInit` for `pU`
  let pkIdpU : PubKey := cfg.extClaimKey iss subU
  let skIdpU : PrivKey := ⟨pkIdpU.id⟩
  let skEph : PrivKey := ⟨⟨902⟩⟩
  let pkEph : PubKey := ⟨skEph.id⟩
  let reqLogin : ReqId := ⟨1⟩
  let sigExt : Sig := ⟨skIdpU, .msgExtClaim dVer iss subU pkEph⟩
  let sigInit : Sig := ⟨skEph, .msgAuthInit reqLogin pU dVer iss subU pkEph⟩
  let lbl13 := Label.lblAuthInit reqLogin pU dVer iss subU sigExt pkEph sigInit
  have hActU12 : pU ∈ s12.mat.activePrincipals cfg := by
    unfold MatState.activePrincipals; rw [hBnd12_s]; dsimp only [bnd12]
    exact (mem_setInsert pU pU _).mpr (Or.inl rfl)
  have hReqUnused12 : s12.mat.reqIdUsed cfg reqLogin = false := by
    unfold MatState.reqIdUsed
    have hBndUsed : decide (reqLogin ∈ (s12.mat.bnd cfg).usedReqIds) = false := by rw [hBnd12_s]; rfl
    have hBndPA : (mapLookup reqLogin (s12.mat.bnd cfg).pendingAuth).isSome = false := by rw [hBnd12_s]; rfl
    have hScBR : s12.mat.findScopeBoundaryReq reqLogin = none := by
      apply ext_findScopeBoundaryReq_none hP12_s hND12_s
      intro σ sst hSS
      rw [hSc12_s σ] at hSS; unfold ext_scMap3 at hSS
      by_cases h1 : σ = cfg.v0PrivScope
      · simp only [h1, ↓reduceIte] at hSS; injection hSS with hE; rw [← hE]; exact hP1_breqs
      · simp only [h1, ↓reduceIte] at hSS
        by_cases h2 : σ = cfg.v0ExpScope
        · simp only [h2, ↓reduceIte] at hSS; injection hSS with hE; rw [← hE]; exact hE8_breqs
        · simp only [h2, ↓reduceIte] at hSS
          by_cases h3 : σ = cfg.v0InbScope
          · simp only [h3, ↓reduceIte] at hSS; injection hSS with hE; rw [← hE]; exact hI2_breqs
          · simp [h3] at hSS
    simp [hBndUsed, hBndPA, hScBR]
  have hResClaims12 : (dVer, iss, subU) ∈ resolvedExtClaims cfg s12.mat pU := by
    unfold resolvedExtClaims; rw [hPrinU12]; simp [pstU0, bindU, dedup, setInsert]
  let chAuth : PendingAuthChallenge :=
    { reqId := reqLogin, targetPrin := pU, uIO := ec.uClaim, dVer := dVer, iss := iss, sub := subU,
      extProof := sigExt, pkEph := pkEph, expiresAt := cfg.authTTL, status := .waitingObs }
  let ev13 := CommittedEvent.evAuthReq bndLog chAuth
  obtain ⟨s13, hSt13, hCfg13, h13_eq, hSB13⟩ :
      ∃ s13 : State,
        step s12 lbl13 = some s13 ∧
        s13.cfg = cfg ∧
        s13.mat = applyGlobal cfg s12.mat (eventStream ev13, ev13) ∧
        ExtStreamBound B s13.mat := by
    refine ⟨commitEvents s12 [ev13], ?_, hCfg12, ?_, ?_⟩
    · dsimp only [lbl13, ev13]; unfold step; dsimp only
      rw [hCfg12]
      have hClk0 : s12.mat.clock cfg = 0 := by unfold MatState.clock; rw [hBnd12_s]
      have hSubVer : subsetOf artVer.reqPrims cfg.uDep = true := by
        dsimp only [artVer, ext_artVer]; simp [subsetOf, ec.hClaim, hUBoot]
      have hFindVer : artVer.reqPrims.find? (fun u => decide (u ∈ cfg.uDep)) = some ec.uClaim := by
        dsimp only [artVer, ext_artVer]; simp [List.find?, ec.hClaim]
      simp only [hActU12, Bool.not_true, hReqUnused12, Bool.false_or, Bool.false_eq_true, ↓reduceIte,
        verifySig, pkEph, sigInit, skEph, beq_self_eq_true, Bool.and_self, hResClaims12, decide_true]
      have hScE12 : s12.mat.scopeState cfg.v0ExpScope = some sstE8 := by
        rw [hSc12_s]; simp [ext_scMap3, hPNeE0.symm]
      obtain ⟨ℓ0, st0, hL0, hSc0_E⟩ := (ext_scopeState_some_iff hP12_s cfg.v0ExpScope sstE8).mp hScE12
      have hMemAll0 : (cfg.v0ExpScope, sstE8) ∈ s12.mat.allScopes := by
        unfold MatState.allScopes; rw [List.mem_flatMap]
        exact ⟨(ℓ0, st0), (SortedStreams_mem_iff_lookup hP12_s.sorted).mpr hL0, mapLookup_some_mem hSc0_E⟩
      split
      · rename_i hFSNone
        have hCon := ext_findSome_eq_none_forall hFSNone (cfg.v0ExpScope, sstE8) hMemAll0
        dsimp only at hCon
        rw [hE8_artVer] at hCon
        dsimp only [artVer, ext_artVer] at hCon; simp at hCon
      · rename_i verArt hFSSome
        obtain ⟨⟨σ', sst'⟩, hMemAll, hF⟩ := ext_findSome_eq_some_mem hFSSome
        dsimp only at hF
        have hSS := ext_mem_allScopes_scopeState hP12_s hND12_s hMemAll
        have hVerEq : verArt = artVer := by
          by_cases hEqS : σ' = cfg.v0ExpScope
          · rw [hEqS, hScE12] at hSS; injection hSS with hSstEq
            rw [← hSstEq, hE8_artVer] at hF
            dsimp only [artVer, ext_artVer] at hF; simp at hF; exact hF.symm
          · rw [hOtherArtEmpty dVer σ' sst' hEqS ((hSc12_s σ').symm.trans hSS)] at hF; cases hF
        rw [hVerEq]
        simp [hSubVer, hFindVer, hClk0, chAuth, pkEph, skEph]
    · dsimp only [commitEvents, List.map, List.foldl]; rw [hCfg12]
    · apply ext_commitEvents_streamBound hSB12
      intro e he; simp at he; rw [he]; simp [ev13, eventStream, bndLog]
  let bnd13 : BoundaryLocalState := { bnd12 with pendingAuth := [(reqLogin, chAuth)], usedReqIds := [reqLogin] }
  obtain ⟨hP13, hND13, hBnd13, hPr13, hNd13, hAn13, hSc13⟩ :=
    ext_bnd_effect hValid hP12_s hND12_s (ev := ev13)
      (by dsimp only [ev13]; refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; cases h))
      (bnd' := bnd13) rfl
      (by
        have hLocB : (localAt cfg s12.mat bndLog).bnd = s12.mat.bnd cfg := rfl
        unfold applyLocal; simp only [ev13, eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
        rw [hLocB, hBnd12_s]; rfl)
  -- Step 14: `lblBoundary (.boundaryObs ... .authVerified ...)`
  let outAuth := BoundaryOutcome.authVerified dVer iss subU pkEph
  let bseal14 : BoundarySeal := ⟨⟨cfg.kBnd⟩, .msgBoundaryObs reqLogin ec.uClaim outAuth⟩
  let lbl14 := Label.lblBoundary (.boundaryObs bseal14 reqLogin ec.uClaim outAuth)
  let ev14 := CommittedEvent.evAuthObsVerified bndLog reqLogin
  obtain ⟨s14, hSt14, hCfg14, h14_eq, hSB14⟩ :
      ∃ s14 : State,
        step s13 lbl14 = some s14 ∧
        s14.cfg = cfg ∧
        s14.mat = applyGlobal cfg s13.mat (eventStream ev14, ev14) ∧
        ExtStreamBound B s14.mat := by
    refine ⟨commitEvents s13 [ev14], ?_, hCfg13, ?_, ?_⟩
    · dsimp only [lbl14, ev14]; unfold step; dsimp only
      rw [hCfg13, h13_eq, hBnd13]
      simp [ec.hClaim, verifyBoundarySeal, bseal14, bnd13, mapLookup, chAuth, outAuth, verifySig, sigExt, skIdpU, pkIdpU]
    · dsimp only [commitEvents, List.map, List.foldl]; rw [hCfg13]
    · apply ext_commitEvents_streamBound hSB13
      intro e he; simp at he; rw [he]; simp [ev14, eventStream, bndLog]
  let chAuthVer : PendingAuthChallenge := { chAuth with status := .verified }
  let bnd14 : BoundaryLocalState := { bnd13 with pendingAuth := mapSet reqLogin chAuthVer [(reqLogin, chAuth)] }
  have hP13_s : MatPlacementWF cfg s13.mat := by rw [h13_eq]; exact hP13
  have hND13_s : ExtNoDupScopes s13.mat := by rw [h13_eq]; exact hND13
  obtain ⟨hP14, hND14, hBnd14, hPr14, hNd14, hAn14, hSc14⟩ :=
    ext_bnd_effect hValid hP13_s hND13_s (ev := ev14)
      (by dsimp only [ev14]; refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; cases h))
      (bnd' := bnd14) rfl
      (by
        have hLocB : (localAt cfg s13.mat bndLog).bnd = s13.mat.bnd cfg := rfl
        unfold applyLocal; simp only [ev14, eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
        rw [hLocB, h13_eq, hBnd13]; simp [bnd13, mapLookup, bnd14, chAuthVer])
  -- Step 15: `lblAuthComplete` mints session `tokU := ⟨55⟩`
  let lbl15 := Label.lblAuthComplete pU reqLogin tokU ⟨skEph, .msgAuthDone pU reqLogin tokU⟩
  have hPrinU14 : s14.mat.prinState cfg pU = some pstU0 := by
    rw [h14_eq, hPr14, h13_eq, hPr13]; exact hPrinU12
  have hResClaims14 : (dVer, iss, subU) ∈ resolvedExtClaims cfg s14.mat pU := by
    unfold resolvedExtClaims; rw [hPrinU14]; simp [pstU0, bindU, dedup, setInsert]
  let ev15a := CommittedEvent.evAuthConsumed bndLog reqLogin
  let ev15b := CommittedEvent.evSessionMinted (prinLog pU) pU tokU cfg.sessTTL
  obtain ⟨s15, hSt15, hCfg15, h15_split, hSB15⟩ :
      ∃ s15 : State,
        step s14 lbl15 = some s15 ∧
        s15.cfg = cfg ∧
        s15.mat = applyGlobal cfg (applyGlobal cfg s14.mat (eventStream ev15a, ev15a)) (eventStream ev15b, ev15b) ∧
        ExtStreamBound B s15.mat := by
    refine ⟨commitEvents s14 [ev15a, ev15b], ?_, hCfg14, ?_, ?_⟩
    · dsimp only [lbl15, ev15a, ev15b]; unfold step; dsimp only
      rw [hCfg14]
      have hClk14 : s14.mat.clock cfg = 0 := by unfold MatState.clock; rw [h14_eq, hBnd14]
      have hBnd14_s : s14.mat.bnd cfg = bnd14 := by rw [h14_eq]; exact hBnd14
      rw [hBnd14_s, hPrinU14, hClk14]
      simp [bnd14, mapLookup, chAuthVer, chAuth, pstU0, verifySig, pkEph, skEph, hResClaims14]
      omega
    · dsimp only [commitEvents, List.map, List.foldl]; rw [hCfg14]
    · apply ext_commitEvents_streamBound hSB14
      intro e he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
      rcases he with rfl | rfl
      · simp [ev15a, eventStream, bndLog]
      · simp [ev15b, eventStream, prinLog]; omega
  let chAuthCons : PendingAuthChallenge := { chAuthVer with status := .consumed }
  let bnd15 : BoundaryLocalState := { bnd14 with pendingAuth := mapSet reqLogin chAuthCons bnd14.pendingAuth }
  let pstU1 : PrinLocalState := { pstU0 with sessions := [(tokU, cfg.sessTTL)] }
  have hP14_s : MatPlacementWF cfg s14.mat := by rw [h14_eq]; exact hP14
  have hND14_s : ExtNoDupScopes s14.mat := by rw [h14_eq]; exact hND14
  obtain ⟨hP15a, hND15a, hBnd15a, hPr15a, hNd15a, hAn15a, hSc15a⟩ :=
    ext_bnd_effect hValid hP14_s hND14_s (ev := ev15a)
      (by dsimp only [ev15a]; refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; cases h))
      (bnd' := bnd15) rfl
      (by
        have hLocB : (localAt cfg s14.mat bndLog).bnd = s14.mat.bnd cfg := rfl
        unfold applyLocal; simp only [ev15a, eventStream, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
        rw [hLocB, h14_eq, hBnd14]; simp [bnd14, bnd15, chAuthCons])
  obtain ⟨hP15, hND15, hBnd15, hPr15, hNd15, hAn15, hSc15⟩ :=
    ext_prin_effect hValid hP15a hND15a (ev := ev15b)
      (by dsimp only [ev15b]; refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; cases h))
      (p := pU) (pst' := pstU1) rfl
      (by
        have hPrA : (applyGlobal cfg s14.mat (eventStream ev15a, ev15a)).prinState cfg pU = some pstU0 :=
          (hPr15a pU).trans hPrinU14
        unfold MatState.prinState at hPrA
        dsimp only [ev15a, ev15b, eventStream] at hPrA ⊢
        unfold applyLocal; simp [eventStream, hPrA, pstU1, pstU0, mapSet, mapErase])
  have hP15_s : MatPlacementWF s15.cfg s15.mat := by rw [hCfg15, h15_split]; exact hP15
  have hND15_s : ExtNoDupScopes s15.mat := by rw [h15_split]; exact hND15
  have hBnd15_s : s15.mat.bnd cfg = bnd15 := by rw [h15_split]; exact hBnd15.trans hBnd15a
  have hActU15 : pU ∈ s15.mat.activePrincipals s15.cfg := by
    unfold MatState.activePrincipals; rw [hCfg15, hBnd15_s]; dsimp only [bnd15, bnd12]
    exact (mem_setInsert pU pU _).mpr (Or.inl rfl)
  have hPrinU15 : s15.mat.prinState s15.cfg pU = some pstU1 := by
    rw [hCfg15, h15_split, hPr15 pU]; exact ext_ite_self_eq pU _ _
  have hSc15_s : ∀ σ, s15.mat.scopeState σ = ext_scMap3 cfg.v0PrivScope sstP1 cfg.v0ExpScope sstE8 cfg.v0InbScope sstI2 σ :=
    fun σ => by rw [h15_split, hSc15, hSc15a, h14_eq, hSc14, h13_eq, hSc13]; exact hSc12_s σ
  have hAn15_s : ∀ v, v ∈ s15.mat.activeNodes ↔ v = v0 := fun v => by
    rw [h15_split, hAn15, hAn15a, h14_eq, hAn14, h13_eq, hAn13, h12_split, hAn12, hAn12a]; exact hAn11 v
  have hNd15_s : ∀ v, s15.mat.nodeState v = (initMat cfg).nodeState v := fun v => by
    rw [h15_split, hNd15, hNd15a, h14_eq, hNd14, h13_eq, hNd13, h12_split, hNd12, hNd12a]; exact hNd11 v
  -- Step 16: `pU` creates fresh node `vU := ⟨1⟩`
  have hVUNeV0 : vU ≠ v0 := by decide
  have hVUNotAct15 : vU ∉ s15.mat.activeNodes := by rw [hAn15_s]; exact hVUNeV0
  have h12Ne : sPrivU ≠ sExpU := by intro h; have hv := congrArg ScopeId.val h; dsimp only [sPrivU, sExpU] at hv; omega
  have h13Ne : sPrivU ≠ sInbU := by intro h; have hv := congrArg ScopeId.val h; dsimp only [sPrivU, sInbU] at hv; omega
  have h23Ne : sExpU ≠ sInbU := by intro h; have hv := congrArg ScopeId.val h; dsimp only [sExpU, sInbU] at hv; omega
  have hDistU : noDupList [sPrivU, sExpU, sInbU] = true := by
    dsimp only [noDupList]
    simp [h12Ne, h13Ne, h23Ne]
  have hFreshNe : ∀ k : Nat, k ≥ 1 →
      cfg.v0PrivScope ≠ ⟨maxSc + k⟩ ∧ cfg.v0ExpScope ≠ ⟨maxSc + k⟩ ∧ cfg.v0InbScope ≠ ⟨maxSc + k⟩ := by
    intro k hk
    refine ⟨?_, ?_, ?_⟩
    · intro h; have hv := congrArg ScopeId.val h; dsimp only [maxSc] at hv; omega
    · intro h; have hv := congrArg ScopeId.val h; dsimp only [maxSc] at hv; omega
    · intro h; have hv := congrArg ScopeId.val h; dsimp only [maxSc] at hv; omega
  have hFreshScNone : ∀ k : Nat, k ≥ 1 → s15.mat.scopeState ⟨maxSc + k⟩ = none := by
    intro k hk
    obtain ⟨h1, h2, h3⟩ := hFreshNe k hk
    rw [hSc15_s]; unfold ext_scMap3
    simp [h1.symm, h2.symm, h3.symm]
  obtain ⟨s16, hSt16, hCfg16, hP16, hND16, hBnd16, hPr16, hNd16, hAn16, hSc16⟩ :=
    ext_createNode_step (s := s15) hP15_s hND15_s hSB15 hB3
      (by rw [hCfg15]; exact hBN) (by rw [hCfg15]; exact hBP)
      (by rw [hCfg15]; exact hBE) (by rw [hCfg15]; exact hBI)
      (pU := pU) (tok := tokU) (expAt := cfg.sessTTL) (pstU := pstU1) (pkURec := pkURec) (skURec := skURec)
      rfl hActU15 hPrinU15 (by simp [pstU1, mapLookup])
      (by unfold MatState.clock; rw [hCfg15, hBnd15_s]; dsimp only [bnd15, bnd14, bnd13, bnd12]; omega)
      (vU := vU) (sPrivU := sPrivU) (sExpU := sExpU) (sInbU := sInbU)
      hVUNotAct15 hDistU
      (hFreshScNone 1 (by omega)) (hFreshScNone 2 (by omega)) (hFreshScNone 3 (by omega))
  have hCfg16_0 : s16.cfg = cfg := hCfg16.trans hCfg15
  have hCustLP : isCustomStream ℓUPriv = true := by
    unfold isCustomStream; dsimp only [ℓUPriv]; simp; omega
  obtain ⟨hP0_1, hE0_1, hI0_1⟩ := hFreshNe 1 (by omega)
  obtain ⟨hP0_2, hE0_2, hI0_2⟩ := hFreshNe 2 (by omega)
  obtain ⟨hP0_3, hE0_3, hI0_3⟩ := hFreshNe 3 (by omega)
  refine ⟨[lbl12, lbl13, lbl14, lbl15, _], s16,
    pU, iss, subU, tokU, pkURec, pstU1, vU, sPrivU, sExpU, sInbU, ℓUNode, ℓUPriv, ℓUExp, ℓUInb,
    Steps.cons hSt12 (Steps.cons hSt13 (Steps.cons hSt14 (Steps.cons hSt15 (Steps.cons hSt16 (Steps.nil s16))))),
    hCfg16_0,
    by rw [← hCfg16_0]; exact hP16,
    hND16,
    hVUNeV0,
    hCustLP,
    hDistU,
    ⟨hP0_1, hP0_2, hP0_3⟩,
    ⟨hE0_1, hE0_2, hE0_3⟩,
    ⟨hI0_1, hI0_2, hI0_3⟩,
    hPUNotInit,
    by unfold MatState.activePrincipals; rw [← hCfg16_0, hBnd16]; exact hActU15,
    by rw [← hCfg16_0, hPr16]; exact hPrinU15,
    by rw [← hCfg16_0, hBnd16, hCfg15, hBnd15_s],
    by dsimp only [pstU1, pstU0, bindU, dedup]; rfl,
    by simp [pstU1, mapLookup],
    by simp [pstU1],
    fun v => (hNd16 v).trans (by
      dsimp only [ℓUNode]
      by_cases hv : v = vU
      · simp only [hv, ↓reduceIte]
      · simp only [hv, ↓reduceIte, hNd15_s]),
    fun v => (hAn16 v).trans (by rw [hAn15_s]),
    fun σ => (hSc16 σ).trans (by
      dsimp only [ℓUPriv, ℓUExp, ℓUInb]
      by_cases h1 : σ = sPrivU
      · simp only [h1, ↓reduceIte]
      · simp only [h1, ↓reduceIte]
        by_cases h2 : σ = sExpU
        · simp only [h2, ↓reduceIte]
        · simp only [h2, ↓reduceIte]
          by_cases h3 : σ = sInbU
          · simp only [h3, ↓reduceIte]
          · simp only [h3, ↓reduceIte, hSc15_s])⟩

/- @tracks M26 -> [C2, P1, P2, P3, P4, P5, P6, P7, P10, P13, P16, P23, P29] -/
theorem Reach_InSystemExtension :
    ∀ (cfg : Config) (ec : ExtensibleConfig cfg),
      ∃ (trace : List Label) (sExt : State)
        (pU : PrincipalId) (vU : NodeId) (sPrivU : ScopeId)
        (dVer dSch dOp : Digest) (iss : IssuerId) (subU : SubjectId),
        Steps (initState cfg) trace sExt ∧
        Reachable cfg sExt ∧
        sExt.cfg.uDep = cfg.uDep ∧
        (∃ sstP0 sstE0 sstI0,
          sExt.mat.scopeState cfg.v0PrivScope = some sstP0 ∧ ec.pM2 ∈ sstP0.admins ∧
          sExt.mat.scopeState cfg.v0ExpScope = some sstE0 ∧ ec.pM2 ∈ sstE0.admins ∧
          sstE0.visPubEpoch = some 0 ∧
          sExt.mat.scopeState cfg.v0InbScope = some sstI0 ∧ ec.pM2 ∈ sstI0.admins ∧
          dVer ≠ dSch ∧ dVer ≠ dOp ∧ dSch ≠ dOp ∧
          (mapLookup dVer sstE0.scopeArtifacts).isSome = true ∧
          (mapLookup dSch sstE0.scopeArtifacts).isSome = true ∧
          (mapLookup dOp sstE0.scopeArtifacts).isSome = true ∧
          (mapLookup ⟨1⟩ sstE0.chanCursor).isSome = true ∧
          sstI0.quota = { maxOpenPerSender := .finite 24, maxPayloadUnits := .finite 1024 }) ∧
        pU ∉ cfg.initPrincipals.map (·.1) ∧
        pU ∈ sExt.mat.activePrincipals sExt.cfg ∧
        (∃ pstU,
          sExt.mat.prinState sExt.cfg pU = some pstU ∧
          pstU.authBinding = [.extClaim (.pinVerifierDigest dVer) iss subU] ∧
          pstU.sessions ≠ []) ∧
        vU ≠ v0 ∧
        vU ∈ sExt.mat.activeNodes ∧
        (resolve sExt.cfg sExt.mat (.root pU) none sPrivU ⟨2⟩).1 = some dSch ∧
        (resolve sExt.cfg sExt.mat (.root pU) none sPrivU ⟨3⟩).1 = some dOp ∧
        (∃ entries ew,
          evalRead sExt (.root pU) none sPrivU = some entries ∧
          mapLookup ⟨51⟩ entries = some (.valNat 42, ew)) := by
  intro cfg ec
  have hValid := ec.valid
  obtain ⟨_hCN, _hCP, _hCE, _hCI, _hUBoot, hUPure, _hATTL, hSTTL, _, hNDS0⟩ :=
    ext_valid_customStreams hValid
  obtain ⟨hPNeE0, hPNeI0, hENeI0⟩ := noDupList3_distinct hNDS0
  obtain ⟨hNode0, _, _, _, _, _⟩ := ext_initMat_node_and_scopes hValid
  let artVer := ext_artVer ec
  let artSch := ext_artSch ec
  let artOp := ext_artOp ec
  let dVer := artifactDigest artVer
  let dSch := artifactDigest artSch
  let dOp := artifactDigest artOp
  obtain ⟨trBoot, s11, sstP1, sstE8, sstI2, snap8,
    hStepsBoot, hCfg11, hP11, hND11, hSB11, hBnd11, hNd11, hAn11, hSc11,
    hVerNeSch, hVerNeOp, hSchNeOp,
    hM2AdmP1, hP1_arts, hP1_frames, hP1_breqs,
    hM2AdmI2, hI2_arts, hI2_frames, hI2_breqs, hI2_quota,
    hM2AdmE8, _hE8_role, hE8_ep, hE8_vis, hE8_pubEp, hE8_rdrEp, hE8_grants, hE8_frames, hE8_breqs,
    hE8_artVer, hE8_artSch, hE8_artOp, hE8_ovSch, hE8_ovOp, hE8_ch0, hE8_ch1,
    hLookSnap8, hSnapVis8, hSnapOv8⟩ := ext_phase_boot cfg ec
  have hOtherArtEmpty : ∀ (d0 : Digest) (σ2 : ScopeId) (sst2 : ScopeLocalState),
      σ2 ≠ cfg.v0ExpScope →
      ext_scMap3 cfg.v0PrivScope sstP1 cfg.v0ExpScope sstE8 cfg.v0InbScope sstI2 σ2 = some sst2 →
      mapLookup d0 sst2.scopeArtifacts = none := by
    intro d0 σ2 sst2 hNeE hLook2
    unfold ext_scMap3 at hLook2
    by_cases h1 : σ2 = cfg.v0PrivScope
    · simp only [h1, ↓reduceIte] at hLook2; rw [← Option.some.inj hLook2, hP1_arts]; rfl
    · simp only [h1, ↓reduceIte, hNeE] at hLook2
      by_cases h3 : σ2 = cfg.v0InbScope
      · simp only [h3, ↓reduceIte] at hLook2; rw [← Option.some.inj hLook2, hI2_arts]; rfl
      · simp [h3] at hLook2
  obtain ⟨trMid, s16,
    pU, iss, subU, tokU, pkURec, pstU1, vU, sPrivU, sExpU, sInbU, ℓUNode, ℓUPriv, ℓUExp, ℓUInb,
    hStepsMid, hCfg16_0, hP16_c, hND16, hVUNeV0, hCustLP, hDistU,
    ⟨hP0NePU, hP0NeEU, hP0NeIU⟩,
    ⟨hE0NePU, hE0NeEU, hE0NeIU⟩,
    ⟨hI0NePU, hI0NeEU, hI0NeIU⟩,
    hPUNotInit, hActU16, hPrinU16, hBndClk16,
    hPstBind, hPstSess, hPstNonEmpty,
    hNd16, hAn16, hSc16⟩ :=
    ext_phase_login_node cfg ec hCfg11 hP11 hND11 hSB11 hBnd11 hNd11 hAn11 hSc11
      hP1_arts hP1_breqs hI2_arts hI2_breqs hE8_breqs hE8_artVer
  let nstU : NodeLocalState :=
    { homeLog := ℓUNode, privScope := sPrivU, expScope := sExpU, inbScope := sInbU,
      recoveryAnchors := dedup [(pU, pkURec)], recoveryEpoch := 0 }
  let sstPU_0 := mkInitialScopeState ℓUPriv vU .priv d0VisPriv none [pU] []
  let sstEU_0 := mkInitialScopeState ℓUExp vU .exp Visibility.ownerOnly none [pU] [(v0, d0DepEdgeMode)]
  let sstIU_0 := mkInitialScopeState ℓUInb vU .inb d0VisInb none [pU] []
  obtain ⟨hUPNeUE, hUPNeUI, hUENeUI⟩ := noDupList3_distinct hDistU
  -- Step 17: `pU` begins invocation of `dOp` on `sPrivU`
  let inv1 : InvId := ⟨1⟩
  let lbl17 := Label.lblPrincipal pU (.activeSess tokU)
    (.opBeginInvoke inv1 sPrivU dOp (CapMask.d0Local sPrivU) 2 [] [])
  have hClk16 : s16.mat.clock cfg = 0 := hBndClk16
  have hSc16_PU : s16.mat.scopeState sPrivU = some sstPU_0 := by
    rw [hSc16 sPrivU]; simp only [↓reduceIte]; rfl
  have hSc16_IU : s16.mat.scopeState sInbU = some sstIU_0 := by
    rw [hSc16 sInbU]; simp only [hUPNeUI.symm, hUENeUI.symm, ↓reduceIte]; rfl
  have hSc16_E0 : s16.mat.scopeState cfg.v0ExpScope = some sstE8 := by
    rw [hSc16 cfg.v0ExpScope]
    simp only [hE0NePU, hE0NeEU, hE0NeIU, ↓reduceIte, ext_scMap3, hPNeE0.symm]
  have hNd16_VU : s16.mat.nodeState vU = some nstU := by
    rw [hNd16 vU]; simp only [↓reduceIte]; rfl
  have hNoFrame16 : s16.mat.findOpenFrame inv1 = none := by
    apply ext_findOpenFrame_none hP16_c hND16
    intro σ sst hSS
    rw [hSc16 σ] at hSS
    by_cases h1 : σ = sPrivU
    · simp only [h1, ↓reduceIte] at hSS; rw [← Option.some.inj hSS]; rfl
    · simp only [h1, ↓reduceIte] at hSS
      by_cases h2 : σ = sExpU
      · simp only [h2, ↓reduceIte] at hSS; rw [← Option.some.inj hSS]; rfl
      · simp only [h2, ↓reduceIte] at hSS
        by_cases h3 : σ = sInbU
        · simp only [h3, ↓reduceIte] at hSS; rw [← Option.some.inj hSS]; rfl
        · simp only [h3, ↓reduceIte] at hSS
          unfold ext_scMap3 at hSS
          split at hSS
          · rw [← Option.some.inj hSS, hP1_frames]; rfl
          · split at hSS
            · rw [← Option.some.inj hSS, hE8_frames]; rfl
            · split at hSS
              · rw [← Option.some.inj hSS, hI2_frames]; rfl
              · cases hSS
  have hReadE0_16 : checkScopeRead cfg s16.mat (.root pU) none cfg.v0ExpScope = some 0 := by
    unfold checkScopeRead checkRootScopeReadWatermark
    rw [hSc16_E0]
    by_cases hAdmU : pU ∈ sstE8.admins
    · simp [hAdmU]
    · have hVis : visAllows sstE8.vis sstE8.admins [] pU = true := by rw [hE8_vis]; rfl
      have hExR : sstE8.vis.extraReaders = .allPrin := by rw [hE8_vis]; rfl
      have hRdr : mapLookup pU sstE8.visReaderEpoch = none := by rw [hE8_rdrEp]; rfl
      have hGr : mapLookup pU sstE8.aclGrants = none := by rw [hE8_grants]; rfl
      simp [hAdmU, hGr, hVis, hExR, hE8_pubEp, hRdr]
  have hOtherArtEmpty16 : ∀ (d0 : Digest) (σ : ScopeId) (sst : ScopeLocalState),
      σ ≠ cfg.v0ExpScope → s16.mat.scopeState σ = some sst → mapLookup d0 sst.scopeArtifacts = none := by
    intro d0 σ sst hNeE hSS
    rw [hSc16 σ] at hSS
    by_cases h1 : σ = sPrivU
    · simp only [h1, ↓reduceIte] at hSS; rw [← Option.some.inj hSS]; rfl
    · simp only [h1, ↓reduceIte] at hSS
      by_cases h2 : σ = sExpU
      · simp only [h2, ↓reduceIte] at hSS; rw [← Option.some.inj hSS]; rfl
      · simp only [h2, ↓reduceIte] at hSS
        by_cases h3 : σ = sInbU
        · simp only [h3, ↓reduceIte] at hSS; rw [← Option.some.inj hSS]; rfl
        · simp only [h3, ↓reduceIte] at hSS
          exact hOtherArtEmpty d0 σ sst hNeE hSS
  have hLookOp16 : lookupReadableArtifact cfg s16.mat (.root pU) none dOp = some artOp :=
    ext_lookupReadableArtifact_some hP16_c hSc16_E0 hReadE0_16 (ew := 7) hE8_artOp (Nat.zero_le 7)
      (hOtherArtEmpty16 dOp)
  let ctx0 : InvCtx :=
    { invId := inv1, hostScope := sPrivU, caller := .root pU, rootPrin := pU, chain? := none,
      digest := dOp, cap := CapMask.d0Local sPrivU, frameFuel := 2, hopBudget := 8,
      readBuf := [], taintedBy := [] }
  have hPUAdmPriv : pU ∈ sstPU_0.admins := by
    dsimp only [sstPU_0, mkInitialScopeState]; simp [mem_dedup]
  let ev17 := CommittedEvent.evOpenFrame ℓUPriv sPrivU ctx0
  obtain ⟨s17, hSt17, hCfg17, h17_eq⟩ :
      ∃ s17 : State,
        step s16 lbl17 = some s17 ∧
        s17.cfg = cfg ∧
        s17.mat = applyGlobal cfg s16.mat (eventStream ev17, ev17) := by
    refine ⟨commitEvents s16 [ev17], ?_, hCfg16_0, ?_⟩
    · dsimp only [lbl17, ev17]; unfold step; dsimp only
      rw [hCfg16_0]
      have hAuth17 : verifyDirectPrinAuth cfg s16.mat pU (.activeSess tokU)
          (.opBeginInvoke inv1 sPrivU dOp (CapMask.d0Local sPrivU) 2 [] []) = some [] := by
        unfold verifyDirectPrinAuth
        simp [hActU16, hPrinU16, hPstSess, hClk16]
        omega
      rw [hAuth17]; dsimp only
      unfold execCoreOp; dsimp only [checkReactiveTaintFor]
      rw [hCfg16_0]
      have hRootR := (ext_admin_rootAuth (cfg := cfg) hSc16_PU hPUAdmPriv).1
      have hSubOp : subsetOf artOp.reqPrims cfg.uDep = true := by
        dsimp only [artOp, ext_artOp]; simp [subsetOf, hUPure]
      rw [hNoFrame16, hSc16_PU, hLookOp16]; dsimp only
      have hOw : sstPU_0.owner = vU := rfl
      rw [hOw, hNd16_VU]; dsimp only
      have hInbEq : nstU.inbScope = sInbU := rfl
      rw [hInbEq, hSc16_IU]; dsimp only
      simp [hRootR, hSubOp, sstPU_0, sstIU_0, mkInitialScopeState, ctx0, dedup]
    · dsimp only [commitEvents, List.map, List.foldl]; rw [hCfg16_0]
  let sstPU_1 : ScopeLocalState := { sstPU_0 with invFrames := [(inv1, ctx0)] }
  obtain ⟨hP17, hND17, hBnd17, hPr17, hNd17, hAn17, hSc17⟩ :=
    ext_customScope_effect hP16_c hND16 (ev := ev17)
      (by dsimp only [ev17]; refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; cases h))
      (sst' := sstPU_1) hSc16_PU rfl hCustLP
      (by
        obtain ⟨ℓ1, st1, hL1, hS1⟩ := (ext_scopeState_some_iff hP16_c sPrivU sstPU_0).mp hSc16_PU
        have hHEq := hP16_c.scopeHome ℓ1 st1 sPrivU sstPU_0 hL1 hS1
        rw [← hHEq] at hL1
        have hLoc : localAt cfg s16.mat sstPU_0.homeLog = st1 := by simp [localAt, hL1]
        have hH0 : sstPU_0.homeLog = ℓUPriv := rfl
        rw [hH0] at hLoc ⊢
        rw [hLoc]; unfold applyLocal; simp [ev17, eventStream, hS1, ctx0, sstPU_1, sstPU_0, mkInitialScopeState, mapSet, mapErase])
  have hP17_s : MatPlacementWF cfg s17.mat := by rw [h17_eq]; exact hP17
  have hND17_s : ExtNoDupScopes s17.mat := by rw [h17_eq]; exact hND17
  have hSc17_PU : s17.mat.scopeState sPrivU = some sstPU_1 := by rw [h17_eq, hSc17 sPrivU]; simp
  -- Step 18: `lblArtifactOp inv1 (.mopWrite sPrivU ⟨51⟩ (.const (.valNat 42)))`
  let lbl18 := Label.lblArtifactOp inv1 (.mopWrite sPrivU ⟨51⟩ (.const (.valNat 42)))
  have hFindF17 : s17.mat.findOpenFrame inv1 = some (ℓUPriv, sPrivU, ctx0) := by
    have hH1 : sstPU_1.homeLog = ℓUPriv := rfl
    rw [← hH1]
    apply ext_findOpenFrame_some hP17_s hND17_s hSc17_PU (by simp [sstPU_1, mapLookup])
    intro σ sst hNe hSS
    rw [h17_eq, hSc17 σ] at hSS; simp only [hNe, ↓reduceIte] at hSS
    rw [hSc16 σ] at hSS
    split at hSS
    · rename_i hEq; exact absurd hEq hNe
    · split at hSS
      · rw [← Option.some.inj hSS]; rfl
      · split at hSS
        · rw [← Option.some.inj hSS]; rfl
        · unfold ext_scMap3 at hSS
          split at hSS
          · rw [← Option.some.inj hSS, hP1_frames]; rfl
          · split at hSS
            · rw [← Option.some.inj hSS, hE8_frames]; rfl
            · split at hSS
              · rw [← Option.some.inj hSS, hI2_frames]; rfl
              · cases hSS
  let ev18a := CommittedEvent.evFrameStep ℓUPriv sPrivU inv1 [] []
  let ev18b := CommittedEvent.evDataWrite ℓUPriv sPrivU ⟨51⟩ (.valNat 42)
  obtain ⟨s18, hSt18, hCfg18, h18_split⟩ :
      ∃ s18 : State,
        step s17 lbl18 = some s18 ∧
        s18.cfg = cfg ∧
        s18.mat = applyGlobal cfg (applyGlobal cfg s17.mat (eventStream ev18a, ev18a)) (eventStream ev18b, ev18b) := by
    refine ⟨commitEvents s17 [ev18a, ev18b], ?_, hCfg17, ?_⟩
    · dsimp only [lbl18, ev18a, ev18b]; unfold step; dsimp only
      rw [hFindF17]; dsimp only
      obtain ⟨ℓ1, st1, hL1, hS1⟩ := (ext_scopeState_some_iff hP17_s sPrivU sstPU_1).mp hSc17_PU
      have hHEq := hP17_s.scopeHome ℓ1 st1 sPrivU sstPU_1 hL1 hS1
      have hH1 : sstPU_1.homeLog = ℓUPriv := rfl
      have hL1' : mapLookup ℓUPriv s17.mat.streams = some st1 := by rw [← hH1, hHEq]; exact hL1
      rw [hL1']; dsimp only; rw [hS1]; dsimp only
      have hInvOk : ((ctx0.invId != inv1) || (mapLookup inv1 sstPU_1.invFrames != some ctx0) || decide (ctx0.frameFuel < 1)) = false := by
        simp [ctx0, sstPU_1, mapLookup]
      rw [hInvOk]; simp only [Bool.false_eq_true, ↓reduceIte]
      unfold execArtifactMicroOp; dsimp only
      rw [hCfg17]
      have hPUAdm1 : pU ∈ sstPU_1.admins := hPUAdmPriv
      have hRootW17 := (ext_admin_rootAuth (cfg := cfg) hSc17_PU hPUAdm1).2.1
      have hMeetW : sPrivU ∈ (CapMask.meet ctx0.cap (rootAuthOnScope cfg s17.mat pU sPrivU)).writeScopes := by
        dsimp only [ctx0, CapMask.d0Local, CapMask.meet]
        rw [mem_dedup, mem_setInter]; exact ⟨by simp, hRootW17⟩
      have hWEmpty17 : emitWatchEventsForWrite cfg s17.mat sPrivU ⟨51⟩ (sstPU_1.scopeEpoch + 1) (.artifactOp ctx0.hopBudget) = [] := by
        unfold emitWatchEventsForWrite; rw [hSc17_PU]; rfl
      simp [ctx0, liveAuthOnScope, hSc17_PU, hMeetW, evalExpr, hWEmpty17, hH1]
    · dsimp only [commitEvents, List.map, List.foldl]; rw [hCfg17]
  let ctx1 : InvCtx := { ctx0 with frameFuel := 1 }
  let sstPU_2 : ScopeLocalState := { sstPU_0 with invFrames := [(inv1, ctx1)] }
  let sstPU_3 : ScopeLocalState := bumpScopeEpoch { sstPU_2 with data := [(⟨51⟩, (.valNat 42, 1))] }
  obtain ⟨hP18a, hND18a, hBnd18a, hPr18a, hNd18a, hAn18a, hSc18a⟩ :=
    ext_customScope_effect hP17_s hND17_s (ev := ev18a)
      (by dsimp only [ev18a]; refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; cases h))
      (sst' := sstPU_2) hSc17_PU rfl hCustLP
      (by
        obtain ⟨ℓ1, st1, hL1, hS1⟩ := (ext_scopeState_some_iff hP17_s sPrivU sstPU_1).mp hSc17_PU
        have hHEq := hP17_s.scopeHome ℓ1 st1 sPrivU sstPU_1 hL1 hS1
        rw [← hHEq] at hL1
        have hH1 : sstPU_1.homeLog = ℓUPriv := rfl
        have hLoc : localAt cfg s17.mat ℓUPriv = st1 := by rw [← hH1]; simp [localAt, hL1]
        rw [hH1, hLoc]; unfold applyLocal
        simp [ev18a, eventStream, hS1, sstPU_1, sstPU_2, ctx1, ctx0, mapLookup, mapSet, mapErase])
  have hSc18a_PU : (applyGlobal cfg s17.mat (eventStream ev18a, ev18a)).scopeState sPrivU = some sstPU_2 := by
    rw [hSc18a sPrivU]; simp
  obtain ⟨hP18, hND18, hBnd18, hPr18, hNd18, hAn18, hSc18⟩ :=
    ext_customScope_effect hP18a hND18a (ev := ev18b)
      (by dsimp only [ev18b]; refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; cases h))
      (sst' := sstPU_3) hSc18a_PU rfl hCustLP
      (by
        obtain ⟨ℓ1, st1, hL1, hS1⟩ := (ext_scopeState_some_iff hP18a sPrivU sstPU_2).mp hSc18a_PU
        have hHEq := hP18a.scopeHome ℓ1 st1 sPrivU sstPU_2 hL1 hS1
        rw [← hHEq] at hL1
        have hH2 : sstPU_2.homeLog = ℓUPriv := rfl
        have hLoc : localAt cfg (applyGlobal cfg s17.mat (eventStream ev18a, ev18a)) ℓUPriv = st1 := by
          rw [← hH2]; simp [localAt, hL1]
        rw [hH2, hLoc]; unfold applyLocal
        simp [ev18b, eventStream, hS1, sstPU_2, sstPU_3, sstPU_0, mkInitialScopeState, mapSet, mapErase])
  have hP18_s : MatPlacementWF cfg s18.mat := by rw [h18_split]; exact hP18
  have hND18_s : ExtNoDupScopes s18.mat := by rw [h18_split]; exact hND18
  have hSc18_PU : s18.mat.scopeState sPrivU = some sstPU_3 := by rw [h18_split, hSc18 sPrivU]; simp
  -- Step 19: `pU` ends invocation `inv1`
  let lbl19 := Label.lblPrincipal pU (.activeSess tokU) (.opEndInvoke inv1)
  have hFindF18 : s18.mat.findOpenFrame inv1 = some (ℓUPriv, sPrivU, ctx1) := by
    have hH3 : sstPU_3.homeLog = ℓUPriv := by simp [sstPU_3, sstPU_2, sstPU_0, mkInitialScopeState]
    rw [← hH3]
    apply ext_findOpenFrame_some hP18_s hND18_s hSc18_PU
      (by simp [sstPU_3, sstPU_2, mapLookup])
    intro σ sst hNe hSS
    rw [h18_split, hSc18 σ] at hSS; simp only [hNe, ↓reduceIte] at hSS
    rw [hSc18a σ] at hSS; simp only [hNe, ↓reduceIte] at hSS
    rw [h17_eq, hSc17 σ] at hSS; simp only [hNe, ↓reduceIte] at hSS
    rw [hSc16 σ] at hSS
    split at hSS
    · rename_i hEq; exact absurd hEq hNe
    · split at hSS
      · rw [← Option.some.inj hSS]; rfl
      · split at hSS
        · rw [← Option.some.inj hSS]; rfl
        · unfold ext_scMap3 at hSS
          split at hSS
          · rw [← Option.some.inj hSS, hP1_frames]; rfl
          · split at hSS
            · rw [← Option.some.inj hSS, hE8_frames]; rfl
            · split at hSS
              · rw [← Option.some.inj hSS, hI2_frames]; rfl
              · cases hSS
  have hBnd18_eq : s18.mat.bnd cfg = s16.mat.bnd cfg := by
    rw [h18_split, hBnd18, hBnd18a, h17_eq, hBnd17]
  have hActU18 : pU ∈ s18.mat.activePrincipals cfg := by
    unfold MatState.activePrincipals; rw [hBnd18_eq]; exact hActU16
  have hPrinU18 : s18.mat.prinState cfg pU = some pstU1 := by
    rw [h18_split, hPr18, hPr18a, h17_eq, hPr17]; exact hPrinU16
  have hClk18 : s18.mat.clock cfg = 0 := by unfold MatState.clock; rw [hBnd18_eq]; exact hBndClk16
  let ev19 := CommittedEvent.evCloseFrame ℓUPriv sPrivU inv1
  obtain ⟨sExt, hSt19, hCfgExt, h19_eq⟩ :
      ∃ sExt : State,
        step s18 lbl19 = some sExt ∧
        sExt.cfg = cfg ∧
        sExt.mat = applyGlobal cfg s18.mat (eventStream ev19, ev19) := by
    refine ⟨commitEvents s18 [ev19], ?_, hCfg18, ?_⟩
    · dsimp only [lbl19, ev19]; unfold step; dsimp only
      rw [hCfg18]
      have hAuth19 : verifyDirectPrinAuth cfg s18.mat pU (.activeSess tokU) (.opEndInvoke inv1) = some [] := by
        unfold verifyDirectPrinAuth
        simp [hActU18, hPrinU18, hPstSess, hClk18]
        omega
      rw [hAuth19]; dsimp only
      unfold execCoreOp; dsimp only [checkReactiveTaintFor]
      rw [hFindF18]; simp [ctx1, ctx0]
    · dsimp only [commitEvents, List.map, List.foldl]; rw [hCfg18]
  let sstPU_4 : ScopeLocalState := { sstPU_3 with invFrames := [] }
  obtain ⟨_hP19, _hND19, hBnd19, hPr19, hNd19, hAn19, hSc19⟩ :=
    ext_customScope_effect hP18_s hND18_s (ev := ev19)
      (by dsimp only [ev19]; refine ⟨?_, ?_, ?_⟩ <;> (intro _ _ _ h; cases h))
      (sst' := sstPU_4) hSc18_PU
      (by simp [ev19, eventStream, sstPU_3, sstPU_2, sstPU_0, mkInitialScopeState])
      (by simp [sstPU_3, sstPU_2, sstPU_0, mkInitialScopeState, hCustLP])
      (by
        obtain ⟨ℓ1, st1, hL1, hS1⟩ := (ext_scopeState_some_iff hP18_s sPrivU sstPU_3).mp hSc18_PU
        have hHEq := hP18_s.scopeHome ℓ1 st1 sPrivU sstPU_3 hL1 hS1
        rw [← hHEq] at hL1
        have hH3 : sstPU_3.homeLog = ℓUPriv := by simp [sstPU_3, sstPU_2, sstPU_0, mkInitialScopeState]
        have hLoc : localAt cfg s18.mat ℓUPriv = st1 := by rw [← hH3]; simp [localAt, hL1]
        rw [hH3, hLoc]; unfold applyLocal
        have hEr : mapErase inv1 sstPU_3.invFrames = [] := by simp [sstPU_3, sstPU_2, mapErase]
        simp [ev19, eventStream, hS1, hEr, sstPU_4])
  -- Assemble the full `Steps` witness
  have hStepsEnd : Steps s16 [lbl17, lbl18, lbl19] sExt :=
    Steps.cons hSt17 (Steps.cons hSt18 (Steps.cons hSt19 (Steps.nil sExt)))
  let trace := (trBoot ++ trMid) ++ [lbl17, lbl18, lbl19]
  have hSteps : Steps (initState cfg) trace sExt :=
    Steps_append (Steps_append hStepsBoot hStepsMid) hStepsEnd
  -- Post-state scope/node/principal equalities at `sExt`
  have hScExt_other : ∀ σ, σ ≠ sPrivU → sExt.mat.scopeState σ = s16.mat.scopeState σ := by
    intro σ hNe
    rw [h19_eq, hSc19 σ, h18_split, hSc18 σ, hSc18a σ, h17_eq, hSc17 σ]; simp [hNe]
  have hScExt_PU : sExt.mat.scopeState sPrivU = some sstPU_4 := by rw [h19_eq, hSc19 sPrivU]; simp
  have hScExt_EU : sExt.mat.scopeState sExpU = some sstEU_0 := by
    rw [hScExt_other sExpU hUPNeUE.symm, hSc16 sExpU]; simp only [hUPNeUE.symm, ↓reduceIte]; rfl
  have hScExt_P0 : sExt.mat.scopeState cfg.v0PrivScope = some sstP1 := by
    rw [hScExt_other cfg.v0PrivScope hP0NePU, hSc16 cfg.v0PrivScope]
    simp only [hP0NePU, hP0NeEU, hP0NeIU, ↓reduceIte, ext_scMap3]
  have hScExt_E0 : sExt.mat.scopeState cfg.v0ExpScope = some sstE8 := by
    rw [hScExt_other cfg.v0ExpScope hE0NePU]; exact hSc16_E0
  have hScExt_I0 : sExt.mat.scopeState cfg.v0InbScope = some sstI2 := by
    rw [hScExt_other cfg.v0InbScope hI0NePU, hSc16 cfg.v0InbScope]
    simp only [hI0NePU, hI0NeEU, hI0NeIU, ↓reduceIte, ext_scMap3, hPNeI0.symm, hENeI0.symm]
  have hNdExt_VU : sExt.mat.nodeState vU = some nstU := by
    rw [h19_eq, hNd19, h18_split, hNd18, hNd18a, h17_eq, hNd17]; exact hNd16_VU
  have hNdExt_V0 : sExt.mat.nodeState v0 = some
      { homeLog := cfg.v0NodeLog, privScope := cfg.v0PrivScope, expScope := cfg.v0ExpScope,
        inbScope := cfg.v0InbScope, recoveryAnchors := cfg.initV0Anchors, recoveryEpoch := 0 } := by
    rw [h19_eq, hNd19, h18_split, hNd18, hNd18a, h17_eq, hNd17, hNd16 v0]
    simp only [hVUNeV0.symm, ↓reduceIte]
    simpa using hNode0 v0
  have hAnExt : ∀ v, v ∈ sExt.mat.activeNodes ↔ v = vU ∨ v = v0 := fun v => by
    rw [h19_eq, hAn19, h18_split, hAn18, hAn18a, h17_eq, hAn17, hAn16]
  have hVUActExt : vU ∈ sExt.mat.activeNodes := (hAnExt vU).mpr (Or.inl rfl)
  have hV0ActExt : v0 ∈ sExt.mat.activeNodes := (hAnExt v0).mpr (Or.inr rfl)
  have hFuelGe2 : sExt.mat.activeNodes.length ≥ 2 := ext_length_ge_two hVUActExt hV0ActExt hVUNeV0
  have hActUExt : pU ∈ sExt.mat.activePrincipals sExt.cfg := by
    unfold MatState.activePrincipals; rw [hCfgExt, h19_eq, hBnd19, hBnd18_eq]; exact hActU16
  have hPrinUExt : sExt.mat.prinState sExt.cfg pU = some pstU1 := by
    rw [hCfgExt, h19_eq, hPr19]; exact hPrinU18
  have hReadPU_Ext : checkScopeRead cfg sExt.mat (.root pU) none sPrivU = some 0 := by
    unfold checkScopeRead checkRootScopeReadWatermark
    rw [hScExt_PU]
    have hAdm : pU ∈ sstPU_4.admins := by simp [sstPU_4, sstPU_3, sstPU_2, hPUAdmPriv]
    simp [hAdm]
  have hReadEU_Ext : checkScopeRead cfg sExt.mat (.root pU) none sExpU = some 0 := by
    unfold checkScopeRead checkRootScopeReadWatermark
    rw [hScExt_EU]
    have hAdm : pU ∈ sstEU_0.admins := by dsimp only [sstEU_0, mkInitialScopeState]; simp [mem_dedup]
    simp [hAdm]
  have hReadE0_Ext : checkScopeRead cfg sExt.mat (.root pU) none cfg.v0ExpScope = some 0 := by
    unfold checkScopeRead checkRootScopeReadWatermark
    rw [hScExt_E0]
    by_cases hAdmU : pU ∈ sstE8.admins
    · simp [hAdmU]
    · have hVis : visAllows sstE8.vis sstE8.admins [] pU = true := by rw [hE8_vis]; rfl
      have hExR : sstE8.vis.extraReaders = .allPrin := by rw [hE8_vis]; rfl
      have hRdr : mapLookup pU sstE8.visReaderEpoch = none := by rw [hE8_rdrEp]; rfl
      have hGr : mapLookup pU sstE8.aclGrants = none := by rw [hE8_grants]; rfl
      simp [hAdmU, hGr, hVis, hExR, hE8_pubEp, hRdr]
  obtain ⟨f0, hF0⟩ : ∃ f0, sExt.mat.activeNodes.length + 1 = f0 + 2 :=
    ⟨sExt.mat.activeNodes.length - 1, by omega⟩
  have hResolveKey : ∀ (k : SymbolKey) (d : Digest) (ew : Nat),
      mapLookup k sstE8.ov = some (.localValue d, ew) →
      (resolve sExt.cfg sExt.mat (.root pU) none sPrivU k).1 = some d := by
    intro k d ew hOvK
    rw [hCfgExt]; unfold resolve
    rw [hReadPU_Ext, hScExt_PU, hF0]; dsimp only
    have hPU_role : sstPU_4.role = .priv := by simp [sstPU_4, sstPU_3, sstPU_2, sstPU_0, mkInitialScopeState]
    have hPU_ov : sstPU_4.ov = [] := by simp [sstPU_4, sstPU_3, sstPU_2, sstPU_0, mkInitialScopeState]
    have hPU_ow : sstPU_4.owner = vU := by simp [sstPU_4, sstPU_3, sstPU_2, sstPU_0, mkInitialScopeState]
    rw [hPU_role, hPU_ov, hPU_ow]; dsimp only [mapLookup]
    rw [hNdExt_VU]; dsimp only
    have hNstU_exp : nstU.expScope = sExpU := rfl
    rw [hNstU_exp, hScExt_EU]; dsimp only
    have hEU_ep : sstEU_0.scopeEpoch = 0 := rfl
    rw [hEU_ep]
    unfold resExpKey
    rw [hNdExt_VU]; dsimp only
    rw [hNstU_exp, hScExt_EU]; dsimp only
    rw [hEU_ep, hReadEU_Ext]
    have hSnapEU : mapLookup 0 sstEU_0.expSnaps = some
        { ov := [], deps := [(v0, .track ch0)], chanCursor := [(ch0, 0)],
          vis := Visibility.ownerOnly, admins := dedup [pU], scopeArtifacts := [], anchoredClosure := [] } := rfl
    rw [hSnapEU]
    simp only [Nat.lt_irrefl, decide_false, Bool.false_eq_true, ↓reduceIte, callerRootPrincipal,
      mapLookup, List.foldl]
    simp only [List.mem_singleton, hVUNeV0.symm, ↓reduceIte]
    rw [hNdExt_V0]; dsimp only
    rw [hScExt_E0]; dsimp only
    rw [hE8_ch0]; dsimp only
    simp only [Prod.mk.injEq, hVUNeV0.symm, false_and, ↓reduceIte]
    unfold resExpKey
    rw [hNdExt_V0]; dsimp only
    rw [hScExt_E0]; dsimp only
    rw [hE8_ep, hReadE0_Ext, hLookSnap8]; dsimp only [callerRootPrincipal]
    rw [hSnapOv8, hOvK]
    simp
  have hResSch : (resolve sExt.cfg sExt.mat (.root pU) none sPrivU ⟨2⟩).1 = some dSch :=
    hResolveKey ⟨2⟩ dSch 5 hE8_ovSch
  have hResOp : (resolve sExt.cfg sExt.mat (.root pU) none sPrivU ⟨3⟩).1 = some dOp :=
    hResolveKey ⟨3⟩ dOp 7 hE8_ovOp
  have hEvalRead : ∃ entries ew,
      evalRead sExt (.root pU) none sPrivU = some entries ∧
      mapLookup ⟨51⟩ entries = some (.valNat 42, ew) := by
    refine ⟨[(⟨51⟩, (.valNat 42, 1))], 1, ?_, by simp [mapLookup]⟩
    unfold evalRead
    rw [hCfgExt, hReadPU_Ext, hScExt_PU]; dsimp only
    have hD : sstPU_4.data = [(⟨51⟩, (.valNat 42, 1))] := by simp [sstPU_4, sstPU_3, sstPU_2]
    rw [hD]; rfl
  refine ⟨trace, sExt, pU, vU, sPrivU, dVer, dSch, dOp, iss, subU,
    hSteps, ⟨hValid, trace, hSteps⟩, by rw [hCfgExt], ?_,
    hPUNotInit, hActUExt, ⟨pstU1, hPrinUExt, hPstBind, hPstNonEmpty⟩,
    hVUNeV0, hVUActExt, hResSch, hResOp, hEvalRead⟩
  refine ⟨sstP1, sstE8, sstI2, hScExt_P0, hM2AdmP1, hScExt_E0,
    hM2AdmE8, hE8_pubEp, hScExt_I0, hM2AdmI2,
    hVerNeSch, hVerNeOp, hSchNeOp, ?_, ?_, ?_, ?_, hI2_quota⟩
  · rw [hE8_artVer]; rfl
  · rw [hE8_artSch]; rfl
  · rw [hE8_artOp]; rfl
  · rw [hE8_ch1]; rfl

/-! ## Trace-Wide Permanent Single-Consumption (`M35` / `CE6`) & Non-Duplicate `BoundaryObs` (`M25` / `CE5`) -/

private theorem localAt_applyGlobal_any (cfg : Config) (M : MatState) (ev : CommittedEvent) (ℓ : LogId) :
    localAt cfg (applyGlobal cfg M (eventStream ev, ev)) ℓ =
      applyLocal cfg ℓ (localAt cfg M ℓ) ev := by
  unfold applyGlobal
  by_cases hEq : ℓ = eventStream ev
  · subst hEq; exact localAt_streamMapSet_self cfg M.streams (eventStream ev) _
  · rw [localAt_streamMapSet_ne cfg M.streams hEq]
    unfold applyLocal
    have hNe : (eventStream ev != ℓ) = true := bne_iff_ne.mpr (Ne.symm hEq)
    simp [hNe]

private theorem bumpScopeEpoch_consumed_and_breqs (sst : ScopeLocalState) :
    (bumpScopeEpoch sst).consumedWatchIds = sst.consumedWatchIds ∧
    (bumpScopeEpoch sst).boundaryReqs = sst.boundaryReqs := by
  unfold bumpScopeEpoch; dsimp only
  split <;> exact ⟨rfl, rfl⟩

private theorem applyPolicyPatch_consumed_and_breqs (sst : ScopeLocalState) (patch : PolicyPatch) :
    (applyPolicyPatch sst patch).consumedWatchIds = sst.consumedWatchIds ∧
    (applyPolicyPatch sst patch).boundaryReqs = sst.boundaryReqs := by
  unfold applyPolicyPatch; dsimp only
  rw [(bumpScopeEpoch_consumed_and_breqs _).1, (bumpScopeEpoch_consumed_and_breqs _).2]
  cases patch <;> repeat (first | exact ⟨rfl, rfl⟩ | split)

private theorem applyLocal_preserves_scope_consumed_and_fulfilled
    (cfg : Config) (ℓ : LogId) (st : StreamState) (ev : CommittedEvent)
    {σ : ScopeId} {sst : ScopeLocalState}
    (hNoInit : ∀ s0 sst0, ev ≠ .evInitScope s0 σ sst0)
    (hLook : mapLookup σ st.scopes = some sst) :
    ∃ sst', mapLookup σ (applyLocal cfg ℓ st ev).scopes = some sst' ∧
      (∀ w ∈ sst.consumedWatchIds, w ∈ sst'.consumedWatchIds) ∧
      (∀ r req,
        (∀ s0 σ0 reqNew, ev = .evScopeBoundaryReq s0 σ0 reqNew → r ≠ reqNew.reqId) →
        mapLookup r sst.boundaryReqs = some req → req.fulfilled = true →
        ∃ req', mapLookup r sst'.boundaryReqs = some req' ∧ req'.fulfilled = true) := by
  have hUnch : ∀ scs, scs = st.scopes →
      ∃ sst', mapLookup σ scs = some sst' ∧
        (∀ w ∈ sst.consumedWatchIds, w ∈ sst'.consumedWatchIds) ∧
        (∀ r req,
          (∀ s0 σ0 reqNew, ev = .evScopeBoundaryReq s0 σ0 reqNew → r ≠ reqNew.reqId) →
          mapLookup r sst.boundaryReqs = some req → req.fulfilled = true →
          ∃ req', mapLookup r sst'.boundaryReqs = some req' ∧ req'.fulfilled = true) := by
    intro scs hEq; rw [hEq]
    exact ⟨sst, hLook, fun _ hw => hw, fun _ req _ hr hf => ⟨req, hr, hf⟩⟩
  have hSameBoth : ∀ σT (sstNew : ScopeLocalState),
      (σ = σT → sstNew.consumedWatchIds = sst.consumedWatchIds ∧ sstNew.boundaryReqs = sst.boundaryReqs) →
      ∃ sst', mapLookup σ (mapSet σT sstNew st.scopes) = some sst' ∧
        (∀ w ∈ sst.consumedWatchIds, w ∈ sst'.consumedWatchIds) ∧
        (∀ r req,
          (∀ s0 σ0 reqNew, ev = .evScopeBoundaryReq s0 σ0 reqNew → r ≠ reqNew.reqId) →
          mapLookup r sst.boundaryReqs = some req → req.fulfilled = true →
          ∃ req', mapLookup r sst'.boundaryReqs = some req' ∧ req'.fulfilled = true) := by
    intro σT sstNew hEqs
    by_cases hEq : σ = σT
    · subst hEq
      obtain ⟨hC, hB⟩ := hEqs rfl
      refine ⟨sstNew, mapLookup_set_self σ sstNew st.scopes, ?_, ?_⟩
      · intro w hw; rw [hC]; exact hw
      · intro r req _ hr hf; rw [hB]; exact ⟨req, hr, hf⟩
    · rw [mapLookup_set_ne hEq]
      exact ⟨sst, hLook, fun _ hw => hw, fun _ req _ hr hf => ⟨req, hr, hf⟩⟩
  unfold applyLocal
  by_cases hNe : (eventStream ev != ℓ) = true
  · simp only [hNe, ↓reduceIte]; exact hUnch _ rfl
  · have hF : (eventStream ev != ℓ) = false := Bool.eq_false_iff.mpr hNe
    simp only [hF, Bool.false_eq_true, ↓reduceIte]
    cases ev with
    | evInitScope s0 σT sst0 =>
      by_cases hEq : σ = σT
      · subst hEq; exfalso; exact hNoInit s0 sst0 rfl
      · simp only; rw [mapLookup_set_ne hEq]
        exact ⟨sst, hLook, fun _ hw => hw, fun _ req _ hr hf => ⟨req, hr, hf⟩⟩
    | evRecoverScope _ σT newAdmins resetVis =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]
        apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
        rw [(bumpScopeEpoch_consumed_and_breqs _).1, (bumpScopeEpoch_consumed_and_breqs _).2]
        split <;> exact ⟨rfl, rfl⟩
    | evDataWrite _ σT _ _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
        exact bumpScopeEpoch_consumed_and_breqs _
    | evStoreArtifact _ σT _ _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
        exact bumpScopeEpoch_consumed_and_breqs _
    | evSetOverlay _ σT _ _ _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
        exact bumpScopeEpoch_consumed_and_breqs _
    | evUnoverride _ σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
        exact bumpScopeEpoch_consumed_and_breqs _
    | evPublishChannel _ σT _ _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
        exact bumpScopeEpoch_consumed_and_breqs _
    | evSetDeps _ σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
        exact bumpScopeEpoch_consumed_and_breqs _
    | evManagePolicy _ σT patch =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
        exact applyPolicyPatch_consumed_and_breqs sst patch
    | evScopeLinkSlice _ σT _ _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE; exact ⟨rfl, rfl⟩
    | evScopeLinkRevoke _ σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE; exact ⟨rfl, rfl⟩
    | evInboundSubmitted _ σT _ _ _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
        exact bumpScopeEpoch_consumed_and_breqs _
    | evInboundClarified _ σT qs rid _ _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        cases hI : mapLookup (qs, rid) sstT.inbox with
        | none => simp only [hT, hI]; exact hUnch _ rfl
        | some _ =>
          simp only [hT, hI]; apply hSameBoth σT _
          intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
          exact bumpScopeEpoch_consumed_and_breqs _
    | evInboundTriaged _ σT qs rid _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        cases hI : mapLookup (qs, rid) sstT.inbox with
        | none => simp only [hT, hI]; exact hUnch _ rfl
        | some _ =>
          simp only [hT, hI]; apply hSameBoth σT _
          intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
          exact bumpScopeEpoch_consumed_and_breqs _
    | evProposePromo _ σT _ _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE; exact ⟨rfl, rfl⟩
    | evRecordPromoCheck _ σT pid _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        cases hP : mapLookup pid sstT.proposals with
        | none => simp only [hT, hP]; exact hUnch _ rfl
        | some _ =>
          simp only [hT, hP]; apply hSameBoth σT _
          intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE; exact ⟨rfl, rfl⟩
    | evApprovePromo _ σT pid _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        cases hP : mapLookup pid sstT.proposals with
        | none => simp only [hT, hP]; exact hUnch _ rfl
        | some _ =>
          simp only [hT, hP]; apply hSameBoth σT _
          intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE; exact ⟨rfl, rfl⟩
    | evCommitPromo _ σT _ _ _ _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
        exact bumpScopeEpoch_consumed_and_breqs _
    | evSubscribeWatch _ σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE; exact ⟨rfl, rfl⟩
    | evUnsubscribeWatch _ σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE; exact ⟨rfl, rfl⟩
    | evWatchEmitted _ σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE; exact ⟨rfl, rfl⟩
    | evWatchConsumed _ σT wid =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]
        by_cases hEq : σ = σT
        · subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
          refine ⟨_, mapLookup_set_self σ _ st.scopes, ?_, fun _ req _ hr hf => ⟨req, hr, hf⟩⟩
          intro w hw
          exact (mem_setInsert wid w sst.consumedWatchIds).mpr (Or.inr hw)
        · rw [mapLookup_set_ne hEq]
          exact ⟨sst, hLook, fun _ hw => hw, fun _ req _ hr hf => ⟨req, hr, hf⟩⟩
    | evOpenFrame _ σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE; exact ⟨rfl, rfl⟩
    | evFrameStep _ σT iid _ _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        cases hF : mapLookup iid sstT.invFrames with
        | none => simp only [hT, hF]; exact hUnch _ rfl
        | some _ =>
          simp only [hT, hF]; apply hSameBoth σT _
          intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE; exact ⟨rfl, rfl⟩
    | evCloseFrame _ σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]; apply hSameBoth σT _
        intro hEq; subst hEq; rw [hLook] at hT; injection hT with hE; subst hE; exact ⟨rfl, rfl⟩
    | evScopeBoundaryReq s0 σT reqNew =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        simp only [hT]
        by_cases hEq : σ = σT
        · subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
          refine ⟨_, mapLookup_set_self σ _ st.scopes, fun _ hw => hw, ?_⟩
          intro r req hNeReq hr hf
          have hNe : r ≠ reqNew.reqId := hNeReq s0 σ reqNew rfl
          rw [mapLookup_set_ne hNe]
          exact ⟨req, hr, hf⟩
        · rw [mapLookup_set_ne hEq]
          exact ⟨sst, hLook, fun _ hw => hw, fun _ req _ hr hf => ⟨req, hr, hf⟩⟩
    | evScopeBoundaryObs _ σT rid pay =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnch _ rfl
      | some sstT =>
        cases hB : mapLookup rid sstT.boundaryReqs with
        | none => simp only [hT, hB]; exact hUnch _ rfl
        | some req0 =>
          simp only [hT, hB]
          by_cases hEq : σ = σT
          · subst hEq; rw [hLook] at hT; injection hT with hE; subst hE
            refine ⟨_, mapLookup_set_self σ _ st.scopes, ?_, ?_⟩
            · intro w hw; rw [(bumpScopeEpoch_consumed_and_breqs _).1]; exact hw
            · intro r req _ hr hf; rw [(bumpScopeEpoch_consumed_and_breqs _).2]
              by_cases hREq : r = rid
              · subst hREq
                exact ⟨_, mapLookup_set_self r _ sst.boundaryReqs, rfl⟩
              · rw [mapLookup_set_ne hREq]
                exact ⟨req, hr, hf⟩
          · rw [mapLookup_set_ne hEq]
            exact ⟨sst, hLook, fun _ hw => hw, fun _ req _ hr hf => ⟨req, hr, hf⟩⟩
    | _ =>
      simp only
      apply hUnch
      repeat (first | rfl | split)

private def coreOpEventOk (s : State) : CommittedEvent → Prop
  | .evAuthReq _ _ => False
  | .evScopeBoundaryReq _ _ reqNew => s.mat.reqIdUsed s.cfg reqNew.reqId = false
  | _ => True

private theorem foldCreateDelegationSlices_eventOk {s : State} {caller : ActorId}
    {capAtScope : ScopeId → Option CapMask} {reactiveTaint? : Option ScopeId}
    {linkId : DelegationId} {entries : List (ScopeId × (CapMask × GrantHistoryMode))}
    {sliceEvs : List CommittedEvent} {domScopes : List ScopeId}
    (hSl : foldCreateDelegationSlices s.cfg s.mat caller capAtScope reactiveTaint? linkId entries =
      some (sliceEvs, domScopes)) :
    ∀ e ∈ sliceEvs, coreOpEventOk s e := by
  induction entries generalizing sliceEvs domScopes with
  | nil =>
    simp [foldCreateDelegationSlices] at hSl
    rcases hSl with ⟨hNil, _⟩; subst hNil
    intro _ hT; cases hT
  | cons hd tl ih =>
    unfold foldCreateDelegationSlices at hSl; rw [List.foldr_cons] at hSl
    have hFE : List.foldr (stepCreateDelegationSlice s.cfg s.mat caller capAtScope reactiveTaint? linkId)
        (some ([], [])) tl =
        foldCreateDelegationSlices s.cfg s.mat caller capAtScope reactiveTaint? linkId tl := rfl
    rw [hFE] at hSl
    rcases hd with ⟨σ1, m1, hm1⟩
    unfold stepCreateDelegationSlice at hSl; dsimp only at hSl
    cases hR : foldCreateDelegationSlices s.cfg s.mat caller capAtScope reactiveTaint? linkId tl with
    | none => rw [hR] at hSl; simp at hSl
    | some pRec =>
      rcases pRec with ⟨evAcc, scAcc⟩
      cases hS1 : s.mat.scopeState σ1 <;> cases hC1 : capAtScope σ1 <;>
        simp only [hR, hS1, hC1] at hSl <;> try contradiction
      obtain ⟨_, hSl⟩ := ite_some_none_eq_some hSl
      have hSL1 : _ = sliceEvs := congrArg Prod.fst (Option.some.inj hSl)
      subst hSL1
      intro e hT
      cases List.mem_cons.mp hT with
      | inl hH1 => subst hH1; trivial
      | inr hT1 => exact ih hR e hT1

private theorem execCoreOp_breq_fresh {s : State} {caller : ActorId} {rootPrin : PrincipalId}
    {chain? : Option (List DelegationId)} {capAtScope : ScopeId → Option CapMask}
    {isDirectHuman : Bool} {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {op : CoreOp} {evs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode?
      reactiveTaint? hopOrigin op = some (evs, extra)) :
    ∀ e ∈ evs, coreOpEventOk s e := by
  intro e hMem
  cases op with
  | opRequestExternalIO reqId σDst prim params =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨hGuard, hExec⟩ := ite_none_eq_some hExec
    simp only [Bool.or_eq_false_iff] at hGuard
    cases hSc : s.mat.scopeState σDst <;> cases hCC : capAtScope σDst <;>
      simp only [hSc, hCC] at hExec <;> try contradiction
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    simp only [List.mem_singleton] at hMem; subst hMem
    exact hGuard.2
  | opWriteData σ _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ <;> cases hCC : capAtScope σ <;>
      simp only [hSc, hCC] at hExec <;> try contradiction
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    cases List.mem_cons.mp hMem with
    | inl hH => subst hH; trivial
    | inr hT =>
      obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, hEq⟩ := mem_emitWatchEventsForWrite hT
      subst hEq; trivial
  | opSetOverlay σ _ cell =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ <;> cases hCC : capAtScope σ <;>
      simp only [hSc, hCC] at hExec <;> try contradiction
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases cell with
    | localValue d =>
      dsimp only at hExec
      cases hA : lookupReadableArtifact s.cfg s.mat caller chain? d <;>
        simp only [hA] at hExec <;> try contradiction
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      cases List.mem_cons.mp hMem with
      | inl hH => subst hH; trivial
      | inr hT => obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, hEq⟩ := mem_emitWatchEventsForWrite hT; subst hEq; trivial
    | inherit =>
      dsimp only at hExec; injection hExec with hP; injection hP with hEvs _; subst hEvs
      cases List.mem_cons.mp hMem with
      | inl hH => subst hH; trivial
      | inr hT => obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, hEq⟩ := mem_emitWatchEventsForWrite hT; subst hEq; trivial
    | suppress =>
      dsimp only at hExec; injection hExec with hP; injection hP with hEvs _; subst hEvs
      cases List.mem_cons.mp hMem with
      | inl hH => subst hH; trivial
      | inr hT => obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, hEq⟩ := mem_emitWatchEventsForWrite hT; subst hEq; trivial
  | opUnoverride σ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ <;> cases hCC : capAtScope σ <;>
      simp only [hSc, hCC] at hExec <;> try contradiction
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    cases List.mem_cons.mp hMem with
    | inl hH => subst hH; trivial
    | inr hT => obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, hEq⟩ := mem_emitWatchEventsForWrite hT; subst hEq; trivial
  | opTriageInbound vTgt pQSender reqId _ _ =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hExec
    | some nstTgt =>
      simp only [hNT] at hExec
      cases hSc : s.mat.scopeState nstTgt.inbScope <;> cases hCC : capAtScope nstTgt.inbScope <;>
        simp only [hSc, hCC] at hExec <;> try contradiction
      rename_i sstInb _
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      cases hInb : mapLookup (pQSender, reqId) sstInb.inbox <;>
        simp only [hInb] at hExec <;> try contradiction
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      cases List.mem_cons.mp hMem with
      | inl hH => subst hH; trivial
      | inr hT => obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, hEq⟩ := mem_emitWatchEventsForWrite hT; subst hEq; trivial
  | opCommitPromotion vTgt propId payloads =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hExec
    | some nstTgt =>
      simp only [hNT] at hExec
      cases hSc : s.mat.scopeState nstTgt.expScope <;> cases hCC : capAtScope nstTgt.expScope <;>
        simp only [hSc, hCC] at hExec <;> try contradiction
      rename_i sstExp _
      cases hPr : mapLookup propId sstExp.proposals <;>
        simp only [hPr] at hExec <;> try contradiction
      rename_i prop
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
      cases hTC : transClosure s.cfg s.mat vTgt caller chain? prop.bundle payloads <;>
        simp only [hTC] at hExec <;> try contradiction
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      cases List.mem_cons.mp hMem with
      | inl hH => subst hH; trivial
      | inr hT =>
        rw [List.mem_flatMap] at hT; obtain ⟨⟨_, _⟩, _, hW⟩ := hT
        obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, hEq⟩ := mem_emitWatchEventsForWrite hW; subst hEq; trivial
  | opCreateDelegation spec =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSl : foldCreateDelegationSlices s.cfg s.mat caller capAtScope reactiveTaint? spec.id spec.scopeCapMap with
    | none => rw [hSl] at hExec; simp at hExec
    | some pS =>
      rcases pS with ⟨sliceEvs, domScopes⟩
      rw [hSl] at hExec; dsimp only at hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      cases List.mem_cons.mp hMem with
      | inl hH => subst hH; trivial
      | inr hT => exact foldCreateDelegationSlices_eventOk hSl e hT
  | opRevokeDelegation σ? targetLinkId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hLC : s.mat.findLinkCore targetLinkId <;> simp only [hLC] at hExec <;> try contradiction
    cases σ? with
    | some σ =>
      dsimp only at hExec
      cases hSc : s.mat.scopeState σ <;> simp only [hSc] at hExec <;> try contradiction
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      simp only [List.mem_singleton] at hMem; subst hMem; trivial
    | none =>
      dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      cases List.mem_cons.mp hMem with
      | inl hH => subst hH; trivial
      | inr hT =>
        rw [List.mem_filterMap] at hT; obtain ⟨σ0, _, hOpt⟩ := hT
        cases hSc0 : s.mat.scopeState σ0 <;> simp only [hSc0] at hOpt
        · cases hOpt
        · injection hOpt with hE; subst hE; trivial
  | opEndInvoke invId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hOF : s.mat.findOpenFrame invId with
    | none => rw [hOF] at hExec; simp at hExec
    | some fT =>
      rcases fT with ⟨ℓH, σH, ctxH⟩
      rw [hOF] at hExec; dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      have hEvs := congrArg Prod.fst (Option.some.inj hExec)
      subst hEvs; simp only [List.mem_singleton] at hMem; subst hMem; trivial
  | _ =>
    revert e hMem
    unfold execCoreOp at hExec; dsimp only at hExec
    repeat' ((try dsimp only at hExec); split at hExec)
    all_goals
      simp only [reduceCtorEq, Option.some.injEq, Prod.mk.injEq] at hExec
      try (rw [← hExec.1]; simp [coreOpEventOk])

private theorem step_commitEvents_props {s s' : State} {lbl : Label}
    (hStep : step s lbl = some s') :
    ∃ evs, s' = commitEvents s evs ∧
      (∀ s0 σ0 sst0, CommittedEvent.evInitScope s0 σ0 sst0 ∈ evs → σ0 ∉ s.mat.activeScopes) ∧
      (∀ s0 ch, CommittedEvent.evAuthReq s0 ch ∈ evs → s.mat.reqIdUsed s.cfg ch.reqId = false) ∧
      (∀ s0 σ0 reqNew, CommittedEvent.evScopeBoundaryReq s0 σ0 reqNew ∈ evs →
        s.mat.reqIdUsed s.cfg reqNew.reqId = false) := by
  have hFromCoreOp : ∀ (preEvs opEvs : List CommittedEvent) (caller : ActorId) (rootPrin : PrincipalId)
      (chain? : Option (List DelegationId)) (capAtScope : ScopeId → Option CapMask)
      (isDirectHuman : Bool) (scopeRecNode? : Option NodeId) (reactiveTaint? : Option ScopeId)
      (hopOrigin : HopOrigin) (op : CoreOp) (extra : Nat),
      (∀ e ∈ preEvs,
        (∀ s0 σ0 sst0, e ≠ .evInitScope s0 σ0 sst0) ∧
        (∀ s0 ch, e ≠ .evAuthReq s0 ch) ∧
        (∀ s0 σ0 reqNew, e ≠ .evScopeBoundaryReq s0 σ0 reqNew)) →
      execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin op = some (opEvs, extra) →
      (∀ s0 σ0 sst0, CommittedEvent.evInitScope s0 σ0 sst0 ∈ preEvs ++ opEvs → σ0 ∉ s.mat.activeScopes) ∧
      (∀ s0 ch, CommittedEvent.evAuthReq s0 ch ∈ preEvs ++ opEvs → s.mat.reqIdUsed s.cfg ch.reqId = false) ∧
      (∀ s0 σ0 reqNew, CommittedEvent.evScopeBoundaryReq s0 σ0 reqNew ∈ preEvs ++ opEvs →
        s.mat.reqIdUsed s.cfg reqNew.reqId = false) := by
    intro preEvs opEvs caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin op extra hPre hEx
    refine ⟨?_, ?_, ?_⟩
    · intro s0 σ0 sst0 hMem
      cases List.mem_append.mp hMem with
      | inl h1 => exfalso; exact (hPre _ h1).1 s0 σ0 sst0 rfl
      | inr h2 =>
        cases execCoreOp_events_characterization hEx with
        | inl hNI => exfalso; exact (hNI _ h2).2.1 s0 σ0 sst0 rfl
        | inr hCr =>
          obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, hFP, hFE, hFI, hEvEq⟩ := hCr
          rw [hEvEq] at h2
          simp only [List.mem_cons, List.not_mem_nil, or_false] at h2
          rcases h2 with h0 | h1 | h2 | h3
          · cases h0
          · injection h1 with _ hSig _; subst hSig; exact hFP
          · injection h2 with _ hSig _; subst hSig; exact hFE
          · injection h3 with _ hSig _; subst hSig; exact hFI
    · intro s0 ch hMem
      cases List.mem_append.mp hMem with
      | inl h1 => exfalso; exact (hPre _ h1).2.1 s0 ch rfl
      | inr h2 => exfalso; exact execCoreOp_breq_fresh hEx (.evAuthReq s0 ch) h2
    · intro s0 σ0 reqNew hMem
      cases List.mem_append.mp hMem with
      | inl h1 => exfalso; exact (hPre _ h1).2.2 s0 σ0 reqNew rfl
      | inr h2 => exact execCoreOp_breq_fresh hEx (.evScopeBoundaryReq s0 σ0 reqNew) h2
  have hVerDirClean : ∀ {p auth op evs},
      verifyDirectPrinAuth s.cfg s.mat p auth op = some evs →
      ∀ e ∈ evs,
        (∀ s0 σ0 sst0, e ≠ .evInitScope s0 σ0 sst0) ∧
        (∀ s0 ch, e ≠ .evAuthReq s0 ch) ∧
        (∀ s0 σ0 reqNew, e ≠ .evScopeBoundaryReq s0 σ0 reqNew) := by
    intro p auth op evs hV e he
    unfold verifyDirectPrinAuth at hV
    split at hV <;> try contradiction
    split at hV <;> try contradiction
    · split at hV <;> try contradiction
      split at hV <;> try contradiction
      injection hV with hE; subst hE; cases he
    · split at hV <;> try contradiction
      injection hV with hE; subst hE; simp only [List.mem_singleton] at he; subst he
      exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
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
      exact ⟨_, hEq.symm, fun _ _ _ h => by simp at h, fun _ _ h => by simp at h, fun _ _ _ h => by simp at h⟩
    | stewardSponsored σS =>
      rw [hPol] at hStep; dsimp only at hStep
      rcases sponsor? with _ | ⟨pSp, spProof⟩
      · simp at hStep
      · cases hSS : s.mat.scopeState σS with
        | none => simp [hSS] at hStep
        | some sstS =>
          simp only [hSS] at hStep
          by_cases hAdm : pSp ∈ sstS.admins
          · simp only [hAdm, decide_true, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hStep
            cases hAuth : verifySponsorPrinAuth s.cfg s.mat pSp spProof sstS.owner pNew with
            | none => rw [hAuth] at hStep; simp at hStep
            | some spEvs =>
              rw [hAuth] at hStep; dsimp only at hStep
              injection hStep with hEq
              have hSpClean : ∀ e ∈ spEvs,
                  (∀ s0 σ0 sst0, e ≠ .evInitScope s0 σ0 sst0) ∧
                  (∀ s0 ch, e ≠ .evAuthReq s0 ch) ∧
                  (∀ s0 σ0 reqNew, e ≠ .evScopeBoundaryReq s0 σ0 reqNew) := by
                intro e he; unfold verifySponsorPrinAuth at hAuth
                split at hAuth <;> try contradiction
                split at hAuth <;> try contradiction
                · split at hAuth <;> try contradiction
                  split at hAuth <;> try contradiction
                  injection hAuth with hE; subst hE; cases he
                · split at hAuth <;> try contradiction
                  injection hAuth with hE; subst hE; simp only [List.mem_singleton] at he; subst he
                  exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
              refine ⟨_, hEq.symm, ?_, ?_, ?_⟩
              · intro s0 σ0 sst0 hm
                cases List.mem_append.mp hm with
                | inl h1 => exfalso; exact (hSpClean _ h1).1 s0 σ0 sst0 rfl
                | inr h2 => simp at h2
              · intro s0 ch hm
                cases List.mem_append.mp hm with
                | inl h1 => exfalso; exact (hSpClean _ h1).2.1 s0 ch rfl
                | inr h2 => simp at h2
              · intro s0 σ0 r hm
                cases List.mem_append.mp hm with
                | inl h1 => exfalso; exact (hSpClean _ h1).2.2 s0 σ0 r rfl
                | inr h2 => simp at h2
          · simp [hAdm] at hStep
  | lblAuthInit reqId p dVer iss sub extProof pkEph sigInit =>
    dsimp only at hStep
    obtain ⟨hG1, hStep⟩ := ite_none_eq_some hStep
    simp only [Bool.or_eq_false_iff] at hG1
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    split at hStep <;> try contradiction
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    split at hStep <;> try contradiction
    injection hStep with hEq
    refine ⟨_, hEq.symm, ?_, ?_, ?_⟩
    · intro _ _ _ h; simp at h
    · intro _ ch h; simp only [List.mem_singleton] at h; injection h with _ hCh; rw [congrArg PendingAuthChallenge.reqId hCh]; exact hG1.2
    · intro _ _ _ h; simp at h
  | lblAuthComplete p reqId tokNew sigEph =>
    dsimp only at hStep
    cases hPA : mapLookup reqId (s.mat.bnd s.cfg).pendingAuth <;>
      cases hPS : s.mat.prinState s.cfg p <;>
      simp only [hPA, hPS] at hStep <;> try contradiction
    obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
    injection hStep with hEq
    exact ⟨_, hEq.symm, fun _ _ _ h => by simp at h, fun _ _ h => by simp at h, fun _ _ _ h => by simp at h⟩
  | lblPrincipal p auth op =>
    cases auth with
    | prinRecSig pkPrec sig =>
      dsimp only at hStep
      cases op <;> try (simp at hStep; done)
      cases hPS : s.mat.prinState s.cfg p <;> simp only [hPS] at hStep <;> try contradiction
      obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
      injection hStep with hEq
      exact ⟨_, hEq.symm, fun _ _ _ h => by simp at h, fun _ _ h => by simp at h, fun _ _ _ h => by simp at h⟩
    | scopeRecSig v pkRec sig =>
      dsimp only at hStep
      cases hNV : s.mat.nodeState v <;> simp only [hNV] at hStep <;> try contradiction
      rename_i nst
      obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
      cases hEx : execCoreOp s (.root p) p none
          (fun σ => if σ ∈ s.mat.nodeScopes v then some (recoveryMaskForNode s.mat v) else none)
          true (some v) none .directOrDelegated op with
      | none => rw [hEx] at hStep; simp at hStep
      | some pair =>
        rcases pair with ⟨opEvs, extra⟩
        rw [hEx] at hStep; dsimp only at hStep
        injection hStep with hEq
        have hPre : ∀ e ∈ [CommittedEvent.evIncRecoveryEpoch nst.homeLog v],
            (∀ s0 σ0 sst0, e ≠ .evInitScope s0 σ0 sst0) ∧
            (∀ s0 ch, e ≠ .evAuthReq s0 ch) ∧
            (∀ s0 σ0 reqNew, e ≠ .evScopeBoundaryReq s0 σ0 reqNew) := by
          intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
        have hProps := hFromCoreOp [CommittedEvent.evIncRecoveryEpoch nst.homeLog v] opEvs _ _ _ _ _ _ _ _ _ _ hPre hEx
        exact ⟨_, hEq.symm, hProps.1, hProps.2.1, hProps.2.2⟩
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
          rw [hEx] at hStep; dsimp only at hStep; injection hStep with hEq
          have hProps := hFromCoreOp authEvs opEvs _ _ _ _ _ _ _ _ _ _ (hVerDirClean hAuth) hEx
          exact ⟨_, hEq.symm, hProps.1, hProps.2.1, hProps.2.2⟩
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
          rw [hEx] at hStep; dsimp only at hStep; injection hStep with hEq
          have hProps := hFromCoreOp authEvs opEvs _ _ _ _ _ _ _ _ _ _ (hVerDirClean hAuth) hEx
          exact ⟨_, hEq.symm, hProps.1, hProps.2.1, hProps.2.2⟩
  | lblDelegated a chain sess op =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams <;> simp only [hStA] at hStep <;> try contradiction
    rename_i stAg
    cases hAst : mapLookup a stAg.agents <;> simp only [hAst] at hStep <;> try contradiction
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases chain with
    | nil => simp at hStep
    | cons firstId restChain =>
      dsimp only at hStep
      cases hFC : s.mat.findLinkCore firstId <;> simp only [hFC] at hStep <;> try contradiction
      rename_i firstCore
      cases hDel : firstCore.delegator <;> simp only [hDel] at hStep <;> try contradiction
      rename_i p0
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
          have hPre : ∀ e ∈ ([CommittedEvent.evIncAgentNonce (agentLog a) a,
              CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extra)] ++
              lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id)),
              (∀ s0 σ0 sst0, e ≠ .evInitScope s0 σ0 sst0) ∧
              (∀ s0 ch, e ≠ .evAuthReq s0 ch) ∧
              (∀ s0 σ0 reqNew, e ≠ .evScopeBoundaryReq s0 σ0 reqNew) := by
            intro e he
            cases List.mem_append.mp he with
            | inl h1 =>
              simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
              rcases h1 with rfl | rfl <;>
              exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
            | inr h2 =>
              rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2
              exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
          have hProps := hFromCoreOp _ opEvs _ _ _ _ _ _ _ _ _ _ hPre hEx
          exact ⟨_, hEq.symm, hProps.1, hProps.2.1, hProps.2.2⟩
  | lblAgentRevoke a sess σ? targetLinkId =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams <;> simp only [hStA] at hStep <;> try contradiction
    rename_i stAg
    cases hAst : mapLookup a stAg.agents <;> simp only [hAst] at hStep <;> try contradiction
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hLC : s.mat.findLinkCore targetLinkId <;> simp only [hLC] at hStep <;> try contradiction
    rename_i lc
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases σ? with
    | some σ =>
      dsimp only at hStep
      obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
      cases hSc : s.mat.scopeState σ <;> simp only [hSc] at hStep <;> try contradiction
      injection hStep with hEq
      exact ⟨_, hEq.symm, fun _ _ _ h => by simp at h, fun _ _ h => by simp at h, fun _ _ _ h => by simp at h⟩
    | none =>
      dsimp only at hStep
      injection hStep with hEq
      refine ⟨_, hEq.symm, ?_, ?_, ?_⟩
      · intro _ _ _ hm
        cases List.mem_append.mp hm with
        | inl h1 => simp at h1
        | inr h2 =>
          rw [List.mem_filterMap] at h2; obtain ⟨σ0, _, hOpt⟩ := h2
          cases hSc0 : s.mat.scopeState σ0 <;> simp only [hSc0] at hOpt <;> cases hOpt
      · intro _ _ hm
        cases List.mem_append.mp hm with
        | inl h1 => simp at h1
        | inr h2 =>
          rw [List.mem_filterMap] at h2; obtain ⟨σ0, _, hOpt⟩ := h2
          cases hSc0 : s.mat.scopeState σ0 <;> simp only [hSc0] at hOpt <;> cases hOpt
      · intro _ _ _ hm
        cases List.mem_append.mp hm with
        | inl h1 => simp at h1
        | inr h2 =>
          rw [List.mem_filterMap] at h2; obtain ⟨σ0, _, hOpt⟩ := h2
          cases hSc0 : s.mat.scopeState σ0 <;> simp only [hSc0] at hOpt <;> cases hOpt
  | lblReactive evId a chainAct sess rop =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams <;>
      cases hWE : s.mat.findWatchEvent evId <;>
      simp only [hStA, hWE] at hStep <;> try contradiction
    rename_i stAg triple
    rcases triple with ⟨ℓSrc, σSrc, wev⟩
    cases hAst : mapLookup a stAg.agents <;>
      cases hSS : s.mat.scopeState σSrc <;>
      simp only [hAst, hSS] at hStep <;> try contradiction
    rename_i ast sstSrc
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hEC : evalChain s.cfg s.mat (.agent a) wev.watchChain σSrc <;>
      cases hCR : checkScopeRead s.cfg s.mat (.agent a) (some wev.watchChain) σSrc <;>
      simp only [hEC, hCR] at hStep <;> try contradiction
    rename_i wTriple _
    rcases wTriple with ⟨pWatch, _, _⟩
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
        have hPre : ∀ e ∈ ([CommittedEvent.evIncAgentNonce (agentLog a) a,
            CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extra),
            CommittedEvent.evWatchConsumed ℓSrc σSrc evId] ++
            lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id)),
            (∀ s0 σ0 sst0, e ≠ .evInitScope s0 σ0 sst0) ∧
            (∀ s0 ch, e ≠ .evAuthReq s0 ch) ∧
            (∀ s0 σ0 reqNew, e ≠ .evScopeBoundaryReq s0 σ0 reqNew) := by
          intro e he
          cases List.mem_append.mp he with
          | inl h1 =>
            simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
            rcases h1 with rfl | rfl | rfl <;>
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
          | inr h2 =>
            rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion⟩
        have hProps := hFromCoreOp _ opEvs _ _ _ _ _ _ _ _ _ _ hPre hEx
        exact ⟨_, hEq.symm, hProps.1, hProps.2.1, hProps.2.2⟩
  | lblArtifactOp invId mop =>
    dsimp only at hStep
    cases hOF : s.mat.findOpenFrame invId <;> simp only [hOF] at hStep <;> try contradiction
    rename_i fTriple; rcases fTriple with ⟨ℓHost, σHost, ctx⟩
    cases hLH : mapLookup ℓHost s.mat.streams <;> simp only [hLH] at hStep <;> try contradiction
    rename_i stHost
    cases hSH : mapLookup σHost stHost.scopes <;> simp only [hSH] at hStep <;> try contradiction
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hMop : execArtifactMicroOp s ℓHost σHost ctx mop with
    | none => rw [hMop] at hStep; simp at hStep
    | some evs =>
      rw [hMop] at hStep; dsimp only at hStep; injection hStep with hEq
      have hMopOk : ∀ e ∈ evs, coreOpEventOk s e := by
        intro e hm
        cases mop with
        | mopExternalIO reqId σDst prim expr =>
          unfold execArtifactMicroOp at hMop; dsimp only at hMop
          obtain ⟨hG, hMop⟩ := ite_none_eq_some hMop
          cases hSc : s.mat.scopeState σDst <;>
            cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst <;>
            simp only [hSc, hLA] at hMop <;> try contradiction
          obtain ⟨_, hMop⟩ := ite_some_none_eq_some hMop
          injection hMop with hEvs; subst hEvs
          simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
          rcases hm with rfl | rfl
          · trivial
          · exact hG
        | mopDelegate spec =>
          unfold execArtifactMicroOp at hMop; dsimp only at hMop
          split at hMop <;> try contradiction
          rename_i delEvs extra hEx
          obtain ⟨_, hMop⟩ := ite_some_none_eq_some hMop
          injection hMop with hEvs; subst hEvs
          cases List.mem_cons.mp hm with
          | inl hH => subst hH; trivial
          | inr hT => exact execCoreOp_breq_fresh hEx e hT
        | mopWrite σDst _ _ =>
          unfold execArtifactMicroOp at hMop; dsimp only at hMop
          cases h1 : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst <;>
            cases h2 : s.mat.scopeState σDst <;>
            simp only [h1, h2] at hMop <;> try contradiction
          obtain ⟨_, hMop⟩ := ite_some_none_eq_some hMop
          injection hMop with hEvs; subst hEvs
          rcases List.mem_cons.mp hm with rfl | hTl
          · trivial
          · rcases List.mem_cons.mp hTl with rfl | hW
            · trivial
            · obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, hEqW⟩ := mem_emitWatchEventsForWrite hW
              subst hEqW; trivial
        | mopManagePolicy σ patch =>
          unfold execArtifactMicroOp at hMop; dsimp only at hMop
          cases patch <;> dsimp only at hMop <;> try contradiction
          all_goals
            cases h1 : s.mat.scopeState σ <;>
              cases h2 : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ <;>
              simp only [h1, h2] at hMop <;> try contradiction
            obtain ⟨_, hMop⟩ := ite_some_none_eq_some hMop
            injection hMop with hEvs; subst hEvs
            simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
            rcases hm with rfl | rfl <;> trivial
        | _ =>
          revert e hm
          unfold execArtifactMicroOp at hMop; dsimp only at hMop
          repeat' ((try dsimp only at hMop); split at hMop)
          all_goals
            simp only [reduceCtorEq, Option.some.injEq] at hMop
            try (rw [← hMop]; simp [coreOpEventOk])
      refine ⟨evs, hEq.symm, ?_, ?_, ?_⟩
      · intro s0 σ0 sst0 hm; exfalso; exact (execArtifactMicroOp_nonInit hMop _ hm).2.1 s0 σ0 sst0 rfl
      · intro s0 ch hm; exfalso; exact hMopOk (.evAuthReq s0 ch) hm
      · intro s0 σ0 reqNew hm; exact hMopOk (.evScopeBoundaryReq s0 σ0 reqNew) hm
  | lblBoundary bev =>
    cases bev with
    | clockTick bseal tNew =>
      dsimp only at hStep
      obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
      injection hStep with hEq
      exact ⟨_, hEq.symm, fun _ _ _ h => by simp at h, fun _ _ h => by simp at h, fun _ _ _ h => by simp at h⟩
    | boundaryObs bseal reqId prim outcome =>
      dsimp only at hStep
      obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
      cases hPA : mapLookup reqId (s.mat.bnd s.cfg).pendingAuth with
      | some ch =>
        rw [hPA] at hStep; dsimp only at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases outcome with
        | dataResult _ => simp at hStep
        | authFailed =>
          dsimp only at hStep; injection hStep with hEq
          exact ⟨_, hEq.symm, fun _ _ _ h => by simp at h, fun _ _ h => by simp at h, fun _ _ _ h => by simp at h⟩
        | authVerified _ _ _ _ =>
          dsimp only at hStep; obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
          injection hStep with hEq
          exact ⟨_, hEq.symm, fun _ _ _ h => by simp at h, fun _ _ h => by simp at h, fun _ _ _ h => by simp at h⟩
      | none =>
        rw [hPA] at hStep; dsimp only at hStep
        cases hSR : s.mat.findScopeBoundaryReq reqId with
        | none => simp [hSR] at hStep
        | some triple =>
          rcases triple with ⟨ℓDst, σDst, sreq⟩
          simp only [hSR] at hStep
          obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
          cases outcome <;> cases hSc : s.mat.scopeState σDst <;>
            simp only [hSc] at hStep <;> try contradiction
          injection hStep with hEq
          exact ⟨_, hEq.symm, fun _ _ _ h => by simp at h, fun _ _ h => by simp at h, fun _ _ _ h => by simp at h⟩

private theorem fold_events_preserves_scope_consumed_and_fulfilled
    (cfg : Config) (M : MatState) (evs : List CommittedEvent)
    {ℓ : LogId} {σ : ScopeId} {sst : ScopeLocalState}
    (hNoInit : ∀ e ∈ evs, ∀ s0 sst0, e ≠ .evInitScope s0 σ sst0)
    (hLook : mapLookup σ (localAt cfg M ℓ).scopes = some sst) :
    ∃ sst', mapLookup σ (localAt cfg ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M) ℓ).scopes = some sst' ∧
      (∀ w ∈ sst.consumedWatchIds, w ∈ sst'.consumedWatchIds) ∧
      (∀ r req,
        (∀ e ∈ evs, ∀ s0 σ0 reqNew, e = .evScopeBoundaryReq s0 σ0 reqNew → r ≠ reqNew.reqId) →
        mapLookup r sst.boundaryReqs = some req → req.fulfilled = true →
        ∃ req', mapLookup r sst'.boundaryReqs = some req' ∧ req'.fulfilled = true) := by
  induction evs generalizing M sst with
  | nil =>
    exact ⟨sst, hLook, fun _ hw => hw, fun _ req _ hr hf => ⟨req, hr, hf⟩⟩
  | cons ev rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    have h1 := applyLocal_preserves_scope_consumed_and_fulfilled cfg ℓ (localAt cfg M ℓ) ev
      (hNoInit ev (List.Mem.head rest)) hLook
    obtain ⟨sst1, hLook1, hC1, hB1⟩ := h1
    have hLook1G : mapLookup σ (localAt cfg (applyGlobal cfg M (eventStream ev, ev)) ℓ).scopes = some sst1 := by
      rw [localAt_applyGlobal_any]; exact hLook1
    obtain ⟨sst2, hLook2, hC2, hB2⟩ :=
      ih (applyGlobal cfg M (eventStream ev, ev))
        (fun e he => hNoInit e (List.Mem.tail _ he)) hLook1G
    refine ⟨sst2, hLook2, fun w hw => hC2 w (hC1 w hw), ?_⟩
    intro r req hNeAll hr hf
    obtain ⟨req1, hr1, hf1⟩ := hB1 r req (hNeAll ev (List.Mem.head rest)) hr hf
    exact hB2 r req1 (fun e he => hNeAll e (List.Mem.tail _ he)) hr1 hf1

private theorem step_preserves_consumed_and_fulfilled {s s' : State} {lbl : Label}
    (hP : MatPlacementWF s.cfg s.mat)
    (hStep : step s lbl = some s')
    {σ : ScopeId} {sst : ScopeLocalState}
    (hSc : s.mat.scopeState σ = some sst) :
    ∃ sst', s'.mat.scopeState σ = some sst' ∧
      (∀ w ∈ sst.consumedWatchIds, w ∈ sst'.consumedWatchIds) ∧
      (∀ r req,
        s.mat.reqIdUsed s.cfg r = true →
        mapLookup r sst.boundaryReqs = some req → req.fulfilled = true →
        ∃ req', mapLookup r sst'.boundaryReqs = some req' ∧ req'.fulfilled = true) := by
  have hP' : MatPlacementWF s.cfg s'.mat := by
    have h := step_preserves_placement hP hStep
    rw [step_preserves_cfg hStep] at h; exact h
  obtain ⟨ℓ, st, hL, hS⟩ := (ext_scopeState_some_iff hP σ sst).mp hSc
  have hAct : σ ∈ s.mat.activeScopes := (activeScopes_iff_lookup hP σ).mpr ⟨ℓ, st, sst, hL, hS⟩
  have hLoc0 : mapLookup σ (localAt s.cfg s.mat ℓ).scopes = some sst := by
    rw [localAt_scopes_eq hP ℓ σ, hL]; exact hS
  obtain ⟨evs, hCommit, hInitFresh, _, hBreqFresh⟩ := step_commitEvents_props hStep
  have hNoInit : ∀ e ∈ evs, ∀ s0 sst0, e ≠ .evInitScope s0 σ sst0 := by
    intro e he s0 sst0 hEq; subst hEq
    exact hInitFresh s0 σ sst0 he hAct
  obtain ⟨sst', hLoc', hC, hB⟩ :=
    fold_events_preserves_scope_consumed_and_fulfilled s.cfg s.mat evs hNoInit hLoc0
  have hLoc'S : mapLookup σ (localAt s.cfg s'.mat ℓ).scopes = some sst' := by
    rw [hCommit]; exact hLoc'
  rw [localAt_scopes_eq hP' ℓ σ] at hLoc'S
  cases hL' : mapLookup ℓ s'.mat.streams with
  | none => rw [hL'] at hLoc'S; cases hLoc'S
  | some st' =>
    rw [hL'] at hLoc'S
    have hSc' : s'.mat.scopeState σ = some sst' :=
      (ext_scopeState_some_iff hP' σ sst').mpr ⟨ℓ, st', hL', hLoc'S⟩
    refine ⟨sst', hSc', hC, ?_⟩
    intro r req hUsed hr hf
    apply hB r req _ hr hf
    intro e he s0 σ0 reqNew hEq hREq
    subst hEq hREq
    have hUnused := hBreqFresh s0 σ0 reqNew he
    rw [hUsed] at hUnused; cases hUnused

private theorem Steps_preserves_consumedWatchId {s s' : State} {trace : List Label}
    (hP : MatPlacementWF s.cfg s.mat) (hSteps : Steps s trace s')
    {σ : ScopeId} {sst : ScopeLocalState} {evId : WatchId}
    (hSc : s.mat.scopeState σ = some sst) (hMem : evId ∈ sst.consumedWatchIds) :
    ∃ sst', s'.mat.scopeState σ = some sst' ∧ evId ∈ sst'.consumedWatchIds := by
  induction hSteps generalizing sst with
  | nil _ => exact ⟨sst, hSc, hMem⟩
  | @cons s0 s1 s2 lbl rest hStep _ ih =>
    have hP1 : MatPlacementWF s1.cfg s1.mat := step_preserves_placement hP hStep
    obtain ⟨sst1, hSc1, hC1, _⟩ := step_preserves_consumed_and_fulfilled hP hStep hSc
    exact ih hP1 hSc1 (hC1 evId hMem)

private theorem reactiveStep_marks_consumedWatchId {s0 s1 : State}
    {evId : WatchId} {a : AgentId} {chainAct : List DelegationId}
    {sess : AgentProof} {rop : CoreOp}
    (hP0 : MatPlacementWF s0.cfg s0.mat)
    (hStep : step s0 (.lblReactive evId a chainAct sess rop) = some s1) :
    ∃ sst1, s1.mat.scopeState evId.srcScope = some sst1 ∧ evId ∈ sst1.consumedWatchIds := by
  have hP1 : MatPlacementWF s0.cfg s1.mat := by
    have h := step_preserves_placement hP0 hStep
    rw [step_preserves_cfg hStep] at h; exact h
  unfold step at hStep; dsimp only at hStep
  obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
  cases hStA : mapLookup (agentLog a) s0.mat.streams <;>
    cases hWE : s0.mat.findWatchEvent evId <;>
    simp only [hStA, hWE] at hStep <;> try contradiction
  rename_i stAg triple; rcases triple with ⟨ℓSrc, σSrc, wev⟩
  cases hAst : mapLookup a stAg.agents <;>
    cases hSS : s0.mat.scopeState σSrc <;>
    simp only [hAst, hSS] at hStep <;> try contradiction
  rename_i ast sstSrc
  obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
  cases hEC : evalChain s0.cfg s0.mat (.agent a) wev.watchChain σSrc <;>
    cases hCR : checkScopeRead s0.cfg s0.mat (.agent a) (some wev.watchChain) σSrc <;>
    simp only [hEC, hCR] at hStep <;> try contradiction
  rename_i wTriple _; rcases wTriple with ⟨pWatch, _, _⟩
  obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
  obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
  cases hLcs : collectActiveLinkCores s0.cfg s0.mat chainAct <;>
    cases hEx : execCoreOp s0 (.agent a) pWatch (some chainAct)
      (chainRootCapFn s0.cfg s0.mat a pWatch chainAct)
      false none (reactiveTaintOpt sstSrc σSrc) (.reactive wev.hopsRem) rop <;>
    simp only [hLcs, hEx] at hStep <;> try contradiction
  rename_i lcs pair; rcases pair with ⟨opEvs, extra⟩
  obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
  injection hStep with hEq; subst hEq
  -- From `findWatchEvent`: `σSrc = evId.srcScope` and `ℓSrc = sstSrc.homeLog`
  have hWEProps : σSrc = evId.srcScope ∧ ℓSrc = sstSrc.homeLog := by
    unfold MatState.findWatchEvent at hWE
    cases hS0 : s0.mat.scopeState evId.srcScope with
    | none => rw [hS0] at hWE; simp at hWE
    | some sst0 =>
      rw [hS0] at hWE; dsimp only at hWE
      cases hW0 : mapLookup evId sst0.watchEvents with
      | none => rw [hW0] at hWE; simp at hWE
      | some _ =>
        rw [hW0] at hWE; injection hWE with hT
        injection hT with hL hP2; injection hP2 with hSig _
        have hSigSym := hSig.symm
        subst hSigSym
        rw [hS0] at hSS; injection hSS with hSstEq; subst hSstEq
        exact ⟨rfl, hL.symm⟩
  rcases hWEProps with ⟨rfl, rfl⟩
  obtain ⟨ℓ, st, hL, hS⟩ := (ext_scopeState_some_iff hP0 evId.srcScope sstSrc).mp hSS
  have hHomeEq : sstSrc.homeLog = ℓ := hP0.scopeHome ℓ st evId.srcScope sstSrc hL hS
  subst hHomeEq
  have hLoc0 : mapLookup evId.srcScope (localAt s0.cfg s0.mat sstSrc.homeLog).scopes = some sstSrc := by
    rw [localAt_scopes_eq hP0 sstSrc.homeLog evId.srcScope, hL]; exact hS
  let ev1 := CommittedEvent.evIncAgentNonce (agentLog a) a
  let ev2 := CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extra)
  let ev3 := CommittedEvent.evWatchConsumed sstSrc.homeLog evId.srcScope evId
  let tailEvs := lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id) ++ opEvs
  have hEvsEq : ([ev1, ev2, ev3] ++
      lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id) ++ opEvs) =
      ev1 :: ev2 :: ev3 :: tailEvs := by simp [tailEvs]
  let M1 := applyGlobal s0.cfg s0.mat (eventStream ev1, ev1)
  have hLoc1 : mapLookup evId.srcScope (localAt s0.cfg M1 sstSrc.homeLog).scopes = some sstSrc := by
    dsimp only [M1]
    rw [localAt_applyGlobal_any]
    dsimp only [ev1]; unfold applyLocal; dsimp only [eventStream]
    by_cases hB : (agentLog a != sstSrc.homeLog) = true
    · simp [hB, hLoc0]
    · have hBF := Bool.eq_false_iff.mpr hB
      simp only [hBF, Bool.false_eq_true, ↓reduceIte]
      cases mapLookup a (localAt s0.cfg s0.mat sstSrc.homeLog).agents <;> exact hLoc0
  let M2 := applyGlobal s0.cfg M1 (eventStream ev2, ev2)
  have hLoc2 : mapLookup evId.srcScope (localAt s0.cfg M2 sstSrc.homeLog).scopes = some sstSrc := by
    dsimp only [M2]
    rw [localAt_applyGlobal_any]
    dsimp only [ev2]; unfold applyLocal; dsimp only [eventStream]
    by_cases hB : (agentLog a != sstSrc.homeLog) = true
    · simp [hB, hLoc1]
    · have hBF := Bool.eq_false_iff.mpr hB
      simp only [hBF, Bool.false_eq_true, ↓reduceIte]
      cases mapLookup a (localAt s0.cfg M1 sstSrc.homeLog).agents <;> exact hLoc1
  let M3 := applyGlobal s0.cfg M2 (eventStream ev3, ev3)
  have hLoc3 : ∃ sst3,
      mapLookup evId.srcScope (localAt s0.cfg M3 sstSrc.homeLog).scopes = some sst3 ∧
      evId ∈ sst3.consumedWatchIds := by
    dsimp only [M3]
    rw [localAt_applyGlobal_any]
    dsimp only [ev3]; unfold applyLocal; dsimp only [eventStream]
    simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte, hLoc2]
    refine ⟨_, mapLookup_set_self evId.srcScope _ _, ?_⟩
    exact (mem_setInsert evId evId _).mpr (Or.inl rfl)
  obtain ⟨sst3, hL3, hMem3⟩ := hLoc3
  have hSrcActive : evId.srcScope ∈ s0.mat.activeScopes :=
    (activeScopes_iff_lookup hP0 evId.srcScope).mpr ⟨sstSrc.homeLog, st, sstSrc, hL, hS⟩
  have hTailNoInit : ∀ e ∈ tailEvs, ∀ s_0 sst_0, e ≠ .evInitScope s_0 evId.srcScope sst_0 := by
    intro e he s_0 sst_0 hEqE
    cases List.mem_append.mp he with
    | inl hTr =>
      rw [List.mem_map] at hTr; obtain ⟨_, _, rfl⟩ := hTr; cases hEqE
    | inr hOp =>
      cases execCoreOp_events_characterization hEx with
      | inl hNI => exact (hNI e hOp).2.1 s_0 evId.srcScope sst_0 hEqE
      | inr hCr =>
        obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, hFP, hFE, hFI, hEvsCr⟩ := hCr
        rw [hEvsCr, hEqE] at hOp
        simp only [List.mem_cons, List.not_mem_nil, or_false] at hOp
        rcases hOp with h0 | h1 | h2 | h3
        · cases h0
        · injection h1 with _ hSig _; rw [hSig] at hSrcActive; exact hFP hSrcActive
        · injection h2 with _ hSig _; rw [hSig] at hSrcActive; exact hFE hSrcActive
        · injection h3 with _ hSig _; rw [hSig] at hSrcActive; exact hFI hSrcActive
  obtain ⟨sst1, hLocEnd, hCEnd, _⟩ :=
    fold_events_preserves_scope_consumed_and_fulfilled s0.cfg M3 tailEvs hTailNoInit hL3
  have hMatEnd : (commitEvents s0 ([ev1, ev2, ev3] ++
      lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id) ++ opEvs)).mat =
      (tailEvs.map (fun e => (eventStream e, e))).foldl (applyGlobal s0.cfg) M3 := by
    unfold commitEvents; dsimp only
    rw [hEvsEq]
    simp only [List.map_cons, List.foldl_cons, M3, M2, M1]
  have hLocS1 : mapLookup evId.srcScope (localAt s0.cfg (commitEvents s0 ([ev1, ev2, ev3] ++
      lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id) ++ opEvs)).mat sstSrc.homeLog).scopes = some sst1 := by
    rw [hMatEnd]; exact hLocEnd
  rw [localAt_scopes_eq hP1 sstSrc.homeLog evId.srcScope] at hLocS1
  cases hLS1 : mapLookup sstSrc.homeLog (commitEvents s0 ([ev1, ev2, ev3] ++
      lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id) ++ opEvs)).mat.streams with
  | none => rw [hLS1] at hLocS1; cases hLocS1
  | some st1 =>
    rw [hLS1] at hLocS1
    exact ⟨sst1, (ext_scopeState_some_iff hP1 evId.srcScope sst1).mpr ⟨sstSrc.homeLog, st1, hLS1, hLocS1⟩, hCEnd evId hMem3⟩

/- @tracks M35 -> [C1, C2, C3, P6, P8, P11, P20, P21, P27, P28, P29] -/
theorem Safe_PermanentWatchSingleConsumption
    {cfg : Config} {s0 s1 s2 : State} {trace : List Label}
    {evId : WatchId} {a1 a2 : AgentId} {chain1 chain2 : List DelegationId}
    {sess1 sess2 : AgentProof} {rop1 rop2 : CoreOp}
    (hReach0 : Reachable cfg s0)
    (hReact1 : step s0 (.lblReactive evId a1 chain1 sess1 rop1) = some s1)
    (hSteps : Steps s1 trace s2) :
    step s2 (.lblReactive evId a2 chain2 sess2 rop2) = none := by
  have hP0 : MatPlacementWF s0.cfg s0.mat := (reachable_placement_and_WF hReach0).2.1
  have hP1 : MatPlacementWF s1.cfg s1.mat := step_preserves_placement hP0 hReact1
  obtain ⟨sst1, hSc1, hCons1⟩ := reactiveStep_marks_consumedWatchId hP0 hReact1
  obtain ⟨sst2, hSc2, hCons2⟩ := Steps_preserves_consumedWatchId hP1 hSteps hSc1 hCons1
  unfold step; dsimp only
  cases verifyAgentAuth s2.cfg s2.mat a2 sess2
      (.msgAgentReactive a2
        (match s2.mat.agentState s2.cfg a2 with | some ast => ast.agentNonce | none => 0)
        evId chain2 rop2) with
  | false => rfl
  | true =>
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    cases mapLookup (agentLog a2) s2.mat.streams with
    | none => rfl
    | some stAg =>
      unfold MatState.findWatchEvent
      rw [hSc2]; dsimp only
      cases mapLookup evId sst2.watchEvents with
      | none => rfl
      | some wev =>
        dsimp only
        cases mapLookup a2 stAg.agents with
        | none => rfl
        | some _ =>
          rw [hSc2]; dsimp only
          simp [hCons2]

end Softland
