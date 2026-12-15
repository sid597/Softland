import Machine.Proofs.Laws.ADOwners

/-!
# Section D: what the code may not refuse

The statements of section D that spell an act out, or that say of an act that
is live and backed, and says what else it is, that it is taken:
`anOwnerActIsJudgedByTheStateItLeaves`, `aRemovalBySilenceIsTaken`,
`anIAmHereIsTakenWhileSheOwns`, `aPersonWhoHasSignedInMakesALane`. And
`whatAClosedLaneTakes`, which says what a closed lane does not take.
-/

namespace Machine.Proofs.Laws.AD
open Machine

theorem foldl_sum : ∀ (l : List Nat) (n : Nat), l.foldl (· + ·) n = n + l.sum
  | [], n => by simp
  | x :: l, n => by
    rw [List.foldl_cons, foldl_sum l, List.sum_cons]
    omega

theorem le_sum_of_mem {l : List Seat} {x : Seat} (h : x ∈ l) :
    x.weight ≤ (l.map (·.weight)).sum := by
  induction l with
  | nil => cases h
  | cons y l ih =>
    rw [List.map_cons, List.sum_cons]
    rcases List.mem_cons.1 h with rfl | h
    · omega
    · have := ih h; omega

theorem lt_sum_of_two {l : List Seat} {x : Seat} (h : x ∈ l) (h2 : 2 ≤ l.length)
    (hw : ∀ y ∈ l, 1 ≤ y.weight) : x.weight + 1 ≤ (l.map (·.weight)).sum := by
  induction l with
  | nil => cases h
  | cons y l ih =>
    rw [List.map_cons, List.sum_cons]
    rcases List.mem_cons.1 h with rfl | h
    · obtain ⟨z, hz⟩ : ∃ z, z ∈ l := by
        cases l with
        | nil => simp at h2
        | cons z _ => exact ⟨z, List.mem_cons_self ..⟩
      have := le_sum_of_mem hz
      have := hw z (List.mem_cons_of_mem _ hz)
      omega
    · have hy := hw y (List.mem_cons_self ..)
      by_cases hl : 2 ≤ l.length
      · have := ih h hl (fun z hz => hw z (List.mem_cons_of_mem _ hz)); omega
      · have := le_sum_of_mem h; omega

/-- A removal by silence leaves an owner state that meets laws 17 and 18, if
it leaves an owner. -/
theorem silence_lawful {os : OwnerState} {ends : List Id} (hm : os.meetsLaws17And18 = true)
    (hrest : ∃ seat ∈ os.seats, seat.id ∉ ends) :
    lawfulState Table.v3.code
      { os with seats := os.seats.filter (fun seat => !ends.contains seat.id),
                T := min os.T (((os.seats.filter (fun seat => !ends.contains seat.id)).map
                  (·.weight)).foldl (· + ·) 0) } = true := by
  simp only [OwnerState.meetsLaws17And18, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true,
    Bool.or_eq_true] at hm
  obtain ⟨⟨⟨⟨hT, hw⟩, -⟩, h2⟩, hd⟩ := hm
  generalize hr : os.seats.filter (fun seat => !ends.contains seat.id) = rest
  have hsub : ∀ x ∈ rest, x ∈ os.seats := by
    intro x hx; rw [← hr] at hx; exact (List.mem_filter.1 hx).1
  obtain ⟨s0, hs0, hn0⟩ := hrest
  have hs0r : s0 ∈ rest := by
    rw [← hr]; exact List.mem_filter.2 ⟨hs0, by simpa using hn0⟩
  have hS : 1 ≤ (rest.map (·.weight)).sum := Nat.le_trans (hw s0 hs0) (le_sum_of_mem hs0r)
  rw [foldl_sum, Nat.zero_add]
  simp only [lawfulState, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, Bool.or_eq_true,
    show Table.v3.code.perPerson = true from rfl, Bool.not_true, Bool.false_or, foldl_sum,
    Nat.zero_add]
  refine ⟨⟨⟨⟨by omega, fun x hx => hw x (hsub x hx)⟩, Nat.min_le_right _ _⟩, ?_⟩, ?_⟩
  · by_cases hl : rest.length < 2
    · exact .inl hl
    · right
      intro x hx
      have hlen : 2 ≤ os.seats.length := by
        have := List.length_filter_le (fun seat => !ends.contains seat.id) os.seats
        rw [hr] at this; omega
      have h1 := (h2.resolve_left (by omega)) x (hsub x hx)
      have h3 := lt_sum_of_two hx (by omega) (fun y hy => hw y (hsub y hy))
      omega
  · rw [distinct_iff] at hd ⊢
    rw [← hr]
    exact hd.sublist (List.filter_sublist.map _)

theorem lawful_of_meets {os : OwnerState} (h : os.meetsLaws17And18 = true) :
    lawfulState Table.v3.code os = true := by
  simp only [OwnerState.meetsLaws17And18, Bool.and_eq_true] at h
  simp only [lawfulState, Bool.and_eq_true, show Table.v3.code.perPerson = true from rfl,
    Bool.not_true, Bool.false_or]
  exact h

theorem nodup_of_length_le_one {α : Type} : ∀ {l : List α}, l.length ≤ 1 → l.Nodup
  | [], _ => List.nodup_nil
  | [_], _ => by simp
  | _ :: _ :: _, h => by simp at h

theorem oncePerSlot_of_one {a : Act}
    (h : (a.starts.filterMap (fun st => st.slot.map (fun sl => (st.kind, sl)))).length ≤ 1) :
    oncePerSlot a = true := by
  unfold oncePerSlot
  exact decide_eq_true (nodup_of_length_le_one h)

/-- The one owner state of a start, as `statesOf` reads it. -/
theorem statesOf_single {a : Act} {y : Start} (hy : a.starts = [y]) {os : OwnerState}
    (hs : startsState a = some os) :
    y.kind = .ownerState ∧ y.payload = .body (.owners os) ∧ statesOf a = [os] := by
  simp only [startsState, hy, List.findSome?_cons, List.findSome?_nil] at hs
  have hk : y.kind = .ownerState := by
    by_cases hk : y.kind = .ownerState
    · exact hk
    · simp [hk] at hs
  have hp : y.payload = .body (.owners os) := by
    simp only [hk, beq_self_eq_true, ite_true] at hs
    revert hs
    cases y.payload with
    | names _ _ => intro hs; cases hs
    | body b =>
      cases b with
      | owners o => intro hs; cases hs; rfl
      | _ => intro hs; cases hs
  exact ⟨hk, hp, by simp [statesOf, hy, hk, hp]⟩

end Machine.Proofs.Laws.AD

namespace Machine.Proofs.Laws
open Machine Machine.Proofs.Laws.AD

/-- Law 18. -/
theorem anOwnerActIsJudgedByTheStateItLeaves :
    Machine.Laws.anOwnerActIsJudgedByTheStateItLeaves := by
  intro base s a x os os' ho hopen hl hb hmax hst hkinds hends hmeets hown
  have hmade := made_of_ownerState ho
  have hof : openFor Table.v3 s = openOf s := openFor_of_made hmade
  obtain ⟨-, -, -, -, hbs, -⟩ := backed_all hb
  -- what each start is
  have hshape : ∀ st ∈ a.starts, (st.kind = .ownership ∧ st.slot = none) ∨
      (st.kind = .ownerState ∧ st.slot.isSome = true ∧ ∃ o, st.payload = .body (.owners o)) := by
    intro st hst'
    obtain ⟨h1, h2⟩ := startBacked_parts (hbs st hst')
    rcases hkinds st hst' with hk | hk
    · right
      rw [show (Table.v3.entry st.kind).lasts = .untilReplaced by rw [hk]; rfl] at h1
      simp only [Bool.and_eq_true] at h1
      refine ⟨hk, h1.2, ?_⟩
      unfold payloadOk at h2
      rw [hk] at h2
      cases hp : st.payload with
      | names _ _ => rw [hp] at h2; cases h2
      | body b =>
        rw [hp] at h2
        cases b with
        | owners o => exact ⟨o, rfl⟩
        | _ => cases h2
    · left
      rw [show (Table.v3.entry st.kind).lasts = .once by rw [hk]; rfl] at h1
      simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at h1
      exact ⟨hk, h1.2⟩
  have hlev : levelAt Table.v3 s (judgingPoint Table.v3 s a) a ≤ 1 := by
    refine Nat.le_trans (levelAt_le _ _ _ _) (maxOf_le fun n hn => ?_)
    rcases List.mem_append.1 hn with hn | hn
    · obtain ⟨st, hst', rfl⟩ := List.mem_map.1 hn
      rcases hkinds st hst' with hk | hk
      · rw [show (Table.v3.entry st.kind).level = .is 1 by rw [hk]; rfl]; exact Nat.le_refl 1
      · rw [show (Table.v3.entry st.kind).level = .is 1 by rw [hk]; rfl]; exact Nat.le_refl 1
    · obtain ⟨e, he, rfl⟩ := List.mem_map.1 hn
      have := hends e he
      unfold endLevel
      cases hf : find s.started e with
      | none => exact Nat.zero_le _
      | some it =>
        rw [hf] at this
        have hk : it.kind = .ownership := by simpa using this
        show (Table.v3.entry it.kind).endLevel ≤ 1
        rw [show (Table.v3.entry it.kind).endLevel = 1 by rw [hk]; rfl]
        exact Nat.le_refl 1
  refine judge_taken_iff.2 ⟨hl, hb, refuser_none_iff.2 ⟨hmax, fun _ => ?_, fun _ => ?_, ?_, ?_,
    fun hu => ?_, fun hc => ?_, fun h2 => by omega, fun h3 => by omega⟩⟩
  · left
    intro h
    simp [statesOf, h] at hst
  · -- one start into a slot: the owner state
    apply oncePerSlot_of_one
    have e1 : (a.starts.filterMap (fun st => st.slot.map (fun sl => (st.kind, sl)))).length =
        (statesOf a).length := by
      unfold statesOf
      rw [List.length_filterMap_eq_countP, List.length_filterMap_eq_countP]
      refine List.countP_congr fun st hst' => ?_
      rcases hshape st hst' with ⟨hk, hs⟩ | ⟨hk, hs, o, hp⟩
      · simp [hk, hs]
      · simp [hk, hp, hs]
    rw [e1, hst]
    exact Nat.le_refl 1
  · rw [checked_v3, hst]
    simp [lawful_of_meets hmeets]
  · unfold addsOwners
    rw [List.all_eq_true]
    intro st hst'
    by_cases hk : st.kind = .ownership
    · obtain ⟨p, hh, hsi, hkey⟩ := hown st hst' hk
      simp only [hk, bne_self_eq_false, Bool.false_or, hh, Bool.and_eq_true, List.contains_iff_mem,
        Bool.or_eq_true, Bool.not_eq_true', List.any_eq_true, beq_iff_eq]
      refine ⟨hsi, ?_⟩
      rw [checked_v3, hst]
      by_cases hc : inBase Table.v3 s.started = true ∨ os'.signatures = true
      · obtain ⟨k, hk'⟩ := hkey hc
        exact .inr ⟨(p, k), hk', rfl⟩
      · left
        simp only [not_or, Bool.not_eq_true] at hc
        have hb := openFor_base s
        rw [hc.1] at hb
        simp [hb, hc.2]
    · simp [hk]
  · rw [hof] at hu; exact absurd hu (openOf_ne_unmade s)
  · rw [hof] at hc; exact absurd hc hopen

/-- Laws 20, 21. -/
theorem aRemovalBySilenceIsTaken : Machine.Laws.aRemovalBySilenceIsTaken := by
  intro base s a x os ho hmeets hl hb hmax hrem hrest
  have hrem' := hrem
  obtain ⟨hne, hlen, -, hss, -⟩ := hrem'
  obtain ⟨y, hy⟩ := List.length_eq_one_iff.1 hlen
  obtain ⟨hyk, -, hst⟩ := statesOf_single hy hss
  have hl0 : levelAt Table.v3 s (judgingPoint Table.v3 s a) a = 0 := by
    have : restsOnSilence Table.v3 a s.started (judgingPoint Table.v3 s a) = true :=
      restsOnSilence_iff.2 ⟨x, os, ho, hrem⟩
    simp [levelAt, this, show Table.v3.closedTakesSilence = true from rfl]
  refine judge_taken_iff.2 ⟨hl, hb, refuser_none_iff.2 ⟨hmax, fun _ => .inr hne, fun _ => ?_, ?_,
    ?_, fun hu => ?_, fun _ => hl0, fun h2 => by omega, fun h3 => by omega⟩⟩
  · apply oncePerSlot_of_one
    refine Nat.le_trans (List.length_filterMap_le _ _) ?_
    rw [hlen]
    exact Nat.le_refl 1
  · rw [checked_v3, hst]
    simp only [List.all_cons, List.all_nil, Bool.and_true]
    obtain ⟨seat, hseat, hn⟩ := hrest
    exact silence_lawful hmeets ⟨seat, hseat, by simpa using hn⟩
  · simp [addsOwners, hy, hyk]
  · rw [openFor_of_made (made_of_ownerState ho)] at hu
    exact absurd hu (openOf_ne_unmade s)

/-- Laws 19, 20. -/
theorem whatAClosedLaneTakes : Machine.Laws.whatAClosedLaneTakes := by
  intro base s a hwm hcl hj
  obtain ⟨hl, hb, hr⟩ := judge_taken hj
  have hr := refuser_none_iff.1 hr
  have h0 := hr.2.2.2.2.2.2.1 (openFor_of_closed hcl)
  simp only [State.wellMade, Bool.and_eq_true] at hwm
  obtain ⟨⟨⟨⟨hsound, -⟩, -⟩, -⟩, hown⟩ := hwm
  obtain ⟨hd, -, -, -⟩ := sound_parts hsound
  -- the lane's "open"
  obtain ⟨li, hli, hlk⟩ : ∃ it ∈ s.started, it.kind = .lane := by
    unfold openOf at hcl
    cases hf : s.started.find? (fun it => it.kind == .lane) with
    | none => rw [hf] at hcl; cases hcl
    | some it => exact ⟨it, List.mem_of_find?_eq_some hf, by simpa using List.find?_some hf⟩
  have hnb := not_inBase_of_lane hli hlk
  by_cases hrs : restsOnSilence Table.v3 a s.started (judgingPoint Table.v3 s a) = true
  · have hrem := restsOnSilence_iff.1 hrs
    refine ⟨fun st _ => .inr (.inr (.inr hrem)), fun e he it hf => ⟨?_, fun _ => hrem⟩⟩
    obtain ⟨x, os, ho, hrm⟩ := hrem
    obtain ⟨seat, hseat, hsid, -⟩ := hrm.2.2.1 e he
    unfold State.ownersAsSaid at hown
    rw [ho] at hown
    simp only [Bool.and_eq_true, List.all_eq_true, List.any_eq_true, List.mem_filter, beq_iff_eq]
      at hown
    obtain ⟨o, ⟨ho', hok⟩, hid, -⟩ := hown.2 seat hseat
    have hfo := find_of_mem hd ho'
    rw [hid, hsid, hf] at hfo
    cases hfo
    rw [hok.1]
    decide
  · have hlev : a.level Table.v3 s.started = 0 := by
      unfold levelAt at h0
      simp only [show Table.v3.closedTakesSilence = true from rfl, Bool.true_and,
        Bool.eq_false_iff.2 hrs] at h0
      simpa using h0
    have hbs := (backed_parts hb).2.1
    refine ⟨fun st hst => ?_, fun e he it hf => ?_⟩
    · by_cases h1 : st.kind = .voice
      · exact .inl h1
      by_cases h2 : st.kind = .challenge
      · exact .inr (.inl h2)
      by_cases h3 : st.kind = .here
      · exact .inr (.inr (.inl h3))
      by_cases h4 : st.kind = .vault
      · exfalso
        rcases startedBy_ok (hbs st hst) with h | h
        · rw [h4] at h; cases h
        · rw [hnb] at h; cases h
      · exfalso
        obtain ⟨hn, hlv⟩ := level_of_kind st.kind h1 h2 h3 h4
        have := start_level (started := s.started) hst hlv
        omega
    · have hle := end_level (t := Table.v3) (started := s.started) he
      rw [hlev] at hle
      unfold endLevel at hle
      rw [hf] at hle
      simp only at hle
      refine ⟨fun hk => ?_, fun hk => ?_⟩
      · rw [show (Table.v3.entry it.kind).endLevel = 1 by rw [hk]; rfl] at hle; omega
      · rw [show (Table.v3.entry it.kind).endLevel = 1 by rw [hk]; rfl] at hle; omega

/-- Laws 19, 21. -/
theorem anIAmHereIsTakenWhileSheOwns : Machine.Laws.anIAmHereIsTakenWhileSheOwns := by
  intro base s p o a i hu hfo hko hho hso hi hsend hplace hcause hstarts hends hstands hway hsig
  have eh : Table.v3.entry .here =
      { startedBy := .herself, sits := .fixed, level := .is 0, lasts := .mark } := rfl
  have hc : (s.started.map (·.id)).contains i = false := by
    rw [Bool.eq_false_iff]
    intro h
    simp only [List.contains_iff_mem, List.mem_map] at h
    obtain ⟨it, hit, he⟩ := h
    exact hi it hit he
  have hl : liveWith Table.v3.staleInLive a s.started s.ended = true := by
    simp only [liveWith, hstarts, hends, hstands]
    simp [hso, distinct, namesOk]
    exact hi
  have hstood : stood a s.started = [o] := by
    simp [stood, hstands, hfo, hho, hsend]
  have hms : mustSign Table.v3 a s.started = signaturesOn Table.v3 s := by
    simp [mustSign, signaturesOn, inBase, hu, hplace, hsend, show Table.v3.signFixed = true from rfl]
  have hb : Backed a s.started s.ended (judgingPoint Table.v3 s a) (signInsFor Table.v3 base s a)
      Table.v3 = true := by
    simp only [Backed, Bool.and_eq_true]
    refine ⟨⟨⟨⟨⟨⟨?_, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩
    · simp [placed, hstarts, hends, eh, hplace, Sits.admits]
    · simp only [Bool.or_eq_true, List.contains_iff_mem]
      exact .inr hway
    · rw [hms]
      cases hso' : signaturesOn Table.v3 s
      · rfl
      · obtain ⟨k, hk, hkm⟩ := hsig hso'
        simp only [Bool.not_true, Bool.false_or, signed, hsend, hk, List.contains_iff_mem]
        exact hkm
    · simp [caused, hcause, hsend, Party.isReaction]
    · simp [hstands, hfo, hko, hho, hsend]
    · simp only [hstarts, List.all_cons, List.all_nil, Bool.and_true]
      simp [startBacked, eh, payloadOk, ownsNow, hstood, hko, hsend]
    · simp [hends]
  have hl0 : levelAt Table.v3 s (judgingPoint Table.v3 s a) a = 0 := by
    refine levelAt_zero ?_
    simp [Act.level, hstarts, hends, eh, maxOf]
  refine judge_taken_iff.2 ⟨hl, hb, refuser_none_iff.2 ⟨?_, fun _ => .inl (by simp [hstarts]),
    fun _ => oncePerSlot_of_one (by simp [hstarts]), ?_, ?_, fun hu' => ?_, fun _ => hl0,
    fun h2 => by omega, fun h3 => by omega⟩⟩
  · rw [hstarts, hends, hstands]; simp only [List.length_cons, List.length_nil]; decide
  · rw [checked_v3]; simp [statesOf, hstarts]
  · simp [addsOwners, hstarts]
  · rw [openFor_of_made hu] at hu'; exact absurd hu' (openOf_ne_unmade s)

/-- Law 55. -/
theorem aPersonWhoHasSignedInMakesALane : Machine.Laws.aPersonWhoHasSignedInMakesALane := by
  intro base a p i j k timer hsend hplace hcause hstarts hends hstands hij hik hjk hway hsi hmk
  have el : Table.v3.entry .lane =
      { startedBy := .making, sits := .fixed, level := .is 1, endedBy := [.winning],
        endLevel := 1 } := rfl
  have eo : Table.v3.entry .ownership =
      { startedBy := .ownerAct, sits := .fixed, level := .is 1, endedBy := [.ownerAct],
        endLevel := 1 } := rfl
  have es : Table.v3.entry .ownerState =
      { startedBy := .winning, sits := .fixed, level := .is 1, lasts := .untilReplaced,
        naming := .must } := rfl
  have hstates : statesOf a = [⟨[⟨j, p, 1⟩], 1, timer, false⟩] := by
    simp [statesOf, hstarts]
  have hss : startsState a = some ⟨[⟨j, p, 1⟩], 1, timer, false⟩ := by
    simp [startsState, hstarts]
  have hmakes : makes Table.v3 a [] = true := by
    simp [makes, hstarts, unmade, show Table.v3.lanesAreMade = true from rfl]
  have hl : liveWith Table.v3.staleInLive a [] [] = true := by
    simp [liveWith, hstarts, hends, hstands, distinct, namesOk, hij, hik, hjk]
  have hb : Backed a [] [] (judgingPoint Table.v3 {} a) (signInsFor Table.v3 base {} a)
      Table.v3 = true := by
    simp only [Backed, Bool.and_eq_true]
    refine ⟨⟨⟨⟨⟨⟨?_, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩
    · simp [placed, hstarts, hends, el, eo, es, hplace, Sits.admits]
    · simp only [Bool.or_eq_true, List.contains_iff_mem]
      exact .inr hway
    · simp [mustSign, hstates, unmade]
    · simp [caused, hcause, hsend, Party.isReaction]
    · simp [hstands]
    · rw [hstarts]
      simp only [List.all_cons, List.all_nil, Bool.and_true, Bool.and_eq_true]
      refine ⟨?_, ?_, ?_⟩
      · simp only [startBacked, el]
        simp [payloadOk, hmakes, hstates, hstarts]
      · simp only [startBacked, eo]
        simp [payloadOk, hss]
      · simp only [startBacked, es]
        simp [payloadOk, hmakes, seatsAccount, hstarts, distinct, tBacked, ownerState]
    · simp [hends]
  have hlev : levelAt Table.v3 {} (judgingPoint Table.v3 {} a) a ≤ 1 := by
    refine Nat.le_trans (levelAt_le _ _ _ _) ?_
    simp [Act.level, hstarts, hends, el, eo, es, maxOf]
  have hopen : openFor Table.v3 {} = .unmade := rfl
  refine judge_taken_iff.2 ⟨hl, hb, refuser_none_iff.2 ⟨?_, fun _ => .inl (by simp [hstarts]),
    fun _ => ?_, ?_, ?_, fun _ _ => ?_, fun hc => ?_, fun h2 => by omega, fun h3 => by omega⟩⟩
  · rw [hstarts, hends, hstands]; simp only [List.length_cons, List.length_nil]; decide
  · unfold oncePerSlot
    simp [hstarts]
  · rw [checked_v3, hstates]
    simp [lawfulState, distinct]
  · simp only [addsOwners, hstarts, hopen, checked_v3, hstates]
    simp only [List.all_cons, List.all_nil, Bool.and_true]
    simp
    exact hsi
  · simp only [mayMake, hstates]
    simp only [List.all_cons, List.all_nil, Bool.and_true, Bool.and_eq_true, Bool.or_eq_true,
      beq_iff_eq, List.contains_iff_mem, Bool.not_eq_true']
    refine ⟨⟨.inl hsend, hsi⟩, ?_⟩
    cases hr : (policyFor base {} a).lanesByRight
    · exact .inl hr
    · exact .inr (hmk hr)
  · rw [hopen] at hc; cases hc

end Machine.Proofs.Laws
