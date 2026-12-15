import Machine.Contract
import Machine.Laws.D_Owners
import Machine.LawsPairs.D_Owners
import Machine.Proofs.Ed3.Reached_Proofs

/-!
# D. Owners, part 1 (laws 16, 17, 18, 53): the proofs (run 4, stage 3, step 4, tier 1)

Of the frozen core `af839ec6`, through `Machine.Contract` where it carries a
step (`judge_taken_backed`, `judge_taken_refusal`, `refuser_none_iff`,
`startBacked_starterOk`, `starterOk_winning`, `endBacked_iff`,
`Line.step_state`, `reached_of_step`). No `sorry`, no `native_decide`, no
axiom of ours.
-/

namespace Machine.Proofs.Ed3.D_Owners_Part1

open Machine Machine.Contract Machine.Laws

/-! ## What the gate's ids leave alone -/

theorem mem_madeStarts (x : ActId) : ∀ (n : Nat) (l : List Start) (st' : Start),
    st' ∈ madeStarts x n l → ∃ st ∈ l, st'.kind = st.kind ∧ st'.payload = st.payload ∧
      st'.holder = st.holder := by
  intro n l
  induction l generalizing n with
  | nil => intro st' h; cases h
  | cons st rest ih =>
    intro st' h
    simp only [madeStarts, List.mem_cons] at h
    rcases h with rfl | h
    · exact ⟨st, List.mem_cons_self .., rfl, rfl, rfl⟩
    · obtain ⟨s2, hs2, h2⟩ := ih (n + 1) st' h
      exact ⟨s2, List.mem_cons_of_mem _ hs2, h2⟩

theorem mem_idsOf_starts (t : Table) (a : Act) : ∀ st' ∈ (t.idsOf a).starts,
    ∃ st ∈ a.starts, st'.kind = st.kind ∧ st'.payload = st.payload ∧ st'.holder = st.holder := by
  intro st' h
  unfold Table.idsOf at h
  split at h
  · exact mem_madeStarts _ _ _ _ h
  · exact ⟨st', h, rfl, rfl, rfl⟩

theorem madeStarts_filterMap {α : Type} (f : Start → Option α)
    (hf : ∀ st (i : Id), f { st with id := i } = f st)
    (x : ActId) (n : Nat) (l : List Start) : (madeStarts x n l).filterMap f = l.filterMap f := by
  induction l generalizing n with
  | nil => rfl
  | cons st rest ih => simp only [madeStarts, List.filterMap_cons, hf, ih]

theorem statesOf_idsOf (t : Table) (a : Act) : statesOf (t.idsOf a) = statesOf a := by
  unfold Table.idsOf
  split
  · unfold statesOf
    exact madeStarts_filterMap _ (fun _ _ => rfl) _ _ _
  · rfl

/-! ## What a taken act adds to the owner state -/

def decor (a : Act) (now : Stamp) (root : Party) (st : Start) : Item :=
  { st with place := a.place, stamp := now, root := root,
            giver := if isPermission st.kind then some a.sender.who else none,
            givenFrom := if isPermission st.kind && !st.hangs then st.src else none,
            lentFrom := if isPermission st.kind && st.hangs then st.src else none }

theorem take_started' (s : State) (a : Act) (now : Stamp) (root : Party) :
    (s.take a now root).started = s.started ++ a.starts.map (decor a now root) := rfl

theorem ownerState_take (s : State) (a : Act) (now : Stamp) (root : Party) :
    ownerState (s.take a now root).started =
      match (a.starts.filter (fun st => st.kind == .ownerState)).getLast? with
      | some st => (match st.payload with
                    | .body (.owners os) => some (st.id, os)
                    | _ => none)
      | none => ownerState s.started := by
  unfold ownerState
  rw [take_started', List.filter_append, List.filter_map]
  have hp : ((fun it : Item => it.kind == .ownerState) ∘ decor a now root) =
      (fun st : Start => st.kind == .ownerState) := rfl
  rw [hp, List.getLast?_append, List.getLast?_map]
  cases hL : (a.starts.filter (fun st => st.kind == .ownerState)).getLast? with
  | none => simp
  | some st => simp [decor]; rfl

theorem ownerState_take_of_none {s : State} {a : Act} {now : Stamp} {root : Party}
    (h : ∀ st ∈ a.starts, st.kind ≠ .ownerState) :
    ownerState (s.take a now root).started = ownerState s.started := by
  rw [ownerState_take]
  have : a.starts.filter (fun st => st.kind == .ownerState) = [] := by
    rw [List.filter_eq_nil_iff]
    intro st hst; simpa using h st hst
  rw [this]; rfl

theorem ownerState_take_of_some {s : State} {a : Act} {now : Stamp} {root : Party}
    (h : ∃ st ∈ a.starts, st.kind = .ownerState) :
    ∃ st ∈ a.starts, st.kind = .ownerState ∧
      ownerState (s.take a now root).started = (match st.payload with
                    | .body (.owners os) => some (st.id, os)
                    | _ => none) := by
  rw [ownerState_take]
  obtain ⟨st0, h0, hk0⟩ := h
  cases hL : (a.starts.filter (fun st => st.kind == .ownerState)).getLast? with
  | none =>
    exfalso
    have : st0 ∈ a.starts.filter (fun st => st.kind == .ownerState) :=
      List.mem_filter.2 ⟨h0, by simpa using hk0⟩
    have := List.getLast?_eq_none_iff.1 hL
    rw [this] at *
    simp_all
  | some st =>
    have hm := List.mem_of_getLast? hL
    obtain ⟨h1, h2⟩ := List.mem_filter.1 hm
    exact ⟨st, h1, by simpa using h2, rfl⟩

/-! ## Every owner state a taken act starts has an owners body -/

theorem ownerStart_payload {t : Table} {b : BaseRecord} {s : State} {a : Act}
    (hj : judge t b s a = .taken) {st : Start} (hst : st ∈ (t.idsOf a).starts)
    (hk : st.kind = .ownerState) : ∃ os, st.payload = .body (.owners os) := by
  have hb := Backed_starts (judge_taken_backed hj) st hst
  have hp := startBacked_payloadOk hb
  unfold payloadOk at hp
  rw [hk] at hp
  rcases hpl : st.payload with b | ⟨c, u⟩
  · rw [hpl] at hp
    cases b <;> first | exact ⟨_, rfl⟩ | (simp at hp)
  · rw [hpl] at hp; simp at hp

theorem mem_madeStarts' (x : ActId) : ∀ (n : Nat) (l : List Start) (st : Start), st ∈ l →
    ∃ st' ∈ madeStarts x n l, st'.kind = st.kind ∧ st'.payload = st.payload ∧
      st'.holder = st.holder := by
  intro n l
  induction l generalizing n with
  | nil => intro st h; cases h
  | cons s0 rest ih =>
    intro st h
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨{ st with id := ⟨x, n⟩ }, by simp [madeStarts], rfl, rfl, rfl⟩
    · obtain ⟨s2, hs2, h2⟩ := ih (n + 1) st h
      exact ⟨s2, by simp [madeStarts, hs2], h2⟩

theorem mem_idsOf_starts' (t : Table) (a : Act) : ∀ st ∈ a.starts,
    ∃ st' ∈ (t.idsOf a).starts, st'.kind = st.kind ∧ st'.payload = st.payload ∧
      st'.holder = st.holder := by
  intro st h
  unfold Table.idsOf
  split
  · exact mem_madeStarts' _ _ _ _ h
  · exact ⟨st, h, rfl, rfl, rfl⟩

theorem polOf_v5 (b : BaseRecord) (s : State) (a : Act) :
    polOf Table.v5 b s a = policyFor b s a := by
  unfold polOf nowOf policyFor
  rw [judgingPoint_idsOf]; rfl

theorem length_filterMap_owner : ∀ (l : List Start),
    (∀ st ∈ l, st.kind = .ownerState → ∃ os, st.payload = .body (.owners os)) →
    (l.filterMap (fun st => if st.kind == .ownerState then
      (match st.payload with | .body (.owners os) => some os | _ => none) else none)).length =
    (l.filter (fun st => st.kind == .ownerState)).length
  | [], _ => rfl
  | st :: l, h => by
    have ih := length_filterMap_owner l (fun x hx => h x (List.mem_cons_of_mem _ hx))
    by_cases hk : st.kind = .ownerState
    · obtain ⟨os, hos⟩ := h st (List.mem_cons_self ..) hk
      simp [List.filterMap_cons, List.filter_cons, hk, hos]
      simpa using ih
    · simp [List.filterMap_cons, List.filter_cons, hk]
      simpa using ih

/-- Law 17. -/
theorem theOwnerStateIsWhatTheActSays : Machine.Laws.theOwnerStateIsWhatTheActSays := by
  intro b l a os' _ hj hst
  have hst' : statesOf (Table.v5.idsOf a) = [os'] := by rw [statesOf_idsOf]; exact hst
  have hall : ∀ st ∈ (Table.v5.idsOf a).starts, st.kind = .ownerState →
      ∃ os, st.payload = .body (.owners os) := fun st h1 h2 => ownerStart_payload hj h1 h2
  have key : ∀ st ∈ (Table.v5.idsOf a).starts, st.kind = .ownerState →
      st.payload = .body (.owners os') := by
    intro st h1 h2
    obtain ⟨os, hos⟩ := hall st h1 h2
    have : os ∈ statesOf (Table.v5.idsOf a) :=
      List.mem_filterMap.2 ⟨st, h1, by simp [h2, hos]⟩
    rw [hst'] at this
    simp only [List.mem_singleton] at this
    subst this; exact hos
  have hex : ∃ st ∈ (Table.v5.idsOf a).starts, st.kind = .ownerState := by
    have : os' ∈ statesOf (Table.v5.idsOf a) := by rw [hst']; simp
    obtain ⟨st, h1, h2⟩ := List.mem_filterMap.1 this
    refine ⟨st, h1, ?_⟩
    by_cases hk : st.kind = .ownerState
    · exact hk
    · exfalso
      simp [hk] at h2
  obtain ⟨st, h1, h2, h3⟩ := ownerState_take_of_some (s := l.state) (now := judgingPoint Table.v5 l.state a)
    (root := actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents) hex
  rw [step_of_taken hj]
  dsimp only
  rw [h3, key st h1 h2]
  exact ⟨_, rfl⟩

/-- Law 53. -/
theorem onlyItsOwnerTakesAVoiceBack : Machine.Laws.onlyItsOwnerTakesAVoiceBack := by
  intro b l a e it x os _ hos hl hj he hf hk
  have hb := Backed_ends (judge_taken_backed hj) e (by rw [idsOf_ends]; exact he)
  obtain ⟨it', hf', en, hen, hok⟩ := endBacked_iff.mp hb
  rw [hf] at hf'
  cases hf'
  rw [idsOf_sender] at hen
  have hc : codeEnders Table.v5 it a.sender.who = [.holder] := by
    simp [codeEnders, hk]
    decide
  rw [hc] at hen
  simp only [List.mem_singleton] at hen
  subst hen
  simp only [enderOk, Bool.and_eq_true, beq_iff_eq, idsOf_sender] at hok
  exact hok.1

/-- Law 17, the first half: of every table and every state. -/
theorem onlyAnOwnerActChangesTheOwnerState : Machine.Laws.onlyAnOwnerActChangesTheOwnerState := by
  refine ⟨?_, ?_⟩
  · intro t base s a h
    cases hjv : judge t base s a with
    | taken =>
      rw [step_of_taken hjv]
      dsimp only
      apply ownerState_take_of_none
      intro st hst
      obtain ⟨st0, h0, hk, _⟩ := mem_idsOf_starts t a st hst
      rw [hk]; exact h st0 h0
    | refused w => rw [step_of_refused hjv]
  · intro b l a _ hj hne
    by_cases hex : ∃ st ∈ (Table.v5.idsOf a).starts, st.kind = .ownerState
    · obtain ⟨st, hst, hk⟩ := hex
      obtain ⟨os, hos⟩ := ownerStart_payload hj hst hk
      by_cases hu : unmade l.state.started = true
      · exact .inl hu
      · right
        have hu' : unmade l.state.started = false := by simpa using hu
        have hm : makes Table.v5 (Table.v5.idsOf a) l.state.started = false := by
          simp [makes, hu']
        have hm3 : makes .v3 a l.state.started = false := by simp [makes, hu']
        have hso := startBacked_starterOk (Backed_starts (judge_taken_backed hj) st hst)
        have hc : codeStarter Table.v5 st.kind ((Table.v5.entry st.kind).startedBy) = .winning := by
          rw [hk]; rfl
        rw [starterOk_winning hc, hm] at hso
        simp only [Bool.false_and, Bool.or_false] at hso
        have hs : (startsState (Table.v5.idsOf a)).isSome = true := by
          unfold startsState
          rw [List.findSome?_isSome_iff]
          exact ⟨st, hst, by simp [hk, hos]⟩
        obtain ⟨st0, h0, hk0, _⟩ := mem_idsOf_starts Table.v5 a st hst
        refine ⟨?_, ?_⟩
        · simp only [takesT, hm3, Bool.not_false, Bool.and_true, Bool.or_eq_true, List.any_eq_true]
          exact .inl (.inl ⟨st0, h0, by simp [← hk0, hk]⟩)
        · unfold tBacked at hso
          cases ho : ownerState l.state.started with
          | none => simp [ho] at hso
          | some y =>
            refine ⟨y.1, y.2, rfl, ?_⟩
            have hT : Table.v5.tActsOnState = false := rfl
            simp only [ho, hs, hT, Bool.false_or, Bool.or_true, Bool.not_true, Bool.or_false,
              Bool.and_eq_true, List.contains_iff_mem, idsOf_standsOn] at hso
            exact hso.1.1.1
    · exfalso
      apply hne
      rw [step_of_taken hj]
      dsimp only
      apply ownerState_take_of_none
      intro st hst hk
      exact hex ⟨st, hst, hk⟩

/-! ## Law 17: the weights -/

theorem filter_false' {α : Type} (l : List α) : l.filter (fun _ => false) = [] := by
  induction l with
  | nil => rfl
  | cons x r ih => simp [List.filter, ih]

theorem ownerState_deploy (d : Deploy) :
    ownerState d.state.started = some (d.stateId, d.owners) := by
  have h1 : (Kind.signInWay == Kind.ownerState) = false := rfl
  have h2 : (Kind.key == Kind.ownerState) = false := rfl
  have h3 : (Kind.vault == Kind.ownerState) = false := rfl
  have h4 : (Kind.ownership == Kind.ownerState) = false := rfl
  unfold Deploy.state State.base3 ownerState
  simp [List.filter_append, List.filter_map, Item.ownership, Function.comp_def, h1, h2, h3, h4,
    Deploy.owners, filter_false']

/-- Every owner state a taken act starts is lawful (law 17 and 18's weights). -/
theorem taken_lawful {t : Table} (he : t.code.eachStart = true) {b : BaseRecord} {s : State}
    {a : Act} (hj : judge t b s a = .taken) :
    ∀ os ∈ statesOf (t.idsOf a), lawfulState t.code os = true := by
  have hr := judge_taken_refusal hj
  unfold refusal at hr
  have hco := (refuser_none_iff.1 hr).1
  unfold codeObjects at hco
  simp only [he, if_true, Bool.or_eq_false_iff] at hco
  have h4 := hco.1.2
  simpa using h4

theorem everyWeightIsAtLeastOne : Machine.Laws.everyWeightIsAtLeastOne := by
  intro t ht s hs
  have he : t.code.eachStart = true := by
    simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
    rcases ht with rfl | rfl <;> rfl
  refine Machine.Proofs.Ed3.Reached.reached_of_step (t := t)
    (P := fun s => ∀ x os, ownerState s.started = some (x, os) → ∀ seat ∈ os.seats, 1 ≤ seat.weight)
    ?_ ?_ ?_ s hs
  · intro d hd x os h seat hseat
    rw [ownerState_deploy] at h
    simp only [Option.some.injEq, Prod.mk.injEq] at h
    obtain ⟨-, rfl⟩ := h
    simp only [Deploy.ok, Bool.and_eq_true] at hd
    have hm := hd.1.1.2
    unfold OwnerState.meetsLaws17And18 at hm
    simp only [Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at hm
    exact hm.1.1.1.2 seat hseat
  · intro x os h
    have : ownerState ({} : State).started = none := rfl
    rw [this] at h; cases h
  · intro b l a hP x os h seat hseat
    rcases Line.step_state t b l a with hst | ⟨hj, hst⟩
    · rw [hst] at h; exact hP x os h seat hseat
    · rw [hst, ownerState_take] at h
      cases hL : (List.filter (fun st => st.kind == Kind.ownerState) (t.idsOf a).starts).getLast? with
      | none => rw [hL] at h; exact hP x os h seat hseat
      | some st =>
        rw [hL] at h
        have hm := List.mem_of_getLast? hL
        obtain ⟨h1, h2⟩ := List.mem_filter.1 hm
        have hk : st.kind = .ownerState := by simpa using h2
        obtain ⟨os0, hos0⟩ := ownerStart_payload hj h1 hk
        dsimp only at h
        rw [hos0] at h
        simp only [Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨-, rfl⟩ := h
        have hmem : os0 ∈ statesOf (t.idsOf a) :=
          List.mem_filterMap.2 ⟨st, h1, by simp [hk, hos0]⟩
        have hl := taken_lawful he hj os0 hmem
        simp only [lawfulState, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at hl
        exact hl.1.1.1.2 seat hseat

/-! ## Law 16 -/

theorem inBase_openFor {s : State} (h : inBase Table.v5 s.started = true) :
    openFor Table.v5 s = .base := by
  have hl : Table.v5.lanesAreMade = true := rfl
  simp only [inBase, hl, Bool.true_and, Bool.and_eq_true, Bool.not_eq_true'] at h
  obtain ⟨h1, h2⟩ := h
  simp only [openFor, hl, Bool.true_and, h2, Bool.false_eq_true, ite_false, openOf]
  have : s.started.find? (fun it => it.kind == .lane) = none := by
    rw [List.find?_eq_none]
    intro it hit hk
    unfold isBase at h1
    have : s.started.any (fun it => it.kind == .lane) = true := List.any_eq_true.2 ⟨it, hit, hk⟩
    simp [this] at h1
  rw [this]

theorem onlyAPersonIsAnOwner : Machine.Laws.onlyAPersonIsAnOwner := by
  intro b l a _ hj st hst hk
  obtain ⟨st', hst', hk', hp', hh'⟩ := mem_idsOf_starts' Table.v5 a st hst
  have hr := judge_taken_refusal hj
  unfold refusal at hr
  have hco := (refuser_none_iff.1 hr).1
  unfold codeObjects at hco
  have h5 := (Bool.or_eq_false_iff.1 hco).2
  simp only [Bool.not_eq_eq_eq_not, Bool.not_false, List.all_eq_true] at h5
  have h := h5 st' hst'
  rw [hk', hk] at h
  simp only [bne_self_eq_false, Bool.false_or] at h
  rw [hh'] at h
  cases hh : st.holder with
  | person p =>
    rw [hh] at h
    rw [polOf_v5] at h
    simp only [Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', List.contains_iff_mem,
      List.any_eq_true, beq_iff_eq] at h
    refine ⟨p, rfl, h.1, fun hc => ?_⟩
    rcases h.2 with h2 | ⟨k, hkm, hk1⟩
    · exfalso
      rcases hc with hc | ⟨os, hos, hsig⟩
      · have hb := inBase_openFor hc
        rw [hb] at h2
        simp at h2
      · have hE : Table.v5.code.eachStart = true := rfl
        simp only [hE, if_true, Bool.or_eq_false_iff, List.any_eq_false] at h2
        exact h2.2 os (by rw [statesOf_idsOf]; exact hos) hsig
    · exact ⟨k.2, by rw [← hk1]; exact hkm⟩
  | _ => rw [hh] at h; cases h

end Machine.Proofs.Ed3.D_Owners_Part1

/-! ## Law 53: `aVoiceIsUsedUpByTheActItLetsThrough` is false at a reached line

Lane 5 of the pairs (`D4.hO`), then person 1 writes a row into part 5 (taken)
and writes the same row again under another act id: `contentOf` reads an id
made from the act's own id by its index alone (`Id.inAct`), so the two acts
have one content, and the second is answered `.judged .taken` by the line
after the first. A row is no T-act, so no voice lets it through, yet the
statement asks that no act of its content be taken again. Reached lane, not
an unreached state. -/

namespace Machine.Proofs.Ed3.D_Owners_Part1.Voice

open Machine Machine.Laws Machine.LawsPairs.D4

def aV : Act := row (pers 1) 45 S
def cV : Act := row (pers 1) 46 S
def hA : List Act := hO ++ [aV]
def b0 : BaseRecord := (wOf Table.v5 hO).base.2
def lA : Line := lineOf Table.v5 hO

theorem rA : ReachedLane Table.v5 b0 lA :=
  ⟨wOf Table.v5 hO, 5, ⟨dD, [5], hO.map (.lane 5), by decide +kernel, by decide +kernel, rfl⟩, rfl,
    by decide +kernel⟩

theorem rB : ReachedLane Table.v5 b0 (Line.after b0 (lA.step Table.v5 b0 aV) []) :=
  ⟨wOf Table.v5 hA, 5, ⟨dD, [5], hA.map (.lane 5), by decide +kernel, by decide +kernel, rfl⟩,
    by decide +kernel, by decide +kernel⟩

/-- Law 53, C16 as the frozen core mends it: false at a reached lane. -/
theorem aVoiceIsUsedUpByTheActItLetsThrough_false :
    ¬ Machine.Laws.aVoiceIsUsedUpByTheActItLetsThrough := fun h =>
  h b0 lA aV cV [] (Or.inr ⟨rA, by decide +kernel⟩) (by decide +kernel) (Or.inl (by decide))
    (by decide +kernel) (Or.inr ⟨rB, by decide +kernel⟩) (by decide +kernel)

end Machine.Proofs.Ed3.D_Owners_Part1.Voice
