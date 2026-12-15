import Machine.Proofs.Laws.ADOwners

/-!
# Section D: the clock of a challenge, and the read of a closed lane

`herAnswerStopsHerClock`, `aSecondChallengeChangesNothing` and
`aClosedLaneStaysReadable`.
-/

namespace Machine.Proofs.Laws.AD
open Machine

/-! ## Open challenges -/

theorem openChallenges_none {t : Table} {p : Nat} :
    ∀ {l : List Item}, (∀ y ∈ l, ¬(y.kind = .challenge ∧ y.payload = .body (.person p))) →
      openChallenges t p l = []
  | [], _ => rfl
  | it :: l, h => by
    rw [openChallenges]
    have hit := h it (List.mem_cons_self ..)
    have : (it.kind == .challenge && it.payload == .body (.person p) &&
        !l.any (answers t p)) = false := by
      simp only [Bool.and_eq_false_iff, beq_eq_false_iff_ne, ne_eq]
      by_cases hk : it.kind = .challenge
      · exact .inl (.inr fun hp => hit ⟨hk, hp⟩)
      · exact .inl (.inl hk)
    rw [this]
    exact openChallenges_none fun y hy => h y (List.mem_cons_of_mem _ hy)

/-- An answer of hers after every challenge leaves none open. -/
theorem openChallenges_answered {t : Table} {p : Nat} {new : List Item}
    (hans : ∃ x ∈ new, answers t p x = true)
    (hno : ∀ y ∈ new, ¬(y.kind = .challenge ∧ y.payload = .body (.person p))) :
    ∀ old : List Item, openChallenges t p (old ++ new) = []
  | [] => openChallenges_none hno
  | it :: old => by
    rw [List.cons_append, openChallenges]
    have : (old ++ new).any (answers t p) = true := by
      obtain ⟨x, hx, ha⟩ := hans
      exact List.any_eq_true.2 ⟨x, List.mem_append_right _ hx, ha⟩
    simp only [this, Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false]
    exact openChallenges_answered hans hno old

/-- New items with no answer of hers leave the old open challenges open. -/
theorem openChallenges_append {t : Table} {p : Nat} {new : List Item}
    (hno : ∀ y ∈ new, answers t p y = false) :
    ∀ old : List Item,
      openChallenges t p (old ++ new) = openChallenges t p old ++ openChallenges t p new
  | [] => rfl
  | it :: old => by
    rw [List.cons_append, openChallenges, openChallenges]
    have : (old ++ new).any (answers t p) = old.any (answers t p) := by
      rw [List.any_append]
      have : new.any (answers t p) = false := List.any_eq_false.2 fun y hy h => by
        rw [hno y hy] at h; cases h
      rw [this, Bool.or_false]
    rw [this, openChallenges_append hno old]
    split <;> rfl

theorem openChallenges_mem {t : Table} {p : Nat} {l : List Item} {ch : Item}
    (h : ch ∈ openChallenges t p l) : ch ∈ l ∧ ch.kind = .challenge := by
  obtain ⟨hk, -, pre, post, hl, -⟩ := openChallenges_spec h
  exact ⟨by rw [hl]; simp, hk⟩

/-- What a start of hers holds, by kind: an "I am here" and a voice are held
by their sender; a challenge is not against its sender. -/
theorem start_holder {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v3 base s a = .taken) {st : Start} (hst : st ∈ a.starts) :
    ((st.kind = .here ∨ st.kind = .voice) → st.holder = a.sender.who) ∧
      (st.kind = .challenge → ∀ q, st.payload = .body (.person q) → a.sender.who ≠ .person q) := by
  have hp := (startBacked_parts ((backed_parts (judge_taken hj).2.1).2.1 st hst)).2
  refine ⟨fun hk => ?_, fun hk q hq => ?_⟩
  · unfold payloadOk at hp
    rcases hk with hk | hk
    · rw [hk] at hp
      cases hpl : st.payload with
      | body b => rw [hpl] at hp; simpa using hp
      | names c u => rw [hpl] at hp; simpa using hp
    · rw [hk] at hp
      cases hpl : st.payload with
      | body b => rw [hpl] at hp; cases hp
      | names c u =>
        rw [hpl] at hp
        simp only [Bool.and_eq_true, beq_iff_eq] at hp
        exact hp.1.1.1
  · unfold payloadOk at hp
    rw [hk, hq] at hp
    simp only [Bool.and_eq_true, bne_iff_ne, ne_eq] at hp
    exact hp.1.1

/-! ## Chains and the ids of a lane -/

theorem rightOn_kind {it : Item} {pl : Place} {r : Right} (h : rightOn it pl = some r) :
    it.kind = .ownership ∨ it.kind = .given ∨ it.kind = .lent := by
  unfold rightOn at h
  cases pl with
  | part n =>
    simp only at h
    split at h
    · rename_i hk; exact .inl (by simpa using hk)
    · split at h
      · rename_i hk
        simp only [Bool.or_eq_true, beq_iff_eq] at hk
        exact .inr hk
      · cases h
  | _ => cases h

theorem ancestors_src {started : List Item} {j : Id} :
    ∀ {f : Nat} {i : Id}, j ∈ ancestors started true f i →
      ∃ y ∈ started, y.hangs = true ∧ y.src = some j
  | 0, _, h => by simp [ancestors] at h
  | f + 1, i, h => by
    rw [ancestors] at h
    cases hf : find started i with
    | none => rw [hf] at h; cases h
    | some it =>
      rw [hf] at h
      simp only at h
      cases hh : it.hangs with
      | false => simp [hh] at h
      | true =>
        cases hs : it.src with
        | none => simp [hh, hs] at h
        | some j' =>
          simp only [hh, hs, Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false,
            List.mem_cons] at h
          rcases h with rfl | h
          · exact ⟨it, find_mem hf, hh, hs⟩
          · exact ancestors_src h

theorem hangsOnEarlier_spec :
    ∀ (l : List Item) (seen : List (Id × Kind)), hangsOnEarlier l seen = true →
      ∀ y ∈ l, y.hangs = true → ∃ jj, y.src = some jj ∧
        ((∃ q ∈ seen, q.1 = jj ∧ (q.2 = .ownership ∨ q.2 = .given ∨ q.2 = .lent)) ∨
          ∃ x ∈ l, x.id = jj ∧ (x.kind = .ownership ∨ x.kind = .given ∨ x.kind = .lent))
  | [], _, _, y, hy, _ => by cases hy
  | it :: rest, seen, h, y, hy, hh => by
    rw [hangsOnEarlier, Bool.and_eq_true] at h
    rcases List.mem_cons.1 hy with rfl | hy
    · have h1 := h.1
      rw [hh] at h1
      simp only [Bool.not_true, Bool.false_or, Option.any_eq_true, List.any_eq_true,
        Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true] at h1
      obtain ⟨jj, hs, q, hq, hq1, hq2⟩ := h1
      exact ⟨jj, hs, .inl ⟨q, hq, hq1, by rcases hq2 with (h | h) | h <;> simp [h]⟩⟩
    · obtain ⟨jj, hs, hq⟩ := hangsOnEarlier_spec rest _ h.2 y hy hh
      refine ⟨jj, hs, ?_⟩
      rcases hq with ⟨q, hq, hq1, hq2⟩ | ⟨x, hx, hx1, hx2⟩
      · rcases List.mem_cons.1 hq with rfl | hq
        · exact .inr ⟨it, List.mem_cons_self .., hq1, hq2⟩
        · exact .inl ⟨q, hq, hq1, hq2⟩
      · exact .inr ⟨x, List.mem_cons_of_mem _ hx, hx1, hx2⟩

/-- Ending lanes changes no right's standing, in a state whose ids differ and
in which what hangs hangs on a right. -/
theorem stands_end_lanes {started : List Item} {ended es : List Id}
    (hd : (started.map (·.id)).Nodup) (hho : hangsOnEarlier started [] = true)
    (hes : ∀ e ∈ es, ∃ x ∈ started, x.id = e ∧ x.kind = .lane)
    {it : Item} (hit : it ∈ started)
    (hk : it.kind = .ownership ∨ it.kind = .given ∨ it.kind = .lent) :
    stands started (ended ++ es) it.id = stands started ended it.id := by
  have hf := find_of_mem hd hit
  unfold stands
  rw [hf]
  simp only
  split
  · rfl
  · rw [Bool.eq_iff_iff, chainLive_ends]
    refine ⟨fun h => h.1, fun h => ⟨h, fun e he => ?_⟩⟩
    obtain ⟨x, hx, hxe, hxk⟩ := hes e he
    refine ⟨fun hie => ?_, fun hanc => ?_⟩
    · have := find_of_mem hd hx
      rw [hxe, ← hie, hf] at this
      cases this
      rcases hk with h' | h' | h' <;> rw [hxk] at h' <;> cases h'
    · obtain ⟨y, hy, hyh, hys⟩ := ancestors_src hanc
      obtain ⟨jj, hs, hq⟩ := hangsOnEarlier_spec started [] hho y hy hyh
      rw [hys] at hs
      cases hs
      rcases hq with ⟨q, hq, -⟩ | ⟨z, hz, hz1, hz2⟩
      · cases hq
      · have h1 := find_of_mem hd hz
        have h2 := find_of_mem hd hx
        rw [hz1] at h1
        rw [hxe, h1] at h2
        cases h2
        rcases hz2 with h' | h' | h' <;> rw [hxk] at h' <;> cases h'

end Machine.Proofs.Laws.AD

namespace Machine.Proofs.Laws
open Machine Machine.Proofs.Laws.AD

/-- Law 21. -/
theorem herAnswerStopsHerClock : Machine.Laws.herAnswerStopsHerClock := by
  intro base s a p hj hsend ⟨st, hst, hk⟩ timer now
  rw [step_taken hj, take_started]
  have hnone : openChallenges Table.v3 p
      (s.started ++ newItems a (judgingPoint Table.v3 s a)) = [] := by
    refine openChallenges_answered ?_ ?_ s.started
    · refine ⟨_, List.mem_map.2 ⟨st, hst, rfl⟩, ?_⟩
      have hh := (start_holder hj hst).1 hk
      rw [hsend] at hh
      rcases hk with hk | hk <;> simp [answers, hh, hk, show Table.v3.anyVoiceAnswers = true from rfl]
    · intro y hy ⟨hyk, hyp⟩
      obtain ⟨x, hx, rfl⟩ := List.mem_map.1 hy
      exact (start_holder hj hx).2 hyk p hyp hsend
  unfold timedOut
  cases timer with
  | none => rfl
  | some set => rw [hnone]; rfl

/-- Law 21. -/
theorem aSecondChallengeChangesNothing : Machine.Laws.aSecondChallengeChangesNothing := by
  intro base seats T stateId laneId timer₀ signatures h a p hne hopen timer now
  -- every challenge sits below the fixed path's clock
  have hinv : ∀ it ∈ (run Table.v3 base (State.lane seats T stateId laneId timer₀ signatures)
      h).state.started, it.kind = .challenge →
        it.stamp.time ≤ (reachedOf (run Table.v3 base
          (State.lane seats T stateId laneId timer₀ signatures) h).state .fixed).time := by
    refine run_induct (P := fun st => ∀ it ∈ st.started, it.kind = .challenge →
      it.stamp.time ≤ (reachedOf st .fixed).time) (fun st b hst => ?_) h _
      (fun it hit hk => absurd hk (lane_no_challenge it hit))
    by_cases hj : judge Table.v3 base st b = .taken
    · rw [step_taken hj]
      intro it hit hk
      rw [take_started] at hit
      by_cases hp : b.place = .fixed
      · rw [← hp, reachedOf_take_self]
        rcases List.mem_append.1 hit with hit | hit
        · have := hst it hit hk
          rw [← hp] at this
          simp only [Stamp.later]; omega
        · obtain ⟨x, -, rfl⟩ := List.mem_map.1 hit
          simp only [Stamp.later]; omega
      · rw [reachedOf_take_ne _ _ _ (fun e => hp e.symm)]
        rcases List.mem_append.1 hit with hit | hit
        · exact hst it hit hk
        · exfalso
          obtain ⟨x, hx, rfl⟩ := List.mem_map.1 hit
          exact hp (place_fixed (backed_placed (judge_taken hj).2.1) hx
            (entry_fixed v3_mem (by simp at hk; rw [hk]; rfl)))
    · rw [step_refused hj]; exact hst
  rw [run_snoc]
  generalize hL : run Table.v3 base (State.lane seats T stateId laneId timer₀ signatures) h = L
    at hinv hopen ⊢
  rcases lineStep_cases Table.v3 base L a with e | ⟨-, hj, e⟩
  · rw [e]
  · rw [e, take_started]
    have hno : ∀ y ∈ newItems a (judgingPoint Table.v3 L.state a), answers Table.v3 p y = false := by
      intro y hy
      obtain ⟨x, hx, rfl⟩ := List.mem_map.1 hy
      cases ha : answers Table.v3 p { x with place := a.place, stamp := judgingPoint Table.v3 L.state a }
      · rfl
      · exfalso
        simp only [answers, Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true,
          show Table.v3.anyFixedActAnswers = false from rfl, Bool.false_and, or_false] at ha
        have hk : x.kind = .here ∨ x.kind = .voice := by
          rcases ha.2 with h | h
          · rcases h with h | ⟨h, -⟩
            · exact .inl h
            · exact .inr h
          · exact absurd h (by simp)
        have := (start_holder hj hx).1 hk
        exact hne (by rw [← this]; exact ha.1)
    unfold timedOut
    rw [openChallenges_append hno]
    cases timer with
    | none => rfl
    | some set =>
      simp only [List.any_append]
      obtain ⟨ch0, hch0⟩ := List.exists_mem_of_ne_nil _ hopen
      obtain ⟨hch0m, hch0k⟩ := openChallenges_mem hch0
      have h0 := hinv ch0 hch0m hch0k
      cases hold : (openChallenges Table.v3 p L.state.started).any
          (fun ch => decide (ch.stamp.time + set ≤ now.time))
      · simp only [Bool.false_or]
        rw [List.any_eq_false]
        intro y hy hyt
        obtain ⟨hym, hyk⟩ := openChallenges_mem hy
        obtain ⟨x, hx, rfl⟩ := List.mem_map.1 hym
        have hp := place_fixed (backed_placed (judge_taken hj).2.1) hx
          (entry_fixed v3_mem (by simp at hyk; rw [hyk]; rfl))
        have hjp := anActIsJudgedAtTheLaterOfItsStampAndItsPlace L.state a
        have : ch0.stamp.time + set ≤ now.time := by
          simp only [decide_eq_true_eq] at hyt
          rw [hjp, hp] at hyt
          simp only [Stamp.later] at hyt
          omega
        have := List.any_eq_false.1 hold ch0 hch0
        simp_all
      · rfl

/-- Law 20. -/
theorem aClosedLaneStaysReadable : Machine.Laws.aClosedLaneStaysReadable := by
  intro t base l a p hwm hstarts hends
  simp only [State.wellMade, Bool.and_eq_true] at hwm
  obtain ⟨⟨⟨⟨hsound, -⟩, hho⟩, -⟩, -⟩ := hwm
  obtain ⟨hd, -, -, -⟩ := sound_parts hsound
  simp only [Line.seenBy]
  rcases lineStep_cases t base l a with e | ⟨-, -, e⟩
  · rw [e]
  · rw [e]
    have hst : (l.state.take a (judgingPoint t l.state a)).started = l.state.started := by
      rw [take_started]; simp [newItems, hstarts]
    rw [hst]
    refine List.filter_congr fun it _ => ?_
    have hms : ∀ (who : Party) (pl : Place),
        maySee (l.state.take a (judgingPoint t l.state a)) who pl = maySee l.state who pl := by
      intro who pl
      unfold maySee
      rw [hst, take_ended]
      have hes : ∀ e ∈ a.ends, ∃ x ∈ l.state.started, x.id = e ∧ x.kind = .lane := by
        intro e he
        have := hends e he
        cases hf : find l.state.started e with
        | none => rw [hf] at this; cases this
        | some x =>
          rw [hf] at this
          exact ⟨x, find_mem hf, find_id hf, by simpa using this⟩
      rw [Bool.eq_iff_iff]
      simp only [List.any_eq_true, Bool.and_eq_true, Option.any_eq_true]
      refine exists_congr fun x => and_congr_right fun hx => ?_
      constructor
      · rintro ⟨⟨h1, r, hr, h2⟩, h3⟩
        refine ⟨⟨h1, r, hr, h2⟩, ?_⟩
        rwa [stands_end_lanes hd hho hes hx (rightOn_kind hr)] at h3
      · rintro ⟨⟨h1, r, hr, h2⟩, h3⟩
        refine ⟨⟨h1, r, hr, h2⟩, ?_⟩
        rwa [stands_end_lanes hd hho hes hx (rightOn_kind hr)]
    rw [hms]

end Machine.Proofs.Laws
