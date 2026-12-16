import Machine.Contract
import Machine.Laws.D_Owners
import Machine.Proofs.Ed3.Reached_Proofs

/-!
# D_Owners, part 3 (laws 21, 23, 55): the proofs (run 4, stage 3, step 4, tier 1)

Of the frozen core `af839ec6`, through `Machine.Contract` where it carries a
step (`judge_taken_backed`, `judge_taken_live`, `Backed_starts`,
`startBacked_starterOk`, `starterOk_making`, `Line.step_state`,
`reached_of_step`). Every statement is of `Table.v5`.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.D_Owners_Part3

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed3.Reached

/-! ## The act as the gate reads it -/

theorem madeStarts_mem (x : ActId) (st : Start) :
    ∀ (n : Nat) (l : List Start), st ∈ l → ∃ i, { st with id := i } ∈ madeStarts x n l := by
  intro n l
  induction l generalizing n with
  | nil => intro h; cases h
  | cons s rest ih =>
    intro h
    rcases List.mem_cons.mp h with rfl | h
    · exact ⟨_, List.mem_cons_self ..⟩
    · obtain ⟨i, hi⟩ := ih (n + 1) h
      exact ⟨i, List.mem_cons_of_mem _ hi⟩

theorem madeStarts_filter_length (p : Start → Bool) (hf : ∀ st (i : Id), p { st with id := i } = p st)
    (x : ActId) (n : Nat) (l : List Start) :
    ((madeStarts x n l).filter p).length = (l.filter p).length := by
  induction l generalizing n with
  | nil => rfl
  | cons st rest ih =>
    simp only [madeStarts, List.filter_cons, hf]
    split
    · simp only [List.length_cons, ih]
    · exact ih _

theorem idsOf_starts_v5 (a : Act) : (Table.v5.idsOf a).starts = madeStarts a.id 0 a.starts := rfl

/-! ## Two invariants of a reached state -/

/-- Every id a state has ended it has started. -/
def EndedStarted (s : State) : Prop :=
  ∀ e ∈ s.ended, (s.started.map (·.id)).contains e = true

theorem endedStarted_step (b : BaseRecord) (l : Line) (a : Act) (h : EndedStarted l.state) :
    EndedStarted (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro e he'
    rw [take_ended, List.mem_append] at he'
    rw [take_started]
    simp only [List.map_append, List.contains_iff_mem, List.mem_append]
    rcases he' with he' | he'
    · left
      have := h e he'
      simpa [List.contains_iff_mem] using this
    · left
      have hl := liveWith_ends_live (judge_taken_live hj) e (by rw [idsOf_ends]; exact he')
      simpa [List.contains_iff_mem] using hl.1

theorem endedStarted_reached : ∀ s, Reached Table.v5 s → EndedStarted s :=
  reached_of_step
    (fun d _ e he => by simp [Deploy.state, State.base3] at he)
    (fun e he => by cases he)
    (fun b l a h => endedStarted_step b l a h)

theorem reached_of_nextActAt {b : BaseRecord} {l : Line} {a : Act}
    (h : nextActAt Table.v5 b l a) : Reached Table.v5 l.state := by
  rcases h with ⟨h, -⟩ | ⟨h, -⟩
  · exact ⟨b, l, Or.inl h, rfl⟩
  · exact ⟨b, l, Or.inr h, rfl⟩

/-! ## Law 55: a lane is made once -/

theorem aLaneIsMadeOnce : Machine.Laws.aLaneIsMadeOnce := by
  intro b l a hn hj ⟨st, hst, hk⟩
  have hB := judge_taken_backed hj
  have hL := judge_taken_live hj
  have hE := endedStarted_reached _ (reached_of_nextActAt hn)
  obtain ⟨i, hi⟩ := madeStarts_mem a.id st 0 a.starts hst
  have hi' : { st with id := i } ∈ (Table.v5.idsOf a).starts := by
    rw [idsOf_starts_v5]; exact hi
  have hs := startBacked_starterOk (Backed_starts hB _ hi')
  have hc : codeStarter Table.v5 Kind.lane (Table.v5.entry Kind.lane).startedBy = .making := rfl
  have hk' : ({ st with id := i } : Start).kind = .lane := hk
  have hc2 : codeStarter Table.v5 ({ st with id := i } : Start).kind
      (Table.v5.entry ({ st with id := i } : Start).kind).startedBy = .making := by
    rw [hk']; exact hc
  rw [starterOk_making hc2] at hs
  simp only [Bool.and_eq_true, beq_iff_eq] at hs
  obtain ⟨⟨hmk, hlen⟩, -⟩ := hs
  have hu : unmade l.state.started = true := by
    simp only [makes, Bool.and_eq_true] at hmk; exact hmk.1.2
  have hlen' : (a.starts.filter (fun st => st.kind == .lane)).length = 1 := by
    have h := madeStarts_filter_length (fun st => st.kind == .lane) (fun _ _ => rfl) a.id 0 a.starts
    rw [← h]; exact hlen
  refine ⟨hu, hlen', ?_⟩
  rw [step_of_taken hj]
  unfold openOf
  have hnone : l.state.started.find? (fun it => it.kind == .lane) = none := by
    rw [List.find?_eq_none]
    intro it hit hk2
    simp only [unmade, Bool.not_eq_true', List.any_eq_false, Bool.or_eq_true, beq_iff_eq,
      not_or] at hu
    exact (hu it hit).1 (by simpa using hk2)
  rw [take_started, List.find?_append, hnone, Option.none_or]
  split
  · rename_i hf
    exfalso
    rw [List.find?_eq_none] at hf
    exact hf _ (List.mem_map.2 ⟨{ st with id := i }, hi', rfl⟩) (by simp [hk])
  · rename_i it hf
    obtain ⟨x, hx, rfl⟩ := List.mem_map.1 (List.mem_of_find?_eq_some hf)
    have hfresh := liveWith_starts_new hL x hx
    have h1 : x.id ∉ l.state.ended := fun h => by
      have := hE _ h
      rw [hfresh] at this; cases this
    have h2 : x.id ∉ a.ends := fun h => by
      have := (liveWith_ends_live hL x.id (by rw [idsOf_ends]; exact h)).1
      rw [hfresh] at this; cases this
    have h3 : x.id ∉ (Table.v5.idsOf a).ends := by rw [idsOf_ends]; exact h2
    rw [take_ended]
    simp [h1, h3, List.contains_iff_mem]

/-! ## Law 21: only an owner challenges another -/

theorem challenge_payload {a : Act} {started : List Item} {ended : List Id} {si : SignIns}
    {st : Start} (hk : st.kind = .challenge)
    (h : payloadOk Table.v5 a started ended si st = true) :
    ∃ p, st.payload = .body (.person p) ∧ a.sender.who ≠ .person p ∧
      ((ownerState started).any (fun x => x.2.seats.any (fun s => s.person == p))) = true := by
  unfold payloadOk at h
  rcases st with ⟨id, kind, holder, payload, slot, src, hangs, replaces⟩
  simp only at hk
  subst hk
  rcases payload with ⟨b⟩ | ⟨c, u⟩
  · cases b <;> simp at h
    rename_i p
    simp only [Table.v5, Table.v3, Bool.and_eq_true, bne_iff_ne, ne_eq, Bool.or_eq_true,
      Bool.not_eq_true'] at h
    exact ⟨p, rfl, h.1.1, h.1.2⟩
  · simp at h

theorem onlyAnOwnerChallengesAnother : Machine.Laws.onlyAnOwnerChallengesAnother := by
  intro b l a hn hj st hst hk
  have hB := judge_taken_backed hj
  have hL := judge_taken_live hj
  obtain ⟨i, hi⟩ := madeStarts_mem a.id st 0 a.starts hst
  have hi' : { st with id := i } ∈ (Table.v5.idsOf a).starts := by
    rw [idsOf_starts_v5]; exact hi
  have hsb := Backed_starts hB _ hi'
  have hk' : ({ st with id := i } : Start).kind = .challenge := hk
  obtain ⟨p, hp, hne, hos⟩ := challenge_payload hk' (startBacked_payloadOk hsb)
  have hso := startBacked_starterOk hsb
  have hc : codeStarter Table.v5 ({ st with id := i } : Start).kind
      (Table.v5.entry ({ st with id := i } : Start).kind).startedBy = .oneOwner := by
    rw [hk']; rfl
  rw [starterOk_oneOwner hc] at hso
  simp only [ownsNow, List.any_eq_true, stood, List.mem_filter, List.mem_filterMap,
    beq_iff_eq] at hso
  obtain ⟨o, ⟨⟨j, hj1, hj2⟩, hjh⟩, hok⟩ := hso
  have hoj : o ∈ l.state.started := by
    unfold find at hj2
    exact List.mem_of_find?_eq_some hj2
  have hoid : o.id = j := by
    unfold find at hj2
    have := List.find?_some hj2
    simpa using this
  have hst' := (liveWith_iff.mp hL).2.2.2.1 j (by rw [idsOf_standsOn]; exact hj1)
  refine ⟨⟨o, hoj, by simpa using hok, by simpa [idsOf_sender] using hjh,
    by rw [hoid]; rw [idsOf_standsOn] at *; exact hj1, ?_⟩, ?_⟩
  · rcases hst' with h | h
    · simp [hj2] at h
    · simp only [Bool.and_eq_true] at h
      rw [hoid]; exact h.1.1
  · refine ⟨p, hp, ?_, ?_⟩
    · simpa [idsOf_sender] using hne
    · simp only [Option.any_eq_true] at hos
      obtain ⟨x, hx, hxs⟩ := hos
      simp only [List.any_eq_true, beq_iff_eq] at hxs
      obtain ⟨seat, hseat, hseatp⟩ := hxs
      exact ⟨x.1, x.2, hx, seat, hseat, hseatp⟩

/-! ## The owner states a reached line holds have seats with distinct ids -/

theorem distinct_nodup : ∀ l : List Id, distinct l = true → l.Nodup
  | [], _ => List.nodup_nil
  | x :: xs, h => by
    simp only [distinct, Bool.and_eq_true, Bool.not_eq_true'] at h
    rw [List.nodup_cons]
    refine ⟨fun hm => ?_, distinct_nodup xs h.2⟩
    have := List.contains_iff_mem.mpr hm
    rw [h.1] at this; cases this

theorem nodup_distinct : ∀ l : List Id, l.Nodup → distinct l = true
  | [], _ => rfl
  | x :: xs, h => by
    rw [List.nodup_cons] at h
    have h1 : xs.contains x = false := by
      cases hc : xs.contains x
      · rfl
      · exact absurd (List.contains_iff_mem.mp hc) h.1
    simp [distinct, h1, nodup_distinct xs h.2, h.1]

theorem deploy_distinct {d : Deploy} (hd : d.ok = true) : distinct (d.seats.map (·.id)) = true := by
  have hw := Deploy.ok_wellMade hd
  simp only [State.wellMade, Bool.and_eq_true] at hw
  have hsd := hw.1.1.1.1.1
  simp only [State.sound, Bool.and_eq_true] at hsd
  have hnd := distinct_nodup _ hsd.1.1.1
  have e : d.state.started.map (·.id) = d.seats.map (·.id) ++
      ([d.stateId] ++ d.ways.map (·.1) ++ d.keys.map (·.1) ++ d.persons.map (·.1)) := by
    simp [Deploy.state, State.base3, List.map_append, Item.ownership, Function.comp_def,
      List.append_assoc]
  rw [e] at hnd
  exact nodup_distinct _ (List.nodup_append.mp hnd).1

/-- Every owner state in a state has seats with distinct ids. -/
def DistinctSeats (s : State) : Prop :=
  ∀ it ∈ s.started, it.kind = .ownerState → ∀ os, it.payload = .body (.owners os) →
    distinct (os.seats.map (·.id)) = true

theorem ownerState_distinct_of_payloadOk {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} {os : OwnerState} (hk : st.kind = .ownerState)
    (hp : st.payload = .body (.owners os))
    (h : payloadOk Table.v5 a started ended si st = true) :
    distinct (os.seats.map (·.id)) = true := by
  rcases st with ⟨id, kind, holder, payload, slot, src, hangs, replaces⟩
  simp only at hk hp
  subst hk hp
  simp only [payloadOk, seatsAccount, Bool.and_eq_true] at h
  exact h.1.2

theorem distinctSeats_step (b : BaseRecord) (l : Line) (a : Act) (h : DistinctSeats l.state) :
    DistinctSeats (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk os hp
    rcases mem_take_started hit with hit | ⟨st, hst, hts, -, -, -⟩
    · exact h it hit hk os hp
    · have hsb := Backed_starts (judge_taken_backed hj) st hst
      subst hts
      exact ownerState_distinct_of_payloadOk hk hp (startBacked_payloadOk hsb)

theorem distinctSeats_reached : ∀ s, Reached Table.v5 s → DistinctSeats s :=
  reached_of_step
    (fun d hd it hit hk os hp => by
      simp only [Deploy.state, State.base3, List.mem_append, List.mem_map, List.mem_singleton,
        or_assoc] at hit
      rcases hit with ⟨_, -, rfl⟩ | rfl | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩
      · simp [Item.ownership] at hk
      · cases hp; exact deploy_distinct hd
      · simp at hk
      · simp at hk
      · simp at hk)
    (fun it hit => by cases hit)
    (fun b l a h => distinctSeats_step b l a h)

theorem seats_inj : ∀ (l : List Seat), (l.map (·.id)).Nodup →
    ∀ x ∈ l, ∀ y ∈ l, x.id = y.id → x = y
  | [], _, x, hx, _, _, _ => by cases hx
  | z :: zs, h, x, hx, y, hy, he => by
    rw [List.map_cons, List.nodup_cons] at h
    rcases List.mem_cons.1 hx with rfl | hx2
    · rcases List.mem_cons.1 hy with rfl | hy2
      · rfl
      · exact (h.1 (List.mem_map.2 ⟨y, hy2, he.symm⟩)).elim
    · rcases List.mem_cons.1 hy with rfl | hy2
      · exact (h.1 (List.mem_map.2 ⟨x, hx2, he⟩)).elim
      · exact seats_inj zs h.2 x hx2 y hy2 he

/-! ## The voters `tBacked` counts are among those `votersOf` names -/

theorem voters_sub {started : List Item} {x : Id} {os : OwnerState} (a a' : Act)
    (ho : ownerState started = some (x, os)) (hd : distinct (os.seats.map (·.id)) = true)
    (hs : a'.standsOn = a.standsOn) :
    ∀ p, p ∈ os.personsOf
        (((a'.standsOn.filterMap (find started)).filter (fun it => it.kind == .voice)).filterMap
          (·.src)) → p ∈ votersOf a started := by
  intro p hp
  have hn : (os.seats.map (·.id)).Nodup := distinct_nodup _ hd
  unfold OwnerState.personsOf at hp
  obtain ⟨seat, hseat, rfl⟩ := List.mem_map.1 hp
  rw [List.mem_filter] at hseat
  obtain ⟨hseat, hc⟩ := hseat
  obtain ⟨v, hv, hvs⟩ := List.mem_filterMap.1 (List.contains_iff_mem.mp hc)
  unfold votersOf
  rw [ho]
  simp only [Option.map, Option.getD]
  rw [← hs]
  refine List.mem_filterMap.2 ⟨v, hv, ?_⟩
  rw [hvs]
  cases hf : os.seats.find? (fun s => s.id == seat.id) with
  | none =>
    exfalso
    rw [List.find?_eq_none] at hf
    exact hf seat hseat (by simp)
  | some s' =>
    have h1 := List.find?_some hf
    have h2 := List.mem_of_find?_eq_some hf
    have : s' = seat := seats_inj _ hn s' h2 seat hseat (by simpa using h1)
    subst this
    simp only [Option.bind_some]
    rw [hf]

theorem weightOf_mono (ws : List (Nat × Nat)) {S T : List Nat} (h : ∀ p, p ∈ S → p ∈ T) :
    weightOf ws S ≤ weightOf ws T := by
  have key : ∀ (l : List (Nat × Nat)) (n m : Nat), n ≤ m →
      (l.filter (fun w => S.contains w.1)).foldl (fun n w => n + w.2) n ≤
        (l.filter (fun w => T.contains w.1)).foldl (fun n w => n + w.2) m := by
    intro l
    induction l with
    | nil => intro n m hnm; simpa using hnm
    | cons w rest ih =>
      intro n m hnm
      have hST : S.contains w.1 = true → T.contains w.1 = true := fun hh =>
        List.contains_iff_mem.mpr (h _ (List.contains_iff_mem.mp hh))
      by_cases h1 : S.contains w.1 = true
      · have h2 := hST h1
        simp only [List.filter_cons, h1, h2, if_true, List.foldl_cons]
        exact ih _ _ (by omega)
      · by_cases h2 : T.contains w.1 = true
        · simp only [List.filter_cons, h1, h2, if_true, List.foldl_cons, if_false]
          exact ih _ _ (by omega)
        · simp only [List.filter_cons, h1, h2, if_false]
          exact ih _ _ hnm
  exact key ws 0 0 (Nat.le_refl _)

theorem wins_mono (os : OwnerState) {S T : List Nat} (h : ∀ p, p ∈ S → p ∈ T)
    (hw : os.family.wins S = true) : os.family.wins T = true := by
  simp only [OwnerState.family, Family.weighted, decide_eq_true_eq] at hw ⊢
  exact Nat.le_trans hw (weightOf_mono _ h)

theorem silence_wins_mono (os : OwnerState) (out : List Nat) {S T : List Nat}
    (h : ∀ p, p ∈ S → p ∈ T) (hw : (os.family.silence out).wins S = true) :
    (os.family.silence out).wins T = true := by
  simp only [Family.silence, Bool.or_eq_true] at hw ⊢
  rcases hw with hw | hw
  · left
    exact wins_mono os (S := S.filter _) (fun p hp => by
      rw [List.mem_filter] at hp ⊢; exact ⟨h _ hp.1, hp.2⟩) hw
  · right
    simp only [List.all_eq_true, List.contains_iff_mem] at hw ⊢
    exact fun r hr => h _ (hw r hr)

/-! ## Law 21: a removal by silence, and the timer -/

theorem madeStarts_length (x : ActId) (n : Nat) (l : List Start) :
    (madeStarts x n l).length = l.length := by
  induction l generalizing n with
  | nil => rfl
  | cons st rest ih => simp only [madeStarts, List.length_cons, ih]

theorem madeStarts_findSome {α : Type} (f : Start → Option α)
    (hf : ∀ st (i : Id), f { st with id := i } = f st)
    (x : ActId) (n : Nat) (l : List Start) : (madeStarts x n l).findSome? f = l.findSome? f := by
  induction l generalizing n with
  | nil => rfl
  | cons st rest ih => simp only [madeStarts, List.findSome?_cons, hf, ih]

theorem startsState_idsOf (a : Act) : startsState (Table.v5.idsOf a) = startsState a := by
  unfold startsState
  rw [idsOf_starts_v5]
  exact madeStarts_findSome _ (fun _ _ => rfl) _ _ _

theorem answers_v5 (p : Nat) (it : Item) (stops : List FixedAct) :
    answers Table.v5 p it stops = answers Table.v3 p it stops := by
  simp only [answers]
  rfl

theorem openChallengesBy_v5 (p : Nat) (stops : List FixedAct) :
    ∀ l : List Item, openChallengesBy Table.v5 p stops l = openChallengesBy Table.v3 p stops l
  | [] => rfl
  | it :: rest => by
    simp only [openChallengesBy, openChallengesBy_v5 p stops rest, answers_v5]

theorem timedOut_v5 : timedOut Table.v5 = timedOut Table.v3 := by
  funext s se ti no p
  simp only [timedOut, openChallengesBy_v5]
  rfl

theorem not_unmade_of {started : List Item} {x : Id} {os : OwnerState}
    (h : ownerState started = some (x, os)) : unmade started = false := by
  unfold ownerState at h
  split at h
  · rename_i it hit
    have := List.mem_of_getLast? hit
    simp only [List.mem_filter, beq_iff_eq] at this
    simp only [unmade, Bool.not_eq_false', List.any_eq_true, Bool.or_eq_true, beq_iff_eq]
    exact ⟨it, this.1, .inr this.2⟩
  · cases h

theorem distinct_of_ownerState {s : State} (hD : DistinctSeats s) {x : Id} {os : OwnerState}
    (ho : ownerState s.started = some (x, os)) : distinct (os.seats.map (·.id)) = true := by
  unfold ownerState at ho
  split at ho
  · rename_i it hit
    have hm := List.mem_of_getLast? hit
    simp only [List.mem_filter, beq_iff_eq] at hm
    split at ho
    · rename_i os' hpl
      have h1 := Option.some.inj ho
      obtain ⟨-, rfl⟩ := Prod.mk.inj h1
      exact hD it hm.1 hm.2 _ hpl
    · cases ho
  · cases ho

theorem kind_of_statesOf {a : Act} {os : OwnerState} (h : os ∈ statesOf a) :
    ∃ st ∈ a.starts, st.kind = .ownerState ∧ st.payload = .body (.owners os) := by
  obtain ⟨st, hst, hp⟩ := List.mem_filterMap.1 h
  refine ⟨st, hst, ?_⟩
  by_cases hk : st.kind = .ownerState
  · simp only [hk, beq_self_eq_true, ite_true] at hp
    refine ⟨hk, ?_⟩
    split at hp
    · rename_i os'' hpl; cases hp; exact hpl
    · cases hp
  · simp [hk] at hp

/-- An owner-state start of a taken act at a line that has an owner state: the act is a T-act. -/
theorem tBacked_of_ownerState {b : BaseRecord} {s : State} {a : Act} {x : Id} {os : OwnerState}
    (hj : judge Table.v5 b s a = .taken) (ho : ownerState s.started = some (x, os))
    {st : Start} (hst : st ∈ a.starts) (hk : st.kind = .ownerState) :
    tBacked Table.v5 (Table.v5.idsOf a) s.started s.sent (nowOf Table.v5 s a) = true := by
  obtain ⟨i, hi⟩ := madeStarts_mem a.id st 0 a.starts hst
  have hi' : { st with id := i } ∈ (Table.v5.idsOf a).starts := by
    rw [idsOf_starts_v5]; exact hi
  have hso := startBacked_starterOk (Backed_starts (judge_taken_backed hj) _ hi')
  have hk' : ({ st with id := i } : Start).kind = .ownerState := hk
  have hc : codeStarter Table.v5 ({ st with id := i } : Start).kind
      (Table.v5.entry ({ st with id := i } : Start).kind).startedBy = .winning := by
    rw [hk']; rfl
  rw [starterOk_winning hc] at hso
  have hm : makes Table.v5 (Table.v5.idsOf a) s.started = false := by
    simp [makes, not_unmade_of ho]
  simp only [hm, Bool.false_and, Bool.or_false] at hso
  exact hso

/-- Laws 17, 21. -/
theorem noSetOfOwnersGainsByAShorterTimer : Machine.Laws.noSetOfOwnersGainsByAShorterTimer := by
  intro b l a x os os' hn hj ho hos' ht
  have hD := distinct_of_ownerState (distinctSeats_reached _ (reached_of_nextActAt hn)) ho
  obtain ⟨st, hst, hk, hpl⟩ := kind_of_statesOf hos'
  have htb := tBacked_of_ownerState hj ho hst hk
  unfold tBacked at htb
  rw [ho] at htb
  simp only [Bool.and_eq_true, Bool.or_eq_true] at htb
  rcases htb.2 with hw | hs
  · exact wins_mono os (voters_sub a (Table.v5.idsOf a) ho hD (idsOf_standsOn _ _)) hw
  · exfalso
    unfold bySilence at hs
    split at hs
    · cases hs
    · rename_i os'' hss
      simp only [Bool.and_eq_true, beq_iff_eq] at hs
      obtain ⟨⟨⟨⟨-, hlen⟩, -⟩, heq⟩, -⟩ := hs
      obtain ⟨i, hi⟩ := madeStarts_mem a.id st 0 a.starts hst
      have hi' : { st with id := i } ∈ (Table.v5.idsOf a).starts := by
        rw [idsOf_starts_v5]; exact hi
      obtain ⟨y, hy⟩ := List.length_eq_one_iff.1 hlen
      rw [hy, List.mem_singleton] at hi'
      have : startsState (Table.v5.idsOf a) = some os' := by
        simp [startsState, hy, ← hi', hk, hpl]
      rw [this] at hss
      cases hss
      exact ht (by rw [heq])

theorem ownerState_of_startsState {a : Act} {os : OwnerState} (h : startsState a = some os) :
    ∃ x ∈ a.starts, x.kind = .ownerState := by
  unfold startsState at h
  obtain ⟨x, hx, hxs⟩ := List.exists_of_findSome?_eq_some h
  refine ⟨x, hx, ?_⟩
  by_cases hk : (x.kind == .ownerState) = true
  · simpa using hk
  · simp [hk] at hxs

/-- Law 21. -/
theorem aRemovalWithoutTheVoicesRestsOnSilence :
    Machine.Laws.aRemovalWithoutTheVoicesRestsOnSilence := by
  intro b l a x os hn hj ho hs hw
  have hD := distinct_of_ownerState (distinctSeats_reached _ (reached_of_nextActAt hn)) ho
  obtain ⟨os0, hos0⟩ := Option.isSome_iff_exists.mp hs
  obtain ⟨y, hy, hyk⟩ := ownerState_of_startsState hos0
  have htb := tBacked_of_ownerState hj ho hy hyk
  unfold tBacked at htb
  rw [ho] at htb
  simp only [Bool.and_eq_true, Bool.or_eq_true] at htb
  rcases htb.2 with hw' | hsil
  · exfalso
    have := wins_mono os (voters_sub a (Table.v5.idsOf a) ho hD (idsOf_standsOn _ _)) hw'
    rw [hw] at this; cases this
  · unfold bySilence at hsil
    split at hsil
    · cases hsil
    · rename_i os'' hss
      simp only [Bool.and_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff, beq_iff_eq,
        List.all_eq_true, List.any_eq_true] at hsil
      obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := hsil
      have hnow : nowOf Table.v5 l.state a = judgingPoint Table.v5 l.state a :=
        judgingPoint_idsOf _ _ _
      refine ⟨?_, ?_, ?_, ?_, ?_⟩
      · rw [idsOf_ends] at h1; exact h1
      · rw [idsOf_starts_v5, madeStarts_length] at h2; exact h2
      · intro o ho'
        rw [idsOf_ends] at h3
        obtain ⟨seat, hseat, hseat2⟩ := h3 o ho'
        refine ⟨seat, hseat, hseat2.1, ?_⟩
        rw [← hnow, ← timedOut_v5]
        exact hseat2.2
      · rw [← startsState_idsOf, hss, h4, idsOf_ends]
      · rw [idsOf_ends] at h5
        exact silence_wins_mono os _ (voters_sub a (Table.v5.idsOf a) ho hD (idsOf_standsOn _ _)) h5

end Machine.Proofs.Ed3.D_Owners_Part3
