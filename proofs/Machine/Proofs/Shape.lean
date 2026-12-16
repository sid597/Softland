import Machine.Proofs.Basic

/-!
# Item 1: shape

The seven statements of `MACHINE.md` §16 item 1. Each theorem is named after
its statement and holds for every table. The eighth, `aTakenActIsNotTakenAgain`,
was retired by the third pass; it is kept here under a name of its own for the
tables that do not read the record first (`aTakenActIsNotTakenAgainWithoutIds`).
-/

namespace Machine.Proofs
open Machine

/-- Laws 2, 54, as the frozen core keeps the record: the root of a refused act
is counted with the base's agents (law 60), as `Line.step` writes it. The
statement `refusedChangesNothing` names `actRoot a l.state.started` with no
agents, and is false on this core (`refusedChangesNothing_false`). -/
theorem refusedChangesNothingWithAgents :
    ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act),
      l.answer t base a ≠ .judged .taken →
      (l.step t base a).state = l.state ∧
      ((l.step t base a).record = l.record ∨
        ∃ w, (l.step t base a).record =
          l.record ++ [⟨t.idsOf a, .refused w, judgingPoint t l.state a,
            actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents⟩]) := by
  intro t base l a h
  have hs : (l.step t base a).state = l.state := by
    simpa [h] using lineStep_state t base l a
  refine ⟨hs, ?_⟩
  rw [lineStep_record]
  revert h
  cases l.answer t base a with
  | judged v =>
    intro h
    cases v with
    | taken => exact absurd rfl h
    | refused w => exact .inr ⟨w, rfl⟩
  | again v => intro _; exact .inl rfl
  | used => intro _; exact .inl rfl

/-- An agent's act under an id that is not its own: law 54 refuses it in the
code's name. -/
def cxAct : Act := { id := .picked .system 0 0, sender := { who := .agent 1 }, place := .fixed }

/-- A base in which agent 1 is person 7's (law 60). -/
def cxBase : BaseRecord := [{ agents := [(1, 7)] }]

theorem cx_answer : (Line.mk {} []).answer Table.v3 cxBase cxAct = .judged (.refused .code) := by
  decide

theorem cx_record : (Line.step Table.v3 cxBase ⟨{}, []⟩ cxAct).record =
    [⟨cxAct, .refused .code, judgingPoint Table.v3 {} cxAct, .person 7⟩] := by
  decide

/-- Against `refusedChangesNothing`: the line keeps the refused act with root
person 7 (the base names agent 1 as hers), where the statement says
`actRoot a []`, which is agent 1. -/
theorem refusedChangesNothing_false : ¬ Machine.refusedChangesNothing := by
  intro h
  have hn : (Line.mk {} []).answer Table.v3 cxBase cxAct ≠ .judged .taken := by
    rw [cx_answer]; decide
  rcases (h Table.v3 cxBase ⟨{}, []⟩ cxAct hn).2 with e | ⟨w, e⟩
  · rw [cx_record] at e; cases e
  · rw [cx_record] at e
    have h7 : Party.person 7 = actRoot cxAct [] := by
      simpa using congrArg (fun r : List Judged => r.map (·.root)) e
    revert h7
    decide

/-- Laws 1, 7. -/
theorem theStateOnlyGrows : Machine.theStateOnlyGrows := by
  intro t base s a
  by_cases h : judge t base s a = .taken
  · rw [step_taken h]
    refine ⟨⟨_, rfl⟩, ⟨(t.idsOf a).ends ++ usedBy s (t.idsOf a), List.append_assoc ..⟩, ?_⟩
    intro pl
    by_cases hp : pl = a.place
    · subst hp
      rw [← Contract.idsOf_place t a, reachedOf_take_self]
      exact Stamp.le_later_right _ _
    · rw [reachedOf_take_ne _ _ _ (by rw [Contract.idsOf_place]; exact hp)]
      exact Stamp.le_refl _
  · rw [step_refused h]
    exact ⟨⟨[], by simp⟩, ⟨[], by simp⟩, fun _ => Stamp.le_refl _⟩

/- Laws 26, 27. `theGateEndsOnlyWhatIsNamed` is not proved on edition 4: the gate now also ends
what the act uses (D7, `usedBy`: a voice it stands on that agrees to it, a cover of one exact act),
so `(step ..).1.ended = s.ended ++ a.ends` fails for such an act. Listed in `Check.lean`;
the negation is not yet written. What it needs: a state with a voice and an act that stands on it. -/

/-- Laws 13, 14, 46. -/
theorem verdictsIgnoreBytesAndIndexes : Machine.verdictsIgnoreBytesAndIndexes := by
  intro ι t base fold w h
  induction h generalizing w with
  | nil => rfl
  | cons x xs ih =>
    show (World.run t base fold (World.step t base fold w x) xs).line = _
    rw [ih]
    rfl

theorem store_line_step (t : Table) (base : BaseRecord) (st : Store) (x : Nat × Act) (n : Nat) :
    (Store.step t base st x).line n =
      (st.line n).map (fun l => if x.1 = n then l.step t base x.2 else l) := by
  unfold Store.step Store.line
  rw [List.find?_map]
  have hp : ((fun e : Nat × Line => e.1 == n) ∘
      fun e => if e.1 == x.1 then (e.1, e.2.step t base x.2) else e) = (fun e => e.1 == n) := by
    funext e
    simp only [Function.comp]
    split <;> rfl
  rw [hp]
  cases hf : st.find? (fun e => e.1 == n) with
  | none => rfl
  | some e =>
    have hn : e.1 = n := by simpa using List.find?_some hf
    by_cases hx : x.1 = n
    · have : e.1 = x.1 := by rw [hn, hx]
      simp [this, hx]
    · have : ¬ e.1 = x.1 := fun h => hx (by rw [← h, hn])
      simp [this, hx]

/-- Laws 3, 4. -/
theorem lanesDoNotReadEachOther : Machine.lanesDoNotReadEachOther := by
  intro t base st h n
  induction h generalizing st with
  | nil => simp [Store.run]
  | cons x xs ih =>
    show (Store.run t base (Store.step t base st x) xs).line n = _
    rw [ih, store_line_step]
    by_cases hx : x.1 = n <;> simp [hx, Function.comp_def]

/-- Laws 26, 42. -/
theorem anIdStartsOnce : Machine.anIdStartsOnce := by
  intro t base s h hd
  refine run_induct (P := fun s => distinct (s.started.map (·.id)) = true) ?_ h s hd
  intro s a hs
  by_cases ht : judge t base s a = .taken
  · obtain ⟨hl, -, -⟩ := judge_taken ht
    obtain ⟨h1, h2, -, -, -⟩ := live_parts hl
    rw [step_taken ht, take_started, List.map_append, newItems_ids, distinct_iff,
      List.nodup_append]
    refine ⟨distinct_iff.1 hs, h2, ?_⟩
    intro i hi j hj e
    obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hj
    exact h1 st hst (e ▸ hi)
  · rw [step_refused ht]
    exact hs

/-- Started ids and ended ids stay. -/
theorem runL_grows (t : Table) (base : BaseRecord) (l : Line) (h : List Act) :
    (∀ i ∈ l.state.started.map (·.id), i ∈ (runL t base l h).state.started.map (·.id)) ∧
    (∀ i ∈ l.state.ended, i ∈ (runL t base l h).state.ended) := by
  refine runL_induct (P := fun s' =>
    (∀ i ∈ l.state.started.map (·.id), i ∈ s'.started.map (·.id)) ∧
      (∀ i ∈ l.state.ended, i ∈ s'.ended))
    ?_ h l ⟨fun _ h => h, fun _ h => h⟩
  intro s' a hs'
  obtain ⟨⟨m1, e1⟩, ⟨m2, e2⟩, -⟩ := theStateOnlyGrows t base s' a
  rw [e1, e2]
  refine ⟨fun i hi => ?_, fun i hi => ?_⟩
  · rw [List.map_append]
    exact List.mem_append_left _ (hs'.1 i hi)
  · exact List.mem_append_left _ (hs'.2 i hi)

theorem run_grows (t : Table) (base : BaseRecord) (s : State) (h : List Act) :
    (∀ i ∈ s.started.map (·.id), i ∈ (run t base s h).state.started.map (·.id)) ∧
    (∀ i ∈ s.ended, i ∈ (run t base s h).state.ended) :=
  runL_grows t base ⟨s, []⟩ h

/-- Laws 2, 42, on a table that does not read the record first. This was the
statement `aTakenActIsNotTakenAgain` before the third pass, which retired it:
on such a table the three components alone keep an act from being taken
twice. Law 54 says more, and on `Table.v3` the line keeps its act ids
(`anActIdIsUsedOnce`, `aRepeatIsAnsweredNotJudged`). -/
theorem aTakenActIsNotTakenAgainWithoutIds :
    ∀ (t : Table) (base : BaseRecord) (s : State) (h h' : List Act) (a : Act),
      t.idsOnce = false → (a.starts ≠ [] ∨ a.ends ≠ []) →
      verdictAfter t base s h a = .taken → verdictAfter t base s (h ++ [a] ++ h') a ≠ .taken := by
  intro t base s h h' a hid hne h1 h2
  unfold verdictAfter at h1 h2
  rw [List.append_assoc, run_append, List.singleton_append, runL_cons] at h2
  generalize hl : run t base s h = l at h1 h2
  have hst : (l.step t base a).state = l.state.take (t.idsOf a) (judgingPoint t l.state a)
      (actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents) := by
    rw [lineStep_state, step_taken h1]
    simp [answer_of_not_idsOnce hid, h1]
  obtain ⟨g1, g2⟩ := runL_grows t base (l.step t base a) h'
  obtain ⟨hl', -, -⟩ := judge_taken h2
  obtain ⟨l1, -, l3, -, -⟩ := live_parts hl'
  rw [hst] at g1 g2
  rcases hne with hne | hne
  · have hne' : (t.idsOf a).starts ≠ [] := by
      intro e; apply hne
      have := idsOf_starts_length t a
      rw [e] at this
      exact List.eq_nil_of_length_eq_zero this.symm
    obtain ⟨st, hst'⟩ := List.exists_mem_of_ne_nil _ hne'
    refine l1 st hst' (g1 _ ?_)
    rw [take_started, List.map_append, newItems_ids]
    exact List.mem_append_right _ (List.mem_map.2 ⟨st, hst', rfl⟩)
  · rw [← Contract.idsOf_ends t a] at hne
    obtain ⟨e, he⟩ := List.exists_mem_of_ne_nil _ hne
    refine (l3 e he).2 (g2 _ ?_)
    rw [take_ended]
    exact List.mem_append_left _ (List.mem_append_right _ he)

/-! ### One owner act per owner state -/

/-- The item `x` was the latest of its slot and is no longer. -/
def Passed (x : Id) (s : State) : Prop :=
  ∃ it, find s.started x = some it ∧ isLatest s.started it = false

theorem slotItems_append (l m : List Item) (k : Kind) (pl : Place) (sl : Option (Nat × Nat)) :
    slotItems (l ++ m) k pl sl = slotItems l k pl sl ++ slotItems m k pl sl := by
  simp [slotItems]

/-- The latest of a slot after a taken act: an item it started in that slot,
or the one there was. -/
theorem latest_append (l m : List Item) (k : Kind) (pl : Place) (sl : Option (Nat × Nat)) :
    (slotItems (l ++ m) k pl sl).getLast? =
      (slotItems m k pl sl).getLast?.or (slotItems l k pl sl).getLast? := by
  rw [slotItems_append, List.getLast?_append]

theorem mem_slotItems {l : List Item} {k : Kind} {pl : Place} {sl : Option (Nat × Nat)}
    {it : Item} : it ∈ slotItems l k pl sl ↔
      it ∈ l ∧ it.kind = k ∧ it.place = pl ∧ it.slot = sl := by
  simp [slotItems, List.mem_filter, and_assoc]

/-- An item that is not started by the new ones is the latest of a slot after
them only if it was before, and they started nothing in that slot. -/
theorem isLatest_append {l m : List Item} {it : Item} (hn : it.id ∉ m.map (·.id))
    (h : isLatest (l ++ m) it = true) :
    isLatest l it = true ∧ slotItems m it.kind it.place it.slot = [] := by
  unfold isLatest at *
  rw [latest_append] at h
  cases hm : (slotItems m it.kind it.place it.slot).getLast? with
  | none =>
    rw [hm] at h
    exact ⟨by simpa using h, List.getLast?_eq_none_iff.1 hm⟩
  | some y =>
    rw [hm] at h
    have hy : y.id = it.id := by simpa using h
    have hmem := (mem_slotItems.1 (List.mem_of_getLast? hm)).1
    exact absurd (List.mem_map.2 ⟨y, hmem, hy⟩) hn

theorem passed_step {t : Table} {base : BaseRecord} {x : Id} {s : State} (a : Act)
    (h : Passed x s) : Passed x (step t base s a).1 := by
  by_cases ht : judge t base s a = .taken
  · obtain ⟨it, hf, hl⟩ := h
    obtain ⟨l1, -, -, -, -⟩ := live_parts (judge_taken ht).1
    rw [step_taken ht]
    refine ⟨it, find_append hf, ?_⟩
    rw [take_started]
    have hn : it.id ∉ (newItems (t.idsOf a) (judgingPoint t s a) (actRoot a s.started (base.at (judgingPoint t s a).base).agents)).map (·.id) := by
      rw [newItems_ids]
      intro hm
      obtain ⟨st, hst, e⟩ := List.mem_map.1 hm
      exact l1 st hst (e ▸ List.mem_map.2 ⟨it, find_mem hf, rfl⟩)
    cases hc : isLatest (s.started ++ newItems (t.idsOf a) (judgingPoint t s a)
        (actRoot a s.started (base.at (judgingPoint t s a).base).agents)) it with
    | false => rfl
    | true => rw [(isLatest_append hn hc).1] at hl; cases hl
  · rw [step_refused ht]
    exact h

/-- An act that starts an owner state in place of `x`. -/
def ownerActOn (x : Id) (a : Act) : Bool :=
  a.starts.any (fun st => st.kind == .ownerState && st.replaces == some x)

theorem ownerActOn_spec {t : Table} {base : BaseRecord} {x : Id} {s : State} {a : Act}
    (hx : ownerActOn x (t.idsOf a) = true) (ht : judge t base s a = .taken) :
    ¬ Passed x s ∧ Passed x (step t base s a).1 := by
  obtain ⟨st, hst, hk⟩ := List.any_eq_true.1 hx
  simp only [Bool.and_eq_true, beq_iff_eq] at hk
  obtain ⟨hk, hr⟩ := hk
  obtain ⟨l1, -, -, -, l5⟩ := live_parts (judge_taken ht).1
  have hn := l5 st hst
  simp only [namesOk, hr] at hn
  cases hf : find s.started x with
  | none => simp [hf] at hn
  | some it =>
    simp only [hf, hk, Bool.and_eq_true, beq_iff_eq] at hn
    obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, -⟩, h5⟩ := hn
    have h5 : isLatest s.started it = true := by simpa using h5
    refine ⟨?_, ?_⟩
    · rintro ⟨it', hf', hl'⟩
      rw [hf] at hf'
      cases hf'
      rw [h5] at hl'
      cases hl'
    · rw [step_taken ht]
      refine ⟨it, find_append hf, ?_⟩
      rw [take_started]
      have hni : it.id ∉ (newItems (t.idsOf a) (judgingPoint t s a) (actRoot a s.started (base.at (judgingPoint t s a).base).agents)).map (·.id) := by
        rw [newItems_ids]
        intro hm
        obtain ⟨st', hst', e⟩ := List.mem_map.1 hm
        exact l1 st' hst' (e ▸ List.mem_map.2 ⟨it, find_mem hf, rfl⟩)
      cases hc : isLatest (s.started ++ newItems (t.idsOf a) (judgingPoint t s a)
        (actRoot a s.started (base.at (judgingPoint t s a).base).agents)) it with
      | false => rfl
      | true =>
        have he := (isLatest_append hni hc).2
        obtain ⟨y, hy, hyk, hyp, hys⟩ : ∃ y ∈ newItems (t.idsOf a) (judgingPoint t s a)
            (actRoot a s.started (base.at (judgingPoint t s a).base).agents),
            y.kind = st.kind ∧ y.place = (t.idsOf a).place ∧ y.slot = st.slot :=
          ⟨_, List.mem_map.2 ⟨st, hst, rfl⟩, rfl, rfl, rfl⟩
        have : y ∈ slotItems (newItems (t.idsOf a) (judgingPoint t s a)
            (actRoot a s.started (base.at (judgingPoint t s a).base).agents)) it.kind it.place it.slot :=
          mem_slotItems.2 ⟨hy, by rw [hyk, h1]; exact hk, by rw [hyp]; exact h2.symm,
            by rw [hys]; exact h3.symm⟩
        rw [he] at this
        cases this

/-- A taken entry of the record for an owner act on `x`. -/
def onX (x : Id) (j : Judged) : Bool := j.verdict == .taken && ownerActOn x j.act

theorem passed_lineStep {t : Table} {base : BaseRecord} {x : Id} {l : Line} (a : Act)
    (h : Passed x l.state) : Passed x (l.step t base a).state := by
  rw [lineStep_state]
  split
  · exact passed_step a h
  · exact h

/-- What one step adds to the record's owner acts on `x`: nothing, or this act,
after which `x` has passed. -/
theorem lineStep_onX {t : Table} {base : BaseRecord} {x : Id} (l : Line) (a : Act) :
    ((l.step t base a).record.filter (onX x) = l.record.filter (onX x)) ∨
      ((l.step t base a).record.filter (onX x) =
          l.record.filter (onX x) ++ [⟨t.idsOf a, .taken, judgingPoint t l.state a,
            actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents⟩] ∧
        ¬ Passed x l.state ∧ Passed x (l.step t base a).state) := by
  rw [lineStep_record]
  have hs := lineStep_state t base l a
  have ht := @answer_taken t base l a
  revert hs ht
  cases l.answer t base a with
  | judged v =>
    intro hs ht
    rw [List.filter_append]
    by_cases hv : onX x ⟨t.idsOf a, v, judgingPoint t l.state a,
        actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents⟩ = true
    · have hv' := hv
      simp only [onX, Bool.and_eq_true, beq_iff_eq] at hv'
      obtain ⟨rfl, hx⟩ := hv'
      have hj := ht rfl
      obtain ⟨h1, h2⟩ := ownerActOn_spec hx hj
      refine .inr ⟨by simp [hv], h1, ?_⟩
      rw [hs]
      simpa using h2
    · exact .inl (by simp [hv])
  | again v => intro _ _; exact .inl rfl
  | used => intro _ _; exact .inl rfl

/-- Law 17. -/
theorem oneOwnerActPerOwnerState : Machine.oneOwnerActPerOwnerState := by
  intro t base s h x
  show ((run t base s h).record.filter (onX x)).length ≤ 1
  have none_after : ∀ (h : List Act) (l : Line), Passed x l.state →
      (runL t base l h).record.filter (onX x) = l.record.filter (onX x) := by
    intro h
    induction h with
    | nil => intro l _; rfl
    | cons a h ih =>
      intro l hp
      rw [runL_cons, ih _ (passed_lineStep a hp)]
      rcases lineStep_onX (t := t) (base := base) (x := x) l a with e | ⟨-, hn, -⟩
      · exact e
      · exact absurd hp hn
  have main : ∀ (h : List Act) (l : Line), l.record.filter (onX x) = [] →
      ((runL t base l h).record.filter (onX x)).length ≤ 1 := by
    intro h
    induction h with
    | nil => intro l hl; simp [hl]
    | cons a h ih =>
      intro l hl
      rw [runL_cons]
      rcases lineStep_onX (t := t) (base := base) (x := x) l a with e | ⟨e, -, hp⟩
      · exact ih _ (by rw [e, hl])
      · rw [none_after h _ hp, e, hl]
        simp
  exact main h ⟨s, []⟩ rfl

end Machine.Proofs
