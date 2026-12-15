import Machine.Laws.A_Record

/-!
# Section A (the record, laws 1 to 4): proofs, second file

Proved here: `aSecondRunGivesTheSameTables`. Both orders of arrivals give the
whole run its normal form: the base's acts folded in their order, and each
lane's acts folded in their order against the base's final record. A lane
that finds its base point sees, in the base's record as it stands, the same
policy that the final record holds at that point, because the base's record
only grows by appending.
-/

namespace Machine.Proofs.Laws.AR2
open Machine

theorem at_ext {b c : BaseRecord} {m n : Nat} (hm : m ≤ n) (hn : n < b.length) :
    (b ++ c).at m = b.at m := by
  unfold BaseRecord.at
  have e1 : min m (b.length - 1) = m := by omega
  have e2 : min m ((b ++ c).length - 1) = m := by simp; omega
  rw [e1, e2]
  have : m < b.length := by omega
  simp [List.getD_eq_getElem?_getD, List.getElem?_append_left this]

theorem stamp_le (t : Table) (s : State) (a : Act) : a.stamp.base ≤ (judgingPoint t s a).base := by
  unfold judgingPoint
  split
  · exact Nat.le_refl _
  · exact Nat.le_max_left _ _

theorem judge_ext {t : Table} {b c : BaseRecord} {s : State} {a : Act}
    (hp : (judgingPoint t s a).base < b.length) :
    judge t b s a = judge t (b ++ c) s a := by
  have h1 : (b ++ c).at (judgingPoint t s a).base = b.at (judgingPoint t s a).base :=
    at_ext (Nat.le_refl _) hp
  have h2 : (b ++ c).at (if t.signInAtJudging then (judgingPoint t s a).base else a.stamp.base) =
      b.at (if t.signInAtJudging then (judgingPoint t s a).base else a.stamp.base) := by
    split
    · exact at_ext (Nat.le_refl _) hp
    · exact at_ext (stamp_le t s a) hp
  simp only [judge, h1, h2]

theorem step_ext {t : Table} {b c : BaseRecord} {l : Line} {a : Act}
    (hp : (judgingPoint t l.state a).base < b.length) :
    l.step t b a = l.step t (b ++ c) a := by
  have h1 : (b ++ c).at (judgingPoint t l.state a).base = b.at (judgingPoint t l.state a).base :=
    at_ext (Nat.le_refl _) hp
  simp only [Line.step, Line.answer, judge_ext (c := c) hp, h1]

theorem ite_prefix {α : Type} (c : Bool) (b e : List α) :
    ∃ d, (if c = true then b ++ e else b) = b ++ d := by
  cases c <;> simp

theorem baseStep_prefix (t : Table) (x : Line × BaseRecord) (a : Act) :
    ∃ c, (baseStep t x a).2 = x.2 ++ c := by
  unfold baseStep
  dsimp only
  exact ite_prefix _ _ _

theorem foldl_baseStep_prefix (t : Table) :
    ∀ (h : List Act) (x : Line × BaseRecord), ∃ c, (h.foldl (baseStep t) x).2 = x.2 ++ c
  | [], x => ⟨[], by simp⟩
  | a :: h, x => by
    obtain ⟨c1, e1⟩ := baseStep_prefix t x a
    obtain ⟨c2, e2⟩ := foldl_baseStep_prefix t h (baseStep t x a)
    exact ⟨c1 ++ c2, by rw [List.foldl_cons, e2, e1, List.append_assoc]⟩

/-- The lanes of a store, each folded over its own acts against one base record. -/
def laneFinal (t : Table) (B : BaseRecord) (st : Store) (acts : Nat → List Act) : Store :=
  st.map (fun e => (e.1, (acts e.1).foldl (Line.step t B) e.2))

theorem nodup_fst : ∀ (l : Store), (l.map (·.1)).Nodup → ∀ e ∈ l, ∀ e' ∈ l, e.1 = e'.1 → e = e'
  | [], _, e, he, _, _, _ => by cases he
  | x :: l, hn, e, he, e', he', h => by
    rw [List.map_cons, List.nodup_cons] at hn
    have hx : x.1 ∉ l.map (·.1) := hn.1
    rcases List.mem_cons.1 he with h1 | h1 <;> rcases List.mem_cons.1 he' with h2 | h2
    · rw [h1, h2]
    · exfalso; apply hx; rw [← h1, h]; exact List.mem_map.2 ⟨e', h2, rfl⟩
    · exfalso; apply hx; rw [← h2, ← h]; exact List.mem_map.2 ⟨e, h1, rfl⟩
    · exact nodup_fst l hn.2 e h1 e' h2 h

theorem step_nodup (t : Table) (b : BaseRecord) (st : Store) (x : Nat × Act) :
    (Store.step t b st x).map (·.1) = st.map (·.1) := by
  unfold Store.step
  rw [List.map_map]
  congr 1
  funext e
  simp only [Function.comp]
  split <;> rfl

theorem lane_ok {t : Table} {w : Whole} {n : Nat} {a : Act}
    (hn : (w.lanes.map (·.1)).Nodup)
    (h : (w.lanes.line n).all (fun l => decide ((judgingPoint t l.state a).base < w.base.2.length)) = true)
    {e : Nat × Line} (he : e ∈ w.lanes) (hen : e.1 = n) :
    (judgingPoint t e.2.state a).base < w.base.2.length := by
  unfold Store.line at h
  cases hf : w.lanes.find? (fun e => e.1 == n) with
  | none =>
    exact absurd (by simp [hen]) ((List.find?_eq_none.1 hf) e he)
  | some e0 =>
    have h0 := List.find?_some hf
    have hm := List.mem_of_find?_eq_some hf
    have : e = e0 := nodup_fst _ hn e he e0 hm (by simp at h0; rw [hen, h0])
    subst this
    rw [hf] at h
    simpa using h

theorem laneFinal_step {t : Table} {b B : BaseRecord} {st : Store} {n : Nat} {a : Act}
    {acts acts' : Nat → List Act}
    (hacts : ∀ m, acts' m = if n == m then a :: acts m else acts m)
    (hext : ∀ e ∈ st, e.1 = n → e.2.step t b a = e.2.step t B a) :
    laneFinal t B (Store.step t b st (n, a)) acts = laneFinal t B st acts' := by
  unfold laneFinal Store.step
  rw [List.map_map]
  apply List.map_congr_left
  intro e he
  simp only [Function.comp, hacts]
  by_cases hm : e.1 = n
  · have hb : (e.1 == n) = true := by simp [hm]
    have hb' : (n == e.1) = true := by simp [hm]
    simp only [hb, hb', if_true, List.foldl_cons]
    rw [hext e he hm]
  · have hb : (e.1 == n) = false := by simpa using hm
    have hb' : (n == e.1) = false := by
      cases h : (n == e.1)
      · rfl
      · exact absurd (beq_iff_eq.1 h).symm hm
    simp [hb, hb']

theorem normal (t : Table) : ∀ (h : List Arrival) (w : Whole), (w.lanes.map (·.1)).Nodup →
    w.pointsExist t h = true →
    w.run t h = ⟨(h.filterMap Arrival.baseAct?).foldl (baseStep t) w.base,
      laneFinal t ((h.filterMap Arrival.baseAct?).foldl (baseStep t) w.base).2 w.lanes
        (fun n => h.filterMap (Arrival.laneAct? n))⟩
  | [], w, _, _ => by
    cases w with
    | mk b l =>
      simp [Whole.run, laneFinal]
  | x :: rest, w, nd, hpe => by
    cases x with
    | base a =>
      simp only [Whole.pointsExist, Bool.true_and] at hpe
      have ih := normal t rest (w.step t (.base a)) nd hpe
      show Whole.run t (w.step t (.base a)) rest = _
      rw [ih]
      simp [Whole.step, Arrival.baseAct?, Arrival.laneAct?, List.filterMap_cons]
    | lane n a =>
      simp only [Whole.pointsExist, Bool.and_eq_true] at hpe
      obtain ⟨hc, hrest⟩ := hpe
      have nd' : ((w.step t (.lane n a)).lanes.map (·.1)).Nodup := by
        show ((Store.step t w.base.2 w.lanes (n, a)).map (·.1)).Nodup
        rw [step_nodup]; exact nd
      have ih := normal t rest (w.step t (.lane n a)) nd' hrest
      show Whole.run t (w.step t (.lane n a)) rest = _
      rw [ih]
      have hb : ((Arrival.lane n a :: rest).filterMap Arrival.baseAct?) =
          rest.filterMap Arrival.baseAct? := by
        simp [List.filterMap_cons, Arrival.baseAct?]
      rw [hb]
      have hB : (w.step t (.lane n a)).base = w.base := rfl
      rw [hB]
      congr 1
      obtain ⟨c, hcc⟩ := foldl_baseStep_prefix t (rest.filterMap Arrival.baseAct?) w.base
      show laneFinal t _ (Store.step t w.base.2 w.lanes (n, a)) _ = _
      refine laneFinal_step (fun m => ?_) (fun e he hen => ?_)
      · by_cases hnm : n = m
        · simp [List.filterMap_cons, Arrival.laneAct?, hnm]
        · have : (n == m) = false := by simpa using hnm
          simp [List.filterMap_cons, Arrival.laneAct?, this]
      · rw [hcc]
        exact step_ext (lane_ok nd hc he hen)

end Machine.Proofs.Laws.AR2

namespace Machine.Proofs.Laws
open Machine Machine.Proofs.Laws.AR2

/-- Laws 3, 4, 5. -/
theorem aSecondRunGivesTheSameTables : Machine.Laws.aSecondRunGivesTheSameTables := by
  intro t w h₁ h₂ nd hb hl pe₁ pe₂
  rw [normal t h₁ w nd pe₁, normal t h₂ w nd pe₂, hb]
  have : (fun n => h₁.filterMap (Arrival.laneAct? n)) = (fun n => h₂.filterMap (Arrival.laneAct? n)) :=
    funext hl
  rw [this]

end Machine.Proofs.Laws
