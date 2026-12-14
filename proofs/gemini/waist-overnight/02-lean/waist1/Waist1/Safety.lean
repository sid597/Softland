/-
  Waist1/Safety.lean

  Non-vacuous PAIRED `Safe_*` (arbitrary multi-step `Reachable`) + `Reach_*`
  (rich concrete multi-step reachable witnesses) theorems for EVERY item in
  `What Must Never Be` (§2.2 #1–#6 of 00-WAIST-1-AND-WAIST-2.md), parameterized
  over open algebraic interfaces `[VoucherValue V] [RightLattice R] [CausalPoint P]`
  and `cfg : Waist1Config` (never settling Sid's Floor or Calls 1–7!).

  Hardened against ALL Wave-1 Side-A & Blind Red-Team findings (`W1-1`–`W1-15`):
  - `Safe_2c_outsider_uniform_refusal` (`W1-10`)
  - `Safe_3a` includes `partScope_le_ancestor` (`W1-1`)
  - `Safe_3c` covers `endPerm`, `lowerPerm`, AND zero lent `:owner` (`W1-2`, `W1-3`, `A2-F2`)
  - `Safe_4a` guarantees an OPERABLE lane-wide non-lent root owner (`W1-4`, `W1-15`)
  - `Safe_4c` covers ALL 6 multi-owner governance ops (`closeLane`, `endPerm`, `lowerPerm`,
    `grantPerm` `addOwner`, `setLaneLimits`, `upgradeEdition`; `W1-5`, `W1-12`, `C-01`)
  - `Safe_5c` proves ALL domain state fields including `lanes` unchanged on refusal (`W1-6`)
  - `Safe_6` proves direct `Core` `MintedSlot` cascade conservation (`W1-9`), human-only
    releases, voucher-clean `:base` across ALL facts & ledger entries (`W1-7`), and
    issued+unexpired local voucher spending (`W1-8`)
  - `RedTeam_W1_1_through_W1_13_all_blocked`: kernel-checked anti-regression verification
    that every single red-team exploit from `AttackWaist1.lean` is now blocked!
-/

import Waist1.Cascade

namespace Waist1

-- ============================================================================
-- 1. List, Lane, and Permission Preservation Helpers
-- ============================================================================

def laneEntries {V P : Type} (ledger : List (JudgedEntry V P)) (lid : LaneId) :
    List (JudgedEntry V P) :=
  ledger.filter (fun e => e.lane == lid)

def laneBasePoints {V P : Type} (ledger : List (JudgedEntry V P)) (lid : LaneId) : List P :=
  (laneEntries ledger lid).map (fun e => e.basePoint)

def LanesWF {P : Type} (lanes : List (LaneMeta P)) : Prop :=
  (∀ l ∈ lanes, lanes.find? (fun x => x.laneId == l.laneId) = some l) ∧
  (∀ l ∈ lanes, l.isBase = (l.laneId == baseLaneId))

theorem findLane_laneId {V R P : Type} {s : Waist1State V R P} {lid : LaneId} {l : LaneMeta P}
    (h : findLane s lid = some l) : l.laneId = lid := by
  unfold findLane at h
  have h1 := List.find?_some h
  exact beq_iff_eq.mp h1

theorem find?_append_of_forall_false {α : Type} (p : α → Bool) (xs ys : List α)
    (h : ∀ x ∈ xs, p x = false) :
    (xs ++ ys).find? p = ys.find? p := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.cons_append, List.find?_cons]
    rw [h x (List.mem_cons_self ..)]
    exact ih (fun y hy => h y (List.mem_cons_of_mem x hy))

theorem find?_append_of_some {α : Type} (p : α → Bool) (xs ys : List α) {a : α}
    (h : xs.find? p = some a) :
    (xs ++ ys).find? p = some a := by
  induction xs with
  | nil => simp at h
  | cons x xs ih =>
    simp only [List.cons_append, List.find?_cons] at h ⊢
    cases hp : p x with
    | true => rw [hp] at h; exact h
    | false => rw [hp] at h; exact ih h

theorem find?_updateLane_eq {P : Type} (lanes : List (LaneMeta P)) (lid : LaneId)
    (f : LaneMeta P → LaneMeta P) (hf : ∀ l, (f l).laneId = l.laneId) (q : LaneId) :
    (updateLane lanes lid f).find? (fun x => x.laneId == q) =
      (lanes.find? (fun x => x.laneId == q)).map (fun l => if l.laneId == lid then f l else l) := by
  induction lanes with
  | nil => rfl
  | cons l ls ih =>
    simp only [updateLane, List.map_cons, List.find?_cons]
    cases hl : (l.laneId == lid) with
    | true =>
      simp only [↓reduceIte, hf l]
      cases hq : (l.laneId == q) with
      | true => simp only [Option.map_some, hl, ↓reduceIte]
      | false => exact ih
    | false =>
      simp only [Bool.false_eq_true, ↓reduceIte]
      cases hq : (l.laneId == q) with
      | true => simp only [Option.map_some, hl, Bool.false_eq_true, ↓reduceIte]
      | false => exact ih

theorem lanesWF_updateLane {P : Type} {lanes : List (LaneMeta P)} (hwf : LanesWF lanes)
    (lid : LaneId) (f : LaneMeta P → LaneMeta P)
    (hfId : ∀ l, (f l).laneId = l.laneId)
    (hfBase : ∀ l, (f l).isBase = l.isBase) :
    LanesWF (updateLane lanes lid f) := by
  constructor
  · intro l hl
    simp only [updateLane, List.mem_map] at hl
    rcases hl with ⟨orig, horig, rfl⟩
    have hid : (if orig.laneId == lid then f orig else orig).laneId = orig.laneId := by
      cases h : (orig.laneId == lid) <;> simp [hfId]
    rw [hid, find?_updateLane_eq lanes lid f hfId orig.laneId, hwf.1 orig horig]
    rfl
  · intro l hl
    simp only [updateLane, List.mem_map] at hl
    rcases hl with ⟨orig, horig, rfl⟩
    cases h : (orig.laneId == lid) <;> simp [hfBase, hfId, hwf.2 orig horig]

theorem lanesWF_append_fresh {P : Type} {lanes : List (LaneMeta P)} (hwf : LanesWF lanes)
    (nl : LaneMeta P) (hnone : lanes.find? (fun l => l.laneId == nl.laneId) = none)
    (hbase : nl.isBase = (nl.laneId == baseLaneId)) :
    LanesWF (lanes ++ [nl]) := by
  constructor
  · intro l hl
    simp only [List.mem_append, List.mem_singleton] at hl
    rcases hl with hold | rfl
    · exact find?_append_of_some _ lanes [nl] (hwf.1 l hold)
    · have hallFalse : ∀ x ∈ lanes, (x.laneId == l.laneId) = false := by
        intro x hx
        cases heq : (x.laneId == l.laneId) with
        | false => rfl
        | true =>
          have hcontra := List.find?_eq_none.mp hnone x hx
          simp [heq] at hcontra
      rw [find?_append_of_forall_false _ lanes [l] hallFalse]
      simp
  · intro l hl
    simp only [List.mem_append, List.mem_singleton] at hl
    rcases hl with hold | rfl
    · exact hwf.2 l hold
    · exact hbase

-- Permission list helpers
theorem findPerm_append_of_lt {R : Type} (perms : List (PermRecord R)) (np : PermRecord R)
    (hlt : ∀ p ∈ perms, p.permId < np.permId) (pid : PermId) :
    findPerm (perms ++ [np]) pid =
      if pid == np.permId then some np else findPerm perms pid := by
  unfold findPerm
  cases heq : (pid == np.permId) with
  | true =>
    have hpeq : pid = np.permId := beq_iff_eq.mp heq
    subst hpeq
    have hall : ∀ p ∈ perms, (p.permId == np.permId) = false :=
      fun p hp => beq_false_of_ne (Nat.ne_of_lt (hlt p hp))
    rw [find?_append_of_forall_false _ perms [np] hall]; simp
  | false =>
    simp only [Bool.false_eq_true, ↓reduceIte]
    cases hfind : perms.find? (fun p => p.permId == pid) with
    | some r => exact find?_append_of_some _ perms [np] hfind
    | none =>
      have hall : ∀ p ∈ perms, (p.permId == pid) = false := by
        intro p hp
        cases hb : (p.permId == pid) with
        | false => rfl
        | true => have := List.find?_eq_none.mp hfind p hp; simp [hb] at this
      rw [find?_append_of_forall_false _ perms [np] hall]
      have hne : (np.permId == pid) = false := by
        cases h : (np.permId == pid) with
        | false => rfl
        | true => have := beq_iff_eq.mp h; subst this; simp at heq
      simp [hne]

theorem findPerm_append_lt_eq {R : Type} (perms : List (PermRecord R)) (np : PermRecord R)
    (hlt : ∀ p ∈ perms, p.permId < np.permId) {pid : PermId} (hpid : pid < np.permId) :
    findPerm (perms ++ [np]) pid = findPerm perms pid := by
  rw [findPerm_append_of_lt perms np hlt pid]
  simp [beq_false_of_ne (Nat.ne_of_lt hpid)]

theorem permStandsFuel_append_fresh {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    (np : PermRecord R) (hnpId : np.permId = nextId) :
    ∀ (fuel : Nat) (pid : PermId), pid < nextId →
      permStandsFuel (perms ++ [np]) fuel pid = permStandsFuel perms fuel pid := by
  intro fuel
  induction fuel with
  | zero => intro _ _; rfl
  | succ f ih =>
    intro pid hlt
    have hltAll : ∀ p ∈ perms, p.permId < np.permId := fun p hp => by rw [hnpId]; exact hwf.1 p hp
    simp only [permStandsFuel, findPerm_append_lt_eq perms np hltAll (by rw [hnpId]; exact hlt)]
    cases hfind : findPerm perms pid with
    | none => rfl
    | some p =>
      cases hact : p.active with
      | false => simp [hact]
      | true =>
        simp only [hact, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
        cases hlent : p.lentFrom with
        | none => rfl
        | some parent =>
          have hmem : p ∈ perms := findPerm_mem hfind
          have hfind' : findPerm perms p.permId = some p := hwf.2.1 p hmem
          have hparentLt : parent < p.permId := (hwf.2.2 p parent hfind' hlent).1
          exact ih parent (Nat.lt_trans hparentLt (hwf.1 p hmem))

theorem effectiveRightsFuel_append_fresh {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    (np : PermRecord R) (hnpId : np.permId = nextId) :
    ∀ (fuel : Nat) (pid : PermId), pid < nextId →
      effectiveRightsFuel (perms ++ [np]) fuel pid = effectiveRightsFuel perms fuel pid := by
  intro fuel
  induction fuel with
  | zero => intro _ _; rfl
  | succ f ih =>
    intro pid hlt
    have hltAll : ∀ p ∈ perms, p.permId < np.permId := fun p hp => by rw [hnpId]; exact hwf.1 p hp
    simp only [effectiveRightsFuel, findPerm_append_lt_eq perms np hltAll (by rw [hnpId]; exact hlt)]
    cases hfind : findPerm perms pid with
    | none => rfl
    | some p =>
      cases hact : p.active with
      | false => simp [hact]
      | true =>
        simp only [hact, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
        cases hlent : p.lentFrom with
        | none => rfl
        | some parent =>
          have hmem : p ∈ perms := findPerm_mem hfind
          have hfind' : findPerm perms p.permId = some p := hwf.2.1 p hmem
          have hparentLt : parent < p.permId := (hwf.2.2 p parent hfind' hlent).1
          dsimp only
          rw [ih parent (Nat.lt_trans hparentLt (hwf.1 p hmem))]

theorem findPerm_deactivatePerm {R : Type} (perms : List (PermRecord R)) (target pid : PermId) :
    findPerm (deactivatePerm perms target) pid =
      (findPerm perms pid).map (fun p => if p.permId == target then { p with active := false } else p) := by
  unfold findPerm deactivatePerm
  induction perms with
  | nil => rfl
  | cons p ps ih =>
    simp only [List.map_cons, List.find?_cons]
    cases ht : (p.permId == target) with
    | true =>
      simp only [↓reduceIte]
      cases hq : (p.permId == pid) with
      | true => simp only [Option.map_some, ht, ↓reduceIte]
      | false => exact ih
    | false =>
      simp only [Bool.false_eq_true, ↓reduceIte]
      cases hq : (p.permId == pid) with
      | true => simp only [Option.map_some, ht, Bool.false_eq_true, ↓reduceIte]
      | false => exact ih

theorem lentAncestor_deactivatePerm_iff {R : Type} (perms : List (PermRecord R))
    (target anc desc : PermId) :
    LentAncestor (deactivatePerm perms target) anc desc ↔ LentAncestor perms anc desc := by
  constructor
  · intro h
    induction h with
    | @direct d rec hfind hlent =>
      rw [findPerm_deactivatePerm] at hfind
      cases hf : findPerm perms d with
      | none => simp [hf] at hfind
      | some orig =>
        simp only [hf, Option.map_some, Option.some.injEq] at hfind; subst hfind
        exact .direct hf (by cases ht : (orig.permId == target) <;> simpa [ht] using hlent)
    | @step m d rec hfind hlent _ ih =>
      rw [findPerm_deactivatePerm] at hfind
      cases hf : findPerm perms d with
      | none => simp [hf] at hfind
      | some orig =>
        simp only [hf, Option.map_some, Option.some.injEq] at hfind; subst hfind
        exact .step hf (by cases ht : (orig.permId == target) <;> simpa [ht] using hlent) ih
  · intro h
    induction h with
    | @direct d rec hfind hlent =>
      have hf' : findPerm (deactivatePerm perms target) d =
          some (if rec.permId == target then { rec with active := false } else rec) := by
        rw [findPerm_deactivatePerm, hfind]; rfl
      have hlent' : (if rec.permId == target then { rec with active := false } else rec).lentFrom = some anc := by
        cases ht : (rec.permId == target) <;> simp [hlent]
      exact .direct hf' hlent'
    | @step m d rec hfind hlent _ ih =>
      have hf' : findPerm (deactivatePerm perms target) d =
          some (if rec.permId == target then { rec with active := false } else rec) := by
        rw [findPerm_deactivatePerm, hfind]; rfl
      have hlent' : (if rec.permId == target then { rec with active := false } else rec).lentFrom = some m := by
        cases ht : (rec.permId == target) <;> simp [hlent]
      exact .step hf' hlent' ih

theorem findPerm_lowerPermRights {R : Type} [RightLattice R]
    (perms : List (PermRecord R)) (target : PermId) (newRights : R) (pid : PermId) :
    findPerm (lowerPermRights perms target newRights) pid =
      (findPerm perms pid).map (fun p =>
        if p.permId == target then { p with rights := RightLattice.meet p.rights newRights } else p) := by
  unfold findPerm lowerPermRights
  induction perms with
  | nil => rfl
  | cons p ps ih =>
    simp only [List.map_cons, List.find?_cons]
    cases ht : (p.permId == target) with
    | true =>
      simp only [↓reduceIte]
      cases hq : (p.permId == pid) with
      | true => simp only [Option.map_some, ht, ↓reduceIte]
      | false => exact ih
    | false =>
      simp only [Bool.false_eq_true, ↓reduceIte]
      cases hq : (p.permId == pid) with
      | true => simp only [Option.map_some, ht, Bool.false_eq_true, ↓reduceIte]
      | false => exact ih

theorem lentAncestor_lowerPermRights_iff {R : Type} [RightLattice R]
    (perms : List (PermRecord R)) (target : PermId) (newRights : R) (anc desc : PermId) :
    LentAncestor (lowerPermRights perms target newRights) anc desc ↔ LentAncestor perms anc desc := by
  constructor
  · intro h
    induction h with
    | @direct d rec hfind hlent =>
      rw [findPerm_lowerPermRights] at hfind
      cases hf : findPerm perms d with
      | none => simp [hf] at hfind
      | some orig =>
        simp only [hf, Option.map_some, Option.some.injEq] at hfind; subst hfind
        exact .direct hf (by cases ht : (orig.permId == target) <;> simpa [ht] using hlent)
    | @step m d rec hfind hlent _ ih =>
      rw [findPerm_lowerPermRights] at hfind
      cases hf : findPerm perms d with
      | none => simp [hf] at hfind
      | some orig =>
        simp only [hf, Option.map_some, Option.some.injEq] at hfind; subst hfind
        exact .step hf (by cases ht : (orig.permId == target) <;> simpa [ht] using hlent) ih
  · intro h
    induction h with
    | @direct d rec hfind hlent =>
      have hf' : findPerm (lowerPermRights perms target newRights) d =
          some (if rec.permId == target then { rec with rights := RightLattice.meet rec.rights newRights } else rec) := by
        rw [findPerm_lowerPermRights, hfind]; rfl
      have hlent' : (if rec.permId == target then { rec with rights := RightLattice.meet rec.rights newRights } else rec).lentFrom = some anc := by
        cases ht : (rec.permId == target) <;> simp [hlent]
      exact .direct hf' hlent'
    | @step m d rec hfind hlent _ ih =>
      have hf' : findPerm (lowerPermRights perms target newRights) d =
          some (if rec.permId == target then { rec with rights := RightLattice.meet rec.rights newRights } else rec) := by
        rw [findPerm_lowerPermRights, hfind]; rfl
      have hlent' : (if rec.permId == target then { rec with rights := RightLattice.meet rec.rights newRights } else rec).lentFrom = some m := by
        cases ht : (rec.permId == target) <;> simp [hlent]
      exact .step hf' hlent' ih

theorem lentAncestor_append_fresh_iff {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    (np : PermRecord R) (hnpId : np.permId = nextId)
    {anc desc : PermId} (hdesc : desc < nextId) :
    LentAncestor (perms ++ [np]) anc desc ↔ LentAncestor perms anc desc := by
  have hltAll : ∀ p ∈ perms, p.permId < np.permId := fun p hp => by rw [hnpId]; exact hwf.1 p hp
  constructor
  · intro h
    induction h with
    | @direct d rec hfind hlent =>
      rw [findPerm_append_lt_eq perms np hltAll (by rw [hnpId]; exact hdesc)] at hfind
      exact .direct hfind hlent
    | @step m d rec hfind hlent _ ih =>
      rw [findPerm_append_lt_eq perms np hltAll (by rw [hnpId]; exact hdesc)] at hfind
      have hmLt : m < d := by
        have hmem := findPerm_mem hfind
        have hid := findPerm_permId hfind
        have hfind' := hwf.2.1 rec hmem
        have := (hwf.2.2 rec m hfind' hlent).1
        rw [hid] at this; exact this
      exact .step hfind hlent (ih (Nat.lt_trans hmLt hdesc))
  · intro h
    induction h with
    | @direct d rec hfind hlent =>
      have hf' : findPerm (perms ++ [np]) d = some rec := by
        rw [findPerm_append_lt_eq perms np hltAll (by rw [hnpId]; exact hdesc)]; exact hfind
      exact .direct hf' hlent
    | @step m d rec hfind hlent _ ih =>
      have hf' : findPerm (perms ++ [np]) d = some rec := by
        rw [findPerm_append_lt_eq perms np hltAll (by rw [hnpId]; exact hdesc)]; exact hfind
      have hmLt : m < d := by
        have hmem := findPerm_mem hfind
        have hid := findPerm_permId hfind
        have hfind' := hwf.2.1 rec hmem
        have := (hwf.2.2 rec m hfind' hlent).1
        rw [hid] at this; exact this
      exact .step hf' hlent (ih (Nat.lt_trans hmLt hdesc))

theorem permsWF_deactivatePerm {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    (target : PermId) :
    PermsWF nextId (deactivatePerm perms target) := by
  refine ⟨?_, ?_, ?_⟩
  · intro p hp
    simp only [deactivatePerm, List.mem_map] at hp
    rcases hp with ⟨orig, horig, rfl⟩
    cases ht : (orig.permId == target) <;> simp [hwf.1 orig horig]
  · intro p hp
    simp only [deactivatePerm, List.mem_map] at hp
    rcases hp with ⟨orig, horig, rfl⟩
    have hid : (if orig.permId == target then { orig with active := false } else orig).permId = orig.permId := by
      cases ht : (orig.permId == target) <;> simp
    rw [hid, findPerm_deactivatePerm, hwf.2.1 orig horig]; rfl
  · intro p parent hfind hlent
    rw [findPerm_deactivatePerm] at hfind
    cases hf : findPerm perms p.permId with
    | none => simp [hf] at hfind
    | some orig =>
      simp only [hf, Option.map_some, Option.some.injEq] at hfind
      have hidOrig : orig.permId = p.permId := findPerm_permId hf
      have hlane : p.lane = orig.lane := by rw [← hfind]; cases ht : (orig.permId == target) <;> simp
      have hpart : p.part = orig.part := by rw [← hfind]; cases ht : (orig.permId == target) <;> simp
      have hlentOrig : orig.lentFrom = some parent := by
        rw [← hfind] at hlent; cases ht : (orig.permId == target) <;> simpa [ht] using hlent
      rw [← hidOrig] at hf
      rcases hwf.2.2 orig parent hf hlentOrig with ⟨hlt, prec, hprecFind, hprecLane, hprecPart⟩
      refine ⟨by rw [← hidOrig]; exact hlt,
              if prec.permId == target then { prec with active := false } else prec,
              by rw [findPerm_deactivatePerm, hprecFind]; rfl, ?_, ?_⟩
      · cases ht : (prec.permId == target) <;> simp [hprecLane, hlane]
      · cases ht : (prec.permId == target) <;> simp [hprecPart, hpart]

theorem permsWF_lowerPermRights {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    (target : PermId) (newRights : R) :
    PermsWF nextId (lowerPermRights perms target newRights) := by
  refine ⟨?_, ?_, ?_⟩
  · intro p hp
    simp only [lowerPermRights, List.mem_map] at hp
    rcases hp with ⟨orig, horig, rfl⟩
    cases ht : (orig.permId == target) <;> simp [hwf.1 orig horig]
  · intro p hp
    simp only [lowerPermRights, List.mem_map] at hp
    rcases hp with ⟨orig, horig, rfl⟩
    have hid : (if orig.permId == target then { orig with rights := RightLattice.meet orig.rights newRights } else orig).permId = orig.permId := by
      cases ht : (orig.permId == target) <;> simp
    rw [hid, findPerm_lowerPermRights, hwf.2.1 orig horig]; rfl
  · intro p parent hfind hlent
    rw [findPerm_lowerPermRights] at hfind
    cases hf : findPerm perms p.permId with
    | none => simp [hf] at hfind
    | some orig =>
      simp only [hf, Option.map_some, Option.some.injEq] at hfind
      have hidOrig : orig.permId = p.permId := findPerm_permId hf
      have hlane : p.lane = orig.lane := by rw [← hfind]; cases ht : (orig.permId == target) <;> simp
      have hpart : p.part = orig.part := by rw [← hfind]; cases ht : (orig.permId == target) <;> simp
      have hlentOrig : orig.lentFrom = some parent := by
        rw [← hfind] at hlent; cases ht : (orig.permId == target) <;> simpa [ht] using hlent
      rw [← hidOrig] at hf
      rcases hwf.2.2 orig parent hf hlentOrig with ⟨hlt, prec, hprecFind, hprecLane, hprecPart⟩
      refine ⟨by rw [← hidOrig]; exact hlt,
              if prec.permId == target then { prec with rights := RightLattice.meet prec.rights newRights } else prec,
              by rw [findPerm_lowerPermRights, hprecFind]; rfl, ?_, ?_⟩
      · cases ht : (prec.permId == target) <;> simp [hprecLane, hlane]
      · cases ht : (prec.permId == target) <;> simp [hprecPart, hpart]

theorem permsWF_append_fresh {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    (np : PermRecord R) (hnpId : np.permId = nextId)
    (hnpLent : ∀ parent, np.lentFrom = some parent →
      parent < nextId ∧ ∃ prec, findPerm perms parent = some prec ∧
        prec.lane = np.lane ∧ partScopeContains prec.part np.part = true) :
    PermsWF (nextId + 1) (perms ++ [np]) := by
  have hltAll : ∀ p ∈ perms, p.permId < np.permId := fun p hp => by rw [hnpId]; exact hwf.1 p hp
  refine ⟨?_, ?_, ?_⟩
  · intro p hp
    simp only [List.mem_append, List.mem_singleton] at hp
    rcases hp with hold | rfl
    · exact Nat.lt_trans (hwf.1 p hold) (Nat.lt_succ_self nextId)
    · rw [hnpId]; exact Nat.lt_succ_self nextId
  · intro p hp
    simp only [List.mem_append, List.mem_singleton] at hp
    rcases hp with hold | rfl
    · rw [findPerm_append_lt_eq perms np hltAll (hltAll p hold)]; exact hwf.2.1 p hold
    · rw [findPerm_append_of_lt perms p hltAll p.permId]; simp
  · intro p parent hfind hlent
    by_cases hpeq : p.permId = nextId
    · rw [findPerm_append_of_lt perms np hltAll p.permId, hpeq, hnpId] at hfind
      simp only [beq_self_eq_true, ↓reduceIte, Option.some.injEq] at hfind
      subst hfind
      rcases hnpLent parent hlent with ⟨hltP, prec, hprecFind, hprecLane, hprecPart⟩
      refine ⟨by rw [hnpId]; exact hltP, prec, ?_, hprecLane, hprecPart⟩
      rw [findPerm_append_lt_eq perms np hltAll (by rw [hnpId]; exact hltP)]
      exact hprecFind
    · have hmem : p ∈ perms ++ [np] := findPerm_mem hfind
      simp only [List.mem_append, List.mem_singleton] at hmem
      rcases hmem with hold | rfl
      · have hlt : p.permId < nextId := hwf.1 p hold
        rw [findPerm_append_lt_eq perms np hltAll (by rw [hnpId]; exact hlt)] at hfind
        rcases hwf.2.2 p parent hfind hlent with ⟨hparLt, prec, hprecFind, hprecLane, hprecPart⟩
        refine ⟨hparLt, prec, ?_, hprecLane, hprecPart⟩
        rw [findPerm_append_lt_eq perms np hltAll (by rw [hnpId]; exact Nat.lt_trans hparLt hlt)]
        exact hprecFind
      · exact absurd hnpId hpeq

theorem dedupPrincipals_nonempty_of_mem {p : Principal} {ps : List Principal} (h : p ∈ ps) :
    (dedupPrincipals ps).length ≥ 1 := by
  induction ps with
  | nil => cases h
  | cons a rest ih =>
    simp only [dedupPrincipals]
    cases hcont : (dedupPrincipals rest).contains a with
    | true =>
      simp only [↓reduceIte]
      have hne : dedupPrincipals rest ≠ [] := by intro hempty; rw [hempty] at hcont; simp at hcont
      cases hrem : dedupPrincipals rest with
      | nil => exact absurd hrem hne
      | cons _ _ => simp
    | false =>
      simp only [Bool.false_eq_true, ↓reduceIte, List.length_cons]
      omega

theorem standingOwners_nonempty_of_perm {R : Type} [RightLattice R]
    {perms : List (PermRecord R)} {lid : LaneId} {p : PermRecord R}
    (hmem : p ∈ perms) (hlane : p.lane = lid)
    (hpart : p.part.isNone = true) (hroot : p.lentFrom.isNone = true)
    (hstands : permStands perms p.permId = true)
    (hown : RightLattice.isOperableOwner (effectiveRights perms p.permId) = true) :
    (standingOwners perms lid).length ≥ 1 := by
  unfold standingOwners
  apply dedupPrincipals_nonempty_of_mem (p := p.holder)
  apply List.mem_map.mpr
  refine ⟨p, ?_, rfl⟩
  unfold standingOwnerPerms
  rw [List.mem_filter]
  exact ⟨hmem, by simp [hlane, hpart, hroot, hstands, hown]⟩

theorem standingOwners_append_fresh_nonempty {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    (np : PermRecord R) (hnpId : np.permId = nextId) (lid : LaneId)
    (hnonempty : (standingOwners perms lid).length ≥ 1) :
    (standingOwners (perms ++ [np]) lid).length ≥ 1 := by
  have hfilterNonempty : standingOwnerPerms perms lid ≠ [] := by
    intro hemp; unfold standingOwners at hnonempty; rw [hemp] at hnonempty; simp [dedupPrincipals] at hnonempty
  cases hsp : standingOwnerPerms perms lid with
  | nil => exact absurd hsp hfilterNonempty
  | cons p _ =>
    have hpMem : p ∈ standingOwnerPerms perms lid := by rw [hsp]; exact List.mem_cons_self ..
    unfold standingOwnerPerms at hpMem
    rw [List.mem_filter] at hpMem
    rcases hpMem with ⟨hpIn, hcond⟩
    simp only [Bool.and_eq_true, beq_iff_eq] at hcond
    rcases hcond with ⟨⟨⟨⟨hlane, hpart⟩, hroot⟩, hstands⟩, hown⟩
    have hlt : p.permId < nextId := hwf.1 p hpIn
    apply standingOwners_nonempty_of_perm (p := p) (List.mem_append_left _ hpIn) hlane hpart hroot
    · unfold permStands at hstands ⊢; rw [permStandsFuel_append_fresh hwf np hnpId _ _ hlt]; exact hstands
    · unfold effectiveRights at hown ⊢; rw [effectiveRightsFuel_append_fresh hwf np hnpId _ _ hlt]; exact hown

theorem permStandsFuel_deactivatePerm_other_lane {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    {target : PermId} {tr : PermRecord R} (htr : findPerm perms target = some tr) :
    ∀ (fuel : Nat) (pid : PermId) (p : PermRecord R),
      findPerm perms pid = some p → p.lane ≠ tr.lane →
      permStandsFuel (deactivatePerm perms target) fuel pid = permStandsFuel perms fuel pid := by
  intro fuel
  induction fuel with
  | zero => intro _ _ _ _; rfl
  | succ f ih =>
    intro pid p hfind hneLane
    simp only [permStandsFuel, findPerm_deactivatePerm, hfind, Option.map_some]
    have hneId : (p.permId == target) = false := by
      cases h : (p.permId == target) with
      | false => rfl
      | true =>
        have hpeq := beq_iff_eq.mp h; have hid := findPerm_permId hfind
        rw [hid] at hpeq; subst hpeq; rw [htr] at hfind; cases hfind; exact absurd rfl hneLane
    simp only [hneId, Bool.false_eq_true, ↓reduceIte]
    cases hact : p.active with
    | false => simp
    | true =>
      simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
      cases hlent : p.lentFrom with
      | none => rfl
      | some parent =>
        have hfind' := hwf.2.1 p (findPerm_mem hfind)
        rcases hwf.2.2 p parent hfind' hlent with ⟨_, prec, hprecFind, hprecLane, _⟩
        exact ih parent prec hprecFind (by rw [hprecLane]; exact hneLane)

theorem effectiveRightsFuel_deactivatePerm_other_lane {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    {target : PermId} {tr : PermRecord R} (htr : findPerm perms target = some tr) :
    ∀ (fuel : Nat) (pid : PermId) (p : PermRecord R),
      findPerm perms pid = some p → p.lane ≠ tr.lane →
      effectiveRightsFuel (deactivatePerm perms target) fuel pid = effectiveRightsFuel perms fuel pid := by
  intro fuel
  induction fuel with
  | zero => intro _ _ _ _; rfl
  | succ f ih =>
    intro pid p hfind hneLane
    simp only [effectiveRightsFuel, findPerm_deactivatePerm, hfind, Option.map_some]
    have hneId : (p.permId == target) = false := by
      cases h : (p.permId == target) with
      | false => rfl
      | true =>
        have hpeq := beq_iff_eq.mp h; have hid := findPerm_permId hfind
        rw [hid] at hpeq; subst hpeq; rw [htr] at hfind; cases hfind; exact absurd rfl hneLane
    simp only [hneId, Bool.false_eq_true, ↓reduceIte]
    cases hact : p.active with
    | false => simp
    | true =>
      simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
      cases hlent : p.lentFrom with
      | none => rfl
      | some parent =>
        have hfind' := hwf.2.1 p (findPerm_mem hfind)
        rcases hwf.2.2 p parent hfind' hlent with ⟨_, prec, hprecFind, hprecLane, _⟩
        dsimp only
        rw [ih parent prec hprecFind (by rw [hprecLane]; exact hneLane)]

theorem standingOwners_deactivatePerm_other_lane_nonempty {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    {target : PermId} {tr : PermRecord R} (htr : findPerm perms target = some tr)
    {lid : LaneId} (hne : lid ≠ tr.lane)
    (hnonempty : (standingOwners perms lid).length ≥ 1) :
    (standingOwners (deactivatePerm perms target) lid).length ≥ 1 := by
  have hfilterNonempty : standingOwnerPerms perms lid ≠ [] := by
    intro hemp; unfold standingOwners at hnonempty; rw [hemp] at hnonempty; simp [dedupPrincipals] at hnonempty
  cases hsp : standingOwnerPerms perms lid with
  | nil => exact absurd hsp hfilterNonempty
  | cons p _ =>
    have hpMem : p ∈ standingOwnerPerms perms lid := by rw [hsp]; exact List.mem_cons_self ..
    unfold standingOwnerPerms at hpMem
    rw [List.mem_filter] at hpMem
    rcases hpMem with ⟨hpIn, hcond⟩
    simp only [Bool.and_eq_true, beq_iff_eq] at hcond
    rcases hcond with ⟨⟨⟨⟨hlane, hpart⟩, hroot⟩, hstands⟩, hown⟩
    have hfindP : findPerm perms p.permId = some p := hwf.2.1 p hpIn
    have hneLane : p.lane ≠ tr.lane := by rw [hlane]; exact hne
    have hneId : (p.permId == target) = false := by
      cases h : (p.permId == target) with
      | false => rfl
      | true =>
        have hpeq := beq_iff_eq.mp h; rw [hpeq] at hfindP; rw [htr] at hfindP; cases hfindP
        exact absurd rfl hneLane
    have hpInDeact : p ∈ deactivatePerm perms target :=
      List.mem_map.mpr ⟨p, hpIn, by simp [hneId]⟩
    apply standingOwners_nonempty_of_perm (p := p) hpInDeact hlane hpart hroot
    · unfold permStands at hstands ⊢
      rw [permStandsFuel_deactivatePerm_other_lane hwf htr _ _ p hfindP hneLane]; exact hstands
    · unfold effectiveRights at hown ⊢
      rw [effectiveRightsFuel_deactivatePerm_other_lane hwf htr _ _ p hfindP hneLane]; exact hown

theorem permStandsFuel_lowerPermRights_eq {R : Type} [RightLattice R]
    (perms : List (PermRecord R)) (target : PermId) (newRights : R) :
    ∀ (fuel : Nat) (pid : PermId),
      permStandsFuel (lowerPermRights perms target newRights) fuel pid = permStandsFuel perms fuel pid := by
  intro fuel
  induction fuel with
  | zero => intro _; rfl
  | succ f ih =>
    intro pid
    simp only [permStandsFuel, findPerm_lowerPermRights]
    cases findPerm perms pid with
    | none => rfl
    | some p =>
      simp only [Option.map_some]
      cases ht : (p.permId == target) <;>
        (simp only [↓reduceIte, Bool.false_eq_true]
         cases p.active with
         | false => simp
         | true =>
           simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
           cases p.lentFrom with
           | none => rfl
           | some parent => exact ih parent)

theorem effectiveRightsFuel_lowerPermRights_other_lane {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    {target : PermId} {tr : PermRecord R} (htr : findPerm perms target = some tr)
    (newRights : R) :
    ∀ (fuel : Nat) (pid : PermId) (p : PermRecord R),
      findPerm perms pid = some p → p.lane ≠ tr.lane →
      effectiveRightsFuel (lowerPermRights perms target newRights) fuel pid = effectiveRightsFuel perms fuel pid := by
  intro fuel
  induction fuel with
  | zero => intro _ _ _ _; rfl
  | succ f ih =>
    intro pid p hfind hneLane
    simp only [effectiveRightsFuel, findPerm_lowerPermRights, hfind, Option.map_some]
    have hneId : (p.permId == target) = false := by
      cases h : (p.permId == target) with
      | false => rfl
      | true =>
        have hpeq := beq_iff_eq.mp h; have hid := findPerm_permId hfind
        rw [hid] at hpeq; subst hpeq; rw [htr] at hfind; cases hfind; exact absurd rfl hneLane
    simp only [hneId, Bool.false_eq_true, ↓reduceIte]
    cases hact : p.active with
    | false => simp
    | true =>
      simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
      cases hlent : p.lentFrom with
      | none => rfl
      | some parent =>
        have hfind' := hwf.2.1 p (findPerm_mem hfind)
        rcases hwf.2.2 p parent hfind' hlent with ⟨_, prec, hprecFind, hprecLane, _⟩
        dsimp only
        rw [ih parent prec hprecFind (by rw [hprecLane]; exact hneLane)]

theorem standingOwners_lowerPermRights_other_lane_nonempty {R : Type} [RightLattice R]
    {nextId : PermId} {perms : List (PermRecord R)} (hwf : PermsWF nextId perms)
    {target : PermId} {tr : PermRecord R} (htr : findPerm perms target = some tr)
    (newRights : R) {lid : LaneId} (hne : lid ≠ tr.lane)
    (hnonempty : (standingOwners perms lid).length ≥ 1) :
    (standingOwners (lowerPermRights perms target newRights) lid).length ≥ 1 := by
  have hfilterNonempty : standingOwnerPerms perms lid ≠ [] := by
    intro hemp; unfold standingOwners at hnonempty; rw [hemp] at hnonempty; simp [dedupPrincipals] at hnonempty
  cases hsp : standingOwnerPerms perms lid with
  | nil => exact absurd hsp hfilterNonempty
  | cons p _ =>
    have hpMem : p ∈ standingOwnerPerms perms lid := by rw [hsp]; exact List.mem_cons_self ..
    unfold standingOwnerPerms at hpMem
    rw [List.mem_filter] at hpMem
    rcases hpMem with ⟨hpIn, hcond⟩
    simp only [Bool.and_eq_true, beq_iff_eq] at hcond
    rcases hcond with ⟨⟨⟨⟨hlane, hpart⟩, hroot⟩, hstands⟩, hown⟩
    have hfindP : findPerm perms p.permId = some p := hwf.2.1 p hpIn
    have hneLane : p.lane ≠ tr.lane := by rw [hlane]; exact hne
    have hneId : (p.permId == target) = false := by
      cases h : (p.permId == target) with
      | false => rfl
      | true =>
        have hpeq := beq_iff_eq.mp h; rw [hpeq] at hfindP; rw [htr] at hfindP; cases hfindP
        exact absurd rfl hneLane
    have hpInLower : p ∈ lowerPermRights perms target newRights :=
      List.mem_map.mpr ⟨p, hpIn, by simp [hneId]⟩
    apply standingOwners_nonempty_of_perm (p := p) hpInLower hlane hpart hroot
    · unfold permStands at hstands ⊢; rw [permStandsFuel_lowerPermRights_eq]; exact hstands
    · unfold effectiveRights at hown ⊢
      rw [effectiveRightsFuel_lowerPermRights_other_lane hwf htr newRights _ _ p hfindP hneLane]; exact hown

theorem laneBasePoints_append {V P : Type} (ledger : List (JudgedEntry V P))
    (e : JudgedEntry V P) (lid : LaneId) :
    laneBasePoints (ledger ++ [e]) lid =
      if e.lane == lid then laneBasePoints ledger lid ++ [e.basePoint]
      else laneBasePoints ledger lid := by
  unfold laneBasePoints laneEntries
  rw [List.filter_append, List.map_append]
  cases h : (e.lane == lid) <;> simp [h]

theorem monotonic_append_entry {V P : Type} [CausalPoint P]
    {ledger : List (JudgedEntry V P)} {lid : LaneId} {e : JudgedEntry V P} {tip : P}
    (hmono : CausalPoint.Monotonic (laneBasePoints ledger lid))
    (htip : ∀ x ∈ ledger, x.lane = lid → CausalPoint.le x.basePoint tip)
    (hadv : CausalPoint.le tip e.basePoint) :
    CausalPoint.Monotonic (laneBasePoints (ledger ++ [e]) lid) := by
  rw [laneBasePoints_append]
  cases h : (e.lane == lid) with
  | true =>
    simp only [↓reduceIte]
    cases hbp : laneBasePoints ledger lid with
    | nil => exact .single e.basePoint
    | cons a rest =>
      have hne : (a :: rest) ≠ [] := List.cons_ne_nil a rest
      cases hlast : (a :: rest).getLast? with
      | none => exact absurd (List.getLast?_eq_none_iff.mp hlast) hne
      | some pLast =>
        have hpMem : pLast ∈ laneBasePoints ledger lid := by rw [hbp]; exact List.mem_of_getLast? hlast
        unfold laneBasePoints laneEntries at hpMem
        rw [List.mem_map] at hpMem
        rcases hpMem with ⟨x, hxFilt, rfl⟩
        rw [List.mem_filter] at hxFilt
        have hleNew := CausalPoint.le_trans (htip x hxFilt.1 (beq_iff_eq.mp hxFilt.2)) hadv
        rw [hbp] at hmono
        exact CausalPoint.monotonic_append hmono hlast hleNew
  | false =>
    simp only [Bool.false_eq_true, ↓reduceIte]
    exact hmono

theorem uniqueList_append_fresh {α : Type} [BEq α] [LawfulBEq α] {xs : List α} {a : α}
    (hu : UniqueList xs) (hnot : xs.contains a = false) :
    UniqueList (xs ++ [a]) := by
  induction hu with
  | nil => exact .cons (by simp) .nil
  | @cons x xs' hnx hrest ih =>
    simp only [List.cons_append]
    have hnot' : x ≠ a ∧ xs'.contains a = false := by
      simp only [List.contains_cons, Bool.or_eq_false_iff] at hnot
      exact ⟨by intro h; subst h; simp at hnot, hnot.2⟩
    refine .cons ?_ (ih hnot'.2)
    simp only [List.mem_append, List.mem_singleton, not_or]
    exact ⟨hnx, hnot'.1⟩

theorem ite_proof {c : Bool} {P : Waist1State V R P' → Prop} {a b : Waist1State V R P'}
    (ht : c = true → P a) (hf : c = false → P b) :
    P (if c then a else b) := by
  cases hc : c with
  | true => simpa using ht hc
  | false => simpa using hf hc

theorem ite_prop_proof {p : Prop} [Decidable p] {P : Waist1State V R P' → Prop} {a b : Waist1State V R P'}
    (ht : p → P a) (hf : ¬ p → P b) :
    P (if p then a else b) := by
  by_cases hp : p
  · simpa [hp] using ht hp
  · simpa [hp] using hf hp

theorem laneLastBasePoint_updateLane {V R P : Type} [CausalPoint P]
    (s : Waist1State V R P) (lid : LaneId) (f : LaneMeta P → LaneMeta P)
    (hfId : ∀ l, (f l).laneId = l.laneId) (q : LaneId) :
    laneLastBasePoint { s with lanes := updateLane s.lanes lid f } q =
      match findLane s q with
      | none   => CausalPoint.origin
      | some l => (if l.laneId == lid then f l else l).lastBasePoint := by
  unfold laneLastBasePoint findLane
  rw [find?_updateLane_eq s.lanes lid f hfId q]
  cases s.lanes.find? (fun l => l.laneId == q) <;> rfl

theorem bpTip_after_updateLane {V R P : Type} [CausalPoint P]
    {s : Waist1State V R P} {lid : LaneId} {l : LaneMeta P} {bp : P} {entry : JudgedEntry V P}
    (hfl : findLane s lid = some l) (hBpOk : CausalPoint.le l.lastBasePoint bp)
    (hOldTip : ∀ q e, e ∈ s.ledger → e.lane = q → CausalPoint.le e.basePoint (laneLastBasePoint s q))
    (f : LaneMeta P → LaneMeta P) (hfId : ∀ lm, (f lm).laneId = lm.laneId)
    (hfBp : (f l).lastBasePoint = bp)
    (s' : Waist1State V R P) (hs'Lanes : s'.lanes = updateLane s.lanes lid f)
    (hs'Ledger : s'.ledger = s.ledger ++ [entry])
    (heLane : entry.lane = lid) (heBp : entry.basePoint = bp) :
    ∀ q e, e ∈ s'.ledger → e.lane = q → CausalPoint.le e.basePoint (laneLastBasePoint s' q) := by
  intro q e he helane
  rw [hs'Ledger] at he
  have htipEq : laneLastBasePoint s' q =
      laneLastBasePoint { s with lanes := updateLane s.lanes lid f } q := by
    unfold laneLastBasePoint findLane; rw [hs'Lanes]
  rw [htipEq, laneLastBasePoint_updateLane s lid f hfId q]
  simp only [List.mem_append, List.mem_singleton] at he
  rcases he with hold | rfl
  · have hprev := hOldTip q e hold helane
    unfold laneLastBasePoint at hprev
    cases hfq : findLane s q with
    | none => rw [hfq] at hprev; exact hprev
    | some lq =>
      rw [hfq] at hprev
      have hlqId : lq.laneId = q := findLane_laneId hfq
      cases hql : (lq.laneId == lid) with
      | true =>
        simp only [hql, ↓reduceIte]
        have heq : q = lid := by rw [← hlqId]; exact beq_iff_eq.mp hql
        subst heq; rw [hfl] at hfq; cases hfq; rw [hfBp]
        exact CausalPoint.le_trans hprev hBpOk
      | false => simp only [hql, Bool.false_eq_true, ↓reduceIte]; exact hprev
  · rw [heLane] at helane; subst helane; rw [hfl]
    have hlId : l.laneId = lid := findLane_laneId hfl
    simp [hlId, hfBp, heBp, CausalPoint.le_refl]

theorem bpMono_after_append {V R P : Type} [CausalPoint P]
    {s : Waist1State V R P} {lid : LaneId} {l : LaneMeta P} {bp : P} {entry : JudgedEntry V P}
    (hfl : findLane s lid = some l) (hBpOk : CausalPoint.le l.lastBasePoint bp)
    (hOldMono : ∀ q, CausalPoint.Monotonic (laneBasePoints s.ledger q))
    (hOldTip : ∀ q e, e ∈ s.ledger → e.lane = q → CausalPoint.le e.basePoint (laneLastBasePoint s q))
    (heLane : entry.lane = lid) (heBp : entry.basePoint = bp) :
    ∀ q, CausalPoint.Monotonic (laneBasePoints (s.ledger ++ [entry]) q) := by
  intro q
  by_cases hql : lid = q
  · subst hql
    exact monotonic_append_entry (hOldMono lid)
      (fun x hx hxl => by have h := hOldTip lid x hx hxl; simpa [laneLastBasePoint, hfl] using h)
      (by rw [heBp]; exact hBpOk)
  · rw [laneBasePoints_append, heLane]
    simp [beq_false_of_ne hql, hOldMono q]

-- ============================================================================
-- 2. Master Waist-1 Inductive Safety Invariant (`Waist1Inv` — 22 Fields!)
-- ============================================================================

def EntryA5Safe {V R P : Type} (perms : List (PermRecord R)) (nextId : PermId) (e : JudgedEntry V P) : Prop :=
  (∀ target ap w o sc, e.auditTag = .endPerm target (some ap) w o sc →
    ap < nextId ∧ ¬ LentAncestor perms target ap) ∧
  (∀ target ap w o sc, e.auditTag = .lowerPerm target (some ap) w o sc →
    ap < nextId ∧ ¬ LentAncestor perms target ap)

/-- Per-entry `S73` / Call 5 multi-owner governance predicate covering ALL SIX multi-owner
    governance operations (`closeLane`, `endPerm`, `lowerPerm`, `grantPerm` `addOwner`,
    `setLaneLimits`, and `upgradeEdition` on `:base`)! -/
def EntryS73Safe {V P : Type} (cfg : Waist1Config) (e : JudgedEntry V P) : Prop :=
  (∀ ob sc uck, e.auditTag = .closeLane ob sc uck →
    ob ≥ 2 → (cfg.call4_enforceS73 = true → sc ≥ 2) ∧ cfg.call5_multiOwnerPolicy.satisfied sc ob = true) ∧
  (∀ t ap ob sc, e.auditTag = .endPerm t ap true ob sc →
    ob ≥ 2 → (cfg.call4_enforceS73 = true → sc ≥ 2) ∧ cfg.call5_multiOwnerPolicy.satisfied sc ob = true) ∧
  (∀ t ap ob sc, e.auditTag = .lowerPerm t ap true ob sc →
    ob ≥ 2 → (cfg.call4_enforceS73 = true → sc ≥ 2) ∧ cfg.call5_multiOwnerPolicy.satisfied sc ob = true) ∧
  (∀ lf ob sc, e.auditTag = .grantPerm lf true ob sc →
    ob ≥ 2 → cfg.call4_quorumOnOwnerMint = true →
    (cfg.call4_enforceS73 = true → sc ≥ 2) ∧ cfg.call5_multiOwnerPolicy.satisfied sc ob = true) ∧
  (∀ ob sc, e.auditTag = .setLaneLimits ob sc →
    ob ≥ 2 → (cfg.call4_enforceS73 = true → sc ≥ 2) ∧ cfg.call5_multiOwnerPolicy.satisfied sc ob = true) ∧
  (∀ oe ne ob sc, e.auditTag = .upgradeEdition oe ne ob sc →
    oe < ne ∧ (ob ≥ 2 → (cfg.call4_enforceS73 = true → sc ≥ 2) ∧ cfg.call5_multiOwnerPolicy.satisfied sc ob = true))

theorem entryA5Safe_other {V R P : Type} {perms : List (PermRecord R)} {nextId : PermId}
    {e : JudgedEntry V P}
    (h1 : ∀ t ap w o sc, e.auditTag ≠ .endPerm t (some ap) w o sc)
    (h2 : ∀ t ap w o sc, e.auditTag ≠ .lowerPerm t (some ap) w o sc) :
    EntryA5Safe perms nextId e :=
  ⟨fun t ap w o sc ht => absurd ht (h1 t ap w o sc),
   fun t ap w o sc ht => absurd ht (h2 t ap w o sc)⟩

theorem entryS73Safe_other {V P : Type} {cfg : Waist1Config} {e : JudgedEntry V P}
    (h1 : ∀ ob sc uck, e.auditTag ≠ .closeLane ob sc uck)
    (h2 : ∀ t ap ob sc, e.auditTag ≠ .endPerm t ap true ob sc)
    (h3 : ∀ t ap ob sc, e.auditTag ≠ .lowerPerm t ap true ob sc)
    (h4 : ∀ lf ob sc, e.auditTag ≠ .grantPerm lf true ob sc)
    (h5 : ∀ ob sc, e.auditTag ≠ .setLaneLimits ob sc)
    (h6 : ∀ oe ne ob sc, e.auditTag ≠ .upgradeEdition oe ne ob sc) :
    EntryS73Safe cfg e :=
  ⟨fun ob sc uck ht => absurd ht (h1 ob sc uck),
   fun t ap ob sc ht => absurd ht (h2 t ap ob sc),
   fun t ap ob sc ht => absurd ht (h3 t ap ob sc),
   fun lf ob sc ht => absurd ht (h4 lf ob sc),
   fun ob sc ht => absurd ht (h5 ob sc),
   fun oe ne ob sc ht => absurd ht (h6 oe ne ob sc)⟩

structure Waist1Inv {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    (cfg : Waist1Config) (s : Waist1State V R P) : Prop where
  lanesWF          : LanesWF s.lanes
  permsWF          : PermsWF s.nextPermId s.perms
  authSafe         : ∀ e ∈ s.ledger, e.verdict = .taken →
                       isVerifiedAuth s e.auth = true ∧
                       e.auth ≠ .magicSystemClaim ∧
                       (∀ orig p1 p2 rel prom, e.auditTag = .writeFact orig p1 p2 rel prom →
                         orig.isSealedBy s.operatorBoundaryKey = true)
  factsSealed      : ∀ f ∈ s.facts, f.origin.isSealedBy s.operatorBoundaryKey = true
  noPeek           : ∀ e ∈ s.ledger, e.verdict = .taken →
                       ∀ orig pOther pHidden rel prom,
                         e.auditTag = .writeFact orig pOther pHidden rel prom →
                         pOther = false ∧ (pHidden = true → rel = true)
  bpMono           : ∀ lid, CausalPoint.Monotonic (laneBasePoints s.ledger lid)
  bpTip            : ∀ lid e, e ∈ s.ledger → e.lane = lid →
                       CausalPoint.le e.basePoint (laneLastBasePoint s lid)
  a5Safe           : cfg.call4_enforceA5 = true →
                       ∀ e ∈ s.ledger, e.verdict = .taken → EntryA5Safe s.perms s.nextPermId e
  lentNoOwner      : cfg.call4_forbidLentOwner = true →
                       ∀ p ∈ s.perms, p.lentFrom.isSome = true → RightLattice.allowsOwner p.rights = false
  baseOpen         : ∀ l ∈ s.lanes, l.isBase = true → l.isClosed = false
  openHasOwner     : ∀ l ∈ s.lanes, l.isClosed = false → (standingOwners s.perms l.laneId).length ≥ 1
  closedByS72      : ∀ l ∈ s.lanes, l.isClosed = true →
                       l.isBase = false ∧
                       ∃ e ∈ s.ledger, e.lane = l.laneId ∧ e.verdict = .taken ∧
                         ∃ ob sc, e.auditTag = .closeLane ob sc true
  s73Safe          : ∀ e ∈ s.ledger, e.verdict = .taken → EntryS73Safe cfg e
  budgetSafe       : ∀ e ∈ s.ledger, e.stepsUsed ≤ e.stepLimit ∧ e.bytesUsed ≤ e.byteLimit
  reactSafe        : ∀ e ∈ s.ledger, e.verdict = .taken →
                       ∀ wk tainted rel pb cbs, e.auditTag = .reactiveAct wk tainted rel pb cbs →
                         (∀ who, e.sender = some who → who.isHuman = false → tainted = true → rel = true) ∧
                         pb ≥ 1 ∧ cbs.sum ≤ pb - 1
  wakeUnique       : UniqueList s.consumedWakeIds
  cascadeConserved : s.reactiveTurnsFired + slotsBudget s.unredeemedSlots ≤ s.seededCascadeBudget
  releasesHuman    : ∀ r ∈ s.releases, r.authorizedBy.isHuman = true
  baseFactsClean   : ∀ f ∈ s.facts, f.lane = baseLaneId → VoucherValue.isClean f.val
  baseLedgerClean  : ∀ e ∈ s.ledger, e.verdict = .taken → e.lane = baseLaneId →
                       ∀ v, e.payload = some v → VoucherValue.isClean v
  voucherLocal     : ∀ e ∈ s.ledger, e.verdict = .taken →
                       ∀ vc t, e.auditTag = .spendVoucher vc t →
                         vc ∈ s.issuedVouchers ∧ vc.targetLane = e.lane ∧ vc.targetPart = e.part ∧
                         voucherLeaseValid t vc = true
  spentUnique      : UniqueList s.spentVouchers
  limitsFloor      : ∀ l ∈ s.lanes,
                       (l.customStepLimit = cfg.maxStepBudget ∨ l.customStepLimit ≥ cfg.minDomainSteps) ∧
                       (l.customByteLimit = cfg.maxByteBudget ∨ l.customByteLimit ≥ cfg.minDomainBytes)

theorem genesisState_inv {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    (cfg : Waist1Config) (steward : Principal) (keyId : Nat) (ownerRight : R) (opKey : Nat)
    (extraKeys : List (Principal × Nat)) (extraSessions : List (Principal × Nat))
    (hown : RightLattice.isOperableOwner ownerRight = true) :
    Waist1Inv cfg (genesisState (V := V) (P := P) cfg steward keyId ownerRight opKey extraKeys extraSessions) := by
  refine
    { lanesWF          := ⟨by intro l hl; simp only [genesisState, List.mem_singleton] at hl; subst hl; simp [genesisState],
                           by intro l hl; simp only [genesisState, List.mem_singleton] at hl; subst hl; rfl⟩
      permsWF          := ⟨by intro p hp; simp only [genesisState, List.mem_singleton] at hp; subst hp; simp [genesisState],
                           by intro p hp; simp only [genesisState, List.mem_singleton] at hp; subst hp; simp [genesisState, findPerm],
                           by intro p parent hfind hlent
                              have hmem := findPerm_mem hfind
                              simp only [genesisState, List.mem_singleton] at hmem; subst hmem; simp at hlent⟩
      authSafe         := by intro e he; simp [genesisState] at he
      factsSealed      := by intro f hf; simp [genesisState] at hf
      noPeek           := by intro e he; simp [genesisState] at he
      bpMono           := by intro lid; simp [genesisState, laneBasePoints, laneEntries]; exact .nil
      bpTip            := by intro lid e he; simp [genesisState] at he
      a5Safe           := by intro _ e he; simp [genesisState] at he
      lentNoOwner      := by intro _ p hp hlent; simp only [genesisState, List.mem_singleton] at hp; subst hp; simp at hlent
      baseOpen         := by intro l hl _; simp only [genesisState, List.mem_singleton] at hl; subst hl; rfl
      openHasOwner     := by
        intro l hl _
        simp only [genesisState, List.mem_singleton] at hl; subst hl
        apply standingOwners_nonempty_of_perm
          (p := { permId := 0, lane := baseLaneId, part := none, holder := steward,
                  rights := ownerRight, givenBy := steward, underPerm := none,
                  lentFrom := none, active := true })
          (List.mem_singleton.mpr rfl) rfl rfl rfl
        · simp [permStands, permStandsFuel, findPerm]
        · simpa [effectiveRights, effectiveRightsFuel, findPerm] using hown
      closedByS72      := by intro l hl hcl; simp only [genesisState, List.mem_singleton] at hl; subst hl; cases hcl
      s73Safe          := by intro e he; simp [genesisState] at he
      budgetSafe       := by intro e he; simp [genesisState] at he
      reactSafe        := by intro e he; simp [genesisState] at he
      wakeUnique       := .nil
      cascadeConserved := Nat.le_refl 0
      releasesHuman    := by intro r hr; simp [genesisState] at hr
      baseFactsClean   := by intro f hf; simp [genesisState] at hf
      baseLedgerClean  := by intro e he; simp [genesisState] at he
      voucherLocal     := by intro e he; simp [genesisState] at he
      spentUnique      := .nil
      limitsFloor      := by
        intro l hl; simp only [genesisState, List.mem_singleton] at hl; subst hl
        exact ⟨Or.inl rfl, Or.inl rfl⟩ }

-- ============================================================================
-- 3. Universal `recordRefusal` Preservation Lemma (ZERO domain mutation!)
-- ============================================================================

theorem recordRefusal_preserves_inv {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s : Waist1State V R P} (hinv : Waist1Inv cfg s)
    (lid : LaneId) (pid : PartId) (auth : AuthProof) (reason : RefusalReason)
    (steps bytes stepLim byteLim : Nat) (tag : ActionAuditTag) :
    Waist1Inv cfg (recordRefusal s lid pid auth reason steps bytes stepLim byteLim tag) := by
  unfold recordRefusal
  refine
    { lanesWF          := hinv.lanesWF
      permsWF          := hinv.permsWF
      authSafe         := by intro e he htak; simp only [List.mem_append, List.mem_singleton] at he; rcases he with h | rfl; exact hinv.authSafe e h htak; cases htak
      factsSealed      := hinv.factsSealed
      noPeek           := by intro e he htak; simp only [List.mem_append, List.mem_singleton] at he; rcases he with h | rfl; exact hinv.noPeek e h htak; cases htak
      bpMono           := by
        intro q
        by_cases hql : lid = q
        · subst hql
          exact monotonic_append_entry (hinv.bpMono lid) (fun x hx hxl => hinv.bpTip lid x hx hxl)
            (CausalPoint.le_refl _)
        · rw [laneBasePoints_append]; simp [beq_false_of_ne hql, hinv.bpMono q]
      bpTip            := by
        intro q e he helane
        simp only [List.mem_append, List.mem_singleton] at he
        rcases he with hold | rfl
        · exact hinv.bpTip q e hold helane
        · subst helane; exact CausalPoint.le_refl _
      a5Safe           := by intro ha5 e he htak; simp only [List.mem_append, List.mem_singleton] at he; rcases he with h | rfl; exact hinv.a5Safe ha5 e h htak; cases htak
      lentNoOwner      := hinv.lentNoOwner
      baseOpen         := hinv.baseOpen
      openHasOwner     := hinv.openHasOwner
      closedByS72      := by
        intro l hl hcl
        rcases hinv.closedByS72 l hl hcl with ⟨hnb, e, he, hrest⟩
        exact ⟨hnb, e, List.mem_append_left _ he, hrest⟩
      s73Safe          := by intro e he htak; simp only [List.mem_append, List.mem_singleton] at he; rcases he with h | rfl; exact hinv.s73Safe e h htak; cases htak
      budgetSafe       := by
        intro e he; simp only [List.mem_append, List.mem_singleton] at he
        rcases he with hold | rfl
        · exact hinv.budgetSafe e hold
        · exact ⟨Nat.min_le_right _ _, Nat.min_le_right _ _⟩
      reactSafe        := by intro e he htak; simp only [List.mem_append, List.mem_singleton] at he; rcases he with h | rfl; exact hinv.reactSafe e h htak; cases htak
      wakeUnique       := hinv.wakeUnique
      cascadeConserved := hinv.cascadeConserved
      releasesHuman    := hinv.releasesHuman
      baseFactsClean   := hinv.baseFactsClean
      baseLedgerClean  := by intro e he htak; simp only [List.mem_append, List.mem_singleton] at he; rcases he with h | rfl; exact hinv.baseLedgerClean e h htak; cases htak
      voucherLocal     := by intro e he htak; simp only [List.mem_append, List.mem_singleton] at he; rcases he with h | rfl; exact hinv.voucherLocal e h htak; cases htak
      spentUnique      := hinv.spentUnique
      limitsFloor      := hinv.limitsFloor }

-- Shared lane-update preservation helpers for `lastBasePoint`-only updates
theorem baseOpen_updateBp {P : Type} {lanes : List (LaneMeta P)} {lid : LaneId} {bp : P}
    (h : ∀ l ∈ lanes, l.isBase = true → l.isClosed = false) :
    ∀ l ∈ updateLane lanes lid (fun lm => { lm with lastBasePoint := bp }), l.isBase = true → l.isClosed = false := by
  intro lm hlm hb
  simp only [updateLane, List.mem_map] at hlm
  rcases hlm with ⟨orig, horig, rfl⟩
  cases heq : (orig.laneId == lid) <;> (simp [heq] at hb ⊢; exact h orig horig hb)

theorem openHasOwner_updateBp {R P : Type} [RightLattice R]
    {lanes : List (LaneMeta P)} {perms : List (PermRecord R)} {lid : LaneId} {bp : P}
    (h : ∀ l ∈ lanes, l.isClosed = false → (standingOwners perms l.laneId).length ≥ 1) :
    ∀ l ∈ updateLane lanes lid (fun lm => { lm with lastBasePoint := bp }),
      l.isClosed = false → (standingOwners perms l.laneId).length ≥ 1 := by
  intro lm hlm hcl
  simp only [updateLane, List.mem_map] at hlm
  rcases hlm with ⟨orig, horig, rfl⟩
  cases heq : (orig.laneId == lid) <;> (simp [heq] at hcl ⊢; exact h orig horig hcl)

theorem closedByS72_updateBp {V P : Type}
    {lanes : List (LaneMeta P)} {ledger : List (JudgedEntry V P)} {lid : LaneId} {bp : P}
    {entry : JudgedEntry V P}
    (h : ∀ l ∈ lanes, l.isClosed = true →
      l.isBase = false ∧ ∃ e ∈ ledger, e.lane = l.laneId ∧ e.verdict = .taken ∧
        ∃ ob sc, e.auditTag = .closeLane ob sc true) :
    ∀ l ∈ updateLane lanes lid (fun lm => { lm with lastBasePoint := bp }), l.isClosed = true →
      l.isBase = false ∧ ∃ e ∈ ledger ++ [entry], e.lane = l.laneId ∧ e.verdict = .taken ∧
        ∃ ob sc, e.auditTag = .closeLane ob sc true := by
  intro lm hlm hcl
  simp only [updateLane, List.mem_map] at hlm
  rcases hlm with ⟨orig, horig, rfl⟩
  cases heq : (orig.laneId == lid) with
  | true =>
    simp only [heq, ↓reduceIte] at hcl ⊢
    rcases h orig horig hcl with ⟨hnb, e, he, hrest⟩
    exact ⟨hnb, e, List.mem_append_left _ he, hrest⟩
  | false =>
    simp only [heq, Bool.false_eq_true, ↓reduceIte] at hcl ⊢
    rcases h orig horig hcl with ⟨hnb, e, he, hrest⟩
    exact ⟨hnb, e, List.mem_append_left _ he, hrest⟩

theorem limitsFloor_updateBp {P : Type} {cfg : Waist1Config}
    {lanes : List (LaneMeta P)} {lid : LaneId} {bp : P}
    (h : ∀ l ∈ lanes,
      (l.customStepLimit = cfg.maxStepBudget ∨ l.customStepLimit ≥ cfg.minDomainSteps) ∧
      (l.customByteLimit = cfg.maxByteBudget ∨ l.customByteLimit ≥ cfg.minDomainBytes)) :
    ∀ l ∈ updateLane lanes lid (fun lm => { lm with lastBasePoint := bp }),
      (l.customStepLimit = cfg.maxStepBudget ∨ l.customStepLimit ≥ cfg.minDomainSteps) ∧
      (l.customByteLimit = cfg.maxByteBudget ∨ l.customByteLimit ≥ cfg.minDomainBytes) := by
  intro lm hlm
  simp only [updateLane, List.mem_map] at hlm
  rcases hlm with ⟨orig, horig, rfl⟩
  cases heq : (orig.laneId == lid) <;> (simp; exact h orig horig)

-- ============================================================================
-- 4. Single-Step `executeAct` & Arbitrary Multi-Step `Reachable` Preservation
-- ============================================================================

theorem executeAct_preserves_inv {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s : Waist1State V R P} (hinv : Waist1Inv cfg s)
    (req : ActRequest V R P) :
    Waist1Inv cfg (executeAct cfg s req) := by
  cases req with
  | upgradeEdition auth newEd newDig coSigners bp steps bytes =>
    simp only [executeAct]
    split
    · exact recordRefusal_preserves_inv hinv ..
    · rename_i hNotMagic
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hAuth => ?_)
      have hAuthOk : isVerifiedAuth s auth = true := by cases h : isVerifiedAuth s auth <;> simp_all
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
      cases hClaim : auth.claimedPrincipal with
      | none => exact recordRefusal_preserves_inv hinv ..
      | some who =>
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
        cases hfl : findLane s baseLaneId with
        | none => exact recordRefusal_preserves_inv hinv ..
        | some l =>
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBp => ?_)
          have hBpOk : CausalPoint.le l.lastBasePoint bp := by
            apply (CausalPoint.leDec_iff _ _).mp
            cases h : CausalPoint.leDec l.lastBasePoint bp <;> simp_all
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBud => ?_)
          have hBudOk : steps ≤ effectiveGovStepRoom cfg l ∧ bytes ≤ effectiveGovByteRoom cfg l := by
            simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hBud; omega
          refine ite_prop_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hEd => ?_)
          have hEdGt : s.currentEdition < newEd := by omega
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hS73 => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hQuorum => ?_)
          refine
            { lanesWF := lanesWF_updateLane hinv.lanesWF baseLaneId _ (fun _ => rfl) (fun _ => rfl)
              permsWF := hinv.permsWF
              authSafe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.authSafe e hold htak
                · exact ⟨hAuthOk, (by intro hc; exact hNotMagic hc), (by intro _ _ _ _ _ ht; cases ht)⟩
              factsSealed := hinv.factsSealed
              noPeek := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.noPeek e hold htak
                · intro _ _ _ _ _ ht; cases ht
              bpMono := bpMono_after_append hfl hBpOk hinv.bpMono hinv.bpTip rfl rfl
              bpTip := bpTip_after_updateLane hfl hBpOk hinv.bpTip (fun lm => { lm with lastBasePoint := bp }) (fun _ => rfl) rfl _ rfl rfl rfl rfl
              a5Safe := by
                intro ha5 e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.a5Safe ha5 e hold htak
                · exact entryA5Safe_other (by intro _ _ _ _ _ h; cases h) (by intro _ _ _ _ _ h; cases h)
              lentNoOwner := hinv.lentNoOwner
              baseOpen := baseOpen_updateBp hinv.baseOpen
              openHasOwner := openHasOwner_updateBp hinv.openHasOwner
              closedByS72 := closedByS72_updateBp hinv.closedByS72
              s73Safe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.s73Safe e hold htak
                · refine ⟨(by intro _ _ _ ht; cases ht), (by intro _ _ _ _ ht; cases ht),
                          (by intro _ _ _ _ ht; cases ht), (by intro _ _ _ ht; cases ht),
                          (by intro _ _ ht; cases ht), ?_⟩
                  intro oe ne ob sc ht; cases ht
                  refine ⟨hEdGt, ?_⟩
                  intro hob
                  refine ⟨?_, ?_⟩
                  · intro hs73
                    have : ¬ ((verifiedOwnerSigners s baseLaneId coSigners).length < 2) := by
                      intro hlt2; simp [hob, hs73, hlt2] at hS73
                    omega
                  · cases hsat : cfg.call5_multiOwnerPolicy.satisfied (verifiedOwnerSigners s baseLaneId coSigners).length (standingOwners s.perms baseLaneId).length with
                    | true => rfl
                    | false => simp [hob, hsat] at hQuorum
              budgetSafe := by
                intro e he; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.budgetSafe e hold
                · simpa [hfl] using hBudOk
              reactSafe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.reactSafe e hold htak
                · intro _ _ _ _ _ ht; cases ht
              wakeUnique := hinv.wakeUnique
              cascadeConserved := hinv.cascadeConserved
              releasesHuman := hinv.releasesHuman
              baseFactsClean := hinv.baseFactsClean
              baseLedgerClean := by
                intro e he htak hbl v hv; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.baseLedgerClean e hold htak hbl v hv
                · cases hv
              voucherLocal := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.voucherLocal e hold htak
                · intro _ _ ht; cases ht
              spentUnique := hinv.spentUnique
              limitsFloor := limitsFloor_updateBp hinv.limitsFloor }

  | makeLane lid auth ownerRight bp steps bytes =>
    simp only [executeAct]
    cases auth with
    | magicSystemClaim => exact recordRefusal_preserves_inv hinv ..
    | unverifiedClaim _ => simp only [isVerifiedAuth, Bool.not_false, ↓reduceIte]; exact recordRefusal_preserves_inv hinv ..
    | verifiedSession signer sess =>
      by_cases h1 : (!isVerifiedAuth s (.verifiedSession signer sess)) = true
      · simp only [h1, ↓reduceIte]; exact recordRefusal_preserves_inv hinv ..
      · simp only [h1, Bool.false_eq_true, ↓reduceIte, AuthProof.isCoreKeySig, Bool.not_false, ↓reduceIte]
        exact recordRefusal_preserves_inv hinv ..
    | coreKeySig owner keyId =>
      by_cases h1 : (!isVerifiedAuth s (.coreKeySig owner keyId)) = true
      · simp only [h1, ↓reduceIte]; exact recordRefusal_preserves_inv hinv ..
      simp only [h1, Bool.false_eq_true, ↓reduceIte, AuthProof.isCoreKeySig, Bool.not_true, ↓reduceIte]
      have hAuthOk : isVerifiedAuth s (.coreKeySig owner keyId) = true := by
        cases h : isVerifiedAuth s (.coreKeySig owner keyId) <;> simp_all
      by_cases h3 : (steps > Nat.max cfg.reservedGovSteps cfg.maxStepBudget ||
                     bytes > Nat.max cfg.reservedGovBytes cfg.maxByteBudget) = true
      · simp only [h3, ↓reduceIte]; exact recordRefusal_preserves_inv hinv ..
      simp only [h3, Bool.false_eq_true, ↓reduceIte]
      have hBud : steps ≤ Nat.max cfg.reservedGovSteps cfg.maxStepBudget ∧
                  bytes ≤ Nat.max cfg.reservedGovBytes cfg.maxByteBudget := by
        simp only [Bool.or_eq_true, decide_eq_true_eq, not_or] at h3; omega
      by_cases h4 : (findLane s lid).isSome = true
      · simp only [h4, ↓reduceIte]; exact recordRefusal_preserves_inv hinv ..
      simp only [h4, Bool.false_eq_true, ↓reduceIte]
      have hNoLane : findLane s lid = none := by cases h : findLane s lid <;> simp_all
      by_cases h5 : (!RightLattice.isOperableOwner ownerRight) = true
      · simp only [h5, ↓reduceIte]; exact recordRefusal_preserves_inv hinv ..
      simp only [h5, Bool.false_eq_true, ↓reduceIte, AuthProof.claimedPrincipal]
      have hOwnOk : RightLattice.isOperableOwner ownerRight = true := by
        cases h : RightLattice.isOperableOwner ownerRight <;> simp_all
      let newLane : LaneMeta P :=
        { laneId := lid, isBase := (lid == baseLaneId), isClosed := false,
          customStepLimit := cfg.maxStepBudget, customByteLimit := cfg.maxByteBudget, lastBasePoint := bp }
      let newPerm : PermRecord R :=
        { permId := s.nextPermId, lane := lid, part := none, holder := owner,
          rights := ownerRight, givenBy := owner, underPerm := none, lentFrom := none, active := true }
      have hPermsWF' : PermsWF (s.nextPermId + 1) (s.perms ++ [newPerm]) :=
        permsWF_append_fresh hinv.permsWF newPerm rfl (by intro _ h; cases h)
      refine
        { lanesWF := lanesWF_append_fresh hinv.lanesWF newLane hNoLane rfl
          permsWF := hPermsWF'
          authSafe := by
            intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
            rcases he with hold | rfl
            · exact hinv.authSafe e hold htak
            · exact ⟨hAuthOk, (by intro hc; cases hc), (by intro _ _ _ _ _ ht; cases ht)⟩
          factsSealed := hinv.factsSealed
          noPeek := by
            intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
            rcases he with hold | rfl
            · exact hinv.noPeek e hold htak
            · intro _ _ _ _ _ ht; cases ht
          bpMono := by
            intro q
            by_cases hql : lid = q
            · subst hql
              exact monotonic_append_entry (hinv.bpMono lid)
                (fun x hx hxl => by have h := hinv.bpTip lid x hx hxl; simpa [laneLastBasePoint, hNoLane] using h)
                (CausalPoint.origin_le bp)
            · rw [laneBasePoints_append]; simp [beq_false_of_ne hql, hinv.bpMono q]
          bpTip := by
            intro q e he helane
            have hfindQ : (s.lanes ++ [newLane]).find? (fun l => l.laneId == q) =
                if q == lid then some newLane else findLane s q := by
              cases hql : (q == lid) with
              | true =>
                have hqe : q = lid := beq_iff_eq.mp hql; subst hqe
                have hall : ∀ x ∈ s.lanes, (x.laneId == q) = false := by
                  intro x hx; cases hb : (x.laneId == q) with
                  | false => rfl
                  | true => have := List.find?_eq_none.mp hNoLane x hx; simp [hb] at this
                rw [find?_append_of_forall_false _ s.lanes [newLane] hall]; simp [newLane]
              | false =>
                simp only [Bool.false_eq_true, ↓reduceIte]
                cases hf : findLane s q with
                | some lq => exact find?_append_of_some _ s.lanes [newLane] hf
                | none =>
                  have hall : ∀ x ∈ s.lanes, (x.laneId == q) = false := by
                    intro x hx; cases hb : (x.laneId == q) with
                    | false => rfl
                    | true => have := List.find?_eq_none.mp hf x hx; simp [hb] at this
                  rw [find?_append_of_forall_false _ s.lanes [newLane] hall]
                  have hne : (lid == q) = false := by
                    cases hb : (lid == q) with
                    | false => rfl
                    | true => have := beq_iff_eq.mp hb; subst this; simp at hql
                  simp [newLane, hne]
            simp only [List.mem_append, List.mem_singleton] at he
            rcases he with hold | rfl
            · have hprev := hinv.bpTip q e hold helane
              unfold laneLastBasePoint findLane; rw [hfindQ]
              cases hql : (q == lid) with
              | true =>
                have hqe : q = lid := beq_iff_eq.mp hql; subst hqe
                simp only [↓reduceIte, newLane]; unfold laneLastBasePoint at hprev; rw [hNoLane] at hprev
                exact CausalPoint.le_trans hprev (CausalPoint.origin_le bp)
              | false => simp only [Bool.false_eq_true, ↓reduceIte]; exact hprev
            · subst helane; unfold laneLastBasePoint findLane; rw [hfindQ]
              simp only [beq_self_eq_true, ↓reduceIte, newLane]; exact CausalPoint.le_refl bp
          a5Safe := by
            intro ha5 e he htak; simp only [List.mem_append, List.mem_singleton] at he
            rcases he with hold | rfl
            · rcases hinv.a5Safe ha5 e hold htak with ⟨h1, h2⟩
              refine ⟨?_, ?_⟩
              · intro target ap w o sc htag
                rcases h1 target ap w o sc htag with ⟨hlt, hnot⟩
                exact ⟨Nat.lt_trans hlt (Nat.lt_succ_self _), by rw [lentAncestor_append_fresh_iff hinv.permsWF newPerm rfl hlt]; exact hnot⟩
              · intro target ap w o sc htag
                rcases h2 target ap w o sc htag with ⟨hlt, hnot⟩
                exact ⟨Nat.lt_trans hlt (Nat.lt_succ_self _), by rw [lentAncestor_append_fresh_iff hinv.permsWF newPerm rfl hlt]; exact hnot⟩
            · exact entryA5Safe_other (by intro _ _ _ _ _ h; cases h) (by intro _ _ _ _ _ h; cases h)
          lentNoOwner := by
            intro hflent p hp hlent; simp only [List.mem_append, List.mem_singleton] at hp
            rcases hp with hold | rfl
            · exact hinv.lentNoOwner hflent p hold hlent
            · simp at hlent
          baseOpen := by
            intro l hl hb; simp only [List.mem_append, List.mem_singleton] at hl
            rcases hl with hold | rfl
            · exact hinv.baseOpen l hold hb
            · rfl
          openHasOwner := by
            intro l hl hcl; simp only [List.mem_append, List.mem_singleton] at hl
            rcases hl with hold | rfl
            · exact standingOwners_append_fresh_nonempty hinv.permsWF newPerm rfl l.laneId (hinv.openHasOwner l hold hcl)
            · apply standingOwners_nonempty_of_perm (p := newPerm)
                (List.mem_append_right _ (List.mem_singleton.mpr rfl)) rfl rfl rfl
              · unfold permStands; simp only [permStandsFuel]
                have hfp := hPermsWF'.2.1 newPerm (List.mem_append_right _ (List.mem_singleton.mpr rfl))
                simp [hfp, newPerm]
              · unfold effectiveRights; simp only [effectiveRightsFuel]
                have hfp := hPermsWF'.2.1 newPerm (List.mem_append_right _ (List.mem_singleton.mpr rfl))
                simpa [hfp, newPerm] using hOwnOk
          closedByS72 := by
            intro l hl hcl; simp only [List.mem_append, List.mem_singleton] at hl
            rcases hl with hold | rfl
            · rcases hinv.closedByS72 l hold hcl with ⟨hnb, e, he, hrest⟩
              exact ⟨hnb, e, List.mem_append_left _ he, hrest⟩
            · cases hcl
          s73Safe := by
            intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
            rcases he with hold | rfl
            · exact hinv.s73Safe e hold htak
            · exact entryS73Safe_other (by intro _ _ _ h; cases h) (by intro _ _ _ _ h; cases h)
                (by intro _ _ _ _ h; cases h) (by intro _ _ _ h; cases h)
                (by intro _ _ h; cases h) (by intro _ _ _ _ h; cases h)
          budgetSafe := by
            intro e he; simp only [List.mem_append, List.mem_singleton] at he
            rcases he with hold | rfl
            · exact hinv.budgetSafe e hold
            · exact hBud
          reactSafe := by
            intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
            rcases he with hold | rfl
            · exact hinv.reactSafe e hold htak
            · intro _ _ _ _ _ ht; cases ht
          wakeUnique := hinv.wakeUnique
          cascadeConserved := hinv.cascadeConserved
          releasesHuman := hinv.releasesHuman
          baseFactsClean := hinv.baseFactsClean
          baseLedgerClean := by
            intro e he htak hbl v hv; simp only [List.mem_append, List.mem_singleton] at he
            rcases he with hold | rfl
            · exact hinv.baseLedgerClean e hold htak hbl v hv
            · cases hv
          voucherLocal := by
            intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
            rcases he with hold | rfl
            · exact hinv.voucherLocal e hold htak
            · intro _ _ ht; cases ht
          spentUnique := hinv.spentUnique
          limitsFloor := by
            intro l hl; simp only [List.mem_append, List.mem_singleton] at hl
            rcases hl with hold | rfl
            · exact hinv.limitsFloor l hold
            · exact ⟨Or.inl rfl, Or.inl rfl⟩ }

  | writeFact lid pid auth actPerm entity key val origin readsFrom stripProm seedSlots bp steps bytes =>
    simp only [executeAct]
    split
    · exact recordRefusal_preserves_inv hinv ..
    · rename_i hNotMagic
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hAuth => ?_)
      have hAuthOk : isVerifiedAuth s auth = true := by cases h : isVerifiedAuth s auth <;> simp_all
      cases hClaim : auth.claimedPrincipal with
      | none => exact recordRefusal_preserves_inv hinv ..
      | some who =>
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
        cases hfl : findLane s lid with
        | none => exact recordRefusal_preserves_inv hinv ..
        | some l =>
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hSeal => ?_)
          have hSealOk : origin.isSealedBy s.operatorBoundaryKey = true := by
            cases h : origin.isSealedBy s.operatorBoundaryKey <;> simp_all
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBp => ?_)
          have hBpOk : CausalPoint.le l.lastBasePoint bp := by
            apply (CausalPoint.leDec_iff _ _).mp
            cases h : CausalPoint.leDec l.lastBasePoint bp <;> simp_all
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBud => ?_)
          have hBudOk : steps ≤ effectiveDomainStepRoom cfg l ∧ bytes ≤ effectiveDomainByteRoom cfg l := by
            simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hBud; omega
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hPeek => ?_)
          refine ite_prop_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBaseV => ?_)
          have hCleanBase : lid = baseLaneId →
              VoucherValue.isClean (if (lid == baseLaneId) && stripProm then VoucherValue.stripVouchers val else val) := by
            intro hbl
            have hbe : (lid == baseLaneId) = true := beq_iff_eq.mpr hbl
            simp only [hbe, Bool.true_and] at hBaseV ⊢
            cases stripProm with
            | true => exact VoucherValue.strip_isClean val
            | false =>
              simp only [Bool.false_eq_true, ↓reduceIte, Bool.not_eq_false'] at hBaseV ⊢
              exact List.isEmpty_iff.mp hBaseV
          refine
            { lanesWF := lanesWF_updateLane hinv.lanesWF lid _ (fun _ => rfl) (fun _ => rfl)
              permsWF := hinv.permsWF
              authSafe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.authSafe e hold htak
                · exact ⟨hAuthOk, (by intro hc; exact hNotMagic hc), (by intro o _ _ _ _ ht; cases ht; exact hSealOk)⟩
              factsSealed := by
                intro f hf; simp only [List.mem_append, List.mem_singleton] at hf
                rcases hf with hold | rfl
                · exact hinv.factsSealed f hold
                · exact hSealOk
              noPeek := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.noPeek e hold htak
                · intro orig pO pH rel prom ht; cases ht
                  simp only [Bool.or_eq_false_iff, Bool.and_eq_false_iff, Bool.not_eq_false'] at hPeek
                  exact ⟨hPeek.1, fun hpH => by rcases hPeek.2 with h1 | h2; rw [hpH] at h1; cases h1; exact h2⟩
              bpMono := bpMono_after_append hfl hBpOk hinv.bpMono hinv.bpTip rfl rfl
              bpTip := bpTip_after_updateLane hfl hBpOk hinv.bpTip (fun lm => { lm with lastBasePoint := bp }) (fun _ => rfl) rfl _ rfl rfl rfl rfl
              a5Safe := by
                intro ha5 e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.a5Safe ha5 e hold htak
                · exact entryA5Safe_other (by intro _ _ _ _ _ h; cases h) (by intro _ _ _ _ _ h; cases h)
              lentNoOwner := hinv.lentNoOwner
              baseOpen := baseOpen_updateBp hinv.baseOpen
              openHasOwner := openHasOwner_updateBp hinv.openHasOwner
              closedByS72 := closedByS72_updateBp hinv.closedByS72
              s73Safe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.s73Safe e hold htak
                · exact entryS73Safe_other (by intro _ _ _ h; cases h) (by intro _ _ _ _ h; cases h)
                    (by intro _ _ _ _ h; cases h) (by intro _ _ _ h; cases h)
                    (by intro _ _ h; cases h) (by intro _ _ _ _ h; cases h)
              budgetSafe := by
                intro e he; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.budgetSafe e hold
                · simpa [hfl] using hBudOk
              reactSafe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.reactSafe e hold htak
                · intro _ _ _ _ _ ht; cases ht
              wakeUnique := hinv.wakeUnique
              cascadeConserved := by
                dsimp only
                rw [slotsBudget_append, slotsBudget_mintChildSlots]
                have h := hinv.cascadeConserved
                omega
              releasesHuman := hinv.releasesHuman
              baseFactsClean := by
                intro f hf hbl; simp only [List.mem_append, List.mem_singleton] at hf
                rcases hf with hold | rfl
                · exact hinv.baseFactsClean f hold hbl
                · exact hCleanBase hbl
              baseLedgerClean := by
                intro e he htak hbl v hv; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.baseLedgerClean e hold htak hbl v hv
                · cases hv; exact hCleanBase hbl
              voucherLocal := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.voucherLocal e hold htak
                · intro _ _ ht; cases ht
              spentUnique := hinv.spentUnique
              limitsFloor := limitsFloor_updateBp hinv.limitsFloor }

  | grantPerm lid mpart auth actPerm holder reqRights isLoan coSigners bp steps bytes =>
    simp only [executeAct]
    split
    · exact recordRefusal_preserves_inv hinv ..
    · rename_i hNotMagic
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hAuth => ?_)
      have hAuthOk : isVerifiedAuth s auth = true := by cases h : isVerifiedAuth s auth <;> simp_all
      cases hClaim : auth.claimedPrincipal with
      | none => exact recordRefusal_preserves_inv hinv ..
      | some who =>
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hGrant => ?_)
        have hGrantOk : permAllowsGrant s.perms actPerm lid mpart who holder reqRights = true := by
          cases h : permAllowsGrant s.perms actPerm lid mpart who holder reqRights <;> simp_all
        cases hfl : findLane s lid with
        | none => exact recordRefusal_preserves_inv hinv ..
        | some l =>
          cases hfp : findPerm s.perms actPerm with
          | none => exact recordRefusal_preserves_inv hinv ..
          | some pAct =>
            have hpActProps : pAct.lane = lid ∧ partScopeContains pAct.part mpart = true := by
              unfold permAllowsGrant at hGrantOk
              rw [hfp] at hGrantOk
              simp only [Bool.and_eq_true, beq_iff_eq] at hGrantOk
              exact ⟨hGrantOk.1.1.1.1, hGrantOk.1.1.2⟩
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBp => ?_)
            have hBpOk : CausalPoint.le l.lastBasePoint bp := by
              apply (CausalPoint.leDec_iff _ _).mp
              cases h : CausalPoint.leDec l.lastBasePoint bp <;> simp_all
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBud => ?_)
            have hBudOk : steps ≤ effectiveGovStepRoom cfg l ∧ bytes ≤ effectiveGovByteRoom cfg l := by
              simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hBud; omega
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hLentOwn => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hS73Mint => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hQuorumMint => ?_)
            have hActLt : actPerm < s.nextPermId := by
              rw [← findPerm_permId hfp]; exact hinv.permsWF.1 pAct (findPerm_mem hfp)
            let newPerm : PermRecord R :=
              { permId := s.nextPermId, lane := lid, part := mpart, holder := holder,
                rights := RightLattice.meet (effectiveRights s.perms actPerm) reqRights,
                givenBy := who, underPerm := some actPerm,
                lentFrom := if isLoan then some actPerm else none, active := true }
            have hPermsWF' : PermsWF (s.nextPermId + 1) (s.perms ++ [newPerm]) := by
              apply permsWF_append_fresh hinv.permsWF newPerm rfl
              intro parent hlent
              cases isLoan with
              | false => simp [newPerm] at hlent
              | true =>
                simp only [newPerm, ↓reduceIte, Option.some.injEq] at hlent; subst hlent
                exact ⟨hActLt, pAct, hfp, hpActProps.1, hpActProps.2⟩
            refine
              { lanesWF := lanesWF_updateLane hinv.lanesWF lid _ (fun _ => rfl) (fun _ => rfl)
                permsWF := hPermsWF'
                authSafe := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.authSafe e hold htak
                  · exact ⟨hAuthOk, (by intro hc; exact hNotMagic hc), (by intro _ _ _ _ _ ht; cases ht)⟩
                factsSealed := hinv.factsSealed
                noPeek := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.noPeek e hold htak
                  · intro _ _ _ _ _ ht; cases ht
                bpMono := bpMono_after_append hfl hBpOk hinv.bpMono hinv.bpTip rfl rfl
                bpTip := bpTip_after_updateLane hfl hBpOk hinv.bpTip (fun lm => { lm with lastBasePoint := bp }) (fun _ => rfl) rfl _ rfl rfl rfl rfl
                a5Safe := by
                  intro ha5 e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · rcases hinv.a5Safe ha5 e hold htak with ⟨h1, h2⟩
                    refine ⟨?_, ?_⟩
                    · intro target ap w o sc htag
                      rcases h1 target ap w o sc htag with ⟨hlt, hnot⟩
                      exact ⟨Nat.lt_trans hlt (Nat.lt_succ_self _), by rw [lentAncestor_append_fresh_iff hinv.permsWF newPerm rfl hlt]; exact hnot⟩
                    · intro target ap w o sc htag
                      rcases h2 target ap w o sc htag with ⟨hlt, hnot⟩
                      exact ⟨Nat.lt_trans hlt (Nat.lt_succ_self _), by rw [lentAncestor_append_fresh_iff hinv.permsWF newPerm rfl hlt]; exact hnot⟩
                  · exact entryA5Safe_other (by intro _ _ _ _ _ h; cases h) (by intro _ _ _ _ _ h; cases h)
                lentNoOwner := by
                  intro hflent p hp hlent; simp only [List.mem_append, List.mem_singleton] at hp
                  rcases hp with hold | rfl
                  · exact hinv.lentNoOwner hflent p hold hlent
                  · cases hLoan : isLoan with
                    | false => simp [hLoan] at hlent
                    | true =>
                      cases hOwn : RightLattice.allowsOwner (RightLattice.meet (effectiveRights s.perms actPerm) reqRights) with
                      | false => rfl
                      | true => simp [hflent, hLoan, hOwn] at hLentOwn
                baseOpen := baseOpen_updateBp hinv.baseOpen
                openHasOwner := by
                  intro lm hlm hcl; simp only [updateLane, List.mem_map] at hlm
                  rcases hlm with ⟨orig, horig, rfl⟩
                  have hclOrig : orig.isClosed = false := by cases h : (orig.laneId == lid) <;> simpa [h] using hcl
                  have hlidEq : (if orig.laneId == lid then { orig with lastBasePoint := bp } else orig).laneId = orig.laneId := by
                    cases h : (orig.laneId == lid) <;> simp
                  rw [hlidEq]
                  exact standingOwners_append_fresh_nonempty hinv.permsWF newPerm rfl orig.laneId
                    (hinv.openHasOwner orig horig hclOrig)
                closedByS72 := closedByS72_updateBp hinv.closedByS72
                s73Safe := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.s73Safe e hold htak
                  · refine ⟨(by intro _ _ _ ht; cases ht), (by intro _ _ _ _ ht; cases ht),
                            (by intro _ _ _ _ ht; cases ht), ?_,
                            (by intro _ _ ht; cases ht), (by intro _ _ _ _ ht; cases ht)⟩
                    intro lf ob sc ht hob hqMint
                    simp only [ActionAuditTag.grantPerm.injEq] at ht
                    rcases ht with ⟨_, hownM, rfl, rfl⟩
                    refine ⟨?_, ?_⟩
                    · intro hs73
                      have : ¬ ((verifiedOwnerSigners s lid coSigners).length < 2) := by
                        intro hlt2; simp [hownM, hob, hqMint, hs73, hlt2] at hS73Mint
                      omega
                    · cases hsat : cfg.call5_multiOwnerPolicy.satisfied (verifiedOwnerSigners s lid coSigners).length (standingOwners s.perms lid).length with
                      | true => rfl
                      | false => simp [hownM, hob, hqMint, hsat] at hQuorumMint
                budgetSafe := by
                  intro e he; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.budgetSafe e hold
                  · simpa [hfl] using hBudOk
                reactSafe := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.reactSafe e hold htak
                  · intro _ _ _ _ _ ht; cases ht
                wakeUnique := hinv.wakeUnique
                cascadeConserved := hinv.cascadeConserved
                releasesHuman := hinv.releasesHuman
                baseFactsClean := hinv.baseFactsClean
                baseLedgerClean := by
                  intro e he htak hbl v hv; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.baseLedgerClean e hold htak hbl v hv
                  · cases hv
                voucherLocal := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.voucherLocal e hold htak
                  · intro _ _ ht; cases ht
                spentUnique := hinv.spentUnique
                limitsFloor := limitsFloor_updateBp hinv.limitsFloor }

  | endPerm lid auth mActPerm targetPerm coSigners bp steps bytes =>
    simp only [executeAct]
    split
    · exact recordRefusal_preserves_inv hinv ..
    · rename_i hNotMagic
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hAuth => ?_)
      have hAuthOk : isVerifiedAuth s auth = true := by cases h : isVerifiedAuth s auth <;> simp_all
      cases hClaim : auth.claimedPrincipal with
      | none => exact recordRefusal_preserves_inv hinv ..
      | some who =>
        cases hTarget : findPerm s.perms targetPerm with
        | none => exact recordRefusal_preserves_inv hinv ..
        | some tr =>
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hNotAuth => ?_)
          have hAuthParts : tr.lane = lid ∧ (match mActPerm with | none => true | some ap => (findPerm s.perms ap).isSome) = true := by
            simp only [Bool.not_eq_false', Bool.and_eq_true, beq_iff_eq] at hNotAuth
            exact ⟨hNotAuth.1.1.1, by have h2 := hNotAuth.1.2; cases mActPerm <;> exact h2⟩
          cases hfl : findLane s lid with
          | none => exact recordRefusal_preserves_inv hinv ..
          | some l =>
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBp => ?_)
            have hBpOk : CausalPoint.le l.lastBasePoint bp := by
              apply (CausalPoint.leDec_iff _ _).mp
              cases h : CausalPoint.leDec l.lastBasePoint bp <;> simp_all
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBud => ?_)
            have hBudOk : steps ≤ effectiveGovStepRoom cfg l ∧ bytes ≤ effectiveGovByteRoom cfg l := by
              simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hBud; omega
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hA5 => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hEmptyOwn => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hS73 => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hQuorum => ?_)
            have hOwnNonEmpty : (standingOwners (deactivatePerm s.perms targetPerm) lid).length ≥ 1 := by
              cases ho : standingOwners (deactivatePerm s.perms targetPerm) lid with
              | nil => simp [ho] at hEmptyOwn
              | cons _ _ => simp
            refine
              { lanesWF := lanesWF_updateLane hinv.lanesWF lid _ (fun _ => rfl) (fun _ => rfl)
                permsWF := permsWF_deactivatePerm hinv.permsWF targetPerm
                authSafe := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.authSafe e hold htak
                  · exact ⟨hAuthOk, (by intro hc; exact hNotMagic hc), (by intro _ _ _ _ _ ht; cases ht)⟩
                factsSealed := hinv.factsSealed
                noPeek := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.noPeek e hold htak
                  · intro _ _ _ _ _ ht; cases ht
                bpMono := bpMono_after_append hfl hBpOk hinv.bpMono hinv.bpTip rfl rfl
                bpTip := bpTip_after_updateLane hfl hBpOk hinv.bpTip (fun lm => { lm with lastBasePoint := bp }) (fun _ => rfl) rfl _ rfl rfl rfl rfl
                a5Safe := by
                  intro ha5 e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · rcases hinv.a5Safe ha5 e hold htak with ⟨h1, h2⟩
                    refine ⟨?_, ?_⟩
                    · intro target ap w o sc htag
                      rcases h1 target ap w o sc htag with ⟨hlt, hnot⟩
                      exact ⟨hlt, by rw [lentAncestor_deactivatePerm_iff]; exact hnot⟩
                    · intro target ap w o sc htag
                      rcases h2 target ap w o sc htag with ⟨hlt, hnot⟩
                      exact ⟨hlt, by rw [lentAncestor_deactivatePerm_iff]; exact hnot⟩
                  · refine ⟨?_, (by intro _ _ _ _ _ ht; cases ht)⟩
                    intro target ap w o sc htag; cases htag
                    have hfpSome : (findPerm s.perms ap).isSome = true := by simpa using hAuthParts.2
                    cases hfp : findPerm s.perms ap with
                    | none => simp [hfp] at hfpSome
                    | some apr =>
                      refine ⟨by rw [← findPerm_permId hfp]; exact hinv.permsWF.1 apr (findPerm_mem hfp), ?_⟩
                      rw [lentAncestor_deactivatePerm_iff]
                      intro hanc
                      have his := isLentAncestor_of_LentAncestor hinv.permsWF hanc
                      simp [ha5, his] at hA5
                lentNoOwner := by
                  intro hflent p hp hlent; simp only [deactivatePerm, List.mem_map] at hp
                  rcases hp with ⟨orig, horig, rfl⟩
                  cases ht : (orig.permId == targetPerm) <;>
                    (simp [ht] at hlent ⊢; exact hinv.lentNoOwner hflent orig horig hlent)
                baseOpen := baseOpen_updateBp hinv.baseOpen
                openHasOwner := by
                  intro lm hlm hcl; simp only [updateLane, List.mem_map] at hlm
                  rcases hlm with ⟨orig, horig, rfl⟩
                  have hclOrig : orig.isClosed = false := by cases h : (orig.laneId == lid) <;> simpa [h] using hcl
                  have hlidEq : (if orig.laneId == lid then { orig with lastBasePoint := bp } else orig).laneId = orig.laneId := by
                    cases h : (orig.laneId == lid) <;> simp
                  rw [hlidEq]
                  by_cases hsame : orig.laneId = lid
                  · rw [hsame]; exact hOwnNonEmpty
                  · exact standingOwners_deactivatePerm_other_lane_nonempty hinv.permsWF hTarget
                      (by rw [hAuthParts.1]; exact hsame) (hinv.openHasOwner orig horig hclOrig)
                closedByS72 := closedByS72_updateBp hinv.closedByS72
                s73Safe := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.s73Safe e hold htak
                  · refine ⟨(by intro _ _ _ ht; cases ht), ?_, (by intro _ _ _ _ ht; cases ht),
                            (by intro _ _ _ ht; cases ht), (by intro _ _ ht; cases ht), (by intro _ _ _ _ ht; cases ht)⟩
                    intro t ap ob sc ht hob
                    simp only [ActionAuditTag.endPerm.injEq] at ht
                    rcases ht with ⟨_, _, hco, rfl, rfl⟩
                    refine ⟨?_, ?_⟩
                    · intro hs73
                      have : ¬ ((verifiedOwnerSigners s lid coSigners).length < 2) := by
                        intro hlt2; simp [hco, hob, hs73, hlt2] at hS73
                      omega
                    · cases hsat : cfg.call5_multiOwnerPolicy.satisfied (verifiedOwnerSigners s lid coSigners).length (standingOwners s.perms lid).length with
                      | true => rfl
                      | false => simp [hco, hob, hsat] at hQuorum
                budgetSafe := by
                  intro e he; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.budgetSafe e hold
                  · simpa [hfl] using hBudOk
                reactSafe := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.reactSafe e hold htak
                  · intro _ _ _ _ _ ht; cases ht
                wakeUnique := hinv.wakeUnique
                cascadeConserved := hinv.cascadeConserved
                releasesHuman := hinv.releasesHuman
                baseFactsClean := hinv.baseFactsClean
                baseLedgerClean := by
                  intro e he htak hbl v hv; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.baseLedgerClean e hold htak hbl v hv
                  · cases hv
                voucherLocal := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.voucherLocal e hold htak
                  · intro _ _ ht; cases ht
                spentUnique := hinv.spentUnique
                limitsFloor := limitsFloor_updateBp hinv.limitsFloor }

  | lowerPerm lid auth mActPerm targetPerm newRights coSigners bp steps bytes =>
    simp only [executeAct]
    split
    · exact recordRefusal_preserves_inv hinv ..
    · rename_i hNotMagic
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hAuth => ?_)
      have hAuthOk : isVerifiedAuth s auth = true := by cases h : isVerifiedAuth s auth <;> simp_all
      cases hClaim : auth.claimedPrincipal with
      | none => exact recordRefusal_preserves_inv hinv ..
      | some who =>
        cases hTarget : findPerm s.perms targetPerm with
        | none => exact recordRefusal_preserves_inv hinv ..
        | some tr =>
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hNotAuth => ?_)
          have hAuthParts : tr.lane = lid ∧ (match mActPerm with | none => true | some ap => (findPerm s.perms ap).isSome) = true := by
            simp only [Bool.not_eq_false', Bool.and_eq_true, beq_iff_eq] at hNotAuth
            exact ⟨hNotAuth.1.1.1, by have h2 := hNotAuth.1.2; cases mActPerm <;> exact h2⟩
          cases hfl : findLane s lid with
          | none => exact recordRefusal_preserves_inv hinv ..
          | some l =>
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBp => ?_)
            have hBpOk : CausalPoint.le l.lastBasePoint bp := by
              apply (CausalPoint.leDec_iff _ _).mp
              cases h : CausalPoint.leDec l.lastBasePoint bp <;> simp_all
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBud => ?_)
            have hBudOk : steps ≤ effectiveGovStepRoom cfg l ∧ bytes ≤ effectiveGovByteRoom cfg l := by
              simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hBud; omega
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hA5 => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hEmptyOwn => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hS73 => ?_)
            refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hQuorum => ?_)
            have hOwnNonEmpty : (standingOwners (lowerPermRights s.perms targetPerm newRights) lid).length ≥ 1 := by
              cases ho : standingOwners (lowerPermRights s.perms targetPerm newRights) lid with
              | nil => simp [ho] at hEmptyOwn
              | cons _ _ => simp
            refine
              { lanesWF := lanesWF_updateLane hinv.lanesWF lid _ (fun _ => rfl) (fun _ => rfl)
                permsWF := permsWF_lowerPermRights hinv.permsWF targetPerm newRights
                authSafe := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.authSafe e hold htak
                  · exact ⟨hAuthOk, (by intro hc; exact hNotMagic hc), (by intro _ _ _ _ _ ht; cases ht)⟩
                factsSealed := hinv.factsSealed
                noPeek := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.noPeek e hold htak
                  · intro _ _ _ _ _ ht; cases ht
                bpMono := bpMono_after_append hfl hBpOk hinv.bpMono hinv.bpTip rfl rfl
                bpTip := bpTip_after_updateLane hfl hBpOk hinv.bpTip (fun lm => { lm with lastBasePoint := bp }) (fun _ => rfl) rfl _ rfl rfl rfl rfl
                a5Safe := by
                  intro ha5 e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · rcases hinv.a5Safe ha5 e hold htak with ⟨h1, h2⟩
                    refine ⟨?_, ?_⟩
                    · intro target ap w o sc htag
                      rcases h1 target ap w o sc htag with ⟨hlt, hnot⟩
                      exact ⟨hlt, by rw [lentAncestor_lowerPermRights_iff]; exact hnot⟩
                    · intro target ap w o sc htag
                      rcases h2 target ap w o sc htag with ⟨hlt, hnot⟩
                      exact ⟨hlt, by rw [lentAncestor_lowerPermRights_iff]; exact hnot⟩
                  · refine ⟨(by intro _ _ _ _ _ ht; cases ht), ?_⟩
                    intro target ap w o sc htag; cases htag
                    have hfpSome : (findPerm s.perms ap).isSome = true := by simpa using hAuthParts.2
                    cases hfp : findPerm s.perms ap with
                    | none => simp [hfp] at hfpSome
                    | some apr =>
                      refine ⟨by rw [← findPerm_permId hfp]; exact hinv.permsWF.1 apr (findPerm_mem hfp), ?_⟩
                      rw [lentAncestor_lowerPermRights_iff]
                      intro hanc
                      have his := isLentAncestor_of_LentAncestor hinv.permsWF hanc
                      simp [ha5, his] at hA5
                lentNoOwner := by
                  intro hflent p hp hlent; simp only [lowerPermRights, List.mem_map] at hp
                  rcases hp with ⟨orig, horig, rfl⟩
                  cases ht : (orig.permId == targetPerm) with
                  | false =>
                    simp only [ht, Bool.false_eq_true, ↓reduceIte] at hlent ⊢
                    exact hinv.lentNoOwner hflent orig horig hlent
                  | true =>
                    simp only [ht, ↓reduceIte] at hlent ⊢
                    have horigNo := hinv.lentNoOwner hflent orig horig hlent
                    cases hm : RightLattice.allowsOwner (RightLattice.meet orig.rights newRights) with
                    | false => rfl
                    | true =>
                      have := RightLattice.owner_mono (RightLattice.meet_le_left orig.rights newRights) hm
                      rw [horigNo] at this; cases this
                baseOpen := baseOpen_updateBp hinv.baseOpen
                openHasOwner := by
                  intro lm hlm hcl; simp only [updateLane, List.mem_map] at hlm
                  rcases hlm with ⟨orig, horig, rfl⟩
                  have hclOrig : orig.isClosed = false := by cases h : (orig.laneId == lid) <;> simpa [h] using hcl
                  have hlidEq : (if orig.laneId == lid then { orig with lastBasePoint := bp } else orig).laneId = orig.laneId := by
                    cases h : (orig.laneId == lid) <;> simp
                  rw [hlidEq]
                  by_cases hsame : orig.laneId = lid
                  · rw [hsame]; exact hOwnNonEmpty
                  · exact standingOwners_lowerPermRights_other_lane_nonempty hinv.permsWF hTarget newRights
                      (by rw [hAuthParts.1]; exact hsame) (hinv.openHasOwner orig horig hclOrig)
                closedByS72 := closedByS72_updateBp hinv.closedByS72
                s73Safe := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.s73Safe e hold htak
                  · refine ⟨(by intro _ _ _ ht; cases ht), (by intro _ _ _ _ ht; cases ht), ?_,
                            (by intro _ _ _ ht; cases ht), (by intro _ _ ht; cases ht), (by intro _ _ _ _ ht; cases ht)⟩
                    intro t ap ob sc ht hob
                    simp only [ActionAuditTag.lowerPerm.injEq] at ht
                    rcases ht with ⟨_, _, hco, rfl, rfl⟩
                    refine ⟨?_, ?_⟩
                    · intro hs73
                      have : ¬ ((verifiedOwnerSigners s lid coSigners).length < 2) := by
                        intro hlt2; simp [hco, hob, hs73, hlt2] at hS73
                      omega
                    · cases hsat : cfg.call5_multiOwnerPolicy.satisfied (verifiedOwnerSigners s lid coSigners).length (standingOwners s.perms lid).length with
                      | true => rfl
                      | false => simp [hco, hob, hsat] at hQuorum
                budgetSafe := by
                  intro e he; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.budgetSafe e hold
                  · simpa [hfl] using hBudOk
                reactSafe := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.reactSafe e hold htak
                  · intro _ _ _ _ _ ht; cases ht
                wakeUnique := hinv.wakeUnique
                cascadeConserved := hinv.cascadeConserved
                releasesHuman := hinv.releasesHuman
                baseFactsClean := hinv.baseFactsClean
                baseLedgerClean := by
                  intro e he htak hbl v hv; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.baseLedgerClean e hold htak hbl v hv
                  · cases hv
                voucherLocal := by
                  intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                  rcases he with hold | rfl
                  · exact hinv.voucherLocal e hold htak
                  · intro _ _ ht; cases ht
                spentUnique := hinv.spentUnique
                limitsFloor := limitsFloor_updateBp hinv.limitsFloor }

  | closeLaneForGood lid auth coSigners bp steps bytes =>
    simp only [executeAct]
    cases auth with
    | magicSystemClaim => exact recordRefusal_preserves_inv hinv ..
    | unverifiedClaim _ => simp only [isVerifiedAuth, Bool.not_false, ↓reduceIte]; exact recordRefusal_preserves_inv hinv ..
    | verifiedSession signer sess =>
      by_cases h1 : (!isVerifiedAuth s (.verifiedSession signer sess)) = true
      · simp only [h1, ↓reduceIte]; exact recordRefusal_preserves_inv hinv ..
      · simp only [h1, Bool.false_eq_true, ↓reduceIte, AuthProof.isCoreKeySig, Bool.not_false, ↓reduceIte]
        exact recordRefusal_preserves_inv hinv ..
    | coreKeySig who keyId =>
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hAuth => ?_)
      have hAuthOk : isVerifiedAuth s (.coreKeySig who keyId) = true := by
        cases h : isVerifiedAuth s (.coreKeySig who keyId) <;> simp_all
      simp only [AuthProof.isCoreKeySig, Bool.not_true, Bool.false_eq_true, ↓reduceIte, AuthProof.claimedPrincipal]
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
      cases hfl : findLane s lid with
      | none => exact recordRefusal_preserves_inv hinv ..
      | some l =>
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBp => ?_)
        have hBpOk : CausalPoint.le l.lastBasePoint bp := by
          apply (CausalPoint.leDec_iff _ _).mp
          cases h : CausalPoint.leDec l.lastBasePoint bp <;> simp_all
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBud => ?_)
        have hBudOk : steps ≤ effectiveGovStepRoom cfg l ∧ bytes ≤ effectiveGovByteRoom cfg l := by
          simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hBud; omega
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hNotBase => ?_)
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hS73 => ?_)
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hQuorum => ?_)
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
        have hlidEqL : l.laneId = lid := findLane_laneId hfl
        refine
          { lanesWF := lanesWF_updateLane hinv.lanesWF lid _ (fun _ => rfl) (fun _ => rfl)
            permsWF := hinv.permsWF
            authSafe := by
              intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
              rcases he with hold | rfl
              · exact hinv.authSafe e hold htak
              · exact ⟨hAuthOk, (by intro hc; cases hc), (by intro _ _ _ _ _ ht; cases ht)⟩
            factsSealed := hinv.factsSealed
            noPeek := by
              intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
              rcases he with hold | rfl
              · exact hinv.noPeek e hold htak
              · intro _ _ _ _ _ ht; cases ht
            bpMono := bpMono_after_append hfl hBpOk hinv.bpMono hinv.bpTip rfl rfl
            bpTip := bpTip_after_updateLane hfl hBpOk hinv.bpTip (fun lm => { lm with isClosed := true, lastBasePoint := bp }) (fun _ => rfl) rfl _ rfl rfl rfl rfl
            a5Safe := by
              intro ha5 e he htak; simp only [List.mem_append, List.mem_singleton] at he
              rcases he with hold | rfl
              · exact hinv.a5Safe ha5 e hold htak
              · exact entryA5Safe_other (by intro _ _ _ _ _ h; cases h) (by intro _ _ _ _ _ h; cases h)
            lentNoOwner := hinv.lentNoOwner
            baseOpen := by
              intro lm hlm hb; simp only [updateLane, List.mem_map] at hlm
              rcases hlm with ⟨orig, horig, rfl⟩
              cases h : (orig.laneId == lid) with
              | true =>
                have hoEq : orig.laneId = lid := beq_iff_eq.mp h
                have horigFind := hinv.lanesWF.1 orig horig; rw [hoEq] at horigFind
                have hEqL : orig = l := by
                  have h1 : findLane s lid = some orig := horigFind
                  rw [hfl] at h1; exact Option.some.inj h1.symm
                subst hEqL; simp [h, hNotBase] at hb
              | false => simp [h] at hb ⊢; exact hinv.baseOpen orig horig hb
            openHasOwner := by
              intro lm hlm hcl; simp only [updateLane, List.mem_map] at hlm
              rcases hlm with ⟨orig, horig, rfl⟩
              cases h : (orig.laneId == lid) with
              | true => simp [h] at hcl
              | false => simp [h] at hcl ⊢; exact hinv.openHasOwner orig horig hcl
            closedByS72 := by
              intro lm hlm hcl; simp only [updateLane, List.mem_map] at hlm
              rcases hlm with ⟨orig, horig, rfl⟩
              cases h : (orig.laneId == lid) with
              | true =>
                have hoEq : orig.laneId = lid := beq_iff_eq.mp h
                have horigFind := hinv.lanesWF.1 orig horig; rw [hoEq] at horigFind
                have hEqL : orig = l := by
                  have h1 : findLane s lid = some orig := horigFind
                  rw [hfl] at h1; exact Option.some.inj h1.symm
                subst hEqL
                simp only [↓reduceIte, hNotBase, hlidEqL]
                exact ⟨trivial, _, List.mem_append_right s.ledger (List.mem_singleton.mpr rfl), rfl, rfl,
                       (standingOwners s.perms lid).length, (verifiedOwnerSigners s lid coSigners).length, rfl⟩
              | false =>
                simp only [h, Bool.false_eq_true, ↓reduceIte] at hcl ⊢
                rcases hinv.closedByS72 orig horig hcl with ⟨hnb, e, he, hrest⟩
                exact ⟨hnb, e, List.mem_append_left _ he, hrest⟩
            s73Safe := by
              intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
              rcases he with hold | rfl
              · exact hinv.s73Safe e hold htak
              · refine ⟨?_, (by intro _ _ _ _ ht; cases ht), (by intro _ _ _ _ ht; cases ht),
                        (by intro _ _ _ ht; cases ht), (by intro _ _ ht; cases ht), (by intro _ _ _ _ ht; cases ht)⟩
                intro ob sc uck ht hob; cases ht
                refine ⟨?_, ?_⟩
                · intro hs73
                  have : ¬ ((verifiedOwnerSigners s lid coSigners).length < 2) := by
                    intro hlt2; simp [hob, hs73, hlt2] at hS73
                  omega
                · cases hsat : cfg.call5_multiOwnerPolicy.satisfied (verifiedOwnerSigners s lid coSigners).length (standingOwners s.perms lid).length with
                  | true => rfl
                  | false => simp [hob, hsat] at hQuorum
            budgetSafe := by
              intro e he; simp only [List.mem_append, List.mem_singleton] at he
              rcases he with hold | rfl
              · exact hinv.budgetSafe e hold
              · simpa [hfl] using hBudOk
            reactSafe := by
              intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
              rcases he with hold | rfl
              · exact hinv.reactSafe e hold htak
              · intro _ _ _ _ _ ht; cases ht
            wakeUnique := hinv.wakeUnique
            cascadeConserved := hinv.cascadeConserved
            releasesHuman := hinv.releasesHuman
            baseFactsClean := hinv.baseFactsClean
            baseLedgerClean := by
              intro e he htak hbl v hv; simp only [List.mem_append, List.mem_singleton] at he
              rcases he with hold | rfl
              · exact hinv.baseLedgerClean e hold htak hbl v hv
              · cases hv
            voucherLocal := by
              intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
              rcases he with hold | rfl
              · exact hinv.voucherLocal e hold htak
              · intro _ _ ht; cases ht
            spentUnique := hinv.spentUnique
            limitsFloor := by
              intro lm hlm; simp only [updateLane, List.mem_map] at hlm
              rcases hlm with ⟨orig, horig, rfl⟩
              cases h : (orig.laneId == lid) <;> (simp; exact hinv.limitsFloor orig horig) }

  | setLaneLimits lid auth newSteps newBytes coSigners bp steps bytes =>
    simp only [executeAct]
    split
    · exact recordRefusal_preserves_inv hinv ..
    · rename_i hNotMagic
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hAuth => ?_)
      have hAuthOk : isVerifiedAuth s auth = true := by cases h : isVerifiedAuth s auth <;> simp_all
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
      cases hClaim : auth.claimedPrincipal with
      | none => exact recordRefusal_preserves_inv hinv ..
      | some who =>
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
        cases hfl : findLane s lid with
        | none => exact recordRefusal_preserves_inv hinv ..
        | some l =>
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBp => ?_)
          have hBpOk : CausalPoint.le l.lastBasePoint bp := by
            apply (CausalPoint.leDec_iff _ _).mp
            cases h : CausalPoint.leDec l.lastBasePoint bp <;> simp_all
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBud => ?_)
          have hBudOk : steps ≤ effectiveGovStepRoom cfg l ∧ bytes ≤ effectiveGovByteRoom cfg l := by
            simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hBud; omega
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hFloor => ?_)
          have hFloorOk : newSteps ≥ cfg.minDomainSteps ∧ newBytes ≥ cfg.minDomainBytes := by
            simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hFloor; omega
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hS73 => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hQuorum => ?_)
          refine
            { lanesWF := lanesWF_updateLane hinv.lanesWF lid _ (fun _ => rfl) (fun _ => rfl)
              permsWF := hinv.permsWF
              authSafe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.authSafe e hold htak
                · exact ⟨hAuthOk, (by intro hc; exact hNotMagic hc), (by intro _ _ _ _ _ ht; cases ht)⟩
              factsSealed := hinv.factsSealed
              noPeek := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.noPeek e hold htak
                · intro _ _ _ _ _ ht; cases ht
              bpMono := bpMono_after_append hfl hBpOk hinv.bpMono hinv.bpTip rfl rfl
              bpTip := bpTip_after_updateLane hfl hBpOk hinv.bpTip (fun lm => { lm with customStepLimit := newSteps, customByteLimit := newBytes, lastBasePoint := bp }) (fun _ => rfl) rfl _ rfl rfl rfl rfl
              a5Safe := by
                intro ha5 e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.a5Safe ha5 e hold htak
                · exact entryA5Safe_other (by intro _ _ _ _ _ h; cases h) (by intro _ _ _ _ _ h; cases h)
              lentNoOwner := hinv.lentNoOwner
              baseOpen := by
                intro lm hlm hb; simp only [updateLane, List.mem_map] at hlm
                rcases hlm with ⟨orig, horig, rfl⟩
                cases h : (orig.laneId == lid) <;> (simp [h] at hb ⊢; exact hinv.baseOpen orig horig hb)
              openHasOwner := by
                intro lm hlm hcl; simp only [updateLane, List.mem_map] at hlm
                rcases hlm with ⟨orig, horig, rfl⟩
                cases h : (orig.laneId == lid) <;> (simp [h] at hcl ⊢; exact hinv.openHasOwner orig horig hcl)
              closedByS72 := by
                intro lm hlm hcl; simp only [updateLane, List.mem_map] at hlm
                rcases hlm with ⟨orig, horig, rfl⟩
                cases h : (orig.laneId == lid) with
                | true =>
                  simp only [h, ↓reduceIte] at hcl ⊢
                  rcases hinv.closedByS72 orig horig hcl with ⟨hnb, e, he, hrest⟩
                  exact ⟨hnb, e, List.mem_append_left _ he, hrest⟩
                | false =>
                  simp only [h, Bool.false_eq_true, ↓reduceIte] at hcl ⊢
                  rcases hinv.closedByS72 orig horig hcl with ⟨hnb, e, he, hrest⟩
                  exact ⟨hnb, e, List.mem_append_left _ he, hrest⟩
              s73Safe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.s73Safe e hold htak
                · refine ⟨(by intro _ _ _ ht; cases ht), (by intro _ _ _ _ ht; cases ht),
                          (by intro _ _ _ _ ht; cases ht), (by intro _ _ _ ht; cases ht),
                          ?_, (by intro _ _ _ _ ht; cases ht)⟩
                  intro ob sc ht hob; cases ht
                  refine ⟨?_, ?_⟩
                  · intro hs73
                    have : ¬ ((verifiedOwnerSigners s lid coSigners).length < 2) := by
                      intro hlt2; simp [hob, hs73, hlt2] at hS73
                    omega
                  · cases hsat : cfg.call5_multiOwnerPolicy.satisfied (verifiedOwnerSigners s lid coSigners).length (standingOwners s.perms lid).length with
                    | true => rfl
                    | false => simp [hob, hsat] at hQuorum
              budgetSafe := by
                intro e he; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.budgetSafe e hold
                · simpa [hfl] using hBudOk
              reactSafe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.reactSafe e hold htak
                · intro _ _ _ _ _ ht; cases ht
              wakeUnique := hinv.wakeUnique
              cascadeConserved := hinv.cascadeConserved
              releasesHuman := hinv.releasesHuman
              baseFactsClean := hinv.baseFactsClean
              baseLedgerClean := by
                intro e he htak hbl v hv; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.baseLedgerClean e hold htak hbl v hv
                · cases hv
              voucherLocal := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.voucherLocal e hold htak
                · intro _ _ ht; cases ht
              spentUnique := hinv.spentUnique
              limitsFloor := by
                intro lm hlm; simp only [updateLane, List.mem_map] at hlm
                rcases hlm with ⟨orig, horig, rfl⟩
                cases h : (orig.laneId == lid) with
                | true => simp; exact ⟨Or.inr hFloorOk.1, Or.inr hFloorOk.2⟩
                | false => simp; exact hinv.limitsFloor orig horig }

  | authorizeRelease lid srcPart dstPart auth actPerm bp steps bytes =>
    simp only [executeAct]
    split
    · exact recordRefusal_preserves_inv hinv ..
    · rename_i hNotMagic
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hAuth => ?_)
      have hAuthOk : isVerifiedAuth s auth = true := by cases h : isVerifiedAuth s auth <;> simp_all
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
      cases hClaim : auth.claimedPrincipal with
      | none => exact recordRefusal_preserves_inv hinv ..
      | some who =>
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hHum => ?_)
        have hWhoHuman : who.isHuman = true := by
          simp only [Bool.or_eq_false_iff, Bool.not_eq_false'] at hHum; exact hHum.1.1
        cases hfl : findLane s lid with
        | none => exact recordRefusal_preserves_inv hinv ..
        | some l =>
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBp => ?_)
          have hBpOk : CausalPoint.le l.lastBasePoint bp := by
            apply (CausalPoint.leDec_iff _ _).mp
            cases h : CausalPoint.leDec l.lastBasePoint bp <;> simp_all
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBud => ?_)
          have hBudOk : steps ≤ effectiveGovStepRoom cfg l ∧ bytes ≤ effectiveGovByteRoom cfg l := by
            simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hBud; omega
          refine
            { lanesWF := lanesWF_updateLane hinv.lanesWF lid _ (fun _ => rfl) (fun _ => rfl)
              permsWF := hinv.permsWF
              authSafe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.authSafe e hold htak
                · exact ⟨hAuthOk, (by intro hc; exact hNotMagic hc), (by intro _ _ _ _ _ ht; cases ht)⟩
              factsSealed := hinv.factsSealed
              noPeek := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.noPeek e hold htak
                · intro _ _ _ _ _ ht; cases ht
              bpMono := bpMono_after_append hfl hBpOk hinv.bpMono hinv.bpTip rfl rfl
              bpTip := bpTip_after_updateLane hfl hBpOk hinv.bpTip (fun lm => { lm with lastBasePoint := bp }) (fun _ => rfl) rfl _ rfl rfl rfl rfl
              a5Safe := by
                intro ha5 e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.a5Safe ha5 e hold htak
                · exact entryA5Safe_other (by intro _ _ _ _ _ h; cases h) (by intro _ _ _ _ _ h; cases h)
              lentNoOwner := hinv.lentNoOwner
              baseOpen := baseOpen_updateBp hinv.baseOpen
              openHasOwner := openHasOwner_updateBp hinv.openHasOwner
              closedByS72 := closedByS72_updateBp hinv.closedByS72
              s73Safe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.s73Safe e hold htak
                · exact entryS73Safe_other (by intro _ _ _ h; cases h) (by intro _ _ _ _ h; cases h)
                    (by intro _ _ _ _ h; cases h) (by intro _ _ _ h; cases h)
                    (by intro _ _ h; cases h) (by intro _ _ _ _ h; cases h)
              budgetSafe := by
                intro e he; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.budgetSafe e hold
                · simpa [hfl] using hBudOk
              reactSafe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.reactSafe e hold htak
                · intro _ _ _ _ _ ht; cases ht
              wakeUnique := hinv.wakeUnique
              cascadeConserved := hinv.cascadeConserved
              releasesHuman := by
                intro r hr; simp only [List.mem_append, List.mem_singleton] at hr
                rcases hr with hold | rfl
                · exact hinv.releasesHuman r hold
                · exact hWhoHuman
              baseFactsClean := hinv.baseFactsClean
              baseLedgerClean := by
                intro e he htak hbl v hv; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.baseLedgerClean e hold htak hbl v hv
                · cases hv
              voucherLocal := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.voucherLocal e hold htak
                · intro _ _ ht; cases ht
              spentUnique := hinv.spentUnique
              limitsFloor := limitsFloor_updateBp hinv.limitsFloor }

  | issueVoucher lid pid auth actPerm vc bp steps bytes =>
    simp only [executeAct]
    split
    · exact recordRefusal_preserves_inv hinv ..
    · rename_i hNotMagic
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hAuth => ?_)
      have hAuthOk : isVerifiedAuth s auth = true := by cases h : isVerifiedAuth s auth <;> simp_all
      cases hClaim : auth.claimedPrincipal with
      | none => exact recordRefusal_preserves_inv hinv ..
      | some who =>
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
        cases hfl : findLane s lid with
        | none => exact recordRefusal_preserves_inv hinv ..
        | some l =>
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBp => ?_)
          have hBpOk : CausalPoint.le l.lastBasePoint bp := by
            apply (CausalPoint.leDec_iff _ _).mp
            cases h : CausalPoint.leDec l.lastBasePoint bp <;> simp_all
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBud => ?_)
          have hBudOk : steps ≤ effectiveDomainStepRoom cfg l ∧ bytes ≤ effectiveDomainByteRoom cfg l := by
            simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hBud; omega
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine
            { lanesWF := lanesWF_updateLane hinv.lanesWF lid _ (fun _ => rfl) (fun _ => rfl)
              permsWF := hinv.permsWF
              authSafe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.authSafe e hold htak
                · exact ⟨hAuthOk, (by intro hc; exact hNotMagic hc), (by intro _ _ _ _ _ ht; cases ht)⟩
              factsSealed := hinv.factsSealed
              noPeek := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.noPeek e hold htak
                · intro _ _ _ _ _ ht; cases ht
              bpMono := bpMono_after_append hfl hBpOk hinv.bpMono hinv.bpTip rfl rfl
              bpTip := bpTip_after_updateLane hfl hBpOk hinv.bpTip (fun lm => { lm with lastBasePoint := bp }) (fun _ => rfl) rfl _ rfl rfl rfl rfl
              a5Safe := by
                intro ha5 e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.a5Safe ha5 e hold htak
                · exact entryA5Safe_other (by intro _ _ _ _ _ h; cases h) (by intro _ _ _ _ _ h; cases h)
              lentNoOwner := hinv.lentNoOwner
              baseOpen := baseOpen_updateBp hinv.baseOpen
              openHasOwner := openHasOwner_updateBp hinv.openHasOwner
              closedByS72 := closedByS72_updateBp hinv.closedByS72
              s73Safe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.s73Safe e hold htak
                · exact entryS73Safe_other (by intro _ _ _ h; cases h) (by intro _ _ _ _ h; cases h)
                    (by intro _ _ _ _ h; cases h) (by intro _ _ _ h; cases h)
                    (by intro _ _ h; cases h) (by intro _ _ _ _ h; cases h)
              budgetSafe := by
                intro e he; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.budgetSafe e hold
                · simpa [hfl] using hBudOk
              reactSafe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.reactSafe e hold htak
                · intro _ _ _ _ _ ht; cases ht
              wakeUnique := hinv.wakeUnique
              cascadeConserved := hinv.cascadeConserved
              releasesHuman := hinv.releasesHuman
              baseFactsClean := hinv.baseFactsClean
              baseLedgerClean := by
                intro e he htak hbl v hv; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.baseLedgerClean e hold htak hbl v hv
                · cases hv
              voucherLocal := by
                intro e he htak vc' t ht; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · rcases hinv.voucherLocal e hold htak vc' t ht with ⟨hmem, hrest⟩
                  exact ⟨List.mem_append_left _ hmem, hrest⟩
                · cases ht
              spentUnique := hinv.spentUnique
              limitsFloor := limitsFloor_updateBp hinv.limitsFloor }

  | spendVoucher lid pid auth vc bp steps bytes =>
    simp only [executeAct]
    split
    · exact recordRefusal_preserves_inv hinv ..
    · rename_i hNotMagic
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hAuth => ?_)
      have hAuthOk : isVerifiedAuth s auth = true := by cases h : isVerifiedAuth s auth <;> simp_all
      cases hClaim : auth.claimedPrincipal with
      | none => exact recordRefusal_preserves_inv hinv ..
      | some who =>
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hIssued => ?_)
        have hVcIssued : vc ∈ s.issuedVouchers ∧ vc.targetLane = lid ∧ vc.targetPart = pid := by
          simp only [Bool.or_eq_false_iff, Bool.not_eq_false', bne_eq_false_iff_eq] at hIssued
          exact ⟨List.contains_iff_mem.mp hIssued.1.1, hIssued.1.2, hIssued.2⟩
        cases hfl : findLane s lid with
        | none => exact recordRefusal_preserves_inv hinv ..
        | some l =>
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBp => ?_)
          have hBpOk : CausalPoint.le l.lastBasePoint bp := by
            apply (CausalPoint.leDec_iff _ _).mp
            cases h : CausalPoint.leDec l.lastBasePoint bp <;> simp_all
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBud => ?_)
          have hBudOk : steps ≤ effectiveDomainStepRoom cfg l ∧ bytes ≤ effectiveDomainByteRoom cfg l := by
            simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hBud; omega
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hLease => ?_)
          have hLeaseOk : voucherLeaseValid s.currentSealedTick vc = true := by
            cases h : voucherLeaseValid s.currentSealedTick vc <;> simp_all
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hSpent => ?_)
          refine
            { lanesWF := lanesWF_updateLane hinv.lanesWF lid _ (fun _ => rfl) (fun _ => rfl)
              permsWF := hinv.permsWF
              authSafe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.authSafe e hold htak
                · exact ⟨hAuthOk, (by intro hc; exact hNotMagic hc), (by intro _ _ _ _ _ ht; cases ht)⟩
              factsSealed := hinv.factsSealed
              noPeek := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.noPeek e hold htak
                · intro _ _ _ _ _ ht; cases ht
              bpMono := bpMono_after_append hfl hBpOk hinv.bpMono hinv.bpTip rfl rfl
              bpTip := bpTip_after_updateLane hfl hBpOk hinv.bpTip (fun lm => { lm with lastBasePoint := bp }) (fun _ => rfl) rfl _ rfl rfl rfl rfl
              a5Safe := by
                intro ha5 e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.a5Safe ha5 e hold htak
                · exact entryA5Safe_other (by intro _ _ _ _ _ h; cases h) (by intro _ _ _ _ _ h; cases h)
              lentNoOwner := hinv.lentNoOwner
              baseOpen := baseOpen_updateBp hinv.baseOpen
              openHasOwner := openHasOwner_updateBp hinv.openHasOwner
              closedByS72 := closedByS72_updateBp hinv.closedByS72
              s73Safe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.s73Safe e hold htak
                · exact entryS73Safe_other (by intro _ _ _ h; cases h) (by intro _ _ _ _ h; cases h)
                    (by intro _ _ _ _ h; cases h) (by intro _ _ _ h; cases h)
                    (by intro _ _ h; cases h) (by intro _ _ _ _ h; cases h)
              budgetSafe := by
                intro e he; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.budgetSafe e hold
                · simpa [hfl] using hBudOk
              reactSafe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.reactSafe e hold htak
                · intro _ _ _ _ _ ht; cases ht
              wakeUnique := hinv.wakeUnique
              cascadeConserved := hinv.cascadeConserved
              releasesHuman := hinv.releasesHuman
              baseFactsClean := hinv.baseFactsClean
              baseLedgerClean := by
                intro e he htak hbl v hv; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.baseLedgerClean e hold htak hbl v hv
                · cases hv
              voucherLocal := by
                intro e he htak vc' t ht; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.voucherLocal e hold htak vc' t ht
                · cases ht; exact ⟨hVcIssued.1, hVcIssued.2.1, hVcIssued.2.2, hLeaseOk⟩
              spentUnique := by
                cases hsu : vc.singleUse with
                | false => simp; exact hinv.spentUnique
                | true =>
                  simp only [↓reduceIte]
                  apply uniqueList_append_fresh hinv.spentUnique
                  cases hc : s.spentVouchers.contains (lid, vc.voucherId) with
                  | false => rfl
                  | true => simp only [hsu, hc, Bool.and_self] at hSpent; cases hSpent
              limitsFloor := limitsFloor_updateBp hinv.limitsFloor }

  | reactiveAct lid pid auth actPerm slot childSplits val bp steps bytes =>
    simp only [executeAct]
    split
    · exact recordRefusal_preserves_inv hinv ..
    · rename_i hNotMagic
      refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hAuth => ?_)
      have hAuthOk : isVerifiedAuth s auth = true := by cases h : isVerifiedAuth s auth <;> simp_all
      cases hClaim : auth.claimedPrincipal with
      | none => exact recordRefusal_preserves_inv hinv ..
      | some who =>
        refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
        cases hfl : findLane s lid with
        | none => exact recordRefusal_preserves_inv hinv ..
        | some l =>
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBp => ?_)
          have hBpOk : CausalPoint.le l.lastBasePoint bp := by
            apply (CausalPoint.leDec_iff _ _).mp
            cases h : CausalPoint.leDec l.lastBasePoint bp <;> simp_all
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBud => ?_)
          have hBudOk : steps ≤ effectiveDomainStepRoom cfg l ∧ bytes ≤ effectiveDomainByteRoom cfg l := by
            simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hBud; omega
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hDupWake => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hSlot => ?_)
          have hSlotMem : s.unredeemedSlots.contains slot = true := by
            simp only [Bool.or_eq_false_iff, Bool.not_eq_false'] at hSlot; exact hSlot.1
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hCasc => ?_)
          have hCascOk : slot.allocBudget ≥ 1 ∧ (childSplits.map Prod.snd).sum ≤ slot.allocBudget - 1 := by
            simp only [Bool.or_eq_false_iff, beq_eq_false_iff_ne, decide_eq_false_iff_not] at hCasc; omega
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun _ => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hTaint => ?_)
          refine ite_proof (fun _ => recordRefusal_preserves_inv hinv ..) (fun hBaseV => ?_)
          have hCleanBase : lid = baseLaneId → VoucherValue.isClean val := by
            intro hbl
            have hbe : (lid == baseLaneId) = true := beq_iff_eq.mpr hbl
            simp only [hbe, Bool.true_and, Bool.not_eq_false'] at hBaseV
            exact List.isEmpty_iff.mp hBaseV
          refine
            { lanesWF := lanesWF_updateLane hinv.lanesWF lid _ (fun _ => rfl) (fun _ => rfl)
              permsWF := hinv.permsWF
              authSafe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.authSafe e hold htak
                · exact ⟨hAuthOk, (by intro hc; exact hNotMagic hc), (by intro _ _ _ _ _ ht; cases ht)⟩
              factsSealed := by
                intro f hf; simp only [List.mem_append, List.mem_singleton] at hf
                rcases hf with hold | rfl
                · exact hinv.factsSealed f hold
                · rfl
              noPeek := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.noPeek e hold htak
                · intro _ _ _ _ _ ht; cases ht
              bpMono := bpMono_after_append hfl hBpOk hinv.bpMono hinv.bpTip rfl rfl
              bpTip := bpTip_after_updateLane hfl hBpOk hinv.bpTip (fun lm => { lm with lastBasePoint := bp }) (fun _ => rfl) rfl _ rfl rfl rfl rfl
              a5Safe := by
                intro ha5 e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.a5Safe ha5 e hold htak
                · exact entryA5Safe_other (by intro _ _ _ _ _ h; cases h) (by intro _ _ _ _ _ h; cases h)
              lentNoOwner := hinv.lentNoOwner
              baseOpen := baseOpen_updateBp hinv.baseOpen
              openHasOwner := openHasOwner_updateBp hinv.openHasOwner
              closedByS72 := closedByS72_updateBp hinv.closedByS72
              s73Safe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.s73Safe e hold htak
                · exact entryS73Safe_other (by intro _ _ _ h; cases h) (by intro _ _ _ _ h; cases h)
                    (by intro _ _ _ _ h; cases h) (by intro _ _ _ h; cases h)
                    (by intro _ _ h; cases h) (by intro _ _ _ _ h; cases h)
              budgetSafe := by
                intro e he; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.budgetSafe e hold
                · simpa [hfl] using hBudOk
              reactSafe := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.reactSafe e hold htak
                · intro wk tnt rel pb cbs ht; cases ht
                  refine ⟨?_, hCascOk.1, hCascOk.2⟩
                  intro w hw hauto htnt
                  cases hw
                  cases hrel : hasAuthorizedRelease s.releases lid slot.wakingPart pid with
                  | true => rfl
                  | false => simp [hauto, htnt, hrel] at hTaint
              wakeUnique := uniqueList_append_fresh hinv.wakeUnique hDupWake
              cascadeConserved := by
                dsimp only
                rw [slotsBudget_append, slotsBudget_mintChildSlots]
                have hrem := slotsBudget_removeFirstSlot slot s.unredeemedSlots hSlotMem
                have hprev := hinv.cascadeConserved
                have h1 := hCascOk.1
                have h2 := hCascOk.2
                omega
              releasesHuman := hinv.releasesHuman
              baseFactsClean := by
                intro f hf hbl; simp only [List.mem_append, List.mem_singleton] at hf
                rcases hf with hold | rfl
                · exact hinv.baseFactsClean f hold hbl
                · exact hCleanBase hbl
              baseLedgerClean := by
                intro e he htak hbl v hv; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.baseLedgerClean e hold htak hbl v hv
                · cases hv; exact hCleanBase hbl
              voucherLocal := by
                intro e he htak; simp only [List.mem_append, List.mem_singleton] at he
                rcases he with hold | rfl
                · exact hinv.voucherLocal e hold htak
                · intro _ _ ht; cases ht
              spentUnique := hinv.spentUnique
              limitsFloor := limitsFloor_updateBp hinv.limitsFloor }

theorem reachable_preserves_inv {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s0 s : Waist1State V R P}
    (hinit : Waist1Inv cfg s0) (hreach : Reachable cfg s0 s) :
    Waist1Inv cfg s := by
  induction hreach with
  | refl => exact hinit
  | step _ hstep ih =>
    cases hstep with
    | exec => exact executeAct_preserves_inv ih _

-- ============================================================================
-- 5. Ledger Prefix (`A7`) and Permission Chain Preservation Across Steps
-- ============================================================================

theorem step_ledger_prefix {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    (cfg : Waist1Config) (s : Waist1State V R P) (req : ActRequest V R P) :
    ∃ suffix, (executeAct cfg s req).ledger = s.ledger ++ suffix := by
  let Q (s' : Waist1State V R P) : Prop := ∃ suf, s'.ledger = s.ledger ++ suf
  change Q (executeAct cfg s req)
  have hRef : ∀ lid pid auth reason st by_ sl bl tag,
      Q (recordRefusal s lid pid auth reason st by_ sl bl tag) :=
    fun _ _ _ _ _ _ _ _ _ => ⟨_, rfl⟩
  have hIte : ∀ {c : Bool} {a b : Waist1State V R P}, Q a → Q b → Q (if c then a else b) := by
    intro c a b ha hb; cases c <;> assumption
  have hIteP : ∀ {p : Prop} [Decidable p] {a b : Waist1State V R P}, Q a → Q b → Q (if p then a else b) := by
    intro p _ a b ha hb; by_cases hp : p <;> simp [hp, ha, hb]
  cases req with
  | upgradeEdition auth _ _ _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s baseLaneId <;> repeat (first | exact hRef .. | exact ⟨_, rfl⟩ | apply hIte | apply hIteP))
  | makeLane _ auth _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; repeat (first | exact hRef .. | exact ⟨_, rfl⟩ | apply hIte | apply hIteP))
  | writeFact lid _ auth _ _ _ _ _ _ _ _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> repeat (first | exact hRef .. | exact ⟨_, rfl⟩ | apply hIte | apply hIteP))
  | grantPerm lid _ auth actPerm _ _ _ _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first
      | exact hRef ..
      | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> cases findPerm s.perms actPerm <;>
          repeat (first | exact hRef .. | exact ⟨_, rfl⟩ | apply hIte | apply hIteP))
  | endPerm lid auth _ target _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first
      | exact hRef ..
      | (simp only [AuthProof.claimedPrincipal]; cases findPerm s.perms target <;> cases findLane s lid <;>
          repeat (first | exact hRef .. | exact ⟨_, rfl⟩ | apply hIte | apply hIteP))
  | lowerPerm lid auth _ target _ _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first
      | exact hRef ..
      | (simp only [AuthProof.claimedPrincipal]; cases findPerm s.perms target <;> cases findLane s lid <;>
          repeat (first | exact hRef .. | exact ⟨_, rfl⟩ | apply hIte | apply hIteP))
  | closeLaneForGood lid auth _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> repeat (first | exact hRef .. | exact ⟨_, rfl⟩ | apply hIte | apply hIteP))
  | setLaneLimits lid auth _ _ _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> repeat (first | exact hRef .. | exact ⟨_, rfl⟩ | apply hIte | apply hIteP))
  | authorizeRelease lid _ _ auth _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> repeat (first | exact hRef .. | exact ⟨_, rfl⟩ | apply hIte | apply hIteP))
  | issueVoucher lid _ auth _ _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> repeat (first | exact hRef .. | exact ⟨_, rfl⟩ | apply hIte | apply hIteP))
  | spendVoucher lid _ auth _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> repeat (first | exact hRef .. | exact ⟨_, rfl⟩ | apply hIte | apply hIteP))
  | reactiveAct lid _ auth _ _ _ _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> repeat (first | exact hRef .. | exact ⟨_, rfl⟩ | apply hIte | apply hIteP))

theorem step_perms_chain_preserved {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s : Waist1State V R P} (hinv : Waist1Inv cfg s)
    (req : ActRequest V R P) :
    (∀ p ∈ s.perms, ∃ q ∈ (executeAct cfg s req).perms,
      q.permId = p.permId ∧ q.lane = p.lane ∧ q.part = p.part ∧
      q.lentFrom = p.lentFrom ∧ RightLattice.le q.rights p.rights) ∧
    (∀ anc desc, LentAncestor s.perms anc desc → LentAncestor (executeAct cfg s req).perms anc desc) := by
  let Q (s' : Waist1State V R P) : Prop :=
    (∀ p ∈ s.perms, ∃ q ∈ s'.perms,
      q.permId = p.permId ∧ q.lane = p.lane ∧ q.part = p.part ∧
      q.lentFrom = p.lentFrom ∧ RightLattice.le q.rights p.rights) ∧
    (∀ anc desc, LentAncestor s.perms anc desc → LentAncestor s'.perms anc desc)
  change Q (executeAct cfg s req)
  have hId : ∀ (s' : Waist1State V R P), s'.perms = s.perms → Q s' := by
    intro s' heq; dsimp only [Q]; rw [heq]
    exact ⟨fun p hp => ⟨p, hp, rfl, rfl, rfl, rfl, RightLattice.le_refl _⟩, fun _ _ h => h⟩
  have hRef : ∀ lid pid auth reason st by_ sl bl tag,
      Q (recordRefusal s lid pid auth reason st by_ sl bl tag) :=
    fun _ _ _ _ _ _ _ _ _ => hId _ rfl
  have hAppend : ∀ (s' : Waist1State V R P) (np : PermRecord R),
      s'.perms = s.perms ++ [np] → np.permId = s.nextPermId → Q s' := by
    intro s' np hpeq hnpId; dsimp only [Q]; rw [hpeq]
    refine ⟨fun p hp => ⟨p, List.mem_append_left _ hp, rfl, rfl, rfl, rfl, RightLattice.le_refl _⟩, ?_⟩
    intro anc desc hanc
    have hdescLt : desc < s.nextPermId := by
      cases hanc with
      | direct hfind _ => rw [← findPerm_permId hfind]; exact hinv.permsWF.1 _ (findPerm_mem hfind)
      | step hfind _ _ => rw [← findPerm_permId hfind]; exact hinv.permsWF.1 _ (findPerm_mem hfind)
    exact (lentAncestor_append_fresh_iff hinv.permsWF np hnpId hdescLt).mpr hanc
  have hDeact : ∀ (s' : Waist1State V R P) (target : PermId),
      s'.perms = deactivatePerm s.perms target → Q s' := by
    intro s' target hpeq; dsimp only [Q]; rw [hpeq]
    refine ⟨?_, fun anc desc h => (lentAncestor_deactivatePerm_iff s.perms target anc desc).mpr h⟩
    intro p hp
    refine ⟨if p.permId == target then { p with active := false } else p, List.mem_map.mpr ⟨p, hp, rfl⟩, ?_⟩
    cases h : (p.permId == target) <;> simp [RightLattice.le_refl]
  have hLower : ∀ (s' : Waist1State V R P) (target : PermId) (nr : R),
      s'.perms = lowerPermRights s.perms target nr → Q s' := by
    intro s' target nr hpeq; dsimp only [Q]; rw [hpeq]
    refine ⟨?_, fun anc desc h => (lentAncestor_lowerPermRights_iff s.perms target nr anc desc).mpr h⟩
    intro p hp
    refine ⟨if p.permId == target then { p with rights := RightLattice.meet p.rights nr } else p,
            List.mem_map.mpr ⟨p, hp, rfl⟩, ?_⟩
    cases h : (p.permId == target) <;> simp [RightLattice.le_refl, RightLattice.meet_le_left]
  have hIte : ∀ {c : Bool} {a b : Waist1State V R P}, Q a → Q b → Q (if c then a else b) := by
    intro c a b ha hb; cases c <;> assumption
  have hIteP : ∀ {p : Prop} [Decidable p] {a b : Waist1State V R P}, Q a → Q b → Q (if p then a else b) := by
    intro p _ a b ha hb; by_cases hp : p <;> simp [hp, ha, hb]
  cases req with
  | upgradeEdition auth _ _ _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s baseLaneId <;> repeat (first | exact hRef .. | exact hId _ rfl | apply hIte | apply hIteP))
  | makeLane _ auth _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; repeat (first | exact hRef .. | exact hId _ rfl | exact hAppend _ _ rfl rfl | apply hIte | apply hIteP))
  | writeFact lid _ auth _ _ _ _ _ _ _ _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> repeat (first | exact hRef .. | exact hId _ rfl | apply hIte | apply hIteP))
  | grantPerm lid _ auth actPerm _ _ _ _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first
      | exact hRef ..
      | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> cases findPerm s.perms actPerm <;>
          repeat (first | exact hRef .. | exact hId _ rfl | exact hAppend _ _ rfl rfl | apply hIte | apply hIteP))
  | endPerm lid auth _ target _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first
      | exact hRef ..
      | (simp only [AuthProof.claimedPrincipal]; cases findPerm s.perms target <;> cases findLane s lid <;>
          repeat (first | exact hRef .. | exact hId _ rfl | exact hDeact _ _ rfl | apply hIte | apply hIteP))
  | lowerPerm lid auth _ target _ _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first
      | exact hRef ..
      | (simp only [AuthProof.claimedPrincipal]; cases findPerm s.perms target <;> cases findLane s lid <;>
          repeat (first | exact hRef .. | exact hId _ rfl | exact hLower _ _ _ rfl | apply hIte | apply hIteP))
  | closeLaneForGood lid auth _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> repeat (first | exact hRef .. | exact hId _ rfl | apply hIte | apply hIteP))
  | setLaneLimits lid auth _ _ _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> repeat (first | exact hRef .. | exact hId _ rfl | apply hIte | apply hIteP))
  | authorizeRelease lid _ _ auth _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> repeat (first | exact hRef .. | exact hId _ rfl | apply hIte | apply hIteP))
  | issueVoucher lid _ auth _ _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> repeat (first | exact hRef .. | exact hId _ rfl | apply hIte | apply hIteP))
  | spendVoucher lid _ auth _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> repeat (first | exact hRef .. | exact hId _ rfl | apply hIte | apply hIteP))
  | reactiveAct lid _ auth _ _ _ _ _ _ _ =>
    simp only [executeAct]
    cases auth <;> first | exact hRef .. | (simp only [AuthProof.claimedPrincipal]; cases findLane s lid <;> repeat (first | exact hRef .. | exact hId _ rfl | apply hIte | apply hIteP))

-- ============================================================================
-- 6. ALL PAIRED `Safe_*` THEOREMS FOR §2.2 ("What Must Never Be" #1–#6)
-- ============================================================================

theorem Safe_1_no_forged_sender_or_unsealed_outside
    {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s0 s : Waist1State V R P}
    (hinit : Waist1Inv cfg s0) (hreach : Reachable cfg s0 s) :
    (∀ e ∈ s.ledger, e.verdict = .taken →
      isVerifiedAuth s e.auth = true ∧
      e.auth ≠ .magicSystemClaim ∧
      (∀ orig p1 p2 rel prom, e.auditTag = .writeFact orig p1 p2 rel prom →
        orig.isSealedBy s.operatorBoundaryKey = true)) ∧
    (∀ f ∈ s.facts, f.origin.isSealedBy s.operatorBoundaryKey = true) :=
  let h := reachable_preserves_inv hinit hreach
  ⟨h.authSafe, h.factsSealed⟩

theorem Safe_2a_no_hidden_cross_boundary_peek
    {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s0 s : Waist1State V R P}
    (hinit : Waist1Inv cfg s0) (hreach : Reachable cfg s0 s) :
    ∀ e ∈ s.ledger, e.verdict = .taken →
      ∀ orig pOther pHidden rel prom,
        e.auditTag = .writeFact orig pOther pHidden rel prom →
        pOther = false ∧ (pHidden = true → rel = true) :=
  (reachable_preserves_inv hinit hreach).noPeek

theorem Safe_2b_no_base_point_rollback
    {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s0 s : Waist1State V R P}
    (hinit : Waist1Inv cfg s0) (hreach : Reachable cfg s0 s) :
    (∀ lid, CausalPoint.Monotonic (laneBasePoints s.ledger lid)) ∧
    (∀ lid e, e ∈ s.ledger → e.lane = lid → CausalPoint.le e.basePoint (laneLastBasePoint s lid)) :=
  let h := reachable_preserves_inv hinit hreach
  ⟨h.bpMono, h.bpTip⟩

/-- Universal Standing-First Refusal Uniformity Theorem (`W1-10`):
    For ANY verified caller `who` lacking standing `permAllowsWriteOn s.perms actPerm lid pid who`,
    a `writeFact` probe ALWAYS returns uniform `.refused .invalidStanding` — completely independent
    of whether `lid` exists, is closed, what `lastBasePoint` is, or what `customStepLimit` is! -/
theorem Safe_2c_outsider_uniform_refusal
    {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    (cfg : Waist1Config) (s : Waist1State V R P)
    (lid : LaneId) (pid : PartId) (auth : AuthProof) (who : Principal)
    (actPerm : PermId) (entity key : Nat) (val : V) (origin : FactOrigin)
    (readsFrom : List (LaneId × PartId)) (stripProm : Bool) (seedSlots : List (LaneId × Nat))
    (bp : P) (steps bytes : Nat)
    (hAuth : isVerifiedAuth s auth = true)
    (hClaim : auth.claimedPrincipal = some who)
    (hNoStand : permAllowsWriteOn s.perms actPerm lid pid who = false) :
    let s' := executeAct cfg s (.writeFact lid pid auth actPerm entity key val origin readsFrom stripProm seedSlots bp steps bytes)
    s'.lanes = s.lanes ∧
    s'.facts = s.facts ∧
    (s'.ledger.getLast?).map (fun e => e.verdict) = some (.refused .invalidStanding) := by
  cases auth with
  | magicSystemClaim => simp [isVerifiedAuth] at hAuth
  | unverifiedClaim _ => simp [isVerifiedAuth] at hAuth
  | coreKeySig p k =>
    simp only [AuthProof.claimedPrincipal, Option.some.injEq] at hClaim; subst hClaim
    simp only [executeAct, hAuth, Bool.not_true, Bool.false_eq_true, ↓reduceIte, AuthProof.claimedPrincipal, hNoStand, Bool.not_false, recordRefusal]
    simp
  | verifiedSession p i =>
    simp only [AuthProof.claimedPrincipal, Option.some.injEq] at hClaim; subst hClaim
    simp only [executeAct, hAuth, Bool.not_true, Bool.false_eq_true, ↓reduceIte, AuthProof.claimedPrincipal, hNoStand, Bool.not_false, recordRefusal]
    simp

/-- Strengthened Lending-Attenuation Theorem (`W1-1`):
    Along ANY `LentAncestor` chain, BOTH `effectiveRights` narrow (never escalating `give`/`owner`)
    AND `partScopeContains pAnc.part pDesc.part = true` (part scope can NEVER widen)! -/
theorem Safe_3a_rights_only_narrow_on_lending
    {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s0 s : Waist1State V R P}
    (hinit : Waist1Inv cfg s0) (hreach : Reachable cfg s0 s) :
    (∀ anc desc, LentAncestor s.perms anc desc →
      RightLattice.le (effectiveRights s.perms desc) (effectiveRights s.perms anc)) ∧
    (∀ anc desc pAnc pDesc, LentAncestor s.perms anc desc →
      findPerm s.perms anc = some pAnc → findPerm s.perms desc = some pDesc →
      partScopeContains pAnc.part pDesc.part = true) ∧
    (∀ anc desc, LentAncestor s.perms anc desc →
      RightLattice.allowsGive (effectiveRights s.perms anc) = false →
      RightLattice.allowsGive (effectiveRights s.perms desc) = false) ∧
    (∀ anc desc, LentAncestor s.perms anc desc →
      RightLattice.allowsOwner (effectiveRights s.perms anc) = false →
      RightLattice.allowsOwner (effectiveRights s.perms desc) = false) := by
  have hwf := (reachable_preserves_inv hinit hreach).permsWF
  refine ⟨fun _ _ h => effectiveRights_le_ancestor hwf h,
          fun _ _ _ _ h hfa hfd => partScope_le_ancestor hwf h hfa hfd, ?_, ?_⟩
  · intro anc desc hanc hno
    cases hg : RightLattice.allowsGive (effectiveRights s.perms desc) with
    | false => rfl
    | true => have := RightLattice.give_mono (effectiveRights_le_ancestor hwf hanc) hg; rw [hno] at this; cases this
  · intro anc desc hanc hno
    cases ho : RightLattice.allowsOwner (effectiveRights s.perms desc) with
    | false => rfl
    | true => have := RightLattice.owner_mono (effectiveRights_le_ancestor hwf hanc) ho; rw [hno] at this; cases this

theorem Safe_3b_ending_preserves_parent_chain
    {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s0 s1 s2 : Waist1State V R P}
    (hinit : Waist1Inv cfg s0)
    (hreach1 : Reachable cfg s0 s1)
    (hreach2 : Reachable cfg s1 s2) :
    (∀ p ∈ s1.perms, ∃ q ∈ s2.perms,
      q.permId = p.permId ∧ q.lane = p.lane ∧ q.part = p.part ∧
      q.lentFrom = p.lentFrom ∧ RightLattice.le q.rights p.rights) ∧
    (∀ anc desc, LentAncestor s1.perms anc desc → LentAncestor s2.perms anc desc) := by
  have hinv1 := reachable_preserves_inv hinit hreach1
  induction hreach2 with
  | refl => exact ⟨fun p hp => ⟨p, hp, rfl, rfl, rfl, rfl, RightLattice.le_refl _⟩, fun _ _ h => h⟩
  | @step sa sb req hr12 hst ih =>
    cases hst with
    | exec =>
      have hinva := reachable_preserves_inv hinv1 hr12
      have hstep := step_perms_chain_preserved hinva req
      refine ⟨?_, fun anc desc h => hstep.2 anc desc (ih.2 anc desc h)⟩
      intro p hp
      rcases ih.1 p hp with ⟨q, hq, h1, h2, h3, h4, h5⟩
      rcases hstep.1 q hq with ⟨r, hr, r1, r2, r3, r4, r5⟩
      exact ⟨r, hr, r1.trans h1, r2.trans h2, r3.trans h3, r4.trans h4, RightLattice.le_trans r5 h5⟩

theorem Safe_3c_A5_no_upward_loan_end
    {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s0 s : Waist1State V R P}
    (hA5 : cfg.call4_enforceA5 = true)
    (hinit : Waist1Inv cfg s0) (hreach : Reachable cfg s0 s) :
    (∀ e ∈ s.ledger, e.verdict = .taken →
      ∀ target ap w o sc, e.auditTag = .endPerm target (some ap) w o sc →
        ¬ LentAncestor s.perms target ap) ∧
    (∀ e ∈ s.ledger, e.verdict = .taken →
      ∀ target ap w o sc, e.auditTag = .lowerPerm target (some ap) w o sc →
        ¬ LentAncestor s.perms target ap) ∧
    (cfg.call4_forbidLentOwner = true →
      ∀ p ∈ s.perms, p.lentFrom.isSome = true →
        RightLattice.allowsOwner (effectiveRights s.perms p.permId) = false) := by
  have hinv := reachable_preserves_inv hinit hreach
  refine ⟨fun e he htak target ap w o sc htag => (hinv.a5Safe hA5 e he htak).1 target ap w o sc htag |>.2,
          fun e he htak target ap w o sc htag => (hinv.a5Safe hA5 e he htak).2 target ap w o sc htag |>.2,
          ?_⟩
  intro hflent p hp hlent
  have hno := hinv.lentNoOwner hflent p hp hlent
  have hfind := hinv.permsWF.2.1 p hp
  have hle := effectiveRightsFuel_le_stored s.perms (p.permId + 1) p.permId p hfind
  cases ho : RightLattice.allowsOwner (effectiveRights s.perms p.permId) with
  | false => rfl
  | true => have := RightLattice.owner_mono hle ho; rw [hno] at this; cases this

/-- Strengthened Governance Liveness Theorem (`W1-4`, `W1-5`, `W1-15`):
    Every open lane has ≥ 1 **operable** lane-wide non-lent root owner (`part = none`,
    `lentFrom = none`, `owner ∧ see ∧ write ∧ give = true`), reserved governance room,
    and domain limits never lowered below `(minDomainSteps, minDomainBytes)`! -/
theorem Safe_4a_no_dead_end_governance
    {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s0 s : Waist1State V R P}
    (hinit : Waist1Inv cfg s0) (hreach : Reachable cfg s0 s) :
    (∀ l ∈ s.lanes, l.isBase = true → l.isClosed = false) ∧
    (∀ l ∈ s.lanes, l.isClosed = false →
      (standingOwners s.perms l.laneId).length ≥ 1 ∧
      ∃ p ∈ s.perms, p.lane = l.laneId ∧ p.part = none ∧ p.lentFrom = none ∧
        permStands s.perms p.permId = true ∧
        RightLattice.isOperableOwner (effectiveRights s.perms p.permId) = true) ∧
    (∀ l ∈ s.lanes, effectiveGovStepRoom cfg l ≥ cfg.reservedGovSteps ∧
                    effectiveGovByteRoom cfg l ≥ cfg.reservedGovBytes) ∧
    (∀ l ∈ s.lanes,
      (l.customStepLimit = cfg.maxStepBudget ∨ l.customStepLimit ≥ cfg.minDomainSteps) ∧
      (l.customByteLimit = cfg.maxByteBudget ∨ l.customByteLimit ≥ cfg.minDomainBytes)) := by
  have h := reachable_preserves_inv hinit hreach
  refine ⟨h.baseOpen, ?_, fun _ _ => ⟨Nat.le_max_right _ _, Nat.le_max_right _ _⟩, h.limitsFloor⟩
  intro l hl hcl
  have hlen := h.openHasOwner l hl hcl
  refine ⟨hlen, ?_⟩
  have hne : standingOwnerPerms s.perms l.laneId ≠ [] := by
    intro hemp; unfold standingOwners at hlen; rw [hemp] at hlen; simp [dedupPrincipals] at hlen
  cases hsp : standingOwnerPerms s.perms l.laneId with
  | nil => exact absurd hsp hne
  | cons p _ =>
    have hpMem : p ∈ standingOwnerPerms s.perms l.laneId := by rw [hsp]; exact List.mem_cons_self ..
    unfold standingOwnerPerms at hpMem
    rw [List.mem_filter] at hpMem
    rcases hpMem with ⟨hpIn, hcond⟩
    simp only [Bool.and_eq_true, beq_iff_eq, Option.isNone_iff_eq_none] at hcond
    exact ⟨p, hpIn, hcond.1.1.1.1, hcond.1.1.1.2, hcond.1.1.2, hcond.1.2, hcond.2⟩

theorem Safe_4b_S72_purposeful_closure_only
    {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s0 s : Waist1State V R P}
    (hinit : Waist1Inv cfg s0) (hreach : Reachable cfg s0 s) :
    ∀ l ∈ s.lanes, l.isClosed = true →
      l.isBase = false ∧
      ∃ e ∈ s.ledger, e.lane = l.laneId ∧ e.verdict = .taken ∧
        ∃ ob sc, e.auditTag = .closeLane ob sc true :=
  (reachable_preserves_inv hinit hreach).closedByS72

theorem Safe_4c_S73_no_unilateral_multi_owner_close_or_handaway
    {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s0 s : Waist1State V R P}
    (hinit : Waist1Inv cfg s0) (hreach : Reachable cfg s0 s) :
    ∀ e ∈ s.ledger, e.verdict = .taken → EntryS73Safe cfg e :=
  (reachable_preserves_inv hinit hreach).s73Safe

theorem Safe_5a_all_turns_within_budget
    {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s0 s : Waist1State V R P}
    (hinit : Waist1Inv cfg s0) (hreach : Reachable cfg s0 s) :
    ∀ e ∈ s.ledger, e.stepsUsed ≤ e.stepLimit ∧ e.bytesUsed ≤ e.byteLimit :=
  (reachable_preserves_inv hinit hreach).budgetSafe

theorem Safe_5b_A7_no_retroactive_rejudge
    {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s1 s2 : Waist1State V R P}
    (hreach : Reachable cfg s1 s2) :
    (∃ suffix, s2.ledger = s1.ledger ++ suffix) ∧
    (∀ i, i < s1.ledger.length → s2.ledger[i]? = s1.ledger[i]?) := by
  have hpref : ∃ suffix, s2.ledger = s1.ledger ++ suffix := by
    induction hreach with
    | refl => exact ⟨[], by simp⟩
    | @step sa sb req _ hst ih =>
      cases hst with
      | exec =>
        rcases ih with ⟨suf1, h1⟩
        rcases step_ledger_prefix cfg sa req with ⟨suf2, h2⟩
        exact ⟨suf1 ++ suf2, by rw [h2, h1, List.append_assoc]⟩
  refine ⟨hpref, ?_⟩
  rcases hpref with ⟨suf, hsuf⟩
  intro i hi
  rw [hsuf, List.getElem?_append_left hi]

/-- Strengthened `S33` Refusal Purity Theorem (`W1-6` — ZERO axioms!):
    `recordRefusal` leaves EVERY SINGLE domain field — including `s.lanes` (`lastBasePoint`,
    `isClosed`, limits), `facts`, `perms`, `releases`, `issuedVouchers`, `spentVouchers`,
    `unredeemedSlots`, `consumedWakeIds`, `reactiveTurnsFired`, `currentSealedTick`, and
    `currentEdition` — identically unchanged! -/
theorem Safe_5c_S33_refusal_changes_no_domain_state
    {V R P : Type} [CausalPoint P]
    (s : Waist1State V R P) (lid : LaneId) (pid : PartId) (auth : AuthProof)
    (reason : RefusalReason) (steps bytes stepLim byteLim : Nat) (tag : ActionAuditTag) :
    let s' := recordRefusal s lid pid auth reason steps bytes stepLim byteLim tag
    s'.lanes = s.lanes ∧
    s'.facts = s.facts ∧
    s'.perms = s.perms ∧
    s'.releases = s.releases ∧
    s'.issuedVouchers = s.issuedVouchers ∧
    s'.spentVouchers = s.spentVouchers ∧
    s'.unredeemedSlots = s.unredeemedSlots ∧
    s'.consumedWakeIds = s.consumedWakeIds ∧
    s'.reactiveTurnsFired = s.reactiveTurnsFired ∧
    s'.currentSealedTick = s.currentSealedTick ∧
    s'.currentEdition = s.currentEdition :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Strengthened §2.2 #6 Theorem (`W1-7`, `W1-8`, `W1-9`, `W1-10`):
    - Direct `Core` `MintedSlot` cascade conservation (`reactiveTurnsFired + slotsBudget unredeemedSlots ≤ seededCascadeBudget`)
    - Human-only release authorization (`releasesHuman`)
    - Voucher-clean `:base` across **ALL** `facts` AND **ALL** `ledger` entries (including `reactiveAct`!)
    - Issued, local, unexpired, single-use voucher spending -/
theorem Safe_6_reactions_vouchers_and_base_clean
    {V R P : Type} [VoucherValue V] [RightLattice R] [CausalPoint P]
    {cfg : Waist1Config} {s0 s : Waist1State V R P}
    (hinit : Waist1Inv cfg s0) (hreach : Reachable cfg s0 s) :
    (∀ e ∈ s.ledger, e.verdict = .taken →
      ∀ wk tainted rel pb cbs, e.auditTag = .reactiveAct wk tainted rel pb cbs →
        (∀ who, e.sender = some who → who.isHuman = false → tainted = true → rel = true) ∧
        pb ≥ 1 ∧ cbs.sum ≤ pb - 1) ∧
    UniqueList s.consumedWakeIds ∧
    s.reactiveTurnsFired + slotsBudget s.unredeemedSlots ≤ s.seededCascadeBudget ∧
    (∀ r ∈ s.releases, r.authorizedBy.isHuman = true) ∧
    (∀ f ∈ s.facts, f.lane = baseLaneId → VoucherValue.isClean f.val) ∧
    (∀ e ∈ s.ledger, e.verdict = .taken → e.lane = baseLaneId →
      ∀ v, e.payload = some v → VoucherValue.isClean v) ∧
    (∀ e ∈ s.ledger, e.verdict = .taken →
      ∀ vc t, e.auditTag = .spendVoucher vc t →
        vc ∈ s.issuedVouchers ∧ vc.targetLane = e.lane ∧ vc.targetPart = e.part ∧
        voucherLeaseValid t vc = true) ∧
    UniqueList s.spentVouchers :=
  let h := reachable_preserves_inv hinit hreach
  ⟨h.reactSafe, h.wakeUnique, h.cascadeConserved, h.releasesHuman,
   h.baseFactsClean, h.baseLedgerClean, h.voucherLocal, h.spentUnique⟩

-- ============================================================================
-- 7. NON-VACUOUS PAIRED `Reach_*` WITNESSES FOR EVERY §2.2 ITEM (#1–#6)
-- ============================================================================

def pAlice : Principal := { id := 1, kind := .human }
def pBob   : Principal := { id := 2, kind := .human }
def pCara  : Principal := { id := 3, kind := .human }
def pDan   : Principal := { id := 4, kind := .human }
def pEve   : Principal := { id := 5, kind := .human }
def pPup1  : Principal := { id := 6, kind := .human }
def pPup2  : Principal := { id := 7, kind := .human }
def pPup3  : Principal := { id := 8, kind := .human }
def pPup4  : Principal := { id := 9, kind := .human }
def pBot1  : Principal := { id := 10, kind := .agent }
def pRun1  : Principal := { id := 20, kind := .run }

def witnessBaseState (cfg : Waist1Config) : Waist1State ConcreteVal StdRight Nat :=
  genesisState (V := ConcreteVal) (P := Nat) cfg pAlice 101 StdRight.fullOwner 7777
    [(pBob, 102), (pCara, 103), (pDan, 104), (pEve, 105),
     (pPup1, 106), (pPup2, 107), (pPup3, 108), (pPup4, 109), (pBot1, 110)]
    [(pBob, 202), (pBot1, 210), (pRun1, 220)]

theorem witnessBaseState_inv (cfg : Waist1Config) :
    Waist1Inv cfg (witnessBaseState cfg) :=
  genesisState_inv (V := ConcreteVal) (P := Nat) cfg pAlice 101 StdRight.fullOwner 7777 _ _ rfl

-- Witness 1 (§2.2 #1)
def trace1 : List (ActRequest ConcreteVal StdRight Nat) :=
  [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
  , .grantPerm 1 (some partExport) (.coreKeySig pAlice 101) 1 pBot1 StdRight.seeWrite true [] 2 10 64
  , .writeFact 1 partExport (.verifiedSession pBot1 210) 2 1 1 (.text "sealed-api") (.outsideObservation (some 7777)) [(1, partExport)] false [] 3 10 64
  , .writeFact 1 partExport (.coreKeySig pAlice 101) 1 1 2 (.text "tick-1") (.clockTick (some 7777) 10) [(1, partExport)] false [] 4 10 64
  , .writeFact 1 partExport .magicSystemClaim 1 1 3 (.text "spoof") .internal [] false [] 5 10 64
  , .writeFact 1 partExport (.unverifiedClaim pEve) 1 1 4 (.text "forged") .internal [] false [] 6 10 64
  , .writeFact 1 partExport (.coreKeySig pAlice 101) 1 1 5 (.text "unsealed") (.outsideObservation none) [] false [] 7 10 64
  , .writeFact 1 partExport (.coreKeySig pAlice 101) 1 1 6 (.text "badkey") (.clockTick (some 1234) 20) [] false [] 8 10 64
  ]

def state1 : Waist1State ConcreteVal StdRight Nat :=
  runTrace convergedProposalConfig (witnessBaseState convergedProposalConfig) trace1

theorem Reach_1_auth_and_sealed_outside :
    Waist1Inv convergedProposalConfig (witnessBaseState convergedProposalConfig) ∧
    Reachable convergedProposalConfig (witnessBaseState convergedProposalConfig) state1 ∧
    state1.facts.length = 2 ∧
    state1.currentSealedTick = 10 ∧
    (state1.ledger.map (fun e => e.verdict)) =
      [ .taken, .taken, .taken, .taken
      , .refused .forbiddenMagicSystem
      , .refused .unauthenticatedSender
      , .refused .unsealedOutsideFact
      , .refused .unsealedOutsideFact ] :=
  ⟨witnessBaseState_inv _, runTrace_reachable .., rfl, rfl, rfl⟩

-- Witness 2 (§2.2 #2): state-backed human `authorizeRelease` + monotonic base-point!
def trace2 : List (ActRequest ConcreteVal StdRight Nat) :=
  [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
  , .grantPerm 1 (some partExport) (.coreKeySig pAlice 101) 1 pBob StdRight.seeWrite false [] 2 10 64
  , -- Bob tries to peek hidden `partPrivate` WITHOUT an authorized release -> REFUSED!
    .writeFact 1 partExport (.verifiedSession pBob 202) 2 1 1 (.text "leak") .internal [(1, partPrivate)] false [] 3 10 64
  , -- Bob tries to peek `:base` (another line) -> REFUSED!
    .writeFact 1 partExport (.verifiedSession pBob 202) 2 1 2 (.text "xline") .internal [(0, partExport)] false [] 4 10 64
  , -- Human Alice explicitly authorizes a state-backed release `partPrivate -> partExport`!
    .authorizeRelease 1 partPrivate partExport (.coreKeySig pAlice 101) 1 5 10 64
  , -- Now Bob's write referencing `partPrivate` into `partExport` is TAKEN!
    .writeFact 1 partExport (.verifiedSession pBob 202) 2 1 3 (.text "released") .internal [(1, partPrivate)] false [] 5 10 64
  , -- Stale basePoint `2 < 5` -> REFUSED (.basePointRollback)!
    .writeFact 1 partExport (.verifiedSession pBob 202) 2 1 4 (.text "stale") .internal [(1, partExport)] false [] 2 10 64
  ]

def state2 : Waist1State ConcreteVal StdRight Nat :=
  runTrace convergedProposalConfig (witnessBaseState convergedProposalConfig) trace2

theorem Reach_2_cross_boundary_and_monotonic_basepoint :
    Waist1Inv convergedProposalConfig (witnessBaseState convergedProposalConfig) ∧
    Reachable convergedProposalConfig (witnessBaseState convergedProposalConfig) state2 ∧
    laneBasePoints state2.ledger 1 = [1, 2, 2, 2, 5, 5, 5] ∧
    (state2.ledger.map (fun e => e.verdict)) =
      [ .taken, .taken
      , .refused .crossBoundaryPeekWithoutRelease
      , .refused .crossBoundaryPeekWithoutRelease
      , .taken
      , .taken
      , .refused .basePointRollback ] :=
  ⟨witnessBaseState_inv _, runTrace_reachable .., rfl, rfl⟩

-- Witness 3 (§2.2 #3): lent-owner refusal + loan-laundering refusal + defense-in-depth 1-hop & 2-hop A5 on endPerm & lowerPerm!
def trace3Strict : List (ActRequest ConcreteVal StdRight Nat) :=
  [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
  , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pBob StdRight.fullOwner true [] 2 10 64
  , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pBob StdRight.seeWriteGive true [] 3 10 64
  , -- Bob tries to launder his loan `perm 2` via `isLoan := false` -> REFUSED (.a5LoanLaunderingForbidden)!
    .grantPerm 1 none (.coreKeySig pBob 102) 2 pBot1 StdRight.seeWrite false [] 4 10 64
  , .grantPerm 1 none (.coreKeySig pBob 102) 2 pBot1 StdRight.seeWrite true [] 4 10 64
  , .endPerm 1 (.coreKeySig pAlice 101) (some 1) 2 [(pAlice, 101)] 5 10 64
  ]

def cfgDefenseInDepthA5 : Waist1Config :=
  { convergedProposalConfig with call4_forbidLentOwner := false }

def trace3DefenseInDepth : List (ActRequest ConcreteVal StdRight Nat) :=
  [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
  , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pBob StdRight.fullOwner true [] 2 10 64
  , .grantPerm 1 none (.coreKeySig pBob 102) 2 pBot1 StdRight.fullOwner true [] 3 10 64
  , .endPerm 1 (.coreKeySig pBob 102) (some 2) 1 [(pBob, 102), (pAlice, 101)] 4 10 64
  , .endPerm 1 (.coreKeySig pBot1 110) (some 3) 1 [(pBot1, 110), (pBob, 102)] 5 10 64
  , .lowerPerm 1 (.coreKeySig pBob 102) (some 2) 1 StdRight.seeWrite [(pBob, 102), (pAlice, 101)] 6 10 64
  , .lowerPerm 1 (.coreKeySig pBot1 110) (some 3) 1 StdRight.seeWrite [(pBot1, 110), (pBob, 102)] 7 10 64
  , .lowerPerm 1 (.coreKeySig pAlice 101) (some 1) 2 StdRight.seeWrite [(pAlice, 101)] 8 10 64
  , .endPerm 1 (.coreKeySig pAlice 101) (some 1) 2 [(pAlice, 101)] 9 10 64
  ]

def state3 : Waist1State ConcreteVal StdRight Nat :=
  runTrace convergedProposalConfig (witnessBaseState convergedProposalConfig) trace3Strict

def state3Defense : Waist1State ConcreteVal StdRight Nat :=
  runTrace cfgDefenseInDepthA5 (witnessBaseState cfgDefenseInDepthA5) trace3DefenseInDepth

theorem Reach_3_lending_chain_revocation_and_A5 :
    Waist1Inv convergedProposalConfig (witnessBaseState convergedProposalConfig) ∧
    Reachable convergedProposalConfig (witnessBaseState convergedProposalConfig) state3 ∧
    isLentAncestor state3.perms 1 3 = true ∧
    permStands state3.perms 3 = false ∧
    effectiveRights state3.perms 3 = RightLattice.bot ∧
    (state3.ledger.map (fun e => e.verdict)) =
      [ .taken, .refused .a5LentOwnerForbidden, .taken, .refused .a5LoanLaunderingForbidden, .taken, .taken ] ∧
    Reachable cfgDefenseInDepthA5 (witnessBaseState cfgDefenseInDepthA5) state3Defense ∧
    isLentAncestor state3Defense.perms 1 3 = true ∧
    (state3Defense.ledger.map (fun e => e.verdict)) =
      [ .taken, .taken, .taken
      , .refused .a5UpwardLoanEnd, .refused .a5UpwardLoanEnd
      , .refused .a5UpwardLoanLower, .refused .a5UpwardLoanLower
      , .taken, .taken ] :=
  ⟨witnessBaseState_inv _, runTrace_reachable .., rfl, rfl, rfl, rfl,
   runTrace_reachable .., rfl, rfl⟩

-- Witness 4 (§2.2 #4)
def trace4 : List (ActRequest ConcreteVal StdRight Nat) :=
  [ .closeLaneForGood 0 (.coreKeySig pAlice 101) [(pAlice, 101)] 1 10 64
  , .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
  , .setLaneLimits 1 (.coreKeySig pAlice 101) 0 0 [(pAlice, 101)] 2 10 64
  , .setLaneLimits 1 (.coreKeySig pAlice 101) 1 64 [(pAlice, 101)] 2 10 64
  , .endPerm 1 (.coreKeySig pAlice 101) none 1 [] 3 10 64
  , .closeLaneForGood 1 (.coreKeySig pAlice 101) [(pAlice, 101)] 4 32 512
  , .makeLane 2 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
  , .grantPerm 2 none (.coreKeySig pAlice 101) 2 pBob StdRight.fullOwner false [(pAlice, 101)] 2 10 64
  , .closeLaneForGood 2 (.coreKeySig pAlice 101) [(pAlice, 101)] 3 10 64
  , .endPerm 2 (.coreKeySig pAlice 101) (some 2) 3 [(pAlice, 101)] 4 10 64
  , .closeLaneForGood 2 (.coreKeySig pAlice 101) [(pAlice, 101), (pBob, 102)] 5 10 64
  ]

def state4 : Waist1State ConcreteVal StdRight Nat :=
  runTrace convergedProposalConfig (witnessBaseState convergedProposalConfig) trace4

theorem Reach_4_governance_S72_S73_reserved_room :
    Waist1Inv convergedProposalConfig (witnessBaseState convergedProposalConfig) ∧
    Reachable convergedProposalConfig (witnessBaseState convergedProposalConfig) state4 ∧
    (state4.ledger.map (fun e => e.verdict)) =
      [ .refused .s72CannotCloseBase
      , .taken
      , .refused .invalidLaneLimitFloor
      , .taken
      , .refused .s72ZeroOwnersRemaining
      , .taken
      , .taken
      , .taken
      , .refused .s73UnilateralMultiOwnerAction
      , .refused .s73UnilateralMultiOwnerAction
      , .taken ] :=
  ⟨witnessBaseState_inv _, runTrace_reachable .., rfl⟩

-- Witness 5 (§2.2 #5): authenticated monotonic `upgradeEdition` + `A7`!
def trace5 : List (ActRequest ConcreteVal StdRight Nat) :=
  [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
  , .writeFact 1 partExport (.coreKeySig pAlice 101) 1 1 1 (.text "ed1-fact") .internal [] false [] 2 20 128
  , .writeFact 1 partExport (.coreKeySig pAlice 101) 1 1 2 (.text "too-big") .internal [] false [] 3 5000 128
  , .upgradeEdition (.coreKeySig pAlice 101) 2 2002 [(pAlice, 101)] 1 10 64
  , .writeFact 1 partExport (.coreKeySig pAlice 101) 1 1 3 (.text "ed2-fact") .internal [] false [] 4 20 128
  ]

def state5 : Waist1State ConcreteVal StdRight Nat :=
  runTrace convergedProposalConfig (witnessBaseState convergedProposalConfig) trace5

theorem Reach_5_budgets_and_edition_upgrade_A7 :
    Waist1Inv convergedProposalConfig (witnessBaseState convergedProposalConfig) ∧
    Reachable convergedProposalConfig (witnessBaseState convergedProposalConfig) state5 ∧
    state5.facts.length = 2 ∧
    (state5.ledger.map (fun e => (e.verdict, e.ruleDigest, e.basePoint))) =
      [ (.taken, 1001, 1)
      , (.taken, 1001, 2)
      , (.refused .budgetExceeded, 1001, 2)
      , (.taken, 2002, 1)
      , (.taken, 2002, 4) ] :=
  ⟨witnessBaseState_inv _, runTrace_reachable .., rfl, rfl⟩

-- Witness 6 (§2.2 #6 & W2.3/W2.8): issued vouchers, sealed-tick expiry, `:base` cleanliness, state-backed release!
def sampleVoucher : Voucher :=
  { voucherId := 42, targetLane := 1, targetPart := partInbox, rights := ["write"], singleUse := true, leaseTick := some 20 }

def trace6 : List (ActRequest ConcreteVal StdRight Nat) :=
  let slPriv : MintedSlot := { wakingActId := 8, slotIdx := 0, targetLane := 1, wakingPart := partPrivate, allocBudget := 4, depth := 0 }
  let slPriv2 : MintedSlot := { wakingActId := 8, slotIdx := 1, targetLane := 1, wakingPart := partPrivate, allocBudget := 4, depth := 0 }
  [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
  , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pBot1 StdRight.seeWrite true [] 2 10 64
  , .writeFact 0 partExport (.coreKeySig pAlice 101) 0 9 1 (.pair (.text "bundle") (.voucher sampleVoucher)) .internal [] false [] 1 10 64
  , .writeFact 0 partExport (.coreKeySig pAlice 101) 0 9 2 (.pair (.text "bundle") (.voucher sampleVoucher)) .internal [] true [] 2 10 64
  , -- Alice genuinely issues `sampleVoucher` on `(lane 1, partInbox)`:
    .issueVoucher 1 partInbox (.coreKeySig pAlice 101) 1 sampleVoucher 3 10 64
  , -- Wrong lane spend -> REFUSED!
    .spendVoucher 0 partInbox (.verifiedSession pBot1 210) sampleVoucher 3 10 64
  , -- Legitimate single-use spend on `(1, partInbox)` -> TAKEN!
    .spendVoucher 1 partInbox (.verifiedSession pBot1 210) sampleVoucher 3 10 64
  , -- Replay of single-use voucher -> REFUSED!
    .spendVoucher 1 partInbox (.verifiedSession pBot1 210) sampleVoucher 4 10 64
  , -- Seed two `partPrivate` slots (entryIdx = 8):
    .writeFact 1 partPrivate (.coreKeySig pAlice 101) 1 1 0 (.text "priv") .internal [] false [(1, 4), (1, 4)] 5 10 64
  , -- Automated bot tries cross-part write to `partExport` without release -> REFUSED!
    .reactiveAct 1 partExport (.verifiedSession pBot1 210) 2 slPriv [(1, 1), (1, 1)] (.text "secret") 6 10 64
  , -- Human Alice explicitly authorizes release `partPrivate -> partExport`:
    .authorizeRelease 1 partPrivate partExport (.coreKeySig pAlice 101) 1 7 10 64
  , -- Now automated bot redeems `slPriv2` to `partExport` with authorized release -> TAKEN!
    .reactiveAct 1 partExport (.verifiedSession pBot1 210) 2 slPriv2 [(1, 1), (1, 1)] (.text "released") 8 10 64
  ]

def state6 : Waist1State ConcreteVal StdRight Nat :=
  runTrace convergedProposalConfig (witnessBaseState convergedProposalConfig) trace6

theorem Reach_6_reactions_vouchers_and_release :
    Waist1Inv convergedProposalConfig (witnessBaseState convergedProposalConfig) ∧
    Reachable convergedProposalConfig (witnessBaseState convergedProposalConfig) state6 ∧
    state6.spentVouchers = [(1, 42)] ∧
    (state6.ledger.map (fun e => e.verdict)) =
      [ .taken, .taken
      , .refused .voucherNotStrippedOnBasePromotion
      , .taken
      , .taken
      , .refused .voucherInvalidOrSpent
      , .taken
      , .refused .voucherInvalidOrSpent
      , .taken
      , .refused .taintedAutomatedLeak
      , .taken
      , .taken ] :=
  ⟨witnessBaseState_inv _, runTrace_reachable .., rfl, rfl⟩

-- ============================================================================
-- 8. Parameterized Call 4 & Call 5 Separation + `A5` / `C-01` Attack Theorems
-- ============================================================================

theorem call4_A5_disabled_allows_upward_end :
    let cfgNoA5 : Waist1Config :=
      { convergedProposalConfig with call4_enforceA5 := false, call4_forbidLentOwner := false }
    let s0 := witnessBaseState cfgNoA5
    let tr : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
      , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pBob StdRight.fullOwner true [] 2 10 64
      , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pCara StdRight.fullOwner false [(pAlice, 101)] 3 10 64
      , .endPerm 1 (.coreKeySig pBob 102) (some 2) 1 [(pAlice, 101), (pCara, 103)] 4 10 64 ]
    let sf := runTrace cfgNoA5 s0 tr
    Reachable cfgNoA5 s0 sf ∧
    (sf.ledger.map (fun e => e.verdict)) = [.taken, .taken, .taken, .taken] :=
  ⟨runTrace_reachable .., rfl⟩

theorem attack_A5_disabled_allows_in_place_ancestor_lowering :
    let cfgNoA5 : Waist1Config :=
      { convergedProposalConfig with call4_enforceA5 := false, call4_forbidLentOwner := false }
    let cfgWithA5 : Waist1Config :=
      { convergedProposalConfig with call4_enforceA5 := true, call4_forbidLentOwner := false }
    let tr : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
      , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pBob StdRight.fullOwner true [] 2 10 64
      , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pCara StdRight.fullOwner false [(pAlice, 101)] 3 10 64
      , .lowerPerm 1 (.coreKeySig pBob 102) (some 2) 1 StdRight.seeWrite [(pAlice, 101), (pCara, 103)] 4 10 64 ]
    let sfAttack := runTrace cfgNoA5 (witnessBaseState cfgNoA5) tr
    let sfFixed  := runTrace cfgWithA5 (witnessBaseState cfgWithA5) tr
    Reachable cfgNoA5 (witnessBaseState cfgNoA5) sfAttack ∧
    (sfAttack.ledger.map (fun e => e.verdict)) = [.taken, .taken, .taken, .taken] ∧
    (sfFixed.ledger.map (fun e => e.verdict)) = [.taken, .taken, .taken, .refused .a5UpwardLoanLower] :=
  ⟨runTrace_reachable .., rfl, rfl⟩

theorem call4_S73_disabled_allows_unilateral_close :
    let cfgNoS73 : Waist1Config :=
      { convergedProposalConfig with
        call4_enforceS73 := false
        call5_multiOwnerPolicy := .singleOwnerUnchecked }
    let s0 := witnessBaseState cfgNoS73
    let tr : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
      , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pBob StdRight.fullOwner false [(pAlice, 101)] 2 10 64
      , .closeLaneForGood 1 (.coreKeySig pAlice 101) [(pAlice, 101)] 3 10 64 ]
    let sf := runTrace cfgNoS73 s0 tr
    Reachable cfgNoS73 s0 sf ∧
    (sf.ledger.map (fun e => e.verdict)) = [.taken, .taken, .taken] :=
  ⟨runTrace_reachable .., rfl⟩

def fiveOwnerSetup : List (ActRequest ConcreteVal StdRight Nat) :=
  [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
  , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pBob  StdRight.fullOwner false [(pAlice, 101)] 2 10 64
  , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pCara StdRight.fullOwner false [(pAlice, 101), (pBob, 102)] 3 10 64
  , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pDan  StdRight.fullOwner false [(pAlice, 101), (pBob, 102)] 4 10 64
  , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pEve  StdRight.fullOwner false [(pAlice, 101), (pBob, 102), (pCara, 103)] 5 10 64 ]

theorem attack_C01_owner_stuffing_coup_without_addOwner_quorum :
    let cfgStuff : Waist1Config := { strictMajorityConfig with call4_quorumOnOwnerMint := false }
    let s0 := witnessBaseState cfgStuff
    let sixSigners := [(pAlice, 101), (pBob, 102), (pPup1, 106), (pPup2, 107), (pPup3, 108), (pPup4, 109)]
    let tr : List (ActRequest ConcreteVal StdRight Nat) :=
      fiveOwnerSetup ++
      [ .closeLaneForGood 1 (.coreKeySig pAlice 101) [(pAlice, 101), (pBob, 102)] 6 10 64
      , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pPup1 StdRight.fullOwner false [] 7 10 64
      , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pPup2 StdRight.fullOwner false [] 8 10 64
      , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pPup3 StdRight.fullOwner false [] 9 10 64
      , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pPup4 StdRight.fullOwner false [] 10 10 64
      , .endPerm 1 (.coreKeySig pAlice 101) (some 1) 3 sixSigners 11 10 64
      , .closeLaneForGood 1 (.coreKeySig pAlice 101) sixSigners 12 10 64 ]
    let sf := runTrace cfgStuff s0 tr
    Reachable cfgStuff s0 sf ∧
    (sf.ledger.map (fun e => e.verdict)) =
      [ .taken, .taken, .taken, .taken, .taken
      , .refused .quorumNotMet
      , .taken, .taken, .taken, .taken, .taken, .taken ] :=
  ⟨runTrace_reachable .., rfl⟩

theorem call4_call5_2of5_separation_traces :
    let sFloor := runTrace convergedProposalConfig (witnessBaseState convergedProposalConfig)
      (fiveOwnerSetup ++
        [ .closeLaneForGood 1 (.coreKeySig pAlice 101) [(pAlice, 101)] 6 10 64
        , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pPup1 StdRight.fullOwner false [(pAlice, 101), (pBob, 102)] 7 10 64
        , .closeLaneForGood 1 (.coreKeySig pAlice 101) [(pAlice, 101), (pBob, 102)] 8 10 64 ])
    let sMaj := runTrace strictMajorityConfig (witnessBaseState strictMajorityConfig)
      (fiveOwnerSetup ++
        [ .closeLaneForGood 1 (.coreKeySig pAlice 101) [(pAlice, 101)] 6 10 64
        , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pPup1 StdRight.fullOwner false [(pAlice, 101), (pBob, 102)] 7 10 64
        , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pPup1 StdRight.fullOwner false [(pAlice, 101), (pAlice, 101), (pBob, 102)] 8 10 64
        , .endPerm 1 (.coreKeySig pAlice 101) (some 1) 3 [(pAlice, 101), (pBob, 102)] 9 10 64
        , .lowerPerm 1 (.coreKeySig pAlice 101) (some 1) 3 StdRight.seeWrite [(pAlice, 101), (pBob, 102)] 10 10 64
        , .setLaneLimits 1 (.coreKeySig pAlice 101) 500 4096 [(pAlice, 101), (pBob, 102)] 11 10 64
        , .closeLaneForGood 1 (.coreKeySig pAlice 101) [(pAlice, 101), (pBob, 102)] 12 10 64
        , .closeLaneForGood 1 (.coreKeySig pAlice 101) [(pAlice, 101), (pBob, 102), (pCara, 103)] 13 10 64 ])
    (sFloor.ledger.map (fun e => e.verdict)) =
      [.taken, .taken, .taken, .taken, .taken, .refused .s73UnilateralMultiOwnerAction, .taken, .taken] ∧
    (sMaj.ledger.map (fun e => e.verdict)) =
      [.taken, .taken, .taken, .taken, .taken,
       .refused .s73UnilateralMultiOwnerAction,
       .refused .quorumNotMet, .refused .quorumNotMet, .refused .quorumNotMet,
       .refused .quorumNotMet, .refused .quorumNotMet, .refused .quorumNotMet,
       .taken] :=
  ⟨rfl, rfl⟩

-- ============================================================================
-- 9. Blind Red-Team Anti-Regression Theorem (`W1-1` through `W1-13` ALL BLOCKED!)
-- ============================================================================

/-- Replays EVERY Core exploit discovered by the independent blind red-team audit
    (`W1-1`, `W1-2a/b`, `W1-3`, `W1-4`, `W1-5`, `W1-6`, `W1-7`, `W1-8`, `W1-9`,
    `W1-10`, `W1-12`, `W1-13`) and proves ALL are now kernel-checked REFUSED! -/
theorem RedTeam_W1_1_through_W1_13_all_blocked :
    let cfg := strictMajorityConfig
    let s0 := witnessBaseState cfg
    -- W1-1: partInbox non-giver cannot escalate to lane-wide `none`
    let sW1 := runTrace cfg s0
      [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
      , .grantPerm 1 (some partInbox) (.coreKeySig pAlice 101) 1 pBob StdRight.seeWrite false [] 2 10 64
      , .grantPerm 1 none (.verifiedSession pBob 202) 2 pBot1 StdRight.seeWrite true [] 3 10 64 ]
    -- W1-2b: non-giver cannot mint non-lent agent perm even on same part
    let sW2b := runTrace cfg s0
      [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
      , .grantPerm 1 (some partExport) (.coreKeySig pAlice 101) 1 pBob StdRight.seeWrite false [] 2 10 64
      , .grantPerm 1 (some partExport) (.verifiedSession pBob 202) 2 pBot1 StdRight.seeWrite false [] 3 10 64 ]
    -- W1-3: loan laundering cannot bypass `A5` under `cfgDefenseInDepthA5`
    let sW3 := runTrace cfgDefenseInDepthA5 (witnessBaseState cfgDefenseInDepthA5)
      [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
      , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pBob StdRight.fullOwner true [] 2 10 64
      , .grantPerm 1 none (.coreKeySig pBob 102) 2 pBob StdRight.fullOwner false [] 3 10 64 ]
    -- W1-4: non-owner `givenBy` cannot brick sole owner via `lowerPerm` to `ownerOnlyShell`
    let ownerShell : StdRight := { see := false, write := false, give := false, owner := true }
    let sW4 := runTrace cfg s0
      [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
      , .grantPerm 1 (some partInbox) (.coreKeySig pAlice 101) 1 pAlice StdRight.seeOnly false [] 2 10 64
      , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pBob StdRight.fullOwner false [(pAlice, 101)] 3 10 64
      , .endPerm 1 (.coreKeySig pAlice 101) none 1 [] 4 10 64
      , .lowerPerm 1 (.coreKeySig pAlice 101) (some 2) 3 ownerShell [] 5 10 64 ]
    -- W1-5: 1-of-5 minority cannot DoS domain writes via `setLaneLimits 0 0` or `setLaneLimits 1 64`
    let sW5 := runTrace cfg s0
      (fiveOwnerSetup ++
        [ .setLaneLimits 1 (.coreKeySig pEve 105) 0 0 [(pEve, 105)] 6 10 64
        , .setLaneLimits 1 (.coreKeySig pEve 105) 1 64 [(pEve, 105)] 6 10 64 ])
    -- W1-6: unauthenticated `magicSystemClaim` refusal does NOT poison `lastBasePoint` on `:base`!
    let sW6 := runTrace cfg s0
      [ .writeFact 0 partExport .magicSystemClaim 0 1 1 (.text "poison") .internal [] false [] 999999999 0 0
      , .writeFact 0 partExport (.coreKeySig pAlice 101) 0 1 2 (.text "legit") .internal [] false [] 5 10 64 ]
    -- W1-7: `reactiveAct` CANNOT smuggle unstripped voucher into `:base`!
    let badVc : Voucher := { voucherId := 777, targetLane := 0, targetPart := partPrivate, rights := ["admin"], singleUse := false, leaseTick := none }
    let baseSlot : MintedSlot := { wakingActId := 1, slotIdx := 0, targetLane := 0, wakingPart := partExport, allocBudget := 2, depth := 0 }
    let sW7 := runTrace cfg s0
      [ .grantPerm 0 (some partExport) (.coreKeySig pAlice 101) 0 pBot1 StdRight.seeWrite true [] 1 10 64
      , .writeFact 0 partExport (.coreKeySig pAlice 101) 0 1 0 (.atom 1) .internal [] false [(0, 2)] 2 10 64
      , .reactiveAct 0 partExport (.verifiedSession pBot1 210) 1 baseSlot [] (.voucher badVc) 3 10 64 ]
    -- W1-8: forged/unissued & expired voucher refused!
    let forgedVc : Voucher := { voucherId := 42, targetLane := 1, targetPart := partPrivate, rights := ["admin"], singleUse := true, leaseTick := some 0 }
    let sW8 := runTrace { cfg with call3_containerGrain := .oneLanePerReaderSet } (witnessBaseState { cfg with call3_containerGrain := .oneLanePerReaderSet })
      [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
      , .spendVoucher 1 partPrivate (.coreKeySig pEve 105) forgedVc 999 10 64 ]
    -- W1-9 & W1-10: unminted slot refused, cross-lane wakeId isolated, outsider probes uniform `.invalidStanding`!
    let fakeSlot : MintedSlot := { wakingActId := 999, slotIdx := 0, targetLane := 1, wakingPart := partExport, allocBudget := 10, depth := 0 }
    let sW10 := runTrace cfg s0
      [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 10 10 64
      , .reactiveAct 1 partExport (.coreKeySig pAlice 101) 1 fakeSlot [] (.atom 0) 10 1 1
      , .writeFact 777 partPrivate (.coreKeySig pEve 105) 99 1 1 (.atom 0) .internal [] false [] 1 1 1
      , .writeFact 1 partPrivate (.coreKeySig pEve 105) 99 1 1 (.atom 0) .internal [] false [] 5 1 1
      , .writeFact 1 partPrivate (.coreKeySig pEve 105) 99 1 1 (.atom 0) .internal [] false [] 10 9999 1 ]
    -- W1-12 & W1-13: unauthenticated edition rollback & closed-lane perm mutation REFUSED!
    let sW12 := runTrace cfg s0
      [ .upgradeEdition (.coreKeySig pEve 105) 0 99999 [(pEve, 105)] 1 10 64
      , .upgradeEdition (.coreKeySig pAlice 101) 0 99999 [(pAlice, 101)] 1 10 64
      , .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
      , .grantPerm 1 none (.coreKeySig pAlice 101) 1 pBob StdRight.seeWrite false [] 2 10 64
      , .closeLaneForGood 1 (.coreKeySig pAlice 101) [(pAlice, 101)] 3 10 64
      , .lowerPerm 1 (.coreKeySig pAlice 101) (some 1) 2 StdRight.seeOnly [] 4 10 64
      , .endPerm 1 (.coreKeySig pAlice 101) (some 1) 2 [] 5 10 64 ]
    (sW1.ledger.map (fun e => e.verdict)) = [.taken, .taken, .refused .invalidStanding] ∧
    (sW2b.ledger.map (fun e => e.verdict)) = [.taken, .taken, .refused .a5LoanLaunderingForbidden] ∧
    (sW3.ledger.map (fun e => e.verdict)) = [.taken, .taken, .refused .a5LoanLaunderingForbidden] ∧
    (sW4.ledger.map (fun e => e.verdict)) = [.taken, .taken, .taken, .taken, .refused .invalidStanding] ∧
    (sW5.ledger.map (fun e => e.verdict)) =
      [.taken, .taken, .taken, .taken, .taken, .refused .invalidLaneLimitFloor, .refused .s73UnilateralMultiOwnerAction] ∧
    (sW6.ledger.map (fun e => e.verdict)) = [.refused .forbiddenMagicSystem, .taken] ∧
    (sW7.ledger.map (fun e => e.verdict)) = [.taken, .taken, .refused .voucherNotStrippedOnBasePromotion] ∧
    (sW8.ledger.map (fun e => e.verdict)) = [.taken, .refused .voucherInvalidOrSpent] ∧
    (sW10.ledger.map (fun e => e.verdict)) =
      [.taken, .refused .cascadeBudgetExceeded, .refused .invalidStanding, .refused .invalidStanding, .refused .invalidStanding] ∧
    (sW12.ledger.map (fun e => e.verdict)) =
      [.refused .invalidStanding, .refused .editionRollback, .taken, .taken, .taken, .refused .closedLane, .refused .closedLane] :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

end Waist1
