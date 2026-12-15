import Machine.Proofs.Laws.EZBasic

/-!
# Section F of `Machine/Laws.lean`: identity (laws 30 to 33, 56, 58)

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Laws
open Machine Machine.Proofs

/-- On the fixed path, where signatures are on, `Backed` asks a key. -/
theorem mustSign_of_on {s : State} {a : Act} (hp : a.place = .fixed) (hsys : a.sender.who ≠ .system)
    (hon : signaturesOn Table.v3 s = true ∨
      (unmade s.started = true ∧ ∃ os ∈ statesOf a, os.signatures = true)) :
    mustSign Table.v3 a s.started = true := by
  have hsf : Table.v3.signFixed = true := rfl
  have hla : Table.v3.lanesAreMade = true := rfl
  unfold mustSign
  rcases hon with hon | ⟨hu, os, hos, hsig⟩
  · by_cases hu : unmade s.started = true
    · exfalso
      unfold signaturesOn inBase at hon
      simp [hu, ownerState_none_of_unmade hu, hla] at hon
    · have hu' : unmade s.started = false := by simpa using hu
      unfold signaturesOn inBase at hon
      simp only [hu', hla, Bool.not_false, Bool.and_true, Bool.true_and] at hon
      simp [hsf, hp, hsys, hu', hon]
  · have : (statesOf a).any (·.signatures) = true := List.any_eq_true.2 ⟨os, hos, hsig⟩
    simp [hsf, hp, hsys, hu, this]

/-- What `signed` asks, said out. -/
theorem signed_spec {a : Act} {si : SignIns} (h : signed a si = true) :
    ∃ p k, a.sender.who = .person p ∧ a.sender.key = some k ∧ (p, k) ∈ si.keys := by
  unfold signed at h
  cases hw : a.sender.who with
  | person p =>
    cases hk : a.sender.key with
    | none => simp [hw, hk] at h
    | some k =>
      simp only [hw, hk, List.contains_iff_mem] at h
      exact ⟨p, k, rfl, rfl, h⟩
  | _ => simp [hw] at h

theorem signInsFor_v3 (base : BaseRecord) (s : State) (a : Act) :
    signInsFor Table.v3 base s a = (policyFor base s a).toSignIns := rfl

/-- Laws 21, 32, 53. -/
theorem everyActOnTheFixedPathIsSigned : Machine.Laws.everyActOnTheFixedPathIsSigned := by
  intro base s a hj hp hsys hon
  obtain ⟨-, hb, -⟩ := judge_taken hj
  have hs := (backed_all hb).2.2.1 (mustSign_of_on hp hsys hon)
  obtain ⟨p, k, h1, h2, h3⟩ := signed_spec hs
  exact ⟨p, k, h1, h2, h3⟩

/-- Laws 17, 33. -/
theorem anOwnerCountsOnce : Machine.Laws.anOwnerCountsOnce := by
  intro ws T S S' h
  simp only [Family.weighted]
  rw [weightOf_congr (fun w _ => h w.1)]

theorem judgingPoint_v3 (s : State) (a : Act) :
    judgingPoint Table.v3 s a = a.stamp.later (reachedOf s a.place) := by
  simp [judgingPoint, show Table.v3.blindAtOwnStamp = false from rfl]

/-- Laws 32, 58. -/
theorem aRevokedKeyStopsWorkingWithinTheDoorsLag :
    Machine.Laws.aRevokedKeyStopsWorkingWithinTheDoorsLag := by
  intro base s a p k n d hrev h1 h2 hw hk hp hon hj
  obtain ⟨-, hb, -⟩ := judge_taken hj
  have hsys : a.sender.who ≠ .system := by rw [hw]; simp
  have hs := (backed_all hb).2.2.1 (mustSign_of_on hp hsys (.inl hon))
  obtain ⟨p', k', h1', h2', h3'⟩ := signed_spec hs
  rw [hw] at h1'; cases h1'
  rw [hk] at h2'; cases h2'
  have hjp : a.stamp.base ≤ (judgingPoint Table.v3 s a).base := by
    rw [judgingPoint_v3]; exact Nat.le_max_left _ _
  rw [signInsFor_v3] at h3'
  exact hrev _ (by omega) h3'

/-- The base's record after a history: one point more than the history, and
its newest is the policy of its line. -/
theorem runBase_record (t : Table) :
    ∀ (h : List Act) (x : Line × BaseRecord), x.2.getLast? = some (policyOf x.1.state) →
      (h.foldl (baseStep t) x).2.length = x.2.length + h.length ∧
      (h.foldl (baseStep t) x).2.getLast? = some (policyOf (h.foldl (baseStep t) x).1.state)
  | [], x, hx => ⟨rfl, hx⟩
  | a :: h, x, _ => by
    rw [List.foldl_cons]
    have hx' : (baseStep t x a).2.getLast? = some (policyOf (baseStep t x a).1.state) := by
      simp [baseStep]
    obtain ⟨e1, e2⟩ := runBase_record t h _ hx'
    refine ⟨?_, e2⟩
    rw [e1]
    simp [baseStep]
    omega

/-- Laws 5, 30, 32, 56. -/
theorem theBasesRecordIsItsLinesPolicy : Machine.Laws.theBasesRecordIsItsLinesPolicy := by
  refine ⟨fun s h => ?_, fun s p k => ?_, fun s w => ?_⟩
  · obtain ⟨e1, e2⟩ := runBase_record Table.v3 h (⟨s, []⟩, [policyOf s]) rfl
    have e1 : (runBase Table.v3 s h).2.length = h.length + 1 := by
      rw [runBase, e1]; simp; omega
    refine ⟨e1, ?_⟩
    have e2 : (runBase Table.v3 s h).2.getLast? =
        some (policyOf (runBase Table.v3 s h).1.state) := e2
    unfold BaseRecord.at
    rw [List.getLast?_eq_getElem?, e1] at e2
    rw [e1, show min h.length (h.length + 1 - 1) = h.length + 1 - 1 by omega]
    simp only [List.getD_eq_getElem?_getD, e2, Option.getD_some]
  · simp only [policyOf, List.mem_filterMap, List.mem_filter, Bool.and_eq_true, beq_iff_eq,
      Bool.not_eq_true', List.contains_eq_mem, decide_eq_false_iff_not]
    constructor
    · rintro ⟨it, ⟨hit, hk, hn⟩, h⟩
      refine ⟨it, hit, hk, ?_, ?_, hn⟩
      · split at h
        · rename_i q _ hh _; cases h; exact hh
        · cases h
      · split at h
        · rename_i q _ _ hnum; cases h
          unfold numOf at hnum
          split at hnum
          · cases hnum; assumption
          · cases hnum
        · cases h
    · rintro ⟨it, hit, hk, hh, hpl, hn⟩
      refine ⟨it, ⟨hit, hk, hn⟩, ?_⟩
      simp [hh, numOf, hpl]
  · simp only [policyOf, List.mem_filterMap, List.mem_filter, Bool.and_eq_true, beq_iff_eq,
      Bool.not_eq_true', List.contains_eq_mem, decide_eq_false_iff_not]
    constructor
    · rintro ⟨it, ⟨hit, hk, hn⟩, h⟩
      refine ⟨it, hit, hk, ?_, hn⟩
      unfold numOf at h
      split at h
      · cases h; assumption
      · cases h
    · rintro ⟨it, hit, hk, hpl, hn⟩
      exact ⟨it, ⟨hit, hk, hn⟩, by simp [numOf, hpl]⟩

/-- Laws 17, 34, 56, 57. -/
theorem everyKindSitsWhereTheTableSays : Machine.Laws.everyKindSitsWhereTheTableSays := by
  intro base s a hj st hst
  obtain ⟨-, hb, -⟩ := judge_taken hj
  have hpd := backed_placed hb
  have hpl := (placed_parts hpd).1 st hst
  have hsb := (backed_parts hb).2.1 st hst
  refine ⟨fun hk => ?_, fun hk => place_fixed hpd hst (entry_fixed v3_mem hk), fun hk => ?_,
    fun hk => ?_, fun hk => ?_⟩
  · have e : (Table.v3.entry st.kind).sits = .part := by revert hk; cases st.kind <;> decide
    have h := hpl.1
    rw [e] at h
    cases hpp : a.place with
    | part n => exact ⟨n, rfl⟩
    | _ => rw [hpp] at h; simp [Sits.admits] at h
  · have e : (Table.v3.entry st.kind).sits = .policy := by revert hk; cases st.kind <;> decide
    have h := hpl.1
    rw [e] at h
    cases hpp : a.place with
    | policy => rfl
    | _ => rw [hpp] at h; simp [Sits.admits] at h
  · have e : (Table.v3.entry st.kind).sits = .person := by revert hk; cases st.kind <;> decide
    have h := hpl.2 e
    cases hpp : a.place with
    | person p =>
      rw [hpp] at h
      simp only [Place.owner?, Option.some.injEq] at h
      exact ⟨p, rfl, h.symm⟩
    | _ => rw [hpp] at h; simp [Place.owner?] at h
  · have e : (Table.v3.entry st.kind).lasts = .untilReplaced := by rw [hk]; rfl
    have h := (startBacked_parts hsb).1
    rw [e] at h
    simp only [Bool.and_eq_true] at h
    exact h.2

/-- Laws 28, 56. -/
theorem noRightReachesThePolicyOrAPersonsRecord :
    Machine.Laws.noRightReachesThePolicyOrAPersonsRecord := by
  intro it pl h
  cases pl with
  | part n => exact ⟨n, rfl⟩
  | _ => simp [rightOn] at h

end Machine.Proofs.Laws
