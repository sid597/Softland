/-
  Waist1/Core.lean

  Formalization of Softland's 7-line Waist-1 Core Transition System
  (00-WAIST-1-AND-WAIST-2.md §2.1–§2.3, parameterized by `Waist1Config`
  over open algebraic interfaces `[VoucherValue V] [RightLattice R] [CausalPoint P]`),
  hardened against all Wave-1 Side-A and Blind Red-Team findings (`W1-1`–`W1-15`):

  - No `:system` principal exists anywhere in `PrincipalKind`; `magicSystemClaim` is refused (§2.2 #1).
  - Outside observations & clock ticks require a verified `operatorBoundaryKey` seal; sealed
    clock ticks monotonically advance `currentSealedTick` (§2.2 #1, `W1-8`).
  - Every judged act (Taken or Refused) appends an immutable `JudgedEntry` recording
    `(verdict, rule-digest, base-point)` (Line 1, Call 1, `A7`). `recordRefusal` NEVER mutates
    `lanes`, `facts`, `perms`, `releases`, vouchers, or cascade slots (`S33`, `W1-6`).
  - Standing is verified BEFORE lane-private checks (existence, closure, base-point, limits,
    wakeups), collapsing outsider probes to uniform `.invalidStanding` (`W1-10`).
  - Permissions enforce part-scope containment (`partScopeContains`, `W1-1`), forbid loan
    laundering (`W1-2`/`W1-3`), preserve `lentFrom` on deactivation/lowering, forbid lent
    `:owner` when `call4_forbidLentOwner = true`, and enforce `A5` on both `endPerm` and
    in-place `lowerPerm` (§2.2 #3).
  - Fixed governance path requires operable lane-wide non-lent owners (`W1-4`, `W1-15`),
    forbids non-owner `givenBy` mutations of owners, gates ALL 5 multi-owner ops (`closeLane`,
    `endPerm`, `lowerPerm`, `grantPerm` `addOwner`, `setLaneLimits` + `upgradeEdition` on `:base`)
    with `S73` & Call 5 quorum, enforces non-zero domain limit floors (`W1-5`), freezes closed
    lanes (`W1-13`), and requires authenticated monotonic `upgradeEdition` (`W1-12`).
  - Releases are state-backed (`s.releases`, minted ONLY by human core keys), vouchers must be
    issued on-lane and unexpired against `currentSealedTick` (`W1-8`), `:base` is voucher-clean
    across ALL write paths including `reactiveAct` (`W1-7`), and `Core` directly enforces
    `MintedSlot` cross-lane cascade budget conservation, `maxCascadeDepth`, per-lane
    `(lane, wakingActId, slotIdx)` single-fire consumption, and slot-derived taint (`W1-9`, `W1-10`).
-/

import Waist1.Interfaces

namespace Waist1

-- ============================================================================
-- 1. Core Identifiers, Principals, Authentication, and Boundary Origins
-- ============================================================================

abbrev LaneId := Nat
abbrev PartId := Nat
abbrev PermId := Nat

def baseLaneId  : LaneId := 0
def partPrivate : PartId := 0
def partExport  : PartId := 1
def partInbox   : PartId := 2

/-- Accountable principal kinds. Explicitly NO `:system` sender (§2.2 #1). -/
inductive PrincipalKind where
  | human
  | agent
  | run
  deriving DecidableEq, Repr

structure Principal where
  id   : Nat
  kind : PrincipalKind
  deriving DecidableEq, Repr

def Principal.isHuman (p : Principal) : Bool :=
  match p.kind with
  | .human => true
  | _      => false

/-- Caller authentication proof presented at the Waist-1 gate. -/
inductive AuthProof where
  | coreKeySig      (signer : Principal) (keyId : Nat)
  | verifiedSession (signer : Principal) (sessionId : Nat)
  | unverifiedClaim (claimed : Principal)
  | magicSystemClaim
  deriving DecidableEq, Repr

def AuthProof.claimedPrincipal : AuthProof → Option Principal
  | .coreKeySig p _      => some p
  | .verifiedSession p _ => some p
  | .unverifiedClaim p   => some p
  | .magicSystemClaim    => none

def AuthProof.isCoreKeySig : AuthProof → Bool
  | .coreKeySig _ _ => true
  | _               => false

/-- Origin of a fact payload: internal computation vs outside-world/clock observation.
    Operator-sealed clock ticks carry the authoritative tick timestamp (`W1-8`). -/
inductive FactOrigin where
  | internal
  | outsideObservation (opSealKey : Option Nat)
  | clockTick          (opSealKey : Option Nat) (tick : Nat)
  deriving DecidableEq, Repr

def FactOrigin.isSealedBy (orig : FactOrigin) (opKey : Nat) : Bool :=
  match orig with
  | .internal                     => true
  | .outsideObservation (some k)  => decide (opKey ≠ 0 ∧ k = opKey)
  | .outsideObservation none      => false
  | .clockTick (some k) _         => decide (opKey ≠ 0 ∧ k = opKey)
  | .clockTick none _             => false

def FactOrigin.nextSealedTick (cur : Nat) : FactOrigin → Nat
  | .clockTick _ t => Nat.max cur t
  | _              => cur

-- ============================================================================
-- 2. Permissions, Lending Chains, Part Containment, and Effective Rights
-- ============================================================================

/-- Stored permission record. Ending sets `active := false` and lowering narrows `rights`
    via lattice meet while PRESERVING `lentFrom` and `part` (§2.2 #3, `W1-1`). -/
structure PermRecord (R : Type) where
  permId    : PermId
  lane      : LaneId
  part      : Option PartId   -- `none` = lane-wide (required for owners); `some p` = scoped to part `p`
  holder    : Principal
  rights    : R
  givenBy   : Principal
  underPerm : Option PermId
  lentFrom  : Option PermId
  active    : Bool
  deriving DecidableEq, Repr

def findPerm {R : Type} (perms : List (PermRecord R)) (pid : PermId) : Option (PermRecord R) :=
  perms.find? (fun p => p.permId == pid)

/-- Decidable well-founded check whether `pid` currently stands (active, and every
    `lentFrom` ancestor stands). Fuel bounds traversal cleanly; under `PermsWF`
    (`parent < permId`), `pid + 1` is always sufficient. -/
def permStandsFuel {R : Type} (perms : List (PermRecord R)) : Nat → PermId → Bool
  | 0, _          => false
  | fuel + 1, pid =>
    match findPerm perms pid with
    | none   => false
    | some p =>
      if !p.active then false
      else match p.lentFrom with
        | none        => true
        | some parent => permStandsFuel perms fuel parent

def permStands {R : Type} (perms : List (PermRecord R)) (pid : PermId) : Bool :=
  permStandsFuel perms (pid + 1) pid

/-- Compute effective rights of a permission by intersecting with all `lentFrom` ancestors. -/
def effectiveRightsFuel {R : Type} [RightLattice R] (perms : List (PermRecord R)) :
    Nat → PermId → R
  | 0, _          => RightLattice.bot
  | fuel + 1, pid =>
    match findPerm perms pid with
    | none   => RightLattice.bot
    | some p =>
      if !p.active then RightLattice.bot
      else match p.lentFrom with
        | none        => p.rights
        | some parent => RightLattice.meet p.rights (effectiveRightsFuel perms fuel parent)

def effectiveRights {R : Type} [RightLattice R] (perms : List (PermRecord R)) (pid : PermId) : R :=
  effectiveRightsFuel perms (pid + 1) pid

/-- Check whether `anc` is a `lentFrom` ancestor of `desc` (transitively, even if
    intermediate permissions have been ended — because `lentFrom` is preserved!). -/
def isLentAncestorFuel {R : Type} (perms : List (PermRecord R)) :
    Nat → PermId → PermId → Bool
  | 0, _, _           => false
  | fuel + 1, anc, cur =>
    match findPerm perms cur with
    | none   => false
    | some p =>
      match p.lentFrom with
      | none        => false
      | some parent =>
        if parent == anc then true
        else isLentAncestorFuel perms fuel anc parent

def isLentAncestor {R : Type} (perms : List (PermRecord R)) (anc desc : PermId) : Bool :=
  isLentAncestorFuel perms (desc + 1) anc desc

/-- Relational transitive closure of `lentFrom` for clean inductive proofs. -/
inductive LentAncestor {R : Type} (perms : List (PermRecord R)) : PermId → PermId → Prop where
  | direct {anc desc : PermId} {rec : PermRecord R} :
      findPerm perms desc = some rec →
      rec.lentFrom = some anc →
      LentAncestor perms anc desc
  | step {anc mid desc : PermId} {rec : PermRecord R} :
      findPerm perms desc = some rec →
      rec.lentFrom = some mid →
      LentAncestor perms anc mid →
      LentAncestor perms anc desc

/-- Well-formedness of the permission table: strictly decreasing `lentFrom` IDs
    (acyclicity & exact `pid + 1` fuel), same-lane inheritance, AND part-scope
    containment (`partScopeContains prec.part p.part = true`, closing `W1-1`)! -/
def PermsWF {R : Type} [RightLattice R] (nextPermId : PermId) (perms : List (PermRecord R)) : Prop :=
  (∀ p ∈ perms, p.permId < nextPermId) ∧
  (∀ p ∈ perms, findPerm perms p.permId = some p) ∧
  (∀ p parent, findPerm perms p.permId = some p → p.lentFrom = some parent →
    parent < p.permId ∧
    ∃ prec, findPerm perms parent = some prec ∧
            prec.lane = p.lane ∧
            partScopeContains prec.part p.part = true)

theorem effectiveRightsFuel_le_stored {R : Type} [RightLattice R]
    (perms : List (PermRecord R)) :
    ∀ (fuel : Nat) (pid : PermId) (p : PermRecord R),
      findPerm perms pid = some p →
      RightLattice.le (effectiveRightsFuel perms fuel pid) p.rights
  | 0, _, p, _ => RightLattice.bot_le p.rights
  | fuel + 1, pid, p, hfind => by
      simp only [effectiveRightsFuel, hfind]
      cases hact : p.active with
      | false =>
        simp only [Bool.not_false, ↓reduceIte]
        exact RightLattice.bot_le p.rights
      | true =>
        simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
        cases hlent : p.lentFrom with
        | none => exact RightLattice.le_refl p.rights
        | some parent => exact RightLattice.meet_le_left p.rights _

theorem findPerm_permId {R : Type} {perms : List (PermRecord R)} {pid : PermId} {p : PermRecord R}
    (h : findPerm perms pid = some p) : p.permId = pid := by
  unfold findPerm at h
  have hbeq := List.find?_some h
  exact beq_iff_eq.mp hbeq

theorem findPerm_mem {R : Type} {perms : List (PermRecord R)} {pid : PermId} {p : PermRecord R}
    (h : findPerm perms pid = some p) : p ∈ perms := by
  unfold findPerm at h
  exact List.mem_of_find?_eq_some h

theorem effectiveRightsFuel_eq_of_gt {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms) :
    ∀ (pid : Nat) (f₁ f₂ : Nat),
      pid < f₁ → pid < f₂ →
      effectiveRightsFuel perms f₁ pid = effectiveRightsFuel perms f₂ pid := by
  intro pid
  induction pid using Nat.strongRecOn with
  | ind pid ih =>
    intro f₁ f₂ hf1 hf2
    cases f₁ with
    | zero => exact absurd hf1 (Nat.not_lt_zero _)
    | succ f₁' =>
      cases f₂ with
      | zero => exact absurd hf2 (Nat.not_lt_zero _)
      | succ f₂' =>
        simp only [effectiveRightsFuel]
        cases hfind : findPerm perms pid with
        | none => rfl
        | some p =>
          have hmem : p ∈ perms := findPerm_mem hfind
          have hid : p.permId = pid := findPerm_permId hfind
          cases hact : p.active with
          | false => simp [hact]
          | true =>
            simp only [hact, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
            cases hlent : p.lentFrom with
            | none => rfl
            | some parent =>
              have hfind' : findPerm perms p.permId = some p := hwf.2.1 p hmem
              have hlt : parent < pid := by
                have := (hwf.2.2 p parent hfind' hlent).1
                rw [hid] at this
                exact this
              have hf1' : parent < f₁' := Nat.lt_of_lt_of_le hlt (Nat.le_of_lt_succ hf1)
              have hf2' : parent < f₂' := Nat.lt_of_lt_of_le hlt (Nat.le_of_lt_succ hf2)
              have heq := ih parent hlt f₁' f₂' hf1' hf2'
              dsimp only
              rw [heq]

/-- Attenuation theorem over ANY `[RightLattice R]`:
    if `desc` is lent from `parent`, its effective rights are ALWAYS `≤` `parent`'s effective rights. -/
theorem effectiveRights_le_parent {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    {desc parent : PermId} {p : PermRecord R}
    (hfind : findPerm perms desc = some p)
    (hlent : p.lentFrom = some parent) :
    RightLattice.le (effectiveRights perms desc) (effectiveRights perms parent) := by
  unfold effectiveRights
  simp only [effectiveRightsFuel, hfind]
  cases hact : p.active with
  | false =>
    simp only [Bool.not_false, ↓reduceIte]
    exact RightLattice.bot_le _
  | true =>
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, hlent]
    have hmem : p ∈ perms := findPerm_mem hfind
    have hid : p.permId = desc := findPerm_permId hfind
    have hfind' : findPerm perms p.permId = some p := hwf.2.1 p hmem
    have hlt : parent < desc := by
      have := (hwf.2.2 p parent hfind' hlent).1
      rw [hid] at this
      exact this
    have heq : effectiveRightsFuel perms desc parent = effectiveRightsFuel perms (parent + 1) parent :=
      effectiveRightsFuel_eq_of_gt hwf parent desc (parent + 1) hlt (Nat.lt_succ_self parent)
    rw [heq]
    exact RightLattice.meet_le_right p.rights _

/-- Transitive attenuation theorem over ANY `[RightLattice R]`. -/
theorem effectiveRights_le_ancestor {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    {anc desc : PermId} (hanc : LentAncestor perms anc desc) :
    RightLattice.le (effectiveRights perms desc) (effectiveRights perms anc) := by
  induction hanc with
  | direct hfind hlent => exact effectiveRights_le_parent hwf hfind hlent
  | step hfind hlent _ ih => exact RightLattice.le_trans (effectiveRights_le_parent hwf hfind hlent) ih

/-- Transitive part-scope containment theorem (`W1-1`):
    along ANY lending chain `LentAncestor perms anc desc`, `desc.part` can NEVER widen
    past `anc.part`! -/
theorem partScope_le_ancestor {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    {anc desc : PermId} (hanc : LentAncestor perms anc desc) :
    ∀ {pAnc pDesc : PermRecord R},
      findPerm perms anc = some pAnc →
      findPerm perms desc = some pDesc →
      partScopeContains pAnc.part pDesc.part = true := by
  induction hanc with
  | @direct d rec hfind hlent =>
    intro pAnc pDesc hfa hfd
    rw [hfind] at hfd; cases hfd
    have hmem := findPerm_mem hfind
    have hfind' := hwf.2.1 rec hmem
    rcases hwf.2.2 rec anc hfind' hlent with ⟨_, prec, hprecFind, _, hpart⟩
    rw [hfa] at hprecFind; cases hprecFind
    exact hpart
  | @step m d rec hfind hlent _ ih =>
    intro pAnc pDesc hfa hfd
    rw [hfind] at hfd; cases hfd
    have hmem := findPerm_mem hfind
    have hfind' := hwf.2.1 rec hmem
    rcases hwf.2.2 rec m hfind' hlent with ⟨_, prec, hprecFind, _, hpartMid⟩
    exact partScopeContains_trans (ih hfa hprecFind) hpartMid

theorem isLentAncestorFuel_of_LentAncestor {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    {anc desc : PermId} (hanc : LentAncestor perms anc desc) :
    ∀ fuel : Nat, desc < fuel → isLentAncestorFuel perms fuel anc desc = true := by
  induction hanc with
  | direct hfind hlent =>
    intro fuel hlt
    cases fuel with
    | zero => exact absurd hlt (Nat.not_lt_zero _)
    | succ f => simp [isLentAncestorFuel, hfind, hlent]
  | @step mid desc rec hfind hlent _ ih =>
    intro fuel hlt
    cases fuel with
    | zero => exact absurd hlt (Nat.not_lt_zero _)
    | succ f =>
      simp only [isLentAncestorFuel, hfind, hlent]
      by_cases hmeq : (mid == anc) = true
      · simp [hmeq]
      · simp only [hmeq, Bool.false_eq_true, ↓reduceIte]
        have hmem := findPerm_mem hfind
        have hid := findPerm_permId hfind
        have hfind' := hwf.2.1 rec hmem
        have hltMid := (hwf.2.2 rec mid hfind' hlent).1
        rw [hid] at hltMid
        exact ih f (Nat.lt_of_lt_of_le hltMid (Nat.le_of_lt_succ hlt))

theorem isLentAncestor_of_LentAncestor {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    {anc desc : PermId} (hanc : LentAncestor perms anc desc) :
    isLentAncestor perms anc desc = true :=
  isLentAncestorFuel_of_LentAncestor hwf hanc (desc + 1) (Nat.lt_succ_self desc)

theorem LentAncestor_of_isLentAncestorFuel {R : Type} (perms : List (PermRecord R)) :
    ∀ fuel anc desc, isLentAncestorFuel perms fuel anc desc = true → LentAncestor perms anc desc
  | 0, _, _, h => by simp [isLentAncestorFuel] at h
  | fuel + 1, anc, desc, h => by
      simp only [isLentAncestorFuel] at h
      cases hfind : findPerm perms desc with
      | none => simp [hfind] at h
      | some p =>
        simp only [hfind] at h
        cases hlent : p.lentFrom with
        | none => simp [hlent] at h
        | some parent =>
          simp only [hlent] at h
          by_cases hpeq : (parent == anc) = true
          · have heq : parent = anc := beq_iff_eq.mp hpeq
            subst heq
            exact .direct hfind hlent
          · simp only [hpeq, Bool.false_eq_true, ↓reduceIte] at h
            exact .step hfind hlent (LentAncestor_of_isLentAncestorFuel perms fuel anc parent h)

-- ============================================================================
-- 3. Lanes, Facts, Releases, Cascade Slot Helpers, Ledger, and Waist-1 State
-- ============================================================================

structure LaneMeta (P : Type) where
  laneId          : LaneId
  isBase          : Bool
  isClosed        : Bool
  customStepLimit : Nat
  customByteLimit : Nat
  lastBasePoint   : P
  deriving DecidableEq, Repr

structure FactRecord (V : Type) where
  lane   : LaneId
  part   : PartId
  entity : Nat
  key    : Nat
  val    : V
  origin : FactOrigin
  deriving DecidableEq, Repr

/-- State-backed cross-part release authorization minted ONLY by a human core key (`W1-9`). -/
structure ReleaseRecord where
  lane         : LaneId
  sourcePart   : PartId
  targetPart   : PartId
  authorizedBy : Principal
  deriving DecidableEq, Repr

def hasAuthorizedRelease (rels : List ReleaseRecord) (lid : LaneId) (src dst : PartId) : Bool :=
  rels.any (fun r => r.lane == lid && r.sourcePart == src && r.targetPart == dst)

/-- Atomically mint child cascade slots on a waking line (`W1-9` / `C-06`). -/
def mintChildSlots (wakingActId : Nat) (wakingPart : PartId) (depth : Nat) :
    Nat → List (LaneId × Nat) → List MintedSlot
  | _,   []              => []
  | idx, (tl, bud) :: rs =>
    { wakingActId := wakingActId, slotIdx := idx, targetLane := tl,
      wakingPart := wakingPart, allocBudget := bud, depth := depth } ::
    mintChildSlots wakingActId wakingPart depth (idx + 1) rs

theorem slotsBudget_mintChildSlots (wid wp d : Nat) :
    ∀ (idx : Nat) (splits : List (LaneId × Nat)),
      slotsBudget (mintChildSlots wid wp d idx splits) = (splits.map Prod.snd).sum
  | _, [] => rfl
  | idx, (_, b) :: rs => by
      simp only [mintChildSlots, slotsBudget, List.map_cons, List.sum_cons]
      rw [slotsBudget_mintChildSlots wid wp d (idx + 1) rs]

/-- Remove the first exact occurrence of a redeemed `MintedSlot` from `unredeemedSlots`. -/
def removeFirstSlot (sl : MintedSlot) : List MintedSlot → List MintedSlot
  | []      => []
  | x :: xs => if x == sl then xs else x :: removeFirstSlot sl xs

theorem slotsBudget_removeFirstSlot (sl : MintedSlot) :
    ∀ (xs : List MintedSlot), xs.contains sl = true →
      slotsBudget (removeFirstSlot sl xs) + sl.allocBudget = slotsBudget xs
  | [], h => by simp at h
  | x :: xs, h => by
      simp only [removeFirstSlot]
      cases heq : (x == sl) with
      | true =>
        have hxs : x = sl := beq_iff_eq.mp heq
        subst hxs
        simp only [↓reduceIte, slotsBudget]
        omega
      | false =>
        simp only [Bool.false_eq_true, ↓reduceIte, slotsBudget]
        have hmem : xs.contains sl = true := by
          simp only [List.contains_cons, Bool.or_eq_true] at h
          rcases h with h1 | h2
          · have hxs := beq_iff_eq.mp h1; subst hxs; simp at heq
          · exact h2
        have ih := slotsBudget_removeFirstSlot sl xs hmem
        omega

inductive RefusalReason where
  | unauthenticatedSender
  | forbiddenMagicSystem
  | unsealedOutsideFact
  | basePointRollback
  | crossBoundaryPeekWithoutRelease
  | closedLane
  | unknownLane
  | laneAlreadyExists
  | invalidStanding
  | a5UpwardLoanEnd
  | a5UpwardLoanLower
  | a5LentOwnerForbidden
  | a5LoanLaunderingForbidden
  | s72CannotCloseBase
  | s72ZeroOwnersRemaining
  | s73UnilateralMultiOwnerAction
  | quorumNotMet
  | budgetExceeded
  | invalidLaneLimitFloor
  | duplicateWakeup
  | taintedAutomatedLeak
  | cascadeBudgetExceeded
  | voucherInvalidOrSpent
  | voucherNotStrippedOnBasePromotion
  | nonCoreKeyGovernance
  | invalidPartForGrain
  | editionRollback
  deriving DecidableEq, Repr

inductive Verdict where
  | taken
  | refused (reason : RefusalReason)
  deriving DecidableEq, Repr

/-- Recorded action classification in the immutable judged ledger (for auditing §2.2). -/
inductive ActionAuditTag where
  | makeLane
  | writeFact (origin : FactOrigin) (peeksOtherLine : Bool) (peeksHiddenSameLine : Bool)
              (hasRelease : Bool) (promotedToBase : Bool)
  | grantPerm (lentFrom : Option PermId) (isOwnerMint : Bool)
              (ownerCountBefore : Nat) (signerCount : Nat)
  | endPerm   (targetPerm : PermId) (actingPerm : Option PermId) (wasCoOwnerRemoval : Bool)
              (ownerCountBefore : Nat) (signerCount : Nat)
  | lowerPerm (targetPerm : PermId) (actingPerm : Option PermId) (wasCoOwnerLowering : Bool)
              (ownerCountBefore : Nat) (signerCount : Nat)
  | closeLane (ownerCountBefore : Nat) (signerCount : Nat) (usedCoreKeys : Bool)
  | setLaneLimits (ownerCountBefore : Nat) (signerCount : Nat)
  | upgradeEdition (oldEd newEd : Nat) (ownerCountBefore : Nat) (signerCount : Nat)
  | authorizeRelease (srcPart dstPart : PartId)
  | issueVoucher (vc : Voucher)
  | spendVoucher (vc : Voucher) (tickAtSpend : Nat)
  | reactiveAct (wakeKey : LaneId × Nat × Nat) (tainted : Bool) (hasRelease : Bool)
                (parentBudget : Nat) (childBudgets : List Nat)
  deriving DecidableEq, Repr

/-- Immutable entry recorded on a lane's judged line (Line 1, Call 1, `A7`, `S33`). -/
structure JudgedEntry (V P : Type) where
  entryIdx    : Nat
  lane        : LaneId
  part        : PartId
  sender      : Option Principal
  auth        : AuthProof
  verdict     : Verdict
  ruleDigest  : Nat
  basePoint   : P
  stepsUsed   : Nat
  bytesUsed   : Nat
  stepLimit   : Nat
  byteLimit   : Nat
  auditTag    : ActionAuditTag
  payload     : Option V
  deriving DecidableEq, Repr

/-- Complete Waist-1 system state over open `V`, `R`, `P` with state-backed releases,
    issued vouchers, operator-sealed clock tick, and cross-lane `MintedSlot` cascade accounting. -/
structure Waist1State (V R P : Type) where
  operatorBoundaryKey : Nat
  currentEdition      : Nat
  currentRuleDigest   : Nat
  currentSealedTick   : Nat
  validCoreKeys       : List (Principal × Nat)
  activeSessions      : List (Principal × Nat)
  lanes               : List (LaneMeta P)
  perms               : List (PermRecord R)
  nextPermId          : PermId
  facts               : List (FactRecord V)
  releases            : List ReleaseRecord
  issuedVouchers      : List Voucher
  spentVouchers       : List (LaneId × Nat)
  unredeemedSlots     : List MintedSlot
  consumedWakeIds     : List (LaneId × Nat × Nat)
  reactiveTurnsFired  : Nat
  seededCascadeBudget : Nat
  ledger              : List (JudgedEntry V P)
  deriving DecidableEq, Repr

-- ============================================================================
-- 4. State Helpers (Operable Standing Owners, Auth Verification, Part Visibility)
-- ============================================================================

def findLane {V R P : Type} (s : Waist1State V R P) (lid : LaneId) : Option (LaneMeta P) :=
  s.lanes.find? (fun l => l.laneId == lid)

def laneLastBasePoint {V R P : Type} [CausalPoint P] (s : Waist1State V R P) (lid : LaneId) : P :=
  match findLane s lid with
  | some l => l.lastBasePoint
  | none   => CausalPoint.origin

def isVerifiedAuth {V R P : Type} (s : Waist1State V R P) : AuthProof → Bool
  | .coreKeySig p k      => s.validCoreKeys.contains (p, k)
  | .verifiedSession p i => s.activeSessions.contains (p, i)
  | .unverifiedClaim _   => false
  | .magicSystemClaim    => false

def isVerifiedCoreKey {V R P : Type} (s : Waist1State V R P) (p : Principal) (k : Nat) : Bool :=
  s.validCoreKeys.contains (p, k)

/-- Standing OPERABLE lane-wide NON-LENT root owner permissions on `lid` (`W1-4`, `W1-15`).
    Requires:
    - `p.part.isNone` (lane-wide; part-scoped owner perms never count as lane owners)
    - `p.lentFrom.isNone` (root perm; lent perms never inflate owner counts or quorum)
    - `RightLattice.isOperableOwner` (`owner ∧ see ∧ write ∧ give`; prevents `ownerOnlyShell` lockout!) -/
def standingOwnerPerms {R : Type} [RightLattice R] (perms : List (PermRecord R)) (lid : LaneId) :
    List (PermRecord R) :=
  perms.filter (fun p =>
    p.lane == lid &&
    p.part.isNone &&
    p.lentFrom.isNone &&
    permStands perms p.permId &&
    RightLattice.isOperableOwner (effectiveRights perms p.permId))

def dedupPrincipals : List Principal → List Principal
  | []      => []
  | p :: ps =>
    let rest := dedupPrincipals ps
    if rest.contains p then rest else p :: rest

def standingOwners {R : Type} [RightLattice R] (perms : List (PermRecord R)) (lid : LaneId) :
    List Principal :=
  dedupPrincipals ((standingOwnerPerms perms lid).map (fun p => p.holder))

def isStandingOwner {R : Type} [RightLattice R] (perms : List (PermRecord R))
    (lid : LaneId) (who : Principal) : Bool :=
  (standingOwners perms lid).contains who

/-- Count distinct standing operable non-lent owners of `lid` who signed with valid core keys. -/
def verifiedOwnerSigners {V R P : Type} [RightLattice R] (s : Waist1State V R P)
    (lid : LaneId) (signers : List (Principal × Nat)) : List Principal :=
  dedupPrincipals <| (signers.filter (fun (p, k) =>
    isVerifiedCoreKey s p k && isStandingOwner s.perms lid p)).map Prod.fst

/-- Check Call 3 container-grain constraint: under `oneLanePerReaderSet`, every part is `0`. -/
def partAllowedForGrain (cfg : Waist1Config) (pid : PartId) : Bool :=
  match cfg.call3_containerGrain with
  | .oneLaneNamedParts   => true
  | .oneLanePerReaderSet => pid == 0

def optPartAllowedForGrain (cfg : Waist1Config) : Option PartId → Bool
  | none     => true
  | some pid => partAllowedForGrain cfg pid

/-- Does `who` hold standing `:see` on `(lid, pid)`? -/
def hasSeeOn {R : Type} [RightLattice R] (perms : List (PermRecord R))
    (lid : LaneId) (pid : PartId) (who : Principal) : Bool :=
  perms.any (fun p =>
    p.lane == lid &&
    p.holder == who &&
    partScopeContains p.part (some pid) &&
    permStands perms p.permId &&
    RightLattice.allowsSee (effectiveRights perms p.permId))

/-- Does permission `actPerm` stand for `who` on `(lid, pid)` and allow `write`? -/
def permAllowsWriteOn {R : Type} [RightLattice R] (perms : List (PermRecord R))
    (actPerm : PermId) (lid : LaneId) (pid : PartId) (who : Principal) : Bool :=
  match findPerm perms actPerm with
  | none => false
  | some p =>
    p.lane == lid &&
    p.holder == who &&
    partScopeContains p.part (some pid) &&
    permStands perms actPerm &&
    RightLattice.allowsWrite (effectiveRights perms actPerm)

/-- Does permission `actPerm` stand for `who` on `(lid, mpart)` and allow granting `req` to `holder`?
    Enforces part-scope containment (`partScopeContains p.part mpart`, closing `W1-1`)! -/
def permAllowsGrant {R : Type} [RightLattice R] (perms : List (PermRecord R))
    (actPerm : PermId) (lid : LaneId) (mpart : Option PartId)
    (who holder : Principal) (req : R) : Bool :=
  match findPerm perms actPerm with
  | none => false
  | some p =>
    let eff := effectiveRights perms actPerm
    p.lane == lid &&
    p.holder == who &&
    partScopeContains p.part mpart &&
    permStands perms actPerm &&
    (RightLattice.allowsGive eff ||
      (!holder.isHuman &&
       !RightLattice.allowsGive req &&
       !RightLattice.allowsOwner req &&
       (RightLattice.allowsSee eff || RightLattice.allowsWrite eff)))

def effectiveGovStepRoom (cfg : Waist1Config) (l : LaneMeta P) : Nat :=
  Nat.max l.customStepLimit cfg.reservedGovSteps

def effectiveGovByteRoom (cfg : Waist1Config) (l : LaneMeta P) : Nat :=
  Nat.max l.customByteLimit cfg.reservedGovBytes

def effectiveDomainStepRoom (cfg : Waist1Config) (l : LaneMeta P) : Nat :=
  Nat.min l.customStepLimit cfg.maxStepBudget

def effectiveDomainByteRoom (cfg : Waist1Config) (l : LaneMeta P) : Nat :=
  Nat.min l.customByteLimit cfg.maxByteBudget

def updateLane {P : Type} (lanes : List (LaneMeta P)) (lid : LaneId)
    (f : LaneMeta P → LaneMeta P) : List (LaneMeta P) :=
  lanes.map (fun l => if l.laneId == lid then f l else l)

def deactivatePerm {R : Type} (perms : List (PermRecord R)) (target : PermId) :
    List (PermRecord R) :=
  perms.map (fun p => if p.permId == target then { p with active := false } else p)

def lowerPermRights {R : Type} [RightLattice R] (perms : List (PermRecord R))
    (target : PermId) (newRights : R) : List (PermRecord R) :=
  perms.map (fun p =>
    if p.permId == target then { p with rights := RightLattice.meet p.rights newRights } else p)

def voucherLeaseValid (curTick : Nat) (vc : Voucher) : Bool :=
  match vc.leaseTick with
  | none    => true
  | some lt => decide (curTick ≤ lt)

-- ============================================================================
-- 5. Gate Request Types & Deterministic Gate Evaluation
-- ============================================================================

inductive ActRequest (V R P : Type) where
  | makeLane
      (lane : LaneId) (auth : AuthProof) (initialOwnerRight : R)
      (basePoint : P) (stepsUsed bytesUsed : Nat)
  | writeFact
      (lane : LaneId) (part : PartId) (auth : AuthProof) (actPerm : PermId)
      (entity key : Nat) (val : V) (origin : FactOrigin)
      (readsFrom : List (LaneId × PartId))
      (stripOnBasePromotion : Bool)
      (seedSlots : List (LaneId × Nat))
      (basePoint : P) (stepsUsed bytesUsed : Nat)
  | grantPerm
      (lane : LaneId) (part : Option PartId) (auth : AuthProof) (actPerm : PermId)
      (holder : Principal) (reqRights : R) (isLoan : Bool)
      (coSigners : List (Principal × Nat))
      (basePoint : P) (stepsUsed bytesUsed : Nat)
  | endPerm
      (lane : LaneId) (auth : AuthProof) (actPerm : Option PermId)
      (targetPerm : PermId) (coSigners : List (Principal × Nat))
      (basePoint : P) (stepsUsed bytesUsed : Nat)
  | lowerPerm
      (lane : LaneId) (auth : AuthProof) (actPerm : Option PermId)
      (targetPerm : PermId) (newRights : R) (coSigners : List (Principal × Nat))
      (basePoint : P) (stepsUsed bytesUsed : Nat)
  | closeLaneForGood
      (lane : LaneId) (auth : AuthProof) (coSigners : List (Principal × Nat))
      (basePoint : P) (stepsUsed bytesUsed : Nat)
  | setLaneLimits
      (lane : LaneId) (auth : AuthProof) (newSteps newBytes : Nat)
      (coSigners : List (Principal × Nat))
      (basePoint : P) (stepsUsed bytesUsed : Nat)
  | upgradeEdition
      (auth : AuthProof) (newEdition : Nat) (newRuleDigest : Nat)
      (coSigners : List (Principal × Nat))
      (basePoint : P) (stepsUsed bytesUsed : Nat)
  | authorizeRelease
      (lane : LaneId) (sourcePart targetPart : PartId)
      (auth : AuthProof) (actPerm : PermId)
      (basePoint : P) (stepsUsed bytesUsed : Nat)
  | issueVoucher
      (lane : LaneId) (part : PartId) (auth : AuthProof) (actPerm : PermId)
      (vc : Voucher) (basePoint : P) (stepsUsed bytesUsed : Nat)
  | spendVoucher
      (lane : LaneId) (part : PartId) (auth : AuthProof) (vc : Voucher)
      (basePoint : P) (stepsUsed bytesUsed : Nat)
  | reactiveAct
      (lane : LaneId) (part : PartId) (auth : AuthProof) (actPerm : PermId)
      (slot : MintedSlot) (childSplits : List (LaneId × Nat))
      (val : V) (basePoint : P) (stepsUsed bytesUsed : Nat)
  deriving DecidableEq, Repr

/-- Record a refused act (`S33`, `W1-6`): stamps the lane's CURRENT `laneLastBasePoint`
    and changes ZERO domain state (`lanes`, `facts`, `perms`, `releases`, vouchers, slots,
    `consumedWakeIds`, `currentSealedTick`, `currentEdition` ALL remain identical!). -/
def recordRefusal {V R P : Type} [CausalPoint P]
    (s : Waist1State V R P) (lane : LaneId) (part : PartId)
    (auth : AuthProof) (reason : RefusalReason)
    (steps bytes stepLim byteLim : Nat) (tag : ActionAuditTag) : Waist1State V R P :=
  let stampedBp := laneLastBasePoint s lane
  let entry : JudgedEntry V P :=
    { entryIdx   := s.ledger.length
      lane       := lane
      part       := part
      sender     := auth.claimedPrincipal
      auth       := auth
      verdict    := .refused reason
      ruleDigest := s.currentRuleDigest
      basePoint  := stampedBp
      stepsUsed  := Nat.min steps stepLim
      bytesUsed  := Nat.min bytes byteLim
      stepLimit  := stepLim
      byteLimit  := byteLim
      auditTag   := tag
      payload    := none }
  { s with ledger := s.ledger ++ [entry] }

/-- Deterministic single-step Waist-1 gate execution (`W1-1`–`W1-15` hardened). -/
def executeAct {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    (cfg : Waist1Config) (s : Waist1State V R P) (req : ActRequest V R P) : Waist1State V R P :=
  match req with
  | .upgradeEdition auth newEd newDig coSigners bp steps bytes =>
    let ownersBefore := standingOwners s.perms baseLaneId
    let verifiedSigners := verifiedOwnerSigners s baseLaneId coSigners
    let tag := ActionAuditTag.upgradeEdition s.currentEdition newEd ownersBefore.length verifiedSigners.length
    let stepLim := match findLane s baseLaneId with | some l => effectiveGovStepRoom cfg l | none => cfg.reservedGovSteps
    let byteLim := match findLane s baseLaneId with | some l => effectiveGovByteRoom cfg l | none => cfg.reservedGovBytes
    let refuse r := recordRefusal s baseLaneId 0 auth r steps bytes stepLim byteLim tag
    match auth with
    | .magicSystemClaim => refuse .forbiddenMagicSystem
    | _ =>
      if !isVerifiedAuth s auth then refuse .unauthenticatedSender
      else if !auth.isCoreKeySig then refuse .nonCoreKeyGovernance
      else
        match auth.claimedPrincipal with
        | none => refuse .unauthenticatedSender
        | some who =>
          if !isStandingOwner s.perms baseLaneId who then refuse .invalidStanding
          else
            match findLane s baseLaneId with
            | none => refuse .unknownLane
            | some l =>
              if l.isClosed then refuse .closedLane
              else if !CausalPoint.leDec l.lastBasePoint bp then refuse .basePointRollback
              else if steps > stepLim || bytes > byteLim then refuse .budgetExceeded
              else if newEd ≤ s.currentEdition then refuse .editionRollback
              else if ownersBefore.length ≥ 2 && cfg.call4_enforceS73 && verifiedSigners.length < 2 then
                refuse .s73UnilateralMultiOwnerAction
              else if ownersBefore.length ≥ 2 &&
                      !(cfg.call5_multiOwnerPolicy.satisfied verifiedSigners.length ownersBefore.length) then
                refuse .quorumNotMet
              else
                let entry : JudgedEntry V P :=
                  { entryIdx := s.ledger.length
                    lane := baseLaneId, part := 0, sender := some who, auth := auth,
                    verdict := .taken, ruleDigest := newDig, basePoint := bp,
                    stepsUsed := steps, bytesUsed := bytes, stepLimit := stepLim, byteLimit := byteLim,
                    auditTag := tag, payload := none }
                { s with
                  currentEdition    := newEd
                  currentRuleDigest := newDig
                  lanes             := updateLane s.lanes baseLaneId (fun lm => { lm with lastBasePoint := bp })
                  ledger            := s.ledger ++ [entry] }

  | .makeLane lid auth ownerRight bp steps bytes =>
    let stepLim := Nat.max cfg.reservedGovSteps cfg.maxStepBudget
    let byteLim := Nat.max cfg.reservedGovBytes cfg.maxByteBudget
    let refuse r := recordRefusal s lid 0 auth r steps bytes stepLim byteLim .makeLane
    match auth with
    | .magicSystemClaim => refuse .forbiddenMagicSystem
    | _ =>
      if !isVerifiedAuth s auth then refuse .unauthenticatedSender
      else if !auth.isCoreKeySig then refuse .nonCoreKeyGovernance
      else if steps > stepLim || bytes > byteLim then refuse .budgetExceeded
      else if (findLane s lid).isSome then refuse .laneAlreadyExists
      else if !RightLattice.isOperableOwner ownerRight then refuse .s72ZeroOwnersRemaining
      else
        match auth.claimedPrincipal with
        | none => refuse .unauthenticatedSender
        | some owner =>
          let newLane : LaneMeta P :=
            { laneId := lid, isBase := (lid == baseLaneId), isClosed := false,
              customStepLimit := cfg.maxStepBudget, customByteLimit := cfg.maxByteBudget,
              lastBasePoint := bp }
          let newPerm : PermRecord R :=
            { permId := s.nextPermId, lane := lid, part := none, holder := owner,
              rights := ownerRight, givenBy := owner, underPerm := none,
              lentFrom := none, active := true }
          let entry : JudgedEntry V P :=
            { entryIdx := s.ledger.length, lane := lid, part := 0, sender := some owner,
              auth := auth, verdict := .taken, ruleDigest := s.currentRuleDigest,
              basePoint := bp, stepsUsed := steps, bytesUsed := bytes,
              stepLimit := stepLim, byteLimit := byteLim, auditTag := .makeLane, payload := none }
          { s with
            lanes      := s.lanes ++ [newLane]
            perms      := s.perms ++ [newPerm]
            nextPermId := s.nextPermId + 1
            ledger     := s.ledger ++ [entry] }

  | .writeFact lid pid auth actPerm entity key val origin readsFrom stripProm seedSlots bp steps bytes =>
    let promotedToBase := (lid == baseLaneId)
    let peeksOtherLine := readsFrom.any (fun (rl, _) => rl != lid)
    let peeksHiddenSameLine :=
      match auth.claimedPrincipal with
      | some who => readsFrom.any (fun (rl, rp) => rl == lid && rp != pid && !hasSeeOn s.perms lid rp who)
      | none     => false
    let allHiddenReleased :=
      match auth.claimedPrincipal with
      | some who =>
        readsFrom.all (fun (rl, rp) =>
          !(rl == lid && rp != pid && !hasSeeOn s.perms lid rp who) ||
          hasAuthorizedRelease s.releases lid rp pid)
      | none => false
    let tag := ActionAuditTag.writeFact origin peeksOtherLine peeksHiddenSameLine allHiddenReleased promotedToBase
    let stepLim := match findLane s lid with | some l => effectiveDomainStepRoom cfg l | none => cfg.maxStepBudget
    let byteLim := match findLane s lid with | some l => effectiveDomainByteRoom cfg l | none => cfg.maxByteBudget
    let refuse r := recordRefusal s lid pid auth r steps bytes stepLim byteLim tag
    match auth with
    | .magicSystemClaim => refuse .forbiddenMagicSystem
    | _ =>
      if !isVerifiedAuth s auth then refuse .unauthenticatedSender
      else
        match auth.claimedPrincipal with
        | none => refuse .unauthenticatedSender
        | some who =>
          -- STANDING FIRST (`W1-10`): unauthorized outsiders ALWAYS get `.invalidStanding`!
          if !permAllowsWriteOn s.perms actPerm lid pid who then refuse .invalidStanding
          else
            match findLane s lid with
            | none => refuse .unknownLane
            | some l =>
              if l.isClosed then refuse .closedLane
              else if !partAllowedForGrain cfg pid then refuse .invalidPartForGrain
              else if !origin.isSealedBy s.operatorBoundaryKey then refuse .unsealedOutsideFact
              else if !CausalPoint.leDec l.lastBasePoint bp then refuse .basePointRollback
              else if steps > stepLim || bytes > byteLim then refuse .budgetExceeded
              else if peeksOtherLine || (peeksHiddenSameLine && !allHiddenReleased) then
                refuse .crossBoundaryPeekWithoutRelease
              else if (seedSlots.map Prod.snd).sum > cfg.defaultCascadeBudget then
                refuse .cascadeBudgetExceeded
              else
                let finalVal := if promotedToBase && stripProm then VoucherValue.stripVouchers val else val
                if promotedToBase && !(VoucherValue.vouchers finalVal).isEmpty then
                  refuse .voucherNotStrippedOnBasePromotion
                else
                  let newSlots := mintChildSlots s.ledger.length pid 0 0 seedSlots
                  let newFact : FactRecord V :=
                    { lane := lid, part := pid, entity := entity, key := key, val := finalVal, origin := origin }
                  let entry : JudgedEntry V P :=
                    { entryIdx := s.ledger.length, lane := lid, part := pid, sender := some who,
                      auth := auth, verdict := .taken, ruleDigest := s.currentRuleDigest,
                      basePoint := bp, stepsUsed := steps, bytesUsed := bytes,
                      stepLimit := stepLim, byteLimit := byteLim, auditTag := tag,
                      payload := some finalVal }
                  { s with
                    currentSealedTick   := origin.nextSealedTick s.currentSealedTick
                    lanes               := updateLane s.lanes lid (fun lm => { lm with lastBasePoint := bp })
                    facts               := s.facts ++ [newFact]
                    unredeemedSlots     := s.unredeemedSlots ++ newSlots
                    seededCascadeBudget := s.seededCascadeBudget + (seedSlots.map Prod.snd).sum
                    ledger              := s.ledger ++ [entry] }

  | .grantPerm lid mpart auth actPerm holder reqRights isLoan coSigners bp steps bytes =>
    let lentFrom := if isLoan then some actPerm else none
    let ownersBefore := standingOwners s.perms lid
    let verifiedSigners := verifiedOwnerSigners s lid coSigners
    let giverEff := effectiveRights s.perms actPerm
    let grantedRights := RightLattice.meet giverEff reqRights
    let isOwnerMint := RightLattice.allowsOwner grantedRights
    let tag := ActionAuditTag.grantPerm lentFrom isOwnerMint ownersBefore.length verifiedSigners.length
    let stepLim := match findLane s lid with | some l => effectiveGovStepRoom cfg l | none => cfg.reservedGovSteps
    let byteLim := match findLane s lid with | some l => effectiveGovByteRoom cfg l | none => cfg.reservedGovBytes
    let refuse r := recordRefusal s lid (mpart.getD 0) auth r steps bytes stepLim byteLim tag
    match auth with
    | .magicSystemClaim => refuse .forbiddenMagicSystem
    | _ =>
      if !isVerifiedAuth s auth then refuse .unauthenticatedSender
      else
        match auth.claimedPrincipal with
        | none => refuse .unauthenticatedSender
        | some who =>
          -- STANDING & PART-SCOPE CONTAINMENT FIRST (`W1-1`, `W1-10`)!
          if !permAllowsGrant s.perms actPerm lid mpart who holder reqRights then
            refuse .invalidStanding
          else
            match findLane s lid, findPerm s.perms actPerm with
            | none, _ => refuse .unknownLane
            | _, none => refuse .invalidStanding
            | some l, some pAct =>
              let mustBeLoan := pAct.lentFrom.isSome || !RightLattice.allowsGive giverEff
              if l.isClosed then refuse .closedLane
              else if !optPartAllowedForGrain cfg mpart then refuse .invalidPartForGrain
              else if !CausalPoint.leDec l.lastBasePoint bp then refuse .basePointRollback
              else if steps > stepLim || bytes > byteLim then refuse .budgetExceeded
              -- `W1-2` / `W1-3`: forbid loan laundering! Any sub-grant from a loan OR from
              -- a non-giver delegator MUST carry `isLoan = true` (`lentFrom = some actPerm`).
              else if mustBeLoan && !isLoan then refuse .a5LoanLaunderingForbidden
              -- `A5` / `A2-F2`: forbid minting `:owner` on a `:lent-from` permission!
              else if cfg.call4_forbidLentOwner && isLoan && isOwnerMint then
                refuse .a5LentOwnerForbidden
              -- `W1-4` / `W1-15`: minted owners must be lane-wide (`mpart = none`) and operable!
              else if isOwnerMint && (!mpart.isNone || !RightLattice.isOperableOwner grantedRights) then
                refuse .invalidStanding
              -- Core-key governance & multi-owner quorum on owner minting (`C-01`)!
              else if isOwnerMint && !auth.isCoreKeySig then
                refuse .nonCoreKeyGovernance
              else if isOwnerMint && ownersBefore.length ≥ 2 && cfg.call4_quorumOnOwnerMint &&
                      cfg.call4_enforceS73 && verifiedSigners.length < 2 then
                refuse .s73UnilateralMultiOwnerAction
              else if isOwnerMint && ownersBefore.length ≥ 2 && cfg.call4_quorumOnOwnerMint &&
                      !(cfg.call5_multiOwnerPolicy.satisfied verifiedSigners.length ownersBefore.length) then
                refuse .quorumNotMet
              else
                let newPerm : PermRecord R :=
                  { permId := s.nextPermId, lane := lid, part := mpart, holder := holder,
                    rights := grantedRights, givenBy := who, underPerm := some actPerm,
                    lentFrom := lentFrom, active := true }
                let entry : JudgedEntry V P :=
                  { entryIdx := s.ledger.length, lane := lid, part := mpart.getD 0,
                    sender := some who, auth := auth, verdict := .taken,
                    ruleDigest := s.currentRuleDigest, basePoint := bp,
                    stepsUsed := steps, bytesUsed := bytes,
                    stepLimit := stepLim, byteLimit := byteLim, auditTag := tag, payload := none }
                { s with
                  lanes      := updateLane s.lanes lid (fun lm => { lm with lastBasePoint := bp })
                  perms      := s.perms ++ [newPerm]
                  nextPermId := s.nextPermId + 1
                  ledger     := s.ledger ++ [entry] }

  | .endPerm lid auth mActPerm targetPerm coSigners bp steps bytes =>
    let ownersBefore := standingOwners s.perms lid
    let verifiedSigners := verifiedOwnerSigners s lid coSigners
    let targetRecOpt := findPerm s.perms targetPerm
    let isTargetOwner :=
      match targetRecOpt with
      | some tr =>
        tr.lane == lid && tr.part.isNone && tr.lentFrom.isNone && permStands s.perms targetPerm &&
        RightLattice.allowsOwner (effectiveRights s.perms targetPerm)
      | none => false
    let isSelfEnd :=
      match auth.claimedPrincipal, targetRecOpt with
      | some who, some tr => tr.holder == who
      | _, _ => false
    let isCoOwnerRemoval := isTargetOwner && !isSelfEnd
    let tag := ActionAuditTag.endPerm targetPerm mActPerm isCoOwnerRemoval
                 ownersBefore.length verifiedSigners.length
    let stepLim := match findLane s lid with | some l => effectiveGovStepRoom cfg l | none => cfg.reservedGovSteps
    let byteLim := match findLane s lid with | some l => effectiveGovByteRoom cfg l | none => cfg.reservedGovBytes
    let refuse r := recordRefusal s lid 0 auth r steps bytes stepLim byteLim tag
    match auth with
    | .magicSystemClaim => refuse .forbiddenMagicSystem
    | _ =>
      if !isVerifiedAuth s auth then refuse .unauthenticatedSender
      else
        match auth.claimedPrincipal, targetRecOpt with
        | none, _ => refuse .unauthenticatedSender
        | _, none => refuse .invalidStanding
        | some who, some tr =>
          let actPermExists :=
            match mActPerm with
            | none    => true
            | some ap => (findPerm s.perms ap).isSome
          let authorized :=
            tr.lane == lid && tr.active && actPermExists &&
            (if isSelfEnd then true
             else match mActPerm with
              | none => false
              | some ap =>
                match findPerm s.perms ap with
                | none => false
                | some apr =>
                  apr.lane == lid && apr.holder == who && permStands s.perms ap &&
                  ((tr.givenBy == who && !isTargetOwner) ||
                   isLentAncestor s.perms ap targetPerm ||
                   (RightLattice.isOperableOwner (effectiveRights s.perms ap) &&
                    apr.part.isNone &&
                    (!cfg.call4_forbidLentOwner || apr.lentFrom.isNone))))
          -- STANDING FIRST (`W1-4`, `W1-10`)!
          if !authorized then refuse .invalidStanding
          else
            match findLane s lid with
            | none => refuse .unknownLane
            | some l =>
              -- `W1-13`: closed lanes cannot mutate permissions!
              if l.isClosed then refuse .closedLane
              else if !CausalPoint.leDec l.lastBasePoint bp then refuse .basePointRollback
              else if steps > stepLim || bytes > byteLim then refuse .budgetExceeded
              else if cfg.call4_enforceA5 &&
                      (match mActPerm with
                       | some ap => isLentAncestor s.perms targetPerm ap
                       | none    => false) then
                refuse .a5UpwardLoanEnd
              else
                let nextPerms := deactivatePerm s.perms targetPerm
                let ownersAfter := standingOwners nextPerms lid
                if isTargetOwner && !auth.isCoreKeySig then
                  refuse .nonCoreKeyGovernance
                else if ownersAfter.isEmpty then
                  refuse .s72ZeroOwnersRemaining
                else if isCoOwnerRemoval && ownersBefore.length ≥ 2 &&
                        cfg.call4_enforceS73 && verifiedSigners.length < 2 then
                  refuse .s73UnilateralMultiOwnerAction
                else if isCoOwnerRemoval && ownersBefore.length ≥ 2 &&
                        !(cfg.call5_multiOwnerPolicy.satisfied verifiedSigners.length ownersBefore.length) then
                  refuse .quorumNotMet
                else
                  let entry : JudgedEntry V P :=
                    { entryIdx := s.ledger.length, lane := lid, part := 0, sender := some who,
                      auth := auth, verdict := .taken, ruleDigest := s.currentRuleDigest,
                      basePoint := bp, stepsUsed := steps, bytesUsed := bytes,
                      stepLimit := stepLim, byteLimit := byteLim, auditTag := tag, payload := none }
                  { s with
                    lanes  := updateLane s.lanes lid (fun lm => { lm with lastBasePoint := bp })
                    perms  := nextPerms
                    ledger := s.ledger ++ [entry] }

  | .lowerPerm lid auth mActPerm targetPerm newRights coSigners bp steps bytes =>
    let ownersBefore := standingOwners s.perms lid
    let verifiedSigners := verifiedOwnerSigners s lid coSigners
    let targetRecOpt := findPerm s.perms targetPerm
    let isTargetOwner :=
      match targetRecOpt with
      | some tr =>
        tr.lane == lid && tr.part.isNone && tr.lentFrom.isNone && permStands s.perms targetPerm &&
        RightLattice.allowsOwner (effectiveRights s.perms targetPerm)
      | none => false
    let isSelfLower :=
      match auth.claimedPrincipal, targetRecOpt with
      | some who, some tr => tr.holder == who
      | _, _ => false
    let isCoOwnerLowering := isTargetOwner && !isSelfLower
    let tag := ActionAuditTag.lowerPerm targetPerm mActPerm isCoOwnerLowering
                 ownersBefore.length verifiedSigners.length
    let stepLim := match findLane s lid with | some l => effectiveGovStepRoom cfg l | none => cfg.reservedGovSteps
    let byteLim := match findLane s lid with | some l => effectiveGovByteRoom cfg l | none => cfg.reservedGovBytes
    let refuse r := recordRefusal s lid 0 auth r steps bytes stepLim byteLim tag
    match auth with
    | .magicSystemClaim => refuse .forbiddenMagicSystem
    | _ =>
      if !isVerifiedAuth s auth then refuse .unauthenticatedSender
      else
        match auth.claimedPrincipal, targetRecOpt with
        | none, _ => refuse .unauthenticatedSender
        | _, none => refuse .invalidStanding
        | some who, some tr =>
          let actPermExists :=
            match mActPerm with
            | none    => true
            | some ap => (findPerm s.perms ap).isSome
          let authorized :=
            tr.lane == lid && tr.active && actPermExists &&
            (if isSelfLower then true
             else match mActPerm with
              | none => false
              | some ap =>
                match findPerm s.perms ap with
                | none => false
                | some apr =>
                  apr.lane == lid && apr.holder == who && permStands s.perms ap &&
                  ((tr.givenBy == who && !isTargetOwner) ||
                   isLentAncestor s.perms ap targetPerm ||
                   (RightLattice.isOperableOwner (effectiveRights s.perms ap) &&
                    apr.part.isNone &&
                    (!cfg.call4_forbidLentOwner || apr.lentFrom.isNone))))
          -- STANDING FIRST (`W1-4`, `W1-10`)!
          if !authorized then refuse .invalidStanding
          else
            match findLane s lid with
            | none => refuse .unknownLane
            | some l =>
              if l.isClosed then refuse .closedLane
              else if !CausalPoint.leDec l.lastBasePoint bp then refuse .basePointRollback
              else if steps > stepLim || bytes > byteLim then refuse .budgetExceeded
              else if cfg.call4_enforceA5 &&
                      (match mActPerm with
                       | some ap => isLentAncestor s.perms targetPerm ap
                       | none    => false) then
                refuse .a5UpwardLoanLower
              else
                let nextPerms := lowerPermRights s.perms targetPerm newRights
                let ownersAfter := standingOwners nextPerms lid
                if isTargetOwner && !auth.isCoreKeySig then
                  refuse .nonCoreKeyGovernance
                else if ownersAfter.isEmpty then
                  refuse .s72ZeroOwnersRemaining
                else if isCoOwnerLowering && ownersBefore.length ≥ 2 &&
                        cfg.call4_enforceS73 && verifiedSigners.length < 2 then
                  refuse .s73UnilateralMultiOwnerAction
                else if isCoOwnerLowering && ownersBefore.length ≥ 2 &&
                        !(cfg.call5_multiOwnerPolicy.satisfied verifiedSigners.length ownersBefore.length) then
                  refuse .quorumNotMet
                else
                  let entry : JudgedEntry V P :=
                    { entryIdx := s.ledger.length, lane := lid, part := 0, sender := some who,
                      auth := auth, verdict := .taken, ruleDigest := s.currentRuleDigest,
                      basePoint := bp, stepsUsed := steps, bytesUsed := bytes,
                      stepLimit := stepLim, byteLimit := byteLim, auditTag := tag, payload := none }
                  { s with
                    lanes  := updateLane s.lanes lid (fun lm => { lm with lastBasePoint := bp })
                    perms  := nextPerms
                    ledger := s.ledger ++ [entry] }

  | .closeLaneForGood lid auth coSigners bp steps bytes =>
    let ownersBefore := standingOwners s.perms lid
    let verifiedSigners := verifiedOwnerSigners s lid coSigners
    let tag := ActionAuditTag.closeLane ownersBefore.length verifiedSigners.length auth.isCoreKeySig
    let stepLim := match findLane s lid with | some l => effectiveGovStepRoom cfg l | none => cfg.reservedGovSteps
    let byteLim := match findLane s lid with | some l => effectiveGovByteRoom cfg l | none => cfg.reservedGovBytes
    let refuse r := recordRefusal s lid 0 auth r steps bytes stepLim byteLim tag
    match auth with
    | .magicSystemClaim => refuse .forbiddenMagicSystem
    | _ =>
      if !isVerifiedAuth s auth then refuse .unauthenticatedSender
      else if !auth.isCoreKeySig then refuse .nonCoreKeyGovernance
      else
        match auth.claimedPrincipal with
        | none => refuse .unauthenticatedSender
        | some who =>
          -- STANDING FIRST (`W1-10`)!
          if !isStandingOwner s.perms lid who then refuse .invalidStanding
          else
            match findLane s lid with
            | none => refuse .unknownLane
            | some l =>
              if l.isClosed then refuse .closedLane
              else if !CausalPoint.leDec l.lastBasePoint bp then refuse .basePointRollback
              else if steps > stepLim || bytes > byteLim then refuse .budgetExceeded
              else if l.isBase then refuse .s72CannotCloseBase
              else if ownersBefore.length ≥ 2 && cfg.call4_enforceS73 && verifiedSigners.length < 2 then
                refuse .s73UnilateralMultiOwnerAction
              else if ownersBefore.length ≥ 2 &&
                      !(cfg.call5_multiOwnerPolicy.satisfied verifiedSigners.length ownersBefore.length) then
                refuse .quorumNotMet
              else if ownersBefore.length == 1 && !cfg.call4_enforceS72 then
                refuse .s72ZeroOwnersRemaining
              else
                let entry : JudgedEntry V P :=
                  { entryIdx := s.ledger.length, lane := lid, part := 0, sender := some who,
                    auth := auth, verdict := .taken, ruleDigest := s.currentRuleDigest,
                    basePoint := bp, stepsUsed := steps, bytesUsed := bytes,
                    stepLimit := stepLim, byteLimit := byteLim, auditTag := tag, payload := none }
                { s with
                  lanes  := updateLane s.lanes lid (fun lm => { lm with isClosed := true, lastBasePoint := bp })
                  ledger := s.ledger ++ [entry] }

  | .setLaneLimits lid auth newSteps newBytes coSigners bp steps bytes =>
    let ownersBefore := standingOwners s.perms lid
    let verifiedSigners := verifiedOwnerSigners s lid coSigners
    let tag := ActionAuditTag.setLaneLimits ownersBefore.length verifiedSigners.length
    let stepLim := match findLane s lid with | some l => effectiveGovStepRoom cfg l | none => cfg.reservedGovSteps
    let byteLim := match findLane s lid with | some l => effectiveGovByteRoom cfg l | none => cfg.reservedGovBytes
    let refuse r := recordRefusal s lid 0 auth r steps bytes stepLim byteLim tag
    match auth with
    | .magicSystemClaim => refuse .forbiddenMagicSystem
    | _ =>
      if !isVerifiedAuth s auth then refuse .unauthenticatedSender
      else if !auth.isCoreKeySig then refuse .nonCoreKeyGovernance
      else
        match auth.claimedPrincipal with
        | none => refuse .unauthenticatedSender
        | some who =>
          -- STANDING FIRST (`W1-10`)!
          if !isStandingOwner s.perms lid who then refuse .invalidStanding
          else
            match findLane s lid with
            | none => refuse .unknownLane
            | some l =>
              if l.isClosed then refuse .closedLane
              else if !CausalPoint.leDec l.lastBasePoint bp then refuse .basePointRollback
              else if steps > stepLim || bytes > byteLim then refuse .budgetExceeded
              -- `W1-5`: non-zero domain limit floor + multi-owner quorum!
              else if newSteps < cfg.minDomainSteps || newBytes < cfg.minDomainBytes then
                refuse .invalidLaneLimitFloor
              else if ownersBefore.length ≥ 2 && cfg.call4_enforceS73 && verifiedSigners.length < 2 then
                refuse .s73UnilateralMultiOwnerAction
              else if ownersBefore.length ≥ 2 &&
                      !(cfg.call5_multiOwnerPolicy.satisfied verifiedSigners.length ownersBefore.length) then
                refuse .quorumNotMet
              else
                let entry : JudgedEntry V P :=
                  { entryIdx := s.ledger.length, lane := lid, part := 0, sender := some who,
                    auth := auth, verdict := .taken, ruleDigest := s.currentRuleDigest,
                    basePoint := bp, stepsUsed := steps, bytesUsed := bytes,
                    stepLimit := stepLim, byteLimit := byteLim, auditTag := tag, payload := none }
                { s with
                  lanes  := updateLane s.lanes lid (fun lm =>
                    { lm with customStepLimit := newSteps, customByteLimit := newBytes, lastBasePoint := bp })
                  ledger := s.ledger ++ [entry] }

  | .authorizeRelease lid srcPart dstPart auth actPerm bp steps bytes =>
    let tag := ActionAuditTag.authorizeRelease srcPart dstPart
    let stepLim := match findLane s lid with | some l => effectiveGovStepRoom cfg l | none => cfg.reservedGovSteps
    let byteLim := match findLane s lid with | some l => effectiveGovByteRoom cfg l | none => cfg.reservedGovBytes
    let refuse r := recordRefusal s lid dstPart auth r steps bytes stepLim byteLim tag
    match auth with
    | .magicSystemClaim => refuse .forbiddenMagicSystem
    | _ =>
      if !isVerifiedAuth s auth then refuse .unauthenticatedSender
      else if !auth.isCoreKeySig then refuse .nonCoreKeyGovernance
      else
        match auth.claimedPrincipal with
        | none => refuse .unauthenticatedSender
        | some who =>
          -- Human-only release authorization (`W1-9`) + standing on BOTH source & target parts!
          if !who.isHuman || !hasSeeOn s.perms lid srcPart who || !permAllowsWriteOn s.perms actPerm lid dstPart who then
            refuse .invalidStanding
          else
            match findLane s lid with
            | none => refuse .unknownLane
            | some l =>
              if l.isClosed then refuse .closedLane
              else if !partAllowedForGrain cfg srcPart || !partAllowedForGrain cfg dstPart then
                refuse .invalidPartForGrain
              else if !CausalPoint.leDec l.lastBasePoint bp then refuse .basePointRollback
              else if steps > stepLim || bytes > byteLim then refuse .budgetExceeded
              else
                let relRec : ReleaseRecord :=
                  { lane := lid, sourcePart := srcPart, targetPart := dstPart, authorizedBy := who }
                let entry : JudgedEntry V P :=
                  { entryIdx := s.ledger.length, lane := lid, part := dstPart, sender := some who,
                    auth := auth, verdict := .taken, ruleDigest := s.currentRuleDigest,
                    basePoint := bp, stepsUsed := steps, bytesUsed := bytes,
                    stepLimit := stepLim, byteLimit := byteLim, auditTag := tag, payload := none }
                { s with
                  lanes    := updateLane s.lanes lid (fun lm => { lm with lastBasePoint := bp })
                  releases := s.releases ++ [relRec]
                  ledger   := s.ledger ++ [entry] }

  | .issueVoucher lid pid auth actPerm vc bp steps bytes =>
    let tag := ActionAuditTag.issueVoucher vc
    let stepLim := match findLane s lid with | some l => effectiveDomainStepRoom cfg l | none => cfg.maxStepBudget
    let byteLim := match findLane s lid with | some l => effectiveDomainByteRoom cfg l | none => cfg.maxByteBudget
    let refuse r := recordRefusal s lid pid auth r steps bytes stepLim byteLim tag
    match auth with
    | .magicSystemClaim => refuse .forbiddenMagicSystem
    | _ =>
      if !isVerifiedAuth s auth then refuse .unauthenticatedSender
      else
        match auth.claimedPrincipal with
        | none => refuse .unauthenticatedSender
        | some who =>
          -- STANDING FIRST (`W1-8`, `W1-10`): only a standing writer on `(lid, pid)` can issue vouchers!
          if !permAllowsWriteOn s.perms actPerm lid pid who then refuse .invalidStanding
          else
            match findLane s lid with
            | none => refuse .unknownLane
            | some l =>
              if l.isClosed then refuse .closedLane
              else if !partAllowedForGrain cfg pid then refuse .invalidPartForGrain
              else if !CausalPoint.leDec l.lastBasePoint bp then refuse .basePointRollback
              else if steps > stepLim || bytes > byteLim then refuse .budgetExceeded
              else if vc.targetLane != lid || vc.targetPart != pid || !voucherLeaseValid s.currentSealedTick vc then
                refuse .voucherInvalidOrSpent
              else
                let entry : JudgedEntry V P :=
                  { entryIdx := s.ledger.length, lane := lid, part := pid, sender := some who,
                    auth := auth, verdict := .taken, ruleDigest := s.currentRuleDigest,
                    basePoint := bp, stepsUsed := steps, bytesUsed := bytes,
                    stepLimit := stepLim, byteLimit := byteLim, auditTag := tag, payload := none }
                { s with
                  lanes          := updateLane s.lanes lid (fun lm => { lm with lastBasePoint := bp })
                  issuedVouchers := s.issuedVouchers ++ [vc]
                  ledger         := s.ledger ++ [entry] }

  | .spendVoucher lid pid auth vc bp steps bytes =>
    let tag := ActionAuditTag.spendVoucher vc s.currentSealedTick
    let stepLim := match findLane s lid with | some l => effectiveDomainStepRoom cfg l | none => cfg.maxStepBudget
    let byteLim := match findLane s lid with | some l => effectiveDomainByteRoom cfg l | none => cfg.maxByteBudget
    let refuse r := recordRefusal s lid pid auth r steps bytes stepLim byteLim tag
    match auth with
    | .magicSystemClaim => refuse .forbiddenMagicSystem
    | _ =>
      if !isVerifiedAuth s auth then refuse .unauthenticatedSender
      else
        match auth.claimedPrincipal with
        | none => refuse .unauthenticatedSender
        | some who =>
          -- ISSUED VOUCHER CHECK FIRST (`W1-8`, `W1-10`): unissued/forged/wrong-target vouchers
          -- ALWAYS return `.voucherInvalidOrSpent` before checking any lane-private metadata!
          if !s.issuedVouchers.contains vc || vc.targetLane != lid || vc.targetPart != pid then
            refuse .voucherInvalidOrSpent
          else
            match findLane s lid with
            | none => refuse .unknownLane
            | some l =>
              if l.isClosed then refuse .closedLane
              else if !partAllowedForGrain cfg pid then refuse .invalidPartForGrain
              else if !CausalPoint.leDec l.lastBasePoint bp then refuse .basePointRollback
              else if steps > stepLim || bytes > byteLim then refuse .budgetExceeded
              else if !voucherLeaseValid s.currentSealedTick vc then refuse .voucherInvalidOrSpent
              else if vc.singleUse && s.spentVouchers.contains (lid, vc.voucherId) then
                refuse .voucherInvalidOrSpent
              else
                let entry : JudgedEntry V P :=
                  { entryIdx := s.ledger.length, lane := lid, part := pid, sender := some who,
                    auth := auth, verdict := .taken, ruleDigest := s.currentRuleDigest,
                    basePoint := bp, stepsUsed := steps, bytesUsed := bytes,
                    stepLimit := stepLim, byteLimit := byteLim, auditTag := tag, payload := none }
                { s with
                  lanes         := updateLane s.lanes lid (fun lm => { lm with lastBasePoint := bp })
                  spentVouchers := if vc.singleUse then s.spentVouchers ++ [(lid, vc.voucherId)] else s.spentVouchers
                  ledger        := s.ledger ++ [entry] }

  | .reactiveAct lid pid auth actPerm slot childSplits val bp steps bytes =>
    let wakeKey : LaneId × Nat × Nat := (lid, slot.wakingActId, slot.slotIdx)
    let isTainted := (slot.wakingPart != pid)
    let hasRelease := hasAuthorizedRelease s.releases lid slot.wakingPart pid
    let childBudgets := childSplits.map Prod.snd
    let tag := ActionAuditTag.reactiveAct wakeKey isTainted hasRelease slot.allocBudget childBudgets
    let stepLim := match findLane s lid with | some l => effectiveDomainStepRoom cfg l | none => cfg.maxStepBudget
    let byteLim := match findLane s lid with | some l => effectiveDomainByteRoom cfg l | none => cfg.maxByteBudget
    let refuse r := recordRefusal s lid pid auth r steps bytes stepLim byteLim tag
    match auth with
    | .magicSystemClaim => refuse .forbiddenMagicSystem
    | _ =>
      if !isVerifiedAuth s auth then refuse .unauthenticatedSender
      else
        match auth.claimedPrincipal with
        | none => refuse .unauthenticatedSender
        | some who =>
          -- STANDING FIRST (`W1-10`)!
          if !permAllowsWriteOn s.perms actPerm lid pid who then refuse .invalidStanding
          else
            match findLane s lid with
            | none => refuse .unknownLane
            | some l =>
              if l.isClosed then refuse .closedLane
              else if !partAllowedForGrain cfg pid then refuse .invalidPartForGrain
              else if !CausalPoint.leDec l.lastBasePoint bp then refuse .basePointRollback
              else if steps > stepLim || bytes > byteLim then refuse .budgetExceeded
              -- Per-lane single-fire wakeup consumption (`W1-10`):
              else if s.consumedWakeIds.contains wakeKey then refuse .duplicateWakeup
              -- Atomic `MintedSlot` budget & depth conservation (`W1-9`, `C-06`):
              else if !s.unredeemedSlots.contains slot || slot.targetLane != lid then
                refuse .cascadeBudgetExceeded
              else if slot.allocBudget == 0 || childBudgets.sum > slot.allocBudget - 1 then
                refuse .cascadeBudgetExceeded
              else if !(match cfg.maxCascadeDepth with | none => true | some d => decide (slot.depth < d)) then
                refuse .cascadeBudgetExceeded
              -- State-derived wakeup taint (`W1-9`): humans NEVER tainted; automated reactions need `s.releases`!
              else if !who.isHuman && isTainted && !hasRelease then
                refuse .taintedAutomatedLeak
              -- Voucher-free `:base` enforcement across ALL write paths (`W1-7`)!
              else if lid == baseLaneId && !(VoucherValue.vouchers val).isEmpty then
                refuse .voucherNotStrippedOnBasePromotion
              else
                let newSlots := mintChildSlots s.ledger.length pid (slot.depth + 1) 0 childSplits
                let newFact : FactRecord V :=
                  { lane := lid, part := pid, entity := slot.wakingActId, key := slot.slotIdx,
                    val := val, origin := .internal }
                let entry : JudgedEntry V P :=
                  { entryIdx := s.ledger.length, lane := lid, part := pid, sender := some who,
                    auth := auth, verdict := .taken, ruleDigest := s.currentRuleDigest,
                    basePoint := bp, stepsUsed := steps, bytesUsed := bytes,
                    stepLimit := stepLim, byteLimit := byteLim, auditTag := tag,
                    payload := some val }
                { s with
                  lanes              := updateLane s.lanes lid (fun lm => { lm with lastBasePoint := bp })
                  facts              := s.facts ++ [newFact]
                  unredeemedSlots    := removeFirstSlot slot s.unredeemedSlots ++ newSlots
                  consumedWakeIds    := s.consumedWakeIds ++ [wakeKey]
                  reactiveTurnsFired := s.reactiveTurnsFired + 1
                  ledger             := s.ledger ++ [entry] }

-- ============================================================================
-- 6. Multi-Step Transition Relation (`Step` and `Reachable`)
-- ============================================================================

inductive Step {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    (cfg : Waist1Config) : Waist1State V R P → ActRequest V R P → Waist1State V R P → Prop where
  | exec (s : Waist1State V R P) (req : ActRequest V R P) :
      Step cfg s req (executeAct cfg s req)

inductive Reachable {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    (cfg : Waist1Config) : Waist1State V R P → Waist1State V R P → Prop where
  | refl (s : Waist1State V R P) :
      Reachable cfg s s
  | step {s₁ s₂ s₃ : Waist1State V R P} {req : ActRequest V R P} :
      Reachable cfg s₁ s₂ →
      Step cfg s₂ req s₃ →
      Reachable cfg s₁ s₃

def runTrace {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    (cfg : Waist1Config) (s : Waist1State V R P) : List (ActRequest V R P) → Waist1State V R P
  | []      => s
  | r :: rs => runTrace cfg (executeAct cfg s r) rs

theorem runTrace_reachable {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    (cfg : Waist1Config) : ∀ (reqs : List (ActRequest V R P)) (s : Waist1State V R P),
      Reachable cfg s (runTrace cfg s reqs) := by
  intro reqs
  induction reqs with
  | nil => intro s; exact .refl s
  | cons r rs ih =>
    intro s
    have h1 : Reachable cfg s (executeAct cfg s r) := .step (.refl s) (.exec s r)
    have htrans : ∀ {a b c : Waist1State V R P},
        Reachable cfg a b → Reachable cfg b c → Reachable cfg a c := by
      intro a b c hab hbc
      induction hbc with
      | refl => exact hab
      | step _ hst ih' => exact .step ih' hst
    exact htrans h1 (ih (executeAct cfg s r))

/-- Initial genesis state with `:base` lane owned by an initial accountable human steward
    (NO `:system` principal!), a non-zero `operatorBoundaryKey`, and a valid genesis core key. -/
def genesisState {V R P : Type} [RightLattice R] [CausalPoint P]
    (cfg : Waist1Config) (baseSteward : Principal) (stewardKeyId : Nat)
    (ownerRight : R) (opBoundaryKey : Nat)
    (extraCoreKeys : List (Principal × Nat) := [])
    (extraSessions : List (Principal × Nat) := []) : Waist1State V R P :=
  { operatorBoundaryKey := opBoundaryKey
    currentEdition      := 1
    currentRuleDigest   := 1001
    currentSealedTick   := 0
    validCoreKeys       := (baseSteward, stewardKeyId) :: extraCoreKeys
    activeSessions      := extraSessions
    lanes               := [{ laneId          := baseLaneId
                              isBase          := true
                              isClosed        := false
                              customStepLimit := cfg.maxStepBudget
                              customByteLimit := cfg.maxByteBudget
                              lastBasePoint   := CausalPoint.origin }]
    perms               := [{ permId    := 0
                              lane      := baseLaneId
                              part      := none
                              holder    := baseSteward
                              rights    := ownerRight
                              givenBy   := baseSteward
                              underPerm := none
                              lentFrom  := none
                              active    := true }]
    nextPermId          := 1
    facts               := []
    releases            := []
    issuedVouchers      := []
    spentVouchers       := []
    unredeemedSlots     := []
    consumedWakeIds     := []
    reactiveTurnsFired  := 0
    seededCascadeBudget := 0
    ledger              := [] }

end Waist1
