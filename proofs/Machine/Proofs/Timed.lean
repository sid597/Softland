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

theorem run_cons (t : Table) (base : BaseRecord) (s : State) (a : Act) (h : List Act) :
    (run t base s (a :: h)).state = (run t base (step t base s a).1 h).state := by
  have e : a :: h = [a] ++ h := rfl
  rw [e, run_append, run_singleton]

theorem run_started (t : Table) (base : BaseRecord) (s : State) (h : List Act) :
    ∃ m, (run t base s h).state.started = s.started ++ m := by
  refine run_induct (P := fun s' => ∃ m, s'.started = s.started ++ m) ?_ h s ⟨[], by simp⟩
  rintro s' a ⟨m, hm⟩
  obtain ⟨m', hm'⟩ := (theStateOnlyGrows t base s' a).1
  exact ⟨m ++ m', by rw [hm', hm, List.append_assoc]⟩

/-- What a taken act of a history started is among what the history started. -/
theorem run_started_mid {t : Table} {base : BaseRecord} {s : State} {h₃ h₄ : List Act} {y : Act}
    (hy : judge t base (run t base s h₃).state y = .taken) {m : List Item}
    (hm : (run t base s (h₃ ++ y :: h₄)).state.started = s.started ++ m) :
    ∀ it ∈ newItems y (judgingPoint t (run t base s h₃).state y), it ∈ m := by
  intro it hit
  rw [run_append, run_cons, step_taken hy] at hm
  obtain ⟨v, hv⟩ := run_started t base
    ((run t base s h₃).state.take y (judgingPoint t (run t base s h₃).state y)) h₄
  obtain ⟨u, hu⟩ := run_started t base s h₃
  rw [hv, take_started, hu, List.append_assoc, List.append_assoc] at hm
  rw [← List.append_cancel_left hm]
  simp [hit]

/-- An item that a history started was started by one taken act of it, and what
later taken acts started comes after it. -/
theorem trace {t : Table} {base : BaseRecord} :
    ∀ (h : List Act) (s : State) (pre post : List Item) (ch : Item),
      (run t base s h).state.started = s.started ++ (pre ++ ch :: post) →
      ∃ h₁ c h₂, h = h₁ ++ c :: h₂ ∧ judge t base (run t base s h₁).state c = .taken ∧
        ch ∈ newItems c (judgingPoint t (run t base s h₁).state c) ∧
        ∀ h₃ y h₄, h₂ = h₃ ++ y :: h₄ →
          judge t base (run t base s (h₁ ++ c :: h₃)).state y = .taken →
          ∀ it ∈ newItems y (judgingPoint t (run t base s (h₁ ++ c :: h₃)).state y), it ∈ post
  | [], s, pre, post, ch, h => by
    have : s.started = s.started ++ (pre ++ ch :: post) := h
    have := congrArg List.length this
    simp at this
  | a :: h, s, pre, post, ch, hrun => by
    rw [run_cons] at hrun
    obtain ⟨m, hm⟩ := run_started t base (step t base s a).1 h
    by_cases ha : judge t base s a = .taken
    · have hs' : (step t base s a).1.started = s.started ++ newItems a (judgingPoint t s a) := by
        rw [step_taken ha]; rfl
      have hcut : newItems a (judgingPoint t s a) ++ m = pre ++ ch :: post := by
        rw [hm, hs', List.append_assoc] at hrun
        exact List.append_cancel_left hrun
      -- `ch` is among what `a` started, or after all of it
      rcases List.append_eq_append_iff.1 hcut with ⟨u, hu1, hu2⟩ | ⟨u, hu1, hu2⟩
      · obtain ⟨h₁, c, h₂, e, hj, hch, hrest⟩ := trace h (step t base s a).1 u post ch
          (by rw [hm, hu2])
        refine ⟨a :: h₁, c, h₂, by rw [e]; rfl, by rw [run_cons]; exact hj,
          by rw [run_cons]; exact hch, ?_⟩
        intro h₃ y h₄ e' hy
        rw [List.cons_append, run_cons] at hy ⊢
        exact hrest h₃ y h₄ e' hy
      · cases u with
        | nil =>
          obtain ⟨h₁, c, h₂, e, hj, hch, hrest⟩ := trace h (step t base s a).1 [] post ch
            (by rw [hm]; simpa using hu2.symm)
          refine ⟨a :: h₁, c, h₂, by rw [e]; rfl, by rw [run_cons]; exact hj,
            by rw [run_cons]; exact hch, ?_⟩
          intro h₃ y h₄ e' hy
          rw [List.cons_append, run_cons] at hy ⊢
          exact hrest h₃ y h₄ e' hy
        | cons z u =>
          rw [List.cons_append, List.cons.injEq] at hu2
          obtain ⟨rfl, hpost⟩ := hu2
          refine ⟨[], a, h, rfl, ha, by rw [show (run t base s []).state = s from rfl, hu1]; simp, ?_⟩
          intro h₃ y h₄ e' hy it hit
          rw [List.nil_append, run_cons] at hy hit
          rw [hpost]
          exact List.mem_append_right _ (run_started_mid (h₄ := h₄) hy (by rw [← e', hm]) it hit)
    · rw [step_refused ha] at hrun hm
      obtain ⟨h₁, c, h₂, e, hj, hch, hrest⟩ := trace h s pre post ch hrun
      have hskip : ∀ h', (run t base s (a :: h')).state = (run t base s h').state := fun h' => by
        rw [run_cons, step_refused ha]
      refine ⟨a :: h₁, c, h₂, by rw [e]; rfl, by rw [hskip]; exact hj, by rw [hskip]; exact hch, ?_⟩
      intro h₃ y h₄ e' hy
      rw [List.cons_append, hskip] at hy ⊢
      exact hrest h₃ y h₄ e' hy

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
    ∀ (h : List Act) (s : State), (∀ a ∈ h, a.stamp.time ≤ M) →
      (∀ pl, (reachedOf s pl).time ≤ M) → ∀ pl, (reachedOf (run t base s h).state pl).time ≤ M
  | [], _, _, hs => hs
  | a :: h, s, hh, hs => by
    rw [run_cons]
    refine clock_le h _ (fun b hb => hh b (List.mem_cons_of_mem _ hb)) fun pl => ?_
    by_cases hj : judge t base s a = .taken
    · rw [step_taken hj]
      by_cases hp : pl = a.place
      · subst hp
        rw [reachedOf_take_self]
        exact Nat.max_le.2 ⟨(judgingPoint_time (hh a (List.mem_cons_self ..)) (hs _)).2, hs _⟩
      · rw [reachedOf_take_ne _ _ _ hp]
        exact hs pl
    · rw [step_refused hj]
      exact hs pl

theorem openChallenges_spec {t : Table} {p : Nat} {ch : Item} :
    ∀ {l : List Item}, ch ∈ openChallenges t p l →
      ch.kind = .challenge ∧ ch.payload = .body (.person p) ∧
        ∃ pre post, l = pre ++ ch :: post ∧ ∀ it ∈ post, answers t p it = false
  | [], h => by cases h
  | it :: l, h => by
    rw [openChallenges] at h
    split at h
    · rename_i hc
      simp only [Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true', List.any_eq_false] at hc
      rcases List.mem_cons.1 h with rfl | h
      · exact ⟨hc.1.1, hc.1.2, [], l, rfl, fun x hx => by simpa using hc.2 x hx⟩
      · obtain ⟨h1, h2, pre, post, rfl, h3⟩ := openChallenges_spec h
        exact ⟨h1, h2, it :: pre, post, rfl, h3⟩
    · obtain ⟨h1, h2, pre, post, rfl, h3⟩ := openChallenges_spec h
      exact ⟨h1, h2, it :: pre, post, rfl, h3⟩

/-- A lane's first state holds no challenge. -/
theorem lane_no_challenge {seats : List Seat} {T stateId laneId : Nat} {timer : Option Nat}
    {signatures : Bool} :
    ∀ it ∈ (State.lane seats T stateId laneId timer signatures).started, it.kind ≠ .challenge := by
  intro it hit
  simp only [State.lane, List.mem_append, List.mem_map, List.mem_cons, List.not_mem_nil,
    or_false] at hit
  rcases hit with ⟨s, -, rfl⟩ | rfl | rfl <;> simp [Item.ownership]

/-- Laws 5, 21. -/
theorem silenceTakesTheSetTime : Machine.silenceTakesTheSetTime := by
  intro t ht base seats T stateId laneId timer signatures d h now a x os o s s₁
    hord hnear hst hj hos hw ho
  -- the voices do not reach T, so the act is a removal by silence
  obtain ⟨-, -, -, -, hb⟩ := owner_act_stands ht hj hst
  unfold tBacked at hb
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
      -- every stamp is at most the true time of the removal
      have hord' : ∀ y ∈ h, y.1 ≤ now := by
        intro y hy
        unfold Timed.inOrder at hord
        rw [List.map_append, List.pairwise_append] at hord
        exact hord.2.2 y.1 (List.mem_map.2 ⟨y, hy, rfl⟩) now (List.mem_cons_self ..)
      have hstamps : ∀ b ∈ h.map (·.2), b.stamp.time ≤ now := by
        intro b hb
        obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hb
        exact Nat.le_trans (hnear y (List.mem_append_left _ hy)).1 (hord' y hy)
      have ha : a.stamp.time ≤ now :=
        (hnear (now, a) (List.mem_append_right _ (List.mem_cons_self ..))).1
      have hzero : ∀ pl, (reachedOf s pl).time ≤ now := fun pl => Nat.zero_le _
      have hnow : (judgingPoint t s₁ a).time ≤ now :=
        (judgingPoint_time ha (clock_le (h.map (·.2)) s hstamps hzero _)).2
      -- the challenge was started by an act of the history
      obtain ⟨m, hm⟩ := run_started t base s (h.map (·.2))
      have hchm : ∃ pre', m = pre' ++ ch :: post := by
        have hcut : s.started ++ m = pre ++ ch :: post := by rw [← hm]; exact hsplit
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
      obtain ⟨g₁, c, g₂, e, hjc, hchc, hrest⟩ := trace (h.map (·.2)) s pre' post ch hm
      obtain ⟨h₁, h₂', rfl, rfl, e2⟩ := List.map_eq_append_iff.1 e
      obtain ⟨y, h₂, rfl, rfl, rfl⟩ := List.map_eq_cons_iff.1 e2
      obtain ⟨st, hstc, hst'⟩ := List.mem_map.1 hchc
      have hym : y ∈ h₁ ++ y :: h₂ := by simp
      have hcut : h₁ ++ y :: h₂ = h₁ ++ [(y.1, y.2)] ++ h₂ := by simp
      refine ⟨seat, set, h₁, h₂, y.1, y.2, hseat, hid, rfl, hcut, ?_, ?_, ?_, ?_⟩
      · have h1 := (hnear y (List.mem_append_left _ hym)).2
        have h2 : y.2.stamp.time ≤ ch.stamp.time := by
          rw [← hst']
          exact (judgingPoint_time (M := now) (hstamps y.2 (List.mem_map.2 ⟨y, hym, rfl⟩))
            (clock_le (h₁.map (·.2)) s
              (fun b hb => hstamps b (by rw [List.map_append]; exact List.mem_append_left _ hb))
              hzero _)).1
        omega
      · unfold verdictAfter
        exact hjc
      · exact ⟨st, hstc, by rw [← hst'] at hk; exact hk, by rw [← hst'] at hp; exact hp⟩
      · rintro h₃ h₄ z rfl hz sz hsz ⟨hkz, hhz⟩
        have hz' : judge t base (run t base s (h₁.map (·.2) ++ y.2 :: h₃.map (·.2))).state z.2 =
            .taken := by
          have e3 : (h₁ ++ [(y.1, y.2)] ++ h₃).map (·.2) =
              h₁.map (·.2) ++ y.2 :: h₃.map (·.2) := by simp
          rw [← e3]
          unfold verdictAfter at hz
          exact hz
        have hmid : (h₃ ++ [z] ++ h₄).map (·.2) = h₃.map (·.2) ++ z.2 :: h₄.map (·.2) := by simp
        have hq := hrest (h₃.map (·.2)) z.2 (h₄.map (·.2)) hmid
        have hin := hq hz' _ (List.mem_map.2 ⟨sz, hsz, rfl⟩)
        have := hno _ hin
        simp [answers, hkz, hhz] at this

end Machine.Proofs
