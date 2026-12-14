import Machine.Statements

/-!
# What every proof stands on

The step taken apart (a taken act passed the three checks; a refused one is
the identity), the folds of the three components under growth, and the walk up
a chain of lends. No statement of `Machine/Statements.lean` is proved here.

No `sorry`, no `native_decide`, no axiom of ours; no library beyond Lean's own.
-/

namespace Machine.Proofs
open Machine

/-! ## Distinct lists -/

theorem distinct_iff : ∀ {l : List Nat}, distinct l = true ↔ l.Nodup
  | [] => by simp [distinct]
  | x :: xs => by simp [distinct, distinct_iff (l := xs)]

/-! ## The step, taken apart -/

theorem judge_taken_iff {t : Table} {base : BaseRecord} {s : State} {a : Act} :
    judge t base s a = .taken ↔
    liveWith t.stale a s.started s.ended = true ∧
    Backed a s.started s.ended (judgingPoint t s a) (signInsFor t base s a) t = true ∧
    refuser a (viewOf t s a) (openOf s) (base.at (judgingPoint t s a).base)
      (a.level t s.started) t.code = none := by
  have e : judge t base s a =
      if !liveWith t.stale a s.started s.ended then .refused .live
      else if !Backed a s.started s.ended (judgingPoint t s a) (signInsFor t base s a) t then
        .refused (if placed t a s.started then .backed else .code)
      else
        match refuser a (viewOf t s a) (openOf s) (base.at (judgingPoint t s a).base)
          (a.level t s.started) t.code with
        | some w => .refused w
        | none => .taken := rfl
  rw [e]
  cases liveWith t.stale a s.started s.ended <;>
    cases Backed a s.started s.ended (judgingPoint t s a) (signInsFor t base s a) t <;>
    cases refuser a (viewOf t s a) (openOf s) (base.at (judgingPoint t s a).base)
      (a.level t s.started) t.code <;> simp

theorem judge_taken {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .taken) :
    liveWith t.stale a s.started s.ended = true ∧
    Backed a s.started s.ended (judgingPoint t s a) (signInsFor t base s a) t = true ∧
    refuser a (viewOf t s a) (openOf s) (base.at (judgingPoint t s a).base)
      (a.level t s.started) t.code = none :=
  judge_taken_iff.1 h

@[simp] theorem step_snd (t : Table) (base : BaseRecord) (s : State) (a : Act) :
    (step t base s a).2 = judge t base s a := rfl

theorem step_taken {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .taken) :
    (step t base s a).1 = s.take a (judgingPoint t s a) := by
  simp [step, h]

theorem step_refused {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a ≠ .taken) : (step t base s a).1 = s := by
  simp [step, h]

/-- The items a taken act starts. -/
def newItems (a : Act) (now : Stamp) : List Item :=
  a.starts.map (fun st => { st with place := a.place, stamp := now })

theorem take_started (s : State) (a : Act) (now : Stamp) :
    (s.take a now).started = s.started ++ newItems a now := rfl

theorem take_ended (s : State) (a : Act) (now : Stamp) :
    (s.take a now).ended = s.ended ++ a.ends := rfl

theorem newItems_ids (a : Act) (now : Stamp) :
    (newItems a now).map (·.id) = a.starts.map (·.id) := by
  simp [newItems, Function.comp_def]

/-! ## `Live`, taken apart -/

theorem live_parts {m : Stale} {a : Act} {started : List Item} {ended : List Id}
    (h : liveWith m a started ended = true) :
    (∀ st ∈ a.starts, st.id ∉ started.map (·.id)) ∧
    (a.starts.map (·.id)).Nodup ∧
    (∀ e ∈ a.ends, e ∈ started.map (·.id) ∧ e ∉ ended) ∧
    (∀ i ∈ a.standsOn, stands started ended i = true) ∧
    (∀ st ∈ a.starts, namesOk m started a.place st = true) := by
  simp only [liveWith, Bool.and_eq_true, List.all_eq_true, distinct_iff] at h
  obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := h
  refine ⟨?_, h2, ?_, h4, h5⟩
  · intro st hst
    have := h1 st hst
    simpa using this
  · intro e he
    have := h3 e he
    simpa using this

/-! ## `find` -/

theorem find_id {started : List Item} {i : Id} {it : Item}
    (h : find started i = some it) : it.id = i := by
  have := List.find?_some h
  simpa using this

theorem find_mem {started : List Item} {i : Id} {it : Item}
    (h : find started i = some it) : it ∈ started :=
  List.mem_of_find?_eq_some h

theorem find_append {started more : List Item} {i : Id} {it : Item}
    (h : find started i = some it) : find (started ++ more) i = some it := by
  unfold find at *
  simp [List.find?_append, h]

theorem find_append_of_not_mem {started more : List Item} {i : Id}
    (h : i ∉ more.map (·.id)) : find (started ++ more) i = find started i := by
  unfold find
  rw [List.find?_append]
  have : more.find? (fun it => it.id == i) = none := by
    rw [List.find?_eq_none]
    intro x hx
    simp only [beq_iff_eq]
    intro e
    exact h (List.mem_map.2 ⟨x, hx, e⟩)
  rw [this]
  simp

theorem find_isSome_iff {started : List Item} {i : Id} :
    (find started i).isSome = true ↔ i ∈ started.map (·.id) := by
  unfold find
  simp [List.find?_isSome]

/-- Where ids differ, an item is what `find` gives for its id. -/
theorem find_of_mem {started : List Item} (hd : (started.map (·.id)).Nodup) {it : Item}
    (h : it ∈ started) : find started it.id = some it := by
  induction started with
  | nil => cases h
  | cons x xs ih =>
    simp only [List.map_cons, List.nodup_cons] at hd
    rcases List.mem_cons.1 h with rfl | h'
    · simp [find]
    · have hne : x.id ≠ it.id := by
        intro e
        exact hd.1 (List.mem_map.2 ⟨it, h', e.symm⟩)
      have := ih hd.2 h'
      unfold find at *
      simp [hne, this]

/-! ## What an act stands on -/

theorem mem_stood {a : Act} {started : List Item} {it : Item} :
    it ∈ stood a started ↔
      (∃ i ∈ a.standsOn, find started i = some it) ∧ it.holder = a.sender.who := by
  simp [stood, List.mem_filter, List.mem_filterMap]

/-- The source a check looks up among what the act stands on. -/
theorem srcItem_spec {a : Act} {started : List Item} {i : Id} {it : Item}
    (h : (stood a started).find? (fun x => x.id == i) = some it) :
    it.id = i ∧ find started i = some it ∧ i ∈ a.standsOn ∧ it.holder = a.sender.who := by
  have hid : it.id = i := by simpa using List.find?_some h
  obtain ⟨⟨k, hk, hf⟩, hh⟩ := mem_stood.1 (List.mem_of_find?_eq_some h)
  have : k = i := by rw [← find_id hf, hid]
  subst this
  exact ⟨hid, hf, hk, hh⟩

/-! ## Walking up a chain -/

theorem chainLive_fuel_succ {started : List Item} {ended : List Id} :
    ∀ {f : Nat} {i : Id}, chainLive started ended f i = true →
      chainLive started ended (f + 1) i = true
  | 0, _, h => by simp [chainLive] at h
  | f + 1, i, h => by
    rw [chainLive] at h ⊢
    cases hf : find started i with
    | none => simp [hf] at h
    | some it =>
      simp only [hf, Bool.and_eq_true] at h ⊢
      refine ⟨h.1, ?_⟩
      cases hh : it.hangs with
      | false => simp
      | true =>
        cases hs : it.src with
        | none => simp [hh, hs] at h
        | some j =>
          have h2 : chainLive started ended f j = true := by simpa [hh, hs] using h.2
          simpa using chainLive_fuel_succ h2

theorem chainLive_fuel {started : List Item} {ended : List Id} {f : Nat} {i : Id}
    (h : chainLive started ended f i = true) {f' : Nat} (hle : f ≤ f') :
    chainLive started ended f' i = true := by
  induction hle with
  | refl => exact h
  | step _ ih => exact chainLive_fuel_succ ih

/-- More items after the ones there change nothing for a chain that is live. -/
theorem chainLive_append {started more : List Item} {ended : List Id} :
    ∀ {f : Nat} {i : Id}, chainLive started ended f i = true →
      chainLive (started ++ more) ended f i = true
  | 0, _, h => by simp [chainLive] at h
  | f + 1, i, h => by
    rw [chainLive] at h ⊢
    cases hf : find started i with
    | none => simp [hf] at h
    | some it =>
      simp only [find_append hf, hf, Bool.and_eq_true] at h ⊢
      refine ⟨h.1, ?_⟩
      cases hh : it.hangs with
      | false => simp
      | true =>
        cases hs : it.src with
        | none => simp [hh, hs] at h
        | some j =>
          have h2 : chainLive started ended f j = true := by simpa [hh, hs] using h.2
          simpa using chainLive_append h2

theorem contains_append_singleton (l : List Nat) (x i : Nat) :
    (l ++ [x]).contains i = (l.contains i || i == x) := by
  rw [Bool.eq_iff_iff]
  simp

/-- Ending `x` takes down `x` and what hangs on it: at every depth of walk. -/
theorem chainLive_end (started : List Item) (ended : List Id) (x : Id) :
    ∀ (f : Nat) (i : Id),
      chainLive started (ended ++ [x]) f i =
        (chainLive started ended f i && !(i == x || (ancestors started true f i).contains x))
  | 0, i => by simp [chainLive]
  | f + 1, i => by
    rw [chainLive, chainLive, ancestors, contains_append_singleton]
    cases hf : find started i with
    | none => rfl
    | some it =>
      cases hh : it.hangs with
      | false =>
        simp only [hh]
        cases ended.contains i <;> cases (i == x) <;> rfl
      | true =>
        cases hs : it.src with
        | none =>
          simp only [hh, hs]
          cases ended.contains i <;> cases (i == x) <;> rfl
        | some j =>
          have hc : (j :: ancestors started true f j).contains x =
              (j == x || (ancestors started true f j).contains x) := by
            rw [List.contains_cons, Bool.beq_comm (a := x)]
          simp only [hh, hs, chainLive_end started ended x f j, Bool.not_true, Bool.and_false,
            Bool.false_eq_true, ite_false, hc]
          cases ended.contains i <;> cases (i == x) <;> cases (j == x) <;>
            cases (ancestors started true f j).contains x <;>
            cases chainLive started ended f j <;> rfl

/-- The same for several ids at once. -/
theorem chainLive_ends (started : List Item) (ended : List Id) (f : Nat) (i : Id) :
    ∀ (es : List Id),
      (chainLive started (ended ++ es) f i = true ↔
        chainLive started ended f i = true ∧
          ∀ e ∈ es, i ≠ e ∧ e ∉ ancestors started true f i) := by
  intro es
  induction es generalizing ended with
  | nil => simp
  | cons x xs ih =>
    have : ended ++ x :: xs = (ended ++ [x]) ++ xs := by simp
    rw [this, ih, chainLive_end]
    simp [and_assoc]

/-- Fewer ended ids, more that stands. -/
theorem chainLive_of_more_ended {started : List Item} {ended es : List Id} {f : Nat} {i : Id}
    (h : chainLive started (ended ++ es) f i = true) : chainLive started ended f i = true :=
  ((chainLive_ends started ended f i es).1 h).1

theorem stands_of_more_ended {started : List Item} {ended es : List Id} {i : Id}
    (h : stands started (ended ++ es) i = true) : stands started ended i = true := by
  unfold stands at *
  cases hf : find started i with
  | none => simp [hf] at h
  | some it =>
    simp only [hf] at h ⊢
    split at h <;> rename_i hs
    · simpa [hs] using h
    · simpa [hs] using chainLive_of_more_ended h

/-- For an item in no slot, "stands" is a live chain. -/
theorem stands_eq_chainLive {started : List Item} {ended : List Id} {i : Id} {it : Item}
    (hf : find started i = some it) (hs : it.slot = none) :
    stands started ended i = chainLive started ended (started.length + 1) i := by
  simp [stands, hf, hs]

/-! ## Reached -/

theorem reachedOf_take_self (s : State) (a : Act) (now : Stamp) :
    reachedOf (s.take a now) a.place = now.later (reachedOf s a.place) := by
  simp [reachedOf, State.take]

theorem reachedOf_take_ne (s : State) (a : Act) (now : Stamp) {pl : Place}
    (h : pl ≠ a.place) : reachedOf (s.take a now) pl = reachedOf s pl := by
  have hb : (a.place == pl) = false := by simpa using Ne.symm h
  have : ∀ l : List (Place × Stamp),
      (l.filter (fun r => r.1 != a.place)).find? (fun r => r.1 == pl) =
        l.find? (fun r => r.1 == pl) := by
    intro l
    induction l with
    | nil => rfl
    | cons r rs ih =>
      by_cases hr : r.1 = a.place
      · have hr' : (r.1 == pl) = false := by rw [hr]; exact hb
        simp [hr, hb]
        simpa using ih
      · by_cases hp : r.1 = pl
        · simp [hp, h]
        · simp [hr, hp]
          simpa using ih
  simp only [reachedOf, State.take, List.find?_cons, hb]
  rw [this]

theorem Stamp.le_refl (a : Stamp) : a.le a := ⟨Nat.le_refl _, Nat.le_refl _, Nat.le_refl _⟩

theorem Stamp.le_later_right (a b : Stamp) : b.le (a.later b) :=
  ⟨Nat.le_max_right _ _, Nat.le_max_right _ _, Nat.le_max_right _ _⟩

/-! ## Runs -/

theorem foldl_record (t : Table) (base : BaseRecord) :
    ∀ (h : List Act) (l : Line),
      (h.foldl (Line.step t base) l).state =
        (h.foldl (Line.step t base) ⟨l.state, []⟩).state
  | [], _ => rfl
  | a :: h, l => by
    simp only [List.foldl_cons]
    rw [foldl_record t base h (Line.step t base l a),
        foldl_record t base h (Line.step t base ⟨l.state, []⟩ a)]
    rfl

theorem run_append (t : Table) (base : BaseRecord) (s : State) (h h' : List Act) :
    (run t base s (h ++ h')).state = (run t base (run t base s h).state h').state := by
  unfold run
  rw [List.foldl_append, foldl_record]

theorem run_singleton (t : Table) (base : BaseRecord) (s : State) (a : Act) :
    (run t base s [a]).state = (step t base s a).1 := rfl

/-- What holds at the start and is kept by each step holds after any run. -/
theorem run_induct {t : Table} {base : BaseRecord} {P : State → Prop}
    (hstep : ∀ s a, P s → P (step t base s a).1) :
    ∀ (h : List Act) (s : State), P s → P (run t base s h).state
  | [], _, hs => hs
  | a :: h, s, hs => by
    have e : a :: h = [a] ++ h := rfl
    rw [e, run_append, run_singleton]
    exact run_induct hstep h _ (hstep s a hs)

end Machine.Proofs
