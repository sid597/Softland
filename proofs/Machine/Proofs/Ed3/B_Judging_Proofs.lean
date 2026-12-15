import Machine.Contract
import Machine.Proofs.Ed3.Reached_Proofs
import Machine.NextAct
import Machine.Laws.B_Judging
import Machine.LawsPairs.B_Judging

/-!
# Section B (judging, laws 5 to 9, 54, 59): run 4's proofs, tier 1

Proved here, of `Table.v5` and the frozen core: see the report
`R4/sections/B_Judging-prove1.md`. No `sorry`, no `native_decide`, no axiom of ours.
After neon (stage 4), `nobodyElseUsesHerIds` (three conjuncts) and
`anActStandsOnlyOnRightsSheHolds` (five, with `namesAsHers`) were redone here
in place: `R4/sections/B_Judging-prove-after-neon.md`.
-/

namespace Machine.Proofs.Ed3.B_Judging
open Machine Machine.Contract Machine.Laws

/-! ## Helpers -/

theorem policyFor_eq (b : BaseRecord) (s : State) (a : Act) :
    policyFor b s a = polOf Table.v5 b s a := by
  unfold policyFor polOf nowOf
  rw [judgingPoint_idsOf]
  rfl

theorem idsOf_cause (t : Table) (a : Act) : (t.idsOf a).cause = a.cause := by
  unfold Table.idsOf; split <;> rfl

theorem answer_taken_idOk {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (ht : t.idsOnce = true) (h : l.answer t base a = .judged .taken) : a.idOk = true := by
  unfold Line.answer at h
  simp only [ht, Bool.not_true, Bool.false_eq_true, ite_false] at h
  cases hi : a.idOk with
  | true => rfl
  | false => simp [hi] at h

theorem madeStarts_ids (x : ActId) (sts : List Start) :
    ∀ i, (madeStarts x i sts).map (·.id) = (List.range' i sts.length).map (fun k => (⟨x, k⟩ : Id)) := by
  induction sts with
  | nil => intro i; rfl
  | cons st rest ih =>
    intro i
    simp only [madeStarts, List.map_cons, List.length_cons, List.range'_succ]
    rw [ih (i + 1)]

theorem madeStarts_getElem? (x : ActId) (sts : List Start) :
    ∀ i k, (madeStarts x i sts)[k]? = (sts[k]?).map (fun (st : Start) => { st with id := ⟨x, i + k⟩ }) := by
  induction sts with
  | nil => intro i k; simp [madeStarts]
  | cons st rest ih =>
    intro i k
    cases k with
    | zero => simp [madeStarts]
    | succ k =>
      simp only [madeStarts, List.getElem?_cons_succ]
      rw [ih (i + 1) k]
      rw [show i + 1 + k = i + (k + 1) by omega]

/-! ## Law 54: ids -/

theorem answer_held {b : BaseRecord} {l : Line} {a : Act}
    (h : l.answer Table.v5 b a = .used ∨ ∃ v, l.answer Table.v5 b a = .again v) :
    a.idOk = true ∧ ∃ j, l.held a.id = some j := by
  rcases h with h | ⟨v, h⟩ <;>
  · unfold Line.answer at h
    simp only [show Table.v5.idsOnce = true from rfl, Bool.not_true, Bool.false_eq_true,
      ite_false] at h
    cases hi : a.idOk with
    | false => simp [hi] at h
    | true =>
      refine ⟨rfl, ?_⟩
      cases hh : l.held a.id with
      | some j => exact ⟨j, rfl⟩
      | none =>
        simp only [hi, hh, Bool.not_true, Bool.false_eq_true, ite_false] at h
        split at h <;> (repeat' split at h) <;> simp at h

theorem answer_again {b : BaseRecord} {l : Line} {a : Act} {v : Verdict}
    (h : l.answer Table.v5 b a = .again v) :
    ∃ j, l.held a.id = some j ∧ j.verdict = v := by
  have ⟨hok, j, hj⟩ := answer_held (b := b) (l := l) (a := a) (Or.inr ⟨v, h⟩)
  refine ⟨j, hj, ?_⟩
  unfold Line.answer at h
  simp only [show Table.v5.idsOnce = true from rfl, Bool.not_true, Bool.false_eq_true,
    ite_false, hok, hj] at h
  split at h <;> simp_all

theorem step_of_held {b : BaseRecord} {l : Line} {a : Act}
    (h : l.answer Table.v5 b a = .used ∨ ∃ v, l.answer Table.v5 b a = .again v) :
    l.step Table.v5 b a = l := by
  unfold Line.step
  rcases h with h | ⟨v, h⟩ <;> rw [h]

theorem idsOf_idOk (a : Act) : (Table.v5.idsOf a).idOk = a.idOk := by
  unfold Act.idOk
  rw [idsOf_id, idsOf_sender, idsOf_cause]

/-- Law 54, (2): an act under another's id is refused in the code's name and
uses no id. -/
theorem nobodyElseUsesHerIds_gate {b : BaseRecord} {l : Line} {a : Act}
    (hs : a.id.sender ≠ a.sender.who) :
    (∃ w, l.answer Table.v5 b a = .judged (.refused w)) ∧
      (l.step Table.v5 b a).held a.id = l.held a.id := by
  have hok : a.idOk = false := by
    unfold Act.idOk
    simp [hs]
  have hans : l.answer Table.v5 b a = .judged (.refused .code) := by
    unfold Line.answer
    simp [show Table.v5.idsOnce = true from rfl, hok]
  refine ⟨⟨.code, hans⟩, ?_⟩
  unfold Line.step
  rw [hans]
  unfold Line.held
  simp only [List.find?_append]
  have hnil : [(⟨Table.v5.idsOf a, Verdict.refused .code, judgingPoint Table.v5 l.state a,
      actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents⟩ : Judged)].find?
      (fun j => j.act.id == a.id && j.act.idOk) = none := by
    simp [idsOf_idOk, hok]
  simp only [hnil, Option.or_none]

/-- Law 54, (3): an act under its own id that the line holds is not judged. -/
theorem nobodyElseUsesHerIds_once {b : BaseRecord} {l : Line} {a : Act}
    (hok : a.idOk = true) (hj : ∃ j ∈ l.record, j.act.id = a.id ∧ j.act.idOk = true) :
    l.answer Table.v5 b a = .used ∨ ∃ v, l.answer Table.v5 b a = .again v := by
  obtain ⟨j, hjm, hjid, hjok⟩ := hj
  obtain ⟨j', hj'⟩ : ∃ j', l.held a.id = some j' := by
    unfold Line.held
    apply Option.isSome_iff_exists.mp
    rw [List.find?_isSome]
    exact ⟨j, hjm, by simp [hjid, hjok]⟩
  unfold Line.answer
  simp only [show Table.v5.idsOnce = true from rfl, hok, Bool.not_true, Bool.false_eq_true,
    ite_false, hj']
  split
  · exact Or.inr ⟨_, rfl⟩
  · exact Or.inl rfl

/-- Law 54, (1): an act answered again, or given the word, used an id of its
own sender's and changes nothing. -/
theorem nobodyElseUsesHerIds_held {b : BaseRecord} {l : Line} {a : Act}
    (h : l.answer Table.v5 b a = .used ∨ ∃ v, l.answer Table.v5 b a = .again v) :
    (∃ j ∈ l.record, j.act.id = a.id ∧ j.act.sender.who = a.sender.who) ∧
      (∀ v, l.answer Table.v5 b a = .again v → ∃ j ∈ l.record, j.act.id = a.id ∧ j.verdict = v) ∧
      l.step Table.v5 b a = l := by
  obtain ⟨hok, j, hj⟩ := answer_held h
  have hid : j.act.id = a.id ∧ j.act.sender.who = a.sender.who := by
    unfold Line.held at hj
    have hp := List.find?_some hj
    simp only [Bool.and_eq_true, beq_iff_eq] at hp
    obtain ⟨hid, hjok⟩ := hp
    refine ⟨hid, ?_⟩
    unfold Act.idOk at hok hjok
    simp only [Bool.and_eq_true, beq_iff_eq] at hok hjok
    rw [← hjok.1, ← hok.1, hid]
  have hmem : j ∈ l.record := by
    unfold Line.held at hj; exact List.mem_of_find?_eq_some hj
  refine ⟨⟨j, hmem, hid⟩, fun v hv => ?_, step_of_held h⟩
  obtain ⟨j', hj', hjv⟩ := answer_again hv
  have hj'm : j' ∈ l.record := by
    unfold Line.held at hj'; exact List.mem_of_find?_eq_some hj'
  have hp := List.find?_some hj'
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  exact ⟨j', hj'm, hp.1, hjv⟩

/-- Law 54. "The gate checks the sender's half, so nobody else can use her
ids"; "an id is used once in a line". -/
theorem nobodyElseUsesHerIds : Machine.Laws.nobodyElseUsesHerIds := by
  intro b l a _
  exact ⟨nobodyElseUsesHerIds_held, nobodyElseUsesHerIds_gate, nobodyElseUsesHerIds_once⟩


theorem step_taken_state {b : BaseRecord} {l : Line} {a : Act}
    (h : l.answer Table.v5 b a = .judged .taken) :
    (l.step Table.v5 b a).state = l.state.take (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
      (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents) := by
  unfold Line.step; rw [h]; simp

theorem idsOf_starts (a : Act) : (Table.v5.idsOf a).starts = madeStarts a.id 0 a.starts := rfl

theorem madeStarts_fwd (x : ActId) : ∀ (sts : List Start) i, ∀ st ∈ sts,
    ∃ st' ∈ madeStarts x i sts, st'.kind = st.kind ∧ st'.payload = st.payload := by
  intro sts
  induction sts with
  | nil => intro i st h; cases h
  | cons s0 rest ih =>
    intro i st h
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨_, List.mem_cons_self .., rfl, rfl⟩
    · obtain ⟨st', h1, h2⟩ := ih (i + 1) st h
      exact ⟨st', List.mem_cons_of_mem _ h1, h2⟩

theorem madeStarts_bwd (x : ActId) : ∀ (sts : List Start) i, ∀ st' ∈ madeStarts x i sts,
    ∃ st ∈ sts, st'.kind = st.kind := by
  intro sts
  induction sts with
  | nil => intro i st h; cases h
  | cons s0 rest ih =>
    intro i st h
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨s0, List.mem_cons_self .., rfl⟩
    · obtain ⟨st0, h1, h2⟩ := ih (i + 1) st h
      exact ⟨st0, List.mem_cons_of_mem _ h1, h2⟩

/-- Laws 42, 54. -/
theorem anIdComesFromItsSenderAndItsCause : Machine.Laws.anIdComesFromItsSenderAndItsCause := by
  refine ⟨?_, ?_⟩
  · intro b l a _ h
    have hj := Line.answer_taken h
    have hok := answer_taken_idOk (rfl : Table.v5.idsOnce = true) h
    have hB := Backed_iff.mp (judge_taken_backed hj)
    have hc : caused Table.v5 (Table.v5.idsOf a) l.state.started = true := by
      have := hB.2.2.2.2.2.1
      simpa [show Table.v5.causes = true from rfl] using this
    unfold caused at hc
    rw [idsOf_cause, idsOf_sender] at hc
    unfold Act.idOk at hok
    simp only [Bool.and_eq_true, beq_iff_eq] at hok
    obtain ⟨hs, hm⟩ := hok
    refine ⟨hs, fun hr => ?_, fun hr => ?_, fun k st hk => ?_⟩
    · have hnone : a.cause = none := by
        cases hq : a.cause with
        | none => rfl
        | some c => rw [hq] at hc; simp [hr] at hc
      refine ⟨hnone, ?_⟩
      rw [hnone] at hm
      cases hid : a.id with
      | picked w ln n =>
        rw [hid] at hs
        simp only [ActId.sender] at hs
        exact ⟨ln, n, by rw [hs]⟩
      | caused w x => rw [hid] at hm; simp at hm
    · cases hq : a.cause with
      | none => rw [hq] at hc; simp [hr] at hc
      | some c =>
        refine ⟨c, rfl, ?_⟩
        rw [hq] at hm
        cases hid : a.id with
        | picked w ln n => rw [hid] at hm; simp at hm
        | caused w x =>
          rw [hid] at hs hm
          simp only [ActId.sender] at hs
          simp only [beq_iff_eq] at hm
          rw [hs, hm]
    · have hk' := madeStarts_getElem? a.id a.starts 0 k
      rw [hk] at hk'
      simp only [Option.map_some, Nat.zero_add] at hk'
      have hmem := List.mem_of_getElem? hk'
      rw [step_taken_state h, take_started]
      refine ⟨_, List.mem_append_right _ (List.mem_map.2 ⟨{ st with id := ⟨a.id, k⟩ }, ?_, rfl⟩), rfl, rfl, rfl, rfl⟩
      rw [idsOf_starts]; exact hmem
  · intro a a' hs
    have hid : a.id = a'.id := by
      have := congrArg (fun x : Act => x.id) hs; exact this
    have hl : a.starts.length = a'.starts.length := by
      have := congrArg (fun x : Act => x.starts.length) hs; exact this
    have e : ∀ a : Act, (Table.v5.idsOf a).starts.map (·.id) =
        (List.range a.starts.length).map (itemId a.id) := by
      intro a
      rw [idsOf_starts, madeStarts_ids, ← List.range_eq_range']
      rfl
    refine ⟨?_, e a⟩
    rw [e a, e a', hid, hl]


theorem siOf_ways (b : BaseRecord) (s : State) (a : Act) :
    (siOf Table.v5 b s a).ways = (policyFor b s a).ways := by
  rw [policyFor_eq]
  unfold siOf polOf
  simp only [show Table.v5.signInAtJudging = true from rfl, ite_true]

theorem outsideOf_eq (b : BaseRecord) (s : State) (a : Act) :
    outsideOf Table.v5 b s a = draftStanding (policyFor b s a) s a := by
  unfold outsideOf rootsOf draftStanding
  rw [policyFor_eq]
  simp only [show Table.v5.lanesAreMade = true from rfl, ite_true]
  simp only [draftPairs, idsOf_sender]

/-- Law 9, 23. -/
theorem anActComesThroughALiveSignInWay : Machine.Laws.anActComesThroughALiveSignInWay := by
  intro b l a _ hj
  have hB := Backed_iff.mp (judge_taken_backed hj)
  refine ⟨?_, fun hsys => ?_⟩
  · have h3 := hB.2.2.1
    simp only [idsOf_sender, Bool.or_eq_true, Bool.and_eq_true] at h3
    rcases h3 with ⟨_, h⟩ | h
    · left; exact h
    · right
      rw [siOf_ways] at h
      simpa using h
  · have h2 := hB.2.1
    simp only [idsOf_sender, hsys] at h2
    simp only [bne_self_eq_false, Bool.false_or, Bool.and_eq_true, List.all_eq_true,
      List.isEmpty_iff, idsOf_ends, idsOf_standsOn] at h2
    refine ⟨fun st hst => ?_, h2.1.1⟩
    obtain ⟨st', hst', hk, -⟩ := madeStarts_fwd a.id a.starts 0 st hst
    have := h2.2 st' (by rw [idsOf_starts]; exact hst')
    rw [← hk]
    revert this
    generalize st'.kind = k
    cases k <;> decide

/-- The item an act stands on passes `namesAsHers` when it passes the two
tests of the judge's first `if` that read it: `liveWith`'s (hers, an owner
state or a voice) and B6c's (a voice of another's agrees to this act). -/
theorem namesAsHers_of {a : Act} {it : Item}
    (h1 : (it.holder == a.sender.who || it.kind == .ownerState || it.kind == .voice) = true)
    (h2 : (it.kind != .voice || it.holder == a.sender.who ||
      (match it.payload with
       | .names c _ => c == contentOf (Table.v5.idsOf a)
       | _ => false)) = true) :
    namesAsHers a it = true := by
  unfold namesAsHers
  simp only [Bool.or_eq_true, Bool.and_eq_true] at h1 h2 ⊢
  rcases h1 with (h | h) | h
  · exact Or.inl (Or.inl h)
  · exact Or.inl (Or.inr h)
  · rcases h2 with (h' | h') | h'
    · simp only [bne_iff_ne, ne_eq] at h'
      exact absurd (by simpa using h) h'
    · exact Or.inl (Or.inl h')
    · exact Or.inr ⟨h, h'⟩

theorem find_of_contains {started : List Item} {e : Id}
    (h : (started.map (·.id)).contains e = true) : ∃ it, find started e = some it := by
  unfold find
  apply Option.isSome_iff_exists.mp
  rw [List.find?_isSome]
  simp only [List.contains_iff_mem, List.mem_map] at h
  obtain ⟨it, hm, rfl⟩ := h
  exact ⟨it, hm, by simp⟩

/-- Law 59. -/
theorem anActStandsOnlyOnRightsSheHolds : Machine.Laws.anActStandsOnlyOnRightsSheHolds := by
  intro b l a _
  have hout := outsideOf_eq b l.state a
  -- what passing the judge's first `if` gives
  have key : refusedLive Table.v5 b l.state a = false →
      liveWith Table.v5.staleInLive (Table.v5.idsOf a) l.state.started l.state.ended
        (outsideOf Table.v5 b l.state a) = true ∧
      namesHers l.state (Table.v5.idsOf a) (outsideOf Table.v5 b l.state a) = true ∧
      (∀ i ∈ a.standsOn, (find l.state.started i).all (fun it =>
        it.kind != .voice || it.holder == a.sender.who ||
          (match it.payload with
           | .names c _ => c == contentOf (Table.v5.idsOf a)
           | _ => false)) = true) ∧
      (∀ e ∈ a.ends, (find l.state.started e).all (seesItem l.state a.sender.who) = true) := by
    intro hr
    have := refusedLive_eq_false_iff.mp hr
    exact ⟨this.1, this.2.1, this.2.2.1, this.2.2.2 rfl⟩
  refine ⟨fun hj i hi => ?_, fun i hi hcase => ?_, fun e he hcase => ?_,
    fun st hst i hsrc hnot hnd hsee => ?_, fun st hst i hk hrep hsee => ?_⟩
  -- (1) taken: each id it stands on is a draft's, not started, or stands and is hers
  · obtain ⟨hl, -, hv, -⟩ := key (judge_taken_iff.mp hj).1
    have hl := liveWith_iff.mp hl
    simp only [idsOf_standsOn, idsOf_sender] at hl
    rcases hl.2.2.2.1 i hi with h | h
    · simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at h
      obtain ⟨h1, h2⟩ := h
      rw [hout] at h1
      exact Or.inl ⟨h2, by simpa using h1⟩
    · simp only [Bool.and_eq_true, Bool.not_eq_true'] at h
      obtain ⟨⟨h1, h2⟩, h3⟩ := h
      refine Or.inr ⟨h1, fun it hit => ?_⟩
      have h4 := hv i hi
      rw [hit] at h2 h3 h4
      simp only [Option.any_some, Option.all_some] at h2 h3 h4
      exact ⟨by simpa using h2, namesAsHers_of h3 h4⟩
  -- (2) an id that does not stand, or an item not hers: `.live`
  · rw [judge_refused_live_iff]
    cases hr : refusedLive Table.v5 b l.state a with
    | true => rfl
    | false =>
      exfalso
      obtain ⟨hl, -, hv, -⟩ := key hr
      have hl := liveWith_iff.mp hl
      simp only [idsOf_standsOn, idsOf_sender] at hl
      rcases hl.2.2.2.1 i hi with h | h
      · simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at h
        rw [hout] at h
        rcases hcase with ⟨_, hn⟩ | ⟨it, hit, _⟩
        · exact hn ⟨h.2, by simpa using h.1⟩
        · rw [h.2] at hit; cases hit
      · simp only [Bool.and_eq_true, Bool.not_eq_true'] at h
        obtain ⟨⟨h1, _⟩, h3⟩ := h
        rcases hcase with ⟨hn, _⟩ | ⟨it, hit, hne⟩
        · rw [hn] at h1; cases h1
        · have h4 := hv i hi
          rw [hit] at h3 h4
          simp only [Option.all_some] at h3 h4
          rw [namesAsHers_of h3 h4] at hne
          cases hne
  -- (3) an id it ends that is ended, or that she may not see: `.live`
  · rw [judge_refused_live_iff]
    cases hr : refusedLive Table.v5 b l.state a with
    | true => rfl
    | false =>
      exfalso
      obtain ⟨hl, -, -, hs⟩ := key hr
      have hl := liveWith_iff.mp hl
      simp only [idsOf_ends] at hl
      obtain ⟨hc, hne⟩ := hl.2.2.1 e he
      rcases hcase with hm | hsee
      · have : l.state.ended.contains e = true := List.contains_iff_mem.mpr hm
        rw [hne] at this; cases this
      · obtain ⟨it, hit⟩ := find_of_contains hc
        have := hs e he
        rw [hit] at this
        simp only [Option.all_some] at this
        rw [hsee it hit] at this
        cases this
  -- (4) a start's source that she may not see: `.live`
  · rw [judge_refused_live_iff]
    cases hr : refusedLive Table.v5 b l.state a with
    | true => rfl
    | false =>
      exfalso
      obtain ⟨-, hn, -, -⟩ := key hr
      unfold namesHers at hn
      simp only [Bool.and_eq_true, List.all_eq_true, idsOf_sender] at hn
      have hA := (hn st hst).1.1
      rw [hsrc] at hA
      simp only [Option.all_some, Bool.or_eq_true] at hA
      rcases hA with (hA | hA) | hA
      · obtain ⟨st', hst', hid⟩ := List.any_eq_true.mp hA
        exact hnot st' hst' (by simpa using hid)
      · rw [hout] at hA
        exact hnd (by simpa using hA)
      · cases hf : find l.state.started i with
        | none => rw [hf] at hA; cases hA
        | some it =>
          rw [hf] at hA
          simp only [Option.any_some] at hA
          rw [hsee it hf] at hA
          cases hA
  -- (5) a start of another kind than a row that replaces what she may not see: `.live`
  · rw [judge_refused_live_iff]
    cases hr : refusedLive Table.v5 b l.state a with
    | true => rfl
    | false =>
      exfalso
      obtain ⟨-, hn, -, -⟩ := key hr
      unfold namesHers at hn
      simp only [Bool.and_eq_true, List.all_eq_true, idsOf_sender] at hn
      have hC := (hn st hst).2
      rw [hrep] at hC
      simp only [Option.all_some, Bool.or_eq_true, beq_iff_eq] at hC
      rcases hC with hC | hC
      · exact hk hC
      · cases hf : find l.state.started i with
        | none => rw [hf] at hC; cases hC
        | some it =>
          rw [hf] at hC
          simp only [Option.any_some] at hC
          rw [hsee it hf] at hC
          cases hC


/-- Law 9. -/
theorem aGlobalRuleLooksOnlyAtTheAct : Machine.Laws.aGlobalRuleLooksOnlyAtTheAct := by
  intro b l a _
  refine ⟨fun hj st hst hk => ?_, fun hj => ?_⟩
  · obtain ⟨st', hst', hk', hpl'⟩ := madeStarts_fwd a.id a.starts 0 st hst
    have hst'' : st' ∈ (Table.v5.idsOf a).starts := by rw [idsOf_starts]; exact hst'
    have hB := Backed_iff.mp (judge_taken_backed hj)
    have hsb := startBacked_iff.mp (hB.2.2.2.2.2.2.2.1 st' hst'')
    have hga : Table.v5.code.globalByAct = true := rfl
    have hkk : st'.kind = .globalRule := by rw [hk', hk]
    refine ⟨?_, ?_, ?_⟩
    · have hbo := hsb.1
      have he : (Table.v5.entry st'.kind).baseOnly = true := by rw [hkk]; rfl
      have := hbo
      simp only [he, Bool.not_true, Bool.false_or] at this
      have hl : Table.v5.lanesAreMade = true := rfl
      exact this
    · have hpl := (Backed_iff.mp (judge_taken_backed hj)).1
      unfold placed at hpl
      simp only [idsOf_place, List.all_eq_true, Bool.and_eq_true] at hpl
      have h1 := (hpl.1 st' hst'').1.1
      have hs : (Table.v5.entry st'.kind).sits = .policy := by rw [hkk]; rfl
      rw [hkk] at h1
      simp only [show (Kind.globalRule == Kind.lent) = false from rfl,
        show (Kind.globalRule == Kind.release) = false from rfl, Bool.false_and, Bool.false_or,
        Bool.false_eq_true, ite_false] at h1
      have h1 : (Table.v5.entry Kind.globalRule).sits.admits a.place = true := by
        simpa using h1
      have hs' : (Table.v5.entry Kind.globalRule).sits = .policy := rfl
      rw [hs'] at h1
      revert h1
      cases a.place <;> simp [Sits.admits]
    · have hp := hsb.2.2.2.1
      unfold payloadOk at hp
      rw [hkk] at hp
      rw [← hpl']
      cases hq : st'.payload with
      | names c u => rw [hq] at hp; simp at hp
      | body bd =>
        rw [hq] at hp
        cases bd with
        | rule r =>
          simp only [hga, Bool.not_true, Bool.false_or] at hp
          exact ⟨r, rfl, hp⟩
        | _ => simp at hp
  · rw [judge_refused_rule_iff] at hj
    have hr := refuser_rule_iff.mp hj.2.2
    have h5 := hr.2.2.2.2
    unfold ruleObjects at h5
    simp only [Bool.and_eq_true, List.any_eq_true, beq_iff_eq] at h5
    obtain ⟨-, st', hst', hk'⟩ := h5
    rw [idsOf_starts] at hst'
    obtain ⟨st, hst, hk⟩ := madeStarts_bwd a.id a.starts 0 st' hst'
    exact ⟨st, hst, by rw [← hk]; exact hk'.1⟩


/-! ## A property of every reached line (the tool of `Reached_Proofs`, on lines) -/

theorem whole_line_inv {t : Table} {P : Line → Prop}
    (hstep : ∀ (b : BaseRecord) (l : Line) (a : Act), P l → P (l.step t b a)) :
    ∀ (h : List Arrival) (w : Whole), P w.base.1 →
      (∀ n l, w.lanes.line n = some l → P l) →
      P (Whole.run t w h).base.1 ∧
        ∀ n l, (Whole.run t w h).lanes.line n = some l → P l := by
  intro h
  induction h with
  | nil => intro w h1 h2; exact ⟨h1, h2⟩
  | cons x rest ih =>
    intro w h1 h2
    apply ih (w.step t x)
    · cases x with
      | base a =>
        obtain ⟨a', ha'⟩ := Reached.baseStep_line t w.base a
        show P (baseStep t w.base a).1
        rw [ha']; exact hstep _ _ _ h1
      | lane m a => exact h1
    · cases x with
      | base a => exact h2
      | lane m a =>
        intro n l hl
        change (Store.step t w.base.2 w.lanes (m, a)).line n = some l at hl
        rw [Reached.Store.line_step] at hl
        split at hl
        · cases hx : w.lanes.line n with
          | none => rw [hx] at hl; cases hl
          | some l₀ =>
            rw [hx] at hl
            cases hl
            exact hstep _ _ _ (h2 n l₀ hx)
        · exact h2 n l hl

theorem reached_line_inv {t : Table} {P : Line → Prop} (hinit : ∀ s, P ⟨s, []⟩)
    (hstep : ∀ (b : BaseRecord) (l : Line) (a : Act), P l → P (l.step t b a)) :
    (∀ b l, ReachedBase t b l → P l) ∧ (∀ b l, ReachedLane t b l → P l) := by
  constructor
  · rintro b l ⟨w, ⟨d, ns, h, hd, -, rfl⟩, hw⟩
    have := (whole_line_inv hstep h (Whole.begin d ns) (hinit _)
      (fun n l hl => by rw [Reached.begin_line hl]; exact hinit _)).1
    have h2 : (Whole.run t (Whole.begin d ns) h).base.1 = l := by rw [hw]
    rw [← h2]; exact this
  · rintro b l ⟨w, n, ⟨d, ns, h, hd, -, rfl⟩, -, hw⟩
    exact (whole_line_inv hstep h (Whole.begin d ns) (hinit _)
      (fun n l hl => by rw [Reached.begin_line hl]; exact hinit _)).2 n l hw

/-! ## Law 54: the lane in a picked id -/

/-- What the line's record holds of lanes: each taken act of it passed the
sender's half, and a taken picked id carries the lane of the line's first. -/
def LaneKept (l : Line) : Prop :=
  ∀ j ∈ l.record, j.verdict = .taken → j.act.idOk = true ∧
    ∀ w ln n, j.act.id = .picked w ln n → l.laneOf = some ln

theorem answer_taken_lane {b : BaseRecord} {l : Line} {a : Act}
    (h : l.answer Table.v5 b a = .judged .taken) :
    ∀ x y, a.id.lane? = some x → l.laneOf = some y → x = y := by
  intro x y hx hy
  unfold Line.answer at h
  simp only [show Table.v5.idsOnce = true from rfl, Bool.not_true, Bool.false_eq_true,
    ite_false] at h
  cases hi : a.idOk with
  | false => simp [hi] at h
  | true =>
    simp only [hi, Bool.not_true, Bool.false_eq_true, ite_false] at h
    cases hh : l.held a.id with
    | some j => simp only [hh] at h; split at h <;> simp at h
    | none =>
      simp only [hh, hx, hy] at h
      refine Classical.byContradiction fun hne => ?_
      simp [hne] at h

theorem laneOf_append (l : Line) (j : Judged) (st : State) :
    ({ state := st, record := l.record ++ [j] } : Line).laneOf =
      l.laneOf.or (if j.act.idOk && j.verdict == .taken then j.act.id.lane? else none) := by
  simp [Line.laneOf, List.findSome?_append]

theorem laneKept_step (b : BaseRecord) (l : Line) (a : Act) (hl : LaneKept l) :
    LaneKept (l.step Table.v5 b a) := by
  unfold Line.step
  cases hans : l.answer Table.v5 b a with
  | used => exact hl
  | again v => exact hl
  | judged v =>
    simp only [hans]
    intro j hj hv
    rw [laneOf_append]
    simp only [List.mem_append, List.mem_singleton] at hj
    rcases hj with hj | rfl
    · obtain ⟨hok, hlane⟩ := hl j hj hv
      refine ⟨hok, fun w ln n hid => ?_⟩
      rw [hlane w ln n hid]; rfl
    · simp only at hv
      subst hv
      have hok := answer_taken_idOk (rfl : Table.v5.idsOnce = true) hans
      have hok' : (Table.v5.idsOf a).idOk = true := by
        unfold Act.idOk at hok ⊢
        rw [idsOf_id, idsOf_sender, idsOf_cause]; exact hok
      refine ⟨hok', fun w ln n hid => ?_⟩
      simp only [idsOf_id] at hid
      have hm := answer_taken_lane hans
      simp only [hid, hok', ActId.lane?, Bool.true_and, beq_self_eq_true, if_true]
      cases hlo : l.laneOf with
      | none => simp [idsOf_id, hid]
      | some y =>
        have := hm ln y (by simp [hid, ActId.lane?]) hlo
        subst this
        simp [hid, ActId.lane?, hok', idsOf_id]

theorem laneKept_reached : (∀ b l, ReachedBase Table.v5 b l → LaneKept l) ∧
    (∀ b l, ReachedLane Table.v5 b l → LaneKept l) :=
  reached_line_inv (fun s j hj => by simp at hj) (fun b l a h => laneKept_step b l a h)

/-- Law 54. -/
theorem anIdIsMadeForItsLane : Machine.Laws.anIdIsMadeForItsLane := by
  intro b l a j hn hans hj hv w w' ln n ln' n' hid hid'
  have hk : LaneKept l := by
    rcases hn with ⟨hb, -⟩ | ⟨hlane, -⟩
    · exact laneKept_reached.1 b l hb
    · exact laneKept_reached.2 b l hlane
  obtain ⟨-, hlane⟩ := hk j hj hv
  have hlane := hlane w' ln' n' hid'
  exact answer_taken_lane hans ln ln' (by simp [hid, ActId.lane?]) hlane



theorem step_policy_changed {b : BaseRecord} {l : Line} {a : Act}
    (h : policyOf (l.step Table.v5 b a).state ≠ policyOf l.state) :
    (l.step Table.v5 b a).record.length = l.record.length + 1 ∧
    ((l.step Table.v5 b a).record.getLast?.map (·.verdict)) = some .taken := by
  unfold Line.step at h ⊢
  cases hans : l.answer Table.v5 b a with
  | used => simp [hans] at h
  | again v => simp [hans] at h
  | judged v =>
    simp only [hans] at h ⊢
    by_cases hv : v = .taken
    · subst hv; simp
    · simp [hv] at h

theorem baseStep_split (b : BaseRecord) (l : Line) (a : Act) : ∃ a' : Act, a'.place = a.place ∧
    baseStep Table.v5 (l, b) a = (l.step Table.v5 b a',
     if (((match a'.place with | .policy | .person _ => true | _ => false) ||
        policyOf (l.step Table.v5 b a').state != policyOf l.state) &&
        (l.step Table.v5 b a').record.length == l.record.length + 1 &&
        (l.step Table.v5 b a').record.getLast?.any (·.verdict == .taken)) = true
      then b ++ [policyOf (l.step Table.v5 b a').state] else b) :=
  ⟨{ a with stamp := { a.stamp with base := b.length } }, rfl, by unfold baseStep; rfl⟩

theorem aBasePointCountsTheActsThatChangeThePolicy : Machine.Laws.aBasePointCountsTheActsThatChangeThePolicy := by
  intro b l a _
  obtain ⟨a', hpl, hy⟩ := baseStep_split b l a
  have key := @step_policy_changed b l a'
  rw [hy]
  generalize l.step Table.v5 b a' = l' at key ⊢
  rw [hpl] at *
  dsimp only
  have hplace : (match a.place with | Place.policy => true | Place.person _ => true | _ => false)
      = true ↔ (a.place = Place.policy ∨ ∃ p, a.place = Place.person p) := by
    cases a.place <;> simp
  have hcond : ((((match a.place with | Place.policy => true | Place.person p => true | x => false) ||
      policyOf l'.state != policyOf l.state) && l'.record.length == l.record.length + 1 &&
      Option.any (fun x => x.verdict == Verdict.taken) l'.record.getLast?) = true) ↔
      (l'.record.length = l.record.length + 1 ∧
        Option.map (fun x => x.verdict) l'.record.getLast? = some Verdict.taken ∧
        ((a.place = Place.policy ∨ ∃ p, a.place = Place.person p) ∨ policyOf l'.state ≠ policyOf l.state)) := by
    simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq, bne_iff_ne, ne_eq, hplace]
    cases hx : l'.record.getLast? with
    | none => simp
    | some j =>
      simp only [Option.any_some, Option.map_some, Option.some.injEq, beq_iff_eq]
      constructor
      · rintro ⟨⟨h1, h2⟩, h3⟩; exact ⟨h2, h3, h1⟩
      · rintro ⟨h2, h3, h1⟩; exact ⟨⟨h1, h2⟩, h3⟩
  refine ⟨fun hc => ?_, fun hnc => ?_⟩
  · rw [if_pos (hcond.mpr hc)]
  · have hn : ¬ (((((match a.place with | Place.policy => true | Place.person p => true | x => false) ||
      policyOf l'.state != policyOf l.state) && l'.record.length == l.record.length + 1 &&
      Option.any (fun x => x.verdict == Verdict.taken) l'.record.getLast?) = true)) :=
      fun h => hnc (hcond.mp h)
    rw [if_neg hn]
    refine ⟨rfl, Classical.byContradiction fun hne => hnc ?_⟩
    obtain ⟨k1, k2⟩ := key hne
    exact ⟨k1, k2, Or.inr hne⟩


theorem judge_congr_at {t : Table} {base base' : BaseRecord} {s : State} {a : Act}
    (hs : t.signInAtJudging = true)
    (h : base.at (judgingPoint t s a).base = base'.at (judgingPoint t s a).base) :
    judge t base s a = judge t base' s a := by
  have h' : base.at (judgingPoint t s (t.idsOf a)).base = base'.at (judgingPoint t s (t.idsOf a)).base := by
    rw [judgingPoint_idsOf]; exact h
  unfold judge
  simp only [hs, ite_true, h']

theorem lineStep_congr_at {t : Table} {base base' : BaseRecord} {l : Line} {a : Act}
    (hs : t.signInAtJudging = true)
    (h : base.at (judgingPoint t l.state a).base = base'.at (judgingPoint t l.state a).base) :
    l.step t base a = l.step t base' a := by
  have hj := judge_congr_at (s := l.state) (a := a) hs h
  simp only [Line.step, Line.answer, hj, h]

theorem at_last {b : BaseRecord} {P : Policy} (h : b.getLast? = some P) {m : Nat}
    (hm : b.length - 1 ≤ m) : b.at m = P := by
  unfold BaseRecord.at
  have h1 : min m (b.length - 1) = b.length - 1 := by omega
  rw [h1]
  rw [List.getLast?_eq_getElem?] at h
  simp [List.getD_eq_getElem?_getD, h]

theorem at_single (P : Policy) (m : Nat) : BaseRecord.at [P] m = P := by
  unfold BaseRecord.at
  simp [List.getD_eq_getElem?_getD]


theorem whole_base_inv {t : Table} {P : Line → BaseRecord → Prop}
    (hstep : ∀ (x : Line × BaseRecord) (a : Act), P x.1 x.2 →
      P (baseStep t x a).1 (baseStep t x a).2) :
    ∀ (h : List Arrival) (w : Whole), P w.base.1 w.base.2 →
      P (Whole.run t w h).base.1 (Whole.run t w h).base.2 := by
  intro h
  induction h with
  | nil => intro w h1; exact h1
  | cons x rest ih =>
    intro w h1
    apply ih (w.step t x)
    cases x with
    | base a => exact hstep w.base a h1
    | lane m a => exact h1

theorem reachedBase_inv {t : Table} {P : Line → BaseRecord → Prop}
    (hinit : ∀ d : Deploy, d.ok = true → P ⟨d.state, []⟩ [policyOf d.state])
    (hstep : ∀ (x : Line × BaseRecord) (a : Act), P x.1 x.2 →
      P (baseStep t x a).1 (baseStep t x a).2) :
    ∀ b l, ReachedBase t b l → P l b := by
  rintro b l ⟨w, ⟨d, ns, h, hd, -, rfl⟩, hw⟩
  have := whole_base_inv hstep h (Whole.begin d ns) (hinit d hd)
  rw [hw] at this
  exact this


/-- The base's record ends at the policy its line holds. -/
theorem lastIsPolicy : ∀ b l, ReachedBase Table.v5 b l → b.getLast? = some (policyOf l.state) := by
  refine reachedBase_inv (fun d _ => rfl) (fun x a hx => ?_)
  obtain ⟨a', hpl, hy⟩ := baseStep_split x.2 x.1 a
  have key := @step_policy_changed x.2 x.1 a'
  rw [hy]
  dsimp only
  generalize x.1.step Table.v5 x.2 a' = l' at key
  by_cases hc : ((((match a'.place with | Place.policy => true | Place.person p => true | x => false) ||
      policyOf l'.state != policyOf x.1.state) && l'.record.length == x.1.record.length + 1 &&
      Option.any (fun x => x.verdict == Verdict.taken) l'.record.getLast?) = true)
  · rw [if_pos hc]; simp
  · rw [if_neg hc]
    have hne : policyOf l'.state = policyOf x.1.state := by
      refine Classical.byContradiction fun hne => hc ?_
      obtain ⟨k1, k2⟩ := key hne
      have : (policyOf l'.state != policyOf x.1.state) = true := by simpa using hne
      cases hx : l'.record.getLast? with
      | none => rw [hx] at k2; simp at k2
      | some j =>
        rw [hx] at k2
        simp only [Option.map_some, Option.some.injEq] at k2
        simp [this, k1, k2]
    rw [hne]; exact hx

theorem baseStep_fst (b : BaseRecord) (l : Line) (a : Act) :
    (baseStep Table.v5 (l, b) a).1 = l.step Table.v5 b (a.atBasePoint b.length) := rfl

/-- Law 7. -/
theorem theBaseJudgesAnActByItsNewestPolicy : Machine.Laws.theBaseJudgesAnActByItsNewestPolicy := by
  intro b l a hr
  have hlast := lastIsPolicy b l hr
  rw [baseStep_fst]
  have hle := stamp_base_le_judgingPoint Table.v5 l.state (a.atBasePoint b.length)
  apply lineStep_congr_at rfl
  have h1 : b.length - 1 ≤ (judgingPoint Table.v5 l.state (a.atBasePoint b.length)).base := by
    simp [Act.atBasePoint] at hle ⊢; omega
  rw [at_last hlast h1, at_single]

end Machine.Proofs.Ed3.B_Judging

/-! ## False on the frozen core: law 59 (the breaker's history, checked in Lean) -/

namespace Machine.Proofs.Ed3.B_Judging.Break
open Machine Machine.Laws Machine.LawsPairs.B4

/-- A reached lane, and the next act at it, from a history of the whole. -/
theorem nextAtLane (h : List Arrival) (a : Act)
    (hok : Whole.pointsExist Table.v5 (Whole.begin bD [5]) h = true)
    (hl : (wOf h).lanes.line 5 = some (lineOf h))
    (hp : (judgingPoint Table.v5 (lineOf h).state a).base < (baseOf h).length) :
    nextActAt Table.v5 (baseOf h) (lineOf h) a :=
  Or.inr ⟨⟨wOf h, 5, ⟨bD, [5], h, by decide +kernel, hok, rfl⟩, rfl, hl⟩, hp⟩

def writeOnly : Right := { full with see := false, give := false }
def seeOnly : Right := { full with write := false, give := false }
def giveW : Act := bGive (pers 1) 70 S (.person 4) writeOnly
def W : Id := mid (pers 1) 70
def row1 : Act := bRow (pers 1) 71 [S]
def R1 : Id := mid (pers 1) 71
def hStand : List Arrival := L (h0 ++ [giveW, row1])
def endRow : Act :=
  { id := aid (pers 4) 72, sender := pers 4, place := .part 5, ends := [R1], standsOn := [W] }
/-- A see of part 5 given to person 4, which the act does not name. -/
def seeIt : Item :=
  { id := mid (pers 1) 999, kind := .given, holder := .person 4, payload := .body (.right seeOnly),
    src := some S, place := .part 5, root := .system }

/-- Law 59: a see she holds and the act does not name changes the words of a
refusal (`.live` to `.backed`): the judge's test of what an act ends reads every
right she holds. False at a reached line (`next-edition.md`, B_Judging prove). -/
theorem aVerdictReadsHerStandingOnlyFromTheIdsItNames_false :
    ¬ Machine.Laws.aVerdictReadsHerStandingOnlyFromTheIdsItNames := by
  intro h
  have hr : nextActAt Table.v5 (baseOf hStand) (lineOf hStand) endRow :=
    nextAtLane hStand endRow (by decide +kernel) (by decide +kernel) (by decide +kernel)
  have := h (baseOf hStand) (lineOf hStand) endRow seeIt hr (by decide +kernel)
    (Or.inr (Or.inl rfl)) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  revert this
  decide +kernel

end Machine.Proofs.Ed3.B_Judging.Break
