/-
  WaistOvernight/TreeEval.lean

  Wave 2 Side B (Part 1) — Minimal ~15-Node Tagged-Tree Deterministic Metered Evaluator
  Pure Lean 4 (v4.36.0), zero external dependencies, 0 sorry, 0 custom axioms.

  Core research target:
  1. Construct an honest, clean tagged-tree AST (`Expr`) with bounded structural iteration
     (zero unbounded `while` / `fix` recursion) and explicit read-only Waist-1 host hooks
     (`PrimOp` via `primCall`) ONLY where pure tree operations provably cannot suffice.
  2. Account explicitly for every AST node tag (16 constructors = ~15 nodes:
     13 baseline data/control ops + `foldNat` + `runCode` + `primCall`) and every
     irreducible Waist-1 host primitive (9 `PrimOp` tags across 6 capability seams).
  3. Implement total, fuel- and byte-metered evaluation:
       `eval (fuel byteBudget : Nat) (ctx : HostCtx) (env : Val) (e : Expr) : EvalResult`
  4. Prove `0-sorry` meta-theorems:
     - Determinism & total termination within `fuel` and `byteBudget` (`eval_resource_bounds`)
     - Fuel & byte-budget monotonicity across the entire language including `runCode` (`eval_mono_ok`)
     - Universal Line-4 read-slice non-interference over arbitrary/hostile `Expr` (`eval_read_slice_noninterference`)
     - Universal capability-voucher unforgeability & `A5` narrowing preservation (`eval_voucher_unforgeable`)
     - Exact AST code-as-data round-trip (`decode_encode_expr`) and prefix-free digest framing
-/

namespace WaistOvernight.TreeEval

/-! ## 1. Capability Rights, Embedded Vouchers, & Values (`Val`, `PureVal`) -/

/-- Five-axis capability rights carried inside embedded vouchers (`W2.8`, §2.1 Line 3).
    `see` and `write` never imply `give`, `owner`, or `release`. -/
structure CapRights where
  see     : Bool := false
  write   : Bool := false
  give    : Bool := false
  owner   : Bool := false
  release : Bool := false
  deriving DecidableEq, Repr

namespace CapRights

def meet (a b : CapRights) : CapRights :=
  { see     := a.see && b.see
    write   := a.write && b.write
    give    := a.give && b.give
    owner   := a.owner && b.owner
    release := a.release && b.release }

/-- `child` is narrowed from `parent` iff `meet child parent == child` (§2.2 #3). -/
def narrowedFrom (child parent : CapRights) : Bool :=
  meet child parent == child

theorem meet_idem (a : CapRights) : meet a a = a := by
  cases a; simp [meet]

theorem meet_comm (a b : CapRights) : meet a b = meet b a := by
  cases a; cases b; simp [meet, Bool.and_comm]

theorem meet_assoc (a b c : CapRights) : meet (meet a b) c = meet a (meet b c) := by
  cases a; cases b; cases c; simp [meet, Bool.and_assoc]

theorem narrowedFrom_refl (a : CapRights) : narrowedFrom a a = true := by
  simp [narrowedFrom, meet_idem]

theorem narrowedFrom_trans {a b c : CapRights}
    (hab : narrowedFrom a b = true) (hbc : narrowedFrom b c = true) :
    narrowedFrom a c = true := by
  simp only [narrowedFrom, beq_iff_eq] at *
  rw [← hab, meet_assoc, hbc]

end CapRights

/-- Consumption & lease mode for an embedded capability voucher (`W2.8`).
    Represented as `{ singleUse, maxTick }` rather than a disjoint sum so that
    attenuating a clock-leased voucher (`maxTick = some t`) into a single-use voucher
    MUST still retain `maxTick ≤ t` (preventing temporal privilege widening!). -/
structure VoucherMode where
  singleUse : Bool := true
  maxTick   : Option Nat := none
  deriving DecidableEq, Repr

namespace VoucherMode

def narrowedFrom (child parent : VoucherMode) : Bool :=
  (!parent.singleUse || child.singleUse) &&
  match parent.maxTick, child.maxTick with
  | none, _ => true
  | some tp, some tc => decide (tc ≤ tp)
  | some _, none => false

theorem narrowedFrom_refl (m : VoucherMode) : narrowedFrom m m = true := by
  cases m with
  | mk su mt =>
    cases su <;> cases mt <;> simp [narrowedFrom]

theorem narrowedFrom_trans {a b c : VoucherMode}
    (hab : narrowedFrom a b = true) (hbc : narrowedFrom b c = true) :
    narrowedFrom a c = true := by
  rcases a with ⟨suA, mtA⟩
  rcases b with ⟨suB, mtB⟩
  rcases c with ⟨suC, mtC⟩
  simp only [narrowedFrom, Bool.and_eq_true] at *
  rcases hab with ⟨hsuAB, hmtAB⟩
  rcases hbc with ⟨hsuBC, hmtBC⟩
  refine ⟨?_, ?_⟩
  · cases suA <;> cases suB <;> cases suC <;> simp_all
  · cases mtC with
    | none => simp
    | some tc =>
      cases mtB with
      | none => simp at hmtBC
      | some tb =>
        cases mtA with
        | none => simp at hmtAB
        | some ta =>
          simp only [decide_eq_true_eq] at *
          omega

end VoucherMode

/-- Unforgeable capability voucher token embeddable inside `Val` (`W2.3`, `W2.8`).
    Carries `ancestorLoans` so `A5` ("Nothing that is lent can be used to end what it is lent from")
    can be checked locally on the target line without cross-line mutable lookups, and carries
    `ancestorVouchers` (`RT-1D`) so attenuating a `singleUse` voucher into a fresh child `id`
    can never bypass `spentVouchers` replay tracking! -/
structure CapVoucher where
  id               : Nat
  issuer           : String
  targetLane       : String
  targetPart       : String
  parentLoan       : Nat
  ancestorLoans    : List Nat
  ancestorVouchers : List Nat := []
  rights           : CapRights
  mode             : VoucherMode
  deriving DecidableEq, Repr

namespace CapVoucher

/-- Valid `A5`- and `:give`-preserving attenuation check (`RT-1D`):
    1. Parent voucher MUST carry `parent.rights.give = true` (`:see`/`:write` never implies `:give`!);
    2. Target `(lane, part)` is invariant (cannot retarget a voucher to another lane/part);
    3. Rights only narrow (`child.rights.narrowedFrom parent.rights`);
    4. Consumption/expiry mode only narrows (`child.mode.narrowedFrom parent.mode`);
    5. Parent loan and all transitive `ancestorLoans` remain recorded in `child.ancestorLoans`;
    6. Parent voucher `id` and all transitive `ancestorVouchers` remain recorded in `child.ancestorVouchers`. -/
def narrowedFrom (child parent : CapVoucher) : Bool :=
  parent.rights.give &&
  (child.targetLane == parent.targetLane) &&
  (child.targetPart == parent.targetPart) &&
  child.rights.narrowedFrom parent.rights &&
  child.mode.narrowedFrom parent.mode &&
  decide (parent.parentLoan ∈ child.ancestorLoans) &&
  parent.ancestorLoans.all (fun a => decide (a ∈ child.ancestorLoans)) &&
  decide (parent.id ∈ child.ancestorVouchers) &&
  parent.ancestorVouchers.all (fun v => decide (v ∈ child.ancestorVouchers))

theorem narrowedFrom_trans {a b c : CapVoucher}
    (hab : narrowedFrom a b = true) (hbc : narrowedFrom b c = true) :
    narrowedFrom a c = true := by
  simp only [narrowedFrom, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq, List.all_eq_true] at *
  rcases hab with ⟨⟨⟨⟨⟨⟨⟨⟨_hgb, htl1⟩, htp1⟩, hr1⟩, hm1⟩, hp1⟩, ha1⟩, hv1⟩, hva1⟩
  rcases hbc with ⟨⟨⟨⟨⟨⟨⟨⟨hgc, htl2⟩, htp2⟩, hr2⟩, hm2⟩, hp2⟩, ha2⟩, hv2⟩, hva2⟩
  refine ⟨⟨⟨⟨⟨⟨⟨⟨hgc, htl1.trans htl2⟩, htp1.trans htp2⟩,
    CapRights.narrowedFrom_trans hr1 hr2⟩,
    VoucherMode.narrowedFrom_trans hm1 hm2⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩
  · exact ha1 c.parentLoan hp2
  · intro x hx
    exact ha1 x (ha2 x hx)
  · exact hva1 c.id hv2
  · intro v hv
    exact hva1 v (hva2 v hv)

end CapVoucher

/-- Runtime values (`Val`) manipulated by Waist-2 code-as-data trees.
    Matches EDN / `src-store` values (`nil`, `bool`, `nat`, `str`, `sym`, `list`, `map`)
    extended with unforgeable embedded capability vouchers (`voucher`). -/
inductive Val where
  | nil     : Val
  | bool    : Bool → Val
  | nat     : Nat → Val
  | str     : String → Val
  | sym     : String → Val
  | list    : List Val → Val
  | map     : List (Val × Val) → Val
  | voucher : CapVoucher → Val
  deriving Repr

/-- Syntactically voucher-free constant literals (`PureVal`) allowed inside `Expr.lit`.
    Because `PureVal` has NO `voucher` constructor, untrusted AST literals can NEVER
    synthesize a `CapVoucher` out of thin air. -/
inductive PureVal where
  | pnil  : PureVal
  | pbool : Bool → PureVal
  | pnat  : Nat → PureVal
  | pstr  : String → PureVal
  | psym  : String → PureVal
  | plist : List PureVal → PureVal
  | pmap  : List (PureVal × PureVal) → PureVal
  deriving Repr

mutual
  def PureVal.toVal : PureVal → Val
    | .pnil      => .nil
    | .pbool b   => .bool b
    | .pnat n    => .nat n
    | .pstr s    => .str s
    | .psym s    => .sym s
    | .plist xs  => .list (PureVal.toValList xs)
    | .pmap kvs  => .map (PureVal.toValPairs kvs)

  def PureVal.toValList : List PureVal → List Val
    | []      => []
    | x :: xs => x.toVal :: PureVal.toValList xs

  def PureVal.toValPairs : List (PureVal × PureVal) → List (Val × Val)
    | []            => []
    | (k, v) :: kvs => (k.toVal, v.toVal) :: PureVal.toValPairs kvs
end

mutual
  /-- Partial inverse of `PureVal.toVal`: succeeds iff `v` contains zero `Val.voucher` nodes. -/
  def decodePureVal : Val → Option PureVal
    | .nil       => some .pnil
    | .bool b    => some (.pbool b)
    | .nat n     => some (.pnat n)
    | .str s     => some (.pstr s)
    | .sym s     => some (.psym s)
    | .list xs   =>
        match decodePureValList xs with
        | some pxs => some (.plist pxs)
        | none     => none
    | .map kvs   =>
        match decodePureValPairs kvs with
        | some pkvs => some (.pmap pkvs)
        | none      => none
    | .voucher _ => none

  def decodePureValList : List Val → Option (List PureVal)
    | []      => some []
    | x :: xs =>
        match decodePureVal x, decodePureValList xs with
        | some px, some pxs => some (px :: pxs)
        | _, _              => none

  def decodePureValPairs : List (Val × Val) → Option (List (PureVal × PureVal))
    | []            => some []
    | (k, v) :: kvs =>
        match decodePureVal k, decodePureVal v, decodePureValPairs kvs with
        | some pk, some pv, some pkvs => some ((pk, pv) :: pkvs)
        | _, _, _                     => none
end

mutual
  theorem decodePureVal_toVal : ∀ p : PureVal, decodePureVal p.toVal = some p
    | .pnil     => rfl
    | .pbool _  => rfl
    | .pnat _   => rfl
    | .pstr _   => rfl
    | .psym _   => rfl
    | .plist xs => by
        simp [PureVal.toVal, decodePureVal, decodePureValList_toValList xs]
    | .pmap kvs => by
        simp [PureVal.toVal, decodePureVal, decodePureValPairs_toValPairs kvs]

  theorem decodePureValList_toValList :
      ∀ xs : List PureVal, decodePureValList (PureVal.toValList xs) = some xs
    | []      => rfl
    | x :: xs => by
        simp [PureVal.toValList, decodePureValList, decodePureVal_toVal x,
          decodePureValList_toValList xs]

  theorem decodePureValPairs_toValPairs :
      ∀ kvs : List (PureVal × PureVal), decodePureValPairs (PureVal.toValPairs kvs) = some kvs
    | []            => rfl
    | (k, v) :: kvs => by
        simp [PureVal.toValPairs, decodePureValPairs, decodePureVal_toVal k,
          decodePureVal_toVal v, decodePureValPairs_toValPairs kvs]
end

namespace Val

/-- Clojure-style truthiness: only `nil` and `bool false` are falsy; all other values are truthy. -/
def isTruthy : Val → Bool
  | .nil        => false
  | .bool false => false
  | _           => true

/-- Runtime type tag returned by `Expr.typeOf`. -/
def typeTag : Val → String
  | .nil       => "nil"
  | .bool _    => "bool"
  | .nat _     => "nat"
  | .str _     => "str"
  | .sym _     => "sym"
  | .list _    => "list"
  | .map _     => "map"
  | .voucher _ => "voucher"

mutual
  /-- Total structural equality over `Val`. -/
  def beq : Val → Val → Bool
    | .nil, .nil             => true
    | .bool a, .bool b       => a == b
    | .nat a, .nat b         => a == b
    | .str a, .str b         => a == b
    | .sym a, .sym b         => a == b
    | .list as, .list bs     => beqList as bs
    | .map as, .map bs       => beqPairs as bs
    | .voucher a, .voucher b => a == b
    | _, _                   => false

  def beqList : List Val → List Val → Bool
    | [], []           => true
    | a :: as, b :: bs => beq a b && beqList as bs
    | _, _             => false

  def beqPairs : List (Val × Val) → List (Val × Val) → Bool
    | [], []                     => true
    | (ka, va) :: as, (kb, vb) :: bs => beq ka kb && beq va vb && beqPairs as bs
    | _, _                       => false
end

instance : BEq Val where
  beq := Val.beq

mutual
  theorem beq_refl : ∀ v : Val, Val.beq v v = true
    | .nil       => rfl
    | .bool b    => by simp [Val.beq]
    | .nat n     => by simp [Val.beq]
    | .str s     => by simp [Val.beq]
    | .sym s     => by simp [Val.beq]
    | .list xs   => by simp [Val.beq, beqList_refl xs]
    | .map kvs   => by simp [Val.beq, beqPairs_refl kvs]
    | .voucher c => by simp [Val.beq]

  theorem beqList_refl : ∀ xs : List Val, Val.beqList xs xs = true
    | []      => rfl
    | x :: xs => by simp [Val.beqList, beq_refl x, beqList_refl xs]

  theorem beqPairs_refl : ∀ kvs : List (Val × Val), Val.beqPairs kvs kvs = true
    | []            => rfl
    | (k, v) :: kvs => by simp [Val.beqPairs, beq_refl k, beq_refl v, beqPairs_refl kvs]
end

/-- Pure structural 64-bit-limb byte-width estimator for arbitrary-precision `Nat` (`RT-5B`):
    Every additional 64-bit word (`2^64 = 18446744073709551616`) adds 8 bytes (`O(bitLength)`),
    preventing repeated-squaring BigNat OOM bombs from bypassing `byteBudget` while reducing
    in `O(1)` steps in kernel `rfl` on standard 64-bit numbers. Any integer exceeding 4,096
    64-bit limbs (`32 KB`) incurs a `1,000,000`-byte overflow charge. -/
def natLimbBytes : Nat → Nat → Nat
  | 0,     0 => 0
  | 0,     _ => 1000000
  | _ + 1, 0 => 0
  | k + 1, n => 8 + natLimbBytes k (n / 18446744073709551616)

def natByteSize (n : Nat) : Nat :=
  8 + natLimbBytes 4096 (n / 18446744073709551616)

theorem natByteSize_ge_eight (n : Nat) : 8 ≤ natByteSize n := by
  unfold natByteSize; omega

mutual
  /-- Deterministic byte weight of a value (always `>= 1`), used by byte-budget metering. -/
  def byteSize : Val → Nat
    | .nil       => 1
    | .bool _    => 1
    | .nat n     => natByteSize n
    | .str s     => s.length + 2
    | .sym s     => s.length + 2
    | .list xs   => 4 + byteSizeList xs
    | .map kvs   => 8 + byteSizePairs kvs
    | .voucher v => 48 + v.issuer.length + v.targetLane.length + v.targetPart.length +
                      v.ancestorLoans.length * 8 + v.ancestorVouchers.length * 8

  def byteSizeList : List Val → Nat
    | []      => 0
    | x :: xs => byteSize x + byteSizeList xs

  def byteSizePairs : List (Val × Val) → Nat
    | []            => 0
    | (k, v) :: kvs => byteSize k + byteSize v + byteSizePairs kvs
end

theorem byteSize_pos (v : Val) : 1 ≤ v.byteSize := by
  cases v with
  | nat n => simp only [byteSize]; have := natByteSize_ge_eight n; omega
  | _ => simp [byteSize] <;> omega

mutual
  /-- Collects all `CapVoucher`s embedded anywhere inside a `Val` at arbitrary nesting depth. -/
  def vouchersOf : Val → List CapVoucher
    | .nil       => []
    | .bool _    => []
    | .nat _     => []
    | .str _     => []
    | .sym _     => []
    | .list xs   => vouchersOfList xs
    | .map kvs   => vouchersOfPairs kvs
    | .voucher v => [v]

  def vouchersOfList : List Val → List CapVoucher
    | []      => []
    | x :: xs => vouchersOf x ++ vouchersOfList xs

  def vouchersOfPairs : List (Val × Val) → List CapVoucher
    | []            => []
    | (k, v) :: kvs => vouchersOf k ++ vouchersOf v ++ vouchersOfPairs kvs
end

def hasVoucher (v : Val) : Bool :=
  !(vouchersOf v).isEmpty

mutual
  /-- Recursively strips all embedded `Val.voucher` tokens (replacing each with `Val.nil`)
      at arbitrary depth inside `list` and `map` structures (`W2.3`). -/
  def stripVouchers : Val → Val
    | .nil       => .nil
    | .bool b    => .bool b
    | .nat n     => .nat n
    | .str s     => .str s
    | .sym s     => .sym s
    | .list xs   => .list (stripVouchersList xs)
    | .map kvs   => .map (stripVouchersPairs kvs)
    | .voucher _ => .nil

  def stripVouchersList : List Val → List Val
    | []      => []
    | x :: xs => stripVouchers x :: stripVouchersList xs

  def stripVouchersPairs : List (Val × Val) → List (Val × Val)
    | []            => []
    | (k, v) :: kvs => (stripVouchers k, stripVouchers v) :: stripVouchersPairs kvs
end

mutual
  theorem stripVouchers_vouchersOf_nil :
      ∀ v : Val, vouchersOf (stripVouchers v) = []
    | .nil       => rfl
    | .bool _    => rfl
    | .nat _     => rfl
    | .str _     => rfl
    | .sym _     => rfl
    | .list xs   => by simp [stripVouchers, vouchersOf, stripVouchersList_nil xs]
    | .map kvs   => by simp [stripVouchers, vouchersOf, stripVouchersPairs_nil kvs]
    | .voucher _ => rfl

  theorem stripVouchersList_nil :
      ∀ xs : List Val, vouchersOfList (stripVouchersList xs) = []
    | []      => rfl
    | x :: xs => by
        simp [stripVouchersList, vouchersOfList, stripVouchers_vouchersOf_nil x, stripVouchersList_nil xs]

  theorem stripVouchersPairs_nil :
      ∀ kvs : List (Val × Val), vouchersOfPairs (stripVouchersPairs kvs) = []
    | []            => rfl
    | (k, v) :: kvs => by
        simp [stripVouchersPairs, vouchersOfPairs, stripVouchers_vouchersOf_nil k,
          stripVouchers_vouchersOf_nil v, stripVouchersPairs_nil kvs]
end

theorem stripVouchers_hasVoucher_false (v : Val) :
    hasVoucher (stripVouchers v) = false := by
  simp [hasVoucher, stripVouchers_vouchersOf_nil]

mutual
  theorem pureVal_vouchersOf_nil :
      ∀ p : PureVal, vouchersOf p.toVal = []
    | .pnil      => rfl
    | .pbool _   => rfl
    | .pnat _    => rfl
    | .pstr _    => rfl
    | .psym _    => rfl
    | .plist xs  => by simp [PureVal.toVal, vouchersOf, pureValList_vouchersOf_nil xs]
    | .pmap kvs  => by simp [PureVal.toVal, vouchersOf, pureValPairs_vouchersOf_nil kvs]

  theorem pureValList_vouchersOf_nil :
      ∀ xs : List PureVal, vouchersOfList (PureVal.toValList xs) = []
    | []      => rfl
    | x :: xs => by
        simp [PureVal.toValList, vouchersOfList, pureVal_vouchersOf_nil x, pureValList_vouchersOf_nil xs]

  theorem pureValPairs_vouchersOf_nil :
      ∀ kvs : List (PureVal × PureVal), vouchersOfPairs (PureVal.toValPairs kvs) = []
    | []            => rfl
    | (k, v) :: kvs => by
        simp [PureVal.toValPairs, vouchersOfPairs, pureVal_vouchersOf_nil k,
          pureVal_vouchersOf_nil v, pureValPairs_vouchersOf_nil kvs]
end

theorem pureVal_hasVoucher_false (p : PureVal) :
    hasVoucher p.toVal = false := by
  simp [hasVoucher, pureVal_vouchersOf_nil]

/-- Length-prefixed netstring helper `len:payload;` preventing boundary-shift collisions. -/
def netStr (tag : String) (s : String) : String :=
  tag ++ toString s.length ++ ":" ++ s ++ ";"

def encodeVoucher (v : CapVoucher) : String :=
  let modeStr :=
    (if v.mode.singleUse then "1" else "0") ++ ":" ++
    match v.mode.maxTick with
    | none   => "inf"
    | some t => toString t
  let rightStr :=
    (if v.rights.see then "S" else "-") ++
    (if v.rights.write then "W" else "-") ++
    (if v.rights.give then "G" else "-") ++
    (if v.rights.owner then "O" else "-") ++
    (if v.rights.release then "R" else "-")
  let ancStr := String.intercalate "," (v.ancestorLoans.map toString)
  let ancVStr := String.intercalate "," (v.ancestorVouchers.map toString)
  "V[" ++ toString v.id ++ ";" ++
    netStr "I" v.issuer ++
    netStr "L" v.targetLane ++
    netStr "P" v.targetPart ++
    toString v.parentLoan ++ ";[" ++ ancStr ++ "];[" ++ ancVStr ++ "];" ++
    rightStr ++ ";" ++ modeStr ++ "]"

/-- Simple insertion sort on `(encodedKey, encodedVal)` pairs so canonical map encoding
    is deterministic and order-independent. -/
def insertSortedPair (p : String × String) : List (String × String) → List (String × String)
  | [] => [p]
  | q :: qs =>
      if p.1 ≤ q.1 then p :: q :: qs
      else q :: insertSortedPair p qs

def sortEncodedPairs : List (String × String) → List (String × String)
  | [] => []
  | p :: ps => insertSortedPair p (sortEncodedPairs ps)

mutual
  /-- Prefix-free canonical TLV / netstring serialization of `Val` (`W2.3` Condition (a)).
      Distinguishes types (`N`, `B`, `I`, `S`, `K`, `L`, `M`, `V`) and prefixes every variable-length
      string, symbol, list, and map with its explicit element/character count. -/
  def canonicalEncode : Val → String
    | .nil       => "N;"
    | .bool true => "B1;"
    | .bool false => "B0;"
    | .nat n     => "I" ++ toString n ++ ";"
    | .str s     => netStr "S" s
    | .sym s     => netStr "K" s
    | .list xs   => "L" ++ toString xs.length ++ "[" ++ canonicalEncodeList xs ++ "]"
    | .map kvs   =>
        let encPairs := sortEncodedPairs (canonicalEncodePairs kvs)
        "M" ++ toString encPairs.length ++ "{" ++
          encPairs.foldl (fun acc (ek, ev) => acc ++ ek ++ ev) "" ++ "}"
    | .voucher v => encodeVoucher v

  def canonicalEncodeList : List Val → String
    | []      => ""
    | x :: xs => canonicalEncode x ++ canonicalEncodeList xs

  def canonicalEncodePairs : List (Val × Val) → List (String × String)
    | []            => []
    | (k, v) :: kvs => (canonicalEncode k, canonicalEncode v) :: canonicalEncodePairs kvs
end

/-- Concrete non-collision proof: classic concatenation ambiguity `["ab", "c"]` vs `["a", "bc"]`
    and symbol-vs-string `:head` vs `"head"` produce strictly distinct canonical encodings. -/
theorem canonicalEncode_prefix_free_witness :
    canonicalEncode (.list [.str "ab", .str "c"]) ≠
      canonicalEncode (.list [.str "a", .str "bc"]) ∧
    canonicalEncode (.sym "head") ≠ canonicalEncode (.str "head") := by
  decide

/-! ### Map Operations over `List (Val × Val)` -/

def mapLookup : List (Val × Val) → Val → Option Val
  | [], _            => none
  | (k, v) :: rest, q => if Val.beq k q then some v else mapLookup rest q

def mapLookupDefault (kvs : List (Val × Val)) (q fallback : Val) : Val :=
  match mapLookup kvs q with
  | some v => v
  | none   => fallback

def mapAssoc : List (Val × Val) → Val → Val → List (Val × Val)
  | [], q, newV => [(q, newV)]
  | (k, v) :: rest, q, newV =>
      if Val.beq k q then (q, newV) :: rest
      else (k, v) :: mapAssoc rest q newV

def mapKeysOf (kvs : List (Val × Val)) : List Val :=
  kvs.map Prod.fst

end Val

/-! ## 2. The ~15-Node Tagged-Tree AST (`Expr`) & Irreducible Waist-1 Host Hooks (`PrimOp`) -/

/-- Bounded natural-number arithmetic and comparison sub-ops for `Expr.natOp`. -/
inductive NatOp where
  | add : NatOp
  | sub : NatOp
  | mul : NatOp
  | lt  : NatOp
  | le  : NatOp
  deriving DecidableEq, Repr

namespace NatOp

def tag : NatOp → String
  | .add => "add"
  | .sub => "sub"
  | .mul => "mul"
  | .lt  => "lt"
  | .le  => "le"

def fromTag : String → Option NatOp
  | "add" => some .add
  | "sub" => some .sub
  | "mul" => some .mul
  | "lt"  => some .lt
  | "le"  => some .le
  | _     => none

theorem fromTag_tag (op : NatOp) : fromTag op.tag = some op := by
  cases op <;> rfl

end NatOp

/-- Explicit Waist-1 host primitives (`PrimOp`) invoked via `Expr.primCall`.
    Contains ZERO domain policies — ONLY the 6 irreducible capability/physics seams
    that pure ~15-node tree evaluation provably cannot compute on its own:
    1. `primManifest`       — live Waist-1 primitive list introspection (`W2.1`, `W2.5`, Line 6)
    2. `readCleared`        — Line-4 uniform per-part clearance-filtered read (`W2.1`, `W2.2`, `W2.7`)
    3. `digest`             — canonical prefix-free SHA-style content digest (`W2.3`, `W2.4`, `W2.7`)
    4. `hasVoucher` / `stripVouchers` — arbitrary-depth scan/strip of opaque `Val.voucher` (`W2.3`)
    5. `inspectVoucher` / `attenuateVoucher` — read & `A5`-narrowing-only voucher derivation (`W2.8`)
    6. `verifySig` / `verifyOperatorSeal` — stateless crypto sig & operator-seal check (`W2.4`, `W2.8`) -/
inductive PrimOp where
  | primManifest       : PrimOp
  | readCleared        : PrimOp
  | digest             : PrimOp
  | hasVoucher         : PrimOp
  | stripVouchers      : PrimOp
  | inspectVoucher     : PrimOp
  | attenuateVoucher   : PrimOp
  | verifySig          : PrimOp
  | verifyOperatorSeal : PrimOp
  deriving DecidableEq, Repr

namespace PrimOp

def tag : PrimOp → String
  | .primManifest       => "prim-manifest"
  | .readCleared        => "read-cleared"
  | .digest             => "digest"
  | .hasVoucher         => "has-voucher"
  | .stripVouchers      => "strip-vouchers"
  | .inspectVoucher     => "inspect-voucher"
  | .attenuateVoucher   => "attenuate-voucher"
  | .verifySig          => "verify-sig"
  | .verifyOperatorSeal => "verify-operator-seal"

def fromTag : String → Option PrimOp
  | "prim-manifest"        => some .primManifest
  | "read-cleared"         => some .readCleared
  | "digest"               => some .digest
  | "has-voucher"          => some .hasVoucher
  | "strip-vouchers"       => some .stripVouchers
  | "inspect-voucher"      => some .inspectVoucher
  | "attenuate-voucher"    => some .attenuateVoucher
  | "verify-sig"           => some .verifySig
  | "verify-operator-seal" => some .verifyOperatorSeal
  | _                      => none

theorem fromTag_tag (op : PrimOp) : fromTag op.tag = some op := by
  cases op <;> rfl

/-- All 9 standard Day-1 Waist-1 primitive tags. -/
def standardManifest : List String :=
  [ PrimOp.primManifest.tag
  , PrimOp.readCleared.tag
  , PrimOp.digest.tag
  , PrimOp.hasVoucher.tag
  , PrimOp.stripVouchers.tag
  , PrimOp.inspectVoucher.tag
  , PrimOp.attenuateVoucher.tag
  , PrimOp.verifySig.tag
  , PrimOp.verifyOperatorSeal.tag ]

end PrimOp

/-- The ~15-Node Tagged-Tree AST (`Expr`, 16 constructors total, zero unbounded `while`/`fix`):
    - 13 baseline pure data/control nodes:
        `lit`, `var`, `letBind`, `ifBranch`, `typeOf`, `eq`, `natOp`,
        `cons`, `uncons`, `mapGet`, `mapPut`, `mapKeys`, `foldList`
    - 2 discovered structural/isolation nodes required by `W2.2`/`W2.3`/`W2.5`/`W2.7`:
        `foldNat` (bounded `K`-step numeric iteration without `O(K)` list allocation bombs)
        `runCode` (budget-isolated execution of `Val`-encoded `Expr` bundles returning `{:ok/:err}`)
    - 1 explicit Waist-1 host-hook boundary node:
        `primCall` -/
inductive Expr where
  | lit      : (p : PureVal) → Expr
  | var      : (name : String) → Expr
  | letBind  : (name : String) → (val : Expr) → (body : Expr) → Expr
  | ifBranch : (cond : Expr) → (thenBr : Expr) → (elseBr : Expr) → Expr
  | typeOf   : (e : Expr) → Expr
  | eq       : (a : Expr) → (b : Expr) → Expr
  | natOp    : (op : NatOp) → (a : Expr) → (b : Expr) → Expr
  | cons     : (head : Expr) → (tail : Expr) → Expr
  | uncons   : (xs : Expr) → (nilBr : Expr) → (hVar : String) → (tVar : String) → (consBr : Expr) → Expr
  | mapGet   : (m : Expr) → (k : Expr) → (fallback : Expr) → Expr
  | mapPut   : (m : Expr) → (k : Expr) → (v : Expr) → Expr
  | mapKeys  : (m : Expr) → Expr
  | foldList : (xs : Expr) → (init : Expr) → (accVar : String) → (elemVar : String) → (step : Expr) → Expr
  | foldNat  : (count : Expr) → (init : Expr) → (accVar : String) → (idxVar : String) → (step : Expr) → Expr
  | runCode  : (fuelCap : Expr) → (byteCap : Expr) → (codeVal : Expr) → (argEnv : Expr) → Expr
  | primCall : (op : PrimOp) → (args : List Expr) → Expr
  deriving Repr

/-- Exact constructor tag inventory of `Expr` (16 tags). -/
def exprNodeTags : List String :=
  [ "lit", "var", "let", "if", "type-of", "eq", "nat-op"
  , "cons", "uncons", "map-get", "map-put", "map-keys"
  , "fold-list", "fold-nat", "run-code", "prim-call" ]

theorem exprNodeTags_count : exprNodeTags.length = 16 := rfl

mutual
  /-- Serializes any `Expr` AST into plain voucher-free EDN-like `PureVal` data (`W2.3`). -/
  def encodeExpr : Expr → PureVal
    | .lit p =>
        .plist [.psym "lit", p]
    | .var name =>
        .plist [.psym "var", .pstr name]
    | .letBind name val body =>
        .plist [.psym "let", .pstr name, encodeExpr val, encodeExpr body]
    | .ifBranch c t e =>
        .plist [.psym "if", encodeExpr c, encodeExpr t, encodeExpr e]
    | .typeOf e =>
        .plist [.psym "type-of", encodeExpr e]
    | .eq a b =>
        .plist [.psym "eq", encodeExpr a, encodeExpr b]
    | .natOp op a b =>
        .plist [.psym "nat-op", .psym op.tag, encodeExpr a, encodeExpr b]
    | .cons h t =>
        .plist [.psym "cons", encodeExpr h, encodeExpr t]
    | .uncons xs nilBr hVar tVar consBr =>
        .plist [.psym "uncons", encodeExpr xs, encodeExpr nilBr, .pstr hVar, .pstr tVar, encodeExpr consBr]
    | .mapGet m k d =>
        .plist [.psym "map-get", encodeExpr m, encodeExpr k, encodeExpr d]
    | .mapPut m k v =>
        .plist [.psym "map-put", encodeExpr m, encodeExpr k, encodeExpr v]
    | .mapKeys m =>
        .plist [.psym "map-keys", encodeExpr m]
    | .foldList xs init accV elemV step =>
        .plist [.psym "fold-list", encodeExpr xs, encodeExpr init, .pstr accV, .pstr elemV, encodeExpr step]
    | .foldNat cnt init accV idxV step =>
        .plist [.psym "fold-nat", encodeExpr cnt, encodeExpr init, .pstr accV, .pstr idxV, encodeExpr step]
    | .runCode fCap bCap code env =>
        .plist [.psym "run-code", encodeExpr fCap, encodeExpr bCap, encodeExpr code, encodeExpr env]
    | .primCall op args =>
        .plist [.psym "prim-call", .psym op.tag, .plist (encodeExprList args)]

  def encodeExprList : List Expr → List PureVal
    | []      => []
    | e :: es => encodeExpr e :: encodeExprList es
end

mutual
  /-- Decodes a runtime `Val` into an `Expr` AST.
      Rejects any `Val.voucher` smuggled inside a `:lit` node via `decodePureVal`. -/
  def decodeExpr : Val → Option Expr
    | .list [.sym "lit", v] =>
        match decodePureVal v with
        | some p => some (.lit p)
        | none   => none
    | .list [.sym "var", .str name] =>
        some (.var name)
    | .list [.sym "let", .str name, v, b] =>
        match decodeExpr v, decodeExpr b with
        | some ev, some eb => some (.letBind name ev eb)
        | _, _             => none
    | .list [.sym "if", c, t, e] =>
        match decodeExpr c, decodeExpr t, decodeExpr e with
        | some ec, some et, some ee => some (.ifBranch ec et ee)
        | _, _, _                   => none
    | .list [.sym "type-of", e] =>
        match decodeExpr e with
        | some ee => some (.typeOf ee)
        | none    => none
    | .list [.sym "eq", a, b] =>
        match decodeExpr a, decodeExpr b with
        | some ea, some eb => some (.eq ea eb)
        | _, _             => none
    | .list [.sym "nat-op", .sym opTag, a, b] =>
        match NatOp.fromTag opTag, decodeExpr a, decodeExpr b with
        | some op, some ea, some eb => some (.natOp op ea eb)
        | _, _, _                   => none
    | .list [.sym "cons", h, t] =>
        match decodeExpr h, decodeExpr t with
        | some eh, some et => some (.cons eh et)
        | _, _             => none
    | .list [.sym "uncons", xs, nilBr, .str hVar, .str tVar, consBr] =>
        match decodeExpr xs, decodeExpr nilBr, decodeExpr consBr with
        | some exs, some enil, some econs => some (.uncons exs enil hVar tVar econs)
        | _, _, _                         => none
    | .list [.sym "map-get", m, k, d] =>
        match decodeExpr m, decodeExpr k, decodeExpr d with
        | some em, some ek, some ed => some (.mapGet em ek ed)
        | _, _, _                   => none
    | .list [.sym "map-put", m, k, v] =>
        match decodeExpr m, decodeExpr k, decodeExpr v with
        | some em, some ek, some ev => some (.mapPut em ek ev)
        | _, _, _                   => none
    | .list [.sym "map-keys", m] =>
        match decodeExpr m with
        | some em => some (.mapKeys em)
        | none    => none
    | .list [.sym "fold-list", xs, init, .str accV, .str elemV, step] =>
        match decodeExpr xs, decodeExpr init, decodeExpr step with
        | some exs, some einit, some estep => some (.foldList exs einit accV elemV estep)
        | _, _, _                          => none
    | .list [.sym "fold-nat", cnt, init, .str accV, .str idxV, step] =>
        match decodeExpr cnt, decodeExpr init, decodeExpr step with
        | some ecnt, some einit, some estep => some (.foldNat ecnt einit accV idxV estep)
        | _, _, _                           => none
    | .list [.sym "run-code", fCap, bCap, code, env] =>
        match decodeExpr fCap, decodeExpr bCap, decodeExpr code, decodeExpr env with
        | some ef, some eb, some ec, some eenv => some (.runCode ef eb ec eenv)
        | _, _, _, _                           => none
    | .list [.sym "prim-call", .sym pTag, .list rawArgs] =>
        match PrimOp.fromTag pTag, decodeExprList rawArgs with
        | some op, some eArgs => some (.primCall op eArgs)
        | _, _                => none
    | _ => none

  def decodeExprList : List Val → Option (List Expr)
    | []      => some []
    | v :: vs =>
        match decodeExpr v, decodeExprList vs with
        | some e, some es => some (e :: es)
        | _, _            => none
end

mutual
  /-- Round-trip theorem: every `Expr` serialized via `encodeExpr` decodes back to itself. -/
  theorem decode_encode_expr : ∀ e : Expr, decodeExpr (encodeExpr e).toVal = some e
    | .lit p => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr, decodePureVal_toVal]
    | .var name => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr]
    | .letBind name val body => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr,
          decode_encode_expr val, decode_encode_expr body]
    | .ifBranch c t e => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr,
          decode_encode_expr c, decode_encode_expr t, decode_encode_expr e]
    | .typeOf e => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr, decode_encode_expr e]
    | .eq a b => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr,
          decode_encode_expr a, decode_encode_expr b]
    | .natOp op a b => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr,
          NatOp.fromTag_tag, decode_encode_expr a, decode_encode_expr b]
    | .cons h t => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr,
          decode_encode_expr h, decode_encode_expr t]
    | .uncons xs nilBr hVar tVar consBr => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr,
          decode_encode_expr xs, decode_encode_expr nilBr, decode_encode_expr consBr]
    | .mapGet m k d => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr,
          decode_encode_expr m, decode_encode_expr k, decode_encode_expr d]
    | .mapPut m k v => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr,
          decode_encode_expr m, decode_encode_expr k, decode_encode_expr v]
    | .mapKeys m => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr, decode_encode_expr m]
    | .foldList xs init accV elemV step => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr,
          decode_encode_expr xs, decode_encode_expr init, decode_encode_expr step]
    | .foldNat cnt init accV idxV step => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr,
          decode_encode_expr cnt, decode_encode_expr init, decode_encode_expr step]
    | .runCode fCap bCap code env => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr,
          decode_encode_expr fCap, decode_encode_expr bCap, decode_encode_expr code,
          decode_encode_expr env]
    | .primCall op args => by
        simp [encodeExpr, PureVal.toVal, PureVal.toValList, decodeExpr,
          PrimOp.fromTag_tag, decode_encode_exprList args]

  theorem decode_encode_exprList :
      ∀ es : List Expr, decodeExprList (PureVal.toValList (encodeExprList es)) = some es
    | []      => rfl
    | e :: es => by
        simp [encodeExprList, PureVal.toValList, decodeExprList,
          decode_encode_expr e, decode_encode_exprList es]
end

/-! ## 3. Read-Only Host Context (`HostCtx`), Crypto Helpers, & Metered Evaluator (`eval`) -/

/-- Deterministic 64-hex content hash mixer used as default `HostCtx.hashFn` in `#eval` runs.
    Mixes four independent 64-bit FNV-1a/SplitMix lanes over the canonical prefix-free UTF-8 string. -/
def u64ToHex16 (x : UInt64) : String :=
  let hexChars : Array Char := #['0','1','2','3','4','5','6','7','8','9','a','b','c','d','e','f']
  let rec go (i : Nat) (cur : UInt64) (acc : List Char) : List Char :=
    match i with
    | 0 => acc
    | i' + 1 =>
        let nib := (cur &&& 0xf).toNat
        let ch := hexChars.getD nib '0'
        go i' (cur >>> 4) (ch :: acc)
  String.ofList (go 16 x [])

def mix256Hex (s : String) : String :=
  let chars := s.toList
  let stepLane (seed prime : UInt64) : UInt64 :=
    chars.foldl (fun h c =>
      let x := (h ^^^ UInt64.ofNat c.toNat) * prime
      x ^^^ (x >>> 29)) seed
  let h0 := stepLane 0xcbf29ce484222325 0x100000001b3
  let h1 := stepLane 0x9e3779b97f4a7c15 0xbf58476d1ce4e5b9
  let h2 := stepLane 0x94d049bb133111eb 0x100000001b3
  let h3 := stepLane 0x517cc1b727220a95 0x94d049bb133111eb
  u64ToHex16 h0 ++ u64ToHex16 h1 ++ u64ToHex16 h2 ++ u64ToHex16 h3

/-- Default deterministic signature model for `#eval`: valid signature for `(pubKey, msgDigest)`
    matches `mix256Hex ("SIG:" ++ netStr "K" pubKey ++ netStr "M" msgDigest)`. -/
def signWithKey (pubKey msgDigest : String) : String :=
  mix256Hex ("SIG:" ++ Val.netStr "K" pubKey ++ Val.netStr "M" msgDigest)

def defaultVerifySig (pubKey msgDigest sig : String) : Bool :=
  (!pubKey.isEmpty) && (sig == signWithKey pubKey msgDigest)

/-- Uniform per-part read clearance window (`§2.1` Line 4):
    contiguous per-part `Taken`-fact sequence numbers `[grantFrom .. grantUpTo]` while `active = true`.
    Revoking sets `active = false` (closing `A4`); pre-grant items (`seq < grantFrom`) are excluded
    (closing `A4-bis`). -/
structure PartClearance where
  lane      : String
  part      : String
  grantFrom : Nat
  grantUpTo : Nat
  active    : Bool
  deriving DecidableEq, Repr

/-- A single materialized `Taken` fact in a part, tagged with its contiguous per-part `factSeq`. -/
structure PartFactRow where
  factSeq : Nat
  key     : Val
  val     : Val
  deriving Repr

/-- Read-only Waist-1 host context supplied to `TreeEval.eval`. -/
structure HostCtx where
  activePrims : List String := PrimOp.standardManifest
  clearances  : List PartClearance := []
  worldParts  : List ((String × String) × List PartFactRow) := []
  hashFn      : String → String := mix256Hex
  verifySigFn : String → String → String → Bool := defaultVerifySig
  operatorKey : String := "operator-boundary-key-v1"

namespace HostCtx

/-- Line-4 uniform per-part slice projection:
    - If caller has NO `active = true` clearance for `(lane, part)`, returns `Val.nil`
      ("pointers to hidden items reading as nothing", Line 4).
    - Otherwise folds ONLY rows with `c.grantFrom ≤ row.factSeq ≤ c.grantUpTo` into a `Val.map`. -/
def readClearedPart (ctx : HostCtx) (lane part : String) : Val :=
  match ctx.clearances.find? (fun c => c.lane == lane && c.part == part && c.active) with
  | none => .nil
  | some c =>
      match ctx.worldParts.find? (fun entry => entry.1 == (lane, part)) with
      | none => .map []
      | some (_, rows) =>
          let visible := rows.filter (fun r => decide (c.grantFrom ≤ r.factSeq ∧ r.factSeq ≤ c.grantUpTo))
          let kvs := visible.foldl (fun acc r => Val.mapAssoc acc r.key r.val) []
          .map kvs

def digestVal (ctx : HostCtx) (v : Val) : String :=
  ctx.hashFn (Val.canonicalEncode v)

/-- Collects all `CapVoucher`s reachable by this caller through `readClearedPart`. -/
def clearedVouchers (ctx : HostCtx) : List CapVoucher :=
  ctx.worldParts.foldl (fun acc entry =>
    acc ++ Val.vouchersOf (ctx.readClearedPart entry.1.1 entry.1.2)) []

end HostCtx

/-- Structured evaluator error reasons. -/
inductive EvalErr where
  | outOfFuel     : EvalErr
  | outOfBytes    : EvalErr
  | unboundVar    : String → EvalErr
  | typeMismatch  : String → EvalErr
  | invalidCode   : EvalErr
  | disabledPrim  : String → EvalErr
  | arityMismatch : String → EvalErr
  deriving DecidableEq, Repr

namespace EvalErr

def tag : EvalErr → String
  | .outOfFuel       => "out-of-fuel"
  | .outOfBytes      => "out-of-bytes"
  | .unboundVar s    => "unbound-var:" ++ s
  | .typeMismatch s  => "type-mismatch:" ++ s
  | .invalidCode     => "invalid-code"
  | .disabledPrim s  => "disabled-prim:" ++ s
  | .arityMismatch s => "arity-mismatch:" ++ s

end EvalErr

/-- Outcome of metered tree evaluation, always reporting remaining `(remFuel, remBytes)`. -/
inductive EvalResult where
  | ok  : (val : Val) → (remFuel : Nat) → (remBytes : Nat) → EvalResult
  | err : (kind : EvalErr) → (remFuel : Nat) → (remBytes : Nat) → EvalResult
  deriving Repr

namespace EvalResult

def remFuel : EvalResult → Nat
  | .ok _ rf _  => rf
  | .err _ rf _ => rf

def remBytes : EvalResult → Nat
  | .ok _ _ rb  => rb
  | .err _ _ rb => rb

def val? : EvalResult → Option Val
  | .ok v _ _ => some v
  | .err _ _ _ => none

end EvalResult

/-- Environment lookup & lexical binding over `env : Val` (`Val.map` mapping `.str name -> Val`). -/
def envLookup (env : Val) (name : String) : Option Val :=
  match env with
  | .map kvs => Val.mapLookup kvs (.str name)
  | _        => none

def envBind (env : Val) (name : String) (v : Val) : Val :=
  match env with
  | .map kvs => .map ((.str name, v) :: kvs)
  | _        => .map [(.str name, v)]

/-- Deducts `cost` bytes from `remBytes`, returning `none` if `remBytes < cost`. -/
def chargeBytes (remBytes cost : Nat) : Option Nat :=
  if cost ≤ remBytes then some (remBytes - cost) else none

def parseCapRights (v : Val) : Option CapRights :=
  match v with
  | .map kvs =>
      let b (k : String) : Bool :=
        match Val.mapLookup kvs (.sym k) with
        | some (.bool flag) => flag
        | _                 => false
      some { see := b "see", write := b "write", give := b "give",
             owner := b "owner", release := b "release" }
  | _ => none

def parseVoucherMode (v : Val) : Option VoucherMode :=
  match v with
  | .map kvs =>
      match Val.mapLookup kvs (.sym "single-use") with
      | some (.bool su) =>
          match Val.mapLookup kvs (.sym "max-tick") with
          | none | some .nil => some { singleUse := su, maxTick := none }
          | some (.nat t)    => some { singleUse := su, maxTick := some t }
          | _                => none
      | _ => none
  | _ => none

def voucherToInfoMap (vc : CapVoucher) : Val :=
  .map
    [ (.sym "id", .nat vc.id)
    , (.sym "issuer", .str vc.issuer)
    , (.sym "target-lane", .str vc.targetLane)
    , (.sym "target-part", .str vc.targetPart)
    , (.sym "parent-loan", .nat vc.parentLoan)
    , (.sym "ancestor-loans", .list (vc.ancestorLoans.map .nat))
    , (.sym "ancestor-vouchers", .list (vc.ancestorVouchers.map .nat))
    , (.sym "rights", .map
        [ (.sym "see", .bool vc.rights.see)
        , (.sym "write", .bool vc.rights.write)
        , (.sym "give", .bool vc.rights.give)
        , (.sym "owner", .bool vc.rights.owner)
        , (.sym "release", .bool vc.rights.release) ])
    , (.sym "mode", .map
        [ (.sym "single-use", .bool vc.mode.singleUse)
        , (.sym "max-tick", match vc.mode.maxTick with | some t => .nat t | none => .nil) ]) ]

/-- Executes a single Waist-1 host primitive `op` over already-evaluated arguments `args`. -/
def execPrim (ctx : HostCtx) (op : PrimOp) (args : List Val) : Except EvalErr Val :=
  if !(ctx.activePrims.contains op.tag) then
    .error (.disabledPrim op.tag)
  else
    match op, args with
    | .primManifest, [] =>
        .ok (.list (ctx.activePrims.map .sym))
    | .primManifest, _ =>
        .error (.arityMismatch op.tag)

    | .readCleared, [.str lane, .str part] =>
        .ok (ctx.readClearedPart lane part)
    | .readCleared, _ =>
        .error (.typeMismatch "read-cleared expects (str, str)")

    | .digest, [v] =>
        .ok (.str (ctx.digestVal v))
    | .digest, [salt, v] =>
        .ok (.str (ctx.digestVal (.list [salt, v])))
    | .digest, _ =>
        .error (.arityMismatch op.tag)

    | .hasVoucher, [v] =>
        .ok (.bool (Val.hasVoucher v))
    | .hasVoucher, _ =>
        .error (.arityMismatch op.tag)

    | .stripVouchers, [v] =>
        .ok (Val.stripVouchers v)
    | .stripVouchers, _ =>
        .error (.arityMismatch op.tag)

    | .inspectVoucher, [.voucher vc] =>
        .ok (voucherToInfoMap vc)
    | .inspectVoucher, [_] =>
        .ok .nil
    | .inspectVoucher, _ =>
        .error (.arityMismatch op.tag)

    | .attenuateVoucher, [.voucher parentVc, newIdVal, newRightsVal, newModeVal] =>
        match newIdVal, parseCapRights newRightsVal, parseVoucherMode newModeVal with
        | .nat childId, some cr, some cm =>
            let childVc : CapVoucher :=
              { id               := childId
                issuer           := parentVc.issuer
                targetLane       := parentVc.targetLane
                targetPart       := parentVc.targetPart
                parentLoan       := parentVc.parentLoan
                ancestorLoans    := parentVc.parentLoan :: parentVc.ancestorLoans
                ancestorVouchers := parentVc.id :: parentVc.ancestorVouchers
                rights           := cr
                mode             := cm }
            -- Waist-1 enforces `A5` & narrowing: returns `.nil` on ANY widening attempt!
            if childVc.narrowedFrom parentVc then
              .ok (.voucher childVc)
            else
              .ok .nil
        | _, _, _ => .ok .nil
    | .attenuateVoucher, [_, _, _, _] =>
        .ok .nil
    | .attenuateVoucher, _ =>
        .error (.arityMismatch op.tag)

    | .verifySig, [.str pubKey, .str msgDigest, .str sig] =>
        .ok (.bool (ctx.verifySigFn pubKey msgDigest sig))
    | .verifySig, [_, _, _] =>
        .ok (.bool false)
    | .verifySig, _ =>
        .error (.arityMismatch op.tag)

    | .verifyOperatorSeal, [.str payloadDigest, .str opSeal] =>
        .ok (.bool (ctx.verifySigFn ctx.operatorKey payloadDigest opSeal))
    | .verifyOperatorSeal, [_, _] =>
        .ok (.bool false)
    | .verifyOperatorSeal, _ =>
        .error (.arityMismatch op.tag)

def evalNatOp (op : NatOp) (a b : Nat) : Val :=
  match op with
  | .add => .nat (a + b)
  | .sub => .nat (a - b)
  | .mul => .nat (a * b)
  | .lt  => .bool (decide (a < b))
  | .le  => .bool (decide (a ≤ b))

mutual
  /-- Total, deterministic, step- and byte-metered tagged-tree evaluator (`§2.1` Lines 1 & 6, Call 1 & 2).
      Every recursive descent strictly decreases `fuel` (`termination_by fuel`). -/
  def eval (fuel byteBudget : Nat) (ctx : HostCtx) (env : Val) (e : Expr) : EvalResult :=
    match fuel with
    | 0 => .err .outOfFuel 0 byteBudget
    | f + 1 =>
        match e with
        | .lit p =>
            let v := p.toVal
            match chargeBytes byteBudget v.byteSize with
            | some rb => .ok v f rb
            | none    => .err .outOfBytes f byteBudget

        | .var name =>
            match envLookup env name with
            | some v => .ok v f byteBudget
            | none   => .err (.unboundVar name) f byteBudget

        | .letBind name valExpr bodyExpr =>
            match eval f byteBudget ctx env valExpr with
            | .err k rf rb => .err k (min rf f) rb
            | .ok v1 rf1 rb1 =>
                let f1 := min rf1 f
                eval f1 rb1 ctx (envBind env name v1) bodyExpr

        | .ifBranch condExpr thenBr elseBr =>
            match eval f byteBudget ctx env condExpr with
            | .err k rf rb => .err k (min rf f) rb
            | .ok cv rf1 rb1 =>
                let f1 := min rf1 f
                if cv.isTruthy then
                  eval f1 rb1 ctx env thenBr
                else
                  eval f1 rb1 ctx env elseBr

        | .typeOf sub =>
            match eval f byteBudget ctx env sub with
            | .err k rf rb => .err k (min rf f) rb
            | .ok v rf1 rb1 =>
                let res := Val.sym v.typeTag
                match chargeBytes rb1 res.byteSize with
                | some rb2 => .ok res (min rf1 f) rb2
                | none     => .err .outOfBytes (min rf1 f) rb1

        | .eq aExpr bExpr =>
            match eval f byteBudget ctx env aExpr with
            | .err k rf rb => .err k (min rf f) rb
            | .ok va rf1 rb1 =>
                let f1 := min rf1 f
                match eval f1 rb1 ctx env bExpr with
                | .err k rf rb => .err k (min rf f1) rb
                | .ok vb rf2 rb2 =>
                    match chargeBytes rb2 1 with
                    | some rb3 => .ok (.bool (Val.beq va vb)) (min rf2 f1) rb3
                    | none     => .err .outOfBytes (min rf2 f1) rb2

        | .natOp op aExpr bExpr =>
            match eval f byteBudget ctx env aExpr with
            | .err k rf rb => .err k (min rf f) rb
            | .ok va rf1 rb1 =>
                let f1 := min rf1 f
                match eval f1 rb1 ctx env bExpr with
                | .err k rf rb => .err k (min rf f1) rb
                | .ok vb rf2 rb2 =>
                    let f2 := min rf2 f1
                    match va, vb with
                    | .nat na, .nat nb =>
                        let res := evalNatOp op na nb
                        match chargeBytes rb2 res.byteSize with
                        | some rb3 => .ok res f2 rb3
                        | none     => .err .outOfBytes f2 rb2
                    | _, _ => .err (.typeMismatch "nat-op expects (nat, nat)") f2 rb2

        | .cons hExpr tExpr =>
            match eval f byteBudget ctx env hExpr with
            | .err k rf rb => .err k (min rf f) rb
            | .ok vh rf1 rb1 =>
                let f1 := min rf1 f
                match eval f1 rb1 ctx env tExpr with
                | .err k rf rb => .err k (min rf f1) rb
                | .ok vt rf2 rb2 =>
                    let f2 := min rf2 f1
                    match vt with
                    | .list xs =>
                        match chargeBytes rb2 (4 + vh.byteSize) with
                        | some rb3 => .ok (.list (vh :: xs)) f2 rb3
                        | none     => .err .outOfBytes f2 rb2
                    | _ => .err (.typeMismatch "cons expects list tail") f2 rb2

        | .uncons xsExpr nilBr hVar tVar consBr =>
            match eval f byteBudget ctx env xsExpr with
            | .err k rf rb => .err k (min rf f) rb
            | .ok vxs rf1 rb1 =>
                let f1 := min rf1 f
                match vxs with
                | .list [] => eval f1 rb1 ctx env nilBr
                | .list (h :: t) =>
                    let env' := envBind (envBind env tVar (.list t)) hVar h
                    eval f1 rb1 ctx env' consBr
                | _ => .err (.typeMismatch "uncons expects list") f1 rb1

        | .mapGet mExpr kExpr dExpr =>
            match eval f byteBudget ctx env mExpr with
            | .err k rf rb => .err k (min rf f) rb
            | .ok vm rf1 rb1 =>
                let f1 := min rf1 f
                match eval f1 rb1 ctx env kExpr with
                | .err k rf rb => .err k (min rf f1) rb
                | .ok vk rf2 rb2 =>
                    let f2 := min rf2 f1
                    match eval f2 rb2 ctx env dExpr with
                    | .err k rf rb => .err k (min rf f2) rb
                    | .ok vd rf3 rb3 =>
                        let f3 := min rf3 f2
                        match vm with
                        | .map kvs => .ok (Val.mapLookupDefault kvs vk vd) f3 rb3
                        | _        => .ok vd f3 rb3

        | .mapPut mExpr kExpr vExpr =>
            match eval f byteBudget ctx env mExpr with
            | .err k rf rb => .err k (min rf f) rb
            | .ok vm rf1 rb1 =>
                let f1 := min rf1 f
                match eval f1 rb1 ctx env kExpr with
                | .err k rf rb => .err k (min rf f1) rb
                | .ok vk rf2 rb2 =>
                    let f2 := min rf2 f1
                    match eval f2 rb2 ctx env vExpr with
                    | .err k rf rb => .err k (min rf f2) rb
                    | .ok vv rf3 rb3 =>
                        let f3 := min rf3 f2
                        match vm with
                        | .map kvs =>
                            let cost := 8 + vk.byteSize + vv.byteSize
                            match chargeBytes rb3 cost with
                            | some rb4 => .ok (.map (Val.mapAssoc kvs vk vv)) f3 rb4
                            | none     => .err .outOfBytes f3 rb3
                        | _ => .err (.typeMismatch "map-put expects map") f3 rb3

        | .mapKeys mExpr =>
            match eval f byteBudget ctx env mExpr with
            | .err k rf rb => .err k (min rf f) rb
            | .ok vm rf1 rb1 =>
                let f1 := min rf1 f
                match vm with
                | .map kvs =>
                    let ks := Val.list (Val.mapKeysOf kvs)
                    match chargeBytes rb1 ks.byteSize with
                    | some rb2 => .ok ks f1 rb2
                    | none     => .err .outOfBytes f1 rb1
                | _ => .ok (.list []) f1 rb1

        | .foldList xsExpr initExpr accVar elemVar stepExpr =>
            match eval f byteBudget ctx env xsExpr with
            | .err k rf rb => .err k (min rf f) rb
            | .ok vxs rf1 rb1 =>
                let f1 := min rf1 f
                match eval f1 rb1 ctx env initExpr with
                | .err k rf rb => .err k (min rf f1) rb
                | .ok vinit rf2 rb2 =>
                    let f2 := min rf2 f1
                    match vxs with
                    | .list xs => evalFoldList f2 rb2 ctx env accVar elemVar stepExpr xs vinit
                    | _        => .err (.typeMismatch "fold-list expects list") f2 rb2

        | .foldNat cntExpr initExpr accVar idxVar stepExpr =>
            match eval f byteBudget ctx env cntExpr with
            | .err k rf rb => .err k (min rf f) rb
            | .ok vcnt rf1 rb1 =>
                let f1 := min rf1 f
                match eval f1 rb1 ctx env initExpr with
                | .err k rf rb => .err k (min rf f1) rb
                | .ok vinit rf2 rb2 =>
                    let f2 := min rf2 f1
                    match vcnt with
                    | .nat cnt => evalFoldNat f2 rb2 ctx env accVar idxVar stepExpr cnt 0 vinit
                    | _        => .err (.typeMismatch "fold-nat expects nat") f2 rb2

        | .runCode fCapExpr bCapExpr codeExpr envExpr =>
            match eval f byteBudget ctx env fCapExpr with
            | .err k rf rb => .err k (min rf f) rb
            | .ok vfCap rf1 rb1 =>
                let f1 := min rf1 f
                match eval f1 rb1 ctx env bCapExpr with
                | .err k rf rb => .err k (min rf f1) rb
                | .ok vbCap rf2 rb2 =>
                    let f2 := min rf2 f1
                    match eval f2 rb2 ctx env codeExpr with
                    | .err k rf rb => .err k (min rf f2) rb
                    | .ok vCode rf3 rb3 =>
                        let f3 := min rf3 f2
                        match eval f3 rb3 ctx env envExpr with
                        | .err k rf rb => .err k (min rf f3) rb
                        | .ok vSubEnv rf4 rb4 =>
                            let f4 := min rf4 f3
                            match vfCap, vbCap with
                            | .nat capF, .nat capB =>
                                -- Monotonicity-preserving sandbox rule:
                                -- Parent MUST hold at least `(capF, capB)` plus wrapper overhead (16 bytes),
                                -- so child always runs at exact `(capF, capB)` independent of parent's excess fuel!
                                if _hF : capF ≤ f4 then
                                  match chargeBytes rb4 (capB + 16) with
                                  | none => .err .outOfBytes f4 rb4
                                  | some remParentB =>
                                      let remParentF := f4 - capF
                                      match decodeExpr vCode with
                                      | none =>
                                          let res := Val.map [(.sym "ok", .bool false), (.sym "err", .sym "invalid-code")]
                                          .ok res (remParentF + capF) (remParentB + capB)
                                      | some childAst =>
                                          match eval capF capB ctx vSubEnv childAst with
                                          | .ok cv crf crb =>
                                              let res := Val.map [(.sym "ok", .bool true), (.sym "val", cv)]
                                              .ok res (remParentF + min crf capF) (remParentB + min crb capB)
                                          | .err ck crf crb =>
                                              let res := Val.map [(.sym "ok", .bool false), (.sym "err", .sym ck.tag)]
                                              .ok res (remParentF + min crf capF) (remParentB + min crb capB)
                                else
                                  .err .outOfFuel f4 rb4
                            | _, _ => .err (.typeMismatch "run-code expects (nat, nat, code, env)") f4 rb4

        | .primCall op argExprs =>
            match evalArgs f byteBudget ctx env argExprs with
            | (.err k rf rb, _) => .err k (min rf f) rb
            | (.ok _ rf1 rb1, argVals) =>
                let f1 := min rf1 f
                match execPrim ctx op argVals with
                | .error ek => .err ek f1 rb1
                | .ok res =>
                    match chargeBytes rb1 res.byteSize with
                    | some rb2 => .ok res f1 rb2
                    | none     => .err .outOfBytes f1 rb1
  termination_by fuel
  decreasing_by all_goals (try simp_all); (try omega)

  def evalArgs (fuel byteBudget : Nat) (ctx : HostCtx) (env : Val) (es : List Expr) :
      EvalResult × List Val :=
    match es with
    | [] => (.ok .nil fuel byteBudget, [])
    | a :: rest =>
        match fuel with
        | 0 => (.err .outOfFuel 0 byteBudget, [])
        | cf + 1 =>
            match eval cf byteBudget ctx env a with
            | .err k rf rb => (.err k (min rf cf) rb, [])
            | .ok va rf1 rb1 =>
                let f1 := min rf1 cf
                match evalArgs f1 rb1 ctx env rest with
                | (.err k rf rb, _) => (.err k (min rf f1) rb, [])
                | (.ok _ rf2 rb2, vs) => (.ok .nil (min rf2 f1) rb2, va :: vs)
  termination_by fuel
  decreasing_by all_goals (try simp_all); (try omega)

  def evalFoldList (fuel byteBudget : Nat) (ctx : HostCtx) (env : Val)
      (accVar elemVar : String) (stepExpr : Expr) (xs : List Val) (acc : Val) : EvalResult :=
    match xs with
    | [] => .ok acc fuel byteBudget
    | x :: rest =>
        match fuel with
        | 0 => .err .outOfFuel 0 byteBudget
        | cf + 1 =>
            let stepEnv := envBind (envBind env accVar acc) elemVar x
            match eval cf byteBudget ctx stepEnv stepExpr with
            | .err k rf rb => .err k (min rf cf) rb
            | .ok nextAcc rf1 rb1 =>
                let f1 := min rf1 cf
                evalFoldList f1 rb1 ctx env accVar elemVar stepExpr rest nextAcc
  termination_by fuel
  decreasing_by all_goals (try simp_all); (try omega)

  def evalFoldNat (fuel byteBudget : Nat) (ctx : HostCtx) (env : Val)
      (accVar idxVar : String) (stepExpr : Expr) (cnt idx : Nat) (acc : Val) : EvalResult :=
    if idx ≥ cnt then
      .ok acc fuel byteBudget
    else
      match fuel with
      | 0 => .err .outOfFuel 0 byteBudget
      | cf + 1 =>
          let stepEnv := envBind (envBind env accVar acc) idxVar (.nat idx)
          match eval cf byteBudget ctx stepEnv stepExpr with
          | .err k rf rb => .err k (min rf cf) rb
          | .ok nextAcc rf1 rb1 =>
              let f1 := min rf1 cf
              evalFoldNat f1 rb1 ctx env accVar idxVar stepExpr cnt (idx + 1) nextAcc
  termination_by fuel
  decreasing_by all_goals (try simp_all); (try omega)
end

/-! ## 4. Core Evaluator Meta-Theorems (`0 sorry`, `0` custom axioms) -/

/-- Determinism: `eval` is a pure mathematical function of `(fuel, byteBudget, ctx, env, e)`
    consulting zero ambient clocks, sockets, or mutable globals (§2.1 Lines 1 & 6). -/
theorem eval_deterministic (f b : Nat) (ctx : HostCtx) (env : Val) (e : Expr)
    (r1 r2 : EvalResult)
    (h1 : eval f b ctx env e = r1) (h2 : eval f b ctx env e = r2) : r1 = r2 :=
  h1.symm.trans h2

theorem chargeBytes_le {b cost rb : Nat} (h : chargeBytes b cost = some rb) : rb ≤ b := by
  unfold chargeBytes at h
  split at h
  · injection h with hEq; omega
  · contradiction

theorem chargeBytes_add {b cost rb db : Nat} (h : chargeBytes b cost = some rb) :
    chargeBytes (b + db) cost = some (rb + db) := by
  unfold chargeBytes at *
  split at h
  · rename_i hle
    injection h with hEq
    have hle2 : cost ≤ b + db := by omega
    simp [hle2]
    omega
  · contradiction

theorem min_eq_left_of_le {a b : Nat} (h : a ≤ b) : min a b = a := by
  omega

theorem evalArgs_fst_ok_nil :
    ∀ es fuel b ctx env u rf rb vs,
      evalArgs fuel b ctx env es = (.ok u rf rb, vs) → u = .nil
  | [], fuel, b, ctx, env, u, rf, rb, vs, h => by
      simp [evalArgs] at h
      exact h.1.1.symm
  | a :: rest, 0, b, ctx, env, u, rf, rb, vs, h => by
      simp [evalArgs] at h
  | a :: rest, cf + 1, b, ctx, env, u, rf, rb, vs, h => by
      simp only [evalArgs] at h
      cases hA : eval cf b ctx env a with
      | err _ _ _ => rw [hA] at h; simp at h
      | ok va rfa rba =>
        rw [hA] at h; dsimp only at h
        cases hR : evalArgs (min rfa cf) rba ctx env rest with
        | mk rr vsr =>
          rw [hR] at h
          cases rr <;> simp at h
          exact h.1.1.symm

/-- Bounded Resource Theorem (§2.2 #5):
    Every evaluation (`ok` or `err`) across `eval`, `evalArgs`, `evalFoldList`, and `evalFoldNat`
    terminates with `remFuel ≤ fuel` and `remBytes ≤ byteBudget` (never underflowing or exceeding budget). -/
theorem eval_all_bounds :
    ∀ fuel : Nat,
      (∀ b ctx env e,
        (eval fuel b ctx env e).remFuel ≤ fuel ∧
        (eval fuel b ctx env e).remBytes ≤ b) ∧
      (∀ b ctx env es,
        (evalArgs fuel b ctx env es).1.remFuel ≤ fuel ∧
        (evalArgs fuel b ctx env es).1.remBytes ≤ b) ∧
      (∀ b ctx env av ev step xs acc,
        (evalFoldList fuel b ctx env av ev step xs acc).remFuel ≤ fuel ∧
        (evalFoldList fuel b ctx env av ev step xs acc).remBytes ≤ b) ∧
      (∀ b ctx env av iv step cnt idx acc,
        (evalFoldNat fuel b ctx env av iv step cnt idx acc).remFuel ≤ fuel ∧
        (evalFoldNat fuel b ctx env av iv step cnt idx acc).remBytes ≤ b) := by
  intro fuel
  induction fuel using Nat.strongRecOn with
  | ind n ih =>
    refine ⟨?_, ?_, ?_, ?_⟩
    · -- 1. `eval`
      intro b ctx env e
      cases n with
      | zero => simp [eval, EvalResult.remFuel, EvalResult.remBytes]
      | succ f =>
        have ihF := fun m (hm : m < f + 1) => ih m hm
        cases e with
        | lit p =>
          simp only [eval]
          cases hcb : chargeBytes b p.toVal.byteSize with
          | none => simp [EvalResult.remFuel, EvalResult.remBytes]
          | some rb =>
            have := chargeBytes_le hcb
            simp [EvalResult.remFuel, EvalResult.remBytes]; omega
        | var name =>
          simp only [eval]
          cases envLookup env name <;> simp [EvalResult.remFuel, EvalResult.remBytes]
        | letBind name ve be =>
          simp only [eval]
          cases h1 : eval f b ctx env ve with
          | err k rf rb =>
            have hb1 := (ihF f (by omega)).1 b ctx env ve
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok v1 rf1 rb1 =>
            have hb1 := (ihF f (by omega)).1 b ctx env ve
            rw [h1] at hb1; dsimp only
            have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx (envBind env name v1) be
            simp [EvalResult.remFuel, EvalResult.remBytes] at hb1; omega
        | ifBranch ce te ee =>
          simp only [eval]
          cases h1 : eval f b ctx env ce with
          | err k rf rb =>
            have hb1 := (ihF f (by omega)).1 b ctx env ce
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok cv rf1 rb1 =>
            have hb1 := (ihF f (by omega)).1 b ctx env ce
            rw [h1] at hb1; dsimp only
            cases hcv : cv.isTruthy
            · simp only [Bool.false_eq_true, ↓reduceIte]
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env ee
              simp [EvalResult.remFuel, EvalResult.remBytes] at hb1; omega
            · simp only [↓reduceIte]
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env te
              simp [EvalResult.remFuel, EvalResult.remBytes] at hb1; omega
        | typeOf sub =>
          simp only [eval]
          cases h1 : eval f b ctx env sub with
          | err k rf rb =>
            have hb1 := (ihF f (by omega)).1 b ctx env sub
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok vs rf1 rb1 =>
            have hb1 := (ihF f (by omega)).1 b ctx env sub
            rw [h1] at hb1; dsimp only
            cases hcb : chargeBytes rb1 (Val.sym vs.typeTag).byteSize with
            | none => simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
            | some rb2 =>
              have := chargeBytes_le hcb
              simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
        | eq ae be =>
          simp only [eval]
          cases h1 : eval f b ctx env ae with
          | err k rf rb =>
            have hb1 := (ihF f (by omega)).1 b ctx env ae
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok va rf1 rb1 =>
            have hb1 := (ihF f (by omega)).1 b ctx env ae
            rw [h1] at hb1; dsimp only
            cases h2 : eval (min rf1 f) rb1 ctx env be with
            | err k rf rb =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env be
              rw [h2] at hb2; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 ⊢; omega
            | ok vb rf2 rb2 =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env be
              rw [h2] at hb2; dsimp only
              cases hcb : chargeBytes rb2 1 with
              | none => simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 ⊢; omega
              | some rb3 =>
                have := chargeBytes_le hcb
                simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 ⊢; omega
        | natOp op ae be =>
          simp only [eval]
          cases h1 : eval f b ctx env ae with
          | err k rf rb =>
            have hb1 := (ihF f (by omega)).1 b ctx env ae
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok va rf1 rb1 =>
            have hb1 := (ihF f (by omega)).1 b ctx env ae
            rw [h1] at hb1; dsimp only
            cases h2 : eval (min rf1 f) rb1 ctx env be with
            | err k rf rb =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env be
              rw [h2] at hb2; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 ⊢; omega
            | ok vb rf2 rb2 =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env be
              rw [h2] at hb2; dsimp only
              simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2
              cases va with
              | nat na =>
                cases vb with
                | nat nb =>
                  dsimp only
                  cases hcb : chargeBytes rb2 (evalNatOp op na nb).byteSize with
                  | none => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
                  | some rb3 =>
                    have := chargeBytes_le hcb
                    simp [EvalResult.remFuel, EvalResult.remBytes]; omega
                | _ => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
              | _ => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
        | cons he te =>
          simp only [eval]
          cases h1 : eval f b ctx env he with
          | err k rf rb =>
            have hb1 := (ihF f (by omega)).1 b ctx env he
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok vh rf1 rb1 =>
            have hb1 := (ihF f (by omega)).1 b ctx env he
            rw [h1] at hb1; dsimp only
            cases h2 : eval (min rf1 f) rb1 ctx env te with
            | err k rf rb =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env te
              rw [h2] at hb2; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 ⊢; omega
            | ok vt rf2 rb2 =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env te
              rw [h2] at hb2; dsimp only
              simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2
              cases vt with
              | list xs =>
                dsimp only
                cases hcb : chargeBytes rb2 (4 + vh.byteSize) with
                | none => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
                | some rb3 =>
                  have := chargeBytes_le hcb
                  simp [EvalResult.remFuel, EvalResult.remBytes]; omega
              | _ => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
        | uncons xse nilBr hv tv consBr =>
          simp only [eval]
          cases h1 : eval f b ctx env xse with
          | err k rf rb =>
            have hb1 := (ihF f (by omega)).1 b ctx env xse
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok vxs rf1 rb1 =>
            have hb1 := (ihF f (by omega)).1 b ctx env xse
            rw [h1] at hb1; dsimp only
            simp [EvalResult.remFuel, EvalResult.remBytes] at hb1
            cases vxs with
            | list xs =>
              cases xs with
              | nil =>
                dsimp only
                have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env nilBr
                omega
              | cons h t =>
                dsimp only
                have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx
                  (envBind (envBind env tv (.list t)) hv h) consBr
                omega
            | _ => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
        | mapGet me ke de =>
          simp only [eval]
          cases h1 : eval f b ctx env me with
          | err k rf rb =>
            have hb1 := (ihF f (by omega)).1 b ctx env me
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok vm rf1 rb1 =>
            have hb1 := (ihF f (by omega)).1 b ctx env me; rw [h1] at hb1; dsimp only
            cases h2 : eval (min rf1 f) rb1 ctx env ke with
            | err k rf rb =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env ke
              rw [h2] at hb2; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 ⊢; omega
            | ok vk rf2 rb2 =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env ke; rw [h2] at hb2; dsimp only
              cases h3 : eval (min rf2 (min rf1 f)) rb2 ctx env de with
              | err k rf rb =>
                have hb3 := (ihF (min rf2 (min rf1 f)) (by omega)).1 rb2 ctx env de
                rw [h3] at hb3; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 hb3 ⊢; omega
              | ok vd rf3 rb3 =>
                have hb3 := (ihF (min rf2 (min rf1 f)) (by omega)).1 rb2 ctx env de
                rw [h3] at hb3; dsimp only
                cases vm <;> simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 hb3 ⊢ <;> omega
        | mapPut me ke ve =>
          simp only [eval]
          cases h1 : eval f b ctx env me with
          | err k rf rb =>
            have hb1 := (ihF f (by omega)).1 b ctx env me
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok vm rf1 rb1 =>
            have hb1 := (ihF f (by omega)).1 b ctx env me; rw [h1] at hb1; dsimp only
            cases h2 : eval (min rf1 f) rb1 ctx env ke with
            | err k rf rb =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env ke
              rw [h2] at hb2; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 ⊢; omega
            | ok vk rf2 rb2 =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env ke; rw [h2] at hb2; dsimp only
              cases h3 : eval (min rf2 (min rf1 f)) rb2 ctx env ve with
              | err k rf rb =>
                have hb3 := (ihF (min rf2 (min rf1 f)) (by omega)).1 rb2 ctx env ve
                rw [h3] at hb3; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 hb3 ⊢; omega
              | ok vv rf3 rb3 =>
                have hb3 := (ihF (min rf2 (min rf1 f)) (by omega)).1 rb2 ctx env ve
                rw [h3] at hb3; dsimp only
                simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 hb3
                cases vm with
                | map kvs =>
                  dsimp only
                  cases hcb : chargeBytes rb3 (8 + vk.byteSize + vv.byteSize) with
                  | none => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
                  | some rb4 =>
                    have := chargeBytes_le hcb
                    simp [EvalResult.remFuel, EvalResult.remBytes]; omega
                | _ => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
        | mapKeys me =>
          simp only [eval]
          cases h1 : eval f b ctx env me with
          | err k rf rb =>
            have hb1 := (ihF f (by omega)).1 b ctx env me
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok vm rf1 rb1 =>
            have hb1 := (ihF f (by omega)).1 b ctx env me; rw [h1] at hb1; dsimp only
            simp [EvalResult.remFuel, EvalResult.remBytes] at hb1
            cases vm with
            | map kvs =>
              dsimp only
              cases hcb : chargeBytes rb1 (Val.list (Val.mapKeysOf kvs)).byteSize with
              | none => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
              | some rb2 =>
                have := chargeBytes_le hcb
                simp [EvalResult.remFuel, EvalResult.remBytes]; omega
            | _ => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
        | foldList xse inite av ev stepe =>
          simp only [eval]
          cases h1 : eval f b ctx env xse with
          | err k rf rb =>
            have hb1 := (ihF f (by omega)).1 b ctx env xse
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok vxs rf1 rb1 =>
            have hb1 := (ihF f (by omega)).1 b ctx env xse; rw [h1] at hb1; dsimp only
            cases h2 : eval (min rf1 f) rb1 ctx env inite with
            | err k rf rb =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env inite
              rw [h2] at hb2; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 ⊢; omega
            | ok vinit rf2 rb2 =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env inite; rw [h2] at hb2; dsimp only
              simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2
              cases vxs with
              | list xs =>
                dsimp only
                have hb3 := (ihF (min rf2 (min rf1 f)) (by omega)).2.2.1 rb2 ctx env av ev stepe xs vinit
                omega
              | _ => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
        | foldNat cnte inite av iv stepe =>
          simp only [eval]
          cases h1 : eval f b ctx env cnte with
          | err k rf rb =>
            have hb1 := (ihF f (by omega)).1 b ctx env cnte
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok vcnt rf1 rb1 =>
            have hb1 := (ihF f (by omega)).1 b ctx env cnte; rw [h1] at hb1; dsimp only
            cases h2 : eval (min rf1 f) rb1 ctx env inite with
            | err k rf rb =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env inite
              rw [h2] at hb2; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 ⊢; omega
            | ok vinit rf2 rb2 =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env inite; rw [h2] at hb2; dsimp only
              simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2
              cases vcnt with
              | nat cnt =>
                dsimp only
                have hb3 := (ihF (min rf2 (min rf1 f)) (by omega)).2.2.2 rb2 ctx env av iv stepe cnt 0 vinit
                omega
              | _ => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
        | runCode fce bce ce ee =>
          simp only [eval]
          cases h1 : eval f b ctx env fce with
          | err k rf rb =>
            have hb1 := (ihF f (by omega)).1 b ctx env fce
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok vfCap rf1 rb1 =>
            have hb1 := (ihF f (by omega)).1 b ctx env fce; rw [h1] at hb1; dsimp only
            cases h2 : eval (min rf1 f) rb1 ctx env bce with
            | err k rf rb =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env bce
              rw [h2] at hb2; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 ⊢; omega
            | ok vbCap rf2 rb2 =>
              have hb2 := (ihF (min rf1 f) (by omega)).1 rb1 ctx env bce; rw [h2] at hb2; dsimp only
              cases h3 : eval (min rf2 (min rf1 f)) rb2 ctx env ce with
              | err k rf rb =>
                have hb3 := (ihF (min rf2 (min rf1 f)) (by omega)).1 rb2 ctx env ce
                rw [h3] at hb3; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 hb3 ⊢; omega
              | ok vCode rf3 rb3 =>
                have hb3 := (ihF (min rf2 (min rf1 f)) (by omega)).1 rb2 ctx env ce; rw [h3] at hb3; dsimp only
                cases h4 : eval (min rf3 (min rf2 (min rf1 f))) rb3 ctx env ee with
                | err k rf rb =>
                  have hb4 := (ihF (min rf3 (min rf2 (min rf1 f))) (by omega)).1 rb3 ctx env ee
                  rw [h4] at hb4; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 hb3 hb4 ⊢; omega
                | ok vSubEnv rf4 rb4 =>
                  have hb4 := (ihF (min rf3 (min rf2 (min rf1 f))) (by omega)).1 rb3 ctx env ee
                  rw [h4] at hb4; dsimp only
                  simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 hb3 hb4
                  cases vfCap with
                  | nat capF =>
                    cases vbCap with
                    | nat capB =>
                      dsimp only
                      by_cases hCap : capF ≤ min rf4 (min rf3 (min rf2 (min rf1 f)))
                      · simp only [hCap, ↓reduceDIte]
                        cases hcb : chargeBytes rb4 (capB + 16) with
                        | none => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
                        | some remPB =>
                          have hremPB : remPB + (capB + 16) ≤ rb4 := by
                            unfold chargeBytes at hcb
                            split at hcb
                            · injection hcb with hEq; omega
                            · contradiction
                          dsimp only
                          cases decodeExpr vCode with
                          | none => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
                          | some childAst =>
                            dsimp only
                            cases eval capF capB ctx vSubEnv childAst <;>
                              simp [EvalResult.remFuel, EvalResult.remBytes] <;> omega
                      · simp only [hCap, ↓reduceDIte, EvalResult.remFuel, EvalResult.remBytes]; omega
                    | _ => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
                  | _ => simp [EvalResult.remFuel, EvalResult.remBytes]; omega
        | primCall op argExprs =>
          simp only [eval]
          cases h1 : evalArgs f b ctx env argExprs with
          | mk res argVals =>
            have hb1 := (ihF f (by omega)).2.1 b ctx env argExprs
            rw [h1] at hb1
            cases res with
            | err k rf rb =>
              simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
            | ok _ rf1 rb1 =>
              dsimp only
              cases execPrim ctx op argVals with
              | error ek => simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
              | ok rv =>
                dsimp only
                cases hcb : chargeBytes rb1 rv.byteSize with
                | none => simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
                | some rb2 =>
                  have := chargeBytes_le hcb
                  simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
    · -- 2. `evalArgs`
      intro b ctx env es
      cases es with
      | nil => simp [evalArgs, EvalResult.remFuel, EvalResult.remBytes]
      | cons a rest =>
        cases n with
        | zero => simp [evalArgs, EvalResult.remFuel, EvalResult.remBytes]
        | succ cf =>
          simp only [evalArgs]
          cases h1 : eval cf b ctx env a with
          | err k rf rb =>
            have hb1 := (ih cf (by omega)).1 b ctx env a
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok va rf1 rb1 =>
            have hb1 := (ih cf (by omega)).1 b ctx env a; rw [h1] at hb1; dsimp only
            cases h2 : evalArgs (min rf1 cf) rb1 ctx env rest with
            | mk r2 vs =>
              have hb2 := (ih (min rf1 cf) (by omega)).2.1 rb1 ctx env rest
              rw [h2] at hb2
              cases r2 <;> simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 hb2 ⊢ <;> omega
    · -- 3. `evalFoldList`
      intro b ctx env av ev step xs acc
      cases xs with
      | nil => simp [evalFoldList, EvalResult.remFuel, EvalResult.remBytes]
      | cons x rest =>
        cases n with
        | zero => simp [evalFoldList, EvalResult.remFuel, EvalResult.remBytes]
        | succ cf =>
          simp only [evalFoldList]
          cases h1 : eval cf b ctx (envBind (envBind env av acc) ev x) step with
          | err k rf rb =>
            have hb1 := (ih cf (by omega)).1 b ctx (envBind (envBind env av acc) ev x) step
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok nextAcc rf1 rb1 =>
            have hb1 := (ih cf (by omega)).1 b ctx (envBind (envBind env av acc) ev x) step
            rw [h1] at hb1; dsimp only
            have hb2 := (ih (min rf1 cf) (by omega)).2.2.1 rb1 ctx env av ev step rest nextAcc
            simp [EvalResult.remFuel, EvalResult.remBytes] at hb1; omega
    · -- 4. `evalFoldNat`
      intro b ctx env av iv step cnt idx acc
      unfold evalFoldNat
      by_cases hIdx : idx ≥ cnt
      · simp [hIdx, EvalResult.remFuel, EvalResult.remBytes]
      · simp only [hIdx, ↓reduceIte]
        cases n with
        | zero => simp [EvalResult.remFuel, EvalResult.remBytes]
        | succ cf =>
          dsimp only
          cases h1 : eval cf b ctx (envBind (envBind env av acc) iv (.nat idx)) step with
          | err k rf rb =>
            have hb1 := (ih cf (by omega)).1 b ctx (envBind (envBind env av acc) iv (.nat idx)) step
            rw [h1] at hb1; simp [EvalResult.remFuel, EvalResult.remBytes] at hb1 ⊢; omega
          | ok nextAcc rf1 rb1 =>
            have hb1 := (ih cf (by omega)).1 b ctx (envBind (envBind env av acc) iv (.nat idx)) step
            rw [h1] at hb1; dsimp only
            have hb2 := (ih (min rf1 cf) (by omega)).2.2.2 rb1 ctx env av iv step cnt (idx + 1) nextAcc
            simp [EvalResult.remFuel, EvalResult.remBytes] at hb1; omega

theorem eval_resource_bounds (fuel byteBudget : Nat) (ctx : HostCtx) (env : Val) (e : Expr) :
    (eval fuel byteBudget ctx env e).remFuel ≤ fuel ∧
    (eval fuel byteBudget ctx env e).remBytes ≤ byteBudget :=
  (eval_all_bounds fuel).1 byteBudget ctx env e

/-- Fuel & Byte-Budget Monotonicity Theorem:
    Any successful evaluation `.ok v rf rb` under `(fuel, byteBudget)` evaluates to the
    EXACT same `Val` `v` under any larger `(fuel + df, byteBudget + db)`, leaving
    `(rf + df, rb + db)` unused resources — including across nested `runCode` sandboxes! -/
theorem eval_all_mono_ok :
    ∀ fuel : Nat,
      (∀ b ctx env e v rf rb df db,
        eval fuel b ctx env e = .ok v rf rb →
        eval (fuel + df) (b + db) ctx env e = .ok v (rf + df) (rb + db)) ∧
      (∀ b ctx env es rf rb vs df db,
        evalArgs fuel b ctx env es = (.ok .nil rf rb, vs) →
        evalArgs (fuel + df) (b + db) ctx env es = (.ok .nil (rf + df) (rb + db), vs)) ∧
      (∀ b ctx env av ev step xs acc v rf rb df db,
        evalFoldList fuel b ctx env av ev step xs acc = .ok v rf rb →
        evalFoldList (fuel + df) (b + db) ctx env av ev step xs acc = .ok v (rf + df) (rb + db)) ∧
      (∀ b ctx env av iv step cnt idx acc v rf rb df db,
        evalFoldNat fuel b ctx env av iv step cnt idx acc = .ok v rf rb →
        evalFoldNat (fuel + df) (b + db) ctx env av iv step cnt idx acc = .ok v (rf + df) (rb + db)) := by
  intro fuel
  induction fuel using Nat.strongRecOn with
  | ind n ih =>
    refine ⟨?_, ?_, ?_, ?_⟩
    · -- 1. `eval`
      intro b ctx env e v rf rb df db hOk
      cases n with
      | zero => simp [eval] at hOk
      | succ f =>
        have hSucc : f + 1 + df = (f + df) + 1 := by omega
        rw [hSucc]
        cases e with
        | lit p =>
          simp only [eval] at hOk ⊢
          cases hcb : chargeBytes b p.toVal.byteSize with
          | none => rw [hcb] at hOk; contradiction
          | some rb1 =>
            rw [hcb] at hOk; injection hOk with hv hrf hrb
            rw [chargeBytes_add hcb]; subst hv hrf hrb; rfl
        | var name =>
          simp only [eval] at hOk ⊢
          cases hlk : envLookup env name with
          | none => rw [hlk] at hOk; contradiction
          | some v1 =>
            rw [hlk] at hOk; injection hOk with hv hrf hrb
            subst hv hrf hrb; rfl
        | letBind name ve be =>
          simp only [eval] at hOk ⊢
          cases h1 : eval f b ctx env ve with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok v1 rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds f).1 b ctx env ve).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih f (by omega)).1 b ctx env ve v1 rf1 rb1 df db h1]; dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ f + df)]
            exact (ih rf1 (by omega)).1 rb1 ctx (envBind env name v1) be v rf rb df db hOk
        | ifBranch ce te ee =>
          simp only [eval] at hOk ⊢
          cases h1 : eval f b ctx env ce with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok cv rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds f).1 b ctx env ce).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih f (by omega)).1 b ctx env ce cv rf1 rb1 df db h1]; dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ f + df)]
            cases hcv : cv.isTruthy
            · simp only [hcv, Bool.false_eq_true, ↓reduceIte] at hOk ⊢
              exact (ih rf1 (by omega)).1 rb1 ctx env ee v rf rb df db hOk
            · simp only [hcv, ↓reduceIte] at hOk ⊢
              exact (ih rf1 (by omega)).1 rb1 ctx env te v rf rb df db hOk
        | typeOf sub =>
          simp only [eval] at hOk ⊢
          cases h1 : eval f b ctx env sub with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vs rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds f).1 b ctx env sub).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih f (by omega)).1 b ctx env sub vs rf1 rb1 df db h1]; dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ f + df)]
            cases hcb : chargeBytes rb1 (Val.sym vs.typeTag).byteSize with
            | none => rw [hcb] at hOk; contradiction
            | some rb2 =>
              rw [hcb] at hOk; injection hOk with hv hrf hrb
              rw [chargeBytes_add hcb]; subst hv hrf hrb; rfl
        | eq ae be =>
          simp only [eval] at hOk ⊢
          cases h1 : eval f b ctx env ae with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok va rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds f).1 b ctx env ae).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih f (by omega)).1 b ctx env ae va rf1 rb1 df db h1]; dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ f + df)]
            cases h2 : eval rf1 rb1 ctx env be with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vb rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              have hb2 := ((eval_all_bounds rf1).1 rb1 ctx env be).1
              rw [h2] at hb2; simp [EvalResult.remFuel] at hb2
              rw [(ih rf1 (by omega)).1 rb1 ctx env be vb rf2 rb2 df db h2]; dsimp only
              rw [min_eq_left_of_le hb2] at hOk
              rw [min_eq_left_of_le (by omega : rf2 + df ≤ rf1 + df)]
              cases hcb : chargeBytes rb2 1 with
              | none => rw [hcb] at hOk; contradiction
              | some rb3 =>
                rw [hcb] at hOk; injection hOk with hv hrf hrb
                rw [chargeBytes_add hcb]; subst hv hrf hrb; rfl
        | natOp op ae be =>
          simp only [eval] at hOk ⊢
          cases h1 : eval f b ctx env ae with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok va rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds f).1 b ctx env ae).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih f (by omega)).1 b ctx env ae va rf1 rb1 df db h1]; dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ f + df)]
            cases h2 : eval rf1 rb1 ctx env be with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vb rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              have hb2 := ((eval_all_bounds rf1).1 rb1 ctx env be).1
              rw [h2] at hb2; simp [EvalResult.remFuel] at hb2
              rw [(ih rf1 (by omega)).1 rb1 ctx env be vb rf2 rb2 df db h2]; dsimp only
              rw [min_eq_left_of_le hb2] at hOk
              rw [min_eq_left_of_le (by omega : rf2 + df ≤ rf1 + df)]
              cases va <;> cases vb <;> try contradiction
              rename_i na nb; dsimp only at hOk ⊢
              cases hcb : chargeBytes rb2 (evalNatOp op na nb).byteSize with
              | none => rw [hcb] at hOk; contradiction
              | some rb3 =>
                rw [hcb] at hOk; injection hOk with hv hrf hrb
                rw [chargeBytes_add hcb]; subst hv hrf hrb; rfl
        | cons he te =>
          simp only [eval] at hOk ⊢
          cases h1 : eval f b ctx env he with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vh rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds f).1 b ctx env he).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih f (by omega)).1 b ctx env he vh rf1 rb1 df db h1]; dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ f + df)]
            cases h2 : eval rf1 rb1 ctx env te with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vt rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              have hb2 := ((eval_all_bounds rf1).1 rb1 ctx env te).1
              rw [h2] at hb2; simp [EvalResult.remFuel] at hb2
              rw [(ih rf1 (by omega)).1 rb1 ctx env te vt rf2 rb2 df db h2]; dsimp only
              rw [min_eq_left_of_le hb2] at hOk
              rw [min_eq_left_of_le (by omega : rf2 + df ≤ rf1 + df)]
              cases vt <;> try contradiction
              rename_i xs; dsimp only at hOk ⊢
              cases hcb : chargeBytes rb2 (4 + vh.byteSize) with
              | none => rw [hcb] at hOk; contradiction
              | some rb3 =>
                rw [hcb] at hOk; injection hOk with hv hrf hrb
                rw [chargeBytes_add hcb]; subst hv hrf hrb; rfl
        | uncons xse nilBr hv tv consBr =>
          simp only [eval] at hOk ⊢
          cases h1 : eval f b ctx env xse with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vxs rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds f).1 b ctx env xse).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih f (by omega)).1 b ctx env xse vxs rf1 rb1 df db h1]; dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ f + df)]
            cases vxs <;> try contradiction
            rename_i xs
            cases xs with
            | nil => exact (ih rf1 (by omega)).1 rb1 ctx env nilBr v rf rb df db hOk
            | cons h t =>
              exact (ih rf1 (by omega)).1 rb1 ctx
                (envBind (envBind env tv (.list t)) hv h) consBr v rf rb df db hOk
        | mapGet me ke de =>
          simp only [eval] at hOk ⊢
          cases h1 : eval f b ctx env me with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vm rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds f).1 b ctx env me).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih f (by omega)).1 b ctx env me vm rf1 rb1 df db h1]; dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ f + df)]
            cases h2 : eval rf1 rb1 ctx env ke with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vk rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              have hb2 := ((eval_all_bounds rf1).1 rb1 ctx env ke).1
              rw [h2] at hb2; simp [EvalResult.remFuel] at hb2
              rw [(ih rf1 (by omega)).1 rb1 ctx env ke vk rf2 rb2 df db h2]; dsimp only
              rw [min_eq_left_of_le hb2] at hOk
              rw [min_eq_left_of_le (by omega : rf2 + df ≤ rf1 + df)]
              cases h3 : eval rf2 rb2 ctx env de with
              | err _ _ _ => rw [h3] at hOk; contradiction
              | ok vd rf3 rb3 =>
                rw [h3] at hOk; dsimp only at hOk
                have hb3 := ((eval_all_bounds rf2).1 rb2 ctx env de).1
                rw [h3] at hb3; simp [EvalResult.remFuel] at hb3
                rw [(ih rf2 (by omega)).1 rb2 ctx env de vd rf3 rb3 df db h3]; dsimp only
                rw [min_eq_left_of_le hb3] at hOk
                rw [min_eq_left_of_le (by omega : rf3 + df ≤ rf2 + df)]
                cases vm <;> (injection hOk with hv hrf hrb; subst hv hrf hrb; rfl)
        | mapPut me ke ve =>
          simp only [eval] at hOk ⊢
          cases h1 : eval f b ctx env me with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vm rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds f).1 b ctx env me).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih f (by omega)).1 b ctx env me vm rf1 rb1 df db h1]; dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ f + df)]
            cases h2 : eval rf1 rb1 ctx env ke with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vk rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              have hb2 := ((eval_all_bounds rf1).1 rb1 ctx env ke).1
              rw [h2] at hb2; simp [EvalResult.remFuel] at hb2
              rw [(ih rf1 (by omega)).1 rb1 ctx env ke vk rf2 rb2 df db h2]; dsimp only
              rw [min_eq_left_of_le hb2] at hOk
              rw [min_eq_left_of_le (by omega : rf2 + df ≤ rf1 + df)]
              cases h3 : eval rf2 rb2 ctx env ve with
              | err _ _ _ => rw [h3] at hOk; contradiction
              | ok vv rf3 rb3 =>
                rw [h3] at hOk; dsimp only at hOk
                have hb3 := ((eval_all_bounds rf2).1 rb2 ctx env ve).1
                rw [h3] at hb3; simp [EvalResult.remFuel] at hb3
                rw [(ih rf2 (by omega)).1 rb2 ctx env ve vv rf3 rb3 df db h3]; dsimp only
                rw [min_eq_left_of_le hb3] at hOk
                rw [min_eq_left_of_le (by omega : rf3 + df ≤ rf2 + df)]
                cases vm <;> try contradiction
                rename_i kvs; dsimp only at hOk ⊢
                cases hcb : chargeBytes rb3 (8 + vk.byteSize + vv.byteSize) with
                | none => rw [hcb] at hOk; contradiction
                | some rb4 =>
                  rw [hcb] at hOk; injection hOk with hv hrf hrb
                  rw [chargeBytes_add hcb]; subst hv hrf hrb; rfl
        | mapKeys me =>
          simp only [eval] at hOk ⊢
          cases h1 : eval f b ctx env me with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vm rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds f).1 b ctx env me).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih f (by omega)).1 b ctx env me vm rf1 rb1 df db h1]; dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ f + df)]
            cases vm <;> try (injection hOk with hv hrf hrb; subst hv hrf hrb; rfl)
            rename_i kvs; dsimp only at hOk ⊢
            cases hcb : chargeBytes rb1 (Val.list (Val.mapKeysOf kvs)).byteSize with
            | none => rw [hcb] at hOk; contradiction
            | some rb2 =>
              rw [hcb] at hOk; injection hOk with hv hrf hrb
              rw [chargeBytes_add hcb]; subst hv hrf hrb; rfl
        | foldList xse inite av ev stepe =>
          simp only [eval] at hOk ⊢
          cases h1 : eval f b ctx env xse with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vxs rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds f).1 b ctx env xse).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih f (by omega)).1 b ctx env xse vxs rf1 rb1 df db h1]; dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ f + df)]
            cases h2 : eval rf1 rb1 ctx env inite with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vinit rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              have hb2 := ((eval_all_bounds rf1).1 rb1 ctx env inite).1
              rw [h2] at hb2; simp [EvalResult.remFuel] at hb2
              rw [(ih rf1 (by omega)).1 rb1 ctx env inite vinit rf2 rb2 df db h2]; dsimp only
              rw [min_eq_left_of_le hb2] at hOk
              rw [min_eq_left_of_le (by omega : rf2 + df ≤ rf1 + df)]
              cases vxs <;> try contradiction
              rename_i xs
              exact (ih rf2 (by omega)).2.2.1 rb2 ctx env av ev stepe xs vinit v rf rb df db hOk
        | foldNat cnte inite av iv stepe =>
          simp only [eval] at hOk ⊢
          cases h1 : eval f b ctx env cnte with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vcnt rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds f).1 b ctx env cnte).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih f (by omega)).1 b ctx env cnte vcnt rf1 rb1 df db h1]; dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ f + df)]
            cases h2 : eval rf1 rb1 ctx env inite with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vinit rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              have hb2 := ((eval_all_bounds rf1).1 rb1 ctx env inite).1
              rw [h2] at hb2; simp [EvalResult.remFuel] at hb2
              rw [(ih rf1 (by omega)).1 rb1 ctx env inite vinit rf2 rb2 df db h2]; dsimp only
              rw [min_eq_left_of_le hb2] at hOk
              rw [min_eq_left_of_le (by omega : rf2 + df ≤ rf1 + df)]
              cases vcnt <;> try contradiction
              rename_i cnt
              exact (ih rf2 (by omega)).2.2.2 rb2 ctx env av iv stepe cnt 0 vinit v rf rb df db hOk
        | runCode fce bce ce ee =>
          simp only [eval] at hOk ⊢
          cases h1 : eval f b ctx env fce with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vfCap rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds f).1 b ctx env fce).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih f (by omega)).1 b ctx env fce vfCap rf1 rb1 df db h1]; dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ f + df)]
            cases h2 : eval rf1 rb1 ctx env bce with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vbCap rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              have hb2 := ((eval_all_bounds rf1).1 rb1 ctx env bce).1
              rw [h2] at hb2; simp [EvalResult.remFuel] at hb2
              rw [(ih rf1 (by omega)).1 rb1 ctx env bce vbCap rf2 rb2 df db h2]; dsimp only
              rw [min_eq_left_of_le hb2] at hOk
              rw [min_eq_left_of_le (by omega : rf2 + df ≤ rf1 + df)]
              cases h3 : eval rf2 rb2 ctx env ce with
              | err _ _ _ => rw [h3] at hOk; contradiction
              | ok vCode rf3 rb3 =>
                rw [h3] at hOk; dsimp only at hOk
                have hb3 := ((eval_all_bounds rf2).1 rb2 ctx env ce).1
                rw [h3] at hb3; simp [EvalResult.remFuel] at hb3
                rw [(ih rf2 (by omega)).1 rb2 ctx env ce vCode rf3 rb3 df db h3]; dsimp only
                rw [min_eq_left_of_le hb3] at hOk
                rw [min_eq_left_of_le (by omega : rf3 + df ≤ rf2 + df)]
                cases h4 : eval rf3 rb3 ctx env ee with
                | err _ _ _ => rw [h4] at hOk; contradiction
                | ok vSubEnv rf4 rb4 =>
                  rw [h4] at hOk; dsimp only at hOk
                  have hb4 := ((eval_all_bounds rf3).1 rb3 ctx env ee).1
                  rw [h4] at hb4; simp [EvalResult.remFuel] at hb4
                  rw [(ih rf3 (by omega)).1 rb3 ctx env ee vSubEnv rf4 rb4 df db h4]; dsimp only
                  rw [min_eq_left_of_le hb4] at hOk
                  rw [min_eq_left_of_le (by omega : rf4 + df ≤ rf3 + df)]
                  cases vfCap <;> cases vbCap <;> try contradiction
                  rename_i capF capB; dsimp only at hOk ⊢
                  by_cases hCap : capF ≤ rf4
                  · simp only [hCap, ↓reduceDIte] at hOk
                    have hCap2 : capF ≤ rf4 + df := by omega
                    simp only [hCap2, ↓reduceDIte]
                    cases hcb : chargeBytes rb4 (capB + 16) with
                    | none => rw [hcb] at hOk; contradiction
                    | some remPB =>
                      rw [hcb] at hOk; dsimp only at hOk
                      rw [chargeBytes_add hcb]; dsimp only
                      cases hDec : decodeExpr vCode with
                      | none =>
                        rw [hDec] at hOk; dsimp only at hOk ⊢
                        injection hOk with hv hrf hrb; subst hv
                        congr 1 <;> omega
                      | some childAst =>
                        rw [hDec] at hOk; dsimp only at hOk ⊢
                        cases hCh : eval capF capB ctx vSubEnv childAst with
                        | ok cv crf crb =>
                          rw [hCh] at hOk; dsimp only at hOk ⊢
                          injection hOk with hv hrf hrb; subst hv
                          congr 1 <;> omega
                        | err ck crf crb =>
                          rw [hCh] at hOk; dsimp only at hOk ⊢
                          injection hOk with hv hrf hrb; subst hv
                          congr 1 <;> omega
                  · simp only [hCap, ↓reduceDIte] at hOk; contradiction
        | primCall op argExprs =>
          simp only [eval] at hOk ⊢
          cases h1 : evalArgs f b ctx env argExprs with
          | mk r1 argVals =>
            rw [h1] at hOk
            cases r1 with
            | err _ _ _ => contradiction
            | ok u1 rf1 rb1 =>
              dsimp only at hOk
              have hb1 := ((eval_all_bounds f).2.1 b ctx env argExprs).1
              rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
              have hUnit := evalArgs_fst_ok_nil argExprs f b ctx env u1 rf1 rb1 argVals h1
              subst hUnit
              rw [(ih f (by omega)).2.1 b ctx env argExprs rf1 rb1 argVals df db h1]; dsimp only
              rw [min_eq_left_of_le hb1] at hOk
              rw [min_eq_left_of_le (by omega : rf1 + df ≤ f + df)]
              cases hex : execPrim ctx op argVals with
              | error _ => rw [hex] at hOk; contradiction
              | ok res =>
                rw [hex] at hOk; dsimp only at hOk ⊢
                cases hcb : chargeBytes rb1 res.byteSize with
                | none => rw [hcb] at hOk; contradiction
                | some rb2 =>
                  rw [hcb] at hOk; injection hOk with hv hrf hrb
                  rw [chargeBytes_add hcb]; subst hv hrf hrb; rfl
    · -- 2. `evalArgs`
      intro b ctx env es rf rb vs df db hOk
      cases es with
      | nil =>
        simp [evalArgs] at hOk ⊢
        rcases hOk with ⟨⟨hrf, hrb⟩, hvs⟩
        subst hrf hrb hvs; simp
      | cons a rest =>
        cases n with
        | zero => simp [evalArgs] at hOk
        | succ cf =>
          have hSucc : cf + 1 + df = (cf + df) + 1 := by omega
          rw [hSucc]
          simp only [evalArgs] at hOk ⊢
          cases h1 : eval cf b ctx env a with
          | err _ _ _ => rw [h1] at hOk; simp at hOk
          | ok va rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds cf).1 b ctx env a).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih cf (by omega)).1 b ctx env a va rf1 rb1 df db h1]; dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ cf + df)]
            cases h2 : evalArgs rf1 rb1 ctx env rest with
            | mk r2 vs2 =>
              rw [h2] at hOk
              cases r2 with
              | err _ _ _ => simp at hOk
              | ok u2 rf2 rb2 =>
                dsimp only at hOk
                have hb2 := ((eval_all_bounds rf1).2.1 rb1 ctx env rest).1
                rw [h2] at hb2; simp [EvalResult.remFuel] at hb2
                have hUnit := evalArgs_fst_ok_nil rest rf1 rb1 ctx env u2 rf2 rb2 vs2 h2
                subst hUnit
                rw [(ih rf1 (by omega)).2.1 rb1 ctx env rest rf2 rb2 vs2 df db h2]; dsimp only
                rw [min_eq_left_of_le hb2] at hOk
                rw [min_eq_left_of_le (by omega : rf2 + df ≤ rf1 + df)]
                simp at hOk ⊢
                rcases hOk with ⟨⟨hrf, hrb⟩, hvs⟩
                subst hrf hrb hvs; simp
    · -- 3. `evalFoldList`
      intro b ctx env av ev step xs acc v rf rb df db hOk
      cases xs with
      | nil =>
        simp [evalFoldList] at hOk ⊢
        rcases hOk with ⟨hv, hrf, hrb⟩; subst hv hrf hrb; simp
      | cons x rest =>
        cases n with
        | zero => simp [evalFoldList] at hOk
        | succ cf =>
          have hSucc : cf + 1 + df = (cf + df) + 1 := by omega
          rw [hSucc]
          simp only [evalFoldList] at hOk ⊢
          cases h1 : eval cf b ctx (envBind (envBind env av acc) ev x) step with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok nextAcc rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds cf).1 b ctx (envBind (envBind env av acc) ev x) step).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih cf (by omega)).1 b ctx (envBind (envBind env av acc) ev x) step nextAcc rf1 rb1 df db h1]
            dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ cf + df)]
            exact (ih rf1 (by omega)).2.2.1 rb1 ctx env av ev step rest nextAcc v rf rb df db hOk
    · -- 4. `evalFoldNat`
      intro b ctx env av iv step cnt idx acc v rf rb df db hOk
      unfold evalFoldNat at hOk ⊢
      by_cases hIdx : idx ≥ cnt
      · simp [hIdx] at hOk ⊢
        rcases hOk with ⟨hv, hrf, hrb⟩; subst hv hrf hrb; simp
      · simp only [hIdx, ↓reduceIte] at hOk ⊢
        cases n with
        | zero => simp at hOk
        | succ cf =>
          have hSucc : cf + 1 + df = (cf + df) + 1 := by omega
          rw [hSucc]; dsimp only at hOk ⊢
          cases h1 : eval cf b ctx (envBind (envBind env av acc) iv (.nat idx)) step with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok nextAcc rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hb1 := ((eval_all_bounds cf).1 b ctx (envBind (envBind env av acc) iv (.nat idx)) step).1
            rw [h1] at hb1; simp [EvalResult.remFuel] at hb1
            rw [(ih cf (by omega)).1 b ctx (envBind (envBind env av acc) iv (.nat idx)) step nextAcc rf1 rb1 df db h1]
            dsimp only
            rw [min_eq_left_of_le hb1] at hOk
            rw [min_eq_left_of_le (by omega : rf1 + df ≤ cf + df)]
            exact (ih rf1 (by omega)).2.2.2 rb1 ctx env av iv step cnt (idx + 1) nextAcc v rf rb df db hOk

theorem eval_mono_ok {f1 f2 b1 b2 : Nat} {ctx : HostCtx} {env : Val} {e : Expr}
    {v : Val} {rf1 rb1 : Nat}
    (hOk : eval f1 b1 ctx env e = .ok v rf1 rb1)
    (hFuel : f1 ≤ f2) (hBytes : b1 ≤ b2) :
    eval f2 b2 ctx env e = .ok v (rf1 + (f2 - f1)) (rb1 + (b2 - b1)) := by
  have hf : f1 + (f2 - f1) = f2 := by omega
  have hb : b1 + (b2 - b1) = b2 := by omega
  have hRes := (eval_all_mono_ok f1).1 b1 ctx env e v rf1 rb1 (f2 - f1) (b2 - b1) hOk
  rwa [hf, hb] at hRes

/-! ### Universal Line-4 Read-Slice Non-Interference over `TreeEval` -/

/-- Two host contexts are observationally equivalent to `caller` iff they expose the same
    active primitive manifest, crypto hooks, and projected `readClearedPart` slices —
    even if their raw `worldParts` differ arbitrarily on hidden parts, revoked parts,
    or pre-grant fact rows (`factSeq < grantFrom`)! -/
structure CtxReadEquiv (ctx1 ctx2 : HostCtx) : Prop where
  samePrims : ctx1.activePrims = ctx2.activePrims
  sameSlice : ∀ lane part, ctx1.readClearedPart lane part = ctx2.readClearedPart lane part
  sameHash  : ctx1.hashFn = ctx2.hashFn
  sameSig   : ctx1.verifySigFn = ctx2.verifySigFn
  sameOpKey : ctx1.operatorKey = ctx2.operatorKey

theorem execPrim_ctxReadEquiv {ctx1 ctx2 : HostCtx} (hEq : CtxReadEquiv ctx1 ctx2)
    (op : PrimOp) (args : List Val) :
    execPrim ctx1 op args = execPrim ctx2 op args := by
  rcases hEq with ⟨hp, hs, hh, hsig, hop⟩
  have hRead : ctx1.readClearedPart = ctx2.readClearedPart :=
    funext fun l => funext fun p => hs l p
  unfold execPrim HostCtx.digestVal
  simp only [hp, hh, hsig, hop, hRead]

/-- Universal Line-4 Read-Slice Non-Interference (§2.1 Line 4, §2.2 #6):
    NO `Expr` program (even arbitrarily hostile `:base` or tool code!) can detect any difference
    in hidden parts, revoked parts (`A4`), or pre-grant facts (`A4-bis`) outside `readClearedPart`. -/
theorem eval_all_noninterference {ctx1 ctx2 : HostCtx} (hEq : CtxReadEquiv ctx1 ctx2) :
    ∀ fuel : Nat,
      (∀ b env e, eval fuel b ctx1 env e = eval fuel b ctx2 env e) ∧
      (∀ b env es, evalArgs fuel b ctx1 env es = evalArgs fuel b ctx2 env es) ∧
      (∀ b env av ev step xs acc,
        evalFoldList fuel b ctx1 env av ev step xs acc =
        evalFoldList fuel b ctx2 env av ev step xs acc) ∧
      (∀ b env av iv step cnt idx acc,
        evalFoldNat fuel b ctx1 env av iv step cnt idx acc =
        evalFoldNat fuel b ctx2 env av iv step cnt idx acc) := by
  intro fuel
  induction fuel using Nat.strongRecOn with
  | ind n ih =>
    refine ⟨?_, ?_, ?_, ?_⟩
    · intro b env e
      cases n with
      | zero => simp [eval]
      | succ f =>
        cases e with
        | lit _ => simp [eval]
        | var _ => simp [eval]
        | letBind name ve be =>
          simp only [eval, (ih f (by omega)).1 b env ve]
          cases eval f b ctx2 env ve with
          | err _ _ _ => rfl
          | ok v1 rf1 rb1 => exact (ih (min rf1 f) (by omega)).1 rb1 (envBind env name v1) be
        | ifBranch ce te ee =>
          simp only [eval, (ih f (by omega)).1 b env ce]
          cases eval f b ctx2 env ce with
          | err _ _ _ => rfl
          | ok cv rf1 rb1 =>
            dsimp only
            cases hcv : cv.isTruthy
            · simp only [Bool.false_eq_true, ↓reduceIte]
              exact (ih (min rf1 f) (by omega)).1 rb1 env ee
            · simp only [↓reduceIte]
              exact (ih (min rf1 f) (by omega)).1 rb1 env te
        | typeOf sub =>
          simp only [eval, (ih f (by omega)).1 b env sub]
        | eq ae be =>
          simp only [eval, (ih f (by omega)).1 b env ae]
          cases eval f b ctx2 env ae with
          | err _ _ _ => rfl
          | ok va rf1 rb1 =>
            dsimp only
            rw [(ih (min rf1 f) (by omega)).1 rb1 env be]
        | natOp op ae be =>
          simp only [eval, (ih f (by omega)).1 b env ae]
          cases eval f b ctx2 env ae with
          | err _ _ _ => rfl
          | ok va rf1 rb1 =>
            dsimp only
            rw [(ih (min rf1 f) (by omega)).1 rb1 env be]
        | cons he te =>
          simp only [eval, (ih f (by omega)).1 b env he]
          cases eval f b ctx2 env he with
          | err _ _ _ => rfl
          | ok vh rf1 rb1 =>
            dsimp only
            rw [(ih (min rf1 f) (by omega)).1 rb1 env te]
        | uncons xse nilBr hv tv consBr =>
          simp only [eval, (ih f (by omega)).1 b env xse]
          cases eval f b ctx2 env xse with
          | err _ _ _ => rfl
          | ok vxs rf1 rb1 =>
            dsimp only
            cases vxs with
            | list xs =>
              cases xs with
              | nil => exact (ih (min rf1 f) (by omega)).1 rb1 env nilBr
              | cons h t =>
                exact (ih (min rf1 f) (by omega)).1 rb1
                  (envBind (envBind env tv (.list t)) hv h) consBr
            | _ => rfl
        | mapGet me ke de =>
          simp only [eval, (ih f (by omega)).1 b env me]
          cases eval f b ctx2 env me with
          | err _ _ _ => rfl
          | ok vm rf1 rb1 =>
            dsimp only
            rw [(ih (min rf1 f) (by omega)).1 rb1 env ke]
            cases eval (min rf1 f) rb1 ctx2 env ke with
            | err _ _ _ => rfl
            | ok vk rf2 rb2 =>
              dsimp only
              rw [(ih (min rf2 (min rf1 f)) (by omega)).1 rb2 env de]
        | mapPut me ke ve =>
          simp only [eval, (ih f (by omega)).1 b env me]
          cases eval f b ctx2 env me with
          | err _ _ _ => rfl
          | ok vm rf1 rb1 =>
            dsimp only
            rw [(ih (min rf1 f) (by omega)).1 rb1 env ke]
            cases eval (min rf1 f) rb1 ctx2 env ke with
            | err _ _ _ => rfl
            | ok vk rf2 rb2 =>
              dsimp only
              rw [(ih (min rf2 (min rf1 f)) (by omega)).1 rb2 env ve]
        | mapKeys me =>
          simp only [eval, (ih f (by omega)).1 b env me]
        | foldList xse inite av ev stepe =>
          simp only [eval, (ih f (by omega)).1 b env xse]
          cases eval f b ctx2 env xse with
          | err _ _ _ => rfl
          | ok vxs rf1 rb1 =>
            dsimp only
            rw [(ih (min rf1 f) (by omega)).1 rb1 env inite]
            cases eval (min rf1 f) rb1 ctx2 env inite with
            | err _ _ _ => rfl
            | ok vinit rf2 rb2 =>
              dsimp only
              cases vxs with
              | list xs =>
                exact (ih (min rf2 (min rf1 f)) (by omega)).2.2.1 rb2 env av ev stepe xs vinit
              | _ => rfl
        | foldNat cnte inite av iv stepe =>
          simp only [eval, (ih f (by omega)).1 b env cnte]
          cases eval f b ctx2 env cnte with
          | err _ _ _ => rfl
          | ok vcnt rf1 rb1 =>
            dsimp only
            rw [(ih (min rf1 f) (by omega)).1 rb1 env inite]
            cases eval (min rf1 f) rb1 ctx2 env inite with
            | err _ _ _ => rfl
            | ok vinit rf2 rb2 =>
              dsimp only
              cases vcnt with
              | nat cnt =>
                exact (ih (min rf2 (min rf1 f)) (by omega)).2.2.2 rb2 env av iv stepe cnt 0 vinit
              | _ => rfl
        | runCode fce bce ce ee =>
          simp only [eval, (ih f (by omega)).1 b env fce]
          cases eval f b ctx2 env fce with
          | err _ _ _ => rfl
          | ok vfCap rf1 rb1 =>
            dsimp only
            rw [(ih (min rf1 f) (by omega)).1 rb1 env bce]
            cases eval (min rf1 f) rb1 ctx2 env bce with
            | err _ _ _ => rfl
            | ok vbCap rf2 rb2 =>
              dsimp only
              rw [(ih (min rf2 (min rf1 f)) (by omega)).1 rb2 env ce]
              cases eval (min rf2 (min rf1 f)) rb2 ctx2 env ce with
              | err _ _ _ => rfl
              | ok vCode rf3 rb3 =>
                dsimp only
                rw [(ih (min rf3 (min rf2 (min rf1 f))) (by omega)).1 rb3 env ee]
                cases eval (min rf3 (min rf2 (min rf1 f))) rb3 ctx2 env ee with
                | err _ _ _ => rfl
                | ok vSubEnv rf4 rb4 =>
                  dsimp only
                  cases vfCap with
                  | nat capF =>
                    cases vbCap with
                    | nat capB =>
                      dsimp only
                      by_cases hCap : capF ≤ min rf4 (min rf3 (min rf2 (min rf1 f)))
                      · simp only [hCap, ↓reduceDIte]
                        cases chargeBytes rb4 (capB + 16) with
                        | none => rfl
                        | some remPB =>
                          dsimp only
                          cases decodeExpr vCode with
                          | none => rfl
                          | some childAst =>
                            dsimp only
                            rw [(ih capF (by omega)).1 capB vSubEnv childAst]
                      · simp only [hCap, ↓reduceDIte]
                    | _ => rfl
                  | _ => rfl
        | primCall op argExprs =>
          simp only [eval, (ih f (by omega)).2.1 b env argExprs]
          cases evalArgs f b ctx2 env argExprs with
          | mk r1 argVals =>
            cases r1 with
            | err _ _ _ => rfl
            | ok _ rf1 rb1 =>
              dsimp only
              rw [execPrim_ctxReadEquiv hEq op argVals]
    · intro b env es
      cases es with
      | nil => simp [evalArgs]
      | cons a rest =>
        cases n with
        | zero => simp [evalArgs]
        | succ cf =>
          simp only [evalArgs, (ih cf (by omega)).1 b env a]
          cases eval cf b ctx2 env a with
          | err _ _ _ => rfl
          | ok va rf1 rb1 =>
            dsimp only
            rw [(ih (min rf1 cf) (by omega)).2.1 rb1 env rest]
    · intro b env av ev step xs acc
      cases xs with
      | nil => simp [evalFoldList]
      | cons x rest =>
        cases n with
        | zero => simp [evalFoldList]
        | succ cf =>
          simp only [evalFoldList, (ih cf (by omega)).1 b (envBind (envBind env av acc) ev x) step]
          cases eval cf b ctx2 (envBind (envBind env av acc) ev x) step with
          | err _ _ _ => rfl
          | ok nextAcc rf1 rb1 =>
            dsimp only
            exact (ih (min rf1 cf) (by omega)).2.2.1 rb1 env av ev step rest nextAcc
    · intro b env av iv step cnt idx acc
      unfold evalFoldNat
      by_cases hIdx : idx ≥ cnt
      · simp [hIdx]
      · simp only [hIdx, ↓reduceIte]
        cases n with
        | zero => rfl
        | succ cf =>
          dsimp only
          rw [(ih cf (by omega)).1 b (envBind (envBind env av acc) iv (.nat idx)) step]
          cases eval cf b ctx2 (envBind (envBind env av acc) iv (.nat idx)) step with
          | err _ _ _ => rfl
          | ok nextAcc rf1 rb1 =>
            dsimp only
            exact (ih (min rf1 cf) (by omega)).2.2.2 rb1 env av iv step cnt (idx + 1) nextAcc

theorem eval_read_slice_noninterference {ctx1 ctx2 : HostCtx} (hEq : CtxReadEquiv ctx1 ctx2)
    (fuel byteBudget : Nat) (env : Val) (e : Expr) :
    eval fuel byteBudget ctx1 env e = eval fuel byteBudget ctx2 env e :=
  (eval_all_noninterference hEq fuel).1 byteBudget env e

/-! ### Universal Capability-Voucher Unforgeability & `A5` Narrowing Invariant -/

/-- Every `CapVoucher` inside `v` either already belongs to `pool` or is a valid
    `A5`-narrowed attenuation (`vc.narrowedFrom root = true`) of some `root ∈ pool`. -/
def VoucherOriginSafe (pool : List CapVoucher) (v : Val) : Prop :=
  ∀ vc ∈ Val.vouchersOf v, ∃ root ∈ pool, vc = root ∨ vc.narrowedFrom root = true

theorem voucherOriginSafe_nil (pool : List CapVoucher) : VoucherOriginSafe pool .nil := by
  intro vc h; simp [Val.vouchersOf] at h

theorem voucherOriginSafe_noVouchers (pool : List CapVoucher) {v : Val}
    (hEmpty : Val.vouchersOf v = []) : VoucherOriginSafe pool v := by
  intro vc h; rw [hEmpty] at h; contradiction

theorem voucherOriginSafe_pureVal (pool : List CapVoucher) (p : PureVal) :
    VoucherOriginSafe pool p.toVal :=
  voucherOriginSafe_noVouchers pool (Val.pureVal_vouchersOf_nil p)

theorem voucherOriginSafe_envLookup {pool : List CapVoucher} {env : Val} {name : String} {v : Val}
    (hEnv : VoucherOriginSafe pool env) (hLk : envLookup env name = some v) :
    VoucherOriginSafe pool v := by
  cases env <;> simp [envLookup] at hLk
  rename_i kvs
  unfold VoucherOriginSafe at hEnv ⊢
  simp only [Val.vouchersOf] at hEnv
  induction kvs with
  | nil => simp [Val.mapLookup] at hLk
  | cons kv rest ih =>
    rcases kv with ⟨k, val⟩
    simp only [Val.mapLookup] at hLk
    by_cases hEq : Val.beq k (.str name) = true
    · simp only [hEq] at hLk
      injection hLk with hV; subst hV
      intro vc hvc
      apply hEnv vc
      simp [Val.vouchersOfPairs, hvc]
    · simp only [hEq] at hLk
      apply ih
      · intro vc hvc
        apply hEnv vc
        simp [Val.vouchersOfPairs, hvc]
      · exact hLk

theorem voucherOriginSafe_envBind {pool : List CapVoucher} {env v : Val} {name : String}
    (hEnv : VoucherOriginSafe pool env) (hV : VoucherOriginSafe pool v) :
    VoucherOriginSafe pool (envBind env name v) := by
  cases env with
  | map kvs =>
    intro vc hvc
    simp [envBind, Val.vouchersOf, Val.vouchersOfPairs] at hvc
    rcases hvc with hv | hkvs
    · exact hV vc hv
    · exact hEnv vc (by simpa [Val.vouchersOf] using hkvs)
  | _ =>
    intro vc hvc
    simp [envBind, Val.vouchersOf, Val.vouchersOfPairs] at hvc
    exact hV vc hvc

theorem voucherOriginSafe_mapLookupDefault {pool : List CapVoucher} {kvs : List (Val × Val)} {k d : Val}
    (hM : VoucherOriginSafe pool (.map kvs)) (hD : VoucherOriginSafe pool d) :
    VoucherOriginSafe pool (Val.mapLookupDefault kvs k d) := by
  unfold Val.mapLookupDefault
  induction kvs with
  | nil => simpa [Val.mapLookup] using hD
  | cons kv rest ih =>
    rcases kv with ⟨mk, mv⟩
    simp only [Val.mapLookup]
    by_cases hEq : Val.beq mk k = true
    · simp only [hEq, ↓reduceIte]
      intro vc hvc
      apply hM vc
      simp [Val.vouchersOf, Val.vouchersOfPairs, hvc]
    · simp only [hEq]
      apply ih
      intro vc hvc
      apply hM vc
      simp [Val.vouchersOf] at hvc
      simp [Val.vouchersOf, Val.vouchersOfPairs, hvc]

theorem voucherOriginSafe_mapAssoc {pool : List CapVoucher} {kvs : List (Val × Val)} {k v : Val}
    (hM : VoucherOriginSafe pool (.map kvs))
    (hK : VoucherOriginSafe pool k) (hV : VoucherOriginSafe pool v) :
    VoucherOriginSafe pool (.map (Val.mapAssoc kvs k v)) := by
  induction kvs with
  | nil =>
    intro vc hvc
    simp [Val.mapAssoc, Val.vouchersOf, Val.vouchersOfPairs] at hvc
    rcases hvc with hk | hv
    · exact hK vc hk
    · exact hV vc hv
  | cons kv rest ih =>
    rcases kv with ⟨mk, mv⟩
    unfold Val.mapAssoc
    split
    · intro vc hvc
      simp [Val.vouchersOf, Val.vouchersOfPairs] at hvc
      rcases hvc with hk | hv | hrest
      · exact hK vc hk
      · exact hV vc hv
      · apply hM vc; simp [Val.vouchersOf, Val.vouchersOfPairs, hrest]
    · have hRestSafe : VoucherOriginSafe pool (.map rest) := by
        intro vc hvc; apply hM vc
        simp [Val.vouchersOf] at hvc; simp [Val.vouchersOf, Val.vouchersOfPairs, hvc]
      have hIH := ih hRestSafe
      intro vc hvc
      simp [Val.vouchersOf, Val.vouchersOfPairs] at hvc
      rcases hvc with hmk | hmv | htail
      · apply hM vc; simp [Val.vouchersOf, Val.vouchersOfPairs, hmk]
      · apply hM vc; simp [Val.vouchersOf, Val.vouchersOfPairs, hmv]
      · exact hIH vc (by simp [Val.vouchersOf, htail])

theorem voucherOriginSafe_mapKeysOf {pool : List CapVoucher} {kvs : List (Val × Val)}
    (hM : VoucherOriginSafe pool (.map kvs)) :
    VoucherOriginSafe pool (.list (Val.mapKeysOf kvs)) := by
  induction kvs with
  | nil => exact voucherOriginSafe_noVouchers pool rfl
  | cons kv rest ih =>
    rcases kv with ⟨mk, mv⟩
    have hRestSafe : VoucherOriginSafe pool (.map rest) := by
      intro vc hvc; apply hM vc
      simp [Val.vouchersOf] at hvc; simp [Val.vouchersOf, Val.vouchersOfPairs, hvc]
    intro vc hvc
    simp [Val.mapKeysOf, Val.vouchersOf, Val.vouchersOfList] at hvc
    rcases hvc with hmk | htail
    · apply hM vc; simp [Val.vouchersOf, Val.vouchersOfPairs, hmk]
    · exact ih hRestSafe vc (by simp [Val.mapKeysOf, Val.vouchersOf, htail])

theorem voucherToInfoMap_noVouchers (vc : CapVoucher) :
    Val.vouchersOf (voucherToInfoMap vc) = [] := by
  unfold voucherToInfoMap
  have hAnc : Val.vouchersOfList (vc.ancestorLoans.map Val.nat) = [] := by
    induction vc.ancestorLoans with
    | nil => rfl
    | cons _ tl ih => simp [Val.vouchersOfList, Val.vouchersOf, ih]
  have hAncV : Val.vouchersOfList (vc.ancestorVouchers.map Val.nat) = [] := by
    induction vc.ancestorVouchers with
    | nil => rfl
    | cons _ tl ih => simp [Val.vouchersOfList, Val.vouchersOf, ih]
  cases vc.mode.maxTick <;>
    simp [Val.vouchersOf, Val.vouchersOfPairs, hAnc, hAncV]

theorem primManifest_noVouchers (ps : List String) :
    Val.vouchersOf (.list (ps.map Val.sym)) = [] := by
  simp only [Val.vouchersOf]
  induction ps with
  | nil => rfl
  | cons _ tl ih => simp [Val.vouchersOfList, Val.vouchersOf, ih]

/-- Every `HostCtx` primitive respects `VoucherOriginSafe` when `ctx`'s cleared world is in `pool`. -/
theorem execPrim_voucherSafe {pool : List CapVoucher} {ctx : HostCtx}
    (hCtx : ∀ lane part, VoucherOriginSafe pool (ctx.readClearedPart lane part))
    {op : PrimOp} {args : List Val} {res : Val}
    (hArgs : ∀ a ∈ args, VoucherOriginSafe pool a)
    (hEx : execPrim ctx op args = .ok res) :
    VoucherOriginSafe pool res := by
  unfold execPrim at hEx
  split at hEx
  · contradiction
  · cases op with
    | primManifest =>
      cases args <;> simp at hEx
      subst hEx; exact voucherOriginSafe_noVouchers pool (primManifest_noVouchers ctx.activePrims)
    | readCleared =>
      rcases args with _ | ⟨a1, _ | ⟨a2, _ | _⟩⟩ <;> try simp at hEx
      cases a1 <;> cases a2 <;> simp at hEx
      subst hEx; exact hCtx _ _
    | digest =>
      rcases args with _ | ⟨a1, _ | ⟨a2, _ | _⟩⟩ <;> simp at hEx <;>
        (subst hEx; exact voucherOriginSafe_noVouchers pool rfl)
    | hasVoucher =>
      rcases args with _ | ⟨a1, _ | _⟩ <;> simp at hEx
      subst hEx; exact voucherOriginSafe_noVouchers pool rfl
    | stripVouchers =>
      rcases args with _ | ⟨a1, _ | _⟩ <;> simp at hEx
      subst hEx; exact voucherOriginSafe_noVouchers pool (Val.stripVouchers_vouchersOf_nil a1)
    | inspectVoucher =>
      rcases args with _ | ⟨a1, _ | _⟩ <;> try simp at hEx
      cases a1 <;> simp at hEx <;> subst hEx
      any_goals exact voucherOriginSafe_nil pool
      exact voucherOriginSafe_noVouchers pool (voucherToInfoMap_noVouchers _)
    | attenuateVoucher =>
      rcases args with _ | ⟨a1, _ | ⟨a2, _ | ⟨a3, _ | ⟨a4, _ | _⟩⟩⟩⟩ <;> try simp at hEx
      cases a1 with
      | voucher parentVc =>
        cases a2 with
        | nat childId =>
          dsimp only at hEx
          cases hpr : parseCapRights a3 with
          | none => rw [hpr] at hEx; simp at hEx; subst hEx; exact voucherOriginSafe_nil pool
          | some cr =>
            rw [hpr] at hEx
            cases hpm : parseVoucherMode a4 with
            | none => rw [hpm] at hEx; simp at hEx; subst hEx; exact voucherOriginSafe_nil pool
            | some cm =>
              rw [hpm] at hEx; dsimp only at hEx
              split at hEx
              · rename_i hNarrow
                simp at hEx; subst hEx
                have hParent : VoucherOriginSafe pool (.voucher parentVc) :=
                  hArgs (.voucher parentVc) (by simp)
                rcases hParent parentVc (by simp [Val.vouchersOf]) with ⟨root, hRootIn, hRel⟩
                intro vc hvc
                simp [Val.vouchersOf] at hvc; subst hvc
                refine ⟨root, hRootIn, Or.inr ?_⟩
                rcases hRel with rfl | hParentRoot
                · exact hNarrow
                · exact CapVoucher.narrowedFrom_trans hNarrow hParentRoot
              · simp at hEx; subst hEx; exact voucherOriginSafe_nil pool
        | _ => simp at hEx; subst hEx; exact voucherOriginSafe_nil pool
      | _ => simp at hEx; subst hEx; exact voucherOriginSafe_nil pool
    | verifySig =>
      rcases args with _ | ⟨a1, _ | ⟨a2, _ | ⟨a3, _ | _⟩⟩⟩ <;> try simp at hEx
      cases a1 <;> cases a2 <;> cases a3 <;> simp at hEx <;>
        (subst hEx; exact voucherOriginSafe_noVouchers pool rfl)
    | verifyOperatorSeal =>
      rcases args with _ | ⟨a1, _ | ⟨a2, _ | _⟩⟩ <;> try simp at hEx
      cases a1 <;> cases a2 <;> simp at hEx <;>
        (subst hEx; exact voucherOriginSafe_noVouchers pool rfl)

/-- Universal Capability-Voucher Unforgeability & `A5` Narrowing Theorem (`W2.3`, `W2.8`, §2.2 #3):
    Across ALL 16 `Expr` constructs (including dynamic `runCode` code-as-data execution),
    no untrusted Waist-2 program can ever forge a `CapVoucher`, widen its rights/expiry,
    retarget its `(lane, part)`, or erase its `ancestorLoans` lineage! -/
theorem eval_all_voucher_safe {pool : List CapVoucher} {ctx : HostCtx}
    (hCtx : ∀ lane part, VoucherOriginSafe pool (ctx.readClearedPart lane part)) :
    ∀ fuel : Nat,
      (∀ b env e v rf rb,
        VoucherOriginSafe pool env →
        eval fuel b ctx env e = .ok v rf rb →
        VoucherOriginSafe pool v) ∧
      (∀ b env es rf rb vs,
        VoucherOriginSafe pool env →
        evalArgs fuel b ctx env es = (.ok .nil rf rb, vs) →
        ∀ a ∈ vs, VoucherOriginSafe pool a) ∧
      (∀ b env av ev step xs acc v rf rb,
        VoucherOriginSafe pool env →
        VoucherOriginSafe pool (.list xs) →
        VoucherOriginSafe pool acc →
        evalFoldList fuel b ctx env av ev step xs acc = .ok v rf rb →
        VoucherOriginSafe pool v) ∧
      (∀ b env av iv step cnt idx acc v rf rb,
        VoucherOriginSafe pool env →
        VoucherOriginSafe pool acc →
        evalFoldNat fuel b ctx env av iv step cnt idx acc = .ok v rf rb →
        VoucherOriginSafe pool v) := by
  intro fuel
  induction fuel using Nat.strongRecOn with
  | ind n ih =>
    refine ⟨?_, ?_, ?_, ?_⟩
    · intro b env e v rf rb hEnv hOk
      cases n with
      | zero => simp [eval] at hOk
      | succ f =>
        cases e with
        | lit p =>
          simp only [eval] at hOk
          cases hcb : chargeBytes b p.toVal.byteSize with
          | none => rw [hcb] at hOk; contradiction
          | some _ =>
            rw [hcb] at hOk; injection hOk with hv _ _; subst hv
            exact voucherOriginSafe_pureVal pool p
        | var name =>
          simp only [eval] at hOk
          cases hlk : envLookup env name with
          | none => rw [hlk] at hOk; contradiction
          | some v1 =>
            rw [hlk] at hOk; injection hOk with hv _ _; subst hv
            exact voucherOriginSafe_envLookup hEnv hlk
        | letBind name ve be =>
          simp only [eval] at hOk
          cases h1 : eval f b ctx env ve with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok v1 rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hv1 := (ih f (by omega)).1 b env ve v1 rf1 rb1 hEnv h1
            exact (ih (min rf1 f) (by omega)).1 rb1 (envBind env name v1) be v rf rb
              (voucherOriginSafe_envBind (name := name) hEnv hv1) hOk
        | ifBranch ce te ee =>
          simp only [eval] at hOk
          cases h1 : eval f b ctx env ce with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok cv rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            cases hcv : cv.isTruthy
            · simp only [hcv, Bool.false_eq_true, ↓reduceIte] at hOk
              exact (ih (min rf1 f) (by omega)).1 rb1 env ee v rf rb hEnv hOk
            · simp only [hcv, ↓reduceIte] at hOk
              exact (ih (min rf1 f) (by omega)).1 rb1 env te v rf rb hEnv hOk
        | typeOf sub =>
          simp only [eval] at hOk
          cases h1 : eval f b ctx env sub with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vs rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            cases hcb : chargeBytes rb1 (Val.sym vs.typeTag).byteSize with
            | none => rw [hcb] at hOk; contradiction
            | some _ =>
              rw [hcb] at hOk; injection hOk with hv _ _; subst hv
              exact voucherOriginSafe_noVouchers pool rfl
        | eq ae be =>
          simp only [eval] at hOk
          cases h1 : eval f b ctx env ae with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok va rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            cases h2 : eval (min rf1 f) rb1 ctx env be with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vb rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              cases hcb : chargeBytes rb2 1 with
              | none => rw [hcb] at hOk; contradiction
              | some _ =>
                rw [hcb] at hOk; injection hOk with hv _ _; subst hv
                exact voucherOriginSafe_noVouchers pool rfl
        | natOp op ae be =>
          simp only [eval] at hOk
          cases h1 : eval f b ctx env ae with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok va rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            cases h2 : eval (min rf1 f) rb1 ctx env be with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vb rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              cases va <;> cases vb <;> try contradiction
              rename_i na nb; dsimp only at hOk
              cases hcb : chargeBytes rb2 (evalNatOp op na nb).byteSize with
              | none => rw [hcb] at hOk; contradiction
              | some _ =>
                rw [hcb] at hOk; injection hOk with hv _ _; subst hv
                cases op <;> exact voucherOriginSafe_noVouchers pool rfl
        | cons he te =>
          simp only [eval] at hOk
          cases h1 : eval f b ctx env he with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vh rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hvh := (ih f (by omega)).1 b env he vh rf1 rb1 hEnv h1
            cases h2 : eval (min rf1 f) rb1 ctx env te with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vt rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              have hvt := (ih (min rf1 f) (by omega)).1 rb1 env te vt rf2 rb2 hEnv h2
              cases vt <;> try contradiction
              rename_i xs; dsimp only at hOk
              cases hcb : chargeBytes rb2 (4 + vh.byteSize) with
              | none => rw [hcb] at hOk; contradiction
              | some _ =>
                rw [hcb] at hOk; injection hOk with hv _ _; subst hv
                intro vc hvc
                simp [Val.vouchersOf, Val.vouchersOfList] at hvc
                rcases hvc with hh | ht
                · exact hvh vc hh
                · exact hvt vc (by simp [Val.vouchersOf, ht])
        | uncons xse nilBr hv tv consBr =>
          simp only [eval] at hOk
          cases h1 : eval f b ctx env xse with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vxs rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hvxs := (ih f (by omega)).1 b env xse vxs rf1 rb1 hEnv h1
            cases vxs <;> try contradiction
            rename_i xs
            cases xs with
            | nil => exact (ih (min rf1 f) (by omega)).1 rb1 env nilBr v rf rb hEnv hOk
            | cons h t =>
              have hh : VoucherOriginSafe pool h := by
                intro vc hvc; apply hvxs vc; simp [Val.vouchersOf, Val.vouchersOfList, hvc]
              have ht : VoucherOriginSafe pool (.list t) := by
                intro vc hvc; apply hvxs vc
                simp [Val.vouchersOf] at hvc; simp [Val.vouchersOf, Val.vouchersOfList, hvc]
              exact (ih (min rf1 f) (by omega)).1 rb1
                (envBind (envBind env tv (.list t)) hv h) consBr v rf rb
                (voucherOriginSafe_envBind (name := hv) (voucherOriginSafe_envBind (name := tv) hEnv ht) hh) hOk
        | mapGet me ke de =>
          simp only [eval] at hOk
          cases h1 : eval f b ctx env me with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vm rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hvm := (ih f (by omega)).1 b env me vm rf1 rb1 hEnv h1
            cases h2 : eval (min rf1 f) rb1 ctx env ke with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vk rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              cases h3 : eval (min rf2 (min rf1 f)) rb2 ctx env de with
              | err _ _ _ => rw [h3] at hOk; contradiction
              | ok vd rf3 rb3 =>
                rw [h3] at hOk; dsimp only at hOk
                have hvd := (ih (min rf2 (min rf1 f)) (by omega)).1 rb2 env de vd rf3 rb3 hEnv h3
                cases vm with
                | map kvs =>
                  injection hOk with hv _ _; subst hv
                  exact voucherOriginSafe_mapLookupDefault hvm hvd
                | _ =>
                  injection hOk with hv _ _; subst hv; exact hvd
        | mapPut me ke ve =>
          simp only [eval] at hOk
          cases h1 : eval f b ctx env me with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vm rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hvm := (ih f (by omega)).1 b env me vm rf1 rb1 hEnv h1
            cases h2 : eval (min rf1 f) rb1 ctx env ke with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vk rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              have hvk := (ih (min rf1 f) (by omega)).1 rb1 env ke vk rf2 rb2 hEnv h2
              cases h3 : eval (min rf2 (min rf1 f)) rb2 ctx env ve with
              | err _ _ _ => rw [h3] at hOk; contradiction
              | ok vv rf3 rb3 =>
                rw [h3] at hOk; dsimp only at hOk
                have hvv := (ih (min rf2 (min rf1 f)) (by omega)).1 rb2 env ve vv rf3 rb3 hEnv h3
                cases vm <;> try contradiction
                rename_i kvs; dsimp only at hOk
                cases hcb : chargeBytes rb3 (8 + vk.byteSize + vv.byteSize) with
                | none => rw [hcb] at hOk; contradiction
                | some _ =>
                  rw [hcb] at hOk; injection hOk with hv _ _; subst hv
                  exact voucherOriginSafe_mapAssoc hvm hvk hvv
        | mapKeys me =>
          simp only [eval] at hOk
          cases h1 : eval f b ctx env me with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vm rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hvm := (ih f (by omega)).1 b env me vm rf1 rb1 hEnv h1
            cases vm with
            | map kvs =>
              dsimp only at hOk
              cases hcb : chargeBytes rb1 (Val.list (Val.mapKeysOf kvs)).byteSize with
              | none => rw [hcb] at hOk; contradiction
              | some _ =>
                rw [hcb] at hOk; injection hOk with hv _ _; subst hv
                exact voucherOriginSafe_mapKeysOf hvm
            | _ =>
              injection hOk with hv _ _; subst hv
              exact voucherOriginSafe_noVouchers pool rfl
        | foldList xse inite av ev stepe =>
          simp only [eval] at hOk
          cases h1 : eval f b ctx env xse with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vxs rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hvxs := (ih f (by omega)).1 b env xse vxs rf1 rb1 hEnv h1
            cases h2 : eval (min rf1 f) rb1 ctx env inite with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vinit rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              have hvinit := (ih (min rf1 f) (by omega)).1 rb1 env inite vinit rf2 rb2 hEnv h2
              cases vxs <;> try contradiction
              rename_i xs
              exact (ih (min rf2 (min rf1 f)) (by omega)).2.2.1 rb2 env av ev stepe xs vinit v rf rb
                hEnv hvxs hvinit hOk
        | foldNat cnte inite av iv stepe =>
          simp only [eval] at hOk
          cases h1 : eval f b ctx env cnte with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vcnt rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            cases h2 : eval (min rf1 f) rb1 ctx env inite with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vinit rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              have hvinit := (ih (min rf1 f) (by omega)).1 rb1 env inite vinit rf2 rb2 hEnv h2
              cases vcnt <;> try contradiction
              rename_i cnt
              exact (ih (min rf2 (min rf1 f)) (by omega)).2.2.2 rb2 env av iv stepe cnt 0 vinit v rf rb
                hEnv hvinit hOk
        | runCode fce bce ce ee =>
          simp only [eval] at hOk
          cases h1 : eval f b ctx env fce with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok vfCap rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            cases h2 : eval (min rf1 f) rb1 ctx env bce with
            | err _ _ _ => rw [h2] at hOk; contradiction
            | ok vbCap rf2 rb2 =>
              rw [h2] at hOk; dsimp only at hOk
              cases h3 : eval (min rf2 (min rf1 f)) rb2 ctx env ce with
              | err _ _ _ => rw [h3] at hOk; contradiction
              | ok vCode rf3 rb3 =>
                rw [h3] at hOk; dsimp only at hOk
                cases h4 : eval (min rf3 (min rf2 (min rf1 f))) rb3 ctx env ee with
                | err _ _ _ => rw [h4] at hOk; contradiction
                | ok vSubEnv rf4 rb4 =>
                  rw [h4] at hOk; dsimp only at hOk
                  have hSubEnv := (ih (min rf3 (min rf2 (min rf1 f))) (by omega)).1 rb3 env ee vSubEnv rf4 rb4 hEnv h4
                  cases vfCap <;> cases vbCap <;> try contradiction
                  rename_i capF capB; dsimp only at hOk
                  by_cases hCap : capF ≤ min rf4 (min rf3 (min rf2 (min rf1 f)))
                  · simp only [hCap, ↓reduceDIte] at hOk
                    cases hcb : chargeBytes rb4 (capB + 16) with
                    | none => rw [hcb] at hOk; contradiction
                    | some remPB =>
                      rw [hcb] at hOk; dsimp only at hOk
                      cases hDec : decodeExpr vCode with
                      | none =>
                        rw [hDec] at hOk; dsimp only at hOk
                        injection hOk with hv _ _; subst hv
                        exact voucherOriginSafe_noVouchers pool rfl
                      | some childAst =>
                        rw [hDec] at hOk; dsimp only at hOk
                        cases hChild : eval capF capB ctx vSubEnv childAst with
                        | ok cv crf crb =>
                          rw [hChild] at hOk; dsimp only at hOk
                          injection hOk with hv _ _; subst hv
                          have hcv := (ih capF (by omega)).1 capB vSubEnv childAst cv crf crb hSubEnv hChild
                          intro vc hvc
                          simp [Val.vouchersOf, Val.vouchersOfPairs] at hvc
                          exact hcv vc hvc
                        | err ck crf crb =>
                          rw [hChild] at hOk; dsimp only at hOk
                          injection hOk with hv _ _; subst hv
                          exact voucherOriginSafe_noVouchers pool rfl
                  · simp only [hCap, ↓reduceDIte] at hOk; contradiction
        | primCall op argExprs =>
          simp only [eval] at hOk
          cases h1 : evalArgs f b ctx env argExprs with
          | mk r1 argVals =>
            rw [h1] at hOk
            cases r1 with
            | err _ _ _ => contradiction
            | ok u1 rf1 rb1 =>
              dsimp only at hOk
              have hUnit := evalArgs_fst_ok_nil argExprs f b ctx env u1 rf1 rb1 argVals h1
              subst hUnit
              have hArgsSafe := (ih f (by omega)).2.1 b env argExprs rf1 rb1 argVals hEnv h1
              cases hex : execPrim ctx op argVals with
              | error _ => rw [hex] at hOk; contradiction
              | ok res =>
                rw [hex] at hOk; dsimp only at hOk
                cases hcb : chargeBytes rb1 res.byteSize with
                | none => rw [hcb] at hOk; contradiction
                | some _ =>
                  rw [hcb] at hOk; injection hOk with hv _ _; subst hv
                  exact execPrim_voucherSafe hCtx hArgsSafe hex
    · intro b env es rf rb vs hEnv hOk
      cases es with
      | nil =>
        simp [evalArgs] at hOk; rcases hOk with ⟨_, hvs⟩; subst hvs
        intro a ha; contradiction
      | cons a rest =>
        cases n with
        | zero => simp [evalArgs] at hOk
        | succ cf =>
          simp only [evalArgs] at hOk
          cases h1 : eval cf b ctx env a with
          | err _ _ _ => rw [h1] at hOk; simp at hOk
          | ok va rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hva := (ih cf (by omega)).1 b env a va rf1 rb1 hEnv h1
            cases h2 : evalArgs (min rf1 cf) rb1 ctx env rest with
            | mk r2 vs2 =>
              rw [h2] at hOk
              cases r2 with
              | err _ _ _ => simp at hOk
              | ok u2 rf2 rb2 =>
                dsimp only at hOk
                have hUnit := evalArgs_fst_ok_nil rest (min rf1 cf) rb1 ctx env u2 rf2 rb2 vs2 h2
                subst hUnit
                have hvs2 := (ih (min rf1 cf) (by omega)).2.1 rb1 env rest rf2 rb2 vs2 hEnv h2
                simp at hOk; rcases hOk with ⟨_, hvs⟩; subst hvs
                intro x hx
                simp at hx
                rcases hx with rfl | htail
                · exact hva
                · exact hvs2 x htail
    · intro b env av ev step xs acc v rf rb hEnv hXs hAcc hOk
      cases xs with
      | nil =>
        simp [evalFoldList] at hOk; rcases hOk with ⟨hv, _, _⟩; subst hv; exact hAcc
      | cons x rest =>
        cases n with
        | zero => simp [evalFoldList] at hOk
        | succ cf =>
          simp only [evalFoldList] at hOk
          have hx : VoucherOriginSafe pool x := by
            intro vc hvc; apply hXs vc; simp [Val.vouchersOf, Val.vouchersOfList, hvc]
          have hrest : VoucherOriginSafe pool (.list rest) := by
            intro vc hvc; apply hXs vc
            simp [Val.vouchersOf] at hvc; simp [Val.vouchersOf, Val.vouchersOfList, hvc]
          have hStepEnv := voucherOriginSafe_envBind (name := ev) (voucherOriginSafe_envBind (name := av) hEnv hAcc) hx
          cases h1 : eval cf b ctx (envBind (envBind env av acc) ev x) step with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok nextAcc rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hNext := (ih cf (by omega)).1 b (envBind (envBind env av acc) ev x) step
              nextAcc rf1 rb1 hStepEnv h1
            exact (ih (min rf1 cf) (by omega)).2.2.1 rb1 env av ev step rest nextAcc v rf rb
              hEnv hrest hNext hOk
    · intro b env av iv step cnt idx acc v rf rb hEnv hAcc hOk
      unfold evalFoldNat at hOk
      by_cases hIdx : idx ≥ cnt
      · simp [hIdx] at hOk; rcases hOk with ⟨hv, _, _⟩; subst hv; exact hAcc
      · simp only [hIdx, ↓reduceIte] at hOk
        cases n with
        | zero => simp at hOk
        | succ cf =>
          dsimp only at hOk
          have hIdxVal : VoucherOriginSafe pool (.nat idx) := voucherOriginSafe_noVouchers pool rfl
          have hStepEnv := voucherOriginSafe_envBind (name := iv) (voucherOriginSafe_envBind (name := av) hEnv hAcc) hIdxVal
          cases h1 : eval cf b ctx (envBind (envBind env av acc) iv (.nat idx)) step with
          | err _ _ _ => rw [h1] at hOk; contradiction
          | ok nextAcc rf1 rb1 =>
            rw [h1] at hOk; dsimp only at hOk
            have hNext := (ih cf (by omega)).1 b (envBind (envBind env av acc) iv (.nat idx)) step
              nextAcc rf1 rb1 hStepEnv h1
            exact (ih (min rf1 cf) (by omega)).2.2.2 rb1 env av iv step cnt (idx + 1) nextAcc v rf rb
              hEnv hNext hOk

theorem eval_voucher_unforgeable {ctx : HostCtx} {env v : Val} {e : Expr}
    {fuel byteBudget rf rb : Nat}
    (hEval : eval fuel byteBudget ctx env e = .ok v rf rb) :
    VoucherOriginSafe (Val.vouchersOf env ++ ctx.clearedVouchers) v := by
  let pool := Val.vouchersOf env ++ ctx.clearedVouchers
  have hEnv : VoucherOriginSafe pool env := by
    intro vc hvc
    exact ⟨vc, List.mem_append_left _ hvc, Or.inl rfl⟩
  have hCtx : ∀ lane part, VoucherOriginSafe pool (ctx.readClearedPart lane part) := by
    intro lane part vc hvc
    -- Wait: if `(lane, part)` is not in `ctx.worldParts`, `readClearedPart` is `.nil` or `.map []` (0 vouchers!).
    unfold HostCtx.readClearedPart at hvc
    cases hCl : ctx.clearances.find? (fun c => c.lane == lane && c.part == part && c.active) with
    | none => rw [hCl] at hvc; simp [Val.vouchersOf] at hvc
    | some c =>
      rw [hCl] at hvc
      cases hWp : ctx.worldParts.find? (fun entry => entry.1 == (lane, part)) with
      | none => rw [hWp] at hvc; simp [Val.vouchersOf, Val.vouchersOfPairs] at hvc
      | some entry =>
        have hMem : entry ∈ ctx.worldParts := List.mem_of_find?_eq_some hWp
        rcases entry with ⟨⟨el, ep⟩, erows⟩
        have hKeyRaw := List.find?_some hWp
        have hKey : el = lane ∧ ep = part := by
          simpa [BEq.beq] using hKeyRaw
        rcases hKey with ⟨rfl, rfl⟩
        have hVcInSlice : vc ∈ Val.vouchersOf (ctx.readClearedPart el ep) := by
          rw [hWp] at hvc
          unfold HostCtx.readClearedPart
          rw [hCl, hWp]
          exact hvc
        have hInCleared : vc ∈ ctx.clearedVouchers := by
          unfold HostCtx.clearedVouchers
          let stepFn := fun (acc : List CapVoucher) (x : (String × String) × List PartFactRow) =>
            acc ++ Val.vouchersOf (ctx.readClearedPart x.1.1 x.1.2)
          have hShift : ∀ (a b : List CapVoucher) (ys : List ((String × String) × List PartFactRow)),
              ys.foldl stepFn (a ++ b) = a ++ ys.foldl stepFn b := by
            intro a b ys
            induction ys generalizing b with
            | nil => rfl
            | cons y ys' ihy =>
              simp only [List.foldl_cons, stepFn]
              rw [List.append_assoc, ihy]
          have hFoldMem : ∀ (init : List CapVoucher) (xs : List ((String × String) × List PartFactRow)),
              ((el, ep), erows) ∈ xs → vc ∈ init ++ xs.foldl stepFn [] := by
            intro init xs hIn
            induction xs generalizing init with
            | nil => contradiction
            | cons hd tl ih =>
              simp only [List.mem_cons] at hIn
              simp only [List.foldl_cons]
              have hStepInit : stepFn [] hd = Val.vouchersOf (ctx.readClearedPart hd.1.1 hd.1.2) ++ [] := by
                simp [stepFn]
              rw [hStepInit, hShift]
              rcases hIn with rfl | hTl
              · exact List.mem_append_right init (List.mem_append_left _ hVcInSlice)
              · have hSub := ih (init ++ Val.vouchersOf (ctx.readClearedPart hd.1.1 hd.1.2)) hTl
                simpa [List.append_assoc] using hSub
          simpa [stepFn] using hFoldMem [] ctx.worldParts hMem
        exact ⟨vc, List.mem_append_right _ hInCleared, Or.inl rfl⟩
  exact (eval_all_voucher_safe hCtx fuel).1 byteBudget env e v rf rb hEnv hEval

/-- Immediate corollary: evaluating ANY `Expr` when `env` and `ctx.clearedVouchers` hold zero vouchers
    can NEVER synthesize a `CapVoucher` (`Val.hasVoucher v = false`). -/
theorem eval_zero_voucher_synthesis {ctx : HostCtx} {env v : Val} {e : Expr}
    {fuel byteBudget rf rb : Nat}
    (hEnvEmpty : Val.vouchersOf env = [])
    (hCtxEmpty : ctx.clearedVouchers = [])
    (hEval : eval fuel byteBudget ctx env e = .ok v rf rb) :
    Val.hasVoucher v = false := by
  have hSafe := eval_voucher_unforgeable hEval
  rw [hEnvEmpty, hCtxEmpty] at hSafe
  simp only [Val.hasVoucher]
  cases hList : Val.vouchersOf v with
  | nil => rfl
  | cons vc _ =>
    rcases hSafe vc (by rw [hList]; simp) with ⟨_, hIn, _⟩
    simp at hIn

-- Unseal `eval` family AFTER all meta-theorems are proved so concrete seed theorems in `Waist2.lean`
-- reduce directly by kernel `rfl` / `decide` as well as `#eval`!
unseal eval evalArgs evalFoldList evalFoldNat

/-- `RT-5B` Regression Theorem (`0 sorry`):
    Exponential BigNat repeated squaring (`foldNat 10 2 (fun acc _ => acc * acc)`, growing to `2^1024`)
    can no longer slip through `byteBudget = 160` as constant 8-byte numbers — `natByteSize` charges
    8 bytes per 64-bit limb and deterministically halts evaluation with `.err .outOfBytes`! -/
theorem eval_bigNat_repeated_squaring_blocked :
    let sqProg : Expr :=
      .foldNat (.lit (.pnat 10)) (.lit (.pnat 2)) "acc" "_i"
        (.natOp .mul (.var "acc") (.var "acc"))
    ∃ rf rb, eval 200 160 {} (.map []) sqProg = .err .outOfBytes rf rb := by
  exact ⟨_, _, rfl⟩

/-! ## 5. Ergonomic AST Builder Combinators for `Waist2.lean` Seed Bundles -/

namespace DSL

def eNil : Expr := .lit .pnil
def eBool (b : Bool) : Expr := .lit (.pbool b)
def eNat (n : Nat) : Expr := .lit (.pnat n)
def eStr (s : String) : Expr := .lit (.pstr s)
def eSym (s : String) : Expr := .lit (.psym s)
def eEmptyList : Expr := .lit (.plist [])
def eEmptyMap : Expr := .lit (.pmap [])

def eVar (s : String) : Expr := .var s
def eLet (name : String) (v body : Expr) : Expr := .letBind name v body
def eIf (c t e : Expr) : Expr := .ifBranch c t e

def eNot (a : Expr) : Expr := .ifBranch a (eBool false) (eBool true)
def eAnd (a b : Expr) : Expr := .ifBranch a b (eBool false)
def eOr (a b : Expr) : Expr := .ifBranch a (eBool true) b

def eEq (a b : Expr) : Expr := .eq a b
def eNe (a b : Expr) : Expr := eNot (.eq a b)

def eAdd (a b : Expr) : Expr := .natOp .add a b
def eSub (a b : Expr) : Expr := .natOp .sub a b
def eMul (a b : Expr) : Expr := .natOp .mul a b
def eLt (a b : Expr) : Expr := .natOp .lt a b
def eLe (a b : Expr) : Expr := .natOp .le a b
def eGt (a b : Expr) : Expr := .natOp .lt b a
def eGe (a b : Expr) : Expr := .natOp .le b a

def eList : List Expr → Expr
  | []      => eEmptyList
  | x :: xs => .cons x (eList xs)

def eMap ( entries : List (Expr × Expr) ) : Expr :=
  entries.foldl (fun acc (k, v) => .mapPut acc k v) eEmptyMap

def eGet (m k : Expr) (fallback : Expr := eNil) : Expr := .mapGet m k fallback
def eGetSym (m : Expr) (field : String) (fallback : Expr := eNil) : Expr :=
  .mapGet m (eSym field) fallback
def ePut (m k v : Expr) : Expr := .mapPut m k v
def ePutSym (m : Expr) (field : String) (v : Expr) : Expr :=
  .mapPut m (eSym field) v

/-- Pure list membership test built out of `foldList` + `eq` (`0` extra AST constructors!). -/
def eMember (elem xs : Expr) : Expr :=
  eLet "__needle" elem
    (.foldList xs (eBool false) "__found" "__item"
      (eIf (eVar "__found") (eBool true) (eEq (eVar "__item") (eVar "__needle"))))

/-- Pure list length built out of `foldList` + `add`. -/
def eLen (xs : Expr) : Expr :=
  .foldList xs (eNat 0) "__cnt" "__item" (eAdd (eVar "__cnt") (eNat 1))

/-- Pure list reverse built out of `foldList` + `cons`. -/
def eReverse (xs : Expr) : Expr :=
  .foldList xs eEmptyList "__rev" "__item" (.cons (eVar "__item") (eVar "__rev"))

/-- Pure list append `xs ++ ys` built out of `eReverse` + `foldList` + `cons`. -/
def eAppend (xs ys : Expr) : Expr :=
  eLet "__ys" ys
    (.foldList (eReverse xs) (eVar "__ys") "__acc" "__x" (.cons (eVar "__x") (eVar "__acc")))

/-- Pure list filter preserving element order. -/
def eFilter (xs : Expr) (elemVar : String) (pred : Expr) : Expr :=
  eReverse
    (.foldList xs eEmptyList "__facc" elemVar
      (eIf pred (.cons (eVar elemVar) (eVar "__facc")) (eVar "__facc")))

/-- Pure list map preserving element order. -/
def eMapList (xs : Expr) (elemVar : String) (fnBody : Expr) : Expr :=
  eReverse
    (.foldList xs eEmptyList "__macc" elemVar
      (.cons fnBody (eVar "__macc")))

/-- Pure universal quantifier over a list (`xs.all pred`). -/
def eAll (xs : Expr) (elemVar : String) (pred : Expr) : Expr :=
  .foldList xs (eBool true) "__all" elemVar
    (eIf (eVar "__all") pred (eBool false))

/-- Pure existential quantifier over a list (`xs.any pred`). -/
def eAny (xs : Expr) (elemVar : String) (pred : Expr) : Expr :=
  .foldList xs (eBool false) "__any" elemVar
    (eIf (eVar "__any") (eBool true) pred)

end DSL

end WaistOvernight.TreeEval
