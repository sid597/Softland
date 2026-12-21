import Lanes.Model

/-!
# Theorem 1: the flat case is today's machine

A lane with no parents, judging an act of today's kinds (or its own making
act with no parents), under the parents-epoch its stage 1 read:

- `flat_step`: one step of the new judge is today's `Line.step`, given the base
  record made of the record's policy reading and of this lane's earlier
  readings (`LLine.baseFor`). Every law proved of `judge`, `Line.answer` or
  `Line.step` for all base records holds of it.
- `flat_baseFor_at`: that base record holds, at every point the step can read,
  the root policy this lane knows there, with only whose agent an agent is
  changed: by its id (rule 9, decided 21 December), where today reads the
  base's record (law 60).
- `step_congr`: today's step reads the base record at two points only, its
  judging point and the act's own point.
- `flat_run`: a log of such records gives today's `run` under one base record
  `B`, wherever `B` holds at those two points of each step what the new judge
  reads there. So the law proofs that run over a history under one base carry
  over too, under that one hypothesis.

No `sorry` here.
-/

namespace Lanes

open Machine

/-- The flat case: no parents now and none at making, an act of today's kinds
or a making act with no parents, and the parents-epoch stage 1 read is the
lane's. A lane that has left every parent it was made under is not flat: the
right it was made on is no longer read, and the base's is not read in its
place (`LLine.policyFor`). -/
def Flat (ll : LLine) (r : LRecord) : Prop :=
  ll.facts.parents = [] ∧ ll.facts.madeOn = [] ∧ (r.op = .none ∨ r.op = .make []) ∧
    r.reading.epoch = ll.facts.epoch

theorem walk_nil (anc : List AncReading) (fuel : Nat) (c : LaneId) : walk anc fuel c [] = some [] := by
  cases fuel <;> rfl

theorem parentsFor_flat {ll : LLine} {r : LRecord} (h : Flat ll r) : ll.parentsFor r = [] := by
  obtain ⟨hp, _, hop | hop, _⟩ := h <;> simp [LLine.parentsFor, hop, hp]

theorem madeOnFor_flat {ll : LLine} {r : LRecord} (h : Flat ll r) : ll.madeOnFor r = [] := by
  obtain ⟨_, hm, hop | hop, _⟩ := h <;> simp [LLine.madeOnFor, hop, hm]

theorem inForce_flat {ll : LLine} {r : LRecord} (h : Flat ll r) : ll.inForce r = some [] := by
  have hp := parentsFor_flat h
  obtain ⟨_, _, hop | hop, _⟩ := h <;>
    simp only [LLine.inForce, hop, hp, walk_nil] <;> simp_all [LLine.parentsFor]

theorem grantsFor_flat {ll : LLine} {r : LRecord} (h : Flat ll r) : ll.grantsFor r = [] := by
  unfold LLine.grantsFor
  rw [inForce_flat h]
  cases r.coreAct.place <;> simp

theorem judgingState_flat {ll : LLine} {r : LRecord} (h : Flat ll r) :
    ll.judgingState r = ll.line.state := by
  unfold LLine.judgingState inject
  rw [grantsFor_flat h]
  simp

theorem treeRefusal_flat {ll : LLine} {r : LRecord} (h : Flat ll r) : ll.treeRefusal r = none := by
  have hi := inForce_flat h
  have hg := grantsFor_flat h
  obtain ⟨_, _, hop | hop, _⟩ := h <;>
    simp [LLine.treeRefusal, hop, hi, hg, TreeOp.onFixedPath]

theorem judgeL_flat (t : Table) {ll : LLine} {r : LRecord} (h : Flat ll r) :
    ll.judgeL t r = .core (.judged (judge t (ll.baseFor r) ll.line.state r.coreAct)) := by
  have he := h.2.2.2
  simp [LLine.judgeL, he, treeRefusal_flat h, judgingState_flat h]

/-- `answerWith` is today's `Line.answer` when what it says to a new id is
today's judge. -/
theorem answerWith_core (t : Table) (base : BaseRecord) (l : Line) (a : Act) :
    answerWith t l a (.core (.judged (judge t base l.state a))) = .core (l.answer t base a) := by
  unfold answerWith Line.answer
  by_cases h1 : t.idsOnce = true
  · by_cases h2 : a.idOk = true
    · simp only [h1, h2, Bool.not_true, Bool.false_eq_true, ite_false]
      cases l.held a.id <;> simp only [apply_ite LAnswer.core] <;> rfl
    · simp [h1, h2]
  · simp [h1]

theorem answer_flat (t : Table) {ll : LLine} {r : LRecord} (h : Flat ll r) :
    ll.answer t r = .core (ll.line.answer t (ll.baseFor r) r.coreAct) := by
  unfold LLine.answer
  rw [judgeL_flat t h, answerWith_core]

/-- **Theorem 1, one step.** In the flat case the new judge's step is today's
step, given the base record `LLine.baseFor` makes. -/
theorem flat_step (t : Table) (ll : LLine) (r : LRecord) (h : Flat ll r) :
    (ll.step t r).line = Line.step t (ll.baseFor r) ll.line r.coreAct := by
  simp only [LLine.step, Line.step, answer_flat t h, judgingState_flat h]
  cases ll.line.answer t (ll.baseFor r) r.coreAct <;> rfl

/-! ## Today's step reads the base record at two points -/

theorem stamp_idsOf (t : Table) (a : Act) : (t.idsOf a).stamp = a.stamp := by
  unfold Table.idsOf; split <;> rfl

theorem judgingPoint_idsOf (t : Table) (s : State) (a : Act) :
    judgingPoint t s (t.idsOf a) = judgingPoint t s a := by
  unfold Table.idsOf; split <;> rfl

theorem judge_congr (t : Table) (B₁ B₂ : BaseRecord) (s : State) (a : Act)
    (h₁ : B₁.at (judgingPoint t s a).base = B₂.at (judgingPoint t s a).base)
    (h₂ : B₁.at a.stamp.base = B₂.at a.stamp.base) :
    judge t B₁ s a = judge t B₂ s a := by
  by_cases hs : t.signInAtJudging = true <;>
    simp only [judge, judgingPoint_idsOf, stamp_idsOf, hs, ite_true, ite_false,
      Bool.false_eq_true, h₁, h₂]

theorem answer_congr (t : Table) (B₁ B₂ : BaseRecord) (l : Line) (a : Act)
    (h₁ : B₁.at (judgingPoint t l.state a).base = B₂.at (judgingPoint t l.state a).base)
    (h₂ : B₁.at a.stamp.base = B₂.at a.stamp.base) :
    l.answer t B₁ a = l.answer t B₂ a := by
  simp only [Line.answer, judge_congr t B₁ B₂ l.state a h₁ h₂]

/-- Today's step reads the base record only at the act's judging point and at
its own point. -/
theorem step_congr (t : Table) (B₁ B₂ : BaseRecord) (l : Line) (a : Act)
    (h₁ : B₁.at (judgingPoint t l.state a).base = B₂.at (judgingPoint t l.state a).base)
    (h₂ : B₁.at a.stamp.base = B₂.at a.stamp.base) :
    Line.step t B₁ l a = Line.step t B₂ l a := by
  simp only [Line.step, answer_congr t B₁ B₂ l a h₁ h₂, h₁]

/-! ## What the base record holds -/

theorem flat_policyFor {ll : LLine} {r : LRecord} (h : Flat ll r) (pol : Policy) :
    ll.policyFor r pol = { pol with agents := hashAgents r.coreAct } := by
  simp [LLine.policyFor, inForce_flat h, madeOnFor_flat h, capMin]

theorem baseFor_at (ll : LLine) (r : LRecord) (n : Nat) (hn : n ≤ ll.topPoint r) :
    (ll.baseFor r).at n = ll.policyFor r (ll.polAt r n) := by
  have hlt : n < ll.topPoint r + 1 := Nat.lt_succ_of_le hn
  simp [LLine.baseFor, BaseRecord.at, Nat.min_eq_left hn, List.getD_eq_getElem?_getD, hlt]

theorem judgingPoint_le_top (t : Table) (ll : LLine) (r : LRecord) :
    (judgingPoint t (ll.judgingState r) r.coreAct).base ≤ ll.topPoint r := by
  unfold judgingPoint LLine.topPoint
  split
  · exact Nat.le_max_left _ _
  · simp [Stamp.later, LLine.judgingState, inject, reachedOf, LRecord.coreAct]

/-- **Theorem 1, what is read.** In the flat case the base record holds, at the
record's own point, the policy it read, and at the judging point, the policy
this lane knows there; each with whose agent an agent is by its id. -/
theorem flat_baseFor_at {ll : LLine} {r : LRecord} (h : Flat ll r) (t : Table) :
    (ll.baseFor r).at r.reading.policy.pos =
      { r.reading.policy.values with agents := hashAgents r.coreAct } ∧
    (ll.baseFor r).at (judgingPoint t ll.line.state r.coreAct).base =
      { ll.polAt r (judgingPoint t ll.line.state r.coreAct).base with
        agents := hashAgents r.coreAct } := by
  constructor
  · rw [baseFor_at ll r _ (Nat.le_max_left _ _), flat_policyFor h]
    simp [LLine.polAt]
  · have hle := judgingPoint_le_top t ll r
    rw [judgingState_flat h] at hle
    rw [baseFor_at ll r _ hle, flat_policyFor h]

/-! ## A log -/

theorem flat_step_facts (t : Table) {ll : LLine} {r : LRecord} (h : Flat ll r) :
    (ll.step t r).facts.parents = [] ∧ (ll.step t r).facts.madeOn = [] ∧
      (ll.step t r).facts.epoch = ll.facts.epoch := by
  have hp := h.1
  have hm := h.2.1
  have hop := h.2.2.1
  unfold LLine.step
  split
  · split
    · rcases hop with hop | hop
      · simp [LLine.applyOp, hop, hp, hm]
      · simp only [LLine.applyOp, hop]
        split <;> simp [hp, hm]
    · simp [hp, hm]
  · simp [hp, hm]

/-- Every record of a log is of the flat case, from a lane with no parents now
or at making. -/
def FlatLog (ll : LLine) (rs : List LRecord) : Prop :=
  ll.facts.parents = [] ∧ ll.facts.madeOn = [] ∧
    ∀ r ∈ rs, (r.op = .none ∨ r.op = .make []) ∧ r.reading.epoch = ll.facts.epoch

/-- At each step of a log, the base record the new judge makes agrees with `B`
at the two points today's step reads. -/
def AgreesAlong (t : Table) (B : BaseRecord) : LLine → List LRecord → Prop
  | _, [] => True
  | ll, r :: rs =>
    (ll.baseFor r).at (judgingPoint t ll.line.state r.coreAct).base =
      B.at (judgingPoint t ll.line.state r.coreAct).base ∧
    (ll.baseFor r).at r.reading.policy.pos = B.at r.reading.policy.pos ∧
    AgreesAlong t B (ll.step t r) rs

/-- **Theorem 1, a log.** A flat log gives today's line under one base record
`B`, wherever `B` holds at each step's two points what the new judge reads
there. -/
theorem flat_run (t : Table) (B : BaseRecord) :
    ∀ (rs : List LRecord) (ll : LLine), FlatLog ll rs → AgreesAlong t B ll rs →
      (ll.run t rs).line = (rs.map LRecord.coreAct).foldl (Line.step t B) ll.line
  | [], _, _, _ => rfl
  | r :: rs, ll, hflat, hagree => by
    have hr : Flat ll r := ⟨hflat.1, hflat.2.1, (hflat.2.2 r (List.Mem.head _)).1,
      (hflat.2.2 r (List.Mem.head _)).2⟩
    obtain ⟨hpar, hmade, hep⟩ := flat_step_facts t hr
    have hflat' : FlatLog (ll.step t r) rs :=
      ⟨hpar, hmade, fun r' hr' => by
        rw [hep]; exact hflat.2.2 r' (List.Mem.tail _ hr')⟩
    have ih := flat_run t B rs (ll.step t r) hflat' hagree.2.2
    simp only [LLine.run, List.foldl, List.map] at ih ⊢
    rw [ih, flat_step t ll r hr, step_congr t (ll.baseFor r) B ll.line r.coreAct hagree.1 hagree.2.1]

/-- **Theorem 1, from an empty lane.** -/
theorem flat_run_empty (t : Table) (B : BaseRecord) (L : LaneId) (rs : List LRecord)
    (hflat : FlatLog (LLine.empty L) rs) (hagree : AgreesAlong t B (LLine.empty L) rs) :
    ((LLine.empty L).run t rs).line = run t B { line := .lane L } (rs.map LRecord.coreAct) :=
  flat_run t B rs (LLine.empty L) hflat hagree

end Lanes
