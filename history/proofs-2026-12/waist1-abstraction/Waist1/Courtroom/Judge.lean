/-
  Waist1/Courtroom/Judge.lean
  -----------------------------------------------------------------------------
  Executable Lean 4.36.0 Metaprogram Auditor for Softland Waist 1 Abstractions.

  Provides:
  - `#judge_candidate <ConstName>` : full Tier-0 admissibility audit + Tier-1
    objective metrics (C_DAG, C_branch, Emergence Profile (n3, n2, n1), E_free,
    Mean Modular Proof Footprint F_mod, Joint Modular MDL J_MDL, T_nec, Irred).
  - `#compare_candidates <C1> <C2>` : head-to-head Pareto + J_MDL comparison.
  - Struct-Bundling Antidote: traces atomic support at the
    `(constName | (structName, fieldIdx))` level (`Expr.proj` + projection fns),
    NEVER unfolding whole tracked structure bundles on projection, so bundling
    unrelated mechanisms in a wrapper `structure` cannot fake Level-2 sharing.
  - Build-time self-test suite (`#run_judge_selftests`) using `withoutModifyingEnv`
    verifying detection of:
      (1) `sorryAx` & custom axiom smuggling (G1),
      (2) `noncomputable` (`Classical.choice`) in executable kernel (G2),
      (3) Hypothesis smuggling (`False → W1Candidate`) via end-to-end `evaluateCandidate` (G3),
      (4) Struct-Bundling cheat (two unrelated guards in one `structure` share 0
          atomic units under `Expr.proj` tracing),
      (5) Domain-guard smuggling inside `shell` (G6) & DAG anti-bundling.

  Zero `sorry`, zero custom axioms, zero warnings, Lean 4.36.0 (`Init`/`Std`/`Lean`).
-/
import Lean
import Waist1.Courtroom.Witnesses

namespace Waist1.Courtroom.Judge

open Lean Elab Command Meta

/-! ### 1. Formatting Helpers (Exact Deterministic Fixed-Point) -/

/-- Format `num / den` as `XX.X%`. -/
def fmtPct (num den : Nat) : String :=
  if den == 0 then "0.0%"
  else
    let scaled := (num * 1000) / den
    s!"{scaled / 10}.{scaled % 10}%"

/-- Format `num / den` as `X.XX`. -/
def fmtRatio2 (num den : Nat) : String :=
  if den == 0 then "0.00"
  else
    let scaled := (num * 100) / den
    let frac := scaled % 100
    let fracStr := if frac < 10 then s!"0{frac}" else s!"{frac}"
    s!"{scaled / 100}.{fracStr}"

/-! ### 2. Basis Classification & Atomic Support Key (Struct-Bundling Antidote) -/

/-- Standard basis `B_0` + fixed Courtroom interface prefixes excluded from
    candidate kernel complexity `Clos(K, I) \ B_0`. -/
def isStandardBasisName (n : Name) : Bool :=
  if (`Waist1.Courtroom.Judge.SelfTest).isPrefixOf n then false
  else
    let root := n.getRoot
    root == `Init || root == `Std || root == `Lean ||
    root == `Nat || root == `Int || root == `Bool || root == `List ||
    root == `Array || root == `Option || root == `Prod || root == `Sum ||
    root == `Fin || root == `String || root == `Char || root == `UInt8 ||
    root == `UInt16 || root == `UInt32 || root == `UInt64 || root == `ByteArray ||
    root == `Eq || root == `And || root == `Or || root == `Not || root == `Iff ||
    root == `Exists || root == `Subtype || root == `Decidable || root == `BEq ||
    root == `Ord || root == `Ordering || root == `Inhabited || root == `Repr ||
    root == `Nonempty || root == `Classical || root == `Quot || root == `Quotient ||
    root == `Prop || root == `True || root == `False || root == `Empty || root == `PEmpty ||
    root == `Unit || root == `PUnit || root == `ULift || root == `PLift ||
    root == `id || root == `Function || root == `ite || root == `dite || root == `cond ||
    root == `HAdd || root == `HSub || root == `HMul || root == `HDiv || root == `HMod ||
    root == `HAppend || root == `LE || root == `LT || root == `GE || root == `GT ||
    root == `Add || root == `Sub || root == `Mul || root == `Div || root == `Mod ||
    root == `OfNat || root == `ToString || root == `Hashable || root == `Membership ||
    root == `GetElem || root == `ForIn || root == `Functor || root == `Monad ||
    root == `Pure || root == `Bind || root == `Seq || root == `LawfulBEq ||
    root == `Ne || root == `absurd || root == `congrArg || root == `congrFun ||
    root == `propext || root == `sorryAx || root == `rfl || root == `Eq.refl ||
    (`Waist1.Courtroom).isPrefixOf n

/-- Allowed standard Lean logical axioms in proofs (G1). -/
def isAllowedAxiom (ax : Name) : Bool :=
  ax == ``propext || ax == ``Quot.sound || ax == ``Classical.choice

/--
  Atomic Support Unit — **Struct-Bundling Antidote**.
  Tracks both standalone constants AND individual structure fields `(structName, idx)`
  from both kernel `Expr.proj` and generated projection functions.
  Bundling two independent mechanisms into one wrapper `structure` yields two
  disjoint `.field s 0` and `.field s 1` units — zero fake sharing!
-/
inductive AtomicUnit where
  | const (name : Name)
  | field (structName : Name) (idx : Nat)
  deriving BEq, Hashable, Repr

def AtomicUnit.toString : AtomicUnit → String
  | .const n      => n.toString
  | .field s idx  => s!"{s}#{idx}"

/-- Check if an expression head is a conditional decision / branch point. -/
def isBranchHead (fn : Name) : Bool :=
  fn == ``ite || fn == ``dite || fn == ``cond ||
  fn == ``Bool.casesOn || fn == ``Bool.rec ||
  (match fn with
   | .str _ "casesOn" => true
   | .str _ "recOn"   => true
   | _                => false)

/-- Domain-value comparison / guard / branchless-arithmetic heads forbidden
    inside a G6-pure `shell` (V2 Airtight G6: bans `Bool.casesOn`/`Bool.rec`,
    branchless `Nat.sub` max/min, and `Nat.max`/`Nat.min`, while keeping
    `Verdict.casesOn`, `Option.casesOn`, `List.casesOn`, and structural tries). -/
def isForbiddenShellGuardHead (fn : Name) : Bool :=
  fn == ``Nat.ble || fn == ``Nat.blt || fn == ``Nat.beq ||
  fn == ``Nat.decLe || fn == ``Nat.decLt || fn == ``Nat.decEq ||
  fn == ``Nat.sub || fn == ``HSub.hSub || fn == ``Sub.sub ||
  fn == ``Nat.max || fn == ``Nat.min || fn == ``Max.max || fn == ``Min.min ||
  fn == ``BEq.beq || fn == ``Decidable.decide ||
  fn == ``ite || fn == ``dite || fn == ``cond ||
  fn == ``Bool.casesOn || fn == ``Bool.rec ||
  fn == ``Waist1.Courtroom.voiceWeight ||
  fn == ``Waist1.Courtroom.totalWeight ||
  fn == ``Waist1.Courtroom.ownerWeight ||
  fn == ``Waist1.Courtroom.isOwner

/-! ### 3. Hash-Consed Kernel `Expr` DAG & Branch Counter -/

structure DagAcc where
  visited  : Std.HashSet Expr := {}
  nodes    : Nat := 0
  branches : Nat := 0

/-- Walk an `Expr` collecting unique hash-consed AST nodes and branch points.
    Preserves genuine DAG sharing via `visited`, while unfolding user definitions
    at the closure level defeats bundling and alias-wrapping cheats. -/
partial def countExprDag (e : Expr) (acc : DagAcc) : DagAcc :=
  if acc.visited.contains e then acc
  else
    let acc := { acc with visited := acc.visited.insert e, nodes := acc.nodes + 1 }
    match e with
    | .app f a =>
        let isBr := match e.getAppFn with
          | .const fn _ => isBranchHead fn
          | _           => false
        let addBr := if isBr && !f.isApp then 1 else 0
        let acc := { acc with branches := acc.branches + addBr }
        let acc := countExprDag f acc
        countExprDag a acc
    | .lam _ ty body _ =>
        let acc := countExprDag ty acc
        countExprDag body acc
    | .forallE _ ty body _ =>
        let acc := countExprDag ty acc
        countExprDag body acc
    | .letE _ _ val body _ =>
        let acc := countExprDag val acc
        countExprDag body acc
    | .mdata _ inner =>
        countExprDag inner acc
    | .proj _ _ inner =>
        countExprDag inner acc
    | _ => acc

/-- Check whether a constant has a `Prop` type (theorem / predicate proof). -/
def isPropConst (env : Environment) (c : Name) : MetaM Bool := do
  match env.find? c with
  | none => return false
  | some (.thmInfo _) => return true
  | some info =>
      try
        let sort ← inferType info.type
        return sort.isProp
      catch _ =>
        return false

/-! ### 4. Transitive Executable Kernel Closure Collector -/

/-- Collect all non-standard-basis operational constants transitively referenced
    by root `Expr`s (`shell`, `mechanisms`, `system`). -/
partial def collectKernelClosure (env : Environment) (roots : List Expr) :
    MetaM (Std.HashSet Name) := do
  let mut visited : Std.HashSet Name := {}
  let mut queue : Array Name := #[]
  for r in roots do
    for c in r.getUsedConstants do
      if !isStandardBasisName c && !visited.contains c then
        visited := visited.insert c
        queue := queue.push c
  let mut idx := 0
  let mut result : Std.HashSet Name := {}
  while idx < queue.size do
    let c := queue[idx]!
    idx := idx + 1
    let isP ← isPropConst env c
    if !isP then
      result := result.insert c
      match env.find? c with
      | some info =>
          let mut refs : Array Name := info.type.getUsedConstants
          match info.value? with
          | some v => refs := refs ++ v.getUsedConstants
          | none   => pure ()
          match info with
          | .inductInfo ind =>
              for ctor in ind.ctors do
                if let some cinfo := env.find? ctor then
                  refs := refs ++ cinfo.type.getUsedConstants
          | _ => pure ()
          for ref in refs do
            if !isStandardBasisName ref && !visited.contains ref then
              visited := visited.insert ref
              queue := queue.push ref
      | none => pure ()
  return result

/-! ### 5. G6 Shell Purity Inspector -/

structure ShellAcc where
  visitedExpr : Std.HashSet Expr := {}
  seenDefs    : Std.HashSet Name := {}
  offenders   : Array Name := #[]

/-- Check `shell` for hidden domain guards (G6).
    Walks `shell` and candidate-local helper defs it invokes WITHOUT
    substituting `mechanisms`, with full `Expr` DAG memoization.
    Returns list of offending guard heads found. -/
partial def checkShellPurity (env : Environment) (shellExpr : Expr) :
    Array Name :=
  let rec visitExpr (e : Expr) (acc : ShellAcc) : ShellAcc :=
    if acc.visitedExpr.contains e then acc
    else
      let acc := { acc with visitedExpr := acc.visitedExpr.insert e }
      match e with
      | .const fn _ =>
          if isForbiddenShellGuardHead fn then
            let offs := if acc.offenders.contains fn then acc.offenders else acc.offenders.push fn
            { acc with offenders := offs }
          else if !isStandardBasisName fn && !acc.seenDefs.contains fn then
            let acc := { acc with seenDefs := acc.seenDefs.insert fn }
            match env.find? fn with
            | some (.defnInfo d) =>
                if (env.getProjectionFnInfo? fn).isSome then acc
                else visitExpr d.value acc
            | _ => acc
          else acc
      | .app f a =>
          visitExpr a (visitExpr f acc)
      | .lam _ ty body _ =>
          visitExpr body (visitExpr ty acc)
      | .forallE _ ty body _ =>
          visitExpr body (visitExpr ty acc)
      | .letE _ _ val body _ =>
          visitExpr body (visitExpr val acc)
      | .mdata _ inner => visitExpr inner acc
      | .proj _ _ inner => visitExpr inner acc
      | _ => acc
  (visitExpr shellExpr {}).offenders

/-! ### 6. Atomic Constant + `Expr.proj` Support Tracer (Struct-Bundling Antidote) -/

/-- Canonicalize a projection function name (e.g. `Bundle.guardA`) to its
    `AtomicUnit.field structName idx`. -/
def projFnToAtomicUnit? (env : Environment) (fn : Name) : Option AtomicUnit :=
  match env.getProjectionFnInfo? fn, env.getProjectionStructureName? fn with
  | some pinfo, some sName => some (.field sName pinfo.i)
  | _, _                   => none

/-- Check whether `c` is a structure type or structure constructor name. -/
def isStructOrCtor (env : Environment) (c : Name) : Bool :=
  if (getStructureInfo? env c).isSome then true
  else
    match env.find? c with
    | some (.ctorInfo ci) => (getStructureInfo? env ci.induct).isSome
    | _ => false

/-- Check whether a constant's type head is a tracked structure (e.g. `bundledInst : BundledGuards`
    or `mechanisms : ShellParams`), so we do NOT unfold the entire bundle into all sibling fields! -/
def isTrackedStructValue (env : Environment) (isTrackedStruct : Name → Bool)
    (c : Name) : Bool :=
  match env.find? c with
  | some (.defnInfo d) =>
      match d.type.getAppFn with
      | .const tyName _ => isTrackedStruct tyName && (getStructureInfo? env tyName).isSome
      | _               => false
  | _ => false

structure SupportAcc where
  visitedExpr : Std.HashSet Expr := {}
  seenConsts  : Std.HashSet Name := {}
  units       : Std.HashSet AtomicUnit := {}

/--
  Extract the exact set of candidate `AtomicUnit`s referenced in `rootExpr`
  (transitively walking candidate helper theorems and definitions with O(|E|)
  `Expr` DAG memoization).
  Crucially (Struct-Bundling Antidote):
  - `Expr.proj sName idx inner` records `AtomicUnit.field sName idx` and does NOT
    unfold whole sibling fields of `inner` if `inner` is a tracked struct bundle.
  - Projection functions `sName.field` (including multi-arg curried applications!)
    map via `getProjectionFnInfo?` to `AtomicUnit.field sName idx`, visiting ALL
    arguments except a tracked-struct value bundle at `pinfo.numParams`.
  - Constants whose type is a tracked structure (like `mechanisms : ShellParams`)
    are NOT unfolded as whole bundles into unrelated sibling fields.
  - For `rfl`-proved helper lemmas (`Eq.refl`), we also inspect `t.type` so
    definitional-equality proofs still attribute the exact projected fields!
-/
partial def extractAtomicSupport (env : Environment)
    (kernelClosure : Std.HashSet Name) (shellParamsStruct? : Option Name)
    (rootExpr : Expr) : Std.HashSet AtomicUnit :=
  let isTrackedStruct (sName : Name) : Bool :=
    !isStandardBasisName sName &&
    (kernelClosure.contains sName || shellParamsStruct? == some sName)
  let rec visit (e : Expr) (acc : SupportAcc) : SupportAcc :=
    if acc.visitedExpr.contains e then acc
    else
      let acc := { acc with visitedExpr := acc.visitedExpr.insert e }
      match e with
      | .proj sName idx inner =>
          let acc :=
            if isTrackedStruct sName then
              { acc with units := acc.units.insert (.field sName idx) }
            else acc
          -- If `inner` is a tracked struct value constant, do NOT unfold sibling fields
          match inner.getAppFn with
          | .const c _ =>
              if isTrackedStructValue env isTrackedStruct c then acc
              else visit inner acc
          | _ => visit inner acc
      | .const fn _ =>
          if isStandardBasisName fn then acc
          else
            match projFnToAtomicUnit? env fn with
            | some (.field sName idx) =>
                if isTrackedStruct sName then
                  { acc with units := acc.units.insert (.field sName idx) }
                else acc
            | _ =>
                if acc.seenConsts.contains fn then acc
                else
                  let acc := { acc with seenConsts := acc.seenConsts.insert fn }
                  -- Never unfold whole tracked-structure value bundles (prevents cross-field bleed!)
                  if isTrackedStructValue env isTrackedStruct fn then
                    acc
                  else
                    let acc :=
                      if kernelClosure.contains fn && !isStructOrCtor env fn then
                        { acc with units := acc.units.insert (.const fn) }
                      else acc
                    match env.find? fn with
                    | some (.thmInfo t) =>
                        let acc := visit t.value acc
                        -- If proved definitionally (`Eq.refl`), also trace constants/projs in `t.type`
                        if t.value.getAppFn.isConstOf ``Eq.refl then
                          visit t.type acc
                        else acc
                    | some (.defnInfo d) => visit d.value acc
                    | _                  => acc
      | .app _ _ =>
          -- Handle the full spine so curried multi-arg projection-fn applications
          -- visit EVERY argument (except a tracked-struct bundle at `pinfo.numParams`).
          let fn := e.getAppFn
          let args := e.getAppArgs
          match fn with
          | .const fnName _ =>
              match env.getProjectionFnInfo? fnName, env.getProjectionStructureName? fnName with
              | some pinfo, some sName =>
                  let acc :=
                    if isTrackedStruct sName then
                      { acc with units := acc.units.insert (.field sName pinfo.i) }
                    else acc
                  (args.zipIdx).foldl (fun a (arg, j) =>
                    let skipStructVal :=
                      j == pinfo.numParams &&
                      match arg.getAppFn with
                      | .const c _ => isTrackedStructValue env isTrackedStruct c
                      | _          => false
                    if skipStructVal then a else visit arg a) acc
              | _, _ =>
                  args.foldl (fun a arg => visit arg a) (visit fn acc)
          | _ =>
              args.foldl (fun a arg => visit arg a) (visit fn acc)
      | .lam _ _ body _ =>
          visit body acc
      | .forallE _ ty body _ =>
          visit body (visit ty acc)
      | .letE _ _ val body _ =>
          visit body (visit val acc)
      | .mdata _ inner => visit inner acc
      | _ => acc
  (visit rootExpr {}).units

/-! ### 7. Report Data Structure & Core Evaluation Engine -/

structure JudgeReport where
  candidateName       : Name
  -- Tier 0 Gates
  g1_axiomsPass       : Bool
  g1_forbiddenAxioms  : Array Name
  g2_computablePass   : Bool
  g2_noncompDecls     : Array Name
  g2_unsafeDecls      : Array Name
  g3_closedTypePass   : Bool
  g6_shellPurePass    : Bool
  g6_shellOffenders   : Array Name
  admissible          : Bool
  -- Tier 1 Metrics
  kernelDeclCount     : Nat
  cDAG                : Nat
  cBranch             : Nat
  shellDAG            : Nat
  n3_parametric       : Nat
  n2_algebraic        : Nat
  n1_irreducible      : Nat
  distinctMechanisms  : Nat
  /-- Mean modular proof footprint scaled by 1000 (`0..1000`). -/
  fModMilli           : Nat
  /-- Joint Modular MDL `C_DAG * (1 + F_mod)` scaled by 100. -/
  jMDL100             : Nat
  refusalTotal        : Nat
  refusalCertsCount   : Nat
  irredCertsCount     : Nat
  deriving Repr

/-- Extract a natural number literal from a reduced `Expr` (fallback 0).
    Handles `Expr.lit (.natVal n)`, `OfNat.ofNat`, and `Nat.zero`/`Nat.succ`. -/
partial def evalNatExpr (e : Expr) : MetaM Nat := do
  let e ← whnf e
  if let some n := e.rawNatLit? then return n
  if let some n := e.nat? then return n
  match e with
  | .const ``Nat.zero _ => return 0
  | .app (.const ``Nat.succ _) inner => return 1 + (← evalNatExpr inner)
  | _ => return 0

/-- Check if `n` names one of the fixed Courtroom law predicates (`Law_1..51` or `lawByIdx`). -/
def isCourtroomLawName (n : Name) : Bool :=
  n == ``Waist1.Courtroom.lawByIdx ||
  match n with
  | .str (.str (.str .anonymous "Waist1") "Courtroom") s => s.startsWith "Law_"
  | _ => false

/-- Check if `n` names any Courtroom law, witness, or attack predicate. -/
def isCourtroomSpecName (n : Name) : Bool :=
  isCourtroomLawName n ||
  match n with
  | .str (.str (.str .anonymous "Waist1") "Courtroom") s =>
      s.startsWith "Witness_" || s.startsWith "Attack_" ||
      s == "All51Laws" || s == "AllWitnesses" || s == "AllAntiAttacks"
  | _ => false

/-- Validate that a certificate's `statement : Prop` actually states a negation
    (`Not` / `→ False`) of a Courtroom predicate matching `pred` (rejecting dummy
    `True` / `1 = 1` certs!). Unfolds up to 2 layers of candidate alias defs. -/
partial def isValidNegatedCourtroomStmt (env : Environment) (pred : Name → Bool)
    (stmt : Expr) (fuel : Nat := 2) : Bool :=
  let consts := stmt.getUsedConstants
  let hasNeg := consts.contains ``Not || consts.contains ``False
  let hasTarget := consts.any pred
  if hasNeg && hasTarget then true
  else if fuel == 0 then false
  else
    consts.any fun c =>
      if isStandardBasisName c then false
      else
        match env.find? c with
        | some (.defnInfo d) => isValidNegatedCourtroomStmt env pred d.value (fuel - 1)
        | _                  => false

/-- Count `(validCerts, totalCerts)` in a `List RefusalCert` expression, verifying
    each `RefusalCert.statement` actually proves `¬ Law_i ...` or `¬ lawByIdx ...`. -/
partial def evalRefusalCertStats (env : Environment) (e : Expr) : MetaM (Nat × Nat) := do
  let e ← whnf e
  match e.getAppFn with
  | .const ``List.nil _  => return (0, 0)
  | .const ``List.cons _ =>
      let args := e.getAppArgs
      if args.size ≥ 3 then
        let head ← whnf args[1]!
        let validHead :=
          match head.getAppFn with
          | .const ``Waist1.Courtroom.RefusalCert.mk _ =>
              let hArgs := head.getAppArgs
              if h : 2 < hArgs.size then
                isValidNegatedCourtroomStmt env isCourtroomLawName hArgs[2]
              else false
          | _ => false
        let (vRest, tRest) ← evalRefusalCertStats env args[2]!
        return (vRest + (if validHead then 1 else 0), tRest + 1)
      else return (0, 0)
  | _ => return (0, 0)

/-- Count `(validCerts, totalCerts)` in a `List IrredCert` expression, verifying
    each `IrredCert.statement` actually negates a Courtroom law/witness/attack. -/
partial def evalIrredCertStats (env : Environment) (e : Expr) : MetaM (Nat × Nat) := do
  let e ← whnf e
  match e.getAppFn with
  | .const ``List.nil _  => return (0, 0)
  | .const ``List.cons _ =>
      let args := e.getAppArgs
      if args.size ≥ 3 then
        let head ← whnf args[1]!
        let validHead :=
          match head.getAppFn with
          | .const ``Waist1.Courtroom.IrredCert.mk _ =>
              let hArgs := head.getAppArgs
              if h : 1 < hArgs.size then
                isValidNegatedCourtroomStmt env isCourtroomSpecName hArgs[1]
              else false
          | _ => false
        let (vRest, tRest) ← evalIrredCertStats env args[2]!
        return (vRest + (if validHead then 1 else 0), tRest + 1)
      else return (0, 0)
  | _ => return (0, 0)

/-- Count elements of a reduced `List` expression. -/
partial def evalListLength (e : Expr) : MetaM Nat := do
  let e ← whnf e
  match e.getAppFn with
  | .const ``List.nil _  => return 0
  | .const ``List.cons _ =>
      let args := e.getAppArgs
      if args.size ≥ 3 then
        return 1 + (← evalListLength args[2]!)
      else return 0
  | _ => return 0

/-- Extract field expressions when `mechanismsExpr` reduces to a structure
    constructor `S.mk f_0 f_1 ... f_{m-1}` for exact hash-consed per-field DAG accounting. -/
def extractMechanismFieldExprs (mechanismsExpr : Expr) :
    MetaM (Std.HashMap (Name × Nat) Expr) := do
  let m ← whnf mechanismsExpr
  let fn := m.getAppFn
  let args := m.getAppArgs
  let env ← getEnv
  let mut table : Std.HashMap (Name × Nat) Expr := {}
  match fn with
  | .const ctorName _ =>
      match env.find? ctorName with
      | some (.ctorInfo ci) =>
          let numParams := ci.numParams
          for i in [0 : ci.numFields] do
            let argIdx := numParams + i
            if h : argIdx < args.size then
              table := table.insert (ci.induct, i) args[argIdx]
      | _ => pure ()
  | _ => pure ()
  return table

/-- Add a single `AtomicUnit`'s kernel expression into a shared hash-consed `DagAcc`. -/
def addUnitToDag (env : Environment) (fieldExprs : Std.HashMap (Name × Nat) Expr)
    (u : AtomicUnit) (acc : DagAcc) : DagAcc :=
  match u with
  | .field sName idx =>
      match fieldExprs.get? (sName, idx) with
      | some e => countExprDag e acc
      | none   => acc
  | .const c =>
      match env.find? c with
      | some (.defnInfo d) => countExprDag d.value acc
      | some info          => countExprDag info.type acc
      | none               => acc

/-- Concrete `Fin 51` constructor for zero-metavariable metaprogramming dispatch. -/
def fin51OfNat (i : Nat) : Fin 51 := Fin.ofNat 51 i

/-- Unwrap a constructor application (`targetCtor`), stepping through `defnInfo`
    and `thmInfo` constants via `info.value? (allowOpaque := true)` so `Prop`-valued
    structure fields like `W1CandidateCore.laws` / `All51Laws.mk` extract cleanly
    without reducing individual proof terms via `whnf`. -/
partial def unwrapCtorArgs (env : Environment) (targetCtor : Name) (e : Expr)
    (fuel : Nat := 16) : MetaM (Option (Array Expr)) := do
  if fuel == 0 then return none
  let e ← whnf e
  match e.getAppFn with
  | .const fn lvls =>
      if fn == targetCtor then
        return some e.getAppArgs
      else
        match env.find? fn with
        | some info =>
            match info.value? (allowOpaque := true) with
            | some val =>
                let inst := val.instantiateLevelParams info.levelParams lvls
                let applied := mkAppN inst e.getAppArgs
                unwrapCtorArgs env targetCtor applied (fuel - 1)
            | none => return none
        | none => return none
  | _ => return none

/-- Core mechanical auditor for a `W1Candidate` constant. -/
def evaluateCandidate (candName : Name) : MetaM JudgeReport := do
  let env ← getEnv
  let some candInfo := env.find? candName
    | throwError "Unknown candidate constant `{candName}`"

  -- G3: Exact closed Courtroom type check (zero uninstantiated hypotheses!)
  let expectedTy := mkConst ``Waist1.Courtroom.W1Candidate
  let g3_closedTypePass ←
    if candInfo.type.isForall then pure false
    else isDefEq candInfo.type expectedTy

  -- G1: Axiom hygiene across the entire candidate bundle
  let allAxioms ← Lean.collectAxioms candName
  let forbiddenAxioms := allAxioms.filter (fun ax => !isAllowedAxiom ax)
  let g1_axiomsPass := forbiddenAxioms.isEmpty

  if !g3_closedTypePass then
    return {
      candidateName := candName
      g1_axiomsPass, g1_forbiddenAxioms := forbiddenAxioms
      g2_computablePass := false, g2_noncompDecls := #[], g2_unsafeDecls := #[]
      g3_closedTypePass := false
      g6_shellPurePass := false, g6_shellOffenders := #[]
      admissible := false
      kernelDeclCount := 0, cDAG := 0, cBranch := 0, shellDAG := 0
      n3_parametric := 0, n2_algebraic := 0, n1_irreducible := 51
      distinctMechanisms := 0, fModMilli := 1000, jMDL100 := 0
      refusalTotal := 0, refusalCertsCount := 0, irredCertsCount := 0
    }

  -- Extract constructor fields directly from `W1CandidateCore.mk` (falling back to projections
  -- for degenerate/axiom-smuggled expressions like `False.elim tmpCustomAx`).
  -- W1CandidateCore.mk args: 4 params + [name(4), ShellParams(5), shell(6), mechanisms(7),
  --   system(8), h_system_eq(9), laws(10), witnesses(11), attacks(12), level3Certs(13),
  --   refusalTotal(14), refusalCerts(15), irredCerts(16)]
  let candExpr := mkConst candName
  let candCtorArgs? ← unwrapCtorArgs env ``Waist1.Courtroom.W1CandidateCore.mk candExpr
  let getField (idx : Nat) (fieldName : Name) : MetaM Expr := do
    match candCtorArgs? with
    | some args =>
        if h : idx < args.size then return args[idx]
        else mkProjection candExpr fieldName
    | none => mkProjection candExpr fieldName

  let shellParamsTy ← whnf (← getField 5 `ShellParams)
  let shellParamsStruct? := match shellParamsTy.getAppFn with
    | .const n _ => some n
    | _          => none
  let rawShellExpr      ← getField 6 `shell
  let rawMechanismsExpr ← getField 7 `mechanisms
  let rawSystemExpr     ← getField 8 `system
  let shellExpr         ← whnf rawShellExpr
  let mechanismsExpr    ← whnf rawMechanismsExpr
  let systemExpr        ← whnf rawSystemExpr
  let lawsRawExpr       ← getField 10 `laws
  let level3Expr        ← whnf (← getField 13 `level3Certs)
  let refusalTotal      ← evalNatExpr (← getField 14 `refusalTotal)
  let (refusalCertsN, _) ← evalRefusalCertStats env (← getField 15 `refusalCerts)
  let (irredCertsN, _)   ← evalIrredCertStats env (← getField 16 `irredCerts)

  -- G2: Transitive executable kernel closure & computability/totality check
  let kernelClosure ← collectKernelClosure env
    [rawShellExpr, rawMechanismsExpr, rawSystemExpr, shellExpr, mechanismsExpr, systemExpr]
  let mut noncompDecls : Array Name := #[]
  let mut unsafeDecls  : Array Name := #[]
  for c in kernelClosure do
    if Lean.isNoncomputable env c then
      noncompDecls := noncompDecls.push c
    match env.find? c with
    | some (.defnInfo d) =>
        if d.safety != .safe then
          unsafeDecls := unsafeDecls.push c
    | some (.axiomInfo _) | some (.opaqueInfo _) =>
        unsafeDecls := unsafeDecls.push c
    | _ => pure ()
  let g2_computablePass := noncompDecls.isEmpty && unsafeDecls.isEmpty

  -- Dimension 1: Hash-consed unfolded kernel Expr DAG size (C_DAG) & branches
  let mut dagAcc : DagAcc := {}
  dagAcc := countExprDag shellExpr dagAcc
  dagAcc := countExprDag mechanismsExpr dagAcc
  for c in kernelClosure do
    match env.find? c with
    | some (.defnInfo d) =>
        dagAcc := countExprDag d.value dagAcc
    | some (.inductInfo ind) =>
        dagAcc := countExprDag ind.type dagAcc
        for ctor in ind.ctors do
          if let some cinfo := env.find? ctor then
            dagAcc := countExprDag cinfo.type dagAcc
    | _ => pure ()
  let cDAG := dagAcc.nodes
  let cBranch := dagAcc.branches

  -- True shell DAG (including transitive helper defs called by `shell`, excluding `mechanisms`)
  let shellClosure ← collectKernelClosure env [rawShellExpr, shellExpr]
  let mut shellDagAcc : DagAcc := countExprDag shellExpr {}
  for c in shellClosure do
    if !isTrackedStructValue env (fun s => shellParamsStruct? == some s) c then
      match env.find? c with
      | some (.defnInfo d) =>
          shellDagAcc := countExprDag d.value shellDagAcc
      | some (.inductInfo ind) =>
          shellDagAcc := countExprDag ind.type shellDagAcc
          for ctor in ind.ctors do
            if let some cinfo := env.find? ctor then
              shellDagAcc := countExprDag cinfo.type shellDagAcc
      | _ => pure ()
  let shellDAG := Nat.min cDAG shellDagAcc.nodes

  -- G6: Shell purity check (no hidden domain guards in `shell`)
  let shellOffenders := checkShellPurity env shellExpr
  let g6_shellPurePass := shellOffenders.isEmpty

  -- Dimension 2 & 4: Extract individual law proof terms from `All51Laws.mk S l_0 ... l_50`
  -- without calling `whnf` on `W1CandidateCore.laws` (`thmInfo`) or individual proof terms!
  let all51Args? ← unwrapCtorArgs env ``Waist1.Courtroom.All51Laws.mk lawsRawExpr
  let mut isLevel3 : Array Bool := Array.replicate 51 false
  let mut lawSupports : Array (Std.HashSet AtomicUnit) := Array.replicate 51 {}
  let mut unitMultiplicity : Std.HashMap AtomicUnit Nat := {}

  for i in [0 : 51] do
    let finExpr := mkApp (mkConst ``fin51OfNat) (mkNatLit i)
    let certVal ← whnf (mkApp level3Expr finExpr)
    let lvl3Ok :=
      g6_shellPurePass && g1_axiomsPass &&
      match certVal.getAppFn with
      | .const ``Waist1.Courtroom.OptProof.some _ => true
      | _ => false
    isLevel3 := isLevel3.set! i lvl3Ok

    let lawProofExpr : Expr :=
      match all51Args? with
      | some lArgs =>
          if h : 1 + i < lArgs.size then lArgs[1 + i]
          else Expr.proj ``Waist1.Courtroom.All51Laws i lawsRawExpr
      | none => Expr.proj ``Waist1.Courtroom.All51Laws i lawsRawExpr
    let supp := extractAtomicSupport env kernelClosure shellParamsStruct? lawProofExpr
    lawSupports := lawSupports.set! i supp
    for u in supp do
      let prev := unitMultiplicity.getD u 0
      unitMultiplicity := unitMultiplicity.insert u (prev + 1)

  -- Compute exact hash-consed per-law modular proof footprint `fpMilli[i]` first
  -- (same hash-consed DAG basis as `cDAG` — zero over-counting across shared subterms!)
  let fieldExprs ← extractMechanismFieldExprs mechanismsExpr
  let denomDAG := if cDAG == 0 then 1 else cDAG
  let mut fpMilliArr : Array Nat := Array.replicate 51 0
  let mut sumFModMilli := 0
  for i in [0 : 51] do
    let fpNodes :=
      if isLevel3[i]! then
        Nat.min cDAG shellDAG
      else
        let fpAcc := (lawSupports[i]!).toList.foldl
          (fun acc u => addUnitToDag env fieldExprs u acc) {}
        Nat.min cDAG fpAcc.nodes
    let fpMilli := (fpNodes * 1000) / denomDAG
    fpMilliArr := fpMilliArr.set! i fpMilli
    sumFModMilli := sumFModMilli + fpMilli
  let fModMilli := sumFModMilli / 51
  let jMDL100 := (cDAG * (1000 + fModMilli)) / 10

  -- Classify each law into Level 3 / Level 2 / Level 1:
  -- Level 3: Shell-Forced / Parametric (`∀ p, Law_i (shell p)` + G6 pure shell).
  -- Level 2: Localized Algebraic Emergence — every `u ∈ Supp(i)` is shared (`|S(u)| ≥ 2`)
  --          AND `fpMilli < 500` (strictly localized < 50% of kernel; defeats monolithic
  --          function-bundling where dumping all 51 guards into one giant `step` function
  --          would otherwise make every unit have `|S(u)| = 51`!).
  -- Level 1: Dedicated domain commitment or monolithic tangled dependency.
  let mut n3 := 0
  let mut n2 := 0
  let mut n1 := 0
  for i in [0 : 51] do
    if isLevel3[i]! then
      n3 := n3 + 1
    else
      let supp := lawSupports[i]!
      let allShared := !supp.isEmpty && supp.toList.all (fun u => unitMultiplicity.getD u 0 ≥ 2)
      let localized := fpMilliArr[i]! < 500
      if allShared && localized then
        n2 := n2 + 1
      else
        n1 := n1 + 1

  let admissible := g1_axiomsPass && g2_computablePass && g3_closedTypePass

  return {
    candidateName := candName
    g1_axiomsPass, g1_forbiddenAxioms := forbiddenAxioms
    g2_computablePass, g2_noncompDecls := noncompDecls, g2_unsafeDecls := unsafeDecls
    g3_closedTypePass
    g6_shellPurePass, g6_shellOffenders := shellOffenders
    admissible
    kernelDeclCount := kernelClosure.size
    cDAG, cBranch, shellDAG
    n3_parametric := n3, n2_algebraic := n2, n1_irreducible := n1
    distinctMechanisms := unitMultiplicity.size
    fModMilli, jMDL100
    refusalTotal, refusalCertsCount := refusalCertsN, irredCertsCount := irredCertsN
  }

/-! ### 8. Pretty-Printed Signed Scorecard & Head-to-Head Comparison -/

def formatReport (r : JudgeReport) : String :=
  let status := if r.admissible then "ADMISSIBLE (PASS)" else "INADMISSIBLE (FAIL)"
  let g1Str := if r.g1_axiomsPass then "PASS (standard axioms only)"
               else s!"FAIL — forbidden: {r.g1_forbiddenAxioms.toList}"
  let g2Str := if r.g2_computablePass then "PASS (total, zero Classical.choice in kernel)"
               else s!"FAIL — noncomp: {r.g2_noncompDecls.toList}, unsafe: {r.g2_unsafeDecls.toList}"
  let g3Str := if r.g3_closedTypePass then "PASS (exact closed W1Candidate, 51/51 + W+ + W-)"
               else "FAIL (unclosed type or hypothesis smuggling)"
  let g6Str := if r.g6_shellPurePass then "PASS (pure guard-free structural shell)"
               else s!"FAIL — domain guards in shell: {r.g6_shellOffenders.toList}"
  let eParam := fmtPct r.n3_parametric 51
  let eFree := fmtPct (r.n3_parametric + r.n2_algebraic) 51
  let fModStr := fmtRatio2 r.fModMilli 1000
  let jMdlStr := fmtRatio2 r.jMDL100 100
  let tNecStr := if r.refusalTotal == 0 then "N/A (0 refusals)"
                 else fmtPct r.refusalCertsCount r.refusalTotal
  String.intercalate "\n" [
    "======================================================================",
    s!"  WAIST 1 COURTROOM AUDIT REPORT : {r.candidateName}",
    s!"  VERDICT                        : {status}",
    "----------------------------------------------------------------------",
    "  TIER 0 — ADMISSIBILITY GATES",
    s!"    G1 Axiom Hygiene             : {g1Str}",
    s!"    G2 Constructive Kernel       : {g2Str}",
    s!"    G3 Closed Courtroom Types    : {g3Str}",
    s!"    G6 Pure Structural Shell     : {g6Str}",
    "----------------------------------------------------------------------",
    "  TIER 1 — OBJECTIVE METRICS",
    s!"    Kernel Decls (Clos \\ B_0)    : {r.kernelDeclCount}",
    s!"    C_DAG (Hash-consed Expr)     : {r.cDAG} nodes (shell: {r.shellDAG})",
    s!"    C_branch (Decision points)   : {r.cBranch}",
    s!"    Emergence (n3, n2, n1)       : ({r.n3_parametric}, {r.n2_algebraic}, {r.n1_irreducible})",
    s!"    E_param = n3 / 51            : {eParam}",
    s!"    E_free  = (n3 + n2) / 51     : {eFree}",
    s!"    Distinct Atomic Units        : {r.distinctMechanisms}",
    s!"    Mean Footprint F_mod         : {fModStr}",
    s!"    Joint Modular MDL J_MDL      : {jMdlStr}",
    s!"    Tightness T_nec              : {tNecStr} ({r.refusalCertsCount}/{r.refusalTotal})",
    s!"    Irreducibility Certs         : {r.irredCertsCount}",
    "======================================================================"
  ]

/-- Determine Full 5-Axis Pareto / Joint-MDL winner between two reports:
    Axes: (↓ C_DAG, ↑ n3/E_param, ↑ n3+n2/E_free, ↓ F_mod, ↑ T_nec). -/
def compareReports (r1 r2 : JudgeReport) : String :=
  if !r1.admissible && !r2.admissible then
    "BOTH INADMISSIBLE (fail Tier-0 gates)"
  else if r1.admissible && !r2.admissible then
    s!"WINNER: {r1.candidateName} ({r2.candidateName} failed Tier-0 admissibility)"
  else if !r1.admissible && r2.admissible then
    s!"WINNER: {r2.candidateName} ({r1.candidateName} failed Tier-0 admissibility)"
  else
    let e1 := r1.n3_parametric + r1.n2_algebraic
    let e2 := r2.n3_parametric + r2.n2_algebraic
    let t1 := if r1.refusalTotal == 0 then 0 else (r1.refusalCertsCount * 1000) / r1.refusalTotal
    let t2 := if r2.refusalTotal == 0 then 0 else (r2.refusalCertsCount * 1000) / r2.refusalTotal
    let r1Dom :=
      r1.cDAG ≤ r2.cDAG && r1.n3_parametric ≥ r2.n3_parametric &&
      e1 ≥ e2 && r1.fModMilli ≤ r2.fModMilli && t1 ≥ t2 &&
      (r1.cDAG < r2.cDAG || r1.n3_parametric > r2.n3_parametric ||
       e1 > e2 || r1.fModMilli < r2.fModMilli || t1 > t2)
    let r2Dom :=
      r2.cDAG ≤ r1.cDAG && r2.n3_parametric ≥ r1.n3_parametric &&
      e2 ≥ e1 && r2.fModMilli ≤ r1.fModMilli && t2 ≥ t1 &&
      (r2.cDAG < r1.cDAG || r2.n3_parametric > r1.n3_parametric ||
       e2 > e1 || r2.fModMilli < r1.fModMilli || t2 > t1)
    if r1Dom then
      s!"STRICT 5-AXIS PARETO WINNER: {r1.candidateName}"
    else if r2Dom then
      s!"STRICT 5-AXIS PARETO WINNER: {r2.candidateName}"
    else if r1.jMDL100 < r2.jMDL100 then
      s!"5-AXIS PARETO FRONTIER — J_MDL TIE-BREAKER WINNER: {r1.candidateName} ({fmtRatio2 r1.jMDL100 100} < {fmtRatio2 r2.jMDL100 100})"
    else if r2.jMDL100 < r1.jMDL100 then
      s!"5-AXIS PARETO FRONTIER — J_MDL TIE-BREAKER WINNER: {r2.candidateName} ({fmtRatio2 r2.jMDL100 100} < {fmtRatio2 r1.jMDL100 100})"
    else
      "EXACT TIE on 5-Axis Pareto and J_MDL"

/-! ### 9. User Commands: `#judge_candidate` & `#compare_candidates` -/

elab "#judge_candidate " id:ident : command => do
  let candName ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo id
  let report ← liftTermElabM <| evaluateCandidate candName
  logInfo (formatReport report)

elab "#compare_candidates " id1:ident id2:ident : command => do
  let n1 ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo id1
  let n2 ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo id2
  let r1 ← liftTermElabM <| evaluateCandidate n1
  let r2 ← liftTermElabM <| evaluateCandidate n2
  logInfo (formatReport r1 ++ "\n" ++ formatReport r2 ++ "\n>>> " ++ compareReports r1 r2)

/-! ===========================================================================
    PART 10 — BUILD-TIME ANTI-GAMING SELF-TEST SUITE (ZERO `sorry`, ZERO AXIOMS)
    =========================================================================== -/

namespace SelfTest

/-- Synthetic bundled guard structure for Anti-Struct-Bundling verification. -/
structure BundledGuards where
  guardA : Nat → Bool
  guardB : Nat → Bool

def bundledInst : BundledGuards :=
  { guardA := fun n => Nat.ble 1 n
    guardB := fun n => Nat.ble n 10 }

def checkOnlyA (b : BundledGuards) (n : Nat) : Bool := b.guardA n
def checkOnlyB (b : BundledGuards) (n : Nat) : Bool := b.guardB n

structure CurriedProj where
  fn : Nat → Nat → Bool

def curriedHelper (n : Nat) : Nat := n + 1
def curriedInst : CurriedProj := { fn := fun a b => Nat.ble a b }
theorem thmCurriedProj : CurriedProj.fn curriedInst (curriedHelper 1) 5 = true := rfl

theorem thmUsesOnlyA : checkOnlyA bundledInst 2 = true := rfl
theorem thmUsesOnlyB : checkOnlyB bundledInst 2 = true := rfl

/-- Synthetic `noncomputable` kernel def (zero `sorry`, uses `Classical.choice`). -/
noncomputable def noncompOracle (n : Nat) : Nat :=
  let _ : Decidable (∃ k : Nat, k = n) := Classical.propDecidable _
  n

/-- Synthetic Hypothesis-Smuggling candidate (`False → W1Candidate`, 0 axioms!). -/
def smuggledHypCand (h : False) : Waist1.Courtroom.W1Candidate := False.elim h

/-- Synthetic leaky shell hiding a domain guard `Nat.ble`. -/
def leakyShell (p : Nat → Bool) (n : Nat) : Bool :=
  if Nat.ble 5 n then p n else false

/-- V2 G6 bypass test: `Bool.casesOn` auth-gate smuggling inside `shell`. -/
def boolMatchShell (b : Bool) (x y : Nat) : Nat :=
  match b with | true => x | false => y

/-- V2 G6 bypass test: branchless `Nat.sub` max smuggling inside `shell`. -/
def branchlessMaxShell (a b : Nat) : Nat :=
  a + (b - a)

/-- V2 G6 bypass test: `Nat.max` inside `shell`. -/
def natMaxShell (a b : Nat) : Nat :=
  Nat.max a b

/-- V2 G6 positive test: pure `Verdict` commit switch MUST still pass G6. -/
def pureVerdictShell (v : Verdict) (a b : Nat) : Nat :=
  match v with | .accept => a | .refuse _ => b

/-- V2 Test 6: dummy `True` `RefusalCert` that MUST be rejected by `evalRefusalCertStats`. -/
def dummyRefusalCerts : List RefusalCert :=
  [{ branchName := "fake_true", violatedLaw := ⟨0, by decide⟩,
     statement := True, proof := trivial }]

/-- Synthetic pure structural shell (zero domain guards). -/
def pureShell (p : Nat → Bool) (n : Nat) : Bool :=
  p n

/-- Bundled vs unbundled guards for DAG anti-bundling check. -/
def guardOne (n : Nat) : Bool := Nat.ble 1 n
def guardTwo (n : Nat) : Bool := Nat.ble n 10
def bundledValid (n : Nat) : Bool := guardOne n && guardTwo n
def bundledInline (n : Nat) : Bool := Nat.ble 1 n && Nat.ble n 10

/-- Helper: compute closure DAG size (exact same algorithm as `evaluateCandidate`). -/
def closureDagSize (env : Environment) (roots : List Expr) : MetaM Nat := do
  let clos ← collectKernelClosure env roots
  let mut acc : DagAcc := {}
  for r in roots do
    acc := countExprDag r acc
  for c in clos do
    if let some (.defnInfo d) := env.find? c then
      acc := countExprDag d.value acc
  return acc.nodes

/-- Run all 5 anti-gaming self-tests at build time; fails build if any check regresses. -/
elab "#run_judge_selftests" : command => do
  let env ← getEnv

  -- TEST 1: G1 catches BOTH custom axioms AND `sorryAx` inside a sandboxed env
  let repAxStr ← withoutModifyingEnv do
    let fakeAxName := `Waist1.Courtroom.Judge.SelfTest.tmpCustomAx
    let fakeThmName := `Waist1.Courtroom.Judge.SelfTest.tmpUsesFakeAx
    let fakeSorryThm := `Waist1.Courtroom.Judge.SelfTest.tmpUsesSorryAx
    let fakeCandName := `Waist1.Courtroom.Judge.SelfTest.tmpAxiomSmuggledCand
    let addKernelDecl (d : Declaration) : CommandElabM Unit := do
      let curEnv ← getEnv
      let opts ← getOptions
      match curEnv.addDeclCore 0 0 d none true with
      | .ok env' => setEnv env'
      | .error e => throwError s!"SelfTest kernel addDeclCore error: {← liftCoreM <| e.toMessageData opts |>.toString}"
    addKernelDecl <| Declaration.axiomDecl {
      name := fakeAxName, levelParams := [], type := mkConst ``False, isUnsafe := false
    }
    addKernelDecl <| Declaration.thmDecl {
      name := fakeThmName, levelParams := [], type := mkConst ``False, value := mkConst fakeAxName
    }
    let sorryVal := mkApp2 (mkConst ``sorryAx [Level.zero]) (mkConst ``False) (mkConst ``Bool.false)
    addKernelDecl <| Declaration.thmDecl {
      name := fakeSorryThm, levelParams := [], type := mkConst ``False, value := sorryVal
    }
    -- Also test end-to-end `evaluateCandidate` on a closed axiom-smuggled `W1Candidate`
    let candVal := mkApp2 (mkConst ``False.elim [Level.succ (Level.succ Level.zero)])
      (mkConst ``Waist1.Courtroom.W1Candidate) (mkConst fakeAxName)
    addKernelDecl <| Declaration.defnDecl {
      name := fakeCandName, levelParams := []
      type := mkConst ``Waist1.Courtroom.W1Candidate
      value := candVal, hints := .regular 0, safety := .safe
    }
    let ax1 ← liftTermElabM <| Lean.collectAxioms fakeThmName
    if !(ax1.filter (fun a => !isAllowedAxiom a)).contains fakeAxName then
      throwError "SelfTest 1a FAILED: custom axiom not caught by G1"
    let ax2 ← liftTermElabM <| Lean.collectAxioms fakeSorryThm
    if !(ax2.filter (fun a => !isAllowedAxiom a)).contains ``sorryAx then
      throwError "SelfTest 1b FAILED: sorryAx not caught by G1"
    let repAx ← liftTermElabM <| evaluateCandidate fakeCandName
    if repAx.g1_axiomsPass || !repAx.g3_closedTypePass || repAx.admissible then
      throwError "SelfTest 1c FAILED: evaluateCandidate did not reject axiom-smuggled W1Candidate"
    return formatReport repAx

  -- TEST 2: G2 catches `noncomputable` kernel definitions
  if !Lean.isNoncomputable env ``noncompOracle then
    throwError "SelfTest 2 FAILED: noncomputable kernel def not caught by G2"

  -- TEST 3: G3 catches Hypothesis-Smuggling (`False → W1Candidate` with 0 axioms!)
  let repHyp ← liftTermElabM <| evaluateCandidate ``smuggledHypCand
  if !repHyp.g1_axiomsPass || repHyp.g3_closedTypePass || repHyp.admissible then
    throwError "SelfTest 3 FAILED: hypothesis-smuggled candidate was not rejected by G3"

  -- TEST 4: Struct-Bundling Antidote (`Expr.proj` / projection-fn atomic tracing)
  let closure : Std.HashSet Name :=
    ({} : Std.HashSet Name)
      |>.insert ``BundledGuards
      |>.insert ``bundledInst
      |>.insert ``checkOnlyA
      |>.insert ``checkOnlyB
  let suppA := extractAtomicSupport env closure (some ``BundledGuards) (mkConst ``thmUsesOnlyA)
  let suppB := extractAtomicSupport env closure (some ``BundledGuards) (mkConst ``thmUsesOnlyB)
  let hasField0 := suppA.contains (.field ``BundledGuards 0)
  let hasField1 := suppB.contains (.field ``BundledGuards 1)
  let leaksCross :=
    suppA.contains (.field ``BundledGuards 1) ||
    suppB.contains (.field ``BundledGuards 0)
  if !hasField0 || !hasField1 || leaksCross then
    throwError s!"SelfTest 4 FAILED: struct-bundling antidote broken! suppA={suppA.toList.map AtomicUnit.toString}, suppB={suppB.toList.map AtomicUnit.toString}"

  -- TEST 4b: Curried multi-arg projection-fn preserves intermediate args (`curriedHelper`)
  let cClos : Std.HashSet Name :=
    ({} : Std.HashSet Name)
      |>.insert ``CurriedProj
      |>.insert ``curriedInst
      |>.insert ``curriedHelper
  let suppCurried := extractAtomicSupport env cClos (some ``CurriedProj) (mkConst ``thmCurriedProj)
  if !suppCurried.contains (.field ``CurriedProj 0) || !suppCurried.contains (.const ``curriedHelper) then
    throwError s!"SelfTest 4b FAILED: curried projection-fn dropped intermediate arg! supp={suppCurried.toList.map AtomicUnit.toString}"

  -- TEST 5: V2 Airtight G6 shell purity (catches `ite`, `Bool.casesOn`, branchless `Nat.sub`, `Nat.max`;
  --         allows `pureShell` & `pureVerdictShell`) + DAG anti-bundling
  let leakyOff      := checkShellPurity env (mkConst ``leakyShell)
  let boolMatchOff  := checkShellPurity env (mkConst ``boolMatchShell)
  let branchlessOff := checkShellPurity env (mkConst ``branchlessMaxShell)
  let natMaxOff     := checkShellPurity env (mkConst ``natMaxShell)
  let pureOff       := checkShellPurity env (mkConst ``pureShell)
  let verdictOff    := checkShellPurity env (mkConst ``pureVerdictShell)
  if leakyOff.isEmpty || boolMatchOff.isEmpty || branchlessOff.isEmpty || natMaxOff.isEmpty ||
     !pureOff.isEmpty || !verdictOff.isEmpty then
    throwError s!"SelfTest 5a FAILED: V2 G6 shell purity wrong! leaky={leakyOff.toList}, boolMatch={boolMatchOff.toList}, branchless={branchlessOff.toList}, natMax={natMaxOff.toList}, pure={pureOff.toList}, verdict={verdictOff.toList}"
  let d1 ← liftTermElabM <| closureDagSize env [mkConst ``guardOne]
  let d2 ← liftTermElabM <| closureDagSize env [mkConst ``guardTwo]
  let dBundled ← liftTermElabM <| closureDagSize env [mkConst ``bundledValid]
  let dInline ← liftTermElabM <| closureDagSize env [mkConst ``bundledInline]
  if dBundled ≤ d1 || dBundled ≤ d2 || dInline ≤ d1 || dInline ≤ d2 then
    throwError s!"SelfTest 5b FAILED: DAG anti-bundling collapsed (d1={d1}, d2={d2}, bundled={dBundled}, inline={dInline})"

  -- TEST 6: V2 Cert statement validation rejects dummy `True` RefusalCert and accepts `¬ Law_1 _`
  let (validDummy, totalDummy) ← liftTermElabM <| evalRefusalCertStats env (mkConst ``dummyRefusalCerts)
  let negLawStmt := mkApp (mkConst ``Not) (mkApp (mkConst ``Waist1.Courtroom.Law_1) (mkBVar 0))
  let validNegLaw := isValidNegatedCourtroomStmt env isCourtroomLawName negLawStmt
  if validDummy != 0 || totalDummy != 1 || !validNegLaw then
    throwError s!"SelfTest 6 FAILED: RefusalCert validation wrong (validDummy={validDummy}, totalDummy={totalDummy}, validNegLaw={validNegLaw})"

  logInfo ("[Judge V2 SelfTest] ALL 6 ANTI-GAMING TESTS PASSED!\n" ++
    "  - Test 1 (G1 sorryAx + custom axiom + end-to-end reject) : PASS\n" ++
    "  - Test 2 (G2 noncomputable Classical.choice detection)   : PASS\n" ++
    "  - Test 3 (G3 hypothesis-smuggling False → W1Candidate)   : PASS\n" ++
    s!"  - Test 4 (Struct-Bundling Expr.proj + curried proj-fn)   : PASS (suppA={suppA.toList.map AtomicUnit.toString}, suppB={suppB.toList.map AtomicUnit.toString})\n" ++
    s!"  - Test 5 (V2 Airtight G6: ite/Bool.casesOn/Nat.sub/max)  : PASS (caught bool={boolMatchOff.toList}, sub={branchlessOff.toList}, max={natMaxOff.toList}; pure Verdict PASS; d1={d1}, d2={d2}, bundled={dBundled}, inline={dInline})\n" ++
    s!"  - Test 6 (V2 RefusalCert statement validation)           : PASS (dummy True rejected: {validDummy}/{totalDummy}, ¬Law_1 accepted: {validNegLaw})\n" ++
    repAxStr ++ "\n" ++ formatReport repHyp)

#run_judge_selftests

end SelfTest

end Waist1.Courtroom.Judge
