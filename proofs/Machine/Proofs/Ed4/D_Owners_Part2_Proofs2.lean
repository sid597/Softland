import Machine.Proofs.Ed4.D_Owners_Part2_Proofs

/-!
# D_Owners, part 2, tier 2 (run 5, edition 4, `Frozen: 28c5f962`)

- `whatAClosedLaneTakes` (K341, said again by sitting 3's line 6): through the
  contract (`judge_taken_refusal`, `refuser_none_iff`, `closeObjects_iff`,
  `judge_taken_live`, `liveWith_ends_live`, `judge_taken_backed`,
  `Backed_starts`, `startBacked_iff`, `judgingPoint_idsOf`), with
  `atMostOneLane_reached` of tier 1. No evaluation.
-/

namespace Machine.Proofs.Ed4.D_Owners_Part22

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.Reached
open Machine.Proofs.Ed4.DOwnersPart2

/-! ## Lists -/

theorem le_foldl_max : ∀ (ns : List Nat) (m : Nat),
    m ≤ ns.foldl max m ∧ ∀ n ∈ ns, n ≤ ns.foldl max m
  | [], m => ⟨Nat.le_refl m, fun _ h => by cases h⟩
  | x :: xs, m => by
    obtain ⟨h1, h2⟩ := le_foldl_max xs (max m x)
    rw [List.foldl_cons]
    refine ⟨Nat.le_trans (Nat.le_max_left m x) h1, fun n hn => ?_⟩
    rcases List.mem_cons.1 hn with rfl | hn
    · exact Nat.le_trans (Nat.le_max_right m n) h1
    · exact h2 n hn

theorem mem_le_maxOf {ns : List Nat} {n : Nat} (h : n ∈ ns) : n ≤ maxOf ns :=
  (le_foldl_max ns 0).2 n h

/-! ## The act as the gate reads it: made ids change no kind and no payload -/

theorem madeStarts_length : ∀ (x : ActId) (n : Nat) (l : List Start),
    (madeStarts x n l).length = l.length
  | _, _, [] => rfl
  | x, n, _ :: rest => by
    simp only [madeStarts, List.length_cons, madeStarts_length x (n + 1) rest]

theorem madeStarts_map {β : Type} (f : Start → β) (hf : ∀ (st : Start) (i : Id), f { st with id := i } = f st) :
    ∀ (x : ActId) (n : Nat) (l : List Start), (madeStarts x n l).map f = l.map f
  | _, _, [] => rfl
  | x, n, y :: rest => by
    simp only [madeStarts, List.map_cons, hf, madeStarts_map f hf x (n + 1) rest]

theorem madeStarts_findSome {β : Type} (f : Start → Option β)
    (hf : ∀ (st : Start) (i : Id), f { st with id := i } = f st) :
    ∀ (x : ActId) (n : Nat) (l : List Start), (madeStarts x n l).findSome? f = l.findSome? f
  | _, _, [] => rfl
  | x, n, y :: rest => by
    simp only [madeStarts, List.findSome?_cons, hf, madeStarts_findSome f hf x (n + 1) rest]

theorem idsOf_v5 (a : Act) : Table.v5.idsOf a = { a with starts := madeStarts a.id 0 a.starts } := by
  unfold Table.idsOf; rfl

theorem idsOf_starts_length (a : Act) : (Table.v5.idsOf a).starts.length = a.starts.length := by
  rw [idsOf_v5]; exact madeStarts_length _ _ _

theorem startsState_idsOf (a : Act) : startsState (Table.v5.idsOf a) = startsState a := by
  unfold startsState
  rw [idsOf_v5]
  exact madeStarts_findSome _ (fun _ _ => rfl) _ _ _

theorem votersOf_idsOf (a : Act) (started : List Item) :
    votersOf (Table.v5.idsOf a) started = votersOf a started := by
  unfold votersOf; rw [idsOf_standsOn]

/-- What a content's start keeps of the act's start: its kind and payload
depend on neither its id nor its made id. -/
theorem content_kp (a : Act) :
    (contentOf (Table.v5.idsOf a)).starts.map (fun st => (st.kind, st.payload)) =
      (contentOf a).starts.map (fun st => (st.kind, st.payload)) := by
  rw [idsOf_v5]
  unfold contentOf
  simp only [List.map_map]
  exact madeStarts_map _ (fun st i => by
    simp only [Function.comp, Start.forContent, Start.inAct, bodyAll]
    split <;> rfl) _ _ _

theorem content_kind (a : Act) (st : Start) :
    (bodyAll (Start.inAct a.id (Start.forContent a st))).kind = st.kind := by
  simp only [Start.forContent, Start.inAct, bodyAll]
  split <;> rfl

theorem timerOnShape_congr (started : List Item) {c c' : Content} (he : c.ends = c'.ends)
    (hs : c.starts.map (fun st => (st.kind, st.payload)) =
      c'.starts.map (fun st => (st.kind, st.payload))) :
    timerOnShape started c = timerOnShape started c' := by
  obtain ⟨p, cs, ce⟩ := c
  obtain ⟨p', cs', ce'⟩ := c'
  simp only at he hs
  subst he
  unfold timerOnShape
  simp only
  rcases ownerState started with _ | ⟨_, os⟩
  · rfl
  match cs, cs', hs with
  | [], [], _ => rfl
  | [x], [x'], hs =>
    simp only [List.map_cons, List.map_nil, List.cons.injEq, Prod.mk.injEq, and_true] at hs
    obtain ⟨hk, hp⟩ := hs
    dsimp only
    rw [hk, hp]
  | [], _ :: _, hs => simp at hs
  | _ :: _, [], hs => simp at hs
  | [_], _ :: _ :: _, hs => simp at hs
  | _ :: _ :: _, [_], hs => simp at hs
  | _ :: _ :: r, _ :: _ :: r', _ => rfl

theorem timerOnShape_parts {started : List Item} {c : Content} (h : timerOnShape started c = true) :
    c.ends = [] ∧ ∃ st, c.starts = [st] ∧ st.kind = .ownerState := by
  unfold timerOnShape at h
  rcases hos : ownerState started with _ | ⟨y, os⟩
  · simp [hos] at h
  rcases hcs : c.starts with _ | ⟨st, _ | ⟨z, r⟩⟩
  · simp [hos, hcs] at h
  · simp only [hos, hcs, Bool.and_eq_true, List.isEmpty_iff, beq_iff_eq] at h
    exact ⟨h.1.1.2, st, rfl, h.1.2⟩
  · simp [hos, hcs] at h

/-! ## A removal by silence, as the gate reads it, is one as the statement says it -/

theorem timedOut_v5 (started : List Item) (sent : List Sent) (timer : Option Nat) (now : Stamp)
    (p : Nat) : timedOut Table.v5 started sent timer now p = timedOut Table.v3 started sent timer now p := by
  have ha : ∀ (p : Nat) (it : Item) (stops : List FixedAct),
      answers Table.v5 p it stops = answers Table.v3 p it stops := by
    intro p it stops; unfold answers; rfl
  have hc : ∀ (p : Nat) (stops : List FixedAct) (begun : Item → Bool) (l : List Item),
      openChallengesBy Table.v5 p stops begun l = openChallengesBy Table.v3 p stops begun l := by
    intro p stops begun l
    induction l with
    | nil => rfl
    | cons it rest ih => simp only [openChallengesBy, ha, ih]
  unfold timedOut
  simp only [hc]
  rfl

theorem rests_removal {s : State} {now : Stamp} {a : Act}
    (h : restsOnSilence Table.v5 (Table.v5.idsOf a) s.started s.sent now = true) :
    isRemovalBySilence s now a ∧ a.starts.length = 1 ∧ ∃ os', startsState a = some os' := by
  unfold restsOnSilence at h
  rcases ho : ownerState s.started with _ | ⟨x, os⟩
  · rw [ho] at h; cases h
  rw [ho] at h
  simp only at h
  unfold bySilence at h
  rw [startsState_idsOf, idsOf_ends, idsOf_starts_length, votersOf_idsOf] at h
  simp only [timedOut_v5] at h
  rcases hs : startsState a with _ | os'
  · rw [hs] at h; cases h
  rw [hs] at h
  simp only [Bool.and_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff, beq_iff_eq,
    List.all_eq_true, List.any_eq_true] at h
  obtain ⟨⟨⟨⟨hne, hlen⟩, hall⟩, heq⟩, hwin⟩ := h
  refine ⟨⟨x, os, ho, hne, hlen, fun o ho' => ?_, ?_, hwin⟩, hlen, os', rfl⟩
  · obtain ⟨seat, hseat, hh⟩ := hall o ho'
    exact ⟨seat, hseat, hh⟩
  · rw [hs, heq]

/-! ## Level 0 in `Table.v5` -/

theorem kind_of_level_zero (k : Kind)
    (h : (match (Table.v5.entry k).level with | .is n => n) ≤ 0) :
    k = .here ∨ k = .challenge ∨ k = .voice ∨ k = .narrowing ∨ k = .vault := by
  revert h; cases k <;> decide

theorem vault_baseOnly : (Table.v5.entry .vault).baseOnly = true := by decide

theorem ownership_endLevel {started : List Item} {e : Id} {it : Item}
    (hf : find started e = some it) (hk : it.kind = .ownership) :
    1 ≤ endLevel Table.v5 started e := by
  unfold endLevel
  rw [hf]
  simp only [hk, Kind.endsFreely, Bool.false_eq_true, ite_false]
  exact Nat.le_max_left _ _

/-! ## `whatAClosedLaneTakes` -/

/-- Laws 19, 20 (K341, said again). Through the contract: yes. -/
theorem whatAClosedLaneTakes : Machine.Laws.whatAClosedLaneTakes := by
  intro b l a hn hc hj
  have hR : Reached Table.v5 l.state := by
    rcases hn with ⟨hr, -⟩ | ⟨hr, -⟩
    · exact ⟨b, l, Or.inl hr, rfl⟩
    · exact ⟨b, l, Or.inr hr, rfl⟩
  have h1 := atMostOneLane_reached l.state hR
  obtain ⟨hne, it₀, hf, hend⟩ := (openOf_closed_iff _).1 hc
  have hit₀ := List.mem_of_find?_eq_some hf
  have hk₀ : it₀.kind = .lane := by simpa using List.find?_some hf
  have hunm : unmade l.state.started l.state.line = false := by
    cases hc' : unmade l.state.started l.state.line
    · rfl
    · exfalso
      rw [unmade_iff] at hc'
      have := List.any_eq_false.1 hc'.2 it₀ hit₀
      simp [hk₀] at this
  have hopen : openFor Table.v5 l.state = .closed := by
    unfold openFor; rw [hunm]; simpa using hc
  have hnow : nowOf Table.v5 l.state a = judgingPoint Table.v5 l.state a :=
    judgingPoint_idsOf _ _ _
  have hlev : levelAt Table.v5 l.state (judgingPoint Table.v5 l.state a) (Table.v5.idsOf a) = 0 := by
    have hr := judge_taken_refusal hj
    unfold refusal at hr
    have h3 := (refuser_none_iff.1 hr).2.2.1
    rw [hopen, hnow] at h3
    refine Nat.le_zero.1 (Nat.not_lt.1 fun hlt => ?_)
    rw [closeObjects_iff.2 ⟨rfl, hlt⟩] at h3
    cases h3
  -- no end names the lane's "open": it is ended already
  have hlive := liveWith_ends_live (judge_taken_live hj)
  rw [idsOf_ends] at hlive
  have hnolane : ∀ e ∈ a.ends, ∀ it, find l.state.started e = some it → it.kind ≠ .lane := by
    intro e he it hfi hk
    have hit : it ∈ l.state.started := List.mem_of_find?_eq_some hfi
    have hid : it.id = e := by simpa using List.find?_some hfi
    have heq := eq_of_filter_le_one (p := fun it : Item => it.kind == .lane) h1 hit hit₀
      (by simpa using hk) (by simpa using hk₀)
    have h2 := (hlive e he).2
    rw [← hid, heq, hend] at h2
    cases h2
  by_cases hs : restsOnSilence Table.v5 (Table.v5.idsOf a) l.state.started l.state.sent
      (judgingPoint Table.v5 l.state a) = true
  · -- a removal by silence
    obtain ⟨hrem, hlen, os', hss⟩ := rests_removal hs
    obtain ⟨x, hx⟩ : ∃ x, a.starts = [x] := List.length_eq_one_iff.1 hlen
    refine ⟨fun st hst => ?_, fun e he it hfi => ⟨hnolane e he it hfi, fun _ => hrem⟩⟩
    rw [hx, List.mem_singleton] at hst
    rw [hst]
    refine Or.inr (Or.inr (Or.inr (Or.inr ⟨?_, Or.inl hrem⟩)))
    unfold startsState at hss
    rw [hx] at hss
    simp only [List.findSome?_cons, List.findSome?_nil] at hss
    cases hk : (x.kind == Kind.ownerState)
    · simp [hk] at hss
    · exact beq_iff_eq.1 hk
  by_cases ht : timerOnShape l.state.started (contentOf (Table.v5.idsOf a)) = true
  · -- the timer switched on
    have ht' : timerOnShape l.state.started (contentOf a) = true := by
      rw [← timerOnShape_congr l.state.started (by rw [contentOf, contentOf, idsOf_ends])
        (content_kp a)]
      exact ht
    obtain ⟨hends, st, hst, hk⟩ := timerOnShape_parts ht'
    have hends' : a.ends = [] := hends
    refine ⟨fun st0 hst0 => ?_, fun e he => by rw [hends'] at he; cases he⟩
    have hmap : a.starts.map (fun st => bodyAll (Start.inAct a.id (Start.forContent a st))) = [st] :=
      hst
    have hmem : bodyAll (Start.inAct a.id (Start.forContent a st0)) ∈ [st] := by
      rw [← hmap]; exact List.mem_map_of_mem hst0
    rw [List.mem_singleton] at hmem
    have hk0 : st0.kind = .ownerState := by rw [← content_kind a st0, hmem, hk]
    exact Or.inr (Or.inr (Or.inr (Or.inr ⟨hk0, Or.inr ht'⟩)))
  · -- the act's own level is 0
    have hl : (Table.v5.idsOf a).level Table.v5 l.state.started = 0 := by
      unfold levelAt at hlev
      have hs' : restsOnSilence Table.v5 (Table.v5.idsOf a) l.state.started l.state.sent
          (judgingPoint Table.v5 l.state a) = false := by simpa using hs
      have ht'' : timerOnShape l.state.started (contentOf (Table.v5.idsOf a)) = false := by
        simpa using ht
      rw [hs', ht''] at hlev
      simpa using hlev
    unfold Act.level at hl
    have hback := Backed_starts (judge_taken_backed hj)
    refine ⟨fun st0 hst0 => ?_, fun e he it hfi => ⟨hnolane e he it hfi, fun hk => ?_⟩⟩
    · obtain ⟨st, hst, hk⟩ := mem_starts_idsOf (t := Table.v5) hst0
      have hle := mem_le_maxOf (List.mem_append_left
        ((Table.v5.idsOf a).ends.map (endLevel Table.v5 l.state.started)) (List.mem_map_of_mem
        (f := fun st : Start => match (Table.v5.entry st.kind).level with | .is n => n) hst))
      rw [hl] at hle
      rcases kind_of_level_zero st.kind hle with h | h | h | h | h
      · exact Or.inr (Or.inl (hk ▸ h))
      · exact Or.inl (hk ▸ h)
      · exact Or.inr (Or.inr (Or.inl (hk ▸ h)))
      · exact Or.inr (Or.inr (Or.inr (Or.inl (hk ▸ h))))
      · exfalso
        have hb := (startBacked_iff.1 (hback st hst)).1
        rw [h, vault_baseOnly] at hb
        have hib : isBase l.state.started l.state.line = false := by
          cases hline : l.state.line with
          | base => exact absurd hline hne
          | lane n => rfl
          | notSaid =>
            have hany : l.state.started.any (fun it => it.kind == .lane) = true :=
              List.any_eq_true.2 ⟨it₀, hit₀, by simp [hk₀]⟩
            simp [isBase, hany]
        simp [inBase, hib] at hb
    · exfalso
      have he' : e ∈ (Table.v5.idsOf a).ends := by rw [idsOf_ends]; exact he
      have hle := mem_le_maxOf (List.mem_append_right
        ((Table.v5.idsOf a).starts.map
          (fun st : Start => match (Table.v5.entry st.kind).level with | .is n => n))
        (List.mem_map_of_mem
        (f := endLevel Table.v5 l.state.started) he'))
      rw [hl] at hle
      have := ownership_endLevel hfi hk
      omega

end Machine.Proofs.Ed4.D_Owners_Part22
