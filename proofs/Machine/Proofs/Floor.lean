import Machine.Proofs.Chains
import Machine.Pairs

/-!
# Item 4: the floor

The six statements of `MACHINE.md` §16 item 4: what nothing may refuse, the
level-0 lemma, and one counterexample for each hypothesis it would not hold
without. The counterexamples are the histories of `Machine/Pairs.lean`.
-/

namespace Machine.Proofs
open Machine

/-! ## Levels -/

theorem le_foldl_max : ∀ (ns : List Nat) (k : Nat),
    k ≤ ns.foldl max k ∧ ∀ n ∈ ns, n ≤ ns.foldl max k
  | [], k => ⟨Nat.le_refl k, fun _ h => by cases h⟩
  | m :: ns, k => by
    obtain ⟨h1, h2⟩ := le_foldl_max ns (max k m)
    rw [List.foldl_cons]
    refine ⟨Nat.le_trans (Nat.le_max_left k m) h1, fun n hn => ?_⟩
    rcases List.mem_cons.1 hn with rfl | hn
    · exact Nat.le_trans (Nat.le_max_right k n) h1
    · exact h2 n hn

theorem le_maxOf {ns : List Nat} {n : Nat} (h : n ∈ ns) : n ≤ maxOf ns :=
  (le_foldl_max ns 0).2 n h

/-- The level of an act is at least that of each thing it starts. -/
theorem start_level {t : Table} {started : List Item} {a : Act} {st : Start} {n : Nat}
    (hst : st ∈ a.starts) (hl : (t.entry st.kind).level = .is n) : n ≤ a.level t started := by
  refine le_maxOf (List.mem_append_left _ (List.mem_map.2 ⟨st, hst, ?_⟩))
  simp [hl]

/-- The level of an act is at least that of each thing it ends. -/
theorem end_level {t : Table} {started : List Item} {a : Act} {e : Id}
    (he : e ∈ a.ends) : endLevel t started e ≤ a.level t started :=
  le_maxOf (List.mem_append_right _ (List.mem_map.2 ⟨e, he, rfl⟩))

theorem entry_owner {t : Table} (ht : t ∈ [Table.machine, Table.page]) :
    (t.entry .ownerState).level = .is 1 ∧ (t.entry .ownership).level = .is 1 ∧
      (t.entry .ownership).endLevel = 1 ∧ t.countHeld = false := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl <;> exact ⟨rfl, rfl, rfl, rfl⟩

/-! ## The refusers, taken apart -/

theorem ite_some_none {α : Type} {c : Prop} [Decidable c] {x : α} {e : Option α} :
    (if c then some x else e) = none ↔ ¬ c ∧ e = none := by
  split <;> simp [*]

/-- Whether a rule of the part or of the base refuses a row of the act. -/
def ruled (a : Act) (v : View) (pol : Policy) : Bool :=
  a.starts.any (fun st =>
    st.kind == .row &&
      (match st.payload with
       | .body (.row val _ _) => (v.rules ++ pol.globalRules).any (fun r => r.refuses val v.rows)
       | _ => false))

/-- The owner states that the code checks. -/
def checkedStates (c : Code) (a : Act) : List OwnerState :=
  if c.eachStart then statesOf a else (startsState a).toList

/-- Law 16 on each owner the act adds. -/
def addsOwners (c : Code) (a : Act) (o : Open) (pol : Policy) : Bool :=
  a.starts.all (fun st =>
    st.kind != .ownership ||
      (match st.holder with
       | .person p =>
         pol.signedIn.contains p &&
           (!(o == .base || (checkedStates c a).any (·.signatures)) ||
             pol.keys.any (fun k => k.1 == p))
       | _ => false))

theorem refuser_none_iff {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat}
    {c : Code} : refuser a v o pol level c = none ↔
      a.starts.length + a.ends.length + a.standsOn.length ≤ c.maxAct ∧
      (c.eachStart = true → oncePerSlot a = true) ∧
      (checkedStates c a).all (lawfulState c) = true ∧
      addsOwners c a o pol = true ∧
      (o = .closed → level = 0) ∧
      (2 ≤ level → ∀ n, limitInForce v.limit pol.cap = some n → v.count + a.starts.length ≤ n) ∧
      (3 ≤ level → ruled a v pol = false) := by
  have e : refuser a v o pol level c =
      if c.maxAct < a.starts.length + a.ends.length + a.standsOn.length then some .code
      else if c.eachStart && !oncePerSlot a then some .code
      else if !(checkedStates c a).all (lawfulState c) then some .code
      else if !addsOwners c a o pol then some .code
      else if o == .closed && 1 ≤ level then some .close
      else if 2 ≤ level &&
          (match limitInForce v.limit pol.cap with
           | some n => n < v.count + a.starts.length
           | none => false) then some .limit
      else if 3 ≤ level && ruled a v pol then some .rule
      else none := rfl
  rw [e]
  simp only [ite_some_none, Nat.not_lt]
  refine and_congr Iff.rfl (and_congr (by simp) (and_congr (by simp) (and_congr (by simp)
    (and_congr ?_ (and_congr ?_ (by simp))))))
  · by_cases ho : o = .closed <;> by_cases hl : level = 0 <;> simp [ho, hl] <;> omega
  · cases limitInForce v.limit pol.cap <;> simp

/-! ## Must take -/

theorem no_owner_start {t : Table} (ht : t ∈ [Table.machine, Table.page])
    {started : List Item} {a : Act} (h : a.level t started = 0) :
    ∀ st ∈ a.starts, st.kind ≠ .ownerState ∧ st.kind ≠ .ownership := by
  obtain ⟨e1, e2, -, -⟩ := entry_owner ht
  intro st hst
  constructor <;> intro hk
  · have := start_level (t := t) (started := started) hst (by rw [hk]; exact e1)
    omega
  · have := start_level (t := t) (started := started) hst (by rw [hk]; exact e2)
    omega

/-- Every kind that sits in a slot has a level of at least 1. -/
theorem no_slot_start {t : Table} (ht : t ∈ [Table.machine, Table.page])
    {started : List Item} {ended : List Id} {now : Stamp} {si : SignIns} {a : Act}
    (h : a.level t started = 0) (hb : Backed a started ended now si t = true) :
    ∀ st ∈ a.starts, st.slot = none := by
  intro st hst
  have h' := (backed_parts hb).2.1 st hst
  simp only [startBacked, Bool.and_eq_true] at h'
  have h2 := h'.1.1.1.2
  cases hs : st.slot with
  | none => rfl
  | some sl =>
    have hl : (t.entry st.kind).lasts = .untilReplaced := by
      cases hc : (t.entry st.kind).lasts <;> simp [hc, hs] at h2 ⊢
    have key : (t.entry st.kind).lasts = .untilReplaced →
        (t.entry st.kind).level = .is 1 ∨ (t.entry st.kind).level = .is 3 := by
      simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
      rcases ht with rfl | rfl <;> cases st.kind <;> decide
    rcases key hl with hk | hk <;>
      have := start_level (started := started) hst hk <;> omega

/-- Laws 19, 20, 21. -/
theorem mustTake : Machine.mustTake := by
  intro t ht base s a h1 h2 h3 h4
  refine judge_taken_iff.2 ⟨h1, h2, refuser_none_iff.2 ?_⟩
  have hno := no_owner_start ht h4
  refine ⟨h3, fun _ => ?_, ?_, ?_, fun _ => h4, fun h => by omega, fun h => by omega⟩
  · have : a.starts.filterMap (fun st => st.slot.map (fun sl => (st.kind, sl))) = [] := by
      rw [List.filterMap_eq_nil_iff]
      intro st hst
      rw [no_slot_start ht h4 h2 st hst]
      rfl
    unfold oncePerSlot
    rw [this]
    rfl
  · have h1 : startsState a = none := by
      unfold startsState
      rw [List.findSome?_eq_none_iff]
      intro st hst
      simp [(hno st hst).1]
    have h2 : statesOf a = [] := by
      unfold statesOf
      rw [List.filterMap_eq_nil_iff]
      intro st hst
      simp [(hno st hst).1]
    simp [checkedStates, h1, h2]
  · unfold addsOwners
    rw [List.all_eq_true]
    intro st hst
    simp [(hno st hst).2]

/-! ## The level-0 lemma

Where fewer ids are ended, every check that passed still passes. The one that
could turn is the account of seats in an owner act, and it reads only
ownerships, which no act of level 0 ends. -/

theorem live_of_more_ended {m : Stale} {a : Act} {started : List Item} {ended es : List Id}
    (h : liveWith m a started (ended ++ es) = true) : liveWith m a started ended = true := by
  simp only [liveWith, Bool.and_eq_true, List.all_eq_true] at h ⊢
  obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := h
  refine ⟨⟨⟨⟨h1, h2⟩, fun e he => ⟨(h3 e he).1, ?_⟩⟩, fun i hi => stands_of_more_ended (h4 i hi)⟩,
    h5⟩
  have := (h3 e he).2
  simp only [Bool.not_eq_true', List.contains_eq_mem, List.mem_append, decide_eq_false_iff_not,
    not_or] at this ⊢
  exact this.1

theorem seatsAccount_eq {a : Act} {started : List Item} {ended es : List Id} {os : OwnerState}
    (h : ∀ it ∈ started, it.kind = .ownership → it.id ∉ es) :
    seatsAccount a started (ended ++ es) os = seatsAccount a started ended os := by
  have : started.filter (fun it => it.kind == .ownership && !(ended ++ es).contains it.id) =
      started.filter (fun it => it.kind == .ownership && !ended.contains it.id) := by
    refine List.filter_congr fun it hit => ?_
    by_cases hk : it.kind = .ownership
    · have := h it hit hk
      simp [hk, this]
    · simp [beq_eq_false_iff_ne.2 hk]
  simp only [seatsAccount, this]

theorem startBacked_eq {t : Table} {a : Act} {started : List Item} {ended es : List Id}
    {now : Stamp} {si : SignIns} {st : Start}
    (h : ∀ it ∈ started, it.kind = .ownership → it.id ∉ es) :
    startBacked t a started (ended ++ es) now si st = startBacked t a started ended now si st := by
  have : payloadOk t a started (ended ++ es) si st = payloadOk t a started ended si st := by
    unfold payloadOk
    split <;> first | rfl | exact seatsAccount_eq h
  simp only [startBacked, this]

theorem endBacked_of_more_ended {t : Table} {a : Act} {started : List Item}
    {ended es : List Id} {now : Stamp} {e : Id}
    (h : endBacked t a started (ended ++ es) now e = true) :
    endBacked t a started ended now e = true := by
  unfold endBacked at h ⊢
  cases hf : find started e with
  | none => simp [hf] at h
  | some it =>
    simp only [hf] at h ⊢
    obtain ⟨en, hen, h'⟩ := List.any_eq_true.1 h
    refine List.any_eq_true.2 ⟨en, hen, ?_⟩
    cases en with
    | giverById =>
      simp only [Option.any_eq_true, Bool.and_eq_true] at h' ⊢
      obtain ⟨g, hg, h1, h2⟩ := h'
      exact ⟨g, hg, h1, stands_of_more_ended h2⟩
    | giverByName =>
      simp only [Bool.and_eq_true, List.any_eq_true] at h' ⊢
      obtain ⟨h1, r, hr, ⟨h2, h3⟩, h4⟩ := h'
      exact ⟨h1, r, hr, ⟨h2, stands_of_more_ended h3⟩, h4⟩
    | _ => exact h'

theorem backed_of_more_ended {t : Table} {a : Act} {started : List Item} {ended es : List Id}
    {now : Stamp} {si : SignIns}
    (hown : ∀ it ∈ started, it.kind = .ownership → it.id ∉ es)
    (h : Backed a started (ended ++ es) now si t = true) :
    Backed a started ended now si t = true := by
  simp only [Backed, Bool.and_eq_true, List.all_eq_true (l := a.starts),
    List.all_eq_true (l := a.ends)] at h ⊢
  obtain ⟨⟨h1, h2⟩, h3⟩ := h
  refine ⟨⟨h1, fun st hst => ?_⟩, fun e he => endBacked_of_more_ended (h3 e he)⟩
  rw [← startBacked_eq (es := es) hown]
  exact h2 st hst

theorem maySee_of_more_ended {started : List Item} {ended es : List Id}
    {r r' : List (Place × Stamp)} {who : Party} {pl : Place}
    (h : maySee ⟨started, ended ++ es, r'⟩ who pl = true) :
    maySee ⟨started, ended, r⟩ who pl = true := by
  simp only [maySee, List.any_eq_true, Bool.and_eq_true] at h ⊢
  obtain ⟨it, hit, h1, h2⟩ := h
  exact ⟨it, hit, h1, stands_of_more_ended h2⟩

/-- A rule that does not refuse a sender who cannot see the part does not
refuse her when she can. -/
theorem refuses_of_blind {r : Rule} {v : RowVal} {rows : Option (List Item)}
    (h : r.refuses v none = false) : r.refuses v rows = false := by
  cases r with
  | valueAtMost n => exact h
  | rowsAtMost n => simp [Rule.refuses] at h

theorem ruled_of_blind {a : Act} {v v' : View} {pol : Policy} (hr : v.rules = v'.rules)
    (hrows : v'.rows = v.rows ∨ v'.rows = none) (h : ruled a v' pol = false) :
    ruled a v pol = false := by
  rcases hrows with hrows | hrows
  · rw [← h]
    simp only [ruled, hr, hrows]
  · simp only [ruled, List.any_eq_false] at h ⊢
    intro st hst
    have := h st hst
    cases hp : st.payload with
    | names _ => simp
    | body b =>
      cases b with
      | row val _ _ =>
        simp only [hp, Bool.and_eq_true, not_and, Bool.not_eq_true, List.any_eq_false] at this ⊢
        intro hk r hrm
        rw [hr] at hrm
        have := this hk r hrm
        rw [hrows] at this
        exact refuses_of_blind this
      | _ => simp

/-- Laws 19, 20. -/
theorem theLevelZeroLemma : Machine.theLevelZeroLemma := by
  intro t ht base s e a hsound hes hlev hje hjp hna hja
  apply hna
  obtain ⟨-, -, e3, e4⟩ := entry_owner ht
  obtain ⟨hd, -, -, -⟩ := sound_parts hsound
  -- the state after the end
  obtain ⟨r, hs'⟩ : ∃ r, (step t base s e).1 = ⟨s.started, s.ended ++ e.ends, r⟩ := by
    rw [step_taken hje]
    exact ⟨_, by simp only [State.take, hes, List.map_nil, List.append_nil]; rfl⟩
  have hown : ∀ it ∈ s.started, it.kind = .ownership → it.id ∉ e.ends := by
    intro it hit hk he
    have h := end_level (t := t) (started := s.started) he
    rw [hlev, endLevel, find_of_mem hd hit] at h
    simp only [hk, e3] at h
    omega
  obtain ⟨hl, hb, hr⟩ := judge_taken hja
  have hsi : signInsFor t base (step t base s e).1 a = signInsFor t base s a := by
    simp only [signInsFor, hjp]
  rw [hsi, hjp] at hb
  rw [hjp] at hr
  rw [hs'] at hl hb hr
  refine judge_taken_iff.2 ⟨live_of_more_ended hl, backed_of_more_ended hown hb, ?_⟩
  rw [refuser_none_iff] at hr ⊢
  obtain ⟨r1, r0, r2, r3, r4, r5, r6⟩ := hr
  have hopen : openOf ⟨s.started, s.ended ++ e.ends, r⟩ = openOf s ∨
      (openOf ⟨s.started, s.ended ++ e.ends, r⟩ = .closed ∧ openOf s = .open) := by
    unfold openOf
    cases s.started.find? (fun it => it.kind == .lane) with
    | none => exact .inl rfl
    | some it => by_cases h1 : it.id ∈ s.ended <;> by_cases h2 : it.id ∈ e.ends <;> simp [h1, h2]
  refine ⟨r1, r0, r2, ?_, ?_, ?_, ?_⟩
  · rcases hopen with h | ⟨h, h'⟩
    · rw [h] at r3; exact r3
    · rw [h] at r3; rw [h']; exact r3
  · intro hc
    rcases hopen with h | ⟨h, h'⟩
    · exact r4 (h.trans hc)
    · exact r4 h
  · intro h2 n hn
    have := r5 h2 n hn
    simpa [viewOf, countFor, e4] using this
  · intro h3
    refine ruled_of_blind ?_ ?_ (r6 h3)
    · rfl
    · cases hm : maySee ⟨s.started, s.ended ++ e.ends, r⟩ a.sender.who a.place with
      | false => right; simp [viewOf, hm]
      | true =>
        left
        have : maySee s a.sender.who a.place = true := maySee_of_more_ended hm
        simp [viewOf, hm, this]

/-! ## What the lemma does not hold without -/

open Machine.Pairs

/-- B and C sign in through way 8, which the base ends. -/
theorem levelZeroNeedsOneLine : Machine.levelZeroNeedsOneLine := by
  refine ⟨revoke, lane3t, hRevoked, removeBC [363] 10, ?_⟩
  decide +kernel

/-- A ends an old voice of her own with a later time stamp. -/
theorem levelZeroNeedsAFixedJudgingPoint : Machine.levelZeroNeedsAFixedJudgingPoint := by
  refine ⟨some 10, hClock, eClock, removeBC [363] 5, ?_⟩
  decide +kernel

/-- D ends the right she holds, and A may give another. -/
theorem levelZeroNeedsLimitsThatCountActs : Machine.levelZeroNeedsLimitsThatCountActs := by
  refine ⟨hHeld, eHeld, g4, ?_⟩
  decide +kernel

/-- D ends her own see, and is judged at her own older stamp. -/
theorem levelZeroNeedsAJudgingPointApartFromSee :
    Machine.levelZeroNeedsAJudgingPointApartFromSee := by
  refine ⟨b2, hBlind, eBlind, blindRow, ?_⟩
  decide +kernel

end Machine.Proofs
