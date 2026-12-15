import Machine.Contract
import Machine.Laws.D_Owners
import Machine.Proofs.Ed3.Reached_Proofs
import Machine.Proofs.Ed3.D_Owners_Stuck
import Machine.Proofs.Ed3.Invariants

/-!
# Stuck statements closed on the invariants of `Invariants.lean` (run 4, stage 3)

- `whoMayMakeALaneIsThePolicys_holds` (D, law 55): closed on
  `Invariants.makers_of_reached` ("every party of `makers` in a reached base's
  record is a person or an agent"), through the contract
  (`judge_taken_live`, `judge_taken_backed`, `judge_taken_refusal`,
  `Backed_starts`, `startBacked_starterOk`, `starterOk_making`,
  `refuser_none_iff`). The lemmas on a line with nothing in it are tier 1's
  scratch (`.lake/scratch/D_Owners/part3a.lean`), unchanged.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.Stuck

open Machine Machine.Contract Machine.Laws

/-! ## The ids the gate makes -/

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

theorem idsOf_starts_v5 (a : Act) : (Table.v5.idsOf a).starts = madeStarts a.id 0 a.starts := rfl

theorem madeStarts_filterMap {α : Type} (f : Start → Option α)
    (hf : ∀ st (i : Id), f { st with id := i } = f st)
    (x : ActId) (n : Nat) (l : List Start) : (madeStarts x n l).filterMap f = l.filterMap f := by
  induction l generalizing n with
  | nil => rfl
  | cons st rest ih => simp only [madeStarts, List.filterMap_cons, hf, ih]

theorem statesOf_idsOf (a : Act) : statesOf (Table.v5.idsOf a) = statesOf a := by
  unfold statesOf
  rw [idsOf_starts_v5]
  exact madeStarts_filterMap _ (fun _ _ => rfl) _ _ _

/-! ## A line with nothing in it (tier 1's scratch, `part3a.lean`) -/

theorem starter_class (k : Kind) :
    k = .lane ∨ k = .ownerState ∨ k = .ownership ∨ k = .hold ∨
      (Table.v5.entry k).baseOnly = true ∨
      codeStarter Table.v5 k (Table.v5.entry k).startedBy = .write ∨
      codeStarter Table.v5 k (Table.v5.entry k).startedBy = .give ∨
      codeStarter Table.v5 k (Table.v5.entry k).startedBy = .lend ∨
      codeStarter Table.v5 k (Table.v5.entry k).startedBy = .mayEnd ∨
      codeStarter Table.v5 k (Table.v5.entry k).startedBy = .oneOwner ∨
      codeStarter Table.v5 k (Table.v5.entry k).startedBy = .herself := by
  cases k <;> decide

theorem stood_nil (a : Act) : stood a [] = [] := by
  simp [stood, find]

theorem not_inBase_nil : inBase Table.v5 [] = false := by
  simp [inBase, unmade, Table.v5, Table.v3]

/-- On a line with nothing in it, a start that is not a lane, an owner state,
an ownership or a hold is not backed. -/
theorem start_nil_false {a : Act} {sent : List Sent} {ended : List Id} {now : Stamp}
    {si : SignIns} {st : Start}
    (h : startBacked Table.v5 a [] sent ended now si st [] [] = true)
    (hk1 : st.kind ≠ .lane) (hk2 : st.kind ≠ .ownerState) (hk3 : st.kind ≠ .ownership)
    (hk4 : st.kind ≠ .hold) : False := by
  have hs := startBacked_starterOk h
  have hb := (startBacked_iff.mp h).1
  rcases starter_class st.kind with h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1
  · exact hk1 h1
  · exact hk2 h1
  · exact hk3 h1
  · exact hk4 h1
  · rw [h1, not_inBase_nil] at hb; simp at hb
  · have := (starterOk_write h1).mp hs
    simp [stood_nil, draftNamed] at this
  · simp only [starterOk, h1, stood_nil] at hs
    simp at hs
  · simp only [starterOk, h1, stood_nil] at hs
    simp at hs
  · have := (starterOk_mayEnd h1).mp hs
    obtain ⟨i, -, hi⟩ := this
    have := endBacked_none (a := a) (sent := sent) (ended := ended) (now := now) (e := i)
      (t := Table.v5) (started := []) rfl
    rw [this] at hi; cases hi
  · rw [starterOk_oneOwner h1] at hs
    simp [ownsNow, stood, find] at hs
  · rw [starterOk_herself h1] at hs
    simp [ownsNow, stood, find, voiceLentBy, ownerState] at hs

theorem lane_of_ownerState {a : Act} {sent : List Sent} {ended : List Id} {now : Stamp}
    {si : SignIns} {st : Start}
    (h : startBacked Table.v5 a [] sent ended now si st [] [] = true)
    (hk : st.kind = .ownerState) : ∃ x ∈ a.starts, x.kind = .lane := by
  have hs := startBacked_starterOk h
  have hc : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .winning := by
    rw [hk]; rfl
  rw [starterOk_winning hc] at hs
  simp only [Bool.or_eq_true, Bool.and_eq_true, tBacked, ownerState] at hs
  simp only [List.filter_nil, List.getLast?_nil, Bool.false_eq_true, false_or] at hs
  have hm := hs.1.1
  simp only [makes, Bool.and_eq_true, List.any_eq_true, beq_iff_eq] at hm
  exact hm.2

theorem ownerState_of_startsState {a : Act} {os : OwnerState} (h : startsState a = some os) :
    ∃ x ∈ a.starts, x.kind = .ownerState := by
  unfold startsState at h
  obtain ⟨x, hx, hxs⟩ := List.exists_of_findSome?_eq_some h
  refine ⟨x, hx, ?_⟩
  by_cases hk : (x.kind == .ownerState) = true
  · simpa using hk
  · simp [hk] at hxs

theorem row_of_holdRow {a : Act} {st : Start} (h : (holdRow a st).isSome = true) :
    ∃ r ∈ a.starts, r.kind = .row := by
  obtain ⟨r, hr⟩ := Option.isSome_iff_exists.mp h
  unfold holdRow at hr
  obtain ⟨i, -, hfi⟩ := Option.bind_eq_some_iff.mp hr
  have hrp := List.find?_some hfi
  simp only [Bool.and_eq_true, beq_iff_eq] at hrp
  exact ⟨r, List.mem_of_find?_eq_some hfi, hrp.1.1⟩

/-- An act backed at a line with nothing in it, that starts anything, starts a
lane. -/
theorem lane_exists {a : Act} {sent : List Sent} {ended : List Id} {now : Stamp}
    {si : SignIns}
    (h : ∀ st ∈ a.starts, startBacked Table.v5 a [] sent ended now si st [] [] = true)
    {st0 : Start} (hst0 : st0 ∈ a.starts) : ∃ x ∈ a.starts, x.kind = .lane := by
  by_cases h1 : st0.kind = .lane
  · exact ⟨st0, hst0, h1⟩
  by_cases h2 : st0.kind = .ownerState
  · exact lane_of_ownerState (h _ hst0) h2
  by_cases h3 : st0.kind = .ownership
  · have hs := startBacked_starterOk (h _ hst0)
    have hc : codeStarter Table.v5 st0.kind (Table.v5.entry st0.kind).startedBy = .ownerAct := by
      rw [h3]; rfl
    rw [starterOk_ownerAct hc] at hs
    cases hh : startsState a with
    | none => rw [hh] at hs; simp at hs
    | some os =>
      obtain ⟨x, hx, hxk⟩ := ownerState_of_startsState hh
      exact lane_of_ownerState (h _ hx) hxk
  by_cases h4 : st0.kind = .hold
  · exfalso
    have hs := startBacked_starterOk (h _ hst0)
    have hc : codeStarter Table.v5 st0.kind (Table.v5.entry st0.kind).startedBy = .upload := by
      rw [h4]; rfl
    simp only [starterOk, hc, Bool.and_eq_true] at hs
    obtain ⟨r, hr, hrk⟩ := row_of_holdRow hs.1
    exact start_nil_false (h _ hr) (by rw [hrk]; decide) (by rw [hrk]; decide)
      (by rw [hrk]; decide) (by rw [hrk]; decide)
  · exact absurd (start_nil_false (h _ hst0) h1 h2 h3 h4) id

/-! ## What `mayMake` says of one seat -/

theorem mayMake_seat {pol : Policy} {a : Act} (h : mayMake pol a = true) {os : OwnerState}
    (hos : os ∈ statesOf a) {s : Seat} (hs : s ∈ os.seats) :
    (a.sender.who = .person s.person ∨
      ((a.sender.who, s.person) ∈ pol.makers.map (·.2) ∧
        ∀ n, a.sender.who = .agent n → (n, s.person) ∈ pol.agents)) ∧
      s.person ∈ pol.signedIn ∧
      (pol.lanesByRight = true →
        (Party.person s.person, s.person) ∈ pol.makers.map (·.2)) := by
  unfold mayMake at h
  have h1 := List.all_eq_true.mp (List.all_eq_true.mp h os hos) s hs
  simp only [Bool.and_eq_true, Bool.or_eq_true] at h1
  obtain ⟨⟨h2, h3⟩, h4⟩ := h1
  refine ⟨?_, List.contains_iff_mem.mp h3, fun hl => ?_⟩
  · rcases h2 with h5 | ⟨h5, h6⟩
    · exact Or.inl (beq_iff_eq.mp h5)
    · -- fable's B3 in the frozen core: an agent makes for the person the base
      -- keeps it for
      refine Or.inr ⟨List.contains_iff_mem.mp h5, fun n hn => ?_⟩
      revert h6
      rw [hn]
      exact fun h6 => List.contains_iff_mem.mp h6
  · rcases h4 with h6 | h6
    · rw [hl] at h6; simp at h6
    · exact List.contains_iff_mem.mp h6

theorem v5_refuseEmpty : Table.v5.code.refuseEmpty = true := rfl

/-! ## Law 55: who may make a lane is the base's policy -/

theorem whoMayMakeALaneIsThePolicys_holds : Machine.Laws.whoMayMakeALaneIsThePolicys := by
  intro b l a hn hs hj
  have hreach : ReachedBase Table.v5 b l ∨ ReachedLane Table.v5 b l :=
    Or.imp And.left And.left hn
  rw [hs] at hj ⊢
  have hL := judge_taken_live hj
  have hB := judge_taken_backed hj
  have hR := judge_taken_refusal hj
  have hroots : rootsOf Table.v5 b {} a = [] := by simp [rootsOf, draftPairs]
  have hout : outsideOf Table.v5 b {} a = [] := by simp [outsideOf, hroots]
  rw [hout, hroots] at hB
  have hSB : ∀ st ∈ (Table.v5.idsOf a).starts,
      startBacked Table.v5 (Table.v5.idsOf a) [] ({} : State).sent ({} : State).ended
        (nowOf Table.v5 {} a) (siOf Table.v5 b {} a) st [] [] = true := Backed_starts hB
  unfold refusal at hR
  rw [DStuck.polOf_v5] at hR
  obtain ⟨hcode, hpol, -⟩ := refuser_none_iff.mp hR
  -- a taken act starts something: an empty act is refused by the code, and
  -- nothing is there to end
  have hstart : ∃ st0, st0 ∈ (Table.v5.idsOf a).starts := by
    cases hst : (Table.v5.idsOf a).starts with
    | cons y ys => exact ⟨y, List.mem_cons_self ..⟩
    | nil =>
      exfalso
      cases hen : (Table.v5.idsOf a).ends with
      | cons e es =>
        have := (liveWith_ends_live hL e (by rw [hen]; exact List.mem_cons_self ..)).1
        simp at this
      | nil =>
        simp [codeObjects, hst, hen, v5_refuseEmpty] at hcode
  obtain ⟨st0, hst0⟩ := hstart
  -- so it starts a lane, and the lane's starter is `.making`
  obtain ⟨x, hx, hxk⟩ := lane_exists hSB hst0
  have hc : codeStarter Table.v5 x.kind (Table.v5.entry x.kind).startedBy = .making := by
    rw [hxk]; rfl
  have hm := startBacked_starterOk (hSB x hx)
  rw [starterOk_making hc] at hm
  simp only [Bool.and_eq_true] at hm
  have hm3 := hm.2
  rw [statesOf_idsOf] at hm3
  have hone : ∃ os, statesOf a = [os] ∧ os.seats.length = 1 := by
    cases hso : statesOf a with
    | nil => rw [hso] at hm3; simp at hm3
    | cons os rest =>
      cases rest with
      | nil => rw [hso] at hm3; exact ⟨os, rfl, by simpa using hm3⟩
      | cons os' rest' => rw [hso] at hm3; simp at hm3
  -- nothing is lent: a lend is not backed on a line with nothing in it
  have hnolent : ∀ st ∈ a.starts, st.kind ≠ .lent := by
    intro st hst hk
    obtain ⟨i, hi⟩ := madeStarts_mem a.id st 0 a.starts hst
    have hi' : ({ st with id := i } : Start) ∈ (Table.v5.idsOf a).starts := by
      rw [idsOf_starts_v5]; exact hi
    have hk' : ({ st with id := i } : Start).kind = .lent := hk
    exact start_nil_false (hSB _ hi') (by rw [hk']; decide) (by rw [hk']; decide)
      (by rw [hk']; decide) (by rw [hk']; decide)
  -- the policy passed it: `mayMake`
  have hopen : openFor Table.v5 ({} : State) = .unmade := by
    simp [openFor, DStuck.v5_lanesAreMade, unmade]
  have hany : (Table.v5.idsOf a).starts.any (fun st => st.kind == .lane) = true :=
    List.any_eq_true.mpr ⟨x, hx, by simp [hxk]⟩
  have hmay : mayMake (policyFor b {} a) (Table.v5.idsOf a) = true := by
    simpa [policyObjects, hopen, hany] using hpol
  refine ⟨hone, hnolent, ?_⟩
  intro os hos seat hseat
  have hos' : os ∈ statesOf (Table.v5.idsOf a) := by rw [statesOf_idsOf]; exact hos
  obtain ⟨h1, h2, h3⟩ := mayMake_seat hmay hos' hseat
  rw [idsOf_sender] at h1
  refine ⟨h2, ?_, h3⟩
  rcases h1 with h1 | ⟨h1, hag⟩
  · exact Or.inl h1
  · -- the invariant: a row of `makers` in a reached base's record is a
    -- person's own, or an agent's
    obtain ⟨m, hm', hme⟩ := List.mem_map.mp h1
    have hinv := Invariants.makers_of_reached hreach
      (judgingPoint .v3 ({} : State) a).base m hm'
    have e1 : m.2.1 = a.sender.who := congrArg Prod.fst hme
    have e2 : m.2.2 = seat.person := congrArg Prod.snd hme
    rcases hinv with hp | ⟨n, hn'⟩
    · left; rw [← e1, hp, e2]
    · right
      have hsn : a.sender.who = .agent n := by rw [← e1, hn']
      exact ⟨n, hsn, by rw [← hn', e1]; exact h1, hag n hsn⟩

/-! ## Law 23: `:system` owns nothing and writes no fact -/

/-- Closed on three invariants of `Invariants.lean`: a reached state is sound
(`sound_reached_v5`), no right of it is `:system`'s (`noSystemRight_reached`),
and so the holder at the top of a chain of lends is not `:system`
(`rootHolder_notSystem`, which the hold's `writerOf` reads). -/
theorem systemOwnsNothingAndWritesNoFact_holds :
    Machine.Laws.systemOwnsNothingAndWritesNoFact := by
  intro b l a hn hj
  have hreach : Reached Table.v5 l.state := by
    rcases hn with ⟨h, -⟩ | ⟨h, -⟩
    · exact ⟨b, l, Or.inl h, rfl⟩
    · exact ⟨b, l, Or.inr h, rfl⟩
  obtain ⟨hd, -, hh⟩ := Invariants.sound_parts (Invariants.sound_reached_v5 _ hreach)
  have hNS := Invariants.noSystemRight_reached (t := Table.v5) (fun _ => rfl) _ hreach
  have hSB := Backed_starts (judge_taken_backed hj)
  have hmade : ∀ st ∈ a.starts,
      ∃ i, ({ st with id := i } : Start) ∈ (Table.v5.idsOf a).starts := by
    intro st hst
    obtain ⟨i, hi⟩ := madeStarts_mem a.id st 0 a.starts hst
    exact ⟨i, by rw [idsOf_starts_v5]; exact hi⟩
  have key : ∀ st' ∈ (Table.v5.idsOf a).starts,
      (st'.kind = .ownership ∨ st'.kind = .given ∨ st'.kind = .lent ∨ st'.kind = .release ∨
        st'.kind = .hand ∨ st'.kind = .hold ∨ st'.kind = .voice ∨ st'.kind = .key ∨
        st'.kind = .maker ∨ st'.kind = .vault) → st'.holder ≠ .system := by
    intro st' hst' hk
    have hsb := hSB st' hst'
    rcases hk with hk | hk | hk | hk | hk | hk | hk | hk | hk | hk
    · exact Invariants.start_holder (t := Table.v5) (fun _ => rfl) hsb (by rw [hk]; decide)
    · exact Invariants.start_holder (t := Table.v5) (fun _ => rfl) hsb (by rw [hk]; decide)
    · exact Invariants.start_holder (t := Table.v5) (fun _ => rfl) hsb (by rw [hk]; decide)
    · exact Invariants.payload_holder (startBacked_payloadOk hsb) (Or.inr (Or.inr (Or.inl hk)))
    · exact Invariants.start_holder (t := Table.v5) (fun _ => rfl) hsb (by rw [hk]; decide)
    · exact Invariants.hold_holder hd hh hNS hSB (by rw [hk]; decide)
        (startBacked_starterOk hsb)
    · obtain ⟨x, hx, hxk, hxh⟩ := Invariants.voice_source_holder hk (startBacked_payloadOk hsb)
      obtain ⟨j, -, hfj⟩ := Option.bind_eq_some_iff.mp hx
      rw [← hxh]
      exact hNS x (Invariants.find_some hfj).1 (by rw [hxk]; decide)
    · exact Invariants.key_holder (by rw [hk]; decide) (startBacked_starterOk hsb)
    · exact Invariants.start_holder (t := Table.v5) (fun _ => rfl) hsb (by rw [hk]; decide)
    · exact Invariants.payload_holder (startBacked_payloadOk hsb)
        (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr hk)))))
  constructor
  · intro st hst hkinds
    obtain ⟨i, hi⟩ := hmade st hst
    exact key { st with id := i } hi hkinds
  · intro hsys st hst hk
    obtain ⟨i, hi⟩ := hmade st hst
    have hk' : ({ st with id := i } : Start).kind = .row := hk
    have hc : codeStarter Table.v5 ({ st with id := i } : Start).kind
        (Table.v5.entry ({ st with id := i } : Start).kind).startedBy = .write := by
      rw [hk']; decide
    exact Invariants.write_sender hc (startBacked_starterOk (hSB _ hi))
      (by rw [idsOf_sender]; exact hsys)

end Machine.Proofs.Ed3.Stuck
