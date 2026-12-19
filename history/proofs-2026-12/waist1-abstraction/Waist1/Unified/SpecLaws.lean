/-
  Waist1/Unified/SpecLaws.lean
  -----------------------------------------------------------------------------
  Complete soundness proofs of ALL 51 Waist 1 Laws (`spec_all51 : All51Laws unifiedSpec`)
  and ALL 12 Adversarial Attack Immunity Theorems (`spec_allAttacks : AllAntiAttacks unifiedSpec`)
  on `unifiedSpec`.

  By `bisim_transfers_all51` and `bisim_transfers_attacks` (from `Bisimulation.lean`)
  and `unified_bisim` (from `Systems.lean`), these proofs transfer automatically
  in 2 lines to `unifiedEngine`!

  Zero `sorry`, zero custom axioms, Lean 4.36.0 (`Init`/`Std` only).
-/
import Waist1.Unified.Systems

namespace Waist1.Unified

open Waist1.Courtroom

/-! ===========================================================================
    SECTION 1 — ARITHMETIC, LIST, VOICE-WEIGHT & FIBER HELPER LEMMAS
    =========================================================================== -/

private instance : LawfulBEq Party where
  eq_of_beq {a b} h := by
    cases a <;> cases b
    all_goals first
      | exact congrArg _ (Nat.eq_of_beq_eq_true h)
      | exact rfl
      | exact nomatch h
  rfl {a} := by
    cases a
    all_goals first | exact Nat.beq_refl _ | exact rfl

private instance : LawfulBEq Right where
  eq_of_beq {a b} h := by
    cases a <;> cases b <;> first | exact rfl | exact nomatch h
  rfl {a} := by
    cases a <;> exact rfl

private instance : LawfulBEq GrantKind where
  eq_of_beq {a b} h := by
    cases a <;> cases b <;> first | exact rfl | exact nomatch h
  rfl {a} := by
    cases a <;> exact rfl

private theorem nodup_reverse_aux {α : Type} : ∀ (xs : List α), xs.Nodup → xs.reverse.Nodup
  | [], _ => List.nodup_nil
  | x :: xs, h => by
      rw [List.nodup_cons] at h
      rw [List.reverse_cons]
      refine List.nodup_append.mpr ⟨nodup_reverse_aux xs h.2, by simp, ?_⟩
      intro a ha b hb hab
      simp only [List.mem_singleton] at hb
      subst hb; subst hab
      exact h.1 (List.mem_reverse.mp ha)

private theorem specParentLane_ne {l par : LaneId} (h : specParentLane l = some par) : par ≠ l := by
  cases l with
  | zero => simp [specParentLane] at h
  | succ l1 =>
      cases l1 with
      | zero => simp [specParentLane] at h
      | succ l2 =>
          cases l2 with
          | zero =>
              simp only [specParentLane, Option.some.injEq] at h
              subst h; decide
          | succ _ => simp [specParentLane] at h

private theorem mem_setRow_self (rows : List (EntityId × FactKey × RowVal))
    (e : EntityId) (k : FactKey) (rv : RowVal) :
    (e, k, rv) ∈ setRow rows e k rv :=
  List.mem_cons_self ..

private theorem foldl_add_init {α : Type} (f : α → Nat) :
    ∀ (xs : List α) (init : Nat),
      xs.foldl (fun acc x => acc + f x) init = init + xs.foldl (fun acc x => acc + f x) 0
  | [], init => by simp
  | x :: xs, init => by
      simp only [List.foldl, Nat.zero_add]
      rw [foldl_add_init f xs (init + f x), foldl_add_init f xs (f x)]
      omega

private theorem foldl_sum_erase_mem (f : PersonId → Nat) :
    ∀ (ys : List PersonId) (x : PersonId),
      x ∈ ys →
      ys.foldl (fun acc y => acc + f y) 0 =
        f x + (ys.erase x).foldl (fun acc y => acc + f y) 0
  | [], _, hx => by cases hx
  | y :: ys, x, hx => by
      simp only [List.erase]
      by_cases hxy : y = x
      · subst hxy
        simp only [beq_self_eq_true, List.foldl, Nat.zero_add]
        rw [foldl_add_init f ys (f y)]
      · have hb : (y == x) = false := beq_false_of_ne hxy
        simp only [hb, List.foldl, Nat.zero_add]
        have hx' : x ∈ ys := by
          cases hx with
          | head => exact absurd rfl hxy
          | tail _ hm => exact hm
        rw [foldl_add_init f ys (f y), foldl_add_init f (ys.erase x) (f y),
            foldl_sum_erase_mem f ys x hx']
        omega

private theorem mem_erase_of_ne {xs : List PersonId} {a b : PersonId}
    (hm : a ∈ xs) (hne : a ≠ b) : a ∈ xs.erase b := by
  induction xs with
  | nil => cases hm
  | cons y ys ih =>
      simp only [List.erase]
      cases hb : (y == b) with
      | true =>
          have hyb : y = b := beq_iff_eq.mp hb
          cases hm with
          | head => exact absurd hyb hne
          | tail _ h => exact h
      | false =>
          cases hm with
          | head => exact List.mem_cons_self ..
          | tail _ h => exact List.mem_cons_of_mem y (ih h)

private theorem foldl_sum_le_of_nodup_subset (f : PersonId → Nat) :
    ∀ (xs ys : List PersonId),
      xs.Nodup → (∀ x ∈ xs, x ∈ ys) →
      xs.foldl (fun acc x => acc + f x) 0 ≤ ys.foldl (fun acc y => acc + f y) 0
  | [], _, _, _ => Nat.zero_le _
  | x :: xs, ys, hnd, hsub => by
      rw [List.nodup_cons] at hnd
      have hx_ys : x ∈ ys := hsub x (List.mem_cons_self ..)
      have hxs_er : ∀ z ∈ xs, z ∈ ys.erase x := by
        intro z hz
        have hne : z ≠ x := fun h => hnd.1 (h ▸ hz)
        exact mem_erase_of_ne (hsub z (List.mem_cons_of_mem x hz)) hne
      have ih := foldl_sum_le_of_nodup_subset f xs (ys.erase x) hnd.2 hxs_er
      simp only [List.foldl, Nat.zero_add]
      rw [foldl_add_init f xs (f x), foldl_sum_erase_mem f ys x hx_ys]
      omega

private theorem eraseDupsBy_aux_mem {α : Type} [BEq α] [LawfulBEq α] :
    ∀ (l acc : List α) (x : α),
      x ∈ List.eraseDupsBy.loop (· == ·) l acc ↔ x ∈ l ∨ x ∈ acc
  | [], acc, x => by simp [List.eraseDupsBy.loop]
  | y :: ys, acc, x => by
      simp only [List.eraseDupsBy.loop]
      split
      · rename_i hmem
        rw [eraseDupsBy_aux_mem ys acc x]
        have hy : y ∈ acc := by
          simp only [List.any_eq_true, beq_iff_eq] at hmem
          obtain ⟨z, hz, rfl⟩ := hmem
          exact hz
        constructor
        · intro h
          rcases h with h1 | h2
          · exact Or.inl (List.mem_cons_of_mem y h1)
          · exact Or.inr h2
        · intro h
          rcases h with h1 | h2
          · cases h1 with
            | head => exact Or.inr hy
            | tail _ hm => exact Or.inl hm
          · exact Or.inr h2
      · rename_i hnot
        rw [eraseDupsBy_aux_mem ys (y :: acc) x]
        simp only [List.mem_cons]
        constructor
        · rintro (h | rfl | h)
          · exact Or.inl (Or.inr h)
          · exact Or.inl (Or.inl rfl)
          · exact Or.inr h
        · rintro ((rfl | h) | h)
          · exact Or.inr (Or.inl rfl)
          · exact Or.inl h
          · exact Or.inr (Or.inr h)

private theorem eraseDupsBy_aux_nodup {α : Type} [BEq α] [LawfulBEq α] :
    ∀ (l acc : List α),
      acc.Nodup → (List.eraseDupsBy.loop (· == ·) l acc).Nodup
  | [], acc, hnd => by simpa [List.eraseDupsBy.loop] using nodup_reverse_aux acc hnd
  | y :: ys, acc, hnd => by
      simp only [List.eraseDupsBy.loop]
      split
      · exact eraseDupsBy_aux_nodup ys acc hnd
      · rename_i hnot
        have hnot_mem : y ∉ acc := by
          intro hm
          have htrue : (acc.any fun x2 => y == x2) = true :=
            List.any_eq_true.mpr ⟨y, hm, by simp⟩
          rw [hnot] at htrue
          cases htrue
        exact eraseDupsBy_aux_nodup ys (y :: acc) (List.nodup_cons.mpr ⟨hnot_mem, hnd⟩)

private theorem mem_eraseDups_iff (l : List PersonId) (x : PersonId) :
    x ∈ l.eraseDups ↔ x ∈ l := by
  unfold List.eraseDups List.eraseDupsBy
  have h := eraseDupsBy_aux_mem l [] x
  simpa using h

private theorem nodup_eraseDups (l : List PersonId) : l.eraseDups.Nodup := by
  unfold List.eraseDups List.eraseDupsBy
  exact eraseDupsBy_aux_nodup l [] List.nodup_nil

theorem voiceWeight_le_of_subset (g : GovState) (xs ys : List PersonId)
    (hsub : ∀ p ∈ xs, p ∈ ys) :
    voiceWeight g xs ≤ voiceWeight g ys := by
  unfold voiceWeight
  apply foldl_sum_le_of_nodup_subset (ownerWeight g) xs.eraseDups ys.eraseDups (nodup_eraseDups xs)
  intro p hp
  rw [mem_eraseDups_iff] at hp ⊢
  exact hsub p hp

theorem verifiedVoices_subset (needSig : Bool) (bp : BasePolicySlice)
    (voices : List (PersonId × Option Sig)) :
    ∀ p ∈ verifiedVoices needSig bp voices, p ∈ voices.map Prod.fst := by
  intro p hp
  unfold verifiedVoices at hp
  cases needSig with
  | false => exact hp
  | true =>
      simp only [↓reduceIte, List.mem_filterMap] at hp
      obtain ⟨⟨pid, osig⟩, hmem, hres⟩ := hp
      cases osig with
      | none => simp at hres
      | some sig =>
          dsimp only at hres
          split at hres
          · simp only [Option.some.injEq] at hres
            subst hres
            exact List.mem_map.mpr ⟨(pid, some sig), hmem, rfl⟩
          · simp at hres

theorem verifiedVoices_eq_eraseDups_dup (needSig : Bool) (bp : BasePolicySlice)
    (pid : PersonId) (s1 s2 : Sig) (rest : List (PersonId × Option Sig))
    (hk1 : (pid, s1.key) ∈ bp.registeredKeys)
    (hk2 : (pid, s2.key) ∈ bp.registeredKeys)
    (hv1 : unifiedCrypto.verifySig s1.key s1.payloadHash s1 = true)
    (hv2 : unifiedCrypto.verifySig s2.key s2.payloadHash s2 = true) :
    (verifiedVoices needSig bp ((pid, some s1) :: (pid, some s2) :: rest)).eraseDups =
      (verifiedVoices needSig bp ((pid, some s1) :: rest)).eraseDups := by
  have hdup : ∀ (xs : List PersonId), (pid :: pid :: xs).eraseDups = (pid :: xs).eraseDups := by
    intro xs
    unfold List.eraseDups List.eraseDupsBy
    simp [List.eraseDupsBy.loop]
  cases needSig with
  | false =>
      simp only [verifiedVoices, Bool.false_eq_true, ↓reduceIte, List.map_cons]
      exact hdup _
  | true =>
      have ha1 : bp.registeredKeys.any (fun (p, k) => p == pid && k == s1.key) = true :=
        List.any_eq_true.mpr ⟨(pid, s1.key), hk1, by simp⟩
      have ha2 : bp.registeredKeys.any (fun (p, k) => p == pid && k == s2.key) = true :=
        List.any_eq_true.mpr ⟨(pid, s2.key), hk2, by simp⟩
      simp only [verifiedVoices, ↓reduceIte, List.filterMap_cons, ha1, ha2, hv1, hv2,
        Bool.and_self]
      exact hdup _

theorem ownerWeight_lt_of_validGov {isBase : Bool} {g : GovState}
    (hv : ValidGov isBase g) (hlen : g.owners.length ≥ 2) (pid : PersonId) :
    ownerWeight g pid < g.threshold := by
  unfold ownerWeight
  cases hf : g.owners.find? (fun (p, _) => p == pid) with
  | none =>
      dsimp only; have := hv.2.2.1; omega
  | some pair =>
      have hmem := List.mem_of_find?_eq_some hf
      exact hv.2.2.2.2.1 hlen pair hmem

theorem voiceWeight_singleton_dup (g : GovState) (pid : PersonId) :
    voiceWeight g [pid, pid] = ownerWeight g pid := by
  have her : ([pid, pid] : List PersonId).eraseDups = [pid] := by
    unfold List.eraseDups List.eraseDupsBy
    simp [List.eraseDupsBy.loop]
  simp [voiceWeight, her]

theorem validGov_of_owners_eq {isBase : Bool} {g : GovState} (hv : ValidGov isBase g) :
    g.owners ≠ [] := by
  intro hnil
  have hT := hv.2.2.1
  have hsum := hv.2.2.2.1
  simp [hnil, totalWeight] at hsum
  omega

theorem stepGovFiber_basePt_ge (g : GovFiber) (a : StampedAct) :
    g.basePt ≤ (stepGovFiber g a).basePt := by
  unfold stepGovFiber
  cases a.raw.payload with
  | govAct act _ => cases act <;> exact Nat.le_max_left _ _
  | installCode site _ _ _ lperm =>
      cases site with
      | storedReaction => cases lperm <;> exact Nat.le_max_left _ _
      | _ => exact Nat.le_max_left _ _
  | _ => exact Nat.le_max_left _ _

theorem stepGovFiber_registeredKeys_mono (g : GovFiber) (a : StampedAct) (p : PersonId) (k : KeyId)
    (hm : (p, k) ∈ g.registeredKeys) :
    (p, k) ∈ (stepGovFiber g a).registeredKeys := by
  unfold stepGovFiber
  cases a.raw.payload with
  | govAct act _ => cases act <;> exact hm
  | installCode site _ _ _ lperm =>
      cases site with
      | storedReaction => cases lperm <;> exact hm
      | _ => exact hm
  | registerKey _ _ => exact List.mem_cons_of_mem _ hm
  | _ => exact hm

theorem stepGovFiber_signedIn_mono (g : GovFiber) (a : StampedAct) (p : PersonId)
    (hm : p ∈ g.signedInPersons) :
    p ∈ (stepGovFiber g a).signedInPersons := by
  unfold stepGovFiber
  cases a.raw.payload with
  | govAct act _ => cases act <;> exact hm
  | installCode site _ _ _ lperm =>
      cases site with
      | storedReaction => cases lperm <;> exact hm
      | _ => exact hm
  | signInRecord _ _ => exact List.mem_cons_of_mem _ hm
  | _ => exact hm

theorem stepGovFiber_writeFact_policy (g : GovFiber) (a : StampedAct) (bp : BasePoint)
    (p : PartId) (hp : a.raw.payload.isPurePartWrite p = true) :
    policyOfGov bp (stepGovFiber g a) = policyOfGov bp g := by
  cases hpay : a.raw.payload <;> simp [ActPayload.isPurePartWrite, hpay] at hp
  simp [stepGovFiber, hpay, policyOfGov]

theorem stepGovFiber_laneId (g : GovFiber) (a : StampedAct) :
    (stepGovFiber g a).laneId = g.laneId := by
  unfold stepGovFiber
  cases a.raw.payload with
  | govAct act _ => cases act <;> rfl
  | installCode site _ _ _ lperm =>
      cases site with
      | storedReaction => cases lperm <;> rfl
      | _ => rfl
  | _ => rfl

theorem foldGovFiber_laneId (l : LaneId) (gen : PersonId × KeyId) (xs : List StampedAct) :
    (foldGovFiber l gen xs).laneId = l := by
  unfold foldGovFiber
  suffices ∀ (g : GovFiber), (xs.foldl stepGovFiber g).laneId = g.laneId from this _
  induction xs with
  | nil => intro _; rfl
  | cons a rest ih => intro g; simp only [List.foldl]; rw [ih, stepGovFiber_laneId]

theorem stepGovFiber_genesis (g : GovFiber) (a : StampedAct) :
    (stepGovFiber g a).genesis = g.genesis := by
  unfold stepGovFiber
  cases a.raw.payload with
  | govAct act _ => cases act <;> rfl
  | installCode site _ _ _ lperm =>
      cases site with
      | storedReaction => cases lperm <;> rfl
      | _ => rfl
  | _ => rfl

theorem foldGovFiber_genesis (l : LaneId) (gen : PersonId × KeyId) (xs : List StampedAct) :
    (foldGovFiber l gen xs).genesis = gen := by
  unfold foldGovFiber
  suffices ∀ (g : GovFiber), (xs.foldl stepGovFiber g).genesis = g.genesis from this _
  induction xs with
  | nil => intro _; rfl
  | cons a rest ih => intro g; simp only [List.foldl]; rw [ih, stepGovFiber_genesis]

/-! ===========================================================================
    SECTION 2 — MASTER INDUCTIVE REACHABILITY INVARIANT (`SpecWorldInv`)
    =========================================================================== -/

/-- Comprehensive per-lane invariant for reachable `SpecState`s. -/
def SpecLaneInv (s : SpecState) (l : LaneId) : Prop :=
  let ls := specGetLaneState s l
  let sem := ls.sem
  let g := specGovFiber sem
  let log := specGetLaneLog s l
  let baseG := specGovFiber s.baseState.sem
  sem.laneId = l ∧
  sem.genesis = s.genesis ∧
  ValidGov (l == baseLane) g.gov ∧
  (∀ pid w, (pid, w) ∈ g.gov.owners →
    (l = baseLane → ∃ k, (pid, k) ∈ baseG.registeredKeys) ∧
    (pid ≠ s.genesis.1 → pid ∈ baseG.signedInPersons)) ∧
  g.limits.le defaultCapLimits ∧
  (∀ pr ∈ g.perms, pr.lane = l ∧ permHomeLane pr.permId = l ∧ pr.holder ≠ .system) ∧
  (g.perms.map PermRecord.permId).Nodup ∧
  (∀ pr ∈ g.perms, pr.kind = .borrow →
    ∃ par, pr.fromPerm = some par ∧ g.perms.any (fun q => q.permId == par) = true) ∧
  (∀ id ∈ g.acceptedIntents,
    ∃ e ∈ log, e.act.actId = id ∧ e.verdict = .accept ∧
      match e.act.raw.payload with | .callOutIntent _ _ => true | _ => false) ∧
  (∀ target t_c, (target, t_c) ∈ g.pendingChallenges →
    ∃ pre e_c suf,
      log = pre ++ e_c :: suf ∧
      e_c.verdict = .accept ∧
      (∃ voices, e_c.act.raw.payload = .govAct (.challengeSilent target) voices) ∧
      e_c.act.time = t_c ∧
      ∀ e ∈ suf, e.verdict = .accept → e.act.raw.payload = .heartbeat → e.act.raw.sender ≠ .person target)

/-- World-level inductive invariant on `Reachable unifiedSpec s`. -/
def SpecWorldInv (s : SpecState) : Prop :=
  (∀ bp, bp > s.baseLen → s.basePolHist.get bp = none) ∧
  s.latestPol = policyOfGov s.baseLen (specGovFiber s.baseState.sem) ∧
  (∀ bp, (specLookupPolicy s.basePolHist s.latestPol bp).capLimits = defaultCapLimits) ∧
  (∀ bp p k, (p, k) ∈ (specLookupPolicy s.basePolHist s.latestPol bp).registeredKeys →
    (p, k) ∈ (specGovFiber s.baseState.sem).registeredKeys) ∧
  (∀ bp p, p ∈ (specLookupPolicy s.basePolHist s.latestPol bp).signedInPersons →
    p ∈ (specGovFiber s.baseState.sem).signedInPersons) ∧
  (∀ l, SpecLaneInv s l)

private theorem init_validGov (isBase : Bool) (p0 : PersonId) :
    ValidGov isBase { owners := [(p0, 1)], threshold := 1, closed := false,
                      silence := { enabled := false, timeout := 0 } } := by
  refine ⟨by simp, ?_, by simp, by simp [totalWeight], ?_, ?_, ?_⟩
  · intro x hx; simp only [List.mem_singleton] at hx; rw [hx]; exact Nat.le_refl 1
  · intro h; simp at h
  · intro _ h; simp at h
  · intro _; rfl

private theorem specWorldInv_deploy (p0 : PersonId) (k0 : KeyId) :
    SpecWorldInv (unifiedSpec.deploy p0 k0) := by
  have hpol : ∀ bp, specLookupPolicy
      (BinTrie.set .empty 0 (policyOfGov 0 (initGovFiber 0 (p0, k0))))
      (policyOfGov 0 (initGovFiber 0 (p0, k0))) bp =
      policyOfGov bp (initGovFiber 0 (p0, k0)) := by
    intro bp
    unfold specLookupPolicy
    cases bp with
    | zero => simp [BinTrie.get_set_eq, policyOfGov]
    | succ n => simp [BinTrie.get_set_ne _ 0 (n + 1) _ (by omega), BinTrie.get_empty, policyOfGov]
  refine ⟨?_, rfl, ?_, ?_, ?_, ?_⟩
  · intro bp hgt
    simp only [unifiedSpec, specShell] at hgt ⊢
    rw [BinTrie.get_set_ne _ 0 bp _ (by omega), BinTrie.get_empty]
  · intro bp; simp only [unifiedSpec, specShell, specMechanisms, specGovFiber, initSpecLane, foldGovFiber, List.foldl]
    rw [hpol bp]; rfl
  · intro bp p k hm
    simp only [unifiedSpec, specShell, specMechanisms, specGovFiber, initSpecLane, foldGovFiber, List.foldl] at hm ⊢
    rw [hpol bp] at hm; exact hm
  · intro bp p hm
    simp only [unifiedSpec, specShell, specMechanisms, specGovFiber, initSpecLane, foldGovFiber, List.foldl] at hm ⊢
    rw [hpol bp] at hm; exact hm
  · intro l
    have hsem : (specGetLaneState (unifiedSpec.deploy p0 k0) l).sem =
        { laneId := l, genesis := (p0, k0), accLog := [] } := by
      cases l with
      | zero => rfl
      | succ n => simp [unifiedSpec, specShell, specGetLaneState, BinTrie.get_empty, initSpecLane]
    have hlog : specGetLaneLog (unifiedSpec.deploy p0 k0) l = [] := by
      cases l with
      | zero => rfl
      | succ n => simp [unifiedSpec, specShell, specGetLaneLog, BinTrie.get_empty]
    dsimp only [SpecLaneInv]
    rw [hsem, hlog]
    simp only [specGovFiber, foldGovFiber, List.foldl, initGovFiber, unifiedSpec, specShell, initSpecLane]
    refine ⟨trivial, trivial, init_validGov _ p0, ?_, ⟨Nat.le_refl _, Nat.le_refl _, Nat.le_refl _, Nat.le_refl _⟩,
      by simp, by simp, by simp, by simp, by simp⟩
    intro pid w hm
    simp only [List.mem_singleton, Prod.mk.injEq] at hm
    obtain ⟨rfl, _⟩ := hm
    exact ⟨fun _ => ⟨k0, by simp⟩, fun hne => absurd rfl hne⟩

private theorem nodup_perms_cascadeRevoke {perms : List PermRecord} {tid : PermId}
    (hnd : (perms.map PermRecord.permId).Nodup) :
    ((cascadeRevoke perms tid).map PermRecord.permId).Nodup := by
  have hsub_filter : ∀ (p : PermRecord → Bool) (xs : List PermRecord),
      (xs.map PermRecord.permId).Nodup → ((xs.filter p).map PermRecord.permId).Nodup := by
    intro p xs h
    induction xs with
    | nil => exact List.nodup_nil
    | cons x rest ih =>
        rw [List.map_cons, List.nodup_cons] at h
        simp only [List.filter]
        cases p x with
        | false => exact ih h.2
        | true =>
            rw [List.map_cons, List.nodup_cons]
            refine ⟨fun hm => ?_, ih h.2⟩
            obtain ⟨y, hy, hyeq⟩ := List.mem_map.mp hm
            exact h.1 (List.mem_map.mpr ⟨y, (List.mem_filter.mp hy).1, hyeq⟩)
  have hloop : ∀ (fuel : Nat) (xs : List PermRecord),
      (xs.map PermRecord.permId).Nodup →
      ((pruneDeadBorrowsLoop fuel xs).map PermRecord.permId).Nodup := by
    intro fuel
    induction fuel with
    | zero => intro xs h; exact h
    | succ f ih =>
        intro xs h
        unfold pruneDeadBorrowsLoop
        dsimp only
        split
        · exact h
        · exact ih _ (hsub_filter _ xs h)
  exact hloop _ _ (hsub_filter _ perms hnd)

/-- Abstract helper lemmas for `judgeGrantPerm` & `judgeEnvelope` (instantaneous). -/
private theorem judgeGrantPerm_accept_meta {g : GovFiber} {a : StampedAct} {spec : GrantSpec}
    (h : judgeGrantPerm g a spec = .accept) :
    permHomeLane spec.permId = g.laneId ∧
    govHasPerm g spec.permId = false ∧
    spec.holder ≠ .system ∧
    spec.giver = a.raw.sender ∧
    holdsRightsGov g spec.giver spec.part spec.rights = true := by
  unfold judgeGrantPerm at h
  cases hcl : g.gov.closed <;> simp only [hcl, Bool.false_eq_true, ↓reduceIte] at h
  · cases hhome : (permHomeLane spec.permId != g.laneId) <;> simp only [hhome, Bool.false_eq_true, ↓reduceIte] at h
    · cases hhas : govHasPerm g spec.permId <;> simp only [hhas, Bool.false_eq_true, ↓reduceIte] at h
      · cases hsys : (spec.holder == .system) <;> simp only [hsys, Bool.false_eq_true, ↓reduceIte] at h
        · cases hgiv : (spec.giver != a.raw.sender) <;> simp only [hgiv, Bool.false_eq_true, ↓reduceIte] at h
          · cases hemp : spec.rights.isEmpty <;> simp only [hemp, Bool.false_eq_true, ↓reduceIte] at h
            · cases hhr : holdsRightsGov g spec.giver spec.part spec.rights <;> simp only [hhr, Bool.not_true, Bool.not_false, Bool.false_eq_true, ↓reduceIte] at h
              · cases h
              · refine ⟨?_, rfl, ?_, ?_, rfl⟩
                · cases h1 : (permHomeLane spec.permId == g.laneId)
                  · simp [bne, h1] at hhome
                  · exact beq_iff_eq.mp h1
                · intro heq; simp [heq] at hsys
                · cases h2 : (spec.giver == a.raw.sender)
                  · simp [bne, h2] at hgiv
                  · exact beq_iff_eq.mp h2
            · cases h
          · cases h
        · cases h
      · cases h
    · cases h
  · cases h

private theorem judgeGrantPerm_accept_borrow {g : GovFiber} {a : StampedAct} {spec : GrantSpec}
    (h : judgeGrantPerm g a spec = .accept) (hk : spec.kind = .borrow) :
    ∃ parPid par, spec.fromPerm = some parPid ∧
      g.perms.find? (fun r => r.permId == parPid) = some par := by
  unfold judgeGrantPerm at h
  cases hcl : g.gov.closed <;> simp only [hcl, Bool.false_eq_true, ↓reduceIte] at h
  · cases hhome : (permHomeLane spec.permId != g.laneId) <;> simp only [hhome, Bool.false_eq_true, ↓reduceIte] at h
    · cases hhas : govHasPerm g spec.permId <;> simp only [hhas, Bool.false_eq_true, ↓reduceIte] at h
      · cases hsys : (spec.holder == .system) <;> simp only [hsys, Bool.false_eq_true, ↓reduceIte] at h
        · cases hgiv : (spec.giver != a.raw.sender) <;> simp only [hgiv, Bool.false_eq_true, ↓reduceIte] at h
          · cases hemp : spec.rights.isEmpty <;> simp only [hemp, Bool.false_eq_true, ↓reduceIte] at h
            · cases hhr : holdsRightsGov g spec.giver spec.part spec.rights <;> simp only [hhr, Bool.not_true, Bool.not_false, Bool.false_eq_true, ↓reduceIte] at h
              · cases h
              · rw [hk] at h
                cases hfp : spec.fromPerm with
                | none => simp [hfp] at h
                | some parPid =>
                    simp only [hfp] at h
                    cases hfind : govFindPerm g parPid with
                    | none => simp [hfind] at h
                    | some par => exact ⟨parPid, par, rfl, hfind⟩
            · cases h
          · cases h
        · cases h
      · cases h
    · cases h
  · cases h

private theorem judgeGrantPerm_refuse_nonperson_give (g : GovFiber) (a : StampedAct) (spec : GrantSpec)
    (hnp : spec.holder.isPerson = false) (hg : spec.kind = .give) :
    (judgeGrantPerm g a spec).isAccept = false := by
  unfold judgeGrantPerm
  cases g.gov.closed <;> simp only [Bool.false_eq_true, ↓reduceIte]
  · cases (permHomeLane spec.permId != g.laneId) <;> simp only [Bool.false_eq_true, ↓reduceIte]
    · cases govHasPerm g spec.permId <;> simp only [Bool.false_eq_true, ↓reduceIte]
      · cases (spec.holder == .system) <;> simp only [Bool.false_eq_true, ↓reduceIte]
        · cases (spec.giver != a.raw.sender) <;> simp only [Bool.false_eq_true, ↓reduceIte]
          · cases spec.rights.isEmpty <;> simp only [Bool.false_eq_true, ↓reduceIte]
            · cases holdsRightsGov g spec.giver spec.part spec.rights <;> simp only [Bool.not_true, Bool.not_false, Bool.false_eq_true, ↓reduceIte]
              · rfl
              · simp [hg, hnp, Verdict.isAccept]
            · rfl
          · rfl
        · rfl
      · rfl
    · rfl
  · rfl

private theorem judgeGrantPerm_refuse_borrow_give (g : GovFiber) (a : StampedAct) (spec : GrantSpec)
    (usedPid : PermId) (hu : a.raw.usedPerm = some usedPid) (hg : spec.kind = .give)
    (hbor : ∀ pr, g.perms.find? (fun r => r.permId == usedPid) = some pr → pr.kind = .borrow) :
    (judgeGrantPerm g a spec).isAccept = false := by
  unfold judgeGrantPerm
  cases g.gov.closed <;> simp only [Bool.false_eq_true, ↓reduceIte]
  · cases (permHomeLane spec.permId != g.laneId) <;> simp only [Bool.false_eq_true, ↓reduceIte]
    · cases govHasPerm g spec.permId <;> simp only [Bool.false_eq_true, ↓reduceIte]
      · cases (spec.holder == .system) <;> simp only [Bool.false_eq_true, ↓reduceIte]
        · cases (spec.giver != a.raw.sender) <;> simp only [Bool.false_eq_true, ↓reduceIte]
          · cases spec.rights.isEmpty <;> simp only [Bool.false_eq_true, ↓reduceIte]
            · cases holdsRightsGov g spec.giver spec.part spec.rights <;> simp only [Bool.not_true, Bool.not_false, Bool.false_eq_true, ↓reduceIte]
              · rfl
              · simp only [hg, hu]
                cases spec.holder.isPerson <;> simp only [Bool.not_true, Bool.not_false, Bool.false_eq_true, ↓reduceIte]
                · rfl
                · cases spec.fromPerm.isSome <;> simp only [Bool.false_eq_true, ↓reduceIte]
                  · cases hf : govFindPerm g usedPid with
                    | none => rfl
                    | some pr =>
                        have hk := hbor pr hf
                        simp [hk, Verdict.isAccept]
                  · rfl
            · rfl
          · rfl
        · rfl
      · rfl
    · rfl
  · rfl

private theorem judgeRevokePerm_refuse_borrow (g : GovFiber) (a : StampedAct)
    (usedPid targetPid : PermId) (hu : a.raw.usedPerm = some usedPid)
    (hbor : ∀ pr, g.perms.find? (fun r => r.permId == usedPid) = some pr →
      pr.kind = .borrow ∧ (targetPid = usedPid ∨ pr.fromPerm = some targetPid)) :
    (judgeRevokePerm g a targetPid).isAccept = false := by
  unfold judgeRevokePerm
  simp only [hu]
  cases hf : govFindPerm g usedPid with
  | none => rfl
  | some pr =>
      obtain ⟨hk, hcond⟩ := hbor pr hf
      have htrue : (pr.kind == GrantKind.borrow && (targetPid == usedPid || pr.fromPerm == some targetPid)) = true := by
        simp only [Bool.and_eq_true, Bool.or_eq_true, hk, beq_self_eq_true, true_and]
        rcases hcond with rfl | hpar
        · exact Or.inl (by simp)
        · exact Or.inr (by simp [hpar])
      simp [htrue, Verdict.isAccept]

private theorem judgeEnvelope_refuse_inactive_ver (bp : BasePolicySlice) (a : StampedAct)
    (auth : AuthOutcome) (ha : a.raw.auth = some auth)
    (hv : bp.activeVerifiers.any (· == auth.verifier) = false) :
    (judgeEnvelope bp a).isAccept = false := by
  unfold judgeEnvelope
  by_cases h1 : a.raw.actSteps > unifiedCeilings.maxActSteps
  · simp [h1, Verdict.isAccept]
  · simp only [h1, ↓reduceIte]
    by_cases h2 : a.raw.actBytes > unifiedCeilings.maxActBytes
    · simp [h2, Verdict.isAccept]
    · simp only [h2, ↓reduceIte]
      cases a.cause with
      | none => simp [ha, hv, Verdict.isAccept]
      | some c =>
          by_cases h3 : c.depth > unifiedCeilings.maxCauseDepth
          · simp [h3, Verdict.isAccept]
          · simp only [h3, ↓reduceIte]
            by_cases h4 : a.raw.sender.isPerson = true
            · simp [h4, Verdict.isAccept]
            · simp [h4, ha, hv, Verdict.isAccept]

private theorem judgeEnvelope_refuse_depth (bp : BasePolicySlice) (a : StampedAct)
    (c : CauseStamp) (hc : a.cause = some c) (hgt : c.depth > unifiedCeilings.maxCauseDepth) :
    (judgeEnvelope bp a).isAccept = false := by
  unfold judgeEnvelope
  by_cases h1 : a.raw.actSteps > unifiedCeilings.maxActSteps
  · simp [h1, Verdict.isAccept]
  · simp only [h1, ↓reduceIte]
    by_cases h2 : a.raw.actBytes > unifiedCeilings.maxActBytes
    · simp [h2, Verdict.isAccept]
    · simp [h2, hc, hgt, Verdict.isAccept]

private theorem judgeEnvelope_accept_person_no_cause {bp : BasePolicySlice} {a : StampedAct}
    {pid : PersonId} (hsend : a.raw.sender = .person pid)
    (hacc : judgeEnvelope bp a = .accept) : a.cause = none := by
  unfold judgeEnvelope at hacc
  by_cases h1 : a.raw.actSteps > unifiedCeilings.maxActSteps
  · simp [h1] at hacc
  · simp only [h1, ↓reduceIte] at hacc
    by_cases h2 : a.raw.actBytes > unifiedCeilings.maxActBytes
    · simp [h2] at hacc
    · simp only [h2, ↓reduceIte] at hacc
      cases hc : a.cause with
      | none => rfl
      | some c =>
          simp only [hc] at hacc
          by_cases h3 : c.depth > unifiedCeilings.maxCauseDepth
          · simp [h3] at hacc
          · simp [h3, hsend, Party.isPerson] at hacc

private theorem judgeGovAct_five_hasQuorum {g : GovFiber} {bp : BasePolicySlice}
    {a : StampedAct} {act : GovAction} {voices : List (PersonId × Option Sig)}
    (hfive : act.isFiveOrCompound = true) (hacc : judgeGovAct g bp a act voices = .accept) :
    hasQuorum g bp voices = true := by
  cases hq : hasQuorum g bp voices with
  | true => rfl
  | false =>
      exfalso
      unfold judgeGovAct at hacc
      cases act <;> simp [GovAction.isFiveOrCompound, hq] at hfive hacc

private theorem judgeWriteFact_add_rule_refuse (ed : EditionId) (g : GovFiber) (pf : PartFiber)
    (bp : BasePolicySlice) (a : StampedAct) (pt : PartId) (e : EntityId) (k : FactKey)
    (rep : Option ActId) (rid : RuleId) (prog : VMProg)
    (href : (judgeWriteFact ed g pf bp a pt e k rep).isAccept = false) :
    (judgeWriteFact ed g { pf with rules := (rid, prog) :: pf.rules } bp a pt e k rep).isAccept = false := by
  unfold judgeWriteFact at href ⊢
  have hcl : checkLaneLimits g { pf with rules := (rid, prog) :: pf.rules } a = checkLaneLimits g pf a := rfl
  rw [hcl]
  cases h1 : g.gov.closed <;> simp only [h1, Bool.false_eq_true, ↓reduceIte] at href ⊢
  · cases h2 : canWriteGov g a.raw.sender pt <;> simp only [h2, Bool.not_true, Bool.not_false, Bool.false_eq_true, ↓reduceIte] at href ⊢
    · rfl
    · cases h3 : checkLaneLimits g pf a <;> simp only [h3, Bool.not_true, Bool.not_false, Bool.false_eq_true, ↓reduceIte] at href ⊢
      · rfl
      · have htail : ∀ (repOk : Bool),
            (if (!repOk) = true then Verdict.refuse 53
             else
               let rv := if canSeeGov g a.raw.sender pt = true then snapToRead pf.cur
                         else { rows := [], basedOns := [], indexStale := [] }
               if (!pf.rules.all (fun x => evalRuleOK ed x.2 rv)) = true then Verdict.refuse 54
               else if (!(if g.laneId == baseLane then true else bp.globalRules.all (fun x => evalRuleOK ed x.2 rv))) = true then Verdict.refuse 55
               else Verdict.accept).isAccept = false →
            (if (!repOk) = true then Verdict.refuse 53
             else
               let rv := if canSeeGov g a.raw.sender pt = true then snapToRead pf.cur
                         else { rows := [], basedOns := [], indexStale := [] }
               if (!((rid, prog) :: pf.rules).all (fun x => evalRuleOK ed x.2 rv)) = true then Verdict.refuse 54
               else if (!(if g.laneId == baseLane then true else bp.globalRules.all (fun x => evalRuleOK ed x.2 rv))) = true then Verdict.refuse 55
               else Verdict.accept).isAccept = false := by
          intro repOk hr
          cases repOk
          · rfl
          · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, List.all_cons] at hr ⊢
            have hbool : ∀ (a b c : Bool),
                (if (!b) = true then Verdict.refuse 54
                 else if (!c) = true then Verdict.refuse 55 else Verdict.accept).isAccept = false →
                (if (!(a && b)) = true then Verdict.refuse 54
                 else if (!c) = true then Verdict.refuse 55 else Verdict.accept).isAccept = false := by
              intro x y z h; cases x <;> cases y <;> cases z <;> simp_all [Verdict.isAccept]
            exact hbool _ _ _ hr
        exact htail _ href
  · rfl

private theorem computeReaction_some_props {g : GovFiber} {getPF : PartId → PartFiber}
    {baseLen logLen : Nat} {rid : ReactionId} {tr : StampedAct} {rec : ReactionEmission}
    (hcr : computeReaction g getPF baseLen logLen rid tr = some rec) :
    rec.cause.triggerActId = tr.actId ∧
    rec.cause.reactionId = rid ∧
    rec.cause.depth ≤ unifiedCeilings.maxCauseDepth ∧
    (∃ pid, rec.usedPerm = some pid ∧ govHasPerm g pid = true) ∧
    (∃ pSrc, tr.raw.payload.targetPart? = some pSrc ∧
      match rec.payload with
      | .callOutIntent _ _ =>
          ∃ rel ∈ g.releases, rel.srcPart = pSrc ∧ rel.toNetwork = true ∧
            canSeeGov g (.person rel.grantor) pSrc = true ∧ govHasPerm g rel.fromPerm = true
      | payload =>
          match payload.targetPart? with
          | some pDst =>
              pDst = pSrc ∨
              ∃ rel ∈ g.releases, rel.srcPart = pSrc ∧ rel.dstPart = some pDst ∧
                canSeeGov g (.person rel.grantor) pSrc = true ∧ govHasPerm g rel.fromPerm = true
          | none => True) := by
  unfold computeReaction at hcr
  cases hrf : g.reactions.find? (fun r => r.reactionId == rid) with
  | none => rw [hrf] at hcr; cases hcr
  | some rdef =>
      rw [hrf] at hcr
      cases hfc : g.firedCauses.any (fun (r, tid) => r == rid && tid == tr.actId)
      · cases hlp : govHasPerm g rdef.lenderPerm
        · simp [hfc, hlp] at hcr
        · simp only [hfc, hlp, Bool.false_eq_true, Bool.not_true, ↓reduceIte] at hcr
          cases htp : tr.raw.payload.targetPart? with
          | none => rw [htp] at hcr; cases hcr
          | some pSrc =>
              rw [htp] at hcr
              cases hrp : (rdef.part != pSrc)
              · simp only [hrp, Bool.false_eq_true, ↓reduceIte] at hcr
                have hinner : ∀ (nextDepth : Nat),
                    (if nextDepth > unifiedCeilings.maxCauseDepth then none
                     else
                       let srcView := snapToRead (getPF pSrc).cur
                       let res := runVMImpl tr.edition .storedReaction rdef.prog
                         unifiedCeilings.maxActSteps unifiedCeilings.maxActBytes srcView
                       if !res.ok then none
                       else
                         let payloadOpt : Option ActPayload :=
                           match res.output with
                           | [.digest d] =>
                               let hasNetRel := g.releases.any fun rel =>
                                 rel.srcPart == pSrc && rel.toNetwork &&
                                 canSeeGov g (.person rel.grantor) pSrc &&
                                 govHasPerm g rel.fromPerm
                               if hasNetRel then some (.callOutIntent pSrc d) else none
                           | [.nat dstPart, .nat e, .nat k, v] =>
                               let okDst :=
                                 (dstPart == pSrc) ||
                                 g.releases.any fun rel =>
                                   rel.srcPart == pSrc && rel.dstPart == some dstPart &&
                                   canSeeGov g (.person rel.grantor) pSrc &&
                                   govHasPerm g rel.fromPerm
                               if okDst then some (.writeFact dstPart e k (.value v) none) else none
                           | _ => none
                         match payloadOpt with
                         | none => none
                         | some payload =>
                             some {
                               actId        := logLen + rid + 10000
                               time         := tr.time
                               edition      := tr.edition
                               basePt       := baseLen
                               cause        := { triggerActId := tr.actId, reactionId := rid, depth := nextDepth }
                               usedPerm     := some rdef.lenderPerm
                               payload      := payload
                               versionParts := [pSrc]
                             }) = some rec →
                    rec.cause.triggerActId = tr.actId ∧
                    rec.cause.reactionId = rid ∧
                    rec.cause.depth ≤ unifiedCeilings.maxCauseDepth ∧
                    (∃ pid, rec.usedPerm = some pid ∧ govHasPerm g pid = true) ∧
                    (∃ pSrc_1, some pSrc = some pSrc_1 ∧
                      match rec.payload with
                      | .callOutIntent _ _ =>
                          ∃ rel ∈ g.releases, rel.srcPart = pSrc_1 ∧ rel.toNetwork = true ∧
                            canSeeGov g (.person rel.grantor) pSrc_1 = true ∧ govHasPerm g rel.fromPerm = true
                      | payload =>
                          match payload.targetPart? with
                          | some pDst =>
                              pDst = pSrc_1 ∨
                              ∃ rel ∈ g.releases, rel.srcPart = pSrc_1 ∧ rel.dstPart = some pDst ∧
                                canSeeGov g (.person rel.grantor) pSrc_1 = true ∧ govHasPerm g rel.fromPerm = true
                          | none => True) := by
                  intro nextDepth hcr'
                  by_cases hgt : nextDepth > unifiedCeilings.maxCauseDepth
                  · simp only [hgt, ↓reduceIte] at hcr'; cases hcr'
                  · simp only [hgt, ↓reduceIte] at hcr'
                    generalize hres : runVMImpl tr.edition .storedReaction rdef.prog
                      unifiedCeilings.maxActSteps unifiedCeilings.maxActBytes (snapToRead (getPF pSrc).cur) = res at hcr'
                    cases hok : res.ok
                    · simp [hok] at hcr'
                    · simp only [hok, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hcr'
                      cases hout : res.output with
                      | nil => simp [hout] at hcr'
                      | cons v0 vs =>
                          cases v0 with
                          | str _ => simp [hout] at hcr'
                          | digest d =>
                              cases vs with
                              | cons _ _ => simp [hout] at hcr'
                              | nil =>
                                  simp only [hout] at hcr'
                                  cases hnet : g.releases.any (fun rel =>
                                      rel.srcPart == pSrc && rel.toNetwork &&
                                      canSeeGov g (.person rel.grantor) pSrc && govHasPerm g rel.fromPerm)
                                  · simp [hnet] at hcr'
                                  · simp only [hnet, ↓reduceIte, Option.some.injEq] at hcr'
                                    subst hcr'
                                    obtain ⟨rel, hrm, hcond⟩ := List.any_eq_true.mp hnet
                                    simp only [Bool.and_eq_true, beq_iff_eq] at hcond
                                    obtain ⟨⟨⟨hsrc, htn⟩, hsee⟩, hgp⟩ := hcond
                                    exact ⟨rfl, rfl, Nat.le_of_not_lt hgt, ⟨rdef.lenderPerm, rfl, hlp⟩,
                                      ⟨pSrc, rfl, ⟨rel, hrm, hsrc, htn, hsee, hgp⟩⟩⟩
                          | nat dstPart =>
                              cases vs with
                              | nil => simp [hout] at hcr'
                              | cons v1 vs1 =>
                                  cases v1 with
                                  | digest _ => simp [hout] at hcr'
                                  | str _ => simp [hout] at hcr'
                                  | nat e =>
                                      cases vs1 with
                                      | nil => simp [hout] at hcr'
                                      | cons v2 vs2 =>
                                          cases v2 with
                                          | digest _ => simp [hout] at hcr'
                                          | str _ => simp [hout] at hcr'
                                          | nat k =>
                                              cases vs2 with
                                              | nil => simp [hout] at hcr'
                                              | cons v3 vs3 =>
                                                  cases vs3 with
                                                  | cons _ _ => simp [hout] at hcr'
                                                  | nil =>
                                                      simp only [hout] at hcr'
                                                      cases hdst : ((dstPart == pSrc) || g.releases.any (fun rel =>
                                                          rel.srcPart == pSrc && rel.dstPart == some dstPart &&
                                                          canSeeGov g (.person rel.grantor) pSrc && govHasPerm g rel.fromPerm))
                                                      · simp [hdst] at hcr'
                                                      · simp only [hdst, ↓reduceIte, Option.some.injEq] at hcr'
                                                        subst hcr'
                                                        refine ⟨rfl, rfl, Nat.le_of_not_lt hgt, ⟨rdef.lenderPerm, rfl, hlp⟩,
                                                          ⟨pSrc, rfl, ?_⟩⟩
                                                        dsimp only [ActPayload.targetPart?]
                                                        simp only [Bool.or_eq_true, beq_iff_eq] at hdst
                                                        rcases hdst with heq | hrel
                                                        · exact Or.inl heq
                                                        · right
                                                          obtain ⟨rel, hrm, hcond⟩ := List.any_eq_true.mp hrel
                                                          simp only [Bool.and_eq_true, beq_iff_eq] at hcond
                                                          obtain ⟨⟨⟨hsrc, hdp⟩, hsee⟩, hgp⟩ := hcond
                                                          exact ⟨rel, hrm, hsrc, hdp, hsee, hgp⟩
                exact hinner _ hcr
              · simp [hrp] at hcr
      · simp [hfc] at hcr

private theorem computeReaction_fired_none {g : GovFiber} {getPF : PartId → PartFiber}
    {baseLen logLen : Nat} {rid : ReactionId} {tr : StampedAct}
    (hf : (g.firedCauses.any fun (r, tid) => r == rid && tid == tr.actId) = true) :
    computeReaction g getPF baseLen logLen rid tr = none := by
  unfold computeReaction
  cases g.reactions.find? (fun r => r.reactionId == rid) with
  | none => rfl
  | some _ => simp [hf]

/-- Step preservation of `SpecLaneInv` on the stepped lane `l` when act `a` is ACCEPTED. -/
private theorem specLaneInv_accept_step
    {s : SpecState} {l : LaneId} {a : StampedAct}
    (hW : SpecWorldInv s)
    (hacc : specMechanisms.judge a.edition (specGetLaneState s l).sem
      (specLookupPolicy s.basePolHist s.latestPol a.basePt) a = .accept) :
    let ls := specGetLaneState s l
    let sem' : SpecLaneSem := { ls.sem with accLog := ls.sem.accLog ++ [a] }
    let g' := specGovFiber sem'
    let log' := specGetLaneLog s l ++ [⟨a, .accept, mkReceipt a .accept⟩]
    let baseG' := if l == baseLane then g' else specGovFiber s.baseState.sem
    sem'.laneId = l ∧
    sem'.genesis = s.genesis ∧
    ValidGov (l == baseLane) g'.gov ∧
    (∀ pid w, (pid, w) ∈ g'.gov.owners →
      (l = baseLane → ∃ k, (pid, k) ∈ baseG'.registeredKeys) ∧
      (pid ≠ s.genesis.1 → pid ∈ baseG'.signedInPersons)) ∧
    g'.limits.le defaultCapLimits ∧
    (∀ pr ∈ g'.perms, pr.lane = l ∧ permHomeLane pr.permId = l ∧ pr.holder ≠ .system) ∧
    (g'.perms.map PermRecord.permId).Nodup ∧
    (∀ pr ∈ g'.perms, pr.kind = .borrow →
      ∃ par, pr.fromPerm = some par ∧ g'.perms.any (fun q => q.permId == par) = true) ∧
    (∀ id ∈ g'.acceptedIntents,
      ∃ e ∈ log', e.act.actId = id ∧ e.verdict = .accept ∧
        match e.act.raw.payload with | .callOutIntent _ _ => true | _ => false) ∧
    (∀ target t_c, (target, t_c) ∈ g'.pendingChallenges →
      ∃ pre e_c suf,
        log' = pre ++ e_c :: suf ∧
        e_c.verdict = .accept ∧
        (∃ voices, e_c.act.raw.payload = .govAct (.challengeSilent target) voices) ∧
        e_c.act.time = t_c ∧
        ∀ e ∈ suf, e.verdict = .accept → e.act.raw.payload = .heartbeat → e.act.raw.sender ≠ .person target) := by
  obtain ⟨_, _, hcap, hkeys_pol, hsign_pol, hlanes⟩ := hW
  obtain ⟨hlid, hgen, hval, helig, hlim, hperms, hndp, hbor, hint, hchal⟩ := hlanes l
  dsimp only
  have hg'_eq : specGovFiber { (specGetLaneState s l).sem with accLog := (specGetLaneState s l).sem.accLog ++ [a] } =
      stepGovFiber (specGovFiber (specGetLaneState s l).sem) a := by
    unfold specGovFiber
    exact foldGovFiber_append _ _ _ _
  let g := specGovFiber (specGetLaneState s l).sem
  let bp := specLookupPolicy s.basePolHist s.latestPol a.basePt
  have hglid : g.laneId = l := by rw [← hlid]; exact foldGovFiber_laneId _ _ _
  have hggen : g.genesis = s.genesis := by rw [← hgen]; exact foldGovFiber_genesis _ _ _
  have hjudge : judgeAct a.edition g (specPartFiber (specGetLaneState s l).sem) bp a = .accept := hacc
  unfold judgeAct at hjudge
  cases henv : judgeEnvelope bp a with
  | refuse _ => simp [henv] at hjudge
  | accept =>
      simp only [henv] at hjudge
      have hbaseG_keys : ∀ p k, (p, k) ∈ (specGovFiber s.baseState.sem).registeredKeys →
          (p, k) ∈ (if l == baseLane then stepGovFiber g a else specGovFiber s.baseState.sem).registeredKeys := by
        intro p k hm
        by_cases hlb : l = baseLane
        · subst hlb
          simp only [beq_self_eq_true, ↓reduceIte]
          exact stepGovFiber_registeredKeys_mono g a p k hm
        · have hb : (l == baseLane) = false := beq_false_of_ne hlb
          simp only [hb, Bool.false_eq_true, ↓reduceIte]
          exact hm
      have hbaseG_sign : ∀ p, p ∈ (specGovFiber s.baseState.sem).signedInPersons →
          p ∈ (if l == baseLane then stepGovFiber g a else specGovFiber s.baseState.sem).signedInPersons := by
        intro p hm
        by_cases hlb : l = baseLane
        · subst hlb
          simp only [beq_self_eq_true, ↓reduceIte]
          exact stepGovFiber_signedIn_mono g a p hm
        · have hb : (l == baseLane) = false := beq_false_of_ne hlb
          simp only [hb, Bool.false_eq_true, ↓reduceIte]
          exact hm
      have helig_pol : ∀ pid, eligibleOwner l s.genesis bp pid = true →
          (l = baseLane → ∃ k, (pid, k) ∈ (if l == baseLane then stepGovFiber g a else specGovFiber s.baseState.sem).registeredKeys) ∧
          (pid ≠ s.genesis.1 → pid ∈ (if l == baseLane then stepGovFiber g a else specGovFiber s.baseState.sem).signedInPersons) := by
        intro pid he
        unfold eligibleOwner at he
        simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq, List.any_eq_true] at he
        refine ⟨fun hlb => ?_, fun hne => ?_⟩
        · have hk := he.2
          simp only [hlb, ↓reduceIte] at hk
          rw [List.any_eq_true] at hk
          obtain ⟨⟨p', k'⟩, hm, hp'⟩ := hk
          have hp'' : p' = pid := beq_iff_eq.mp hp'
          subst hp''
          exact ⟨k', hbaseG_keys p' k' (hkeys_pol a.basePt p' k' hm)⟩
        · rcases he.1 with rfl | ⟨p', hm, hp'⟩
          · exact absurd rfl hne
          · subst hp'
            exact hbaseG_sign p' (hsign_pol a.basePt p' hm)
      have hint_ext : ∀ id ∈ g.acceptedIntents,
          ∃ e ∈ specGetLaneLog s l ++ [⟨a, .accept, mkReceipt a .accept⟩],
            e.act.actId = id ∧ e.verdict = .accept ∧
            match e.act.raw.payload with | .callOutIntent _ _ => true | _ => false := by
        intro id hid
        obtain ⟨e, he, h1, h2, h3⟩ := hint id hid
        exact ⟨e, List.mem_append_left _ he, h1, h2, h3⟩
      have hchal_ext : ∀ target t_c, (target, t_c) ∈ g.pendingChallenges →
          (a.raw.payload = .heartbeat → a.raw.sender ≠ .person target) →
          ∃ pre e_c suf,
            specGetLaneLog s l ++ [⟨a, .accept, mkReceipt a .accept⟩] = pre ++ e_c :: suf ∧
            e_c.verdict = .accept ∧
            (∃ voices, e_c.act.raw.payload = .govAct (.challengeSilent target) voices) ∧
            e_c.act.time = t_c ∧
            ∀ e ∈ suf, e.verdict = .accept → e.act.raw.payload = .heartbeat → e.act.raw.sender ≠ .person target := by
        intro target t_c hc hnh
        obtain ⟨pre, e_c, suf, hsplit, hvac, hpc, htc, hsuf⟩ := hchal target t_c hc
        refine ⟨pre, e_c, suf ++ [⟨a, .accept, mkReceipt a .accept⟩], ?_, hvac, hpc, htc, ?_⟩
        · rw [hsplit, List.append_assoc, List.cons_append]
        · intro e he hv hp
          rw [List.mem_append] at he
          rcases he with h1 | h2
          · exact hsuf e h1 hv hp
          · simp only [List.mem_singleton] at h2
            subst h2
            exact hnh hp
      rw [hg'_eq]
      refine ⟨hlid, hgen, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
      -- 1. ValidGov
      · cases hpay : a.raw.payload with
        | govAct act voices =>
            rw [hpay] at hjudge
            simp only [stepGovFiber, hpay]
            unfold judgeGovAct at hjudge
            rw [hglid] at hjudge ⊢
            cases act with
            | addOwner p w =>
                simp only at hjudge ⊢
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                rename_i hok; simp only [Bool.not_eq_true', Bool.not_eq_false] at hok
                exact (validGovBool_iff _ _).mp hok
            | removeOwner p =>
                simp only at hjudge ⊢
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                rename_i hok; simp only [Bool.not_eq_true', Bool.not_eq_false] at hok
                exact (validGovBool_iff _ _).mp hok
            | reweight p w =>
                simp only at hjudge ⊢
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                rename_i hok; simp only [Bool.not_eq_true', Bool.not_eq_false] at hok
                exact (validGovBool_iff _ _).mp hok
            | changeT newT =>
                simp only at hjudge ⊢
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                rename_i hok; simp only [Bool.not_eq_true', Bool.not_eq_false] at hok
                exact (validGovBool_iff _ _).mp hok
            | closeLane =>
                simp only at hjudge ⊢
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                rename_i hok; simp only [Bool.not_eq_true', Bool.not_eq_false] at hok
                exact (validGovBool_iff _ _).mp hok
            | compound newOwners newT close =>
                simp only at hjudge ⊢
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                rename_i hok; simp only [Bool.not_eq_true', Bool.not_eq_false] at hok
                exact (validGovBool_iff _ _).mp hok
            | setSilence cfg => exact hval
            | challengeSilent _ => exact hval
            | removeSilent target projT =>
                simp only at hjudge ⊢
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                rename_i hne
                have hne' : g.gov.owners.filter (fun (pid, _) => pid != target) ≠ [] := by
                  intro hnil; simp [hnil] at hne
                exact silenceProjectGov_valid (l == baseLane) g.gov target projT hval hne'
            | updateBaseRules _ _ _ _ => exact hval
            | delegateBaseRule _ _ => exact hval
            | setOptInSig _ _ => exact hval
        | installCode site _ _ _ lperm =>
            simp only [stepGovFiber, hpay]
            cases site with
            | storedReaction => cases lperm <;> exact hval
            | _ => exact hval
        | _ => simp only [stepGovFiber, hpay]; exact hval
      -- 2. Owner eligibility
      · intro pid w hm
        cases hpay : a.raw.payload with
        | govAct act voices =>
            simp only [hpay] at hjudge
            simp only [stepGovFiber, hpay] at hm
            unfold judgeGovAct at hjudge
            rw [hglid, hggen] at hjudge
            cases act with
            | addOwner p nw =>
                simp only at hjudge hm
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                rename_i hel
                have hel_t : eligibleOwner l s.genesis bp p = true := by
                  cases h : eligibleOwner l s.genesis bp p <;> simp_all
                rw [List.mem_append] at hm
                rcases hm with hm1 | hm2
                · obtain ⟨h1, h2⟩ := helig pid w hm1
                  exact ⟨fun hb => let ⟨k, hk⟩ := h1 hb; ⟨k, hbaseG_keys pid k hk⟩,
                         fun hne => hbaseG_sign pid (h2 hne)⟩
                · simp only [List.mem_singleton, Prod.mk.injEq] at hm2
                  obtain ⟨rfl, _⟩ := hm2
                  exact helig_pol pid hel_t
            | removeOwner p =>
                simp only at hm
                have hm1 := (List.mem_filter.mp hm).1
                obtain ⟨h1, h2⟩ := helig pid w hm1
                exact ⟨fun hb => let ⟨k, hk⟩ := h1 hb; ⟨k, hbaseG_keys pid k hk⟩,
                       fun hne => hbaseG_sign pid (h2 hne)⟩
            | reweight p nw =>
                simp only [List.mem_map] at hm
                obtain ⟨⟨p', w'⟩, hm1, heq⟩ := hm
                split at heq
                · simp only [Prod.mk.injEq] at heq
                  obtain ⟨rfl, _⟩ := heq
                  obtain ⟨h1, h2⟩ := helig p' w' hm1
                  exact ⟨fun hb => let ⟨k, hk⟩ := h1 hb; ⟨k, hbaseG_keys p' k hk⟩,
                         fun hne => hbaseG_sign p' (h2 hne)⟩
                · simp only [Prod.mk.injEq] at heq
                  obtain ⟨rfl, _⟩ := heq
                  obtain ⟨h1, h2⟩ := helig p' w' hm1
                  exact ⟨fun hb => let ⟨k, hk⟩ := h1 hb; ⟨k, hbaseG_keys p' k hk⟩,
                         fun hne => hbaseG_sign p' (h2 hne)⟩
            | changeT _ =>
                obtain ⟨h1, h2⟩ := helig pid w hm
                exact ⟨fun hb => let ⟨k, hk⟩ := h1 hb; ⟨k, hbaseG_keys pid k hk⟩,
                       fun hne => hbaseG_sign pid (h2 hne)⟩
            | closeLane =>
                obtain ⟨h1, h2⟩ := helig pid w hm
                exact ⟨fun hb => let ⟨k, hk⟩ := h1 hb; ⟨k, hbaseG_keys pid k hk⟩,
                       fun hne => hbaseG_sign pid (h2 hne)⟩
            | compound newOwners newT close =>
                simp only at hjudge hm
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                split at hjudge; · cases hjudge
                rename_i hall
                have hall_t : newOwners.all (fun (pid, _) => eligibleOwner l s.genesis bp pid) = true := by
                  cases h : newOwners.all (fun (pid, _) => eligibleOwner l s.genesis bp pid) <;> simp_all
                rw [List.all_eq_true] at hall_t
                exact helig_pol pid (hall_t (pid, w) hm)
            | setSilence _ =>
                obtain ⟨h1, h2⟩ := helig pid w hm
                exact ⟨fun hb => let ⟨k, hk⟩ := h1 hb; ⟨k, hbaseG_keys pid k hk⟩,
                       fun hne => hbaseG_sign pid (h2 hne)⟩
            | challengeSilent _ =>
                obtain ⟨h1, h2⟩ := helig pid w hm
                exact ⟨fun hb => let ⟨k, hk⟩ := h1 hb; ⟨k, hbaseG_keys pid k hk⟩,
                       fun hne => hbaseG_sign pid (h2 hne)⟩
            | removeSilent target projT =>
                simp only at hm
                have hids_sub : ∀ x ∈ (silenceProjectGov (g.laneId == baseLane) g.gov target projT).owners,
                    ∃ w0, (x.1, w0) ∈ g.gov.owners := by
                  intro x hx
                  unfold silenceProjectGov at hx
                  dsimp only at hx
                  split at hx
                  · exact ⟨x.2, (List.mem_filter.mp hx).1⟩
                  · have hids_eq : ∀ (A : List (Nat × Nat)) (t : Nat),
                        (Contradictions.silenceProject A t).owners.map Prod.fst = A.map Prod.fst := by
                      intro A t
                      match A with
                      | [] => rfl
                      | [_] => rfl
                      | [_, _] => rfl
                      | _ :: _ :: _ :: _ =>
                          unfold Contradictions.silenceProject Contradictions.silenceProject3
                          dsimp only; split <;> simp [List.map_map]
                    have hm_id : x.1 ∈ (g.gov.owners.filter (fun (pid, _) => pid != target)).map Prod.fst := by
                      rw [← hids_eq]; exact List.mem_map.mpr ⟨x, hx, rfl⟩
                    obtain ⟨⟨p0, w0⟩, hmf, hp0⟩ := List.mem_map.mp hm_id
                    dsimp only at hp0; subst hp0
                    exact ⟨w0, (List.mem_filter.mp hmf).1⟩
                obtain ⟨w0, hm0⟩ := hids_sub (pid, w) hm
                obtain ⟨h1, h2⟩ := helig pid w0 hm0
                exact ⟨fun hb => let ⟨k, hk⟩ := h1 hb; ⟨k, hbaseG_keys pid k hk⟩,
                       fun hne => hbaseG_sign pid (h2 hne)⟩
            | updateBaseRules _ _ _ _ =>
                obtain ⟨h1, h2⟩ := helig pid w hm
                exact ⟨fun hb => let ⟨k, hk⟩ := h1 hb; ⟨k, hbaseG_keys pid k hk⟩,
                       fun hne => hbaseG_sign pid (h2 hne)⟩
            | delegateBaseRule _ _ =>
                obtain ⟨h1, h2⟩ := helig pid w hm
                exact ⟨fun hb => let ⟨k, hk⟩ := h1 hb; ⟨k, hbaseG_keys pid k hk⟩,
                       fun hne => hbaseG_sign pid (h2 hne)⟩
            | setOptInSig _ _ =>
                obtain ⟨h1, h2⟩ := helig pid w hm
                exact ⟨fun hb => let ⟨k, hk⟩ := h1 hb; ⟨k, hbaseG_keys pid k hk⟩,
                       fun hne => hbaseG_sign pid (h2 hne)⟩
        | installCode site _ _ _ lperm =>
            simp only [stepGovFiber, hpay] at hm
            have hm0 : (pid, w) ∈ g.gov.owners := by
              cases site with
              | storedReaction => cases lperm <;> exact hm
              | _ => exact hm
            obtain ⟨h1, h2⟩ := helig pid w hm0
            exact ⟨fun hb => let ⟨k, hk⟩ := h1 hb; ⟨k, hbaseG_keys pid k hk⟩,
                   fun hne => hbaseG_sign pid (h2 hne)⟩
        | _ =>
            simp only [stepGovFiber, hpay] at hm
            obtain ⟨h1, h2⟩ := helig pid w hm
            exact ⟨fun hb => let ⟨k, hk⟩ := h1 hb; ⟨k, hbaseG_keys pid k hk⟩,
                   fun hne => hbaseG_sign pid (h2 hne)⟩
      -- 3. Limits cap
      · cases hpay : a.raw.payload with
        | setLimits lim voices =>
            simp only [hpay] at hjudge
            simp only [stepGovFiber, hpay]
            split at hjudge; · cases hjudge
            split at hjudge; · cases hjudge
            rename_i hle
            have hle_t : laneLimitsLeBool lim bp.capLimits = true := by
              cases h : laneLimitsLeBool lim bp.capLimits <;> simp [h] at hle ⊢
            have hle' := (laneLimitsLeBool_iff lim bp.capLimits).mp hle_t
            rw [hcap a.basePt] at hle'
            exact hle'
        | govAct act _ => simp only [stepGovFiber, hpay]; cases act <;> exact hlim
        | installCode site _ _ _ lperm =>
            simp only [stepGovFiber, hpay]
            cases site with
            | storedReaction => cases lperm <;> exact hlim
            | _ => exact hlim
        | _ => simp only [stepGovFiber, hpay]; exact hlim
      -- 4. Perms metadata
      · intro pr hpr
        cases hpay : a.raw.payload with
        | grantPerm spec =>
            simp only [hpay] at hjudge
            simp only [stepGovFiber, hpay, List.mem_cons] at hpr
            rcases hpr with rfl | hm
            · obtain ⟨hhome, _, hnsys, _, _⟩ := judgeGrantPerm_accept_meta hjudge
              exact ⟨hglid, hhome.trans hglid, hnsys⟩
            · exact hperms pr hm
        | revokePerm tid =>
            simp only [stepGovFiber, hpay] at hpr
            exact hperms pr (cascadeRevoke_mem_subset hpr).1
        | govAct act _ => simp only [stepGovFiber, hpay] at hpr; cases act <;> exact hperms pr hpr
        | installCode site _ _ _ lperm =>
            simp only [stepGovFiber, hpay] at hpr
            cases site with
            | storedReaction => cases lperm <;> exact hperms pr hpr
            | _ => exact hperms pr hpr
        | _ => simp only [stepGovFiber, hpay] at hpr; exact hperms pr hpr
      -- 5. Perms Nodup
      · cases hpay : a.raw.payload with
        | grantPerm spec =>
            simp only [hpay] at hjudge
            simp only [stepGovFiber, hpay, List.map_cons, List.nodup_cons]
            refine ⟨?_, hndp⟩
            obtain ⟨_, hnhas, _, _, _⟩ := judgeGrantPerm_accept_meta hjudge
            intro hm
            obtain ⟨q, hq, hqid⟩ := List.mem_map.mp hm
            have hsome : govHasPerm g spec.permId = true := by
              unfold govHasPerm govFindPerm
              cases hf : g.perms.find? (fun pr => pr.permId == spec.permId) with
              | some _ => rfl
              | none =>
                  have := List.find?_eq_none.mp hf q hq
                  simp [hqid] at this
            rw [hnhas] at hsome; cases hsome
        | revokePerm tid =>
            simp only [stepGovFiber, hpay]
            exact nodup_perms_cascadeRevoke hndp
        | govAct act _ => simp only [stepGovFiber, hpay]; cases act <;> exact hndp
        | installCode site _ _ _ lperm =>
            simp only [stepGovFiber, hpay]
            cases site with
            | storedReaction => cases lperm <;> exact hndp
            | _ => exact hndp
        | _ => simp only [stepGovFiber, hpay]; exact hndp
      -- 6. Borrow has standing parent
      · intro pr hpr hkind
        cases hpay : a.raw.payload with
        | grantPerm spec =>
            simp only [hpay] at hjudge
            simp only [stepGovFiber, hpay, List.mem_cons] at hpr
            rcases hpr with rfl | hm
            · obtain ⟨parPid, par, hfp, hfind⟩ := judgeGrantPerm_accept_borrow hjudge hkind
              have hpar_mem := List.mem_of_find?_eq_some hfind
              have hpar_b := List.find?_some hfind
              have hpar_id : par.permId = parPid := beq_iff_eq.mp hpar_b
              refine ⟨parPid, hfp, ?_⟩
              simp only [stepGovFiber, hpay, List.any_cons, Bool.or_eq_true, List.any_eq_true, beq_iff_eq]
              exact Or.inr ⟨par, hpar_mem, hpar_id⟩
            · obtain ⟨par, hpar, hany⟩ := hbor pr hm hkind
              refine ⟨par, hpar, ?_⟩
              simp only [stepGovFiber, hpay, List.any_cons, Bool.or_eq_true]
              exact Or.inr hany
        | revokePerm tid =>
            simp only [stepGovFiber, hpay] at hpr ⊢
            exact cascadeRevoke_borrow_has_parent g.perms tid pr hpr hkind
        | govAct act _ => simp only [stepGovFiber, hpay] at hpr ⊢; cases act <;> exact hbor pr hpr hkind
        | installCode site _ _ _ lperm =>
            simp only [stepGovFiber, hpay] at hpr ⊢
            cases site with
            | storedReaction => cases lperm <;> exact hbor pr hpr hkind
            | _ => exact hbor pr hpr hkind
        | _ => simp only [stepGovFiber, hpay] at hpr ⊢; exact hbor pr hpr hkind
      -- 7. Accepted intents log-backing
      · intro id hid
        cases hpay : a.raw.payload with
        | callOutIntent pt d =>
            simp only [stepGovFiber, hpay, List.mem_cons] at hid
            rcases hid with rfl | hm
            · refine ⟨⟨a, .accept, mkReceipt a .accept⟩, by simp, rfl, rfl, ?_⟩
              simp [hpay]
            · exact hint_ext id hm
        | govAct act _ => simp only [stepGovFiber, hpay] at hid; cases act <;> exact hint_ext id hid
        | installCode site _ _ _ lperm =>
            simp only [stepGovFiber, hpay] at hid
            cases site with
            | storedReaction => cases lperm <;> exact hint_ext id hid
            | _ => exact hint_ext id hid
        | _ => simp only [stepGovFiber, hpay] at hid; exact hint_ext id hid
      -- 8. Pending challenges log-backing
      · intro target t_c hc
        cases hpay : a.raw.payload with
        | heartbeat =>
            simp only [stepGovFiber, hpay, List.mem_filter] at hc
            have hne : a.raw.sender ≠ .person target := bne_iff_ne.mp hc.2
            exact hchal_ext target t_c hc.1 (fun _ => hne)
        | govAct act voices =>
            cases act with
            | challengeSilent tgt =>
                simp only [stepGovFiber, hpay, List.mem_cons] at hc
                rcases hc with heq | hm
                · simp only [Prod.mk.injEq] at heq
                  obtain ⟨rfl, rfl⟩ := heq
                  refine ⟨specGetLaneLog s l, ⟨a, .accept, mkReceipt a .accept⟩, [],
                    by simp, rfl, ⟨voices, hpay⟩, rfl, fun _ he => by cases he⟩
                · exact hchal_ext target t_c hm (fun h => by rw [hpay] at h; cases h)
            | removeSilent tgt _ =>
                simp only [stepGovFiber, hpay, List.mem_filter] at hc
                exact hchal_ext target t_c hc.1 (fun h => by rw [hpay] at h; cases h)
            | _ => simp only [stepGovFiber, hpay] at hc; exact hchal_ext target t_c hc (fun h => by rw [hpay] at h; cases h)
        | installCode site _ _ _ lperm =>
            simp only [stepGovFiber, hpay] at hc
            cases site with
            | storedReaction =>
                cases lperm <;> exact hchal_ext target t_c hc (fun h => by rw [hpay] at h; cases h)
            | _ => exact hchal_ext target t_c hc (fun h => by rw [hpay] at h; cases h)
        | _ => simp only [stepGovFiber, hpay] at hc; exact hchal_ext target t_c hc (fun h => by rw [hpay] at h; cases h)

/-- Step preservation of `SpecWorldInv` across `applyLaneStep`. -/
private theorem specWorldInv_applyLaneStep {s : SpecState} (hW : SpecWorldInv s)
    (l : LaneId) (a : StampedAct) :
    SpecWorldInv (unifiedSpec.applyLaneStep s l a).1 := by
  obtain ⟨hnone, hlat_eq, hcap, hkeys_pol, hsign_pol, hlanes⟩ := hW
  let bp := specLookupPolicy s.basePolHist s.latestPol a.basePt
  have hW_orig : SpecWorldInv s := ⟨hnone, hlat_eq, hcap, hkeys_pol, hsign_pol, hlanes⟩
  cases l with
  | zero =>
      simp only [unifiedSpec, specShell, specApplyLaneStep, specStepLocal]
      cases hv : specMechanisms.judge a.edition s.baseState.sem bp a with
      | refuse code =>
          dsimp only
          refine ⟨?_, rfl, ?_, ?_, ?_, ?_⟩
          · intro bp' hgt
            dsimp only at hgt
            rw [BinTrie.get_set_ne _ (s.baseLen + 1) bp' _ (by omega)]
            exact hnone bp' (by omega)
          · intro bp'
            unfold specLookupPolicy
            by_cases heq : s.baseLen + 1 = bp'
            · subst heq; simp [BinTrie.get_set_eq, specMechanisms, policyOfGov]
            · rw [BinTrie.get_set_ne _ _ _ _ heq]
              cases hg : s.basePolHist.get bp' with
              | some pol =>
                  have := hcap bp'
                  unfold specLookupPolicy at this; rw [hg] at this; exact this
              | none => simp [specMechanisms, policyOfGov]
          · intro bp' p k hm
            unfold specLookupPolicy at hm
            by_cases heq : s.baseLen + 1 = bp'
            · subst heq; simp [BinTrie.get_set_eq, specMechanisms, policyOfGov] at hm; exact hm
            · rw [BinTrie.get_set_ne _ _ _ _ heq] at hm
              cases hg : s.basePolHist.get bp' with
              | some pol =>
                  rw [hg] at hm
                  have := hkeys_pol bp' p k
                  unfold specLookupPolicy at this; rw [hg] at this; exact this hm
              | none =>
                  rw [hg] at hm; simp [specMechanisms, policyOfGov] at hm; exact hm
          · intro bp' p hm
            unfold specLookupPolicy at hm
            by_cases heq : s.baseLen + 1 = bp'
            · subst heq; simp [BinTrie.get_set_eq, specMechanisms, policyOfGov] at hm; exact hm
            · rw [BinTrie.get_set_ne _ _ _ _ heq] at hm
              cases hg : s.basePolHist.get bp' with
              | some pol =>
                  rw [hg] at hm
                  have := hsign_pol bp' p
                  unfold specLookupPolicy at this; rw [hg] at this; exact this hm
              | none =>
                  rw [hg] at hm; simp [specMechanisms, policyOfGov] at hm; exact hm
          · intro l'
            cases l' with
            | zero =>
                dsimp only [SpecLaneInv, specGetLaneState, specGetLaneLog]
                obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, h10⟩ := hlanes 0
                refine ⟨h1, h2, h3, h4, h5, h6, h7, h8, ?_, ?_⟩
                · intro id hid
                  obtain ⟨e, he, ha1, ha2, ha3⟩ := h9 id hid
                  exact ⟨e, List.mem_append_left _ he, ha1, ha2, ha3⟩
                · intro tgt tc hc
                  obtain ⟨pre, ec, suf, hsp, hv1, hp1, ht1, hsuf⟩ := h10 tgt tc hc
                  change s.baseLog = pre ++ ec :: suf at hsp
                  refine ⟨pre, ec, suf ++ [⟨a, .refuse code, mkReceipt a (.refuse code)⟩],
                    by rw [hsp, List.append_assoc, List.cons_append]; rfl, hv1, hp1, ht1, ?_⟩
                  intro e he hve hpe
                  rw [List.mem_append] at he
                  rcases he with h_1 | h_2
                  · exact hsuf e h_1 hve hpe
                  · simp only [List.mem_singleton] at h_2; subst h_2; cases hve
            | succ n => exact hlanes (n + 1)
      | accept =>
          dsimp only
          have hstep0 := specLaneInv_accept_step hW_orig (l := 0) (a := a) hv
          have hg'_eq : specGovFiber { s.baseState.sem with accLog := s.baseState.sem.accLog ++ [a] } =
              stepGovFiber (specGovFiber s.baseState.sem) a := by
            unfold specGovFiber; exact foldGovFiber_append _ _ _ _
          refine ⟨?_, rfl, ?_, ?_, ?_, ?_⟩
          · intro bp' hgt
            dsimp only at hgt
            rw [BinTrie.get_set_ne _ (s.baseLen + 1) bp' _ (by omega)]
            exact hnone bp' (by omega)
          · intro bp'
            unfold specLookupPolicy
            by_cases heq : s.baseLen + 1 = bp'
            · subst heq; simp [BinTrie.get_set_eq, specMechanisms, policyOfGov]
            · rw [BinTrie.get_set_ne _ _ _ _ heq]
              cases hg : s.basePolHist.get bp' with
              | some pol =>
                  have := hcap bp'
                  unfold specLookupPolicy at this; rw [hg] at this; exact this
              | none => simp [specMechanisms, policyOfGov]
          · intro bp' p k hm
            unfold specLookupPolicy at hm
            by_cases heq : s.baseLen + 1 = bp'
            · subst heq; simp [BinTrie.get_set_eq, specMechanisms, policyOfGov] at hm; exact hm
            · rw [BinTrie.get_set_ne _ _ _ _ heq] at hm
              cases hg : s.basePolHist.get bp' with
              | some pol =>
                  rw [hg] at hm
                  have h0 := hkeys_pol bp' p k (by unfold specLookupPolicy; rw [hg]; exact hm)
                  rw [hg'_eq]; exact stepGovFiber_registeredKeys_mono _ a p k h0
              | none =>
                  rw [hg] at hm; simp [specMechanisms, policyOfGov] at hm; exact hm
          · intro bp' p hm
            unfold specLookupPolicy at hm
            by_cases heq : s.baseLen + 1 = bp'
            · subst heq; simp [BinTrie.get_set_eq, specMechanisms, policyOfGov] at hm; exact hm
            · rw [BinTrie.get_set_ne _ _ _ _ heq] at hm
              cases hg : s.basePolHist.get bp' with
              | some pol =>
                  rw [hg] at hm
                  have h0 := hsign_pol bp' p (by unfold specLookupPolicy; rw [hg]; exact hm)
                  rw [hg'_eq]; exact stepGovFiber_signedIn_mono _ a p h0
              | none =>
                  rw [hg] at hm; simp [specMechanisms, policyOfGov] at hm; exact hm
          · intro l'
            cases l' with
            | zero =>
                have hb0 : (0 == baseLane) = true := rfl
                dsimp only [SpecLaneInv, specGetLaneState, specGetLaneLog] at hstep0 ⊢
                rw [hb0] at hstep0
                exact hstep0
            | succ n =>
                obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, h10⟩ := hlanes (n + 1)
                refine ⟨h1, h2, h3, ?_, h5, h6, h7, h8, h9, h10⟩
                intro pid w hm
                obtain ⟨ha, hb⟩ := h4 pid w hm
                exact ⟨fun h0 => absurd h0 (Nat.succ_ne_zero n),
                       fun hne => by rw [hg'_eq]; exact stepGovFiber_signedIn_mono _ a pid (hb hne)⟩
  | succ n =>
      simp only [unifiedSpec, specShell, specApplyLaneStep]
      refine ⟨hnone, hlat_eq, hcap, hkeys_pol, hsign_pol, ?_⟩
      intro l'
      cases l' with
      | zero => exact hlanes 0
      | succ m =>
          by_cases hnm : n = m
          · subst hnm
            dsimp only [SpecLaneInv, specGetLaneState, specGetLaneLog]
            rw [BinTrie.get_set_eq]
            cases hg : s.otherLanes.get n with
            | none =>
                dsimp only [specStepLocal]
                have hsem_eq : (specGetLaneState s (n + 1)).sem = (initSpecLane (n + 1) s.genesis).sem := by
                  simp [specGetLaneState, hg]
                have hlog_eq : specGetLaneLog s (n + 1) = [] := by
                  simp [specGetLaneLog, hg]
                cases hv : specMechanisms.judge a.edition (initSpecLane (n + 1) s.genesis).sem bp a with
                | refuse code =>
                    have hlane := hlanes (n + 1)
                    dsimp only [SpecLaneInv] at hlane
                    rw [hsem_eq, hlog_eq] at hlane
                    obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, h10⟩ := hlane
                    refine ⟨h1, h2, h3, h4, h5, h6, h7, h8, ?_, ?_⟩
                    · intro id hid
                      obtain ⟨e, he, ha1, ha2, ha3⟩ := h9 id hid
                      exact ⟨e, List.mem_append_left _ he, ha1, ha2, ha3⟩
                    · intro tgt tc hc
                      obtain ⟨pre, ec, suf, hsp, hv1, hp1, ht1, hsuf⟩ := h10 tgt tc hc
                      refine ⟨pre, ec, suf ++ [⟨a, .refuse code, mkReceipt a (.refuse code)⟩],
                        by rw [hsp, List.append_assoc, List.cons_append]; rfl, hv1, hp1, ht1, ?_⟩
                      intro e he hve hpe
                      rw [List.mem_append] at he
                      rcases he with h_1 | h_2
                      · exact hsuf e h_1 hve hpe
                      · simp only [List.mem_singleton] at h_2; subst h_2; cases hve
                | accept =>
                    have hv' : specMechanisms.judge a.edition (specGetLaneState s (n + 1)).sem bp a = .accept := by
                      rw [hsem_eq]; exact hv
                    have hstep := specLaneInv_accept_step hW_orig (l := n + 1) (a := a) hv'
                    have hbne : (n + 1 == baseLane) = false := beq_false_of_ne (Nat.succ_ne_zero n)
                    dsimp only at hstep
                    rw [hsem_eq, hlog_eq, hbne] at hstep
                    exact hstep
            | some e =>
                dsimp only [specStepLocal]
                have hsem_eq : (specGetLaneState s (n + 1)).sem = e.state.sem := by
                  simp [specGetLaneState, hg]
                have hlog_eq : specGetLaneLog s (n + 1) = e.log := by
                  simp [specGetLaneLog, hg]
                cases hv : specMechanisms.judge a.edition e.state.sem bp a with
                | refuse code =>
                    have hlane := hlanes (n + 1)
                    dsimp only [SpecLaneInv] at hlane
                    rw [hsem_eq, hlog_eq] at hlane
                    obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, h10⟩ := hlane
                    refine ⟨h1, h2, h3, h4, h5, h6, h7, h8, ?_, ?_⟩
                    · intro id hid
                      obtain ⟨ev, he, ha1, ha2, ha3⟩ := h9 id hid
                      exact ⟨ev, List.mem_append_left _ he, ha1, ha2, ha3⟩
                    · intro tgt tc hc
                      obtain ⟨pre, ec, suf, hsp, hv1, hp1, ht1, hsuf⟩ := h10 tgt tc hc
                      refine ⟨pre, ec, suf ++ [⟨a, .refuse code, mkReceipt a (.refuse code)⟩],
                        by rw [hsp, List.append_assoc, List.cons_append]; rfl, hv1, hp1, ht1, ?_⟩
                      intro ev he hve hpe
                      rw [List.mem_append] at he
                      rcases he with h_1 | h_2
                      · exact hsuf ev h_1 hve hpe
                      · simp only [List.mem_singleton] at h_2; subst h_2; cases hve
                | accept =>
                    have hv' : specMechanisms.judge a.edition (specGetLaneState s (n + 1)).sem bp a = .accept := by
                      rw [hsem_eq]; exact hv
                    have hstep := specLaneInv_accept_step hW_orig (l := n + 1) (a := a) hv'
                    have hbne : (n + 1 == baseLane) = false := beq_false_of_ne (Nat.succ_ne_zero n)
                    dsimp only at hstep
                    rw [hsem_eq, hlog_eq, hbne] at hstep
                    exact hstep
          · have hlane := hlanes (m + 1)
            dsimp only [SpecLaneInv, specGetLaneState, specGetLaneLog] at hlane ⊢
            rw [BinTrie.get_set_ne _ n m _ hnm]
            exact hlane

theorem specWorldInv_reachable : ∀ s, Reachable unifiedSpec s → SpecWorldInv s := by
  intro s hr
  induction hr with
  | deploy p0 k0 => exact specWorldInv_deploy p0 k0
  | laneStep _ l a _ ih => exact specWorldInv_applyLaneStep ih l a
  | @reactionStep s0 _ l rid tr ih =>
      simp only [unifiedSpec, specShell, specStepReaction]
      cases hcr : specMechanisms.computeReaction (specGetLaneState s0 l).sem s0.baseLen (specGetLaneLog s0 l).length rid tr with
      | none => exact ih
      | some em =>
          simp only []
          let emitted : StampedAct := {
            actId := em.actId, time := em.time, edition := em.edition, basePt := s0.baseLen,
            cause := some em.cause,
            raw := { sender := .reaction rid, auth := none, usedPerm := em.usedPerm,
                     payload := em.payload, basedOn := some tr.actId, versionParts := em.versionParts,
                     actSteps := 1, actBytes := 1, sig := none } }
          change SpecWorldInv
            (match (specApplyLaneStep specMechanisms s0 l emitted).2.1 with
             | .accept => ((specApplyLaneStep specMechanisms s0 l emitted).1, some emitted)
             | .refuse _ => (s0, none)).1
          cases hv : (specApplyLaneStep specMechanisms s0 l emitted).2.1 with
          | refuse _ => exact ih
          | accept => exact specWorldInv_applyLaneStep ih l emitted
  | blobPut _ _ _ _ ih => exact ih
  | blobErase _ _ _ _ _ ih => exact ih
  | emailStore _ _ _ ih => exact ih
  | emailErase _ _ ih => exact ih

/-! ===========================================================================
    SECTION 3 — PROOFS OF ALL 51 LAWS ON `unifiedSpec`
    =========================================================================== -/

private theorem spec_verdict_eq (s : unifiedSpec.State) (l : LaneId) (a : StampedAct) :
    (unifiedSpec.applyLaneStep s l a).2.1 =
      judgeAct a.edition (specGovFiber (specGetLaneState s l).sem)
        (specPartFiber (specGetLaneState s l).sem)
        (specLookupPolicy s.basePolHist s.latestPol a.basePt) a := by
  cases l with
  | zero => rfl
  | succ n =>
      simp only [unifiedSpec, specShell, specApplyLaneStep, specStepLocal, specGetLaneState, specMechanisms]
      cases s.otherLanes.get n <;> rfl

private theorem spec_step_sem_accept (s : unifiedSpec.State) (l : LaneId) (a : StampedAct)
    (hacc : (unifiedSpec.applyLaneStep s l a).2.1 = .accept) :
    (specGetLaneState (unifiedSpec.applyLaneStep s l a).1 l).sem =
      { (specGetLaneState s l).sem with accLog := (specGetLaneState s l).sem.accLog ++ [a] } := by
  have hj := spec_verdict_eq s l a
  rw [hacc] at hj
  cases l with
  | zero =>
      simp only [unifiedSpec, specShell, specApplyLaneStep, specStepLocal, specGetLaneState, specMechanisms] at hj ⊢
      rw [← hj]
  | succ n =>
      simp only [unifiedSpec, specShell, specApplyLaneStep, specStepLocal, specGetLaneState,
        BinTrie.get_set_eq, specMechanisms] at hj ⊢
      cases hg : s.otherLanes.get n with
      | none => rw [hg] at hj; simp only [← hj]
      | some e => rw [hg] at hj; simp only [← hj]

private theorem spec_step_sem_refuse (s : unifiedSpec.State) (l : LaneId) (a : StampedAct)
    (href : (unifiedSpec.applyLaneStep s l a).2.1.isAccept = false) :
    (specGetLaneState (unifiedSpec.applyLaneStep s l a).1 l).sem =
      (specGetLaneState s l).sem := by
  cases l with
  | zero =>
      simp only [unifiedSpec, specShell, specApplyLaneStep, specStepLocal, specGetLaneState] at href ⊢
      cases hv : specMechanisms.judge a.edition s.baseState.sem
          (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
      | accept => simp [hv, Verdict.isAccept] at href
      | refuse _ => rfl
  | succ n =>
      simp only [unifiedSpec, specShell, specApplyLaneStep, specStepLocal, specGetLaneState,
        BinTrie.get_set_eq] at href ⊢
      cases hg : s.otherLanes.get n with
      | none =>
          rw [hg] at href
          cases hv : specMechanisms.judge a.edition (initSpecLane (n + 1) s.genesis).sem
              (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
          | accept => simp [hv, Verdict.isAccept] at href
          | refuse _ => rfl
      | some e =>
          rw [hg] at href
          cases hv : specMechanisms.judge a.edition e.state.sem
              (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
          | accept => simp [hv, Verdict.isAccept] at href
          | refuse _ => rfl

private theorem spec_step_sem_other (s : unifiedSpec.State) (l1 l2 : LaneId) (a : StampedAct)
    (hne : l1 ≠ l2) :
    (specGetLaneState (unifiedSpec.applyLaneStep s l1 a).1 l2).sem =
      (specGetLaneState s l2).sem := by
  cases l1 with
  | zero =>
      cases l2 with
      | zero => exact absurd rfl hne
      | succ _ => rfl
  | succ n1 =>
      cases l2 with
      | zero => rfl
      | succ n2 =>
          have hn : n1 ≠ n2 := fun h => hne (congrArg Nat.succ h)
          simp only [unifiedSpec, specShell, specApplyLaneStep, specGetLaneState,
            BinTrie.get_set_ne _ n1 n2 _ hn]

private theorem spec_basePolicyAt_after_nonbase (s : unifiedSpec.State) (l : LaneId) (a : StampedAct)
    (hne : l ≠ baseLane) (bp : BasePoint) :
    unifiedSpec.basePolicyAt (unifiedSpec.applyLaneStep s l a).1 bp = unifiedSpec.basePolicyAt s bp := by
  cases l with
  | zero => exact absurd rfl hne
  | succ _ => rfl

-- Clean projection lemmas so rewriting observers NEVER unfolds `unifiedSpec.applyLaneStep`!
private theorem spec_gov_eq (s : unifiedSpec.State) (l : LaneId) :
    unifiedSpec.laneGov s l = (specGovFiber (specGetLaneState s l).sem).gov := rfl
private theorem spec_basePt_eq (s : unifiedSpec.State) (l : LaneId) :
    unifiedSpec.laneBasePt s l = (specGovFiber (specGetLaneState s l).sem).basePt := rfl
private theorem spec_hasPerm_eq (s : unifiedSpec.State) (pid : PermId) :
    unifiedSpec.hasPerm s pid = govHasPerm (specGovFiber (specGetLaneState s (permHomeLane pid)).sem) pid := rfl
private theorem spec_canSee_eq (s : unifiedSpec.State) (u : Party) (l : LaneId) (p : PartId) :
    unifiedSpec.canSee s u l p = canSeeGov (specGovFiber (specGetLaneState s l).sem) u p := rfl
private theorem spec_canWrite_eq (s : unifiedSpec.State) (u : Party) (l : LaneId) (p : PartId) :
    unifiedSpec.canWrite s u l p = canWriteGov (specGovFiber (specGetLaneState s l).sem) u p := rfl
private theorem spec_readPart_eq (s : unifiedSpec.State) (u : Party) (l : LaneId) (p : PartId) (idx : Option Nat) :
    unifiedSpec.readPart s u l p idx =
      readPartGuarded (specGovFiber (specGetLaneState s l).sem) (specPartFiber (specGetLaneState s l).sem p)
        ((specParentLane l).map (fun par => (specGovFiber (specGetLaneState s par).sem, specPartFiber (specGetLaneState s par).sem p)))
        u p idx := by
  simp only [unifiedSpec, specShell, specMechanisms]
  cases specParentLane l <;> rfl
private theorem spec_indexStale_eq (s : unifiedSpec.State) (l : LaneId) (p : PartId) (idx : IndexId) :
    unifiedSpec.indexIsStale s l p idx = lookupStale (specPartFiber (specGetLaneState s l).sem p).cur.indexStale idx := rfl
private theorem spec_partyCount_eq (s : unifiedSpec.State) (u : Party) (l : LaneId) (p : PartId) :
    unifiedSpec.partyCount s u l p = lookupCount (specPartFiber (specGetLaneState s l).sem p).partyCounts u := rfl
private theorem spec_basePolicyAt_eq (s : unifiedSpec.State) (bp : BasePoint) :
    unifiedSpec.basePolicyAt s bp = specLookupPolicy s.basePolHist s.latestPol bp := rfl

theorem spec_law_7 : Law_7 unifiedSpec := by
  intro s _ l a
  rw [spec_basePt_eq, spec_basePt_eq]
  cases hv : (unifiedSpec.applyLaneStep s l a).2.1 with
  | refuse _ =>
      rw [spec_step_sem_refuse s l a (by simp [hv, Verdict.isAccept])]; exact Nat.le_refl _
  | accept =>
      rw [spec_step_sem_accept s l a hv]
      unfold specGovFiber; rw [foldGovFiber_append]
      exact stepGovFiber_basePt_ge _ a

private theorem spec_basePolicyAt_unchanged_of_policy_eq {s : unifiedSpec.State} (hW : SpecWorldInv s)
    (a : StampedAct)
    (hpol : ∀ bp, policyOfGov bp (stepGovFiber (specGovFiber s.baseState.sem) a) =
                  policyOfGov bp (specGovFiber s.baseState.sem)) :
    ∀ bp, unifiedSpec.basePolicyAt (unifiedSpec.applyLaneStep s baseLane a).1 bp =
          unifiedSpec.basePolicyAt s bp := by
  obtain ⟨hnone, hlat_eq, _, _, _, _⟩ := hW
  intro bp
  simp only [unifiedSpec, specShell, specApplyLaneStep, specStepLocal, baseLane]
  cases hv : specMechanisms.judge a.edition s.baseState.sem
      (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
  | refuse _ =>
      unfold specLookupPolicy
      by_cases heq : s.baseLen + 1 = bp
      · subst heq
        simp only [BinTrie.get_set_eq, hnone (s.baseLen + 1) (by omega), specMechanisms, hlat_eq, policyOfGov]
      · rw [BinTrie.get_set_ne _ (s.baseLen + 1) bp _ heq]
        cases s.basePolHist.get bp with
        | some pol => rfl
        | none => simp only [specMechanisms, hlat_eq, policyOfGov]
  | accept =>
      unfold specLookupPolicy
      have hg' : specGovFiber { s.baseState.sem with accLog := s.baseState.sem.accLog ++ [a] } =
          stepGovFiber (specGovFiber s.baseState.sem) a := foldGovFiber_append _ _ _ _
      have heq_pol : { policyOfGov (s.baseLen + 1) (specGovFiber { s.baseState.sem with accLog := s.baseState.sem.accLog ++ [a] }) with basePt := bp } =
          { s.latestPol with basePt := bp } := by
        rw [hg', hlat_eq]
        have hp1 := hpol bp
        simpa [policyOfGov] using hp1
      by_cases heq : s.baseLen + 1 = bp
      · subst heq
        simp only [BinTrie.get_set_eq, hnone (s.baseLen + 1) (by omega), specMechanisms]
        exact heq_pol
      · rw [BinTrie.get_set_ne _ (s.baseLen + 1) bp _ heq]
        cases s.basePolHist.get bp with
        | some pol => rfl
        | none => simp only [specMechanisms]; exact heq_pol

private theorem spec_basePolicyAt_unchanged_any_lane {s : unifiedSpec.State} (hW : SpecWorldInv s)
    (l : LaneId) (a : StampedAct)
    (hpol : ∀ bp, policyOfGov bp (stepGovFiber (specGovFiber s.baseState.sem) a) =
                  policyOfGov bp (specGovFiber s.baseState.sem)) :
    ∀ bp, unifiedSpec.basePolicyAt (unifiedSpec.applyLaneStep s l a).1 bp =
          unifiedSpec.basePolicyAt s bp := by
  cases l with
  | zero => exact spec_basePolicyAt_unchanged_of_policy_eq hW a hpol
  | succ _ => intro _; rfl

theorem spec_law_9 : Law_9 unifiedSpec := by
  intro s hr a p _ hp
  dsimp only
  exact spec_basePolicyAt_unchanged_of_policy_eq (specWorldInv_reachable s hr) a
    (fun bp => stepGovFiber_writeFact_policy _ a bp p hp)

theorem spec_law_10 : Law_10 unifiedSpec := by
  intro s hr l a part rid prog voices hpay
  have hW := specWorldInv_reachable s hr
  have hlid : (specGovFiber (specGetLaneState s l).sem).laneId = l := by
    have h1 := (hW.2.2.2.2.2 l).1
    unfold specGovFiber; rw [foldGovFiber_laneId]; exact h1
  refine ⟨fun hne => ?_, fun hlb hnw => ?_⟩
  · rw [spec_verdict_eq]
    unfold judgeAct
    cases henv : judgeEnvelope _ a with
    | refuse _ => rfl
    | accept =>
        simp only [hpay, judgeGovAct, hlid]
        have hb : (l == baseLane) = false := beq_false_of_ne hne
        simp [hb, Verdict.isAccept]
  · subst hlb
    rw [spec_verdict_eq]
    unfold judgeAct
    cases henv : judgeEnvelope _ a with
    | refuse _ => rfl
    | accept =>
        simp only [hpay, judgeGovAct, hlid, beq_self_eq_true, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
        have hnw' : (specLookupPolicy s.basePolHist s.latestPol a.basePt).wideningAllowed = false := hnw
        simp [hnw', Verdict.isAccept]

theorem spec_law_11 : Law_11 unifiedSpec :=
  ⟨fun ed site prog sb bb view => runVMImpl_bounds ed site prog sb bb view,
   fun _ _ => Nat.le_refl 1,
   fun ed site op rest bb view => runVMImpl_zero_budget ed site op rest bb view⟩

theorem spec_law_12 : Law_12 unifiedSpec := by
  intro ed prog sb bb view
  exact ⟨(runVMImpl_bounds ed .laneRule prog sb bb view).1,
         (runVMImpl_bounds ed .indexFold prog sb bb view).1,
         (runVMImpl_bounds ed .signInVerifier prog sb bb view).1,
         (runVMImpl_bounds ed .storedReaction prog sb bb view).1⟩

private theorem judgeAct_irrel_basePt_firedCauses
    (g : GovFiber) (bp' : BasePoint) (fc' : List (ReactionId × ActId))
    (getPF : PartId → PartFiber) (bpol : BasePolicySlice) (act' : StampedAct) :
    judgeAct act'.edition { g with basePt := bp', firedCauses := fc' } getPF bpol act' =
    judgeAct act'.edition g getPF bpol act' := by
  unfold judgeAct
  cases judgeEnvelope bpol act' with
  | refuse _ => rfl
  | accept =>
      cases act'.raw.payload with
      | writeFact _ _ _ _ _ => rfl
      | govAct act _ => cases act <;> rfl
      | grantPerm _ => rfl
      | revokePerm _ => rfl
      | installCode site _ _ _ _ => cases site <;> rfl
      | _ => rfl

private theorem lookupCount_incCount_ne (counts : List (Party × Nat)) (u1 u2 : Party) (hne : u1 ≠ u2) :
    lookupCount (incCount counts u1) u2 = lookupCount counts u2 := by
  unfold incCount lookupCount
  by_cases hany : (counts.any fun (p, _) => p == u1) = true
  · simp only [hany, ↓reduceIte]
    clear hany
    induction counts with
    | nil => rfl
    | cons x xs ih =>
        simp only [List.map]
        by_cases hx1 : x.1 = u1
        · subst hx1
          have hb2 : (x.1 == u2) = false := beq_false_of_ne hne
          simp only [beq_self_eq_true, ↓reduceIte, List.find?, hb2]
          exact ih
        · have hb1 : (x.1 == u1) = false := beq_false_of_ne hx1
          simp only [hb1, Bool.false_eq_true, ↓reduceIte, List.find?]
          cases hx2 : (x.1 == u2) with
          | true => rfl
          | false => exact ih
  · simp only [hany]
    have hb : (u1 == u2) = false := beq_false_of_ne hne
    simp [hb]

theorem spec_law_13 : Law_13 unifiedSpec := by
  constructor
  · intro s hr l aRule rid p prog lperm a hpay
    dsimp only
    have hW := specWorldInv_reachable s hr
    have hbp_eq : ∀ bp, unifiedSpec.basePolicyAt (unifiedSpec.applyLaneStep s l aRule).1 bp =
        unifiedSpec.basePolicyAt s bp :=
      spec_basePolicyAt_unchanged_any_lane hW l aRule (fun bp => by simp [stepGovFiber, hpay, policyOfGov])
    cases hvR : (unifiedSpec.applyLaneStep s l aRule).2.1 with
    | refuse _ =>
        have hsem := spec_step_sem_refuse s l aRule (by simp [hvR, Verdict.isAccept])
        have hvEq : (unifiedSpec.applyLaneStep (unifiedSpec.applyLaneStep s l aRule).1 l a).2.1 =
            (unifiedSpec.applyLaneStep s l a).2.1 := by
          rw [spec_verdict_eq, spec_verdict_eq, hsem]
          have hbp := hbp_eq a.basePt
          rw [spec_basePolicyAt_eq, spec_basePolicyAt_eq] at hbp
          rw [hbp]
        exact ⟨fun h => by rw [hvEq]; exact h, fun _ => hvEq⟩
    | accept =>
        have hsem := spec_step_sem_accept s l aRule hvR
        have hbp := hbp_eq a.basePt
        rw [spec_basePolicyAt_eq, spec_basePolicyAt_eq] at hbp
        have hg_eq : specGovFiber (specGetLaneState (unifiedSpec.applyLaneStep s l aRule).1 l).sem =
            { specGovFiber (specGetLaneState s l).sem with
              basePt := Nat.max (specGovFiber (specGetLaneState s l).sem).basePt aRule.basePt
              firedCauses := match aRule.cause with
                | some c => (c.reactionId, c.triggerActId) :: (specGovFiber (specGetLaneState s l).sem).firedCauses
                | none   => (specGovFiber (specGetLaneState s l).sem).firedCauses } := by
          rw [hsem]; unfold specGovFiber; rw [foldGovFiber_append]; simp only [stepGovFiber, hpay]
          cases aRule.cause <;> rfl
        have hpf_eq : ∀ pt, specPartFiber (specGetLaneState (unifiedSpec.applyLaneStep s l aRule).1 l).sem pt =
            if p == pt then
              { specPartFiber (specGetLaneState s l).sem pt with
                rules := (rid, prog) :: (specPartFiber (specGetLaneState s l).sem pt).rules }
            else specPartFiber (specGetLaneState s l).sem pt := by
          intro pt
          rw [hsem]; unfold specPartFiber; rw [foldPartFiber_append]
          simp only [actInPartFiber, ActPayload.targetPart?, hpay, stepPartFiber]
        refine ⟨?_, ?_⟩
        · intro href
          rw [spec_verdict_eq] at href ⊢
          rw [hbp, hg_eq, judgeAct_irrel_basePt_firedCauses]
          unfold judgeAct at href ⊢
          cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
          | refuse _ => rfl
          | accept =>
              simp only [henv] at href ⊢
              cases hpA : a.raw.payload with
              | writeFact pt e k rv rep =>
                  simp only [hpA] at href ⊢
                  rw [hpf_eq pt]
                  by_cases hpp : p = pt
                  · subst hpp
                    simp only [beq_self_eq_true, ↓reduceIte]
                    exact judgeWriteFact_add_rule_refuse a.edition _ _ _ a p e k rep rid prog href
                  · have hne : (p == pt) = false := beq_false_of_ne hpp
                    simp only [hne, Bool.false_eq_true, ↓reduceIte]
                    exact href
              | callOutIntent pt _ =>
                  simp only [hpA] at href ⊢
                  by_cases hpp : p = pt
                  · subst hpp; rw [hpf_eq p]; simp only [beq_self_eq_true, ↓reduceIte]; exact href
                  · rw [hpf_eq pt]; simp only [beq_false_of_ne hpp, Bool.false_eq_true, ↓reduceIte]; exact href
              | callOutResult pt _ _ =>
                  simp only [hpA] at href ⊢
                  by_cases hpp : p = pt
                  · subst hpp; rw [hpf_eq p]; simp only [beq_self_eq_true, ↓reduceIte]; exact href
                  · rw [hpf_eq pt]; simp only [beq_false_of_ne hpp, Bool.false_eq_true, ↓reduceIte]; exact href
              | putBlobRef pt _ _ _ _ =>
                  simp only [hpA] at href ⊢
                  by_cases hpp : p = pt
                  · subst hpp; rw [hpf_eq p]; simp only [beq_self_eq_true, ↓reduceIte]; exact href
                  · rw [hpf_eq pt]; simp only [beq_false_of_ne hpp, Bool.false_eq_true, ↓reduceIte]; exact href
              | customWaist2 _ pt _ =>
                  simp only [hpA] at href ⊢
                  by_cases hpp : p = pt
                  · subst hpp; rw [hpf_eq p]; simp only [beq_self_eq_true, ↓reduceIte]; exact href
                  · rw [hpf_eq pt]; simp only [beq_false_of_ne hpp, Bool.false_eq_true, ↓reduceIte]; exact href
              | _ => simp only [hpA] at href ⊢; exact href
        · intro hrec
          rw [spec_verdict_eq, spec_verdict_eq, hbp, hg_eq, judgeAct_irrel_basePt_firedCauses]
          unfold judgeAct
          cases judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
          | refuse _ => rfl
          | accept =>
              cases hpA : a.raw.payload <;> simp [ActPayload.isRecoveryOrFixedPath, hpA] at hrec ⊢
  · intro s hr l p_sec p_rule a_sec a hsec ha hcond _
    dsimp only
    have hW := specWorldInv_reachable s hr
    have hbp_eq : unifiedSpec.basePolicyAt (unifiedSpec.applyLaneStep s l a_sec).1 a.basePt =
        unifiedSpec.basePolicyAt s a.basePt :=
      spec_basePolicyAt_unchanged_any_lane hW l a_sec
        (fun bp => stepGovFiber_writeFact_policy _ a_sec bp p_sec hsec) a.basePt
    rw [spec_basePolicyAt_eq, spec_basePolicyAt_eq] at hbp_eq
    cases hvS : (unifiedSpec.applyLaneStep s l a_sec).2.1 with
    | refuse _ =>
        have hsem := spec_step_sem_refuse s l a_sec (by simp [hvS, Verdict.isAccept])
        rw [spec_verdict_eq, spec_verdict_eq, hsem, hbp_eq]
    | accept =>
        have hsem := spec_step_sem_accept s l a_sec hvS
        cases hpS : a_sec.raw.payload with
        | writeFact ptS eS kS rvS repS =>
            simp only [ActPayload.isPurePartWrite, hpS, beq_iff_eq] at hsec
            subst hsec
            cases hpA : a.raw.payload with
            | writeFact ptA eA kA rvA repA =>
                simp only [ActPayload.isPurePartWrite, hpA, beq_iff_eq] at ha
                subst ha
                have hg_eq : specGovFiber (specGetLaneState (unifiedSpec.applyLaneStep s l a_sec).1 l).sem =
                    { specGovFiber (specGetLaneState s l).sem with
                      basePt := Nat.max (specGovFiber (specGetLaneState s l).sem).basePt a_sec.basePt
                      firedCauses := match a_sec.cause with
                        | some c => (c.reactionId, c.triggerActId) :: (specGovFiber (specGetLaneState s l).sem).firedCauses
                        | none   => (specGovFiber (specGetLaneState s l).sem).firedCauses } := by
                  rw [hsem]; unfold specGovFiber; rw [foldGovFiber_append]; simp only [stepGovFiber, hpS]
                  cases a_sec.cause <;> rfl
                rw [spec_verdict_eq, spec_verdict_eq, hbp_eq, hg_eq, judgeAct_irrel_basePt_firedCauses]
                unfold judgeAct
                cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
                | refuse _ => rfl
                | accept =>
                    simp only [hpA]
                    rcases hcond with hne | ⟨hns, hsend_ne, huS, huA⟩
                    · have hpf : specPartFiber (specGetLaneState (unifiedSpec.applyLaneStep s l a_sec).1 l).sem ptA =
                          specPartFiber (specGetLaneState s l).sem ptA := by
                        rw [hsem]; unfold specPartFiber; rw [foldPartFiber_append]
                        have hbf : (ptS == ptA) = false := beq_false_of_ne hne
                        simp [actInPartFiber, ActPayload.targetPart?, hpS, hbf]
                      rw [hpf]
                    · by_cases hpp : ptS = ptA
                      · subst hpp
                        have hns' : canSeeGov (specGovFiber (specGetLaneState s l).sem) a.raw.sender ptS = false := hns
                        have hpf : specPartFiber (specGetLaneState (unifiedSpec.applyLaneStep s l a_sec).1 l).sem ptS =
                            stepPartFiber (specPartFiber (specGetLaneState s l).sem ptS) a_sec := by
                          rw [hsem]; unfold specPartFiber; rw [foldPartFiber_append]
                          simp [actInPartFiber, ActPayload.targetPart?, hpS]
                        have hlim_eq : checkLaneLimits (specGovFiber (specGetLaneState s l).sem)
                            (stepPartFiber (specPartFiber (specGetLaneState s l).sem ptS) a_sec) a =
                            checkLaneLimits (specGovFiber (specGetLaneState s l).sem)
                            (specPartFiber (specGetLaneState s l).sem ptS) a := by
                          unfold checkLaneLimits
                          simp only [stepPartFiber, hpS, rootLenderOf, huA, huS]
                          rw [lookupCount_incCount_ne _ a_sec.raw.sender a.raw.sender hsend_ne]
                        have hrules_eq : (stepPartFiber (specPartFiber (specGetLaneState s l).sem ptS) a_sec).rules =
                            (specPartFiber (specGetLaneState s l).sem ptS).rules := by
                          simp [stepPartFiber, hpS]
                        rw [hpf]
                        unfold judgeWriteFact
                        rw [hlim_eq]
                        simp only [hns', hrules_eq, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
                      · have hpf : specPartFiber (specGetLaneState (unifiedSpec.applyLaneStep s l a_sec).1 l).sem ptA =
                            specPartFiber (specGetLaneState s l).sem ptA := by
                          rw [hsem]; unfold specPartFiber; rw [foldPartFiber_append]
                          have hbf : (ptS == ptA) = false := beq_false_of_ne hpp
                          simp [actInPartFiber, ActPayload.targetPart?, hpS, hbf]
                        rw [hpf]
            | _ => simp [ActPayload.isPurePartWrite, hpA] at ha
        | _ => simp [ActPayload.isPurePartWrite, hpS] at hsec

theorem spec_law_14 : Law_14 unifiedSpec := by
  intro s hr l aFold idxId p prog lperm hpay
  dsimp only
  have hW := specWorldInv_reachable s hr
  have hbp_eq : ∀ bp, unifiedSpec.basePolicyAt (unifiedSpec.applyLaneStep s l aFold).1 bp =
      unifiedSpec.basePolicyAt s bp :=
    spec_basePolicyAt_unchanged_any_lane hW l aFold (fun bp => by simp [stepGovFiber, hpay, policyOfGov])
  cases hvF : (unifiedSpec.applyLaneStep s l aFold).2.1 with
  | refuse _ =>
      have hsem := spec_step_sem_refuse s l aFold (by simp [hvF, Verdict.isAccept])
      refine ⟨fun a pW _ => ?_, fun p2 idx2 _ => ?_⟩
      · rw [spec_verdict_eq, spec_verdict_eq, hsem]
        have hbp := hbp_eq a.basePt; rw [spec_basePolicyAt_eq, spec_basePolicyAt_eq] at hbp; rw [hbp]
      · rw [spec_indexStale_eq, spec_indexStale_eq, hsem]
  | accept =>
      have hsem := spec_step_sem_accept s l aFold hvF
      have hg_eq : specGovFiber (specGetLaneState (unifiedSpec.applyLaneStep s l aFold).1 l).sem =
          { specGovFiber (specGetLaneState s l).sem with
            basePt := Nat.max (specGovFiber (specGetLaneState s l).sem).basePt aFold.basePt
            firedCauses := match aFold.cause with
              | some c => (c.reactionId, c.triggerActId) :: (specGovFiber (specGetLaneState s l).sem).firedCauses
              | none   => (specGovFiber (specGetLaneState s l).sem).firedCauses } := by
        rw [hsem]; unfold specGovFiber; rw [foldGovFiber_append]; simp only [stepGovFiber, hpay]
        cases aFold.cause <;> rfl
      have hpf_eq : ∀ pt, specPartFiber (specGetLaneState (unifiedSpec.applyLaneStep s l aFold).1 l).sem pt =
          if p == pt then
            { specPartFiber (specGetLaneState s l).sem pt with
              folds := (idxId, prog) :: (specPartFiber (specGetLaneState s l).sem pt).folds }
          else specPartFiber (specGetLaneState s l).sem pt := by
        intro pt
        rw [hsem]; unfold specPartFiber; rw [foldPartFiber_append]
        simp only [actInPartFiber, ActPayload.targetPart?, hpay, stepPartFiber]
      refine ⟨fun a pW hpW => ?_, fun p2 idx2 _ => ?_⟩
      · cases hpA : a.raw.payload with
        | writeFact ptW eW kW rvW repW =>
            simp only [ActPayload.isPurePartWrite, hpA, beq_iff_eq] at hpW
            subst hpW
            have hbp := hbp_eq a.basePt; rw [spec_basePolicyAt_eq, spec_basePolicyAt_eq] at hbp
            rw [spec_verdict_eq, spec_verdict_eq, hbp, hg_eq, judgeAct_irrel_basePt_firedCauses]
            unfold judgeAct
            cases judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
            | refuse _ => rfl
            | accept =>
                simp only [hpA, hpf_eq ptW]
                split <;> rfl
        | _ => simp [ActPayload.isPurePartWrite, hpA] at hpW
      · rw [spec_indexStale_eq, spec_indexStale_eq, hpf_eq p2]
        split <;> rfl

theorem spec_law_15 : Law_15 unifiedSpec := by
  intro s hr l a p intentId val hpay hacc
  have hW := specWorldInv_reachable s hr
  rw [spec_verdict_eq] at hacc
  unfold judgeAct at hacc
  cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
  | refuse _ => rw [henv] at hacc; cases hacc
  | accept =>
      rw [henv] at hacc
      simp only [hpay] at hacc
      split at hacc; · cases hacc
      split at hacc; · cases hacc
      split at hacc; · cases hacc
      split at hacc; · cases hacc
      rename_i hint
      have hint_t : (specGovFiber (specGetLaneState s l).sem).acceptedIntents.any (· == intentId) = true := by
        cases h : (specGovFiber (specGetLaneState s l).sem).acceptedIntents.any (· == intentId) <;> simp_all
      obtain ⟨id', hm, hid⟩ := List.any_eq_true.mp hint_t
      have hid' : id' = intentId := beq_iff_eq.mp hid
      subst hid'
      exact (hW.2.2.2.2.2 l).2.2.2.2.2.2.2.2.1 id' hm

theorem spec_law_16 : Law_16 unifiedSpec := by
  intro s hr l pid w hm
  have hW := specWorldInv_reachable s hr
  obtain ⟨h1, h2⟩ := (hW.2.2.2.2.2 l).2.2.2.1 pid w hm
  refine ⟨fun hlb => ?_, fun hne => ?_⟩
  · obtain ⟨k, hk⟩ := h1 hlb
    exact ⟨k, List.any_eq_true.mpr ⟨(pid, k), hk, by simp⟩⟩
  · exact List.any_eq_true.mpr ⟨pid, h2 hne, by simp⟩

theorem spec_law_17 : Law_17 unifiedSpec := by
  intro s hr l a act voices hpay hfive hacc
  rw [spec_verdict_eq] at hacc
  unfold judgeAct at hacc
  cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
  | refuse _ => rw [henv] at hacc; cases hacc
  | accept =>
      rw [henv] at hacc
      simp only [hpay] at hacc
      have hq : hasQuorum (specGovFiber (specGetLaneState s l).sem)
          (specLookupPolicy s.basePolHist s.latestPol a.basePt) voices = true :=
        judgeGovAct_five_hasQuorum hfive hacc
      unfold hasQuorum at hq
      exact Nat.le_trans (of_decide_eq_true hq)
        (voiceWeight_le_of_subset _ _ _ (verifiedVoices_subset _ _ voices))

theorem spec_law_18 : Law_18 unifiedSpec := by
  intro s hr l _
  exact (specWorldInv_reachable s hr).2.2.2.2.2 l |>.2.2.1

theorem spec_law_19 : Law_19 unifiedSpec := by
  intro s hr l aLim lim voices a hpay hrec
  dsimp only
  intro hacc
  have hW := specWorldInv_reachable s hr
  have hbp_eq : unifiedSpec.basePolicyAt (unifiedSpec.applyLaneStep s l aLim).1 a.basePt =
      unifiedSpec.basePolicyAt s a.basePt :=
    spec_basePolicyAt_unchanged_any_lane hW l aLim (fun bp => by simp [stepGovFiber, hpay, policyOfGov]) a.basePt
  rw [spec_basePolicyAt_eq, spec_basePolicyAt_eq] at hbp_eq
  cases hvL : (unifiedSpec.applyLaneStep s l aLim).2.1 with
  | refuse _ =>
      have hsem := spec_step_sem_refuse s l aLim (by simp [hvL, Verdict.isAccept])
      rw [spec_verdict_eq] at hacc ⊢
      rw [hsem, hbp_eq]; exact hacc
  | accept =>
      have hsem := spec_step_sem_accept s l aLim hvL
      have hg_eq : specGovFiber (specGetLaneState (unifiedSpec.applyLaneStep s l aLim).1 l).sem =
          { specGovFiber (specGetLaneState s l).sem with
            basePt := Nat.max (specGovFiber (specGetLaneState s l).sem).basePt aLim.basePt
            firedCauses := match aLim.cause with
              | some c => (c.reactionId, c.triggerActId) :: (specGovFiber (specGetLaneState s l).sem).firedCauses
              | none   => (specGovFiber (specGetLaneState s l).sem).firedCauses
            limits := lim } := by
        rw [hsem]; unfold specGovFiber; rw [foldGovFiber_append]; simp only [stepGovFiber, hpay]
        cases aLim.cause <;> rfl
      rw [spec_verdict_eq] at hacc ⊢
      rw [hbp_eq, hg_eq]
      unfold judgeAct at hacc ⊢
      cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
      | refuse _ => rw [henv] at hacc; cases hacc
      | accept =>
          rw [henv] at hacc
          cases hpA : a.raw.payload <;> simp [ActPayload.isRecoveryOrFixedPath, hpA] at hrec hacc ⊢
          all_goals first | exact hacc | (cases ‹GovAction› <;> exact hacc)

theorem spec_law_20 : Law_20 unifiedSpec := by
  constructor
  · intro s hr
    exact (specWorldInv_reachable s hr).2.2.2.2.2 baseLane |>.2.2.1.2.2.2.2.2.2 rfl
  · intro s hr l hcl
    refine ⟨fun a p hp => ?_, fun u p idx hsee => ?_⟩
    · cases hpA : a.raw.payload <;> simp [ActPayload.isPurePartWrite, hpA] at hp
      rw [spec_verdict_eq]
      unfold judgeAct
      cases judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
      | refuse _ => rfl
      | accept =>
          simp only [hpA, judgeWriteFact]
          have hcl' : (specGovFiber (specGetLaneState s l).sem).gov.closed = true := hcl
          simp [hcl', Verdict.isAccept]
    · rw [spec_readPart_eq]
      simp only [readPartGuarded]
      have hsee' : canSeeGov (specGovFiber (specGetLaneState s l).sem) u p = true := hsee
      simp only [hsee', Bool.not_true, Bool.false_eq_true, ↓reduceIte]
      cases specParentLane l with
      | none => rfl
      | some par =>
          simp only [Option.map]
          split <;> rfl

theorem spec_law_21 : Law_21 unifiedSpec := by
  refine ⟨fun _ _ => rfl, ?_, ?_⟩
  · intro s hr l a cfg voices hpay hacc
    rw [spec_verdict_eq] at hacc
    unfold judgeAct at hacc
    cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
    | refuse _ => rw [henv] at hacc; cases hacc
    | accept =>
        rw [henv] at hacc
        simp only [hpay, judgeGovAct] at hacc
        split at hacc; · cases hacc
        rename_i hq
        have hq_t : hasQuorum (specGovFiber (specGetLaneState s l).sem)
            (specLookupPolicy s.basePolHist s.latestPol a.basePt) voices = true := by
          cases h : hasQuorum (specGovFiber (specGetLaneState s l).sem)
            (specLookupPolicy s.basePolHist s.latestPol a.basePt) voices <;> simp_all
        exact Nat.le_trans (of_decide_eq_true hq_t)
          (voiceWeight_le_of_subset _ _ _ (verifiedVoices_subset _ _ voices))
  · intro s hr l a target projT voices hpay hacc
    have hW' := specWorldInv_applyLaneStep (specWorldInv_reachable s hr) l a
    refine ⟨?_, (hW'.2.2.2.2.2 l).2.2.1⟩
    rw [spec_verdict_eq] at hacc
    unfold judgeAct at hacc
    cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
    | refuse _ => rw [henv] at hacc; cases hacc
    | accept =>
        rw [henv] at hacc
        simp only [hpay, judgeGovAct] at hacc
        cases hen : (specGovFiber (specGetLaneState s l).sem).gov.silence.enabled
        · simp [hen] at hacc
        · exact hen

theorem spec_law_22 : Law_22 unifiedSpec := by
  intro s hr a part rid prog w voices hpay hacc
  rw [spec_verdict_eq] at hacc
  unfold judgeAct at hacc
  cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
  | refuse _ => rw [henv] at hacc; cases hacc
  | accept =>
      rw [henv] at hacc
      simp only [hpay, judgeGovAct] at hacc
      have hlid : (specGovFiber (specGetLaneState s baseLane).sem).laneId = baseLane := by
        have h1 := ((specWorldInv_reachable s hr).2.2.2.2.2 baseLane).1
        unfold specGovFiber; rw [foldGovFiber_laneId]; exact h1
      rw [hlid] at hacc
      simp only [beq_self_eq_true, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hacc
      split at hacc; · cases hacc
      split at hacc; · cases hacc
      rename_i hor
      by_cases hq : hasQuorum (specGovFiber (specGetLaneState s baseLane).sem)
          (specLookupPolicy s.basePolHist s.latestPol a.basePt) voices = true
      · left
        exact Nat.le_trans (of_decide_eq_true hq)
          (voiceWeight_le_of_subset _ _ _ (verifiedVoices_subset _ _ voices))
      · right
        have hdel : (specLookupPolicy s.basePolHist s.latestPol a.basePt).baseRuleDelegated.any
            (fun (p, d) => p == part && d == a.raw.sender) = true := by
          cases hq0 : hasQuorum (specGovFiber (specGetLaneState s baseLane).sem)
              (specLookupPolicy s.basePolHist s.latestPol a.basePt) voices
          · cases hd0 : (specLookupPolicy s.basePolHist s.latestPol a.basePt).baseRuleDelegated.any
                (fun (p, d) => p == part && d == a.raw.sender) <;> simp_all
          · exact absurd hq0 hq
        obtain ⟨⟨p', d'⟩, hm, heq⟩ := List.any_eq_true.mp hdel
        simp only [Bool.and_eq_true, beq_iff_eq] at heq
        obtain ⟨rfl, rfl⟩ := heq
        exact hm

theorem spec_law_23 : Law_23 unifiedSpec := by
  refine ⟨fun p0 k0 => ⟨rfl, rfl, by simp [unifiedSpec, specShell, specMechanisms, specGovFiber, initSpecLane, foldGovFiber, initGovFiber]⟩, ?_⟩
  intro s hr
  have hW := specWorldInv_reachable s hr
  refine ⟨fun pid hp => ?_, fun _ _ => ⟨rfl, rfl⟩⟩
  rw [spec_hasPerm_eq] at hp
  simp only [govHasPerm, Option.isSome_iff_exists] at hp
  obtain ⟨pr, hfind⟩ := hp
  have hfind' : (specGovFiber (specGetLaneState s (permHomeLane pid)).sem).perms.find? (fun r => r.permId == pid) = some pr := hfind
  have hmem := List.mem_of_find?_eq_some hfind'
  have hnsys := (hW.2.2.2.2.2 (permHomeLane pid)).2.2.2.2.2.1 pr hmem |>.2.2
  simp only [unifiedSpec, specShell, specMechanisms, hfind, Option.map]
  simp [hnsys]

theorem spec_law_24 : Law_24 unifiedSpec := by
  intro s hr l a spec hpay hacc
  rw [spec_verdict_eq] at hacc
  unfold judgeAct at hacc
  cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
  | refuse _ => rw [henv] at hacc; cases hacc
  | accept =>
      rw [henv] at hacc
      simp only [hpay] at hacc
      obtain ⟨_, _, _, hgiv, hholds⟩ := judgeGrantPerm_accept_meta hacc
      unfold holdsRightsGov at hholds
      rw [List.all_eq_true] at hholds
      exact ⟨hgiv, fun r hr => by
        have h := hholds r hr
        cases r <;> exact h⟩

theorem spec_law_25 : Law_25 unifiedSpec := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro s _ l a spec hpay hnp hg
    rw [spec_verdict_eq]
    unfold judgeAct
    cases judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
    | refuse _ => rfl
    | accept =>
        simp only [hpay]
        exact judgeGrantPerm_refuse_nonperson_give _ a spec hnp hg
  · intro s hr l a spec usedPid hpay hu hkind hg
    have hW := specWorldInv_reachable s hr
    rw [spec_verdict_eq]
    unfold judgeAct
    cases judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
    | refuse _ => rfl
    | accept =>
        simp only [hpay]
        apply judgeGrantPerm_refuse_borrow_give _ a spec usedPid hu hg
        intro pr hf
        have hmem := List.mem_of_find?_eq_some hf
        have hb := List.find?_some hf
        have hpid : pr.permId = usedPid := beq_iff_eq.mp hb
        have hhome := ((hW.2.2.2.2.2 l).2.2.2.2.2.1 pr hmem).2.1
        rw [hpid] at hhome
        have hf' : govFindPerm (specGovFiber (specGetLaneState s (permHomeLane usedPid)).sem) usedPid = some pr := by
          rw [hhome]; exact hf
        simp only [unifiedSpec, specShell, specMechanisms, hf', Option.map, Option.some.injEq] at hkind
        exact hkind
  · intro s hr pid hp hkind
    have hW := specWorldInv_reachable s hr
    rw [spec_hasPerm_eq] at hp
    simp only [govHasPerm, Option.isSome_iff_exists] at hp
    obtain ⟨pr, hfind⟩ := hp
    have hfind' : (specGovFiber (specGetLaneState s (permHomeLane pid)).sem).perms.find? (fun r => r.permId == pid) = some pr := hfind
    have hmem := List.mem_of_find?_eq_some hfind'
    have hprk : pr.kind = .borrow := by
      simp only [unifiedSpec, specShell, specMechanisms, hfind, Option.map, Option.some.injEq] at hkind
      exact hkind
    obtain ⟨par, hpar, hany⟩ := (hW.2.2.2.2.2 (permHomeLane pid)).2.2.2.2.2.2.2.1 pr hmem hprk
    obtain ⟨q, hqm, hqid⟩ := List.any_eq_true.mp hany
    have hqid' : q.permId = par := beq_iff_eq.mp hqid
    have hpar_lane : permHomeLane par = permHomeLane pid := by
      have hqhome := ((hW.2.2.2.2.2 (permHomeLane pid)).2.2.2.2.2.1 q hqm).2.1
      rw [hqid'] at hqhome; exact hqhome
    refine ⟨par, ?_, ?_⟩
    · simp only [unifiedSpec, specShell, specMechanisms, hfind, Option.bind, hpar]
    · rw [spec_hasPerm_eq, hpar_lane]
      simp only [govHasPerm, govFindPerm]
      cases hf2 : (specGovFiber (specGetLaneState s (permHomeLane pid)).sem).perms.find? (fun r => r.permId == par) with
      | some _ => rfl
      | none =>
          have := List.find?_eq_none.mp hf2 q hqm
          simp [hqid'] at this
  · intro s hr l a usedPid targetPid hpay hu hkind hcond
    have hW := specWorldInv_reachable s hr
    rw [spec_verdict_eq]
    unfold judgeAct
    cases judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
    | refuse _ => rfl
    | accept =>
        simp only [hpay]
        apply judgeRevokePerm_refuse_borrow _ a usedPid targetPid hu
        intro pr hf
        have hmem := List.mem_of_find?_eq_some hf
        have hb := List.find?_some hf
        have hpid : pr.permId = usedPid := beq_iff_eq.mp hb
        have hhome := ((hW.2.2.2.2.2 l).2.2.2.2.2.1 pr hmem).2.1
        rw [hpid] at hhome
        have hf' : govFindPerm (specGovFiber (specGetLaneState s (permHomeLane usedPid)).sem) usedPid = some pr := by
          rw [hhome]; exact hf
        have hk : pr.kind = .borrow := by
          simp only [unifiedSpec, specShell, specMechanisms, hf', Option.map, Option.some.injEq] at hkind
          exact hkind
        refine ⟨hk, ?_⟩
        rcases hcond with h1 | h2
        · exact Or.inl h1
        · right
          simp only [unifiedSpec, specShell, specMechanisms, hf', Option.bind] at h2
          exact h2

theorem spec_law_26 : Law_26 unifiedSpec := by
  constructor
  · intro s _ pid hp
    simp only [unifiedSpec, specShell, specMechanisms, govHasPerm, Option.isSome_iff_exists] at hp ⊢
    obtain ⟨pr, hfind⟩ := hp
    exact ⟨pr.giver, by rw [hfind]; rfl⟩
  · intro s hr l a giverPid givePid p hpay hne hp hkind _
    rw [spec_hasPerm_eq] at hp ⊢
    simp only [govHasPerm, Option.isSome_iff_exists] at hp ⊢
    obtain ⟨pr, hfind⟩ := hp
    have hfind' : (specGovFiber (specGetLaneState s (permHomeLane givePid)).sem).perms.find? (fun r => r.permId == givePid) = some pr := hfind
    have hmem := List.mem_of_find?_eq_some hfind'
    have hpid_b := List.find?_some hfind'
    have hpid : pr.permId = givePid := beq_iff_eq.mp hpid_b
    have hprk : pr.kind = .give := by
      simp only [unifiedSpec, specShell, specMechanisms, hfind, Option.map, Option.some.injEq] at hkind
      exact hkind
    by_cases hl : l = permHomeLane givePid
    · subst hl
      cases hv : (unifiedSpec.applyLaneStep s (permHomeLane givePid) a).2.1 with
      | refuse _ =>
          rw [spec_step_sem_refuse s (permHomeLane givePid) a (by simp [hv, Verdict.isAccept])]
          exact ⟨pr, hfind⟩
      | accept =>
          rw [spec_step_sem_accept s (permHomeLane givePid) a hv]
          unfold specGovFiber; rw [foldGovFiber_append]
          simp only [stepGovFiber, hpay, govFindPerm]
          have hmem' : pr ∈ cascadeRevoke (specGovFiber (specGetLaneState s (permHomeLane givePid)).sem).perms giverPid :=
            cascadeRevoke_give_mem hmem hprk (hpid ▸ hne)
          cases hf2 : (cascadeRevoke _ giverPid).find? (fun r => r.permId == givePid) with
          | some q => exact ⟨q, rfl⟩
          | none =>
              have := List.find?_eq_none.mp hf2 pr hmem'
              simp [hpid] at this
    · rw [spec_step_sem_other s l (permHomeLane givePid) a hl]
      exact ⟨pr, hfind⟩

theorem spec_law_27 : Law_27 unifiedSpec := by
  intro s _ l a target givePid hpay hp _ _
  rw [spec_hasPerm_eq] at hp ⊢
  by_cases hl : l = permHomeLane givePid
  · subst hl
    cases hv : (unifiedSpec.applyLaneStep s (permHomeLane givePid) a).2.1 with
    | refuse _ =>
        rw [spec_step_sem_refuse s (permHomeLane givePid) a (by simp [hv, Verdict.isAccept])]
        exact hp
    | accept =>
        rw [spec_step_sem_accept s (permHomeLane givePid) a hv]
        have hstep : specGovFiber { (specGetLaneState s (permHomeLane givePid)).sem with
            accLog := (specGetLaneState s (permHomeLane givePid)).sem.accLog ++ [a] } =
            stepGovFiber (specGovFiber (specGetLaneState s (permHomeLane givePid)).sem) a :=
          foldGovFiber_append _ _ _ _
        rw [hstep]
        obtain ⟨voices, hr1 | ⟨pt, hr2⟩⟩ := hpay
        · simpa [stepGovFiber, hr1, govHasPerm, govFindPerm] using hp
        · simpa [stepGovFiber, hr2, govHasPerm, govFindPerm] using hp
  · rw [spec_step_sem_other s l (permHomeLane givePid) a hl]
    exact hp

theorem spec_law_28 : Law_28 unifiedSpec := by
  intro s hr l a ownerPid permId hsend hpay hown hp hlane hc hu hauth hst hby _
  have hW := specWorldInv_reachable s hr
  rw [spec_hasPerm_eq] at hp
  simp only [govHasPerm, Option.isSome_iff_exists] at hp
  obtain ⟨pr, hfind⟩ := hp
  have hfind' : (specGovFiber (specGetLaneState s (permHomeLane permId)).sem).perms.find? (fun r => r.permId == permId) = some pr := hfind
  have hmem := List.mem_of_find?_eq_some hfind'
  have hpid_b := List.find?_some hfind'
  have hpid : pr.permId = permId := beq_iff_eq.mp hpid_b
  have hprl : pr.lane = l := by
    simp only [unifiedSpec, specShell, specMechanisms, hfind, Option.map, Option.some.injEq] at hlane
    exact hlane
  have hhome : permHomeLane permId = l := by
    have ⟨h1, _, _⟩ := (hW.2.2.2.2.2 (permHomeLane permId)).2.2.2.2.2.1 pr hmem
    rw [hprl] at h1; exact h1.symm
  have hacc : (unifiedSpec.applyLaneStep s l a).2.1 = .accept := by
    rw [spec_verdict_eq]
    unfold judgeAct
    have henv_ok : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a = .accept := by
      unfold judgeEnvelope
      have hst' : ¬ (a.raw.actSteps > unifiedCeilings.maxActSteps) := Nat.not_lt.mpr hst
      have hby' : ¬ (a.raw.actBytes > unifiedCeilings.maxActBytes) := Nat.not_lt.mpr hby
      simp only [hst', hby', ↓reduceIte, hc]
      cases ha : a.raw.auth with
      | none => rfl
      | some auth =>
          have hv := hauth auth ha
          simp only [unifiedSpec, specShell, specMechanisms] at hv
          simp [hv]
    rw [henv_ok]
    simp only [hpay, judgeRevokePerm, hu, Bool.false_eq_true, ↓reduceIte, ← hhome, hfind,
      hsend, partyIsOwner]
    have hown' : isOwner (specGovFiber (specGetLaneState s (permHomeLane permId)).sem).gov ownerPid = true := by
      rw [hhome]; exact hown
    simp [hown']
  refine ⟨hacc, ?_⟩
  rw [spec_hasPerm_eq, hhome]
  simp only [govHasPerm, govFindPerm]
  rw [spec_step_sem_accept s l a hacc]
  unfold specGovFiber; rw [foldGovFiber_append]
  simp only [stepGovFiber, hpay]
  cases hf2 : (cascadeRevoke _ permId).find? (fun r => r.permId == permId) with
  | none => rfl
  | some q =>
      have hqm := List.mem_of_find?_eq_some hf2
      have hqb := List.find?_some hf2
      have hqid : q.permId = permId := beq_iff_eq.mp hqb
      exact absurd hqid (cascadeRevoke_removes_target _ permId q hqm)

theorem spec_law_29 : Law_29 unifiedSpec := by
  intro s _ l a spec hpay hacc
  have hsem := spec_step_sem_accept s l a hacc
  have hg' : specGovFiber (specGetLaneState (unifiedSpec.applyLaneStep s l a).1 l).sem =
      stepGovFiber (specGovFiber (specGetLaneState s l).sem) a := by
    rw [hsem]; unfold specGovFiber; exact foldGovFiber_append _ _ _ _
  refine ⟨fun hwr hns => ?_, fun hse hnw => ?_⟩
  · rw [spec_canSee_eq] at hns ⊢
    rw [hg']
    simp only [stepGovFiber, hpay]
    cases hu : spec.holder with
    | system => rfl
    | person pid =>
        simp only [canSeeGov, hu, Bool.or_eq_false_iff] at hns ⊢
        exact ⟨hns.1, by simp [hns.2, hwr]⟩
    | agent _ => simp only [canSeeGov, hu] at hns ⊢; simp [hns, hwr]
    | run _ => simp only [canSeeGov, hu] at hns ⊢; simp [hns, hwr]
    | reaction _ => simp only [canSeeGov, hu] at hns ⊢; simp [hns, hwr]
  · rw [spec_canWrite_eq] at hnw ⊢
    rw [hg']
    simp only [stepGovFiber, hpay]
    cases hu : spec.holder with
    | system => rfl
    | person pid =>
        simp only [canWriteGov, hu, Bool.or_eq_false_iff] at hnw ⊢
        exact ⟨hnw.1, by simp [hnw.2, hse]⟩
    | agent _ => simp only [canWriteGov, hu] at hnw ⊢; simp [hnw, hse]
    | run _ => simp only [canWriteGov, hu] at hnw ⊢; simp [hnw, hse]
    | reaction _ => simp only [canWriteGov, hu] at hnw ⊢; simp [hnw, hse]

theorem spec_law_30 : Law_30 unifiedSpec := by
  intro s _ l a auth ha hv
  rw [spec_verdict_eq]
  unfold judgeAct
  have hv' : (specLookupPolicy s.basePolHist s.latestPol a.basePt).activeVerifiers.any (· == auth.verifier) = false := hv
  have href := judgeEnvelope_refuse_inactive_ver (specLookupPolicy s.basePolHist s.latestPol a.basePt) a auth ha hv'
  cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
  | refuse _ => rfl
  | accept => rw [henv] at href; cases href

theorem spec_law_32 : Law_32 unifiedSpec := by
  constructor
  · intro s hr l a act voices hcond hpay hfive hacc
    have hW := specWorldInv_reachable s hr
    have hlid : (specGovFiber (specGetLaneState s l).sem).laneId = l := by
      have h1 := (hW.2.2.2.2.2 l).1
      unfold specGovFiber; rw [foldGovFiber_laneId]; exact h1
    have hneed : needSigFor (specGovFiber (specGetLaneState s l).sem).laneId
        (specLookupPolicy s.basePolHist s.latestPol a.basePt) = true := by
      rw [hlid]; unfold needSigFor
      rcases hcond with rfl | hm
      · simp
      · simp only [Bool.or_eq_true, List.any_eq_true, beq_iff_eq]
        exact Or.inr ⟨l, hm, rfl⟩
    rw [spec_verdict_eq] at hacc
    unfold judgeAct at hacc
    cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
    | refuse _ => rw [henv] at hacc; cases hacc
    | accept =>
        rw [henv] at hacc
        simp only [hpay] at hacc
        have hq : hasQuorum (specGovFiber (specGetLaneState s l).sem)
            (specLookupPolicy s.basePolHist s.latestPol a.basePt) voices = true :=
          judgeGovAct_five_hasQuorum hfive hacc
        unfold hasQuorum at hq
        have hge := of_decide_eq_true hq
        rw [hneed] at hge
        have hT1 : (specGovFiber (specGetLaneState s l).sem).gov.threshold ≥ 1 :=
          (hW.2.2.2.2.2 l).2.2.1.2.2.1
        have hne : verifiedVoices true (specLookupPolicy s.basePolHist s.latestPol a.basePt) voices ≠ [] := by
          intro hnil
          rw [hnil] at hge
          simp [voiceWeight, List.eraseDups, List.eraseDupsBy, List.eraseDupsBy.loop] at hge
          omega
        cases hv_list : verifiedVoices true (specLookupPolicy s.basePolHist s.latestPol a.basePt) voices with
        | nil => exact absurd hv_list hne
        | cons pid _ =>
            have hmem : pid ∈ verifiedVoices true (specLookupPolicy s.basePolHist s.latestPol a.basePt) voices := by
              rw [hv_list]; exact List.mem_cons_self ..
            simp only [verifiedVoices, ↓reduceIte, List.mem_filterMap] at hmem
            obtain ⟨⟨pid', osig⟩, hm_v, hres⟩ := hmem
            cases osig with
            | none => simp at hres
            | some sig =>
                dsimp only at hres
                split at hres
                · rename_i hok
                  simp only [Option.some.injEq] at hres
                  subst hres
                  simp only [Bool.and_eq_true, List.any_eq_true, beq_iff_eq] at hok
                  obtain ⟨⟨⟨p', k'⟩, hk_mem, hp', hk'⟩, hvs⟩ := hok
                  subst hp'; subst hk'
                  exact ⟨p', sig, hm_v, hk_mem, hvs⟩
                · simp at hres
  · intro s _ l a p _ _ hp
    cases hpA : a.raw.payload <;> simp [ActPayload.isPurePartWrite, hpA] at hp
    rw [spec_verdict_eq, spec_verdict_eq]
    unfold judgeAct judgeEnvelope
    cases a.cause <;> simp [hpA, judgeWriteFact, checkLaneLimits, rootLenderOf]

theorem spec_law_33 : Law_33 unifiedSpec := by
  intro s _ l a act pid s1 s2 rest hk1 hk2 hv1 hv2 hpay
  rw [spec_verdict_eq, spec_verdict_eq]
  unfold judgeAct
  have hdup := verifiedVoices_eq_eraseDups_dup
    (needSigFor (specGovFiber (specGetLaneState s l).sem).laneId
      (specLookupPolicy s.basePolHist s.latestPol a.basePt))
    (specLookupPolicy s.basePolHist s.latestPol a.basePt)
    pid s1 s2 rest hk1 hk2 hv1 hv2
  have hvw : voiceWeight (specGovFiber (specGetLaneState s l).sem).gov
      (verifiedVoices (needSigFor (specGovFiber (specGetLaneState s l).sem).laneId
        (specLookupPolicy s.basePolHist s.latestPol a.basePt))
        (specLookupPolicy s.basePolHist s.latestPol a.basePt)
        ((pid, some s1) :: (pid, some s2) :: rest)) =
      voiceWeight (specGovFiber (specGetLaneState s l).sem).gov
      (verifiedVoices (needSigFor (specGovFiber (specGetLaneState s l).sem).laneId
        (specLookupPolicy s.basePolHist s.latestPol a.basePt))
        (specLookupPolicy s.basePolHist s.latestPol a.basePt)
        ((pid, some s1) :: rest)) := by
    unfold voiceWeight; rw [hdup]
  have hq : hasQuorum (specGovFiber (specGetLaneState s l).sem)
      (specLookupPolicy s.basePolHist s.latestPol a.basePt)
      ((pid, some s1) :: (pid, some s2) :: rest) =
      hasQuorum (specGovFiber (specGetLaneState s l).sem)
      (specLookupPolicy s.basePolHist s.latestPol a.basePt)
      ((pid, some s1) :: rest) := by
    unfold hasQuorum; rw [hvw]
  have henv_eq : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a =
      judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt)
      { a with raw := { a.raw with payload := .govAct act ((pid, some s1) :: rest) } } := rfl
  rw [henv_eq]
  cases judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt)
      { a with raw := { a.raw with payload := .govAct act ((pid, some s1) :: rest) } } with
  | refuse _ => rfl
  | accept =>
      simp only [hpay]
      unfold judgeGovAct
      dsimp only
      cases act <;> simp only [hq] <;> rfl

theorem spec_law_34 : Law_34 unifiedSpec := by
  intro s _ l a p1 p2 u idx hne hp
  cases hpA : a.raw.payload with
  | writeFact pt e k rv rep =>
      simp only [ActPayload.isPurePartWrite, hpA, beq_iff_eq] at hp
      subst hp
      cases hv : (unifiedSpec.applyLaneStep s l a).2.1 with
      | refuse _ =>
          rw [spec_readPart_eq, spec_readPart_eq]
          rw [spec_step_sem_refuse s l a (by simp [hv, Verdict.isAccept])]
          cases hpar : specParentLane l with
          | none => rfl
          | some par =>
              have hlne : l ≠ par := (specParentLane_ne hpar).symm
              simp only [Option.map, spec_step_sem_other s l par a hlne]
      | accept =>
          have hsem := spec_step_sem_accept s l a hv
          have hgov : specGovFiber (specGetLaneState (unifiedSpec.applyLaneStep s l a).1 l).sem =
              { specGovFiber (specGetLaneState s l).sem with
                basePt := Nat.max (specGovFiber (specGetLaneState s l).sem).basePt a.basePt
                firedCauses := match a.cause with
                  | some c => (c.reactionId, c.triggerActId) :: (specGovFiber (specGetLaneState s l).sem).firedCauses
                  | none   => (specGovFiber (specGetLaneState s l).sem).firedCauses } := by
            rw [hsem]; unfold specGovFiber; rw [foldGovFiber_append]; simp only [stepGovFiber, hpA]
            cases a.cause <;> rfl
          have hpf : specPartFiber (specGetLaneState (unifiedSpec.applyLaneStep s l a).1 l).sem p2 =
              specPartFiber (specGetLaneState s l).sem p2 := by
            rw [hsem]; unfold specPartFiber; rw [foldPartFiber_append]
            have hbf : (pt == p2) = false := beq_false_of_ne hne
            simp [actInPartFiber, ActPayload.targetPart?, hpA, hbf]
          rw [spec_readPart_eq, spec_readPart_eq]
          simp only [readPartGuarded]
          rw [hgov, hpf]
          cases hpar : specParentLane l with
          | none => rfl
          | some par =>
              have hlne : l ≠ par := (specParentLane_ne hpar).symm
              simp only [Option.map, spec_step_sem_other s l par a hlne]
              rfl
  | _ => simp [ActPayload.isPurePartWrite, hpA] at hp

theorem spec_law_35 : Law_35 unifiedSpec := by
  intro s _ l p u1 u2 idx hs1 hs2 hpar
  simp only [unifiedSpec, specShell, specMechanisms, readPartGuarded] at hs1 hs2 ⊢
  rw [hs1, hs2]
  cases hp : specParentLane l with
  | none => rfl
  | some par =>
      have hpeq := hpar par hp
      simp only [unifiedSpec, specShell, specMechanisms] at hpeq
      simp only [Option.map, hpeq]

theorem spec_law_36 : Law_36 unifiedSpec := by
  intro s hr l u p_sec p_pub a_sec idx idxId hne _ hp
  refine ⟨spec_law_34 s hr l a_sec p_sec p_pub u idx hne hp, ?_, ?_⟩
  · cases hpA : a_sec.raw.payload with
    | writeFact pt e k rv rep =>
        simp only [ActPayload.isPurePartWrite, hpA, beq_iff_eq] at hp
        subst hp
        rw [spec_partyCount_eq, spec_partyCount_eq]
        cases hv : (unifiedSpec.applyLaneStep s l a_sec).2.1 with
        | refuse _ =>
            rw [spec_step_sem_refuse s l a_sec (by simp [hv, Verdict.isAccept])]
        | accept =>
            have hs := spec_step_sem_accept s l a_sec hv
            have hpf : specPartFiber (specGetLaneState (unifiedSpec.applyLaneStep s l a_sec).1 l).sem p_pub =
                specPartFiber (specGetLaneState s l).sem p_pub := by
              rw [hs]; unfold specPartFiber; rw [foldPartFiber_append]
              simp [actInPartFiber, ActPayload.targetPart?, hpA, beq_false_of_ne hne]
            rw [hpf]
    | _ => simp [ActPayload.isPurePartWrite, hpA] at hp
  · cases hpA : a_sec.raw.payload with
    | writeFact pt e k rv rep =>
        simp only [ActPayload.isPurePartWrite, hpA, beq_iff_eq] at hp
        subst hp
        rw [spec_indexStale_eq, spec_indexStale_eq]
        cases hv : (unifiedSpec.applyLaneStep s l a_sec).2.1 with
        | refuse _ =>
            rw [spec_step_sem_refuse s l a_sec (by simp [hv, Verdict.isAccept])]
        | accept =>
            have hs := spec_step_sem_accept s l a_sec hv
            have hpf : specPartFiber (specGetLaneState (unifiedSpec.applyLaneStep s l a_sec).1 l).sem p_pub =
                specPartFiber (specGetLaneState s l).sem p_pub := by
              rw [hs]; unfold specPartFiber; rw [foldPartFiber_append]
              simp [actInPartFiber, ActPayload.targetPart?, hpA, beq_false_of_ne hne]
            rw [hpf]
    | _ => simp [ActPayload.isPurePartWrite, hpA] at hp

theorem spec_law_37 : Law_37 unifiedSpec := by
  constructor
  · intro s _ u l p idx hsome
    rw [spec_readPart_eq] at hsome
    rw [spec_canSee_eq]
    simp only [readPartGuarded] at hsome
    cases hsee : canSeeGov (specGovFiber (specGetLaneState s l).sem) u p with
    | true => rfl
    | false => simp [hsee] at hsome
  · intro s _ u l par p a_par idx hpar hns hp
    have hpar' : specParentLane l = some par := hpar
    have hlne : par ≠ l := specParentLane_ne hpar'
    rw [spec_canSee_eq] at hns
    have hpar_see : canSeeGov (specGovFiber (specGetLaneState (unifiedSpec.applyLaneStep s par a_par).1 par).sem) u p = false := by
      cases hpA : a_par.raw.payload <;> simp [ActPayload.isPurePartWrite, hpA] at hp
      cases hv : (unifiedSpec.applyLaneStep s par a_par).2.1 with
      | refuse _ =>
          rw [spec_step_sem_refuse s par a_par (by simp [hv, Verdict.isAccept])]; exact hns
      | accept =>
          rw [spec_step_sem_accept s par a_par hv]
          have hstep : specGovFiber { (specGetLaneState s par).sem with
              accLog := (specGetLaneState s par).sem.accLog ++ [a_par] } =
              stepGovFiber (specGovFiber (specGetLaneState s par).sem) a_par :=
            foldGovFiber_append _ _ _ _
          rw [hstep]
          simpa [stepGovFiber, hpA, canSeeGov] using hns
    rw [spec_readPart_eq, spec_readPart_eq]
    simp only [readPartGuarded, hpar', Option.map]
    rw [spec_step_sem_other s par l a_par hlne, hpar_see, hns]
    simp only [Bool.false_eq_true, ↓reduceIte]

theorem spec_law_38 : Law_38 unifiedSpec := by
  intro s _ u l par p e k a_par v_par hpar hsl hsp hpay ⟨rd, hrd, hhide⟩
  have hpar' : specParentLane l = some par := hpar
  have hlne : par ≠ l := specParentLane_ne hpar'
  rw [spec_canSee_eq] at hsl hsp
  have hsp' : canSeeGov (specGovFiber (specGetLaneState (unifiedSpec.applyLaneStep s par a_par).1 par).sem) u p = true := by
    cases hv : (unifiedSpec.applyLaneStep s par a_par).2.1 with
    | refuse _ =>
        rw [spec_step_sem_refuse s par a_par (by simp [hv, Verdict.isAccept])]; exact hsp
    | accept =>
        rw [spec_step_sem_accept s par a_par hv]
        have hstep : specGovFiber { (specGetLaneState s par).sem with
            accLog := (specGetLaneState s par).sem.accLog ++ [a_par] } =
            stepGovFiber (specGovFiber (specGetLaneState s par).sem) a_par :=
          foldGovFiber_append _ _ _ _
        rw [hstep]
        simpa [stepGovFiber, hpay, canSeeGov] using hsp
  rw [spec_readPart_eq] at hrd ⊢
  simp only [readPartGuarded, hpar', hsl, hsp, Option.map, Bool.not_true, Bool.false_eq_true, ↓reduceIte,
    Option.some.injEq] at hrd
  subst hrd
  have hchild_hide : (e, k, .hide) ∈ (snapAt (specPartFiber (specGetLaneState s l).sem p) none).rows :=
    (hide_mem_overlayRows_iff _ _ e k).mp hhide
  simp only [readPartGuarded, hpar', Option.map]
  rw [spec_step_sem_other s par l a_par hlne, hsl, hsp']
  simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
  exact ⟨_, rfl, (hide_mem_overlayRows_iff _ _ e k).mpr hchild_hide⟩

theorem spec_law_39 : Law_39 unifiedSpec := by
  constructor
  · intro s _ l a p e k rv tid hpay hns
    rw [spec_verdict_eq]
    unfold judgeAct
    cases judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
    | refuse _ => rfl
    | accept =>
        simp only [hpay, judgeWriteFact]
        have hns' : canSeeGov (specGovFiber (specGetLaneState s l).sem) a.raw.sender p = false := hns
        split; · rfl
        split; · rfl
        split; · rfl
        simp [hns', Verdict.isAccept]
  · intro s _ l a p e k rv rep u hpay hacc
    dsimp only
    intro hsee
    rw [spec_canSee_eq] at hsee
    rw [spec_readPart_eq]
    have hsem := spec_step_sem_accept s l a hacc
    have hpf : specPartFiber (specGetLaneState (unifiedSpec.applyLaneStep s l a).1 l).sem p =
        stepPartFiber (specPartFiber (specGetLaneState s l).sem p) a := by
      rw [hsem]; unfold specPartFiber; rw [foldPartFiber_append]
      simp [actInPartFiber, ActPayload.targetPart?, hpay]
    have hgov_see : canSeeGov (specGovFiber (specGetLaneState (unifiedSpec.applyLaneStep s l a).1 l).sem) u p = true := hsee
    simp only [readPartGuarded, hgov_see, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    cases specParentLane l with
    | none =>
        refine ⟨_, rfl, ?_⟩
        simp only [snapToRead, snapAt, hpf, stepPartFiber, hpay]
        exact List.mem_cons_self ..
    | some par =>
        simp only [Option.map]
        split
        · refine ⟨_, rfl, ?_⟩
          simp only [snapAt, hpf, stepPartFiber, hpay]
          exact List.mem_cons_self ..
        · refine ⟨_, rfl, ?_⟩
          simp only [snapToRead, snapAt, hpf, stepPartFiber, hpay]
          exact List.mem_cons_self ..

theorem spec_law_40 : Law_40 unifiedSpec := by
  constructor
  · intro s _ u l aid rcpt hread
    simp only [unifiedSpec, specShell, specMechanisms, readRefusedGuarded] at hread ⊢
    cases hf : (sliceRefused (specGetLaneLog s l)).find? (fun e => e.act.actId == aid) with
    | none => simp [hf] at hread
    | some e =>
        simp only [hf] at hread
        split at hread
        · rename_i hok
          simp only [Option.some.injEq] at hread
          subst hread
          simp only [Bool.or_eq_true, beq_iff_eq] at hok
          exact hok
        · simp at hread
  · intro s hr l p_sec p_pub a_sec a_u hne _ hsec hu
    dsimp only
    intro _
    have hv_eq : (unifiedSpec.applyLaneStep (unifiedSpec.applyLaneStep s l a_sec).1 l a_u).2.1 =
        (unifiedSpec.applyLaneStep s l a_u).2.1 := by
      have hW := specWorldInv_reachable s hr
      have hbp_eq : unifiedSpec.basePolicyAt (unifiedSpec.applyLaneStep s l a_sec).1 a_u.basePt =
          unifiedSpec.basePolicyAt s a_u.basePt :=
        spec_basePolicyAt_unchanged_any_lane hW l a_sec
          (fun bp => stepGovFiber_writeFact_policy _ a_sec bp p_sec hsec) a_u.basePt
      rw [spec_basePolicyAt_eq, spec_basePolicyAt_eq] at hbp_eq
      cases hvS : (unifiedSpec.applyLaneStep s l a_sec).2.1 with
      | refuse _ =>
          rw [spec_verdict_eq, spec_verdict_eq, spec_step_sem_refuse s l a_sec (by simp [hvS, Verdict.isAccept]), hbp_eq]
      | accept =>
          have hsem := spec_step_sem_accept s l a_sec hvS
          cases hpS : a_sec.raw.payload with
          | writeFact ptS eS kS rvS repS =>
              simp only [ActPayload.isPurePartWrite, hpS, beq_iff_eq] at hsec
              subst hsec
              cases hpA : a_u.raw.payload with
              | writeFact ptA eA kA rvA repA =>
                  simp only [ActPayload.isPurePartWrite, hpA, beq_iff_eq] at hu
                  subst hu
                  have hg_eq : specGovFiber (specGetLaneState (unifiedSpec.applyLaneStep s l a_sec).1 l).sem =
                      { specGovFiber (specGetLaneState s l).sem with
                        basePt := Nat.max (specGovFiber (specGetLaneState s l).sem).basePt a_sec.basePt
                        firedCauses := match a_sec.cause with
                          | some c => (c.reactionId, c.triggerActId) :: (specGovFiber (specGetLaneState s l).sem).firedCauses
                          | none   => (specGovFiber (specGetLaneState s l).sem).firedCauses } := by
                    rw [hsem]; unfold specGovFiber; rw [foldGovFiber_append]; simp only [stepGovFiber, hpS]
                    cases a_sec.cause <;> rfl
                  have hpf : specPartFiber (specGetLaneState (unifiedSpec.applyLaneStep s l a_sec).1 l).sem ptA =
                      specPartFiber (specGetLaneState s l).sem ptA := by
                    rw [hsem]; unfold specPartFiber; rw [foldPartFiber_append]
                    simp [actInPartFiber, ActPayload.targetPart?, hpS, beq_false_of_ne hne]
                  rw [spec_verdict_eq, spec_verdict_eq, hbp_eq, hg_eq, judgeAct_irrel_basePt_firedCauses]
                  unfold judgeAct
                  cases judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a_u.basePt) a_u with
                  | refuse _ => rfl
                  | accept => simp only [hpA, hpf]
              | _ => simp [ActPayload.isPurePartWrite, hpA] at hu
          | _ => simp [ActPayload.isPurePartWrite, hpS] at hsec
    have hrc_eq : ∀ s', (unifiedSpec.applyLaneStep s' l a_u).2.2 =
        mkReceipt a_u (unifiedSpec.applyLaneStep s' l a_u).2.1 := by
      intro s'
      cases l with
      | zero => rfl
      | succ n =>
          simp only [unifiedSpec, specShell, specApplyLaneStep, specStepLocal, specMechanisms]
    rw [hrc_eq, hrc_eq, hv_eq]

theorem spec_law_42 : Law_42 unifiedSpec := by
  refine ⟨?_, ?_, ?_⟩
  · -- (a) cause stamp + replay dedup
    intro s _ l rid tr s1 em hsr
    simp only [unifiedSpec, specShell, specStepReaction, specMechanisms] at hsr
    cases hcr : computeReaction (specGovFiber (specGetLaneState s l).sem)
        (specPartFiber (specGetLaneState s l).sem) s.baseLen (specGetLaneLog s l).length rid tr with
    | none => rw [hcr] at hsr; cases hsr
    | some rec =>
        simp only [hcr] at hsr
        let emitted : StampedAct := {
          actId := rec.actId, time := rec.time, edition := rec.edition, basePt := s.baseLen,
          cause := some rec.cause,
          raw := { sender := .reaction rid, auth := none, usedPerm := rec.usedPerm,
                   payload := rec.payload, basedOn := some tr.actId, versionParts := rec.versionParts,
                   actSteps := 1, actBytes := 1, sig := none } }
        change (match (specApplyLaneStep specMechanisms s l emitted).2.1 with
          | .accept => ((specApplyLaneStep specMechanisms s l emitted).1, some emitted)
          | .refuse _ => (s, none)) = (s1, some em) at hsr
        cases hv : (specApplyLaneStep specMechanisms s l emitted).2.1 with
        | refuse _ => rw [hv] at hsr; cases hsr
        | accept =>
            rw [hv] at hsr
            have hs1_eq : (specApplyLaneStep specMechanisms s l emitted).1 = s1 := congrArg Prod.fst hsr
            have hem_eq : emitted = em := Option.some.inj (congrArg Prod.snd hsr)
            obtain ⟨htrig, hrid, _, _, _⟩ := computeReaction_some_props hcr
            refine ⟨⟨rec.cause, by rw [← hem_eq], htrig, hrid⟩, ?_⟩
            rw [← hs1_eq]
            have hsem1 := spec_step_sem_accept s l emitted hv
            have hfired : ((specGovFiber (specGetLaneState (specApplyLaneStep specMechanisms s l emitted).1 l).sem).firedCauses.any
                (fun (r, tid) => r == rid && tid == tr.actId)) = true := by
              have hsem1' : (specGetLaneState (specApplyLaneStep specMechanisms s l emitted).1 l).sem =
                  { (specGetLaneState s l).sem with accLog := (specGetLaneState s l).sem.accLog ++ [emitted] } := hsem1
              rw [hsem1']; unfold specGovFiber; rw [foldGovFiber_append]
              have hfc_in : (rid, tr.actId) ∈ (stepGovFiber (specGovFiber (specGetLaneState s l).sem) emitted).firedCauses := by
                have hmem0 : (rec.cause.reactionId, rec.cause.triggerActId) ∈
                    (stepGovFiber (specGovFiber (specGetLaneState s l).sem) emitted).firedCauses := by
                  unfold stepGovFiber
                  dsimp only [emitted]
                  cases rec.payload with
                  | govAct act _ => cases act <;> exact List.mem_cons_self ..
                  | installCode site _ _ _ lperm =>
                      cases site with
                      | storedReaction => cases lperm <;> exact List.mem_cons_self ..
                      | _ => exact List.mem_cons_self ..
                  | _ => exact List.mem_cons_self ..
                rw [htrig, hrid] at hmem0; exact hmem0
              exact List.any_eq_true.mpr ⟨(rid, tr.actId), hfc_in, by simp⟩
            have hcr2 : specMechanisms.computeReaction
                (specGetLaneState (specApplyLaneStep specMechanisms s l emitted).1 l).sem
                (specApplyLaneStep specMechanisms s l emitted).1.baseLen
                (specGetLaneLog (specApplyLaneStep specMechanisms s l emitted).1 l).length rid tr = none :=
              computeReaction_fired_none hfired
            dsimp only [unifiedSpec, specShell, specStepReaction]
            rw [hcr2]
  · -- (b) person act carries no cause
    intro s _ l a pid hsend hacc
    rw [spec_verdict_eq] at hacc
    unfold judgeAct at hacc
    cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
    | refuse _ => rw [henv] at hacc; cases hacc
    | accept => exact judgeEnvelope_accept_person_no_cause hsend henv
  · -- (c) reaction lender perm active
    intro s hr l rid tr em pid hem hu
    have hW := specWorldInv_reachable s hr
    simp only [unifiedSpec, specShell, specStepReaction, specMechanisms] at hem
    cases hcr : computeReaction (specGovFiber (specGetLaneState s l).sem)
        (specPartFiber (specGetLaneState s l).sem) s.baseLen (specGetLaneLog s l).length rid tr with
    | none => rw [hcr] at hem; cases hem
    | some rec =>
        simp only [hcr] at hem
        let emitted : StampedAct := {
          actId := rec.actId, time := rec.time, edition := rec.edition, basePt := s.baseLen,
          cause := some rec.cause,
          raw := { sender := .reaction rid, auth := none, usedPerm := rec.usedPerm,
                   payload := rec.payload, basedOn := some tr.actId, versionParts := rec.versionParts,
                   actSteps := 1, actBytes := 1, sig := none } }
        change (match (specApplyLaneStep specMechanisms s l emitted).2.1 with
          | .accept => ((specApplyLaneStep specMechanisms s l emitted).1, some emitted)
          | .refuse _ => (s, none)).2 = some em at hem
        cases hv : (specApplyLaneStep specMechanisms s l emitted).2.1 with
        | refuse _ => rw [hv] at hem; cases hem
        | accept =>
            rw [hv] at hem
            have hem_eq : emitted = em := Option.some.inj hem
            rw [← hem_eq] at hu
            simp only [emitted] at hu
            obtain ⟨_, _, _, ⟨pid', hup, hgp⟩, _⟩ := computeReaction_some_props hcr
            rw [hup, Option.some.injEq] at hu
            subst hu
            obtain ⟨pr, hfind⟩ := Option.isSome_iff_exists.mp hgp
            have hfind' : (specGovFiber (specGetLaneState s l).sem).perms.find? (fun r => r.permId == pid') = some pr := hfind
            have hmem := List.mem_of_find?_eq_some hfind'
            have hpb := List.find?_some hfind'
            have hpid : pr.permId = pid' := beq_iff_eq.mp hpb
            have hhome := ((hW.2.2.2.2.2 l).2.2.2.2.2.1 pr hmem).2.1
            rw [hpid] at hhome
            rw [spec_hasPerm_eq, hhome]
            exact hgp

theorem spec_law_43 : Law_43 unifiedSpec := by
  intro s _ l a p1 p2 who hne hp
  cases hpA : a.raw.payload with
  | writeFact pt e k rv rep =>
      simp only [ActPayload.isPurePartWrite, hpA, beq_iff_eq] at hp
      subst hp
      rw [spec_partyCount_eq, spec_partyCount_eq]
      cases hv : (unifiedSpec.applyLaneStep s l a).2.1 with
      | refuse _ =>
          rw [spec_step_sem_refuse s l a (by simp [hv, Verdict.isAccept])]
      | accept =>
          have hs := spec_step_sem_accept s l a hv
          have hpf : specPartFiber (specGetLaneState (unifiedSpec.applyLaneStep s l a).1 l).sem p2 =
              specPartFiber (specGetLaneState s l).sem p2 := by
            rw [hs]; unfold specPartFiber; rw [foldPartFiber_append]
            simp [actInPartFiber, ActPayload.targetPart?, hpA, beq_false_of_ne hne]
          rw [hpf]
  | _ => simp [ActPayload.isPurePartWrite, hpA] at hp

theorem spec_law_44 : Law_44 unifiedSpec := by
  refine ⟨?_, ?_, ?_⟩
  · intro s _ l rid tr em c hem hc
    simp only [unifiedSpec, specShell, specStepReaction, specMechanisms] at hem
    cases hcr : computeReaction (specGovFiber (specGetLaneState s l).sem)
        (specPartFiber (specGetLaneState s l).sem) s.baseLen (specGetLaneLog s l).length rid tr with
    | none => rw [hcr] at hem; cases hem
    | some rec =>
        simp only [hcr] at hem
        let emitted : StampedAct := {
          actId := rec.actId, time := rec.time, edition := rec.edition, basePt := s.baseLen,
          cause := some rec.cause,
          raw := { sender := .reaction rid, auth := none, usedPerm := rec.usedPerm,
                   payload := rec.payload, basedOn := some tr.actId, versionParts := rec.versionParts,
                   actSteps := 1, actBytes := 1, sig := none } }
        change (match (specApplyLaneStep specMechanisms s l emitted).2.1 with
          | .accept => ((specApplyLaneStep specMechanisms s l emitted).1, some emitted)
          | .refuse _ => (s, none)).2 = some em at hem
        cases hv : (specApplyLaneStep specMechanisms s l emitted).2.1 with
        | refuse _ => rw [hv] at hem; cases hem
        | accept =>
            rw [hv] at hem
            have hem_eq : emitted = em := Option.some.inj hem
            rw [← hem_eq] at hc
            simp only [emitted, Option.some.injEq] at hc
            subst hc
            exact (computeReaction_some_props hcr).2.2.1
  · intro s _ l a c hc hgt
    rw [spec_verdict_eq]
    unfold judgeAct
    have href := judgeEnvelope_refuse_depth (specLookupPolicy s.basePolHist s.latestPol a.basePt) a c hc hgt
    cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
    | refuse _ => rfl
    | accept => rw [henv] at href; cases href
  · intro s hr l p_a p_b a_other a_me _ hpne hpa _
    exact spec_law_43 s hr l a_other p_a p_b a_me.raw.sender hpne hpa

private theorem binTrie_mem_toList_of_get_some {α : Type} :
    ∀ (f : Nat) (t : BinTrie α) (k : Nat) (x : α),
      BinTrie.getAux f t k = some x → x ∈ t.toList
  | _, .empty, _, _, h => by simp [BinTrie.getAux_empty] at h
  | 0, .node v l r, _, x, h => by
      simp only [BinTrie.getAux] at h; subst h; simp [BinTrie.toList]
  | _ + 1, .node v l r, 0, x, h => by
      simp only [BinTrie.getAux] at h; subst h; simp [BinTrie.toList]
  | f + 1, .node v l r, n + 1, x, h => by
      simp only [BinTrie.getAux] at h
      cases hm : n % 2 with
      | zero =>
          simp only [hm] at h
          have ih := binTrie_mem_toList_of_get_some f l (n / 2) x h
          simp [BinTrie.toList, ih]
      | succ m =>
          simp only [hm] at h
          have ih := binTrie_mem_toList_of_get_some f r (n / 2) x h
          simp [BinTrie.toList, ih]

private theorem mem_activeReleases_of_lane (s : SpecState) (l : LaneId) (rel : ReleaseSpec)
    (hm : rel ∈ (specGovFiber (specGetLaneState s l).sem).releases)
    (hp : govHasPerm (specGovFiber (specGetLaneState s l).sem) rel.fromPerm = true) :
    rel ∈ unifiedSpec.activeReleases s := by
  have hact : rel ∈ activeReleasesOfGov (specGovFiber (specGetLaneState s l).sem) :=
    List.mem_filter.mpr ⟨hm, hp⟩
  cases l with
  | zero =>
      simp only [unifiedSpec, specShell, specMechanisms, List.mem_append]
      exact Or.inl hact
  | succ n =>
      simp only [unifiedSpec, specShell, specMechanisms, List.mem_append, List.mem_flatMap]
      cases hg : s.otherLanes.get n with
      | none =>
          simp [specGetLaneState, hg, initSpecLane, specGovFiber, foldGovFiber, initGovFiber] at hm
      | some e =>
          right
          refine ⟨e, binTrie_mem_toList_of_get_some n s.otherLanes n e hg, ?_⟩
          simpa [specGetLaneState, hg] using hact

theorem spec_law_45 : Law_45 unifiedSpec := by
  constructor
  · intro s hr l rid tr em hem
    have hW := specWorldInv_reachable s hr
    simp only [unifiedSpec, specShell, specStepReaction, specMechanisms] at hem
    cases hcr : computeReaction (specGovFiber (specGetLaneState s l).sem)
        (specPartFiber (specGetLaneState s l).sem) s.baseLen (specGetLaneLog s l).length rid tr with
    | none => rw [hcr] at hem; cases hem
    | some rec =>
        simp only [hcr] at hem
        let emitted : StampedAct := {
          actId := rec.actId, time := rec.time, edition := rec.edition, basePt := s.baseLen,
          cause := some rec.cause,
          raw := { sender := .reaction rid, auth := none, usedPerm := rec.usedPerm,
                   payload := rec.payload, basedOn := some tr.actId, versionParts := rec.versionParts,
                   actSteps := 1, actBytes := 1, sig := none } }
        change (match (specApplyLaneStep specMechanisms s l emitted).2.1 with
          | .accept => ((specApplyLaneStep specMechanisms s l emitted).1, some emitted)
          | .refuse _ => (s, none)).2 = some em at hem
        cases hv : (specApplyLaneStep specMechanisms s l emitted).2.1 with
        | refuse _ => rw [hv] at hem; cases hem
        | accept =>
            rw [hv] at hem
            have hem_eq : emitted = em := Option.some.inj hem
            rw [← hem_eq]
            dsimp only [emitted]
            obtain ⟨_, _, _, _, ⟨pSrc, htp, hifc⟩⟩ := computeReaction_some_props hcr
            rw [htp]
            have hperm_world : ∀ pid, govHasPerm (specGovFiber (specGetLaneState s l).sem) pid = true →
                unifiedSpec.hasPerm s pid = true := by
              intro pid hgp
              obtain ⟨pr, hfind⟩ := Option.isSome_iff_exists.mp hgp
              have hfind' : (specGovFiber (specGetLaneState s l).sem).perms.find? (fun r => r.permId == pid) = some pr := hfind
              have hpm := List.mem_of_find?_eq_some hfind'
              have hpb := List.find?_some hfind'
              have hpid : pr.permId = pid := beq_iff_eq.mp hpb
              have hhome := ((hW.2.2.2.2.2 l).2.2.2.2.2.1 pr hpm).2.1
              rw [hpid] at hhome
              rw [spec_hasPerm_eq, hhome]
              exact hgp
            cases hpay : rec.payload with
            | callOutIntent pt d =>
                rw [hpay] at hifc
                obtain ⟨rel, hrm, hsrc, htn, hsee, hgp⟩ := hifc
                exact ⟨rel, mem_activeReleases_of_lane s l rel hrm hgp, hsrc, htn, hsee, hperm_world rel.fromPerm hgp⟩
            | _ =>
                rw [hpay] at hifc
                dsimp only [ActPayload.targetPart?] at hifc ⊢
                try exact trivial
                try (rcases hifc with heq | ⟨rel, hrm, hsrc, hdp, hsee, hgp⟩
                     · exact Or.inl heq
                     · exact Or.inr ⟨rel, mem_activeReleases_of_lane s l rel hrm hgp, hsrc, hdp, hsee, hperm_world rel.fromPerm hgp⟩)
  · intro s hr l a aRel pid p e k rv rel _ hp hrel
    have hW := specWorldInv_reachable s hr
    have hbp_eq : unifiedSpec.basePolicyAt (unifiedSpec.applyLaneStep s l aRel).1 a.basePt =
        unifiedSpec.basePolicyAt s a.basePt :=
      spec_basePolicyAt_unchanged_any_lane hW l aRel (fun bp => by simp [stepGovFiber, hrel, policyOfGov]) a.basePt
    rw [spec_basePolicyAt_eq, spec_basePolicyAt_eq] at hbp_eq
    cases hvR : (unifiedSpec.applyLaneStep s l aRel).2.1 with
    | refuse _ =>
        rw [spec_verdict_eq, spec_verdict_eq, spec_step_sem_refuse s l aRel (by simp [hvR, Verdict.isAccept]), hbp_eq]
    | accept =>
        have hsem := spec_step_sem_accept s l aRel hvR
        have hg' : specGovFiber (specGetLaneState (unifiedSpec.applyLaneStep s l aRel).1 l).sem =
            { specGovFiber (specGetLaneState s l).sem with
              basePt := Nat.max (specGovFiber (specGetLaneState s l).sem).basePt aRel.basePt
              firedCauses := match aRel.cause with
                | some c => (c.reactionId, c.triggerActId) :: (specGovFiber (specGetLaneState s l).sem).firedCauses
                | none   => (specGovFiber (specGetLaneState s l).sem).firedCauses
              releases := rel :: (specGovFiber (specGetLaneState s l).sem).releases } := by
          rw [hsem]; unfold specGovFiber; rw [foldGovFiber_append]; simp only [stepGovFiber, hrel]
          cases aRel.cause <;> rfl
        have hpf' : specPartFiber (specGetLaneState (unifiedSpec.applyLaneStep s l aRel).1 l).sem p =
            specPartFiber (specGetLaneState s l).sem p := by
          rw [hsem]; unfold specPartFiber; rw [foldPartFiber_append]
          simp [actInPartFiber, ActPayload.targetPart?, hrel]
        rw [spec_verdict_eq, spec_verdict_eq, hbp_eq, hg']
        unfold judgeAct
        cases judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
        | refuse _ => rfl
        | accept =>
            simp only [hp, hpf']
            rfl

theorem spec_law_46 : Law_46 unifiedSpec := by
  refine ⟨fun _ _ _ _ _ => rfl, ?_⟩
  intro s _ u l p d hsome
  simp only [unifiedSpec, specShell, specMechanisms, guardBlobRead] at hsome ⊢
  cases hsee : canSeeGov (specGovFiber (specGetLaneState s l).sem) u p with
  | true => rfl
  | false => simp [hsee] at hsome

theorem spec_law_49 : Law_49 unifiedSpec := by
  intro s _ l a hgt
  rw [spec_verdict_eq]
  unfold judgeAct
  have href : (judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a).isAccept = false := by
    unfold judgeEnvelope
    rcases hgt with hst | hby
    · have hst' : a.raw.actSteps > unifiedCeilings.maxActSteps := hst
      simp [hst', Verdict.isAccept]
    · have hby' : a.raw.actBytes > unifiedCeilings.maxActBytes := hby
      by_cases h1 : a.raw.actSteps > unifiedCeilings.maxActSteps
      · simp [h1, Verdict.isAccept]
      · simp [h1, hby', Verdict.isAccept]
  cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
  | refuse _ => rfl
  | accept => rw [henv] at href; cases href

theorem spec_law_50 : Law_50 unifiedSpec := by
  constructor
  · intro s _ l a lim voices hpay hacc
    rw [spec_verdict_eq] at hacc
    unfold judgeAct at hacc
    cases henv : judgeEnvelope (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
    | refuse _ => rw [henv] at hacc; cases hacc
    | accept =>
        rw [henv] at hacc
        simp only [hpay] at hacc
        cases hq : hasQuorum (specGovFiber (specGetLaneState s l).sem)
            (specLookupPolicy s.basePolHist s.latestPol a.basePt) voices with
        | false => simp [hq] at hacc
        | true =>
            cases hle : laneLimitsLeBool lim (specLookupPolicy s.basePolHist s.latestPol a.basePt).capLimits with
            | false => simp [hq, hle] at hacc
            | true =>
                exact ⟨Nat.le_trans (of_decide_eq_true hq)
                         (voiceWeight_le_of_subset _ _ _ (verifiedVoices_subset _ _ voices)),
                       (laneLimitsLeBool_iff lim _).mp hle⟩
  · intro s hr l
    have hW := specWorldInv_reachable s hr
    have hcap := hW.2.2.1 (unifiedSpec.laneBasePt s l)
    have hlim := (hW.2.2.2.2.2 l).2.2.2.2.1
    rw [spec_basePolicyAt_eq, hcap]
    exact hlim

/-- Complete proof of ALL 51 Waist 1 Laws on `unifiedSpec`. -/
theorem spec_all51 : All51Laws unifiedSpec where
  law_1  := spec_L3_law1 specMechanisms
  law_2  := spec_L3_law2 specMechanisms
  law_3  := spec_L3_law3 specMechanisms
  law_4  := spec_L3_law4 specMechanisms
  law_5  := spec_L3_law5 specMechanisms
  law_6  := spec_L3_law6 specMechanisms
  law_7  := spec_law_7
  law_8  := spec_L3_law8 specMechanisms
  law_9  := spec_law_9
  law_10 := spec_law_10
  law_11 := spec_law_11
  law_12 := spec_law_12
  law_13 := spec_law_13
  law_14 := spec_law_14
  law_15 := spec_law_15
  law_16 := spec_law_16
  law_17 := spec_law_17
  law_18 := spec_law_18
  law_19 := spec_law_19
  law_20 := spec_law_20
  law_21 := spec_law_21
  law_22 := spec_law_22
  law_23 := spec_law_23
  law_24 := spec_law_24
  law_25 := spec_law_25
  law_26 := spec_law_26
  law_27 := spec_law_27
  law_28 := spec_law_28
  law_29 := spec_law_29
  law_30 := spec_law_30
  law_31 := spec_L3_law31 specMechanisms
  law_32 := spec_law_32
  law_33 := spec_law_33
  law_34 := spec_law_34
  law_35 := spec_law_35
  law_36 := spec_law_36
  law_37 := spec_law_37
  law_38 := spec_law_38
  law_39 := spec_law_39
  law_40 := spec_law_40
  law_41 := spec_L3_law41 specMechanisms
  law_42 := spec_law_42
  law_43 := spec_law_43
  law_44 := spec_law_44
  law_45 := spec_law_45
  law_46 := spec_law_46
  law_47 := spec_L3_law47 specMechanisms
  law_48 := spec_L3_law48 specMechanisms
  law_49 := spec_law_49
  law_50 := spec_law_50
  law_51 := spec_L3_law51 specMechanisms

/-! ===========================================================================
    SECTION 4 — PROOFS OF ALL 12 ADVERSARIAL ANTI-ATTACKS (`W-1..W-12`)
    =========================================================================== -/

theorem spec_allAttacks : AllAntiAttacks unifiedSpec where
  a_sybil_2step_owner_inflation := by
    intro s l a act voices hr hpay hfive hlt
    cases hv : (unifiedSpec.applyLaneStep s l a).2.1 with
    | refuse _ => rfl
    | accept =>
        have hge := spec_law_17 s hr l a act voices hpay hfive hv
        omega
  a_multikey_solo_coup := by
    intro s l a act pid s1 s2 hr hlen hpay hfive
    cases hv : (unifiedSpec.applyLaneStep s l a).2.1 with
    | refuse _ => rfl
    | accept =>
        have hge := spec_law_17 s hr l a act [(pid, s1), (pid, s2)] hpay hfive hv
        have hval := (specWorldInv_reachable s hr).2.2.2.2.2 l |>.2.2.1
        rw [spec_gov_eq] at hge hlen
        have hlt := ownerWeight_lt_of_validGov hval hlen pid
        simp only [List.map, voiceWeight_singleton_dup] at hge
        omega
  a_borrow_to_give_laundering := by
    intro s l a spec usedPid hr hpay hu hkind hg
    exact spec_law_25.2.1 s hr l a spec usedPid hpay hu hkind hg
  a_borrow_ends_lender := by
    intro s l a usedPid parPid hr hpay hu hkind hpar
    exact spec_law_25.2.2.2 s hr l a usedPid parPid hpay hu hkind (Or.inr hpar)
  a_write_only_oracle := by
    refine ⟨fun s l a p e k rv tid hr hns hpay =>
      spec_law_39.1 s hr l a p e k rv tid hpay hns, ?_⟩
    intro s l p a_sec a_probe hr hns hne hu1 hu2 hp1 hp2
    exact spec_law_13.2 s hr l p p a_sec a_probe hp1 hp2
      (Or.inr ⟨hns, hne, hu1, hu2⟩)
      (by cases h : a_probe.raw.payload with
          | writeFact _ _ _ _ r => cases r with | none => trivial | some _ => exact hns
          | _ => exact hns)
  a_cross_part_quota_probe := by
    intro s l pA pB aSec who hr hne hp
    exact spec_law_43 s hr l aSec pB pA who (fun h => hne h.symm) hp
  a_reaction_unreleased_leak := by
    intro s l rid tr em pSrc hr hnil htp hem
    have h45 := spec_law_45.1 s hr l rid tr em hem
    rw [htp] at h45
    cases hp : em.raw.payload with
    | callOutIntent _ _ =>
        rw [hp] at h45
        obtain ⟨rel, hmem, _⟩ := h45
        rw [hnil] at hmem; cases hmem
    | _ =>
        rw [hp] at h45
        dsimp only [ActPayload.targetPart?] at h45 ⊢
        try exact trivial
        try (rcases h45 with heq | ⟨rel, hmem, _⟩; exact heq; rw [hnil] at hmem; cases hmem)
  a_cross_part_blob_probe := by
    intro s u l p d hr hns
    cases h : unifiedSpec.blobRead s u l p d with
    | none => rfl
    | some b =>
        have hsee := spec_law_46.2 s hr u l p d (by simp [h])
        rw [hns] at hsee; cases hsee
  a_byte_limit_ram_bomb := by
    intro s l a hr _ hby
    exact spec_law_49 s hr l a (Or.inr hby)
  a_cause_chain_bomb := by
    intro s l a c hr hc hgt
    exact spec_law_44.2.1 s hr l a c hc hgt
  a_unauth_register_key := by
    intro s l a targetOwner k _ hpay hne hno
    rw [spec_verdict_eq]
    unfold judgeAct
    cases judgeEnvelope _ a with
    | refuse _ => rfl
    | accept =>
        have hne' : (a.raw.sender == .person targetOwner) = false := beq_false_of_ne hne
        have hno' : partyIsOwner (specGovFiber (specGetLaneState s l).sem).gov a.raw.sender = false := hno
        simp [hpay, hne', hno', Verdict.isAccept]
  a_unchallenged_or_early_remove_silent := by
    intro s l a target projT voices hr hpay hnc
    have hW := specWorldInv_reachable s hr
    rw [spec_verdict_eq]
    unfold judgeAct
    cases judgeEnvelope _ a with
    | refuse _ => rfl
    | accept =>
        simp only [hpay, judgeGovAct]
        split; · rfl
        split; · rfl
        cases hm : hasMatureChallengeBool (specGovFiber (specGetLaneState s l).sem) target a.time with
        | false => rfl
        | true =>
            exfalso; apply hnc
            unfold hasMatureChallengeBool at hm
            obtain ⟨⟨tgt', t_c⟩, hmem, hcond⟩ := List.any_eq_true.mp hm
            simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at hcond
            obtain ⟨rfl, htime⟩ := hcond
            obtain ⟨pre, e_c, suf, hsp, hvac, hpc, htc, hsuf⟩ :=
              (hW.2.2.2.2.2 l).2.2.2.2.2.2.2.2.2 tgt' t_c hmem
            rw [spec_gov_eq]
            refine ⟨pre, e_c, suf, hsp, hvac, hpc, by rw [htc]; exact htime, hsuf⟩

end Waist1.Unified

