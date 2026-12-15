import Machine.Proofs.Laws.ADRecord

/-!
# Section D of the laws: owners, the fixed path (laws 16 to 23, 52, 53, 55)

The statements that hold by what one step checks. The statements that need
an invariant of every state reached are in `ADWellMade.lean`, and those about
the clock of a challenge and a closed lane's read in `ADClock.lean`. Two
statements of this section are false of the core as it stands; the theorems
that hold the history against them are at the end.
-/

namespace Machine.Proofs.Laws.AD
open Machine

/-! ## Small facts of `Table.v3` -/

theorem checked_v3 (a : Act) : checkedStates Table.v3.code a = statesOf a := rfl

theorem openOf_ne_unmade (s : State) : openOf s ≠ .unmade := by
  unfold openOf
  split
  · decide
  · split <;> decide

theorem openFor_of_made {s : State} (h : unmade s.started = false) :
    openFor Table.v3 s = openOf s := by
  simp [openFor, h]

/-- The refusers are given `base` exactly in the base. -/
theorem openFor_base (s : State) :
    (openFor Table.v3 s == .base) = inBase Table.v3 s.started := by
  unfold openFor inBase openOf isBase
  cases hu : unmade s.started
  · simp only [show Table.v3.lanesAreMade = true from rfl, Bool.true_and, Bool.false_eq_true,
      ite_false, Bool.not_false, Bool.and_true]
    cases hf : s.started.find? (fun it => it.kind == .lane) with
    | none =>
      have : s.started.any (fun it => it.kind == .lane) = false := by
        rw [List.any_eq_false]
        intro it hit hk
        exact List.find?_eq_none.1 hf it hit hk
      simp [this]
    | some it =>
      have hit := List.mem_of_find?_eq_some hf
      have hk := List.find?_some hf
      have : s.started.any (fun it => it.kind == .lane) = true := List.any_eq_true.2 ⟨it, hit, hk⟩
      simp only [this]
      split <;> rfl
  · simp [show Table.v3.lanesAreMade = true from rfl]

theorem made_of_ownerState {started : List Item} {x : Id} {os : OwnerState}
    (h : ownerState started = some (x, os)) : unmade started = false := by
  cases hu : unmade started
  · rfl
  · rw [ownerState_none_of_unmade hu] at h; cases h

theorem foldl_max_le : ∀ (ns : List Nat) (m k : Nat), m ≤ k → (∀ n ∈ ns, n ≤ k) →
    ns.foldl max m ≤ k
  | [], _, _, hm, _ => hm
  | n :: ns, m, k, hm, h => by
    rw [List.foldl_cons]
    exact foldl_max_le ns _ k (Nat.max_le.2 ⟨hm, h n (List.mem_cons_self ..)⟩)
      (fun x hx => h x (List.mem_cons_of_mem _ hx))

theorem maxOf_le {ns : List Nat} {k : Nat} (h : ∀ n ∈ ns, n ≤ k) : maxOf ns ≤ k :=
  foldl_max_le ns 0 k (Nat.zero_le _) h

theorem levelAt_le (t : Table) (s : State) (now : Stamp) (a : Act) :
    levelAt t s now a ≤ a.level t s.started := by
  unfold levelAt
  split
  · exact Nat.zero_le _
  · exact Nat.le_refl _

/-- `bySilence` is what `removesBySilence` says. -/
theorem bySilence_iff {a : Act} {started : List Item} {now : Stamp} {os : OwnerState} :
    bySilence Table.v3 a started now os (votersOf a started) = true ↔
      removesBySilence started now a os := by
  unfold bySilence removesBySilence
  cases hs : startsState a with
  | none => simp
  | some os' =>
    simp only [Bool.and_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff, ne_eq,
      beq_iff_eq, List.all_eq_true, List.any_eq_true, Option.some.injEq]
    constructor
    · rintro ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩
      refine ⟨h1, h2, fun o ho => ?_, h4, h5⟩
      obtain ⟨seat, hseat, hc⟩ := h3 o ho
      exact ⟨seat, hseat, by simpa using hc⟩
    · rintro ⟨h1, h2, h3, h4, h5⟩
      refine ⟨⟨⟨⟨h1, h2⟩, fun o ho => ?_⟩, h4⟩, h5⟩
      obtain ⟨seat, hseat, hc1, hc2⟩ := h3 o ho
      exact ⟨seat, hseat, by simp [hc1, hc2]⟩

theorem restsOnSilence_iff {a : Act} {s : State} {now : Stamp} :
    restsOnSilence Table.v3 a s.started now = true ↔ isRemovalBySilence s now a := by
  unfold restsOnSilence isRemovalBySilence
  cases ho : ownerState s.started with
  | none => simp
  | some y =>
    obtain ⟨x, os⟩ := y
    simp only [Option.some.injEq, Prod.mk.injEq]
    rw [bySilence_iff]
    constructor
    · intro h; exact ⟨x, os, ⟨rfl, rfl⟩, h⟩
    · rintro ⟨x', os', ⟨-, rfl⟩, h⟩; exact h

/-- A T-act, taken apart: what its voices are, and that they win or the act
rests on silence. -/
theorem tBacked_parts {a : Act} {started : List Item} {now : Stamp}
    (h : tBacked Table.v3 a started now = true) :
    ∃ x os, ownerState started = some (x, os) ∧
      (∀ v ∈ citedVoices a started,
        v.payload = .names (contentOf a) (some x) ∧ ∃ seat ∈ os.seats, v.src = some seat.id) ∧
      (os.family.wins (votersOf a started) = true ∨
        bySilence Table.v3 a started now os (votersOf a started) = true) := by
  unfold tBacked at h
  cases ho : ownerState started with
  | none => rw [ho] at h; cases h
  | some y =>
    obtain ⟨x, os⟩ := y
    rw [ho] at h
    simp only [Bool.and_eq_true, Bool.or_eq_true, List.all_eq_true] at h
    obtain ⟨⟨-, hvs⟩, hw⟩ := h
    refine ⟨x, os, rfl, fun v hv => ?_, hw⟩
    have h1 := hvs v hv
    have hvk : Table.v3.voiceKeepsState = true := rfl
    have hvd : Table.v3.voiceDiesWithState = true := rfl
    revert h1
    cases hp : v.payload with
    | body b => simp
    | names c u =>
      simp only [hvk, hvd, Bool.not_true, Bool.false_or, ite_true, Bool.and_eq_true, beq_iff_eq,
        Option.any_eq_true, List.any_eq_true]
      rintro ⟨⟨hc, hu⟩, o, hs, seat, hseat, he⟩
      refine ⟨by rw [hc, hu], seat, hseat, by rw [hs, he]⟩

theorem cited_stands {a : Act} {s : State} (hst : ∀ i ∈ a.standsOn, stands s.started s.ended i = true)
    {v : Item} (hv : v ∈ citedVoices a s.started) : stands s.started s.ended v.id = true := by
  obtain ⟨hm, -⟩ := List.mem_filter.1 hv
  obtain ⟨i, hi, hf⟩ := List.mem_filterMap.1 hm
  rw [find_id hf]
  exact hst i hi

/-- What `startBacked` asks of who starts, taken out. -/
theorem startedBy_ok {t : Table} {a : Act} {started : List Item} {ended : List Id} {now : Stamp}
    {si : SignIns} {st : Start} (h : startBacked t a started ended now si st = true) :
    (t.entry st.kind).baseOnly = false ∨ inBase t started = true := by
  simp only [startBacked, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true'] at h
  exact h.1.1.1.1

theorem oneOwner_start {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} (e1 : (t.entry st.kind).startedBy = .oneOwner)
    (h : startBacked t a started ended now si st = true) : ownsNow a started = true := by
  simp only [startBacked, e1, Bool.and_eq_true] at h
  exact h.2

theorem ownsNow_live {a : Act} {s : State}
    (hst : ∀ i ∈ a.standsOn, stands s.started s.ended i = true)
    (h : ownsNow a s.started = true) : ownsLive s a := by
  obtain ⟨o, hm, hk⟩ := List.any_eq_true.1 h
  obtain ⟨⟨i, hi, hf⟩, hh⟩ := mem_stood.1 hm
  have hid := find_id hf
  subst hid
  exact ⟨o, find_mem hf, by simpa using hk, hh, hi, hst _ hi⟩

/-- The kinds that the table lets one end only by T, or by a hand. -/
theorem endBacked_tBacked {a : Act} {s : State} {now : Stamp} {e : Id} {it : Item}
    (hf : find s.started e = some it)
    (hb : endBacked Table.v3 a s.started s.ended now e = true)
    (hc : it.kind = .lane ∨
      ((it.kind = .hold ∨ it.kind = .vault ∨ it.kind = .key) ∧ it.holder ≠ a.sender.who) ∨
      (isPiece .v3 it.kind = true ∧ standsOnHandOf s a it.kind = false)) :
    tBacked Table.v3 a s.started now = true := by
  unfold endBacked at hb
  rw [hf] at hb
  simp only at hb
  rcases hc with hk | ⟨hk, hh⟩ | ⟨hp, hn⟩
  · have : (Table.v3.entry it.kind).endedBy = [.winning] := by rw [hk]; rfl
    rw [this] at hb
    simpa using hb
  · have : (Table.v3.entry it.kind).endedBy = [.holder, .winning] := by
      rcases hk with hk | hk | hk <;> rw [hk] <;> rfl
    rw [this] at hb
    simp only [List.any_cons, List.any_nil, Bool.or_false, Bool.or_eq_true, beq_iff_eq] at hb
    exact hb.resolve_left hh
  · rcases (piece_entry hp).2.2 with e3 | e3 <;> rw [e3] at hb
    · cases hb
    · simp only [List.any_cons, List.any_nil, Bool.or_false, Bool.or_eq_true] at hb
      rcases hb with hb | hb
      · exact hb
      · unfold standsOnHandOf at hn
        rw [hn] at hb; cases hb

/-- An act that takes T is backed by T. -/
theorem takesT_tBacked {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v3 base s a = .taken) (ht : takesT s a = true) :
    tBacked Table.v3 a s.started (judgingPoint Table.v3 s a) = true := by
  obtain ⟨hpl, -, -, -, hbs, hbe⟩ := backed_all (judge_taken hj).2.1
  unfold takesT at ht
  simp only [Bool.or_eq_true, Bool.and_eq_true, List.any_eq_true, beq_iff_eq,
    Bool.not_eq_true'] at ht
  rcases ht with (⟨⟨st, hst, hk⟩, hm⟩ | ⟨st, hst, hk⟩) | ⟨e, he, hfe⟩
  · rcases winning_start (by rw [hk]; rfl) (hbs st hst) with h | h
    · exact h
    · rw [hm] at h; cases h
  · rcases hk with hk | ⟨hp, hn⟩
    · rcases winning_start (by rw [hk]; rfl) (hbs st hst) with h | h
      · exact h
      · exfalso
        simp only [makes, Bool.and_eq_true, List.any_eq_true, beq_iff_eq] at h
        obtain ⟨lst, hlst, hlk⟩ := h.2
        have h1 := ((placed_parts hpl).1 st hst).1
        have h2 := ((placed_parts hpl).1 lst hlst).1
        rw [hk, show (Table.v3.entry Kind.hand).sits = .policy from rfl] at h1
        rw [hlk, show (Table.v3.entry Kind.lane).sits = .fixed from rfl] at h2
        revert h1 h2
        cases a.place <;> simp [Sits.admits]
    · rcases winningOrHanded_start (piece_entry hp).2.1 (hbs st hst) with h | h
      · exact h
      · unfold standsOnHandOf at hn
        rw [hn] at h; cases h
  · cases hf : find s.started e with
    | none => rw [hf] at hfe; cases hfe
    | some it =>
      rw [hf] at hfe
      simp only [Option.any_some, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq, bne_iff_ne, ne_eq,
        Bool.not_eq_true'] at hfe
      refine endBacked_tBacked hf (hbe e he) ?_
      rcases hfe with (h | ⟨h, h'⟩) | h
      · exact .inl h
      · exact .inr (.inl ⟨by rcases h with (h | h) | h <;> simp [h], h'⟩)
      · exact .inr (.inr h)

theorem endsFreely_endLevel {k : Kind} (h : k.endsFreely = true) :
    (Table.v3.entry k).endLevel = 0 := by
  revert h; cases k <;> decide

theorem endLevel_free {started : List Item} {e : Id}
    (h : ∀ it, find started e = some it → it.kind.endsFreely = true) :
    endLevel Table.v3 started e = 0 := by
  unfold endLevel
  cases hf : find started e with
  | none => rfl
  | some it => exact endsFreely_endLevel (h it hf)

/-- A kind with no level of at least 1 on `Table.v3`. -/
def lvlOf (k : Kind) : Nat :=
  match (Table.v3.entry k).level with
  | .is n => n
  | .named => 1

theorem level_of_kind (k : Kind) :
    k ≠ .voice → k ≠ .challenge → k ≠ .here → k ≠ .vault →
      1 ≤ lvlOf k ∧ (Table.v3.entry k).level = .is (lvlOf k) := by
  cases k <;> decide

/-- A lane item: the base has none. -/
theorem not_inBase_of_lane {started : List Item} {it : Item} (hit : it ∈ started)
    (hk : it.kind = .lane) : inBase Table.v3 started = false := by
  have : isBase started = false := by
    unfold isBase
    simp only [Bool.not_eq_false', List.any_eq_true, beq_iff_eq]
    exact ⟨it, hit, hk⟩
  simp [inBase, this]

end Machine.Proofs.Laws.AD

namespace Machine.Proofs.Laws
open Machine Machine.Proofs.Laws.AD

/-- Law 16. -/
theorem onlyAPersonIsAnOwner : Machine.Laws.onlyAPersonIsAnOwner := by
  intro base s a hj st hst hk
  have h := (refuser_none_iff.1 (judge_taken hj).2.2).2.2.2.2.1
  unfold addsOwners at h
  rw [List.all_eq_true] at h
  have h := h st hst
  simp only [hk, bne_self_eq_false, Bool.false_or] at h
  cases hh : st.holder with
  | person p =>
    rw [hh] at h
    simp only [Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', List.contains_iff_mem,
      List.any_eq_true, beq_iff_eq] at h
    refine ⟨p, rfl, h.1, fun hc => ?_⟩
    rcases h.2 with h2 | ⟨k, hkm, hk1⟩
    · exfalso
      rw [checked_v3] at h2
      have hb := openFor_base s
      rcases hc with hc | ⟨os, hos, hsig⟩
      · rw [hc] at hb
        simp only [Bool.or_eq_false_iff, beq_eq_false_iff_ne, ne_eq] at h2
        exact h2.1 (by simpa using hb)
      · simp only [Bool.or_eq_false_iff, List.any_eq_false] at h2
        exact h2.2 os hos (by simpa using hsig)
    · exact ⟨k.2, by rw [← hk1]; exact hkm⟩
  | _ => rw [hh] at h; cases h

/-- Law 17. -/
theorem everyWeightIsAtLeastOne : Machine.Laws.everyWeightIsAtLeastOne := by
  intro t ht s hs
  refine everyOwnerState_of_starts (fun base s a hj st hst hk os hp => ?_) hs
  have h := start_lawful ht hj hst hk hp
  simp only [lawfulState, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
  exact h.1.1.1.2

/-- Laws 17, 21. -/
theorem onlyAnOwnerActChangesTheOwnerState : Machine.Laws.onlyAnOwnerActChangesTheOwnerState := by
  intro t base s a h
  by_cases hj : judge t base s a = .taken
  · have : (newItems a (judgingPoint t s a)).filter (fun it => it.kind == .ownerState) = [] := by
      rw [List.filter_eq_nil_iff]
      intro it hit
      obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hit
      simp [h st hst]
    rw [step_taken hj, ownerState_eq, ownerState_eq, take_started, List.filter_append, this,
      List.append_nil]
  · rw [step_refused hj]

/-- Laws 17, 20, 22, 47, 48, 52, 53. -/
theorem anActThatTakesTPassesInOneWay : Machine.Laws.anActThatTakesTPassesInOneWay := by
  intro base s a hj ht
  have hst := (live_parts (judge_taken hj).1).2.2.2.1
  obtain ⟨x, os, ho, hv, hw⟩ := tBacked_parts (takesT_tBacked hj ht)
  refine ⟨x, os, ho, fun v hvm => ?_, ?_⟩
  · obtain ⟨h1, h2⟩ := hv v hvm
    exact ⟨cited_stands hst hvm, h1, h2⟩
  · rcases hw with h | h
    · exact .inl h
    · exact .inr (bySilence_iff.1 h)

/-- Laws 21, 53. -/
theorem aVoiceIsItsOwnersOwnAct : Machine.Laws.aVoiceIsItsOwnersOwnAct := by
  intro base s a hj st hst hk
  have hstd := (live_parts (judge_taken hj).1).2.2.2.1
  have hb := (backed_parts (judge_taken hj).2.1).2.1 st hst
  obtain ⟨hshape, hp⟩ := startBacked_parts hb
  have hl : (Table.v3.entry st.kind).lasts = .whileSource := by rw [hk]; rfl
  rw [hl] at hshape
  simp only [Bool.and_eq_true] at hshape
  have hvk : Table.v3.voiceKeepsState = true := rfl
  unfold payloadOk at hp
  rw [hk] at hp
  cases hpl : st.payload with
  | body b => rw [hpl] at hp; cases hp
  | names c u =>
    rw [hpl] at hp
    simp only [hvk, Bool.not_true, Bool.false_or, Bool.and_eq_true, beq_iff_eq,
      Option.any_eq_true] at hp
    obtain ⟨⟨⟨hh, o, hob, ho⟩, hu⟩, -⟩ := hp
    simp only [Bool.and_eq_true, beq_iff_eq, List.contains_iff_mem] at ho
    cases hs : st.src with
    | none => rw [hs] at hob; cases hob
    | some j =>
      rw [hs] at hob
      simp only [Option.bind_some] at hob
      have hid := find_id hob
      refine ⟨hh, hshape.1.1, ⟨o, find_mem hob, by rw [hid], ho.1.1, ho.1.2, ho.2,
        hstd _ ho.2⟩, c, u, rfl, hu⟩

/-- Law 53. -/
theorem onlyItsOwnerTakesAVoiceBack : Machine.Laws.onlyItsOwnerTakesAVoiceBack := by
  intro base s a e it hj he hf hk
  have hb := (backed_parts (judge_taken hj).2.1).2.2 e he
  unfold endBacked at hb
  rw [hf] at hb
  simp only at hb
  have : (Table.v3.entry it.kind).endedBy = [.holder] := by rw [hk]; rfl
  rw [this] at hb
  simpa using hb

/-- Laws 19, 55. -/
theorem onlyTheMakingOfALaneIsJudgedByThePolicy :
    Machine.Laws.onlyTheMakingOfALaneIsJudgedByThePolicy := by
  intro base s a h
  obtain ⟨ho, hl, -⟩ := refuser_policy (judge_refuser (by decide) h)
  refine ⟨?_, by simpa using hl⟩
  unfold openFor at ho
  split at ho
  · rename_i hc
    simp only [Bool.and_eq_true] at hc
    exact hc.2
  · exact absurd ho (openOf_ne_unmade s)

/-- Laws 19, 20, 21. -/
theorem whatOnlyTakesAwayIsAtLevelZero : Machine.Laws.whatOnlyTakesAwayIsAtLevelZero := by
  intro s now a hs he
  have hl : a.level Table.v3 s.started = 0 := by
    refine Nat.le_zero.1 (maxOf_le fun n hn => ?_)
    rcases List.mem_append.1 hn with hn | hn
    · obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hn
      rcases hs st hst with hk | hk | ⟨hk, c, u, hp, hc, hce⟩
      · rw [show (Table.v3.entry st.kind).level = .is 0 by rw [hk]; rfl]; exact Nat.le_refl 0
      · rw [show (Table.v3.entry st.kind).level = .is 0 by rw [hk]; rfl]; exact Nat.le_refl 0
      · rw [show (Table.v3.entry st.kind).level = .named by rw [hk]; rfl, hp]
        simp only
        unfold contentLevel
        split
        · exact Nat.le_refl _
        · refine maxOf_le fun m hm => ?_
          rw [hc, List.map_nil, List.nil_append] at hm
          obtain ⟨e, he', rfl⟩ := List.mem_map.1 hm
          rw [endLevel_free (hce e he')]; exact Nat.le_refl 0
    · obtain ⟨e, he', rfl⟩ := List.mem_map.1 hn
      rw [endLevel_free (he e he')]; exact Nat.le_refl 0
  refine ⟨hl, ?_⟩
  have := levelAt_le Table.v3 s now a
  omega

/-- Law 20. -/
theorem theBaseNeverCloses : Machine.Laws.theBaseNeverCloses := by
  intro s hb hu
  let P : State → Prop := fun st => isBase st.started = true ∧ unmade st.started = false
  have hstep : ∀ base (st : State) a, P st → P (step Table.v3 base st a).1 := by
    intro base st a ⟨h1, h2⟩
    by_cases hj : judge Table.v3 base st a = .taken
    · rw [step_taken hj]
      have hbs := (backed_parts (judge_taken hj).2.1).2.1
      have hnl : ∀ it ∈ newItems a (judgingPoint Table.v3 st a), it.kind ≠ .lane := by
        intro it hit hk
        obtain ⟨x, hx, rfl⟩ := List.mem_map.1 hit
        have hm := (making_start (by rw [show x.kind = .lane from hk]; rfl) (hbs x hx)).1
        simp only [makes, Bool.and_eq_true] at hm
        rw [h2] at hm
        exact absurd hm.1.2 (by decide)
      refine ⟨?_, ?_⟩
      · unfold isBase at h1 ⊢
        rw [take_started, List.any_append]
        simp only [Bool.not_eq_true', Bool.or_eq_false_iff] at h1 ⊢
        refine ⟨h1, List.any_eq_false.2 fun it hit hk => hnl it hit (by simpa using hk)⟩
      · unfold unmade at h2 ⊢
        rw [take_started, List.any_append]
        simp only [Bool.not_eq_false', Bool.or_eq_true] at h2 ⊢
        exact .inl h2
    · rw [step_refused hj]; exact ⟨h1, h2⟩
  exact ⟨fun base h => (run_induct (P := P) (hstep base) h s ⟨hb, hu⟩).1,
    fun h => (runBase_induct (P := P) hstep h s ⟨hb, hu⟩).1⟩

/-- Laws 17, 20. -/
theorem aClosedLaneStaysClosed : Machine.Laws.aClosedLaneStaysClosed := by
  intro t base s h hc
  refine run_induct (P := fun st => openOf st = .closed) (fun st a hst => ?_) h s hc
  by_cases hj : judge t base st a = .taken
  · rw [step_taken hj]
    unfold openOf at hst ⊢
    cases hf : st.started.find? (fun it => it.kind == .lane) with
    | none => rw [hf] at hst; cases hst
    | some it =>
      rw [hf] at hst
      have hcont : it.id ∈ st.ended := by simpa using hst
      rw [take_started, List.find?_append, hf]
      simp [take_ended, hcont]
  · rw [step_refused hj]; exact hst

/-- Law 21. -/
theorem aRemovalWithoutTheVoicesRestsOnSilence :
    Machine.Laws.aRemovalWithoutTheVoicesRestsOnSilence := by
  intro base s a x os hj ho hs hw
  have hm : makes Table.v3 a s.started = false := by
    simp [makes, made_of_ownerState ho]
  obtain ⟨-, -, -, -, htb⟩ := owner_act_stands v3_mem hj hs hm
  obtain ⟨x', os', ho', -, hw'⟩ := tBacked_parts htb
  rw [ho] at ho'
  cases ho'
  rcases hw' with h | h
  · rw [hw] at h; cases h
  · exact bySilence_iff.1 h

/-- Law 21. -/
theorem onlyAnOwnerChallengesAnother : Machine.Laws.onlyAnOwnerChallengesAnother := by
  intro base s a hj st hst hk
  have hstd := (live_parts (judge_taken hj).1).2.2.2.1
  have hb := (backed_parts (judge_taken hj).2.1).2.1 st hst
  have hown := oneOwner_start (by rw [hk]; rfl) hb
  refine ⟨ownsNow_live hstd hown, ?_⟩
  have hp := (startBacked_parts hb).2
  unfold payloadOk at hp
  rw [hk] at hp
  cases hpl : st.payload with
  | names c u => rw [hpl] at hp; cases hp
  | body b =>
    rw [hpl] at hp
    cases b with
    | person p =>
      simp only [Bool.and_eq_true, bne_iff_ne, ne_eq, Option.any_eq_true, List.any_eq_true,
        beq_iff_eq] at hp
      obtain ⟨⟨h1, ⟨x, os⟩, ho, seat, hseat, hsp⟩, -⟩ := hp
      exact ⟨p, rfl, h1, x, os, ho, seat, hseat, hsp⟩
    | _ => cases hp

/-- Laws 17, 21. -/
theorem noSetOfOwnersGainsByAShorterTimer : Machine.Laws.noSetOfOwnersGainsByAShorterTimer := by
  intro base s a x os os' hj ho hos' htimer
  have hs : (startsState a).isSome = true := by
    obtain ⟨st, hst, hp⟩ := List.mem_filterMap.1 hos'
    have hk : st.kind = .ownerState := by
      by_cases hk : st.kind = .ownerState
      · exact hk
      · simp [hk] at hp
    cases h : startsState a with
    | some _ => rfl
    | none =>
      unfold startsState at h
      rw [List.findSome?_eq_none_iff] at h
      have := h st hst
      simp only [hk, beq_self_eq_true, ite_true] at this hp
      rw [this] at hp; cases hp
  have hm : makes Table.v3 a s.started = false := by
    simp [makes, made_of_ownerState ho]
  obtain ⟨-, -, -, -, htb⟩ := owner_act_stands v3_mem hj hs hm
  obtain ⟨x', os'', ho', -, hw⟩ := tBacked_parts htb
  rw [ho] at ho'
  cases ho'
  rcases hw with h | h
  · exact h
  · exfalso
    obtain ⟨-, hlen, -, hss, -⟩ := bySilence_iff.1 h
    obtain ⟨y, hy⟩ := List.length_eq_one_iff.1 hlen
    obtain ⟨st, hst, hp⟩ := List.mem_filterMap.1 hos'
    rw [hy, List.mem_singleton] at hst
    subst hst
    have hk : st.kind = .ownerState := by
      by_cases hk : st.kind = .ownerState
      · exact hk
      · simp [hk] at hp
    have hpay : st.payload = .body (.owners os') := by
      simp only [hk, beq_self_eq_true, ite_true] at hp
      split at hp
      · rename_i os'' hpl; cases hp; exact hpl
      · cases hp
    have : startsState a = some os' := by
      simp [startsState, hy, hk, hpay]
    rw [this] at hss
    cases hss
    exact htimer rfl

/-- Law 55. -/
theorem aLaneIsMadeOnce : Machine.Laws.aLaneIsMadeOnce := by
  intro base s a hsound hj ⟨st, hst, hk⟩
  have hl := judge_taken hj
  have hm := making_start (by rw [hk]; rfl) ((backed_parts hl.2.1).2.1 st hst)
  have hmk := hm.1
  have hm' := hmk
  simp only [makes, Bool.and_eq_true] at hm'
  have hu := hm'.1.2
  refine ⟨hu, ?_, ?_⟩
  · have := ((backed_parts hl.2.1).2.1 st hst)
    simp only [startBacked, show (Table.v3.entry st.kind).startedBy = .making by rw [hk]; rfl,
      Bool.and_eq_true, beq_iff_eq] at this
    exact this.2.1.2
  · rw [step_taken hj]
    obtain ⟨l1, -, l3, -, -⟩ := live_parts hl.1
    obtain ⟨-, hen, -, -⟩ := sound_parts hsound
    unfold openOf
    have hnone : s.started.find? (fun it => it.kind == .lane) = none := by
      rw [List.find?_eq_none]
      intro it hit hk'
      unfold unmade at hu
      simp only [Bool.not_eq_true', List.any_eq_false, Bool.or_eq_true, beq_iff_eq, not_or] at hu
      exact (hu it hit).1 (by simpa using hk')
    rw [take_started, List.find?_append, hnone, Option.none_or]
    cases hf : (newItems a (judgingPoint Table.v3 s a)).find? (fun it => it.kind == .lane) with
    | none =>
      exfalso
      rw [List.find?_eq_none] at hf
      exact hf _ (List.mem_map.2 ⟨st, hst, rfl⟩) (by simp [hk])
    | some it =>
      obtain ⟨x, hx, rfl⟩ := List.mem_map.1 (List.mem_of_find?_eq_some hf)
      have hnot := l1 x hx
      simp only [take_ended, List.contains_append, Bool.or_eq_true, List.contains_iff_mem]
      have h1 : x.id ∉ s.ended := fun h => hnot (hen _ h)
      have h2 : x.id ∉ a.ends := fun h => hnot (l3 _ h).1
      simp [h1, h2]

/-- Law 55. -/
theorem whoMayMakeALaneIsThePolicys : Machine.Laws.whoMayMakeALaneIsThePolicys := by
  intro base a hj os hos seat hseat
  obtain ⟨-, hb, hr⟩ := judge_taken hj
  obtain ⟨-, -, -, -, hbs, hbe⟩ := backed_all hb
  have hbs : ∀ st ∈ a.starts, startBacked Table.v3 a [] []
      (judgingPoint Table.v3 {} a) (signInsFor Table.v3 base {} a) st = true := hbs
  have hrn := refuser_none_iff.1 hr
  -- a start of an owner state
  obtain ⟨st, hst, hp⟩ := List.mem_filterMap.1 hos
  have hk : st.kind = .ownerState := by
    by_cases hk : st.kind = .ownerState
    · exact hk
    · simp [hk] at hp
  have hmk : makes Table.v3 a [] = true := by
    rcases winning_start (by rw [hk]; rfl) (hbs st hst) with h | h
    · simp [tBacked, ownerState] at h
    · exact h
  have hlane : a.starts.any (fun st => st.kind == .lane) = true := by
    simp only [makes, Bool.and_eq_true] at hmk
    exact hmk.2
  have hmay := hrn.2.2.2.2.2.1 rfl hlane
  unfold mayMake at hmay
  simp only [List.all_eq_true, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true',
    List.contains_iff_mem] at hmay
  obtain ⟨⟨-, h1⟩, h2⟩ := hmay os hos seat hseat
  refine ⟨h1, fun hr => ?_⟩
  rcases h2 with h2 | h2
  · have h3 : (policyFor base {} a).lanesByRight = false := h2
    rw [hr] at h3; cases h3
  · exact h2

/-! ## The two that the core breaks -/

/-- **False of the core as it stands** (law 19). With the base's cap at 0, A's
voice for a give, which sits on the fixed path, is refused in a limit's name.
-/
theorem aLimitAppliesOnlyToWritesAndGives_false :
    ¬ Machine.Laws.aLimitAppliesOnlyToWritesAndGives := by
  intro H
  have h := H [{ Machine.Pairs.pol0 with cap := some 0 }] Machine.Pairs.lane3
    (Machine.Pairs.voice 811 1 101 Machine.Pairs.g1 (some 100)) (by decide +kernel)
  obtain ⟨⟨n, hn⟩, -⟩ := h
  cases hn

/-- **False of the core as it stands** (law 23). A lends write on part 5 to
`:system`, and a row sent under `:system` on that lend is taken. -/
theorem systemOwnsNothingAndWritesNoFact_false :
    ¬ Machine.Laws.systemOwnsNothingAndWritesNoFact := by
  intro H
  have h := H Machine.Pairs.b0 (run .v3 Machine.Pairs.b0 Machine.Pairs.lane3
    [Machine.LawsPairs.lendSys]).state Machine.LawsPairs.sysRow (by decide +kernel)
  exact h.2 rfl _ (List.mem_singleton.2 rfl) rfl

end Machine.Proofs.Laws
