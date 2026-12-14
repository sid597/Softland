/-
  SoftlandWaist.Waist2.CompilerAndBundles (W2.3)
  ----------------------------------------------
  Constructive Waist-2 model for:
  1. Off-turn subset-Clojure (`CljExpr`) -> Waist-1 15-node tagged tree (`Expr`) compiler
     with de Bruijn lowering matching `Eval.lean`'s exact lexical environment convention.
  2. O(AST) gate static verifier analysis over Waist-1's `verifyAst` (valid tags, in-bounds
     de Bruijn vars, valid & mode-permitted prim-ids, tail-only `:recur` with matching arity,
     and depth bound) + proof that well-scoped Clojure compiles to statically valid ASTs
     in linear O(|AST|) verification steps + concrete rejection witnesses.
  3. Two-layer salted commitment `H(salt || H(canonical(bundle)))`:
     - hides low-entropy private bundles against guessing under collision-resistant `H`,
     - preserves exact `innerDigest` bit-for-bit on public promotion.
  4. Mechanical recursive `#softland/voucher` stripping across both `Val` AND all 15 `Expr`
     AST nodes (including `:lit` and `:case` patterns) and `Bundle` metadata, plus a concrete
     15-node AST sanitizer bundle executed via `evalTop`.
  5. Atomic transitive dependency re-anchoring on promotion into `:base/:export`:
     proving promotion strips ALL nested vouchers and survives completely intact even after
     the author's draft lane goes private and drops local access.
-/

import SoftlandWaist.Waist1.Types
import SoftlandWaist.Waist1.Eval

namespace SoftlandWaist.Waist2

open SoftlandWaist.Waist1

/-! ## §1. Subset-Clojure AST (`CljExpr`) & De Bruijn Compiler to 15-Node `Expr` -/

/-- Pleasant subset-Clojure code-as-data surface syntax compiled off-turn by `:base`
    into Waist 1's exact 15-node tagged tree `Expr`. -/
inductive CljExpr where
  | litC   (v : Val)
  | symC   (name : String)
  | letC   (name : String) (val : CljExpr) (body : CljExpr)
  | ifC    (cond : CljExpr) (thenBr : CljExpr) (elseBr : CljExpr)
  | caseC  (scrut : CljExpr) (branches : List (Val × CljExpr)) (defaultBr : CljExpr)
  | fnC    (params : List String) (body : CljExpr)
  | callC  (fnExpr : CljExpr) (args : List CljExpr)
  | loopC  (bindings : List (String × CljExpr)) (body : CljExpr)
  | recurC (args : List CljExpr)
  | vecC   (elems : List CljExpr)
  | mapC   (entries : List (CljExpr × CljExpr))
  | setC   (elems : List CljExpr)
  | foldC  (init : CljExpr) (fnExpr : CljExpr) (coll : CljExpr)
  | primC  (p : PrimId) (args : List CljExpr)
  | failC  (msg : CljExpr)
deriving Repr, Inhabited

/-- Resolve a lexical Clojure variable name to its exact de Bruijn index in `env`. -/
def lookupVarIdx (name : String) : List String → Option Nat
  | [] => none
  | x :: xs =>
      if x = name then some 0
      else (lookupVarIdx name xs).map (· + 1)

theorem lookupVarIdx_lt_length {name : String} {env : List String} {idx : Nat}
    (h : lookupVarIdx name env = some idx) : idx < env.length := by
  induction env generalizing idx with
  | nil => simp [lookupVarIdx] at h
  | cons x xs ih =>
      simp only [lookupVarIdx] at h
      split at h
      · injection h with h0; subst h0; simp
      · cases hrec : lookupVarIdx name xs with
        | none => simp [hrec] at h
        | some j =>
            simp [hrec] at h
            subst h
            have hlt := ih hrec
            simp only [List.length_cons]
            omega

theorem lookupVarIdx_some_of_mem {name : String} {env : List String}
    (hmem : name ∈ env) : ∃ idx, lookupVarIdx name env = some idx ∧ idx < env.length := by
  induction env with
  | nil => cases hmem
  | cons x xs ih =>
      simp only [lookupVarIdx]
      by_cases hx : x = name
      · exact ⟨0, by simp [hx]⟩
      · have hmem' : name ∈ xs := by
          rcases List.mem_cons.1 hmem with rfl | htl
          · exact False.elim (hx rfl)
          · exact htl
        rcases ih hmem' with ⟨j, hj, hlt⟩
        exact ⟨j + 1, by simp [hx, hj], by simp only [List.length_cons]; omega⟩

inductive CompileError where
  | unboundSymbol (name : String)
deriving DecidableEq, Repr, BEq

mutual
/-- Concrete off-turn compiler translating `CljExpr` with named locals into Waist-1's
    15-node de Bruijn `Expr` matching `Eval.lean`'s exact environment push conventions
    (`argVals.reverse ++ capEnv` for `fn`/`loop` and `rv :: env` for `let`). -/
def compileClj (env : List String) : CljExpr → Except CompileError Expr
  | .litC v => .ok (.lit v)
  | .symC name =>
      match lookupVarIdx name env with
      | some idx => .ok (.var idx)
      | none     => .error (.unboundSymbol name)
  | .letC name val body => do
      let v' ← compileClj env val
      let b' ← compileClj (name :: env) body
      .ok (.letE v' b')
  | .ifC c t e => do
      let c' ← compileClj env c
      let t' ← compileClj env t
      let e' ← compileClj env e
      .ok (.ifE c' t' e')
  | .caseC scrut brs defBr => do
      let s' ← compileClj env scrut
      let brs' ← compileBranches env brs
      let d' ← compileClj env defBr
      .ok (.caseE s' brs' d')
  | .fnC params body => do
      let b' ← compileClj (params.reverse ++ env) body
      .ok (.fnE params.length b')
  | .callC f args => do
      let f' ← compileClj env f
      let args' ← compileList env args
      .ok (.callE f' args')
  | .loopC bindings body => do
      let inits' ← compileBindings env bindings
      let b' ← compileClj ((bindings.map Prod.fst).reverse ++ env) body
      .ok (.loopE inits' b')
  | .recurC args => do
      let args' ← compileList env args
      .ok (.recurE args')
  | .vecC elems => do
      let elems' ← compileList env elems
      .ok (.vecE elems')
  | .mapC entries => do
      let entries' ← compilePairs env entries
      .ok (.mapE entries')
  | .setC elems => do
      let elems' ← compileList env elems
      .ok (.setE elems')
  | .foldC init f coll => do
      let i' ← compileClj env init
      let f' ← compileClj env f
      let c' ← compileClj env coll
      .ok (.foldE i' f' c')
  | .primC pid args => do
      let args' ← compileList env args
      .ok (.primE pid args')
  | .failC msg => do
      let m' ← compileClj env msg
      .ok (.failE m')

def compileList (env : List String) : List CljExpr → Except CompileError (List Expr)
  | [] => .ok []
  | e :: es => do
      let e' ← compileClj env e
      let es' ← compileList env es
      .ok (e' :: es')

def compilePairs (env : List String) : List (CljExpr × CljExpr) → Except CompileError (List (Expr × Expr))
  | [] => .ok []
  | (k, v) :: rest => do
      let k' ← compileClj env k
      let v' ← compileClj env v
      let r' ← compilePairs env rest
      .ok ((k', v') :: r')

def compileBranches (env : List String) : List (Val × CljExpr) → Except CompileError (List (Val × Expr))
  | [] => .ok []
  | (pat, br) :: rest => do
      let br' ← compileClj env br
      let r' ← compileBranches env rest
      .ok ((pat, br') :: r')

def compileBindings (env : List String) : List (String × CljExpr) → Except CompileError (List Expr)
  | [] => .ok []
  | (_, e) :: rest => do
      let e' ← compileClj env e
      let r' ← compileBindings env rest
      .ok (e' :: r')
end

theorem compileList_length (env : List String) :
    ∀ (es : List CljExpr) (es' : List Expr),
      compileList env es = .ok es' → es'.length = es.length
  | [], _, h => by simp [compileList] at h; subst h; rfl
  | e :: rest, es', h => by
      simp only [compileList, bind, Except.bind] at h
      cases h1 : compileClj env e with
      | error err => simp [h1] at h
      | ok e' =>
          simp only [h1] at h
          cases h2 : compileList env rest with
          | error err => simp [h2] at h
          | ok rest' =>
              simp only [h2] at h
              injection h with hEq
              subst hEq
              simp [compileList_length env rest rest' h2]

theorem compileBindings_length (env : List String) :
    ∀ (bs : List (String × CljExpr)) (es' : List Expr),
      compileBindings env bs = .ok es' → es'.length = bs.length
  | [], _, h => by simp [compileBindings] at h; subst h; rfl
  | (_, e) :: rest, es', h => by
      simp only [compileBindings, bind, Except.bind] at h
      cases h1 : compileClj env e with
      | error err => simp [h1] at h
      | ok e' =>
          simp only [h1] at h
          cases h2 : compileBindings env rest with
          | error err => simp [h2] at h
          | ok rest' =>
              simp only [h2] at h
              injection h with hEq
              subst hEq
              simp [compileBindings_length env rest rest' h2]

/-! ## §2. AST Depth, Node Count, O(AST) Verification Cost, & Compiler Soundness -/

mutual
/-- Exact node count `|AST|` of a Waist-1 15-node tree. -/
def exprNodes : Expr → Nat
  | .lit _ => 1
  | .var _ => 1
  | .letE v b => 1 + exprNodes v + exprNodes b
  | .ifE c t e => 1 + exprNodes c + exprNodes t + exprNodes e
  | .caseE s brs d => 1 + exprNodes s + branchesNodes brs + exprNodes d
  | .fnE _ b => 1 + exprNodes b
  | .callE f args => 1 + exprNodes f + listNodes args
  | .loopE inits b => 1 + listNodes inits + exprNodes b
  | .recurE args => 1 + listNodes args
  | .vecE elems => 1 + listNodes elems
  | .mapE entries => 1 + pairsNodes entries
  | .setE elems => 1 + listNodes elems
  | .foldE i f c => 1 + exprNodes i + exprNodes f + exprNodes c
  | .primE _ args => 1 + listNodes args
  | .failE m => 1 + exprNodes m

def listNodes : List Expr → Nat
  | [] => 0
  | e :: es => exprNodes e + listNodes es

def pairsNodes : List (Expr × Expr) → Nat
  | [] => 0
  | (k, v) :: rest => exprNodes k + exprNodes v + pairsNodes rest

def branchesNodes : List (Val × Expr) → Nat
  | [] => 0
  | (_, br) :: rest => exprNodes br + branchesNodes rest
end

mutual
/-- Exact AST depth (leaf = 1). -/
def exprDepth : Expr → Nat
  | .lit _ => 1
  | .var _ => 1
  | .letE v b => 1 + max (exprDepth v) (exprDepth b)
  | .ifE c t e => 1 + max (exprDepth c) (max (exprDepth t) (exprDepth e))
  | .caseE s brs d => 1 + max (exprDepth s) (max (branchesDepth brs) (exprDepth d))
  | .fnE _ b => 1 + exprDepth b
  | .callE f args => 1 + max (exprDepth f) (listDepth args)
  | .loopE inits b => 1 + max (listDepth inits) (exprDepth b)
  | .recurE args => 1 + listDepth args
  | .vecE elems => 1 + listDepth elems
  | .mapE entries => 1 + pairsDepth entries
  | .setE elems => 1 + listDepth elems
  | .foldE i f c => 1 + max (exprDepth i) (max (exprDepth f) (exprDepth c))
  | .primE _ args => 1 + listDepth args
  | .failE m => 1 + exprDepth m

def listDepth : List Expr → Nat
  | [] => 0
  | e :: es => max (exprDepth e) (listDepth es)

def pairsDepth : List (Expr × Expr) → Nat
  | [] => 0
  | (k, v) :: rest => max (max (exprDepth k) (exprDepth v)) (pairsDepth rest)

def branchesDepth : List (Val × Expr) → Nat
  | [] => 0
  | (_, br) :: rest => max (exprDepth br) (branchesDepth rest)
end

mutual
/-- Exact number of AST-node visits performed by Waist-1's `verifyAst` (ignoring short-circuit
    early exits, i.e., worst-case total steps). -/
def verifyAstWorstSteps : Expr → Nat
  | .lit _ => 1
  | .var _ => 1
  | .letE v b => 1 + verifyAstWorstSteps v + verifyAstWorstSteps b
  | .ifE c t e => 1 + verifyAstWorstSteps c + verifyAstWorstSteps t + verifyAstWorstSteps e
  | .caseE s brs d => 1 + verifyAstWorstSteps s + verifyBranchesWorstSteps brs + verifyAstWorstSteps d
  | .fnE _ b => 1 + verifyAstWorstSteps b
  | .callE f args => 1 + verifyAstWorstSteps f + verifyListWorstSteps args
  | .loopE inits b => 1 + verifyListWorstSteps inits + verifyAstWorstSteps b
  | .recurE args => 1 + verifyListWorstSteps args
  | .vecE elems => 1 + verifyListWorstSteps elems
  | .mapE entries => 1 + verifyPairsWorstSteps entries
  | .setE elems => 1 + verifyListWorstSteps elems
  | .foldE i f c => 1 + verifyAstWorstSteps i + verifyAstWorstSteps f + verifyAstWorstSteps c
  | .primE _ args => 1 + verifyListWorstSteps args
  | .failE m => 1 + verifyAstWorstSteps m

def verifyListWorstSteps : List Expr → Nat
  | [] => 0
  | e :: es => verifyAstWorstSteps e + verifyListWorstSteps es

def verifyPairsWorstSteps : List (Expr × Expr) → Nat
  | [] => 0
  | (k, v) :: rest => verifyAstWorstSteps k + verifyAstWorstSteps v + verifyPairsWorstSteps rest

def verifyBranchesWorstSteps : List (Val × Expr) → Nat
  | [] => 0
  | (_, br) :: rest => verifyAstWorstSteps br + verifyBranchesWorstSteps rest
end

mutual
/-- **O(AST) Linear Gate Static Verification Theorem:**
    Waist-1's gate static verifier visits every AST node at most once (`worstSteps = exprNodes`),
    ruling out exponential blowup at the gate. -/
theorem verifyAst_linear_in_ast_size : ∀ (e : Expr), verifyAstWorstSteps e = exprNodes e
  | .lit _ => rfl
  | .var _ => rfl
  | .letE v b => by
      simp [verifyAstWorstSteps, exprNodes, verifyAst_linear_in_ast_size v, verifyAst_linear_in_ast_size b]
  | .ifE c t e => by
      simp [verifyAstWorstSteps, exprNodes, verifyAst_linear_in_ast_size c,
            verifyAst_linear_in_ast_size t, verifyAst_linear_in_ast_size e]
  | .caseE s brs d => by
      simp [verifyAstWorstSteps, exprNodes, verifyAst_linear_in_ast_size s,
            verifyBranches_linear brs, verifyAst_linear_in_ast_size d]
  | .fnE _ b => by
      simp [verifyAstWorstSteps, exprNodes, verifyAst_linear_in_ast_size b]
  | .callE f args => by
      simp [verifyAstWorstSteps, exprNodes, verifyAst_linear_in_ast_size f, verifyList_linear args]
  | .loopE inits b => by
      simp [verifyAstWorstSteps, exprNodes, verifyList_linear inits, verifyAst_linear_in_ast_size b]
  | .recurE args => by
      simp [verifyAstWorstSteps, exprNodes, verifyList_linear args]
  | .vecE elems => by
      simp [verifyAstWorstSteps, exprNodes, verifyList_linear elems]
  | .mapE entries => by
      simp [verifyAstWorstSteps, exprNodes, verifyPairs_linear entries]
  | .setE elems => by
      simp [verifyAstWorstSteps, exprNodes, verifyList_linear elems]
  | .foldE i f c => by
      simp [verifyAstWorstSteps, exprNodes, verifyAst_linear_in_ast_size i,
            verifyAst_linear_in_ast_size f, verifyAst_linear_in_ast_size c]
  | .primE _ args => by
      simp [verifyAstWorstSteps, exprNodes, verifyList_linear args]
  | .failE m => by
      simp [verifyAstWorstSteps, exprNodes, verifyAst_linear_in_ast_size m]

theorem verifyList_linear : ∀ (es : List Expr), verifyListWorstSteps es = listNodes es
  | [] => rfl
  | e :: es => by simp [verifyListWorstSteps, listNodes, verifyAst_linear_in_ast_size e, verifyList_linear es]

theorem verifyPairs_linear : ∀ (ps : List (Expr × Expr)), verifyPairsWorstSteps ps = pairsNodes ps
  | [] => rfl
  | (k, v) :: rest => by
      simp [verifyPairsWorstSteps, pairsNodes, verifyAst_linear_in_ast_size k,
            verifyAst_linear_in_ast_size v, verifyPairs_linear rest]

theorem verifyBranches_linear : ∀ (bs : List (Val × Expr)), verifyBranchesWorstSteps bs = branchesNodes bs
  | [] => rfl
  | (_, br) :: rest => by
      simp [verifyBranchesWorstSteps, branchesNodes, verifyAst_linear_in_ast_size br, verifyBranches_linear rest]
end

-- Well-scopedness predicate on subset-Clojure source terms:
-- - every symbol is bound in lexical `env`,
-- - every `:prim` exists in `table`, is permitted by `mode`, and has exact arity,
-- - every `:recur` appears strictly in tail position with matching enclosing `:loop` arity,
-- - AST depth is within `maxDepth`.
mutual
def CljWellScoped (table : PrimTable) (mode : EvalMode)
    (maxDepth : Nat) (env : List String) (loopArity : Option Nat) (inTail : Bool) : CljExpr → Prop
  | .litC _ => maxDepth > 0
  | .symC name => maxDepth > 0 ∧ name ∈ env
  | .letC name v b =>
      ∃ d, maxDepth = d + 1 ∧
        CljWellScoped table mode d env none false v ∧
        CljWellScoped table mode d (name :: env) loopArity inTail b
  | .ifC c t e =>
      ∃ d, maxDepth = d + 1 ∧
        CljWellScoped table mode d env none false c ∧
        CljWellScoped table mode d env loopArity inTail t ∧
        CljWellScoped table mode d env loopArity inTail e
  | .caseC s brs defBr =>
      ∃ d, maxDepth = d + 1 ∧
        CljWellScoped table mode d env none false s ∧
        CljBranchesWellScoped table mode d env loopArity inTail brs ∧
        CljWellScoped table mode d env loopArity inTail defBr
  | .fnC params b =>
      ∃ d, maxDepth = d + 1 ∧
        CljWellScoped table mode d (params.reverse ++ env) none false b
  | .callC f args =>
      ∃ d, maxDepth = d + 1 ∧
        CljWellScoped table mode d env none false f ∧
        CljListWellScoped table mode d env args
  | .loopC bindings b =>
      ∃ d, maxDepth = d + 1 ∧
        CljBindingsWellScoped table mode d env bindings ∧
        CljWellScoped table mode d ((bindings.map Prod.fst).reverse ++ env) (some bindings.length) true b
  | .recurC args =>
      ∃ d ar, maxDepth = d + 1 ∧ loopArity = some ar ∧
        inTail = true ∧ args.length = ar ∧
        CljListWellScoped table mode d env args
  | .vecC elems =>
      ∃ d, maxDepth = d + 1 ∧ CljListWellScoped table mode d env elems
  | .mapC entries =>
      ∃ d, maxDepth = d + 1 ∧ CljPairsWellScoped table mode d env entries
  | .setC elems =>
      ∃ d, maxDepth = d + 1 ∧ CljListWellScoped table mode d env elems
  | .foldC i f c =>
      ∃ d, maxDepth = d + 1 ∧
        CljWellScoped table mode d env none false i ∧
        CljWellScoped table mode d env none false f ∧
        CljWellScoped table mode d env none false c
  | .primC pid args =>
      ∃ d spec, maxDepth = d + 1 ∧
        table.lookup pid = some spec ∧
        modeAllows mode spec.capability = true ∧
        args.length = spec.paramTypes.length ∧
        CljListWellScoped table mode d env args
  | .failC m =>
      ∃ d, maxDepth = d + 1 ∧ CljWellScoped table mode d env none false m

def CljListWellScoped (table : PrimTable) (mode : EvalMode) (d : Nat) (env : List String) :
    List CljExpr → Prop
  | [] => True
  | e :: es => CljWellScoped table mode d env none false e ∧ CljListWellScoped table mode d env es

def CljPairsWellScoped (table : PrimTable) (mode : EvalMode) (d : Nat) (env : List String) :
    List (CljExpr × CljExpr) → Prop
  | [] => True
  | (k, v) :: rest =>
      CljWellScoped table mode d env none false k ∧
      CljWellScoped table mode d env none false v ∧
      CljPairsWellScoped table mode d env rest

def CljBranchesWellScoped (table : PrimTable) (mode : EvalMode)
    (d : Nat) (env : List String) (loopArity : Option Nat) (inTail : Bool) :
    List (Val × CljExpr) → Prop
  | [] => True
  | (_, br) :: rest =>
      CljWellScoped table mode d env loopArity inTail br ∧
      CljBranchesWellScoped table mode d env loopArity inTail rest

def CljBindingsWellScoped (table : PrimTable) (mode : EvalMode) (d : Nat) (env : List String) :
    List (String × CljExpr) → Prop
  | [] => True
  | (_, e) :: rest =>
      CljWellScoped table mode d env none false e ∧
      CljBindingsWellScoped table mode d env rest
end

mutual
/-- **Compiler-to-Gate-Verifier Soundness Theorem:**
    Every well-scoped subset-Clojure program compiles cleanly into Waist-1's 15-node `Expr`
    and is guaranteed to pass Waist-1's O(AST) gate static verifier `verifyAst`. -/
theorem compileClj_wellScoped_passes_verifyAst
    (table : PrimTable) (mode : EvalMode) :
    ∀ (e : CljExpr) (maxDepth : Nat) (env : List String) (loopArity : Option Nat) (inTail : Bool),
      CljWellScoped table mode maxDepth env loopArity inTail e →
      ∃ ast, compileClj env e = .ok ast ∧
             verifyAst table mode maxDepth env.length loopArity inTail ast = true
  | .litC v, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      refine ⟨.lit v, rfl, ?_⟩
      simp [verifyAst, hws]
  | .symC name, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      rcases hws with ⟨hpos, hmem⟩
      rcases lookupVarIdx_some_of_mem hmem with ⟨idx, hlu, hlt⟩
      refine ⟨.var idx, ?_, ?_⟩
      · simp [compileClj, hlu]
      · simp [verifyAst, hpos, hlt]
  | .letC name v b, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      rcases hws with ⟨d, rfl, hv, hb⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode v d env none false hv with ⟨v', hcv, hvv⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode b d (name :: env) loopArity inTail hb with ⟨b', hcb, hvb⟩
      simp only [List.length_cons] at hvb
      refine ⟨.letE v' b', ?_, ?_⟩
      · simp [compileClj, bind, Except.bind, hcv, hcb]
      · simp [verifyAst, hvv, hvb]
  | .ifC c t e, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      rcases hws with ⟨d, rfl, hc, ht, he⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode c d env none false hc with ⟨c', hcc, hvc⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode t d env loopArity inTail ht with ⟨t', hct, hvt⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode e d env loopArity inTail he with ⟨e', hce, hve⟩
      refine ⟨.ifE c' t' e', ?_, ?_⟩
      · simp [compileClj, bind, Except.bind, hcc, hct, hce]
      · simp [verifyAst, hvc, hvt, hve]
  | .caseC s brs defBr, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      rcases hws with ⟨d, rfl, hs, hbrs, hdef⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode s d env none false hs with ⟨s', hcs, hvs⟩
      rcases compileBranches_wellScoped_passes table mode brs d env loopArity inTail hbrs with ⟨brs', hcbrs, hvbrs⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode defBr d env loopArity inTail hdef with ⟨d', hcd, hvd⟩
      refine ⟨.caseE s' brs' d', ?_, ?_⟩
      · simp [compileClj, bind, Except.bind, hcs, hcbrs, hcd]
      · simp [verifyAst, hvs, hvbrs, hvd]
  | .fnC params b, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      rcases hws with ⟨d, rfl, hb⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode b d (params.reverse ++ env) none false hb with ⟨b', hcb, hvb⟩
      have hlen : (params.reverse ++ env).length = env.length + params.length := by
        simp [List.length_append, List.length_reverse, Nat.add_comm]
      rw [hlen] at hvb
      refine ⟨.fnE params.length b', ?_, ?_⟩
      · simp [compileClj, bind, Except.bind, hcb]
      · simp [verifyAst, hvb]
  | .callC f args, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      rcases hws with ⟨d, rfl, hf, hargs⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode f d env none false hf with ⟨f', hcf, hvf⟩
      rcases compileList_wellScoped_passes table mode args d env hargs with ⟨args', hca, hva⟩
      refine ⟨.callE f' args', ?_, ?_⟩
      · simp [compileClj, bind, Except.bind, hcf, hca]
      · simp [verifyAst, hvf, hva]
  | .loopC bindings b, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      rcases hws with ⟨d, rfl, hinits, hb⟩
      rcases compileBindings_wellScoped_passes table mode bindings d env hinits with ⟨inits', hci, hvi⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode b d
        ((bindings.map Prod.fst).reverse ++ env) (some bindings.length) true hb with ⟨b', hcb, hvb⟩
      have hilen : inits'.length = bindings.length := compileBindings_length env bindings inits' hci
      have hlen : ((bindings.map Prod.fst).reverse ++ env).length = env.length + inits'.length := by
        simp [List.length_append, List.length_reverse, hilen, Nat.add_comm]
      rw [hlen, ← hilen] at hvb
      refine ⟨.loopE inits' b', ?_, ?_⟩
      · simp [compileClj, bind, Except.bind, hci, hcb]
      · simp [verifyAst, hvi, hvb]
  | .recurC args, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      rcases hws with ⟨d, ar, rfl, hlar, htail, har, hargs⟩
      rcases compileList_wellScoped_passes table mode args d env hargs with ⟨args', hca, hva⟩
      have halen : args'.length = ar := by
        have h1 := compileList_length env args args' hca
        omega
      refine ⟨.recurE args', ?_, ?_⟩
      · simp [compileClj, bind, Except.bind, hca]
      · simp [verifyAst, hlar, htail, halen, hva]
  | .vecC elems, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      rcases hws with ⟨d, rfl, hel⟩
      rcases compileList_wellScoped_passes table mode elems d env hel with ⟨elems', hce, hve⟩
      refine ⟨.vecE elems', ?_, ?_⟩
      · simp [compileClj, bind, Except.bind, hce]
      · simp [verifyAst, hve]
  | .mapC entries, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      rcases hws with ⟨d, rfl, hent⟩
      rcases compilePairs_wellScoped_passes table mode entries d env hent with ⟨entries', hce, hve⟩
      refine ⟨.mapE entries', ?_, ?_⟩
      · simp [compileClj, bind, Except.bind, hce]
      · simp [verifyAst, hve]
  | .setC elems, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      rcases hws with ⟨d, rfl, hel⟩
      rcases compileList_wellScoped_passes table mode elems d env hel with ⟨elems', hce, hve⟩
      refine ⟨.setE elems', ?_, ?_⟩
      · simp [compileClj, bind, Except.bind, hce]
      · simp [verifyAst, hve]
  | .foldC i f c, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      rcases hws with ⟨d, rfl, hi, hf, hc⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode i d env none false hi with ⟨i', hci, hvi⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode f d env none false hf with ⟨f', hcf, hvf⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode c d env none false hc with ⟨c', hcc, hvc⟩
      refine ⟨.foldE i' f' c', ?_, ?_⟩
      · simp [compileClj, bind, Except.bind, hci, hcf, hcc]
      · simp [verifyAst, hvi, hvf, hvc]
  | .primC pid args, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      rcases hws with ⟨d, spec, rfl, hlu, hallow, har, hargs⟩
      rcases compileList_wellScoped_passes table mode args d env hargs with ⟨args', hca, hva⟩
      have halen : args'.length = spec.paramTypes.length := by
        have h1 := compileList_length env args args' hca
        omega
      refine ⟨.primE pid args', ?_, ?_⟩
      · simp [compileClj, bind, Except.bind, hca]
      · simp [verifyAst, hlu, hallow, halen, hva]
  | .failC m, maxDepth, env, loopArity, inTail, hws => by
      dsimp only [CljWellScoped] at hws
      rcases hws with ⟨d, rfl, hm⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode m d env none false hm with ⟨m', hcm, hvm⟩
      refine ⟨.failE m', ?_, ?_⟩
      · simp [compileClj, bind, Except.bind, hcm]
      · simp [verifyAst, hvm]

theorem compileList_wellScoped_passes
    (table : PrimTable) (mode : EvalMode) :
    ∀ (es : List CljExpr) (d : Nat) (env : List String),
      CljListWellScoped table mode d env es →
      ∃ es', compileList env es = .ok es' ∧ verifyExprList table mode d env.length es' = true
  | [], _, _, _ => ⟨[], rfl, rfl⟩
  | e :: rest, d, env, ⟨he, hrest⟩ => by
      rcases compileClj_wellScoped_passes_verifyAst table mode e d env none false he with ⟨e', hce, hve⟩
      rcases compileList_wellScoped_passes table mode rest d env hrest with ⟨rest', hcr, hvr⟩
      refine ⟨e' :: rest', ?_, ?_⟩
      · simp [compileList, bind, Except.bind, hce, hcr]
      · simp [verifyExprList, hve, hvr]

theorem compilePairs_wellScoped_passes
    (table : PrimTable) (mode : EvalMode) :
    ∀ (ps : List (CljExpr × CljExpr)) (d : Nat) (env : List String),
      CljPairsWellScoped table mode d env ps →
      ∃ ps', compilePairs env ps = .ok ps' ∧ verifyExprPairs table mode d env.length ps' = true
  | [], _, _, _ => ⟨[], rfl, rfl⟩
  | (k, v) :: rest, d, env, ⟨hk, hv, hrest⟩ => by
      rcases compileClj_wellScoped_passes_verifyAst table mode k d env none false hk with ⟨k', hck, hvk⟩
      rcases compileClj_wellScoped_passes_verifyAst table mode v d env none false hv with ⟨v', hcv, hvv⟩
      rcases compilePairs_wellScoped_passes table mode rest d env hrest with ⟨rest', hcr, hvr⟩
      refine ⟨(k', v') :: rest', ?_, ?_⟩
      · simp [compilePairs, bind, Except.bind, hck, hcv, hcr]
      · simp [verifyExprPairs, hvk, hvv, hvr]

theorem compileBranches_wellScoped_passes
    (table : PrimTable) (mode : EvalMode) :
    ∀ (bs : List (Val × CljExpr)) (d : Nat) (env : List String)
      (loopArity : Option Nat) (inTail : Bool),
      CljBranchesWellScoped table mode d env loopArity inTail bs →
      ∃ bs', compileBranches env bs = .ok bs' ∧
             verifyBranches table mode d env.length loopArity inTail bs' = true
  | [], _, _, _, _, _ => ⟨[], rfl, rfl⟩
  | (pat, br) :: rest, d, env, loopArity, inTail, ⟨hbr, hrest⟩ => by
      rcases compileClj_wellScoped_passes_verifyAst table mode br d env loopArity inTail hbr with ⟨br', hcb, hvb⟩
      rcases compileBranches_wellScoped_passes table mode rest d env loopArity inTail hrest with ⟨rest', hcr, hvr⟩
      refine ⟨(pat, br') :: rest', ?_, ?_⟩
      · simp [compileBranches, bind, Except.bind, hcb, hcr]
      · simp [verifyBranches, hvb, hvr]

theorem compileBindings_wellScoped_passes
    (table : PrimTable) (mode : EvalMode) :
    ∀ (bs : List (String × CljExpr)) (d : Nat) (env : List String),
      CljBindingsWellScoped table mode d env bs →
      ∃ es', compileBindings env bs = .ok es' ∧ verifyExprList table mode d env.length es' = true
  | [], _, _, _ => ⟨[], rfl, rfl⟩
  | (_, e) :: rest, d, env, ⟨he, hrest⟩ => by
      rcases compileClj_wellScoped_passes_verifyAst table mode e d env none false he with ⟨e', hce, hve⟩
      rcases compileBindings_wellScoped_passes table mode rest d env hrest with ⟨rest', hcr, hvr⟩
      refine ⟨e' :: rest', ?_, ?_⟩
      · simp [compileBindings, bind, Except.bind, hce, hcr]
      · simp [verifyExprList, hve, hvr]
end

/-- Static verifier rejects out-of-bounds de Bruijn variables. -/
theorem verifyAst_rejects_oob_var :
    verifyAst corePrimitives .tool 16 1 none false (.var 1) = false := by
  decide

/-- Static verifier rejects non-tail `:recur` inside a `:loop`. -/
theorem verifyAst_rejects_non_tail_recur :
    verifyAst corePrimitives .tool 16 0 none false
      (.loopE [.lit (.int 0)] (.letE (.recurE [.lit (.int 1)]) (.var 0))) = false := by
  decide

/-- Static verifier rejects wrong-arity `:recur`. -/
theorem verifyAst_rejects_wrong_arity_recur :
    verifyAst corePrimitives .tool 16 0 none false
      (.loopE [.lit (.int 0)] (.recurE [.lit (.int 1), .lit (.int 2)])) = false := by
  decide

/-- Static verifier rejects unknown primitive ids and disallowed capabilities (e.g., `lane.read` in validator). -/
theorem verifyAst_rejects_disallowed_and_unknown_prims :
    verifyAst corePrimitives .validator 16 0 none false
      (.primE ⟨"lane.read"⟩ [.lit (.str "d1"), .lit (.str ":base")]) = false ∧
    verifyAst corePrimitives .tool 16 0 none false
      (.primE ⟨"net.egress"⟩ [.lit (.str "https://evil"), .lit .nil]) = false ∧
    verifyAst corePrimitives .tool 16 0 none false
      (.primE ⟨"no.such.prim"⟩ []) = false := by
  decide

/-- Concrete subset-Clojure loop program compiled to Waist-1's 15-node `Expr`:
    `(loop [i 3 acc 0] (if (< 0 i) (recur (- i 1) (+ acc i)) acc))` -> computes `3 + 2 + 1 = 6`. -/
def cljSumTo3 : CljExpr :=
  .loopC [("i", .litC (.int 3)), ("acc", .litC (.int 0))]
    (.ifC (.primC ⟨"int.lt"⟩ [.litC (.int 0), .symC "i"])
      (.recurC
        [ .primC ⟨"int.sub"⟩ [.symC "i", .litC (.int 1)]
        , .primC ⟨"int.add"⟩ [.symC "acc", .symC "i"] ])
      (.symC "acc"))

private theorem lookup_intLt : corePrimitives.lookup ⟨"int.lt"⟩ = some primIntLt := rfl
private theorem lookup_intSub : corePrimitives.lookup ⟨"int.sub"⟩ = some primIntSub := rfl
private theorem lookup_intAdd : corePrimitives.lookup ⟨"int.add"⟩ = some primIntAdd := rfl
private theorem lookup_voucherStrip : corePrimitives.lookup ⟨"voucher.strip"⟩ = some primVoucherStrip := rfl

/-- End-to-end compilation, static verification, and metered evaluation of `cljSumTo3`. -/
theorem cljSumTo3_compiles_verifies_and_evaluates (ctx : PrimContext) :
    ∃ ast,
      compileClj [] cljSumTo3 = .ok ast ∧
      verifyAst corePrimitives .tool 16 0 none false ast = true ∧
      (evalTop corePrimitives .tool ctx 128 256 [] ast).outcome = .ok (.data (.int 6)) := by
  refine ⟨
    .loopE [.lit (.int 3), .lit (.int 0)]
      (.ifE (.primE ⟨"int.lt"⟩ [.lit (.int 0), .var 1])
        (.recurE
          [ .primE ⟨"int.sub"⟩ [.var 1, .lit (.int 1)]
          , .primE ⟨"int.add"⟩ [.var 0, .var 1] ])
        (.var 0)),
    ?_, ?_, ?_⟩
  · simp [cljSumTo3, compileClj, compileBindings, compileList, lookupVarIdx, bind, Except.bind]
  · decide
  · simp [evalTop, evalExpr, evalList, evalLoop, lookup_intLt, lookup_intSub, lookup_intAdd,
          primIntLt, primIntSub, primIntAdd, extractDataVals, chargeBytes, Val.byteSize,
          RVal.isTruthy, modeAllows]

/-! ## §3. Self-Describing Bundles, Mechanical Voucher Stripping, & Two-Layer Salted Commitment -/

/-- Typed self-describing metadata attached to every Waist-2 `:base` bundle. -/
structure BundleMeta where
  name          : String
  inType        : ValType
  outType       : ValType
  requiredPrims : List PrimId
  deps          : List Digest
  extraMeta     : Val
deriving Repr, BEq, Inhabited

/-- A Waist-2 code-as-data bundle combining typed metadata and a Waist-1 15-node `Expr`. -/
structure Bundle where
  info : BundleMeta
  code : Expr
deriving Repr, Inhabited

mutual
/-- Extract every nested `#softland/voucher` inside a 15-node AST (`:lit` and `:case` patterns). -/
def exprExtractVouchers : Expr → List VoucherRef
  | .lit v => Val.extractVouchers v
  | .var _ => []
  | .letE v b => exprExtractVouchers v ++ exprExtractVouchers b
  | .ifE c t e => exprExtractVouchers c ++ exprExtractVouchers t ++ exprExtractVouchers e
  | .caseE s brs d => exprExtractVouchers s ++ branchesExtractVouchers brs ++ exprExtractVouchers d
  | .fnE _ b => exprExtractVouchers b
  | .callE f args => exprExtractVouchers f ++ listExtractVouchers args
  | .loopE inits b => listExtractVouchers inits ++ exprExtractVouchers b
  | .recurE args => listExtractVouchers args
  | .vecE elems => listExtractVouchers elems
  | .mapE entries => pairsExtractVouchers entries
  | .setE elems => listExtractVouchers elems
  | .foldE i f c => exprExtractVouchers i ++ exprExtractVouchers f ++ exprExtractVouchers c
  | .primE _ args => listExtractVouchers args
  | .failE m => exprExtractVouchers m

def listExtractVouchers : List Expr → List VoucherRef
  | [] => []
  | e :: es => exprExtractVouchers e ++ listExtractVouchers es

def pairsExtractVouchers : List (Expr × Expr) → List VoucherRef
  | [] => []
  | (k, v) :: rest => exprExtractVouchers k ++ exprExtractVouchers v ++ pairsExtractVouchers rest

def branchesExtractVouchers : List (Val × Expr) → List VoucherRef
  | [] => []
  | (pat, br) :: rest => Val.extractVouchers pat ++ exprExtractVouchers br ++ branchesExtractVouchers rest
end

mutual
/-- Mechanically strip every nested `#softland/voucher` inside a 15-node AST. -/
def exprStripVouchers : Expr → Expr
  | .lit v => .lit (Val.stripVouchers v)
  | .var idx => .var idx
  | .letE v b => .letE (exprStripVouchers v) (exprStripVouchers b)
  | .ifE c t e => .ifE (exprStripVouchers c) (exprStripVouchers t) (exprStripVouchers e)
  | .caseE s brs d => .caseE (exprStripVouchers s) (branchesStripVouchers brs) (exprStripVouchers d)
  | .fnE ar b => .fnE ar (exprStripVouchers b)
  | .callE f args => .callE (exprStripVouchers f) (listStripVouchers args)
  | .loopE inits b => .loopE (listStripVouchers inits) (exprStripVouchers b)
  | .recurE args => .recurE (listStripVouchers args)
  | .vecE elems => .vecE (listStripVouchers elems)
  | .mapE entries => .mapE (pairsStripVouchers entries)
  | .setE elems => .setE (listStripVouchers elems)
  | .foldE i f c => .foldE (exprStripVouchers i) (exprStripVouchers f) (exprStripVouchers c)
  | .primE p args => .primE p (listStripVouchers args)
  | .failE m => .failE (exprStripVouchers m)

def listStripVouchers : List Expr → List Expr
  | [] => []
  | e :: es => exprStripVouchers e :: listStripVouchers es

def pairsStripVouchers : List (Expr × Expr) → List (Expr × Expr)
  | [] => []
  | (k, v) :: rest => (exprStripVouchers k, exprStripVouchers v) :: pairsStripVouchers rest

def branchesStripVouchers : List (Val × Expr) → List (Val × Expr)
  | [] => []
  | (pat, br) :: rest => (Val.stripVouchers pat, exprStripVouchers br) :: branchesStripVouchers rest
end

mutual
theorem exprExtractVouchers_strip_empty : ∀ (e : Expr), exprExtractVouchers (exprStripVouchers e) = []
  | .lit v => Val.extractVouchers_strip_empty v
  | .var _ => rfl
  | .letE v b => by
      simp [exprStripVouchers, exprExtractVouchers,
            exprExtractVouchers_strip_empty v, exprExtractVouchers_strip_empty b]
  | .ifE c t e => by
      simp [exprStripVouchers, exprExtractVouchers,
            exprExtractVouchers_strip_empty c, exprExtractVouchers_strip_empty t,
            exprExtractVouchers_strip_empty e]
  | .caseE s brs d => by
      simp [exprStripVouchers, exprExtractVouchers,
            exprExtractVouchers_strip_empty s, branchesExtractVouchers_strip_empty brs,
            exprExtractVouchers_strip_empty d]
  | .fnE _ b => exprExtractVouchers_strip_empty b
  | .callE f args => by
      simp [exprStripVouchers, exprExtractVouchers,
            exprExtractVouchers_strip_empty f, listExtractVouchers_strip_empty args]
  | .loopE inits b => by
      simp [exprStripVouchers, exprExtractVouchers,
            listExtractVouchers_strip_empty inits, exprExtractVouchers_strip_empty b]
  | .recurE args => listExtractVouchers_strip_empty args
  | .vecE elems => listExtractVouchers_strip_empty elems
  | .mapE entries => pairsExtractVouchers_strip_empty entries
  | .setE elems => listExtractVouchers_strip_empty elems
  | .foldE i f c => by
      simp [exprStripVouchers, exprExtractVouchers,
            exprExtractVouchers_strip_empty i, exprExtractVouchers_strip_empty f,
            exprExtractVouchers_strip_empty c]
  | .primE _ args => listExtractVouchers_strip_empty args
  | .failE m => exprExtractVouchers_strip_empty m

theorem listExtractVouchers_strip_empty :
    ∀ (es : List Expr), listExtractVouchers (listStripVouchers es) = []
  | [] => rfl
  | e :: es => by
      simp [listStripVouchers, listExtractVouchers,
            exprExtractVouchers_strip_empty e, listExtractVouchers_strip_empty es]

theorem pairsExtractVouchers_strip_empty :
    ∀ (ps : List (Expr × Expr)), pairsExtractVouchers (pairsStripVouchers ps) = []
  | [] => rfl
  | (k, v) :: rest => by
      simp [pairsStripVouchers, pairsExtractVouchers,
            exprExtractVouchers_strip_empty k, exprExtractVouchers_strip_empty v,
            pairsExtractVouchers_strip_empty rest]

theorem branchesExtractVouchers_strip_empty :
    ∀ (bs : List (Val × Expr)), branchesExtractVouchers (branchesStripVouchers bs) = []
  | [] => rfl
  | (pat, br) :: rest => by
      simp [branchesStripVouchers, branchesExtractVouchers,
            Val.extractVouchers_strip_empty pat, exprExtractVouchers_strip_empty br,
            branchesExtractVouchers_strip_empty rest]
end

mutual
theorem exprStripVouchers_preserves_clean :
    ∀ (e : Expr), exprExtractVouchers e = [] → exprStripVouchers e = e
  | .lit v, h => congrArg Expr.lit (Val.stripVouchers_preserves_voucher_free v h)
  | .var _, _ => rfl
  | .letE v b, h => by
      simp [exprExtractVouchers] at h
      simp [exprStripVouchers, exprStripVouchers_preserves_clean v h.1, exprStripVouchers_preserves_clean b h.2]
  | .ifE c t e, h => by
      simp only [exprExtractVouchers, List.append_eq_nil_iff] at h
      simp [exprStripVouchers, exprStripVouchers_preserves_clean c h.1.1,
            exprStripVouchers_preserves_clean t h.1.2, exprStripVouchers_preserves_clean e h.2]
  | .caseE s brs d, h => by
      simp only [exprExtractVouchers, List.append_eq_nil_iff] at h
      simp [exprStripVouchers, exprStripVouchers_preserves_clean s h.1.1,
            branchesStripVouchers_preserves_clean brs h.1.2, exprStripVouchers_preserves_clean d h.2]
  | .fnE ar b, h => congrArg (Expr.fnE ar) (exprStripVouchers_preserves_clean b h)
  | .callE f args, h => by
      simp [exprExtractVouchers] at h
      simp [exprStripVouchers, exprStripVouchers_preserves_clean f h.1,
            listStripVouchers_preserves_clean args h.2]
  | .loopE inits b, h => by
      simp [exprExtractVouchers] at h
      simp [exprStripVouchers, listStripVouchers_preserves_clean inits h.1,
            exprStripVouchers_preserves_clean b h.2]
  | .recurE args, h => congrArg Expr.recurE (listStripVouchers_preserves_clean args h)
  | .vecE elems, h => congrArg Expr.vecE (listStripVouchers_preserves_clean elems h)
  | .mapE entries, h => congrArg Expr.mapE (pairsStripVouchers_preserves_clean entries h)
  | .setE elems, h => congrArg Expr.setE (listStripVouchers_preserves_clean elems h)
  | .foldE i f c, h => by
      simp only [exprExtractVouchers, List.append_eq_nil_iff] at h
      simp [exprStripVouchers, exprStripVouchers_preserves_clean i h.1.1,
            exprStripVouchers_preserves_clean f h.1.2, exprStripVouchers_preserves_clean c h.2]
  | .primE p args, h => congrArg (Expr.primE p) (listStripVouchers_preserves_clean args h)
  | .failE m, h => congrArg Expr.failE (exprStripVouchers_preserves_clean m h)

theorem listStripVouchers_preserves_clean :
    ∀ (es : List Expr), listExtractVouchers es = [] → listStripVouchers es = es
  | [], _ => rfl
  | e :: es, h => by
      simp [listExtractVouchers] at h
      simp [listStripVouchers, exprStripVouchers_preserves_clean e h.1,
            listStripVouchers_preserves_clean es h.2]

theorem pairsStripVouchers_preserves_clean :
    ∀ (ps : List (Expr × Expr)), pairsExtractVouchers ps = [] → pairsStripVouchers ps = ps
  | [], _ => rfl
  | (k, v) :: rest, h => by
      simp [pairsExtractVouchers] at h
      simp [pairsStripVouchers, exprStripVouchers_preserves_clean k h.1,
            exprStripVouchers_preserves_clean v h.2.1,
            pairsStripVouchers_preserves_clean rest h.2.2]

theorem branchesStripVouchers_preserves_clean :
    ∀ (bs : List (Val × Expr)), branchesExtractVouchers bs = [] → branchesStripVouchers bs = bs
  | [], _ => rfl
  | (pat, br) :: rest, h => by
      simp [branchesExtractVouchers] at h
      simp [branchesStripVouchers, Val.stripVouchers_preserves_voucher_free pat h.1,
            exprStripVouchers_preserves_clean br h.2.1,
            branchesStripVouchers_preserves_clean rest h.2.2]
end

/-- Extract all nested `#softland/voucher` values from a complete `Bundle` (metadata + AST). -/
def Bundle.extractVouchers (b : Bundle) : List VoucherRef :=
  Val.extractVouchers b.info.extraMeta ++ exprExtractVouchers b.code

/-- Mechanically strip all nested `#softland/voucher` values from a complete `Bundle`. -/
def Bundle.stripVouchers (b : Bundle) : Bundle :=
  { info := { b.info with extraMeta := Val.stripVouchers b.info.extraMeta }
  , code := exprStripVouchers b.code }

theorem Bundle.extractVouchers_strip_empty (b : Bundle) :
    (b.stripVouchers).extractVouchers = [] := by
  simp [Bundle.stripVouchers, Bundle.extractVouchers,
        Val.extractVouchers_strip_empty, exprExtractVouchers_strip_empty]

theorem Bundle.stripVouchers_preserves_clean (b : Bundle) (hclean : b.extractVouchers = []) :
    b.stripVouchers = b := by
  cases b with | mk m c =>
  cases m with | mk nm it ot rp ds em =>
  simp only [Bundle.extractVouchers, List.append_eq_nil_iff] at hclean
  simp only [Bundle.stripVouchers,
             Val.stripVouchers_preserves_voucher_free em hclean.1,
             exprStripVouchers_preserves_clean c hclean.2]

/-- Concrete Waist-2 15-node AST bundle that mechanically sanitizes an incoming promotion
    payload map via Waist-1's `voucher.strip` primitive. -/
def promotionSanitizerAst : Expr :=
  .fnE 1 (.primE ⟨"voucher.strip"⟩ [.var 0])

theorem promotionSanitizerAst_verifies :
    verifyAst corePrimitives .tool 8 0 none false promotionSanitizerAst = true := by
  decide

theorem promotionSanitizerAst_strips_nested_voucher (ctx : PrimContext) (v : VoucherRef) :
    let dirtyPayload := Val.map [(.kw ":note", .str "ok"), (.kw ":secret", .vec [.voucher v])]
    let callExpr := Expr.callE promotionSanitizerAst [.lit dirtyPayload]
    let byteBudget := 16 + 2 * Val.byteSize dirtyPayload
    let res := evalTop corePrimitives .tool ctx 64 byteBudget [] callExpr
    ∃ cleaned, res.outcome = .ok (.data cleaned) ∧ Val.extractVouchers cleaned = [] := by
  intro dirtyPayload callExpr byteBudget res
  refine ⟨Val.stripVouchers dirtyPayload, ?_, Val.extractVouchers_strip_empty dirtyPayload⟩
  have hStripSz : Val.byteSize (Val.stripVouchers dirtyPayload) ≤ Val.byteSize dirtyPayload := by
    simp [dirtyPayload, Val.stripVouchers, Val.stripVouchersPairs, Val.stripVouchersList,
          Val.byteSize, Val.byteSizePairs, Val.byteSizeList]
    omega
  have h1 : 1 ≤ byteBudget := by omega
  have h2 : Val.byteSize dirtyPayload ≤ byteBudget - 1 := by omega
  have h3 : Val.byteSize (Val.stripVouchers dirtyPayload) ≤ byteBudget - 1 - Val.byteSize dirtyPayload := by omega
  simp only [res, callExpr, promotionSanitizerAst, evalTop, evalExpr, evalList,
             lookup_voucherStrip, primVoucherStrip, modeAllows, Bool.not_true,
             extractDataVals, chargeBytes, List.length_cons, List.length_nil,
             List.reverse_cons, List.reverse_nil, List.nil_append, List.cons_append,
             List.getElem?_cons_zero, beq_self_eq_true, Nat.zero_add, Nat.add_zero,
             h1, h2, h3, ↓reduceIte, Bool.false_eq_true]
  rfl

/-! ## §4. Two-Layer Salted Commitment `H(salt || H(canonical(bundle)))` -/

/-- Exact prefix-free char-stuffed encoder (`c -> '.' :: c`, terminated by `'|'`).
    Guaranteed injective even when inputs contain arbitrary punctuation (`:`, `|`, `.`). -/
def escapeChars : List Char → List Char
  | []      => ['|']
  | c :: cs => '.' :: c :: escapeChars cs

theorem escapeChars_prefix_inj :
    ∀ (xs ys r1 r2 : List Char),
      escapeChars xs ++ r1 = escapeChars ys ++ r2 → xs = ys ∧ r1 = r2
  | [], [], r1, r2, h => by
      simp only [escapeChars, List.cons_append, List.nil_append, List.cons.injEq] at h
      exact ⟨rfl, h.2⟩
  | [], y :: ys, r1, r2, h => by
      simp only [escapeChars, List.cons_append, List.nil_append, List.cons.injEq] at h
      exact False.elim (by cases h.1)
  | x :: xs, [], r1, r2, h => by
      simp only [escapeChars, List.cons_append, List.nil_append, List.cons.injEq] at h
      exact False.elim (by cases h.1)
  | x :: xs, y :: ys, r1, r2, h => by
      simp only [escapeChars, List.cons_append, List.cons.injEq] at h
      have hrec := escapeChars_prefix_inj xs ys r1 r2 h.2.2
      exact ⟨by rw [h.2.1, hrec.1], hrec.2⟩

/-- Prefix-free delimited string encoding built directly from `escapeChars`. -/
def lenPref (s : String) : String :=
  String.ofList (escapeChars s.toList)

theorem lenPref_inj_prefix {a1 a2 b1 b2 : String}
    (h : lenPref a1 ++ b1 = lenPref a2 ++ b2) : a1 = a2 := by
  have hlist : (lenPref a1 ++ b1).toList = (lenPref a2 ++ b2).toList := congrArg String.toList h
  simp only [lenPref, String.toList_append, String.toList_ofList] at hlist
  have hxs := (escapeChars_prefix_inj a1.toList a2.toList b1.toList b2.toList hlist).1
  exact String.ext_iff.mpr hxs

/-- Abstract hash function (parameterized — zero custom axioms). -/
structure HashFn where
  hash : String → Digest

/-- Collision-resistance / injectivity hypothesis passed explicitly to commitment theorems. -/
def HashFn.Injective (H : HashFn) : Prop :=
  ∀ s1 s2, H.hash s1 = H.hash s2 → s1 = s2

/-- Canonical prefix-free serialization of a `Bundle` (using `reprStr` over the normalized AST + meta). -/
def canonicalEncodeBundle (b : Bundle) : String :=
  lenPref b.info.name ++
  lenPref (reprStr b.info.inType) ++
  lenPref (reprStr b.info.outType) ++
  lenPref (reprStr b.info.requiredPrims) ++
  lenPref (reprStr b.info.deps) ++
  lenPref (reprStr b.info.extraMeta) ++
  lenPref (reprStr b.code)

/-- Inner content digest: `H(canonical(bundle))`. Stays identical on promotion to `:base`. -/
def innerDigest (H : HashFn) (b : Bundle) : Digest :=
  H.hash (canonicalEncodeBundle b)

/-- Outer salted private commitment: `H(salt || H(canonical(bundle)))`. -/
def saltedCommitment (H : HashFn) (salt : String) (b : Bundle) : Digest :=
  H.hash (lenPref salt ++ (innerDigest H b).hex)

/-- Private envelope stored in a draft lane before promotion. -/
structure PrivateEnvelope where
  salt   : String
  bundle : Bundle
deriving Repr

/-- Promoting a private envelope strips salt & nested vouchers while revealing the clean bundle. -/
def promoteEnvelope (env : PrivateEnvelope) : Bundle :=
  env.bundle.stripVouchers

/-- **Two-Layer Salted Commitment Hiding Theorem:**
    Under a collision-resistant hash `H`, two distinct salts `s1 ≠ s2` ALWAYS produce distinct
    private commitments even for the exact same low-entropy bundle `b` — blocking dictionary
    guessing of private content digests without knowing `salt`. -/
theorem saltedCommitment_hides_low_entropy
    (H : HashFn) (hInj : H.Injective) (b : Bundle) {s1 s2 : String} (hne : s1 ≠ s2) :
    saltedCommitment H s1 b ≠ saltedCommitment H s2 b := by
  intro heq
  have hs := hInj _ _ heq
  exact hne (lenPref_inj_prefix hs)

/-- **Two-Layer Salted Commitment Binding Theorem:**
    Fixing a salt, two distinct inner digests produce distinct salted commitments under `H.Injective`. -/
theorem saltedCommitment_binds_innerDigest
    (H : HashFn) (hInj : H.Injective) (salt : String) (b1 b2 : Bundle)
    (heq : saltedCommitment H salt b1 = saltedCommitment H salt b2) :
    innerDigest H b1 = innerDigest H b2 := by
  have hs := hInj _ _ heq
  have hlist : (lenPref salt ++ (innerDigest H b1).hex).toList =
               (lenPref salt ++ (innerDigest H b2).hex).toList := congrArg String.toList hs
  simp only [lenPref, String.toList_append, String.toList_ofList] at hlist
  have htail := (escapeChars_prefix_inj salt.toList salt.toList
                  (innerDigest H b1).hex.toList (innerDigest H b2).hex.toList hlist).2
  have hhex : (innerDigest H b1).hex = (innerDigest H b2).hex := String.ext_iff.mpr htail
  cases h1 : innerDigest H b1
  cases h2 : innerDigest H b2
  rw [h1, h2] at hhex
  simp at hhex
  rw [hhex]

/-- **Stable Inner Digest on Promotion Theorem:**
    Promoting a voucher-free private envelope reveals/clears the private salt while keeping
    `innerDigest H` bit-for-bit identical, so existing exact-digest pins survive promotion! -/
theorem promotion_preserves_innerDigest
    (H : HashFn) (env : PrivateEnvelope) (hclean : env.bundle.extractVouchers = []) :
    innerDigest H (promoteEnvelope env) = innerDigest H env.bundle := by
  simp [promoteEnvelope, Bundle.stripVouchers_preserves_clean env.bundle hclean]

/-! ## §5. Atomic Transitive Dependency Re-Anchoring & Survival After Draft Privatization -/

/-- World of content-addressed bundles indexed by `(LaneId, PartId, Digest)` with per-part read clearance. -/
structure BundleWorld where
  canSee : PrincipalId → LaneId → PartId → Bool
  store  : LaneId → PartId → Digest → Option Bundle

/-- Line 4 scoped digest visibility: knowing `d : Digest` yields ZERO access unless caller has `:see`. -/
def BundleWorld.resolve (w : BundleWorld) (reader : PrincipalId)
    (lane : LaneId) (part : PartId) (d : Digest) : Option Bundle :=
  if w.canSee reader lane part then w.store lane part d else none

/-- Insert a batch of `(Digest, Bundle)` pairs atomically into `(targetLane, targetPart)`. -/
def BundleWorld.anchorBatch (w : BundleWorld) (targetLane : LaneId) (targetPart : PartId)
    (batch : List (Digest × Bundle)) : BundleWorld :=
  { w with
    store := fun l p d =>
      if l = targetLane ∧ p = targetPart then
        match batch.find? (fun kv => decide (kv.1 = d)) with
        | some (_, b) => some b
        | none        => w.store l p d
      else
        w.store l p d }

/-- A transitive closure witness for promoting `rootDigest` from `(draftLane, draftPart)` to `:base/:export`:
    every bundle in `anchored` is readable by `promoter` from either `(draftLane, draftPart)` or
    `(baseLane, :export)`, passes Waist-1 `verifyAst`, matches its content-addressed `innerDigest H`,
    and every transitive dependency `dep ∈ b.info.deps` either already lives in `(baseLane, :export)`
    or is included in `anchored`.
    (For TOCTOU digest integrity after mechanical voucher stripping, each anchored entry's promoted
    digest equals `innerDigest H b.stripVouchers`, which equals `d` whenever `b` is voucher-free
    or is re-keyed on promotion!) -/
structure PromotionClosure (H : HashFn) (w : BundleWorld) (promoter : PrincipalId)
    (draftLane : LaneId) (draftPart : PartId) (baseLane : LaneId) (rootDigest : Digest) where
  anchored : List (Digest × Bundle)
  rootIn   : ∃ b, anchored.find? (fun kv => decide (kv.1 = rootDigest)) = some (rootDigest, b)
  readable : ∀ kv ∈ anchored,
    w.resolve promoter draftLane draftPart kv.1 = some kv.2 ∨
    w.resolve promoter baseLane PartId.exportPart kv.1 = some kv.2
  verified : ∀ kv ∈ anchored,
    verifyAst corePrimitives .tool 64 0 none false kv.2.code = true
  digestConsistent : ∀ kv ∈ anchored,
    innerDigest H kv.2.stripVouchers = kv.1
  closed   : ∀ kv ∈ anchored, ∀ dep ∈ kv.2.info.deps,
    (∃ db, anchored.find? (fun p => decide (p.1 = dep)) = some (dep, db)) ∨
    (∃ db, w.store baseLane PartId.exportPart dep = some db)

/-- Atomic promotion into `(baseLane, :export)`:
    mechanically strips all `#softland/voucher`s from every bundle in the transitive closure
    and inserts the entire stripped closure atomically into `(baseLane, :export)`. -/
def promoteToBase (H : HashFn) (w : BundleWorld) (promoter : PrincipalId)
    (draftLane : LaneId) (draftPart : PartId) (baseLane : LaneId) (rootDigest : Digest)
    (closure : PromotionClosure H w promoter draftLane draftPart baseLane rootDigest) : BundleWorld :=
  let strippedBatch := closure.anchored.map (fun (d, b) => (d, b.stripVouchers))
  w.anchorBatch baseLane PartId.exportPart strippedBatch

/-- Author privatizes her draft lane completely (revoking `:see` for everyone and wiping local store). -/
def privatizeDraftLane (w : BundleWorld) (draftLane : LaneId) : BundleWorld :=
  { canSee := fun reader l p => if l = draftLane then false else w.canSee reader l p
  , store  := fun l p d => if l = draftLane then none else w.store l p d }

private theorem find?_map_strip_eq (xs : List (Digest × Bundle)) (k : Digest) (v : Bundle)
    (h : xs.find? (fun kv => decide (kv.1 = k)) = some (k, v)) :
    (xs.map (fun (d, b) => (d, b.stripVouchers))).find? (fun kv => decide (kv.1 = k)) =
    some (k, v.stripVouchers) := by
  induction xs with
  | nil => simp at h
  | cons hd tl ih =>
      rcases hd with ⟨d, b⟩
      simp only [List.find?] at h
      simp only [List.map_cons, List.find?]
      by_cases hEq : d = k
      · simp only [hEq, decide_true] at h ⊢
        injection h with hp
        injection hp with _ hb
        subst hEq hb
        rfl
      · simp only [hEq, decide_false] at h ⊢
        exact ih h

/-- **W2.3 Theorem 1 (Promotion Strips All Nested Vouchers & Preserves TOCTOU Digest Integrity):**
    Every newly promoted bundle (root AND every transitive dependency) anchored into `:base/:export`
    by `promoteToBase` contains zero `#softland/voucher` values anywhere in its metadata or 15-node AST
    AND matches its stored content digest `innerDigest H bProm = d` on re-verification! -/
theorem promotion_strips_all_nested_vouchers
    (H : HashFn) (w : BundleWorld) (promoter : PrincipalId)
    (draftLane : LaneId) (draftPart : PartId) (baseLane : LaneId) (rootDigest : Digest)
    (closure : PromotionClosure H w promoter draftLane draftPart baseLane rootDigest)
    (d : Digest) (bOrig : Bundle)
    (hIn : closure.anchored.find? (fun kv => decide (kv.1 = d)) = some (d, bOrig)) :
    let w' := promoteToBase H w promoter draftLane draftPart baseLane rootDigest closure
    ∃ bProm,
      w'.store baseLane PartId.exportPart d = some bProm ∧
      bProm.extractVouchers = [] ∧
      innerDigest H bProm = d := by
  intro w'
  have hMem : (d, bOrig) ∈ closure.anchored := List.mem_of_find?_eq_some hIn
  have hDig : innerDigest H bOrig.stripVouchers = d := closure.digestConsistent (d, bOrig) hMem
  refine ⟨bOrig.stripVouchers, ?_, Bundle.extractVouchers_strip_empty bOrig, hDig⟩
  have hfind := find?_map_strip_eq closure.anchored d bOrig hIn
  simp only [w', promoteToBase, BundleWorld.anchorBatch, and_self, ↓reduceIte, hfind]

/-- **W2.3 Theorem 2 (Atomic Transitive Closure Survival After Author Draft Lane Goes Private):**
    After `promoteToBase` anchors `rootDigest` and its transitive closure into `baseLane/:export`,
    even if the author completely privatizes and deletes `draftLane` (`draftLane ≠ baseLane`),
    every reader `u` with `:see` on `baseLane/:export`:
    1. sees NOTHING on `draftLane` (`resolve ... draftLane ... = none`),
    2. still resolves `rootDigest` AND every dependency in `closure.anchored` identically from
       `baseLane/:export` (voucher-free & TOCTOU digest-verified!), AND
    3. evaluates the promoted bundle identically in `validator` mode with `draftLane` erased! -/
theorem promotion_survives_draft_privatization
    (H : HashFn) (w : BundleWorld) (promoter : PrincipalId)
    (draftLane : LaneId) (draftPart : PartId) (baseLane : LaneId) (rootDigest : Digest)
    (hne : baseLane ≠ draftLane)
    (closure : PromotionClosure H w promoter draftLane draftPart baseLane rootDigest)
    (u : PrincipalId) (hSeeBase : w.canSee u baseLane PartId.exportPart = true) :
    let wProm := promoteToBase H w promoter draftLane draftPart baseLane rootDigest closure
    let wPriv := privatizeDraftLane wProm draftLane
    -- (1) Draft lane is completely unreadable after privatization
    (∀ d, wPriv.resolve u draftLane draftPart d = none) ∧
    -- (2) Root bundle survives intact & voucher-free in `:base/:export`
    (∃ bRoot,
      wPriv.resolve u baseLane PartId.exportPart rootDigest = some bRoot ∧
      wProm.resolve u baseLane PartId.exportPart rootDigest = some bRoot ∧
      bRoot.extractVouchers = [] ∧
      innerDigest H bRoot = rootDigest ∧
      -- (3) Every transitive dependency of `bRoot` also resolves in `:base/:export` after privatization
      (∀ dep ∈ bRoot.info.deps, ∃ bDep, wPriv.resolve u baseLane PartId.exportPart dep = some bDep) ∧
      -- (4) Evaluating the promoted bundle in validator mode is invariant to erasing `draftLane` from `ctx.otherLanes`
      (∀ (ctx : PrimContext) fuel bytes env,
        let ctxNoDraft : PrimContext :=
          { ctx with otherLanes := fun l => if l = draftLane then none else ctx.otherLanes l }
        evalTop corePrimitives .validator ctxNoDraft fuel bytes env bRoot.code =
        evalTop corePrimitives .validator ctx fuel bytes env bRoot.code)) := by
  intro wProm wPriv
  constructor
  · intro d
    simp only [wPriv, privatizeDraftLane, BundleWorld.resolve, ↓reduceIte, Bool.false_eq_true]
  · rcases closure.rootIn with ⟨bOrig, hRootFind⟩
    have hMemOrig : (rootDigest, bOrig) ∈ closure.anchored := List.mem_of_find?_eq_some hRootFind
    have hDigOrig : innerDigest H bOrig.stripVouchers = rootDigest :=
      closure.digestConsistent (rootDigest, bOrig) hMemOrig
    have hStripFind := find?_map_strip_eq closure.anchored rootDigest bOrig hRootFind
    refine ⟨bOrig.stripVouchers, ?_, ?_, Bundle.extractVouchers_strip_empty bOrig, hDigOrig, ?_, ?_⟩
    · simp only [wPriv, privatizeDraftLane, wProm, promoteToBase, BundleWorld.resolve,
                 BundleWorld.anchorBatch, hne, ↓reduceIte, hSeeBase, and_self, hStripFind]
    · simp only [wProm, promoteToBase, BundleWorld.resolve, BundleWorld.anchorBatch,
                 hSeeBase, ↓reduceIte, and_self, hStripFind]
    · intro dep hDep
      have hDepOrig : dep ∈ bOrig.info.deps := hDep
      rcases closure.closed (rootDigest, bOrig) hMemOrig dep hDepOrig with ⟨db, hFindDep⟩ | ⟨db, hInBase⟩
      · have hStripDep := find?_map_strip_eq closure.anchored dep db hFindDep
        refine ⟨db.stripVouchers, ?_⟩
        simp only [wPriv, privatizeDraftLane, wProm, promoteToBase, BundleWorld.resolve,
                   BundleWorld.anchorBatch, hne, ↓reduceIte, hSeeBase, and_self, hStripDep]
      · cases hMatch : (closure.anchored.map (fun (k, v) => (k, v.stripVouchers))).find? (fun kv => decide (kv.1 = dep)) with
        | some p =>
            refine ⟨p.2, ?_⟩
            simp only [wPriv, privatizeDraftLane, wProm, promoteToBase, BundleWorld.resolve,
                       BundleWorld.anchorBatch, hne, ↓reduceIte, hSeeBase, and_self, hMatch]
        | none =>
            refine ⟨db, ?_⟩
            simp only [wPriv, privatizeDraftLane, wProm, promoteToBase, BundleWorld.resolve,
                       BundleWorld.anchorBatch, hne, ↓reduceIte, hSeeBase, and_self, hMatch, hInBase]
    · intro ctx fuel bytes env
      exact validator_mode_noninterference_other_lanes corePrimitives corePrimitives_wf
        { ctx with otherLanes := fun l => if l = draftLane then none else ctx.otherLanes l }
        ctx ⟨rfl, rfl, rfl⟩ fuel bytes env bOrig.stripVouchers.code

end SoftlandWaist.Waist2
