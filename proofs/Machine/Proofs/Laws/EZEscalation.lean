import Machine.Proofs.Laws.EZBasic

/-!
# Non-escalation (`Machine/Laws.lean`; laws 17, 21, 22, 24, 32, 52, 53, 56):
its second and third parts

`nonEscalation` is one statement in three parts. The second (nobody adds a
key for another person) and the third (nobody puts off another's removal by
silence) are proved here, each as a theorem of its own. The first is not
proved: see the report.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Laws
open Machine Machine.Proofs

/-- Non-escalation, the second part: a key that a taken act starts is its
sender's own. -/
theorem nonEscalation_keys :
    inEveryLine (fun base l a => l.answer Table.v3 base a = .judged .taken →
      ∀ st ∈ a.starts, st.kind = .key → st.holder = a.sender.who) := by
  intro s _
  refine ⟨fun base h a ha st hst hk => ?_, fun h a ha st hst hk => ?_⟩
  all_goals
    have hb := (backed_parts (judge_taken (answer_taken ha)).2.1).2.1 st hst
    obtain ⟨p, h1, h2, -⟩ := ownKey_start (by rw [hk]; rfl) hb
    rw [h1, h2]

/-- An "I am here" and a voice are held by the sender of the act that starts
them. -/
theorem answer_holder {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} (h : payloadOk t a started ended si st = true)
    (hk : st.kind = .here ∨ st.kind = .voice) : st.holder = a.sender.who := by
  unfold payloadOk at h
  rcases hk with hk | hk <;> rw [hk] at h <;> split at h <;> simp_all

theorem openChallenges_append (t : Table) (p : Nat) (m : List Item)
    (hm : m.any (answers t p) = false) :
    ∀ l : List Item, openChallenges t p (l ++ m) = openChallenges t p l ++ openChallenges t p m
  | [] => rfl
  | it :: rest => by
    have ih := openChallenges_append t p m hm rest
    simp only [List.cons_append, openChallenges, List.any_append, hm, Bool.or_false, ih]
    split <;> simp

/-- Non-escalation, the third part: once an owner's time has run out, it has
still run out after any act that she did not send herself. -/
theorem nonEscalation_silence :
    ∀ (base : BaseRecord) (l : Line) (a : Act) (timer : Option Nat) (now : Stamp) (d : Nat),
      a.sender.who ≠ .person d →
      timedOut Table.v3 l.state.started timer now d = true →
      timedOut Table.v3 (l.step Table.v3 base a).state.started timer now d = true := by
  intro base l a timer now d hne ht
  rcases lineStep_cases Table.v3 base l a with h | ⟨-, hj, h⟩
  · rw [h]; exact ht
  · rw [h, take_started]
    have hm : (newItems a (judgingPoint Table.v3 l.state a)).any (answers Table.v3 d) = false := by
      refine List.any_eq_false.2 fun it hit hans => ?_
      obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hit
      have hp := (startBacked_parts ((backed_parts (judge_taken hj).2.1).2.1 st hst)).2
      simp only [answers, Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true,
        show Table.v3.anyFixedActAnswers = false from rfl, Bool.false_and, or_false] at hans
      obtain ⟨hh, hk⟩ := hans
      have hk' : st.kind = .here ∨ st.kind = .voice := by
        rcases hk with (hk | ⟨hk, -⟩) | hk
        · exact .inl hk
        · exact .inr hk
        · simp at hk
      exact hne ((answer_holder hp hk').symm.trans hh)
    unfold timedOut at ht ⊢
    cases timer with
    | none => cases ht
    | some set =>
      simp only at ht ⊢
      rw [openChallenges_append _ _ _ hm, List.any_append, ht, Bool.true_or]

/-! ## The first part, on the hypothesis that a well-made state stays well made

`Laws.aWellMadeStateStaysWellMade` is a statement of section D, which the
other half proves. The first part of non-escalation is proved here from it,
and the whole statement with it (`nonEscalation_of_wellMade`). -/

/-- A start that the table gives to W of the owner state. -/
theorem winning_start' {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} (e1 : (t.entry st.kind).startedBy = .winning)
    (h : startBacked t a started ended now si st = true) :
    tBacked t a started now = true ∨ (makes t a started = true ∧ st.kind = .ownerState) := by
  simp only [startBacked, e1, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at h
  rcases h.2 with h | h
  · exact .inl h
  · exact .inr ⟨h.1.1, h.1.2⟩

/-- Every act that takes T passed on W of the owner state. -/
theorem takesT_tBacked {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v3 base s a = .taken) (ht : takesT s a = true) :
    tBacked Table.v3 a s.started (judgingPoint Table.v3 s a) = true := by
  obtain ⟨-, hb, -⟩ := judge_taken hj
  obtain ⟨-, -, -, -, hbs, hbe⟩ := backed_all hb
  unfold takesT at ht
  simp only [Bool.or_eq_true, Bool.and_eq_true, List.any_eq_true, beq_iff_eq,
    Bool.not_eq_true'] at ht
  rcases ht with (⟨⟨st, hst, hk⟩, hm⟩ | ⟨st, hst, hk⟩) | ⟨e, he, hfe⟩
  · rcases winning_start' (by rw [hk]; rfl) (hbs st hst) with h | ⟨h, -⟩
    · exact h
    · rw [hm] at h; cases h
  · rcases hk with hk | ⟨hp, hn⟩
    · rcases winning_start' (by rw [hk]; rfl) (hbs st hst) with h | ⟨-, h⟩
      · exact h
      · rw [hk] at h; cases h
    · obtain ⟨-, e2, -⟩ := piece_entry hp
      rcases winningOrHanded_start e2 (hbs st hst) with h | h
      · exact h
      · exact absurd h (by unfold standsOnHandOf at hn; rw [hn]; simp)
  · have hb := hbe e he
    unfold endBacked at hb
    cases hf : find s.started e with
    | none => rw [hf] at hfe; cases hfe
    | some it =>
      rw [hf] at hb hfe
      simp only [Option.any_some, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq,
        bne_iff_ne, ne_eq, Bool.not_eq_true'] at hb hfe
      rcases hfe with (hk | ⟨hk, hh⟩) | ⟨hp, hn⟩
      · rw [show (Table.v3.entry it.kind).endedBy = [.winning] by rw [hk]; rfl] at hb
        simpa using hb
      · have : (Table.v3.entry it.kind).endedBy = [.holder, .winning] := by
          rcases hk with (hk | hk) | hk <;> rw [hk] <;> rfl
        rw [this] at hb
        simp only [List.any_cons, List.any_nil, Bool.or_false, Bool.or_eq_true, beq_iff_eq] at hb
        rcases hb with hb | hb
        · exact absurd hb hh
        · exact hb
      · obtain ⟨-, -, e3⟩ := piece_entry hp
        rcases e3 with e3 | e3 <;> rw [e3] at hb
        · cases hb
        · simp only [List.any_cons, List.any_nil, Bool.or_false, Bool.or_eq_true] at hb
          rcases hb with hb | hb
          · exact hb
          · exact absurd hb (by unfold standsOnHandOf at hn; rw [hn]; simp)

/-- The core's check of a removal by silence says what `removesBySilence`
says. -/
theorem removes_of_bySilence {a : Act} {started : List Item} {now : Stamp} {os : OwnerState}
    (h : bySilence Table.v3 a started now os (votersOf a started) = true) :
    removesBySilence started now a os := by
  unfold bySilence at h
  cases hs : startsState a with
  | none => rw [hs] at h; cases h
  | some os' =>
    rw [hs] at h
    simp only [Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true', List.isEmpty_eq_false_iff,
      List.all_eq_true, List.any_eq_true] at h
    obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := h
    refine ⟨h1, h2, fun o ho => ?_, by rw [hs, h4], h5⟩
    obtain ⟨seat, hseat, hs1, hs2⟩ := h3 o ho
    exact ⟨seat, hseat, hs1, hs2⟩

/-- What the record holds of every voice in the line: a taken act of its
holder started it, and it comes from an ownership of hers. -/
def VoicesKept (l : Line) : Prop :=
  ∀ v ∈ l.state.started, v.kind = .voice →
    (∃ j ∈ l.record, j.verdict = .taken ∧ j.act.sender.who = v.holder ∧
      ∃ st ∈ j.act.starts, st.kind = .voice ∧ st.id = v.id) ∧
    ∃ o ow, v.src = some o ∧ find l.state.started o = some ow ∧ ow.kind = .ownership ∧
      ow.holder = v.holder

theorem voicesKept_step (base : BaseRecord) (l : Line) (a : Act) (h : VoicesKept l) :
    VoicesKept (l.step Table.v3 base a) := by
  intro v hv hk
  have hrec : ∀ j ∈ l.record, j ∈ (l.step Table.v3 base a).record := by
    intro j hj
    rw [lineStep_record]
    split <;> simp [hj]
  rcases lineStep_cases Table.v3 base l a with hs | ⟨ha, hj, hs⟩
  · rw [hs] at hv ⊢
    obtain ⟨⟨j, hjr, h1⟩, h2⟩ := h v hv hk
    exact ⟨⟨j, hrec j hjr, h1⟩, h2⟩
  · rw [hs] at hv ⊢
    rw [take_started] at hv ⊢
    rcases List.mem_append.1 hv with hv | hv
    · obtain ⟨⟨j, hjr, h1⟩, o, ow, h2, h3, h4⟩ := h v hv hk
      exact ⟨⟨j, hrec j hjr, h1⟩, o, ow, h2, find_append h3, h4⟩
    · obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hv
      have hp := (startBacked_parts ((backed_parts (judge_taken hj).2.1).2.1 st hst)).2
      have hh : st.holder = a.sender.who := answer_holder hp (.inr hk)
      refine ⟨⟨⟨a, .taken, judgingPoint Table.v3 l.state a, actRoot a l.state.started⟩, ?_, rfl,
        hh.symm, st, hst, hk, rfl⟩, ?_⟩
      · rw [lineStep_record, ha]; simp
      · unfold payloadOk at hp
        simp only at hk
        rw [hk] at hp
        split at hp
        case h_17 =>
          simp only [Bool.and_eq_true] at hp
          obtain ⟨⟨⟨-, h1⟩, -⟩, -⟩ := hp
          obtain ⟨ow, hb, hP⟩ := (Option.any_eq_true _ _).1 h1
          obtain ⟨o, ho, hfo⟩ := Option.bind_eq_some_iff.1 hb
          simp only [Bool.and_eq_true, beq_iff_eq] at hP
          exact ⟨o, ow, ho, find_append hfo, hP.1.1, hP.1.2.trans hh.symm⟩
        all_goals simp_all

theorem voicesKept_runL (base : BaseRecord) :
    ∀ (h : List Act) (l : Line), VoicesKept l → VoicesKept (runL Table.v3 base l h)
  | [], _, hl => hl
  | a :: h, l, hl => by
    rw [runL_cons]
    exact voicesKept_runL base h _ (voicesKept_step base l a hl)

theorem voicesKept_runBase :
    ∀ (h : List Act) (x : Line × BaseRecord), VoicesKept x.1 →
      VoicesKept (h.foldl (baseStep Table.v3) x).1
  | [], _, hx => hx
  | a :: h, x, hx => by
    rw [List.foldl_cons]
    exact voicesKept_runBase h _ (voicesKept_step _ _ _ hx)

theorem voicesKept_begun {s : State} (hs : s.wellBegun = true) : VoicesKept ⟨s, []⟩ := by
  intro v hv hk
  simp only [State.wellBegun, Bool.and_eq_true, List.all_eq_true, bne_iff_ne, ne_eq] at hs
  exact absurd hk (hs.2 v hv)

/-- The first part, for one line: its state is well made and its voices are
kept. -/
theorem backed_of_kept {base : BaseRecord} {l : Line} {a : Act} (hw : l.state.wellMade = true)
    (hv : VoicesKept l) (hj : judge Table.v3 base l.state a = .taken)
    (ht : takesT l.state a = true) :
    backedByTheirOwners l (judgingPoint Table.v3 l.state a) a := by
  have htb := takesT_tBacked hj ht
  obtain ⟨hl, -, -⟩ := judge_taken hj
  have hstd := (live_parts hl).2.2.2.1
  obtain ⟨hd, hsound, hsh⟩ := wellMade_parts hw
  have hown : l.state.ownersAsSaid = true := by
    simp only [State.wellMade, Bool.and_eq_true] at hw; exact hw.2
  unfold tBacked at htb
  cases hos : ownerState l.state.started with
  | none => rw [hos] at htb; cases htb
  | some y =>
    obtain ⟨x, os⟩ := y
    rw [hos] at htb
    simp only [Bool.and_eq_true, Bool.or_eq_true, List.all_eq_true] at htb
    obtain ⟨⟨⟨-, -⟩, hvs⟩, hwin⟩ := htb
    refine ⟨x, os, hos, fun v hvc => ?_, ?_⟩
    · have hvs := hvs v hvc
      obtain ⟨hvi, hvk⟩ : v ∈ (a.standsOn.filterMap (find l.state.started)) ∧ v.kind = .voice := by
        simpa [citedVoices, List.mem_filter] using hvc
      obtain ⟨i, hi, hfi⟩ := List.mem_filterMap.1 hvi
      have hid := find_id hfi
      subst hid
      have hvm := find_mem hfi
      have hst := hstd _ hi
      -- what the gate asked of the voice
      revert hvs
      cases hp : v.payload with
      | body _ => simp
      | names c under =>
        intro hvs
        simp only [Bool.and_eq_true, beq_iff_eq, Option.any_eq_true,
          show Table.v3.voiceKeepsState = true from rfl,
          show Table.v3.voiceDiesWithState = true from rfl, Bool.not_true, Bool.false_or,
          List.any_eq_true, ite_true] at hvs
        obtain ⟨⟨hc, hu⟩, -⟩ := hvs
        refine ⟨hst, by rw [hc, hu], ?_⟩
        -- the ownership the voice comes from stands, and the owner state seats it
        obtain ⟨⟨j, hjr, hjt, hjs, hjst⟩, o, ow, hso, hfo, hok, hoh⟩ := hv v hvm hvk
        have hvsl : v.slot = none := by
          have e : (Table.v3.entry v.kind).lasts = .whileSource := by rw [hvk]; rfl
          have := hsh v hvm
          simp only [Item.shaped, e, Bool.and_eq_true, Option.isNone_iff_eq_none] at this
          exact this.2
        rw [stands_eq_chainLive hfi hvsl] at hst
        obtain ⟨v', hv', -, hch⟩ := chainLive_succ.1 hst
        rw [hfi] at hv'; cases hv'
        have hhang : v.hangs = true := by
          have e : (Table.v3.entry v.kind).lasts = .whileSource := by rw [hvk]; rfl
          have := hsh v hvm
          simp only [Item.shaped, e, Bool.and_eq_true] at this
          exact this.1.1
        rcases hch with hch | ⟨j', hj', hch⟩
        · rw [hhang] at hch; cases hch
        rw [hso] at hj'; cases hj'
        obtain ⟨ow', hfo', hne, -⟩ := chainLive_succ.1 (chainLive_fuel_succ hch)
        rw [hfo] at hfo'; cases hfo'
        have hid := find_id hfo
        subst hid
        simp only [State.ownersAsSaid, hos, Bool.and_eq_true, List.all_eq_true, List.any_eq_true,
          beq_iff_eq] at hown
        obtain ⟨seat, hseat, hsid, hsp⟩ := hown.1 ow (List.mem_filter.2 ⟨find_mem hfo, by
          simp [hok, hne]⟩)
        refine ⟨seat, hseat, by rw [hso, hsid], by rw [← hoh, hsp], j, hjr, hjt, ?_, hjst⟩
        rw [hjs, ← hoh, hsp]
    · rcases hwin with h | h
      · exact .inl h
      · exact .inr (removes_of_bySilence h)

/-- Non-escalation, from `aWellMadeStateStaysWellMade` (section D). -/
theorem nonEscalation_of_wellMade (hw : Machine.Laws.aWellMadeStateStaysWellMade) :
    Machine.Laws.nonEscalation := by
  refine ⟨fun s hs => ?_, nonEscalation_silence⟩
  have hwm : s.wellMade = true := by
    simp only [State.wellBegun, Bool.and_eq_true] at hs; exact hs.1
  have hreach := hw s hwm
  have hk := nonEscalation_keys s hs
  refine ⟨fun base h a ha => ⟨fun ht => ?_, hk.1 base h a ha⟩, fun h a ha => ⟨fun ht => ?_, hk.2 h a ha⟩⟩
  · exact backed_of_kept (hreach.1 base h) (voicesKept_runL base h _ (voicesKept_begun hs))
      (answer_taken ha) ht
  · exact backed_of_kept (hreach.2 h)
      (voicesKept_runBase h _ (voicesKept_begun hs)) (answer_taken ha) ht

end Machine.Proofs.Laws
