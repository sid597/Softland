import Machine.Contract
import Machine.Laws.D_Owners
import Machine.Proofs.Ed4.Reached_Proofs
import Machine.Proofs.Ed4.J_Limits_Proofs2

/-!
# D_Owners, part 3 (laws 21, 23, 55): the proofs (run 5, stage 3, step 4, tier 1)

Of the frozen core `28c5f962`, through `Machine.Contract` where it carries a
step (`judge_taken_backed`, `judge_taken_live`, `judge_taken_iff`,
`Backed_iff`, `Backed_starts`, `startBacked_starterOk`, `starterOk_making`,
`Line.step_state`, `reached_of_step`). Every statement is of `Table.v5`.
Copied from run 4's `Ed3/D_Owners_Part3_Proofs.lean` and `Ed3/D_Owners_Stuck.lean`
and mended for edition 4 (the line a state says it is, `unmade`/`isBase` with a
line, the deploy's outcome, `atDeploy`, what an act uses).

Proved: `aLaneIsMadeOnce`, `onlyAnOwnerChallengesAnother`,
`noSetOfOwnersGainsByAShorterTimer`, `aRemovalWithoutTheVoicesRestsOnSilence`
(namespace `D_Owners_Part3`); `anOwnerMayChallengeAnother_holds`,
`aPersonWhoHasSignedInMakesALane_holds`, `anIAmHereIsTakenWhileSheOwns_holds`
(namespace `DStuck`). Imports J's tier 2 for `usedBy_not_row` and
`everyEndedIdIsOfAStartedItemNotARow_v5`.

Not here (see `R5/sections/D_Owners_Part3-prove1.md`): `herAnswerStopsHerClock`,
`aSecondChallengeChangesNothing` (the clock, `timedOut`, is read through
`stoppedBySent` now), `whoMayMakeALaneIsThePolicys`,
`systemOwnsNothingAndWritesNoFact` (need Ed3 `Invariants.lean`, not ported).

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed4.D_Owners_Part3

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.Reached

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

/-- By J's tier 2 (`J_Limits2.everyEndedIdIsOfAStartedItemNotARow_v5`, which
takes in what an act uses, D7). -/
theorem endedStarted_reached : ∀ s, Reached Table.v5 s → EndedStarted s := by
  intro s hs e he
  obtain ⟨it, hit, hid, -⟩ := Machine.Proofs.Ed4.J_Limits2.everyEndedIdIsOfAStartedItemNotARow_v5 s hs e he
  rw [List.contains_iff_mem]
  exact List.mem_map.2 ⟨it, hit, hid⟩

theorem reached_of_nextActAt {b : BaseRecord} {l : Line} {a : Act}
    (h : nextActAt Table.v5 b l a) : Reached Table.v5 l.state := by
  rcases h with ⟨h, -⟩ | ⟨h, -⟩
  · exact ⟨b, l, Or.inl h, rfl⟩
  · exact ⟨b, l, Or.inr h, rfl⟩

/-! ## Law 55: a lane is made once -/

theorem unmade_ln' {started : List Item} (ln : LineOf) (h : unmade started ln = true) :
    unmade started = true := by
  cases ln <;> simp_all [unmade]

theorem openOf_lane_start (s : State) (hnb : s.line ≠ .base) {it : Item}
    (h : s.started.find? (fun it => it.kind == .lane) = some it)
    (hn : s.ended.contains it.id = false) : openOf s = .open := by
  unfold openOf
  cases hl : s.line <;> simp_all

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
  have hu0 : unmade l.state.started l.state.line = true := by
    simp only [makes, Bool.and_eq_true] at hmk; exact hmk.1.2
  have hu : unmade l.state.started = true := unmade_ln' _ hu0
  have hlen' : (a.starts.filter (fun st => st.kind == .lane)).length = 1 := by
    have h := madeStarts_filter_length (fun st => st.kind == .lane) (fun _ _ => rfl) a.id 0 a.starts
    rw [← h]; exact hlen
  refine ⟨hu, hlen', ?_⟩
  have hnone : l.state.started.find? (fun it => it.kind == .lane) = none := by
    rw [List.find?_eq_none]
    intro it hit hk2
    simp only [unmade, Bool.not_eq_true', List.any_eq_false, Bool.or_eq_true, beq_iff_eq,
      not_or] at hu
    exact (hu it hit).1 (by simpa using hk2)
  rw [step_of_taken hj]
  dsimp only
  generalize hTd : l.state.take (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
    (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents) = T
  have hTl : T.line = l.state.line := by rw [← hTd]; rfl
  have hexists : ∃ it, T.started.find? (fun it => it.kind == .lane) = some it := by
    rw [← hTd, take_started, List.find?_append, hnone, Option.none_or]
    exact Option.isSome_iff_exists.1 (List.find?_isSome.2
      ⟨_, List.mem_map.2 ⟨{ st with id := i }, hi', rfl⟩, by simp [hk]⟩)
  obtain ⟨it, hf⟩ := hexists
  have hmem : it ∈ T.started := List.mem_of_find?_eq_some hf
  have hkind : it.kind = .lane := by simpa using List.find?_some hf
  have hnotended : T.ended.contains it.id = false := by
    rw [← hTd] at hmem ⊢
    rw [take_started] at hmem
    rcases List.mem_append.1 hmem with h0 | h0
    · exfalso
      have := List.find?_eq_none.1 hnone it h0
      simp [hkind] at this
    · obtain ⟨x, hx, rfl⟩ := List.mem_map.1 h0
      have hfresh := liveWith_starts_new hL x hx
      have h1 : x.id ∉ l.state.ended := fun h => by
        have := hE _ h
        rw [hfresh] at this; cases this
      have h2 : x.id ∉ a.ends := fun h => by
        have := (liveWith_ends_live hL x.id (by rw [idsOf_ends]; exact h)).1
        rw [hfresh] at this; cases this
      have h3 : x.id ∉ (Table.v5.idsOf a).ends := by rw [idsOf_ends]; exact h2
      have h4 : x.id ∉ usedBy l.state (Table.v5.idsOf a) := fun h => by
        obtain ⟨it', hf', -⟩ := Machine.Proofs.Ed4.J_Limits2.usedBy_not_row h
        have hm := List.mem_of_find?_eq_some hf'
        have : (l.state.started.map (·.id)).contains x.id = true :=
          List.contains_iff_mem.2 (List.mem_map.2 ⟨it', hm, by
            have := List.find?_some hf'; simpa using this⟩)
        rw [hfresh] at this; cases this
      rw [take_ended]
      simp [h1, h3, h4, List.contains_iff_mem]
  exact openOf_lane_start T (by rw [hTl]; intro hb; simp [unmade, hb] at hu0) hf hnotended

/-! ## Law 21: only an owner challenges another -/

theorem unmade_ln {started : List Item} (ln : LineOf) (h : unmade started = false) :
    unmade started ln = false := by
  cases ln <;> simp_all [unmade]

/-- No ownership is held by everyone. -/
theorem ownershipNotEveryone_reached :
    ∀ s, Reached Table.v5 s → ∀ it ∈ s.started, it.kind = .ownership → it.holder ≠ .everyone := by
  refine reached_of_step (P := fun s => ∀ it ∈ s.started, it.kind = .ownership →
    it.holder ≠ .everyone) (fun it hit => by simp at hit) (fun n it hit => by simp at hit) ?_
  intro b l a h
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk
    rcases mem_take_started hit with hit | ⟨st, hst, hts, -, -, -⟩
    · exact h it hit hk
    · have hsb := startBacked_iff.mp (Backed_starts (judge_taken_backed hj) st hst)
      have h4 := hsb.2.2.2.1
      have hk' : st.kind = .ownership := by rw [← hts]; exact hk
      have hh : it.holder = st.holder := by rw [← hts]
      rw [hh]
      intro he'
      simp [he', hk'] at h4

theorem challenge_payload {a : Act} {started : List Item} {ended : List Id} {si : SignIns}
    {st : Start} {ln : LineOf} (hk : st.kind = .challenge)
    (h : payloadOk Table.v5 a started ended si st ln = true) :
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
  simp only [starterOk, hc] at hso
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
  have hnev := ownershipNotEveryone_reached _ (reached_of_nextActAt hn) o hoj (by simpa using hok)
  have hhold : o.holder = a.sender.who := by
    simp only [idsOf_sender, Item.heldBy, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq] at hjh
    rcases hjh with h | ⟨h, -⟩
    · exact h
    · exact absurd h hnev
  refine ⟨⟨o, hoj, by simpa using hok, hhold,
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


/-- Every owner state in a state has seats with distinct ids. -/
def DistinctSeats (s : State) : Prop :=
  ∀ it ∈ s.started, it.kind = .ownerState → ∀ os, it.payload = .body (.owners os) →
    distinct (os.seats.map (·.id)) = true

theorem ownerState_distinct_of_payloadOk {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} {os : OwnerState} {ln : LineOf} (hk : st.kind = .ownerState)
    (hp : st.payload = .body (.owners os))
    (h : payloadOk Table.v5 a started ended si st ln = true) :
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
    (fun it hit => by simp at hit)
    (fun n it hit => by simp at hit)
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

theorem openChallengesBy_v5 (p : Nat) (stops : List FixedAct) (begun : Item → Bool) :
    ∀ l : List Item,
      openChallengesBy Table.v5 p stops begun l = openChallengesBy Table.v3 p stops begun l
  | [] => rfl
  | it :: rest => by
    simp only [openChallengesBy, openChallengesBy_v5 p stops begun rest, answers_v5]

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
theorem ownerStatesSitFixed_reached :
    ∀ s, Reached Table.v5 s → ∀ it ∈ s.started, it.kind = .ownerState → it.place = .fixed := by
  refine reached_of_step (P := fun s => ∀ it ∈ s.started, it.kind = .ownerState →
    it.place = .fixed) (fun it hit => by simp at hit) (fun n it hit => by simp at hit) ?_
  intro b l a h
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk
    rcases mem_take_started hit with hit | ⟨st, hst, hts, hpl, -, -⟩
    · exact h it hit hk
    · rw [hpl]
      have hpd := Backed_placed (judge_taken_backed hj)
      simp only [placed, Bool.and_eq_true, List.all_eq_true] at hpd
      have := hpd.1 st hst
      have hk' : st.kind = .ownerState := by rw [← hts]; exact hk
      rw [hk'] at this
      have hs : (Table.v5.entry .ownerState).sits = .fixed := rfl
      rw [hs] at this
      rw [idsOf_place] at this ⊢
      cases hp : a.place <;> simp_all [Sits.admits]

theorem firstSeat_false_of_ownerState {s : State} (hR : Reached Table.v5 s) {x : Id}
    {os : OwnerState} (ho : ownerState s.started = some (x, os)) (si : SignIns) (a : Act) :
    firstSeat si a s.started = false := by
  unfold ownerState at ho
  split at ho
  · rename_i it hit
    have hm := List.mem_of_getLast? hit
    simp only [List.mem_filter, beq_iff_eq] at hm
    have hpl := ownerStatesSitFixed_reached s hR it hm.1 hm.2
    have : s.started.any (fun it => it.place == .fixed) = true :=
      List.any_eq_true.2 ⟨it, hm.1, by simp [hpl]⟩
    simp [firstSeat, this]
  · cases ho

theorem tBacked_of_ownerState {b : BaseRecord} {s : State} {a : Act} {x : Id} {os : OwnerState}
    (hR : Reached Table.v5 s)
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
  have hm : makes Table.v5 (Table.v5.idsOf a) s.started s.line = false := by
    simp [makes, unmade_ln s.line (not_unmade_of ho)]
  simp only [hm, firstSeat_false_of_ownerState hR ho, Bool.or_false, Bool.false_and] at hso
  exact hso

/-- Laws 17, 21. -/
theorem noSetOfOwnersGainsByAShorterTimer : Machine.Laws.noSetOfOwnersGainsByAShorterTimer := by
  intro b l a x os os' hn hj ho hos' ht
  have hD := distinct_of_ownerState (distinctSeats_reached _ (reached_of_nextActAt hn)) ho
  obtain ⟨st, hst, hk, hpl⟩ := kind_of_statesOf hos'
  have htb := tBacked_of_ownerState (reached_of_nextActAt hn) hj ho hst hk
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
  have htb := tBacked_of_ownerState (reached_of_nextActAt hn) hj ho hy hyk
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

end Machine.Proofs.Ed4.D_Owners_Part3

/-! # D's stuck owner statements, run 4 (tier 1)

Of run 3's six stuck statements of D, two are closed here on the frozen core
(af839ec6), each by a full positive verdict through the contract
(`judge_taken_iff`, `Backed_iff`, `levelAt_le`, `judgingPoint_idsOf`):

- `anOwnerMayChallengeAnother_holds`
- `aPersonWhoHasSignedInMakesALane_holds`

Neither needs the line to be reached: each holds of every state that meets its
other hypotheses. The facts of `Table.v5` below are `rfl`. -/

namespace Machine.Proofs.Ed4.DStuck
open Machine Machine.Laws Machine.Contract

/-! ## Facts of `Table.v5` -/

theorem v5_entry_challenge :
    Table.v5.entry .challenge =
      { startedBy := .oneOwner, sits := .fixed, level := .is 0, lasts := .mark } := rfl
theorem v5_entry_lane :
    Table.v5.entry .lane =
      { startedBy := .making, sits := .fixed, level := .is 1, endedBy := [.winning],
        endLevel := 1 } := rfl
theorem v5_entry_ownership :
    Table.v5.entry .ownership =
      { startedBy := .ownerAct, sits := .fixed, level := .is 1, endedBy := [.ownerAct],
        endLevel := 1 } := rfl
theorem v5_entry_ownerState :
    Table.v5.entry .ownerState =
      { startedBy := .winning, sits := .fixed, level := .is 1, lasts := .untilReplaced,
        naming := .must } := rfl
theorem v5_cs_challenge : codeStarter Table.v5 .challenge .oneOwner = .oneOwner := rfl
theorem v5_cs_lane : codeStarter Table.v5 .lane .making = .making := rfl
theorem v5_cs_ownership : codeStarter Table.v5 .ownership .ownerAct = .ownerAct := rfl
theorem v5_cs_ownerState : codeStarter Table.v5 .ownerState .winning = .winning := rfl
theorem v5_maxAct : Table.v5.code.maxAct = 16 := rfl
theorem v5_eachStart : Table.v5.code.eachStart = true := rfl
theorem v5_madeIds : Table.v5.madeIds = true := rfl
theorem v5_lanesAreMade : Table.v5.lanesAreMade = true := rfl
theorem v5_signFixed : Table.v5.signFixed = true := rfl
theorem v5_signInAtJudging : Table.v5.signInAtJudging = true := rfl
theorem v5_stopsBySetting : Table.v5.stopsBySetting = true := rfl

/-! ## Lemmas the contract could take -/

/-- A line with an owner state is made. -/
theorem unmade_of_ownerState {started : List Item} {x : Id} {os : OwnerState}
    (h : ownerState started = some (x, os)) : unmade started = false := by
  unfold ownerState at h
  cases hl : (started.filter (fun it => it.kind == .ownerState)).getLast? with
  | none => simp [hl] at h
  | some it =>
    have hmem := List.mem_of_getLast? hl
    rw [List.mem_filter] at hmem
    have hk : it.kind = .ownerState := by simpa using hmem.2
    have : started.any (fun it => it.kind == .lane || it.kind == .ownerState) = true :=
      List.any_eq_true.mpr ⟨it, hmem.1, by simp [hk]⟩
    simp [unmade, this]

/-- A line that says it is the base has no lane item. -/
def NoLaneInBase (s : State) : Prop :=
  s.line = .base → ∀ it ∈ s.started, it.kind ≠ .lane

theorem noLaneInBase_step (b : BaseRecord) (l : Line) (a : Act) (h : NoLaneInBase l.state) :
    NoLaneInBase (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro hline it hit
    have hline' : l.state.line = .base := hline
    rcases mem_take_started hit with hit | ⟨st, hst, hts, -, -, -⟩
    · exact h hline' it hit
    · intro hk
      have hk' : st.kind = .lane := by rw [← hts]; exact hk
      have hB := judge_taken_backed hj
      have hs := startBacked_starterOk (Backed_starts hB st hst)
      have hc : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .making := by
        rw [hk']; rfl
      rw [starterOk_making hc] at hs
      simp only [Bool.and_eq_true, beq_iff_eq, makes, hline'] at hs
      simp [unmade] at hs

theorem noLaneInBase_reached : ∀ s, Reached Table.v5 s → NoLaneInBase s :=
  Machine.Proofs.Ed4.Reached.reached_of_step
    (fun _ it hit => by simp at hit)
    (fun n h => by cases h)
    (fun b l a h => noLaneInBase_step b l a h)

theorem atD_signedIn (p : Policy) (s : State) : (p.atDeploy s).signedIn = p.signedIn := rfl
theorem atD_keys (p : Policy) (s : State) : (p.atDeploy s).keys = p.keys := rfl
theorem atD_ways (p : Policy) (s : State) : (p.atDeploy s).ways = p.ways := rfl
theorem atD_lanesByRight (p : Policy) (s : State) :
    (p.atDeploy s).lanesByRight = p.lanesByRight := rfl
theorem atD_makers (p : Policy) (s : State) : (p.atDeploy s).makers = p.makers := rfl

theorem reached_of_next {b : BaseRecord} {l : Line} {a : Act}
    (h : nextActAt Table.v5 b l a) : Reached Table.v5 l.state := by
  rcases h with ⟨h, -⟩ | ⟨h, -⟩
  · exact ⟨b, l, Or.inl h, rfl⟩
  · exact ⟨b, l, Or.inr h, rfl⟩

theorem unmade_ln {started : List Item} (ln : LineOf) (h : unmade started = false) :
    unmade started ln = false := by
  cases ln <;> simp_all [unmade]

/-- What `mustSign` asks of a made line, `signaturesOn` of the statements holds. -/
theorem signaturesOn_of {s : State} (hnl : NoLaneInBase s) {x : Id} {os : OwnerState}
    (hos : ownerState s.started = some (x, os)) (hunm : unmade s.started = false)
    (h : (isBase s.started s.line || os.signatures) = true) : signaturesOn Table.v5 s = true := by
  simp only [signaturesOn, inBase, hunm, hos, v5_lanesAreMade]
  cases hl : s.line with
  | base =>
    have : isBase s.started = true := by
      simp only [isBase, Bool.not_eq_true', List.any_eq_false, beq_iff_eq]
      exact fun it hit hk => hnl hl it hit hk
    simp [this]
  | lane n => simp [isBase, hl] at h; simp [h]
  | notSaid => simp [isBase, hl] at h; simpa [isBase] using h

/-- The policy the judge reads under `.v5` is `policyFor`'s: both read the
judging point, which no table flag of `.v5` moves from `.v3`'s. -/
theorem judge_pol (b : BaseRecord) (s : State) (a : Act) :
    b.at (judgingPoint Table.v5 s (Table.v5.idsOf a)).base = policyFor b s a := by
  rw [judgingPoint_idsOf]; rfl

/-- The sign-ins `Backed` reads under `.v5` are `policyFor`'s. -/
theorem siOf_v5 (b : BaseRecord) (s : State) (a : Act) :
    siOf Table.v5 b s a = (policyFor b s a).toSignIns.atDeploy s := by
  simp only [siOf, nowOf, v5_signInAtJudging, ite_true]; rw [judge_pol]

/-- The policy the refusers read under `.v5` is `policyFor`'s, at the deploy. -/
theorem polOf_v5 (b : BaseRecord) (s : State) (a : Act) :
    polOf Table.v5 b s a = (policyFor b s a).atDeploy s := by
  simp only [polOf, nowOf]; rw [judge_pol]

/-! ## Law 21: any one owner may challenge another -/

theorem anOwnerMayChallengeAnother_holds : anOwnerMayChallengeAnother := by
  intro b l p q o a i x os hnext hos hfind hkind hholder hstands hseat hpq hnew hwho hplace
    hcause hstarts hends hsOn hdep hways hsig
  obtain ⟨seat, hseatmem, hseatq⟩ := hseat
  have hunm := unmade_of_ownerState hos
  have hnotin : ∀ it ∈ l.state.started, it.id ≠ ⟨a.id, 0⟩ := hnew
  have hids : Table.v5.idsOf a =
      { a with starts := [{ id := ⟨a.id, 0⟩, kind := .challenge, holder := .person p,
                             payload := .body (.person q) }] } := by
    simp [Table.idsOf, v5_madeIds, hstarts, madeStarts]
  -- a challenge is at level 0: close, limits and rules do not reach it
  have hlev : levelAt Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a) = 0 := by
    have h1 := levelAt_le Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a)
    have h2 : (Table.v5.idsOf a).level Table.v5 l.state.started = 0 := by
      rw [hids]; simp [Act.level, hends, v5_entry_challenge, maxOf]
    omega
  rw [judge_taken_iff]
  refine ⟨?_, ?_, ?_⟩
  · unfold refusedLive
    rw [hids]
    simpa [liveWith, namesHers, hsOn, hends, hfind, hstands, hkind, hholder, hwho, distinct,
      namesOk] using hnotin
  · unfold backedOk
    rw [siOf_v5, hids, Backed_iff]
    have hnl := noLaneInBase_reached _ (reached_of_next hnext)
    have hunm' := unmade_ln l.state.line hunm
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · simp [placed, hplace, v5_entry_challenge, Sits.admits, hends]
    · simp [hwho]
    · simp [hwho]
    · simp [hwho, hways, hdep, SignIns.atDeploy]
    · cases hc : (isBase l.state.started l.state.line || os.signatures) with
      | false => simp [mustSign, hunm', hos, hplace, hc]
      | true =>
        obtain ⟨k, hk, hkm⟩ := hsig (signaturesOn_of hnl hos hunm hc)
        simp [signed, hwho, hk, hkm, SignIns.atDeploy]
    · simp [onKeys, hplace]
    · simp [caused, hcause, hwho, Party.isReaction]
    · simp
    · simp [startBacked, v5_entry_challenge, payloadOk, v5_cs_challenge, ownsNow, stood, hsOn,
        hfind, hholder, hwho, hkind, hpq, hos, v5_stopsBySetting]
      exact ⟨⟨seat, hseatmem, hseatq⟩, by simp [Item.heldBy, hholder]⟩
    · simp [hends]
  · unfold refusal
    rw [hlev, hids]
    simp [refuser, v5_maxAct, hends, hsOn, oncePerSlot, statesOf, startsState]

/-! ## Laws 19, 21: an "I am here", while she owns -/

theorem v5_entry_here :
    Table.v5.entry .here =
      { startedBy := .herself, sits := .fixed, level := .is 0, lasts := .mark } := rfl
theorem v5_cs_here : codeStarter Table.v5 .here .herself = .herself := rfl

/-- `signaturesOn` of the statements, from what `mustSign` reads of a made line. -/
theorem signaturesOn_of' {s : State} (hnl : NoLaneInBase s) (hunm : unmade s.started = false)
    (h : (isBase s.started s.line || (ownerState s.started).any (fun x => x.2.signatures)) = true) :
    signaturesOn Table.v5 s = true := by
  simp only [signaturesOn, inBase, hunm, v5_lanesAreMade]
  cases hl : s.line with
  | base =>
    have : isBase s.started = true := by
      simp only [isBase, Bool.not_eq_true', List.any_eq_false, beq_iff_eq]
      exact fun it hit hk => hnl hl it hit hk
    simp [this]
  | lane n => simp [isBase, hl] at h; simp [h]
  | notSaid => simp [isBase, hl] at h; simpa [isBase] using h

theorem anIAmHereIsTakenWhileSheOwns_holds : anIAmHereIsTakenWhileSheOwns := by
  intro b l p o a i hnext hunm hfind hkind hholder hstands hnew hwho hplace hcause hstarts hends
    hsOn hdep hways hsig
  have hnl := noLaneInBase_reached _ (reached_of_next hnext)
  have hunm' := unmade_ln l.state.line hunm
  have hnotin : ∀ it ∈ l.state.started, it.id ≠ ⟨a.id, 0⟩ := hnew
  have hids : Table.v5.idsOf a =
      { a with starts := [{ id := ⟨a.id, 0⟩, kind := .here, holder := .person p,
                             payload := .body .none }] } := by
    simp [Table.idsOf, v5_madeIds, hstarts, madeStarts]
  have hlev : levelAt Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a) = 0 := by
    have h1 := levelAt_le Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a)
    have h2 : (Table.v5.idsOf a).level Table.v5 l.state.started = 0 := by
      rw [hids]; simp [Act.level, hends, v5_entry_here, maxOf]
    omega
  rw [judge_taken_iff]
  refine ⟨?_, ?_, ?_⟩
  · unfold refusedLive
    rw [hids]
    simpa [liveWith, namesHers, hsOn, hends, hfind, hstands, hkind, hholder, hwho, distinct,
      namesOk] using hnotin
  · unfold backedOk
    rw [siOf_v5, hids, Backed_iff]
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · simp [placed, hplace, v5_entry_here, Sits.admits, hends]
    · simp [hwho]
    · simp [hwho]
    · simp [hwho, hways, hdep, SignIns.atDeploy]
    · cases hc : (isBase l.state.started l.state.line ||
          (ownerState l.state.started).any (fun x => x.2.signatures)) with
      | false => simp [mustSign, hunm', hplace, hc]
      | true =>
        obtain ⟨k, hk, hkm⟩ := hsig (signaturesOn_of' hnl hunm hc)
        simp [signed, hwho, hk, hkm, SignIns.atDeploy, Policy.atDeploy]
    · simp [onKeys, hplace]
    · simp [caused, hcause, hwho, Party.isReaction]
    · simp
    · simp [startBacked, v5_entry_here, payloadOk, v5_cs_here, ownsNow, stood, hsOn,
        hfind, hholder, hwho, hkind, v5_stopsBySetting]
      simp [Item.heldBy, hholder]
    · simp [hends]
  · unfold refusal
    rw [hlev, hids]
    simp [refuser, v5_maxAct, hends, hsOn, oncePerSlot, statesOf, startsState]

/-! ## Law 55: a person who has signed in makes a lane -/

theorem aPersonWhoHasSignedInMakesALane_holds : aPersonWhoHasSignedInMakesALane := by
  intro b l a p w i j k os _hnext hs hseats hT1 hTw hwho hplace hcause hstarts hends hsOn hdep
    hways hsi hsig hmakers
  obtain ⟨n, hs⟩ := hs
  rw [hs] at hways hsi hsig hmakers
  have hids : Table.v5.idsOf a =
      { a with starts :=
        [{ id := ⟨a.id, 0⟩, kind := .lane, holder := .person p, payload := .body .none },
         { id := ⟨a.id, 1⟩, kind := .ownership, holder := .person p, payload := .body .none },
         { id := ⟨a.id, 2⟩, kind := .ownerState, holder := .person p,
           payload := .body (.owners os), slot := some (0, 0) }] } := by
    simp [Table.idsOf, v5_madeIds, hstarts, madeStarts]
  have hseat1 : os.seats = [⟨⟨a.id, 1⟩, p, w⟩] := hseats
  have hw : 1 ≤ w := by omega
  have hso : statesOf (Table.v5.idsOf a) = [os] := by rw [hids]; simp [statesOf]
  have hss : startsState (Table.v5.idsOf a) = some os := by rw [hids]; simp [startsState]
  rw [judge_taken_iff]
  refine ⟨?_, ?_, ?_⟩
  · unfold refusedLive
    rw [hids, hs]
    simp [liveWith, namesHers, hsOn, hends, distinct, namesOk]
  · unfold backedOk
    rw [siOf_v5, hids, Backed_iff, hs]
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · simp [placed, hplace, v5_entry_lane, v5_entry_ownership, v5_entry_ownerState, Sits.admits,
        hends]
    · simp [hwho]
    · simp [hwho]
    · simp [hwho, hways, hdep, SignIns.atDeploy]
    · cases hc : os.signatures with
      | false => simp [mustSign, unmade, statesOf, hc, hplace]
      | true =>
        obtain ⟨key, hk, hkm⟩ := hsig hc
        simp [signed, hwho, hk, hkm, SignIns.atDeploy, Policy.atDeploy]
    · simp [onKeys, hplace]
    · simp [caused, hcause, hwho, Party.isReaction]
    · simp
    · simp [startBacked, v5_entry_lane, v5_entry_ownership, v5_entry_ownerState, payloadOk,
        v5_cs_lane, v5_cs_ownership, v5_cs_ownerState, makes, v5_lanesAreMade, unmade, statesOf,
        startsState, seatsAccount, hseat1, hwho, distinct, v5_stopsBySetting]
    · simp [hends]
  · unfold refusal
    rw [polOf_v5, hs]
    have hlaw : lawfulState Table.v5.code os = true := by
      simp [lawfulState, hseat1, hT1, hTw, hw, distinct]
    have hmay : mayMake ((policyFor b { line := .lane n } a).atDeploy { line := .lane n })
        (Table.v5.idsOf a) = true := by
      cases hl : (policyFor b { line := .lane n } a).lanesByRight
      · simp [mayMake, hso, hseat1, idsOf_sender, hwho, hsi, hl, atD_signedIn, atD_lanesByRight,
          atD_makers]
      · have hm := hmakers hl
        simp [mayMake, hso, hseat1, idsOf_sender, hwho, hsi, hl, atD_signedIn, atD_lanesByRight,
          atD_makers]
        all_goals simpa using hm
    have hst : (Table.v5.idsOf a).starts =
        [{ id := ⟨a.id, 0⟩, kind := .lane, holder := .person p, payload := .body .none },
         { id := ⟨a.id, 1⟩, kind := .ownership, holder := .person p, payload := .body .none },
         { id := ⟨a.id, 2⟩, kind := .ownerState, holder := .person p,
           payload := .body (.owners os), slot := some (0, 0) }] := by rw [hids]
    have hen : (Table.v5.idsOf a).ends = [] := by rw [idsOf_ends, hends]
    have hso' : (Table.v5.idsOf a).standsOn = [] := by rw [idsOf_standsOn, hsOn]
    have hpl : (Table.v5.idsOf a).place = .fixed := by rw [idsOf_place, hplace]
    have hopen : openFor Table.v5 ({ line := .lane n } : State) = .unmade := by
      simp [openFor, v5_lanesAreMade, unmade]
    cases hc : os.signatures
    · simp [refuser, v5_maxAct, v5_eachStart, hst, hen, hso', hpl, oncePerSlot, hso, hlaw, hmay,
        hopen, hsi, hc, atD_signedIn, atD_keys]
    · obtain ⟨key, _, hkm⟩ := hsig hc
      have hkany : (policyFor b { line := .lane n } a).keys.any (fun k => k.1 == p) = true :=
        List.any_eq_true.mpr ⟨(p, key), hkm, by simp⟩
      simp [refuser, v5_maxAct, v5_eachStart, hst, hen, hso', hpl, oncePerSlot, hso, hlaw, hmay,
        hopen, hsi, hc, hkany, atD_signedIn, atD_keys]

end Machine.Proofs.Ed4.DStuck
