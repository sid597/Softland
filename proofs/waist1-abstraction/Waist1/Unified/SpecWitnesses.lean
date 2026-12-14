/-
  Waist1/Unified/SpecWitnesses.lean
  -----------------------------------------------------------------------------
  Complete positive realizability proofs of ALL 20 Courtroom V2 Witnesses
  (`spec_allWitnesses : AllWitnesses unifiedSpec`, `W+1..W+20`), PLUS genuine
  V2-validated Refusal Necessity Certificates (`specRefusalCerts`) and
  Architectural Irreducibility Certificates (`specIrredCerts`), with exact
  honest refusal-site accounting (`unifiedRefusalTotal = 94`).

  By `bisim_transfers_witnesses` (from `Bisimulation.lean`) and `unified_bisim`
  (from `Systems.lean`), ALL 20 witnesses transfer automatically in 1 line to
  `unifiedEngine`!

  Zero `sorry`, zero custom axioms, Lean 4.36.0 (`Init`/`Std` only).
-/
import Waist1.Unified.SpecLaws

namespace Waist1.Unified

open Waist1.Courtroom

/-! ===========================================================================
    SECTION 1 — CONVENIENCE CONSTRUCTORS FOR CONCRETE REACHABILITY TRACES
    =========================================================================== -/

/-- Helper to construct a clean causal `StampedAct` (steps=1, bytes=1, no cause). -/
def mkAct (aid : ActId) (t : Timestamp) (bp : BasePoint) (sender : Party)
    (payload : ActPayload) (auth : Option AuthOutcome := none)
    (usedPerm : Option PermId := none) (basedOn : Option ActId := none) : StampedAct where
  actId   := aid
  time    := t
  edition := 1
  basePt  := bp
  cause   := none
  raw := {
    sender       := sender
    auth         := auth
    usedPerm     := usedPerm
    payload      := payload
    basedOn      := basedOn
    versionParts := []
    actSteps     := 1
    actBytes     := 1
    sig          := none
  }

/-- Canonical valid signature for key `k`. -/
def mkSig (k : KeyId) : Sig := { key := k, payloadHash := 0 }

/-- Honest exact count of `.refuse` sites across `judgeEnvelope`, `judgeGovAct`,
    `judgeGrantPerm`, `judgeRevokePerm`, `judgeWriteFact`, and `judgeAct` in `Kernels.lean`. -/
def unifiedRefusalTotal : Nat := 94

/-! ===========================================================================
    SECTION 2 — WITNESSES `W+1 .. W+11` (CORE POSITIVE REALIZABILITY)
    =========================================================================== -/

private theorem spec_w1_genesis_to_3 : Witness_GenesisTo3Weighted unifiedSpec := by
  let s1 := unifiedSpec.deploy 0 1
  let aSign1 := mkAct 1 1 0 (.person 0) (.signInRecord 1 0)
  let sA := (unifiedSpec.applyLaneStep s1 baseLane aSign1).1
  let aKey1 := mkAct 2 2 1 (.person 0) (.registerKey 1 2)
  let sB := (unifiedSpec.applyLaneStep sA baseLane aKey1).1
  let aAdd1 := mkAct 3 3 2 (.person 0) (.govAct (.compound [(0, 1), (1, 1)] 2 false) [(0, some (mkSig 1))])
  let s2 := (unifiedSpec.applyLaneStep sB baseLane aAdd1).1
  let aSign2 := mkAct 4 4 3 (.person 0) (.signInRecord 2 0)
  let sC := (unifiedSpec.applyLaneStep s2 baseLane aSign2).1
  let aKey2 := mkAct 5 5 4 (.person 0) (.registerKey 2 3)
  let sD := (unifiedSpec.applyLaneStep sC baseLane aKey2).1
  let aComp3 := mkAct 6 6 5 (.person 0)
    (.govAct (.compound [(0, 4), (1, 3), (2, 2)] 5 false) [(0, some (mkSig 1)), (1, some (mkSig 2))])
  let s3 := (unifiedSpec.applyLaneStep sD baseLane aComp3).1
  have hr1 : Reachable unifiedSpec s1 := .deploy 0 1
  have hrA : Reachable unifiedSpec sA := .laneStep hr1 baseLane aSign1 (by decide)
  have hrB : Reachable unifiedSpec sB := .laneStep hrA baseLane aKey1 (by decide)
  have hr2 : Reachable unifiedSpec s2 := .laneStep hrB baseLane aAdd1 (by decide)
  have hrC : Reachable unifiedSpec sC := .laneStep hr2 baseLane aSign2 (by decide)
  have hrD : Reachable unifiedSpec sD := .laneStep hrC baseLane aKey2 (by decide)
  have hr3 : Reachable unifiedSpec s3 := .laneStep hrD baseLane aComp3 (by decide)
  refine ⟨0, 1, 2, 1, by decide, by decide, by decide, s1, s2, s3,
    rfl, hr2, hr3, by decide, by decide, by decide, by decide,
    spec_all51.law_18 s1 hr1 baseLane (by decide),
    spec_all51.law_18 s2 hr2 baseLane (by decide),
    spec_all51.law_18 s3 hr3 baseLane (by decide)⟩

private theorem spec_w2_multikey_one_voice : Witness_MultiKeyOneVoice unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 100
  let aKey0b := mkAct 1 1 0 (.person 0) (.registerKey 0 200)
  let s1 := (unifiedSpec.applyLaneStep s0 baseLane aKey0b).1
  let aSign1 := mkAct 2 2 1 (.person 0) (.signInRecord 1 0)
  let s2 := (unifiedSpec.applyLaneStep s1 baseLane aSign1).1
  let aKey1 := mkAct 3 3 2 (.person 0) (.registerKey 1 101)
  let s3 := (unifiedSpec.applyLaneStep s2 baseLane aKey1).1
  let aComp := mkAct 4 4 3 (.person 0) (.govAct (.compound [(0, 1), (1, 1)] 2 false) [(0, some (mkSig 100))])
  let s4 := (unifiedSpec.applyLaneStep s3 baseLane aComp).1
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 100
  have hr1 : Reachable unifiedSpec s1 := .laneStep hr0 baseLane aKey0b (by decide)
  have hr2 : Reachable unifiedSpec s2 := .laneStep hr1 baseLane aSign1 (by decide)
  have hr3 : Reachable unifiedSpec s3 := .laneStep hr2 baseLane aKey1 (by decide)
  have hr4 : Reachable unifiedSpec s4 := .laneStep hr3 baseLane aComp (by decide)
  refine ⟨s4, 0, 100, 200, hr4, by decide, by decide, by decide, by decide, by decide, by decide⟩

private theorem spec_w3_silence_recovery : Witness_SilenceRecovery unifiedSpec := by
  let sDep := unifiedSpec.deploy 0 1
  let aSign1 := mkAct 1 1 0 (.person 0) (.signInRecord 1 0)
  let sA := (unifiedSpec.applyLaneStep sDep baseLane aSign1).1
  let aKey1 := mkAct 2 2 1 (.person 0) (.registerKey 1 2)
  let sB := (unifiedSpec.applyLaneStep sA baseLane aKey1).1
  let aComp := mkAct 3 3 2 (.person 0) (.govAct (.compound [(0, 1), (1, 1)] 2 false) [(0, some (mkSig 1))])
  let s0 := (unifiedSpec.applyLaneStep sB baseLane aComp).1
  let cfg : SilenceCfg := { enabled := true, timeout := 1 }
  let voices := [(0, some (mkSig 1)), (1, some (mkSig 2))]
  let aSet := mkAct 4 5 3 (.person 0) (.govAct (.setSilence cfg) voices)
  let sOn := (unifiedSpec.applyLaneStep s0 baseLane aSet).1
  let aChal := mkAct 5 10 4 (.person 0) (.govAct (.challengeSilent 1) [])
  let sChal := (unifiedSpec.applyLaneStep sOn baseLane aChal).1
  let aRem := mkAct 6 12 5 (.person 0) (.govAct (.removeSilent 1 1) [])
  let sAfter := (unifiedSpec.applyLaneStep sChal baseLane aRem).1
  have hrDep : Reachable unifiedSpec sDep := .deploy 0 1
  have hrA : Reachable unifiedSpec sA := .laneStep hrDep baseLane aSign1 (by decide)
  have hrB : Reachable unifiedSpec sB := .laneStep hrA baseLane aKey1 (by decide)
  have hr0 : Reachable unifiedSpec s0 := .laneStep hrB baseLane aComp (by decide)
  have hrOn : Reachable unifiedSpec sOn := .laneStep hr0 baseLane aSet (by decide)
  have hrChal : Reachable unifiedSpec sChal := .laneStep hrOn baseLane aChal (by decide)
  have hrAfter : Reachable unifiedSpec sAfter := .laneStep hrChal baseLane aRem (by decide)
  have hvSet : (unifiedSpec.applyLaneStep s0 baseLane aSet).2.1 = .accept := by decide
  have hvChal : (unifiedSpec.applyLaneStep sOn baseLane aChal).2.1 = .accept := by decide
  have hvRem : (unifiedSpec.applyLaneStep sChal baseLane aRem).2.1 = .accept := by decide
  refine ⟨s0, sOn, sChal, sAfter, baseLane, 1, aSet, aChal, aRem, cfg, voices, [], 1, [],
    hr0, hrOn, hrChal, by decide, rfl, rfl,
    Prod.ext rfl (Prod.ext hvSet rfl), by decide, by decide, rfl,
    Prod.ext rfl (Prod.ext hvChal rfl), by decide, rfl,
    Prod.ext rfl (Prod.ext hvRem rfl), by decide,
    spec_all51.law_18 sAfter hrAfter baseLane (by decide)⟩

private theorem spec_w4_give_survives_borrow_cascades :
    Witness_GiveSurvivesBorrowCascades unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 100
  let pGiver := mkPermId 1 1
  let pGive  := mkPermId 1 2
  let pBor   := mkPermId 1 3
  let aGiver := mkAct 1 1 0 (.person 0) (.grantPerm {
    permId := pGiver, giver := .person 0, holder := .person 1,
    part := 1, rights := [.see, .write], kind := .give, fromPerm := none })
  let s1 := (unifiedSpec.applyLaneStep s0 1 aGiver).1
  let aGive := mkAct 2 2 0 (.person 1) (.grantPerm {
    permId := pGive, giver := .person 1, holder := .person 2,
    part := 1, rights := [.see], kind := .give, fromPerm := none })
  let s2 := (unifiedSpec.applyLaneStep s1 1 aGive).1
  let aBor := mkAct 3 3 0 (.person 1) (.grantPerm {
    permId := pBor, giver := .person 1, holder := .agent 7,
    part := 1, rights := [.see], kind := .borrow, fromPerm := some pGiver })
  let s3 := (unifiedSpec.applyLaneStep s2 1 aBor).1
  let aRev := mkAct 4 4 0 (.person 0) (.revokePerm pGiver)
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 100
  have hr1 : Reachable unifiedSpec s1 := .laneStep hr0 1 aGiver (by decide)
  have hr2 : Reachable unifiedSpec s2 := .laneStep hr1 1 aGive (by decide)
  have hr3 : Reachable unifiedSpec s3 := .laneStep hr2 1 aBor (by decide)
  refine ⟨s3, 1, aRev, pGiver, pGive, pBor, 2, hr3,
    by decide, by decide, by decide,
    by decide, by decide, by decide,
    by decide, by decide, by decide, by decide,
    rfl, by decide, by decide, by decide, by decide⟩

private theorem spec_w5_three_state_layer_hop :
    Witness_ThreeStateLayerHop unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 100
  let aPar1 := mkAct 1 1 0 (.person 0) (.writeFact 1 10 1 (.value (.nat 77)) none)
  let s1 := (unifiedSpec.applyLaneStep s0 1 aPar1).1
  let aPar2 := mkAct 2 2 0 (.person 0) (.writeFact 1 20 1 (.value (.nat 88)) none)
  let s2 := (unifiedSpec.applyLaneStep s1 1 aPar2).1
  let aCh1 := mkAct 3 3 0 (.person 0) (.writeFact 1 10 1 .inherit none)
  let s3 := (unifiedSpec.applyLaneStep s2 2 aCh1).1
  let aCh2 := mkAct 4 4 0 (.person 0) (.writeFact 1 20 1 .hide none)
  let s4 := (unifiedSpec.applyLaneStep s3 2 aCh2).1
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 100
  have hr1 : Reachable unifiedSpec s1 := .laneStep hr0 1 aPar1 (by decide)
  have hr2 : Reachable unifiedSpec s2 := .laneStep hr1 1 aPar2 (by decide)
  have hr3 : Reachable unifiedSpec s3 := .laneStep hr2 2 aCh1 (by decide)
  have hr4 : Reachable unifiedSpec s4 := .laneStep hr3 2 aCh2 (by decide)
  let rd : ObservableRead := {
    rows := [(20, 1, .hide), (10, 1, .value (.nat 77))],
    basedOns := [(4, none), (3, none)],
    indexStale := [] }
  have hrd : unifiedSpec.readPart s4 (.person 0) 2 1 none = some rd := by decide
  exact ⟨s4, 2, 1, 1, .person 0, 10, 20, 1, .nat 77, rd, hr4, rfl, by decide, by decide, hrd,
    by simp [rd], by simp [rd]⟩

private theorem spec_w6_replaces_ok_and_stale :
    Witness_ReplacesOkAndStale unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 100
  let aInit := mkAct 10 1 0 (.person 0) (.writeFact 1 1 1 (.value (.nat 1)) none)
  let s1 := (unifiedSpec.applyLaneStep s0 1 aInit).1
  let aFresh := mkAct 11 2 0 (.person 0) (.writeFact 1 1 1 (.value (.nat 2)) (some 10))
  let aStale := mkAct 12 3 0 (.person 0) (.writeFact 1 1 1 (.value (.nat 3)) (some 10))
  let aPlain1 := mkAct 13 4 0 (.person 0) (.writeFact 1 1 1 (.value (.nat 3)) none)
  let aPlain2 := mkAct 14 5 0 (.person 0) (.writeFact 1 1 1 (.value (.nat 4)) none)
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 100
  have hr1 : Reachable unifiedSpec s1 := .laneStep hr0 1 aInit (by decide)
  refine ⟨s1, 1, 1, 1, 1, .nat 2, .nat 3, .nat 4, aFresh, aStale, aPlain1, aPlain2, 10,
    hr1, rfl, by decide, rfl, by decide, rfl, rfl, by decide, by decide⟩

private theorem spec_w7_stored_rule_refuse :
    Witness_StoredRuleRefuse unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 100
  let badProg : VMProg := [.constNat 0, .emit, .halt]
  let aRule := mkAct 1 1 0 (.person 0) (.installCode .laneRule 1 1 badProg none)
  let s1 := (unifiedSpec.applyLaneStep s0 1 aRule).1
  let aWrite := mkAct 2 2 0 (.person 0) (.writeFact 1 1 1 (.value (.nat 9)) none)
  let aRec := mkAct 3 3 0 (.person 0) .heartbeat
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 100
  have hr1 : Reachable unifiedSpec s1 := .laneStep hr0 1 aRule (by decide)
  refine ⟨s1, 1, aWrite, aRec, 1, hr1, rfl, by decide, by decide, rfl, by decide⟩

private theorem spec_w8_stale_index_isolation :
    Witness_StaleIndexIsolation unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 100
  let badProg : VMProg := [.constNat 0, .emit, .halt]
  let goodProg : VMProg := [.constNat 1, .emit, .halt]
  let aFold1 := mkAct 1 1 0 (.person 0) (.installCode .indexFold 10 1 badProg none)
  let s1 := (unifiedSpec.applyLaneStep s0 1 aFold1).1
  let aFold2 := mkAct 2 2 0 (.person 0) (.installCode .indexFold 20 1 goodProg none)
  let s2 := (unifiedSpec.applyLaneStep s1 1 aFold2).1
  let aWrite := mkAct 3 3 0 (.person 0) (.writeFact 1 1 1 (.value (.nat 5)) none)
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 100
  have hr1 : Reachable unifiedSpec s1 := .laneStep hr0 1 aFold1 (by decide)
  have hr2 : Reachable unifiedSpec s2 := .laneStep hr1 1 aFold2 (by decide)
  refine ⟨s2, 1, 1, 10, 20, aWrite, hr2, by decide, rfl, by decide, by decide,
    by decide, by decide, by decide⟩

private theorem spec_w9_reaction_dedup_and_ifc_release :
    Witness_ReactionDedupAndIFCRelease unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 1
  let pBase := mkPermId 0 1
  let pReact := mkPermId 0 2
  let aBase := mkAct 1 1 0 (.person 0) (.grantPerm {
    permId := pBase, giver := .person 0, holder := .person 1,
    part := 2, rights := [.see, .write], kind := .give, fromPerm := none })
  let s1 := (unifiedSpec.applyLaneStep s0 0 aBase).1
  let aReactP := mkAct 2 2 1 (.person 1) (.grantPerm {
    permId := pReact, giver := .person 1, holder := .reaction 1,
    part := 2, rights := [.see, .write], kind := .borrow, fromPerm := some pBase })
  let s2 := (unifiedSpec.applyLaneStep s1 0 aReactP).1
  let rel : ReleaseSpec := {
    releaseId := 1, grantor := 0, srcPart := 1, dstPart := some 2,
    toNetwork := false, fromPerm := pBase }
  let aRel := mkAct 3 3 2 (.person 0) (.grantRelease rel)
  let s3 := (unifiedSpec.applyLaneStep s2 0 aRel).1
  let prog : VMProg := [.constNat 2, .emit, .constNat 5, .emit, .constNat 6, .emit, .constNat 42, .emit, .halt]
  let aInst := mkAct 4 4 3 (.person 0) (.installCode .storedReaction 1 1 prog (some pReact))
  let s4 := (unifiedSpec.applyLaneStep s3 0 aInst).1
  let trig := mkAct 5 5 4 (.person 0) (.writeFact 1 1 1 (.value (.nat 99)) none)
  let res := unifiedSpec.stepReaction s4 0 1 trig
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 1
  have hr1 : Reachable unifiedSpec s1 := .laneStep hr0 0 aBase (by decide)
  have hr2 : Reachable unifiedSpec s2 := .laneStep hr1 0 aReactP (by decide)
  have hr3 : Reachable unifiedSpec s3 := .laneStep hr2 0 aRel (by decide)
  have hr4 : Reachable unifiedSpec s4 := .laneStep hr3 0 aInst (by decide)
  let c : CauseStamp := { triggerActId := 5, reactionId := 1, depth := 1 }
  let em : StampedAct := {
    actId := 10005, time := 5, edition := 1, basePt := 4, cause := some c,
    raw := { sender := .reaction 1, auth := none, usedPerm := some pReact,
             payload := .writeFact 2 5 6 (.value (.nat 42)) none,
             basedOn := some 5, versionParts := [1], actSteps := 1, actBytes := 1, sig := none } }
  have hrel_mem : rel ∈ unifiedSpec.activeReleases s4 := by
    have hact : unifiedSpec.activeReleases s4 = [rel] := by decide
    rw [hact]; exact List.mem_cons_self ..
  have hsr : unifiedSpec.stepReaction s4 0 1 trig = (res.1, some em) := by
    have h2 : (unifiedSpec.stepReaction s4 0 1 trig).2 = some em := by decide
    exact Prod.ext rfl h2
  have hdedup : (unifiedSpec.stepReaction res.1 0 1 trig).2 = none := by decide
  exact ⟨s4, res.1, 0, 1, trig, em, c, 1, 2, rel, hr4, by decide, rfl,
    hrel_mem, rfl, rfl, by decide, by decide, hsr, rfl, rfl, hdedup⟩

private theorem spec_w10_blob_isolation_and_replay :
    Witness_BlobIsolationAndReplay unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 100
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 100
  refine ⟨s0, 1, 1, 1, 2, [1, 2, 3], .person 0, .person 0, .person 0,
    hr0, Or.inr (by decide), by decide, by decide,
    rfl, by decide, by decide, by decide, by decide, rfl⟩

private theorem spec_w11_email_erase_and_replay :
    Witness_EmailEraseAndReplay unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 100
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 100
  refine ⟨s0, 0, "alice@softland.example", 0, hr0, by decide, by decide, rfl⟩

/-! ===========================================================================
    SECTION 3 — WITNESS `W+12` (PARAMETRIC WEIGHTED GOVERNANCE REALIZABILITY)
    =========================================================================== -/

private theorem totalWeight_ge_length_of_pos :
    ∀ (ws : List (PersonId × Nat)), (∀ x ∈ ws, x.2 ≥ 1) → totalWeight ws ≥ ws.length
  | [], _ => Nat.le_refl 0
  | x :: xs, hpos => by
      have hx : x.2 ≥ 1 := hpos x (List.mem_cons_self ..)
      have ih := totalWeight_ge_length_of_pos xs (fun y hy => hpos y (List.mem_cons_of_mem x hy))
      simp only [totalWeight, List.foldl, Nat.zero_add, List.length_cons]
      have hinit : ∀ (l : List (PersonId × Nat)) (acc : Nat),
          l.foldl (fun a p => a + p.2) acc = acc + l.foldl (fun a p => a + p.2) 0 := by
        intro l
        induction l with
        | nil => intro acc; simp
        | cons y ys ihl =>
            intro acc
            simp only [List.foldl, Nat.zero_add]
            rw [ihl (acc + y.2), ihl y.2]; omega
      rw [hinit xs x.2]
      simp only [totalWeight] at ih
      omega

/-- Prep invariant for `W+12`: base lane has genesis `(0, 100)`, verifier `0` active,
    single owner `[(0, 1)]` with `T=1`, and every person in `done` is signed in + has a key. -/
private def W12PrepInv (s : SpecState) (done : List (PersonId × Nat)) : Prop :=
  Reachable unifiedSpec s ∧
  s.genesis = (0, 100) ∧
  (specGovFiber s.baseState.sem).laneId = baseLane ∧
  (specGovFiber s.baseState.sem).genesis = (0, 100) ∧
  (specGovFiber s.baseState.sem).gov =
    { owners := [(0, 1)], threshold := 1, closed := false,
      silence := { enabled := false, timeout := 0 } } ∧
  0 ∈ (specGovFiber s.baseState.sem).activeVerifiers ∧
  (0, 100) ∈ (specGovFiber s.baseState.sem).registeredKeys ∧
  s.baseLen = (unifiedSpec.laneLog s baseLane).length ∧
  (∀ x ∈ done,
    x.1 ∈ (specGovFiber s.baseState.sem).signedInPersons ∧
    ∃ k, (x.1, k) ∈ (specGovFiber s.baseState.sem).registeredKeys)

private theorem w12_prep_loop :
    ∀ (todo done : List (PersonId × Nat)) (s : SpecState),
      W12PrepInv s done →
      (specLookupPolicy s.basePolHist s.latestPol s.baseLen =
        policyOfGov s.baseLen (specGovFiber s.baseState.sem)) →
      ∃ s', W12PrepInv s' (todo ++ done) ∧
        specLookupPolicy s'.basePolHist s'.latestPol s'.baseLen =
          policyOfGov s'.baseLen (specGovFiber s'.baseState.sem) := by
  intro todo
  induction todo with
  | nil =>
      intro done s hinv hpol
      exact ⟨s, hinv, hpol⟩
  | cons x rest ih =>
      intro done s hinv hpol
      obtain ⟨hr, hgen, hlid, hggen, hgov, hver, hk0, hblen, hdone⟩ := hinv
      -- Step 1: signInRecord x.1 0 on baseLane at basePt = s.baseLen
      let aSign := mkAct (1000 + 2 * s.baseLen) 1 s.baseLen (.person 0) (.signInRecord x.1 0)
      have hSignAcc : (unifiedSpec.applyLaneStep s baseLane aSign).2.1 = .accept := by
        simp only [unifiedSpec, specShell, specApplyLaneStep, specStepLocal, specMechanisms, baseLane]
        change judgeAct 1 (specGovFiber s.baseState.sem) (specPartFiber s.baseState.sem)
          (specLookupPolicy s.basePolHist s.latestPol s.baseLen) aSign = .accept
        rw [hpol]
        unfold judgeAct judgeEnvelope
        simp only [aSign, mkAct, unifiedCeilings, policyOfGov]
        have hact : (specGovFiber s.baseState.sem).activeVerifiers.any (· == 0) = true :=
          List.any_eq_true.mpr ⟨0, hver, rfl⟩
        simp [hact]
      let s1 := (unifiedSpec.applyLaneStep s baseLane aSign).1
      have hr1 : Reachable unifiedSpec s1 := .laneStep hr baseLane aSign (by simp [aSign, mkAct, hblen])
      have hs1_sem : s1.baseState.sem = { s.baseState.sem with accLog := s.baseState.sem.accLog ++ [aSign] } := by
        have hv : specMechanisms.judge aSign.edition s.baseState.sem
            (specLookupPolicy s.basePolHist s.latestPol aSign.basePt) aSign = .accept := hSignAcc
        simp only [s1, unifiedSpec, specShell, specApplyLaneStep, specStepLocal, baseLane]
        rw [hv]
      have hg1 : specGovFiber s1.baseState.sem = stepGovFiber (specGovFiber s.baseState.sem) aSign := by
        rw [hs1_sem]; unfold specGovFiber; exact foldGovFiber_append _ _ _ _
      have hs1_blen : s1.baseLen = s.baseLen + 1 := rfl
      have hs1_loglen : (unifiedSpec.laneLog s1 baseLane).length = s.baseLen + 1 := by
        simp only [s1, unifiedSpec, specShell, specApplyLaneStep, specStepLocal, specGetLaneLog, baseLane]
        have hv : specMechanisms.judge aSign.edition s.baseState.sem
            (specLookupPolicy s.basePolHist s.latestPol aSign.basePt) aSign = .accept := hSignAcc
        rw [hv, List.length_append, List.length_singleton]
        change (unifiedSpec.laneLog s baseLane).length + 1 = s.baseLen + 1
        rw [hblen]
      have hs1_pol : specLookupPolicy s1.basePolHist s1.latestPol s1.baseLen =
          policyOfGov s1.baseLen (specGovFiber s1.baseState.sem) := by
        have hv : specMechanisms.judge aSign.edition s.baseState.sem
            (specLookupPolicy s.basePolHist s.latestPol aSign.basePt) aSign = .accept := hSignAcc
        simp only [s1, unifiedSpec, specShell, specApplyLaneStep, specStepLocal, baseLane]
        rw [hv]
        simp only [specLookupPolicy, BinTrie.get_set_eq, specMechanisms, policyOfGov]
      -- Step 2: registerKey x.1 (x.1 + 1000) on baseLane at basePt = s1.baseLen
      let aKey := mkAct (1001 + 2 * s.baseLen) 2 s1.baseLen (.person 0) (.registerKey x.1 (x.1 + 1000))
      have hKeyAcc : (unifiedSpec.applyLaneStep s1 baseLane aKey).2.1 = .accept := by
        simp only [unifiedSpec, specShell, specApplyLaneStep, specStepLocal, specMechanisms, baseLane]
        change judgeAct 1 (specGovFiber s1.baseState.sem) (specPartFiber s1.baseState.sem)
          (specLookupPolicy s1.basePolHist s1.latestPol s1.baseLen) aKey = .accept
        unfold judgeAct judgeEnvelope
        simp [aKey, mkAct, unifiedCeilings, hg1, stepGovFiber, aSign, hgov, partyIsOwner, isOwner]
      let s2 := (unifiedSpec.applyLaneStep s1 baseLane aKey).1
      have hr2 : Reachable unifiedSpec s2 := .laneStep hr1 baseLane aKey (by simp [aKey, mkAct, hs1_blen, hs1_loglen])
      have hs2_sem : s2.baseState.sem = { s1.baseState.sem with accLog := s1.baseState.sem.accLog ++ [aKey] } := by
        have hv : specMechanisms.judge aKey.edition s1.baseState.sem
            (specLookupPolicy s1.basePolHist s1.latestPol aKey.basePt) aKey = .accept := hKeyAcc
        simp only [s2, unifiedSpec, specShell, specApplyLaneStep, specStepLocal, baseLane]
        rw [hv]
      have hg2 : specGovFiber s2.baseState.sem = stepGovFiber (specGovFiber s1.baseState.sem) aKey := by
        rw [hs2_sem]; unfold specGovFiber; exact foldGovFiber_append _ _ _ _
      have hs2_blen : s2.baseLen = s1.baseLen + 1 := rfl
      have hs2_loglen : (unifiedSpec.laneLog s2 baseLane).length = s1.baseLen + 1 := by
        have hv : specMechanisms.judge aKey.edition s1.baseState.sem
            (specLookupPolicy s1.basePolHist s1.latestPol aKey.basePt) aKey = .accept := hKeyAcc
        simp only [s2, unifiedSpec, specShell, specApplyLaneStep, specStepLocal, specGetLaneLog, baseLane]
        rw [hv, List.length_append, List.length_singleton]
        change (unifiedSpec.laneLog s1 baseLane).length + 1 = s1.baseLen + 1
        rw [hs1_blen, hs1_loglen]
      have hs2_pol : specLookupPolicy s2.basePolHist s2.latestPol s2.baseLen =
          policyOfGov s2.baseLen (specGovFiber s2.baseState.sem) := by
        have hv : specMechanisms.judge aKey.edition s1.baseState.sem
            (specLookupPolicy s1.basePolHist s1.latestPol aKey.basePt) aKey = .accept := hKeyAcc
        simp only [s2, unifiedSpec, specShell, specApplyLaneStep, specStepLocal, baseLane]
        rw [hv]
        simp only [specLookupPolicy, BinTrie.get_set_eq, specMechanisms, policyOfGov]
      have hinv2 : W12PrepInv s2 (x :: done) := by
        refine ⟨hr2, hgen, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
        · rw [hg2, hg1]; simp [stepGovFiber, aSign, aKey, mkAct, hlid]
        · rw [hg2, hg1]; simp [stepGovFiber, aSign, aKey, mkAct, hggen]
        · rw [hg2, hg1]; simp [stepGovFiber, aSign, aKey, mkAct, hgov]
        · rw [hg2, hg1]; simp [stepGovFiber, aSign, aKey, mkAct, hver]
        · rw [hg2, hg1]; simp [stepGovFiber, aSign, aKey, mkAct, hk0]
        · rw [hs2_blen, hs2_loglen]
        · intro y hy
          rw [List.mem_cons] at hy
          rw [hg2, hg1]
          simp only [stepGovFiber, aSign, aKey, mkAct]
          rcases hy with rfl | hrest
          · exact ⟨List.mem_cons_self .., ⟨y.1 + 1000, List.mem_cons_self ..⟩⟩
          · obtain ⟨hs, ⟨k, hk⟩⟩ := hdone y hrest
            exact ⟨List.mem_cons_of_mem x.1 hs, ⟨k, List.mem_cons_of_mem _ hk⟩⟩
      obtain ⟨s', hinv', hpol'⟩ := ih (x :: done) s2 hinv2 hs2_pol
      refine ⟨s', ?_, hpol'⟩
      obtain ⟨a1, a2, a3, a4, a5, a6, a7, a8, a9⟩ := hinv'
      refine ⟨a1, a2, a3, a4, a5, a6, a7, a8, fun y hy => a9 y ?_⟩
      simp only [List.mem_append, List.mem_cons] at hy ⊢
      rcases hy with (rfl | h1) | h2
      · exact Or.inr (Or.inl rfl)
      · exact Or.inl h1
      · exact Or.inr (Or.inr h2)

private theorem spec_w12_parametric_weighted_gov :
    Witness_ParametricWeightedGov unifiedSpec := by
  intro ws hnd hlen hpos hnomaj
  let s0 := unifiedSpec.deploy 0 100
  have hinv0 : W12PrepInv s0 [] := by
    refine ⟨.deploy 0 100, rfl, rfl, rfl, rfl, by decide, by decide, rfl, fun _ h => by cases h⟩
  have hpol0 : specLookupPolicy s0.basePolHist s0.latestPol s0.baseLen =
      policyOfGov s0.baseLen (specGovFiber s0.baseState.sem) := by
    simp [s0, unifiedSpec, specShell, specLookupPolicy, BinTrie.get_set_eq, specMechanisms,
      specGovFiber, initSpecLane, foldGovFiber, policyOfGov]
  obtain ⟨sP, hinvP, hpolP⟩ := w12_prep_loop ws [] s0 hinv0 hpol0
  obtain ⟨hrP, _, hlidP, hggenP, hgovP, _, hk0P, hblenP, hdoneP⟩ := hinvP
  let T : Nat := totalWeight ws / 2 + 1
  have hW_ge : totalWeight ws ≥ 3 := Nat.le_trans hlen (totalWeight_ge_length_of_pos ws hpos)
  let targetGov : GovState :=
    { owners := ws, threshold := T, closed := false,
      silence := { enabled := false, timeout := 0 } }
  have hValidTarget : ValidGov true targetGov := by
    dsimp only [ValidGov, targetGov, T]
    refine ⟨hnd, hpos, by omega, by omega, ?_, ?_, fun _ => rfl⟩
    · intro _ x hx; have := hnomaj x hx; omega
    · intro _ _ x hx; have := hnomaj x hx; omega
  let aComp := mkAct (99999 + sP.baseLen) 10 sP.baseLen (.person 0)
    (.govAct (.compound ws T false) [(0, some (mkSig 100))])
  have hCompAcc : (unifiedSpec.applyLaneStep sP baseLane aComp).2.1 = .accept := by
    simp only [unifiedSpec, specShell, specApplyLaneStep, specStepLocal, specMechanisms, baseLane]
    change judgeAct 1 (specGovFiber sP.baseState.sem) (specPartFiber sP.baseState.sem)
      (specLookupPolicy sP.basePolHist sP.latestPol sP.baseLen) aComp = .accept
    rw [hpolP]
    unfold judgeAct judgeEnvelope
    simp only [aComp, mkAct, unifiedCeilings]
    unfold judgeGovAct
    rw [hlidP, hggenP]
    have hq : hasQuorum (specGovFiber sP.baseState.sem)
        (policyOfGov sP.baseLen (specGovFiber sP.baseState.sem)) [(0, some (mkSig 100))] = true := by
      unfold hasQuorum
      have hneed : needSigFor baseLane (policyOfGov sP.baseLen (specGovFiber sP.baseState.sem)) = true := by
        simp [needSigFor]
      rw [hlidP, hneed]
      have hvv : verifiedVoices true (policyOfGov sP.baseLen (specGovFiber sP.baseState.sem))
          [(0, some (mkSig 100))] = [0] := by
        simp [verifiedVoices, policyOfGov, mkSig, unifiedCrypto, verifySigImpl, hk0P]
      rw [hvv, hgovP]
      decide
    have hne : ws.isEmpty = false := by
      cases ws with
      | nil => simp at hlen
      | cons _ _ => rfl
    have hel : ws.all (fun (pid, _) => eligibleOwner baseLane (0, 100)
        (policyOfGov sP.baseLen (specGovFiber sP.baseState.sem)) pid) = true := by
      rw [List.all_eq_true]
      intro x hx
      obtain ⟨hsi, ⟨k, hk⟩⟩ := hdoneP x (List.mem_append_left [] hx)
      unfold eligibleOwner
      simp only [policyOfGov, beq_self_eq_true, ↓reduceIte, Bool.and_eq_true, Bool.or_eq_true,
        List.any_eq_true, beq_iff_eq]
      exact ⟨Or.inr ⟨x.1, hsi, rfl⟩, ⟨(x.1, k), hk, rfl⟩⟩
    have hvgb : validGovBool (baseLane == baseLane)
        { (specGovFiber sP.baseState.sem).gov with owners := ws, threshold := T, closed := false } = true := by
      rw [hgovP]
      exact (validGovBool_iff true _).mpr hValidTarget
    simp only [hq, hne, hel, hvgb, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    rfl
  let sF := (unifiedSpec.applyLaneStep sP baseLane aComp).1
  have hrF : Reachable unifiedSpec sF := .laneStep hrP baseLane aComp (by simp [aComp, mkAct, hblenP])
  have hsF_sem : sF.baseState.sem = { sP.baseState.sem with accLog := sP.baseState.sem.accLog ++ [aComp] } := by
    have hv : specMechanisms.judge aComp.edition sP.baseState.sem
        (specLookupPolicy sP.basePolHist sP.latestPol aComp.basePt) aComp = .accept := hCompAcc
    simp only [sF, unifiedSpec, specShell, specApplyLaneStep, specStepLocal, baseLane]
    rw [hv]
  have hgovF : unifiedSpec.laneGov sF baseLane =
      { owners := ws, threshold := T, closed := false,
        silence := { enabled := false, timeout := 0 } } := by
    change (specGovFiber sF.baseState.sem).gov = _
    rw [hsF_sem]; unfold specGovFiber; rw [foldGovFiber_append]
    have hsil : (foldGovFiber sP.baseState.sem.laneId sP.baseState.sem.genesis sP.baseState.sem.accLog).gov.silence =
        { enabled := false, timeout := 0 } := congrArg GovState.silence hgovP
    simp [stepGovFiber, aComp, mkAct, hsil]
  exact ⟨sF, T, hrF, by rw [hgovF], by rw [hgovF], by rw [hgovF]; exact hValidTarget⟩

/-! ===========================================================================
    SECTION 4 — V2 HARDENED ANTI-STUB WITNESSES (`W+13 .. W+20`)
    =========================================================================== -/

private theorem spec_w13_live_verifier_revocation :
    Witness_LiveVerifierRevocationAcrossLanes unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 100
  let aHb := mkAct 1 1 0 (.person 0) .heartbeat
  let sAlt := (unifiedSpec.applyLaneStep s0 baseLane aHb).1
  let aRev := mkAct 2 2 0 (.person 0) (.revokeVerifier 0)
  let s1 := (unifiedSpec.applyLaneStep s0 baseLane aRev).1
  let auth : AuthOutcome := { person := 0, verifier := 0, basePt := 1 }
  let aProbe := mkAct 3 3 1 (.person 0) .heartbeat (some auth)
  let s1After := (unifiedSpec.applyLaneStep s1 1 aProbe).1
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 100
  have hrAlt : Reachable unifiedSpec sAlt := .laneStep hr0 baseLane aHb (by decide)
  have hr1 : Reachable unifiedSpec s1 := .laneStep hr0 baseLane aRev (by decide)
  have hr1After : Reachable unifiedSpec s1After := .laneStep hr1 1 aProbe (by decide)
  have hrep_ne : unifiedSpec.replayLane (unifiedSpec.laneActs sAlt baseLane) 1 [aProbe] (unifiedSpec.genesisCfg sAlt) ≠
      unifiedSpec.replayLane (unifiedSpec.laneActs s1 baseLane) 1 [aProbe] (unifiedSpec.genesisCfg s1) := by
    intro h
    have hbit := congrArg SpecLaneState.lastAccepted h
    have hT : (unifiedSpec.replayLane (unifiedSpec.laneActs sAlt baseLane) 1 [aProbe] (unifiedSpec.genesisCfg sAlt)).lastAccepted = true := by decide
    have hF : (unifiedSpec.replayLane (unifiedSpec.laneActs s1 baseLane) 1 [aProbe] (unifiedSpec.genesisCfg s1)).lastAccepted = false := by decide
    rw [hT, hF] at hbit; cases hbit
  refine ⟨s0, sAlt, 1, 0, aRev, aProbe, auth,
    hr0, hrAlt, by decide, by decide, rfl, by decide,
    rfl, by decide, by decide, rfl, rfl,
    by decide, by decide, by decide, by decide,
    spec_all51.law_4 s1After hr1After 1, hrep_ne⟩

private theorem spec_w14_live_delegate_base_rule :
    Witness_LiveDelegateBaseRule unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 100
  let aDel := mkAct 1 1 0 (.person 0) (.govAct (.delegateBaseRule 1 (.person 5)) [(0, some (mkSig 100))])
  let aUpd := mkAct 2 2 1 (.person 5) (.govAct (.updateBaseRules 1 7 [.constNat 1, .emit, .halt] false) [])
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 100
  refine ⟨s0, aDel, aUpd, 1, .person 5, [(0, some (mkSig 100))], 7, [.constNat 1, .emit, .halt],
    hr0, rfl, by decide, rfl, rfl, by decide, by decide⟩

private def w15_pBase : PermId := mkPermId 0 1
private def w15_pReact : PermId := mkPermId 0 2
private def w15_rel : ReleaseSpec :=
  { releaseId := 1, grantor := 0, srcPart := 1, dstPart := none,
    toNetwork := true, fromPerm := w15_pBase }
private def w15_prog : VMProg := [.constNat 1, .constNat 1, .readFact, .hash, .emit, .halt]
private def w15_aBase : StampedAct := mkAct 1 1 0 (.person 0) (.grantPerm {
  permId := w15_pBase, giver := .person 0, holder := .person 1,
  part := 1, rights := [.see, .write], kind := .give, fromPerm := none })
private def w15_aReactP : StampedAct := mkAct 2 2 1 (.person 1) (.grantPerm {
  permId := w15_pReact, giver := .person 1, holder := .reaction 1,
  part := 1, rights := [.see, .write], kind := .borrow, fromPerm := some w15_pBase })
private def w15_aRel : StampedAct := mkAct 3 3 2 (.person 0) (.grantRelease w15_rel)
private def w15_aInst : StampedAct := mkAct 4 4 3 (.person 0) (.installCode .storedReaction 1 1 w15_prog (some w15_pReact))
private def w15_aWriteA : StampedAct := mkAct 5 5 4 (.person 0) (.writeFact 1 1 1 (.value (.nat 1)) none)
private def w15_aWriteB : StampedAct := mkAct 6 5 4 (.person 0) (.writeFact 1 1 1 (.value (.nat 2)) none)
private def w15_trig : StampedAct := mkAct 7 6 5 (.person 0) (.writeFact 1 2 2 (.value (.nat 0)) none)

private def w15_s0 : unifiedSpec.State := unifiedSpec.deploy 0 1
private def w15_s1 : unifiedSpec.State := (unifiedSpec.applyLaneStep w15_s0 0 w15_aBase).1
private def w15_s2 : unifiedSpec.State := (unifiedSpec.applyLaneStep w15_s1 0 w15_aReactP).1
private def w15_s3 : unifiedSpec.State := (unifiedSpec.applyLaneStep w15_s2 0 w15_aRel).1
private def w15_s4 : unifiedSpec.State := (unifiedSpec.applyLaneStep w15_s3 0 w15_aInst).1
private def w15_sA : unifiedSpec.State := (unifiedSpec.applyLaneStep w15_s4 0 w15_aWriteA).1
private def w15_sB : unifiedSpec.State := (unifiedSpec.applyLaneStep w15_s4 0 w15_aWriteB).1
private def w15_resA := unifiedSpec.stepReaction w15_sA 0 1 w15_trig
private def w15_resB := unifiedSpec.stepReaction w15_sB 0 1 w15_trig
private def w15_dA : Digest := hashBytesImpl (valToBytes (.nat 1))
private def w15_dB : Digest := hashBytesImpl (valToBytes (.nat 2))
private def w15_emA : StampedAct := {
  actId := 10006, time := 6, edition := 1, basePt := 5,
  cause := some { triggerActId := 7, reactionId := 1, depth := 1 },
  raw := { sender := .reaction 1, auth := none, usedPerm := some w15_pReact,
           payload := .callOutIntent 1 w15_dA, basedOn := some 7, versionParts := [1],
           actSteps := 1, actBytes := 1, sig := none } }
private def w15_emB : StampedAct := {
  actId := 10006, time := 6, edition := 1, basePt := 5,
  cause := some { triggerActId := 7, reactionId := 1, depth := 1 },
  raw := { sender := .reaction 1, auth := none, usedPerm := some w15_pReact,
           payload := .callOutIntent 1 w15_dB, basedOn := some 7, versionParts := [1],
           actSteps := 1, actBytes := 1, sig := none } }
private def w15_rdA : ObservableRead := { rows := [(1, 1, .value (.nat 1))], basedOns := [(5, none)], indexStale := [] }
private def w15_rdB : ObservableRead := { rows := [(1, 1, .value (.nat 2))], basedOns := [(6, none)], indexStale := [] }

private theorem w15_hr4 : Reachable unifiedSpec w15_s4 := by
  have hr0 : Reachable unifiedSpec w15_s0 := .deploy 0 1
  have hr1 : Reachable unifiedSpec w15_s1 := .laneStep hr0 0 w15_aBase (by decide)
  have hr2 : Reachable unifiedSpec w15_s2 := .laneStep hr1 0 w15_aReactP (by decide)
  have hr3 : Reachable unifiedSpec w15_s3 := .laneStep hr2 0 w15_aRel (by decide)
  exact .laneStep hr3 0 w15_aInst (by decide)

private theorem w15_sideA :
    Reachable unifiedSpec w15_sA ∧
    unifiedSpec.readPart w15_sA (.person 0) 0 1 none = some w15_rdA ∧
    w15_rel ∈ unifiedSpec.activeReleases w15_sA ∧
    unifiedSpec.canSee w15_sA (.person 0) 0 1 = true ∧
    unifiedSpec.hasPerm w15_sA w15_pBase = true ∧
    unifiedSpec.stepReaction w15_sA 0 1 w15_trig = (w15_resA.1, some w15_emA) ∧
    hasAcceptedIntent unifiedSpec w15_resA.1 0 w15_emA.actId := by
  have hrA : Reachable unifiedSpec w15_sA := .laneStep w15_hr4 0 w15_aWriteA (by decide)
  have hrelA : w15_rel ∈ unifiedSpec.activeReleases w15_sA := by
    have h : unifiedSpec.activeReleases w15_sA = [w15_rel] := by decide
    rw [h]; exact List.mem_cons_self ..
  have hsrA : unifiedSpec.stepReaction w15_sA 0 1 w15_trig = (w15_resA.1, some w15_emA) :=
    Prod.ext rfl (by decide)
  have hintA : hasAcceptedIntent unifiedSpec w15_resA.1 0 w15_emA.actId := by
    have h : (unifiedSpec.laneLog w15_resA.1 0).any
        (fun e => e.act.actId == w15_emA.actId && e.verdict.isAccept &&
          (match e.act.raw.payload with | .callOutIntent _ _ => true | _ => false)) = true := by
      decide
    obtain ⟨e, hm, hb⟩ := List.any_eq_true.mp h
    simp only [Bool.and_eq_true, beq_iff_eq] at hb
    refine ⟨e, hm, hb.1.1, ?_, ?_⟩
    · cases hv : e.verdict with
      | accept => rfl
      | refuse _ => simp [hv, Verdict.isAccept] at hb
    · cases hp : e.act.raw.payload <;> simp [hp] at hb ⊢
  exact ⟨hrA, by decide, hrelA, by decide, by decide, hsrA, hintA⟩

private theorem w15_sideB :
    Reachable unifiedSpec w15_sB ∧
    unifiedSpec.readPart w15_sB (.person 0) 0 1 none = some w15_rdB ∧
    w15_rel ∈ unifiedSpec.activeReleases w15_sB ∧
    unifiedSpec.canSee w15_sB (.person 0) 0 1 = true ∧
    unifiedSpec.hasPerm w15_sB w15_pBase = true ∧
    unifiedSpec.stepReaction w15_sB 0 1 w15_trig = (w15_resB.1, some w15_emB) ∧
    hasAcceptedIntent unifiedSpec w15_resB.1 0 w15_emB.actId := by
  have hrB : Reachable unifiedSpec w15_sB := .laneStep w15_hr4 0 w15_aWriteB (by decide)
  have hrelB : w15_rel ∈ unifiedSpec.activeReleases w15_sB := by
    have h : unifiedSpec.activeReleases w15_sB = [w15_rel] := by decide
    rw [h]; exact List.mem_cons_self ..
  have hsrB : unifiedSpec.stepReaction w15_sB 0 1 w15_trig = (w15_resB.1, some w15_emB) :=
    Prod.ext rfl (by decide)
  have hintB : hasAcceptedIntent unifiedSpec w15_resB.1 0 w15_emB.actId := by
    have h : (unifiedSpec.laneLog w15_resB.1 0).any
        (fun e => e.act.actId == w15_emB.actId && e.verdict.isAccept &&
          (match e.act.raw.payload with | .callOutIntent _ _ => true | _ => false)) = true := by
      decide
    obtain ⟨e, hm, hb⟩ := List.any_eq_true.mp h
    simp only [Bool.and_eq_true, beq_iff_eq] at hb
    refine ⟨e, hm, hb.1.1, ?_, ?_⟩
    · cases hv : e.verdict with
      | accept => rfl
      | refuse _ => simp [hv, Verdict.isAccept] at hb
    · cases hp : e.act.raw.payload <;> simp [hp] at hb ⊢
  exact ⟨hrB, by decide, hrelB, by decide, by decide, hsrB, hintB⟩

private theorem spec_w15_vm_reaction_reads_fact_and_callout :
    Witness_VMReactionReadsFactAndCallOut unifiedSpec := by
  obtain ⟨hrA, hrdA, hrelA, hseeA, hpermA, hsrA, hintA⟩ := w15_sideA
  obtain ⟨hrB, hrdB, hrelB, hseeB, hpermB, hsrB, hintB⟩ := w15_sideB
  exact ⟨w15_sA, w15_sB, 0, 1, w15_trig, 1, 1, 1, .nat 1, .nat 2, w15_rdA, w15_rdB,
    w15_resA.1, w15_resB.1, w15_emA, w15_emB, w15_dA, w15_dB, w15_rel, .person 0,
    hrA, hrB, by decide, rfl, hrdA, List.mem_cons_self .., hrdB, List.mem_cons_self ..,
    hrelA, hrelB, rfl, rfl,
    hseeA, hpermA, hseeB, hpermB,
    hsrA, hsrB, rfl, rfl, by decide, hintA, hintB⟩

private theorem spec_w16_silence_project_5511 :
    Witness_SilenceProject5511 unifiedSpec := by
  let sDep := unifiedSpec.deploy 0 1
  let aS1 := mkAct 1 1 0 (.person 0) (.signInRecord 1 0)
  let s1 := (unifiedSpec.applyLaneStep sDep baseLane aS1).1
  let aK1 := mkAct 2 2 1 (.person 0) (.registerKey 1 2)
  let s2 := (unifiedSpec.applyLaneStep s1 baseLane aK1).1
  let aS2 := mkAct 3 3 2 (.person 0) (.signInRecord 2 0)
  let s3 := (unifiedSpec.applyLaneStep s2 baseLane aS2).1
  let aK2 := mkAct 4 4 3 (.person 0) (.registerKey 2 3)
  let s4 := (unifiedSpec.applyLaneStep s3 baseLane aK2).1
  let aS3 := mkAct 5 5 4 (.person 0) (.signInRecord 3 0)
  let s5 := (unifiedSpec.applyLaneStep s4 baseLane aS3).1
  let aK3 := mkAct 6 6 5 (.person 0) (.registerKey 3 4)
  let s6 := (unifiedSpec.applyLaneStep s5 baseLane aK3).1
  let aSil := mkAct 7 7 6 (.person 0) (.govAct (.setSilence { enabled := true, timeout := 1 }) [(0, some (mkSig 1))])
  let s7 := (unifiedSpec.applyLaneStep s6 baseLane aSil).1
  let aComp := mkAct 8 8 7 (.person 0) (.govAct (.compound [(0, 5), (1, 5), (2, 1), (3, 1)] 6 false) [(0, some (mkSig 1))])
  let s0 := (unifiedSpec.applyLaneStep s7 baseLane aComp).1
  let aChal := mkAct 9 10 8 (.person 0) (.govAct (.challengeSilent 1) [])
  let sChal := (unifiedSpec.applyLaneStep s0 baseLane aChal).1
  let aRem := mkAct 10 12 9 (.person 0) (.govAct (.removeSilent 1 2) [])
  let sAfter := (unifiedSpec.applyLaneStep sChal baseLane aRem).1
  have hrDep : Reachable unifiedSpec sDep := .deploy 0 1
  have hr1 : Reachable unifiedSpec s1 := .laneStep hrDep baseLane aS1 (by decide)
  have hr2 : Reachable unifiedSpec s2 := .laneStep hr1 baseLane aK1 (by decide)
  have hr3 : Reachable unifiedSpec s3 := .laneStep hr2 baseLane aS2 (by decide)
  have hr4 : Reachable unifiedSpec s4 := .laneStep hr3 baseLane aK2 (by decide)
  have hr5 : Reachable unifiedSpec s5 := .laneStep hr4 baseLane aS3 (by decide)
  have hr6 : Reachable unifiedSpec s6 := .laneStep hr5 baseLane aK3 (by decide)
  have hr7 : Reachable unifiedSpec s7 := .laneStep hr6 baseLane aSil (by decide)
  have hr0 : Reachable unifiedSpec s0 := .laneStep hr7 baseLane aComp (by decide)
  have hrChal : Reachable unifiedSpec sChal := .laneStep hr0 baseLane aChal (by decide)
  have hrAfter : Reachable unifiedSpec sAfter := .laneStep hrChal baseLane aRem (by decide)
  have hvChal : (unifiedSpec.applyLaneStep s0 baseLane aChal).2.1 = .accept := by decide
  have hvRem : (unifiedSpec.applyLaneStep sChal baseLane aRem).2.1 = .accept := by decide
  refine ⟨s0, sChal, sAfter, 0, 1, 2, 3, aChal, aRem, [], 2, [],
    hr0, hrChal,
    by decide, by decide, by decide, by decide, by decide, by decide,
    by decide, by decide, by decide,
    rfl, Prod.ext rfl (Prod.ext hvChal rfl), by decide, rfl,
    Prod.ext rfl (Prod.ext hvRem rfl), by decide,
    spec_all51.law_18 sAfter hrAfter baseLane (by decide)⟩

private theorem spec_w17_non_base_multi_owner :
    Witness_NonBaseMultiOwner unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 100
  let aSign1 := mkAct 1 1 0 (.person 0) (.signInRecord 1 0)
  let s1 := (unifiedSpec.applyLaneStep s0 baseLane aSign1).1
  let aAdd := mkAct 2 2 1 (.person 0) (.govAct (.compound [(0, 1), (1, 1)] 2 false) [(0, none)])
  let s2 := (unifiedSpec.applyLaneStep s1 1 aAdd).1
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 100
  have hr1 : Reachable unifiedSpec s1 := .laneStep hr0 baseLane aSign1 (by decide)
  have hr2 : Reachable unifiedSpec s2 := .laneStep hr1 1 aAdd (by decide)
  have hmem : (1, 1) ∈ (unifiedSpec.laneGov s2 1).owners := by
    have h : (unifiedSpec.laneGov s2 1).owners = [(0, 1), (1, 1)] := by decide
    rw [h]; simp
  refine ⟨s2, 1, 1, 1, hr2, by decide, by decide, hmem, by decide,
    spec_all51.law_18 s2 hr2 1 (by decide)⟩

private theorem spec_w18_blob_ref_pop_and_digest_row :
    Witness_BlobRefPoPAndDigestRow unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 100
  let aGood := mkAct 1 1 0 (.person 0) (.putBlobRef 1 10 20 777 777)
  let aBad  := mkAct 2 2 0 (.person 0) (.putBlobRef 1 10 20 777 888)
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 100
  let rd : ObservableRead := {
    rows := [(10, 20, .value (.digest 777))], basedOns := [(1, none)], indexStale := [] }
  have hrd : unifiedSpec.readPart (unifiedSpec.applyLaneStep s0 1 aGood).1 (.person 0) 1 1 none = some rd := by
    decide
  exact ⟨s0, 1, 1, 10, 20, 777, 888, .person 0, aGood, aBad, rd,
    hr0, by decide, by decide, by decide, rfl, rfl, rfl, rfl,
    by decide, hrd, List.mem_cons_self .., by decide⟩

private theorem spec_w19_base_global_rule_refuses_non_base :
    Witness_BaseGlobalRuleRefusesNonBaseWrite unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 100
  let aHb := mkAct 1 1 0 (.person 0) .heartbeat
  let sAlt := (unifiedSpec.applyLaneStep s0 baseLane aHb).1
  let badProg : VMProg := [.constNat 0, .emit, .halt]
  let aRule := mkAct 2 2 0 (.person 0) (.govAct (.updateBaseRules policyPart 1 badProg false) [(0, some (mkSig 100))])
  let s1 := (unifiedSpec.applyLaneStep s0 baseLane aRule).1
  let aWrite := mkAct 3 3 1 (.person 0) (.writeFact 1 1 1 (.value (.nat 5)) none)
  let s2 := (unifiedSpec.applyLaneStep s1 1 aWrite).1
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 100
  have hrAlt : Reachable unifiedSpec sAlt := .laneStep hr0 baseLane aHb (by decide)
  have hr1 : Reachable unifiedSpec s1 := .laneStep hr0 baseLane aRule (by decide)
  have hr2 : Reachable unifiedSpec s2 := .laneStep hr1 1 aWrite (by decide)
  have hrep_ne : unifiedSpec.replayLane (unifiedSpec.laneActs sAlt baseLane) 1 [aWrite] (unifiedSpec.genesisCfg sAlt) ≠
      unifiedSpec.replayLane (unifiedSpec.laneActs s1 baseLane) 1 [aWrite] (unifiedSpec.genesisCfg s1) := by
    intro h
    have hbit := congrArg SpecLaneState.lastAccepted h
    have hT : (unifiedSpec.replayLane (unifiedSpec.laneActs sAlt baseLane) 1 [aWrite] (unifiedSpec.genesisCfg sAlt)).lastAccepted = true := by decide
    have hF : (unifiedSpec.replayLane (unifiedSpec.laneActs s1 baseLane) 1 [aWrite] (unifiedSpec.genesisCfg s1)).lastAccepted = false := by decide
    rw [hT, hF] at hbit; cases hbit
  refine ⟨s0, sAlt, 1, 1, aRule, aWrite, 1, badProg, [(0, some (mkSig 100))],
    hr0, hrAlt, by decide, rfl, by decide, rfl, by decide,
    rfl, by decide, by decide, by decide, by decide,
    spec_all51.law_4 s2 hr2 1, hrep_ne⟩

private theorem spec_w20_opt_in_sig_lane_enforced :
    Witness_OptInSigLaneEnforced unifiedSpec := by
  let s0 := unifiedSpec.deploy 0 100
  let aOpt := mkAct 1 1 0 (.person 0) (.govAct (.setOptInSig 1 true) [(0, some (mkSig 100))])
  let aUnsig := mkAct 2 2 1 (.person 0) (.govAct (.changeT 1) [(0, none)])
  let aSig   := mkAct 3 3 1 (.person 0) (.govAct (.changeT 1) [(0, some (mkSig 100))])
  have hr0 : Reachable unifiedSpec s0 := .deploy 0 100
  refine ⟨s0, 1, aOpt, aUnsig, aSig, .changeT 1, [(0, some (mkSig 100))], 0, mkSig 100,
    hr0, by decide, by decide, rfl, by decide, by decide, rfl, rfl, rfl, rfl,
    by decide, by decide, by decide⟩

/-- Complete Positive Realizability Suite (`W+1..W+20`) on `unifiedSpec`. -/
theorem spec_allWitnesses : AllWitnesses unifiedSpec where
  w_genesis_to_3_weighted                 := spec_w1_genesis_to_3
  w_multikey_one_voice                    := spec_w2_multikey_one_voice
  w_silence_recovery                      := spec_w3_silence_recovery
  w_give_survives_borrow_cascades         := spec_w4_give_survives_borrow_cascades
  w_three_state_layer_hop                 := spec_w5_three_state_layer_hop
  w_replaces_ok_and_stale                 := spec_w6_replaces_ok_and_stale
  w_stored_rule_refuse                    := spec_w7_stored_rule_refuse
  w_stale_index_isolation                 := spec_w8_stale_index_isolation
  w_reaction_dedup_and_ifc_release        := spec_w9_reaction_dedup_and_ifc_release
  w_blob_isolation_and_replay             := spec_w10_blob_isolation_and_replay
  w_email_erase_and_replay                := spec_w11_email_erase_and_replay
  w_parametric_weighted_gov               := spec_w12_parametric_weighted_gov
  w_live_verifier_revocation_across_lanes := spec_w13_live_verifier_revocation
  w_live_delegate_base_rule               := spec_w14_live_delegate_base_rule
  w_vm_reaction_reads_fact_and_callout    := spec_w15_vm_reaction_reads_fact_and_callout
  w_silence_project_5511                  := spec_w16_silence_project_5511
  w_non_base_multi_owner                  := spec_w17_non_base_multi_owner
  w_blob_ref_pop_and_digest_row           := spec_w18_blob_ref_pop_and_digest_row
  w_base_global_rule_refuses_non_base     := spec_w19_base_global_rule_refuses_non_base
  w_opt_in_sig_lane_enforced              := spec_w20_opt_in_sig_lane_enforced

/-! ===========================================================================
    SECTION 5 — V2-VALIDATED REFUSAL NECESSITY & IRREDUCIBILITY CERTIFICATES
    =========================================================================== -/

/-- Surgical single-branch relaxation of refusal code `code` on `specMechanisms`. -/
def relaxSpecCode (code : Nat) : SpecParams :=
  { specMechanisms with
    judge := fun ed sem bp a =>
      match specMechanisms.judge ed sem bp a with
      | .refuse c => if c == code then .accept else .refuse c
      | .accept   => .accept }

/-- Surgical single-branch relaxation of refusal code `code` on `engineMechanisms`. -/
def relaxEngineCode (code : Nat) : EngineParams :=
  { engineMechanisms with
    judge := fun ed sem bp a =>
      match engineMechanisms.judge ed sem bp a with
      | .refuse c => if c == code then .accept else .refuse c
      | .accept   => .accept }

/-! ### Genuine Refusal Necessity Proofs (24 Distinct Courtroom-Forced Refusal Codes!) -/

-- Code 1: maxActSteps ceiling → Law 49
private theorem rcert_code1 : ¬ Law_49 (specShell (relaxSpecCode 1)) := by
  intro h
  let S := specShell (relaxSpecCode 1)
  let a : StampedAct := { mkAct 1 1 0 (.person 0) .heartbeat with
    raw := { (mkAct 1 1 0 (.person 0) .heartbeat).raw with actSteps := 1001 } }
  have href := h (S.deploy 0 100) (.deploy 0 100) 0 a (Or.inl (by decide))
  have hacc : (S.applyLaneStep (S.deploy 0 100) 0 a).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 2: maxActBytes ceiling → Law 49
private theorem rcert_code2 : ¬ Law_49 (specShell (relaxSpecCode 2)) := by
  intro h
  let S := specShell (relaxSpecCode 2)
  let a : StampedAct := { mkAct 1 1 0 (.person 0) .heartbeat with
    raw := { (mkAct 1 1 0 (.person 0) .heartbeat).raw with actBytes := 65537 } }
  have href := h (S.deploy 0 100) (.deploy 0 100) 0 a (Or.inr (by decide))
  have hacc : (S.applyLaneStep (S.deploy 0 100) 0 a).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 3: maxCauseDepth ceiling → Law 44
private theorem rcert_code3 : ¬ Law_44 (specShell (relaxSpecCode 3)) := by
  intro h
  let S := specShell (relaxSpecCode 3)
  let c : CauseStamp := { triggerActId := 1, reactionId := 1, depth := 9 }
  let a : StampedAct := { mkAct 1 1 0 (.reaction 1) .heartbeat with cause := some c }
  have href := h.2.1 (S.deploy 0 100) (.deploy 0 100) 0 a c rfl (by decide)
  have hacc : (S.applyLaneStep (S.deploy 0 100) 0 a).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 4: person act with cause stamp → Law 42
private theorem rcert_code4 : ¬ Law_42 (specShell (relaxSpecCode 4)) := by
  intro h
  let S := specShell (relaxSpecCode 4)
  let c : CauseStamp := { triggerActId := 1, reactionId := 1, depth := 1 }
  let a : StampedAct := { mkAct 1 1 0 (.person 0) .heartbeat with cause := some c }
  have hnone := h.2.1 (S.deploy 0 100) (.deploy 0 100) 0 a 0 rfl (by decide)
  cases hnone

-- Code 5: inactive verifier auth → Law 30
private theorem rcert_code5 : ¬ Law_30 (specShell (relaxSpecCode 5)) := by
  intro h
  let S := specShell (relaxSpecCode 5)
  let auth : AuthOutcome := { person := 0, verifier := 99, basePt := 0 }
  let a := mkAct 1 1 0 (.person 0) .heartbeat (some auth)
  have href := h (S.deploy 0 100) (.deploy 0 100) 0 a auth rfl (by decide)
  have hacc : (S.applyLaneStep (S.deploy 0 100) 0 a).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 10: quorum check on governance acts → Law 17
private theorem rcert_code10 : ¬ Law_17 (specShell (relaxSpecCode 10)) := by
  intro h
  let S := specShell (relaxSpecCode 10)
  change Law_17 S at h
  let a := mkAct 1 1 0 (.person 0) (.govAct (.changeT 1) [])
  have hge := h (S.deploy 0 100) (.deploy 0 100) 0 a (.changeT 1) [] rfl rfl (by decide)
  have hlt : voiceWeight (S.laneGov (S.deploy 0 100) 0) (([] : List (PersonId × Option Sig)).map Prod.fst) < (S.laneGov (S.deploy 0 100) 0).threshold := by decide
  omega

-- Code 12: owner eligibility check → Law 16
private theorem rcert_code12 : ¬ Law_16 (specShell (relaxSpecCode 12)) := by
  intro h
  let S := specShell (relaxSpecCode 12)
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
private theorem rcert_code13 : ¬ Law_18 (specShell (relaxSpecCode 13)) := by
  intro h
  let S := specShell (relaxSpecCode 13)
  change Law_18 S at h
  let a := mkAct 1 1 0 (.person 0) (.govAct (.changeT 0) [(0, some (mkSig 100))])
  let s1 := (S.applyLaneStep (S.deploy 0 100) 0 a).1
  have hr1 : Reachable S s1 := .laneStep (.deploy 0 100) 0 a (by decide)
  have hv := h s1 hr1 0 (by decide)
  have h0 : (S.laneGov s1 0).threshold = 0 := by decide
  have hge1 := hv.2.2.1
  omega

-- Code 17: silence disabled check on removeSilent → Law 21
private theorem rcert_code17 : ¬ Law_21 (specShell (relaxSpecCode 17)) := by
  intro h
  let S := specShell (relaxSpecCode 17)
  let a := mkAct 1 1 0 (.person 0) (.govAct (.removeSilent 0 1) [])
  have ⟨hen, _⟩ := h.2.2 (S.deploy 0 100) (.deploy 0 100) 0 a 0 1 [] rfl (by decide)
  have hdis : (S.laneGov (S.deploy 0 100) 0).silence.enabled = false := by decide
  rw [hdis] at hen; cases hen

-- Code 19: non-base updateBaseRules → Law 10
private theorem rcert_code19 : ¬ Law_10 (specShell (relaxSpecCode 19)) := by
  intro h
  let S := specShell (relaxSpecCode 19)
  let a := mkAct 1 1 0 (.person 0) (.govAct (.updateBaseRules 0 1 [] true) [(0, none)])
  have href := (h (S.deploy 0 100) (.deploy 0 100) 1 a 0 1 [] [(0, none)] rfl).1 (by decide)
  have hacc : (S.applyLaneStep (S.deploy 0 100) 1 a).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 20: widening base rules without wideningAllowed → Law 10
private theorem rcert_code20 : ¬ Law_10 (specShell (relaxSpecCode 20)) := by
  intro h
  let S := specShell (relaxSpecCode 20)
  let a := mkAct 1 1 0 (.person 0) (.govAct (.updateBaseRules 0 1 [] true) [(0, some (mkSig 100))])
  have href := (h (S.deploy 0 100) (.deploy 0 100) 0 a 0 1 [] [(0, some (mkSig 100))] rfl).2 rfl (by decide)
  have hacc : (S.applyLaneStep (S.deploy 0 100) 0 a).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 21: unauthenticated updateBaseRules → Law 22
private theorem rcert_code21 : ¬ Law_22 (specShell (relaxSpecCode 21)) := by
  intro h
  let S := specShell (relaxSpecCode 21)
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
private theorem rcert_code33 : ¬ Law_23 (specShell (relaxSpecCode 33)) := by
  intro h
  let S := specShell (relaxSpecCode 33)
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
private theorem rcert_code34 : ¬ Law_24 (specShell (relaxSpecCode 34)) := by
  intro h
  let S := specShell (relaxSpecCode 34)
  let spec : GrantSpec := {
    permId := mkPermId 1 1, giver := .person 0, holder := .person 2,
    part := 1, rights := [.see], kind := .give, fromPerm := none }
  let a := mkAct 1 1 0 (.person 9) (.grantPerm spec)
  have ⟨heq, _⟩ := h (S.deploy 0 100) (.deploy 0 100) 1 a spec rfl (by decide)
  cases heq

-- Code 36: giver does not hold granted rights → Law 24
private theorem rcert_code36 : ¬ Law_24 (specShell (relaxSpecCode 36)) := by
  intro h
  let S := specShell (relaxSpecCode 36)
  let spec : GrantSpec := {
    permId := mkPermId 1 1, giver := .person 9, holder := .person 2,
    part := 1, rights := [.see], kind := .give, fromPerm := none }
  let a := mkAct 1 1 0 (.person 9) (.grantPerm spec)
  have ⟨_, hholds⟩ := h (S.deploy 0 100) (.deploy 0 100) 1 a spec rfl (by decide)
  have hsee := hholds .see (List.mem_cons_self ..)
  have hno : S.canSee (S.deploy 0 100) (.person 9) 1 1 = false := by decide
  rw [hno] at hsee; cases hsee

-- Code 37: give to non-person → Law 25
private theorem rcert_code37 : ¬ Law_25 (specShell (relaxSpecCode 37)) := by
  intro h
  let S := specShell (relaxSpecCode 37)
  let spec : GrantSpec := {
    permId := mkPermId 1 1, giver := .person 0, holder := .agent 5,
    part := 1, rights := [.see], kind := .give, fromPerm := none }
  let a := mkAct 1 1 0 (.person 0) (.grantPerm spec)
  have href := h.1 (S.deploy 0 100) (.deploy 0 100) 1 a spec rfl rfl rfl
  have hacc : (S.applyLaneStep (S.deploy 0 100) 1 a).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 39: borrow-to-give laundering → Law 25
private theorem rcert_code39 : ¬ Law_25 (specShell (relaxSpecCode 39)) := by
  intro h
  let S := specShell (relaxSpecCode 39)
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
private theorem rcert_code40 : ¬ Law_25 (specShell (relaxSpecCode 40)) := by
  intro h
  let S := specShell (relaxSpecCode 40)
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
private theorem rcert_code41 : ¬ Law_25 (specShell (relaxSpecCode 41)) := by
  intro h
  let S := specShell (relaxSpecCode 41)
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
private theorem rcert_code44 : ¬ Law_25 (specShell (relaxSpecCode 44)) := by
  intro h
  let S := specShell (relaxSpecCode 44)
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
private theorem rcert_code50 : ¬ Law_20 (specShell (relaxSpecCode 50)) := by
  intro h
  let S := specShell (relaxSpecCode 50)
  let aClose := mkAct 1 1 0 (.person 0) (.govAct .closeLane [(0, none)])
  let s1 := (S.applyLaneStep (S.deploy 0 100) 1 aClose).1
  have hr1 : Reachable S s1 := .laneStep (.deploy 0 100) 1 aClose (by decide)
  let aW := mkAct 2 2 0 (.person 0) (.writeFact 1 1 1 (.value (.nat 1)) none)
  have href := (h.2 s1 hr1 1 (by decide)).1 aW 1 rfl
  have hacc : (S.applyLaneStep s1 1 aW).2.1.isAccept = true := by decide
  rw [hacc] at href; cases href

-- Code 53: write-only `:replaces` oracle → Law 39
private theorem rcert_code53 : ¬ Law_39 (specShell (relaxSpecCode 53)) := by
  intro h
  let S := specShell (relaxSpecCode 53)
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
private theorem rcert_code73 : ¬ Law_50 (specShell (relaxSpecCode 73)) := by
  intro h
  let S := specShell (relaxSpecCode 73)
  change Law_50 S at h
  let a := mkAct 1 1 0 (.person 0) (.setLimits defaultCapLimits [])
  have ⟨hq, _⟩ := h.1 (S.deploy 0 100) (.deploy 0 100) 0 a defaultCapLimits [] rfl (by decide)
  have hlt : voiceWeight (S.laneGov (S.deploy 0 100) 0) (([] : List (PersonId × Option Sig)).map Prod.fst) <
      (S.laneGov (S.deploy 0 100) 0).threshold := by decide
  omega

-- Code 74: setLimits exceeding base cap → Law 50
private theorem rcert_code74 : ¬ Law_50 (specShell (relaxSpecCode 74)) := by
  intro h
  let S := specShell (relaxSpecCode 74)
  change Law_50 S at h
  let bigLim : LaneLimits := { defaultCapLimits with maxOpsPerAct := 999999 }
  let a := mkAct 1 1 0 (.person 0) (.setLimits bigLim [(0, some (mkSig 100))])
  have ⟨_, hle⟩ := h.1 (S.deploy 0 100) (.deploy 0 100) 0 a bigLim [(0, some (mkSig 100))] rfl (by decide)
  have hgt : bigLim.maxOpsPerAct > (S.basePolicyAt (S.deploy 0 100) a.basePt).capLimits.maxOpsPerAct := by decide
  have := hle.1; omega

-- Code 81: callOutResult without prior accepted callOutIntent → Law 15
private theorem rcert_code81 : ¬ Law_15 (specShell (relaxSpecCode 81)) := by
  intro h
  let S := specShell (relaxSpecCode 81)
  let a := mkAct 1 1 0 (.person 0) (.callOutResult 1 777 (.nat 1))
  have ⟨e, hm, _⟩ := h (S.deploy 0 100) (.deploy 0 100) 1 a 1 777 (.nat 1) rfl (by decide)
  have hnil : S.laneLog (S.deploy 0 100) 1 = [] := by decide
  rw [hnil] at hm; cases hm

/-- V2-validated Refusal Necessity Certificates for `unifiedSpec` (25 distinct codes!). -/
def specRefusalCerts : List RefusalCert := [
  { branchName := "code01_maxActSteps",     violatedLaw := ⟨48, by omega⟩, statement := ¬ Law_49 (specShell (relaxSpecCode 1)),  proof := rcert_code1 },
  { branchName := "code02_maxActBytes",     violatedLaw := ⟨48, by omega⟩, statement := ¬ Law_49 (specShell (relaxSpecCode 2)),  proof := rcert_code2 },
  { branchName := "code03_maxCauseDepth",   violatedLaw := ⟨43, by omega⟩, statement := ¬ Law_44 (specShell (relaxSpecCode 3)),  proof := rcert_code3 },
  { branchName := "code04_personCause",     violatedLaw := ⟨41, by omega⟩, statement := ¬ Law_42 (specShell (relaxSpecCode 4)),  proof := rcert_code4 },
  { branchName := "code05_inactiveVer",     violatedLaw := ⟨29, by omega⟩, statement := ¬ Law_30 (specShell (relaxSpecCode 5)),  proof := rcert_code5 },
  { branchName := "code10_govQuorum",       violatedLaw := ⟨16, by omega⟩, statement := ¬ Law_17 (specShell (relaxSpecCode 10)), proof := rcert_code10 },
  { branchName := "code12_ownerEligible",   violatedLaw := ⟨15, by omega⟩, statement := ¬ Law_16 (specShell (relaxSpecCode 12)), proof := rcert_code12 },
  { branchName := "code13_validGov",        violatedLaw := ⟨17, by omega⟩, statement := ¬ Law_18 (specShell (relaxSpecCode 13)), proof := rcert_code13 },
  { branchName := "code17_silenceDisabled", violatedLaw := ⟨20, by omega⟩, statement := ¬ Law_21 (specShell (relaxSpecCode 17)), proof := rcert_code17 },
  { branchName := "code19_nonBaseRule",     violatedLaw := ⟨9,  by omega⟩, statement := ¬ Law_10 (specShell (relaxSpecCode 19)), proof := rcert_code19 },
  { branchName := "code20_wideningRule",    violatedLaw := ⟨9,  by omega⟩, statement := ¬ Law_10 (specShell (relaxSpecCode 20)), proof := rcert_code20 },
  { branchName := "code21_unauthBaseRule",  violatedLaw := ⟨21, by omega⟩, statement := ¬ Law_22 (specShell (relaxSpecCode 21)), proof := rcert_code21 },
  { branchName := "code33_systemPerm",      violatedLaw := ⟨22, by omega⟩, statement := ¬ Law_23 (specShell (relaxSpecCode 33)), proof := rcert_code33 },
  { branchName := "code34_giverSender",     violatedLaw := ⟨23, by omega⟩, statement := ¬ Law_24 (specShell (relaxSpecCode 34)), proof := rcert_code34 },
  { branchName := "code36_giverRights",     violatedLaw := ⟨23, by omega⟩, statement := ¬ Law_24 (specShell (relaxSpecCode 36)), proof := rcert_code36 },
  { branchName := "code37_giveNonPerson",   violatedLaw := ⟨24, by omega⟩, statement := ¬ Law_25 (specShell (relaxSpecCode 37)), proof := rcert_code37 },
  { branchName := "code39_borrowToGive",    violatedLaw := ⟨24, by omega⟩, statement := ¬ Law_25 (specShell (relaxSpecCode 39)), proof := rcert_code39 },
  { branchName := "code40_borrowNoParent",  violatedLaw := ⟨24, by omega⟩, statement := ¬ Law_25 (specShell (relaxSpecCode 40)), proof := rcert_code40 },
  { branchName := "code41_borrowMissingPar",violatedLaw := ⟨24, by omega⟩, statement := ¬ Law_25 (specShell (relaxSpecCode 41)), proof := rcert_code41 },
  { branchName := "code44_borrowRevokesPar",violatedLaw := ⟨24, by omega⟩, statement := ¬ Law_25 (specShell (relaxSpecCode 44)), proof := rcert_code44 },
  { branchName := "code50_closedLaneWrite", violatedLaw := ⟨19, by omega⟩, statement := ¬ Law_20 (specShell (relaxSpecCode 50)), proof := rcert_code50 },
  { branchName := "code53_writeOnlyOracle", violatedLaw := ⟨38, by omega⟩, statement := ¬ Law_39 (specShell (relaxSpecCode 53)), proof := rcert_code53 },
  { branchName := "code73_limitsQuorum",    violatedLaw := ⟨49, by omega⟩, statement := ¬ Law_50 (specShell (relaxSpecCode 73)), proof := rcert_code73 },
  { branchName := "code74_limitsCap",       violatedLaw := ⟨49, by omega⟩, statement := ¬ Law_50 (specShell (relaxSpecCode 74)), proof := rcert_code74 },
  { branchName := "code81_orphanCallResult",violatedLaw := ⟨14, by omega⟩, statement := ¬ Law_15 (specShell (relaxSpecCode 81)), proof := rcert_code81 }
]

/-! ### Genuine Architectural Irreducibility Certificates (Ablating Each of the 4 Kernels + Fiber Slice + Exterior) -/

/-- Ablate Kernel 1 (`SealedBoundary`): remove VM step metering -> breaks `Law_11`. -/
def ablateKernel1Spec : SpecParams :=
  { specMechanisms with
    runVM := fun _ _ _ sb _ _ => { ok := true, output := [], stepsUsed := sb + 1, bytesUsed := 0 } }

private theorem irred_kernel1_spec : ¬ Law_11 (specShell ablateKernel1Spec) := by
  intro h
  have hb := (h.1 1 .laneRule [] 0 0 { rows := [], basedOns := [], indexStale := [] }).1
  simp [specShell, ablateKernel1Spec] at hb

/-- Ablate Kernel 2 (`BimodalAuthority`): remove `validGovBool` gate -> breaks `Law_18`. -/
private theorem irred_kernel2_spec : ¬ Law_18 (specShell (relaxSpecCode 13)) := rcert_code13

/-- Ablate Kernel 3 (`ClearanceFibration`): remove `canSee` guard on `readPart` -> breaks `Law_37`. -/
def ablateKernel3Spec : SpecParams :=
  { specMechanisms with
    readPartOf := fun cSem _ _ pt _ => some (snapToRead (specPartFiber cSem pt).cur) }

private theorem irred_kernel3_spec : ¬ Law_37 (specShell ablateKernel3Spec) := by
  intro h
  let S := specShell ablateKernel3Spec
  have hsee := h.1 (S.deploy 0 100) (.deploy 0 100) (.person 9) 1 1 none (by decide)
  have hno : S.canSee (S.deploy 0 100) (.person 9) 1 1 = false := by decide
  rw [hno] at hsee; cases hsee

/-- Ablate Kernel 4 (`ResourceMonoid`): collapse `partyCount` across parts -> breaks `Law_43`. -/
def ablateKernel4Spec : SpecParams :=
  { specMechanisms with
    partyCountOf := fun sem u _ => lookupCount (specPartFiber sem 1).partyCounts u }

private theorem irred_kernel4_spec : ¬ Law_43 (specShell ablateKernel4Spec) := by
  intro h
  let S := specShell ablateKernel4Spec
  let a := mkAct 1 1 0 (.person 0) (.writeFact 1 1 1 (.value (.nat 1)) none)
  have heq := h (S.deploy 0 100) (.deploy 0 100) 1 a 1 2 (.person 0) (by decide) rfl
  have h1 : S.partyCount (S.applyLaneStep (S.deploy 0 100) 1 a).1 (.person 0) 1 2 = 1 := by decide
  have h0 : S.partyCount (S.deploy 0 100) (.person 0) 1 2 = 0 := by decide
  rw [h1, h0] at heq; cases heq

/-- Ablate Static 3-way Fiber Slice (`Refused` guard): expose refused receipts to everyone -> breaks `Law_40`. -/
def ablateRefusedSliceSpec : SpecParams :=
  { specMechanisms with
    readRefusedOf := fun _ log _ aid =>
      match (sliceRefused log).find? (fun e => e.act.actId == aid) with
      | some e => some e.receipt
      | none   => none }

private theorem irred_refusedSlice_spec : ¬ Law_40 (specShell ablateRefusedSliceSpec) := by
  intro h
  let S := specShell ablateRefusedSliceSpec
  let a := mkAct 1 1 0 (.person 9) (.writeFact 1 1 1 (.value (.nat 1)) none)
  let s1 := (S.applyLaneStep (S.deploy 0 100) 1 a).1
  have hr1 : Reachable S s1 := .laneStep (.deploy 0 100) 1 a (by decide)
  have hperm := h.1 s1 hr1 (.person 8) 1 1 (mkReceipt a (.refuse 51)) (by decide)
  rcases hperm with hsend | hown
  · cases hsend
  · have hno : partyIsOwner (S.laneGov s1 1) (.person 8) = false := by decide
    rw [hno] at hown; cases hown

/-- Ablate Exterior (`BlobStore` read guard): serve blobs without `canSee` -> breaks `Law_46`. -/
def ablateBlobGuardSpec : SpecParams :=
  { specMechanisms with guardBlobRead := fun _ _ _ bOpt => bOpt }

private theorem irred_blobGuard_spec : ¬ Law_46 (specShell ablateBlobGuardSpec) := by
  intro h
  let S := specShell ablateBlobGuardSpec
  let res := S.blobPut (S.deploy 0 100) 1 1 [42]
  have hr1 : Reachable S res.1 := .blobPut (.deploy 0 100) 1 1 [42]
  have hsee := h.2 res.1 hr1 (.person 9) 1 1 res.2 (by decide)
  have hno : S.canSee res.1 (.person 9) 1 1 = false := by decide
  rw [hno] at hsee; cases hsee

/-- V2-validated Architectural Irreducibility Certificates for `unifiedSpec` (6 structural axes). -/
def specIrredCerts : List IrredCert := [
  { mechanismName := "Kernel1_SealedBoundary",
    statement := ¬ Law_11 (specShell ablateKernel1Spec), proof := irred_kernel1_spec },
  { mechanismName := "Kernel2_BimodalAuthority",
    statement := ¬ Law_18 (specShell (relaxSpecCode 13)), proof := irred_kernel2_spec },
  { mechanismName := "Kernel3_ClearanceFibration",
    statement := ¬ Law_37 (specShell ablateKernel3Spec), proof := irred_kernel3_spec },
  { mechanismName := "Kernel4_ResourceMonoid",
    statement := ¬ Law_43 (specShell ablateKernel4Spec), proof := irred_kernel4_spec },
  { mechanismName := "FiberSlice_RefusedGuard",
    statement := ¬ Law_40 (specShell ablateRefusedSliceSpec), proof := irred_refusedSlice_spec },
  { mechanismName := "Exterior_BlobReadGuard",
    statement := ¬ Law_46 (specShell ablateBlobGuardSpec), proof := irred_blobGuard_spec }
]

end Waist1.Unified
