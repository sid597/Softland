import Machine.Contract
import Machine.Proofs.Ed4.Reached_Proofs
import Machine.NextAct
import Machine.Laws.B_Judging
import Machine.LawsPairs.B_Judging

/-!
# Section B (judging, laws 5 to 9, 54, 59): run 5's proofs, tier 1, frozen core 28c5f962

Copied from run 4's `Ed3/B_Judging_Proofs.lean` and `…Proofs2.lean`, mended on
edition 4. See `R5/sections/B_Judging-prove1.md`. No `sorry`, no
`native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed4.B_Judging
open Machine Machine.Contract Machine.Laws

/-! ## Helpers -/

/-- (Edition 4, D1) the judge's policy is the statement's `policyFor` with the
deploy's lock and first owner read from the state; every other field is the
same. -/
theorem policyFor_eq (b : BaseRecord) (s : State) (a : Act) :
    polOf Table.v5 b s a = (policyFor b s a).atDeploy s := by
  unfold policyFor polOf nowOf
  rw [judgingPoint_idsOf]
  rfl

theorem policyFor_ways (b : BaseRecord) (s : State) (a : Act) :
    (polOf Table.v5 b s a).ways = (policyFor b s a).ways := by
  rw [policyFor_eq]; rfl

theorem policyFor_agents (b : BaseRecord) (s : State) (a : Act) :
    (polOf Table.v5 b s a).agents = (policyFor b s a).agents := by
  rw [policyFor_eq]; rfl

theorem policyFor_cap (b : BaseRecord) (s : State) (a : Act) :
    (polOf Table.v5 b s a).cap = (policyFor b s a).cap := by
  rw [policyFor_eq]; rfl

theorem policyFor_globalRules (b : BaseRecord) (s : State) (a : Act) :
    (polOf Table.v5 b s a).globalRules = (policyFor b s a).globalRules := by
  rw [policyFor_eq]; rfl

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
      have := hB.2.2.2.2.2.2.1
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
  rw [← policyFor_ways]
  unfold siOf polOf
  simp only [show Table.v5.signInAtJudging = true from rfl, ite_true]
  rfl

theorem outsideOf_eq (b : BaseRecord) (s : State) (a : Act) :
    outsideOf Table.v5 b s a = draftStanding (policyFor b s a) s a := by
  unfold outsideOf rootsOf draftStanding
  simp only [show Table.v5.lanesAreMade = true from rfl, ite_true]
  rw [policyFor_eq]
  simp only [draftPairs, idsOf_sender]
  rfl

/- NOT CLOSED on edition 4: `anActComesThroughALiveSignInWay` (needs that the first item
a reached base starts is a key, so that `firstOwner = none` with a first-key act means
`started = []`) and `anActStandsOnlyOnRightsSheHolds` (law 28's everyone-held item and D13's
`namesSee` are not in the statement's `namesAsHers` / `seesItem`). Run 4's proofs, kept
as a comment for the next tier; they do not build on this core.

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


-/

/-- The line of the next act's line says which it is (D2). -/
theorem nextAct_line {b : BaseRecord} {l : Line} {a : Act} (h : nextActAt Table.v5 b l a) :
    l.state.line = .base ∨ ∃ n, l.state.line = .lane n := by
  rcases h with ⟨hb, -⟩ | ⟨hl, -⟩
  · exact Or.inl (Reached.aReachedBaseSaysItIsTheBase hb)
  · exact Or.inr (Reached.aReachedLaneIsALane hl)

/- Taken out after neon (run 5, stage 4): the statement's words changed
(`R5/sections/B_Judging-after-neon.md`); mended in `B_Judging_Proofs3.lean`.

/-- Law 9. -/
theorem aGlobalRuleLooksOnlyAtTheAct : Machine.Laws.aGlobalRuleLooksOnlyAtTheAct := by
  intro b l a hn
  refine ⟨fun hj st hst hk => ?_, fun hj => ?_⟩
  · obtain ⟨st', hst', hk', hpl'⟩ := madeStarts_fwd a.id a.starts 0 st hst
    have hst'' : st' ∈ (Table.v5.idsOf a).starts := by rw [idsOf_starts]; exact hst'
    have hB := Backed_iff.mp (judge_taken_backed hj)
    have hsb := startBacked_iff.mp (hB.2.2.2.2.2.2.2.2.1 st' hst'')
    have hga : Table.v5.code.globalByAct = true := rfl
    have hkk : st'.kind = .globalRule := by rw [hk', hk]
    refine ⟨?_, ?_, ?_⟩
    · have hbo := hsb.1
      have he : (Table.v5.entry st'.kind).baseOnly = true := by rw [hkk]; rfl
      have := hbo
      simp only [he, Bool.not_true, Bool.false_or] at this
      unfold inBase isBase at this
      rcases nextAct_line hn with hln | ⟨n, hln⟩
      · exact hln
      · rw [hln] at this; simp at this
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
    · have hp := hsb.2.2.2.2.1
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
-/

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

theorem reached_line_inv {t : Table} {P : Line → Prop} (hb0 : P ⟨{ line := .base }, []⟩)
    (hl0 : ∀ n, P ⟨{ line := .lane n }, []⟩)
    (hstep : ∀ (b : BaseRecord) (l : Line) (a : Act), P l → P (l.step t b a)) :
    (∀ b l, ReachedBase t b l → P l) ∧ (∀ b l, ReachedLane t b l → P l) := by
  constructor
  · rintro b l ⟨w, ⟨ns, h, -, rfl⟩, hw⟩
    have := (whole_line_inv hstep h (Whole.empty t ns) hb0
      (fun n l hl => by rw [Reached.empty_line hl]; exact hl0 n)).1
    have h2 : (Whole.run t (Whole.empty t ns) h).base.1 = l := by rw [hw]
    rw [← h2]; exact this
  · rintro b l ⟨w, n, ⟨ns, h, -, rfl⟩, -, hw⟩
    exact (whole_line_inv hstep h (Whole.empty t ns) hb0
      (fun n l hl => by rw [Reached.empty_line hl]; exact hl0 n)).2 n l hw

/-! ## Law 54: the lane in a picked id (D2: from the gate, no invariant) -/

/-- Law 54 (D2). A line that says which it is judges a picked id only against
its own number, the base's being the code's one constant. -/
theorem anIdIsMadeForItsLane : Machine.Laws.anIdIsMadeForItsLane := by
  intro b l a _ hans w ln n hid
  unfold Line.answer at hans
  simp only [show Table.v5.idsOnce = true from rfl, Bool.not_true, Bool.false_eq_true,
    ite_false] at hans
  cases hi : a.idOk with
  | false => simp [hi] at hans
  | true =>
    simp only [hi, Bool.not_true, Bool.false_eq_true, ite_false] at hans
    cases hh : l.held a.id with
    | some j => simp only [hh] at hans; split at hans <;> simp at hans
    | none =>
      simp only [hh] at hans
      refine ⟨fun hb => ?_, fun m hm => ?_⟩
      · refine Classical.byContradiction fun hne => ?_
        simp [hid, ActId.lane?, hb, hne] at hans
      · refine Classical.byContradiction fun hne => ?_
        simp [hid, ActId.lane?, hm, hne] at hans

/- Run 4's lane machinery (an invariant of the record), no longer needed.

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
  reached_line_inv (fun j hj => by simp at hj) (fun n j hj => by simp at hj)
    (fun b l a h => laneKept_step b l a h)

-/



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
  ⟨{ a with stamp := { a.stamp with base := b.length - 1 } }, rfl, by unfold baseStep; rfl⟩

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
    (hinit : P ⟨{ line := .base }, []⟩ [policyOf { line := .base }])
    (hstep : ∀ (x : Line × BaseRecord) (a : Act), P x.1 x.2 →
      P (baseStep t x a).1 (baseStep t x a).2) :
    ∀ b l, ReachedBase t b l → P l b := by
  rintro b l ⟨w, ⟨ns, h, -, rfl⟩, hw⟩
  have := whole_base_inv hstep h (Whole.empty t ns) hinit
  rw [hw] at this
  exact this


/-- The base's record ends at the policy its line holds. -/
theorem lastIsPolicy : ∀ b l, ReachedBase Table.v5 b l → b.getLast? = some (policyOf l.state) := by
  refine reachedBase_inv rfl (fun x a hx => ?_)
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
    (baseStep Table.v5 (l, b) a).1 = l.step Table.v5 b (a.atBasePoint (b.length - 1)) := rfl

/-- Law 7 (edition 4, D10: the stamp is the newest point that exists). -/
theorem theBaseJudgesAnActByItsNewestPolicy : Machine.Laws.theBaseJudgesAnActByItsNewestPolicy := by
  intro b l a hr
  have hlast := lastIsPolicy b l hr
  rw [baseStep_fst]
  have hle := stamp_base_le_judgingPoint Table.v5 l.state (a.atBasePoint (b.length - 1))
  apply lineStep_congr_at rfl
  have h1 : b.length - 1 ≤ (judgingPoint Table.v5 l.state (a.atBasePoint (b.length - 1))).base := by
    simp [Act.atBasePoint] at hle ⊢; omega
  rw [at_last hlast h1, at_single]

/-! ## Laws 9, 13, 39 (through the contract; copied from `Ed3/B_Judging_Proofs2`) -/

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

/-- An act that starts anything but an owner state, of a kind whose level is
`n`, is at level at least `n` at any point (C_StoredCode prove 1's lemma,
generalised from the row to any such kind). -/
theorem level_ge (t : Table) (s : State) (now : Stamp)
    (a : Act) (st : Start) (hst : st ∈ a.starts) (hk : (st.kind == .ownerState) = false)
    (n : Nat) (hn : (t.entry st.kind).level = .is n) :
    n ≤ levelAt t s now a := by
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
              have hn : startsState a = none := by
                unfold startsState; rw [hl]; simp; intro h; simp [h] at hk
              rw [hn] at hss; cases hss
            | cons y ys => simp
        simp [hl1]
  have htm : timerOnShape s.started (contentOf a) = false := by
    have hfk : (Start.forContent a st).kind = st.kind := by
      unfold Start.forContent; split <;> rfl
    obtain ⟨y, hy, hyk⟩ : ∃ y ∈ (contentOf a).starts, (y.kind == .ownerState) = false :=
      ⟨bodyAll (Start.inAct a.id (Start.forContent a st)), List.mem_map.2 ⟨st, hst, rfl⟩, by
        show ((Start.forContent a st).kind == .ownerState) = false
        rw [hfk]; exact hk⟩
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
  have hlev : n ≤ a.level t s.started := by
    unfold Act.level
    apply maxOf_ge
    apply List.mem_append_left
    refine List.mem_map.2 ⟨st, hst, ?_⟩
    simp only [hn]
  unfold levelAt
  simp only [hrs, htm, Bool.and_false, Bool.or_false, Bool.false_eq_true, ↓reduceIte]
  exact hlev

/-- Each start of an act is, with a made id, a start of the act as the gate
reads it. -/
theorem madeStarts_with (x : ActId) : ∀ (sts : List Start) (i : Nat), ∀ st ∈ sts,
    ∃ k, ({ st with id := ⟨x, k⟩ } : Start) ∈ madeStarts x i sts := by
  intro sts
  induction sts with
  | nil => intro i st h; cases h
  | cons s0 rest ih =>
    intro i st h
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨i, List.mem_cons_self ..⟩
    · obtain ⟨k, hk⟩ := ih (i + 1) st h
      exact ⟨k, List.mem_cons_of_mem _ hk⟩

/-- A rule that objects to nothing without the rows objects to nothing with
them: given no rows, a rule that reads the part refuses (`bySee`); one that
does not read it says the same on any rows. -/
theorem objects_none_some {r : Rule} {st : Start} {rs : List Item}
    (h : r.objects true st none = false) : r.objects true st (some rs) = false := by
  unfold Rule.objects at h ⊢
  cases hq : st.payload with
  | names c u => rfl
  | body bd =>
    rw [hq] at h
    cases bd with
    | row v d =>
      simp only at h ⊢
      cases r with
      | valueAtMost n => simpa [Rule.actOnly, Rule.says] using h
      | rowsAtMost n => simp [Rule.actOnly, Rule.reads] at h
      | bigRowsAtMost over n =>
        simp only [Rule.actOnly, Rule.reads, hq, Bool.false_eq_true, ↓reduceIte, Bool.not_true,
          Bool.false_or] at h
        simp only [Rule.says]
        cases v <;> simp_all <;> intro _ <;> omega
      | stale m =>
        simp only [Rule.actOnly, Rule.reads, Bool.false_eq_true, ↓reduceIte, Bool.not_true,
          Bool.false_or, Bool.and_eq_false_iff] at h
        simp only [Rule.says]
        cases hr : st.replaces with
        | none => rfl
        | some x =>
          rw [hr] at h
          rcases h with h | h
          · simp at h
          · have : m = .never := by simpa using h
            subst this; rfl
    | _ => rfl

theorem aTakenRowMeetsEveryRule : Machine.Laws.aTakenRowMeetsEveryRule := by
  intro b l a _ hj st hst hk
  obtain ⟨k, hmem⟩ := madeStarts_with a.id a.starts 0 st hst
  have hmem' : ({ st with id := ⟨a.id, k⟩ } : Start) ∈ (Table.v5.idsOf a).starts := by
    rw [idsOf_starts]; exact hmem
  have hB := judge_taken_backed hj
  have hp := startBacked_payloadOk (Backed_starts hB _ hmem')
  have h3 : 3 ≤ levelAt Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a) :=
    level_ge Table.v5 l.state _ _ _ hmem' (by simp [hk]) 3 (by simp [hk]; rfl)
  have hr := judge_taken_refusal hj
  unfold refusal at hr
  have hro := (refuser_none_iff.mp hr).2.2.2.2
  have hany : (Table.v5.idsOf a).starts.any (fun st => st.kind == .row &&
      ((viewOf Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents).rules.any
          (fun r => r.objects Table.v5.code.rulesBySee st
            (viewOf Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents).rows) ||
        (polOf Table.v5 b l.state a).globalRules.any (fun r =>
          r.objects Table.v5.code.rulesBySee st
            (if Table.v5.code.globalByAct then none else
              (viewOf Table.v5 l.state (Table.v5.idsOf a)
                (polOf Table.v5 b l.state a).agents).rows)))) = false := by
    unfold ruleObjects at hro
    rw [Bool.and_eq_false_iff] at hro
    rcases hro with h | h
    · simp only [decide_eq_false_iff_not] at h; omega
    · exact h
  have hone := List.any_eq_false.1 hany _ hmem'
  simp only [hk, beq_self_eq_true, Bool.true_and, Bool.or_eq_true, List.any_eq_true] at hone
  have hpart : ∀ r ∈ (viewOf Table.v5 l.state (Table.v5.idsOf a)
      (polOf Table.v5 b l.state a).agents).rules,
      r.objects true st (viewOf Table.v5 l.state (Table.v5.idsOf a)
        (polOf Table.v5 b l.state a).agents).rows = false := by
    intro r hr
    apply Bool.eq_false_iff.2
    intro h'
    exact hone (Or.inl ⟨r, hr, h'⟩)
  have hglob : ∀ r ∈ (polOf Table.v5 b l.state a).globalRules,
      r.objects true st none = false := by
    intro r hr
    apply Bool.eq_false_iff.2
    intro h'
    exact hone (Or.inr ⟨r, hr, h'⟩)
  -- the rows the judge gives are the statement's `rowsFor`
  have hrows : (viewOf Table.v5 l.state (Table.v5.idsOf a)
      (polOf Table.v5 b l.state a).agents).rows = l.state.rowsFor a := by
    simp only [viewOf, State.rowsFor, idsOf_place, stood, idsOf_standsOn, idsOf_sender] <;> rfl
  have hpart' : ∀ r ∈ rulesOf Table.v5 l.state a.place,
      r.objects true st (l.state.rowsFor a) = false := by
    intro r hm
    rw [← hrows]
    exact hpart r (by simpa [viewOf, idsOf_place] using hm)
  have hrs : ∀ it ∈ l.state.started, ∀ r, it.kind = .rule → it.place = a.place →
      isLatest l.state.started it = true → it.payload = .body (.rule r) →
      r ∈ (l.state.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest l.state.started it)).filterMap
          ruleOf := by
    intro it hit r h1 h2 h3 h4
    refine List.mem_filterMap.2 ⟨it, List.mem_filter.2 ⟨hit, by simp [h1, h2, h3]⟩, ?_⟩
    simp [ruleOf, h4]
  refine ⟨fun it hit r h1 h2 h3' h4 => ?_, fun hns => ?_, fun r hr' => ?_⟩
  · apply hpart'
    dsimp only [rulesOf]
    split
    · exact List.mem_append_left _ (hrs it hit r h1 h2 h3' h4)
    · exact hrs it hit r h1 h2 h3' h4
  · apply hpart'
    dsimp only [rulesOf]
    have hany2 : ((l.state.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest l.state.started it)).filterMap
          ruleOf).any Rule.isStale = false := by
      rw [List.any_eq_false]
      intro r hr
      obtain ⟨it, hit, hro⟩ := List.mem_filterMap.1 hr
      obtain ⟨hit, hc⟩ := List.mem_filter.1 hit
      simp only [Bool.and_eq_true, beq_iff_eq] at hc
      have hp : it.payload = .body (.rule r) := by
        unfold ruleOf at hro
        split at hro
        · rename_i r' hp; cases hro; exact hp
        · cases hro
      simp [hns it hit r hc.1.1 hc.1.2 hc.2 hp]
    simp only [show Table.v5.staleIsARule = true from rfl, hany2, Bool.not_false, Bool.and_self,
      ite_true]
    exact List.mem_append_right _ (List.mem_singleton.2 rfl)
  · rw [← policyFor_globalRules] at hr'
    exact hglob r hr'

/-! ## Law 51: the core's half of `aTakenWriteIsWithinTheLimitInForce`

Through the contract (`judge_taken_refusal`, `refuser_none_iff`, `limitObjects`,
and `level_ge`): what a taken write in a part leaves is, by the core's own count
(`countFor`, which counts what stands, D11), within the limit in force. The
statement says it of `writesCountedTo`, read from the record. The step from the
one to the other is not proved here: see the report. -/

theorem counted_length (x : ActId) : ∀ (i : Nat) (sts : List Start),
    ((madeStarts x i sts).filter (fun s => s.kind.counted)).length =
      (sts.filter (fun s => s.kind.counted)).length
  | _, [] => rfl
  | i, s :: rest => by
    simp only [madeStarts, List.filter_cons]
    split
    · simp [counted_length x (i + 1) rest]
    · exact counted_length x (i + 1) rest

theorem taken_write_core {b : BaseRecord} {l : Line} {a : Act}
    (hj : judge Table.v5 b l.state a = .taken) (hpl : ∃ n, a.place = .part n)
    (hs : ∃ st ∈ a.starts,
      st.kind = .row ∨ st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release) :
    ∀ m, limitInForce (viewOf Table.v5 l.state (Table.v5.idsOf a)
        (polOf Table.v5 b l.state a).agents).limit (polOf Table.v5 b l.state a).cap = some m →
      countFor Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents +
        (a.starts.filter (fun s => s.kind.counted)).length ≤ m := by
  intro m hm
  have hr := judge_taken_refusal hj
  unfold refusal at hr
  have hlim := (refuser_none_iff.mp hr).2.2.2.1
  unfold limitObjects at hlim
  obtain ⟨st, hst, hk⟩ := hs
  obtain ⟨k, hmem⟩ := madeStarts_with a.id a.starts 0 st hst
  have hmem' : ({ st with id := ⟨a.id, k⟩ } : Start) ∈ (Table.v5.idsOf a).starts := by
    rw [idsOf_starts]; exact hmem
  have hown : (st.kind == .ownerState) = false := by
    rcases hk with h | h | h | h <;> rw [h] <;> rfl
  have hlev : 2 ≤ levelAt Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a) := by
    rcases hk with h | h | h | h
    · have := level_ge Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a) _ hmem'
        (by show (st.kind == .ownerState) = false; exact hown) 3
        (by show (Table.v5.entry st.kind).level = _; rw [h]; rfl)
      omega
    all_goals
      exact level_ge Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a) _ hmem'
        (by show (st.kind == .ownerState) = false; exact hown) 2
        (by show (Table.v5.entry st.kind).level = _; rw [h]; rfl)
  obtain ⟨n, hn⟩ := hpl
  have hplace : (Table.v5.idsOf a).place = .part n := by
    rw [idsOf_place, hn]
  have hcl : ((Table.v5.idsOf a).starts.filter (fun s => s.kind.counted)).length =
      (a.starts.filter (fun s => s.kind.counted)).length := by
    rw [idsOf_starts]; exact counted_length a.id 0 a.starts
  rw [hm, hplace] at hlim
  simp only [hlev, decide_true, Bool.true_and, Bool.and_eq_false_iff, decide_eq_false_iff_not,
    Bool.true_eq_false, false_or] at hlim
  have hv : (viewOf Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents).count =
      countFor Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents := rfl
  rw [hv, hcl] at hlim
  omega

end Machine.Proofs.Ed4.B_Judging
