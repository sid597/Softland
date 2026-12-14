/-
  Softland Waist 2 — W2.1 Queryable Self-Knowledge Inside the Medium (`W21_SelfKnowledge.lean`)
  Expresses `W2.1` as pure 15-node `Expr15` view bundles executing inside `Waist1.runTree15`:
  (a) Discover `X -> Y` tools/converters/schemas + verify required Waist-1 primitives via `:sys/edition-manifest` (`Hook H1`);
  (b) Inspect what a lane locally overrides (`Value`), suppresses (`Hide`), or falls back on (`Inherit`) via `:scanRange`;
  (c) Report where upstream named channels (`:head`, `:stable`) have moved ahead of a lane's voluntary pin.
  Proves leak-freeness (`Safe_W21_NoHiddenLeak`) and reachability (`Reach_W21_SelfKnowledge`).
-/

import Waist2.Common

namespace Waist2

open Waist1

/-! ## 1. Pure 15-Node `Expr15` Self-Knowledge Bundles (Zero Extra Opcodes) -/

/- @tracks M_W21_Discover -> [P_SelfKnowledge, A2] -/
/-- `w21FindToolsAst`:
    Input `ctxInput`: `{:lane ":base", :part ":export", :in-schema X, :out-schema Y}`
    1. Calls `:sys/edition-manifest` (`Hook H1`) to read the live Waist-1 primitives list.
    2. Range-scans `bundle:` entries in `(lane, part)` (`EnvReadOp.scanRange`).
    3. Folds (`Expr15.fold`, max 128 items) over scanned rows: for each row with key `":spec"` and
       state `[:value specMap]` matching `:in-schema == X` and `:out-schema == Y`, checks whether
       its `:req-prim` is supported by the running Waist-1 `:primitives` manifest, and collects
       matching self-describing bundle maps! -/
def w21FindToolsAst : Expr15 :=
  .letBind [
    ("ctx", eCtxInput),
    ("targetLane", eGet (eVar "ctx") (eKw ":lane") (eKw ":base")),
    ("targetPart", eGet (eVar "ctx") (eKw ":part") (eKw ":export")),
    ("wantIn",     eGet (eVar "ctx") (eKw ":in-schema") (eStr "")),
    ("wantOut",    eGet (eVar "ctx") (eKw ":out-schema") (eStr "")),
    ("manifest",   .prim ":sys/edition-manifest" []),
    ("hostPrims",  eGet (eVar "manifest") (eKw ":primitives") (eVec [])),
    ("rows",       eScanRange (eVar "targetLane") (eVar "targetPart") (eStr "bundle:") (eStr "") (eInt 128))
  ]
  (.ite (eEq (eVar "rows") (.lit .unreadable))
    (eMap [(eKw ":status", eKw ":unreadable"), (eKw ":matches", eVec [])])
    (.letBind [
      ("matches",
        .fold (eVar "rows") (eVec [])
          (.fn ["acc", "row"]
            (.letBind [
              ("k", eGet (eVar "row") (eKw ":key") (eStr "")),
              ("st", eGet (eVar "row") (eKw ":state") (eVec [])),
              ("opTag", eGet (eVar "st") (eInt 0) eNil),
              ("spec", eGet (eVar "st") (eInt 1) (eMap []))
            ]
            (.ite (eAnd (eEq (eVar "k") (eStr ":spec"))
                   (eAnd (eEq (eVar "opTag") (eKw ":value"))
                    (eAnd (eEq (eGet (eVar "spec") (eKw ":in-schema") eNil) (eVar "wantIn"))
                          (eEq (eGet (eVar "spec") (eKw ":out-schema") eNil) (eVar "wantOut")))))
              (.letBind [
                ("reqPrim", eGet (eVar "spec") (eKw ":req-prim") (eStr "")),
                ("primSupported",
                  .ite (eEq (eVar "reqPrim") (eStr ""))
                    (eBool true)
                    (.fold (eVar "hostPrims") (eBool false)
                      (.fn ["found", "pair"]
                        (.ite (eEq (eGet (eVar "pair") (eInt 0) eNil) (eVar "reqPrim"))
                          (.prim ":fold/reduced" [eBool true])
                          (eVar "found")))
                      64))
              ]
              (.ite (eVar "primSupported")
                (eConj (eVar "acc") (eVar "spec"))
                (eVar "acc")))
              (eVar "acc"))))
          128)
    ]
    (eMap [
      (eKw ":status", eKw ":ok"),
      (eKw ":edition", eGet (eVar "manifest") (eKw ":edition") eNil),
      (eKw ":matches", eVar "matches")
    ])))

/- @tracks M_W21_Diff -> [P_SelfKnowledge, A3] -/
/-- `w21LocalDiffAst`:
    Input `ctxInput`: `{:lane L, :part P, :prefix pref}`
    Scans `(L, P)` and partitions all entries by 3-state `FactOp` into `:values` (local overrides),
    `:hidden` (suppressed upstream keys), and `:inherited` (`Un-override` slots falling through to upstream). -/
def w21LocalDiffAst : Expr15 :=
  .letBind [
    ("ctx", eCtxInput),
    ("lane", eGet (eVar "ctx") (eKw ":lane") (eKw ":base")),
    ("part", eGet (eVar "ctx") (eKw ":part") (eKw ":export")),
    ("pref", eGet (eVar "ctx") (eKw ":prefix") (eStr "")),
    ("rows", eScanRange (eVar "lane") (eVar "part") (eVar "pref") (eStr "") (eInt 128)),
    ("initBuckets", eMap [
      (eKw ":values", eVec []),
      (eKw ":hidden", eVec []),
      (eKw ":inherited", eVec [])
    ])
  ]
  (.ite (eEq (eVar "rows") (.lit .unreadable))
    (eAssoc (eVar "initBuckets") (eKw ":status") (eKw ":unreadable"))
    (.fold (eVar "rows") (eAssoc (eVar "initBuckets") (eKw ":status") (eKw ":ok"))
      (.fn ["acc", "row"]
        (.letBind [
          ("ent", eGet (eVar "row") (eKw ":entity") (eStr "")),
          ("st",  eGet (eVar "row") (eKw ":state") (eVec [])),
          ("tag", eGet (eVar "st") (eInt 0) eNil)
        ]
        (.ite (eEq (eVar "tag") (eKw ":value"))
          (eAssoc (eVar "acc") (eKw ":values")
            (eConj (eGet (eVar "acc") (eKw ":values") (eVec [])) (eVar "ent")))
          (.ite (eEq (eVar "tag") (eKw ":hide"))
            (eAssoc (eVar "acc") (eKw ":hidden")
              (eConj (eGet (eVar "acc") (eKw ":hidden") (eVec [])) (eVar "ent")))
            (eAssoc (eVar "acc") (eKw ":inherited")
              (eConj (eGet (eVar "acc") (eKw ":inherited") (eVec [])) (eVar "ent")))))))
      128))

/- @tracks M_W21_Drift -> [P_SelfKnowledge, S2] -/
/-- `w21ChannelDriftAst`:
    Input `ctxInput`: `{:lane L, :part P, :upstream-lane U}`
    Compares lane `L`'s pinned release digest (`entity = "pin:upstream", key = ":digest"`)
    against upstream lane `U`'s `:export` `:stable` and `:head` channel digests. -/
def w21ChannelDriftAst : Expr15 :=
  .letBind [
    ("ctx", eCtxInput),
    ("lane", eGet (eVar "ctx") (eKw ":lane") (eStr "sid")),
    ("part", eGet (eVar "ctx") (eKw ":part") (eKw ":export")),
    ("upLane", eGet (eVar "ctx") (eKw ":upstream-lane") (eKw ":base")),
    ("pinCell", eStoreGet (eVar "lane") (eVar "part") (eStr "pin:upstream") (eStr ":digest")),
    ("upStableCell", eStoreGet (eVar "upLane") (eKw ":export") (eStr "channel:stable") (eStr ":digest")),
    ("upHeadCell",   eStoreGet (eVar "upLane") (eKw ":export") (eStr "channel:head") (eStr ":digest")),
    ("pinVal", eGet (eVar "pinCell") (eInt 1) eNil),
    ("stableVal", eGet (eVar "upStableCell") (eInt 1) eNil),
    ("headVal", eGet (eVar "upHeadCell") (eInt 1) eNil)
  ]
  (eMap [
    (eKw ":pinned", eVar "pinVal"),
    (eKw ":upstream-stable", eVar "stableVal"),
    (eKw ":upstream-head", eVar "headVal"),
    (eKw ":stable-moved-ahead?", eNot (eEq (eVar "pinVal") (eVar "stableVal"))),
    (eKw ":head-moved-ahead?", eNot (eEq (eVar "pinVal") (eVar "headVal")))
  ])

/-! ## 2. Safety & Non-Interference Theorems for `W2.1` -/

/- @tracks M_W21_Safe -> [P_SelfKnowledge, S1] -/
/-- Theorem (`Safe_W21_NoHiddenLeak`):
    Every `W2.1` self-knowledge query (`w21FindToolsAst`, `w21LocalDiffAst`, `w21ChannelDriftAst`)
    reveals ZERO entries from any hidden sibling part (such as `PartId.priv`) or unreadable upstream
    lane without an explicit `release`. -/
theorem Safe_W21_NoHiddenLeak
    (w1 w2 : World) (tid : TaskId) (asker : PrincipalId) (ctx : Val)
    (hBase : w1.colocatedBase tid = w2.colocatedBase tid)
    (hAllow : (fun pref => maySeePart w1 asker pref) = (fun pref => maySeePart w2 asker pref))
    (hSnap : StoreAgreesOn (fun pref => maySeePart w1 asker pref) w1.toStoreSnapshot w2.toStoreSnapshot) :
    runView15 w1 tid asker ctx w21FindToolsAst = runView15 w2 tid asker ctx w21FindToolsAst ∧
    runView15 w1 tid asker ctx w21LocalDiffAst = runView15 w2 tid asker ctx w21LocalDiffAst ∧
    runView15 w1 tid asker ctx w21ChannelDriftAst = runView15 w2 tid asker ctx w21ChannelDriftAst := by
  refine ⟨?_, ?_, ?_⟩
  · exact Safe_View15_NoHiddenPartLeak w1 w2 tid asker ctx w21FindToolsAst 4000 65536 [] hBase hAllow hSnap
  · exact Safe_View15_NoHiddenPartLeak w1 w2 tid asker ctx w21LocalDiffAst 4000 65536 [] hBase hAllow hSnap
  · exact Safe_View15_NoHiddenPartLeak w1 w2 tid asker ctx w21ChannelDriftAst 4000 65536 [] hBase hAllow hSnap

/-! ## 3. Constructive Reachability Witness on `Waist1.stepWorld` (`Reach_W21_SelfKnowledge`) -/

def w21SeedWorld : World :=
  let basePt : BasePoint := { genesisId := "softland-main", stamp := 1 }
  let bHead : ColocatedBaseHead := {
    point := basePt
    editionDigest := "edition:waist1-day1-v1"
    primSuite := defaultDay1PrimSuite
    activeVerifiers := ["ver:passkey-v1"]
    defaultFuel := 5000
    defaultBytes := 65536
    baseCas := []
    dagEdges := []
    trustedOpKeys := ["op-key-1"]
  }
  let steward : PrincipalId := .person "steward"
  let sid : PrincipalId := .person "sid"
  let baseLane : LaneState := {
    laneId := .base
    taskId := 0
    lastBasePoint := basePt
    gov := { closedForGood := false, owners := [(steward, .coreKey "pk-steward")], thresholdK := 1, fallback := none }
    permissions := [
      { permId := "p-base-steward", holder := .party steward, parts := none,
        allows := [.see, .write, .give, .owner], givenBy := steward, underPermId := none,
        lentFromId := none, authVerifier := none, active := true },
      { permId := "p-base-public", holder := .anyone, parts := some [.exportPart],
        allows := [.see], givenBy := steward, underPermId := some "p-base-steward",
        lentFromId := none, authVerifier := none, active := true }
    ]
    parts := [(.exportPart, { immutablePublic := true })]
  }
  let sidLane : LaneState := {
    laneId := .named "sid"
    taskId := 1
    lastBasePoint := basePt
    gov := { closedForGood := false, owners := [(sid, .coreKey "pk-sid")], thresholdK := 1, fallback := none }
    permissions := [
      { permId := "p-sid-owner", holder := .party sid, parts := none,
        allows := [.see, .write, .give, .owner], givenBy := sid, underPermId := none,
        lentFromId := none, authVerifier := none, active := true }
    ]
  }
  { cfg := {}, currentTick := 10, operatorKey := "op-key-1",
    colocatedBase := fun _ => bHead, lanes := [baseLane, sidLane],
    runTaints := [], watches := [], inFlightCascades := [] }

def w21SetupEvents : List StepEvent :=
  let steward : PrincipalId := .person "steward"
  let sid : PrincipalId := .person "sid"
  let pdfToolSpec := Val.mkMap [
    (.vkw ":digest", .vstr "sha256:bundle:pdf-to-text-v1"),
    (.vkw ":in-schema", .vstr "application/pdf"),
    (.vkw ":out-schema", .vstr "text/plain"),
    (.vkw ":req-prim", .vstr ":digest/sha256-canon")
  ]
  let bogusGpuSpec := Val.mkMap [
    (.vkw ":digest", .vstr "sha256:bundle:needs-cuda"),
    (.vkw ":in-schema", .vstr "application/pdf"),
    (.vkw ":out-schema", .vstr "text/plain"),
    (.vkw ":req-prim", .vstr ":cuda/nonexistent-prim")
  ]
  [ -- 1. Steward publishes two bundle specs + `:stable`/`:head` channels + a private secret on `:base`
    .submitAct (mkSimpleAct "act-w21-base-1" steward .base (.byPerm "p-base-steward") [
      { part := .exportPart, entity := "bundle:pdf-1", key := ":spec", op := .value pdfToolSpec },
      { part := .exportPart, entity := "bundle:pdf-cuda", key := ":spec", op := .value bogusGpuSpec },
      { part := .exportPart, entity := "channel:stable", key := ":digest", op := .value (.vstr "rel-v2") },
      { part := .exportPart, entity := "channel:head", key := ":digest", op := .value (.vstr "rel-v3") },
      { part := .priv, entity := "bundle:secret-steward-draft", key := ":spec", op := .value pdfToolSpec }
    ]),
    -- 2. Sid sets local Value override, Hide suppression, Inherit un-override, and an older pin `rel-v1`
    .submitAct (mkSimpleAct "act-w21-sid-1" sid (.named "sid") (.byPerm "p-sid-owner") [
      { part := .exportPart, entity := "tool:local-custom", key := ":v", op := .value (.vstr "custom") },
      { part := .exportPart, entity := "tool:legacy", key := ":v", op := .hide },
      { part := .exportPart, entity := "tool:default-fmt", key := ":v", op := .inherit },
      { part := .exportPart, entity := "pin:upstream", key := ":digest", op := .value (.vstr "rel-v1") }
    ])
  ]

def w21CheckRun : Bool :=
  match runWorldSteps w21SeedWorld w21SetupEvents with
  | none => false
  | some wf =>
      let sid : PrincipalId := .person "sid"
      let qTools := Val.mkMap [
        (.vkw ":lane", .vkw ":base"),
        (.vkw ":part", .vkw ":export"),
        (.vkw ":in-schema", .vstr "application/pdf"),
        (.vkw ":out-schema", .vstr "text/plain")
      ]
      let qSecret := Val.mkMap [
        (.vkw ":lane", .vkw ":base"),
        (.vkw ":part", .vkw ":private"),
        (.vkw ":in-schema", .vstr "application/pdf"),
        (.vkw ":out-schema", .vstr "text/plain")
      ]
      let qDiff := Val.mkMap [
        (.vkw ":lane", .vstr "sid"),
        (.vkw ":part", .vkw ":export"),
        (.vkw ":prefix", .vstr "tool:")
      ]
      let qDrift := Val.mkMap [
        (.vkw ":lane", .vstr "sid"),
        (.vkw ":part", .vkw ":export"),
        (.vkw ":upstream-lane", .vkw ":base")
      ]
      match runView15 wf 1 sid qTools w21FindToolsAst,
            runView15 wf 1 sid qSecret w21FindToolsAst,
            runView15 wf 1 sid qDiff w21LocalDiffAst,
            runView15 wf 1 sid qDrift w21ChannelDriftAst with
      | .ok toolsRes, .ok secretRes, .ok diffRes, .ok driftRes =>
          -- Only 1 tool matches (`:digest/sha256-canon` exists; `:cuda/nonexistent-prim` filtered out!),
          -- `:base/:private` returns `:unreadable` with 0 matches,
          -- local diff partitions Value/Hide/Inherit accurately, and drift detects `:stable` moved ahead!
          let matchesCount := (toolsRes.collGet (.vkw ":matches") .vnil).toSeqItems.length
          let secretStatus := secretRes.collGet (.vkw ":status") .vnil
          let valsCount    := (diffRes.collGet (.vkw ":values") .vnil).toSeqItems.length
          let hideCount    := (diffRes.collGet (.vkw ":hidden") .vnil).toSeqItems.length
          let inhCount     := (diffRes.collGet (.vkw ":inherited") .vnil).toSeqItems.length
          let stableAhead  := driftRes.collGet (.vkw ":stable-moved-ahead?") .vnil
          (matchesCount == 1) &&
          (secretStatus == .vkw ":unreadable") &&
          (valsCount == 1) && (hideCount == 1) && (inhCount == 1) &&
          (stableAhead == .vbool true)
      | _, _, _, _ => false

#guard w21CheckRun == true
#eval ("W2.1-QueryableSelfKnowledge-DiscoverDiffDrift", w21CheckRun)

/- @tracks M_W21_Reach -> [P_SelfKnowledge, A2] -/
/-- Non-vacuity reachability theorem on the real `Waist1.stepWorld` transition system:
    Starting from `w21SeedWorld`, executing `w21SetupEvents` reaches a live multi-lane world `wf`
    where `:base` has committed its bundle specs & release channels (`headPartSeq = 1`) and
    `"sid"` has committed local `Value`, `Hide`, `Inherit`, and upstream-pin state (`headPartSeq = 1`),
    while hidden `:base/priv` remains unreadable (`maySeePart wf (.person "sid") ⟨.base, .priv⟩ = false`). -/
theorem Reach_W21_SelfKnowledge :
    ∃ wf : World,
      WorldReachable w21SeedWorld wf ∧
      maySeePart wf (.person "sid") ⟨.base, .exportPart⟩ = true ∧
      maySeePart wf (.person "sid") ⟨.base, .priv⟩ = false ∧
      ((wf.toStoreSnapshot.partView ⟨.base, .exportPart⟩).headPartSeq = 1) ∧
      ((wf.toStoreSnapshot.partView ⟨.named "sid", .exportPart⟩).headPartSeq = 1) := by
  have hSome : (runWorldSteps w21SeedWorld w21SetupEvents).isSome = true := by decide
  cases hSteps : runWorldSteps w21SeedWorld w21SetupEvents with
  | none => simp [hSteps] at hSome
  | some wf =>
      refine ⟨wf, runWorldSteps_implies_reachable w21SetupEvents w21SeedWorld wf hSteps, ?_⟩
      have hProps :
        (maySeePart wf (.person "sid") ⟨.base, .exportPart⟩ &&
         !maySeePart wf (.person "sid") ⟨.base, .priv⟩ &&
         ((wf.toStoreSnapshot.partView ⟨.base, .exportPart⟩).headPartSeq == 1) &&
         ((wf.toStoreSnapshot.partView ⟨.named "sid", .exportPart⟩).headPartSeq == 1)) = true := by
        revert wf hSteps
        decide
      revert hProps
      intro hP
      simp only [Bool.and_eq_true, Bool.not_eq_true', beq_iff_eq] at hP
      exact ⟨hP.1.1.1, hP.1.1.2, hP.1.2, hP.2⟩

/- @tracks M_W21_Manifest -> [P_SelfKnowledge, H1] -/
/-- `w21ManifestQueryAst`: Pure 15-node query returning Waist 1's live `:sys/edition-manifest` (`Hook H1`). -/
def w21ManifestQueryAst : Expr15 :=
  .prim ":sys/edition-manifest" []

/-- Deductive theorem (`Safe_W21_ManifestIntrospectionExact`):
    For any `World`, `tid`, and `asker`, evaluating `w21ManifestQueryAst` inside `Waist1.runTree15`
    with sufficient byte budget returns the exact live `buildManifestVal` of `(w.colocatedBase tid).primSuite`. -/
theorem Safe_W21_ManifestIntrospectionExact (w : World) (tid : TaskId) (asker : PrincipalId)
    (byteBudget : Nat)
    (hBytes : (buildManifestVal (w.colocatedBase tid).primSuite).byteWeight ≤ byteBudget) :
    runView15 w tid asker .vnil w21ManifestQueryAst 10 byteBudget [] =
    .ok (buildManifestVal (w.colocatedBase tid).primSuite) := by
  unfold runView15 runTree15 w21ManifestQueryAst
  simp [makeViewEvalConfig, eval15, evalDataList, chargeBytes, hBytes, expectData]

end Waist2
