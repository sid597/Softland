import Machine.Laws
import Machine.Proofs.ThirdPass

/-!
# Section C of the laws: stored code (laws 6, 11 to 15)

The four statements about the interpreter of laws 11 and 12, said of every
set of operations, and the three about stored rules. No `sorry`, no
`native_decide`, no axiom of ours.

Helpers sit in `Machine.Proofs.Laws.AD`, so that they meet no name of the
other half of the proofs.
-/

namespace Machine.Proofs.Laws.AD
open Machine

/-! ## The interpreter -/

section Interp

variable {σ ν : Type}

theorem step_ended (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost) {s : Interp.Status σ ν}
    (h : s.ended = true) : Interp.step ops code budget s = s := by
  cases s with
  | running _ _ _ => simp [Interp.Status.ended] at h
  | _ => rfl

theorem runFor_ended (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost) :
    ∀ (n : Nat) {s : Interp.Status σ ν}, s.ended = true → Interp.runFor ops code budget n s = s
  | 0, _, _ => rfl
  | n + 1, s, h => by
    rw [Interp.runFor, step_ended ops code budget h]
    exact runFor_ended ops code budget n h

theorem runFor_ended' (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost)
    (n : Nat) {s : Interp.Status σ ν} (h : s.ended = true) :
    (Interp.runFor ops code budget n s).ended = true := by
  rw [runFor_ended ops code budget n h]; exact h

theorem runFor_add (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost) :
    ∀ (n m : Nat) (s : Interp.Status σ ν),
      Interp.runFor ops code budget (n + m) s = Interp.runFor ops code budget m (Interp.runFor ops code budget n s)
  | 0, m, s => by simp [Interp.runFor]
  | n + 1, m, s => by
    rw [Nat.add_right_comm, Interp.runFor, Interp.runFor, runFor_add ops code budget n m]

/-- Once ended, a run stays as it is. -/
theorem runFor_stable (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost) (s : Interp.Status σ ν)
    {n m : Nat} (hle : n ≤ m) (h : (Interp.runFor ops code budget n s).ended = true) :
    Interp.runFor ops code budget m s = Interp.runFor ops code budget n s := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hle
  rw [runFor_add, runFor_ended ops code budget k h]

theorem within_zero (budget : Interp.Cost) : Interp.Cost.within ⟨0, 0⟩ budget = true := by
  simp [Interp.Cost.within]

/-- What one step spends is within the budget, if what was spent before was. -/
theorem step_within (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost) (s : Interp.Status σ ν)
    (h : s.spent.within budget = true) : (Interp.step ops code budget s).spent.within budget = true := by
  cases s with
  | running pc mem spent =>
    simp only [Interp.step]
    cases code[pc]? with
    | none => exact h
    | some op =>
      simp only
      split
      · rename_i hw
        cases ops.run op mem with
        | mk mem' nx =>
          cases nx with
          | goto pc' => exact hw
          | done v => exact hw
      · exact h
  | _ => exact h

theorem runFor_within (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost) :
    ∀ (n : Nat) (s : Interp.Status σ ν), s.spent.within budget = true →
      (Interp.runFor ops code budget n s).spent.within budget = true
  | 0, _, h => h
  | n + 1, s, h => runFor_within ops code budget n _ (step_within ops code budget s h)

/-- A running state that has spent `sp` ends within `n` more operations if
`sp` is within the budget and the budget has fewer than `sp.steps + n`
steps. -/
theorem runFor_ends (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost)
    (hcost : ∀ op, 1 ≤ (ops.cost op).steps) :
    ∀ (n : Nat) (s : Interp.Status σ ν),
      (∀ pc mem sp, s = .running pc mem sp → sp.steps ≤ budget.steps ∧ budget.steps < sp.steps + n) →
      (Interp.runFor ops code budget n s).ended = true
  | 0, s, h => by
    cases s with
    | running pc mem sp =>
      have := h pc mem sp rfl
      omega
    | _ => rfl
  | n + 1, s, h => by
    rw [Interp.runFor]
    cases s with
    | running pc mem sp =>
      obtain ⟨h1, h2⟩ := h pc mem sp rfl
      simp only [Interp.step]
      cases hc : code[pc]? with
      | none => exact runFor_ended' ops code budget n (by rfl)
      | some op =>
        simp only
        split
        · rename_i hw
          have hw' : sp.steps + (ops.cost op).steps ≤ budget.steps := by
            simp only [Interp.Cost.within, Interp.Cost.add, Bool.and_eq_true, decide_eq_true_eq] at hw
            exact of_decide_eq_true hw.1
          have hc1 := hcost op
          cases ops.run op mem with
          | mk mem' nx =>
            cases nx with
            | goto pc' =>
              refine runFor_ends ops code budget hcost n _ ?_
              intro pc'' mem'' sp'' e
              cases e
              simp only [Interp.Cost.add]
              omega
            | done v => exact runFor_ended' ops code budget n (by rfl)
        · exact runFor_ended' ops code budget n (by rfl)
    | _ => exact runFor_ended' ops code budget n (by rfl)

/-- A later edition that keeps an older one's operations takes the same step. -/
theorem step_map {old new : Interp.Ops σ ν} (f : old.Op → new.Op)
    (hf : ∀ op, new.run (f op) = old.run op ∧ new.cost (f op) = old.cost op)
    (code : List old.Op) (budget : Interp.Cost) (s : Interp.Status σ ν) :
    Interp.step new (code.map f) budget s = Interp.step old code budget s := by
  cases s with
  | running pc mem spent =>
    simp only [Interp.step, List.getElem?_map]
    cases code[pc]? with
    | none => rfl
    | some op =>
      simp only [Option.map_some, (hf op).1, (hf op).2]
  | _ => rfl

end Interp

/-! ## The refusers, by the branch that refused -/

/-- The limit refuser's test. -/
def limHit (a : Act) (v : View) (pol : Policy) : Bool :=
  match limitInForce v.limit pol.cap with
  | some n => n < v.count + a.starts.length
  | none => false

theorem refuser_eq (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code) :
    refuser a v o pol level c =
      if c.maxAct < a.starts.length + a.ends.length + a.standsOn.length then some .code
      else if c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty then some .code
      else if c.eachStart && !oncePerSlot a then some .code
      else if !(checkedStates c a).all (lawfulState c) then some .code
      else if !addsOwners c a o pol then some .code
      else if o == .unmade && a.starts.any (fun st => st.kind == .lane) && !mayMake pol a then
        some .policy
      else if o == .closed && 1 ≤ level then some .close
      else if 2 ≤ level && limHit a v pol then some .limit
      else if 3 ≤ level && ruled a v pol c then some .rule
      else none := rfl

/-- A refusal in a rule's name: a rule objects. -/
theorem refuser_rule {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code}
    (h : refuser a v o pol level c = some .rule) : ruled a v pol c = true := by
  rw [refuser_eq] at h
  repeat (split at h; · cases h)
  split at h
  · rename_i h9
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h9
    exact h9.2
  · cases h

/-- A refusal in the name of the base's policy on the making of a lane. -/
theorem refuser_policy {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code}
    (h : refuser a v o pol level c = some .policy) :
    o = .unmade ∧ a.starts.any (fun st => st.kind == .lane) = true ∧ mayMake pol a = false := by
  rw [refuser_eq] at h
  repeat (split at h; · cases h)
  split at h
  · rename_i h6
    simp only [Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true'] at h6
    exact ⟨h6.1.1, h6.1.2, h6.2⟩
  · split at h
    · cases h
    · split at h
      · cases h
      · split at h <;> cases h

/-- A refusal in a limit's name. -/
theorem refuser_limit {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code}
    (h : refuser a v o pol level c = some .limit) :
    2 ≤ level ∧ ∃ n, limitInForce v.limit pol.cap = some n ∧ n < v.count + a.starts.length := by
  rw [refuser_eq] at h
  repeat (split at h; · cases h)
  split at h
  · rename_i h8
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h8
    refine ⟨h8.1, ?_⟩
    have h8 := h8.2
    unfold limHit at h8
    revert h8
    cases limitInForce v.limit pol.cap with
    | none => simp
    | some n => intro h8; exact ⟨n, rfl, by simpa using h8⟩
  · split at h <;> cases h

/-- An act that the three functions refuse in the name of a refuser of
`Allowed` passed `Live` and `Backed`, and that refuser refused it. -/
theorem judge_refuser {t : Table} {base : BaseRecord} {s : State} {a : Act} {w : Why}
    (hw : w ≠ .live ∧ w ≠ .backed ∧ w ≠ .code) (h : judge t base s a = .refused w) :
    refuser a (viewOf t s a) (openFor t s) (base.at (judgingPoint t s a).base)
      (levelAt t s (judgingPoint t s a) a) t.code = some w := by
  have e : judge t base s a =
      if !liveWith t.staleInLive a s.started s.ended then .refused .live
      else if !Backed a s.started s.ended (judgingPoint t s a) (signInsFor t base s a) t then
        .refused (if placed t a s.started then .backed else .code)
      else
        match refuser a (viewOf t s a) (openFor t s) (base.at (judgingPoint t s a).base)
          (levelAt t s (judgingPoint t s a) a) t.code with
        | some w => .refused w
        | none => .taken := rfl
  rw [e] at h
  split at h
  · cases h; exact absurd rfl hw.1
  · split at h
    · split at h <;> cases h
      · exact absurd rfl hw.2.1
      · exact absurd rfl hw.2.2
    · split at h
      · rename_i w' hr
        cases h
        exact hr
      · cases h

end Machine.Proofs.Laws.AD

namespace Machine.Proofs.Laws
open Machine Machine.Proofs.Laws.AD

/-- Laws 11, 12. -/
theorem aRunWithinItsBudgetEnds : Machine.Laws.aRunWithinItsBudgetEnds := by
  intro σ ν ops code budget input hcost
  refine runFor_ends ops code budget hcost _ _ ?_
  intro pc mem sp e
  cases e
  simp

/-- Laws 11, 12. -/
theorem aRunCostsNoMoreThanItsBudget : Machine.Laws.aRunCostsNoMoreThanItsBudget := by
  intro σ ν ops code budget input n
  exact runFor_within ops code budget n _ (within_zero budget)

/-- Laws 4, 11. -/
theorem aRunGivesTheSameValueEveryTime : Machine.Laws.aRunGivesTheSameValueEveryTime := by
  intro σ ν ops code budget input n m hn hm
  rcases Nat.le_total n m with hle | hle
  · exact (runFor_stable ops code budget _ hle hn).symm
  · exact runFor_stable ops code budget _ hle hm

/-- Laws 6, 11. -/
theorem aLaterEditionRunsOldCodeTheSame : Machine.Laws.aLaterEditionRunsOldCodeTheSame := by
  intro σ ν old new f hf code budget input n
  suffices key : ∀ n (s : Interp.Status σ ν),
      Interp.runFor new (code.map f) budget n s = Interp.runFor old code budget n s from key n _
  intro n
  induction n with
  | zero => intro s; rfl
  | succ n ih =>
    intro s
    rw [Interp.runFor, Interp.runFor, step_map f hf, ih]

/-- Law 13; removed law 10. -/
theorem aStoredRuleCanOnlyRefuse : Machine.Laws.aStoredRuleCanOnlyRefuse := by
  intro a v o pol level c r
  refine ⟨fun h => ?_, fun h => ?_⟩
  · unfold Allowed at h ⊢
    rw [Option.isNone_iff_eq_none, refuser_none_iff] at h ⊢
    obtain ⟨r1, r2, r3, r4, r5, r6, r7, r8, r9⟩ := h
    refine ⟨r1, r2, r3, r4, r5, r6, r7, r8, fun h3 => ?_⟩
    have := r9 h3
    simp only [ruled, List.any_eq_false, Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true,
      List.any_cons, not_and, not_or] at this ⊢
    intro st hst hk
    obtain ⟨⟨-, h1⟩, h2⟩ := this st hst hk
    exact ⟨h1, h2⟩
  · unfold Allowed at h ⊢
    rw [Option.isNone_iff_eq_none, refuser_none_iff] at h ⊢
    obtain ⟨r1, r2, r3, r4, r5, r6, r7, r8, r9⟩ := h
    refine ⟨r1, r2, r3, r4, r5, r6, r7, r8, fun h3 => ?_⟩
    have := r9 h3
    simp only [ruled, List.any_eq_false, Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true,
      List.any_cons, not_and, not_or] at this ⊢
    intro st hst hk
    obtain ⟨h1, ⟨-, h2⟩⟩ := this st hst hk
    exact ⟨h1, h2⟩

/-- Laws 13, 19, 36, 39. -/
theorem aRuleRefusesOnlyARowOfItsOwnPart : Machine.Laws.aRuleRefusesOnlyARowOfItsOwnPart := by
  intro base s a h
  have hr := refuser_rule (judge_refuser (by decide) h)
  simp only [ruled, List.any_eq_true, Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true] at hr
  obtain ⟨st, hst, hk, hor⟩ := hr
  refine ⟨st, hst, hk, ?_⟩
  have hrows : (viewOf Table.v3 s a).rows = s.rowsFor a.sender.who a.place := rfl
  have hbs : Table.v3.code.rulesBySee = true := rfl
  have hga : Table.v3.code.globalByAct = true := rfl
  rcases hor with ⟨r, hr, ho⟩ | ⟨r, hr, ho⟩
  · rw [hrows, hbs] at ho
    have hr' : r ∈ rulesOf Table.v3 s a.place := hr
    unfold rulesOf at hr'
    simp only [show Table.v3.staleIsARule = true from rfl, Bool.true_and] at hr'
    have hmem : r ∈ (s.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf ∨
        r = Rule.stale Table.v3.stale := by
      split at hr'
      · rcases List.mem_append.1 hr' with h' | h'
        · exact .inl h'
        · exact .inr (List.mem_singleton.1 h')
      · exact .inl hr'
    rcases hmem with hm | hm
    · left
      obtain ⟨it, hit, hrule⟩ := List.mem_filterMap.1 hm
      obtain ⟨hit, hc⟩ := List.mem_filter.1 hit
      simp only [Bool.and_eq_true, beq_iff_eq] at hc
      refine ⟨it, hit, r, hc.1.1, hc.1.2, ?_, ho⟩
      unfold ruleOf at hrule
      split at hrule
      · rename_i r' hp
        cases hrule
        exact hp
      · cases hrule
    · right; left
      rw [hm] at ho
      exact ho
  · right; right
    rw [hbs, hga] at ho
    exact ⟨r, hr, ho⟩

/-- Law 13, answer 13. -/
theorem aRuleReadsItsPartThroughWhatTheSenderMaySee :
    Machine.Laws.aRuleReadsItsPartThroughWhatTheSenderMaySee := by
  intro r st v d b rs hp
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp [Rule.objects, hp]
  · intro hr
    cases r with
    | valueAtMost n => simp [Rule.reads] at hr
    | rowsAtMost n => simp [Rule.objects, hp, Rule.actOnly, Rule.reads]
    | bigRowsAtMost over n => simp [Rule.objects, hp, Rule.actOnly, hr]
    | stale m => simp [Rule.objects, hp, Rule.actOnly, hr]
  · intro hr
    cases r with
    | valueAtMost n => simp [Rule.objects, hp, Rule.actOnly, Rule.says]
    | rowsAtMost n => simp [Rule.reads] at hr
    | bigRowsAtMost over n =>
      have hr' := hr
      simp only [Rule.reads, hp] at hr'
      cases v with
      | value x =>
        simp only [decide_eq_false_iff_not] at hr'
        simp [Rule.objects, hp, Rule.actOnly, Rule.says, hr, hr']
      | hide => simp [Rule.objects, hp, Rule.actOnly, Rule.says, hr]
      | inherit => simp [Rule.objects, hp, Rule.actOnly, Rule.says, hr]
    | stale m =>
      have hr' := hr
      simp only [Rule.reads, Bool.and_eq_false_iff] at hr'
      cases hrep : st.replaces with
      | none => simp [Rule.objects, hp, Rule.actOnly, Rule.says, hr, hrep]
      | some x =>
        rcases hr' with hr' | hr'
        · simp [hrep] at hr'
        · have : m = .never := by simpa using hr'
          subst this
          simp [Rule.objects, hp, Rule.actOnly, Rule.says, hr, hrep, staleUnder]
  · intro ha
    cases r <;> simp_all [Rule.actOnly, Rule.reads]

end Machine.Proofs.Laws
