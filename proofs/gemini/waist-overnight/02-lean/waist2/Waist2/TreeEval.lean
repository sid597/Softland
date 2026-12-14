/-
  Waist2/TreeEval.lean
  Minimal 15-node tagged-tree deterministic dual-budget metered evaluator +
  1 explicitly separated ExtraOp (`extraEval`), small-step frame-stack semantics:
    - Size-proportional CPU `fuel` metering (`stepFuel`: `1 + valSize` on `pair`,
      `eq`, `host`, AST `decodeExpr`, and `+1` per nested `extraEval` level —
      zero `O(fuel^2)` nesting amplification!),
    - Explicit `byteBudget` / `valSize` allocation cap (`stepBytes` / `.outOfBytes`),
    - Explicit `div-by-zero` error (matching JVM/Clojure semantics, `W2-12`),
    - Pure read-free `extraEval` sandbox (`env.pureSandbox`, zero exfiltration, `W2-6`).

  Proves all evaluator meta-theorems:
    - Determinism, zero-fuel termination, exact fuel & byte bounds, dual-budget
      monotonicity, all-budget uniqueness,
    - Universal bounded allocation (`eval_valSize_bounded`) & pair-bomb closure
      (`eval_pair_bomb_blocked`), plus the contrast theorem proving why a
      step-only meter without `byteBudget` is vulnerable to an `O(k)`-fuel `2^k`
      heap bomb (`step_only_meter_vulnerable_to_exp_bomb`),
    - Universal `extraEval` pure-sandbox non-exfiltration
      (`extraEval_pure_sandbox_nonexfiltration`),
    - Line-4 world non-interference (`eval_world_noninterference`), `S33`
      refused-act isolation (`eval_refused_act_invisible`), and cross-lane
      key-shadowing immunity,
    - Exact AST round-trip (`decodeExpr_encodeExpr`),
    - Compositional frame-polymorphic `StepsTo` / `EvalTo` / `LoopTo` library.

  Pure Lean 4 (no Mathlib, no axioms, no sorry, no native_decide).
-/

import Waist2.Env

namespace Waist2

/-! ## AST Definition: 15 Core General-Purpose Nodes + 1 Explicit `extraEval` -/

/-- Minimal tagged-tree AST:
    - Nodes 1–15 are genuinely general-purpose core nodes (no domain mega-ops).
    - Node 16 (`extraEval`) is explicitly separated as the single ExtraOp required
      for in-medium dynamic evaluation of reified AST bundles (W2.5 Bucket-3
      falsification and W2.7 receipt recomputation). -/
inductive Expr where
  | lit       (v : Val)                                           --  1
  | var       (x : String)                                        --  2
  | letE      (x : String) (rhs : Expr) (body : Expr)             --  3
  | ifE       (cond : Expr) (thenE : Expr) (elseE : Expr)         --  4
  | pair      (a : Expr) (b : Expr)                               --  5
  | fst       (e : Expr)                                          --  6
  | snd       (e : Expr)                                          --  7
  | tagOf     (e : Expr)                                          --  8
  | eq        (a : Expr) (b : Expr)                               --  9
  | le        (a : Expr) (b : Expr)                               -- 10
  | add       (a : Expr) (b : Expr)                               -- 11
  | sub       (a : Expr) (b : Expr)                               -- 12
  | div       (a : Expr) (b : Expr)                               -- 13
  | loop      (init : Expr) (stateVar : String) (stepE : Expr)    -- 14
  | host      (h : HostHook) (arg : Expr)                         -- 15
  -- Explicitly separated ExtraOp (#16): pure sandboxed metered eval of reified AST
  | extraEval (codeE : Expr) (inputE : Expr) (subFuelE : Expr)    -- 16 (ExtraOp)
  deriving DecidableEq, Repr

/-! ## Reified AST Encoding / Decoding (`Expr ↔ Val`) -/

def encodeExpr : Expr → Val
  | .lit v => .pair (.str "lit") v
  | .var x => .pair (.str "var") (.str x)
  | .letE x e1 e2 => .pair (.str "letE") (.pair (.str x) (.pair (encodeExpr e1) (encodeExpr e2)))
  | .ifE c t e => .pair (.str "ifE") (.pair (encodeExpr c) (.pair (encodeExpr t) (encodeExpr e)))
  | .pair a b => .pair (.str "pair") (.pair (encodeExpr a) (encodeExpr b))
  | .fst e => .pair (.str "fst") (encodeExpr e)
  | .snd e => .pair (.str "snd") (encodeExpr e)
  | .tagOf e => .pair (.str "tagOf") (encodeExpr e)
  | .eq a b => .pair (.str "eq") (.pair (encodeExpr a) (encodeExpr b))
  | .le a b => .pair (.str "le") (.pair (encodeExpr a) (encodeExpr b))
  | .add a b => .pair (.str "add") (.pair (encodeExpr a) (encodeExpr b))
  | .sub a b => .pair (.str "sub") (.pair (encodeExpr a) (encodeExpr b))
  | .div a b => .pair (.str "div") (.pair (encodeExpr a) (encodeExpr b))
  | .loop init sv st => .pair (.str "loop") (.pair (encodeExpr init) (.pair (.str sv) (encodeExpr st)))
  | .host h arg => .pair (.str "host") (.pair (.str h.toName) (encodeExpr arg))
  | .extraEval c i f => .pair (.str "extraEval") (.pair (encodeExpr c) (.pair (encodeExpr i) (encodeExpr f)))

def decodeExpr : Val → Option Expr
  | .pair (.str "lit") v => some (.lit v)
  | .pair (.str "var") (.str x) => some (.var x)
  | .pair (.str "letE") (.pair (.str x) (.pair e1 e2)) => do
      let d1 ← decodeExpr e1
      let d2 ← decodeExpr e2
      pure (.letE x d1 d2)
  | .pair (.str "ifE") (.pair c (.pair t e)) => do
      let dc ← decodeExpr c
      let dt ← decodeExpr t
      let de ← decodeExpr e
      pure (.ifE dc dt de)
  | .pair (.str "pair") (.pair a b) => do
      let da ← decodeExpr a
      let db ← decodeExpr b
      pure (.pair da db)
  | .pair (.str "fst") e => do
      let de ← decodeExpr e
      pure (.fst de)
  | .pair (.str "snd") e => do
      let de ← decodeExpr e
      pure (.snd de)
  | .pair (.str "tagOf") e => do
      let de ← decodeExpr e
      pure (.tagOf de)
  | .pair (.str "eq") (.pair a b) => do
      let da ← decodeExpr a
      let db ← decodeExpr b
      pure (.eq da db)
  | .pair (.str "le") (.pair a b) => do
      let da ← decodeExpr a
      let db ← decodeExpr b
      pure (.le da db)
  | .pair (.str "add") (.pair a b) => do
      let da ← decodeExpr a
      let db ← decodeExpr b
      pure (.add da db)
  | .pair (.str "sub") (.pair a b) => do
      let da ← decodeExpr a
      let db ← decodeExpr b
      pure (.sub da db)
  | .pair (.str "div") (.pair a b) => do
      let da ← decodeExpr a
      let db ← decodeExpr b
      pure (.div da db)
  | .pair (.str "loop") (.pair init (.pair (.str sv) st)) => do
      let di ← decodeExpr init
      let ds ← decodeExpr st
      pure (.loop di sv ds)
  | .pair (.str "host") (.pair (.str hName) arg) => do
      let h ← HostHook.ofName hName
      let da ← decodeExpr arg
      pure (.host h da)
  | .pair (.str "extraEval") (.pair c (.pair i f)) => do
      let dc ← decodeExpr c
      let di ← decodeExpr i
      let df ← decodeExpr f
      pure (.extraEval dc di df)
  | _ => none

theorem decodeExpr_encodeExpr (e : Expr) : decodeExpr (encodeExpr e) = some e := by
  induction e with
  | lit v => rfl
  | var x => rfl
  | letE x e1 e2 ih1 ih2 => simp [encodeExpr, decodeExpr, ih1, ih2]
  | ifE c t e ihc iht ihe => simp [encodeExpr, decodeExpr, ihc, iht, ihe]
  | pair a b iha ihb => simp [encodeExpr, decodeExpr, iha, ihb]
  | fst e ih => simp [encodeExpr, decodeExpr, ih]
  | snd e ih => simp [encodeExpr, decodeExpr, ih]
  | tagOf e ih => simp [encodeExpr, decodeExpr, ih]
  | eq a b iha ihb => simp [encodeExpr, decodeExpr, iha, ihb]
  | le a b iha ihb => simp [encodeExpr, decodeExpr, iha, ihb]
  | add a b iha ihb => simp [encodeExpr, decodeExpr, iha, ihb]
  | sub a b iha ihb => simp [encodeExpr, decodeExpr, iha, ihb]
  | div a b iha ihb => simp [encodeExpr, decodeExpr, iha, ihb]
  | loop i sv s ihi ihs => simp [encodeExpr, decodeExpr, ihi, ihs]
  | host h a iha => simp [encodeExpr, decodeExpr, HostHook.ofName_toName, iha]
  | extraEval c i f ihc ihi ihf => simp [encodeExpr, decodeExpr, ihc, ihi, ihf]

/-! ## AST Census / Audit Helpers -/

namespace Expr

/-- Does an AST tree use the explicitly separated ExtraOp `extraEval`? -/
def usesExtraEval : Expr → Bool
  | .lit _ | .var _ => false
  | .letE _ a b | .pair a b | .eq a b | .le a b | .add a b | .sub a b | .div a b | .loop a _ b =>
      usesExtraEval a || usesExtraEval b
  | .ifE c t e => usesExtraEval c || usesExtraEval t || usesExtraEval e
  | .fst e | .snd e | .tagOf e | .host _ e => usesExtraEval e
  | .extraEval _ _ _ => true

/-- Collect deduplicated `HostHook`s referenced anywhere in an AST tree. -/
def usedHooks : Expr → List HostHook
  | .lit _ | .var _ => []
  | .letE _ a b | .pair a b | .eq a b | .le a b | .add a b | .sub a b | .div a b | .loop a _ b =>
      (usedHooks a ++ usedHooks b).eraseDups
  | .ifE c t e => (usedHooks c ++ usedHooks t ++ usedHooks e).eraseDups
  | .fst e | .snd e | .tagOf e => usedHooks e
  | .host h e => (h :: usedHooks e).eraseDups
  | .extraEval c i f => (usedHooks c ++ usedHooks i ++ usedHooks f).eraseDups

/-- Count total AST nodes (tree-shape static size measure). -/
def nodeCount : Expr → Nat
  | .lit _ | .var _ => 1
  | .letE _ a b | .pair a b | .eq a b | .le a b | .add a b | .sub a b | .div a b | .loop a _ b =>
      1 + nodeCount a + nodeCount b
  | .ifE c t e => 1 + nodeCount c + nodeCount t + nodeCount e
  | .fst e | .snd e | .tagOf e | .host _ e => 1 + nodeCount e
  | .extraEval c i f => 1 + nodeCount c + nodeCount i + nodeCount f

end Expr

/-! ## Local Environment & Small-Step Dual-Budget Machine -/

abbrev Locals := List (String × Val)

def lookupLocal (x : String) : Locals → Option Val
  | [] => none
  | (k, v) :: rest => if k == x then some v else lookupLocal x rest

theorem lookupLocal_head (x : String) (v : Val) (rest : Locals) :
    lookupLocal x ((x, v) :: rest) = some v := by
  simp [lookupLocal]

theorem lookupLocal_cons_ne {x y : String} (hne : (y == x) = false) (v : Val) (rest : Locals) :
    lookupLocal x ((y, v) :: rest) = lookupLocal x rest := by
  simp [lookupLocal, hne]

/-- Execute a Waist-1 `HostHook` purely against `EvalEnv`. -/
def execHost (env : EvalEnv) (h : HostHook) (arg : Val) : Except String Val :=
  match h with
  | .readSlice =>
    match env.readView arg with
    | some v => .ok (.pair (.bool true) v)
    | none   => .ok (.pair (.bool false) .nil)
  | .corePrimitives =>
    .ok (Val.ofStrList env.corePrims)
  | .digest =>
    .ok (.str (env.hashFn arg))
  | .verifySeal =>
    match arg with
    | .pair payload (.str sealTag) => .ok (.bool (env.verifySealFn payload sealTag))
    | _ => .error "verifySeal-expected-(payload,sealTag)"
  | .inspectVoucher =>
    match arg with
    | .voucher vd => .ok (.pair (.bool true) (Val.ofVoucherData vd))
    | _           => .ok (.pair (.bool false) .nil)

/-- Continuation frames for the deterministic small-step tree machine. -/
inductive Frame where
  | letBody    (x : String) (body : Expr) (loc : Locals)
  | ifBranch   (thenE : Expr) (elseE : Expr) (loc : Locals)
  | pairL      (b : Expr) (loc : Locals)
  | pairR      (va : Val)
  | fstF
  | sndF
  | tagOfF
  | eqL        (b : Expr) (loc : Locals)
  | eqR        (va : Val)
  | leL        (b : Expr) (loc : Locals)
  | leR        (va : Val)
  | addL       (b : Expr) (loc : Locals)
  | addR       (va : Val)
  | subL       (b : Expr) (loc : Locals)
  | subR       (va : Val)
  | divL       (b : Expr) (loc : Locals)
  | divR       (va : Val)
  | loopInit   (sv : String) (stepE : Expr) (loc : Locals)
  | loopStep   (sv : String) (stepE : Expr) (loc : Locals)
  | hostF      (h : HostHook)
  | extraEval1 (inputE : Expr) (subFuelE : Expr) (loc : Locals)
  | extraEval2 (codeVal : Val) (subFuelE : Expr) (loc : Locals)
  | extraEval3 (codeVal : Val) (inputVal : Val)
  deriving DecidableEq, Repr

/-- Machine configuration: evaluating an expression, returning a value to the
    continuation stack, or executing a pure read-free `extraEval` sub-configuration. -/
inductive Config where
  | eval (e : Expr) (loc : Locals) (stack : List Frame)
  | ret  (v : Val)  (stack : List Frame)
  | sub  (subFuel : Nat) (inner : Config) (outerStack : List Frame)
  deriving DecidableEq, Repr

inductive StepResult where
  | done (v : Val)
  | cont (cfg : Config)
  | err  (msg : String)
  deriving DecidableEq, Repr

/-- Per-step size-proportional CPU fuel cost (`W2-2` fix, always `≥ 1`):
    - `pair`: charges `(Val.pair va vb).valSize = 1 + va.valSize + vb.valSize`.
    - `eq`: charges `1 + va.valSize + vb.valSize` (no 1-fuel `O(2^k)` CPU bomb).
    - `host` (`digest`, `verifySeal`, `readSlice`, `inspectVoucher`, `corePrimitives`):
      charges `1 + argVal.valSize`.
    - `extraEval` AST decode: charges `1 + codeVal.valSize`.
    - `.sub`: charges `1 + stepFuel env.pureSandbox inner` (eliminates `O(fuel^2)`
      nested `extraEval` amplification!). -/
def stepFuel (env : EvalEnv) : Config → Nat
  | .eval _ _ _ => 1
  | .ret _ [] => 1
  | .ret vb (.pairR va :: _) => (Val.pair va vb).valSize
  | .ret vb (.eqR va :: _) => 1 + va.valSize + vb.valSize
  | .ret argVal (.hostF _ :: _) => 1 + argVal.valSize
  | .ret (.nat _) (.extraEval3 codeVal _ :: _) => 1 + codeVal.valSize
  | .sub subFuel inner _ =>
      let ikf := stepFuel env.pureSandbox inner
      if subFuel < ikf then 1 else 1 + ikf
  | .ret _ (_ :: _) => 1

theorem stepFuel_pos (env : EvalEnv) : ∀ (cfg : Config), 1 ≤ stepFuel env cfg
  | .eval _ _ _ => Nat.le_refl 1
  | .ret _ [] => Nat.le_refl 1
  | .ret vb (.pairR va :: _) => Val.valSize_pos (.pair va vb)
  | .ret vb (.eqR va :: _) => by simp only [stepFuel]; omega
  | .ret argVal (.hostF _ :: _) => by simp only [stepFuel]; omega
  | .ret (.nat _) (.extraEval3 codeVal _ :: _) => by simp only [stepFuel]; omega
  | .ret .nil (.extraEval3 _ _ :: _) | .ret (.bool _) (.extraEval3 _ _ :: _)
  | .ret (.str _) (.extraEval3 _ _ :: _) | .ret (.pair _ _) (.extraEval3 _ _ :: _)
  | .ret (.voucher _) (.extraEval3 _ _ :: _) => Nat.le_refl 1
  | .ret _ (.letBody _ _ _ :: _) | .ret _ (.ifBranch _ _ _ :: _) | .ret _ (.pairL _ _ :: _)
  | .ret _ (.fstF :: _) | .ret _ (.sndF :: _) | .ret _ (.tagOfF :: _) | .ret _ (.eqL _ _ :: _)
  | .ret _ (.leL _ _ :: _) | .ret _ (.leR _ :: _) | .ret _ (.addL _ _ :: _)
  | .ret _ (.addR _ :: _) | .ret _ (.subL _ _ :: _) | .ret _ (.subR _ :: _)
  | .ret _ (.divL _ _ :: _) | .ret _ (.divR _ :: _) | .ret _ (.loopInit _ _ _ :: _)
  | .ret _ (.loopStep _ _ _ :: _) | .ret _ (.extraEval1 _ _ _ :: _)
  | .ret _ (.extraEval2 _ _ _ :: _) => Nat.le_refl 1
  | .sub subFuel inner _ => by
      simp only [stepFuel]
      split
      · exact Nat.le_refl 1
      · omega

/-- Single deterministic small step:
    - `div` by `0` faults cleanly with `.err "div-by-zero"` (`W2-12`).
    - `.sub` executes strictly in `env.pureSandbox` (`readView = fun _ => none`,
      `W2-6`) and checks `subFuel < stepFuel env.pureSandbox inner`. -/
def step (env : EvalEnv) : Config → StepResult
  | .eval (.lit v) _ fs =>
      .cont (.ret v fs)
  | .eval (.var x) loc fs =>
      match lookupLocal x loc with
      | some v => .cont (.ret v fs)
      | none   => .err ("unbound-var:" ++ x)
  | .eval (.letE x rhs body) loc fs =>
      .cont (.eval rhs loc (.letBody x body loc :: fs))
  | .eval (.ifE c t e) loc fs =>
      .cont (.eval c loc (.ifBranch t e loc :: fs))
  | .eval (.pair a b) loc fs =>
      .cont (.eval a loc (.pairL b loc :: fs))
  | .eval (.fst e) loc fs =>
      .cont (.eval e loc (.fstF :: fs))
  | .eval (.snd e) loc fs =>
      .cont (.eval e loc (.sndF :: fs))
  | .eval (.tagOf e) loc fs =>
      .cont (.eval e loc (.tagOfF :: fs))
  | .eval (.eq a b) loc fs =>
      .cont (.eval a loc (.eqL b loc :: fs))
  | .eval (.le a b) loc fs =>
      .cont (.eval a loc (.leL b loc :: fs))
  | .eval (.add a b) loc fs =>
      .cont (.eval a loc (.addL b loc :: fs))
  | .eval (.sub a b) loc fs =>
      .cont (.eval a loc (.subL b loc :: fs))
  | .eval (.div a b) loc fs =>
      .cont (.eval a loc (.divL b loc :: fs))
  | .eval (.loop init sv stepE) loc fs =>
      .cont (.eval init loc (.loopInit sv stepE loc :: fs))
  | .eval (.host h arg) loc fs =>
      .cont (.eval arg loc (.hostF h :: fs))
  | .eval (.extraEval c i f) loc fs =>
      .cont (.eval c loc (.extraEval1 i f loc :: fs))
  | .ret v [] =>
      .done v
  | .ret v (.letBody x body loc :: fs) =>
      .cont (.eval body ((x, v) :: loc) fs)
  | .ret (.bool true) (.ifBranch t _ loc :: fs) =>
      .cont (.eval t loc fs)
  | .ret (.bool false) (.ifBranch _ e loc :: fs) =>
      .cont (.eval e loc fs)
  | .ret _ (.ifBranch _ _ _ :: _) =>
      .err "if-expected-bool"
  | .ret va (.pairL b loc :: fs) =>
      .cont (.eval b loc (.pairR va :: fs))
  | .ret vb (.pairR va :: fs) =>
      .cont (.ret (.pair va vb) fs)
  | .ret (.pair a _) (.fstF :: fs) =>
      .cont (.ret a fs)
  | .ret _ (.fstF :: _) =>
      .err "fst-expected-pair"
  | .ret (.pair _ b) (.sndF :: fs) =>
      .cont (.ret b fs)
  | .ret _ (.sndF :: _) =>
      .err "snd-expected-pair"
  | .ret v (.tagOfF :: fs) =>
      .cont (.ret (.str v.tagName) fs)
  | .ret va (.eqL b loc :: fs) =>
      .cont (.eval b loc (.eqR va :: fs))
  | .ret vb (.eqR va :: fs) =>
      .cont (.ret (.bool (va == vb)) fs)
  | .ret va (.leL b loc :: fs) =>
      .cont (.eval b loc (.leR va :: fs))
  | .ret (.nat b) (.leR (.nat a) :: fs) =>
      .cont (.ret (.bool (decide (a ≤ b))) fs)
  | .ret _ (.leR _ :: _) =>
      .err "le-expected-nat"
  | .ret va (.addL b loc :: fs) =>
      .cont (.eval b loc (.addR va :: fs))
  | .ret (.nat b) (.addR (.nat a) :: fs) =>
      .cont (.ret (.nat (a + b)) fs)
  | .ret _ (.addR _ :: _) =>
      .err "add-expected-nat"
  | .ret va (.subL b loc :: fs) =>
      .cont (.eval b loc (.subR va :: fs))
  | .ret (.nat b) (.subR (.nat a) :: fs) =>
      .cont (.ret (.nat (a - b)) fs)
  | .ret _ (.subR _ :: _) =>
      .err "sub-expected-nat"
  | .ret va (.divL b loc :: fs) =>
      .cont (.eval b loc (.divR va :: fs))
  | .ret (.nat 0) (.divR (.nat _) :: _) =>
      .err "div-by-zero"
  | .ret (.nat (b + 1)) (.divR (.nat a) :: fs) =>
      .cont (.ret (.nat (a / (b + 1))) fs)
  | .ret _ (.divR _ :: _) =>
      .err "div-expected-nat"
  | .ret st (.loopInit sv stepE loc :: fs) =>
      .cont (.eval stepE ((sv, st) :: loc) (.loopStep sv stepE loc :: fs))
  | .ret (.pair (.bool true) nextSt) (.loopStep sv stepE loc :: fs) =>
      .cont (.eval stepE ((sv, nextSt) :: loc) (.loopStep sv stepE loc :: fs))
  | .ret (.pair (.bool false) res) (.loopStep _ _ _ :: fs) =>
      .cont (.ret res fs)
  | .ret _ (.loopStep _ _ _ :: _) =>
      .err "loop-expected-(bool,val)"
  | .ret argVal (.hostF h :: fs) =>
      match execHost env h argVal with
      | .ok v    => .cont (.ret v fs)
      | .error m => .err m
  | .ret codeVal (.extraEval1 inputE subFuelE loc :: fs) =>
      .cont (.eval inputE loc (.extraEval2 codeVal subFuelE loc :: fs))
  | .ret inputVal (.extraEval2 codeVal subFuelE loc :: fs) =>
      .cont (.eval subFuelE loc (.extraEval3 codeVal inputVal :: fs))
  | .ret (.nat subFuel) (.extraEval3 codeVal inputVal :: fs) =>
      match decodeExpr codeVal with
      | some innerE => .cont (.sub subFuel (.eval innerE [("input", inputVal)] []) fs)
      | none        => .cont (.ret (.pair (.str "err") (.str "invalid-ast")) fs)
  | .ret _ (.extraEval3 _ _ :: _) =>
      .err "extraEval-expected-nat-fuel"
  | .sub subFuel inner outerStack =>
      let ikf := stepFuel env.pureSandbox inner
      if subFuel < ikf then
        .cont (.ret (.pair (.str "out-of-fuel") .nil) outerStack)
      else
        match step env.pureSandbox inner with
        | .done v      => .cont (.ret (.pair (.str "ok") v) outerStack)
        | .cont inner' => .cont (.sub (subFuel - ikf) inner' outerStack)
        | .err msg     => .cont (.ret (.pair (.str "err") (.str msg)) outerStack)

/-- Exact per-step allocation byte cost (`W2-2` fix): every value newly created
    or returned by `lit`, `pair`, `tagOf`, `host`, or `extraEval` pays its exact
    serialized `valSize` against `byteBudget`! -/
def stepBytes (env : EvalEnv) : Config → Nat
  | .eval (.lit v) _ _ => v.valSize
  | .ret vb (.pairR va :: _) => (Val.pair va vb).valSize
  | .ret v (.tagOfF :: _) => (Val.str v.tagName).valSize
  | .ret argVal (.hostF h :: _) =>
      match execHost env h argVal with
      | .ok vr   => vr.valSize
      | .error _ => 0
  | .ret (.nat _) (.extraEval3 codeVal _ :: _) =>
      match decodeExpr codeVal with
      | some _ => 0
      | none   => (Val.pair (.str "err") (.str "invalid-ast")).valSize
  | .sub subFuel inner _ =>
      if subFuel < stepFuel env.pureSandbox inner then
        (Val.pair (.str "out-of-fuel") .nil).valSize
      else
        match step env.pureSandbox inner with
        | .done v  => (Val.pair (.str "ok") v).valSize
        | .cont _  => stepBytes env.pureSandbox inner
        | .err msg => (Val.pair (.str "err") (.str msg)).valSize
  | _ => 0

/-- Outcome of dual-budget (CPU fuel + allocation byteBudget) metered evaluation. -/
inductive EvalResult where
  | ok         (val : Val) (fuelLeft : Nat) (bytesLeft : Nat)
  | outOfFuel
  | outOfBytes
  | err        (msg : String)
  deriving DecidableEq, Repr

/-- Purely structurally recursive dual-budget metered execution engine.
    `wait` counts down `kf - 1` ticks of a multi-fuel step so recursion is 100%
    structural on `fuel : Nat` (fast in `#eval` AND kernel reduction) while
    charging exact `stepFuel env cfg` and `stepBytes env cfg`. -/
def runWait : Nat → Nat → Nat → EvalEnv → Config → EvalResult
  | 0, _, _, _, _ => .outOfFuel
  | fuel + 1, 0, bytes, env, cfg =>
      let kf := stepFuel env cfg
      let kb := stepBytes env cfg
      if fuel + 1 < kf then .outOfFuel
      else if bytes < kb then .outOfBytes
      else
        match step env cfg with
        | .done v    => .ok v (fuel + 1 - kf) (bytes - kb)
        | .cont cfg' => runWait fuel (kf - 1) (bytes - kb) env cfg'
        | .err msg   => .err msg
  | fuel + 1, wait + 1, bytes, env, cfg =>
      runWait fuel wait bytes env cfg

theorem runWait_wait_add (w : Nat) :
    ∀ (fuel bytes : Nat) (env : EvalEnv) (cfg : Config),
      runWait (fuel + w) w bytes env cfg = runWait fuel 0 bytes env cfg := by
  induction w with
  | zero => intro fuel bytes env cfg; rfl
  | succ w ih =>
    intro fuel bytes env cfg
    rw [Nat.add_succ]
    simp only [runWait]
    exact ih fuel bytes env cfg

def run (fuel bytes : Nat) (env : EvalEnv) (cfg : Config) : EvalResult :=
  runWait fuel 0 bytes env cfg

/-- Public dual-budget metered evaluator entry point (enforces BOTH CPU `fuel`
    with size-proportional op costs AND `byteBudget` allocation cap!). -/
def eval (fuel byteBudget : Nat) (env : EvalEnv) (loc : Locals) (e : Expr) : EvalResult :=
  run fuel byteBudget env (.eval e loc [])

/-! ## Evaluator Meta-Theorems -/

/-- Meta-Theorem 1 (Determinism): `eval` is a pure deterministic total function. -/
theorem eval_deterministic (fuel bytes : Nat) (env : EvalEnv) (loc : Locals) (e : Expr)
    {r1 r2 : EvalResult}
    (h1 : eval fuel bytes env loc e = r1) (h2 : eval fuel bytes env loc e = r2) : r1 = r2 := by
  rw [← h1, h2]

/-- Meta-Theorem 2 (Zero-fuel termination): zero fuel always yields `.outOfFuel`. -/
theorem eval_zero_fuel (bytes : Nat) (env : EvalEnv) (loc : Locals) (e : Expr) :
    eval 0 bytes env loc e = .outOfFuel := rfl

/-- Meta-Theorem 3 (Strict fuel & byte consumption): every `.ok v fl bl`
    strictly decrements `fuel` (`fl < fuel`) and never increases `bytes` (`bl ≤ bytes`). -/
theorem runWait_budget_decrease :
    ∀ (fuel wait bytes : Nat) (env : EvalEnv) (cfg : Config) {v : Val} {fl bl : Nat},
      runWait fuel wait bytes env cfg = .ok v fl bl → fl < fuel ∧ bl ≤ bytes
  | 0, _, _, _, _, _, _, _, h => by cases h
  | fuel + 1, 0, bytes, env, cfg, v, fl, bl, h => by
      simp only [runWait] at h
      have hpos := stepFuel_pos env cfg
      split at h
      · cases h
      · split at h
        · cases h
        · cases hs : step env cfg with
          | done v' =>
            rw [hs] at h; cases h; constructor <;> omega
          | cont cfg' =>
            rw [hs] at h
            have ih := runWait_budget_decrease fuel (stepFuel env cfg - 1)
              (bytes - stepBytes env cfg) env cfg' h
            constructor <;> omega
          | err msg =>
            rw [hs] at h; cases h
  | fuel + 1, wait + 1, bytes, env, cfg, v, fl, bl, h => by
      simp only [runWait] at h
      have ih := runWait_budget_decrease fuel wait bytes env cfg h
      constructor <;> omega

theorem eval_fuel_strict_decrease (fuel bytes : Nat) (env : EvalEnv) (loc : Locals) (e : Expr)
    {v : Val} {fl bl : Nat} (h : eval fuel bytes env loc e = .ok v fl bl) :
    fl < fuel ∧ bl ≤ bytes :=
  runWait_budget_decrease fuel 0 bytes env (.eval e loc []) h

/-- Meta-Theorem 4 (Exact fuel & byte consumption bounds). -/
theorem eval_fuel_bound (fuel bytes : Nat) (env : EvalEnv) (loc : Locals) (e : Expr)
    {v : Val} {fl bl : Nat} (h : eval fuel bytes env loc e = .ok v fl bl) :
    1 ≤ fuel - fl ∧ fuel - fl ≤ fuel ∧ bytes - bl ≤ bytes := by
  have ⟨hlt, hle⟩ := eval_fuel_strict_decrease fuel bytes env loc e h
  omega

/-- Meta-Theorem 5 (Dual-Budget Monotonicity & Cost Invariance): adding extra
    fuel `df` and extra bytes `db` preserves the exact result value AND consumes
    the exact same fuel and bytes (`fuelLeft + df`, `bytesLeft + db`). -/
theorem runWait_mono :
    ∀ (fuel wait bytes : Nat) (env : EvalEnv) (cfg : Config) {v : Val} {fl bl : Nat},
      runWait fuel wait bytes env cfg = .ok v fl bl →
      ∀ df db, runWait (fuel + df) wait (bytes + db) env cfg = .ok v (fl + df) (bl + db)
  | 0, _, _, _, _, _, _, _, h, _, _ => by cases h
  | fuel + 1, 0, bytes, env, cfg, v, fl, bl, h, df, db => by
      simp only [runWait] at h
      rw [Nat.succ_add]
      simp only [runWait]
      by_cases hf : fuel + 1 < stepFuel env cfg
      · simp [hf] at h
      · have hf' : ¬ (fuel + df + 1 < stepFuel env cfg) := by omega
        by_cases hb : bytes < stepBytes env cfg
        · simp [hf, hb] at h
        · have hb' : ¬ (bytes + db < stepBytes env cfg) := by omega
          simp only [hf, hb, ite_false] at h
          simp only [hf', hb', ite_false]
          cases hs : step env cfg with
          | done v' =>
            rw [hs] at h; cases h
            dsimp only
            congr 1 <;> omega
          | cont cfg' =>
            rw [hs] at h
            have hsub : bytes + db - stepBytes env cfg = (bytes - stepBytes env cfg) + db := by omega
            rw [hsub]
            exact runWait_mono fuel (stepFuel env cfg - 1) (bytes - stepBytes env cfg) env cfg' h df db
          | err msg =>
            rw [hs] at h; cases h
  | fuel + 1, wait + 1, bytes, env, cfg, v, fl, bl, h, df, db => by
      simp only [runWait] at h
      rw [Nat.succ_add]
      simp only [runWait]
      exact runWait_mono fuel wait bytes env cfg h df db

theorem eval_fuel_mono (fuel bytes : Nat) (env : EvalEnv) (loc : Locals) (e : Expr)
    {v : Val} {fl bl : Nat} (h : eval fuel bytes env loc e = .ok v fl bl) (df db : Nat) :
    eval (fuel + df) (bytes + db) env loc e = .ok v (fl + df) (bl + db) :=
  runWait_mono fuel 0 bytes env (.eval e loc []) h df db

/-- Meta-Theorem 6 (All-Budget Value Uniqueness): if an expression evaluates to
    `.ok v1 _ _` at `(f1, b1)` and `.ok v2 _ _` at `(f2, b2)`, then `v1 = v2`. -/
theorem eval_unique_ok {f1 b1 f2 b2 : Nat} {env : EvalEnv} {loc : Locals} {e : Expr}
    {v1 v2 : Val} {fl1 bl1 fl2 bl2 : Nat}
    (h1 : eval f1 b1 env loc e = .ok v1 fl1 bl1)
    (h2 : eval f2 b2 env loc e = .ok v2 fl2 bl2) : v1 = v2 := by
  have m1 := eval_fuel_mono f1 b1 env loc e h1 f2 b2
  have m2 := eval_fuel_mono f2 b2 env loc e h2 f1 b1
  rw [Nat.add_comm f2 f1, Nat.add_comm b2 b1] at m2
  rw [m1] at m2
  exact (EvalResult.ok.inj m2).1

/-! ## Universal Bounded-Allocation Theorem (`W2-2` Fix) -/

def maxLocSize : Locals → Nat
  | [] => 1
  | (_, v) :: rest => max v.valSize (maxLocSize rest)

theorem maxLocSize_pos (loc : Locals) : 1 ≤ maxLocSize loc := by
  induction loc with
  | nil => exact Nat.le_refl 1
  | cons p rest ih =>
    simp only [maxLocSize]
    exact Nat.le_trans ih (Nat.le_max_right _ _)

theorem lookupLocal_valSize_le {x : String} {loc : Locals} {v : Val}
    (h : lookupLocal x loc = some v) : v.valSize ≤ maxLocSize loc := by
  induction loc with
  | nil => cases h
  | cons p rest ih =>
    cases p with
    | mk k pv =>
      simp only [lookupLocal] at h
      cases hkeq : (k == x) with
      | true =>
        rw [hkeq] at h; simp at h; subst h
        exact Nat.le_max_left _ _
      | false =>
        rw [hkeq] at h; simp at h
        exact Nat.le_trans (ih h) (Nat.le_max_right _ _)

def maxFrameSize : Frame → Nat
  | .letBody _ _ loc | .ifBranch _ _ loc | .pairL _ loc
  | .eqL _ loc | .leL _ loc | .addL _ loc | .subL _ loc | .divL _ loc
  | .loopInit _ _ loc | .loopStep _ _ loc | .extraEval1 _ _ loc => maxLocSize loc
  | .extraEval2 codeVal _ loc => max codeVal.valSize (maxLocSize loc)
  | .extraEval3 codeVal inputVal => max codeVal.valSize inputVal.valSize
  | .pairR va | .eqR va | .leR va | .addR va | .subR va | .divR va => va.valSize
  | .fstF | .sndF | .tagOfF | .hostF _ => 1

def maxStackSize : List Frame → Nat
  | [] => 1
  | f :: fs => max (maxFrameSize f) (maxStackSize fs)

theorem maxStackSize_pos (fs : List Frame) : 1 ≤ maxStackSize fs := by
  induction fs with
  | nil => exact Nat.le_refl 1
  | cons f rest ih => exact Nat.le_trans ih (Nat.le_max_right _ _)

def maxConfigSize : Config → Nat
  | .eval _ loc fs => max (maxLocSize loc) (maxStackSize fs)
  | .ret v fs => max v.valSize (maxStackSize fs)
  | .sub _ inner os => max (maxConfigSize inner) (maxStackSize os)

theorem maxConfigSize_pos (cfg : Config) : 1 ≤ maxConfigSize cfg := by
  cases cfg with
  | eval _ _ fs => exact Nat.le_trans (maxStackSize_pos fs) (Nat.le_max_right _ _)
  | ret _ fs => exact Nat.le_trans (maxStackSize_pos fs) (Nat.le_max_right _ _)
  | sub _ _ os => exact Nat.le_trans (maxStackSize_pos os) (Nat.le_max_right _ _)

theorem step_done_iff (env : EvalEnv) (cfg : Config) (v : Val) :
    step env cfg = .done v ↔ cfg = .ret v [] := by
  constructor
  · intro hd
    cases cfg with
    | eval e loc fs =>
      cases e with
      | var x =>
        simp only [step] at hd
        cases hl : lookupLocal x loc <;> (rw [hl] at hd; cases hd)
      | lit _ | letE _ _ _ | ifE _ _ _ | pair _ _ | fst _ | snd _ | tagOf _
      | eq _ _ | le _ _ | add _ _ | sub _ _ | div _ _ | loop _ _ _
      | host _ _ | extraEval _ _ _ => cases hd
    | ret v' fs =>
      cases fs with
      | nil => simp [step] at hd; subst hd; rfl
      | cons f rest =>
        cases f with
        | letBody _ _ _ | pairL _ _ | pairR _ | tagOfF | eqL _ _ | eqR _
        | leL _ _ | addL _ _ | subL _ _ | divL _ _ | loopInit _ _ _
        | extraEval1 _ _ _ | extraEval2 _ _ _ => cases hd
        | ifBranch _ _ _ => cases v' with | bool b => cases b <;> cases hd | _ => cases hd
        | fstF | sndF => cases v' <;> cases hd
        | leR va | addR va | subR va => cases v' <;> cases va <;> cases hd
        | divR va => cases v' with | nat b => (cases b <;> cases va <;> cases hd) | _ => cases va <;> cases hd
        | loopStep _ _ _ =>
          cases v' with
          | pair b _ => cases b with | bool b' => cases b' <;> cases hd | _ => cases hd
          | _ => cases hd
        | hostF h =>
          simp only [step] at hd
          cases hh : execHost env h v' <;> (rw [hh] at hd; cases hd)
        | extraEval3 codeVal _ =>
          cases v' with
          | nat _ =>
            simp only [step] at hd
            cases hdec : decodeExpr codeVal <;> (rw [hdec] at hd; cases hd)
          | _ => cases hd
    | sub subFuel inner os =>
      simp only [step] at hd
      split at hd
      · cases hd
      · cases hs : step env.pureSandbox inner <;> (rw [hs] at hd; cases hd)
  · intro h; subst h; rfl

/-- Core single-step size-conservation invariant: no single transition can
    increase `maxConfigSize` by more than `stepBytes env cfg`. -/
theorem step_maxConfigSize_le :
    ∀ (cfg : Config) (env : EvalEnv),
      (∀ v, step env cfg = .done v → v.valSize ≤ maxConfigSize cfg) ∧
      (∀ cfg', step env cfg = .cont cfg' → maxConfigSize cfg' ≤ maxConfigSize cfg + stepBytes env cfg) := by
  intro cfg
  induction cfg with
  | eval e loc fs =>
    intro env
    refine ⟨fun v hd => (by rw [step_done_iff] at hd; cases hd), fun cfg' hc => ?_⟩
    cases e with
    | lit v =>
      simp [step] at hc; subst hc
      simp only [maxConfigSize, stepBytes]
      omega
    | var x =>
      simp only [step] at hc
      cases hl : lookupLocal x loc with
      | none => rw [hl] at hc; cases hc
      | some v =>
        rw [hl] at hc; cases hc
        have hsz := lookupLocal_valSize_le hl
        simp only [maxConfigSize, stepBytes]
        omega
    | letE _ _ _ | ifE _ _ _ | pair _ _ | fst _ | snd _ | tagOf _
    | eq _ _ | le _ _ | add _ _ | sub _ _ | div _ _ | loop _ _ _
    | host _ _ | extraEval _ _ _ =>
      simp [step] at hc; subst hc
      have := maxStackSize_pos fs
      simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes]
      omega
  | ret v fs =>
    intro env
    cases fs with
    | nil =>
      refine ⟨fun v' hd => (by rw [step_done_iff] at hd; cases hd; simp only [maxConfigSize]; omega),
              fun cfg' hc => (by simp [step] at hc)⟩
    | cons f rest =>
      refine ⟨fun v' hd => (by rw [step_done_iff] at hd; cases hd), fun cfg' hc => ?_⟩
      cases f with
        | letBody x body loc =>
          simp [step] at hc; subst hc
          simp only [maxConfigSize, maxLocSize, maxStackSize, maxFrameSize, stepBytes]; omega
        | ifBranch t e loc =>
          cases v with
          | bool b =>
            cases b <;> (simp [step] at hc; subst hc; simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes]; omega)
          | _ => simp [step] at hc
        | pairL b loc =>
          simp [step] at hc; subst hc
          simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes]; omega
        | pairR va =>
          simp [step] at hc; subst hc
          simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes]; omega
        | fstF =>
          cases v with
          | pair a b =>
            simp [step] at hc; subst hc
            simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes, Val.valSize]; omega
          | _ => simp [step] at hc
        | sndF =>
          cases v with
          | pair a b =>
            simp [step] at hc; subst hc
            simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes, Val.valSize]; omega
          | _ => simp [step] at hc
        | tagOfF =>
          simp [step] at hc; subst hc
          simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes]; omega
        | eqL b loc =>
          simp [step] at hc; subst hc
          simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes]; omega
        | eqR va =>
          simp [step] at hc; subst hc
          simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes, Val.valSize]
          have := maxStackSize_pos rest; omega
        | leL b loc =>
          simp [step] at hc; subst hc
          simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes]; omega
        | leR va =>
          cases v with
          | nat b =>
            cases va with
            | nat a =>
              simp [step] at hc; subst hc
              simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes, Val.valSize]
              have := maxStackSize_pos rest; omega
            | _ => simp [step] at hc
          | _ => simp [step] at hc
        | addL b loc =>
          simp [step] at hc; subst hc
          simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes]; omega
        | addR va =>
          cases v with
          | nat b =>
            cases va with
            | nat a =>
              simp [step] at hc; subst hc
              simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes, Val.valSize]
              have := maxStackSize_pos rest; omega
            | _ => simp [step] at hc
          | _ => simp [step] at hc
        | subL b loc =>
          simp [step] at hc; subst hc
          simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes]; omega
        | subR va =>
          cases v with
          | nat b =>
            cases va with
            | nat a =>
              simp [step] at hc; subst hc
              simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes, Val.valSize]
              have := maxStackSize_pos rest; omega
            | _ => simp [step] at hc
          | _ => simp [step] at hc
        | divL b loc =>
          simp [step] at hc; subst hc
          simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes]; omega
        | divR va =>
          cases v with
          | nat b =>
            cases b with
            | zero => cases va <;> simp [step] at hc
            | succ b' =>
              cases va with
              | nat a =>
                simp [step] at hc; subst hc
                simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes, Val.valSize]
                have := maxStackSize_pos rest; omega
              | _ => simp [step] at hc
          | _ => simp [step] at hc
        | loopInit sv stepE loc =>
          simp [step] at hc; subst hc
          simp only [maxConfigSize, maxLocSize, maxStackSize, maxFrameSize, stepBytes]; omega
        | loopStep sv stepE loc =>
          cases v with
          | pair b payload =>
            cases b with
            | bool b' =>
              cases b' with
              | true =>
                simp [step] at hc; subst hc
                simp only [maxConfigSize, maxLocSize, maxStackSize, maxFrameSize, stepBytes, Val.valSize]; omega
              | false =>
                simp [step] at hc; subst hc
                simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes, Val.valSize]; omega
            | _ => simp [step] at hc
          | _ => simp [step] at hc
        | hostF h =>
          simp only [step] at hc
          cases hh : execHost env h v with
          | error _ => rw [hh] at hc; cases hc
          | ok vr =>
            rw [hh] at hc; cases hc
            simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes, hh]; omega
        | extraEval1 inputE subFuelE loc =>
          simp [step] at hc; subst hc
          simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes]; omega
        | extraEval2 codeVal subFuelE loc =>
          simp [step] at hc; subst hc
          simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes]; omega
        | extraEval3 codeVal inputVal =>
          cases v with
          | nat sf =>
            simp only [step] at hc
            cases hdec : decodeExpr codeVal with
            | some innerE =>
              rw [hdec] at hc; cases hc
              have := maxStackSize_pos rest
              simp only [maxConfigSize, maxLocSize, maxStackSize, maxFrameSize, stepBytes, hdec]; omega
            | none =>
              rw [hdec] at hc; cases hc
              simp only [maxConfigSize, maxStackSize, maxFrameSize, stepBytes, hdec]; omega
          | _ => simp [step] at hc
  | sub subFuel inner os ih =>
    intro env
    refine ⟨fun v hd => (by rw [step_done_iff] at hd; cases hd), fun cfg' hc => ?_⟩
    simp only [step] at hc
    by_cases hlt : subFuel < stepFuel env.pureSandbox inner
    · simp [hlt] at hc; subst hc
      simp only [maxConfigSize, stepBytes, hlt, ite_true]; omega
    · simp only [hlt, ite_false] at hc
      cases hs : step env.pureSandbox inner with
      | done v =>
        rw [hs] at hc; cases hc
        simp only [maxConfigSize, stepBytes, hlt, ite_false, hs]; omega
      | cont inner' =>
        rw [hs] at hc; cases hc
        have hih := (ih env.pureSandbox).2 inner' hs
        simp only [maxConfigSize, stepBytes, hlt, ite_false, hs]; omega
      | err msg =>
        rw [hs] at hc; cases hc
        simp only [maxConfigSize, stepBytes, hlt, ite_false, hs]; omega

theorem runWait_valSize_bounded :
    ∀ (fuel wait bytes : Nat) (env : EvalEnv) (cfg : Config) {v : Val} {fl bl : Nat},
      runWait fuel wait bytes env cfg = .ok v fl bl →
      v.valSize ≤ maxConfigSize cfg + (bytes - bl)
  | 0, _, _, _, _, _, _, _, h => by cases h
  | fuel + 1, 0, bytes, env, cfg, v, fl, bl, h => by
      simp only [runWait] at h
      by_cases hf : fuel + 1 < stepFuel env cfg
      · simp [hf] at h
      · by_cases hb : bytes < stepBytes env cfg
        · simp [hf, hb] at h
        · simp only [hf, hb, ite_false] at h
          cases hs : step env cfg with
          | done v' =>
            rw [hs] at h; cases h
            have hle := (step_maxConfigSize_le cfg env).1 v hs
            omega
          | cont cfg' =>
            rw [hs] at h
            have hstep := (step_maxConfigSize_le cfg env).2 cfg' hs
            have ih := runWait_valSize_bounded fuel (stepFuel env cfg - 1)
              (bytes - stepBytes env cfg) env cfg' h
            have hbl := (runWait_budget_decrease fuel (stepFuel env cfg - 1)
              (bytes - stepBytes env cfg) env cfg' h).2
            omega
          | err _ =>
            rw [hs] at h; cases h
  | fuel + 1, wait + 1, bytes, env, cfg, v, fl, bl, h => by
      simp only [runWait] at h
      exact runWait_valSize_bounded fuel wait bytes env cfg h

/-- Meta-Theorem 7 (Universal Bounded Allocation, `W2-2` Fix):
    For EVERY `fuel`, `byteBudget`, `env`, `loc`, and AST `e`:
    whenever `eval fuel byteBudget env loc e = .ok v fl bl`, the output value's
    total structural size `v.valSize` (and leaf count `v.leaves`) is strictly
    bounded by `maxLocSize loc + (byteBudget - bl) ≤ maxLocSize loc + byteBudget`!
    NO AST (not even `pairBombExpr`) can EVER blow up heap/value size past `byteBudget`! -/
theorem eval_valSize_bounded (fuel bytes : Nat) (env : EvalEnv) (loc : Locals) (e : Expr)
    {v : Val} {fl bl : Nat} (h : eval fuel bytes env loc e = .ok v fl bl) :
    v.valSize ≤ maxLocSize loc + (bytes - bl) ∧ v.leaves ≤ maxLocSize loc + bytes := by
  have h1 := runWait_valSize_bounded fuel 0 bytes env (.eval e loc []) h
  have hpos := maxLocSize_pos loc
  have hcfg : maxConfigSize (.eval e loc []) = maxLocSize loc := by
    simp only [maxConfigSize, maxStackSize]; omega
  rw [hcfg] at h1
  have hlv := Val.leaves_le_valSize v
  omega

/-! ## Pure Dependence on Caller's Read-View (Line-4 Non-Interference) & Pure `extraEval` Sandbox -/

theorem execHost_congr {e1 e2 : EvalEnv} (heq : EvalEnv.Equiv e1 e2) (h : HostHook) (arg : Val) :
    execHost e1 h arg = execHost e2 h arg := by
  rcases heq with ⟨hview, hprims, hhash, hseal⟩
  cases h with
  | readSlice => simp [execHost, hview]
  | corePrimitives => simp [execHost, hprims]
  | digest => simp [execHost, hhash]
  | verifySeal =>
    cases arg with
    | pair p s =>
      cases s with
      | str st => simp [execHost, hseal]
      | _ => rfl
    | _ => rfl
  | inspectVoucher => rfl

theorem stepFuel_congr {e1 e2 : EvalEnv} (heq : EvalEnv.Equiv e1 e2) :
    ∀ (cfg : Config), stepFuel e1 cfg = stepFuel e2 cfg
  | .eval _ _ _ => rfl
  | .ret _ [] => rfl
  | .ret _ (.pairR _ :: _) => rfl
  | .ret _ (.eqR _ :: _) => rfl
  | .ret _ (.hostF _ :: _) => rfl
  | .ret (.nat _) (.extraEval3 _ _ :: _) => rfl
  | .ret .nil (.extraEval3 _ _ :: _) | .ret (.bool _) (.extraEval3 _ _ :: _)
  | .ret (.str _) (.extraEval3 _ _ :: _) | .ret (.pair _ _) (.extraEval3 _ _ :: _)
  | .ret (.voucher _) (.extraEval3 _ _ :: _) => rfl
  | .ret _ (.letBody _ _ _ :: _) | .ret _ (.ifBranch _ _ _ :: _) | .ret _ (.pairL _ _ :: _)
  | .ret _ (.fstF :: _) | .ret _ (.sndF :: _) | .ret _ (.tagOfF :: _) | .ret _ (.eqL _ _ :: _)
  | .ret _ (.leL _ _ :: _) | .ret _ (.leR _ :: _) | .ret _ (.addL _ _ :: _)
  | .ret _ (.addR _ :: _) | .ret _ (.subL _ _ :: _) | .ret _ (.subR _ :: _)
  | .ret _ (.divL _ _ :: _) | .ret _ (.divR _ :: _) | .ret _ (.loopInit _ _ _ :: _)
  | .ret _ (.loopStep _ _ _ :: _) | .ret _ (.extraEval1 _ _ _ :: _)
  | .ret _ (.extraEval2 _ _ _ :: _) => rfl
  | .sub subFuel inner _ => by
      have hp := EvalEnv.pureSandbox_equiv e1 e2 heq.2.1 heq.2.2.1 heq.2.2.2
      simp [stepFuel, stepFuel_congr hp inner]

theorem step_congr {e1 e2 : EvalEnv} (heq : EvalEnv.Equiv e1 e2) :
    ∀ (cfg : Config), step e1 cfg = step e2 cfg
  | .eval e _ _ => by cases e <;> rfl
  | .ret _ [] => rfl
  | .ret v (.hostF h :: fs) => by simp [step, execHost_congr heq h v]
  | .ret _ (.letBody _ _ _ :: _) => rfl
  | .ret v (.ifBranch _ _ _ :: _) => by cases v with | bool b => cases b <;> rfl | _ => rfl
  | .ret _ (.pairL _ _ :: _) => rfl
  | .ret _ (.pairR _ :: _) => rfl
  | .ret v (.fstF :: _) => by cases v <;> rfl
  | .ret v (.sndF :: _) => by cases v <;> rfl
  | .ret _ (.tagOfF :: _) => rfl
  | .ret _ (.eqL _ _ :: _) => rfl
  | .ret _ (.eqR _ :: _) => rfl
  | .ret _ (.leL _ _ :: _) => rfl
  | .ret v (.leR va :: _) => by cases v <;> cases va <;> rfl
  | .ret _ (.addL _ _ :: _) => rfl
  | .ret v (.addR va :: _) => by cases v <;> cases va <;> rfl
  | .ret _ (.subL _ _ :: _) => rfl
  | .ret v (.subR va :: _) => by cases v <;> cases va <;> rfl
  | .ret _ (.divL _ _ :: _) => rfl
  | .ret v (.divR va :: _) => by
      cases v with
      | nat b => cases b <;> cases va <;> rfl
      | _ => cases va <;> rfl
  | .ret _ (.loopInit _ _ _ :: _) => rfl
  | .ret v (.loopStep _ _ _ :: _) => by
      cases v with
      | pair b _ =>
        cases b with
        | bool b' => cases b' <;> rfl
        | _ => rfl
      | _ => rfl
  | .ret _ (.extraEval1 _ _ _ :: _) => rfl
  | .ret _ (.extraEval2 _ _ _ :: _) => rfl
  | .ret v (.extraEval3 codeVal inputVal :: fs) => by cases v <;> simp [step]
  | .sub subFuel inner os => by
      have hp := EvalEnv.pureSandbox_equiv e1 e2 heq.2.1 heq.2.2.1 heq.2.2.2
      simp [step, stepFuel_congr hp inner, step_congr hp inner]

theorem stepBytes_congr {e1 e2 : EvalEnv} (heq : EvalEnv.Equiv e1 e2) :
    ∀ (cfg : Config), stepBytes e1 cfg = stepBytes e2 cfg
  | .eval (.lit _) _ _ => rfl
  | .eval (.var _) _ _ | .eval (.letE _ _ _) _ _ | .eval (.ifE _ _ _) _ _
  | .eval (.pair _ _) _ _ | .eval (.fst _) _ _ | .eval (.snd _) _ _
  | .eval (.tagOf _) _ _ | .eval (.eq _ _) _ _ | .eval (.le _ _) _ _
  | .eval (.add _ _) _ _ | .eval (.sub _ _) _ _ | .eval (.div _ _) _ _
  | .eval (.loop _ _ _) _ _ | .eval (.host _ _) _ _ | .eval (.extraEval _ _ _) _ _ => rfl
  | .ret _ [] => rfl
  | .ret _ (.pairR _ :: _) => rfl
  | .ret _ (.tagOfF :: _) => rfl
  | .ret v (.hostF h :: _) => by simp [stepBytes, execHost_congr heq h v]
  | .ret (.nat _) (.extraEval3 _ _ :: _) => rfl
  | .ret .nil (.extraEval3 _ _ :: _) | .ret (.bool _) (.extraEval3 _ _ :: _)
  | .ret (.str _) (.extraEval3 _ _ :: _) | .ret (.pair _ _) (.extraEval3 _ _ :: _)
  | .ret (.voucher _) (.extraEval3 _ _ :: _) => rfl
  | .ret _ (.letBody _ _ _ :: _) | .ret _ (.ifBranch _ _ _ :: _) | .ret _ (.pairL _ _ :: _)
  | .ret _ (.fstF :: _) | .ret _ (.sndF :: _) | .ret _ (.eqL _ _ :: _) | .ret _ (.eqR _ :: _)
  | .ret _ (.leL _ _ :: _) | .ret _ (.leR _ :: _) | .ret _ (.addL _ _ :: _)
  | .ret _ (.addR _ :: _) | .ret _ (.subL _ _ :: _) | .ret _ (.subR _ :: _)
  | .ret _ (.divL _ _ :: _) | .ret _ (.divR _ :: _) | .ret _ (.loopInit _ _ _ :: _)
  | .ret _ (.loopStep _ _ _ :: _) | .ret _ (.extraEval1 _ _ _ :: _)
  | .ret _ (.extraEval2 _ _ _ :: _) => rfl
  | .sub subFuel inner _ => by
      have hp := EvalEnv.pureSandbox_equiv e1 e2 heq.2.1 heq.2.2.1 heq.2.2.2
      simp [stepBytes, stepFuel_congr hp inner, step_congr hp inner, stepBytes_congr hp inner]

theorem runWait_env_congr {e1 e2 : EvalEnv} (heq : EvalEnv.Equiv e1 e2) :
    ∀ (fuel wait bytes : Nat) (cfg : Config),
      runWait fuel wait bytes e1 cfg = runWait fuel wait bytes e2 cfg
  | 0, _, _, _ => rfl
  | fuel + 1, 0, bytes, cfg => by
      simp only [runWait, stepFuel_congr heq cfg, stepBytes_congr heq cfg, step_congr heq cfg]
      split
      · rfl
      · split
        · rfl
        · cases step e2 cfg with
          | done _ => rfl
          | cont cfg' => exact runWait_env_congr heq fuel _ _ cfg'
          | err _ => rfl
  | fuel + 1, wait + 1, bytes, cfg => by
      simp only [runWait]
      exact runWait_env_congr heq fuel wait bytes cfg

/-- Meta-Theorem 8 (Environment Congruence): `eval` depends ONLY on `EvalEnv`
    extensionally (identical output, identical fuelLeft, AND identical bytesLeft). -/
theorem eval_env_congr {e1 e2 : EvalEnv} (heq : EvalEnv.Equiv e1 e2)
    (fuel bytes : Nat) (loc : Locals) (e : Expr) :
    eval fuel bytes e1 loc e = eval fuel bytes e2 loc e :=
  runWait_env_congr heq fuel 0 bytes (.eval e loc [])

/-- Meta-Theorem 9 (Line-4 World Non-Interference): For ANY two multi-lane,
    multi-part `WorldState`s `w1, w2` agreeing on `caller`'s Line-4 visible
    domain slice (regardless of arbitrary hidden parts, above-clearance facts,
    or ANY `Refused` acts), `eval` produces the EXACT SAME `EvalResult` (value,
    `fuelLeft`, AND `bytesLeft`). -/
theorem eval_world_noninterference
    (caller : CallerSpec) (w1 w2 : WorldState)
    (corePrims : List String) (hashFn : Val → String) (verifySealFn : Val → String → Bool)
    (hSlice : projectVisibleEntries caller w1 = projectVisibleEntries caller w2)
    (fuel bytes : Nat) (loc : Locals) (e : Expr) :
    eval fuel bytes (EvalEnv.fromWorld caller w1 corePrims hashFn verifySealFn) loc e =
    eval fuel bytes (EvalEnv.fromWorld caller w2 corePrims hashFn verifySealFn) loc e :=
  eval_env_congr (EvalEnv.fromWorld_equiv_of_same_slice caller w1 w2 corePrims hashFn verifySealFn hSlice)
    fuel bytes loc e

/-- Meta-Theorem 10 (Hidden Entry & `S33` Refused-Act Invisibility, `W2-1` Fix):
    Inserting ANY hidden entry OR ANY `Refused` act (even submitted by `caller`
    itself!) anywhere into `WorldState` has ZERO observable effect on `eval`. -/
theorem eval_hidden_entry_invisible
    (caller : CallerSpec) (pre post : WorldState) (hidden : WorldEntry)
    (hHidden : hidden.visibleTo caller = false)
    (corePrims : List String) (hashFn : Val → String) (verifySealFn : Val → String → Bool)
    (fuel bytes : Nat) (loc : Locals) (e : Expr) :
    eval fuel bytes (EvalEnv.fromWorld caller (pre ++ hidden :: post) corePrims hashFn verifySealFn) loc e =
    eval fuel bytes (EvalEnv.fromWorld caller (pre ++ post) corePrims hashFn verifySealFn) loc e := by
  apply eval_world_noninterference
  simp [projectVisibleEntries, List.filter_append, hHidden]

theorem eval_refused_act_invisible
    (caller : CallerSpec) (pre post : WorldState) (ref : WorldEntry)
    (hRef : ref.isRefused = true)
    (corePrims : List String) (hashFn : Val → String) (verifySealFn : Val → String → Bool)
    (fuel bytes : Nat) (loc : Locals) (e : Expr) :
    eval fuel bytes (EvalEnv.fromWorld caller (pre ++ ref :: post) corePrims hashFn verifySealFn) loc e =
    eval fuel bytes (EvalEnv.fromWorld caller (pre ++ post) corePrims hashFn verifySealFn) loc e :=
  eval_hidden_entry_invisible caller pre post ref (by simp [WorldEntry.visibleTo, hRef])
    corePrims hashFn verifySealFn fuel bytes loc e

/-- Helper: an expression that never calls `HostHook.readSlice` is 100% invariant
    under arbitrary changes to `env.readView` (even when it calls `extraEval`,
    because `extraEval` runs strictly inside `env.pureSandbox`!). -/
def Expr.noReadSlice : Expr → Bool
  | .lit _ | .var _ => true
  | .letE _ a b | .pair a b | .eq a b | .le a b | .add a b | .sub a b | .div a b | .loop a _ b =>
      noReadSlice a && noReadSlice b
  | .ifE c t e => noReadSlice c && noReadSlice t && noReadSlice e
  | .fst e | .snd e | .tagOf e => noReadSlice e
  | .host .readSlice _ => false
  | .host _ e => noReadSlice e
  | .extraEval c i f => noReadSlice c && noReadSlice i && noReadSlice f

def Frame.noReadSlice : Frame → Bool
  | .letBody _ b _ => b.noReadSlice
  | .ifBranch t e _ => t.noReadSlice && e.noReadSlice
  | .pairL b _ | .eqL b _ | .leL b _ | .addL b _ | .subL b _ | .divL b _ => b.noReadSlice
  | .loopInit _ s _ | .loopStep _ s _ => s.noReadSlice
  | .hostF .readSlice => false
  | .extraEval1 i f _ => i.noReadSlice && f.noReadSlice
  | .extraEval2 _ f _ => f.noReadSlice
  | _ => true

def Config.noReadSlice : Config → Bool
  | .eval e _ fs => e.noReadSlice && fs.all Frame.noReadSlice
  | .ret _ fs => fs.all Frame.noReadSlice
  | .sub _ _ os => os.all Frame.noReadSlice

theorem step_noReadSlice_congr {e1 e2 : EvalEnv}
    (hP : e1.corePrims = e2.corePrims)
    (hH : ∀ v, e1.hashFn v = e2.hashFn v)
    (hS : ∀ v s, e1.verifySealFn v s = e2.verifySealFn v s)
    (cfg : Config) (hnr : cfg.noReadSlice = true) :
    stepFuel e1 cfg = stepFuel e2 cfg ∧
    step e1 cfg = step e2 cfg ∧
    stepBytes e1 cfg = stepBytes e2 cfg ∧
    (∀ cfg', step e1 cfg = .cont cfg' → cfg'.noReadSlice = true) := by
  have hp := EvalEnv.pureSandbox_equiv e1 e2 hP hH hS
  cases cfg with
  | eval e loc fs =>
    simp only [Config.noReadSlice, Bool.and_eq_true] at hnr
    cases e with
    | lit _ | var _ =>
      refine ⟨rfl, rfl, rfl, fun cfg' hc => ?_⟩
      simp only [step] at hc
      first
      | (cases hc; exact hnr.2)
      | (split at hc <;> cases hc; exact hnr.2)
    | letE _ _ _ | ifE _ _ _ | pair _ _ | fst _ | snd _ | tagOf _
    | eq _ _ | le _ _ | add _ _ | sub _ _ | div _ _ | loop _ _ _ | extraEval _ _ _ =>
      refine ⟨rfl, rfl, rfl, fun cfg' hc => ?_⟩
      cases hc
      simp only [Expr.noReadSlice, Bool.and_eq_true] at hnr
      simp [Config.noReadSlice, Frame.noReadSlice, hnr]
    | host h arg =>
      cases h with
      | readSlice => simp [Expr.noReadSlice] at hnr
      | corePrimitives | digest | verifySeal | inspectVoucher =>
        refine ⟨rfl, rfl, rfl, fun cfg' hc => ?_⟩
        cases hc
        simp only [Expr.noReadSlice] at hnr
        simp [Config.noReadSlice, Frame.noReadSlice, hnr]
  | ret v fs =>
    cases fs with
    | nil => exact ⟨rfl, rfl, rfl, fun _ hc => by cases hc⟩
    | cons f rest =>
      simp only [Config.noReadSlice, List.all_cons, Bool.and_eq_true] at hnr
      cases f with
      | hostF h =>
        cases h with
        | readSlice => simp [Frame.noReadSlice] at hnr
        | corePrimitives =>
          refine ⟨rfl, ?_, ?_, fun cfg' hc => ?_⟩
          · simp [step, execHost, hP]
          · simp [stepBytes, execHost, hP]
          · simp [step, execHost] at hc; subst hc; exact hnr.2
        | digest =>
          refine ⟨rfl, ?_, ?_, fun cfg' hc => ?_⟩
          · simp [step, execHost, hH]
          · simp [stepBytes, execHost, hH]
          · simp [step, execHost] at hc; subst hc; exact hnr.2
        | verifySeal =>
          have hvs : execHost e1 .verifySeal v = execHost e2 .verifySeal v := by
            cases v with
            | pair p s => cases s with | str st => simp [execHost, hS] | _ => rfl
            | _ => rfl
          refine ⟨rfl, by simp [step, hvs], by simp [stepBytes, hvs], fun cfg' hc => ?_⟩
          simp only [step] at hc; split at hc <;> cases hc; exact hnr.2
        | inspectVoucher =>
          refine ⟨rfl, rfl, rfl, fun cfg' hc => ?_⟩
          simp only [step] at hc; split at hc <;> cases hc; exact hnr.2
      | letBody _ _ _ | pairL _ _ | eqL _ _ | leL _ _ | addL _ _ | subL _ _ | divL _ _
      | loopInit _ _ _ | extraEval1 _ _ _ | extraEval2 _ _ _ =>
        refine ⟨rfl, rfl, rfl, fun cfg' hc => ?_⟩
        cases hc
        simp only [Frame.noReadSlice, Bool.and_eq_true] at hnr
        simp [Config.noReadSlice, Frame.noReadSlice, hnr]
      | ifBranch _ _ _ =>
        cases v with
        | bool b =>
          cases b <;> (refine ⟨rfl, rfl, rfl, fun cfg' hc => ?_⟩; cases hc; simp only [Frame.noReadSlice, Bool.and_eq_true] at hnr; simp [Config.noReadSlice, hnr])
        | _ => exact ⟨rfl, rfl, rfl, fun _ hc => by cases hc⟩
      | pairR _ | tagOfF | eqR _ =>
        refine ⟨rfl, rfl, rfl, fun cfg' hc => ?_⟩
        cases hc; exact hnr.2
      | fstF | sndF =>
        cases v <;> (refine ⟨rfl, rfl, rfl, fun cfg' hc => ?_⟩; cases hc; try exact hnr.2)
      | leR va | addR va | subR va =>
        cases v <;> cases va <;> (refine ⟨rfl, rfl, rfl, fun cfg' hc => ?_⟩; cases hc; try exact hnr.2)
      | divR va =>
        cases v with
        | nat b => cases b <;> cases va <;> (refine ⟨rfl, rfl, rfl, fun cfg' hc => ?_⟩; cases hc; try exact hnr.2)
        | _ => cases va <;> exact ⟨rfl, rfl, rfl, fun _ hc => by cases hc⟩
      | loopStep _ _ _ =>
        cases v with
        | pair b _ =>
          cases b with
          | bool b' =>
            cases b' <;> (refine ⟨rfl, rfl, rfl, fun cfg' hc => ?_⟩; cases hc; simp only [Frame.noReadSlice] at hnr; simp [Config.noReadSlice, Frame.noReadSlice, hnr])
          | _ => exact ⟨rfl, rfl, rfl, fun _ hc => by cases hc⟩
        | _ => exact ⟨rfl, rfl, rfl, fun _ hc => by cases hc⟩
      | extraEval3 codeVal inputVal =>
        cases v with
        | nat _ =>
          refine ⟨rfl, rfl, rfl, fun cfg' hc => ?_⟩
          simp only [step] at hc
          cases hdec : decodeExpr codeVal <;> (rw [hdec] at hc; cases hc; exact hnr.2)
        | _ => exact ⟨rfl, rfl, rfl, fun _ hc => by cases hc⟩
  | sub subFuel inner os =>
    simp only [Config.noReadSlice] at hnr
    refine ⟨by simp [stepFuel, stepFuel_congr hp inner],
            by simp [step, stepFuel_congr hp inner, step_congr hp inner],
            by simp [stepBytes, stepFuel_congr hp inner, step_congr hp inner, stepBytes_congr hp inner],
            fun cfg' hc => ?_⟩
    simp only [step] at hc
    split at hc
    · cases hc; exact hnr
    · cases hs1 : step e1.pureSandbox inner <;> (rw [hs1] at hc; cases hc; exact hnr)

theorem runWait_noReadSlice_congr {e1 e2 : EvalEnv}
    (hP : e1.corePrims = e2.corePrims)
    (hH : ∀ v, e1.hashFn v = e2.hashFn v)
    (hS : ∀ v s, e1.verifySealFn v s = e2.verifySealFn v s) :
    ∀ (fuel wait bytes : Nat) (cfg : Config),
      cfg.noReadSlice = true →
      runWait fuel wait bytes e1 cfg = runWait fuel wait bytes e2 cfg
  | 0, _, _, _, _ => rfl
  | fuel + 1, 0, bytes, cfg, hnr => by
      have ⟨hf, hs, hb, hcont⟩ := step_noReadSlice_congr hP hH hS cfg hnr
      simp only [runWait, hf, hb, hs]
      split
      · rfl
      · split
        · rfl
        · cases hs2 : step e2 cfg with
          | done _ => rfl
          | cont cfg' =>
            have hs1 : step e1 cfg = .cont cfg' := by rw [hs, hs2]
            exact runWait_noReadSlice_congr hP hH hS fuel _ _ cfg' (hcont cfg' hs1)
          | err _ => rfl
  | fuel + 1, wait + 1, bytes, cfg, hnr => by
      simp only [runWait]
      exact runWait_noReadSlice_congr hP hH hS fuel wait bytes cfg hnr

/-- Meta-Theorem 11 (`extraEval` Pure-Sandbox Non-Exfiltration, `W2-6` Fix):
    ANY program that does not itself call `readSlice` (including ANY dynamic
    `Expr.extraEval` invoking arbitrary untrusted `codeVal` that attempts
    `eReadSlice`!) produces the **EXACT SAME** `EvalResult` (value, `fuelLeft`,
    AND `bytesLeft`) across ANY two environments `e1, e2` with arbitrarily
    different `readView`s! Untrusted `extraEval` code can NEVER exfiltrate
    ANY caller-visible secret via output, fuel, or bytes! -/
theorem eval_noReadSlice_invariant {e1 e2 : EvalEnv}
    (hP : e1.corePrims = e2.corePrims)
    (hH : ∀ v, e1.hashFn v = e2.hashFn v)
    (hS : ∀ v s, e1.verifySealFn v s = e2.verifySealFn v s)
    (fuel bytes : Nat) (loc : Locals) (e : Expr) (hnr : e.noReadSlice = true) :
    eval fuel bytes e1 loc e = eval fuel bytes e2 loc e :=
  runWait_noReadSlice_congr hP hH hS fuel 0 bytes (.eval e loc [])
    (by simp [Config.noReadSlice, hnr])

/-! ## Compositional Frame-Polymorphic Big-Step Proof Library (`StepsTo`, `EvalTo`, `LoopTo`) -/

/-- Exact `(kf, kb)`-cost deterministic transition sequence in the small-step machine. -/
inductive StepsTo (env : EvalEnv) : Nat → Nat → Config → Config → Prop where
  | refl (c : Config) : StepsTo env 0 0 c c
  | cons {k1 b1 : Nat} {c1 c2 c3 : Config} :
      step env c1 = .cont c2 →
      StepsTo env k1 b1 c2 c3 →
      StepsTo env (stepFuel env c1 + k1) (stepBytes env c1 + b1) c1 c3

theorem StepsTo.single {env : EvalEnv} {c1 c2 : Config} (h : step env c1 = .cont c2) :
    StepsTo env (stepFuel env c1) (stepBytes env c1) c1 c2 := by
  have h' := StepsTo.cons h (StepsTo.refl c2)
  simpa using h'

theorem StepsTo.trans {env : EvalEnv} {k1 b1 k2 b2 : Nat} {c1 c2 c3 : Config}
    (h1 : StepsTo env k1 b1 c1 c2) (h2 : StepsTo env k2 b2 c2 c3) :
    StepsTo env (k1 + k2) (b1 + b2) c1 c3 := by
  induction h1 with
  | refl _ => simpa using h2
  | cons hs _ ih =>
    have h' := StepsTo.cons hs (ih h2)
    simpa [Nat.add_assoc] using h'

theorem StepsTo.to_run {env : EvalEnv} {kf kb : Nat} {c1 c2 : Config}
    (h : StepsTo env kf kb c1 c2) :
    ∀ fuel bytes, run (kf + fuel) (kb + bytes) env c1 = run fuel bytes env c2 := by
  induction h with
  | refl _ => intro fuel bytes; simp [run]
  | @cons k1 b1 c1' c2' c3' hs _ ih =>
    intro fuel bytes
    have hpos := stepFuel_pos env c1'
    have hstep : run (stepFuel env c1' + k1 + fuel) (stepBytes env c1' + b1 + bytes) env c1' =
                 run (k1 + fuel) (b1 + bytes) env c2' := by
      unfold run
      rw [show stepFuel env c1' + k1 + fuel = (k1 + fuel + (stepFuel env c1' - 1)) + 1 by omega]
      simp only [runWait]
      have hnf : ¬ (k1 + fuel + (stepFuel env c1' - 1) + 1 < stepFuel env c1') := by omega
      have hnb : ¬ (stepBytes env c1' + b1 + bytes < stepBytes env c1') := by omega
      simp only [hnf, hnb, ite_false, hs]
      have hsub : stepBytes env c1' + b1 + bytes - stepBytes env c1' = b1 + bytes := by omega
      rw [hsub]
      exact runWait_wait_add (stepFuel env c1' - 1) (k1 + fuel) (b1 + bytes) env c2'
    rw [hstep, ih fuel bytes]

/-- Lift any `env.pureSandbox` reduction into a `.sub` sandbox with sufficient `subFuel`. -/
theorem StepsTo.sub_lift {env : EvalEnv} {kf kb : Nat} {c1 c2 : Config}
    (h : StepsTo env.pureSandbox kf kb c1 c2) :
    ∀ extra os, ∃ outerKf,
      StepsTo env outerKf kb (.sub (kf + extra) c1 os) (.sub extra c2 os) := by
  induction h with
  | refl c =>
    intro extra os
    exact ⟨0, by simpa using StepsTo.refl (.sub extra c os)⟩
  | @cons k1 b1 c1' c2' c3' hs _ ih =>
    intro extra os
    have hnf : ¬ (stepFuel env.pureSandbox c1' + k1 + extra < stepFuel env.pureSandbox c1') := by omega
    have hsubEq : stepFuel env.pureSandbox c1' + k1 + extra - stepFuel env.pureSandbox c1' = k1 + extra := by omega
    have h1 : step env (.sub (stepFuel env.pureSandbox c1' + k1 + extra) c1' os) =
              .cont (.sub (k1 + extra) c2' os) := by
      simp only [step, hnf, ite_false, hs, hsubEq]
    have hb1 : stepBytes env (.sub (stepFuel env.pureSandbox c1' + k1 + extra) c1' os) =
               stepBytes env.pureSandbox c1' := by
      simp only [stepBytes, hnf, ite_false, hs]
    rcases ih extra os with ⟨ok, hok⟩
    refine ⟨stepFuel env (.sub (stepFuel env.pureSandbox c1' + k1 + extra) c1' os) + ok, ?_⟩
    rw [← hb1]
    exact StepsTo.cons h1 hok

/-- Frame-polymorphic big-step evaluation (hides exact step/byte arithmetic so
    high-level AST proofs compose with zero hardcoded fuel constants!). -/
def EvalTo (env : EvalEnv) (loc : Locals) (e : Expr) (v : Val) : Prop :=
  ∃ kf kb, ∀ fs, StepsTo env kf kb (.eval e loc fs) (.ret v fs)

/-- Convert `EvalTo` to concrete `eval` outcome for any extra `(df, db)`. -/
theorem EvalTo.to_eval {env : EvalEnv} {loc : Locals} {e : Expr} {v : Val}
    (h : EvalTo env loc e v) :
    ∃ kf kb, ∀ df db, eval (kf + 1 + df) (kb + db) env loc e = .ok v df db := by
  rcases h with ⟨kf, kb, hfs⟩
  refine ⟨kf, kb, fun df db => ?_⟩
  unfold eval
  rw [Nat.add_assoc]
  rw [(hfs []).to_run (1 + df) db]
  unfold run
  rw [Nat.add_comm 1 df]
  simp [runWait, stepFuel, stepBytes, step]

/-- From `EvalTo`, ANY `(fuel, bytes)` yielding `.ok v' _ _` MUST yield `v' = v`! -/
theorem EvalTo.unique_ok {env : EvalEnv} {loc : Locals} {e : Expr} {v : Val}
    (h : EvalTo env loc e v) {fuel bytes : Nat} {v' : Val} {fl bl : Nat}
    (he : eval fuel bytes env loc e = .ok v' fl bl) : v' = v := by
  rcases h.to_eval with ⟨kf, kb, hto⟩
  exact eval_unique_ok he (hto 0 0)

/-! ### Compositional Rules for Every AST Node -/

theorem EvalTo.lit (env : EvalEnv) (loc : Locals) (v : Val) :
    EvalTo env loc (.lit v) v :=
  ⟨1, v.valSize, fun fs => StepsTo.single (c1 := .eval (.lit v) loc fs) (c2 := .ret v fs) rfl⟩

theorem EvalTo.var {env : EvalEnv} {loc : Locals} {x : String} {v : Val}
    (hl : lookupLocal x loc = some v) :
    EvalTo env loc (.var x) v :=
  ⟨1, 0, fun fs => StepsTo.single (c1 := .eval (.var x) loc fs) (c2 := .ret v fs) (by simp [step, hl])⟩

theorem EvalTo.letE {env : EvalEnv} {loc : Locals} {x : String} {rhs body : Expr} {v1 v2 : Val}
    (h1 : EvalTo env loc rhs v1) (h2 : EvalTo env ((x, v1) :: loc) body v2) :
    EvalTo env loc (.letE x rhs body) v2 := by
  rcases h1 with ⟨k1, b1, h1⟩
  rcases h2 with ⟨k2, b2, h2⟩
  refine ⟨1 + k1 + 1 + k2, 0 + b1 + 0 + b2, fun fs => ?_⟩
  exact (((StepsTo.single (c1 := .eval (.letE x rhs body) loc fs)
            (c2 := .eval rhs loc (.letBody x body loc :: fs)) rfl).trans
          (h1 _)).trans
          (StepsTo.single (c2 := .eval body ((x, v1) :: loc) fs) rfl)).trans
          (h2 fs)

theorem EvalTo.ifE_true {env : EvalEnv} {loc : Locals} {c t e : Expr} {v : Val}
    (hc : EvalTo env loc c (.bool true)) (ht : EvalTo env loc t v) :
    EvalTo env loc (.ifE c t e) v := by
  rcases hc with ⟨kc, bc, hc⟩
  rcases ht with ⟨kt, bt, ht⟩
  refine ⟨1 + kc + 1 + kt, 0 + bc + 0 + bt, fun fs => ?_⟩
  exact (((StepsTo.single (c1 := .eval (.ifE c t e) loc fs)
            (c2 := .eval c loc (.ifBranch t e loc :: fs)) rfl).trans
          (hc _)).trans
          (StepsTo.single (c2 := .eval t loc fs) rfl)).trans
          (ht fs)

theorem EvalTo.ifE_false {env : EvalEnv} {loc : Locals} {c t e : Expr} {v : Val}
    (hc : EvalTo env loc c (.bool false)) (he : EvalTo env loc e v) :
    EvalTo env loc (.ifE c t e) v := by
  rcases hc with ⟨kc, bc, hc⟩
  rcases he with ⟨ke, be, he⟩
  refine ⟨1 + kc + 1 + ke, 0 + bc + 0 + be, fun fs => ?_⟩
  exact (((StepsTo.single (c1 := .eval (.ifE c t e) loc fs)
            (c2 := .eval c loc (.ifBranch t e loc :: fs)) rfl).trans
          (hc _)).trans
          (StepsTo.single (c2 := .eval e loc fs) rfl)).trans
          (he fs)

theorem EvalTo.pair {env : EvalEnv} {loc : Locals} {a b : Expr} {va vb : Val}
    (ha : EvalTo env loc a va) (hb : EvalTo env loc b vb) :
    EvalTo env loc (.pair a b) (.pair va vb) := by
  rcases ha with ⟨ka, ba, ha⟩
  rcases hb with ⟨kb, bb, hb⟩
  refine ⟨1 + ka + 1 + kb + (Val.pair va vb).valSize,
          0 + ba + 0 + bb + (Val.pair va vb).valSize, fun fs => ?_⟩
  exact ((((StepsTo.single (c1 := .eval (.pair a b) loc fs)
              (c2 := .eval a loc (.pairL b loc :: fs)) rfl).trans
            (ha _)).trans
            (StepsTo.single (c1 := .ret va (.pairL b loc :: fs)) (c2 := .eval b loc (.pairR va :: fs)) rfl)).trans
            (hb _)).trans
            (StepsTo.single (c1 := .ret vb (.pairR va :: fs)) (c2 := .ret (.pair va vb) fs) rfl)

theorem EvalTo.fst {env : EvalEnv} {loc : Locals} {e : Expr} {va vb : Val}
    (he : EvalTo env loc e (.pair va vb)) :
    EvalTo env loc (.fst e) va := by
  rcases he with ⟨k, b, he⟩
  refine ⟨1 + k + 1, 0 + b + 0, fun fs => ?_⟩
  exact ((StepsTo.single (c1 := .eval (.fst e) loc fs) (c2 := .eval e loc (.fstF :: fs)) rfl).trans
          (he _)).trans
          (StepsTo.single (c1 := .ret (.pair va vb) (.fstF :: fs)) (c2 := .ret va fs) rfl)

theorem EvalTo.snd {env : EvalEnv} {loc : Locals} {e : Expr} {va vb : Val}
    (he : EvalTo env loc e (.pair va vb)) :
    EvalTo env loc (.snd e) vb := by
  rcases he with ⟨k, b, he⟩
  refine ⟨1 + k + 1, 0 + b + 0, fun fs => ?_⟩
  exact ((StepsTo.single (c1 := .eval (.snd e) loc fs) (c2 := .eval e loc (.sndF :: fs)) rfl).trans
          (he _)).trans
          (StepsTo.single (c1 := .ret (.pair va vb) (.sndF :: fs)) (c2 := .ret vb fs) rfl)

theorem EvalTo.tagOf {env : EvalEnv} {loc : Locals} {e : Expr} {v : Val}
    (he : EvalTo env loc e v) :
    EvalTo env loc (.tagOf e) (.str v.tagName) := by
  rcases he with ⟨k, b, he⟩
  refine ⟨1 + k + 1, 0 + b + (Val.str v.tagName).valSize, fun fs => ?_⟩
  exact ((StepsTo.single (c1 := .eval (.tagOf e) loc fs) (c2 := .eval e loc (.tagOfF :: fs)) rfl).trans
          (he _)).trans
          (StepsTo.single (c1 := .ret v (.tagOfF :: fs)) (c2 := .ret (.str v.tagName) fs) rfl)

theorem EvalTo.eq {env : EvalEnv} {loc : Locals} {a b : Expr} {va vb : Val}
    (ha : EvalTo env loc a va) (hb : EvalTo env loc b vb) :
    EvalTo env loc (.eq a b) (.bool (va == vb)) := by
  rcases ha with ⟨ka, ba, ha⟩
  rcases hb with ⟨kb, bb, hb⟩
  refine ⟨1 + ka + 1 + kb + (1 + va.valSize + vb.valSize), 0 + ba + 0 + bb + 0, fun fs => ?_⟩
  exact ((((StepsTo.single (c1 := .eval (.eq a b) loc fs) (c2 := .eval a loc (.eqL b loc :: fs)) rfl).trans
            (ha _)).trans
            (StepsTo.single (c1 := .ret va (.eqL b loc :: fs)) (c2 := .eval b loc (.eqR va :: fs)) rfl)).trans
            (hb _)).trans
            (StepsTo.single (c1 := .ret vb (.eqR va :: fs)) (c2 := .ret (.bool (va == vb)) fs) rfl)

theorem EvalTo.le {env : EvalEnv} {loc : Locals} {a b : Expr} {na nb : Nat}
    (ha : EvalTo env loc a (.nat na)) (hb : EvalTo env loc b (.nat nb)) :
    EvalTo env loc (.le a b) (.bool (decide (na ≤ nb))) := by
  rcases ha with ⟨ka, ba, ha⟩
  rcases hb with ⟨kb, bb, hb⟩
  refine ⟨1 + ka + 1 + kb + 1, 0 + ba + 0 + bb + 0, fun fs => ?_⟩
  exact ((((StepsTo.single (c1 := .eval (.le a b) loc fs) (c2 := .eval a loc (.leL b loc :: fs)) rfl).trans
            (ha _)).trans
            (StepsTo.single (c1 := .ret (.nat na) (.leL b loc :: fs)) (c2 := .eval b loc (.leR (.nat na) :: fs)) rfl)).trans
            (hb _)).trans
            (StepsTo.single (c1 := .ret (.nat nb) (.leR (.nat na) :: fs)) (c2 := .ret (.bool (decide (na ≤ nb))) fs) rfl)

theorem EvalTo.add {env : EvalEnv} {loc : Locals} {a b : Expr} {na nb : Nat}
    (ha : EvalTo env loc a (.nat na)) (hb : EvalTo env loc b (.nat nb)) :
    EvalTo env loc (.add a b) (.nat (na + nb)) := by
  rcases ha with ⟨ka, ba, ha⟩
  rcases hb with ⟨kb, bb, hb⟩
  refine ⟨1 + ka + 1 + kb + 1, 0 + ba + 0 + bb + 0, fun fs => ?_⟩
  exact ((((StepsTo.single (c1 := .eval (.add a b) loc fs) (c2 := .eval a loc (.addL b loc :: fs)) rfl).trans
            (ha _)).trans
            (StepsTo.single (c1 := .ret (.nat na) (.addL b loc :: fs)) (c2 := .eval b loc (.addR (.nat na) :: fs)) rfl)).trans
            (hb _)).trans
            (StepsTo.single (c1 := .ret (.nat nb) (.addR (.nat na) :: fs)) (c2 := .ret (.nat (na + nb)) fs) rfl)

theorem EvalTo.sub {env : EvalEnv} {loc : Locals} {a b : Expr} {na nb : Nat}
    (ha : EvalTo env loc a (.nat na)) (hb : EvalTo env loc b (.nat nb)) :
    EvalTo env loc (.sub a b) (.nat (na - nb)) := by
  rcases ha with ⟨ka, ba, ha⟩
  rcases hb with ⟨kb, bb, hb⟩
  refine ⟨1 + ka + 1 + kb + 1, 0 + ba + 0 + bb + 0, fun fs => ?_⟩
  exact ((((StepsTo.single (c1 := .eval (.sub a b) loc fs) (c2 := .eval a loc (.subL b loc :: fs)) rfl).trans
            (ha _)).trans
            (StepsTo.single (c1 := .ret (.nat na) (.subL b loc :: fs)) (c2 := .eval b loc (.subR (.nat na) :: fs)) rfl)).trans
            (hb _)).trans
            (StepsTo.single (c1 := .ret (.nat nb) (.subR (.nat na) :: fs)) (c2 := .ret (.nat (na - nb)) fs) rfl)

theorem EvalTo.div {env : EvalEnv} {loc : Locals} {a b : Expr} {na nb : Nat}
    (ha : EvalTo env loc a (.nat na)) (hb : EvalTo env loc b (.nat nb))
    (hpos : 0 < nb) :
    EvalTo env loc (.div a b) (.nat (na / nb)) := by
  cases nb with
  | zero => omega
  | succ b' =>
    rcases ha with ⟨ka, ba, ha⟩
    rcases hb with ⟨kb, bb, hb⟩
    refine ⟨1 + ka + 1 + kb + 1, 0 + ba + 0 + bb + 0, fun fs => ?_⟩
    exact ((((StepsTo.single (c1 := .eval (.div a b) loc fs) (c2 := .eval a loc (.divL b loc :: fs)) rfl).trans
              (ha _)).trans
              (StepsTo.single (c1 := .ret (.nat na) (.divL b loc :: fs)) (c2 := .eval b loc (.divR (.nat na) :: fs)) rfl)).trans
              (hb _)).trans
              (StepsTo.single (c1 := .ret (.nat (b' + 1)) (.divR (.nat na) :: fs)) (c2 := .ret (.nat (na / (b' + 1))) fs) rfl)

theorem EvalTo.host {env : EvalEnv} {loc : Locals} {h : HostHook} {arg : Expr} {va vr : Val}
    (ha : EvalTo env loc arg va) (hh : execHost env h va = .ok vr) :
    EvalTo env loc (.host h arg) vr := by
  rcases ha with ⟨ka, ba, ha⟩
  refine ⟨1 + ka + (1 + va.valSize), 0 + ba + vr.valSize, fun fs => ?_⟩
  have hs := StepsTo.single (env := env) (c1 := .ret va (.hostF h :: fs)) (c2 := .ret vr fs)
    (by simp [step, hh])
  simp only [stepFuel, stepBytes, hh] at hs
  exact ((StepsTo.single (c1 := .eval (.host h arg) loc fs) (c2 := .eval arg loc (.hostF h :: fs)) rfl).trans
          (ha _)).trans hs

/-! ### Compositional `loop` Induction Principle -/

inductive LoopTo (env : EvalEnv) (loc : Locals) (sv : String) (stepE : Expr) :
    Val → Val → Prop where
  | done {st res : Val} :
      EvalTo env ((sv, st) :: loc) stepE (.pair (.bool false) res) →
      LoopTo env loc sv stepE st res
  | cont {st nextSt res : Val} :
      EvalTo env ((sv, st) :: loc) stepE (.pair (.bool true) nextSt) →
      LoopTo env loc sv stepE nextSt res →
      LoopTo env loc sv stepE st res

theorem LoopTo.steps {env : EvalEnv} {loc : Locals} {sv : String} {stepE : Expr}
    {st res : Val} (hl : LoopTo env loc sv stepE st res) :
    ∃ kf kb, ∀ fs, StepsTo env kf kb (.eval stepE ((sv, st) :: loc) (.loopStep sv stepE loc :: fs)) (.ret res fs) := by
  induction hl with
  | @done st' res' hstep =>
    rcases hstep with ⟨ks, bs, hs⟩
    refine ⟨ks + 1, bs + 0, fun fs => ?_⟩
    exact (hs _).trans (StepsTo.single (c1 := .ret (.pair (.bool false) res') (.loopStep sv stepE loc :: fs)) (c2 := .ret res' fs) rfl)
  | @cont st' nextSt' res' hstep _ ih =>
    rcases hstep with ⟨ks, bs, hs⟩
    rcases ih with ⟨kr, br, hr⟩
    refine ⟨ks + 1 + kr, bs + 0 + br, fun fs => ?_⟩
    exact ((hs _).trans
            (StepsTo.single (c1 := .ret (.pair (.bool true) nextSt') (.loopStep sv stepE loc :: fs))
              (c2 := .eval stepE ((sv, nextSt') :: loc) (.loopStep sv stepE loc :: fs)) rfl)).trans
          (hr fs)

theorem EvalTo.loop {env : EvalEnv} {loc : Locals} {init : Expr} {sv : String} {stepE : Expr}
    {st0 res : Val} (hi : EvalTo env loc init st0) (hl : LoopTo env loc sv stepE st0 res) :
    EvalTo env loc (.loop init sv stepE) res := by
  rcases hi with ⟨ki, bi, hi⟩
  rcases hl.steps with ⟨kl, bl, hl⟩
  refine ⟨1 + ki + 1 + kl, 0 + bi + 0 + bl, fun fs => ?_⟩
  exact (((StepsTo.single (c1 := .eval (.loop init sv stepE) loc fs)
            (c2 := .eval init loc (.loopInit sv stepE loc :: fs)) rfl).trans
          (hi _)).trans
          (StepsTo.single (c2 := .eval stepE ((sv, st0) :: loc) (.loopStep sv stepE loc :: fs)) rfl)).trans
          (hl fs)

/-! ### Compositional `extraEval` Pure-Sandbox Rules & Exact Bridge -/

/-- Exact bridge: any `runWait` execution in `env.pureSandbox` returning `.ok v fl bl`
    lifts directly into a `.sub` sandbox transition to `("ok", v)`! -/
theorem runWait_pure_to_sub_ok {env : EvalEnv} :
    ∀ (subFuel wait subBytes : Nat) (inner : Config) {outVal : Val} {fl bl : Nat},
      runWait subFuel wait subBytes env.pureSandbox inner = .ok outVal fl bl →
      wait = 0 →
      ∀ os, ∃ ok ob, StepsTo env ok ob (.sub subFuel inner os) (.ret (.pair (.str "ok") outVal) os)
  | 0, _, _, _, _, _, _, h, _, _ => by cases h
  | subFuel + 1, 0, subBytes, inner, outVal, fl, bl, h, _, os => by
      simp only [runWait] at h
      by_cases hf : subFuel + 1 < stepFuel env.pureSandbox inner
      · simp [hf] at h
      · by_cases hb : subBytes < stepBytes env.pureSandbox inner
        · simp [hf, hb] at h
        · simp only [hf, hb, ite_false] at h
          cases hs : step env.pureSandbox inner with
          | done v =>
            rw [hs] at h; cases h
            refine ⟨stepFuel env (.sub (subFuel + 1) inner os), stepBytes env (.sub (subFuel + 1) inner os), ?_⟩
            exact StepsTo.single (by simp [step, hf, hs])
          | cont inner' =>
            simp only [hs] at h
            have hpos := stepFuel_pos env.pureSandbox inner
            have hrem : subFuel + 1 - stepFuel env.pureSandbox inner + (stepFuel env.pureSandbox inner - 1) = subFuel := by omega
            rw [← hrem, runWait_wait_add] at h
            rcases runWait_pure_to_sub_ok (subFuel + 1 - stepFuel env.pureSandbox inner) 0
              (subBytes - stepBytes env.pureSandbox inner) inner' h rfl os with ⟨ok, ob, hrest⟩
            exact ⟨stepFuel env (.sub (subFuel + 1) inner os) + ok,
                   stepBytes env (.sub (subFuel + 1) inner os) + ob,
                   StepsTo.cons (by simp [step, hf, hs]) hrest⟩
          | err _ =>
            rw [hs] at h; cases h
  | _ + 1, _ + 1, _, _, _, _, _, _, hw, _ => by cases hw

/-- Complete execution of `.sub subFuel inner os` in `env`: every `.sub` ALWAYS
    terminates in `EvalTo` form (either `("ok", v)`, `("out-of-fuel", nil)`, or
    `("err", msg)`), and `("ok", v)` implies `∃ bytes fl bl, run subFuel bytes env.pureSandbox inner = .ok v fl bl`! -/
theorem sub_total (env : EvalEnv) :
    ∀ (subFuel : Nat) (inner : Config),
      ∃ (res : Val) (ok ob : Nat),
        (∀ os, StepsTo env ok ob (.sub subFuel inner os) (.ret res os)) ∧
        (∀ v, res = .pair (.str "ok") v →
          ∃ bytes fl bl, run subFuel bytes env.pureSandbox inner = .ok v fl bl) := by
  intro subFuel
  refine Nat.strongRecOn subFuel ?_
  intro subFuel ih inner
  by_cases hf : subFuel < stepFuel env.pureSandbox inner
  · refine ⟨.pair (.str "out-of-fuel") .nil,
            stepFuel env (.sub subFuel inner []),
            stepBytes env (.sub subFuel inner []),
            fun os => ?_, fun v hv => absurd (Val.pair.inj hv).1 (by decide)⟩
    have h1 := StepsTo.single (env := env) (c1 := .sub subFuel inner os)
      (c2 := .ret (.pair (.str "out-of-fuel") .nil) os) (by simp [step, hf])
    simpa [stepFuel, stepBytes, hf] using h1
  · cases hs : step env.pureSandbox inner with
    | done v =>
      refine ⟨.pair (.str "ok") v,
              1 + stepFuel env.pureSandbox inner,
              (Val.pair (.str "ok") v).valSize,
              fun os => ?_, fun v' hv' => ?_⟩
      · have h1 := StepsTo.single (env := env) (c1 := .sub subFuel inner os)
          (c2 := .ret (.pair (.str "ok") v) os) (by simp [step, hf, hs])
        simpa [stepFuel, stepBytes, hf, hs] using h1
      · have heq := (Val.pair.inj hv').2; subst heq
        cases subFuel with
        | zero => have := stepFuel_pos env.pureSandbox inner; omega
        | succ sf' =>
          exact ⟨stepBytes env.pureSandbox inner, sf' + 1 - stepFuel env.pureSandbox inner, 0,
            by simp [run, runWait, hf, hs]⟩
    | err msg =>
      refine ⟨.pair (.str "err") (.str msg),
              1 + stepFuel env.pureSandbox inner,
              (Val.pair (.str "err") (.str msg)).valSize,
              fun os => ?_, fun v hv => absurd (Val.pair.inj hv).1 (by decide)⟩
      have h1 := StepsTo.single (env := env) (c1 := .sub subFuel inner os)
        (c2 := .ret (.pair (.str "err") (.str msg)) os) (by simp [step, hf, hs])
      simpa [stepFuel, stepBytes, hf, hs] using h1
    | cont inner' =>
      have hpos := stepFuel_pos env.pureSandbox inner
      have hlt : subFuel - stepFuel env.pureSandbox inner < subFuel := by omega
      rcases ih (subFuel - stepFuel env.pureSandbox inner) hlt inner' with ⟨res, ok, ob, hst, hok⟩
      refine ⟨res, (1 + stepFuel env.pureSandbox inner) + ok, stepBytes env.pureSandbox inner + ob,
              fun os => ?_, fun v hv => ?_⟩
      · have h1 : step env (.sub subFuel inner os) = .cont (.sub (subFuel - stepFuel env.pureSandbox inner) inner' os) := by
          simp [step, hf, hs]
        have hsf : stepFuel env (.sub subFuel inner os) = 1 + stepFuel env.pureSandbox inner := by
          simp [stepFuel, hf]
        have hsb : stepBytes env (.sub subFuel inner os) = stepBytes env.pureSandbox inner := by
          simp [stepBytes, hf, hs]
        rw [← hsf, ← hsb]
        exact StepsTo.cons h1 (hst os)
      · rcases hok v hv with ⟨bytes, fl, bl, hrun⟩
        cases subFuel with
        | zero => omega
        | succ sf' =>
          refine ⟨stepBytes env.pureSandbox inner + bytes, fl, bl, ?_⟩
          unfold run
          simp only [runWait, hf, ite_false]
          have hnb : ¬ (stepBytes env.pureSandbox inner + bytes < stepBytes env.pureSandbox inner) := by omega
          simp only [hnb, ite_false, hs]
          have hsubB : stepBytes env.pureSandbox inner + bytes - stepBytes env.pureSandbox inner = bytes := by omega
          rw [hsubB]
          have hrem : (sf' + 1 - stepFuel env.pureSandbox inner) + (stepFuel env.pureSandbox inner - 1) = sf' := by omega
          rw [← hrem, runWait_wait_add]
          exact hrun

theorem EvalTo.extraEval_ok {env : EvalEnv} {loc : Locals}
    {codeE inputE subFuelE innerE : Expr}
    {codeVal inputVal outVal : Val} {subFuel subBytes fl bl : Nat}
    (hc : EvalTo env loc codeE codeVal)
    (hi : EvalTo env loc inputE inputVal)
    (hf : EvalTo env loc subFuelE (.nat subFuel))
    (hdec : decodeExpr codeVal = some innerE)
    (hinner : eval subFuel subBytes env.pureSandbox [("input", inputVal)] innerE = .ok outVal fl bl) :
    EvalTo env loc (.extraEval codeE inputE subFuelE) (.pair (.str "ok") outVal) := by
  rcases hc with ⟨kc, bc, hc⟩
  rcases hi with ⟨ki, bi, hi⟩
  rcases hf with ⟨kf, bf, hf⟩
  rcases sub_total env subFuel (.eval innerE [("input", inputVal)] []) with ⟨res, ok, ob, hst, _⟩
  rcases runWait_pure_to_sub_ok subFuel 0 subBytes (.eval innerE [("input", inputVal)] []) hinner rfl [] with ⟨ok2, ob2, hst2⟩
  have hsubAll : ∃ ok3 ob3, ∀ fs, StepsTo env ok3 ob3 (.sub subFuel (.eval innerE [("input", inputVal)] []) fs) (.ret (.pair (.str "ok") outVal) fs) := by
    have hrunRes : run (ok + 1) (ob + 0) env (.sub subFuel (.eval innerE [("input", inputVal)] []) []) = .ok res 0 0 := by
      rw [(hst []).to_run 1 0]; simp [run, runWait, stepFuel, stepBytes, step]
    have hrunOk : run (ok2 + 1) (ob2 + 0) env (.sub subFuel (.eval innerE [("input", inputVal)] []) []) = .ok (.pair (.str "ok") outVal) 0 0 := by
      rw [hst2.to_run 1 0]; simp [run, runWait, stepFuel, stepBytes, step]
    have hEqRes : res = .pair (.str "ok") outVal := by
      have m1 := runWait_mono (ok + 1) 0 (ob + 0) env (.sub subFuel (.eval innerE [("input", inputVal)] []) []) hrunRes (ok2 + 1) (ob2 + 0)
      have m2 := runWait_mono (ok2 + 1) 0 (ob2 + 0) env (.sub subFuel (.eval innerE [("input", inputVal)] []) []) hrunOk (ok + 1) (ob + 0)
      rw [Nat.add_comm (ok2 + 1) (ok + 1), Nat.add_comm (ob2 + 0) (ob + 0)] at m2
      rw [m1] at m2
      exact (EvalResult.ok.inj m2).1
    subst hEqRes
    exact ⟨ok, ob, hst⟩
  rcases hsubAll with ⟨ok3, ob3, hsub⟩
  refine ⟨1 + kc + 1 + ki + 1 + kf + (1 + codeVal.valSize) + ok3,
          0 + bc + 0 + bi + 0 + bf + 0 + ob3, fun fs => ?_⟩
  have h3 := StepsTo.single (env := env)
    (c1 := .ret (.nat subFuel) (.extraEval3 codeVal inputVal :: fs))
    (c2 := .sub subFuel (.eval innerE [("input", inputVal)] []) fs) (by simp [step, hdec])
  simp only [stepFuel, stepBytes, hdec] at h3
  exact (((((((StepsTo.single (c1 := .eval (.extraEval codeE inputE subFuelE) loc fs)
                (c2 := .eval codeE loc (.extraEval1 inputE subFuelE loc :: fs)) rfl).trans
              (hc _)).trans
              (StepsTo.single (c1 := .ret codeVal (.extraEval1 inputE subFuelE loc :: fs)) (c2 := .eval inputE loc (.extraEval2 codeVal subFuelE loc :: fs)) rfl)).trans
              (hi _)).trans
              (StepsTo.single (c1 := .ret inputVal (.extraEval2 codeVal subFuelE loc :: fs)) (c2 := .eval subFuelE loc (.extraEval3 codeVal inputVal :: fs)) rfl)).trans
              (hf _)).trans h3).trans (hsub fs)

theorem EvalTo.extraEval_total {env : EvalEnv} {loc : Locals}
    {codeE inputE subFuelE innerE : Expr}
    {codeVal inputVal : Val} {subFuel : Nat}
    (hc : EvalTo env loc codeE codeVal)
    (hi : EvalTo env loc inputE inputVal)
    (hf : EvalTo env loc subFuelE (.nat subFuel))
    (hdec : decodeExpr codeVal = some innerE) :
    ∃ res, EvalTo env loc (.extraEval codeE inputE subFuelE) res ∧
      (∀ v, res = .pair (.str "ok") v →
        ∃ bytes fl bl, eval subFuel bytes env.pureSandbox [("input", inputVal)] innerE = .ok v fl bl) := by
  rcases hc with ⟨kc, bc, hc⟩
  rcases hi with ⟨ki, bi, hi⟩
  rcases hf with ⟨kf, bf, hf⟩
  rcases sub_total env subFuel (.eval innerE [("input", inputVal)] []) with ⟨res, ok, ob, hst, hok⟩
  refine ⟨res, ⟨1 + kc + 1 + ki + 1 + kf + (1 + codeVal.valSize) + ok,
                0 + bc + 0 + bi + 0 + bf + 0 + ob, fun fs => ?_⟩, hok⟩
  have h3 := StepsTo.single (env := env)
    (c1 := .ret (.nat subFuel) (.extraEval3 codeVal inputVal :: fs))
    (c2 := .sub subFuel (.eval innerE [("input", inputVal)] []) fs) (by simp [step, hdec])
  simp only [stepFuel, stepBytes, hdec] at h3
  exact (((((((StepsTo.single (c1 := .eval (.extraEval codeE inputE subFuelE) loc fs)
                (c2 := .eval codeE loc (.extraEval1 inputE subFuelE loc :: fs)) rfl).trans
              (hc _)).trans
              (StepsTo.single (c1 := .ret codeVal (.extraEval1 inputE subFuelE loc :: fs)) (c2 := .eval inputE loc (.extraEval2 codeVal subFuelE loc :: fs)) rfl)).trans
              (hi _)).trans
              (StepsTo.single (c1 := .ret inputVal (.extraEval2 codeVal subFuelE loc :: fs)) (c2 := .eval subFuelE loc (.extraEval3 codeVal inputVal :: fs)) rfl)).trans
              (hf _)).trans h3).trans (hst fs)

theorem EvalTo.extraEval_invalid {env : EvalEnv} {loc : Locals}
    {codeE inputE subFuelE : Expr} {codeVal inputVal : Val} {subFuel : Nat}
    (hc : EvalTo env loc codeE codeVal)
    (hi : EvalTo env loc inputE inputVal)
    (hf : EvalTo env loc subFuelE (.nat subFuel))
    (hdec : decodeExpr codeVal = none) :
    EvalTo env loc (.extraEval codeE inputE subFuelE) (.pair (.str "err") (.str "invalid-ast")) := by
  rcases hc with ⟨kc, bc, hc⟩
  rcases hi with ⟨ki, bi, hi⟩
  rcases hf with ⟨kf, bf, hf⟩
  refine ⟨1 + kc + 1 + ki + 1 + kf + (1 + codeVal.valSize),
          0 + bc + 0 + bi + 0 + bf + (Val.pair (.str "err") (.str "invalid-ast")).valSize, fun fs => ?_⟩
  have h3 := StepsTo.single (env := env)
    (c1 := .ret (.nat subFuel) (.extraEval3 codeVal inputVal :: fs))
    (c2 := .ret (.pair (.str "err") (.str "invalid-ast")) fs) (by simp [step, hdec])
  simp only [stepFuel, stepBytes, hdec] at h3
  exact ((((((StepsTo.single (c1 := .eval (.extraEval codeE inputE subFuelE) loc fs)
                (c2 := .eval codeE loc (.extraEval1 inputE subFuelE loc :: fs)) rfl).trans
              (hc _)).trans
              (StepsTo.single (c1 := .ret codeVal (.extraEval1 inputE subFuelE loc :: fs)) (c2 := .eval inputE loc (.extraEval2 codeVal subFuelE loc :: fs)) rfl)).trans
              (hi _)).trans
              (StepsTo.single (c1 := .ret inputVal (.extraEval2 codeVal subFuelE loc :: fs)) (c2 := .eval subFuelE loc (.extraEval3 codeVal inputVal :: fs)) rfl)).trans
              (hf _)).trans h3

/-! ## Morning Finding Contrast (`W2-2`): Step-Only Meter Vulnerability vs. Dual-Budget Closure -/

/-- Minimal 15-op core AST (ZERO `extraEval`, ZERO `host`!): doubles tree size `k` times. -/
def pairBombBody : Expr :=
  .ifE (.eq (.fst (.var "st")) (.lit (.nat 0)))
    (.pair (.lit (.bool false)) (.snd (.var "st")))
    (.pair (.lit (.bool true))
      (.pair (.sub (.fst (.var "st")) (.lit (.nat 1)))
             (.pair (.snd (.var "st")) (.snd (.var "st")))))

def pairBombExpr : Expr :=
  .loop (.pair (.var "input") (.lit (.nat 1))) "st" pairBombBody

def doubledVal : Nat → Val → Val
  | 0, v     => v
  | k + 1, v => doubledVal k (.pair v v)

theorem valLeaves_doubledVal (k : Nat) (v : Val) :
    (doubledVal k v).leaves = 2 ^ k * v.leaves := by
  induction k generalizing v with
  | zero => simp [doubledVal]
  | succ n ih =>
    simp only [doubledVal, ih, Val.leaves, Nat.pow_succ]
    rw [Nat.mul_assoc, Nat.two_mul]

/-- Legacy un-byte-metered step-only loop (charging flat 1 fuel per step and ZERO
    `byteBudget`), retained solely to prove the contrast theorem below! -/
def runStepOnly : Nat → EvalEnv → Config → Option Val
  | 0, _, _ => none
  | fuel + 1, env, cfg =>
    match step env cfg with
    | .done v    => some v
    | .cont cfg' => runStepOnly fuel env cfg'
    | .err _     => none

/-- Morning Finding Contrast Theorem A (Why Step-Only Metering Fails):
    Without `byteBudget` and size-proportional `pair` metering, the pure 15-op
    AST `pairBombExpr` builds a `2 ^ k`-leaf tree in ONLY `≤ 40 * k + 30` flat
    steps! (At `k = 40`: `< 1,630` steps constructs `1,099,511,627,776` leaves.) -/
theorem step_only_meter_vulnerable_to_exp_bomb (env : EvalEnv) (k : Nat) :
    pairBombExpr.usesExtraEval = false ∧
    pairBombExpr.usedHooks = [] ∧
    ∃ (steps : Nat),
      steps ≤ 40 * k + 30 ∧
      runStepOnly (steps + 1) env (.eval pairBombExpr [("input", .nat k)] []) = some (doubledVal k (.nat 1)) ∧
      (doubledVal k (.nat 1)).leaves = 2 ^ k := by
  have hstep1 : ∀ {c1 c2 : Config} {fuel : Nat},
      step env c1 = .cont c2 → runStepOnly (fuel + 1) env c1 = runStepOnly fuel env c2 := by
    intro c1 c2 fuel h; simp [runStepOnly, h]
  have hloop : ∀ (n : Nat) (v : Val),
      ∃ kl, kl ≤ 40 * n + 20 ∧
        ∀ fuel, runStepOnly (kl + fuel) env
          (.eval pairBombBody [("st", .pair (.nat n) v), ("input", .nat k)]
            [.loopStep "st" pairBombBody [("input", .nat k)]]) =
        runStepOnly fuel env (.ret (doubledVal n v) []) := by
    intro n
    induction n with
    | zero =>
      intro v
      refine ⟨17, by omega, fun fuel => ?_⟩
      rw [show 17 + fuel = fuel + 17 by omega]
      rfl
    | succ m ih =>
      intro v
      rcases ih (.pair v v) with ⟨kr, hkrB, hkr⟩
      refine ⟨33 + kr, by omega, fun fuel => ?_⟩
      have hne : (Val.nat (m + 1) == Val.nat 0) = false := by simp
      have hsub : m + 1 - 1 = m := by omega
      have h9 : ∀ f, runStepOnly (f + 9) env
            (.eval pairBombBody [("st", .pair (.nat (m + 1)) v), ("input", .nat k)]
              [.loopStep "st" pairBombBody [("input", .nat k)]]) =
            runStepOnly f env
              (.eval (.pair (.lit (.bool true))
                (.pair (.sub (.fst (.var "st")) (.lit (.nat 1)))
                       (.pair (.snd (.var "st")) (.snd (.var "st")))))
                [("st", .pair (.nat (m + 1)) v), ("input", .nat k)]
                [.loopStep "st" pairBombBody [("input", .nat k)]]) := by
        intro f
        simp only [pairBombBody, runStepOnly, step, lookupLocal, beq_self_eq_true, ite_true, hne]
      have h24 : ∀ f, runStepOnly (f + 24) env
            (.eval (.pair (.lit (.bool true))
              (.pair (.sub (.fst (.var "st")) (.lit (.nat 1)))
                     (.pair (.snd (.var "st")) (.snd (.var "st")))))
              [("st", .pair (.nat (m + 1)) v), ("input", .nat k)]
              [.loopStep "st" pairBombBody [("input", .nat k)]]) =
            runStepOnly f env
              (.eval pairBombBody [("st", .pair (.nat m) (.pair v v)), ("input", .nat k)]
                [.loopStep "st" pairBombBody [("input", .nat k)]]) := by
        intro f
        simp only [runStepOnly, step, lookupLocal, beq_self_eq_true, ite_true, hsub]
      rw [show 33 + kr + fuel = ((kr + fuel) + 24) + 9 by omega]
      rw [h9, h24, hkr fuel]
      rfl
  rcases hloop k (.nat 1) with ⟨kl, hklB, hkl⟩
  refine ⟨rfl, rfl, 7 + kl, by omega, ?_, by simp [valLeaves_doubledVal, Val.leaves]⟩
  rw [show 7 + kl + 1 = (kl + 1) + 7 by omega]
  have hinit : ∀ f,
      runStepOnly (f + 7) env (.eval pairBombExpr [("input", .nat k)] []) =
      runStepOnly f env
        (.eval pairBombBody [("st", .pair (.nat k) (.nat 1)), ("input", .nat k)]
          [.loopStep "st" pairBombBody [("input", .nat k)]]) := by
    intro f
    simp only [pairBombExpr, runStepOnly, step, lookupLocal, beq_self_eq_true, ite_true]
  rw [hinit, hkl 1]
  rfl

/-- Morning Finding Contrast Theorem B (Dual-Budget Meter Closes the Bomb):
    Under the hardened dual-budget `eval` (`TreeEval.eval`), for ANY `fuel`,
    `byteBudget`, `env`, and `k` where `byteBudget + 1 < 2 ^ k`, `pairBombExpr`
    can NEVER succeed with `.ok` (it MUST halt with `.outOfBytes` or `.outOfFuel`!) -/
theorem eval_pair_bomb_blocked (fuel bytes k : Nat) (env : EvalEnv)
    (hCap : bytes + 1 < 2 ^ k) :
    ∀ v fl bl, eval fuel bytes env [("input", .nat k)] pairBombExpr ≠ .ok v fl bl := by
  intro v fl bl hOk
  -- First prove `eval` on `pairBombExpr` can only produce `doubledVal k (.nat 1)`
  have hloop : ∀ (n : Nat) (acc : Val),
      LoopTo env [("input", .nat k)] "st" pairBombBody (.pair (.nat n) acc) (doubledVal n acc) := by
    intro n
    induction n with
    | zero =>
      intro acc
      let loc0 : Locals := [("st", .pair (.nat 0) acc), ("input", .nat k)]
      exact LoopTo.done (EvalTo.ifE_true
        (EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := loc0) (x := "st") (v := .pair (.nat 0) acc) rfl))
                   (EvalTo.lit env loc0 (.nat 0)))
        (EvalTo.pair (EvalTo.lit env loc0 (.bool false))
          (EvalTo.snd (EvalTo.var (env := env) (loc := loc0) (x := "st") (v := .pair (.nat 0) acc) rfl))))
    | succ m ih =>
      intro acc
      let loc0 : Locals := [("st", .pair (.nat (m + 1)) acc), ("input", .nat k)]
      have hne : (Val.nat (m + 1) == Val.nat 0) = false := by simp
      have hc : EvalTo env loc0 (.eq (.fst (.var "st")) (.lit (.nat 0))) (.bool false) := by
        have h := EvalTo.eq (EvalTo.fst (EvalTo.var (env := env) (loc := loc0) (x := "st") (v := .pair (.nat (m + 1)) acc) rfl))
                            (EvalTo.lit env loc0 (.nat 0))
        rw [hne] at h; exact h
      have hnext := EvalTo.pair (EvalTo.lit env loc0 (.bool true))
        (EvalTo.pair
          (EvalTo.sub (EvalTo.fst (EvalTo.var (env := env) (loc := loc0) (x := "st") (v := .pair (.nat (m + 1)) acc) rfl))
                      (EvalTo.lit env loc0 (.nat 1)))
          (EvalTo.pair
            (EvalTo.snd (EvalTo.var (env := env) (loc := loc0) (x := "st") (v := .pair (.nat (m + 1)) acc) rfl))
            (EvalTo.snd (EvalTo.var (env := env) (loc := loc0) (x := "st") (v := .pair (.nat (m + 1)) acc) rfl))))
      have hsub : m + 1 - 1 = m := by omega
      rw [hsub] at hnext
      exact LoopTo.cont (EvalTo.ifE_false hc hnext) (ih (.pair acc acc))
  have hev : EvalTo env [("input", .nat k)] pairBombExpr (doubledVal k (.nat 1)) :=
    EvalTo.loop (EvalTo.pair (EvalTo.var (env := env) (loc := [("input", .nat k)]) (x := "input") rfl)
                             (EvalTo.lit env [("input", .nat k)] (.nat 1)))
                (hloop k (.nat 1))
  have hvEq : v = doubledVal k (.nat 1) := hev.unique_ok hOk
  have hbound := (eval_valSize_bounded fuel bytes env [("input", .nat k)] pairBombExpr hOk).2
  rw [hvEq] at hbound
  have hlv : (doubledVal k (.nat 1)).leaves = 2 ^ k := by simp [valLeaves_doubledVal, Val.leaves]
  have hloc : maxLocSize [("input", .nat k)] = 1 := rfl
  omega

end Waist2
