import Machine.Contract
import Machine.Reached

/-!
# The invariants of `Reached.lean`, on edition 4 (run 5, stage 1, change 2)

Copied from run 4's `Proofs/Ed3/Reached_Proofs.lean` (not changed) and mended
for edition 4's reached definition (D1): the machine begins as the empty
base, a line that says it is the base, and empty lanes, each saying its
number (D2); no reached state begins from a written deploy.

Proved here, of every reached state:

- `aLaneRunsUnderItsBaseRecord t`, for every table `t`;
- `everyItemHasItsShape t`, for every table whose kinds last as in
  `Table.v3` (so for `Table.v3` and `Table.v5`);
- `ownershipsSitOnTheFixedPath t`, for every table that places an ownership
  on the fixed path (so for `Table.v3` and `Table.v5`);
- new (run 5): `aReachedBaseSaysItIsTheBase`, `aReachedLaneSaysItsNumber`,
  `aReachedBaseIsNeverClosed`: a reached base line carries `.base` and its
  `openOf` and `openFor` are never `.closed`; a reached lane line carries
  `.lane n`, `n` its number in the store.

The tools: `reached_of_step` (a property of states that the two empty
states have and every step of a line keeps holds of every reached state) and
`whole_inv2` (the same, a property of the base and one of each lane `n`).
-/

namespace Machine.Proofs.Ed4.Reached

open Machine Machine.Contract

/-! ## The base's record only grows, and a point that exists reads the same -/

theorem BaseRecord.at_append {b c : BaseRecord} {n : Nat} (h : n < b.length) :
    (b ++ c).at n = b.at n := by
  unfold BaseRecord.at
  have h1 : min n ((b ++ c).length - 1) = n := by simp; omega
  have h2 : min n (b.length - 1) = n := by omega
  rw [h1, h2]
  simp only [List.getD_eq_getElem?_getD, List.getElem?_append_left h]

private theorem ite_append_ex {α : Type} (c : Prop) [Decidable c] (b u : List α) :
    ∃ d, (if c then b ++ u else b) = b ++ d := by
  by_cases h : c
  · exact ⟨u, if_pos h⟩
  · exact ⟨[], by rw [if_neg h, List.append_nil]⟩

theorem baseStep_record (t : Table) (x : Line × BaseRecord) (a : Act) :
    ∃ c, (baseStep t x a).2 = x.2 ++ c := by
  unfold baseStep
  exact ite_append_ex _ _ _

theorem baseStep_line (t : Table) (x : Line × BaseRecord) (a : Act) :
    ∃ a', (baseStep t x a).1 = x.1.step t x.2 a' := ⟨_, rfl⟩

theorem run_append_one (t : Table) (b : BaseRecord) (s : State) (h : List Act) (a : Act) :
    run t b s (h ++ [a]) = (run t b s h).step t b a := by
  simp [run, List.foldl_append]

/-! ## Lanes -/

theorem Store.line_step (t : Table) (b : BaseRecord) (st : Store) (m : Nat) (a : Act) (n : Nat) :
    (Store.step t b st (m, a)).line n =
      if n = m then (st.line n).map (fun l => l.step t b a) else st.line n := by
  induction st with
  | nil => simp [Store.step, Store.line]
  | cons e rest ih =>
    obtain ⟨k, l⟩ := e
    simp only [Store.step, Store.line, List.map_cons, List.find?_cons] at ih ⊢
    cases hkm : (k == m) <;> cases hkn : (k == n) <;> (try simp [hkm, hkn] at ih ⊢) <;>
      (try simp_all)

/-- (D2) A lane of the empty machine is its empty line, saying its number. -/
theorem empty_line {t : Table} {ns : List Nat} {n : Nat} {l : Line}
    (h : (Whole.empty t ns).lanes.line n = some l) : l = ⟨{ line := .lane n }, []⟩ := by
  unfold Store.line at h
  cases hf : List.find? (fun e => e.1 == n) (Whole.empty t ns).lanes with
  | none => rw [hf] at h; cases h
  | some e =>
    rw [hf] at h
    have hl : e.2 = l := Option.some.inj h
    have he := List.find?_some hf
    have hm := List.mem_of_find?_eq_some hf
    simp only [Whole.empty, List.mem_map] at hm
    obtain ⟨m, -, rfl⟩ := hm
    simp only [beq_iff_eq] at he
    subst he
    exact hl.symm

/-- A step of a line keeps the line it says it is (D2). -/
theorem step_line (t : Table) (b : BaseRecord) (l : Line) (a : Act) :
    (l.step t b a).state.line = l.state.line := by
  rcases Line.step_state t b l a with he | ⟨-, he⟩
  · rw [he]
  · rw [he]; rfl

/-! ## The tools: an invariant of every line -/

/-- A property of the base's state and one of each lane's, each kept by every
step of a line under any base record, hold along any history. -/
theorem whole_inv2 {t : Table} {Pb : State → Prop} {Pl : Nat → State → Prop}
    (hb : ∀ (b : BaseRecord) (l : Line) (a : Act), Pb l.state → Pb (l.step t b a).state)
    (hl : ∀ n (b : BaseRecord) (l : Line) (a : Act), Pl n l.state → Pl n (l.step t b a).state) :
    ∀ (h : List Arrival) (w : Whole), Pb w.base.1.state →
      (∀ n l, w.lanes.line n = some l → Pl n l.state) →
      Pb (Whole.run t w h).base.1.state ∧
        ∀ n l, (Whole.run t w h).lanes.line n = some l → Pl n l.state := by
  intro h
  induction h with
  | nil => intro w h1 h2; exact ⟨h1, h2⟩
  | cons x rest ih =>
    intro w h1 h2
    apply ih (w.step t x)
    · cases x with
      | base a =>
        obtain ⟨a', ha'⟩ := baseStep_line t w.base a
        show Pb (baseStep t w.base a).1.state
        rw [ha']; exact hb _ _ _ h1
      | lane m a => exact h1
    · cases x with
      | base a => exact h2
      | lane m a =>
        intro n l hl'
        change (Store.step t w.base.2 w.lanes (m, a)).line n = some l at hl'
        rw [Store.line_step] at hl'
        split at hl'
        · cases hx : w.lanes.line n with
          | none => rw [hx] at hl'; cases hl'
          | some l₀ =>
            rw [hx] at hl'
            cases hl'
            exact hl _ _ _ _ (h2 n l₀ hx)
        · exact h2 n l hl'

/-- **The tool.** A property of states that the empty base and every empty
lane have, and that every step of a line keeps, holds of every reached
state. -/
theorem reached_of_step {t : Table} {P : State → Prop}
    (hb0 : P { line := .base }) (hl0 : ∀ n, P { line := .lane n })
    (hstep : ∀ (b : BaseRecord) (l : Line) (a : Act), P l.state → P (l.step t b a).state) :
    ∀ s, Reached t s → P s := by
  rintro s ⟨b, l, hl, rfl⟩
  have key := fun ns h => whole_inv2 (Pb := P) (Pl := fun _ => P) hstep (fun _ => hstep) h
    (Whole.empty t ns) hb0 (fun n l hl => by rw [empty_line hl]; exact hl0 n)
  rcases hl with ⟨w, ⟨ns, h, -, rfl⟩, hw⟩ | ⟨w, n, ⟨ns, h, -, rfl⟩, -, hw⟩
  · have := (key ns h).1
    rw [hw] at this; exact this
  · exact (key ns h).2 n l hw

/-! ## (D2) A reached line says which it is -/

theorem lines_say (t : Table) (ns : List Nat) (h : List Arrival) :
    (Whole.run t (Whole.empty t ns) h).base.1.state.line = .base ∧
      ∀ n l, (Whole.run t (Whole.empty t ns) h).lanes.line n = some l →
        l.state.line = .lane n :=
  whole_inv2 (Pb := fun s => s.line = .base) (Pl := fun n s => s.line = .lane n)
    (fun b l a h => by rw [step_line]; exact h) (fun _ b l a h => by rw [step_line]; exact h)
    h _ rfl (fun n l hl => by rw [empty_line hl])

/-- **New (run 5).** A reached base line says it is the base. -/
theorem aReachedBaseSaysItIsTheBase {t : Table} {b : BaseRecord} {l : Line}
    (h : ReachedBase t b l) : l.state.line = .base := by
  obtain ⟨w, ⟨ns, hs, -, rfl⟩, hw⟩ := h
  have := (lines_say t ns hs).1
  rw [hw] at this; exact this

/-- **New (run 5).** A reached lane line carries `.lane n`, `n` its number in
the store of the whole that reaches it. -/
theorem aReachedLaneSaysItsNumber {t : Table} {w : Whole} {n : Nat} {l : Line}
    (hw : ReachedWhole t w) (hl : w.lanes.line n = some l) : l.state.line = .lane n := by
  obtain ⟨ns, hs, -, rfl⟩ := hw
  exact (lines_say t ns hs).2 n l hl

/-- **New (run 5).** A reached lane line is a lane's: it says `.lane n` for
some `n`. -/
theorem aReachedLaneIsALane {t : Table} {b : BaseRecord} {l : Line}
    (h : ReachedLane t b l) : ∃ n, l.state.line = .lane n := by
  obtain ⟨w, n, hw, -, hl⟩ := h
  exact ⟨n, aReachedLaneSaysItsNumber hw hl⟩

/-- **New (run 5).** A reached base line is never closed: `openOf` reads it
as the base, and `openFor` as the base or as unmade. -/
theorem aReachedBaseIsNeverClosed {t : Table} {b : BaseRecord} {l : Line}
    (h : ReachedBase t b l) : openOf l.state = .base ∧ openFor t l.state ≠ .closed := by
  have hl := aReachedBaseSaysItIsTheBase h
  have ho : openOf l.state = .base := by unfold openOf; rw [hl]
  refine ⟨ho, ?_⟩
  unfold openFor; rw [ho]; split <;> simp

/-! ## Laws 3 and 5: a lane runs under its base's newest record -/

theorem lane_inv {t : Table} :
    ∀ (h : List Arrival) (w : Whole), Whole.pointsExist t w h = true →
      (∀ n l, w.lanes.line n = some l →
        ∃ hs : List Act, ∀ c, l = run t (w.base.2 ++ c) { line := .lane n } hs) →
      ∀ n l, (Whole.run t w h).lanes.line n = some l →
        ∃ hs : List Act, ∀ c, l = run t ((Whole.run t w h).base.2 ++ c) { line := .lane n } hs := by
  intro h
  induction h with
  | nil => intro w _ h2; exact h2
  | cons x rest ih =>
    intro w hp h2
    simp only [Whole.pointsExist, Bool.and_eq_true] at hp
    apply ih (w.step t x) hp.2
    cases x with
    | base a =>
      intro n l hl
      obtain ⟨hs, hhs⟩ := h2 n l hl
      obtain ⟨c₀, hc₀⟩ := baseStep_record t w.base a
      refine ⟨hs, fun c => ?_⟩
      show l = run t ((baseStep t w.base a).2 ++ c) { line := .lane n } hs
      rw [hc₀, List.append_assoc]
      exact hhs _
    | lane m a =>
      intro n l hl
      change (Store.step t w.base.2 w.lanes (m, a)).line n = some l at hl
      rw [Store.line_step] at hl
      split at hl
      · rename_i hnm
        subst hnm
        cases hx : w.lanes.line n with
        | none => rw [hx] at hl; cases hl
        | some l₀ =>
          rw [hx] at hl
          cases hl
          obtain ⟨hs, hhs⟩ := h2 n l₀ hx
          have hpt : (judgingPoint t l₀.state a).base < w.base.2.length := by
            have := hp.1
            simp only [hx, Option.all_some, decide_eq_true_eq] at this
            exact this
          refine ⟨hs ++ [a], fun c => ?_⟩
          show l₀.step t w.base.2 a = run t (w.base.2 ++ c) { line := .lane n } (hs ++ [a])
          rw [run_append_one, ← hhs c]
          apply Line.step_congr_base
          intro k hk
          exact (BaseRecord.at_append (Nat.lt_of_le_of_lt hk hpt)).symm
      · exact h2 n l hl

theorem aLaneRunsUnderItsBaseRecord_holds (t : Table) : aLaneRunsUnderItsBaseRecord t := by
  rintro b l ⟨w, n, ⟨ns, h, hp, rfl⟩, rfl, hl⟩
  obtain ⟨hs, hhs⟩ := lane_inv h (Whole.empty t ns) hp
    (fun n l hl => ⟨[], fun _ => by rw [empty_line hl]; rfl⟩) n l hl
  exact ⟨n, hs, by simpa using hhs []⟩

/-! ## §7, §11, law 25: every item has its shape -/

theorem shaped_step {t : Table} (hl : ∀ k, (t.entry k).lasts = (Table.v3.entry k).lasts)
    (b : BaseRecord) (l : Line) (a : Act) (h : ∀ it ∈ l.state.started, it.shaped = true) :
    ∀ it ∈ (l.step t b a).state.started, it.shaped = true := by
  rcases Line.step_state t b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit
    rcases mem_take_started hit with hit | ⟨st, hst, hts, -, -, -⟩
    · exact h it hit
    · have hs := startBacked_shapeOk (Backed_starts (judge_taken_backed hj) st hst)
      subst hts
      unfold Item.shaped
      rw [← hl]
      exact hs

theorem everyItemHasItsShape_of {t : Table}
    (hl : ∀ k, (t.entry k).lasts = (Table.v3.entry k).lasts) : everyItemHasItsShape t :=
  reached_of_step (P := fun s => ∀ it ∈ s.started, it.shaped = true)
    (fun it hit => by cases hit) (fun _ it hit => by cases hit)
    (shaped_step hl)

theorem everyItemHasItsShape_v3 : everyItemHasItsShape Table.v3 :=
  everyItemHasItsShape_of (fun _ => rfl)

theorem everyItemHasItsShape_v5 : everyItemHasItsShape Table.v5 :=
  everyItemHasItsShape_of (fun _ => rfl)

/-! ## Laws 17 and 34: every ownership sits on the fixed path -/

theorem placed_ownership {t : Table} (hs : (t.entry .ownership).sits = .fixed) {a : Act}
    {started : List Item} (h : placed t a started = true) {st : Start} (hst : st ∈ a.starts)
    (hk : st.kind = .ownership) : a.place = .fixed := by
  simp only [placed, Bool.and_eq_true, List.all_eq_true] at h
  have := h.1 st hst
  rw [hk, hs] at this
  cases hp : a.place <;> simp_all [Sits.admits]

theorem ownership_step {t : Table} (hs : (t.entry .ownership).sits = .fixed)
    (b : BaseRecord) (l : Line) (a : Act)
    (h : ∀ it ∈ l.state.started, it.kind = .ownership → it.place = .fixed) :
    ∀ it ∈ (l.step t b a).state.started, it.kind = .ownership → it.place = .fixed := by
  rcases Line.step_state t b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk
    rcases mem_take_started hit with hit | ⟨st, hst, hts, hpl, -, -⟩
    · exact h it hit hk
    · rw [hpl]
      have hpd := Backed_placed (judge_taken_backed hj)
      subst hts
      exact placed_ownership hs hpd hst hk

theorem ownershipsSitOnTheFixedPath_of {t : Table} (hs : (t.entry .ownership).sits = .fixed) :
    ownershipsSitOnTheFixedPath t :=
  reached_of_step (P := fun s => ∀ it ∈ s.started, it.kind = .ownership → it.place = .fixed)
    (fun it hit => by cases hit) (fun _ it hit => by cases hit)
    (ownership_step hs)

theorem ownershipsSitOnTheFixedPath_v3 : ownershipsSitOnTheFixedPath Table.v3 :=
  ownershipsSitOnTheFixedPath_of rfl

theorem ownershipsSitOnTheFixedPath_v5 : ownershipsSitOnTheFixedPath Table.v5 :=
  ownershipsSitOnTheFixedPath_of rfl

end Machine.Proofs.Ed4.Reached
