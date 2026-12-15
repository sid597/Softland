import Machine.Laws.J_Limits
import Machine.LawsPairs.J_Limits
import Machine.Contract

/-!
# Section J (limits, laws 49 to 51): proofs against the frozen core (run 4, tier 1)

Proved here: `anActOverTheCeilingIsRefused`; `theCodeHoldsNoLifetimeTotal_false`
(the statement is false: its first point fails at a reached line, K270); and,
of `aSettingAboveTheCapIsKept`, its points 1, 2 and 4 and of
`theCodeHoldsNoLifetimeTotal` its point 2, each as a named theorem
(`…_point1`, `…_point2`, `…_point4`). Not closed, so the statement
`aSettingAboveTheCapIsKept` itself is left out: its point 3 (the number is not
read) and its point 5 (a reached lane for every cap `c`, which needs the base's
digest of a voice compared symbolically in `c`).

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.J_Limits
open Machine Machine.Contract Machine.Laws Machine.LawsPairs.J4

/-! ## The act as the gate reads it -/

theorem madeStarts_length (x : ActId) :
    ∀ (i : Nat) (l : List Start), (madeStarts x i l).length = l.length
  | _, [] => rfl
  | i, _ :: rest => by simp [madeStarts, madeStarts_length x (i + 1) rest]

theorem madeStarts_kind (x : ActId) : ∀ (i : Nat) (l : List Start),
    (madeStarts x i l).map (·.kind) = l.map (·.kind)
  | _, [] => rfl
  | i, _ :: rest => by simp [madeStarts, madeStarts_kind x (i + 1) rest]

theorem madeStarts_payload (x : ActId) : ∀ (i : Nat) (l : List Start),
    (madeStarts x i l).map (·.payload) = l.map (·.payload)
  | _, [] => rfl
  | i, _ :: rest => by simp [madeStarts, madeStarts_payload x (i + 1) rest]

theorem idsOf_starts_length (t : Table) (a : Act) :
    (t.idsOf a).starts.length = a.starts.length := by
  unfold Table.idsOf; split
  · exact madeStarts_length _ _ _
  · rfl

theorem idsOf_starts_kind (t : Table) (a : Act) :
    (t.idsOf a).starts.map (·.kind) = a.starts.map (·.kind) := by
  unfold Table.idsOf; split
  · exact madeStarts_kind _ _ _
  · rfl

theorem idsOf_starts_payload (t : Table) (a : Act) :
    (t.idsOf a).starts.map (·.payload) = a.starts.map (·.payload) := by
  unfold Table.idsOf; split
  · exact madeStarts_payload _ _ _
  · rfl

/-! ## Law 49 (through the contract: `judge_taken_refusal`, `refuser_none_iff`) -/

theorem anActOverTheCeilingIsRefused : Machine.Laws.anActOverTheCeilingIsRefused := by
  intro t base s a h hj
  have hr := judge_taken_refusal hj
  unfold refusal at hr
  have := refuser_none_iff.mp hr
  have h0 := this.1
  unfold codeObjects at h0
  simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not, Nat.not_lt] at h0
  have := h0.1.1.1.1
  rw [idsOf_starts_length, idsOf_ends, idsOf_standsOn] at this
  omega

/-! ## Law 50: points 1, 2 and 4 -/

theorem aSettingAboveTheCapIsKept_point1 :
    (Table.v5.entry .limit).startedBy = .oneOwner ∧ (Table.v5.entry .limit).level = .is 1 :=
  ⟨rfl, rfl⟩

theorem pol_cap_eq (P P' : Policy) (h : { P with cap := none } = { P' with cap := none }) :
    P' = { P with cap := P'.cap } := by
  cases P; cases P'
  simp only [Policy.mk.injEq] at h ⊢
  obtain ⟨h1, h2, -, h4, h5, h6⟩ := h
  subst h1 h2 h4 h5 h6
  trivial

theorem draftPairs_congr (pol pol' : Policy) (h : pol.makers = pol'.makers) (s : State) (a : Act) :
    draftPairs pol s a = draftPairs pol' s a := by
  unfold draftPairs; rw [h]

theorem refuser_cap {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code}
    (hl : level < 2) (x : Option Nat) :
    refuser a v o pol level c = refuser a v o { pol with cap := x } level c := by
  have h2 : decide (2 ≤ level) = false := by simp; omega
  have h3 : decide (3 ≤ level) = false := by simp; omega
  have hm : mayMake { pol with cap := x } a = mayMake pol a := rfl
  simp only [refuser, h2, h3, Bool.false_and, hm]

/-- Through the contract's parts of the judge (`judge_eq`, `refusedLive`,
`backedOk`, `refusal`): the base's cap is read only by the limit refuser, which
reaches levels 2 and 3. -/
theorem judge_cap_congr (t : Table) (b b' : BaseRecord) (s : State) (a : Act)
    (hlev : levelAt t s (nowOf t s a) (t.idsOf a) < 2)
    (hP : { polOf t b s a with cap := none } = { polOf t b' s a with cap := none })
    (hs : siOf t b s a = siOf t b' s a) :
    judge t b s a = judge t b' s a := by
  have hq := pol_cap_eq _ _ hP
  have hmk : (polOf t b' s a).makers = (polOf t b s a).makers := by rw [hq]
  have hr : rootsOf t b s a = rootsOf t b' s a := by
    unfold rootsOf; rw [draftPairs_congr _ _ hmk.symm]
  have ho : outsideOf t b s a = outsideOf t b' s a := by unfold outsideOf; rw [hr]
  rw [judge_eq, judge_eq]
  have h1 : refusedLive t b s a = refusedLive t b' s a := by
    unfold refusedLive; rw [ho]
  have h2 : backedOk t b s a = backedOk t b' s a := by
    unfold backedOk; rw [hs, hr, ho]
  have h3 : refusal t b s a = refusal t b' s a := by
    unfold refusal
    rw [hq]
    exact refuser_cap hlev _
  rw [h1, h2, h3]

theorem foldl_max_le : ∀ (ns : List Nat) (k b : Nat), k ≤ b → (∀ n ∈ ns, n ≤ b) →
    ns.foldl max k ≤ b
  | [], _, _, hk, _ => hk
  | m :: ns, k, b, hk, h => by
    rw [List.foldl_cons]
    exact foldl_max_le ns _ b (Nat.max_le.2 ⟨hk, h m (List.mem_cons_self ..)⟩)
      (fun n hn => h n (List.mem_cons_of_mem _ hn))

theorem limit_level {s : State} {a : Act} (hk : ∀ st ∈ a.starts, st.kind = .limit)
    (he : a.ends = []) :
    levelAt Table.v5 s (nowOf Table.v5 s a) (Table.v5.idsOf a) < 2 := by
  unfold levelAt
  split
  · omega
  · have : (Table.v5.idsOf a).level Table.v5 s.started ≤ 1 := by
      unfold Act.level maxOf
      rw [idsOf_ends, he]
      refine foldl_max_le _ 0 1 (by omega) (fun n hn => ?_)
      simp only [List.map_nil, List.append_nil, List.mem_map] at hn
      obtain ⟨st, hst, rfl⟩ := hn
      have hk' : st.kind = .limit := by
        have : st.kind ∈ (Table.v5.idsOf a).starts.map (·.kind) := List.mem_map_of_mem hst
        rw [idsOf_starts_kind] at this
        obtain ⟨st', hst', hst''⟩ := List.mem_map.1 this
        rw [← hst'']; exact hk st' hst'
      rw [hk']
      exact Nat.le_refl _
    omega

theorem polOf_eq (b : BaseRecord) (s : State) (a : Act) :
    polOf Table.v5 b s a = policyFor b s a := by
  unfold polOf nowOf policyFor
  rw [judgingPoint_idsOf]; rfl

/-- Point 2: the verdict on an act that only sets limits does not read the
cap. -/
theorem aSettingAboveTheCapIsKept_point2 :
    ∀ (b b' : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    (∀ st ∈ a.starts, st.kind = .limit) → a.ends = [] →
    { policyFor b l.state a with cap := none } = { policyFor b' l.state a with cap := none } →
    judge Table.v5 b l.state a = judge Table.v5 b' l.state a := by
  intro b b' l a _ hk he hpol
  refine judge_cap_congr _ _ _ _ _ (limit_level hk he) (by rw [polOf_eq, polOf_eq]; exact hpol) ?_
  have := congrArg (fun p : Policy => p.toSignIns) hpol
  unfold siOf
  simp only [show Table.v5.signInAtJudging = true from rfl, ite_true]
  have e : ∀ x : BaseRecord, (x.at (nowOf Table.v5 l.state a).base) = policyFor x l.state a :=
    fun x => polOf_eq x l.state a
  rw [e, e]
  exact this

/-! ### Point 4: kept -/

def newItems (a : Act) (now : Stamp) (root : Party) : List Item :=
  a.starts.map (fun st =>
      { st with place := a.place, stamp := now, root := root,
                giver := if isPermission st.kind then some a.sender.who else none,
                givenFrom := if isPermission st.kind && !st.hangs then st.src else none,
                lentFrom := if isPermission st.kind && st.hangs then st.src else none })

theorem take_started' (s : State) (a : Act) (now : Stamp) (root : Party) :
    (s.take a now root).started = s.started ++ newItems a now root := take_started s a now root

theorem mem_newItems {a : Act} {now : Stamp} {root : Party} {it : Item} :
    it ∈ newItems a now root → ∃ st ∈ a.starts, it.kind = st.kind ∧ it.place = a.place := by
  intro h
  unfold newItems at h
  obtain ⟨st, hst, rfl⟩ := List.mem_map.1 h
  exact ⟨st, hst, rfl, rfl⟩

theorem limitOf_take_same (s : State) (a : Act) (now : Stamp) (root : Party) (pl : Place)
    (hno : a.place = pl → ∀ st ∈ a.starts, st.kind ≠ .limit) :
    (s.take a now root).limitOf pl = s.limitOf pl := by
  unfold State.limitOf
  rw [take_started']
  simp only [List.filter_append, List.getLast?_append]
  have : (List.filter (fun it : Item => it.kind == .limit && it.place == pl)
      (newItems a now root)) = [] := by
    rw [List.filter_eq_nil_iff]
    intro it hit
    obtain ⟨st, hst, hk, hp⟩ := mem_newItems hit
    simp only [Bool.and_eq_true, beq_iff_eq, not_and]
    intro h1 h2
    exact hno (hp.symm.trans h2) st hst (hk.symm.trans h1)
  rw [this]
  simp

theorem limitOf_take_set (s : State) (a : Act) (now : Stamp) (root : Party) (n : Nat)
    (hk : ∀ st ∈ a.starts, st.kind = .limit)
    (hn : a.starts.getLast?.map (·.payload) = some (.body (.num n))) :
    (s.take a now root).limitOf a.place = some n := by
  unfold State.limitOf
  rw [take_started']
  simp only [List.filter_append, List.getLast?_append]
  have hall : (List.filter (fun it : Item => it.kind == .limit && it.place == a.place)
      (newItems a now root)) = newItems a now root := by
    rw [List.filter_eq_self]
    intro it hit
    obtain ⟨st, hst, hk', hp⟩ := mem_newItems hit
    simp [hk', hp, hk st hst]
  rw [hall]
  obtain ⟨st, hst, hp⟩ : ∃ st, a.starts.getLast? = some st ∧ st.payload = .body (.num n) := by
    cases hl : a.starts.getLast? with
    | none => rw [hl] at hn; simp at hn
    | some st => rw [hl] at hn; simp at hn; exact ⟨st, rfl, hn⟩
  unfold newItems
  rw [List.getLast?_map, hst]
  simp [numOf, hp]

theorem limitOf_line_step (t : Table) (base : BaseRecord) (l : Line) (a : Act) (pl : Place)
    (hno : a.place = pl → ∀ st ∈ a.starts, st.kind ≠ .limit) :
    (l.step t base a).state.limitOf pl = l.state.limitOf pl := by
  rcases Line.step_state t base l a with h | ⟨_, h⟩
  · rw [h]
  · rw [h]
    refine limitOf_take_same _ _ _ _ _ (fun hp st hst hk => ?_)
    rw [idsOf_place] at hp
    have : st.kind ∈ (t.idsOf a).starts.map (·.kind) := List.mem_map_of_mem hst
    rw [idsOf_starts_kind] at this
    obtain ⟨st', hst', he⟩ := List.mem_map.1 this
    exact hno hp st' hst' (he.trans hk)

theorem limitOf_run (t : Table) (base : BaseRecord) (pl : Place) :
    ∀ (h : List Act) (l : Line),
      (∀ a' ∈ h, a'.place = pl → ∀ st ∈ a'.starts, st.kind ≠ .limit) →
      ((h.foldl (Line.step t base) l).state.limitOf pl = l.state.limitOf pl)
  | [], l, _ => rfl
  | a :: h, l, hh => by
    rw [List.foldl_cons,
      limitOf_run t base pl h _ (fun a' ha' => hh a' (List.mem_cons_of_mem _ ha'))]
    exact limitOf_line_step t base l a pl (hh a (List.mem_cons_self ..))

theorem aSettingAboveTheCapIsKept_point4 :
    ∀ (b : BaseRecord) (l : Line) (a : Act) (n : Nat) (h : List Act), ReachedLane Table.v5 b l →
    (∀ st ∈ a.starts, st.kind = .limit) →
    a.starts.getLast?.map (·.payload) = some (.body (.num n)) →
    Line.answer Table.v5 b l a = .judged .taken →
    (∀ a' ∈ h, a'.place = a.place → ∀ st ∈ a'.starts, st.kind ≠ .limit) →
    ((a :: h).foldl (Line.step Table.v5 b) l).state.limitOf a.place = some n := by
  intro b l a n h _ hk hn hans hh
  rw [List.foldl_cons, limitOf_run _ _ _ h _ hh]
  have hs : (Line.step Table.v5 b l a).state = l.state.take (Table.v5.idsOf a)
      (judgingPoint Table.v5 l.state a)
      (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents) := by
    unfold Line.step
    rw [hans]
    simp
  rw [hs]
  have := limitOf_take_set l.state (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
    (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents) n ?_ ?_
  · rw [idsOf_place] at this; exact this
  · intro st hst
    have : st.kind ∈ (Table.v5.idsOf a).starts.map (·.kind) := List.mem_map_of_mem hst
    rw [idsOf_starts_kind] at this
    obtain ⟨st', hst', he⟩ := List.mem_map.1 this
    exact he.symm.trans (hk st' hst')
  · rw [← List.getLast?_map] at hn ⊢
    rw [idsOf_starts_payload]; exact hn

/-! ## Laws 36, 50, 51 -/

/-- Point 2 of `theCodeHoldsNoLifetimeTotal`, through the contract
(`refuser_code_iff`): the code's refusal reads no view. -/
theorem theCodeHoldsNoLifetimeTotal_point2 :
    ∀ (a : Act) (v v' : View) (o : Open) (pol : Policy) (level : Nat) (c : Code),
      refuser a v o pol level c = some .code → refuser a v' o pol level c = some .code := by
  intro a v v' o pol level c h
  exact refuser_code_iff.mpr (refuser_code_iff.mp h)

/-! ### Point 1 is false at a reached line (K270, `R4/next-edition.md`)

Lane 5, limit 2, a give, its end, a give, its end, and a third give (`hLife` of
`LawsPairs/J_Limits.lean`, namespace J4): the third give is refused `limit`, and
only the limit stands in part 5. The line is reached (a `Deploy.ok` deploy,
`pointsExist`), so this is not a fault at a state no lane reaches. -/

def hL0 : List Arrival := lane hLife

theorem reached_hL : ReachedLane Table.v5 (W Table.v5 hL0).base.2 (lineOf Table.v5 hL0) := by
  refine ⟨W Table.v5 hL0, 5, ⟨jD, [5], hL0, ?_, ?_, rfl⟩, rfl, ?_⟩
  · decide +kernel
  · decide +kernel
  · decide +kernel

theorem judge_hL : judge Table.v5 (W Table.v5 hL0).base.2 (lineOf Table.v5 hL0).state (jGive 34)
    = .refused .limit := by decide +kernel

theorem next_hL : nextActAt Table.v5 (W Table.v5 hL0).base.2 (lineOf Table.v5 hL0) (jGive 34) :=
  Or.inr ⟨reached_hL, by decide +kernel⟩

theorem theCodeHoldsNoLifetimeTotal_false : ¬ Machine.Laws.theCodeHoldsNoLifetimeTotal := by
  intro h
  obtain ⟨n, hn, h1, h2, h3⟩ := h.1 _ _ _ next_hL judge_hL
  have hl : (lineOf Table.v5 hL0).state.limitOf (jGive 34).place = some 2 := by decide +kernel
  have hc : (policyFor (W Table.v5 hL0).base.2 (lineOf Table.v5 hL0).state (jGive 34)).cap
      = none := by decide +kernel
  have hn2 : n = 2 := by
    rcases hn with hn | hn
    · rw [hl] at hn; exact (Option.some.inj hn).symm
    · rw [hc] at hn; cases hn
  subst hn2
  revert h3
  decide +kernel

end Machine.Proofs.Ed3.J_Limits
