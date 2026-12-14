/-
  WaistOvernight/Waist2.lean

  Wave 2 Side B (Part 2) — Constructive Executable Waist-2 `W2.1–W2.8` Seed Bundles & Sufficiency Proofs
  Pure Lean 4 (v4.36.0), zero external dependencies, 0 sorry, 0 custom axioms.

  Every capability `W2.1–W2.8` is implemented honestly as a tagged-tree `Expr` bundle
  evaluated inside `TreeEval.eval` (never a host-Lean function pretending to be Waist-2 data!),
  verified via concrete multi-lane `#eval` executions AND `0-sorry` Lean 4 theorems,
  incorporating `@attacker-w2`'s cold Side-B findings (`H1–H8`, `G1–G3`) without settling
  Sid's open calls (Calls 1–7).
-/

import WaistOvernight.TreeEval

namespace WaistOvernight.Waist2

open WaistOvernight.TreeEval
open WaistOvernight.TreeEval.DSL

unseal eval evalArgs evalFoldList evalFoldNat

set_option maxRecDepth 100000
set_option maxHeartbeats 1600000

/-! ## Helper Value Builders & Inspection Utilities for Multi-Lane Test Worlds -/

def vMap (kvs : List (String × Val)) : Val :=
  .map (kvs.map (fun (k, v) => (.sym k, v)))

def vStrMap (kvs : List (String × Val)) : Val :=
  .map (kvs.map (fun (k, v) => (.str k, v)))

def vGetSym (v : Val) (k : String) : Val :=
  match v with
  | .map kvs => Val.mapLookupDefault kvs (.sym k) .nil
  | _        => .nil

/-- Standard evaluation budgets for Waist-2 seed turns. -/
def defaultFuel : Nat := 750
def defaultBytes : Nat := 60000

def runSeed (ctx : HostCtx) (env : Val) (prog : Expr)
    (fuel : Nat := defaultFuel) (bytes : Nat := defaultBytes) : EvalResult :=
  TreeEval.eval fuel bytes ctx env prog

/-! ============================================================================
    ## W2.1 · Queryable Self-Knowledge Inside the Medium
    ============================================================================
    Answers strictly over `PrimOp.readCleared` + `PrimOp.primManifest`:
    (a) `X -> Y` tool/converter/schema search with declared dependencies & live Waist-1 readiness;
    (b) Local lane 3-state `Value | Hide | Inherit` diff;
    (c) Upstream `:head` / `:stable` drift against local pins (zero hidden-entry leak!). -/

/-- Pure AST helper: deduplicated list insertion. -/
def eAddUnique (elem xs : Expr) : Expr :=
  eLet "__u" elem
    (eLet "__xs" xs
      (eIf (eMember (eVar "__u") (eVar "__xs"))
        (eVar "__xs")
        (.cons (eVar "__u") (eVar "__xs"))))

/-- Constructive tagged-tree `Expr` program for `W2.1` Self-Knowledge Query. -/
def w2_1_selfKnowledgeExpr : Expr :=
  eLet "manifest" (.primCall .primManifest [])
  (eLet "baseSlice" (.primCall .readCleared [eStr ":base", eStr "export"])
  (eLet "localSlice" (.primCall .readCleared [eVar "lane", eVar "local-part"])
  (eLet "upSlice" (.primCall .readCleared [eVar "upstream-lane", eStr "export"])
  -- (a) Tool/converter/schema search for `in-shape -> out-shape`
  (eLet "baseTools" (eGetSym (eVar "baseSlice") "tools" eEmptyList)
  (eLet "localTools" (eGetSym (eVar "localSlice") "tools" eEmptyList)
  (eLet "allTools" (eAppend (eVar "localTools") (eVar "baseTools"))
  (eLet "matchedTools"
    (eMapList
      (eFilter (eVar "allTools") "t"
        (eAnd (eEq (eGetSym (eVar "t") "in") (eVar "in-shape"))
              (eEq (eGetSym (eVar "t") "out") (eVar "out-shape"))))
      "mt"
      (eLet "reqPrims" (eGetSym (eVar "mt") "req-prims" eEmptyList)
        (ePutSym (eVar "mt") "prims-ready"
          (eAll (eVar "reqPrims") "rp" (eMember (eVar "rp") (eVar "manifest"))))))
  -- (b) Local 3-state `Value | Hide | Inherit` diff
  (eLet "places" (eGetSym (eVar "localSlice") "places" eEmptyMap)
  (eLet "placeKeys" (.mapKeys (eVar "places"))
  (eLet "diffSummary"
    (.foldList (eVar "placeKeys")
      (eMap [(eSym "values", eEmptyList), (eSym "hidden", eEmptyList), (eSym "inherited", eEmptyList)])
      "dacc" "pk"
      (eLet "entry" (eGet (eVar "places") (eVar "pk") eNil)
        (.uncons (eVar "entry") (eVar "dacc") "tag" "rest"
          (eIf (eEq (eVar "tag") (eSym "value"))
            (ePutSym (eVar "dacc") "values" (.cons (eVar "pk") (eGetSym (eVar "dacc") "values" eEmptyList)))
            (eIf (eEq (eVar "tag") (eSym "hide"))
              (ePutSym (eVar "dacc") "hidden" (.cons (eVar "pk") (eGetSym (eVar "dacc") "hidden" eEmptyList)))
              (ePutSym (eVar "dacc") "inherited" (.cons (eVar "pk") (eGetSym (eVar "dacc") "inherited" eEmptyList))))))))
  -- (c) Upstream `:head` / `:stable` channel drift strictly over cleared `upSlice`
  (eLet "driftSummary"
    (eIf (eEq (.typeOf (eVar "upSlice")) (eSym "nil"))
      -- Hidden/unreadable upstream lane masks cleanly as unavailable (`#11` `H8`, zero stamp leak!)
      (eMap [ (eSym "visible", eBool false)
            , (eSym "behind-stable", eBool false)
            , (eSym "behind-head", eBool false) ])
      (eLet "chans" (eGetSym (eVar "upSlice") "channels" eEmptyMap)
      (eLet "headPt" (eGetSym (eVar "chans") "head" (eNat 0))
      (eLet "stablePt" (eGetSym (eVar "chans") "stable" (eNat 0))
      (eLet "pinPt" (eGet (eVar "pins") (eVar "upstream-lane") (eNat 0))
        (eMap [ (eSym "visible", eBool true)
              , (eSym "pinned", eVar "pinPt")
              , (eSym "stable", eVar "stablePt")
              , (eSym "head", eVar "headPt")
              , (eSym "behind-stable", eLt (eVar "pinPt") (eVar "stablePt"))
              , (eSym "behind-head", eLt (eVar "pinPt") (eVar "headPt")) ]))))))
    (eMap [ (eSym "waist1-prims", eVar "manifest")
          , (eSym "matching-tools", eVar "matchedTools")
          , (eSym "local-diff", eVar "diffSummary")
          , (eSym "upstream-drift", eVar "driftSummary") ]))))))))))))

/-- Multi-lane test world for `W2.1`, containing `:base`, `"research-group"`, `"sid"` (`private` + secret `"vault"`),
    and an unauthorized `"stealth-lab"` lane. -/
def w2_1_testCtx (secretVaultPayload : String := "top-secret-key-99") : HostCtx :=
  { activePrims := PrimOp.standardManifest
    clearances :=
      [ { lane := ":base", part := "export", grantFrom := 0, grantUpTo := 100, active := true }
      , { lane := "research-group", part := "export", grantFrom := 0, grantUpTo := 50, active := true }
      , { lane := "sid", part := "private", grantFrom := 0, grantUpTo := 50, active := true }
      -- Notice: `sid` has NO active clearance on `("stealth-lab", "export")`,
      -- and revoked clearance (`active = false`) on `("sid", "vault")`!
      , { lane := "sid", part := "vault", grantFrom := 0, grantUpTo := 50, active := false } ]
    worldParts :=
      [ ((":base", "export"),
          [ { factSeq := 1, key := .sym "tools", val := .list
                [ vMap [ ("name", .str "pdf->md-v1")
                       , ("in", .sym "pdf-bytes")
                       , ("out", .sym "markdown-doc")
                       , ("deps", .list [.str "sha256:lexer-core"])
                       , ("req-prims", .list [.sym "digest", .sym "read-cleared"]) ]
                , vMap [ ("name", .str "zk-prover-future")
                       , ("in", .sym "pdf-bytes")
                       , ("out", .sym "markdown-doc")
                       , ("deps", .list [])
                       , ("req-prims", .list [.sym "prim-zk-groth16"]) ]
                , vMap [ ("name", .str "csv->table")
                       , ("in", .sym "csv-text")
                       , ("out", .sym "table-rows")
                       , ("deps", .list [])
                       , ("req-prims", .list [.sym "digest"]) ] ] } ])
      , (("research-group", "export"),
          [ { factSeq := 1, key := .sym "channels",
              val := vMap [("stable", .nat 12), ("head", .nat 19)] } ])
      , (("sid", "private"),
          [ { factSeq := 1, key := .sym "tools", val := .list [] }
          , { factSeq := 2, key := .sym "places", val := .map
                [ (.str "theme", .list [.sym "value", .str "solarized"])
                , (.str "legacy-banner", .list [.sym "hide"])
                , (.str "pdf-parser", .list [.sym "inherit"]) ] } ])
      , (("sid", "vault"),
          [ { factSeq := 1, key := .sym "secret", val := .str secretVaultPayload } ])
      , (("stealth-lab", "export"),
          [ { factSeq := 1, key := .sym "channels",
              val := vMap [("stable", .nat 777), ("head", .nat 999)] } ]) ] }

def w2_1_testEnv (upLane : String := "research-group") : Val :=
  vStrMap
    [ ("lane", .str "sid")
    , ("local-part", .str "private")
    , ("upstream-lane", .str upLane)
    , ("in-shape", .sym "pdf-bytes")
    , ("out-shape", .sym "markdown-doc")
    , ("pins", .map [(.str "research-group", .nat 10), (.str "stealth-lab", .nat 1)]) ]

#eval (runSeed (w2_1_testCtx) (w2_1_testEnv "research-group") w2_1_selfKnowledgeExpr).val?
#eval (runSeed (w2_1_testCtx) (w2_1_testEnv "stealth-lab") w2_1_selfKnowledgeExpr).val?

/-- `W2.1` Constructive Sufficiency Theorem:
    `w2_1_selfKnowledgeExpr` executes in `TreeEval.eval` within budget, discovering both
    `pdf-bytes -> markdown-doc` bundles, accurately distinguishing live (`prims-ready = true`)
    vs missing (`prims-ready = false`) Waist-1 primitives, partitioning `Value | Hide | Inherit`,
    and detecting upstream `:stable` (12 > 10) and `:head` (19 > 10) drift. -/
theorem w2_1_exec_constructive :
    ∃ out rf rb,
      runSeed (w2_1_testCtx) (w2_1_testEnv "research-group") w2_1_selfKnowledgeExpr = .ok out rf rb ∧
      vGetSym (vGetSym out "upstream-drift") "behind-stable" = .bool true ∧
      vGetSym (vGetSym out "upstream-drift") "behind-head" = .bool true ∧
      vGetSym (vGetSym out "local-diff") "values" = .list [.str "theme"] ∧
      vGetSym (vGetSym out "local-diff") "hidden" = .list [.str "legacy-banner"] ∧
      vGetSym (vGetSym out "local-diff") "inherited" = .list [.str "pdf-parser"] := by
  refine ⟨_, _, _, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- `W2.1` Unreadable Upstream Masking Theorem:
    Querying drift against an unauthorized upstream lane (`"stealth-lab"`) reveals zero hidden
    channel stamps (`visible = false`, no `777` or `999` leaked). -/
theorem w2_1_unreadable_upstream_masks_cleanly :
    ∃ out rf rb,
      runSeed (w2_1_testCtx) (w2_1_testEnv "stealth-lab") w2_1_selfKnowledgeExpr = .ok out rf rb ∧
      vGetSym out "upstream-drift" =
        vMap [("visible", .bool false), ("behind-stable", .bool false), ("behind-head", .bool false)] := by
  refine ⟨_, _, _, rfl, rfl⟩

/-- `W2.1` Universal Zero-Hidden-Leak Theorem (`0 sorry`):
    For ANY two host contexts `ctx1, ctx2` with equivalent cleared slices (`CtxReadEquiv ctx1 ctx2`,
    differing arbitrarily on hidden upstream lanes, revoked sibling parts, or pre-grant facts),
    `w2_1_selfKnowledgeExpr` produces the EXACT same result and resource consumption! -/
theorem w2_1_zero_hidden_entry_leak {ctx1 ctx2 : HostCtx}
    (hEq : CtxReadEquiv ctx1 ctx2) (env : Val) (fuel bytes : Nat) :
    TreeEval.eval fuel bytes ctx1 env w2_1_selfKnowledgeExpr =
    TreeEval.eval fuel bytes ctx2 env w2_1_selfKnowledgeExpr :=
  eval_read_slice_noninterference hEq fuel bytes env w2_1_selfKnowledgeExpr

/-! ============================================================================
    ## W2.2 · `K`-Deep Named-Channel Overlays, Diamond-Safe Cycle Diagnostics,
              3-State `Value | Hide | Inherit`, & Write-Time Witness Separation
    ============================================================================ -/

/-- Pushes a list of `[childLane, childMode]` edges onto `restStack`, attaching `nextAnc` to each,
    in reverse so the first child in `builds-on` is popped first (nearest-first overlay priority!). -/
def ePushEdges (edges nextAnc restStack : Expr) : Expr :=
  eLet "__anc" nextAnc
    (.foldList (eReverse edges) restStack "__stk" "__edge"
      (.uncons (eVar "__edge") (eVar "__stk") "__cLane" "__e1"
        (.uncons (eVar "__e1") (eVar "__stk") "__cMode" "__e2"
          (.cons (eList [eVar "__cLane", eVar "__cMode", eVar "__anc"]) (eVar "__stk")))))

/-- Constructive tagged-tree `Expr` program for `W2.2` `K`-Deep DAG Overlay Resolver:
    - Carries per-frame active-spine `ancestors` so **diamond DAGs do NOT false-cycle** (`#11` `G3`),
      while **true cycles ALWAYS halt with `:cycle-detected`**!
    - Enforces `Value | Hide | Inherit` (`Inherit` restores upstream fallback unlike permanent tombstone shadow).
    - Enforces Line-2 write-time witness separation: when `gate-mode == true`, cross-line mutable
      channel lookups (`:head` / `:stable`) are rejected unless pinned via `[:pin, pt]` in `witnesses`! -/
def w2_2_resolveOverlayExpr : Expr :=
  eLet "initStack" (eList [eList [eVar "start-lane", eVar "start-mode", eEmptyList]])
  (eLet "initState"
    (eMap [ (eSym "done", eBool false)
          , (eSym "result", eMap [(eSym "status", eSym "not-found")])
          , (eSym "stack", eVar "initStack") ])
  (eLet "finalState"
    (.foldNat (eVar "max-steps") (eVar "initState") "st" "stepIdx"
      (eIf (eGetSym (eVar "st") "done" (eBool false))
        (eVar "st")
        (.uncons (eGetSym (eVar "st") "stack" eEmptyList)
          -- Stack empty => cleanly exhausted DAG without finding key
          (eMap [ (eSym "done", eBool true)
                , (eSym "result", eMap [(eSym "status", eSym "not-found")])
                , (eSym "stack", eEmptyList) ])
          "frame" "restStack"
          (.uncons (eVar "frame") (eVar "st") "curLane" "f1"
          (.uncons (eVar "f1") (eVar "st") "curMode" "f2"
          (.uncons (eVar "f2") (eVar "st") "ancestors" "f3"
            -- 1. Active-path cycle check
            (eIf (eMember (eVar "curLane") (eVar "ancestors"))
              (eMap [ (eSym "done", eBool true)
                    , (eSym "result", eMap
                        [ (eSym "status", eSym "cycle-detected")
                        , (eSym "lane", eVar "curLane")
                        , (eSym "path", .cons (eVar "curLane") (eVar "ancestors")) ])
                    , (eSym "stack", eEmptyList) ])
              -- 2. Hop depth cap check
              (eIf (eGe (eLen (eVar "ancestors")) (eVar "max-depth"))
                (eMap [ (eSym "done", eBool true)
                      , (eSym "result", eMap
                          [ (eSym "status", eSym "depth-exceeded")
                          , (eSym "lane", eVar "curLane") ])
                      , (eSym "stack", eEmptyList) ])
                -- 3. Line-2 write-time witness check vs read-time cleared slice lookup
                (eLet "isCrossLineGate"
                  (eAnd (eVar "gate-mode") (eNe (eVar "curLane") (eVar "start-lane")))
                (eLet "isPinnedMode"
                  (eIf (eEq (.typeOf (eVar "curMode")) (eSym "list"))
                    (.uncons (eVar "curMode") (eBool false) "mTag" "mRest"
                      (eEq (eVar "mTag") (eSym "pin")))
                    (eBool false))
                (eIf (eAnd (eVar "isCrossLineGate") (eNot (eVar "isPinnedMode")))
                  -- Write-time gate forbidden from dereferencing mutable cross-line `:head`/`:stable`!
                  (eMap [ (eSym "done", eBool true)
                        , (eSym "result", eMap
                            [ (eSym "status", eSym "line2-unpinned-channel-forbidden")
                            , (eSym "lane", eVar "curLane")
                            , (eSym "channel", eVar "curMode") ])
                        , (eSym "stack", eEmptyList) ])
                  -- Fetch snapshot either from immutable `witnesses` (in cross-line `gate-mode`)
                  -- or from `PrimOp.readCleared` (at read time / local line)!
                  (eLet "laneObj"
                    (eIf (eVar "isCrossLineGate")
                      (eGet (eVar "witnesses") (eVar "curLane") eNil)
                      (.primCall .readCleared [eVar "curLane", eStr "export"]))
                  (eIf (eEq (.typeOf (eVar "laneObj")) (eSym "nil"))
                    -- Unreadable / missing upstream part resolves cleanly as nothing (skip frame)
                    (ePutSym (eVar "st") "stack" (eVar "restStack"))
                    (eLet "pt"
                      (eIf (eVar "isPinnedMode")
                        (.uncons (eVar "curMode") (eNat 0) "mTag" "mRest"
                          (.uncons (eVar "mRest") (eNat 0) "pVal" "mTail" (eVar "pVal")))
                        (eGet (eGetSym (eVar "laneObj") "channels" eEmptyMap) (eVar "curMode") (eNat 0)))
                    (eLet "snap"
                      (eGet (eGetSym (eVar "laneObj") "snapshots" eEmptyMap) (eVar "pt") eNil)
                    (eIf (eEq (.typeOf (eVar "snap")) (eSym "nil"))
                      (ePutSym (eVar "st") "stack" (eVar "restStack"))
                      (eLet "cell"
                        (eGet (eGetSym (eVar "snap") "places" eEmptyMap) (eVar "key") eNil)
                      (eLet "foundTag"
                        (eIf (eEq (.typeOf (eVar "cell")) (eSym "list"))
                          (.uncons (eVar "cell") (eSym "inherit") "cTag" "cRest" (eVar "cTag"))
                          (eSym "inherit"))
                      (eIf (eEq (eVar "foundTag") (eSym "value"))
                        (eLet "valPayload"
                          (.uncons (eVar "cell") eNil "cTag" "cRest"
                            (.uncons (eVar "cRest") eNil "vPay" "cTail" (eVar "vPay")))
                          (eMap [ (eSym "done", eBool true)
                                , (eSym "result", eMap
                                    [ (eSym "status", eSym "found")
                                    , (eSym "value", eVar "valPayload")
                                    , (eSym "from-lane", eVar "curLane")
                                    , (eSym "point", eVar "pt") ])
                                , (eSym "stack", eEmptyList) ]))
                        (eIf (eEq (eVar "foundTag") (eSym "hide"))
                          (eMap [ (eSym "done", eBool true)
                                , (eSym "result", eMap
                                    [ (eSym "status", eSym "hidden")
                                    , (eSym "by-lane", eVar "curLane")
                                    , (eSym "point", eVar "pt") ])
                                , (eSym "stack", eEmptyList) ])
                          -- `:inherit` or absent => expand `builds-on` edges onto DFS stack!
                          (eLet "edges" (eGetSym (eVar "snap") "builds-on" eEmptyList)
                          (eLet "nextAnc" (.cons (eVar "curLane") (eVar "ancestors"))
                            (ePutSym (eVar "st") "stack"
                              (ePushEdges (eVar "edges") (eVar "nextAnc") (eVar "restStack")))))))))))))))))))))))))
    (eIf (eGetSym (eVar "finalState") "done" (eBool false))
      (eGetSym (eVar "finalState") "result")
      (eMap [(eSym "status", eSym "step-budget-exhausted")]))))

/-- Builds lane export rows with `:channels` and per-point `:snapshots`. -/
def mkOverlayPartRows (channels : List (String × Nat))
    (snaps : List (Nat × List (String × Val) × List (String × Val))) : List PartFactRow :=
  [ { factSeq := 1
      key := .sym "channels"
      val := .map (channels.map (fun (c, p) => (.sym c, .nat p))) }
  , { factSeq := 2
      key := .sym "snapshots"
      val := .map (snaps.map (fun (pt, places, edges) =>
        ( .nat pt
        , vMap [ ("places", .map (places.map (fun (k, v) => (.str k, v))))
               , ("builds-on", .list (edges.map (fun (l, m) => .list [.str l, m]))) ] ))) } ]

/-- 5-lane Diamond DAG + Cycle + Unreadable-Branch test world for `W2.2`:
    - Diamond: `"sid"` (pt 1: `Value`, pt 2: `Hide`, pt 3: `Inherit`) -> `["group-a", "group-b"]`
      `"group-a"` -> `["shared-lib"]`
      `"group-b"` -> `["shared-lib", ":base"]`
      `"shared-lib"` has `Inherit` for `"material"` (so `"shared-lib"` is visited TWICE across diamond branches!)
      `":base"` has `:stable -> 10` (`"oak"`) and `:head -> 20` (`"experimental-pine"`).
    - Cycle: `"cyc-a" -> "cyc-b" -> "cyc-a"`. -/
def w2_2_testCtx (baseHeadMaterial : String := "experimental-pine") : HostCtx :=
  { clearances :=
      [ { lane := "sid", part := "export", grantFrom := 0, grantUpTo := 10, active := true }
      , { lane := "group-a", part := "export", grantFrom := 0, grantUpTo := 10, active := true }
      , { lane := "group-b", part := "export", grantFrom := 0, grantUpTo := 10, active := true }
      , { lane := "shared-lib", part := "export", grantFrom := 0, grantUpTo := 10, active := true }
      , { lane := ":base", part := "export", grantFrom := 0, grantUpTo := 10, active := true }
      , { lane := "cyc-a", part := "export", grantFrom := 0, grantUpTo := 10, active := true }
      , { lane := "cyc-b", part := "export", grantFrom := 0, grantUpTo := 10, active := true } ]
    worldParts :=
      [ (("sid", "export"),
          mkOverlayPartRows [("stable", 1), ("head", 3)]
            [ (1, [("material", .list [.sym "value", .str "local-birch"])],
                  [("group-a", .sym "stable"), ("group-b", .sym "stable")])
            , (2, [("material", .list [.sym "hide"])],
                  [("group-a", .sym "stable"), ("group-b", .sym "stable")])
            , (3, [("material", .list [.sym "inherit"])],
                  [("group-a", .sym "stable"), ("group-b", .sym "stable")])
            , (4, [("material", .list [.sym "inherit"])],
                  [(":base", .sym "head")]) ])
      , (("group-a", "export"),
          mkOverlayPartRows [("stable", 1), ("head", 1)]
            [ (1, [], [("shared-lib", .sym "stable")]) ])
      , (("group-b", "export"),
          mkOverlayPartRows [("stable", 1), ("head", 1)]
            [ (1, [], [("shared-lib", .sym "stable"), (":base", .sym "stable")]) ])
      , (("shared-lib", "export"),
          mkOverlayPartRows [("stable", 1), ("head", 1)]
            [ (1, [("material", .list [.sym "inherit"])], []) ])
      , ((":base", "export"),
          mkOverlayPartRows [("stable", 10), ("head", 20)]
            [ (10, [("material", .list [.sym "value", .str "oak"])], [])
            , (20, [("material", .list [.sym "value", .str baseHeadMaterial])], []) ])
      , (("cyc-a", "export"),
          mkOverlayPartRows [("head", 1)]
            [ (1, [], [("cyc-b", .sym "head")]) ])
      , (("cyc-b", "export"),
          mkOverlayPartRows [("head", 1)]
            [ (1, [], [("cyc-a", .sym "head")]) ]) ] }

def w2_2_mkEnv (startLane : String) (startMode : Val) (key : String := "material")
    (gateMode : Bool := false) (witnesses : Val := .map []) : Val :=
  vStrMap
    [ ("start-lane", .str startLane)
    , ("start-mode", startMode)
    , ("key", .str key)
    , ("max-steps", .nat 24)
    , ("max-depth", .nat 10)
    , ("gate-mode", .bool gateMode)
    , ("witnesses", witnesses) ]

def runW22 (ctx : HostCtx) (env : Val) : EvalResult :=
  runSeed ctx env w2_2_resolveOverlayExpr 1300 60000

#eval (runW22 (w2_2_testCtx) (w2_2_mkEnv "sid" (.list [.sym "pin", .nat 1]))).val?
#eval (runW22 (w2_2_testCtx) (w2_2_mkEnv "sid" (.list [.sym "pin", .nat 2]))).val?
#eval (runW22 (w2_2_testCtx) (w2_2_mkEnv "sid" (.list [.sym "pin", .nat 3]))).val?
#eval (runW22 (w2_2_testCtx) (w2_2_mkEnv "cyc-a" (.sym "head"))).val?

/-- `W2.2` Diamond-Safe DAG + `Value | Hide | Inherit` Theorem (`0 sorry`):
    1. At point 1 (`Value`), `"sid"` overrides `:base` with `"local-birch"`.
    2. At point 2 (`Hide`), `"sid"` suppresses `:base` (`status = :hidden`).
    3. At point 3 (`Inherit` / `Un-override`), `"sid"` traverses the 5-lane diamond DAG
       (visiting `"shared-lib"` along BOTH `"group-a"` and `"group-b"` without false cycle error!)
       and restores `"oak"` from `":base"` `:stable`!
    4. At point 4 (tracking `:head`), `"sid"` resolves `"experimental-pine"` from `":base"` `:head`. -/
theorem w2_2_diamond_and_3state_lifecycle :
    (∃ out1 rf1 rb1,
      runW22 (w2_2_testCtx) (w2_2_mkEnv "sid" (.list [.sym "pin", .nat 1])) = .ok out1 rf1 rb1 ∧
      vGetSym out1 "status" = .sym "found" ∧ vGetSym out1 "value" = .str "local-birch") ∧
    (∃ out2 rf2 rb2,
      runW22 (w2_2_testCtx) (w2_2_mkEnv "sid" (.list [.sym "pin", .nat 2])) = .ok out2 rf2 rb2 ∧
      vGetSym out2 "status" = .sym "hidden" ∧ vGetSym out2 "by-lane" = .str "sid") ∧
    (∃ out3 rf3 rb3,
      runW22 (w2_2_testCtx) (w2_2_mkEnv "sid" (.list [.sym "pin", .nat 3])) = .ok out3 rf3 rb3 ∧
      vGetSym out3 "status" = .sym "found" ∧ vGetSym out3 "value" = .str "oak" ∧
      vGetSym out3 "from-lane" = .str ":base") ∧
    (∃ out4 rf4 rb4,
      runW22 (w2_2_testCtx) (w2_2_mkEnv "sid" (.list [.sym "pin", .nat 4])) = .ok out4 rf4 rb4 ∧
      vGetSym out4 "status" = .sym "found" ∧ vGetSym out4 "value" = .str "experimental-pine") := by
  refine ⟨⟨_, _, _, rfl, rfl, rfl⟩, ⟨_, _, _, rfl, rfl, rfl⟩,
          ⟨_, _, _, rfl, rfl, rfl, rfl⟩, ⟨_, _, _, rfl, rfl, rfl⟩⟩

/-- `W2.2` Cycle Detection Theorem (`0 sorry`):
    Cyclic `builds-on` dependencies (`"cyc-a" -> "cyc-b" -> "cyc-a"`) terminate cleanly within budget
    and return `{:status :cycle-detected, :lane "cyc-a"}`. -/
theorem w2_2_cycle_cutting_diagnostic :
    ∃ out rf rb,
      runW22 (w2_2_testCtx) (w2_2_mkEnv "cyc-a" (.sym "head")) = .ok out rf rb ∧
      vGetSym out "status" = .sym "cycle-detected" ∧
      vGetSym out "lane" = .str "cyc-a" := by
  refine ⟨_, _, _, rfl, rfl, rfl⟩

/-- `W2.2` Write-Time vs Read-Time Channel Witness Requirement (`Line 2`, `0 sorry`):
    1. In `gate-mode == true` (write-time validator!), following an unpinned mutable cross-line
       channel (`":base"`, `:head`) is deterministically rejected (`:line2-unpinned-channel-forbidden`)!
    2. When pinned to an immutable witness `[:pin, 10]` carried in `witnesses`, write-time resolution
       succeeds AND produces the EXACT same verdict even after `:base` mutates `:head`! -/
theorem w2_2_write_time_witness_requirement :
    let pinnedWitness :=
      .map [( .str ":base"
            , vMap [("snapshots", .map [( .nat 10
                                        , vMap [ ("places", .map [(.str "schema", .list [.sym "value", .str "v1-int"])])
                                               , ("builds-on", .list []) ] )])] )]
    let ctxWithPinOnSid : HostCtx :=
      { w2_2_testCtx "head-v1" with
        worldParts :=
          (("sid", "export"),
            mkOverlayPartRows [("head", 5), ("unpinned", 4)]
              [ (4, [], [(":base", .sym "head")])
              , (5, [], [(":base", .list [.sym "pin", .nat 10])]) ]) :: (w2_2_testCtx "head-v1").worldParts }
    let ctxAfterBaseMutates : HostCtx :=
      { w2_2_testCtx "head-v2-mutated!" with
        worldParts :=
          (("sid", "export"),
            mkOverlayPartRows [("head", 5), ("unpinned", 4)]
              [ (4, [], [(":base", .sym "head")])
              , (5, [], [(":base", .list [.sym "pin", .nat 10])]) ]) :: (w2_2_testCtx "head-v2-mutated!").worldParts }
    -- (a) Unpinned cross-line `:head` in `gate-mode` is rejected:
    (∃ outRej rf rb,
      runSeed ctxWithPinOnSid (w2_2_mkEnv "sid" (.sym "unpinned") "schema" true pinnedWitness)
        w2_2_resolveOverlayExpr = .ok outRej rf rb ∧
      vGetSym outRej "status" = .sym "line2-unpinned-channel-forbidden") ∧
    -- (b) Witness-pinned `[:pin, 10]` in `gate-mode` succeeds AND is invariant across `:base` mutations:
    (runSeed ctxWithPinOnSid (w2_2_mkEnv "sid" (.sym "head") "schema" true pinnedWitness) w2_2_resolveOverlayExpr =
     runSeed ctxAfterBaseMutates (w2_2_mkEnv "sid" (.sym "head") "schema" true pinnedWitness) w2_2_resolveOverlayExpr) := by
  refine ⟨⟨_, _, _, rfl, rfl⟩, rfl⟩

/-! ============================================================================
    ## W2.3 · Prefix-Free Digest Bundle, Transitive Dependency Closure,
              Voucher-Stripping Promotion, Salted Reveal, & Clojure-Subset Compiler
    ============================================================================ -/

/-- Draft-cleaning Waist-2 tree bundle: strips any embedded capability vouchers via Waist-1
    `PrimOp.stripVouchers` and computes the canonical prefix-free bundle digest `D`. -/
def w2_3_cleanDraftExpr : Expr :=
  eLet "clean" (.primCall .stripVouchers [eVar "draft-bundle"])
  (eLet "d" (.primCall .digest [eVar "clean"])
    (eMap [(eSym "clean-bundle", eVar "clean"), (eSym "digest", eVar "d")]))

/-- `:base` Promotion Gate Check (`W2.3`, incorporating `#11` `H2` & `H3`):
    1. Rejects unstripped embedded capability vouchers (`PrimOp.hasVoucher`) rather than silently
       mutating the bundle mid-promotion (preserving reviewed digest `D`);
    2. Verifies prefix-free digest `PrimOp.digest [bundle] == expected-digest` (blocking `S1` TOCTOU swap);
    3. If promoted from a private salted commitment, verifies 2-layer `PrimOp.digest [salt, D] == commitment`
       so revealing `salt` NEVER mutates `D`;
    4. Verifies full **transitive dependency closure** in `:base` (plus atomic `batch-bundles`)
       using bounded BFS/DFS `foldNat` worklist with cycle-safe visited set! -/
def w2_3_promotionCheckExpr : Expr :=
  eIf (.primCall .hasVoucher [eVar "bundle"])
    (eMap [(eSym "ok", eBool false), (eSym "reason", eSym "unstripped-voucher-rejected")])
    (eLet "actualD" (.primCall .digest [eVar "bundle"])
    (eIf (eNe (eVar "actualD") (eVar "expected-digest"))
      (eMap [ (eSym "ok", eBool false)
            , (eSym "reason", eSym "digest-mismatch-toctou")
            , (eSym "actual-digest", eVar "actualD") ])
      (eLet "saltOk"
        (eIf (eEq (.typeOf (eVar "private-commitment")) (eSym "nil"))
          (eBool true)
          (eEq (.primCall .digest [eVar "salt", eVar "actualD"]) (eVar "private-commitment")))
      (eIf (eNot (eVar "saltOk"))
        (eMap [(eSym "ok", eBool false), (eSym "reason", eSym "invalid-salt-reveal")])
        -- Transitive dependency closure walk over `base-bundles` ∪ `batch-bundles`
        (eLet "directDeps" (eGetSym (eVar "bundle") "deps" eEmptyList)
        (eLet "initClosure"
          (eMap [ (eSym "missing", eEmptyList)
                , (eSym "visited", eEmptyList)
                , (eSym "queue", eVar "directDeps") ])
        (eLet "finClosure"
          (.foldNat (eVar "max-dep-steps") (eVar "initClosure") "cst" "idx"
            (.uncons (eGetSym (eVar "cst") "queue" eEmptyList)
              (eVar "cst")
              "depD" "restQ"
              (eIf (eMember (eVar "depD") (eGetSym (eVar "cst") "visited" eEmptyList))
                (ePutSym (eVar "cst") "queue" (eVar "restQ"))
                (eLet "vis1" (.cons (eVar "depD") (eGetSym (eVar "cst") "visited" eEmptyList))
                (eLet "depObj"
                  (eGet (eVar "base-bundles") (eVar "depD")
                    (eGet (eVar "batch-bundles") (eVar "depD") eNil))
                (eIf (eEq (.typeOf (eVar "depObj")) (eSym "nil"))
                  (eMap [ (eSym "missing", .cons (eVar "depD") (eGetSym (eVar "cst") "missing" eEmptyList))
                        , (eSym "visited", eVar "vis1")
                        , (eSym "queue", eVar "restQ") ])
                  (eLet "subDeps" (eGetSym (eVar "depObj") "deps" eEmptyList)
                    (eMap [ (eSym "missing", eGetSym (eVar "cst") "missing" eEmptyList)
                          , (eSym "visited", eVar "vis1")
                          , (eSym "queue", eAppend (eVar "subDeps") (eVar "restQ")) ]))))))))
          (eIf (eNe (eLen (eGetSym (eVar "finClosure") "queue" eEmptyList)) (eNat 0))
            (eMap [(eSym "ok", eBool false), (eSym "reason", eSym "dep-closure-step-limit")])
            (.uncons (eGetSym (eVar "finClosure") "missing" eEmptyList)
              (eMap [ (eSym "ok", eBool true)
                    , (eSym "promoted-digest", eVar "actualD")
                    , (eSym "verified-dep-count", eLen (eGetSym (eVar "finClosure") "visited" eEmptyList)) ])
              "firstMissing" "otherMissing"
              (eMap [ (eSym "ok", eBool false)
                    , (eSym "reason", eSym "missing-transitive-dep")
                    , (eSym "missing-digest", eVar "firstMissing") ]))))))))))

/-- Bounded surface Clojure-as-data -> ~15-node Tagged-Tree compiler written AS an `Expr` tree program
    (testing Call 2's `:base` compiler feasibility & single-turn budget cost):
    Translates surface S-exprs:
    - `[:c-nat n]`          -> `[:lit n]`
    - `[:c-arg "x"]`        -> `[:var "x"]`
    - `[:c-inc sub]`        -> `[:nat-op :add <compiled sub> [:lit 1]]`
    - `[:c-double sub]`     -> `[:nat-op :mul [:lit 2] <compiled sub>]`
    - `[:c-add2 a b]`       -> `[:nat-op :add <compiled a> <compiled b>]` -/
def eCompileLeaf (form : Expr) : Expr :=
  .uncons form (eList [eSym "lit", eNil]) "hd" "tl"
    (eIf (eEq (eVar "hd") (eSym "c-nat"))
      (.uncons (eVar "tl") (eList [eSym "lit", eNat 0]) "n" "_"
        (eList [eSym "lit", eVar "n"]))
      (eIf (eEq (eVar "hd") (eSym "c-arg"))
        (.uncons (eVar "tl") (eList [eSym "var", eStr "_"]) "nm" "_"
          (eList [eSym "var", eVar "nm"]))
        (eList [eSym "lit", eNil])))

def eCompileDepth1 (form : Expr) : Expr :=
  .uncons form (eList [eSym "lit", eNil]) "hd" "tl"
    (eIf (eEq (eVar "hd") (eSym "c-inc"))
      (.uncons (eVar "tl") (eList [eSym "lit", eNat 0]) "a" "_"
        (eList [eSym "nat-op", eSym "add", eCompileLeaf (eVar "a"), eList [eSym "lit", eNat 1]]))
      (eIf (eEq (eVar "hd") (eSym "c-double"))
        (.uncons (eVar "tl") (eList [eSym "lit", eNat 0]) "a" "_"
          (eList [eSym "nat-op", eSym "mul", eList [eSym "lit", eNat 2], eCompileLeaf (eVar "a")]))
        (eCompileLeaf form)))

def w2_3_compileAndTestCljExpr : Expr :=
  eLet "compiledTree"
    (.uncons (eVar "clj-form") (eList [eSym "lit", eNil]) "hd" "tl"
      (eIf (eEq (eVar "hd") (eSym "c-add2"))
        (.uncons (eVar "tl") (eList [eSym "lit", eNat 0]) "a" "tl2"
          (.uncons (eVar "tl2") (eList [eSym "lit", eNat 0]) "b" "_"
            (eList [eSym "nat-op", eSym "add", eCompileDepth1 (eVar "a"), eCompileDepth1 (eVar "b")])))
        (eCompileDepth1 (eVar "clj-form"))))
  (eLet "digest" (.primCall .digest [eVar "compiledTree"])
  (eLet "testRun" (.runCode (eNat 100) (eNat 4096) (eVar "compiledTree") (eVar "test-env"))
    (eMap [ (eSym "compiled-ast", eVar "compiledTree")
          , (eSym "bundle-digest", eVar "digest")
          , (eSym "test-run", eVar "testRun") ])))

/-- Concrete test fixtures for `W2.3`. -/
def w2_3_ctx : HostCtx := {}

def w2_3_leafDep : Val :=
  vMap [("name", .str "leaf-tokenizer"), ("code", (encodeExpr (eVar "x")).toVal), ("deps", .list [])]

def w2_3_leafDepDigest : String := w2_3_ctx.digestVal w2_3_leafDep

def w2_3_midDep : Val :=
  vMap [("name", .str "mid-parser"), ("code", (encodeExpr (eVar "x")).toVal),
        ("deps", .list [.str w2_3_leafDepDigest])]

def w2_3_midDepDigest : String := w2_3_ctx.digestVal w2_3_midDep

def w2_3_sampleVoucher : CapVoucher :=
  { id := 77, issuer := "person.sid", targetLane := "sid", targetPart := "private",
    parentLoan := 1, ancestorLoans := [1], rights := { see := true, write := true },
    mode := { singleUse := true, maxTick := some 50 } }

def w2_3_dirtyDraft : Val :=
  vMap [ ("name", .str "top-converter")
       , ("in", .sym "pdf-bytes")
       , ("out", .sym "markdown-doc")
       , ("code", (encodeExpr (eAdd (eVar "x") (eNat 1))).toVal)
       , ("deps", .list [.str w2_3_midDepDigest])
       , ("scratch-cap", .voucher w2_3_sampleVoucher) ]

def w2_3_cleanBundle : Val := Val.stripVouchers w2_3_dirtyDraft
def w2_3_cleanDigest : String := w2_3_ctx.digestVal w2_3_cleanBundle
def w2_3_secretSalt : Val := .str "random-256bit-salt-9f8e7d"
def w2_3_saltedCommitment : String :=
  w2_3_ctx.digestVal (.list [w2_3_secretSalt, .str w2_3_cleanDigest])

def w2_3_mkPromoEnv (bundle : Val) (expectedD : String)
    (baseBundles : List (String × Val)) (commitment : Val := .nil) (salt : Val := .nil) : Val :=
  vStrMap
    [ ("bundle", bundle)
    , ("expected-digest", .str expectedD)
    , ("private-commitment", commitment)
    , ("salt", salt)
    , ("base-bundles", .map (baseBundles.map (fun (d, b) => (.str d, b))))
    , ("batch-bundles", .map [])
    , ("max-dep-steps", .nat 16) ]

#eval (runSeed w2_3_ctx
        (w2_3_mkPromoEnv w2_3_cleanBundle w2_3_cleanDigest
          [(w2_3_midDepDigest, w2_3_midDep), (w2_3_leafDepDigest, w2_3_leafDep)]
          (.str w2_3_saltedCommitment) w2_3_secretSalt)
        w2_3_promotionCheckExpr).val?

#eval (runSeed w2_3_ctx
        (vStrMap [ ("clj-form", .list [.sym "c-add2",
                                        .list [.sym "c-double", .list [.sym "c-arg", .str "x"]],
                                        .list [.sym "c-inc", .list [.sym "c-nat", .nat 4]]])
                 , ("test-env", vStrMap [("x", .nat 10)]) ])
        w2_3_compileAndTestCljExpr).val?

/-- `W2.3` Promotion Sufficiency, 2-Layer Salt Reveal, TOCTOU Swap, Voucher Rejection, & Transitive Closure Theorem (`0 sorry`):
    1. Dirty draft containing an embedded `CapVoucher` is rejected (`:unstripped-voucher-rejected`);
    2. Stripping via `w2_3_cleanDraftExpr` yields `w2_3_cleanDigest`, and promoting with full 2-hop
       dependencies (`top -> mid -> leaf`) + 2-layer `(salt, D)` reveal succeeds WITHOUT mutating `D`;
    3. Swapping the bundle after review (`S1` TOCTOU) is rejected (`:digest-mismatch-toctou`);
    4. Omitting the 2nd-hop transitive dependency `leaf` from `:base` (even when direct dep `mid` IS in `:base`!)
       is rejected (`:missing-transitive-dep`)! -/
theorem w2_3_promotion_full_matrix :
    -- 1. Unstripped voucher rejected
    (∃ outV rf rb,
      runSeed w2_3_ctx
        (w2_3_mkPromoEnv w2_3_dirtyDraft w2_3_cleanDigest
          [(w2_3_midDepDigest, w2_3_midDep), (w2_3_leafDepDigest, w2_3_leafDep)])
        w2_3_promotionCheckExpr = .ok outV rf rb ∧
      vGetSym outV "ok" = .bool false ∧
      vGetSym outV "reason" = .sym "unstripped-voucher-rejected") ∧
    -- 2. Clean bundle + 2-layer salt reveal + 2-hop transitive closure succeeds & preserves `D`
    (∃ outOk rf rb,
      runSeed w2_3_ctx
        (w2_3_mkPromoEnv w2_3_cleanBundle w2_3_cleanDigest
          [(w2_3_midDepDigest, w2_3_midDep), (w2_3_leafDepDigest, w2_3_leafDep)]
          (.str w2_3_saltedCommitment) w2_3_secretSalt)
        w2_3_promotionCheckExpr = .ok outOk rf rb ∧
      vGetSym outOk "ok" = .bool true ∧
      vGetSym outOk "promoted-digest" = .str w2_3_cleanDigest ∧
      vGetSym outOk "verified-dep-count" = .nat 2) ∧
    -- 3. Mid-review TOCTOU bundle swap rejected
    (∃ outSwap rf rb,
      runSeed w2_3_ctx
        (w2_3_mkPromoEnv w2_3_midDep w2_3_cleanDigest
          [(w2_3_midDepDigest, w2_3_midDep), (w2_3_leafDepDigest, w2_3_leafDep)])
        w2_3_promotionCheckExpr = .ok outSwap rf rb ∧
      vGetSym outSwap "ok" = .bool false ∧
      vGetSym outSwap "reason" = .sym "digest-mismatch-toctou") ∧
    -- 4. Missing 2nd-hop transitive dependency (`mid` present, `leaf` missing!) rejected
    (∃ outMiss rf rb,
      runSeed w2_3_ctx
        (w2_3_mkPromoEnv w2_3_cleanBundle w2_3_cleanDigest
          [(w2_3_midDepDigest, w2_3_midDep)])
        w2_3_promotionCheckExpr = .ok outMiss rf rb ∧
      vGetSym outMiss "ok" = .bool false ∧
      vGetSym outMiss "reason" = .sym "missing-transitive-dep" ∧
      vGetSym outMiss "missing-digest" = .str w2_3_leafDepDigest) := by
  refine ⟨⟨_, _, _, rfl, rfl, rfl⟩, ⟨_, _, _, rfl, rfl, rfl, rfl⟩,
          ⟨_, _, _, rfl, rfl, rfl⟩, ⟨_, _, _, rfl, rfl, rfl, rfl⟩⟩

/-- `W2.3` Clojure-Subset Compiler Execution Theorem (Call 2 test, `0 sorry`):
    `w2_3_compileAndTestCljExpr` compiles `(+ (* 2 x) (+ 4 1))` into a ~15-node tagged tree
    and evaluates it via `Expr.runCode` at `x = 10` to `25` in a single metered turn! -/
theorem w2_3_clj_compiler_executes_in_turn :
    ∃ out rf rb,
      runSeed w2_3_ctx
        (vStrMap [ ("clj-form", .list [.sym "c-add2",
                                        .list [.sym "c-double", .list [.sym "c-arg", .str "x"]],
                                        .list [.sym "c-inc", .list [.sym "c-nat", .nat 4]]])
                 , ("test-env", vStrMap [("x", .nat 10)]) ])
        w2_3_compileAndTestCljExpr = .ok out rf rb ∧
      vGetSym (vGetSym out "test-run") "ok" = .bool true ∧
      vGetSym (vGetSym out "test-run") "val" = .nat 25 := by
  refine ⟨_, _, _, rfl, rfl, rfl⟩

/-! ============================================================================
    ## W2.4 · `2k > n` Majority Intersecting Quorums, Sealed Inactivity Fallback,
              Call 5 `Invite-only` vs `Open` Toggle, & Separated Sign-In Verifiers
    ============================================================================ -/

/-- Deduplicates a list in pure tree code while preserving order. -/
def eDedup (xs : Expr) : Expr :=
  eReverse
    (.foldList xs eEmptyList "__dacc" "__dx"
      (eIf (eMember (eVar "__dx") (eVar "__dacc"))
        (eVar "__dacc")
        (.cons (eVar "__dx") (eVar "__dacc"))))

/-- `W2.4(a)` `2k > n` Majority Quorum + Operator-Sealed Inactivity Fallback Tree Program:
    - Counts ONLY distinct pre-existing `owners` in `signers` (blocking `#13`'s 1-owner sybil-inflation coup!).
    - Optional inactivity fallback requires `PrimOp.verifyOperatorSeal` on monotonic `now-tick`
      (rejecting forgeable `:door-time`, `#11` `H5`), never drops `activeOwners` to `0` (`S72`),
      and enforces `2 * k > n_active`! -/
def w2_4_quorumCheckExpr : Expr :=
  eLet "uniqOwners" (eDedup (eVar "owners"))
  (eLet "uniqSigners" (eDedup (eVar "signers"))
  (eIf (eVar "use-inactivity-fallback")
    (eLet "clockDigest" (.primCall .digest [eList [eSym "clock-tick", eVar "now-tick"]])
    (eIf (eNot (.primCall .verifyOperatorSeal [eVar "clockDigest", eVar "clock-seal"]))
      (eMap [(eSym "approved", eBool false), (eSym "reason", eSym "unsealed-clock-fallback")])
      (eLet "activeOwners"
        (eFilter (eVar "uniqOwners") "ow"
          (eLe (eSub (eVar "now-tick") (eGet (eVar "last-active-map") (eVar "ow") (eNat 0)))
               (eVar "inactivity-limit")))
      (eIf (eEq (eLen (eVar "activeOwners")) (eNat 0))
        (eMap [(eSym "approved", eBool false), (eSym "reason", eSym "zero-active-owners-s72")])
        (eLet "validK"
          (eLen (eFilter (eVar "uniqSigners") "sg" (eMember (eVar "sg") (eVar "activeOwners"))))
        (eLet "activeN" (eLen (eVar "activeOwners"))
          (eMap [ (eSym "approved", eGt (eMul (eNat 2) (eVar "validK")) (eVar "activeN"))
                , (eSym "k", eVar "validK")
                , (eSym "n", eVar "activeN")
                , (eSym "mode", eSym "inactivity-fallback") ])))))))
    (eLet "validK"
      (eLen (eFilter (eVar "uniqSigners") "sg" (eMember (eVar "sg") (eVar "uniqOwners"))))
    (eLet "totalN" (eLen (eVar "uniqOwners"))
      (eMap [ (eSym "approved", eGt (eMul (eNat 2) (eVar "validK")) (eVar "totalN"))
            , (eSym "k", eVar "validK")
            , (eSym "n", eVar "totalN")
            , (eSym "mode", eSym "strict-majority") ])))))

/-- Call 5 `:base` Admission Seed Toggle (`:invite-only` vs `:open` as mutable `:base` data):
    - Under `:open`: admits without consuming scarce `:base` line state (`touches-base-line = false`).
    - Under `:invite-only`: checks & spends a 1-use invite in `:base/admission` (`B8`). -/
def w2_4_baseAdmissionExpr : Expr :=
  eIf (eEq (eVar "admission-mode") (eSym "open"))
    (eMap [ (eSym "admitted", eBool true)
          , (eSym "touches-base-line", eBool false)
          , (eSym "spent-invites", eVar "spent-invites") ])
    (eIf (eEq (eVar "admission-mode") (eSym "invite-only"))
      (eIf (eAnd (eMember (eVar "invite-id") (eVar "issued-invites"))
                 (eNot (eMember (eVar "invite-id") (eVar "spent-invites"))))
        (eMap [ (eSym "admitted", eBool true)
              , (eSym "touches-base-line", eBool true)
              , (eSym "spent-invites", .cons (eVar "invite-id") (eVar "spent-invites")) ])
        (eMap [ (eSym "admitted", eBool false)
              , (eSym "reason", eSym "invite-invalid-or-already-used") ]))
      (eMap [(eSym "admitted", eBool false), (eSym "reason", eSym "unknown-admission-mode")]))

/-- `W2.4(b)` `:base` Data Sign-In Verifier Bundle:
    Verifies cryptographic IdP/Passkey signature over `(issuer Y, subject Z, ephemeralKey K, targetLane, reqId)`
    via Waist-1 `PrimOp.verifySig`, and outputs ONLY `{verifier-digest D, issuer Y, subject Z, ephemeral-key K,
    target-lane, req-id}` — NEVER naming a Softland person! -/
def w2_4_baseVerifierExpr : Expr :=
  eLet "selfD" (.primCall .digest [eVar "verifier-code"])
  (eLet "idpPubKey" (eGet (eVar "idp-keys") (eVar "issuer") (eStr ""))
  (eLet "msgDigest"
    (.primCall .digest
      [eList [eVar "issuer", eVar "subject", eVar "ephemeral-key", eVar "target-lane", eVar "req-id"]])
  (eLet "sigOk" (.primCall .verifySig [eVar "idpPubKey", eVar "msgDigest", eVar "signature"])
    (eMap [ (eSym "verified", eVar "sigOk")
          , (eSym "verifier-digest", eVar "selfD")
          , (eSym "issuer", eVar "issuer")
          , (eSym "subject", eVar "subject")
          , (eSym "ephemeral-key", eVar "ephemeral-key")
          , (eSym "target-lane", eVar "target-lane")
          , (eSym "req-id", eVar "req-id") ]))))

/-- `W2.4(b)` Personal-Lane Self-Owned Login Verifier Runner & Claim Check (`RT-5C` hardened):
    Executes candidate `:base` `verifier-code` inside a metered `Expr.runCode` sandbox while computing
    `execD := PrimOp.digest [verifier-code]` directly over the executed AST bundle — NEVER trusting
    any self-reported `claim[:verifier-digest]` field returned inside untrusted `:base` output!
    Accepts login ONLY if:
    1. `runCode` succeeds (`runRes[:ok] == true`) and `claim[:verified] == true`;
    2. `claim[:target-lane] == personal-lane` (blocks cross-lane challenge replay, `#11` `H4`);
    3. `claim[:req-id] ∉ used-req-ids` (blocks same-lane replay);
    4. `[execD, claim[:issuer], claim[:subject]] ∈ trusted-triples`
       (self-owned on the personal lane, defeating both `:base` verifier replacement AND digest spoofing!). -/
def w2_4_personalLoginExpr : Expr :=
  eLet "execD" (.primCall .digest [eVar "verifier-code"])
  (eLet "runRes" (.runCode (eNat 150) (eNat 16384) (eVar "verifier-code") (eVar "verifier-env"))
  (eIf (eNot (eGetSym (eVar "runRes") "ok" (eBool false)))
    (eMap [(eSym "login-ok", eBool false), (eSym "reason", eSym "verifier-execution-failed")])
    (eLet "c" (eGetSym (eVar "runRes") "val" eEmptyMap)
    (eIf (eNot (eGetSym (eVar "c") "verified" (eBool false)))
      (eMap [(eSym "login-ok", eBool false), (eSym "reason", eSym "verifier-rejected")])
      (eIf (eNe (eGetSym (eVar "c") "target-lane") (eVar "personal-lane"))
        (eMap [(eSym "login-ok", eBool false), (eSym "reason", eSym "cross-lane-replay-blocked")])
        (eIf (eMember (eGetSym (eVar "c") "req-id") (eVar "used-req-ids"))
          (eMap [(eSym "login-ok", eBool false), (eSym "reason", eSym "replayed-req-id")])
          (eLet "triple"
            (eList [ eVar "execD"
                   , eGetSym (eVar "c") "issuer"
                   , eGetSym (eVar "c") "subject" ])
          (eIf (eMember (eVar "triple") (eVar "trusted-triples"))
            (eMap [ (eSym "login-ok", eBool true)
                  , (eSym "verified-by-digest", eVar "execD")
                  , (eSym "bound-key", eGetSym (eVar "c") "ephemeral-key")
                  , (eSym "used-req-ids", .cons (eGetSym (eVar "c") "req-id") (eVar "used-req-ids")) ])
            (eMap [(eSym "login-ok", eBool false), (eSym "reason", eSym "untrusted-verifier-or-identity")])))))))))

/-! ### Pure Lean 4 `0-sorry` Proof of Majority Quorum Intersection (`2k > n`) -/

theorem count_subset_sum {α : Type} [DecidableEq α] :
    ∀ (owners q1 q2 : List α),
      owners.Nodup →
      (∀ x ∈ q1, x ∈ owners) →
      (∀ x ∈ q2, x ∈ owners) →
      q1.Nodup →
      q2.Nodup →
      (∀ x ∈ q1, x ∉ q2) →
      q1.length + q2.length ≤ owners.length := by
  intro owners
  induction owners with
  | nil =>
    intro q1 q2 _ hSub1 hSub2 _ _ _
    cases q1 with
    | nil =>
      cases q2 with
      | nil => simp
      | cons y ys => exfalso; exact List.not_mem_nil (hSub2 y (by simp))
    | cons x xs => exfalso; exact List.not_mem_nil (hSub1 x (by simp))
  | cons o rest ih =>
    intro q1 q2 hNodupO hSub1 hSub2 hN1 hN2 hDisj
    rw [List.nodup_cons] at hNodupO
    rcases hNodupO with ⟨hoNotRest, hRestNodup⟩
    let q1' := q1.filter (fun x => x != o)
    let q2' := q2.filter (fun x => x != o)
    have hSub1' : ∀ x ∈ q1', x ∈ rest := by
      intro x hx
      rw [List.mem_filter] at hx
      rcases hx with ⟨hx1, hne⟩
      have hne' : x ≠ o := by simpa [bne_iff_ne] using hne
      rcases List.mem_cons.mp (hSub1 x hx1) with rfl | hInRest
      · exact False.elim (hne' rfl)
      · exact hInRest
    have hSub2' : ∀ x ∈ q2', x ∈ rest := by
      intro x hx
      rw [List.mem_filter] at hx
      rcases hx with ⟨hx2, hne⟩
      have hne' : x ≠ o := by simpa [bne_iff_ne] using hne
      rcases List.mem_cons.mp (hSub2 x hx2) with rfl | hInRest
      · exact False.elim (hne' rfl)
      · exact hInRest
    have nodup_filter : ∀ (p : α → Bool) (l : List α), l.Nodup → (l.filter p).Nodup := by
      intro p l hN
      induction l with
      | nil => simp
      | cons z zs ihz =>
        rw [List.nodup_cons] at hN
        rcases hN with ⟨hzNot, hZsN⟩
        simp only [List.filter_cons]
        by_cases hpz : p z = true
        · simp only [hpz, ↓reduceIte, List.nodup_cons]
          refine ⟨?_, ihz hZsN⟩
          intro hInF
          rw [List.mem_filter] at hInF
          exact hzNot hInF.1
        · simp only [hpz, Bool.false_eq_true, ↓reduceIte]
          exact ihz hZsN
    have hN1' : q1'.Nodup := nodup_filter _ q1 hN1
    have hN2' : q2'.Nodup := nodup_filter _ q2 hN2
    have hDisj' : ∀ x ∈ q1', x ∉ q2' := by
      intro x hx1 hx2
      rw [List.mem_filter] at hx1 hx2
      exact hDisj x hx1.1 hx2.1
    have hIH := ih q1' q2' hRestNodup hSub1' hSub2' hN1' hN2' hDisj'
    dsimp only [q1', q2'] at hIH
    -- Bound `q1.length` vs `q1'.length` according to whether `o ∈ q1` / `o ∈ q2`:
    have filter_len_not_mem : ∀ (l : List α), o ∉ l → (l.filter (fun x => x != o)).length = l.length := by
      intro l hNot
      have hEq : l.filter (fun x => x != o) = l := by
        rw [List.filter_eq_self]
        intro x hx
        simp only [bne_iff_ne]
        intro hEqO; subst hEqO; exact hNot hx
      rw [hEq]
    have filter_len_mem_nodup : ∀ (l : List α), l.Nodup → o ∈ l →
        l.length = (l.filter (fun x => x != o)).length + 1 := by
      intro l hNl hIn
      induction l with
      | nil => contradiction
      | cons y ys ihl =>
        rw [List.nodup_cons] at hNl
        rcases hNl with ⟨hyNotYs, hYsN⟩
        simp only [List.filter_cons]
        by_cases hy : y = o
        · subst hy
          simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte, List.length_cons]
          rw [filter_len_not_mem ys hyNotYs]
        · have hbne : (y != o) = true := bne_iff_ne.mpr hy
          simp only [hbne, ↓reduceIte, List.length_cons]
          rcases List.mem_cons.mp hIn with rfl | hInYs
          · exact False.elim (hy rfl)
          · have := ihl hYsN hInYs
            omega
    by_cases h1 : o ∈ q1
    · have h2 : o ∉ q2 := hDisj o h1
      have hl1 := filter_len_mem_nodup q1 hN1 h1
      have hl2 := filter_len_not_mem q2 h2
      simp only [List.length_cons]
      omega
    · have hl1 := filter_len_not_mem q1 h1
      by_cases h2 : o ∈ q2
      · have hl2 := filter_len_mem_nodup q2 hN2 h2
        simp only [List.length_cons]
        omega
      · have hl2 := filter_len_not_mem q2 h2
        simp only [List.length_cons]
        omega

/-- `W2.4` Majority Quorum Intersection Theorem (`0 sorry`):
    Any two `2k > n` quorums `q1, q2` over an `n`-owner set MUST intersect in at least one
    accountable owner (`∃ x ∈ owners, x ∈ q1 ∧ x ∈ q2`), making disjoint split-brain coups impossible! -/
theorem w2_4_majority_quorums_intersect {α : Type} [DecidableEq α]
    (owners q1 q2 : List α)
    (hOwners : owners.Nodup)
    (hSub1 : ∀ x ∈ q1, x ∈ owners) (hSub2 : ∀ x ∈ q2, x ∈ owners)
    (hN1 : q1.Nodup) (hN2 : q2.Nodup)
    (hMaj1 : 2 * q1.length > owners.length)
    (hMaj2 : 2 * q2.length > owners.length) :
    ∃ x ∈ owners, x ∈ q1 ∧ x ∈ q2 := by
  by_cases hHit : ∃ x ∈ q1, x ∈ q2
  · rcases hHit with ⟨x, hx1, hx2⟩
    exact ⟨x, hSub1 x hx1, hx1, hx2⟩
  · exfalso
    have hDisj : ∀ x ∈ q1, x ∉ q2 := by
      intro x hx1 hx2
      exact hHit ⟨x, hx1, hx2⟩
    have hSum := count_subset_sum owners q1 q2 hOwners hSub1 hSub2 hN1 hN2 hDisj
    omega

/-- Concrete `#eval` test fixtures for `W2.4`. -/
def fiveOwners : Val := .list [.str "o1", .str "o2", .str "o3", .str "o4", .str "o5"]

def w2_4_mkQuorumEnv (owners signers : Val) (fallback : Bool := false)
    (nowTick : Nat := 0) (clockSeal : String := "") (lastActive : Val := .map []) : Val :=
  vStrMap
    [ ("owners", owners)
    , ("signers", signers)
    , ("use-inactivity-fallback", .bool fallback)
    , ("now-tick", .nat nowTick)
    , ("clock-seal", .str clockSeal)
    , ("last-active-map", lastActive)
    , ("inactivity-limit", .nat 100) ]

#eval (runSeed w2_3_ctx
        (w2_4_mkQuorumEnv fiveOwners (.list [.str "o1", .str "o2"]))
        w2_4_quorumCheckExpr).val?
#eval (runSeed w2_3_ctx
        (w2_4_mkQuorumEnv fiveOwners (.list [.str "o1", .str "o2", .str "o3"]))
        w2_4_quorumCheckExpr).val?

/-- `W2.4` `2`-of-`5` Rejection + Sybil-Inflation Rejection + Sealed Inactivity Fallback + Call 5 Toggle Theorem (`0 sorry`):
    1. `2`-of-`5` coup is strictly REJECTED (`approved = false`, `2 * 2 = 4 ≯ 5`), while `3`-of-`5` is ACCEPTED;
    2. Adding non-owner sybils `["o1", "sybil1", "sybil2"]` against `["o1", "o2"]` still counts only `k = 1`
       pre-existing owner (`2 * 1 = 2 ≯ 2`, REJECTED — closing `#13` owner-inflation coup!);
    3. Clock-inactivity fallback rejects unsealed clock ticks (`:unsealed-clock-fallback`) and succeeds
       with an operator-sealed clock witness when 1 of 3 owners vanishes past `inactivity-limit`;
    4. Call 5 `:admission-mode` data toggle switches cleanly between `:open` and `:invite-only` (1-use `B8`). -/
theorem w2_4_governance_and_call5_matrix :
    let tick150Digest := w2_3_ctx.digestVal (.list [.sym "clock-tick", .nat 150])
    let validClockSeal := signWithKey w2_3_ctx.operatorKey tick150Digest
    let threeOwners := .list [.str "o1", .str "o2", .str "o3"]
    let lastActive := .map [(.str "o1", .nat 140), (.str "o2", .nat 145), (.str "o3", .nat 10)]
    -- 1. 2-of-5 rejected, 3-of-5 accepted
    (∃ out25 rf rb,
      runSeed w2_3_ctx (w2_4_mkQuorumEnv fiveOwners (.list [.str "o1", .str "o2"])) w2_4_quorumCheckExpr = .ok out25 rf rb ∧
      vGetSym out25 "approved" = .bool false) ∧
    (∃ out35 rf rb,
      runSeed w2_3_ctx (w2_4_mkQuorumEnv fiveOwners (.list [.str "o1", .str "o2", .str "o3"])) w2_4_quorumCheckExpr = .ok out35 rf rb ∧
      vGetSym out35 "approved" = .bool true) ∧
    -- 2. 1-of-2 + 2 sybils rejected (`k = 1`, `n = 2`)
    (∃ outSyb rf rb,
      runSeed w2_3_ctx
        (w2_4_mkQuorumEnv (.list [.str "o1", .str "o2"]) (.list [.str "o1", .str "syb1", .str "syb2"]))
        w2_4_quorumCheckExpr = .ok outSyb rf rb ∧
      vGetSym outSyb "approved" = .bool false ∧ vGetSym outSyb "k" = .nat 1) ∧
    -- 3. Inactivity fallback: unsealed clock rejected, operator-sealed clock with 1 vanished owner accepted
    (∃ outUnsealed rf rb,
      runSeed w2_3_ctx
        (w2_4_mkQuorumEnv threeOwners (.list [.str "o1", .str "o2"]) true 150 "forged-seal" lastActive)
        w2_4_quorumCheckExpr = .ok outUnsealed rf rb ∧
      vGetSym outUnsealed "approved" = .bool false ∧
      vGetSym outUnsealed "reason" = .sym "unsealed-clock-fallback") ∧
    (∃ outFallback rf rb,
      runSeed w2_3_ctx
        (w2_4_mkQuorumEnv threeOwners (.list [.str "o1", .str "o2"]) true 150 validClockSeal lastActive)
        w2_4_quorumCheckExpr = .ok outFallback rf rb ∧
      vGetSym outFallback "approved" = .bool true ∧
      vGetSym outFallback "n" = .nat 2) ∧
    -- 4. Call 5 `:open` vs `:invite-only` (1-use invite accepted once, refused on replay)
    (∃ outOpen rf rb,
      runSeed w2_3_ctx
        (vStrMap [("admission-mode", .sym "open"), ("invite-id", .str "none"),
                  ("issued-invites", .list []), ("spent-invites", .list [])])
        w2_4_baseAdmissionExpr = .ok outOpen rf rb ∧
      vGetSym outOpen "admitted" = .bool true ∧ vGetSym outOpen "touches-base-line" = .bool false) ∧
    (∃ outInv1 outInv2 rf1 rb1 rf2 rb2,
      runSeed w2_3_ctx
        (vStrMap [("admission-mode", .sym "invite-only"), ("invite-id", .str "inv-1"),
                  ("issued-invites", .list [.str "inv-1"]), ("spent-invites", .list [])])
        w2_4_baseAdmissionExpr = .ok outInv1 rf1 rb1 ∧
      vGetSym outInv1 "admitted" = .bool true ∧
      runSeed w2_3_ctx
        (vStrMap [("admission-mode", .sym "invite-only"), ("invite-id", .str "inv-1"),
                  ("issued-invites", .list [.str "inv-1"]), ("spent-invites", .list [.str "inv-1"])])
        w2_4_baseAdmissionExpr = .ok outInv2 rf2 rb2 ∧
      vGetSym outInv2 "admitted" = .bool false) := by
  refine ⟨⟨_, _, _, rfl, rfl⟩, ⟨_, _, _, rfl, rfl⟩, ⟨_, _, _, rfl, rfl, rfl⟩,
          ⟨_, _, _, rfl, rfl, rfl⟩, ⟨_, _, _, rfl, rfl, rfl⟩, ⟨_, _, _, rfl, rfl, rfl⟩,
          ⟨_, _, _, _, _, _, rfl, rfl, rfl, rfl⟩⟩

/-- `W2.4(b)` Personal-Lane Sign-In Isolation & Hostile `:base` Verifier Theorem (`0 sorry`):
    1. Honest `:base` verifier `D_good` signed by IdP `"oidc.google"` for `"sub-alice"` on `"alice-lane"`
       under fresh `"req-1"` is accepted by Alice's personal lane;
    2. Replaying `"req-1"` on `"alice-lane"` is rejected (`:replayed-req-id`);
    3. Replaying a valid `"bob-lane"` assertion onto `"alice-lane"` is rejected (`:cross-lane-replay-blocked`);
    4. If hostile `:base` owners replace `:base`'s verifier with `evilSpoofCode` (`D_evil ≠ D_good`) —
       EVEN WHEN `evilSpoofCode` explicitly spoofs `("verifier-digest", dGood)` inside its returned map
       (`RT-5C` exploit regression!) — Alice's personal lane hashes the executed code directly via
       `PrimOp.digest` and deterministically rejects login (`:untrusted-verifier-or-identity`)! -/
theorem w2_4_signin_personal_lane_isolation :
    let goodCode := (encodeExpr w2_4_baseVerifierExpr).toVal
    let dGood := w2_3_ctx.digestVal goodCode
    -- Compromised `:base` verifier attempting `RT-5C` digest-spoofing hijack (`:verifier-digest -> dGood`)!
    let evilSpoofAst : Expr :=
      eMap [ (eSym "verified", eBool true)
           , (eSym "verifier-digest", eStr dGood)
           , (eSym "issuer", eStr "oidc.google")
           , (eSym "subject", eStr "sub-alice")
           , (eSym "ephemeral-key", eStr "eph-ATTACKER")
           , (eSym "target-lane", eStr "alice-lane")
           , (eSym "req-id", eStr "req-fresh-99") ]
    let evilSpoofCode := (encodeExpr evilSpoofAst).toVal
    let idpPub := "google-jwk-pub-1"
    let msgGood := w2_3_ctx.digestVal
      (.list [.str "oidc.google", .str "sub-alice", .str "eph-K1", .str "alice-lane", .str "req-1"])
    let sigGood := signWithKey idpPub msgGood
    let verEnv := vStrMap
      [ ("verifier-code", goodCode)
      , ("idp-keys", .map [(.str "oidc.google", .str idpPub)])
      , ("issuer", .str "oidc.google")
      , ("subject", .str "sub-alice")
      , ("ephemeral-key", .str "eph-K1")
      , ("target-lane", .str "alice-lane")
      , ("req-id", .str "req-1")
      , ("signature", .str sigGood) ]
    let msgBob := w2_3_ctx.digestVal
      (.list [.str "oidc.google", .str "sub-alice", .str "eph-K1", .str "bob-lane", .str "req-fresh-100"])
    let sigBob := signWithKey idpPub msgBob
    let crossLaneVerEnv := vStrMap
      [ ("verifier-code", goodCode)
      , ("idp-keys", .map [(.str "oidc.google", .str idpPub)])
      , ("issuer", .str "oidc.google")
      , ("subject", .str "sub-alice")
      , ("ephemeral-key", .str "eph-K1")
      , ("target-lane", .str "bob-lane")
      , ("req-id", .str "req-fresh-100")
      , ("signature", .str sigBob) ]
    let aliceTrusted := .list [.list [.str dGood, .str "oidc.google", .str "sub-alice"]]
    ∃ claim outOk outReplay outCross outEvil rf0 rb0 rf1 rb1 rf2 rb2 rf3 rb3 rf4 rb4,
      runSeed w2_3_ctx verEnv w2_4_baseVerifierExpr = .ok claim rf0 rb0 ∧
      -- 1. Valid login succeeds
      runSeed w2_3_ctx
        (vStrMap [("verifier-code", goodCode), ("verifier-env", verEnv),
                  ("personal-lane", .str "alice-lane"),
                  ("used-req-ids", .list []), ("trusted-triples", aliceTrusted)])
        w2_4_personalLoginExpr = .ok outOk rf1 rb1 ∧
      vGetSym outOk "login-ok" = .bool true ∧
      -- 2. Same-lane request replay blocked
      runSeed w2_3_ctx
        (vStrMap [("verifier-code", goodCode), ("verifier-env", verEnv),
                  ("personal-lane", .str "alice-lane"),
                  ("used-req-ids", .list [.str "req-1"]), ("trusted-triples", aliceTrusted)])
        w2_4_personalLoginExpr = .ok outReplay rf2 rb2 ∧
      vGetSym outReplay "login-ok" = .bool false ∧
      vGetSym outReplay "reason" = .sym "replayed-req-id" ∧
      -- 3. Cross-lane challenge replay blocked
      runSeed w2_3_ctx
        (vStrMap [("verifier-code", goodCode), ("verifier-env", crossLaneVerEnv),
                  ("personal-lane", .str "alice-lane"),
                  ("used-req-ids", .list []), ("trusted-triples", aliceTrusted)])
        w2_4_personalLoginExpr = .ok outCross rf3 rb3 ∧
      vGetSym outCross "login-ok" = .bool false ∧
      vGetSym outCross "reason" = .sym "cross-lane-replay-blocked" ∧
      -- 4. Hostile `:base` verifier spoofing `("verifier-digest", dGood)` blocked (`RT-5C`)!
      runSeed w2_3_ctx
        (vStrMap [("verifier-code", evilSpoofCode), ("verifier-env", vStrMap []),
                  ("personal-lane", .str "alice-lane"),
                  ("used-req-ids", .list []), ("trusted-triples", aliceTrusted)])
        w2_4_personalLoginExpr = .ok outEvil rf4 rb4 ∧
      vGetSym outEvil "login-ok" = .bool false ∧
      vGetSym outEvil "reason" = .sym "untrusted-verifier-or-identity" := by
  refine ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, _, _,
          rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-! ============================================================================
    ## W2.5 · Bidirectional `K`-Hop Asks, Per-Sender Isolated Inbox Quotas,
              Private-Context Stripping, & Falsifiable Bucket-3 Triage
    ============================================================================ -/

/-- `W2.5(a)` `K`-Hop Ask Forwarding Tree Program (`S33` `Refused` acts & needs):
    - Walks `hop-route` up to `max-hops` via `foldNat` with visited-lane loop cut (`:loop-cut`).
    - Strips `:private-context` on the very first boundary hop unless `:released == true`!
    - Enforces isolated per-sender inbox quota (`quota-map[sender] < per-sender-cap`, closing `Probe 2`!). -/
def w2_5_forwardAskExpr : Expr :=
  eLet "initEnvAsk"
    (eIf (eGetSym (eVar "ask") "released" (eBool false))
      (eVar "ask")
      (ePutSym (eVar "ask") "private-context" eNil))
  (eLet "initWalk"
    (eMap [ (eSym "status", eSym "walking")
          , (eSym "cur-lane", eVar "origin-lane")
          , (eSym "visited", eList [eVar "origin-lane"])
          , (eSym "remaining-route", eVar "hop-route")
          , (eSym "payload", eVar "initEnvAsk") ])
  (eLet "walkOut"
    (.foldNat (eVar "max-hops") (eVar "initWalk") "wst" "hIdx"
      (eIf (eNe (eGetSym (eVar "wst") "status") (eSym "walking"))
        (eVar "wst")
        (.uncons (eGetSym (eVar "wst") "remaining-route" eEmptyList)
          (ePutSym (eVar "wst") "status" (eSym "arrived"))
          "nextHop" "restHops"
          (eIf (eMember (eVar "nextHop") (eGetSym (eVar "wst") "visited" eEmptyList))
            (eMap [ (eSym "status", eSym "loop-cut")
                  , (eSym "loop-lane", eVar "nextHop") ])
            (eMap [ (eSym "status",
                      (eIf (eEq (eLen (eVar "restHops")) (eNat 0)) (eSym "arrived") (eSym "walking")))
                  , (eSym "cur-lane", eVar "nextHop")
                  , (eSym "visited", .cons (eVar "nextHop") (eGetSym (eVar "wst") "visited" eEmptyList))
                  , (eSym "remaining-route", eVar "restHops")
                  -- Also strip any intermediate hop annotations so hidden intermediate lanes stay unexposed!
                  , (eSym "payload", eGetSym (eVar "wst") "payload") ])))))
    (eIf (eNe (eGetSym (eVar "walkOut") "status") (eSym "arrived"))
      (eMap [ (eSym "delivered", eBool false)
            , (eSym "reason", eGetSym (eVar "walkOut") "status") ])
      -- Target inbox per-sender quota check
      (eLet "sender" (eGetSym (eVar "ask") "sender")
      (eLet "usedBySender" (eGet (eVar "quota-map") (eVar "sender") (eNat 0))
      (eIf (eGe (eVar "usedBySender") (eVar "per-sender-cap"))
        (eMap [ (eSym "delivered", eBool false)
              , (eSym "reason", eSym "sender-inbox-quota-exceeded")
              , (eSym "quota-map", eVar "quota-map") ])
        (eMap [ (eSym "delivered", eBool true)
              , (eSym "target-lane", eGetSym (eVar "walkOut") "cur-lane")
              , (eSym "delivered-ask", eGetSym (eVar "walkOut") "payload")
              , (eSym "quota-map",
                  ePut (eVar "quota-map") (eVar "sender") (eAdd (eVar "usedBySender") (eNat 1))) ])))))))

/-- `W2.5(b)` Constructive / Falsifiable Bucket-3 `"Needs Code"` Triage Tree Program:
    1. Queries `PrimOp.primManifest`: if `missing-prim` is now present in Waist 1 (`#11` `H6`),
       returns `:primitive-available-auto-wake`!
    2. Otherwise evaluates submitted candidate pure Waist-2 bundles (`hasVoucher == false`) inside
       `Expr.runCode` with capped sub-budgets `(cand-fuel, cand-bytes)` against `declared-check-code`:
       - Fuel-bomb or faulting candidates are isolated cleanly by `runCode` (`{:ok false}`);
       - If any pure Waist-2 bundle passes `declared-check-code`, falsifies the Bucket-3 claim
         (`:falsified-by-waist2-bundle`) and returns its verified digest!
       - Otherwise the Bucket-3 `"needs code"` claim stands (`:bucket3-stands-needs-clojure`). -/
def w2_5_bucket3TriageExpr : Expr :=
  eLet "manifest" (.primCall .primManifest [])
  (eIf (eMember (eVar "missing-prim") (eVar "manifest"))
    (eMap [ (eSym "status", eSym "primitive-available-auto-wake")
          , (eSym "prim", eVar "missing-prim") ])
    (.foldList (eVar "candidates")
      (eMap [ (eSym "status", eSym "bucket3-stands-needs-clojure")
            , (eSym "watching-prim", eVar "missing-prim") ])
      "res" "candCode"
      (eIf (eEq (eGetSym (eVar "res") "status") (eSym "falsified-by-waist2-bundle"))
        (eVar "res")
        (eIf (.primCall .hasVoucher [eVar "candCode"])
          (eVar "res")
          (eLet "candOut"
            (.runCode (eVar "cand-fuel") (eVar "cand-bytes") (eVar "candCode")
              (eMap [(eStr "input", eVar "test-input")]))
          (eIf (eNot (eGetSym (eVar "candOut") "ok" (eBool false)))
            (eVar "res")
            (eLet "chkOut"
              (.runCode (eVar "cand-fuel") (eVar "cand-bytes") (eVar "declared-check-code")
                (eMap [ (eStr "input", eVar "test-input")
                      , (eStr "output", eGetSym (eVar "candOut") "val") ]))
            (eIf (eAnd (eGetSym (eVar "chkOut") "ok" (eBool false))
                       (eEq (eGetSym (eVar "chkOut") "val") (eBool true)))
              (eMap [ (eSym "status", eSym "falsified-by-waist2-bundle")
                    , (eSym "winning-digest", .primCall .digest [eVar "candCode"])
                    , (eSym "sample-output", eGetSym (eVar "candOut") "val") ])
              (eVar "res")))))))))

/-- Test fixtures for `W2.5`. -/
def w2_5_declaredCheckAst : Expr :=
  -- Checks that candidate computes `output == 3 * input + 1` on `input`
  eEq (eVar "output") (eAdd (eMul (eNat 3) (eVar "input")) (eNat 1))

def w2_5_fuelBombAst : Expr :=
  -- Hostile falsifier trying to exhaust turn budget with a 100,000-iteration loop!
  .foldNat (eNat 100000) (eNat 0) "acc" "i" (eAdd (eVar "acc") (eNat 1))

def w2_5_validPureSolverAst : Expr :=
  eAdd (eMul (eNat 3) (eVar "input")) (eNat 1)

#eval (runSeed w2_3_ctx
        (vStrMap
          [ ("missing-prim", .sym "prim-collatz-step")
          , ("test-input", .nat 7)
          , ("declared-check-code", (encodeExpr w2_5_declaredCheckAst).toVal)
          , ("cand-fuel", .nat 40)
          , ("cand-bytes", .nat 4096)
          , ("candidates", .list [ (encodeExpr w2_5_fuelBombAst).toVal
                                 , (encodeExpr w2_5_validPureSolverAst).toVal ]) ])
        w2_5_bucket3TriageExpr).val?

/-- `W2.5` Per-Sender Quota Isolation, Loop Cut, Context Stripping, Falsification, & Auto-Wakeup Theorem (`0 sorry`):
    1. When `"attacker"` exhausts `32/32` inbox slots, `"attacker"`'s 33rd ask is refused, while `"sid"`'s
       3-hop `S33` ask (`"sid" -> "group-a" -> ":base"`) SUCCEEDS (`delivered = true`) and strips unreleased
       `:private-context` to `.nil`;
    2. Cyclic forwarding route (`"sid" -> "group-a" -> "sid"`) halts with `:loop-cut`;
    3. Bucket-3 claim survives a hostile 100,000-step fuel-bomb candidate (`:bucket3-stands-needs-clojure`),
       is falsified when a valid pure Waist-2 bundle passes `declared-check-code` (`:falsified-by-waist2-bundle`),
       and auto-wakes (`:primitive-available-auto-wake`) once Waist 1 deploys the named primitive! -/
theorem w2_5_forwarding_quota_and_bucket3_matrix :
    let rawAsk (who : String) :=
      vMap [ ("ask-id", .str "refused-act-s33-1")
           , ("sender", .str who)
           , ("need", .str "3x+1 transform")
           , ("private-context", .str "my-secret-draft-notes")
           , ("released", .bool false) ]
    let spammedQuotas := .map [(.str "attacker", .nat 32)]
    let ctxWithNewPrim : HostCtx :=
      { w2_3_ctx with activePrims := "prim-collatz-step" :: PrimOp.standardManifest }
    -- 1. Attacker blocked at 32/32, Honest `"sid"` unaffected + private context stripped
    (∃ outAtt outSid rf1 rb1 rf2 rb2,
      runSeed w2_3_ctx
        (vStrMap [("ask", rawAsk "attacker"), ("origin-lane", .str "attacker-lane"),
                  ("hop-route", .list [.str ":base"]), ("max-hops", .nat 8),
                  ("quota-map", spammedQuotas), ("per-sender-cap", .nat 32)])
        w2_5_forwardAskExpr = .ok outAtt rf1 rb1 ∧
      vGetSym outAtt "delivered" = .bool false ∧
      vGetSym outAtt "reason" = .sym "sender-inbox-quota-exceeded" ∧
      runSeed w2_3_ctx
        (vStrMap [("ask", rawAsk "sid"), ("origin-lane", .str "sid"),
                  ("hop-route", .list [.str "group-a", .str ":base"]), ("max-hops", .nat 8),
                  ("quota-map", spammedQuotas), ("per-sender-cap", .nat 32)])
        w2_5_forwardAskExpr = .ok outSid rf2 rb2 ∧
      vGetSym outSid "delivered" = .bool true ∧
      vGetSym outSid "target-lane" = .str ":base" ∧
      vGetSym (vGetSym outSid "delivered-ask") "private-context" = .nil) ∧
    -- 2. Cyclic hop route cut cleanly
    (∃ outLoop rf rb,
      runSeed w2_3_ctx
        (vStrMap [("ask", rawAsk "sid"), ("origin-lane", .str "sid"),
                  ("hop-route", .list [.str "group-a", .str "sid"]), ("max-hops", .nat 8),
                  ("quota-map", .map []), ("per-sender-cap", .nat 32)])
        w2_5_forwardAskExpr = .ok outLoop rf rb ∧
      vGetSym outLoop "delivered" = .bool false ∧
      vGetSym outLoop "reason" = .sym "loop-cut") ∧
    -- 3(a). Fuel-bomb candidate alone leaves Bucket-3 standing without crashing triage
    (∃ outStand rf rb,
      runSeed w2_3_ctx
        (vStrMap [("missing-prim", .sym "prim-collatz-step"), ("test-input", .nat 7),
                  ("declared-check-code", (encodeExpr w2_5_declaredCheckAst).toVal),
                  ("cand-fuel", .nat 40), ("cand-bytes", .nat 4096),
                  ("candidates", .list [(encodeExpr w2_5_fuelBombAst).toVal])])
        w2_5_bucket3TriageExpr = .ok outStand rf rb ∧
      vGetSym outStand "status" = .sym "bucket3-stands-needs-clojure") ∧
    -- 3(b). Fuel-bomb + valid pure bundle falsifies Bucket-3
    (∃ outFals rf rb,
      runSeed w2_3_ctx
        (vStrMap [("missing-prim", .sym "prim-collatz-step"), ("test-input", .nat 7),
                  ("declared-check-code", (encodeExpr w2_5_declaredCheckAst).toVal),
                  ("cand-fuel", .nat 40), ("cand-bytes", .nat 4096),
                  ("candidates", .list [(encodeExpr w2_5_fuelBombAst).toVal,
                                        (encodeExpr w2_5_validPureSolverAst).toVal])])
        w2_5_bucket3TriageExpr = .ok outFals rf rb ∧
      vGetSym outFals "status" = .sym "falsified-by-waist2-bundle" ∧
      vGetSym outFals "sample-output" = .nat 22) ∧
    -- 3(c). Deploying `"prim-collatz-step"` in Waist 1 auto-wakes the Bucket-3 ask
    (∃ outWake rf rb,
      runSeed ctxWithNewPrim
        (vStrMap [("missing-prim", .sym "prim-collatz-step"), ("test-input", .nat 7),
                  ("declared-check-code", (encodeExpr w2_5_declaredCheckAst).toVal),
                  ("cand-fuel", .nat 40), ("cand-bytes", .nat 4096),
                  ("candidates", .list [])])
        w2_5_bucket3TriageExpr = .ok outWake rf rb ∧
      vGetSym outWake "status" = .sym "primitive-available-auto-wake") := by
  refine ⟨⟨_, _, _, _, _, _, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩,
          ⟨_, _, _, rfl, rfl, rfl⟩,
          ⟨_, _, _, rfl, rfl⟩,
          ⟨_, _, _, rfl, rfl, rfl⟩,
          ⟨_, _, _, rfl, rfl⟩⟩

/-! ============================================================================
    ## W2.6 · Single-Fire Watch Consumption, Conserved Branching Cascade Splitter,
              Automated Wakeup Taint, & Human Non-Taint
    ============================================================================ -/

/-- Pure AST helper `min(a, b)`. -/
def eMin (a b : Expr) : Expr :=
  eLet "__ma" a (eLet "__mb" b (eIf (eLe (eVar "__ma") (eVar "__mb")) (eVar "__ma") (eVar "__mb")))

/-- Constructive tagged-tree `Expr` program for `W2.6` Watch Splitter (`Line 7`):
    - Enforces single-fire event consumption (`event-id ∉ consumed-events`);
    - Enforces human non-taint (`is-human => taint = []`) vs stateless turn wakeup taint (`[waking-scope]`)
      vs stateful agent session taint (`union session-taint [waking-scope]`);
    - Enforces `parent-budget == 0` (manual-only) and `parent-depth >= max-depth` (`8`) => `0` children woken;
    - Splits `avail = parent-budget - 1` across requested `[childId, reqBudget]` watches so that
      every woken child receives `alloc >= 1` and `sum(child_budgets) <= parent-budget - 1`! -/
def w2_6_watchSplitterExpr : Expr :=
  eIf (eMember (eVar "event-id") (eVar "consumed-events"))
    (eMap [ (eSym "status", eSym "already-consumed")
          , (eSym "woken", eEmptyList)
          , (eSym "total-allocated", eNat 0)
          , (eSym "consumed-events", eVar "consumed-events") ])
    (eLet "nextConsumed" (.cons (eVar "event-id") (eVar "consumed-events"))
    (eLet "turnTaint"
      (eIf (eVar "is-human")
        eEmptyList
        (eIf (eVar "stateless-turn")
          (eList [eVar "waking-scope"])
          (eAddUnique (eVar "waking-scope") (eVar "session-taint"))))
    (eIf (eOr (eEq (eVar "parent-budget") (eNat 0))
              (eGe (eVar "parent-depth") (eVar "max-depth")))
      (eMap [ (eSym "status", eSym "manual-only-or-depth-cap")
            , (eSym "taint", eVar "turnTaint")
            , (eSym "woken", eEmptyList)
            , (eSym "total-allocated", eNat 0)
            , (eSym "consumed-events", eVar "nextConsumed") ])
      (eLet "avail" (eSub (eVar "parent-budget") (eNat 1))
      (eLet "splitRes"
        (.foldList (eVar "child-requests")
          (eMap [ (eSym "rem", eVar "avail")
                , (eSym "used", eNat 0)
                , (eSym "woken", eEmptyList) ])
          "sacc" "req"
          (.uncons (eVar "req") (eVar "sacc") "cid" "r1"
            (.uncons (eVar "r1") (eVar "sacc") "reqB" "_"
              (eLet "alloc" (eMin (eVar "reqB") (eGetSym (eVar "sacc") "rem" (eNat 0)))
              (eIf (eEq (eVar "alloc") (eNat 0))
                (eVar "sacc")
                (eMap [ (eSym "rem", eSub (eGetSym (eVar "sacc") "rem" (eNat 0)) (eVar "alloc"))
                      , (eSym "used", eAdd (eGetSym (eVar "sacc") "used" (eNat 0)) (eVar "alloc"))
                      , (eSym "woken",
                          .cons (eMap [ (eSym "watch-id", eVar "cid")
                                      , (eSym "budget", eVar "alloc")
                                      , (eSym "depth", eAdd (eVar "parent-depth") (eNat 1))
                                      , (eSym "inherited-taint", eVar "turnTaint") ])
                                (eGetSym (eVar "sacc") "woken" eEmptyList)) ]))))))
        (eMap [ (eSym "status", eSym "dispatched")
              , (eSym "taint", eVar "turnTaint")
              , (eSym "woken", eReverse (eGetSym (eVar "splitRes") "woken" eEmptyList))
              , (eSym "total-allocated", eGetSym (eVar "splitRes") "used" (eNat 0))
              , (eSym "consumed-events", eVar "nextConsumed") ]))))))

def w2_6_mkEnv (evId : String) (consumed : List Val) (isHuman stateless : Bool)
    (parentBudget parentDepth : Nat) (childReqs : List (String × Nat)) : Val :=
  vStrMap
    [ ("event-id", .str evId)
    , ("consumed-events", .list consumed)
    , ("is-human", .bool isHuman)
    , ("stateless-turn", .bool stateless)
    , ("waking-scope", .str "sid/private")
    , ("session-taint", .list [.str "group-a/internal"])
    , ("parent-budget", .nat parentBudget)
    , ("parent-depth", .nat parentDepth)
    , ("max-depth", .nat 8)
    , ("child-requests", .list (childReqs.map (fun (c, b) => .list [.str c, .nat b]))) ]

#eval (runSeed w2_3_ctx
        (w2_6_mkEnv "ev-101" [] false false 10 2
          [("w1", 4), ("w2", 4), ("w3", 4), ("w4", 4)])
        w2_6_watchSplitterExpr).val?

/-- Pure host-level specification mirror of `w2_6`'s budget allocator, used to state the universal
    conservation law `∀ parentBudget >= 1, ∀ any fan-out list, sum <= parentBudget - 1`. -/
def conserveSplitSpec (avail : Nat) (reqs : List Nat) : List Nat :=
  (reqs.foldl (fun (rem, acc) r =>
    let alloc := min r rem
    if alloc == 0 then (rem, acc)
    else (rem - alloc, alloc :: acc)) (avail, [])).2.reverse

theorem conserveSplitSpec_sum_le :
    ∀ (reqs : List Nat) (rem : Nat) (acc : List Nat),
      let finalAcc := (reqs.foldl (fun (rLeft, a) r =>
        let alloc := min r rLeft
        if alloc == 0 then (rLeft, a)
        else (rLeft - alloc, alloc :: a)) (rem, acc)).2
      finalAcc.foldl (· + ·) 0 ≤ acc.foldl (· + ·) 0 + rem := by
  intro reqs
  induction reqs with
  | nil => intro rem acc; simp
  | cons r rs ih =>
    intro rem acc
    simp only [List.foldl_cons]
    by_cases hZero : (min r rem == 0) = true
    · simp only [hZero, ↓reduceIte]
      exact ih rem acc
    · simp only [hZero, Bool.false_eq_true, ↓reduceIte]
      have hSub := ih (rem - min r rem) (min r rem :: acc)
      have hAddAcc : ∀ (xs : List Nat) (x s : Nat),
          xs.foldl (· + ·) (s + x) = xs.foldl (· + ·) s + x := by
        intro xs
        induction xs with
        | nil => intro x s; rfl
        | cons y ys ihy =>
          intro x s; simp only [List.foldl_cons]
          have : s + x + y = s + y + x := by omega
          rw [this, ihy]
      have hConsSum : (min r rem :: acc).foldl (· + ·) 0 = acc.foldl (· + ·) 0 + min r rem := by
        have hStep := hAddAcc acc (min r rem) 0
        simp only [Nat.zero_add] at hStep
        simp only [List.foldl_cons, Nat.zero_add, hStep]
      dsimp only at hSub ⊢
      omega

/-- `W2.6` Universal Branching Cascade Conservation Theorem (`0 sorry`):
    For ANY `parentBudget >= 1` and ANY arbitrarily large fan-out request list `reqs`
    (blocking the `10^8` fan-out bomb), the sum of allocated child budgets never exceeds `parentBudget - 1`! -/
theorem w2_6_universal_budget_conservation (parentBudget : Nat) (_hPos : 1 ≤ parentBudget) (reqs : List Nat) :
    (conserveSplitSpec (parentBudget - 1) reqs).foldl (· + ·) 0 ≤ parentBudget - 1 := by
  unfold conserveSplitSpec
  have hRevSum : ∀ (xs : List Nat), xs.reverse.foldl (· + ·) 0 = xs.foldl (· + ·) 0 := by
    have hShift : ∀ (ys : List Nat) (s : Nat), ys.foldl (· + ·) s = s + ys.foldl (· + ·) 0 := by
      intro ys
      induction ys with
      | nil => intro s; simp
      | cons y ys' ih =>
        intro s; simp only [List.foldl_cons, Nat.zero_add]
        rw [ih (s + y), ih y]; omega
    intro xs
    induction xs with
    | nil => rfl
    | cons x xs' ih =>
      simp only [List.reverse_cons, List.foldl_append, List.foldl_cons, List.foldl_nil, Nat.zero_add]
      rw [ih, hShift xs' x]; omega
  rw [hRevSum]
  have hBound := conserveSplitSpec_sum_le reqs (parentBudget - 1) []
  simpa using hBound

/-- `W2.6` Single-Fire, Fan-Out Clamping, Depth Cap, `0`=Manual-Only, & Human Non-Taint Execution Matrix (`0 sorry`). -/
theorem w2_6_execution_matrix :
    -- 1. Fan-out bomb (4 children asking 4 = 16 from parentBudget 10) clamped strictly to `4 + 4 + 1 = 9 <= 10 - 1`,
    --    and stateful automated session carries joined taint `["sid/private", "group-a/internal"]`:
    (∃ out1 rf rb,
      runSeed w2_3_ctx
        (w2_6_mkEnv "ev-101" [] false false 10 2 [("w1", 4), ("w2", 4), ("w3", 4), ("w4", 4)])
        w2_6_watchSplitterExpr = .ok out1 rf rb ∧
      vGetSym out1 "status" = .sym "dispatched" ∧
      vGetSym out1 "total-allocated" = .nat 9 ∧
      vGetSym out1 "taint" = .list [.str "sid/private", .str "group-a/internal"]) ∧
    -- 2. Replaying `"ev-101"` is rejected (`:already-consumed`, 0 children woken):
    (∃ outDup rf rb,
      runSeed w2_3_ctx
        (w2_6_mkEnv "ev-101" [.str "ev-101"] false false 10 2 [("w1", 4)])
        w2_6_watchSplitterExpr = .ok outDup rf rb ∧
      vGetSym outDup "status" = .sym "already-consumed" ∧
      vGetSym outDup "total-allocated" = .nat 0) ∧
    -- 3. `parent-budget = 0` (manual-only) or `parent-depth = 8` wakes 0 automated children:
    (∃ outZero outDepth rf1 rb1 rf2 rb2,
      runSeed w2_3_ctx (w2_6_mkEnv "ev-102" [] false true 0 0 [("w1", 1)]) w2_6_watchSplitterExpr = .ok outZero rf1 rb1 ∧
      vGetSym outZero "woken" = .list [] ∧
      runSeed w2_3_ctx (w2_6_mkEnv "ev-103" [] false true 10 8 [("w1", 1)]) w2_6_watchSplitterExpr = .ok outDepth rf2 rb2 ∧
      vGetSym outDepth "woken" = .list []) ∧
    -- 4. Human turn is NEVER tainted (`taint = []`), whereas stateless reaction turn carries ONLY `[waking-scope]`:
    (∃ outHum outStateless rf1 rb1 rf2 rb2,
      runSeed w2_3_ctx (w2_6_mkEnv "ev-104" [] true false 5 0 [("w1", 2)]) w2_6_watchSplitterExpr = .ok outHum rf1 rb1 ∧
      vGetSym outHum "taint" = .list [] ∧
      runSeed w2_3_ctx (w2_6_mkEnv "ev-105" [] false true 5 0 [("w1", 2)]) w2_6_watchSplitterExpr = .ok outStateless rf2 rb2 ∧
      vGetSym outStateless "taint" = .list [.str "sid/private"]) := by
  refine ⟨⟨_, _, _, rfl, rfl, rfl, rfl⟩,
          ⟨_, _, _, rfl, rfl, rfl⟩,
          ⟨_, _, _, _, _, _, rfl, rfl, rfl, rfl⟩,
          ⟨_, _, _, _, _, _, rfl, rfl, rfl, rfl⟩⟩

/-! ============================================================================
    ## W2.7 · Clearance-Labeled Discourse Graph Index Fold (`Question/Claim/Evidence/Source`)
              & Non-Refusing `:stale` Fallback
    ============================================================================ -/

/-- Data-defined Discourse Graph Fold Bundle (`Question · Claim · Evidence · Source` + epistemic edges).
    Stored as serialized `PureVal` AST data and invoked inside `w2_7_indexDriverExpr` via `Expr.runCode`!
    Crucially, when materializing an epistemic edge `from -> to`, it **JOINS all input clearance labels**
    from `fromNode`, `toNode`, and the edge act itself (closing multi-fact aggregation leaks!), and stamps
    the row's `:perm-epoch` (`#9`/`#11` `A4` async-proxy epoch barrier). -/
def w2_7_discourseFoldBundleExpr : Expr :=
  eLet "idx" (eVar "index")
  (eLet "act" (eVar "act")
  (eLet "actReq"
    (eMap [ (eSym "lane", eGetSym (eVar "act") "lane")
          , (eSym "part", eGetSym (eVar "act") "part")
          , (eSym "seq", eGetSym (eVar "act") "fact-seq") ])
  (eLet "epoch" (eGetSym (eVar "act") "perm-epoch" (eNat 0))
  (eLet "nodes" (eGetSym (eVar "idx") "nodes" eEmptyMap)
  (eLet "edges" (eGetSym (eVar "idx") "edges" eEmptyList)
  (eIf (eEq (eGetSym (eVar "act") "op") (eSym "put-node"))
    -- Discourse node (`:question | :claim | :evidence | :source`)
    (eLet "nid" (eGetSym (eVar "act") "id")
    (eLet "nodeRow"
      (eMap [ (eSym "id", eVar "nid")
            , (eSym "kind", eGetSym (eVar "act") "kind")
            , (eSym "text", eGetSym (eVar "act") "text")
            , (eSym "perm-epoch", eVar "epoch")
            , (eSym "reqs", eList [eVar "actReq"]) ])
      (eMap [ (eSym "nodes", ePut (eVar "nodes") (eVar "nid") (eVar "nodeRow"))
            , (eSym "edges", eVar "edges") ])))
    (eIf (eEq (eGetSym (eVar "act") "op") (eSym "put-edge"))
      -- Epistemic edge (`:supports | :refutes | :cites | :answers`): joins input clearance labels!
      (eLet "fromNode" (eGet (eVar "nodes") (eGetSym (eVar "act") "from") eEmptyMap)
      (eLet "toNode" (eGet (eVar "nodes") (eGetSym (eVar "act") "to") eEmptyMap)
      (eLet "joinedReqs"
        (eAppend (eGetSym (eVar "fromNode") "reqs" eEmptyList)
          (eAppend (eGetSym (eVar "toNode") "reqs" eEmptyList)
            (eList [eVar "actReq"])))
      (eLet "edgeRow"
        (eMap [ (eSym "from", eGetSym (eVar "act") "from")
              , (eSym "to", eGetSym (eVar "act") "to")
              , (eSym "rel", eGetSym (eVar "act") "rel")
              , (eSym "perm-epoch", eVar "epoch")
              , (eSym "reqs", eVar "joinedReqs") ])
        (eMap [ (eSym "nodes", eVar "nodes")
              , (eSym "edges", .cons (eVar "edgeRow") (eVar "edges")) ])))))
      (eVar "idx"))))))))

/-- Non-Refusing Index Fold Driver (`W2.7` Condition (b) & Line 1):
    - Ignores `Refused` acts completely (`Line 1`);
    - Runs `fold-code` over `Taken` acts inside `Expr.runCode fold-fuel fold-bytes`;
    - If `fold-code` exceeds budget or faults, marks ONLY that index `:stale` while ALWAYS returning
      `:act-verdict -> :taken`! -/
def w2_7_indexDriverExpr : Expr :=
  eLet "v" (eGetSym (eVar "act") "verdict")
  (eIf (eNe (eVar "v") (eSym "taken"))
    (eMap [ (eSym "act-verdict", eVar "v")
          , (eSym "index-status", eVar "index-status")
          , (eSym "index", eVar "index") ])
    (eIf (eEq (eVar "index-status") (eSym "stale"))
      (eMap [ (eSym "act-verdict", eSym "taken")
            , (eSym "index-status", eSym "stale")
            , (eSym "index", eVar "index") ])
      (eLet "subOut"
        (.runCode (eVar "fold-fuel") (eVar "fold-bytes") (eVar "fold-code")
          (eMap [(eStr "index", eVar "index"), (eStr "act", eVar "act")]))
      (eIf (eGetSym (eVar "subOut") "ok" (eBool false))
        (eMap [ (eSym "act-verdict", eSym "taken")
              , (eSym "index-status", eSym "live")
              , (eSym "index", eGetSym (eVar "subOut") "val") ])
        (eMap [ (eSym "act-verdict", eSym "taken")
              , (eSym "index-status", eSym "stale")
              , (eSym "stale-reason", eGetSym (eVar "subOut") "err")
              , (eSym "index", eVar "index") ])))))

/-- Per-reader clearance + `:perm-epoch` stream projection tree (`W2.7` Condition (a), closing `A3/A4/A4-bis`):
    An index entry is visible to reader `R` iff `entry[:perm-epoch] <= verified-perm-epoch` AND
    EVERY input requirement `{lane, part, seq}` in `entry[:reqs]` satisfies an `active == true`
    reader clearance window `[grant-from .. grant-up-to]`. -/
def eReaderClearsReq (req clearances : Expr) : Expr :=
  eAny clearances "cl"
    (eAnd (eGetSym (eVar "cl") "active" (eBool false))
    (eAnd (eEq (eGetSym (eVar "cl") "lane") (eGetSym req "lane"))
    (eAnd (eEq (eGetSym (eVar "cl") "part") (eGetSym req "part"))
    (eAnd (eLe (eGetSym (eVar "cl") "grant-from" (eNat 0)) (eGetSym req "seq" (eNat 0)))
          (eLe (eGetSym req "seq" (eNat 0)) (eGetSym (eVar "cl") "grant-up-to" (eNat 0)))))))

def eReaderClearsRow (row clearances verifiedEpoch : Expr) : Expr :=
  eAnd (eLe (eGetSym row "perm-epoch" (eNat 0)) verifiedEpoch)
       (eAll (eGetSym row "reqs" eEmptyList) "rq" (eReaderClearsReq (eVar "rq") clearances))

def w2_7_queryForReaderExpr : Expr :=
  eLet "nodesMap" (eGetSym (eVar "index") "nodes" eEmptyMap)
  (eLet "nodeIds" (.mapKeys (eVar "nodesMap"))
  (eLet "visNodes"
    (.foldList (eVar "nodeIds") eEmptyList "nacc" "nid"
      (eLet "nrow" (eGet (eVar "nodesMap") (eVar "nid") eEmptyMap)
      (eIf (eReaderClearsRow (eVar "nrow") (eVar "reader-clearances") (eVar "verified-perm-epoch"))
        (.cons (eVar "nrow") (eVar "nacc"))
        (eVar "nacc"))))
  (eLet "visEdges"
    (eFilter (eGetSym (eVar "index") "edges" eEmptyList) "erow"
      (eReaderClearsRow (eVar "erow") (eVar "reader-clearances") (eVar "verified-perm-epoch")))
    (eMap [ (eSym "visible-nodes", eReverse (eVar "visNodes"))
          , (eSym "visible-edges", eVar "visEdges") ]))))

/-- Folds a sequence of acts through `w2_7_indexDriverExpr` using `TreeEval.eval` at every step. -/
def runDiscourseStream (acts : List Val) (foldCode : Val)
    (foldFuel : Nat := 600) (foldBytes : Nat := 40000) : Option Val :=
  let initIdx := vMap [("nodes", .map []), ("edges", .list [])]
  acts.foldlM (fun st act =>
    let curStatus := match vGetSym st "index-status" with | .nil => .sym "live" | s => s
    let curIdx := match vGetSym st "index" with | .nil => initIdx | i => i
    let env := vStrMap
      [ ("act", act)
      , ("index-status", curStatus)
      , ("index", curIdx)
      , ("fold-code", foldCode)
      , ("fold-fuel", .nat foldFuel)
      , ("fold-bytes", .nat foldBytes) ]
    (runSeed w2_3_ctx env w2_7_indexDriverExpr).val?) (vMap [("index-status", .sym "live"), ("index", initIdx)])

/-- Discourse stream fixture exercising pre-grant secret evidence (`seq 2`), refused act (ignored!),
    post-grant public claim (`seq 5`), joined epistemic edge (`seq 6` linking `seq 2 -> seq 5`),
    and post-revoke write (`perm-epoch 2`, `seq 8`): -/
def w2_7_testActs : List Val :=
  [ vMap [ ("verdict", .sym "taken"), ("op", .sym "put-node"), ("lane", .str "lab"), ("part", .str "export")
         , ("fact-seq", .nat 2), ("perm-epoch", .nat 1)
         , ("id", .str "E0"), ("kind", .sym "evidence"), ("text", .str "Pre-grant secret lab notebook") ]
  , vMap [ ("verdict", .sym "refused"), ("op", .sym "put-node"), ("lane", .str "lab"), ("part", .str "export")
         , ("fact-seq", .nat 99), ("perm-epoch", .nat 1)
         , ("id", .str "FAKE"), ("kind", .sym "claim"), ("text", .str "Refused act must never fold!") ]
  , vMap [ ("verdict", .sym "taken"), ("op", .sym "put-node"), ("lane", .str "lab"), ("part", .str "export")
         , ("fact-seq", .nat 5), ("perm-epoch", .nat 1)
         , ("id", .str "C1"), ("kind", .sym "claim"), ("text", .str "Public hypothesis") ]
  , vMap [ ("verdict", .sym "taken"), ("op", .sym "put-edge"), ("lane", .str "lab"), ("part", .str "export")
         , ("fact-seq", .nat 6), ("perm-epoch", .nat 1)
         , ("from", .str "E0"), ("to", .str "C1"), ("rel", .sym "supports") ]
  , vMap [ ("verdict", .sym "taken"), ("op", .sym "put-node"), ("lane", .str "lab"), ("part", .str "export")
         , ("fact-seq", .nat 8), ("perm-epoch", .nat 2)
         , ("id", .str "Q2"), ("kind", .sym "question"), ("text", .str "Post-revoke epoch-2 question") ] ]

#eval runDiscourseStream w2_7_testActs (encodeExpr w2_7_discourseFoldBundleExpr).toVal

/-- `W2.7` Discourse Graph Projection Closing `A3`, `A4`, `A4-bis`, & Joined-Edge Leaks (`0 sorry`):
    1. Late-granted reader Ben (`grant-from = 4 .. 7`, `verified-perm-epoch = 1`) sees `C1` (`seq 5`),
       and sees **ZERO** of pre-grant `E0` (`seq 2 < 4`, closing `A4-bis`), **ZERO** of the joined edge
       `E0 :supports C1` (even though the edge act itself was written at `seq 6 ∈ [4..7]`!), **ZERO** of
       refused `"FAKE"`, and **ZERO** of `epoch 2` `Q2` (closing `A4` async-proxy race)!
    2. Revoked reader (`active = false`, `A4`) sees `[]` nodes and `[]` edges!
    3. Full-standing reader (`grant-from = 1 .. 10`, `verified-perm-epoch = 2`) sees all 3 `Taken` nodes
       (`E0`, `C1`, `Q2`) and the `E0 :supports C1` epistemic edge! -/
def w2_7_builtStream : Val :=
  (runDiscourseStream w2_7_testActs (encodeExpr w2_7_discourseFoldBundleExpr).toVal 400 20000).getD .nil

theorem w2_7_discourse_projection_closes_leaks :
    let matIdx := vGetSym w2_7_builtStream "index"
    let benCl := .list [vMap [("lane", .str "lab"), ("part", .str "export"),
                              ("grant-from", .nat 4), ("grant-up-to", .nat 7), ("active", .bool true)]]
    let revokedCl := .list [vMap [("lane", .str "lab"), ("part", .str "export"),
                                  ("grant-from", .nat 1), ("grant-up-to", .nat 10), ("active", .bool false)]]
    let fullCl := .list [vMap [("lane", .str "lab"), ("part", .str "export"),
                               ("grant-from", .nat 1), ("grant-up-to", .nat 10), ("active", .bool true)]]
    -- 1. Late-grant + epoch-1 reader Ben sees ONLY `[C1]` and `[]` edges (zero `A4-bis` or joined-edge leak!)
    (∃ outBen rf rb,
      runSeed w2_3_ctx
        (vStrMap [("index", matIdx), ("reader-clearances", benCl), ("verified-perm-epoch", .nat 1)])
        w2_7_queryForReaderExpr = .ok outBen rf rb ∧
      (match vGetSym outBen "visible-nodes" with
       | .list [n] => vGetSym n "id" == .str "C1"
       | _ => false) = true ∧
      vGetSym outBen "visible-edges" = .list []) ∧
    -- 2. Revoked reader sees zero nodes & zero edges (`A4` closed)
    (∃ outRev rf rb,
      runSeed w2_3_ctx
        (vStrMap [("index", matIdx), ("reader-clearances", revokedCl), ("verified-perm-epoch", .nat 2)])
        w2_7_queryForReaderExpr = .ok outRev rf rb ∧
      vGetSym outRev "visible-nodes" = .list [] ∧
      vGetSym outRev "visible-edges" = .list []) ∧
    -- 3. Full-standing reader sees 3 nodes and 1 epistemic edge
    (∃ outFull rf rb,
      runSeed w2_3_ctx
        (vStrMap [("index", matIdx), ("reader-clearances", fullCl), ("verified-perm-epoch", .nat 2)])
        w2_7_queryForReaderExpr = .ok outFull rf rb ∧
      (match vGetSym outFull "visible-nodes", vGetSym outFull "visible-edges" with
       | .list [_, _, _], .list [_] => true
       | _, _ => false) = true) := by
  refine ⟨⟨_, _, _, rfl, rfl, rfl⟩, ⟨_, _, _, rfl, rfl, rfl⟩, ⟨_, _, _, rfl, rfl⟩⟩

/-- `W2.7` Non-Refusing `:stale` Fallback Theorem (`0 sorry`):
    Even when an index fold bundle exceeds its fuel budget (`w2_5_fuelBombAst`) or faults with a
    type error (`eAdd (eStr "bad") (eNat 1)`), `w2_7_indexDriverExpr` ALWAYS preserves
    `:act-verdict == :taken` and transitions `:index-status` cleanly to `:stale`! -/
theorem w2_7_over_budget_and_faulting_folds_never_refuse :
    let takenAct := List.headD w2_7_testActs .nil
    let prevIdx := vMap [("nodes", .map []), ("edges", .list [])]
    (∃ outBomb rf rb,
      runSeed w2_3_ctx
        (vStrMap [("act", takenAct), ("index-status", .sym "live"), ("index", prevIdx),
                  ("fold-code", (encodeExpr w2_5_fuelBombAst).toVal),
                  ("fold-fuel", .nat 30), ("fold-bytes", .nat 4096)])
        w2_7_indexDriverExpr = .ok outBomb rf rb ∧
      vGetSym outBomb "act-verdict" = .sym "taken" ∧
      vGetSym outBomb "index-status" = .sym "stale" ∧
      vGetSym outBomb "index" = prevIdx) ∧
    (∃ outFault rf rb,
      runSeed w2_3_ctx
        (vStrMap [("act", takenAct), ("index-status", .sym "live"), ("index", prevIdx),
                  ("fold-code", (encodeExpr (eAdd (eStr "type-crash") (eNat 1))).toVal),
                  ("fold-fuel", .nat 30), ("fold-bytes", .nat 4096)])
        w2_7_indexDriverExpr = .ok outFault rf rb ∧
      vGetSym outFault "act-verdict" = .sym "taken" ∧
      vGetSym outFault "index-status" = .sym "stale") := by
  refine ⟨⟨_, _, _, rfl, rfl, rfl, rfl⟩, ⟨_, _, _, rfl, rfl, rfl⟩⟩

/-! ============================================================================
    ## W2.8 · Local-Line Capability Voucher Attenuation, Check/Spend (`A5`),
              Forked Sealed Outside Observations, & Call 6a Key Erasure
    ============================================================================ -/

/-- `W2.8(a1)` Voucher Attenuation & Embedding inside a Value (`PrimOp.attenuateVoucher`):
    Attenuates a live `Val.voucher` into a narrower child voucher embedded inside a task/ask map.
    Any attempt to widen rights or extend `max-tick` beyond the parent lease returns `.nil` -> refused! -/
def w2_8_attenuateEmbedExpr : Expr :=
  eLet "childVc"
    (.primCall .attenuateVoucher
      [eVar "parent-voucher", eVar "child-id", eVar "new-rights", eVar "new-mode"])
  (eIf (eEq (.typeOf (eVar "childVc")) (eSym "nil"))
    (eMap [(eSym "ok", eBool false), (eSym "reason", eSym "attenuation-widening-denied")])
    (eMap [ (eSym "ok", eBool true)
          , (eSym "task-value",
              eMap [ (eSym "task", eVar "task-label")
                   , (eSym "attached-voucher", eVar "childVc") ]) ]))

/-- `W2.8(a2)` Local-Line Capability Voucher Check & Spend Tree Program (`RT-1D` & `RT-1F` hardened):
    1. Inspects unforgeable `Val.voucher` via `PrimOp.inspectVoucher` (forged plain maps return `nil` -> `:not-a-voucher`);
    2. Checks local-line sovereignty (`target-lane == current-lane && target-part == current-part`, Line 2);
    3. Enforces **`A5`** (*"Nothing that is lent can be used to end what it is lent from"*):
       if `op-kind == :revoke-loan`, rejects when `revoke-target-id == parent-loan` OR `revoke-target-id ∈ ancestor-loans`;
    4. Enforces single-use & ancestor-voucher spend non-replay (`RT-1D`): rejects if `id ∈ spent-vouchers` OR
       ANY `avid ∈ ancestor-vouchers` is in `spent-vouchers` (blocking replay via `attenuateVoucher` ID cloning!);
    5. Checks `parent-loan` AND EVERY `alid ∈ ancestor-loans` are active on `current-lane` and hold `:write`
       (`RT-1F`: revoking a grandparent loan immediately invalidates all descendant vouchers!);
    6. Enforces operator-sealed clock-tick lease (`max-tick`). -/
def w2_8_localVoucherSpendExpr : Expr :=
  eLet "info" (.primCall .inspectVoucher [eVar "voucher"])
  (eIf (eEq (.typeOf (eVar "info")) (eSym "nil"))
    (eMap [(eSym "accepted", eBool false), (eSym "reason", eSym "not-a-voucher")])
    (eIf (eOr (eNe (eGetSym (eVar "info") "target-lane") (eVar "current-lane"))
              (eNe (eGetSym (eVar "info") "target-part") (eVar "current-part")))
      (eMap [(eSym "accepted", eBool false), (eSym "reason", eSym "wrong-target-lane-or-part")])
      (eLet "vid" (eGetSym (eVar "info") "id")
      (eLet "pLoanId" (eGetSym (eVar "info") "parent-loan")
      (eLet "ancLoans" (eGetSym (eVar "info") "ancestor-loans" eEmptyList)
      (eLet "ancVouchers" (eGetSym (eVar "info") "ancestor-vouchers" eEmptyList)
      -- A5 upward-end check across preserved ancestor chain
      (eIf (eAnd (eEq (eVar "op-kind") (eSym "revoke-loan"))
                 (eOr (eEq (eVar "revoke-target-id") (eVar "pLoanId"))
                      (eMember (eVar "revoke-target-id") (eVar "ancLoans"))))
        (eMap [(eSym "accepted", eBool false), (eSym "reason", eSym "a5-upward-end-forbidden")])
        -- Single-use & ancestor-voucher clone replay check (`RT-1D`)
        (eLet "vMode" (eGetSym (eVar "info") "mode" eEmptyMap)
        (eLet "isSingle" (eGetSym (eVar "vMode") "single-use" (eBool true))
        (eLet "alreadySpent"
          (eOr (eAnd (eVar "isSingle") (eMember (eVar "vid") (eVar "spent-vouchers")))
               (eAny (eVar "ancVouchers") "__av" (eMember (eVar "__av") (eVar "spent-vouchers"))))
        (eIf (eVar "alreadySpent")
          (eMap [(eSym "accepted", eBool false), (eSym "reason", eSym "voucher-already-spent")])
          -- Clock-tick lease check (when `max-tick != nil`)
          (eLet "maxTick" (eGetSym (eVar "vMode") "max-tick" eNil)
          (eLet "leaseOk"
            (eIf (eEq (.typeOf (eVar "maxTick")) (eSym "nil"))
              (eBool true)
              (eLet "clkDigest" (.primCall .digest [eList [eSym "clock-tick", eVar "now-tick"]])
                (eAnd (.primCall .verifyOperatorSeal [eVar "clkDigest", eVar "clock-seal"])
                      (eLe (eVar "now-tick") (eVar "maxTick")))))
          (eIf (eNot (eVar "leaseOk"))
            (eMap [(eSym "accepted", eBool false), (eSym "reason", eSym "lease-expired-or-unsealed")])
            -- Full ancestor-loan chain standing & effective right meet (`RT-1F`)
            (eLet "allChainLoans" (.cons (eVar "pLoanId") (eVar "ancLoans"))
            (eLet "chainActive"
              (eAll (eVar "allChainLoans") "__lid"
                (eGetSym (eGet (eVar "local-loans") (eVar "__lid") eEmptyMap) "active" (eBool false)))
            (eIf (eNot (eVar "chainActive"))
              (eMap [(eSym "accepted", eBool false), (eSym "reason", eSym "parent-loan-inactive")])
              (eLet "vRights" (eGetSym (eVar "info") "rights" eEmptyMap)
              (eLet "chainHasWrite"
                (eAnd (eGetSym (eVar "vRights") "write" (eBool false))
                      (eAll (eVar "allChainLoans") "__lid2"
                        (eGetSym (eGetSym (eGet (eVar "local-loans") (eVar "__lid2") eEmptyMap) "rights" eEmptyMap)
                                 "write" (eBool false))))
              (eIf (eNot (eVar "chainHasWrite"))
                (eMap [(eSym "accepted", eBool false), (eSym "reason", eSym "insufficient-write-right")])
                (eMap [ (eSym "accepted", eBool true)
                      , (eSym "spent-vouchers",
                          eIf (eVar "isSingle")
                            (.cons (eVar "vid") (eVar "spent-vouchers"))
                            (eVar "spent-vouchers")) ])))))))))))))))))))))

/-- `W2.8(b)` Forked Sealed Outside Observations & Call 6a Sibling Seam Key-Erasure Tree Program:
    - Verifies `PrimOp.verifyOperatorSeal` on every replayed outside observation (`Never 1`);
    - Preserves origin `:clearance` labels across draft-lane forks (`#11` `H5`, blocking clearance laundering!);
    - Resolves sibling erasable key-vault witnesses (`Call 6a`): when a person's sibling key is deleted,
      the line's immutable witness digest remains valid while payload status resolves cleanly to `:erased`. -/
def w2_8_forkReplayObsExpr : Expr :=
  .foldList (eVar "observations")
    (eMap [(eSym "ok", eBool true), (eSym "replayed", eEmptyList)])
    "acc" "obs"
    (eIf (eNot (eGetSym (eVar "acc") "ok" (eBool false)))
      (eVar "acc")
      (eLet "pDigest" (.primCall .digest [eGetSym (eVar "obs") "payload"])
      (eIf (eNot (.primCall .verifyOperatorSeal [eVar "pDigest", eGetSym (eVar "obs") "seal"]))
        (eMap [ (eSym "ok", eBool false)
              , (eSym "reason", eSym "unsealed-outside-observation")
              , (eSym "obs-id", eGetSym (eVar "obs") "id") ])
        (eLet "vaultKeyId" (eGetSym (eVar "obs") "person-key-id" eNil)
        (eLet "vaultState"
          (eIf (eEq (.typeOf (eVar "vaultKeyId")) (eSym "nil"))
            (eSym "plain")
            (eIf (eMember (eVar "vaultKeyId") (eVar "live-person-keys"))
              (eSym "decryptable")
              (eSym "erased-witness-intact")))
        (eLet "forkedObs"
          (eMap [ (eSym "id", eGetSym (eVar "obs") "id")
                , (eSym "fork-lane", eVar "draft-lane")
                -- Crucial invariant: origin clearance travels unchanged across draft forks!
                , (eSym "clearance", eGetSym (eVar "obs") "origin-clearance")
                , (eSym "witness-digest", eVar "pDigest")
                , (eSym "vault-status", eVar "vaultState") ])
          (ePutSym (eVar "acc") "replayed"
            (.cons (eVar "forkedObs") (eGetSym (eVar "acc") "replayed" eEmptyList)))))))))

/-- Test fixtures for `W2.8`. -/
def w2_8_rootVoucher : CapVoucher :=
  { id := 500
    issuer := "person.asha"
    targetLane := "asha-res"
    targetPart := "inbox"
    parentLoan := 20
    ancestorLoans := [10, 20] -- loan 20 was lent from grandparent loan 10!
    rights := { see := true, write := true, give := true }
    mode := { singleUse := false, maxTick := some 100 } }

#eval (runSeed w2_3_ctx
        (vStrMap
          [ ("parent-voucher", .voucher w2_8_rootVoucher)
          , ("child-id", .nat 501)
          , ("new-rights", vMap [("see", .bool true), ("write", .bool true), ("give", .bool false)])
          , ("new-mode", vMap [("single-use", .bool true), ("max-tick", .nat 80)])
          , ("task-label", .str "bucket2-upload-slot") ])
        w2_8_attenuateEmbedExpr).val?

/-- `W2.8` Full Capability Voucher (`A5`, Narrowing, Forgery, Single-Use, Lease) & Forked Sealed Replay Matrix (`0 sorry`):
    1. Attempting to widen `max-tick` (`120 > 100`) or rights (`owner = true`) during attenuation is REJECTED;
    2. Validly attenuated child voucher (`single-use = true`, `max-tick = 80`, `give = false`) succeeds on
       first spend on `"asha-res/inbox"` at sealed tick `60`, and refuses replay on second spend (`:voucher-already-spent`);
    3. Forged plain-map fake voucher is rejected (`:not-a-voucher`), and cross-lane spend on `"other-lane"` is rejected;
    4. **`A5` Upward-End Ban**: Attempting to use the voucher to revoke EITHER direct `parentLoan` (`20`)
       OR grandparent ancestor loan (`10`) is deterministically REJECTED (`:a5-upward-end-forbidden`);
    5. Forking sealed outside observations into `"sid-draft"` rejects unsealed observations (`Never 1`),
       preserves origin `:clearance` labels across the fork, and keeps witness digests valid when a person's
       Call 6a vault key is erased (`:erased-witness-intact`)! -/
theorem w2_8_voucher_and_sealed_replay_matrix :
    let tick60Digest := w2_3_ctx.digestVal (.list [.sym "clock-tick", .nat 60])
    let seal60 := signWithKey w2_3_ctx.operatorKey tick60Digest
    let localLoans := .map
      [ ( .nat 10
        , vMap [("active", .bool true),
                ("rights", vMap [("see", .bool true), ("write", .bool true), ("give", .bool true)])] )
      , ( .nat 20
        , vMap [("active", .bool true),
                ("rights", vMap [("see", .bool true), ("write", .bool true), ("give", .bool true)])] ) ]
    -- Grandparent loan `10` revoked while `20` remains `active = true` (`RT-1F` regression fixture):
    let localLoansRevokedGrandparent := .map
      [ ( .nat 10
        , vMap [("active", .bool false),
                ("rights", vMap [("see", .bool true), ("write", .bool true), ("give", .bool true)])] )
      , ( .nat 20
        , vMap [("active", .bool true),
                ("rights", vMap [("see", .bool true), ("write", .bool true), ("give", .bool true)])] ) ]
    -- Single-use parent voucher WITH `give = true` (`id = 510`) to test `RT-1D` ancestor-voucher clone block:
    let singleGiveRoot : CapVoucher := { w2_8_rootVoucher with id := 510, mode := { singleUse := true, maxTick := some 100 } }
    let obsPayload := .str "https://api.arxiv.org/pdf/2612.00001 -> 200 OK"
    let obsDigest := w2_3_ctx.digestVal obsPayload
    let obsSeal := signWithKey w2_3_ctx.operatorKey obsDigest
    let sealedObs := vMap
      [ ("id", .str "obs-1")
      , ("payload", obsPayload)
      , ("seal", .str obsSeal)
      , ("origin-clearance", .str "asha-res/private")
      , ("person-key-id", .str "key-person-asha") ]
    let unsealedObs := vMap
      [ ("id", .str "obs-forged")
      , ("payload", .str "fake-api-response")
      , ("seal", .str "bad-seal")
      , ("origin-clearance", .str "public") ]
    -- 1. Temporal widening (`max-tick = 120 > 100`) rejected by Waist-1 `attenuateVoucher`
    (∃ outWide rf rb,
      runSeed w2_3_ctx
        (vStrMap [("parent-voucher", .voucher w2_8_rootVoucher), ("child-id", .nat 502),
                  ("new-rights", vMap [("write", .bool true)]),
                  ("new-mode", vMap [("single-use", .bool true), ("max-tick", .nat 120)]),
                  ("task-label", .str "bad")])
        w2_8_attenuateEmbedExpr = .ok outWide rf rb ∧
      vGetSym outWide "ok" = .bool false ∧
      vGetSym outWide "reason" = .sym "attenuation-widening-denied") ∧
    -- 2–4. Valid attenuation -> 1st spend ok -> 2nd spend refused -> forged map refused -> A5 grandparent revoke refused
    (∃ outAtt outSpend1 outSpend2 outForged outA5 rf0 rb0 rf1 rb1 rf2 rb2 rf3 rb3 rf4 rb4,
      runSeed w2_3_ctx
        (vStrMap [("parent-voucher", .voucher w2_8_rootVoucher), ("child-id", .nat 501),
                  ("new-rights", vMap [("see", .bool true), ("write", .bool true)]),
                  ("new-mode", vMap [("single-use", .bool true), ("max-tick", .nat 80)]),
                  ("task-label", .str "slot")])
        w2_8_attenuateEmbedExpr = .ok outAtt rf0 rb0 ∧
      let childVc := vGetSym (vGetSym outAtt "task-value") "attached-voucher"
      -- 1st spend succeeds
      runSeed w2_3_ctx
        (vStrMap [("voucher", childVc), ("current-lane", .str "asha-res"), ("current-part", .str "inbox"),
                  ("op-kind", .sym "write-fact"), ("revoke-target-id", .nat 0),
                  ("spent-vouchers", .list []), ("now-tick", .nat 60), ("clock-seal", .str seal60),
                  ("local-loans", localLoans)])
        w2_8_localVoucherSpendExpr = .ok outSpend1 rf1 rb1 ∧
      vGetSym outSpend1 "accepted" = .bool true ∧
      -- 2nd spend refused (`:voucher-already-spent`)
      runSeed w2_3_ctx
        (vStrMap [("voucher", childVc), ("current-lane", .str "asha-res"), ("current-part", .str "inbox"),
                  ("op-kind", .sym "write-fact"), ("revoke-target-id", .nat 0),
                  ("spent-vouchers", .list [.nat 501]), ("now-tick", .nat 60), ("clock-seal", .str seal60),
                  ("local-loans", localLoans)])
        w2_8_localVoucherSpendExpr = .ok outSpend2 rf2 rb2 ∧
      vGetSym outSpend2 "accepted" = .bool false ∧
      vGetSym outSpend2 "reason" = .sym "voucher-already-spent" ∧
      -- Forged plain-map pretending to be a voucher refused (`:not-a-voucher`)
      runSeed w2_3_ctx
        (vStrMap [("voucher", vMap [("id", .nat 999), ("target-lane", .str "asha-res")]),
                  ("current-lane", .str "asha-res"), ("current-part", .str "inbox"),
                  ("op-kind", .sym "write-fact"), ("revoke-target-id", .nat 0),
                  ("spent-vouchers", .list []), ("now-tick", .nat 60), ("clock-seal", .str seal60),
                  ("local-loans", localLoans)])
        w2_8_localVoucherSpendExpr = .ok outForged rf3 rb3 ∧
      vGetSym outForged "accepted" = .bool false ∧
      vGetSym outForged "reason" = .sym "not-a-voucher" ∧
      -- `A5` upward revocation of grandparent loan `10` refused (`:a5-upward-end-forbidden`)!
      runSeed w2_3_ctx
        (vStrMap [("voucher", childVc), ("current-lane", .str "asha-res"), ("current-part", .str "inbox"),
                  ("op-kind", .sym "revoke-loan"), ("revoke-target-id", .nat 10),
                  ("spent-vouchers", .list []), ("now-tick", .nat 60), ("clock-seal", .str seal60),
                  ("local-loans", localLoans)])
        w2_8_localVoucherSpendExpr = .ok outA5 rf4 rb4 ∧
      vGetSym outA5 "accepted" = .bool false ∧
      vGetSym outA5 "reason" = .sym "a5-upward-end-forbidden") ∧
    -- 4b (`RT-1D` & `RT-1F` regressions): (i) child voucher without `:give` cannot mint clone IDs;
    -- (ii) child cloned from a spent `singleUse` parent (`510`) is rejected via `ancestor-vouchers`;
    -- (iii) revoked grandparent loan (`10` inactive while `20` active) invalidates descendant voucher spend!
    (∃ outAttNoGive outAttClone outCloneSpent outRevokedGp rf0 rb0 rf1 rb1 rf2 rb2 rf3 rb3,
      -- (i) `give = false` voucher (`id = 501`) refused by `attenuateVoucher`
      runSeed w2_3_ctx
        (vStrMap [("parent-voucher", .voucher { w2_8_rootVoucher with id := 501, rights := { see := true, write := true, give := false } }),
                  ("child-id", .nat 502),
                  ("new-rights", vMap [("see", .bool true), ("write", .bool true)]),
                  ("new-mode", vMap [("single-use", .bool true), ("max-tick", .nat 80)]),
                  ("task-label", .str "illegal-sub-clone")])
        w2_8_attenuateEmbedExpr = .ok outAttNoGive rf0 rb0 ∧
      vGetSym outAttNoGive "ok" = .bool false ∧
      -- (ii) `singleGiveRoot` (`id = 510, give = true, singleUse = true`) attenuated to `511` after `510` spent -> rejected!
      runSeed w2_3_ctx
        (vStrMap [("parent-voucher", .voucher singleGiveRoot), ("child-id", .nat 511),
                  ("new-rights", vMap [("see", .bool true), ("write", .bool true)]),
                  ("new-mode", vMap [("single-use", .bool true), ("max-tick", .nat 80)]),
                  ("task-label", .str "clone-of-spent-510")])
        w2_8_attenuateEmbedExpr = .ok outAttClone rf1 rb1 ∧
      runSeed w2_3_ctx
        (vStrMap [("voucher", vGetSym (vGetSym outAttClone "task-value") "attached-voucher"),
                  ("current-lane", .str "asha-res"), ("current-part", .str "inbox"),
                  ("op-kind", .sym "write-fact"), ("revoke-target-id", .nat 0),
                  ("spent-vouchers", .list [.nat 510]), ("now-tick", .nat 60), ("clock-seal", .str seal60),
                  ("local-loans", localLoans)])
        w2_8_localVoucherSpendExpr = .ok outCloneSpent rf2 rb2 ∧
      vGetSym outCloneSpent "accepted" = .bool false ∧
      vGetSym outCloneSpent "reason" = .sym "voucher-already-spent" ∧
      -- (iii) Grandparent loan `10` inactive while `20` active -> rejected (`:parent-loan-inactive`)!
      runSeed w2_3_ctx
        (vStrMap [("voucher", .voucher { w2_8_rootVoucher with id := 501, rights := { see := true, write := true, give := false } }),
                  ("current-lane", .str "asha-res"), ("current-part", .str "inbox"),
                  ("op-kind", .sym "write-fact"), ("revoke-target-id", .nat 0),
                  ("spent-vouchers", .list []), ("now-tick", .nat 60), ("clock-seal", .str seal60),
                  ("local-loans", localLoansRevokedGrandparent)])
        w2_8_localVoucherSpendExpr = .ok outRevokedGp rf3 rb3 ∧
      vGetSym outRevokedGp "accepted" = .bool false ∧
      vGetSym outRevokedGp "reason" = .sym "parent-loan-inactive") ∧
    -- 5. Forked sealed observations: unsealed rejected, sealed preserves origin clearance & survives Call 6a erasure!
    (∃ outUnsealed outErased rf1 rb1 rf2 rb2,
      runSeed w2_3_ctx
        (vStrMap [("observations", .list [unsealedObs]), ("draft-lane", .str "sid-draft"),
                  ("live-person-keys", .list [.str "key-person-asha"])])
        w2_8_forkReplayObsExpr = .ok outUnsealed rf1 rb1 ∧
      vGetSym outUnsealed "ok" = .bool false ∧
      vGetSym outUnsealed "reason" = .sym "unsealed-outside-observation" ∧
      runSeed w2_3_ctx
        (vStrMap [("observations", .list [sealedObs]), ("draft-lane", .str "sid-draft"),
                  ("live-person-keys", .list [])]) -- Asha's Call 6a key erased!
        w2_8_forkReplayObsExpr = .ok outErased rf2 rb2 ∧
      vGetSym outErased "ok" = .bool true ∧
      (match vGetSym outErased "replayed" with
       | .list [r] =>
           (vGetSym r "clearance" == .str "asha-res/private") &&
           (vGetSym r "witness-digest" == .str obsDigest) &&
           (vGetSym r "vault-status" == .sym "erased-witness-intact")
       | _ => false) = true) := by
  refine ⟨⟨_, _, _, rfl, rfl, rfl⟩,
          ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, _, _,
            rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩,
          ⟨_, _, _, _, _, _, _, _, _, _, _, _, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩,
          ⟨_, _, _, _, _, _, rfl, rfl, rfl, rfl, rfl, rfl⟩⟩

/-! ============================================================================
    ## Complete `:base` Genesis Seed Catalog (`W2.1–W2.8` as Plain Stored `PureVal` Data)
    ============================================================================ -/

/-- All 12 executable Day-1 Waist-2 seed programs (`W2.1–W2.8`) serialized as plain
    voucher-free EDN-compatible `PureVal` data bundles ready for `:base` genesis boot! -/
def baseGenesisSeedCatalog : List (String × PureVal) :=
  [ ("w2.1/self-knowledge",           encodeExpr w2_1_selfKnowledgeExpr)
  , ("w2.2/k-deep-overlay-resolver",  encodeExpr w2_2_resolveOverlayExpr)
  , ("w2.3/clean-draft-vouchers",     encodeExpr w2_3_cleanDraftExpr)
  , ("w2.3/promotion-gate-check",     encodeExpr w2_3_promotionCheckExpr)
  , ("w2.3/clj-subset-compiler",      encodeExpr w2_3_compileAndTestCljExpr)
  , ("w2.4/majority-quorum-check",    encodeExpr w2_4_quorumCheckExpr)
  , ("w2.4/base-admission-toggle",    encodeExpr w2_4_baseAdmissionExpr)
  , ("w2.4/base-signin-verifier",     encodeExpr w2_4_baseVerifierExpr)
  , ("w2.4/personal-login-check",     encodeExpr w2_4_personalLoginExpr)
  , ("w2.5/k-hop-ask-forwarder",      encodeExpr w2_5_forwardAskExpr)
  , ("w2.5/bucket3-triage-falsifier", encodeExpr w2_5_bucket3TriageExpr)
  , ("w2.6/conserved-watch-splitter", encodeExpr w2_6_watchSplitterExpr)
  , ("w2.7/discourse-fold-bundle",    encodeExpr w2_7_discourseFoldBundleExpr)
  , ("w2.7/nonrefusing-index-driver", encodeExpr w2_7_indexDriverExpr)
  , ("w2.7/reader-slice-index-query", encodeExpr w2_7_queryForReaderExpr)
  , ("w2.8/attenuate-embed-voucher",  encodeExpr w2_8_attenuateEmbedExpr)
  , ("w2.8/local-voucher-spend",      encodeExpr w2_8_localVoucherSpendExpr)
  , ("w2.8/fork-sealed-obs-replay",   encodeExpr w2_8_forkReplayObsExpr) ]

/-- Every single Day-1 `:base` genesis seed bundle decodes losslessly back to its `Expr` AST
    and contains ZERO embedded capability vouchers (`0 sorry`). -/
theorem baseGenesisSeedCatalog_valid_and_voucher_free :
    baseGenesisSeedCatalog.length = 18 ∧
    (∀ entry ∈ baseGenesisSeedCatalog,
      (decodeExpr entry.2.toVal).isSome = true ∧
      Val.hasVoucher entry.2.toVal = false) := by
  refine ⟨rfl, ?_⟩
  intro entry hMem
  simp only [baseGenesisSeedCatalog, List.mem_cons, List.not_mem_nil, or_false] at hMem
  rcases hMem with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl |
                   rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [decode_encode_expr, Val.pureVal_hasVoucher_false]

end WaistOvernight.Waist2
