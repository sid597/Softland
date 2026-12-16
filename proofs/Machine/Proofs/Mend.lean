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

theorem entry_fixed {t : Table} (ht : t ∈ Two) {k : Kind}
    (hk : k.onFixedPath = true) : (t.entry k).sits = .fixed := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl <;> revert hk <;> cases k <;> decide

/- taken out (run 4, last round): does not build on edition 3 (rcases on `placed`).
theorem place_fixed {t : Table} {a : Act} {started : List Item} (hp : placed t a started = true)
    {st : Start} (hst : st ∈ a.starts) (hk : (t.entry st.kind).sits = .fixed) (hh : st.hangs = false) :
    a.place = .fixed := by
  have h := ((placed_parts hp).1 st hst).1
  rcases h with h | h
  · rw [hk] at h
    cases hp : a.place <;> rw [hp] at h <;> first | rfl | cases h
  · rw [hh] at h
    simp at h

-/

/-- A start of a kind that does not last while its source does, does not hang. -/
theorem hangs_false {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {now : Stamp} {si : SignIns} {st : Start}
    (h : startBacked t a started sent ended now si st outside roots = true)
    (hl : (t.entry st.kind).lasts ≠ .whileSource) : st.hangs = false := by
  have h1 := (startBacked_parts h).1
  split at h1 <;> simp_all

theorem newItems_kind {a : Act} {st : Start} (hst : st ∈ a.starts) (now : Stamp) (root : Party) :
    ∃ it ∈ newItems a now root, it.kind = st.kind :=
  ⟨_, List.mem_map.2 ⟨st, hst, rfl⟩, rfl⟩

theorem entry_somewhere {t : Table} (ht : t ∈ Two) (k : Kind) :
    (t.entry k).sits ≠ .anywhere := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl <;> cases k <;> decide

theorem entry_each {t : Table} (ht : t ∈ Two) :
    t.code.eachStart = true ∧ (t.entry .ownerState).naming = .must ∧
      (t.entry .ownerState).startedBy = .winning := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl <;> exact ⟨rfl, rfl, rfl⟩

theorem judgingPoint_fixed {t : Table} {s : State} {a : Act} (h : a.place = .fixed) :
    judgingPoint t s a = a.stamp.later (reachedOf s .fixed) := by
  simp [judgingPoint, h]

/- Laws 7, 17, 21, `theFixedPathIsNotTheSendersChoice`: stuck on edition 2, listed
in `Check.lean`. A voice is on the fixed path and lasts `whileSource`, so it
hangs, and `placed` now lets a hanging start sit where its source sits; for an
arbitrary state its source (an ownership item) may sit in a part. The run-2
proof read `place_fixed`, which now asks that the start does not hang. -/

/- taken out (run 4, last round): does not build on edition 3 (the judge reads `t.idsOf a`).
/-- Law 7. -/
theorem anEndSitsWhereWhatItEndsSits : Machine.anEndSitsWhereWhatItEndsSits := by
  intro t ht base s a hj e he it hf
  obtain ⟨it', hf', h⟩ := (placed_parts (backed_placed (judge_taken hj).2.1)).2 e he
  rw [hf] at hf'
  cases hf'
  exact (h.resolve_left (entry_somewhere ht _)).symm

-/

/-! ## The window of a revoked key -/

theorem reached_run (t : Table) (base : BaseRecord) (s : State) (h : List Act) (pl : Place) :
    (reachedOf s pl).le (reachedOf (run t base s h).state pl) := by
  refine run_induct (P := fun s' => (reachedOf s pl).le (reachedOf s' pl)) ?_ h s
    (Stamp.le_refl _)
  intro s' a hs'
  obtain ⟨h1, h2, h3⟩ := (theStateOnlyGrows t base s' a).2.2 pl
  exact ⟨Nat.le_trans hs'.1 h1, Nat.le_trans hs'.2.1 h2, Nat.le_trans hs'.2.2 h3⟩

theorem reached_runL (t : Table) (base : BaseRecord) (l : Line) (h : List Act) (pl : Place) :
    (reachedOf l.state pl).le (reachedOf (runL t base l h).state pl) := by
  refine runL_induct (P := fun s' => (reachedOf l.state pl).le (reachedOf s' pl)) ?_ h l
    (Stamp.le_refl _)
  intro s' a hs'
  obtain ⟨h1, h2, h3⟩ := (theStateOnlyGrows t base s' a).2.2 pl
  exact ⟨Nat.le_trans hs'.1 h1, Nat.le_trans hs'.2.1 h2, Nat.le_trans hs'.2.2 h3⟩

theorem v3_mem : Table.v3 ∈ Two := List.mem_cons_self ..

/-- The state after an act that the line takes. -/
theorem run_snoc_taken {t : Table} {base : BaseRecord} {s : State} {h : List Act} {a : Act}
    (ha : answerAfter t base s h a = .judged .taken) :
    (run t base s (h ++ [a])).state = (step t base (run t base s h).state a).1 := by
  unfold answerAfter at ha
  rw [run_snoc, lineStep_state]
  simp [ha]

/- `anIAmHereClosesTheKeyWindow`: stuck on edition 2, listed in `Check.lean`. Its
run-2 proof rests on `aVoiceNeedsAKeyHeldAtTheJudgingPoint` (Findings), now
stuck for the same cause as `theFixedPathIsNotTheSendersChoice`. Kept:
/ -- Laws 7, 17, 32, 54. - /
theorem anIAmHereClosesTheKeyWindow : Machine.anIAmHereClosesTheKeyWindow := by
  rintro base s h₁ h₂ c v p k n hno ⟨st, hst, hk⟩ hn hc hw hkey hv hsig hj
  have hc' : judge Table.v3 base (run Table.v3 base s h₁).state c = .taken := answer_taken hc
  obtain ⟨hp, hjp⟩ := theFixedPathIsNotTheSendersChoice _ v3_mem base _ c hc'
    ⟨st, hst, by rw [hk]; rfl⟩
  obtain ⟨sv, hsv, hkv⟩ := hv
  obtain ⟨-, hjv⟩ := theFixedPathIsNotTheSendersChoice _ v3_mem base _ v hj
    ⟨sv, hsv, by rw [hkv]; rfl⟩
  -- the fixed path has reached `n`
  have h1 : n ≤ (reachedOf (run Table.v3 base s (h₁ ++ [c])).state .fixed).base := by
    have : (reachedOf (State.take (run Table.v3 base s h₁).state c
        (judgingPoint Table.v3 (run Table.v3 base s h₁).state c)) c.place).base ≥
        c.stamp.base := by
      rw [reachedOf_take_self, hjp]
      exact Nat.le_trans (Nat.le_max_left _ _) (Nat.le_max_left _ _)
    rw [hp] at this
    rw [run_snoc_taken hc, step_taken hc']
    exact Nat.le_trans hn this
  have h2 := (reached_runL Table.v3 base (run Table.v3 base s (h₁ ++ [c])) h₂ .fixed).1
  have hrun : run Table.v3 base s (h₁ ++ [c] ++ h₂) =
      runL Table.v3 base (run Table.v3 base s (h₁ ++ [c])) h₂ := by
    rw [run_append]
  refine aVoiceNeedsAKeyHeldAtTheJudgingPoint base _ v p k hw hkey hsig ⟨sv, hsv, hkv⟩
    (hno _ ?_) hj
  rw [hjv, hrun]
  exact Nat.le_trans (Nat.le_trans h1 h2) (Nat.le_max_right _ _)

-/

/-! ## One item to a slot -/

/- taken out (run 4, last round): does not build on edition 3 (the judge reads `t.idsOf a`).
/-- Law 17. -/
theorem anActAddsOneItemToASlot : Machine.anActAddsOneItemToASlot := by
  intro t ht base s a k pl sl
  by_cases hj : judge t base s a = .taken
  · rw [step_taken hj, take_started, slotItems_append, List.length_append]
    refine Nat.add_le_add_left ?_ _
    have h := (refuser_none_iff.1 (judge_taken hj).2.2).2.2.1 (entry_each ht).1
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

-/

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
theorem ownerState_take {s : State} {a : Act} {now : Stamp} {root : Party} {x : Id} {os : OwnerState}
    (h : ownerState (s.take a now root).started = some (x, os)) :
    (∃ st ∈ a.starts, st.kind = .ownerState ∧ st.id = x ∧ st.payload = .body (.owners os)) ∨
      ((∀ st ∈ a.starts, st.kind ≠ .ownerState) ∧ ownerState s.started = some (x, os)) := by
  rw [ownerState_eq, take_started, List.filter_append, List.getLast?_append] at h
  cases hl : ((newItems a now root).filter (fun it => it.kind == .ownerState)).getLast? with
  | none =>
    rw [hl] at h
    refine .inr ⟨fun st hst hk => ?_, by rw [ownerState_eq]; simpa using h⟩
    obtain ⟨it, hit, hik⟩ := newItems_kind hst now root
    have : it ∈ (newItems a now root).filter (fun it => it.kind == .ownerState) :=
      List.mem_filter.2 ⟨hit, by simp [hik, hk]⟩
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
    | cons a h ih =>
      intro x hx
      refine ih _ ?_
      show P (x.1.step t x.2 _).state
      rcases lineStep_state_or t x.2 x.1 (if t.baseAtOwnPosition then
          { a with stamp := { a.stamp with base := x.2.length - 1 } } else a) with e | e
      · rw [e]; exact hx
      · rw [e]; exact hstep _ _ _ hx
  exact key h _ hs

/- taken out (run 4, last round): does not build on edition 3 (the judge reads `t.idsOf a`).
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

theorem start_lawful {t : Table} (ht : t ∈ Two) {base : BaseRecord}
    {s : State} {a : Act} (hj : judge t base s a = .taken) {st : Start} (hst : st ∈ a.starts)
    (hk : st.kind = .ownerState) {os : OwnerState} (hp : st.payload = .body (.owners os)) :
    lawfulState t.code os = true := by
  have h := (refuser_none_iff.1 (judge_taken hj).2.2).2.2.2.1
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

-/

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

/- taken out (run 4, last round): does not build on edition 3 (`lawfulState` changed).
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
  refine ⟨?_, ?_⟩
  · intro t ht s hs
    refine everyOwnerState_of_starts (fun base s a hj st hst hk os hp => ?_) hs
    refine family_lawful (start_lawful ht hj hst hk hp) ?_
    have h4 := (startBacked_parts ((backed_parts (judge_taken hj).2.1).2.1 st hst)).2
    simp only [payloadOk, hk, hp, seatsAccount, Bool.and_eq_true] at h4
    exact h4.1.2
  · intro s hs
    refine everyOwnerState_of_starts (fun base s a hj st hst hk os hp => ?_) hs
    have h := start_lawful v3_mem hj hst hk hp
    have hpp : Table.v3.code.perPerson = true := rfl
    simp only [lawfulState, Bool.and_eq_true, hpp] at h
    simpa using h.2

-/

/-! ## The owner state an owner act names -/

theorem startsState_some {a : Act} (h : (startsState a).isSome = true) :
    ∃ st ∈ a.starts, st.kind = .ownerState := by
  obtain ⟨os, h⟩ := Option.isSome_iff_exists.1 h
  obtain ⟨st, hst, h⟩ := List.exists_of_findSome?_eq_some h
  refine ⟨st, hst, ?_⟩
  by_cases hk : st.kind = .ownerState
  · exact hk
  · simp [hk] at h

/-- A line with nothing on its fixed path has no owner state. -/
theorem ownerState_none_of_unmade {started : List Item} (h : unmade started = true) :
    ownerState started = none := by
  unfold unmade at h
  simp only [Bool.not_eq_true', List.any_eq_false, Bool.or_eq_true, beq_iff_eq, not_or] at h
  have : started.filter (fun it => it.kind == .ownerState) = [] := by
    rw [List.filter_eq_nil_iff]
    intro it hit
    simp [(h it hit).2]
  unfold ownerState
  simp [this]

/- taken out (run 4, last round): does not build on edition 3 (the judge reads `t.idsOf a`).
/-- A taken owner act that does not make a lane stands on the current owner
state. -/
theorem owner_act_stands {t : Table} (ht : t ∈ Two) {base : BaseRecord}
    {s : State} {a : Act} (hj : judge t base s a = .taken)
    (hs : (startsState a).isSome = true) (hm : makes t a s.started = false) :
    ∃ x os, ownerState s.started = some (x, os) ∧ x ∈ a.standsOn ∧
      tBacked t a s.started s.sent (judgingPoint t s a) = true := by
  obtain ⟨st, hst, hk⟩ := startsState_some hs
  have h := (backed_parts (judge_taken hj).2.1).2.1 st hst
  simp only [startBacked, hk, (entry_each ht).2.2, codeStarter, beq_self_eq_true, Bool.true_or,
    ↓reduceIte, ite_true, ite_self, hm, Bool.false_and, Bool.or_false,
    Bool.and_eq_true] at h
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
theorem owner_start_names {t : Table} (ht : t ∈ Two) {base : BaseRecord}
    {s : State} {a : Act} (hone : oneOwnerSlot s = true) (hj : judge t base s a = .taken)
    {st : Start} (hst : st ∈ a.starts) (hk : st.kind = .ownerState) :
    (∀ x os, ownerState s.started = some (x, os) → st.replaces = some x) ∧
      a.place = .fixed ∧ st.slot = some (0, 0) := by
  rw [oneOwnerSlot_iff] at hone
  have hfix : a.place = .fixed :=
    place_fixed (backed_placed (judge_taken hj).2.1) hst (entry_fixed ht (by rw [hk]; rfl))
      (hangs_false ((backed_parts (judge_taken hj).2.1).2.1 st hst) (by
        rw [hk]; simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
        rcases ht with rfl | rfl <;> decide))
  have h := (backed_parts (judge_taken hj).2.1).2.1 st hst
  simp only [startBacked, hk, (entry_each ht).2.1, Bool.and_eq_true] at h
  have hname := h.1.1.2
  cases hy : st.replaces with
  | none =>
    -- the first owner state of a lane, in its making act
    simp only [hy, Option.isSome_none, Bool.false_or, Bool.and_eq_true, beq_iff_eq] at hname
    obtain ⟨⟨hm, -⟩, hsl⟩ := hname
    have hu : unmade s.started = true := by
      simp only [makes, Bool.and_eq_true] at hm
      exact hm.1.2
    refine ⟨fun x os ho => ?_, hfix, hsl⟩
    rw [ownerState_none_of_unmade hu] at ho
    cases ho
  | some y =>
  have hn := (live_parts (judge_taken hj).1).2.2.2.2 st hst
  simp only [namesOk, hy] at hn
  cases hf : find s.started y with
  | none => simp [hf] at hn
  | some it =>
    simp only [hf, hk, Bool.and_eq_true, beq_iff_eq] at hn
    obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, -⟩, h5⟩ := hn
    have h5 : isLatest s.started it = true := by simpa using h5
    obtain ⟨p1, p2⟩ := hone it (find_mem hf) h1
    refine ⟨?_, hfix, by rw [← h3, p2]⟩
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
        rw [hz, find_id hf]
      · cases ho

theorem oneOwnerSlot_step {t : Table} (ht : t ∈ Two) {base : BaseRecord}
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

-/

/-- What a run from a line started comes after what the line had. -/
theorem runL_started (t : Table) (base : BaseRecord) (l : Line) (h : List Act) :
    ∃ m, (runL t base l h).state.started = l.state.started ++ m := by
  refine runL_induct (P := fun s' => ∃ m, s'.started = l.state.started ++ m) ?_ h l ⟨[], by simp⟩
  rintro s' a ⟨m, hm⟩
  obtain ⟨m', hm'⟩ := (theStateOnlyGrows t base s' a).1
  exact ⟨m ++ m', by rw [hm', hm, List.append_assoc]⟩

/- taken out (run 4, last round): does not build on edition 3 (the judge reads `t.idsOf a`).
/-- Law 17. -/
theorem everyOwnerActHasItsOwnState : Machine.everyOwnerActHasItsOwnState := by
  intro t ht base s hone
  have hrun : ∀ h, oneOwnerSlot (run t base s h).state = true := fun h =>
    run_induct (P := fun s => oneOwnerSlot s = true) (fun _ _ => oneOwnerSlot_step ht) h s hone
  refine ⟨?_, ?_⟩
  · intro h a ha hm hj
    obtain ⟨x, os, h1, h2, -⟩ := owner_act_stands ht hj ha hm
    exact ⟨x, os, h1, h2, fun st hst hk => (owner_start_names ht (hrun h) hj hst hk).1 x os h1⟩
  · intro h₁ h₂ a b ha hb hja hjb
    have hja' := answer_taken hja
    unfold answerAfter at hja
    generalize hL : run t base s h₁ = L at hja hja'
    have hmid : run t base s (h₁ ++ [a] ++ h₂) =
        runL t base ⟨L.state.take a (judgingPoint t L.state a) (actRoot a L.state.started (base.at (judgingPoint t L.state a).base).agents), (L.step t base a).record⟩ h₂ := by
      rw [List.append_assoc, run_append, List.singleton_append, runL_cons, hL]
      congr 1
      have hs : (L.step t base a).state = L.state.take a (judgingPoint t L.state a) (actRoot a L.state.started (base.at (judgingPoint t L.state a).base).agents) := by
        rw [lineStep_state, step_taken hja']
        simp [hja]
      rw [← hs]
    unfold verdictAfter at hjb
    rw [hmid] at hjb ⊢
    generalize hS : runL t base ⟨L.state.take a (judgingPoint t L.state a) (actRoot a L.state.started (base.at (judgingPoint t L.state a).base).agents),
      (L.step t base a).record⟩ h₂ = S at hjb ⊢
    -- what `a` started is in `S`
    obtain ⟨st, hst, hk⟩ := startsState_some ha
    have hin : ∃ it ∈ S.state.started, it.kind = .ownerState := by
      obtain ⟨m, hm⟩ := runL_started t base
        ⟨L.state.take a (judgingPoint t L.state a) (actRoot a L.state.started (base.at (judgingPoint t L.state a).base).agents), (L.step t base a).record⟩ h₂
      rw [hS] at hm
      obtain ⟨it, hit, hik⟩ := newItems_kind hst (judgingPoint t L.state a)
        (actRoot a L.state.started (base.at (judgingPoint t L.state a).base).agents)
      refine ⟨it, ?_, hik ▸ hk⟩
      rw [hm, take_started]
      simp only [List.mem_append]
      exact .inl (.inr hit)
    -- so `b` does not make a lane, and it stands on an owner state
    have hmb : makes t b S.state.started = false := by
      cases hmk : makes t b S.state.started with
      | false => rfl
      | true =>
        simp only [makes, Bool.and_eq_true] at hmk
        have hu := hmk.1.2
        unfold unmade at hu
        obtain ⟨it, hit, hk'⟩ := hin
        simp only [Bool.not_eq_true', List.any_eq_false] at hu
        exact absurd (by simp [hk']) (hu it hit)
    obtain ⟨y, os', h2, -, -⟩ := owner_act_stands ht hjb hb hmb
    rw [h2]
    -- an owner state that comes after `a` has an id that was not there before `a`
    have hy : y ∉ L.state.started.map (·.id) := by
      have key := runL_induct (t := t) (base := base)
        (P := fun s' => (∀ i ∈ L.state.started.map (·.id), i ∈ s'.started.map (·.id)) ∧
          ∀ y os, ownerState s'.started = some (y, os) → y ∉ L.state.started.map (·.id))
        ?_ h₂ ⟨L.state.take a (judgingPoint t L.state a) (actRoot a L.state.started (base.at (judgingPoint t L.state a).base).agents), (L.step t base a).record⟩ ⟨?_, ?_⟩
      · rw [hS] at key
        exact key.2 y os' h2
      · rintro s' c ⟨hs1, hs2⟩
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
      · intro i hi
        show i ∈ (L.state.take a _ _).started.map (·.id)
        rw [take_started, List.map_append]
        exact List.mem_append_left _ hi
      · intro y os hy
        rcases ownerState_take hy with ⟨st', hst', -, hid, -⟩ | ⟨hno, -⟩
        · intro hm
          exact (live_parts (judge_taken hja').1).1 st' hst' (hid ▸ hm)
        · exact absurd hk (hno st hst)
    intro e
    cases hx : ownerState L.state.started with
    | none => rw [hx] at e; cases e
    | some z =>
      rw [hx] at e
      simp only [Option.map_some, Option.some.injEq] at e
      apply hy
      rw [← e]
      rw [ownerState_eq] at hx
      cases hl : (L.state.started.filter (fun it => it.kind == .ownerState)).getLast? with
      | none => simp [hl] at hx
      | some w =>
        rw [hl] at hx
        simp only [Option.bind_some, stateOfItem] at hx
        split at hx
        · cases hx
          exact List.mem_map.2 ⟨w, (List.mem_filter.1 (List.mem_of_getLast? hl)).1, rfl⟩
        · cases hx

-/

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
