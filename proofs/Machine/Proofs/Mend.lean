import Machine.Proofs.Findings
import Machine.Proofs.Silence
import Machine.Proofs.Shape

/-!
# Item 9: after the mend of 15 December 2026

Where an act sits, the window of a revoked key, what an act adds to a slot,
every owner state that is reached, the state an owner act names, and the
writer who cannot see. The three statements about true time are in
`Machine/Proofs/Timed.lean`.
-/

namespace Machine.Proofs
open Machine Machine.Pairs

/-! ## Where an act sits -/

theorem entry_fixed {t : Table} (ht : t ∈ [Table.machine, Table.page]) {k : Kind}
    (hk : k.onFixedPath = true) : (t.entry k).sits = .fixed := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl <;> revert hk <;> cases k <;> decide

theorem entry_somewhere {t : Table} (ht : t ∈ [Table.machine, Table.page]) (k : Kind) :
    (t.entry k).sits ≠ .anywhere := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl <;> cases k <;> decide

theorem entry_each {t : Table} (ht : t ∈ [Table.machine, Table.page]) :
    t.code.eachStart = true ∧ (t.entry .ownerState).naming = .must ∧
      (t.entry .ownerState).startedBy = .winning := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl <;> exact ⟨rfl, rfl, rfl⟩

theorem judgingPoint_fixed {t : Table} {s : State} {a : Act} (h : a.place = .fixed) :
    judgingPoint t s a = a.stamp.later (reachedOf s .fixed) := by
  simp [judgingPoint, h]

/-- Laws 7, 17, 21. -/
theorem theFixedPathIsNotTheSendersChoice : Machine.theFixedPathIsNotTheSendersChoice := by
  rintro t ht base s a hj ⟨st, hst, hk⟩
  have h := (placed_parts (backed_placed (judge_taken hj).2.1)).1 st hst
  rw [entry_fixed ht hk] at h
  have hp : a.place = .fixed := by
    cases hp : a.place with
    | fixed => rfl
    | part _ => rw [hp] at h; cases h
  exact ⟨hp, judgingPoint_fixed hp⟩

/-- Law 7. -/
theorem anEndSitsWhereWhatItEndsSits : Machine.anEndSitsWhereWhatItEndsSits := by
  intro t ht base s a hj e he it hf
  obtain ⟨it', hf', h⟩ := (placed_parts (backed_placed (judge_taken hj).2.1)).2 e he
  rw [hf] at hf'
  cases hf'
  exact (h.resolve_left (entry_somewhere ht _)).symm

/-! ## The window of a revoked key -/

theorem reached_run (t : Table) (base : BaseRecord) (s : State) (h : List Act) (pl : Place) :
    (reachedOf s pl).le (reachedOf (run t base s h).state pl) := by
  refine run_induct (P := fun s' => (reachedOf s pl).le (reachedOf s' pl)) ?_ h s
    (Stamp.le_refl _)
  intro s' a hs'
  obtain ⟨h1, h2, h3⟩ := (theStateOnlyGrows t base s' a).2.2 pl
  exact ⟨Nat.le_trans hs'.1 h1, Nat.le_trans hs'.2.1 h2, Nat.le_trans hs'.2.2 h3⟩

theorem machine_mem : Table.machine ∈ [Table.machine, Table.page] := List.mem_cons_self ..

/-- Laws 7, 17, 32. -/
theorem anIAmHereClosesTheKeyWindow : Machine.anIAmHereClosesTheKeyWindow := by
  rintro base s h₁ h₂ c v p k n hno ⟨st, hst, hk⟩ hn hc hw hkey hv hsig hj
  obtain ⟨hp, hjp⟩ := theFixedPathIsNotTheSendersChoice _ machine_mem base _ c hc
    ⟨st, hst, by rw [hk]; rfl⟩
  obtain ⟨sv, hsv, hkv⟩ := hv
  obtain ⟨-, hjv⟩ := theFixedPathIsNotTheSendersChoice _ machine_mem base _ v hj
    ⟨sv, hsv, by rw [hkv]; rfl⟩
  -- the fixed path has reached `n`
  have h1 : n ≤ (reachedOf (step Table.machine base (run Table.machine base s h₁).state c).1
      .fixed).base := by
    have : (reachedOf (State.take (run Table.machine base s h₁).state c
        (judgingPoint Table.machine (run Table.machine base s h₁).state c)) c.place).base ≥
        c.stamp.base := by
      rw [reachedOf_take_self, hjp]
      exact Nat.le_trans (Nat.le_max_left _ _) (Nat.le_max_left _ _)
    rw [hp] at this
    rw [step_taken hc]
    exact Nat.le_trans hn this
  have h2 := (reached_run Table.machine base
    (step Table.machine base (run Table.machine base s h₁).state c).1 h₂ .fixed).1
  have hrun : (run Table.machine base s (h₁ ++ [c] ++ h₂)).state =
      (run Table.machine base
        (step Table.machine base (run Table.machine base s h₁).state c).1 h₂).state := by
    rw [List.append_assoc, run_append, run_append, run_singleton]
  refine aVoiceNeedsAKeyHeldAtTheJudgingPoint base _ v p k hw hkey hsig ⟨sv, hsv, hkv⟩
    (hno _ ?_) hj
  rw [hjv, hrun]
  exact Nat.le_trans (Nat.le_trans h1 h2) (Nat.le_max_right _ _)

/-! ## One item to a slot -/

/-- Law 17. -/
theorem anActAddsOneItemToASlot : Machine.anActAddsOneItemToASlot := by
  intro t ht base s a k pl sl
  by_cases hj : judge t base s a = .taken
  · rw [step_taken hj, take_started, slotItems_append, List.length_append]
    refine Nat.add_le_add_left ?_ _
    have h := (refuser_none_iff.1 (judge_taken hj).2.2).2.1 (entry_each ht).1
    have hnd : (a.starts.filterMap (fun st => st.slot.map (fun sl => (st.kind, sl)))).Nodup := by
      simpa [oncePerSlot] using h
    have h1 : (a.starts.filterMap
        (fun st => st.slot.map (fun sl => (st.kind, sl)))).count (k, sl) ≤ 1 := by
      rw [hnd.count]
      split <;> omega
    rw [List.count_filterMap] at h1
    refine Nat.le_trans ?_ h1
    rw [slotItems, newItems, List.filter_map, List.length_map, ← List.countP_eq_length_filter]
    refine List.countP_mono_left fun st _ hst => ?_
    simp only [Function.comp, Bool.and_eq_true, beq_iff_eq] at hst
    simp [hst.1.1, hst.2]
  · rw [step_refused hj]
    omega

/-! ## Every owner state that is reached -/

/-- The owner state an item holds, with its id. -/
def stateOfItem (it : Item) : Option (Id × OwnerState) :=
  match it.payload with
  | .body (.owners os) => some (it.id, os)
  | _ => none

theorem ownerState_eq (l : List Item) :
    ownerState l = (l.filter (fun it => it.kind == .ownerState)).getLast?.bind stateOfItem := by
  unfold ownerState stateOfItem
  cases (l.filter (fun it => it.kind == .ownerState)).getLast? <;> rfl

/-- After a taken act the current owner state is one that the act started, or
it started none and the state is the one there was. -/
theorem ownerState_take {s : State} {a : Act} {now : Stamp} {x : Id} {os : OwnerState}
    (h : ownerState (s.take a now).started = some (x, os)) :
    (∃ st ∈ a.starts, st.kind = .ownerState ∧ st.id = x ∧ st.payload = .body (.owners os)) ∨
      ((∀ st ∈ a.starts, st.kind ≠ .ownerState) ∧ ownerState s.started = some (x, os)) := by
  rw [ownerState_eq, take_started, List.filter_append, List.getLast?_append] at h
  cases hl : ((newItems a now).filter (fun it => it.kind == .ownerState)).getLast? with
  | none =>
    rw [hl] at h
    refine .inr ⟨fun st hst hk => ?_, by rw [ownerState_eq]; simpa using h⟩
    have : ({ st with place := a.place, stamp := now } : Item) ∈
        (newItems a now).filter (fun it => it.kind == .ownerState) :=
      List.mem_filter.2 ⟨List.mem_map.2 ⟨st, hst, rfl⟩, by simp [hk]⟩
    rw [List.getLast?_eq_none_iff.1 hl] at this
    cases this
  | some it =>
    rw [hl] at h
    obtain ⟨hm, hk⟩ := List.mem_filter.1 (List.mem_of_getLast? hl)
    obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hm
    refine .inl ⟨st, hst, by simpa using hk, ?_⟩
    simp only [Option.some_or, Option.bind_some, stateOfItem] at h
    split at h
    · rename_i os' hp
      cases h
      exact ⟨rfl, hp⟩
    · cases h

theorem runBase_induct {t : Table} {P : State → Prop}
    (hstep : ∀ base s a, P s → P (step t base s a).1) (h : List Act) (s : State) (hs : P s) :
    P (runBase t s h).1.state := by
  unfold runBase
  have key : ∀ (h : List Act) (x : Line × BaseRecord), P x.1.state →
      P (h.foldl (baseStep t) x).1.state := by
    intro h
    induction h with
    | nil => intro x hx; exact hx
    | cons a h ih => intro x hx; exact ih _ (hstep _ _ _ hx)
  exact key h _ hs

/-- What holds of the first owner state, and of each one that a taken act
starts, holds of every one that is reached. -/
theorem everyOwnerState_of_starts {t : Table} {P : OwnerState → Prop}
    (hstart : ∀ base s a, judge t base s a = .taken → ∀ st ∈ a.starts, st.kind = .ownerState →
      ∀ os, st.payload = .body (.owners os) → P os)
    {s : State} (hs : ∀ x os, ownerState s.started = some (x, os) → P os) :
    everyOwnerStateReached t s P := by
  have hstep : ∀ base (s : State) a,
      (∀ x os, ownerState s.started = some (x, os) → P os) →
      ∀ x os, ownerState (step t base s a).1.started = some (x, os) → P os := by
    intro base s a hs x os h
    by_cases hj : judge t base s a = .taken
    · rw [step_taken hj] at h
      rcases ownerState_take h with ⟨st, hst, hk, -, hp⟩ | ⟨-, h⟩
      · exact hstart base s a hj st hst hk os hp
      · exact hs x os h
    · rw [step_refused hj] at h
      exact hs x os h
  exact ⟨fun base h => run_induct (P := fun s => ∀ x os, ownerState s.started = some (x, os) →
      P os) (hstep base) h s hs,
    fun h => runBase_induct (P := fun s => ∀ x os, ownerState s.started = some (x, os) →
      P os) hstep h s hs⟩

theorem start_lawful {t : Table} (ht : t ∈ [Table.machine, Table.page]) {base : BaseRecord}
    {s : State} {a : Act} (hj : judge t base s a = .taken) {st : Start} (hst : st ∈ a.starts)
    (hk : st.kind = .ownerState) {os : OwnerState} (hp : st.payload = .body (.owners os)) :
    lawfulState t.code os = true := by
  have h := (refuser_none_iff.1 (judge_taken hj).2.2).2.2.1
  rw [checkedStates, (entry_each ht).1, List.all_eq_true] at h
  refine h os (List.mem_filterMap.2 ⟨st, hst, ?_⟩)
  simp [hk, hp]

/-- Law 17. -/
theorem tIsAtLeastOneInEveryOwnerState : Machine.tIsAtLeastOneInEveryOwnerState := by
  intro t ht s hs
  refine everyOwnerState_of_starts (fun base s a hj st hst hk os hp => ?_) hs
  have h := start_lawful ht hj hst hk hp
  simp only [lawfulState, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1.1.1.1

theorem total_eq (ws : List (Nat × Nat)) (A : List Nat) (hA : ∀ w ∈ ws, w.1 ∈ A) (n : Nat) :
    (ws.map (·.2)).foldl (· + ·) n = n + weightOf ws A := by
  induction ws generalizing n with
  | nil => simp
  | cons w ws ih =>
    rw [List.map_cons, List.foldl_cons, ih fun x hx => hA x (List.mem_cons_of_mem _ hx),
      weightOf_cons, ite_eq_left (hA w (List.mem_cons_self ..))]
    omega

theorem weightOf_single {ws : List (Nat × Nat)} (hd : (ws.map (·.1)).Nodup) {w : Nat × Nat}
    (hw : w ∈ ws) : weightOf ws [w.1] = w.2 := by
  induction ws with
  | nil => cases hw
  | cons y ws ih =>
    simp only [List.map_cons, List.nodup_cons] at hd
    rw [weightOf_cons]
    rcases List.mem_cons.1 hw with rfl | hw
    · have : weightOf ws [w.1] = 0 := by
        rw [weightOf_congr (S' := []) (fun x hx => ?_)]
        · clear ih hd hw
          induction ws with
          | nil => rfl
          | cons z ws ih => rw [weightOf_cons, ih]; simp
        · simp only [List.mem_singleton, List.not_mem_nil, iff_false]
          intro e
          exact hd.1 (List.mem_map.2 ⟨x, hx, e⟩)
      simp [this]
    · have : y.1 ≠ w.1 := fun e => hd.1 (List.mem_map.2 ⟨w, hw, e.symm⟩)
      simp [this, ih hd.2 hw]

theorem weightOf_none (ws : List (Nat × Nat)) : weightOf ws [] = 0 := by
  induction ws with
  | nil => rfl
  | cons w ws ih => rw [weightOf_cons, ih]; simp

theorem family_lawful {c : Code} {os : OwnerState} (h : lawfulState c os = true)
    (hd : distinct (os.seats.map (·.id)) = true) : os.family.Lawful := by
  simp only [lawfulState, Bool.and_eq_true, decide_eq_true_eq, Bool.or_eq_true,
    List.all_eq_true] at h
  obtain ⟨⟨⟨⟨h1, -⟩, h3⟩, h4⟩, -⟩ := h
  have howners : os.family.owners = os.seats.map (·.id) := by
    simp [OwnerState.family, Family.weighted]
  have hwins : ∀ S, os.family.wins S = true ↔
      os.T ≤ weightOf (os.seats.map (fun s => (s.id, s.weight))) S := fun S => by
    simp [OwnerState.family, Family.weighted]
  refine ⟨by rw [howners]; exact hd, ?_, ?_, ?_⟩
  · rw [hwins, howners]
    have := total_eq (os.seats.map (fun s => (s.id, s.weight))) (os.seats.map (·.id))
      (fun w hw => by
        obtain ⟨s, hs, rfl⟩ := List.mem_map.1 hw
        exact List.mem_map.2 ⟨s, hs, rfl⟩) 0
    rw [List.map_map] at this
    have e : (os.seats.map (·.weight)) =
        os.seats.map ((·.2) ∘ fun s : Seat => (s.id, s.weight)) := rfl
    rw [e, this] at h3
    omega
  · rw [← Bool.not_eq_true, hwins, weightOf_none]
    omega
  · intro h2 o ho
    rw [howners] at h2 ho
    obtain ⟨s, hs, rfl⟩ := List.mem_map.1 ho
    rw [List.length_map] at h2
    have hlt := (h4.resolve_left (by omega)) s hs
    rw [← Bool.not_eq_true, hwins]
    have : weightOf (os.seats.map (fun s => (s.id, s.weight))) [s.id] = s.weight :=
      weightOf_single (w := (s.id, s.weight))
        (by rw [List.map_map]; exact distinct_iff.1 hd) (List.mem_map.2 ⟨s, hs, rfl⟩)
    rw [this]
    omega

/-- Law 18. -/
theorem everyOwnerStateMeetsLaw18 : Machine.everyOwnerStateMeetsLaw18 := by
  intro t ht s hs
  refine everyOwnerState_of_starts (fun base s a hj st hst hk os hp => ?_) hs
  refine family_lawful (start_lawful ht hj hst hk hp) ?_
  have h := (backed_parts (judge_taken hj).2.1).2.1 st hst
  simp only [startBacked, Bool.and_eq_true] at h
  have h4 := h.1.2
  simp only [payloadOk, hk, hp, seatsAccount, Bool.and_eq_true] at h4
  exact h4.2

/-! ## The owner state an owner act names -/

theorem startsState_some {a : Act} (h : (startsState a).isSome = true) :
    ∃ st ∈ a.starts, st.kind = .ownerState := by
  obtain ⟨os, h⟩ := Option.isSome_iff_exists.1 h
  obtain ⟨st, hst, h⟩ := List.exists_of_findSome?_eq_some h
  refine ⟨st, hst, ?_⟩
  by_cases hk : st.kind = .ownerState
  · exact hk
  · simp [hk] at h

/-- A taken owner act stands on the current owner state. -/
theorem owner_act_stands {t : Table} (ht : t ∈ [Table.machine, Table.page]) {base : BaseRecord}
    {s : State} {a : Act} (hj : judge t base s a = .taken)
    (hs : (startsState a).isSome = true) :
    ∃ x os, ownerState s.started = some (x, os) ∧ x ∈ a.standsOn ∧
      tBacked t a s.started (judgingPoint t s a) = true := by
  obtain ⟨st, hst, hk⟩ := startsState_some hs
  have h := (backed_parts (judge_taken hj).2.1).2.1 st hst
  simp only [startBacked, hk, (entry_each ht).2.2, Bool.and_eq_true] at h
  have hb := h.2
  have hb' := hb
  unfold tBacked at hb
  cases ho : ownerState s.started with
  | none => simp [ho] at hb
  | some y =>
    refine ⟨y.1, y.2, rfl, ?_, hb'⟩
    simp only [ho, hs, Bool.or_true, Bool.not_true, Bool.or_false, Bool.and_eq_true,
      List.contains_iff_mem] at hb
    exact hb.1.1.1

theorem oneOwnerSlot_iff {s : State} : oneOwnerSlot s = true ↔
    ∀ it ∈ s.started, it.kind = .ownerState → it.place = .fixed ∧ it.slot = some (0, 0) := by
  simp only [oneOwnerSlot, List.all_eq_true]
  refine forall_congr' fun it => forall_congr' fun _ => ?_
  by_cases hk : it.kind = .ownerState <;> simp [hk]

/-- With one slot for owner states, an owner state that is started names the
current one, and sits where it sat. -/
theorem owner_start_names {t : Table} (ht : t ∈ [Table.machine, Table.page]) {base : BaseRecord}
    {s : State} {a : Act} (hone : oneOwnerSlot s = true) (hj : judge t base s a = .taken)
    {st : Start} (hst : st ∈ a.starts) (hk : st.kind = .ownerState) :
    (∀ x os, ownerState s.started = some (x, os) → st.replaces = some x) ∧
      a.place = .fixed ∧ st.slot = some (0, 0) := by
  rw [oneOwnerSlot_iff] at hone
  have h := (backed_parts (judge_taken hj).2.1).2.1 st hst
  simp only [startBacked, hk, (entry_each ht).2.1, Bool.and_eq_true] at h
  obtain ⟨y, hy⟩ := Option.isSome_iff_exists.1 h.1.1.2
  have hn := (live_parts (judge_taken hj).1).2.2.2.2 st hst
  simp only [namesOk, hy] at hn
  cases hf : find s.started y with
  | none => simp [hf] at hn
  | some it =>
    simp only [hf, hk, Bool.and_eq_true, beq_iff_eq] at hn
    obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, -⟩, h5⟩ := hn
    have h5 : isLatest s.started it = true := by simpa using h5
    obtain ⟨p1, p2⟩ := hone it (find_mem hf) h1
    refine ⟨?_, by rw [← h2, p1], by rw [← h3, p2]⟩
    intro x os ho
    have hall : slotItems s.started .ownerState .fixed (some (0, 0)) =
        s.started.filter (fun it => it.kind == .ownerState) := by
      refine List.filter_congr fun z hz => ?_
      by_cases hkz : z.kind = .ownerState
      · obtain ⟨q1, q2⟩ := hone z hz hkz
        simp [hkz, q1, q2]
      · simp [beq_eq_false_iff_ne.2 hkz]
    rw [isLatest, h1, p1, p2, hall] at h5
    rw [ownerState_eq] at ho
    cases hl : (s.started.filter (fun it => it.kind == .ownerState)).getLast? with
    | none => simp [hl] at ho
    | some z =>
      rw [hl] at h5 ho
      have hz : z.id = it.id := by simpa using h5
      simp only [Option.bind_some, stateOfItem] at ho
      split at ho
      · cases ho
        rw [hy, hz, find_id hf]
      · cases ho

theorem oneOwnerSlot_step {t : Table} (ht : t ∈ [Table.machine, Table.page]) {base : BaseRecord}
    {s : State} {a : Act} (hone : oneOwnerSlot s = true) :
    oneOwnerSlot (step t base s a).1 = true := by
  by_cases hj : judge t base s a = .taken
  · rw [step_taken hj, oneOwnerSlot_iff, take_started]
    intro it hit hk
    rcases List.mem_append.1 hit with hit | hit
    · exact oneOwnerSlot_iff.1 hone it hit hk
    · obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hit
      exact (owner_start_names ht hone hj hst hk).2
  · rw [step_refused hj]
    exact hone

/-- Law 17. -/
theorem everyOwnerActHasItsOwnState : Machine.everyOwnerActHasItsOwnState := by
  intro t ht base s hone
  have hrun : ∀ h, oneOwnerSlot (run t base s h).state = true := fun h =>
    run_induct (P := fun s => oneOwnerSlot s = true) (fun _ _ => oneOwnerSlot_step ht) h s hone
  refine ⟨?_, ?_⟩
  · intro h a ha hj
    obtain ⟨x, os, h1, h2, -⟩ := owner_act_stands ht hj ha
    exact ⟨x, os, h1, h2, fun st hst hk => (owner_start_names ht (hrun h) hj hst hk).1 x os h1⟩
  · intro h₁ h₂ a b ha hb hja hjb
    obtain ⟨x, os, h1, -, -⟩ := owner_act_stands ht hja ha
    obtain ⟨y, os', h2, -, -⟩ := owner_act_stands ht hjb hb
    rw [h1, h2]
    -- an owner state that comes after `a` has an id that was not there before `a`
    have hx : x ∈ (run t base s h₁).state.started.map (·.id) := by
      rw [ownerState_eq] at h1
      cases hl : ((run t base s h₁).state.started.filter
          (fun it => it.kind == .ownerState)).getLast? with
      | none => simp [hl] at h1
      | some z =>
        rw [hl] at h1
        simp only [Option.bind_some, stateOfItem] at h1
        split at h1
        · cases h1
          exact List.mem_map.2 ⟨z, (List.mem_filter.1 (List.mem_of_getLast? hl)).1, rfl⟩
        · cases h1
    have key : ∀ (s₁ : State) (h₂ : List Act),
        ((∀ i ∈ s₁.started.map (·.id), i ∈ (step t base s₁ a).1.started.map (·.id)) ∧
          ∀ y os, ownerState (step t base s₁ a).1.started = some (y, os) →
            y ∉ s₁.started.map (·.id)) →
        ∀ y os, ownerState (run t base (step t base s₁ a).1 h₂).state.started = some (y, os) →
          y ∉ s₁.started.map (·.id) := by
      intro s₁ h₂ h0
      refine (run_induct (P := fun s' => (∀ i ∈ s₁.started.map (·.id), i ∈ s'.started.map (·.id)) ∧
        ∀ y os, ownerState s'.started = some (y, os) → y ∉ s₁.started.map (·.id)) ?_ h₂ _ h0).2
      rintro s' c ⟨hs1, hs2⟩
      by_cases hj : judge t base s' c = .taken
      · rw [step_taken hj]
        refine ⟨fun i hi => ?_, fun y os hy => ?_⟩
        · rw [take_started, List.map_append]
          exact List.mem_append_left _ (hs1 i hi)
        · rcases ownerState_take hy with ⟨st, hst, -, hid, -⟩ | ⟨-, hy⟩
          · intro hm
            exact (live_parts (judge_taken hj).1).1 st hst (hid ▸ hs1 y hm)
          · exact hs2 y os hy
      · rw [step_refused hj]
        exact ⟨hs1, hs2⟩
    have hy : y ∉ (run t base s h₁).state.started.map (·.id) := by
      refine key (run t base s h₁).state h₂ ⟨?_, ?_⟩ y os' ?_
      · intro i hi
        rw [step_taken hja, take_started, List.map_append]
        exact List.mem_append_left _ hi
      · intro y os hy
        rw [step_taken hja] at hy
        obtain ⟨st, hst, hk⟩ := startsState_some ha
        rcases ownerState_take hy with ⟨st', hst', -, hid, -⟩ | ⟨hno, -⟩
        · intro hm
          exact (live_parts (judge_taken hja).1).1 st' hst' (hid ▸ hm)
        · exact absurd hk (hno st hst)
      · rw [List.append_assoc, run_append, run_append, run_singleton] at h2
        exact h2
    intro e
    simp only [Option.map_some, Option.some.injEq] at e
    exact hy (e ▸ hx)

/-! ## The writer who cannot see, for every judge -/

/-- Laws 7, 36. -/
theorem noJudgeForTheWriterWhoCannotSee : Machine.noJudgeForTheWriterWhoCannotSee := by
  rintro ⟨J, h1, h2, h3⟩
  have e := h3 b5 lane3 hSeen₁ hSeen₂ blindRow 4 rfl (by decide +kernel)
  have t1 : J b5 lane3 hSeen₁ blindRow = .taken :=
    h2 b5 lane3 hSeen₁ blindRow ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩
      (by decide +kernel)
  have t2 := h1 b5 lane3 hSeen₂ blindRow (e ▸ t1)
  exact absurd t2 (by decide +kernel)

end Machine.Proofs
