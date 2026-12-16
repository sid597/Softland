import Machine.Proofs.Ed4.J_Limits_Proofs

/-!
# Section J (limits, laws 49 to 51): tier 2 (run 5, frozen core 28c5f962)

Asked: `aSettingAboveTheCapIsKept`, `theCodeHoldsNoLifetimeTotal`.

Proved here: the two invariants of `Reached.lean` that point 1 of
`theCodeHoldsNoLifetimeTotal` needs (`startedIdsDiffer Table.v5`,
`everyEndedIdIsOfAStartedItemNotARow Table.v5`, by `reached_of_step`), and of
`theCodeHoldsNoLifetimeTotal` its points 1 and 2 (named theorems). Point 3
and the whole statement, and `aSettingAboveTheCapIsKept`'s points 3 and 5,
are not closed (the report, `R5/sections/J_Limits-prove2.md`).

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed4.J_Limits2
open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.Reached

/-! ## Lists -/

theorem distinct_append {α : Type} [BEq α] [LawfulBEq α] :
    ∀ (l1 l2 : List α), distinct (l1 ++ l2) = true ↔
      distinct l1 = true ∧ distinct l2 = true ∧ ∀ x ∈ l1, l2.contains x = false
  | [], l2 => by simp [distinct]
  | x :: xs, l2 => by
    have ih := distinct_append xs l2
    simp only [List.cons_append, distinct, Bool.and_eq_true, Bool.not_eq_true',
      List.contains_append, Bool.or_eq_false_iff, ih, List.mem_cons, forall_eq_or_imp]
    constructor
    · rintro ⟨⟨h1, h2⟩, h3, h4, h5⟩; exact ⟨⟨h1, h3⟩, h4, h2, h5⟩
    · rintro ⟨⟨h1, h3⟩, h4, h2, h5⟩; exact ⟨⟨h1, h2⟩, h3, h4, h5⟩

theorem find_mem {l : List Item} {i : Id} {it : Item} (h : find l i = some it) :
    it ∈ l ∧ it.id = i :=
  ⟨List.mem_of_find?_eq_some h, by simpa using List.find?_some h⟩

theorem find_of_distinct :
    ∀ (l : List Item) (it : Item), distinct (l.map (·.id)) = true → it ∈ l →
      find l it.id = some it
  | [], _, _, h => by cases h
  | x :: xs, it, hd, hm => by
    simp only [List.map_cons, distinct, Bool.and_eq_true, Bool.not_eq_true'] at hd
    unfold find
    rw [List.find?_cons]
    rcases List.mem_cons.mp hm with rfl | hm'
    · simp
    · by_cases hx : x.id = it.id
      · exfalso
        have : (xs.map (·.id)).contains x.id = true := by
          rw [hx, List.contains_iff_mem]; exact List.mem_map_of_mem hm'
        rw [hd.1] at this; cases this
      · have : (x.id == it.id) = false := by simpa using hx
        rw [this]
        exact find_of_distinct xs it hd.2 hm'

theorem mem_dedup_foldl {x : Id} :
    ∀ (l acc : List Id),
      x ∈ l.foldl (fun acc i => if acc.contains i then acc else acc ++ [i]) acc →
        x ∈ acc ∨ x ∈ l
  | [], acc, h => Or.inl h
  | y :: ys, acc, h => by
    rw [List.foldl_cons] at h
    rcases mem_dedup_foldl ys _ h with h | h
    · split at h
      · exact Or.inl h
      · rcases List.mem_append.mp h with h | h
        · exact Or.inl h
        · simp at h; subst h; exact Or.inr (List.mem_cons_self ..)
    · exact Or.inr (List.mem_cons_of_mem _ h)

/-! ## What an act ends, uses and starts -/

theorem rightOn_not_row {it : Item} {pl : Place} {r : Right} (h : rightOn it pl = some r) :
    it.kind ≠ .row := by
  intro hk
  unfold rightOn at h
  rw [hk] at h
  split at h <;> simp_all

theorem rightNow_not_row {s : List Item} {it : Item} {pl : Place} {r : Right}
    (h : rightNow s it pl = some r) : it.kind ≠ .row := by
  unfold rightNow at h
  cases hr : rightOn it pl with
  | none => rw [hr] at h; cases h
  | some r' => exact rightOn_not_row hr

/-- What an act uses is an item started before it, and no row. -/
theorem usedBy_not_row {s : State} {a : Act} {e : Id} (h : e ∈ usedBy s a) :
    ∃ it, find s.started e = some it ∧ it.kind ≠ .row := by
  unfold usedBy at h
  rcases mem_dedup_foldl _ [] h with h | h
  · cases h
  rw [List.mem_filter] at h
  rcases List.mem_append.mp h.1 with hv | hc
  · rw [List.mem_filter] at hv
    cases hf : find s.started e with
    | none => rw [hf] at hv; simp at hv
    | some it =>
      rw [hf] at hv
      simp only [Option.any_some, Bool.and_eq_true, beq_iff_eq] at hv
      exact ⟨it, rfl, by rw [hv.2.1]; decide⟩
  · rw [List.mem_flatMap] at hc
    obtain ⟨i, -, hi⟩ := hc
    split at hi
    · rename_i it hit
      split at hi
      · rename_i r hr
        split at hi
        · split at hi
          · rcases List.mem_cons.mp hi with rfl | hj
            · exact ⟨it, hit, rightNow_not_row hr⟩
            · rw [List.mem_filter] at hj
              cases hf : find s.started e with
              | none => rw [hf] at hj; simp at hj
              | some x =>
                rw [hf] at hj
                simp only [Option.any_some] at hj
                cases hx : rightNow s.started x a.place with
                | none => rw [hx] at hj; simp at hj
                | some xr => exact ⟨x, rfl, rightNow_not_row hx⟩
          · cases hi
        · cases hi
      · cases hi
    · cases hi

theorem codeEnders_row (it : Item) (who : Party) (hk : it.kind = .row) :
    codeEnders Table.v5 it who = [] := by
  unfold codeEnders
  rw [hk]
  have h1 : (Kind.row == Kind.key && it.holder != who) = false := rfl
  rw [h1]
  decide

/-- An id a taken act ends is of an item started before it, and no row. -/
theorem endBacked_not_row {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {e : Id} (h : endBacked Table.v5 a started sent ended now e = true) :
    ∃ it, find started e = some it ∧ it.kind ≠ .row := by
  obtain ⟨it, h1, en, h2, -⟩ := endBacked_iff.mp h
  refine ⟨it, h1, fun hk => ?_⟩
  rw [codeEnders_row it _ hk] at h2
  cases h2

theorem ids_map (l : List Start) (f : Start → Item) (hf : ∀ st, (f st).id = st.id) :
    (l.map f).map (·.id) = l.map (·.id) := by
  simp [List.map_map, Function.comp_def, hf]

/-! ## The two invariants (`Reached.lean`, change 2), for `Table.v5` -/

/-- The two together: ids differ, and every ended id is of a started item
that is no row. -/
def IdsInv (s : State) : Prop :=
  distinct (s.started.map (·.id)) = true ∧
    ∀ e ∈ s.ended, ∃ it ∈ s.started, it.id = e ∧ it.kind ≠ .row

theorem idsInv_step (b : BaseRecord) (l : Line) (a : Act) (hP : IdsInv l.state) :
    IdsInv (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with h | ⟨hj, h⟩
  · rw [h]; exact hP
  rw [h]
  obtain ⟨hl, hb, -⟩ := judge_taken_iff.mp hj
  obtain ⟨hlive, -⟩ := refusedLive_eq_false_iff.mp hl
  have hends := Backed_ends hb
  obtain ⟨hd, he⟩ := hP
  refine ⟨?_, ?_⟩
  · rw [take_started, List.map_append, ids_map _ _ (fun _ => rfl), distinct_append]
    refine ⟨hd, liveWith_distinct hlive, ?_⟩
    intro x hx
    cases hc : (List.map (·.id) (Table.v5.idsOf a).starts).contains x with
    | false => rfl
    | true =>
      rw [List.contains_iff_mem, List.mem_map] at hc
      obtain ⟨st, hst, rfl⟩ := hc
      have := liveWith_starts_new hlive st hst
      rw [List.contains_iff_mem.mpr hx] at this
      cases this
  · intro e hmem
    rw [take_ended, List.mem_append, List.mem_append] at hmem
    have grow : ∀ it ∈ l.state.started,
        it ∈ (l.state.take (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
          (actRoot a l.state.started
            (b.at (judgingPoint Table.v5 l.state a).base).agents)).started := by
      intro it hit; rw [take_started]; exact List.mem_append_left _ hit
    have viaFind : ∀ it, find l.state.started e = some it → it.kind ≠ .row →
        ∃ it ∈ (l.state.take (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
          (actRoot a l.state.started
            (b.at (judgingPoint Table.v5 l.state a).base).agents)).started,
          it.id = e ∧ it.kind ≠ .row := by
      intro it hf hk
      obtain ⟨hm, hid⟩ := find_mem hf
      exact ⟨it, grow it hm, hid, hk⟩
    rcases hmem with (hmem | hmem) | hmem
    · obtain ⟨it, hm, hid, hk⟩ := he e hmem
      exact ⟨it, grow it hm, hid, hk⟩
    · obtain ⟨it, hf, hk⟩ := endBacked_not_row (hends e hmem)
      exact viaFind it hf hk
    · obtain ⟨it, hf, hk⟩ := usedBy_not_row hmem
      exact viaFind it hf hk

theorem idsInv_reached : ∀ s, Reached Table.v5 s → IdsInv s :=
  reached_of_step (P := IdsInv) ⟨rfl, fun _ h => by cases h⟩ (fun _ => ⟨rfl, fun _ h => by cases h⟩)
    idsInv_step

theorem startedIdsDiffer_v5 : startedIdsDiffer Table.v5 :=
  fun s hs => (idsInv_reached s hs).1

theorem everyEndedIdIsOfAStartedItemNotARow_v5 : everyEndedIdIsOfAStartedItemNotARow Table.v5 :=
  fun s hs => (idsInv_reached s hs).2

/-! ## `theCodeHoldsNoLifetimeTotal`, point 1 -/

theorem length_filter_mono {α : Type} {p q : α → Bool} :
    ∀ (l : List α), (∀ x ∈ l, p x = true → q x = true) →
      (l.filter p).length ≤ (l.filter q).length
  | [], _ => Nat.le_refl _
  | x :: xs, h => by
    have ih := length_filter_mono xs (fun y hy => h y (List.mem_cons_of_mem _ hy))
    simp only [List.filter_cons]
    cases hp : p x <;> cases hq : q x <;> simp
    all_goals first
      | omega
      | (have := h x (List.mem_cons_self ..) hp; rw [hq] at this; cases this)

/-- A counted thing that is no row (a given, a lent, a release) sits in no
slot. -/
theorem counted_slot {it : Item} (h : it.shaped = true) (hc : it.kind.counted = true)
    (hr : it.kind ≠ .row) : it.slot = none := by
  unfold Item.shaped at h
  revert h hc hr
  cases it.kind <;> intro h hc hr <;>
    first
    | (exact absurd rfl hr)
    | (simp [Kind.counted] at hc; done)
    | (generalize hl : (Table.v3.entry _).lasts = L at h
       cases L <;> first
        | (simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at h; exact h.2)
        | (exact absurd hl (by decide)))

/-- At a reached state of `Table.v5`, what the core counts against a limit is
among the things that stand in the act's part: started there and not ended. -/
theorem countFor_le {s : State} (hs : Reached Table.v5 s) (a : Act) (ag : List (AgentId × Nat)) :
    countFor Table.v5 s a ag ≤
      (s.started.filter (fun it => it.place == a.place && !s.ended.contains it.id)).length := by
  obtain ⟨hd, he⟩ := idsInv_reached s hs
  unfold countFor
  apply length_filter_mono
  intro it hit hp
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  obtain ⟨⟨⟨hpl, hc⟩, -⟩, hheld⟩ := hp
  simp only [hpl, beq_self_eq_true, Bool.true_and, Bool.not_eq_true']
  cases hce : s.ended.contains it.id with
  | false => rfl
  | true =>
    exfalso
    obtain ⟨it', hit', hid, hk⟩ := he it.id (List.contains_iff_mem.mp hce)
    have hf := find_of_distinct _ it hd hit
    have hf' := find_of_distinct _ it' hd hit'
    rw [hid, hf] at hf'
    cases hf'
    have hsl := counted_slot (everyItemHasItsShape_v5 s hs it hit) hc hk
    have hch : Table.v5.countHeld = true := rfl
    simp only [hch, hk, ite_false, Bool.not_true, Bool.false_or] at hheld
    unfold stands at hheld
    rw [hf] at hheld
    simp only [hsl, Option.isSome_none, Bool.false_eq_true, ite_false] at hheld
    unfold chainLive at hheld
    rw [hf, hce] at hheld
    simp at hheld

theorem reached_of_next {b : BaseRecord} {l : Line} {a : Act} (h : nextActAt Table.v5 b l a) :
    Reached Table.v5 l.state := by
  rcases h with ⟨h, -⟩ | ⟨h, -⟩
  · exact ⟨b, l, Or.inl h, rfl⟩
  · exact ⟨b, l, Or.inr h, rfl⟩

theorem theCodeHoldsNoLifetimeTotal_point1 :
    ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
      judge Table.v5 b l.state a = .refused .limit →
      ∃ n, (l.state.limitOf a.place = some n ∨ (policyFor b l.state a).cap = some n) ∧
        (∀ m, l.state.limitOf a.place = some m → n ≤ m) ∧
        (∀ m, (policyFor b l.state a).cap = some m → n ≤ m) ∧
        n < (l.state.started.filter (fun it =>
              it.place == a.place && !l.state.ended.contains it.id)).length + a.starts.length := by
  intro b l a hn hj
  have hs := reached_of_next hn
  obtain ⟨-, -, hr⟩ := judge_refused_limit_iff.mp hj
  unfold refusal at hr
  obtain ⟨-, -, -, hlo⟩ := refuser_limit_iff.mp hr
  unfold limitObjects at hlo
  have hlim : (viewOf Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents).limit =
      l.state.limitOf a.place := by
    simp only [viewOf, State.limitOf, idsOf_place]
  have hcap : (polOf Table.v5 b l.state a).cap = (policyFor b l.state a).cap := by
    rw [Machine.Proofs.Ed4.J_Limits.polOf_eq]; rfl
  have hcnt := countFor_le hs (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents
  rw [idsOf_place] at hcnt
  have hst : ((Table.v5.idsOf a).starts.filter (·.kind.counted)).length ≤ a.starts.length := by
    rw [← Machine.Proofs.Ed4.J_Limits.idsOf_starts_length Table.v5 a]
    exact List.length_filter_le _ _
  have hcv : (viewOf Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents).count =
      countFor Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents := rfl
  rw [hlim, hcap, hcv] at hlo
  revert hlo
  cases hL : l.state.limitOf a.place <;> cases hC : (policyFor b l.state a).cap <;>
    simp only [limitInForce, Bool.and_false, Bool.false_eq_true, false_implies,
      Bool.and_eq_true, decide_eq_true_eq] <;> intro hlo <;> obtain ⟨-, hlo⟩ := hlo
  · rename_i c
    refine ⟨c, Or.inr rfl, ?_, ?_, by omega⟩
    · intro m h; cases h
    · intro m h; cases h; exact Nat.le_refl _
  · rename_i x
    refine ⟨x, Or.inl rfl, ?_, ?_, by omega⟩
    · intro m h; cases h; exact Nat.le_refl _
    · intro m h; cases h
  · rename_i x c
    by_cases hxc : x ≤ c
    · rw [Nat.min_eq_left hxc] at hlo
      refine ⟨x, Or.inl rfl, ?_, ?_, by omega⟩
      · intro m h; cases h; exact Nat.le_refl _
      · intro m h; cases h; exact hxc
    · rw [Nat.min_eq_right (by omega)] at hlo
      refine ⟨c, Or.inr rfl, ?_, ?_, by omega⟩
      · intro m h; cases h; omega
      · intro m h; cases h; exact Nat.le_refl _

/-! ## `theCodeHoldsNoLifetimeTotal`, point 2 (run 4's, through the contract) -/

theorem theCodeHoldsNoLifetimeTotal_point2 :
    ∀ (a : Act) (v v' : View) (o : Open) (pol : Policy) (level : Nat) (c : Code),
      refuser a v o pol level c = some .code → refuser a v' o pol level c = some .code := by
  intro a v v' o pol level c h
  exact refuser_code_iff.mpr (refuser_code_iff.mp h)

end Machine.Proofs.Ed4.J_Limits2
