import Machine.Contract
import Machine.Laws.A_Record
import Machine.Proofs.Ed4.Reached_Proofs

/-!
# A. The record (laws 1 to 4): the proofs (run 5, stage 3, step 4, tier 1)

Of the frozen core `28c5f962` (edition 4), through `Machine.Contract` where it
carries a step (`step_of_taken`, `judge_taken_backed`, `judge_eq`,
`Line.step_congr_base`, `Line.step_state`, `idsOf_*`). Run 4's proofs of
edition 3 (`Ed3/A_Record_Proofs.lean`, and `Ed3/A_Record_Proofs3.lean` for
`aVerdictReadsOnlyThePersonsItNames`) are copied and mended; three
statements were said again in this edition and have new proofs:
`everyJudgedActIsKept` (D2: `ownLaneOf`), `aTakenActWritesOnlyAtItsOnePlace`
(D7: `usedBy` against `usesUp`) and `anActInTheBaseIsJudgedAtItsOwnPosition`
(D10: the position is `b.length - 1`, so the clocks of the base's places stay
below the length of its record).

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed4.A_Record

open Machine Machine.Contract Machine.Laws

/-! ## The act as the gate reads it -/

theorem madeStarts_idem (x : ActId) :
    ∀ (i : Nat) (l : List Start), madeStarts x i (madeStarts x i l) = madeStarts x i l := by
  intro i l
  induction l generalizing i with
  | nil => rfl
  | cons st rest ih => simp only [madeStarts, ih]

theorem idsOf_idem (t : Table) (a : Act) : t.idsOf (t.idsOf a) = t.idsOf a := by
  unfold Table.idsOf
  split
  · simp only [madeStarts_idem]
  · rfl

theorem idsOf_idOk (t : Table) (a : Act) : (t.idsOf a).idOk = a.idOk := by
  unfold Table.idsOf; split <;> rfl

theorem idsOf_cause (t : Table) (a : Act) : (t.idsOf a).cause = a.cause := by
  unfold Table.idsOf; split <;> rfl

theorem signedDigest_eq (a : Act) : Act.signedDigest a = a.sent := by
  unfold Act.signedDigest Act.sent
  rfl

/-! ## A step of a line -/

/-- A step leaves the line as it was, or adds one entry for the act. -/
theorem step_cases (t : Table) (base : BaseRecord) (l : Line) (a : Act) :
    l.step t base a = l ∨ ∃ v : Verdict, l.step t base a =
      { state := if v == .taken then
            l.state.take (t.idsOf a) (judgingPoint t l.state a)
              (actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents)
          else l.state,
        record := l.record ++ [⟨t.idsOf a, v, judgingPoint t l.state a,
          actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents⟩] } := by
  unfold Line.step
  cases l.answer t base a with
  | judged v => exact .inr ⟨v, rfl⟩
  | again v => exact .inl rfl
  | used => exact .inl rfl

theorem run_snoc (t : Table) (base : BaseRecord) (s : State) (h : List Act) (a : Act) :
    run t base s (h ++ [a]) = (run t base s h).step t base a := by
  unfold run; rw [List.foldl_append]; rfl

theorem ite_exists_judged {c : Prop} [Decidable c] {x y : Answer}
    (hx : ∃ v, x = .judged v) (hy : ∃ v, y = .judged v) :
    ∃ v, (if c then x else y) = .judged v := by
  by_cases h : c
  · simp only [h, ite_true]; exact hx
  · simp only [h, ite_false]; exact hy

theorem held_step {t : Table} {base : BaseRecord} {l : Line} {a : Act} {i : ActId} {j : Judged}
    (h : l.held i = some j) : (l.step t base a).held i = some j := by
  rcases step_cases t base l a with e | ⟨v, e⟩
  · rw [e]; exact h
  · rw [e]
    unfold Line.held at h ⊢
    simp [List.find?_append, h]

theorem held_foldl {t : Table} {base : BaseRecord} {i : ActId} {j : Judged} :
    ∀ (h : List Act) (l : Line), l.held i = some j → (h.foldl (Line.step t base) l).held i = some j
  | [], _, hl => hl
  | a :: h, l, hl => held_foldl h _ (held_step hl)

/-- An entry whose act's id is not its sender's own is never held. -/
theorem held_append_bad (l : Line) (x : Judged) (hx : x.act.idOk = false) (i : ActId) :
    ({ state := l.state, record := l.record ++ [x] } : Line).held i = l.held i := by
  unfold Line.held
  simp [List.find?_append, hx]

theorem laneOf_append_bad (l : Line) (x : Judged) (hx : x.act.idOk = false) :
    ({ state := l.state, record := l.record ++ [x] } : Line).laneOf = l.laneOf := by
  unfold Line.laneOf
  simp [List.findSome?_append, hx]

theorem held_after {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (ht : t.idsOnce = true) (hok : a.idOk = true) : ((l.step t base a).held a.id).isSome := by
  cases hh : l.held a.id with
  | some j => rw [held_step hh]; rfl
  | none =>
    have hans : ∃ v, l.answer t base a = .judged v := by
      unfold Line.answer
      simp only [ht, hok, Bool.not_true, Bool.false_eq_true, ite_false, hh]
      refine ite_exists_judged ⟨_, rfl⟩ (ite_exists_judged ⟨_, rfl⟩ ⟨_, rfl⟩)
    obtain ⟨v, hv⟩ := hans
    unfold Line.held at hh ⊢
    unfold Line.step
    rw [hv]
    simp [List.find?_append, hh, hok, idsOf_idOk, idsOf_id]

theorem held_of_mem {t : Table} {base : BaseRecord} {a : Act}
    (ht : t.idsOnce = true) (hok : a.idOk = true) :
    ∀ (h : List Act) (l : Line), a ∈ h → ((h.foldl (Line.step t base) l).held a.id).isSome
  | [], _, hm => by cases hm
  | x :: h, l, hm => by
    rcases List.mem_cons.1 hm with rfl | hm
    · obtain ⟨j, hj⟩ := Option.isSome_iff_exists.1 (held_after (l := l) (base := base) ht hok)
      rw [List.foldl_cons, held_foldl h _ hj]; rfl
    · exact held_of_mem ht hok h _ hm

/-- The answer reads only the state, what the line holds and its lane. -/
theorem answer_congr (t : Table) (base : BaseRecord) {l₁ l₂ : Line} (a : Act)
    (hs : l₁.state = l₂.state) (hh : ∀ i, l₁.held i = l₂.held i) (hl : l₁.laneOf = l₂.laneOf) :
    l₁.answer t base a = l₂.answer t base a := by
  unfold Line.answer Line.causeOk
  simp only [hs, hh, hl]

/-- The answer to the act as the gate reads it is the answer to the act. -/
theorem answer_idsOf (t : Table) (base : BaseRecord) (l : Line) (a : Act) :
    l.answer t base (t.idsOf a) = l.answer t base a := by
  unfold Line.answer Line.causeOk
  have e1 : (t.idsOf a).id = a.id := idsOf_id t a
  have e2 : (t.idsOf a).idOk = a.idOk := idsOf_idOk t a
  have e3 : (t.idsOf a).cause = a.cause := idsOf_cause t a
  have e4 : (t.idsOf a).sender = a.sender := idsOf_sender t a
  have e5 : judge t base l.state (t.idsOf a) = judge t base l.state a := by
    unfold judge; simp only [idsOf_idem]
  simp only [e1, e2, e3, e4, e5, idsOf_idem]

theorem actRoot_idsOf (t : Table) (a : Act) (st : List Item) (ag : List (AgentId × Nat)) :
    actRoot (t.idsOf a) st ag = actRoot a st ag := by
  unfold actRoot stood
  simp only [idsOf_sender, idsOf_standsOn]

theorem step_idsOf (t : Table) (base : BaseRecord) (l : Line) (a : Act) :
    l.step t base (t.idsOf a) = l.step t base a := by
  unfold Line.step
  rw [answer_idsOf]
  cases l.answer t base a with
  | judged v => simp only [judgingPoint_idsOf, actRoot_idsOf]; rw [idsOf_idem]
  | again v => rfl
  | used => rfl

/-- What the judge reads of the base: the policy at its judging point and the
sign-ins; nothing else. (Contract's `judge_congr_base`, from the two reads.) -/
theorem judge_of_pol {t : Table} {b b' : BaseRecord} {s : State} {a : Act}
    (hp : polOf t b s a = polOf t b' s a) (hs : siOf t b s a = siOf t b' s a) :
    judge t b s a = judge t b' s a := by
  have hr : rootsOf t b s a = rootsOf t b' s a := by unfold rootsOf; rw [hp]
  rw [judge_eq, judge_eq]
  unfold refusedLive backedOk refusal outsideOf
  rw [hp, hs, hr]

theorem siOf_eq_pol {t : Table} (h : t.signInAtJudging = true) (b : BaseRecord) (s : State)
    (a : Act) : siOf t b s a = (polOf t b s a).toSignIns := by
  unfold siOf polOf; simp only [h, ite_true]; rfl

theorem v5_blind : Table.v5.blindAtOwnStamp = false := rfl
theorem v5_signIn : Table.v5.signInAtJudging = true := rfl

theorem judgingPoint_v5 (s : State) (a : Act) :
    judgingPoint Table.v5 s a = a.stamp.later (reachedOf s a.place) := by
  simp [judgingPoint, v5_blind]

theorem jp_v3_v5 (s : State) (a : Act) : judgingPoint Table.v3 s a = judgingPoint Table.v5 s a := by
  simp [judgingPoint, show Table.v3.blindAtOwnStamp = false from rfl, v5_blind]

theorem sits_not_anywhere (k : Kind) : (Table.v5.entry k).sits ≠ .anywhere := by
  cases k <;> decide

theorem reachedOf_take_self (s : State) (a : Act) (now : Stamp) (root : Party) :
    reachedOf (s.take a now root) a.place = now.later (reachedOf s a.place) := by
  simp [reachedOf, State.take]

theorem reachedOf_take_ne (s : State) (a : Act) (now : Stamp) (root : Party) (pl : Place)
    (h : pl ≠ a.place) : reachedOf (s.take a now root) pl = reachedOf s pl := by
  have h' : ¬ (a.place = pl) := fun e => h e.symm
  have : (s.reached.filter (fun r => r.1 != a.place)).find? (fun r => r.1 == pl) =
      s.reached.find? (fun r => r.1 == pl) := by
    rw [List.find?_filter]
    congr 1
    funext r
    by_cases hr : r.1 = pl
    · simp [hr, h]
    · simp [hr]
  simp [reachedOf, State.take, h', this]

/-! ## Laws 2, 54: every judged act is kept -/

/- Taken out after neon (run 5, stage 4): the statement's words changed
(`R5/sections/A_Record-after-neon.md`); mended in `A_Record_Proofs3.lean`.

/-- Laws 2, 54. **(Run 5, D2)** the lane a picked id is held against is
`ownLaneOf`. -/
theorem everyJudgedActIsKept : Machine.Laws.everyJudgedActIsKept := by
  intro t base l a
  refine ⟨fun v h => ?_, fun h => ?_, fun ht hok hh => ?_, fun h => ?_, fun v h hv => ?_,
    fun ht h => ?_, fun b ht hb => ?_⟩
  · unfold Line.step; rw [h]
  · rcases h with h | ⟨hok, hh, hlane, hc⟩
    · unfold Line.answer; simp [h]
    · cases ht : t.idsOnce
      · unfold Line.answer; simp [ht]
      · unfold Line.answer
        simp only [ht, hok, Bool.not_true, Bool.false_eq_true, ite_false, hh]
        rcases h1 : a.id.lane? with _ | x
        · simp [h1, hc]
        · have hl := hlane x h1
          unfold ownLaneOf at hl
          rcases h2 : l.state.line with _ | _ | n
          · simp only [h2] at hl
            rcases h3 : l.laneOf with _ | y
            · simp [h1, h2, h3, hc]
            · have := hl y h3
              subst this
              simp [h1, h2, h3, hc]
          · simp only [h2] at hl
            have := hl _ rfl
            subst this
            simp [h1, h2, hc]
          · simp only [h2] at hl
            have := hl _ rfl
            subst this
            simp [h1, h2, hc]
  · unfold Line.step Line.answer
    obtain ⟨j, hj⟩ := Option.ne_none_iff_exists'.1 hh
    simp only [ht, hok, Bool.not_true, Bool.false_eq_true, ite_false, hj]
    by_cases hs : ((t.idsOf j.act).sent == (t.idsOf a).sent) = true <;> simp [hs]
  · cases ht : t.idsOnce
    · unfold Line.answer; simp [ht]
    · rcases h with h | h | h
      · simp [ht] at h
      · unfold Line.answer; simp [ht, h]
      · cases hok : a.idOk
        · unfold Line.answer; simp [ht, hok]
        · unfold Line.answer
          simp only [ht, hok, h, Bool.not_true, Bool.false_eq_true, ite_false]
          exact ite_exists_judged ⟨_, rfl⟩ (ite_exists_judged ⟨_, rfl⟩ ⟨_, rfl⟩)
  · unfold Line.step; rw [h]
    simp [hv]
  · unfold Line.answer
    rcases h with hb | ⟨hh, x, y, hx, hy, hne⟩ | ⟨hh, hc, hr, hco⟩
    · exact ⟨.code, by simp [ht, hb]⟩
    · by_cases hok : a.idOk = true
      · refine ⟨.code, ?_⟩
        unfold ownLaneOf at hy
        rcases h2 : l.state.line with _ | _ | n
        · simp only [h2] at hy
          simp [ht, hok, hh, hx, h2, hy, hne]
        · simp only [h2] at hy
          cases hy
          simp [ht, hok, hh, hx, h2, hne]
        · simp only [h2] at hy
          cases hy
          simp [ht, hok, hh, hx, h2, hne]
      · exact ⟨.code, by simp [ht, hok]⟩
    · by_cases hok : a.idOk = true
      · refine ⟨.code, ?_⟩
        simp only [ht, hok, hh, hc, hr, hco, Bool.not_true, Bool.false_eq_true, ite_false,
          Bool.not_false, Bool.and_true, ite_true, Bool.true_and]
        split <;> simp
      · exact ⟨.code, by simp [ht, hok]⟩
  · have hans : l.answer t base b = .judged (.refused .code) := by
      simp [Line.answer, ht, hb]
    have hstep : l.step t base b = { state := l.state, record := l.record ++
        [⟨t.idsOf b, .refused .code, judgingPoint t l.state b,
          actRoot b l.state.started (base.at (judgingPoint t l.state b).base).agents⟩] } := by
      unfold Line.step; rw [hans]; rfl
    rw [hstep]
    have hb' : (t.idsOf b).idOk = false := by rw [idsOf_idOk]; exact hb
    exact answer_congr t base a rfl (held_append_bad l _ hb') (laneOf_append_bad l _ hb')
-/

/-! ## Laws 1, 2, 4: the state is a fold of the taken acts -/

theorem run_record_fixed (t : Table) (base : BaseRecord) :
    ∀ (h : List Act) (l : Line), (∀ j ∈ l.record, t.idsOf j.act = j.act) →
      ∀ j ∈ (h.foldl (Line.step t base) l).record, t.idsOf j.act = j.act
  | [], _, hl => hl
  | a :: h, l, hl => by
    apply run_record_fixed t base h
    rcases step_cases t base l a with e | ⟨v, e⟩
    · rw [e]; exact hl
    · rw [e]
      intro j hj
      rcases List.mem_append.1 hj with hj | hj
      · exact hl j hj
      · rw [List.mem_singleton] at hj
        subst hj
        exact idsOf_idem t a

/-- Laws 1, 2, 4. -/
theorem theStateIsAFoldOfTheTakenActs : Machine.Laws.theStateIsAFoldOfTheTakenActs := by
  intro t base s h
  refine ⟨?_, ?_⟩
  · let F : Line → State := fun l =>
      (l.record.filter (fun j => j.verdict == .taken)).foldl
        (fun st j => st.take j.act j.point j.root) s
    suffices key : (run t base s h).state = F (run t base s h) from key
    unfold run
    generalize hl : (⟨s, []⟩ : Line) = l0
    have h0 : l0.state = F l0 := by rw [← hl]; rfl
    clear hl
    induction h generalizing l0 with
    | nil => exact h0
    | cons a h ih =>
      rw [List.foldl_cons]
      refine ih _ ?_
      rcases step_cases t base l0 a with e | ⟨v, e⟩
      · rw [e]; exact h0
      · rw [e]
        simp only [F, List.filter_append, List.foldl_append]
        cases v with
        | taken =>
          simp only [List.filter_cons, List.filter_nil, beq_self_eq_true, ite_true,
            List.foldl_cons, List.foldl_nil]
          have := h0
          simp only [F] at this
          rw [← this]
        | refused w =>
          simp only [List.filter_cons, List.filter_nil, List.foldl_nil, List.append_nil]
          simp only [reduceCtorEq, beq_iff_eq, ite_false, Bool.false_eq_true, List.foldl_nil,
            List.append_nil]
          exact h0
  · have key : ∀ r : List Act, run t base s (((run t base s r.reverse).record.map (·.act))) =
        run t base s r.reverse := by
      intro r
      induction r with
      | nil => rfl
      | cons a r ih =>
        rw [List.reverse_cons, run_snoc]
        rcases step_cases t base (run t base s r.reverse) a with e | ⟨v, e⟩
        · rw [e]; exact ih
        · rw [e]
          simp only [List.map_append, List.map_cons, List.map_nil]
          rw [run_snoc, ih, step_idsOf, e]
    simpa using key h.reverse

/-! ## Laws 7, 57, 53: a taken act writes only at its one place -/

/-- Folding a deduplicating append: an element is in the result iff it was in
the start or in the list. -/
theorem mem_dedupe {α : Type} [BEq α] [LawfulBEq α] (x : α) :
    ∀ (l acc : List α),
      x ∈ l.foldl (fun acc i => if acc.contains i then acc else acc ++ [i]) acc ↔
        x ∈ acc ∨ x ∈ l
  | [], acc => by simp
  | i :: l, acc => by
    rw [List.foldl_cons, mem_dedupe x l]
    by_cases hc : acc.contains i = true
    · have hi : i ∈ acc := List.contains_iff_mem.1 hc
      simp only [hc, ite_true, List.mem_cons]
      constructor
      · rintro (h | h)
        · exact .inl h
        · exact .inr (.inr h)
      · rintro (h | h | h)
        · exact .inl h
        · exact .inl (h ▸ hi)
        · exact .inr h
    · have hc' : acc.contains i = false := by simpa using hc
      simp only [hc', Bool.false_eq_true, ite_false, List.mem_append, List.mem_singleton,
        List.mem_cons, List.not_mem_nil, or_false]
      constructor
      · rintro ((h | h) | h)
        · exact .inl h
        · exact .inr (.inl h)
        · exact .inr (.inr h)
      · rintro (h | h | h)
        · exact .inl (.inl h)
        · exact .inl (.inr h)
        · exact .inr h

/-- What a taken act used is what `usesUp` names, and only that. -/
theorem usesUp_of_usedBy (s : State) (k : Act) (u : Id) (h : u ∈ usedBy s k) :
    usesUp s k u = true := by
  unfold usedBy at h
  rw [mem_dedupe] at h
  rcases h with h | h
  · cases h
  rw [List.mem_filter] at h
  obtain ⟨hm, -⟩ := h
  rcases List.mem_append.1 hm with hv | hc
  · rw [List.mem_filter] at hv
    unfold usesUp
    simp only [Bool.or_eq_true, Bool.and_eq_true, List.contains_iff_mem]
    exact .inl hv
  · rw [List.mem_flatMap] at hc
    obtain ⟨i, hi, hu⟩ := hc
    rw [List.mem_filter] at hi
    obtain ⟨hi1, hi2⟩ := hi
    rw [List.mem_filterMap] at hi1
    obtain ⟨st, hst, hsrc⟩ := hi1
    rw [List.mem_filter] at hst
    obtain ⟨hstk, hw⟩ := hst
    unfold usesUp
    simp only [Bool.or_eq_true]
    right
    rw [List.any_eq_true]
    refine ⟨st, hstk, ?_⟩
    simp only [hsrc, hw, hi2, Bool.and_true, Bool.true_and]
    cases hf : find s.started i with
    | none => simp [hf] at hu
    | some it =>
      simp only [hf] at hu ⊢
      cases hr : rightNow s.started it k.place with
      | none => simp [hr] at hu
      | some r =>
        simp only [hr] at hu ⊢
        cases hc : r.covers with
        | part n => simp [hc] at hu
        | exact p d =>
          simp only [hc] at hu ⊢
          by_cases hre : r.reaches k = true
          · simp only [hre, ite_true, List.mem_cons, List.mem_filter] at hu
            simp only [hre, Bool.true_and, Bool.and_true, Bool.or_eq_true, beq_iff_eq,
              List.contains_iff_mem]
            rcases hu with hu | ⟨hu, hany⟩
            · exact .inl hu
            · refine .inr ?_
              simp only [Bool.and_eq_true, List.contains_iff_mem]
              exact ⟨hu, hany⟩
          · simp only [hre] at hu
            simp at hu

/-- The other way: what `usesUp` names is ended by the step, unless it was
ended already or the act names it in its ends. -/
theorem usedBy_of_usesUp (s : State) (k : Act) (u : Id) (h : usesUp s k u = true)
    (hn1 : k.ends.contains u = false) (hn2 : s.ended.contains u = false) :
    u ∈ usedBy s k := by
  unfold usedBy
  rw [mem_dedupe]
  right
  rw [List.mem_filter]
  refine ⟨?_, by rw [hn1, hn2]; rfl⟩
  unfold usesUp at h
  simp only [Bool.or_eq_true, Bool.and_eq_true, List.contains_iff_mem] at h
  rcases h with hv | hc
  · exact List.mem_append_left _ (List.mem_filter.2 hv)
  · refine List.mem_append_right _ ?_
    rw [List.any_eq_true] at hc
    obtain ⟨st, hst, hq⟩ := hc
    rw [List.mem_flatMap]
    cases hs : st.src with
    | none => rw [hs] at hq; simp at hq
    | some i =>
      rw [hs] at hq
      simp only [Bool.and_eq_true, List.contains_iff_mem] at hq
      obtain ⟨⟨hp, hq1⟩, hq2⟩ := hq
      refine ⟨i, ?_, ?_⟩
      · rw [List.mem_filter]
        refine ⟨?_, by simpa using hq2.1⟩
        rw [List.mem_filterMap]
        refine ⟨st, ?_, hs⟩
        rw [List.mem_filter]
        refine ⟨hst, ?_⟩
        simp only [Bool.and_eq_true]
        exact ⟨hp, hq1⟩
      · cases hf : find s.started i with
        | none => rw [hf] at hq2; simp at hq2
        | some it =>
          rw [hf] at hq2
          simp only at hq2
          cases hr : rightNow s.started it k.place with
          | none => rw [hr] at hq2; simp at hq2
          | some r =>
            rw [hr] at hq2
            simp only at hq2
            cases hc : r.covers with
            | part n => rw [hc] at hq2; simp at hq2
            | exact p d =>
              rw [hc] at hq2
              simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq,
                List.contains_iff_mem] at hq2
              obtain ⟨-, ⟨-, hre⟩, hz⟩ := hq2
              simp only [hf, hr, hc, hre, ite_true, List.mem_cons, List.mem_filter]
              exact hz

/-- Laws 7, 57, 53. **(Run 5, D7)** -/
theorem aTakenActWritesOnlyAtItsOnePlace : Machine.Laws.aTakenActWritesOnlyAtItsOnePlace := by
  intro t base s a
  refine ⟨fun hb ht => ?_, fun hv ht => ?_, fun ht => ?_, fun hn => ?_⟩
  · have hv : judge t base s a = .taken := ht
    have hjp : judgingPoint t s a = a.stamp.later (reachedOf s a.place) := by
      simp [judgingPoint, hb]
    rw [step_of_taken hv]
    have hself : (judgingPoint t s a).later (reachedOf s a.place) = judgingPoint t s a := by
      rw [hjp]; simp only [Stamp.later, Stamp.mk.injEq]; omega
    refine ⟨⟨_, rfl, ?_, ?_⟩, ?_, ?_⟩
    · simp only [State.take, List.map_map]
      exact (List.map_congr_left (fun x _ => rfl)).trans (List.map_id _)
    · intro it hit
      obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hit
      exact ⟨idsOf_place t a, rfl⟩
    · have := reachedOf_take_self s (t.idsOf a) (judgingPoint t s a)
        (actRoot a s.started (base.at (judgingPoint t s a).base).agents)
      rw [idsOf_place] at this
      show reachedOf _ a.place = _
      rw [this, hself]
    · intro pl hpl
      exact reachedOf_take_ne _ _ _ _ _ (by rwa [idsOf_place])
  · subst hv
    have hv' : judge Table.v5 base s a = .taken := ht
    rw [step_of_taken hv']
    refine ⟨⟨usedBy s (Table.v5.idsOf a), rfl, fun u hu => usesUp_of_usedBy _ _ _ hu, ?_⟩,
      fun e he it hit => ?_⟩
    · intro u hu
      show u ∈ s.ended ++ (Table.v5.idsOf a).ends ++ usedBy s (Table.v5.idsOf a)
      by_cases h1 : s.ended.contains u = true
      · exact List.mem_append_left _ (List.mem_append_left _ (List.contains_iff_mem.1 h1))
      by_cases h2 : (Table.v5.idsOf a).ends.contains u = true
      · exact List.mem_append_left _ (List.mem_append_right _ (List.contains_iff_mem.1 h2))
      exact List.mem_append_right _ (usedBy_of_usesUp s _ u hu (by simpa using h2)
        (by simpa using h1))
    · have hp := Backed_placed (judge_taken_backed hv')
      unfold placed at hp
      simp only [Bool.and_eq_true] at hp
      rw [idsOf_ends] at hp
      have := List.all_eq_true.1 hp.2 e he
      rw [hit] at this
      simp only [Option.any_some, Bool.or_eq_true, beq_iff_eq] at this
      rcases this with h | h
      · exact absurd h (sits_not_anywhere it.kind)
      · rw [idsOf_place] at h; exact h
  · have hv' : judge t base s a = .taken := ht
    rw [step_of_taken hv']
    refine ⟨fun hpl => ?_, fun hpl => ?_⟩
    · have e1 : ((t.idsOf a).place == .fixed) = false := by
        rw [idsOf_place]; simpa using hpl
      show (State.take _ _ _ _).sent = s.sent
      simp only [State.take, e1]
      simp
    · have e1 : ((t.idsOf a).place == .fixed) = true := by
        rw [idsOf_place]; simp [hpl]
      have hsent : (s.take (t.idsOf a) (judgingPoint t s a)
          (actRoot a s.started (base.at (judgingPoint t s a).base).agents)).sent =
          s.sent ++ [(⟨a.sender.who, a.ends, s.started.length,
            fixedActsOf (t.idsOf a) s.started⟩ : Sent)] := by
        simp only [State.take, e1, if_true, idsOf_sender, idsOf_ends]
      exact ⟨_, hsent, rfl, rfl, rfl, rfl⟩
  · have hn' : judge t base s a ≠ .taken := hn
    cases hj : judge t base s a with
    | taken => exact absurd hj hn'
    | refused w => rw [step_of_refused hj]

/-! ## Law 7 -/

/-- Law 7. -/
theorem anActIsJudgedAtTheLaterOfItsStampAndItsPlace :
    Machine.Laws.anActIsJudgedAtTheLaterOfItsStampAndItsPlace := by
  intro base s a st
  refine ⟨judgingPoint_v5 s a, fun hp => ?_, fun base' hb => ?_, fun r hr => ?_⟩
  · unfold judge
    simp only [judgingPoint_idsOf, hp]
    rfl
  · apply judge_of_pol
    · unfold polOf nowOf; rw [judgingPoint_idsOf]; rw [hb]
    · rw [siOf_eq_pol v5_signIn, siOf_eq_pol v5_signIn]
      unfold polOf nowOf; rw [judgingPoint_idsOf]; rw [hb]
  · have hj : judgingPoint Table.v5 { s with reached := r } a = judgingPoint Table.v5 s a := by
      rw [judgingPoint_v5, judgingPoint_v5]
      simp only [hr]
    unfold judge
    simp only [judgingPoint_idsOf, hj]
    rfl

/-- Laws 3, 7, 30, 32, 60. -/
theorem aVerdictReadsTheBaseAtItsJudgingPoint :
    Machine.Laws.aVerdictReadsTheBaseAtItsJudgingPoint := by
  intro base base' s a h
  have hp : polOf Table.v5 base s a = polOf Table.v5 base' s a := by
    unfold polOf nowOf; rw [judgingPoint_idsOf]; unfold policyFor at h
    rw [jp_v3_v5] at h; rw [h]
  apply judge_of_pol hp
  rw [siOf_eq_pol v5_signIn, siOf_eq_pol v5_signIn, hp]

/-! ## Laws 3, 4, 5: two orders of arrivals -/

theorem at_ext {b c : BaseRecord} {m n : Nat} (hm : m ≤ n) (hn : n < b.length) :
    (b ++ c).at m = b.at m := by
  unfold BaseRecord.at
  have e1 : min m (b.length - 1) = m := by omega
  have e2 : min m ((b ++ c).length - 1) = m := by simp; omega
  rw [e1, e2]
  have : m < b.length := by omega
  simp [List.getD_eq_getElem?_getD, List.getElem?_append_left this]

theorem step_ext {t : Table} {b c : BaseRecord} {l : Line} {a : Act}
    (hp : (judgingPoint t l.state a).base < b.length) :
    l.step t b a = l.step t (b ++ c) a :=
  Line.step_congr_base (fun n hn => (at_ext hn hp).symm)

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

/-- Laws 3, 4, 5. -/
theorem aSecondRunGivesTheSameTables : Machine.Laws.aSecondRunGivesTheSameTables := by
  intro t w h₁ h₂ nd hb hl pe₁ pe₂
  rw [normal t h₁ w nd pe₁, normal t h₂ w nd pe₂, hb]
  have : (fun n => h₁.filterMap (Arrival.laneAct? n)) = (fun n => h₂.filterMap (Arrival.laneAct? n)) :=
    funext hl
  rw [this]

/-! ## Law 7: in the base, an act is judged at its own position -/

/-- **(Run 5, D10)** The clock of every place of the base's line is below the
length of its record: the position of the next act is `b.length - 1`, the
newest point that exists, and no clock is ahead of it. -/
theorem reached_bound (t : Table) (hpos : t.baseAtOwnPosition = true)
    (hbl : t.blindAtOwnStamp = false) :
    ∀ (h : List Arrival) (w : Whole),
      (∀ pl, (reachedOf w.base.1.state pl).base < w.base.2.length) →
      ∀ pl, (reachedOf (Whole.run t w h).base.1.state pl).base < (Whole.run t w h).base.2.length := by
  intro h
  induction h with
  | nil => intro w hw; exact hw
  | cons x rest ih =>
    intro w hw
    apply ih (w.step t x)
    cases x with
    | lane m a => exact hw
    | base a =>
      show ∀ pl, (reachedOf (baseStep t w.base a).1.state pl).base < (baseStep t w.base a).2.length
      obtain ⟨c, hc⟩ := baseStep_prefix t w.base a
      have hl : (baseStep t w.base a).1 =
          w.base.1.step t w.base.2 (a.atBasePoint (w.base.2.length - 1)) := by
        unfold baseStep; simp only [hpos, if_true]; rfl
      intro pl
      rw [hc]
      have hlen : w.base.2.length ≤ (w.base.2 ++ c).length := by simp
      rw [hl]
      rcases Line.step_state t w.base.2 w.base.1 (a.atBasePoint (w.base.2.length - 1)) with e | ⟨-, e⟩
      · rw [e]; have := hw pl; omega
      · rw [e]
        by_cases hpl : pl = (t.idsOf (a.atBasePoint (w.base.2.length - 1))).place
        · subst hpl
          rw [reachedOf_take_self]
          have h1 := hw (a.atBasePoint (w.base.2.length - 1)).place
          have hjp : (judgingPoint t w.base.1.state (a.atBasePoint (w.base.2.length - 1))).base =
              max (w.base.2.length - 1)
                (reachedOf w.base.1.state (a.atBasePoint (w.base.2.length - 1)).place).base := by
            simp [judgingPoint, hbl, Stamp.later, Act.atBasePoint]
          rw [idsOf_place] at *
          simp only [Stamp.later]
          rw [hjp]
          omega
        · rw [reachedOf_take_ne _ _ _ _ _ hpl]
          have := hw pl
          omega

theorem reachedBase_bound {b : BaseRecord} {l : Line} (h : ReachedBase Table.v5 b l) :
    ∀ pl, (reachedOf l.state pl).base < b.length := by
  obtain ⟨w, ⟨ns, h, hpe, rfl⟩, hw⟩ := h
  have := reached_bound Table.v5 rfl v5_blind h (Whole.empty Table.v5 ns) (by
    intro pl
    simp [Whole.empty, reachedOf])
  intro pl
  have h2 := this pl
  rw [hw] at h2
  exact h2

/-- Law 7 (K251). **(Run 5, D10)** -/
theorem anActInTheBaseIsJudgedAtItsOwnPosition :
    Machine.Laws.anActInTheBaseIsJudgedAtItsOwnPosition := by
  intro b l a n hr
  have h1 := reachedBase_bound hr (a.place)
  refine ⟨rfl, rfl, Or.inl ⟨hr, fun _ => rfl⟩, ?_, ?_⟩
  · rw [judgingPoint_v5]
    simp only [Stamp.later, Act.atBasePoint]
    omega
  · omega

/-- Laws 2, 4, 42, 54: a resend (the same act with another key, or the same
act again) is answered with the kept verdict and changes nothing. -/
theorem aResendChangesNothing : Machine.Laws.aResendChangesNothing := by
  intro t base s h a a' ht hok hmem hid hok'
  have hheld := held_of_mem (t := t) (base := base) ht hok h ⟨s, []⟩ hmem
  have hfix := run_record_fixed t base h ⟨s, []⟩ (by intro j hj; cases hj)
  obtain ⟨j, hj⟩ := Option.isSome_iff_exists.1 hheld
  have hj' : (run t base s h).held a'.id = some j := by rw [hid]; exact hj
  have hjm : j ∈ (run t base s h).record := List.mem_of_find?_eq_some hj
  have hfj : t.idsOf j.act = j.act := hfix j hjm
  rw [run_snoc]
  refine ⟨?_, j, hj, ?_⟩
  · unfold Line.step Line.answer
    simp only [ht, hok', Bool.not_true, Bool.false_eq_true, ite_false, hj']
    by_cases hs : ((t.idsOf j.act).sent == (t.idsOf a').sent) = true <;> simp [hs]
  · unfold Line.answer
    simp only [ht, hok', Bool.not_true, Bool.false_eq_true, ite_false, hj']
    rw [signedDigest_eq, signedDigest_eq, hfj]

/-! ## Law 3: a verdict reads only the persons it names (after neon's mend, run 4)

Run 4's `Ed3/A_Record_Proofs3.lean`, copied and mended for the core's
`polOf`, which reads the base's policy through `Policy.atDeploy`. Of every
state: the reached-lane hypothesis is not used. -/

theorem contains_of_filter' {α : Type} [BEq α] [LawfulBEq α] {p : α → Bool} {l l' : List α}
    (h : l.filter p = l'.filter p) {x : α} (hx : p x = true) :
    l.contains x = l'.contains x := by
  have e : ∀ m : List α, m.contains x = (m.filter p).contains x := by
    intro m
    rw [Bool.eq_iff_iff]
    simp only [List.contains_iff_mem, List.mem_filter]
    exact ⟨fun h => ⟨h, hx⟩, fun h => h.1⟩
  rw [e l, e l', h]

theorem any_of_filter' {α : Type} {p q : α → Bool} {l l' : List α}
    (hq : ∀ x, q x = true → p x = true) (h : l.filter p = l'.filter p) :
    l.any q = l'.any q := by
  have e : ∀ m : List α, m.any q = (m.filter p).any q := by
    intro m
    rw [Bool.eq_iff_iff]
    simp only [List.any_eq_true, List.mem_filter]
    constructor
    · rintro ⟨x, hx, hqx⟩; exact ⟨x, ⟨hx, hq x hqx⟩, hqx⟩
    · rintro ⟨x, ⟨hx, _⟩, hqx⟩; exact ⟨x, hx, hqx⟩
  rw [e l, e l', h]

theorem mapContains_of_filter {α β : Type} [BEq β] [LawfulBEq β] {p : α → Bool} {f : α → β}
    {l l' : List α} {y : β} (hp : ∀ x, f x = y → p x = true) (h : l.filter p = l'.filter p) :
    (l.map f).contains y = (l'.map f).contains y := by
  have e : ∀ m : List α, (m.map f).contains y = ((m.filter p).map f).contains y := by
    intro m
    rw [Bool.eq_iff_iff]
    simp only [List.contains_iff_mem, List.mem_map, List.mem_filter]
    constructor
    · rintro ⟨x, hx, hxe⟩; exact ⟨x, ⟨hx, hp x hxe⟩, hxe⟩
    · rintro ⟨x, ⟨hx, _⟩, hxe⟩; exact ⟨x, hx, hxe⟩
  rw [e l, e l', h]

theorem find_of_filter {α : Type} {p : α → Bool} {l l' : List α}
    (h : l.filter p = l'.filter p) : l.find? p = l'.find? p := by
  have e : ∀ m : List α, m.find? p = (m.filter p).head? := by
    intro m
    induction m with
    | nil => rfl
    | cons x xs ih =>
      cases hx : p x <;>
        simp only [List.find?_cons, List.filter_cons, hx, Bool.false_eq_true, ↓reduceIte,
          List.head?_cons, ih]
  rw [e l, e l', h]

/-! ### The act as the gate reads it says the same persons and agents -/

theorem madeStarts_filterMap {β : Type} (f : Start → Option β)
    (hf : ∀ st j, f { st with id := j } = f st) (x : ActId) :
    ∀ (l : List Start) (i : Nat), (madeStarts x i l).filterMap f = l.filterMap f := by
  intro l
  induction l with
  | nil => intro i; rfl
  | cons st rest ih =>
    intro i
    simp only [madeStarts, List.filterMap_cons, hf, ih]

theorem idsOf_starts_v5 (a : Act) : (Table.v5.idsOf a).starts = madeStarts a.id 0 a.starts := rfl

theorem statesOf_idsOf (a : Act) : statesOf (Table.v5.idsOf a) = statesOf a := by
  unfold statesOf
  rw [idsOf_starts_v5]
  exact madeStarts_filterMap _ (fun _ _ => rfl) _ _ _

theorem persons_idsOf (a : Act) : Act.persons (Table.v5.idsOf a) = Act.persons a := by
  unfold Act.persons
  rw [statesOf_idsOf, idsOf_sender, idsOf_starts_v5,
    madeStarts_filterMap _ (fun _ _ => rfl)]

theorem agentsNamed_idsOf (a : Act) : Act.agentsNamed (Table.v5.idsOf a) = Act.agentsNamed a := by
  unfold Act.agentsNamed
  rw [idsOf_sender, idsOf_starts_v5, madeStarts_filterMap _ (fun _ _ => rfl)]

theorem readsItsMakers_idsOf (s : State) (a : Act) :
    Act.readsItsMakers s (Table.v5.idsOf a) = Act.readsItsMakers s a := by
  unfold Act.readsItsMakers
  rw [idsOf_place, idsOf_sender]

/- Taken out after neon: `Policy.sameByLaw3` has its own body now; mended in
`A_Record_Proofs3.lean`.
theorem sameByLaw3_idsOf {s : State} {a : Act} {x y : Policy} (h : Policy.sameByLaw3 s a x y) :
    Policy.sameByLaw3 s (Table.v5.idsOf a) x y := by
  unfold Policy.sameByLaw3 Policy.sameFor at h ⊢
  rw [persons_idsOf, agentsNamed_idsOf, idsOf_place, idsOf_sender, readsItsMakers_idsOf]
  exact h
-/

/-! ### Who an act names -/

theorem mem_persons_sender {a : Act} {p : Nat} (h : a.sender.who = .person p) : p ∈ a.persons := by
  simp [Act.persons, h]

theorem mem_persons_owner {a : Act} {st : Start} (hst : st ∈ a.starts) (hk : st.kind = .ownership)
    {p : Nat} (h : st.holder = .person p) : p ∈ a.persons := by
  unfold Act.persons
  refine List.mem_append_left _ (List.mem_append_right _ (List.mem_filterMap.2 ⟨st, hst, ?_⟩))
  simp [hk, h]

theorem mem_persons_seat {a : Act} {os : OwnerState} (hos : os ∈ statesOf a) {x : Seat}
    (hx : x ∈ os.seats) : x.person ∈ a.persons := by
  unfold Act.persons
  exact List.mem_append_right _ (List.mem_flatMap.2 ⟨os, hos, List.mem_map.2 ⟨x, hx, rfl⟩⟩)

theorem named_sender {a : Act} {n : AgentId} (h : a.sender.who = .agent n) :
    n ∈ Act.agentsNamed a := by
  simp [Act.agentsNamed, h]

theorem named_holder {a : Act} {st : Start} (hst : st ∈ a.starts) {n : AgentId}
    (h : st.holder = .agent n) : n ∈ Act.agentsNamed a := by
  unfold Act.agentsNamed
  exact List.mem_append_right _ (List.mem_filterMap.2 ⟨st, hst, by simp [h]⟩)

/-! ### Congruences of `Backed` -/

theorem payloadOk_congr {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si si' : SignIns} {st : Start} {ln : LineOf}
    (h : st.kind = .voice → signed a si = signed a si') :
    payloadOk t a started ended si st ln = payloadOk t a started ended si' st ln := by
  by_cases hk : st.kind = .voice
  · unfold payloadOk
    rw [h hk]
  · unfold payloadOk
    cases hk' : st.kind <;> cases hpl : st.payload with
    | body b => cases b <;> first | rfl | exact absurd hk' hk
    | names c u => first | rfl | exact absurd hk' hk

theorem writerOf_congr {a : Act} {started : List Item} {roots : List (Id × Nat)}
    {row : Option Start} {ag ag' : List (AgentId × Nat)}
    (hagW : ∀ n, a.sender.who = .agent n → ag.find? (·.1 == n) = ag'.find? (·.1 == n)) :
    writerOf a started roots row ag = writerOf a started roots row ag' := by
  unfold writerOf
  cases hw : a.sender.who with
  | agent n => dsimp only; rw [hagW n hw]
  | _ => rfl

theorem startBacked_congr {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si si' : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)} {ln : LineOf}
    (hagW : ∀ n, a.sender.who = .agent n → si.agents.find? (·.1 == n) = si'.agents.find? (·.1 == n))
    (hml : si.maxLends = si'.maxLends)
    (hdo : si.deployOpen = si'.deployOpen) (hfo : si.firstOwner = si'.firstOwner)
    (hag : ∀ n p, st.holder = .agent n → si.agents.contains (n, p) = si'.agents.contains (n, p))
    (h : st.kind = .voice ∨ codeStarter t st.kind (t.entry st.kind).startedBy = .ownKey →
      signed a si = signed a si') :
    startBacked t a started sent ended now si st outside roots ln =
      startBacked t a started sent ended now si' st outside roots ln := by
  have hp := payloadOk_congr (t := t) (started := started) (ended := ended) (st := st) (ln := ln)
    (fun hk => h (.inl hk))
  have hfs : firstSeat si a started = firstSeat si' a started := by
    unfold firstSeat; rw [hdo, hfo]
  have hwo : writerOf a started roots (holdRow a st) si.agents =
      writerOf a started roots (holdRow a st) si'.agents := writerOf_congr hagW
  dsimp only [startBacked]
  rw [hp, hfs, hwo]
  have hs := fun hsb => h (.inr hsb)
  cases hh : st.holder with
  | agent n =>
    have hag' : ∀ p, si.agents.contains (n, p) = si'.agents.contains (n, p) :=
      fun p => hag n p hh
    cases hw : a.sender.who with
    | person p =>
      cases hsb : codeStarter t st.kind (t.entry st.kind).startedBy
      case ownKey => simp only [hml, hag', hs hsb]
      all_goals first | rfl | (simp only [hml, hag']; done)
    | _ =>
      cases hsb : codeStarter t st.kind (t.entry st.kind).startedBy
      case ownKey => simp only [hml, hag', hs hsb]
      all_goals first | rfl | (simp only [hml, hag']; done)
  | _ =>
    cases hsb : codeStarter t st.kind (t.entry st.kind).startedBy
    case ownKey => simp only [hml, hs hsb]
    all_goals first | rfl | (simp only [hml]; done)

theorem backed_congr {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si si' : SignIns} {t : Table} {outside : List Id} {roots : List (Id × Nat)}
    {ln : LineOf}
    (hw : si.ways = si'.ways)
    (hdo : si.deployOpen = si'.deployOpen) (hfo : si.firstOwner = si'.firstOwner)
    (hs : placed t a started = true →
      (mustSign t a started ln = true → signed a si = signed a si') ∧
      (onKeys a started = true → signed a si = signed a si') ∧
      ∀ st ∈ a.starts, startBacked t a started sent ended now si st outside roots ln =
        startBacked t a started sent ended now si' st outside roots ln) :
    Backed a started sent ended now si t outside roots ln =
      Backed a started sent ended now si' t outside roots ln := by
  unfold Backed
  cases hp : placed t a started
  · simp
  · obtain ⟨h1, h2, h3⟩ := hs hp
    rw [hw, hdo, hfo]
    have e3 : (!mustSign t a started ln || signed a si) =
        (!mustSign t a started ln || signed a si') := by
      cases hm : mustSign t a started ln
      · rfl
      · simp [h1 hm]
    have e3' : (!(t.signFixed && onKeys a started) || signed a si || firstKey a started ended) =
        (!(t.signFixed && onKeys a started) || signed a si' || firstKey a started ended) := by
      cases hm : onKeys a started
      · simp
      · simp [h2 hm]
    have e4 : a.starts.all (fun st => startBacked t a started sent ended now si st outside roots ln) =
        a.starts.all (fun st => startBacked t a started sent ended now si' st outside roots ln) := by
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      exact forall₂_congr fun st hst => by rw [h3 st hst]
    rw [e3, e3', e4]

/-! ### What `placed` says of an act on a part -/

theorem placed_part {t : Table} {a : Act} {started : List Item} (hp : placed t a started = true)
    {st : Start} (hst : st ∈ a.starts) :
    (st.kind ≠ .lent → st.kind ≠ .release → (t.entry st.kind).sits.admits a.place = true) ∧
      ((t.entry st.kind).sits = .person → a.place.owner?.isSome = true) := by
  unfold placed at hp
  simp only [Bool.and_eq_true, List.all_eq_true] at hp
  have h := hp.1 st hst
  constructor
  · intro h1 h2
    have := h.1.1
    simpa [h1, h2] using this
  · intro hs
    have := h.2
    rw [hs] at this
    revert this
    cases a.place.owner? <;> simp

theorem v5_sits_part (n : Nat) :
    (Table.v5.entry .voice).sits.admits (.part n) = false ∧
    (Table.v5.entry .ownership).sits.admits (.part n) = false ∧
    (Table.v5.entry .lane).sits.admits (.part n) = false := ⟨rfl, rfl, rfl⟩

theorem v5_ownKey (k : Kind) (h : codeStarter Table.v5 k (Table.v5.entry k).startedBy = .ownKey) :
    (Table.v5.entry k).sits = .person := by
  revert h; cases k <;> decide

/-! ### The refuser, with what it reads of the persons given as two values -/

/-- The refuser's ownership test, one start. -/
def ownOk (pol : Policy) (o : Open) (os : List OwnerState) (st : Start) : Bool :=
  st.kind != .ownership ||
    (match st.holder with
     | .person p =>
       (pol.signedIn.contains p || (pol.deployOpen && pol.firstOwner == some (.person p))) &&
         (!(o == .base || os.any (·.signatures)) || pol.keys.any (fun k => k.1 == p))
     | _ => false)

def refuserW (a : Act) (v : View) (o : Open) (level : Nat) (c : Code) (cap : Option Nat)
    (gr : List Rule) (own mk : Bool) : Option Why :=
  let os := if c.eachStart then statesOf a else (startsState a).toList
  if c.maxAct < a.starts.length + a.ends.length + a.standsOn.length then some .code
  else if c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty then some .code
  else if c.eachStart && !oncePerSlot a then some .code
  else if !os.all (lawfulState c) then some .code
  else if !own then some .code
  else if mk then some .policy
  else if o == .closed && 1 ≤ level then some .close
  else if 2 ≤ level &&
      (match a.place with
       | .part _ => true
       | _ => false) &&
      (match limitInForce v.limit cap with
       | some n => n < v.count + (a.starts.filter (fun st => st.kind.counted)).length
       | none => false) then some .limit
  else if 3 ≤ level && a.starts.any (fun st =>
      st.kind == .row &&
        (v.rules.any (fun r => r.objects c.rulesBySee st v.rows) ||
          gr.any (fun r =>
            r.objects c.rulesBySee st (if c.globalByAct then none else v.rows)))) then
    some .rule
  else none

theorem refuser_eqW (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code) :
    refuser a v o pol level c =
      refuserW a v o level c pol.cap pol.globalRules
        (a.starts.all (ownOk pol o (if c.eachStart then statesOf a else (startsState a).toList)))
        (o == .unmade && a.starts.any (fun st => st.kind == .lane) && !mayMake pol a) := rfl

theorem draft_congr {pol pol' : Policy} {s : State} {a : Act}
    (h : Act.readsItsMakers s a = true →
      pol.makers.filter (fun m => m.2.1 == a.sender.who) =
        pol'.makers.filter (fun m => m.2.1 == a.sender.who)) :
    draftPairs pol s a = draftPairs pol' s a := by
  unfold draftPairs
  split
  · rename_i first x os n h1 h2 hw
    cases hb : (first.holder == Party.agent n)
    · simp
    have hr : Act.readsItsMakers s a = true := by
      unfold Act.readsItsMakers
      rw [h1, hw]
      simp [Party.isPerson, hb]
    have hm := h hr
    rw [hw] at hm
    have e : ∀ l : List (Id × Party × Nat),
        l.filter (fun m => m.2.1 == .agent n && os.seats.any (fun seat => seat.person == m.2.2)) =
          (l.filter (fun m => m.2.1 == .agent n)).filter
            (fun m => os.seats.any (fun seat => seat.person == m.2.2)) := by
      intro l
      rw [List.filter_filter]
      congr 1
      funext m
      exact Bool.and_comm _ _
    simp only [e, hm]
  · rfl

theorem viewOf_congr {t : Table} {s : State} {a : Act} {ag ag' : List (AgentId × Nat)}
    (h : actRoot a s.started ag = actRoot a s.started ag') :
    viewOf t s a ag = viewOf t s a ag' := by
  unfold viewOf countFor
  rw [h]

theorem actRoot_congr {a : Act} {started : List Item} {ag ag' : List (AgentId × Nat)}
    (h : ∀ n ∈ Act.agentsNamed a, ag.filter (fun m => m.1 == n) = ag'.filter (fun m => m.1 == n)) :
    actRoot a started ag = actRoot a started ag' := by
  unfold actRoot
  cases hw : a.sender.who with
  | agent n =>
    dsimp only
    rw [find_of_filter (h n (named_sender hw))]
  | _ => rfl

/-! ### The judge reads of the base only what law 3 names -/

/- Taken out after neon (`judge_reads` and `aVerdictReadsOnlyThePersonsItNames`):
the statement's words changed; mended in `A_Record_Proofs3.lean`.

theorem judge_reads (base base' : BaseRecord) (s : State) (a : Act)
    (h : Policy.sameByLaw3 s (Table.v5.idsOf a) (polOf Table.v5 base s a)
      (polOf Table.v5 base' s a)) :
    judge Table.v5 base s a = judge Table.v5 base' s a := by
  have hdo : (polOf Table.v5 base s a).deployOpen = (polOf Table.v5 base' s a).deployOpen := rfl
  have hfo : (polOf Table.v5 base s a).firstOwner = (polOf Table.v5 base' s a).firstOwner := rfl
  have hr : rootsOf Table.v5 base s a = rootsOf Table.v5 base' s a := by
    unfold rootsOf
    simp only [show Table.v5.lanesAreMade = true from rfl, ↓reduceIte]
    exact draft_congr h.2.2.2.2.2.2.2
  rw [judge_eq, judge_eq]
  simp only [refusedLive, backedOk, refusal, outsideOf]
  simp only [hr, siOf_eq_pol v5_signIn]
  generalize rootsOf Table.v5 base' s a = roots
  generalize polOf Table.v5 base s a = pol at h hdo hfo ⊢
  generalize polOf Table.v5 base' s a = pol' at h hdo hfo ⊢
  generalize nowOf Table.v5 s a = now
  generalize Table.v5.idsOf a = A at h ⊢
  unfold Policy.sameByLaw3 Policy.sameFor at h
  obtain ⟨hw, hml, hcap, hg, hlb, hps, hag, -⟩ := h
  have hagc : ∀ n p, n ∈ Act.agentsNamed A →
      pol.agents.contains (n, p) = pol'.agents.contains (n, p) :=
    fun n p hn => contains_of_filter' (hag n hn) (by simp)
  have hagW : ∀ n, A.sender.who = .agent n →
      pol.agents.find? (·.1 == n) = pol'.agents.find? (·.1 == n) :=
    fun n hn => find_of_filter (hag n (named_sender hn))
  have hview : viewOf Table.v5 s A pol.agents = viewOf Table.v5 s A pol'.agents :=
    viewOf_congr (actRoot_congr hag)
  have hstart : ∀ st ∈ A.starts,
      (st.kind = .voice ∨ codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .ownKey →
        signed A pol.toSignIns = signed A pol'.toSignIns) →
      startBacked Table.v5 A s.started s.sent s.ended now pol.toSignIns st (roots.map (·.1)) roots
          s.line =
        startBacked Table.v5 A s.started s.sent s.ended now pol'.toSignIns st (roots.map (·.1))
          roots s.line :=
    fun st hst hs => startBacked_congr hagW hml hdo hfo
      (fun n p hh => hagc n p (named_holder hst hh)) hs
  by_cases hpart : A.place.isPart = true
  · -- an act on a part reads no person
    obtain ⟨n, hn⟩ : ∃ n, A.place = .part n := by
      cases hq : A.place with
      | part n => exact ⟨n, rfl⟩
      | _ => rw [hq] at hpart; cases hpart
    have hB : Backed A s.started s.sent s.ended now pol.toSignIns Table.v5 (roots.map (·.1)) roots
          s.line =
        Backed A s.started s.sent s.ended now pol'.toSignIns Table.v5 (roots.map (·.1)) roots
          s.line := by
      refine backed_congr hw hdo hfo fun hp => ⟨fun hm => ?_, fun hm => ?_, fun st hst => hstart st hst ?_⟩
      · simp [mustSign, hn] at hm
      · simp [onKeys, hn] at hm
      · intro hk
        rcases hk with hk | hk
        · have := (placed_part hp hst).1 (by rw [hk]; decide) (by rw [hk]; decide)
          rw [hk, hn, (v5_sits_part n).1] at this
          cases this
        · have := (placed_part hp hst).2 (v5_ownKey _ hk)
          rw [hn] at this
          cases this
    rw [hB]
    cases hb : Backed A s.started s.sent s.ended now pol'.toSignIns Table.v5 (roots.map (·.1))
        roots s.line
    · simp
    · have hp := Backed_placed hb
      have hno : ∀ st ∈ A.starts, st.kind ≠ .ownership ∧ st.kind ≠ .lane := by
        intro st hst
        constructor
        · intro hk
          have := (placed_part hp hst).1 (by rw [hk]; decide) (by rw [hk]; decide)
          rw [hk, hn, (v5_sits_part n).2.1] at this
          cases this
        · intro hk
          have := (placed_part hp hst).1 (by rw [hk]; decide) (by rw [hk]; decide)
          rw [hk, hn, (v5_sits_part n).2.2] at this
          cases this
      have hown : ∀ (q : Policy) o os, A.starts.all (ownOk q o os) = true := by
        intro q o os
        rw [List.all_eq_true]
        intro st hst
        simp [ownOk, (hno st hst).1]
      have hlane : A.starts.any (fun st => st.kind == .lane) = false := by
        rw [Bool.eq_false_iff]
        intro hl
        obtain ⟨st, hst, hk⟩ := List.any_eq_true.1 hl
        exact (hno st hst).2 (by simpa using hk)
      rw [refuser_eqW, refuser_eqW, hview, hcap, hg, hown pol, hown pol', hlane]
      simp only [Bool.and_false, Bool.false_and]
  · -- any other act reads the persons it names
    have hin : ∀ p, p ∈ A.persons → p ∈ (if A.place.isPart then [] else A.persons) := by
      intro p hp; simp [hpart, hp]
    have hsig : signed A pol.toSignIns = signed A pol'.toSignIns := by
      unfold signed
      cases hwho : A.sender.who with
      | person p =>
        cases hkey : A.sender.key with
        | none => rfl
        | some k =>
          exact contains_of_filter' (hps p (hin p (mem_persons_sender hwho))).2.1 (by simp)
      | _ => rfl
    have hB : Backed A s.started s.sent s.ended now pol.toSignIns Table.v5 (roots.map (·.1)) roots
          s.line =
        Backed A s.started s.sent s.ended now pol'.toSignIns Table.v5 (roots.map (·.1)) roots
          s.line :=
      backed_congr hw hdo hfo fun _ => ⟨fun _ => hsig, fun _ => hsig,
        fun st hst => hstart st hst fun _ => hsig⟩
    have hA : ∀ o os, A.starts.all (ownOk pol o os) = A.starts.all (ownOk pol' o os) := by
      intro o os
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun st hst => ?_
      by_cases hk : st.kind = .ownership
      · cases hh : st.holder with
        | person p =>
          obtain ⟨h1, h2, -⟩ := hps p (hin p (mem_persons_owner hst hk hh))
          simp only [ownOk, hk, hh, h1, hdo, hfo]
          rw [any_of_filter' (q := fun (k : Nat × Nat) => k.1 == p) (fun x hx => hx) h2]
        | _ => simp [ownOk, hk, hh]
      · simp [ownOk, hk]
    have hM : mayMake pol A = mayMake pol' A := by
      unfold mayMake
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun os hos => ?_
      rw [List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun x hx => ?_
      obtain ⟨h1, -, h3⟩ := hps x.person (hin _ (mem_persons_seat hos hx))
      have hs1 : (pol.makers.map (·.2)).contains (A.sender.who, x.person) =
          (pol'.makers.map (·.2)).contains (A.sender.who, x.person) :=
        mapContains_of_filter (fun m hm => by simp [hm]) h3
      have hs2 : (pol.makers.map (·.2)).contains (.person x.person, x.person) =
          (pol'.makers.map (·.2)).contains (.person x.person, x.person) :=
        mapContains_of_filter (fun m hm => by simp [hm]) h3
      rw [hs1, hs2, h1, hlb]
      cases hwho : A.sender.who with
      | agent n =>
        dsimp only
        rw [hagc n x.person (named_sender hwho)]
      | _ => rfl
    rw [hB, refuser_eqW, refuser_eqW, hview, hcap, hg, hA, hM]

/-- Laws 3, 7, 30, 32, 55, 60 (fifth pass, K250; after neon). Proved of
every state: the reached-lane hypothesis is not used. -/
theorem aVerdictReadsOnlyThePersonsItNames :
    Machine.Laws.aVerdictReadsOnlyThePersonsItNames := by
  intro b₀ base base' l a _ h
  have hp : ∀ b, polOf Table.v5 b l.state a = (policyFor b l.state a).atDeploy l.state := by
    intro b; unfold polOf nowOf policyFor; rw [judgingPoint_idsOf, jp_v3_v5]
  have h' : Policy.sameByLaw3 l.state a (polOf Table.v5 base l.state a)
      (polOf Table.v5 base' l.state a) := by
    rw [hp, hp]; exact h
  exact judge_reads base base' l.state a (sameByLaw3_idsOf h')
-/

end Machine.Proofs.Ed4.A_Record
