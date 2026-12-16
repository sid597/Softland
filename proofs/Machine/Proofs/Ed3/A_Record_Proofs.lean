import Machine.Contract
import Machine.Laws.A_Record
import Machine.Proofs.Ed3.Reached_Proofs
import Machine.Pairs
import Machine.LawsPairs.Fixtures

/-!
# A. The record (laws 1 to 4): the proofs (run 4, stage 3, step 4, tier 1)

Of the frozen core `af839ec6`, through `Machine.Contract` where it carries a
step (`step_of_taken`, `judge_taken_backed`, `judge_congr_base`,
`Line.step_congr_base`, `idsOf_*`). Run 3's proofs of edition 2 are copied
and mended (`Proofs/Laws/A_Record_Proofs*.lean`).

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.A_Record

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

theorem idsOf_place' (t : Table) (a : Act) : (t.idsOf a).place = a.place := idsOf_place t a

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
  · simp only [h, if_true]; exact hx
  · simp only [h, if_false]; exact hy

theorem held_step {t : Table} {base : BaseRecord} {l : Line} {a : Act} {i : ActId} {j : Judged}
    (h : l.held i = some j) : (l.step t base a).held i = some j := by
  rcases step_cases t base l a with e | ⟨v, e⟩
  · rw [e]; exact h
  · rw [e]
    unfold Line.held at h ⊢
    simp [List.find?_append, h]

theorem held_after {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (ht : t.idsOnce = true) (hok : a.idOk = true) : ((l.step t base a).held a.id).isSome := by
  cases hh : l.held a.id with
  | some j => rw [held_step hh]; rfl
  | none =>
    have hans : ∃ v, l.answer t base a = .judged v := by
      unfold Line.answer
      simp only [ht, hok, Bool.not_true, Bool.false_eq_true, ite_false, hh]
      exact ite_exists_judged ⟨_, rfl⟩ (ite_exists_judged ⟨_, rfl⟩ ⟨_, rfl⟩)
    obtain ⟨v, hv⟩ := hans
    unfold Line.held at hh ⊢
    unfold Line.step
    rw [hv]
    simp [List.find?_append, hh, hok, idsOf_idOk, idsOf_id]

theorem held_foldl {t : Table} {base : BaseRecord} {i : ActId} {j : Judged} :
    ∀ (h : List Act) (l : Line), l.held i = some j → (h.foldl (Line.step t base) l).held i = some j
  | [], _, hl => hl
  | a :: h, l, hl => held_foldl h _ (held_step hl)

theorem held_of_mem {t : Table} {base : BaseRecord} {a : Act}
    (ht : t.idsOnce = true) (hok : a.idOk = true) :
    ∀ (h : List Act) (l : Line), a ∈ h → ((h.foldl (Line.step t base) l).held a.id).isSome
  | [], _, hm => by cases hm
  | x :: h, l, hm => by
    rcases List.mem_cons.1 hm with rfl | hm
    · obtain ⟨j, hj⟩ := Option.isSome_iff_exists.1 (held_after (l := l) (base := base) ht hok)
      rw [List.foldl_cons, held_foldl h _ hj]; rfl
    · exact held_of_mem ht hok h _ hm

/-- An entry whose act's id is not its sender's own is never held. -/
theorem held_append_bad (l : Line) (x : Judged) (hx : x.act.idOk = false) (i : ActId) :
    ({ state := l.state, record := l.record ++ [x] } : Line).held i = l.held i := by
  unfold Line.held
  simp [List.find?_append, hx]

theorem laneOf_append_bad (l : Line) (x : Judged) (hx : x.act.idOk = false) :
    ({ state := l.state, record := l.record ++ [x] } : Line).laneOf = l.laneOf := by
  unfold Line.laneOf
  simp [List.findSome?_append, hx]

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
  unfold siOf polOf; simp [h]

theorem v5_blind : Table.v5.blindAtOwnStamp = false := rfl
theorem v5_signIn : Table.v5.signInAtJudging = true := rfl

theorem judgingPoint_v5 (s : State) (a : Act) :
    judgingPoint Table.v5 s a = a.stamp.later (reachedOf s a.place) := by
  simp [judgingPoint, v5_blind]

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

end Machine.Proofs.Ed3.A_Record

namespace Machine.Proofs.Ed3.A_Record
open Machine Machine.Contract Machine.Laws

/-- Laws 2, 54. -/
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
        · rcases h2 : l.laneOf with _ | y <;> simp [h1, h2, hc]
        · rcases h2 : l.laneOf with _ | y
          · simp [h1, h2, hc]
          · have hxy := hlane x h1 y h2
            subst hxy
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
      · exact ⟨.code, by simp [ht, hok, hh, hx, hy, hne]⟩
      · exact ⟨.code, by simp [ht, hok]⟩
    · by_cases hok : a.idOk = true
      · exact ⟨.code, by simp [ht, hok, hh, hc, hr, hco]⟩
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

/-- Laws 7, 57. -/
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
  · have hv' : judge t base s a = .taken := ht
    rw [step_of_taken hv']
    refine ⟨?_, fun e he it hit => ?_⟩
    · show s.ended ++ (t.idsOf a).ends = s.ended ++ a.ends
      rw [idsOf_ends]
    · have hp := Backed_placed (judge_taken_backed hv')
      unfold placed at hp
      simp only [Bool.and_eq_true] at hp
      rw [idsOf_ends] at hp
      have := List.all_eq_true.1 hp.2 e he
      rw [hit] at this
      simp only [Option.any_some, Bool.or_eq_true, beq_iff_eq] at this
      rcases this with h | h
      · subst hv
        exact absurd h (sits_not_anywhere it.kind)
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

/-- Law 7. -/
theorem anActIsJudgedAtTheLaterOfItsStampAndItsPlace :
    Machine.Laws.anActIsJudgedAtTheLaterOfItsStampAndItsPlace := by
  intro base s a st
  refine ⟨judgingPoint_v5 s a, fun hp => ?_, fun base' hb => ?_, fun r hr => ?_⟩
  · unfold judge
    simp only [judgingPoint_idsOf, hp]
    rfl
  · apply judge_of_pol
    · unfold polOf nowOf; rw [judgingPoint_idsOf]; exact hb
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
    unfold polOf nowOf; rw [judgingPoint_idsOf]; exact h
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

/-- The clock of every place of the base's line is never ahead of its record. -/
theorem reached_bound (t : Table) (hpos : t.baseAtOwnPosition = true)
    (hbl : t.blindAtOwnStamp = false) :
    ∀ (h : List Arrival) (w : Whole),
      (∀ pl, (reachedOf w.base.1.state pl).base ≤ w.base.2.length) →
      ∀ pl, (reachedOf (Whole.run t w h).base.1.state pl).base ≤ (Whole.run t w h).base.2.length := by
  intro h
  induction h with
  | nil => intro w hw; exact hw
  | cons x rest ih =>
    intro w hw
    apply ih (w.step t x)
    cases x with
    | lane m a => exact hw
    | base a =>
      show ∀ pl, (reachedOf (baseStep t w.base a).1.state pl).base ≤ (baseStep t w.base a).2.length
      obtain ⟨c, hc⟩ := baseStep_prefix t w.base a
      have hl : (baseStep t w.base a).1 = w.base.1.step t w.base.2 (a.atBasePoint w.base.2.length) := by
        unfold baseStep; simp only [hpos, if_true]; rfl
      intro pl
      rw [hc]
      have hlen : w.base.2.length ≤ (w.base.2 ++ c).length := by simp
      rw [hl]
      rcases Line.step_state t w.base.2 w.base.1 (a.atBasePoint w.base.2.length) with e | ⟨-, e⟩
      · rw [e]; exact Nat.le_trans (hw pl) hlen
      · rw [e]
        by_cases hpl : pl = (t.idsOf (a.atBasePoint w.base.2.length)).place
        · subst hpl
          rw [reachedOf_take_self]
          have hjp : (judgingPoint t w.base.1.state (a.atBasePoint w.base.2.length)).base =
              max w.base.2.length
                (reachedOf w.base.1.state (a.atBasePoint w.base.2.length).place).base := by
            simp [judgingPoint, hbl, Stamp.later, Act.atBasePoint]
          have h1 := hw (a.atBasePoint w.base.2.length).place
          rw [idsOf_place] at *
          simp only [Stamp.later]
          rw [hjp]
          omega
        · rw [reachedOf_take_ne _ _ _ _ _ hpl]
          exact Nat.le_trans (hw pl) hlen

theorem reachedBase_bound {b : BaseRecord} {l : Line} (h : ReachedBase Table.v5 b l) :
    ∀ pl, (reachedOf l.state pl).base ≤ b.length := by
  obtain ⟨w, ⟨d, ns, hs, hd, hpe, rfl⟩, hw⟩ := h
  have := reached_bound Table.v5 rfl v5_blind hs (Whole.begin d ns) (by
    intro pl
    simp [Whole.begin, reachedOf, Deploy.state, State.base3])
  intro pl
  have h2 := this pl
  rw [hw] at h2
  exact h2

/-- Law 7 (K251). -/
theorem anActInTheBaseIsJudgedAtItsOwnPosition :
    Machine.Laws.anActInTheBaseIsJudgedAtItsOwnPosition := by
  intro b l a n hr
  refine ⟨rfl, rfl, ?_⟩
  have h1 := reachedBase_bound hr (a.place)
  rw [judgingPoint_v5]
  simp only [Stamp.later, Act.atBasePoint]
  omega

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

end Machine.Proofs.Ed3.A_Record
