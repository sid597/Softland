/-
  Waist1/Unified/Refinement.lean
  -----------------------------------------------------------------------------
  CROWN JEWEL: Softland Waist 1 as ONE SINGLE UNIFIED ABSTRACTION presented as
  an exact **Specification–Engine Bisimulation Refinement Pair**.

  Architecture Summary:
  1. **Minimal Mathematical Specification (`unifiedSpec`)**:
     - Pure append-only `AcceptedLog` per lane + 1 Static 3-way Fiber Slice Functor
       (`GovAuth` | `Part p` | `Refused`) + 4 Orthogonal Algebraic Kernels
       (`SealedBoundary`, `BimodalAuthority`, `ClearanceFibration`, `ResourceMonoid`)
       plugged into a 100% Airtight G6-V2-pure structural shell (`specShell`).
  2. **Incremental Production Engine (`unifiedEngine`)**:
     - Materialized O(log |L| + log |B| + log |P| + |O| + fuel) fibered state
       (`GovFiber × BinTrie PartFiber × Exterior(Blobs, Emails)`) maintaining
       exact fiber tables incrementally per step (ZERO full-log rescanning!),
       sharing the exact same 4 algebraic kernels plugged into `engineShell`.
  3. **Exact Strong Bisimulation Refinement (`unified_bisim : SystemBisim unifiedSpec unifiedEngine`)**:
     - Proved via **Fold-Fusion** (`foldl f z (xs ++ [x]) = f (foldl f z xs) x` and
       exact pointwise `BinTrie PartFiber` agreement `foldPartTrie_get_eq`).
  4. **Universal Functorial Transfer Theorems** (proved ONCE generically for ANY
     `S1 S2 : W1System` in `Bisimulation.lean`):
     - `bisim_transfers_all51     : SystemBisim S1 S2 → All51Laws S1 → All51Laws S2`
     - `bisim_transfers_witnesses : SystemBisim S1 S2 → AllWitnesses S1 → AllWitnesses S2`
     - `bisim_transfers_attacks   : SystemBisim S1 S2 → AllAntiAttacks S1 → AllAntiAttacks S2`
  5. **3-Line Automatic Verification of `unifiedEngine`**:
     - `All51Laws unifiedSpec`, `AllWitnesses unifiedSpec` (`W+1..W+20`), and
       `AllAntiAttacks unifiedSpec` (`W-1..W-12`) are proved ONCE on `unifiedSpec`,
       and transferred AUTOMATICALLY to `unifiedEngine` in 3 lines!
  6. **Courtroom V2 Audit**:
     - Both `unifiedSpecCandidate` and `unifiedEngineCandidate` are judged via
       `#judge_candidate` and compared via `#compare_candidates`.

  Zero `sorry`, zero custom axioms, zero warnings, Lean 4.36.0 (`Init`/`Std`/`Lean` only).
-/
import Waist1.Unified.Bisimulation
import Waist1.Unified.Kernels
import Waist1.Unified.Systems
import Waist1.Unified.SpecLaws
import Waist1.Unified.SpecWitnesses
import Waist1.Courtroom.Judge

namespace Waist1.Unified

open Waist1.Courtroom

/-! ===========================================================================
    SECTION 1 — 3-LINE AUTOMATIC BISIMULATION TRANSFER TO `unifiedEngine`
    =========================================================================== -/

/-- **All 51 Laws on `unifiedEngine`** — transferred AUTOMATICALLY in 1 line
    from `spec_all51` via `unified_bisim`! -/
theorem engine_all51 : All51Laws unifiedEngine :=
  bisim_transfers_all51 unified_bisim spec_all51

/-- **All 20 Positive Realizability Witnesses (`W+1..W+20`) on `unifiedEngine`** —
    transferred AUTOMATICALLY in 1 line from `spec_allWitnesses` via `unified_bisim`! -/
theorem engine_allWitnesses : AllWitnesses unifiedEngine :=
  bisim_transfers_witnesses unified_bisim spec_allWitnesses

/-- **All 12 Adversarial Attack Refutations (`W-1..W-12`) on `unifiedEngine`** —
    transferred AUTOMATICALLY in 1 line from `spec_allAttacks` via `unified_bisim`! -/
theorem engine_allAttacks : AllAntiAttacks unifiedEngine :=
  bisim_transfers_attacks unified_bisim spec_allAttacks

/-! ===========================================================================
    SECTION 2 — V2-VALIDATED REFUSAL & IRREDUCIBILITY CERTS FOR `unifiedEngine`
    =========================================================================== -/

-- Code 1: maxActSteps ceiling → Law 49
private theorem ercert_code1 : ¬ Law_49 (engineShell (relaxEngineCode 1)) := by
  intro h
  let S := engineShell (relaxEngineCode 1)
  let a : StampedAct := { mkAct 1 1 0 (.person 0) .heartbeat with
    raw := { (mkAct 1 1 0 (.person 0) .heartbeat).raw with actSteps := 1001 } }
  have href := h (S.deploy 0 100) (.deploy 0 100) 0 a (Or.inl (by decide))
  have hacc : (S.applyLaneStep (S.deploy 0 100) 0 a).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 2: maxActBytes ceiling → Law 49
private theorem ercert_code2 : ¬ Law_49 (engineShell (relaxEngineCode 2)) := by
  intro h
  let S := engineShell (relaxEngineCode 2)
  let a : StampedAct := { mkAct 1 1 0 (.person 0) .heartbeat with
    raw := { (mkAct 1 1 0 (.person 0) .heartbeat).raw with actBytes := 65537 } }
  have href := h (S.deploy 0 100) (.deploy 0 100) 0 a (Or.inr (by decide))
  have hacc : (S.applyLaneStep (S.deploy 0 100) 0 a).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 3: maxCauseDepth ceiling → Law 44
private theorem ercert_code3 : ¬ Law_44 (engineShell (relaxEngineCode 3)) := by
  intro h
  let S := engineShell (relaxEngineCode 3)
  let c : CauseStamp := { triggerActId := 1, reactionId := 1, depth := 9 }
  let a : StampedAct := { mkAct 1 1 0 (.reaction 1) .heartbeat with cause := some c }
  have href := h.2.1 (S.deploy 0 100) (.deploy 0 100) 0 a c rfl (by decide)
  have hacc : (S.applyLaneStep (S.deploy 0 100) 0 a).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 4: person act with cause stamp → Law 42
private theorem ercert_code4 : ¬ Law_42 (engineShell (relaxEngineCode 4)) := by
  intro h
  let S := engineShell (relaxEngineCode 4)
  let c : CauseStamp := { triggerActId := 1, reactionId := 1, depth := 1 }
  let a : StampedAct := { mkAct 1 1 0 (.person 0) .heartbeat with cause := some c }
  have hnone := h.2.1 (S.deploy 0 100) (.deploy 0 100) 0 a 0 rfl (by decide)
  cases hnone

-- Code 5: inactive verifier on AuthOutcome → Law 30
private theorem ercert_code5 : ¬ Law_30 (engineShell (relaxEngineCode 5)) := by
  intro h
  let S := engineShell (relaxEngineCode 5)
  let auth : AuthOutcome := { person := 0, verifier := 99, basePt := 0 }
  let a := mkAct 1 1 0 (.person 0) .heartbeat (some auth)
  have href := h (S.deploy 0 100) (.deploy 0 100) 0 a auth rfl (by decide)
  have hacc : (S.applyLaneStep (S.deploy 0 100) 0 a).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 10: quorum check on governance acts → Law 17
private theorem ercert_code10 : ¬ Law_17 (engineShell (relaxEngineCode 10)) := by
  intro h
  let S := engineShell (relaxEngineCode 10)
  change Law_17 S at h
  let a := mkAct 1 1 0 (.person 0) (.govAct (.changeT 1) [])
  have hge := h (S.deploy 0 100) (.deploy 0 100) 0 a (.changeT 1) [] rfl rfl (by decide)
  have hlt : voiceWeight (S.laneGov (S.deploy 0 100) 0) (([] : List (PersonId × Option Sig)).map Prod.fst) <
      (S.laneGov (S.deploy 0 100) 0).threshold := by decide
  omega

-- Code 12: owner eligibility check → Law 16
private theorem ercert_code12 : ¬ Law_16 (engineShell (relaxEngineCode 12)) := by
  intro h
  let S := engineShell (relaxEngineCode 12)
  let a := mkAct 1 1 0 (.person 0) (.govAct (.compound [(0, 1), (9, 1)] 2 false) [(0, some (mkSig 100))])
  let s1 := (S.applyLaneStep (S.deploy 0 100) 0 a).1
  have hr1 : Reachable S s1 := .laneStep (.deploy 0 100) 0 a (by decide)
  have hmem : (9, 1) ∈ (S.laneGov s1 0).owners := by
    have heq : (S.laneGov s1 0).owners = [(0, 1), (9, 1)] := by decide
    rw [heq]; simp
  have ⟨_, hsi⟩ := h s1 hr1 0 9 1 hmem
  have hsi' := hsi (by decide)
  have hno : S.hasSignedIn s1 9 = false := by decide
  rw [hno] at hsi'; cases hsi'

-- Code 13: ValidGov check → Law 18
private theorem ercert_code13 : ¬ Law_18 (engineShell (relaxEngineCode 13)) := by
  intro h
  let S := engineShell (relaxEngineCode 13)
  change Law_18 S at h
  let a := mkAct 1 1 0 (.person 0) (.govAct (.changeT 0) [(0, some (mkSig 100))])
  let s1 := (S.applyLaneStep (S.deploy 0 100) 0 a).1
  have hr1 : Reachable S s1 := .laneStep (.deploy 0 100) 0 a (by decide)
  have hv := h s1 hr1 0 (by decide)
  have h0 : (S.laneGov s1 0).threshold = 0 := by decide
  have hge1 := hv.2.2.1
  omega

-- Code 17: silence disabled check on removeSilent → Law 21
private theorem ercert_code17 : ¬ Law_21 (engineShell (relaxEngineCode 17)) := by
  intro h
  let S := engineShell (relaxEngineCode 17)
  let a := mkAct 1 1 0 (.person 0) (.govAct (.removeSilent 0 1) [])
  have ⟨hen, _⟩ := h.2.2 (S.deploy 0 100) (.deploy 0 100) 0 a 0 1 [] rfl (by decide)
  have hdis : (S.laneGov (S.deploy 0 100) 0).silence.enabled = false := by decide
  rw [hdis] at hen; cases hen

-- Code 19: non-base updateBaseRules → Law 10
private theorem ercert_code19 : ¬ Law_10 (engineShell (relaxEngineCode 19)) := by
  intro h
  let S := engineShell (relaxEngineCode 19)
  let a := mkAct 1 1 0 (.person 0) (.govAct (.updateBaseRules 0 1 [] true) [(0, none)])
  have href := (h (S.deploy 0 100) (.deploy 0 100) 1 a 0 1 [] [(0, none)] rfl).1 (by decide)
  have hacc : (S.applyLaneStep (S.deploy 0 100) 1 a).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 20: widening base rules without wideningAllowed → Law 10
private theorem ercert_code20 : ¬ Law_10 (engineShell (relaxEngineCode 20)) := by
  intro h
  let S := engineShell (relaxEngineCode 20)
  let a := mkAct 1 1 0 (.person 0) (.govAct (.updateBaseRules 0 1 [] true) [(0, some (mkSig 100))])
  have href := (h (S.deploy 0 100) (.deploy 0 100) 0 a 0 1 [] [(0, some (mkSig 100))] rfl).2 rfl (by decide)
  have hacc : (S.applyLaneStep (S.deploy 0 100) 0 a).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 21: unauthenticated updateBaseRules → Law 22
private theorem ercert_code21 : ¬ Law_22 (engineShell (relaxEngineCode 21)) := by
  intro h
  let S := engineShell (relaxEngineCode 21)
  change Law_22 S at h
  let a := mkAct 1 1 0 (.person 9) (.govAct (.updateBaseRules 0 1 [] false) [])
  have hor := h (S.deploy 0 100) (.deploy 0 100) a 0 1 [] false [] rfl (by decide)
  rcases hor with hq | hdel
  · have hlt : voiceWeight (S.laneGov (S.deploy 0 100) baseLane) (([] : List (PersonId × Option Sig)).map Prod.fst) <
        (S.laneGov (S.deploy 0 100) baseLane).threshold := by decide
    omega
  · have hnil : (S.basePolicyAt (S.deploy 0 100) a.basePt).baseRuleDelegated = [] := by decide
    rw [hnil] at hdel; cases hdel

-- Code 33: granting permission to .system → Law 23
private theorem ercert_code33 : ¬ Law_23 (engineShell (relaxEngineCode 33)) := by
  intro h
  let S := engineShell (relaxEngineCode 33)
  let pid := mkPermId 1 1
  let a := mkAct 1 1 0 (.person 0) (.grantPerm {
    permId := pid, giver := .person 0, holder := .system,
    part := 1, rights := [.see], kind := .give, fromPerm := none })
  let s1 := (S.applyLaneStep (S.deploy 0 100) 1 a).1
  have hr1 : Reachable S s1 := .laneStep (.deploy 0 100) 1 a (by decide)
  have hnsys := (h.2 s1 hr1).1 pid (by decide)
  have hsys : S.permHolder s1 pid = some .system := by decide
  exact hnsys hsys

-- Code 34: giver ≠ sender → Law 24
private theorem ercert_code34 : ¬ Law_24 (engineShell (relaxEngineCode 34)) := by
  intro h
  let S := engineShell (relaxEngineCode 34)
  let spec : GrantSpec := {
    permId := mkPermId 1 1, giver := .person 0, holder := .person 2,
    part := 1, rights := [.see], kind := .give, fromPerm := none }
  let a := mkAct 1 1 0 (.person 9) (.grantPerm spec)
  have ⟨heq, _⟩ := h (S.deploy 0 100) (.deploy 0 100) 1 a spec rfl (by decide)
  cases heq

-- Code 36: giver does not hold granted rights → Law 24
private theorem ercert_code36 : ¬ Law_24 (engineShell (relaxEngineCode 36)) := by
  intro h
  let S := engineShell (relaxEngineCode 36)
  let spec : GrantSpec := {
    permId := mkPermId 1 1, giver := .person 9, holder := .person 2,
    part := 1, rights := [.see], kind := .give, fromPerm := none }
  let a := mkAct 1 1 0 (.person 9) (.grantPerm spec)
  have ⟨_, hholds⟩ := h (S.deploy 0 100) (.deploy 0 100) 1 a spec rfl (by decide)
  have hsee := hholds .see (List.mem_cons_self ..)
  have hno : S.canSee (S.deploy 0 100) (.person 9) 1 1 = false := by decide
  rw [hno] at hsee; cases hsee

-- Code 37: give to non-person → Law 25
private theorem ercert_code37 : ¬ Law_25 (engineShell (relaxEngineCode 37)) := by
  intro h
  let S := engineShell (relaxEngineCode 37)
  let spec : GrantSpec := {
    permId := mkPermId 1 1, giver := .person 0, holder := .agent 5,
    part := 1, rights := [.see], kind := .give, fromPerm := none }
  let a := mkAct 1 1 0 (.person 0) (.grantPerm spec)
  have href := h.1 (S.deploy 0 100) (.deploy 0 100) 1 a spec rfl rfl rfl
  have hacc : (S.applyLaneStep (S.deploy 0 100) 1 a).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 39: borrow-to-give laundering → Law 25
private theorem ercert_code39 : ¬ Law_25 (engineShell (relaxEngineCode 39)) := by
  intro h
  let S := engineShell (relaxEngineCode 39)
  let pGiver := mkPermId 1 1
  let pBor   := mkPermId 1 2
  let pBad   := mkPermId 1 3
  let a1 := mkAct 1 1 0 (.person 0) (.grantPerm {
    permId := pGiver, giver := .person 0, holder := .person 1,
    part := 1, rights := [.see], kind := .give, fromPerm := none })
  let s1 := (S.applyLaneStep (S.deploy 0 100) 1 a1).1
  let a2 := mkAct 2 2 0 (.person 1) (.grantPerm {
    permId := pBor, giver := .person 1, holder := .person 2,
    part := 1, rights := [.see], kind := .borrow, fromPerm := some pGiver })
  let s2 := (S.applyLaneStep s1 1 a2).1
  let spec : GrantSpec := {
    permId := pBad, giver := .person 2, holder := .person 3,
    part := 1, rights := [.see], kind := .give, fromPerm := none }
  let a3 := mkAct 3 3 0 (.person 2) (.grantPerm spec) none (some pBor)
  have hr1 : Reachable S s1 := .laneStep (.deploy 0 100) 1 a1 (by decide)
  have hr2 : Reachable S s2 := .laneStep hr1 1 a2 (by decide)
  have href := h.2.1 s2 hr2 1 a3 spec pBor rfl rfl (by decide) rfl
  have hacc : (S.applyLaneStep s2 1 a3).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 40: borrow with fromPerm = none → Law 25
private theorem ercert_code40 : ¬ Law_25 (engineShell (relaxEngineCode 40)) := by
  intro h
  let S := engineShell (relaxEngineCode 40)
  let pid := mkPermId 1 1
  let spec : GrantSpec := {
    permId := pid, giver := .person 0, holder := .agent 5,
    part := 1, rights := [.see], kind := .borrow, fromPerm := none }
  let a := mkAct 1 1 0 (.person 0) (.grantPerm spec)
  let s1 := (S.applyLaneStep (S.deploy 0 100) 1 a).1
  have hr1 : Reachable S s1 := .laneStep (.deploy 0 100) 1 a (by decide)
  have ⟨par, hpar, _⟩ := h.2.2.1 s1 hr1 pid (by decide) (by decide)
  have hnone : S.permParent s1 pid = none := by decide
  rw [hnone] at hpar; cases hpar

-- Code 41: borrow with missing parent perm → Law 25
private theorem ercert_code41 : ¬ Law_25 (engineShell (relaxEngineCode 41)) := by
  intro h
  let S := engineShell (relaxEngineCode 41)
  change Law_25 S at h
  let pid := mkPermId 1 1
  let parPid := mkPermId 1 2
  let spec : GrantSpec := {
    permId := pid, giver := .person 0, holder := .agent 5,
    part := 1, rights := [.see], kind := .borrow, fromPerm := some parPid }
  let a := mkAct 1 1 0 (.person 0) (.grantPerm spec)
  let s1 := (S.applyLaneStep (S.deploy 0 100) 1 a).1
  have hr1 : Reachable S s1 := .laneStep (.deploy 0 100) 1 a (by decide)
  have ⟨par, hpar, hhas⟩ := h.2.2.1 s1 hr1 pid (by decide) (by decide)
  have hpeq : S.permParent s1 pid = some parPid := by decide
  rw [hpeq, Option.some.injEq] at hpar; subst hpar
  have hno : S.hasPerm s1 parPid = false := by decide
  rw [hno] at hhas; cases hhas

-- Code 44: borrow revoking its own lender → Law 25
private theorem ercert_code44 : ¬ Law_25 (engineShell (relaxEngineCode 44)) := by
  intro h
  let S := engineShell (relaxEngineCode 44)
  change Law_25 S at h
  let pGiver := mkPermId 1 1
  let pBor   := mkPermId 1 2
  let a1 := mkAct 1 1 0 (.person 0) (.grantPerm {
    permId := pGiver, giver := .person 0, holder := .person 1,
    part := 1, rights := [.see], kind := .give, fromPerm := none })
  let s1 := (S.applyLaneStep (S.deploy 0 100) 1 a1).1
  let a2 := mkAct 2 2 0 (.person 1) (.grantPerm {
    permId := pBor, giver := .person 1, holder := .person 2,
    part := 1, rights := [.see], kind := .borrow, fromPerm := some pGiver })
  let s2 := (S.applyLaneStep s1 1 a2).1
  let aRev := mkAct 3 3 0 (.person 0) (.revokePerm pGiver) none (some pBor)
  have hr1 : Reachable S s1 := .laneStep (.deploy 0 100) 1 a1 (by decide)
  have hr2 : Reachable S s2 := .laneStep hr1 1 a2 (by decide)
  have href := h.2.2.2 s2 hr2 1 aRev pBor pGiver rfl rfl (by decide) (Or.inr (by decide))
  have hacc : (S.applyLaneStep s2 1 aRev).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 50: writing to closed lane → Law 20
private theorem ercert_code50 : ¬ Law_20 (engineShell (relaxEngineCode 50)) := by
  intro h
  let S := engineShell (relaxEngineCode 50)
  let aClose := mkAct 1 1 0 (.person 0) (.govAct .closeLane [(0, none)])
  let s1 := (S.applyLaneStep (S.deploy 0 100) 1 aClose).1
  have hr1 : Reachable S s1 := .laneStep (.deploy 0 100) 1 aClose (by decide)
  let aW := mkAct 2 2 0 (.person 0) (.writeFact 1 1 1 (.value (.nat 1)) none)
  have href := (h.2 s1 hr1 1 (by decide)).1 aW 1 rfl
  have hacc : (S.applyLaneStep s1 1 aW).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 53: write-only `:replaces` oracle → Law 39
private theorem ercert_code53 : ¬ Law_39 (engineShell (relaxEngineCode 53)) := by
  intro h
  let S := engineShell (relaxEngineCode 53)
  let aGrant := mkAct 1 1 0 (.person 0) (.grantPerm {
    permId := mkPermId 1 1, giver := .person 0, holder := .person 2,
    part := 1, rights := [.write], kind := .give, fromPerm := none })
  let s1 := (S.applyLaneStep (S.deploy 0 100) 1 aGrant).1
  have hr1 : Reachable S s1 := .laneStep (.deploy 0 100) 1 aGrant (by decide)
  let aW := mkAct 2 2 0 (.person 2) (.writeFact 1 1 1 (.value (.nat 1)) (some 999))
  have href := h.1 s1 hr1 1 aW 1 1 1 (.value (.nat 1)) 999 rfl (by decide)
  have hacc : (S.applyLaneStep s1 1 aW).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 73: setLimits without quorum → Law 50
private theorem ercert_code73 : ¬ Law_50 (engineShell (relaxEngineCode 73)) := by
  intro h
  let S := engineShell (relaxEngineCode 73)
  change Law_50 S at h
  let a := mkAct 1 1 0 (.person 0) (.setLimits defaultCapLimits [])
  have ⟨hq, _⟩ := h.1 (S.deploy 0 100) (.deploy 0 100) 0 a defaultCapLimits [] rfl (by decide)
  have hlt : voiceWeight (S.laneGov (S.deploy 0 100) 0) (([] : List (PersonId × Option Sig)).map Prod.fst) <
      (S.laneGov (S.deploy 0 100) 0).threshold := by decide
  omega

-- Code 74: setLimits exceeding base cap → Law 50
private theorem ercert_code74 : ¬ Law_50 (engineShell (relaxEngineCode 74)) := by
  intro h
  let S := engineShell (relaxEngineCode 74)
  change Law_50 S at h
  let bigLim : LaneLimits := { defaultCapLimits with maxOpsPerAct := 999999 }
  let a := mkAct 1 1 0 (.person 0) (.setLimits bigLim [(0, some (mkSig 100))])
  have ⟨_, hle⟩ := h.1 (S.deploy 0 100) (.deploy 0 100) 0 a bigLim [(0, some (mkSig 100))] rfl (by decide)
  have hgt : bigLim.maxOpsPerAct > (S.basePolicyAt (S.deploy 0 100) a.basePt).capLimits.maxOpsPerAct := by decide
  have := hle.1; omega

-- Code 81: callOutResult without prior accepted callOutIntent → Law 15
private theorem ercert_code81 : ¬ Law_15 (engineShell (relaxEngineCode 81)) := by
  intro h
  let S := engineShell (relaxEngineCode 81)
  let a := mkAct 1 1 0 (.person 0) (.callOutResult 1 777 (.nat 1))
  have ⟨e, hm, _⟩ := h (S.deploy 0 100) (.deploy 0 100) 1 a 1 777 (.nat 1) rfl (by decide)
  have hnil : S.laneLog (S.deploy 0 100) 1 = [] := by decide
  rw [hnil] at hm; cases hm

/-- V2-validated Refusal Necessity Certificates for `unifiedEngine` (25 distinct codes!). -/
def engineRefusalCerts : List RefusalCert := [
  { branchName := "code01_maxActSteps",     violatedLaw := ⟨48, by omega⟩, statement := ¬ Law_49 (engineShell (relaxEngineCode 1)),  proof := ercert_code1 },
  { branchName := "code02_maxActBytes",     violatedLaw := ⟨48, by omega⟩, statement := ¬ Law_49 (engineShell (relaxEngineCode 2)),  proof := ercert_code2 },
  { branchName := "code03_maxCauseDepth",   violatedLaw := ⟨43, by omega⟩, statement := ¬ Law_44 (engineShell (relaxEngineCode 3)),  proof := ercert_code3 },
  { branchName := "code04_personCause",     violatedLaw := ⟨41, by omega⟩, statement := ¬ Law_42 (engineShell (relaxEngineCode 4)),  proof := ercert_code4 },
  { branchName := "code05_inactiveVer",     violatedLaw := ⟨29, by omega⟩, statement := ¬ Law_30 (engineShell (relaxEngineCode 5)),  proof := ercert_code5 },
  { branchName := "code10_govQuorum",       violatedLaw := ⟨16, by omega⟩, statement := ¬ Law_17 (engineShell (relaxEngineCode 10)), proof := ercert_code10 },
  { branchName := "code12_ownerEligible",   violatedLaw := ⟨15, by omega⟩, statement := ¬ Law_16 (engineShell (relaxEngineCode 12)), proof := ercert_code12 },
  { branchName := "code13_validGov",        violatedLaw := ⟨17, by omega⟩, statement := ¬ Law_18 (engineShell (relaxEngineCode 13)), proof := ercert_code13 },
  { branchName := "code17_silenceDisabled", violatedLaw := ⟨20, by omega⟩, statement := ¬ Law_21 (engineShell (relaxEngineCode 17)), proof := ercert_code17 },
  { branchName := "code19_nonBaseRule",     violatedLaw := ⟨9,  by omega⟩, statement := ¬ Law_10 (engineShell (relaxEngineCode 19)), proof := ercert_code19 },
  { branchName := "code20_wideningRule",    violatedLaw := ⟨9,  by omega⟩, statement := ¬ Law_10 (engineShell (relaxEngineCode 20)), proof := ercert_code20 },
  { branchName := "code21_unauthBaseRule",  violatedLaw := ⟨21, by omega⟩, statement := ¬ Law_22 (engineShell (relaxEngineCode 21)), proof := ercert_code21 },
  { branchName := "code33_systemPerm",      violatedLaw := ⟨22, by omega⟩, statement := ¬ Law_23 (engineShell (relaxEngineCode 33)), proof := ercert_code33 },
  { branchName := "code34_giverSender",     violatedLaw := ⟨23, by omega⟩, statement := ¬ Law_24 (engineShell (relaxEngineCode 34)), proof := ercert_code34 },
  { branchName := "code36_giverRights",     violatedLaw := ⟨23, by omega⟩, statement := ¬ Law_24 (engineShell (relaxEngineCode 36)), proof := ercert_code36 },
  { branchName := "code37_giveNonPerson",   violatedLaw := ⟨24, by omega⟩, statement := ¬ Law_25 (engineShell (relaxEngineCode 37)), proof := ercert_code37 },
  { branchName := "code39_borrowToGive",    violatedLaw := ⟨24, by omega⟩, statement := ¬ Law_25 (engineShell (relaxEngineCode 39)), proof := ercert_code39 },
  { branchName := "code40_borrowNoParent",  violatedLaw := ⟨24, by omega⟩, statement := ¬ Law_25 (engineShell (relaxEngineCode 40)), proof := ercert_code40 },
  { branchName := "code41_borrowMissingPar",violatedLaw := ⟨24, by omega⟩, statement := ¬ Law_25 (engineShell (relaxEngineCode 41)), proof := ercert_code41 },
  { branchName := "code44_borrowRevokesPar",violatedLaw := ⟨24, by omega⟩, statement := ¬ Law_25 (engineShell (relaxEngineCode 44)), proof := ercert_code44 },
  { branchName := "code50_closedLaneWrite", violatedLaw := ⟨19, by omega⟩, statement := ¬ Law_20 (engineShell (relaxEngineCode 50)), proof := ercert_code50 },
  { branchName := "code53_writeOnlyOracle", violatedLaw := ⟨38, by omega⟩, statement := ¬ Law_39 (engineShell (relaxEngineCode 53)), proof := ercert_code53 },
  { branchName := "code73_limitsQuorum",    violatedLaw := ⟨49, by omega⟩, statement := ¬ Law_50 (engineShell (relaxEngineCode 73)), proof := ercert_code73 },
  { branchName := "code74_limitsCap",       violatedLaw := ⟨49, by omega⟩, statement := ¬ Law_50 (engineShell (relaxEngineCode 74)), proof := ercert_code74 },
  { branchName := "code81_orphanCallResult",violatedLaw := ⟨14, by omega⟩, statement := ¬ Law_15 (engineShell (relaxEngineCode 81)), proof := ercert_code81 }
]

/-! ### Genuine Architectural Irreducibility Certificates for `unifiedEngine` -/

def ablateKernel1Engine : EngineParams :=
  { engineMechanisms with
    runVM := fun _ _ _ sb _ _ => { ok := true, output := [], stepsUsed := sb + 1, bytesUsed := 0 } }

private theorem irred_kernel1_engine : ¬ Law_11 (engineShell ablateKernel1Engine) := by
  intro h
  have hb := (h.1 1 .laneRule [] 0 0 { rows := [], basedOns := [], indexStale := [] }).1
  simp [engineShell, ablateKernel1Engine] at hb

private theorem irred_kernel2_engine : ¬ Law_18 (engineShell (relaxEngineCode 13)) := ercert_code13

def ablateKernel3Engine : EngineParams :=
  { engineMechanisms with
    readPartOf := fun cSem _ _ pt _ => some (snapToRead (engineGetPartFiber cSem pt).cur) }

private theorem irred_kernel3_engine : ¬ Law_37 (engineShell ablateKernel3Engine) := by
  intro h
  let S := engineShell ablateKernel3Engine
  have hsee := h.1 (S.deploy 0 100) (.deploy 0 100) (.person 9) 1 1 none (by decide)
  have hno : S.canSee (S.deploy 0 100) (.person 9) 1 1 = false := by decide
  rw [hno] at hsee; cases hsee

def ablateKernel4Engine : EngineParams :=
  { engineMechanisms with
    partyCountOf := fun sem u _ => lookupCount (engineGetPartFiber sem 1).partyCounts u }

private theorem irred_kernel4_engine : ¬ Law_43 (engineShell ablateKernel4Engine) := by
  intro h
  let S := engineShell ablateKernel4Engine
  let a := mkAct 1 1 0 (.person 0) (.writeFact 1 1 1 (.value (.nat 1)) none)
  have heq := h (S.deploy 0 100) (.deploy 0 100) 1 a 1 2 (.person 0) (by decide) rfl
  have h1 : S.partyCount (S.applyLaneStep (S.deploy 0 100) 1 a).1 (.person 0) 1 2 = 1 := by decide
  have h0 : S.partyCount (S.deploy 0 100) (.person 0) 1 2 = 0 := by decide
  rw [h1, h0] at heq; cases heq

def ablateRefusedSliceEngine : EngineParams :=
  { engineMechanisms with
    readRefusedOf := fun _ log _ aid =>
      match (sliceRefused log).find? (fun e => e.act.actId == aid) with
      | some e => some e.receipt
      | none   => none }

private theorem irred_refusedSlice_engine : ¬ Law_40 (engineShell ablateRefusedSliceEngine) := by
  intro h
  let S := engineShell ablateRefusedSliceEngine
  let a := mkAct 1 1 0 (.person 9) (.writeFact 1 1 1 (.value (.nat 1)) none)
  let s1 := (S.applyLaneStep (S.deploy 0 100) 1 a).1
  have hr1 : Reachable S s1 := .laneStep (.deploy 0 100) 1 a (by decide)
  have hperm := h.1 s1 hr1 (.person 8) 1 1 (mkReceipt a (.refuse 51)) (by decide)
  rcases hperm with hsend | hown
  · cases hsend
  · have hno : partyIsOwner (S.laneGov s1 1) (.person 8) = false := by decide
    rw [hno] at hown; cases hown

def ablateBlobGuardEngine : EngineParams :=
  { engineMechanisms with guardBlobRead := fun _ _ _ bOpt => bOpt }

private theorem irred_blobGuard_engine : ¬ Law_46 (engineShell ablateBlobGuardEngine) := by
  intro h
  let S := engineShell ablateBlobGuardEngine
  let res := S.blobPut (S.deploy 0 100) 1 1 [42]
  have hr1 : Reachable S res.1 := .blobPut (.deploy 0 100) 1 1 [42]
  have hsee := h.2 res.1 hr1 (.person 9) 1 1 res.2 (by decide)
  have hno : S.canSee res.1 (.person 9) 1 1 = false := by decide
  rw [hno] at hsee; cases hsee

/-- V2-validated Architectural Irreducibility Certificates for `unifiedEngine` (6 structural axes). -/
def engineIrredCerts : List IrredCert := [
  { mechanismName := "Kernel1_SealedBoundary",
    statement := ¬ Law_11 (engineShell ablateKernel1Engine), proof := irred_kernel1_engine },
  { mechanismName := "Kernel2_BimodalAuthority",
    statement := ¬ Law_18 (engineShell (relaxEngineCode 13)), proof := irred_kernel2_engine },
  { mechanismName := "Kernel3_ClearanceFibration",
    statement := ¬ Law_37 (engineShell ablateKernel3Engine), proof := irred_kernel3_engine },
  { mechanismName := "Kernel4_ResourceMonoid",
    statement := ¬ Law_43 (engineShell ablateKernel4Engine), proof := irred_kernel4_engine },
  { mechanismName := "FiberSlice_RefusedGuard",
    statement := ¬ Law_40 (engineShell ablateRefusedSliceEngine), proof := irred_refusedSlice_engine },
  { mechanismName := "Exterior_BlobReadGuard",
    statement := ¬ Law_46 (engineShell ablateBlobGuardEngine), proof := irred_blobGuard_engine }
]

/-! ===========================================================================
    SECTION 3 — COURTROOM V2 CANDIDATE PACKAGES (SPEC & ENGINE PAIR)
    =========================================================================== -/

/-- **Candidate A — `UnifiedSpec`**: Pure Coalgebraic Fiber-Slice Specification. -/
def unifiedSpecCandidate : W1Candidate where
  name         := "UnifiedSpec (Pure Coalgebraic Fiber-Slice Spec)"
  ShellParams  := SpecParams
  shell        := specShell
  mechanisms   := specMechanisms
  system       := unifiedSpec
  h_system_eq  := rfl
  laws         := spec_all51
  witnesses    := spec_allWitnesses
  attacks      := spec_allAttacks
  level3Certs  := specLevel3Certs
  refusalTotal := unifiedRefusalTotal
  refusalCerts := specRefusalCerts
  irredCerts   := specIrredCerts

/-- **Candidate B — `UnifiedEngine`**: O(log n) Incremental Materialized `BinTrie` Engine,
    whose 51 laws + 20 witnesses + 12 anti-attacks are proved in 3 LINES by
    functorial bisimulation transfer (`unified_bisim`) from `UnifiedSpec`! -/
def unifiedEngineCandidate : W1Candidate where
  name         := "UnifiedEngine (O(log n) Incremental Materialized BinTrie Engine)"
  ShellParams  := EngineParams
  shell        := engineShell
  mechanisms   := engineMechanisms
  system       := unifiedEngine
  h_system_eq  := rfl
  laws         := {
    law_1  := unified_bisim.transfer_law_1  (spec_L3_law1 specMechanisms),
    law_2  := unified_bisim.transfer_law_2  (spec_L3_law2 specMechanisms),
    law_3  := unified_bisim.transfer_law_3  (spec_L3_law3 specMechanisms),
    law_4  := unified_bisim.transfer_law_4  (spec_L3_law4 specMechanisms),
    law_5  := unified_bisim.transfer_law_5  (spec_L3_law5 specMechanisms),
    law_6  := unified_bisim.transfer_law_6  (spec_L3_law6 specMechanisms),
    law_7  := unified_bisim.transfer_law_7  spec_law_7,
    law_8  := unified_bisim.transfer_law_8  (spec_L3_law3 specMechanisms),
    law_9  := unified_bisim.transfer_law_9  spec_law_9,
    law_10 := unified_bisim.transfer_law_10 spec_law_10,
    law_11 := unified_bisim.transfer_law_11 spec_law_11,
    law_12 := unified_bisim.transfer_law_12 spec_law_12,
    law_13 := unified_bisim.transfer_law_13 spec_law_13,
    law_14 := unified_bisim.transfer_law_14 spec_law_14,
    law_15 := unified_bisim.transfer_law_15 spec_law_15,
    law_16 := unified_bisim.transfer_law_16 spec_law_16,
    law_17 := unified_bisim.transfer_law_17 spec_law_17,
    law_18 := unified_bisim.transfer_law_18 spec_law_18,
    law_19 := unified_bisim.transfer_law_19 spec_law_19,
    law_20 := unified_bisim.transfer_law_20 spec_law_20,
    law_21 := unified_bisim.transfer_law_21 spec_law_21,
    law_22 := unified_bisim.transfer_law_22 spec_law_22,
    law_23 := unified_bisim.transfer_law_23 spec_law_23,
    law_24 := unified_bisim.transfer_law_24 spec_law_24,
    law_25 := unified_bisim.transfer_law_25 spec_law_25,
    law_26 := unified_bisim.transfer_law_26 spec_law_26,
    law_27 := unified_bisim.transfer_law_27 spec_law_27,
    law_28 := unified_bisim.transfer_law_28 spec_law_28,
    law_29 := unified_bisim.transfer_law_29 spec_law_29,
    law_30 := unified_bisim.transfer_law_30 spec_law_30,
    law_31 := unified_bisim.transfer_law_31 (spec_L3_law31 specMechanisms),
    law_32 := unified_bisim.transfer_law_32 spec_law_32,
    law_33 := unified_bisim.transfer_law_33 spec_law_33,
    law_34 := unified_bisim.transfer_law_34 spec_law_34,
    law_35 := unified_bisim.transfer_law_35 spec_law_35,
    law_36 := unified_bisim.transfer_law_36 spec_law_36,
    law_37 := unified_bisim.transfer_law_37 spec_law_37,
    law_38 := unified_bisim.transfer_law_38 spec_law_38,
    law_39 := unified_bisim.transfer_law_39 spec_law_39,
    law_40 := unified_bisim.transfer_law_40 spec_law_40,
    law_41 := unified_bisim.transfer_law_41 (spec_L3_law41 specMechanisms),
    law_42 := unified_bisim.transfer_law_42 spec_law_42,
    law_43 := unified_bisim.transfer_law_43 spec_law_43,
    law_44 := unified_bisim.transfer_law_44 spec_law_44,
    law_45 := unified_bisim.transfer_law_45 spec_law_45,
    law_46 := unified_bisim.transfer_law_46 spec_law_46,
    law_47 := unified_bisim.transfer_law_47 (spec_L3_law47 specMechanisms),
    law_48 := unified_bisim.transfer_law_48 (spec_L3_law48 specMechanisms),
    law_49 := unified_bisim.transfer_law_49 spec_law_49,
    law_50 := unified_bisim.transfer_law_50 spec_law_50,
    law_51 := unified_bisim.transfer_law_51 (spec_L3_law3 specMechanisms)
  }
  witnesses    := engine_allWitnesses
  attacks      := engine_allAttacks
  level3Certs  := engineLevel3Certs
  refusalTotal := unifiedRefusalTotal
  refusalCerts := engineRefusalCerts
  irredCerts   := engineIrredCerts

end Waist1.Unified

/-! ===========================================================================
    SECTION 4 — LIVE COURTROOM V2 AUDIT & AXIOM HYGIENE VERIFICATION
    =========================================================================== -/

#judge_candidate Waist1.Unified.unifiedSpecCandidate
#judge_candidate Waist1.Unified.unifiedEngineCandidate
#compare_candidates Waist1.Unified.unifiedSpecCandidate Waist1.Unified.unifiedEngineCandidate

#print axioms Waist1.Unified.bisim_transfers_all51
#print axioms Waist1.Unified.bisim_transfers_witnesses
#print axioms Waist1.Unified.bisim_transfers_attacks
#print axioms Waist1.Unified.unified_bisim
#print axioms Waist1.Unified.spec_all51
#print axioms Waist1.Unified.spec_allWitnesses
#print axioms Waist1.Unified.spec_allAttacks
#print axioms Waist1.Unified.engine_all51
#print axioms Waist1.Unified.engine_allWitnesses
#print axioms Waist1.Unified.engine_allAttacks
#print axioms Waist1.Unified.unifiedSpecCandidate
#print axioms Waist1.Unified.unifiedEngineCandidate
