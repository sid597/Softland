/-
  Softland Waist 2 — W2.2 K-Deep Named-Channel Overlays, Cycle Diagnostics, & 3-State Value | Hide | Inherit
  Expresses `W2.2` both as:
  1. A concrete 15-node `Waist1.Expr15` AST (`w22OverlayResolveAst`) executing inside `Waist1.runTree15`
     over multi-lane `Waist1.stepWorld` clusters (handling `:head`/`:stable`/custom named channels,
     visited-set cycle cuts, unreadable-upstream skipping, and `Value | Hide | Inherit` `Un-override`);
  2. A general arbitrary-`K`, arbitrary-DAG deductive specification proving deterministic termination,
     cycle-cut diagnostics, unreadable-upstream non-interference, and `Un-override` restoration (fully kernel-checked).
-/

import Waist2.Common

namespace Waist2

open Waist1

/-! ## 1. Concrete 15-Node `Expr15` `K`-Hop Named-Channel Overlay Resolver Bundle -/

/- @tracks M_W22_Ast -> [P_SharedGround, S2] -/
/-- `w22OverlayResolveAst maxHops`:
    Pure 15-node `Expr15` AST using `Expr15.fold` over `maxHops` steps!
    Input `ctxInput`:
      `{:start-lane "sid", :entity "tool:pdf", :key ":impl", :default-channel ":stable"}`
    At each hop in `queue`:
    - Checks `visited` set: if `curLane` was already visited, cuts the cycle and records `curLane` in `:cycles-cut`!
    - Reads `(curLane, :export, entity, key)` (or channel-redirected target when `curLane` exposes
      `("channel:" ++ chanName, entity)`):
      - If `.unreadable`: records `curLane` in `:skipped-unreadable` and continues to remaining `builds-on` branches.
      - If `[:value v]`: terminates early via `:fold/reduced` with `{:status :found, :value v, :winning-lane curLane}`!
      - If `[:hide]`: terminates early via `:fold/reduced` with `{:status :hidden, :hidden-by curLane}`!
      - If `[:inherit]`: reads `(curLane, :export, "meta:builds-on", ":targets")` (a vector of `[upLane, upChannel]`
        pairs) and appends `upLane` entries onto `queue`! -/
def w22OverlayResolveAst (maxHops : Nat := 16) : Expr15 :=
  let hopTicks : Expr15 := eVec ((List.range maxHops).map (fun i => eInt (Int.ofNat i)))
  .letBind [
    ("ctx", eCtxInput),
    ("startLane", eGet (eVar "ctx") (eKw ":start-lane") (eKw ":base")),
    ("ent",       eGet (eVar "ctx") (eKw ":entity") (eStr "")),
    ("key",       eGet (eVar "ctx") (eKw ":key") (eStr ":v")),
    ("initChan",  eGet (eVar "ctx") (eKw ":default-channel") (eStr ":stable")),
    ("initState", eMap [
      (eKw ":status", eKw ":not-found"),
      (eKw ":queue", eVec [eVec [eVar "startLane", eVar "initChan"]]),
      (eKw ":visited", eSet []),
      (eKw ":value", eNil),
      (eKw ":winning-lane", eNil),
      (eKw ":hidden-by", eNil),
      (eKw ":cycles-cut", eVec []),
      (eKw ":skipped-unreadable", eVec [])
    ])
  ]
  (.fold hopTicks (eVar "initState")
    (.fn ["acc", "_tick"]
      (.letBind [
        ("q", eGet (eVar "acc") (eKw ":queue") (eVec [])),
        ("qLen", .prim ":list/len" [eVar "q"])
      ]
      (.ite (eEq (eVar "qLen") (eInt 0))
        (.prim ":fold/reduced" [eVar "acc"])
        (.letBind [
          ("headPair", .prim ":list/head" [eVar "q"]),
          ("restQRaw", .prim ":list/tail" [eVar "q"]),
          ("restQVec",
            .fold (eVar "restQRaw") (eVec [])
              (.fn ["vAcc", "it"] (eConj (eVar "vAcc") (eVar "it")))
              16),
          ("curLane", eGet (eVar "headPair") (eInt 0) (eKw ":base")),
          ("curChan", eGet (eVar "headPair") (eInt 1) (eStr ":stable")),
          ("vis", eGet (eVar "acc") (eKw ":visited") (eSet []))
        ]
        -- 1. Cycle check: `(get visitedSet curLane nil)` returns `.vbool true` if already visited!
        (.ite (eGet (eVar "vis") (eVar "curLane") (eBool false))
          (eAssoc
            (eAssoc (eVar "acc") (eKw ":queue") (eVar "restQVec"))
            (eKw ":cycles-cut")
            (eConj (eGet (eVar "acc") (eKw ":cycles-cut") (eVec [])) (eVar "curLane")))
          (.letBind [
            ("visNext", eConj (eVar "vis") (eVar "curLane")),
            ("accVis", eAssoc (eAssoc (eVar "acc") (eKw ":visited") (eVar "visNext")) (eKw ":queue") (eVar "restQVec")),
            -- Support named channel indirection (`channel::stable` or direct place `(ent, key)`)
            ("chanEnt", .prim ":str/concat" [eStr "channel:", eVar "curChan"]),
            ("chanCell", eStoreGet (eVar "curLane") (eKw ":export") (eVar "chanEnt") (eVar "ent")),
            ("directCell", eStoreGet (eVar "curLane") (eKw ":export") (eVar "ent") (eVar "key"))
          ]
          -- 2. Read-clearance check (`Val.unreadable` -> skip cleanly without leaking!)
          (.ite (eEq (eVar "directCell") (.lit .unreadable))
            (eAssoc (eVar "accVis") (eKw ":skipped-unreadable")
              (eConj (eGet (eVar "accVis") (eKw ":skipped-unreadable") (eVec [])) (eVar "curLane")))
            (.letBind [
              ("chanTag", eGet (eVar "chanCell") (eInt 0) (eKw ":inherit")),
              ("effCell", .ite (eEq (eVar "chanTag") (eKw ":value")) (eVar "chanCell") (eVar "directCell")),
              ("opTag", eGet (eVar "effCell") (eInt 0) (eKw ":inherit"))
            ]
            -- 3. 3-State dispatch: `:value` wins, `:hide` suppresses upstream, `:inherit` pushes `builds-on`!
            (.ite (eEq (eVar "opTag") (eKw ":value"))
              (.prim ":fold/reduced" [
                eAssoc
                  (eAssoc
                    (eAssoc (eVar "accVis") (eKw ":status") (eKw ":found"))
                    (eKw ":value") (eGet (eVar "effCell") (eInt 1) eNil))
                  (eKw ":winning-lane") (eVar "curLane")
              ])
              (.ite (eEq (eVar "opTag") (eKw ":hide"))
                (.prim ":fold/reduced" [
                  eAssoc
                    (eAssoc (eVar "accVis") (eKw ":status") (eKw ":hidden"))
                    (eKw ":hidden-by") (eVar "curLane")
                ])
                (.letBind [
                  ("buildsCell", eStoreGet (eVar "curLane") (eKw ":export") (eStr "meta:builds-on") (eStr ":targets")),
                  ("buildsTag", eGet (eVar "buildsCell") (eInt 0) (eKw ":inherit")),
                  ("targets", .ite (eEq (eVar "buildsTag") (eKw ":value"))
                                (eGet (eVar "buildsCell") (eInt 1) (eVec []))
                                (eVec [])),
                  ("nextQ",
                    .fold (eVar "targets") (eVar "restQVec")
                      (.fn ["qAcc", "tPair"] (eConj (eVar "qAcc") (eVar "tPair")))
                      16)
                ]
                (eAssoc (eVar "accVis") (eKw ":queue") (eVar "nextQ")))))))))))))
    maxHops)

/-! ## 2. General Arbitrary-`K` Deductive Overlay Model & Proofs -/

/- @tracks M_W22_Model -> [P_SharedGround, S2] -/
structure OverlayDiag (V : Type) where
  outcome           : Option V
  winningLane       : Option String
  hiddenBy          : Option String
  cyclesCut         : List (List String)
  skippedUnreadable : List String
  deriving DecidableEq, Repr

structure LaneOverlaySpec (V : Type) where
  readable : Bool
  localOp  : String → FactOp
  decodeV  : Val → Option V
  upstream : List String

def resolveUpstreamList {V : Type}
    (stepFn : String → List String → OverlayDiag V)
    (targets : List String)
    (visited : List String)
    (accCycles : List (List String))
    (accUnreadable : List String) : OverlayDiag V :=
  match targets with
  | [] =>
      { outcome := none, winningLane := none, hiddenBy := none,
        cyclesCut := accCycles, skippedUnreadable := accUnreadable }
  | u :: us =>
      let d := stepFn u visited
      let cyc' := accCycles ++ d.cyclesCut
      let unr' := accUnreadable ++ d.skippedUnreadable
      match d.outcome, d.hiddenBy with
      | some v, win =>
          { outcome := some v, winningLane := win, hiddenBy := none,
            cyclesCut := cyc', skippedUnreadable := unr' }
      | none, some h =>
          { outcome := none, winningLane := none, hiddenBy := some h,
            cyclesCut := cyc', skippedUnreadable := unr' }
      | none, none =>
          resolveUpstreamList stepFn us visited cyc' unr'

def resolveOverlayDAG {V : Type}
    (hopFuel : Nat)
    (graph : String → LaneOverlaySpec V)
    (placeKey : String)
    (lane : String)
    (visited : List String) : OverlayDiag V :=
  if lane ∈ visited then
    { outcome := none, winningLane := none, hiddenBy := none,
      cyclesCut := [visited.reverse ++ [lane]], skippedUnreadable := [] }
  else
    match hopFuel with
    | 0 =>
        { outcome := none, winningLane := none, hiddenBy := none,
          cyclesCut := [], skippedUnreadable := [] }
    | f + 1 =>
        let node := graph lane
        if !node.readable then
          { outcome := none, winningLane := none, hiddenBy := none,
            cyclesCut := [], skippedUnreadable := [lane] }
        else
          match node.localOp placeKey with
          | .value v =>
              { outcome := node.decodeV v, winningLane := some lane, hiddenBy := none,
                cyclesCut := [], skippedUnreadable := [] }
          | .hide =>
              { outcome := none, winningLane := none, hiddenBy := some lane,
                cyclesCut := [], skippedUnreadable := [] }
          | .inherit =>
              resolveUpstreamList (fun u vis => resolveOverlayDAG f graph placeKey u vis)
                node.upstream (lane :: visited) [] []

/- @tracks M_W22_SafeCycle -> [S2] -/
/-- Theorem (`Safe_W22_MutualCycleCutsDeterministically`):
    Concurrent `builds-on` updates creating a mutual cycle (`A -> B -> A`) never deadlock writes
    or loop reads: read-time resolution cuts the cycle and emits the exact cycle path `["A", "B", "A"]`. -/
theorem Safe_W22_MutualCycleCutsDeterministically :
    let cycGraph : String → LaneOverlaySpec String := fun l =>
      if l == "A" then
        { readable := true, localOp := fun _ => .inherit, decodeV := extractStringVal, upstream := ["B"] }
      else
        { readable := true, localOp := fun _ => .inherit, decodeV := extractStringVal, upstream := ["A"] }
    let diag := resolveOverlayDAG 6 cycGraph "tool:pdf" "A" []
    diag.outcome = none ∧ diag.cyclesCut = [["A", "B", "A"]] := by
  exact ⟨rfl, rfl⟩

/- @tracks M_W22_SafeUnOverride -> [P_SharedGround, S2] -/
/-- Theorem (`Safe_W22_UnOverrideRestoresUpstream`):
    Unlike a permanent 2-state retract tombstone, 3-state `FactOp` distinguishes `.hide` (suppressing
    upstream `:base`) from `.inherit` (`Un-override`, restoring `:base`'s value cleanly). -/
theorem Safe_W22_UnOverrideRestoresUpstream (baseVal localVal : String) (k : String) :
    let mkG (sidOp : FactOp) : String → LaneOverlaySpec String := fun l =>
      if l == "sid" then
        { readable := true, localOp := fun _ => sidOp, decodeV := extractStringVal, upstream := [":base"] }
      else
        { readable := true, localOp := fun _ => .value (.vstr baseVal), decodeV := extractStringVal, upstream := [] }
    (resolveOverlayDAG 4 (mkG (.value (.vstr localVal))) k "sid" []).outcome = some localVal ∧
    (resolveOverlayDAG 4 (mkG .hide) k "sid" []).outcome = none ∧
    (resolveOverlayDAG 4 (mkG .inherit) k "sid" []).outcome = some baseVal := by
  refine ⟨rfl, rfl, rfl⟩

/- @tracks M_W22_SafeNonInterference -> [S1, S2] -/
/-- Theorem (`Safe_W22_UnreadableUpstreamNonInterference`):
     Both the arbitrary-`K` DAG specification (`resolveOverlayDAG`) AND the 15-node `w22OverlayResolveAst`
    bundle running on `Waist1.runTree15` leak zero bits from unreadable upstream lanes. -/
theorem Safe_W22_UnreadableUpstreamNonInterference
    (w1 w2 : World) (tid : TaskId) (asker : PrincipalId) (ctx : Val) (maxHops : Nat)
    (hBase : w1.colocatedBase tid = w2.colocatedBase tid)
    (hAllow : (fun pref => maySeePart w1 asker pref) = (fun pref => maySeePart w2 asker pref))
    (hSnap : StoreAgreesOn (fun pref => maySeePart w1 asker pref) w1.toStoreSnapshot w2.toStoreSnapshot) :
    runView15 w1 tid asker ctx (w22OverlayResolveAst maxHops) =
    runView15 w2 tid asker ctx (w22OverlayResolveAst maxHops) :=
  Safe_View15_NoHiddenPartLeak w1 w2 tid asker ctx (w22OverlayResolveAst maxHops) 4000 65536 [] hBase hAllow hSnap

theorem Safe_W22_DAGUnreadableNonInterference {V : Type}
    (fuel : Nat) (g1 g2 : String → LaneOverlaySpec V) (k : String)
    (hReadable : ∀ l, (g1 l).readable = (g2 l).readable)
    (hAgree : ∀ l, (g1 l).readable = true → g1 l = g2 l) :
    ∀ (lane : String) (vis : List String),
      resolveOverlayDAG fuel g1 k lane vis = resolveOverlayDAG fuel g2 k lane vis := by
  induction fuel with
  | zero =>
      intro lane vis
      unfold resolveOverlayDAG
      by_cases hm : lane ∈ vis <;> simp [hm]
  | succ f ih =>
      intro lane vis
      unfold resolveOverlayDAG
      by_cases hm : lane ∈ vis
      · simp [hm]
      · simp only [hm, ↓reduceIte]
        have hr := hReadable lane
        cases hgr : (g1 lane).readable
        · have hgr2 : (g2 lane).readable = false := by rw [← hr, hgr]
          simp [hgr2]
        · have heq : g1 lane = g2 lane := hAgree lane hgr
          rw [← heq]
          simp only [hgr, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
          cases (g1 lane).localOp k
          · simp
          · simp
          · simp only
            suffices ∀ us cyc unr,
                resolveUpstreamList (fun u v => resolveOverlayDAG f g1 k u v) us (lane :: vis) cyc unr =
                resolveUpstreamList (fun u v => resolveOverlayDAG f g2 k u v) us (lane :: vis) cyc unr by
              exact this (g1 lane).upstream [] []
            intro us
            induction us with
            | nil => intros; rfl
            | cons u rest ihL =>
                intro cyc unr
                simp only [resolveUpstreamList, ih u (lane :: vis)]
                cases (resolveOverlayDAG f g2 k u (lane :: vis)).outcome with
                | some _ => rfl
                | none =>
                    cases (resolveOverlayDAG f g2 k u (lane :: vis)).hiddenBy with
                    | some _ => rfl
                    | none => exact ihL _ _

/-! ## 3. Executable Multi-Hop `Waist1.stepWorld` Verification (`K = 3` Hops + Cycle Cut + Un-Override) -/

def w22SeedWorld : World :=
  let bp : BasePoint := { genesisId := "softland-main", stamp := 1 }
  let bHead : ColocatedBaseHead := {
    point := bp, editionDigest := "edition:waist1-day1-v1", primSuite := defaultDay1PrimSuite,
    activeVerifiers := [], defaultFuel := 6000, defaultBytes := 65536, baseCas := [],
    dagEdges := [], trustedOpKeys := ["op-key-1"]
  }
  let mkOpenLane (lid : LaneId) (tid : TaskId) (owner : PrincipalId) (pk : String) (pubExport : Bool) : LaneState := {
    laneId := lid, taskId := tid, lastBasePoint := bp,
    gov := { closedForGood := false, owners := [(owner, .coreKey pk)], thresholdK := 1, fallback := none },
    permissions := [
      { permId := s!"p-own-{pk}", holder := .party owner, parts := none,
        allows := [.see, .write, .give, .owner], givenBy := owner, underPermId := none,
        lentFromId := none, authVerifier := none, active := true }
    ],
    parts := [(.exportPart, { immutablePublic := pubExport })]
  }
  { cfg := {}, currentTick := 1, operatorKey := "op-key-1", colocatedBase := fun _ => bHead,
    lanes := [
      mkOpenLane .base 0 (.person "steward") "pk-st" true,
      mkOpenLane (.named "group") 1 (.person "grp") "pk-gr" true,
      mkOpenLane (.named "secret-lib") 2 (.person "sec") "pk-sc" false, -- unreadable to Sid!
      mkOpenLane (.named "sid") 3 (.person "sid") "pk-sd" true,
      mkOpenLane (.named "cyc-a") 4 (.person "sid") "pk-ca" true,
      mkOpenLane (.named "cyc-b") 5 (.person "sid") "pk-cb" true
    ],
    runTaints := [], watches := [], inFlightCascades := [] }

def w22EventsPhase1 : List StepEvent := [
  -- `:base` publishes `:stable` v1 and `:head` v2 for `tool:pdf`
  .submitAct (mkSimpleAct "w22-b1" (.person "steward") .base (.byPerm "p-own-pk-st") [
    { part := .exportPart, entity := "channel::stable", key := "tool:pdf", op := .value (.vstr "pdf-stable-v1") },
    { part := .exportPart, entity := "channel::head", key := "tool:pdf", op := .value (.vstr "pdf-head-v2") }
  ]),
  -- `secret-lib` holds a secret value that Sid cannot read
  .submitAct (mkSimpleAct "w22-sec1" (.person "sec") (.named "secret-lib") (.byPerm "p-own-pk-sc") [
    { part := .exportPart, entity := "tool:pdf", key := ":impl", op := .value (.vstr "TOP-SECRET-PDF") }
  ]),
  -- `group` builds on `secret-lib` first, then `:base` on channel `:stable`!
  .submitAct (mkSimpleAct "w22-g1" (.person "grp") (.named "group") (.byPerm "p-own-pk-gr") [
    { part := .exportPart, entity := "meta:builds-on", key := ":targets",
      op := .value (Val.mkVec [
        Val.mkVec [.vstr "secret-lib", .vstr ":stable"],
        Val.mkVec [.vkw ":base", .vstr ":stable"]
      ]) }
  ]),
  -- `sid` builds on `group` and initially overrides `tool:pdf` locally (`FactOp.value`)
  .submitAct (mkSimpleAct "w22-s1" (.person "sid") (.named "sid") (.byPerm "p-own-pk-sd") [
    { part := .exportPart, entity := "meta:builds-on", key := ":targets",
      op := .value (Val.mkVec [Val.mkVec [.vstr "group", .vstr ":stable"]]) },
    { part := .exportPart, entity := "tool:pdf", key := ":impl", op := .value (.vstr "sid-local-draft") }
  ]),
  -- `cyc-a <-> cyc-b` mutual `builds-on` cycle
  .submitAct (mkSimpleAct "w22-ca" (.person "sid") (.named "cyc-a") (.byPerm "p-own-pk-ca") [
    { part := .exportPart, entity := "meta:builds-on", key := ":targets",
      op := .value (Val.mkVec [Val.mkVec [.vstr "cyc-b", .vstr ":stable"]]) }
  ]),
  .submitAct (mkSimpleAct "w22-cb" (.person "sid") (.named "cyc-b") (.byPerm "p-own-pk-cb") [
    { part := .exportPart, entity := "meta:builds-on", key := ":targets",
      op := .value (Val.mkVec [Val.mkVec [.vstr "cyc-a", .vstr ":stable"]]) }
  ])
]

def w22FullLoopCheck : Bool :=
  let sid := PrincipalId.person "sid"
  let qSid := Val.mkMap [
    (.vkw ":start-lane", .vstr "sid"),
    (.vkw ":entity", .vstr "tool:pdf"),
    (.vkw ":key", .vstr ":impl"),
    (.vkw ":default-channel", .vstr ":stable")
  ]
  let qCyc := Val.mkMap [
    (.vkw ":start-lane", .vstr "cyc-a"),
    (.vkw ":entity", .vstr "tool:pdf"),
    (.vkw ":key", .vstr ":impl"),
    (.vkw ":default-channel", .vstr ":stable")
  ]
  match runWorldSteps w22SeedWorld w22EventsPhase1 with
  | none => false
  | some w1 =>
      -- Phase 1: Local override `"sid-local-draft"` wins; `cyc-a <-> cyc-b` cuts cycle cleanly!
      let ok1 :=
        match runView15 w1 3 sid qSid (w22OverlayResolveAst 10) 8000 65536,
              runView15 w1 4 sid qCyc (w22OverlayResolveAst 10) 8000 65536 with
        | .ok r1, .ok rCyc =>
            (r1.collGet (.vkw ":status") .vnil == .vkw ":found") &&
            (r1.collGet (.vkw ":value") .vnil == .vstr "sid-local-draft") &&
            (rCyc.collGet (.vkw ":status") .vnil == .vkw ":not-found") &&
            ((rCyc.collGet (.vkw ":cycles-cut") .vnil).toSeqItems.length == 1)
        | _, _ => false
      -- Phase 2: Sid writes `FactOp.hide` -> suppresses `:base`!
      let evHide := StepEvent.submitAct (mkSimpleAct "w22-s2" sid (.named "sid") (.byPerm "p-own-pk-sd") [
        { part := .exportPart, entity := "tool:pdf", key := ":impl", op := .hide }
      ])
      match stepWorld w1 evHide with
      | none => false
      | some w2 =>
          let ok2 :=
            match runView15 w2 3 sid qSid (w22OverlayResolveAst 10) 8000 65536 with
            | .ok r2 => r2.collGet (.vkw ":status") .vnil == .vkw ":hidden"
            | _ => false
          -- Phase 3: Sid writes `FactOp.inherit` (`Un-override`) -> skips unreadable `secret-lib` and resolves `"pdf-stable-v1"` from `:base`!
          let evInh := StepEvent.submitAct (mkSimpleAct "w22-s3" sid (.named "sid") (.byPerm "p-own-pk-sd") [
            { part := .exportPart, entity := "tool:pdf", key := ":impl", op := .inherit }
          ])
          match stepWorld w2 evInh with
          | none => false
          | some w3 =>
              let ok3 :=
                match runView15 w3 3 sid qSid (w22OverlayResolveAst 10) 8000 65536 with
                | .ok r3 =>
                    (r3.collGet (.vkw ":status") .vnil == .vkw ":found") &&
                    (r3.collGet (.vkw ":value") .vnil == .vstr "pdf-stable-v1") &&
                    ((r3.collGet (.vkw ":skipped-unreadable") .vnil).toSeqItems.length == 1)
                | _ => false
              ok1 && ok2 && ok3

#guard w22FullLoopCheck == true
#eval ("W2.2-KDeepNamedChannels-CycleCut-UnOverride", w22FullLoopCheck)

def w22AllReachEvents : List StepEvent :=
  w22EventsPhase1 ++ [
    StepEvent.submitAct (mkSimpleAct "w22-s2" (.person "sid") (.named "sid") (.byPerm "p-own-pk-sd") [
      { part := .exportPart, entity := "tool:pdf", key := ":impl", op := .hide }
    ]),
    StepEvent.submitAct (mkSimpleAct "w22-s3" (.person "sid") (.named "sid") (.byPerm "p-own-pk-sd") [
      { part := .exportPart, entity := "tool:pdf", key := ":impl", op := .inherit }
    ])
  ]

def isInheritOp : Option FactOp → Bool
  | some .inherit => true
  | _ => false

/- @tracks M_W22_Reach -> [P_SharedGround, S2] -/
theorem Reach_W22_KDeepNamedChannelAndUnOverride :
    ∃ wf : World,
      WorldReachable w22SeedWorld wf ∧
      ((wf.toStoreSnapshot.partView ⟨.named "sid", .exportPart⟩).headPartSeq = 3) ∧
      queryPartSnapshotGet (wf.toStoreSnapshot.partView ⟨.named "sid", .exportPart⟩) "tool:pdf" ":impl" =
        Val.mkVec [.vkw ":inherit"] := by
  have hSome : (runWorldSteps w22SeedWorld w22AllReachEvents).isSome = true := by decide
  cases hSteps : runWorldSteps w22SeedWorld w22AllReachEvents with
  | none => simp [hSteps] at hSome
  | some wf =>
      refine ⟨wf, runWorldSteps_implies_reachable w22AllReachEvents w22SeedWorld wf hSteps, ?_⟩
      have hSeq : ((wf.toStoreSnapshot.partView ⟨.named "sid", .exportPart⟩).headPartSeq == 3) = true := by
        revert wf hSteps
        decide
      have hInh :
        isInheritOp (((wf.toStoreSnapshot.partView ⟨.named "sid", .exportPart⟩).places.find?
          (fun c => c.entity == "tool:pdf" && c.key == ":impl")).map PlaceCell.op) = true := by
        revert wf hSteps
        decide
      refine ⟨beq_iff_eq.mp hSeq, ?_⟩
      unfold queryPartSnapshotGet
      cases hFind : (wf.toStoreSnapshot.partView ⟨.named "sid", .exportPart⟩).places.find?
          (fun c => c.entity == "tool:pdf" && c.key == ":impl") with
      | none => simp [hFind, isInheritOp] at hInh
      | some cell =>
          simp [hFind] at hInh
          cases hOp : cell.op with
          | value _ => simp [hOp, isInheritOp] at hInh
          | hide => simp [hOp, isInheritOp] at hInh
          | inherit => simp [hOp, encodeFactOp]

end Waist2
