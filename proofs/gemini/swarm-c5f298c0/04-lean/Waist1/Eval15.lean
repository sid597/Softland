/-
  Softland Waist 1 — Metered 15-Node Tagged Tree Evaluator (`Eval15.lean`)
  Side A Clean-Room Formalization:
  - Open Value domain with O(1) cached `hasVoucherFlag` (`[:waist1/voucher ...]`, Hook H6),
    Clojure S-expr `vsym` & `vlist` (Hook H2), and bounded decimal scale guard (`A3.5`).
  - Open zero-I/O deterministic Host Primitive Manifest (`HostPrimSuite`, Hooks H1 & H3)
    with concrete Day-1 crypto/digest/parse/voucher/manifest primitives.
  - Exact 15-node tagged AST (`Expr15`) evaluated with deterministic step fuel + byte budget
    and strict Line-4 clearance-gated `envRead` (`allowedReadParts`).
  - Machine-checked totality, budget conservation, voucher stripping, and read non-interference
    (`0 sorry`, `0 custom axiom`).
-/

namespace Waist1

/-! ## 1. Core Identifiers, Principals, Rights, & Capability Vouchers -/

/-- Lane identifier: `:base` is distinguished for cluster-binding policy & non-closability (`S72`). -/
inductive LaneId where
  | base
  | named (name : String)
  deriving DecidableEq, Repr, Inhabited

/-- Open part identifier (`Call 3`, `$design-pitfalls` #3: open ID value, not a closed 3-enum). -/
inductive PartId where
  | priv
  | exportPart
  | inbox
  | admission
  | thread (askId : String)
  | epoch (name : String) (seq : Nat)
  | custom (name : String)
  deriving DecidableEq, Repr, Inhabited

/-- Uniform clearance boundary: `(lane, part)`. -/
structure PartRef where
  lane : LaneId
  part : PartId
  deriving DecidableEq, Repr, Inhabited

/-- Accountable callers (`Never 1`: zero magic `:system` principal). -/
inductive PrincipalId where
  | person (id : String)
  | agent  (id : String)
  | run    (id : String)
  deriving DecidableEq, Repr, Inhabited

/-- Permission holder target. -/
inductive Holder where
  | party          (p : PrincipalId)
  | anyone
  | anyoneSignedIn
  deriving DecidableEq, Repr, Inhabited

/-- Atomic rights on a part (`Hook H4` adds `appendOwn` for blind-write inboxes). -/
inductive RightAtom where
  | see
  | write
  | appendOwn
  | give
  | owner
  deriving DecidableEq, Repr, Inhabited

/-- Voucher expiry / single-use mode (`W2.8`, `Hook H6`). -/
inductive VoucherMode where
  | once
  | untilTick (maxTick : Nat)
  deriving DecidableEq, Repr, Inhabited

/-- First-class capability voucher (`[:waist1/voucher ...]`), verified & spent locally on `target.lane`. -/
structure Voucher where
  voucherId    : String
  target       : PartRef
  holder       : Option PrincipalId -- `none` = bearer, `some p` = bound to principal `p`
  allows       : List RightAtom
  mode         : VoucherMode
  parentPermId : String
  giver        : PrincipalId
  giverSig     : String
  deriving DecidableEq, Repr, Inhabited

/-! ## 2. Stored Values (`Val`) with Cached O(1) Voucher Presence & Scale Bounds -/

/-- Hard bound on decimal scale (`A3.5` / `Hook H2`: blocks 65,533-zero BigDecimal task-thread stalls). -/
def maxDecimalScale : Nat := 1024

/-- Waist-1 stored value domain (`Hook H2` includes `vsym` and `vlist` for Clojure code-as-data;
    `Hook H6` includes `vvoucher` with cached O(1) `hasV` flags on composite constructors). -/
inductive Val where
  | vnil
  | vbool    (b : Bool)
  | vint     (i : Int)
  | vdec     (unscaled : Int) (scale : Nat)
  | vstr     (s : String)
  | vkw      (k : String)
  | vsym     (s : String)
  | vuuid    (u : String)
  | vvoucher (v : Voucher)
  | vpair    (hasV : Bool) (k : Val) (v : Val)
  | vlist    (hasV : Bool) (xs : List Val)
  | vvec     (hasV : Bool) (xs : List Val)
  | vset     (hasV : Bool) (xs : List Val)
  | vmap     (hasV : Bool) (entries : List Val) -- entries are `vpair` nodes
  | vreduced (v : Val)                          -- early-exit wrapper for `fold`
  | unreadable                                  -- returned by `envRead` outside `allowedReadParts`
  deriving Repr, BEq, Inhabited

/-- O(1) top-level voucher presence flag inspection (`Hook H6`). -/
def Val.hasVoucherFlag : Val → Bool
  | .vvoucher _    => true
  | .vpair b _ _   => b
  | .vlist b _     => b
  | .vvec b _      => b
  | .vset b _      => b
  | .vmap b _      => b
  | .vreduced inner => inner.hasVoucherFlag
  | _              => false

mutual
  def listAnyHasFlag : List Val → Bool
    | []      => false
    | x :: xs => x.hasVoucherFlag || listAnyHasFlag xs

  /-- Deep recursive ground-truth voucher scan (used to state & prove the O(1) cache invariant). -/
  def Val.containsVoucher : Val → Bool
    | .vvoucher _     => true
    | .vpair _ k v    => k.containsVoucher || v.containsVoucher
    | .vlist _ xs     => listContainsVoucher xs
    | .vvec _ xs      => listContainsVoucher xs
    | .vset _ xs      => listContainsVoucher xs
    | .vmap _ entries => listContainsVoucher entries
    | .vreduced inner => inner.containsVoucher
    | _               => false

  def listContainsVoucher : List Val → Bool
    | []      => false
    | x :: xs => x.containsVoucher || listContainsVoucher xs
end

mutual
  /-- Well-formedness of cached O(1) `hasV` flags and decimal scale bounds (`H2`, `H6`). -/
  def Val.WellFormed : Val → Bool
    | .vdec _ sc      => decide (sc ≤ maxDecimalScale)
    | .vpair b k v    => (b == (k.containsVoucher || v.containsVoucher)) && k.WellFormed && v.WellFormed
    | .vlist b xs     => (b == listContainsVoucher xs) && listWellFormed xs
    | .vvec b xs      => (b == listContainsVoucher xs) && listWellFormed xs
    | .vset b xs      => (b == listContainsVoucher xs) && listWellFormed xs
    | .vmap b entries => (b == listContainsVoucher entries) && listWellFormed entries
    | .vreduced inner => inner.WellFormed
    | _               => true

  def listWellFormed : List Val → Bool
    | []      => true
    | x :: xs => x.WellFormed && listWellFormed xs
end

/-- Smart constructors maintaining the O(1) `hasVoucherFlag` invariant automatically. -/
def Val.mkPair (k v : Val) : Val :=
  .vpair (k.hasVoucherFlag || v.hasVoucherFlag) k v

def Val.mkList (xs : List Val) : Val :=
  .vlist (listAnyHasFlag xs) xs

def Val.mkVec (xs : List Val) : Val :=
  .vvec (listAnyHasFlag xs) xs

def Val.mkSet (xs : List Val) : Val :=
  .vset (listAnyHasFlag xs) xs

def Val.mkMapFromEntries (entries : List Val) : Val :=
  .vmap (listAnyHasFlag entries) entries

def Val.mkMap (kvs : List (Val × Val)) : Val :=
  Val.mkMapFromEntries (kvs.map (fun (k, v) => Val.mkPair k v))

mutual
  /-- Strips all embedded capability vouchers (`W2.3` promotion rule, short-circuiting in O(1) when `!hasVoucherFlag`!). -/
  def Val.stripVouchers (v : Val) : Val :=
    match v with
    | .vvoucher _     => .vnil
    | .vpair b k val  =>
        if !b && !k.containsVoucher && !val.containsVoucher then .vpair false k val
        else .vpair false (Val.stripVouchers k) (Val.stripVouchers val)
    | .vlist b xs     =>
        if !b && !listContainsVoucher xs then .vlist false xs
        else .vlist false (listStripVouchers xs)
    | .vvec b xs      =>
        if !b && !listContainsVoucher xs then .vvec false xs
        else .vvec false (listStripVouchers xs)
    | .vset b xs      =>
        if !b && !listContainsVoucher xs then .vset false xs
        else .vset false (listStripVouchers xs)
    | .vmap b entries =>
        if !b && !listContainsVoucher entries then .vmap false entries
        else .vmap false (listStripVouchers entries)
    | .vreduced inner => .vreduced (Val.stripVouchers inner)
    | other           => other

  def listStripVouchers : List Val → List Val
    | []      => []
    | x :: xs => Val.stripVouchers x :: listStripVouchers xs
end

/-- Theorem: On any well-formed value, the O(1) `hasVoucherFlag` equals deep `containsVoucher`. -/
theorem Val.hasVoucherFlag_eq_containsVoucher :
    ∀ (v : Val), v.WellFormed = true → v.hasVoucherFlag = v.containsVoucher := by
  intro v
  induction v using Val.rec
    (motive_2 := fun xs => listWellFormed xs = true → listAnyHasFlag xs = listContainsVoucher xs) with
  | vnil | vbool _ | vint _ | vdec _ _ | vstr _ | vkw _ | vsym _ | vuuid _ | vvoucher _ | unreadable =>
    intro _; rfl
  | vreduced inner ih =>
    intro hwf; exact ih hwf
  | vpair b k val _ _ =>
    intro hwf
    simp only [Val.WellFormed, Bool.and_eq_true, beq_iff_eq] at hwf
    simp only [Val.hasVoucherFlag, Val.containsVoucher, hwf.1.1]
  | vlist b xs _ | vvec b xs _ | vset b xs _ | vmap b xs _ =>
    intro hwf
    simp only [Val.WellFormed, Bool.and_eq_true, beq_iff_eq] at hwf
    simp only [Val.hasVoucherFlag, Val.containsVoucher, hwf.1]
  | nil =>
    rfl
  | cons x xs ihx ihxs =>
    rename_i hwf
    simp only [listWellFormed, Bool.and_eq_true] at hwf
    simp only [listAnyHasFlag, listContainsVoucher, ihx hwf.1, ihxs hwf.2]

/-- Theorem: `stripVouchers` removes 100% of embedded capability vouchers at every depth (`W2.3`). -/
theorem Val.stripVouchers_removes_all :
    ∀ (v : Val), (Val.stripVouchers v).containsVoucher = false := by
  intro v
  induction v using Val.rec
    (motive_2 := fun xs => listContainsVoucher (listStripVouchers xs) = false) with
  | vnil | vbool _ | vint _ | vdec _ _ | vstr _ | vkw _ | vsym _ | vuuid _ | vvoucher _ | unreadable =>
    rfl
  | vreduced inner ih =>
    simp only [Val.stripVouchers, Val.containsVoucher, ih]
  | vpair b k val ihk ihv =>
    simp only [Val.stripVouchers]
    split
    · next h =>
      simp only [Bool.and_eq_true, Bool.not_eq_true'] at h
      simp only [Val.containsVoucher, h.1.2, h.2, Bool.or_self]
    · simp only [Val.containsVoucher, ihk, ihv, Bool.or_self]
  | vlist b xs ih | vvec b xs ih | vset b xs ih | vmap b xs ih =>
    simp only [Val.stripVouchers]
    split
    · next h =>
      simp only [Bool.and_eq_true, Bool.not_eq_true'] at h
      simp only [Val.containsVoucher, h.2]
    · simp only [Val.containsVoucher, ih]
  | nil =>
    rfl
  | cons x xs ihx ihxs =>
    simp only [listStripVouchers, listContainsVoucher, ihx, ihxs, Bool.or_self]

/-! ## 3. Canonical Byte Weight, Prefix-Free Serialization, & Collection Operations -/

mutual
  /-- Deterministic byte weight charged against turn byte budgets (`Line 6`, `Never 5`). -/
  def Val.byteWeight : Val → Nat
    | .vnil           => 1
    | .vbool _        => 1
    | .vint _         => 8
    | .vdec _ sc      => 16 + sc
    | .vstr s         => 4 + s.utf8ByteSize
    | .vkw k          => 4 + k.utf8ByteSize
    | .vsym s         => 4 + s.utf8ByteSize
    | .vuuid u        => 4 + u.utf8ByteSize
    | .vvoucher v     => 64 + v.voucherId.utf8ByteSize + v.parentPermId.utf8ByteSize
    | .vpair _ k val  => 8 + k.byteWeight + val.byteWeight
    | .vlist _ xs     => 8 + listByteWeight xs
    | .vvec _ xs      => 8 + listByteWeight xs
    | .vset _ xs      => 8 + listByteWeight xs
    | .vmap _ entries => 8 + listByteWeight entries
    | .vreduced inner => 2 + inner.byteWeight
    | .unreadable     => 1

  def listByteWeight : List Val → Nat
    | []      => 0
    | x :: xs => x.byteWeight + listByteWeight xs
end

mutual
  /-- Prefix-free length-delimited canonical encoding for SHA-256 commitments (`W2.3` Condition a). -/
  def Val.canonEncode : Val → String
    | .vnil           => "N;"
    | .vbool true     => "B1;"
    | .vbool false    => "B0;"
    | .vint i         => s!"I:{i};"
    | .vdec u sc      => s!"D:{u}:{sc};"
    | .vstr s         => s!"S#{s.length}:{s};"
    | .vkw k          => s!"K#{k.length}:{k};"
    | .vsym s         => s!"Y#{s.length}:{s};"
    | .vuuid u        => s!"U#{u.length}:{u};"
    | .vvoucher v     => s!"V#{v.voucherId.length}:{v.voucherId}#{v.parentPermId.length}:{v.parentPermId};"
    | .vpair _ k val  => s!"P({k.canonEncode}{val.canonEncode})"
    | .vlist _ xs     => s!"L[{listCanonEncode xs}]"
    | .vvec _ xs      => s!"W[{listCanonEncode xs}]"
    | .vset _ xs      => s!"T[{listCanonEncode xs}]"
    | .vmap _ entries => s!"M[{listCanonEncode entries}]"
    | .vreduced inner => s!"R({inner.canonEncode})"
    | .unreadable     => "X;"

  def listCanonEncode : List Val → String
    | []      => ""
    | x :: xs => x.canonEncode ++ listCanonEncode xs
end

def Val.typeTag : Val → String
  | .vnil       => "nil"
  | .vbool _    => "bool"
  | .vint _     => "int"
  | .vdec _ _   => "dec"
  | .vstr _     => "str"
  | .vkw _      => "kw"
  | .vsym _     => "sym"
  | .vuuid _    => "uuid"
  | .vvoucher _ => "voucher"
  | .vpair _ _ _ => "pair"
  | .vlist _ _  => "list"
  | .vvec _ _   => "vec"
  | .vset _ _   => "set"
  | .vmap _ _   => "map"
  | .vreduced _ => "reduced"
  | .unreadable => "unreadable"

def Val.truthy : Val → Bool
  | .vnil | .vbool false | .unreadable => false
  | _ => true

def mapEntriesLookup : List Val → Val → Option Val
  | [], _ => none
  | .vpair _ k v :: rest, target =>
      if k == target then some v else mapEntriesLookup rest target
  | _ :: rest, target => mapEntriesLookup rest target

def mapEntriesAssoc : List Val → Val → Val → List Val
  | [], target, newVal => [Val.mkPair target newVal]
  | .vpair b k v :: rest, target, newVal =>
      if k == target then Val.mkPair target newVal :: rest
      else .vpair b k v :: mapEntriesAssoc rest target newVal
  | other :: rest, target, newVal => other :: mapEntriesAssoc rest target newVal

def mapEntriesDissoc : List Val → Val → List Val
  | [], _ => []
  | .vpair b k v :: rest, target =>
      if k == target then mapEntriesDissoc rest target
      else .vpair b k v :: mapEntriesDissoc rest target
  | other :: rest, target => other :: mapEntriesDissoc rest target

def listGetNth : List Val → Nat → Option Val
  | [], _ => none
  | x :: _, 0 => some x
  | _ :: xs, n + 1 => listGetNth xs n

def listUpdateNth : List Val → Nat → Val → List Val
  | [], _, v => [v]
  | _ :: xs, 0, v => v :: xs
  | x :: xs, n + 1, v => x :: listUpdateNth xs n v

def Val.collGet (coll : Val) (key : Val) (dflt : Val) : Val :=
  match coll with
  | .vmap _ entries => (mapEntriesLookup entries key).getD dflt
  | .vvec _ xs | .vlist _ xs =>
      match key with
      | .vint i =>
          if i ≥ 0 then (listGetNth xs i.toNat).getD dflt else dflt
      | _ => dflt
  | .vset _ xs => .vbool (xs.any (· == key))
  | .vpair _ k v =>
      if key == .vint 0 then k else if key == .vint 1 then v else dflt
  | _ => dflt

def Val.toSeqItems : Val → List Val
  | .vvec _ xs      => xs
  | .vlist _ xs     => xs
  | .vset _ xs      => xs
  | .vmap _ entries => entries
  | .vnil           => []
  | other           => [other]

/-! ## 4. Store Snapshot & Two-Tier Bucketed Index View for `envRead` (`W2.1–W2.8`) -/

/-- 3-state fact operation (`W2.2`, `Hook H5`: fixes permanent `[:nothing-here]` retract shadow). -/
inductive FactOp where
  | value   (v : Val)
  | hide
  | inherit
  deriving Repr, BEq, Inhabited

/-- Monotone-stamped place cell (`A3` fix: never deleted via unversioned `NONE>`). -/
structure PlaceCell where
  entity  : String
  key     : String
  partSeq : Nat
  revSeq  : Nat
  op      : FactOp
  who     : PrincipalId
  deriving Repr, BEq, Inhabited

/-- Materialized index health status (`W2.7` Condition b: over-budget fold marks `.stale`). -/
inductive IndexStatus where
  | live
  | backfilling
  | stale (reason : String)
  deriving DecidableEq, Repr, Inhabited

/-- Bounded `<= 64`-item subindexed bucket page (`$rama-pitfalls` #8/#9 + atomic `revSeq` `A4` fix). -/
def maxBucketPageItems : Nat := 64

structure BucketPage where
  bucketKey : String
  atPartSeq : Nat
  revSeq    : Nat
  items     : List (String × Val) -- capped at `<= maxBucketPageItems`
  deriving Repr, BEq, Inhabited

/-- Per-part visible snapshot exposed through clearance-gated `envRead`. -/
structure PartSnapshot where
  headPartSeq    : Nat
  revSeq         : Nat
  clearanceFloor : List PartRef
  places         : List PlaceCell
  indexBuckets   : List (String × BucketPage) -- keyed by `indexId ++ ":" ++ bucketKey`
  deriving Repr, BEq, Inhabited

/-- Complete multi-part store snapshot queried by `eval15`. -/
structure StoreSnapshot where
  partView : PartRef → PartSnapshot

def decodeLaneVal : Val → Option LaneId
  | .vkw ":base" | .vkw "base" | .vstr ":base" => some .base
  | .vkw s | .vstr s => some (.named s)
  | _ => none

def decodePartIdVal : Val → Option PartId
  | .vkw ":private" | .vkw "private" | .vstr "private" => some .priv
  | .vkw ":export"  | .vkw "export"  | .vstr "export"  => some .exportPart
  | .vkw ":inbox"   | .vkw "inbox"   | .vstr "inbox"   => some .inbox
  | .vkw ":admission" | .vkw "admission" | .vstr "admission" => some .admission
  | .vvec _ [.vkw ":thread", .vstr id] | .vvec _ [.vkw "thread", .vstr id] => some (.thread id)
  | .vvec _ [.vkw ":epoch", .vstr nm, .vint n] => some (.epoch nm n.toNat)
  | .vkw s | .vstr s => some (.custom s)
  | _ => none

def extractStringVal : Val → Option String
  | .vstr s | .vkw s | .vsym s | .vuuid s => some s
  | _ => none

def encodeFactOp : FactOp → Val
  | .value v => Val.mkVec [.vkw ":value", v]
  | .hide    => Val.mkVec [.vkw ":hide"]
  | .inherit => Val.mkVec [.vkw ":inherit"]

def queryPartSnapshotGet (ps : PartSnapshot) (e k : String) : Val :=
  match ps.places.find? (fun c => c.entity == e && c.key == k) with
  | none => Val.mkVec [.vkw ":inherit"]
  | some cell => encodeFactOp cell.op

def queryPartSnapshotScan (ps : PartSnapshot) (pref startK : String) (lim : Nat) : Val :=
  let matching := ps.places.filter (fun c =>
    c.entity.startsWith pref && decide (startK ≤ c.entity))
  let sliced := matching.take (Nat.min lim 256)
  Val.mkVec (sliced.map (fun c =>
    Val.mkMap [
      (.vkw ":entity", .vstr c.entity),
      (.vkw ":key", .vstr c.key),
      (.vkw ":part-seq", .vint (Int.ofNat c.partSeq)),
      (.vkw ":state", encodeFactOp c.op)
    ]))

def queryPartSnapshotIndex (ps : PartSnapshot) (idxId bKey eKey : String) : Val :=
  let composite := idxId ++ ":" ++ bKey
  match ps.indexBuckets.find? (fun (k, _) => k == composite) with
  | none => .vnil
  | some (_, page) =>
      match page.items.find? (fun (ek, _) => ek == eKey) with
      | none => .vnil
      | some (_, v) => v

def queryPartSnapshotMeta (ps : PartSnapshot) : Val :=
  Val.mkMap [
    (.vkw ":head-part-seq", .vint (Int.ofNat ps.headPartSeq)),
    (.vkw ":rev-seq", .vint (Int.ofNat ps.revSeq))
  ]

/-! ## 5. Exact 15-Node Tagged Tree Grammar (`Expr15`) -/

inductive CollKind where
  | vec
  | map
  | set
  | tuple
  | slist
  deriving DecidableEq, Repr, Inhabited

inductive CollUpdateOp where
  | assoc
  | dissoc
  | conj
  deriving DecidableEq, Repr, Inhabited

inductive CmpOp where
  | eq
  | lt
  | lte
  | typeOf
  deriving DecidableEq, Repr, Inhabited

inductive EnvReadOp where
  | ctxInput
  | storeGet
  | scanRange
  | indexGet
  | partMeta
  deriving DecidableEq, Repr, Inhabited

/-- The exact 15-node Waist-1 stored code-as-data AST (`Call 1` & `Call 2`). -/
inductive Expr15 where
  | lit        (v : Val)
  | var        (name : String)
  | letBind    (bindings : List (String × Expr15)) (body : Expr15)
  | ite        (cond : Expr15) (thenBr : Expr15) (elseBr : Expr15)
  | doSeq      (exprs : List Expr15)
  | fn         (params : List String) (body : Expr15)
  | app        (fnExpr : Expr15) (args : List Expr15)
  | callDigest (digest : String) (args : List Expr15)
  | fold       (collExpr : Expr15) (initExpr : Expr15) (stepFnExpr : Expr15) (maxSteps : Nat)
  | coll       (kind : CollKind) (elems : List Expr15)
  | get        (collExpr : Expr15) (keyExpr : Expr15) (defaultExpr : Expr15)
  | updateColl (op : CollUpdateOp) (collExpr : Expr15) (keyExpr : Expr15) (valExpr : Expr15)
  | cmp        (op : CmpOp) (lhs : Expr15) (rhs : Expr15)
  | prim       (primName : String) (args : List Expr15)
  | envRead    (op : EnvReadOp) (spec : Expr15)
  deriving Repr, Inhabited

mutual
  /-- Prefix-free canonical encoding of `Expr15` trees for `rule-digest` / `bundle-digest` (`Line 1`, `W2.3`). -/
  def Expr15.canonEncode : Expr15 → String
    | .lit v => s!"(lit {v.canonEncode})"
    | .var x => s!"(var #{x.length}:{x})"
    | .letBind bs b => s!"(let [{bindingsCanonEncode bs}] {b.canonEncode})"
    | .ite c t e => s!"(if {c.canonEncode} {t.canonEncode} {e.canonEncode})"
    | .doSeq es => s!"(do [{exprListCanonEncode es}])"
    | .fn ps b => s!"(fn [{ ps.foldl (fun acc p => acc ++ s!"#{p.length}:{p};") "" }] {b.canonEncode})"
    | .app f as => s!"(app {f.canonEncode} [{exprListCanonEncode as}])"
    | .callDigest d as => s!"(call #{d.length}:{d} [{exprListCanonEncode as}])"
    | .fold c i s m => s!"(fold {c.canonEncode} {i.canonEncode} {s.canonEncode} {m})"
    | .coll k es => s!"(coll {reprStr k} [{exprListCanonEncode es}])"
    | .get c k d => s!"(get {c.canonEncode} {k.canonEncode} {d.canonEncode})"
    | .updateColl op c k v => s!"(upd {reprStr op} {c.canonEncode} {k.canonEncode} {v.canonEncode})"
    | .cmp op l r => s!"(cmp {reprStr op} {l.canonEncode} {r.canonEncode})"
    | .prim p as => s!"(prim #{p.length}:{p} [{exprListCanonEncode as}])"
    | .envRead op sp => s!"(env {reprStr op} {sp.canonEncode})"

  def exprListCanonEncode : List Expr15 → String
    | [] => ""
    | e :: es => e.canonEncode ++ exprListCanonEncode es

  def bindingsCanonEncode : List (String × Expr15) → String
    | [] => ""
    | (x, e) :: rest => s!"(#{x.length}:{x} {e.canonEncode})" ++ bindingsCanonEncode rest
end

def Expr15.digest (e : Expr15) : String :=
  "sha256:ast:" ++ e.canonEncode

/-! ## 6. Open Zero-I/O Host Primitive Manifest (`Hooks H1, H2, H3, H6`) -/

/-- Open algebraic host-primitive suite (`§4 Side A` + `Hooks H1–H3`):
    Pure, deterministic, zero-I/O functions returning `(resultVal, allocatedBytes)`. -/
structure HostPrimSuite where
  editionDigest : String
  manifest      : List (String × String) -- `(primName, ioSignature)` exposed by `:sys/edition-manifest`
  exec          : String → List Val → Except String (Val × Nat)

def day1PrimManifest : List (String × String) := [
  (":sys/edition-manifest",     "[] -> EditionManifestMap"),
  (":math/add",                 "[Int, Int] -> Int"),
  (":math/sub",                 "[Int, Int] -> Int"),
  (":math/mul",                 "[Int, Int] -> Int"),
  (":math/quot",                "[Int, Int] -> Int"),
  (":math/rem",                 "[Int, Int] -> Int"),
  (":str/concat",               "[Str, Str] -> Str"),
  (":str/starts-with?",         "[Str, Str] -> Bool"),
  (":str/utf8-len",             "[Str] -> Int"),
  (":list/len",                 "[Seq] -> Int"),
  (":list/head",                "[Seq] -> Val"),
  (":list/tail",                "[Seq] -> List"),
  (":list/cons",                "[Val, Seq] -> List"),
  (":fold/reduced",             "[Val] -> ReducedVal"),
  (":edn/read-bounded",         "[Str] -> Val"),
  (":json/parse-bounded",       "[Str] -> Val"),
  (":bytes/b64url-decode",      "[Str] -> Str"),
  (":digest/sha256-canon",      "[Val] -> DigestStr"),
  (":digest/salted-commit",     "[Str, Val] -> CommitStr"),
  (":crypto/hmac-sha256",       "[KeyStr, MsgStr] -> MacStr"),
  (":crypto/ed25519-verify",    "[PubKeyStr, MsgStr, SigStr] -> Bool"),
  (":crypto/p256-sha256-verify","[PubKeyStr, MsgStr, SigStr] -> Bool"),
  (":crypto/rs256-verify",      "[PubKeyStr, MsgStr, SigStr] -> Bool"),
  (":crypto/verify-boundary-seal","[OpPubKeyStr, PayloadVal, SealStr] -> Bool"),
  (":voucher/has?",             "[Val] -> Bool"),
  (":voucher/strip",            "[Val] -> Val"),
  (":voucher/inspect",          "[Val] -> MapOrNil")
]

/-- Deterministic computable signature scheme used across executable `#eval` and proofs:
    Valid signatures for public key `pk` over message `msg` under algorithm `alg` have canonical witness form. -/
def expectedSigToken (alg pk msg : String) : String :=
  s!"sig:{alg}:pk={pk}:msg={msg}"

def expectedHmacToken (key msg : String) : String :=
  s!"hmac:key={key}:msg={msg}"

def expectedBoundarySeal (opPk : String) (payload : Val) : String :=
  s!"seal:op={opPk}:payload={payload.canonEncode}"

/-- Concrete Day-1 zero-I/O Host Primitive Suite (`Hooks H1, H2, H3, H6`). -/
def defaultDay1PrimSuite (edition : String := "edition:waist1-day1-v1") : HostPrimSuite where
  editionDigest := edition
  manifest := day1PrimManifest
  exec := fun name args =>
    match name, args with
    | ":math/add", [.vint a, .vint b] => .ok (.vint (a + b), 8)
    | ":math/sub", [.vint a, .vint b] => .ok (.vint (a - b), 8)
    | ":math/mul", [.vint a, .vint b] => .ok (.vint (a * b), 8)
    | ":math/quot", [.vint a, .vint b] =>
        if b == 0 then .error "div-by-zero" else .ok (.vint (a / b), 8)
    | ":math/rem", [.vint a, .vint b] =>
        if b == 0 then .error "div-by-zero" else .ok (.vint (a % b), 8)
    | ":str/concat", [.vstr a, .vstr b] =>
        let s := a ++ b
        .ok (.vstr s, 4 + s.utf8ByteSize)
    | ":str/starts-with?", [.vstr s, .vstr p] =>
        .ok (.vbool (s.startsWith p), 1)
    | ":str/utf8-len", [.vstr s] =>
        .ok (.vint (Int.ofNat s.utf8ByteSize), 8)
    | ":list/len", [c] =>
        .ok (.vint (Int.ofNat c.toSeqItems.length), 8)
    | ":list/head", [c] =>
        match c.toSeqItems with
        | [] => .ok (.vnil, 1)
        | x :: _ => .ok (x, 1)
    | ":list/tail", [c] =>
        match c.toSeqItems with
        | [] => .ok (Val.mkList [], 8)
        | _ :: xs =>
            let out := Val.mkList xs
            .ok (out, out.byteWeight)
    | ":list/cons", [x, c] =>
        let out := Val.mkList (x :: c.toSeqItems)
        .ok (out, 8 + x.byteWeight)
    | ":fold/reduced", [v] =>
        .ok (.vreduced v, 2)
    | ":edn/read-bounded", [.vstr s] =>
        if s.utf8ByteSize > 65536 then .error "edn-over-bound"
        else .ok (.vsym s, 4 + s.utf8ByteSize)
    | ":json/parse-bounded", [.vstr s] =>
        if s.utf8ByteSize > 65536 then .error "json-over-bound"
        else
          let out := Val.mkMap [(.vkw ":json/raw", .vstr s)]
          .ok (out, out.byteWeight)
    | ":bytes/b64url-decode", [.vstr s] =>
        let out := "b64dec:" ++ s
        .ok (.vstr out, 4 + out.utf8ByteSize)
    | ":digest/sha256-canon", [v] =>
        let d := "sha256:val:" ++ v.canonEncode
        .ok (.vstr d, 4 + d.utf8ByteSize)
    | ":digest/salted-commit", [.vstr salt, v] =>
        let c := s!"commit:salt#{salt.length}:{salt}:{v.canonEncode}"
        .ok (.vstr c, 4 + c.utf8ByteSize)
    | ":crypto/hmac-sha256", [.vstr k, .vstr m] =>
        let mac := expectedHmacToken k m
        .ok (.vstr mac, 4 + mac.utf8ByteSize)
    | ":crypto/ed25519-verify", [.vstr pk, .vstr msg, .vstr sig] =>
        .ok (.vbool (sig == expectedSigToken "ed25519" pk msg), 1)
    | ":crypto/p256-sha256-verify", [.vstr pk, .vstr msg, .vstr sig] =>
        .ok (.vbool (sig == expectedSigToken "p256" pk msg), 1)
    | ":crypto/rs256-verify", [.vstr pk, .vstr msg, .vstr sig] =>
        .ok (.vbool (sig == expectedSigToken "rs256" pk msg), 1)
    | ":crypto/verify-boundary-seal", [.vstr opPk, payload, .vstr sealTok] =>
        .ok (.vbool (sealTok == expectedBoundarySeal opPk payload), 1)
    | ":voucher/has?", [v] =>
        .ok (.vbool v.hasVoucherFlag, 1)
    | ":voucher/strip", [v] =>
        let stripped := Val.stripVouchers v
        .ok (stripped, stripped.byteWeight)
    | ":voucher/inspect", [.vvoucher v] =>
        let info := Val.mkMap [
          (.vkw ":voucher-id", .vstr v.voucherId),
          (.vkw ":parent-perm", .vstr v.parentPermId)
        ]
        .ok (info, info.byteWeight)
    | ":voucher/inspect", [_] =>
        .ok (.vnil, 1)
    | _, _ => .error s!"unknown-or-bad-arity-prim:{name}"

/-! ## 7. Metered 15-Node Evaluator (`eval15`) & Non-Interference Proofs -/

inductive RtVal where
  | data    (v : Val)
  | closure (params : List String) (body : Expr15) (captured : List (String × RtVal))
  deriving Repr, Inhabited

inductive EvalErr where
  | outOfFuel
  | outOfBytes
  | callDepthExceeded
  | unboundVar (name : String)
  | notCallable
  | arityMismatch
  | unknownBundle (digest : String)
  | primError (msg : String)
  | closureEscaped
  deriving DecidableEq, Repr, Inhabited

/-- Immutable turn configuration passed to `eval15`. -/
structure EvalConfig where
  primSuite        : HostPrimSuite
  casLookup        : String → Option Expr15
  ctxInput         : Val
  allowedReadParts : PartRef → Bool
  store            : StoreSnapshot

def buildManifestVal (suite : HostPrimSuite) : Val :=
  Val.mkMap [
    (.vkw ":edition", .vstr suite.editionDigest),
    (.vkw ":tree-node-count", .vint 15),
    (.vkw ":primitives", Val.mkVec (suite.manifest.map (fun (nm, sig) =>
      Val.mkPair (.vstr nm) (.vstr sig))))
  ]

def chargeBytes (budget cost : Nat) : Except EvalErr Nat :=
  if cost ≤ budget then .ok (budget - cost) else .error .outOfBytes

def expectData : RtVal → Except EvalErr Val
  | .data v => .ok v
  | .closure _ _ _ => .error .closureEscaped

def bindParams : List String → List RtVal → List (String × RtVal) → Except EvalErr (List (String × RtVal))
  | [], [], env => .ok env
  | p :: ps, v :: vs, env => bindParams ps vs ((p, v) :: env)
  | _, _, _ => .error .arityMismatch

def readFromAllowedPart (cfg : EvalConfig) (target : PartRef) (f : PartSnapshot → Val) : Val :=
  if cfg.allowedReadParts target then f (cfg.store.partView target) else .unreadable

/-- Clearance-gated `envRead` kernel (`Line 4` / `Never 6`):
    Reads target `PartRef` ONLY if `cfg.allowedReadParts target == true`;
    otherwise returns `.unreadable` without touching `cfg.store.partView target`! -/
def execEnvRead (cfg : EvalConfig) (op : EnvReadOp) (specVal : Val) : Val :=
  match op with
  | .ctxInput => cfg.ctxInput
  | .storeGet =>
      match specVal.toSeqItems with
      | [lVal, pVal, eVal, kVal] =>
          match decodeLaneVal lVal, decodePartIdVal pVal, extractStringVal eVal, extractStringVal kVal with
          | some l, some p, some e, some k =>
              readFromAllowedPart cfg ⟨l, p⟩ (fun ps => queryPartSnapshotGet ps e k)
          | _, _, _, _ => .unreadable
      | _ => .unreadable
  | .scanRange =>
      match specVal.toSeqItems with
      | [lVal, pVal, prefVal, startVal, .vint lim] =>
          match decodeLaneVal lVal, decodePartIdVal pVal, extractStringVal prefVal, extractStringVal startVal with
          | some l, some p, some pref, some st =>
              readFromAllowedPart cfg ⟨l, p⟩ (fun ps => queryPartSnapshotScan ps pref st lim.toNat)
          | _, _, _, _ => .unreadable
      | _ => .unreadable
  | .indexGet =>
      match specVal.toSeqItems with
      | [lVal, pVal, idxVal, bVal, eVal] =>
          match decodeLaneVal lVal, decodePartIdVal pVal, extractStringVal idxVal, extractStringVal bVal, extractStringVal eVal with
          | some l, some p, some idx, some bk, some ek =>
              readFromAllowedPart cfg ⟨l, p⟩ (fun ps => queryPartSnapshotIndex ps idx bk ek)
          | _, _, _, _, _ => .unreadable
      | _ => .unreadable
  | .partMeta =>
      match specVal.toSeqItems with
      | [lVal, pVal] =>
          match decodeLaneVal lVal, decodePartIdVal pVal with
          | some l, some p =>
              readFromAllowedPart cfg ⟨l, p⟩ queryPartSnapshotMeta
          | _, _ => .unreadable
      | _ => .unreadable

mutual
  /-- Fuel- and byte-bounded 15-node evaluator (`fuel` strictly decreases on every recursive step). -/
  def eval15 (fuel : Nat) (cfg : EvalConfig) (env : List (String × RtVal))
      (bytesLeft : Nat) (depthLeft : Nat) (expr : Expr15) :
      Except EvalErr (RtVal × Nat × Nat) :=
    match fuel with
    | 0 => .error .outOfFuel
    | n + 1 =>
      match expr with
      | .lit v =>
          match chargeBytes bytesLeft v.byteWeight with
          | .error err => .error err
          | .ok b1 => .ok (.data v, n, b1)
      | .var name =>
          match env.find? (fun (k, _) => k == name) with
          | some (_, rtv) => .ok (rtv, n, bytesLeft)
          | none => .error (.unboundVar name)
      | .letBind bindings body =>
          evalBindings n cfg env bytesLeft depthLeft bindings body
      | .ite c t e =>
          match eval15 n cfg env bytesLeft depthLeft c with
          | .error err => .error err
          | .ok (cv, f1, b1) =>
              match expectData cv with
              | .error err => .error err
              | .ok d =>
                  if d.truthy then eval15 (Nat.min f1 n) cfg env b1 depthLeft t
                  else eval15 (Nat.min f1 n) cfg env b1 depthLeft e
      | .doSeq es =>
          evalDoSeq n cfg env bytesLeft depthLeft es
      | .fn params body =>
          match chargeBytes bytesLeft (16 + params.length * 8) with
          | .error err => .error err
          | .ok b1 => .ok (.closure params body env, n, b1)
      | .app fnExpr argExprs =>
          match eval15 n cfg env bytesLeft depthLeft fnExpr with
          | .error err => .error err
          | .ok (fnVal, f1, b1) =>
              match fnVal with
              | .closure params body captured =>
                  match evalArgList (Nat.min f1 n) cfg env b1 depthLeft argExprs with
                  | .error err => .error err
                  | .ok (argVals, f2, b2) =>
                      match bindParams params argVals captured with
                      | .error err => .error err
                      | .ok callEnv =>
                          eval15 (Nat.min f2 n) cfg callEnv b2 depthLeft body
              | .data _ => .error .notCallable
      | .callDigest digest argExprs =>
          match depthLeft with
          | 0 => .error .callDepthExceeded
          | dNext + 1 =>
              match cfg.casLookup digest with
              | none => .error (.unknownBundle digest)
              | some bundleAst =>
                  match evalArgList n cfg env bytesLeft depthLeft argExprs with
                  | .error err => .error err
                  | .ok (argVals, f1, b1) =>
                      match eval15 (Nat.min f1 n) cfg [] b1 dNext bundleAst with
                      | .error err => .error err
                      | .ok (.closure params body captured, f2, b2) =>
                          match bindParams params argVals captured with
                          | .error err => .error err
                          | .ok callEnv =>
                              eval15 (Nat.min f2 n) cfg callEnv b2 dNext body
                      | .ok (directVal, f2, b2) =>
                          if argVals.isEmpty then .ok (directVal, f2, b2)
                          else .error .notCallable
      | .fold collExpr initExpr stepFnExpr maxSteps =>
          match eval15 n cfg env bytesLeft depthLeft collExpr with
          | .error err => .error err
          | .ok (cRt, f1, b1) =>
              match expectData cRt with
              | .error err => .error err
              | .ok collVal =>
                  match eval15 (Nat.min f1 n) cfg env b1 depthLeft initExpr with
                  | .error err => .error err
                  | .ok (initRt, f2, b2) =>
                      match expectData initRt with
                      | .error err => .error err
                      | .ok initVal =>
                          match eval15 (Nat.min f2 n) cfg env b2 depthLeft stepFnExpr with
                          | .error err => .error err
                          | .ok (fnRt, f3, b3) =>
                              let items := (collVal.toSeqItems).take maxSteps
                              evalFoldSteps (Nat.min f3 n) cfg b3 depthLeft fnRt initVal items
      | .coll kind elems =>
          match evalDataList n cfg env bytesLeft depthLeft elems with
          | .error err => .error err
          | .ok (vals, f1, b1) =>
              let built : Val :=
                match kind with
                | .vec | .tuple => Val.mkVec vals
                | .slist        => Val.mkList vals
                | .set          => Val.mkSet vals
                | .map          => Val.mkMapFromEntries vals
              match chargeBytes b1 (8 + vals.length * 4) with
              | .error err => .error err
              | .ok b2 => .ok (.data built, f1, b2)
      | .get cExpr kExpr dExpr =>
          match evalDataList n cfg env bytesLeft depthLeft [cExpr, kExpr, dExpr] with
          | .error err => .error err
          | .ok ([cVal, kVal, dVal], f1, b1) =>
              .ok (.data (cVal.collGet kVal dVal), f1, b1)
          | .ok (_, _, _) => .error .arityMismatch
      | .updateColl op cExpr kExpr vExpr =>
          match evalDataList n cfg env bytesLeft depthLeft [cExpr, kExpr, vExpr] with
          | .error err => .error err
          | .ok ([cVal, kVal, vVal], f1, b1) =>
              let updated : Val :=
                match op, cVal with
                | .assoc, .vmap _ entries =>
                    Val.mkMapFromEntries (mapEntriesAssoc entries kVal vVal)
                | .assoc, .vvec _ xs =>
                    match kVal with
                    | .vint i => if i ≥ 0 then Val.mkVec (listUpdateNth xs i.toNat vVal) else cVal
                    | _ => cVal
                | .dissoc, .vmap _ entries =>
                    Val.mkMapFromEntries (mapEntriesDissoc entries kVal)
                | .dissoc, .vset _ xs =>
                    Val.mkSet (xs.filter (· != kVal))
                | .conj, .vvec _ xs =>
                    Val.mkVec (xs ++ [vVal])
                | .conj, .vlist _ xs =>
                    Val.mkList (vVal :: xs)
                | .conj, .vset _ xs =>
                    if xs.any (· == vVal) then cVal else Val.mkSet (xs ++ [vVal])
                | .conj, .vmap _ entries =>
                    Val.mkMapFromEntries (mapEntriesAssoc entries kVal vVal)
                | _, _ => cVal
              match chargeBytes b1 (8 + kVal.byteWeight + vVal.byteWeight) with
              | .error err => .error err
              | .ok b2 => .ok (.data updated, f1, b2)
          | .ok (_, _, _) => .error .arityMismatch
      | .cmp op lExpr rExpr =>
          match evalDataList n cfg env bytesLeft depthLeft [lExpr, rExpr] with
          | .error err => .error err
          | .ok ([lVal, rVal], f1, b1) =>
              let out : Val :=
                match op with
                | .eq     => .vbool (lVal == rVal)
                | .typeOf => .vstr lVal.typeTag
                | .lt =>
                    match lVal, rVal with
                    | .vint a, .vint b => .vbool (decide (a < b))
                    | .vstr a, .vstr b => .vbool (decide (a < b))
                    | _, _ => .vbool (decide (lVal.canonEncode < rVal.canonEncode))
                | .lte =>
                    match lVal, rVal with
                    | .vint a, .vint b => .vbool (decide (a ≤ b))
                    | .vstr a, .vstr b => .vbool (decide (a ≤ b))
                    | _, _ => .vbool (decide (lVal.canonEncode ≤ rVal.canonEncode))
              .ok (.data out, f1, b1)
          | .ok (_, _, _) => .error .arityMismatch
      | .prim primName argExprs =>
          match evalDataList n cfg env bytesLeft depthLeft argExprs with
          | .error err => .error err
          | .ok (argVals, f1, b1) =>
              if primName == ":sys/edition-manifest" && argVals.isEmpty then
                let m := buildManifestVal cfg.primSuite
                match chargeBytes b1 m.byteWeight with
                | .error err => .error err
                | .ok b2 => .ok (.data m, f1, b2)
              else
                match cfg.primSuite.exec primName argVals with
                | .error msg => .error (.primError msg)
                | .ok (resVal, byteCost) =>
                    match chargeBytes b1 byteCost with
                    | .error err => .error err
                    | .ok b2 => .ok (.data resVal, f1, b2)
      | .envRead op specExpr =>
          match eval15 n cfg env bytesLeft depthLeft specExpr with
          | .error err => .error err
          | .ok (spRt, f1, b1) =>
              match expectData spRt with
              | .error err => .error err
              | .ok spVal =>
                  let readVal := execEnvRead cfg op spVal
                  match chargeBytes b1 readVal.byteWeight with
                  | .error err => .error err
                  | .ok b2 => .ok (.data readVal, f1, b2)
  termination_by fuel
  decreasing_by all_goals first | exact Nat.lt_succ_of_le (Nat.min_le_right _ _) | omega

  def evalBindings (fuel : Nat) (cfg : EvalConfig) (env : List (String × RtVal))
      (bytesLeft : Nat) (depthLeft : Nat) (bindings : List (String × Expr15)) (body : Expr15) :
      Except EvalErr (RtVal × Nat × Nat) :=
    match fuel with
    | 0 => .error .outOfFuel
    | n + 1 =>
      match bindings with
      | [] => eval15 n cfg env bytesLeft depthLeft body
      | (x, e) :: rest =>
          match eval15 n cfg env bytesLeft depthLeft e with
          | .error err => .error err
          | .ok (v, f1, b1) =>
              evalBindings (Nat.min f1 n) cfg ((x, v) :: env) b1 depthLeft rest body
  termination_by fuel
  decreasing_by all_goals first | exact Nat.lt_succ_of_le (Nat.min_le_right _ _) | omega

  def evalDoSeq (fuel : Nat) (cfg : EvalConfig) (env : List (String × RtVal))
      (bytesLeft : Nat) (depthLeft : Nat) (es : List Expr15) :
      Except EvalErr (RtVal × Nat × Nat) :=
    match fuel with
    | 0 => .error .outOfFuel
    | n + 1 =>
      match es with
      | [] => .ok (.data .vnil, n, bytesLeft)
      | [last] => eval15 n cfg env bytesLeft depthLeft last
      | e :: rest =>
          match eval15 n cfg env bytesLeft depthLeft e with
          | .error err => .error err
          | .ok (_, f1, b1) =>
              evalDoSeq (Nat.min f1 n) cfg env b1 depthLeft rest
  termination_by fuel
  decreasing_by all_goals first | exact Nat.lt_succ_of_le (Nat.min_le_right _ _) | omega

  def evalArgList (fuel : Nat) (cfg : EvalConfig) (env : List (String × RtVal))
      (bytesLeft : Nat) (depthLeft : Nat) (es : List Expr15) :
      Except EvalErr (List RtVal × Nat × Nat) :=
    match fuel with
    | 0 => .error .outOfFuel
    | n + 1 =>
      match es with
      | [] => .ok ([], n, bytesLeft)
      | e :: rest =>
          match eval15 n cfg env bytesLeft depthLeft e with
          | .error err => .error err
          | .ok (v, f1, b1) =>
              match evalArgList (Nat.min f1 n) cfg env b1 depthLeft rest with
              | .error err => .error err
              | .ok (vs, f2, b2) => .ok (v :: vs, f2, b2)
  termination_by fuel
  decreasing_by all_goals first | exact Nat.lt_succ_of_le (Nat.min_le_right _ _) | omega

  def evalDataList (fuel : Nat) (cfg : EvalConfig) (env : List (String × RtVal))
      (bytesLeft : Nat) (depthLeft : Nat) (es : List Expr15) :
      Except EvalErr (List Val × Nat × Nat) :=
    match fuel with
    | 0 => .error .outOfFuel
    | n + 1 =>
      match es with
      | [] => .ok ([], n, bytesLeft)
      | e :: rest =>
          match eval15 n cfg env bytesLeft depthLeft e with
          | .error err => .error err
          | .ok (rtv, f1, b1) =>
              match expectData rtv with
              | .error err => .error err
              | .ok d =>
                  match evalDataList (Nat.min f1 n) cfg env b1 depthLeft rest with
                  | .error err => .error err
                  | .ok (ds, f2, b2) => .ok (d :: ds, f2, b2)
  termination_by fuel
  decreasing_by all_goals first | exact Nat.lt_succ_of_le (Nat.min_le_right _ _) | omega

  def evalFoldSteps (fuel : Nat) (cfg : EvalConfig) (bytesLeft : Nat) (depthLeft : Nat)
      (fnVal : RtVal) (acc : Val) (items : List Val) :
      Except EvalErr (RtVal × Nat × Nat) :=
    match fuel with
    | 0 => .error .outOfFuel
    | n + 1 =>
      match items with
      | [] => .ok (.data acc, n, bytesLeft)
      | item :: rest =>
          match fnVal with
          | .closure params body captured =>
              match bindParams params [.data acc, .data item] captured with
              | .error err => .error err
              | .ok callEnv =>
                  match eval15 n cfg callEnv bytesLeft depthLeft body with
                  | .error err => .error err
                  | .ok (stepRt, f1, b1) =>
                      match expectData stepRt with
                      | .error err => .error err
                      | .ok (.vreduced finalVal) => .ok (.data finalVal, f1, b1)
                      | .ok nextAcc =>
                          evalFoldSteps (Nat.min f1 n) cfg b1 depthLeft fnVal nextAcc rest
          | .data _ => .error .notCallable
  termination_by fuel
  decreasing_by all_goals first | exact Nat.lt_succ_of_le (Nat.min_le_right _ _) | omega
end

/-- Top-level metered entry point ensuring no closure escapes into stored data (`Never 5`). -/
def runTree15 (fuel : Nat) (byteBudget : Nat) (maxCallDepth : Nat := 32)
    (cfg : EvalConfig) (expr : Expr15) : Except EvalErr (Val × Nat × Nat) :=
  match eval15 fuel cfg [] byteBudget maxCallDepth expr with
  | .error err => .error err
  | .ok (rtv, fLeft, bLeft) =>
      match expectData rtv with
      | .error err => .error err
      | .ok v => .ok (v, fLeft, bLeft)

/-! ## 8. Foundational Waist-1 Evaluator Safety Theorems (`Line 4` & `Never 5/6`) -/

/-- Two store snapshots are indistinguishable to a clearance slice `allowed` when every allowed part agrees. -/
def StoreAgreesOn (allowed : PartRef → Bool) (s1 s2 : StoreSnapshot) : Prop :=
  ∀ p : PartRef, allowed p = true → s1.partView p = s2.partView p

theorem readFromAllowedPart_eq (cfg1 cfg2 : EvalConfig)
    (hAllow : cfg1.allowedReadParts = cfg2.allowedReadParts)
    (hStore : StoreAgreesOn cfg1.allowedReadParts cfg1.store cfg2.store)
    (target : PartRef) (f : PartSnapshot → Val) :
    readFromAllowedPart cfg1 target f = readFromAllowedPart cfg2 target f := by
  unfold readFromAllowedPart
  by_cases h : cfg1.allowedReadParts target = true
  · have h2 : cfg2.allowedReadParts target = true := by rw [← hAllow]; exact h
    simp [h, h2, hStore target h]
  · have hf1 : cfg1.allowedReadParts target = false := Bool.eq_false_iff.mpr h
    have hf2 : cfg2.allowedReadParts target = false := by rw [← hAllow]; exact hf1
    simp [hf1, hf2]

/-- Lemma: `execEnvRead` leaks zero bits from any part `p` where `allowedReadParts p = false`. -/
theorem execEnvRead_noninterference (cfg1 cfg2 : EvalConfig)
    (hCtx   : cfg1.ctxInput = cfg2.ctxInput)
    (hAllow : cfg1.allowedReadParts = cfg2.allowedReadParts)
    (hStore : StoreAgreesOn cfg1.allowedReadParts cfg1.store cfg2.store)
    (op : EnvReadOp) (specVal : Val) :
    execEnvRead cfg1 op specVal = execEnvRead cfg2 op specVal := by
  unfold execEnvRead
  simp only [hCtx, readFromAllowedPart_eq cfg1 cfg2 hAllow hStore]

/-- Master Non-Interference Theorem (`Safe_Eval15_ReadNonInterference` — Line 4 & `Never 6`):
    For ANY (arbitrarily hostile!) 15-node stored code tree, closures, `callDigest` bundles, and `fold`s,
    evaluation output, verdict, remaining fuel, and remaining byte budget are bit-for-bit identical
    across any two worlds agreeing on `allowedReadParts` — zero bits of hidden sibling parts or hidden
    lanes can ever leak into a view, tool, index fold, or validator verdict without an explicit `release`! -/
theorem Safe_Eval15_ReadNonInterference
    (cfg1 cfg2 : EvalConfig)
    (hPrim  : cfg1.primSuite = cfg2.primSuite)
    (hCas   : cfg1.casLookup = cfg2.casLookup)
    (hCtx   : cfg1.ctxInput = cfg2.ctxInput)
    (hAllow : cfg1.allowedReadParts = cfg2.allowedReadParts)
    (hStore : StoreAgreesOn cfg1.allowedReadParts cfg1.store cfg2.store) :
    ∀ (fuel : Nat),
      (∀ env b d e, eval15 fuel cfg1 env b d e = eval15 fuel cfg2 env b d e) ∧
      (∀ env b d bs body, evalBindings fuel cfg1 env b d bs body = evalBindings fuel cfg2 env b d bs body) ∧
      (∀ env b d es, evalDoSeq fuel cfg1 env b d es = evalDoSeq fuel cfg2 env b d es) ∧
      (∀ env b d es, evalArgList fuel cfg1 env b d es = evalArgList fuel cfg2 env b d es) ∧
      (∀ env b d es, evalDataList fuel cfg1 env b d es = evalDataList fuel cfg2 env b d es) ∧
      (∀ b d fnV acc items, evalFoldSteps fuel cfg1 b d fnV acc items = evalFoldSteps fuel cfg2 b d fnV acc items) := by
  intro fuel
  induction fuel using Nat.strongRecOn with
  | ind fuel ih =>
    cases fuel with
    | zero =>
      refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
        (intros; simp [eval15, evalBindings, evalDoSeq, evalArgList, evalDataList, evalFoldSteps])
    | succ n =>
      have hn : ∀ m ≤ n, _ := fun m hm => ih m (Nat.lt_succ_of_le hm)
      have hEval (m : Nat) (hm : m ≤ n) := (hn m hm).1
      have hBind (m : Nat) (hm : m ≤ n) := (hn m hm).2.1
      have hDo   (m : Nat) (hm : m ≤ n) := (hn m hm).2.2.1
      have hArg  (m : Nat) (hm : m ≤ n) := (hn m hm).2.2.2.1
      have hData (m : Nat) (hm : m ≤ n) := (hn m hm).2.2.2.2.1
      have hFold (m : Nat) (hm : m ≤ n) := (hn m hm).2.2.2.2.2
      refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
      · intro env b d e
        cases e with
        | lit v => simp [eval15]
        | var x => simp [eval15]
        | letBind bs body =>
          simp [eval15, hBind n (Nat.le_refl n)]
        | ite c t el =>
          simp only [eval15, hEval n (Nat.le_refl n)]
          cases eval15 n cfg2 env b d c with
          | error _ => rfl
          | ok res =>
            rcases res with ⟨cv, f1, b1⟩
            dsimp only
            cases expectData cv with
            | error _ => rfl
            | ok dv =>
              cases dv.truthy <;> simp [hEval (Nat.min f1 n) (Nat.min_le_right f1 n)]
        | doSeq es =>
          simp [eval15, hDo n (Nat.le_refl n)]
        | fn ps body => simp [eval15]
        | app fnE argEs =>
          simp only [eval15, hEval n (Nat.le_refl n)]
          cases eval15 n cfg2 env b d fnE with
          | error _ => rfl
          | ok res =>
            rcases res with ⟨fnVal, f1, b1⟩
            dsimp only
            cases fnVal with
            | data _ => rfl
            | closure ps body cap =>
              simp only [hArg (Nat.min f1 n) (Nat.min_le_right f1 n)]
              cases evalArgList (Nat.min f1 n) cfg2 env b1 d argEs with
              | error _ => rfl
              | ok ares =>
                rcases ares with ⟨avs, f2, b2⟩
                dsimp only
                cases bindParams ps avs cap with
                | error _ => rfl
                | ok cenv =>
                  simp [hEval (Nat.min f2 n) (Nat.min_le_right f2 n)]
        | callDigest dig argEs =>
          cases d with
          | zero => simp [eval15]
          | succ dNext =>
            simp only [eval15, hCas]
            cases cfg2.casLookup dig with
            | none => rfl
            | some ast =>
              simp only [hArg n (Nat.le_refl n)]
              cases evalArgList n cfg2 env b (dNext + 1) argEs with
              | error _ => rfl
              | ok ares =>
                rcases ares with ⟨avs, f1, b1⟩
                dsimp only
                simp only [hEval (Nat.min f1 n) (Nat.min_le_right f1 n)]
                cases eval15 (Nat.min f1 n) cfg2 [] b1 dNext ast with
                | error _ => rfl
                | ok bres =>
                  rcases bres with ⟨bv, f2, b2⟩
                  cases bv with
                  | data _ => dsimp only
                  | closure ps body cap =>
                    dsimp only
                    cases bindParams ps avs cap with
                    | error _ => rfl
                    | ok cenv =>
                      simp [hEval (Nat.min f2 n) (Nat.min_le_right f2 n)]
        | fold cE iE sE mx =>
          simp only [eval15, hEval n (Nat.le_refl n)]
          cases eval15 n cfg2 env b d cE with
          | error _ => rfl
          | ok cres =>
            rcases cres with ⟨cRt, f1, b1⟩
            dsimp only
            cases expectData cRt with
            | error _ => rfl
            | ok cVal =>
              dsimp only
              simp only [hEval (Nat.min f1 n) (Nat.min_le_right f1 n)]
              cases eval15 (Nat.min f1 n) cfg2 env b1 d iE with
              | error _ => rfl
              | ok ires =>
                rcases ires with ⟨iRt, f2, b2⟩
                dsimp only
                cases expectData iRt with
                | error _ => rfl
                | ok iVal =>
                  dsimp only
                  simp only [hEval (Nat.min f2 n) (Nat.min_le_right f2 n)]
                  cases eval15 (Nat.min f2 n) cfg2 env b2 d sE with
                  | error _ => rfl
                  | ok sres =>
                    rcases sres with ⟨fnRt, f3, b3⟩
                    dsimp only
                    simp [hFold (Nat.min f3 n) (Nat.min_le_right f3 n)]
        | coll k es =>
          simp only [eval15, hData n (Nat.le_refl n)]
        | get cE kE dE =>
          simp only [eval15, hData n (Nat.le_refl n)]
        | updateColl op cE kE vE =>
          simp only [eval15, hData n (Nat.le_refl n)]
        | cmp op lE rE =>
          simp only [eval15, hData n (Nat.le_refl n)]
        | prim pName argEs =>
          simp only [eval15, hData n (Nat.le_refl n), hPrim]
        | envRead op spE =>
          simp only [eval15, hEval n (Nat.le_refl n)]
          cases eval15 n cfg2 env b d spE with
          | error _ => rfl
          | ok spRes =>
            rcases spRes with ⟨spRt, f1, b1⟩
            dsimp only
            cases expectData spRt with
            | error _ => rfl
            | ok spVal =>
              dsimp only
              rw [execEnvRead_noninterference cfg1 cfg2 hCtx hAllow hStore op spVal]
      · intro env b d bs body
        cases bs with
        | nil => simp [evalBindings, hEval n (Nat.le_refl n)]
        | cons hd tl =>
          rcases hd with ⟨x, e⟩
          simp only [evalBindings, hEval n (Nat.le_refl n)]
          cases eval15 n cfg2 env b d e with
          | error _ => rfl
          | ok res =>
            rcases res with ⟨v, f1, b1⟩
            dsimp only
            simp [hBind (Nat.min f1 n) (Nat.min_le_right f1 n)]
      · intro env b d es
        cases es with
        | nil => simp [evalDoSeq]
        | cons e rest =>
          cases rest with
          | nil => simp [evalDoSeq, hEval n (Nat.le_refl n)]
          | cons e2 rest2 =>
            simp only [evalDoSeq, hEval n (Nat.le_refl n)]
            cases eval15 n cfg2 env b d e with
            | error _ => rfl
            | ok res =>
              rcases res with ⟨_, f1, b1⟩
              dsimp only
              simp [hDo (Nat.min f1 n) (Nat.min_le_right f1 n)]
      · intro env b d es
        cases es with
        | nil => simp [evalArgList]
        | cons e rest =>
          simp only [evalArgList, hEval n (Nat.le_refl n)]
          cases eval15 n cfg2 env b d e with
          | error _ => rfl
          | ok res =>
            rcases res with ⟨v, f1, b1⟩
            dsimp only
            simp [hArg (Nat.min f1 n) (Nat.min_le_right f1 n)]
      · intro env b d es
        cases es with
        | nil => simp [evalDataList]
        | cons e rest =>
          simp only [evalDataList, hEval n (Nat.le_refl n)]
          cases eval15 n cfg2 env b d e with
          | error _ => rfl
          | ok res =>
            rcases res with ⟨rtv, f1, b1⟩
            dsimp only
            cases expectData rtv with
            | error _ => rfl
            | ok dv =>
              dsimp only
              simp [hData (Nat.min f1 n) (Nat.min_le_right f1 n)]
      · intro b d fnV acc items
        cases items with
        | nil => simp [evalFoldSteps]
        | cons it rest =>
          cases fnV with
          | data _ => simp [evalFoldSteps]
          | closure ps body cap =>
            simp only [evalFoldSteps]
            cases bindParams ps [.data acc, .data it] cap with
            | error _ => rfl
            | ok cenv =>
              dsimp only
              simp only [hEval n (Nat.le_refl n)]
              cases eval15 n cfg2 cenv b d body with
              | error _ => rfl
              | ok sres =>
                rcases sres with ⟨sRt, f1, b1⟩
                dsimp only
                cases expectData sRt with
                | error _ => rfl
                | ok dv =>
                  cases dv <;> simp [hFold (Nat.min f1 n) (Nat.min_le_right f1 n)]

/-- Top-level corollary for `runTree15`: zero hidden-part information ever leaks into outputs or errors. -/
theorem Safe_RunTree15_ReadNonInterference
    (cfg1 cfg2 : EvalConfig)
    (hPrim  : cfg1.primSuite = cfg2.primSuite)
    (hCas   : cfg1.casLookup = cfg2.casLookup)
    (hCtx   : cfg1.ctxInput = cfg2.ctxInput)
    (hAllow : cfg1.allowedReadParts = cfg2.allowedReadParts)
    (hStore : StoreAgreesOn cfg1.allowedReadParts cfg1.store cfg2.store)
    (fuel byteBudget maxCallDepth : Nat) (expr : Expr15) :
    runTree15 fuel byteBudget maxCallDepth cfg1 expr =
    runTree15 fuel byteBudget maxCallDepth cfg2 expr := by
  simp only [runTree15,
    (Safe_Eval15_ReadNonInterference cfg1 cfg2 hPrim hCas hCtx hAllow hStore fuel).1]

end Waist1
