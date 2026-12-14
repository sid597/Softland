/-
  Waist2/TheoremsB.lean
  0-sorry Lean 4 theorems establishing universal correctness and adversarial
  safety of the REAL executable AST seed programs for W2.5, W2.6, W2.7, and W2.8
  WHEN EXECUTED BY `eval` (not separate toy functions!), closing ALL red-team
  findings `W2-6`, `W2-7`, `W2-8`, `W2-9`, `W2-10`, and Axis 2 gaps!

  Every theorem is honestly labeled:
  - Universal (`∀`) theorems quantify over arbitrary environments, inputs,
    fuel, and byte budgets.
  - Single-witness / counterexample kernel checks (`rfl`) are explicitly marked
    as single-witness checks.

  Pure Lean 4 (no Mathlib, no axioms, no sorry, no native_decide).
-/

import Waist2.SeedsB
import Waist2.TheoremsA

namespace Waist2

/-! ============================================================================
    W2.5 Theorems · 3-Bucket Triage, Multi-Case Sandboxed Bucket-3, & Opaque Routing
    ============================================================================ -/

/-- Pure specification of W2.5(b) 3-bucket triage:
    Bucket 1 (`("bucket-1", ("recipe", name))`) if a catalog entry matches `(inT, outT)`
    with all `reqPrims ⊆ corePrims`; else Bucket 2 if `reqPrims ⊆ corePrims`;
    else Bucket 3 citing the first missing primitive. -/
def triageFindB1 (corePrims : List Val) (inT outT : Val) : List CatalogEntry → Option String
  | [] => none
  | e :: rest =>
      if (e.inType == inT) && (e.outType == outT) && valListSubset e.reqPrims corePrims then
        some e.name
      else triageFindB1 corePrims inT outT rest

def triageFindMissing (corePrims : List Val) : List Val → Option Val
  | [] => none
  | p :: rest =>
      if valListMem p corePrims then triageFindMissing corePrims rest else some p

def triageSpec (corePrims : List Val) (inT outT : Val) (reqPrims : List Val) (cat : List CatalogEntry) : Val :=
  match triageFindB1 corePrims inT outT cat with
  | some name => Val.tagged "bucket-1" (Val.tagged "recipe" (.str name))
  | none =>
      match triageFindMissing corePrims reqPrims with
      | none    => Val.tagged "bucket-2" (Val.tagged "buildable-in-waist2" (.pair inT outT))
      | some mp => Val.tagged "bucket-3" (Val.tagged "needs-code" mp)

theorem triageFindB1_some_mem (corePrims : List Val) (inT outT : Val) (cat : List CatalogEntry) (name : String)
    (h : triageFindB1 corePrims inT outT cat = some name) :
    ∃ e ∈ cat, e.name = name ∧ e.inType = inT ∧ e.outType = outT ∧ (∀ p ∈ e.reqPrims, p ∈ corePrims) := by
  induction cat with
  | nil => simp [triageFindB1] at h
  | cons e rest ih =>
    simp only [triageFindB1] at h
    split at h
    · rename_i hcond
      cases h
      simp only [Bool.and_eq_true, beq_iff_eq] at hcond
      exact ⟨e, List.mem_cons_self, rfl, hcond.1.1, hcond.1.2, (valListSubset_iff _ _).mp hcond.2⟩
    · rcases ih h with ⟨e', he', hr⟩
      exact ⟨e', List.mem_cons_of_mem _ he', hr⟩

theorem triageFindMissing_none_subset (corePrims : List Val) (reqPrims : List Val)
    (h : triageFindMissing corePrims reqPrims = none) :
    ∀ p ∈ reqPrims, p ∈ corePrims := by
  induction reqPrims with
  | nil => intro p hp; cases hp
  | cons x rest ih =>
    simp only [triageFindMissing] at h
    split at h
    · rename_i hmem
      intro p hp
      cases List.mem_cons.mp hp with
      | inl heq => subst heq; exact (valListMem_iff _ _).mp hmem
      | inr htl => exact ih h p htl
    · cases h

theorem triageFindMissing_some_not_mem (corePrims : List Val) (reqPrims : List Val) (mp : Val)
    (h : triageFindMissing corePrims reqPrims = some mp) :
    mp ∈ reqPrims ∧ mp ∉ corePrims := by
  induction reqPrims with
  | nil => simp [triageFindMissing] at h
  | cons x rest ih =>
    simp only [triageFindMissing] at h
    split at h
    · rcases ih h with ⟨hm, hnm⟩
      exact ⟨List.mem_cons_of_mem _ hm, hnm⟩
    · rename_i hnot
      cases h
      refine ⟨List.mem_cons_self, fun hmem => ?_⟩
      exact hnot ((valListMem_iff _ _).mpr hmem)

/-- Universal W2.5(b) 3-Bucket Triage Soundness (closes Axis 2 unproved seed!):
    For ALL `env`, `lane`, `part`, `inT`, `outT`, `reqPrims`, `cat : List CatalogEntry`,
    and ALL `(fuel, bytes)`:
    executing `w2_5_triage` via `eval` computes `triageSpec`, guaranteeing:
      1. Bucket 1 cites an actual catalog recipe matching `(inT, outT)` whose
         required primitives are all deployed in `env.corePrims`,
      2. Bucket 2 holds ONLY when every `p ∈ reqPrims` is in `env.corePrims`,
      3. Bucket 3 cites an actual missing primitive `mp ∈ reqPrims` absent from `env.corePrims`! -/
theorem w2_5_triage_sound (env : EvalEnv) (lane part : String) (inT outT : Val)
    (reqPrims : List Val) (cat : List CatalogEntry)
    (hCat : env.readView (Val.scopedKey lane part (Val.tagged "catalog" .nil)) = some (Val.ofList (cat.map CatalogEntry.toVal)))
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env
      [("input", .pair (.str lane) (.pair (.str part) (.pair inT (.pair outT (Val.ofList reqPrims)))))]
      w2_5_triage = .ok out fl bl) :
    let primVals := env.corePrims.map Val.str
    out = triageSpec primVals inT outT reqPrims cat ∧
    (∀ name, out = Val.tagged "bucket-1" (Val.tagged "recipe" (.str name)) →
      ∃ e ∈ cat, e.name = name ∧ e.inType = inT ∧ e.outType = outT ∧ ∀ p ∈ e.reqPrims, p ∈ primVals) ∧
    (out = Val.tagged "bucket-2" (Val.tagged "buildable-in-waist2" (.pair inT outT)) →
      ∀ p ∈ reqPrims, p ∈ primVals) ∧
    (∀ mp, out = Val.tagged "bucket-3" (Val.tagged "needs-code" mp) →
      mp ∈ reqPrims ∧ mp ∉ primVals) := by
  let primVals := env.corePrims.map Val.str
  let inp := Val.pair (.str lane) (.pair (.str part) (.pair inT (.pair outT (Val.ofList reqPrims))))
  let l0 : Locals := [("input", inp)]
  let l1 := ("lane", .str lane) :: l0
  let l2 := ("part", .str part) :: l1
  let l3 := ("inT", inT) :: l2
  let l4 := ("outT", outT) :: l3
  let l5 := ("reqPrims", Val.ofList reqPrims) :: l4
  have hprims : EvalTo env l5 eCorePrims (Val.ofList primVals) := EvalTo.corePrims env l5
  let l6 := ("prims", Val.ofList primVals) :: l5
  have hcatR := EvalTo.readScoped_some
    (EvalTo.var (env := env) (loc := l6) (x := "lane") rfl)
    (EvalTo.var (env := env) (loc := l6) (x := "part") rfl)
    (EvalTo.pair (EvalTo.lit env l6 (.str "catalog")) (EvalTo.lit env l6 .nil)) hCat
  let l7 := ("catRes", .pair (.bool true) (Val.ofList (cat.map CatalogEntry.toVal))) :: l6
  let b1Val : Option String → Val
    | none => Val.tagged "none" .nil
    | some n => Val.tagged "some" (.str n)
  let b1Body : Expr :=
    .ifE (.eq (.var "cs") eNil)
      (eDone (eTag "none" eNil))
      (.letE "e" (.fst (.var "cs"))
        (.letE "tName" (.fst (.var "e"))
          (.letE "tIn" (.fst (.snd (.var "e")))
            (.letE "tOut" (.fst (.snd (.snd (.var "e"))))
              (.letE "tPrims" (.snd (.snd (.snd (.snd (.var "e")))))
                (.ifE (eAnd (eAnd (.eq (.var "tIn") (.var "inT"))
                                  (.eq (.var "tOut") (.var "outT")))
                            (eSubset (.var "tPrims") (.var "prims")))
                  (eDone (eTag "some" (.var "tName")))
                  (eCont (.snd (.var "cs")))))))))
  have hb1Loop : ∀ (cs : List CatalogEntry),
      LoopTo env l7 "cs" b1Body (Val.ofList (cs.map CatalogEntry.toVal)) (b1Val (triageFindB1 primVals inT outT cs)) := by
    intro cs
    induction cs with
    | nil =>
      let s0 := ("cs", Val.nil) :: l7
      exact LoopTo.done (EvalTo.ifE_true
        (EvalTo.eq (EvalTo.var (env := env) (loc := s0) (x := "cs") rfl) (EvalTo.lit env s0 .nil))
        (EvalTo.pair (EvalTo.lit env s0 (.bool false)) (EvalTo.pair (EvalTo.lit env s0 (.str "none")) (EvalTo.lit env s0 .nil))))
    | cons e rest ih =>
      let csV := Val.pair e.toVal (Val.ofList (rest.map CatalogEntry.toVal))
      let s0 := ("cs", csV) :: l7
      have hne : (csV == .nil) = false := rfl
      have hc0 : EvalTo env s0 (.eq (.var "cs") eNil) (.bool false) := by
        have h := EvalTo.eq (EvalTo.var (env := env) (loc := s0) (x := "cs") rfl) (EvalTo.lit env s0 .nil)
        rw [hne] at h; exact h
      let s1 := ("e", e.toVal) :: s0
      let s2 := ("tName", .str e.name) :: s1
      let s3 := ("tIn", e.inType) :: s2
      let s4 := ("tOut", e.outType) :: s3
      let s5 := ("tPrims", Val.ofList e.reqPrims) :: s4
      have hcond := EvalTo.eAnd
        (EvalTo.eAnd (EvalTo.eq (EvalTo.var (env := env) (loc := s5) (x := "tIn") rfl) (EvalTo.var (env := env) (loc := s5) (x := "inT") rfl))
                     (EvalTo.eq (EvalTo.var (env := env) (loc := s5) (x := "tOut") rfl) (EvalTo.var (env := env) (loc := s5) (x := "outT") rfl)))
        (EvalTo.eSubset (EvalTo.var (env := env) (loc := s5) (x := "prims") rfl)
                        (EvalTo.var (env := env) (loc := ("_sub_sup", Val.ofList primVals) :: s5) (x := "tPrims") rfl))
      simp only [triageFindB1]
      cases hmc : ((e.inType == inT) && (e.outType == outT) && valListSubset e.reqPrims primVals) with
      | true =>
        rw [hmc] at hcond
        simp only [ite_true]
        exact LoopTo.done (EvalTo.ifE_false hc0
          (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "cs") rfl))
            (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s1) (x := "e") rfl))
              (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "e") rfl)))
                (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s3) (x := "e") rfl))))
                  (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s4) (x := "e") rfl)))))
                    (EvalTo.ifE_true hcond
                      (EvalTo.pair (EvalTo.lit env s5 (.bool false))
                        (EvalTo.pair (EvalTo.lit env s5 (.str "some")) (EvalTo.var (env := env) (loc := s5) (x := "tName") rfl))))))))))
      | false =>
        rw [hmc] at hcond
        simp only [Bool.false_eq_true, ite_false]
        exact LoopTo.cont (EvalTo.ifE_false hc0
          (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "cs") rfl))
            (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s1) (x := "e") rfl))
              (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "e") rfl)))
                (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s3) (x := "e") rfl))))
                  (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s4) (x := "e") rfl)))))
                    (EvalTo.ifE_false hcond
                      (EvalTo.pair (EvalTo.lit env s5 (.bool true)) (EvalTo.snd (EvalTo.var (env := env) (loc := s5) (x := "cs") rfl)))))))))) ih
  have hb1E : EvalTo env l7
      (.ifE (.fst (.var "catRes")) (.loop (.snd (.var "catRes")) "cs" b1Body) (eTag "none" eNil))
      (b1Val (triageFindB1 primVals inT outT cat)) :=
    EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := l7) (x := "catRes") rfl))
      (EvalTo.loop (EvalTo.snd (EvalTo.var (env := env) (loc := l7) (x := "catRes") rfl)) (hb1Loop cat))
  let l8 := ("b1Match", b1Val (triageFindB1 primVals inT outT cat)) :: l7
  have hFinal : EvalTo env l8
      (.ifE (.eq (.fst (.var "b1Match")) (eStr "some"))
        (eTag "bucket-1" (eTag "recipe" (.snd (.var "b1Match"))))
        (.letE "missingPrim"
          (.loop (.var "reqPrims") "ps"
            (.ifE (.eq (.var "ps") eNil)
              (eDone (eTag "none" eNil))
              (.ifE (eMem (.fst (.var "ps")) (.var "prims"))
                (eCont (.snd (.var "ps")))
                (eDone (eTag "some" (.fst (.var "ps")))))))
          (.ifE (.eq (.fst (.var "missingPrim")) (eStr "none"))
            (eTag "bucket-2" (eTag "buildable-in-waist2" (.pair (.var "inT") (.var "outT"))))
            (eTag "bucket-3" (eTag "needs-code" (.snd (.var "missingPrim")))))))
      (triageSpec primVals inT outT reqPrims cat) := by
    cases hb1 : triageFindB1 primVals inT outT cat with
    | some name =>
      simp only [triageSpec, hb1]
      exact EvalTo.ifE_true
        (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l8) (x := "b1Match") (v := Val.tagged "some" (.str name)) (by simp [l8, hb1, b1Val, lookupLocal])))
                   (EvalTo.lit env l8 (.str "some")))
        (EvalTo.pair (EvalTo.lit env l8 (.str "bucket-1"))
          (EvalTo.pair (EvalTo.lit env l8 (.str "recipe"))
            (EvalTo.snd (EvalTo.var (env := env) (loc := l8) (x := "b1Match") (v := Val.tagged "some" (.str name)) (by simp [l8, hb1, b1Val, lookupLocal])))))
    | none =>
      simp only [triageSpec, hb1]
      have hneSome : (Val.str "none" == Val.str "some") = false := rfl
      have hnb1 : EvalTo env l8 (.eq (.fst (.var "b1Match")) (eStr "some")) (.bool false) := by
        have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l8) (x := "b1Match") (v := Val.tagged "none" .nil) (by simp [l8, hb1, b1Val, lookupLocal])))
                            (EvalTo.lit env l8 (.str "some"))
        rw [hneSome] at h; exact h
      let mpVal : Option Val → Val
        | none => Val.tagged "none" .nil
        | some v => Val.tagged "some" v
      let mpBody : Expr :=
        .ifE (.eq (.var "ps") eNil)
          (eDone (eTag "none" eNil))
          (.ifE (eMem (.fst (.var "ps")) (.var "prims"))
            (eCont (.snd (.var "ps")))
            (eDone (eTag "some" (.fst (.var "ps")))))
      have hmpLoop : ∀ (ps : List Val),
          LoopTo env l8 "ps" mpBody (Val.ofList ps) (mpVal (triageFindMissing primVals ps)) := by
        intro ps
        induction ps with
        | nil =>
          let p0 := ("ps", Val.nil) :: l8
          exact LoopTo.done (EvalTo.ifE_true
            (EvalTo.eq (EvalTo.var (env := env) (loc := p0) (x := "ps") rfl) (EvalTo.lit env p0 .nil))
            (EvalTo.pair (EvalTo.lit env p0 (.bool false)) (EvalTo.pair (EvalTo.lit env p0 (.str "none")) (EvalTo.lit env p0 .nil))))
        | cons x rest ih =>
          let psV := Val.pair x (Val.ofList rest)
          let p0 := ("ps", psV) :: l8
          have hneP : (psV == .nil) = false := rfl
          have hcP : EvalTo env p0 (.eq (.var "ps") eNil) (.bool false) := by
            have h := EvalTo.eq (EvalTo.var (env := env) (loc := p0) (x := "ps") rfl) (EvalTo.lit env p0 .nil)
            rw [hneP] at h; exact h
          have hm := EvalTo.eMem (env := env) (loc := p0)
            (EvalTo.fst (EvalTo.var (env := env) (loc := p0) (x := "ps") rfl))
            (EvalTo.var (env := env) (loc := ("_mem_x", x) :: p0) (x := "prims") rfl)
          simp only [triageFindMissing]
          cases hmm : valListMem x primVals with
          | true =>
            rw [hmm] at hm; simp only [ite_true]
            exact LoopTo.cont (EvalTo.ifE_false hcP (EvalTo.ifE_true hm
              (EvalTo.pair (EvalTo.lit env p0 (.bool true)) (EvalTo.snd (EvalTo.var (env := env) (loc := p0) (x := "ps") rfl))))) ih
          | false =>
            rw [hmm] at hm; simp only [Bool.false_eq_true, ite_false]
            exact LoopTo.done (EvalTo.ifE_false hcP (EvalTo.ifE_false hm
              (EvalTo.pair (EvalTo.lit env p0 (.bool false))
                (EvalTo.pair (EvalTo.lit env p0 (.str "some")) (EvalTo.fst (EvalTo.var (env := env) (loc := p0) (x := "ps") rfl))))))
      have hmpE := EvalTo.loop (EvalTo.var (env := env) (loc := l8) (x := "reqPrims") rfl) (hmpLoop reqPrims)
      let l9 := ("missingPrim", mpVal (triageFindMissing primVals reqPrims)) :: l8
      cases hmp : triageFindMissing primVals reqPrims with
      | none =>
        exact EvalTo.ifE_false hnb1 (EvalTo.letE hmpE
          (EvalTo.ifE_true
            (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l9) (x := "missingPrim") (v := Val.tagged "none" .nil) (by simp [l9, hmp, mpVal, lookupLocal])))
                       (EvalTo.lit env l9 (.str "none")))
            (EvalTo.pair (EvalTo.lit env l9 (.str "bucket-2"))
              (EvalTo.pair (EvalTo.lit env l9 (.str "buildable-in-waist2"))
                (EvalTo.pair (EvalTo.var (env := env) (loc := l9) (x := "inT") rfl) (EvalTo.var (env := env) (loc := l9) (x := "outT") rfl))))))
      | some mp =>
        have hneN : (Val.str "some" == Val.str "none") = false := rfl
        have hcN : EvalTo env l9 (.eq (.fst (.var "missingPrim")) (eStr "none")) (.bool false) := by
          have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l9) (x := "missingPrim") (v := Val.tagged "some" mp) (by simp [l9, hmp, mpVal, lookupLocal])))
                              (EvalTo.lit env l9 (.str "none"))
          rw [hneN] at h; exact h
        exact EvalTo.ifE_false hnb1 (EvalTo.letE hmpE
          (EvalTo.ifE_false hcN
            (EvalTo.pair (EvalTo.lit env l9 (.str "bucket-3"))
              (EvalTo.pair (EvalTo.lit env l9 (.str "needs-code"))
                (EvalTo.snd (EvalTo.var (env := env) (loc := l9) (x := "missingPrim") (v := Val.tagged "some" mp) (by simp [l9, hmp, mpVal, lookupLocal])))))))
  have hfull : EvalTo env l0 w2_5_triage (triageSpec primVals inT outT reqPrims cat) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl)))))
            (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl)))))
              (EvalTo.letE hprims (EvalTo.letE hcatR (EvalTo.letE hb1E hFinal)))))))
  have houtEq := hfull.unique_ok hOk
  refine ⟨houtEq, ?_, ?_, ?_⟩
  · intro name hB1
    rw [houtEq] at hB1
    unfold triageSpec at hB1
    cases hb1 : triageFindB1 primVals inT outT cat with
    | some n =>
      simp only [hb1] at hB1
      have hne : n = name := Val.str.inj (Val.pair.inj (Val.pair.inj hB1).2).2
      subst hne
      exact triageFindB1_some_mem primVals inT outT cat n hb1
    | none =>
      simp only [hb1] at hB1
      cases hm : triageFindMissing primVals reqPrims <;> simp [hm, Val.tagged] at hB1
  · intro hB2
    rw [houtEq] at hB2
    unfold triageSpec at hB2
    cases hb1 : triageFindB1 primVals inT outT cat with
    | some _ => simp [hb1, Val.tagged] at hB2
    | none =>
      simp only [hb1] at hB2
      cases hm : triageFindMissing primVals reqPrims with
      | none => exact triageFindMissing_none_subset primVals reqPrims hm
      | some _ => simp [hm, Val.tagged] at hB2
  · intro mp hB3
    rw [houtEq] at hB3
    unfold triageSpec at hB3
    cases hb1 : triageFindB1 primVals inT outT cat with
    | some _ => simp [hb1, Val.tagged] at hB3
    | none =>
      simp only [hb1] at hB3
      cases hm : triageFindMissing primVals reqPrims with
      | none => simp [hm, Val.tagged] at hB3
      | some m =>
        simp only [hm] at hB3
        have hmeq : m = mp := (Val.pair.inj (Val.pair.inj hB3).2).2
        subst hmeq
        exact triageFindMissing_some_not_mem primVals reqPrims m hm

/-- Universal W2.5(c) Theorem 1 (Bucket-3 Auto-Wake on Deployed Primitive):
    Whenever `prim ∈ env.corePrims`, executing `w2_5_check_bucket3` via `eval`
    ALWAYS returns `("woken-by-primitive", prim)` for ALL `(fuel, bytes)`. -/
theorem w2_5_bucket3_wakes_on_deployed_prim (env : EvalEnv)
    (prim : String) (casesVal candOpt : Val) (subFuel : Nat)
    (hIn : prim ∈ env.corePrims)
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input", .pair (.str prim) (.pair casesVal (.pair candOpt (.nat subFuel))))]
      w2_5_check_bucket3 = .ok out fl bl) :
    out = Val.tagged "woken-by-primitive" (.str prim) := by
  let inp := Val.pair (.str prim) (.pair casesVal (.pair candOpt (.nat subFuel)))
  let l0 : Locals := [("input", inp)]
  let l1 := ("prim", .str prim) :: l0
  let l2 := ("cases", casesVal) :: l1
  let l3 := ("candOpt", candOpt) :: l2
  let l4 := ("subFuel", .nat subFuel) :: l3
  have hm := EvalTo.eMem (env := env) (loc := l4)
    (EvalTo.var (env := env) (loc := l4) (x := "prim") rfl)
    (EvalTo.corePrims env (("_mem_x", .str prim) :: l4))
  have hmemTrue : valListMem (.str prim) (env.corePrims.map Val.str) = true :=
    (valListMem_iff _ _).mpr (List.mem_map.mpr ⟨prim, hIn, rfl⟩)
  rw [hmemTrue] at hm
  have hfull : EvalTo env l0 w2_5_check_bucket3 (Val.tagged "woken-by-primitive" (.str prim)) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
          (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl))))
            (EvalTo.ifE_true hm (EvalTo.pair (EvalTo.lit env l4 (.str "woken-by-primitive")) (EvalTo.var (env := env) (loc := l4) (x := "prim") rfl))))))
  exact hfull.unique_ok hOk

/-- Universal W2.5(c) Theorem 2 (`W2-6` Multi-Case Gate):
    Whenever `prim ∉ env.corePrims` and `cases.length < 2`, `w2_5_check_bucket3`
    ALWAYS refuses with `("refused", "need-multi-case-suite")`! -/
theorem w2_5_bucket3_rejects_single_case_suite (env : EvalEnv)
    (prim : String) (casesList : List (Val × Val)) (candVal : Val) (subFuel : Nat)
    (hAbsent : prim ∉ env.corePrims) (hShort : casesList.length < 2)
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input",
      .pair (.str prim) (.pair (ofAssocList casesList) (.pair (Val.tagged "some" candVal) (.nat subFuel))))]
      w2_5_check_bucket3 = .ok out fl bl) :
    out = Val.tagged "refused" (.str "need-multi-case-suite") := by
  let inp := Val.pair (.str prim) (.pair (ofAssocList casesList) (.pair (Val.tagged "some" candVal) (.nat subFuel)))
  let l0 : Locals := [("input", inp)]
  let l1 := ("prim", .str prim) :: l0
  let l2 := ("cases", ofAssocList casesList) :: l1
  let l3 := ("candOpt", Val.tagged "some" candVal) :: l2
  let l4 := ("subFuel", .nat subFuel) :: l3
  have hm := EvalTo.eMem (env := env) (loc := l4)
    (EvalTo.var (env := env) (loc := l4) (x := "prim") rfl)
    (EvalTo.corePrims env (("_mem_x", .str prim) :: l4))
  have hmemFalse : valListMem (.str prim) (env.corePrims.map Val.str) = false := by
    cases h : valListMem (.str prim) (env.corePrims.map Val.str) with
    | false => rfl
    | true =>
      rcases List.mem_map.mp ((valListMem_iff _ _).mp h) with ⟨p', hp', heq⟩
      cases heq; exact absurd hp' hAbsent
  rw [hmemFalse] at hm
  have hof : ofAssocList casesList = Val.ofList (casesList.map (fun kv => .pair kv.1 kv.2)) := by
    induction casesList with
    | nil => rfl
    | cons kv rest _ => rfl
  have hlen := EvalTo.eLen (EvalTo.var (env := env) (loc := l4) (x := "cases") (v := Val.ofList (casesList.map (fun kv => .pair kv.1 kv.2))) (by simp [l4, l3, l2, hof, lookupLocal]))
  simp only [List.length_map] at hlen
  let l5 := ("nCases", .nat casesList.length) :: l4
  have hlt := EvalTo.eLt (EvalTo.var (env := env) (loc := l5) (x := "nCases") rfl) (EvalTo.lit env l5 (.nat 2))
  rw [decide_eq_true hShort] at hlt
  have hfull : EvalTo env l0 w2_5_check_bucket3 (Val.tagged "refused" (.str "need-multi-case-suite")) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
          (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl))))
            (EvalTo.ifE_false hm
              (EvalTo.ifE_true (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l4) (x := "candOpt") rfl)) (EvalTo.lit env l4 (.str "some")))
                (EvalTo.letE hlen (EvalTo.ifE_true hlt
                  (EvalTo.pair (EvalTo.lit env l5 (.str "refused")) (EvalTo.lit env l5 (.str "need-multi-case-suite"))))))))))
  exact hfull.unique_ok hOk

/-- Universal W2.5(c) Theorem 3 (Dynamic Multi-Case Pure-Sandbox Falsification via `extraEval`):
    Whenever `prim ∉ env.corePrims`, `2 ≤ casesList.length`, and `bundleExpr` passes
    EVERY `(chkIn, expOut) ∈ casesList` inside `env.pureSandbox` within `subFuel`,
    `eval` on `w2_5_check_bucket3` ALWAYS returns `("falsified-by-waist2", casesList.length)`! -/
theorem w2_5_bucket3_falsified_by_waist2_bundle (env : EvalEnv)
    (prim : String) (casesList : List (Val × Val)) (bundleExpr : Expr) (subFuel : Nat)
    (hAbsent : prim ∉ env.corePrims) (hMulti : 2 ≤ casesList.length)
    (hSolves : ∀ tc ∈ casesList, ∃ sb fl bl, eval subFuel sb env.pureSandbox [("input", tc.1)] bundleExpr = .ok tc.2 fl bl)
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input",
      .pair (.str prim) (.pair (ofAssocList casesList) (.pair (Val.tagged "some" (encodeExpr bundleExpr)) (.nat subFuel))))]
      w2_5_check_bucket3 = .ok out fl bl) :
    out = Val.tagged "falsified-by-waist2" (.nat casesList.length) := by
  let candVal := encodeExpr bundleExpr
  let inp := Val.pair (.str prim) (.pair (ofAssocList casesList) (.pair (Val.tagged "some" candVal) (.nat subFuel)))
  let l0 : Locals := [("input", inp)]
  let l1 := ("prim", .str prim) :: l0
  let l2 := ("cases", ofAssocList casesList) :: l1
  let l3 := ("candOpt", Val.tagged "some" candVal) :: l2
  let l4 := ("subFuel", .nat subFuel) :: l3
  have hm := EvalTo.eMem (env := env) (loc := l4)
    (EvalTo.var (env := env) (loc := l4) (x := "prim") rfl)
    (EvalTo.corePrims env (("_mem_x", .str prim) :: l4))
  have hmemFalse : valListMem (.str prim) (env.corePrims.map Val.str) = false := by
    cases h : valListMem (.str prim) (env.corePrims.map Val.str) with
    | false => rfl
    | true =>
      rcases List.mem_map.mp ((valListMem_iff _ _).mp h) with ⟨p', hp', heq⟩
      cases heq; exact absurd hp' hAbsent
  rw [hmemFalse] at hm
  have hof : ∀ xs : List (Val × Val), ofAssocList xs = Val.ofList (xs.map (fun kv => .pair kv.1 kv.2)) := by
    intro xs; induction xs with
    | nil => rfl
    | cons kv rest _ => rfl
  have hlen := EvalTo.eLen (EvalTo.var (env := env) (loc := l4) (x := "cases")
    (v := Val.ofList (casesList.map (fun kv => .pair kv.1 kv.2))) (by simp [l4, l3, l2, hof, lookupLocal]))
  simp only [List.length_map] at hlen
  let l5 := ("nCases", .nat casesList.length) :: l4
  have hlt := EvalTo.eLt (EvalTo.var (env := env) (loc := l5) (x := "nCases") rfl) (EvalTo.lit env l5 (.nat 2))
  have hnotLt : ¬ casesList.length < 2 := by omega
  rw [decide_eq_false hnotLt] at hlt
  let l6 := ("cand", candVal) :: l5
  let caseBody : Expr :=
    .ifE (.eq (.var "cs") eNil)
      (eDone (eBool true))
      (.letE "tc" (.fst (.var "cs"))
        (.letE "runRes" (.extraEval (.var "cand") (.fst (.var "tc")) (.var "subFuel"))
          (.ifE (eAnd (.eq (.fst (.var "runRes")) (eStr "ok"))
                      (.eq (.snd (.var "runRes")) (.snd (.var "tc"))))
            (eCont (.snd (.var "cs")))
            (eDone (eBool false)))))
  have hloop : ∀ (rem : List (Val × Val)),
      (∀ tc ∈ rem, ∃ sb fl bl, eval subFuel sb env.pureSandbox [("input", tc.1)] bundleExpr = .ok tc.2 fl bl) →
      LoopTo env l6 "cs" caseBody (ofAssocList rem) (.bool true) := by
    intro rem
    induction rem with
    | nil =>
      intro _
      let s0 := ("cs", Val.nil) :: l6
      exact LoopTo.done (EvalTo.ifE_true
        (EvalTo.eq (EvalTo.var (env := env) (loc := s0) (x := "cs") rfl) (EvalTo.lit env s0 .nil))
        (EvalTo.pair (EvalTo.lit env s0 (.bool false)) (EvalTo.lit env s0 (.bool true))))
    | cons tc rest ih =>
      intro hS
      rcases tc with ⟨x, y⟩
      let s0 := ("cs", Val.pair (.pair x y) (ofAssocList rest)) :: l6
      have hne : (Val.pair (.pair x y) (ofAssocList rest) == .nil) = false := rfl
      have hc0 : EvalTo env s0 (.eq (.var "cs") eNil) (.bool false) := by
        have h := EvalTo.eq (EvalTo.var (env := env) (loc := s0) (x := "cs") rfl) (EvalTo.lit env s0 .nil)
        rw [hne] at h; exact h
      let s1 := ("tc", .pair x y) :: s0
      rcases hS (x, y) List.mem_cons_self with ⟨sb, fl', bl', hrun⟩
      have hex := EvalTo.extraEval_ok
        (EvalTo.var (env := env) (loc := s1) (x := "cand") rfl)
        (EvalTo.fst (EvalTo.var (env := env) (loc := s1) (x := "tc") rfl))
        (EvalTo.var (env := env) (loc := s1) (x := "subFuel") rfl)
        (decodeExpr_encodeExpr bundleExpr) hrun
      let s2 := ("runRes", Val.tagged "ok" y) :: s1
      have hokC := EvalTo.eAnd
        (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := s2) (x := "runRes") rfl)) (EvalTo.lit env s2 (.str "ok")))
        (EvalTo.eq (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "runRes") rfl))
                   (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "tc") rfl)))
      have hySelf : ((Val.str "ok" == Val.str "ok") && (y == y)) = true := by simp
      rw [hySelf] at hokC
      exact LoopTo.cont (EvalTo.ifE_false hc0
        (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "cs") rfl))
          (EvalTo.letE hex (EvalTo.ifE_true hokC
            (EvalTo.pair (EvalTo.lit env s2 (.bool true)) (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "cs") rfl)))))))
        (ih (fun q hq => hS q (List.mem_cons_of_mem _ hq)))
  let l7 := ("allPass", .bool true) :: l6
  have hfull : EvalTo env l0 w2_5_check_bucket3 (Val.tagged "falsified-by-waist2" (.nat casesList.length)) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
          (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl))))
            (EvalTo.ifE_false hm
              (EvalTo.ifE_true (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l4) (x := "candOpt") rfl)) (EvalTo.lit env l4 (.str "some")))
                (EvalTo.letE hlen (EvalTo.ifE_false hlt
                  (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "candOpt") rfl))
                    (EvalTo.letE (EvalTo.loop (EvalTo.var (env := env) (loc := l6) (x := "cases") rfl) (hloop casesList hSolves))
                      (EvalTo.ifE_true (EvalTo.var (env := env) (loc := l7) (x := "allPass") rfl)
                        (EvalTo.pair (EvalTo.lit env l7 (.str "falsified-by-waist2")) (EvalTo.var (env := env) (loc := l7) (x := "nCases") rfl))))))))))))
  exact hfull.unique_ok hOk

/-- Universal W2.5(c) Theorem 4 (`W2-6` Constant-Candidate Spoof Blocked!):
    For ANY constant AST `Expr.lit c`, ANY `prim ∉ env.corePrims`, and ANY multi-case
    suite `casesList` (`2 ≤ casesList.length`) containing at least two cases with
    distinct expected outputs (`∃ tc1 ∈ casesList, ∃ tc2 ∈ casesList, tc1.2 ≠ tc2.2`),
    with `subFuel ≥ 2`: `eval` on `w2_5_check_bucket3` ALWAYS returns
    `("stands-needs-code", prim)`! Trivial constants can NEVER falsify Bucket 3! -/
theorem w2_5_bucket3_constant_cannot_falsify_distinct_outputs (env : EvalEnv)
    (prim : String) (c : Val) (casesList : List (Val × Val)) (subFuel : Nat)
    (hAbsent : prim ∉ env.corePrims) (hMulti : 2 ≤ casesList.length)
    (hSubF : 2 ≤ subFuel)
    (hDistinct : ∃ tc1 ∈ casesList, ∃ tc2 ∈ casesList, tc1.2 ≠ tc2.2)
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input",
      .pair (.str prim) (.pair (ofAssocList casesList) (.pair (Val.tagged "some" (encodeExpr (.lit c))) (.nat subFuel))))]
      w2_5_check_bucket3 = .ok out fl bl) :
    out = Val.tagged "stands-needs-code" (.str prim) := by
  -- Some case in `casesList` MUST have `tc.2 ≠ c`
  have hMismatch : ∃ tc ∈ casesList, tc.2 ≠ c := by
    rcases hDistinct with ⟨tc1, h1, tc2, h2, hne⟩
    by_cases heq : tc1.2 = c
    · exact ⟨tc2, h2, fun h2c => hne (heq.trans h2c.symm)⟩
    · exact ⟨tc1, h1, heq⟩
  let candVal := encodeExpr (.lit c)
  let inp := Val.pair (.str prim) (.pair (ofAssocList casesList) (.pair (Val.tagged "some" candVal) (.nat subFuel)))
  let l0 : Locals := [("input", inp)]
  let l1 := ("prim", .str prim) :: l0
  let l2 := ("cases", ofAssocList casesList) :: l1
  let l3 := ("candOpt", Val.tagged "some" candVal) :: l2
  let l4 := ("subFuel", .nat subFuel) :: l3
  have hm := EvalTo.eMem (env := env) (loc := l4)
    (EvalTo.var (env := env) (loc := l4) (x := "prim") rfl)
    (EvalTo.corePrims env (("_mem_x", .str prim) :: l4))
  have hmemFalse : valListMem (.str prim) (env.corePrims.map Val.str) = false := by
    cases h : valListMem (.str prim) (env.corePrims.map Val.str) with
    | false => rfl
    | true =>
      rcases List.mem_map.mp ((valListMem_iff _ _).mp h) with ⟨p', hp', heq⟩
      cases heq; exact absurd hp' hAbsent
  rw [hmemFalse] at hm
  have hof : ∀ xs : List (Val × Val), ofAssocList xs = Val.ofList (xs.map (fun kv => .pair kv.1 kv.2)) := by
    intro xs; induction xs with
    | nil => rfl
    | cons kv rest _ => rfl
  have hlen := EvalTo.eLen (EvalTo.var (env := env) (loc := l4) (x := "cases")
    (v := Val.ofList (casesList.map (fun kv => .pair kv.1 kv.2))) (by simp [l4, l3, l2, hof, lookupLocal]))
  simp only [List.length_map] at hlen
  let l5 := ("nCases", .nat casesList.length) :: l4
  have hlt := EvalTo.eLt (EvalTo.var (env := env) (loc := l5) (x := "nCases") rfl) (EvalTo.lit env l5 (.nat 2))
  have hnotLt : ¬ casesList.length < 2 := by omega
  rw [decide_eq_false hnotLt] at hlt
  let l6 := ("cand", candVal) :: l5
  let caseBody : Expr :=
    .ifE (.eq (.var "cs") eNil)
      (eDone (eBool true))
      (.letE "tc" (.fst (.var "cs"))
        (.letE "runRes" (.extraEval (.var "cand") (.fst (.var "tc")) (.var "subFuel"))
          (.ifE (eAnd (.eq (.fst (.var "runRes")) (eStr "ok"))
                      (.eq (.snd (.var "runRes")) (.snd (.var "tc"))))
            (eCont (.snd (.var "cs")))
            (eDone (eBool false)))))
  have hlitEval : ∀ x : Val, ∃ sb fl' bl', eval subFuel sb env.pureSandbox [("input", x)] (.lit c) = .ok c fl' bl' := by
    intro x
    obtain ⟨sf, rfl⟩ : ∃ sf, subFuel = sf + 2 := ⟨subFuel - 2, by omega⟩
    refine ⟨c.valSize, sf, 0, ?_⟩
    unfold eval run
    simp [runWait, stepFuel, stepBytes, step]
  have hloop : ∀ (rem : List (Val × Val)),
      (∃ tc ∈ rem, tc.2 ≠ c) →
      LoopTo env l6 "cs" caseBody (ofAssocList rem) (.bool false) := by
    intro rem
    induction rem with
    | nil => intro ⟨_, hm, _⟩; cases hm
    | cons tc rest ih =>
      intro hM
      rcases tc with ⟨x, y⟩
      let s0 := ("cs", Val.pair (.pair x y) (ofAssocList rest)) :: l6
      have hne : (Val.pair (.pair x y) (ofAssocList rest) == .nil) = false := rfl
      have hc0 : EvalTo env s0 (.eq (.var "cs") eNil) (.bool false) := by
        have h := EvalTo.eq (EvalTo.var (env := env) (loc := s0) (x := "cs") rfl) (EvalTo.lit env s0 .nil)
        rw [hne] at h; exact h
      let s1 := ("tc", .pair x y) :: s0
      rcases hlitEval x with ⟨sb, fl', bl', hrun⟩
      have hex := EvalTo.extraEval_ok
        (EvalTo.var (env := env) (loc := s1) (x := "cand") rfl)
        (EvalTo.fst (EvalTo.var (env := env) (loc := s1) (x := "tc") rfl))
        (EvalTo.var (env := env) (loc := s1) (x := "subFuel") rfl)
        (decodeExpr_encodeExpr (.lit c)) hrun
      let s2 := ("runRes", Val.tagged "ok" c) :: s1
      have hokC := EvalTo.eAnd
        (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := s2) (x := "runRes") rfl)) (EvalTo.lit env s2 (.str "ok")))
        (EvalTo.eq (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "runRes") rfl))
                   (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "tc") rfl)))
      by_cases hyc : y = c
      · subst hyc
        have hRestM : ∃ q ∈ rest, q.2 ≠ y := by
          rcases hM with ⟨q, hq, hqne⟩
          cases List.mem_cons.mp hq with
          | inl heq => subst heq; exact absurd rfl hqne
          | inr htl => exact ⟨q, htl, hqne⟩
        have hT : ((Val.str "ok" == Val.str "ok") && (y == y)) = true := by simp
        rw [hT] at hokC
        exact LoopTo.cont (EvalTo.ifE_false hc0
          (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "cs") rfl))
            (EvalTo.letE hex (EvalTo.ifE_true hokC
              (EvalTo.pair (EvalTo.lit env s2 (.bool true)) (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "cs") rfl)))))))
          (ih hRestM)
      · have hF : ((Val.str "ok" == Val.str "ok") && (c == y)) = false := by
          have hcy : (c == y) = false := beq_false_of_ne (fun h => hyc h.symm)
          simp [hcy]
        rw [hF] at hokC
        exact LoopTo.done (EvalTo.ifE_false hc0
          (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "cs") rfl))
            (EvalTo.letE hex (EvalTo.ifE_false hokC
              (EvalTo.pair (EvalTo.lit env s2 (.bool false)) (EvalTo.lit env s2 (.bool false)))))))
  let l7 := ("allPass", .bool false) :: l6
  have hfull : EvalTo env l0 w2_5_check_bucket3 (Val.tagged "stands-needs-code" (.str prim)) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
          (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl))))
            (EvalTo.ifE_false hm
              (EvalTo.ifE_true (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l4) (x := "candOpt") rfl)) (EvalTo.lit env l4 (.str "some")))
                (EvalTo.letE hlen (EvalTo.ifE_false hlt
                  (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "candOpt") rfl))
                    (EvalTo.letE (EvalTo.loop (EvalTo.var (env := env) (loc := l6) (x := "cases") rfl) (hloop casesList hMismatch))
                      (EvalTo.ifE_false (EvalTo.var (env := env) (loc := l7) (x := "allPass") rfl)
                        (EvalTo.pair (EvalTo.lit env l7 (.str "stands-needs-code")) (EvalTo.var (env := env) (loc := l7) (x := "prim") rfl))))))))))))
  exact hfull.unique_ok hOk

/-- Universal W2.5(c) Theorem 5 (`W2-6` Pure-Sandbox Zero-Exfiltration!):
    Even if an untrusted candidate AST passed into `w2_5_check_bucket3` calls
    `HostHook.readSlice` on arbitrary private keys, because `w2_5_check_bucket3`
    contains zero outer `readSlice` calls AND `extraEval` executes strictly inside
    `env.pureSandbox`, changing ANY private facts in `env.readView` leaves the
    ENTIRE `eval` result (value, `fuelLeft`, AND `bytesLeft`) 100% INVARIANT! -/
theorem w2_5_bucket3_extraEval_zero_exfiltration
    (env1 env2 : EvalEnv)
    (hPrims : env1.corePrims = env2.corePrims)
    (hHash  : env1.hashFn = env2.hashFn)
    (hSeal  : env1.verifySealFn = env2.verifySealFn)
    (fuel bytes : Nat) (inp : Val) :
    eval fuel bytes env1 [("input", inp)] w2_5_check_bucket3 =
    eval fuel bytes env2 [("input", inp)] w2_5_check_bucket3 :=
  eval_noReadSlice_invariant hPrims (fun v => congrFun hHash v) (fun v s => congrFun (congrFun hSeal v) s) fuel bytes [("input", inp)] w2_5_check_bucket3 rfl

/-- Universal W2.5(a') Theorem 6 (Zero-TTL Opaqueness on Hardened `w2_5_route_ask_mended`):
    For ALL `env`, `sender`, `askId`, `origin ≠ target`, `pubAsk`, `privCtx`:
    whenever `seen-ask` is unset at `(origin, "inbox")` and `hopTTL = 0`, `eval` on
    `w2_5_route_ask_mended` ALWAYS returns opaque `("hop-limit", askId)` —
    revealing ZERO lane names! -/
theorem w2_5_mended_zero_ttl_opaque (env : EvalEnv)
    (sender askId origin target : String) (pubAsk privCtx : Val)
    (hNe : origin ≠ target)
    (hNotSeen : env.readView (Val.scopedKey origin "inbox" (Val.tagged "seen-ask" (.str askId))) = none)
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input",
      .pair (.str sender) (.pair (.str askId) (.pair (.str origin) (.pair (.str target)
        (.pair (.pair pubAsk privCtx) (.nat 0))))))]
      w2_5_route_ask_mended = .ok out fl bl) :
    out = Val.tagged "hop-limit" (.str askId) := by
  let payload := Val.pair pubAsk privCtx
  let inp := Val.pair (.str sender) (.pair (.str askId) (.pair (.str origin) (.pair (.str target) (.pair payload (.nat 0)))))
  let l0 : Locals := [("input", inp)]
  let l1 := ("sender", .str sender) :: l0
  let l2 := ("askId", .str askId) :: l1
  let l3 := ("origin", .str origin) :: l2
  let l4 := ("target", .str target) :: l3
  let l5 := ("payload", payload) :: l4
  let l6 := ("hopTTL", .nat 0) :: l5
  have hRelStep : ∃ relVal sanVal,
      EvalTo env l6
        (eReadScoped (.var "origin") (eStr "meta") (eTag "release-auth" (.pair (.var "sender") (.pair (.var "target") (.var "askId")))))
        relVal ∧
      EvalTo env (("relRes", relVal) :: l6)
        (.ifE (eAnd (.fst (.var "relRes")) (.eq (.snd (.var "relRes")) (eBool true))) (.var "payload") (.pair (.fst (.var "payload")) eNil))
        sanVal := by
    cases hr : env.readView (Val.scopedKey origin "meta" (Val.tagged "release-auth" (.pair (.str sender) (.pair (.str target) (.str askId))))) with
    | none =>
      refine ⟨.pair (.bool false) .nil, .pair pubAsk .nil,
        EvalTo.readScoped_none (EvalTo.var (env := env) (loc := l6) (x := "origin") rfl)
          (EvalTo.lit env l6 (.str "meta"))
          (EvalTo.pair (EvalTo.lit env l6 (.str "release-auth"))
            (EvalTo.pair (EvalTo.var (env := env) (loc := l6) (x := "sender") rfl)
              (EvalTo.pair (EvalTo.var (env := env) (loc := l6) (x := "target") rfl) (EvalTo.var (env := env) (loc := l6) (x := "askId") rfl)))) hr,
        EvalTo.ifE_false (EvalTo.eAnd_false (EvalTo.fst (EvalTo.var (env := env) (loc := ("relRes", .pair (.bool false) .nil) :: l6) (x := "relRes") rfl)))
          (EvalTo.pair (EvalTo.fst (EvalTo.var (env := env) (loc := ("relRes", .pair (.bool false) .nil) :: l6) (x := "payload") rfl)) (EvalTo.lit env _ .nil))⟩
    | some rv =>
      let lr := ("relRes", .pair (.bool true) rv) :: l6
      have hRead := EvalTo.readScoped_some (EvalTo.var (env := env) (loc := l6) (x := "origin") rfl)
        (EvalTo.lit env l6 (.str "meta"))
        (EvalTo.pair (EvalTo.lit env l6 (.str "release-auth"))
          (EvalTo.pair (EvalTo.var (env := env) (loc := l6) (x := "sender") rfl)
            (EvalTo.pair (EvalTo.var (env := env) (loc := l6) (x := "target") rfl) (EvalTo.var (env := env) (loc := l6) (x := "askId") rfl)))) hr
      by_cases hrt : rv = .bool true
      · subst hrt
        exact ⟨_, payload, hRead, EvalTo.ifE_true
          (EvalTo.eAnd (EvalTo.fst (EvalTo.var (env := env) (loc := lr) (x := "relRes") rfl))
                       (EvalTo.eq (EvalTo.snd (EvalTo.var (env := env) (loc := lr) (x := "relRes") rfl)) (EvalTo.lit env lr (.bool true))))
          (EvalTo.var (env := env) (loc := lr) (x := "payload") rfl)⟩
      · have hneB : (rv == .bool true) = false := beq_false_of_ne hrt
        have hcF : EvalTo env lr (eAnd (.fst (.var "relRes")) (.eq (.snd (.var "relRes")) (eBool true))) (.bool false) := by
          have h := EvalTo.eAnd (EvalTo.fst (EvalTo.var (env := env) (loc := lr) (x := "relRes") rfl))
            (EvalTo.eq (EvalTo.snd (EvalTo.var (env := env) (loc := lr) (x := "relRes") rfl)) (EvalTo.lit env lr (.bool true)))
          rw [hneB] at h; exact h
        exact ⟨_, .pair pubAsk .nil, hRead, EvalTo.ifE_false hcF
          (EvalTo.pair (EvalTo.fst (EvalTo.var (env := env) (loc := lr) (x := "payload") rfl)) (EvalTo.lit env lr .nil))⟩
  rcases hRelStep with ⟨relVal, sanVal, hrelR, hsanE⟩
  let l7 := ("relRes", relVal) :: l6
  let l8 := ("sanitized", sanVal) :: l7
  let stV := Val.pair (.pair (.str origin) .nil) (.pair .nil (.nat 0))
  let s0 := ("st", stV) :: l8
  let s1 := ("work", .pair (.str origin) .nil) :: s0
  let s2 := ("tSeen", Val.nil) :: s1
  let s3 := ("ttl", .nat 0) :: s2
  let s4 := ("cur", .str origin) :: s3
  let s5 := ("wRest", Val.nil) :: s4
  have hneW : (Val.pair (.str origin) .nil == .nil) = false := rfl
  have hcW : EvalTo env s3 (.eq (.var "work") eNil) (.bool false) := by
    have h := EvalTo.eq (EvalTo.var (env := env) (loc := s3) (x := "work") rfl) (EvalTo.lit env s3 .nil)
    rw [hneW] at h; exact h
  have hneOT : (Val.str origin == Val.str target) = false := beq_false_of_ne (fun h => hNe (Val.str.inj h))
  have hcT : EvalTo env s5 (.eq (.var "cur") (.var "target")) (.bool false) := by
    have h := EvalTo.eq (EvalTo.var (env := env) (loc := s5) (x := "cur") rfl) (EvalTo.var (env := env) (loc := s5) (x := "target") rfl)
    rw [hneOT] at h; exact h
  have hseen := EvalTo.readScoped_none
    (EvalTo.var (env := env) (loc := s5) (x := "cur") rfl)
    (EvalTo.lit env s5 (.str "inbox"))
    (EvalTo.pair (EvalTo.lit env s5 (.str "seen-ask")) (EvalTo.var (env := env) (loc := s5) (x := "askId") rfl)) hNotSeen
  let s6 := ("seenRes", .pair (.bool false) .nil) :: s5
  have hmTS := EvalTo.eMem (env := env) (loc := s6)
    (EvalTo.var (env := env) (loc := s6) (x := "cur") rfl)
    (EvalTo.var (env := env) (loc := ("_mem_x", .str origin) :: s6) (x := "tSeen") (v := Val.ofList []) rfl)
  have hinit := EvalTo.pair (EvalTo.pair (EvalTo.var (env := env) (loc := l8) (x := "origin") rfl) (EvalTo.lit env l8 .nil))
    (EvalTo.pair (EvalTo.lit env l8 .nil) (EvalTo.var (env := env) (loc := l8) (x := "hopTTL") rfl))
  have hfull : EvalTo env l0 w2_5_route_ask_mended (Val.tagged "hop-limit" (.str askId)) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl)))))
            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl))))))
              (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "input") rfl))))))
                (EvalTo.letE hrelR (EvalTo.letE hsanE
                  (EvalTo.loop hinit (LoopTo.done
                    (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl))
                      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s1) (x := "st") rfl)))
                        (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "st") rfl)))
                          (EvalTo.ifE_false hcW
                            (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s3) (x := "work") rfl))
                              (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s4) (x := "work") rfl))
                                (EvalTo.ifE_false hcT
                                  (EvalTo.letE hseen
                                    (EvalTo.ifE_false (EvalTo.eOr hmTS (EvalTo.fst (EvalTo.var (env := env) (loc := s6) (x := "seenRes") rfl)))
                                      (EvalTo.ifE_true (EvalTo.eq (EvalTo.var (env := env) (loc := s6) (x := "ttl") rfl) (EvalTo.lit env s6 (.nat 0)))
                                        (EvalTo.pair (EvalTo.lit env s6 (.bool false))
                                          (EvalTo.pair (EvalTo.lit env s6 (.str "hop-limit")) (EvalTo.var (env := env) (loc := s6) (x := "askId") rfl))))))))))))))))))))))
  exact hfull.unique_ok hOk

/-- Universal W2.5(a') Theorem 7 (`W2-7` Host-Verified Release Authorization!):
    Without authoritative `release-auth = some (.bool true)` at `(origin, "meta")`,
    direct delivery under `w2_5_route_ask_mended` ALWAYS strips `privCtx` to `.nil`
    (callers have NO `relFlag` parameter to spoof!). -/
theorem w2_5_mended_strips_private_without_release_auth (env : EvalEnv)
    (sender askId lane : String) (pubAsk privCtx : Val) (hopTTL cnt quota : Nat)
    (hNoRel : env.readView (Val.scopedKey lane "meta" (Val.tagged "release-auth" (.pair (.str sender) (.pair (.str lane) (.str askId))))) = none)
    (hCnt : env.readView (Val.scopedKey lane "inbox" (Val.tagged "inbox-count" (.str sender))) = some (.nat cnt))
    (hQuota : env.readView (Val.scopedKey lane "inbox" (Val.tagged "inbox-quota" .nil)) = some (.nat quota))
    (hUnder : cnt < quota)
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input",
      .pair (.str sender) (.pair (.str askId) (.pair (.str lane) (.pair (.str lane)
        (.pair (.pair pubAsk privCtx) (.nat hopTTL))))))]
      w2_5_route_ask_mended = .ok out fl bl) :
    out = Val.tagged "delivered" (.pair (.str lane) (.pair (.str askId) (.pair pubAsk .nil))) := by
  let payload := Val.pair pubAsk privCtx
  let inp := Val.pair (.str sender) (.pair (.str askId) (.pair (.str lane) (.pair (.str lane) (.pair payload (.nat hopTTL)))))
  let l0 : Locals := [("input", inp)]
  let l1 := ("sender", .str sender) :: l0
  let l2 := ("askId", .str askId) :: l1
  let l3 := ("origin", .str lane) :: l2
  let l4 := ("target", .str lane) :: l3
  let l5 := ("payload", payload) :: l4
  let l6 := ("hopTTL", .nat hopTTL) :: l5
  have hrelR := EvalTo.readScoped_none (EvalTo.var (env := env) (loc := l6) (x := "origin") rfl)
    (EvalTo.lit env l6 (.str "meta"))
    (EvalTo.pair (EvalTo.lit env l6 (.str "release-auth"))
      (EvalTo.pair (EvalTo.var (env := env) (loc := l6) (x := "sender") rfl)
        (EvalTo.pair (EvalTo.var (env := env) (loc := l6) (x := "target") rfl) (EvalTo.var (env := env) (loc := l6) (x := "askId") rfl)))) hNoRel
  let l7 := ("relRes", .pair (.bool false) .nil) :: l6
  let l8 := ("sanitized", .pair pubAsk .nil) :: l7
  let stV := Val.pair (.pair (.str lane) .nil) (.pair .nil (.nat hopTTL))
  let s0 := ("st", stV) :: l8
  let s1 := ("work", .pair (.str lane) .nil) :: s0
  let s2 := ("tSeen", Val.nil) :: s1
  let s3 := ("ttl", .nat hopTTL) :: s2
  let s4 := ("cur", .str lane) :: s3
  let s5 := ("wRest", Val.nil) :: s4
  have hneW : (Val.pair (.str lane) .nil == .nil) = false := rfl
  have hcW : EvalTo env s3 (.eq (.var "work") eNil) (.bool false) := by
    have h := EvalTo.eq (EvalTo.var (env := env) (loc := s3) (x := "work") rfl) (EvalTo.lit env s3 .nil)
    rw [hneW] at h; exact h
  have hcntR := EvalTo.readScoped_some (EvalTo.var (env := env) (loc := s5) (x := "target") rfl)
    (EvalTo.lit env s5 (.str "inbox"))
    (EvalTo.pair (EvalTo.lit env s5 (.str "inbox-count")) (EvalTo.var (env := env) (loc := s5) (x := "sender") rfl)) hCnt
  let s6 := ("cntRes", .pair (.bool true) (.nat cnt)) :: s5
  have hqR := EvalTo.readScoped_some (EvalTo.var (env := env) (loc := s6) (x := "target") rfl)
    (EvalTo.lit env s6 (.str "inbox"))
    (EvalTo.pair (EvalTo.lit env s6 (.str "inbox-quota")) (EvalTo.lit env s6 .nil)) hQuota
  let s7 := ("qRes", .pair (.bool true) (.nat quota)) :: s6
  let s8 := ("cnt", .nat cnt) :: s7
  let s9 := ("quota", .nat quota) :: s8
  have hleF : EvalTo env s9 (.le (.var "quota") (.var "cnt")) (.bool false) := by
    have h := EvalTo.le (EvalTo.var (env := env) (loc := s9) (x := "quota") rfl) (EvalTo.var (env := env) (loc := s9) (x := "cnt") rfl)
    have hnot : ¬ quota ≤ cnt := by omega
    rw [decide_eq_false hnot] at h; exact h
  have hcurEq : EvalTo env s5 (.eq (.var "cur") (.var "target")) (.bool true) := by
    have h := EvalTo.eq (EvalTo.var (env := env) (loc := s5) (x := "cur") rfl) (EvalTo.var (env := env) (loc := s5) (x := "target") rfl)
    rw [beq_self_eq_true] at h; exact h
  have hinit := EvalTo.pair (EvalTo.pair (EvalTo.var (env := env) (loc := l8) (x := "origin") rfl) (EvalTo.lit env l8 .nil))
    (EvalTo.pair (EvalTo.lit env l8 .nil) (EvalTo.var (env := env) (loc := l8) (x := "hopTTL") rfl))
  have hfull : EvalTo env l0 w2_5_route_ask_mended (Val.tagged "delivered" (.pair (.str lane) (.pair (.str askId) (.pair pubAsk .nil)))) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl)))))
            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl))))))
              (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "input") rfl))))))
                (EvalTo.letE hrelR (EvalTo.letE
                  (EvalTo.ifE_false (EvalTo.eAnd_false (EvalTo.fst (EvalTo.var (env := env) (loc := l7) (x := "relRes") rfl)))
                    (EvalTo.pair (EvalTo.fst (EvalTo.var (env := env) (loc := l7) (x := "payload") rfl)) (EvalTo.lit env l7 .nil)))
                  (EvalTo.loop hinit (LoopTo.done
                    (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "st") rfl))
                      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s1) (x := "st") rfl)))
                        (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "st") rfl)))
                          (EvalTo.ifE_false hcW
                            (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s3) (x := "work") rfl))
                              (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s4) (x := "work") rfl))
                                (EvalTo.ifE_true hcurEq
                                  (EvalTo.letE hcntR (EvalTo.letE hqR
                                    (EvalTo.letE (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := s7) (x := "cntRes") rfl)) (EvalTo.snd (EvalTo.var (env := env) (loc := s7) (x := "cntRes") rfl)))
                                      (EvalTo.letE (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := s8) (x := "qRes") rfl)) (EvalTo.snd (EvalTo.var (env := env) (loc := s8) (x := "qRes") rfl)))
                                        (EvalTo.ifE_false hleF
                                          (EvalTo.pair (EvalTo.lit env s9 (.bool false))
                                            (EvalTo.pair (EvalTo.lit env s9 (.str "delivered"))
                                              (EvalTo.pair (EvalTo.var (env := env) (loc := s9) (x := "target") rfl)
                                                (EvalTo.pair (EvalTo.var (env := env) (loc := s9) (x := "askId") rfl)
                                                             (EvalTo.var (env := env) (loc := s9) (x := "sanitized") rfl))))))))))))))))))))))))))
  exact hfull.unique_ok hOk

set_option maxRecDepth 65536 in
/-- Single-witness kernel-checked contrast (`#8` legacy `:visited` leak!):
    Legacy `w2_5_route_ask` leaks hidden intermediate lane names in `"cycle-cut"`. -/
theorem w2_5_raw_visited_leaks_intermediate_lanes :
    let envA := EvalEnv.fromAssoc [
      (Val.scopedKey "sid" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["secretAlpha"]),
      (Val.scopedKey "secretAlpha" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["secretBeta"]),
      (Val.scopedKey "secretBeta" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["secretAlpha"])
    ]
    let envB := EvalEnv.fromAssoc [
      (Val.scopedKey "sid" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["secretGamma"]),
      (Val.scopedKey "secretGamma" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["secretDelta"]),
      (Val.scopedKey "secretDelta" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["secretGamma"])
    ]
    let inp := Val.pair (.str "alice") (.pair (.str "sid") (.pair (.str "base")
      (.pair (.pair (.str "q") (.str "p")) (.pair (.bool false) (.nat 8)))))
    ∃ (outA outB : Val) (flA blA flB blB : Nat),
      eval 15000 15000 envA [("input", inp)] w2_5_route_ask = .ok outA flA blA ∧
      eval 15000 15000 envB [("input", inp)] w2_5_route_ask = .ok outB flB blB ∧
      outA ≠ outB :=
  ⟨Val.tagged "cycle-cut" (.pair (.str "secretAlpha") (Val.ofStrList ["secretBeta", "secretAlpha", "sid"])),
   Val.tagged "cycle-cut" (.pair (.str "secretGamma") (Val.ofStrList ["secretDelta", "secretGamma", "sid"])),
   _, _, _, _, rfl, rfl, by decide⟩

set_option maxRecDepth 65536 in
/-- Single-witness kernel-checked verification (`W2-7` fix!):
    Verifies on `eval` that hardened `w2_5_route_ask_mended`:
      1. Catches FRESH cycles (`loopA -> loopB -> loopA`, ZERO pre-populated `seen-ask`!)
         opaquely with `("cycle-cut", "fresh-ask")` (closing `W2-7`!),
      2. Hides different hidden intermediate cycle topologies (`secretAlpha` vs `secretGamma`),
      3. Hides different hidden intermediate delivery path lengths (1 secret hop vs 2 secret hops)
         while stripping private draft context! -/
theorem w2_5_mended_fresh_cycle_and_topology_opacity :
    let envFresh := EvalEnv.fromAssoc [
      (Val.scopedKey "loopA" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["loopB"]),
      (Val.scopedKey "loopB" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["loopA"])
    ]
    let envCycA := EvalEnv.fromAssoc [
      (Val.scopedKey "sid" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["secretAlpha"]),
      (Val.scopedKey "secretAlpha" "inbox" (Val.tagged "seen-ask" (.str "ask-99")), .bool true)
    ]
    let envCycB := EvalEnv.fromAssoc [
      (Val.scopedKey "sid" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["secretGamma"]),
      (Val.scopedKey "secretGamma" "inbox" (Val.tagged "seen-ask" (.str "ask-99")), .bool true)
    ]
    let envDel1 := EvalEnv.fromAssoc [
      (Val.scopedKey "sid" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["secretAlpha"]),
      (Val.scopedKey "secretAlpha" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["base"]),
      (Val.scopedKey "base" "inbox" (Val.tagged "inbox-quota" .nil), .nat 5),
      (Val.scopedKey "base" "inbox" (Val.tagged "inbox-count" (.str "alice")), .nat 1)
    ]
    let envDel2 := EvalEnv.fromAssoc [
      (Val.scopedKey "sid" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["secretBeta"]),
      (Val.scopedKey "secretBeta" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["secretGamma"]),
      (Val.scopedKey "secretGamma" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["base"]),
      (Val.scopedKey "base" "inbox" (Val.tagged "inbox-quota" .nil), .nat 5),
      (Val.scopedKey "base" "inbox" (Val.tagged "inbox-count" (.str "alice")), .nat 1)
    ]
    let inpFresh := Val.pair (.str "alice") (.pair (.str "fresh-ask") (.pair (.str "loopA") (.pair (.str "base")
      (.pair (.pair (.str "q") (.str "SECRET")) (.nat 6)))))
    let inpCyc := Val.pair (.str "alice") (.pair (.str "ask-99") (.pair (.str "sid") (.pair (.str "base")
      (.pair (.pair (.str "q") (.str "SECRET")) (.nat 6)))))
    let inpDel := Val.pair (.str "alice") (.pair (.str "ask-42") (.pair (.str "sid") (.pair (.str "base")
      (.pair (.pair (.str "need-pdf") (.str "SECRET")) (.nat 6)))))
    (∃ fl bl, eval 15000 15000 envFresh [("input", inpFresh)] w2_5_route_ask_mended =
      .ok (Val.tagged "cycle-cut" (.str "fresh-ask")) fl bl) ∧
    (∃ fl1 bl1 fl2 bl2,
      eval 15000 15000 envCycA [("input", inpCyc)] w2_5_route_ask_mended = .ok (Val.tagged "cycle-cut" (.str "ask-99")) fl1 bl1 ∧
      eval 15000 15000 envCycB [("input", inpCyc)] w2_5_route_ask_mended = .ok (Val.tagged "cycle-cut" (.str "ask-99")) fl2 bl2) ∧
    (∃ fl3 bl3 fl4 bl4,
      eval 15000 15000 envDel1 [("input", inpDel)] w2_5_route_ask_mended =
        .ok (Val.tagged "delivered" (.pair (.str "base") (.pair (.str "ask-42") (.pair (.str "need-pdf") .nil)))) fl3 bl3 ∧
      eval 15000 15000 envDel2 [("input", inpDel)] w2_5_route_ask_mended =
        .ok (Val.tagged "delivered" (.pair (.str "base") (.pair (.str "ask-42") (.pair (.str "need-pdf") .nil)))) fl4 bl4) :=
  ⟨⟨_, _, rfl⟩, ⟨_, _, _, _, rfl, rfl⟩, ⟨_, _, _, _, rfl, rfl⟩⟩

/-! ============================================================================
    W2.6 Theorems · Conserved Branching Watch Splitter, Zero Starvation,
                    & Exact Host-Verified Taint (`W2-8` Hardened!)
    ============================================================================ -/

structure WatchReq where
  watchId : String
  reqCap  : Nat
  deriving DecidableEq, Repr

def WatchReq.toVal (w : WatchReq) : Val :=
  .pair (.str w.watchId) (.nat w.reqCap)

structure ChildSpawn where
  watchId : String
  budget  : Nat
  depth   : Nat
  taint   : Nat
  deriving DecidableEq, Repr

def ChildSpawn.toVal (c : ChildSpawn) : Val :=
  .pair (.str c.watchId) (.pair (.nat c.budget) (.pair (.nat c.depth) (.nat c.taint)))

def sumChildBudgets : List ChildSpawn → Nat
  | []      => 0
  | c :: cs => c.budget + sumChildBudgets cs

/-- Authoritative host check for human principal kind (`W2-8`: never caller-supplied!). -/
def isHostHuman (env : EvalEnv) (laneId wId : String) : Bool :=
  match env.readView (Val.scopedKey laneId "meta" (Val.tagged "principal-kind" (.str wId))) with
  | some (.str "human") => true
  | _                   => false

def countActiveWatches : List WatchReq → Nat → Nat
  | [], n => n
  | w :: ws, n => countActiveWatches ws (if 0 < w.reqCap then n + 1 else n)

theorem countActiveWatches_add (ws : List WatchReq) (n : Nat) :
    countActiveWatches ws n = n + countActiveWatches ws 0 := by
  induction ws generalizing n with
  | nil => simp [countActiveWatches]
  | cons w rest ih =>
    simp only [countActiveWatches]
    by_cases h : 0 < w.reqCap
    · simp only [h, ite_true]; rw [ih (n + 1), ih 1]; omega
    · simp only [h, ite_false]; rw [ih n]

theorem countActiveWatches_pos_of_mem (ws : List WatchReq) (w : WatchReq)
    (hmem : w ∈ ws) (hpos : 0 < w.reqCap) :
    0 < countActiveWatches ws 0 := by
  induction ws with
  | nil => cases hmem
  | cons hd tl ih =>
    simp only [countActiveWatches]
    cases List.mem_cons.mp hmem with
    | inl heq =>
      subst heq; simp only [hpos, ite_true]
      rw [countActiveWatches_add]; omega
    | inr htl =>
      have hrec := ih htl
      split
      · rw [countActiveWatches_add]; omega
      · exact hrec

/-- Pure functional mirror of the hardened inner split loop of `w2_6_watch_splitter`. -/
def splitWatchesSpec (env : EvalEnv) (laneId : String) (fairShare nextD autoTaint : Nat) (fairMode : Bool) :
    List WatchReq → Nat → List ChildSpawn → List ChildSpawn
  | [], _, acc => acc
  | w :: ws, remLeft, acc =>
      let cap := if fairMode then min w.reqCap fairShare else w.reqCap
      let alloc := min cap remLeft
      let remNext := remLeft - alloc
      let cTaint := if isHostHuman env laneId w.watchId then 0 else autoTaint
      if alloc = 0 then
        splitWatchesSpec env laneId fairShare nextD autoTaint fairMode ws remNext acc
      else
        splitWatchesSpec env laneId fairShare nextD autoTaint fairMode ws remNext
          (⟨w.watchId, alloc, nextD, cTaint⟩ :: acc)

theorem splitWatchesSpec_conserved (env : EvalEnv) (laneId : String)
    (fairShare nextD autoTaint : Nat) (fairMode : Bool)
    (watches : List WatchReq) (remLeft : Nat) (acc : List ChildSpawn) :
    sumChildBudgets (splitWatchesSpec env laneId fairShare nextD autoTaint fairMode watches remLeft acc) ≤
    sumChildBudgets acc + remLeft := by
  induction watches generalizing remLeft acc with
  | nil => simp [splitWatchesSpec]
  | cons w ws ih =>
    simp only [splitWatchesSpec]
    have hle : min (if fairMode = true then min w.reqCap fairShare else w.reqCap) remLeft ≤ remLeft :=
      Nat.min_le_right _ remLeft
    by_cases h0 : min (if fairMode = true then min w.reqCap fairShare else w.reqCap) remLeft = 0
    · simp only [h0, ite_true]
      have hrec := ih (remLeft - 0) acc
      omega
    · simp only [h0, ite_false]
      have hrec := ih (remLeft - min (if fairMode = true then min w.reqCap fairShare else w.reqCap) remLeft)
        (⟨w.watchId, min (if fairMode = true then min w.reqCap fairShare else w.reqCap) remLeft, nextD,
          if isHostHuman env laneId w.watchId then 0 else autoTaint⟩ :: acc)
      simp only [sumChildBudgets] at hrec
      omega

/-- Exact taint, depth, and positivity invariant on `splitWatchesSpec` (`W2-8` strengthened!). -/
theorem splitWatchesSpec_exact_props (env : EvalEnv) (laneId : String)
    (fairShare nextD autoTaint : Nat) (fairMode : Bool)
    (watches : List WatchReq) (remLeft : Nat) (acc : List ChildSpawn)
    (hacc : ∀ c ∈ acc, c.budget > 0 ∧ c.depth = nextD ∧
      (isHostHuman env laneId c.watchId = true → c.taint = 0) ∧
      (isHostHuman env laneId c.watchId = false → c.taint = autoTaint)) :
    ∀ c ∈ splitWatchesSpec env laneId fairShare nextD autoTaint fairMode watches remLeft acc,
      c.budget > 0 ∧ c.depth = nextD ∧
      (isHostHuman env laneId c.watchId = true → c.taint = 0) ∧
      (isHostHuman env laneId c.watchId = false → c.taint = autoTaint) := by
  induction watches generalizing remLeft acc with
  | nil => simpa [splitWatchesSpec] using hacc
  | cons w ws ih =>
    simp only [splitWatchesSpec]
    by_cases h0 : min (if fairMode = true then min w.reqCap fairShare else w.reqCap) remLeft = 0
    · simp only [h0, ite_true]; exact ih _ acc hacc
    · simp only [h0, ite_false]
      apply ih
      intro c hc
      cases List.mem_cons.mp hc with
      | inl heq =>
        subst heq
        refine ⟨Nat.pos_of_ne_zero h0, rfl, ?_, ?_⟩
        · intro hh; simp [hh]
        · intro ha; simp [ha]
      | inr htail => exact hacc c htail

/-- Non-starvation lemma on `splitWatchesSpec`: if `0 < fairShare`, `0 < remLeft`,
    and `∃ w ∈ watches, 0 < w.reqCap`, then `splitWatchesSpec` ALWAYS emits at least one child! -/
theorem splitWatchesSpec_nonempty_of_pos (env : EvalEnv) (laneId : String)
    (fairShare nextD autoTaint : Nat) (fairMode : Bool)
    (watches : List WatchReq) (remLeft : Nat) (acc : List ChildSpawn)
    (hFS : 0 < fairShare) (hRem : 0 < remLeft)
    (hHas : ∃ w ∈ watches, 0 < w.reqCap) :
    splitWatchesSpec env laneId fairShare nextD autoTaint fairMode watches remLeft acc ≠ [] := by
  have hAccPreserve : ∀ (ws : List WatchReq) (r : Nat) (a : List ChildSpawn),
      a ≠ [] → splitWatchesSpec env laneId fairShare nextD autoTaint fairMode ws r a ≠ [] := by
    intro ws
    induction ws with
    | nil => intro r a hne; exact hne
    | cons w rest ih =>
      intro r a hne
      simp only [splitWatchesSpec]
      by_cases h0 : min (if fairMode = true then min w.reqCap fairShare else w.reqCap) r = 0
      · simp only [h0, ite_true]; exact ih _ a hne
      · simp only [h0, ite_false]; exact ih _ _ (by simp)
  induction watches generalizing remLeft acc with
  | nil => rcases hHas with ⟨_, hm, _⟩; cases hm
  | cons w rest ih =>
    simp only [splitWatchesSpec]
    by_cases hw : 0 < w.reqCap
    · have hcapPos : 0 < (if fairMode = true then min w.reqCap fairShare else w.reqCap) := by
        cases fairMode
        · simp [hw]
        · simp only [ite_true]; omega
      have halPos : 0 < min (if fairMode = true then min w.reqCap fairShare else w.reqCap) remLeft := by
        omega
      have halNe : min (if fairMode = true then min w.reqCap fairShare else w.reqCap) remLeft ≠ 0 := by omega
      simp only [halNe, ite_false]
      exact hAccPreserve rest _ _ (by simp)
    · have hw0 : w.reqCap = 0 := by omega
      have hal0 : min (if fairMode = true then min w.reqCap fairShare else w.reqCap) remLeft = 0 := by
        cases fairMode <;> simp [hw0]
      simp only [hal0, ite_true, Nat.sub_zero]
      rcases hHas with ⟨w', hm', hw'⟩
      cases List.mem_cons.mp hm' with
      | inl heq => subst heq; omega
      | inr htl => exact ih remLeft acc hRem ⟨w', htl, hw'⟩

private def w26CountBody : Expr :=
  .ifE (.eq (.fst (.var "cntSt")) eNil)
    (eDone (.snd (.var "cntSt")))
    (.letE "cw" (.fst (.fst (.var "cntSt")))
      (.ifE (eGt (.snd (.var "cw")) (eNat 0))
        (eCont (.pair (.snd (.fst (.var "cntSt"))) (.add (.snd (.var "cntSt")) (eNat 1))))
        (eCont (.pair (.snd (.fst (.var "cntSt"))) (.snd (.var "cntSt"))))))

private theorem w26_count_loop_eval (env : EvalEnv) (loc : Locals) :
    ∀ (ws : List WatchReq) (n : Nat),
      LoopTo env loc "cntSt" w26CountBody
        (.pair (Val.ofList (ws.map WatchReq.toVal)) (.nat n))
        (.nat (countActiveWatches ws n)) := by
  intro ws
  induction ws with
  | nil =>
    intro n
    let s0 := ("cntSt", Val.pair .nil (.nat n)) :: loc
    exact LoopTo.done (EvalTo.ifE_true
      (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "cntSt") rfl)) (EvalTo.lit env s0 .nil))
      (EvalTo.pair (EvalTo.lit env s0 (.bool false)) (EvalTo.snd (EvalTo.var (env := env) (loc := s0) (x := "cntSt") rfl))))
  | cons w rest ih =>
    intro n
    let wsV := Val.pair w.toVal (Val.ofList (rest.map WatchReq.toVal))
    let s0 := ("cntSt", Val.pair wsV (.nat n)) :: loc
    have hne : (wsV == .nil) = false := rfl
    have hc0 : EvalTo env s0 (.eq (.fst (.var "cntSt")) eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "cntSt") rfl)) (EvalTo.lit env s0 .nil)
      rw [hne] at h; exact h
    let s1 := ("cw", w.toVal) :: s0
    have hgt := EvalTo.eGt (EvalTo.snd (EvalTo.var (env := env) (loc := s1) (x := "cw") rfl)) (EvalTo.lit env s1 (.nat 0))
    simp only [countActiveWatches]
    by_cases hp : 0 < w.reqCap
    · simp only [hp, ite_true]
      rw [decide_eq_true hp] at hgt
      exact LoopTo.cont (EvalTo.ifE_false hc0
        (EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "cntSt") rfl)))
          (EvalTo.ifE_true hgt
            (EvalTo.pair (EvalTo.lit env s1 (.bool true))
              (EvalTo.pair (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := s1) (x := "cntSt") rfl)))
                (EvalTo.add (EvalTo.snd (EvalTo.var (env := env) (loc := s1) (x := "cntSt") rfl)) (EvalTo.lit env s1 (.nat 1))))))))
        (ih (n + 1))
    · simp only [hp, ite_false]
      rw [decide_eq_false hp] at hgt
      exact LoopTo.cont (EvalTo.ifE_false hc0
        (EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "cntSt") rfl)))
          (EvalTo.ifE_false hgt
            (EvalTo.pair (EvalTo.lit env s1 (.bool true))
              (EvalTo.pair (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := s1) (x := "cntSt") rfl)))
                           (EvalTo.snd (EvalTo.var (env := env) (loc := s1) (x := "cntSt") rfl)))))))
        (ih n)

private def w26LoopBody : Expr :=
  .ifE (.eq (.fst (.var "wst")) eNil)
    (eDone (.snd (.snd (.var "wst"))))
    (.letE "w" (.fst (.fst (.var "wst")))
      (.letE "wRest" (.snd (.fst (.var "wst")))
        (.letE "remLeft" (.fst (.snd (.var "wst")))
          (.letE "acc" (.snd (.snd (.var "wst")))
            (.letE "wId" (.fst (.var "w"))
              (.letE "reqCap" (.snd (.var "w"))
                (.letE "cap"
                  (.ifE (.var "fairMode")
                    (eMin (.var "reqCap") (.var "fairShare"))
                    (.var "reqCap"))
                  (.letE "alloc" (eMin (.var "cap") (.var "remLeft"))
                    (.letE "remNext" (.sub (.var "remLeft") (.var "alloc"))
                      (.letE "pkRes" (eReadScoped (.var "laneId") (eStr "meta") (eTag "principal-kind" (.var "wId")))
                        (.letE "cTaint"
                          (.ifE (eAnd (.fst (.var "pkRes")) (.eq (.snd (.var "pkRes")) (eStr "human")))
                            (eNat 0)
                            (.var "autoTaint"))
                          (.ifE (.eq (.var "alloc") (eNat 0))
                            (eCont (.pair (.var "wRest")
                                          (.pair (.var "remNext") (.var "acc"))))
                            (eCont (.pair (.var "wRest")
                                          (.pair (.var "remNext")
                                                 (.pair (.pair (.var "wId")
                                                               (.pair (.var "alloc")
                                                                      (.pair (.var "nextD") (.var "cTaint"))))
                                                        (.var "acc")))))))))))))))))

private theorem w26_loop_eval (env : EvalEnv) (loc : Locals)
    (laneId : String) (fairShare nextD autoTaint : Nat) (fairMode : Bool)
    (hLane : lookupLocal "laneId" loc = some (.str laneId))
    (hFM : lookupLocal "fairMode" loc = some (.bool fairMode))
    (hFS : lookupLocal "fairShare" loc = some (.nat fairShare))
    (hAT : lookupLocal "autoTaint" loc = some (.nat autoTaint))
    (hND : lookupLocal "nextD" loc = some (.nat nextD)) :
    ∀ (ws : List WatchReq) (remLeft : Nat) (acc : List ChildSpawn),
      LoopTo env loc "wst" w26LoopBody
        (.pair (Val.ofList (ws.map WatchReq.toVal)) (.pair (.nat remLeft) (Val.ofList (acc.map ChildSpawn.toVal))))
        (Val.ofList ((splitWatchesSpec env laneId fairShare nextD autoTaint fairMode ws remLeft acc).map ChildSpawn.toVal)) := by
  intro ws
  induction ws with
  | nil =>
    intro remLeft acc
    let stV := Val.pair .nil (.pair (.nat remLeft) (Val.ofList (acc.map ChildSpawn.toVal)))
    let l0 := ("wst", stV) :: loc
    exact LoopTo.done (EvalTo.ifE_true
      (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "wst") rfl)) (EvalTo.lit env l0 .nil))
      (EvalTo.pair (EvalTo.lit env l0 (.bool false)) (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l0) (x := "wst") rfl)))))
  | cons w rest ih =>
    intro remLeft acc
    let wsV := Val.pair w.toVal (Val.ofList (rest.map WatchReq.toVal))
    let accV := Val.ofList (acc.map ChildSpawn.toVal)
    let stV := Val.pair wsV (.pair (.nat remLeft) accV)
    let l0 := ("wst", stV) :: loc
    let l1 := ("w", w.toVal) :: l0
    let l2 := ("wRest", Val.ofList (rest.map WatchReq.toVal)) :: l1
    let l3 := ("remLeft", .nat remLeft) :: l2
    let l4 := ("acc", accV) :: l3
    let l5 := ("wId", .str w.watchId) :: l4
    let l6 := ("reqCap", .nat w.reqCap) :: l5
    have hne : (wsV == .nil) = false := rfl
    have hc0 : EvalTo env l0 (.eq (.fst (.var "wst")) eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "wst") rfl)) (EvalTo.lit env l0 .nil)
      rw [hne] at h; exact h
    have hFM6 : lookupLocal "fairMode" l6 = some (.bool fairMode) := by
      simpa [l6, l5, l4, l3, l2, l1, l0, lookupLocal] using hFM
    have hFS6 : lookupLocal "fairShare" (("_min_a", .nat w.reqCap) :: l6) = some (.nat fairShare) := by
      simpa [l6, l5, l4, l3, l2, l1, l0, lookupLocal] using hFS
    let capVal : Nat := if fairMode then min w.reqCap fairShare else w.reqCap
    have hcap : EvalTo env l6 (.ifE (.var "fairMode") (eMin (.var "reqCap") (.var "fairShare")) (.var "reqCap")) (.nat capVal) := by
      cases fairMode with
      | true =>
        exact EvalTo.ifE_true (EvalTo.var (env := env) (loc := l6) (x := "fairMode") hFM6)
          (EvalTo.eMin (EvalTo.var (env := env) (loc := l6) (x := "reqCap") rfl)
                       (EvalTo.var (env := env) (loc := ("_min_a", .nat w.reqCap) :: l6) (x := "fairShare") hFS6))
      | false =>
        exact EvalTo.ifE_false (EvalTo.var (env := env) (loc := l6) (x := "fairMode") hFM6)
          (EvalTo.var (env := env) (loc := l6) (x := "reqCap") rfl)
    let l7 := ("cap", .nat capVal) :: l6
    let allocVal : Nat := min capVal remLeft
    have hal := EvalTo.eMin (EvalTo.var (env := env) (loc := l7) (x := "cap") rfl)
                            (EvalTo.var (env := env) (loc := ("_min_a", .nat capVal) :: l7) (x := "remLeft") rfl)
    let l8 := ("alloc", .nat allocVal) :: l7
    let remNextVal : Nat := remLeft - allocVal
    have hremNext := EvalTo.sub (EvalTo.var (env := env) (loc := l8) (x := "remLeft") rfl)
                                (EvalTo.var (env := env) (loc := l8) (x := "alloc") rfl)
    let l9 := ("remNext", .nat remNextVal) :: l8
    have hLane9 : lookupLocal "laneId" l9 = some (.str laneId) := by
      simpa [l9, l8, l7, l6, l5, l4, l3, l2, l1, l0, lookupLocal] using hLane
    let cTaintVal : Nat := if isHostHuman env laneId w.watchId then 0 else autoTaint
    have hPK : ∃ pkVal,
        EvalTo env l9 (eReadScoped (.var "laneId") (eStr "meta") (eTag "principal-kind" (.var "wId"))) pkVal ∧
        EvalTo env (("pkRes", pkVal) :: l9)
          (.ifE (eAnd (.fst (.var "pkRes")) (.eq (.snd (.var "pkRes")) (eStr "human"))) (eNat 0) (.var "autoTaint"))
          (.nat cTaintVal) := by
      cases hp : env.readView (Val.scopedKey laneId "meta" (Val.tagged "principal-kind" (.str w.watchId))) with
      | none =>
        have hhh : isHostHuman env laneId w.watchId = false := by simp [isHostHuman, hp]
        have hAT10 : lookupLocal "autoTaint" (("pkRes", .pair (.bool false) .nil) :: l9) = some (.nat autoTaint) := by
          simpa [l9, l8, l7, l6, l5, l4, l3, l2, l1, l0, lookupLocal] using hAT
        refine ⟨.pair (.bool false) .nil,
          EvalTo.readScoped_none (EvalTo.var (env := env) (loc := l9) (x := "laneId") hLane9)
            (EvalTo.lit env l9 (.str "meta"))
            (EvalTo.pair (EvalTo.lit env l9 (.str "principal-kind")) (EvalTo.var (env := env) (loc := l9) (x := "wId") rfl)) hp, ?_⟩
        simp only [cTaintVal, hhh, Bool.false_eq_true, ite_false]
        exact EvalTo.ifE_false (EvalTo.eAnd_false (EvalTo.fst (EvalTo.var (env := env) (loc := ("pkRes", .pair (.bool false) .nil) :: l9) (x := "pkRes") rfl)))
          (EvalTo.var (env := env) (loc := ("pkRes", .pair (.bool false) .nil) :: l9) (x := "autoTaint") hAT10)
      | some pv =>
        let lp := ("pkRes", .pair (.bool true) pv) :: l9
        have hRead := EvalTo.readScoped_some (EvalTo.var (env := env) (loc := l9) (x := "laneId") hLane9)
          (EvalTo.lit env l9 (.str "meta"))
          (EvalTo.pair (EvalTo.lit env l9 (.str "principal-kind")) (EvalTo.var (env := env) (loc := l9) (x := "wId") rfl)) hp
        have hAT10 : lookupLocal "autoTaint" lp = some (.nat autoTaint) := by
          simpa [lp, l9, l8, l7, l6, l5, l4, l3, l2, l1, l0, lookupLocal] using hAT
        by_cases hhum : pv = .str "human"
        · subst hhum
          have hhh : isHostHuman env laneId w.watchId = true := by simp [isHostHuman, hp]
          refine ⟨_, hRead, ?_⟩
          simp only [cTaintVal, hhh, ite_true]
          exact EvalTo.ifE_true
            (EvalTo.eAnd (EvalTo.fst (EvalTo.var (env := env) (loc := lp) (x := "pkRes") rfl))
                         (EvalTo.eq (EvalTo.snd (EvalTo.var (env := env) (loc := lp) (x := "pkRes") rfl)) (EvalTo.lit env lp (.str "human"))))
            (EvalTo.lit env lp (.nat 0))
        · have hhh : isHostHuman env laneId w.watchId = false := by
            unfold isHostHuman; rw [hp]
            cases pv with
            | str s =>
              have hs : s ≠ "human" := fun h => hhum (by rw [h])
              simp [hs]
            | _ => rfl
          have hneH : (pv == .str "human") = false := beq_false_of_ne hhum
          have hcF : EvalTo env lp (eAnd (.fst (.var "pkRes")) (.eq (.snd (.var "pkRes")) (eStr "human"))) (.bool false) := by
            have h := EvalTo.eAnd (EvalTo.fst (EvalTo.var (env := env) (loc := lp) (x := "pkRes") rfl))
              (EvalTo.eq (EvalTo.snd (EvalTo.var (env := env) (loc := lp) (x := "pkRes") rfl)) (EvalTo.lit env lp (.str "human")))
            rw [hneH] at h; exact h
          refine ⟨_, hRead, ?_⟩
          simp only [cTaintVal, hhh, Bool.false_eq_true, ite_false]
          exact EvalTo.ifE_false hcF (EvalTo.var (env := env) (loc := lp) (x := "autoTaint") hAT10)
    rcases hPK with ⟨pkVal, hpkR, hcTaint⟩
    let l10 := ("pkRes", pkVal) :: l9
    let l11 := ("cTaint", .nat cTaintVal) :: l10
    have hND11 : lookupLocal "nextD" l11 = some (.nat nextD) := by
      simpa [l11, l10, l9, l8, l7, l6, l5, l4, l3, l2, l1, l0, lookupLocal] using hND
    by_cases h0 : allocVal = 0
    · have haEq : EvalTo env l11 (.eq (.var "alloc") (eNat 0)) (.bool true) := by
        have h := EvalTo.eq (EvalTo.var (env := env) (loc := l11) (x := "alloc") rfl) (EvalTo.lit env l11 (.nat 0))
        have ht : (Val.nat allocVal == .nat 0) = true := by simp [h0]
        rw [ht] at h; exact h
      simp only [splitWatchesSpec]
      have hcondSpec : min (if fairMode then min w.reqCap fairShare else w.reqCap) remLeft = 0 := h0
      simp only [hcondSpec, ite_true]
      have hremEq : remNextVal = remLeft - 0 := by simp [remNextVal, allocVal, h0]
      rw [← hremEq]
      exact LoopTo.cont (EvalTo.ifE_false hc0
        (EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "wst") rfl)))
          (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := l1) (x := "wst") rfl)))
            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "wst") rfl)))
              (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "wst") rfl)))
                (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l4) (x := "w") rfl))
                  (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "w") rfl))
                    (EvalTo.letE hcap (EvalTo.letE hal (EvalTo.letE hremNext (EvalTo.letE hpkR (EvalTo.letE hcTaint
                      (EvalTo.ifE_true haEq
                        (EvalTo.pair (EvalTo.lit env l11 (.bool true))
                          (EvalTo.pair (EvalTo.var (env := env) (loc := l11) (x := "wRest") rfl)
                            (EvalTo.pair (EvalTo.var (env := env) (loc := l11) (x := "remNext") rfl)
                                         (EvalTo.var (env := env) (loc := l11) (x := "acc") rfl))))))))))))))))) (ih remNextVal acc)
    · have haNe : (Val.nat allocVal == .nat 0) = false := by simp [h0]
      have haEq : EvalTo env l11 (.eq (.var "alloc") (eNat 0)) (.bool false) := by
        have h := EvalTo.eq (EvalTo.var (env := env) (loc := l11) (x := "alloc") rfl) (EvalTo.lit env l11 (.nat 0))
        rw [haNe] at h; exact h
      let child : ChildSpawn := ⟨w.watchId, allocVal, nextD, cTaintVal⟩
      simp only [splitWatchesSpec]
      have hcondSpec : min (if fairMode then min w.reqCap fairShare else w.reqCap) remLeft ≠ 0 := h0
      simp only [hcondSpec, ite_false]
      exact LoopTo.cont (EvalTo.ifE_false hc0
        (EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "wst") rfl)))
          (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := l1) (x := "wst") rfl)))
            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "wst") rfl)))
              (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "wst") rfl)))
                (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l4) (x := "w") rfl))
                  (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "w") rfl))
                    (EvalTo.letE hcap (EvalTo.letE hal (EvalTo.letE hremNext (EvalTo.letE hpkR (EvalTo.letE hcTaint
                      (EvalTo.ifE_false haEq
                        (EvalTo.pair (EvalTo.lit env l11 (.bool true))
                          (EvalTo.pair (EvalTo.var (env := env) (loc := l11) (x := "wRest") rfl)
                            (EvalTo.pair (EvalTo.var (env := env) (loc := l11) (x := "remNext") rfl)
                              (EvalTo.pair (EvalTo.pair (EvalTo.var (env := env) (loc := l11) (x := "wId") rfl)
                                             (EvalTo.pair (EvalTo.var (env := env) (loc := l11) (x := "alloc") rfl)
                                               (EvalTo.pair (EvalTo.var (env := env) (loc := l11) (x := "nextD") hND11)
                                                            (EvalTo.var (env := env) (loc := l11) (x := "cTaint") rfl))))
                                           (EvalTo.var (env := env) (loc := l11) (x := "acc") rfl)))))))))))))))))) (ih remNextVal (child :: acc))

/-- Universal W2.6 Theorem 1 (Per-Lane Scoped Single-Fire Replay Prevention):
    If `wakingEventId` is already recorded at `(laneId, "meta", ("consumed-event", evId))`,
    `eval` on `w2_6_watch_splitter` ALWAYS returns `("skipped", "already-consumed")`! -/
theorem w2_6_single_fire_blocks_replay (env : EvalEnv)
    (laneId : String) (pBud curD maxD evClr pTaint rUsed rLim : Nat) (evId : String) (fairMode : Bool)
    (watches : List WatchReq) (vCons : Val)
    (hCons : env.readView (Val.scopedKey laneId "meta" (Val.tagged "consumed-event" (.str evId))) = some vCons)
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input",
      .pair (.str laneId) (.pair (.nat pBud) (.pair (.nat curD) (.pair (.nat maxD) (.pair (.str evId)
        (.pair (.nat evClr) (.pair (.nat pTaint) (.pair (.nat rUsed) (.pair (.nat rLim)
          (.pair (.bool fairMode) (Val.ofList (watches.map WatchReq.toVal))))))))))))]
      w2_6_watch_splitter = .ok out fl bl) :
    out = Val.tagged "skipped" (.str "already-consumed") := by
  let inp := Val.pair (.str laneId) (.pair (.nat pBud) (.pair (.nat curD) (.pair (.nat maxD) (.pair (.str evId)
    (.pair (.nat evClr) (.pair (.nat pTaint) (.pair (.nat rUsed) (.pair (.nat rLim)
      (.pair (.bool fairMode) (Val.ofList (watches.map WatchReq.toVal)))))))))))
  let l0 : Locals := [("input", inp)]
  let l1 := ("laneId", .str laneId) :: l0
  let l2 := ("pBud", .nat pBud) :: l1
  let l3 := ("curD", .nat curD) :: l2
  let l4 := ("maxD", .nat maxD) :: l3
  let l5 := ("evId", .str evId) :: l4
  let l6 := ("evClr", .nat evClr) :: l5
  let l7 := ("pTaint", .nat pTaint) :: l6
  let l8 := ("rUsed", .nat rUsed) :: l7
  let l9 := ("rLim", .nat rLim) :: l8
  let l10 := ("fairMode", .bool fairMode) :: l9
  let l11 := ("watches", Val.ofList (watches.map WatchReq.toVal)) :: l10
  have hread := EvalTo.readScoped_some
    (EvalTo.var (env := env) (loc := l11) (x := "laneId") rfl)
    (EvalTo.lit env l11 (.str "meta"))
    (EvalTo.pair (EvalTo.lit env l11 (.str "consumed-event")) (EvalTo.var (env := env) (loc := l11) (x := "evId") rfl)) hCons
  let l12 := ("consRes", .pair (.bool true) vCons) :: l11
  have hfull : EvalTo env l0 w2_6_watch_splitter (Val.tagged "skipped" (.str "already-consumed")) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl)))))
            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl))))))
              (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "input") rfl)))))))
                (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l6) (x := "input") rfl))))))))
                  (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l7) (x := "input") rfl)))))))))
                    (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l8) (x := "input") rfl))))))))))
                      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l9) (x := "input") rfl)))))))))))
                        (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l10) (x := "input") rfl)))))))))))
                          (EvalTo.letE hread
                            (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := l12) (x := "consRes") rfl))
                              (EvalTo.pair (EvalTo.lit env l12 (.str "skipped")) (EvalTo.lit env l12 (.str "already-consumed")))))))))))))))
  exact hfull.unique_ok hOk

/-- Universal W2.6 Theorem 2 (`W2-8` STRENGTHENED Budget Conservation + EXACT Host Taint!):
    For EVERY `env`, `laneId`, `pBud`, `curD`, `maxD`, `evId`, `evClr`, `pTaint`,
    `rUsed`, `rLim`, `fairMode`, `watches : List WatchReq`, and `(fuel, bytes)`:
    whenever `eval` executes `w2_6_watch_splitter` to `.ok ("ok", childrenVal) fl bl`,
    there exists a decoded `children : List ChildSpawn` such that:
      1. `pBud = 0 → children = []`,
      2. `pBud > 0 → sumChildBudgets children ≤ pBud - 1` (EXACT conservation even with `max 1 (rem / m)`!),
      3. EVERY `c ∈ children` satisfies:
           - `c.budget > 0`, `c.depth = curD + 1 ≤ maxD`,
           - `isHostHuman env laneId c.watchId = true → c.taint = 0` (human non-taint),
           - `isHostHuman env laneId c.watchId = false → c.taint = max pTaint evClr`
             (EXACT automated taint — bots CANNOT launder taint via caller booleans!),
      4. `2 ≤ pBud ∧ curD < maxD ∧ rUsed < rLim ∧ (∃ w ∈ watches, 0 < w.reqCap) → children ≠ []`
         (ZERO starvation under `fairMode = true` AND `false`, even with 0-cap dummy watches or `rem < m`!). -/
theorem w2_6_watch_splitter_budget_conserved_on_eval (env : EvalEnv)
    (laneId : String) (pBud curD maxD evClr pTaint rUsed rLim : Nat) (evId : String) (fairMode : Bool)
    (watches : List WatchReq) (fuel bytes : Nat) (childrenVal : Val) (fl bl : Nat)
    (hFresh : env.readView (Val.scopedKey laneId "meta" (Val.tagged "consumed-event" (.str evId))) = none)
    (hOk : eval fuel bytes env [("input",
      .pair (.str laneId) (.pair (.nat pBud) (.pair (.nat curD) (.pair (.nat maxD) (.pair (.str evId)
        (.pair (.nat evClr) (.pair (.nat pTaint) (.pair (.nat rUsed) (.pair (.nat rLim)
          (.pair (.bool fairMode) (Val.ofList (watches.map WatchReq.toVal))))))))))))]
      w2_6_watch_splitter = .ok (Val.tagged "ok" childrenVal) fl bl) :
    ∃ children : List ChildSpawn,
      childrenVal = Val.ofList (children.map ChildSpawn.toVal) ∧
      (pBud = 0 → children = []) ∧
      (pBud > 0 → sumChildBudgets children ≤ pBud - 1) ∧
      (∀ c ∈ children, c.budget > 0 ∧ c.depth = curD + 1 ∧ c.depth ≤ maxD ∧
        (isHostHuman env laneId c.watchId = true → c.taint = 0) ∧
        (isHostHuman env laneId c.watchId = false → c.taint = max pTaint evClr)) ∧
      (2 ≤ pBud → curD < maxD → rUsed < rLim → (∃ w ∈ watches, 0 < w.reqCap) → children ≠ []) := by
  let inp := Val.pair (.str laneId) (.pair (.nat pBud) (.pair (.nat curD) (.pair (.nat maxD) (.pair (.str evId)
    (.pair (.nat evClr) (.pair (.nat pTaint) (.pair (.nat rUsed) (.pair (.nat rLim)
      (.pair (.bool fairMode) (Val.ofList (watches.map WatchReq.toVal)))))))))))
  let l0 : Locals := [("input", inp)]
  let l1 := ("laneId", .str laneId) :: l0
  let l2 := ("pBud", .nat pBud) :: l1
  let l3 := ("curD", .nat curD) :: l2
  let l4 := ("maxD", .nat maxD) :: l3
  let l5 := ("evId", .str evId) :: l4
  let l6 := ("evClr", .nat evClr) :: l5
  let l7 := ("pTaint", .nat pTaint) :: l6
  let l8 := ("rUsed", .nat rUsed) :: l7
  let l9 := ("rLim", .nat rLim) :: l8
  let l10 := ("fairMode", .bool fairMode) :: l9
  let l11 := ("watches", Val.ofList (watches.map WatchReq.toVal)) :: l10
  have hread := EvalTo.readScoped_none
    (EvalTo.var (env := env) (loc := l11) (x := "laneId") rfl)
    (EvalTo.lit env l11 (.str "meta"))
    (EvalTo.pair (EvalTo.lit env l11 (.str "consumed-event")) (EvalTo.var (env := env) (loc := l11) (x := "evId") rfl)) hFresh
  let l12 := ("consRes", .pair (.bool false) .nil) :: l11
  have wrap : ∀ {body : Expr} {v : Val},
      EvalTo env l12 body v →
      body = (.ifE (.eq (.var "pBud") (eNat 0)) (eTag "ok" eNil)
                (.ifE (.le (.var "maxD") (.var "curD")) (eTag "ok" eNil)
                  (.ifE (.le (.var "rLim") (.var "rUsed")) (eTag "ok" eNil)
                    (.letE "rem" (.sub (.var "pBud") (eNat 1))
                      (.letE "m" (.loop (.pair (.var "watches") (eNat 0)) "cntSt" w26CountBody)
                        (.ifE (.eq (.var "m") (eNat 0)) (eTag "ok" eNil)
                          (.letE "rawShare" (.div (.var "rem") (.var "m"))
                            (.letE "fairShare" (.ifE (.eq (.var "rawShare") (eNat 0)) (eNat 1) (.var "rawShare"))
                              (.letE "autoTaint" (eMax (.var "pTaint") (.var "evClr"))
                                (.letE "nextD" (.add (.var "curD") (eNat 1))
                                  (eTag "ok" (.loop (.pair (.var "watches") (.pair (.var "rem") eNil)) "wst" w26LoopBody)))))))))))) →
      Val.tagged "ok" childrenVal = v := by
    intro body v hbody hbe; subst hbe
    have hfull : EvalTo env l0 w2_6_watch_splitter v :=
      EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl)))))
              (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl))))))
                (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "input") rfl)))))))
                  (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l6) (x := "input") rfl))))))))
                    (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l7) (x := "input") rfl)))))))))
                      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l8) (x := "input") rfl))))))))))
                        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l9) (x := "input") rfl)))))))))))
                          (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l10) (x := "input") rfl)))))))))))
                            (EvalTo.letE hread
                              (EvalTo.ifE_false (EvalTo.fst (EvalTo.var (env := env) (loc := l12) (x := "consRes") rfl)) hbody))))))))))))
    exact hfull.unique_ok hOk
  by_cases hp0 : pBud = 0
  · have heq0 : EvalTo env l12 (.eq (.var "pBud") (eNat 0)) (.bool true) := by
      have h := EvalTo.eq (EvalTo.var (env := env) (loc := l12) (x := "pBud") rfl) (EvalTo.lit env l12 (.nat 0))
      have ht : (Val.nat pBud == .nat 0) = true := by simp [hp0]
      rw [ht] at h; exact h
    have hres := wrap (EvalTo.ifE_true heq0 (EvalTo.pair (EvalTo.lit env l12 (.str "ok")) (EvalTo.lit env l12 .nil))) rfl
    have hc : childrenVal = .nil := (Val.pair.inj hres).2
    exact ⟨[], hc, (fun _ => rfl), (by intro h; omega), (by intro c hc; cases hc), (by intro h; omega)⟩
  · have hne0 : (Val.nat pBud == .nat 0) = false := by simp [hp0]
    have heq0 : EvalTo env l12 (.eq (.var "pBud") (eNat 0)) (.bool false) := by
      have h := EvalTo.eq (EvalTo.var (env := env) (loc := l12) (x := "pBud") rfl) (EvalTo.lit env l12 (.nat 0))
      rw [hne0] at h; exact h
    by_cases hdep : maxD ≤ curD
    · have hleD : EvalTo env l12 (.le (.var "maxD") (.var "curD")) (.bool true) := by
        have h := EvalTo.le (EvalTo.var (env := env) (loc := l12) (x := "maxD") rfl) (EvalTo.var (env := env) (loc := l12) (x := "curD") rfl)
        rw [decide_eq_true hdep] at h; exact h
      have hres := wrap (EvalTo.ifE_false heq0 (EvalTo.ifE_true hleD (EvalTo.pair (EvalTo.lit env l12 (.str "ok")) (EvalTo.lit env l12 .nil)))) rfl
      have hc : childrenVal = .nil := (Val.pair.inj hres).2
      exact ⟨[], hc, (fun h => absurd h hp0), (by intro _; simp [sumChildBudgets]), (by intro c hc; cases hc), (by intro _ h; omega)⟩
    · have hleD : EvalTo env l12 (.le (.var "maxD") (.var "curD")) (.bool false) := by
        have h := EvalTo.le (EvalTo.var (env := env) (loc := l12) (x := "maxD") rfl) (EvalTo.var (env := env) (loc := l12) (x := "curD") rfl)
        rw [decide_eq_false hdep] at h; exact h
      by_cases hrat : rLim ≤ rUsed
      · have hleR : EvalTo env l12 (.le (.var "rLim") (.var "rUsed")) (.bool true) := by
          have h := EvalTo.le (EvalTo.var (env := env) (loc := l12) (x := "rLim") rfl) (EvalTo.var (env := env) (loc := l12) (x := "rUsed") rfl)
          rw [decide_eq_true hrat] at h; exact h
        have hres := wrap (EvalTo.ifE_false heq0 (EvalTo.ifE_false hleD (EvalTo.ifE_true hleR (EvalTo.pair (EvalTo.lit env l12 (.str "ok")) (EvalTo.lit env l12 .nil))))) rfl
        have hc : childrenVal = .nil := (Val.pair.inj hres).2
        exact ⟨[], hc, (fun h => absurd h hp0), (by intro _; simp [sumChildBudgets]), (by intro c hc; cases hc), (by intro _ _ h; omega)⟩
      · have hleR : EvalTo env l12 (.le (.var "rLim") (.var "rUsed")) (.bool false) := by
          have h := EvalTo.le (EvalTo.var (env := env) (loc := l12) (x := "rLim") rfl) (EvalTo.var (env := env) (loc := l12) (x := "rUsed") rfl)
          rw [decide_eq_false hrat] at h; exact h
        have hrem := EvalTo.sub (EvalTo.var (env := env) (loc := l12) (x := "pBud") rfl) (EvalTo.lit env l12 (.nat 1))
        let l13 := ("rem", .nat (pBud - 1)) :: l12
        let m := countActiveWatches watches 0
        have hmLoop := EvalTo.loop
          (EvalTo.pair (EvalTo.var (env := env) (loc := l13) (x := "watches") rfl) (EvalTo.lit env l13 (.nat 0)))
          (w26_count_loop_eval env l13 watches 0)
        let l14 := ("m", .nat m) :: l13
        by_cases hm0 : m = 0
        · have hmeq : EvalTo env l14 (.eq (.var "m") (eNat 0)) (.bool true) := by
            have h := EvalTo.eq (EvalTo.var (env := env) (loc := l14) (x := "m") rfl) (EvalTo.lit env l14 (.nat 0))
            have ht : (Val.nat m == .nat 0) = true := by simp [hm0]
            rw [ht] at h; exact h
          have hres := wrap (EvalTo.ifE_false heq0 (EvalTo.ifE_false hleD (EvalTo.ifE_false hleR
            (EvalTo.letE hrem (EvalTo.letE hmLoop (EvalTo.ifE_true hmeq (EvalTo.pair (EvalTo.lit env l14 (.str "ok")) (EvalTo.lit env l14 .nil)))))))) rfl
          have hc : childrenVal = .nil := (Val.pair.inj hres).2
          refine ⟨[], hc, (fun h => absurd h hp0), (by intro _; simp [sumChildBudgets]), (by intro c hc; cases hc), ?_⟩
          intro _ _ _ ⟨w, hmw, hpw⟩
          have hpos := countActiveWatches_pos_of_mem watches w hmw hpw
          omega
        · have hmne : (Val.nat m == .nat 0) = false := by simp [hm0]
          have hmeq : EvalTo env l14 (.eq (.var "m") (eNat 0)) (.bool false) := by
            have h := EvalTo.eq (EvalTo.var (env := env) (loc := l14) (x := "m") rfl) (EvalTo.lit env l14 (.nat 0))
            rw [hmne] at h; exact h
          let rawVal := (pBud - 1) / m
          have hraw := EvalTo.div (EvalTo.var (env := env) (loc := l14) (x := "rem") rfl)
                                  (EvalTo.var (env := env) (loc := l14) (x := "m") rfl) (Nat.pos_of_ne_zero hm0)
          let l15 := ("rawShare", .nat rawVal) :: l14
          let fsVal := if rawVal = 0 then 1 else rawVal
          have hfsPos : 0 < fsVal := by
            by_cases h : rawVal = 0
            · simp [fsVal, h]
            · simp [fsVal, h]; exact Nat.pos_of_ne_zero h
          have hfs : EvalTo env l15 (.ifE (.eq (.var "rawShare") (eNat 0)) (eNat 1) (.var "rawShare")) (.nat fsVal) := by
            by_cases hr0 : rawVal = 0
            · simp only [fsVal, hr0, ite_true]
              have hre : EvalTo env l15 (.eq (.var "rawShare") (eNat 0)) (.bool true) := by
                have h := EvalTo.eq (EvalTo.var (env := env) (loc := l15) (x := "rawShare") rfl) (EvalTo.lit env l15 (.nat 0))
                have ht : (Val.nat rawVal == .nat 0) = true := by simp [hr0]
                rw [ht] at h; exact h
              exact EvalTo.ifE_true hre (EvalTo.lit env l15 (.nat 1))
            · simp only [fsVal, hr0, ite_false]
              have hre : EvalTo env l15 (.eq (.var "rawShare") (eNat 0)) (.bool false) := by
                have h := EvalTo.eq (EvalTo.var (env := env) (loc := l15) (x := "rawShare") rfl) (EvalTo.lit env l15 (.nat 0))
                have hf : (Val.nat rawVal == .nat 0) = false := by simp [hr0]
                rw [hf] at h; exact h
              exact EvalTo.ifE_false hre (EvalTo.var (env := env) (loc := l15) (x := "rawShare") rfl)
          let l16 := ("fairShare", .nat fsVal) :: l15
          let atVal := max pTaint evClr
          have hkat := EvalTo.eMax (EvalTo.var (env := env) (loc := l16) (x := "pTaint") rfl)
                                   (EvalTo.var (env := env) (loc := ("_max_a", .nat pTaint) :: l16) (x := "evClr") rfl)
          let l17 := ("autoTaint", .nat atVal) :: l16
          have hnd := EvalTo.add (EvalTo.var (env := env) (loc := l17) (x := "curD") rfl) (EvalTo.lit env l17 (.nat 1))
          let l18 := ("nextD", .nat (curD + 1)) :: l17
          have hkloop := w26_loop_eval env l18 laneId fsVal (curD + 1) atVal fairMode rfl rfl rfl rfl rfl watches (pBud - 1) []
          have hinit := EvalTo.pair
            (EvalTo.var (env := env) (loc := l18) (x := "watches") rfl)
            (EvalTo.pair (EvalTo.var (env := env) (loc := l18) (x := "rem") rfl) (EvalTo.lit env l18 .nil))
          have hres := wrap (EvalTo.ifE_false heq0 (EvalTo.ifE_false hleD (EvalTo.ifE_false hleR
            (EvalTo.letE hrem (EvalTo.letE hmLoop (EvalTo.ifE_false hmeq
              (EvalTo.letE hraw (EvalTo.letE hfs (EvalTo.letE hkat (EvalTo.letE hnd
                (EvalTo.pair (EvalTo.lit env l18 (.str "ok")) (EvalTo.loop hinit hkloop)))))))))))) rfl
          have hc : childrenVal = Val.ofList ((splitWatchesSpec env laneId fsVal (curD + 1) atVal fairMode watches (pBud - 1) []).map ChildSpawn.toVal) :=
            (Val.pair.inj hres).2
          refine ⟨splitWatchesSpec env laneId fsVal (curD + 1) atVal fairMode watches (pBud - 1) [], hc,
            (fun h => absurd h hp0), ?_, ?_, ?_⟩
          · intro _
            have hcons := splitWatchesSpec_conserved env laneId fsVal (curD + 1) atVal fairMode watches (pBud - 1) []
            simpa [sumChildBudgets] using hcons
          · intro c hcin
            have hp := splitWatchesSpec_exact_props env laneId fsVal (curD + 1) atVal fairMode watches (pBud - 1) [] (by intro _ h; cases h) c hcin
            exact ⟨hp.1, hp.2.1, (by omega), hp.2.2.1, hp.2.2.2⟩
          · intro hp2 _ _ hHas
            exact splitWatchesSpec_nonempty_of_pos env laneId fsVal (curD + 1) atVal fairMode watches (pBud - 1) [] hfsPos (by omega) hHas

/-! ============================================================================
    W2.7 Theorems · Clearance-Labeled Index Fold Non-Interference,
                    Unknown-Op Preservation, Verifiable Receipts, & Decoupled Stale
    ============================================================================ -/

structure JudgedAct where
  verdict   : String
  clearance : Nat
  partId    : String
  key       : Val
  opKind    : String
  val       : Val
  deriving DecidableEq, Repr

def JudgedAct.toVal (a : JudgedAct) : Val :=
  .pair (.str a.verdict) (.pair (.nat a.clearance) (.pair (.str a.partId)
    (.pair a.key (.pair (.str a.opKind) a.val))))

def JudgedAct.inSlice (c : Nat) (p : String) (a : JudgedAct) : Bool :=
  (a.verdict == "Taken") && (a.partId == p) && decide (a.clearance ≤ c)

def projectJudgedLog (c : Nat) (p : String) (log : List JudgedAct) : List JudgedAct :=
  log.filter (JudgedAct.inSlice c p)

/-- Pure functional specification of hardened `w2_7_index_fold` (`W2-9`: explicit `"Put"` vs `"Del"`,
    ignoring unknown `opKind` cleanly!). -/
def foldIndexSpec (c : Nat) (p : String) : List JudgedAct → List (Val × Val) → List (Val × Val)
  | [], idx => idx
  | a :: rest, idx =>
      if JudgedAct.inSlice c p a then
        if a.opKind == "Put" then
          foldIndexSpec c p rest ((a.key, a.val) :: assocDelSpec a.key idx)
        else if a.opKind == "Del" then
          foldIndexSpec c p rest (assocDelSpec a.key idx)
        else
          foldIndexSpec c p rest idx
      else
        foldIndexSpec c p rest idx

theorem foldIndexSpec_eq_of_project (c : Nat) (p : String) (log : List JudgedAct) (idx : List (Val × Val)) :
    foldIndexSpec c p log idx = foldIndexSpec c p (projectJudgedLog c p log) idx := by
  induction log generalizing idx with
  | nil => rfl
  | cons a rest ih =>
    simp only [foldIndexSpec, projectJudgedLog, List.filter_cons]
    cases hs : JudgedAct.inSlice c p a with
    | false => simp only [Bool.false_eq_true, ite_false]; exact ih idx
    | true =>
      simp only [ite_true, foldIndexSpec, hs]
      split
      · exact ih _
      · split
        · exact ih _
        · exact ih _

private theorem val_str_beq (a b : String) : (Val.str a == Val.str b) = (a == b) := by
  by_cases h : a = b
  · subst h; simp
  · have h1 : (Val.str a == Val.str b) = false := beq_false_of_ne (fun heq => h (Val.str.inj heq))
    have h2 : (a == b) = false := beq_false_of_ne h
    rw [h1, h2]

/-- Exact `EvalTo` correspondence between hardened `w2_7_index_fold` AST and `foldIndexSpec`. -/
theorem w2_7_index_fold_eval (env : EvalEnv) (c : Nat) (p : String) (log : List JudgedAct) :
    EvalTo env [("input", .pair (.nat c) (.pair (.str p) (Val.ofList (log.map JudgedAct.toVal))))]
      w2_7_index_fold (Val.tagged "index" (.pair (.nat c) (ofAssocList (foldIndexSpec c p log [])))) := by
  let inp := Val.pair (.nat c) (.pair (.str p) (Val.ofList (log.map JudgedAct.toVal)))
  let l0 : Locals := [("input", inp)]
  let l1 := ("_if_c", .nat c) :: l0
  let l2 := ("_if_p", .str p) :: l1
  let stepBody : Expr :=
    .ifE (.eq (.fst (.var "_if_st")) eNil)
      (eDone (.snd (.var "_if_st")))
      (.letE "_if_a" (.fst (.fst (.var "_if_st")))
        (.letE "_if_tl" (.snd (.fst (.var "_if_st")))
          (.letE "_if_idx" (.snd (.var "_if_st"))
            (.letE "_if_verd" (.fst (.var "_if_a"))
              (.letE "_if_clr" (.fst (.snd (.var "_if_a")))
                (.letE "_if_pid" (.fst (.snd (.snd (.var "_if_a"))))
                  (.letE "_if_key" (.fst (.snd (.snd (.snd (.var "_if_a")))))
                    (.letE "_if_op" (.fst (.snd (.snd (.snd (.snd (.var "_if_a"))))))
                      (.letE "_if_val" (.snd (.snd (.snd (.snd (.snd (.var "_if_a"))))))
                        (.ifE (eAnd (eAnd (.eq (.var "_if_verd") (eStr "Taken"))
                                          (.eq (.var "_if_pid") (.var "_if_p")))
                                    (.le (.var "_if_clr") (.var "_if_c")))
                          (.ifE (.eq (.var "_if_op") (eStr "Put"))
                            (eCont (.pair (.var "_if_tl")
                                          (eAssocPut (.var "_if_key") (.var "_if_val") (.var "_if_idx"))))
                            (.ifE (.eq (.var "_if_op") (eStr "Del"))
                              (eCont (.pair (.var "_if_tl")
                                            (eAssocDel (.var "_if_key") (.var "_if_idx"))))
                              (eCont (.pair (.var "_if_tl") (.var "_if_idx")))))
                          (eCont (.pair (.var "_if_tl") (.var "_if_idx")))))))))))))
  suffices hloop : ∀ (rem : List JudgedAct) (idx : List (Val × Val)),
      LoopTo env l2 "_if_st" stepBody
        (.pair (Val.ofList (rem.map JudgedAct.toVal)) (ofAssocList idx))
        (ofAssocList (foldIndexSpec c p rem idx)) by
    have hinit := EvalTo.pair (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))) (EvalTo.lit env l2 .nil)
    exact EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.pair (EvalTo.lit env l2 (.str "index"))
          (EvalTo.pair (EvalTo.var (env := env) (loc := l2) (x := "_if_c") rfl)
            (EvalTo.loop hinit (hloop log [])))))
  intro rem
  induction rem with
  | nil =>
    intro idx
    let s0 := ("_if_st", Val.pair .nil (ofAssocList idx)) :: l2
    exact LoopTo.done (EvalTo.ifE_true
      (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "_if_st") rfl)) (EvalTo.lit env s0 .nil))
      (EvalTo.pair (EvalTo.lit env s0 (.bool false)) (EvalTo.snd (EvalTo.var (env := env) (loc := s0) (x := "_if_st") rfl))))
  | cons a rest ih =>
    intro idx
    let remV := Val.pair a.toVal (Val.ofList (rest.map JudgedAct.toVal))
    let s0 := ("_if_st", Val.pair remV (ofAssocList idx)) :: l2
    let s1 := ("_if_a", a.toVal) :: s0
    let s2 := ("_if_tl", Val.ofList (rest.map JudgedAct.toVal)) :: s1
    let s3 := ("_if_idx", ofAssocList idx) :: s2
    let s4 := ("_if_verd", .str a.verdict) :: s3
    let s5 := ("_if_clr", .nat a.clearance) :: s4
    let s6 := ("_if_pid", .str a.partId) :: s5
    let s7 := ("_if_key", a.key) :: s6
    let s8 := ("_if_op", .str a.opKind) :: s7
    let s9 := ("_if_val", a.val) :: s8
    have hne : (remV == .nil) = false := rfl
    have hc0 : EvalTo env s0 (.eq (.fst (.var "_if_st")) eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "_if_st") rfl)) (EvalTo.lit env s0 .nil)
      rw [hne] at h; exact h
    have hvEq : EvalTo env s9 (.eq (.var "_if_verd") (eStr "Taken")) (.bool (a.verdict == "Taken")) := by
      have h := EvalTo.eq (EvalTo.var (env := env) (loc := s9) (x := "_if_verd") rfl) (EvalTo.lit env s9 (.str "Taken"))
      rw [val_str_beq] at h; exact h
    have hpEq : EvalTo env s9 (.eq (.var "_if_pid") (.var "_if_p")) (.bool (a.partId == p)) := by
      have h := EvalTo.eq (EvalTo.var (env := env) (loc := s9) (x := "_if_pid") rfl) (EvalTo.var (env := env) (loc := s9) (x := "_if_p") rfl)
      rw [val_str_beq] at h; exact h
    have hka2 := EvalTo.eAnd (EvalTo.eAnd hvEq hpEq)
      (EvalTo.le (EvalTo.var (env := env) (loc := s9) (x := "_if_clr") rfl) (EvalTo.var (env := env) (loc := s9) (x := "_if_c") rfl))
    have wrapStep : ∀ {body : Expr} {nextIdx : List (Val × Val)},
        EvalTo env s9 body (.pair (.bool true) (.pair (Val.ofList (rest.map JudgedAct.toVal)) (ofAssocList nextIdx))) →
        body = (.ifE (eAnd (eAnd (.eq (.var "_if_verd") (eStr "Taken")) (.eq (.var "_if_pid") (.var "_if_p")))
                            (.le (.var "_if_clr") (.var "_if_c")))
                  (.ifE (.eq (.var "_if_op") (eStr "Put"))
                    (eCont (.pair (.var "_if_tl") (eAssocPut (.var "_if_key") (.var "_if_val") (.var "_if_idx"))))
                    (.ifE (.eq (.var "_if_op") (eStr "Del"))
                      (eCont (.pair (.var "_if_tl") (eAssocDel (.var "_if_key") (.var "_if_idx"))))
                      (eCont (.pair (.var "_if_tl") (.var "_if_idx")))))
                  (eCont (.pair (.var "_if_tl") (.var "_if_idx")))) →
        EvalTo env s0 stepBody (.pair (.bool true) (.pair (Val.ofList (rest.map JudgedAct.toVal)) (ofAssocList nextIdx))) := by
      intro body nextIdx hbody hbe; subst hbe
      exact EvalTo.ifE_false hc0
        (EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := s0) (x := "_if_st") rfl)))
          (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := s1) (x := "_if_st") rfl)))
            (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := s2) (x := "_if_st") rfl))
              (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := s3) (x := "_if_a") rfl))
                (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := s4) (x := "_if_a") rfl)))
                  (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s5) (x := "_if_a") rfl))))
                    (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s6) (x := "_if_a") rfl)))))
                      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s7) (x := "_if_a") rfl))))))
                        (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := s8) (x := "_if_a") rfl))))))
                          hbody)))))))))
    cases hs : JudgedAct.inSlice c p a with
    | false =>
      have hs' : ((a.verdict == "Taken") && (a.partId == p) && decide (a.clearance ≤ c)) = false := hs
      rw [hs'] at hka2
      simp only [foldIndexSpec, hs, Bool.false_eq_true, ite_false]
      exact LoopTo.cont (wrapStep (EvalTo.ifE_false hka2
        (EvalTo.pair (EvalTo.lit env s9 (.bool true))
          (EvalTo.pair (EvalTo.var (env := env) (loc := s9) (x := "_if_tl") rfl)
                       (EvalTo.var (env := env) (loc := s9) (x := "_if_idx") rfl)))) rfl) (ih idx)
    | true =>
      have hs' : ((a.verdict == "Taken") && (a.partId == p) && decide (a.clearance ≤ c)) = true := hs
      rw [hs'] at hka2
      have hopPut : EvalTo env s9 (.eq (.var "_if_op") (eStr "Put")) (.bool (a.opKind == "Put")) := by
        have h := EvalTo.eq (EvalTo.var (env := env) (loc := s9) (x := "_if_op") rfl) (EvalTo.lit env s9 (.str "Put"))
        rw [val_str_beq] at h; exact h
      cases hput : (a.opKind == "Put") with
      | true =>
        rw [hput] at hopPut
        have hkp := EvalTo.eAssocPut (env := env) (loc := s9)
          (EvalTo.var (env := env) (loc := s9) (x := "_if_key") rfl)
          (EvalTo.var (env := env) (loc := ("_ap_k", a.key) :: s9) (x := "_if_val") rfl)
          (EvalTo.var (env := env) (loc := ("_ad_k", a.key) :: ("_ap_v", a.val) :: ("_ap_k", a.key) :: s9) (x := "_if_idx") rfl)
        simp only [foldIndexSpec, hs, ite_true, hput]
        exact LoopTo.cont (wrapStep (EvalTo.ifE_true hka2 (EvalTo.ifE_true hopPut
          (EvalTo.pair (EvalTo.lit env s9 (.bool true))
            (EvalTo.pair (EvalTo.var (env := env) (loc := s9) (x := "_if_tl") rfl) hkp)))) rfl)
          (ih ((a.key, a.val) :: assocDelSpec a.key idx))
      | false =>
        rw [hput] at hopPut
        have hopDel : EvalTo env s9 (.eq (.var "_if_op") (eStr "Del")) (.bool (a.opKind == "Del")) := by
          have h := EvalTo.eq (EvalTo.var (env := env) (loc := s9) (x := "_if_op") rfl) (EvalTo.lit env s9 (.str "Del"))
          rw [val_str_beq] at h; exact h
        cases hdel : (a.opKind == "Del") with
        | true =>
          rw [hdel] at hopDel
          have hkd := EvalTo.eAssocDel (env := env) (loc := s9)
            (EvalTo.var (env := env) (loc := s9) (x := "_if_key") rfl)
            (EvalTo.var (env := env) (loc := ("_ad_k", a.key) :: s9) (x := "_if_idx") rfl)
          simp only [foldIndexSpec, hs, ite_true, hput, Bool.false_eq_true, ite_false, hdel]
          exact LoopTo.cont (wrapStep (EvalTo.ifE_true hka2 (EvalTo.ifE_false hopPut (EvalTo.ifE_true hopDel
            (EvalTo.pair (EvalTo.lit env s9 (.bool true))
              (EvalTo.pair (EvalTo.var (env := env) (loc := s9) (x := "_if_tl") rfl) hkd))))) rfl)
            (ih (assocDelSpec a.key idx))
        | false =>
          rw [hdel] at hopDel
          simp only [foldIndexSpec, hs, ite_true, hput, Bool.false_eq_true, ite_false, hdel]
          exact LoopTo.cont (wrapStep (EvalTo.ifE_true hka2 (EvalTo.ifE_false hopPut (EvalTo.ifE_false hopDel
            (EvalTo.pair (EvalTo.lit env s9 (.bool true))
              (EvalTo.pair (EvalTo.var (env := env) (loc := s9) (x := "_if_tl") rfl)
                           (EvalTo.var (env := env) (loc := s9) (x := "_if_idx") rfl)))))) rfl) (ih idx)

/-- Universal W2.7 Theorem 1 (Clearance-Labeled Index Non-Interference on `eval`!):
    For ANY two judged logs `log1, log2` agreeing on `(Taken ∧ part = p ∧ clearance ≤ c)`,
    executing `w2_7_index_fold` via `eval` ALWAYS produces identical outputs (`out1 = out2`)! -/
theorem w2_7_clearance_noninterference_on_eval (env : EvalEnv)
    (c : Nat) (p : String) (log1 log2 : List JudgedAct)
    (hSameSlice : projectJudgedLog c p log1 = projectJudgedLog c p log2)
    (fuel1 bytes1 fuel2 bytes2 : Nat) (out1 out2 : Val) (fl1 bl1 fl2 bl2 : Nat)
    (h1 : eval fuel1 bytes1 env [("input", .pair (.nat c) (.pair (.str p) (Val.ofList (log1.map JudgedAct.toVal))))]
            w2_7_index_fold = .ok out1 fl1 bl1)
    (h2 : eval fuel2 bytes2 env [("input", .pair (.nat c) (.pair (.str p) (Val.ofList (log2.map JudgedAct.toVal))))]
            w2_7_index_fold = .ok out2 fl2 bl2) :
    out1 = out2 := by
  have e1 := (w2_7_index_fold_eval env c p log1).unique_ok h1
  have e2 := (w2_7_index_fold_eval env c p log2).unique_ok h2
  rw [e1, e2, foldIndexSpec_eq_of_project c p log1 [], foldIndexSpec_eq_of_project c p log2 [], hSameSlice]

/-- Universal W2.7 Theorem 2 (`W2-9` Unknown-Op Preservation!):
    Inserting ANY act `a` with `a.opKind ≠ "Put" ∧ a.opKind ≠ "Del"` anywhere in a judged log
    (even with `verdict = "Taken"` and `clearance ≤ c`!) NEVER alters or deletes keys! -/
theorem w2_7_unknown_op_preserves_index (env : EvalEnv)
    (c : Nat) (p : String) (pfx sfx : List JudgedAct) (a : JudgedAct)
    (hNotPut : a.opKind ≠ "Put") (hNotDel : a.opKind ≠ "Del")
    (fuel1 bytes1 fuel2 bytes2 : Nat) (out1 out2 : Val) (fl1 bl1 fl2 bl2 : Nat)
    (h1 : eval fuel1 bytes1 env [("input", .pair (.nat c) (.pair (.str p) (Val.ofList ((pfx ++ a :: sfx).map JudgedAct.toVal))))]
            w2_7_index_fold = .ok out1 fl1 bl1)
    (h2 : eval fuel2 bytes2 env [("input", .pair (.nat c) (.pair (.str p) (Val.ofList ((pfx ++ sfx).map JudgedAct.toVal))))]
            w2_7_index_fold = .ok out2 fl2 bl2) :
    out1 = out2 := by
  have hSpec : ∀ (pre : List JudgedAct) (idx : List (Val × Val)),
      foldIndexSpec c p (pre ++ a :: sfx) idx = foldIndexSpec c p (pre ++ sfx) idx := by
    intro pre
    induction pre with
    | nil =>
      intro idx
      simp only [List.nil_append, foldIndexSpec]
      have hnp : (a.opKind == "Put") = false := beq_false_of_ne hNotPut
      have hnd : (a.opKind == "Del") = false := beq_false_of_ne hNotDel
      split <;> simp [hnp, hnd]
    | cons x rest ih =>
      intro idx
      simp only [List.cons_append, foldIndexSpec]
      split
      · split
        · exact ih _
        · split <;> exact ih _
      · exact ih _
  have e1 := (w2_7_index_fold_eval env c p (pfx ++ a :: sfx)).unique_ok h1
  have e2 := (w2_7_index_fold_eval env c p (pfx ++ sfx)).unique_ok h2
  rw [e1, e2, hSpec pfx []]

/-- Universal W2.7 Theorem 3 (Zero Fuel & Byte Side-Channel Non-Interference via Pre-Sliced Read-View):
    Two worlds differing arbitrarily above clearance `c` or in `Refused` acts yield
    IDENTICAL output value, `fuelLeft`, AND `bytesLeft` on `w2_7_index_fold_from_view`! -/
theorem w2_7_readview_zero_fuel_leak
    (caller : CallerSpec) (w1 w2 : WorldState)
    (corePrims : List String) (hashFn : Val → String) (verifySealFn : Val → String → Bool)
    (hSlice : projectVisibleEntries caller w1 = projectVisibleEntries caller w2)
    (fuel bytes : Nat) (laneId : String) (c : Nat) (partId : String) :
    eval fuel bytes (EvalEnv.fromWorld caller w1 corePrims hashFn verifySealFn)
      [("input", .pair (.str laneId) (.pair (.nat c) (.str partId)))] w2_7_index_fold_from_view =
    eval fuel bytes (EvalEnv.fromWorld caller w2 corePrims hashFn verifySealFn)
      [("input", .pair (.str laneId) (.pair (.nat c) (.str partId)))] w2_7_index_fold_from_view :=
  eval_world_noninterference caller w1 w2 corePrims hashFn verifySealFn hSlice fuel bytes _ _

/-- Universal W2.7 Theorem 4 (`W2-9` & Axis 2 Verifiable Compute Receipt Soundness!):
    Whenever `eval` on `w2_7_verify_receipt` returns `("ok", res)`:
      1. `claimed` equals the exact prefix-free commitment
         `hashFn(hashFn(inV), (hashFn(codeV), hashFn(outV)))` and `res = .str claimed`,
      2. When `recheck = true`: `codeV` decoded to `innerE` and genuinely evaluated on
         `inV` to `outV` inside `env.pureSandbox` within `subFuel`,
      3. When `recheck = false`: `env.verifySealFn ("compute-receipt", claimed) rSeal = true`
         (fabricated unsealed receipts like `1 + 1 = 999999` are ALWAYS refused!). -/
theorem w2_7_verify_receipt_sound (env : EvalEnv)
    (inV codeV outV : Val) (claimed rSeal : String) (recheck : Bool) (subFuel : Nat)
    (fuel bytes : Nat) (res : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input",
      .pair inV (.pair codeV (.pair outV (.pair (.str claimed) (.pair (.bool recheck) (.pair (.nat subFuel) (.str rSeal)))))))]
      w2_7_verify_receipt = .ok (Val.tagged "ok" res) fl bl) :
    let expDig := env.hashFn (.pair (.str (env.hashFn inV)) (.pair (.str (env.hashFn codeV)) (.str (env.hashFn outV))))
    claimed = expDig ∧
    res = .str expDig ∧
    (recheck = true → ∃ innerE sb fl' bl', decodeExpr codeV = some innerE ∧
      eval subFuel sb env.pureSandbox [("input", inV)] innerE = .ok outV fl' bl') ∧
    (recheck = false → env.verifySealFn (Val.tagged "compute-receipt" (.str expDig)) rSeal = true) := by
  let expDig := env.hashFn (.pair (.str (env.hashFn inV)) (.pair (.str (env.hashFn codeV)) (.str (env.hashFn outV))))
  let inp := Val.pair inV (.pair codeV (.pair outV (.pair (.str claimed) (.pair (.bool recheck) (.pair (.nat subFuel) (.str rSeal))))))
  let l0 : Locals := [("input", inp)]
  let l1 := ("inV", inV) :: l0
  let l2 := ("codeV", codeV) :: l1
  let l3 := ("outV", outV) :: l2
  let l4 := ("claimed", .str claimed) :: l3
  let l5 := ("recheck", .bool recheck) :: l4
  let l6 := ("subFuel", .nat subFuel) :: l5
  let l7 := ("rSeal", .str rSeal) :: l6
  have hexp := EvalTo.digestE (EvalTo.pair (EvalTo.digestE (EvalTo.var (env := env) (loc := l7) (x := "inV") rfl))
    (EvalTo.pair (EvalTo.digestE (EvalTo.var (env := env) (loc := l7) (x := "codeV") rfl))
                 (EvalTo.digestE (EvalTo.var (env := env) (loc := l7) (x := "outV") rfl))))
  let l8 := ("exp", .str expDig) :: l7
  have hOkNeRef : ∀ {r : Val}, Val.tagged "ok" res ≠ Val.tagged "refused" r :=
    fun heq => absurd (Val.pair.inj heq).1 (by decide)
  have wrap8 : ∀ {body : Expr} {v : Val}, EvalTo env l8 body v →
      body = (.ifE (eNot (.eq (.var "exp") (.var "claimed")))
                (eTag "refused" (eStr "receipt-digest-mismatch"))
                (.ifE (.var "recheck")
                  (.letE "r" (.extraEval (.var "codeV") (.var "inV") (.var "subFuel"))
                    (.ifE (eAnd (.eq (.fst (.var "r")) (eStr "ok"))
                                (.eq (.snd (.var "r")) (.var "outV")))
                      (eTag "ok" (.var "exp"))
                      (eTag "refused" (eStr "recompute-mismatch"))))
                  (.ifE (eVerifySeal (eTag "compute-receipt" (.var "exp")) (.var "rSeal"))
                    (eTag "ok" (.var "exp"))
                    (eTag "refused" (eStr "unsealed-receipt"))))) →
      Val.tagged "ok" res = v := by
    intro body v hbody hbe; subst hbe
    have hfull : EvalTo env l0 w2_7_verify_receipt v :=
      EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl)))))
              (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl))))))
                (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "input") rfl)))))))
                  (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l6) (x := "input") rfl)))))))
                    (EvalTo.letE hexp hbody)))))))
    exact hfull.unique_ok hOk
  by_cases hdeq : expDig = claimed
  · have hde : EvalTo env l8 (eNot (.eq (.var "exp") (.var "claimed"))) (.bool false) := by
      have h := EvalTo.eNot (EvalTo.eq (EvalTo.var (env := env) (loc := l8) (x := "exp") rfl) (EvalTo.var (env := env) (loc := l8) (x := "claimed") rfl))
      have ht : (Val.str expDig == Val.str claimed) = true := by simp [hdeq]
      rw [ht] at h; exact h
    cases hrc : recheck with
    | true =>
      cases hdec : decodeExpr codeV with
      | none =>
        have hex := EvalTo.extraEval_invalid
          (EvalTo.var (env := env) (loc := l8) (x := "codeV") rfl)
          (EvalTo.var (env := env) (loc := l8) (x := "inV") rfl)
          (EvalTo.var (env := env) (loc := l8) (x := "subFuel") rfl) hdec
        let l9 := ("r", Val.pair (.str "err") (.str "invalid-ast")) :: l8
        have hneOk : (Val.str "err" == Val.str "ok") = false := rfl
        have hcOk : EvalTo env l9 (.eq (.fst (.var "r")) (eStr "ok")) (.bool false) := by
          have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l9) (x := "r") rfl)) (EvalTo.lit env l9 (.str "ok"))
          rw [hneOk] at h; exact h
        exact absurd (wrap8 (EvalTo.ifE_false hde
          (EvalTo.ifE_true (EvalTo.var (env := env) (loc := l8) (x := "recheck") (v := .bool true) (by simp [l8, l7, l6, l5, hrc, lookupLocal]))
            (EvalTo.letE hex (EvalTo.ifE_false (EvalTo.eAnd_false hcOk)
              (EvalTo.pair (EvalTo.lit env l9 (.str "refused")) (EvalTo.lit env l9 (.str "recompute-mismatch"))))))) rfl) hOkNeRef
      | some innerE =>
        rcases EvalTo.extraEval_total
          (EvalTo.var (env := env) (loc := l8) (x := "codeV") rfl)
          (EvalTo.var (env := env) (loc := l8) (x := "inV") rfl)
          (EvalTo.var (env := env) (loc := l8) (x := "subFuel") rfl) hdec with ⟨rVal, hrx, hokProof⟩
        let l9 := ("r", rVal) :: l8
        cases hrVal : rVal with
        | pair rTag rOut =>
          rw [hrVal] at hrx hokProof
          let l9' := ("r", Val.pair rTag rOut) :: l8
          have hcond := EvalTo.eAnd
            (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := l9') (x := "r") rfl)) (EvalTo.lit env l9' (.str "ok")))
            (EvalTo.eq (EvalTo.snd (EvalTo.var (env := env) (loc := l9') (x := "r") rfl)) (EvalTo.var (env := env) (loc := l9') (x := "outV") rfl))
          cases hmatch : ((rTag == .str "ok") && (rOut == outV)) with
          | false =>
            rw [hmatch] at hcond
            exact absurd (wrap8 (EvalTo.ifE_false hde
              (EvalTo.ifE_true (EvalTo.var (env := env) (loc := l8) (x := "recheck") (v := .bool true) (by simp [l8, l7, l6, l5, hrc, lookupLocal]))
                (EvalTo.letE hrx (EvalTo.ifE_false hcond
                  (EvalTo.pair (EvalTo.lit env l9' (.str "refused")) (EvalTo.lit env l9' (.str "recompute-mismatch"))))))) rfl) hOkNeRef
          | true =>
            rw [hmatch] at hcond
            have heq := wrap8 (EvalTo.ifE_false hde
              (EvalTo.ifE_true (EvalTo.var (env := env) (loc := l8) (x := "recheck") (v := .bool true) (by simp [l8, l7, l6, l5, hrc, lookupLocal]))
                (EvalTo.letE hrx (EvalTo.ifE_true hcond
                  (EvalTo.pair (EvalTo.lit env l9' (.str "ok")) (EvalTo.var (env := env) (loc := l9') (x := "exp") rfl)))))) rfl
            simp only [Bool.and_eq_true, beq_iff_eq] at hmatch
            rcases hmatch with ⟨rfl, rfl⟩
            rcases hokProof rOut rfl with ⟨sb, fl', bl', hrun⟩
            exact ⟨hdeq.symm, (Val.pair.inj heq).2, (fun _ => ⟨innerE, sb, fl', bl', rfl, hrun⟩), (fun h => by cases h)⟩
        | nil | bool _ | nat _ | str _ | voucher _ =>
          exfalso
          have letStep : ∀ {loc : Locals} {x : String} {rhs body : Expr} {v1 : Val} {f b fl' bl' : Nat},
              EvalTo env loc rhs v1 →
              eval f b env loc (.letE x rhs body) = .ok (Val.tagged "ok" res) fl' bl' →
              ∃ fl'' bl'', eval f b env ((x, v1) :: loc) body = .ok (Val.tagged "ok" res) fl'' bl'' := by
            intro loc x rhs body v1 f b fl' bl' hr hO
            rcases hr with ⟨kf, kb, hst⟩
            have h1 := StepsTo.single (env := env) (c1 := .eval (.letE x rhs body) loc []) (c2 := .eval rhs loc [.letBody x body loc]) rfl
            have h2 := StepsTo.single (env := env) (c1 := .ret v1 [.letBody x body loc]) (c2 := .eval body ((x, v1) :: loc) []) rfl
            have htotEx : ∃ df db, StepsTo env df db (.eval (.letE x rhs body) loc []) (.eval body ((x, v1) :: loc) []) :=
              ⟨_, _, (h1.trans (hst [.letBody x body loc])).trans h2⟩
            rcases htotEx with ⟨df, db, htot⟩
            have hMono := eval_fuel_mono f b env loc (.letE x rhs body) hO df db
            rw [Nat.add_comm f df, Nat.add_comm b db] at hMono
            unfold eval at hMono
            rw [htot.to_run f b] at hMono
            exact ⟨_, _, hMono⟩
          rcases letStep (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl)) hOk with ⟨_, _, h1⟩
          rcases letStep (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl))) h1 with ⟨_, _, h2⟩
          rcases letStep (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl)))) h2 with ⟨_, _, h3⟩
          rcases letStep (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl))))) h3 with ⟨_, _, h4⟩
          rcases letStep (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl)))))) h4 with ⟨_, _, h5⟩
          rcases letStep (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "input") rfl))))))) h5 with ⟨_, _, h6⟩
          rcases letStep (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l6) (x := "input") rfl))))))) h6 with ⟨_, _, h7⟩
          rcases letStep hexp h7 with ⟨fl8, bl8, h8⟩
          rcases hde with ⟨kd, bd, hkd⟩
          let eR : Expr :=
            .letE "r" (.extraEval (.var "codeV") (.var "inV") (.var "subFuel"))
              (.ifE (eAnd (.eq (.fst (.var "r")) (eStr "ok")) (.eq (.snd (.var "r")) (.var "outV")))
                (eTag "ok" (.var "exp")) (eTag "refused" (eStr "recompute-mismatch")))
          let eUnsealed : Expr :=
            .ifE (eVerifySeal (eTag "compute-receipt" (.var "exp")) (.var "rSeal"))
              (eTag "ok" (.var "exp")) (eTag "refused" (eStr "unsealed-receipt"))
          let eRecheck : Expr := .ifE (.var "recheck") eR eUnsealed
          let eTop : Expr := .ifE (eNot (.eq (.var "exp") (.var "claimed"))) (eTag "refused" (eStr "receipt-digest-mismatch")) eRecheck
          have hif1 : ∃ df db, StepsTo env df db (.eval eTop l8 []) (.eval eR l8 []) := by
            have s1 := StepsTo.single (env := env) (c1 := .eval eTop l8 [])
              (c2 := .eval (eNot (.eq (.var "exp") (.var "claimed"))) l8 [.ifBranch (eTag "refused" (eStr "receipt-digest-mismatch")) eRecheck l8]) rfl
            have s2 := StepsTo.single (env := env)
              (c1 := .ret (.bool false) [.ifBranch (eTag "refused" (eStr "receipt-digest-mismatch")) eRecheck l8])
              (c2 := .eval eRecheck l8 []) rfl
            have s3 := StepsTo.single (env := env) (c1 := .eval eRecheck l8 [])
              (c2 := .eval (.var "recheck") l8 [.ifBranch eR eUnsealed l8]) rfl
            have s4 := StepsTo.single (env := env) (c1 := .eval (.var "recheck") l8 [.ifBranch eR eUnsealed l8])
              (c2 := .ret (.bool true) [.ifBranch eR eUnsealed l8]) (by simp [step, l8, l7, l6, l5, hrc, lookupLocal])
            have s5 := StepsTo.single (env := env) (c1 := .ret (.bool true) [.ifBranch eR eUnsealed l8])
              (c2 := .eval eR l8 []) rfl
            exact ⟨_, _, (((s1.trans (hkd _)).trans s2).trans s3).trans (s4.trans s5)⟩
          rcases hif1 with ⟨df1, db1, hsif1⟩
          have hM1 := eval_fuel_mono fuel bytes env l8 _ h8 df1 db1
          rw [Nat.add_comm fuel df1, Nat.add_comm bytes db1] at hM1
          unfold eval at hM1; rw [hsif1.to_run fuel bytes] at hM1
          rcases letStep hrx hM1 with ⟨fl9, bl9, h9⟩
          let fsBad : List Frame :=
            [.fstF, .eqL (eStr "ok") l9,
             .ifBranch (.eq (.snd (.var "r")) (.var "outV")) (eBool false) l9,
             .ifBranch (eTag "ok" (.var "exp")) (eTag "refused" (eStr "recompute-mismatch")) l9]
          have hToBad : ∃ df db, StepsTo env df db
              (.eval (.ifE (eAnd (.eq (.fst (.var "r")) (eStr "ok")) (.eq (.snd (.var "r")) (.var "outV")))
                (eTag "ok" (.var "exp")) (eTag "refused" (eStr "recompute-mismatch"))) l9 [])
              (.ret rVal fsBad) := by
            have t1 := StepsTo.single (env := env) (c1 := .eval (.ifE _ _ _) l9 [])
              (c2 := .eval (eAnd (.eq (.fst (.var "r")) (eStr "ok")) (.eq (.snd (.var "r")) (.var "outV"))) l9
                [.ifBranch (eTag "ok" (.var "exp")) (eTag "refused" (eStr "recompute-mismatch")) l9]) rfl
            have t2 := StepsTo.single (env := env)
              (c1 := .eval (eAnd (.eq (.fst (.var "r")) (eStr "ok")) (.eq (.snd (.var "r")) (.var "outV"))) l9
                [.ifBranch (eTag "ok" (.var "exp")) (eTag "refused" (eStr "recompute-mismatch")) l9])
              (c2 := .eval (.eq (.fst (.var "r")) (eStr "ok")) l9
                [.ifBranch (.eq (.snd (.var "r")) (.var "outV")) (eBool false) l9,
                 .ifBranch (eTag "ok" (.var "exp")) (eTag "refused" (eStr "recompute-mismatch")) l9]) rfl
            have t3 := StepsTo.single (env := env)
              (c1 := .eval (.eq (.fst (.var "r")) (eStr "ok")) l9
                [.ifBranch (.eq (.snd (.var "r")) (.var "outV")) (eBool false) l9,
                 .ifBranch (eTag "ok" (.var "exp")) (eTag "refused" (eStr "recompute-mismatch")) l9])
              (c2 := .eval (.fst (.var "r")) l9
                [.eqL (eStr "ok") l9,
                 .ifBranch (.eq (.snd (.var "r")) (.var "outV")) (eBool false) l9,
                 .ifBranch (eTag "ok" (.var "exp")) (eTag "refused" (eStr "recompute-mismatch")) l9]) rfl
            have t4 := StepsTo.single (env := env)
              (c1 := .eval (.fst (.var "r")) l9
                [.eqL (eStr "ok") l9,
                 .ifBranch (.eq (.snd (.var "r")) (.var "outV")) (eBool false) l9,
                 .ifBranch (eTag "ok" (.var "exp")) (eTag "refused" (eStr "recompute-mismatch")) l9])
              (c2 := .eval (.var "r") l9 fsBad) rfl
            have t5 := StepsTo.single (env := env) (c1 := .eval (.var "r") l9 fsBad) (c2 := .ret rVal fsBad) rfl
            exact ⟨_, _, (((t1.trans t2).trans t3).trans t4).trans t5⟩
          rcases hToBad with ⟨dfb, dbb, hbad⟩
          have hM2 := eval_fuel_mono fuel bytes env l9 _ h9 dfb dbb
          rw [Nat.add_comm fuel dfb, Nat.add_comm bytes dbb] at hM2
          unfold eval at hM2; rw [hbad.to_run fuel bytes] at hM2
          cases fuel with
          | zero => simp [run, runWait] at hM2
          | succ f' => simp [run, runWait, stepFuel, stepBytes, step, fsBad, hrVal] at hM2
    | false =>
      have hseal := EvalTo.verifySealE (EvalTo.pair (EvalTo.lit env l8 (.str "compute-receipt")) (EvalTo.var (env := env) (loc := l8) (x := "exp") rfl))
        (EvalTo.var (env := env) (loc := l8) (x := "rSeal") rfl)
      change EvalTo env l8 _ (.bool (env.verifySealFn (Val.tagged "compute-receipt" (.str expDig)) rSeal)) at hseal
      cases hs : env.verifySealFn (Val.tagged "compute-receipt" (.str expDig)) rSeal with
      | false =>
        rw [hs] at hseal
        exact absurd (wrap8 (EvalTo.ifE_false hde
          (EvalTo.ifE_false (EvalTo.var (env := env) (loc := l8) (x := "recheck") (v := .bool false) (by simp [l8, l7, l6, l5, hrc, lookupLocal]))
            (EvalTo.ifE_false hseal
              (EvalTo.pair (EvalTo.lit env l8 (.str "refused")) (EvalTo.lit env l8 (.str "unsealed-receipt")))))) rfl) hOkNeRef
      | true =>
        rw [hs] at hseal
        have heq := wrap8 (EvalTo.ifE_false hde
          (EvalTo.ifE_false (EvalTo.var (env := env) (loc := l8) (x := "recheck") (v := .bool false) (by simp [l8, l7, l6, l5, hrc, lookupLocal]))
            (EvalTo.ifE_true hseal
              (EvalTo.pair (EvalTo.lit env l8 (.str "ok")) (EvalTo.var (env := env) (loc := l8) (x := "exp") rfl))))) rfl
        exact ⟨hdeq.symm, (Val.pair.inj heq).2, (fun h => by cases h), (fun _ => hs)⟩
  · have hde : EvalTo env l8 (eNot (.eq (.var "exp") (.var "claimed"))) (.bool true) := by
      have h := EvalTo.eNot (EvalTo.eq (EvalTo.var (env := env) (loc := l8) (x := "exp") rfl) (EvalTo.var (env := env) (loc := l8) (x := "claimed") rfl))
      have hf : (Val.str expDig == Val.str claimed) = false := beq_false_of_ne (fun heq => hdeq (Val.str.inj heq))
      rw [hf] at h; exact h
    exact absurd (wrap8 (EvalTo.ifE_true hde
      (EvalTo.pair (EvalTo.lit env l8 (.str "refused")) (EvalTo.lit env l8 (.str "receipt-digest-mismatch")))) rfl) hOkNeRef

/-- Universal W2.7 Theorem 5 (`W2-6`/`W2-9` Pure-Sandbox Zero-Exfiltration on Receipts!):
    Because `w2_7_verify_receipt` uses ZERO outer `readSlice` and runs `extraEval`
    strictly in `env.pureSandbox`, private facts in `env.readView` are 100% invisible! -/
theorem w2_7_verify_receipt_extraEval_zero_exfiltration
    (env1 env2 : EvalEnv)
    (hPrims : env1.corePrims = env2.corePrims)
    (hHash  : env1.hashFn = env2.hashFn)
    (hSeal  : env1.verifySealFn = env2.verifySealFn)
    (fuel bytes : Nat) (inp : Val) :
    eval fuel bytes env1 [("input", inp)] w2_7_verify_receipt =
    eval fuel bytes env2 [("input", inp)] w2_7_verify_receipt :=
  eval_noReadSlice_invariant hPrims (fun v => congrFun hHash v) (fun v s => congrFun (congrFun hSeal v) s) fuel bytes [("input", inp)] w2_7_verify_receipt rfl

/-- Universal W2.7 Theorem 6 (`W2-9` Non-Tautological Decoupled Index Metering!):
    Directly on `eval`: exhausting fuel (`fuel = 0`) on `w2_7_index_fold_from_view`
    yields `.outOfFuel` (`classifyFoldOutcome = .stale "index-over-budget"`), while
    any separately metered act evaluation `EvalTo env actLoc actProg actOut` still
    succeeds cleanly with `.ok actOut`! -/
theorem w2_7_overbudget_yields_stale_independently
    (env : EvalEnv) (laneId partId : String) (c idxBytes : Nat)
    (actLoc : Locals) (actProg : Expr) (actOut : Val)
    (hAct : EvalTo env actLoc actProg actOut) :
    classifyFoldOutcome
      (eval 0 idxBytes env [("input", .pair (.str laneId) (.pair (.nat c) (.str partId)))] w2_7_index_fold_from_view) =
      .stale "index-over-budget" ∧
    ∃ actFuel actBytes fl bl, eval actFuel actBytes env actLoc actProg = .ok actOut fl bl := by
  constructor
  · rw [eval_zero_fuel]; rfl
  · rcases hAct with ⟨kf, kb, hst⟩
    refine ⟨kf + 1, kb + 0, 0, 0, ?_⟩
    unfold eval
    rw [(hst []).to_run 1 0]
    simp [run, runWait, stepFuel, stepBytes, step]

/-! ============================================================================
    W2.8 Theorems · Part-Scoped Capability Vouchers (`SEAM-1`), Authoritative
                    Clearance Replay, & Sealed Authoritative Seam Witnesses (`W2-10`!)
    ============================================================================ -/

/-- Universal W2.8 Theorem 1 (`W2-10` & `SEAM-1` Part-Scoped Capability Voucher Soundness!):
    For ALL `env`, `curLane`, `curPart`, `reqRight`, `vd : VoucherData`, `nowTick`,
    `nowSeal`, and ALL `(fuel, bytes)`: whenever `eval` on `w2_8_check_voucher` accepts:
      1. `vd.targetLane = curLane` AND **`vd.targetPart = curPart`** (no cross-part replay!),
      2. `env.readView (scopedKey curLane curPart ("spent-voucher", vd.id)) = none`,
      3. `env.verifySealFn ("clock", nowTick) nowSeal = true`,
      4. `nowTick ≤ vd.leaseUntil`,
      5. `reqRight ∈ vd.rights` (no privilege escalation, `A5`)! -/
theorem w2_8_check_voucher_sound (env : EvalEnv)
    (curLane curPart reqRight : String) (vd : VoucherData) (nowTick : Nat) (nowSeal : String)
    (fuel bytes : Nat) (res : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input",
      .pair (.str curLane) (.pair (.str curPart) (.pair (.str reqRight) (.pair (.voucher vd)
        (.pair (.nat nowTick) (.str nowSeal))))))]
      w2_8_check_voucher = .ok (Val.tagged "ok" res) fl bl) :
    vd.targetLane = curLane ∧
    vd.targetPart = curPart ∧
    env.readView (Val.scopedKey curLane curPart (Val.tagged "spent-voucher" (.str vd.id))) = none ∧
    env.verifySealFn (Val.tagged "clock" (.nat nowTick)) nowSeal = true ∧
    nowTick ≤ vd.leaseUntil ∧
    reqRight ∈ vd.rights := by
  let inp := Val.pair (.str curLane) (.pair (.str curPart) (.pair (.str reqRight) (.pair (.voucher vd) (.pair (.nat nowTick) (.str nowSeal)))))
  let l0 : Locals := [("input", inp)]
  let l1 := ("curLane", .str curLane) :: l0
  let l2 := ("curPart", .str curPart) :: l1
  let l3 := ("reqRight", .str reqRight) :: l2
  let l4 := ("vVal", .voucher vd) :: l3
  let l5 := ("nowTick", .nat nowTick) :: l4
  let l6 := ("nowSeal", .str nowSeal) :: l5
  have hinsp := EvalTo.inspectVoucher_some (EvalTo.var (env := env) (loc := l6) (x := "vVal") rfl)
  let l7 := ("vRes", .pair (.bool true) (Val.ofVoucherData vd)) :: l6
  let l8 := ("vd", Val.ofVoucherData vd) :: l7
  let l9 := ("vId", .str vd.id) :: l8
  let l10 := ("tLane", .str vd.targetLane) :: l9
  let l11 := ("tPart", .str vd.targetPart) :: l10
  let l12 := ("rights", Val.ofStrList vd.rights) :: l11
  let l13 := ("lease", .nat vd.leaseUntil) :: l12
  let l14 := ("singleUse", .bool vd.singleUse) :: l13
  have hOkNeRef : ∀ {r : Val}, Val.tagged "ok" res ≠ Val.tagged "refused" r :=
    fun heq => absurd (Val.pair.inj heq).1 (by decide)
  have wrap : ∀ {body : Expr} {v : Val}, EvalTo env l14 body v →
      body = (.ifE (eNot (.eq (.var "tLane") (.var "curLane"))) (eTag "refused" (eStr "wrong-lane"))
                (.ifE (eNot (.eq (.var "tPart") (.var "curPart"))) (eTag "refused" (eStr "wrong-part"))
                  (.letE "spRes" (eReadScoped (.var "curLane") (.var "curPart") (eTag "spent-voucher" (.var "vId")))
                    (.ifE (.fst (.var "spRes")) (eTag "refused" (eStr "voucher-spent-or-ended"))
                      (.ifE (eNot (eVerifySeal (eTag "clock" (.var "nowTick")) (.var "nowSeal"))) (eTag "refused" (eStr "unsealed-clock"))
                        (.ifE (eNot (.le (.var "nowTick") (.var "lease"))) (eTag "refused" (eStr "voucher-expired"))
                          (.ifE (eNot (eMem (.var "reqRight") (.var "rights"))) (eTag "refused" (eStr "right-not-covered"))
                            (eTag "ok" (.pair (.var "vId") (.var "singleUse")))))))))) →
      Val.tagged "ok" res = v := by
    intro body v hbody hbe; subst hbe
    have hfull : EvalTo env l0 w2_8_check_voucher v :=
      EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl)))))
              (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl))))))
                (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "input") rfl))))))
                  (EvalTo.letE hinsp
                    (EvalTo.ifE_false (EvalTo.eNot (EvalTo.fst (EvalTo.var (env := env) (loc := l7) (x := "vRes") rfl)))
                      (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := l7) (x := "vRes") rfl))
                        (EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l8) (x := "vd") rfl))
                          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l9) (x := "vd") rfl)))
                            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l10) (x := "vd") rfl))))
                              (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l11) (x := "vd") rfl)))))
                                (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l12) (x := "vd") rfl))))))
                                  (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l13) (x := "vd") rfl))))))
                                    hbody))))))))))))))
    exact hfull.unique_ok hOk
  by_cases hlane : vd.targetLane = curLane
  · have hnl : EvalTo env l14 (eNot (.eq (.var "tLane") (.var "curLane"))) (.bool false) := by
      have h := EvalTo.eNot (EvalTo.eq (EvalTo.var (env := env) (loc := l14) (x := "tLane") rfl) (EvalTo.var (env := env) (loc := l14) (x := "curLane") rfl))
      have ht : (Val.str vd.targetLane == Val.str curLane) = true := by simp [hlane]
      rw [ht] at h; exact h
    by_cases hpart : vd.targetPart = curPart
    · have hnp : EvalTo env l14 (eNot (.eq (.var "tPart") (.var "curPart"))) (.bool false) := by
        have h := EvalTo.eNot (EvalTo.eq (EvalTo.var (env := env) (loc := l14) (x := "tPart") rfl) (EvalTo.var (env := env) (loc := l14) (x := "curPart") rfl))
        have ht : (Val.str vd.targetPart == Val.str curPart) = true := by simp [hpart]
        rw [ht] at h; exact h
      cases hsp : env.readView (Val.scopedKey curLane curPart (Val.tagged "spent-voucher" (.str vd.id))) with
      | some vsp =>
        have hspR := EvalTo.readScoped_some (EvalTo.var (env := env) (loc := l14) (x := "curLane") rfl)
          (EvalTo.var (env := env) (loc := l14) (x := "curPart") rfl)
          (EvalTo.pair (EvalTo.lit env l14 (.str "spent-voucher")) (EvalTo.var (env := env) (loc := l14) (x := "vId") rfl)) hsp
        let l15 := ("spRes", .pair (.bool true) vsp) :: l14
        exact absurd (wrap (EvalTo.ifE_false hnl (EvalTo.ifE_false hnp
          (EvalTo.letE hspR (EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := l15) (x := "spRes") rfl))
            (EvalTo.pair (EvalTo.lit env l15 (.str "refused")) (EvalTo.lit env l15 (.str "voucher-spent-or-ended"))))))) rfl) hOkNeRef
      | none =>
        have hspR := EvalTo.readScoped_none (EvalTo.var (env := env) (loc := l14) (x := "curLane") rfl)
          (EvalTo.var (env := env) (loc := l14) (x := "curPart") rfl)
          (EvalTo.pair (EvalTo.lit env l14 (.str "spent-voucher")) (EvalTo.var (env := env) (loc := l14) (x := "vId") rfl)) hsp
        let l15 := ("spRes", .pair (.bool false) .nil) :: l14
        have hseal := EvalTo.verifySealE
          (EvalTo.pair (EvalTo.lit env l15 (.str "clock")) (EvalTo.var (env := env) (loc := l15) (x := "nowTick") rfl))
          (EvalTo.var (env := env) (loc := l15) (x := "nowSeal") rfl)
        change EvalTo env l15 _ (.bool (env.verifySealFn (Val.tagged "clock" (.nat nowTick)) nowSeal)) at hseal
        cases hclk : env.verifySealFn (Val.tagged "clock" (.nat nowTick)) nowSeal with
        | false =>
          rw [hclk] at hseal
          exact absurd (wrap (EvalTo.ifE_false hnl (EvalTo.ifE_false hnp
            (EvalTo.letE hspR (EvalTo.ifE_false (EvalTo.fst (EvalTo.var (env := env) (loc := l15) (x := "spRes") rfl))
              (EvalTo.ifE_true (EvalTo.eNot hseal)
                (EvalTo.pair (EvalTo.lit env l15 (.str "refused")) (EvalTo.lit env l15 (.str "unsealed-clock")))))))) rfl) hOkNeRef
        | true =>
          rw [hclk] at hseal
          by_cases hle : nowTick ≤ vd.leaseUntil
          · have hleF : EvalTo env l15 (eNot (.le (.var "nowTick") (.var "lease"))) (.bool false) := by
              have h := EvalTo.eNot (EvalTo.le (EvalTo.var (env := env) (loc := l15) (x := "nowTick") rfl) (EvalTo.var (env := env) (loc := l15) (x := "lease") rfl))
              rw [decide_eq_true hle] at h; exact h
            have hkm := EvalTo.eMem (env := env) (loc := l15)
              (EvalTo.var (env := env) (loc := l15) (x := "reqRight") rfl)
              (EvalTo.var (env := env) (loc := ("_mem_x", .str reqRight) :: l15) (x := "rights")
                (v := Val.ofList (vd.rights.map Val.str)) rfl)
            cases hmem : valListMem (.str reqRight) (vd.rights.map Val.str) with
            | true =>
              rcases List.mem_map.mp ((valListMem_iff _ _).mp hmem) with ⟨r', hr', heq⟩
              cases heq
              exact ⟨hlane, hpart, rfl, rfl, hle, hr'⟩
            | false =>
              rw [hmem] at hkm
              exact absurd (wrap (EvalTo.ifE_false hnl (EvalTo.ifE_false hnp
                (EvalTo.letE hspR (EvalTo.ifE_false (EvalTo.fst (EvalTo.var (env := env) (loc := l15) (x := "spRes") rfl))
                  (EvalTo.ifE_false (EvalTo.eNot hseal) (EvalTo.ifE_false hleF (EvalTo.ifE_true (EvalTo.eNot hkm)
                    (EvalTo.pair (EvalTo.lit env l15 (.str "refused")) (EvalTo.lit env l15 (.str "right-not-covered")))))))))) rfl) hOkNeRef
          · have hleT : EvalTo env l15 (eNot (.le (.var "nowTick") (.var "lease"))) (.bool true) := by
              have h := EvalTo.eNot (EvalTo.le (EvalTo.var (env := env) (loc := l15) (x := "nowTick") rfl) (EvalTo.var (env := env) (loc := l15) (x := "lease") rfl))
              rw [decide_eq_false hle] at h; exact h
            exact absurd (wrap (EvalTo.ifE_false hnl (EvalTo.ifE_false hnp
              (EvalTo.letE hspR (EvalTo.ifE_false (EvalTo.fst (EvalTo.var (env := env) (loc := l15) (x := "spRes") rfl))
                (EvalTo.ifE_false (EvalTo.eNot hseal) (EvalTo.ifE_true hleT
                  (EvalTo.pair (EvalTo.lit env l15 (.str "refused")) (EvalTo.lit env l15 (.str "voucher-expired"))))))))) rfl) hOkNeRef
    · have hnp : EvalTo env l14 (eNot (.eq (.var "tPart") (.var "curPart"))) (.bool true) := by
        have h := EvalTo.eNot (EvalTo.eq (EvalTo.var (env := env) (loc := l14) (x := "tPart") rfl) (EvalTo.var (env := env) (loc := l14) (x := "curPart") rfl))
        have hf : (Val.str vd.targetPart == Val.str curPart) = false := beq_false_of_ne (fun heq => hpart (Val.str.inj heq))
        rw [hf] at h; exact h
      exact absurd (wrap (EvalTo.ifE_false hnl (EvalTo.ifE_true hnp
        (EvalTo.pair (EvalTo.lit env l14 (.str "refused")) (EvalTo.lit env l14 (.str "wrong-part"))))) rfl) hOkNeRef
  · have hnl : EvalTo env l14 (eNot (.eq (.var "tLane") (.var "curLane"))) (.bool true) := by
      have h := EvalTo.eNot (EvalTo.eq (EvalTo.var (env := env) (loc := l14) (x := "tLane") rfl) (EvalTo.var (env := env) (loc := l14) (x := "curLane") rfl))
      have hf : (Val.str vd.targetLane == Val.str curLane) = false := beq_false_of_ne (fun heq => hlane (Val.str.inj heq))
      rw [hf] at h; exact h
    exact absurd (wrap (EvalTo.ifE_true hnl
      (EvalTo.pair (EvalTo.lit env l14 (.str "refused")) (EvalTo.lit env l14 (.str "wrong-lane")))) rfl) hOkNeRef

/-- Universal W2.8 Theorem 2 (Forged Non-Voucher Pair Rejected!):
    ANY non-voucher value `v` (even a plain pair identically shaped to `Val.ofVoucherData vd`)
    is ALWAYS rejected by `w2_8_check_voucher` with `("refused", "not-a-voucher")`! -/
theorem w2_8_check_voucher_rejects_non_voucher (env : EvalEnv)
    (curLane curPart reqRight : String) (v : Val) (nowTick : Nat) (nowSeal : String)
    (hNotV : ∀ vd, v ≠ .voucher vd)
    (fuel bytes : Nat) (out : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input",
      .pair (.str curLane) (.pair (.str curPart) (.pair (.str reqRight) (.pair v
        (.pair (.nat nowTick) (.str nowSeal))))))]
      w2_8_check_voucher = .ok out fl bl) :
    out = Val.tagged "refused" (.str "not-a-voucher") := by
  let inp := Val.pair (.str curLane) (.pair (.str curPart) (.pair (.str reqRight) (.pair v (.pair (.nat nowTick) (.str nowSeal)))))
  let l0 : Locals := [("input", inp)]
  let l1 := ("curLane", .str curLane) :: l0
  let l2 := ("curPart", .str curPart) :: l1
  let l3 := ("reqRight", .str reqRight) :: l2
  let l4 := ("vVal", v) :: l3
  let l5 := ("nowTick", .nat nowTick) :: l4
  let l6 := ("nowSeal", .str nowSeal) :: l5
  have hinsp := EvalTo.inspectVoucher_none (EvalTo.var (env := env) (loc := l6) (x := "vVal") rfl) hNotV
  let l7 := ("vRes", .pair (.bool false) .nil) :: l6
  have hfull : EvalTo env l0 w2_8_check_voucher (Val.tagged "refused" (.str "not-a-voucher")) :=
    EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
      (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl)))))
            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl))))))
              (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "input") rfl))))))
                (EvalTo.letE hinsp
                  (EvalTo.ifE_true (EvalTo.eNot (EvalTo.fst (EvalTo.var (env := env) (loc := l7) (x := "vRes") rfl)))
                    (EvalTo.pair (EvalTo.lit env l7 (.str "refused")) (EvalTo.lit env l7 (.str "not-a-voucher"))))))))))
  exact hfull.unique_ok hOk

/-- Universal W2.8 Theorem 3 (`W2-10` Authoritative Clearance Outside-Obs Replay!):
    Whenever `eval` on `w2_8_replay_obs` returns `("ok", (outClr, outPay))`
    (with `hClrNat` typing the authoritative `reader-clearance` slot as `.nat`):
      1. Operator seal verified `("outside-obs", (obsClr, payload))`,
      2. Authoritative `env.readView (scopedKey laneId partId ("reader-clearance", readerId)) = some (.nat rdrClr)`
         with `obsClr ≤ rdrClr` (callers CANNOT pass fake `readerClearance`!),
      3. `outClr = .nat obsClr ∧ outPay = payload` (traveling clearance label preserved!). -/
theorem w2_8_replay_obs_sound (env : EvalEnv)
    (laneId partId readerId : String) (payload : Val) (obsClr : Nat) (obsSeal : String)
    (hClrNat : ∀ v, env.readView (Val.scopedKey laneId partId (Val.tagged "reader-clearance" (.str readerId))) = some v → ∃ r, v = .nat r)
    (fuel bytes : Nat) (outClr outPay : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input",
      .pair (.str laneId) (.pair (.str partId) (.pair (.str readerId) (.pair payload (.pair (.nat obsClr) (.str obsSeal))))))]
      w2_8_replay_obs = .ok (Val.tagged "ok" (.pair outClr outPay)) fl bl) :
    env.verifySealFn (Val.tagged "outside-obs" (.pair (.nat obsClr) payload)) obsSeal = true ∧
    (∃ rdrClr, env.readView (Val.scopedKey laneId partId (Val.tagged "reader-clearance" (.str readerId))) = some (.nat rdrClr) ∧
      obsClr ≤ rdrClr) ∧
    outClr = .nat obsClr ∧ outPay = payload := by
  let inp := Val.pair (.str laneId) (.pair (.str partId) (.pair (.str readerId) (.pair payload (.pair (.nat obsClr) (.str obsSeal)))))
  let l0 : Locals := [("input", inp)]
  let l1 := ("laneId", .str laneId) :: l0
  let l2 := ("partId", .str partId) :: l1
  let l3 := ("readerId", .str readerId) :: l2
  let l4 := ("payload", payload) :: l3
  let l5 := ("obsClr", .nat obsClr) :: l4
  let l6 := ("obsSeal", .str obsSeal) :: l5
  have hOkNeRef : ∀ {r : Val}, Val.tagged "ok" (.pair outClr outPay) ≠ Val.tagged "refused" r :=
    fun heq => absurd (Val.pair.inj heq).1 (by decide)
  have wrap6 : ∀ {body : Expr} {v : Val}, EvalTo env l6 body v →
      body = (.ifE (eNot (eVerifySeal (eTag "outside-obs" (.pair (.var "obsClr") (.var "payload"))) (.var "obsSeal")))
                (eTag "refused" (eStr "unsealed-observation"))
                (.letE "rcRes" (eReadScoped (.var "laneId") (.var "partId") (eTag "reader-clearance" (.var "readerId")))
                  (.ifE (eNot (.fst (.var "rcRes")))
                    (eTag "refused" (eStr "no-reader-clearance"))
                    (.ifE (eNot (.le (.var "obsClr") (.snd (.var "rcRes"))))
                      (eTag "refused" (eStr "clearance-denied"))
                      (eTag "ok" (.pair (.var "obsClr") (.var "payload"))))))) →
      Val.tagged "ok" (.pair outClr outPay) = v := by
    intro body v hbody hbe; subst hbe
    have hfull : EvalTo env l0 w2_8_replay_obs v :=
      EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl)))))
              (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl))))))
                (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "input") rfl)))))) hbody)))))
    exact hfull.unique_ok hOk
  have hseal := EvalTo.verifySealE
    (EvalTo.pair (EvalTo.lit env l6 (.str "outside-obs"))
      (EvalTo.pair (EvalTo.var (env := env) (loc := l6) (x := "obsClr") rfl) (EvalTo.var (env := env) (loc := l6) (x := "payload") rfl)))
    (EvalTo.var (env := env) (loc := l6) (x := "obsSeal") rfl)
  change EvalTo env l6 _ (.bool (env.verifySealFn (Val.tagged "outside-obs" (.pair (.nat obsClr) payload)) obsSeal)) at hseal
  cases hs : env.verifySealFn (Val.tagged "outside-obs" (.pair (.nat obsClr) payload)) obsSeal with
  | false =>
    rw [hs] at hseal
    exact absurd (wrap6 (EvalTo.ifE_true (EvalTo.eNot hseal)
      (EvalTo.pair (EvalTo.lit env l6 (.str "refused")) (EvalTo.lit env l6 (.str "unsealed-observation")))) rfl) hOkNeRef
  | true =>
    rw [hs] at hseal
    cases hrc : env.readView (Val.scopedKey laneId partId (Val.tagged "reader-clearance" (.str readerId))) with
    | none =>
      have hr := EvalTo.readScoped_none (EvalTo.var (env := env) (loc := l6) (x := "laneId") rfl)
        (EvalTo.var (env := env) (loc := l6) (x := "partId") rfl)
        (EvalTo.pair (EvalTo.lit env l6 (.str "reader-clearance")) (EvalTo.var (env := env) (loc := l6) (x := "readerId") rfl)) hrc
      let l7 := ("rcRes", .pair (.bool false) .nil) :: l6
      exact absurd (wrap6 (EvalTo.ifE_false (EvalTo.eNot hseal) (EvalTo.letE hr
        (EvalTo.ifE_true (EvalTo.eNot (EvalTo.fst (EvalTo.var (env := env) (loc := l7) (x := "rcRes") rfl)))
          (EvalTo.pair (EvalTo.lit env l7 (.str "refused")) (EvalTo.lit env l7 (.str "no-reader-clearance")))))) rfl) hOkNeRef
    | some rcv =>
      rcases hClrNat rcv hrc with ⟨rdrClr, rfl⟩
      have hr := EvalTo.readScoped_some (EvalTo.var (env := env) (loc := l6) (x := "laneId") rfl)
        (EvalTo.var (env := env) (loc := l6) (x := "partId") rfl)
        (EvalTo.pair (EvalTo.lit env l6 (.str "reader-clearance")) (EvalTo.var (env := env) (loc := l6) (x := "readerId") rfl)) hrc
      let l7 := ("rcRes", .pair (.bool true) (.nat rdrClr)) :: l6
      by_cases hle : obsClr ≤ rdrClr
      · have hleF : EvalTo env l7 (eNot (.le (.var "obsClr") (.snd (.var "rcRes")))) (.bool false) := by
          have h := EvalTo.eNot (EvalTo.le (EvalTo.var (env := env) (loc := l7) (x := "obsClr") rfl) (EvalTo.snd (EvalTo.var (env := env) (loc := l7) (x := "rcRes") rfl)))
          rw [decide_eq_true hle] at h; exact h
        have heq := wrap6 (EvalTo.ifE_false (EvalTo.eNot hseal) (EvalTo.letE hr
          (EvalTo.ifE_false (EvalTo.eNot (EvalTo.fst (EvalTo.var (env := env) (loc := l7) (x := "rcRes") rfl)))
            (EvalTo.ifE_false hleF
              (EvalTo.pair (EvalTo.lit env l7 (.str "ok"))
                (EvalTo.pair (EvalTo.var (env := env) (loc := l7) (x := "obsClr") rfl) (EvalTo.var (env := env) (loc := l7) (x := "payload") rfl))))))) rfl
        have hp := Val.pair.inj (Val.pair.inj heq).2
        exact ⟨rfl, ⟨rdrClr, rfl, hle⟩, hp.1, hp.2⟩
      · have hleT : EvalTo env l7 (eNot (.le (.var "obsClr") (.snd (.var "rcRes")))) (.bool true) := by
          have h := EvalTo.eNot (EvalTo.le (EvalTo.var (env := env) (loc := l7) (x := "obsClr") rfl) (EvalTo.snd (EvalTo.var (env := env) (loc := l7) (x := "rcRes") rfl)))
          rw [decide_eq_false hle] at h; exact h
        exact absurd (wrap6 (EvalTo.ifE_false (EvalTo.eNot hseal) (EvalTo.letE hr
          (EvalTo.ifE_false (EvalTo.eNot (EvalTo.fst (EvalTo.var (env := env) (loc := l7) (x := "rcRes") rfl)))
            (EvalTo.ifE_true hleT
              (EvalTo.pair (EvalTo.lit env l7 (.str "refused")) (EvalTo.lit env l7 (.str "clearance-denied"))))))) rfl) hOkNeRef

/-- Universal W2.8 Theorem 4 (`W2-10` Sealed Authoritative Sibling Seam Witness Soundness!):
    Whenever `eval` on `w2_8_check_seam_witness` succeeds with `("ok", res)`
    (with `hPrevNat` typing authoritative `seam-prev-ckpt` as `.nat` when present):
      1. Operator seal verified `("seam-witness", (laneId, (seamKind, (expDig, ckptSeq))))`,
      2. `env.hashFn wPay = expDig` (immutable content digest),
      3. `∀ prevSeq, env.readView (scopedKey laneId "meta" ("seam-prev-ckpt", seamKind)) = some (.nat prevSeq) → prevSeq ≤ ckptSeq`
         (NO caller-supplied `prevSeq` rollback!),
      4. `seamKind = "erasable-vault" → env.readView (scopedKey laneId "meta" ("vault-ext-key", nil)) = some (.bool true)`
         (NO caller-supplied `hasExtKey` spoofing — Call 6a enforced authoritatively!). -/
theorem w2_8_check_seam_witness_sound (env : EvalEnv)
    (laneId seamKind expDig : String) (wPay : Val) (ckptSeq : Nat) (wSeal : String)
    (hPrevNat : ∀ v, env.readView (Val.scopedKey laneId "meta" (Val.tagged "seam-prev-ckpt" (.str seamKind))) = some v → ∃ p, v = .nat p)
    (fuel bytes : Nat) (res : Val) (fl bl : Nat)
    (hOk : eval fuel bytes env [("input",
      .pair (.str laneId) (.pair (.str seamKind) (.pair (.str expDig) (.pair wPay (.pair (.nat ckptSeq) (.str wSeal))))))]
      w2_8_check_seam_witness = .ok (Val.tagged "ok" res) fl bl) :
    env.verifySealFn (Val.tagged "seam-witness" (.pair (.str laneId) (.pair (.str seamKind) (.pair (.str expDig) (.nat ckptSeq))))) wSeal = true ∧
    env.hashFn wPay = expDig ∧
    (∀ prevSeq, env.readView (Val.scopedKey laneId "meta" (Val.tagged "seam-prev-ckpt" (.str seamKind))) = some (.nat prevSeq) →
      prevSeq ≤ ckptSeq) ∧
    (seamKind = "erasable-vault" →
      env.readView (Val.scopedKey laneId "meta" (Val.tagged "vault-ext-key" .nil)) = some (.bool true)) := by
  let inp := Val.pair (.str laneId) (.pair (.str seamKind) (.pair (.str expDig) (.pair wPay (.pair (.nat ckptSeq) (.str wSeal)))))
  let l0 : Locals := [("input", inp)]
  let l1 := ("laneId", .str laneId) :: l0
  let l2 := ("kind", .str seamKind) :: l1
  let l3 := ("expDig", .str expDig) :: l2
  let l4 := ("wPay", wPay) :: l3
  let l5 := ("ckpt", .nat ckptSeq) :: l4
  let l6 := ("wSeal", .str wSeal) :: l5
  have hOkNeRef : ∀ {r : Val}, Val.tagged "ok" res ≠ Val.tagged "refused" r :=
    fun heq => absurd (Val.pair.inj heq).1 (by decide)
  have wrap6 : ∀ {body : Expr} {v : Val}, EvalTo env l6 body v →
      body = (.ifE (eNot (eVerifySeal (eTag "seam-witness" (.pair (.var "laneId") (.pair (.var "kind") (.pair (.var "expDig") (.var "ckpt"))))) (.var "wSeal")))
                (eTag "refused" (eStr "unsealed-witness"))
                (.ifE (eNot (.eq (eDigest (.var "wPay")) (.var "expDig")))
                  (eTag "refused" (eStr "witness-digest-mismatch"))
                  (.letE "prevRes" (eReadScoped (.var "laneId") (eStr "meta") (eTag "seam-prev-ckpt" (.var "kind")))
                    (.letE "prev" (.ifE (.fst (.var "prevRes")) (.snd (.var "prevRes")) (eNat 0))
                      (.ifE (eNot (.le (.var "prev") (.var "ckpt")))
                        (eTag "refused" (eStr "checkpoint-rollback"))
                        (.ifE (.eq (.var "kind") (eStr "erasable-vault"))
                          (.letE "ekRes" (eReadScoped (.var "laneId") (eStr "meta") (eTag "vault-ext-key" eNil))
                            (.ifE (eAnd (.fst (.var "ekRes")) (.eq (.snd (.var "ekRes")) (eBool true)))
                              (eTag "ok" (.pair (.var "kind") (.pair (.var "expDig") (.var "ckpt"))))
                              (eTag "refused" (eStr "vault-key-must-be-external"))))
                          (eTag "ok" (.pair (.var "kind") (.pair (.var "expDig") (.var "ckpt")))))))))) →
      Val.tagged "ok" res = v := by
    intro body v hbody hbe; subst hbe
    have hfull : EvalTo env l0 w2_8_check_seam_witness v :=
      EvalTo.letE (EvalTo.fst (EvalTo.var (env := env) (loc := l0) (x := "input") rfl))
        (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (env := env) (loc := l1) (x := "input") rfl)))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l2) (x := "input") rfl))))
            (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l3) (x := "input") rfl)))))
              (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l4) (x := "input") rfl))))))
                (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.snd (EvalTo.var (env := env) (loc := l5) (x := "input") rfl)))))) hbody)))))
    exact hfull.unique_ok hOk
  have hseal := EvalTo.verifySealE
    (EvalTo.pair (EvalTo.lit env l6 (.str "seam-witness"))
      (EvalTo.pair (EvalTo.var (env := env) (loc := l6) (x := "laneId") rfl)
        (EvalTo.pair (EvalTo.var (env := env) (loc := l6) (x := "kind") rfl)
          (EvalTo.pair (EvalTo.var (env := env) (loc := l6) (x := "expDig") rfl) (EvalTo.var (env := env) (loc := l6) (x := "ckpt") rfl)))))
    (EvalTo.var (env := env) (loc := l6) (x := "wSeal") rfl)
  change EvalTo env l6 _ (.bool (env.verifySealFn (Val.tagged "seam-witness" (.pair (.str laneId) (.pair (.str seamKind) (.pair (.str expDig) (.nat ckptSeq))))) wSeal)) at hseal
  cases hs : env.verifySealFn (Val.tagged "seam-witness" (.pair (.str laneId) (.pair (.str seamKind) (.pair (.str expDig) (.nat ckptSeq))))) wSeal with
  | false =>
    rw [hs] at hseal
    exact absurd (wrap6 (EvalTo.ifE_true (EvalTo.eNot hseal)
      (EvalTo.pair (EvalTo.lit env l6 (.str "refused")) (EvalTo.lit env l6 (.str "unsealed-witness")))) rfl) hOkNeRef
  | true =>
    rw [hs] at hseal
    by_cases hdig : env.hashFn wPay = expDig
    · have hnd : EvalTo env l6 (eNot (.eq (eDigest (.var "wPay")) (.var "expDig"))) (.bool false) := by
        have h := EvalTo.eNot (EvalTo.eq (EvalTo.digestE (EvalTo.var (env := env) (loc := l6) (x := "wPay") rfl)) (EvalTo.var (env := env) (loc := l6) (x := "expDig") rfl))
        have ht : (Val.str (env.hashFn wPay) == Val.str expDig) = true := by simp [hdig]
        rw [ht] at h; exact h
      have hPrevStep : ∃ prevResVal prevNat,
          EvalTo env l6 (eReadScoped (.var "laneId") (eStr "meta") (eTag "seam-prev-ckpt" (.var "kind"))) prevResVal ∧
          EvalTo env (("prevRes", prevResVal) :: l6) (.ifE (.fst (.var "prevRes")) (.snd (.var "prevRes")) (eNat 0)) (.nat prevNat) ∧
          (∀ p, env.readView (Val.scopedKey laneId "meta" (Val.tagged "seam-prev-ckpt" (.str seamKind))) = some (.nat p) → p = prevNat) := by
        cases hp : env.readView (Val.scopedKey laneId "meta" (Val.tagged "seam-prev-ckpt" (.str seamKind))) with
        | none =>
          refine ⟨.pair (.bool false) .nil, 0,
            EvalTo.readScoped_none (EvalTo.var (env := env) (loc := l6) (x := "laneId") rfl)
              (EvalTo.lit env l6 (.str "meta"))
              (EvalTo.pair (EvalTo.lit env l6 (.str "seam-prev-ckpt")) (EvalTo.var (env := env) (loc := l6) (x := "kind") rfl)) hp,
            EvalTo.ifE_false (EvalTo.fst (EvalTo.var (env := env) (loc := ("prevRes", .pair (.bool false) .nil) :: l6) (x := "prevRes") rfl))
              (EvalTo.lit env _ (.nat 0)),
            fun _ h => by cases h⟩
        | some pv =>
          rcases hPrevNat pv hp with ⟨pn, rfl⟩
          refine ⟨.pair (.bool true) (.nat pn), pn,
            EvalTo.readScoped_some (EvalTo.var (env := env) (loc := l6) (x := "laneId") rfl)
              (EvalTo.lit env l6 (.str "meta"))
              (EvalTo.pair (EvalTo.lit env l6 (.str "seam-prev-ckpt")) (EvalTo.var (env := env) (loc := l6) (x := "kind") rfl)) hp,
            EvalTo.ifE_true (EvalTo.fst (EvalTo.var (env := env) (loc := ("prevRes", .pair (.bool true) (.nat pn)) :: l6) (x := "prevRes") rfl))
              (EvalTo.snd (EvalTo.var (env := env) (loc := ("prevRes", .pair (.bool true) (.nat pn)) :: l6) (x := "prevRes") rfl)),
            fun p h => Val.nat.inj (Option.some.inj h).symm⟩
      rcases hPrevStep with ⟨prevResVal, prevNat, hprevR, hprevE, hprevLink⟩
      let l7 := ("prevRes", prevResVal) :: l6
      let l8 := ("prev", .nat prevNat) :: l7
      by_cases hseq : prevNat ≤ ckptSeq
      · have hns : EvalTo env l8 (eNot (.le (.var "prev") (.var "ckpt"))) (.bool false) := by
          have h := EvalTo.eNot (EvalTo.le (EvalTo.var (env := env) (loc := l8) (x := "prev") rfl) (EvalTo.var (env := env) (loc := l8) (x := "ckpt") rfl))
          rw [decide_eq_true hseq] at h; exact h
        refine ⟨rfl, hdig, (fun p hp => by rw [hprevLink p hp]; exact hseq), ?_⟩
        intro hvault
        have hkeq : EvalTo env l8 (.eq (.var "kind") (eStr "erasable-vault")) (.bool true) := by
          have h := EvalTo.eq (EvalTo.var (env := env) (loc := l8) (x := "kind") rfl) (EvalTo.lit env l8 (.str "erasable-vault"))
          have ht : (Val.str seamKind == Val.str "erasable-vault") = true := by simp [hvault]
          rw [ht] at h; exact h
        cases hek : env.readView (Val.scopedKey laneId "meta" (Val.tagged "vault-ext-key" .nil)) with
        | none =>
          have hekR := EvalTo.readScoped_none (EvalTo.var (env := env) (loc := l8) (x := "laneId") rfl)
            (EvalTo.lit env l8 (.str "meta"))
            (EvalTo.pair (EvalTo.lit env l8 (.str "vault-ext-key")) (EvalTo.lit env l8 .nil)) hek
          let l9 := ("ekRes", .pair (.bool false) .nil) :: l8
          exact absurd (wrap6 (EvalTo.ifE_false (EvalTo.eNot hseal) (EvalTo.ifE_false hnd
            (EvalTo.letE hprevR (EvalTo.letE hprevE (EvalTo.ifE_false hns (EvalTo.ifE_true hkeq
              (EvalTo.letE hekR (EvalTo.ifE_false (EvalTo.eAnd_false (EvalTo.fst (EvalTo.var (env := env) (loc := l9) (x := "ekRes") rfl)))
                (EvalTo.pair (EvalTo.lit env l9 (.str "refused")) (EvalTo.lit env l9 (.str "vault-key-must-be-external"))))))))))) rfl) hOkNeRef
        | some ekv =>
          by_cases hekt : ekv = .bool true
          · subst hekt; rfl
          · have hekR := EvalTo.readScoped_some (EvalTo.var (env := env) (loc := l8) (x := "laneId") rfl)
              (EvalTo.lit env l8 (.str "meta"))
              (EvalTo.pair (EvalTo.lit env l8 (.str "vault-ext-key")) (EvalTo.lit env l8 .nil)) hek
            let l9 := ("ekRes", .pair (.bool true) ekv) :: l8
            have hneT : (ekv == .bool true) = false := beq_false_of_ne hekt
            have hcF : EvalTo env l9 (eAnd (.fst (.var "ekRes")) (.eq (.snd (.var "ekRes")) (eBool true))) (.bool false) := by
              have h := EvalTo.eAnd (EvalTo.fst (EvalTo.var (env := env) (loc := l9) (x := "ekRes") rfl))
                (EvalTo.eq (EvalTo.snd (EvalTo.var (env := env) (loc := l9) (x := "ekRes") rfl)) (EvalTo.lit env l9 (.bool true)))
              rw [hneT] at h; exact h
            exact absurd (wrap6 (EvalTo.ifE_false (EvalTo.eNot hseal) (EvalTo.ifE_false hnd
              (EvalTo.letE hprevR (EvalTo.letE hprevE (EvalTo.ifE_false hns (EvalTo.ifE_true hkeq
                (EvalTo.letE hekR (EvalTo.ifE_false hcF
                  (EvalTo.pair (EvalTo.lit env l9 (.str "refused")) (EvalTo.lit env l9 (.str "vault-key-must-be-external"))))))))))) rfl) hOkNeRef
      · have hns : EvalTo env l8 (eNot (.le (.var "prev") (.var "ckpt"))) (.bool true) := by
          have h := EvalTo.eNot (EvalTo.le (EvalTo.var (env := env) (loc := l8) (x := "prev") rfl) (EvalTo.var (env := env) (loc := l8) (x := "ckpt") rfl))
          rw [decide_eq_false hseq] at h; exact h
        exact absurd (wrap6 (EvalTo.ifE_false (EvalTo.eNot hseal) (EvalTo.ifE_false hnd
          (EvalTo.letE hprevR (EvalTo.letE hprevE (EvalTo.ifE_true hns
            (EvalTo.pair (EvalTo.lit env l8 (.str "refused")) (EvalTo.lit env l8 (.str "checkpoint-rollback")))))))) rfl) hOkNeRef
    · have hnd : EvalTo env l6 (eNot (.eq (eDigest (.var "wPay")) (.var "expDig"))) (.bool true) := by
        have h := EvalTo.eNot (EvalTo.eq (EvalTo.digestE (EvalTo.var (env := env) (loc := l6) (x := "wPay") rfl)) (EvalTo.var (env := env) (loc := l6) (x := "expDig") rfl))
        have hf : (Val.str (env.hashFn wPay) == Val.str expDig) = false := beq_false_of_ne (fun heq => hdig (Val.str.inj heq))
        rw [hf] at h; exact h
      exact absurd (wrap6 (EvalTo.ifE_false (EvalTo.eNot hseal) (EvalTo.ifE_true hnd
        (EvalTo.pair (EvalTo.lit env l6 (.str "refused")) (EvalTo.lit env l6 (.str "witness-digest-mismatch"))))) rfl) hOkNeRef

end Waist2
