import Lanes.Model

/-!
# Theorem 1: the flat case is today's machine

A lane with no parents, now or at making, whose stage 1 visited no ancestor,
judging an act of today's kinds (or its own making act with no parents),
under the parents-epoch its stage 1 read, with a whole stamp, and with no lend
between two agents of one person (rule 9's lend, which today's core refuses):

- `flat_step`: one step of the new judge is today's `Line.step`, given the base
  record made of the record's policy reading and of this lane's table
  (`LLine.baseFor`). Every law proved of `judge`, `Line.answer` or
  `Line.step` for all base records holds of it.
- `flat_baseFor_at`: that base record holds, at every point the step can read,
  the root policy this lane knows there, with only whose agent an agent is
  changed: by its id (rule 9, decided 21 December), where today reads the
  base's record (law 60).
- `step_congr`: today's step reads the base record at two points only, its
  judging point and the act's own point.
- `flat_run`: a log of such records gives today's steps, one after another,
  under one base record `B` in which each act reads whose agent an agent is by
  its id (`byHash`), wherever `B` holds at those two points of each
  step what the new judge reads there.

No `sorry` here.
-/

namespace Lanes

open Machine

/-- The flat case. A lane that has left every parent it was made under is not
flat: the right it was made on is no longer read, and the base's is not read
in its place (`LLine.policyFor`). -/
def Flat (ll : LLine) (r : LRecord) : Prop :=
  ll.facts.parents = [] ∧ ll.facts.madeOn = [] ∧ r.reading.ancestors = [] ∧
    ((r.op = .none ∧ r.startsLane = false) ∨ (r.op = .make [] ∧ r.startsLane = true)) ∧
    r.reading.epoch = ll.facts.epoch ∧ r.stamps.signedIn.whole = true ∧
    noAgentLend r.coreAct = true

theorem walk_nil (anc : List AncReading) (fuel : Nat) (c : LaneId) (live : Bool) :
    walk anc fuel c live [] = some [] := by
  cases fuel <;> rfl

theorem parentsFor_flat {ll : LLine} {r : LRecord} (h : Flat ll r) : ll.parentsFor r = [] := by
  obtain ⟨hp, _, _, ⟨hop, _⟩ | ⟨hop, _⟩, _⟩ := h <;> simp [LLine.parentsFor, hop, hp]

theorem madeOnFor_flat {ll : LLine} {r : LRecord} (h : Flat ll r) : ll.madeOnFor r = [] := by
  obtain ⟨_, hm, _, ⟨hop, _⟩ | ⟨hop, _⟩, _⟩ := h <;> simp [LLine.madeOnFor, hop, hm]

theorem inForce_flat {ll : LLine} {r : LRecord} (h : Flat ll r) : ll.inForce r = some [] := by
  have hp := parentsFor_flat h
  obtain ⟨_, _, _, ⟨hop, _⟩ | ⟨hop, _⟩, _⟩ := h <;>
    simp only [LLine.inForce, hop, hp, walk_nil, Option.map_some] <;> rfl

theorem injected_flat {ll : LLine} {r : LRecord} (h : Flat ll r) : ll.injected r = [] := by
  have hi := inForce_flat h
  obtain ⟨_, _, _, ⟨hop, _⟩ | ⟨hop, _⟩, _⟩ := h
  · unfold LLine.injected
    simp only [hop, hi]
    cases r.coreAct.place <;> simp
  · unfold LLine.injected
    simp only [hop]
    split <;> simp

theorem judgingState_flat {ll : LLine} {r : LRecord} (h : Flat ll r) :
    ll.judgingState r = ll.line.state := by
  unfold LLine.judgingState inject
  rw [injected_flat h]
  simp

theorem readIds_flat {ll : LLine} {r : LRecord} (h : Flat ll r) : r.readIds = [] := by
  simp [LRecord.readIds, h.2.2.1]

theorem treeRefusal_flat (t : Table) {ll : LLine} {r : LRecord} (h : Flat ll r) :
    ll.treeRefusal t r = none := by
  have hi := inForce_flat h
  have hids := readIds_flat h
  have ha := h.2.2.1
  have hw := h.2.2.2.2.2.1
  obtain ⟨_, _, _, ⟨hop, hs⟩ | ⟨hop, hs⟩, _⟩ := h
  · simp [LLine.treeRefusal, hop, hs, hi, hids, ha, hw, TreeOp.isMake, distinct]
  · simp [LLine.treeRefusal, hop, hs, hi, hids, ha, hw, TreeOp.isMake, distinct]

theorem sentAct_flat {r : LRecord} {ll : LLine} (h : Flat ll r) : r.sentAct = r.coreAct := by
  obtain ⟨_, _, _, ⟨hop, _⟩ | ⟨hop, _⟩, _⟩ := h <;> simp [LRecord.sentAct, opStarts, hop]

theorem judgeL_flat (t : Table) {ll : LLine} {r : LRecord} (h : Flat ll r) :
    ll.judgeL t r = judge t (ll.baseFor r) ll.line.state r.coreAct := by
  have hn := h.2.2.2.2.2.2
  have hop := h.2.2.2.1
  have htree : r.op.isTreeAct = false := by
    rcases hop with ⟨hop, _⟩ | ⟨hop, _⟩ <;> simp [hop, TreeOp.isTreeAct]
  simp only [LLine.judgeL, treeRefusal_flat t h, htree, judgingState_flat h, judge9_eq _ _ _ _ hn]
  rfl

/-- `answerWith` is today's `Line.answer` when the verdict on a new id is
today's judge. -/
theorem answerWith_core (t : Table) (base : BaseRecord) (l : Line) (a : Act) :
    answerWith t l a (judge t base l.state a) = l.answer t base a := rfl

theorem answer_flat (t : Table) {ll : LLine} {r : LRecord} (h : Flat ll r) :
    ll.answer t r = .core (ll.line.answer t (ll.baseFor r) r.coreAct) := by
  have he := h.2.2.2.2.1
  simp only [LLine.answer, he, ne_eq, not_true_eq_false, ite_false, sentAct_flat h, judgeL_flat t h,
    answerWith_core]

/-- **Theorem 1, one step.** In the flat case the new judge's step is today's
step, given the base record `LLine.baseFor` makes. -/
theorem flat_step (t : Table) (ll : LLine) (r : LRecord) (h : Flat ll r) :
    (ll.step t r).line = Line.step t (ll.baseFor r) ll.line r.coreAct := by
  simp only [LLine.step, Line.step, answer_flat t h, judgingState_flat h, sentAct_flat h]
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
this lane knows there (`polAt`: the reading its place has reached); each with
whose agent an agent is by its id. -/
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
  have hop := h.2.2.2.1
  unfold LLine.step
  split
  · split
    · rcases hop with ⟨hop, _⟩ | ⟨hop, _⟩
      · simp [LLine.applyOp, hop, hp, hm]
      · simp only [LLine.applyOp, hop]
        split <;> simp [hp, hm]
    · simp [hp, hm]
  · simp [hp, hm]

/-- Every record of a log is of the flat case, from a lane with no parents now
or at making. -/
def FlatLog (ll : LLine) (rs : List LRecord) : Prop :=
  ll.facts.parents = [] ∧ ll.facts.madeOn = [] ∧
    ∀ r ∈ rs, r.reading.ancestors = [] ∧
      ((r.op = .none ∧ r.startsLane = false) ∨ (r.op = .make [] ∧ r.startsLane = true)) ∧
      r.reading.epoch = ll.facts.epoch ∧ r.stamps.signedIn.whole = true ∧
      noAgentLend r.coreAct = true

/-- A base record in which an act reads whose agent an agent is by its id
(rule 9), and everything else as `B` holds it. -/
def byHash (B : BaseRecord) (a : Act) : BaseRecord :=
  B.map (fun p => { p with agents := hashAgents a })

/-- At each step of a log, the base record the new judge makes agrees with `B`,
read by the act's ids, at the two points today's step reads. -/
def AgreesAlong (t : Table) (B : BaseRecord) : LLine → List LRecord → Prop
  | _, [] => True
  | ll, r :: rs =>
    (ll.baseFor r).at (judgingPoint t ll.line.state r.coreAct).base =
      (byHash B r.coreAct).at (judgingPoint t ll.line.state r.coreAct).base ∧
    (ll.baseFor r).at r.reading.policy.pos = (byHash B r.coreAct).at r.reading.policy.pos ∧
    AgreesAlong t B (ll.step t r) rs

/-- **Theorem 1, a log.** A flat log gives today's steps, one after another,
under one base record `B` read by each act's ids, wherever `B` holds at each
step's two points what the new judge reads there. -/
theorem flat_run (t : Table) (B : BaseRecord) :
    ∀ (rs : List LRecord) (ll : LLine), FlatLog ll rs → AgreesAlong t B ll rs →
      (ll.run t rs).line = rs.foldl (fun l r => Line.step t (byHash B r.coreAct) l r.coreAct) ll.line
  | [], _, _, _ => rfl
  | r :: rs, ll, hflat, hagree => by
    have hr0 := hflat.2.2 r (List.Mem.head _)
    have hr : Flat ll r := ⟨hflat.1, hflat.2.1, hr0.1, hr0.2.1, hr0.2.2.1, hr0.2.2.2.1, hr0.2.2.2.2⟩
    obtain ⟨hpar, hmade, hep⟩ := flat_step_facts t hr
    have hflat' : FlatLog (ll.step t r) rs :=
      ⟨hpar, hmade, fun r' hr' => by
        have := hflat.2.2 r' (List.Mem.tail _ hr')
        rw [hep]; exact this⟩
    have ih := flat_run t B rs (ll.step t r) hflat' hagree.2.2
    simp only [LLine.run, List.foldl] at ih ⊢
    rw [ih, flat_step t ll r hr,
      step_congr t (ll.baseFor r) (byHash B r.coreAct) ll.line r.coreAct hagree.1 hagree.2.1]

/-- **Theorem 1, from an empty lane.** -/
theorem flat_run_empty (t : Table) (B : BaseRecord) (L : LaneId) (rs : List LRecord)
    (hflat : FlatLog (LLine.empty L) rs) (hagree : AgreesAlong t B (LLine.empty L) rs) :
    ((LLine.empty L).run t rs).line =
      rs.foldl (fun l r => Line.step t (byHash B r.coreAct) l r.coreAct) ⟨{ line := .lane L }, []⟩ :=
  flat_run t B rs (LLine.empty L) hflat hagree

theorem foldl_ext_mem {α β : Type} (f g : α → β → α) (l : List β) (x : α)
    (h : ∀ a b, b ∈ l → f a b = g a b) : l.foldl f x = l.foldl g x := by
  induction l generalizing x with
  | nil => rfl
  | cons b bs ih =>
    simp only [List.foldl_cons]
    rw [h x b (List.Mem.head _)]
    exact ih _ (fun a b' hb => h a b' (List.Mem.tail _ hb))

/-- **Theorem 1, one base record.** Where every act of a flat log names the
agents `B` already holds by their ids, the log is today's `run` under `B`. -/
theorem flat_run_one_base (t : Table) (B : BaseRecord) (L : LaneId) (rs : List LRecord)
    (hflat : FlatLog (LLine.empty L) rs) (hagree : AgreesAlong t B (LLine.empty L) rs)
    (hB : ∀ r ∈ rs, byHash B r.coreAct = B) :
    ((LLine.empty L).run t rs).line = run t B { line := .lane L } (rs.map LRecord.coreAct) := by
  rw [flat_run_empty t B L rs hflat hagree, run, List.foldl_map]
  exact foldl_ext_mem _ _ _ _ (fun l r hr => by rw [hB r hr])

end Lanes
