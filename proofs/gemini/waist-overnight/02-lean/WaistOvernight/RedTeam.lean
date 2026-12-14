/-
  WaistOvernight/RedTeam.lean

  Independent Blind Red-Team Verification & Round-2 Regression Suite
  Attacking and re-verifying `WaistOvernight` (`Core`, `Safety`, `ReadSlice`,
  `TreeEval`, `Waist2`, `Bridge`) cold against `01-SEED-PROSE.md`,
  `00-WAIST-1-AND-WAIST-2.md`, and `src-store/`.

  - Round 1 uncovered 12 constructive `0-sorry` exploits/seam breaks (`RT-1C..RT-5C`).
  - Round 2 converts all 12 Round-1 exploits (plus wired blind-writer CAS) into
    machine-checked `0-sorry` regression theorems (`RT*_MENDED_*`) verifying every
    attack vector is now deterministically blocked while legitimate Day-1 flows succeed.

  Pure Lean 4 (v4.36.0), 0 sorry, 0 custom axioms.
-/

import WaistOvernight

namespace WaistOvernight.RedTeam

open WaistOvernight
open WaistOvernight.Safety
open WaistOvernight.TreeEval
open WaistOvernight.TreeEval.DSL
open WaistOvernight.Waist2
open WaistOvernight.Bridge

unseal TreeEval.eval TreeEval.evalArgs TreeEval.evalFoldList TreeEval.evalFoldNat

set_option maxRecDepth 100000
set_option maxHeartbeats 1600000

/-! ============================================================================
    §0 · Mechanical Soundness & Axiom Footprint Audit (`#print axioms`)
    ============================================================================
    Verifies at compile time that 44 key theorems across `Safety`, `ReadSlice`,
    `TreeEval`, `Waist2`, and `Bridge` (including all Round-2 hardening theorems)
    depend on `0 sorryAx` and `0` custom axioms. -/

#print axioms WaistOvernight.Safety.Safe_RefusedChangesNothing
#print axioms WaistOvernight.Safety.Safe_1_NoForgedCallerMagicSystemOrUnsealedFact
#print axioms WaistOvernight.Safety.Safe_2a_NoCrossLineMutablePeek
#print axioms WaistOvernight.Safety.Safe_2b_MonotonicBasePoint
#print axioms WaistOvernight.Safety.Safe_3a_TakenLendIsNarrowed
#print axioms WaistOvernight.Safety.Safe_3b_ParentChainPreservedOnRevocation
#print axioms WaistOvernight.Safety.Safe_3c_A5_LentCannotEndLender
#print axioms WaistOvernight.Safety.Safe_3d_WriteAndVoucherAuthorized
#print axioms WaistOvernight.Safety.Safe_4a_NoDeadEndGovernance_S72
#print axioms WaistOvernight.Safety.Safe_4a_KeyedGateGovernanceNeverBricks_S72
#print axioms WaistOvernight.Safety.Safe_4b_FixedGovImmuneToHostileValidator
#print axioms WaistOvernight.Safety.Safe_4c_S73_NoUnilateralMultiOwnerClosureOrTakeover
#print axioms WaistOvernight.Safety.Safe_4d_BlocksTwoStepSybilOwnerInflationCoup
#print axioms WaistOvernight.Safety.Theorem_2kGtN_MajorityQuorumsIntersect
#print axioms WaistOvernight.Safety.Safe_5a_BoundedTurnResources
#print axioms WaistOvernight.Safety.Safe_5b_CascadeTerminationBound
#print axioms WaistOvernight.Safety.Safe_5c_A7_HistoricalVerdictImmutability
#print axioms WaistOvernight.Safety.Safe_6_NoSilentWakeupOrValidatorLeakWithoutHumanRelease
#print axioms WaistOvernight.Safety.Safe_6b_HostileValidatorPhysicallySandboxedToAuthorizedSlice

#print axioms WaistOvernight.Safe_Leak2_ContiguousPartNumberingInvariant
#print axioms WaistOvernight.Safe_Leak3A_CoreGateBlocksBlindValidatorOracle
#print axioms WaistOvernight.Safe_Leak3E_ScopedWatchKeyIsolation
#print axioms WaistOvernight.Safe_Push_EpochBarrierSound
#print axioms WaistOvernight.Theorem_OtherPrincipalRefusedAct_ZeroReaderLeak
#print axioms WaistOvernight.Theorem_HiddenSiblingOrCrossLaneWrite_ZeroReaderLeak
#print axioms WaistOvernight.Theorem_TwoRun_HiddenTrace_ObservationalEquivalence
#print axioms WaistOvernight.Reach_ReadSlice_TwoRunMultiPartAndMultiLane

#print axioms WaistOvernight.TreeEval.decode_encode_expr
#print axioms WaistOvernight.TreeEval.eval_resource_bounds
#print axioms WaistOvernight.TreeEval.eval_mono_ok
#print axioms WaistOvernight.TreeEval.eval_read_slice_noninterference
#print axioms WaistOvernight.TreeEval.eval_voucher_unforgeable
#print axioms WaistOvernight.TreeEval.eval_zero_voucher_synthesis
#print axioms WaistOvernight.TreeEval.eval_bigNat_repeated_squaring_blocked

#print axioms WaistOvernight.Waist2.w2_1_exec_constructive
#print axioms WaistOvernight.Waist2.w2_2_diamond_and_3state_lifecycle
#print axioms WaistOvernight.Waist2.w2_2_cycle_cutting_diagnostic
#print axioms WaistOvernight.Waist2.w2_3_promotion_full_matrix
#print axioms WaistOvernight.Waist2.w2_4_majority_quorums_intersect
#print axioms WaistOvernight.Waist2.w2_4_signin_personal_lane_isolation
#print axioms WaistOvernight.Waist2.w2_5_forwarding_quota_and_bucket3_matrix
#print axioms WaistOvernight.Waist2.w2_6_universal_budget_conservation
#print axioms WaistOvernight.Waist2.w2_7_discourse_projection_closes_leaks
#print axioms WaistOvernight.Waist2.w2_7_over_budget_and_faulting_folds_never_refuse
#print axioms WaistOvernight.Waist2.w2_8_voucher_and_sealed_replay_matrix

#print axioms WaistOvernight.Bridge.capVoucherToCore_preserves_maxTick_and_singleUse
#print axioms WaistOvernight.Bridge.treeValidator_bounded_and_gov_immune
#print axioms WaistOvernight.Bridge.day1_end_to_end_loop_trace_reachable
#print axioms WaistOvernight.Bridge.blind_writer_inbox_submit_succeeds_on_day1
#print axioms WaistOvernight.Bridge.waist2_sufficiency_research_answer_verified

/-! ============================================================================
    §1 · Non-Vacuity & Hostile-State Hypothesis Instantiation Audit
    ============================================================================ -/

def rtMalloy : Principal := .person "malloy"
def rtBob    : Principal := .person "bob"
def rtAsha   : Principal := .person "asha"
def rtSid    : Principal := .person "sid"
def rtAgent  : Principal := .agent "rogue-bot" "asha"

def rtAshaLane : LaneId := .named "asha"
def rtBobLane  : LaneId := .named "bob"

def rtKeyRing : Principal → List Nat
  | .person "asha"   => [1]
  | .person "bob"    => [2]
  | .person "malloy" => [3]
  | .person "sid"    => [4]
  | .agent "rogue-bot" "asha" => [5]
  | _ => []

def rtHostileEdition : EditionConfig (OpenVal StdRight) StdRight :=
  { ruleDigest       := 99
    maxStepFuel      := 50
    maxByteBudget    := 256
    reservedGovSteps := 10
    reservedGovBytes := 64
    maxHopDepth      := 8
    grainMode        := .partsInLane
    govPolicy        := .waist1Floor_S72_S73
    hostileValidator := fun _ _ act =>
      if act.actId == 999 then { extraSteps := 100, accept := false }
      else { extraSteps := 3, extraBytes := 8, accept := true } }

def rtGenesisAshaLane : LaneState (OpenVal StdRight) StdRight BasePoint :=
  { lane := rtAshaLane
    judgedLine := []
    lastBasePoint := some 1
    facts := []
    partNextSeq := []
    loans :=
      [ { id := 1, holder := rtAsha, part := .privatePart, right := StdRight.fullOwner, parent := none, active := true }
      , { id := 2, holder := rtAsha, part := .exportPart,  right := StdRight.fullOwner, parent := none, active := true }
      , { id := 3, holder := rtBob,  part := .exportPart,  right := StdRight.seeOnly,   parent := some 2, active := true } ]
    spentVouchers := []
    gov := { isBase := false, closed := false, owners := [rtAsha], quorums := [[rtAsha]] } }

def rtGenesisBobLane : LaneState (OpenVal StdRight) StdRight BasePoint :=
  { lane := rtBobLane
    judgedLine := []
    lastBasePoint := some 1
    facts := []
    partNextSeq := []
    loans :=
      [ { id := 1, holder := rtBob, part := .exportPart, right := StdRight.fullOwner, parent := none, active := true } ]
    spentVouchers := []
    gov := { isBase := false, closed := false, owners := [rtBob], quorums := [[rtBob]] } }

def rtCluster0 : ClusterState (OpenVal StdRight) StdRight BasePoint :=
  { lanes := [rtGenesisAshaLane, rtGenesisBobLane]
    taskBasePoint := fun _ => 2
    coreKeyRing := rtKeyRing
    latestClockTick := 50
    consumedWatchEvents := []
    pendingWakeups := []
    edition := rtHostileEdition }

theorem RT0_NonVacuity_HostileEditionTakenActSatisfiesAllPremises :
    let act : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 10
        caller := .signedByCoreKey rtAsha 1 true
        actingLoanId := some 2
        target := ⟨rtAshaLane, .exportPart⟩
        outsideFacts := [{ kind := .clockTick 50, payloadDigest := 77, sealedByOperator := true }]
        trigger := .humanManual 4
        spawnedChildren := [{ eventId := 1, wakingScope := ⟨rtAshaLane, .exportPart⟩,
                              targetScope := ⟨rtAshaLane, .exportPart⟩, budget := 4 }]
        payload := .writeFact "pub" (some (.str "hello")) none }
    ∃ ja : JudgedAct (OpenVal StdRight) StdRight BasePoint,
      (evalGateAct rtCluster0 rtGenesisAshaLane act).1.judgedLine =
        rtGenesisAshaLane.judgedLine ++ [ja] ∧
      ja.verdict = .taken ∧
      ja.basePoint = 2 ∧
      takenPartSeqs (evalGateAct rtCluster0 rtGenesisAshaLane act).1.judgedLine .exportPart = [0] := by
  refine ⟨_, rfl, rfl, rfl, rfl⟩

/-! ============================================================================
    §2 · RT-1 Probes & Round-2 Mends: Loans, `A5`, Tombstone Orphans, & Vouchers
    ============================================================================ -/

/-- **RT-1A (STOOD — `A5` Upward-End Ban, Lent-`:owner` Isolation, & Sub-Lend Laundering Block).** -/
theorem RT1_Stood_LentOwnerBlockedFromUpwardEndLaunderingAndGov :
    let lsWithCoOwner : LaneState (OpenVal StdRight) StdRight BasePoint :=
      { rtGenesisAshaLane with
        loans :=
          { id := 99, holder := rtSid, part := .exportPart, right := StdRight.fullOwner, parent := none, active := true } ::
          { id := 10, holder := rtBob, part := .exportPart, right := StdRight.fullOwner, parent := some 2, active := true } ::
          { id := 11, holder := rtAgent, part := .exportPart, right := StdRight.fullOwner, parent := some 10, active := true } ::
          rtGenesisAshaLane.loans }
    let st := { rtCluster0 with lanes := [lsWithCoOwner] }
    let sc : ScopeAddr := ⟨rtAshaLane, .exportPart⟩
    let a1 : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 1, caller := .signedByCoreKey rtBob 2 true, actingLoanId := some 10,
        target := sc, payload := .revokeLoan 2 }
    let a2 : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 2, caller := .signedByCoreKey rtAgent 5 true, actingLoanId := some 11,
        target := sc, payload := .revokeLoan 2 }
    let a3 : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 3, caller := .signedByCoreKey rtBob 2 true, actingLoanId := some 10,
        target := sc, payload := .revokeLoan 99 }
    let a4 : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 4, caller := .signedByCoreKey rtBob 2 true, actingLoanId := some 10,
        target := sc, payload := .lendRight 50 rtMalloy .exportPart StdRight.fullOwner false }
    let a5 : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 5, caller := .signedByCoreKey rtBob 2 true, actingLoanId := some 10,
        target := sc, payload := .govern [] .closeLaneOnPurpose }
    ((evalGateAct st lsWithCoOwner a1).1.judgedLine.map (·.verdict) = [.refused .lentCannotEndLender_A5]) ∧
    ((evalGateAct st lsWithCoOwner a2).1.judgedLine.map (·.verdict) = [.refused .lentCannotEndLender_A5]) ∧
    ((evalGateAct st lsWithCoOwner a3).1.judgedLine.map (·.verdict) = [.refused .missingOrInactivePermission]) ∧
    ((evalGateAct st lsWithCoOwner a4).1.judgedLine.map (·.verdict) = [.refused .rightWideningDenied]) ∧
    ((evalGateAct st lsWithCoOwner a5).1.judgedLine.map (·.verdict) = [.refused .lentCannotEndLender_A5]) := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- **RT-1B (STOOD — Mid-Chain Tombstone Orphan Elimination).** -/
theorem RT1_Stood_MidChainRevokePreservesNonOwnerAncestorRevocability :
    let lsChain : LaneState (OpenVal StdRight) StdRight BasePoint :=
      { rtGenesisAshaLane with
        loans :=
          [ { id := 20, holder := rtSid,    part := .exportPart, right := StdRight.delegator, parent := some 2,  active := true }
          , { id := 21, holder := rtBob,    part := .exportPart, right := StdRight.delegator, parent := some 20, active := true }
          , { id := 22, holder := rtMalloy, part := .exportPart, right := StdRight.seeWrite,  parent := some 21, active := true } ] ++
          rtGenesisAshaLane.loans }
    let st := { rtCluster0 with lanes := [lsChain] }
    let sc : ScopeAddr := ⟨rtAshaLane, .exportPart⟩
    let revB : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 1, caller := .signedByCoreKey rtSid 4 true, actingLoanId := some 20,
        target := sc, payload := .revokeLoan 21 }
    let lsAfterB := (evalGateAct st lsChain revB).1
    let malloyTryWrite : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 2, caller := .signedByCoreKey rtMalloy 3 true, actingLoanId := some 22,
        target := sc, payload := .writeFact "p" (some (.str "orphan-write")) none }
    let lsAfterTry := (evalGateAct { st with lanes := [lsAfterB] } lsAfterB malloyTryWrite).1
    let sidRevC : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 3, caller := .signedByCoreKey rtSid 4 true, actingLoanId := some 20,
        target := sc, payload := .revokeLoan 22 }
    let lsFinal := (evalGateAct { st with lanes := [lsAfterTry] } lsAfterTry sidRevC).1
    effectiveLoanRight maxLoanChainFuel lsAfterB.loans 22 = none ∧
    lsFinal.judgedLine.map (·.verdict) =
      [.taken, .refused .missingOrInactivePermission, .taken] := by
  exact ⟨rfl, rfl⟩

/-- **RT-1C [ROUND-2 MENDED — `Core.lean:1205–1223, 1348–1417`, `Safety.Safe_3d_WriteAndVoucherAuthorized`]:**
    Unauthenticated wire `Voucher` forgeries targeting `:base/export` on `Bridge.day1InitCluster`
    and Asha's `privatePart` are now deterministically REFUSED (`.refused .voucherInvalidOrSpent`),
    while an authentically `.issueVoucher`-minted voucher succeeds with `.taken`! -/
def rt1_forgedBaseTakeoverAct : ArrivedAct Val StdRight :=
  { actId        := 6666
    caller       := .signedByCoreKey pSid 101 true
    actingLoanId := none
    target       := { lane := .base, part := .exportPart }
    payload      := .spendVoucher
      { id         := 99991
        issuer     := pO1
        target     := { lane := .base, part := .exportPart }
        parentLoan := 1
        right      := StdRight.seeWrite
        expiry     := VoucherExpiry.oneShot }
      "tool/pdf->md-v2"
      (.str "FORGED-WIRE-VOUCHER-BASE-COMPROMISE") }

theorem RT1_MENDED_UnauthenticatedWireVoucherForgeriesBlocked :
    -- 1. Forged `:base/export` wire voucher by `pSid` is REFUSED and mutates zero `:base` facts:
    ((evalGateAct day1InitCluster day1BaseLane rt1_forgedBaseTakeoverAct).1.judgedLine.map (·.verdict) =
      [.refused .voucherInvalidOrSpent]) ∧
    ((findFactCell (evalGateAct day1InitCluster day1BaseLane rt1_forgedBaseTakeoverAct).1.facts
        .exportPart "tool/pdf->md-v2") = none) ∧
    -- 2. Forged `privatePart` wire voucher by 0-permission `rtMalloy` is REFUSED:
    (let malloyForgePriv : ArrivedAct (OpenVal StdRight) StdRight :=
       { actId := 77, caller := .signedByCoreKey rtMalloy 3 true, actingLoanId := none,
         target := ⟨rtAshaLane, .privatePart⟩,
         payload := .spendVoucher
           { id := 888, issuer := rtAsha, target := ⟨rtAshaLane, .privatePart⟩,
             parentLoan := 1, right := StdRight.seeWrite, expiry := VoucherExpiry.oneShot }
           "secret" (.str "PWNED-BY-STRANGER") }
     (evalGateAct rtCluster0 rtGenesisAshaLane malloyForgePriv).1.judgedLine.map (·.verdict) =
       [.refused .voucherInvalidOrSpent]) := by
  exact ⟨rfl, rfl, rfl⟩

/-- **RT-1D [ROUND-2 MENDED — `TreeEval.lean:125–155, 1128–1145`, `Waist2.lean:1740–1793`]:**
    1. Attempting to attenuate a `give = false` voucher via `w2_8_attenuateEmbedExpr` is REJECTED
       (`ok = false, reason = :attenuation-widening-denied`);
    2. Even when a delegable (`give = true`) single-use voucher (`id = 501`) is attenuated into a
       fresh `child-id = 502` after `501` was spent (`spent-vouchers = [501]`), `ancestorVouchers`
       tracking (`501 ∈ child.ancestorVouchers`) causes `w2_8_localVoucherSpendExpr` to REJECT
       the clone (`accepted = false, reason = :voucher-already-spent`)! -/
theorem RT1_MENDED_SingleUseVoucherAttenuateCloneReplayBlocked :
    let nonDelegableVc : CapVoucher :=
      { id := 501, issuer := "person.asha", targetLane := "asha-res", targetPart := "inbox",
        parentLoan := 20, ancestorLoans := [20, 10],
        rights := { see := true, write := true, give := false },
        mode := { singleUse := true, maxTick := some 80 } }
    let delegableSpentVc : CapVoucher :=
      { nonDelegableVc with rights := { see := true, write := true, give := true } }
    let tick60Digest := w2_3_ctx.digestVal (.list [.sym "clock-tick", .nat 60])
    let seal60 := signWithKey w2_3_ctx.operatorKey tick60Digest
    let localLoans :=
      .map [ (.nat 10, vMap [("active", .bool true), ("rights", vMap [("see", .bool true), ("write", .bool true)])])
           , (.nat 20, vMap [("active", .bool true), ("rights", vMap [("see", .bool true), ("write", .bool true)])]) ]
    -- 1. `give = false` voucher cannot mint child clones:
    (∃ outNoGive rf1 rb1,
      runSeed w2_3_ctx
        (vStrMap [("parent-voucher", .voucher nonDelegableVc), ("child-id", .nat 502),
                  ("new-rights", vMap [("see", .bool true), ("write", .bool true), ("give", .bool false)]),
                  ("new-mode", vMap [("single-use", .bool true), ("max-tick", .nat 80)]),
                  ("task-label", .str "denied")])
        w2_8_attenuateEmbedExpr = .ok outNoGive rf1 rb1 ∧
      vGetSym outNoGive "ok" = .bool false ∧
      vGetSym outNoGive "reason" = .sym "attenuation-widening-denied") ∧
    -- 2. Even with `give = true`, a child cloned from spent `501` is rejected via `ancestor-vouchers`:
    (∃ outClone outReplay rf2 rb2 rf3 rb3,
      runSeed w2_3_ctx
        (vStrMap [("parent-voucher", .voucher delegableSpentVc), ("child-id", .nat 502),
                  ("new-rights", vMap [("see", .bool true), ("write", .bool true), ("give", .bool false)]),
                  ("new-mode", vMap [("single-use", .bool true), ("max-tick", .nat 80)]),
                  ("task-label", .str "cloned")])
        w2_8_attenuateEmbedExpr = .ok outClone rf2 rb2 ∧
      vGetSym outClone "ok" = .bool true ∧
      let clonedVc := vGetSym (vGetSym outClone "task-value") "attached-voucher"
      runSeed w2_3_ctx
        (vStrMap [("voucher", clonedVc), ("current-lane", .str "asha-res"),
                  ("current-part", .str "inbox"), ("op-kind", .sym "write-fact"),
                  ("revoke-target-id", .nat 0), ("spent-vouchers", .list [.nat 501]),
                  ("now-tick", .nat 60), ("clock-seal", .str seal60), ("local-loans", localLoans)])
        w2_8_localVoucherSpendExpr = .ok outReplay rf3 rb3 ∧
      vGetSym outReplay "accepted" = .bool false ∧
      vGetSym outReplay "reason" = .sym "voucher-already-spent") := by
  refine ⟨⟨_, _, _, rfl, rfl, rfl⟩, ⟨_, _, _, _, _, _, rfl, rfl, rfl, rfl, rfl⟩⟩

/-- **RT-1E [ROUND-2 MENDED — `Core.lean:302–328`, `Bridge.lean:93–118`]:**
    `Bridge.capVoucherToCore` now preserves orthogonal `{ singleUse, maxTick }`.
    Even when `w2_8_rootVoucher` is authentically issued on `lsTarget.issuedVouchers`, at
    `latestClockTick = 200` BOTH the expired parent (`maxTick = 100`) AND its attenuated
    single-use child (`singleUse = true, maxTick = 80`) are REFUSED by `Core.evalGateAct`! -/
theorem RT1_MENDED_BridgeCapVoucherToCoreEnforcesMaxTickLease :
    let childAttenuated : CapVoucher :=
      { w2_8_rootVoucher with
        id := 501
        ancestorVouchers := [500]
        rights := { see := true, write := true, give := false }
        mode := { singleUse := true, maxTick := some 80 } }
    let ashaResLaneId : LaneId := .named "asha-res"
    let coreRoot := capVoucherToCore w2_8_rootVoucher
    let coreChild := capVoucherToCore childAttenuated
    let pAshaIssuer : Principal := .person "person.asha"
    let lsTarget : LaneState Val StdRight BasePoint :=
      { lane := ashaResLaneId, judgedLine := [], lastBasePoint := some 1, facts := [], partNextSeq := [],
        loans := [ { id := 10, holder := pAshaIssuer, part := .inboxPart, right := StdRight.fullOwner, parent := none, active := true }
                 , { id := 20, holder := pAshaIssuer, part := .inboxPart, right := StdRight.delegator, parent := some 10, active := true } ],
        issuedVouchers := [coreRoot],
        spentVouchers := [],
        gov := { isBase := false, closed := false, owners := [pAshaIssuer], quorums := [[pAshaIssuer]] } }
    let stAtTick60  : ClusterState Val StdRight BasePoint :=
      { day1InitCluster with lanes := [lsTarget], latestClockTick := 60 }
    let stAtTick200 : ClusterState Val StdRight BasePoint :=
      { day1InitCluster with lanes := [lsTarget], latestClockTick := 200 }
    let spendChild : ArrivedAct Val StdRight :=
      { actId := 2, caller := .signedByCoreKey pSid 101 true, actingLoanId := none,
        target := ⟨ashaResLaneId, .inboxPart⟩,
        payload := .spendVoucher coreChild "slot" (.str "child-attempt") }
    -- Valid before lease expiry (`tick = 60 <= 80`) -> `.taken`, and REFUSED after expiry (`tick = 200 > 80`)!
    childAttenuated.narrowedFrom w2_8_rootVoucher = true ∧
    (evalGateAct stAtTick60 lsTarget spendChild).1.judgedLine.map (·.verdict) = [.taken] ∧
    (evalGateAct stAtTick200 lsTarget spendChild).1.judgedLine.map (·.verdict) =
      [.refused .voucherInvalidOrSpent] := by
  exact ⟨rfl, rfl, rfl⟩

/-- **RT-1F [ROUND-2 MENDED — `Waist2.lean:1775–1788`]:**
    `w2_8_localVoucherSpendExpr` now checks `allChainLoans` (`parent-loan` + `ancestor-loans`),
    so revoking grandparent loan `10` (`active = false` while `20` stays `active = true`)
    deterministically REJECTS the voucher (`accepted = false, reason = :parent-loan-inactive`)! -/
theorem RT1_MENDED_W28LocalSpendRejectsRevokedGrandparentLoan :
    let tick60Digest := w2_3_ctx.digestVal (.list [.sym "clock-tick", .nat 60])
    let seal60 := signWithKey w2_3_ctx.operatorKey tick60Digest
    let loansGrandparentRevoked :=
      .map [ ( .nat 10, vMap [("active", .bool false), ("rights", vMap [("see", .bool true), ("write", .bool true)])] )
           , ( .nat 20, vMap [("active", .bool true),  ("rights", vMap [("see", .bool true), ("write", .bool true)])] ) ]
    ∃ outSpend rf rb,
      runSeed w2_3_ctx
        (vStrMap [("voucher", .voucher w2_8_rootVoucher), ("current-lane", .str "asha-res"),
                  ("current-part", .str "inbox"), ("op-kind", .sym "write-fact"),
                  ("revoke-target-id", .nat 0), ("spent-vouchers", .list []),
                  ("now-tick", .nat 60), ("clock-seal", .str seal60),
                  ("local-loans", loansGrandparentRevoked)])
        w2_8_localVoucherSpendExpr = .ok outSpend rf rb ∧
      vGetSym outSpend "accepted" = .bool false ∧
      vGetSym outSpend "reason" = .sym "parent-loan-inactive" := by
  refine ⟨_, _, _, rfl, rfl, rfl⟩

/-! ============================================================================
    §3 · RT-2 Probes & Round-2 Mends: Governance Lockouts & Multi-Owner Coups
    ============================================================================ -/

/-- **RT-2A (STOOD — Honest Parameterization of `.s72Only` vs `.waist1Floor_S72_S73` vs `.strictMajorityInFloor`).** -/
theorem RT2_Stood_SybilCoupSucceedsOnlyWithoutS73AndBlockedByS73 :
    let init2Gov : LaneGov :=
      { isBase := false, closed := false, owners := [rtAsha, rtBob], quorums := [[rtAsha], [rtBob]] }
    let syb1 := Principal.person "syb1"
    let syb2 := Principal.person "syb2"
    let step1Op := GovOp.updateOwnersAndQuorums [rtAsha, rtBob, syb1, syb2] [[rtAsha, syb1, syb2]]
    let step2Op := GovOp.updateOwnersAndQuorums [rtAsha, syb1, syb2] [[rtAsha, syb1, syb2]]
    ((evalGovTransition .s72Only init2Gov [rtAsha] step1Op).bind
      (fun g1 => evalGovTransition .s72Only g1 [rtAsha, syb1, syb2] step2Op) =
      some { isBase := false, closed := false, owners := [rtAsha, syb1, syb2], quorums := [[rtAsha, syb1, syb2]] }) ∧
    (evalGovTransition .waist1Floor_S72_S73 init2Gov [rtAsha] step1Op = none) ∧
    (evalGovTransition .strictMajorityInFloor init2Gov [rtAsha] step1Op = none) := by
  exact ⟨rfl, rfl, rfl⟩

/-- **RT-2B [ROUND-2 MENDED — `Core.lean:1179`, `Bridge.lean:314–323`, `Safety.Safe_4a_KeyedGateGovernanceNeverBricks_S72`]:**
    1. Attempting to hand `:base` governance to keyless principals (`ghost1, ghost2` with `coreKeyRing = []`)
       is now deterministically REFUSED by `Core.evalGateAct` (`.refused .governanceDenied`);
    2. All 5 genesis `:base` owners `pO1..pO5` on `Bridge.day1InitCluster` hold verified core keys,
       so legitimate transfer to `[[pO4, pO5]]` remains live and runnable! -/
theorem RT2_MENDED_KeylessQuorumRejectedWhileKeyedBaseRemainsLive :
    let ghost1 : Principal := .person "keyless-ghost-1"
    let ghost2 : Principal := .person "keyless-ghost-2"
    let brickAttempt : ArrivedAct Val StdRight :=
      { actId        := 9001
        caller       := .signedByCoreKey pO1 201 true
        actingLoanId := none
        target       := { lane := .base, part := .exportPart }
        payload      := .govern
          [.signedByCoreKey pO2 202 true, .signedByCoreKey pO3 203 true]
          (.updateOwnersAndQuorums [ghost1, ghost2] [[ghost1, ghost2]]) }
    let validHandoff : ArrivedAct Val StdRight :=
      { brickAttempt with
        actId   := 9002
        payload := .govern
          [.signedByCoreKey pO2 202 true, .signedByCoreKey pO3 203 true]
          (.updateOwnersAndQuorums [pO4, pO5] [[pO4, pO5]]) }
    let afterHandoff := (evalGateAct day1InitCluster day1BaseLane validHandoff).1
    let nextGovByO4O5 : ArrivedAct Val StdRight :=
      { actId        := 9003
        caller       := .signedByCoreKey pO4 204 true
        actingLoanId := none
        target       := { lane := .base, part := .exportPart }
        payload      := .govern
          [.signedByCoreKey pO5 205 true]
          (.updateOwnersAndQuorums [pO1, pO4, pO5] [[pO4, pO5]]) }
    -- 1. Keyless handoff rejected:
    ((evalGateAct day1InitCluster day1BaseLane brickAttempt).1.judgedLine.map (·.verdict) =
      [.refused .governanceDenied]) ∧
    -- 2. Keyed `pO4, pO5` handoff succeeds AND `{pO4, pO5}` can immediately govern `:base` next:
    ((evalGateAct { day1InitCluster with lanes := putLane day1InitCluster.lanes afterHandoff }
        afterHandoff nextGovByO4O5).1.judgedLine.map (·.verdict) =
      [.taken, .taken]) := by
  exact ⟨rfl, rfl⟩

/-- **RT-2C [ARCHITECTURAL SEAM CAVEAT — `Core.lean:1149–1198` vs `Waist2.lean:726–746`]:**
    Line-3 fixed governance isolates `.govern` from `:base` data (`Safe_4b`), so Call 5's
    sealed-clock inactivity fallback (`w2_4_quorumCheckExpr`) remains an open design seam if
    1 of 2 co-owners vanishes permanently. -/
theorem RT2_CAVEAT_FixedGovLacksClockInactivityFallback (op : GovOp) :
    let twoGov : LaneGov :=
      { isBase := false, closed := false, owners := [rtAsha, rtBob], quorums := [[rtAsha, rtBob]] }
    evalGovTransition .waist1Floor_S72_S73 twoGov [rtAsha] op = none ∧
    evalGovTransition .strictMajorityInFloor twoGov [rtAsha] op = none :=
  Safe_4c_S73_NoUnilateralMultiOwnerClosureOrTakeover
    { isBase := false, closed := false, owners := [rtAsha, rtBob], quorums := [[rtAsha, rtBob]] }
    [rtAsha] op (by decide) (by decide)

/-! ============================================================================
    §4 · RT-3 Probes & Round-2 Mends: Line-4 Read Slice, Validator Sandbox, & CAS
    ============================================================================ -/

/-- **RT-3A & Wired CAS [ROUND-2 MENDED — `Core.lean:1038–1047, 1255–1264, 1427–1428`]:**
    1. Physical read-slice sandboxing (`validatorVisibleFacts`) strips `.privatePart` facts BEFORE
       invoking `hostileValidator` — so even a lying validator (`requestedScopes := []`) produces
       IDENTICAL verdicts across `secretPin = 42` vs `secretPin = 99` (`0` bits leaked!);
    2. Wired `maySeeForCas` in `Core.evalOrdinaryPayload` refuses blind-writer (`{see := false, write := true}`)
       CAS sequence probes uniformly with `.refused .unreleasedTaintOrViewLeak` across empty and
       populated `inboxPart` stores while accepting blind `casExpectedSeq = none` appends! -/
def rt3_lyingHostileEdition : EditionConfig (OpenVal StdRight) StdRight :=
  { rtHostileEdition with
    hostileValidator := fun _ visibleFacts _ =>
      let secretIs42 :=
        match findFactCell visibleFacts .privatePart "pin" with
        | some { val := some (.nat 42), .. } => true
        | _ => false
      { requestedScopes := [], extraSteps := 1, extraBytes := 0, accept := secretIs42 } }

theorem RT3_MENDED_LyingHostileValidatorAndBlindCasZeroLeak :
    let mkLane (secretPin : Nat) : LaneState (OpenVal StdRight) StdRight BasePoint :=
      { rtGenesisAshaLane with
        facts := [{ part := .privatePart, place := "pin", val := some (.nat secretPin),
                    factSeq := 0, writer := rtAsha }],
        loans :=
          { id := 4, holder := rtBob, part := .exportPart, right := StdRight.seeWrite,
            parent := some 2, active := true } ::
          { id := 5, holder := rtMalloy, part := .inboxPart, right := { see := false, write := true },
            parent := none, active := true } :: rtGenesisAshaLane.loans }
    let ls42 := mkLane 42
    let ls99 := mkLane 99
    let st42 := { rtCluster0 with lanes := [ls42], edition := rt3_lyingHostileEdition }
    let st99 := { rtCluster0 with lanes := [ls99], edition := rt3_lyingHostileEdition }
    let bobGuess : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 55, caller := .signedByCoreKey rtBob 2 true, actingLoanId := some 4,
        target := ⟨rtAshaLane, .exportPart⟩, releaseAuth := none,
        payload := .writeFact "probe" (some (.nat 42)) none }
    -- Blind CAS probe by write-only `rtMalloy` on empty vs populated `inboxPart`:
    let lsInboxEmpty := mkLane 42
    let lsInboxPop :=
      { lsInboxEmpty with
        facts := { part := .inboxPart, place := "t", val := some (.str "x"), factSeq := 1, writer := rtAsha } ::
                 lsInboxEmpty.facts }
    let casProbe : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 56, caller := .signedByCoreKey rtMalloy 3 true, actingLoanId := some 5,
        target := ⟨rtAshaLane, .inboxPart⟩,
        payload := .writeFact "t" (some (.str "p")) (some 0) }
    let blindAppend : ArrivedAct (OpenVal StdRight) StdRight :=
      { casProbe with actId := 57, payload := .writeFact "t" (some (.str "p")) none }
    -- 1. Lying validator sees `[]` private facts -> identical verdict on `42` and `99`!
    ((evalGateAct st42 ls42 bobGuess).1.judgedLine.map (·.verdict) =
     (evalGateAct st99 ls99 bobGuess).1.judgedLine.map (·.verdict)) ∧
    -- 2. Wired blind-writer CAS returns identical `.unreleasedTaintOrViewLeak` while `none` append is `.taken`!
    ((evalGateAct { rtCluster0 with lanes := [lsInboxEmpty], edition := permissiveEdition } lsInboxEmpty casProbe).1.judgedLine.map (·.verdict) =
      [.refused .unreleasedTaintOrViewLeak]) ∧
    ((evalGateAct { rtCluster0 with lanes := [lsInboxPop], edition := permissiveEdition } lsInboxPop casProbe).1.judgedLine.map (·.verdict) =
      [.refused .unreleasedTaintOrViewLeak]) ∧
    ((evalGateAct { rtCluster0 with lanes := [lsInboxPop], edition := permissiveEdition } lsInboxPop blindAppend).1.judgedLine.map (·.verdict) =
      [.taken]) := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- **RT-3B [ROUND-2 MENDED — `Bridge.lean:157–214, 471–487`]:**
    `Bridge.treeBundleToCoreValidator` uses `exprMayReadWorld` so pure payload/schema validators
    (like `day1Edition`'s `.lit (.pbool true)`) emit `requestedScopes := []`, allowing write-only
    (`{ see := false, write := true }`) `W2.5` `inboxPart` submissions to succeed with `.taken`! -/
theorem RT3_MENDED_BridgeValidatorAllowsBlindWriterInboxSubmits :
    let ashaInboxLane : LaneState Val StdRight BasePoint :=
      { lane := .named "asha", judgedLine := [], lastBasePoint := some 1, facts := [], partNextSeq := [],
        loans :=
          [ { id := 1, holder := rtAsha, part := .inboxPart, right := StdRight.fullOwner, parent := none, active := true }
          , { id := 2, holder := pSid,   part := .inboxPart, right := { see := false, write := true },
              parent := some 1, active := true } ],
        spentVouchers := [],
        gov := { isBase := false, closed := false, owners := [rtAsha], quorums := [[rtAsha]] } }
    let st := { day1InitCluster with lanes := [ashaInboxLane] }
    let sidAskSubmit : ArrivedAct Val StdRight :=
      { actId := 2001, caller := .signedByCoreKey pSid 101 true, actingLoanId := some 2,
        target := ⟨.named "asha", .inboxPart⟩, releaseAuth := none,
        payload := .writeFact "ask/1" (some (.str "need pdf->md")) none }
    (evalGateAct st ashaInboxLane sidAskSubmit).1.judgedLine.map (·.verdict) = [.taken] := rfl

/-- **RT-3C [ROUND-2 MENDED — `Core.lean:1120–1142`, `ReadSlice.Safe_Leak3E_ScopedWatchKeyIsolation`]:**
    `consumedWatchEvents` is now scoped by `ScopedWatchKey := { targetScope, wakingScope, eventId }`.
    After Asha's hidden `(rtAshaLane, .privatePart)` reaction consumes `eventId = 42` in Run B
    (`HiddenTraceForReader`), Bob's own `[bobSeed, bobReact]` with `eventId = 42` on `(rtBobLane, .exportPart)`
    produces IDENTICAL observations (`(some 2, some 2)`) across BOTH Run A and Run B! -/
theorem RT3_MENDED_ScopedWatchEventsPreserveInteractiveTwoRunNI :
    let privSc : ScopeAddr := ⟨rtAshaLane, .privatePart⟩
    let bobSc  : ScopeAddr := ⟨rtBobLane, .exportPart⟩
    let s0 : ClusterState (OpenVal StdRight) StdRight BasePoint :=
      { rtCluster0 with edition := permissiveEdition }
    let ashaHiddenSeed : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 1, caller := .signedByCoreKey rtAsha 1 true, actingLoanId := some 1,
        target := privSc, trigger := .humanManual 1,
        spawnedChildren := [{ eventId := 42, wakingScope := privSc, targetScope := privSc, budget := 1 }],
        payload := .writeFact "sec" (some (.nat 1)) none }
    let ashaHiddenReact : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 2, caller := .signedByCoreKey rtAsha 1 true, actingLoanId := some 1,
        target := privSc, trigger := .automatedReaction 42 privSc 1 0 [],
        payload := .writeFact "sec2" (some (.nat 2)) none }
    let r1 := evalGateAct s0 rtGenesisAshaLane ashaHiddenSeed
    let sMid : ClusterState (OpenVal StdRight) StdRight BasePoint :=
      { s0 with lanes := putLane s0.lanes r1.1, consumedWatchEvents := r1.2.1, pendingWakeups := r1.2.2 }
    let r2 := evalGateAct sMid r1.1 ashaHiddenReact
    let sRunB : ClusterState (OpenVal StdRight) StdRight BasePoint :=
      { sMid with lanes := putLane sMid.lanes r2.1, consumedWatchEvents := r2.2.1, pendingWakeups := r2.2.2 }
    let bobSeed : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 10, caller := .signedByCoreKey rtBob 2 true, actingLoanId := some 1,
        target := bobSc, trigger := .humanManual 1,
        spawnedChildren := [{ eventId := 42, wakingScope := bobSc, targetScope := bobSc, budget := 1 }],
        payload := .writeFact "b1" (some (.nat 10)) none }
    let bobReact : ArrivedAct (OpenVal StdRight) StdRight :=
      { actId := 11, caller := .signedByCoreKey rtBob 2 true, actingLoanId := some 1,
        target := bobSc, trigger := .automatedReaction 42 bobSc 1 0 [],
        payload := .writeFact "b2" (some (.nat 20)) none }
    let a1 := evalGateAct s0 rtGenesisBobLane bobSeed
    let sA1 := { s0 with lanes := putLane s0.lanes a1.1, consumedWatchEvents := a1.2.1, pendingWakeups := a1.2.2 }
    let a2 := evalGateAct sA1 a1.1 bobReact
    let sA2 := { sA1 with lanes := putLane sA1.lanes a2.1, consumedWatchEvents := a2.2.1, pendingWakeups := a2.2.2 }
    let b1 := evalGateAct sRunB rtGenesisBobLane bobSeed
    let sB1 := { sRunB with lanes := putLane sRunB.lanes b1.1, consumedWatchEvents := b1.2.1, pendingWakeups := b1.2.2 }
    let b2 := evalGateAct sB1 b1.1 bobReact
    let sB2 := { sB1 with lanes := putLane sB1.lanes b2.1, consumedWatchEvents := b2.2.1, pendingWakeups := b2.2.2 }
    HiddenTraceForReader rtBob s0 sRunB ∧
    observeScopeForReader rtBob sA2 bobSc = observeScopeForReader rtBob sB2 bobSc ∧
    ((observeScopeForReader rtBob sA2 bobSc).map (·.nextPartSeq),
     (observeScopeForReader rtBob sB2 bobSc).map (·.nextPartSeq)) = (some 2, some 2) := by
  let privSc : ScopeAddr := ⟨rtAshaLane, .privatePart⟩
  let s0 : ClusterState (OpenVal StdRight) StdRight BasePoint :=
    { rtCluster0 with edition := permissiveEdition }
  let ashaHiddenSeed : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 1, caller := .signedByCoreKey rtAsha 1 true, actingLoanId := some 1,
      target := privSc, trigger := .humanManual 1,
      spawnedChildren := [{ eventId := 42, wakingScope := privSc, targetScope := privSc, budget := 1 }],
      payload := .writeFact "sec" (some (.nat 1)) none }
  let ashaHiddenReact : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 2, caller := .signedByCoreKey rtAsha 1 true, actingLoanId := some 1,
      target := privSc, trigger := .automatedReaction 42 privSc 1 0 [],
      payload := .writeFact "sec2" (some (.nat 2)) none }
  let r1 := evalGateAct s0 rtGenesisAshaLane ashaHiddenSeed
  let sMid : ClusterState (OpenVal StdRight) StdRight BasePoint :=
    { s0 with lanes := putLane s0.lanes r1.1, consumedWatchEvents := r1.2.1, pendingWakeups := r1.2.2 }
  have hStep1 : HiddenStepForReader rtBob s0 sMid :=
    HiddenStepForReader.hiddenWrite s0 rtGenesisAshaLane ashaHiddenSeed "sec" (some (.nat 1)) none
      rfl rfl rfl (by decide)
  have hStep2 : HiddenStepForReader rtBob sMid
      { sMid with lanes := putLane sMid.lanes (evalGateAct sMid r1.1 ashaHiddenReact).1,
                  consumedWatchEvents := (evalGateAct sMid r1.1 ashaHiddenReact).2.1,
                  pendingWakeups := (evalGateAct sMid r1.1 ashaHiddenReact).2.2 } :=
    HiddenStepForReader.hiddenWrite sMid r1.1 ashaHiddenReact "sec2" (some (.nat 2)) none
      rfl rfl rfl (by decide)
  exact ⟨HiddenTraceForReader.step hStep1 (HiddenTraceForReader.step hStep2 (HiddenTraceForReader.refl _)),
         rfl, rfl⟩

/-! ============================================================================
    §5 · RT-4 Probes & Round-2 Mends: Cascade Fan-Out & Wakeup Taint Tracking
    ============================================================================ -/

/-- **RT-4A & RT-4B [ROUND-2 MENDED — `Core.lean:956–1022, 1093–1145`]:**
    1. Spoofing `c.wakingScope := expSc` from a `privatePart` reaction is immediately REFUSED
       (`.refused .duplicateOrInvalidWatchWakeup`);
    2. Even if Turn 1 honestly sets `c.wakingScope := privSc` (`privSc -> privSc -> expSc` 2-hop relay),
       `PendingWakeup.inheritedTaint` propagates `[privSc]` into Turn 2 so writing to `expSc` with
       `releaseAuth = none` is REFUSED (`.refused .unreleasedTaintOrViewLeak`);
    3. A stateful agent session (`WireCaller.signedBySession rtAgent 77 true`) that previously acted
       on `privatePart` has `[privSc]` server-recorded in `ls.sessionTaints`, so wiping `sessionTaint := []`
       on the wire in a subsequent `exportPart` act is REFUSED (`.refused .unreleasedTaintOrViewLeak`)! -/
theorem RT4_MENDED_StatelessMultiHopAndStatefulSessionTaintLaunderingBlocked :
    let privSc : ScopeAddr := ⟨rtAshaLane, .privatePart⟩
    let expSc  : ScopeAddr := ⟨rtAshaLane, .exportPart⟩
    let lsWithAgent : LaneState (OpenVal StdRight) StdRight BasePoint :=
      { rtGenesisAshaLane with
        loans :=
          { id := 10, holder := rtAgent, part := .privatePart, right := StdRight.seeWrite, parent := some 1, active := true } ::
          { id := 11, holder := rtAgent, part := .exportPart,  right := StdRight.seeWrite, parent := some 2, active := true } ::
          rtGenesisAshaLane.loans }
    let s0 : ClusterState (OpenVal StdRight) StdRight BasePoint :=
      { rtCluster0 with lanes := [lsWithAgent], edition := permissiveEdition }
    -- (a) Stateless 2-turn laundering attempt (both spoofed `wakingScope` AND honest `wakingScope` 2-hop relay):
    let opsStateless : List (ScriptOp (OpenVal StdRight) StdRight BasePoint) :=
      [ .act rtAshaLane
          { actId := 1, caller := .signedByCoreKey rtAsha 1 true, actingLoanId := some 1,
            target := privSc, trigger := .humanManual 3,
            spawnedChildren := [{ eventId := 201, wakingScope := privSc, targetScope := privSc, budget := 3 }],
            payload := .writeFact "vault" (some (.str "TOP-SECRET")) none }
      , -- Spoofed `wakingScope := expSc` rejected!
        .act rtAshaLane
          { actId := 2, caller := .signedByCoreKey rtAgent 5 true, actingLoanId := some 10,
            target := privSc, trigger := .automatedReaction 201 privSc 3 0 [],
            spawnedChildren := [{ eventId := 202, wakingScope := expSc, targetScope := expSc, budget := 1 }],
            payload := .writeFact "scratch" (some (.nat 1)) none }
      , -- Honest `wakingScope := privSc` taken on `privSc`, stamping `inheritedTaint := [privSc]`:
        .act rtAshaLane
          { actId := 3, caller := .signedByCoreKey rtAgent 5 true, actingLoanId := some 10,
            target := privSc, trigger := .automatedReaction 201 privSc 3 0 [],
            spawnedChildren := [{ eventId := 203, wakingScope := privSc, targetScope := expSc, budget := 1 }],
            payload := .writeFact "scratch" (some (.nat 1)) none }
      , -- Turn 2 on `expSc` with `releaseAuth = none` rejected via `inheritedTaint`!
        .act rtAshaLane
          { actId := 4, caller := .signedByCoreKey rtAgent 5 true, actingLoanId := some 11,
            target := expSc, releaseAuth := none,
            trigger := .automatedReaction 203 privSc 1 1 [],
            payload := .writeFact "exfil" (some (.str "LEAKED")) none } ]
    -- (b) Stateful agent session (`signedBySession rtAgent 77 true`) wiping `sessionTaint := []` on wire:
    let opsStateful : List (ScriptOp (OpenVal StdRight) StdRight BasePoint) :=
      [ .act rtAshaLane
          { actId := 10, caller := .signedBySession rtAgent 77 true, actingLoanId := some 10,
            target := privSc, payload := .writeFact "s1" (some (.nat 1)) none }
      , .act rtAshaLane
          { actId := 11, caller := .signedBySession rtAgent 77 true, actingLoanId := some 11,
            target := expSc, releaseAuth := none, trigger := .humanManual 0,
            payload := .writeFact "exfil-sess" (some (.str "LEAKED")) none } ]
    (((runScript s0 opsStateless).bind (fun s => findLane s.lanes rtAshaLane)).map
      (fun l => (l.judgedLine.map (·.verdict), findFactCell l.facts .exportPart "exfil")) =
      some ([ .taken
            , .refused .duplicateOrInvalidWatchWakeup
            , .taken
            , .refused .unreleasedTaintOrViewLeak ], none)) ∧
    (((runScript s0 opsStateful).bind (fun s => findLane s.lanes rtAshaLane)).map
      (fun l => l.judgedLine.map (·.verdict)) =
      some [.taken, .refused .unreleasedTaintOrViewLeak]) := by
  exact ⟨rfl, rfl⟩

/-! ============================================================================
    §6 · RT-5 Probes & Round-2 Mends: `TreeEval` Metering & `W2.4` Digest Binding
    ============================================================================ -/

def rt5_listDoublingBombExpr (rounds : Nat) : Expr :=
  .foldNat (eNat rounds) (eList [eStr "0123456789abcdef"]) "acc" "i"
    (eList [eVar "acc", eVar "acc"])

theorem RT5_Stood_ListDoublingBlockedMapKeyVoucherDetectedAndBatchCap :
    let mapKeyVoucherBundle : Val :=
      vMap [ ("name", .str "sneaky-map-key-voucher")
           , ("deps", .list [])
           , ("nested", .list [.map [(.voucher w2_3_sampleVoucher, .str "hidden-in-key")]]) ]
    (∃ rf rb,
      TreeEval.eval 500 2000 w2_3_ctx (.map []) (rt5_listDoublingBombExpr 12) =
        .err .outOfBytes rf rb) ∧
    Val.hasVoucher mapKeyVoucherBundle = true ∧
    Val.hasVoucher (Val.stripVouchers mapKeyVoucherBundle) = false ∧
    (∃ outRej rf rb,
      runSeed w2_3_ctx
        (w2_3_mkPromoEnv mapKeyVoucherBundle (w2_3_ctx.digestVal mapKeyVoucherBundle) [])
        w2_3_promotionCheckExpr = .ok outRej rf rb ∧
      vGetSym outRej "ok" = .bool false ∧
      vGetSym outRej "reason" = .sym "unstripped-voucher-rejected") ∧
    (∃ rf rb,
      runSeed w2_3_ctx
        (vStrMap [("missing-prim", .sym "prim-x"), ("test-input", .nat 1),
                  ("declared-check-code", (encodeExpr w2_5_declaredCheckAst).toVal),
                  ("cand-fuel", .nat 40), ("cand-bytes", .nat 512),
                  ("candidates", .list (List.replicate 20 (encodeExpr w2_5_fuelBombAst).toVal))])
        w2_5_bucket3TriageExpr = .err .outOfFuel rf rb) := by
  refine ⟨⟨_, _, rfl⟩, rfl, rfl, ⟨_, _, _, rfl, rfl, rfl⟩, ⟨_, _, rfl⟩⟩

/-- **RT-5B [ROUND-2 MENDED — `TreeEval.lean:351–368`]:**
    `Val.byteSize (.nat n)` now charges `natByteSize n` (`8` bytes per 64-bit limb), so
    exponential BigNat repeated squaring (`foldNat 10 2 (x * x)`) halts cleanly with
    `.err .outOfBytes` under `byteBudget = 160`! -/
def rt5_bigNatSquaringBombExpr (k : Nat) : Expr :=
  .foldNat (eNat k) (eNat 2) "x" "i" (eMul (eVar "x") (eVar "x"))

theorem RT5_MENDED_ExponentialBigNatRepeatedSquaringBlocked :
    ∃ rf rb,
      TreeEval.eval 60 160 w2_3_ctx (.map []) (rt5_bigNatSquaringBombExpr 10) =
        .err .outOfBytes rf rb := by
  exact ⟨_, _, rfl⟩

/-- **RT-5C [ROUND-2 MENDED — `Waist2.lean:801–823`]:**
    `w2_4_personalLoginExpr` hashes `verifier-code` directly via `PrimOp.digest` (`execD`) and
    executes `verifier-code` inside `Expr.runCode`, ignoring any spoofed `claim[:verifier-digest]`
    returned by a compromised `:base` verifier — rejecting `rt5_evilSpoofingBaseVerifierExpr`
    with `login-ok = false, reason = :untrusted-verifier-or-identity`! -/
def rt5_evilSpoofingBaseVerifierExpr : Expr :=
  eMap [ (eSym "verified", eBool true)
       , (eSym "verifier-digest", eVar "spoofed-trusted-digest")
       , (eSym "issuer", eStr "oidc.google")
       , (eSym "subject", eStr "sub-alice")
       , (eSym "ephemeral-key", eStr "eph-ATTACKER")
       , (eSym "target-lane", eStr "alice-lane")
       , (eSym "req-id", eStr "req-evil-1") ]

theorem RT5_MENDED_W24CompromisedBaseVerifierDigestSpoofRejected :
    let goodCode := (encodeExpr w2_4_baseVerifierExpr).toVal
    let dGood := w2_3_ctx.digestVal goodCode
    let evilCode := (encodeExpr rt5_evilSpoofingBaseVerifierExpr).toVal
    let dEvil := w2_3_ctx.digestVal evilCode
    let aliceTrusted := .list [.list [.str dGood, .str "oidc.google", .str "sub-alice"]]
    (dEvil != dGood) = true ∧
    (∃ outRejected rf rb,
      runSeed w2_3_ctx
        (vStrMap [ ("verifier-code", evilCode)
                 , ("verifier-env", vStrMap [("spoofed-trusted-digest", .str dGood)])
                 , ("personal-lane", .str "alice-lane")
                 , ("used-req-ids", .list [])
                 , ("trusted-triples", aliceTrusted) ])
        w2_4_personalLoginExpr = .ok outRejected rf rb ∧
      vGetSym outRejected "login-ok" = .bool false ∧
      vGetSym outRejected "reason" = .sym "untrusted-verifier-or-identity") := by
  refine ⟨rfl, ⟨_, _, _, rfl, rfl, rfl⟩⟩

/-! ## Verify All Red-Team Theorems Use Zero `sorryAx` and Zero Custom Axioms -/

#print axioms RT0_NonVacuity_HostileEditionTakenActSatisfiesAllPremises
#print axioms RT1_Stood_LentOwnerBlockedFromUpwardEndLaunderingAndGov
#print axioms RT1_Stood_MidChainRevokePreservesNonOwnerAncestorRevocability
#print axioms RT1_MENDED_UnauthenticatedWireVoucherForgeriesBlocked
#print axioms RT1_MENDED_SingleUseVoucherAttenuateCloneReplayBlocked
#print axioms RT1_MENDED_BridgeCapVoucherToCoreEnforcesMaxTickLease
#print axioms RT1_MENDED_W28LocalSpendRejectsRevokedGrandparentLoan
#print axioms RT2_Stood_SybilCoupSucceedsOnlyWithoutS73AndBlockedByS73
#print axioms RT2_MENDED_KeylessQuorumRejectedWhileKeyedBaseRemainsLive
#print axioms RT2_CAVEAT_FixedGovLacksClockInactivityFallback
#print axioms RT3_MENDED_LyingHostileValidatorAndBlindCasZeroLeak
#print axioms RT3_MENDED_BridgeValidatorAllowsBlindWriterInboxSubmits
#print axioms RT3_MENDED_ScopedWatchEventsPreserveInteractiveTwoRunNI
#print axioms RT4_MENDED_StatelessMultiHopAndStatefulSessionTaintLaunderingBlocked
#print axioms RT5_Stood_ListDoublingBlockedMapKeyVoucherDetectedAndBatchCap
#print axioms RT5_MENDED_ExponentialBigNatRepeatedSquaringBlocked
#print axioms RT5_MENDED_W24CompromisedBaseVerifierDigestSpoofRejected

end WaistOvernight.RedTeam
