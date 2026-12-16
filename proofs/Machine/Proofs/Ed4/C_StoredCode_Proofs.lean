import Machine.Laws.C_StoredCode
import Machine.Contract

/-!
# Section C (stored code, laws 6, 11 to 15): proofs against the frozen core (run 5, tier 1)

Run 4's proofs of edition 3 (`Ed3/C_StoredCode_Proofs.lean`), brought back on the
frozen core (edition 4) through `Machine.Contract`. No statement's text
changed. Proved: the four `Interp` statements (they use no constant of the
core), the three statements on the machine that stand off the reached line
(`aRuleRefusesOnlyARowOfItsOwnPart`, `aRuleReadsItsPartThroughWhatTheSenderMaySee`,
and the second half of `aStoredRuleCanOnlyRefuse` as `aStoredRuleCanOnlyRefuse_global`).

What moved in the core, and so in a step: `Body.row` holds a digest and no
third field (`.row v d`); a start is written into the content through
`Start.forContent`; the judge reads the base's policy through `Policy.atDeploy`;
`State.rowsFor` takes the act; `maySee` asks `holder = who ∨ holder = everyone`
where the standing set (`stood`) asks `Item.heldBy`.

No `sorry`, no `native_decide`, no axiom.
-/

namespace Machine.Proofs.Ed4.C_StoredCode
open Machine Machine.Contract

/-! ## The four statements of laws 11 and 12 (of every set of operations) -/

section Interp

variable {σ ν : Type}

theorem step_ended (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost)
    {s : Interp.Status σ ν} (h : s.ended = true) : Interp.step ops code budget s = s := by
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
      Interp.runFor ops code budget (n + m) s =
        Interp.runFor ops code budget m (Interp.runFor ops code budget n s)
  | 0, m, s => by simp [Interp.runFor]
  | n + 1, m, s => by
    rw [Nat.add_right_comm, Interp.runFor, Interp.runFor, runFor_add ops code budget n m]

/-- Once ended, a run stays as it is. -/
theorem runFor_stable (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost)
    (s : Interp.Status σ ν) {n m : Nat} (hle : n ≤ m)
    (h : (Interp.runFor ops code budget n s).ended = true) :
    Interp.runFor ops code budget m s = Interp.runFor ops code budget n s := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hle
  rw [runFor_add, runFor_ended ops code budget k h]

theorem within_zero (budget : Interp.Cost) : Interp.Cost.within ⟨0, 0⟩ budget = true := by
  simp [Interp.Cost.within]

theorem step_within (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost)
    (s : Interp.Status σ ν) (h : s.spent.within budget = true) :
    (Interp.step ops code budget s).spent.within budget = true := by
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

theorem runFor_ends (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost)
    (hcost : ∀ op, 1 ≤ (ops.cost op).steps) :
    ∀ (n : Nat) (s : Interp.Status σ ν),
      (∀ pc mem sp, s = .running pc mem sp →
        sp.steps ≤ budget.steps ∧ budget.steps < sp.steps + n) →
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
            simp only [Interp.Cost.within, Interp.Cost.add, Bool.and_eq_true,
              decide_eq_true_eq] at hw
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

/-- Laws 11, 12. Through the contract: no (it uses no constant of the core). -/
theorem aRunWithinItsBudgetEnds : Machine.Laws.aRunWithinItsBudgetEnds := by
  intro σ ν ops code budget input hcost
  refine runFor_ends ops code budget hcost _ _ ?_
  intro pc mem sp e
  cases e
  simp

/-- Laws 11, 12. Through the contract: no. -/
theorem aRunCostsNoMoreThanItsBudget : Machine.Laws.aRunCostsNoMoreThanItsBudget := by
  intro σ ν ops code budget input n
  exact runFor_within ops code budget n _ (within_zero budget)

/-- Laws 4, 11. Through the contract: no. -/
theorem aRunGivesTheSameValueEveryTime : Machine.Laws.aRunGivesTheSameValueEveryTime := by
  intro σ ν ops code budget input n m hn hm
  rcases Nat.le_total n m with hle | hle
  · exact (runFor_stable ops code budget _ hle hn).symm
  · exact runFor_stable ops code budget _ hle hm

/-- Laws 6, 11. Through the contract: no. -/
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

/-! ## The act as the gate reads it, and the rows a rule is given -/

theorem madeStarts_mem_of (x : ActId) :
    ∀ (i : Nat) (l : List Start) (st : Start), st ∈ l →
      ∃ st' ∈ madeStarts x i l, ∃ j : Machine.Id, st' = { st with id := j }
  | _, [], st, h => by simp at h
  | i, y :: rest, st, h => by
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨_, List.mem_cons_self, _, rfl⟩
    · obtain ⟨st', h1, j, h2⟩ := madeStarts_mem_of x (i + 1) rest st h
      exact ⟨st', List.mem_cons_of_mem _ h1, j, h2⟩

theorem madeStarts_of_mem (x : ActId) :
    ∀ (i : Nat) (l : List Start) (st' : Start), st' ∈ madeStarts x i l →
      ∃ st ∈ l, ∃ j : Machine.Id, st' = { st with id := j }
  | _, [], st', h => by simp [madeStarts] at h
  | i, y :: rest, st', h => by
    simp only [madeStarts, List.mem_cons] at h
    rcases h with rfl | h
    · exact ⟨y, List.mem_cons_self, _, rfl⟩
    · obtain ⟨st, h1, j, h2⟩ := madeStarts_of_mem x (i + 1) rest st' h
      exact ⟨st, List.mem_cons_of_mem _ h1, j, h2⟩

theorem v5_starts_of (a : Act) {st : Start} (h : st ∈ a.starts) :
    ∃ st' ∈ (Table.v5.idsOf a).starts, ∃ j : Machine.Id, st' = { st with id := j } :=
  madeStarts_mem_of a.id 0 a.starts st h

theorem v5_starts_to (a : Act) {st' : Start} (h : st' ∈ (Table.v5.idsOf a).starts) :
    ∃ st ∈ a.starts, ∃ j : Machine.Id, st' = { st with id := j } :=
  madeStarts_of_mem a.id 0 a.starts st' h

/-- A rule reads a start's payload, replaces and slot, never its id. -/
theorem objects_id (r : Rule) (bySee : Bool) (st : Start) (j : Machine.Id)
    (rows : Option (List Item)) :
    r.objects bySee { st with id := j } rows = r.objects bySee st rows := rfl

/-- What the refusers are given as rows is `rowsNamed`, on the act as the gate
reads it. (Edition 4: `rowsNamed` is `State.rowsFor`, which takes the act.) -/
theorem viewOf_rows (t : Table) (s : State) (a : Act) (ag : List (AgentId × Nat)) :
    (viewOf t s (t.idsOf a) ag).rows = Laws.StoredCode.rowsNamed s a := by
  unfold viewOf Laws.StoredCode.rowsNamed State.rowsFor stood
  simp only [idsOf_place, idsOf_standsOn, idsOf_sender]

theorem viewOf_rules (t : Table) (s : State) (a : Act) (ag : List (AgentId × Nat)) :
    (viewOf t s (t.idsOf a) ag).rules = rulesOf t s a.place := by
  unfold viewOf
  simp only [idsOf_place]

/-- Its rules are the part's latest stored ones and the code's default. -/
theorem mem_rulesOf {t : Table} {s : State} {pl : Place} {r : Rule}
    (h : r ∈ rulesOf t s pl) :
    (∃ it ∈ s.started, it.kind = .rule ∧ it.place = pl ∧ isLatest s.started it = true ∧
        it.payload = .body (.rule r)) ∨
    (r = Rule.stale t.stale ∧
      (∀ it ∈ s.started, it.kind = .rule → it.place = pl → isLatest s.started it = true →
        ∀ r', it.payload = .body (.rule r') → r'.isStale = false)) := by
  unfold rulesOf at h
  have key : ∀ r ∈ (s.started.filter (fun it =>
      it.kind == .rule && it.place == pl && isLatest s.started it)).filterMap ruleOf,
      ∃ it ∈ s.started, it.kind = .rule ∧ it.place = pl ∧ isLatest s.started it = true ∧
        it.payload = .body (.rule r) := by
    intro r hm
    obtain ⟨it, hit, hrule⟩ := List.mem_filterMap.1 hm
    obtain ⟨hit, hc⟩ := List.mem_filter.1 hit
    simp only [Bool.and_eq_true, beq_iff_eq] at hc
    refine ⟨it, hit, hc.1.1, hc.1.2, hc.2, ?_⟩
    unfold ruleOf at hrule
    split at hrule
    · rename_i r' hp
      cases hrule
      exact hp
    · cases hrule
  dsimp only at h
  split at h
  · rename_i hh
    rcases List.mem_append.1 h with h' | h'
    · exact .inl (key r h')
    · refine .inr ⟨List.mem_singleton.1 h', ?_⟩
      have hany : ((s.started.filter (fun it =>
          it.kind == .rule && it.place == pl && isLatest s.started it)).filterMap
            ruleOf).any Rule.isStale = false := by
        simp only [Bool.and_eq_true, Bool.not_eq_true'] at hh
        exact hh.2
      rw [List.any_eq_false] at hany
      intro it hit hkind hpl hlat r' hp
      have hmem : r' ∈ (s.started.filter (fun it =>
          it.kind == .rule && it.place == pl && isLatest s.started it)).filterMap ruleOf := by
        apply List.mem_filterMap.2
        refine ⟨it, List.mem_filter.2 ⟨hit, ?_⟩, ?_⟩
        · simp [hkind, hpl, hlat]
        · simp [ruleOf, hp]
      simpa using hany r' hmem
  · exact .inl (key r h)

/-- The converse of `mem_rulesOf`'s first case. -/
theorem rulesOf_of_stored {t : Table} {s : State} {pl : Place} {it : Item} {r : Rule}
    (hit : it ∈ s.started) (hk : it.kind = .rule) (hp : it.place = pl)
    (hl : isLatest s.started it = true) (hr : it.payload = .body (.rule r)) :
    r ∈ rulesOf t s pl := by
  have hm : r ∈ (s.started.filter (fun it =>
      it.kind == .rule && it.place == pl && isLatest s.started it)).filterMap ruleOf :=
    List.mem_filterMap.2 ⟨it, List.mem_filter.2 ⟨hit, by simp [hk, hp, hl]⟩,
      by simp [ruleOf, hr]⟩
  unfold rulesOf
  dsimp only
  split
  · exact List.mem_append_left _ hm
  · exact hm

/-! ## Through the contract: the rule refuser -/

theorem ruleObjects_unfold {a : Act} {v : View} {pol : Policy} {level : Nat} {c : Code} :
    ruleObjects a v pol level c = true ↔
      3 ≤ level ∧ ∃ st ∈ a.starts, st.kind = .row ∧
        ((∃ r ∈ v.rules, r.objects c.rulesBySee st v.rows = true) ∨
          (∃ r ∈ pol.globalRules,
            r.objects c.rulesBySee st (if c.globalByAct then none else v.rows) = true)) := by
  simp only [ruleObjects, Bool.and_eq_true, decide_eq_true_eq, List.any_eq_true,
    Bool.or_eq_true, beq_iff_eq]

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

/-- (Edition 4) The content keeps a start's kind, whoever holds it. -/
theorem forContent_kind (a : Act) (st : Start) : (Start.forContent a st).kind = st.kind := by
  unfold Start.forContent
  split <;> rfl

/-- An act that starts a row with a row payload is at level at least 3, at any
point. -/
theorem level_ge3 (t : Table) (hrow : (t.entry .row).level = .is 3) (s : State) (now : Stamp)
    (a : Act) (st : Start) (hst : st ∈ a.starts) (hk : st.kind = .row) (v : RowVal)
    (d : Option Nat) (hp : st.payload = .body (.row v d)) :
    3 ≤ levelAt t s now a := by
  have hrs : restsOnSilence t a s.started s.sent now = false := by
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
    obtain ⟨y, hy, hyk⟩ : ∃ y ∈ (contentOf a).starts, y.kind = .row :=
      ⟨bodyAll (Start.inAct a.id (Start.forContent a st)), List.mem_map.2 ⟨st, hst, rfl⟩,
        by show (Start.forContent a st).kind = .row; rw [forContent_kind]; exact hk⟩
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
  have hlev : 3 ≤ a.level t s.started := by
    unfold Act.level
    apply maxOf_ge
    apply List.mem_append_left
    refine List.mem_map.2 ⟨st, hst, ?_⟩
    simp only [hk, hrow]
  unfold levelAt
  simp only [hrs, htm, Bool.and_false, Bool.or_false, Bool.false_eq_true, ↓reduceIte]
  exact hlev

theorem hrow_level : (Table.v5.entry .row).level = .is 3 := rfl
theorem hrow_sits : (Table.v5.entry .row).sits = .part := rfl
theorem hrow_lasts : (Table.v5.entry .row).lasts = .untilReplaced := rfl

theorem refusal_rule_hit {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : refusal t base s a = some .rule) :
    ruleObjects (t.idsOf a) (viewOf t s (t.idsOf a) (polOf t base s a).agents)
      (polOf t base s a) (levelAt t s (nowOf t s a) (t.idsOf a)) t.code = true :=
  (refuser_rule_iff.mp h).2.2.2.2

theorem refusal_none_noHit {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : refusal t base s a = none) :
    ruleObjects (t.idsOf a) (viewOf t s (t.idsOf a) (polOf t base s a).agents)
      (polOf t base s a) (levelAt t s (nowOf t s a) (t.idsOf a)) t.code = false :=
  (refuser_none_iff.mp h).2.2.2.2

/-- (Edition 4) The judge reads the base's policy through `Policy.atDeploy`, which
sets the deploy's lock and the first owner and nothing else. -/
theorem polOf_v5 (b : BaseRecord) (s : State) (a : Act) :
    polOf Table.v5 b s a = (b.at (judgingPoint Table.v5 s a).base).atDeploy s := by
  unfold polOf nowOf
  rw [judgingPoint_idsOf]

theorem atDeploy_globalRules (p : Policy) (s : State) :
    (p.atDeploy s).globalRules = p.globalRules := rfl

theorem polOf_v5_globalRules (b : BaseRecord) (s : State) (a : Act) :
    (polOf Table.v5 b s a).globalRules = (b.at (judgingPoint Table.v5 s a).base).globalRules := by
  rw [polOf_v5]; rfl

/-- A row of a placed act sits in a part. -/
theorem row_in_part {a : Act} {started : List Item} (hp : placed Table.v5 a started = true)
    {st : Start} (hst : st ∈ a.starts) (hk : st.kind = .row) (hh : st.hangs = false) :
    ∃ n, a.place = .part n := by
  simp only [placed, Bool.and_eq_true, List.all_eq_true] at hp
  have h := (hp.1 st hst).1.1
  simp only [hk, hh, hrow_sits, Bool.false_and, Bool.and_false, Bool.or_false, beq_self_eq_true,
    Bool.and_true] at h
  cases hpl : a.place with
  | part n => exact ⟨n, rfl⟩
  | fixed => rw [hpl] at h; simp [Sits.admits] at h
  | policy => rw [hpl] at h; simp [Sits.admits] at h
  | person p => rw [hpl] at h; simp [Sits.admits] at h

/-! ## The second half of aStoredRuleCanOnlyRefuse: one more global rule -/

theorem refuser_global (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code)
    (r : Rule) :
    refuser a v o { pol with globalRules := r :: pol.globalRules } level c =
        refuser a v o pol level c ∨
      refuser a v o { pol with globalRules := r :: pol.globalRules } level c = some .rule := by
  rw [refuser_eq, refuser_eq]
  have e1 : codeObjects a o { pol with globalRules := r :: pol.globalRules } c =
      codeObjects a o pol c := rfl
  have e2 : policyObjects a o { pol with globalRules := r :: pol.globalRules } =
      policyObjects a o pol := rfl
  have e3 : limitObjects a v { pol with globalRules := r :: pol.globalRules } level =
      limitObjects a v pol level := rfl
  have h9 : ruleObjects a v pol level c = true →
      ruleObjects a v { pol with globalRules := r :: pol.globalRules } level c = true := by
    intro h
    obtain ⟨h3, st, hst, hk, hr⟩ := ruleObjects_unfold.mp h
    refine ruleObjects_unfold.mpr ⟨h3, st, hst, hk, ?_⟩
    rcases hr with hr | ⟨r', hr', ho⟩
    · exact Or.inl hr
    · exact Or.inr ⟨r', List.mem_cons_of_mem _ hr', ho⟩
  rw [e1, e2, e3]
  cases codeObjects a o pol c <;> cases policyObjects a o pol <;> cases closeObjects o level <;>
    cases limitObjects a v pol level <;> simp
  cases hR : ruleObjects a v pol level c <;>
    cases hR' : ruleObjects a v { pol with globalRules := r :: pol.globalRules } level c <;>
    simp
  exact absurd (h9 hR) (by rw [hR']; simp)

theorem at_map (f : Policy → Policy) (base : BaseRecord) (n : Nat) (hb : base ≠ []) :
    BaseRecord.at (base.map f) n = f (BaseRecord.at base n) := by
  unfold BaseRecord.at
  cases base with
  | nil => exact absurd rfl hb
  | cons x xs =>
    have h : min n ((x :: xs).length - 1) < (x :: xs).length := by
      simp only [List.length_cons, Nat.add_sub_cancel]; omega
    simp only [List.length_map, List.getD_eq_getElem?_getD, List.getElem?_map,
      List.getElem?_eq_getElem h]
    rfl

theorem judge_global (t : Table) (base : BaseRecord) (s : State) (a : Act) (r : Rule) :
    judge t (base.map (fun p => { p with globalRules := r :: p.globalRules })) s a =
        judge t base s a ∨
      judge t (base.map (fun p => { p with globalRules := r :: p.globalRules })) s a =
        .refused .rule := by
  by_cases hb : base = []
  · subst hb; exact Or.inl rfl
  have hat : ∀ n, BaseRecord.at (base.map (fun p => { p with globalRules := r :: p.globalRules })) n =
      { BaseRecord.at base n with globalRules := r :: (BaseRecord.at base n).globalRules } :=
    fun n => at_map _ base n hb
  have hP : polOf t (base.map (fun p => { p with globalRules := r :: p.globalRules })) s a =
      { polOf t base s a with globalRules := r :: (polOf t base s a).globalRules } := by
    unfold polOf; rw [hat]; rfl
  have hS : siOf t (base.map (fun p => { p with globalRules := r :: p.globalRules })) s a =
      siOf t base s a := by
    unfold siOf; rw [hat]
  have hR : rootsOf t (base.map (fun p => { p with globalRules := r :: p.globalRules })) s a =
      rootsOf t base s a := by
    unfold rootsOf; rw [hP]; rfl
  have hO : outsideOf t (base.map (fun p => { p with globalRules := r :: p.globalRules })) s a =
      outsideOf t base s a := by
    unfold outsideOf; rw [hR]
  have hL : refusedLive t (base.map (fun p => { p with globalRules := r :: p.globalRules })) s a =
      refusedLive t base s a := by
    unfold refusedLive; rw [hO]
  have hB : backedOk t (base.map (fun p => { p with globalRules := r :: p.globalRules })) s a =
      backedOk t base s a := by
    unfold backedOk; rw [hS, hO, hR]
  have hF : refusal t (base.map (fun p => { p with globalRules := r :: p.globalRules })) s a =
      refuser (t.idsOf a) (viewOf t s (t.idsOf a) (polOf t base s a).agents) (openFor t s)
        { polOf t base s a with globalRules := r :: (polOf t base s a).globalRules }
        (levelAt t s (nowOf t s a) (t.idsOf a)) t.code := by
    unfold refusal; rw [hP]
  have hG := refuser_global (t.idsOf a) (viewOf t s (t.idsOf a) (polOf t base s a).agents)
    (openFor t s) (polOf t base s a) (levelAt t s (nowOf t s a) (t.idsOf a)) t.code r
  rw [judge_eq, judge_eq, hL, hB, hF]
  cases refusedLive t base s a
  · cases backedOk t base s a
    · simp
    · have hn : refusal t base s a = refuser (t.idsOf a)
          (viewOf t s (t.idsOf a) (polOf t base s a).agents) (openFor t s) (polOf t base s a)
          (levelAt t s (nowOf t s a) (t.idsOf a)) t.code := rfl
      rcases hG with h | h
      · left; rw [h, ← hn]
      · right; rw [h]; simp
  · simp

/-- Law 13, second half of `aStoredRuleCanOnlyRefuse`: giving the base one more
global rule leaves the verdict as it was or turns it into a refusal in a
rule's name. Through the contract: yes (`judge_eq`, `refuser_eq`,
`refuser_none_iff`'s parts). -/
theorem aStoredRuleCanOnlyRefuse_global : ∀ (b : BaseRecord) (l : Line) (a : Act) (r : Rule),
    Machine.Laws.nextActAt Table.v5 b l a →
    judge Table.v5 (b.map (fun p => { p with globalRules := r :: p.globalRules })) l.state a =
        judge Table.v5 b l.state a ∨
      judge Table.v5 (b.map (fun p => { p with globalRules := r :: p.globalRules })) l.state a =
        .refused .rule :=
  fun b l a r _ => judge_global Table.v5 b l.state a r

/-! ## aRuleRefusesOnlyARowOfItsOwnPart -/

/-- Laws 13, 19, 36, 39. Through the contract: yes (`judge_refused_rule_iff`,
`refuser_rule_iff`, `Backed_placed`, `Backed_starts`, `startBacked_hangs`). -/
theorem aRuleRefusesOnlyARowOfItsOwnPart : Machine.Laws.aRuleRefusesOnlyARowOfItsOwnPart := by
  intro b l a _ hj
  obtain ⟨hl, hB, hr⟩ := judge_refused_rule_iff.mp hj
  have hrh := refusal_rule_hit hr
  obtain ⟨_, st', hst', hk', hor⟩ := ruleObjects_unfold.mp hrh
  obtain ⟨st, hst, j, hjj⟩ := v5_starts_to a hst'
  have hh : st'.hangs = false := by
    cases hg : st'.hangs with
    | false => rfl
    | true =>
      have := startBacked_hangs (Backed_starts hB st' hst') hg
      rw [hk'] at this
      rw [hrow_lasts] at this
      cases this
  have hn := row_in_part (Backed_placed hB) hst' hk' hh
  rw [idsOf_place] at hn
  subst hjj
  refine ⟨hn, st, hst, hk', ?_⟩
  rw [viewOf_rows, viewOf_rules] at hor
  rcases hor with ⟨r, hr, ho⟩ | ⟨r, hr, ho⟩
  · rcases mem_rulesOf hr with ⟨it, hit, hik, hip, hil, hrp⟩ | ⟨hm, hany⟩
    · exact Or.inl ⟨it, hit, r, hik, hip, hil, hrp, ho⟩
    · refine Or.inr (Or.inl ⟨?_, ?_⟩)
      · intro it hit hkind hpl hlat r' hp
        exact hany it hit hkind hpl hlat r' hp
      · rw [hm] at ho; exact ho
  · refine Or.inr (Or.inr ⟨r, ?_, ?_⟩)
    · rw [polOf_v5_globalRules] at hr; exact hr
    · exact ho

/-! ## aRuleReadsItsPartThroughWhatTheSenderMaySee -/

def dummyItem (st : Start) (rep : Option Machine.Id) : Item :=
  { id := st.id, kind := st.kind, holder := st.holder, payload := st.payload, slot := st.slot,
    src := st.src, hangs := st.hangs, replaces := rep, place := .fixed }

theorem rule_none_says (r : Rule) (st : Start) (v : RowVal) (d : Option Nat)
    (hp : st.payload = .body (.row v d))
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

theorem part3 : ∀ (r : Rule) (st : Start) (v : RowVal) (d : Option Nat) (b : Option Machine.Id)
    (rs : List Item),
    st.payload = .body (.row v d) →
    r.objects Table.v5.code.rulesBySee st (some rs) = r.says st v rs ∧
    (r.reads st = true → r.objects Table.v5.code.rulesBySee st none = true) ∧
    (r.reads st = false →
      r.objects Table.v5.code.rulesBySee st none =
        r.objects Table.v5.code.rulesBySee st (some rs)) ∧
    (r.actOnly = true → r.reads st = false) ∧
    (r.objects Table.v5.code.rulesBySee st none = true → ∃ rs', r.says st v rs' = true) := by
  intro r st v d b rs hp
  have hbs : Table.v5.code.rulesBySee = true := rfl
  rw [hbs]
  refine ⟨?_, ?_, ?_, ?_, rule_none_says r st v d hp⟩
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

theorem part4 : ∀ (b : BaseRecord) (l : Line) (a : Act) (st : Start),
    Machine.Laws.nextActAt Table.v5 b l a → st ∈ a.starts → st.kind = .row →
    ((∃ it ∈ l.state.started, ∃ r, it.kind = .rule ∧ it.place = a.place ∧
        isLatest l.state.started it = true ∧ it.payload = .body (.rule r) ∧
        r.objects true st (Machine.Laws.StoredCode.rowsNamed l.state a) = true) ∨
      (∃ r ∈ (b.at (judgingPoint Table.v5 l.state a).base).globalRules,
        r.objects true st none = true)) →
    judge Table.v5 b l.state a ≠ .taken := by
  intro b l a st _ hst hk hor htaken
  have hpay : ∃ v d, st.payload = .body (.row v d) := by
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
      | row v d => intro _; exact ⟨v, d, rfl⟩
      | _ => intro h; simp at h
    | _ => intro h; simp at h
  obtain ⟨v, d, hp⟩ := hpay
  obtain ⟨st', hst', j, hj⟩ := v5_starts_of a hst
  have hnh := refusal_none_noHit (judge_taken_refusal htaken)
  have hlev : 3 ≤ levelAt Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a) :=
    level_ge3 Table.v5 hrow_level _ _ _ st' hst' (by rw [hj]; exact hk) v d
      (by rw [hj]; exact hp)
  have hhit : ruleObjects (Table.v5.idsOf a)
      (viewOf Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents)
      (polOf Table.v5 b l.state a)
      (levelAt Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a))
      Table.v5.code = true := by
    rw [ruleObjects_unfold]
    refine ⟨hlev, st', hst', by rw [hj]; exact hk, ?_⟩
    rw [viewOf_rows, viewOf_rules]
    rcases hor with ⟨it, hit, r, hik, hip, hil, hrp, ho⟩ | ⟨r, hr, ho⟩
    · exact Or.inl ⟨r, rulesOf_of_stored hit hik hip hil hrp, by rw [hj, objects_id]; exact ho⟩
    · refine Or.inr ⟨r, ?_, ?_⟩
      · rw [polOf_v5_globalRules]; exact hr
      · rw [hj, objects_id]; exact ho
  rw [hhit] at hnh
  cases hnh

theorem part5 : ∀ (b : BaseRecord) (l : Line) (a : Act), Machine.Laws.nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .refused .rule →
    ∃ st ∈ a.starts, st.kind = .row ∧
      ((∃ r ∈ rulesOf Table.v5 l.state a.place,
          r.objects Table.v5.code.rulesBySee st (Machine.Laws.StoredCode.rowsNamed l.state a) =
            true) ∨
        (∃ r ∈ (b.at (judgingPoint Table.v5 l.state a).base).globalRules,
          r.objects Table.v5.code.rulesBySee st none = true)) := by
  intro b l a _ hj
  have hr := refusal_rule_hit (judge_refused_rule_iff.mp hj).2.2
  obtain ⟨_, st', hst', hk', hor⟩ := ruleObjects_unfold.mp hr
  obtain ⟨st, hst, j, hjj⟩ := v5_starts_to a hst'
  subst hjj
  refine ⟨st, hst, hk', ?_⟩
  rw [viewOf_rows, viewOf_rules] at hor
  rcases hor with ⟨r, hr, ho⟩ | ⟨r, hr, ho⟩
  · exact Or.inl ⟨r, hr, ho⟩
  · refine Or.inr ⟨r, ?_, ho⟩
    rw [polOf_v5_globalRules] at hr; exact hr

/-- A named right that is no longer standing makes the act not live. -/
theorem part6 : ∀ (b : BaseRecord) (l : Line) (a : Act), Machine.Laws.nextActAt Table.v5 b l a →
    (Machine.Laws.StoredCode.rowsNamed l.state a).isSome = true →
    maySee l.state a.sender.who a.place = false →
    (∃ st ∈ a.starts, st.kind = .row ∧
      ∃ r ∈ rulesOf Table.v5 l.state a.place, r.reads st = true) →
    ∃ w, judge Table.v5 b l.state a = .refused w ∧ w ≠ .rule := by
  intro b l a _ hsome hsee _
  refine ⟨.live, ?_, by decide⟩
  rw [judge_refused_live_iff]
  refine Classical.byContradiction fun hne => ?_
  have hf : refusedLive Table.v5 b l.state a = false := by simpa using hne
  have hlive := (refusedLive_eq_false_iff.mp hf).1
  have hany : ((stood a l.state.started).any
      (fun it => (rightNow l.state.started it a.place).any seesPart)) = true := by
    refine Classical.byContradiction fun hh => ?_
    unfold Machine.Laws.StoredCode.rowsNamed State.rowsFor at hsome
    simp [hh] at hsome
  obtain ⟨it, hit, hsp⟩ := List.any_eq_true.1 hany
  obtain ⟨hfm, hholder⟩ := List.mem_filter.1 hit
  obtain ⟨i, hi, hfind⟩ := List.mem_filterMap.1 hfm
  have h4 := (liveWith_iff.mp hlive).2.2.2.1 i (by rw [idsOf_standsOn]; exact hi)
  have hfind' : find l.state.started i = some it := hfind
  have hst : stands l.state.started l.state.ended i = true := by
    rcases h4 with h4 | h4
    · simp [hfind'] at h4
    · simp only [Bool.and_eq_true] at h4
      exact h4.1.1
  have hid : it.id = i := by
    have := List.find?_some hfind
    simpa using this
  have hmem : it ∈ l.state.started := List.mem_of_find?_eq_some hfind
  have hholder' : (it.holder == a.sender.who || it.holder == .everyone) = true := by
    simp only [Item.heldBy, Bool.or_eq_true, Bool.and_eq_true] at hholder ⊢
    rcases hholder with h | ⟨h, _⟩
    · exact Or.inl h
    · exact Or.inr h
  have hsee' : maySee l.state a.sender.who a.place = true := by
    unfold maySee
    refine List.any_eq_true.2 ⟨it, hmem, ?_⟩
    simp only [Bool.and_eq_true]
    refine ⟨⟨hholder', hsp⟩, ?_⟩
    rw [hid]; exact hst
  rw [hsee] at hsee'
  cases hsee'

/-- Law 13, read with law 59. Through the contract: yes for parts (4) to (6)
(`judge_taken_refusal`, `judge_refused_rule_iff`, `refusal`'s `refuser_*_iff`,
`judge_refused_live_iff`, `refusedLive_eq_false_iff`, `liveWith_iff`); parts
(1) to (3) are definitions (no). -/
theorem aRuleReadsItsPartThroughWhatTheSenderMaySee :
    Machine.Laws.aRuleReadsItsPartThroughWhatTheSenderMaySee :=
  ⟨rfl, fun _ _ _ ag _ => viewOf_rows Table.v5 _ _ ag, part3, part4, part5, part6⟩

end Machine.Proofs.Ed4.C_StoredCode
