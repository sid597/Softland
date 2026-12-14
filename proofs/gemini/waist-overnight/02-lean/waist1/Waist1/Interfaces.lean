/-
  Waist1/Interfaces.lean

  Open algebraic interfaces for Softland's Waist-1 core (00-WAIST-1-AND-WAIST-2.md §2 & §4):
  1. `VoucherValue`: open `Value` interface with embedded capability vouchers,
     extraction, stripping, and containment laws.
  2. `RightLattice`: open `Right` intersection meet-semilattice with idempotence,
     commutativity, associativity, derived partial order, attenuation monotonicity,
     and lending-chain cap theorems.
  3. `CausalPoint`: open causal `Point` partial order (reflexive, antisymmetric,
     transitive) with monotonic advancement across arbitrary chains (`B3`).
  4. `MeteredEvaluator`: open deterministic step- and byte-bounded pure evaluator
     interface (Call 1 & Call 2).
  5. `Waist1Config`: explicit parameterization of Sid's open §2.2 Floor options and
     Calls 1–7 so proofs inform his choices without settling them.
-/

namespace Waist1

-- ============================================================================
-- 1. Open `Value` Interface with Embedded Capability Vouchers
-- ============================================================================

/-- An open capability voucher carried inside a value (`W2.3`, `W2.8`),
    aligned with `Waist2.VoucherData` (`targetLane`, `targetPart`, `rights`, `singleUse`, `leaseTick`). -/
structure Voucher where
  voucherId   : Nat
  targetLane  : Nat
  targetPart  : Nat
  rights      : List String
  singleUse   : Bool
  leaseTick   : Option Nat
  deriving DecidableEq, Repr

/-- Open algebraic interface for values that may contain embedded vouchers.
    Laws guarantee that voucher stripping on promotion removes all vouchers,
    is idempotent, preserves voucher-free values, and that value composition
    preserves voucher containment. -/
class VoucherValue (V : Type) where
  vouchers        : V → List Voucher
  stripVouchers   : V → V
  combine         : V → V → V
  strip_removes_all : ∀ val : V, vouchers (stripVouchers val) = []
  strip_idempotent  : ∀ val : V, stripVouchers (stripVouchers val) = stripVouchers val
  strip_clean_noop  : ∀ val : V, vouchers val = [] → stripVouchers val = val
  combine_mem_left  : ∀ (x y : V) (vc : Voucher), vc ∈ vouchers x → vc ∈ vouchers (combine x y)
  combine_mem_right : ∀ (x y : V) (vc : Voucher), vc ∈ vouchers y → vc ∈ vouchers (combine x y)

def VoucherValue.containsVoucher [VoucherValue V] (val : V) (vc : Voucher) : Prop :=
  vc ∈ VoucherValue.vouchers val

def VoucherValue.isClean [VoucherValue V] (val : V) : Prop :=
  VoucherValue.vouchers val = []

theorem VoucherValue.strip_isClean [VoucherValue V] (val : V) :
    VoucherValue.isClean (VoucherValue.stripVouchers val) :=
  VoucherValue.strip_removes_all val

theorem VoucherValue.strip_not_contains [VoucherValue V] (val : V) (vc : Voucher) :
    ¬ VoucherValue.containsVoucher (VoucherValue.stripVouchers val) vc := by
  unfold VoucherValue.containsVoucher
  rw [VoucherValue.strip_removes_all]
  intro h
  cases h

theorem VoucherValue.clean_no_voucher [VoucherValue V] {val : V}
    (h : VoucherValue.isClean val) (vc : Voucher) :
    ¬ VoucherValue.containsVoucher val vc := by
  unfold VoucherValue.containsVoucher
  rw [h]
  intro hm
  cases hm

/-- Concrete executable `Value` tree instance proving `VoucherValue` is inhabited
    and supporting `#eval` witnesses and `Reach_*` theorems. -/
inductive ConcreteVal where
  | atom    (tag : Nat)
  | text    (s : String)
  | ptr     (lane : Nat) (part : Nat) (actId : Nat)
  | voucher (vc : Voucher)
  | pair    (a b : ConcreteVal)
  deriving DecidableEq, Repr

def ConcreteVal.extractVouchers : ConcreteVal → List Voucher
  | .atom _     => []
  | .text _     => []
  | .ptr _ _ _  => []
  | .voucher vc => [vc]
  | .pair a b   => a.extractVouchers ++ b.extractVouchers

def ConcreteVal.strip : ConcreteVal → ConcreteVal
  | .atom t     => .atom t
  | .text s     => .text s
  | .ptr l p i  => .ptr l p i
  | .voucher _  => .atom 0
  | .pair a b   => .pair a.strip b.strip

theorem ConcreteVal.strip_removes_all : ∀ v : ConcreteVal,
    v.strip.extractVouchers = []
  | .atom _    => rfl
  | .text _    => rfl
  | .ptr _ _ _ => rfl
  | .voucher _ => rfl
  | .pair a b  => by
      simp [ConcreteVal.strip, ConcreteVal.extractVouchers,
            ConcreteVal.strip_removes_all a, ConcreteVal.strip_removes_all b]

theorem ConcreteVal.strip_idempotent : ∀ v : ConcreteVal,
    v.strip.strip = v.strip
  | .atom _    => rfl
  | .text _    => rfl
  | .ptr _ _ _ => rfl
  | .voucher _ => rfl
  | .pair a b  => by
      simp [ConcreteVal.strip, ConcreteVal.strip_idempotent a, ConcreteVal.strip_idempotent b]

theorem ConcreteVal.strip_clean_noop : ∀ v : ConcreteVal,
    v.extractVouchers = [] → v.strip = v
  | .atom _, _    => rfl
  | .text _, _    => rfl
  | .ptr _ _ _, _ => rfl
  | .voucher _, h => by simp [ConcreteVal.extractVouchers] at h
  | .pair a b, h  => by
      simp only [ConcreteVal.extractVouchers, List.append_eq_nil_iff] at h
      simp [ConcreteVal.strip, ConcreteVal.strip_clean_noop a h.1,
            ConcreteVal.strip_clean_noop b h.2]

instance : VoucherValue ConcreteVal where
  vouchers          := ConcreteVal.extractVouchers
  stripVouchers     := ConcreteVal.strip
  combine           := ConcreteVal.pair
  strip_removes_all := ConcreteVal.strip_removes_all
  strip_idempotent  := ConcreteVal.strip_idempotent
  strip_clean_noop  := ConcreteVal.strip_clean_noop
  combine_mem_left  := fun _ _ _ h => List.mem_append_left _ h
  combine_mem_right := fun _ _ _ h => List.mem_append_right _ h

-- ============================================================================
-- 2. Open `Right` Intersection Meet-Semilattice
-- ============================================================================

/-- Open algebraic interface for permission rights.
    Forms a bounded meet-semilattice under intersection (`meet`), with `le`
    defined by `meet a b = a`, and monotone capability projections (`see`,
    `write`, `give`, `owner`). -/
class RightLattice (R : Type) where
  bot         : R
  meet        : R → R → R
  le          : R → R → Prop
  allowsSee   : R → Bool
  allowsWrite : R → Bool
  allowsGive  : R → Bool
  allowsOwner : R → Bool
  meet_idem     : ∀ a : R, meet a a = a
  meet_comm     : ∀ a b : R, meet a b = meet b a
  meet_assoc    : ∀ a b c : R, meet (meet a b) c = meet a (meet b c)
  meet_bot_left : ∀ a : R, meet bot a = bot
  le_iff_meet   : ∀ a b : R, le a b ↔ meet a b = a
  see_mono      : ∀ {a b : R}, le a b → allowsSee a = true → allowsSee b = true
  write_mono    : ∀ {a b : R}, le a b → allowsWrite a = true → allowsWrite b = true
  give_mono     : ∀ {a b : R}, le a b → allowsGive a = true → allowsGive b = true
  owner_mono    : ∀ {a b : R}, le a b → allowsOwner a = true → allowsOwner b = true
  bot_no_see    : allowsSee bot = false
  bot_no_write  : allowsWrite bot = false
  bot_no_give   : allowsGive bot = false
  bot_no_owner  : allowsOwner bot = false

/-- An operable owner right (`W1-4`): retains `owner ∧ see ∧ write ∧ give` so a
    lane's sole standing owner can never be stripped to an inoperable `ownerOnlyShell`! -/
def RightLattice.isOperableOwner {R : Type} [RightLattice R] (r : R) : Bool :=
  RightLattice.allowsOwner r && RightLattice.allowsSee r &&
  RightLattice.allowsWrite r && RightLattice.allowsGive r

theorem RightLattice.operableOwner_mono {R : Type} [RightLattice R] {a b : R}
    (hle : RightLattice.le a b) (hop : RightLattice.isOperableOwner a = true) :
    RightLattice.isOperableOwner b = true := by
  unfold RightLattice.isOperableOwner at hop ⊢
  simp only [Bool.and_eq_true] at hop ⊢
  exact ⟨⟨⟨RightLattice.owner_mono hle hop.1.1.1, RightLattice.see_mono hle hop.1.1.2⟩,
          RightLattice.write_mono hle hop.1.2⟩,
         RightLattice.give_mono hle hop.2⟩

/-- Part-scope containment (`W1-1`): `childPart` is no wider than `parentPart`.
    Lane-wide (`none`) contains any part; part-scoped (`some p`) contains ONLY `some p`. -/
def partScopeContains (parentPart childPart : Option Nat) : Bool :=
  match parentPart, childPart with
  | none,   _      => true
  | some p, some q => p == q
  | some _, none   => false

theorem partScopeContains_refl (p : Option Nat) : partScopeContains p p = true := by
  cases p <;> simp [partScopeContains]

theorem partScopeContains_trans {a b c : Option Nat}
    (h1 : partScopeContains a b = true) (h2 : partScopeContains b c = true) :
    partScopeContains a c = true := by
  cases a with
  | none => rfl
  | some pa =>
    cases b with
    | none => simp [partScopeContains] at h1
    | some pb =>
      cases c with
      | none => simp [partScopeContains] at h2
      | some pc =>
        simp only [partScopeContains, beq_iff_eq] at h1 h2 ⊢
        exact h1.trans h2

/-- Shared Tier-1 atomic budget slot minted on a waking line (`C-06` / `W1-9`).
    Shared directly by BOTH `Waist1.Core` and `Waist1.Cascade`: carries `wakingPart`
    (preventing caller-spoofed taint) and binds single-use redemption to `(wakingActId, slotIdx, targetLane)`. -/
structure MintedSlot where
  wakingActId : Nat
  slotIdx     : Nat
  targetLane  : Nat
  wakingPart  : Nat
  allocBudget : Nat
  depth       : Nat
  deriving DecidableEq, Repr

def MintedSlot.key (sl : MintedSlot) : Nat × Nat :=
  (sl.wakingActId, sl.slotIdx)

def slotsBudget : List MintedSlot → Nat
  | []      => 0
  | s :: ss => s.allocBudget + slotsBudget ss

theorem slotsBudget_append (xs ys : List MintedSlot) :
    slotsBudget (xs ++ ys) = slotsBudget xs + slotsBudget ys := by
  induction xs with
  | nil => simp [slotsBudget]
  | cons x xs ih =>
    simp only [List.cons_append, slotsBudget, ih]
    omega

namespace RightLattice

variable {R : Type} [RightLattice R]

theorem le_refl (a : R) : le a a :=
  (le_iff_meet a a).mpr (meet_idem a)

theorem le_antisymm {a b : R} (hab : le a b) (hba : le b a) : a = b := by
  have h1 : meet a b = a := (le_iff_meet a b).mp hab
  have h2 : meet b a = b := (le_iff_meet b a).mp hba
  rw [← h1, meet_comm, h2]

theorem le_trans {a b c : R} (hab : le a b) (hbc : le b c) : le a c := by
  have h1 : meet a b = a := (le_iff_meet a b).mp hab
  have h2 : meet b c = b := (le_iff_meet b c).mp hbc
  apply (le_iff_meet a c).mpr
  calc meet a c = meet (meet a b) c := by rw [h1]
    _ = meet a (meet b c) := meet_assoc a b c
    _ = meet a b := by rw [h2]
    _ = a := h1

theorem bot_le (a : R) : le bot a :=
  (le_iff_meet bot a).mpr (meet_bot_left a)

theorem meet_bot_right (a : R) : meet a bot = bot := by
  rw [meet_comm, meet_bot_left]

/-- Attenuation: meeting with any requested right never exceeds the giver's right. -/
theorem meet_le_left (a b : R) : le (meet a b) a := by
  apply (le_iff_meet (meet a b) a).mpr
  calc meet (meet a b) a = meet (meet b a) a := by rw [meet_comm a b]
    _ = meet b (meet a a) := meet_assoc b a a
    _ = meet b a := by rw [meet_idem a]
    _ = meet a b := meet_comm b a

theorem meet_le_right (a b : R) : le (meet a b) b := by
  rw [meet_comm]
  exact meet_le_left b a

theorem le_meet {c a b : R} (hca : le c a) (hcb : le c b) : le c (meet a b) := by
  have h1 : meet c a = c := (le_iff_meet c a).mp hca
  have h2 : meet c b = c := (le_iff_meet c b).mp hcb
  apply (le_iff_meet c (meet a b)).mpr
  rw [← meet_assoc, h1, h2]

/-- Attenuation monotonicity: lowering either operand monotonically lowers the meet. -/
theorem meet_mono {a₁ a₂ b₁ b₂ : R} (ha : le a₁ a₂) (hb : le b₁ b₂) :
    le (meet a₁ b₁) (meet a₂ b₂) :=
  le_meet (le_trans (meet_le_left a₁ b₁) ha) (le_trans (meet_le_right a₁ b₁) hb)

/-- Effective rights along a lending chain: intersection from the child up through every lender. -/
def chainMeet (init : R) (ancestors : List R) : R :=
  ancestors.foldl meet init

theorem chainMeet_le_init (init : R) : ∀ ancestors : List R,
    le (chainMeet init ancestors) init
  | [] => le_refl init
  | r :: rs => by
      simp only [chainMeet, List.foldl_cons]
      exact le_trans (chainMeet_le_init (meet init r) rs) (meet_le_left init r)

theorem chainMeet_le_mem (init : R) : ∀ (ancestors : List R) {x : R},
    x ∈ ancestors → le (chainMeet init ancestors) x
  | [], _, h => nomatch h
  | r :: rs, x, h => by
      simp only [chainMeet, List.foldl_cons]
      cases h with
      | head =>
        exact le_trans (chainMeet_le_init (meet init r) rs) (meet_le_right init r)
      | tail _ hmem =>
        exact chainMeet_le_mem (meet init r) rs hmem

/-- Pointwise relation on two equal-length lists (pure Lean 4, no Mathlib). -/
inductive ListRel {α β : Type} (R : α → β → Prop) : List α → List β → Prop where
  | nil  : ListRel R [] []
  | cons {a b xs ys} : R a b → ListRel R xs ys → ListRel R (a :: xs) (b :: ys)

theorem chainMeet_mono {init₁ init₂ : R} (hinit : le init₁ init₂) :
    ∀ {xs ys : List R}, ListRel le xs ys → le (chainMeet init₁ xs) (chainMeet init₂ ys)
  | [], [], .nil => hinit
  | _ :: _, _ :: _, .cons hxy hrest => by
      simp only [chainMeet, List.foldl_cons]
      exact chainMeet_mono (meet_mono hinit hxy) hrest

/-- Non-escalation corollary for `give`: if a lender lacks `give`, no attenuated child can hold `give`. -/
theorem no_give_escalation {giver req : R} (hg : allowsGive giver = false) :
    allowsGive (meet giver req) = false := by
  cases h : allowsGive (meet giver req) with
  | false => rfl
  | true =>
    have hcontra := give_mono (meet_le_left giver req) h
    rw [hg] at hcontra
    cases hcontra

/-- Non-escalation corollary for `owner`: if a lender lacks `owner`, no attenuated child can hold `owner`. -/
theorem no_owner_escalation {giver req : R} (ho : allowsOwner giver = false) :
    allowsOwner (meet giver req) = false := by
  cases h : allowsOwner (meet giver req) with
  | false => rfl
  | true =>
    have hcontra := owner_mono (meet_le_left giver req) h
    rw [ho] at hcontra
    cases hcontra

end RightLattice

/-- Concrete 4-bit capability rights (`see`, `write`, `give`, `owner`) matching
    `src-store` (`gate/chain.clj`), demonstrating that `see` and `write` do NOT
    imply `give` or `owner`. -/
structure StdRight where
  see   : Bool := false
  write : Bool := false
  give  : Bool := false
  owner : Bool := false
  deriving DecidableEq, Repr

def StdRight.none : StdRight := {}
def StdRight.seeOnly : StdRight := { see := true }
def StdRight.seeWrite : StdRight := { see := true, write := true }
def StdRight.seeWriteGive : StdRight := { see := true, write := true, give := true }
def StdRight.fullOwner : StdRight := { see := true, write := true, give := true, owner := true }

def StdRight.inter (a b : StdRight) : StdRight :=
  { see   := a.see && b.see
    write := a.write && b.write
    give  := a.give && b.give
    owner := a.owner && b.owner }

def StdRight.leProp (a b : StdRight) : Prop :=
  StdRight.inter a b = a

instance : RightLattice StdRight where
  bot         := StdRight.none
  meet        := StdRight.inter
  le          := StdRight.leProp
  allowsSee   := StdRight.see
  allowsWrite := StdRight.write
  allowsGive  := StdRight.give
  allowsOwner := StdRight.owner
  meet_idem a := by
    cases a; simp [StdRight.inter]
  meet_comm a b := by
    cases a; cases b; simp [StdRight.inter, Bool.and_comm]
  meet_assoc a b c := by
    cases a; cases b; cases c; simp [StdRight.inter, Bool.and_assoc]
  meet_bot_left a := by
    cases a; simp [StdRight.inter, StdRight.none]
  le_iff_meet _ _ := Iff.rfl
  see_mono {a b} h hsee := by
    cases a; cases b
    simp only [StdRight.leProp, StdRight.inter, StdRight.mk.injEq] at h
    rcases h with ⟨hs, _, _, _⟩
    simp only [] at hsee
    rw [hsee, Bool.true_and] at hs
    exact hs
  write_mono {a b} h hw := by
    cases a; cases b
    simp only [StdRight.leProp, StdRight.inter, StdRight.mk.injEq] at h
    rcases h with ⟨_, hw', _, _⟩
    simp only [] at hw
    rw [hw, Bool.true_and] at hw'
    exact hw'
  give_mono {a b} h hg := by
    cases a; cases b
    simp only [StdRight.leProp, StdRight.inter, StdRight.mk.injEq] at h
    rcases h with ⟨_, _, hg', _⟩
    simp only [] at hg
    rw [hg, Bool.true_and] at hg'
    exact hg'
  owner_mono {a b} h ho := by
    cases a; cases b
    simp only [StdRight.leProp, StdRight.inter, StdRight.mk.injEq] at h
    rcases h with ⟨_, _, _, ho'⟩
    simp only [] at ho
    rw [ho, Bool.true_and] at ho'
    exact ho'
  bot_no_see   := rfl
  bot_no_write := rfl
  bot_no_give  := rfl
  bot_no_owner := rfl

/-- Explicit witness that `see` and `write` do NOT imply `give` or `owner`. -/
theorem stdRight_see_write_not_give_owner :
    RightLattice.allowsSee StdRight.seeWrite = true ∧
    RightLattice.allowsWrite StdRight.seeWrite = true ∧
    RightLattice.allowsGive StdRight.seeWrite = false ∧
    RightLattice.allowsOwner StdRight.seeWrite = false :=
  ⟨rfl, rfl, rfl, rfl⟩

-- ============================================================================
-- 3. Open Causal `Point` Partial Order (`B3` Monotonic `base-point`)
-- ============================================================================

/-- Open causal partial order on policy / log points (`Line 2`, `B3`).
    Supports both linear `:base` sequence points (`Nat`) and general causal
    vector clocks or DAG checkpoints. -/
class CausalPoint (P : Type) where
  origin    : P
  le        : P → P → Prop
  leDec     : P → P → Bool
  leDec_iff : ∀ p q : P, leDec p q = true ↔ le p q
  origin_le : ∀ p : P, le origin p
  le_refl   : ∀ p : P, le p p
  le_antisymm : ∀ {p q : P}, le p q → le q p → p = q
  le_trans  : ∀ {p q r : P}, le p q → le q r → le p r

namespace CausalPoint

variable {P : Type} [CausalPoint P]

/-- Inductive monotonicity predicate on a list of recorded points (head-to-tail order). -/
inductive Monotonic : List P → Prop where
  | nil  : Monotonic []
  | single (p : P) : Monotonic [p]
  | cons {p q : P} {rest : List P} : le p q → Monotonic (q :: rest) → Monotonic (p :: q :: rest)

/-- If every consecutive step advances monotonically, then every earlier entry
    precedes every later entry in the causal partial order. -/
theorem monotonic_head_le_mem {p : P} : ∀ {rest : List P},
    Monotonic (p :: rest) → ∀ {q : P}, q ∈ rest → le p q
  | [], _, _, h => nomatch h
  | r :: rs, .cons hpr hrest, q, hmem => by
      cases hmem with
      | head => exact hpr
      | tail _ htail => exact le_trans hpr (monotonic_head_le_mem hrest htail)

/-- Appending a new point `pNew` that causally dominates the previous tip preserves
    monotonicity of the entire trace. -/
theorem monotonic_append {xs : List P} {pLast pNew : P}
    (hmono : Monotonic xs)
    (hlast : xs.getLast? = some pLast)
    (hadv  : le pLast pNew) :
    Monotonic (xs ++ [pNew]) := by
  induction xs generalizing pLast with
  | nil => simp at hlast
  | cons a rest ih =>
    cases rest with
    | nil =>
      simp only [List.getLast?_singleton, Option.some.injEq] at hlast
      subst hlast
      exact .cons hadv (.single pNew)
    | cons b tail =>
      cases hmono with
      | cons hab htail =>
        have hlast' : (b :: tail).getLast? = some pLast := by
          simpa using hlast
        exact .cons hab (ih htail hlast' hadv)

end CausalPoint

/-- Standard `Nat` instance for linear `:base` log points. -/
instance : CausalPoint Nat where
  origin      := 0
  le          := Nat.le
  leDec       := fun a b => decide (a ≤ b)
  leDec_iff a b := by simp
  origin_le   := Nat.zero_le
  le_refl     := Nat.le_refl
  le_antisymm := fun h1 h2 => Nat.le_antisymm h1 h2
  le_trans    := fun h1 h2 => Nat.le_trans h1 h2

-- ============================================================================
-- 4. Open Metered Pure Evaluator Interface (Calls 1 & 2)
-- ============================================================================

/-- Result of running a fuel- and byte-bounded pure evaluator turn. -/
inductive EvalOutcome (Out : Type) where
  | ok (result : Out) (stepsUsed : Nat) (bytesUsed : Nat)
  | outOfSteps
  | outOfBytes
  deriving DecidableEq, Repr

/-- Open interface for the pure metered evaluator at the Waist-1 gate (Calls 1 & 2).
    Any implementation (e.g., ~15-node tagged tree or restricted Clojure AST) must
    respect step and byte budgets deterministically from the stored code shape. -/
structure MeteredEvaluator (Code Input Out : Type) where
  digest    : Code → Nat
  eval      : (stepBudget : Nat) → (byteBudget : Nat) → Code → Input → EvalOutcome Out
  step_bound : ∀ sb bb c inp out s b,
    eval sb bb c inp = .ok out s b → s ≤ sb
  byte_bound : ∀ sb bb c inp out s b,
    eval sb bb c inp = .ok out s b → b ≤ bb

theorem MeteredEvaluator.deterministic {Code Input Out : Type}
    (E : MeteredEvaluator Code Input Out) (sb bb : Nat) (c : Code) (inp : Input) :
    ∀ r₁ r₂, E.eval sb bb c inp = r₁ → E.eval sb bb c inp = r₂ → r₁ = r₂ := by
  intro r₁ r₂ h1 h2
  rw [← h1, h2]

/-- Gate-level metered domain validator invocation: binds an arbitrary `MeteredEvaluator`
    directly to a lane's step and byte limits, returning `(accepted, stepsUsed, bytesUsed)`
    guaranteed never to exceed `(stepLim, byteLim)`. -/
def evalDomainValidator {Code Input : Type}
    (E : MeteredEvaluator Code Input Bool)
    (stepLim byteLim : Nat) (code : Code) (inp : Input) : Bool × Nat × Nat :=
  match E.eval stepLim byteLim code inp with
  | .ok accepted s b => (accepted, s, b)
  | .outOfSteps      => (false, stepLim, 0)
  | .outOfBytes      => (false, 0, byteLim)

theorem evalDomainValidator_bounds {Code Input : Type}
    (E : MeteredEvaluator Code Input Bool)
    (stepLim byteLim : Nat) (code : Code) (inp : Input) :
    let (_, s, b) := evalDomainValidator E stepLim byteLim code inp
    s ≤ stepLim ∧ b ≤ byteLim := by
  unfold evalDomainValidator
  cases h : E.eval stepLim byteLim code inp with
  | ok acc s b => exact ⟨E.step_bound _ _ _ _ _ _ _ h, E.byte_bound _ _ _ _ _ _ _ h⟩
  | outOfSteps => exact ⟨Nat.le_refl _, Nat.zero_le _⟩
  | outOfBytes => exact ⟨Nat.zero_le _, Nat.le_refl _⟩

-- ============================================================================
-- 5. Parameterized Open Branches for Sid's §2.2 Floor & Calls 1–7
-- ============================================================================

/-- Call 2: stored form of code-as-data in Waist 1. -/
inductive CodeFormChoice where
  | taggedTree15
  | clojureSubset
  deriving DecidableEq, Repr

/-- Call 3: container grain (named parts inside one lane vs separate lanes). -/
inductive ContainerGrainChoice where
  | oneLaneNamedParts
  | oneLanePerReaderSet
  deriving DecidableEq, Repr

/-- Call 5: day-1 `:base` sign-in default (Waist-2 data, changeable live). -/
inductive SignInDefaultChoice where
  | inviteOnly
  | openCrypto
  deriving DecidableEq, Repr

/-- Call 6a: email erasure strategy in untrimmed lines. -/
inductive ErasureModeChoice where
  | perPersonKeyOutsideLine
  | clusterSecretKey
  | externalLinkTable
  deriving DecidableEq, Repr

/-- Call 5 / Call 4: parameterized multi-owner governance threshold policy.
    `threshold k n` holds iff `k` signing owners out of `n` current owners suffice. -/
inductive MultiOwnerThreshold where
  | singleOwnerUnchecked        -- 1 owner suffices (violates S73 when n >= 2)
  | atLeastTwoOrAll             -- S73 floor: requires >= 2 owners whenever n >= 2 (leaves 2-of-5 buildable)
  | strictMajority              -- Waist-2 day-1 default (Call 5): 2 * k > n (blocks 2-of-5 coup)
  | unanimous                   -- all n owners required
  deriving DecidableEq, Repr

def MultiOwnerThreshold.satisfied (policy : MultiOwnerThreshold) (k n : Nat) : Bool :=
  match policy with
  | .singleOwnerUnchecked => decide (k ≥ 1 ∧ k ≤ n)
  | .atLeastTwoOrAll      => decide (k ≤ n ∧ ((n ≤ 1 ∧ k = 1) ∨ (n ≥ 2 ∧ k ≥ 2)))
  | .strictMajority       => decide (k ≤ n ∧ n ≥ 1 ∧ 2 * k > n)
  | .unanimous            => decide (n ≥ 1 ∧ k = n)

/-- Declarative open-call metadata for Sid's Calls 1, 2, 5 (sign-in), and 6 that are
    deliberately kept outside the Waist-1 gate's runtime branching (handled by Waist-2
    or storage/evaluator choice rather than Waist-1 transition rules). -/
structure OpenCallDeclarations where
  call1_recordVerdicts       : Bool := true
  call2_codeForm             : CodeFormChoice := .taggedTree15
  call5_signInDefault        : SignInDefaultChoice := .inviteOnly
  call6a_erasureMode         : ErasureModeChoice := .perPersonKeyOutsideLine
  call6b_recordBasedOn       : Bool := true
  call6b_allowOptionalCAS    : Bool := true
  deriving DecidableEq, Repr

/-- Active Waist-1 gate & read-slice parameterization (EVERY top-level field below is
    actively read and enforced by `Core.lean` or `ReadSlice.lean` — zero dead flags!).
    Declarative non-gate choices live explicitly in `openCalls`. -/
structure Waist1Config where
  -- Call 3: container grain (enforced in `Core.partAllowedForGrain`)
  call3_containerGrain       : ContainerGrainChoice := .oneLaneNamedParts
  -- Call 4: individual §2.2 Floor toggles (all actively enforced in `Core.executeAct`)
  call4_enforceA5            : Bool := true
  call4_forbidLentOwner      : Bool := true   -- A2-F2: forbid `:owner` on `:lent-from` & lent-owner governance
  call4_enforceS72           : Bool := true
  call4_enforceS73           : Bool := true
  call4_quorumOnOwnerMint    : Bool := true   -- C-01: require multi-owner quorum on minting `:owner`
  -- Call 5: multi-owner quorum policy (enforced across all 5 governance ops in `Core.executeAct`)
  call5_multiOwnerPolicy     : MultiOwnerThreshold := .atLeastTwoOrAll
  -- Line 5: whether a new grant sees prior history (enforced in `ReadSlice.grantCoversAct`)
  line5_grantSeesHistory     : Bool := false
  -- Line 3: reserved minimum room for fixed governance path + non-zero domain limit floor (`W1-5`)
  reservedGovSteps           : Nat := 64
  reservedGovBytes           : Nat := 4096
  minDomainSteps             : Nat := 1
  minDomainBytes             : Nat := 64
  -- Line 7: turn budgets and conserved branching cascade ceilings (actively enforced in `Core.executeAct`!)
  maxStepBudget              : Nat := 1000
  maxByteBudget              : Nat := 65536
  defaultCascadeBudget       : Nat := 64
  maxCascadeDepth            : Option Nat := some 8
  -- Declarative non-gate choices (kept separate so active gate flags have zero dead weight)
  openCalls                  : OpenCallDeclarations := {}
  deriving DecidableEq, Repr

/-- The converged default configuration from `00-WAIST-1-AND-WAIST-2.md` §5,
    retained explicitly as a named configuration (not hardcoded as the only one). -/
def convergedProposalConfig : Waist1Config := {}

/-- Variant configuration with Waist-2 strict majority (`2k > n`, Call 5) enabled. -/
def strictMajorityConfig : Waist1Config :=
  { convergedProposalConfig with call5_multiOwnerPolicy := .strictMajority }

/-- Theorem directly informing Call 4 & Call 5:
    - Under `atLeastTwoOrAll` (S73 Floor), 2-of-5 owners IS allowed (so `2-of-5` remains buildable),
      while 1-of-2 / 1-of-5 unilateral closure is BLOCKED.
    - Under `strictMajority` (Call 5 `:base` default `2k > n`), BOTH 1-of-5 AND 2-of-5 coups are BLOCKED,
      while 3-of-5 succeeds. -/
theorem call4_call5_threshold_separation :
    MultiOwnerThreshold.satisfied .atLeastTwoOrAll 1 2 = false ∧
    MultiOwnerThreshold.satisfied .atLeastTwoOrAll 1 5 = false ∧
    MultiOwnerThreshold.satisfied .atLeastTwoOrAll 2 5 = true ∧
    MultiOwnerThreshold.satisfied .strictMajority 2 5 = false ∧
    MultiOwnerThreshold.satisfied .strictMajority 3 5 = true := by
  decide

end Waist1
