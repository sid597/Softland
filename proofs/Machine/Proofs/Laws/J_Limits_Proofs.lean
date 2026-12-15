import Machine.Laws.J_Limits
import Machine.LawsPairs.J_Limits

/-!
# Section J (limits, laws 49 to 51): proofs against the frozen core

Proved here: `anActOverTheCeilingIsRefused`, `aSettingAboveTheCapIsKept`.
`theCodeHoldsNoLifetimeTotal`: its first two parts are proved below as
`limitRefusalIsByData` and `codeRefusalReadsNoView`; the third part (n rows
all taken, for every n) is not closed, so the statement itself is left out.
-/

namespace Machine.Proofs.Laws.JL
open Machine

/-! ## Law 49 -/

theorem judge_taken_refuser {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (hj : judge t base s a = .taken) :
    refuser a (viewOf t s a (base.at (judgingPoint t s a).base).agents) (openFor t s)
      (base.at (judgingPoint t s a).base) (levelAt t s (judgingPoint t s a) a) t.code = none := by
  unfold judge at hj
  dsimp only at hj
  generalize (if t.lanesAreMade = true then draftStanding (base.at (judgingPoint t s a).base) s a
    else []) = outside at hj
  generalize (base.at (if t.signInAtJudging = true then (judgingPoint t s a).base
    else a.stamp.base)).toSignIns = si at hj
  split at hj
  · cases hj
  split at hj
  · cases hj
  split at hj
  · cases hj
  · assumption

theorem anActOverTheCeilingIsRefused : Machine.Laws.anActOverTheCeilingIsRefused := by
  intro t base s a h hj
  have := judge_taken_refuser hj
  unfold refuser at this
  simp only [h, ite_true] at this
  cases this

/-! ## Law 50 -/

theorem at_single (P : Policy) (n : Nat) : BaseRecord.at [P] n = P := by
  simp [BaseRecord.at]

theorem judge_single (t : Table) (ht : t.signInAtJudging = true) (base : BaseRecord) (s : State)
    (a : Act) : judge t base s a = judge t [base.at (judgingPoint t s a).base] s a := by
  unfold judge
  simp only [ht, ite_true, at_single]

theorem refuser_cap {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code}
    (hl : level < 2) (x : Option Nat) :
    refuser a v o pol level c = refuser a v o { pol with cap := x } level c := by
  have h2 : decide (2 ≤ level) = false := by simp; omega
  have h3 : decide (3 ≤ level) = false := by simp; omega
  have hm : mayMake { pol with cap := x } a = mayMake pol a := rfl
  simp only [refuser, h2, h3, Bool.false_and, hm]

theorem judge_cap {t : Table} {P : Policy} {s : State} {a : Act}
    (hlev : levelAt t s (judgingPoint t s a) a < 2) :
    judge t [P] s a = judge t [{ P with cap := none }] s a := by
  have h1 := refuser_cap (a := a) (v := viewOf t s a P.agents) (o := openFor t s) (pol := P)
    (c := t.code) hlev none
  unfold judge
  simp only [at_single]
  rw [h1]
  rfl

theorem foldl_max_le : ∀ (ns : List Nat) (k b : Nat), k ≤ b → (∀ n ∈ ns, n ≤ b) →
    ns.foldl max k ≤ b
  | [], _, _, hk, _ => hk
  | m :: ns, k, b, hk, h => by
    rw [List.foldl_cons]
    exact foldl_max_le ns _ b (Nat.max_le.2 ⟨hk, h m (List.mem_cons_self ..)⟩)
      (fun n hn => h n (List.mem_cons_of_mem _ hn))

theorem limit_acts_level {s : State} {a : Act} (hk : ∀ st ∈ a.starts, st.kind = .limit)
    (he : a.ends = []) :
    levelAt Table.v3 s (judgingPoint Table.v3 s a) a < 2 := by
  unfold levelAt
  split
  · omega
  · have : a.level Table.v3 s.started ≤ 1 := by
      unfold Act.level maxOf
      rw [he]
      refine foldl_max_le _ 0 1 (by omega) (fun n hn => ?_)
      simp only [List.map_nil, List.append_nil, List.mem_map] at hn
      obtain ⟨st, hst, rfl⟩ := hn
      rw [hk st hst]
      exact Nat.le_refl _
    omega

theorem cap_free (base base' : BaseRecord) (s : State) (a : Act)
    (hk : ∀ st ∈ a.starts, st.kind = .limit) (he : a.ends = [])
    (hpol : { policyFor base s a with cap := none } = { policyFor base' s a with cap := none }) :
    judge Table.v3 base s a = judge Table.v3 base' s a := by
  have hl := limit_acts_level (s := s) hk he
  rw [judge_single Table.v3 rfl base, judge_single Table.v3 rfl base',
    judge_cap hl, judge_cap (P := base'.at (judgingPoint Table.v3 s a).base) hl]
  exact congrArg (fun p => judge Table.v3 [p] s a) hpol

/-! ### Kept -/

def takeItem (a : Act) (now : Stamp) (root : Party) (st : Start) : Item :=
  { toStartOf := st, place := a.place, stamp := now, root := root,
    giver := if isPermission st.kind then some a.sender.who else none,
    givenFrom := if isPermission st.kind && !st.hangs then st.src else none,
    lentFrom := if isPermission st.kind && st.hangs then st.src else none }

theorem takeItem_kind (a : Act) (now : Stamp) (root : Party) (st : Start) :
    (takeItem a now root st).kind = st.kind := rfl
theorem takeItem_place (a : Act) (now : Stamp) (root : Party) (st : Start) :
    (takeItem a now root st).place = a.place := rfl
theorem takeItem_payload (a : Act) (now : Stamp) (root : Party) (st : Start) :
    (takeItem a now root st).payload = st.payload := rfl
theorem take_started (s : State) (a : Act) (now : Stamp) (root : Party) :
    (s.take a now root).started = s.started ++ a.starts.map (takeItem a now root) := rfl

theorem limitOf_take_same (s : State) (a : Act) (now : Stamp) (root : Party) (pl : Place)
    (hno : ∀ st ∈ a.starts, ¬ (st.kind = .limit ∧ a.place = pl)) :
    (s.take a now root).limitOf pl = s.limitOf pl := by
  unfold State.limitOf
  rw [take_started]
  simp only [List.filter_append, List.getLast?_append]
  have : (List.filter (fun it => it.kind == .limit && it.place == pl)
      (a.starts.map (takeItem a now root))) = [] := by
    rw [List.filter_eq_nil_iff]
    intro it hit
    simp only [List.mem_map] at hit
    obtain ⟨st, hst, rfl⟩ := hit
    have := hno st hst
    simp only [Bool.and_eq_true, beq_iff_eq, not_and, takeItem_kind, takeItem_place]
    intro h1 h2
    exact this ⟨h1, h2⟩
  rw [this]
  simp

theorem limitOf_take_set (s : State) (a : Act) (now : Stamp) (root : Party) (n : Nat)
    (hk : ∀ st ∈ a.starts, st.kind = .limit)
    (hn : a.starts.getLast?.map (·.payload) = some (.body (.num n))) :
    (s.take a now root).limitOf a.place = some n := by
  unfold State.limitOf
  rw [take_started]
  simp only [List.filter_append, List.getLast?_append]
  have hall : (List.filter (fun it => it.kind == .limit && it.place == a.place)
      (a.starts.map (takeItem a now root))) =
      (a.starts.map (takeItem a now root)) := by
    rw [List.filter_eq_self]
    intro it hit
    simp only [List.mem_map] at hit
    obtain ⟨st, hst, rfl⟩ := hit
    simp [hk st hst, takeItem_kind, takeItem_place]
  rw [hall]
  obtain ⟨st, hst, hp⟩ : ∃ st, a.starts.getLast? = some st ∧ st.payload = .body (.num n) := by
    cases hl : a.starts.getLast? with
    | none => rw [hl] at hn; simp at hn
    | some st => rw [hl] at hn; simp at hn; exact ⟨st, rfl, hn⟩
  rw [List.getLast?_map, hst]
  simp [numOf, takeItem_payload, hp]

theorem limitOf_line_step (t : Table) (base : BaseRecord) (l : Line) (a : Act) (pl : Place)
    (hno : a.place = pl → ∀ st ∈ a.starts, st.kind ≠ .limit) :
    (l.step t base a).state.limitOf pl = l.state.limitOf pl := by
  unfold Line.step
  cases hans : l.answer t base a with
  | judged v =>
    simp only
    split
    · exact limitOf_take_same _ _ _ _ _ (fun st hst h => hno h.2 st hst h.1)
    · rfl
  | again v => rfl
  | used => rfl

theorem limitOf_run (t : Table) (base : BaseRecord) (pl : Place) :
    ∀ (h : List Act) (l : Line),
      (∀ a' ∈ h, a'.place = pl → ∀ st ∈ a'.starts, st.kind ≠ .limit) →
      ((h.foldl (Line.step t base) l).state.limitOf pl = l.state.limitOf pl)
  | [], l, _ => rfl
  | a :: h, l, hh => by
    rw [List.foldl_cons, limitOf_run t base pl h _ (fun a' ha' => hh a' (List.mem_cons_of_mem _ ha'))]
    exact limitOf_line_step t base l a pl (hh a (List.mem_cons_self ..))

theorem aSettingAboveTheCapIsKept : Machine.Laws.aSettingAboveTheCapIsKept := by
  refine ⟨⟨rfl, rfl⟩, ?_, ?_, ?_⟩
  · intro base base' s a hk he hpol
    exact cap_free base base' s a hk he hpol
  · intro base s a n h hk hn hj hh
    have hs : (step Table.v3 base s a).1 =
        s.take a (judgingPoint Table.v3 s a) (actRoot a s.started (base.at (judgingPoint Table.v3 s a).base).agents) := by
      simp [step, hj]
    unfold run
    rw [limitOf_run _ _ _ h _ hh, hs]
    exact limitOf_take_set _ _ _ _ _ hk hn
  · intro c n hcn
    refine ⟨Machine.LawsPairs.capC c, Machine.Pairs.lane3, Machine.LawsPairs.limitN n, 5, ?_⟩
    refine ⟨rfl, ?_, rfl, rfl, rfl, ?_, rfl, ?_⟩
    · have h : ownsLive Machine.Pairs.lane3 (Machine.LawsPairs.limitN 0) := by
        unfold ownsLive; decide +kernel
      exact h
    · intro st hst
      have hst : st ∈ (Machine.LawsPairs.limitN n).starts := hst
      simp only [Machine.LawsPairs.limitN, Machine.Pairs.control, List.mem_singleton] at hst
      subst hst
      rfl
    · rfl

/-! ## Laws 36, 50, 51 -/

theorem limitInForce_spec {l c : Option Nat} {n : Nat} (h : limitInForce l c = some n) :
    (l = some n ∨ c = some n) ∧ (∀ m, l = some m → n ≤ m) ∧ (∀ m, c = some m → n ≤ m) := by
  rcases l with _ | x <;> rcases c with _ | y <;> simp only [limitInForce] at h
  · cases h
  · cases h; exact ⟨.inr rfl, by simp, by simp⟩
  · cases h; exact ⟨.inl rfl, by simp, by simp⟩
  · cases h
    refine ⟨?_, ?_, ?_⟩
    · by_cases hxy : x ≤ y
      · left; simp [Nat.min_eq_left hxy]
      · right; simp [Nat.min_eq_right (by omega : y ≤ x)]
    · intro m hm; cases hm; exact Nat.min_le_left _ _
    · intro m hm; cases hm; exact Nat.min_le_right _ _

/-- What a refusal in a limit's name says. -/
theorem refuser_limit {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code}
    (h : refuser a v o pol level c = some .limit) :
    ∃ n, limitInForce v.limit pol.cap = some n ∧ n < v.count + a.starts.length := by
  unfold refuser at h
  dsimp only at h
  cases hl : limitInForce v.limit pol.cap with
  | none =>
    exfalso
    rw [hl] at h
    revert h
    simp only [Bool.and_false, Bool.false_eq_true, ite_false]
    repeat' split
    all_goals simp
  | some n =>
    refine ⟨n, rfl, Classical.byContradiction fun hlt => ?_⟩
    rw [hl] at h
    revert h
    simp only [hlt, decide_false, Bool.and_false, Bool.false_eq_true, ite_false]
    repeat' split
    all_goals simp

theorem filter_length_mono {α : Type} (p q : α → Bool) (h : ∀ x, p x = true → q x = true) :
    ∀ L : List α, (L.filter p).length ≤ (L.filter q).length
  | [] => by simp
  | x :: xs => by
    have ih := filter_length_mono p q h xs
    simp only [List.filter_cons]
    cases hp : p x
    · cases hq : q x <;> simp <;> omega
    · have := h x hp; simp [this]; omega

theorem count_le (t : Table) (s : State) (a : Act) (ag : List (Nat × Nat)) :
    countFor t s a ag ≤ (s.started.filter (fun it => it.place == a.place)).length := by
  unfold countFor
  refine filter_length_mono _ _ (fun x hx => ?_) s.started
  simp only [Bool.and_eq_true] at hx
  exact hx.1.1.1

theorem judge_refused_limit {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v3 base s a = .refused .limit) :
    refuser a (viewOf Table.v3 s a (base.at (judgingPoint Table.v3 s a).base).agents)
      (openFor Table.v3 s) (base.at (judgingPoint Table.v3 s a).base)
      (levelAt Table.v3 s (judgingPoint Table.v3 s a) a) Table.v3.code = some .limit := by
  unfold judge at hj
  dsimp only at hj
  generalize (if Table.v3.lanesAreMade = true then
    draftStanding (base.at (judgingPoint Table.v3 s a).base) s a else []) = outside at hj
  generalize (base.at (if Table.v3.signInAtJudging = true then (judgingPoint Table.v3 s a).base
    else a.stamp.base)).toSignIns = si at hj
  split at hj
  · cases hj
  split at hj
  · split at hj <;> cases hj
  split at hj
  · rename_i w hw; cases hj; exact hw
  · cases hj

theorem limitRefusalIsByData (base : BaseRecord) (s : State) (a : Act)
    (hj : judge Table.v3 base s a = .refused .limit) :
    ∃ n, (s.limitOf a.place = some n ∨ (policyFor base s a).cap = some n) ∧
      (∀ m, s.limitOf a.place = some m → n ≤ m) ∧
      (∀ m, (policyFor base s a).cap = some m → n ≤ m) ∧
      n < (s.started.filter (fun it => it.place == a.place)).length + a.starts.length := by
  obtain ⟨n, hl, hn⟩ := refuser_limit (judge_refused_limit hj)
  obtain ⟨h1, h2, h3⟩ := limitInForce_spec hl
  have hc := count_le Table.v3 s a (base.at (judgingPoint Table.v3 s a).base).agents
  exact ⟨n, h1, h2, h3, by
    have : (viewOf Table.v3 s a (base.at (judgingPoint Table.v3 s a).base).agents).count ≤
      (s.started.filter (fun it => it.place == a.place)).length := hc
    omega⟩

theorem codeRefusalReadsNoView (a : Act) (v v' : View) (o : Open) (pol : Policy) (level : Nat)
    (c : Code) (h : refuser a v o pol level c = some .code) :
    refuser a v' o pol level c = some .code := by
  unfold refuser at h ⊢
  dsimp only at h ⊢
  repeat' split at h
  all_goals first | (simp at h; done) | skip
  all_goals simp_all

/-- The first two parts of `theCodeHoldsNoLifetimeTotal`, together; the third
part is not closed (see `J_Limits-prove.md`). -/
theorem theCodeHoldsNoLifetimeTotal_firstTwo :
    (∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .refused .limit →
      ∃ n, (s.limitOf a.place = some n ∨ (policyFor base s a).cap = some n) ∧
        (∀ m, s.limitOf a.place = some m → n ≤ m) ∧
        (∀ m, (policyFor base s a).cap = some m → n ≤ m) ∧
        n < (s.started.filter (fun it => it.place == a.place)).length + a.starts.length) ∧
    (∀ (a : Act) (v v' : View) (o : Open) (pol : Policy) (level : Nat) (c : Code),
      refuser a v o pol level c = some .code → refuser a v' o pol level c = some .code) :=
  ⟨limitRefusalIsByData, fun a v v' o pol level c h => codeRefusalReadsNoView a v v' o pol level c h⟩

end Machine.Proofs.Laws.JL
