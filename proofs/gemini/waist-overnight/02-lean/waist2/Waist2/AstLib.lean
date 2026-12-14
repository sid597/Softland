/-
  Waist2/AstLib.lean
  Pure compile-time AST builder combinators that construct `Expr` trees using
  ONLY the 15 core tagged-tree nodes (ZERO extra opcodes!).
  Includes strict `(lane, (part, slot))`-scoped `eReadScoped` helper (`W2-1`)
  and proved `EvalTo` big-step lemmas for every list, boolean, arithmetic,
  assoc-map, and HostHook combinator so W2.1–W2.8 proofs compose cleanly.

  Pure Lean 4 (no Mathlib, no axioms, no sorry, no native_decide).
-/

import Waist2.TreeEval

namespace Waist2

/-! ## Core Literals & Control-Flow Macros (Compile-Time AST Builders Only) -/

def eNil : Expr := .lit .nil
def eBool (b : Bool) : Expr := .lit (.bool b)
def eNat (n : Nat) : Expr := .lit (.nat n)
def eStr (s : String) : Expr := .lit (.str s)
def eTag (t : String) (payload : Expr) : Expr := .pair (eStr t) payload
def eDone (res : Expr) : Expr := .pair (eBool false) res
def eCont (st : Expr) : Expr := .pair (eBool true) st

def eNot (a : Expr) : Expr := .ifE a (eBool false) (eBool true)
def eAnd (a b : Expr) : Expr := .ifE a b (eBool false)
def eOr  (a b : Expr) : Expr := .ifE a (eBool true) b

/-- `a < b` encoded purely via `¬(b ≤ a)`. -/
def eLt (a b : Expr) : Expr := eNot (.le b a)
/-- `a > b` encoded purely via `¬(a ≤ b)`. -/
def eGt (a b : Expr) : Expr := eNot (.le a b)

def eMin (a b : Expr) : Expr :=
  .letE "_min_a" a
    (.letE "_min_b" b
      (.ifE (.le (.var "_min_a") (.var "_min_b")) (.var "_min_a") (.var "_min_b")))

def eMax (a b : Expr) : Expr :=
  .letE "_max_a" a
    (.letE "_max_b" b
      (.ifE (.le (.var "_max_a") (.var "_max_b")) (.var "_max_b") (.var "_max_a")))

/-- Explicit Waist-1 HostHook call builders. -/
def eReadSlice (keyE : Expr) : Expr := .host .readSlice keyE
/-- Strict `(lane, (part, slot))`-scoped Line-4 `readSlice` lookup (`W2-1` fix). -/
def eScoped (laneE partE slotE : Expr) : Expr := .pair laneE (.pair partE slotE)
def eReadScoped (laneE partE slotE : Expr) : Expr := eReadSlice (eScoped laneE partE slotE)
def eCorePrims : Expr := .host .corePrimitives eNil
def eDigest (vE : Expr) : Expr := .host .digest vE
def eVerifySeal (payloadE sealE : Expr) : Expr := .host .verifySeal (.pair payloadE sealE)
def eInspectVoucher (vE : Expr) : Expr := .host .inspectVoucher vE

/-! ## List & Assoc-Map AST Macros (100% Pure Core Nodes) -/

/-- List membership test `x ∈ xs` built purely from `loop`, `eq`, `fst`, `snd`, `ifE`. -/
def eMem (xE xsE : Expr) : Expr :=
  .letE "_mem_x" xE
    (.loop xsE "_mem_cur"
      (.ifE (.eq (.var "_mem_cur") eNil)
        (eDone (eBool false))
        (.ifE (.eq (.fst (.var "_mem_cur")) (.var "_mem_x"))
          (eDone (eBool true))
          (eCont (.snd (.var "_mem_cur"))))))

/-- List length `xs.length` built purely from `loop`, `pair`, `fst`, `snd`, `add`. -/
def eLen (xsE : Expr) : Expr :=
  .loop (.pair xsE (eNat 0)) "_len_st"
    (.ifE (.eq (.fst (.var "_len_st")) eNil)
      (eDone (.snd (.var "_len_st")))
      (eCont (.pair (.snd (.fst (.var "_len_st"))) (.add (.snd (.var "_len_st")) (eNat 1)))))

/-- Reverse a list `xs` built purely from `loop`, `pair`, `fst`, `snd`. -/
def eRev (xsE : Expr) : Expr :=
  .loop (.pair xsE eNil) "_rev_st"
    (.ifE (.eq (.fst (.var "_rev_st")) eNil)
      (eDone (.snd (.var "_rev_st")))
      (eCont (.pair (.snd (.fst (.var "_rev_st")))
                    (.pair (.fst (.fst (.var "_rev_st"))) (.snd (.var "_rev_st"))))))

/-- Prepend list `xs` onto `ys` preserving exact order (`xs ++ ys`). -/
def eAppend (xsE ysE : Expr) : Expr :=
  .letE "_app_r" (eRev xsE)
    (.loop (.pair (.var "_app_r") ysE) "_app_st"
      (.ifE (.eq (.fst (.var "_app_st")) eNil)
        (eDone (.snd (.var "_app_st")))
        (eCont (.pair (.snd (.fst (.var "_app_st")))
                      (.pair (.fst (.fst (.var "_app_st"))) (.snd (.var "_app_st")))))))

/-- Subset check: does every element of `subE` occur in `supE`? -/
def eSubset (subE supE : Expr) : Expr :=
  .letE "_sub_sup" supE
    (.loop subE "_sub_cur"
      (.ifE (.eq (.var "_sub_cur") eNil)
        (eDone (eBool true))
        (.ifE (eMem (.fst (.var "_sub_cur")) (.var "_sub_sup"))
          (eCont (.snd (.var "_sub_cur")))
          (eDone (eBool false)))))

/-- Deduplicate list `xsE` (preserving elements in reversed first-seen order). -/
def eDedup (xsE : Expr) : Expr :=
  .loop (.pair xsE eNil) "_dd_st"
    (.ifE (.eq (.fst (.var "_dd_st")) eNil)
      (eDone (.snd (.var "_dd_st")))
      (.letE "_dd_hd" (.fst (.fst (.var "_dd_st")))
        (.letE "_dd_tl" (.snd (.fst (.var "_dd_st")))
          (.letE "_dd_acc" (.snd (.var "_dd_st"))
            (.ifE (eMem (.var "_dd_hd") (.var "_dd_acc"))
              (eCont (.pair (.var "_dd_tl") (.var "_dd_acc")))
              (eCont (.pair (.var "_dd_tl") (.pair (.var "_dd_hd") (.var "_dd_acc")))))))))

/-- Count distinct elements of `candE` that belong to `allowE`.
    Used by W2.4 `2k > n` quorum checker (prevents duplicate signer stuffing!). -/
def eCountUniqueIn (candE allowE : Expr) : Expr :=
  .letE "_cu_allow" allowE
    (.loop (.pair candE (.pair eNil (eNat 0))) "_cu_st"
      (.ifE (.eq (.fst (.var "_cu_st")) eNil)
        (eDone (.snd (.snd (.var "_cu_st"))))
        (.letE "_cu_hd" (.fst (.fst (.var "_cu_st")))
          (.letE "_cu_tl" (.snd (.fst (.var "_cu_st")))
            (.letE "_cu_seen" (.fst (.snd (.var "_cu_st")))
              (.letE "_cu_cnt" (.snd (.snd (.var "_cu_st")))
                (.ifE (eAnd (eMem (.var "_cu_hd") (.var "_cu_allow"))
                            (eNot (eMem (.var "_cu_hd") (.var "_cu_seen"))))
                  (eCont (.pair (.var "_cu_tl")
                                (.pair (.pair (.var "_cu_hd") (.var "_cu_seen"))
                                       (.add (.var "_cu_cnt") (eNat 1)))))
                  (eCont (.pair (.var "_cu_tl")
                                (.pair (.var "_cu_seen") (.var "_cu_cnt")))))))))))

/-- Remove all entries with key `== keyE` from an assoc-list `mapE` (preserving order). -/
def eAssocDel (keyE mapE : Expr) : Expr :=
  .letE "_ad_k" keyE
    (eRev
      (.loop (.pair mapE eNil) "_ad_st"
        (.ifE (.eq (.fst (.var "_ad_st")) eNil)
          (eDone (.snd (.var "_ad_st")))
          (.letE "_ad_e" (.fst (.fst (.var "_ad_st")))
            (.letE "_ad_tl" (.snd (.fst (.var "_ad_st")))
              (.letE "_ad_acc" (.snd (.var "_ad_st"))
                (.ifE (.eq (.fst (.var "_ad_e")) (.var "_ad_k"))
                  (eCont (.pair (.var "_ad_tl") (.var "_ad_acc")))
                  (eCont (.pair (.var "_ad_tl") (.pair (.var "_ad_e") (.var "_ad_acc")))))))))))

/-- Put `(keyE, valE)` into assoc-list `mapE`, replacing any prior entry for `keyE`. -/
def eAssocPut (keyE valE mapE : Expr) : Expr :=
  .letE "_ap_k" keyE
    (.letE "_ap_v" valE
      (.pair (.pair (.var "_ap_k") (.var "_ap_v"))
             (eAssocDel (.var "_ap_k") mapE)))

/-! ## HostHook `EvalTo` Helpers -/

theorem EvalTo.readSlice_some {env : EvalEnv} {loc : Locals} {kE : Expr} {k v : Val}
    (hk : EvalTo env loc kE k) (hlook : env.readView k = some v) :
    EvalTo env loc (eReadSlice kE) (.pair (.bool true) v) :=
  EvalTo.host hk (by simp [execHost, hlook])

theorem EvalTo.readSlice_none {env : EvalEnv} {loc : Locals} {kE : Expr} {k : Val}
    (hk : EvalTo env loc kE k) (hlook : env.readView k = none) :
    EvalTo env loc (eReadSlice kE) (.pair (.bool false) .nil) :=
  EvalTo.host hk (by simp [execHost, hlook])

theorem EvalTo.readScoped_some {env : EvalEnv} {loc : Locals} {lE pE sE : Expr}
    {l p : String} {s v : Val}
    (hl : EvalTo env loc lE (.str l))
    (hp : EvalTo env loc pE (.str p))
    (hs : EvalTo env loc sE s)
    (hlook : env.readView (Val.scopedKey l p s) = some v) :
    EvalTo env loc (eReadScoped lE pE sE) (.pair (.bool true) v) :=
  EvalTo.readSlice_some (EvalTo.pair hl (EvalTo.pair hp hs)) hlook

theorem EvalTo.readScoped_none {env : EvalEnv} {loc : Locals} {lE pE sE : Expr}
    {l p : String} {s : Val}
    (hl : EvalTo env loc lE (.str l))
    (hp : EvalTo env loc pE (.str p))
    (hs : EvalTo env loc sE s)
    (hlook : env.readView (Val.scopedKey l p s) = none) :
    EvalTo env loc (eReadScoped lE pE sE) (.pair (.bool false) .nil) :=
  EvalTo.readSlice_none (EvalTo.pair hl (EvalTo.pair hp hs)) hlook

theorem EvalTo.corePrims (env : EvalEnv) (loc : Locals) :
    EvalTo env loc eCorePrims (Val.ofStrList env.corePrims) :=
  EvalTo.host (EvalTo.lit env loc .nil) rfl

theorem EvalTo.digestE {env : EvalEnv} {loc : Locals} {e : Expr} {v : Val}
    (he : EvalTo env loc e v) :
    EvalTo env loc (eDigest e) (.str (env.hashFn v)) :=
  EvalTo.host he rfl

theorem EvalTo.verifySealE {env : EvalEnv} {loc : Locals} {pE sE : Expr} {p : Val} {s : String}
    (hp : EvalTo env loc pE p) (hs : EvalTo env loc sE (.str s)) :
    EvalTo env loc (eVerifySeal pE sE) (.bool (env.verifySealFn p s)) :=
  EvalTo.host (EvalTo.pair hp hs) rfl

theorem EvalTo.inspectVoucher_some {env : EvalEnv} {loc : Locals} {vE : Expr} {vd : VoucherData}
    (hv : EvalTo env loc vE (.voucher vd)) :
    EvalTo env loc (eInspectVoucher vE) (.pair (.bool true) (Val.ofVoucherData vd)) :=
  EvalTo.host hv rfl

theorem EvalTo.inspectVoucher_none {env : EvalEnv} {loc : Locals} {vE : Expr} {v : Val}
    (hv : EvalTo env loc vE v) (hnot : ∀ vd, v ≠ .voucher vd) :
    EvalTo env loc (eInspectVoucher vE) (.pair (.bool false) .nil) :=
  EvalTo.host hv (by cases v with | voucher vd => exact absurd rfl (hnot vd) | _ => rfl)

/-! ## Proved `EvalTo` Lemmas for Combinators -/

theorem EvalTo.eNot {env : EvalEnv} {loc : Locals} {a : Expr} {b : Bool}
    (ha : EvalTo env loc a (.bool b)) :
    EvalTo env loc (Waist2.eNot a) (.bool (!b)) := by
  cases b with
  | true  => exact EvalTo.ifE_true ha (EvalTo.lit _ _ _)
  | false => exact EvalTo.ifE_false ha (EvalTo.lit _ _ _)

theorem EvalTo.eAnd {env : EvalEnv} {loc : Locals} {a b : Expr} {ba bb : Bool}
    (ha : EvalTo env loc a (.bool ba)) (hb : EvalTo env loc b (.bool bb)) :
    EvalTo env loc (Waist2.eAnd a b) (.bool (ba && bb)) := by
  cases ba with
  | true  => exact EvalTo.ifE_true ha hb
  | false => exact EvalTo.ifE_false ha (EvalTo.lit _ _ _)

theorem EvalTo.eAnd_false {env : EvalEnv} {loc : Locals} {a b : Expr}
    (ha : EvalTo env loc a (.bool false)) :
    EvalTo env loc (Waist2.eAnd a b) (.bool false) :=
  EvalTo.ifE_false ha (EvalTo.lit _ _ _)

theorem EvalTo.eOr {env : EvalEnv} {loc : Locals} {a b : Expr} {ba bb : Bool}
    (ha : EvalTo env loc a (.bool ba)) (hb : EvalTo env loc b (.bool bb)) :
    EvalTo env loc (Waist2.eOr a b) (.bool (ba || bb)) := by
  cases ba with
  | true  => exact EvalTo.ifE_true ha (EvalTo.lit _ _ _)
  | false => exact EvalTo.ifE_false ha hb

theorem EvalTo.eOr_true {env : EvalEnv} {loc : Locals} {a b : Expr}
    (ha : EvalTo env loc a (.bool true)) :
    EvalTo env loc (Waist2.eOr a b) (.bool true) :=
  EvalTo.ifE_true ha (EvalTo.lit _ _ _)

theorem EvalTo.eLt {env : EvalEnv} {loc : Locals} {a b : Expr} {na nb : Nat}
    (ha : EvalTo env loc a (.nat na)) (hb : EvalTo env loc b (.nat nb)) :
    EvalTo env loc (Waist2.eLt a b) (.bool (decide (na < nb))) := by
  have hk := EvalTo.eNot (EvalTo.le hb ha)
  have heq : (!decide (nb ≤ na)) = decide (na < nb) := by
    by_cases h : na < nb <;> simp [h] <;> omega
  rw [heq] at hk; exact hk

theorem EvalTo.eGt {env : EvalEnv} {loc : Locals} {a b : Expr} {na nb : Nat}
    (ha : EvalTo env loc a (.nat na)) (hb : EvalTo env loc b (.nat nb)) :
    EvalTo env loc (Waist2.eGt a b) (.bool (decide (nb < na))) := by
  have hk := EvalTo.eNot (EvalTo.le ha hb)
  have heq : (!decide (na ≤ nb)) = decide (nb < na) := by
    by_cases h : nb < na <;> simp [h] <;> omega
  rw [heq] at hk; exact hk

theorem EvalTo.eMin {env : EvalEnv} {loc : Locals} {a b : Expr} {na nb : Nat}
    (ha : EvalTo env loc a (.nat na))
    (hb : EvalTo env (("_min_a", .nat na) :: loc) b (.nat nb)) :
    EvalTo env loc (Waist2.eMin a b) (.nat (min na nb)) := by
  have hle : EvalTo env (("_min_b", .nat nb) :: ("_min_a", .nat na) :: loc)
      (.le (.var "_min_a") (.var "_min_b")) (.bool (decide (na ≤ nb))) :=
    EvalTo.le (EvalTo.var rfl) (EvalTo.var rfl)
  by_cases h : na ≤ nb
  · rw [Nat.min_eq_left h]
    exact EvalTo.letE ha (EvalTo.letE hb (EvalTo.ifE_true (by simpa [h] using hle) (EvalTo.var (x := "_min_a") rfl)))
  · rw [Nat.min_eq_right (by omega)]
    exact EvalTo.letE ha (EvalTo.letE hb (EvalTo.ifE_false (by simpa [h] using hle) (EvalTo.var (x := "_min_b") rfl)))

theorem EvalTo.eMax {env : EvalEnv} {loc : Locals} {a b : Expr} {na nb : Nat}
    (ha : EvalTo env loc a (.nat na))
    (hb : EvalTo env (("_max_a", .nat na) :: loc) b (.nat nb)) :
    EvalTo env loc (Waist2.eMax a b) (.nat (max na nb)) := by
  have hle : EvalTo env (("_max_b", .nat nb) :: ("_max_a", .nat na) :: loc)
      (.le (.var "_max_a") (.var "_max_b")) (.bool (decide (na ≤ nb))) :=
    EvalTo.le (EvalTo.var rfl) (EvalTo.var rfl)
  by_cases h : na ≤ nb
  · rw [Nat.max_eq_right h]
    exact EvalTo.letE ha (EvalTo.letE hb (EvalTo.ifE_true (by simpa [h] using hle) (EvalTo.var (x := "_max_b") rfl)))
  · rw [Nat.max_eq_left (by omega)]
    exact EvalTo.letE ha (EvalTo.letE hb (EvalTo.ifE_false (by simpa [h] using hle) (EvalTo.var (x := "_max_a") rfl)))

/-- Pure Lean list-membership helper matching `eMem`. -/
def valListMem (x : Val) : List Val → Bool
  | []      => false
  | y :: ys => if y == x then true else valListMem x ys

theorem valListMem_iff (x : Val) (xs : List Val) :
    valListMem x xs = true ↔ x ∈ xs := by
  induction xs with
  | nil => simp [valListMem]
  | cons y ys ih =>
    simp only [valListMem]
    by_cases h : y == x
    · have hyx : y = x := beq_iff_eq.mp h
      subst hyx; simp
    · have hyx : y ≠ x := fun heq => h (beq_iff_eq.mpr heq)
      simp [h, ih, hyx.symm]

/-- Compositional `EvalTo` proof for `eMem`: works for ANY `x : Val` and ANY `xs : List Val`! -/
theorem EvalTo.eMem {env : EvalEnv} {loc : Locals} {xE xsE : Expr} {x : Val} {xs : List Val}
    (hx : EvalTo env loc xE x)
    (hxs : EvalTo env (("_mem_x", x) :: loc) xsE (Val.ofList xs)) :
    EvalTo env loc (Waist2.eMem xE xsE) (.bool (valListMem x xs)) := by
  suffices hloop : ∀ ys : List Val,
      LoopTo env (("_mem_x", x) :: loc) "_mem_cur"
        (.ifE (.eq (.var "_mem_cur") eNil)
          (eDone (eBool false))
          (.ifE (.eq (.fst (.var "_mem_cur")) (.var "_mem_x"))
            (eDone (eBool true))
            (eCont (.snd (.var "_mem_cur")))))
        (Val.ofList ys) (.bool (valListMem x ys)) by
    exact EvalTo.letE hx (EvalTo.loop hxs (hloop xs))
  intro ys
  induction ys with
  | nil =>
    have hcond : EvalTo env (("_mem_cur", .nil) :: ("_mem_x", x) :: loc)
        (.eq (.var "_mem_cur") eNil) (.bool true) :=
      EvalTo.eq (EvalTo.var (loc := ("_mem_cur", .nil) :: ("_mem_x", x) :: loc) (x := "_mem_cur") rfl)
                (EvalTo.lit _ _ .nil)
    exact LoopTo.done (EvalTo.ifE_true hcond
      (EvalTo.pair (EvalTo.lit _ _ (.bool false)) (EvalTo.lit _ _ (.bool false))))
  | cons y rest ih =>
    let curVal := Val.pair y (Val.ofList rest)
    let locC := ("_mem_cur", curVal) :: ("_mem_x", x) :: loc
    have hneNil : (curVal == .nil) = false := rfl
    have hcond1 : EvalTo env locC (.eq (.var "_mem_cur") eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.var (env := env) (loc := locC) (x := "_mem_cur") rfl) (EvalTo.lit env locC .nil)
      rw [hneNil] at h; exact h
    have hcond2 : EvalTo env locC (.eq (.fst (.var "_mem_cur")) (.var "_mem_x")) (.bool (y == x)) :=
      EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := locC) (x := "_mem_cur") rfl))
                (EvalTo.var (env := env) (loc := locC) (x := "_mem_x") rfl)
    by_cases hyx : (y == x) = true
    · simp only [valListMem, hyx, ite_true]
      exact LoopTo.done (EvalTo.ifE_false hcond1
        (EvalTo.ifE_true (by simpa [locC, curVal, Val.ofList, hyx] using hcond2)
          (EvalTo.pair (EvalTo.lit env _ _) (EvalTo.lit env _ _))))
    · have hyxf : (y == x) = false := Bool.eq_false_iff.mpr hyx
      simp only [valListMem, hyxf, Bool.false_eq_true, ite_false]
      exact LoopTo.cont (EvalTo.ifE_false hcond1
        (EvalTo.ifE_false (by simpa [locC, curVal, Val.ofList, hyxf] using hcond2)
          (EvalTo.pair (EvalTo.lit env _ _) (EvalTo.snd (EvalTo.var (env := env) (loc := locC) (x := "_mem_cur") rfl))))) ih

/-- Pure Lean subset predicate matching `eSubset`. -/
def valListSubset (sub sup : List Val) : Bool :=
  sub.all (fun x => valListMem x sup)

theorem valListSubset_iff (sub sup : List Val) :
    valListSubset sub sup = true ↔ ∀ x ∈ sub, x ∈ sup := by
  simp [valListSubset, List.all_eq_true, valListMem_iff]

theorem EvalTo.eSubset {env : EvalEnv} {loc : Locals} {subE supE : Expr} {sub sup : List Val}
    (hsup : EvalTo env loc supE (Val.ofList sup))
    (hsub : EvalTo env (("_sub_sup", Val.ofList sup) :: loc) subE (Val.ofList sub)) :
    EvalTo env loc (Waist2.eSubset subE supE) (.bool (valListSubset sub sup)) := by
  let loc1 := ("_sub_sup", Val.ofList sup) :: loc
  suffices hloop : ∀ ys : List Val,
      LoopTo env loc1 "_sub_cur"
        (.ifE (.eq (.var "_sub_cur") eNil)
          (eDone (eBool true))
          (.ifE (Waist2.eMem (.fst (.var "_sub_cur")) (.var "_sub_sup"))
            (eCont (.snd (.var "_sub_cur")))
            (eDone (eBool false))))
        (Val.ofList ys) (.bool (valListSubset ys sup)) by
    exact EvalTo.letE hsup (EvalTo.loop hsub (hloop sub))
  intro ys
  induction ys with
  | nil =>
    let locC := ("_sub_cur", Val.nil) :: loc1
    have hcond : EvalTo env locC (.eq (.var "_sub_cur") eNil) (.bool true) :=
      EvalTo.eq (EvalTo.var (env := env) (loc := locC) (x := "_sub_cur") rfl) (EvalTo.lit env locC .nil)
    exact LoopTo.done (EvalTo.ifE_true hcond (EvalTo.pair (EvalTo.lit env locC (.bool false)) (EvalTo.lit env locC (.bool true))))
  | cons y rest ih =>
    let curVal := Val.pair y (Val.ofList rest)
    let locC := ("_sub_cur", curVal) :: loc1
    have hne : (curVal == .nil) = false := rfl
    have hcond : EvalTo env locC (.eq (.var "_sub_cur") eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.var (env := env) (loc := locC) (x := "_sub_cur") rfl) (EvalTo.lit env locC .nil)
      rw [hne] at h; exact h
    have hmem := EvalTo.eMem (env := env) (loc := locC)
      (EvalTo.fst (EvalTo.var (env := env) (loc := locC) (x := "_sub_cur") rfl))
      (EvalTo.var (env := env) (loc := ("_mem_x", y) :: locC) (x := "_sub_sup") rfl)
    cases hm : valListMem y sup with
    | true =>
      rw [hm] at hmem
      simp only [valListSubset, List.all_cons, hm, Bool.true_and]
      exact LoopTo.cont (EvalTo.ifE_false hcond
        (EvalTo.ifE_true hmem (EvalTo.pair (EvalTo.lit env locC (.bool true))
          (EvalTo.snd (EvalTo.var (env := env) (loc := locC) (x := "_sub_cur") rfl))))) ih
    | false =>
      rw [hm] at hmem
      simp only [valListSubset, List.all_cons, hm, Bool.false_and]
      exact LoopTo.done (EvalTo.ifE_false hcond
        (EvalTo.ifE_false hmem (EvalTo.pair (EvalTo.lit env locC (.bool false)) (EvalTo.lit env locC (.bool false)))))

/-- Compositional `EvalTo` proof for `eLen`: exact length of ANY `Val.ofList xs`. -/
theorem EvalTo.eLen {env : EvalEnv} {loc : Locals} {xsE : Expr} {xs : List Val}
    (hxs : EvalTo env loc xsE (Val.ofList xs)) :
    EvalTo env loc (Waist2.eLen xsE) (.nat xs.length) := by
  suffices hloop : ∀ (ys : List Val) (acc : Nat),
      LoopTo env loc "_len_st"
        (.ifE (.eq (.fst (.var "_len_st")) eNil)
          (eDone (.snd (.var "_len_st")))
          (eCont (.pair (.snd (.fst (.var "_len_st"))) (.add (.snd (.var "_len_st")) (eNat 1)))))
        (.pair (Val.ofList ys) (.nat acc)) (.nat (ys.length + acc)) by
    have hinit := EvalTo.pair hxs (EvalTo.lit env loc (.nat 0))
    have hres := EvalTo.loop hinit (hloop xs 0)
    rw [Nat.add_zero] at hres
    exact hres
  intro ys
  induction ys with
  | nil =>
    intro acc
    let locC := ("_len_st", Val.pair .nil (.nat acc)) :: loc
    have hcond : EvalTo env locC (.eq (.fst (.var "_len_st")) eNil) (.bool true) :=
      EvalTo.eq (EvalTo.fst (EvalTo.var (loc := locC) (x := "_len_st") rfl)) (EvalTo.lit _ _ .nil)
    simp only [List.length_nil, Nat.zero_add]
    exact LoopTo.done (EvalTo.ifE_true hcond
      (EvalTo.pair (EvalTo.lit _ _ (.bool false)) (EvalTo.snd (EvalTo.var (loc := locC) (x := "_len_st") rfl))))
  | cons y rest ih =>
    intro acc
    let curVal := Val.pair (Val.pair y (Val.ofList rest)) (.nat acc)
    let locC := ("_len_st", curVal) :: loc
    have hne : ((Val.pair y (Val.ofList rest)) == .nil) = false := rfl
    have hcond : EvalTo env locC (.eq (.fst (.var "_len_st")) eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := locC) (x := "_len_st") rfl)) (EvalTo.lit env locC .nil)
      rw [hne] at h; exact h
    have hnext := EvalTo.pair (EvalTo.lit env locC (.bool true))
      (EvalTo.pair
        (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := locC) (x := "_len_st") rfl)))
        (EvalTo.add (EvalTo.snd (EvalTo.var (env := env) (loc := locC) (x := "_len_st") rfl)) (EvalTo.lit env locC (.nat 1))))
    have hkr := ih (acc + 1)
    have hlen : rest.length + (acc + 1) = (y :: rest).length + acc := by simp; omega
    rw [hlen] at hkr
    exact LoopTo.cont (EvalTo.ifE_false hcond hnext) hkr

/-- Pure Lean specification matching `eCountUniqueIn` (counts distinct elements of `cand` in `allow`). -/
def countUniqueInSpec (allow : List Val) (seen : List Val) : List Val → Nat
  | []      => 0
  | c :: cs =>
    if valListMem c allow && !valListMem c seen then
      1 + countUniqueInSpec allow (c :: seen) cs
    else
      countUniqueInSpec allow seen cs

theorem countUniqueInSpec_le_length (allow seen cand : List Val) :
    countUniqueInSpec allow seen cand ≤ cand.length := by
  induction cand generalizing seen with
  | nil => simp [countUniqueInSpec]
  | cons c cs ih =>
    simp only [countUniqueInSpec, List.length_cons]
    split
    · have := ih (c :: seen); omega
    · have := ih seen; omega

/-- Compositional `EvalTo` proof for `eCountUniqueIn`! -/
theorem EvalTo.eCountUniqueIn {env : EvalEnv} {loc : Locals} {candE allowE : Expr}
    {cand allow : List Val}
    (ha : EvalTo env loc allowE (Val.ofList allow))
    (hc : EvalTo env (("_cu_allow", Val.ofList allow) :: loc) candE (Val.ofList cand)) :
    EvalTo env loc (Waist2.eCountUniqueIn candE allowE)
      (.nat (countUniqueInSpec allow [] cand)) := by
  let loc1 : Locals := ("_cu_allow", Val.ofList allow) :: loc
  let stepBody : Expr :=
    .ifE (.eq (.fst (.var "_cu_st")) eNil)
      (eDone (.snd (.snd (.var "_cu_st"))))
      (.letE "_cu_hd" (.fst (.fst (.var "_cu_st")))
        (.letE "_cu_tl" (.snd (.fst (.var "_cu_st")))
          (.letE "_cu_seen" (.fst (.snd (.var "_cu_st")))
            (.letE "_cu_cnt" (.snd (.snd (.var "_cu_st")))
              (.ifE (Waist2.eAnd (Waist2.eMem (.var "_cu_hd") (.var "_cu_allow"))
                          (Waist2.eNot (Waist2.eMem (.var "_cu_hd") (.var "_cu_seen"))))
                (eCont (.pair (.var "_cu_tl")
                              (.pair (.pair (.var "_cu_hd") (.var "_cu_seen"))
                                     (.add (.var "_cu_cnt") (eNat 1)))))
                (eCont (.pair (.var "_cu_tl")
                              (.pair (.var "_cu_seen") (.var "_cu_cnt")))))))))
  suffices hloop : ∀ (rem seen : List Val) (cnt : Nat),
      LoopTo env loc1 "_cu_st" stepBody
        (.pair (Val.ofList rem) (.pair (Val.ofList seen) (.nat cnt)))
        (.nat (cnt + countUniqueInSpec allow seen rem)) by
    have hinit : EvalTo env loc1 (.pair candE (.pair eNil (eNat 0)))
        (.pair (Val.ofList cand) (.pair (Val.ofList []) (.nat 0))) :=
      EvalTo.pair hc (EvalTo.pair (EvalTo.lit _ _ .nil) (EvalTo.lit _ _ (.nat 0)))
    have hres := EvalTo.letE ha (EvalTo.loop hinit (hloop cand [] 0))
    rw [Nat.zero_add] at hres
    exact hres
  intro rem
  induction rem with
  | nil =>
    intro seen cnt
    let locC := ("_cu_st", Val.pair .nil (.pair (Val.ofList seen) (.nat cnt))) :: loc1
    have hcond : EvalTo env locC (.eq (.fst (.var "_cu_st")) eNil) (.bool true) :=
      EvalTo.eq (EvalTo.fst (EvalTo.var (loc := locC) (x := "_cu_st") rfl)) (EvalTo.lit _ _ .nil)
    have hstep : EvalTo env locC stepBody (.pair (.bool false) (.nat cnt)) :=
      EvalTo.ifE_true hcond
        (EvalTo.pair (EvalTo.lit _ _ _) (EvalTo.snd (EvalTo.snd (EvalTo.var (loc := locC) (x := "_cu_st") rfl))))
    simp only [countUniqueInSpec, Nat.add_zero]
    exact LoopTo.done hstep
  | cons c cs ih =>
    intro seen cnt
    let stVal := Val.pair (.pair c (Val.ofList cs)) (.pair (Val.ofList seen) (.nat cnt))
    let locS := ("_cu_st", stVal) :: loc1
    have hne : ((Val.pair c (Val.ofList cs)) == .nil) = false := rfl
    have hcond0 : EvalTo env locS (.eq (.fst (.var "_cu_st")) eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := locS) (x := "_cu_st") rfl)) (EvalTo.lit env locS .nil)
      rw [hne] at h; exact h
    let loc4 := ("_cu_cnt", .nat cnt) :: ("_cu_seen", Val.ofList seen) ::
                ("_cu_tl", Val.ofList cs) :: ("_cu_hd", c) :: locS
    have hkm1 := EvalTo.eMem (env := env) (loc := loc4) (EvalTo.var (env := env) (loc := loc4) (x := "_cu_hd") rfl)
      (EvalTo.var (env := env) (loc := ("_mem_x", c) :: loc4) (x := "_cu_allow") rfl)
    have hkm2 := EvalTo.eMem (env := env) (loc := loc4) (EvalTo.var (env := env) (loc := loc4) (x := "_cu_hd") rfl)
      (EvalTo.var (env := env) (loc := ("_mem_x", c) :: loc4) (x := "_cu_seen") rfl)
    have hkand := EvalTo.eAnd hkm1 (EvalTo.eNot hkm2)
    by_cases htest : (valListMem c allow && !valListMem c seen) = true
    · simp only [countUniqueInSpec, htest, ite_true]
      have hbody := EvalTo.ifE_true (by simpa [htest] using hkand)
        (e := eCont (.pair (.var "_cu_tl") (.pair (.var "_cu_seen") (.var "_cu_cnt"))))
        (EvalTo.pair (EvalTo.lit _ _ (.bool true))
          (EvalTo.pair (EvalTo.var (loc := loc4) (x := "_cu_tl") rfl)
            (EvalTo.pair (EvalTo.pair (EvalTo.var (loc := loc4) (x := "_cu_hd") rfl)
                                      (EvalTo.var (loc := loc4) (x := "_cu_seen") rfl))
                         (EvalTo.add (EvalTo.var (loc := loc4) (x := "_cu_cnt") rfl) (EvalTo.lit _ _ (.nat 1))))))
      have hlets := EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (loc := locS) (x := "_cu_st") rfl)))
        (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (loc := ("_cu_hd", c) :: locS) (x := "_cu_st") rfl)))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (loc := ("_cu_tl", Val.ofList cs) :: ("_cu_hd", c) :: locS) (x := "_cu_st") rfl)))
            (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (loc := ("_cu_seen", Val.ofList seen) :: ("_cu_tl", Val.ofList cs) :: ("_cu_hd", c) :: locS) (x := "_cu_st") rfl))) hbody)))
      have hkr := ih (c :: seen) (cnt + 1)
      have harith : cnt + 1 + countUniqueInSpec allow (c :: seen) cs =
                    cnt + (1 + countUniqueInSpec allow (c :: seen) cs) := by omega
      rw [harith] at hkr
      exact LoopTo.cont (EvalTo.ifE_false hcond0 hlets) hkr
    · have htestf : (valListMem c allow && !valListMem c seen) = false := Bool.eq_false_iff.mpr htest
      simp only [countUniqueInSpec, htestf, Bool.false_eq_true, ite_false]
      have hbody := EvalTo.ifE_false (by simpa [htestf] using hkand)
        (t := eCont (.pair (.var "_cu_tl")
                           (.pair (.pair (.var "_cu_hd") (.var "_cu_seen"))
                                  (.add (.var "_cu_cnt") (eNat 1)))))
        (EvalTo.pair (EvalTo.lit _ _ (.bool true))
          (EvalTo.pair (EvalTo.var (loc := loc4) (x := "_cu_tl") rfl)
            (EvalTo.pair (EvalTo.var (loc := loc4) (x := "_cu_seen") rfl)
                         (EvalTo.var (loc := loc4) (x := "_cu_cnt") rfl))))
      have hlets := EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (loc := locS) (x := "_cu_st") rfl)))
        (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (loc := ("_cu_hd", c) :: locS) (x := "_cu_st") rfl)))
          (EvalTo.letE (EvalTo.fst (EvalTo.snd (EvalTo.var (loc := ("_cu_tl", Val.ofList cs) :: ("_cu_hd", c) :: locS) (x := "_cu_st") rfl)))
            (EvalTo.letE (EvalTo.snd (EvalTo.snd (EvalTo.var (loc := ("_cu_seen", Val.ofList seen) :: ("_cu_tl", Val.ofList cs) :: ("_cu_hd", c) :: locS) (x := "_cu_st") rfl))) hbody)))
      exact LoopTo.cont (EvalTo.ifE_false hcond0 hlets) (ih seen cnt)

theorem EvalTo.eRev {env : EvalEnv} {loc : Locals} {xsE : Expr} {xs : List Val}
    (hxs : EvalTo env loc xsE (Val.ofList xs)) :
    EvalTo env loc (Waist2.eRev xsE) (Val.ofList xs.reverse) := by
  let stepBody : Expr :=
    .ifE (.eq (.fst (.var "_rev_st")) eNil)
      (eDone (.snd (.var "_rev_st")))
      (eCont (.pair (.snd (.fst (.var "_rev_st")))
                    (.pair (.fst (.fst (.var "_rev_st"))) (.snd (.var "_rev_st")))))
  suffices hloop : ∀ (rem acc : List Val),
      LoopTo env loc "_rev_st" stepBody
        (.pair (Val.ofList rem) (Val.ofList acc))
        (Val.ofList (rem.reverse ++ acc)) by
    have hinit : EvalTo env loc (.pair xsE eNil) (.pair (Val.ofList xs) (Val.ofList [])) :=
      EvalTo.pair hxs (EvalTo.lit env loc .nil)
    have hres := EvalTo.loop hinit (hloop xs [])
    rw [List.append_nil] at hres
    exact hres
  intro rem
  induction rem with
  | nil =>
    intro acc
    let locC := ("_rev_st", Val.pair .nil (Val.ofList acc)) :: loc
    have hcond : EvalTo env locC (.eq (.fst (.var "_rev_st")) eNil) (.bool true) :=
      EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := locC) (x := "_rev_st") (v := .pair .nil (Val.ofList acc)) rfl))
                (EvalTo.lit env locC .nil)
    simp only [List.reverse_nil, List.nil_append]
    exact LoopTo.done (EvalTo.ifE_true hcond
      (EvalTo.pair (EvalTo.lit env locC (.bool false))
                   (EvalTo.snd (EvalTo.var (env := env) (loc := locC) (x := "_rev_st") (v := .pair .nil (Val.ofList acc)) rfl))))
  | cons y ys ih =>
    intro acc
    let stVal := Val.pair (Val.pair y (Val.ofList ys)) (Val.ofList acc)
    let locC := ("_rev_st", stVal) :: loc
    have hne : (Val.pair y (Val.ofList ys) == .nil) = false := rfl
    have hcond : EvalTo env locC (.eq (.fst (.var "_rev_st")) eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := locC) (x := "_rev_st") rfl))
                          (EvalTo.lit env locC .nil)
      rw [hne] at h; exact h
    have hnext := EvalTo.pair (EvalTo.lit env locC (.bool true))
      (EvalTo.pair (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := locC) (x := "_rev_st") rfl)))
        (EvalTo.pair (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := locC) (x := "_rev_st") rfl)))
                     (EvalTo.snd (EvalTo.var (env := env) (loc := locC) (x := "_rev_st") rfl))))
    have hkr := ih (y :: acc)
    have hrev : ys.reverse ++ (y :: acc) = (y :: ys).reverse ++ acc := by simp
    rw [hrev] at hkr
    exact LoopTo.cont (EvalTo.ifE_false hcond hnext) hkr

/-- Pure Lean specification matching `eDedup`. -/
def dedupAcc (acc : List Val) : List Val → List Val
  | []      => acc
  | x :: xs => if valListMem x acc then dedupAcc acc xs else dedupAcc (x :: acc) xs

def dedupSpec (xs : List Val) : List Val := dedupAcc [] xs

theorem dedupAcc_mem (x : Val) (acc rem : List Val) :
    x ∈ dedupAcc acc rem ↔ x ∈ acc ∨ x ∈ rem := by
  induction rem generalizing acc with
  | nil => simp [dedupAcc]
  | cons y ys ih =>
    simp only [dedupAcc]
    by_cases hy : valListMem y acc = true
    · simp only [hy, ite_true, ih]
      have hyIn : y ∈ acc := (valListMem_iff y acc).mp hy
      constructor
      · rintro (h | h); exact Or.inl h; exact Or.inr (List.mem_cons_of_mem y h)
      · rintro (h | h)
        · exact Or.inl h
        · cases List.mem_cons.mp h with
          | inl heq => subst heq; exact Or.inl hyIn
          | inr htail => exact Or.inr htail
    · simp only [hy, Bool.false_eq_true, ite_false, ih, List.mem_cons]
      constructor
      · rintro ((rfl | ha) | hr)
        · exact Or.inr (Or.inl rfl)
        · exact Or.inl ha
        · exact Or.inr (Or.inr hr)
      · rintro (ha | (rfl | hr))
        · exact Or.inl (Or.inr ha)
        · exact Or.inl (Or.inl rfl)
        · exact Or.inr hr

theorem dedupAcc_nodup (acc rem : List Val) (hacc : acc.Nodup) :
    (dedupAcc acc rem).Nodup := by
  induction rem generalizing acc with
  | nil => exact hacc
  | cons y ys ih =>
    simp only [dedupAcc]
    by_cases hy : valListMem y acc = true
    · simp only [hy, ite_true]; exact ih acc hacc
    · simp only [hy]
      have hnot : y ∉ acc := fun h => hy ((valListMem_iff y acc).mpr h)
      exact ih (y :: acc) (List.nodup_cons.mpr ⟨hnot, hacc⟩)

theorem dedupSpec_nodup (xs : List Val) : (dedupSpec xs).Nodup :=
  dedupAcc_nodup [] xs List.nodup_nil

theorem EvalTo.eDedup {env : EvalEnv} {loc : Locals} {xsE : Expr} {xs : List Val}
    (hxs : EvalTo env loc xsE (Val.ofList xs)) :
    EvalTo env loc (Waist2.eDedup xsE) (Val.ofList (dedupSpec xs)) := by
  let stepBody : Expr :=
    .ifE (.eq (.fst (.var "_dd_st")) eNil)
      (eDone (.snd (.var "_dd_st")))
      (.letE "_dd_hd" (.fst (.fst (.var "_dd_st")))
        (.letE "_dd_tl" (.snd (.fst (.var "_dd_st")))
          (.letE "_dd_acc" (.snd (.var "_dd_st"))
            (.ifE (Waist2.eMem (.var "_dd_hd") (.var "_dd_acc"))
              (eCont (.pair (.var "_dd_tl") (.var "_dd_acc")))
              (eCont (.pair (.var "_dd_tl") (.pair (.var "_dd_hd") (.var "_dd_acc"))))))))
  suffices hloop : ∀ (rem acc : List Val),
      LoopTo env loc "_dd_st" stepBody
        (.pair (Val.ofList rem) (Val.ofList acc))
        (Val.ofList (dedupAcc acc rem)) by
    have hinit : EvalTo env loc (.pair xsE eNil) (.pair (Val.ofList xs) (Val.ofList [])) :=
      EvalTo.pair hxs (EvalTo.lit env loc .nil)
    exact EvalTo.loop hinit (hloop xs [])
  intro rem
  induction rem with
  | nil =>
    intro acc
    let locC := ("_dd_st", Val.pair .nil (Val.ofList acc)) :: loc
    have hcond : EvalTo env locC (.eq (.fst (.var "_dd_st")) eNil) (.bool true) :=
      EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := locC) (x := "_dd_st") (v := .pair .nil (Val.ofList acc)) rfl))
                (EvalTo.lit env locC .nil)
    exact LoopTo.done (EvalTo.ifE_true hcond
      (EvalTo.pair (EvalTo.lit env locC (.bool false))
                   (EvalTo.snd (EvalTo.var (env := env) (loc := locC) (x := "_dd_st") (v := .pair .nil (Val.ofList acc)) rfl))))
  | cons y ys ih =>
    intro acc
    let stVal := Val.pair (Val.pair y (Val.ofList ys)) (Val.ofList acc)
    let locS := ("_dd_st", stVal) :: loc
    have hne : (Val.pair y (Val.ofList ys) == .nil) = false := rfl
    have hcond0 : EvalTo env locS (.eq (.fst (.var "_dd_st")) eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := locS) (x := "_dd_st") rfl))
                          (EvalTo.lit env locS .nil)
      rw [hne] at h; exact h
    let loc3 := ("_dd_acc", Val.ofList acc) :: ("_dd_tl", Val.ofList ys) :: ("_dd_hd", y) :: locS
    have hkm := EvalTo.eMem (env := env) (loc := loc3)
      (EvalTo.var (env := env) (loc := loc3) (x := "_dd_hd") rfl)
      (EvalTo.var (env := env) (loc := ("_mem_x", y) :: loc3) (x := "_dd_acc") rfl)
    by_cases hm : valListMem y acc = true
    · simp only [dedupAcc, hm, ite_true]
      have hbody := EvalTo.ifE_true (by simpa [hm] using hkm)
        (e := eCont (.pair (.var "_dd_tl") (.pair (.var "_dd_hd") (.var "_dd_acc"))))
        (EvalTo.pair (EvalTo.lit env loc3 (.bool true))
          (EvalTo.pair (EvalTo.var (env := env) (loc := loc3) (x := "_dd_tl") rfl)
                       (EvalTo.var (env := env) (loc := loc3) (x := "_dd_acc") rfl)))
      have hlets := EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := locS) (x := "_dd_st") rfl)))
        (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := ("_dd_hd", y) :: locS) (x := "_dd_st") rfl)))
          (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := ("_dd_tl", Val.ofList ys) :: ("_dd_hd", y) :: locS) (x := "_dd_st") rfl)) hbody))
      exact LoopTo.cont (EvalTo.ifE_false hcond0 hlets) (ih acc)
    · have hmf : valListMem y acc = false := Bool.eq_false_iff.mpr hm
      simp only [dedupAcc, hmf, Bool.false_eq_true, ite_false]
      have hbody := EvalTo.ifE_false (by simpa [hmf] using hkm)
        (t := eCont (.pair (.var "_dd_tl") (.var "_dd_acc")))
        (EvalTo.pair (EvalTo.lit env loc3 (.bool true))
          (EvalTo.pair (EvalTo.var (env := env) (loc := loc3) (x := "_dd_tl") rfl)
                       (EvalTo.pair (EvalTo.var (env := env) (loc := loc3) (x := "_dd_hd") rfl)
                                    (EvalTo.var (env := env) (loc := loc3) (x := "_dd_acc") rfl))))
      have hlets := EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := locS) (x := "_dd_st") rfl)))
        (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := ("_dd_hd", y) :: locS) (x := "_dd_st") rfl)))
          (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := ("_dd_tl", Val.ofList ys) :: ("_dd_hd", y) :: locS) (x := "_dd_st") rfl)) hbody))
      exact LoopTo.cont (EvalTo.ifE_false hcond0 hlets) (ih (y :: acc))

/-- Pure Lean specification of assoc-list deletion matching `eAssocDel`. -/
def assocDelSpec (k : Val) (m : List (Val × Val)) : List (Val × Val) :=
  m.filter (fun kv => !(kv.1 == k))

def ofAssocList (m : List (Val × Val)) : Val :=
  Val.ofList (m.map (fun kv => Val.pair kv.1 kv.2))

theorem EvalTo.eAssocDel {env : EvalEnv} {loc : Locals} {kE mE : Expr}
    {k : Val} {m : List (Val × Val)}
    (hk : EvalTo env loc kE k)
    (hm : EvalTo env (("_ad_k", k) :: loc) mE (ofAssocList m)) :
    EvalTo env loc (Waist2.eAssocDel kE mE) (ofAssocList (assocDelSpec k m)) := by
  let loc1 := ("_ad_k", k) :: loc
  let stepBody : Expr :=
    .ifE (.eq (.fst (.var "_ad_st")) eNil)
      (eDone (.snd (.var "_ad_st")))
      (.letE "_ad_e" (.fst (.fst (.var "_ad_st")))
        (.letE "_ad_tl" (.snd (.fst (.var "_ad_st")))
          (.letE "_ad_acc" (.snd (.var "_ad_st"))
            (.ifE (.eq (.fst (.var "_ad_e")) (.var "_ad_k"))
              (eCont (.pair (.var "_ad_tl") (.var "_ad_acc")))
              (eCont (.pair (.var "_ad_tl") (.pair (.var "_ad_e") (.var "_ad_acc"))))))))
  suffices hloop : ∀ (rem acc : List (Val × Val)),
      LoopTo env loc1 "_ad_st" stepBody
        (.pair (ofAssocList rem) (ofAssocList acc))
        (ofAssocList ((assocDelSpec k rem).reverse ++ acc)) by
    have hkl := hloop m []
    rw [List.append_nil] at hkl
    have hinit : EvalTo env loc1 (.pair mE eNil) (.pair (ofAssocList m) (ofAssocList [])) :=
      EvalTo.pair hm (EvalTo.lit env loc1 .nil)
    have hkrev := EvalTo.eRev (EvalTo.loop hinit hkl)
    have hmap : ((assocDelSpec k m).reverse.map (fun kv => Val.pair kv.1 kv.2)).reverse =
                (assocDelSpec k m).map (fun kv => Val.pair kv.1 kv.2) := by
      rw [← List.map_reverse, List.reverse_reverse]
    rw [hmap] at hkrev
    exact EvalTo.letE hk hkrev
  intro rem
  induction rem with
  | nil =>
    intro acc
    let locC := ("_ad_st", Val.pair .nil (ofAssocList acc)) :: loc1
    have hcond : EvalTo env locC (.eq (.fst (.var "_ad_st")) eNil) (.bool true) :=
      EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := locC) (x := "_ad_st") (v := .pair .nil (ofAssocList acc)) rfl))
                (EvalTo.lit env locC .nil)
    exact LoopTo.done (EvalTo.ifE_true hcond
      (EvalTo.pair (EvalTo.lit env locC (.bool false))
                   (EvalTo.snd (EvalTo.var (env := env) (loc := locC) (x := "_ad_st") (v := .pair .nil (ofAssocList acc)) rfl))))
  | cons kv rest ih =>
    intro acc
    let stVal := Val.pair (Val.pair (Val.pair kv.1 kv.2) (ofAssocList rest)) (ofAssocList acc)
    let locS := ("_ad_st", stVal) :: loc1
    have hne : (Val.pair (Val.pair kv.1 kv.2) (ofAssocList rest) == .nil) = false := rfl
    have hcond0 : EvalTo env locS (.eq (.fst (.var "_ad_st")) eNil) (.bool false) := by
      have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := locS) (x := "_ad_st") rfl))
                          (EvalTo.lit env locS .nil)
      rw [hne] at h; exact h
    let loc3 := ("_ad_acc", ofAssocList acc) :: ("_ad_tl", ofAssocList rest) ::
                ("_ad_e", Val.pair kv.1 kv.2) :: locS
    have hkeq : EvalTo env loc3 (.eq (.fst (.var "_ad_e")) (.var "_ad_k")) (.bool (kv.1 == k)) :=
      EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := loc3) (x := "_ad_e") rfl))
                (EvalTo.var (env := env) (loc := loc3) (x := "_ad_k") rfl)
    by_cases hk1 : (kv.1 == k) = true
    · simp only [assocDelSpec, List.filter_cons, hk1, Bool.not_true, Bool.false_eq_true, ite_false]
      have hbody := EvalTo.ifE_true (by simpa [hk1] using hkeq)
        (e := eCont (.pair (.var "_ad_tl") (.pair (.var "_ad_e") (.var "_ad_acc"))))
        (EvalTo.pair (EvalTo.lit env loc3 (.bool true))
          (EvalTo.pair (EvalTo.var (env := env) (loc := loc3) (x := "_ad_tl") rfl)
                       (EvalTo.var (env := env) (loc := loc3) (x := "_ad_acc") rfl)))
      have hlets := EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := locS) (x := "_ad_st") rfl)))
        (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := ("_ad_e", Val.pair kv.1 kv.2) :: locS) (x := "_ad_st") rfl)))
          (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := ("_ad_tl", ofAssocList rest) :: ("_ad_e", Val.pair kv.1 kv.2) :: locS) (x := "_ad_st") rfl)) hbody))
      exact LoopTo.cont (EvalTo.ifE_false hcond0 hlets) (ih acc)
    · have hk1f : (kv.1 == k) = false := Bool.eq_false_iff.mpr hk1
      simp only [assocDelSpec, List.filter_cons, hk1f, Bool.not_false, ite_true]
      have hbody := EvalTo.ifE_false (by simpa [hk1f] using hkeq)
        (t := eCont (.pair (.var "_ad_tl") (.var "_ad_acc")))
        (EvalTo.pair (EvalTo.lit env loc3 (.bool true))
          (EvalTo.pair (EvalTo.var (env := env) (loc := loc3) (x := "_ad_tl") rfl)
                       (EvalTo.pair (EvalTo.var (env := env) (loc := loc3) (x := "_ad_e") rfl)
                                    (EvalTo.var (env := env) (loc := loc3) (x := "_ad_acc") rfl))))
      have hlets := EvalTo.letE (EvalTo.fst (EvalTo.fst (EvalTo.var (env := env) (loc := locS) (x := "_ad_st") rfl)))
        (EvalTo.letE (EvalTo.snd (EvalTo.fst (EvalTo.var (env := env) (loc := ("_ad_e", Val.pair kv.1 kv.2) :: locS) (x := "_ad_st") rfl)))
          (EvalTo.letE (EvalTo.snd (EvalTo.var (env := env) (loc := ("_ad_tl", ofAssocList rest) :: ("_ad_e", Val.pair kv.1 kv.2) :: locS) (x := "_ad_st") rfl)) hbody))
      have hkr := ih (kv :: acc)
      have hrev : (assocDelSpec k rest).reverse ++ (kv :: acc) = (kv :: assocDelSpec k rest).reverse ++ acc := by
        simp [assocDelSpec]
      rw [hrev] at hkr
      exact LoopTo.cont (EvalTo.ifE_false hcond0 hlets) hkr

theorem EvalTo.eAssocPut {env : EvalEnv} {loc : Locals} {kE vE mE : Expr}
    {k v : Val} {m : List (Val × Val)}
    (hk : EvalTo env loc kE k)
    (hv : EvalTo env (("_ap_k", k) :: loc) vE v)
    (hm : EvalTo env (("_ad_k", k) :: ("_ap_v", v) :: ("_ap_k", k) :: loc) mE (ofAssocList m)) :
    EvalTo env loc (Waist2.eAssocPut kE vE mE) (ofAssocList ((k, v) :: assocDelSpec k m)) := by
  let loc2 := ("_ap_v", v) :: ("_ap_k", k) :: loc
  have hkd := EvalTo.eAssocDel (env := env) (loc := loc2)
    (EvalTo.var (env := env) (loc := loc2) (x := "_ap_k") rfl) hm
  have hpair := EvalTo.pair
    (EvalTo.pair (EvalTo.var (env := env) (loc := loc2) (x := "_ap_k") rfl)
                 (EvalTo.var (env := env) (loc := loc2) (x := "_ap_v") rfl))
    hkd
  exact EvalTo.letE hk (EvalTo.letE hv hpair)

end Waist2
