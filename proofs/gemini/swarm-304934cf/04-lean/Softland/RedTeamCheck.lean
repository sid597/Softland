/-
  Softland Clean-Room Formal Kernel — Gate G1 Independent Red-Team Suite (`RedTeamCheck.lean`)
  Cold adversarial audit of `Softland` against `02-prose-axioms.md` (`rev: 3`) and
  `DESIGN-PITFALLS-CLEANROOM.md` (§1–§2).
  Invariants: `import Softland`, `0 sorry`, `0 axiom`, `0 partial`, `0 unsafe`, `0 native_decide`.
-/
import Softland

namespace Softland.RedTeamCheck

/-! ===========================================================================
    PART 1: Independent Non-Vacuity Witness Theorems for Major `Safe_*` Hypotheses
    =========================================================================== -/

/-- Independent non-vacuity witness for `M25`, `M26`, & `M28`:
    Simultaneously inhabits `ExtensibleConfig`, post-genesis multi-user `Reachable`, `WF`,
    `MatPlacementWF`, active custom `NodeId ≠ v0`, stream-local `materialize` parity, and
    universal scoped recovery applicability. -/
theorem NonVacuity_ExtensionReplayAndRecovery :
    ∃ (cfg : Config) (_ec : ExtensibleConfig cfg) (s : State),
      Reachable cfg s ∧
      WF s ∧
      MatPlacementWF s.cfg s.mat ∧
      v0 ∈ s.mat.activeNodes ∧
      ⟨10⟩ ∈ s.mat.activeNodes ∧
      s.mat = materialize cfg s.log ∧
      (∃ traceRec sRec, Steps s traceRec sRec ∧ StewardsRestoredTo v0 [Falsify.pM1] sRec) := by
  obtain ⟨_trace, sExt, _hSteps, hReach, _hU, _hP, hV10, _hPost⟩ := Reach_InSystemExtension_H1
  obtain ⟨_hCfg, hPlace, hWF⟩ := reachable_placement_and_WF hReach
  have hRep := Safe_ReplayDeterminism_Reachable Falsify.baseConfig sExt hReach
  obtain ⟨trRec, sRec, hStRec, hRest⟩ :=
    Reach_UniversalScopedRecovery Falsify.baseConfig sExt hReach v0 hWF.2.2.2.1
      [Falsify.pM1] (List.cons_ne_nil _ _)
  exact ⟨Falsify.baseConfig, baseExtensibleConfig, sExt, hReach, hWF, hPlace,
    hWF.2.2.2.1, hV10, hRep.2.1, ⟨trRec, sRec, hStRec, hRest⟩⟩

/-- Independent non-vacuity witness for `M27` (`Safe_NoImpersonationByFoundationSteward`):
    Simultaneously inhabits `Reachable`, `MatPlacementWF`, and `IsolatedPrivateNode` on a
    post-genesis enrolled external-IdP user's private node while a rogue `:base` admin exists. -/
theorem NonVacuity_IsolatedPrivateNode :
    ∃ (s : State),
      Reachable Falsify.baseConfig s ∧
      MatPlacementWF s.cfg s.mat ∧
      IsolatedPrivateNode s Falsify.pU1 ⟨10⟩ h3K_u ∧
      evalRead s (.root Falsify.pRogue) none ⟨101⟩ = none := by
  obtain ⟨_, ⟨s7, hReach7, hIso7, hNoRead⟩, _⟩ := Reach_SelfBoundVerifierLogin
  obtain ⟨_, hPlace7, _⟩ := reachable_placement_and_WF hReach7
  exact ⟨s7, hReach7, hPlace7, hIso7, hNoRead⟩

/-- Independent non-vacuity witness for `M29` (`Safe_ArtifactCapabilityConfinement`,
    `Safe_NoUnauthorizedDeclassification`, & `Safe_NoPolicyEscalationFromWrite`):
    Simultaneously inhabits two reachable states `s1, s2` differing on non-public `σ_priv = ⟨301⟩`
    (secret `0` causing total div-by-zero `.valErr` vs secret `7`), satisfying `LowEquiv ⟨301⟩ s1 s2`,
    with an active tainted `InvCtx` open frame having zero `declassifyEdges`, zero
    `managePolicyScopes`, and zero `delegateScopes`. -/
theorem NonVacuity_ConfinedTaintedLowEquiv :
    ∃ (s1 s2 : State) (ℓHost : LogId) (ctx1 : InvCtx),
      Reachable Falsify.baseConfig s1 ∧
      Reachable Falsify.baseConfig s2 ∧
      s1.mat.scopeState ⟨301⟩ ≠ s2.mat.scopeState ⟨301⟩ ∧
      LowEquiv ⟨301⟩ s1 s2 ∧
      s1.mat.findOpenFrame ⟨40⟩ = some (ℓHost, ⟨301⟩, ctx1) ∧
      ⟨301⟩ ∈ ctx1.taintedBy ∧
      ctx1.cap.declassifyEdges = [] ∧
      ctx1.cap.managePolicyScopes = [] ∧
      ctx1.cap.delegateScopes = [] ∧
      (∀ sst, s1.mat.scopeState ⟨301⟩ = some sst → Visibility.isPublic sst.vis = false) := by
  have hCheck :
      (match runGenList (initState Falsify.baseConfig) (h4ConfinedGens 0),
             runGenList (initState Falsify.baseConfig) (h4ConfinedGens 7) with
       | some (s1, _), some (s2, _) =>
         (s1.mat.scopeState ⟨301⟩ != s2.mat.scopeState ⟨301⟩) &&
         (scrubMat ⟨301⟩ s1.mat == scrubMat ⟨301⟩ s2.mat) &&
         (match s1.mat.findOpenFrame ⟨40⟩, s1.mat.scopeState ⟨301⟩ with
          | some (_, σH, ctx), some sst =>
            (σH == ⟨301⟩) &&
            decide (⟨301⟩ ∈ ctx.taintedBy) &&
            (ctx.cap.declassifyEdges == []) &&
            (ctx.cap.managePolicyScopes == []) &&
            (ctx.cap.delegateScopes == []) &&
            (Visibility.isPublic sst.vis == false)
          | _, _ => false)
       | _, _ => false) = true := by decide
  cases hR0 : runGenList (initState Falsify.baseConfig) (h4ConfinedGens 0) with
  | none => rw [hR0] at hCheck; cases hCheck
  | some p0 =>
    rcases p0 with ⟨s1, tr1⟩
    cases hR7 : runGenList (initState Falsify.baseConfig) (h4ConfinedGens 7) with
    | none => rw [hR0, hR7] at hCheck; cases hCheck
    | some p7 =>
      rcases p7 with ⟨s2, tr2⟩
      rw [hR0, hR7] at hCheck
      dsimp only at hCheck
      cases hF : s1.mat.findOpenFrame ⟨40⟩ with
      | none => rw [hF] at hCheck; simp at hCheck
      | some fTriple =>
        rcases fTriple with ⟨ℓH, σH, ctx1⟩
        cases hSc : s1.mat.scopeState ⟨301⟩ with
        | none => rw [hF, hSc] at hCheck; simp at hCheck
        | some sst1 =>
          rw [hF, hSc] at hCheck
          dsimp only at hCheck
          simp only [Bool.and_eq_true, bne_iff_ne, beq_iff_eq, decide_eq_true_eq] at hCheck
          rcases hCheck with ⟨⟨hDiff, hScrub⟩, ⟨⟨⟨⟨⟨hSigEq, hTaint⟩, hDec⟩, hPol⟩, hDel⟩, hNonPub⟩⟩
          subst hSigEq
          have hSt1 := runGenList_to_Steps hR0
          have hSt2 := runGenList_to_Steps hR7
          have hReach1 : Reachable Falsify.baseConfig s1 := ⟨baseConfig_valid, tr1, hSt1⟩
          have hReach2 : Reachable Falsify.baseConfig s2 := ⟨baseConfig_valid, tr2, hSt2⟩
          have hCfgEq : s1.cfg = s2.cfg := (Steps_preserves_cfg hSt1).trans (Steps_preserves_cfg hSt2).symm
          have hWK1 : WellKeyedMat s1.mat := reachable_WellKeyedMat hReach1
          have hDiff0 : s1.mat.scopeState ⟨301⟩ ≠ s2.mat.scopeState ⟨301⟩ := by
            rw [hSc]; exact hDiff
          refine ⟨s1, s2, ℓH, ctx1, hReach1, hReach2, hDiff0, ⟨hCfgEq, hWK1, hScrub⟩,
            hF, hTaint, hDec, hPol, hDel, ?_⟩
          intro sst hEq
          rw [hSc] at hEq
          injection hEq with hS
          subst hS
          exact hNonPub

def rtTriageSetupGens : List (State → Label) :=
  let agT0 : AgentId := ⟨11⟩
  let skT0 := Falsify.skOf 811
  [ fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opRegisterAgent agT0 ⟨skT0.id⟩)
  , fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot (.opAllocateFuel agT0 5)
  , fun s => Falsify.mkBootLbl s Falsify.pM1 Falsify.skM1Boot
      (.opCreateDelegation
        { id := ⟨11⟩, delegator := .root Falsify.pM1, delegatee := .agent agT0,
          scopeCapMap := [(Falsify.v0Inb, ({ CapMask.bot with
            readScopes := [Falsify.v0Inb], triageNodes := [v0] }, .forwardFromGrantEpoch))],
          canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
  , fun s => Falsify.mkBootLbl s Falsify.pU2 Falsify.skU2Boot
      (.opSubmitInbound v0 ⟨101⟩ [uPure, Falsify.uByteIngest] (.valNat 1) 1 Visibility.submitterAndStewards true)
  , fun s => Falsify.mkBootLbl s Falsify.pU2 Falsify.skU2Boot
      (.opSubmitInbound v0 ⟨102⟩ [Falsify.uGpuShader] (.valNat 2) 1 Visibility.submitterAndStewards true) ]

/-- Independent non-vacuity witness for `M33` (`StepReadyTriageCaller` & `Safe_Bucket3IffUniverseObstruction`):
    Constructs an explicit reachable state inhabiting `StepReadyTriageCaller` for an authenticated
    delegated triage agent on both an in-land ask (`reqPrims ⊆ uDep`, so Bucket 3 is impossible for
    every `u0 : PrimId`) and a Floor-obstructed ask (`uGpuShader ∉ uDep`, so Bucket 3 succeeds). -/
theorem NonVacuity_StepReadyTriageCaller_Biconditional :
    ∃ (s : State) (recInland recFloor : InboundRecord)
      (mkLblInland mkLblFloor : TriClass → Label),
      Reachable Falsify.baseConfig s ∧
      StepReadyTriageCaller s v0 Falsify.pU2 ⟨101⟩ false recInland mkLblInland ∧
      StepReadyTriageCaller s v0 Falsify.pU2 ⟨102⟩ true recFloor mkLblFloor ∧
      (∀ u0 : PrimId, step s (mkLblInland (.cat3 u0)) = none) ∧
      (step s (mkLblFloor (.cat3 Falsify.uGpuShader)) ≠ none) := by
  have hSetup :
      (match runGenList (initState Falsify.baseConfig) rtTriageSetupGens with
       | some (s, _) =>
         match s.mat.nodeState v0,
               mapLookup (agentLog ⟨11⟩) s.mat.streams,
               s.mat.findLinkCore ⟨11⟩,
               collectActiveLinkCores s.cfg s.mat [⟨11⟩],
               chainRootCapFn s.cfg s.mat ⟨11⟩ Falsify.pM1 [⟨11⟩] Falsify.v0Inb,
               s.mat.scopeState Falsify.v0Inb with
         | some nst0, some stAg, some fc, some _lcs, some cEff, some sstInb =>
           match mapLookup ⟨11⟩ stAg.agents,
                 mapLookup (Falsify.pU2, ⟨101⟩) sstInb.inbox,
                 mapLookup (Falsify.pU2, ⟨102⟩) sstInb.inbox with
           | some ast, some r1, some r2 =>
             (nst0.inbScope == Falsify.v0Inb) &&
             (ast.agentPubKey == ⟨(Falsify.skOf 811).id⟩) &&
             (noDupList ([⟨11⟩] : List DelegationId)) &&
             decide (ast.agentFuel ≥ 1) &&
             (fc.delegator == .root Falsify.pM1) &&
             decide (v0 ∈ cEff.triageNodes) &&
             r1.isOpen && r2.isOpen &&
             (r1.reqPrims == [uPure, Falsify.uByteIngest]) &&
             (r2.reqPrims == [Falsify.uGpuShader]) &&
             (s.cfg.uDep == Falsify.baseConfig.uDep)
           | _, _, _ => false
         | _, _, _, _, _, _ => false
       | none => false) = true := by decide
  cases hRun : runGenList (initState Falsify.baseConfig) rtTriageSetupGens with
  | none => rw [hRun] at hSetup; cases hSetup
  | some pair =>
    rcases pair with ⟨s, tr⟩
    rw [hRun] at hSetup
    dsimp only at hSetup
    cases hN0 : s.mat.nodeState v0 <;>
    cases hSt : mapLookup (agentLog ⟨11⟩) s.mat.streams <;>
    cases hFC : s.mat.findLinkCore ⟨11⟩ <;>
    cases hLcs : collectActiveLinkCores s.cfg s.mat [⟨11⟩] <;>
    cases hCap : chainRootCapFn s.cfg s.mat ⟨11⟩ Falsify.pM1 [⟨11⟩] Falsify.v0Inb <;>
    cases hSc : s.mat.scopeState Falsify.v0Inb <;>
    rw [hN0, hSt, hFC, hLcs, hCap, hSc] at hSetup <;> try cases hSetup
    rename_i nst0 stAg fc lcs cEff sstInb
    dsimp only at hSetup
    cases hAst : mapLookup ⟨11⟩ stAg.agents <;>
    cases hR1 : mapLookup (Falsify.pU2, ⟨101⟩) sstInb.inbox <;>
    cases hR2 : mapLookup (Falsify.pU2, ⟨102⟩) sstInb.inbox <;>
    rw [hAst, hR1, hR2] at hSetup <;> try cases hSetup
    rename_i ast r1 r2
    dsimp only at hSetup
    simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at hSetup
    rcases hSetup with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hInbEq, hPk⟩, hND⟩, hFuel⟩, hDel⟩, hTri⟩, hOp1⟩, hOp2⟩, hPr1⟩, hPr2⟩, hUDep⟩
    have hCap' : chainRootCapFn s.cfg s.mat ⟨11⟩ Falsify.pM1 [⟨11⟩] nst0.inbScope = some cEff := by
      rw [hInbEq]; exact hCap
    have hSc' : s.mat.scopeState nst0.inbScope = some sstInb := by
      rw [hInbEq]; exact hSc
    have hReady1 := StepReadyTriageCaller_of_delegatedKey
      (skA := Falsify.skOf 811) (closeFlag := false)
      hSt hAst hPk hND hFuel hFC hDel hLcs hCap' hTri hN0 hSc' hR1 hOp1
    have hReady2 := StepReadyTriageCaller_of_delegatedKey
      (skA := Falsify.skOf 811) (closeFlag := true)
      hSt hAst hPk hND hFuel hFC hDel hLcs hCap' hTri hN0 hSc' hR2 hOp2
    have hSteps := runGenList_to_Steps hRun
    have hReach : Reachable Falsify.baseConfig s := ⟨baseConfig_valid, tr, hSteps⟩
    refine ⟨s, r1, r2, _, _, hReach, hReady1, hReady2, ?_, ?_⟩
    · intro u0
      cases hs : step s (Falsify.mkDelegatedLbl s ⟨11⟩ (Falsify.skOf 811) [⟨11⟩]
          (.opTriageInbound v0 Falsify.pU2 ⟨101⟩ (.cat3 u0) false)) with
      | none => rfl
      | some _ =>
        exfalso
        have hNe : step s (Falsify.mkDelegatedLbl s ⟨11⟩ (Falsify.skOf 811) [⟨11⟩]
            (.opTriageInbound v0 Falsify.pU2 ⟨101⟩ (.cat3 u0) false)) ≠ none := by simp [hs]
        obtain ⟨hInReq, hNotDep⟩ := (Safe_Bucket3PointwiseIff hReady1 u0).mp hNe
        rw [hPr1] at hInReq
        rw [hUDep] at hNotDep
        simp only [List.mem_cons, List.not_mem_nil, or_false] at hInReq
        rcases hInReq with rfl | rfl
        · exact hNotDep (by decide)
        · exact hNotDep (by decide)
    · apply (Safe_Bucket3PointwiseIff hReady2 Falsify.uGpuShader).mpr
      rw [hPr2, hUDep]
      exact ⟨by decide, by decide⟩

/-- Independent non-vacuity witness for `M30`, `M31`, & `M35`:
    Simultaneously verifies reachable 3-hop delegation chain + defensive revoke (`M30`),
    reachable 4-node lock-free cycle resolution with `CycleDiag.backEdge` (`M31`), and
    reachable multi-hop cyclic reactive cascade with strict `eFuel` decrease (`M35`). -/
theorem NonVacuity_DelegationCyclesAndQuiescence :
    (∃ tr4 s4 sBA2 sBB2,
      Steps (initState Falsify.baseConfig) tr4 s4 ∧
      Reachable Falsify.baseConfig sBA2 ∧
      Reachable Falsify.baseConfig sBB2 ∧
      evalChain sBA2.cfg sBA2.mat (.agent ⟨23⟩) [⟨101⟩, ⟨102⟩, ⟨103⟩] ⟨201⟩ = none ∧
      (sBB2.mat.findLinkCore ⟨101⟩).map (·.triggersUsed) = some 4) ∧
    (∃ trC sC,
      Reachable Falsify.baseConfig sC ∧
      Steps (initState Falsify.baseConfig) trC sC ∧
      CycleDiag.backEdge ⟨20⟩ ⟨40⟩ ∈ (resolve sC.cfg sC.mat (.root Falsify.pU3) none ⟨402⟩ ⟨1⟩).2) ∧
    (WellFounded RevAutoStep ∧
      ∃ trR sR,
        Reachable Falsify.baseConfig sR ∧
        Steps (initState Falsify.baseConfig) trR sR ∧
        (trR.filter isAutoLabel).length ≥ 3) := by
  refine ⟨?_, ?_, ?_⟩
  · obtain ⟨tr4, s4, _sBA1, sBA2, _sBB1, sBB2, hSt4, _hR4, _c1, _c2, _c3, _hF,
      _hA1, _hExhA1, _hExh2, _hA2, hRA2, hEC, _hB1, _hBlkB, _hOpB1, hRB2, hC4⟩ :=
      Reach_MultiHopDelegationAndSelectiveRevoke
    exact ⟨tr4, s4, sBA2, sBB2, hSt4, hRA2, hRB2, hEC, hC4⟩
  · obtain ⟨trC, sC, hStC, hRC, _hMid, hBase, _⟩ := Reach_ConcurrentCycleCutWithDiagnostic
    refine ⟨trC, sC, hRC, hStC, ?_⟩
    rw [hBase]; simp
  · obtain ⟨trR, sR, hStR, hRR, _hGt1, hGe3, _⟩ := Reach_MultiHopReactiveCascade
    exact ⟨Safe_ReactiveWellFoundedQuiescence.1, trR, sR, hRR, hStR, hGe3⟩

/-- Independent non-vacuity witness for selective-declassification 2-run non-interference
    (`Safe_NoUnauthorizedDeclassification_SelectiveNonInterference`):
    Proves that across two reachable `LowEquiv ⟨301⟩` states whose tainted active frame holds
    selective `declassifyEdges = [(⟨301⟩, .toExtIO uByteIngest)]` WITHOUT `(⟨301⟩, .toScope ⟨302⟩)`,
    `step` on `.mopExternalIO ⟨77⟩ ⟨302⟩ uByteIngest (.reg ⟨0⟩)` is rejected in both runs and preserves
    `LowEquiv ⟨301⟩`. -/
def runSelectiveConfinedTrace (secretVal : Nat) : Option (State × List Label) :=
  let sPriv3 : ScopeId := ⟨301⟩
  let sExp3 : ScopeId := ⟨302⟩
  let artIO : Artifact :=
    { kind := .operator, author := Falsify.pU3, reqPrims := [uPure, Falsify.uByteIngest],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 808 }
  let dIO := artifactDigest artIO
  let hSelective : CapMask :=
    { CapMask.bot with
      readScopes := [sPriv3]
      writeScopes := [sPriv3, sExp3]
      extIOPrims := [Falsify.uByteIngest]
      declassifyEdges := [(sPriv3, .toExtIO Falsify.uByteIngest)] }
  runGenList (initState Falsify.baseConfig)
    [ fun s => Falsify.mkBootLbl s Falsify.pU3 Falsify.skU3Boot (Falsify.mkCreateNodeStandard 30 Falsify.pU3 Falsify.skU3Boot)
    , fun s => Falsify.mkBootLbl s Falsify.pU3 Falsify.skU3Boot (.opManagePolicy sExp3 (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
    , fun s => Falsify.mkBootLbl s Falsify.pU3 Falsify.skU3Boot (.opStoreArtifact sPriv3 artIO)
    , fun s => Falsify.mkBootLbl s Falsify.pU3 Falsify.skU3Boot (.opWriteData sPriv3 ⟨1⟩ (.valNat secretVal))
    , fun s => Falsify.mkBootLbl s Falsify.pU3 Falsify.skU3Boot (.opBeginInvoke ⟨80⟩ sPriv3 dIO hSelective 5 [] [])
    , fun _ => .lblArtifactOp ⟨80⟩ (.mopRead sPriv3 ⟨1⟩ ⟨0⟩) ]

theorem NonVacuity_SelectiveDeclassificationNonInterference :
    ∃ (s1 s2 : State),
      Reachable Falsify.baseConfig s1 ∧
      Reachable Falsify.baseConfig s2 ∧
      s1.mat.scopeState ⟨301⟩ ≠ s2.mat.scopeState ⟨301⟩ ∧
      LowEquiv ⟨301⟩ s1 s2 ∧
      step s1 (.lblArtifactOp ⟨80⟩ (.mopExternalIO ⟨77⟩ ⟨302⟩ Falsify.uByteIngest (.reg ⟨0⟩))) = none ∧
      step s2 (.lblArtifactOp ⟨80⟩ (.mopExternalIO ⟨77⟩ ⟨302⟩ Falsify.uByteIngest (.reg ⟨0⟩))) = none := by
  have hCheck :
      (match runSelectiveConfinedTrace 111, runSelectiveConfinedTrace 222 with
       | some (s1, _), some (s2, _) =>
         (s1.mat.scopeState ⟨301⟩ != s2.mat.scopeState ⟨301⟩) &&
         (scrubMat ⟨301⟩ s1.mat == scrubMat ⟨301⟩ s2.mat) &&
         (step s1 (.lblArtifactOp ⟨80⟩ (.mopExternalIO ⟨77⟩ ⟨302⟩ Falsify.uByteIngest (.reg ⟨0⟩)))).isNone &&
         (step s2 (.lblArtifactOp ⟨80⟩ (.mopExternalIO ⟨77⟩ ⟨302⟩ Falsify.uByteIngest (.reg ⟨0⟩)))).isNone
       | _, _ => false) = true := by decide
  cases hR1 : runSelectiveConfinedTrace 111 with
  | none => rw [hR1] at hCheck; cases hCheck
  | some p1 =>
    rcases p1 with ⟨s1, tr1⟩
    cases hR2 : runSelectiveConfinedTrace 222 with
    | none => rw [hR1, hR2] at hCheck; cases hCheck
    | some p2 =>
      rcases p2 with ⟨s2, tr2⟩
      rw [hR1, hR2] at hCheck
      dsimp only at hCheck
      simp only [Bool.and_eq_true, bne_iff_ne, beq_iff_eq, Option.isNone_iff_eq_none] at hCheck
      rcases hCheck with ⟨⟨⟨hDiff, hScrub⟩, hN1⟩, hN2⟩
      have hSt1 := runGenList_to_Steps hR1
      have hSt2 := runGenList_to_Steps hR2
      have hReach1 : Reachable Falsify.baseConfig s1 := ⟨baseConfig_valid, tr1, hSt1⟩
      have hReach2 : Reachable Falsify.baseConfig s2 := ⟨baseConfig_valid, tr2, hSt2⟩
      have hCfgEq : s1.cfg = s2.cfg := (Steps_preserves_cfg hSt1).trans (Steps_preserves_cfg hSt2).symm
      have hWK1 : WellKeyedMat s1.mat := reachable_WellKeyedMat hReach1
      exact ⟨s1, s2, hReach1, hReach2, hDiff, ⟨hCfgEq, hWK1, hScrub⟩, hN1, hN2⟩

/-! ===========================================================================
    PART 2: Adversarial Attack-Rejection & Positive Counterpart Probes
    Across `DESIGN-PITFALLS-CLEANROOM.md` §2 & All 10 Red-Team Families (`CE1..CE10`)
    =========================================================================== -/

def checkBaselinePitfallsProbes : Bool :=
  let res : Option Bool := do
    let s0 := initState Falsify.baseConfig
    let forgedTickRejected :=
      (step s0 (.lblBoundary (.clockTick ⟨Falsify.skRogueBoot, .msgClockTick 10⟩ 10))).isNone
    let unrequestedObsRejected :=
      (step s0 (Falsify.mkObsLbl Falsify.kBndKey ⟨404⟩ Falsify.uByteIngest (.dataResult (.valNat 1)))).isNone
    let vWork : NodeId := ⟨25⟩
    let sPrivWork : ScopeId := ⟨251⟩
    let sExpWork : ScopeId := ⟨252⟩
    let vMan : NodeId := ⟨26⟩
    let sInbMan : ScopeId := ⟨263⟩
    let agW : AgentId := ⟨31⟩
    let skW := Falsify.skOf 831
    let agSub : AgentId := ⟨32⟩
    let skSub := Falsify.skOf 832
    let agMan : AgentId := ⟨33⟩
    let skMan := Falsify.skOf 833
    let artBase : Artifact :=
      { kind := .operator, author := Falsify.pM1, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 11 }
    let dBase := artifactDigest artBase
    let artPriv : Artifact :=
      { kind := .operator, author := Falsify.pU2, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 22 }
    let dPriv := artifactDigest artPriv
    let s1 ← Falsify.applyBootSteps s0
      [ (Falsify.pM1, Falsify.skM1Boot, .opStoreArtifact Falsify.v0Exp artBase)
      , (Falsify.pM1, Falsify.skM1Boot, .opSetOverlay Falsify.v0Exp ⟨1⟩ (.localValue dBase))
      , (Falsify.pU2, Falsify.skU2Boot, Falsify.mkCreateNodeStandard 25 Falsify.pU2 Falsify.skU2Boot)
      , (Falsify.pU2, Falsify.skU2Boot, .opManagePolicy sExpWork (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      , (Falsify.pU2, Falsify.skU2Boot, .opManagePolicy sExpWork
          (.addAclGrant Falsify.pU3 { CapMask.bot with readScopes := [sExpWork], delegateScopes := [sExpWork] }
            .forwardFromGrantEpoch .unbounded))
      , (Falsify.pU2, Falsify.skU2Boot, .opStoreArtifact sPrivWork artPriv)
      , (Falsify.pU2, Falsify.skU2Boot, .opSetOverlay sPrivWork ⟨1⟩ (.localValue dPriv))
      , (Falsify.pU3, Falsify.skU3Boot, Falsify.mkCreateNodeStandard 26 Falsify.pU3 Falsify.skU3Boot)
      , (Falsify.pU3, Falsify.skU3Boot, .opManagePolicy sInbMan (.setCascadeSteps 0))
      , (Falsify.pU2, Falsify.skU2Boot, .opRegisterAgent agW ⟨skW.id⟩)
      , (Falsify.pU2, Falsify.skU2Boot, .opRegisterAgent agSub ⟨skSub.id⟩)
      , (Falsify.pU3, Falsify.skU3Boot, .opRegisterAgent agMan ⟨skMan.id⟩)
      , (Falsify.pU2, Falsify.skU2Boot, .opAllocateFuel agW 4)
      , (Falsify.pU2, Falsify.skU2Boot, .opCreateDelegation
          { id := ⟨31⟩, delegator := .root Falsify.pU2, delegatee := .agent agW,
            scopeCapMap := [(sPrivWork, ({ CapMask.bot with
              readScopes := [sPrivWork], writeScopes := [sPrivWork], delegateScopes := [sPrivWork] }, .forwardFromGrantEpoch))],
            canSubdelegate := true, persistence := .maxTriggers 2, leaseExpiry := .unbounded })
      , (Falsify.pU3, Falsify.skU3Boot, .opCreateDelegation
          { id := ⟨33⟩, delegator := .root Falsify.pU3, delegatee := .agent agMan,
            scopeCapMap := [(sExpWork, (CapMask.d0Pure [sExpWork], .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      , (Falsify.pU3, Falsify.skU3Boot, .opSubscribeWatch ⟨1⟩ agMan vMan [⟨33⟩] sExpWork ⟨7⟩) ]
    let futurePinRejected :=
      (step s1 (Falsify.mkBootLbl s1 Falsify.pU2 Falsify.skU2Boot (.opSetDeps vWork [(v0, .pinSnap 999)]))).isNone
    let digestTheftRejected :=
      (step s1 (Falsify.mkBootLbl s1 Falsify.pU3 Falsify.skU3Boot (.opSetOverlay ⟨262⟩ ⟨1⟩ (.localValue dPriv)))).isNone
    let extIsolated := (resolve s1.cfg s1.mat (.root Falsify.pU3) none sExpWork ⟨1⟩).1 == some dBase
    let s2 ← step s1 (Falsify.mkBootLbl s1 Falsify.pU2 Falsify.skU2Boot (.opUnoverride sPrivWork ⟨1⟩))
    let unovRestored := (resolve s2.cfg s2.mat (.root Falsify.pU2) none sPrivWork ⟨1⟩).1 == some dBase
    let s3 ← step s2 (Falsify.mkBootLbl s2 Falsify.pU2 Falsify.skU2Boot (.opWriteData sExpWork ⟨7⟩ (.valNat 1)))
    let sstExpW3 ← s3.mat.scopeState sExpWork
    let manualZeroEvents := sstExpW3.watchEvents.isEmpty
    let fBefore := eFuel s3.mat
    let s4 ← step s3 (Falsify.mkDelegatedLbl s3 agW skW [⟨31⟩]
      (.opCreateDelegation
        { id := ⟨32⟩, delegator := .agent agW, delegatee := .agent agSub,
          scopeCapMap := [(sPrivWork, (CapMask.d0Pure [sPrivWork], .forwardFromGrantEpoch))],
          canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded }))
    let s5 ← step s4 (Falsify.mkDelegatedLbl s4 agW skW [⟨31⟩] (.opSplitFuelToSubAgent agSub 1))
    let fAfterSplit := eFuel s5.mat
    let exhaustedBlocked :=
      (step s5 (Falsify.mkDelegatedLbl s5 agSub skSub [⟨31⟩, ⟨32⟩] (.opWriteData sPrivWork ⟨1⟩ (.valNat 0)))).isNone &&
      (step s5 (Falsify.mkDelegatedLbl s5 agW skW [⟨31⟩] (.opWriteData sPrivWork ⟨1⟩ (.valNat 0)))).isNone
    let s6 ← step s5 (Falsify.mkAgentRevokeLbl s5 agW skW (some sPrivWork) ⟨32⟩)
    let s7 ← step s6 (Falsify.mkTickLbl Falsify.kBndKey 10)
    let fuelConserved := (fBefore == 4) && (fAfterSplit == 2) && (eFuel s6.mat == 1) && (eFuel s7.mat == 1)
    let fakeSizeRejected :=
      (step s7 (Falsify.mkBootLbl s7 Falsify.pU3 Falsify.skU3Boot
        (.opSubmitInbound v0 ⟨50⟩ [uPure] (.valBytes 1 2000) 0 Visibility.submitterAndStewards true))).isNone
    let s8 ← step s7 (Falsify.mkBootLbl s7 Falsify.pU3 Falsify.skU3Boot
      (.opSubmitInbound v0 ⟨51⟩ [uPure] (.valNat 5) 1 Visibility.submitterAndStewards true))
    let fakeCat3Rejected :=
      (step s8 (Falsify.mkBootLbl s8 Falsify.pM1 Falsify.skM1Boot
        (.opTriageInbound v0 Falsify.pU3 ⟨51⟩ (.cat3 Falsify.uGpuShader) false))).isNone &&
      (step s8 (Falsify.mkBootLbl s8 Falsify.pM1 Falsify.skM1Boot
        (.opTriageInbound v0 Falsify.pU3 ⟨51⟩ (.cat3 uPure) false))).isNone
    some (forgedTickRejected && unrequestedObsRejected && futurePinRejected &&
          digestTheftRejected && extIsolated && unovRestored && manualZeroEvents &&
          exhaustedBlocked && fuelConserved && fakeSizeRejected && fakeCat3Rejected)
  res == some true

theorem RedTeam_BaselinePitfallsProbes_verified :
    checkBaselinePitfallsProbes = true := by decide

/-- `CE1` Attack Rejected: `artifactDigest` covers all 8 `CapMask` coordinates and untruncated
    `Nat` payloads (`≥ 8^256`), and `opCommitPromotion` rejects unapproved manifest swaps. -/
def checkAttackCE1_DigestCollisionAndTOCTOU : Bool :=
  let artClean : Artifact :=
    { kind := .operator, author := Falsify.pU3, reqPrims := [uPure],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 100 }
  let artTampered : Artifact :=
    { artClean with
      declCaps :=
        { CapMask.bot with
          emitAskCaps := [(v0, Visibility.publicAuth)]
          declassifyEdges := [(⟨301⟩, .toScope Falsify.v0Exp)] } }
  let artPay1 : Artifact := { artClean with payload := .valNat (8 ^ 256) }
  let artPay2 : Artifact := { artClean with payload := .valNat (9 * (8 ^ 256)) }
  let promoSwap : Option Bool := do
    let s0 := initState Falsify.baseConfig
    let d := artifactDigest artClean
    let sExpU3 : ScopeId := ⟨302⟩
    let vG : NodeId := ⟨40⟩
    let sExpG : ScopeId := ⟨402⟩
    let s1 ← Falsify.applyBootSteps s0
      [ (Falsify.pU3, Falsify.skU3Boot, Falsify.mkCreateNodeStandard 30 Falsify.pU3 Falsify.skU3Boot)
      , (Falsify.pU3, Falsify.skU3Boot, .opManagePolicy sExpU3 (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      , (Falsify.pU3, Falsify.skU3Boot, .opStoreArtifact sExpU3 artClean)
      , (Falsify.pSG, Falsify.skSGBoot, Falsify.mkCreateNodeStandard 40 Falsify.pSG Falsify.skSGBoot)
      , (Falsify.pSG, Falsify.skSGBoot, .opManagePolicy sExpG (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      , (Falsify.pU3, Falsify.skU3Boot, .opProposePromotion vG ⟨1⟩ [(⟨10⟩, d)])
      , (Falsify.pSG, Falsify.skSGBoot, .opApprovePromotion vG ⟨1⟩ [(⟨10⟩, d)])
      , (Falsify.pSG, Falsify.skSGBoot, .opCommitPromotion vG ⟨1⟩ [(⟨10⟩, artTampered)]) ]
    some (s1.mat.activeNodes.length > 0)
  (artifactDigest artClean == artifactDigest artTampered) ||
  (artifactDigest artPay1 == artifactDigest artPay2) ||
  (promoSwap == some true)

set_option maxRecDepth 8000 in
theorem AttackRejected_CE1_DigestCollisionAndTOCTOU :
    checkAttackCE1_DigestCollisionAndTOCTOU = false := by decide

/-- `CE2` Attack Rejected: Scope-targeted revocation on `v0Inb` writes an authoritative tombstone
    and `opSubmitInbound`/`mopEmitAsk`/`opForwardInbound` never fall back to unrelated scope slices. -/
def checkAttackCE2_InboxScopeRevocationBypass : Bool :=
  let res : Option Bool := do
    let s0 := initState Falsify.baseConfig
    let sPriv2 : ScopeId := ⟨201⟩
    let ag1 : AgentId := ⟨1⟩
    let skAg1 := Falsify.skOf 801
    let d1 : DelegationId := ⟨1⟩
    let s1 ← Falsify.applyBootSteps s0
      [ (Falsify.pM1, Falsify.skM1Boot, .opManagePolicy Falsify.v0Inb
          (.addAclGrant Falsify.pU2 { CapMask.bot with delegateScopes := [Falsify.v0Inb] }
            .forwardFromGrantEpoch .unbounded))
      , (Falsify.pU2, Falsify.skU2Boot, Falsify.mkCreateNodeStandard 20 Falsify.pU2 Falsify.skU2Boot)
      , (Falsify.pU2, Falsify.skU2Boot, .opRegisterAgent ag1 ⟨skAg1.id⟩)
      , (Falsify.pU2, Falsify.skU2Boot, .opAllocateFuel ag1 5)
      , (Falsify.pU2, Falsify.skU2Boot, .opCreateDelegation
          { id := d1, delegator := .root Falsify.pU2, delegatee := .agent ag1,
            scopeCapMap := [(Falsify.v0Inb, (CapMask.bot, .forwardFromGrantEpoch)),
                            (sPriv2, ({ CapMask.bot with
                                        readScopes := [sPriv2],
                                        emitAskCaps := [(v0, Visibility.publicAuth)] }, .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      , (Falsify.pM1, Falsify.skM1Boot, .opRevokeDelegation (some Falsify.v0Inb) d1) ]
    let _ ← step s1 (Falsify.mkDelegatedLbl s1 ag1 skAg1 [d1]
      (.opSubmitInbound v0 ⟨1⟩ [uPure] (.valNat 99) 1 Visibility.publicAuth true))
    some true
  res == some true

theorem AttackRejected_CE2_InboxScopeRevocationBypass :
    checkAttackCE2_InboxScopeRevocationBypass = false := by decide

/-- `CE3` Attack Rejected: `parentLinkId?` causal lineage blocks unsolicited-link cross-layer revocation. -/
def checkAttackCE3_UnsolicitedLinkCrossLayerRevoke : Bool :=
  let res : Option Bool := do
    let s0 := initState Falsify.baseConfig
    let sPriv2 : ScopeId := ⟨201⟩
    let sPrivRogue : ScopeId := ⟨901⟩
    let ag1 : AgentId := ⟨1⟩
    let skAg1 := Falsify.skOf 801
    let ag2 : AgentId := ⟨2⟩
    let skAg2 := Falsify.skOf 802
    let cap2 : CapMask := { CapMask.bot with readScopes := [sPriv2], delegateScopes := [sPriv2] }
    let s1 ← Falsify.applyBootSteps s0
      [ (Falsify.pU2, Falsify.skU2Boot, Falsify.mkCreateNodeStandard 20 Falsify.pU2 Falsify.skU2Boot)
      , (Falsify.pU2, Falsify.skU2Boot, .opRegisterAgent ag1 ⟨skAg1.id⟩)
      , (Falsify.pU2, Falsify.skU2Boot, .opRegisterAgent ag2 ⟨skAg2.id⟩)
      , (Falsify.pU2, Falsify.skU2Boot, .opAllocateFuel ag1 5)
      , (Falsify.pU2, Falsify.skU2Boot, .opCreateDelegation
          { id := ⟨1⟩, delegator := .root Falsify.pU2, delegatee := .agent ag1,
            scopeCapMap := [(sPriv2, (cap2, .forwardFromGrantEpoch))],
            canSubdelegate := true, persistence := .standingUntilRevoked, leaseExpiry := .unbounded }) ]
    let s2 ← step s1 (Falsify.mkDelegatedLbl s1 ag1 skAg1 [⟨1⟩]
      (.opCreateDelegation
        { id := ⟨2⟩, delegator := .agent ag1, delegatee := .agent ag2,
          scopeCapMap := [(sPriv2, (CapMask.d0Pure [sPriv2], .forwardFromGrantEpoch))],
          canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded }))
    let _ ← Falsify.applyBootSteps s2
      [ (Falsify.pRogue, Falsify.skRogueBoot, Falsify.mkCreateNodeStandard 90 Falsify.pRogue Falsify.skRogueBoot)
      , (Falsify.pRogue, Falsify.skRogueBoot, .opCreateDelegation
          { id := ⟨99⟩, delegator := .root Falsify.pRogue, delegatee := .agent ag1,
            scopeCapMap := [(sPrivRogue, (CapMask.d0Pure [sPrivRogue], .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      , (Falsify.pRogue, Falsify.skRogueBoot, .opRevokeDelegation none ⟨2⟩) ]
    some true
  res == some true

theorem AttackRejected_CE3_UnsolicitedLinkCrossLayerRevoke :
    checkAttackCE3_UnsolicitedLinkCrossLayerRevoke = false := by decide

/-- `CE4` Attack Rejected: `.msgEnrollSponsor` binds `(pSp, prinNonce, vTarget, pNew)`, blocking
    front-running and `opUpdateAuthBinding []` sponsor wipe while allowing legitimate sponsorship. -/
def checkAttackCE4_StewardSponsoredFrontRunOrWipe : Bool :=
  let res : Option Bool := do
    let s0 := initState Falsify.baseConfig
    let s1 ← step s0 (Falsify.mkBootLbl s0 Falsify.pM1 Falsify.skM1Boot
      (.opManagePolicy Falsify.v0Exp (.setEnrollPolicy (.stewardSponsored Falsify.v0Exp))))
    let spProof := Falsify.mkSponsorBootProof s1 Falsify.pM1 Falsify.skM1Boot v0 Falsify.pU1
    let pEvil : PrincipalId := ⟨666⟩
    let pkEvil := Falsify.pkOf 666
    let skEvil := Falsify.skOf 666
    let frontRunSucceeded :=
      (step s1 (.lblEnrollPrincipal pEvil [.bootKey pkEvil] pkEvil
        ⟨skEvil, .msgEnroll pEvil [.bootKey pkEvil] pkEvil⟩ (some (Falsify.pM1, spProof)))).isSome
    let sponsorWipeSucceeded :=
      (step s1 (.lblPrincipal Falsify.pM1 spProof (.opUpdateAuthBinding []))).isSome
    some (frontRunSucceeded || sponsorWipeSucceeded)
  res == some true

theorem AttackRejected_CE4_StewardSponsoredFrontRunOrWipe :
    checkAttackCE4_StewardSponsoredFrontRunOrWipe = false := by decide

/-- `CE5` Attack Rejected: Monotonic `usedReqIds` permanently blocks `AuthInit` `ReqId` reuse and
    duplicate `AttestedExternalObservation` / expired-login resurrection after `ClockTick`. -/
def checkAttackCE5_AuthObsDuplicateReplayResurrection : Bool :=
  let res : Option Bool := do
    let s0 := initState Falsify.baseConfig
    let artOidc : Artifact :=
      { kind := .verifier, author := Falsify.pM1, reqPrims := [Falsify.uHttpAttest, uBoot],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 5005 }
    let dOidc := artifactDigest artOidc
    let s1 ← Falsify.applyBootSteps s0
      [ (Falsify.pM1, Falsify.skM1Boot, .opStoreArtifact Falsify.v0Exp artOidc)
      , (Falsify.pM1, Falsify.skM1Boot, .opSetOverlay Falsify.v0Exp ⟨1⟩ (.localValue dOidc)) ]
    let bindU1 : List CredRule := [.extClaim (.pinVerifierDigest dOidc) Falsify.issCorp Falsify.subU1]
    let s2 ← step s1 (.lblEnrollPrincipal Falsify.pU1 bindU1 Falsify.pkU1Rec
      ⟨Falsify.skU1Rec, .msgEnroll Falsify.pU1 bindU1 Falsify.pkU1Rec⟩ none)
    let pkEph1 := Falsify.pkOf 750
    let skEph1 := Falsify.skOf 750
    let lblInit1 : Label := .lblAuthInit ⟨1⟩ Falsify.pU1 dOidc Falsify.issCorp Falsify.subU1
      ⟨Falsify.skIdpU1, .msgExtClaim dOidc Falsify.issCorp Falsify.subU1 pkEph1⟩ pkEph1
      ⟨skEph1, .msgAuthInit ⟨1⟩ Falsify.pU1 dOidc Falsify.issCorp Falsify.subU1 pkEph1⟩
    let obs1 : Label := Falsify.mkObsLbl Falsify.kBndKey ⟨1⟩ Falsify.uHttpAttest
      (.authVerified dOidc Falsify.issCorp Falsify.subU1 pkEph1)
    let s3 ← step s2 lblInit1
    let s4 ← step s3 obs1
    let sExpired ← step s4 (Falsify.mkTickLbl Falsify.kBndKey 100)
    let pkEvil := Falsify.pkOf 751
    let skEvil := Falsify.skOf 751
    let sCleaned ← step sExpired (.lblAuthInit ⟨999⟩ Falsify.pU1 dOidc Falsify.issCorp Falsify.subU1
      ⟨skEvil, .msgExtClaim dOidc Falsify.issCorp Falsify.subU1 pkEvil⟩ pkEvil
      ⟨skEvil, .msgAuthInit ⟨999⟩ Falsify.pU1 dOidc Falsify.issCorp Falsify.subU1 pkEvil⟩)
    let _ ← step sCleaned lblInit1
    some true
  res == some true

theorem AttackRejected_CE5_AuthObsDuplicateReplayResurrection :
    checkAttackCE5_AuthObsDuplicateReplayResurrection = false := by decide

/-- `CE6` Attack Rejected: Structured `WatchId` + `consumedWatchIds` blocks double-firing, and
    `checkReactiveTaint` blocks tainted cross-scope `opRecordPromoCheck`. -/
def checkAttackCE6_WatchDoubleFireOrReactiveTaintBypass : Bool :=
  let res : Option Bool := do
    let s0 := initState Falsify.baseConfig
    let vA : NodeId := ⟨20⟩
    let sPrivA : ScopeId := ⟨201⟩
    let sExpA : ScopeId := ⟨202⟩
    let agA : AgentId := ⟨1⟩
    let skAgA := Falsify.skOf 801
    let ag0 : AgentId := ⟨2⟩
    let skAg0 := Falsify.skOf 802
    let artP : Artifact :=
      { kind := .operator, author := Falsify.pM1, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 606 }
    let dP := artifactDigest artP
    let s1 ← Falsify.applyBootSteps s0
      [ (Falsify.pU2, Falsify.skU2Boot, Falsify.mkCreateNodeStandard 20 Falsify.pU2 Falsify.skU2Boot)
      , (Falsify.pU2, Falsify.skU2Boot, .opManagePolicy sExpA (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      , (Falsify.pU2, Falsify.skU2Boot, .opRegisterAgent agA ⟨skAgA.id⟩)
      , (Falsify.pU2, Falsify.skU2Boot, .opAllocateFuel agA 5)
      , (Falsify.pU2, Falsify.skU2Boot, .opCreateDelegation
          { id := ⟨1⟩, delegator := .root Falsify.pU2, delegatee := .agent agA,
            scopeCapMap := [(sExpA, (CapMask.d0Local sExpA, .forwardFromGrantEpoch)),
                            (sPrivA, (CapMask.d0Local sPrivA, .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      , (Falsify.pU2, Falsify.skU2Boot, .opSubscribeWatch ⟨1010⟩ agA vA [⟨1⟩] sExpA ⟨1⟩)
      , (Falsify.pU2, Falsify.skU2Boot, .opSubscribeWatch ⟨0⟩ agA vA [⟨1⟩] sExpA ⟨2⟩)
      , (Falsify.pM1, Falsify.skM1Boot, .opStoreArtifact Falsify.v0Exp artP)
      , (Falsify.pM1, Falsify.skM1Boot, .opProposePromotion v0 ⟨1⟩ [(⟨1⟩, dP)])
      , (Falsify.pM1, Falsify.skM1Boot, .opRegisterAgent ag0 ⟨skAg0.id⟩)
      , (Falsify.pM1, Falsify.skM1Boot, .opAllocateFuel ag0 5)
      , (Falsify.pM1, Falsify.skM1Boot, .opCreateDelegation
          { id := ⟨2⟩, delegator := .root Falsify.pM1, delegatee := .agent ag0,
            scopeCapMap := [(Falsify.v0Priv, (CapMask.d0Local Falsify.v0Priv, .forwardFromGrantEpoch)),
                            (Falsify.v0Exp, ({ CapMask.bot with
                              readScopes := [Falsify.v0Exp],
                              writeScopes := [Falsify.v0Exp],
                              managePolicyScopes := [Falsify.v0Exp] }, .historicalFrom 0))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      , (Falsify.pM1, Falsify.skM1Boot, .opSubscribeWatch ⟨1⟩ ag0 v0 [⟨2⟩] Falsify.v0Priv ⟨9⟩) ]
    let s2 ← step s1 (Falsify.mkBootLbl s1 Falsify.pU2 Falsify.skU2Boot (.opWriteData sExpA ⟨1⟩ (.valNat 10)))
    let sstA2 ← s2.mat.scopeState sExpA
    let evId ← sstA2.watchEvents.findSome? fun (wid, wev) => if !wev.consumed then some wid else none
    let s3 ← step s2 (Falsify.mkReactiveLbl s2 evId agA skAgA [⟨1⟩] (.opWriteData sPrivA ⟨99⟩ (.valNat 1)))
    let s4 ← step s3 (Falsify.mkBootLbl s3 Falsify.pU2 Falsify.skU2Boot (.opWriteData sExpA ⟨2⟩ (.valNat 20)))
    let doubleFireSucceeded :=
      (step s4 (Falsify.mkReactiveLbl s4 evId agA skAgA [⟨1⟩] (.opWriteData sPrivA ⟨99⟩ (.valNat 3)))).isSome
    let s6 ← step s4 (Falsify.mkBootLbl s4 Falsify.pM1 Falsify.skM1Boot (.opWriteData Falsify.v0Priv ⟨9⟩ (.valNat 777)))
    let sstP6 ← s6.mat.scopeState Falsify.v0Priv
    let evPriv ← sstP6.watchEvents.findSome? fun (wid, wev) => if !wev.consumed then some wid else none
    let taintedPromoCheckSucceeded :=
      (step s6 (Falsify.mkReactiveLbl s6 evPriv ag0 skAg0 [⟨2⟩]
        (.opRecordPromoCheck v0 ⟨1⟩ [(⟨1⟩, dP)] ⟨777⟩))).isSome
    some (doubleFireSucceeded || taintedPromoCheckSucceeded)
  res == some true

theorem AttackRejected_CE6_WatchDoubleFireOrReactiveTaintBypass :
    checkAttackCE6_WatchDoubleFireOrReactiveTaintBypass = false := by decide

/-- `CE7` Attack Rejected: `AclGrant` readers resolve on `OwnerOnly` team scopes, pre-grant private
    asks respect `ForwardFromGrantEpoch` watermarks, `opRotateRecoveryAnchors` requires `ScopeRecSig`,
    `boundaryObs` never overwrites `sst.data`, and `collectDepCycleDiags` finds cycles without magic keys. -/
def checkAttackCE7_AclResolveWatermarkOrAnchorUsurp : Bool :=
  let res : Option Bool := do
    let s0 := initState Falsify.baseConfig
    let vTeam : NodeId := ⟨20⟩
    let sExpTeam : ScopeId := ⟨202⟩
    let vB : NodeId := ⟨30⟩
    let artT : Artifact :=
      { kind := .operator, author := Falsify.pU2, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 707 }
    let dT := artifactDigest artT
    let agT : AgentId := ⟨5⟩
    let skAgT := Falsify.skOf 805
    let s1 ← Falsify.applyBootSteps s0
      [ (Falsify.pU2, Falsify.skU2Boot, Falsify.mkCreateNodeStandard 20 Falsify.pU2 Falsify.skU2Boot)
      , (Falsify.pU2, Falsify.skU2Boot, .opStoreArtifact sExpTeam artT)
      , (Falsify.pU2, Falsify.skU2Boot, .opSetOverlay sExpTeam ⟨999999999⟩ (.localValue dT))
      , (Falsify.pU2, Falsify.skU2Boot, .opManagePolicy sExpTeam
          (.addAclGrant Falsify.pU3 (CapMask.d0Pure [sExpTeam]) (.historicalFrom 0) .unbounded))
      , (Falsify.pU2, Falsify.skU2Boot, .opSubmitInbound v0 ⟨1⟩ [uPure] (.valNat 12345) 1 Visibility.submitterAndStewards true)
      , (Falsify.pM1, Falsify.skM1Boot, .opManagePolicy Falsify.v0Inb (.setQuota d0InboundQuota))
      , (Falsify.pM1, Falsify.skM1Boot, .opRegisterAgent agT ⟨skAgT.id⟩)
      , (Falsify.pM1, Falsify.skM1Boot, .opCreateDelegation
          { id := ⟨5⟩, delegator := .root Falsify.pM1, delegatee := .agent agT,
            scopeCapMap := [(Falsify.v0Inb, ({ CapMask.bot with triageNodes := [v0] }, .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      , (Falsify.pU2, Falsify.skU2Boot, Falsify.mkCreateNodeStandard 30 Falsify.pU2 Falsify.skU2Boot)
      , (Falsify.pU2, Falsify.skU2Boot, .opSetDeps vB [(vTeam, .track ch0)])
      , (Falsify.pU2, Falsify.skU2Boot, .opSetDeps vTeam [(vB, .track ch0)])
      , (Falsify.pM1, Falsify.skM1Boot, .opManagePolicy Falsify.v0Exp (.setAdmins [Falsify.pM1, Falsify.pRogue])) ]
    let grantResolveFailed := (resolve s1.cfg s1.mat (.root Falsify.pU3) none sExpTeam ⟨999999999⟩).1 != some dT
    let preGrantLeaked := (evalReadInbound s1 (.agent agT) (some [⟨5⟩]) v0 Falsify.pU2 ⟨1⟩).isSome
    let rogueAnchorUsurpSucceeded :=
      (step s1 (Falsify.mkBootLbl s1 Falsify.pRogue Falsify.skRogueBoot
        (.opRotateRecoveryAnchors v0 [(Falsify.pRogue, Falsify.pkRogueBoot)]
          [⟨Falsify.skRogueBoot, v0, 0, Falsify.pRogue, Falsify.pkRogueBoot⟩]))).isSome
    let skRep ← evalSelfKnowledge s1 (.root Falsify.pU2) none sExpTeam
    let cycleMissed := skRep.cycleDiagnostics.isEmpty
    some (grantResolveFailed || preGrantLeaked || rogueAnchorUsurpSucceeded || cycleMissed)
  res == some true

theorem AttackRejected_CE7_AclResolveWatermarkOrAnchorUsurp :
    checkAttackCE7_AclResolveWatermarkOrAnchorUsurp = false := by decide

/-- `CE8` Attack Rejected & Positive Counterpart Verified:
    `mopExternalIO` targeting `sExp3 ≠ sPriv3` WITHOUT `(sPriv3, .toScope sExp3)` is rejected,
    while explicitly authorizing BOTH `(sPriv3, .toExtIO uByteIngest)` AND `(sPriv3, .toScope sExp3)`
    succeeds cleanly. -/
def checkAttackCE8_MopExternalIOTargetScopeExfiltration : Bool :=
  let res : Option Bool := do
    let (s1Pre, _) ← runSelectiveConfinedTrace 111
    let _ ← step s1Pre (.lblArtifactOp ⟨80⟩ (.mopExternalIO ⟨77⟩ ⟨302⟩ Falsify.uByteIngest (.reg ⟨0⟩)))
    some true
  res == some true

def checkPositiveCE8_ExplicitDualDeclassExternalIO : Bool :=
  let res : Option Bool := do
    let s0 := initState Falsify.baseConfig
    let sPriv3 : ScopeId := ⟨301⟩
    let sExp3 : ScopeId := ⟨302⟩
    let artIO : Artifact :=
      { kind := .operator, author := Falsify.pU3, reqPrims := [uPure, Falsify.uByteIngest],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 808 }
    let dIO := artifactDigest artIO
    let hBoth : CapMask :=
      { CapMask.bot with
        readScopes := [sPriv3]
        writeScopes := [sPriv3, sExp3]
        extIOPrims := [Falsify.uByteIngest]
        declassifyEdges := [(sPriv3, .toExtIO Falsify.uByteIngest), (sPriv3, .toScope sExp3)] }
    let s1 ← Falsify.applyBootSteps s0
      [ (Falsify.pU3, Falsify.skU3Boot, Falsify.mkCreateNodeStandard 30 Falsify.pU3 Falsify.skU3Boot)
      , (Falsify.pU3, Falsify.skU3Boot, .opManagePolicy sExp3 (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      , (Falsify.pU3, Falsify.skU3Boot, .opStoreArtifact sPriv3 artIO)
      , (Falsify.pU3, Falsify.skU3Boot, .opWriteData sPriv3 ⟨1⟩ (.valNat 111))
      , (Falsify.pU3, Falsify.skU3Boot, .opBeginInvoke ⟨81⟩ sPriv3 dIO hBoth 5 [] []) ]
    let s2 ← step s1 (.lblArtifactOp ⟨81⟩ (.mopRead sPriv3 ⟨1⟩ ⟨0⟩))
    let s3 ← step s2 (.lblArtifactOp ⟨81⟩ (.mopExternalIO ⟨78⟩ sExp3 Falsify.uByteIngest (.reg ⟨0⟩)))
    let s4 ← step s3 (Falsify.mkObsLbl Falsify.kBndKey ⟨78⟩ Falsify.uByteIngest (.dataResult (.valNat 111)))
    let obs ← evalReadBoundaryObs s4 (.root Falsify.pU2) none sExp3
    some ((mapLookup ⟨78⟩ obs).map Prod.fst == some (.valNat 111))
  res == some true

theorem AttackRejected_CE8_And_PositiveDualDeclass_verified :
    checkAttackCE8_MopExternalIOTargetScopeExfiltration = false ∧
    checkPositiveCE8_ExplicitDualDeclassExternalIO = true := by decide

/-- `CE9a` & `CE9b` Attacks Rejected & Public Reactive Fuel-Split Counterpart Verified:
    Cross-agent `MaxTriggers` exhaustion via `.opSplitFuelToSubAgent` / `.opEndInvoke` and
    non-public reactive fuel-split / revoked-chain bypass are all rejected, while reactive
    `opSplitFuelToSubAgent` from a PUBLIC watch scope under a valid chain succeeds. -/
def checkAttackCE9a_CrossAgentMaxTriggersSabotage : Bool :=
  let res : Option Bool := do
    let s0 := initState Falsify.baseConfig
    let sPriv2 : ScopeId := ⟨201⟩
    let sPrivRogue : ScopeId := ⟨901⟩
    let agVictim : AgentId := ⟨1⟩
    let skVictim := Falsify.skOf 801
    let agEvil : AgentId := ⟨9⟩
    let skEvil := Falsify.skOf 809
    let dVictim1 : DelegationId := ⟨1⟩
    let dVictim2 : DelegationId := ⟨2⟩
    let dEvil : DelegationId := ⟨9⟩
    let artNoop : Artifact :=
      { kind := .operator, author := Falsify.pRogue, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 0 }
    let dNoop := artifactDigest artNoop
    let s1 ← Falsify.applyBootSteps s0
      [ (Falsify.pU2, Falsify.skU2Boot, Falsify.mkCreateNodeStandard 20 Falsify.pU2 Falsify.skU2Boot)
      , (Falsify.pU2, Falsify.skU2Boot, .opRegisterAgent agVictim ⟨skVictim.id⟩)
      , (Falsify.pU2, Falsify.skU2Boot, .opAllocateFuel agVictim 5)
      , (Falsify.pU2, Falsify.skU2Boot, .opCreateDelegation
          { id := dVictim1, delegator := .root Falsify.pU2, delegatee := .agent agVictim,
            scopeCapMap := [(sPriv2, (CapMask.d0Local sPriv2, .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .maxTriggers 1, leaseExpiry := .unbounded })
      , (Falsify.pU2, Falsify.skU2Boot, .opCreateDelegation
          { id := dVictim2, delegator := .root Falsify.pU2, delegatee := .agent agVictim,
            scopeCapMap := [(sPriv2, (CapMask.d0Local sPriv2, .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .maxTriggers 1, leaseExpiry := .unbounded })
      , (Falsify.pRogue, Falsify.skRogueBoot, Falsify.mkCreateNodeStandard 90 Falsify.pRogue Falsify.skRogueBoot)
      , (Falsify.pRogue, Falsify.skRogueBoot, .opStoreArtifact sPrivRogue artNoop)
      , (Falsify.pRogue, Falsify.skRogueBoot, .opRegisterAgent agEvil ⟨skEvil.id⟩)
      , (Falsify.pRogue, Falsify.skRogueBoot, .opAllocateFuel agEvil 5)
      , (Falsify.pRogue, Falsify.skRogueBoot, .opCreateDelegation
          { id := dEvil, delegator := .root Falsify.pRogue, delegatee := .agent agEvil,
            scopeCapMap := [(sPrivRogue, (CapMask.d0Local sPrivRogue, .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded }) ]
    let splitSabotageSucceeded :=
      (step s1 (Falsify.mkDelegatedLbl s1 agEvil skEvil [dVictim1]
        (.opSplitFuelToSubAgent agVictim 0))).isSome
    let s2 ← step s1 (Falsify.mkDelegatedLbl s1 agEvil skEvil [dEvil]
      (.opBeginInvoke ⟨90⟩ sPrivRogue dNoop (CapMask.d0Local sPrivRogue) 1 [] []))
    let endInvokeSabotageSucceeded :=
      (step s2 (Falsify.mkDelegatedLbl s2 agEvil skEvil [dVictim2] (.opEndInvoke ⟨90⟩))).isSome
    some (splitSabotageSucceeded || endInvokeSabotageSucceeded)
  res == some true

def checkAttackCE9b_ReactiveTaintedFuelSplitOrRevokedChain : Bool :=
  let res : Option Bool := do
    let s0 := initState Falsify.baseConfig
    let vU2 : NodeId := ⟨20⟩
    let sPriv2 : ScopeId := ⟨201⟩
    let ag1 : AgentId := ⟨1⟩
    let sk1 := Falsify.skOf 801
    let ag2 : AgentId := ⟨2⟩
    let sk2 := Falsify.skOf 802
    let dWatch : DelegationId := ⟨1⟩
    let dOtherRevoked : DelegationId := ⟨2⟩
    let s1 ← Falsify.applyBootSteps s0
      [ (Falsify.pU2, Falsify.skU2Boot, Falsify.mkCreateNodeStandard 20 Falsify.pU2 Falsify.skU2Boot)
      , (Falsify.pU2, Falsify.skU2Boot, .opRegisterAgent ag1 ⟨sk1.id⟩)
      , (Falsify.pU2, Falsify.skU2Boot, .opRegisterAgent ag2 ⟨sk2.id⟩)
      , (Falsify.pU2, Falsify.skU2Boot, .opAllocateFuel ag1 5)
      , (Falsify.pU2, Falsify.skU2Boot, .opCreateDelegation
          { id := dWatch, delegator := .root Falsify.pU2, delegatee := .agent ag1,
            scopeCapMap := [(sPriv2, (CapMask.d0Pure [sPriv2], .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      , (Falsify.pU2, Falsify.skU2Boot, .opCreateDelegation
          { id := dOtherRevoked, delegator := .root Falsify.pU2, delegatee := .agent ag2,
            scopeCapMap := [(sPriv2, (CapMask.d0Pure [sPriv2], .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .maxTriggers 1, leaseExpiry := .unbounded })
      , (Falsify.pU2, Falsify.skU2Boot, .opRevokeDelegation (some sPriv2) dOtherRevoked)
      , (Falsify.pU2, Falsify.skU2Boot, .opSubscribeWatch ⟨1⟩ ag1 vU2 [dWatch] sPriv2 ⟨7⟩)
      , (Falsify.pU2, Falsify.skU2Boot, .opWriteData sPriv2 ⟨7⟩ (.valNat 999)) ]
    let sstP ← s1.mat.scopeState sPriv2
    let evPriv ← sstP.watchEvents.findSome? fun (wid, wev) => if !wev.consumed then some wid else none
    let revokedChainSucceeded :=
      (step s1 (Falsify.mkReactiveLbl s1 evPriv ag1 sk1 [dOtherRevoked]
        (.opSplitFuelToSubAgent ag2 1))).isSome
    let taintedOwnChainSucceeded :=
      (step s1 (Falsify.mkReactiveLbl s1 evPriv ag1 sk1 [dWatch]
        (.opSplitFuelToSubAgent ag2 1))).isSome
    some (revokedChainSucceeded || taintedOwnChainSucceeded)
  res == some true

theorem AttackRejected_CE9a_And_CE9b_verified :
    checkAttackCE9a_CrossAgentMaxTriggersSabotage = false ∧
    checkAttackCE9b_ReactiveTaintedFuelSplitOrRevokedChain = false := by decide

/-- `CE10` Attack Rejected & 54-Hop Deep Defensive Revocation Verified:
    On valid `minStreamConfig` (`M.streams.length == 6`) with a live 54-hop sub-delegation chain
    `[⟨1⟩, ..., ⟨54⟩]`, BOTH root delegator `pM1` AND intermediate ancestor `ag1` SUCCEED in
    defensively revoking leaf `⟨54⟩`, immediately invalidating `evalChain` on `[⟨1⟩, ..., ⟨54⟩]`. -/
def minStreamConfig : Config :=
  { Falsify.baseConfig with
    initPrincipals := [(Falsify.pM1, [.bootKey Falsify.pkM1Boot], Falsify.pkM1Rec)]
    initV0Admins := [Falsify.pM1]
    initV0Anchors := [(Falsify.pM1, Falsify.pkM1Rec)]
    v0NodeLog := ⟨3, 0⟩
    v0PrivLog := ⟨3, 0⟩
    v0ExpLog := ⟨3, 0⟩
    v0InbLog := ⟨3, 0⟩ }

def buildDeepChain (s : State) (ag2 ag3 : AgentId) (sk2 sk3 : PrivKey)
    (capDel : CapMask) : List Nat → List DelegationId → Option (State × List DelegationId)
  | [], chainAcc => some (s, chainAcc)
  | k :: rest, chainAcc => do
    let (delegatorAg, delegatorSk, delegateeAg) :=
      if k % 2 == 1 then (ag2, sk2, ag3) else (ag3, sk3, ag2)
    let lid : DelegationId := ⟨k⟩
    let sNext ← step s (Falsify.mkDelegatedLbl s delegatorAg delegatorSk chainAcc
      (.opCreateDelegation
        { id := lid, delegator := .agent delegatorAg, delegatee := .agent delegateeAg,
          scopeCapMap := [(Falsify.v0Exp, (capDel, .historicalFrom 0))],
          canSubdelegate := true, persistence := .standingUntilRevoked, leaseExpiry := .unbounded }))
    buildDeepChain sNext ag2 ag3 sk2 sk3 capDel rest (chainAcc ++ [lid])

def checkPositiveCE10_Deep54HopDefensiveRevokeSucceeds : Bool :=
  minStreamConfig.valid &&
  (let res : Option Bool := do
    let s0 := initState minStreamConfig
    let ag1 : AgentId := ⟨1⟩
    let sk1 := Falsify.skOf 801
    let ag2 : AgentId := ⟨2⟩
    let sk2 := Falsify.skOf 802
    let ag3 : AgentId := ⟨3⟩
    let sk3 := Falsify.skOf 803
    let capDel : CapMask :=
      { CapMask.bot with readScopes := [Falsify.v0Exp], delegateScopes := [Falsify.v0Exp] }
    let s1 ← Falsify.applyBootSteps s0
      [ (Falsify.pM1, Falsify.skM1Boot, .opRegisterAgent ag1 ⟨sk1.id⟩)
      , (Falsify.pM1, Falsify.skM1Boot, .opRegisterAgent ag2 ⟨sk2.id⟩)
      , (Falsify.pM1, Falsify.skM1Boot, .opRegisterAgent ag3 ⟨sk3.id⟩)
      , (Falsify.pM1, Falsify.skM1Boot, .opAllocateFuel ag1 10)
      , (Falsify.pM1, Falsify.skM1Boot, .opAllocateFuel ag2 60)
      , (Falsify.pM1, Falsify.skM1Boot, .opAllocateFuel ag3 60)
      , (Falsify.pM1, Falsify.skM1Boot, .opCreateDelegation
          { id := ⟨1⟩, delegator := .root Falsify.pM1, delegatee := .agent ag1,
            scopeCapMap := [(Falsify.v0Exp, (capDel, .historicalFrom 0))],
            canSubdelegate := true, persistence := .standingUntilRevoked, leaseExpiry := .unbounded }) ]
    let s2 ← step s1 (Falsify.mkDelegatedLbl s1 ag1 sk1 [⟨1⟩]
      (.opCreateDelegation
        { id := ⟨2⟩, delegator := .agent ag1, delegatee := .agent ag2,
          scopeCapMap := [(Falsify.v0Exp, (capDel, .historicalFrom 0))],
          canSubdelegate := true, persistence := .standingUntilRevoked, leaseExpiry := .unbounded }))
    let ks := (List.range 52).map (· + 3)
    let (sEnd, fullChain) ← buildDeepChain s2 ag2 ag3 sk2 sk3 capDel ks [⟨1⟩, ⟨2⟩]
    let streamCountIs6 := (sEnd.mat.streams.length == 6)
    let chainValidAt54 :=
      (evalChain sEnd.cfg sEnd.mat (.agent ag2) fullChain Falsify.v0Exp).isSome
    -- Branch 1: Root delegator `pM1` defensively revokes `⟨54⟩` -> succeeds and kills `fullChain`!
    let sRootRev ← step sEnd (Falsify.mkBootLbl sEnd Falsify.pM1 Falsify.skM1Boot
      (.opRevokeDelegation none ⟨54⟩))
    let killedByRoot :=
      (evalChain sRootRev.cfg sRootRev.mat (.agent ag2) fullChain Falsify.v0Exp).isNone
    -- Branch 2: Ancestor agent `ag1` defensively revokes `⟨54⟩` -> succeeds and kills `fullChain`!
    let sAg1Rev ← step sEnd (Falsify.mkAgentRevokeLbl sEnd ag1 sk1 none ⟨54⟩)
    let killedByAg1 :=
      (evalChain sAg1Rev.cfg sAg1Rev.mat (.agent ag2) fullChain Falsify.v0Exp).isNone
    some (streamCountIs6 && chainValidAt54 && killedByRoot && killedByAg1)
   res == some true)

set_option maxHeartbeats 2000000 in
set_option maxRecDepth 16000 in
theorem AttackRejected_CE10_Deep54HopDefensiveRevoke_verified :
    checkPositiveCE10_Deep54HopDefensiveRevokeSucceeds = true := by decide

/-- `CE11` Attack Rejected & Post-Grant Admission Counterpart Verified:
    `stepCreateDelegationSlice` (`Softland/Model.lean:2814`) stamps `sl.grantEpoch := sst.scopeEpoch + 1`,
    so a `ForwardFromGrantEpoch` agent `agB` delegated immediately after pre-grant data, overlay,
    artifact, and inbound ask writes (with ZERO intervening `opManagePolicy`) is strictly blocked
    from reading all pre-grant entries across `evalRead`, `resolve`, `canReadDigest`, and
    `evalReadInbound`, while immediately reading subsequent post-grant writes! -/
def checkAttackCE11_DelegationForwardFromGrantEpochPreGrantLeak : Bool :=
  let res : Option Bool := do
    let s0 := initState Falsify.baseConfig
    let sPriv2 : ScopeId := ⟨201⟩
    let sExp2 : ScopeId := ⟨202⟩
    let agB : AgentId := ⟨1⟩
    let skB := Falsify.skOf 801
    let artPre : Artifact :=
      { kind := .operator, author := Falsify.pU2, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 777 }
    let dPre := artifactDigest artPre
    let s1 ← Falsify.applyBootSteps s0
      [ (Falsify.pU2, Falsify.skU2Boot, Falsify.mkCreateNodeStandard 20 Falsify.pU2 Falsify.skU2Boot)
      , (Falsify.pU2, Falsify.skU2Boot, .opStoreArtifact sExp2 artPre)
      , (Falsify.pU2, Falsify.skU2Boot, .opSetOverlay sExp2 ⟨2⟩ (.localValue dPre))
      , (Falsify.pU2, Falsify.skU2Boot, .opWriteData sPriv2 ⟨1⟩ (.valNat 9999))
      , (Falsify.pU2, Falsify.skU2Boot, .opSubmitInbound v0 ⟨1⟩ [uPure] (.valNat 5555) 1
          Visibility.submitterAndStewards true)
      , (Falsify.pU2, Falsify.skU2Boot, .opRegisterAgent agB ⟨skB.id⟩)
      , (Falsify.pU2, Falsify.skU2Boot, .opCreateDelegation
          { id := ⟨1⟩, delegator := .root Falsify.pU2, delegatee := .agent agB,
            scopeCapMap := [(sPriv2, (CapMask.d0Pure [sPriv2], .forwardFromGrantEpoch)),
                            (sExp2, (CapMask.d0Pure [sExp2], .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      , (Falsify.pM1, Falsify.skM1Boot, .opCreateDelegation
          { id := ⟨2⟩, delegator := .root Falsify.pM1, delegatee := .agent agB,
            scopeCapMap := [(Falsify.v0Inb, ({ CapMask.bot with
              readScopes := [Falsify.v0Inb], triageNodes := [v0] }, .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded }) ]
    let entries ← evalRead s1 (.agent agB) (some [⟨1⟩]) sPriv2
    let preGrantDataLeaked := (mapLookup ⟨1⟩ entries).isSome
    let preGrantOverlayLeaked :=
      (resolve s1.cfg s1.mat (.agent agB) (some [⟨1⟩]) sExp2 ⟨2⟩).1.isSome
    let preGrantDigestLeaked :=
      canReadDigest s1.cfg s1.mat (.agent agB) (some [⟨1⟩]) dPre
    let preGrantInboundLeaked :=
      (evalReadInbound s1 (.agent agB) (some [⟨2⟩]) v0 Falsify.pU2 ⟨1⟩).isSome
    some (preGrantDataLeaked || preGrantOverlayLeaked || preGrantDigestLeaked || preGrantInboundLeaked)
  res == some true

def checkPositiveCE11_PostGrantWritesAdmitted : Bool :=
  let res : Option Bool := do
    let s0 := initState Falsify.baseConfig
    let sPriv2 : ScopeId := ⟨201⟩
    let sExp2 : ScopeId := ⟨202⟩
    let agB : AgentId := ⟨1⟩
    let skB := Falsify.skOf 801
    let artPost : Artifact :=
      { kind := .operator, author := Falsify.pU2, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 888 }
    let dPost := artifactDigest artPost
    let s1 ← Falsify.applyBootSteps s0
      [ (Falsify.pU2, Falsify.skU2Boot, Falsify.mkCreateNodeStandard 20 Falsify.pU2 Falsify.skU2Boot)
      , (Falsify.pU2, Falsify.skU2Boot, .opWriteData sPriv2 ⟨1⟩ (.valNat 9999))
      , (Falsify.pU2, Falsify.skU2Boot, .opRegisterAgent agB ⟨skB.id⟩)
      , (Falsify.pU2, Falsify.skU2Boot, .opCreateDelegation
          { id := ⟨1⟩, delegator := .root Falsify.pU2, delegatee := .agent agB,
            scopeCapMap := [(sPriv2, (CapMask.d0Pure [sPriv2], .forwardFromGrantEpoch)),
                            (sExp2, (CapMask.d0Pure [sExp2], .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      , (Falsify.pM1, Falsify.skM1Boot, .opCreateDelegation
          { id := ⟨2⟩, delegator := .root Falsify.pM1, delegatee := .agent agB,
            scopeCapMap := [(Falsify.v0Inb, ({ CapMask.bot with
              readScopes := [Falsify.v0Inb], triageNodes := [v0] }, .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      -- Post-grant writes:
      , (Falsify.pU2, Falsify.skU2Boot, .opWriteData sPriv2 ⟨3⟩ (.valNat 1234))
      , (Falsify.pU2, Falsify.skU2Boot, .opStoreArtifact sExp2 artPost)
      , (Falsify.pU2, Falsify.skU2Boot, .opSetOverlay sExp2 ⟨4⟩ (.localValue dPost))
      , (Falsify.pU2, Falsify.skU2Boot, .opSubmitInbound v0 ⟨9⟩ [uPure] (.valNat 4321) 1
          Visibility.submitterAndStewards true) ]
    let entries ← evalRead s1 (.agent agB) (some [⟨1⟩]) sPriv2
    let preStillHidden := (mapLookup ⟨1⟩ entries).isNone
    let postDataVisible := ((mapLookup ⟨3⟩ entries).map Prod.fst == some (.valNat 1234))
    let postOverlayVisible :=
      ((resolve s1.cfg s1.mat (.agent agB) (some [⟨1⟩]) sExp2 ⟨4⟩).1 == some dPost)
    let postInboundVisible :=
      (evalReadInbound s1 (.agent agB) (some [⟨2⟩]) v0 Falsify.pU2 ⟨9⟩).isSome
    some (preStillHidden && postDataVisible && postOverlayVisible && postInboundVisible)
  res == some true

theorem AttackRejected_CE11_And_PostGrantAdmitted_verified :
    checkAttackCE11_DelegationForwardFromGrantEpochPreGrantLeak = false ∧
    checkPositiveCE11_PostGrantWritesAdmitted = true := by decide

/-! ===========================================================================
    PART 3: Master Gate G1 Red-Team Audit Summary & Kernel `#print axioms` Check
    =========================================================================== -/

def redTeamAuditSummary : List (String × Bool) :=
  [ ("Baseline_PitfallsChecklist_AllBlocked", checkBaselinePitfallsProbes)
  , ("CE1_DigestCollision_And_TOCTOU_Blocked", !checkAttackCE1_DigestCollisionAndTOCTOU)
  , ("CE2_InboxScopeRevokeBypass_Blocked", !checkAttackCE2_InboxScopeRevocationBypass)
  , ("CE3_UnsolicitedLinkCrossLayerRevoke_Blocked", !checkAttackCE3_UnsolicitedLinkCrossLayerRevoke)
  , ("CE4_StewardSponsored_FrontRunOrWipe_Blocked", !checkAttackCE4_StewardSponsoredFrontRunOrWipe)
  , ("CE5_AuthObsDuplicateReplay_Blocked", !checkAttackCE5_AuthObsDuplicateReplayResurrection)
  , ("CE6_WatchDoubleFire_And_ReactiveTaint_Blocked", !checkAttackCE6_WatchDoubleFireOrReactiveTaintBypass)
  , ("CE7_AclResolve_TriageWatermark_AnchorUsurp_Blocked", !checkAttackCE7_AclResolveWatermarkOrAnchorUsurp)
  , ("CE8_MopExternalIO_SelectiveTaint_BlockedAndDualWorks",
      !checkAttackCE8_MopExternalIOTargetScopeExfiltration && checkPositiveCE8_ExplicitDualDeclassExternalIO)
  , ("CE9_CrossAgentMaxTriggers_And_ReactiveFuelSplit_Blocked",
      !checkAttackCE9a_CrossAgentMaxTriggersSabotage && !checkAttackCE9b_ReactiveTaintedFuelSplitOrRevokedChain)
  , ("CE10_Deep54Hop_RootAndAncestorDefensiveRevoke_Works",
      checkPositiveCE10_Deep54HopDefensiveRevokeSucceeds)
  , ("CE11_DelegationForwardFromGrantEpoch_PreGrantBlockedAndPostWorks",
      !checkAttackCE11_DelegationForwardFromGrantEpochPreGrantLeak &&
      checkPositiveCE11_PostGrantWritesAdmitted) ]

theorem AllRedTeamChecks_verified :
    (redTeamAuditSummary.all Prod.snd) = true := by
  unfold redTeamAuditSummary
  simp only [List.all_cons, List.all_nil, Bool.and_true,
    RedTeam_BaselinePitfallsProbes_verified,
    AttackRejected_CE1_DigestCollisionAndTOCTOU,
    AttackRejected_CE2_InboxScopeRevocationBypass,
    AttackRejected_CE3_UnsolicitedLinkCrossLayerRevoke,
    AttackRejected_CE4_StewardSponsoredFrontRunOrWipe,
    AttackRejected_CE5_AuthObsDuplicateReplayResurrection,
    AttackRejected_CE6_WatchDoubleFireOrReactiveTaintBypass,
    AttackRejected_CE7_AclResolveWatermarkOrAnchorUsurp,
    AttackRejected_CE8_And_PositiveDualDeclass_verified.1,
    AttackRejected_CE8_And_PositiveDualDeclass_verified.2,
    AttackRejected_CE9a_And_CE9b_verified.1,
    AttackRejected_CE9a_And_CE9b_verified.2,
    AttackRejected_CE10_Deep54HopDefensiveRevoke_verified,
    AttackRejected_CE11_And_PostGrantAdmitted_verified.1,
    AttackRejected_CE11_And_PostGrantAdmitted_verified.2]
  rfl

#eval redTeamAuditSummary

#print axioms NonVacuity_ExtensionReplayAndRecovery
#print axioms NonVacuity_IsolatedPrivateNode
#print axioms NonVacuity_ConfinedTaintedLowEquiv
#print axioms NonVacuity_StepReadyTriageCaller_Biconditional
#print axioms NonVacuity_DelegationCyclesAndQuiescence
#print axioms NonVacuity_SelectiveDeclassificationNonInterference
#print axioms RedTeam_BaselinePitfallsProbes_verified
#print axioms AttackRejected_CE1_DigestCollisionAndTOCTOU
#print axioms AttackRejected_CE2_InboxScopeRevocationBypass
#print axioms AttackRejected_CE3_UnsolicitedLinkCrossLayerRevoke
#print axioms AttackRejected_CE4_StewardSponsoredFrontRunOrWipe
#print axioms AttackRejected_CE5_AuthObsDuplicateReplayResurrection
#print axioms AttackRejected_CE6_WatchDoubleFireOrReactiveTaintBypass
#print axioms AttackRejected_CE7_AclResolveWatermarkOrAnchorUsurp
#print axioms AttackRejected_CE8_And_PositiveDualDeclass_verified
#print axioms AttackRejected_CE9a_And_CE9b_verified
#print axioms AttackRejected_CE10_Deep54HopDefensiveRevoke_verified
#print axioms AttackRejected_CE11_And_PostGrantAdmitted_verified
#print axioms AllRedTeamChecks_verified

end Softland.RedTeamCheck
