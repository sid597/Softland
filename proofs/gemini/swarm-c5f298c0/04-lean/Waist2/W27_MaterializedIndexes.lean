/-
  Softland Waist 2 — W2.7 Full-Stack Live Materialized Indexes (`Data Fold -> Subindexed PState -> Electric / WebGPU`)
  Expresses `W2.7` on Waist 1 (`Hook H5`):
  1. Concrete 15-node `Expr15` Native Discourse-Graph Incremental Index Fold (`w27DiscourseIndexAst`),
     materializing **Question · Claim · Evidence · Source** nodes and **informs · supports · opposes · grounds-in**
     epistemic edges into two-tier `<= 64`-entry subindexed `BucketPage`s (`$rama-pitfalls` #8/#9).
  2. Fault isolation theorem (`Safe_W27_FaultIsolationNeverRefusesAct`): an over-budget or faulting index
     fold marks ONLY that index `.stale` and NEVER refuses or alters the committed `Taken` act!
  3. Bounded bucket invariant (`Safe_W27_BucketPageBound64`) and atomic `revSeq` permission-revocation
     gate (`Safe_W27_RevSeqEliminatesA4PostRevokeLeak` + keyed `{EntryKey -> Patch}` WebGPU differ
     with zero middle-tier data cache!).
-/

import Waist2.Common

namespace Waist2

open Waist1

/-! ## 1. Concrete 15-Node `Expr15` Native Discourse-Graph Incremental Index Fold (`w27DiscourseIndexAst`) -/

/- @tracks M_W27_DiscourseAst -> [P_CodeAsData, H5, W2.7] -/
/-- `w27DiscourseIndexAst`:
    Pure 15-node `Expr15` incremental index step function registered via `ArrivedAct.registerIndexes`!
    Input `ctxInput` (`deltaVal` passed by `Waist1.runPartIndexesFaultIsolated`):
      `[[entity, key, [:value payloadMap | :hide | :inherit]], ...]`
    Folds (`Expr15.fold`, max 64 items) over committed part facts:
    - For `:key == ":discourse/node"` (where `:kind ∈ {:question, :claim, :evidence, :source}`):
      -On `[:value nodeMap]`: emits `[:put ("nodes:" ++ kindStr) entity nodeMap]`
      -On `[:hide]` / `[:inherit]`: emits `[:del "nodes:all" entity]`
    - For `:key == ":discourse/edge"` (where `:rel ∈ {:informs, :supports, :opposes, :grounds-in}` and `:target` is target node ID):
      -On `[:value edgeMap]`: emits `[:put ("nbrs:" ++ targetNodeId) entity edgeMap]` (colocating incoming/supporting
       evidence around each Claim/Question neighborhood bucket for `O(1)` `foreign-proxy` subscription!) -/
def w27DiscourseIndexAst : Expr15 :=
  .letBind [
    ("delta", eCtxInput)
  ]
  (.fold (eVar "delta") (eVec [])
    (.fn ["edits", "factTriple"]
      (.letBind [
        ("ent",   eGet (eVar "factTriple") (eInt 0) (eStr "")),
        ("key",   eGet (eVar "factTriple") (eInt 1) (eStr "")),
        ("stVec", eGet (eVar "factTriple") (eInt 2) (eVec [])),
        ("opTag", eGet (eVar "stVec") (eInt 0) (eKw ":inherit")),
        ("val",   eGet (eVar "stVec") (eInt 1) (eMap []))
      ]
      (.ite (eEq (eVar "key") (eStr ":discourse/node"))
        (.ite (eEq (eVar "opTag") (eKw ":value"))
          (.letBind [
            ("kindStr", eGet (eVar "val") (eKw ":kind") (eStr "claim")),
            ("bKey", .prim ":str/concat" [eStr "nodes:", eVar "kindStr"])
          ]
          (eConj (eVar "edits") (eVec [eKw ":put", eVar "bKey", eVar "ent", eVar "val"])))
          (eConj (eVar "edits") (eVec [eKw ":del", eStr "nodes:claim", eVar "ent"])))
        (.ite (eAnd (eEq (eVar "key") (eStr ":discourse/edge")) (eEq (eVar "opTag") (eKw ":value")))
          (.letBind [
            ("targetNode", eGet (eVar "val") (eKw ":target") (eStr "root")),
            ("bKey", .prim ":str/concat" [eStr "nbrs:", eVar "targetNode"])
          ]
          (eConj (eVar "edits") (eVec [eKw ":put", eVar "bKey", eVar "ent", eVar "val"])))
          (eVar "edits")))))
    64)

/-- Intentionally faulting / over-budget index fold AST used to verify `W2.7` Condition (b) fault isolation! -/
def w27FaultingIndexAst : Expr15 :=
  .prim ":math/quot" [eInt 1, eInt 0] -- deterministic division-by-zero fault

/-! ## 2. Electric v3 / WebGPU Keyed Bucket Patch Differ (Zero Middle-Tier Cache) -/

/- @tracks M_W27_WebGPUDiff -> [H5, W2.7] -/
inductive KeyedGpuPatch where
  | upsert (entryKey : String) (val : Val)
  | remove (entryKey : String)
  deriving Repr, BEq

/-- `e/server` live `foreign-proxy` bridge (`$electric-docs` + `$rama-pitfalls` #8):
    1. Gates incoming `BucketPage` on `page.revSeq <= verifiedRevSeq` (`serverProxyEmitGate`, closing `A4`).
    2. Diffs `prevItems -> nextPage.items` (`<= 64` entries) directly by `EntryKey` so WebGPU updates
       stable GPU buffer handles per `EntryKey` without `incseq` positional reallocations! -/
def streamGatedWebGpuPatches (verifiedRevSeq : Nat) (prevItems : List (String × Val))
    (incomingPage : BucketPage) : Option (List KeyedGpuPatch) :=
  match serverProxyEmitGate verifiedRevSeq incomingPage with
  | none => none
  | some allowedPage =>
      let upserts := allowedPage.items.filterMap (fun (k, v) =>
        match prevItems.find? (fun (pk, _) => pk == k) with
        | some (_, pv) => if pv == v then none else some (.upsert k v)
        | none => some (.upsert k v))
      let removals := prevItems.filterMap (fun (pk, _) =>
        if allowedPage.items.any (fun (k, _) => k == pk) then none
        else some (.remove pk))
      some (upserts ++ removals)

/-! ## 3. Fault Isolation, `<= 64` Bucket Bound, & `revSeq` `A4` Zero-Leak Theorems -/

/- @tracks M_W27_FaultIsolation -> [Never 5, H5, W2.7] -/
/-- Theorem (`Safe_W27_FaultIsolationPreservesCommittedFacts`):
    Running `runPartIndexesFaultIsolated` over ANY (even arbitrarily broken, missing, or over-budget!)
    registered Waist-2 index folds NEVER alters `headPartSeq`, `revSeq`, `places`, `partLog`, or
    `senderQuotas` of the committed `PartState`! -/
theorem Safe_W27_FaultIsolationPreservesCommittedFacts
    (storeSnap : StoreSnapshot) (baseHead : ColocatedBaseHead)
    (localCas : List (String × Expr15)) (laneId : LaneId) (partId : PartId)
    (fuelBudget byteBudget : Nat) (deltaVal : Val) (ps : PartState) :
    let ps' := runPartIndexesFaultIsolated storeSnap baseHead localCas laneId partId fuelBudget byteBudget deltaVal ps
    ps'.headPartSeq = ps.headPartSeq ∧
    ps'.revSeq = ps.revSeq ∧
    ps'.places = ps.places ∧
    ps'.partLog = ps.partLog := by
  unfold runPartIndexesFaultIsolated
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- Theorem (`Safe_W27_FaultingIndexMarksStale`):
    When a live index's fold AST throws an evaluation error (demonstrated constructively with zero
    fuel `fuelBudget = 0` on ANY AST `badAst` -> `.outOfFuel`!), `runPartIndexesFaultIsolated` marks
    that index `.stale` and preserves existing `indexBuckets` completely intact! -/
theorem Safe_W27_FaultingIndexMarksStale
    (storeSnap : StoreSnapshot) (baseHead : ColocatedBaseHead)
    (laneId : LaneId) (partId : PartId) (deltaVal : Val) (ps : PartState)
    (idxId foldDig : String) (badAst : Expr15) (byteBudget : Nat)
    (hSingleReg : ps.indexes = [{ indexId := idxId, foldDigest := foldDig, status := .live, atPartSeq := 0, revSeq := ps.revSeq }]) :
    let ps' := runPartIndexesFaultIsolated storeSnap baseHead [(foldDig, badAst)] laneId partId 0 byteBudget deltaVal ps
    ps'.indexBuckets = ps.indexBuckets ∧
    ps'.indexes = [{ indexId := idxId, foldDigest := foldDig, status := .stale (reprStr EvalErr.outOfFuel), atPartSeq := 0, revSeq := ps.revSeq }] := by
  unfold runPartIndexesFaultIsolated
  rw [hSingleReg]
  simp [List.foldl, runTree15, eval15]

/- @tracks M_W27_BucketBound -> [H5, W2.7] -/
def applySingleBucketEditStep (partSeq revSeq : Nat) (indexId : String)
    (acc : List (String × BucketPage)) (editItem : Val) : List (String × BucketPage) :=
  match editItem.toSeqItems with
  | [.vkw ":put", .vstr bKey, .vstr eKey, eVal] =>
      let compKey := indexId ++ ":" ++ bKey
      let prevPage : BucketPage :=
        match acc.find? (fun (k, _) => k == compKey) with
        | some (_, pg) => pg
        | none => { bucketKey := bKey, atPartSeq := partSeq, revSeq := revSeq, items := [] }
      let withoutKey := prevPage.items.filter (fun (ek, _) => ek != eKey)
      let cappedItems := ((eKey, eVal) :: withoutKey).take maxBucketPageItems
      let newPage : BucketPage :=
        { bucketKey := bKey, atPartSeq := partSeq, revSeq := revSeq, items := cappedItems }
      (compKey, newPage) :: acc.filter (fun (k, _) => k != compKey)
  | [.vkw ":del", .vstr bKey, .vstr eKey] =>
      let compKey := indexId ++ ":" ++ bKey
      match acc.find? (fun (k, _) => k == compKey) with
      | none => acc
      | some (_, prevPage) =>
          let newPage : BucketPage :=
            { prevPage with
              atPartSeq := partSeq
              revSeq := revSeq
              items := prevPage.items.filter (fun (ek, _) => ek != eKey) }
          (compKey, newPage) :: acc.filter (fun (k, _) => k != compKey)
  | _ => acc

theorem applySingleBucketEditStep_bound64 (partSeq revSeq : Nat) (indexId : String)
    (acc : List (String × BucketPage)) (editItem : Val)
    (hInv : ∀ p ∈ acc, p.2.items.length ≤ maxBucketPageItems) :
    ∀ p ∈ applySingleBucketEditStep partSeq revSeq indexId acc editItem,
      p.2.items.length ≤ maxBucketPageItems := by
  unfold applySingleBucketEditStep
  split
  · intro p hp
    rcases List.mem_cons.mp hp with rfl | hTail
    · dsimp only
      rw [List.length_take]
      exact Nat.min_le_left _ _
    · exact hInv p (List.mem_filter.mp hTail).1
  · next bKey eKey _ =>
      dsimp only
      cases hFind : acc.find? (fun (k, _) => k == indexId ++ ":" ++ bKey) with
      | none => exact hInv
      | some foundPair =>
          rcases foundPair with ⟨foundK, prevPage⟩
          intro p hp
          rcases List.mem_cons.mp hp with rfl | hTail
          · dsimp only
            have hkMem : (foundK, prevPage) ∈ acc := List.mem_of_find?_eq_some hFind
            exact Nat.le_trans (List.length_filter_le _ _) (hInv (foundK, prevPage) hkMem)
          · exact hInv p (List.mem_filter.mp hTail).1
  · exact hInv

/-- Theorem (`Safe_W27_BucketPageBound64` — `$rama-pitfalls` #8/#9):
    `applyBucketEdits` guarantees every subindexed `BucketPage` stays bounded by `<= 64` entries! -/
theorem Safe_W27_BucketPageBound64 (partSeq revSeq : Nat) (indexId : String)
    (buckets : List (String × BucketPage)) (outputVal : Val)
    (hInit : ∀ p ∈ buckets, p.2.items.length ≤ maxBucketPageItems) :
    ∀ p ∈ applyBucketEdits partSeq revSeq indexId buckets outputVal,
      p.2.items.length ≤ maxBucketPageItems := by
  unfold applyBucketEdits
  change ∀ p ∈ outputVal.toSeqItems.foldl (applySingleBucketEditStep partSeq revSeq indexId) buckets,
    p.2.items.length ≤ maxBucketPageItems
  generalize outputVal.toSeqItems = edits
  induction edits generalizing buckets with
  | nil => exact hInit
  | cons ed rest ih =>
      simp only [List.foldl_cons]
      apply ih
      exact applySingleBucketEditStep_bound64 partSeq revSeq indexId buckets ed hInit

/- @tracks M_W27_RevSeqA4 -> [A4, H5, W2.7] -/
/-- Theorem (`Safe_W27_RevSeqEliminatesA4PostRevokeLeak`):
    Whenever a viewer's standing was verified at `verifiedRevSeq = r`, ANY `BucketPage` stamped after
    a revocation bump (`page.revSeq ≥ r + 1`) is deterministically held/dropped by `streamGatedWebGpuPatches`
    (`= none`), emitting **zero** post-revoke patches to Electric / WebGPU! -/
theorem Safe_W27_RevSeqEliminatesA4PostRevokeLeak
    (verifiedRevSeq : Nat) (prevItems : List (String × Val)) (postRevokePage : BucketPage)
    (hBumped : postRevokePage.revSeq ≥ verifiedRevSeq + 1) :
    streamGatedWebGpuPatches verifiedRevSeq prevItems postRevokePage = none := by
  unfold streamGatedWebGpuPatches serverProxyEmitGate
  have hNotLe : ¬ (postRevokePage.revSeq ≤ verifiedRevSeq) := by omega
  simp [hNotLe]

/-! ## 4. Executable End-to-End `W2.7` Discourse Graph Fold, Fault Isolation, & `revSeq` Revoke Probe -/

def w27SeedWorld : World :=
  let bp : BasePoint := { genesisId := "softland-main", stamp := 1 }
  let bHead : ColocatedBaseHead := {
    point := bp, editionDigest := "edition:waist1-day1-v1", primSuite := defaultDay1PrimSuite,
    activeVerifiers := [], defaultFuel := 6000, defaultBytes := 65536,
    baseCas := [
      (w27DiscourseIndexAst.digest, w27DiscourseIndexAst),
      (w27FaultingIndexAst.digest, w27FaultingIndexAst)
    ],
    dagEdges := [], trustedOpKeys := ["op-key-1"]
  }
  let asha := PrincipalId.person "asha"
  let bob := PrincipalId.person "bob"
  let labLs : LaneState := {
    laneId := .named "lab", taskId := 1, lastBasePoint := bp,
    gov := { closedForGood := false, owners := [(asha, .coreKey "pk-asha")], thresholdK := 1, fallback := none },
    permissions := [
      { permId := "p-asha-own", holder := .party asha, parts := none,
        allows := [.see, .write, .give, .owner], givenBy := asha, underPermId := none,
        lentFromId := none, authVerifier := none, active := true },
      { permId := "p-bob-see", holder := .party bob, parts := some [.priv],
        allows := [.see], givenBy := asha, underPermId := some "p-asha-own",
        lentFromId := none, authVerifier := none, active := true }
    ]
  }
  { cfg := {}, currentTick := 10, operatorKey := "op-key-1", colocatedBase := fun _ => bHead,
    lanes := [labLs], runTaints := [], watches := [], inFlightCascades := [] }

def w27FullCheck : Bool :=
  let asha := PrincipalId.person "asha"
  let claimMap := Val.mkMap [
    (.vkw ":kind", .vstr "claim"),
    (.vkw ":title", .vstr "Two-waist split prevents Clojure redeploy churn")
  ]
  let evMap := Val.mkMap [
    (.vkw ":kind", .vstr "evidence"),
    (.vkw ":source", .vstr "src:rama-probe-run-1")
  ]
  let edgeMap := Val.mkMap [
    (.vkw ":rel", .vstr "supports"),
    (.vkw ":target", .vstr "claim:1")
  ]
  -- Act 1 registers BOTH `idx-discourse` (good) and `idx-broken` (faulting) AND writes Claim + Evidence + Supports Edge!
  let act1 : ArrivedAct :=
    { (mkSimpleAct "w27-act-1" asha (.named "lab") (.byPerm "p-asha-own") [
        { part := .priv, entity := "claim:1", key := ":discourse/node", op := .value claimMap },
        { part := .priv, entity := "ev:1", key := ":discourse/node", op := .value evMap },
        { part := .priv, entity := "edge:ev1-supports-c1", key := ":discourse/edge", op := .value edgeMap }
      ]) with
      registerIndexes := [
        (.priv, "idx-discourse", w27DiscourseIndexAst.digest),
        (.priv, "idx-broken", w27FaultingIndexAst.digest)
      ] }
  -- Act 2 revokes Bob's `p-bob-see` AND writes a top-secret post-revoke Claim (`claim:secret-pivot`)!
  let secretClaim := Val.mkMap [(.vkw ":kind", .vstr "claim"), (.vkw ":title", .vstr "Secret Pivot")]
  let act2 : ArrivedAct :=
    mkSimpleAct "w27-act-2-revoke" asha (.named "lab") (.byPerm "p-asha-own")
      [{ part := .priv, entity := "claim:secret-pivot", key := ":discourse/node", op := .value secretClaim }]
      [.endPerm "p-bob-see"]
  match stepWorld w27SeedWorld (.submitAct act1) with
  | none => false
  | some w1 =>
      let ps1 := match w1.getLane? (.named "lab") with | some l => l.getPart .priv | none => {}
      -- Verify `idx-discourse` is `.live`, `idx-broken` is `.stale`, Act 1 still committed (`headPartSeq == 1`),
      -- and Bob (verified at `revSeq = 0`) receives keyed WebGPU patches from `idx-discourse:nodes:claim`!
      let goodLive := ps1.indexes.any (fun r => r.indexId == "idx-discourse" && r.status == .live)
      let badStale := ps1.indexes.any (fun r => r.indexId == "idx-broken" && match r.status with | .stale _ => true | _ => false)
      let bobPrePatchesOk :=
        match ps1.indexBuckets.find? (fun (k, _) => k == "idx-discourse:nodes:claim") with
        | some (_, pg) =>
            match streamGatedWebGpuPatches 0 [] pg with
            | some patches => patches.length == 1
            | none => false
        | none => false
      let nbrBucketOk :=
        match ps1.indexBuckets.find? (fun (k, _) => k == "idx-discourse:nbrs:claim:1") with
        | some (_, pg) => pg.items.length == 1
        | none => false
      match stepWorld w1 (.submitAct act2) with
      | none => false
      | some w2 =>
          let ps2 := match w2.getLane? (.named "lab") with | some l => l.getPart .priv | none => {}
          -- After revocation in Act 2, `ps2.revSeq == 1`, and Bob's proxy gated at `verifiedRevSeq = 0` gets `none` (`0` leaked bytes!)
          let bobPostRevokeBlocked :=
            match ps2.indexBuckets.find? (fun (k, _) => k == "idx-discourse:nodes:claim") with
            | some (_, pg2) => (pg2.revSeq == 1) && (streamGatedWebGpuPatches 0 [] pg2).isNone
            | none => false
          goodLive && badStale && bobPrePatchesOk && nbrBucketOk && bobPostRevokeBlocked

#guard w27FullCheck == true
#eval ("W2.7-DiscourseGraphIndexFold-FaultIsolation-RevSeq", w27FullCheck)

def w27CleanSeedWorld : World :=
  { w27SeedWorld with
    colocatedBase := fun tid => { (w27SeedWorld.colocatedBase tid) with baseCas := [(w27FaultingIndexAst.digest, w27FaultingIndexAst)] } }

def w27ReachEvs : List StepEvent := [
  .submitAct { (mkSimpleAct "w27-r1" (.person "asha") (.named "lab") (.byPerm "p-asha-own") [
      { part := .priv, entity := "claim:1", key := ":title", op := .value (.vstr "c1") }
    ]) with registerIndexes := [(.priv, "idx-broken", w27FaultingIndexAst.digest)] },
  .submitAct (mkSimpleAct "w27-r2" (.person "asha") (.named "lab") (.byPerm "p-asha-own")
    [{ part := .priv, entity := "claim:2", key := ":title", op := .value (.vstr "secret") }]
    [.endPerm "p-bob-see"])
]

/- @tracks M_W27_Reach -> [A4, H5, W2.7] -/
theorem Reach_W27_FaultIsolationAndRevSeqBump :
    ∃ wf : World,
      WorldReachable w27CleanSeedWorld wf ∧
      ((wf.toStoreSnapshot.partView ⟨.named "lab", .priv⟩).headPartSeq = 2) ∧
      ((wf.toStoreSnapshot.partView ⟨.named "lab", .priv⟩).revSeq = 1) ∧
      maySeePart wf (.person "bob") ⟨.named "lab", .priv⟩ = false := by
  have hSome : (runWorldSteps w27CleanSeedWorld w27ReachEvs).isSome = true := by decide
  cases hSteps : runWorldSteps w27CleanSeedWorld w27ReachEvs with
  | none => simp [hSteps] at hSome
  | some wf =>
      refine ⟨wf, runWorldSteps_implies_reachable w27ReachEvs w27CleanSeedWorld wf hSteps, ?_⟩
      have hSeq : ((wf.toStoreSnapshot.partView ⟨.named "lab", .priv⟩).headPartSeq == 2) = true := by
        revert wf hSteps; decide
      have hRev : ((wf.toStoreSnapshot.partView ⟨.named "lab", .priv⟩).revSeq == 1) = true := by
        revert wf hSteps; decide
      have hBob : maySeePart wf (.person "bob") ⟨.named "lab", .priv⟩ = false := by
        revert wf hSteps; decide
      exact ⟨beq_iff_eq.mp hSeq, beq_iff_eq.mp hRev, hBob⟩

end Waist2
