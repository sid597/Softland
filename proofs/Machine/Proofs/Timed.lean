import Machine.Proofs.Mend

/-!
# Item 9: silence and the true time

A lane captured by a stamp ahead and by a stamp behind, and what a bound on
both sides gives: `silenceTakesTheSetTime`.
-/

namespace Machine.Proofs
open Machine Machine.Pairs

/-- A's four acts of `timedRemoval 0 10`, sent at true times 0, 0, 0 and 1. -/
theorem aStampAheadCapturesALane : Machine.aStampAheadCapturesALane := by
  refine ⟨((timedRemoval 0 10).take 3).map (fun a => (0, a)), (1, removeBC [363] 10),
    ⟨?_, ?_, ?_, ?_⟩, ?_, ?_⟩
  · unfold Timed.inOrder; decide +kernel
  all_goals decide +kernel

/-- The four acts of `timedRemoval 0 100`, all sent at the true time 100. -/
theorem aStampBehindCapturesALane : Machine.aStampBehindCapturesALane := by
  refine ⟨(timedRemoval 0 100).map (fun a => (100, a)), ⟨?_, ?_, ?_, ?_⟩, ?_⟩
  · unfold Timed.inOrder; decide +kernel
  all_goals decide +kernel

/-! ## Which act started an item, and what came after it -/

/-- The root a taken act is counted to, as `step` reads it. -/
abbrev stepRoot (t : Table) (base : BaseRecord) (s : State) (a : Act) : Party :=
  actRoot a s.started (base.at (judgingPoint t s a).base).agents

theorem lineStep_taken {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (h : l.answer t base a = .judged .taken) :
    (l.step t base a).state =
      l.state.take (t.idsOf a) (judgingPoint t l.state a) (stepRoot t base l.state a) := by
  rw [lineStep_state, step_taken (answer_taken h)]
  simp [h]

theorem lineStep_not {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (h : l.answer t base a ≠ .judged .taken) : (l.step t base a).state = l.state := by
  rw [lineStep_state]
  simp [h]

/- taken out (run 4, last round): helpers of `silenceTakesTheSetTime` (itself
stuck and commented below) that do not build on edition 3: the step takes `t.idsOf a`.
/-- What a taken act of a history started is among what the history started. -/
theorem runL_started_mid {t : Table} {base : BaseRecord} {l : Line} {h₃ h₄ : List Act} {y : Act}
    (hy : (runL t base l h₃).answer t base y = .judged .taken) {m : List Item}
    (hm : (runL t base l (h₃ ++ y :: h₄)).state.started = l.state.started ++ m) :
    ∀ it ∈ newItems y (judgingPoint t (runL t base l h₃).state y) (stepRoot t base (runL t base l h₃).state y), it ∈ m := by
  intro it hit
  rw [runL_append, runL_cons] at hm
  obtain ⟨v, hv⟩ := runL_started t base ((runL t base l h₃).step t base y) h₄
  obtain ⟨u, hu⟩ := runL_started t base l h₃
  rw [hv, lineStep_taken hy, take_started, hu, List.append_assoc, List.append_assoc] at hm
  rw [← List.append_cancel_left hm]
  simp [hit]

/-- An item that a history started was started by one act of it that the line
took, and what later acts that the line took started comes after it. -/
theorem trace {t : Table} {base : BaseRecord} :
    ∀ (h : List Act) (l : Line) (pre post : List Item) (ch : Item),
      (runL t base l h).state.started = l.state.started ++ (pre ++ ch :: post) →
      ∃ h₁ c h₂, h = h₁ ++ c :: h₂ ∧ (runL t base l h₁).answer t base c = .judged .taken ∧
        ch ∈ newItems c (judgingPoint t (runL t base l h₁).state c) (stepRoot t base (runL t base l h₁).state c) ∧
        ∀ h₃ y h₄, h₂ = h₃ ++ y :: h₄ →
          (runL t base l (h₁ ++ c :: h₃)).answer t base y = .judged .taken →
          ∀ it ∈ newItems y (judgingPoint t (runL t base l (h₁ ++ c :: h₃)).state y) (stepRoot t base (runL t base l (h₁ ++ c :: h₃)).state y), it ∈ post
  | [], l, pre, post, ch, h => by
    have : l.state.started = l.state.started ++ (pre ++ ch :: post) := h
    have := congrArg List.length this
    simp at this
  | a :: h, l, pre, post, ch, hrun => by
    rw [runL_cons] at hrun
    obtain ⟨m, hm⟩ := runL_started t base (l.step t base a) h
    -- an item that a later act started
    have later : ∀ pre', m = pre' ++ ch :: post →
        ∃ h₁ c h₂, a :: h = h₁ ++ c :: h₂ ∧ (runL t base l h₁).answer t base c = .judged .taken ∧
          ch ∈ newItems c (judgingPoint t (runL t base l h₁).state c) (stepRoot t base (runL t base l h₁).state c) ∧
          ∀ h₃ y h₄, h₂ = h₃ ++ y :: h₄ →
            (runL t base l (h₁ ++ c :: h₃)).answer t base y = .judged .taken →
            ∀ it ∈ newItems y (judgingPoint t (runL t base l (h₁ ++ c :: h₃)).state y) (stepRoot t base (runL t base l (h₁ ++ c :: h₃)).state y),
              it ∈ post := by
      intro pre' hm'
      obtain ⟨h₁, c, h₂, e, hj, hch, hrest⟩ := trace h (l.step t base a) pre' post ch
        (by rw [hm, hm'])
      refine ⟨a :: h₁, c, h₂, by rw [e]; rfl, hj, hch, ?_⟩
      intro h₃ y h₄ e' hy
      exact hrest h₃ y h₄ e' hy
    by_cases ha : l.answer t base a = .judged .taken
    · have hs' : (l.step t base a).state.started =
          l.state.started ++ newItems a (judgingPoint t l.state a) (stepRoot t base l.state a) := by
        rw [lineStep_taken ha]; rfl
      have hcut : newItems a (judgingPoint t l.state a) (stepRoot t base l.state a) ++ m = pre ++ ch :: post := by
        rw [hm, hs', List.append_assoc] at hrun
        exact List.append_cancel_left hrun
      rcases List.append_eq_append_iff.1 hcut with ⟨u, -, hu2⟩ | ⟨u, hu1, hu2⟩
      · exact later u hu2
      · cases u with
        | nil => exact later [] (by simpa using hu2.symm)
        | cons z u =>
          rw [List.cons_append, List.cons.injEq] at hu2
          obtain ⟨rfl, hpost⟩ := hu2
          refine ⟨[], a, h, rfl, ha, by rw [runL_nil, hu1]; simp, ?_⟩
          intro h₃ y h₄ e' hy it hit
          rw [List.nil_append, runL_cons] at hy hit
          rw [hpost]
          exact List.mem_append_right _ (runL_started_mid (h₄ := h₄) hy (by rw [← e', hm]) it hit)
    · have hs' : (l.step t base a).state.started = l.state.started := by rw [lineStep_not ha]
      rw [hm, hs'] at hrun
      exact later pre (List.append_cancel_left hrun)

/-! ## The clock and the true time -/

theorem judgingPoint_time {t : Table} {s : State} {a : Act} {M : Nat} (ha : a.stamp.time ≤ M)
    (hs : (reachedOf s a.place).time ≤ M) :
    a.stamp.time ≤ (judgingPoint t s a).time ∧ (judgingPoint t s a).time ≤ M := by
  unfold judgingPoint
  split
  · exact ⟨Nat.le_refl _, ha⟩
  · exact ⟨Nat.le_max_left _ _, Nat.max_le.2 ⟨ha, hs⟩⟩

/-- No clock passes the latest stamp. -/
theorem clock_le {t : Table} {base : BaseRecord} {M : Nat} :
    ∀ (h : List Act) (l : Line), (∀ a ∈ h, a.stamp.time ≤ M) →
      (∀ pl, (reachedOf l.state pl).time ≤ M) → ∀ pl, (reachedOf (runL t base l h).state pl).time ≤ M
  | [], _, _, hs => hs
  | a :: h, l, hh, hs => by
    rw [runL_cons]
    refine clock_le h _ (fun b hb => hh b (List.mem_cons_of_mem _ hb)) fun pl => ?_
    by_cases hj : l.answer t base a = .judged .taken
    · rw [lineStep_taken hj]
      by_cases hp : pl = a.place
      · subst hp
        rw [reachedOf_take_self]
        exact Nat.max_le.2 ⟨(judgingPoint_time (hh a (List.mem_cons_self ..)) (hs _)).2, hs _⟩
      · rw [reachedOf_take_ne _ _ _ hp]
        exact hs pl
    · rw [lineStep_not hj]
      exact hs pl

theorem openChallenges_spec {t : Table} {p : Nat} {stops : List FixedAct} {ch : Item} :
    ∀ {l : List Item}, ch ∈ openChallengesBy t p stops l →
      ch.kind = .challenge ∧ ch.payload = .body (.person p) ∧
        ∃ pre post, l = pre ++ ch :: post ∧ ∀ it ∈ post, answers t p it stops = false
  | [], h => by cases h
  | it :: l, h => by
    rw [openChallengesBy] at h
    split at h
    · rename_i hc
      simp only [Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true', List.any_eq_false] at hc
      rcases List.mem_cons.1 h with rfl | h
      · exact ⟨hc.1.1, hc.1.2, [], l, rfl, fun x hx => by simpa using hc.2 x hx⟩
      · obtain ⟨h1, h2, pre, post, rfl, h3⟩ := openChallenges_spec h
        exact ⟨h1, h2, it :: pre, post, rfl, h3⟩
    · obtain ⟨h1, h2, pre, post, rfl, h3⟩ := openChallenges_spec h
      exact ⟨h1, h2, it :: pre, post, rfl, h3⟩

-/

/-- A lane's first state holds no challenge. -/
theorem lane_no_challenge {seats : List Seat} {T : Nat} {stateId laneId : Id} {timer : Option Nat}
    {signatures : Bool} :
    ∀ it ∈ (State.lane seats T stateId laneId timer signatures).started, it.kind ≠ .challenge := by
  intro it hit
  simp only [State.lane, List.mem_append, List.mem_map, List.mem_cons, List.not_mem_nil,
    or_false] at hit
  rcases hit with ⟨s, -, rfl⟩ | rfl | rfl <;> simp [Item.ownership]

/-- What a start would leave answers as the item it leaves: `answers` reads
neither the place nor the stamp. -/
theorem answers_asItem (t : Table) (p : Nat) (st : Start) (pl : Place) (now : Stamp) :
    answers t p (st.asItem pl) = answers t p { st with place := pl, stamp := now } := rfl

/-- A lane's first state is made: it has an owner state. -/
theorem lane_made {seats : List Seat} {T : Nat} {stateId laneId : Id} {timer : Option Nat}
    {signatures : Bool} {m : List Item} :
    unmade ((State.lane seats T stateId laneId timer signatures).started ++ m) = false := by
  simp [unmade, State.lane]

/-! `silenceTakesTheSetTime` is stuck on the frozen core (listed in Check).
On `Table.v3` (`stopsBySetting`) `timedOut` reads `openChallengesBy … stops` with the
owner state's `stops`, so a taken removal by silence gives only that no later item of
hers answers *under `os.stops`*; the statement's last clause asks `answers t p it` under
the default `FixedAct.all`. Where `os.stops` leaves out a kind (say `.here`), an
I-am-here of hers after the challenge answers by the statement and does not stop the
clock by the core. The statement would close reading `answers … os.stops` (and the two
mechanical gaps below are known: `hsplit` is taken over the `dropWhile` suffix of
`s₁.started` under `challengesOwnership`, and `hle` is now a conjunction).
The run-2 proof, partly mended, is kept below. -/
/-
/-- Laws 5, 21, 58. -/
theorem silenceTakesTheSetTime : Machine.silenceTakesTheSetTime := by
  intro t ht base seats T stateId laneId timer signatures d h now a x os o s s₁
    hord hnear hst hj hos hw ho
  obtain ⟨m, hm⟩ := runL_started t base ⟨s, []⟩ (h.map (·.2))
  have hmk : makes t a s₁.started = false := by
    have : unmade s₁.started = false := by
      show unmade (run t base s (h.map (·.2))).state.started = false
      rw [run_eq, hm]
      exact lane_made
    simp [makes, this]
  -- the voices do not reach T, so the act is a removal by silence
  obtain ⟨-, -, -, -, hb⟩ := owner_act_stands ht hj hst hmk
  unfold tBacked at hb
  unfold votersOf at hw
  simp only [hos, hw, Bool.false_or, Bool.and_eq_true] at hb
  have hsil := hb.2
  unfold bySilence at hsil
  cases hs' : startsState a with
  | none => rw [hs'] at hst; cases hst
  | some os' =>
    simp only [hs', Bool.and_eq_true, List.all_eq_true] at hsil
    obtain ⟨seat, hseat, hsid⟩ := List.any_eq_true.1 (hsil.1.1.2 o ho)
    simp only [Bool.and_eq_true, beq_iff_eq] at hsid
    obtain ⟨hid, hout⟩ := hsid
    unfold timedOut at hout
    cases htm : os.timer with
    | none => simp [htm] at hout
    | some set =>
      simp only [htm, List.any_eq_true, decide_eq_true_eq] at hout
      obtain ⟨ch, hch, hle⟩ := hout
      obtain ⟨hk, hp, pre, post, hsplit, hno⟩ := openChallenges_spec hch
      -- every stamp is at most the true time of the removal, and a distance ahead
      have hord' : ∀ y ∈ h, y.1 ≤ now := by
        intro y hy
        unfold Timed.inOrder at hord
        rw [List.map_append, List.pairwise_append] at hord
        exact hord.2.2 y.1 (List.mem_map.2 ⟨y, hy, rfl⟩) now (List.mem_cons_self ..)
      have hstamps : ∀ b ∈ h.map (·.2), b.stamp.time ≤ now + d.ahead := by
        intro b hb
        obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hb
        have := (hnear y (List.mem_append_left _ hy)).2
        have := hord' y hy
        omega
      have ha : a.stamp.time ≤ now + d.ahead :=
        (hnear (now, a) (List.mem_append_right _ (List.mem_cons_self ..))).2
      have hzero : ∀ pl, (reachedOf s pl).time ≤ now + d.ahead := fun pl => Nat.zero_le _
      have hnow : (judgingPoint t s₁ a).time ≤ now + d.ahead :=
        (judgingPoint_time ha (clock_le (h.map (·.2)) ⟨s, []⟩ hstamps hzero _)).2
      -- the challenge was started by an act of the history that the line took
      have hchm : ∃ pre', m = pre' ++ ch :: post := by
        have hcut : s.started ++ m = pre ++ ch :: post := by
          rw [← hm]; exact hsplit
        rcases List.append_eq_append_iff.1 hcut with ⟨u, -, hu⟩ | ⟨u, hu1, hu2⟩
        · exact ⟨u, hu⟩
        · cases u with
          | nil => exact ⟨[], by simpa using hu2.symm⟩
          | cons z u =>
            rw [List.cons_append, List.cons.injEq] at hu2
            have hin : ch ∈ s.started := by rw [hu1, hu2.1]; simp
            exact absurd hk (lane_no_challenge (seats := seats) (T := T) (stateId := stateId)
              (laneId := laneId) (timer := timer) (signatures := signatures) ch hin)
      obtain ⟨pre', rfl⟩ := hchm
      obtain ⟨g₁, c, g₂, e, hjc, hchc, hrest⟩ := trace (h.map (·.2)) ⟨s, []⟩ pre' post ch hm
      obtain ⟨h₁, h₂', rfl, rfl, e2⟩ := List.map_eq_append_iff.1 e
      obtain ⟨y, h₂, rfl, rfl, rfl⟩ := List.map_eq_cons_iff.1 e2
      obtain ⟨st, hstc, hst'⟩ := List.mem_map.1 hchc
      have hym : y ∈ h₁ ++ y :: h₂ := by simp
      have hcut : h₁ ++ y :: h₂ = h₁ ++ [(y.1, y.2)] ++ h₂ := by simp
      refine ⟨seat, set, h₁, h₂, y.1, y.2, hseat, hid, rfl, hcut, ?_, ?_, ?_, ?_⟩
      · have h1 := (hnear y (List.mem_append_left _ hym)).1
        have h2 : y.2.stamp.time ≤ ch.stamp.time := by
          rw [← hst']
          exact (judgingPoint_time (M := now + d.ahead)
            (hstamps y.2 (List.mem_map.2 ⟨y, hym, rfl⟩))
            (clock_le (h₁.map (·.2)) ⟨s, []⟩
              (fun b hb => hstamps b (by rw [List.map_append]; exact List.mem_append_left _ hb))
              hzero _)).1
        omega
      · exact hjc
      · exact ⟨st, hstc, by rw [← hst'] at hk; exact hk, by rw [← hst'] at hp; exact hp⟩
      · rintro h₃ h₄ z rfl hz sz hsz
        have hz' : (runL t base ⟨s, []⟩ (h₁.map (·.2) ++ y.2 :: h₃.map (·.2))).answer t base z.2 =
            .judged .taken := by
          have e3 : (h₁ ++ [(y.1, y.2)] ++ h₃).map (·.2) =
              h₁.map (·.2) ++ y.2 :: h₃.map (·.2) := by simp
          rw [← e3]
          exact hz
        have hmid : (h₃ ++ [z] ++ h₄).map (·.2) = h₃.map (·.2) ++ z.2 :: h₄.map (·.2) := by simp
        have hq := hrest (h₃.map (·.2)) z.2 (h₄.map (·.2)) hmid
        have hin := hq hz' _ (List.mem_map.2 ⟨sz, hsz, rfl⟩)
        rw [answers_asItem t seat.person sz z.2.place]
        exact hno _ hin

-/

end Machine.Proofs
