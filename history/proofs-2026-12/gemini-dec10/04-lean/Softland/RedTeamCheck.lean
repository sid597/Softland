/-
  Softland/RedTeamCheck.lean
  Gate G1 (Round 3 — Final Verification) — Independent Adversarial Audit,
  Exhaustive Axiom Verification (41/41), Precondition Non-Vacuity Witness,
  and Machine-Checked Regression Verification of ALL 19/19 Round-1 & Round-2
  Kernel Exploits + Extra Post-Fix Adversarial Probes against `rev: 3`.

  Owned strictly by `redteam-g1`. Imports `Softland.AllTheorems` read-only.
-/

import Softland.AllTheorems

namespace Softland.RedTeamCheck

open Softland
open Softland.Falsify

/-! ## Part 1 · Independent Non-Vacuity Witness for `FloorWF` -/

theorem testFloor_satisfies_FloorWF : FloorWF testFloor where
  bMaxPos := by decide
  qCapPos := by decide
  mPayPos := by decide
  rootStewardsNonEmpty := by decide
  rootRecVer := by simp [testFloor, mkScopeRec]
  rootRecValid := rfl
  rootRecKey := ⟨0, rfl⟩
  credsValid := by
    intro p b hMem
    simp only [testFloor, List.mem_cons, List.not_mem_nil, or_false, Prod.mk.injEq] at hMem
    rcases hMem with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;>
      exact ⟨by simp [testFloor, mkCred], rfl, 0, rfl⟩
  humRecsValid := by
    intro p r hMem
    simp only [testFloor, List.mem_cons, List.not_mem_nil, or_false, Prod.mk.injEq] at hMem
    rcases hMem with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;>
      exact ⟨by simp [testFloor, mkHumRec], rfl, 0, rfl⟩

/-! ## Trace Reachability Helper (Exact Same `step` Relation) -/

private theorem runActs_reachable (W W' : World) (acts : List Act)
    (h : runActs W acts = some W') : Reachable W W' := by
  induction acts generalizing W with
  | nil =>
    simp [runActs] at h
    subst h
    exact .refl W
  | cons a rest ih =>
    simp only [runActs] at h
    cases hs : execStep W a with
    | none => rw [hs] at h; cases h
    | some W1 =>
      rw [hs] at h
      exact TheoremsCore.Reachable.trans (TheoremsCore.Reachable.single hs) (ih W1 h)

/-! ## Part 2 · Regression Verification: All 14/14 Round-1 Exploits Closed (`rev: 3`) -/

-- ### Fixed_Exploit_1: `.viewSymPtr` dual-walk existence probe refused on BOTH W1 and W2
private def fx1_bU1 : BundleIds := { str := ⟨9001⟩, scp := ⟨9001⟩, vw := ⟨9001⟩, ch := ⟨9001⟩ }
private def fx1_bM1 : BundleIds := { str := ⟨9002⟩, scp := ⟨9002⟩, vw := ⟨9002⟩, ch := ⟨9002⟩ }
private def fx1_vProbe : ViewId := ⟨9003⟩
private def fx1_symSec : Sym := ⟨901⟩
private def fx1_rU1Sec : RevId := ⟨9010⟩
private def fx1_rM1Priv : RevId := ⟨9011⟩
private def fx1_req : TaskReq := { tag := ⟨1⟩, reqPrims := [primPure], reqExtPrims := [] }

private def fx1_prefixActs : List Act :=
  [ loginAct hM1 1
  , loginAct hU1 2
  , .ext (.createBundle ⟨2⟩ fx1_bU1 (.priv hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨2⟩ fx1_bU1.str fx1_rU1Sec (.doc (.str "u1-secret-rev")) [] none [])
  , .ext (.createBundle ⟨1⟩ fx1_bM1 (.priv hM1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨1⟩ fx1_bM1.str fx1_rM1Priv (.doc (.str "m1-decoy")) [] (some fx1_symSec) [])
  , .ext (.createViewOnStream ⟨1⟩ rootBundle.str fx1_vProbe
            [(fx1_bU1.vw, .track stableChan), (fx1_bM1.vw, .track stableChan)])
  , .ext (.submitAsk ⟨2⟩ rootBundle.ch ⟨1⟩ (.bilateral hU1 hM1) fx1_req (.str "help") []) ]

private def fx1_probeAct : Act :=
  .ext (.replyAndTriage ⟨1⟩ rootBundle.ch ⟨1⟩ (.answerableNow (.viewSymPtr fx1_vProbe fx1_symSec)))

private def fx1_W2_val : World := (runActs W0 fx1_prefixActs).getD W0
private def fx1_W1_val : World :=
  (execStep fx1_W2_val (.ext (.setLocalBind ⟨2⟩ fx1_bU1.vw fx1_symSec (.override fx1_rU1Sec)))).getD W0

theorem Fixed_Exploit_1_TriageViewSymPtrClosed :
    runActs W0 fx1_prefixActs = some fx1_W2_val ∧
    execStep fx1_W2_val (.ext (.setLocalBind ⟨2⟩ fx1_bU1.vw fx1_symSec (.override fx1_rU1Sec))) = some fx1_W1_val ∧
    execStep fx1_W1_val fx1_probeAct = none ∧
    execStep fx1_W2_val fx1_probeAct = none := ⟨rfl, rfl, rfl, rfl⟩

-- ### Fixed_Exploit_2 & Fixed_Exploit_3: ForwardAsk auth, quota charging, status, same-chan, non-widening vis
private def fx2_bM : BundleIds := { str := ⟨9020⟩, scp := ⟨9020⟩, vw := ⟨9020⟩, ch := ⟨9020⟩ }
private def fx2_req : TaskReq := { tag := ⟨1⟩, reqPrims := [primPure], reqExtPrims := [] }
private def fx2_acts : List Act :=
  [ loginAct hM1 1
  , loginAct hU1 2
  , loginAct hUj 3
  , .ext (.updatePolicy ⟨1⟩ rootBundle.scp (.setQuotaDefault 1))
  , .ext (.createBundle ⟨1⟩ fx2_bM .pub [] defaultPromoGovPersonal 4 4 none)
  , .ext (.submitAsk ⟨2⟩ fx2_bM.ch ⟨1⟩ (.bilateral hU1 hM1) fx2_req (.str "u1-ask") []) ]

private def fx2_W : World := (runActs W0 fx2_acts).getD W0
private def fx2_Wfwd : World :=
  (execStep fx2_W (.ext (.forwardAsk ⟨1⟩ fx2_bM.ch ⟨1⟩ rootBundle.ch ⟨10⟩ (.bilateral hU1 hM1) fx2_req []))).getD W0

theorem Fixed_Exploit_2_3_ForwardAskClosed :
    runActs W0 fx2_acts = some fx2_W ∧
    execStep fx2_W (.ext (.forwardAsk ⟨3⟩ fx2_bM.ch ⟨1⟩ rootBundle.ch ⟨10⟩ (.bilateral hU1 hM1) fx2_req [])) = none ∧
    execStep fx2_W (.ext (.forwardAsk ⟨1⟩ fx2_bM.ch ⟨1⟩ fx2_bM.ch ⟨11⟩ (.bilateral hU1 hM1) fx2_req [])) = none ∧
    execStep fx2_W (.ext (.forwardAsk ⟨1⟩ fx2_bM.ch ⟨1⟩ rootBundle.ch ⟨12⟩ .pub fx2_req [])) = none ∧
    execStep fx2_W (.ext (.forwardAsk ⟨1⟩ fx2_bM.ch ⟨1⟩ rootBundle.ch ⟨10⟩ (.bilateral hU1 hM1) fx2_req [])) = some fx2_Wfwd ∧
    openAskCount (fold testFloor fx2_Wfwd.logs) rootBundle.ch hU1 = 0 ∧
    openAskCount (fold testFloor fx2_Wfwd.logs) rootBundle.ch hM1 = 1 ∧
    (execStep fx2_Wfwd (.ext (.submitAsk ⟨2⟩ rootBundle.ch ⟨20⟩ (.bilateral hU1 hM1) fx2_req (.str "u1-own") []))).isSome = true :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

-- ### Fixed_Exploit_4: ClarifyAsk cumulative payloadBytes ≤ M_pay (testFloor.M_pay = 64)
private def fx4_acts : List Act :=
  [ loginAct hU1 1
  , .ext (.submitAsk ⟨1⟩ rootBundle.ch ⟨1⟩ (.bilateral hU1 hM1) fx2_req (.bytes 40 1) []) ]
private def fx4_W : World := (runActs W0 fx4_acts).getD W0

theorem Fixed_Exploit_4_ClarifyAskCumulativeCapClosed :
    runActs W0 fx4_acts = some fx4_W ∧
    execStep fx4_W (.ext (.clarifyAsk ⟨1⟩ rootBundle.ch ⟨1⟩ fx2_req (.bytes 40 2) [])) = none :=
  ⟨rfl, rfl⟩

-- ### Fixed_Exploit_5 + Unified `canVouchBySession`: admitted-only vouching & stewardApproved ignores peer vouches
private def fx5_pS1 : HumanId := ⟨9051⟩
private def fx5_pS2 : HumanId := ⟨9052⟩
private def fx5_acts : List Act :=
  [ loginAct hM1 1
  , loginAct hUj 2
  , .ext (.updatePolicy ⟨1⟩ rootBundle.scp (.setEnrollPolicy { mode := .vouchedInvite, untrustedQuota := 0 })) ]
private def fx5_W : World := (runActs W0 fx5_acts).getD W0
private def fx5_actsStew : List Act :=
  [ loginAct hM1 1
  , loginAct hUj 2
  , .ext (.vouchPrincipal ⟨1⟩ hUj)
  , .ext (.vouchPrincipal ⟨1⟩ fx5_pS1)
  , .ext (.updatePolicy ⟨1⟩ rootBundle.scp (.setEnrollPolicy { mode := .stewardApproved, untrustedQuota := 0 })) ]
private def fx5_Wstew : World := (runActs W0 fx5_actsStew).getD W0
private def fx5_Wopen : World := (runActs W0 [loginAct hUj 2]).getD W0

theorem Fixed_Exploit_5_SybilVouchAndStewardApprovedClosed :
    runActs W0 fx5_acts = some fx5_W ∧
    execStep fx5_W (.ext (.vouchPrincipal ⟨2⟩ fx5_pS1)) = none ∧
    runActs W0 fx5_actsStew = some fx5_Wstew ∧
    -- Under stewardApproved, peer/steward vouch alone does NOT admit enrollment
    execStep fx5_Wstew (.ext (.enrollPrincipal (.human fx5_pS1) fx5_pS1
      (mkCred fx5_pS1 0 10) (mkHumRec fx5_pS1 0) (some hM1))) = none ∧
    -- Unified canVouchBySession: previously-vouched-but-unapproved hUj CANNOT vouch under stewardApproved
    execStep fx5_Wstew (.ext (.vouchPrincipal ⟨2⟩ fx5_pS2)) = none ∧
    -- And admitted genesis user hUj CAN vouch under openEnroll
    runActs W0 [loginAct hUj 2] = some fx5_Wopen ∧
    (execStep fx5_Wopen (.ext (.vouchPrincipal ⟨2⟩ fx5_pS2))).isSome = true :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

-- ### Fixed_Exploit_6: adminLoginMethods enforced on invokeTool & grantDelegation
private def fx6_bU1 : BundleIds := { str := ⟨9060⟩, scp := ⟨9060⟩, vw := ⟨9060⟩, ch := ⟨9060⟩ }
private def fx6_prog : Prog := [.updatePolicy fx6_bU1.scp (.setAdminLoginMethods none)]
private def fx6_acts : List Act :=
  [ loginAct hU1 1
  , .ext (.createBundle ⟨1⟩ fx6_bU1 (.priv hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨1⟩ fx6_bU1.str ⟨9061⟩ (.code fx6_prog) [] none [])
  , .ext (.updatePolicy ⟨1⟩ fx6_bU1.scp (.setAdminLoginMethods (some [⟨99⟩]))) ]
private def fx6_W : World := (runActs W0 fx6_acts).getD W0
private def fx6_hMan : CapHandle := { defaultCapHandle [] [] with managePolicy := [fx6_bU1.scp] }

theorem Fixed_Exploit_6_AdminLoginMethodsClosed :
    runActs W0 fx6_acts = some fx6_W ∧
    execStep fx6_W (.ext (.invokeTool ⟨1⟩ ⟨9061⟩ fx6_hMan [] [])) = none ∧
    execStep fx6_W (.ext (.grantDelegation ⟨1⟩ ⟨9062⟩ agA [(fx6_bU1.scp, [.managePolicy])] .standing none)) = none :=
  ⟨rfl, rfl, rfl⟩

-- ### Fixed_Exploit_7: Promotion symbol-swap & one-shot replay refused
private def fx7_bU1 : BundleIds := { str := ⟨9070⟩, scp := ⟨9070⟩, vw := ⟨9070⟩, ch := ⟨9070⟩ }
private def fx7_acts : List Act :=
  [ loginAct hM1 1
  , loginAct hU1 2
  , .ext (.createBundle ⟨2⟩ fx7_bU1 .pub [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨2⟩ fx7_bU1.str ⟨9071⟩ (.doc (.str "clean")) [] none [])
  , .ext (.proposePromotion ⟨2⟩ rootBundle.ch ⟨907⟩ [(⟨1⟩, ⟨9071⟩)])
  , .ext (.approvePromotion ⟨1⟩ rootBundle.ch ⟨907⟩ [(⟨1⟩, ⟨9071⟩)]) ]
private def fx7_W : World := (runActs W0 fx7_acts).getD W0
private def fx7_Wcomm : World :=
  (execStep fx7_W (.ext (.commitPromotion ⟨1⟩ rootBundle.ch rootBundle.str ⟨907⟩ [(⟨1⟩, ⟨9071⟩)] []))).getD W0

theorem Fixed_Exploit_7_PromotionSwapAndReplayClosed :
    runActs W0 fx7_acts = some fx7_W ∧
    execStep fx7_W (.ext (.commitPromotion ⟨1⟩ rootBundle.ch rootBundle.str ⟨907⟩ [(⟨99⟩, ⟨9071⟩)] [])) = none ∧
    execStep fx7_W (.ext (.commitPromotion ⟨1⟩ rootBundle.ch rootBundle.str ⟨907⟩ [(⟨1⟩, ⟨9071⟩)] [])) = some fx7_Wcomm ∧
    execStep fx7_Wcomm (.ext (.commitPromotion ⟨1⟩ rootBundle.ch rootBundle.str ⟨907⟩ [(⟨1⟩, ⟨9071⟩)] [])) = none :=
  ⟨rfl, rfl, rfl, rfl⟩

-- ### Fixed_Exploit_8 & Fixed_Exploit_R2_5: Direct publishRev/setLocalBind PromoGov, theft, & dangling private deps ALL closed!
private def fx8_bPriv : BundleIds := { str := ⟨9080⟩, scp := ⟨9080⟩, vw := ⟨9080⟩, ch := ⟨9080⟩ }
private def fx8_bUj   : BundleIds := { str := ⟨9081⟩, scp := ⟨9081⟩, vw := ⟨9081⟩, ch := ⟨9081⟩ }
private def fx8_bPub  : BundleIds := { str := ⟨9082⟩, scp := ⟨9082⟩, vw := ⟨9082⟩, ch := ⟨9082⟩ }
private def fx8_rPriv1 : RevId := ⟨90801⟩
private def fx8_rPriv2 : RevId := ⟨90802⟩
private def fx8_rPubOk : RevId := ⟨90803⟩
private def fx8_acts : List Act :=
  [ loginAct hM1 1
  , loginAct hU1 2
  , loginAct hUj 3
  , .ext (.createBundle ⟨2⟩ fx8_bPriv (.priv hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨2⟩ fx8_bPriv.str fx8_rPriv1 (.doc (.str "priv-leaf")) [] none [])
  , .ext (.publishRev ⟨2⟩ fx8_bPriv.str fx8_rPriv2 (.doc (.str "priv-mid")) [fx8_rPriv1] none [])
  , .ext (.createBundle ⟨3⟩ fx8_bUj (.priv hUj) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.createBundle ⟨2⟩ fx8_bPub .pub [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨2⟩ fx8_bPub.str fx8_rPubOk (.doc (.str "pub-ok")) [] none []) ]
private def fx8_W : World := (runActs W0 fx8_acts).getD W0

theorem Fixed_Exploit_8_And_R2_5_DirectPublishAndBindClosed :
    runActs W0 fx8_acts = some fx8_W ∧
    -- Direct publishRev & setLocalBind on :base (PromoGov = (1, [])) refused
    execStep fx8_W (.ext (.publishRev ⟨1⟩ rootBundle.str ⟨9083⟩ (.doc (.str "bypass")) [] none [])) = none ∧
    execStep fx8_W (.ext (.setLocalBind ⟨1⟩ rootBundle.vw ⟨1⟩ .suppress)) = none ∧
    -- Direct setLocalBind stealing unreadable private rev refused
    execStep fx8_W (.ext (.setLocalBind ⟨3⟩ fx8_bUj.vw ⟨1⟩ (.override fx8_rPriv1))) = none ∧
    -- R2-5 CLOSED: publishRev onto .pub with single OR multi-hop private deps REFUSED
    execStep fx8_W (.ext (.publishRev ⟨2⟩ fx8_bPub.str ⟨9084⟩ (.doc (.str "dangling1")) [fx8_rPriv1] none [])) = none ∧
    execStep fx8_W (.ext (.publishRev ⟨2⟩ fx8_bPub.str ⟨9085⟩ (.doc (.str "dangling2")) [fx8_rPriv2, fx8_rPriv1] (some ⟨1⟩) [])) = none ∧
    -- R2-5 CLOSED: setLocalBind onto .pub overriding with private rev REFUSED
    execStep fx8_W (.ext (.setLocalBind ⟨2⟩ fx8_bPub.vw ⟨2⟩ (.override fx8_rPriv1))) = none ∧
    -- Legitimate .pub publishRev & setLocalBind referencing committedPub rev STILL SUCCEED
    (execStep fx8_W (.ext (.publishRev ⟨2⟩ fx8_bPub.str ⟨9086⟩ (.doc (.str "closed-pub")) [fx8_rPubOk] (some ⟨3⟩) []))).isSome = true ∧
    (execStep fx8_W (.ext (.setLocalBind ⟨2⟩ fx8_bPub.vw ⟨4⟩ (.override fx8_rPubOk)))).isSome = true :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

-- ### Fixed_Exploit_9 & Fixed_Exploit_14: FuelBudget = 0 on AutoStep & multi-target invokeTool cap
private def fx9_bHigh : BundleIds := { str := ⟨9090⟩, scp := ⟨9090⟩, vw := ⟨9090⟩, ch := ⟨9090⟩ }
private def fx9_bZero : BundleIds := { str := ⟨9091⟩, scp := ⟨9091⟩, vw := ⟨9091⟩, ch := ⟨9091⟩ }
private def fx9_bLow  : BundleIds := { str := ⟨9092⟩, scp := ⟨9092⟩, vw := ⟨9092⟩, ch := ⟨9092⟩ }
private def fx9_prog : Prog :=
  [.computePure (.constNat 1) [] ⟨0⟩, .writeFact fx9_bHigh.str ⟨1⟩ ⟨0⟩, .writeFact fx9_bLow.str ⟨1⟩ ⟨0⟩]
private def fx9_acts : List Act :=
  [ loginAct hU1 1
  , .ext (.createBundle ⟨1⟩ fx9_bHigh (.priv hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.createBundle ⟨1⟩ fx9_bZero (.priv hU1) [] defaultPromoGovPersonal 4 0 none)
  , .ext (.createBundle ⟨1⟩ fx9_bLow  (.priv hU1) [] defaultPromoGovPersonal 4 1 none)
  , .ext (.grantDelegation ⟨1⟩ ⟨9090⟩ agA [(fx9_bHigh.scp, [.readData, .writeData]), (fx9_bZero.scp, [.readData, .writeData])] .standing none)
  , .ext (.grantDelegation ⟨1⟩ ⟨9091⟩ agB [(fx9_bZero.scp, [.readData, .writeData]), (fx9_bLow.scp, [.readData, .writeData])] .standing none)
  , .ext (.registerWatch ⟨1⟩ ⟨9090⟩ (.watchStream fx9_bHigh.str) (.autoReact agA ⟨9090⟩))
  , .ext (.registerWatch ⟨1⟩ ⟨9091⟩ (.watchStream fx9_bZero.str) (.autoReact agB ⟨9091⟩))
  , .ext (.registerWatch ⟨1⟩ ⟨9092⟩ (.watchStream fx9_bLow.str)  (.autoReact agB ⟨9091⟩))
  , .ext (.publishRev ⟨1⟩ fx9_bHigh.str ⟨9095⟩ (.code fx9_prog) [] none [])
  , .ext (.appendFact ⟨1⟩ fx9_bHigh.str ⟨2⟩ (.nat 1) [(⟨9090⟩, 3)]) ]
private def fx9_W : World := (runActs W0 fx9_acts).getD W0
private def fx9_hTool : CapHandle := defaultCapHandle [] [(fx9_bHigh.str, ⟨1⟩), (fx9_bLow.str, ⟨1⟩)]

theorem Fixed_Exploit_9_14_PerScopeFuelClosed :
    runActs W0 fx9_acts = some fx9_W ∧
    execStep fx9_W (.auto (.execReactAgent 0 (.appendFact fx9_bZero.str ⟨1⟩ (.nat 1)) [(⟨9091⟩, 1)])) = none ∧
    execStep fx9_W (.ext (.invokeTool ⟨1⟩ ⟨9095⟩ fx9_hTool [] [(⟨9092⟩, 3)])) = none :=
  ⟨rfl, rfl, rfl⟩

-- ### Fixed_Exploit_10: Cross-principal registerWatch hijack of victim's agent refused
private def fx10_acts : List Act :=
  [ loginAct hU1 1
  , loginAct hUj 2
  , .ext (.grantDelegation ⟨1⟩ ⟨9100⟩ agA [(rootBundle.scp, [.readData])] (.bounded 1) none) ]
private def fx10_W : World := (runActs W0 fx10_acts).getD W0

theorem Fixed_Exploit_10_WatchAgentOwnershipClosed :
    runActs W0 fx10_acts = some fx10_W ∧
    execStep fx10_W (.ext (.registerWatch ⟨2⟩ ⟨9101⟩ (.watchStream rootBundle.str) (.autoReact agA ⟨9100⟩))) = none :=
  ⟨rfl, rfl⟩

-- ### Fixed_Exploit_11: Single-scope multi-stream forwardOnly hides pre-grant secret on secondary stream
private def fx11_bU1 : BundleIds := { str := ⟨9110⟩, scp := ⟨9110⟩, vw := ⟨9110⟩, ch := ⟨9110⟩ }
private def fx11_s2 : StreamId := ⟨9111⟩
private def fx11_acts : List Act :=
  [ loginAct hU1 1
  , loginAct hUj 2
  , .ext (.createBundle ⟨1⟩ fx11_bU1 (.priv hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.createExtraStream ⟨1⟩ fx11_bU1.scp fx11_s2)
  , .ext (.appendFact ⟨1⟩ fx11_s2 ⟨1⟩ (.str "s2-pre-grant-secret") [])
  , .ext (.grantAccess ⟨1⟩ fx11_bU1.scp hUj .forwardOnly) ]
private def fx11_W : World := (runActs W0 fx11_acts).getD W0

theorem Fixed_Exploit_11_MultiStreamGrantCutClosed :
    runActs W0 fx11_acts = some fx11_W ∧
    latestVisibleFact (fold testFloor fx11_W.logs) fx11_W.tau (.hum hUj) fx11_s2 ⟨1⟩ = none ∧
    execStep fx11_W (.ext (.readFact ⟨2⟩ fx11_s2 ⟨1⟩)) = none :=
  ⟨rfl, rfl, rfl⟩

-- ### Fixed_Exploit_12: Duplicate intra-step freshIds refused in invokeTool
private def fx12_bU1 : BundleIds := { str := ⟨9120⟩, scp := ⟨9120⟩, vw := ⟨9120⟩, ch := ⟨9120⟩ }
private def fx12_prog : Prog :=
  [ .computePure (.constNat 1) [] ⟨0⟩
  , .submitAsk rootBundle.ch fx2_req (.bilateral hU1 hM1) ⟨0⟩
  , .submitAsk rootBundle.ch fx2_req (.bilateral hU1 hM1) ⟨0⟩ ]
private def fx12_acts : List Act :=
  [ loginAct hU1 1
  , .ext (.createBundle ⟨1⟩ fx12_bU1 (.priv hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨1⟩ fx12_bU1.str ⟨9121⟩ (.code fx12_prog) [] none []) ]
private def fx12_W : World := (runActs W0 fx12_acts).getD W0
private def fx12_h : CapHandle := { defaultCapHandle [] [] with askChans := [(rootBundle.ch, .bilateral hU1 hM1)] }

theorem Fixed_Exploit_12_DuplicateFreshIdsClosed :
    runActs W0 fx12_acts = some fx12_W ∧
    execStep fx12_W (.ext (.invokeTool ⟨1⟩ ⟨9121⟩ fx12_h [1, 1] [])) = none :=
  ⟨rfl, rfl⟩

-- ### Fixed_Exploit_13: Cross-channel FloorObstruction replay refused
private def fx13_b2 : BundleIds := { str := ⟨9130⟩, scp := ⟨9130⟩, vw := ⟨9130⟩, ch := ⟨9130⟩ }
private def fx13_reqObs : TaskReq := { tag := obstructedTag, reqPrims := [primPure], reqExtPrims := [] }
private def fx13_acts : List Act :=
  [ loginAct hM1 1
  , loginAct hU1 2
  , .ext (.createBundle ⟨1⟩ fx13_b2 .pub [] defaultPromoGovPersonal 4 4 none)
  , .ext (.submitAsk ⟨2⟩ rootBundle.ch ⟨1⟩ (.bilateral hU1 hM1) fx13_reqObs (.str "obs1") [])
  , .ext (.submitAsk ⟨2⟩ fx13_b2.ch ⟨1⟩ (.bilateral hU1 hM1) fx13_reqObs (.str "obs2") [])
  , .ext (.recordFloorObstruction ⟨913⟩ rootBundle.ch ⟨1⟩ fx13_reqObs 1) ]
private def fx13_W : World := (runActs W0 fx13_acts).getD W0

theorem Fixed_Exploit_13_CrossChanObstructionReplayClosed :
    runActs W0 fx13_acts = some fx13_W ∧
    execStep fx13_W (.ext (.replyAndTriage ⟨1⟩ fx13_b2.ch ⟨1⟩ (.floorEscalation (.boundObstruction ⟨913⟩)))) = none :=
  ⟨rfl, rfl⟩

/-! ## Part 3 · Regression Verification: All 5/5 Round-2 Exploits Closed (`rev: 3`) -/

-- ### Fixed_R2_1: Multi-scope group `addGroupMember ... .forwardOnly` hides pre-grant secret on `bData.str` & allows post-grant!
private def r2_1_bG : BundleIds := { str := ⟨9210⟩, scp := ⟨9210⟩, vw := ⟨9210⟩, ch := ⟨9210⟩ }
private def r2_1_bData : BundleIds := { str := ⟨9211⟩, scp := ⟨9211⟩, vw := ⟨9211⟩, ch := ⟨9211⟩ }

private def r2_1_preActs : List Act :=
  [ loginAct hU1 1
  , loginAct hUj 2
  , .ext (.createBundle ⟨1⟩ r2_1_bG (.priv hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.createBundle ⟨1⟩ r2_1_bData (.group r2_1_bG.scp) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.appendFact ⟨1⟩ r2_1_bData.str ⟨1⟩ (.str "pre-grant-group-secret") []) ]

private def r2_1_Wpre : World := (runActs W0 r2_1_preActs).getD W0
private def r2_1_Wpost : World :=
  (execStep r2_1_Wpre (.ext (.addGroupMember ⟨1⟩ r2_1_bG.scp hUj .forwardOnly))).getD W0
private def r2_1_Wpost2 : World :=
  (execStep r2_1_Wpost (.ext (.appendFact ⟨1⟩ r2_1_bData.str ⟨2⟩ (.str "post-grant-ok") []))).getD W0

theorem Fixed_Exploit_R2_1_MultiScopeGroupForwardOnlyClosed :
    Reachable W0 r2_1_Wpost2 ∧
    -- Pre-grant secret at seq = 1 is STRICTLY HIDDEN after addGroupMember .forwardOnly!
    canReadFactHuman (fold testFloor r2_1_Wpost.logs) hUj r2_1_bData.str 1 = false ∧
    execStep r2_1_Wpost (.ext (.readFact ⟨2⟩ r2_1_bData.str ⟨1⟩)) = none ∧
    -- Post-grant fact at seq = 2 IS readable!
    latestVisibleFact (fold testFloor r2_1_Wpost2.logs) r2_1_Wpost2.tau (.hum hUj) r2_1_bData.str ⟨2⟩ =
      some (2, .str "post-grant-ok") := by
  have hPre : runActs W0 r2_1_preActs = some r2_1_Wpre := rfl
  have hPost : execStep r2_1_Wpre (.ext (.addGroupMember ⟨1⟩ r2_1_bG.scp hUj .forwardOnly)) = some r2_1_Wpost := rfl
  have hPost2 : execStep r2_1_Wpost (.ext (.appendFact ⟨1⟩ r2_1_bData.str ⟨2⟩ (.str "post-grant-ok") [])) = some r2_1_Wpost2 := rfl
  exact ⟨.tail (.tail (runActs_reachable W0 r2_1_Wpre r2_1_preActs hPre) hPost) hPost2, rfl, rfl, rfl⟩

-- ### Fixed_R2_2: Intra-tool live `l.writeLogs` hides pre-grant writes (both secondary stream `s2` AND multi-write control stream `cs`)!
private def r2_2_bU1 : BundleIds := { str := ⟨9220⟩, scp := ⟨9220⟩, vw := ⟨9220⟩, ch := ⟨9220⟩ }
private def r2_2_s2 : StreamId := ⟨9221⟩
private def r2_2_prog : Prog :=
  [ .computePure (.constNat 777) [] ⟨0⟩
  , .writeFact r2_2_s2 ⟨1⟩ ⟨0⟩
  , .writeFact r2_2_bU1.str ⟨1⟩ ⟨0⟩
  , .writeFact r2_2_bU1.str ⟨2⟩ ⟨0⟩
  , .grantAccess r2_2_bU1.scp hUj .forwardOnly ]
private def r2_2_h : CapHandle :=
  { defaultCapHandle [] [(r2_2_s2, ⟨1⟩), (r2_2_bU1.str, ⟨1⟩), (r2_2_bU1.str, ⟨2⟩)] with managePolicy := [r2_2_bU1.scp] }

private def r2_2_preActs : List Act :=
  [ loginAct hU1 1
  , loginAct hUj 2
  , .ext (.createBundle ⟨1⟩ r2_2_bU1 (.priv hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.createExtraStream ⟨1⟩ r2_2_bU1.scp r2_2_s2)
  , .ext (.publishRev ⟨1⟩ r2_2_bU1.str ⟨9225⟩ (.code r2_2_prog) [] none []) ]

private def r2_2_Wpre : World := (runActs W0 r2_2_preActs).getD W0
private def r2_2_Wpost : World :=
  (execStep r2_2_Wpre (.ext (.invokeTool ⟨1⟩ ⟨9225⟩ r2_2_h [] []))).getD W0
private def r2_2_Wpost2 : World :=
  (execStep r2_2_Wpost (.ext (.appendFact ⟨1⟩ r2_2_s2 ⟨3⟩ (.nat 888) []))).getD W0

theorem Fixed_Exploit_R2_2_IntraToolStaleMatForwardOnlyClosed :
    Reachable W0 r2_2_Wpost2 ∧
    -- ALL pre-grant intra-tool writes (on s2 AND on cs) are STRICTLY HIDDEN from hUj!
    execStep r2_2_Wpost (.ext (.readFact ⟨2⟩ r2_2_s2 ⟨1⟩)) = none ∧
    execStep r2_2_Wpost (.ext (.readFact ⟨2⟩ r2_2_bU1.str ⟨1⟩)) = none ∧
    execStep r2_2_Wpost (.ext (.readFact ⟨2⟩ r2_2_bU1.str ⟨2⟩)) = none ∧
    -- Post-grant fact at s2 seq = 2 IS readable!
    latestVisibleFact (fold testFloor r2_2_Wpost2.logs) r2_2_Wpost2.tau (.hum hUj) r2_2_s2 ⟨3⟩ = some (2, .nat 888) := by
  have hPre : runActs W0 r2_2_preActs = some r2_2_Wpre := rfl
  have hPost : execStep r2_2_Wpre (.ext (.invokeTool ⟨1⟩ ⟨9225⟩ r2_2_h [] [])) = some r2_2_Wpost := rfl
  have hPost2 : execStep r2_2_Wpost (.ext (.appendFact ⟨1⟩ r2_2_s2 ⟨3⟩ (.nat 888) [])) = some r2_2_Wpost2 := rfl
  exact ⟨.tail (.tail (runActs_reachable W0 r2_2_Wpre r2_2_preActs hPre) hPost) hPost2, rfl, rfl, rfl, rfl⟩

-- ### Fixed_R2_3: `UpdatePolicy` narrowing preserves `committedPub` for BOTH S_d-only & :base-only reader/steward agents,
--     WHILE still blocking (i) post-narrowing private facts on S_d, (ii) write-only agents, and (iii) revoked agents!
private def r2_3_bSd : BundleIds := { str := ⟨9230⟩, scp := ⟨9230⟩, vw := ⟨9230⟩, ch := ⟨9230⟩ }
private def r2_3_bDraft : BundleIds := { str := ⟨9231⟩, scp := ⟨9231⟩, vw := ⟨9231⟩, ch := ⟨9231⟩ }
private def r2_3_bM1 : BundleIds := { str := ⟨9232⟩, scp := ⟨9232⟩, vw := ⟨9232⟩, ch := ⟨9232⟩ }
private def r2_3_rD : RevId := ⟨92301⟩
private def r2_3_rExt : RevId := ⟨92302⟩
private def r2_3_rNew : RevId := ⟨92303⟩

private def r2_3_preActs : List Act :=
  [ loginAct hM1 1
  , loginAct hU1 2
  , loginAct hUk 3
  , .ext (.createBundle ⟨2⟩ r2_3_bSd .pub [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨2⟩ r2_3_bSd.str r2_3_rD (.doc (.str "pub-dep")) [] none [])
  , .ext (.createBundle ⟨2⟩ r2_3_bDraft (.bilateral hU1 hM1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨2⟩ r2_3_bDraft.str r2_3_rExt (.doc (.str "base-tool")) [r2_3_rD] none [])
  , .ext (.proposePromotion ⟨2⟩ rootBundle.ch ⟨923⟩ [(⟨923⟩, r2_3_rExt)])
  , .ext (.approvePromotion ⟨1⟩ rootBundle.ch ⟨923⟩ [(⟨923⟩, r2_3_rExt)])
  , .ext (.commitPromotion ⟨1⟩ rootBundle.ch rootBundle.str ⟨923⟩ [(⟨923⟩, r2_3_rExt)] [])
  -- ag2 holds ONLY S_d readData (no :base caps at all!)
  , .ext (.grantDelegation ⟨3⟩ ⟨9231⟩ ag2 [(r2_3_bSd.scp, [.readData])] .standing none)
  -- ag1 holds ONLY :base + bM1 caps (no S_d caps at all!)
  , .ext (.createBundle ⟨1⟩ r2_3_bM1 (.priv hM1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨1⟩ r2_3_bM1.str r2_3_rNew (.doc (.str "uses-base-ext")) [r2_3_rExt] none [])
  , .ext (.grantDelegation ⟨1⟩ ⟨9232⟩ ag1 [(rootBundle.scp, allStewardCaps), (r2_3_bM1.scp, allStewardCaps)] .standing none)
  -- agWriteOnly holds ONLY writeData on bM1 (zero readData anywhere!)
  , .ext (.grantDelegation ⟨1⟩ ⟨9233⟩ agWriteOnly [(r2_3_bM1.scp, [.writeData])] .standing none)
  -- ag3 holds S_d readData then gets REVOKED
  , .ext (.grantDelegation ⟨3⟩ ⟨9234⟩ ag3 [(r2_3_bSd.scp, [.readData])] .standing none)
  , .ext (.revokeDelegation ⟨3⟩ ⟨9234⟩)
  , .ext (.registerWatch ⟨1⟩ ⟨9232⟩ (.watchStream rootBundle.str) (.autoReact ag1 ⟨9232⟩)) ]

private def r2_3_Wbefore : World := (runActs W0 r2_3_preActs).getD W0
private def r2_3_Wafter : World :=
  (execStep r2_3_Wbefore (.ext (.updatePolicy ⟨2⟩ r2_3_bSd.scp (.setVisibility (.priv hU1))))).getD W0
private def r2_3_Wsec : World :=
  (execStep r2_3_Wafter (.ext (.appendFact ⟨2⟩ r2_3_bSd.str ⟨5⟩ (.str "post-narrow-secret") []))).getD W0
private def r2_3_Wtrig : World :=
  (execStep r2_3_Wsec (.ext (.appendFact ⟨1⟩ rootBundle.str ⟨923⟩ (.nat 1) [(⟨9232⟩, 2)]))).getD W0

theorem Fixed_Exploit_R2_3_UpdatePolicyAgentCommittedPubClosed :
    Reachable W0 r2_3_Wtrig ∧
    -- (a) Explicitly S_d-only delegated agent ag2 RETAINS committedPub rD read after S_d narrows
    canReadRev (fold testFloor r2_3_Wsec.logs) r2_3_Wsec.tau (.agt ag2 ⟨9231⟩) r2_3_rD = true ∧
    -- (a') YET ag2 CANNOT read new post-narrowing private fact on S_d!
    latestVisibleFact (fold testFloor r2_3_Wsec.logs) r2_3_Wsec.tau (.agt ag2 ⟨9231⟩) r2_3_bSd.str ⟨5⟩ = none ∧
    -- (b) :base steward agent ag1 (even with ZERO S_d caps!) RETAINS canReadBundle & SUCCEEDS proposePromotion!
    canReadBundle (fold testFloor r2_3_Wtrig.logs) r2_3_Wtrig.tau (.agt ag1 ⟨9232⟩) rootBundle.scp [r2_3_rNew] = true ∧
    (execStep r2_3_Wtrig (.auto (.execReactAgent 0 (.proposePromotion rootBundle.ch ⟨924⟩ [(⟨924⟩, r2_3_rNew)]) []))).isSome = true ∧
    -- (c) Non-ambient floor preserved: write-only agent & revoked agent STILL CANNOT read committedPub rD!
    canReadRev (fold testFloor r2_3_Wsec.logs) r2_3_Wsec.tau (.agt agWriteOnly ⟨9233⟩) r2_3_rD = false ∧
    canReadRev (fold testFloor r2_3_Wsec.logs) r2_3_Wsec.tau (.agt ag3 ⟨9234⟩) r2_3_rD = false := by
  have h1 : runActs W0 r2_3_preActs = some r2_3_Wbefore := rfl
  have h2 : execStep r2_3_Wbefore (.ext (.updatePolicy ⟨2⟩ r2_3_bSd.scp (.setVisibility (.priv hU1)))) = some r2_3_Wafter := rfl
  have h3 : execStep r2_3_Wafter (.ext (.appendFact ⟨2⟩ r2_3_bSd.str ⟨5⟩ (.str "post-narrow-secret") [])) = some r2_3_Wsec := rfl
  have h4 : execStep r2_3_Wsec (.ext (.appendFact ⟨1⟩ rootBundle.str ⟨923⟩ (.nat 1) [(⟨9232⟩, 2)])) = some r2_3_Wtrig := rfl
  exact ⟨.tail (.tail (.tail (runActs_reachable W0 r2_3_Wbefore r2_3_preActs h1) h2) h3) h4,
         rfl, rfl, rfl, rfl, rfl, rfl⟩

-- ### Fixed_R2_4: Intra-tool `[updatePolicy (.setFuelBudget 0), writeFact s]` CANNOT allocate fuel > 0!
private def r2_4_bU1 : BundleIds := { str := ⟨9240⟩, scp := ⟨9240⟩, vw := ⟨9240⟩, ch := ⟨9240⟩ }
private def r2_4_prog : Prog :=
  [ .updatePolicy r2_4_bU1.scp (.setFuelBudget 0)
  , .computePure (.constNat 42) [] ⟨0⟩
  , .writeFact r2_4_bU1.str ⟨1⟩ ⟨0⟩ ]
private def r2_4_h : CapHandle :=
  { defaultCapHandle [] [(r2_4_bU1.str, ⟨1⟩)] with managePolicy := [r2_4_bU1.scp] }

private def r2_4_preActs : List Act :=
  [ loginAct hU1 1
  , .ext (.createBundle ⟨1⟩ r2_4_bU1 (.priv hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.grantDelegation ⟨1⟩ ⟨9240⟩ agA [(r2_4_bU1.scp, [.readData, .writeData])] .standing none)
  , .ext (.registerWatch ⟨1⟩ ⟨9240⟩ (.watchStream r2_4_bU1.str) (.autoReact agA ⟨9240⟩))
  , .ext (.publishRev ⟨1⟩ r2_4_bU1.str ⟨9245⟩ (.code r2_4_prog) [] none []) ]

private def r2_4_Wpre : World := (runActs W0 r2_4_preActs).getD W0
private def r2_4_Wzero : World :=
  (execStep r2_4_Wpre (.ext (.invokeTool ⟨1⟩ ⟨9245⟩ r2_4_h [] []))).getD W0

theorem Fixed_Exploit_R2_4_IntraToolFuelBudgetZeroClosed :
    Reachable W0 r2_4_Wzero ∧
    -- Allocating fuel = 2 (or even fuel = 1!) after intra-tool setFuelBudget 0 is REFUSED!
    execStep r2_4_Wpre (.ext (.invokeTool ⟨1⟩ ⟨9245⟩ r2_4_h [] [(⟨9240⟩, 2)])) = none ∧
    execStep r2_4_Wpre (.ext (.invokeTool ⟨1⟩ ⟨9245⟩ r2_4_h [] [(⟨9240⟩, 1)])) = none ∧
    -- With fuelAllocs = [], tool succeeds with post-state fuelBudget = 0 and phi = 0!
    scopeFuelBudget (fold testFloor r2_4_Wzero.logs) r2_4_bU1.scp = 0 ∧
    phi r2_4_Wzero = 0 := by
  have h1 : runActs W0 r2_4_preActs = some r2_4_Wpre := rfl
  have h2 : execStep r2_4_Wpre (.ext (.invokeTool ⟨1⟩ ⟨9245⟩ r2_4_h [] [])) = some r2_4_Wzero := rfl
  exact ⟨.tail (runActs_reachable W0 r2_4_Wpre r2_4_preActs h1) h2, rfl, rfl, rfl, rfl⟩

/-! ## Part 4 · Exhaustive Independent `#print axioms` Across All 41 Top-Level Theorems -/

#print axioms Softland.Falsify.gear4A_all_pass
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
#print axioms Softland.TheoremsAgents.Safe_AccountableDelegation_Attenuation_And_Cutoff
#print axioms Softland.TheoremsAgents.Reach_MultiHopDelegation_AncestorUsage_And_MidFlightRevoke
#print axioms Softland.TheoremsAgents.Safe_ReactiveQuiescence_And_LinearFuelBound
#print axioms Softland.TheoremsAgents.Reach_CyclicAgentQuiescence_And_FreshTriggerReuse
#print axioms Softland.TheoremsAgents.Safe_SpectrumUniformity
#print axioms Softland.TheoremsAgents.Reach_SpectrumDiversity_CoexistingLayers
#print axioms Softland.AllTheorems.Safe_O14_PolicyUpdatesPreserveFullSafety
#print axioms Softland.TheoremsAgents.Break_M15_1_ForgedExtObs
#print axioms Softland.TheoremsAgents.Break_M15_2_UnpinnedAuth
#print axioms Softland.TheoremsAgents.Break_M15_3_NoScopeTaint
#print axioms Softland.TheoremsAgents.Break_M15_4_NoAncestorUsage
#print axioms Softland.TheoremsAgents.Break_M15_5_NoGrantCut
#print axioms Softland.TheoremsAgents.Break_M15_6_NoCursorClamp
#print axioms Softland.TheoremsAgents.Break_M15_7_NoManifestCheck
#print axioms Softland.TheoremsAgents.Break_M15_8_NoReadBundleGate
#print axioms Softland.TheoremsAgents.Break_M15_9_SelfMintingFuel

-- Verify our own red-team regression theorems depend only on standard Lean axioms
#print axioms testFloor_satisfies_FloorWF
#print axioms Fixed_Exploit_8_And_R2_5_DirectPublishAndBindClosed
#print axioms Fixed_Exploit_R2_1_MultiScopeGroupForwardOnlyClosed
#print axioms Fixed_Exploit_R2_2_IntraToolStaleMatForwardOnlyClosed
#print axioms Fixed_Exploit_R2_3_UpdatePolicyAgentCommittedPubClosed
#print axioms Fixed_Exploit_R2_4_IntraToolFuelBudgetZeroClosed

end Softland.RedTeamCheck
