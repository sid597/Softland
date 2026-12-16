import Machine.Contract
import Machine.Reached
import Machine.NextAct
import Machine.Laws.D_Owners
import Machine.Proofs.Ed4.Reached_Proofs
import Machine.Proofs.Ed4.Invariants

namespace Machine.Proofs.Ed4.D_Owners_Part1

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.Reached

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

/-- `policyFor` reads the judging point of `Table.v3`; the two tables agree on it. -/
theorem judgingPoint_v5_v3 (s : State) (a : Act) :
    judgingPoint Table.v5 s a = judgingPoint Table.v3 s a := by
  have e1 : Table.v5.blindAtOwnStamp = false := rfl
  have e2 : Table.v3.blindAtOwnStamp = false := rfl
  simp only [judgingPoint, e1, e2, Bool.false_and, Bool.false_eq_true, ↓reduceIte]

theorem polOf_v5 (b : BaseRecord) (s : State) (a : Act) :
    polOf Table.v5 b s a = (policyFor b s a).atDeploy s := by
  unfold polOf nowOf policyFor
  rw [judgingPoint_idsOf, judgingPoint_v5_v3]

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

/-! ## An invariant of the reached states: an owner state sits on the fixed path -/

theorem placed_kind {t : Table} (hs : (t.entry .ownerState).sits = .fixed) {a : Act}
    {started : List Item} (h : placed t a started = true) {st : Start} (hst : st ∈ a.starts)
    (hk : st.kind = .ownerState) : a.place = .fixed := by
  simp only [placed, Bool.and_eq_true, List.all_eq_true] at h
  have := h.1 st hst
  rw [hk, hs] at this
  cases hp : a.place <;> simp_all [Sits.admits]

theorem ownerState_step (b : BaseRecord) (l : Line) (a : Act)
    (h : ∀ it ∈ l.state.started, it.kind = .ownerState → it.place = .fixed) :
    ∀ it ∈ (l.step Table.v5 b a).state.started, it.kind = .ownerState → it.place = .fixed := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk
    rcases mem_take_started hit with hit | ⟨st, hst, hts, hpl, -, -⟩
    · exact h it hit hk
    · rw [hpl]
      have hpd := Backed_placed (judge_taken_backed hj)
      subst hts
      exact placed_kind rfl hpd hst hk

theorem ownerStatesSitOnTheFixedPath : ∀ s, Reached Table.v5 s →
    ∀ it ∈ s.started, it.kind = .ownerState → it.place = .fixed :=
  reached_of_step (P := fun s => ∀ it ∈ s.started, it.kind = .ownerState → it.place = .fixed)
    (fun it hit => by cases hit) (fun _ it hit => by cases hit)
    (fun b l a h => ownerState_step b l a h)

/-- A line the next act arrives at is reached, and its owner state, if it has one, is
an item of the fixed path. -/
theorem ownerState_fixed {b : BaseRecord} {l : Line} {a : Act} (hn : nextActAt Table.v5 b l a)
    {x : Id} {os : OwnerState} (h : ownerState l.state.started = some (x, os)) :
    ∃ it ∈ l.state.started, it.kind = .ownerState ∧ it.place = .fixed := by
  have hr : Reached Table.v5 l.state := by
    rcases hn with ⟨hr, -⟩ | ⟨hr, -⟩
    · exact ⟨b, l, Or.inl hr, rfl⟩
    · exact ⟨b, l, Or.inr hr, rfl⟩
  unfold ownerState at h
  cases hl : (l.state.started.filter (fun it => it.kind == .ownerState)).getLast? with
  | none => simp [hl] at h
  | some it =>
    have hm := List.mem_of_getLast? hl
    simp only [List.mem_filter, beq_iff_eq] at hm
    exact ⟨it, hm.1, hm.2, ownerStatesSitOnTheFixedPath _ hr it hm.1 hm.2⟩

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
  · intro b l a hn hj hne
    by_cases hex : ∃ st ∈ (Table.v5.idsOf a).starts, st.kind = .ownerState
    · obtain ⟨st, hst, hk⟩ := hex
      obtain ⟨os, hos⟩ := ownerStart_payload hj hst hk
      by_cases hu : unmade l.state.started l.state.line = true
      · exact .inl hu
      · right
        have hu' : unmade l.state.started l.state.line = false := by simpa using hu
        have hm : makes Table.v5 (Table.v5.idsOf a) l.state.started l.state.line = false := by
          simp [makes, hu']
        have hm3 : makes .v3 a l.state.started l.state.line = false := by simp [makes, hu']
        have hso := startBacked_starterOk (Backed_starts (judge_taken_backed hj) st hst)
        have hc : codeStarter Table.v5 st.kind ((Table.v5.entry st.kind).startedBy) = .winning := by
          rw [hk]; rfl
        rw [starterOk_winning hc, hm] at hso
        have hso' : tBacked Table.v5 (Table.v5.idsOf a) l.state.started l.state.sent
            (nowOf Table.v5 l.state a) = true ∨
            firstSeat (siOf Table.v5 b l.state a) (Table.v5.idsOf a) l.state.started = true := by
          simp only [Bool.false_or, Bool.or_eq_true, Bool.and_eq_true] at hso
          rcases hso with h | ⟨⟨h, _⟩, _⟩
          · exact .inl h
          · exact .inr h
        have hs : (startsState (Table.v5.idsOf a)).isSome = true := by
          unfold startsState
          rw [List.findSome?_isSome_iff]
          exact ⟨st, hst, by simp [hk, hos]⟩
        obtain ⟨st0, h0, hk0, _⟩ := mem_idsOf_starts Table.v5 a st hst
        rcases hso' with htb | hfs
        · right
          obtain ⟨sid, os', hown, h1, -⟩ := tBacked_iff.mp htb
          obtain ⟨it, hit, hitk, hitp⟩ := ownerState_fixed hn hown
          have hT : Table.v5.tActsOnState = false := rfl
          refine ⟨?_, sid, os', hown, ?_⟩
          · have hfs0 : firstSeat (({} : SignIns).atDeploy l.state) a l.state.started = false := by
              have hany : l.state.started.any (fun it => it.place == .fixed) = true :=
                List.any_eq_true.2 ⟨it, hit, by simp [hitp]⟩
              simp [firstSeat, hany]
            simp only [takesT, hm3, hfs0, Bool.not_false, Bool.and_true, Bool.or_eq_true,
              List.any_eq_true]
            exact .inl (.inl ⟨st0, h0, by simp [← hk0, hk]⟩)
          · simp only [hs, hT, Bool.false_or, Bool.not_true, Bool.or_false,
              List.contains_iff_mem, idsOf_standsOn] at h1
            exact h1
        · left
          unfold firstSeat at hfs
          simp only [Bool.and_eq_true, Bool.not_eq_true', beq_iff_eq] at hfs
          obtain ⟨⟨⟨⟨⟨hdo, hfo⟩, hnf⟩, -⟩, -⟩, -⟩ := hfs
          refine ⟨hdo, ?_, ?_⟩
          · rw [idsOf_sender] at hfo; exact hfo
          · cases ho : ownerState l.state.started with
            | none => rfl
            | some y =>
              obtain ⟨it, hit, hitk, hitp⟩ := ownerState_fixed hn ho
              simp only [List.any_eq_false] at hnf
              have := hnf it hit
              simp [hitp] at this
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
  refine Machine.Proofs.Ed4.Reached.reached_of_step (t := t)
    (P := fun s => ∀ x os, ownerState s.started = some (x, os) → ∀ seat ∈ os.seats, 1 ≤ seat.weight)
    ?_ ?_ ?_ s hs
  · intro x os h
    have : ownerState ({ line := .base } : State).started = none := rfl
    rw [this] at h; cases h
  · intro n x os h
    have : ownerState ({ line := .lane n } : State).started = none := rfl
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

theorem inBase_openFor {s : State} (h : inBase Table.v5 s.started s.line = true) :
    openFor Table.v5 s = .base := by
  have hl : Table.v5.lanesAreMade = true := rfl
  simp only [inBase, hl, Bool.true_and, Bool.and_eq_true, Bool.not_eq_true'] at h
  obtain ⟨h1, h2⟩ := h
  simp only [openFor, hl, Bool.true_and, h2, Bool.false_eq_true, ite_false, openOf]
  cases hln : s.line with
  | base => rfl
  | lane n => rw [hln] at h1; simp [isBase] at h1
  | notSaid =>
    have : s.started.find? (fun it => it.kind == .lane) = none := by
      rw [List.find?_eq_none]
      intro it hit hk
      rw [hln] at h1
      unfold isBase at h1
      have : s.started.any (fun it => it.kind == .lane) = true := List.any_eq_true.2 ⟨it, hit, hk⟩
      simp [this] at h1
    rw [this]

/-- Law 16, **not closed**: everything but the sender of the first owner's act. The code's
check says the person has signed in, or the lock is open and she is the first owner
(`codeObjects`); the statement adds that the sender is she. That is `hlock`, which holds
when the owner state is the base's first seat (`firstSeat`, the sender is the first
owner) or the act is sent with the deploy's outcome (`Backed_deploy`), and is left open
for the act that is taken by the owners' voices (`tBacked`) and sent through a way or as
a reaction: it needs that the policy at the judging point holds no way while no sign-in
way has been started (the base record against the base's state), and that a reaction
does not send an owner act. Everything else is proved from the contract. -/
theorem onlyAPersonIsAnOwner_of_lock
    (hlock : ∀ (b : BaseRecord) (l : Line) (a : Act) (p : Nat), nextActAt Table.v5 b l a →
      judge Table.v5 b l.state a = .taken → l.state.deployOpen = true →
      l.state.firstOwner = some (.person p) → a.sender.who = .person p) :
    Machine.Laws.onlyAPersonIsAnOwner := by
  intro b l a hn hj st hst hk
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
    refine ⟨p, rfl, ?_, fun hc => ?_⟩
    · rcases h.1 with h1 | ⟨h1, h1'⟩
      · exact .inl h1
      · exact .inr ⟨h1, h1', hlock b l a p hn hj h1 h1'⟩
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


/-! ## from tier 2 of run 4 -/

theorem find_mem' {l : List Item} {e : Id} {it : Item} (h : find l e = some it) : it ∈ l :=
  List.mem_of_find?_eq_some h

/-- The line the next act arrives at is reached. -/
theorem reached_of_next {t : Table} {b : BaseRecord} {l : Line} {a : Act}
    (h : nextActAt t b l a) : Reached t l.state := by
  rcases h with ⟨h, -⟩ | ⟨h, -⟩
  · exact ⟨b, l, .inl h, rfl⟩
  · exact ⟨b, l, .inr h, rfl⟩

/-- An act that starts nothing is read by the gate as sent. -/
theorem idsOf_of_starts_nil (t : Table) (a : Act) (h : a.starts = []) : t.idsOf a = a := by
  unfold Table.idsOf
  split
  · cases a
    simp only at h
    subst h
    rfl
  · rfl

theorem not_unmade_of_ownerState {started : List Item} {x : Id} {os : OwnerState}
    (h : ownerState started = some (x, os)) (ln : LineOf) : unmade started ln = false := by
  unfold ownerState at h
  cases hl : (started.filter (fun it => it.kind == .ownerState)).getLast? with
  | none => simp [hl] at h
  | some it =>
    have hm := List.mem_of_getLast? hl
    simp only [List.mem_filter, beq_iff_eq] at hm
    cases ln <;> simp only [unmade, Bool.not_eq_false', List.any_eq_true, Bool.or_eq_true, beq_iff_eq]
    all_goals exact ⟨it, hm.1, .inr hm.2⟩

/-! ## Law 53: her voice is taken back (contract: yes) -/

/-- A reached base line holds no lane item (law 20): the lane's kind is started only by
the making of a line not made yet, and the base is never one (D1, D2). -/
theorem baseHoldsNoLane : ∀ s, Reached Table.v5 s → s.line = .base →
    ∀ it ∈ s.started, it.kind ≠ .lane :=
  reached_of_step (P := fun s => s.line = .base → ∀ it ∈ s.started, it.kind ≠ .lane)
    (fun _ it hit => by cases hit) (fun _ h => by cases h)
    (fun b l a h hline it hit hk => by
      rw [step_line] at hline
      rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
      · rw [he] at hit; exact h hline it hit hk
      · rw [he] at hit
        rcases mem_take_started hit with hit | ⟨st, hst, hts, -, -, -⟩
        · exact h hline it hit hk
        · subst hts
          have hso := startBacked_starterOk (Backed_starts (judge_taken_backed hj) _ hst)
          have hc : codeStarter Table.v5 it.toStartOf.kind
              (Table.v5.entry it.toStartOf.kind).startedBy = .making := by
            show codeStarter Table.v5 it.kind (Table.v5.entry it.kind).startedBy = .making
            rw [hk]; rfl
          rw [starterOk_making hc] at hso
          simp [makes, unmade, hline] at hso)

theorem line_cases {b : BaseRecord} {l : Line} {a : Act} (hn : nextActAt Table.v5 b l a) :
    l.state.line = .base ∨ ∃ n, l.state.line = .lane n := by
  rcases hn with ⟨h, -⟩ | ⟨h, -⟩
  · exact .inl (aReachedBaseSaysItIsTheBase h)
  · exact .inr (aReachedLaneIsALane h)

/-- Signatures are on, as the judge reads them where `mustSign` holds. -/
theorem signaturesOn_of {b : BaseRecord} {l : Line} {a : Act} (hn : nextActAt Table.v5 b l a)
    {x : Id} {os : OwnerState} (hos : ownerState l.state.started = some (x, os))
    (h : isBase l.state.started l.state.line = true ∨
      (ownerState l.state.started).any (fun x => x.2.signatures) = true) :
    signaturesOn Table.v5 l.state = true := by
  have hr : Reached Table.v5 l.state := reached_of_next hn
  unfold signaturesOn
  rcases h with h | h
  · rcases line_cases hn with hl | ⟨n, hl⟩
    · have hnl := baseHoldsNoLane _ hr hl
      have hun := not_unmade_of_ownerState hos .notSaid
      have hb : isBase l.state.started = true := by
        simp only [isBase, Bool.not_eq_true', List.any_eq_false]
        intro it hit; simpa using hnl it hit
      simp [inBase, hb, hun]
    · rw [hl] at h; simp [isBase] at h
  · simp [h]

theorem herVoiceIsTakenBack : Machine.Laws.herVoiceIsTakenBack := by
  intro b l p v a x os hn hos htb hfv hvk hvpl hvh hst hsw hapl hac has hae haso hdep hway hsig
  have hid : Table.v5.idsOf a = a := idsOf_of_starts_nil _ _ has
  have hvmem := find_mem' hfv
  have hsh := everyItemHasItsShape_v5 l.state (reached_of_next hn) v hvmem
  have hslot : v.slot = none := by
    have e : (Table.v3.entry Kind.voice).lasts = .whileSource := by decide
    simp [Item.shaped, hvk, e] at hsh
    exact hsh.2
  have hne : v.id ∉ l.state.ended := by
    have hcl := hst
    simp [stands, hfv, hslot, chainLive] at hcl
    exact hcl.1
  have hun := not_unmade_of_ownerState hos
  have hsi : siOf Table.v5 b l.state a =
      (policyFor b l.state a).toSignIns.atDeploy l.state := by
    have e : Table.v5.signInAtJudging = true := rfl
    simp only [siOf, nowOf, hid, e, ↓reduceIte, policyFor, judgingPoint_v5_v3]
  -- the end of a voice only takes away: level 0, so a closed lane takes it
  have hlev : ∀ now, levelAt Table.v5 l.state now a = 0 := by
    intro now
    have e : (Table.v5.entry Kind.voice).endLevel = 0 := by decide
    have ef : Kind.voice.endsFreely = true := rfl
    unfold levelAt
    split
    · rfl
    · simp [Act.level, has, hae, endLevel, hfv, hvk, e, ef, maxOf]
  apply judge_taken_iff.2
  refine ⟨?_, ?_, ?_⟩
  · apply refusedLive_eq_false_iff.2
    rw [hid]
    refine ⟨?_, ?_, ?_, ?_⟩
    · simp [liveWith, has, hae, haso, hne, distinct]
      exact ⟨v, hvmem, rfl⟩
    · simp [namesHers, has]
    · simp [haso]
    · intro _ _ e he
      rw [hae] at he
      simp only [List.mem_singleton] at he
      subst he
      simp [hfv, namesSee, hvh, hsw]
  · unfold backedOk
    rw [hid, hsi]
    apply Backed_iff.2
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · simp [placed, has, hae, hfv, hvpl, hapl]
    · simp [hsw]
    · simp [hsw]
    · have hw : a.sender.verifier ∈ (policyFor b l.state a).toSignIns.ways := hway
      simp [hdep, hw, SignIns.atDeploy]
    · cases hm : mustSign Table.v5 a l.state.started l.state.line
      · rfl
      · have hon : signaturesOn Table.v5 l.state = true := by
          simp only [mustSign, hun, Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true,
            Bool.or_eq_true] at hm
          exact signaturesOn_of hn hos hm.2
        obtain ⟨k, hk, hpk⟩ := hsig hon
        simp [signed, hsw, hk, hpk, SignIns.atDeploy]
    · simp [onKeys, hapl]
    · simp [caused, hac, hsw, Party.isReaction]
    · simp [has]
    · simp [has]
    · intro e he
      rw [hae] at he
      simp only [List.mem_singleton] at he
      subst he
      have e1 : (Table.v5.entry Kind.voice).endedBy = [.holder] := by decide
      have e2 : isPiece Table.v5 Kind.voice = false := by decide
      have e3 : Table.v5.tInCode = true := rfl
      simp [endBacked, hfv, codeEnders, e1, e2, e3, hvk, hvh, hsw, hos, htb]
  · unfold refusal
    rw [hid, hlev]
    apply refuser_none_iff.2
    have e1 : Table.v5.code.maxAct = 16 := rfl
    have e2 : Table.v5.code.refuseEmpty = true := rfl
    have e3 : Table.v5.code.eachStart = true := rfl
    refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · simp [codeObjects, has, hae, haso, statesOf, oncePerSlot, e1, e2, e3]
    · simp [policyObjects, has]
    · simp [closeObjects]
    · simp [limitObjects]
    · simp [ruleObjects]


/-! ## Law 53: a voice is used up by the act it lets through (K339, restated)

The statement is the try's restatement (`tries/aVoiceIsUsedUpByTheActItLetsThrough.md`):
said of the voices the act stands on that agree to it. Through the contract
(`Line.step_state`, `Line.answer_taken`, `judge_taken_live`), the invariant
`voicesSlotless` of `Invariants.lean`, and the facts of `usedBy`. -/

theorem step_taken' {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (h : l.answer t base a = .judged .taken) :
    (l.step t base a).state = l.state.take (t.idsOf a) (judgingPoint t l.state a)
      (actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents) := by
  unfold Line.step
  rw [h]
  simp

theorem after_mono (b : BaseRecord) (h : List Act) : ∀ (l : Line),
    (∃ ext, (Line.after b l h).state.started = l.state.started ++ ext) ∧
    (∀ i ∈ l.state.ended, i ∈ (Line.after b l h).state.ended) := by
  induction h with
  | nil => intro l; exact ⟨⟨[], by simp [Line.after]⟩, fun i hi => hi⟩
  | cons x rest ih =>
    intro l
    have hs : Line.after b l (x :: rest) = Line.after b (l.step Table.v5 b x) rest := rfl
    rw [hs]
    obtain ⟨⟨e1, he1⟩, hm⟩ := ih (l.step Table.v5 b x)
    have hsm : (∃ m, (l.step Table.v5 b x).state.started = l.state.started ++ m) ∧
        (∀ i ∈ l.state.ended, i ∈ (l.step Table.v5 b x).state.ended) := by
      rcases Line.step_state Table.v5 b l x with hsame | ⟨_, htk⟩
      · rw [hsame]; exact ⟨⟨[], by simp⟩, fun i hi => hi⟩
      · rw [htk]
        exact ⟨⟨_, rfl⟩, fun i hi => by simp [State.take, hi]⟩
    obtain ⟨⟨m, hm'⟩, hm2⟩ := hsm
    exact ⟨⟨m ++ e1, by rw [he1, hm']; simp⟩, fun i hi => hm _ (hm2 i hi)⟩

theorem find_prefix {L ext : List Item} {i : Id} {v : Item} (h : find L i = some v) :
    find (L ++ ext) i = some v := by
  simp [find, List.find?_append] at h ⊢
  simp [h]

theorem foldl_dedupe (L : List Id) : ∀ (init : List Id) (x : Id),
    x ∈ L.foldl (fun acc i => if acc.contains i then acc else acc ++ [i]) init ↔
      x ∈ init ∨ x ∈ L := by
  induction L with
  | nil => intro init x; simp
  | cons y rest ih =>
    intro init x
    simp only [List.foldl_cons, ih]
    by_cases hy : init.contains y = true
    · have hyi : y ∈ init := by simpa using hy
      simp only [hy, if_true, List.mem_cons]
      constructor
      · rintro (h | h)
        · exact Or.inl h
        · exact Or.inr (Or.inr h)
      · rintro (h | h | h)
        · exact Or.inl h
        · subst h; exact Or.inl hyi
        · exact Or.inr h
    · have hy' : init.contains y = false := by simpa using hy
      simp only [hy', Bool.false_eq_true, if_false, List.mem_append, List.mem_cons,
        List.not_mem_nil, false_or, or_assoc]

/-- The voice a taken act stands on and that agrees to it is used up. -/
theorem voice_used {s : State} {a : Act} {v : Item} {u : Option Id}
    (hf : find s.started v.id = some v) (hk : v.kind = .voice)
    (hp : v.payload = .names (contentOf a) u) (hs : v.id ∈ a.standsOn) :
    v.id ∈ usedBy s a ∨ v.id ∈ a.ends ∨ v.id ∈ s.ended := by
  by_cases h1 : v.id ∈ a.ends
  · exact Or.inr (Or.inl h1)
  by_cases h2 : v.id ∈ s.ended
  · exact Or.inr (Or.inr h2)
  left
  unfold usedBy
  rw [foldl_dedupe]
  right
  simp only [List.mem_filter, List.mem_append]
  refine ⟨Or.inl ?_, by simp [h1, h2]⟩
  refine ⟨hs, ?_⟩
  simp [hf, hk, hp]

theorem aVoiceIsUsedUpByTheActItLetsThrough : Machine.Laws.aVoiceIsUsedUpByTheActItLetsThrough := by
  intro b l a c h hna hans v hv ⟨u, hu⟩ hvc hnc hct
  simp only [citedVoices, List.mem_filter, List.mem_filterMap] at hv
  obtain ⟨⟨i, hi, hfi⟩, hkind⟩ := hv
  have hid : v.id = i := by
    have := List.find?_some hfi
    simpa [find] using this
  have hfv : find l.state.started v.id = some v := by rw [hid]; exact hfi
  have hk : v.kind = .voice := by simpa using hkind
  have hmem : v ∈ l.state.started := (List.mem_of_find?_eq_some hfi)
  have hslv : v.slot = none := voicesSlotless b l a hna v hmem hk
  have hst := step_taken' hans
  have hend : v.id ∈ (l.step Table.v5 b a).state.ended := by
    rw [hst]
    show v.id ∈ l.state.ended ++ (Table.v5.idsOf a).ends ++ usedBy l.state (Table.v5.idsOf a)
    rcases voice_used (a := Table.v5.idsOf a) hfv hk hu
        (by rw [idsOf_standsOn, hid]; exact hi) with h1 | h1 | h1
    · simp [h1]
    · simp [h1]
    · simp [h1]
  obtain ⟨⟨e1, he1⟩, hm⟩ := after_mono b h (l.step Table.v5 b a)
  have hend2 := hm _ hend
  have hfind2 : find (Line.after b (l.step Table.v5 b a) h).state.started v.id = some v := by
    rw [he1]
    have h0 : find (l.step Table.v5 b a).state.started v.id = some v := by
      rw [hst]
      show find (l.state.started ++ _) v.id = some v
      exact find_prefix hfv
    exact find_prefix h0
  have hj := Line.answer_taken hct
  have hlw := judge_taken_live hj
  simp only [liveWith, Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true] at hlw
  have hc := hlw.1.2 v.id (by rw [idsOf_standsOn]; exact hvc)
  rcases hc with hc | hc
  · simp [hfind2] at hc
  · simp only [stands, hfind2, hslv] at hc
    have := hc.1.1
    simp only [Option.isSome_none, Bool.false_eq_true, ↓reduceIte, chainLive, hfind2] at this
    simp [hend2] at this

/-! ## Laws 21, 53: a voice is its owner's own act

Run 4's `D_Owners_Stuck2.lean`, on edition 4: through the contract (`judge_taken_backed`,
`judge_taken_live`, `Backed_starts`, `Backed_iff`, `startBacked_payloadOk`,
`startBacked_shapeOk`, `shapeOk_iff`, `liveWith_iff`, `Line.step_state`) and two invariants of a
reached state, `everyItemHasItsShape_v5` and `statesHoldOwners_reached` (here). -/

theorem v5_voice_lasts : (Table.v5.entry .voice).lasts = .whileSource := rfl
theorem v5_voiceKeepsState : Table.v5.voiceKeepsState = true := rfl
theorem v5_madeIds : Table.v5.madeIds = true := rfl
theorem v3_lent_lasts : (Table.v3.entry .lent).lasts = .whileSource := rfl

theorem find_some {started : List Item} {i : Id} {it : Item} (h : find started i = some it) :
    it ∈ started ∧ it.id = i := by
  unfold find at h
  exact ⟨List.mem_of_find?_eq_some h, by simpa using List.find?_some h⟩

/-- A chain that is live with some fuel is live with more. -/
theorem chainLive_succ (started : List Item) (ended : List Id) :
    ∀ (n : Nat) (i : Id), chainLive started ended n i = true →
      chainLive started ended (n + 1) i = true := by
  intro n
  induction n with
  | zero => intro i h; simp [chainLive] at h
  | succ n ih =>
    intro i h
    rw [chainLive] at h ⊢
    cases hf : find started i with
    | none => rw [hf] at h; simp at h
    | some it =>
      rw [hf] at h
      simp only [Bool.and_eq_true, Bool.or_eq_true] at h ⊢
      refine ⟨h.1, ?_⟩
      rcases h.2 with h2 | h2
      · exact Or.inl h2
      · right
        cases hs : it.src with
        | none => rw [hs] at h2; simp at h2
        | some j => rw [hs] at h2; exact ih j h2

/-- A start of an owner state that `payloadOk` passes holds an owner state. -/
theorem payloadOk_ownerState {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} {ln : LineOf} (hk : st.kind = .ownerState)
    (h : payloadOk t a started ended si st ln = true) : ∃ os, st.payload = .body (.owners os) := by
  cases hp : st.payload with
  | names c u => simp [payloadOk, hk, hp] at h
  | body bd => cases bd <;> simp [payloadOk, hk, hp] at h ⊢

/-- A start of a voice that `payloadOk` passes: it names a content; it is its sender's or lent;
its source is an ownership of its holder that the act stands on, or it is lent; and where voices
are kept with their owner state, it names one. -/
theorem payloadOk_voice {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} {ln : LineOf} (hk : st.kind = .voice)
    (h : payloadOk t a started ended si st ln = true) :
    ∃ c under, st.payload = .names c under ∧
      (st.holder == a.sender.who || voiceLentBy a started st) = true ∧
      (st.src.bind (find started)).any (fun it =>
        it.kind == .ownership && it.holder == st.holder &&
          (a.standsOn.contains it.id || voiceLentBy a started st)) = true ∧
      (!t.voiceKeepsState ||
        under.any (fun u => (find started u).any (fun x => x.kind == .ownerState))) = true := by
  cases hp : st.payload with
  | body bd => cases bd <;> simp [payloadOk, hk, hp] at h
  | names c u =>
    simp only [payloadOk, hk, hp, Bool.and_eq_true] at h
    exact ⟨c, u, rfl, h.1.1.1, h.1.1.2, h.1.2⟩

/-- A shaped item that is lent sits in no slot. -/
theorem slot_none_of_lent {it : Item} (h : it.shaped = true) (hk : it.kind = .lent) :
    it.slot = none := by
  unfold Item.shaped at h
  rw [hk, v3_lent_lasts] at h
  simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at h
  exact h.2

/-- A shaped ownership sits in no slot. -/
theorem slot_none_of_ownership {it : Item} (h : it.shaped = true) (hk : it.kind = .ownership) :
    it.slot = none := by
  have e1 : (Table.v3.entry .ownership).lasts ≠ .whileSource := by decide
  have e2 : (Table.v3.entry .ownership).lasts ≠ .untilReplaced := by decide
  unfold Item.shaped at h
  rw [hk] at h
  split at h
  · rename_i heq; exact absurd heq e1
  · rename_i heq; exact absurd heq e2
  · simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at h
    exact h.2

theorem mem_madeStartsId {x : ActId} :
    ∀ (n : Nat) (sts : List Start) (st : Start), st ∈ sts →
      ∃ i, ({ st with id := ⟨x, i⟩ } : Start) ∈ madeStarts x n sts
  | _, [], _, h => by cases h
  | n, s :: rest, st, h => by
    rcases List.mem_cons.mp h with rfl | h
    · exact ⟨n, by simp [madeStarts]⟩
    · obtain ⟨i, hi⟩ := mem_madeStartsId (x := x) (n + 1) rest st h
      exact ⟨i, by simp only [madeStarts]; exact List.mem_cons_of_mem _ hi⟩

theorem mem_idsOfId {a : Act} {st : Start} (h : st ∈ a.starts) :
    ∃ i, ({ st with id := ⟨a.id, i⟩ } : Start) ∈ (Table.v5.idsOf a).starts := by
  obtain ⟨i, hi⟩ := mem_madeStartsId (x := a.id) 0 a.starts st h
  exact ⟨i, by simpa [Table.idsOf, v5_madeIds] using hi⟩

theorem madeStarts_len (x : ActId) :
    ∀ (n : Nat) (l : List Start), (madeStarts x n l).length = l.length
  | _, [] => rfl
  | n, _ :: rest => by simp [madeStarts, madeStarts_len x (n + 1) rest]

theorem idsOf_starts_len (a : Act) : (Table.v5.idsOf a).starts.length = a.starts.length := by
  simp [Table.idsOf, v5_madeIds, madeStarts_len]

/-- **C18** through the contract (`Backed_iff`'s eighth conjunct): a taken act that starts a
voice starts it alone and ends nothing. -/
theorem voice_alone {b : BaseRecord} {s : State} {a : Act} (hj : judge Table.v5 b s a = .taken)
    {st : Start} (hst : st ∈ a.starts) (hk : st.kind = .voice) :
    a.starts = [st] ∧ a.ends = [] := by
  obtain ⟨-, -, -, -, -, -, -, hC18, -, -⟩ := Backed_iff.mp (judge_taken_backed hj)
  obtain ⟨i, hi⟩ := mem_idsOfId hst
  have hany : (Table.v5.idsOf a).starts.any (·.kind == .voice) = true :=
    List.any_eq_true.mpr ⟨_, hi, by simp [hk]⟩
  rw [hany] at hC18
  simp only [Bool.not_true, Bool.false_or, Bool.and_eq_true, beq_iff_eq] at hC18
  obtain ⟨hlen, hends⟩ := hC18
  rw [idsOf_starts_len] at hlen
  rw [idsOf_ends] at hends
  refine ⟨?_, List.isEmpty_iff.mp hends⟩
  cases hs : a.starts with
  | nil => rw [hs] at hst; cases hst
  | cons x xs =>
    cases xs with
    | nil => rw [hs] at hst; rw [List.mem_singleton.mp hst]
    | cons y ys => rw [hs] at hlen; simp at hlen

/-- Every item of kind owner state holds an owner state as its payload. -/
def statesHoldOwners (s : State) : Prop :=
  ∀ it ∈ s.started, it.kind = .ownerState → ∃ os, it.payload = .body (.owners os)

theorem statesHoldOwners_step (t : Table) (b : BaseRecord) (l : Line) (a : Act)
    (h : statesHoldOwners l.state) : statesHoldOwners (l.step t b a).state := by
  rcases Line.step_state t b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk
    rcases mem_take_started hit with hit | ⟨st, hst, hts, -, -, -⟩
    · exact h it hit hk
    · have hp := startBacked_payloadOk (Backed_starts (judge_taken_backed hj) st hst)
      subst hts
      exact payloadOk_ownerState hk hp

/-- Of every table: in a reached state every owner-state item holds an owner state. -/
theorem statesHoldOwners_reached (t : Table) : ∀ s, Reached t s → statesHoldOwners s :=
  reached_of_step (P := statesHoldOwners)
    (fun it hit => by cases hit)
    (fun _ it hit => by cases hit)
    (statesHoldOwners_step t)

/-- Where every owner-state item holds an owner state, a line with such an item has an owner
state. -/
theorem ownerState_of_mem {started : List Item}
    (hP : ∀ it ∈ started, it.kind = .ownerState → ∃ os, it.payload = .body (.owners os))
    {x : Item} (hx : x ∈ started) (hk : x.kind = .ownerState) :
    ∃ y os, ownerState started = some (y, os) := by
  unfold ownerState
  cases hl : (started.filter (fun it => it.kind == .ownerState)).getLast? with
  | none =>
    have hin : x ∈ started.filter (fun it => it.kind == .ownerState) :=
      List.mem_filter.mpr ⟨hx, by simp [hk]⟩
    rw [List.getLast?_eq_none_iff] at hl
    rw [hl] at hin
    cases hin
  | some it =>
    have hmem := List.mem_of_getLast? hl
    rw [List.mem_filter] at hmem
    have hk' : it.kind = .ownerState := by simpa using hmem.2
    obtain ⟨os, hos⟩ := hP it hmem.1 hk'
    exact ⟨it.id, os, by simp [hos]⟩

/-- The heart of it, of any act that is live and whose voice start `payloadOk` passes, in a state
whose items are shaped: the voice's source is a live ownership of its holder; where the owner
state says a voice cannot be lent, its sender is that holder and stands on the ownership. -/
theorem voice_core {a' : Act} {started : List Item} {ended : List Id} {outside : List Id}
    {st' : Start} {y0 : Id} {os : OwnerState}
    (hshape : ∀ it ∈ started, it.shaped = true)
    (hos : ownerState started = some (y0, os))
    (hstand : ∀ i ∈ a'.standsOn,
      (outside.contains i && (find started i).isNone) = true ∨
      (stands started ended i && !(find started i).any (·.kind == .row) &&
        (find started i).all (fun it =>
          it.holder == a'.sender.who || it.holder == .everyone || it.kind == .ownerState ||
            it.kind == .voice)) = true)
    (hwho : (st'.holder == a'.sender.who || voiceLentBy a' started st') = true)
    (hsrc : (st'.src.bind (find started)).any (fun it =>
        it.kind == .ownership && it.holder == st'.holder &&
          (a'.standsOn.contains it.id || voiceLentBy a' started st')) = true) :
    ∃ o ∈ started, st'.src = some o.id ∧ o.kind = .ownership ∧ st'.holder = o.holder ∧
      stands started ended o.id = true ∧
      (os.voiceLent = false → a'.sender.who = o.holder ∧ o.id ∈ a'.standsOn) := by
  cases hs : st'.src with
  | none => simp [hs] at hsrc
  | some j =>
    cases hfj : find started j with
    | none => simp [hs, hfj] at hsrc
    | some o =>
      obtain ⟨hom, hoid⟩ := find_some hfj
      have h3 : o.kind = .ownership ∧ o.holder = st'.holder ∧
          (o.id ∈ a'.standsOn ∨ voiceLentBy a' started st' = true) := by
        simpa [hs, hfj, and_assoc] using hsrc
      obtain ⟨hok, hoh, hor⟩ := h3
      have hfo : find started o.id = some o := by rw [hoid]; exact hfj
      have hoslot := slot_none_of_ownership (hshape o hom) hok
      have hdirect : o.id ∈ a'.standsOn → stands started ended o.id = true := by
        intro hin
        rcases hstand _ hin with h | h
        · simp [hfo] at h
        · simp only [Bool.and_eq_true] at h; exact h.1.1
      have hlent : voiceLentBy a' started st' = true → stands started ended o.id = true := by
        intro hv
        unfold voiceLentBy at hv
        simp only [Bool.and_eq_true, List.any_eq_true] at hv
        obtain ⟨-, lt, hlt, hl3⟩ := hv
        simp only [beq_iff_eq] at hl3
        obtain ⟨⟨hlk, hlh⟩, hlsrc⟩ := hl3
        unfold stood at hlt
        rw [List.mem_filter, List.mem_filterMap] at hlt
        obtain ⟨⟨i, hiin, hfi⟩, -⟩ := hlt
        obtain ⟨hlm, -⟩ := find_some hfi
        have hlslot := slot_none_of_lent (hshape lt hlm) hlk
        have hsi : stands started ended i = true := by
          rcases hstand i hiin with h | h
          · simp [hfi] at h
          · simp only [Bool.and_eq_true] at h; exact h.1.1
        unfold stands at hsi ⊢
        rw [hfi] at hsi
        rw [hfo]
        simp only [hlslot, hoslot, Option.isSome_none, Bool.false_eq_true, ↓reduceIte] at hsi ⊢
        rw [chainLive, hfi] at hsi
        have hsrcj : lt.src = some j := by rw [hlsrc, hs]
        simp only [hlh, hsrcj, Bool.and_eq_true, Bool.not_true, Bool.false_or] at hsi
        rw [hoid]
        exact chainLive_succ started ended _ j hsi.2
      refine ⟨o, hom, by rw [hoid], hok, hoh.symm, ?_, ?_⟩
      · rcases hor with h | h
        · exact hdirect h
        · exact hlent h
      · intro hvl
        have hnl : voiceLentBy a' started st' = false := by simp [voiceLentBy, hos, hvl]
        rw [hnl] at hwho hor
        simp at hwho hor
        exact ⟨by rw [← hwho, hoh], hor⟩

theorem aVoiceIsItsOwnersOwnAct : Machine.Laws.aVoiceIsItsOwnersOwnAct := by
  intro b l a hnext hj st hst hk
  have hreach : Reached Table.v5 l.state := reached_of_next hnext
  have hP := statesHoldOwners_reached Table.v5 l.state hreach
  have hshape := everyItemHasItsShape_v5 l.state hreach
  obtain ⟨hone, hends⟩ := voice_alone hj hst hk
  refine ⟨hone, hends, ?_⟩
  obtain ⟨i, hi⟩ := mem_idsOfId hst
  have hsb := Backed_starts (judge_taken_backed hj) _ hi
  have hlive := judge_taken_live hj
  have hshp := shapeOk_iff.mp (startBacked_shapeOk hsb)
  have hlasts : (Table.v5.entry ({ st with id := ⟨a.id, i⟩ } : Start).kind).lasts =
      .whileSource := by
    show (Table.v5.entry st.kind).lasts = _
    rw [hk]; rfl
  obtain ⟨c, u, hpay, hwho, hsrc, hunder⟩ :=
    payloadOk_voice (st := ({ st with id := ⟨a.id, i⟩ } : Start)) hk (startBacked_payloadOk hsb)
  rw [v5_voiceKeepsState] at hunder
  cases u with
  | none => simp at hunder
  | some y =>
    cases hfy : find l.state.started y with
    | none => simp [hfy] at hunder
    | some xit =>
      have hxk : xit.kind = .ownerState := by simpa [hfy] using hunder
      obtain ⟨hxm, hxid⟩ := find_some hfy
      obtain ⟨y0, os, hos⟩ := ownerState_of_mem hP hxm hxk
      obtain ⟨o, hom, h1, h2, h3, h4, h5⟩ :=
        voice_core hshape hos (liveWith_iff.mp hlive).2.2.2.1 hwho hsrc
      refine ⟨y0, os, hos, ?_, ⟨o, hom, h1, h2, h3, h4, ?_⟩, c, y, hpay, xit, hxm, hxid, hxk⟩
      · rcases hshp with h | h | h
        · exact h.2.1
        · exact absurd (hlasts.symm.trans h.1) (by decide)
        · exact absurd hlasts h.1
      · intro hvl
        simpa [idsOf_sender, idsOf_standsOn] using h5 hvl

end Machine.Proofs.Ed4.D_Owners_Part1
