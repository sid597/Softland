/-
  SoftlandWaist.Waist1.Eval
  -------------------------
  The exact 15-node tagged tree AST, typed primitive table, O(AST) static verifier,
  and deterministic step-fuel & byte-budget metered evaluator for Softland Waist 1.

  Key proved guarantees:
  1. Total deterministic termination under `(fuel, byteBudget)` (Never 5) — zero `partial`.
  2. Budget bounds: `fuelUsed ≤ fuelLimit` and `bytesUsed ≤ byteLimit` on every evaluation.
  3. Mode-scoped primitive capability soundness: `EvalMode.validator` and `EvalMode.fold`
     are semantically non-interfering with `ctx.otherLanes` (Never 2 by construction), and
     all pure modes block `.externalEgress` (Never 6 boundary).
  4. AST-cost equivalence lemma: any compiled backend (e.g. JVM bytecode for hot digests)
     emitting exact AST step/byte charges produces identical `(outcome, fuelUsed, bytesUsed)`
     for every budget, plus a concrete counterexample showing why naive cost models diverge.
-/

import SoftlandWaist.Waist1.Types

namespace SoftlandWaist.Waist1

/-! ## §1. Exact 15-Node Tagged Tree AST -/

/-- Exact 15-node tagged tree AST stored in Waist 1:
    `:lit`, `:var` (de Bruijn), `:let`, `:if`, `:case`, `:fn`, `:call`,
    `:loop`, `:recur`, `:vec`, `:map`, `:set`, `:fold` (canonical order), `:prim`, `:fail`. -/
inductive Expr where
  | lit    (v : Val)
  | var    (idx : Nat)
  | letE   (val : Expr) (body : Expr)
  | ifE    (cond : Expr) (thenBr : Expr) (elseBr : Expr)
  | caseE  (scrut : Expr) (branches : List (Val × Expr)) (defaultBr : Expr)
  | fnE    (arity : Nat) (body : Expr)
  | callE  (fnExpr : Expr) (args : List Expr)
  | loopE  (inits : List Expr) (body : Expr)
  | recurE (args : List Expr)
  | vecE   (elems : List Expr)
  | mapE   (entries : List (Expr × Expr))
  | setE   (elems : List Expr)
  | foldE  (init : Expr) (fnExpr : Expr) (coll : Expr)
  | primE  (p : PrimId) (args : List Expr)
  | failE  (msg : Expr)
deriving Repr, Inhabited

/-- Runtime values: either canonical serializable `Val` data or a lexical closure. -/
inductive RVal where
  | data    (v : Val)
  | closure (arity : Nat) (body : Expr) (capturedEnv : List RVal)
deriving Repr, Inhabited

def RVal.toVal? : RVal → Option Val
  | .data v => some v
  | .closure _ _ _ => none

def RVal.isTruthy : RVal → Bool
  | .data .nil          => false
  | .data (.bool false) => false
  | _                   => true

/-! ## §2. Typed Primitive Table & Mode-Scoped Capabilities -/

/-- Evaluation context provided to primitives.
    `otherLanes` is ONLY accessible to primitives with capability `.crossLaneRead`,
    which are statically and dynamically forbidden in `EvalMode.validator` and `EvalMode.fold`. -/
structure PrimContext where
  ownLane    : LaneId
  ownState   : Val
  otherLanes : LaneId → Option Val
  catalog    : List (String × String)

/-- Two contexts agree on everything observable without cross-lane reads. -/
def PrimContext.ownEq (c1 c2 : PrimContext) : Prop :=
  c1.ownLane = c2.ownLane ∧ c1.ownState = c2.ownState ∧ c1.catalog = c2.catalog

/-- Specification of one Waist-1 core primitive. -/
structure PrimSpec where
  id         : PrimId
  paramTypes : List ValType
  returnType : ValType
  capability : PrimCapability
  stepCost   : Nat
  eval       : PrimContext → List Val → Except String Val

/-- Open primitive table (extensible across Waist-1 editions without breaking old verdicts). -/
structure PrimTable where
  specs : List PrimSpec

def PrimTable.lookup (t : PrimTable) (pid : PrimId) : Option PrimSpec :=
  t.specs.find? (fun s => s.id == pid)

/-- Well-formedness contract on any Waist-1 primitive table:
    1. Every primitive charges at least 1 step (`stepCost ≥ 1`).
    2. Every primitive NOT tagged `.crossLaneRead` is independent of `ctx.otherLanes`. -/
def PrimTableWF (t : PrimTable) : Prop :=
  ∀ s ∈ t.specs,
    s.stepCost ≥ 1 ∧
    (s.capability ≠ .crossLaneRead →
      ∀ c1 c2 args, PrimContext.ownEq c1 c2 → s.eval c1 args = s.eval c2 args)

theorem PrimTable.lookup_mem {t : PrimTable} {pid : PrimId} {s : PrimSpec}
    (h : t.lookup pid = some s) : s ∈ t.specs := by
  unfold PrimTable.lookup at h
  exact List.mem_of_find?_eq_some h

/-! ## §3. O(AST) Gate Static Verifier -/

mutual
/-- O(AST) static verifier checking:
    - AST depth ≤ `maxDepth`
    - All `:var` de Bruijn indices are in bounds (`idx < envDepth`)
    - All `:prim` ids exist in `table` AND are permitted by `mode`
    - All `:recur` nodes appear strictly in tail position with exact enclosing `:loop` arity. -/
def verifyAst (table : PrimTable) (mode : EvalMode)
    (maxDepth envDepth : Nat) (loopArity : Option Nat) (inTail : Bool) : Expr → Bool
  | .lit _ => maxDepth > 0
  | .var idx => maxDepth > 0 && idx < envDepth
  | .letE val body =>
      match maxDepth with
      | 0 => false
      | d + 1 =>
          verifyAst table mode d envDepth none false val &&
          verifyAst table mode d (envDepth + 1) loopArity inTail body
  | .ifE c t e =>
      match maxDepth with
      | 0 => false
      | d + 1 =>
          verifyAst table mode d envDepth none false c &&
          verifyAst table mode d envDepth loopArity inTail t &&
          verifyAst table mode d envDepth loopArity inTail e
  | .caseE s brs defBr =>
      match maxDepth with
      | 0 => false
      | d + 1 =>
          verifyAst table mode d envDepth none false s &&
          verifyBranches table mode d envDepth loopArity inTail brs &&
          verifyAst table mode d envDepth loopArity inTail defBr
  | .fnE arity body =>
      match maxDepth with
      | 0 => false
      | d + 1 =>
          verifyAst table mode d (envDepth + arity) none false body
  | .callE f args =>
      match maxDepth with
      | 0 => false
      | d + 1 =>
          verifyAst table mode d envDepth none false f &&
          verifyExprList table mode d envDepth args
  | .loopE inits body =>
      match maxDepth with
      | 0 => false
      | d + 1 =>
          verifyExprList table mode d envDepth inits &&
          verifyAst table mode d (envDepth + inits.length) (some inits.length) true body
  | .recurE args =>
      match maxDepth, loopArity with
      | d + 1, some ar =>
          inTail && (args.length == ar) && verifyExprList table mode d envDepth args
      | _, _ => false
  | .vecE elems =>
      match maxDepth with
      | 0 => false
      | d + 1 => verifyExprList table mode d envDepth elems
  | .mapE entries =>
      match maxDepth with
      | 0 => false
      | d + 1 => verifyExprPairs table mode d envDepth entries
  | .setE elems =>
      match maxDepth with
      | 0 => false
      | d + 1 => verifyExprList table mode d envDepth elems
  | .foldE init fnE coll =>
      match maxDepth with
      | 0 => false
      | d + 1 =>
          verifyAst table mode d envDepth none false init &&
          verifyAst table mode d envDepth none false fnE &&
          verifyAst table mode d envDepth none false coll
  | .primE pid args =>
      match maxDepth, table.lookup pid with
      | d + 1, some spec =>
          modeAllows mode spec.capability &&
          (args.length == spec.paramTypes.length) &&
          verifyExprList table mode d envDepth args
      | _, _ => false
  | .failE msg =>
      match maxDepth with
      | 0 => false
      | d + 1 => verifyAst table mode d envDepth none false msg

def verifyExprList (table : PrimTable) (mode : EvalMode) (d envDepth : Nat) : List Expr → Bool
  | [] => true
  | e :: es => verifyAst table mode d envDepth none false e && verifyExprList table mode d envDepth es

def verifyExprPairs (table : PrimTable) (mode : EvalMode) (d envDepth : Nat) : List (Expr × Expr) → Bool
  | [] => true
  | (k, v) :: rest =>
      verifyAst table mode d envDepth none false k &&
      verifyAst table mode d envDepth none false v &&
      verifyExprPairs table mode d envDepth rest

def verifyBranches (table : PrimTable) (mode : EvalMode)
    (d envDepth : Nat) (loopArity : Option Nat) (inTail : Bool) : List (Val × Expr) → Bool
  | [] => true
  | (_, br) :: rest =>
      verifyAst table mode d envDepth loopArity inTail br &&
      verifyBranches table mode d envDepth loopArity inTail rest
end

/-! ## §4. Deterministic Fuel & Byte-Budget Metered Evaluator (Zero `partial`) -/

/-- Outcome of evaluating a Waist-1 AST node. -/
inductive EvalOutcome where
  | ok               (v : RVal)
  | recurSignal      (args : List RVal)
  | fail             (msg : Val)
  | outOfFuel
  | outOfBytes
  | typeError        (msg : String)
  | capabilityDenied (p : PrimId) (m : EvalMode)
  | unknownPrim      (p : PrimId)
  | unboundVar       (idx : Nat)
  | badRecur
deriving Repr, Inhabited

/-- Exact metered evaluation result tracking outcome, steps consumed, and bytes allocated. -/
structure EvalRes where
  outcome   : EvalOutcome
  fuelUsed  : Nat
  bytesUsed : Nat
deriving Repr, Inhabited

/-- Helper outcome for evaluating an expression list. -/
inductive ListEvalOutcome where
  | ok    (vals : List RVal)
  | abort (o : EvalOutcome)
deriving Repr

structure ListEvalRes where
  outcome   : ListEvalOutcome
  fuelUsed  : Nat
  bytesUsed : Nat
deriving Repr

/-- Helper outcome for evaluating map key/value pairs. -/
inductive PairEvalOutcome where
  | ok    (pairs : List (Val × Val))
  | abort (o : EvalOutcome)
deriving Repr

structure PairEvalRes where
  outcome   : PairEvalOutcome
  fuelUsed  : Nat
  bytesUsed : Nat
deriving Repr

/-- Extract list of canonical `Val`s from `List RVal`, rejecting closures inside collections. -/
def extractDataVals : List RVal → Option (List Val)
  | [] => some []
  | .data v :: rest =>
      match extractDataVals rest with
      | some vs => some (v :: vs)
      | none => none
  | .closure _ _ _ :: _ => none

/-- Match a scrutinee value against `:case` branches using canonical `Val` equality. -/
def matchCaseBranch (scrut : Val) : List (Val × Expr) → Option Expr
  | [] => none
  | (pat, br) :: rest => if scrut = pat then some br else matchCaseBranch scrut rest

/-- Canonical element list for `:fold` over `:vec`, `:map` (as `[k, v]` pairs in canonical key order),
    or `:set` (in canonical total order). -/
def foldElements? : Val → Option (List Val)
  | .vec xs  => some xs
  | .set xs  => some (Val.canonicalSet xs)
  | .map kvs => some ((Val.canonicalMap kvs).map (fun (k, v) => Val.vec [k, v]))
  | _        => none

/-- Charge an allocation of `sz` bytes against `bytesLeft` (returning `.outOfBytes` if exceeded). -/
def chargeBytes (bytesLeft : Nat) (fuelUsed bytesUsedSoFar sz : Nat) (v : Val) : EvalRes :=
  if bytesUsedSoFar + sz ≤ bytesLeft then
    { outcome := .ok (.data v), fuelUsed := fuelUsed, bytesUsed := bytesUsedSoFar + sz }
  else
    { outcome := .outOfBytes, fuelUsed := fuelUsed, bytesUsed := bytesUsedSoFar }

private theorem lex_sub_lt {f d m1 m2 : Nat} (hm : m1 < m2) :
    Prod.Lex (· < ·) (· < ·) (f - d, m1) (f, m2) := by
  by_cases h : f - d < f
  · exact Prod.Lex.left _ _ h
  · have heq : f - d = f := by omega
    rw [heq]
    exact Prod.Lex.right _ hm

private theorem lex_sub2_lt {f d1 d2 m1 m2 : Nat} (hm : m1 < m2) :
    Prod.Lex (· < ·) (· < ·) (f - d1 - d2, m1) (f, m2) := by
  by_cases h : f - d1 - d2 < f
  · exact Prod.Lex.left _ _ h
  · have heq : f - d1 - d2 = f := by omega
    rw [heq]
    exact Prod.Lex.right _ hm

mutual
/-- Total, deterministic, step-fuel and byte-budget metered evaluator for the 15-node AST.
    Terminates well-foundedly on `(fuel, secondaryMeasure)` with zero `partial`. -/
def evalExpr (table : PrimTable) (mode : EvalMode) (ctx : PrimContext)
    (fuel bytesLeft : Nat) (env : List RVal) (e : Expr) : EvalRes :=
  match fuel with
  | 0 => { outcome := .outOfFuel, fuelUsed := 0, bytesUsed := 0 }
  | f' + 1 =>
      match e with
      | .lit v =>
          chargeBytes bytesLeft 1 0 (Val.byteSize v) v
      | .var idx =>
          match env[idx]? with
          | some rv => { outcome := .ok rv, fuelUsed := 1, bytesUsed := 0 }
          | none    => { outcome := .unboundVar idx, fuelUsed := 1, bytesUsed := 0 }
      | .letE valExpr body =>
          let r1 := evalExpr table mode ctx f' bytesLeft env valExpr
          match r1.outcome with
          | .ok rv =>
              let r2 := evalExpr table mode ctx (f' - r1.fuelUsed) (bytesLeft - r1.bytesUsed) (rv :: env) body
              { outcome := r2.outcome, fuelUsed := 1 + r1.fuelUsed + r2.fuelUsed,
                bytesUsed := r1.bytesUsed + r2.bytesUsed }
          | other =>
              { outcome := other, fuelUsed := 1 + r1.fuelUsed, bytesUsed := r1.bytesUsed }
      | .ifE cond thenBr elseBr =>
          let rc := evalExpr table mode ctx f' bytesLeft env cond
          match rc.outcome with
          | .ok rv =>
              let br := if rv.isTruthy then thenBr else elseBr
              let rb := evalExpr table mode ctx (f' - rc.fuelUsed) (bytesLeft - rc.bytesUsed) env br
              { outcome := rb.outcome, fuelUsed := 1 + rc.fuelUsed + rb.fuelUsed,
                bytesUsed := rc.bytesUsed + rb.bytesUsed }
          | other =>
              { outcome := other, fuelUsed := 1 + rc.fuelUsed, bytesUsed := rc.bytesUsed }
      | .caseE scrut branches defaultBr =>
          let rs := evalExpr table mode ctx f' bytesLeft env scrut
          match rs.outcome with
          | .ok (.data sv) =>
              let br := match matchCaseBranch sv branches with
                        | some b => b
                        | none   => defaultBr
              let rb := evalExpr table mode ctx (f' - rs.fuelUsed) (bytesLeft - rs.bytesUsed) env br
              { outcome := rb.outcome, fuelUsed := 1 + rs.fuelUsed + rb.fuelUsed,
                bytesUsed := rs.bytesUsed + rb.bytesUsed }
          | .ok (.closure _ _ _) =>
              { outcome := .typeError "case scrutinee must be data Val",
                fuelUsed := 1 + rs.fuelUsed, bytesUsed := rs.bytesUsed }
          | other =>
              { outcome := other, fuelUsed := 1 + rs.fuelUsed, bytesUsed := rs.bytesUsed }
      | .fnE arity body =>
          if 1 ≤ bytesLeft then
            { outcome := .ok (.closure arity body env), fuelUsed := 1, bytesUsed := 1 }
          else
            { outcome := .outOfBytes, fuelUsed := 1, bytesUsed := 0 }
      | .callE fnExpr args =>
          let rf := evalExpr table mode ctx f' bytesLeft env fnExpr
          match rf.outcome with
          | .ok (.closure arity body capEnv) =>
              let ra := evalList table mode ctx (f' - rf.fuelUsed) (bytesLeft - rf.bytesUsed) env args
              match ra.outcome with
              | .ok argVals =>
                  if argVals.length == arity then
                    let fRem := f' - rf.fuelUsed - ra.fuelUsed
                    let bRem := bytesLeft - rf.bytesUsed - ra.bytesUsed
                    let rb := evalExpr table mode ctx fRem bRem (argVals.reverse ++ capEnv) body
                    { outcome := rb.outcome,
                      fuelUsed := 1 + rf.fuelUsed + ra.fuelUsed + rb.fuelUsed,
                      bytesUsed := rf.bytesUsed + ra.bytesUsed + rb.bytesUsed }
                  else
                    { outcome := .typeError "call arity mismatch",
                      fuelUsed := 1 + rf.fuelUsed + ra.fuelUsed,
                      bytesUsed := rf.bytesUsed + ra.bytesUsed }
              | .abort o =>
                  { outcome := o, fuelUsed := 1 + rf.fuelUsed + ra.fuelUsed,
                    bytesUsed := rf.bytesUsed + ra.bytesUsed }
          | .ok (.data _) =>
              { outcome := .typeError "call target is not a function",
                fuelUsed := 1 + rf.fuelUsed, bytesUsed := rf.bytesUsed }
          | other =>
              { outcome := other, fuelUsed := 1 + rf.fuelUsed, bytesUsed := rf.bytesUsed }
      | .loopE inits body =>
          let ri := evalList table mode ctx f' bytesLeft env inits
          match ri.outcome with
          | .ok initVals =>
              let rl := evalLoop table mode ctx (f' - ri.fuelUsed) (bytesLeft - ri.bytesUsed)
                          env initVals.length (initVals.reverse ++ env) body
              { outcome := rl.outcome,
                fuelUsed := 1 + ri.fuelUsed + rl.fuelUsed,
                bytesUsed := ri.bytesUsed + rl.bytesUsed }
          | .abort o =>
              { outcome := o, fuelUsed := 1 + ri.fuelUsed, bytesUsed := ri.bytesUsed }
      | .recurE args =>
          let ra := evalList table mode ctx f' bytesLeft env args
          match ra.outcome with
          | .ok argVals =>
              { outcome := .recurSignal argVals, fuelUsed := 1 + ra.fuelUsed, bytesUsed := ra.bytesUsed }
          | .abort o =>
              { outcome := o, fuelUsed := 1 + ra.fuelUsed, bytesUsed := ra.bytesUsed }
      | .vecE elems =>
          let re := evalList table mode ctx f' bytesLeft env elems
          match re.outcome with
          | .ok rvals =>
              match extractDataVals rvals with
              | some vs =>
                  let v := Val.vec vs
                  chargeBytes bytesLeft (1 + re.fuelUsed) re.bytesUsed (Val.byteSize v) v
              | none =>
                  { outcome := .typeError "vec cannot contain closures",
                    fuelUsed := 1 + re.fuelUsed, bytesUsed := re.bytesUsed }
          | .abort o =>
              { outcome := o, fuelUsed := 1 + re.fuelUsed, bytesUsed := re.bytesUsed }
      | .mapE entries =>
          let rp := evalPairs table mode ctx f' bytesLeft env entries
          match rp.outcome with
          | .ok kvs =>
              let v := Val.map (Val.canonicalMap kvs)
              chargeBytes bytesLeft (1 + rp.fuelUsed) rp.bytesUsed (Val.byteSize v) v
          | .abort o =>
              { outcome := o, fuelUsed := 1 + rp.fuelUsed, bytesUsed := rp.bytesUsed }
      | .setE elems =>
          let re := evalList table mode ctx f' bytesLeft env elems
          match re.outcome with
          | .ok rvals =>
              match extractDataVals rvals with
              | some vs =>
                  let v := Val.set (Val.canonicalSet vs)
                  chargeBytes bytesLeft (1 + re.fuelUsed) re.bytesUsed (Val.byteSize v) v
              | none =>
                  { outcome := .typeError "set cannot contain closures",
                    fuelUsed := 1 + re.fuelUsed, bytesUsed := re.bytesUsed }
          | .abort o =>
              { outcome := o, fuelUsed := 1 + re.fuelUsed, bytesUsed := re.bytesUsed }
      | .foldE initExpr fnExpr collExpr =>
          let ri := evalExpr table mode ctx f' bytesLeft env initExpr
          match ri.outcome with
          | .ok initVal =>
              let rf := evalExpr table mode ctx (f' - ri.fuelUsed) (bytesLeft - ri.bytesUsed) env fnExpr
              match rf.outcome with
              | .ok (.closure 2 fnBody capEnv) =>
                  let rc := evalExpr table mode ctx (f' - ri.fuelUsed - rf.fuelUsed)
                              (bytesLeft - ri.bytesUsed - rf.bytesUsed) env collExpr
                  match rc.outcome with
                  | .ok (.data collVal) =>
                      match foldElements? collVal with
                      | some elems =>
                          let fRem := f' - ri.fuelUsed - rf.fuelUsed - rc.fuelUsed
                          let bRem := bytesLeft - ri.bytesUsed - rf.bytesUsed - rc.bytesUsed
                          let rfold := evalFold table mode ctx fRem bRem capEnv fnBody initVal elems
                          { outcome := rfold.outcome,
                            fuelUsed := 1 + ri.fuelUsed + rf.fuelUsed + rc.fuelUsed + rfold.fuelUsed,
                            bytesUsed := ri.bytesUsed + rf.bytesUsed + rc.bytesUsed + rfold.bytesUsed }
                      | none =>
                          { outcome := .typeError "fold requires vec, map, or set",
                            fuelUsed := 1 + ri.fuelUsed + rf.fuelUsed + rc.fuelUsed,
                            bytesUsed := ri.bytesUsed + rf.bytesUsed + rc.bytesUsed }
                  | .ok (.closure _ _ _) =>
                      { outcome := .typeError "fold collection must be data Val",
                        fuelUsed := 1 + ri.fuelUsed + rf.fuelUsed + rc.fuelUsed,
                        bytesUsed := ri.bytesUsed + rf.bytesUsed + rc.bytesUsed }
                  | other =>
                      { outcome := other,
                        fuelUsed := 1 + ri.fuelUsed + rf.fuelUsed + rc.fuelUsed,
                        bytesUsed := ri.bytesUsed + rf.bytesUsed + rc.bytesUsed }
              | .ok _ =>
                  { outcome := .typeError "fold reducer must be 2-arg function",
                    fuelUsed := 1 + ri.fuelUsed + rf.fuelUsed,
                    bytesUsed := ri.bytesUsed + rf.bytesUsed }
              | other =>
                  { outcome := other, fuelUsed := 1 + ri.fuelUsed + rf.fuelUsed,
                    bytesUsed := ri.bytesUsed + rf.bytesUsed }
          | other =>
              { outcome := other, fuelUsed := 1 + ri.fuelUsed, bytesUsed := ri.bytesUsed }
      | .primE pid args =>
          match table.lookup pid with
          | none =>
              { outcome := .unknownPrim pid, fuelUsed := 1, bytesUsed := 0 }
          | some spec =>
              if !modeAllows mode spec.capability then
                { outcome := .capabilityDenied pid mode, fuelUsed := 1, bytesUsed := 0 }
              else
                let ra := evalList table mode ctx f' bytesLeft env args
                match ra.outcome with
                | .ok rvals =>
                    if ra.fuelUsed + spec.stepCost > f' then
                      { outcome := .outOfFuel, fuelUsed := 1 + ra.fuelUsed, bytesUsed := ra.bytesUsed }
                    else
                      match extractDataVals rvals with
                      | some vs =>
                          match spec.eval ctx vs with
                          | .ok outV =>
                              chargeBytes bytesLeft (1 + ra.fuelUsed + spec.stepCost)
                                ra.bytesUsed (Val.byteSize outV) outV
                          | .error errMsg =>
                              { outcome := .typeError errMsg,
                                fuelUsed := 1 + ra.fuelUsed + spec.stepCost,
                                bytesUsed := ra.bytesUsed }
                      | none =>
                          { outcome := .typeError "prim arguments must be data Vals",
                            fuelUsed := 1 + ra.fuelUsed, bytesUsed := ra.bytesUsed }
                | .abort o =>
                    { outcome := o, fuelUsed := 1 + ra.fuelUsed, bytesUsed := ra.bytesUsed }
      | .failE msgExpr =>
          let rm := evalExpr table mode ctx f' bytesLeft env msgExpr
          match rm.outcome with
          | .ok (.data v) =>
              { outcome := .fail v, fuelUsed := 1 + rm.fuelUsed, bytesUsed := rm.bytesUsed }
          | .ok (.closure _ _ _) =>
              { outcome := .fail (.str "closure"), fuelUsed := 1 + rm.fuelUsed, bytesUsed := rm.bytesUsed }
          | other =>
              { outcome := other, fuelUsed := 1 + rm.fuelUsed, bytesUsed := rm.bytesUsed }
termination_by (fuel, 0)
decreasing_by all_goals (simp_wf; exact Prod.Lex.left _ _ (by omega))

def evalList (table : PrimTable) (mode : EvalMode) (ctx : PrimContext)
    (fuel bytesLeft : Nat) (env : List RVal) (es : List Expr) : ListEvalRes :=
  match es with
  | [] => { outcome := .ok [], fuelUsed := 0, bytesUsed := 0 }
  | e :: rest =>
      let r1 := evalExpr table mode ctx fuel bytesLeft env e
      match r1.outcome with
      | .ok rv =>
          let r2 := evalList table mode ctx (fuel - r1.fuelUsed) (bytesLeft - r1.bytesUsed) env rest
          match r2.outcome with
          | .ok rvs =>
              { outcome := .ok (rv :: rvs),
                fuelUsed := r1.fuelUsed + r2.fuelUsed,
                bytesUsed := r1.bytesUsed + r2.bytesUsed }
          | .abort o =>
              { outcome := .abort o,
                fuelUsed := r1.fuelUsed + r2.fuelUsed,
                bytesUsed := r1.bytesUsed + r2.bytesUsed }
      | other =>
          { outcome := .abort other, fuelUsed := r1.fuelUsed, bytesUsed := r1.bytesUsed }
termination_by (fuel, es.length + 1)
decreasing_by
  · simp_wf; exact Prod.Lex.right _ (by omega)
  · simp_wf; exact lex_sub_lt (by omega)

def evalPairs (table : PrimTable) (mode : EvalMode) (ctx : PrimContext)
    (fuel bytesLeft : Nat) (env : List RVal) (ps : List (Expr × Expr)) : PairEvalRes :=
  match ps with
  | [] => { outcome := .ok [], fuelUsed := 0, bytesUsed := 0 }
  | (ke, ve) :: rest =>
      let rk := evalExpr table mode ctx fuel bytesLeft env ke
      match rk.outcome with
      | .ok (.data kv) =>
          let rv := evalExpr table mode ctx (fuel - rk.fuelUsed) (bytesLeft - rk.bytesUsed) env ve
          match rv.outcome with
          | .ok (.data vv) =>
              let rr := evalPairs table mode ctx (fuel - rk.fuelUsed - rv.fuelUsed)
                          (bytesLeft - rk.bytesUsed - rv.bytesUsed) env rest
              match rr.outcome with
              | .ok ps' =>
                  { outcome := .ok ((kv, vv) :: ps'),
                    fuelUsed := rk.fuelUsed + rv.fuelUsed + rr.fuelUsed,
                    bytesUsed := rk.bytesUsed + rv.bytesUsed + rr.bytesUsed }
              | .abort o =>
                  { outcome := .abort o,
                    fuelUsed := rk.fuelUsed + rv.fuelUsed + rr.fuelUsed,
                    bytesUsed := rk.bytesUsed + rv.bytesUsed + rr.bytesUsed }
          | .ok (.closure _ _ _) =>
              { outcome := .abort (.typeError "map value cannot be closure"),
                fuelUsed := rk.fuelUsed + rv.fuelUsed,
                bytesUsed := rk.bytesUsed + rv.bytesUsed }
          | other =>
              { outcome := .abort other,
                fuelUsed := rk.fuelUsed + rv.fuelUsed,
                bytesUsed := rk.bytesUsed + rv.bytesUsed }
      | .ok (.closure _ _ _) =>
          { outcome := .abort (.typeError "map key cannot be closure"),
            fuelUsed := rk.fuelUsed, bytesUsed := rk.bytesUsed }
      | other =>
          { outcome := .abort other, fuelUsed := rk.fuelUsed, bytesUsed := rk.bytesUsed }
termination_by (fuel, ps.length + 1)
decreasing_by
  · simp_wf; exact Prod.Lex.right _ (by omega)
  · simp_wf; exact lex_sub_lt (by omega)
  · simp_wf; exact lex_sub2_lt (by omega)

def evalLoop (table : PrimTable) (mode : EvalMode) (ctx : PrimContext)
    (fuel bytesLeft : Nat) (baseEnv : List RVal) (arity : Nat)
    (curEnv : List RVal) (body : Expr) : EvalRes :=
  match fuel with
  | 0 => { outcome := .outOfFuel, fuelUsed := 0, bytesUsed := 0 }
  | f' + 1 =>
      let rb := evalExpr table mode ctx f' bytesLeft curEnv body
      match rb.outcome with
      | .recurSignal nextArgs =>
          if nextArgs.length == arity then
            let rl := evalLoop table mode ctx (f' - rb.fuelUsed) (bytesLeft - rb.bytesUsed)
                        baseEnv arity (nextArgs.reverse ++ baseEnv) body
            { outcome := rl.outcome,
              fuelUsed := 1 + rb.fuelUsed + rl.fuelUsed,
              bytesUsed := rb.bytesUsed + rl.bytesUsed }
          else
            { outcome := .badRecur, fuelUsed := 1 + rb.fuelUsed, bytesUsed := rb.bytesUsed }
      | other =>
          { outcome := other, fuelUsed := 1 + rb.fuelUsed, bytesUsed := rb.bytesUsed }
termination_by (fuel, 0)
decreasing_by all_goals (simp_wf; exact Prod.Lex.left _ _ (by omega))

def evalFold (table : PrimTable) (mode : EvalMode) (ctx : PrimContext)
    (fuel bytesLeft : Nat) (capEnv : List RVal) (fnBody : Expr)
    (acc : RVal) (xs : List Val) : EvalRes :=
  match xs with
  | [] => { outcome := .ok acc, fuelUsed := 0, bytesUsed := 0 }
  | x :: rest =>
      match fuel with
      | 0 => { outcome := .outOfFuel, fuelUsed := 0, bytesUsed := 0 }
      | f' + 1 =>
          let rstep := evalExpr table mode ctx f' bytesLeft (RVal.data x :: acc :: capEnv) fnBody
          match rstep.outcome with
          | .ok nextAcc =>
              let rrest := evalFold table mode ctx (f' - rstep.fuelUsed) (bytesLeft - rstep.bytesUsed)
                             capEnv fnBody nextAcc rest
              { outcome := rrest.outcome,
                fuelUsed := 1 + rstep.fuelUsed + rrest.fuelUsed,
                bytesUsed := rstep.bytesUsed + rrest.bytesUsed }
          | other =>
              { outcome := other, fuelUsed := 1 + rstep.fuelUsed, bytesUsed := rstep.bytesUsed }
termination_by (fuel, 0)
decreasing_by all_goals (simp_wf; exact Prod.Lex.left _ _ (by omega))
end

/-- Top-level evaluator rejecting any uncaught `.recurSignal` as `.badRecur`. -/
def evalTop (table : PrimTable) (mode : EvalMode) (ctx : PrimContext)
    (fuelLimit byteLimit : Nat) (env : List RVal) (e : Expr) : EvalRes :=
  let r := evalExpr table mode ctx fuelLimit byteLimit env e
  match r.outcome with
  | .recurSignal _ => { r with outcome := .badRecur }
  | _ => r

/-! ## §5. Budget Bounds & Deterministic Termination (Never 5) -/

theorem chargeBytes_bounds (bytesLeft fuelUsed bytesUsedSoFar sz : Nat) (v : Val)
    (hb : bytesUsedSoFar ≤ bytesLeft) :
    (chargeBytes bytesLeft fuelUsed bytesUsedSoFar sz v).fuelUsed = fuelUsed ∧
    (chargeBytes bytesLeft fuelUsed bytesUsedSoFar sz v).bytesUsed ≤ bytesLeft := by
  unfold chargeBytes
  split <;> simp <;> omega

/-- Simultaneous induction proving exact fuel and byte budget conservation for all 5 evaluator functions. -/
theorem eval_budgets_sound (table : PrimTable) (mode : EvalMode) (ctx : PrimContext) :
    ∀ (n : Nat),
      (∀ fuel bytesLeft env e, fuel ≤ n →
        (evalExpr table mode ctx fuel bytesLeft env e).fuelUsed ≤ fuel ∧
        (evalExpr table mode ctx fuel bytesLeft env e).bytesUsed ≤ bytesLeft) ∧
      (∀ fuel bytesLeft env es, fuel ≤ n →
        (evalList table mode ctx fuel bytesLeft env es).fuelUsed ≤ fuel ∧
        (evalList table mode ctx fuel bytesLeft env es).bytesUsed ≤ bytesLeft) ∧
      (∀ fuel bytesLeft env ps, fuel ≤ n →
        (evalPairs table mode ctx fuel bytesLeft env ps).fuelUsed ≤ fuel ∧
        (evalPairs table mode ctx fuel bytesLeft env ps).bytesUsed ≤ bytesLeft) ∧
      (∀ fuel bytesLeft baseEnv arity curEnv body, fuel ≤ n →
        (evalLoop table mode ctx fuel bytesLeft baseEnv arity curEnv body).fuelUsed ≤ fuel ∧
        (evalLoop table mode ctx fuel bytesLeft baseEnv arity curEnv body).bytesUsed ≤ bytesLeft) ∧
      (∀ fuel bytesLeft capEnv fnBody acc xs, fuel ≤ n →
        (evalFold table mode ctx fuel bytesLeft capEnv fnBody acc xs).fuelUsed ≤ fuel ∧
        (evalFold table mode ctx fuel bytesLeft capEnv fnBody acc xs).bytesUsed ≤ bytesLeft) := by
  intro n
  induction n with
  | zero =>
      have hExpr0 : ∀ fuel bytesLeft env e, fuel ≤ 0 →
          (evalExpr table mode ctx fuel bytesLeft env e).fuelUsed ≤ fuel ∧
          (evalExpr table mode ctx fuel bytesLeft env e).bytesUsed ≤ bytesLeft := by
        intro fuel bytesLeft env e hf
        have hfz : fuel = 0 := by omega
        subst hfz
        rw [evalExpr]; simp
      have hList0 : ∀ fuel bytesLeft env es, fuel ≤ 0 →
          (evalList table mode ctx fuel bytesLeft env es).fuelUsed ≤ fuel ∧
          (evalList table mode ctx fuel bytesLeft env es).bytesUsed ≤ bytesLeft := by
        intro fuel bytesLeft env es hf
        have hfz : fuel = 0 := by omega
        subst hfz
        cases es with
        | nil => rw [evalList]; simp
        | cons e rest =>
            rw [evalList]; simp only [evalExpr]; simp
      have hPairs0 : ∀ fuel bytesLeft env ps, fuel ≤ 0 →
          (evalPairs table mode ctx fuel bytesLeft env ps).fuelUsed ≤ fuel ∧
          (evalPairs table mode ctx fuel bytesLeft env ps).bytesUsed ≤ bytesLeft := by
        intro fuel bytesLeft env ps hf
        have hfz : fuel = 0 := by omega
        subst hfz
        cases ps with
        | nil => rw [evalPairs]; simp
        | cons p rest =>
            rcases p with ⟨ke, ve⟩
            rw [evalPairs]; simp only [evalExpr]; simp
      have hLoop0 : ∀ fuel bytesLeft baseEnv arity curEnv body, fuel ≤ 0 →
          (evalLoop table mode ctx fuel bytesLeft baseEnv arity curEnv body).fuelUsed ≤ fuel ∧
          (evalLoop table mode ctx fuel bytesLeft baseEnv arity curEnv body).bytesUsed ≤ bytesLeft := by
        intro fuel bytesLeft baseEnv arity curEnv body hf
        have hfz : fuel = 0 := by omega
        subst hfz
        rw [evalLoop]; simp
      have hFold0 : ∀ fuel bytesLeft capEnv fnBody acc xs, fuel ≤ 0 →
          (evalFold table mode ctx fuel bytesLeft capEnv fnBody acc xs).fuelUsed ≤ fuel ∧
          (evalFold table mode ctx fuel bytesLeft capEnv fnBody acc xs).bytesUsed ≤ bytesLeft := by
        intro fuel bytesLeft capEnv fnBody acc xs hf
        have hfz : fuel = 0 := by omega
        subst hfz
        cases xs with
        | nil => rw [evalFold]; simp
        | cons _ _ => rw [evalFold]; simp
      exact ⟨hExpr0, hList0, hPairs0, hLoop0, hFold0⟩
  | succ k ih =>
      rcases ih with ⟨ihExpr, ihList, ihPairs, ihLoop, ihFold⟩
      have hExpr : ∀ fuel bytesLeft env e, fuel ≤ k + 1 →
          (evalExpr table mode ctx fuel bytesLeft env e).fuelUsed ≤ fuel ∧
          (evalExpr table mode ctx fuel bytesLeft env e).bytesUsed ≤ bytesLeft := by
        intro fuel bytesLeft env e hf
        cases fuel with
        | zero => rw [evalExpr]; simp
        | succ f' =>
            have hf' : f' ≤ k := by omega
            cases e with
            | lit v =>
                rw [evalExpr]
                have hc := chargeBytes_bounds bytesLeft 1 0 (Val.byteSize v) v (Nat.zero_le _)
                omega
            | var idx =>
                rw [evalExpr]
                cases env[idx]? <;> simp <;> omega
            | letE valE bodyE =>
                rw [evalExpr]; dsimp only
                have h1 := ihExpr f' bytesLeft env valE hf'
                cases h1o : (evalExpr table mode ctx f' bytesLeft env valE).outcome with
                | ok rv =>
                    have h2 := ihExpr (f' - (evalExpr table mode ctx f' bytesLeft env valE).fuelUsed)
                                 (bytesLeft - (evalExpr table mode ctx f' bytesLeft env valE).bytesUsed)
                                 (rv :: env) bodyE (by omega)
                    simp; omega
                | _ => simp; omega
            | ifE c t el =>
                rw [evalExpr]; dsimp only
                have h1 := ihExpr f' bytesLeft env c hf'
                cases h1o : (evalExpr table mode ctx f' bytesLeft env c).outcome with
                | ok rv =>
                    have h2 := ihExpr (f' - (evalExpr table mode ctx f' bytesLeft env c).fuelUsed)
                                 (bytesLeft - (evalExpr table mode ctx f' bytesLeft env c).bytesUsed)
                                 env (if rv.isTruthy then t else el) (by omega)
                    simp; omega
                | _ => simp; omega
            | caseE sc brs defBr =>
                rw [evalExpr]; dsimp only
                have h1 := ihExpr f' bytesLeft env sc hf'
                cases h1o : (evalExpr table mode ctx f' bytesLeft env sc).outcome with
                | ok rv =>
                    cases rv with
                    | data sv =>
                        have h2 := ihExpr (f' - (evalExpr table mode ctx f' bytesLeft env sc).fuelUsed)
                                     (bytesLeft - (evalExpr table mode ctx f' bytesLeft env sc).bytesUsed)
                                     env (match matchCaseBranch sv brs with | some b => b | none => defBr)
                                     (by omega)
                        simp; omega
                    | closure _ _ _ => simp; omega
                | _ => simp; omega
            | fnE arity body =>
                rw [evalExpr]
                split <;> simp <;> omega
            | callE fE args =>
                rw [evalExpr]; dsimp only
                have h1 := ihExpr f' bytesLeft env fE hf'
                cases h1o : (evalExpr table mode ctx f' bytesLeft env fE).outcome with
                | ok rv =>
                    cases rv with
                    | data _ => simp; omega
                    | closure ar body capEnv =>
                        have h2 := ihList (f' - (evalExpr table mode ctx f' bytesLeft env fE).fuelUsed)
                                     (bytesLeft - (evalExpr table mode ctx f' bytesLeft env fE).bytesUsed)
                                     env args (by omega)
                        cases h2o : (evalList table mode ctx
                                       (f' - (evalExpr table mode ctx f' bytesLeft env fE).fuelUsed)
                                       (bytesLeft - (evalExpr table mode ctx f' bytesLeft env fE).bytesUsed)
                                       env args).outcome with
                        | ok argVals =>
                            dsimp only
                            split
                            · have h3 := ihExpr
                                (f' - (evalExpr table mode ctx f' bytesLeft env fE).fuelUsed -
                                  (evalList table mode ctx
                                    (f' - (evalExpr table mode ctx f' bytesLeft env fE).fuelUsed)
                                    (bytesLeft - (evalExpr table mode ctx f' bytesLeft env fE).bytesUsed)
                                    env args).fuelUsed)
                                (bytesLeft - (evalExpr table mode ctx f' bytesLeft env fE).bytesUsed -
                                  (evalList table mode ctx
                                    (f' - (evalExpr table mode ctx f' bytesLeft env fE).fuelUsed)
                                    (bytesLeft - (evalExpr table mode ctx f' bytesLeft env fE).bytesUsed)
                                    env args).bytesUsed)
                                (argVals.reverse ++ capEnv) body (by omega)
                              simp; omega
                            · simp; omega
                        | abort o => simp; omega
                | _ => simp; omega
            | loopE inits body =>
                rw [evalExpr]; dsimp only
                have h1 := ihList f' bytesLeft env inits hf'
                cases h1o : (evalList table mode ctx f' bytesLeft env inits).outcome with
                | ok initVals =>
                    have h2 := ihLoop (f' - (evalList table mode ctx f' bytesLeft env inits).fuelUsed)
                                 (bytesLeft - (evalList table mode ctx f' bytesLeft env inits).bytesUsed)
                                 env initVals.length (initVals.reverse ++ env) body (by omega)
                    simp; omega
                | abort o => simp; omega
            | recurE args =>
                rw [evalExpr]
                have h1 := ihList f' bytesLeft env args hf'
                cases (evalList table mode ctx f' bytesLeft env args).outcome <;> simp <;> omega
            | vecE elems =>
                rw [evalExpr]; dsimp only
                have h1 := ihList f' bytesLeft env elems hf'
                cases (evalList table mode ctx f' bytesLeft env elems).outcome with
                | ok rvals =>
                    dsimp only
                    cases extractDataVals rvals with
                    | some vs =>
                        dsimp only
                        have hc := chargeBytes_bounds bytesLeft
                          (1 + (evalList table mode ctx f' bytesLeft env elems).fuelUsed)
                          (evalList table mode ctx f' bytesLeft env elems).bytesUsed
                          (Val.byteSize (Val.vec vs)) (Val.vec vs) h1.2
                        omega
                    | none => simp; omega
                | abort o => simp; omega
            | mapE entries =>
                rw [evalExpr]; dsimp only
                have h1 := ihPairs f' bytesLeft env entries hf'
                cases (evalPairs table mode ctx f' bytesLeft env entries).outcome with
                | ok kvs =>
                    dsimp only
                    have hc := chargeBytes_bounds bytesLeft
                      (1 + (evalPairs table mode ctx f' bytesLeft env entries).fuelUsed)
                      (evalPairs table mode ctx f' bytesLeft env entries).bytesUsed
                      (Val.byteSize (Val.map (Val.canonicalMap kvs)))
                      (Val.map (Val.canonicalMap kvs)) h1.2
                    omega
                | abort o => simp; omega
            | setE elems =>
                rw [evalExpr]; dsimp only
                have h1 := ihList f' bytesLeft env elems hf'
                cases (evalList table mode ctx f' bytesLeft env elems).outcome with
                | ok rvals =>
                    dsimp only
                    cases extractDataVals rvals with
                    | some vs =>
                        dsimp only
                        have hc := chargeBytes_bounds bytesLeft
                          (1 + (evalList table mode ctx f' bytesLeft env elems).fuelUsed)
                          (evalList table mode ctx f' bytesLeft env elems).bytesUsed
                          (Val.byteSize (Val.set (Val.canonicalSet vs)))
                          (Val.set (Val.canonicalSet vs)) h1.2
                        omega
                    | none => simp; omega
                | abort o => simp; omega
            | foldE initE fnE collE =>
                rw [evalExpr]; dsimp only
                have h1 := ihExpr f' bytesLeft env initE hf'
                cases (evalExpr table mode ctx f' bytesLeft env initE).outcome with
                | ok initVal =>
                    have h2 := ihExpr (f' - (evalExpr table mode ctx f' bytesLeft env initE).fuelUsed)
                                 (bytesLeft - (evalExpr table mode ctx f' bytesLeft env initE).bytesUsed)
                                 env fnE (by omega)
                    cases (evalExpr table mode ctx
                             (f' - (evalExpr table mode ctx f' bytesLeft env initE).fuelUsed)
                             (bytesLeft - (evalExpr table mode ctx f' bytesLeft env initE).bytesUsed)
                             env fnE).outcome with
                    | ok rv =>
                        cases rv with
                        | data _ => simp; omega
                        | closure ar fnBody capEnv =>
                            cases ar with
                            | zero => simp; omega
                            | succ ar1 =>
                                cases ar1 with
                                | zero => simp; omega
                                | succ ar2 =>
                                    cases ar2 with
                                    | succ _ => simp; omega
                                    | zero =>
                                        dsimp only
                                        let r1 := evalExpr table mode ctx f' bytesLeft env initE
                                        let r2 := evalExpr table mode ctx (f' - r1.fuelUsed) (bytesLeft - r1.bytesUsed) env fnE
                                        have h3 := ihExpr (f' - r1.fuelUsed - r2.fuelUsed)
                                                     (bytesLeft - r1.bytesUsed - r2.bytesUsed) env collE (by omega)
                                        dsimp only [r1, r2] at h3
                                        cases (evalExpr table mode ctx (f' - r1.fuelUsed - r2.fuelUsed)
                                                 (bytesLeft - r1.bytesUsed - r2.bytesUsed) env collE).outcome with
                                        | ok rcv =>
                                            cases rcv with
                                            | closure _ _ _ => simp; omega
                                            | data collVal =>
                                                dsimp only
                                                cases foldElements? collVal with
                                                | none => simp; omega
                                                | some elems =>
                                                    let r3 := evalExpr table mode ctx (f' - r1.fuelUsed - r2.fuelUsed)
                                                                (bytesLeft - r1.bytesUsed - r2.bytesUsed) env collE
                                                    have h4 := ihFold (f' - r1.fuelUsed - r2.fuelUsed - r3.fuelUsed)
                                                                 (bytesLeft - r1.bytesUsed - r2.bytesUsed - r3.bytesUsed)
                                                                 capEnv fnBody initVal elems (by omega)
                                                    dsimp only [r1, r2, r3] at h4
                                                    simp; omega
                                        | _ => simp; omega
                    | _ => simp; omega
                | _ => simp; omega
            | primE pid args =>
                rw [evalExpr]; dsimp only
                cases table.lookup pid with
                | none => simp
                | some spec =>
                    dsimp only
                    split
                    · simp
                    · have h1 := ihList f' bytesLeft env args hf'
                      cases (evalList table mode ctx f' bytesLeft env args).outcome with
                      | abort o => simp; omega
                      | ok rvals =>
                          dsimp only
                          split
                          · simp; omega
                          · cases extractDataVals rvals with
                            | none => simp; omega
                            | some vs =>
                                dsimp only
                                cases spec.eval ctx vs with
                                | error _ => simp; omega
                                | ok outV =>
                                    dsimp only
                                    have hc := chargeBytes_bounds bytesLeft
                                      (1 + (evalList table mode ctx f' bytesLeft env args).fuelUsed + spec.stepCost)
                                      (evalList table mode ctx f' bytesLeft env args).bytesUsed
                                      (Val.byteSize outV) outV h1.2
                                    omega
            | failE msgE =>
                rw [evalExpr]
                have h1 := ihExpr f' bytesLeft env msgE hf'
                cases (evalExpr table mode ctx f' bytesLeft env msgE).outcome with
                | ok rv => cases rv <;> simp <;> omega
                | _ => simp; omega
      have hList : ∀ fuel bytesLeft env es, fuel ≤ k + 1 →
          (evalList table mode ctx fuel bytesLeft env es).fuelUsed ≤ fuel ∧
          (evalList table mode ctx fuel bytesLeft env es).bytesUsed ≤ bytesLeft := by
        intro fuel bytesLeft env es
        induction es generalizing fuel bytesLeft with
        | nil => intro _; rw [evalList]; simp
        | cons e rest ihEs =>
            intro hf
            rw [evalList]
            dsimp only
            have h1 := hExpr fuel bytesLeft env e hf
            cases (evalExpr table mode ctx fuel bytesLeft env e).outcome with
            | ok rv =>
                have h2 := ihEs (fuel - (evalExpr table mode ctx fuel bytesLeft env e).fuelUsed)
                             (bytesLeft - (evalExpr table mode ctx fuel bytesLeft env e).bytesUsed)
                             (by omega)
                cases (evalList table mode ctx
                         (fuel - (evalExpr table mode ctx fuel bytesLeft env e).fuelUsed)
                         (bytesLeft - (evalExpr table mode ctx fuel bytesLeft env e).bytesUsed)
                         env rest).outcome <;> simp <;> omega
            | _ => simp; omega
      have hPairs : ∀ fuel bytesLeft env ps, fuel ≤ k + 1 →
          (evalPairs table mode ctx fuel bytesLeft env ps).fuelUsed ≤ fuel ∧
          (evalPairs table mode ctx fuel bytesLeft env ps).bytesUsed ≤ bytesLeft := by
        intro fuel bytesLeft env ps
        induction ps generalizing fuel bytesLeft with
        | nil => intro _; rw [evalPairs]; simp
        | cons p rest ihPs =>
            rcases p with ⟨ke, ve⟩
            intro hf
            rw [evalPairs]
            dsimp only
            have h1 := hExpr fuel bytesLeft env ke hf
            cases (evalExpr table mode ctx fuel bytesLeft env ke).outcome with
            | ok rkv =>
                cases rkv with
                | closure _ _ _ => simp; omega
                | data kv =>
                    have h2 := hExpr (fuel - (evalExpr table mode ctx fuel bytesLeft env ke).fuelUsed)
                                 (bytesLeft - (evalExpr table mode ctx fuel bytesLeft env ke).bytesUsed)
                                 env ve (by omega)
                    let r1 := evalExpr table mode ctx fuel bytesLeft env ke
                    cases (evalExpr table mode ctx (fuel - r1.fuelUsed) (bytesLeft - r1.bytesUsed) env ve).outcome with
                    | ok rvv =>
                        cases rvv with
                        | closure _ _ _ => simp; omega
                        | data vv =>
                            let r2 := evalExpr table mode ctx (fuel - r1.fuelUsed) (bytesLeft - r1.bytesUsed) env ve
                            have h3 := ihPs (fuel - r1.fuelUsed - r2.fuelUsed)
                                         (bytesLeft - r1.bytesUsed - r2.bytesUsed) (by omega)
                            dsimp only [r1, r2] at h3
                            cases (evalPairs table mode ctx (fuel - r1.fuelUsed - r2.fuelUsed)
                                     (bytesLeft - r1.bytesUsed - r2.bytesUsed) env rest).outcome <;> simp <;> omega
                    | _ => simp; omega
            | _ => simp; omega
      have hLoop : ∀ fuel bytesLeft baseEnv arity curEnv body, fuel ≤ k + 1 →
          (evalLoop table mode ctx fuel bytesLeft baseEnv arity curEnv body).fuelUsed ≤ fuel ∧
          (evalLoop table mode ctx fuel bytesLeft baseEnv arity curEnv body).bytesUsed ≤ bytesLeft := by
        intro fuel bytesLeft baseEnv arity curEnv body hf
        cases fuel with
        | zero => rw [evalLoop]; simp
        | succ f' =>
            rw [evalLoop]; dsimp only
            have h1 := ihExpr f' bytesLeft curEnv body (by omega)
            cases (evalExpr table mode ctx f' bytesLeft curEnv body).outcome with
            | recurSignal nextArgs =>
                dsimp only
                split
                · have h2 := ihLoop (f' - (evalExpr table mode ctx f' bytesLeft curEnv body).fuelUsed)
                               (bytesLeft - (evalExpr table mode ctx f' bytesLeft curEnv body).bytesUsed)
                               baseEnv arity (nextArgs.reverse ++ baseEnv) body (by omega)
                  simp; omega
                · simp; omega
            | _ => simp; omega
      have hFold : ∀ fuel bytesLeft capEnv fnBody acc xs, fuel ≤ k + 1 →
          (evalFold table mode ctx fuel bytesLeft capEnv fnBody acc xs).fuelUsed ≤ fuel ∧
          (evalFold table mode ctx fuel bytesLeft capEnv fnBody acc xs).bytesUsed ≤ bytesLeft := by
        intro fuel bytesLeft capEnv fnBody acc xs hf
        cases xs with
        | nil => rw [evalFold]; simp
        | cons x rest =>
            cases fuel with
            | zero => rw [evalFold]; simp
            | succ f' =>
                rw [evalFold]; dsimp only
                have h1 := ihExpr f' bytesLeft (RVal.data x :: acc :: capEnv) fnBody (by omega)
                cases (evalExpr table mode ctx f' bytesLeft (RVal.data x :: acc :: capEnv) fnBody).outcome with
                | ok nextAcc =>
                    have h2 := ihFold (f' - (evalExpr table mode ctx f' bytesLeft (RVal.data x :: acc :: capEnv) fnBody).fuelUsed)
                                 (bytesLeft - (evalExpr table mode ctx f' bytesLeft (RVal.data x :: acc :: capEnv) fnBody).bytesUsed)
                                 capEnv fnBody nextAcc rest (by omega)
                    simp; omega
                | _ => simp; omega
      exact ⟨hExpr, hList, hPairs, hLoop, hFold⟩

/-- **Never 5 (Deterministic Total Termination & Exact Budget Soundness):**
    Every evaluation of any 15-node AST terminates deterministically with exact
    `fuelUsed ≤ fuelLimit` and `bytesUsed ≤ byteLimit`. -/
theorem evalTop_total_and_bounded (table : PrimTable) (mode : EvalMode) (ctx : PrimContext)
    (fuelLimit byteLimit : Nat) (env : List RVal) (e : Expr) :
    let res := evalTop table mode ctx fuelLimit byteLimit env e
    res.fuelUsed ≤ fuelLimit ∧ res.bytesUsed ≤ byteLimit := by
  have h := (eval_budgets_sound table mode ctx fuelLimit).1 fuelLimit byteLimit env e (Nat.le_refl _)
  unfold evalTop
  dsimp only
  cases (evalExpr table mode ctx fuelLimit byteLimit env e).outcome <;> exact h

/-- Concrete termination witness on an infinite `(loop [] (recur []))` AST. -/
theorem infinite_loop_terminates_outOfFuel (table : PrimTable) (mode : EvalMode)
    (ctx : PrimContext) (byteLimit : Nat) :
    let infLoop := Expr.loopE [] (.recurE [])
    ∀ fuelLimit, (evalTop table mode ctx fuelLimit byteLimit [] infLoop).outcome = .outOfFuel := by
  intro infLoop fuelLimit
  have hLoop : ∀ k, (evalLoop table mode ctx k byteLimit [] 0 [] (.recurE [])).outcome = .outOfFuel := by
    intro k
    induction k using Nat.strongRecOn with
    | ind k ih =>
        cases k with
        | zero => rw [evalLoop]
        | succ k' =>
            rw [evalLoop]
            cases k' with
            | zero =>
                rw [evalExpr]
            | succ k'' =>
                simp only [evalExpr, evalList, List.length_nil, beq_self_eq_true, ↓reduceIte,
                           List.reverse_nil, List.nil_append, Nat.add_zero]
                have hlt : k'' + 1 - 1 < k'' + 1 + 1 := by omega
                simpa using ih (k'' + 1 - 1) hlt
  cases fuelLimit with
  | zero => simp [evalTop, evalExpr]
  | succ f' =>
      simp only [evalTop, evalExpr, evalList, List.length_nil, List.reverse_nil,
                 List.nil_append, Nat.sub_zero, infLoop]
      rw [hLoop f']

/-! ## §6. Mode-Scoped Primitive Capability Soundness (Never 2 & Never 6 Boundary) -/

/-- Modes that strictly forbid `.crossLaneRead` (`validator` and `fold`). -/
def NoCrossLaneMode (m : EvalMode) : Prop :=
  modeAllows m .crossLaneRead = false

theorem validator_forbids_crossLane : NoCrossLaneMode .validator := rfl
theorem fold_forbids_crossLane      : NoCrossLaneMode .fold      := rfl

/-- Simultaneous non-interference proof: in any `NoCrossLaneMode` (`validator` or `fold`),
    every evaluation is completely invariant to arbitrary changes in `ctx.otherLanes`! -/
theorem eval_noCrossLane_noninterference
    (table : PrimTable) (hwf : PrimTableWF table)
    (mode : EvalMode) (hmode : NoCrossLaneMode mode)
    (c1 c2 : PrimContext) (heq : PrimContext.ownEq c1 c2) :
    ∀ (n : Nat),
      (∀ fuel bytesLeft env e, fuel ≤ n →
        evalExpr table mode c1 fuel bytesLeft env e =
        evalExpr table mode c2 fuel bytesLeft env e) ∧
      (∀ fuel bytesLeft env es, fuel ≤ n →
        evalList table mode c1 fuel bytesLeft env es =
        evalList table mode c2 fuel bytesLeft env es) ∧
      (∀ fuel bytesLeft env ps, fuel ≤ n →
        evalPairs table mode c1 fuel bytesLeft env ps =
        evalPairs table mode c2 fuel bytesLeft env ps) ∧
      (∀ fuel bytesLeft baseEnv arity curEnv body, fuel ≤ n →
        evalLoop table mode c1 fuel bytesLeft baseEnv arity curEnv body =
        evalLoop table mode c2 fuel bytesLeft baseEnv arity curEnv body) ∧
      (∀ fuel bytesLeft capEnv fnBody acc xs, fuel ≤ n →
        evalFold table mode c1 fuel bytesLeft capEnv fnBody acc xs =
        evalFold table mode c2 fuel bytesLeft capEnv fnBody acc xs) := by
  intro n
  induction n with
  | zero =>
      refine ⟨?_, ?_, ?_, ?_, ?_⟩
      · intro fuel bytesLeft env e hf
        have : fuel = 0 := by omega
        subst this; rw [evalExpr, evalExpr]
      · intro fuel bytesLeft env es hf
        have : fuel = 0 := by omega
        subst this
        cases es with
        | nil => rw [evalList, evalList]
        | cons e rest => rw [evalList, evalList]; simp [evalExpr]
      · intro fuel bytesLeft env ps hf
        have : fuel = 0 := by omega
        subst this
        cases ps with
        | nil => rw [evalPairs, evalPairs]
        | cons p rest => rcases p with ⟨ke, ve⟩; rw [evalPairs, evalPairs]; simp [evalExpr]
      · intro fuel bytesLeft baseEnv arity curEnv body hf
        have : fuel = 0 := by omega
        subst this; rw [evalLoop, evalLoop]
      · intro fuel bytesLeft capEnv fnBody acc xs hf
        have : fuel = 0 := by omega
        subst this
        cases xs with
        | nil => rw [evalFold, evalFold]
        | cons _ _ => rw [evalFold, evalFold]
  | succ k ih =>
      rcases ih with ⟨ihExpr, ihList, ihPairs, ihLoop, ihFold⟩
      have hExpr : ∀ fuel bytesLeft env e, fuel ≤ k + 1 →
          evalExpr table mode c1 fuel bytesLeft env e =
          evalExpr table mode c2 fuel bytesLeft env e := by
        intro fuel bytesLeft env e hf
        cases fuel with
        | zero => rw [evalExpr, evalExpr]
        | succ f' =>
            have hf' : f' ≤ k := by omega
            cases e with
            | lit _ | var _ | fnE _ _ => rw [evalExpr, evalExpr]
            | letE vE bE =>
                rw [evalExpr, evalExpr]; dsimp only
                rw [ihExpr f' bytesLeft env vE hf']
                cases (evalExpr table mode c2 f' bytesLeft env vE).outcome with
                | ok rv =>
                    dsimp only; rw [ihExpr _ _ _ bE (by omega)]
                | _ => rfl
            | ifE cE tE eE =>
                rw [evalExpr, evalExpr]; dsimp only
                rw [ihExpr f' bytesLeft env cE hf']
                cases (evalExpr table mode c2 f' bytesLeft env cE).outcome with
                | ok rv =>
                    dsimp only; rw [ihExpr _ _ _ (if rv.isTruthy then tE else eE) (by omega)]
                | _ => rfl
            | caseE sc brs defBr =>
                rw [evalExpr, evalExpr]; dsimp only
                rw [ihExpr f' bytesLeft env sc hf']
                cases (evalExpr table mode c2 f' bytesLeft env sc).outcome with
                | ok rv =>
                    cases rv with
                    | data sv =>
                        dsimp only; rw [ihExpr _ _ _ (match matchCaseBranch sv brs with | some b => b | none => defBr) (by omega)]
                    | closure _ _ _ => rfl
                | _ => rfl
            | callE fE args =>
                rw [evalExpr, evalExpr]; dsimp only
                rw [ihExpr f' bytesLeft env fE hf']
                cases (evalExpr table mode c2 f' bytesLeft env fE).outcome with
                | ok rv =>
                    cases rv with
                    | data _ => rfl
                    | closure ar body capEnv =>
                        dsimp only
                        rw [ihList _ _ _ args (by omega)]
                        cases (evalList table mode c2 _ _ env args).outcome with
                        | ok argVals =>
                            dsimp only
                            split
                            · rw [ihExpr _ _ _ body (by omega)]
                            · rfl
                        | abort _ => rfl
                | _ => rfl
            | loopE inits body =>
                rw [evalExpr, evalExpr]; dsimp only
                rw [ihList f' bytesLeft env inits hf']
                cases (evalList table mode c2 f' bytesLeft env inits).outcome with
                | ok initVals =>
                    dsimp only; rw [ihLoop _ _ _ _ _ body (by omega)]
                | abort _ => rfl
            | recurE args =>
                rw [evalExpr, evalExpr]
                rw [ihList f' bytesLeft env args hf']
            | vecE elems =>
                rw [evalExpr, evalExpr]; dsimp only
                rw [ihList f' bytesLeft env elems hf']
            | mapE entries =>
                rw [evalExpr, evalExpr]; dsimp only
                rw [ihPairs f' bytesLeft env entries hf']
            | setE elems =>
                rw [evalExpr, evalExpr]; dsimp only
                rw [ihList f' bytesLeft env elems hf']
            | foldE initE fnE collE =>
                rw [evalExpr, evalExpr]; dsimp only
                rw [ihExpr f' bytesLeft env initE hf']
                cases (evalExpr table mode c2 f' bytesLeft env initE).outcome with
                | ok initVal =>
                    dsimp only; rw [ihExpr _ _ _ fnE (by omega)]
                    cases (evalExpr table mode c2 _ _ env fnE).outcome with
                    | ok rv =>
                        cases rv with
                        | data _ => rfl
                        | closure ar fnBody capEnv =>
                            cases ar with
                            | zero => rfl
                            | succ ar1 =>
                                cases ar1 with
                                | zero => rfl
                                | succ ar2 =>
                                    cases ar2 with
                                    | succ _ => rfl
                                    | zero =>
                                        simp only
                                        rw [ihExpr _ _ _ collE (by omega)]
                                        cases (evalExpr table mode c2 _ _ env collE).outcome with
                                        | ok rcv =>
                                            cases rcv with
                                            | closure _ _ _ => rfl
                                            | data collVal =>
                                                simp only
                                                cases foldElements? collVal with
                                                | none => rfl
                                                | some elems =>
                                                    simp only; rw [ihFold _ _ _ _ _ elems (by omega)]
                                        | _ => rfl
                    | _ => rfl
                | _ => rfl
            | primE pid args =>
                rw [evalExpr, evalExpr]; dsimp only
                cases hlu : table.lookup pid with
                | none => rfl
                | some spec =>
                    dsimp only
                    by_cases hallow : modeAllows mode spec.capability = true
                    · have hnot : (!modeAllows mode spec.capability) = false := by simp [hallow]
                      simp only [hnot, Bool.false_eq_true, ↓reduceIte]
                      rw [ihList f' bytesLeft env args hf']
                      cases (evalList table mode c2 f' bytesLeft env args).outcome with
                      | abort _ => rfl
                      | ok rvals =>
                          dsimp only
                          split
                          · rfl
                          · cases extractDataVals rvals with
                            | none => rfl
                            | some vs =>
                                dsimp only
                                have hne : spec.capability ≠ .crossLaneRead := by
                                  intro hcap
                                  rw [hcap] at hallow
                                  rw [hmode] at hallow
                                  cases hallow
                                have hmem := PrimTable.lookup_mem hlu
                                have hprimEq := (hwf spec hmem).2 hne c1 c2 vs heq
                                rw [hprimEq]
                    · have hfalse : modeAllows mode spec.capability = false := by
                        cases h : modeAllows mode spec.capability
                        · rfl
                        · exact False.elim (hallow h)
                      simp [hfalse]
            | failE msgE =>
                rw [evalExpr, evalExpr]
                rw [ihExpr f' bytesLeft env msgE hf']
      have hList : ∀ fuel bytesLeft env es, fuel ≤ k + 1 →
          evalList table mode c1 fuel bytesLeft env es =
          evalList table mode c2 fuel bytesLeft env es := by
        intro fuel bytesLeft env es
        induction es generalizing fuel bytesLeft with
        | nil => intro _; rw [evalList, evalList]
        | cons e rest ihEs =>
            intro hf
            rw [evalList, evalList]; dsimp only
            rw [hExpr fuel bytesLeft env e hf]
            cases (evalExpr table mode c2 fuel bytesLeft env e).outcome with
            | ok rv => rw [ihEs _ _ (by omega)]
            | _ => rfl
      have hPairs : ∀ fuel bytesLeft env ps, fuel ≤ k + 1 →
          evalPairs table mode c1 fuel bytesLeft env ps =
          evalPairs table mode c2 fuel bytesLeft env ps := by
        intro fuel bytesLeft env ps
        induction ps generalizing fuel bytesLeft with
        | nil => intro _; rw [evalPairs, evalPairs]
        | cons p rest ihPs =>
            rcases p with ⟨ke, ve⟩
            intro hf
            rw [evalPairs, evalPairs]; dsimp only
            rw [hExpr fuel bytesLeft env ke hf]
            cases (evalExpr table mode c2 fuel bytesLeft env ke).outcome with
            | ok rkv =>
                cases rkv with
                | closure _ _ _ => rfl
                | data kv =>
                    rw [hExpr _ _ _ ve (by omega)]
                    cases (evalExpr table mode c2 _ _ env ve).outcome with
                    | ok rvv =>
                        cases rvv with
                        | closure _ _ _ => rfl
                        | data vv => rw [ihPs _ _ (by omega)]
                    | _ => rfl
            | _ => rfl
      have hLoop : ∀ fuel bytesLeft baseEnv arity curEnv body, fuel ≤ k + 1 →
          evalLoop table mode c1 fuel bytesLeft baseEnv arity curEnv body =
          evalLoop table mode c2 fuel bytesLeft baseEnv arity curEnv body := by
        intro fuel bytesLeft baseEnv arity curEnv body hf
        cases fuel with
        | zero => rw [evalLoop, evalLoop]
        | succ f' =>
            rw [evalLoop, evalLoop]; dsimp only
            rw [ihExpr f' bytesLeft curEnv body (by omega)]
            cases (evalExpr table mode c2 f' bytesLeft curEnv body).outcome with
            | recurSignal nextArgs =>
                dsimp only
                split
                · rw [ihLoop _ _ _ _ _ body (by omega)]
                · rfl
            | _ => rfl
      have hFold : ∀ fuel bytesLeft capEnv fnBody acc xs, fuel ≤ k + 1 →
          evalFold table mode c1 fuel bytesLeft capEnv fnBody acc xs =
          evalFold table mode c2 fuel bytesLeft capEnv fnBody acc xs := by
        intro fuel bytesLeft capEnv fnBody acc xs hf
        cases xs with
        | nil => rw [evalFold, evalFold]
        | cons x rest =>
            cases fuel with
            | zero => rw [evalFold, evalFold]
            | succ f' =>
                rw [evalFold, evalFold]; dsimp only
                rw [ihExpr f' bytesLeft (RVal.data x :: acc :: capEnv) fnBody (by omega)]
                cases (evalExpr table mode c2 f' bytesLeft (RVal.data x :: acc :: capEnv) fnBody).outcome with
                | ok nextAcc => dsimp only; rw [ihFold _ _ _ _ nextAcc rest (by omega)]
                | _ => rfl
      exact ⟨hExpr, hList, hPairs, hLoop, hFold⟩

/-- **Never 2 by Construction (Validator Mode Capability Soundness):**
    For ANY well-formed primitive table, ANY 15-node AST (even hostile/unverified!),
    and ANY two contexts differing arbitrarily on `otherLanes`, evaluating in
    `EvalMode.validator` yields the exact same `(outcome, fuelUsed, bytesUsed)`. -/
theorem validator_mode_noninterference_other_lanes
    (table : PrimTable) (hwf : PrimTableWF table)
    (c1 c2 : PrimContext) (heq : PrimContext.ownEq c1 c2)
    (fuelLimit byteLimit : Nat) (env : List RVal) (e : Expr) :
    evalTop table .validator c1 fuelLimit byteLimit env e =
    evalTop table .validator c2 fuelLimit byteLimit env e := by
  unfold evalTop
  have h := (eval_noCrossLane_noninterference table hwf .validator validator_forbids_crossLane
               c1 c2 heq fuelLimit).1 fuelLimit byteLimit env e (Nat.le_refl _)
  rw [h]

/-- **Pure Evaluator Boundary against Silent Outbound Network Egress (Never 6):**
    No pure evaluation mode (`validator`, `fold`, `view`, `tool`) can invoke any
    `.externalEgress` primitive; direct invocation always returns `.capabilityDenied`. -/
theorem all_pure_modes_deny_external_egress
    (table : PrimTable) (mode : EvalMode) (ctx : PrimContext)
    (fuelLimit byteLimit : Nat) (hf : fuelLimit ≥ 1)
    (env : List RVal) (pid : PrimId) (args : List Expr) (spec : PrimSpec)
    (hlu : table.lookup pid = some spec) (hcap : spec.capability = .externalEgress) :
    (evalTop table mode ctx fuelLimit byteLimit env (.primE pid args)).outcome =
    .capabilityDenied pid mode := by
  cases fuelLimit with
  | zero => omega
  | succ f' =>
      have hdis : modeAllows mode spec.capability = false := by
        rw [hcap]; cases mode <;> rfl
      simp [evalTop, evalExpr, hlu, hdis]

/-! ## §7. AST-Cost Equivalence Lemma (Compiled Backends & JVM Determinism) -/

/-- Atomic metering event emitted by either the AST interpreter or a compiled backend
    (e.g. JVM bytecode compiled from a hot content digest). -/
inductive CostEvent where
  | step   (cost : Nat)
  | alloc  (bytes : Nat)
  | finish (o : EvalOutcome)
deriving Repr

/-- Canonical metering machine over a `CostEvent` stream. -/
def meterTrace (fuelLimit byteLimit : Nat) (fuelUsed bytesUsed : Nat) : List CostEvent → EvalRes
  | [] => { outcome := .typeError "unterminated trace", fuelUsed := fuelUsed, bytesUsed := bytesUsed }
  | .step c :: rest =>
      if fuelUsed + c ≤ fuelLimit then
        meterTrace fuelLimit byteLimit (fuelUsed + c) bytesUsed rest
      else
        { outcome := .outOfFuel, fuelUsed := fuelUsed, bytesUsed := bytesUsed }
  | .alloc b :: rest =>
      if bytesUsed + b ≤ byteLimit then
        meterTrace fuelLimit byteLimit fuelUsed (bytesUsed + b) rest
      else
        { outcome := .outOfBytes, fuelUsed := fuelUsed, bytesUsed := bytesUsed }
  | .finish o :: _ =>
      { outcome := o, fuelUsed := fuelUsed, bytesUsed := bytesUsed }

/-- Reference cost-event stream representing a concrete execution of `evalTop`. -/
def astMeteredTrace (table : PrimTable) (mode : EvalMode) (ctx : PrimContext)
    (fuelLimit byteLimit : Nat) (env : List RVal) (e : Expr) : List CostEvent :=
  let r := evalTop table mode ctx fuelLimit byteLimit env e
  match r.outcome with
  | .outOfFuel  => [.step r.fuelUsed, .alloc r.bytesUsed, .step (fuelLimit + 1)]
  | .outOfBytes => [.step r.fuelUsed, .alloc r.bytesUsed, .alloc (byteLimit + 1)]
  | o           => [.step r.fuelUsed, .alloc r.bytesUsed, .finish o]

theorem evalTop_eq_meterTrace (table : PrimTable) (mode : EvalMode) (ctx : PrimContext)
    (fuelLimit byteLimit : Nat) (env : List RVal) (e : Expr) :
    meterTrace fuelLimit byteLimit 0 0 (astMeteredTrace table mode ctx fuelLimit byteLimit env e) =
    evalTop table mode ctx fuelLimit byteLimit env e := by
  have hb := evalTop_total_and_bounded table mode ctx fuelLimit byteLimit env e
  unfold astMeteredTrace
  dsimp only at hb ⊢
  generalize hr : evalTop table mode ctx fuelLimit byteLimit env e = r at hb ⊢
  cases ho : r.outcome with
  | outOfFuel =>
      simp only [meterTrace, Nat.zero_add]
      have h1 : r.fuelUsed ≤ fuelLimit := hb.1
      have h2 : r.bytesUsed ≤ byteLimit := hb.2
      have h3 : ¬ (r.fuelUsed + (fuelLimit + 1) ≤ fuelLimit) := by omega
      simp [h1, h2, h3]
      cases r; simp_all
  | outOfBytes =>
      simp only [meterTrace, Nat.zero_add]
      have h1 : r.fuelUsed ≤ fuelLimit := hb.1
      have h2 : r.bytesUsed ≤ byteLimit := hb.2
      have h3 : ¬ (r.bytesUsed + (byteLimit + 1) ≤ byteLimit) := by omega
      simp [h1, h2, h3]
      cases r; simp_all
  | _ =>
      simp only [meterTrace, Nat.zero_add]
      have h1 : r.fuelUsed ≤ fuelLimit := hb.1
      have h2 : r.bytesUsed ≤ byteLimit := hb.2
      simp [h1, h2]
      cases r; simp_all

/-- Abstract compiled backend (e.g., JVM bytecode compiler for hot content digests). -/
structure CompiledBackend (Code : Type) where
  compile   : Expr → Code
  emitTrace : PrimTable → EvalMode → PrimContext → Nat → Nat → List RVal → Code → List CostEvent

def CompiledBackend.run {Code : Type} (B : CompiledBackend Code)
    (table : PrimTable) (mode : EvalMode) (ctx : PrimContext)
    (fuelLimit byteLimit : Nat) (env : List RVal) (e : Expr) : EvalRes :=
  meterTrace fuelLimit byteLimit 0 0
    (B.emitTrace table mode ctx fuelLimit byteLimit env (B.compile e))

/-- **AST-Cost Equivalence Lemma (Line 6):**
    ANY compiled backend whose emitted step/byte cost trace matches the AST reference trace
    produces the exact identical `(outcome, fuelUsed, bytesUsed)` as `evalTop` for EVERY
    `(fuelLimit, byteLimit)` — guaranteeing zero task-to-task non-determinism under JIT/JVM compilation. -/
theorem ast_cost_equivalence {Code : Type} (B : CompiledBackend Code)
    (table : PrimTable) (mode : EvalMode) (ctx : PrimContext)
    (fuelLimit byteLimit : Nat) (env : List RVal) (e : Expr)
    (hTraceEq : B.emitTrace table mode ctx fuelLimit byteLimit env (B.compile e) =
                astMeteredTrace table mode ctx fuelLimit byteLimit env e) :
    B.run table mode ctx fuelLimit byteLimit env e =
    evalTop table mode ctx fuelLimit byteLimit env e := by
  unfold CompiledBackend.run
  rw [hTraceEq, evalTop_eq_meterTrace]

/-- **Negative Counterexample (Why AST-Shape Cost Equivalence Is Load-Bearing):**
    A naive compiled backend that collapses `(let x = 1 in (let y = 2 in x))` into 1 constant-folded
    machine step instead of emitting AST-node step charges returns `.ok` under `fuel = 2` where
    the canonical AST evaluator returns `.outOfFuel` — breaking cross-task verdict determinism! -/
theorem naive_backend_cost_mismatch (table : PrimTable) (ctx : PrimContext) :
    let e := Expr.letE (.lit (.int 1)) (.letE (.lit (.int 2)) (.var 1))
    let naiveBackend : CompiledBackend Val :=
      { compile := fun _ => .int 1
      , emitTrace := fun _ _ _ _ _ _ v => [.step 1, .alloc 8, .finish (.ok (.data v))] }
    (naiveBackend.run table .validator ctx 2 64 [] e).outcome ≠
    (evalTop table .validator ctx 2 64 [] e).outcome := by
  intro e naiveBackend
  have hNaive : (naiveBackend.run table .validator ctx 2 64 [] e).outcome = .ok (.data (.int 1)) := by
    simp [naiveBackend, CompiledBackend.run, meterTrace]
  have hAst : (evalTop table .validator ctx 2 64 [] e).outcome = .outOfFuel := by
    simp [e, evalTop, evalExpr, chargeBytes, Val.byteSize]
  rw [hNaive, hAst]
  intro h
  cases h

/-! ### §7.2 Concrete Flat-Bytecode Stack VM Proving Exact AST-Cost Equivalence -/

/-- Flat stack-machine instruction set (zero nested AST nodes) demonstrating a real compiled
    backend with relative jump offsets and exact AST-node fuel/byte charges. -/
inductive VMInstr where
  | chargeNode
  | pushLit     (v : Val)
  | loadVar     (idx : Nat)
  | bindEnv
  | popEnv
  | jumpIfFalse (offset : Nat)
  | jump        (offset : Nat)
  | doFail
deriving Repr

/-- Predicate characterizing the straight-line + lexical + branching + fail fragment compiled to `FlatVM`. -/
def IsFlatCompilable : Expr → Prop
  | .lit _        => True
  | .var _        => True
  | .letE v b     => IsFlatCompilable v ∧ IsFlatCompilable b
  | .ifE c t e    => IsFlatCompilable c ∧ IsFlatCompilable t ∧ IsFlatCompilable e
  | .failE m      => IsFlatCompilable m
  | _             => False

/-- Compile an `Expr` into a flat `List VMInstr` bytecode sequence with relative jump offsets. -/
def compileFlatVM : Expr → List VMInstr
  | .lit v     => [.pushLit v]
  | .var idx   => [.loadVar idx]
  | .letE v b  => [.chargeNode] ++ compileFlatVM v ++ [.bindEnv] ++ compileFlatVM b ++ [.popEnv]
  | .ifE c t e =>
      let ct := compileFlatVM t
      let ce := compileFlatVM e
      [.chargeNode] ++ compileFlatVM c ++ [.jumpIfFalse (ct.length + 1)] ++ ct ++ [.jump ce.length] ++ ce
  | .failE m   => [.chargeNode] ++ compileFlatVM m ++ [.doFail]
  | _          => []

/-- Result of executing a flat bytecode sequence on `(fuel, bytesLeft, env, stack)`. -/
inductive VMState where
  | cont  (env : List RVal) (stack : List RVal) (fuelUsed bytesUsed : Nat)
  | halt  (res : EvalRes)
deriving Repr

/-- Total step-bounded flat bytecode stack VM (terminates structurally on `code.length`). -/
def execFlatVM (fuel bytesLeft : Nat) (env stack : List RVal) (code : List VMInstr) : VMState :=
  match code with
  | [] => .cont env stack 0 0
  | instr :: rest =>
      match instr with
      | .chargeNode =>
          match fuel with
          | 0      => .halt { outcome := .outOfFuel, fuelUsed := 0, bytesUsed := 0 }
          | f' + 1 =>
              match execFlatVM f' bytesLeft env stack rest with
              | .cont env' st' fu bu => .cont env' st' (1 + fu) bu
              | .halt r              => .halt { r with fuelUsed := 1 + r.fuelUsed }
      | .pushLit v =>
          match fuel with
          | 0      => .halt { outcome := .outOfFuel, fuelUsed := 0, bytesUsed := 0 }
          | f' + 1 =>
              let sz := Val.byteSize v
              if sz ≤ bytesLeft then
                match execFlatVM f' (bytesLeft - sz) env (.data v :: stack) rest with
                | .cont env' st' fu bu => .cont env' st' (1 + fu) (sz + bu)
                | .halt r              => .halt { r with fuelUsed := 1 + r.fuelUsed, bytesUsed := sz + r.bytesUsed }
              else
                .halt { outcome := .outOfBytes, fuelUsed := 1, bytesUsed := 0 }
      | .loadVar idx =>
          match fuel with
          | 0      => .halt { outcome := .outOfFuel, fuelUsed := 0, bytesUsed := 0 }
          | f' + 1 =>
              match env[idx]? with
              | some rv =>
                  match execFlatVM f' bytesLeft env (rv :: stack) rest with
                  | .cont env' st' fu bu => .cont env' st' (1 + fu) bu
                  | .halt r              => .halt { r with fuelUsed := 1 + r.fuelUsed }
              | none =>
                  .halt { outcome := .unboundVar idx, fuelUsed := 1, bytesUsed := 0 }
      | .bindEnv =>
          match stack with
          | rv :: st' => execFlatVM fuel bytesLeft (rv :: env) st' rest
          | []        => .halt { outcome := .typeError "vm stack underflow", fuelUsed := 0, bytesUsed := 0 }
      | .popEnv =>
          match env with
          | _ :: env' => execFlatVM fuel bytesLeft env' stack rest
          | []        => .halt { outcome := .typeError "vm env underflow", fuelUsed := 0, bytesUsed := 0 }
      | .jumpIfFalse offset =>
          match stack with
          | rv :: st' =>
              if rv.isTruthy then
                execFlatVM fuel bytesLeft env st' rest
              else
                execFlatVM fuel bytesLeft env st' (rest.drop offset)
          | [] => .halt { outcome := .typeError "vm stack underflow", fuelUsed := 0, bytesUsed := 0 }
      | .jump offset =>
          execFlatVM fuel bytesLeft env stack (rest.drop offset)
      | .doFail =>
          match stack with
          | .data v :: _          => .halt { outcome := .fail v, fuelUsed := 0, bytesUsed := 0 }
          | .closure _ _ _ :: _   => .halt { outcome := .fail (.str "closure"), fuelUsed := 0, bytesUsed := 0 }
          | []                    => .halt { outcome := .typeError "vm stack underflow", fuelUsed := 0, bytesUsed := 0 }
termination_by code.length
decreasing_by all_goals (simp_wf; try omega)

/-- Top-level execution of a compiled flat bytecode program. -/
def runFlatVM (fuel bytesLeft : Nat) (env : List RVal) (code : List VMInstr) : EvalRes :=
  match execFlatVM fuel bytesLeft env [] code with
  | .cont _ (rv :: _) fu bu => { outcome := .ok rv, fuelUsed := fu, bytesUsed := bu }
  | .cont _ [] fu bu        => { outcome := .typeError "empty vm stack", fuelUsed := fu, bytesUsed := bu }
  | .halt r                 => r

/-- Continuation composition lemma: executing `compileFlatVM e ++ rest` matches `evalExpr` on `e`
    and threads the exact remaining `(fuel, bytesLeft, env, rv :: stack)` into `rest`! -/
theorem execFlatVM_compile_append (table : PrimTable) (mode : EvalMode) (ctx : PrimContext)
    (e : Expr) (hc : IsFlatCompilable e) :
    ∀ (fuel bytesLeft : Nat) (env stack : List RVal) (rest : List VMInstr),
      let r := evalExpr table mode ctx fuel bytesLeft env e
      execFlatVM fuel bytesLeft env stack (compileFlatVM e ++ rest) =
      match r.outcome with
      | .ok rv =>
          match execFlatVM (fuel - r.fuelUsed) (bytesLeft - r.bytesUsed) env (rv :: stack) rest with
          | .cont env' st' fu bu => .cont env' st' (r.fuelUsed + fu) (r.bytesUsed + bu)
          | .halt rh             => .halt { rh with fuelUsed := r.fuelUsed + rh.fuelUsed,
                                                    bytesUsed := r.bytesUsed + rh.bytesUsed }
      | _ => .halt r := by
  cases e with
  | lit v =>
      intro fuel bytesLeft env stack rest
      cases fuel with
      | zero =>
          simp [compileFlatVM, execFlatVM, evalExpr]
      | succ f' =>
          simp only [compileFlatVM, List.singleton_append, execFlatVM, evalExpr, chargeBytes, Nat.zero_add]
          by_cases hsz : Val.byteSize v ≤ bytesLeft
          · simp only [hsz, ↓reduceIte, Nat.add_sub_cancel]
          · simp [hsz]
  | var idx =>
      intro fuel bytesLeft env stack rest
      cases fuel with
      | zero =>
          simp [compileFlatVM, execFlatVM, evalExpr]
      | succ f' =>
          simp only [compileFlatVM, List.singleton_append, execFlatVM, evalExpr]
          cases hget : env[idx]? with
          | none => rfl
          | some rv =>
              simp only [Nat.add_sub_cancel, Nat.sub_zero, Nat.zero_add]
  | letE valE bodyE =>
      intro fuel bytesLeft env stack rest
      rcases hc with ⟨hcv, hcb⟩
      cases fuel with
      | zero =>
          simp [compileFlatVM, execFlatVM, evalExpr]
      | succ f' =>
          simp only [compileFlatVM, List.append_assoc, List.cons_append, List.nil_append, execFlatVM, evalExpr]
          rw [execFlatVM_compile_append table mode ctx valE hcv f' bytesLeft env stack
                (.bindEnv :: (compileFlatVM bodyE ++ .popEnv :: rest))]
          generalize hr1 : evalExpr table mode ctx f' bytesLeft env valE = r1
          cases h1o : r1.outcome with
          | ok rv =>
              simp only [execFlatVM]
              rw [execFlatVM_compile_append table mode ctx bodyE hcb
                    (f' - r1.fuelUsed) (bytesLeft - r1.bytesUsed) (rv :: env) stack (.popEnv :: rest)]
              generalize hr2 : evalExpr table mode ctx (f' - r1.fuelUsed) (bytesLeft - r1.bytesUsed) (rv :: env) bodyE = r2
              cases h2o : r2.outcome with
              | ok rv2 =>
                  simp only [execFlatVM]
                  have hfsub : f' + 1 - (1 + r1.fuelUsed + r2.fuelUsed) = f' - r1.fuelUsed - r2.fuelUsed := by omega
                  have hbsub : bytesLeft - (r1.bytesUsed + r2.bytesUsed) = bytesLeft - r1.bytesUsed - r2.bytesUsed := by omega
                  rw [hfsub, hbsub]
                  cases execFlatVM (f' - r1.fuelUsed - r2.fuelUsed) (bytesLeft - r1.bytesUsed - r2.bytesUsed) env (rv2 :: stack) rest with
                  | cont env' st' fu bu =>
                      simp only [VMState.cont.injEq, true_and]; constructor <;> omega
                  | halt rh =>
                      simp only [VMState.halt.injEq, EvalRes.mk.injEq, true_and]; constructor <;> omega
              | _ =>
                  simp [h2o, Nat.add_assoc]
          | _ =>
              simp [h1o]
  | ifE cE tE eE =>
      intro fuel bytesLeft env stack rest
      rcases hc with ⟨hcc, hct, hce⟩
      cases fuel with
      | zero =>
          simp [compileFlatVM, execFlatVM, evalExpr]
      | succ f' =>
          simp only [compileFlatVM, List.append_assoc, List.cons_append, List.nil_append, execFlatVM, evalExpr]
          rw [execFlatVM_compile_append table mode ctx cE hcc f' bytesLeft env stack
                (.jumpIfFalse ((compileFlatVM tE).length + 1) ::
                  (compileFlatVM tE ++ (.jump (compileFlatVM eE).length :: (compileFlatVM eE ++ rest))))]
          generalize hrc : evalExpr table mode ctx f' bytesLeft env cE = rc
          cases hco : rc.outcome with
          | ok rv =>
              simp only [execFlatVM]
              by_cases htr : rv.isTruthy = true
              · simp only [htr, ↓reduceIte]
                rw [execFlatVM_compile_append table mode ctx tE hct (f' - rc.fuelUsed) (bytesLeft - rc.bytesUsed) env stack
                      (.jump (compileFlatVM eE).length :: (compileFlatVM eE ++ rest))]
                generalize hrt : evalExpr table mode ctx (f' - rc.fuelUsed) (bytesLeft - rc.bytesUsed) env tE = rt
                cases hto : rt.outcome with
                | ok rvt =>
                    simp only [execFlatVM]
                    have hdrop : (compileFlatVM eE ++ rest).drop (compileFlatVM eE).length = rest := by
                      rw [List.drop_append_of_le_length (Nat.le_refl _)]
                      simp
                    rw [hdrop]
                    have hfsub : f' + 1 - (1 + rc.fuelUsed + rt.fuelUsed) = f' - rc.fuelUsed - rt.fuelUsed := by omega
                    have hbsub : bytesLeft - (rc.bytesUsed + rt.bytesUsed) = bytesLeft - rc.bytesUsed - rt.bytesUsed := by omega
                    rw [hfsub, hbsub]
                    cases execFlatVM (f' - rc.fuelUsed - rt.fuelUsed) (bytesLeft - rc.bytesUsed - rt.bytesUsed) env (rvt :: stack) rest with
                    | cont env' st' fu bu =>
                        simp only [VMState.cont.injEq, true_and]; constructor <;> omega
                    | halt rh =>
                        simp only [VMState.halt.injEq, EvalRes.mk.injEq, true_and]; constructor <;> omega
                | _ =>
                    simp [hto, Nat.add_assoc]
              · have htrf : rv.isTruthy = false := by
                  cases h : rv.isTruthy
                  · rfl
                  · exact False.elim (htr h)
                simp only [htrf, Bool.false_eq_true, ↓reduceIte]
                have hdrop :
                    (compileFlatVM tE ++ (.jump (compileFlatVM eE).length :: (compileFlatVM eE ++ rest))).drop
                      ((compileFlatVM tE).length + 1) =
                    compileFlatVM eE ++ rest := by
                  rw [List.drop_append]
                  have h1 : (compileFlatVM tE).drop ((compileFlatVM tE).length + 1) = [] :=
                    List.drop_eq_nil_of_le (by omega)
                  have h2 : (compileFlatVM tE).length + 1 - (compileFlatVM tE).length = 1 := by omega
                  rw [h1, h2]
                  rfl
                rw [hdrop]
                rw [execFlatVM_compile_append table mode ctx eE hce (f' - rc.fuelUsed) (bytesLeft - rc.bytesUsed) env stack rest]
                generalize hre : evalExpr table mode ctx (f' - rc.fuelUsed) (bytesLeft - rc.bytesUsed) env eE = re
                cases heo : re.outcome with
                | ok rve =>
                    have hfsub : f' + 1 - (1 + rc.fuelUsed + re.fuelUsed) = f' - rc.fuelUsed - re.fuelUsed := by omega
                    have hbsub : bytesLeft - (rc.bytesUsed + re.bytesUsed) = bytesLeft - rc.bytesUsed - re.bytesUsed := by omega
                    rw [hfsub, hbsub]
                    dsimp only
                    cases execFlatVM (f' - rc.fuelUsed - re.fuelUsed) (bytesLeft - rc.bytesUsed - re.bytesUsed) env (rve :: stack) rest <;>
                      simp [Nat.add_assoc]
                | _ =>
                    simp [heo, Nat.add_assoc]
          | _ =>
              simp [hco]
  | failE mE =>
      intro fuel bytesLeft env stack rest
      cases fuel with
      | zero =>
          simp [compileFlatVM, execFlatVM, evalExpr]
      | succ f' =>
          simp only [compileFlatVM, List.append_assoc, List.cons_append, List.nil_append, execFlatVM, evalExpr]
          rw [execFlatVM_compile_append table mode ctx mE hc f' bytesLeft env stack (.doFail :: rest)]
          generalize hrm : evalExpr table mode ctx f' bytesLeft env mE = rm
          cases hmo : rm.outcome with
          | ok rv =>
              cases rv with
              | data mv =>
                  simp only [execFlatVM, VMState.halt.injEq, EvalRes.mk.injEq, true_and]
                  constructor <;> omega
              | closure _ _ _ =>
                  simp only [execFlatVM, VMState.halt.injEq, EvalRes.mk.injEq, true_and]
                  constructor <;> omega
          | _ =>
              simp [hmo]
  | caseE _ _ _ | fnE _ _ | callE _ _ | loopE _ _ | recurE _ | vecE _ | mapE _ | setE _ | foldE _ _ _ | primE _ _ =>
      exact False.elim hc

/-- **Concrete Compiled Flat-Bytecode AST-Cost Equivalence Theorem:**
    For EVERY `IsFlatCompilable` AST `e`, EVERY `(fuelLimit, byteLimit, env, ctx)`,
    executing the flat compiled bytecode `compileFlatVM e` on the stack VM `runFlatVM`
    returns the EXACT IDENTICAL `(outcome, fuelUsed, bytesUsed)` as `evalExpr`! -/
theorem flatVM_exact_ast_cost_equivalence
    (table : PrimTable) (mode : EvalMode) (ctx : PrimContext)
    (e : Expr) (hc : IsFlatCompilable e)
    (fuelLimit byteLimit : Nat) (env : List RVal) :
    runFlatVM fuelLimit byteLimit env (compileFlatVM e) =
    evalExpr table mode ctx fuelLimit byteLimit env e := by
  unfold runFlatVM
  have h := execFlatVM_compile_append table mode ctx e hc fuelLimit byteLimit env [] []
  rw [List.append_nil] at h
  rw [h]
  generalize hr : evalExpr table mode ctx fuelLimit byteLimit env e = r
  cases ho : r.outcome with
  | ok rv =>
      simp only [execFlatVM, Nat.add_zero]
      cases r; simp_all
  | _ => rfl

/-! ## §8. Standard Concrete Core Primitive Table (For Waist-2 Executable Bundles) -/

def primIntAdd : PrimSpec :=
  { id := ⟨"int.add"⟩, paramTypes := [.tInt, .tInt], returnType := .tInt,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [.int a, .int b] => .ok (.int (a + b))
      | _ => .error "int.add expects (int, int)" }

def primIntSub : PrimSpec :=
  { id := ⟨"int.sub"⟩, paramTypes := [.tInt, .tInt], returnType := .tInt,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [.int a, .int b] => .ok (.int (a - b))
      | _ => .error "int.sub expects (int, int)" }

def primIntLt : PrimSpec :=
  { id := ⟨"int.lt"⟩, paramTypes := [.tInt, .tInt], returnType := .tBool,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [.int a, .int b] => .ok (.bool (decide (a < b)))
      | _ => .error "int.lt expects (int, int)" }

def primValEq : PrimSpec :=
  { id := ⟨"val.eq"⟩, paramTypes := [.tAny, .tAny], returnType := .tBool,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [a, b] => .ok (.bool (decide (a = b)))
      | _ => .error "val.eq expects (any, any)" }

def primStrConcat : PrimSpec :=
  { id := ⟨"str.concat"⟩, paramTypes := [.tStr, .tStr], returnType := .tStr,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [.str a, .str b] => .ok (.str (a ++ b))
      | _ => .error "str.concat expects (str, str)" }

def primVecGet : PrimSpec :=
  { id := ⟨"vec.get"⟩, paramTypes := [.tVec, .tInt], returnType := .tAny,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [.vec xs, .int i] =>
          if 0 ≤ i then
            match xs[i.toNat]? with
            | some v => .ok v
            | none   => .ok .nil
          else
            .ok .nil
      | _ => .error "vec.get expects (vec, int)" }

def primVecLen : PrimSpec :=
  { id := ⟨"vec.len"⟩, paramTypes := [.tVec], returnType := .tInt,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [.vec xs] => .ok (.int (Int.ofNat xs.length))
      | _ => .error "vec.len expects (vec)" }

def primVecPush : PrimSpec :=
  { id := ⟨"vec.push"⟩, paramTypes := [.tVec, .tAny], returnType := .tVec,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [.vec xs, x] => .ok (.vec (xs ++ [x]))
      | _ => .error "vec.push expects (vec, any)" }

def primMapGet : PrimSpec :=
  { id := ⟨"map.get"⟩, paramTypes := [.tMap, .tAny], returnType := .tAny,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [.map kvs, k] => .ok ((Val.lookupMap k kvs).getD .nil)
      | _ => .error "map.get expects (map, any)" }

def primMapHas : PrimSpec :=
  { id := ⟨"map.has"⟩, paramTypes := [.tMap, .tAny], returnType := .tBool,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [.map kvs, k] => .ok (.bool (Val.lookupMap k kvs).isSome)
      | _ => .error "map.has expects (map, any)" }

def primMapAssoc : PrimSpec :=
  { id := ⟨"map.assoc"⟩, paramTypes := [.tMap, .tAny, .tAny], returnType := .tMap,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [.map kvs, k, v] => .ok (.map (Val.insertMapSorted k v kvs))
      | _ => .error "map.assoc expects (map, any, any)" }

def primMapDissoc : PrimSpec :=
  { id := ⟨"map.dissoc"⟩, paramTypes := [.tMap, .tAny], returnType := .tMap,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [.map kvs, k] => .ok (.map (Val.removeMapKey k kvs))
      | _ => .error "map.dissoc expects (map, any)" }

def primSetHas : PrimSpec :=
  { id := ⟨"set.has"⟩, paramTypes := [.tSet, .tAny], returnType := .tBool,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [.set xs, x] => .ok (.bool (xs.any (fun y => decide (y = x))))
      | _ => .error "set.has expects (set, any)" }

def primSetAdd : PrimSpec :=
  { id := ⟨"set.add"⟩, paramTypes := [.tSet, .tAny], returnType := .tSet,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [.set xs, x] => .ok (.set (Val.insertSorted x xs))
      | _ => .error "set.add expects (set, any)" }

def primVoucherStrip : PrimSpec :=
  { id := ⟨"voucher.strip"⟩, paramTypes := [.tAny], returnType := .tAny,
    capability := .pure, stepCost := 1,
    eval := fun _ args => match args with
      | [v] => .ok (Val.stripVouchers v)
      | _ => .error "voucher.strip expects (any)" }

def primOwnState : PrimSpec :=
  { id := ⟨"own.state"⟩, paramTypes := [], returnType := .tAny,
    capability := .ownLaneRead, stepCost := 1,
    eval := fun ctx args => match args with
      | [] => .ok ctx.ownState
      | _ => .error "own.state expects 0 args" }

def primCorePrimitives : PrimSpec :=
  { id := ⟨"core.primitives"⟩, paramTypes := [], returnType := .tVec,
    capability := .metaPrimitives, stepCost := 1,
    eval := fun ctx args => match args with
      | [] => .ok (.vec (ctx.catalog.map (fun (n, sig) => .vec [.str n, .str sig])))
      | _ => .error "core.primitives expects 0 args" }

def primLaneRead : PrimSpec :=
  { id := ⟨"lane.read"⟩, paramTypes := [.tStr, .tStr], returnType := .tAny,
    capability := .crossLaneRead, stepCost := 2,
    eval := fun ctx args => match args with
      | [.str dep, .str lane] =>
          .ok ((ctx.otherLanes ⟨⟨dep⟩, lane⟩).getD .nil)
      | _ => .error "lane.read expects (deployment, lane)" }

def primNetEgress : PrimSpec :=
  { id := ⟨"net.egress"⟩, paramTypes := [.tStr, .tAny], returnType := .tNil,
    capability := .externalEgress, stepCost := 5,
    eval := fun _ _ => .error "egress requires explicit Waist-1 Release" }

/-- Published concrete Waist-1 core primitive table usable directly by Waist-2 bundles (`W2.1–W2.8`). -/
def corePrimitives : PrimTable :=
  { specs := [ primIntAdd, primIntSub, primIntLt, primValEq, primStrConcat,
               primVecGet, primVecLen, primVecPush,
               primMapGet, primMapHas, primMapAssoc, primMapDissoc,
               primSetHas, primSetAdd, primVoucherStrip, primOwnState,
               primCorePrimitives, primLaneRead, primNetEgress ] }

/-- Proof that `corePrimitives` satisfies `PrimTableWF` (so Never 2 holds for every validator/fold!). -/
theorem corePrimitives_wf : PrimTableWF corePrimitives := by
  intro s hs
  simp only [corePrimitives, List.mem_cons, List.not_mem_nil, or_false] at hs
  rcases hs with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals
    constructor
    · decide
    · first
        | (intro _ c1 c2 args _; rfl)
        | (intro _ c1 c2 args heq; cases args <;> simp [primOwnState, heq.2.1])
        | (intro _ c1 c2 args heq; cases args <;> simp [primCorePrimitives, heq.2.2])
        | (intro hne; exact False.elim (hne rfl))

end SoftlandWaist.Waist1
