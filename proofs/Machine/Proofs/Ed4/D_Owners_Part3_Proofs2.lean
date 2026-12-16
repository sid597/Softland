import Machine.Proofs.Ed4.D_Owners_Part3_Proofs

/-!
# D_Owners, part 3, tier 2 (run 5, stage 3, step 4), of the frozen core `28c5f962`

Proved: `whoMayMakeALaneIsThePolicys_holds` (law 55), through the contract
(`judge_taken_live`, `judge_taken_backed`, `judge_taken_refusal`,
`Backed_starts`, `startBacked_iff`, `startBacked_starterOk`,
`starterOk_making`, `starterOk_winning`, `refuser_none_iff`), on one invariant
ported here from run 4's `Ed3/Invariants.lean` to edition 4's empty machine:
`makers_of_reached` (every row of `makers` in a reached base's record, read at
any point, is a person's own or an agent's). The lemmas on a lane with nothing
in it are run 4's `Ed3/Stuck_Proofs.lean`, mended for the line (`.lane n`) and
for `firstSeat` (the deploy's lock is shut on a lane's line).

Not here (see `R5/sections/D_Owners_Part3-prove2.md`): `herAnswerStopsHerClock`,
`aSecondChallengeChangesNothing`, `systemOwnsNothingAndWritesNoFact`.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed4.D_Owners_Part32

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.Reached

/-! ## The makers of a reached base's record (ported from Ed3 `Invariants.lean`) -/

private theorem ite_append_one {α : Type} (c : Prop) [Decidable c] (b : List α) (u : α) :
    (if c then b ++ [u] else b) = b ∨ (if c then b ++ [u] else b) = b ++ [u] := by
  by_cases h : c
  · exact Or.inr (if_pos h)
  · exact Or.inl (if_neg h)

theorem baseStep_snd (t : Table) (x : Line × BaseRecord) (a : Act) :
    (baseStep t x a).2 = x.2 ∨
      (baseStep t x a).2 = x.2 ++ [policyOf (baseStep t x a).1.state] := by
  unfold baseStep
  dsimp only
  exact ite_append_one _ _ _

theorem baseRecord_inv {t : Table} {Q : Policy → Prop} (hQ : ∀ s, Q (policyOf s)) :
    ∀ (h : List Arrival) (w : Whole), (∀ p ∈ w.base.2, Q p) →
      ∀ p ∈ (Whole.run t w h).base.2, Q p := by
  intro h
  induction h with
  | nil => intro w hw; exact hw
  | cons x rest ih =>
    intro w hw
    apply ih (w.step t x)
    cases x with
    | base a =>
      intro p hp
      change p ∈ (baseStep t w.base a).2 at hp
      rcases baseStep_snd t w.base a with e | e
      · rw [e] at hp; exact hw p hp
      · rw [e] at hp
        rcases List.mem_append.mp hp with hp | hp
        · exact hw p hp
        · rw [List.mem_singleton.mp hp]; exact hQ _
    | lane m a => exact hw

theorem reachedWhole_points {t : Table} {w : Whole} (hw : ReachedWhole t w) :
    ∀ p ∈ w.base.2, ∃ s, p = policyOf s := by
  obtain ⟨ns, h, -, rfl⟩ := hw
  refine baseRecord_inv (Q := fun p => ∃ s, p = policyOf s) (fun s => ⟨s, rfl⟩) h _ ?_
  intro p hp
  have hp' : p ∈ [policyOf ({ line := .base } : State)] := hp
  exact ⟨_, List.mem_singleton.mp hp'⟩

theorem at_point {b : BaseRecord} {Q : Policy → Prop} (h : ∀ p ∈ b, Q p) (h0 : Q {})
    (n : Nat) : Q (b.at n) := by
  unfold BaseRecord.at
  rw [List.getD_eq_getElem?_getD]
  cases hg : b[min n (b.length - 1)]? with
  | none => exact h0
  | some p => exact h p (List.mem_of_getElem? hg)

theorem policyOf_makers (s : State) :
    ∀ m ∈ (policyOf s).makers, m.2.1 = .person m.2.2 ∨ ∃ n, m.2.1 = .agent n := by
  intro m hm
  simp only [policyOf, List.mem_append, List.mem_filterMap] at hm
  rcases hm with ⟨it, -, hit⟩ | ⟨it, -, hit⟩
  · split at hit
    · cases hit; exact Or.inl rfl
    · cases hit
  · split at hit
    · cases hit; exact Or.inr ⟨_, rfl⟩
    · cases hit

theorem makers_of_reachedWhole {t : Table} {w : Whole} (hw : ReachedWhole t w) (n : Nat) :
    ∀ m ∈ (w.base.2.at n).makers, m.2.1 = .person m.2.2 ∨ ∃ k, m.2.1 = .agent k :=
  at_point (Q := fun p => ∀ m ∈ p.makers, m.2.1 = .person m.2.2 ∨ ∃ k, m.2.1 = .agent k)
    (fun p hp => by
      obtain ⟨s, rfl⟩ := reachedWhole_points hw p hp
      exact policyOf_makers s)
    (fun m hm => by
      have h' : m ∈ ([] : List (Id × Party × Nat)) := hm
      cases h') n

theorem makers_of_reached {t : Table} {b : BaseRecord} {l : Line}
    (h : ReachedBase t b l ∨ ReachedLane t b l) (n : Nat) :
    ∀ m ∈ (b.at n).makers, m.2.1 = .person m.2.2 ∨ ∃ k, m.2.1 = .agent k := by
  rcases h with ⟨w, hw, he⟩ | ⟨w, _, hw, rfl, -⟩
  · have hb : w.base.2 = b := by rw [he]
    subst hb
    exact makers_of_reachedWhole hw n
  · exact makers_of_reachedWhole hw n

/-! ## A line with nothing in it (Ed3 `Stuck_Proofs.lean`, mended for the line) -/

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

theorem not_inBase_lane (n : Nat) : inBase Table.v5 [] (.lane n) = false := by
  simp [inBase, isBase]

theorem start_nil_false {a : Act} {sent : List Sent} {ended : List Id} {now : Stamp}
    {si : SignIns} {st : Start} {n : Nat}
    (h : startBacked Table.v5 a [] sent ended now si st [] [] (.lane n) = true)
    (hk1 : st.kind ≠ .lane) (hk2 : st.kind ≠ .ownerState) (hk3 : st.kind ≠ .ownership)
    (hk4 : st.kind ≠ .hold) : False := by
  have hs := startBacked_starterOk h
  have hb := (startBacked_iff.mp h).1
  rcases starter_class st.kind with h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1
  · exact hk1 h1
  · exact hk2 h1
  · exact hk3 h1
  · exact hk4 h1
  · rw [h1, not_inBase_lane] at hb; simp at hb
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
  · simp only [starterOk, h1] at hs
    simp [ownsNow, stood, find] at hs
  · simp only [starterOk, h1] at hs
    simp [ownsNow, stood, find, voiceLentBy, ownerState] at hs

theorem lane_of_ownerState {a : Act} {sent : List Sent} {ended : List Id} {now : Stamp}
    {si : SignIns} {st : Start} {n : Nat}
    (h : startBacked Table.v5 a [] sent ended now si st [] [] (.lane n) = true)
    (hk : st.kind = .ownerState) (hsi : si.deployOpen = false) :
    ∃ x ∈ a.starts, x.kind = .lane := by
  have hs := startBacked_starterOk h
  have hc : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .winning := by
    rw [hk]; rfl
  rw [starterOk_winning hc] at hs
  have hfs : firstSeat si a [] = false := by simp [firstSeat, hsi]
  simp only [hfs, Bool.or_false, Bool.or_eq_true, Bool.and_eq_true, tBacked, ownerState] at hs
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

theorem lane_exists {a : Act} {sent : List Sent} {ended : List Id} {now : Stamp}
    {si : SignIns} {n : Nat}
    (h : ∀ st ∈ a.starts, startBacked Table.v5 a [] sent ended now si st [] [] (.lane n) = true)
    (hsi : si.deployOpen = false)
    {st0 : Start} (hst0 : st0 ∈ a.starts) : ∃ x ∈ a.starts, x.kind = .lane := by
  by_cases h1 : st0.kind = .lane
  · exact ⟨st0, hst0, h1⟩
  by_cases h2 : st0.kind = .ownerState
  · exact lane_of_ownerState (h _ hst0) h2 hsi
  by_cases h3 : st0.kind = .ownership
  · have hs := startBacked_starterOk (h _ hst0)
    have hc : codeStarter Table.v5 st0.kind (Table.v5.entry st0.kind).startedBy = .ownerAct := by
      rw [h3]; rfl
    simp only [starterOk, hc] at hs
    cases hh : startsState a with
    | none => rw [hh] at hs; simp at hs
    | some os =>
      obtain ⟨x, hx, hxk⟩ := ownerState_of_startsState hh
      exact lane_of_ownerState (h _ hx) hxk hsi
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
    · refine Or.inr ⟨List.contains_iff_mem.mp h5, fun n hn => ?_⟩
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
  obtain ⟨n, hs⟩ := hs
  rw [hs] at hj ⊢
  have hL := judge_taken_live hj
  have hB := judge_taken_backed hj
  have hR := judge_taken_refusal hj
  have hroots : rootsOf Table.v5 b { line := .lane n } a = [] := by
    simp [rootsOf, draftPairs]
  have hout : outsideOf Table.v5 b { line := .lane n } a = [] := by simp [outsideOf, hroots]
  rw [hout, hroots] at hB
  have hSB : ∀ st ∈ (Table.v5.idsOf a).starts,
      startBacked Table.v5 (Table.v5.idsOf a) [] ({ line := .lane n } : State).sent
        ({ line := .lane n } : State).ended (nowOf Table.v5 { line := .lane n } a)
        (siOf Table.v5 b { line := .lane n } a) st [] [] (.lane n) = true := Backed_starts hB
  unfold refusal at hR
  rw [DStuck.polOf_v5] at hR
  obtain ⟨hcode, hpol, -⟩ := refuser_none_iff.mp hR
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
  have hsi : (siOf Table.v5 b { line := .lane n } a).deployOpen = false := by
    simp [siOf, SignIns.atDeploy, State.deployOpen]
  obtain ⟨x, hx, hxk⟩ := lane_exists hSB hsi hst0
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
  have hnolent : ∀ st ∈ a.starts, st.kind ≠ .lent := by
    intro st hst hk
    obtain ⟨i, hi⟩ := D_Owners_Part3.madeStarts_mem a.id st 0 a.starts hst
    have hi' : ({ st with id := i } : Start) ∈ (Table.v5.idsOf a).starts := by
      rw [idsOf_starts_v5]; exact hi
    have hk' : ({ st with id := i } : Start).kind = .lent := hk
    exact start_nil_false (hSB _ hi') (by rw [hk']; decide) (by rw [hk']; decide)
      (by rw [hk']; decide) (by rw [hk']; decide)
  have hopen : openFor Table.v5 ({ line := .lane n } : State) = .unmade := by
    simp [openFor, DStuck.v5_lanesAreMade, unmade]
  have hany : (Table.v5.idsOf a).starts.any (fun st => st.kind == .lane) = true :=
    List.any_eq_true.mpr ⟨x, hx, by simp [hxk]⟩
  have hmay : mayMake ((policyFor b { line := .lane n } a).atDeploy { line := .lane n })
      (Table.v5.idsOf a) = true := by
    simpa [policyObjects, hopen, hany] using hpol
  refine ⟨hone, hnolent, ?_⟩
  intro os hos seat hseat
  have hos' : os ∈ statesOf (Table.v5.idsOf a) := by rw [statesOf_idsOf]; exact hos
  obtain ⟨h1, h2, h3⟩ := mayMake_seat hmay hos' hseat
  rw [idsOf_sender] at h1
  rw [DStuck.atD_signedIn] at h2
  rw [DStuck.atD_lanesByRight, DStuck.atD_makers] at h3
  rw [DStuck.atD_makers] at h1
  refine ⟨h2, ?_, h3⟩
  rcases h1 with h1 | ⟨h1, hag⟩
  · exact Or.inl h1
  · obtain ⟨m, hm', hme⟩ := List.mem_map.mp h1
    have hinv := makers_of_reached hreach
      (judgingPoint .v3 ({ line := .lane n } : State) a).base m hm'
    have e1 : m.2.1 = a.sender.who := congrArg Prod.fst hme
    have e2 : m.2.2 = seat.person := congrArg Prod.snd hme
    rcases hinv with hp | ⟨k, hk'⟩
    · left; rw [← e1, hp, e2]
    · right
      have hsn : a.sender.who = .agent k := by rw [← e1, hk']
      exact ⟨k, hsn, by rw [← hk', e1]; exact h1, hag k hsn⟩

end Machine.Proofs.Ed4.D_Owners_Part32
