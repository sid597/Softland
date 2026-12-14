/-
  Waist2/TheoremsA.lean
  0-sorry Lean 4 theorems establishing correctness and adversarial safety of the
  REAL executable AST programs for W2.1, W2.2, W2.3, and W2.4 when executed by
  the dual-budget metered evaluator `TreeEval.eval` — hardened against ALL
  Wave 1 Side B and blind red-team findings (`W2-1`, `W2-3`, `W2-4`, `W2-5`, `W2-11`, Axis 2).

  Pure Lean 4 (no Mathlib, no axioms, no sorry, no native_decide).
-/

import Waist2.SeedsA

namespace Waist2

/-! ============================================================================
    W2.1 · Self-Knowledge Non-Interference, Slot Classification, Discover & Pin-Drift
    ============================================================================ -/

/-- Universal W2.1 Non-Interference (`W2-1` hardened): any W2.1 self-knowledge
    query executed by `eval` is 100% invariant under arbitrary hidden entries AND
    arbitrary `Refused` acts (even submitted by `caller` itself!) outside
    `caller`'s Line-4 domain slice — identical value, `fuelLeft`, AND `bytesLeft`! -/
theorem w2_1_self_knowledge_noninterference
    (caller : CallerSpec) (w1 w2 : WorldState)
    (corePrims : List String) (hashFn : Val → String) (verifySealFn : Val → String → Bool)
    (hSlice : projectVisibleEntries caller w1 = projectVisibleEntries caller w2)
    (fuel bytes : Nat) (queryVal : Val) :
    eval fuel bytes (EvalEnv.fromWorld caller w1 corePrims hashFn verifySealFn) [("input", queryVal)] w2_1_self_knowledge =
    eval fuel bytes (EvalEnv.fromWorld caller w2 corePrims hashFn verifySealFn) [("input", queryVal)] w2_1_self_knowledge :=
  eval_world_noninterference caller w1 w2 corePrims hashFn verifySealFn hSlice fuel bytes [("input", queryVal)] w2_1_self_knowledge

/-- Universal W2.1(b): local `Value` slot ALWAYS classifies as `("overrides", key)`. -/
theorem w2_1_slot_status_overrides (env : EvalEnv) (lane key : String) (pt : Nat) (v : Val)
    (hSlot : env.readView (Val.scopedKey lane "export" (Val.tagged "slot" (.pair (.nat pt) (.str key)))) = some (Val.tagged "Value" v))
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input", .pair (.str lane) (.pair (.nat pt) (.str key)))] w2_1_slot_status = .ok out fl bl) :
    out = Val.tagged "overrides" (.str key) := by
  let inp := Val.pair (.str lane) (.pair (.nat pt) (.str key))
  let l0 : Locals := [("input", inp)]
  let l1 := ("lane", .str lane) :: l0
  let l2 := ("pt", .nat pt) :: l1
  let l3 := ("key", .str key) :: l2
  have hread := EvalTo.readScoped_some
    (EvalTo.var (env := env) (loc := l3) (x := "lane") rfl)
    (EvalTo.lit env l3 (.str "export"))
    (EvalTo.pair (EvalTo.lit env l3 (.str "slot"))
      (EvalTo.pair (EvalTo.var (env := env) (loc := l3) (x := "pt") rfl)
                   (EvalTo.var (env := env) (loc := l3) (x := "key") rfl))) hSlot
  let l4 := ("res", .pair (.bool true) (Val.tagged "Value" v)) :: l3
  let l5 := ("tag", .str "Value") :: l4
  have htagEq : EvalTo env l5 (.eq (.var "tag") (eStr "Value")) (.bool true) :=
    EvalTo.eq (EvalTo.var (env := env) (loc := l5) (x := "tag") rfl) (EvalTo.lit env l5 (.str "Value"))
  have hfull : EvalTo env l0 w2_1_slot_status (Val.tagged "overrides" (.str key)) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl)))
          (EvalTo.letE hread
            (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := l4) (x := "res") rfl))
              (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "res") rfl)))
                (EvalTo.ifE_true htagEq (EvalTo.pair (EvalTo.lit env l5 (.str "overrides")) (EvalTo.var (env := env) (loc := l5) (x := "key") rfl))))))))
  exact hfull.unique_ok hOk

/-- Universal W2.1(b): local `Hide` slot ALWAYS classifies as `("hides", key)`. -/
theorem w2_1_slot_status_hides (env : EvalEnv) (lane key : String) (pt : Nat) (v : Val)
    (hSlot : env.readView (Val.scopedKey lane "export" (Val.tagged "slot" (.pair (.nat pt) (.str key)))) = some (Val.tagged "Hide" v))
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input", .pair (.str lane) (.pair (.nat pt) (.str key)))] w2_1_slot_status = .ok out fl bl) :
    out = Val.tagged "hides" (.str key) := by
  let inp := Val.pair (.str lane) (.pair (.nat pt) (.str key))
  let l0 : Locals := [("input", inp)]
  let l1 := ("lane", .str lane) :: l0
  let l2 := ("pt", .nat pt) :: l1
  let l3 := ("key", .str key) :: l2
  have hread := EvalTo.readScoped_some
    (EvalTo.var (env := env) (loc := l3) (x := "lane") rfl)
    (EvalTo.lit env l3 (.str "export"))
    (EvalTo.pair (EvalTo.lit env l3 (.str "slot"))
      (EvalTo.pair (EvalTo.var (env := env) (loc := l3) (x := "pt") rfl)
                   (EvalTo.var (env := env) (loc := l3) (x := "key") rfl))) hSlot
  let l4 := ("res", .pair (.bool true) (Val.tagged "Hide" v)) :: l3
  let l5 := ("tag", .str "Hide") :: l4
  have hne : (Val.str "Hide" == Val.str "Value") = false := rfl
  have htagEq1 : EvalTo env l5 (.eq (.var "tag") (eStr "Value")) (.bool false) := by
    have h := EvalTo.eq (EvalTo.var (env := env) (loc := l5) (x := "tag") rfl) (EvalTo.lit env l5 (.str "Value"))
    rw [hne] at h; exact h
  have htagEq2 : EvalTo env l5 (.eq (.var "tag") (eStr "Hide")) (.bool true) :=
    EvalTo.eq (EvalTo.var (env := env) (loc := l5) (x := "tag") rfl) (EvalTo.lit env l5 (.str "Hide"))
  have hfull : EvalTo env l0 w2_1_slot_status (Val.tagged "hides" (.str key)) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl)))
          (EvalTo.letE hread
            (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := l4) (x := "res") rfl))
              (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "res") rfl)))
                (EvalTo.ifE_false htagEq1
                  (EvalTo.ifE_true htagEq2 (EvalTo.pair (EvalTo.lit env l5 (.str "hides")) (EvalTo.var (env := env) (loc := l5) (x := "key") rfl)))))))))
  exact hfull.unique_ok hOk

/-- Universal W2.1(b): absent/unreadable slot ALWAYS classifies as `("inherits", key)`. -/
theorem w2_1_slot_status_absent_inherits (env : EvalEnv) (lane key : String) (pt : Nat)
    (hNone : env.readView (Val.scopedKey lane "export" (Val.tagged "slot" (.pair (.nat pt) (.str key)))) = none)
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input", .pair (.str lane) (.pair (.nat pt) (.str key)))] w2_1_slot_status = .ok out fl bl) :
    out = Val.tagged "inherits" (.str key) := by
  let inp := Val.pair (.str lane) (.pair (.nat pt) (.str key))
  let l0 : Locals := [("input", inp)]
  let l1 := ("lane", .str lane) :: l0
  let l2 := ("pt", .nat pt) :: l1
  let l3 := ("key", .str key) :: l2
  have hread := EvalTo.readScoped_none
    (EvalTo.var (env := env) (loc := l3) (x := "lane") rfl)
    (EvalTo.lit env l3 (.str "export"))
    (EvalTo.pair (EvalTo.lit env l3 (.str "slot"))
      (EvalTo.pair (EvalTo.var (env := env) (loc := l3) (x := "pt") rfl)
                   (EvalTo.var (env := env) (loc := l3) (x := "key") rfl))) hNone
  let l4 := ("res", .pair (.bool false) .nil) :: l3
  have hfull : EvalTo env l0 w2_1_slot_status (Val.tagged "inherits" (.str key)) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl)))
          (EvalTo.letE hread
            (EvalTo.ifE_false (EvalTo.fst (EvalTo.var (env := env) (loc := l4) (x := "res") rfl))
              (EvalTo.pair (EvalTo.lit env l4 (.str "inherits")) (EvalTo.var (env := env) (loc := l4) (x := "key") rfl))))))
  exact hfull.unique_ok hOk

/-- Structured catalog entry model for universal W2.1(a) discovery proof. -/
structure CatalogEntry where
  name     : String
  inType   : Val
  outType  : Val
  deps     : List Val
  reqPrims : List Val

def CatalogEntry.toVal (e : CatalogEntry) : Val :=
  .pair (.str e.name) (.pair e.inType (.pair e.outType (.pair (Val.ofList e.deps) (Val.ofList e.reqPrims))))

def depsAllPresent (env : EvalEnv) : List Val → Bool
  | [] => true
  | d :: ds => (env.readView (Val.scopedKey "base" "export" (Val.tagged "base-dep" d))).isSome && depsAllPresent env ds

theorem depsAllPresent_iff (env : EvalEnv) (ds : List Val) :
    depsAllPresent env ds = true ↔ ∀ d ∈ ds, (env.readView (Val.scopedKey "base" "export" (Val.tagged "base-dep" d))).isSome := by
  induction ds with
  | nil => simp [depsAllPresent]
  | cons d rest ih => simp [depsAllPresent, ih]

def discoverSpec (env : EvalEnv) (inT outT : Val) : List CatalogEntry → List Val
  | [] => []
  | e :: rest =>
    if (e.inType == inT) && (e.outType == outT) then
      let st :=
        if !valListSubset e.reqPrims (env.corePrims.map Val.str) then "missing-prim"
        else if depsAllPresent env e.deps then "runnable"
        else "missing-dep"
      Val.tagged st (.str e.name) :: discoverSpec env inT outT rest
    else discoverSpec env inT outT rest

/-- Universal W2.1(a) Soundness Theorem (closes Axis 2 & `W2-11`!):
    For EVERY `env`, `lane`, `part`, `inT`, `outT`, arbitrary `catalog`, and ALL
    `(fuel, bytes)`: executing `w2_1_discover` via `eval` produces EXACTLY
    `discoverSpec env inT outT catalog`, and EVERY `("runnable", tName)` output
    is guaranteed to match `(inT, outT)`, have `reqPrims ⊆ env.corePrims`, AND
    have EVERY declared `d ∈ deps` present in `("base", "export", ("base-dep", d))`! -/
theorem w2_1_discover_sound (env : EvalEnv) (lane part : String) (inT outT : Val)
    (catalog : List CatalogEntry)
    (hCat : env.readView (Val.scopedKey lane part (Val.tagged "catalog" .nil)) = some (Val.ofList (catalog.map CatalogEntry.toVal)))
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input", .pair (.str lane) (.pair (.str part) (.pair inT outT)))] w2_1_discover = .ok out fl bl) :
    out = Val.ofList (discoverSpec env inT outT catalog) ∧
    ∀ tName, Val.tagged "runnable" (.str tName) ∈ discoverSpec env inT outT catalog →
      ∃ e ∈ catalog, e.name = tName ∧ e.inType = inT ∧ e.outType = outT ∧
        (∀ p ∈ e.reqPrims, p ∈ env.corePrims.map Val.str) ∧
        (∀ d ∈ e.deps, (env.readView (Val.scopedKey "base" "export" (Val.tagged "base-dep" d))).isSome) := by
  let inp := Val.pair (.str lane) (.pair (.str part) (.pair inT outT))
  let l0 : Locals := [("input", inp)]
  let l1 := ("lane", .str lane) :: l0
  let l2 := ("part", .str part) :: l1
  let l3 := ("inT", inT) :: l2
  let l4 := ("outT", outT) :: l3
  have hread := EvalTo.readScoped_some
    (EvalTo.var (env := env) (loc := l4) (x := "lane") rfl)
    (EvalTo.var (env := env) (loc := l4) (x := "part") rfl)
    (EvalTo.pair (EvalTo.lit env l4 (.str "catalog")) (EvalTo.lit env l4 .nil)) hCat
  let l5 := ("catRes", .pair (.bool true) (Val.ofList (catalog.map CatalogEntry.toVal))) :: l4
  let l6 := ("prims", Val.ofStrList env.corePrims) :: l5
  -- Inner dep-check loop helper
  have hdepLoop : ∀ (loc : Locals) (ds : List Val),
      LoopTo env loc "ds"
        (.ifE (.eq (.var "ds") eNil) (eDone (eBool true))
          (.letE "dRes" (eReadScoped (eStr "base") (eStr "export") (eTag "base-dep" (.fst (.var "ds"))))
            (.ifE (.fst (.var "dRes")) (eCont (.snd (.var "ds"))) (eDone (eBool false)))))
        (Val.ofList ds) (.bool (depsAllPresent env ds)) := by
    intro loc ds
    induction ds with
    | nil =>
      let lc := ("ds", Val.nil) :: loc
      have hc : EvalTo env lc (.eq (.var "ds") eNil) (.bool true) :=
        EvalTo.eq (EvalTo.var (env := env) (loc := lc) (x := "ds") rfl) (EvalTo.lit env lc .nil)
      exact LoopTo.done (EvalTo.ifE_true hc (EvalTo.pair (EvalTo.lit env lc (.bool false)) (EvalTo.lit env lc (.bool true))))
    | cons d rest ih =>
      let lc := ("ds", Val.pair d (Val.ofList rest)) :: loc
      have hne : (Val.pair d (Val.ofList rest) == .nil) = false := rfl
      have hc : EvalTo env lc (.eq (.var "ds") eNil) (.bool false) := by
        have h := EvalTo.eq (EvalTo.var (env := env) (loc := lc) (x := "ds") rfl) (EvalTo.lit env lc .nil)
        rw [hne] at h; exact h
      cases hdr : env.readView (Val.scopedKey "base" "export" (Val.tagged "base-dep" d)) with
      | some dv =>
        simp only [depsAllPresent, hdr, Option.isSome_some, Bool.true_and]
        have hr := EvalTo.readScoped_some (EvalTo.lit env lc (.str "base")) (EvalTo.lit env lc (.str "export"))
          (EvalTo.pair (EvalTo.lit env lc (.str "base-dep")) (EvalTo.fst (EvalTo.var (env := env) (loc := lc) (x := "ds") rfl))) hdr
        let lc1 := ("dRes", .pair (.bool true) dv) :: lc
        exact LoopTo.cont (EvalTo.ifE_false hc (EvalTo.letE hr
          (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := lc1) (x := "dRes") rfl))
            (EvalTo.pair (EvalTo.lit env lc1 (.bool true)) (EvalTo.snd (EvalTo.var (env := env) (loc := lc1) (x := "ds") rfl)))))) ih
      | none =>
        simp only [depsAllPresent, hdr, Option.isSome_none, Bool.false_and]
        have hr := EvalTo.readScoped_none (EvalTo.lit env lc (.str "base")) (EvalTo.lit env lc (.str "export"))
          (EvalTo.pair (EvalTo.lit env lc (.str "base-dep")) (EvalTo.fst (EvalTo.var (env := env) (loc := lc) (x := "ds") rfl))) hdr
        let lc1 := ("dRes", .pair (.bool false) .nil) :: lc
        exact LoopTo.done (EvalTo.ifE_false hc (EvalTo.letE hr
          (EvalTo.ifE_false (EvalTo.fst (EvalTo.var (env := env) (loc := lc1) (x := "dRes") rfl))
            (EvalTo.pair (EvalTo.lit env lc1 (.bool false)) (EvalTo.lit env lc1 (.bool false))))))
  -- Outer catalog loop
  have hmain : ∀ (rem : List CatalogEntry) (acc : List Val),
      LoopTo env l6 "st"
        (.ifE (.eq (.fst (.var "st")) eNil) (eDone (.snd (.var "st")))
          (.letE "entry" (.fst (.fst (.var "st")))
            (.letE "rest" (.snd (.fst (.var "st")))
              (.letE "acc" (.snd (.var "st"))
                (.letE "tName" (.fst (.var "entry"))
                  (.letE "tIn" (.fst (.snd (.var "entry")))
                    (.letE "tOut" (.fst (.snd (.snd (.var "entry"))))
                      (.letE "deps" (.fst (.snd (.snd (.snd (.var "entry")))))
                        (.letE "reqPrims" (.snd (.snd (.snd (.snd (.var "entry")))))
                          (.ifE (eAnd (.eq (.var "tIn") (.var "inT")) (.eq (.var "tOut") (.var "outT")))
                            (.letE "status"
                              (.ifE (eNot (eSubset (.var "reqPrims") (.var "prims")))
                                (eStr "missing-prim")
                                (.letE "depsOk"
                                  (.loop (.var "deps") "ds"
                                    (.ifE (.eq (.var "ds") eNil) (eDone (eBool true))
                                      (.letE "dRes" (eReadScoped (eStr "base") (eStr "export") (eTag "base-dep" (.fst (.var "ds"))))
                                        (.ifE (.fst (.var "dRes")) (eCont (.snd (.var "ds"))) (eDone (eBool false))))))
                                  (.ifE (.var "depsOk") (eStr "runnable") (eStr "missing-dep"))))
                              (eCont (.pair (.var "rest") (.pair (.pair (.var "status") (.var "tName")) (.var "acc")))))
                            (eCont (.pair (.var "rest") (.var "acc")))))))))))))
        (.pair (Val.ofList (rem.map CatalogEntry.toVal)) (Val.ofList acc))
        (Val.ofList ((discoverSpec env inT outT rem).reverse ++ acc)) := by
    intro rem
    induction rem with
    | nil =>
      intro acc
      let s0 := ("st", Val.pair .nil (Val.ofList acc)) :: l6
      have hc : EvalTo env s0 (.eq (.fst (.var "st")) eNil) (.bool true) :=
        EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl)) (EvalTo.lit env s0 .nil)
      simp only [List.map_nil, discoverSpec, List.reverse_nil, List.nil_append]
      exact LoopTo.done (EvalTo.ifE_true hc (EvalTo.pair (EvalTo.lit env s0 (.bool false))
        (EvalTo.snd (EvalTo.var (env := env) (loc := s0) (x := "st") rfl))))
    | cons e rest ih =>
      intro acc
      let s0 := ("st", Val.pair (Val.pair e.toVal (Val.ofList (rest.map CatalogEntry.toVal))) (Val.ofList acc)) :: l6
      have hne : (Val.pair e.toVal (Val.ofList (rest.map CatalogEntry.toVal)) == .nil) = false := rfl
      have hc0 : EvalTo env s0 (.eq (.fst (.var "st")) eNil) (.bool false) := by
        have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl)) (EvalTo.lit env s0 .nil)
        rw [hne] at h; exact h
      let s1 := ("entry", e.toVal) :: s0
      let s2 := ("rest", Val.ofList (rest.map CatalogEntry.toVal)) :: s1
      let s3 := ("acc", Val.ofList acc) :: s2
      let s4 := ("tName", .str e.name) :: s3
      let s5 := ("tIn", e.inType) :: s4
      let s6 := ("tOut", e.outType) :: s5
      let s7 := ("deps", Val.ofList e.deps) :: s6
      let s8 := ("reqPrims", Val.ofList e.reqPrims) :: s7
      have hmatch := EvalTo.eAnd
        (EvalTo.eq (EvalTo.var (env := env) (loc := s8) (x := "tIn") rfl) (EvalTo.var (env := env) (loc := s8) (x := "inT") rfl))
        (EvalTo.eq (EvalTo.var (env := env) (loc := s8) (x := "tOut") rfl) (EvalTo.var (env := env) (loc := s8) (x := "outT") rfl))
      have wrapS8 : ∀ {body : Expr} {v : Val}, EvalTo env s8 body v →
          body = (.ifE (eAnd (.eq (.var "tIn") (.var "inT")) (.eq (.var "tOut") (.var "outT")))
            (.letE "status"
              (.ifE (eNot (eSubset (.var "reqPrims") (.var "prims")))
                (eStr "missing-prim")
                (.letE "depsOk"
                  (.loop (.var "deps") "ds"
                    (.ifE (.eq (.var "ds") eNil) (eDone (eBool true))
                      (.letE "dRes" (eReadScoped (eStr "base") (eStr "export") (eTag "base-dep" (.fst (.var "ds"))))
                        (.ifE (.fst (.var "dRes")) (eCont (.snd (.var "ds"))) (eDone (eBool false))))))
                  (.ifE (.var "depsOk") (eStr "runnable") (eStr "missing-dep"))))
              (eCont (.pair (.var "rest") (.pair (.pair (.var "status") (.var "tName")) (.var "acc")))))
            (eCont (.pair (.var "rest") (.var "acc")))) →
          EvalTo env s0
            (.ifE (.eq (.fst (.var "st")) eNil) (eDone (.snd (.var "st")))
              (.letE "entry" (.fst (.fst (.var "st")))
                (.letE "rest" (.snd (.fst (.var "st")))
                  (.letE "acc" (.snd (.var "st"))
                    (.letE "tName" (.fst (.var "entry"))
                      (.letE "tIn" (.fst (.snd (.var "entry")))
                        (.letE "tOut" (.fst (.snd (.snd (.var "entry"))))
                          (.letE "deps" (.fst (.snd (.snd (.snd (.var "entry")))))
                            (.letE "reqPrims" (.snd (.snd (.snd (.snd (.var "entry"))))) body))))))))) v := by
        intro body v hb heq; subst heq
        exact EvalTo.ifE_false hc0
          (EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl)))
            (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := s1) (x := "st") rfl)))
              (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "st") rfl))
                (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s3) (x := "entry") rfl))
                  (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s4) (x := "entry") rfl)))
                    (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s5) (x := "entry") rfl))))
                      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s6) (x := "entry") rfl)))))
                        (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s7) (x := "entry") rfl))))) hb))))))))
      cases hm : ((e.inType == inT) && (e.outType == outT)) with
      | false =>
        rw [hm] at hmatch
        simp only [discoverSpec, hm, Bool.false_eq_true, ite_false]
        exact LoopTo.cont (wrapS8 (EvalTo.ifE_false hmatch
          (EvalTo.pair (EvalTo.lit env s8 (.bool true))
            (EvalTo.pair (EvalTo.var (env := env) (loc := s8) (x := "rest") rfl)
                         (EvalTo.var (env := env) (loc := s8) (x := "acc") rfl)))) rfl) (ih acc)
      | true =>
        rw [hm] at hmatch
        simp only [discoverSpec, hm, ite_true]
        have hsub := EvalTo.eNot (EvalTo.eSubset
          (EvalTo.var (env := env) (loc := s8) (x := "prims") (v := Val.ofList (env.corePrims.map Val.str)) rfl)
          (EvalTo.var (env := env) (loc := ("_sub_sup", Val.ofList (env.corePrims.map Val.str)) :: s8) (x := "reqPrims") rfl))
        let stStr := if !valListSubset e.reqPrims (env.corePrims.map Val.str) then "missing-prim"
                     else if depsAllPresent env e.deps then "runnable" else "missing-dep"
        have hstat : EvalTo env s8
            (.ifE (eNot (eSubset (.var "reqPrims") (.var "prims")))
              (eStr "missing-prim")
              (.letE "depsOk"
                (.loop (.var "deps") "ds"
                  (.ifE (.eq (.var "ds") eNil) (eDone (eBool true))
                    (.letE "dRes" (eReadScoped (eStr "base") (eStr "export") (eTag "base-dep" (.fst (.var "ds"))))
                      (.ifE (.fst (.var "dRes")) (eCont (.snd (.var "ds"))) (eDone (eBool false))))))
                (.ifE (.var "depsOk") (eStr "runnable") (eStr "missing-dep"))))
            (.str stStr) := by
          cases hps : valListSubset e.reqPrims (env.corePrims.map Val.str) with
          | false =>
            simp only [stStr, hps, Bool.not_false, ite_true]
            exact EvalTo.ifE_true (by simpa [hps] using hsub) (EvalTo.lit env s8 (.str "missing-prim"))
          | true =>
            have hdl := EvalTo.loop (EvalTo.var (env := env) (loc := s8) (x := "deps") rfl) (hdepLoop s8 e.deps)
            let s9 := ("depsOk", .bool (depsAllPresent env e.deps)) :: s8
            cases hdp : depsAllPresent env e.deps with
            | true =>
              simp only [stStr, hps, hdp, Bool.not_true, Bool.false_eq_true, ite_false, ite_true]
              rw [hdp] at hdl
              exact EvalTo.ifE_false (by simpa [hps] using hsub)
                (EvalTo.letE hdl (EvalTo.ifE_true (EvalTo.var (env := env) (loc := ("depsOk", .bool true) :: s8) (x := "depsOk") rfl)
                  (EvalTo.lit env _ (.str "runnable"))))
            | false =>
              simp only [stStr, hps, hdp, Bool.not_true, Bool.false_eq_true, ite_false]
              rw [hdp] at hdl
              exact EvalTo.ifE_false (by simpa [hps] using hsub)
                (EvalTo.letE hdl (EvalTo.ifE_false (EvalTo.var (env := env) (loc := ("depsOk", .bool false) :: s8) (x := "depsOk") rfl)
                  (EvalTo.lit env _ (.str "missing-dep"))))
        let s9 := ("status", .str stStr) :: s8
        have hstep := wrapS8 (EvalTo.ifE_true hmatch
          (EvalTo.letE hstat
            (EvalTo.pair (EvalTo.lit env s9 (.bool true))
              (EvalTo.pair (EvalTo.var (env := env) (loc := s9) (x := "rest") rfl)
                (EvalTo.pair (EvalTo.pair (EvalTo.var (env := env) (loc := s9) (x := "status") rfl)
                                          (EvalTo.var (env := env) (loc := s9) (x := "tName") rfl))
                             (EvalTo.var (env := env) (loc := s9) (x := "acc") rfl)))))) rfl
        have hih := ih (Val.tagged stStr (.str e.name) :: acc)
        have hrev : (discoverSpec env inT outT rest).reverse ++ (Val.tagged stStr (.str e.name) :: acc) =
                    (Val.tagged stStr (.str e.name) :: discoverSpec env inT outT rest).reverse ++ acc := by simp
        rw [hrev] at hih
        exact LoopTo.cont hstep hih
  have hloop := hmain catalog []
  rw [List.append_nil] at hloop
  have hrev := EvalTo.eRev (EvalTo.loop (EvalTo.pair (EvalTo.snd (EvalTo.var (env := env) (loc := l6) (x := "catRes") rfl)) (EvalTo.lit env l6 .nil)) hloop)
  rw [List.reverse_reverse] at hrev
  have hfull : EvalTo env l0 w2_1_discover (Val.ofList (discoverSpec env inT outT catalog)) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
          (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl))))
            (EvalTo.letE hread (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := l5) (x := "catRes") rfl))
              (EvalTo.letE (EvalTo.corePrims env l5) hrev))))))
  refine ⟨hfull.unique_ok hOk, ?_⟩
  -- Extract soundness of `"runnable"` from `discoverSpec`
  clear hfull hrev hloop hmain hdepLoop hread hOk hCat
  intro tName hMem
  induction catalog with
  | nil => simp [discoverSpec] at hMem
  | cons e rest ih =>
    simp only [discoverSpec] at hMem
    split at hMem
    · rename_i hIO
      cases List.mem_cons.mp hMem with
      | inl heq =>
        have hp := Val.pair.inj heq
        have hname : e.name = tName := Val.str.inj hp.2.symm
        have hTag := Val.str.inj hp.1.symm
        have hIO' := Bool.and_eq_true_iff.mp hIO
        cases hps : valListSubset e.reqPrims (env.corePrims.map Val.str) with
        | false => simp [hps] at hTag
        | true =>
          cases hdp : depsAllPresent env e.deps with
          | false => simp [hps, hdp] at hTag
          | true =>
            exact ⟨e, List.mem_cons_self, hname, beq_iff_eq.mp hIO'.1, beq_iff_eq.mp hIO'.2,
              (valListSubset_iff _ _).mp hps, (depsAllPresent_iff env e.deps).mp hdp⟩
      | inr htail =>
        rcases ih htail with ⟨e', he'm, restP⟩
        exact ⟨e', List.mem_cons_of_mem e he'm, restP⟩
    · rcases ih hMem with ⟨e', he'm, restP⟩
      exact ⟨e', List.mem_cons_of_mem e he'm, restP⟩

/-- Pure spec for W2.1(c) `w2_1_pin_drift` over a list of `(upLane, chName, pinPt)` pins. -/
def pinDriftSpec (env : EvalEnv) : List (String × String × Nat) → List Val
  | [] => []
  | (up, ch, pt) :: rest =>
    match env.readView (Val.scopedKey up "meta" (Val.tagged "channel" (.str ch))) with
    | some (.nat curPt) =>
        if pt < curPt then
          Val.tagged "ahead" (.pair (.str up) (.pair (.str ch) (.pair (.nat pt) (.nat curPt)))) :: pinDriftSpec env rest
        else pinDriftSpec env rest
    | _ => pinDriftSpec env rest

/-- Universal W2.1(c) Privacy & Correctness Theorem (closes Axis 2!):
    For EVERY `env`, `lane`, arbitrary `pins` (whose readable channels hold `Nat`
    points), and ALL `(fuel, bytes)`: any pin whose upstream channel is hidden /
    unreadable (`none` in `env.readView`) NEVER appears in the output of
    `w2_1_pin_drift`! -/
theorem w2_1_pin_drift_hides_inaccessible_channels (env : EvalEnv) (lane : String)
    (pins : List (String × String × Nat))
    (hPins : env.readView (Val.scopedKey lane "meta" (Val.tagged "pins" .nil)) =
      some (Val.ofList (pins.map (fun p => .pair (.str p.1) (.pair (.str p.2.1) (.nat p.2.2))))))
    (hNatCh : ∀ p ∈ pins, ∀ v, env.readView (Val.scopedKey p.1 "meta" (Val.tagged "channel" (.str p.2.1))) = some v → ∃ n, v = .nat n)
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input", .str lane)] w2_1_pin_drift = .ok out fl bl) :
    out = Val.ofList (pinDriftSpec env pins) ∧
    ∀ up ch p1 p2,
      env.readView (Val.scopedKey up "meta" (Val.tagged "channel" (.str ch))) = none →
      Val.tagged "ahead" (.pair (.str up) (.pair (.str ch) (.pair (.nat p1) (.nat p2)))) ∉ pinDriftSpec env pins := by
  let l0 : Locals := [("input", .str lane)]
  have hread := EvalTo.readScoped_some
    (EvalTo.var (env := env) (loc := l0) (x := "input") rfl)
    (EvalTo.lit env l0 (.str "meta"))
    (EvalTo.pair (EvalTo.lit env l0 (.str "pins")) (EvalTo.lit env l0 .nil)) hPins
  let l1 := ("pinsRes", .pair (.bool true) (Val.ofList (pins.map (fun p => .pair (.str p.1) (.pair (.str p.2.1) (.nat p.2.2)))))) :: l0
  have hloop : ∀ (rem : List (String × String × Nat)) (acc : List Val),
      (∀ p ∈ rem, ∀ v, env.readView (Val.scopedKey p.1 "meta" (Val.tagged "channel" (.str p.2.1))) = some v → ∃ n, v = .nat n) →
      LoopTo env l1 "st"
        (.ifE (.eq (.fst (.var "st")) eNil) (eDone (.snd (.var "st")))
          (.letE "pin" (.fst (.fst (.var "st")))
            (.letE "rest" (.snd (.fst (.var "st")))
              (.letE "acc" (.snd (.var "st"))
                (.letE "upLane" (.fst (.var "pin"))
                  (.letE "chName" (.fst (.snd (.var "pin")))
                    (.letE "pinPt" (.snd (.snd (.var "pin")))
                      (.letE "chRes" (eReadScoped (.var "upLane") (eStr "meta") (eTag "channel" (.var "chName")))
                        (.ifE (.fst (.var "chRes"))
                          (.ifE (eLt (.var "pinPt") (.snd (.var "chRes")))
                            (eCont (.pair (.var "rest")
                                          (.pair (eTag "ahead" (.pair (.var "upLane")
                                                                      (.pair (.var "chName")
                                                                             (.pair (.var "pinPt") (.snd (.var "chRes"))))))
                                                 (.var "acc"))))
                            (eCont (.pair (.var "rest") (.var "acc"))))
                          (eCont (.pair (.var "rest") (.var "acc"))))))))))))
        (.pair (Val.ofList (rem.map (fun p => .pair (.str p.1) (.pair (.str p.2.1) (.nat p.2.2))))) (Val.ofList acc))
        (Val.ofList ((pinDriftSpec env rem).reverse ++ acc)) := by
    intro rem
    induction rem with
    | nil =>
      intro acc _
      let s0 := ("st", Val.pair .nil (Val.ofList acc)) :: l1
      have hc : EvalTo env s0 (.eq (.fst (.var "st")) eNil) (.bool true) :=
        EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl)) (EvalTo.lit env s0 .nil)
      simp only [List.map_nil, pinDriftSpec, List.reverse_nil, List.nil_append]
      exact LoopTo.done (EvalTo.ifE_true hc (EvalTo.pair (EvalTo.lit env s0 (.bool false))
        (EvalTo.snd (EvalTo.var (env := env) (loc := s0) (x := "st") rfl))))
    | cons p rest ih =>
      intro acc hN
      rcases p with ⟨up, ch, pt⟩
      let pVal := Val.pair (.str up) (.pair (.str ch) (.nat pt))
      let restVal := Val.ofList (rest.map (fun q => .pair (.str q.1) (.pair (.str q.2.1) (.nat q.2.2))))
      let s0 := ("st", Val.pair (.pair pVal restVal) (Val.ofList acc)) :: l1
      have hne : (Val.pair pVal restVal == .nil) = false := rfl
      have hc0 : EvalTo env s0 (.eq (.fst (.var "st")) eNil) (.bool false) := by
        have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl)) (EvalTo.lit env s0 .nil)
        rw [hne] at h; exact h
      let s1 := ("pin", pVal) :: s0
      let s2 := ("rest", restVal) :: s1
      let s3 := ("acc", Val.ofList acc) :: s2
      let s4 := ("upLane", .str up) :: s3
      let s5 := ("chName", .str ch) :: s4
      let s6 := ("pinPt", .nat pt) :: s5
      have hNrest : ∀ q ∈ rest, ∀ v, env.readView (Val.scopedKey q.1 "meta" (Val.tagged "channel" (.str q.2.1))) = some v → ∃ n, v = .nat n :=
        fun q hq => hN q (List.mem_cons_of_mem _ hq)
      cases hch : env.readView (Val.scopedKey up "meta" (Val.tagged "channel" (.str ch))) with
      | none =>
        simp only [pinDriftSpec, hch]
        have hr := EvalTo.readScoped_none (EvalTo.var (env := env) (loc := s6) (x := "upLane") rfl)
          (EvalTo.lit env s6 (.str "meta"))
          (EvalTo.pair (EvalTo.lit env s6 (.str "channel")) (EvalTo.var (env := env) (loc := s6) (x := "chName") rfl)) hch
        let s7 := ("chRes", .pair (.bool false) .nil) :: s6
        exact LoopTo.cont (EvalTo.ifE_false hc0
          (EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl)))
            (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := s1) (x := "st") rfl)))
              (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "st") rfl))
                (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s3) (x := "pin") rfl))
                  (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s4) (x := "pin") rfl)))
                    (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s5) (x := "pin") rfl)))
                      (EvalTo.letE hr (EvalTo.ifE_false (EvalTo.fst (EvalTo.var (env := env) (loc := s7) (x := "chRes") rfl))
                        (EvalTo.pair (EvalTo.lit env s7 (.bool true))
                          (EvalTo.pair (EvalTo.var (env := env) (loc := s7) (x := "rest") rfl)
                                       (EvalTo.var (env := env) (loc := s7) (x := "acc") rfl)))))))))))) (ih acc hNrest)
      | some cv =>
        rcases hN (up, ch, pt) List.mem_cons_self cv hch with ⟨curPt, rfl⟩
        simp only [pinDriftSpec, hch]
        have hr := EvalTo.readScoped_some (EvalTo.var (env := env) (loc := s6) (x := "upLane") rfl)
          (EvalTo.lit env s6 (.str "meta"))
          (EvalTo.pair (EvalTo.lit env s6 (.str "channel")) (EvalTo.var (env := env) (loc := s6) (x := "chName") rfl)) hch
        let s7 := ("chRes", .pair (.bool true) (.nat curPt)) :: s6
        have hlt := EvalTo.eLt (EvalTo.var (env := env) (loc := s7) (x := "pinPt") rfl)
                               (EvalTo.snd (EvalTo.var (env := env) (loc := s7) (x := "chRes") rfl))
        by_cases hcmp : pt < curPt
        · simp only [hcmp, ite_true]
          let item := Val.tagged "ahead" (.pair (.str up) (.pair (.str ch) (.pair (.nat pt) (.nat curPt))))
          have hih := ih (item :: acc) hNrest
          have hrev : (pinDriftSpec env rest).reverse ++ (item :: acc) = (item :: pinDriftSpec env rest).reverse ++ acc := by simp
          rw [hrev] at hih
          exact LoopTo.cont (EvalTo.ifE_false hc0
            (EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl)))
              (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := s1) (x := "st") rfl)))
                (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "st") rfl))
                  (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s3) (x := "pin") rfl))
                    (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s4) (x := "pin") rfl)))
                      (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s5) (x := "pin") rfl)))
                        (EvalTo.letE hr (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := s7) (x := "chRes") rfl))
                          (EvalTo.ifE_true (by rw [decide_eq_true hcmp] at hlt; exact hlt)
                            (EvalTo.pair (EvalTo.lit env s7 (.bool true))
                              (EvalTo.pair (EvalTo.var (env := env) (loc := s7) (x := "rest") rfl)
                                (EvalTo.pair (EvalTo.pair (EvalTo.lit env s7 (.str "ahead"))
                                  (EvalTo.pair (EvalTo.var (env := env) (loc := s7) (x := "upLane") rfl)
                                    (EvalTo.pair (EvalTo.var (env := env) (loc := s7) (x := "chName") rfl)
                                      (EvalTo.pair (EvalTo.var (env := env) (loc := s7) (x := "pinPt") rfl)
                                                   (EvalTo.snd (EvalTo.var (env := env) (loc := s7) (x := "chRes") rfl))))))
                                  (EvalTo.var (env := env) (loc := s7) (x := "acc") rfl)))))))))))))) hih
        · simp only [hcmp, ite_false]
          exact LoopTo.cont (EvalTo.ifE_false hc0
            (EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl)))
              (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := s1) (x := "st") rfl)))
                (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "st") rfl))
                  (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s3) (x := "pin") rfl))
                    (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s4) (x := "pin") rfl)))
                      (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s5) (x := "pin") rfl)))
                        (EvalTo.letE hr (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := s7) (x := "chRes") rfl))
                          (EvalTo.ifE_false (by rw [decide_eq_false hcmp] at hlt; exact hlt)
                            (EvalTo.pair (EvalTo.lit env s7 (.bool true))
                              (EvalTo.pair (EvalTo.var (env := env) (loc := s7) (x := "rest") rfl)
                                           (EvalTo.var (env := env) (loc := s7) (x := "acc") rfl))))))))))))) (ih acc hNrest)
  have hL := hloop pins [] hNatCh
  rw [List.append_nil] at hL
  have hrev := EvalTo.eRev (EvalTo.loop (EvalTo.pair (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "pinsRes") rfl)) (EvalTo.lit env l1 .nil)) hL)
  rw [List.reverse_reverse] at hrev
  have hfull : EvalTo env l0 w2_1_pin_drift (Val.ofList (pinDriftSpec env pins)) :=
    EvalTo.letE hread (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := l1) (x := "pinsRes") rfl)) hrev)
  refine ⟨hfull.unique_ok hOk, ?_⟩
  clear hfull hrev hL hloop hread hOk hPins hNatCh
  intro up ch p1 p2 hNone hMem
  induction pins with
  | nil => simp [pinDriftSpec] at hMem
  | cons q rest ih =>
    rcases q with ⟨qu, qc, qp⟩
    simp only [pinDriftSpec] at hMem
    cases hq : env.readView (Val.scopedKey qu "meta" (Val.tagged "channel" (.str qc))) with
    | none => simp only [hq] at hMem; exact ih hMem
    | some v =>
      cases v with
      | nat curPt =>
        simp only [hq] at hMem
        split at hMem
        · cases List.mem_cons.mp hMem with
          | inl heq =>
            have h1 := Val.pair.inj (Val.pair.inj heq).2
            have hu : up = qu := Val.str.inj h1.1
            have hc' : ch = qc := Val.str.inj (Val.pair.inj h1.2).1
            subst hu; subst hc'; rw [hNone] at hq; cases hq
          | inr htail => exact ih htail
        · exact ih hMem
      | _ => simp only [hq] at hMem; exact ih hMem

/-! ============================================================================
    W2.2 · K-Deep Named-Channel Overlays (`Value | Hide | Inherit`) & Diamonds
    ============================================================================ -/

/-- Universal W2.2: local `Value` ALWAYS wins immediately over any upstream graph. -/
theorem w2_2_value_wins_over_upstream (env : EvalEnv) (lane key : String) (pt maxHops : Nat) (v : Val)
    (hHops : 0 < maxHops)
    (hVal : env.readView (Val.scopedKey lane "export" (Val.tagged "slot" (.pair (.nat pt) (.str key)))) = some (Val.tagged "Value" v))
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input", .pair (.str lane) (.pair (Val.tagged "pin" (.nat pt)) (.pair (.str key) (.nat maxHops))))] w2_2_resolve = .ok out fl bl) :
    out = Val.tagged "found" (.pair v (.pair (.str lane) (.nat pt))) := by
  let startSpec := Val.tagged "pin" (.nat pt)
  let inp := Val.pair (.str lane) (.pair startSpec (.pair (.str key) (.nat maxHops)))
  let l0 : Locals := [("input", inp)]
  let l1 := ("startLane", .str lane) :: l0
  let l2 := ("startSpec", startSpec) :: l1
  let l3 := ("key", .str key) :: l2
  let l4 := ("maxHops", .nat maxHops) :: l3
  let frame0 := Val.pair (.str lane) (.pair startSpec .nil)
  let stack0 := Val.pair frame0 .nil
  let st0 := Val.pair stack0 (.pair .nil (.nat maxHops))
  let s0 := ("st", st0) :: l4
  let s1 := ("stack", stack0) :: s0
  let s2 := ("explored", Val.nil) :: s1
  let s3 := ("hops", .nat maxHops) :: s2
  have hneSt : (stack0 == .nil) = false := rfl
  have hcSt : EvalTo env s3 (.eq (.var "stack") eNil) (.bool false) := by
    have h := EvalTo.eq (EvalTo.var (env := env) (loc := s3) (x := "stack") rfl) (EvalTo.lit env s3 .nil)
    rw [hneSt] at h; exact h
  have hneH : (Val.nat maxHops == .nat 0) = false := beq_false_of_ne (fun h => by cases h; omega)
  have hcH : EvalTo env s3 (.eq (.var "hops") (eNat 0)) (.bool false) := by
    have h := EvalTo.eq (EvalTo.var (env := env) (loc := s3) (x := "hops") rfl) (EvalTo.lit env s3 (.nat 0))
    rw [hneH] at h; exact h
  let s4 := ("frame", frame0) :: s3
  let s5 := ("restStack", Val.nil) :: s4
  let s6 := ("curLane", .str lane) :: s5
  let s7 := ("curSpec", startSpec) :: s6
  let s8 := ("anc", Val.nil) :: s7
  have hpinEq : EvalTo env s8 (.eq (.fst (.var "curSpec")) (eStr "pin")) (.bool true) :=
    EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := s8) (x := "curSpec") rfl)) (EvalTo.lit env s8 (.str "pin"))
  let s9 := ("ptRes", .pair (.bool true) (.nat pt)) :: s8
  let s10 := ("curPt", .nat pt) :: s9
  let nk := Val.pair (.str lane) (.nat pt)
  let s11 := ("nodeKey", nk) :: s10
  have hmA := EvalTo.eMem (env := env) (loc := s11) (EvalTo.var (env := env) (loc := s11) (x := "nodeKey") rfl)
    (EvalTo.var (env := env) (loc := ("_mem_x", nk) :: s11) (x := "anc") (v := Val.ofList []) rfl)
  have hmE := EvalTo.eMem (env := env) (loc := s11) (EvalTo.var (env := env) (loc := s11) (x := "nodeKey") rfl)
    (EvalTo.var (env := env) (loc := ("_mem_x", nk) :: s11) (x := "explored") (v := Val.ofList []) rfl)
  have hslot := EvalTo.readScoped_some
    (EvalTo.var (env := env) (loc := s11) (x := "curLane") rfl)
    (EvalTo.lit env s11 (.str "export"))
    (EvalTo.pair (EvalTo.lit env s11 (.str "slot"))
      (EvalTo.pair (EvalTo.var (env := env) (loc := s11) (x := "curPt") rfl)
                   (EvalTo.var (env := env) (loc := s11) (x := "key") rfl))) hVal
  let s12 := ("slotRes", .pair (.bool true) (Val.tagged "Value" v)) :: s11
  have hvalCond := EvalTo.eAnd (EvalTo.fst (EvalTo.var (env := env) (loc := s12) (x := "slotRes") rfl))
    (EvalTo.eq (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s12) (x := "slotRes") rfl))) (EvalTo.lit env s12 (.str "Value")))
  have hinit := EvalTo.pair
    (EvalTo.pair (EvalTo.pair (EvalTo.var (env := env) (loc := l4) (x := "startLane") rfl)
                              (EvalTo.pair (EvalTo.var (env := env) (loc := l4) (x := "startSpec") rfl) (EvalTo.lit env l4 .nil)))
                 (EvalTo.lit env l4 .nil))
    (EvalTo.pair (EvalTo.lit env l4 .nil) (EvalTo.var (env := env) (loc := l4) (x := "maxHops") rfl))
  have hfull : EvalTo env l0 w2_2_resolve (Val.tagged "found" (.pair v (.pair (.str lane) (.nat pt)))) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
          (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl))))
            (EvalTo.loop hinit (LoopTo.done
              (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl))
                (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s1) (x := "st") rfl)))
                  (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "st") rfl)))
                    (EvalTo.ifE_false hcSt (EvalTo.ifE_false hcH
                      (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s3) (x := "stack") rfl))
                        (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s4) (x := "stack") rfl))
                          (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s5) (x := "frame") rfl))
                            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s6) (x := "frame") rfl)))
                              (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s7) (x := "frame") rfl)))
                                (EvalTo.letE
                                  (EvalTo.ifE_true hpinEq (EvalTo.pair (EvalTo.lit env s8 (.bool true)) (EvalTo.snd (EvalTo.var (env := env) (loc := s8) (x := "curSpec") rfl))))
                                  (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := s9) (x := "ptRes") rfl))
                                    (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s9) (x := "ptRes") rfl))
                                      (EvalTo.letE (EvalTo.pair (EvalTo.var (env := env) (loc := s10) (x := "curLane") rfl)
                                                                (EvalTo.var (env := env) (loc := s10) (x := "curPt") rfl))
                                        (EvalTo.ifE_false hmA (EvalTo.ifE_false hmE (EvalTo.letE hslot
                                          (EvalTo.ifE_true hvalCond
                                            (EvalTo.pair (EvalTo.lit env s12 (.bool false))
                                              (EvalTo.pair (EvalTo.lit env s12 (.str "found"))
                                                (EvalTo.pair (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s12) (x := "slotRes") rfl)))
                                                             (EvalTo.var (env := env) (loc := s12) (x := "nodeKey") rfl)))))))))))))))))))))))))))
  exact hfull.unique_ok hOk

/-- Universal W2.2: local `Hide` ALWAYS stops inheritance immediately. -/
theorem w2_2_hide_blocks_upstream (env : EvalEnv) (lane key : String) (pt maxHops : Nat) (hv : Val)
    (hHops : 0 < maxHops)
    (hHide : env.readView (Val.scopedKey lane "export" (Val.tagged "slot" (.pair (.nat pt) (.str key)))) = some (Val.tagged "Hide" hv))
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input", .pair (.str lane) (.pair (Val.tagged "pin" (.nat pt)) (.pair (.str key) (.nat maxHops))))] w2_2_resolve = .ok out fl bl) :
    out = Val.tagged "hidden" (.pair (.str lane) (.nat pt)) := by
  let startSpec := Val.tagged "pin" (.nat pt)
  let inp := Val.pair (.str lane) (.pair startSpec (.pair (.str key) (.nat maxHops)))
  let l0 : Locals := [("input", inp)]
  let l1 := ("startLane", .str lane) :: l0
  let l2 := ("startSpec", startSpec) :: l1
  let l3 := ("key", .str key) :: l2
  let l4 := ("maxHops", .nat maxHops) :: l3
  let frame0 := Val.pair (.str lane) (.pair startSpec .nil)
  let stack0 := Val.pair frame0 .nil
  let st0 := Val.pair stack0 (.pair .nil (.nat maxHops))
  let s0 := ("st", st0) :: l4
  let s1 := ("stack", stack0) :: s0
  let s2 := ("explored", Val.nil) :: s1
  let s3 := ("hops", .nat maxHops) :: s2
  have hneSt : (stack0 == .nil) = false := rfl
  have hcSt : EvalTo env s3 (.eq (.var "stack") eNil) (.bool false) := by
    have h := EvalTo.eq (EvalTo.var (env := env) (loc := s3) (x := "stack") rfl) (EvalTo.lit env s3 .nil)
    rw [hneSt] at h; exact h
  have hneH : (Val.nat maxHops == .nat 0) = false := beq_false_of_ne (fun h => by cases h; omega)
  have hcH : EvalTo env s3 (.eq (.var "hops") (eNat 0)) (.bool false) := by
    have h := EvalTo.eq (EvalTo.var (env := env) (loc := s3) (x := "hops") rfl) (EvalTo.lit env s3 (.nat 0))
    rw [hneH] at h; exact h
  let s4 := ("frame", frame0) :: s3
  let s5 := ("restStack", Val.nil) :: s4
  let s6 := ("curLane", .str lane) :: s5
  let s7 := ("curSpec", startSpec) :: s6
  let s8 := ("anc", Val.nil) :: s7
  have hpinEq : EvalTo env s8 (.eq (.fst (.var "curSpec")) (eStr "pin")) (.bool true) :=
    EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := s8) (x := "curSpec") rfl)) (EvalTo.lit env s8 (.str "pin"))
  let s9 := ("ptRes", .pair (.bool true) (.nat pt)) :: s8
  let s10 := ("curPt", .nat pt) :: s9
  let nk := Val.pair (.str lane) (.nat pt)
  let s11 := ("nodeKey", nk) :: s10
  have hmA := EvalTo.eMem (env := env) (loc := s11) (EvalTo.var (env := env) (loc := s11) (x := "nodeKey") rfl)
    (EvalTo.var (env := env) (loc := ("_mem_x", nk) :: s11) (x := "anc") (v := Val.ofList []) rfl)
  have hmE := EvalTo.eMem (env := env) (loc := s11) (EvalTo.var (env := env) (loc := s11) (x := "nodeKey") rfl)
    (EvalTo.var (env := env) (loc := ("_mem_x", nk) :: s11) (x := "explored") (v := Val.ofList []) rfl)
  have hslot := EvalTo.readScoped_some
    (EvalTo.var (env := env) (loc := s11) (x := "curLane") rfl)
    (EvalTo.lit env s11 (.str "export"))
    (EvalTo.pair (EvalTo.lit env s11 (.str "slot"))
      (EvalTo.pair (EvalTo.var (env := env) (loc := s11) (x := "curPt") rfl)
                   (EvalTo.var (env := env) (loc := s11) (x := "key") rfl))) hHide
  let s12 := ("slotRes", .pair (.bool true) (Val.tagged "Hide" hv)) :: s11
  have hneVal : (Val.str "Hide" == Val.str "Value") = false := rfl
  have hvalEq : EvalTo env s12 (.eq (.fst (.snd (.var "slotRes"))) (eStr "Value")) (.bool false) := by
    have h := EvalTo.eq (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s12) (x := "slotRes") rfl))) (EvalTo.lit env s12 (.str "Value"))
    rw [hneVal] at h; exact h
  have hvalCond := EvalTo.eAnd (EvalTo.fst (EvalTo.var (env := env) (loc := s12) (x := "slotRes") rfl)) hvalEq
  have hhideCond := EvalTo.eAnd (EvalTo.fst (EvalTo.var (env := env) (loc := s12) (x := "slotRes") rfl))
    (EvalTo.eq (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s12) (x := "slotRes") rfl))) (EvalTo.lit env s12 (.str "Hide")))
  have hinit := EvalTo.pair
    (EvalTo.pair (EvalTo.pair (EvalTo.var (env := env) (loc := l4) (x := "startLane") rfl)
                              (EvalTo.pair (EvalTo.var (env := env) (loc := l4) (x := "startSpec") rfl) (EvalTo.lit env l4 .nil)))
                 (EvalTo.lit env l4 .nil))
    (EvalTo.pair (EvalTo.lit env l4 .nil) (EvalTo.var (env := env) (loc := l4) (x := "maxHops") rfl))
  have hfull : EvalTo env l0 w2_2_resolve (Val.tagged "hidden" (.pair (.str lane) (.nat pt))) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
          (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl))))
            (EvalTo.loop hinit (LoopTo.done
              (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl))
                (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s1) (x := "st") rfl)))
                  (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "st") rfl)))
                    (EvalTo.ifE_false hcSt (EvalTo.ifE_false hcH
                      (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s3) (x := "stack") rfl))
                        (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s4) (x := "stack") rfl))
                          (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s5) (x := "frame") rfl))
                            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s6) (x := "frame") rfl)))
                              (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s7) (x := "frame") rfl)))
                                (EvalTo.letE
                                  (EvalTo.ifE_true hpinEq (EvalTo.pair (EvalTo.lit env s8 (.bool true)) (EvalTo.snd (EvalTo.var (env := env) (loc := s8) (x := "curSpec") rfl))))
                                  (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := s9) (x := "ptRes") rfl))
                                    (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s9) (x := "ptRes") rfl))
                                      (EvalTo.letE (EvalTo.pair (EvalTo.var (env := env) (loc := s10) (x := "curLane") rfl)
                                                                (EvalTo.var (env := env) (loc := s10) (x := "curPt") rfl))
                                        (EvalTo.ifE_false hmA (EvalTo.ifE_false hmE (EvalTo.letE hslot
                                          (EvalTo.ifE_false hvalCond (EvalTo.ifE_true hhideCond
                                            (EvalTo.pair (EvalTo.lit env s12 (.bool false))
                                              (EvalTo.pair (EvalTo.lit env s12 (.str "hidden"))
                                                           (EvalTo.var (env := env) (loc := s12) (x := "nodeKey") rfl)))))))))))))))))))))))))))
  exact hfull.unique_ok hOk

set_option maxRecDepth 65536 in
/-- Single-witness kernel-checked theorem (`W2-5` fix verification!):
    Verifies on `eval` that hardened `w2_2_resolve`:
      1. Resolves multi-channel diamond `sid -> [teamA -> base@1, teamB -> base@:stable(=5)]`
         to `("found", ("v5", ("base", 5)))` (closing `W2-5(a)`!),
      2. Resolves historical self-pin `laneA@2 -> laneA@1` to `("found", ("v1", ("laneA", 1)))`
         without false cycle (closing `W2-5(b)`!),
      3. Deterministically catches true cycle `cycA@1 -> cycB@1 -> cycA@1`! -/
theorem w2_2_diamond_self_pin_and_cycle_kernel_checked :
    let env := EvalEnv.fromAssoc [
      (Val.scopedKey "sid" "meta" (Val.tagged "channel" (.str ":head")), .nat 1),
      (Val.scopedKey "sid" "meta" (Val.tagged "builds-on" (.nat 1)), Val.ofList [
        .pair (.str "teamA") (Val.tagged "pin" (.nat 1)),
        .pair (.str "teamB") (Val.tagged "pin" (.nat 1))
      ]),
      (Val.scopedKey "teamA" "meta" (Val.tagged "builds-on" (.nat 1)), Val.ofList [
        .pair (.str "base") (Val.tagged "pin" (.nat 1))
      ]),
      (Val.scopedKey "teamB" "meta" (Val.tagged "builds-on" (.nat 1)), Val.ofList [
        .pair (.str "base") (Val.tagged "chan" (.str ":stable"))
      ]),
      (Val.scopedKey "base" "meta" (Val.tagged "channel" (.str ":stable")), .nat 5),
      (Val.scopedKey "base" "export" (Val.tagged "slot" (.pair (.nat 5) (.str "new-tool"))), Val.tagged "Value" (.str "v5")),
      (Val.scopedKey "laneA" "meta" (Val.tagged "builds-on" (.nat 2)), Val.ofList [
        .pair (.str "laneA") (Val.tagged "pin" (.nat 1))
      ]),
      (Val.scopedKey "laneA" "export" (Val.tagged "slot" (.pair (.nat 1) (.str "k"))), Val.tagged "Value" (.str "v1")),
      (Val.scopedKey "cycA" "meta" (Val.tagged "builds-on" (.nat 1)), Val.ofList [.pair (.str "cycB") (Val.tagged "pin" (.nat 1))]),
      (Val.scopedKey "cycB" "meta" (Val.tagged "builds-on" (.nat 1)), Val.ofList [.pair (.str "cycA") (Val.tagged "pin" (.nat 1))])
    ]
    (∃ fl bl, eval 20000 20000 env [("input", .pair (.str "sid") (.pair (Val.tagged "chan" (.str ":head")) (.pair (.str "new-tool") (.nat 10))))]
      w2_2_resolve = .ok (Val.tagged "found" (.pair (.str "v5") (.pair (.str "base") (.nat 5)))) fl bl) ∧
    (∃ fl bl, eval 20000 20000 env [("input", .pair (.str "laneA") (.pair (Val.tagged "pin" (.nat 2)) (.pair (.str "k") (.nat 10))))]
      w2_2_resolve = .ok (Val.tagged "found" (.pair (.str "v1") (.pair (.str "laneA") (.nat 1)))) fl bl) ∧
    (∃ fl bl, eval 20000 20000 env [("input", .pair (.str "cycA") (.pair (Val.tagged "pin" (.nat 1)) (.pair (.str "k") (.nat 10))))]
      w2_2_resolve = .ok (Val.tagged "cycle" (.pair (.pair (.str "cycA") (.nat 1))
        (Val.ofList [.pair (.str "cycB") (.nat 1), .pair (.str "cycA") (.nat 1)]))) fl bl) :=
  ⟨⟨_, _, rfl⟩, ⟨_, _, rfl⟩, ⟨_, _, rfl⟩⟩

/-! ============================================================================
    W2.3 · Universal Voucher Stripping, Compiler Validation, & Whole-Bundle Promotion
    ============================================================================ -/

/-- Universal helper: `w2_3_strip_vouchers_expr` evaluates ANY `Val` to `Val.stripVouchersSpec v`. -/
theorem w2_3_strip_vouchers_expr_eval {env : EvalEnv} {loc : Locals} {vE : Expr} {v : Val}
    (hv : EvalTo env loc vE v) :
    EvalTo env loc (w2_3_strip_vouchers_expr vE) (Val.stripVouchersSpec v) := by
  let stepBody : Expr :=
    .letE "_sv_w" (.fst (.var "_sv_st"))
      (.letE "_sv_r" (.snd (.var "_sv_st"))
        (.ifE (.eq (.var "_sv_w") eNil) (eDone (.fst (.var "_sv_r")))
          (.letE "_sv_fr" (.fst (.var "_sv_w"))
            (.letE "_sv_wr" (.snd (.var "_sv_w"))
              (.ifE (.eq (.fst (.var "_sv_fr")) (eStr "v"))
                (.letE "_sv_x" (.snd (.var "_sv_fr"))
                  (.ifE (.eq (.tagOf (.var "_sv_x")) (eStr "voucher"))
                    (eCont (.pair (.var "_sv_wr") (.pair eNil (.var "_sv_r"))))
                    (.ifE (.eq (.tagOf (.var "_sv_x")) (eStr "pair"))
                      (eCont (.pair (.pair (eTag "v" (.fst (.var "_sv_x")))
                                    (.pair (eTag "v" (.snd (.var "_sv_x")))
                                    (.pair (eTag "p" eNil) (.var "_sv_wr"))))
                                    (.var "_sv_r")))
                      (eCont (.pair (.var "_sv_wr") (.pair (.var "_sv_x") (.var "_sv_r")))))))
                (eCont (.pair (.var "_sv_wr")
                              (.pair (.pair (.fst (.snd (.var "_sv_r"))) (.fst (.var "_sv_r")))
                                     (.snd (.snd (.var "_sv_r")))))))))))
  have hleaf : ∀ (x : Val), x.tagName ≠ "voucher" → x.tagName ≠ "pair" → Val.stripVouchersSpec x = x →
      ∀ wr r res,
      LoopTo env loc "_sv_st" stepBody (.pair wr (.pair x r)) res →
      LoopTo env loc "_sv_st" stepBody (.pair (.pair (Val.tagged "v" x) wr) r) res := by
    intro x hnv hnp _ wr r res hcont
    let l0 := ("_sv_st", Val.pair (.pair (Val.tagged "v" x) wr) r) :: loc
    let l1 := ("_sv_w", Val.pair (Val.tagged "v" x) wr) :: l0
    let l2 := ("_sv_r", r) :: l1
    have hneW : (Val.pair (Val.tagged "v" x) wr == .nil) = false := rfl
    have hcW : EvalTo env l2 (.eq (.var "_sv_w") eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.var (env := env) (loc := l2) (x := "_sv_w") rfl) (EvalTo.lit env l2 .nil)
      rw [hneW] at h; exact h
    let l3 := ("_sv_fr", Val.tagged "v" x) :: l2
    let l4 := ("_sv_wr", wr) :: l3
    let l5 := ("_sv_x", x) :: l4
    have hneVch : (Val.str x.tagName == Val.str "voucher") = false := beq_false_of_ne (fun h => hnv (Val.str.inj h))
    have hnePair : (Val.str x.tagName == Val.str "pair") = false := beq_false_of_ne (fun h => hnp (Val.str.inj h))
    have hcVch : EvalTo env l5 (.eq (.tagOf (.var "_sv_x")) (eStr "voucher")) (.bool false) := by
      have h := EvalTo.eq (EvalTo.tagOf (EvalTo.var (env := env) (loc := l5) (x := "_sv_x") rfl)) (EvalTo.lit env l5 (.str "voucher"))
      rw [hneVch] at h; exact h
    have hcPair : EvalTo env l5 (.eq (.tagOf (.var "_sv_x")) (eStr "pair")) (.bool false) := by
      have h := EvalTo.eq (EvalTo.tagOf (EvalTo.var (env := env) (loc := l5) (x := "_sv_x") rfl)) (EvalTo.lit env l5 (.str "pair"))
      rw [hnePair] at h; exact h
    have hstep : EvalTo env l0 stepBody (.pair (.bool true) (.pair wr (.pair x r))) :=
      EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "_sv_st") rfl))
        (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "_sv_st") rfl))
          (EvalTo.ifE_false hcW
            (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l2) (x := "_sv_w") rfl))
              (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "_sv_w") rfl))
                (EvalTo.ifE_true (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l4) (x := "_sv_fr") rfl)) (EvalTo.lit env l4 (.str "v")))
                  (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "_sv_fr") rfl))
                    (EvalTo.ifE_false hcVch (EvalTo.ifE_false hcPair
                      (EvalTo.pair (EvalTo.lit env l5 (.bool true))
                        (EvalTo.pair (EvalTo.var (env := env) (loc := l5) (x := "_sv_wr") rfl)
                          (EvalTo.pair (EvalTo.var (env := env) (loc := l5) (x := "_sv_x") rfl)
                                       (EvalTo.var (env := env) (loc := l5) (x := "_sv_r") rfl))))))))))))
    exact LoopTo.cont hstep hcont
  have hsingle : ∀ (x : Val) (wr r res : Val),
      LoopTo env loc "_sv_st" stepBody (.pair wr (.pair (Val.stripVouchersSpec x) r)) res →
      LoopTo env loc "_sv_st" stepBody (.pair (.pair (Val.tagged "v" x) wr) r) res := by
    intro x
    induction x with
    | nil => exact hleaf .nil (by simp [Val.tagName]) (by simp [Val.tagName]) rfl
    | bool b => exact hleaf (.bool b) (by simp [Val.tagName]) (by simp [Val.tagName]) rfl
    | nat n => exact hleaf (.nat n) (by simp [Val.tagName]) (by simp [Val.tagName]) rfl
    | str s => exact hleaf (.str s) (by simp [Val.tagName]) (by simp [Val.tagName]) rfl
    | voucher vd =>
      intro wr r res hcont
      let l0 := ("_sv_st", Val.pair (.pair (Val.tagged "v" (.voucher vd)) wr) r) :: loc
      let l1 := ("_sv_w", Val.pair (Val.tagged "v" (.voucher vd)) wr) :: l0
      let l2 := ("_sv_r", r) :: l1
      have hneW : (Val.pair (Val.tagged "v" (.voucher vd)) wr == .nil) = false := rfl
      have hcW : EvalTo env l2 (.eq (.var "_sv_w") eNil) (.bool false) := by
        have h := EvalTo.eq (EvalTo.var (env := env) (loc := l2) (x := "_sv_w") rfl) (EvalTo.lit env l2 .nil)
        rw [hneW] at h; exact h
      let l3 := ("_sv_fr", Val.tagged "v" (.voucher vd)) :: l2
      let l4 := ("_sv_wr", wr) :: l3
      let l5 := ("_sv_x", Val.voucher vd) :: l4
      have hstep : EvalTo env l0 stepBody (.pair (.bool true) (.pair wr (.pair .nil r))) :=
        EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "_sv_st") rfl))
        (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "_sv_st") rfl))
          (EvalTo.ifE_false hcW
            (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l2) (x := "_sv_w") rfl))
              (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "_sv_w") rfl))
                (EvalTo.ifE_true (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l4) (x := "_sv_fr") rfl)) (EvalTo.lit env l4 (.str "v")))
                  (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "_sv_fr") rfl))
                    (EvalTo.ifE_true (EvalTo.eq (EvalTo.tagOf (EvalTo.var (env := env) (loc := l5) (x := "_sv_x") rfl)) (EvalTo.lit env l5 (.str "voucher")))
                      (EvalTo.pair (EvalTo.lit env l5 (.bool true))
                        (EvalTo.pair (EvalTo.var (env := env) (loc := l5) (x := "_sv_wr") rfl)
                          (EvalTo.pair (EvalTo.lit env l5 .nil) (EvalTo.var (env := env) (loc := l5) (x := "_sv_r") rfl)))))))))))
      exact LoopTo.cont hstep hcont
    | pair a b iha ihb =>
      intro wr r res hcont
      let l0 := ("_sv_st", Val.pair (.pair (Val.tagged "v" (.pair a b)) wr) r) :: loc
      let l1 := ("_sv_w", Val.pair (Val.tagged "v" (.pair a b)) wr) :: l0
      let l2 := ("_sv_r", r) :: l1
      have hneW : (Val.pair (Val.tagged "v" (.pair a b)) wr == .nil) = false := rfl
      have hcW : EvalTo env l2 (.eq (.var "_sv_w") eNil) (.bool false) := by
        have h := EvalTo.eq (EvalTo.var (env := env) (loc := l2) (x := "_sv_w") rfl) (EvalTo.lit env l2 .nil)
        rw [hneW] at h; exact h
      let l3 := ("_sv_fr", Val.tagged "v" (.pair a b)) :: l2
      let l4 := ("_sv_wr", wr) :: l3
      let l5 := ("_sv_x", Val.pair a b) :: l4
      have hneVch : (Val.str (Val.pair a b).tagName == Val.str "voucher") = false := rfl
      have hcVch : EvalTo env l5 (.eq (.tagOf (.var "_sv_x")) (eStr "voucher")) (.bool false) := by
        have h := EvalTo.eq (EvalTo.tagOf (EvalTo.var (env := env) (loc := l5) (x := "_sv_x") rfl)) (EvalTo.lit env l5 (.str "voucher"))
        rw [hneVch] at h; exact h
      have hpush : EvalTo env l0 stepBody (.pair (.bool true) (.pair (.pair (Val.tagged "v" a) (.pair (Val.tagged "v" b) (.pair (Val.tagged "p" .nil) wr))) r)) :=
        EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "_sv_st") rfl))
        (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "_sv_st") rfl))
          (EvalTo.ifE_false hcW
            (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l2) (x := "_sv_w") rfl))
              (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "_sv_w") rfl))
                (EvalTo.ifE_true (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l4) (x := "_sv_fr") rfl)) (EvalTo.lit env l4 (.str "v")))
                  (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "_sv_fr") rfl))
                    (EvalTo.ifE_false hcVch (EvalTo.ifE_true (EvalTo.eq (EvalTo.tagOf (EvalTo.var (env := env) (loc := l5) (x := "_sv_x") rfl)) (EvalTo.lit env l5 (.str "pair")))
                      (EvalTo.pair (EvalTo.lit env l5 (.bool true))
                        (EvalTo.pair
                          (EvalTo.pair (EvalTo.pair (EvalTo.lit env l5 (.str "v")) (EvalTo.fst (EvalTo.var (env := env) (loc := l5) (x := "_sv_x") rfl)))
                            (EvalTo.pair (EvalTo.pair (EvalTo.lit env l5 (.str "v")) (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "_sv_x") rfl)))
                              (EvalTo.pair (EvalTo.pair (EvalTo.lit env l5 (.str "p")) (EvalTo.lit env l5 .nil))
                                           (EvalTo.var (env := env) (loc := l5) (x := "_sv_wr") rfl))))
                          (EvalTo.var (env := env) (loc := l5) (x := "_sv_r") rfl)))))))))))
      let p0 := ("_sv_st", Val.pair (.pair (Val.tagged "p" .nil) wr) (.pair (Val.stripVouchersSpec b) (.pair (Val.stripVouchersSpec a) r))) :: loc
      let p1 := ("_sv_w", Val.pair (Val.tagged "p" .nil) wr) :: p0
      let p2 := ("_sv_r", Val.pair (Val.stripVouchersSpec b) (.pair (Val.stripVouchersSpec a) r)) :: p1
      have hneWP : (Val.pair (Val.tagged "p" .nil) wr == .nil) = false := rfl
      have hcWP : EvalTo env p2 (.eq (.var "_sv_w") eNil) (.bool false) := by
        have h := EvalTo.eq (EvalTo.var (env := env) (loc := p2) (x := "_sv_w") rfl) (EvalTo.lit env p2 .nil)
        rw [hneWP] at h; exact h
      let p3 := ("_sv_fr", Val.tagged "p" .nil) :: p2
      let p4 := ("_sv_wr", wr) :: p3
      have hnePV : (Val.str "p" == Val.str "v") = false := rfl
      have hcPV : EvalTo env p4 (.eq (.fst (.var "_sv_fr")) (eStr "v")) (.bool false) := by
        have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := p4) (x := "_sv_fr") rfl)) (EvalTo.lit env p4 (.str "v"))
        rw [hnePV] at h; exact h
      have hpop : EvalTo env p0 stepBody (.pair (.bool true) (.pair wr (.pair (.pair (Val.stripVouchersSpec a) (Val.stripVouchersSpec b)) r))) :=
        EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := p0) (x := "_sv_st") rfl))
        (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := p1) (x := "_sv_st") rfl))
          (EvalTo.ifE_false hcWP
            (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := p2) (x := "_sv_w") rfl))
              (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := p3) (x := "_sv_w") rfl))
                (EvalTo.ifE_false hcPV
                  (EvalTo.pair (EvalTo.lit env p4 (.bool true))
                    (EvalTo.pair (EvalTo.var (env := env) (loc := p4) (x := "_sv_wr") rfl)
                      (EvalTo.pair (EvalTo.pair (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := p4) (x := "_sv_r") rfl)))
                                                (EvalTo.fst (EvalTo.var (env := env) (loc := p4) (x := "_sv_r") rfl)))
                                   (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := p4) (x := "_sv_r") rfl)))))))))))
      exact LoopTo.cont hpush (iha _ _ _ (ihb _ _ _ (LoopTo.cont hpop hcont)))
  let d0 := ("_sv_st", Val.pair .nil (.pair (Val.stripVouchersSpec v) .nil)) :: loc
  let d1 := ("_sv_w", Val.nil) :: d0
  let d2 := ("_sv_r", Val.pair (Val.stripVouchersSpec v) .nil) :: d1
  have hdone : EvalTo env d0 stepBody (.pair (.bool false) (Val.stripVouchersSpec v)) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := d0) (x := "_sv_st") rfl))
    (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := d1) (x := "_sv_st") rfl))
      (EvalTo.ifE_true (EvalTo.eq (EvalTo.var (env := env) (loc := d2) (x := "_sv_w") rfl) (EvalTo.lit env d2 .nil))
        (EvalTo.pair (EvalTo.lit env d2 (.bool false)) (EvalTo.fst (EvalTo.var (env := env) (loc := d2) (x := "_sv_r") rfl)))))
  have hinit := EvalTo.pair (EvalTo.pair (EvalTo.pair (EvalTo.lit env loc (.str "v")) hv) (EvalTo.lit env loc .nil)) (EvalTo.lit env loc .nil)
  exact EvalTo.loop hinit (hsingle v .nil .nil (Val.stripVouchersSpec v) (LoopTo.done hdone))

/-- Universal W2.3(b): executing `w2_3_strip_vouchers` via `eval` ALWAYS outputs
    a value with ZERO embedded `Val.voucher`s anywhere (`containsVoucher out = false`)! -/
theorem w2_3_strip_vouchers_zero_vouchers (env : EvalEnv) (v : Val) (fuel bytes : Nat)
    (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input", v)] w2_3_strip_vouchers = .ok out fl bl) :
    out = Val.stripVouchersSpec v ∧ Val.containsVoucher out = false := by
  have hev := w2_3_strip_vouchers_expr_eval (EvalTo.var (env := env) (loc := [("input", v)]) (x := "input") rfl)
  have heq := hev.unique_ok hOk
  exact ⟨heq, by rw [heq]; exact Val.containsVoucher_stripVouchersSpec v⟩

/-- Universal W2.3(b): clean values are preserved identically by `w2_3_strip_vouchers`. -/
theorem w2_3_strip_vouchers_preserves_clean (env : EvalEnv) (v : Val)
    (hClean : Val.containsVoucher v = false) (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input", v)] w2_3_strip_vouchers = .ok out fl bl) :
    out = v := by
  have ⟨heq, _⟩ := w2_3_strip_vouchers_zero_vouchers env v fuel bytes out fl bl hOk
  rw [heq, Val.stripVouchersSpec_id_of_no_voucher v hClean]

/-- Universal W2.3(a) Compiler Safety (`W2-11` fix!):
    - Compiling `("sym", v)` with any non-string `v` ALWAYS returns
      `("compile-err", "sym-expected-str")` (never emits undecodable `("var", 42)`!),
    - Compiling `("quote", .voucher vd)` ALWAYS returns
      `("compile-err", "voucher-literal-forbidden")`,
    - Compiling `("sym", .str s)` ALWAYS produces `("var", .str s)` which decodes
      cleanly via `decodeExpr` to `some (.var s)`! -/
theorem w2_3_compile_validates_sym_and_voucher (env : EvalEnv) (fuel bytes : Nat) :
    (∀ (v out : Val) (fl bl : Nat), v.tagName ≠ "str" →
      eval fuel bytes env [("input", Val.tagged "sym" v)] w2_3_compile = .ok out fl bl →
      out = Val.tagged "compile-err" (.str "sym-expected-str")) ∧
    (∀ (vd : VoucherData) (out : Val) (fl bl : Nat),
      eval fuel bytes env [("input", Val.tagged "quote" (.voucher vd))] w2_3_compile = .ok out fl bl →
      out = Val.tagged "compile-err" (.str "voucher-literal-forbidden")) ∧
    (∀ (s : String) (out : Val) (fl bl : Nat),
      eval fuel bytes env [("input", Val.tagged "sym" (.str s))] w2_3_compile = .ok out fl bl →
      out = Val.tagged "var" (.str s) ∧ decodeExpr out = some (.var s)) := by
  refine ⟨?_, ?_, ?_⟩
  · intro v out fl bl hneStr hOk
    let inp := Val.tagged "sym" v
    let l0 : Locals := [("input", inp)]
    let s0 := ("st", Val.pair (.pair (Val.tagged "c" inp) .nil) .nil) :: l0
    let s1 := ("work", Val.pair (Val.tagged "c" inp) .nil) :: s0
    let s2 := ("out", Val.nil) :: s1
    have hneW : (Val.pair (Val.tagged "c" inp) .nil == .nil) = false := rfl
    have hcW : EvalTo env s2 (.eq (.var "work") eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.var (env := env) (loc := s2) (x := "work") rfl) (EvalTo.lit env s2 .nil)
      rw [hneW] at h; exact h
    let s3 := ("fr", Val.tagged "c" inp) :: s2
    let s4 := ("wRest", Val.nil) :: s3
    let s5 := ("fk", .str "c") :: s4
    let s6 := ("fp", inp) :: s5
    let s7 := ("op", .str "sym") :: s6
    let s8 := ("args", v) :: s7
    have hneQ : (Val.str "sym" == Val.str "quote") = false := rfl
    have hcQ : EvalTo env s8 (.eq (.var "op") (eStr "quote")) (.bool false) := by
      have h := EvalTo.eq (EvalTo.var (env := env) (loc := s8) (x := "op") rfl) (EvalTo.lit env s8 (.str "quote"))
      rw [hneQ] at h; exact h
    have hneTag : (Val.str v.tagName == Val.str "str") = false := beq_false_of_ne (fun h => hneStr (Val.str.inj h))
    have hcTag : EvalTo env s8 (.eq (.tagOf (.var "args")) (eStr "str")) (.bool false) := by
      have h := EvalTo.eq (EvalTo.tagOf (EvalTo.var (env := env) (loc := s8) (x := "args") rfl)) (EvalTo.lit env s8 (.str "str"))
      rw [hneTag] at h; exact h
    have hinit := EvalTo.pair (EvalTo.pair (EvalTo.pair (EvalTo.lit env l0 (.str "c")) (EvalTo.var (env := env) (loc := l0) (x := "input") rfl)) (EvalTo.lit env l0 .nil)) (EvalTo.lit env l0 .nil)
    have hfull : EvalTo env l0 w2_3_compile (Val.tagged "compile-err" (.str "sym-expected-str")) :=
      EvalTo.loop hinit (LoopTo.done
        (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl))
          (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s1) (x := "st") rfl))
            (EvalTo.ifE_false hcW
              (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s2) (x := "work") rfl))
                (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s3) (x := "work") rfl))
                  (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s4) (x := "fr") rfl))
                    (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s5) (x := "fr") rfl))
                      (EvalTo.ifE_true (EvalTo.eq (EvalTo.var (env := env) (loc := s6) (x := "fk") rfl) (EvalTo.lit env s6 (.str "c")))
                        (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s6) (x := "fp") rfl))
                          (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s7) (x := "fp") rfl))
                            (EvalTo.ifE_false hcQ
                              (EvalTo.ifE_true (EvalTo.eq (EvalTo.var (env := env) (loc := s8) (x := "op") rfl) (EvalTo.lit env s8 (.str "sym")))
                                (EvalTo.ifE_false hcTag
                                  (EvalTo.pair (EvalTo.lit env s8 (.bool false))
                                    (EvalTo.pair (EvalTo.lit env s8 (.str "compile-err")) (EvalTo.lit env s8 (.str "sym-expected-str"))))))))))))))))))
    exact hfull.unique_ok hOk
  · intro vd out fl bl hOk
    let inp := Val.tagged "quote" (.voucher vd)
    let l0 : Locals := [("input", inp)]
    let s0 := ("st", Val.pair (.pair (Val.tagged "c" inp) .nil) .nil) :: l0
    let s1 := ("work", Val.pair (Val.tagged "c" inp) .nil) :: s0
    let s2 := ("out", Val.nil) :: s1
    have hneW : (Val.pair (Val.tagged "c" inp) .nil == .nil) = false := rfl
    have hcW : EvalTo env s2 (.eq (.var "work") eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.var (env := env) (loc := s2) (x := "work") rfl) (EvalTo.lit env s2 .nil)
      rw [hneW] at h; exact h
    let s3 := ("fr", Val.tagged "c" inp) :: s2
    let s4 := ("wRest", Val.nil) :: s3
    let s5 := ("fk", .str "c") :: s4
    let s6 := ("fp", inp) :: s5
    let s7 := ("op", .str "quote") :: s6
    let s8 := ("args", Val.voucher vd) :: s7
    have hinit := EvalTo.pair (EvalTo.pair (EvalTo.pair (EvalTo.lit env l0 (.str "c")) (EvalTo.var (env := env) (loc := l0) (x := "input") rfl)) (EvalTo.lit env l0 .nil)) (EvalTo.lit env l0 .nil)
    have hfull : EvalTo env l0 w2_3_compile (Val.tagged "compile-err" (.str "voucher-literal-forbidden")) :=
      EvalTo.loop hinit (LoopTo.done
        (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl))
          (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s1) (x := "st") rfl))
            (EvalTo.ifE_false hcW
              (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s2) (x := "work") rfl))
                (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s3) (x := "work") rfl))
                  (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s4) (x := "fr") rfl))
                    (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s5) (x := "fr") rfl))
                      (EvalTo.ifE_true (EvalTo.eq (EvalTo.var (env := env) (loc := s6) (x := "fk") rfl) (EvalTo.lit env s6 (.str "c")))
                        (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s6) (x := "fp") rfl))
                          (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s7) (x := "fp") rfl))
                            (EvalTo.ifE_true (EvalTo.eq (EvalTo.var (env := env) (loc := s8) (x := "op") rfl) (EvalTo.lit env s8 (.str "quote")))
                              (EvalTo.ifE_true (EvalTo.eq (EvalTo.tagOf (EvalTo.var (env := env) (loc := s8) (x := "args") rfl)) (EvalTo.lit env s8 (.str "voucher")))
                                (EvalTo.pair (EvalTo.lit env s8 (.bool false))
                                  (EvalTo.pair (EvalTo.lit env s8 (.str "compile-err")) (EvalTo.lit env s8 (.str "voucher-literal-forbidden")))))))))))))))))
    exact hfull.unique_ok hOk
  · intro s out fl bl hOk
    let inp := Val.tagged "sym" (.str s)
    let l0 : Locals := [("input", inp)]
    let s0 := ("st", Val.pair (.pair (Val.tagged "c" inp) .nil) .nil) :: l0
    let s1 := ("work", Val.pair (Val.tagged "c" inp) .nil) :: s0
    let s2 := ("out", Val.nil) :: s1
    have hneW : (Val.pair (Val.tagged "c" inp) .nil == .nil) = false := rfl
    have hcW : EvalTo env s2 (.eq (.var "work") eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.var (env := env) (loc := s2) (x := "work") rfl) (EvalTo.lit env s2 .nil)
      rw [hneW] at h; exact h
    let s3 := ("fr", Val.tagged "c" inp) :: s2
    let s4 := ("wRest", Val.nil) :: s3
    let s5 := ("fk", .str "c") :: s4
    let s6 := ("fp", inp) :: s5
    let s7 := ("op", .str "sym") :: s6
    let s8 := ("args", .str s) :: s7
    have hneQ : (Val.str "sym" == Val.str "quote") = false := rfl
    have hcQ : EvalTo env s8 (.eq (.var "op") (eStr "quote")) (.bool false) := by
      have h := EvalTo.eq (EvalTo.var (env := env) (loc := s8) (x := "op") rfl) (EvalTo.lit env s8 (.str "quote"))
      rw [hneQ] at h; exact h
    let d0 := ("st", Val.pair .nil (.pair (Val.tagged "var" (.str s)) .nil)) :: l0
    let d1 := ("work", Val.nil) :: d0
    let d2 := ("out", Val.pair (Val.tagged "var" (.str s)) .nil) :: d1
    have hinit := EvalTo.pair (EvalTo.pair (EvalTo.pair (EvalTo.lit env l0 (.str "c")) (EvalTo.var (env := env) (loc := l0) (x := "input") rfl)) (EvalTo.lit env l0 .nil)) (EvalTo.lit env l0 .nil)
    have hfull : EvalTo env l0 w2_3_compile (Val.tagged "var" (.str s)) :=
      EvalTo.loop hinit (LoopTo.cont
        (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl))
          (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s1) (x := "st") rfl))
            (EvalTo.ifE_false hcW
              (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s2) (x := "work") rfl))
                (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s3) (x := "work") rfl))
                  (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s4) (x := "fr") rfl))
                    (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s5) (x := "fr") rfl))
                      (EvalTo.ifE_true (EvalTo.eq (EvalTo.var (env := env) (loc := s6) (x := "fk") rfl) (EvalTo.lit env s6 (.str "c")))
                        (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s6) (x := "fp") rfl))
                          (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s7) (x := "fp") rfl))
                            (EvalTo.ifE_false hcQ
                              (EvalTo.ifE_true (EvalTo.eq (EvalTo.var (env := env) (loc := s8) (x := "op") rfl) (EvalTo.lit env s8 (.str "sym")))
                                (EvalTo.ifE_true (EvalTo.eq (EvalTo.tagOf (EvalTo.var (env := env) (loc := s8) (x := "args") rfl)) (EvalTo.lit env s8 (.str "str")))
                                  (EvalTo.pair (EvalTo.lit env s8 (.bool true))
                                    (EvalTo.pair (EvalTo.var (env := env) (loc := s8) (x := "wRest") rfl)
                                      (EvalTo.pair (EvalTo.pair (EvalTo.lit env s8 (.str "var")) (EvalTo.var (env := env) (loc := s8) (x := "args") rfl))
                                                   (EvalTo.var (env := env) (loc := s8) (x := "out") rfl)))))))))))))))))
        (LoopTo.done
          (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := d0) (x := "st") rfl))
            (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := d1) (x := "st") rfl))
              (EvalTo.ifE_true (EvalTo.eq (EvalTo.var (env := env) (loc := d2) (x := "work") rfl) (EvalTo.lit env d2 .nil))
                (EvalTo.pair (EvalTo.lit env d2 (.bool false)) (EvalTo.fst (EvalTo.var (env := env) (loc := d2) (x := "out") rfl))))))))
    have heq := hfull.unique_ok hOk
    exact ⟨heq, by rw [heq]; rfl⟩

set_option maxRecDepth 65536 in
/-- Single-witness kernel-checked end-to-end compilation & execution of `(gt (+ 3 4) 5)`. -/
theorem w2_3_compile_and_run_sugar_gt :
    let src := Val.tagged "gt" (.pair (Val.tagged "+" (.pair (Val.tagged "quote" (.nat 3)) (Val.tagged "quote" (.nat 4))))
                                      (Val.tagged "quote" (.nat 5)))
    let expectedAst := Expr.ifE (.le (.add (.lit (.nat 3)) (.lit (.nat 4))) (.lit (.nat 5))) (.lit (.bool false)) (.lit (.bool true))
    (∃ fl bl, eval 10000 10000 (EvalEnv.fromAssoc []) [("input", src)] w2_3_compile = .ok (encodeExpr expectedAst) fl bl) ∧
    decodeExpr (encodeExpr expectedAst) = some expectedAst ∧
    (∃ fl bl, eval 200 200 (EvalEnv.fromAssoc []) [] expectedAst = .ok (.bool true) fl bl) :=
  ⟨⟨_, _, rfl⟩, rfl, ⟨_, _, rfl⟩⟩

/-- Universal W2.3(c)/(d): knowing a digest NEVER allows promoting a bundle
    outside the caller's Line-4 read-view! -/
theorem w2_3_promote_blocks_hidden_bundle (env : EvalEnv)
    (draftLane bundleId expPubDig : String) (privOpt : Val) (stripMode : Bool)
    (hHidden : env.readView (Val.scopedKey draftLane "draft" (Val.tagged "bundle" (.str bundleId))) = none)
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input", .pair (.str draftLane) (.pair (.str bundleId) (.pair (.str expPubDig) (.pair privOpt (.bool stripMode)))))]
      w2_3_promote_check_mended = .ok out fl bl) :
    out = Val.tagged "refused" (.str "bundle-not-visible") := by
  let inp := Val.pair (.str draftLane) (.pair (.str bundleId) (.pair (.str expPubDig) (.pair privOpt (.bool stripMode))))
  let l0 : Locals := [("input", inp)]
  let l1 := ("draftLane", .str draftLane) :: l0
  let l2 := ("bundleId", .str bundleId) :: l1
  let l3 := ("expPubDig", .str expPubDig) :: l2
  let l4 := ("privOpt", privOpt) :: l3
  let l5 := ("stripMode", .bool stripMode) :: l4
  have hread := EvalTo.readScoped_none
    (EvalTo.var (env := env) (loc := l5) (x := "draftLane") rfl)
    (EvalTo.lit env l5 (.str "draft"))
    (EvalTo.pair (EvalTo.lit env l5 (.str "bundle")) (EvalTo.var (env := env) (loc := l5) (x := "bundleId") rfl)) hHidden
  let l6 := ("bRes", .pair (.bool false) .nil) :: l5
  have hfull : EvalTo env l0 w2_3_promote_check_mended (Val.tagged "refused" (.str "bundle-not-visible")) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl)))))
            (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl)))))
              (EvalTo.letE hread
                (EvalTo.ifE_true (EvalTo.eNot (EvalTo.fst (EvalTo.var (env := env) (loc := l6) (x := "bRes") rfl)))
                  (EvalTo.pair (EvalTo.lit env l6 (.str "refused")) (EvalTo.lit env l6 (.str "bundle-not-visible")))))))))
  exact hfull.unique_ok hOk

set_option maxRecDepth 8192 in
/-- Single-witness `F-W2.3b` counterexample: legacy `w2_3_promote_check` in
    `stripMode = true` suffers digest-to-content drift (`outDig ≠ defaultDigest outBundle`). -/
theorem w2_3_orig_strip_mode_digest_drift :
    let vch : Val := .voucher ⟨"v-smug", "draft", "draft", ["write"], 50, true⟩
    let bundle : Val := .pair (encodeExpr (eNat 42)) (.pair .nil (.pair (.str "") (.pair (.str "safe") vch)))
    let draftDig : String := Val.defaultDigest bundle
    let env := EvalEnv.fromAssoc [(Val.scopedKey "draft" "draft" (Val.tagged "bundle" (.str "b1")), bundle)]
    ∃ outDig outBundle fl bl,
      eval 10000 10000 env [("input", .pair (.str "draft") (.pair (.str "b1") (.pair (.str draftDig) (.pair (.bool true) (.bool true)))))]
        w2_3_promote_check = .ok (Val.tagged "ok" (.pair outDig outBundle)) fl bl ∧
      outDig ≠ Val.str (Val.defaultDigest outBundle) :=
  ⟨_, _, _, _, rfl, by decide⟩

def encodePrivOpt : Option String → Val
  | none => Val.tagged "none" .nil
  | some s => Val.tagged "some" (.str s)

/-- Universal W2.3(d) HARDENED Integrity & Whole-Bundle Voucher-Freeness Theorem
    (closes `F-W2.3b` AND red-team `W2-3`!):
    For EVERY `env`, `draftLane`, `bundleId`, `expPubDig`, `salt`, `privOpt`,
    `codeTree`, `deps`, `payload`, `stripMode`, and ALL `(fuel, bytes)`:
    whenever `eval` on `w2_3_promote_check_mended` returns `("ok", (outDig, outBundle))`:
      1. `outBundle = Val.stripVouchersSpec (.pair codeTree (.pair (Val.ofList deps) payload))`,
      2. **`Val.containsVoucher outBundle = false`** (ENTIRE bundle — `codeTree`,
         `deps`, AND `payload` — is GUARANTEED voucher-free!),
      3. `stripMode = false → Val.containsVoucher (.pair codeTree (.pair (Val.ofList deps) payload)) = false`
         (strict reject mode blocks vouchers smuggled inside `codeTree`, `deps`, OR `payload`!),
      4. `outDig = .str (env.hashFn outBundle) ∧ outDig = .str expPubDig` (ZERO digest drift!),
      5. `∀ expPriv, privOpt = some expPriv → env.hashFn (.pair (.str salt) (.str expPubDig)) = expPriv`! -/
theorem w2_3_promote_mended_integrity (env : EvalEnv)
    (draftLane bundleId expPubDig salt : String) (privOpt : Option String)
    (codeTree payload : Val) (deps : List Val) (stripMode : Bool)
    (hVis : env.readView (Val.scopedKey draftLane "draft" (Val.tagged "bundle" (.str bundleId))) =
      some (.pair codeTree (.pair (Val.ofList deps) (.pair (.str salt) payload))))
    (fuel bytes : Nat) (outDig outBundle : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input",
      .pair (.str draftLane) (.pair (.str bundleId)
        (.pair (.str expPubDig) (.pair (encodePrivOpt privOpt) (.bool stripMode)))))]
      w2_3_promote_check_mended = .ok (Val.tagged "ok" (.pair outDig outBundle)) fl bl) :
    let rawPub := Val.pair codeTree (.pair (Val.ofList deps) payload)
    let pubBundle := Val.stripVouchersSpec rawPub
    outBundle = pubBundle ∧
    Val.containsVoucher outBundle = false ∧
    (stripMode = false → Val.containsVoucher rawPub = false) ∧
    outDig = .str (env.hashFn pubBundle) ∧
    outDig = .str expPubDig ∧
    (∀ expPriv : String, privOpt = some expPriv →
      env.hashFn (.pair (.str salt) (.str expPubDig)) = expPriv) := by
  let privVal : Val := encodePrivOpt privOpt
  let bundle := Val.pair codeTree (.pair (Val.ofList deps) (.pair (.str salt) payload))
  let rawPub := Val.pair codeTree (.pair (Val.ofList deps) payload)
  let pubBundle := Val.stripVouchersSpec rawPub
  let pubDig := env.hashFn pubBundle
  let inp := Val.pair (.str draftLane) (.pair (.str bundleId) (.pair (.str expPubDig) (.pair privVal (.bool stripMode))))
  let l0 : Locals := [("input", inp)]
  let l1 := ("draftLane", .str draftLane) :: l0
  let l2 := ("bundleId", .str bundleId) :: l1
  let l3 := ("expPubDig", .str expPubDig) :: l2
  let l4 := ("privOpt", privVal) :: l3
  let l5 := ("stripMode", .bool stripMode) :: l4
  have hread := EvalTo.readScoped_some
    (EvalTo.var (env := env) (loc := l5) (x := "draftLane") rfl)
    (EvalTo.lit env l5 (.str "draft"))
    (EvalTo.pair (EvalTo.lit env l5 (.str "bundle")) (EvalTo.var (env := env) (loc := l5) (x := "bundleId") rfl)) hVis
  let l6 := ("bRes", .pair (.bool true) bundle) :: l5
  let l7 := ("bundle", bundle) :: l6
  let l8 := ("codeTree", codeTree) :: l7
  let l9 := ("deps", Val.ofList deps) :: l8
  let l10 := ("salt", .str salt) :: l9
  let l11 := ("payload", payload) :: l10
  let l12 := ("rawPub", rawPub) :: l11
  have hksv := w2_3_strip_vouchers_expr_eval (EvalTo.var (env := env) (loc := l12) (x := "rawPub") rfl)
  let l13 := ("pubBundle", pubBundle) :: l12
  have hOkNeRef : ∀ {r : Val}, Val.tagged "ok" (.pair outDig outBundle) ≠ Val.tagged "refused" r := by
    intro r heq; exact absurd (Val.pair.inj heq).1 (by decide)
  have wrap13 : ∀ {body : Expr} {v : Val},
      EvalTo env l13 body v →
      body = (.ifE (eAnd (eNot (.var "stripMode")) (eNot (.eq (.var "pubBundle") (.var "rawPub"))))
                (eTag "refused" (eStr "voucher-smuggled"))
                (.letE "pubDig" (eDigest (.var "pubBundle"))
                  (.ifE (eNot (.eq (.var "pubDig") (.var "expPubDig")))
                    (eTag "refused" (eStr "pub-digest-mismatch"))
                    (.letE "pTag" (.fst (.var "privOpt"))
                      (.ifE (eNot (eOr (.eq (.var "pTag") (eStr "none")) (.eq (.var "pTag") (eStr "some"))))
                        (eTag "refused" (eStr "invalid-priv-opt"))
                        (.ifE (eAnd (.eq (.var "pTag") (eStr "some"))
                                    (eNot (.eq (eDigest (.pair (.var "salt") (.var "pubDig"))) (.snd (.var "privOpt")))))
                          (eTag "refused" (eStr "priv-commit-mismatch"))
                          (.letE "depCheck"
                            (.loop (.var "deps") "ds"
                              (.ifE (.eq (.var "ds") eNil) (eDone (eTag "ok" eNil))
                                (.letE "d" (.fst (.var "ds"))
                                  (.letE "dRes" (eReadScoped (eStr "base") (eStr "export") (eTag "base-dep" (.var "d")))
                                    (.ifE (.fst (.var "dRes")) (eCont (.snd (.var "ds"))) (eDone (eTag "missing" (.var "d"))))))))
                            (.ifE (eNot (.eq (.fst (.var "depCheck")) (eStr "ok")))
                              (eTag "refused" (eTag "missing-dep" (.snd (.var "depCheck"))))
                              (eTag "ok" (.pair (.var "pubDig") (.var "pubBundle"))))))))))) →
      Val.tagged "ok" (.pair outDig outBundle) = v := by
    intro body v hbody hbe; subst hbe
    have hifVis := EvalTo.ifE_false (EvalTo.eNot (EvalTo.fst (EvalTo.var (env := env) (loc := l6) (x := "bRes") rfl)))
      (t := eTag "refused" (eStr "bundle-not-visible"))
      (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l6) (x := "bRes") rfl))
        (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l7) (x := "bundle") (v := bundle) rfl))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l8) (x := "bundle") (v := bundle) rfl)))
            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l9) (x := "bundle") (v := bundle) rfl))))
              (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l10) (x := "bundle") (v := bundle) rfl))))
                (EvalTo.letE (EvalTo.pair (EvalTo.var (env := env) (loc := l11) (x := "codeTree") rfl)
                                          (EvalTo.pair (EvalTo.var (env := env) (loc := l11) (x := "deps") rfl)
                                                       (EvalTo.var (env := env) (loc := l11) (x := "payload") rfl)))
                  (EvalTo.letE hksv hbody)))))))
    have hfull : EvalTo env l0 w2_3_promote_check_mended v :=
      EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl)))))
              (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl)))))
                (EvalTo.letE hread hifVis)))))
    exact hfull.unique_ok hOk
  have hksmg := EvalTo.eAnd
    (EvalTo.eNot (EvalTo.var (env := env) (loc := l13) (x := "stripMode") (v := .bool stripMode) rfl))
    (EvalTo.eNot (EvalTo.eq (EvalTo.var (env := env) (loc := l13) (x := "pubBundle") (v := pubBundle) rfl)
                            (EvalTo.var (env := env) (loc := l13) (x := "rawPub") (v := rawPub) rfl)))
  cases hsmg : ((!stripMode) && !(pubBundle == rawPub)) with
  | true =>
    rw [hsmg] at hksmg
    exact absurd (wrap13 (EvalTo.ifE_true hksmg (EvalTo.pair (EvalTo.lit env l13 (.str "refused")) (EvalTo.lit env l13 (.str "voucher-smuggled")))) rfl) hOkNeRef
  | false =>
    rw [hsmg] at hksmg
    have hStrictClean : stripMode = false → Val.containsVoucher rawPub = false := by
      intro hs
      simp [hs] at hsmg
      rw [← hsmg]
      exact Val.containsVoucher_stripVouchersSpec rawPub
    have hpd := EvalTo.digestE (EvalTo.var (env := env) (loc := l13) (x := "pubBundle") (v := pubBundle) rfl)
    let l14 := ("pubDig", .str pubDig) :: l13
    by_cases hdeq : pubDig = expPubDig
    · have hpdeq : EvalTo env l14 (.eq (.var "pubDig") (.var "expPubDig")) (.bool true) := by
        have h := EvalTo.eq (EvalTo.var (env := env) (loc := l14) (x := "pubDig") (v := .str pubDig) rfl)
                            (EvalTo.var (env := env) (loc := l14) (x := "expPubDig") (v := .str expPubDig) rfl)
        simpa [hdeq] using h
      have hknpd := EvalTo.eNot hpdeq
      -- Dep check loop
      have hdepLoop : ∀ (loc : Locals) (ds : List Val),
          ∃ resD, (resD = Val.tagged "ok" .nil ∨ ∃ d, resD = Val.tagged "missing" d) ∧
            LoopTo env loc "ds"
              (.ifE (.eq (.var "ds") eNil) (eDone (eTag "ok" eNil))
                (.letE "d" (.fst (.var "ds"))
                  (.letE "dRes" (eReadScoped (eStr "base") (eStr "export") (eTag "base-dep" (.var "d")))
                    (.ifE (.fst (.var "dRes")) (eCont (.snd (.var "ds"))) (eDone (eTag "missing" (.var "d")))))))
              (Val.ofList ds) resD := by
        intro loc ds
        induction ds with
        | nil =>
          let d0 := ("ds", Val.nil) :: loc
          exact ⟨Val.tagged "ok" .nil, Or.inl rfl, LoopTo.done (EvalTo.ifE_true
            (EvalTo.eq (EvalTo.var (env := env) (loc := d0) (x := "ds") (v := .nil) rfl) (EvalTo.lit env d0 .nil))
            (EvalTo.pair (EvalTo.lit env d0 (.bool false)) (EvalTo.pair (EvalTo.lit env d0 (.str "ok")) (EvalTo.lit env d0 .nil))))⟩
        | cons d rest ih =>
          let d0 := ("ds", Val.pair d (Val.ofList rest)) :: loc
          have hne : (Val.pair d (Val.ofList rest) == .nil) = false := rfl
          have hc : EvalTo env d0 (.eq (.var "ds") eNil) (.bool false) := by
            have h := EvalTo.eq (EvalTo.var (env := env) (loc := d0) (x := "ds") rfl) (EvalTo.lit env d0 .nil)
            rw [hne] at h; exact h
          let d1 := ("d", d) :: d0
          cases hdr : env.readView (Val.scopedKey "base" "export" (Val.tagged "base-dep" d)) with
          | some dv =>
            have hrr := EvalTo.readScoped_some (EvalTo.lit env d1 (.str "base")) (EvalTo.lit env d1 (.str "export"))
              (EvalTo.pair (EvalTo.lit env d1 (.str "base-dep")) (EvalTo.var (env := env) (loc := d1) (x := "d") rfl)) hdr
            let d2 := ("dRes", .pair (.bool true) dv) :: d1
            rcases ih with ⟨resD, hresD, hkr⟩
            exact ⟨resD, hresD, LoopTo.cont
              (EvalTo.ifE_false hc (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := d0) (x := "ds") rfl))
                (EvalTo.letE hrr (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := d2) (x := "dRes") rfl))
                  (EvalTo.pair (EvalTo.lit env d2 (.bool true)) (EvalTo.snd (EvalTo.var (env := env) (loc := d2) (x := "ds") rfl))))))) hkr⟩
          | none =>
            have hrr := EvalTo.readScoped_none (EvalTo.lit env d1 (.str "base")) (EvalTo.lit env d1 (.str "export"))
              (EvalTo.pair (EvalTo.lit env d1 (.str "base-dep")) (EvalTo.var (env := env) (loc := d1) (x := "d") rfl)) hdr
            let d2 := ("dRes", .pair (.bool false) .nil) :: d1
            exact ⟨Val.tagged "missing" d, Or.inr ⟨d, rfl⟩, LoopTo.done
              (EvalTo.ifE_false hc (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := d0) (x := "ds") rfl))
                (EvalTo.letE hrr (EvalTo.ifE_false (EvalTo.fst (EvalTo.var (env := env) (loc := d2) (x := "dRes") rfl))
                  (EvalTo.pair (EvalTo.lit env d2 (.bool false)) (EvalTo.pair (EvalTo.lit env d2 (.str "missing")) (EvalTo.var (env := env) (loc := d2) (x := "d") rfl)))))))⟩
      cases privOpt with
      | some expPriv =>
        let l15 := ("pTag", .str "some") :: l14
        have hneNone : (Val.str "some" == Val.str "none") = false := rfl
        have htagValid : EvalTo env l15 (eNot (eOr (.eq (.var "pTag") (eStr "none")) (.eq (.var "pTag") (eStr "some")))) (.bool false) := by
          have h1 : EvalTo env l15 (.eq (.var "pTag") (eStr "none")) (.bool false) := by
            have h := EvalTo.eq (EvalTo.var (env := env) (loc := l15) (x := "pTag") rfl) (EvalTo.lit env l15 (.str "none"))
            rw [hneNone] at h; exact h
          exact EvalTo.eNot (EvalTo.eOr h1 (EvalTo.eq (EvalTo.var (env := env) (loc := l15) (x := "pTag") rfl) (EvalTo.lit env l15 (.str "some"))))
        have hpcDig := EvalTo.digestE (EvalTo.pair (EvalTo.var (env := env) (loc := l15) (x := "salt") rfl) (EvalTo.var (env := env) (loc := l15) (x := "pubDig") rfl))
        have hkpv := EvalTo.eAnd
          (EvalTo.eq (EvalTo.var (env := env) (loc := l15) (x := "pTag") rfl) (EvalTo.lit env l15 (.str "some")))
          (EvalTo.eNot (EvalTo.eq hpcDig (EvalTo.snd (EvalTo.var (env := env) (loc := l15) (x := "privOpt") (v := Val.tagged "some" (.str expPriv)) rfl))))
        cases hpm : (Val.str (env.hashFn (.pair (.str salt) (.str pubDig))) == Val.str expPriv) with
        | false =>
          simp only [hpm, Bool.not_false] at hkpv
          exact absurd (wrap13 (EvalTo.ifE_false hksmg (EvalTo.letE hpd
            (EvalTo.ifE_false (by simpa using hknpd)
              (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l14) (x := "privOpt") (v := Val.tagged "some" (.str expPriv)) rfl))
                (EvalTo.ifE_false htagValid (EvalTo.ifE_true hkpv
                  (EvalTo.pair (EvalTo.lit env l15 (.str "refused")) (EvalTo.lit env l15 (.str "priv-commit-mismatch"))))))))) rfl) hOkNeRef
        | true =>
          simp only [hpm, Bool.not_true] at hkpv
          rcases hdepLoop l15 deps with ⟨resD, hresD, hkdl⟩
          have hloopE := EvalTo.loop (EvalTo.var (env := env) (loc := l15) (x := "deps") rfl) hkdl
          let l16 := ("depCheck", resD) :: l15
          rcases hresD with rfl | ⟨dm, rfl⟩
          · have hknd := EvalTo.eNot (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l16) (x := "depCheck") (v := Val.tagged "ok" .nil) rfl)) (EvalTo.lit env l16 (.str "ok")))
            have heq := wrap13 (EvalTo.ifE_false hksmg (EvalTo.letE hpd
              (EvalTo.ifE_false (by simpa using hknpd)
                (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l14) (x := "privOpt") (v := Val.tagged "some" (.str expPriv)) rfl))
                  (EvalTo.ifE_false htagValid (EvalTo.ifE_false hkpv (EvalTo.letE hloopE
                    (EvalTo.ifE_false hknd
                      (EvalTo.pair (EvalTo.lit env l16 (.str "ok"))
                        (EvalTo.pair (EvalTo.var (env := env) (loc := l16) (x := "pubDig") rfl)
                                     (EvalTo.var (env := env) (loc := l16) (x := "pubBundle") rfl))))))))))) rfl
            have hp := Val.pair.inj (Val.pair.inj heq).2
            refine ⟨hp.2, by rw [hp.2]; exact Val.containsVoucher_stripVouchersSpec rawPub,
                    hStrictClean, hp.1, by rw [hp.1, hdeq], ?_⟩
            intro ep hEqP; cases hEqP
            have heqS : Val.str (env.hashFn (.pair (.str salt) (.str pubDig))) = Val.str expPriv := beq_iff_eq.mp hpm
            rw [← hdeq]; exact Val.str.inj heqS
          · have hneD : (Val.str "missing" == Val.str "ok") = false := rfl
            have hokD : EvalTo env l16 (.eq (.fst (.var "depCheck")) (eStr "ok")) (.bool false) := by
              have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l16) (x := "depCheck") (v := Val.tagged "missing" dm) rfl)) (EvalTo.lit env l16 (.str "ok"))
              rw [hneD] at h; exact h
            exact absurd (wrap13 (EvalTo.ifE_false hksmg (EvalTo.letE hpd
              (EvalTo.ifE_false (by simpa using hknpd)
                (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l14) (x := "privOpt") (v := Val.tagged "some" (.str expPriv)) rfl))
                  (EvalTo.ifE_false htagValid (EvalTo.ifE_false hkpv (EvalTo.letE hloopE
                    (EvalTo.ifE_true (EvalTo.eNot hokD)
                      (EvalTo.pair (EvalTo.lit env l16 (.str "refused"))
                        (EvalTo.pair (EvalTo.lit env l16 (.str "missing-dep")) (EvalTo.snd (EvalTo.var (env := env) (loc := l16) (x := "depCheck") rfl)))))))))))) rfl) hOkNeRef
      | none =>
        let l15 := ("pTag", .str "none") :: l14
        have htagValid : EvalTo env l15 (eNot (eOr (.eq (.var "pTag") (eStr "none")) (.eq (.var "pTag") (eStr "some")))) (.bool false) :=
          EvalTo.eNot (EvalTo.eOr_true (EvalTo.eq (EvalTo.var (env := env) (loc := l15) (x := "pTag") rfl) (EvalTo.lit env l15 (.str "none"))))
        have hneSome : (Val.str "none" == Val.str "some") = false := rfl
        have hsomeF : EvalTo env l15 (.eq (.var "pTag") (eStr "some")) (.bool false) := by
          have h := EvalTo.eq (EvalTo.var (env := env) (loc := l15) (x := "pTag") rfl) (EvalTo.lit env l15 (.str "some"))
          rw [hneSome] at h; exact h
        have hkpv := EvalTo.eAnd_false (b := eNot (.eq (eDigest (.pair (.var "salt") (.var "pubDig"))) (.snd (.var "privOpt")))) hsomeF
        rcases hdepLoop l15 deps with ⟨resD, hresD, hkdl⟩
        have hloopE := EvalTo.loop (EvalTo.var (env := env) (loc := l15) (x := "deps") rfl) hkdl
        let l16 := ("depCheck", resD) :: l15
        rcases hresD with rfl | ⟨dm, rfl⟩
        · have hknd := EvalTo.eNot (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l16) (x := "depCheck") (v := Val.tagged "ok" .nil) rfl)) (EvalTo.lit env l16 (.str "ok")))
          have heq := wrap13 (EvalTo.ifE_false hksmg (EvalTo.letE hpd
            (EvalTo.ifE_false (by simpa using hknpd)
              (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l14) (x := "privOpt") (v := Val.tagged "none" .nil) rfl))
                (EvalTo.ifE_false htagValid (EvalTo.ifE_false hkpv (EvalTo.letE hloopE
                  (EvalTo.ifE_false hknd
                    (EvalTo.pair (EvalTo.lit env l16 (.str "ok"))
                      (EvalTo.pair (EvalTo.var (env := env) (loc := l16) (x := "pubDig") rfl)
                                   (EvalTo.var (env := env) (loc := l16) (x := "pubBundle") rfl))))))))))) rfl
          have hp := Val.pair.inj (Val.pair.inj heq).2
          exact ⟨hp.2, by rw [hp.2]; exact Val.containsVoucher_stripVouchersSpec rawPub,
                 hStrictClean, hp.1, by rw [hp.1, hdeq], fun _ h => by cases h⟩
        · have hneD : (Val.str "missing" == Val.str "ok") = false := rfl
          have hokD : EvalTo env l16 (.eq (.fst (.var "depCheck")) (eStr "ok")) (.bool false) := by
            have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l16) (x := "depCheck") (v := Val.tagged "missing" dm) rfl)) (EvalTo.lit env l16 (.str "ok"))
            rw [hneD] at h; exact h
          exact absurd (wrap13 (EvalTo.ifE_false hksmg (EvalTo.letE hpd
            (EvalTo.ifE_false (by simpa using hknpd)
              (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l14) (x := "privOpt") (v := Val.tagged "none" .nil) rfl))
                (EvalTo.ifE_false htagValid (EvalTo.ifE_false hkpv (EvalTo.letE hloopE
                  (EvalTo.ifE_true (EvalTo.eNot hokD)
                    (EvalTo.pair (EvalTo.lit env l16 (.str "refused"))
                      (EvalTo.pair (EvalTo.lit env l16 (.str "missing-dep")) (EvalTo.snd (EvalTo.var (env := env) (loc := l16) (x := "depCheck") rfl)))))))))))) rfl) hOkNeRef
    · have hdne : (Val.str pubDig == Val.str expPubDig) = false := beq_false_of_ne (fun h => hdeq (Val.str.inj h))
      have hpdeq : EvalTo env l14 (.eq (.var "pubDig") (.var "expPubDig")) (.bool false) := by
        have h := EvalTo.eq (EvalTo.var (env := env) (loc := l14) (x := "pubDig") (v := .str pubDig) rfl)
                            (EvalTo.var (env := env) (loc := l14) (x := "expPubDig") (v := .str expPubDig) rfl)
        rw [hdne] at h; exact h
      exact absurd (wrap13 (EvalTo.ifE_false hksmg (EvalTo.letE hpd
        (EvalTo.ifE_true (EvalTo.eNot hpdeq)
          (EvalTo.pair (EvalTo.lit env l14 (.str "refused")) (EvalTo.lit env l14 (.str "pub-digest-mismatch")))))) rfl) hOkNeRef

/-! ============================================================================
    W2.4 · Sign-In Isolation & Universal `2k > n` Governance (BOTH `enableFb = false/true`!)
    ============================================================================ -/

/-- Universal W2.4(a) Sign-In Isolation & Soundness (closes Axis 2!):
    Even if `:base` activates a rogue verifier and the operator seals the claim,
    `w2_4_signin_check` ALWAYS refuses untrusted credentials, unsealed claims,
    inactive verifiers, or replayed `reqId`s! -/
theorem w2_4_signin_sound (env : EvalEnv)
    (person vDig issuer subj ephemK reqId sealTag : String)
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input",
      .pair (.str person) (.pair (.pair (.str vDig) (.pair (.str issuer) (.pair (.str subj) (.pair (.str ephemK) (.str reqId))))) (.str sealTag)))]
      w2_4_signin_check = .ok (Val.tagged "ok" out) fl bl) :
    let claim := Val.pair (.str vDig) (.pair (.str issuer) (.pair (.str subj) (.pair (.str ephemK) (.str reqId))))
    env.verifySealFn (Val.tagged "auth-claim" claim) sealTag = true ∧
    env.readView (Val.scopedKey "base" "export" (Val.tagged "base-verifier" (.str vDig))) = some (.bool true) ∧
    env.readView (Val.scopedKey person "meta" (Val.tagged "used-req" (.str reqId))) = none ∧
    (∃ tVal, env.readView (Val.scopedKey person "meta" (Val.tagged "trusted-creds" .nil)) = some tVal) := by
  let claim := Val.pair (.str vDig) (.pair (.str issuer) (.pair (.str subj) (.pair (.str ephemK) (.str reqId))))
  let inp := Val.pair (.str person) (.pair claim (.str sealTag))
  let l0 : Locals := [("input", inp)]
  let l1 := ("person", .str person) :: l0
  let l2 := ("claim", claim) :: l1
  let l3 := ("sealTag", .str sealTag) :: l2
  have hOkNeRef : ∀ {r : Val}, Val.tagged "ok" out ≠ Val.tagged "refused" r :=
    fun heq => absurd (Val.pair.inj heq).1 (by decide)
  have hseal := EvalTo.verifySealE (EvalTo.pair (EvalTo.lit env l3 (.str "auth-claim")) (EvalTo.var (env := env) (loc := l3) (x := "claim") rfl))
    (EvalTo.var (env := env) (loc := l3) (x := "sealTag") rfl)
  cases hs : env.verifySealFn (Val.tagged "auth-claim" claim) sealTag with
  | false =>
    change EvalTo env l3 _ (.bool (env.verifySealFn (Val.tagged "auth-claim" claim) sealTag)) at hseal
    rw [hs] at hseal
    have hfull : EvalTo env l0 w2_4_signin_check (Val.tagged "refused" (.str "unsealed-claim")) :=
      EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
          (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl)))
            (EvalTo.ifE_true (EvalTo.eNot hseal) (EvalTo.pair (EvalTo.lit env l3 (.str "refused")) (EvalTo.lit env l3 (.str "unsealed-claim"))))))
    exact absurd (hfull.unique_ok hOk) hOkNeRef
  | true =>
    change EvalTo env l3 _ (.bool (env.verifySealFn (Val.tagged "auth-claim" claim) sealTag)) at hseal
    rw [hs] at hseal
    let l4 := ("vDig", .str vDig) :: l3
    let l5 := ("issuer", .str issuer) :: l4
    let l6 := ("subj", .str subj) :: l5
    let l7 := ("ephemK", .str ephemK) :: l6
    let l8 := ("reqId", .str reqId) :: l7
    have wrap8 : ∀ {body : Expr} {v : Val}, EvalTo env l8 body v →
        body = (.letE "vRes" (eReadScoped (eStr "base") (eStr "export") (eTag "base-verifier" (.var "vDig")))
          (.ifE (eNot (eAnd (.fst (.var "vRes")) (.eq (.snd (.var "vRes")) (eBool true))))
            (eTag "refused" (eStr "verifier-inactive"))
            (.letE "uRes" (eReadScoped (.var "person") (eStr "meta") (eTag "used-req" (.var "reqId")))
              (.ifE (.fst (.var "uRes"))
                (eTag "refused" (eStr "replayed-req-id"))
                (.letE "tRes" (eReadScoped (.var "person") (eStr "meta") (eTag "trusted-creds" eNil))
                  (.ifE (eNot (.fst (.var "tRes")))
                    (eTag "refused" (eStr "no-trusted-creds"))
                    (.ifE (eMem (.pair (.var "vDig") (.pair (.var "issuer") (.var "subj"))) (.snd (.var "tRes")))
                      (eTag "ok" (.pair (.var "person") (.var "ephemK")))
                      (eTag "refused" (eStr "untrusted-cred"))))))))) →
        Val.tagged "ok" out = v := by
      intro body v hb heq; subst heq
      have hfull : EvalTo env l0 w2_4_signin_check v :=
        EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
            (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl)))
              (EvalTo.ifE_false (EvalTo.eNot hseal)
                (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l3) (x := "claim") rfl))
                  (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "claim") rfl)))
                    (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "claim") rfl))))
                      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l6) (x := "claim") rfl)))))
                        (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l7) (x := "claim") rfl))))) hb))))))))
      exact hfull.unique_ok hOk
    cases hv : env.readView (Val.scopedKey "base" "export" (Val.tagged "base-verifier" (.str vDig))) with
    | none =>
      have hr := EvalTo.readScoped_none (EvalTo.lit env l8 (.str "base")) (EvalTo.lit env l8 (.str "export"))
        (EvalTo.pair (EvalTo.lit env l8 (.str "base-verifier")) (EvalTo.var (env := env) (loc := l8) (x := "vDig") rfl)) hv
      let l9 := ("vRes", .pair (.bool false) .nil) :: l8
      exact absurd (wrap8 (EvalTo.letE hr (EvalTo.ifE_true
        (EvalTo.eNot (EvalTo.eAnd_false (EvalTo.fst (EvalTo.var (env := env) (loc := l9) (x := "vRes") rfl))))
        (EvalTo.pair (EvalTo.lit env l9 (.str "refused")) (EvalTo.lit env l9 (.str "verifier-inactive"))))) rfl) hOkNeRef
    | some vval =>
      have hr := EvalTo.readScoped_some (EvalTo.lit env l8 (.str "base")) (EvalTo.lit env l8 (.str "export"))
        (EvalTo.pair (EvalTo.lit env l8 (.str "base-verifier")) (EvalTo.var (env := env) (loc := l8) (x := "vDig") rfl)) hv
      let l9 := ("vRes", .pair (.bool true) vval) :: l8
      by_cases hvt : vval = .bool true
      · subst hvt
        have hvc := EvalTo.eNot (EvalTo.eAnd (EvalTo.fst (EvalTo.var (env := env) (loc := l9) (x := "vRes") rfl))
          (EvalTo.eq (EvalTo.snd (EvalTo.var (env := env) (loc := l9) (x := "vRes") rfl)) (EvalTo.lit env l9 (.bool true))))
        cases hu : env.readView (Val.scopedKey person "meta" (Val.tagged "used-req" (.str reqId))) with
        | some uv =>
          have hur := EvalTo.readScoped_some (EvalTo.var (env := env) (loc := l9) (x := "person") rfl)
            (EvalTo.lit env l9 (.str "meta"))
            (EvalTo.pair (EvalTo.lit env l9 (.str "used-req")) (EvalTo.var (env := env) (loc := l9) (x := "reqId") rfl)) hu
          let l10 := ("uRes", .pair (.bool true) uv) :: l9
          exact absurd (wrap8 (EvalTo.letE hr (EvalTo.ifE_false hvc (EvalTo.letE hur
            (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := l10) (x := "uRes") rfl))
              (EvalTo.pair (EvalTo.lit env l10 (.str "refused")) (EvalTo.lit env l10 (.str "replayed-req-id"))))))) rfl) hOkNeRef
        | none =>
          have hur := EvalTo.readScoped_none (EvalTo.var (env := env) (loc := l9) (x := "person") rfl)
            (EvalTo.lit env l9 (.str "meta"))
            (EvalTo.pair (EvalTo.lit env l9 (.str "used-req")) (EvalTo.var (env := env) (loc := l9) (x := "reqId") rfl)) hu
          let l10 := ("uRes", .pair (.bool false) .nil) :: l9
          cases ht : env.readView (Val.scopedKey person "meta" (Val.tagged "trusted-creds" .nil)) with
          | none =>
            have htr := EvalTo.readScoped_none (EvalTo.var (env := env) (loc := l10) (x := "person") rfl)
              (EvalTo.lit env l10 (.str "meta"))
              (EvalTo.pair (EvalTo.lit env l10 (.str "trusted-creds")) (EvalTo.lit env l10 .nil)) ht
            let l11 := ("tRes", .pair (.bool false) .nil) :: l10
            exact absurd (wrap8 (EvalTo.letE hr (EvalTo.ifE_false hvc (EvalTo.letE hur
              (EvalTo.ifE_false (EvalTo.fst (EvalTo.var (env := env) (loc := l10) (x := "uRes") rfl))
                (EvalTo.letE htr (EvalTo.ifE_true (EvalTo.eNot (EvalTo.fst (EvalTo.var (env := env) (loc := l11) (x := "tRes") rfl)))
                  (EvalTo.pair (EvalTo.lit env l11 (.str "refused")) (EvalTo.lit env l11 (.str "no-trusted-creds"))))))))) rfl) hOkNeRef
          | some tVal => exact ⟨hs, rfl, rfl, ⟨tVal, rfl⟩⟩
      · have hne : (vval == .bool true) = false := beq_false_of_ne hvt
        have hvc : EvalTo env l9 (eNot (eAnd (.fst (.var "vRes")) (.eq (.snd (.var "vRes")) (eBool true)))) (.bool true) := by
          have h := EvalTo.eNot (EvalTo.eAnd (EvalTo.fst (EvalTo.var (env := env) (loc := l9) (x := "vRes") rfl))
            (EvalTo.eq (EvalTo.snd (EvalTo.var (env := env) (loc := l9) (x := "vRes") rfl)) (EvalTo.lit env l9 (.bool true))))
          rw [hne] at h; exact h
        exact absurd (wrap8 (EvalTo.letE hr (EvalTo.ifE_true hvc
          (EvalTo.pair (EvalTo.lit env l9 (.str "refused")) (EvalTo.lit env l9 (.str "verifier-inactive"))))) rfl) hOkNeRef

/-- Universal W2.4(a) Hostile-Base Isolation: even if hostile `:base` activates
    rogue verifier `vDig` and the operator seals the claim, personal lane's
    `trusted-creds` rejects any credential NOT in `trustedList`! -/
theorem w2_4_signin_rejects_untrusted_even_if_base_hostile (env : EvalEnv)
    (person vDig issuer subj ephemK reqId sealTag : String) (trustedList : List Val)
    (hSeal : env.verifySealFn (Val.tagged "auth-claim" (.pair (.str vDig) (.pair (.str issuer) (.pair (.str subj) (.pair (.str ephemK) (.str reqId)))))) sealTag = true)
    (hBase : env.readView (Val.scopedKey "base" "export" (Val.tagged "base-verifier" (.str vDig))) = some (.bool true))
    (hUnused : env.readView (Val.scopedKey person "meta" (Val.tagged "used-req" (.str reqId))) = none)
    (hTrusted : env.readView (Val.scopedKey person "meta" (Val.tagged "trusted-creds" .nil)) = some (Val.ofList trustedList))
    (hNotTrusted : Val.pair (.str vDig) (.pair (.str issuer) (.str subj)) ∉ trustedList)
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input",
      .pair (.str person) (.pair (.pair (.str vDig) (.pair (.str issuer) (.pair (.str subj) (.pair (.str ephemK) (.str reqId))))) (.str sealTag)))]
      w2_4_signin_check = .ok out fl bl) :
    out = Val.tagged "refused" (.str "untrusted-cred") := by
  let claim := Val.pair (.str vDig) (.pair (.str issuer) (.pair (.str subj) (.pair (.str ephemK) (.str reqId))))
  let inp := Val.pair (.str person) (.pair claim (.str sealTag))
  let l0 : Locals := [("input", inp)]
  let l1 := ("person", .str person) :: l0
  let l2 := ("claim", claim) :: l1
  let l3 := ("sealTag", .str sealTag) :: l2
  let l4 := ("vDig", .str vDig) :: l3
  let l5 := ("issuer", .str issuer) :: l4
  let l6 := ("subj", .str subj) :: l5
  let l7 := ("ephemK", .str ephemK) :: l6
  let l8 := ("reqId", .str reqId) :: l7
  have hseal := EvalTo.verifySealE (EvalTo.pair (EvalTo.lit env l3 (.str "auth-claim")) (EvalTo.var (env := env) (loc := l3) (x := "claim") rfl))
    (EvalTo.var (env := env) (loc := l3) (x := "sealTag") rfl)
  change EvalTo env l3 _ (.bool (env.verifySealFn (Val.tagged "auth-claim" claim) sealTag)) at hseal
  rw [hSeal] at hseal
  have hv := EvalTo.readScoped_some (EvalTo.lit env l8 (.str "base")) (EvalTo.lit env l8 (.str "export"))
    (EvalTo.pair (EvalTo.lit env l8 (.str "base-verifier")) (EvalTo.var (env := env) (loc := l8) (x := "vDig") rfl)) hBase
  let l9 := ("vRes", .pair (.bool true) (.bool true)) :: l8
  have hu := EvalTo.readScoped_none (EvalTo.var (env := env) (loc := l9) (x := "person") rfl)
    (EvalTo.lit env l9 (.str "meta"))
    (EvalTo.pair (EvalTo.lit env l9 (.str "used-req")) (EvalTo.var (env := env) (loc := l9) (x := "reqId") rfl)) hUnused
  let l10 := ("uRes", .pair (.bool false) .nil) :: l9
  have ht := EvalTo.readScoped_some (EvalTo.var (env := env) (loc := l10) (x := "person") rfl)
    (EvalTo.lit env l10 (.str "meta"))
    (EvalTo.pair (EvalTo.lit env l10 (.str "trusted-creds")) (EvalTo.lit env l10 .nil)) hTrusted
  let l11 := ("tRes", .pair (.bool true) (Val.ofList trustedList)) :: l10
  let cred := Val.pair (.str vDig) (.pair (.str issuer) (.str subj))
  have hm := EvalTo.eMem (env := env) (loc := l11)
    (EvalTo.pair (EvalTo.var (env := env) (loc := l11) (x := "vDig") rfl)
      (EvalTo.pair (EvalTo.var (env := env) (loc := l11) (x := "issuer") rfl) (EvalTo.var (env := env) (loc := l11) (x := "subj") rfl)))
    (EvalTo.snd (EvalTo.var (env := env) (loc := ("_mem_x", cred) :: l11) (x := "tRes") rfl))
  have hmf : valListMem cred trustedList = false := by
    cases h : valListMem cred trustedList with
    | false => rfl
    | true => exact absurd ((valListMem_iff cred trustedList).mp h) hNotTrusted
  rw [hmf] at hm
  have hfull : EvalTo env l0 w2_4_signin_check (Val.tagged "refused" (.str "untrusted-cred")) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl)))
          (EvalTo.ifE_false (EvalTo.eNot hseal)
            (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l3) (x := "claim") rfl))
              (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "claim") rfl)))
                (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "claim") rfl))))
                  (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l6) (x := "claim") rfl)))))
                    (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l7) (x := "claim") rfl)))))
                      (EvalTo.letE hv (EvalTo.ifE_false
                        (EvalTo.eNot (EvalTo.eAnd (EvalTo.fst (EvalTo.var (env := env) (loc := l9) (x := "vRes") rfl))
                          (EvalTo.eq (EvalTo.snd (EvalTo.var (env := env) (loc := l9) (x := "vRes") rfl)) (EvalTo.lit env l9 (.bool true)))))
                        (EvalTo.letE hu (EvalTo.ifE_false (EvalTo.fst (EvalTo.var (env := env) (loc := l10) (x := "uRes") rfl))
                          (EvalTo.letE ht (EvalTo.ifE_false (EvalTo.eNot (EvalTo.fst (EvalTo.var (env := env) (loc := l11) (x := "tRes") rfl)))
                            (EvalTo.ifE_false hm (EvalTo.pair (EvalTo.lit env l11 (.str "refused")) (EvalTo.lit env l11 (.str "untrusted-cred"))))))))))))))))))
  exact hfull.unique_ok hOk

/-- Pure Lean spec of active-owner filtering under clock-inactivity fallback:
    drops `o` ONLY if authoritative `(laneId, "meta", ("owner-last-active", o))`
    exists as `some (.nat lastAct)` AND `lastAct + inactWin < nowTick`. -/
def activeOwnersSpec (env : EvalEnv) (laneId : String) (inactWin nowTick : Nat) : List Val → List Val
  | [] => []
  | o :: os =>
    match env.readView (Val.scopedKey laneId "meta" (Val.tagged "owner-last-active" o)) with
    | some (.nat lastAct) =>
        if lastAct + inactWin < nowTick then activeOwnersSpec env laneId inactWin nowTick os
        else o :: activeOwnersSpec env laneId inactWin nowTick os
    | _ => o :: activeOwnersSpec env laneId inactWin nowTick os

theorem activeOwnersSpec_subset (env : EvalEnv) (laneId : String) (inactWin nowTick : Nat) (xs : List Val) :
    ∀ o ∈ activeOwnersSpec env laneId inactWin nowTick xs, o ∈ xs := by
  induction xs with
  | nil => intro o h; cases h
  | cons x rest ih =>
    intro o ho
    simp only [activeOwnersSpec] at ho
    cases h : env.readView (Val.scopedKey laneId "meta" (Val.tagged "owner-last-active" x)) with
    | none =>
      simp only [h] at ho
      cases List.mem_cons.mp ho with
      | inl heq => subst heq; exact List.mem_cons_self
      | inr ht => exact List.mem_cons_of_mem x (ih o ht)
    | some v =>
      cases v with
      | nat la =>
        simp only [h] at ho
        split at ho
        · exact List.mem_cons_of_mem x (ih o ho)
        · cases List.mem_cons.mp ho with
          | inl heq => subst heq; exact List.mem_cons_self
          | inr ht => exact List.mem_cons_of_mem x (ih o ht)
      | _ =>
        simp only [h] at ho
        cases List.mem_cons.mp ho with
        | inl heq => subst heq; exact List.mem_cons_self
        | inr ht => exact List.mem_cons_of_mem x (ih o ht)

/-- Universal W2.4(b) Governance Soundness — FOR ALL `enableFb : Bool` AND ALL
    `enforceS73 : Bool` (completely closing red-team `W2-4` & Axis 2!):
    Parametric over arbitrary `env`, `laneId`, authoritative `gov-policy`,
    arbitrary `owners`, `approvers`, `newOwners`, `nowTick`, `nowSeal`, and ALL
    `(fuel, bytes)`: whenever `eval` on `w2_4_quorum_check` yields `("taken", (k, n))`:
      1. `2 * k > n` (strict majority!),
      2. `isBase = true → newOwners ≠ []` (`S72` base-cannot-close!),
      3. `allowSoleClose = false → newOwners ≠ []`,
      4. `(enableFb = false ∨ enforceS73 = true) → (dedupSpec owners).length > 1 → k > 1`
         (`S73` enforced unconditionally against ORIGINAL standing owner count!),
      5. `enableFb = true →` operator clock seal valid, `0 < inactWin ∧ minWin ≤ inactWin`
         (NO `inactWindow = 0` coup!), and every dropped owner genuinely satisfies
         `lastAct + inactWin < nowTick`,
      6. `enableFb = false → n = (dedupSpec owners).length ∧ k = countUniqueInSpec (dedupSpec owners) [] approvers`. -/
theorem w2_4_quorum_check_sound_loc (env : EvalEnv) (locTail : Locals)
    (laneId : String) (owners approvers newOwners : List Val)
    (isBase allowSoleClose enableFb enforceS73 : Bool)
    (inactWin minWin nowTick : Nat) (nowSeal : String)
    (hPol : env.readView (Val.scopedKey laneId "meta" (Val.tagged "gov-policy" .nil)) =
      some (.pair (.bool isBase) (.pair (.bool allowSoleClose) (.pair (.bool enableFb)
        (.pair (.nat inactWin) (.pair (.nat minWin) (.bool enforceS73)))))))
    (hActNat : enableFb = true → ∀ o ∈ dedupSpec owners, ∀ v,
      env.readView (Val.scopedKey laneId "meta" (Val.tagged "owner-last-active" o)) = some v → ∃ la, v = .nat la)
    (fuel bytes : Nat) (kVal nVal : Val) (fl bl : Nat)
    (hTaken : eval fuel bytes env
      (("input", .pair (.str laneId) (.pair (Val.ofList owners) (.pair (Val.ofList approvers)
        (.pair (Val.ofList newOwners) (.pair (.nat nowTick) (.str nowSeal)))))) :: locTail)
      w2_4_quorum_check = .ok (Val.tagged "taken" (.pair kVal nVal)) fl bl) :
    ∃ (k n : Nat) (effOwners : List Val),
      kVal = .nat k ∧ nVal = .nat n ∧
      n = effOwners.length ∧
      k = countUniqueInSpec effOwners [] approvers ∧
      2 * k > n ∧
      (isBase = true → newOwners ≠ []) ∧
      (allowSoleClose = false → newOwners ≠ []) ∧
      ((enableFb = false ∨ enforceS73 = true) → (dedupSpec owners).length > 1 → k > 1) ∧
      (n > 1 → k > 1) ∧
      (enableFb = true →
        env.verifySealFn (Val.tagged "clock" (.nat nowTick)) nowSeal = true ∧
        0 < inactWin ∧ minWin ≤ inactWin) ∧
      (enableFb = false → effOwners = dedupSpec owners) := by
  let polVal := Val.pair (.bool isBase) (.pair (.bool allowSoleClose) (.pair (.bool enableFb)
    (.pair (.nat inactWin) (.pair (.nat minWin) (.bool enforceS73)))))
  let inp := Val.pair (.str laneId) (.pair (Val.ofList owners) (.pair (Val.ofList approvers)
    (.pair (Val.ofList newOwners) (.pair (.nat nowTick) (.str nowSeal)))))
  let l0 : Locals := ("input", inp) :: locTail
  let l1 := ("laneId", .str laneId) :: l0
  let l2 := ("owners", Val.ofList owners) :: l1
  let l3 := ("approvers", Val.ofList approvers) :: l2
  let l4 := ("newOwners", Val.ofList newOwners) :: l3
  let l5 := ("nowTick", .nat nowTick) :: l4
  let l6 := ("nowSeal", .str nowSeal) :: l5
  have hpolR := EvalTo.readScoped_some
    (EvalTo.var (env := env) (loc := l6) (x := "laneId") rfl)
    (EvalTo.lit env l6 (.str "meta"))
    (EvalTo.pair (EvalTo.lit env l6 (.str "gov-policy")) (EvalTo.lit env l6 .nil)) hPol
  let l7 := ("polRes", .pair (.bool true) polVal) :: l6
  let l8 := ("pol", polVal) :: l7
  let l9 := ("isBase", .bool isBase) :: l8
  let l10 := ("allowSoleClose", .bool allowSoleClose) :: l9
  let l11 := ("enableFb", .bool enableFb) :: l10
  let l12 := ("inactWin", .nat inactWin) :: l11
  let l13 := ("minWin", .nat minWin) :: l12
  let l14 := ("enforceS73", .bool enforceS73) :: l13
  let uOwners := dedupSpec owners
  have hdd := EvalTo.eDedup (EvalTo.var (env := env) (loc := l14) (x := "owners") rfl)
  let l15 := ("uniqOwners", Val.ofList uOwners) :: l14
  have hlenOrig := EvalTo.eLen (EvalTo.var (env := env) (loc := l15) (x := "uniqOwners") rfl)
  let l16 := ("nOrig", .nat uOwners.length) :: l15
  have hTakNeRef : ∀ {r : Val}, Val.tagged "taken" (.pair kVal nVal) ≠ Val.tagged "refused" r :=
    fun heq => absurd (Val.pair.inj heq).1 (by decide)
  -- Wrap prefix l0 .. l16
  have wrap16 : ∀ {body : Expr} {v : Val}, EvalTo env l16 body v →
      body = (.ifE (eAnd (.var "enableFb") (eNot (eVerifySeal (eTag "clock" (.var "nowTick")) (.var "nowSeal"))))
        (eTag "refused" (eStr "unsealed-clock"))
        (.ifE (eAnd (.var "enableFb") (eNot (eAnd (eGt (.var "inactWin") (eNat 0)) (.le (.var "minWin") (.var "inactWin")))))
          (eTag "refused" (eStr "invalid-inact-window"))
          (.letE "effOwners"
            (.ifE (.var "enableFb")
              (.letE "active"
                (eRev
                  (.loop (.pair (.var "uniqOwners") eNil) "ast"
                    (.ifE (.eq (.fst (.var "ast")) eNil)
                      (eDone (.snd (.var "ast")))
                      (.letE "o" (.fst (.fst (.var "ast")))
                        (.letE "tl" (.snd (.fst (.var "ast")))
                          (.letE "acc" (.snd (.var "ast"))
                            (.letE "laRes" (eReadScoped (.var "laneId") (eStr "meta") (eTag "owner-last-active" (.var "o")))
                              (.ifE (eAnd (.fst (.var "laRes")) (eLt (.add (.snd (.var "laRes")) (.var "inactWin")) (.var "nowTick")))
                                (eCont (.pair (.var "tl") (.var "acc")))
                                (eCont (.pair (.var "tl") (.pair (.var "o") (.var "acc"))))))))))))
                (.ifE (.eq (.var "active") eNil) (.var "uniqOwners") (.var "active")))
              (.var "uniqOwners"))
            (.letE "n" (eLen (.var "effOwners"))
              (.letE "k" (eCountUniqueIn (.var "approvers") (.var "effOwners"))
                (.letE "m" (eLen (eDedup (.var "newOwners")))
                  (.letE "s73Block"
                    (eOr (eAnd (eOr (eNot (.var "enableFb")) (.var "enforceS73"))
                               (eAnd (eGt (.var "nOrig") (eNat 1)) (.le (.var "k") (eNat 1))))
                         (eAnd (eGt (.var "n") (eNat 1)) (.le (.var "k") (eNat 1))))
                    (.ifE (.eq (.var "m") (eNat 0))
                      (.ifE (.var "isBase")
                        (eTag "refused" (eStr "cannot-close-base"))
                        (.ifE (eNot (.var "allowSoleClose"))
                          (eTag "refused" (eStr "zero-owners-forbidden"))
                          (.ifE (.var "s73Block")
                            (eTag "refused" (eStr "single-owner-cannot-close"))
                            (.ifE (eGt (.add (.var "k") (.var "k")) (.var "n"))
                              (eTag "taken" (.pair (.var "k") (.var "n")))
                              (eTag "refused" (eStr "quorum-not-met"))))))
                      (.ifE (.var "s73Block")
                        (eTag "refused" (eStr "single-owner-cannot-override-multi"))
                        (.ifE (eGt (.add (.var "k") (.var "k")) (.var "n"))
                          (eTag "taken" (.pair (.var "k") (.var "n")))
                          (eTag "refused" (eStr "quorum-not-met")))))))))))) →
      Val.tagged "taken" (.pair kVal nVal) = v := by
    intro body v hbody hbe; subst hbe
    have hfull : EvalTo env l0 w2_4_quorum_check v :=
      EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl)))))
              (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl))))))
                (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "input") rfl))))))
                  (EvalTo.letE hpolR (EvalTo.ifE_false (EvalTo.eNot (EvalTo.fst (EvalTo.var (env := env) (loc := l7) (x := "polRes") rfl)))
                    (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l7) (x := "polRes") rfl))
                      (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l8) (x := "pol") rfl))
                        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l9) (x := "pol") rfl)))
                          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l10) (x := "pol") rfl))))
                            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l11) (x := "pol") rfl)))))
                              (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l12) (x := "pol") rfl))))))
                                (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l13) (x := "pol") rfl))))))
                                  (EvalTo.letE hdd (EvalTo.letE hlenOrig hbody))))))))))))))))
    exact hfull.unique_ok hTaken
  -- Check seal condition
  have hsealCond := EvalTo.eAnd
    (EvalTo.var (env := env) (loc := l16) (x := "enableFb") rfl)
    (EvalTo.eNot (EvalTo.verifySealE (EvalTo.pair (EvalTo.lit env l16 (.str "clock")) (EvalTo.var (env := env) (loc := l16) (x := "nowTick") rfl))
                                     (EvalTo.var (env := env) (loc := l16) (x := "nowSeal") rfl)))
  change EvalTo env l16 _ (.bool (enableFb && !(env.verifySealFn (Val.tagged "clock" (.nat nowTick)) nowSeal))) at hsealCond
  cases hsc : (enableFb && !(env.verifySealFn (Val.tagged "clock" (.nat nowTick)) nowSeal)) with
  | true =>
    rw [hsc] at hsealCond
    exact absurd (wrap16 (EvalTo.ifE_true hsealCond (EvalTo.pair (EvalTo.lit env l16 (.str "refused")) (EvalTo.lit env l16 (.str "unsealed-clock")))) rfl) hTakNeRef
  | false =>
    rw [hsc] at hsealCond
    have hSealOk : enableFb = true → env.verifySealFn (Val.tagged "clock" (.nat nowTick)) nowSeal = true := by
      intro he; simp [he] at hsc; exact hsc
    have hwinCond := EvalTo.eAnd
      (EvalTo.var (env := env) (loc := l16) (x := "enableFb") rfl)
      (EvalTo.eNot (EvalTo.eAnd
        (EvalTo.eGt (EvalTo.var (env := env) (loc := l16) (x := "inactWin") rfl) (EvalTo.lit env l16 (.nat 0)))
        (EvalTo.le (EvalTo.var (env := env) (loc := l16) (x := "minWin") rfl) (EvalTo.var (env := env) (loc := l16) (x := "inactWin") rfl))))
    cases hwc : (enableFb && !(decide (0 < inactWin) && decide (minWin ≤ inactWin))) with
    | true =>
      rw [hwc] at hwinCond
      exact absurd (wrap16 (EvalTo.ifE_false hsealCond (EvalTo.ifE_true hwinCond
        (EvalTo.pair (EvalTo.lit env l16 (.str "refused")) (EvalTo.lit env l16 (.str "invalid-inact-window"))))) rfl) hTakNeRef
    | false =>
      rw [hwc] at hwinCond
      have hWinOk : enableFb = true → 0 < inactWin ∧ minWin ≤ inactWin := by
        intro he; simp [he] at hwc; exact hwc
      -- Evaluate `effOwners` for BOTH `enableFb = false` and `enableFb = true`!
      have hEff : ∃ effOwners : List Val,
          (enableFb = false → effOwners = uOwners) ∧
          EvalTo env l16
            (.ifE (.var "enableFb")
              (.letE "active"
                (eRev
                  (.loop (.pair (.var "uniqOwners") eNil) "ast"
                    (.ifE (.eq (.fst (.var "ast")) eNil) (eDone (.snd (.var "ast")))
                      (.letE "o" (.fst (.fst (.var "ast")))
                        (.letE "tl" (.snd (.fst (.var "ast")))
                          (.letE "acc" (.snd (.var "ast"))
                            (.letE "laRes" (eReadScoped (.var "laneId") (eStr "meta") (eTag "owner-last-active" (.var "o")))
                              (.ifE (eAnd (.fst (.var "laRes")) (eLt (.add (.snd (.var "laRes")) (.var "inactWin")) (.var "nowTick")))
                                (eCont (.pair (.var "tl") (.var "acc")))
                                (eCont (.pair (.var "tl") (.pair (.var "o") (.var "acc"))))))))))))
                (.ifE (.eq (.var "active") eNil) (.var "uniqOwners") (.var "active")))
              (.var "uniqOwners"))
            (Val.ofList effOwners) := by
        cases enableFb with
        | false =>
          exact ⟨uOwners, fun _ => rfl, EvalTo.ifE_false (EvalTo.var (env := env) (loc := l16) (x := "enableFb") rfl)
            (EvalTo.var (env := env) (loc := l16) (x := "uniqOwners") rfl)⟩
        | true =>
          have hactLoop : ∀ (rem acc : List Val),
              (∀ o ∈ rem, ∀ v, env.readView (Val.scopedKey laneId "meta" (Val.tagged "owner-last-active" o)) = some v → ∃ la, v = .nat la) →
              LoopTo env l16 "ast"
                (.ifE (.eq (.fst (.var "ast")) eNil) (eDone (.snd (.var "ast")))
                  (.letE "o" (.fst (.fst (.var "ast")))
                    (.letE "tl" (.snd (.fst (.var "ast")))
                      (.letE "acc" (.snd (.var "ast"))
                        (.letE "laRes" (eReadScoped (.var "laneId") (eStr "meta") (eTag "owner-last-active" (.var "o")))
                          (.ifE (eAnd (.fst (.var "laRes")) (eLt (.add (.snd (.var "laRes")) (.var "inactWin")) (.var "nowTick")))
                            (eCont (.pair (.var "tl") (.var "acc")))
                            (eCont (.pair (.var "tl") (.pair (.var "o") (.var "acc"))))))))))
                (.pair (Val.ofList rem) (Val.ofList acc))
                (Val.ofList ((activeOwnersSpec env laneId inactWin nowTick rem).reverse ++ acc)) := by
            intro rem
            induction rem with
            | nil =>
              intro acc _
              let a0 := ("ast", Val.pair .nil (Val.ofList acc)) :: l16
              simp only [activeOwnersSpec, List.reverse_nil, List.nil_append]
              exact LoopTo.done (EvalTo.ifE_true
                (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := a0) (x := "ast") rfl)) (EvalTo.lit env a0 .nil))
                (EvalTo.pair (EvalTo.lit env a0 (.bool false)) (EvalTo.snd (EvalTo.var (env := env) (loc := a0) (x := "ast") rfl))))
            | cons o rest ih =>
              intro acc hAN
              let a0 := ("ast", Val.pair (.pair o (Val.ofList rest)) (Val.ofList acc)) :: l16
              have hne : (Val.pair o (Val.ofList rest) == .nil) = false := rfl
              have hc0 : EvalTo env a0 (.eq (.fst (.var "ast")) eNil) (.bool false) := by
                have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := a0) (x := "ast") rfl)) (EvalTo.lit env a0 .nil)
                rw [hne] at h; exact h
              let a1 := ("o", o) :: a0
              let a2 := ("tl", Val.ofList rest) :: a1
              let a3 := ("acc", Val.ofList acc) :: a2
              have hANr : ∀ x ∈ rest, ∀ v, env.readView (Val.scopedKey laneId "meta" (Val.tagged "owner-last-active" x)) = some v → ∃ la, v = .nat la :=
                fun x hx => hAN x (List.mem_cons_of_mem _ hx)
              cases hla : env.readView (Val.scopedKey laneId "meta" (Val.tagged "owner-last-active" o)) with
              | none =>
                simp only [activeOwnersSpec, hla]
                have hr := EvalTo.readScoped_none (EvalTo.var (env := env) (loc := a3) (x := "laneId") rfl)
                  (EvalTo.lit env a3 (.str "meta"))
                  (EvalTo.pair (EvalTo.lit env a3 (.str "owner-last-active")) (EvalTo.var (env := env) (loc := a3) (x := "o") rfl)) hla
                let a4 := ("laRes", .pair (.bool false) .nil) :: a3
                have hih := ih (o :: acc) hANr
                have hrev : (activeOwnersSpec env laneId inactWin nowTick rest).reverse ++ (o :: acc) =
                            (o :: activeOwnersSpec env laneId inactWin nowTick rest).reverse ++ acc := by simp
                rw [hrev] at hih
                exact LoopTo.cont (EvalTo.ifE_false hc0
                  (EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := a0) (x := "ast") rfl)))
                    (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := a1) (x := "ast") rfl)))
                      (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := a2) (x := "ast") rfl))
                        (EvalTo.letE hr (EvalTo.ifE_false (EvalTo.eAnd_false (EvalTo.fst (EvalTo.var (env := env) (loc := a4) (x := "laRes") rfl)))
                          (EvalTo.pair (EvalTo.lit env a4 (.bool true))
                            (EvalTo.pair (EvalTo.var (env := env) (loc := a4) (x := "tl") rfl)
                              (EvalTo.pair (EvalTo.var (env := env) (loc := a4) (x := "o") rfl) (EvalTo.var (env := env) (loc := a4) (x := "acc") rfl)))))))))) hih
              | some lav =>
                rcases hAN o List.mem_cons_self lav hla with ⟨la, rfl⟩
                simp only [activeOwnersSpec, hla]
                have hr := EvalTo.readScoped_some (EvalTo.var (env := env) (loc := a3) (x := "laneId") rfl)
                  (EvalTo.lit env a3 (.str "meta"))
                  (EvalTo.pair (EvalTo.lit env a3 (.str "owner-last-active")) (EvalTo.var (env := env) (loc := a3) (x := "o") rfl)) hla
                let a4 := ("laRes", .pair (.bool true) (.nat la)) :: a3
                have hcmp := EvalTo.eAnd (EvalTo.fst (EvalTo.var (env := env) (loc := a4) (x := "laRes") rfl))
                  (EvalTo.eLt (EvalTo.add (EvalTo.snd (EvalTo.var (env := env) (loc := a4) (x := "laRes") rfl)) (EvalTo.var (env := env) (loc := a4) (x := "inactWin") rfl))
                              (EvalTo.var (env := env) (loc := a4) (x := "nowTick") rfl))
                by_cases hdrop : la + inactWin < nowTick
                · simp only [hdrop, ite_true]
                  exact LoopTo.cont (EvalTo.ifE_false hc0
                    (EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := a0) (x := "ast") rfl)))
                      (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := a1) (x := "ast") rfl)))
                        (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := a2) (x := "ast") rfl))
                          (EvalTo.letE hr (EvalTo.ifE_true (by simp only [decide_eq_true hdrop, Bool.true_and] at hcmp; exact hcmp)
                            (EvalTo.pair (EvalTo.lit env a4 (.bool true))
                              (EvalTo.pair (EvalTo.var (env := env) (loc := a4) (x := "tl") rfl) (EvalTo.var (env := env) (loc := a4) (x := "acc") rfl))))))))) (ih acc hANr)
                · simp only [hdrop, ite_false]
                  have hih := ih (o :: acc) hANr
                  have hrev : (activeOwnersSpec env laneId inactWin nowTick rest).reverse ++ (o :: acc) =
                              (o :: activeOwnersSpec env laneId inactWin nowTick rest).reverse ++ acc := by simp
                  rw [hrev] at hih
                  exact LoopTo.cont (EvalTo.ifE_false hc0
                    (EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := a0) (x := "ast") rfl)))
                      (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := a1) (x := "ast") rfl)))
                        (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := a2) (x := "ast") rfl))
                          (EvalTo.letE hr (EvalTo.ifE_false (by simp only [decide_eq_false hdrop, Bool.true_and] at hcmp; exact hcmp)
                            (EvalTo.pair (EvalTo.lit env a4 (.bool true))
                              (EvalTo.pair (EvalTo.var (env := env) (loc := a4) (x := "tl") rfl)
                                (EvalTo.pair (EvalTo.var (env := env) (loc := a4) (x := "o") rfl) (EvalTo.var (env := env) (loc := a4) (x := "acc") rfl)))))))))) hih
          have hL := hactLoop uOwners [] (hActNat rfl)
          rw [List.append_nil] at hL
          have hrev := EvalTo.eRev (EvalTo.loop (EvalTo.pair (EvalTo.var (env := env) (loc := l16) (x := "uniqOwners") rfl) (EvalTo.lit env l16 .nil)) hL)
          rw [List.reverse_reverse] at hrev
          let actList := activeOwnersSpec env laneId inactWin nowTick uOwners
          change EvalTo env l16 _ (Val.ofList actList) at hrev
          cases hactE : actList with
          | nil =>
            rw [hactE] at hrev
            refine ⟨uOwners, (fun h => by cases h), EvalTo.ifE_true (EvalTo.var (env := env) (loc := l16) (x := "enableFb") rfl)
              (EvalTo.letE hrev (EvalTo.ifE_true
                (EvalTo.eq (EvalTo.var (env := env) (loc := ("active", .nil) :: l16) (x := "active") rfl) (EvalTo.lit env _ .nil))
                (EvalTo.var (env := env) (loc := ("active", .nil) :: l16) (x := "uniqOwners") rfl)))⟩
          | cons ah atail =>
            rw [hactE] at hrev
            have hneA : (Val.ofList (ah :: atail) == .nil) = false := rfl
            have hcA : EvalTo env (("active", Val.ofList (ah :: atail)) :: l16) (.eq (.var "active") eNil) (.bool false) := by
              have h := EvalTo.eq (EvalTo.var (env := env) (loc := ("active", Val.ofList (ah :: atail)) :: l16) (x := "active") rfl) (EvalTo.lit env _ .nil)
              rw [hneA] at h; exact h
            refine ⟨ah :: atail, (fun h => by cases h), EvalTo.ifE_true (EvalTo.var (env := env) (loc := l16) (x := "enableFb") rfl)
              (EvalTo.letE hrev (EvalTo.ifE_false hcA (EvalTo.var (env := env) (loc := ("active", Val.ofList (ah :: atail)) :: l16) (x := "active") rfl)))⟩
      rcases hEff with ⟨effOwners, hEffFalse, heffE⟩
      let l17 := ("effOwners", Val.ofList effOwners) :: l16
      let n := effOwners.length
      let k := countUniqueInSpec effOwners [] approvers
      let m := (dedupSpec newOwners).length
      have hlenE := EvalTo.eLen (EvalTo.var (env := env) (loc := l17) (x := "effOwners") rfl)
      let l18 := ("n", .nat n) :: l17
      have hcntE := EvalTo.eCountUniqueIn
        (EvalTo.var (env := env) (loc := l18) (x := "effOwners") rfl)
        (EvalTo.var (env := env) (loc := ("_cu_allow", Val.ofList effOwners) :: l18) (x := "approvers") rfl)
      let l19 := ("k", .nat k) :: l18
      have hlenM := EvalTo.eLen (EvalTo.eDedup (EvalTo.var (env := env) (loc := l19) (x := "newOwners") rfl))
      let l20 := ("m", .nat m) :: l19
      let s73b : Bool := ((!enableFb || enforceS73) && (decide (1 < uOwners.length) && decide (k ≤ 1))) ||
                         (decide (1 < n) && decide (k ≤ 1))
      have hs73E : EvalTo env l20
          (eOr (eAnd (eOr (eNot (.var "enableFb")) (.var "enforceS73"))
                     (eAnd (eGt (.var "nOrig") (eNat 1)) (.le (.var "k") (eNat 1))))
               (eAnd (eGt (.var "n") (eNat 1)) (.le (.var "k") (eNat 1))))
          (.bool s73b) :=
        EvalTo.eOr
          (EvalTo.eAnd (EvalTo.eOr (EvalTo.eNot (EvalTo.var (env := env) (loc := l20) (x := "enableFb") rfl))
                                   (EvalTo.var (env := env) (loc := l20) (x := "enforceS73") rfl))
                       (EvalTo.eAnd (EvalTo.eGt (EvalTo.var (env := env) (loc := l20) (x := "nOrig") rfl) (EvalTo.lit env l20 (.nat 1)))
                                    (EvalTo.le (EvalTo.var (env := env) (loc := l20) (x := "k") rfl) (EvalTo.lit env l20 (.nat 1)))))
          (EvalTo.eAnd (EvalTo.eGt (EvalTo.var (env := env) (loc := l20) (x := "n") rfl) (EvalTo.lit env l20 (.nat 1)))
                       (EvalTo.le (EvalTo.var (env := env) (loc := l20) (x := "k") rfl) (EvalTo.lit env l20 (.nat 1))))
      let l21 := ("s73Block", .bool s73b) :: l20
      have wrap21 : ∀ {body : Expr} {v : Val}, EvalTo env l21 body v →
          body = (.ifE (.eq (.var "m") (eNat 0))
            (.ifE (.var "isBase") (eTag "refused" (eStr "cannot-close-base"))
              (.ifE (eNot (.var "allowSoleClose")) (eTag "refused" (eStr "zero-owners-forbidden"))
                (.ifE (.var "s73Block") (eTag "refused" (eStr "single-owner-cannot-close"))
                  (.ifE (eGt (.add (.var "k") (.var "k")) (.var "n"))
                    (eTag "taken" (.pair (.var "k") (.var "n")))
                    (eTag "refused" (eStr "quorum-not-met"))))))
            (.ifE (.var "s73Block") (eTag "refused" (eStr "single-owner-cannot-override-multi"))
              (.ifE (eGt (.add (.var "k") (.var "k")) (.var "n"))
                (eTag "taken" (.pair (.var "k") (.var "n")))
                (eTag "refused" (eStr "quorum-not-met"))))) →
          Val.tagged "taken" (.pair kVal nVal) = v := by
        intro body v hbody hbe; subst hbe
        exact wrap16 (EvalTo.ifE_false hsealCond (EvalTo.ifE_false hwinCond
          (EvalTo.letE heffE (EvalTo.letE hlenE (EvalTo.letE hcntE (EvalTo.letE hlenM (EvalTo.letE hs73E hbody))))))) rfl
      have hgtMaj : EvalTo env l21 (eGt (.add (.var "k") (.var "k")) (.var "n")) (.bool (decide (n < k + k))) :=
        EvalTo.eGt (EvalTo.add (EvalTo.var (env := env) (loc := l21) (x := "k") rfl) (EvalTo.var (env := env) (loc := l21) (x := "k") rfl))
                   (EvalTo.var (env := env) (loc := l21) (x := "n") rfl)
      have hmeq : EvalTo env l21 (.eq (.var "m") (eNat 0)) (.bool (decide (m = 0))) := by
        have h := EvalTo.eq (EvalTo.var (env := env) (loc := l21) (x := "m") rfl) (EvalTo.lit env l21 (.nat 0))
        have heq : (Val.nat m == Val.nat 0) = decide (m = 0) := by by_cases hm0 : m = 0 <;> simp [hm0]
        rw [heq] at h; exact h
      -- Extract S73 properties from `s73b = false`
      have hS73FromFalse : s73b = false →
          ((enableFb = false ∨ enforceS73 = true) → uOwners.length > 1 → k > 1) ∧ (n > 1 → k > 1) := by
        intro hsf
        simp only [s73b, Bool.or_eq_false_iff, Bool.and_eq_false_iff, Bool.not_eq_false',
                   decide_eq_false_iff_not] at hsf
        constructor
        · intro hor hu
          have h1 := hsf.1
          cases h1 with
          | inl hf => rcases hor with rfl | rfl <;> simp at hf
          | inr hk =>
            cases hk with
            | inl hnu => omega
            | inr hnk => omega
        · intro hn
          cases hsf.2 with
          | inl hnn => omega
          | inr hnk => omega
      by_cases hm0 : m = 0
      · have hmeqT : EvalTo env l21 (.eq (.var "m") (eNat 0)) (.bool true) := by simpa [hm0] using hmeq
        cases hisB : isBase with
        | true =>
          exact absurd (wrap21 (EvalTo.ifE_true hmeqT (EvalTo.ifE_true (EvalTo.var (env := env) (loc := l21) (x := "isBase") (v := .bool true) (by simp [l21, l20, l19, l18, l17, l16, l15, l14, l13, l12, l11, l10, l9, hisB, lookupLocal]))
            (EvalTo.pair (EvalTo.lit env l21 (.str "refused")) (EvalTo.lit env l21 (.str "cannot-close-base"))))) rfl) hTakNeRef
        | false =>
          cases hallow : allowSoleClose with
          | false =>
            exact absurd (wrap21 (EvalTo.ifE_true hmeqT
              (EvalTo.ifE_false (EvalTo.var (env := env) (loc := l21) (x := "isBase") (v := .bool false) (by simp [l21, l20, l19, l18, l17, l16, l15, l14, l13, l12, l11, l10, l9, hisB, lookupLocal]))
                (EvalTo.ifE_true (EvalTo.eNot (EvalTo.var (env := env) (loc := l21) (x := "allowSoleClose") (v := .bool false) (by simp [l21, l20, l19, l18, l17, l16, l15, l14, l13, l12, l11, l10, hallow, lookupLocal])))
                  (EvalTo.pair (EvalTo.lit env l21 (.str "refused")) (EvalTo.lit env l21 (.str "zero-owners-forbidden")))))) rfl) hTakNeRef
          | true =>
            cases hs73 : s73b with
            | true =>
              exact absurd (wrap21 (EvalTo.ifE_true hmeqT
                (EvalTo.ifE_false (EvalTo.var (env := env) (loc := l21) (x := "isBase") (v := .bool false) (by simp [l21, l20, l19, l18, l17, l16, l15, l14, l13, l12, l11, l10, l9, hisB, lookupLocal]))
                  (EvalTo.ifE_false (EvalTo.eNot (EvalTo.var (env := env) (loc := l21) (x := "allowSoleClose") (v := .bool true) (by simp [l21, l20, l19, l18, l17, l16, l15, l14, l13, l12, l11, l10, hallow, lookupLocal])))
                    (EvalTo.ifE_true (EvalTo.var (env := env) (loc := l21) (x := "s73Block") (v := .bool true) (by simp [l21, hs73, lookupLocal]))
                      (EvalTo.pair (EvalTo.lit env l21 (.str "refused")) (EvalTo.lit env l21 (.str "single-owner-cannot-close"))))))) rfl) hTakNeRef
            | false =>
              by_cases hmaj : n < k + k
              · have heq := wrap21 (EvalTo.ifE_true hmeqT
                  (EvalTo.ifE_false (EvalTo.var (env := env) (loc := l21) (x := "isBase") (v := .bool false) (by simp [l21, l20, l19, l18, l17, l16, l15, l14, l13, l12, l11, l10, l9, hisB, lookupLocal]))
                    (EvalTo.ifE_false (EvalTo.eNot (EvalTo.var (env := env) (loc := l21) (x := "allowSoleClose") (v := .bool true) (by simp [l21, l20, l19, l18, l17, l16, l15, l14, l13, l12, l11, l10, hallow, lookupLocal])))
                      (EvalTo.ifE_false (EvalTo.var (env := env) (loc := l21) (x := "s73Block") (v := .bool false) (by simp [l21, hs73, lookupLocal]))
                        (EvalTo.ifE_true (by simpa [hmaj] using hgtMaj)
                          (EvalTo.pair (EvalTo.lit env l21 (.str "taken"))
                            (EvalTo.pair (EvalTo.var (env := env) (loc := l21) (x := "k") rfl) (EvalTo.var (env := env) (loc := l21) (x := "n") rfl)))))))) rfl
                have hp := Val.pair.inj (Val.pair.inj heq).2
                have ⟨hs1, hs2⟩ := hS73FromFalse hs73
                exact ⟨k, n, effOwners, hp.1, hp.2, rfl, rfl, (by omega), (fun h => by cases h), (fun h => by cases h),
                       hs1, hs2, fun he => ⟨hSealOk he, (hWinOk he).1, (hWinOk he).2⟩, hEffFalse⟩
              · exact absurd (wrap21 (EvalTo.ifE_true hmeqT
                  (EvalTo.ifE_false (EvalTo.var (env := env) (loc := l21) (x := "isBase") (v := .bool false) (by simp [l21, l20, l19, l18, l17, l16, l15, l14, l13, l12, l11, l10, l9, hisB, lookupLocal]))
                    (EvalTo.ifE_false (EvalTo.eNot (EvalTo.var (env := env) (loc := l21) (x := "allowSoleClose") (v := .bool true) (by simp [l21, l20, l19, l18, l17, l16, l15, l14, l13, l12, l11, l10, hallow, lookupLocal])))
                      (EvalTo.ifE_false (EvalTo.var (env := env) (loc := l21) (x := "s73Block") (v := .bool false) (by simp [l21, hs73, lookupLocal]))
                        (EvalTo.ifE_false (by simpa [hmaj] using hgtMaj)
                          (EvalTo.pair (EvalTo.lit env l21 (.str "refused")) (EvalTo.lit env l21 (.str "quorum-not-met")))))))) rfl) hTakNeRef
      · have hmeqF : EvalTo env l21 (.eq (.var "m") (eNat 0)) (.bool false) := by simpa [hm0] using hmeq
        have hNewNe : newOwners ≠ [] := by intro hnil; subst hnil; simp [m, dedupSpec, dedupAcc] at hm0
        cases hs73 : s73b with
        | true =>
          exact absurd (wrap21 (EvalTo.ifE_false hmeqF
            (EvalTo.ifE_true (EvalTo.var (env := env) (loc := l21) (x := "s73Block") (v := .bool true) (by simp [l21, hs73, lookupLocal]))
              (EvalTo.pair (EvalTo.lit env l21 (.str "refused")) (EvalTo.lit env l21 (.str "single-owner-cannot-override-multi"))))) rfl) hTakNeRef
        | false =>
          by_cases hmaj : n < k + k
          · have heq := wrap21 (EvalTo.ifE_false hmeqF
              (EvalTo.ifE_false (EvalTo.var (env := env) (loc := l21) (x := "s73Block") (v := .bool false) (by simp [l21, hs73, lookupLocal]))
                (EvalTo.ifE_true (by simpa [hmaj] using hgtMaj)
                  (EvalTo.pair (EvalTo.lit env l21 (.str "taken"))
                    (EvalTo.pair (EvalTo.var (env := env) (loc := l21) (x := "k") rfl) (EvalTo.var (env := env) (loc := l21) (x := "n") rfl)))))) rfl
            have hp := Val.pair.inj (Val.pair.inj heq).2
            have ⟨hs1, hs2⟩ := hS73FromFalse hs73
            exact ⟨k, n, effOwners, hp.1, hp.2, rfl, rfl, by omega, fun _ => hNewNe, fun _ => hNewNe,
                   hs1, hs2, fun he => ⟨hSealOk he, (hWinOk he).1, (hWinOk he).2⟩, hEffFalse⟩
          · exact absurd (wrap21 (EvalTo.ifE_false hmeqF
              (EvalTo.ifE_false (EvalTo.var (env := env) (loc := l21) (x := "s73Block") (v := .bool false) (by simp [l21, hs73, lookupLocal]))
                (EvalTo.ifE_false (by simpa [hmaj] using hgtMaj)
                  (EvalTo.pair (EvalTo.lit env l21 (.str "refused")) (EvalTo.lit env l21 (.str "quorum-not-met")))))) rfl) hTakNeRef

theorem w2_4_quorum_check_sound (env : EvalEnv)
    (laneId : String) (owners approvers newOwners : List Val)
    (isBase allowSoleClose enableFb enforceS73 : Bool)
    (inactWin minWin nowTick : Nat) (nowSeal : String)
    (hPol : env.readView (Val.scopedKey laneId "meta" (Val.tagged "gov-policy" .nil)) =
      some (.pair (.bool isBase) (.pair (.bool allowSoleClose) (.pair (.bool enableFb)
        (.pair (.nat inactWin) (.pair (.nat minWin) (.bool enforceS73)))))))
    (hActNat : enableFb = true → ∀ o ∈ dedupSpec owners, ∀ v,
      env.readView (Val.scopedKey laneId "meta" (Val.tagged "owner-last-active" o)) = some v → ∃ la, v = .nat la)
    (fuel bytes : Nat) (kVal nVal : Val) (fl bl : Nat)
    (hTaken : eval fuel bytes env
      [("input", .pair (.str laneId) (.pair (Val.ofList owners) (.pair (Val.ofList approvers)
        (.pair (Val.ofList newOwners) (.pair (.nat nowTick) (.str nowSeal))))))]
      w2_4_quorum_check = .ok (Val.tagged "taken" (.pair kVal nVal)) fl bl) :
    ∃ (k n : Nat) (effOwners : List Val),
      kVal = .nat k ∧ nVal = .nat n ∧
      n = effOwners.length ∧ k = countUniqueInSpec effOwners [] approvers ∧
      2 * k > n ∧
      (isBase = true → newOwners ≠ []) ∧
      (allowSoleClose = false → newOwners ≠ []) ∧
      ((enableFb = false ∨ enforceS73 = true) → (dedupSpec owners).length > 1 → k > 1) ∧
      (n > 1 → k > 1) ∧
      (enableFb = true →
        env.verifySealFn (Val.tagged "clock" (.nat nowTick)) nowSeal = true ∧
        0 < inactWin ∧ minWin ≤ inactWin) ∧
      (enableFb = false → effOwners = dedupSpec owners) :=
  w2_4_quorum_check_sound_loc env [] laneId owners approvers newOwners isBase allowSoleClose
    enableFb enforceS73 inactWin minWin nowTick nowSeal hPol hActNat fuel bytes kVal nVal fl bl hTaken

/-- Universal `W2-4` Red-Team Closure Theorem:
    1. `inactWin = 0` with `enableFb = true` can NEVER be `"taken"` for ANY owners/approvers/fuel/bytes!
    2. With `enforceS73 = true` on ANY multi-owner lane (`(dedupSpec owners).length > 1`),
       a single approver `[o1]` can NEVER be `"taken"` even with `enableFb = true` (closes 1-of-5 coup/close!). -/
theorem w2_4_blocks_inact_window_zero_and_s73_1_of_5 (env : EvalEnv) (laneId : String)
    (owners newOwners : List Val) (o1 : Val)
    (isBase allowSoleClose enableFb : Bool) (inactWin minWin nowTick : Nat) (nowSeal : String)
    (hActNat : enableFb = true → ∀ o ∈ dedupSpec owners, ∀ v,
      env.readView (Val.scopedKey laneId "meta" (Val.tagged "owner-last-active" o)) = some v → ∃ la, v = .nat la)
    (fuel bytes : Nat) :
    (env.readView (Val.scopedKey laneId "meta" (Val.tagged "gov-policy" .nil)) =
      some (.pair (.bool isBase) (.pair (.bool allowSoleClose) (.pair (.bool true)
        (.pair (.nat 0) (.pair (.nat minWin) (.bool true)))))) →
      (∀ o ∈ dedupSpec owners, ∀ v,
        env.readView (Val.scopedKey laneId "meta" (Val.tagged "owner-last-active" o)) = some v → ∃ la, v = .nat la) →
      ∀ approvers kVal nVal fl bl,
        eval fuel bytes env [("input", .pair (.str laneId) (.pair (Val.ofList owners) (.pair (Val.ofList approvers)
          (.pair (Val.ofList newOwners) (.pair (.nat nowTick) (.str nowSeal))))))]
          w2_4_quorum_check ≠ .ok (Val.tagged "taken" (.pair kVal nVal)) fl bl) ∧
    (env.readView (Val.scopedKey laneId "meta" (Val.tagged "gov-policy" .nil)) =
      some (.pair (.bool isBase) (.pair (.bool allowSoleClose) (.pair (.bool enableFb)
        (.pair (.nat inactWin) (.pair (.nat minWin) (.bool true)))))) →
      (dedupSpec owners).length > 1 →
      ∀ kVal nVal fl bl,
        eval fuel bytes env [("input", .pair (.str laneId) (.pair (Val.ofList owners) (.pair (Val.ofList [o1])
          (.pair (Val.ofList newOwners) (.pair (.nat nowTick) (.str nowSeal))))))]
          w2_4_quorum_check ≠ .ok (Val.tagged "taken" (.pair kVal nVal)) fl bl) := by
  constructor
  · intro hPol hAN approvers kVal nVal fl bl hTak
    rcases w2_4_quorum_check_sound env laneId owners approvers newOwners isBase allowSoleClose true true 0 minWin nowTick nowSeal hPol (fun _ => hAN) fuel bytes kVal nVal fl bl hTak with
      ⟨_, _, _, _, _, _, _, _, _, _, _, _, hFb, _⟩
    have := (hFb rfl).2.1; omega
  · intro hPol hMulti kVal nVal fl bl hTak
    rcases w2_4_quorum_check_sound env laneId owners [o1] newOwners isBase allowSoleClose enableFb true inactWin minWin nowTick nowSeal hPol hActNat fuel bytes kVal nVal fl bl hTak with
      ⟨k, _, effOwners, _, _, _, hkEq, _, _, _, hS73, _, _, _⟩
    have hkGt1 : k > 1 := hS73 (Or.inr rfl) hMulti
    have hkLe1 : k ≤ 1 := by rw [hkEq]; exact countUniqueInSpec_le_length effOwners [] [o1]
    omega

/-- Explicit 2-of-5 coup AND 2-of-5 puppet stuffing refusal (`∀ newOwners`, all fuels/bytes)! -/
theorem w2_4_blocks_2_of_5_coup_and_puppet_stuffing (env : EvalEnv) (laneId : String)
    (isBase allowSoleClose : Bool) (inactWin minWin nowTick : Nat) (nowSeal : String)
    (hPol : env.readView (Val.scopedKey laneId "meta" (Val.tagged "gov-policy" .nil)) =
      some (.pair (.bool isBase) (.pair (.bool allowSoleClose) (.pair (.bool false)
        (.pair (.nat inactWin) (.pair (.nat minWin) (.bool true)))))))
    (newOwners : List Val) (fuel bytes : Nat) (kVal nVal : Val) (fl bl : Nat) :
    eval fuel bytes env [("input",
      .pair (.str laneId) (.pair (Val.ofStrList ["o1", "o2", "o3", "o4", "o5"])
        (.pair (Val.ofStrList ["o1", "o2"]) (.pair (Val.ofList newOwners) (.pair (.nat nowTick) (.str nowSeal))))))]
      w2_4_quorum_check ≠ .ok (Val.tagged "taken" (.pair kVal nVal)) fl bl := by
  intro hTak
  rcases w2_4_quorum_check_sound env laneId [.str "o1", .str "o2", .str "o3", .str "o4", .str "o5"]
    [.str "o1", .str "o2"] newOwners isBase allowSoleClose false true inactWin minWin nowTick nowSeal
    hPol (fun h => by cases h) fuel bytes kVal nVal fl bl hTak with
    ⟨k, n, effOwners, _, _, hnEq, hkEq, hmaj, _, _, _, _, _, hEff⟩
  have heff : effOwners = dedupSpec [.str "o1", .str "o2", .str "o3", .str "o4", .str "o5"] := hEff rfl
  subst heff
  have hn5 : n = 5 := by rw [hnEq]; rfl
  have hk2 : k = 2 := by rw [hkEq]; rfl
  omega

/-- Helper: `eMapSnd` evaluates `(permUuid . principalId)` pairs to `List principalId`. -/
theorem eMapSnd_eval {env : EvalEnv} {loc : Locals} {xsE : Expr} {ps : List (Val × Val)}
    (hxs : EvalTo env loc xsE (ofAssocList ps)) :
    EvalTo env loc (eMapSnd xsE) (Val.ofList (ps.map Prod.snd)) := by
  let stepBody : Expr :=
    .ifE (.eq (.fst (.var "_ms_st")) eNil)
      (eDone (.snd (.var "_ms_st")))
      (eCont (.pair (.snd (.fst (.var "_ms_st")))
                    (.pair (.snd (.fst (.fst (.var "_ms_st")))) (.snd (.var "_ms_st")))))
  suffices hloop : ∀ (rem : List (Val × Val)) (acc : List Val),
      LoopTo env loc "_ms_st" stepBody
        (.pair (ofAssocList rem) (Val.ofList acc))
        (Val.ofList ((rem.map Prod.snd).reverse ++ acc)) by
    have hkl := hloop ps []
    rw [List.append_nil] at hkl
    have hkrev := EvalTo.eRev (EvalTo.loop (EvalTo.pair hxs (EvalTo.lit env loc .nil)) hkl)
    rw [List.reverse_reverse] at hkrev
    exact hkrev
  intro rem
  induction rem with
  | nil =>
    intro acc
    let locC := ("_ms_st", Val.pair .nil (Val.ofList acc)) :: loc
    simp only [List.map_nil, List.reverse_nil, List.nil_append]
    exact LoopTo.done (EvalTo.ifE_true
      (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := locC) (x := "_ms_st") (v := .pair .nil (Val.ofList acc)) rfl)) (EvalTo.lit env locC .nil))
      (EvalTo.pair (EvalTo.lit env locC (.bool false)) (EvalTo.snd (EvalTo.var (env := env) (loc := locC) (x := "_ms_st") (v := .pair .nil (Val.ofList acc)) rfl))))
  | cons kv rest ih =>
    intro acc
    let stVal := Val.pair (Val.pair (Val.pair kv.1 kv.2) (ofAssocList rest)) (Val.ofList acc)
    let locC := ("_ms_st", stVal) :: loc
    have hne : (Val.pair (Val.pair kv.1 kv.2) (ofAssocList rest) == .nil) = false := rfl
    have hc : EvalTo env locC (.eq (.fst (.var "_ms_st")) eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := locC) (x := "_ms_st") rfl)) (EvalTo.lit env locC .nil)
      rw [hne] at h; exact h
    have hnext := EvalTo.pair (EvalTo.lit env locC (.bool true))
      (EvalTo.pair (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := locC) (x := "_ms_st") rfl)))
        (EvalTo.pair (EvalTo.snd (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := locC) (x := "_ms_st") rfl))))
                     (EvalTo.snd (EvalTo.var (env := env) (loc := locC) (x := "_ms_st") rfl))))
    have hkr := ih (kv.2 :: acc)
    have hrev : (rest.map Prod.snd).reverse ++ (kv.2 :: acc) = ((kv :: rest).map Prod.snd).reverse ++ acc := by simp
    rw [hrev] at hkr
    exact LoopTo.cont (EvalTo.ifE_false hc hnext) hkr

/-- Universal W2.4(c) HARDENED Principal-Projected Quorum Soundness (BOTH
    `enableFb = false` and `enableFb = true`, ALL `enforceS73 : Bool`!). -/
theorem w2_4_principal_quorum_sound (env : EvalEnv)
    (laneId : String) (owners approvers newOwners : List (Val × Val))
    (isBase allowSoleClose enableFb enforceS73 : Bool)
    (inactWin minWin nowTick : Nat) (nowSeal : String)
    (hPol : env.readView (Val.scopedKey laneId "meta" (Val.tagged "gov-policy" .nil)) =
      some (.pair (.bool isBase) (.pair (.bool allowSoleClose) (.pair (.bool enableFb)
        (.pair (.nat inactWin) (.pair (.nat minWin) (.bool enforceS73)))))))
    (hActNat : enableFb = true → ∀ o ∈ dedupSpec (owners.map Prod.snd), ∀ v,
      env.readView (Val.scopedKey laneId "meta" (Val.tagged "owner-last-active" o)) = some v → ∃ la, v = .nat la)
    (fuel bytes : Nat) (kVal nVal : Val) (fl bl : Nat)
    (hTaken : eval fuel bytes env
      [("input", .pair (.str laneId) (.pair (ofAssocList owners) (.pair (ofAssocList approvers)
        (.pair (ofAssocList newOwners) (.pair (.nat nowTick) (.str nowSeal))))))]
      w2_4_quorum_check_by_principal = .ok (Val.tagged "taken" (.pair kVal nVal)) fl bl) :
    ∃ (k n : Nat) (effOwners : List Val),
      kVal = .nat k ∧ nVal = .nat n ∧
      n = effOwners.length ∧
      k = countUniqueInSpec effOwners [] (approvers.map Prod.snd) ∧
      2 * k > n ∧
      (isBase = true → newOwners ≠ []) ∧
      (allowSoleClose = false → newOwners ≠ []) ∧
      ((enableFb = false ∨ enforceS73 = true) → (dedupSpec (owners.map Prod.snd)).length > 1 → k > 1) ∧
      (n > 1 → k > 1) ∧
      (enableFb = true →
        env.verifySealFn (Val.tagged "clock" (.nat nowTick)) nowSeal = true ∧
        0 < inactWin ∧ minWin ≤ inactWin) ∧
      (enableFb = false → effOwners = dedupSpec (owners.map Prod.snd)) := by
  let tail := Val.pair (.nat nowTick) (.str nowSeal)
  let inp := Val.pair (.str laneId) (.pair (ofAssocList owners) (.pair (ofAssocList approvers) (.pair (ofAssocList newOwners) tail)))
  let l0 : Locals := [("input", inp)]
  let l1 := ("laneId", .str laneId) :: l0
  have ho := eMapSnd_eval (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
  let l2 := ("ownersP", Val.ofList (owners.map Prod.snd)) :: l1
  have ha := eMapSnd_eval (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
  let l3 := ("approversP", Val.ofList (approvers.map Prod.snd)) :: l2
  have hn := eMapSnd_eval (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl)))))
  let l4 := ("newOwnersP", Val.ofList (newOwners.map Prod.snd)) :: l3
  let l5 := ("clockTail", tail) :: l4
  let inpP := Val.pair (.str laneId) (.pair (Val.ofList (owners.map Prod.snd)) (.pair (Val.ofList (approvers.map Prod.snd)) (.pair (Val.ofList (newOwners.map Prod.snd)) tail)))
  have letStep : ∀ {loc : Locals} {x : String} {rhs body : Expr} {v1 out : Val} {f b fl' bl' : Nat},
      EvalTo env loc rhs v1 →
      eval f b env loc (.letE x rhs body) = .ok out fl' bl' →
      ∃ fl'' bl'', eval f b env ((x, v1) :: loc) body = .ok out fl'' bl'' := by
    intro loc x rhs body v1 out f b fl' bl' hr hOk
    rcases hr with ⟨kf, kb, hst⟩
    have h1 := StepsTo.single (env := env) (c1 := .eval (.letE x rhs body) loc []) (c2 := .eval rhs loc [.letBody x body loc]) rfl
    have h2 := StepsTo.single (env := env) (c1 := .ret v1 [.letBody x body loc]) (c2 := .eval body ((x, v1) :: loc) []) rfl
    have htotEx : ∃ df db, StepsTo env df db (.eval (.letE x rhs body) loc []) (.eval body ((x, v1) :: loc) []) :=
      ⟨_, _, (h1.trans (hst [.letBody x body loc])).trans h2⟩
    rcases htotEx with ⟨df, db, htot⟩
    have hMono := eval_fuel_mono f b env loc (.letE x rhs body) hOk df db
    rw [Nat.add_comm f df, Nat.add_comm b db] at hMono
    unfold eval at hMono
    rw [htot.to_run f b] at hMono
    exact ⟨_, _, hMono⟩
  rcases letStep (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl)) hTaken with ⟨fl1, bl1, h1⟩
  rcases letStep ho h1 with ⟨fl2, bl2, h2⟩
  rcases letStep ha h2 with ⟨fl3, bl3, h3⟩
  rcases letStep hn h3 with ⟨fl4, bl4, h4⟩
  rcases letStep (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl))))) h4 with ⟨fl5, bl5, h5⟩
  have h6e := EvalTo.pair (EvalTo.var (env := env) (loc := l5) (x := "laneId") rfl)
    (EvalTo.pair (EvalTo.var (env := env) (loc := l5) (x := "ownersP") rfl)
      (EvalTo.pair (EvalTo.var (env := env) (loc := l5) (x := "approversP") rfl)
        (EvalTo.pair (EvalTo.var (env := env) (loc := l5) (x := "newOwnersP") rfl)
                     (EvalTo.var (env := env) (loc := l5) (x := "clockTail") rfl))))
  rcases letStep h6e h5 with ⟨fl6, bl6, h6⟩
  rcases w2_4_quorum_check_sound_loc env l5 laneId (owners.map Prod.snd) (approvers.map Prod.snd) (newOwners.map Prod.snd)
    isBase allowSoleClose enableFb enforceS73 inactWin minWin nowTick nowSeal hPol hActNat fuel bytes kVal nVal fl6 bl6 h6 with
    ⟨k, n, effOwners, hkV, hnV, hnE, hkE, hmaj, hBase, hAllow, hS73, hn1, hFb, hEff⟩
  exact ⟨k, n, effOwners, hkV, hnV, hnE, hkE, hmaj,
    fun hb hnil => hBase hb (by simp [hnil]),
    fun ha hnil => hAllow ha (by simp [hnil]),
    hS73, hn1, hFb, hEff⟩

/-- Explicit Sybil UUID Blocking Theorem: 1 principal (`"alice"`) holding 3 UUIDs
    (`u1, u2, u3`) against Bob (`u4`) & Carol (`u5`) can NEVER be `"taken"` under
    `w2_4_quorum_check_by_principal` (for ANY `enableFb`, when `enforceS73 = true`!). -/
theorem w2_4_principal_quorum_blocks_sybil_uuids (env : EvalEnv) (laneId : String)
    (isBase allowSoleClose enableFb : Bool) (inactWin minWin nowTick : Nat) (nowSeal : String)
    (hPol : env.readView (Val.scopedKey laneId "meta" (Val.tagged "gov-policy" .nil)) =
      some (.pair (.bool isBase) (.pair (.bool allowSoleClose) (.pair (.bool enableFb)
        (.pair (.nat inactWin) (.pair (.nat minWin) (.bool true)))))))
    (hActNat : enableFb = true → ∀ o ∈ dedupSpec [.str "alice", .str "alice", .str "alice", .str "bob", .str "carol"], ∀ v,
      env.readView (Val.scopedKey laneId "meta" (Val.tagged "owner-last-active" o)) = some v → ∃ la, v = .nat la)
    (newOwners : List (Val × Val)) (fuel bytes : Nat) (kVal nVal : Val) (fl bl : Nat) :
    eval fuel bytes env
      [("input", .pair (.str laneId) (.pair
        (ofAssocList [(.str "u1", .str "alice"), (.str "u2", .str "alice"), (.str "u3", .str "alice"),
                      (.str "u4", .str "bob"), (.str "u5", .str "carol")])
        (.pair (ofAssocList [(.str "u1", .str "alice"), (.str "u2", .str "alice"), (.str "u3", .str "alice")])
        (.pair (ofAssocList newOwners) (.pair (.nat nowTick) (.str nowSeal))))))]
      w2_4_quorum_check_by_principal ≠ .ok (Val.tagged "taken" (.pair kVal nVal)) fl bl := by
  intro hTak
  rcases w2_4_principal_quorum_sound env laneId
    [(.str "u1", .str "alice"), (.str "u2", .str "alice"), (.str "u3", .str "alice"),
     (.str "u4", .str "bob"), (.str "u5", .str "carol")]
    [(.str "u1", .str "alice"), (.str "u2", .str "alice"), (.str "u3", .str "alice")]
    newOwners isBase allowSoleClose enableFb true inactWin minWin nowTick nowSeal hPol hActNat fuel bytes kVal nVal fl bl hTak with
    ⟨k, n, effOwners, _, _, _, hkEq, _, _, _, hS73, _, _, _⟩
  have hMulti : (dedupSpec (([(.str "u1", .str "alice"), (.str "u2", .str "alice"), (.str "u3", .str "alice"),
    (.str "u4", .str "bob"), (.str "u5", .str "carol")] : List (Val × Val)).map Prod.snd)).length > 1 := by decide
  have hkGt1 : k > 1 := hS73 (Or.inr rfl) hMulti
  have hkLe1 : countUniqueInSpec effOwners [] [.str "alice", .str "alice", .str "alice"] ≤ 1 := by
    simp only [countUniqueInSpec, valListMem, beq_self_eq_true]
    cases valListMem (.str "alice") effOwners <;> simp
  rw [hkEq] at hkGt1
  change countUniqueInSpec effOwners [] [.str "alice", .str "alice", .str "alice"] > 1 at hkGt1
  omega

set_option maxRecDepth 65536 in
/-- Single-witness Sybil UUID counterexample on raw `(uuid, principal)` pairs. -/
theorem w2_4_sybil_uuid_counterexample_on_raw_pairs :
    let owners := ofAssocList [(.str "u1", .str "alice"), (.str "u2", .str "alice"), (.str "u3", .str "alice"),
                               (.str "u4", .str "bob"), (.str "u5", .str "carol")]
    let approvers := ofAssocList [(.str "u1", .str "alice"), (.str "u2", .str "alice"), (.str "u3", .str "alice")]
    let pol := Val.pair (.bool false) (.pair (.bool true) (.pair (.bool false) (.pair (.nat 100) (.pair (.nat 10) (.bool true)))))
    let env := EvalEnv.fromAssoc [(Val.scopedKey "lane1" "meta" (Val.tagged "gov-policy" .nil), pol)]
    (∃ fl bl, eval 50000 50000 env
      [("input", .pair (.str "lane1") (.pair owners (.pair approvers (.pair approvers (.pair (.nat 10) (.str ""))))))]
      w2_4_quorum_check = .ok (Val.tagged "taken" (.pair (.nat 3) (.nat 5))) fl bl) ∧
    (∃ fl bl, eval 50000 50000 env
      [("input", .pair (.str "lane1") (.pair owners (.pair approvers (.pair approvers (.pair (.nat 10) (.str ""))))))]
      w2_4_quorum_check_by_principal = .ok (Val.tagged "refused" (.str "single-owner-cannot-override-multi")) fl bl) :=
  ⟨⟨_, _, rfl⟩, ⟨_, _, rfl⟩⟩

/-- Constructive (ZERO `Classical.choice`!) Universal Quorum Intersection Theorem:
    Any two strict-majority subsets `Q1, Q2 ⊆ U` MUST share at least one common owner! -/
theorem w2_4_quorum_intersection {α : Type} [DecidableEq α]
    (U Q1 Q2 : List α)
    (hNodup1 : Q1.Nodup) (hNodup2 : Q2.Nodup)
    (hSub1 : ∀ x ∈ Q1, x ∈ U) (hSub2 : ∀ x ∈ Q2, x ∈ U)
    (hMaj1 : 2 * Q1.length > U.length) (hMaj2 : 2 * Q2.length > U.length) :
    ∃ o, o ∈ Q1 ∧ o ∈ Q2 := by
  have hlen : ∀ (A B : List α), A.Nodup → (∀ x ∈ A, x ∈ B) → A.length ≤ B.length := by
    intro A
    induction A with
    | nil => intro _ _ _; exact Nat.zero_le _
    | cons a as ih =>
      intro B hnd hsub
      have ⟨hnot, hnd'⟩ := List.nodup_cons.mp hnd
      have haB : a ∈ B := hsub a List.mem_cons_self
      have hsub' : ∀ x ∈ as, x ∈ B.erase a := by
        intro x hx
        have hne : x ≠ a := fun heq => hnot (heq ▸ hx)
        exact (List.mem_erase_of_ne hne).mpr (hsub x (List.mem_cons_of_mem a hx))
      have hle := ih (B.erase a) hnd' hsub'
      have herase : (B.erase a).length + 1 = B.length := by
        have h := List.length_erase_of_mem haB
        have hpos : 0 < B.length := List.length_pos_of_mem haB
        omega
      simp only [List.length_cons]; omega
  cases hfind : Q1.find? (fun x => decide (x ∈ Q2)) with
  | some o =>
    have hmem1 : o ∈ Q1 := List.mem_of_find?_eq_some hfind
    have hmem2 : o ∈ Q2 := by simpa using List.find?_some hfind
    exact ⟨o, hmem1, hmem2⟩
  | none =>
    have hdisj : ∀ x ∈ Q1, x ∉ Q2 := by
      intro x hx1 hx2
      have hf := List.find?_eq_none.mp hfind x hx1
      exact hf (decide_eq_true hx2)
    have hndApp : (Q1 ++ Q2).Nodup :=
      List.nodup_append.mpr ⟨hNodup1, hNodup2, fun a ha b hb heq => hdisj a ha (heq ▸ hb)⟩
    have hsubApp : ∀ x ∈ Q1 ++ Q2, x ∈ U := fun x hx =>
      match List.mem_append.mp hx with
      | Or.inl h1 => hSub1 x h1
      | Or.inr h2 => hSub2 x h2
    have hle := hlen (Q1 ++ Q2) U hndApp hsubApp
    simp only [List.length_append] at hle
    omega

end Waist2
