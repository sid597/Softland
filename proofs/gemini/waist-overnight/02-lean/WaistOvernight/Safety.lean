/-
  WaistOvernight/Safety.lean

  Wave 2 Side A — §2.2 `What Must Never Be` (#1–#6), Paired `Safe_*` + `Reach_*` Proofs,
  Hard Cases (Group Owner, Outside Network, 2-Deployment Merge Vector `BasePoint`,
  Per-Person Key Erasure Call 6a, 2-of-5 & 2-Step Sybil Owner-Inflation Coup Call 4/5),
  and Cascade Zero-Budget Leaf Fan-Out Pitfall.

  Pure Lean 4 (v4.36.0), 0 sorry, 0 custom axioms.
  All `Safe_*` theorems hold polymorphically over open `CausalOrder`, `RightLattice`, and `ValueCarrier`
  instances AND under arbitrary/hostile `:base` validators (`st.edition.hostileValidator`).
  Every `Safe_*` theorem is paired with a constructive multi-step `Reach_*` `ClusterTrace`
  exercising both `Refused` and `Taken` branches.
-/

import WaistOvernight.Core

namespace WaistOvernight.Safety

open WaistOvernight

/-! ## 0. Structural Elimination Lemmas for `evalGateAct` -/

private theorem append_singleton_inj {α : Type} {xs : List α} {a b : α}
    (h : xs ++ [a] = xs ++ [b]) : a = b :=
  List.head_eq_of_cons_eq (List.append_cancel_left h)

theorem evalGovBranch_ok_props {V R BP : Type} [RightLattice R]
    (st : ClusterState V R BP) (ls ls' : LaneState V R BP)
    (act : ArrivedAct V R) (coS : List WireCaller) (govOp : GovOp)
    (hOk : evalGovBranch st ls act coS govOp = .ok ls') :
    ls'.lane = ls.lane ∧
    ls'.lastBasePoint = some (st.taskBasePoint ls.lane) ∧
    act.stepCost ≤ st.edition.maxStepFuel ∧
    act.byteCost ≤ st.edition.maxByteBudget ∧
    (∀ lid, act.actingLoanId = some lid → isBorrowedLoan ls.loans lid = false) ∧
    (∃ ja : JudgedAct V R BP,
      ls'.judgedLine = ls.judgedLine ++ [ja] ∧
      ja.act = act ∧
      ja.verdict = .taken ∧
      ja.basePoint = st.taskBasePoint ls.lane) := by
  unfold evalGovBranch at hOk
  cases hB : (decide (act.stepCost > st.edition.reservedGovSteps) ||
      decide (act.byteCost > st.edition.reservedGovBytes) ||
      decide (act.stepCost > st.edition.maxStepFuel) ||
      decide (act.byteCost > st.edition.maxByteBudget)) with
  | true => simp only [hB, ↓reduceIte] at hOk; contradiction
  | false =>
      simp only [hB, Bool.false_eq_true, ↓reduceIte] at hOk
      cases hActL : act.actingLoanId with
      | none =>
          simp only [hActL, Bool.false_eq_true, ↓reduceIte] at hOk
          let taints :=
            serverTrackedTaintScopes st.lanes st.pendingWakeups st.principalTaint
              act.caller act.target act.trigger act.readScopes []
          let relOk : Bool :=
            if !taints.any (fun s => s != act.target) then true
            else match act.releaseAuth with
            | some rel =>
                validHumanReleaseFor st rel act.target &&
                taints.all (fun s => s == act.target || rel.releasedScopes.contains s)
            | none => false
          change (if (!relOk) = true then _ else _) = Except.ok ls' at hOk
          cases hRel : relOk with
          | false =>
              have hNotR : (!relOk) = true := by rw [hRel]; rfl
              simp only [hNotR, ↓reduceIte] at hOk; contradiction
          | true =>
              have hNotR : (!relOk) = false := by rw [hRel]; rfl
              simp only [hNotR, Bool.false_eq_true, ↓reduceIte] at hOk
              cases hTr : evalKeyedGovTransition st.coreKeyRing st.edition.govPolicy ls.gov
                  ((act.caller :: coS).filterMap (verifyCoreKeyCaller st.coreKeyRing)) govOp with
              | none => rw [hTr] at hOk; contradiction
              | some nextGov =>
                  rw [hTr] at hOk
                  injection hOk with hEq
                  subst hEq
                  simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not, Nat.not_lt] at hB
                  exact ⟨rfl, rfl, hB.1.2, hB.2, fun _ h => by contradiction, ⟨_, rfl, rfl, rfl, rfl⟩⟩
      | some lid =>
          simp only [hActL] at hOk
          cases hBor : isBorrowedLoan ls.loans lid with
          | true => simp only [hBor, ↓reduceIte] at hOk; contradiction
          | false =>
              simp only [hBor, Bool.false_eq_true, ↓reduceIte] at hOk
              let taints :=
                serverTrackedTaintScopes st.lanes st.pendingWakeups st.principalTaint
                  act.caller act.target act.trigger act.readScopes []
              let relOk : Bool :=
                if !taints.any (fun s => s != act.target) then true
                else match act.releaseAuth with
                | some rel =>
                    validHumanReleaseFor st rel act.target &&
                    taints.all (fun s => s == act.target || rel.releasedScopes.contains s)
                | none => false
              change (if (!relOk) = true then _ else _) = Except.ok ls' at hOk
              cases hRel : relOk with
              | false =>
                  have hNotR : (!relOk) = true := by rw [hRel]; rfl
                  simp only [hNotR, ↓reduceIte] at hOk; contradiction
              | true =>
                  have hNotR : (!relOk) = false := by rw [hRel]; rfl
                  simp only [hNotR, Bool.false_eq_true, ↓reduceIte] at hOk
                  cases hTr : evalKeyedGovTransition st.coreKeyRing st.edition.govPolicy ls.gov
                      ((act.caller :: coS).filterMap (verifyCoreKeyCaller st.coreKeyRing)) govOp with
                  | none => rw [hTr] at hOk; contradiction
                  | some nextGov =>
                      rw [hTr] at hOk
                      injection hOk with hEq
                      subst hEq
                      simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not, Nat.not_lt] at hB
                      refine ⟨rfl, rfl, hB.1.2, hB.2, ?_, ⟨_, rfl, rfl, rfl, rfl⟩⟩
                      intro lid2 hEqId
                      injection hEqId with hId
                      subst hId
                      exact hBor

theorem evalOrdinaryPayload_ok_props {V R BP : Type} [RightLattice R] [DecidableEq R]
    (st : ClusterState V R BP) (ls ls' : LaneState V R BP)
    (callerWho : Principal) (act : ArrivedAct V R)
    (hOk : evalOrdinaryPayload st ls callerWho act = .ok ls') :
    ls'.lane = ls.lane ∧
    ls'.lastBasePoint = some (st.taskBasePoint ls.lane) ∧
    (∀ actorLid targetLid,
      act.actingLoanId = some actorLid →
      act.payload = .revokeLoan targetLid →
      isLentFrom maxLoanChainFuel ls.loans actorLid targetLid = false) ∧
    (∃ ja : JudgedAct V R BP,
      ls'.judgedLine = ls.judgedLine ++ [ja] ∧
      ja.act = act ∧
      ja.verdict = .taken ∧
      ja.basePoint = st.taskBasePoint ls.lane) := by
  unfold evalOrdinaryPayload at hOk
  cases hPay : act.payload with
  | writeFact place val casSeq =>
      simp only [hPay] at hOk
      cases hActL : act.actingLoanId with
      | none => simp only [hActL] at hOk; contradiction
      | some lid =>
          simp only [hActL] at hOk
          cases hF : findLoan ls.loans lid with
          | none => simp only [hF] at hOk; contradiction
          | some rec =>
              cases hE : effectiveLoanRight maxLoanChainFuel ls.loans lid with
              | none => simp only [hF, hE] at hOk; contradiction
              | some eff =>
                  simp only [hF, hE] at hOk
                  split at hOk
                  · contradiction
                  · cases casSeq with
                    | none =>
                        dsimp only at hOk
                        injection hOk with hEq
                        subst hEq
                        exact ⟨rfl, rfl, fun _ _ _ hPayRev => by contradiction, ⟨_, rfl, rfl, rfl, rfl⟩⟩
                    | some exp =>
                        dsimp only at hOk
                        split at hOk
                        · contradiction
                        · cases hFC : findFactCell ls.facts act.target.part place with
                          | none =>
                              rw [hFC] at hOk
                              dsimp only at hOk
                              split at hOk
                              · contradiction
                              · injection hOk with hEq
                                subst hEq
                                exact ⟨rfl, rfl, fun _ _ _ hPayRev => by contradiction, ⟨_, rfl, rfl, rfl, rfl⟩⟩
                          | some cell =>
                              rw [hFC] at hOk
                              dsimp only at hOk
                              split at hOk
                              · contradiction
                              · injection hOk with hEq
                                subst hEq
                                exact ⟨rfl, rfl, fun _ _ _ hPayRev => by contradiction, ⟨_, rfl, rfl, rfl, rfl⟩⟩
  | lendRight newId holder part newRight asLent =>
      simp only [hPay] at hOk
      cases hActL : act.actingLoanId with
      | none => simp only [hActL] at hOk; contradiction
      | some giverLid =>
          simp only [hActL] at hOk
          split at hOk
          · contradiction
          · cases hF : findLoan ls.loans giverLid with
            | none => simp only [hF] at hOk; contradiction
            | some grec =>
                cases hE : effectiveLoanRight maxLoanChainFuel ls.loans giverLid with
                | none => simp only [hF, hE] at hOk; contradiction
                | some geff =>
                    simp only [hF, hE] at hOk
                    split at hOk; · contradiction
                    split at hOk; · contradiction
                    split at hOk; · contradiction
                    split at hOk; · contradiction
                    injection hOk with hEq; subst hEq
                    exact ⟨rfl, rfl, fun _ _ _ hp => by contradiction, ⟨_, rfl, rfl, rfl, rfl⟩⟩
  | revokeLoan targetLid =>
      simp only [hPay] at hOk
      cases hActL : act.actingLoanId with
      | none => simp only [hActL] at hOk; contradiction
      | some actorLid =>
          cases hTF : findLoan ls.loans targetLid with
          | none => simp only [hActL, hTF] at hOk; contradiction
          | some targetRec =>
              simp only [hActL, hTF] at hOk
              cases hAF : findLoan ls.loans actorLid with
              | none => simp only [hAF] at hOk; contradiction
              | some actorRec =>
                  cases hAE : effectiveLoanRight maxLoanChainFuel ls.loans actorLid with
                  | none => simp only [hAF, hAE] at hOk; contradiction
                  | some actorEff =>
                      simp only [hAF, hAE] at hOk
                      split at hOk
                      · contradiction
                      · split at hOk
                        · contradiction
                        · rename_i hNotLent
                          split at hOk
                          · contradiction
                          · injection hOk with hEq; subst hEq
                            refine ⟨rfl, rfl, ?_, ⟨_, rfl, rfl, rfl, rfl⟩⟩
                            intro aLid tLid hA hp
                            injection hA with h1; subst h1
                            injection hp with h2; subst h2
                            exact Bool.eq_false_iff.mpr hNotLent
  | issueVoucher iv =>
      simp only [hPay] at hOk
      cases hActL : act.actingLoanId with
      | none => simp only [hActL] at hOk; contradiction
      | some lid =>
          simp only [hActL] at hOk
          split at hOk
          · contradiction
          · cases hF : findLoan ls.loans lid with
            | none => simp only [hF] at hOk; contradiction
            | some prec =>
                cases hPE : effectiveLoanRight maxLoanChainFuel ls.loans lid with
                | none => simp only [hF, hPE] at hOk; contradiction
                | some peff =>
                    simp only [hF, hPE] at hOk
                    split at hOk; · contradiction
                    split at hOk; · contradiction
                    injection hOk with hEq; subst hEq
                    exact ⟨rfl, rfl, fun _ _ _ hp => by contradiction, ⟨_, rfl, rfl, rfl, rfl⟩⟩
  | spendVoucher v place val =>
      simp only [hPay] at hOk
      cases hG : v.grantee <;> (
        rw [hG] at hOk
        dsimp only at hOk
        split at hOk
        · contradiction
        · cases hPF : findLoan ls.loans v.parentLoan with
          | none => simp only [hPF] at hOk; contradiction
          | some parentRec =>
              cases hPE : effectiveLoanRight maxLoanChainFuel ls.loans v.parentLoan with
              | none => simp only [hPF, hPE] at hOk; contradiction
              | some parentEff =>
                  simp only [hPF, hPE] at hOk
                  cases hM : v.expiry.maxTick <;> (
                    rw [hM] at hOk
                    dsimp only at hOk
                    split at hOk
                    · contradiction
                    · injection hOk with hEq
                      subst hEq
                      exact ⟨rfl, rfl, fun _ _ _ hp => by contradiction, ⟨_, rfl, rfl, rfl, rfl⟩⟩))
  | govern coS op =>
      simp only [hPay] at hOk; contradiction

theorem evalOrdinaryBranch_ok_props {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R]
    (st : ClusterState V R BP) (ls ls' : LaneState V R BP)
    (callerWho : Principal) (act : ArrivedAct V R)
    (hOk : evalOrdinaryBranch st ls callerWho act = .ok ls') :
    let visFacts := validatorVisibleFacts st ls callerWho act
    let valOut := st.edition.hostileValidator ls.lane visFacts act
    let taints :=
      serverTrackedTaintScopes st.lanes st.pendingWakeups st.principalTaint
        act.caller act.target act.trigger act.readScopes valOut.requestedScopes
    ls'.lane = ls.lane ∧
    ls'.lastBasePoint = some (st.taskBasePoint ls.lane) ∧
    act.stepCost ≤ st.edition.maxStepFuel ∧
    act.byteCost ≤ st.edition.maxByteBudget ∧
    (∀ s ∈ act.readScopes, s.lane = ls.lane) ∧
    (∀ s ∈ valOut.requestedScopes, s.lane = ls.lane) ∧
    (∀ s ∈ taints, s ≠ act.target →
      ∃ rel : ReleaseAuth,
        act.releaseAuth = some rel ∧
        validHumanReleaseFor st rel act.target = true ∧
        rel.releasedScopes.contains s = true) ∧
    (∀ s ∈ valOut.requestedScopes, principalCanSeeScope st.lanes callerWho s = false →
      ∃ rel : ReleaseAuth,
        act.releaseAuth = some rel ∧
        validHumanReleaseFor st rel act.target = true ∧
        rel.releasedScopes.contains s = true) ∧
    (∀ actorLid targetLid,
      act.actingLoanId = some actorLid →
      act.payload = .revokeLoan targetLid →
      isLentFrom maxLoanChainFuel ls.loans actorLid targetLid = false) ∧
    (∃ ja : JudgedAct V R BP,
      ls'.judgedLine = ls.judgedLine ++ [ja] ∧
      ja.act = act ∧
      ja.verdict = .taken ∧
      ja.basePoint = st.taskBasePoint ls.lane) := by
  unfold evalOrdinaryBranch at hOk
  let visFacts := validatorVisibleFacts st ls callerWho act
  let valOut := st.edition.hostileValidator ls.lane visFacts act
  let payloadBytes : Nat :=
    match act.payload with
    | .writeFact _ (some v) _ => ValueCarrier.byteSize (R := R) v
    | .spendVoucher _ _ v => ValueCarrier.byteSize (R := R) v
    | _ => 0
  change (if (decide (act.stepCost + valOut.extraSteps > st.edition.maxStepFuel) ||
              decide (act.byteCost + valOut.extraBytes + payloadBytes > st.edition.maxByteBudget)) = true then _
          else _) = Except.ok ls' at hOk
  cases hBudg : (decide (act.stepCost + valOut.extraSteps > st.edition.maxStepFuel) ||
                 decide (act.byteCost + valOut.extraBytes + payloadBytes > st.edition.maxByteBudget)) with
  | true => rw [hBudg] at hOk; contradiction
  | false =>
      rw [hBudg] at hOk
      simp only [Bool.false_eq_true, ↓reduceIte] at hOk
      cases hCross : ((act.readScopes ++ valOut.requestedScopes).any (fun s => s.lane != ls.lane)) with
      | true => rw [hCross] at hOk; contradiction
      | false =>
          rw [hCross] at hOk
          simp only [Bool.false_eq_true, ↓reduceIte] at hOk
          let taints :=
            serverTrackedTaintScopes st.lanes st.pendingWakeups st.principalTaint
              act.caller act.target act.trigger act.readScopes valOut.requestedScopes
          let blind := valOut.requestedScopes.any (fun s => !principalCanSeeScope st.lanes callerWho s)
          let cross := taints.any (fun s => s != act.target)
          let leakOk : Bool :=
            if !blind && !cross then true
            else match act.releaseAuth with
            | none => false
            | some rel =>
                validHumanReleaseFor st rel act.target &&
                taints.all (fun s => (s == act.target && !blind) || rel.releasedScopes.contains s) &&
                valOut.requestedScopes.all (fun s => principalCanSeeScope st.lanes callerWho s || rel.releasedScopes.contains s)
          change (if (!leakOk) = true then _ else _) = Except.ok ls' at hOk
          cases hLeak : leakOk with
          | false =>
              have hNotL : (!leakOk) = true := by rw [hLeak]; rfl
              simp only [hNotL, ↓reduceIte] at hOk; contradiction
          | true =>
              have hNotL : (!leakOk) = false := by rw [hLeak]; rfl
              simp only [hNotL, Bool.false_eq_true, ↓reduceIte] at hOk
              change (if (!valOut.accept) = true then _ else _) = Except.ok ls' at hOk
              cases hAcc : valOut.accept with
              | false =>
                  rw [hAcc] at hOk
                  contradiction
              | true =>
                  rw [hAcc] at hOk
                  simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hOk
                  cases hPayEval : evalOrdinaryPayload st ls callerWho act with
                  | error r => rw [hPayEval] at hOk; contradiction
                  | ok lsMid =>
                      rw [hPayEval] at hOk
                      injection hOk with hLs'
                      subst hLs'
                      have hPayProps := evalOrdinaryPayload_ok_props st ls lsMid callerWho act hPayEval
                      simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not, Nat.not_lt] at hBudg
                      have hScopeLocal : ∀ s ∈ act.readScopes ++ valOut.requestedScopes, s.lane = ls.lane := by
                        intro s hs
                        by_cases hEq : s.lane = ls.lane
                        · exact hEq
                        · exfalso
                          have hAny : ((act.readScopes ++ valOut.requestedScopes).any (fun x => x.lane != ls.lane)) = true :=
                            List.any_eq_true.mpr ⟨s, hs, bne_iff_ne.mpr hEq⟩
                          rw [hAny] at hCross; contradiction
                      refine ⟨hPayProps.1, hPayProps.2.1,
                        Nat.le_trans (Nat.le_add_right _ _) hBudg.1,
                        Nat.le_trans (Nat.le_add_right _ _) (Nat.le_trans (Nat.le_add_right _ _) hBudg.2),
                        fun s hs => hScopeLocal s (List.mem_append_left _ hs),
                        fun s hs => hScopeLocal s (List.mem_append_right _ hs),
                        ?_, ?_, hPayProps.2.2.1, hPayProps.2.2.2⟩
                      · intro s hs hNe
                        have hCrossT : cross = true := List.any_eq_true.mpr ⟨s, hs, bne_iff_ne.mpr hNe⟩
                        dsimp only [leakOk] at hLeak
                        rw [hCrossT] at hLeak
                        simp only [Bool.not_true, Bool.and_false, Bool.false_eq_true, ↓reduceIte] at hLeak
                        cases hRel : act.releaseAuth with
                        | none => rw [hRel] at hLeak; contradiction
                        | some rel =>
                            rw [hRel] at hLeak
                            simp only [Bool.and_eq_true] at hLeak
                            have hAll := List.all_eq_true.mp hLeak.1.2 s hs
                            have hBeqF : (s == act.target) = false := beq_false_of_ne hNe
                            simp only [hBeqF, Bool.false_and, Bool.false_or] at hAll
                            exact ⟨rel, rfl, hLeak.1.1, hAll⟩
                      · intro s hs hBlindS
                        have hBlindT : blind = true := List.any_eq_true.mpr ⟨s, hs, by simp [hBlindS]⟩
                        dsimp only [leakOk] at hLeak
                        rw [hBlindT] at hLeak
                        simp only [Bool.not_true, Bool.false_and, Bool.false_eq_true, ↓reduceIte] at hLeak
                        cases hRel : act.releaseAuth with
                        | none => rw [hRel] at hLeak; contradiction
                        | some rel =>
                            rw [hRel] at hLeak
                            simp only [Bool.and_eq_true] at hLeak
                            have hAll := List.all_eq_true.mp hLeak.2 s hs
                            simp only [hBlindS, Bool.false_or] at hAll
                            exact ⟨rel, rfl, hLeak.1.1, hAll⟩

/-- Master dichotomy for `evalGateAct`. -/
theorem evalGateAct_dichotomy {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R) :
    (∃ r : RefuseReason,
      evalGateAct st ls act =
        (recordRefused ls act r st.edition.ruleDigest
          (monotonicRefusalBp ls.lastBasePoint (st.taskBasePoint ls.lane)),
         st.consumedWatchEvents, st.pendingWakeups)) ∨
    (∃ callerWho consumed' pending' ls',
      evalGateAct st ls act = (ls', consumed', pending') ∧
      monoBaseOk ls.lastBasePoint (st.taskBasePoint ls.lane) = true ∧
      verifyWireCaller act.caller = some callerWho ∧
      act.outsideFacts.all (fun obs => obs.sealedByOperator) = true ∧
      grainAllowsScope st.edition.grainMode act.target = true ∧
      act.target.lane = ls.lane ∧
      evalWatchTrigger st act = .ok (consumed', pending') ∧
      ((∃ coS govOp, act.payload = .govern coS govOp ∧
          evalGovBranch st ls act coS govOp = .ok ls') ∨
       ((∀ coS govOp, act.payload ≠ .govern coS govOp) ∧
          evalOrdinaryBranch st ls callerWho act = .ok ls'))) := by
  unfold evalGateAct
  dsimp only
  cases hMono : monoBaseOk ls.lastBasePoint (st.taskBasePoint ls.lane) with
  | false =>
      left; exact ⟨.basePolicyRollback, rfl⟩
  | true =>
      cases hCall : verifyWireCaller act.caller with
      | none =>
          left; exact ⟨.invalidCallerOrMagicSystem, rfl⟩
      | some callerWho =>
          cases hSeal : act.outsideFacts.all (fun obs => obs.sealedByOperator) with
          | false =>
              left; exact ⟨.unsealedOutsideFact, rfl⟩
          | true =>
              cases hGrCond : (!grainAllowsScope st.edition.grainMode act.target || (act.target.lane != ls.lane)) with
              | true =>
                  left; exact ⟨.disallowedGrainPart, rfl⟩
              | false =>
                  simp only [Bool.or_eq_false_iff, Bool.not_eq_false', bne_eq_false_iff_eq] at hGrCond
                  cases hWatch : evalWatchTrigger st act with
                  | error r =>
                      left; exact ⟨r, rfl⟩
                  | ok cp =>
                      rcases cp with ⟨consumed', pending'⟩
                      cases hPay : act.payload with
                      | govern coS govOp =>
                          dsimp only
                          cases hGov : evalGovBranch st ls act coS govOp with
                          | error r =>
                              left; exact ⟨r, rfl⟩
                          | ok ls' =>
                              right
                              exact ⟨callerWho, consumed', pending', ls', rfl, rfl, rfl, rfl,
                                hGrCond.1, hGrCond.2, rfl, Or.inl ⟨coS, govOp, rfl, hGov⟩⟩
                      | writeFact _ _ _ | lendRight _ _ _ _ _ | revokeLoan _ | issueVoucher _ | spendVoucher _ _ _ =>
                          dsimp only
                          cases hOrd : evalOrdinaryBranch st ls callerWho act with
                          | error r =>
                              left; exact ⟨r, rfl⟩
                          | ok ls' =>
                              right
                              refine ⟨callerWho, consumed', pending', ls', rfl, rfl, rfl, rfl,
                                hGrCond.1, hGrCond.2, rfl,
                                Or.inr ⟨fun _ _ hEq => by contradiction, hOrd⟩⟩

/-- `evalGateAct` always appends one `JudgedAct` and preserves `.lane`. -/
theorem evalGateAct_appends_one {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R) :
    (evalGateAct st ls act).1.lane = ls.lane ∧
    ∃ ja : JudgedAct V R BP,
      (evalGateAct st ls act).1.judgedLine = ls.judgedLine ++ [ja] ∧
      ja.act = act := by
  rcases evalGateAct_dichotomy st ls act with ⟨r, hRef⟩ | ⟨callerWho, c', p', ls', hEq, _, _, _, _, _, _, hBr⟩
  · rw [hRef]
    exact ⟨rfl, _, rfl, rfl⟩
  · rw [hEq]
    rcases hBr with ⟨coS, govOp, _, hGov⟩ | ⟨_, hOrd⟩
    · obtain ⟨hL, _, _, _, _, ja, hJ, hA, _, _⟩ := evalGovBranch_ok_props st ls ls' act coS govOp hGov
      exact ⟨hL, ja, hJ, hA⟩
    · obtain ⟨hL, _, _, _, _, _, _, _, _, ja, hJ, hA, _, _⟩ := evalOrdinaryBranch_ok_props st ls ls' callerWho act hOrd
      exact ⟨hL, ja, hJ, hA⟩

/-- **`Safe_RefusedChangesNothing`** (`S33` Refusal Non-Mutation Invariant):
    Whenever `evalGateAct` records a `Refused` verdict, ZERO domain facts, permissions/loans,
    governance rules, spent vouchers, per-part fact counters, or cascade queues change,
    and `partFactSeq` on the recorded `JudgedAct` is `none` (consuming zero per-part fact numbers!). -/
theorem Safe_RefusedChangesNothing {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R)
    (ja : JudgedAct V R BP) (reason : RefuseReason)
    (hLine : (evalGateAct st ls act).1.judgedLine = ls.judgedLine ++ [ja])
    (hRef : ja.verdict = .refused reason) :
    let (ls', consumed', pending') := evalGateAct st ls act
    ja.partFactSeq = none ∧
    ls'.facts = ls.facts ∧
    ls'.loans = ls.loans ∧
    ls'.gov = ls.gov ∧
    ls'.spentVouchers = ls.spentVouchers ∧
    ls'.partNextSeq = ls.partNextSeq ∧
    consumed' = st.consumedWatchEvents ∧
    pending' = st.pendingWakeups := by
  rcases evalGateAct_dichotomy st ls act with ⟨r, hEq⟩ | ⟨callerWho, c', p', ls', hEq, _, _, _, _, _, _, hBr⟩
  · rw [hEq] at hLine ⊢
    dsimp only at hLine ⊢
    have hja := append_singleton_inj hLine
    subst hja
    simp [recordRefused]
  · exfalso
    rw [hEq] at hLine
    rcases hBr with ⟨coS, govOp, _, hGov⟩ | ⟨_, hOrd⟩
    · obtain ⟨_, _, _, _, _, ja2, hJ, _, hTak, _⟩ := evalGovBranch_ok_props st ls ls' act coS govOp hGov
      rw [hJ] at hLine
      have hja := append_singleton_inj hLine
      rw [← hja, hTak] at hRef; contradiction
    · obtain ⟨_, _, _, _, _, _, _, _, _, ja2, hJ, _, hTak, _⟩ := evalOrdinaryBranch_ok_props st ls ls' callerWho act hOrd
      rw [hJ] at hLine
      have hja := append_singleton_inj hLine
      rw [← hja, hTak] at hRef; contradiction

/-! ## Canonical Test Fixtures & Lane-Lookup Lemmas for Constructive `Reach_*` Traces -/

theorem findLane_head {V R BP : Type} (ls : LaneState V R BP) (rest : List (LaneState V R BP)) :
    findLane (ls :: rest) ls.lane = some ls := by
  simp [findLane]

theorem findLane_putLane_self {V R BP : Type}
    (lanes : List (LaneState V R BP)) (ls : LaneState V R BP) (lid : LaneId)
    (hLane : ls.lane = lid) :
    findLane (putLane lanes ls) lid = some ls := by
  subst hLane
  simp [findLane, putLane]

theorem findLane_putLane_other {V R BP : Type}
    (lanes : List (LaneState V R BP)) (ls other : LaneState V R BP)
    (hNe : ls.lane ≠ other.lane)
    (hPrev : findLane lanes other.lane = some other) :
    findLane (putLane lanes ls) other.lane = some other := by
  unfold findLane putLane
  simp only [List.find?]
  have hNeB : (ls.lane == other.lane) = false := beq_false_of_ne hNe
  simp only [hNeB]
  rw [List.find?_filter]
  unfold findLane at hPrev
  have hPred : (fun a : LaneState V R BP => decide ((a.lane != ls.lane) = true ∧ (a.lane == other.lane) = true)) =
      (fun a => a.lane == other.lane) := by
    funext a
    by_cases hEq : (a.lane == other.lane) = true
    · have ha : a.lane = other.lane := eq_of_beq hEq
      have hBne : (a.lane != ls.lane) = true := bne_iff_ne.mpr (ha ▸ Ne.symm hNe)
      simp [hEq, hBne]
    · have hEqF : (a.lane == other.lane) = false := Bool.eq_false_iff.mpr hEq
      simp [hEqF]
  rw [hPred]
  exact hPrev

def stepClusterWith {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R) :
    LaneState V R BP × ClusterState V R BP :=
  let res := evalGateAct st ls act
  (res.1,
   { st with
     lanes := putLane st.lanes res.1
     consumedWatchEvents := res.2.1
     pendingWakeups := res.2.2 })

theorem stepClusterWith_step {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R)
    (hFind : findLane st.lanes ls.lane = some ls) :
    ClusterStep st (stepClusterWith st ls act).2 := by
  unfold stepClusterWith
  exact ClusterStep.processAct st ls
    (evalGateAct st ls act).1 act
    (evalGateAct st ls act).2.1 (evalGateAct st ls act).2.2
    hFind (Prod.ext rfl (Prod.ext rfl rfl))

theorem findLane_eq_lane {V R BP : Type}
    {lanes : List (LaneState V R BP)} {lid : LaneId} {ls : LaneState V R BP}
    (h : findLane lanes lid = some ls) : ls.lane = lid := by
  unfold findLane at h
  have hBeq := List.find?_some h
  exact eq_of_beq hBeq

/-- Concrete scripted step descriptor for linear-time ($O(k)$) `ClusterTrace` execution! -/
inductive ScriptOp (V R BP : Type) where
  | act : LaneId → ArrivedAct V R → ScriptOp V R BP
  | replicateBp : LaneId → BP → ScriptOp V R BP
  | upgradeEd : EditionConfig V R → ScriptOp V R BP

def runScriptOp {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) : ScriptOp V R BP → Option (ClusterState V R BP)
  | .act lid act =>
      match findLane st.lanes lid with
      | none => none
      | some ls => some (stepClusterWith st ls act).2
  | .replicateBp lid newBp =>
      if causalBle (st.taskBasePoint lid) newBp then
        some { st with taskBasePoint := fun l => if l == lid then newBp else st.taskBasePoint l }
      else none
  | .upgradeEd ed =>
      some { st with edition := ed }

def runScript {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) : List (ScriptOp V R BP) → Option (ClusterState V R BP)
  | [] => some st
  | op :: rest =>
      match runScriptOp st op with
      | none => none
      | some st' => runScript st' rest

theorem runScriptOp_step {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    {s1 s2 : ClusterState V R BP} (op : ScriptOp V R BP)
    (h : runScriptOp s1 op = some s2) :
    ClusterStep s1 s2 := by
  cases op with
  | act lid a =>
      simp only [runScriptOp] at h
      cases hF : findLane s1.lanes lid with
      | none => simp only [hF] at h; contradiction
      | some ls =>
          simp only [hF, Option.some.injEq] at h
          subst h
          have hLane : ls.lane = lid := findLane_eq_lane hF
          exact stepClusterWith_step s1 ls a (hLane ▸ hF)
  | replicateBp lid newBp =>
      simp only [runScriptOp] at h
      cases hLe : causalBle (s1.taskBasePoint lid) newBp with
      | false => simp only [hLe, Bool.false_eq_true, ↓reduceIte] at h; contradiction
      | true =>
          simp only [hLe, ↓reduceIte, Option.some.injEq] at h
          subst h
          exact ClusterStep.replicateBasePoint s1 lid newBp hLe
  | upgradeEd ed =>
      simp only [runScriptOp, Option.some.injEq] at h
      subst h
      exact ClusterStep.upgradeEdition s1 ed

theorem runScript_trace {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    {s1 s2 : ClusterState V R BP} {ops : List (ScriptOp V R BP)} :
    runScript s1 ops = some s2 → ClusterTrace s1 s2 := by
  induction ops generalizing s1 with
  | nil =>
      intro h
      injection h with hEq
      subst hEq
      exact ClusterTrace.refl s1
  | cons op rest ih =>
      intro h
      unfold runScript at h
      cases hOp : runScriptOp s1 op with
      | none => rw [hOp] at h; contradiction
      | some sMid =>
          rw [hOp] at h
          exact ClusterTrace.step (runScriptOp_step op hOp) (ih h)

def sidPerson : Principal := .person "sid"
def ashaPerson : Principal := .person "asha"
def benPerson : Principal := .person "ben"
def carolPerson : Principal := .person "carol"
def davePerson : Principal := .person "dave"
def bioAgent : Principal := .agent "bio-agent" "asha"

def sidLane : LaneId := .named "sid"
def ashaLane : LaneId := .named "asha"

def defaultKeyRing : Principal → List Nat
  | .person "sid" => [1]
  | .person "asha" => [2]
  | .person "ben" => [3]
  | .person "carol" => [4]
  | .person "dave" => [5]
  | .agent "bio-agent" "asha" => [6]
  | _ => []

def permissiveEdition : EditionConfig (OpenVal StdRight) StdRight :=
  { ruleDigest := 11
    maxStepFuel := 20
    maxByteBudget := 64
    reservedGovSteps := 10
    reservedGovBytes := 32
    maxHopDepth := 8
    grainMode := .partsInLane
    govPolicy := .waist1Floor_S72_S73
    hostileValidator := fun _ _ _ => {} }

def mkGenesisCluster (lanes : List (LaneState (OpenVal StdRight) StdRight BasePoint))
    (ed : EditionConfig (OpenVal StdRight) StdRight := permissiveEdition) :
    ClusterState (OpenVal StdRight) StdRight BasePoint :=
  { lanes := lanes
    taskBasePoint := fun _ => 1
    coreKeyRing := defaultKeyRing
    latestClockTick := 10
    consumedWatchEvents := []
    pendingWakeups := []
    edition := ed }

def mkSingleOwnerLane (lid : LaneId) (owner : Principal) :
    LaneState (OpenVal StdRight) StdRight BasePoint :=
  { lane := lid
    judgedLine := []
    lastBasePoint := none
    facts := []
    partNextSeq := []
    loans :=
      [ { id := 1, holder := owner, part := .privatePart, right := StdRight.fullOwner, parent := none, active := true },
        { id := 2, holder := owner, part := .exportPart, right := StdRight.fullOwner, parent := none, active := true } ]
    spentVouchers := []
    gov := { isBase := lid == .base, closed := false, owners := [owner], quorums := [[owner]] } }

/-! ============================================================================
    §2.2 #1 · No Forged Sender, Magic `:system`, or Unsealed Outside/Clock Fact
    ============================================================================ -/

theorem Safe_1_NoForgedCallerMagicSystemOrUnsealedFact {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R)
    (ja : JudgedAct V R BP)
    (hLine : (evalGateAct st ls act).1.judgedLine = ls.judgedLine ++ [ja])
    (hTaken : ja.verdict = .taken) :
    (∃ who : Principal, verifyWireCaller act.caller = some who) ∧
    act.caller ≠ .magicSystemClaim ∧
    act.caller ≠ .unsignedAnonymous ∧
    (∀ obs ∈ act.outsideFacts, obs.sealedByOperator = true) := by
  rcases evalGateAct_dichotomy st ls act with ⟨r, hEq⟩ | ⟨callerWho, c', p', ls', hEq, _, hCall, hSeal, _, _, _, _⟩
  · rw [hEq] at hLine
    have hja := append_singleton_inj hLine
    subst hja; simp at hTaken
  · refine ⟨⟨callerWho, hCall⟩, ?_, ?_, fun obs hMem => List.all_eq_true.mp hSeal obs hMem⟩
    · intro hSys; rw [hSys] at hCall; simp [verifyWireCaller] at hCall
    · intro hAnon; rw [hAnon] at hCall; simp [verifyWireCaller] at hCall

theorem Reach_1_AuthAndOperatorSealTrace :
    ∃ s0 s3 : ClusterState (OpenVal StdRight) StdRight BasePoint,
      ClusterTrace s0 s3 ∧
      ∃ ls : LaneState (OpenVal StdRight) StdRight BasePoint,
        findLane s3.lanes sidLane = some ls ∧
        ls.judgedLine.map (·.verdict) =
          [ .refused .invalidCallerOrMagicSystem,
            .refused .unsealedOutsideFact,
            .taken ] ∧
        ls.facts.length = 1 := by
  let s0 := mkGenesisCluster [mkSingleOwnerLane sidLane sidPerson]
  let ops : List (ScriptOp (OpenVal StdRight) StdRight BasePoint) :=
    [ .act sidLane { actId := 1, caller := .magicSystemClaim, actingLoanId := some 2,
                     target := ⟨sidLane, .exportPart⟩, payload := .writeFact "k" (some (.str "hack")) none },
      .act sidLane { actId := 2, caller := .signedByCoreKey sidPerson 1 true, actingLoanId := some 2,
                     target := ⟨sidLane, .exportPart⟩,
                     outsideFacts := [{ kind := .networkObs, payloadDigest := 4, sealedByOperator := false }],
                     payload := .writeFact "k" (some (.str "bad")) none },
      .act sidLane { actId := 3, caller := .signedByCoreKey sidPerson 1 true, actingLoanId := some 2,
                     target := ⟨sidLane, .exportPart⟩,
                     outsideFacts := [{ kind := .networkObs, payloadDigest := 4, sealedByOperator := true }],
                     payload := .writeFact "k" (some (.str "ok")) none } ]
  have hCheck :
      ((runScript s0 ops).bind (fun s => findLane s.lanes sidLane)).map
        (fun l => (l.judgedLine.map (·.verdict), l.facts.length)) =
      some ([.refused .invalidCallerOrMagicSystem, .refused .unsealedOutsideFact, .taken], 1) := rfl
  cases hRun : runScript s0 ops with
  | none => rw [hRun] at hCheck; contradiction
  | some s3 =>
      rw [hRun] at hCheck
      dsimp only [Option.bind] at hCheck
      cases hFind : findLane s3.lanes sidLane with
      | none => rw [hFind] at hCheck; contradiction
      | some ls =>
          rw [hFind] at hCheck
          simp only [Option.map, Option.some.injEq, Prod.mk.injEq] at hCheck
          exact ⟨s0, s3, runScript_trace hRun, ls, hFind, hCheck.1, hCheck.2⟩

/-! ============================================================================
    §2.2 #2 · No Cross-Line Mutable-Present Peek, Monotonic `base-point` (`B3`),
    & Hard Case 4 (2-Deployment Merge DAG `CausalOrder`)
    ============================================================================ -/

theorem Safe_2a_NoCrossLineMutablePeek {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R)
    (callerWho : Principal) (hCaller : verifyWireCaller act.caller = some callerWho)
    (ja : JudgedAct V R BP)
    (hLine : (evalGateAct st ls act).1.judgedLine = ls.judgedLine ++ [ja])
    (hTaken : ja.verdict = .taken) :
    act.target.lane = ls.lane ∧
    (∀ s ∈ act.readScopes, (∀ coS op, act.payload ≠ .govern coS op) → s.lane = ls.lane) ∧
    (∀ s ∈ (st.edition.hostileValidator ls.lane (validatorVisibleFacts st ls callerWho act) act).requestedScopes,
      (∀ coS op, act.payload ≠ .govern coS op) → s.lane = ls.lane) := by
  rcases evalGateAct_dichotomy st ls act with ⟨r, hEq⟩ | ⟨cWho, c', p', ls', hEq, _, hCallEq, _, _, hTgt, _, hBr⟩
  · rw [hEq] at hLine
    have hja := append_singleton_inj hLine
    subst hja; simp at hTaken
  · rw [hCaller] at hCallEq
    injection hCallEq with hWhoEq
    subst hWhoEq
    refine ⟨hTgt, ?_, ?_⟩
    · intro s hs hNotGov
      rcases hBr with ⟨coS, govOp, hPay, _⟩ | ⟨_, hOrd⟩
      · exact False.elim (hNotGov coS govOp hPay)
      · exact (evalOrdinaryBranch_ok_props st ls ls' callerWho act hOrd).2.2.2.2.1 s hs
    · intro s hs hNotGov
      rcases hBr with ⟨coS, govOp, hPay, _⟩ | ⟨_, hOrd⟩
      · exact False.elim (hNotGov coS govOp hPay)
      · exact (evalOrdinaryBranch_ok_props st ls ls' callerWho act hOrd).2.2.2.2.2.1 s hs

theorem Safe_2b_MonotonicBasePoint {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R)
    (prevBp : BP) (hPrev : ls.lastBasePoint = some prevBp) :
    ∃ nextBp : BP,
      (evalGateAct st ls act).1.lastBasePoint = some nextBp ∧
      CausalOrder.le prevBp nextBp := by
  rcases evalGateAct_dichotomy st ls act with ⟨r, hEq⟩ | ⟨callerWho, c', p', ls', hEq, hMono, _, _, _, _, _, hBr⟩
  · rw [hEq]
    dsimp only [recordRefused, monotonicRefusalBp]
    rw [hPrev]
    dsimp only
    split
    · rename_i hLe; exact ⟨st.taskBasePoint ls.lane, rfl, hLe⟩
    · exact ⟨prevBp, rfl, CausalOrder.ble_refl prevBp⟩
  · rw [hEq]
    simp only [monoBaseOk, hPrev] at hMono
    rcases hBr with ⟨coS, govOp, _, hGov⟩ | ⟨_, hOrd⟩
    · obtain ⟨_, hLast, _⟩ := evalGovBranch_ok_props st ls ls' act coS govOp hGov
      exact ⟨st.taskBasePoint ls.lane, hLast, hMono⟩
    · obtain ⟨_, hLast, _⟩ := evalOrdinaryBranch_ok_props st ls ls' callerWho act hOrd
      exact ⟨st.taskBasePoint ls.lane, hLast, hMono⟩

/-- **Hard Case 4 (`Merging Two Deployments` — Vector/DAG `CausalOrder`)**:
    A bare scalar `Long` `base-point` collides when two independent deployments (`A` and `B`) merge,
    whereas our open `CausalOrder` typeclass instantiates cleanly on a 2-root product causal clock
    `MergeBasePoint = (baseA_p, baseB_p)`, lifting `Safe_2b_MonotonicBasePoint` across merged deployments! -/
structure MergeBasePoint where
  deployA : Nat
  deployB : Nat
  deriving DecidableEq, Repr

instance : CausalOrder MergeBasePoint where
  ble x y := decide (x.deployA ≤ y.deployA) && decide (x.deployB ≤ y.deployB)
  ble_refl x := by simp
  ble_trans {x y z} hxy hyz := by
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hxy hyz ⊢
    exact ⟨Nat.le_trans hxy.1 hyz.1, Nat.le_trans hxy.2 hyz.2⟩
  ble_antisymm {x y} hxy hyx := by
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hxy hyx
    cases x; cases y
    simp only [MergeBasePoint.mk.injEq] at *
    exact ⟨Nat.le_antisymm hxy.1 hyx.1, Nat.le_antisymm hxy.2 hyx.2⟩

theorem HardCase4_MergeBasePoint_IncomparableRootsAndJoin :
    let rootAOnly : MergeBasePoint := ⟨50, 0⟩
    let rootBOnly : MergeBasePoint := ⟨0, 40⟩
    let mergedJoin : MergeBasePoint := ⟨50, 40⟩
    -- Divergent pre-merge roots are incomparable (neither dominates nor overwrites the other!),
    -- while the post-merge join monotonically advances past BOTH roots:
    causalBle rootAOnly rootBOnly = false ∧
    causalBle rootBOnly rootAOnly = false ∧
    causalBle rootAOnly mergedJoin = true ∧
    causalBle rootBOnly mergedJoin = true := by
  decide

theorem Reach_2_CrossLineAndBasePointTrace :
    ∃ s0 s3 : ClusterState (OpenVal StdRight) StdRight BasePoint,
      ClusterTrace s0 s3 ∧
      ∃ ls : LaneState (OpenVal StdRight) StdRight BasePoint,
        findLane s3.lanes sidLane = some ls ∧
        ls.judgedLine.map (fun ja => (ja.verdict, ja.basePoint)) =
          [ (.taken, 1), (.refused .crossLineMutablePeek, 5), (.taken, 5) ] := by
  let peekEd : EditionConfig (OpenVal StdRight) StdRight :=
    { permissiveEdition with
      hostileValidator := fun _ _ act =>
        if act.actId == 2 then
          { requestedScopes := [⟨ashaLane, .privatePart⟩], accept := true }
        else {} }
  let s0 := mkGenesisCluster [mkSingleOwnerLane sidLane sidPerson, mkSingleOwnerLane ashaLane ashaPerson] peekEd
  let ops : List (ScriptOp (OpenVal StdRight) StdRight BasePoint) :=
    [ .act sidLane { actId := 1, caller := .signedByCoreKey sidPerson 1 true, actingLoanId := some 2,
                     target := ⟨sidLane, .exportPart⟩, payload := .writeFact "x" (some (.nat 1)) none },
      .replicateBp sidLane 5,
      .act sidLane { actId := 2, caller := .signedByCoreKey sidPerson 1 true, actingLoanId := some 2,
                     target := ⟨sidLane, .exportPart⟩, payload := .writeFact "x" (some (.nat 2)) none },
      .act sidLane { actId := 3, caller := .signedByCoreKey sidPerson 1 true, actingLoanId := some 2,
                     target := ⟨sidLane, .exportPart⟩, payload := .writeFact "x" (some (.nat 3)) none } ]
  have hCheck :
      ((runScript s0 ops).bind (fun s => findLane s.lanes sidLane)).map
        (fun l => l.judgedLine.map (fun ja => (ja.verdict, ja.basePoint))) =
      some [(.taken, 1), (.refused .crossLineMutablePeek, 5), (.taken, 5)] := rfl
  cases hRun : runScript s0 ops with
  | none => rw [hRun] at hCheck; contradiction
  | some s3 =>
      rw [hRun] at hCheck
      dsimp only [Option.bind] at hCheck
      cases hFind : findLane s3.lanes sidLane with
      | none => rw [hFind] at hCheck; contradiction
      | some ls =>
          rw [hFind] at hCheck
          simp only [Option.map, Option.some.injEq] at hCheck
          exact ⟨s0, s3, runScript_trace hRun, ls, hFind, hCheck⟩

/-! ============================================================================
    §2.2 #3 · Narrowing-Only Loans, Parent-Chain Preservation, & `A5`
    ============================================================================ -/

theorem Safe_3a_SeeWriteNeverImpliesGiveOwnRelease {R : Type} [RightLattice R] :
    ∃ r : R,
      RightLattice.canSee r = true ∧
      RightLattice.canWrite r = true ∧
      ∀ child : R, RightLe child r →
        RightLattice.canGive child = false ∧
        RightLattice.canOwn child = false ∧
        RightLattice.canRelease child = false := by
  obtain ⟨r, hSee, hWrite, hNoGive, hNoOwn, hNoRel⟩ := RightLattice.sep_seeWrite_only (R := R)
  refine ⟨r, hSee, hWrite, ?_⟩
  intro child hLe
  unfold RightLe at hLe
  refine ⟨?_, ?_, ?_⟩
  · rw [← hLe, RightLattice.canGive_meet, hNoGive, Bool.and_false]
  · rw [← hLe, RightLattice.canOwn_meet, hNoOwn, Bool.and_false]
  · rw [← hLe, RightLattice.canRelease_meet, hNoRel, Bool.and_false]

theorem Safe_3a_TakenLendIsNarrowed {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R)
    (giverLid newId : Nat) (holder : Principal) (part : PartId) (newRight : R) (asLent : Bool)
    (hGiver : act.actingLoanId = some giverLid)
    (hPay : act.payload = .lendRight newId holder part newRight asLent)
    (ja : JudgedAct V R BP)
    (hLine : (evalGateAct st ls act).1.judgedLine = ls.judgedLine ++ [ja])
    (hTaken : ja.verdict = .taken) :
    ∃ giverRec giverEff,
      findLoan ls.loans giverLid = some giverRec ∧
      effectiveLoanRight maxLoanChainFuel ls.loans giverLid = some giverEff ∧
      RightLe newRight giverEff ∧
      ((giverRec.parent.isSome = true ∨ holder.isHuman = false) → asLent = true) := by
  rcases evalGateAct_dichotomy st ls act with ⟨r, hEq⟩ | ⟨callerWho, c', p', ls', hEq, _, _, _, _, _, _, hBr⟩
  · rw [hEq] at hLine
    have hja := append_singleton_inj hLine
    subst hja; simp at hTaken
  · rcases hBr with ⟨coS, govOp, hGovPay, _⟩ | ⟨_, hOrd⟩
    · rw [hPay] at hGovPay; contradiction
    · have hPayOk : ∃ lsMid, evalOrdinaryPayload st ls callerWho act = .ok lsMid := by
        unfold evalOrdinaryBranch at hOrd
        let visFacts := validatorVisibleFacts st ls callerWho act
        let valOut := st.edition.hostileValidator ls.lane visFacts act
        let payloadBytes : Nat :=
          match act.payload with
          | .writeFact _ (some v) _ => ValueCarrier.byteSize (R := R) v
          | .spendVoucher _ _ v => ValueCarrier.byteSize (R := R) v
          | _ => 0
        change (if (decide (act.stepCost + valOut.extraSteps > st.edition.maxStepFuel) ||
                    decide (act.byteCost + valOut.extraBytes + payloadBytes > st.edition.maxByteBudget)) = true then _
                else _) = Except.ok ls' at hOrd
        cases hB1 : (decide (act.stepCost + valOut.extraSteps > st.edition.maxStepFuel) ||
                     decide (act.byteCost + valOut.extraBytes + payloadBytes > st.edition.maxByteBudget)) with
        | true => rw [hB1] at hOrd; contradiction
        | false =>
            rw [hB1] at hOrd
            simp only [Bool.false_eq_true, ↓reduceIte] at hOrd
            cases hB2 : ((act.readScopes ++ valOut.requestedScopes).any (fun s => s.lane != ls.lane)) with
            | true => rw [hB2] at hOrd; contradiction
            | false =>
                rw [hB2] at hOrd
                simp only [Bool.false_eq_true, ↓reduceIte] at hOrd
                let taints :=
                  serverTrackedTaintScopes st.lanes st.pendingWakeups st.principalTaint
                    act.caller act.target act.trigger act.readScopes valOut.requestedScopes
                let blind := valOut.requestedScopes.any (fun s => !principalCanSeeScope st.lanes callerWho s)
                let cross := taints.any (fun s => s != act.target)
                let leakOk : Bool :=
                  if !blind && !cross then true
                  else match act.releaseAuth with
                  | none => false
                  | some rel =>
                      validHumanReleaseFor st rel act.target &&
                      taints.all (fun s => (s == act.target && !blind) || rel.releasedScopes.contains s) &&
                      valOut.requestedScopes.all (fun s => principalCanSeeScope st.lanes callerWho s || rel.releasedScopes.contains s)
                change (if (!leakOk) = true then _ else _) = Except.ok ls' at hOrd
                cases hLk : leakOk with
                | false =>
                    have hNL : (!leakOk) = true := by rw [hLk]; rfl
                    simp only [hNL, ↓reduceIte] at hOrd; contradiction
                | true =>
                    have hNL : (!leakOk) = false := by rw [hLk]; rfl
                    simp only [hNL, Bool.false_eq_true, ↓reduceIte] at hOrd
                    change (if (!valOut.accept) = true then _ else _) = Except.ok ls' at hOrd
                    cases hAc : valOut.accept with
                    | false => rw [hAc] at hOrd; contradiction
                    | true =>
                        rw [hAc] at hOrd
                        simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hOrd
                        cases hP : evalOrdinaryPayload st ls callerWho act with
                        | error r => rw [hP] at hOrd; contradiction
                        | ok lsMid => exact ⟨lsMid, rfl⟩
      obtain ⟨lsMid, hPayOk⟩ := hPayOk
      unfold evalOrdinaryPayload at hPayOk
      rw [hPay, hGiver] at hPayOk
      dsimp only at hPayOk
      split at hPayOk; · contradiction
      cases hF : findLoan ls.loans giverLid with
      | none => rw [hF] at hPayOk; contradiction
      | some giverRec =>
          cases hE : effectiveLoanRight maxLoanChainFuel ls.loans giverLid with
          | none => rw [hF, hE] at hPayOk; contradiction
          | some giverEff =>
              rw [hF, hE] at hPayOk
              dsimp only at hPayOk
              split at hPayOk; · contradiction
              split at hPayOk; · contradiction
              rename_i hForcedLent
              split at hPayOk; · contradiction
              cases hNar : rightNarrowed newRight giverEff with
              | false => rw [hNar] at hPayOk; contradiction
              | true =>
                  refine ⟨giverRec, giverEff, rfl, rfl, (rightNarrowed_eq_true_iff _ _).mp hNar, ?_⟩
                  intro hCond
                  cases asLent with
                  | true => rfl
                  | false =>
                      exfalso
                      cases hCond with
                      | inl hPar => simp [hPar] at hForcedLent
                      | inr hAg => simp [hAg] at hForcedLent

theorem findLoan_revoke_preserves_parent {R : Type}
    (loans : List (LoanRecord R)) (targetLid lid : Nat) :
    let updated := loans.map (fun l => if l.id == targetLid then { l with active := false } else l)
    (findLoan updated lid).map (·.parent) = (findLoan loans lid).map (·.parent) := by
  dsimp only
  induction loans with
  | nil => rfl
  | cons hd tl ih =>
      unfold findLoan
      simp only [List.map, List.find?]
      unfold findLoan at ih
      by_cases hTarget : (hd.id == targetLid) = true
      · simp only [hTarget, ↓reduceIte]
        by_cases hId : (hd.id == lid) = true
        · simp [hId]
        · have hIdF : (hd.id == lid) = false := Bool.eq_false_iff.mpr hId
          simp only [hIdF]
          exact ih
      · have hTargetF : (hd.id == targetLid) = false := Bool.eq_false_iff.mpr hTarget
        simp only [hTargetF, Bool.false_eq_true, ↓reduceIte]
        by_cases hId : (hd.id == lid) = true
        · simp [hId]
        · have hIdF : (hd.id == lid) = false := Bool.eq_false_iff.mpr hId
          simp only [hIdF]
          exact ih

/-- **`Safe_3b_ParentChainPreservedOnRevocation`** (Eliminates `chain.clj` mid-chain tombstone orphans):
    Revoking ANY loan `targetLid` (including a mid-chain delegator `L1 -> L2 -> L3`) preserves
    `isLentFrom fuel loans childId ancId` identically for all `childId, ancId`! -/
theorem Safe_3b_ParentChainPreservedOnRevocation {R : Type}
    (fuel : Nat) (loans : List (LoanRecord R)) (targetLid childId ancId : Nat) :
    let updated := loans.map (fun l => if l.id == targetLid then { l with active := false } else l)
    isLentFrom fuel updated childId ancId = isLentFrom fuel loans childId ancId := by
  dsimp only
  induction fuel generalizing childId with
  | zero => rfl
  | succ f ih =>
      unfold isLentFrom
      have hPar := findLoan_revoke_preserves_parent loans targetLid childId
      dsimp only at hPar
      cases h1 : findLoan (loans.map (fun l => if l.id == targetLid then { l with active := false } else l)) childId <;>
      cases h2 : findLoan loans childId
      · rfl
      · rw [h1, h2] at hPar; simp at hPar
      · rw [h1, h2] at hPar; simp at hPar
      · rename_i r1 r2
        rw [h1, h2] at hPar
        simp only [Option.map, Option.some.injEq] at hPar
        dsimp only
        rw [hPar]
        cases r2.parent with
        | none => rfl
        | some pid =>
            dsimp only
            cases (pid == ancId)
            · exact ih pid
            · rfl

/-- **`Safe_3c_A5_LentCannotEndLender`**:
    Over ANY open `V, R, BP` and ANY hostile validator, *"Nothing that is lent can be used to end what it is lent from"* (`A5`).
    Notice this also blocks the `main` bug (`decision.clj#L375-L397` `owner-over?`, flagged by `@attacker-w1` #13)
    where a borrowed loan carrying `canOwn = true` could revoke its own lender! -/
theorem Safe_3c_A5_LentCannotEndLender {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R)
    (actorLid : Nat) (hActor : act.actingLoanId = some actorLid)
    (ja : JudgedAct V R BP)
    (hLine : (evalGateAct st ls act).1.judgedLine = ls.judgedLine ++ [ja])
    (hTaken : ja.verdict = .taken) :
    (∀ targetLid, act.payload = .revokeLoan targetLid →
      isLentFrom maxLoanChainFuel ls.loans actorLid targetLid = false) ∧
    (∀ coS govOp, act.payload = .govern coS govOp →
      isBorrowedLoan ls.loans actorLid = false) := by
  rcases evalGateAct_dichotomy st ls act with ⟨r, hEq⟩ | ⟨callerWho, c', p', ls', hEq, _, _, _, _, _, _, hBr⟩
  · rw [hEq] at hLine
    have hja := append_singleton_inj hLine
    subst hja; simp at hTaken
  · constructor
    · intro targetLid hPay
      rcases hBr with ⟨coS, govOp, hGovPay, _⟩ | ⟨_, hOrd⟩
      · rw [hPay] at hGovPay; contradiction
      · exact (evalOrdinaryBranch_ok_props st ls ls' callerWho act hOrd).2.2.2.2.2.2.2.2.1 actorLid targetLid hActor hPay
    · intro coS govOp hPay
      rcases hBr with ⟨coS2, govOp2, hGovPay, hGovOk⟩ | ⟨hNotGov, _⟩
      · rw [hPay] at hGovPay
        injection hGovPay with h1 h2; subst h1; subst h2
        exact (evalGovBranch_ok_props st ls ls' act coS govOp hGovOk).2.2.2.2.1 actorLid hActor
      · exact False.elim (hNotGov coS govOp hPay)

/-- **`Safe_3d_WriteAndVoucherAuthorized`** (`RT-1C`, `RT-1D`, `RT-1E` Regression Guard):
    Every `Taken` `.writeFact` or `.spendVoucher` act on `(ls.lane, act.target.part)` is backed
    by an active root-to-leaf loan chain on `act.target.part` (`effectiveLoanRight = some eff` with
    `canWrite eff = true`), AND:
    1. On `.writeFact place val (some exp)`, `callerWho` holds `canSee` (or a valid human `ReleaseAuth`
       for `act.target`), closing the blind-writer CAS sequence-number oracle inside `Core.evalGateAct`;
    2. On `.spendVoucher v place val`:
       - `v` is authenticated against `ls.issuedVouchers` (`voucherAuthenticatedOnLane = true`,
         blocking wire voucher forgery on `:base` and `privatePart`, `RT-1C`);
       - `v.id ∉ ls.spentVouchers` and zero `aid ∈ v.ancestorVoucherIds` are in `ls.spentVouchers` (`RT-1D`);
       - if `callerWho ≠ v.issuer`, `RightLattice.canGive parentEff = true` (`RT-1C`);
       - if `v.expiry.maxTick = some maxT`, `st.latestClockTick ≤ maxT` holds EVEN WHEN
         `v.expiry.singleUse = true` (orthogonal `VoucherExpiry`, `RT-1E`)! -/
theorem Safe_3d_WriteAndVoucherAuthorized {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R)
    (callerWho : Principal) (hCaller : verifyWireCaller act.caller = some callerWho)
    (ja : JudgedAct V R BP)
    (hLine : (evalGateAct st ls act).1.judgedLine = ls.judgedLine ++ [ja])
    (hTaken : ja.verdict = .taken) :
    (∀ place val casSeq, act.payload = .writeFact place val casSeq →
      ∃ lid rec eff,
        act.actingLoanId = some lid ∧
        findLoan ls.loans lid = some rec ∧
        effectiveLoanRight maxLoanChainFuel ls.loans lid = some eff ∧
        rec.holder = callerWho ∧
        rec.part = act.target.part ∧
        RightLattice.canWrite eff = true ∧
        (∀ exp, casSeq = some exp →
          (RightLattice.canSee eff ||
           principalCanSeeScope st.lanes callerWho act.target ||
           releaseCoversScope st act.releaseAuth act.target act.target) = true)) ∧
    (∀ v place val, act.payload = .spendVoucher v place val →
      ∃ parentRec parentEff,
        voucherAuthenticatedOnLane ls.issuedVouchers ls.spentVouchers v = true ∧
        ls.spentVouchers.contains v.id = false ∧
        (v.ancestorVoucherIds.any (fun aid => ls.spentVouchers.contains aid)) = false ∧
        findLoan ls.loans v.parentLoan = some parentRec ∧
        effectiveLoanRight maxLoanChainFuel ls.loans v.parentLoan = some parentEff ∧
        parentRec.holder = v.issuer ∧
        parentRec.part = act.target.part ∧
        RightLe v.right parentEff ∧
        RightLattice.canWrite (RightLattice.meet v.right parentEff) = true ∧
        (callerWho ≠ v.issuer → RightLattice.canGive parentEff = true) ∧
        (∀ maxT, v.expiry.maxTick = some maxT → st.latestClockTick ≤ maxT)) := by
  rcases evalGateAct_dichotomy st ls act with ⟨r, hEq⟩ | ⟨cWho, c', p', ls', hEq, _, hCallEq, _, _, _, _, hBr⟩
  · rw [hEq] at hLine
    have hja := append_singleton_inj hLine
    subst hja; simp at hTaken
  · rw [hCaller] at hCallEq
    injection hCallEq with hWhoEq
    subst hWhoEq
    have hGetPay : (∀ coS op, act.payload ≠ .govern coS op) →
        ∃ lsMid, evalOrdinaryPayload st ls callerWho act = .ok lsMid := by
      intro hNotG
      rcases hBr with ⟨coS, govOp, hGovPay, _⟩ | ⟨_, hOrd⟩
      · exact False.elim (hNotG coS govOp hGovPay)
      · unfold evalOrdinaryBranch at hOrd
        let visFacts := validatorVisibleFacts st ls callerWho act
        let valOut := st.edition.hostileValidator ls.lane visFacts act
        let payloadBytes : Nat :=
          match act.payload with
          | .writeFact _ (some v) _ => ValueCarrier.byteSize (R := R) v
          | .spendVoucher _ _ v => ValueCarrier.byteSize (R := R) v
          | _ => 0
        change (if (decide (act.stepCost + valOut.extraSteps > st.edition.maxStepFuel) ||
                    decide (act.byteCost + valOut.extraBytes + payloadBytes > st.edition.maxByteBudget)) = true then _
                else _) = Except.ok ls' at hOrd
        cases hB1 : (decide (act.stepCost + valOut.extraSteps > st.edition.maxStepFuel) ||
                     decide (act.byteCost + valOut.extraBytes + payloadBytes > st.edition.maxByteBudget)) with
        | true => rw [hB1] at hOrd; contradiction
        | false =>
            rw [hB1] at hOrd
            simp only [Bool.false_eq_true, ↓reduceIte] at hOrd
            cases hB2 : ((act.readScopes ++ valOut.requestedScopes).any (fun s => s.lane != ls.lane)) with
            | true => rw [hB2] at hOrd; contradiction
            | false =>
                rw [hB2] at hOrd
                simp only [Bool.false_eq_true, ↓reduceIte] at hOrd
                let taints :=
                  serverTrackedTaintScopes st.lanes st.pendingWakeups st.principalTaint
                    act.caller act.target act.trigger act.readScopes valOut.requestedScopes
                let blind := valOut.requestedScopes.any (fun s => !principalCanSeeScope st.lanes callerWho s)
                let cross := taints.any (fun s => s != act.target)
                let leakOk : Bool :=
                  if !blind && !cross then true
                  else match act.releaseAuth with
                  | none => false
                  | some rel =>
                      validHumanReleaseFor st rel act.target &&
                      taints.all (fun s => (s == act.target && !blind) || rel.releasedScopes.contains s) &&
                      valOut.requestedScopes.all (fun s => principalCanSeeScope st.lanes callerWho s || rel.releasedScopes.contains s)
                change (if (!leakOk) = true then _ else _) = Except.ok ls' at hOrd
                cases hLk : leakOk with
                | false =>
                    have hNL : (!leakOk) = true := by rw [hLk]; rfl
                    simp only [hNL, ↓reduceIte] at hOrd; contradiction
                | true =>
                    have hNL : (!leakOk) = false := by rw [hLk]; rfl
                    simp only [hNL, Bool.false_eq_true, ↓reduceIte] at hOrd
                    change (if (!valOut.accept) = true then _ else _) = Except.ok ls' at hOrd
                    cases hAc : valOut.accept with
                    | false => rw [hAc] at hOrd; contradiction
                    | true =>
                        rw [hAc] at hOrd
                        simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hOrd
                        cases hP : evalOrdinaryPayload st ls callerWho act with
                        | error r => rw [hP] at hOrd; contradiction
                        | ok lsMid => exact ⟨lsMid, rfl⟩
    constructor
    · intro place val casSeq hPay
      obtain ⟨lsMid, hPayOk⟩ := hGetPay (by intro _ _ hG; rw [hPay] at hG; contradiction)
      unfold evalOrdinaryPayload at hPayOk
      rw [hPay] at hPayOk
      dsimp only at hPayOk
      cases hAL : act.actingLoanId with
      | none => rw [hAL] at hPayOk; contradiction
      | some lid =>
          rw [hAL] at hPayOk
          dsimp only at hPayOk
          cases hFL : findLoan ls.loans lid with
          | none => rw [hFL] at hPayOk; contradiction
          | some rec =>
              cases hEL : effectiveLoanRight maxLoanChainFuel ls.loans lid with
              | none => rw [hFL, hEL] at hPayOk; contradiction
              | some eff =>
                  rw [hFL, hEL] at hPayOk
                  dsimp only at hPayOk
                  cases hBad : (rec.holder != callerWho || rec.part != act.target.part || !RightLattice.canWrite eff) with
                  | true => rw [hBad] at hPayOk; contradiction
                  | false =>
                      rw [hBad] at hPayOk
                      simp only [Bool.false_eq_true, ↓reduceIte] at hPayOk
                      simp only [Bool.or_eq_false_iff, bne_eq_false_iff_eq, Bool.not_eq_false'] at hBad
                      refine ⟨lid, rec, eff, rfl, hFL, hEL, hBad.1.1, hBad.1.2, hBad.2, ?_⟩
                      intro exp hCas
                      subst hCas
                      dsimp only at hPayOk
                      cases hSee : (RightLattice.canSee eff ||
                                    principalCanSeeScope st.lanes callerWho act.target ||
                                    releaseCoversScope st act.releaseAuth act.target act.target) with
                      | false => rw [hSee] at hPayOk; contradiction
                      | true => rfl
    · intro v place val hPay
      obtain ⟨lsMid, hPayOk⟩ := hGetPay (by intro _ _ hG; rw [hPay] at hG; contradiction)
      unfold evalOrdinaryPayload at hPayOk
      rw [hPay] at hPayOk
      dsimp only at hPayOk
      let granteeOk : Bool := match v.grantee with | none => true | some g => g == callerWho
      let alreadySpent : Bool := ls.spentVouchers.contains v.id || v.ancestorVoucherIds.any (fun aid => ls.spentVouchers.contains aid)
      change (if ((v.target != act.target) || !granteeOk || alreadySpent || !voucherAuthenticatedOnLane ls.issuedVouchers ls.spentVouchers v) = true then _ else _) = Except.ok lsMid at hPayOk
      cases hPre : ((v.target != act.target) || !granteeOk || alreadySpent || !voucherAuthenticatedOnLane ls.issuedVouchers ls.spentVouchers v) with
      | true => rw [hPre] at hPayOk; contradiction
      | false =>
          rw [hPre] at hPayOk
          simp only [Bool.false_eq_true, ↓reduceIte] at hPayOk
          cases hPF : findLoan ls.loans v.parentLoan with
          | none => rw [hPF] at hPayOk; contradiction
          | some parentRec =>
              cases hPE : effectiveLoanRight maxLoanChainFuel ls.loans v.parentLoan with
              | none => rw [hPF, hPE] at hPayOk; contradiction
              | some parentEff =>
                  rw [hPF, hPE] at hPayOk
                  dsimp only at hPayOk
                  let expiryOk : Bool := match v.expiry.maxTick with | none => true | some maxTick => decide (st.latestClockTick ≤ maxTick)
                  change (if ((parentRec.holder != v.issuer) || (parentRec.part != act.target.part) ||
                              !((callerWho == v.issuer) || RightLattice.canGive parentEff) || !expiryOk ||
                              !rightNarrowed v.right parentEff || !RightLattice.canWrite (RightLattice.meet v.right parentEff)) = true then _ else _) = Except.ok lsMid at hPayOk
                  cases hPost : ((parentRec.holder != v.issuer) || (parentRec.part != act.target.part) ||
                                 !((callerWho == v.issuer) || RightLattice.canGive parentEff) || !expiryOk ||
                                 !rightNarrowed v.right parentEff || !RightLattice.canWrite (RightLattice.meet v.right parentEff)) with
                  | true => rw [hPost] at hPayOk; contradiction
                  | false =>
                      dsimp only [alreadySpent, expiryOk] at hPre hPost
                      simp only [Bool.or_eq_false_iff, Bool.not_eq_false', bne_eq_false_iff_eq] at hPre hPost
                      refine ⟨parentRec, parentEff, hPre.2, hPre.1.2.1, hPre.1.2.2, rfl, rfl,
                        hPost.1.1.1.1.1, hPost.1.1.1.1.2,
                        (rightNarrowed_eq_true_iff _ _).mp hPost.1.2,
                        hPost.2, ?_, ?_⟩
                      · intro hNe
                        have hDel := hPost.1.1.1.2
                        have hBeqF : (callerWho == v.issuer) = false := beq_false_of_ne hNe
                        rw [hBeqF, Bool.false_or] at hDel
                        exact hDel
                      · intro maxT hMax
                        have hExp := hPost.1.1.2
                        rw [hMax] at hExp
                        exact of_decide_eq_true hExp

set_option maxHeartbeats 4800000 in
theorem Reach_3_DelegationRevocationAndA5Trace :
    ∃ s0 s4 : ClusterState (OpenVal StdRight) StdRight BasePoint,
      ClusterTrace s0 s4 ∧
      ∃ ls : LaneState (OpenVal StdRight) StdRight BasePoint,
        findLane s4.lanes ashaLane = some ls ∧
        ls.judgedLine.map (·.verdict) =
          [ .refused .rightWideningDenied,
            .taken,
            .refused .lentCannotEndLender_A5,
            .taken ] ∧
        effectiveLoanRight maxLoanChainFuel ls.loans 5 = none ∧
        isLentFrom maxLoanChainFuel ls.loans 5 2 = true := by
  let ls0 : LaneState (OpenVal StdRight) StdRight BasePoint :=
    { (mkSingleOwnerLane ashaLane ashaPerson) with
      loans :=
        { id := 3, holder := benPerson, part := .exportPart,
          right := StdRight.delegator, parent := some 2, active := true } ::
        (mkSingleOwnerLane ashaLane ashaPerson).loans }
  let s0 := mkGenesisCluster [ls0]
  let ops : List (ScriptOp (OpenVal StdRight) StdRight BasePoint) :=
    [ .act ashaLane { actId := 1, caller := .signedByCoreKey benPerson 3 true, actingLoanId := some 3,
                      target := ⟨ashaLane, .exportPart⟩,
                      payload := .lendRight 4 bioAgent .exportPart StdRight.fullOwner true },
      .act ashaLane { actId := 2, caller := .signedByCoreKey benPerson 3 true, actingLoanId := some 3,
                      target := ⟨ashaLane, .exportPart⟩,
                      payload := .lendRight 5 bioAgent .exportPart StdRight.seeWrite true },
      .act ashaLane { actId := 3, caller := .signedByCoreKey bioAgent 6 true, actingLoanId := some 5,
                      target := ⟨ashaLane, .exportPart⟩, payload := .revokeLoan 2 },
      .act ashaLane { actId := 4, caller := .signedByCoreKey ashaPerson 2 true, actingLoanId := some 2,
                      target := ⟨ashaLane, .exportPart⟩, payload := .revokeLoan 3 } ]
  have hCheck :
      ((runScript s0 ops).bind (fun s => findLane s.lanes ashaLane)).map
        (fun l => (l.judgedLine.map (·.verdict),
                   effectiveLoanRight maxLoanChainFuel l.loans 5,
                   isLentFrom maxLoanChainFuel l.loans 5 2)) =
      some ([.refused .rightWideningDenied, .taken, .refused .lentCannotEndLender_A5, .taken],
            none, true) := rfl
  cases hRun : runScript s0 ops with
  | none => rw [hRun] at hCheck; contradiction
  | some s4 =>
      rw [hRun] at hCheck
      dsimp only [Option.bind] at hCheck
      cases hFind : findLane s4.lanes ashaLane with
      | none => rw [hFind] at hCheck; contradiction
      | some ls =>
          rw [hFind] at hCheck
          simp only [Option.map, Option.some.injEq, Prod.mk.injEq] at hCheck
          exact ⟨s0, s4, runScript_trace hRun, ls, hFind, hCheck.1, hCheck.2.1, hCheck.2.2⟩

/-! ============================================================================
    §2.2 #4 · Closed Fixed Governance Path (`S72`, `S73`), 2-Step Sybil Coup,
    & Call 4 vs Call 5 Branch Analysis
    ============================================================================ -/

theorem Safe_4a_NoDeadEndGovernance_S72
    (policy : GovFloorPolicy) (prev next : LaneGov)
    (signers : List Principal) (op : GovOp)
    (hEval : evalGovTransition policy prev signers op = some next) :
    (prev.isBase = true → next.isBase = true ∧ next.closed = false ∧ hasValidSignerSet next = true) ∧
    (hasValidSignerSet next = true ∨ (op = .closeLaneOnPurpose ∧ prev.isBase = false ∧ next.closed = true)) := by
  unfold evalGovTransition at hEval
  cases hPrevClosed : prev.closed with
  | true => rw [hPrevClosed] at hEval; contradiction
  | false =>
      rw [hPrevClosed] at hEval
      simp only [Bool.false_eq_true, ↓reduceIte] at hEval
      cases hSat : satisfiesActiveQuorum prev signers with
      | false => rw [hSat] at hEval; contradiction
      | true =>
          rw [hSat] at hEval
          simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hEval
          let curOwners := dedupPrincipals prev.owners
          let signedOwnerCount := participatingOwnerCount curOwners signers
          let s73Ok := match policy with
            | .s72Only => true
            | .waist1Floor_S72_S73 | .strictMajorityInFloor =>
                if curOwners.length ≥ 2 then decide (signedOwnerCount ≥ 2) else true
          let majOk := match policy with
            | .strictMajorityInFloor => decide (2 * signedOwnerCount > curOwners.length)
            | _ => true
          change (if (!s73Ok || !majOk) = true then none else _) = some next at hEval
          cases hGuard : (!s73Ok || !majOk) with
          | true => simp only [hGuard, ↓reduceIte] at hEval; contradiction
          | false =>
              simp only [hGuard, Bool.false_eq_true, ↓reduceIte] at hEval
              cases op with
              | closeLaneOnPurpose =>
                  dsimp only at hEval
                  cases hBase : prev.isBase with
                  | true => rw [hBase] at hEval; contradiction
                  | false =>
                      rw [hBase] at hEval
                      injection hEval with hNext
                      subst hNext
                      exact ⟨fun hB => by contradiction, Or.inr ⟨rfl, rfl, rfl⟩⟩
              | updateOwnersAndQuorums rawOwners rawQuorums =>
                  have hAnyValid : (rawQuorums.map dedupPrincipals).any (validQuorumFor (dedupPrincipals rawOwners)) = true := by
                    cases policy with
                    | s72Only =>
                        dsimp only at hEval
                        split at hEval
                        · rename_i hG; simp only [Bool.and_eq_true] at hG; exact hG.1.2
                        · contradiction
                    | waist1Floor_S72_S73 =>
                        dsimp only at hEval
                        by_cases hL2 : (dedupPrincipals rawOwners).length ≥ 2
                        · simp only [hL2, ↓reduceIte] at hEval
                          split at hEval
                          · rename_i hG; simp only [Bool.and_eq_true] at hG; exact hG.1.2
                          · contradiction
                        · simp only [hL2, ↓reduceIte] at hEval
                          split at hEval
                          · rename_i hG; simp only [Bool.and_eq_true] at hG; exact hG.1.2
                          · contradiction
                    | strictMajorityInFloor =>
                        dsimp only at hEval
                        split at hEval
                        · rename_i hG; simp only [Bool.and_eq_true] at hG; exact hG.1.2
                        · contradiction
                  have hNextEq : next = { isBase := prev.isBase, closed := false, owners := dedupPrincipals rawOwners, quorums := rawQuorums.map dedupPrincipals } := by
                    cases policy with
                    | s72Only =>
                        dsimp only at hEval
                        split at hEval
                        · injection hEval with hN; exact hN.symm
                        · contradiction
                    | waist1Floor_S72_S73 =>
                        dsimp only at hEval
                        by_cases hL2 : (dedupPrincipals rawOwners).length ≥ 2
                        · simp only [hL2, ↓reduceIte] at hEval
                          split at hEval
                          · injection hEval with hN; exact hN.symm
                          · contradiction
                        · simp only [hL2, ↓reduceIte] at hEval
                          split at hEval
                          · injection hEval with hN; exact hN.symm
                          · contradiction
                    | strictMajorityInFloor =>
                        dsimp only at hEval
                        split at hEval
                        · injection hEval with hN; exact hN.symm
                        · contradiction
                  subst hNextEq
                  have hHasValid : hasValidSignerSet
                      { isBase := prev.isBase, closed := false, owners := dedupPrincipals rawOwners, quorums := rawQuorums.map dedupPrincipals } = true := by
                    simp [hasValidSignerSet, hAnyValid]
                  exact ⟨fun hB => ⟨hB, rfl, hHasValid⟩, Or.inl hHasValid⟩

/-- **`Safe_4a_KeyedGateGovernanceNeverBricks_S72`** (`RT-2B` Regression Guard):
    Whenever `evalKeyedGovTransition coreKeyRing policy prev signers op = some next`
    (which `evalGovBranch` enforces on every `.govern` act):
    1. Either `!prev.isBase ∧ next.closed = true` (`S72` intentional closure), OR
       `next.closed = false ∧ hasValidKeyedSignerSet coreKeyRing next = true`;
    2. Whenever `next.closed = false`, there constructively exists a concrete core-key-signed
       `List WireCaller` whose verified signers under `verifyCoreKeyCaller coreKeyRing`
       satisfy `satisfiesActiveQuorum next = true` (proving `0` runnable signer-set lockouts
       like `RT-2B` are impossible!). -/
theorem Safe_4a_KeyedGateGovernanceNeverBricks_S72
    (coreKeyRing : Principal → List Nat) (policy : GovFloorPolicy)
    (prev next : LaneGov) (signers : List Principal) (op : GovOp)
    (hEval : evalKeyedGovTransition coreKeyRing policy prev signers op = some next) :
    ((prev.isBase = true → next.isBase = true ∧ next.closed = false ∧ hasValidKeyedSignerSet coreKeyRing next = true) ∧
     (hasValidKeyedSignerSet coreKeyRing next = true ∨ (op = .closeLaneOnPurpose ∧ prev.isBase = false ∧ next.closed = true))) ∧
    (next.closed = false →
      ∃ wireSigners : List WireCaller,
        satisfiesActiveQuorum next (wireSigners.filterMap (verifyCoreKeyCaller coreKeyRing)) = true) := by
  unfold evalKeyedGovTransition at hEval
  cases hTr : evalGovTransition policy prev signers op with
  | none => rw [hTr] at hEval; contradiction
  | some ng =>
      rw [hTr] at hEval
      dsimp only at hEval
      have hBaseProps := Safe_4a_NoDeadEndGovernance_S72 policy prev ng signers op hTr
      cases hCl : ng.closed with
      | true =>
          rw [hCl] at hEval
          simp only [Bool.true_or, ↓reduceIte, Option.some.injEq] at hEval
          subst hEval
          rcases hBaseProps.2 with hHas | hClose
          · unfold hasValidSignerSet at hHas; rw [hCl] at hHas; simp at hHas
          · refine ⟨⟨fun hB => by rw [hB] at hClose; simp at hClose, Or.inr hClose⟩,
                    fun hNotCl => by rw [hCl] at hNotCl; contradiction⟩
      | false =>
          rw [hCl] at hEval
          simp only [Bool.false_or] at hEval
          cases hKeyed : (ng.quorums.all (validKeyedQuorumFor coreKeyRing ng.owners) &&
                          hasValidKeyedSignerSet coreKeyRing ng) with
          | false => rw [hKeyed] at hEval; contradiction
          | true =>
              rw [hKeyed] at hEval
              simp only [↓reduceIte, Option.some.injEq] at hEval
              subst hEval
              simp only [Bool.and_eq_true] at hKeyed
              refine ⟨⟨fun hB => ⟨(hBaseProps.1 hB).1, hCl, hKeyed.2⟩, Or.inl hKeyed.2⟩, ?_⟩
              intro _
              have hHasK := hKeyed.2
              unfold hasValidKeyedSignerSet at hHasK
              rw [hCl] at hHasK
              simp only [Bool.not_false, Bool.true_and] at hHasK
              obtain ⟨q, hqMem, hqValid⟩ := List.any_eq_true.mp hHasK
              let mkWire (p : Principal) : WireCaller :=
                match coreKeyRing p with
                | k :: _ => .signedByCoreKey p k true
                | [] => .unsignedAnonymous
              refine ⟨q.map mkWire, ?_⟩
              unfold satisfiesActiveQuorum
              rw [hCl]
              simp only [Bool.not_false, Bool.true_and]
              apply List.any_eq_true.mpr
              refine ⟨q, hqMem, ?_⟩
              unfold validKeyedQuorumFor at hqValid
              simp only [Bool.and_eq_true] at hqValid
              have hVq : validQuorumFor ng.owners q = true := by
                unfold validQuorumFor
                simp only [Bool.and_eq_true]
                refine ⟨hqValid.1, List.all_eq_true.mpr ?_⟩
                intro p hp
                exact ((Bool.and_eq_true _ _).mp (List.all_eq_true.mp hqValid.2 p hp)).1
              simp only [hVq, Bool.true_and]
              apply List.all_eq_true.mpr
              intro p hpQ
              have hpDedup : p ∈ dedupPrincipals q := by
                have hMemIff : ∀ (xs : List Principal), ∀ x : Principal, x ∈ dedupPrincipals xs ↔ x ∈ xs := by
                  intro xs
                  induction xs with
                  | nil =>
                      intro x; simp [dedupPrincipals]
                  | cons hd tl ih =>
                      intro x
                      simp only [dedupPrincipals]
                      cases hC : (dedupPrincipals tl).contains hd with
                      | true =>
                          simp only [↓reduceIte, ih x, List.mem_cons]
                          have hHdIn : hd ∈ tl := (ih hd).mp (List.contains_iff_mem.mp hC)
                          exact ⟨fun h => Or.inr h, fun h => h.elim (fun hEq => hEq ▸ hHdIn) id⟩
                      | false =>
                          simp only [Bool.false_eq_true, ↓reduceIte, List.mem_cons, ih x]
                exact (hMemIff q p).mpr hpQ
              have hpKeyed := ((Bool.and_eq_true _ _).mp (List.all_eq_true.mp hqValid.2 p hpDedup)).2
              unfold principalHasCoreKey at hpKeyed
              cases hKr : coreKeyRing p with
              | nil => rw [hKr] at hpKeyed; simp at hpKeyed
              | cons k ks =>
                  apply List.contains_iff_mem.mpr
                  rw [List.mem_filterMap]
                  refine ⟨mkWire p, List.mem_map_of_mem hpQ, ?_⟩
                  dsimp only [mkWire]
                  rw [hKr]
                  simp [verifyCoreKeyCaller, hKr]

theorem Safe_4b_FixedGovImmuneToHostileValidator {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R)
    (coSigners : List WireCaller) (op : GovOp)
    (hGov : act.payload = .govern coSigners op)
    (hostileFn1 hostileFn2 : LaneId → List (FactCell V) → ArrivedAct V R → ValidatorOutcome) :
    evalGateAct { st with edition := { st.edition with hostileValidator := hostileFn1 } } ls act =
    evalGateAct { st with edition := { st.edition with hostileValidator := hostileFn2 } } ls act := by
  cases act with
  | mk actId caller actingLoanId target payload seen readScopes outsideFacts releaseAuth trigger spawned stepCost byteCost codeDigest =>
      dsimp only at hGov
      subst hGov
      unfold evalGateAct evalWatchTrigger evalGovBranch validHumanReleaseFor
      rfl

theorem Safe_4c_S73_NoUnilateralMultiOwnerClosureOrTakeover
    (prev : LaneGov) (signers : List Principal) (op : GovOp)
    (hMulti : (dedupPrincipals prev.owners).length ≥ 2)
    (hSingle : participatingOwnerCount (dedupPrincipals prev.owners) signers < 2) :
    evalGovTransition .waist1Floor_S72_S73 prev signers op = none ∧
    evalGovTransition .strictMajorityInFloor prev signers op = none := by
  have hNotGe : decide (participatingOwnerCount (dedupPrincipals prev.owners) signers ≥ 2) = false :=
    decide_eq_false (Nat.not_le_of_lt hSingle)
  constructor
  · unfold evalGovTransition
    cases prev.closed with
    | true => rfl
    | false =>
        simp only [Bool.false_eq_true, ↓reduceIte]
        cases satisfiesActiveQuorum prev signers with
        | false => rfl
        | true =>
            simp [hMulti, hNotGe]
  · unfold evalGovTransition
    cases prev.closed with
    | true => rfl
    | false =>
        simp only [Bool.false_eq_true, ↓reduceIte]
        cases satisfiesActiveQuorum prev signers with
        | false => rfl
        | true =>
            simp [hMulti, hNotGe]

/-- **`Safe_4d_BlocksTwoStepSybilOwnerInflationCoup`** (`@attacker-w1` #13 Finding `A2-F3`):
    If `S73` were checked ONLY when removing owners or closing a lane (allowing 1 co-owner `sid` in `{sid, asha}`
    to unilaterally add 2 sybil co-owners `{carol, dave}`), then in Step 2 `{sid, carol, dave}` (`3 > 4/2`)
    would satisfy BOTH `S73` (`3 >= 2`) AND `2k > n` (`6 > 4`) to purge `asha`!
    Our `evalGovTransition` checks `signedOwnerCount >= 2` of **pre-existing standing owners** on ALL
    `updateOwnersAndQuorums` transitions (including owner additions!), blocking Step 1 (`= none`)! -/
theorem Safe_4d_BlocksTwoStepSybilOwnerInflationCoup :
    let twoOwnerGov : LaneGov :=
      { isBase := false, closed := false,
        owners := [sidPerson, ashaPerson],
        quorums := [[sidPerson], [ashaPerson], [sidPerson, ashaPerson]] }
    let inflatedOwners := [sidPerson, ashaPerson, carolPerson, davePerson]
    let inflatedMajQuorums :=
      [[sidPerson, carolPerson, davePerson], [sidPerson, ashaPerson, carolPerson]]
    -- Step 1 attempt by `sidPerson` alone to inflate `{sid, asha}` -> `{sid, asha, carol, dave}` is BLOCKED:
    evalGovTransition .waist1Floor_S72_S73 twoOwnerGov [sidPerson]
      (.updateOwnersAndQuorums inflatedOwners inflatedMajQuorums) = none ∧
    evalGovTransition .strictMajorityInFloor twoOwnerGov [sidPerson]
      (.updateOwnersAndQuorums inflatedOwners inflatedMajQuorums) = none := by
  decide

/-! ### Pigeonhole Quorum Intersection (`2k > n`) & Call 4 vs Call 5 Branch Analysis -/

private theorem length_erase_add_one {α : Type} [BEq α] [LawfulBEq α]
    {x : α} : ∀ {U : List α}, x ∈ U → (U.erase x).length + 1 = U.length
  | [], h => nomatch h
  | u :: us, h => by
      simp only [List.erase_cons]
      by_cases hEq : (u == x) = true
      · simp [hEq]
      · have hEqF : (u == x) = false := Bool.eq_false_iff.mpr hEq
        simp only [hEqF, Bool.false_eq_true, ↓reduceIte, List.length_cons]
        cases h with
        | head =>
            have : (x == x) = true := beq_self_eq_true x
            rw [this] at hEqF; contradiction
        | tail _ hMem =>
            have ih := length_erase_add_one hMem
            omega

private theorem mem_erase_of_ne_mem {α : Type} [BEq α] [LawfulBEq α]
    {x y : α} (hne : y ≠ x) : ∀ {U : List α}, y ∈ U → y ∈ U.erase x
  | [], h => nomatch h
  | u :: us, h => by
      simp only [List.erase_cons]
      by_cases hEq : (u == x) = true
      · simp only [hEq, ↓reduceIte]
        have hu : u = x := eq_of_beq hEq
        cases h with
        | head => exfalso; exact hne hu
        | tail _ hm => exact hm
      · have hEqF : (u == x) = false := Bool.eq_false_iff.mpr hEq
        simp only [hEqF, Bool.false_eq_true, ↓reduceIte]
        cases h with
        | head => exact .head _
        | tail _ hm => exact .tail _ (mem_erase_of_ne_mem hne hm)

theorem nodup_subset_length_le {α : Type} [DecidableEq α] :
    ∀ (S U : List α), S.Nodup → (∀ x ∈ S, x ∈ U) → S.length ≤ U.length
  | [], _, _, _ => Nat.zero_le _
  | a :: S', U, hNodup, hSub => by
      have haNotMem : a ∉ S' := (List.nodup_cons.mp hNodup).1
      have hNodup' : S'.Nodup := (List.nodup_cons.mp hNodup).2
      have haU : a ∈ U := hSub a (.head _)
      have hSub' : ∀ y ∈ S', y ∈ U.erase a := by
        intro y hy
        have hne : y ≠ a := fun hEq => haNotMem (hEq ▸ hy)
        exact mem_erase_of_ne_mem hne (hSub y (.tail _ hy))
      have ih := nodup_subset_length_le S' (U.erase a) hNodup' hSub'
      have hLen := length_erase_add_one haU
      simp only [List.length_cons]
      omega

theorem Theorem_2kGtN_MajorityQuorumsIntersect
    (owners q1 q2 : List Principal)
    (hN1 : q1.Nodup) (hN2 : q2.Nodup)
    (hSub1 : ∀ p ∈ q1, p ∈ owners) (hSub2 : ∀ p ∈ q2, p ∈ owners)
    (hMaj1 : 2 * q1.length > owners.length) (hMaj2 : 2 * q2.length > owners.length) :
    ∃ p : Principal, p ∈ q1 ∧ p ∈ q2 := by
  by_cases hAny : (q1.any (fun p => q2.contains p)) = true
  · obtain ⟨p, hp1, hp2b⟩ := List.any_eq_true.mp hAny
    exact ⟨p, hp1, List.contains_iff_mem.mp hp2b⟩
  · exfalso
    have hDisj : ∀ p ∈ q1, p ∉ q2 := by
      intro p hp1 hp2
      have : (q1.any (fun x => q2.contains x)) = true :=
        List.any_eq_true.mpr ⟨p, hp1, List.contains_iff_mem.mpr hp2⟩
      exact hAny this
    have hNodupApp : (q1 ++ q2).Nodup := List.nodup_append.mpr ⟨hN1, hN2, fun a ha b hb hab => hDisj a ha (hab ▸ hb)⟩
    have hSubApp : ∀ p ∈ q1 ++ q2, p ∈ owners := by
      intro p hp
      cases List.mem_append.mp hp with
      | inl h1 => exact hSub1 p h1
      | inr h2 => exact hSub2 p h2
    have hBound := nodup_subset_length_le (q1 ++ q2) owners hNodupApp hSubApp
    rw [List.length_append] at hBound
    omega

theorem Call4_vs_Call5_TwoOfFiveTradeoff :
    let fiveOwners := [sidPerson, ashaPerson, benPerson, carolPerson, davePerson]
    let twoQuorum := [sidPerson, ashaPerson]
    let fiveGov2of5 : LaneGov :=
      { isBase := false, closed := false, owners := fiveOwners, quorums := [twoQuorum] }
    (evalGovTransition .waist1Floor_S72_S73 fiveGov2of5 [sidPerson]
      (.updateOwnersAndQuorums [sidPerson] [[sidPerson]]) = none) ∧
    (evalGovTransition .waist1Floor_S72_S73
      { isBase := false, closed := false, owners := [sidPerson], quorums := [[sidPerson]] }
      [sidPerson] (.updateOwnersAndQuorums fiveOwners [twoQuorum]) ≠ none) ∧
    (evalGovTransition .waist1Floor_S72_S73 fiveGov2of5 [sidPerson, ashaPerson]
      (.updateOwnersAndQuorums [sidPerson, ashaPerson] [[sidPerson, ashaPerson]]) ≠ none) ∧
    (evalGovTransition .strictMajorityInFloor fiveGov2of5 [sidPerson, ashaPerson]
      (.updateOwnersAndQuorums [sidPerson, ashaPerson] [[sidPerson, ashaPerson]]) = none) ∧
    (evalGovTransition .strictMajorityInFloor
      { isBase := false, closed := false, owners := [sidPerson], quorums := [[sidPerson]] }
      [sidPerson] (.updateOwnersAndQuorums fiveOwners [twoQuorum]) = none) := by
  decide

theorem HardCase2_GroupOwner_OpaqueVsHumanSigners :
    let groupVoice := Principal.agent "research-group-voice" "asha"
    let opaqueGroupGov : LaneGov :=
      { isBase := false, closed := false, owners := [groupVoice], quorums := [[groupVoice]] }
    let humanGroupGov : LaneGov :=
      { isBase := false, closed := false,
        owners := [ashaPerson, benPerson, carolPerson],
        quorums := [[ashaPerson, benPerson], [benPerson, carolPerson], [ashaPerson, carolPerson]] }
    (evalGovTransition .waist1Floor_S72_S73 opaqueGroupGov [groupVoice] .closeLaneOnPurpose ≠ none) ∧
    (evalGovTransition .waist1Floor_S72_S73 humanGroupGov [ashaPerson] .closeLaneOnPurpose = none) ∧
    (evalGovTransition .waist1Floor_S72_S73 humanGroupGov [ashaPerson, benPerson] .closeLaneOnPurpose ≠ none) := by
  decide

set_option maxHeartbeats 800000 in
theorem Reach_4_GovernanceS72AndS73Trace :
    ∃ s0 s4 : ClusterState (OpenVal StdRight) StdRight BasePoint,
      ClusterTrace s0 s4 ∧
      ∃ baseLs sidLs : LaneState (OpenVal StdRight) StdRight BasePoint,
        findLane s4.lanes .base = some baseLs ∧
        findLane s4.lanes sidLane = some sidLs ∧
        baseLs.gov.closed = false ∧
        sidLs.gov.closed = true ∧
        sidLs.judgedLine.map (·.verdict) = [.taken, .refused .governanceDenied, .taken] := by
  let brickedValidatorEd : EditionConfig (OpenVal StdRight) StdRight :=
    { permissiveEdition with
      hostileValidator := fun _ _ _ => { extraSteps := 50, extraBytes := 90, accept := false } }
  let s0 := mkGenesisCluster [mkSingleOwnerLane .base sidPerson, mkSingleOwnerLane sidLane sidPerson] brickedValidatorEd
  let ops : List (ScriptOp (OpenVal StdRight) StdRight BasePoint) :=
    [ .act .base { actId := 1, caller := .signedByCoreKey sidPerson 1 true, actingLoanId := none,
                   target := ⟨.base, .exportPart⟩, payload := .govern [] .closeLaneOnPurpose },
      .act sidLane { actId := 2, caller := .signedByCoreKey sidPerson 1 true, actingLoanId := none,
                     target := ⟨sidLane, .exportPart⟩,
                     payload := .govern [] (.updateOwnersAndQuorums [sidPerson, ashaPerson] [[sidPerson, ashaPerson]]) },
      .act sidLane { actId := 3, caller := .signedByCoreKey sidPerson 1 true, actingLoanId := none,
                     target := ⟨sidLane, .exportPart⟩, payload := .govern [] .closeLaneOnPurpose },
      .act sidLane { actId := 4, caller := .signedByCoreKey sidPerson 1 true, actingLoanId := none,
                     target := ⟨sidLane, .exportPart⟩,
                     payload := .govern [.signedByCoreKey ashaPerson 2 true] .closeLaneOnPurpose } ]
  have hCheck :
      (match runScript s0 ops with
       | none => none
       | some s =>
           match findLane s.lanes .base, findLane s.lanes sidLane with
           | some bL, some sL => some (bL.gov.closed, sL.gov.closed, sL.judgedLine.map (·.verdict))
           | _, _ => none) =
      some (false, true, [.taken, .refused .governanceDenied, .taken]) := rfl
  cases hRun : runScript s0 ops with
  | none => rw [hRun] at hCheck; contradiction
  | some s4 =>
      rw [hRun] at hCheck
      dsimp only at hCheck
      cases hFB : findLane s4.lanes .base with
      | none => rw [hFB] at hCheck; contradiction
      | some baseLs =>
          rw [hFB] at hCheck
          cases hFS : findLane s4.lanes sidLane with
          | none => rw [hFS] at hCheck; contradiction
          | some sidLs =>
              rw [hFS] at hCheck
              simp only [Option.some.injEq, Prod.mk.injEq] at hCheck
              exact ⟨s0, s4, runScript_trace hRun, baseLs, sidLs, hFB, hFS, hCheck.1, hCheck.2.1, hCheck.2.2⟩

/-! ============================================================================
    §2.2 #5 · Bounded Fuel, Conserved Branching Cascade Termination, & `A7`
    ============================================================================ -/

theorem Safe_5a_BoundedTurnResources {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R)
    (ja : JudgedAct V R BP)
    (hLine : (evalGateAct st ls act).1.judgedLine = ls.judgedLine ++ [ja])
    (hTaken : ja.verdict = .taken) :
    act.stepCost ≤ st.edition.maxStepFuel ∧ act.byteCost ≤ st.edition.maxByteBudget := by
  rcases evalGateAct_dichotomy st ls act with ⟨r, hEq⟩ | ⟨callerWho, c', p', ls', hEq, _, _, _, _, _, _, hBr⟩
  · rw [hEq] at hLine
    have hja := append_singleton_inj hLine
    subst hja; simp at hTaken
  · rcases hBr with ⟨coS, govOp, _, hGov⟩ | ⟨_, hOrd⟩
    · have hp := evalGovBranch_ok_props st ls ls' act coS govOp hGov
      exact ⟨hp.2.2.1, hp.2.2.2.1⟩
    · have hp := evalOrdinaryBranch_ok_props st ls ls' callerWho act hOrd
      exact ⟨hp.2.2.1, hp.2.2.2.1⟩

def pendingBudgetSum : List PendingWakeup → Nat
  | [] => 0
  | w :: ws => w.budget + pendingBudgetSum ws

private theorem pendingBudgetSum_append (a b : List PendingWakeup) :
    pendingBudgetSum (a ++ b) = pendingBudgetSum a + pendingBudgetSum b := by
  induction a with
  | nil => simp [pendingBudgetSum]
  | cons x xs ih => simp [pendingBudgetSum, ih]; omega

private theorem sumChildBudgets_foldl_aux (cs : List ChildWakeup) (acc : Nat) :
    cs.foldl (fun a c => a + c.budget) acc =
    acc + cs.foldl (fun a c => a + c.budget) 0 := by
  induction cs generalizing acc with
  | nil => simp
  | cons c rest ih =>
      simp only [List.foldl]
      rw [ih (acc + c.budget), ih (0 + c.budget)]
      omega

private theorem pendingBudgetSum_map_children (cs : List ChildWakeup) (wScope : ScopeAddr)
    (depth : Nat) (inh : List ScopeAddr) :
    pendingBudgetSum (cs.map (fun c =>
      { eventId := c.eventId, wakingScope := wScope,
        targetScope := c.targetScope, budget := c.budget, hopDepth := depth, inheritedTaint := inh })) =
    sumChildBudgets cs := by
  unfold sumChildBudgets
  induction cs with
  | nil => rfl
  | cons c rest ih =>
      simp only [List.map, pendingBudgetSum, List.foldl]
      rw [sumChildBudgets_foldl_aux rest (0 + c.budget)]
      unfold sumChildBudgets at ih
      omega

private theorem pendingBudgetSum_filter_le (p : PendingWakeup → Bool) :
    ∀ ws : List PendingWakeup, pendingBudgetSum (ws.filter p) ≤ pendingBudgetSum ws
  | [] => Nat.le_refl 0
  | w :: rest => by
      simp only [List.filter]
      have ih := pendingBudgetSum_filter_le p rest
      cases p w <;> simp [pendingBudgetSum] <;> omega

private theorem pendingBudgetSum_filter_remove_mem (p : PendingWakeup → Bool)
    {w : PendingWakeup} (hFalse : p w = false) :
    ∀ {ws : List PendingWakeup}, w ∈ ws →
      pendingBudgetSum (ws.filter p) + w.budget ≤ pendingBudgetSum ws
  | [], h => nomatch h
  | x :: rest, h => by
      cases h with
      | head =>
          simp only [List.filter, hFalse, pendingBudgetSum]
          have hLe := pendingBudgetSum_filter_le p rest
          omega
      | tail _ hMem =>
          have ih := pendingBudgetSum_filter_remove_mem p hFalse hMem
          simp only [List.filter]
          cases p x <;> simp [pendingBudgetSum] <;> omega

theorem Safe_5b_ConservedCascadeStepDecreasesPotential {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R)
    (evId : Nat) (wakeScope : ScopeAddr) (allocB depth : Nat) (sessTaint : List ScopeAddr)
    (hTrig : act.trigger = .automatedReaction evId wakeScope allocB depth sessTaint)
    (ja : JudgedAct V R BP)
    (hLine : (evalGateAct st ls act).1.judgedLine = ls.judgedLine ++ [ja])
    (hTaken : ja.verdict = .taken) :
    let (_, consumed', pending') := evalGateAct st ls act
    let wKey : ScopedWatchKey := { targetScope := act.target, wakingScope := wakeScope, eventId := evId }
    wKey ∉ st.consumedWatchEvents ∧
    wKey ∈ consumed' ∧
    allocB ≥ 1 ∧
    depth < st.edition.maxHopDepth ∧
    pendingBudgetSum pending' + 1 ≤ pendingBudgetSum st.pendingWakeups := by
  rcases evalGateAct_dichotomy st ls act with ⟨r, hEq⟩ | ⟨callerWho, c', p', ls', hEq, _, _, _, _, _, hWatch, _⟩
  · rw [hEq] at hLine
    have hja := append_singleton_inj hLine
    subst hja; simp at hTaken
  · rw [hEq]
    dsimp only
    unfold evalWatchTrigger at hWatch
    cases hSpawnOk : act.spawnedChildren.all (fun c => c.wakingScope == act.target) with
    | false => rw [hSpawnOk] at hWatch; contradiction
    | true =>
        rw [hSpawnOk] at hWatch
        simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hWatch
        rw [hTrig] at hWatch
        dsimp only at hWatch
        let wKey : ScopedWatchKey := { targetScope := act.target, wakingScope := wakeScope, eventId := evId }
        cases hContains : st.consumedWatchEvents.contains wKey with
        | true => rw [hContains] at hWatch; contradiction
        | false =>
            rw [hContains] at hWatch
            simp only [Bool.false_eq_true, ↓reduceIte] at hWatch
            cases hFindW : st.pendingWakeups.find? (fun w =>
                w.eventId == evId && w.wakingScope == wakeScope &&
                w.targetScope == act.target && w.budget == allocB && w.hopDepth == depth) with
            | none => rw [hFindW] at hWatch; contradiction
            | some w0 =>
                rw [hFindW] at hWatch
                dsimp only at hWatch
                cases hVal : validCascadeSplit st.edition.maxHopDepth
                    (.automatedReaction evId wakeScope allocB depth sessTaint) act.spawnedChildren with
                | false => rw [hVal] at hWatch; contradiction
                | true =>
                    rw [hVal] at hWatch
                    simp only [↓reduceIte] at hWatch
                    injection hWatch with hPair
                    injection hPair with hcEq hpEq
                    have hNotMem : wKey ∉ st.consumedWatchEvents := by
                      intro hIn
                      have : st.consumedWatchEvents.contains wKey = true := List.contains_iff_mem.mpr hIn
                      rw [this] at hContains; contradiction
                    have hw0Mem : w0 ∈ st.pendingWakeups := List.mem_of_find?_eq_some hFindW
                    have hw0Pred := List.find?_some hFindW
                    simp only [Bool.and_eq_true, beq_iff_eq] at hw0Pred
                    have hw0Ev : w0.eventId = evId := hw0Pred.1.1.1.1
                    have hw0Wake : w0.wakingScope = wakeScope := hw0Pred.1.1.1.2
                    have hw0Tgt : w0.targetScope = act.target := hw0Pred.1.1.2
                    have hw0Budg : w0.budget = allocB := hw0Pred.1.2
                    unfold validCascadeSplit at hVal
                    dsimp only at hVal
                    split at hVal; · contradiction
                    simp only [Bool.and_eq_true, decide_eq_true_eq] at hVal
                    have hAllocGe : allocB ≥ 1 := hVal.1.1
                    have hDepthLt : depth < st.edition.maxHopDepth := hVal.1.2
                    have hChildSum : sumChildBudgets act.spawnedChildren ≤ allocB - 1 := by
                      split at hVal
                      · have hEmpty : act.spawnedChildren = [] := List.isEmpty_iff.mp hVal.2
                        rw [hEmpty]; simp [sumChildBudgets]
                      · exact of_decide_eq_true hVal.2
                    have hRemBound := pendingBudgetSum_filter_remove_mem
                      (fun w => !(w.eventId == evId && w.wakingScope == wakeScope && w.targetScope == act.target))
                      (w := w0) (by simp [hw0Ev, hw0Wake, hw0Tgt]) hw0Mem
                    have hpSum : pendingBudgetSum p' + 1 ≤ pendingBudgetSum st.pendingWakeups := by
                      rw [← hpEq, pendingBudgetSum_append, pendingBudgetSum_map_children]
                      rw [hw0Budg] at hRemBound
                      omega
                    rw [← hcEq]
                    exact ⟨hNotMem, .head _, hAllocGe, hDepthLt, hpSum⟩

inductive AutomatedCascadeTrace {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP] :
    ClusterState V R BP → ClusterState V R BP → Nat → Prop where
  | done (st : ClusterState V R BP) : AutomatedCascadeTrace st st 0
  | takenReaction {s1 s2 s3 : ClusterState V R BP} {k : Nat}
      (ls ls' : LaneState V R BP) (act : ArrivedAct V R)
      (consumed' : List ScopedWatchKey) (pending' : List PendingWakeup)
      (evId : Nat) (wakeScope : ScopeAddr) (allocB depth : Nat) (sessTaint : List ScopeAddr)
      (ja : JudgedAct V R BP)
      (hFind : findLane s1.lanes ls.lane = some ls)
      (hTrig : act.trigger = .automatedReaction evId wakeScope allocB depth sessTaint)
      (hEval : evalGateAct s1 ls act = (ls', consumed', pending'))
      (hLine : ls'.judgedLine = ls.judgedLine ++ [ja])
      (hTaken : ja.verdict = .taken)
      (hS2 : s2 = { s1 with lanes := putLane s1.lanes ls', consumedWatchEvents := consumed', pendingWakeups := pending' })
      (hRest : AutomatedCascadeTrace s2 s3 k) :
      AutomatedCascadeTrace s1 s3 (k + 1)
  | refusedAttempt {s1 s2 s3 : ClusterState V R BP} {k : Nat}
      (ls ls' : LaneState V R BP) (act : ArrivedAct V R)
      (consumed' : List ScopedWatchKey) (pending' : List PendingWakeup)
      (ja : JudgedAct V R BP) (reason : RefuseReason)
      (hFind : findLane s1.lanes ls.lane = some ls)
      (hEval : evalGateAct s1 ls act = (ls', consumed', pending'))
      (hLine : ls'.judgedLine = ls.judgedLine ++ [ja])
      (hRef : ja.verdict = .refused reason)
      (hS2 : s2 = { s1 with lanes := putLane s1.lanes ls', consumedWatchEvents := consumed', pendingWakeups := pending' })
      (hRest : AutomatedCascadeTrace s2 s3 k) :
      AutomatedCascadeTrace s1 s3 k

theorem Safe_5b_CascadeTerminationBound {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    {s0 sFinal : ClusterState V R BP} {takenTurns : Nat}
    (hTrace : AutomatedCascadeTrace s0 sFinal takenTurns) :
    takenTurns + pendingBudgetSum sFinal.pendingWakeups ≤ pendingBudgetSum s0.pendingWakeups := by
  induction hTrace with
  | done st => simp
  | @takenReaction s1 s2 s3 k ls ls' act consumed' pending' evId wakeScope allocB depth sessTaint ja _ hTrig hEval hLine hTaken hS2 _ ih =>
      have hLineEval : (evalGateAct s1 ls act).1.judgedLine = ls.judgedLine ++ [ja] := by
        rw [hEval]; exact hLine
      have hDec := Safe_5b_ConservedCascadeStepDecreasesPotential s1 ls act evId wakeScope allocB depth sessTaint hTrig ja hLineEval hTaken
      rw [hEval] at hDec
      dsimp only at hDec
      subst hS2
      dsimp only at ih
      omega
  | @refusedAttempt s1 s2 s3 k ls ls' act consumed' pending' ja reason _ hEval hLine hRef hS2 _ ih =>
      have hLineEval : (evalGateAct s1 ls act).1.judgedLine = ls.judgedLine ++ [ja] := by
        rw [hEval]; exact hLine
      have hUnch := Safe_RefusedChangesNothing s1 ls act ja reason hLineEval hRef
      rw [hEval] at hUnch
      dsimp only at hUnch
      subst hS2
      dsimp only at ih
      rw [hUnch.2.2.2.2.2.2.2] at ih
      exact ih

theorem Pitfall_ZeroBudgetLeafFanOutBomb (M : Nat) (hPos : M ≥ 1) (scope : ScopeAddr) :
    let bombChildren := (List.range M).map (fun i =>
      { eventId := i + 1, wakingScope := scope, targetScope := scope, budget := 0 : ChildWakeup })
    sumChildBudgets bombChildren ≤ 1 - 1 ∧
    bombChildren.length = M ∧
    validCascadeSplit 8 (.automatedReaction 0 scope 1 0 []) bombChildren = false := by
  have hZeroSum : ∀ xs : List Nat,
      sumChildBudgets (xs.map (fun i => { eventId := i + 1, wakingScope := scope, targetScope := scope, budget := 0 })) = 0 := by
    intro xs
    unfold sumChildBudgets
    induction xs with
    | nil => rfl
    | cons x rest ih =>
        simp only [List.map, List.foldl, Nat.add_zero]
        exact ih
  refine ⟨by rw [hZeroSum]; omega, by simp, ?_⟩
  unfold validCascadeSplit
  cases hM : M with
  | zero => omega
  | succ m =>
      have hRangeNonEmpty : 0 ∈ List.range (m + 1) := List.mem_range.mpr (Nat.zero_lt_succ m)
      have hNotAll : ((List.range (m + 1)).map (fun i =>
          { eventId := i + 1, wakingScope := scope, targetScope := scope, budget := 0 : ChildWakeup })).all
          (fun c => decide (c.budget ≥ 1)) = false := by
        cases hB : ((List.range (m + 1)).map (fun i =>
            { eventId := i + 1, wakingScope := scope, targetScope := scope, budget := 0 : ChildWakeup })).all
            (fun c => decide (c.budget ≥ 1))
        · rfl
        · exfalso
          have hAll := List.all_eq_true.mp hB
          have hMem := List.mem_map_of_mem (f := fun i =>
            { eventId := i + 1, wakingScope := scope, targetScope := scope, budget := 0 : ChildWakeup }) hRangeNonEmpty
          have hGe := hAll _ hMem
          simp at hGe
      simp [hNotAll]

theorem Safe_5c_A7_HistoricalVerdictImmutability {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    {s1 s2 : ClusterState V R BP} (hStep : ClusterStep s1 s2)
    (lid : LaneId) (ls1 : LaneState V R BP) (hFind1 : findLane s1.lanes lid = some ls1) :
    ∃ ls2 : LaneState V R BP,
      findLane s2.lanes lid = some ls2 ∧
      ∃ suffix : List (JudgedAct V R BP), ls2.judgedLine = ls1.judgedLine ++ suffix := by
  cases hStep with
  | upgradeEdition _ =>
      exact ⟨ls1, hFind1, [], by simp⟩
  | replicateBasePoint _ _ _ =>
      exact ⟨ls1, hFind1, [], by simp⟩
  | processAct ls ls' act consumed' pending' hFindTarget hEval =>
      obtain ⟨hLaneEq, ja, hLineEq, _⟩ := evalGateAct_appends_one s1 ls act
      have hLs'Lane : ls'.lane = ls.lane := by
        have : (evalGateAct s1 ls act).1 = ls' := by rw [hEval]
        rw [← this, hLaneEq]
      by_cases hSame : lid = ls.lane
      · subst hSame
        rw [hFindTarget] at hFind1
        injection hFind1 with hLsEq
        subst hLsEq
        have hFindPut : findLane (putLane s1.lanes ls') ls.lane = some ls' := by
          simp [findLane, putLane, hLs'Lane]
        have hLs'Line : ls'.judgedLine = ls.judgedLine ++ [ja] := by
          have : (evalGateAct s1 ls act).1 = ls' := by rw [hEval]
          rw [← this, hLineEq]
        exact ⟨ls', hFindPut, [ja], hLs'Line⟩
      · have hFindOther : findLane (putLane s1.lanes ls') lid = some ls1 := by
          unfold findLane putLane
          simp only [List.find?]
          have hNeB : (ls'.lane == lid) = false := by
            rw [hLs'Lane]
            exact beq_false_of_ne (Ne.symm hSame)
          simp only [hNeB]
          rw [List.find?_filter]
          unfold findLane at hFind1
          have hPredEq :
              (fun a : LaneState V R BP => decide ((a.lane != ls'.lane) = true ∧ (a.lane == lid) = true)) =
              (fun l : LaneState V R BP => l.lane == lid) := by
            funext l
            by_cases hEqL : (l.lane == lid) = true
            · have hl : l.lane = lid := eq_of_beq hEqL
              have hNeL : (l.lane != ls'.lane) = true := by
                rw [hl, hLs'Lane]
                exact bne_iff_ne.mpr hSame
              simp [hEqL, hNeL]
            · have hEqLF : (l.lane == lid) = false := Bool.eq_false_iff.mpr hEqL
              simp [hEqLF]
          rw [hPredEq]
          exact hFind1
        exact ⟨ls1, hFindOther, [], by simp⟩

set_option maxHeartbeats 2400000 in
theorem Reach_5_CascadeBudgetAndEditionUpgradeTrace :
    ∃ s0 s5 : ClusterState (OpenVal StdRight) StdRight BasePoint,
      ClusterTrace s0 s5 ∧
      ∃ ls : LaneState (OpenVal StdRight) StdRight BasePoint,
        findLane s5.lanes sidLane = some ls ∧
        ls.judgedLine.map (fun ja => (ja.verdict, ja.ruleDigest)) =
          [ (.taken, 11),
            (.refused .cascadeBudgetViolated, 11),
            (.taken, 11),
            (.refused .duplicateOrInvalidWatchWakeup, 11),
            (.refused .budgetExceeded, 22) ] := by
  let sc : ScopeAddr := ⟨sidLane, .exportPart⟩
  let ed2 : EditionConfig (OpenVal StdRight) StdRight :=
    { permissiveEdition with ruleDigest := 22, maxStepFuel := 5 }
  let s0 := mkGenesisCluster [mkSingleOwnerLane sidLane sidPerson]
  let ops : List (ScriptOp (OpenVal StdRight) StdRight BasePoint) :=
    [ .act sidLane { actId := 1, caller := .signedByCoreKey sidPerson 1 true, actingLoanId := some 2,
                     target := sc, trigger := .humanManual 2,
                     spawnedChildren := [{ eventId := 9, wakingScope := sc, targetScope := sc, budget := 2 }],
                     payload := .writeFact "s" (some (.nat 1)) none },
      .act sidLane { actId := 2, caller := .signedByCoreKey sidPerson 1 true, actingLoanId := some 2,
                     target := sc, trigger := .automatedReaction 9 sc 2 0 [],
                     spawnedChildren := [{ eventId := 10, wakingScope := sc, targetScope := sc, budget := 2 }],
                     payload := .writeFact "s" (some (.nat 2)) none },
      .act sidLane { actId := 3, caller := .signedByCoreKey sidPerson 1 true, actingLoanId := some 2,
                     target := sc, trigger := .automatedReaction 9 sc 2 0 [],
                     spawnedChildren := [{ eventId := 10, wakingScope := sc, targetScope := sc, budget := 1 }],
                     payload := .writeFact "s" (some (.nat 3)) none },
      .act sidLane { actId := 4, caller := .signedByCoreKey sidPerson 1 true, actingLoanId := some 2,
                     target := sc, trigger := .automatedReaction 9 sc 2 0 [],
                     payload := .writeFact "s" (some (.nat 4)) none },
      .upgradeEd ed2,
      .act sidLane { actId := 5, caller := .signedByCoreKey sidPerson 1 true, actingLoanId := some 2,
                     target := sc, stepCost := 15,
                     payload := .writeFact "s" (some (.nat 5)) none } ]
  have hCheck :
      ((runScript s0 ops).bind (fun s => findLane s.lanes sidLane)).map
        (fun l => l.judgedLine.map (fun ja => (ja.verdict, ja.ruleDigest))) =
      some [(.taken, 11), (.refused .cascadeBudgetViolated, 11), (.taken, 11),
            (.refused .duplicateOrInvalidWatchWakeup, 11), (.refused .budgetExceeded, 22)] := rfl
  cases hRun : runScript s0 ops with
  | none => rw [hRun] at hCheck; contradiction
  | some s5 =>
      rw [hRun] at hCheck
      dsimp only [Option.bind] at hCheck
      cases hFind : findLane s5.lanes sidLane with
      | none => rw [hFind] at hCheck; contradiction
      | some ls =>
          rw [hFind] at hCheck
          simp only [Option.map, Option.some.injEq] at hCheck
          exact ⟨s0, s5, runScript_trace hRun, ls, hFind, hCheck⟩

/-! ============================================================================
    §2.2 #6 · No Silent Leak Through Views, Wakeup Reactions, or Verdicts
    ============================================================================ -/

theorem Safe_6_NoSilentWakeupOrValidatorLeakWithoutHumanRelease {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R)
    (hOrdinary : ∀ coS op, act.payload ≠ .govern coS op)
    (callerWho : Principal) (hCaller : verifyWireCaller act.caller = some callerWho)
    (ja : JudgedAct V R BP)
    (hLine : (evalGateAct st ls act).1.judgedLine = ls.judgedLine ++ [ja])
    (hTaken : ja.verdict = .taken) :
    let visFacts := validatorVisibleFacts st ls callerWho act
    let valOut := st.edition.hostileValidator ls.lane visFacts act
    let taints :=
      serverTrackedTaintScopes st.lanes st.pendingWakeups st.principalTaint
        act.caller act.target act.trigger act.readScopes valOut.requestedScopes
    (∀ s ∈ taints, s ≠ act.target →
      ∃ rel : ReleaseAuth,
        act.releaseAuth = some rel ∧
        validHumanReleaseFor st rel act.target = true ∧
        rel.releasedScopes.contains s = true) ∧
    (∀ s ∈ valOut.requestedScopes, principalCanSeeScope st.lanes callerWho s = false →
      ∃ rel : ReleaseAuth,
        act.releaseAuth = some rel ∧
        validHumanReleaseFor st rel act.target = true ∧
        rel.releasedScopes.contains s = true) := by
  rcases evalGateAct_dichotomy st ls act with ⟨r, hEq⟩ | ⟨cWho, c', p', ls', hEq, _, hCallEq, _, _, _, _, hBr⟩
  · rw [hEq] at hLine
    have hja := append_singleton_inj hLine
    subst hja; simp at hTaken
  · rw [hCaller] at hCallEq
    injection hCallEq with hWhoEq
    subst hWhoEq
    rcases hBr with ⟨coS, govOp, hPay, _⟩ | ⟨_, hOrd⟩
    · exact False.elim (hOrdinary coS govOp hPay)
    · have hp := evalOrdinaryBranch_ok_props st ls ls' callerWho act hOrd
      exact ⟨hp.2.2.2.2.2.2.1, hp.2.2.2.2.2.2.2.1⟩

/-- **`Safe_6b_HostileValidatorPhysicallySandboxedToAuthorizedSlice`** (`RT-3A` Regression Guard):
    Because `evalOrdinaryBranch` physically filters `ls.facts` via `validatorVisibleFacts`
    BEFORE invoking `st.edition.hostileValidator`, even a lying hostile validator that returns
    `requestedScopes := []` receives **ZERO** facts from any sibling part `p ≠ act.target.part`
    (or from `act.target.part` itself when `callerWho` is a blind writer!) unless covered by a
    valid human `ReleaseAuth` (`releaseCoversScope = true`), making its `ValidatorOutcome`
    completely invariant to unauthorized secret facts! -/
theorem Safe_6b_HostileValidatorPhysicallySandboxedToAuthorizedSlice {V R BP : Type}
    [RightLattice R]
    (st : ClusterState V R BP) (ls : LaneState V R BP)
    (callerWho : Principal) (act : ArrivedAct V R)
    (secretCell : FactCell V)
    (hUnauth :
      (if ({ lane := ls.lane, part := secretCell.part } : ScopeAddr) == act.target then
        laneLoansCanSeePart ls.loans callerWho act.target.part ||
        releaseCoversScope st act.releaseAuth act.target act.target
       else
        releaseCoversScope st act.releaseAuth act.target { lane := ls.lane, part := secretCell.part }) = false) :
    validatorVisibleFacts st { ls with facts := secretCell :: ls.facts } callerWho act =
    validatorVisibleFacts st ls callerWho act ∧
    st.edition.hostileValidator ls.lane
      (validatorVisibleFacts st { ls with facts := secretCell :: ls.facts } callerWho act) act =
    st.edition.hostileValidator ls.lane
      (validatorVisibleFacts st ls callerWho act) act := by
  have hFilt :
      validatorVisibleFacts st { ls with facts := secretCell :: ls.facts } callerWho act =
      validatorVisibleFacts st ls callerWho act := by
    unfold validatorVisibleFacts
    dsimp only [List.filter]
    rw [hUnauth]
  exact ⟨hFilt, congrArg (fun fs => st.edition.hostileValidator ls.lane fs act) hFilt⟩

set_option maxHeartbeats 1600000 in
theorem Reach_6_TaintAndHumanReleaseTrace :
    ∃ s0 s3 : ClusterState (OpenVal StdRight) StdRight BasePoint,
      ClusterTrace s0 s3 ∧
      ∃ ls : LaneState (OpenVal StdRight) StdRight BasePoint,
        findLane s3.lanes ashaLane = some ls ∧
        ls.judgedLine.map (·.verdict) =
          [ .taken, .refused .unreleasedTaintOrViewLeak, .taken ] := by
  let privSc : ScopeAddr := ⟨ashaLane, .privatePart⟩
  let expSc : ScopeAddr := ⟨ashaLane, .exportPart⟩
  let ls0 : LaneState (OpenVal StdRight) StdRight BasePoint :=
    { (mkSingleOwnerLane ashaLane ashaPerson) with
      loans :=
        { id := 3, holder := bioAgent, part := .exportPart,
          right := StdRight.seeWrite, parent := some 2, active := true } ::
        (mkSingleOwnerLane ashaLane ashaPerson).loans }
  let s0 := mkGenesisCluster [ls0]
  let rel : ReleaseAuth :=
    { humanName := "asha", authorizerLoanLines := [(privSc, 1)],
      keyId := 2, sigValid := true, releasedScopes := [privSc], forTarget := expSc }
  let ops : List (ScriptOp (OpenVal StdRight) StdRight BasePoint) :=
    [ .act ashaLane { actId := 1, caller := .signedByCoreKey ashaPerson 2 true, actingLoanId := some 1,
                      target := privSc, trigger := .humanManual 2,
                      spawnedChildren := [{ eventId := 5, wakingScope := privSc, targetScope := expSc, budget := 2 }],
                      payload := .writeFact "s" (some (.str "sec")) none },
      .act ashaLane { actId := 2, caller := .signedByCoreKey bioAgent 6 true, actingLoanId := some 3,
                      target := expSc, trigger := .automatedReaction 5 privSc 2 0 [],
                      releaseAuth := none, payload := .writeFact "m" (some (.str "bad")) none },
      .act ashaLane { actId := 3, caller := .signedByCoreKey bioAgent 6 true, actingLoanId := some 3,
                      target := expSc, trigger := .automatedReaction 5 privSc 2 0 [],
                      releaseAuth := some rel, payload := .writeFact "m" (some (.str "ok")) none } ]
  have hCheck :
      ((runScript s0 ops).bind (fun s => findLane s.lanes ashaLane)).map
        (fun l => l.judgedLine.map (·.verdict)) =
      some [.taken, .refused .unreleasedTaintOrViewLeak, .taken] := rfl
  cases hRun : runScript s0 ops with
  | none => rw [hRun] at hCheck; contradiction
  | some s3 =>
      rw [hRun] at hCheck
      dsimp only [Option.bind] at hCheck
      cases hFind : findLane s3.lanes ashaLane with
      | none => rw [hFind] at hCheck; contradiction
      | some ls =>
          rw [hFind] at hCheck
          simp only [Option.map, Option.some.injEq] at hCheck
          exact ⟨s0, s3, runScript_trace hRun, ls, hFind, hCheck⟩

/-! ============================================================================
    Hard Case 1 & Call 6a · Per-Person Key Erasure in Untrimmed Lines
    ============================================================================ -/

inductive ErasureScheme where
  | perPersonExternalKey : ErasureScheme
  | clusterWideSingleKey : ErasureScheme
  | unanchoredExternalTable : ErasureScheme
  deriving DecidableEq, Repr

structure UntrimmedEmailRecord where
  ownerPerson : String
  ciphertextOrRef : Nat
  witnessCommitment : Option Nat
  deriving DecidableEq, Repr

def KeyVault := String → Option Nat

def canRecoverEmail (scheme : ErasureScheme) (vault : KeyVault)
    (extTable : Nat → Option String) (rec : UntrimmedEmailRecord) : Bool :=
  match scheme with
  | .perPersonExternalKey => (vault rec.ownerPerson).isSome
  | .clusterWideSingleKey => (vault "CLUSTER").isSome
  | .unanchoredExternalTable => (extTable rec.ciphertextOrRef).isSome

def erasureAction (scheme : ErasureScheme) (targetPerson : String)
    (vault : KeyVault) (extTable : Nat → Option String) (targetRef : Nat) :
    KeyVault × (Nat → Option String) :=
  match scheme with
  | .perPersonExternalKey =>
      ((fun p => if p == targetPerson then none else vault p), extTable)
  | .clusterWideSingleKey =>
      ((fun _ => none), extTable)
  | .unanchoredExternalTable =>
      (vault, fun r => if r == targetRef then none else extTable r)

theorem Call6a_PerPersonKeyErasureComparison :
    let initVault : KeyVault := fun _ => some 999
    let initExt : Nat → Option String := fun _ => some "user@example.com"
    let ashaRecP : UntrimmedEmailRecord := { ownerPerson := "asha", ciphertextOrRef := 1, witnessCommitment := some 777 }
    let benRecP  : UntrimmedEmailRecord := { ownerPerson := "ben",  ciphertextOrRef := 2, witnessCommitment := some 888 }
    let ashaRecU : UntrimmedEmailRecord := { ownerPerson := "asha", ciphertextOrRef := 1, witnessCommitment := none }
    let (v1, t1) := erasureAction .perPersonExternalKey "asha" initVault initExt 1
    let (v2, t2) := erasureAction .clusterWideSingleKey "asha" initVault initExt 1
    (canRecoverEmail .perPersonExternalKey v1 t1 ashaRecP = false) ∧
    (canRecoverEmail .perPersonExternalKey v1 t1 benRecP = true) ∧
    (ashaRecP.witnessCommitment.isSome = true) ∧
    (canRecoverEmail .clusterWideSingleKey v2 t2 benRecP = false) ∧
    (ashaRecU.witnessCommitment.isSome = false) := by
  decide

end WaistOvernight.Safety
