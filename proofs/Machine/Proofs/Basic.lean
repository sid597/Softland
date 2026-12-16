import Machine.Statements
import Machine.Contract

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

theorem distinct_iff {α : Type} [BEq α] [LawfulBEq α] : ∀ {l : List α}, distinct l = true ↔ l.Nodup
  | [] => by simp [distinct]
  | x :: xs => by simp [distinct, distinct_iff (l := xs)]

/-! ## The step, taken apart -/

/-- The ids of the base a sender stands on in a draft (law 55), as `judge` reads them. -/
abbrev outsideOf (t : Table) (base : BaseRecord) (s : State) (a : Act) : List Id :=
  Contract.outsideOf t base s a

/-- The draft's standing in the base, with the person at its root. -/
abbrev rootsOf (t : Table) (base : BaseRecord) (s : State) (a : Act) : List (Id × Nat) :=
  Contract.rootsOf t base s a

/-- What `hiddenIsMissing` asks of the ids an act ends (law 36). -/
def hiddenBad (t : Table) (s : State) (a : Act) : Bool :=
  t.hiddenIsMissing &&
    !a.ends.all (fun e => (find s.started e).all (seesItem s a.sender.who))

/-- Edition 4 (D1): the sign-ins the judge reads are the base's, with the deploy's lock and first
owner from the state. -/
theorem signInsFor_eq (t : Table) (base : BaseRecord) (s : State) (a : Act) :
    Contract.siOf t base s a = (signInsFor t base s a).atDeploy s := by
  unfold Contract.siOf signInsFor Contract.nowOf
  rw [Contract.judgingPoint_idsOf, Contract.idsOf_stamp]

/-- The judge's three tests as edition 4 reads them: the live test, `Backed` on the act with the
ids the gate makes (and the line), the first refuser, and beside them what the live test asks of
the voices (`tBacked` or `namesHers`, the voices it counts, the ids she may end, law 59). -/
theorem judge_taken_iff {t : Table} {base : BaseRecord} {s : State} {a : Act} :
    judge t base s a = .taken ↔
    (liveWith t.staleInLive (t.idsOf a) s.started s.ended (outsideOf t base s a) = true ∧
    Backed (t.idsOf a) s.started s.sent s.ended (judgingPoint t s a) (Contract.siOf t base s a) t
      (outsideOf t base s a) (rootsOf t base s a) s.line = true ∧
    refuser (t.idsOf a) (viewOf t s (t.idsOf a) (Contract.polOf t base s a).agents)
      (openFor t s) (Contract.polOf t base s a)
      (levelAt t s (judgingPoint t s a) (t.idsOf a)) t.code = none) ∧
      ((tBacked t (t.idsOf a) s.started s.sent (judgingPoint t s a) = true ∨
          namesHers s (t.idsOf a) (outsideOf t base s a) = true) ∧
        (∀ i ∈ a.standsOn, (find s.started i).all (fun it =>
          it.kind != .voice || it.holder == a.sender.who ||
            (match it.payload with
             | .names c _ => c == contentOf (t.idsOf a)
             | _ => false)) = true) ∧
        (t.hiddenIsMissing = true →
          tBacked t (t.idsOf a) s.started s.sent (judgingPoint t s a) = false →
          ∀ e ∈ a.ends, (find s.started e).all (namesSee s (t.idsOf a)) = true)) := by
  rw [Contract.judge_taken_iff, Contract.refusedLive_eq_false_iff]
  have e1 := Contract.judgingPoint_idsOf t s a
  have e4 : Contract.nowOf t s a = judgingPoint t s a := by unfold Contract.nowOf; exact e1
  unfold Contract.backedOk Contract.refusal
  rw [e4]
  constructor
  · rintro ⟨⟨h1, h2, h3, h4⟩, h5, h6⟩
    exact ⟨⟨h1, h5, h6⟩, h2, h3, h4⟩
  · rintro ⟨⟨h1, h5, h6⟩, h2, h3, h4⟩
    exact ⟨⟨h1, h2, h3, h4⟩, h5, h6⟩

theorem judge_taken {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .taken) :
    liveWith t.staleInLive (t.idsOf a) s.started s.ended (outsideOf t base s a) = true ∧
    Backed (t.idsOf a) s.started s.sent s.ended (judgingPoint t s a) (Contract.siOf t base s a) t
      (outsideOf t base s a) (rootsOf t base s a) s.line = true ∧
    refuser (t.idsOf a) (viewOf t s (t.idsOf a) (Contract.polOf t base s a).agents)
      (openFor t s) (Contract.polOf t base s a)
      (levelAt t s (judgingPoint t s a) (t.idsOf a)) t.code = none :=
  (judge_taken_iff.1 h).1

theorem judge_taken_hidden {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .taken) :
    t.hiddenIsMissing = true →
      tBacked t (t.idsOf a) s.started s.sent (judgingPoint t s a) = false →
      ∀ e ∈ a.ends, (find s.started e).all (namesSee s (t.idsOf a)) = true :=
  (judge_taken_iff.1 h).2.2.2

theorem judge_taken_names {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .taken) :
    tBacked t (t.idsOf a) s.started s.sent (judgingPoint t s a) = true ∨
      namesHers s (t.idsOf a) (outsideOf t base s a) = true :=
  (judge_taken_iff.1 h).2.1

@[simp] theorem step_snd (t : Table) (base : BaseRecord) (s : State) (a : Act) :
    (step t base s a).2 = judge t base s a := rfl

theorem step_taken {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .taken) :
    (step t base s a).1 =
      s.take (t.idsOf a) (judgingPoint t s a)
        (actRoot a s.started (base.at (judgingPoint t s a).base).agents) := by
  simp [step, h]

theorem step_refused {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a ≠ .taken) : (step t base s a).1 = s := by
  simp [step, h]

/-- The items a taken act starts, as the gate writes them. -/
def newItems (a : Act) (now : Stamp) (root : Party) : List Item :=
  a.starts.map (fun st =>
    { st with place := a.place, stamp := now, root := root,
              giver := if isPermission st.kind then some a.sender.who else none,
              givenFrom := if isPermission st.kind && !st.hangs then st.src else none,
              lentFrom := if isPermission st.kind && st.hangs then st.src else none })

theorem take_started (s : State) (a : Act) (now : Stamp) (root : Party) :
    (s.take a now root).started = s.started ++ newItems a now root := rfl

theorem take_ended (s : State) (a : Act) (now : Stamp) (root : Party) :
    (s.take a now root).ended = s.ended ++ a.ends ++ usedBy s a := rfl

theorem newItems_ids (a : Act) (now : Stamp) (root : Party) :
    (newItems a now root).map (·.id) = a.starts.map (·.id) := by
  simp [newItems, Function.comp_def]

/-! ## The act as the gate reads it: `t.idsOf a` against `a` -/

theorem mem_madeStarts {x : ActId} : ∀ {i : Nat} {l : List Start} {st' : Start},
    st' ∈ madeStarts x i l → ∃ st ∈ l, st' = { st with id := st'.id }
  | _, [], _, h => by simp [madeStarts] at h
  | i, st :: rest, st', h => by
    simp only [madeStarts, List.mem_cons] at h
    rcases h with h | h
    · exact ⟨st, List.mem_cons_self .., by subst h; rfl⟩
    · obtain ⟨s0, hs0, he⟩ := mem_madeStarts h
      exact ⟨s0, List.mem_cons_of_mem _ hs0, he⟩

theorem madeStarts_of_mem {x : ActId} : ∀ {i : Nat} {l : List Start} {st : Start},
    st ∈ l → ∃ st' ∈ madeStarts x i l, st' = { st with id := st'.id }
  | _, [], _, h => by simp at h
  | i, s0 :: rest, st, h => by
    simp only [List.mem_cons] at h
    rcases h with h | h
    · subst h; exact ⟨{ st with id := ⟨x, i⟩ }, by simp [madeStarts], rfl⟩
    · obtain ⟨st', hs', he⟩ := madeStarts_of_mem (x := x) (i := i + 1) h
      exact ⟨st', by simp [madeStarts, hs'], he⟩

theorem madeStarts_length {x : ActId} : ∀ {i : Nat} {l : List Start},
    (madeStarts x i l).length = l.length
  | _, [] => rfl
  | i, _ :: rest => by simp [madeStarts, madeStarts_length (x := x) (i := i + 1) (l := rest)]

/-- An item the gate reads in `t.idsOf a` is one of `a`'s, its id aside. -/
theorem mem_of_idsOf_starts {t : Table} {a : Act} {st' : Start}
    (h : st' ∈ (t.idsOf a).starts) : ∃ st ∈ a.starts, st' = { st with id := st'.id } := by
  unfold Table.idsOf at h; split at h
  · exact mem_madeStarts h
  · exact ⟨st', h, rfl⟩

/-- Each of `a`'s items is one the gate reads in `t.idsOf a`, its id aside. -/
theorem idsOf_starts_of_mem {t : Table} {a : Act} {st : Start}
    (h : st ∈ a.starts) : ∃ st' ∈ (t.idsOf a).starts, st' = { st with id := st'.id } := by
  unfold Table.idsOf; split
  · exact madeStarts_of_mem h
  · exact ⟨st, h, rfl⟩

theorem idsOf_starts_length (t : Table) (a : Act) :
    (t.idsOf a).starts.length = a.starts.length := by
  unfold Table.idsOf; split
  · exact madeStarts_length
  · rfl

/-! ## `Live`, taken apart -/

theorem live_parts {m : Stale} {a : Act} {started : List Item} {ended : List Id}
    {outside : List Id}
    (h : liveWith m a started ended outside = true) :
    (∀ st ∈ a.starts, st.id ∉ started.map (·.id)) ∧
    (a.starts.map (·.id)).Nodup ∧
    (∀ e ∈ a.ends, e ∈ started.map (·.id) ∧ e ∉ ended) ∧
    (∀ i ∈ a.standsOn, i ∈ outside ∨
      (stands started ended i = true ∧ (find started i).any (·.kind == .row) = false)) ∧
    (∀ st ∈ a.starts, namesOk m started a.place st = true) := by
  simp only [liveWith, Bool.and_eq_true, List.all_eq_true, distinct_iff] at h
  obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := h
  refine ⟨?_, h2, ?_, ?_, h5⟩
  · intro st hst
    have := h1 st hst
    simpa using this
  · intro e he
    have := h3 e he
    simpa using this
  · intro i hi
    have := h4 i hi
    simp only [Bool.or_eq_true, Bool.and_eq_true, List.contains_iff_mem, Bool.not_eq_true'] at this
    rcases this with h | ⟨⟨h, h'⟩, _⟩
    · exact .inl h.1
    · exact .inr ⟨h, h'⟩

/-- Where nothing stands outside, an act stands only on what stands. -/
theorem live_parts_standsOn {m : Stale} {a : Act} {started : List Item} {ended : List Id}
    (h : liveWith m a started ended [] = true) :
    ∀ i ∈ a.standsOn, stands started ended i = true := by
  intro i hi
  rcases (live_parts h).2.2.2.1 i hi with h | h
  · cases h
  · exact h.1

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
      (∃ i ∈ a.standsOn, find started i = some it) ∧ it.heldBy a.sender.who = true := by
  simp [stood, List.mem_filter, List.mem_filterMap]

/-- The source a check looks up among what the act stands on. -/
theorem srcItem_spec {a : Act} {started : List Item} {i : Id} {it : Item}
    (h : (stood a started).find? (fun x => x.id == i) = some it) :
    it.id = i ∧ find started i = some it ∧ i ∈ a.standsOn ∧ it.heldBy a.sender.who = true := by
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

theorem contains_append_singleton {α : Type} [BEq α] [LawfulBEq α] (l : List α) (x i : α) :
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

theorem reachedOf_take_self (s : State) (a : Act) (now : Stamp) (root : Party) :
    reachedOf (s.take a now root) a.place = now.later (reachedOf s a.place) := by
  simp [reachedOf, State.take]

theorem reachedOf_take_ne (s : State) (a : Act) (now : Stamp) {root : Party} {pl : Place}
    (h : pl ≠ a.place) : reachedOf (s.take a now root) pl = reachedOf s pl := by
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

/-! ## The line: what it says to an act, and what one step does -/

/-- A line that the line takes: the answer is a verdict of the three
functions, and it is `taken`. -/
theorem answer_taken {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (h : l.answer t base a = .judged .taken) : judge t base l.state a = .taken := by
  exact Contract.Line.answer_taken h

/-- Where the table does not read the record first, the line's answer is the
verdict of the three functions. -/
theorem answer_of_not_idsOnce {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (h : t.idsOnce = false) : l.answer t base a = .judged (judge t base l.state a) := by
  simp [Line.answer, h]

theorem lineStep_state (t : Table) (base : BaseRecord) (l : Line) (a : Act) :
    (l.step t base a).state =
      if l.answer t base a = .judged .taken then (step t base l.state a).1 else l.state := by
  have ht := @answer_taken t base l a
  unfold Line.step
  revert ht
  cases l.answer t base a with
  | judged v =>
    intro ht
    cases v with
    | taken => simp [step, ht rfl]
    | refused w => simp
  | again v => intro _; simp
  | used => intro _; simp

theorem lineStep_record (t : Table) (base : BaseRecord) (l : Line) (a : Act) :
    (l.step t base a).record =
      match l.answer t base a with
      | .judged v => l.record ++ [⟨t.idsOf a, v, judgingPoint t l.state a,
          actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents⟩]
      | _ => l.record := by
  unfold Line.step
  cases l.answer t base a <;> rfl

/-- One step of a line leaves its state as it was, or takes the act as the
three functions take it. -/
theorem lineStep_cases (t : Table) (base : BaseRecord) (l : Line) (a : Act) :
    (l.step t base a).state = l.state ∨
      (l.answer t base a = .judged .taken ∧ judge t base l.state a = .taken ∧
        (l.step t base a).state = l.state.take (t.idsOf a) (judgingPoint t l.state a)
          (actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents)) := by
  rw [lineStep_state]
  by_cases h : l.answer t base a = .judged .taken
  · have hj := answer_taken h
    exact .inr ⟨h, hj, by simp [h, step_taken hj]⟩
  · exact .inl (by simp [h])

theorem lineStep_state_or (t : Table) (base : BaseRecord) (l : Line) (a : Act) :
    (l.step t base a).state = l.state ∨ (l.step t base a).state = (step t base l.state a).1 := by
  rw [lineStep_state]
  split
  · exact .inr rfl
  · exact .inl rfl

/-! ## Runs -/

/-- A history run from a line. -/
def runL (t : Table) (base : BaseRecord) (l : Line) (h : List Act) : Line :=
  h.foldl (Line.step t base) l

theorem run_eq (t : Table) (base : BaseRecord) (s : State) (h : List Act) :
    run t base s h = runL t base ⟨s, []⟩ h := rfl

@[simp] theorem runL_nil (t : Table) (base : BaseRecord) (l : Line) : runL t base l [] = l := rfl

theorem runL_cons (t : Table) (base : BaseRecord) (l : Line) (a : Act) (h : List Act) :
    runL t base l (a :: h) = runL t base (l.step t base a) h := rfl

theorem runL_append (t : Table) (base : BaseRecord) (l : Line) (h h' : List Act) :
    runL t base l (h ++ h') = runL t base (runL t base l h) h' := by
  unfold runL
  rw [List.foldl_append]

theorem runL_singleton (t : Table) (base : BaseRecord) (l : Line) (a : Act) :
    runL t base l [a] = l.step t base a := rfl

theorem run_append (t : Table) (base : BaseRecord) (s : State) (h h' : List Act) :
    run t base s (h ++ h') = runL t base (run t base s h) h' := by
  rw [run_eq, run_eq, runL_append]

theorem run_snoc (t : Table) (base : BaseRecord) (s : State) (h : List Act) (a : Act) :
    run t base s (h ++ [a]) = (run t base s h).step t base a := by
  rw [run_append]; rfl

/-- What holds of a line's state and is kept by each step of the three
functions holds after any run. -/
theorem runL_induct {t : Table} {base : BaseRecord} {P : State → Prop}
    (hstep : ∀ s a, P s → P (step t base s a).1) :
    ∀ (h : List Act) (l : Line), P l.state → P (runL t base l h).state
  | [], _, hs => hs
  | a :: h, l, hs => by
    rw [runL_cons]
    refine runL_induct hstep h _ ?_
    rw [lineStep_state]
    split
    · exact hstep _ _ hs
    · exact hs

/-- What holds at the start and is kept by each step holds after any run. -/
theorem run_induct {t : Table} {base : BaseRecord} {P : State → Prop}
    (hstep : ∀ s a, P s → P (step t base s a).1) :
    ∀ (h : List Act) (s : State), P s → P (run t base s h).state :=
  fun h s hs => runL_induct hstep h ⟨s, []⟩ hs

end Machine.Proofs
