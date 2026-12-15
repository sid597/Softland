import Machine.Laws.C_StoredCode

/-!
# Section C (stored code, laws 6, 11 to 15): proofs against the frozen core

Proved: the four `Interp` statements (they use no constant of the core), and
`aRuleRefusesOnlyARowOfItsOwnPart`. Also, as lemmas for the next file:
`judge_global` (the second half of `aStoredRuleCanOnlyRefuse`: one more global
rule leaves the verdict or makes it `.refused .rule`), `rule_none_says` (fifth
part of the third conjunct of `aRuleReadsItsPartThroughWhatTheSenderMaySee`),
`judge_rule`, `refuser_rule_hit`. No `sorry`, no axiom.
-/

namespace Machine.Proofs.Laws.CS
open Machine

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

end Machine.Proofs.Laws.CS

namespace Machine.Proofs.Laws
open Machine Machine.Proofs.Laws.CS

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

end Machine.Proofs.Laws

namespace Machine.Proofs.Laws.CS
open Machine

def ownersBack (a : Act) (o : Open) (signedIn : List Nat) (keys : List (Nat × Nat)) (os : List OwnerState) : Bool :=
  a.starts.all (fun st =>
      st.kind != .ownership ||
        (match st.holder with
         | .person p =>
           signedIn.contains p &&
             (!(o == .base || os.any (·.signatures)) || keys.any (fun k => k.1 == p))
         | _ => false))

def limitHit (a : Act) (v : View) (cap : Option Nat) (level : Nat) : Bool :=
  2 ≤ level &&
      (match a.place with
       | .part _ => true
       | _ => false) &&
      (match limitInForce v.limit cap with
       | some n => n < v.count + a.starts.length
       | none => false)

def ruleHit (a : Act) (v : View) (gl : List Rule) (level : Nat) (c : Code) : Bool :=
  3 ≤ level && a.starts.any (fun st =>
      st.kind == .row &&
        (v.rules.any (fun r => r.objects c.rulesBySee st v.rows) ||
          gl.any (fun r =>
            r.objects c.rulesBySee st (if c.globalByAct then none else v.rows))))

theorem refuser_eq (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code) :
    refuser a v o pol level c =
      (let os := if c.eachStart then statesOf a else (startsState a).toList
      if c.maxAct < a.starts.length + a.ends.length + a.standsOn.length then some .code
      else if c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty then some .code
      else if c.eachStart && !oncePerSlot a then some .code
      else if !os.all (lawfulState c) then some .code
      else if !ownersBack a o pol.signedIn pol.keys os then some .code
      else if o == .unmade && a.starts.any (fun st => st.kind == .lane) && !mayMake pol a then
        some .policy
      else if o == .closed && 1 ≤ level then some .close
      else if limitHit a v pol.cap level then some .limit
      else if ruleHit a v pol.globalRules level c then some .rule
      else none) := rfl

theorem refuser_global (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code) (r : Rule) :
    refuser a v o { pol with globalRules := r :: pol.globalRules } level c = refuser a v o pol level c ∨
    refuser a v o { pol with globalRules := r :: pol.globalRules } level c = some .rule := by
  have hm : mayMake { pol with globalRules := r :: pol.globalRules } a = mayMake pol a := rfl
  rw [refuser_eq, refuser_eq]
  dsimp only
  rw [hm]
  have h9 : ruleHit a v pol.globalRules level c = true → ruleHit a v (r :: pol.globalRules) level c = true := by
    simp only [ruleHit, Bool.and_eq_true, List.any_eq_true, Bool.or_eq_true, List.any_cons]
    rintro ⟨h3, st, hst, hk, hr⟩
    exact ⟨h3, st, hst, hk, by rcases hr with hr | hr; exact Or.inl hr; exact Or.inr (Or.inr hr)⟩
  generalize (if c.eachStart = true then statesOf a else (startsState a).toList) = os
  by_cases h1 : c.maxAct < a.starts.length + a.ends.length + a.standsOn.length
  · simp only [h1, ↓reduceIte, true_or]
  simp only [h1, ↓reduceIte]
  by_cases h2 : (c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty) = true
  · simp only [h2, ↓reduceIte, true_or]
  simp only [h2, ↓reduceIte]
  by_cases h3 : (c.eachStart && !oncePerSlot a) = true
  · simp only [h3, ↓reduceIte, true_or]
  simp only [h3, ↓reduceIte]
  by_cases h4 : (!os.all (lawfulState c)) = true
  · simp only [h4, ↓reduceIte, true_or]
  simp only [h4, ↓reduceIte]
  by_cases h5 : (!ownersBack a o pol.signedIn pol.keys os) = true
  · simp only [h5, ↓reduceIte, true_or]
  simp only [h5, ↓reduceIte]
  by_cases h6 : ((o == Open.unmade && a.starts.any fun st => st.kind == Kind.lane) && !mayMake pol a) = true
  · simp only [h6, ↓reduceIte, true_or]
  simp only [h6, ↓reduceIte]
  by_cases h7 : (o == Open.closed && decide (1 ≤ level)) = true
  · simp only [h7, ↓reduceIte, true_or]
  simp only [h7, ↓reduceIte]
  by_cases h8 : limitHit a v pol.cap level = true
  · simp only [h8, ↓reduceIte, true_or]
  simp only [h8, ↓reduceIte]
  by_cases h10 : ruleHit a v pol.globalRules level c = true
  · simp only [h10, h9 h10, ↓reduceIte, or_true, true_or, Bool.false_eq_true]
  · by_cases h11 : ruleHit a v (r :: pol.globalRules) level c = true
    · simp only [h10, h11, ↓reduceIte, or_true, true_or, Bool.false_eq_true]
    · simp only [h10, h11, ↓reduceIte, true_or, or_true, Bool.false_eq_true]

theorem at_map (f : Policy → Policy) (base : BaseRecord) (n : Nat) (hb : base ≠ []) :
    BaseRecord.at (base.map f) n = f (BaseRecord.at base n) := by
  unfold BaseRecord.at
  cases base with
  | nil => exact absurd rfl hb
  | cons x xs =>
    have h : min n ((x :: xs).length - 1) < (x::xs).length := by simp only [List.length_cons, Nat.add_sub_cancel]; omega
    simp only [List.length_map, List.getD_eq_getElem?_getD, List.getElem?_map, List.getElem?_eq_getElem h]
    rfl
theorem judge_global (t : Table) (base : BaseRecord) (s : State) (a : Act) (r : Rule) :
    judge t (base.map (fun p => { p with globalRules := r :: p.globalRules })) s a = judge t base s a ∨
    judge t (base.map (fun p => { p with globalRules := r :: p.globalRules })) s a = .refused .rule := by
  by_cases hb : base = []
  · subst hb; exact Or.inl rfl
  unfold judge
  simp only [at_map _ base _ hb]
  have hd : ∀ pol : Policy, draftStanding { pol with globalRules := r :: pol.globalRules } s a =
      draftStanding pol s a := fun _ => rfl
  simp only [hd]
  by_cases hC1 : (!liveWith t.staleInLive a s.started s.ended
      (if t.lanesAreMade = true then draftStanding (base.at (judgingPoint t s a).base) s a else []) ||
      t.hiddenIsMissing && !a.ends.all fun e => Option.all (seesItem s a.sender.who) (find s.started e)) = true
  · simp only [hC1, ↓reduceIte, true_or]
  simp only [hC1, ↓reduceIte]
  by_cases hC2 : (!Backed a s.started s.sent s.ended (judgingPoint t s a)
      (base.at (if t.signInAtJudging = true then (judgingPoint t s a).base else a.stamp.base)).toSignIns t
      (if t.lanesAreMade = true then draftStanding (base.at (judgingPoint t s a).base) s a else [])) = true
  · simp only [hC2, ↓reduceIte, true_or]
  simp only [hC2, ↓reduceIte]
  rcases refuser_global a (viewOf t s a (base.at (judgingPoint t s a).base).agents) (openFor t s)
    (base.at (judgingPoint t s a).base) (levelAt t s (judgingPoint t s a) a) t.code r with h | h
  · rw [h]; exact Or.inl rfl
  · rw [h]; exact Or.inr rfl


theorem judge_rule {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .refused .rule) :
    Backed a s.started s.sent s.ended (judgingPoint t s a)
      (base.at (if t.signInAtJudging = true then (judgingPoint t s a).base else a.stamp.base)).toSignIns t
      (if t.lanesAreMade = true then draftStanding (base.at (judgingPoint t s a).base) s a else []) = true ∧
    refuser a (viewOf t s a (base.at (judgingPoint t s a).base).agents) (openFor t s)
      (base.at (judgingPoint t s a).base) (levelAt t s (judgingPoint t s a) a) t.code = some .rule := by
  unfold judge at h
  dsimp only at h
  generalize hout : (if t.lanesAreMade = true then draftStanding (base.at (judgingPoint t s a).base) s a else []) = outside at h
  by_cases hC1 : (!liveWith t.staleInLive a s.started s.ended outside ||
      t.hiddenIsMissing && !a.ends.all fun e => Option.all (seesItem s a.sender.who) (find s.started e)) = true
  · simp only [hC1, ↓reduceIte] at h; cases h
  simp only [hC1, ↓reduceIte] at h
  by_cases hC2 : (!Backed a s.started s.sent s.ended (judgingPoint t s a)
      (base.at (if t.signInAtJudging = true then (judgingPoint t s a).base else a.stamp.base)).toSignIns t
      outside) = true
  · simp only [hC2, ↓reduceIte] at h
    by_cases hp : placed t a s.started = true <;> simp [hp] at h
  simp only [hC2, ↓reduceIte] at h
  refine ⟨?_, ?_⟩
  · simpa using hC2
  · revert h
    cases hr : refuser a (viewOf t s a (base.at (judgingPoint t s a).base).agents) (openFor t s)
      (base.at (judgingPoint t s a).base) (levelAt t s (judgingPoint t s a) a) t.code with
    | none => intro h; cases h
    | some w => intro h; cases h; rfl

theorem refuser_rule_hit {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code}
    (h : refuser a v o pol level c = some .rule) : ruleHit a v pol.globalRules level c = true := by
  rw [refuser_eq] at h
  dsimp only at h
  generalize (if c.eachStart = true then statesOf a else (startsState a).toList) = os at h
  by_cases h1 : c.maxAct < a.starts.length + a.ends.length + a.standsOn.length
  · simp only [h1, ↓reduceIte] at h; cases h
  simp only [h1, ↓reduceIte] at h
  by_cases h2 : (c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty) = true
  · simp only [h2, ↓reduceIte] at h; cases h
  simp only [h2, ↓reduceIte] at h
  by_cases h3 : (c.eachStart && !oncePerSlot a) = true
  · simp only [h3, ↓reduceIte] at h; cases h
  simp only [h3, ↓reduceIte] at h
  by_cases h4 : (!os.all (lawfulState c)) = true
  · simp only [h4, ↓reduceIte] at h; cases h
  simp only [h4, ↓reduceIte] at h
  by_cases h5 : (!ownersBack a o pol.signedIn pol.keys os) = true
  · simp only [h5, ↓reduceIte] at h; cases h
  simp only [h5, ↓reduceIte] at h
  by_cases h6 : ((o == Open.unmade && a.starts.any fun st => st.kind == Kind.lane) && !mayMake pol a) = true
  · simp only [h6, ↓reduceIte] at h; cases h
  simp only [h6, ↓reduceIte] at h
  by_cases h7 : (o == Open.closed && decide (1 ≤ level)) = true
  · simp only [h7, ↓reduceIte] at h; cases h
  simp only [h7, ↓reduceIte] at h
  by_cases h8 : limitHit a v pol.cap level = true
  · simp only [h8, ↓reduceIte] at h; cases h
  simp only [h8, ↓reduceIte] at h
  by_cases h9 : ruleHit a v pol.globalRules level c = true
  · exact h9
  · simp only [h9, ↓reduceIte] at h; cases h


theorem row_in_part {a : Act} {s : State} {st : Start} {t : Table} {now : Stamp} {si : SignIns}
    {outside : List Id} (hst : st ∈ a.starts)
    (hk : st.kind = .row) (hrow : (t.entry .row).sits = .part) (hl : (t.entry .row).lasts = .untilReplaced)
    (hb : Backed a s.started s.sent s.ended now si t outside = true) : ∃ n, a.place = .part n := by
  unfold Backed at hb
  simp only [Bool.and_eq_true] at hb
  have hsb := (List.all_eq_true.1 hb.1.2) st hst
  have hp := hb.1.1.1.1.1.1.1
  have hh : st.hangs = false := by
    cases hg : st.hangs with
    | false => rfl
    | true => simp [startBacked, hk, hl, hg] at hsb
  simp only [placed, Bool.and_eq_true, List.all_eq_true] at hp
  have h1 := (hp.1 st hst).1
  simp only [hk, hrow, hh, Bool.false_and, Bool.or_false] at h1
  cases hpl : a.place with
  | part n => exact ⟨n, rfl⟩
  | fixed => rw [hpl] at h1; simp [Sits.admits] at h1
  | policy => rw [hpl] at h1; simp [Sits.admits] at h1
  | person p => rw [hpl] at h1; simp [Sits.admits] at h1


end Machine.Proofs.Laws.CS

namespace Machine.Proofs.Laws
open Machine Machine.Proofs.Laws.CS

theorem aRuleRefusesOnlyARowOfItsOwnPart : Machine.Laws.aRuleRefusesOnlyARowOfItsOwnPart := by
  intro base s a h
  obtain ⟨hB, hr⟩ := judge_rule h
  have hrh := refuser_rule_hit hr
  simp only [ruleHit, Bool.and_eq_true, List.any_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hrh
  obtain ⟨hlev, st, hst, hk, hor⟩ := hrh
  have hk' : st.kind = .row := beq_iff_eq.1 hk
  refine ⟨row_in_part hst hk' rfl rfl hB, st, hst, hk', ?_⟩
  have hrows : (viewOf Table.v3 s a (base.at (judgingPoint Table.v3 s a).base).agents).rows =
      s.rowsFor a.sender.who a.place := rfl
  have hbs : Table.v3.code.rulesBySee = true := rfl
  have hga : Table.v3.code.globalByAct = true := rfl
  rcases hor with ⟨r, hr, ho⟩ | ⟨r, hr, ho⟩
  · rw [hrows, hbs] at ho
    have hr' : r ∈ rulesOf Table.v3 s a.place := hr
    unfold rulesOf at hr'
    simp only [show Table.v3.staleIsARule = true from rfl, Bool.true_and] at hr'
    have hmem : r ∈ (s.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf ∨
        (r = Rule.stale Table.v3.stale ∧ ((s.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf).any Rule.isStale = false) := by
      split at hr'
      · rename_i hh
        rcases List.mem_append.1 hr' with h' | h'
        · exact .inl h'
        · refine .inr ⟨List.mem_singleton.1 h', ?_⟩
          simpa using hh
      · exact .inl hr'
    rcases hmem with hm | ⟨hm, hany⟩
    · left
      obtain ⟨it, hit, hrule⟩ := List.mem_filterMap.1 hm
      obtain ⟨hit, hc⟩ := List.mem_filter.1 hit
      simp only [Bool.and_eq_true, beq_iff_eq] at hc
      refine ⟨it, hit, r, hc.1.1, hc.1.2, hc.2, ?_, ho⟩
      unfold ruleOf at hrule
      split at hrule
      · rename_i r' hp
        cases hrule
        exact hp
      · cases hrule
    · right; left
      refine ⟨?_, by rw [hm] at ho; exact ho⟩
      intro it hit hkind hpl hlat r' hp
      have : ((s.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf).any Rule.isStale = false := hany
      rw [List.any_eq_false] at this
      have hmem : r' ∈ (s.started.filter (fun it =>
          it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf := by
        apply List.mem_filterMap.2
        refine ⟨it, List.mem_filter.2 ⟨hit, ?_⟩, ?_⟩
        · simp [hkind, hpl, hlat]
        · simp [ruleOf, hp]
      simpa using this r' hmem
  · right; right
    rw [hbs, hga] at ho
    exact ⟨r, hr, ho⟩


def dummyItem (st : Start) (rep : Option Id) : Item :=
  { id := st.id, kind := st.kind, holder := st.holder, payload := st.payload, slot := st.slot,
    src := st.src, hangs := st.hangs, replaces := rep, place := .fixed }

theorem rule_none_says (r : Rule) (st : Start) (v : RowVal) (d : Option Nat) (b : Option Id)
    (hp : st.payload = .body (.row v d b))
    (h : r.objects true st none = true) : ∃ rs', r.says st v rs' = true := by
  cases r with
  | valueAtMost n =>
    simp [Rule.objects, hp, Rule.actOnly] at h
    exact ⟨[], h⟩
  | rowsAtMost n =>
    exact ⟨List.replicate n (dummyItem st none), by simp [Rule.says]⟩
  | bigRowsAtMost over n =>
    simp [Rule.objects, hp, Rule.actOnly, Rule.reads] at h
    cases v with
    | value x =>
      refine ⟨List.replicate n (dummyItem st none), ?_⟩
      simp only [Rule.says, List.length_replicate, Bool.and_eq_true, decide_eq_true_eq]
      exact ⟨by simpa using h, Nat.le_refl _⟩
    | hide => simp at h
    | inherit => simp at h
  | stale m =>
    cases hx : st.replaces with
    | none => simp [Rule.objects, hp, Rule.actOnly, Rule.reads, hx] at h
    | some x =>
      simp only [Rule.objects, hp, Rule.actOnly, Rule.reads, hx] at h
      cases m with
      | latest => exact ⟨[], by simp [Rule.says, hx, staleUnder]⟩
      | notReplaced =>
        refine ⟨[dummyItem st (some x)], ?_⟩
        simp [Rule.says, hx, staleUnder, dummyItem]
      | allLive => exact ⟨[], by simp [Rule.says, hx, staleUnder, liveRows]⟩
      | never => simp at h

end Machine.Proofs.Laws
