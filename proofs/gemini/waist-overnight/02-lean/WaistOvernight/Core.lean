/-
  WaistOvernight/Core.lean

  Wave 2 Side A — Waist-1 Open-Interface Core Formalization (7-Line Anchoring)
  Pure Lean 4 (v4.36.0), zero external dependencies, 0 sorry, 0 custom axioms.

  Parameterizes open branches (Calls 1–6) rather than settling Sid's calls:
  - Open algebraic typeclasses: `CausalOrder`, `RightLattice`, `ValueCarrier`
  - Concrete canonical carriers: `BasePoint`, `CausalStamp`, `StdRight`, `Voucher`, `OpenVal`
  - Call 3 container grain toggle: `GrainMode.partsInLane` vs `GrainMode.separateLanes`
  - Call 4 / Call 5 governance toggle: `GovFloorPolicy` (`s72Only`, `waist1Floor_S72_S73`, `strictMajorityInFloor`)
  - Call 6b causal `seen` + optional compare-and-set (`casExpectedSeq`) vs last-write-wins (`none`)
-/

namespace WaistOvernight

/-! ## 1. Identifiers, Principals, & Container Grain (Call 3) -/

/-- Lane identifier: `:base` is distinguished from ordinary inhabited lanes. -/
inductive LaneId where
  | base : LaneId
  | named : String → LaneId
  deriving DecidableEq, Repr

instance : BEq LaneId where
  beq
    | .base, .base => true
    | .named a, .named b => a == b
    | _, _ => false

instance : LawfulBEq LaneId where
  eq_of_beq {a b} h := by
    cases a <;> cases b <;> simp [BEq.beq] at h
    · rfl
    · exact congrArg LaneId.named h
  rfl {a} := by
    cases a <;> simp [BEq.beq]

/-- Named reader-parts inside a lane (Call 3). -/
inductive PartId where
  | privatePart : PartId
  | exportPart : PartId
  | inboxPart : PartId
  | admissionPart : PartId
  | custom : String → PartId
  deriving DecidableEq, Repr

instance : BEq PartId where
  beq
    | .privatePart, .privatePart => true
    | .exportPart, .exportPart => true
    | .inboxPart, .inboxPart => true
    | .admissionPart, .admissionPart => true
    | .custom a, .custom b => a == b
    | _, _ => false

instance : LawfulBEq PartId where
  eq_of_beq {a b} h := by
    cases a <;> cases b <;> simp [BEq.beq] at h <;> try rfl
    exact congrArg PartId.custom h
  rfl {a} := by
    cases a <;> simp [BEq.beq]

/-- Full target scope address `(lane, part)`. -/
structure ScopeAddr where
  lane : LaneId
  part : PartId
  deriving DecidableEq, Repr

instance : BEq ScopeAddr where
  beq a b := (a.lane == b.lane) && (a.part == b.part)

instance : LawfulBEq ScopeAddr where
  eq_of_beq {a b} h := by
    cases a; cases b
    change ((_ == _) && (_ == _)) = true at h
    simp only [Bool.and_eq_true, beq_iff_eq] at h
    rw [h.1, h.2]
  rfl {a} := by
    cases a
    change ((_ == _) && (_ == _)) = true
    simp

/-- Call 3 parameterization: one lane owning multiple named parts vs separate single-part lanes. -/
inductive GrainMode where
  | partsInLane : GrainMode
  | separateLanes : GrainMode
  deriving DecidableEq, Repr, BEq

/-- Under `separateLanes`, each lane is restricted to a single default `exportPart`. -/
def grainAllowsScope (mode : GrainMode) (s : ScopeAddr) : Bool :=
  match mode with
  | .partsInLane => true
  | .separateLanes => s.part == .exportPart

/-- Accountable principals in Softland (`01-SEED-PROSE.md` S4):
    humans (`person`) and delegated agents (`agent` traceable to a human/group steward).
    There is NO magic `:system` principal in `Principal`. -/
inductive Principal where
  | person : String → Principal
  | agent : String → String → Principal
  deriving DecidableEq, Repr

instance : BEq Principal where
  beq
    | .person a, .person b => a == b
    | .agent a1 s1, .agent a2 s2 => (a1 == a2) && (s1 == s2)
    | _, _ => false

instance : LawfulBEq Principal where
  eq_of_beq {a b} h := by
    cases a <;> cases b <;> simp [BEq.beq] at h
    · exact congrArg Principal.person h
    · rw [h.1, h.2]
  rfl {a} := by
    cases a <;> simp [BEq.beq]

/-- True iff the principal is a human person (only humans are untainted & may authorize `release`). -/
def Principal.isHuman : Principal → Bool
  | .person _ => true
  | .agent _ _ => false

/-- Raw caller identity arriving at the gate BEFORE Waist-1 verification (§2.2 #1).
    Includes hostile/legacy attempts (`magicSystemClaim`, `unsignedAnonymous`, invalid signatures). -/
inductive WireCaller where
  | signedByCoreKey : (who : Principal) → (keyId : Nat) → (sigValid : Bool) → WireCaller
  | signedBySession : (who : Principal) → (sessionId : Nat) → (sessionValid : Bool) → WireCaller
  | magicSystemClaim : WireCaller
  | unsignedAnonymous : WireCaller
  deriving DecidableEq, Repr

/-- Waist-1 caller authentication check (§2.2 #1): rejects magic `:system`, anonymous, and bad sigs. -/
def verifyWireCaller (c : WireCaller) : Option Principal :=
  match c with
  | .signedByCoreKey who _ true => some who
  | .signedBySession who _ true => some who
  | _ => none

/-- Fixed governance authentication check (§2.1 Line 3): requires a core-verified public key
    registered on the line itself (never consulting mutable `:base` sign-in verifiers). -/
def verifyCoreKeyCaller (coreKeyRing : Principal → List Nat) (c : WireCaller) : Option Principal :=
  match c with
  | .signedByCoreKey who kid true =>
      if (coreKeyRing who).contains kid then some who else none
  | _ => none

/-! ## 2. Open Causal Order & Monotonic `BasePoint` (§2.1 Line 2) -/

/-- Open causal partial order for line stamps and `:base` policy points,
    equipped with decidable boolean comparison `ble`. -/
class CausalOrder (P : Type) where
  ble : P → P → Bool
  ble_refl : ∀ a : P, ble a a = true
  ble_trans : ∀ {a b c : P}, ble a b = true → ble b c = true → ble a c = true
  ble_antisymm : ∀ {a b : P}, ble a b = true → ble b a = true → a = b

def CausalOrder.le {P : Type} [CausalOrder P] (a b : P) : Prop :=
  CausalOrder.ble a b = true

/-- Decidable boolean comparison from `CausalOrder`. -/
def causalBle {P : Type} [CausalOrder P] (a b : P) : Bool :=
  CausalOrder.ble a b

theorem causalBle_eq_true_iff {P : Type} [CausalOrder P] (a b : P) :
    causalBle a b = true ↔ CausalOrder.le a b := Iff.rfl

/-- Canonical `:base` policy point carrier. -/
abbrev BasePoint := Nat

instance : CausalOrder Nat where
  ble a b := decide (a ≤ b)
  ble_refl a := decide_eq_true (Nat.le_refl a)
  ble_trans hab hbc :=
    decide_eq_true (Nat.le_trans (of_decide_eq_true hab) (of_decide_eq_true hbc))
  ble_antisymm hab hba :=
    Nat.le_antisymm (of_decide_eq_true hab) (of_decide_eq_true hba)

/-- Causal `seen` observation vector recorded on arrived acts (Call 6b). -/
structure CausalSeenEntry where
  scope : ScopeAddr
  factSeq : Nat
  deriving DecidableEq, Repr

/-! ## 3. Open `Right` Intersection Semilattice (§2.1 Line 3, §2.2 #3) -/

/-- Open algebraic intersection lattice for permissions and capability narrowing.
    Includes separation witnesses guaranteeing `see` and `write` never imply `give`, `owner`, or `release`. -/
class RightLattice (R : Type) where
  meet : R → R → R
  canSee : R → Bool
  canWrite : R → Bool
  canGive : R → Bool
  canOwn : R → Bool
  canRelease : R → Bool
  meet_idem : ∀ a : R, meet a a = a
  meet_comm : ∀ a b : R, meet a b = meet b a
  meet_assoc : ∀ a b c : R, meet (meet a b) c = meet a (meet b c)
  canSee_meet : ∀ a b : R, canSee (meet a b) = (canSee a && canSee b)
  canWrite_meet : ∀ a b : R, canWrite (meet a b) = (canWrite a && canWrite b)
  canGive_meet : ∀ a b : R, canGive (meet a b) = (canGive a && canGive b)
  canOwn_meet : ∀ a b : R, canOwn (meet a b) = (canOwn a && canOwn b)
  canRelease_meet : ∀ a b : R, canRelease (meet a b) = (canRelease a && canRelease b)
  sep_seeWrite_only :
    ∃ r : R, canSee r = true ∧ canWrite r = true ∧
      canGive r = false ∧ canOwn r = false ∧ canRelease r = false
  sep_give_noOwn :
    ∃ r : R, canSee r = true ∧ canGive r = true ∧ canOwn r = false
  sep_own :
    ∃ r : R, canOwn r = true
  sep_release :
    ∃ r : R, canRelease r = true

/-- Narrowing partial order `child ≤ parent` defined algebraically via `meet child parent = child`. -/
def RightLe {R : Type} [RightLattice R] (child parent : R) : Prop :=
  RightLattice.meet child parent = child

/-- Decidable narrowing test `child ≤ parent`. -/
def rightNarrowed {R : Type} [RightLattice R] [DecidableEq R] (child parent : R) : Bool :=
  decide (RightLattice.meet child parent = child)

theorem rightNarrowed_eq_true_iff {R : Type} [RightLattice R] [DecidableEq R] (child parent : R) :
    rightNarrowed child parent = true ↔ RightLe child parent := by
  unfold rightNarrowed RightLe
  exact decide_eq_true_iff

theorem rightLe_refl {R : Type} [RightLattice R] (a : R) : RightLe a a :=
  RightLattice.meet_idem a

theorem rightLe_trans {R : Type} [RightLattice R] {a b c : R}
    (hab : RightLe a b) (hbc : RightLe b c) : RightLe a c := by
  unfold RightLe at *
  rw [← hab, RightLattice.meet_assoc, hbc]

theorem rightLe_antisymm {R : Type} [RightLattice R] {a b : R}
    (hab : RightLe a b) (hba : RightLe b a) : a = b := by
  unfold RightLe at *
  rw [← hab, RightLattice.meet_comm, hba]

theorem rightLe_meet_left {R : Type} [RightLattice R] (a b : R) :
    RightLe (RightLattice.meet a b) a := by
  unfold RightLe
  rw [RightLattice.meet_comm, ← RightLattice.meet_assoc, RightLattice.meet_idem]

theorem rightLe_meet_right {R : Type} [RightLattice R] (a b : R) :
    RightLe (RightLattice.meet a b) b := by
  unfold RightLe
  rw [RightLattice.meet_assoc, RightLattice.meet_idem]

/-- Canonical concrete right carrier implementing `RightLattice`. -/
structure StdRight where
  see : Bool := false
  write : Bool := false
  give : Bool := false
  owner : Bool := false
  release : Bool := false
  deriving DecidableEq, Repr

namespace StdRight

def meet (a b : StdRight) : StdRight :=
  { see := a.see && b.see
    write := a.write && b.write
    give := a.give && b.give
    owner := a.owner && b.owner
    release := a.release && b.release }

def seeOnly : StdRight := { see := true }
def seeWrite : StdRight := { see := true, write := true }
def delegator : StdRight := { see := true, write := true, give := true }
def fullOwner : StdRight := { see := true, write := true, give := true, owner := true, release := true }

end StdRight

instance : RightLattice StdRight where
  meet := StdRight.meet
  canSee := StdRight.see
  canWrite := StdRight.write
  canGive := StdRight.give
  canOwn := StdRight.owner
  canRelease := StdRight.release
  meet_idem a := by
    cases a; simp [StdRight.meet]
  meet_comm a b := by
    cases a; cases b; simp [StdRight.meet, Bool.and_comm]
  meet_assoc a b c := by
    cases a; cases b; cases c; simp [StdRight.meet, Bool.and_assoc]
  canSee_meet _ _ := rfl
  canWrite_meet _ _ := rfl
  canGive_meet _ _ := rfl
  canOwn_meet _ _ := rfl
  canRelease_meet _ _ := rfl
  sep_seeWrite_only := ⟨StdRight.seeWrite, rfl, rfl, rfl, rfl, rfl⟩
  sep_give_noOwn := ⟨StdRight.delegator, rfl, rfl, rfl⟩
  sep_own := ⟨StdRight.fullOwner, rfl⟩
  sep_release := ⟨{ release := true }, rfl⟩

/-! ## 4. Capability Vouchers & Open `Value` Carrier (`W2.3`, `W2.8`) -/

/-- Orthogonal local-line expiry discipline for embedded capability vouchers (`W2.8`, fixing `RT-1E`):
    `singleUse` and temporal lease `maxTick` compose independently so attenuating a time-bounded
    voucher to `singleUse := true` NEVER drops `maxTick`! -/
structure VoucherExpiry where
  singleUse : Bool := false
  maxTick : Option Nat := none
  deriving DecidableEq, Repr

namespace VoucherExpiry

def oneShot (maxTick : Option Nat := none) : VoucherExpiry :=
  { singleUse := true, maxTick := maxTick }

def untilClockTick (t : Nat) : VoucherExpiry :=
  { singleUse := false, maxTick := some t }

def standing : VoucherExpiry :=
  { singleUse := false, maxTick := none }

end VoucherExpiry

/-- Expiry narrowing partial order (`RT-1E`): a child voucher cannot drop `singleUse` if its parent
    is `singleUse`, and cannot outlive or drop its parent's `maxTick` temporal lease. -/
def voucherExpiryNarrowed (child parent : VoucherExpiry) : Bool :=
  (!parent.singleUse || child.singleUse) &&
  match parent.maxTick, child.maxTick with
  | none, _ => true
  | some pMax, some cMax => decide (cMax ≤ pMax)
  | some _, none => false

/-- Capability voucher token embeddable inside values (`W2.8`), attenuated from `parentLoan`.
    Carries `ancestorVoucherIds` (blocking attenuated replay of single-use roots, `RT-1D`) and
    optional `grantee` holder binding (`RT-1C`). -/
structure Voucher (R : Type) where
  id : Nat
  issuer : Principal
  target : ScopeAddr
  parentLoan : Nat
  right : R
  expiry : VoucherExpiry
  ancestorVoucherIds : List Nat := []
  grantee : Option Principal := none
  deriving DecidableEq, Repr

/-- Open value carrier supporting embedded vouchers, voucher stripping on promotion,
    immutable content digests, and byte accounting. -/
class ValueCarrier (V : Type) (R : Type) where
  vouchersOf : V → List (Voucher R)
  stripVouchers : V → V
  stripVouchers_empty : ∀ v : V, vouchersOf (stripVouchers v) = []
  digestOf : V → Nat
  byteSize : V → Nat

/-- Concrete open value AST holding atoms, cross-scope pointers, embedded vouchers, and bundles. -/
inductive OpenVal (R : Type) where
  | str : String → OpenVal R
  | nat : Nat → OpenVal R
  | ptr : ScopeAddr → Nat → OpenVal R
  | voucher : Voucher R → OpenVal R
  | seq : List (OpenVal R) → OpenVal R
  deriving Repr

namespace OpenVal

mutual
  def vouchersOf {R : Type} : OpenVal R → List (Voucher R)
    | .str _ => []
    | .nat _ => []
    | .ptr _ _ => []
    | .voucher v => [v]
    | .seq xs => vouchersOfList xs

  def vouchersOfList {R : Type} : List (OpenVal R) → List (Voucher R)
    | [] => []
    | x :: xs => vouchersOf x ++ vouchersOfList xs
end

mutual
  def stripVouchers {R : Type} : OpenVal R → OpenVal R
    | .str s => .str s
    | .nat n => .nat n
    | .ptr s k => .ptr s k
    | .voucher _ => .seq []
    | .seq xs => .seq (stripVouchersList xs)

  def stripVouchersList {R : Type} : List (OpenVal R) → List (OpenVal R)
    | [] => []
    | x :: xs => stripVouchers x :: stripVouchersList xs
end

mutual
  theorem stripVouchers_empty {R : Type} :
      ∀ v : OpenVal R, vouchersOf (stripVouchers v) = []
    | .str _ => by simp [stripVouchers, vouchersOf]
    | .nat _ => by simp [stripVouchers, vouchersOf]
    | .ptr _ _ => by simp [stripVouchers, vouchersOf]
    | .voucher _ => by simp [stripVouchers, vouchersOf, vouchersOfList]
    | .seq xs => by simp [stripVouchers, vouchersOf, stripVouchersList_empty xs]

  theorem stripVouchersList_empty {R : Type} :
      ∀ xs : List (OpenVal R), vouchersOfList (stripVouchersList xs) = []
    | [] => by simp [stripVouchersList, vouchersOfList]
    | x :: xs => by
        simp [stripVouchersList, vouchersOfList, stripVouchers_empty x, stripVouchersList_empty xs]
end

mutual
  def digestOf {R : Type} : OpenVal R → Nat
    | .str s => s.utf8ByteSize * 131 + 17
    | .nat n => n * 257 + 31
    | .ptr _ k => k * 521 + 43
    | .voucher v => v.id * 1031 + 59
    | .seq xs => digestOfList 7 xs

  def digestOfList {R : Type} (acc : Nat) : List (OpenVal R) → Nat
    | [] => acc
    | x :: xs => digestOfList (acc * 33 + digestOf x + 1) xs
end

mutual
  def byteSize {R : Type} : OpenVal R → Nat
    | .str s => s.utf8ByteSize + 1
    | .nat _ => 8
    | .ptr _ _ => 16
    | .voucher _ => 32
    | .seq xs => byteSizeList 4 xs

  def byteSizeList {R : Type} (acc : Nat) : List (OpenVal R) → Nat
    | [] => acc
    | x :: xs => byteSizeList (acc + byteSize x) xs
end

end OpenVal

instance {R : Type} : ValueCarrier (OpenVal R) R where
  vouchersOf := OpenVal.vouchersOf
  stripVouchers := OpenVal.stripVouchers
  stripVouchers_empty := OpenVal.stripVouchers_empty
  digestOf := OpenVal.digestOf
  byteSize := OpenVal.byteSize

/-! ## 5. Loans, Parent-Chain Preservation on Revocation, & `A5` (§2.2 #3) -/

/-- A permission/loan record on a lane.
    CRITICAL FIX over `src-store/softland/store/gate/chain.clj`:
    Revoking a loan sets `active := false` while **preserving `parent : Option Nat`**!
    Thus mid-chain revocations never orphan ancestor lineage checks (`above?` / `isLentFrom`). -/
structure LoanRecord (R : Type) where
  id : Nat
  holder : Principal
  part : PartId
  right : R
  parent : Option Nat
  active : Bool
  deriving DecidableEq, Repr

/-- Maximum delegation chain depth (matching `chain/max-lent-depth` = 32 conceptually). -/
def maxLoanChainFuel : Nat := 32

def findLoan {R : Type} (loans : List (LoanRecord R)) (lid : Nat) : Option (LoanRecord R) :=
  loans.find? (fun l => l.id == lid)

/-- Computes the active effective right of `lid` by meeting `right` across every ancestor up to a root.
    Returns `none` if any loan on the chain is missing, revoked (`active = false`), or cyclic/over-depth. -/
def effectiveLoanRight {R : Type} [RightLattice R]
    (fuel : Nat) (loans : List (LoanRecord R)) (lid : Nat) : Option R :=
  match fuel with
  | 0 => none
  | fuel' + 1 =>
      match findLoan loans lid with
      | none => none
      | some rec =>
          if !rec.active then
            none
          else
            match rec.parent with
            | none => some rec.right
            | some pid =>
                match effectiveLoanRight fuel' loans pid with
                | none => none
                | some parentEff => some (RightLattice.meet rec.right parentEff)

/-- True iff `childId` is directly or transitively lent from `ancId` (`ancId` is an ancestor of `childId`).
    Climbs preserved `parent` links EVEN IF an intermediate loan was already ended (`active = false`)! -/
def isLentFrom {R : Type} (fuel : Nat) (loans : List (LoanRecord R)) (childId ancId : Nat) : Bool :=
  match fuel with
  | 0 => false
  | fuel' + 1 =>
      match findLoan loans childId with
      | none => false
      | some rec =>
          match rec.parent with
          | none => false
          | some pid =>
              if pid == ancId then true
              else isLentFrom fuel' loans pid ancId

/-- True iff `lid` is a borrowed/lent permission (`parent.isSome`) rather than a standing root grant. -/
def isBorrowedLoan {R : Type} (loans : List (LoanRecord R)) (lid : Nat) : Bool :=
  match findLoan loans lid with
  | some rec => rec.parent.isSome
  | none => false

/-! ## 6. Fixed Governance Path & Call 4 / Call 5 Parameterization (§2.2 #4) -/

/-- Parameterizes the governance floor choice across Call 4 & Call 5 without settling Sid's call:
    - `s72Only`: Enforces only non-empty valid signer set + `S72` (intentional non-`:base` closure).
    - `waist1Floor_S72_S73`: Call 4 proposal (`S72` + `S73`: blocks 1-alone closure/removal on multi-owner lanes,
      leaving `2k > n` majority quorums as `:base` data in Call 5 so intentional 2-of-5 remains legal).
    - `strictMajorityInFloor`: Hypothetical alternative placing `2k > n` directly into Waist-1 Floor. -/
inductive GovFloorPolicy where
  | s72Only : GovFloorPolicy
  | waist1Floor_S72_S73 : GovFloorPolicy
  | strictMajorityInFloor : GovFloorPolicy
  deriving DecidableEq, Repr

/-- Deduplicates a principal list while preserving membership. -/
def dedupPrincipals : List Principal → List Principal
  | [] => []
  | p :: ps =>
      let rest := dedupPrincipals ps
      if rest.contains p then rest else p :: rest

/-- True iff principal `p` holds at least one registered core public key (`RT-2B`). -/
def principalHasCoreKey (coreKeyRing : Principal → List Nat) (p : Principal) : Bool :=
  !(coreKeyRing p).isEmpty

/-- A quorum `q` is valid for `owners` iff `q` is non-empty and every member of `q` is a current owner. -/
def validQuorumFor (owners : List Principal) (q : List Principal) : Bool :=
  let dq := dedupPrincipals q
  !dq.isEmpty && dq.all (fun p => owners.contains p)

/-- Key-aware quorum validity (`RT-2B`): `q` is valid for `owners` AND every member of `q`
    possesses at least one core public key in `coreKeyRing` so the quorum is actually runnable
    under `verifyCoreKeyCaller`! -/
def validKeyedQuorumFor (coreKeyRing : Principal → List Nat) (owners : List Principal)
    (q : List Principal) : Bool :=
  let dq := dedupPrincipals q
  !dq.isEmpty && dq.all (fun p => owners.contains p && principalHasCoreKey coreKeyRing p)

/-- Governance configuration of a lane on its fixed governance path. -/
structure LaneGov where
  isBase : Bool
  closed : Bool
  owners : List Principal
  quorums : List (List Principal)
  deriving DecidableEq, Repr

/-- True iff the lane is open and has at least one valid non-empty signer quorum among its owners. -/
def hasValidSignerSet (gov : LaneGov) : Bool :=
  !gov.closed && gov.quorums.any (validQuorumFor gov.owners)

/-- Key-aware runnable signer-set invariant (`RT-2B`): open lane has at least one valid quorum
    whose members all hold registered core public keys in `coreKeyRing`. -/
def hasValidKeyedSignerSet (coreKeyRing : Principal → List Nat) (gov : LaneGov) : Bool :=
  !gov.closed && gov.quorums.any (validKeyedQuorumFor coreKeyRing gov.owners)

/-- Governance operations on the fixed governance path. -/
inductive GovOp where
  | updateOwnersAndQuorums : (newOwners : List Principal) → (newQuorums : List (List Principal)) → GovOp
  | closeLaneOnPurpose : GovOp
  deriving DecidableEq, Repr

/-- Checks whether `signers` (already core-key verified!) satisfy at least one active quorum of `gov`. -/
def satisfiesActiveQuorum (gov : LaneGov) (signers : List Principal) : Bool :=
  !gov.closed &&
  gov.quorums.any (fun q =>
    validQuorumFor gov.owners q && q.all (fun p => signers.contains p))

/-- Counts distinct current owners participating in `signers`. -/
def participatingOwnerCount (owners signers : List Principal) : Nat :=
  (dedupPrincipals (signers.filter (fun p => owners.contains p))).length

/-- Evaluates a fixed-governance transition under the parameterized `GovFloorPolicy`. -/
def evalGovTransition (policy : GovFloorPolicy) (prev : LaneGov)
    (verifiedCoreSigners : List Principal) (op : GovOp) : Option LaneGov :=
  if prev.closed then
    none
  else if !satisfiesActiveQuorum prev verifiedCoreSigners then
    none
  else
    let curOwners := dedupPrincipals prev.owners
    let signedOwnerCount := participatingOwnerCount curOwners verifiedCoreSigners
    -- S73 guard (active under `waist1Floor_S72_S73` and `strictMajorityInFloor`):
    -- When a lane has >= 2 owners, 1 owner alone cannot close it or hand it away!
    let s73SignerOk : Bool :=
      match policy with
      | .s72Only => true
      | .waist1Floor_S72_S73 | .strictMajorityInFloor =>
          if curOwners.length ≥ 2 then decide (signedOwnerCount ≥ 2) else true
    -- Strict `2k > n` signer check if `strictMajorityInFloor` is selected:
    let majoritySignerOk : Bool :=
      match policy with
      | .strictMajorityInFloor => decide (2 * signedOwnerCount > curOwners.length)
      | _ => true
    if !s73SignerOk || !majoritySignerOk then
      none
    else
      match op with
      | .closeLaneOnPurpose =>
          -- S72: `:base` can NEVER be closed; non-`:base` lanes can close on purpose.
          if prev.isBase then
            none
          else
            some { prev with closed := true, quorums := [] }
      | .updateOwnersAndQuorums rawOwners rawQuorums =>
          let nextOwners := dedupPrincipals rawOwners
          let nextQuorums := rawQuorums.map dedupPrincipals
          let nonEmptyValid := !nextOwners.isEmpty && nextQuorums.all (validQuorumFor nextOwners) &&
            nextQuorums.any (validQuorumFor nextOwners)
          let s73NextQuorumsOk : Bool :=
            match policy with
            | .s72Only => true
            | .waist1Floor_S72_S73 =>
                if nextOwners.length ≥ 2 then
                  nextQuorums.all (fun q => decide (q.length ≥ 2))
                else true
            | .strictMajorityInFloor =>
                nextQuorums.all (fun q => decide (2 * q.length > nextOwners.length))
          if nonEmptyValid && s73NextQuorumsOk then
            some { prev with owners := nextOwners, quorums := nextQuorums }
          else
            none

/-- Key-aware fixed-governance transition enforced at the gate (`RT-2B`):
    refuses any `.updateOwnersAndQuorums` transition that would install a quorum containing
    a keyless principal (`coreKeyRing p = []`), guaranteeing fixed-path governance never
    bricks into `0` runnable core-key signer sets! -/
def evalKeyedGovTransition (coreKeyRing : Principal → List Nat) (policy : GovFloorPolicy)
    (prev : LaneGov) (verifiedCoreSigners : List Principal) (op : GovOp) : Option LaneGov :=
  match evalGovTransition policy prev verifiedCoreSigners op with
  | none => none
  | some nextGov =>
      if nextGov.closed ||
         (nextGov.quorums.all (validKeyedQuorumFor coreKeyRing nextGov.owners) &&
          hasValidKeyedSignerSet coreKeyRing nextGov) then
        some nextGov
      else
        none

/-! ## 7. Outside Observations, Wakeup Taint, `release`, & Conserved Cascade Budgets -/

/-- Categories of physical-world / clock observations crossing the operator boundary (§2.2 #1). -/
inductive OutsideKind where
  | clockTick : Nat → OutsideKind
  | networkObs : OutsideKind
  | authChallenge : Nat → OutsideKind
  deriving DecidableEq, Repr

/-- An outside observation carried on an act; must carry `sealedByOperator = true` to be accepted. -/
structure OutsideObs where
  kind : OutsideKind
  payloadDigest : Nat
  sealedByOperator : Bool
  clearance : Option ScopeAddr := none
  deriving DecidableEq, Repr

/-- Explicit human `release` authorization (§2.1 Lines 4 & 7, §2.2 #6).
    Only a human person holding `canRelease` on every released source scope can authorize a release. -/
structure ReleaseAuth where
  humanName : String
  authorizerLoanLines : List (ScopeAddr × Nat)
  keyId : Nat
  sigValid : Bool
  releasedScopes : List ScopeAddr
  forTarget : ScopeAddr
  deriving DecidableEq, Repr

/-- A woken child reaction emitted by a `Taken` act (§2.1 Line 7). -/
structure ChildWakeup where
  eventId : Nat
  wakingScope : ScopeAddr
  targetScope : ScopeAddr
  budget : Nat
  deriving DecidableEq, Repr

/-- How an act was triggered: manual human submission vs automated wakeup reaction. -/
inductive ActTrigger where
  | humanManual : (seedCascadeBudget : Nat) → ActTrigger
  | automatedReaction :
      (eventId : Nat) →
      (wakingScope : ScopeAddr) →
      (allocatedBudget : Nat) →
      (hopDepth : Nat) →
      (sessionTaint : List ScopeAddr) →
      ActTrigger
  deriving DecidableEq, Repr

/-- Sum of budgets across a list of child wakeups. -/
def sumChildBudgets (cs : List ChildWakeup) : Nat :=
  cs.foldl (fun acc c => acc + c.budget) 0

/-- Checks the conserved branching cascade budget law (§2.1 Line 7, §2.2 #5):
    - `0` = manual-only: every automated child wakeup MUST receive `c.budget ≥ 1`!
    - For a manual act with `seedCascadeBudget = B₀`: `sum(child_budgets) ≤ B₀` (so `B₀ = 0` wakes `[]`).
    - For an automated reaction with `allocatedBudget = B_p` and `hopDepth`:
      requires `B_p ≥ 1`, `hopDepth < maxHopDepth`, and `sum(child_budgets) ≤ B_p - 1`
      (and if `hopDepth + 1 == maxHopDepth`, no further automated children can be woken, or they cannot fire). -/
def validCascadeSplit (maxHopDepth : Nat) (trig : ActTrigger) (children : List ChildWakeup) : Bool :=
  let allPositive := children.all (fun c => decide (c.budget ≥ 1))
  if !allPositive then
    false
  else
    match trig with
    | .humanManual seedB =>
        decide (sumChildBudgets children ≤ seedB)
    | .automatedReaction _ _ allocB depth _ =>
        decide (allocB ≥ 1) &&
        decide (depth < maxHopDepth) &&
        (if decide (depth + 1 ≥ maxHopDepth) then
          children.isEmpty
        else
          decide (sumChildBudgets children ≤ allocB - 1))

/-! ## 8. Arrived Acts, Judged Lines, & Multi-Lane Cluster State -/

/-- Domain, lending, voucher, and governance operations carried by an act. -/
inductive ActPayload (V : Type) (R : Type) where
  | writeFact : (place : String) → (val : Option V) → (casExpectedSeq : Option Nat) → ActPayload V R
  | lendRight : (newLoanId : Nat) → (holder : Principal) → (part : PartId) → (right : R) → (asLent : Bool) → ActPayload V R
  | revokeLoan : (targetLoanId : Nat) → ActPayload V R
  | issueVoucher : (voucher : Voucher R) → ActPayload V R
  | spendVoucher : (voucher : Voucher R) → (place : String) → (val : V) → ActPayload V R
  | govern : (coSigners : List WireCaller) → (op : GovOp) → ActPayload V R
  deriving DecidableEq, Repr

/-- An arrived act submitted to a lane's gate. -/
structure ArrivedAct (V : Type) (R : Type) where
  actId : Nat
  caller : WireCaller
  actingLoanId : Option Nat
  target : ScopeAddr
  payload : ActPayload V R
  seen : List CausalSeenEntry := []
  readScopes : List ScopeAddr := []
  outsideFacts : List OutsideObs := []
  releaseAuth : Option ReleaseAuth := none
  trigger : ActTrigger := .humanManual 0
  spawnedChildren : List ChildWakeup := []
  stepCost : Nat := 1
  byteCost : Nat := 1
  codeDigest : Nat := 0
  deriving DecidableEq, Repr

/-- Explicit refusal reasons recorded on the judged line (`S33`). -/
inductive RefuseReason where
  | invalidCallerOrMagicSystem : RefuseReason
  | unsealedOutsideFact : RefuseReason
  | disallowedGrainPart : RefuseReason
  | basePolicyRollback : RefuseReason
  | crossLineMutablePeek : RefuseReason
  | budgetExceeded : RefuseReason
  | duplicateOrInvalidWatchWakeup : RefuseReason
  | cascadeBudgetViolated : RefuseReason
  | unreleasedTaintOrViewLeak : RefuseReason
  | missingOrInactivePermission : RefuseReason
  | rightWideningDenied : RefuseReason
  | lentCannotEndLender_A5 : RefuseReason
  | voucherInvalidOrSpent : RefuseReason
  | casConflict : RefuseReason
  | governanceDenied : RefuseReason
  | hostileValidatorRejected : RefuseReason
  deriving DecidableEq, Repr

/-- Gate verdict recorded permanently with each arrived act (§2.1 Line 1). -/
inductive Verdict where
  | taken : Verdict
  | refused : RefuseReason → Verdict
  deriving DecidableEq, Repr

/-- A judged act recorded on its lane's append-only line (§2.1 Line 1).
    Carries `(verdict, ruleDigest, basePoint)` plus `lineStamp` and optional `partFactSeq`
    (`some seq` ONLY for `Taken` acts, so `Refused` acts never consume or gap per-part fact numbering). -/
structure JudgedAct (V : Type) (R : Type) (BP : Type) where
  lineStamp : Nat
  partFactSeq : Option Nat
  act : ArrivedAct V R
  verdict : Verdict
  ruleDigest : Nat
  basePoint : BP
  deriving DecidableEq, Repr

/-- Stored fact cell in a lane's materialized present. -/
structure FactCell (V : Type) where
  part : PartId
  place : String
  val : Option V
  factSeq : Nat
  writer : Principal
  deriving DecidableEq, Repr

/-- Per-lane state: append-only `judgedLine`, monotonic `lastBasePoint`, materialized facts,
    parent-preserving `loans`, on-lane minted `issuedVouchers` (`RT-1C`), spent voucher IDs,
    server-tracked stateful agent session taints (`RT-4B`), and fixed governance state `gov`. -/
structure LaneState (V : Type) (R : Type) (BP : Type) where
  lane : LaneId
  judgedLine : List (JudgedAct V R BP)
  lastBasePoint : Option BP
  facts : List (FactCell V)
  partNextSeq : List (PartId × Nat)
  loans : List (LoanRecord R)
  issuedVouchers : List (Voucher R) := []
  spentVouchers : List Nat
  sessionTaints : List (Principal × Nat × ScopeAddr) := []
  gov : LaneGov
  deriving Repr

/-- Lookup next contiguous `Taken` fact sequence number for `part` inside `lane`. -/
def getPartNextSeq (entries : List (PartId × Nat)) (p : PartId) : Nat :=
  match entries.find? (fun e => e.1 == p) with
  | some (_, n) => n
  | none => 0

def bumpPartNextSeq (entries : List (PartId × Nat)) (p : PartId) : List (PartId × Nat) :=
  let cur := getPartNextSeq entries p
  (p, cur + 1) :: entries.filter (fun e => e.1 != p)

/-- Lookup current fact cell at `(part, place)` inside `facts`. -/
def findFactCell {V : Type} (facts : List (FactCell V)) (part : PartId) (place : String) :
    Option (FactCell V) :=
  facts.find? (fun f => f.part == part && f.place == place)

def putFactCell {V : Type} (facts : List (FactCell V)) (cell : FactCell V) : List (FactCell V) :=
  cell :: facts.filter (fun f => !(f.part == cell.part && f.place == cell.place))

/-- Hostile / arbitrary `:base` or lane validator output:
    may attempt to inspect `requestedScopes`, burn `extraSteps` / `extraBytes`, and accept or reject.
    NOTE: Kept strictly off the fixed governance path (§2.1 Line 3)! -/
structure ValidatorOutcome where
  requestedScopes : List ScopeAddr := []
  extraSteps : Nat := 0
  extraBytes : Nat := 0
  accept : Bool := true
  deriving DecidableEq, Repr

/-- Active edition & cluster configuration (§2.1 Line 6). -/
structure EditionConfig (V : Type) (R : Type) where
  ruleDigest : Nat
  maxStepFuel : Nat
  maxByteBudget : Nat
  reservedGovSteps : Nat
  reservedGovBytes : Nat
  maxHopDepth : Nat
  grainMode : GrainMode
  govPolicy : GovFloorPolicy
  /-- Arbitrary (potentially hostile!) user/`:base` validator function.
      Notice by type signature it receives ONLY the target lane's own local facts (`List (FactCell V)`)
      and the arrived act — NEVER another lane's mutable `LaneState`!
      And if it requests `requestedScopes` outside the target line or sender's authorized slice,
      Waist 1 refuses the peek (§2.2 #2, #6). -/
  hostileValidator : LaneId → List (FactCell V) → ArrivedAct V R → ValidatorOutcome

/-- Scoped single-fire watch-event consumption key (`RT-3C`):
    scopes watch replay protection to `(targetScope, wakingScope, eventId)` so hidden reactions
    in one lane/part never collide with or leak 1 bit into reactions on another lane or part! -/
structure ScopedWatchKey where
  targetScope : ScopeAddr
  wakingScope : ScopeAddr
  eventId : Nat
  deriving DecidableEq, Repr

instance : BEq ScopedWatchKey where
  beq a b := (a.targetScope == b.targetScope) && (a.wakingScope == b.wakingScope) && (a.eventId == b.eventId)

instance : LawfulBEq ScopedWatchKey where
  eq_of_beq {a b} h := by
    cases a; cases b
    change (((_ == _) && (_ == _)) && (_ == _)) = true at h
    simp only [Bool.and_eq_true, beq_iff_eq] at h
    rw [h.1.1, h.1.2, h.2]
  rfl {a} := by
    cases a
    change (((_ == _) && (_ == _)) && (_ == _)) = true
    simp

/-- Pending automated watch wakeup queued in a cascade.
    Carries server-stamped `inheritedTaint` (`RT-4A`, `RT-4B`) across multi-hop reactions so
    neither stateless multi-turn hops nor wire-wiped `sessionTaint := []` can launder private taint! -/
structure PendingWakeup where
  eventId : Nat
  wakingScope : ScopeAddr
  targetScope : ScopeAddr
  budget : Nat
  hopDepth : Nat
  inheritedTaint : List ScopeAddr := []
  deriving DecidableEq, Repr

/-- Global multi-lane cluster state. -/
structure ClusterState (V : Type) (R : Type) (BP : Type) where
  lanes : List (LaneState V R BP)
  taskBasePoint : LaneId → BP
  coreKeyRing : Principal → List Nat
  latestClockTick : Nat
  consumedWatchEvents : List ScopedWatchKey
  pendingWakeups : List PendingWakeup
  principalTaint : Principal → List ScopeAddr := fun _ => []
  edition : EditionConfig V R

def findLane {V R BP : Type} (lanes : List (LaneState V R BP)) (lid : LaneId) :
    Option (LaneState V R BP) :=
  lanes.find? (fun l => l.lane == lid)

def putLane {V R BP : Type} (lanes : List (LaneState V R BP)) (ls : LaneState V R BP) :
    List (LaneState V R BP) :=
  ls :: lanes.filter (fun l => l.lane != ls.lane)

/-- Checks whether `who` currently holds an active `canSee` loan on `scope` in `lanes`. -/
def principalCanSeeScope {V R BP : Type} [RightLattice R]
    (lanes : List (LaneState V R BP)) (who : Principal) (scope : ScopeAddr) : Bool :=
  match findLane lanes scope.lane with
  | none => false
  | some ls =>
      ls.loans.any (fun l =>
        l.holder == who && l.part == scope.part &&
        match effectiveLoanRight maxLoanChainFuel ls.loans l.id with
        | some eff => RightLattice.canSee eff
        | none => false)

/-- Checks whether a human `ReleaseAuth` validly covers `scope` for `target`:
    1. Must carry a valid core-key signature for `Principal.person rel.humanName` (never an agent!);
    2. `rel.forTarget == target` and `scope ∈ rel.releasedScopes`;
    3. For every `s ∈ rel.releasedScopes`, there is a `(s, loanId)` in `rel.authorizerLoanLines`
       giving `Principal.person rel.humanName` active `canSee` AND `canRelease` on `s`! -/
def validHumanReleaseFor {V R BP : Type} [RightLattice R]
    (st : ClusterState V R BP) (rel : ReleaseAuth) (target : ScopeAddr) : Bool :=
  let human := Principal.person rel.humanName
  rel.sigValid &&
  (st.coreKeyRing human).contains rel.keyId &&
  (rel.forTarget == target) &&
  rel.releasedScopes.all (fun s =>
    match findLane st.lanes s.lane, rel.authorizerLoanLines.find? (fun pair => pair.1 == s) with
    | some ls, some (_, lid) =>
        match findLoan ls.loans lid, effectiveLoanRight maxLoanChainFuel ls.loans lid with
        | some rec, some eff =>
            (rec.holder == human) && (rec.part == s.part) &&
            RightLattice.canSee eff && RightLattice.canRelease eff
        | _, _ => false
    | _, _ => false)

/-- Deduplicates a scope list while preserving membership. -/
def dedupScopes : List ScopeAddr → List ScopeAddr
  | [] => []
  | s :: ss =>
      let rest := dedupScopes ss
      if rest.contains s then rest else s :: rest

/-- True iff `optRel` is a valid human `ReleaseAuth` for `target` that explicitly covers `src`. -/
def releaseCoversScope {V R BP : Type} [RightLattice R]
    (st : ClusterState V R BP) (optRel : Option ReleaseAuth)
    (target src : ScopeAddr) : Bool :=
  match optRel with
  | none => false
  | some rel =>
      validHumanReleaseFor st rel target && rel.releasedScopes.contains src

/-- Collects server-recorded stateful agent session taints across `lanes` for `WireCaller.signedBySession`
    (`RT-4B`). Humans (`Principal.isHuman`) are NEVER tainted (§2.1 Line 7). -/
def sessionTaintsFromLanes {V R BP : Type}
    (lanes : List (LaneState V R BP)) (c : WireCaller) : List ScopeAddr :=
  match c with
  | .signedBySession who sid true =>
      if who.isHuman then []
      else
        lanes.foldl (fun acc ls =>
          acc ++ (ls.sessionTaints.filterMap (fun (p, s, sc) =>
            if p == who && s == sid then some sc else none))) []
  | _ => []

/-- Updates `ls.sessionTaints` when a non-human agent executes a `Taken` act under a stateful session. -/
def recordAgentSessionTaint
    (c : WireCaller) (scopes : List ScopeAddr)
    (existing : List (Principal × Nat × ScopeAddr)) : List (Principal × Nat × ScopeAddr) :=
  match c with
  | .signedBySession who sid true =>
      if who.isHuman then existing
      else
        scopes.foldl (fun acc sc =>
          if acc.any (fun (p, s, x) => p == who && s == sid && x == sc) then acc
          else (who, sid, sc) :: acc) existing
  | _ => existing

/-- Looks up server-bound `inheritedTaint` from the matched `PendingWakeup` (`RT-4A`, `RT-4B`). -/
def lookupWakeupInheritedTaint (pending : List PendingWakeup) (target : ScopeAddr)
    (trig : ActTrigger) : List ScopeAddr :=
  match trig with
  | .humanManual _ => []
  | .automatedReaction evId wakeScope allocB depth _ =>
      match pending.find? (fun w =>
        w.eventId == evId && w.wakingScope == wakeScope &&
        w.targetScope == target && w.budget == allocB && w.hopDepth == depth) with
      | some w => w.inheritedTaint
      | none => []

/-- Effective taint/read scopes of an act, including wakeup taint for automated reactions (§2.1 Line 7)
    and any scopes inspected by a validator-as-view (§2.1 Line 4, §2.2 #6).
    Humans are NEVER wakeup-tainted! -/
def effectiveTaintScopes (trig : ActTrigger) (actReads valReads : List ScopeAddr) : List ScopeAddr :=
  let baseReads := actReads ++ valReads
  match trig with
  | .humanManual _ => baseReads
  | .automatedReaction _ wakingScope _ _ sessionTaint =>
      wakingScope :: (sessionTaint ++ baseReads)

/-- Full server-enforced taint vector (`RT-4A`, `RT-4B`): unions `effectiveTaintScopes` with
    server-bound `PendingWakeup.inheritedTaint`, cluster `principalTaint`, and `sessionTaintsFromLanes`
    for non-human agents so wiping `sessionTaint := []` on the wire or hopping across intermediate
    turns can NEVER erase private taint! -/
def serverTrackedTaintScopes {V R BP : Type}
    (lanes : List (LaneState V R BP))
    (pending : List PendingWakeup)
    (principalTaint : Principal → List ScopeAddr)
    (caller : WireCaller)
    (target : ScopeAddr)
    (trig : ActTrigger)
    (actReads valReads : List ScopeAddr) : List ScopeAddr :=
  let agentSessTaint : List ScopeAddr :=
    match verifyWireCaller caller with
    | some who =>
        if who.isHuman then []
        else principalTaint who ++ sessionTaintsFromLanes lanes caller
    | none => []
  let inherited := lookupWakeupInheritedTaint pending target trig
  dedupScopes (inherited ++ agentSessTaint ++ effectiveTaintScopes trig actReads valReads)

/-- Local-lane check whether `who` holds an active `canSee` loan on `part` inside `loans`
    (identical to `principalCanSeeScope` on `ls`, avoiding re-traversing `st.lanes`). -/
def laneLoansCanSeePart {R : Type} [RightLattice R]
    (loans : List (LoanRecord R)) (who : Principal) (part : PartId) : Bool :=
  loans.any (fun l =>
    l.holder == who && l.part == part &&
    match effectiveLoanRight maxLoanChainFuel loans l.id with
    | some eff => RightLattice.canSee eff
    | none => false)

/-- Enforced read-slice sandbox for `hostileValidator` (`RT-3A`, §2.1 Line 4, §2.2 #2 & #6):
    Physically filters `ls.facts` BEFORE invoking `hostileValidator` so even a hostile validator
    that lies with `requestedScopes := []` receives ONLY:
    1. target-part facts when `callerWho` holds `canSee` on `act.target` (or `act.target` is human-released), and
    2. sibling-part facts on `ls.lane` explicitly covered by a valid human `ReleaseAuth` for `act.target`! -/
def validatorVisibleFacts {V R BP : Type} [RightLattice R]
    (st : ClusterState V R BP) (ls : LaneState V R BP)
    (callerWho : Principal) (act : ArrivedAct V R) : List (FactCell V) :=
  ls.facts.filter (fun f =>
    let fScope : ScopeAddr := { lane := ls.lane, part := f.part }
    if fScope == act.target then
      laneLoansCanSeePart ls.loans callerWho act.target.part ||
      releaseCoversScope st act.releaseAuth act.target act.target
    else
      releaseCoversScope st act.releaseAuth act.target fScope)

/-- Deterministic rebuild of materialized `FactCell`s from a lane's `judgedLine` (§2.1 Line 1):
    folds ONLY `Taken` acts (`writeFact` / `spendVoucher`), consulting zero clocks, sockets, or validators! -/
def rebuildFactsFromLine {V R BP : Type} (line : List (JudgedAct V R BP)) : List (FactCell V) :=
  line.foldl (fun acc ja =>
    match ja.verdict, ja.partFactSeq, verifyWireCaller ja.act.caller with
    | .taken, some seq, some who =>
        match ja.act.payload with
        | .writeFact place val _ =>
            putFactCell acc { part := ja.act.target.part, place := place, val := val, factSeq := seq, writer := who }
        | .spendVoucher _ place val =>
            putFactCell acc { part := ja.act.target.part, place := place, val := some val, factSeq := seq, writer := who }
        | _ => acc
    | _, _, _ => acc) []

/-- Record a `Refused` act on `ls`: appends to `judgedLine` with `partFactSeq := none`,
    advances `lastBasePoint := some bp`, and leaves `facts`, `partNextSeq`, `loans`,
    `spentVouchers`, and `gov` COMPLETELY UNCHANGED (§2.1 Line 1, `S33`)! -/
def recordRefused {V R BP : Type} (ls : LaneState V R BP) (act : ArrivedAct V R)
    (reason : RefuseReason) (ruleDigest : Nat) (bp : BP) : LaneState V R BP :=
  let ja : JudgedAct V R BP :=
    { lineStamp := ls.judgedLine.length
      partFactSeq := none
      act := act
      verdict := .refused reason
      ruleDigest := ruleDigest
      basePoint := bp }
  { ls with
    judgedLine := ls.judgedLine ++ [ja]
    lastBasePoint := some bp }

/-- Monotonic `basePoint` check against a lane's `lastBasePoint` (§2.2 #2). -/
def monoBaseOk {BP : Type} [CausalOrder BP] (prevOpt : Option BP) (bp : BP) : Bool :=
  match prevOpt with
  | none => true
  | some prev => causalBle prev bp

/-- Monotonic `basePoint` recorded on refusal (never rolling `lastBasePoint` backwards). -/
def monotonicRefusalBp {BP : Type} [CausalOrder BP] (prevOpt : Option BP) (bp : BP) : BP :=
  match prevOpt with
  | some prev => if causalBle prev bp then bp else prev
  | none => bp

/-- Single-fire scoped watch event consumption (`RT-3C`), `c.wakingScope == act.target` anti-spoofing,
    causal `inheritedTaint` propagation (`RT-4A`, `RT-4B`), & conserved cascade budget check (§2.1 Line 7, §2.2 #5). -/
def evalWatchTrigger {V R BP : Type}
    (st : ClusterState V R BP) (act : ArrivedAct V R) :
    Except RefuseReason (List ScopedWatchKey × List PendingWakeup) :=
  if !(act.spawnedChildren.all (fun c => c.wakingScope == act.target)) then
    .error .duplicateOrInvalidWatchWakeup
  else
    let agentSessTaint : List ScopeAddr :=
      match verifyWireCaller act.caller with
      | some who =>
          if who.isHuman then []
          else st.principalTaint who ++ sessionTaintsFromLanes st.lanes act.caller
      | none => []
    match act.trigger with
    | .humanManual _ =>
        if validCascadeSplit st.edition.maxHopDepth act.trigger act.spawnedChildren then
          let turnTaint := dedupScopes (act.target :: (agentSessTaint ++ act.readScopes))
          let newWakeups := act.spawnedChildren.map (fun c =>
            { eventId := c.eventId
              wakingScope := act.target
              targetScope := c.targetScope
              budget := c.budget
              hopDepth := 0
              inheritedTaint := turnTaint })
          .ok (st.consumedWatchEvents, st.pendingWakeups ++ newWakeups)
        else
          .error .cascadeBudgetViolated
    | .automatedReaction evId wakeScope allocB depth sessWire =>
        let watchKey : ScopedWatchKey :=
          { targetScope := act.target, wakingScope := wakeScope, eventId := evId }
        if st.consumedWatchEvents.contains watchKey then
          .error .duplicateOrInvalidWatchWakeup
        else
          match st.pendingWakeups.find? (fun w =>
            w.eventId == evId && w.wakingScope == wakeScope &&
            w.targetScope == act.target && w.budget == allocB && w.hopDepth == depth) with
          | none => .error .cascadeBudgetViolated
          | some w =>
              if validCascadeSplit st.edition.maxHopDepth act.trigger act.spawnedChildren then
                let turnTaint :=
                  dedupScopes (act.target :: (w.inheritedTaint ++ agentSessTaint ++ (wakeScope :: (sessWire ++ act.readScopes))))
                let remQueue := st.pendingWakeups.filter (fun p =>
                  !(p.eventId == evId && p.wakingScope == wakeScope && p.targetScope == act.target))
                let childWakeups := act.spawnedChildren.map (fun c =>
                  { eventId := c.eventId
                    wakingScope := act.target
                    targetScope := c.targetScope
                    budget := c.budget
                    hopDepth := depth + 1
                    inheritedTaint := turnTaint })
                .ok (watchKey :: st.consumedWatchEvents, remQueue ++ childWakeups)
              else
                .error .cascadeBudgetViolated

/-- Fixed governance path evaluation (§2.1 Line 3, §2.2 #4):
    runs in reserved room, immune to hostile `:base` validators, checking core keys (`RT-2B`),
    server-tracked taint (`RT-4A/B`), + `A5` + `S72`/`S73`. -/
def evalGovBranch {V R BP : Type} [RightLattice R]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R)
    (coSigners : List WireCaller) (govOp : GovOp) :
    Except RefuseReason (LaneState V R BP) :=
  if decide (act.stepCost > st.edition.reservedGovSteps) ||
     decide (act.byteCost > st.edition.reservedGovBytes) ||
     decide (act.stepCost > st.edition.maxStepFuel) ||
     decide (act.byteCost > st.edition.maxByteBudget) then
    .error .budgetExceeded
  else if match act.actingLoanId with
          | some lid => isBorrowedLoan ls.loans lid
          | none => false then
    .error .lentCannotEndLender_A5
  else
    let allWireSigners := act.caller :: coSigners
    let coreSigners := allWireSigners.filterMap (verifyCoreKeyCaller st.coreKeyRing)
    let taintScopes :=
      serverTrackedTaintScopes st.lanes st.pendingWakeups st.principalTaint
        act.caller act.target act.trigger act.readScopes []
    let needsRelease := taintScopes.any (fun s => s != act.target)
    let releaseOk : Bool :=
      if !needsRelease then true
      else match act.releaseAuth with
      | some rel =>
          validHumanReleaseFor st rel act.target &&
          taintScopes.all (fun s => s == act.target || rel.releasedScopes.contains s)
      | none => false
    if !releaseOk then
      .error .unreleasedTaintOrViewLeak
    else
      match evalKeyedGovTransition st.coreKeyRing st.edition.govPolicy ls.gov coreSigners govOp with
      | none => .error .governanceDenied
      | some nextGov =>
          let bp := st.taskBasePoint ls.lane
          let rd := st.edition.ruleDigest
          let seq := getPartNextSeq ls.partNextSeq act.target.part
          let ja : JudgedAct V R BP :=
            { lineStamp := ls.judgedLine.length
              partFactSeq := some seq
              act := act
              verdict := .taken
              ruleDigest := rd
              basePoint := bp }
          .ok { ls with
                judgedLine := ls.judgedLine ++ [ja]
                lastBasePoint := some bp
                partNextSeq := bumpPartNextSeq ls.partNextSeq act.target.part
                sessionTaints := recordAgentSessionTaint act.caller (act.target :: taintScopes) ls.sessionTaints
                gov := nextGov }

/-- Checks whether wire voucher `v` is backed by an authentic on-lane minted root voucher
    `iv ∈ ls.issuedVouchers` (`RT-1C`, `RT-1D`, `RT-1E`):
    - Either `v` is an exact on-lane minted voucher (`iv == v`), OR
    - `v` is a valid off-lane narrowing of an unspent delegable (`canGive = true`, `singleUse = false`)
      on-lane root `iv` (`v.ancestorVoucherIds.contains iv.id`), preserving `issuer`, `target`,
      `parentLoan`, `grantee`, narrowed rights, and narrowed `VoucherExpiry` (`maxTick` never widened/dropped!). -/
def voucherAuthenticatedOnLane {R : Type} [RightLattice R] [DecidableEq R]
    (issued : List (Voucher R)) (spent : List Nat) (v : Voucher R) : Bool :=
  issued.any (fun iv =>
    if iv.id == v.id then
      decide (iv = v)
    else
      v.ancestorVoucherIds.contains iv.id &&
      !spent.contains iv.id &&
      RightLattice.canGive iv.right &&
      !iv.expiry.singleUse &&
      (v.issuer == iv.issuer) &&
      (v.target == iv.target) &&
      (v.parentLoan == iv.parentLoan) &&
      (match iv.grantee with
       | none => true
       | some g => v.grantee == some g) &&
      rightNarrowed v.right iv.right &&
      voucherExpiryNarrowed v.expiry iv.expiry)

/-- Payload-specific checks for ordinary (non-governance) acts once fuel, isolation, and taint pass. -/
def evalOrdinaryPayload {V R BP : Type} [RightLattice R] [DecidableEq R]
    (st : ClusterState V R BP) (ls : LaneState V R BP)
    (callerWho : Principal) (act : ArrivedAct V R) :
    Except RefuseReason (LaneState V R BP) :=
  let bp := st.taskBasePoint ls.lane
  let rd := st.edition.ruleDigest
  match act.payload with
  | .writeFact place val casSeq =>
      match act.actingLoanId with
      | none => .error .missingOrInactivePermission
      | some lid =>
          match findLoan ls.loans lid, effectiveLoanRight maxLoanChainFuel ls.loans lid with
          | some rec, some eff =>
              if rec.holder != callerWho || rec.part != act.target.part || !RightLattice.canWrite eff then
                .error .missingOrInactivePermission
              else
                match casSeq with
                | none =>
                    let seq := getPartNextSeq ls.partNextSeq act.target.part
                    let ja : JudgedAct V R BP :=
                      { lineStamp := ls.judgedLine.length, partFactSeq := some seq,
                        act := act, verdict := .taken, ruleDigest := rd, basePoint := bp }
                    let cell : FactCell V :=
                      { part := act.target.part, place := place, val := val, factSeq := seq, writer := callerWho }
                    .ok { ls with
                          judgedLine := ls.judgedLine ++ [ja]
                          lastBasePoint := some bp
                          facts := putFactCell ls.facts cell
                          partNextSeq := bumpPartNextSeq ls.partNextSeq act.target.part }
                | some expected =>
                    -- Wired blind-writer CAS guard (Call 6b / Leak Case 3B):
                    -- Compare-and-set inspects existing `cell.factSeq` and therefore requires `canSee`
                    -- (or a valid human `ReleaseAuth` covering `act.target`); blind `casSeq = none` appends remain open!
                    let maySeeForCas : Bool :=
                      RightLattice.canSee eff ||
                      principalCanSeeScope st.lanes callerWho act.target ||
                      releaseCoversScope st act.releaseAuth act.target act.target
                    if !maySeeForCas then
                      .error .unreleasedTaintOrViewLeak
                    else
                      let casOk : Bool :=
                        match findFactCell ls.facts act.target.part place with
                        | some cell => cell.factSeq == expected
                        | none => expected == 0
                      if !casOk then
                        .error .casConflict
                      else
                        let seq := getPartNextSeq ls.partNextSeq act.target.part
                        let ja : JudgedAct V R BP :=
                          { lineStamp := ls.judgedLine.length, partFactSeq := some seq,
                            act := act, verdict := .taken, ruleDigest := rd, basePoint := bp }
                        let cell : FactCell V :=
                          { part := act.target.part, place := place, val := val, factSeq := seq, writer := callerWho }
                        .ok { ls with
                              judgedLine := ls.judgedLine ++ [ja]
                              lastBasePoint := some bp
                              facts := putFactCell ls.facts cell
                              partNextSeq := bumpPartNextSeq ls.partNextSeq act.target.part }
          | _, _ => .error .missingOrInactivePermission

  | .lendRight newId holder part newRight asLent =>
      match act.actingLoanId with
      | none => .error .missingOrInactivePermission
      | some giverLid =>
          if (findLoan ls.loans newId).isSome || (part != act.target.part) then
            .error .missingOrInactivePermission
          else
            match findLoan ls.loans giverLid, effectiveLoanRight maxLoanChainFuel ls.loans giverLid with
            | some giverRec, some giverEff =>
                if giverRec.holder != callerWho || giverRec.part != part then
                  .error .missingOrInactivePermission
                else if (giverRec.parent.isSome && !asLent) || (!holder.isHuman && !asLent) then
                  .error .rightWideningDenied
                else if !RightLattice.canGive giverEff && holder.isHuman then
                  .error .rightWideningDenied
                else if !rightNarrowed newRight giverEff then
                  .error .rightWideningDenied
                else
                  let newRec : LoanRecord R :=
                    { id := newId, holder := holder, part := part, right := newRight,
                      parent := if asLent then some giverLid else none, active := true }
                  let seq := getPartNextSeq ls.partNextSeq act.target.part
                  let ja : JudgedAct V R BP :=
                    { lineStamp := ls.judgedLine.length, partFactSeq := some seq,
                      act := act, verdict := .taken, ruleDigest := rd, basePoint := bp }
                  .ok { ls with
                        judgedLine := ls.judgedLine ++ [ja]
                        lastBasePoint := some bp
                        loans := newRec :: ls.loans
                        partNextSeq := bumpPartNextSeq ls.partNextSeq act.target.part }
            | _, _ => .error .missingOrInactivePermission

  | .revokeLoan targetLid =>
      match act.actingLoanId, findLoan ls.loans targetLid with
      | some actorLid, some targetRec =>
          match findLoan ls.loans actorLid, effectiveLoanRight maxLoanChainFuel ls.loans actorLid with
          | some actorRec, some actorEff =>
              if actorRec.holder != callerWho || !targetRec.active then
                .error .missingOrInactivePermission
              else if isLentFrom maxLoanChainFuel ls.loans actorLid targetLid then
                .error .lentCannotEndLender_A5
              else
                let mayEnd : Bool :=
                  (actorLid == targetLid) ||
                  isLentFrom maxLoanChainFuel ls.loans targetLid actorLid ||
                  (RightLattice.canOwn actorEff && !actorRec.parent.isSome && actorRec.part == targetRec.part)
                if !mayEnd then
                  .error .missingOrInactivePermission
                else
                  let updatedLoans := ls.loans.map (fun l =>
                    if l.id == targetLid then { l with active := false } else l)
                  let seq := getPartNextSeq ls.partNextSeq act.target.part
                  let ja : JudgedAct V R BP :=
                    { lineStamp := ls.judgedLine.length, partFactSeq := some seq,
                      act := act, verdict := .taken, ruleDigest := rd, basePoint := bp }
                  .ok { ls with
                        judgedLine := ls.judgedLine ++ [ja]
                        lastBasePoint := some bp
                        loans := updatedLoans
                        partNextSeq := bumpPartNextSeq ls.partNextSeq act.target.part }
          | _, _ => .error .missingOrInactivePermission
      | _, _ => .error .missingOrInactivePermission

  | .issueVoucher iv =>
      match act.actingLoanId with
      | none => .error .missingOrInactivePermission
      | some lid =>
          if (lid != iv.parentLoan) || (iv.issuer != callerWho) || (iv.target != act.target) ||
             ls.issuedVouchers.any (fun x => x.id == iv.id) || ls.spentVouchers.contains iv.id ||
             !iv.ancestorVoucherIds.isEmpty then
            .error .voucherInvalidOrSpent
          else
            match findLoan ls.loans lid, effectiveLoanRight maxLoanChainFuel ls.loans lid with
            | some parentRec, some parentEff =>
                if (parentRec.holder != callerWho) || (parentRec.part != act.target.part) then
                  .error .missingOrInactivePermission
                else if !rightNarrowed iv.right parentEff ||
                        ((iv.grantee != some callerWho) && !RightLattice.canGive parentEff) then
                  .error .rightWideningDenied
                else
                  let seq := getPartNextSeq ls.partNextSeq act.target.part
                  let ja : JudgedAct V R BP :=
                    { lineStamp := ls.judgedLine.length, partFactSeq := some seq,
                      act := act, verdict := .taken, ruleDigest := rd, basePoint := bp }
                  .ok { ls with
                        judgedLine := ls.judgedLine ++ [ja]
                        lastBasePoint := some bp
                        issuedVouchers := iv :: ls.issuedVouchers
                        partNextSeq := bumpPartNextSeq ls.partNextSeq act.target.part }
            | _, _ => .error .missingOrInactivePermission

  | .spendVoucher v place val =>
      let granteeOk : Bool :=
        match v.grantee with
        | none => true
        | some g => g == callerWho
      let alreadySpent : Bool :=
        ls.spentVouchers.contains v.id ||
        v.ancestorVoucherIds.any (fun aid => ls.spentVouchers.contains aid)
      if (v.target != act.target) || !granteeOk || alreadySpent ||
         !voucherAuthenticatedOnLane ls.issuedVouchers ls.spentVouchers v then
        .error .voucherInvalidOrSpent
      else
        match findLoan ls.loans v.parentLoan, effectiveLoanRight maxLoanChainFuel ls.loans v.parentLoan with
        | some parentRec, some parentEff =>
            let delegableOk : Bool :=
              (callerWho == v.issuer) || RightLattice.canGive parentEff
            let effVoucherRight := RightLattice.meet v.right parentEff
            let expiryOk : Bool :=
              match v.expiry.maxTick with
              | none => true
              | some maxTick => decide (st.latestClockTick ≤ maxTick)
            if (parentRec.holder != v.issuer) || (parentRec.part != act.target.part) ||
               !delegableOk || !expiryOk ||
               !rightNarrowed v.right parentEff || !RightLattice.canWrite effVoucherRight then
              .error .voucherInvalidOrSpent
            else
              let nextSpent :=
                if v.expiry.singleUse then v.id :: ls.spentVouchers else ls.spentVouchers
              let seq := getPartNextSeq ls.partNextSeq act.target.part
              let ja : JudgedAct V R BP :=
                { lineStamp := ls.judgedLine.length, partFactSeq := some seq,
                  act := act, verdict := .taken, ruleDigest := rd, basePoint := bp }
              let cell : FactCell V :=
                { part := act.target.part, place := place, val := some val, factSeq := seq, writer := callerWho }
              .ok { ls with
                    judgedLine := ls.judgedLine ++ [ja]
                    lastBasePoint := some bp
                    facts := putFactCell ls.facts cell
                    spentVouchers := nextSpent
                    partNextSeq := bumpPartNextSeq ls.partNextSeq act.target.part }
        | _, _ => .error .voucherInvalidOrSpent

  | .govern _ _ => .error .governanceDenied

/-- Ordinary (non-governance) branch: enforces read-slice physical fact sandboxing (`RT-3A`),
    step/byte fuel (§2.2 #5), cross-line isolation (§2.2 #2), server-tracked wakeup/session taint &
    validator-as-view duality (`RT-4A/B`, §2.2 #6), hostile validator narrowing, and payload checks. -/
def evalOrdinaryBranch {V R BP : Type} [RightLattice R] [DecidableEq R] [ValueCarrier V R]
    (st : ClusterState V R BP) (ls : LaneState V R BP)
    (callerWho : Principal) (act : ArrivedAct V R) :
    Except RefuseReason (LaneState V R BP) :=
  let visFacts := validatorVisibleFacts st ls callerWho act
  let valOut := st.edition.hostileValidator ls.lane visFacts act
  let payloadBytes : Nat :=
    match act.payload with
    | .writeFact _ (some v) _ => ValueCarrier.byteSize (R := R) v
    | .spendVoucher _ _ v => ValueCarrier.byteSize (R := R) v
    | _ => 0
  let totalSteps := act.stepCost + valOut.extraSteps
  let totalBytes := act.byteCost + valOut.extraBytes + payloadBytes
  if decide (totalSteps > st.edition.maxStepFuel) ||
     decide (totalBytes > st.edition.maxByteBudget) then
    .error .budgetExceeded
  else if (act.readScopes ++ valOut.requestedScopes).any (fun s => s.lane != ls.lane) then
    .error .crossLineMutablePeek
  else
    let taintScopes :=
      serverTrackedTaintScopes st.lanes st.pendingWakeups st.principalTaint
        act.caller act.target act.trigger act.readScopes valOut.requestedScopes
    let senderBlindValidatorRead :=
      valOut.requestedScopes.any (fun s => !principalCanSeeScope st.lanes callerWho s)
    let crossScopeFlow := taintScopes.any (fun s => s != act.target)
    let leakCheckOk : Bool :=
      if !senderBlindValidatorRead && !crossScopeFlow then
        true
      else
        match act.releaseAuth with
        | none => false
        | some rel =>
            validHumanReleaseFor st rel act.target &&
            taintScopes.all (fun s =>
              (s == act.target && !senderBlindValidatorRead) ||
              rel.releasedScopes.contains s) &&
            valOut.requestedScopes.all (fun s =>
              principalCanSeeScope st.lanes callerWho s ||
              rel.releasedScopes.contains s)
    if !leakCheckOk then
      .error .unreleasedTaintOrViewLeak
    else if !valOut.accept then
      .error .hostileValidatorRejected
    else
      match evalOrdinaryPayload st ls callerWho act with
      | .error r => .error r
      | .ok ls' =>
          .ok { ls' with
                sessionTaints :=
                  recordAgentSessionTaint act.caller (act.target :: taintScopes) ls'.sessionTaints }

/-- Waist-1 Gate Decision & State Transition on an `ArrivedAct` (§2.1 Lines 1–7, §2.2 #1–#6). -/
def evalGateAct {V R BP : Type} [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R) :
    LaneState V R BP × List ScopedWatchKey × List PendingWakeup :=
  let bp := st.taskBasePoint ls.lane
  let rd := st.edition.ruleDigest
  let refuse (r : RefuseReason) :=
    (recordRefused ls act r rd (monotonicRefusalBp ls.lastBasePoint bp),
     st.consumedWatchEvents, st.pendingWakeups)
  if !monoBaseOk ls.lastBasePoint bp then
    refuse .basePolicyRollback
  else match verifyWireCaller act.caller with
  | none => refuse .invalidCallerOrMagicSystem
  | some callerWho =>
    if !(act.outsideFacts.all (fun obs => obs.sealedByOperator)) then
      refuse .unsealedOutsideFact
    else if !grainAllowsScope st.edition.grainMode act.target || (act.target.lane != ls.lane) then
      refuse .disallowedGrainPart
    else
      match evalWatchTrigger st act with
      | .error r => refuse r
      | .ok (consumed', pending') =>
          let branchRes : Except RefuseReason (LaneState V R BP) :=
            match act.payload with
            | .govern coSigners govOp => evalGovBranch st ls act coSigners govOp
            | _ => evalOrdinaryBranch st ls callerWho act
          match branchRes with
          | .error r => refuse r
          | .ok ls' => (ls', consumed', pending')

/-- Cluster-wide transition relation:
    1. `processAct`: runs `evalGateAct` on a lane's arrived act;
    2. `upgradeEdition`: deploys a new edition (`ruleDigest`, cost limits, or hostile `:base` validator)
       for FUTURE acts without touching any lane's recorded `judgedLine` (`A7`);
    3. `replicateBasePoint`: advances a task's colocated `:base` replica point (`|all` microbatch replication). -/
inductive ClusterStep {V R BP : Type} [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP] :
    ClusterState V R BP → ClusterState V R BP → Prop where
  | processAct (st : ClusterState V R BP) (ls ls' : LaneState V R BP)
      (act : ArrivedAct V R) (consumed' : List ScopedWatchKey) (pending' : List PendingWakeup)
      (hFind : findLane st.lanes ls.lane = some ls)
      (hEval : evalGateAct st ls act = (ls', consumed', pending')) :
      ClusterStep st
        { st with
          lanes := putLane st.lanes ls'
          consumedWatchEvents := consumed'
          pendingWakeups := pending' }
  | upgradeEdition (st : ClusterState V R BP) (newEd : EditionConfig V R) :
      ClusterStep st { st with edition := newEd }
  | replicateBasePoint (st : ClusterState V R BP) (targetLane : LaneId) (newBp : BP)
      (hMono : CausalOrder.le (st.taskBasePoint targetLane) newBp) :
      ClusterStep st
        { st with
          taskBasePoint := fun l => if l == targetLane then newBp else st.taskBasePoint l }

/-- Multi-step reflexive-transitive execution trace over `ClusterStep`. -/
inductive ClusterTrace {V R BP : Type} [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP] :
    ClusterState V R BP → ClusterState V R BP → Prop where
  | refl (st : ClusterState V R BP) : ClusterTrace st st
  | step {s1 s2 s3 : ClusterState V R BP} :
      ClusterStep s1 s2 → ClusterTrace s2 s3 → ClusterTrace s1 s3

end WaistOvernight
