/-
  SoftlandWaist.Waist1.Types
  --------------------------
  Waist-1 Floor open algebraic typeclasses and canonical core types:
  - Open algebraic typeclasses: `CausalPoint`, `NarrowingLattice`, `ValueDomain`, `SigVerifier`
  - Deployment-qualified `LaneId`, `BaseId`, `PartId`, multi-operator `OperatorSeal`
  - Distinct `OwnerPrincipalId` (person | group) separated from raw `PubKey`
  - Causal partial order `BasePoint` over `part-seq(:base, :policy)` (closing B8 & cross-deployment deadlock)
  - Orthogonal `RightSet` (`:see`, `:write`, `:give`, `:release`) with `inbox = :write` without `:see`
  - First-class non-bearer `VoucherRef` (`#softland/voucher`), mechanically strippable on promotion
  - Open `Val` domain (zero BigDecimal) with proved canonical total order `Val.cmp`,
    canonical map/set normalization, byte-size accounting, and recursive voucher stripping.
-/

namespace SoftlandWaist.Waist1

/-! ## §1. Open Algebraic Typeclasses -/

/-- Causal partial order with least upper bound (join semilattice). -/
class CausalPoint (P : Type) where
  le : P → P → Prop
  join : P → P → P
  le_refl : ∀ p, le p p
  le_trans : ∀ p q r, le p q → le q r → le p r
  le_join_left : ∀ p q, le p (join p q)
  le_join_right : ∀ p q, le q (join p q)
  join_least : ∀ p q r, le p r → le q r → le (join p q) r

/-- Narrowing delegation / rights intersection lattice (`A5` foundation). -/
class NarrowingLattice (R : Type) where
  le : R → R → Prop
  meet : R → R → R
  bot : R
  le_refl : ∀ r, le r r
  le_trans : ∀ a b c, le a b → le b c → le a c
  le_antisymm : ∀ a b, le a b → le b a → a = b
  meet_le_left : ∀ a b, le (meet a b) a
  meet_le_right : ∀ a b, le (meet a b) b
  le_meet : ∀ c a b, le c a → le c b → le c (meet a b)
  bot_le : ∀ r, le bot r

/-- Open cryptographic signature verification interface (never hardcoded to dummy equality). -/
class SigVerifier (K D S : Type) where
  verify : K → D → S → Bool

/-! ## §2. Lexicographic Comparison Helpers -/

def cmpThen (o1 o2 : Ordering) : Ordering :=
  match o1 with
  | .lt => .lt
  | .gt => .gt
  | .eq => o2

theorem cmpThen_eq_iff (o1 o2 : Ordering) :
    cmpThen o1 o2 = .eq ↔ o1 = .eq ∧ o2 = .eq := by
  cases o1 <;> simp [cmpThen]

theorem cmpThen_swap (o1 o2 : Ordering) :
    (cmpThen o1 o2).swap = cmpThen o1.swap o2.swap := by
  cases o1 <;> cases o2 <;> rfl

theorem cmpThen_lt_iff (o1 o2 : Ordering) :
    cmpThen o1 o2 = .lt ↔ o1 = .lt ∨ (o1 = .eq ∧ o2 = .lt) := by
  cases o1 <;> simp [cmpThen]

theorem ord_swap_eq {α : Type} [Ord α] [Std.OrientedOrd α] (a b : α) :
    compare b a = (compare a b).swap :=
  Std.OrientedCmp.eq_swap (cmp := (compare : α → α → Ordering))

theorem ord_eq_iff {α : Type} [Ord α] [Std.LawfulEqOrd α] (a b : α) :
    compare a b = .eq ↔ a = b :=
  Std.LawfulEqCmp.compare_eq_iff_eq

theorem ord_refl {α : Type} [Ord α] [Std.LawfulEqOrd α] (a : α) :
    compare a a = .eq :=
  Std.ReflCmp.compare_self (cmp := (compare : α → α → Ordering))

theorem ord_lt_trans {α : Type} [Ord α] [Std.TransOrd α] {a b c : α}
    (h1 : compare a b = .lt) (h2 : compare b c = .lt) :
    compare a c = .lt :=
  Std.TransCmp.lt_trans h1 h2

theorem cmpThen_lt_trans {α : Type}
    {c1 : α → α → Ordering}
    (heq : ∀ x y, c1 x y = .eq ↔ x = y)
    (htr : ∀ {x y z}, c1 x y = .lt → c1 y z = .lt → c1 x z = .lt)
    {a1 a2 a3 : α} {o12 o23 o13 : Ordering}
    (h1 : cmpThen (c1 a1 a2) o12 = .lt)
    (h2 : cmpThen (c1 a2 a3) o23 = .lt)
    (ho : a1 = a2 → a2 = a3 → o12 = .lt → o23 = .lt → o13 = .lt) :
    cmpThen (c1 a1 a3) o13 = .lt := by
  rw [cmpThen_lt_iff] at h1 h2 ⊢
  rcases h1 with h1lt | ⟨h1eq, ho12⟩
  · rcases h2 with h2lt | ⟨h2eq, _⟩
    · exact Or.inl (htr h1lt h2lt)
    · have ha : a2 = a3 := (heq a2 a3).1 h2eq
      subst ha
      exact Or.inl h1lt
  · have ha12 : a1 = a2 := (heq a1 a2).1 h1eq
    rcases h2 with h2lt | ⟨h2eq, ho23⟩
    · rw [ha12]; exact Or.inl h2lt
    · have ha23 : a2 = a3 := (heq a2 a3).1 h2eq
      rw [ha12]
      exact Or.inr ⟨h2eq, ho ha12 ha23 ho12 ho23⟩

/-! ## §3. Deployment-Qualified Identifiers & Principals -/

structure DeploymentId where
  id : String
deriving DecidableEq, Repr, BEq, Inhabited

instance : Ord DeploymentId where
  compare a b := compare a.id b.id

theorem DeploymentId.cmp_eq_iff (a b : DeploymentId) : compare a b = .eq ↔ a = b := by
  cases a with | mk x =>
  cases b with | mk y =>
  show compare x y = .eq ↔ DeploymentId.mk x = DeploymentId.mk y
  rw [ord_eq_iff (α := String)]
  simp

theorem DeploymentId.cmp_swap (a b : DeploymentId) : compare b a = (compare a b).swap :=
  ord_swap_eq (α := String) a.id b.id

theorem DeploymentId.cmp_lt_trans {a b c : DeploymentId}
    (h1 : compare a b = .lt) (h2 : compare b c = .lt) : compare a c = .lt :=
  ord_lt_trans (α := String) h1 h2

/-- Deployment-qualified `:base` lane identifier (closing cross-deployment merge conflicts). -/
structure BaseId where
  deployment : DeploymentId
deriving DecidableEq, Repr, BEq, Inhabited

instance : Ord BaseId where
  compare a b := compare a.deployment b.deployment

/-- Deployment-qualified lane identifier. -/
structure LaneId where
  deployment : DeploymentId
  name : String
deriving DecidableEq, Repr, BEq, Inhabited

def BaseId.toLaneId (b : BaseId) : LaneId :=
  ⟨b.deployment, ":base"⟩

def LaneId.isBase (l : LaneId) : Bool :=
  l.name == ":base"

instance : Ord LaneId where
  compare a b := cmpThen (compare a.deployment b.deployment) (compare a.name b.name)

theorem LaneId.cmp_eq_iff (a b : LaneId) : compare a b = .eq ↔ a = b := by
  cases a with | mk d1 n1 =>
  cases b with | mk d2 n2 =>
  show cmpThen (compare d1 d2) (compare n1 n2) = .eq ↔ LaneId.mk d1 n1 = LaneId.mk d2 n2
  rw [cmpThen_eq_iff, DeploymentId.cmp_eq_iff, ord_eq_iff (α := String)]
  simp

theorem LaneId.cmp_swap (a b : LaneId) : compare b a = (compare a b).swap := by
  show cmpThen (compare b.deployment a.deployment) (compare b.name a.name) =
       (cmpThen (compare a.deployment b.deployment) (compare a.name b.name)).swap
  rw [cmpThen_swap, DeploymentId.cmp_swap, ord_swap_eq (α := String)]

theorem LaneId.cmp_lt_trans {a b c : LaneId}
    (h1 : compare a b = .lt) (h2 : compare b c = .lt) : compare a c = .lt :=
  cmpThen_lt_trans DeploymentId.cmp_eq_iff DeploymentId.cmp_lt_trans h1 h2
    (fun _ _ ho1 ho2 => ord_lt_trans (α := String) ho1 ho2)

/-- Named part within a lane (zero special part kinds; `:inbox` is just a part with `:write` and no `:see`). -/
structure PartId where
  name : String
deriving DecidableEq, Repr, BEq, Inhabited

namespace PartId
def policy     : PartId := ⟨":policy"⟩
def admission  : PartId := ⟨":admission"⟩
def priv       : PartId := ⟨":private"⟩
def exportPart : PartId := ⟨":export"⟩
def inbox      : PartId := ⟨":inbox"⟩
end PartId

instance : Ord PartId where
  compare a b := compare a.name b.name

theorem PartId.cmp_eq_iff (a b : PartId) : compare a b = .eq ↔ a = b := by
  cases a with | mk x =>
  cases b with | mk y =>
  show compare x y = .eq ↔ PartId.mk x = PartId.mk y
  rw [ord_eq_iff (α := String)]
  simp

theorem PartId.cmp_swap (a b : PartId) : compare b a = (compare a b).swap :=
  ord_swap_eq (α := String) a.name b.name

theorem PartId.cmp_lt_trans {a b c : PartId}
    (h1 : compare a b = .lt) (h2 : compare b c = .lt) : compare a c = .lt :=
  ord_lt_trans (α := String) h1 h2

/-- Immutable content digest. -/
structure Digest where
  hex : String
deriving DecidableEq, Repr, BEq, Inhabited

instance : Ord Digest where
  compare a b := compare a.hex b.hex

theorem Digest.cmp_eq_iff (a b : Digest) : compare a b = .eq ↔ a = b := by
  cases a with | mk x =>
  cases b with | mk y =>
  show compare x y = .eq ↔ Digest.mk x = Digest.mk y
  rw [ord_eq_iff (α := String)]
  simp

theorem Digest.cmp_swap (a b : Digest) : compare b a = (compare a b).swap :=
  ord_swap_eq (α := String) a.hex b.hex

theorem Digest.cmp_lt_trans {a b c : Digest}
    (h1 : compare a b = .lt) (h2 : compare b c = .lt) : compare a c = .lt :=
  ord_lt_trans (α := String) h1 h2

structure ActId where
  id : String
deriving DecidableEq, Repr, BEq, Inhabited

structure PubKey where
  bytes : String
deriving DecidableEq, Repr, BEq, Inhabited

structure Sig where
  bytes : String
deriving DecidableEq, Repr, BEq, Inhabited

/-- Multi-operator boundary seal carrying explicit `(opPubKey, payloadDigest, sig)`. -/
structure OperatorSeal where
  opPubKey      : PubKey
  payloadDigest : Digest
  sig           : Sig
deriving DecidableEq, Repr, BEq, Inhabited

/-- Owner kind: individual person or synced group. -/
inductive OwnerKind where
  | person
  | group
deriving DecidableEq, Repr, BEq, Inhabited

/-- Distinct governance owner identity, strictly separated from raw cryptographic `PubKey`s. -/
structure OwnerPrincipalId where
  kind : OwnerKind
  id   : String
deriving DecidableEq, Repr, BEq, Inhabited

/-- Actor kind for Line 7 wakeup taint: humans are never tainted; automated agents are. -/
inductive ActorKind where
  | human
  | agent
deriving DecidableEq, Repr, BEq, Inhabited

def ActorKind.rank : ActorKind → Nat
  | .human => 0
  | .agent => 1

instance : Ord ActorKind where
  compare a b := compare a.rank b.rank

theorem ActorKind.cmp_eq_iff (a b : ActorKind) : compare a b = .eq ↔ a = b := by
  cases a <;> cases b <;> decide

theorem ActorKind.cmp_swap (a b : ActorKind) : compare b a = (compare a b).swap := by
  cases a <;> cases b <;> decide

theorem ActorKind.cmp_lt_trans {a b c : ActorKind}
    (h1 : compare a b = .lt) (h2 : compare b c = .lt) : compare a c = .lt := by
  revert h1 h2
  cases a <;> cases b <;> cases c <;> decide

/-- Caller / reader / delegate principal identity. -/
structure PrincipalId where
  kind : ActorKind
  id   : String
deriving DecidableEq, Repr, BEq, Inhabited

def OwnerPrincipalId.toHumanPrincipal (o : OwnerPrincipalId) : PrincipalId :=
  ⟨.human, o.id⟩

instance : Ord PrincipalId where
  compare a b := cmpThen (compare a.kind b.kind) (compare a.id b.id)

theorem PrincipalId.cmp_eq_iff (a b : PrincipalId) : compare a b = .eq ↔ a = b := by
  cases a with | mk k1 i1 =>
  cases b with | mk k2 i2 =>
  show cmpThen (compare k1 k2) (compare i1 i2) = .eq ↔ PrincipalId.mk k1 i1 = PrincipalId.mk k2 i2
  rw [cmpThen_eq_iff, ActorKind.cmp_eq_iff, ord_eq_iff (α := String)]
  simp

theorem PrincipalId.cmp_swap (a b : PrincipalId) : compare b a = (compare a b).swap := by
  show cmpThen (compare b.kind a.kind) (compare b.id a.id) =
       (cmpThen (compare a.kind b.kind) (compare a.id b.id)).swap
  rw [cmpThen_swap, ActorKind.cmp_swap, ord_swap_eq (α := String)]

theorem PrincipalId.cmp_lt_trans {a b c : PrincipalId}
    (h1 : compare a b = .lt) (h2 : compare b c = .lt) : compare a c = .lt :=
  cmpThen_lt_trans ActorKind.cmp_eq_iff ActorKind.cmp_lt_trans h1 h2
    (fun _ _ ho1 ho2 => ord_lt_trans (α := String) ho1 ho2)

/-! ## §4. Causal Partial Order `BasePoint` over `part-seq(:base, :policy)` -/

/-- Causal partial order tracking `part-seq(:base, :policy)` per deployment.
    Explicitly NEVER uses `:base`'s lane-global stamp or `:admission` sequence,
    closing both the B8 admission leak and cross-deployment merge deadlocks. -/
structure BasePoint where
  entries : List (BaseId × Nat)
deriving DecidableEq, Repr, BEq, Inhabited

namespace BasePoint

def empty : BasePoint := ⟨[]⟩

def single (b : BaseId) (policySeq : Nat) : BasePoint := ⟨[(b, policySeq)]⟩

def seqAtAux (b : BaseId) (acc : Nat) : List (BaseId × Nat) → Nat
  | [] => acc
  | (b', n) :: rest =>
      seqAtAux b (if b' = b then max acc n else acc) rest

def seqAt (bp : BasePoint) (b : BaseId) : Nat :=
  seqAtAux b 0 bp.entries

def advance (bp : BasePoint) (b : BaseId) (policySeq : Nat) : BasePoint :=
  ⟨(b, policySeq) :: bp.entries⟩

def le (p q : BasePoint) : Prop :=
  ∀ b : BaseId, p.seqAt b ≤ q.seqAt b

def join (p q : BasePoint) : BasePoint :=
  ⟨p.entries ++ q.entries⟩

theorem seqAtAux_append (b : BaseId) (acc : Nat) (xs ys : List (BaseId × Nat)) :
    seqAtAux b acc (xs ++ ys) = seqAtAux b (seqAtAux b acc xs) ys := by
  induction xs generalizing acc with
  | nil => rfl
  | cons hd tl ih =>
      rcases hd with ⟨b', n⟩
      simp [seqAtAux, ih]

theorem seqAtAux_max_shift (b : BaseId) (a1 a2 : Nat) (xs : List (BaseId × Nat)) :
    seqAtAux b (max a1 a2) xs = max a1 (seqAtAux b a2 xs) := by
  induction xs generalizing a2 with
  | nil => rfl
  | cons hd tl ih =>
      rcases hd with ⟨b', n⟩
      simp only [seqAtAux]
      split
      · have hassoc : max (max a1 a2) n = max a1 (max a2 n) := by omega
        rw [hassoc, ih]
      · exact ih a2

theorem seqAt_join (p q : BasePoint) (b : BaseId) :
    (p.join q).seqAt b = max (p.seqAt b) (q.seqAt b) := by
  unfold seqAt join
  rw [seqAtAux_append]
  have h0 : max (seqAtAux b 0 p.entries) 0 = seqAtAux b 0 p.entries := by omega
  have h1 := seqAtAux_max_shift b (seqAtAux b 0 p.entries) 0 q.entries
  rw [h0] at h1
  exact h1

theorem seqAt_single_eq (b : BaseId) (n : Nat) :
    (single b n).seqAt b = n := by
  simp [single, seqAt, seqAtAux]

theorem seqAt_single_ne {b1 b2 : BaseId} (hne : b1 ≠ b2) (n : Nat) :
    (single b1 n).seqAt b2 = 0 := by
  simp [single, seqAt, seqAtAux, hne]

end BasePoint

instance : CausalPoint BasePoint where
  le := BasePoint.le
  join := BasePoint.join
  le_refl p b := Nat.le_refl (p.seqAt b)
  le_trans p q r h1 h2 b := Nat.le_trans (h1 b) (h2 b)
  le_join_left p q b := by
    rw [BasePoint.seqAt_join]
    omega
  le_join_right p q b := by
    rw [BasePoint.seqAt_join]
    omega
  join_least p q r hp hq b := by
    rw [BasePoint.seqAt_join]
    have h1 := hp b
    have h2 := hq b
    omega

/-- Cross-deployment mergeability without deadlock:
    Two independent deployments `d1 ≠ d2` yield incomparable `BasePoint`s whose join
    strictly dominates both without requiring a total global order. -/
theorem basePoint_cross_deployment_merge_no_deadlock
    {d1 d2 : DeploymentId} (hne : d1 ≠ d2) (n1 n2 : Nat) (h1 : n1 > 0) (h2 : n2 > 0) :
    let b1 : BaseId := ⟨d1⟩
    let b2 : BaseId := ⟨d2⟩
    let p1 := BasePoint.single b1 n1
    let p2 := BasePoint.single b2 n2
    ¬ BasePoint.le p1 p2 ∧
    ¬ BasePoint.le p2 p1 ∧
    BasePoint.le p1 (BasePoint.join p1 p2) ∧
    BasePoint.le p2 (BasePoint.join p1 p2) := by
  intro b1 b2 p1 p2
  have hbne : b1 ≠ b2 := fun h => hne (congrArg BaseId.deployment h)
  have hbne' : b2 ≠ b1 := fun h => hbne h.symm
  refine ⟨?_, ?_, CausalPoint.le_join_left p1 p2, CausalPoint.le_join_right p1 p2⟩
  · intro hle
    have := hle b1
    rw [BasePoint.seqAt_single_eq, BasePoint.seqAt_single_ne hbne'] at this
    omega
  · intro hle
    have := hle b2
    rw [BasePoint.seqAt_single_eq, BasePoint.seqAt_single_ne hbne] at this
    omega

/-- Per-part sequence counters on a `:base` lane, isolating `:policy` from `:admission` (`B8`). -/
structure BasePartSeqs where
  policySeq    : Nat
  admissionSeq : Nat
  laneStamp    : Nat
deriving DecidableEq, Repr, BEq, Inhabited

/-- Projecting a `:base` lane's `BasePoint` reads ONLY `part-seq(:base, :policy)`. -/
def basePointOf (b : BaseId) (seqs : BasePartSeqs) : BasePoint :=
  BasePoint.single b seqs.policySeq

/-- B8 Admission Isolation: advancing `:base/:admission` (e.g., consuming a single-use invite)
    and bumping `:base`'s lane-global stamp leaves `BasePoint` completely invariant. -/
theorem basePoint_b8_admission_isolated (b : BaseId) (seqs : BasePartSeqs) (k m : Nat) :
    basePointOf b { seqs with
      admissionSeq := seqs.admissionSeq + k,
      laneStamp := seqs.laneStamp + m } = basePointOf b seqs := by
  rfl

/-! ## §5. Orthogonal Part Rights (`RightSet`) & `NarrowingLattice` -/

/-- Orthogonal rights on a lane part: `:see`, `:write`, `:give`, `:release`.
    Zero special part kinds: `inbox` is simply `canWrite = true, canSee = false`. -/
structure RightSet where
  canSee     : Bool := false
  canWrite   : Bool := false
  canGive    : Bool := false
  canRelease : Bool := false
deriving DecidableEq, Repr, BEq, Inhabited

namespace RightSet

def empty    : RightSet := {}
def inbox    : RightSet := { canWrite := true }
def readOnly : RightSet := { canSee := true }
def all      : RightSet := { canSee := true, canWrite := true, canGive := true, canRelease := true }

def boolLe (a b : Bool) : Prop := a = true → b = true

def le (r1 r2 : RightSet) : Prop :=
  boolLe r1.canSee r2.canSee ∧
  boolLe r1.canWrite r2.canWrite ∧
  boolLe r1.canGive r2.canGive ∧
  boolLe r1.canRelease r2.canRelease

def meet (r1 r2 : RightSet) : RightSet :=
  { canSee     := r1.canSee && r2.canSee
  , canWrite   := r1.canWrite && r2.canWrite
  , canGive    := r1.canGive && r2.canGive
  , canRelease := r1.canRelease && r2.canRelease }

def leBool (r1 r2 : RightSet) : Bool :=
  (!r1.canSee || r2.canSee) &&
  (!r1.canWrite || r2.canWrite) &&
  (!r1.canGive || r2.canGive) &&
  (!r1.canRelease || r2.canRelease)

theorem leBool_iff (r1 r2 : RightSet) : leBool r1 r2 = true ↔ le r1 r2 := by
  cases r1; cases r2
  rename_i s1 w1 g1 l1 s2 w2 g2 l2
  cases s1 <;> cases w1 <;> cases g1 <;> cases l1 <;>
  cases s2 <;> cases w2 <;> cases g2 <;> cases l2 <;>
  simp [leBool, le, boolLe]

def toNatMask (r : RightSet) : Nat :=
  (if r.canSee then 1 else 0) +
  (if r.canWrite then 2 else 0) +
  (if r.canGive then 4 else 0) +
  (if r.canRelease then 8 else 0)

theorem toNatMask_inj {a b : RightSet} (h : a.toNatMask = b.toNatMask) : a = b := by
  cases a; cases b
  rename_i s1 w1 g1 l1 s2 w2 g2 l2
  cases s1 <;> cases w1 <;> cases g1 <;> cases l1 <;>
  cases s2 <;> cases w2 <;> cases g2 <;> cases l2 <;>
  simp_all [toNatMask]

end RightSet

instance : Ord RightSet where
  compare a b := compare a.toNatMask b.toNatMask

theorem RightSet.cmp_eq_iff (a b : RightSet) : compare a b = .eq ↔ a = b := by
  change compare a.toNatMask b.toNatMask = .eq ↔ a = b
  rw [ord_eq_iff (α := Nat)]
  exact ⟨RightSet.toNatMask_inj, fun h => by rw [h]⟩

theorem RightSet.cmp_swap (a b : RightSet) : compare b a = (compare a b).swap :=
  ord_swap_eq (α := Nat) a.toNatMask b.toNatMask

theorem RightSet.cmp_lt_trans {a b c : RightSet}
    (h1 : compare a b = .lt) (h2 : compare b c = .lt) : compare a c = .lt :=
  ord_lt_trans (α := Nat) h1 h2

instance : NarrowingLattice RightSet where
  le := RightSet.le
  meet := RightSet.meet
  bot := RightSet.empty
  le_refl r := ⟨id, id, id, id⟩
  le_trans a b c h1 h2 :=
    ⟨fun h => h2.1 (h1.1 h), fun h => h2.2.1 (h1.2.1 h),
     fun h => h2.2.2.1 (h1.2.2.1 h), fun h => h2.2.2.2 (h1.2.2.2 h)⟩
  le_antisymm a b h1 h2 := by
    cases a; cases b
    rename_i s1 w1 g1 l1 s2 w2 g2 l2
    cases s1 <;> cases w1 <;> cases g1 <;> cases l1 <;>
    cases s2 <;> cases w2 <;> cases g2 <;> cases l2 <;>
    simp_all [RightSet.le, RightSet.boolLe]
  meet_le_left a b := by
    cases a; cases b
    simp only [RightSet.le, RightSet.meet, RightSet.boolLe, Bool.and_eq_true]
    exact ⟨fun h => h.1, fun h => h.1, fun h => h.1, fun h => h.1⟩
  meet_le_right a b := by
    cases a; cases b
    simp only [RightSet.le, RightSet.meet, RightSet.boolLe, Bool.and_eq_true]
    exact ⟨fun h => h.2, fun h => h.2, fun h => h.2, fun h => h.2⟩
  le_meet c a b h1 h2 := by
    refine ⟨fun h => ?_, fun h => ?_, fun h => ?_, fun h => ?_⟩
    · simp [RightSet.meet, h1.1 h, h2.1 h]
    · simp [RightSet.meet, h1.2.1 h, h2.2.1 h]
    · simp [RightSet.meet, h1.2.2.1 h, h2.2.2.1 h]
    · simp [RightSet.meet, h1.2.2.2 h, h2.2.2.2 h]
  bot_le r := by
    simp [RightSet.le, RightSet.empty, RightSet.boolLe]

/-- Orthogonality witness: `inbox` is strictly `:write` without `:see`, `:give`, or `:release`. -/
theorem inbox_is_write_without_see :
    RightSet.inbox.canWrite = true ∧
    RightSet.inbox.canSee = false ∧
    RightSet.inbox.canGive = false ∧
    RightSet.inbox.canRelease = false := by
  decide

/-- Orthogonality witness: holding both `:see` and `:write` never grants `:give` or `:release`. -/
theorem see_write_never_implies_give_or_release :
    let rw : RightSet := { canSee := true, canWrite := true }
    ¬ RightSet.le { canGive := true } rw ∧ ¬ RightSet.le { canRelease := true } rw := by
  simp [RightSet.le, RightSet.boolLe]

/-! ## §6. First-Class Non-Bearer `VoucherRef` (`#softland/voucher`) -/

/-- First-class tagged `#softland/voucher` reference embedded in data values.
    Non-bearer: possessing this value grants zero authority on its own; redemption is
    checked, spent, and ended locally on `targetLane`'s own line (obeying A5). -/
structure VoucherRef where
  targetLane : LaneId
  targetPart : PartId
  grantId    : String
  issuer     : PrincipalId
  boundTo    : Option PrincipalId
  maxRights  : RightSet
  singleUse  : Bool
  expiresAt  : Option Nat
deriving DecidableEq, Repr, BEq, Inhabited

def cmpOption {α : Type} (c : α → α → Ordering) : Option α → Option α → Ordering
  | none,   none   => .eq
  | none,   some _ => .lt
  | some _, none   => .gt
  | some x, some y => c x y

theorem cmpOption_eq_iff {α : Type} {c : α → α → Ordering}
    (heq : ∀ x y, c x y = .eq ↔ x = y) (a b : Option α) :
    cmpOption c a b = .eq ↔ a = b := by
  cases a <;> cases b <;> simp [cmpOption, heq]

theorem cmpOption_swap {α : Type} {c : α → α → Ordering}
    (hswap : ∀ x y, c y x = (c x y).swap) (a b : Option α) :
    cmpOption c b a = (cmpOption c a b).swap := by
  cases a <;> cases b
  · rfl
  · rfl
  · rfl
  · exact hswap _ _

theorem cmpOption_lt_trans {α : Type} {c : α → α → Ordering}
    (htr : ∀ {x y z}, c x y = .lt → c y z = .lt → c x z = .lt)
    {a b d : Option α} (h1 : cmpOption c a b = .lt) (h2 : cmpOption c b d = .lt) :
    cmpOption c a d = .lt := by
  cases a <;> cases b <;> cases d <;> simp_all [cmpOption]
  exact htr h1 h2

def VoucherRef.cmp (a b : VoucherRef) : Ordering :=
  cmpThen (compare a.targetLane b.targetLane) <|
  cmpThen (compare a.targetPart b.targetPart) <|
  cmpThen (compare a.grantId b.grantId) <|
  cmpThen (compare a.issuer b.issuer) <|
  cmpThen (cmpOption compare a.boundTo b.boundTo) <|
  cmpThen (compare a.maxRights b.maxRights) <|
  cmpThen (compare a.singleUse b.singleUse) <|
          (cmpOption compare a.expiresAt b.expiresAt)

instance : Ord VoucherRef := ⟨VoucherRef.cmp⟩

theorem VoucherRef.cmp_eq_iff (a b : VoucherRef) : VoucherRef.cmp a b = .eq ↔ a = b := by
  cases a; cases b
  unfold VoucherRef.cmp
  repeat rw [cmpThen_eq_iff]
  rw [LaneId.cmp_eq_iff, PartId.cmp_eq_iff, ord_eq_iff (α := String), PrincipalId.cmp_eq_iff,
      cmpOption_eq_iff PrincipalId.cmp_eq_iff, RightSet.cmp_eq_iff, ord_eq_iff (α := Bool),
      cmpOption_eq_iff (ord_eq_iff (α := Nat))]
  simp

theorem VoucherRef.cmp_swap (a b : VoucherRef) : VoucherRef.cmp b a = (VoucherRef.cmp a b).swap := by
  unfold VoucherRef.cmp
  repeat rw [cmpThen_swap]
  rw [LaneId.cmp_swap, PartId.cmp_swap, ord_swap_eq (α := String) a.grantId b.grantId,
      PrincipalId.cmp_swap, cmpOption_swap PrincipalId.cmp_swap,
      RightSet.cmp_swap, ord_swap_eq (α := Bool) a.singleUse b.singleUse,
      cmpOption_swap (fun x y => ord_swap_eq (α := Nat) x y)]

theorem VoucherRef.cmp_lt_trans {a b c : VoucherRef}
    (h1 : VoucherRef.cmp a b = .lt) (h2 : VoucherRef.cmp b c = .lt) :
    VoucherRef.cmp a c = .lt := by
  unfold VoucherRef.cmp at h1 h2 ⊢
  refine cmpThen_lt_trans LaneId.cmp_eq_iff LaneId.cmp_lt_trans h1 h2 ?_
  intro _ _ h1 h2
  refine cmpThen_lt_trans PartId.cmp_eq_iff PartId.cmp_lt_trans h1 h2 ?_
  intro _ _ h1 h2
  refine cmpThen_lt_trans (ord_eq_iff (α := String)) (ord_lt_trans (α := String)) h1 h2 ?_
  intro _ _ h1 h2
  refine cmpThen_lt_trans PrincipalId.cmp_eq_iff PrincipalId.cmp_lt_trans h1 h2 ?_
  intro _ _ h1 h2
  refine cmpThen_lt_trans (cmpOption_eq_iff (c := compare) PrincipalId.cmp_eq_iff)
    (fun h1 h2 => cmpOption_lt_trans (c := compare) PrincipalId.cmp_lt_trans h1 h2) h1 h2 ?_
  intro _ _ h1 h2
  refine cmpThen_lt_trans RightSet.cmp_eq_iff RightSet.cmp_lt_trans h1 h2 ?_
  intro _ _ h1 h2
  refine cmpThen_lt_trans (ord_eq_iff (α := Bool)) (ord_lt_trans (α := Bool)) h1 h2 ?_
  intro _ _ h1 h2
  exact cmpOption_lt_trans (c := compare) (ord_lt_trans (α := Nat)) h1 h2

/-! ## §7. Open `Val` Domain (No BigDecimal, Canonical Total Order, Voucher Stripping) -/

/-- Open Softland data value domain.
    - Explicitly excludes `BigDecimal` (only exact `Int`, eliminating the 47s task-thread stall).
    - Includes first-class `#softland/voucher` (`Val.voucher`) for mechanical stripping on promotion.
    - Includes open tagged extension `Val.ext` so Waist 2 can carry future tagged byte payloads. -/
inductive Val where
  | nil
  | bool    (b : Bool)
  | int     (i : Int)
  | str     (s : String)
  | kw      (k : String)
  | bytes   (bs : List UInt8)
  | digest  (d : Digest)
  | voucher (v : VoucherRef)
  | vec     (xs : List Val)
  | map     (kvs : List (Val × Val))
  | set     (xs : List Val)
  | ext     (tag : String) (payload : List UInt8)
deriving Repr, BEq, Inhabited

/-- Open algebraic typeclass for value domains carrying canonical total order,
    byte-size metering, and mechanical voucher stripping. -/
class ValueDomain (V : Type) where
  cmp : V → V → Ordering
  byteSize : V → Nat
  extractVouchers : V → List VoucherRef
  stripVouchers : V → V
  cmp_eq_iff : ∀ x y, cmp x y = .eq ↔ x = y
  cmp_swap : ∀ x y, cmp y x = (cmp x y).swap
  cmp_lt_trans : ∀ {x y z}, cmp x y = .lt → cmp y z = .lt → cmp x z = .lt
  byteSize_pos : ∀ v, byteSize v ≥ 1
  extractVouchers_strip_empty : ∀ v, extractVouchers (stripVouchers v) = []
  stripVouchers_idempotent : ∀ v, stripVouchers (stripVouchers v) = stripVouchers v

namespace Val

def tagRank : Val → Nat
  | .nil       => 0
  | .bool _    => 1
  | .int _     => 2
  | .str _     => 3
  | .kw _      => 4
  | .bytes _   => 5
  | .digest _  => 6
  | .voucher _ => 7
  | .vec _     => 8
  | .map _     => 9
  | .set _     => 10
  | .ext _ _   => 11

mutual
def cmp : Val → Val → Ordering
  | .nil,         .nil         => .eq
  | .bool a,      .bool b      => compare a b
  | .int a,       .int b       => compare a b
  | .str a,       .str b       => compare a b
  | .kw a,        .kw b        => compare a b
  | .bytes a,     .bytes b     => compare a b
  | .digest a,    .digest b    => compare a b
  | .voucher a,   .voucher b   => VoucherRef.cmp a b
  | .vec a,       .vec b       => cmpList a b
  | .map a,       .map b       => cmpPairs a b
  | .set a,       .set b       => cmpList a b
  | .ext t1 p1,   .ext t2 p2   => cmpThen (compare t1 t2) (compare p1 p2)
  | x,            y            => compare x.tagRank y.tagRank

def cmpList : List Val → List Val → Ordering
  | [],      []      => .eq
  | [],      _ :: _  => .lt
  | _ :: _,  []      => .gt
  | x :: xs, y :: ys => cmpThen (cmp x y) (cmpList xs ys)

def cmpPairs : List (Val × Val) → List (Val × Val) → Ordering
  | [],               []               => .eq
  | [],               _ :: _           => .lt
  | _ :: _,           []               => .gt
  | (k1, v1) :: rest1, (k2, v2) :: rest2 =>
      cmpThen (cmp k1 k2) (cmpThen (cmp v1 v2) (cmpPairs rest1 rest2))
end

theorem cmp_diff_tag {x y : Val} (h : x.tagRank ≠ y.tagRank) :
    cmp x y = compare x.tagRank y.tagRank := by
  cases x <;> cases y <;> simp_all [tagRank, cmp]

mutual
theorem cmp_eq_iff (x y : Val) : cmp x y = .eq ↔ x = y := by
  by_cases htag : x.tagRank = y.tagRank
  · cases x <;> cases y <;> (simp only [tagRank] at htag; try omega)
    · simp [cmp]
    · simp only [cmp]; rw [ord_eq_iff (α := Bool)]; simp
    · simp only [cmp]; rw [ord_eq_iff (α := Int)]; simp
    · simp only [cmp]; rw [ord_eq_iff (α := String)]; simp
    · simp only [cmp]; rw [ord_eq_iff (α := String)]; simp
    · simp only [cmp]; rw [ord_eq_iff (α := List UInt8)]; simp
    · simp only [cmp]; rw [Digest.cmp_eq_iff]; simp
    · simp only [cmp]; rw [VoucherRef.cmp_eq_iff]; simp
    · simp only [cmp]; rw [cmpList_eq_iff]; simp
    · simp only [cmp]; rw [cmpPairs_eq_iff]; simp
    · simp only [cmp]; rw [cmpList_eq_iff]; simp
    · simp only [cmp]; rw [cmpThen_eq_iff, ord_eq_iff (α := String), ord_eq_iff (α := List UInt8)]; simp
  · rw [cmp_diff_tag htag]
    constructor
    · intro heq
      have : x.tagRank = y.tagRank := (ord_eq_iff (α := Nat) _ _).1 heq
      exact False.elim (htag this)
    · intro hxy
      exact False.elim (htag (congrArg tagRank hxy))

theorem cmpList_eq_iff : ∀ (xs ys : List Val), cmpList xs ys = .eq ↔ xs = ys
  | [],      []      => by simp [cmpList]
  | [],      _ :: _  => by simp [cmpList]
  | _ :: _,  []      => by simp [cmpList]
  | x :: xs, y :: ys => by simp [cmpList, cmpThen_eq_iff, cmp_eq_iff, cmpList_eq_iff]

theorem cmpPairs_eq_iff : ∀ (xs ys : List (Val × Val)), cmpPairs xs ys = .eq ↔ xs = ys
  | [],               []               => by simp [cmpPairs]
  | [],               _ :: _           => by simp [cmpPairs]
  | _ :: _,           []               => by simp [cmpPairs]
  | (k1, v1) :: r1, (k2, v2) :: r2 => by
      simp only [cmpPairs, cmpThen_eq_iff, cmp_eq_iff, cmpPairs_eq_iff, List.cons.injEq, Prod.mk.injEq]
      exact ⟨fun ⟨h1, h2, h3⟩ => ⟨⟨h1, h2⟩, h3⟩, fun ⟨⟨h1, h2⟩, h3⟩ => ⟨h1, h2, h3⟩⟩
end

theorem cmp_refl (x : Val) : cmp x x = .eq :=
  (cmp_eq_iff x x).2 rfl

mutual
theorem cmp_swap (x y : Val) : cmp y x = (cmp x y).swap := by
  by_cases htag : x.tagRank = y.tagRank
  · cases x <;> cases y <;> simp only [tagRank] at htag
    all_goals first
      | omega
      | rfl
      | exact ord_swap_eq (α := Bool) _ _
      | exact ord_swap_eq (α := Int) _ _
      | exact ord_swap_eq (α := String) _ _
      | exact ord_swap_eq (α := List UInt8) _ _
      | exact Digest.cmp_swap _ _
      | exact VoucherRef.cmp_swap _ _
      | exact cmpList_swap _ _
      | exact cmpPairs_swap _ _
      | (simp only [cmp]; rw [cmpThen_swap, ord_swap_eq (α := String), ord_swap_eq (α := List UInt8)])
  · have htag' : y.tagRank ≠ x.tagRank := fun h => htag h.symm
    rw [cmp_diff_tag htag, cmp_diff_tag htag']
    exact ord_swap_eq (α := Nat) x.tagRank y.tagRank

theorem cmpList_swap : ∀ (xs ys : List Val), cmpList ys xs = (cmpList xs ys).swap
  | [],      []      => rfl
  | [],      _ :: _  => rfl
  | _ :: _,  []      => rfl
  | x :: xs, y :: ys => by
      simp only [cmpList]
      rw [cmpThen_swap, cmp_swap, cmpList_swap]

theorem cmpPairs_swap : ∀ (xs ys : List (Val × Val)), cmpPairs ys xs = (cmpPairs xs ys).swap
  | [],              []              => rfl
  | [],              _ :: _          => rfl
  | _ :: _,          []              => rfl
  | (k1, v1) :: r1,  (k2, v2) :: r2  => by
      simp only [cmpPairs]
      rw [cmpThen_swap, cmpThen_swap, cmp_swap k1 k2, cmp_swap v1 v2, cmpPairs_swap r1 r2]
end

mutual
theorem cmp_lt_trans : ∀ {x y z : Val}, cmp x y = .lt → cmp y z = .lt → cmp x z = .lt := by
  intro x y z h1 h2
  by_cases hxy : x.tagRank = y.tagRank
  · by_cases hyz : y.tagRank = z.tagRank
    · cases x <;> cases y <;> (simp only [tagRank] at hxy; try omega) <;>
        cases z <;> (simp only [tagRank] at hyz; try omega)
      all_goals first
        | cases h1
        | exact ord_lt_trans (α := Bool) h1 h2
        | exact ord_lt_trans (α := Int) h1 h2
        | exact ord_lt_trans (α := String) h1 h2
        | exact ord_lt_trans (α := List UInt8) h1 h2
        | exact Digest.cmp_lt_trans h1 h2
        | exact VoucherRef.cmp_lt_trans h1 h2
        | exact cmpList_lt_trans h1 h2
        | exact cmpPairs_lt_trans h1 h2
        | exact cmpThen_lt_trans (ord_eq_iff (α := String)) (ord_lt_trans (α := String)) h1 h2
            (fun _ _ ho1 ho2 => ord_lt_trans (α := List UInt8) ho1 ho2)
    · rw [cmp_diff_tag hyz] at h2
      have hxz : x.tagRank ≠ z.tagRank := by omega
      rw [cmp_diff_tag hxz, hxy]
      exact h2
  · rw [cmp_diff_tag hxy] at h1
    by_cases hyz : y.tagRank = z.tagRank
    · have hxz : x.tagRank ≠ z.tagRank := by omega
      rw [cmp_diff_tag hxz, ← hyz]
      exact h1
    · rw [cmp_diff_tag hyz] at h2
      have hlt : compare x.tagRank z.tagRank = .lt := ord_lt_trans (α := Nat) h1 h2
      have hxz : x.tagRank ≠ z.tagRank := by
        intro heq; rw [heq, ord_refl (α := Nat)] at hlt; cases hlt
      rw [cmp_diff_tag hxz]
      exact hlt

theorem cmpList_lt_trans :
    ∀ {xs ys zs : List Val}, cmpList xs ys = .lt → cmpList ys zs = .lt → cmpList xs zs = .lt
  | [],      _ :: _,  _ :: _,  _,  _  => rfl
  | x :: xs, y :: ys, z :: zs, h1, h2 => by
      simp only [cmpList, cmpThen_lt_iff] at h1 h2 ⊢
      rcases h1 with h1lt | ⟨h1eq, h1r⟩
      · rcases h2 with h2lt | ⟨h2eq, _⟩
        · exact Or.inl (cmp_lt_trans h1lt h2lt)
        · have hyz : y = z := (cmp_eq_iff y z).1 h2eq
          subst hyz
          exact Or.inl h1lt
      · have hxy : x = y := (cmp_eq_iff x y).1 h1eq
        subst hxy
        rcases h2 with h2lt | ⟨h2eq, h2r⟩
        · exact Or.inl h2lt
        · exact Or.inr ⟨h2eq, cmpList_lt_trans h1r h2r⟩
  | [],      [],      _,       h1, _  => by cases h1
  | _ :: _,  [],      _,       h1, _  => by cases h1
  | [],      _ :: _,  [],      _,  h2 => by cases h2
  | _ :: _,  _ :: _,  [],      _,  h2 => by cases h2

theorem cmpPairs_lt_trans :
    ∀ {xs ys zs : List (Val × Val)},
      cmpPairs xs ys = .lt → cmpPairs ys zs = .lt → cmpPairs xs zs = .lt
  | [],             _ :: _,         _ :: _,         _,  _  => rfl
  | (k1, v1) :: r1, (k2, v2) :: r2, (k3, v3) :: r3, h1, h2 => by
      simp only [cmpPairs, cmpThen_lt_iff] at h1 h2 ⊢
      rcases h1 with hk1lt | ⟨hk1eq, hv1⟩
      · rcases h2 with hk2lt | ⟨hk2eq, _⟩
        · exact Or.inl (cmp_lt_trans hk1lt hk2lt)
        · have hk23 : k2 = k3 := (cmp_eq_iff k2 k3).1 hk2eq
          subst hk23
          exact Or.inl hk1lt
      · have hk12 : k1 = k2 := (cmp_eq_iff k1 k2).1 hk1eq
        subst hk12
        rcases h2 with hk2lt | ⟨hk2eq, hv2⟩
        · exact Or.inl hk2lt
        · refine Or.inr ⟨hk2eq, ?_⟩
          rcases hv1 with hv1lt | ⟨hv1eq, hr1⟩
          · rcases hv2 with hv2lt | ⟨hv2eq, _⟩
            · exact Or.inl (cmp_lt_trans hv1lt hv2lt)
            · have hv23 : v2 = v3 := (cmp_eq_iff v2 v3).1 hv2eq
              subst hv23
              exact Or.inl hv1lt
          · have hv12 : v1 = v2 := (cmp_eq_iff v1 v2).1 hv1eq
            subst hv12
            rcases hv2 with hv2lt | ⟨hv2eq, hr2⟩
            · exact Or.inl hv2lt
            · exact Or.inr ⟨hv2eq, cmpPairs_lt_trans hr1 hr2⟩
  | [],             [],             _,              h1, _  => by cases h1
  | _ :: _,         [],             _,              h1, _  => by cases h1
  | [],             _ :: _,         [],             _,  h2 => by cases h2
  | _ :: _,         _ :: _,         [],             _,  h2 => by cases h2
end

/-- Kernel-checked `DecidableEq Val` derived directly from canonical `Val.cmp_eq_iff`. -/
instance : DecidableEq Val := fun a b =>
  if h : cmp a b = .eq then
    isTrue ((cmp_eq_iff a b).1 h)
  else
    isFalse (fun heq => h ((cmp_eq_iff a b).2 heq))

/-- Canonical set insertion (strictly ascending under `Val.cmp`, deduplicated). -/
def insertSorted (x : Val) : List Val → List Val
  | [] => [x]
  | y :: ys =>
      match cmp x y with
      | .lt => x :: y :: ys
      | .eq => y :: ys
      | .gt => y :: insertSorted x ys

def canonicalSet (xs : List Val) : List Val :=
  xs.foldl (fun acc x => insertSorted x acc) []

/-- Canonical map insertion (strictly ascending keys under `Val.cmp`, last-write-wins on duplicate key). -/
def insertMapSorted (k v : Val) : List (Val × Val) → List (Val × Val)
  | [] => [(k, v)]
  | (k', v') :: rest =>
      match cmp k k' with
      | .lt => (k, v) :: (k', v') :: rest
      | .eq => (k, v) :: rest
      | .gt => (k', v') :: insertMapSorted k v rest

def canonicalMap (kvs : List (Val × Val)) : List (Val × Val) :=
  kvs.foldl (fun acc (k, v) => insertMapSorted k v acc) []

def lookupMap (k : Val) : List (Val × Val) → Option Val
  | [] => none
  | (k', v') :: rest => if k = k' then some v' else lookupMap k rest

def removeMapKey (k : Val) : List (Val × Val) → List (Val × Val)
  | [] => []
  | (k', v') :: rest => if k = k' then removeMapKey k rest else (k', v') :: removeMapKey k rest

/-- Strictly sorted predicate under `Val.cmp`. -/
def IsStrictSorted : List Val → Prop
  | [] => True
  | [_] => True
  | x :: y :: rest => cmp x y = .lt ∧ IsStrictSorted (y :: rest)

theorem insertSorted_head_lt {x y : Val} {ys : List Val}
    (h1 : cmp y x = .lt) (h2 : ∀ z, ys.head? = some z → cmp y z = .lt) :
    ∀ z, (insertSorted x ys).head? = some z → cmp y z = .lt := by
  cases ys with
  | nil =>
      intro z hz
      simp [insertSorted] at hz
      subst hz
      exact h1
  | cons w ws =>
      intro z hz
      simp only [insertSorted] at hz
      cases hxw : cmp x w with
      | lt =>
          rw [hxw] at hz; simp at hz; subst hz; exact h1
      | eq =>
          rw [hxw] at hz; simp at hz; subst hz; exact h2 w rfl
      | gt =>
          rw [hxw] at hz; simp at hz; subst hz; exact h2 w rfl

theorem insertSorted_preserves_sorted (x : Val) :
    ∀ {xs : List Val}, IsStrictSorted xs → IsStrictSorted (insertSorted x xs)
  | [], _ => trivial
  | [y], _ => by
      simp only [insertSorted]
      cases h : cmp x y with
      | lt => exact ⟨h, trivial⟩
      | eq => trivial
      | gt =>
          have hlt : cmp y x = .lt := by rw [cmp_swap x y, h]; rfl
          exact ⟨hlt, trivial⟩
  | y :: w :: ws, ⟨hyw, hrest⟩ => by
      unfold insertSorted
      cases hxy : cmp x y with
      | lt => exact ⟨hxy, hyw, hrest⟩
      | eq => exact ⟨hyw, hrest⟩
      | gt =>
          have hyx : cmp y x = .lt := by rw [cmp_swap x y, hxy]; rfl
          have hsub : IsStrictSorted (insertSorted x (w :: ws)) :=
            insertSorted_preserves_sorted x hrest
          have hhd : ∀ z, (insertSorted x (w :: ws)).head? = some z → cmp y z = .lt :=
            insertSorted_head_lt hyx (fun z hz => by simp at hz; subst hz; exact hyw)
          generalize hrec : insertSorted x (w :: ws) = recList at hsub hhd ⊢
          cases recList with
          | nil => trivial
          | cons z zs => exact ⟨hhd z rfl, hsub⟩

theorem canonicalSet_sorted (xs : List Val) : IsStrictSorted (canonicalSet xs) := by
  unfold canonicalSet
  suffices ∀ (acc : List Val), IsStrictSorted acc →
      IsStrictSorted (xs.foldl (fun a x => insertSorted x a) acc) from
    this [] trivial
  induction xs with
  | nil => intro acc hacc; exact hacc
  | cons hd tl ih =>
      intro acc hacc
      exact ih (insertSorted hd acc) (insertSorted_preserves_sorted hd hacc)

/-- Strictly key-sorted predicate for canonical maps. -/
def IsKeySorted : List (Val × Val) → Prop
  | [] => True
  | [_] => True
  | (k1, _) :: (k2, v2) :: rest => cmp k1 k2 = .lt ∧ IsKeySorted ((k2, v2) :: rest)

theorem insertMapSorted_head_lt {k v k0 : Val} {rest : List (Val × Val)}
    (h1 : cmp k0 k = .lt) (h2 : ∀ kv, rest.head? = some kv → cmp k0 kv.1 = .lt) :
    ∀ kv, (insertMapSorted k v rest).head? = some kv → cmp k0 kv.1 = .lt := by
  cases rest with
  | nil =>
      intro kv hkv; simp [insertMapSorted] at hkv; subst hkv; exact h1
  | cons p ps =>
      rcases p with ⟨kp, vp⟩
      intro kv hkv
      simp only [insertMapSorted] at hkv
      cases hkk : cmp k kp with
      | lt => rw [hkk] at hkv; simp at hkv; subst hkv; exact h1
      | eq => rw [hkk] at hkv; simp at hkv; subst hkv; exact h1
      | gt => rw [hkk] at hkv; simp at hkv; subst hkv; exact h2 (kp, vp) rfl

theorem insertMapSorted_preserves_sorted (k v : Val) :
    ∀ {kvs : List (Val × Val)}, IsKeySorted kvs → IsKeySorted (insertMapSorted k v kvs)
  | [], _ => trivial
  | [(k1, v1)], _ => by
      simp only [insertMapSorted]
      cases h : cmp k k1 with
      | lt => exact ⟨h, trivial⟩
      | eq => trivial
      | gt =>
          have hlt : cmp k1 k = .lt := by rw [cmp_swap k k1, h]; rfl
          exact ⟨hlt, trivial⟩
  | (k1, v1) :: (k2, v2) :: rest, ⟨hk12, hrest⟩ => by
      unfold insertMapSorted
      cases hkk : cmp k k1 with
      | lt => exact ⟨hkk, hk12, hrest⟩
      | eq =>
          have heq : k = k1 := (cmp_eq_iff k k1).1 hkk
          subst heq
          exact ⟨hk12, hrest⟩
      | gt =>
          have hk1k : cmp k1 k = .lt := by rw [cmp_swap k k1, hkk]; rfl
          have hsub : IsKeySorted (insertMapSorted k v ((k2, v2) :: rest)) :=
            insertMapSorted_preserves_sorted k v hrest
          have hhd : ∀ kv, (insertMapSorted k v ((k2, v2) :: rest)).head? = some kv →
              cmp k1 kv.1 = .lt :=
            insertMapSorted_head_lt hk1k (fun kv hkv => by simp at hkv; subst hkv; exact hk12)
          generalize hrec : insertMapSorted k v ((k2, v2) :: rest) = recList at hsub hhd ⊢
          cases recList with
          | nil => trivial
          | cons p ps =>
              rcases p with ⟨kp, vp⟩
              exact ⟨hhd (kp, vp) rfl, hsub⟩

theorem canonicalMap_keySorted (kvs : List (Val × Val)) :
    IsKeySorted (canonicalMap kvs) := by
  unfold canonicalMap
  suffices ∀ (acc : List (Val × Val)), IsKeySorted acc →
      IsKeySorted (kvs.foldl (fun a kv => insertMapSorted kv.1 kv.2 a) acc) from
    this [] trivial
  induction kvs with
  | nil => intro acc hacc; exact hacc
  | cons hd tl ih =>
      intro acc hacc
      exact ih (insertMapSorted hd.1 hd.2 acc) (insertMapSorted_preserves_sorted hd.1 hd.2 hacc)

-- Deterministic byte-size estimation for metered evaluation (strictly ≥ 1).
mutual
/-- Byte-size cost of a `Val` (strictly ≥ 1). -/
def byteSize : Val → Nat
  | .nil        => 1
  | .bool _     => 1
  | .int _      => 8
  | .str s      => 1 + s.utf8ByteSize
  | .kw k       => 1 + k.utf8ByteSize
  | .bytes bs   => 1 + bs.length
  | .digest d   => 1 + d.hex.utf8ByteSize
  | .voucher v  => 16 + v.grantId.utf8ByteSize + v.targetLane.name.utf8ByteSize
  | .vec xs     => 1 + byteSizeList xs
  | .map kvs    => 1 + byteSizePairs kvs
  | .set xs     => 1 + byteSizeList xs
  | .ext tag bs => 1 + tag.utf8ByteSize + bs.length

def byteSizeList : List Val → Nat
  | [] => 0
  | x :: xs => byteSize x + byteSizeList xs

def byteSizePairs : List (Val × Val) → Nat
  | [] => 0
  | (k, v) :: rest => byteSize k + byteSize v + byteSizePairs rest
end

theorem byteSize_pos (v : Val) : byteSize v ≥ 1 := by
  cases v <;> simp [byteSize] <;> omega

-- Collect all embedded `#softland/voucher` references at arbitrary nesting depth.
mutual
/-- Extract every nested `#softland/voucher` inside a `Val`. -/
def extractVouchers : Val → List VoucherRef
  | .voucher v  => [v]
  | .vec xs     => extractVouchersList xs
  | .map kvs    => extractVouchersPairs kvs
  | .set xs     => extractVouchersList xs
  | _           => []

def extractVouchersList : List Val → List VoucherRef
  | []      => []
  | x :: xs => extractVouchers x ++ extractVouchersList xs

def extractVouchersPairs : List (Val × Val) → List VoucherRef
  | []             => []
  | (k, v) :: rest => extractVouchers k ++ extractVouchers v ++ extractVouchersPairs rest
end

-- Mechanically strip all embedded `#softland/voucher` values recursively (for safe promotion).
mutual
/-- Strip every nested `#softland/voucher` inside a `Val`, replacing it with `Val.nil`. -/
def stripVouchers : Val → Val
  | .voucher _  => .nil
  | .vec xs     => .vec (stripVouchersList xs)
  | .map kvs    => .map (stripVouchersPairs kvs)
  | .set xs     => .set (stripVouchersList xs)
  | v           => v

def stripVouchersList : List Val → List Val
  | []      => []
  | x :: xs => stripVouchers x :: stripVouchersList xs

def stripVouchersPairs : List (Val × Val) → List (Val × Val)
  | []             => []
  | (k, v) :: rest => (stripVouchers k, stripVouchers v) :: stripVouchersPairs rest
end

mutual
theorem extractVouchers_strip_empty : ∀ (v : Val), extractVouchers (stripVouchers v) = []
  | .nil       => rfl
  | .bool _    => rfl
  | .int _     => rfl
  | .str _     => rfl
  | .kw _      => rfl
  | .bytes _   => rfl
  | .digest _  => rfl
  | .voucher _ => rfl
  | .vec xs    => extractVouchersList_strip_empty xs
  | .map kvs   => extractVouchersPairs_strip_empty kvs
  | .set xs    => extractVouchersList_strip_empty xs
  | .ext _ _   => rfl

theorem extractVouchersList_strip_empty :
    ∀ (xs : List Val), extractVouchersList (stripVouchersList xs) = []
  | []      => rfl
  | x :: xs => by
      simp [stripVouchersList, extractVouchersList,
            extractVouchers_strip_empty x, extractVouchersList_strip_empty xs]

theorem extractVouchersPairs_strip_empty :
    ∀ (kvs : List (Val × Val)), extractVouchersPairs (stripVouchersPairs kvs) = []
  | []             => rfl
  | (k, v) :: rest => by
      simp [stripVouchersPairs, extractVouchersPairs,
            extractVouchers_strip_empty k, extractVouchers_strip_empty v,
            extractVouchersPairs_strip_empty rest]
end

mutual
theorem stripVouchers_idempotent : ∀ (v : Val), stripVouchers (stripVouchers v) = stripVouchers v
  | .nil       => rfl
  | .bool _    => rfl
  | .int _     => rfl
  | .str _     => rfl
  | .kw _      => rfl
  | .bytes _   => rfl
  | .digest _  => rfl
  | .voucher _ => rfl
  | .vec xs    => congrArg Val.vec (stripVouchersList_idempotent xs)
  | .map kvs   => congrArg Val.map (stripVouchersPairs_idempotent kvs)
  | .set xs    => congrArg Val.set (stripVouchersList_idempotent xs)
  | .ext _ _   => rfl

theorem stripVouchersList_idempotent :
    ∀ (xs : List Val), stripVouchersList (stripVouchersList xs) = stripVouchersList xs
  | []      => rfl
  | x :: xs => by
      simp [stripVouchersList, stripVouchers_idempotent x, stripVouchersList_idempotent xs]

theorem stripVouchersPairs_idempotent :
    ∀ (kvs : List (Val × Val)),
      stripVouchersPairs (stripVouchersPairs kvs) = stripVouchersPairs kvs
  | []             => rfl
  | (k, v) :: rest => by
      simp [stripVouchersPairs, stripVouchers_idempotent k, stripVouchers_idempotent v,
            stripVouchersPairs_idempotent rest]
end

mutual
theorem stripVouchers_preserves_voucher_free :
    ∀ (v : Val), extractVouchers v = [] → stripVouchers v = v
  | .nil,       _ => rfl
  | .bool _,    _ => rfl
  | .int _,     _ => rfl
  | .str _,     _ => rfl
  | .kw _,      _ => rfl
  | .bytes _,   _ => rfl
  | .digest _,  _ => rfl
  | .voucher _, h => by simp [extractVouchers] at h
  | .vec xs,    h => congrArg Val.vec (stripVouchersList_preserves_voucher_free xs h)
  | .map kvs,   h => congrArg Val.map (stripVouchersPairs_preserves_voucher_free kvs h)
  | .set xs,    h => congrArg Val.set (stripVouchersList_preserves_voucher_free xs h)
  | .ext _ _,   _ => rfl

theorem stripVouchersList_preserves_voucher_free :
    ∀ (xs : List Val), extractVouchersList xs = [] → stripVouchersList xs = xs
  | [],      _ => rfl
  | x :: xs, h => by
      simp [extractVouchersList] at h
      simp [stripVouchersList, stripVouchers_preserves_voucher_free x h.1,
            stripVouchersList_preserves_voucher_free xs h.2]

theorem stripVouchersPairs_preserves_voucher_free :
    ∀ (kvs : List (Val × Val)), extractVouchersPairs kvs = [] → stripVouchersPairs kvs = kvs
  | [],             _ => rfl
  | (k, v) :: rest, h => by
      simp [extractVouchersPairs] at h
      simp [stripVouchersPairs, stripVouchers_preserves_voucher_free k h.1,
            stripVouchers_preserves_voucher_free v h.2.1,
            stripVouchersPairs_preserves_voucher_free rest h.2.2]
end

end Val

instance : Ord Val := ⟨Val.cmp⟩

instance : ValueDomain Val where
  cmp := Val.cmp
  byteSize := Val.byteSize
  extractVouchers := Val.extractVouchers
  stripVouchers := Val.stripVouchers
  cmp_eq_iff := Val.cmp_eq_iff
  cmp_swap := Val.cmp_swap
  cmp_lt_trans := Val.cmp_lt_trans
  byteSize_pos := Val.byteSize_pos
  extractVouchers_strip_empty := Val.extractVouchers_strip_empty
  stripVouchers_idempotent := Val.stripVouchers_idempotent

/-! ## §8. Shared Verdict, Evaluation Modes, Primitive Metadata, & Recorded Judged Acts -/

/-- Gate verdict recorded on a line (Line 1). Refused acts change no state and gap no `part-seq`. -/
inductive Verdict where
  | taken
  | refused (reason : String)
deriving DecidableEq, Repr, BEq, Inhabited

/-- Execution modes enforcing Waist-1 capability boundaries. -/
inductive EvalMode where
  | validator
  | fold
  | view
  | tool
deriving DecidableEq, Repr, BEq, Inhabited

/-- Primitive capability classes checked on every `:prim` invocation. -/
inductive PrimCapability where
  | pure
  | ownLaneRead
  | crossLaneRead
  | metaPrimitives
  | externalEgress
deriving DecidableEq, Repr, BEq, Inhabited

/-- Mode-scoped capability gate:
    - `validator` and `fold` CANNOT perform `crossLaneRead` (Never 2 by construction) or `externalEgress`.
    - `view` and `tool` CANNOT perform silent `externalEgress` (Never 6 by construction; requires `Release`). -/
def modeAllows (m : EvalMode) (c : PrimCapability) : Bool :=
  match m, c with
  | .validator, .pure           => true
  | .validator, .ownLaneRead    => true
  | .validator, _               => false
  | .fold,      .pure           => true
  | .fold,      .ownLaneRead    => true
  | .fold,      _               => false
  | .view,      .externalEgress => false
  | .view,      _               => true
  | .tool,      .externalEgress => false
  | .tool,      _               => true

structure PrimId where
  name : String
deriving DecidableEq, Repr, BEq, Inhabited

inductive ValType where
  | tAny
  | tNil
  | tBool
  | tInt
  | tStr
  | tKw
  | tBytes
  | tDigest
  | tVoucher
  | tVec
  | tMap
  | tSet
  | tExt
deriving DecidableEq, Repr, BEq, Inhabited

/-- Line 1 recorded judged act:
    - Carries `(verdict, ruleDigest, basePoint)` so old acts are never retroactively re-judged (`A7`).
    - `partSeq` is `some n` (contiguous per part) iff `verdict = .taken`; `none` iff `verdict = .refused` (`S33`).
    - Internal `laneStamp` is NEVER exposed in `SenderAnswer` or reader projections. -/
structure JudgedAct where
  actId         : ActId
  lane          : LaneId
  part          : PartId
  partSeq       : Option Nat
  laneStamp     : Nat
  sender        : PrincipalId
  seenBasePoint : BasePoint
  verdict       : Verdict
  ruleDigest    : Digest
  basePoint     : BasePoint
  payload       : Val
deriving DecidableEq, Repr, BEq, Inhabited

end SoftlandWaist.Waist1
