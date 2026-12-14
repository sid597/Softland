/-
  Waist2/Env.lean
  Value domain (with first-class opaque capability vouchers aligned to Waist 1's
  `(targetLane, targetPart, rights, leaseUntil)` shape and `valSize` metering),
  Waist-1 HostHook interface, WorldState, Line-4 uniform per-(lane, part)
  clearance ReadView projection (strictly isolating `Refused` acts and scoping
  every lookup by `(lane, part, slot)`), and deterministic prefix-free digest.

  Pure Lean 4 (no Mathlib, no axioms, no sorry).
-/

namespace Waist2

/-- First-class capability voucher payload carried inside `Val.voucher`.
    Aligned with Waist 1's `Voucher` (`targetLane`, `targetPart`, `rights`,
    `leaseUntil`, `singleUse`). Pure untrusted AST programs have NO constructor
    opcode to forge a `Val.voucher`; they can only inspect its tag
    (`tagOf` -> `"voucher"`), strip it in tree walks, or unpack its fields
    locally via `HostHook.inspectVoucher`. -/
structure VoucherData where
  id         : String
  targetLane : String
  targetPart : String
  rights     : List String
  leaseUntil : Nat
  singleUse  : Bool
  deriving DecidableEq, Repr

/-- Core tagged-tree value domain.
    Binary `pair` + `nil` encodes lists, records, maps, and AST trees cleanly
    with automatic structural `DecidableEq` and simple structural induction. -/
inductive Val where
  | nil     : Val
  | bool    : Bool → Val
  | nat     : Nat → Val
  | str     : String → Val
  | pair    : Val → Val → Val
  | voucher : VoucherData → Val
  deriving DecidableEq, Repr

namespace Val

/-- Runtime value tag inspected by core opcode `Expr.tagOf`. -/
def tagName : Val → String
  | .nil       => "nil"
  | .bool _    => "bool"
  | .nat _     => "nat"
  | .str _     => "str"
  | .pair _ _  => "pair"
  | .voucher _ => "voucher"

/-- Structural / serialized byte-cost size of a `Val` (always `≥ 1`).
    Used by `TreeEval` to enforce `byteBudget` and size-proportional fuel costs
    on `pair`, `eq`, and `HostHook` operations (closing `O(k)`-fuel `2^k` bombs). -/
def valSize : Val → Nat
  | .nil        => 1
  | .bool _     => 1
  | .nat _      => 1
  | .str s      => 1 + s.length
  | .pair a b   => 1 + valSize a + valSize b
  | .voucher vd =>
      1 + vd.id.length + vd.targetLane.length + vd.targetPart.length + vd.rights.length

theorem valSize_pos (v : Val) : 1 ≤ v.valSize := by
  cases v with
  | nil | bool _ | nat _ => exact Nat.le_refl 1
  | str _ => simp only [valSize]; omega
  | pair _ _ => simp only [valSize]; omega
  | voucher _ => simp only [valSize]; omega

/-- Leaf count of a `Val` tree (used for exponential blowup contrast theorems). -/
def leaves : Val → Nat
  | .pair a b => leaves a + leaves b
  | _         => 1

theorem leaves_le_valSize (v : Val) : v.leaves ≤ v.valSize := by
  induction v with
  | pair a b iha ihb => simp [leaves, valSize]; omega
  | nil | bool _ | nat _ | str _ => simp [leaves, valSize]
  | voucher _ => simp [leaves, valSize]; omega

/-- Encode a Lean `List Val` as a right-nested `pair`/`nil` list. -/
def ofList : List Val → Val
  | []      => .nil
  | x :: xs => .pair x (ofList xs)

/-- Decode a right-nested `pair`/`nil` list back into `Option (List Val)`. -/
def toList : Val → Option (List Val)
  | .nil        => some []
  | .pair x xs  => (toList xs).map (x :: ·)
  | _           => none

theorem toList_ofList (xs : List Val) : toList (ofList xs) = some xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [ofList, toList, ih]

/-- Encode a list of strings as a `Val` list. -/
def ofStrList (xs : List String) : Val :=
  ofList (xs.map Val.str)

/-- Tagged 2-tuple `(tag . payload)`. -/
def tagged (t : String) (payload : Val) : Val :=
  .pair (.str t) payload

/-- Canonical `(lane, (part, slot))` scoped key for Line-4 `readSlice` lookups.
    Prevents cross-lane and cross-part key-space shadowing (`W2-1`). -/
def scopedKey (lane part : String) (slot : Val) : Val :=
  .pair (.str lane) (.pair (.str part) slot)

/-- Unpack `VoucherData` into a plain `Val` tuple:
    `(id . (targetLane . (targetPart . (rights . (leaseUntil . singleUse)))))`. -/
def ofVoucherData (vd : VoucherData) : Val :=
  .pair (.str vd.id)
    (.pair (.str vd.targetLane)
      (.pair (.str vd.targetPart)
        (.pair (ofStrList vd.rights)
          (.pair (.nat vd.leaseUntil) (.bool vd.singleUse)))))

/-- Structural predicate: does a `Val` contain any `Val.voucher` anywhere? -/
def containsVoucher : Val → Bool
  | .voucher _ => true
  | .pair a b  => containsVoucher a || containsVoucher b
  | _          => false

/-- Structural tree-walk weight: exact number of iterations needed by the
    stack-based W2.3 voucher-stripping AST program. -/
def walkWeight : Val → Nat
  | .pair a b => 2 + walkWeight a + walkWeight b
  | _         => 1

theorem walkWeight_pos (v : Val) : 0 < walkWeight v := by
  cases v <;> simp [walkWeight] <;> omega

/-- Pure Lean specification of voucher stripping (used to state exactness of
    the `eval`-executed W2.3 AST program). -/
def stripVouchersSpec : Val → Val
  | .voucher _ => .nil
  | .pair a b  => .pair (stripVouchersSpec a) (stripVouchersSpec b)
  | v          => v

theorem containsVoucher_stripVouchersSpec (v : Val) :
    containsVoucher (stripVouchersSpec v) = false := by
  induction v with
  | nil => rfl
  | bool _ => rfl
  | nat _ => rfl
  | str _ => rfl
  | voucher _ => rfl
  | pair a b iha ihb => simp [stripVouchersSpec, containsVoucher, iha, ihb]

theorem stripVouchersSpec_id_of_no_voucher (v : Val) (h : containsVoucher v = false) :
    stripVouchersSpec v = v := by
  induction v with
  | nil => rfl
  | bool _ => rfl
  | nat _ => rfl
  | str _ => rfl
  | voucher _ => simp [containsVoucher] at h
  | pair a b iha ihb =>
    simp [containsVoucher, Bool.or_eq_false_iff] at h
    simp [stripVouchersSpec, iha h.1, ihb h.2]

/-- Canonical prefix-free serialization of a `Val`.
    Every constructor emits a distinct single-character tag and length-prefixed
    string payload so two distinct values never collide in prefix-free encoding. -/
def prefixFreeEncodeStr (s : String) : String :=
  s!"{s.length}:{s};"

def prefixFreeEncodeList (xs : List String) : String :=
  s!"L{xs.length}[" ++ String.join (xs.map prefixFreeEncodeStr) ++ "]"

def prefixFreeEncode : Val → String
  | .nil       => "N;"
  | .bool true  => "BT;"
  | .bool false => "BF;"
  | .nat n     => s!"I{n};"
  | .str s     => "S" ++ prefixFreeEncodeStr s
  | .pair a b  => "P(" ++ prefixFreeEncode a ++ prefixFreeEncode b ++ ")"
  | .voucher vd =>
      "V(" ++ prefixFreeEncodeStr vd.id
           ++ prefixFreeEncodeStr vd.targetLane
           ++ prefixFreeEncodeStr vd.targetPart
           ++ prefixFreeEncodeList vd.rights
           ++ s!"{vd.leaseUntil};"
           ++ (if vd.singleUse then "1" else "0") ++ ")"

/-- Deterministic FNV-1a-style 64-bit mixing digest over canonical prefix-free
    encoding, formatted with the prefix-free tag for collision transparency in
    `#eval` tests. (Theorems parameterize over arbitrary `hashFn : Val → String`.) -/
def fnv64 (s : String) : UInt64 :=
  s.toUTF8.foldl (fun h b => (h ^^^ b.toUInt64) * 1099511628211) 14695981039346656037

def defaultDigest (v : Val) : String :=
  let enc := prefixFreeEncode v
  s!"sha256-sim:{fnv64 enc}:{enc.length}"

end Val

/-! ## Explicit Waist-1 Host Hooks -/

/-- Exact, explicitly separated Waist-1 Host Hooks required by Waist-2 seed
    programs (`W2.1–W2.8`). Every hook is pure, deterministic, and depends ONLY
    on the caller's pre-sliced `EvalEnv` (never mutating state or reading outside
    the caller's Line-4 read-view). -/
inductive HostHook where
  /-- Look up a `(lane, (part, slot))`-scoped key `Val` in the caller's Line-4
      read-view. Returns `(true . val)` if present in the caller's slice,
      `(false . nil)` if absent OR hidden (indistinguishable by construction). -/
  | readSlice
  /-- Return Waist-1's published typed list of active core primitives. -/
  | corePrimitives
  /-- Compute deterministic prefix-free content digest of a `Val`. -/
  | digest
  /-- Verify operator boundary seal on an outside fact, auth claim, clock tick,
      compute receipt, or seam witness. Input: `(payload . sealTag)` -> `Val.bool`. -/
  | verifySeal
  /-- Inspect/unpack an opaque `Val.voucher` into `(true . tuple)` or `(false . nil)`. -/
  | inspectVoucher
  deriving DecidableEq, Repr

namespace HostHook

def toName : HostHook → String
  | .readSlice      => "read-slice"
  | .corePrimitives => "core-primitives"
  | .digest         => "digest"
  | .verifySeal     => "verify-seal"
  | .inspectVoucher => "inspect-voucher"

def ofName : String → Option HostHook
  | "read-slice"      => some .readSlice
  | "core-primitives" => some .corePrimitives
  | "digest"          => some .digest
  | "verify-seal"     => some .verifySeal
  | "inspect-voucher" => some .inspectVoucher
  | _                 => none

theorem ofName_toName (h : HostHook) : ofName (toName h) = some h := by
  cases h <;> rfl

end HostHook

/-! ## Line-4 Read-View & World Non-Interference Model (W2-1 Hardened) -/

/-- A single stored entry in a multi-lane, multi-part Waist-1 world state.
    Carries lane, part, clearance level, and whether it is a `Refused` act. -/
structure WorldEntry where
  lane      : String
  part      : String
  clearance : Nat
  isRefused : Bool
  sender    : String
  key       : Val
  val       : Val
  deriving DecidableEq, Repr

/-- Full Waist-1 world state (containing facts across multiple lanes, multiple
    parts within one lane, multiple clearance levels, and `Refused` acts). -/
abbrev WorldState := List WorldEntry

/-- Caller's Line-4 standing: per-(lane, part) clearance table + caller identity.
    `none` means no read clearance on that `(lane, part)`. -/
structure CallerSpec where
  callerId  : String
  clearance : String → String → Option Nat

/-- Line-4 domain visibility predicate on a `WorldEntry` (`W2-1` fix):
    - `Refused` acts (`isRefused = true`) NEVER enter domain `ReadView` (not even
      for their own sender! `S33` own-refusal receipts live strictly on the
      separate `projectOwnRefusals` channel, so a refused act can NEVER shadow
      domain state!).
    - A `Taken` entry (`isRefused = false`) is visible iff the caller holds
      clearance `c` on `(entry.lane, entry.part)` with `entry.clearance ≤ c`. -/
def WorldEntry.visibleTo (caller : CallerSpec) (e : WorldEntry) : Bool :=
  if e.isRefused then
    false
  else
    match caller.clearance e.lane e.part with
    | none   => false
    | some c => decide (e.clearance ≤ c)

/-- Separate `S33` sender-private refusal-receipt channel (disjoint from
    domain `ReadView`!). -/
def projectOwnRefusals (caller : CallerSpec) (w : WorldState) : List WorldEntry :=
  w.filter (fun e => e.isRefused && decide (e.sender == caller.callerId))

/-- A caller's pre-sliced ReadView: pure key-value map derived exclusively from
    `Taken` entries satisfying `WorldEntry.visibleTo caller`, keyed strictly by
    `(lane, (part, slot))`. -/
abbrev ReadView := Val → Option Val

/-- Project a full `WorldState` down to the caller's Line-4 visible domain
    entries (strictly excluding ALL `Refused` acts!). -/
def projectVisibleEntries (caller : CallerSpec) (w : WorldState) : List WorldEntry :=
  w.filter (WorldEntry.visibleTo caller)

/-- Strict `(lane, part, slot)`-scoped lookup (`W2-1` fix):
    An entry in lane `L'` / part `P'` can ONLY match queries for `(L', (P', slot))`.
    Cross-lane and cross-part shadowing are structurally impossible! -/
def lookupEntries (entries : List WorldEntry) (k : Val) : Option Val :=
  match entries.find? (fun e => Val.scopedKey e.lane e.part e.key == k) with
  | some e => some e.val
  | none   => none

def projectView (caller : CallerSpec) (w : WorldState) : ReadView :=
  lookupEntries (projectVisibleEntries caller w)

/-- `W2-1` Security Theorem A (`S33` Domain Isolation):
    Inserting ANY `Refused` act (`e.isRefused = true`, EVEN submitted by
    `caller.callerId` itself with a colliding lane/part/key!) anywhere in
    `WorldState` leaves `projectVisibleEntries` and `projectView` 100% invariant! -/
theorem projectVisibleEntries_ignores_refused
    (caller : CallerSpec) (pre post : WorldState) (ref : WorldEntry)
    (hRef : ref.isRefused = true) :
    projectVisibleEntries caller (pre ++ ref :: post) =
    projectVisibleEntries caller (pre ++ post) := by
  simp [projectVisibleEntries, List.filter_append, WorldEntry.visibleTo, hRef]

theorem projectView_ignores_refused
    (caller : CallerSpec) (pre post : WorldState) (ref : WorldEntry)
    (hRef : ref.isRefused = true) :
    projectView caller (pre ++ ref :: post) = projectView caller (pre ++ post) := by
  simp [projectView, projectVisibleEntries_ignores_refused caller pre post ref hRef]

/-- `W2-1` Security Theorem B (Cross-Lane / Cross-Part Shadowing Impossible):
    Inserting ANY entry `other` from a different lane or part
    (`other.lane ≠ lane ∨ other.part ≠ part`) anywhere in `WorldState` can NEVER
    alter `projectView caller w (Val.scopedKey lane part slot)`! -/
theorem lookupEntries_insert_other_scope
    (pre post : List WorldEntry) (other : WorldEntry)
    (lane part : String) (slot : Val)
    (hNe : other.lane ≠ lane ∨ other.part ≠ part) :
    lookupEntries (pre ++ other :: post) (Val.scopedKey lane part slot) =
    lookupEntries (pre ++ post) (Val.scopedKey lane part slot) := by
  have hKeyNe : (Val.scopedKey other.lane other.part other.key == Val.scopedKey lane part slot) = false := by
    apply beq_false_of_ne
    intro hEq
    have h1 := Val.pair.inj hEq
    have h2 := Val.pair.inj h1.2
    rcases hNe with hl | hp
    · exact hl (Val.str.inj h1.1)
    · exact hp (Val.str.inj h2.1)
  induction pre with
  | nil => simp [lookupEntries, hKeyNe]
  | cons x xs ih =>
    simp only [List.cons_append, lookupEntries, List.find?] at ih ⊢
    cases (Val.scopedKey x.lane x.part x.key == Val.scopedKey lane part slot) with
    | true => rfl
    | false => exact ih

theorem projectView_cross_lane_part_isolated
    (caller : CallerSpec) (pre post : WorldState) (other : WorldEntry)
    (lane part : String) (slot : Val)
    (hNe : other.lane ≠ lane ∨ other.part ≠ part) :
    projectView caller (pre ++ other :: post) (Val.scopedKey lane part slot) =
    projectView caller (pre ++ post) (Val.scopedKey lane part slot) := by
  simp only [projectView, projectVisibleEntries, List.filter_append, List.filter]
  cases other.visibleTo caller with
  | false => rfl
  | true => exact lookupEntries_insert_other_scope _ _ other lane part slot hNe

/-- Evaluator host environment: completely parameterized by the caller's
    `ReadView`, published Waist-1 primitives, prefix-free `hashFn`, and
    operator boundary seal checker `verifySealFn`. -/
structure EvalEnv where
  readView     : ReadView
  corePrims    : List String
  hashFn       : Val → String
  verifySealFn : Val → String → Bool

namespace EvalEnv

/-- Pure read-free sandbox environment used for `Expr.extraEval` (`W2-6` fix):
    strips `readView` completely to `fun _ => none` so untrusted reified code
    bundles can NEVER inspect or exfiltrate any caller-visible slot! -/
def pureSandbox (env : EvalEnv) : EvalEnv :=
  { env with readView := fun _ => none }

/-- Construct an `EvalEnv` directly from a `WorldState` via Line-4 `projectView`. -/
def fromWorld (caller : CallerSpec) (w : WorldState)
    (corePrims : List String)
    (hashFn : Val → String := Val.defaultDigest)
    (verifySealFn : Val → String → Bool := fun _ _ => false) : EvalEnv :=
  { readView     := projectView caller w
    corePrims    := corePrims
    hashFn       := hashFn
    verifySealFn := verifySealFn }

/-- Construct an `EvalEnv` from a concrete association list (for clean `#eval`
    tests and direct proofs). -/
def fromAssoc (kvs : List (Val × Val))
    (corePrims : List String := [])
    (hashFn : Val → String := Val.defaultDigest)
    (verifySealFn : Val → String → Bool := fun _ _ => false) : EvalEnv :=
  { readView := fun k => (kvs.find? (fun p => p.1 == k)).map Prod.snd
    corePrims := corePrims
    hashFn := hashFn
    verifySealFn := verifySealFn }

/-- Extensional equivalence of two `EvalEnv`s. -/
def Equiv (e1 e2 : EvalEnv) : Prop :=
  (∀ k, e1.readView k = e2.readView k) ∧
  e1.corePrims = e2.corePrims ∧
  (∀ v, e1.hashFn v = e2.hashFn v) ∧
  (∀ v s, e1.verifySealFn v s = e2.verifySealFn v s)

theorem equiv_refl (e : EvalEnv) : Equiv e e :=
  ⟨fun _ => rfl, rfl, fun _ => rfl, fun _ _ => rfl⟩

/-- Any two environments sharing `corePrims`, `hashFn`, and `verifySealFn`
    induce extensionally equivalent `pureSandbox`es regardless of arbitrary
    differences in `readView` (`W2-6` non-exfiltration foundation). -/
theorem pureSandbox_equiv (e1 e2 : EvalEnv)
    (hP : e1.corePrims = e2.corePrims)
    (hH : ∀ v, e1.hashFn v = e2.hashFn v)
    (hS : ∀ v s, e1.verifySealFn v s = e2.verifySealFn v s) :
    Equiv e1.pureSandbox e2.pureSandbox :=
  ⟨fun _ => rfl, hP, hH, hS⟩

/-- Two worlds that have the same Line-4 visible slice for `caller` induce
    extensionally equivalent `EvalEnv`s. -/
theorem fromWorld_equiv_of_same_slice
    (caller : CallerSpec) (w1 w2 : WorldState)
    (corePrims : List String) (hashFn : Val → String) (verifySealFn : Val → String → Bool)
    (hSlice : projectVisibleEntries caller w1 = projectVisibleEntries caller w2) :
    Equiv (fromWorld caller w1 corePrims hashFn verifySealFn)
          (fromWorld caller w2 corePrims hashFn verifySealFn) := by
  refine ⟨?_, rfl, fun _ => rfl, fun _ _ => rfl⟩
  intro k
  simp [fromWorld, projectView, hSlice]

end EvalEnv

/-- Default deterministic operator seal oracle for `#eval` tests:
    valid iff `sealTag == "op-seal:" ++ defaultDigest payload`. -/
def mkTestSeal (payload : Val) : String :=
  "op-seal:" ++ Val.defaultDigest payload

def testVerifySeal (payload : Val) (sealTag : String) : Bool :=
  sealTag == mkTestSeal payload

end Waist2
