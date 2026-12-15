import Machine.Laws.C_StoredCode
import Machine.Proofs.Laws.C_StoredCode_Proofs

/-!
# Section C (stored code), second file: the two statements the first left

* `aRuleReadsItsPartThroughWhatTheSenderMaySee`: proved. The first three
  conjuncts are definitional or port from run 2 (`ADCode.lean`), the fifth part
  of the third is `rule_none_says`. The last conjunct goes through the level:
  an act that starts a row with a row payload is at level at least 3 under
  `levelAt` (`level_ge3`: it rests on no silence and has no timer-on shape), so
  `ruleHit` holds, and a refuser that gives `none` has no rule hit.
  The fifth conjunct (after neon) runs the other way: a `.refused .rule` from
  `judge` comes from the refuser (`judge_rule`), whose `.rule` is a rule hit
  (`refuser_rule_ruleHit`); `viewOf`'s rows are `rowsFor` and `globalByAct`
  gives the global rules `none`, both by `rfl`.
* `aStoredRuleCanOnlyRefuse`: the negation of its earlier form was here; the
  statement was restated after it, and `C_StoredCode_Proofs3.lean` takes it.

No `sorry`, no axiom.
-/

namespace Machine.Proofs.Laws.CS2
open Machine Machine.Proofs.Laws.CS

theorem foldl_max_ge_acc : ∀ (l : List Nat) (acc : Nat), acc ≤ l.foldl max acc
  | [], _ => Nat.le_refl _
  | x :: xs, acc => Nat.le_trans (Nat.le_max_left acc x) (foldl_max_ge_acc xs (max acc x))

theorem foldl_max_ge_mem : ∀ (l : List Nat) (acc n : Nat), n ∈ l → n ≤ l.foldl max acc
  | [], _, _, h => by simp at h
  | x :: xs, acc, n, h => by
    rcases List.mem_cons.1 h with rfl | h
    · exact Nat.le_trans (Nat.le_max_right acc n) (foldl_max_ge_acc xs _)
    · exact foldl_max_ge_mem xs _ n h

theorem maxOf_ge {l : List Nat} {n : Nat} (h : n ∈ l) : n ≤ maxOf l :=
  foldl_max_ge_mem l 0 n h

theorem row_level : (Table.v3.entry .row).level = .is 3 := rfl

/-- An act that starts a row with a row payload is at level at least 3 under
`levelAt`, at any point. -/
theorem level_ge3 (s : State) (now : Stamp) (a : Act) (st : Start) (hst : st ∈ a.starts)
    (hk : st.kind = .row) (v : RowVal) (d : Option Nat) (b : Option Id)
    (hp : st.payload = .body (.row v d b)) :
    3 ≤ levelAt Table.v3 s now a := by
  have hrs : restsOnSilence Table.v3 a s.started s.sent now = false := by
    unfold restsOnSilence
    cases ho : ownerState s.started with
    | none => rfl
    | some p =>
      obtain ⟨i, os⟩ := p
      simp only
      unfold bySilence
      cases hss : startsState a with
      | none => rfl
      | some os' =>
        simp only
        have hl1 : (a.starts.length == 1) = false := by
          cases hl : a.starts with
          | nil => rw [hl] at hst; simp at hst
          | cons x xs =>
            cases xs with
            | nil =>
              rw [hl] at hst
              have hx : st = x := by simpa using hst
              subst hx
              simp [startsState, hl, hk] at hss
            | cons y ys => simp
        simp [hl1]
  have htm : timerOnShape s.started (contentOf a) = false := by
    have hy : (⟨st.id, st.kind, st.holder, .row v d b, st.slot, st.src, st.hangs, st.replaces⟩ :
        StartOf Body) ∈ (contentOf a).starts := by
      simp only [contentOf]
      exact List.mem_filterMap.2 ⟨st, hst, by simp [bodyOf, hp]⟩
    obtain ⟨y, hy, hyk⟩ : ∃ y ∈ (contentOf a).starts, y.kind = .row := ⟨_, hy, hk⟩
    unfold timerOnShape
    cases ho : ownerState s.started with
    | none => rfl
    | some p =>
      obtain ⟨i, os⟩ := p
      cases hc : (contentOf a).starts with
      | nil => rfl
      | cons x xs =>
        cases xs with
        | nil =>
          rw [hc] at hy
          have hx : y = x := by simpa using hy
          subst hx
          simp [hyk]
        | cons _ _ => rfl
  have hlev : 3 ≤ a.level Table.v3 s.started := by
    unfold Act.level
    apply maxOf_ge
    apply List.mem_append_left
    refine List.mem_map.2 ⟨st, hst, ?_⟩
    simp only [hk, row_level]
  unfold levelAt
  simp only [hrs, htm, Bool.and_false, Bool.or_false, Bool.false_eq_true, ↓reduceIte]
  exact hlev

/-- A refuser that gives `none` has no rule hit. -/
theorem refuser_none_noHit {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code}
    (h : refuser a v o pol level c = none) : ruleHit a v pol.globalRules level c = false := by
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
  · simp only [h9, ↓reduceIte] at h; cases h
  · simpa using h9

/-- A taken act: its refuser gave `none`. -/
theorem judge_taken {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .taken) :
    refuser a (viewOf t s a (base.at (judgingPoint t s a).base).agents) (openFor t s)
      (base.at (judgingPoint t s a).base) (levelAt t s (judgingPoint t s a) a) t.code = none := by
  unfold judge at h
  dsimp only at h
  generalize (if t.lanesAreMade = true then draftStanding (base.at (judgingPoint t s a).base) s a else []) = outside at h
  by_cases hC1 : (!liveWith t.staleInLive a s.started s.ended outside ||
      t.hiddenIsMissing && !a.ends.all fun e => Option.all (seesItem s a.sender.who) (find s.started e)) = true
  · simp only [hC1, ↓reduceIte] at h; cases h
  simp only [hC1, ↓reduceIte] at h
  by_cases hC2 : (!Backed a s.started s.sent s.ended (judgingPoint t s a)
      (base.at (if t.signInAtJudging = true then (judgingPoint t s a).base else a.stamp.base)).toSignIns t
      outside) = true
  · simp only [hC2, ↓reduceIte] at h; cases h
  simp only [hC2, ↓reduceIte] at h
  revert h
  cases refuser a (viewOf t s a (base.at (judgingPoint t s a).base).agents) (openFor t s)
      (base.at (judgingPoint t s a).base) (levelAt t s (judgingPoint t s a) a) t.code with
  | none => intro _; rfl
  | some w => intro h; cases h

/-- A refuser that gives `.rule` had a rule hit. -/
theorem refuser_rule_ruleHit {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code}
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

/-- An act refused in a rule's name: its refuser gave `.rule`. -/
theorem judge_rule {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .refused .rule) :
    refuser a (viewOf t s a (base.at (judgingPoint t s a).base).agents) (openFor t s)
      (base.at (judgingPoint t s a).base) (levelAt t s (judgingPoint t s a) a) t.code = some .rule := by
  unfold judge at h
  dsimp only at h
  generalize (if t.lanesAreMade = true then draftStanding (base.at (judgingPoint t s a).base) s a else []) = outside at h
  by_cases hC1 : (!liveWith t.staleInLive a s.started s.ended outside ||
      t.hiddenIsMissing && !a.ends.all fun e => Option.all (seesItem s a.sender.who) (find s.started e)) = true
  · simp only [hC1, ↓reduceIte] at h; cases h
  simp only [hC1, ↓reduceIte] at h
  by_cases hC2 : (!Backed a s.started s.sent s.ended (judgingPoint t s a)
      (base.at (if t.signInAtJudging = true then (judgingPoint t s a).base else a.stamp.base)).toSignIns t
      outside) = true
  · simp only [hC2, ↓reduceIte] at h
    by_cases hpl : placed t a s.started = true
    · simp only [hpl, ↓reduceIte] at h; cases h
    · simp only [hpl, Bool.false_eq_true, ↓reduceIte] at h; cases h
  simp only [hC2, ↓reduceIte] at h
  revert h
  cases refuser a (viewOf t s a (base.at (judgingPoint t s a).base).agents) (openFor t s)
      (base.at (judgingPoint t s a).base) (levelAt t s (judgingPoint t s a) a) t.code with
  | none => intro h; cases h
  | some w => intro h; cases h; rfl

end Machine.Proofs.Laws.CS2

namespace Machine.Proofs.Laws
open Machine Machine.Proofs.Laws.CS Machine.Proofs.Laws.CS2

/-- Law 13, as answer 13 left it. -/
theorem aRuleReadsItsPartThroughWhatTheSenderMaySee :
    Machine.Laws.aRuleReadsItsPartThroughWhatTheSenderMaySee := by
  have hbs : Table.v3.code.rulesBySee = true := rfl
  refine ⟨rfl, fun s a ag => rfl, ?_, ?_, ?_⟩
  · intro r st v d b rs hp
    rw [hbs]
    refine ⟨?_, ?_, ?_, ?_, rule_none_says r st v d b hp⟩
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
  · intro base s a st hst hk hor htaken
    have hpay : ∃ v d b, st.payload = .body (.row v d b) := by
      have ho : ∃ (r : Rule) (rows : Option (List Item)), r.objects true st rows = true := by
        rcases hor with ⟨_, _, r, _, _, _, _, ho⟩ | ⟨r, _, ho⟩
        · exact ⟨r, _, ho⟩
        · exact ⟨r, _, ho⟩
      obtain ⟨r, rows, ho⟩ := ho
      revert ho
      unfold Rule.objects
      cases hp : st.payload with
      | body bd =>
        cases bd with
        | row v d b => intro _; exact ⟨v, d, b, rfl⟩
        | _ => intro h; simp at h
      | _ => intro h; simp at h
    obtain ⟨v, d, b, hp⟩ := hpay
    have hlev := level_ge3 s (judgingPoint Table.v3 s a) a st hst hk v d b hp
    have hnh := refuser_none_noHit (judge_taken htaken)
    have hhit : ruleHit a (viewOf Table.v3 s a (base.at (judgingPoint Table.v3 s a).base).agents)
        (base.at (judgingPoint Table.v3 s a).base).globalRules
        (levelAt Table.v3 s (judgingPoint Table.v3 s a) a) Table.v3.code = true := by
      simp only [ruleHit, Bool.and_eq_true, decide_eq_true_eq, List.any_eq_true, Bool.or_eq_true]
      refine ⟨hlev, st, hst, by simp [hk], ?_⟩
      rcases hor with ⟨it, hit, r, hik, hip, hil, hrp, ho⟩ | ⟨r, hr, ho⟩
      · left
        refine ⟨r, ?_, ho⟩
        show r ∈ rulesOf Table.v3 s a.place
        have hm : r ∈ (s.started.filter (fun it =>
            it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf :=
          List.mem_filterMap.2 ⟨it, List.mem_filter.2 ⟨hit, by simp [hik, hip, hil]⟩,
            by simp [ruleOf, hrp]⟩
        unfold rulesOf
        dsimp only
        split
        · exact List.mem_append_left _ hm
        · exact hm
      · right
        exact ⟨r, hr, ho⟩
    rw [hhit] at hnh
    cases hnh
  · intro base s a hj
    have hh := refuser_rule_ruleHit (judge_rule hj)
    simp only [ruleHit, Bool.and_eq_true, decide_eq_true_eq, List.any_eq_true, Bool.or_eq_true] at hh
    obtain ⟨_, st, hst, hk, hr⟩ := hh
    refine ⟨st, hst, by simpa using hk, ?_⟩
    rcases hr with ⟨r, hr, ho⟩ | ⟨r, hr, ho⟩
    · exact Or.inl ⟨r, hr, ho⟩
    · exact Or.inr ⟨r, hr, ho⟩

end Machine.Proofs.Laws
