import Machine.Proofs.Ed3.A_Record_Proofs

/-!
# A. The record (laws 1 to 4): the proofs after neon (run 4, stage 3)

Only `aVerdictReadsOnlyThePersonsItNames`, of the frozen core `af839ec6`,
with `Policy.sameByLaw3 s a` reading the state (after neon's break 12): the
sender's rights to make lanes are asked only where `Act.readsItsMakers s a`
holds. Tier 2's proof (`A_Record_Proofs2.lean`) is copied and mended in
`sameByLaw3_idsOf` and `draft_congr`: the core's `draftPairs` reads the
sender's makers only when the first owner state's holder is the sender
agent, and there `readsItsMakers` holds.
Through the contract: `judge_eq` splits the judge into `refusedLive`,
`backedOk` and `refusal`, each read of the base through `polOf`, `siOf` and
`rootsOf`; `Backed_placed` gives `placed`. Run 3's congruences
(`Proofs/Laws/A_Record_Proofs3.lean`, `4`) are copied and mended.

On the frozen core the reached-lane hypothesis is not needed: `placed` no
longer lets a voice, an ownership or a lane hang at a part (only a lend or a
release hangs), so run 3's invariant (`NoOwnPart`) has no work to do.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.A_Record3

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed3.A_Record

/-! ## Filters -/

theorem contains_of_filter' {α : Type} [BEq α] [LawfulBEq α] {p : α → Bool} {l l' : List α}
    (h : l.filter p = l'.filter p) {x : α} (hx : p x = true) :
    l.contains x = l'.contains x := by
  have e : ∀ m : List α, m.contains x = (m.filter p).contains x := by
    intro m
    rw [Bool.eq_iff_iff]
    simp only [List.contains_iff_mem, List.mem_filter]
    exact ⟨fun h => ⟨h, hx⟩, fun h => h.1⟩
  rw [e l, e l', h]

theorem any_of_filter' {α : Type} {p q : α → Bool} {l l' : List α}
    (hq : ∀ x, q x = true → p x = true) (h : l.filter p = l'.filter p) :
    l.any q = l'.any q := by
  have e : ∀ m : List α, m.any q = (m.filter p).any q := by
    intro m
    rw [Bool.eq_iff_iff]
    simp only [List.any_eq_true, List.mem_filter]
    constructor
    · rintro ⟨x, hx, hqx⟩; exact ⟨x, ⟨hx, hq x hqx⟩, hqx⟩
    · rintro ⟨x, ⟨hx, _⟩, hqx⟩; exact ⟨x, hx, hqx⟩
  rw [e l, e l', h]

theorem mapContains_of_filter {α β : Type} [BEq β] [LawfulBEq β] {p : α → Bool} {f : α → β}
    {l l' : List α} {y : β} (hp : ∀ x, f x = y → p x = true) (h : l.filter p = l'.filter p) :
    (l.map f).contains y = (l'.map f).contains y := by
  have e : ∀ m : List α, (m.map f).contains y = ((m.filter p).map f).contains y := by
    intro m
    rw [Bool.eq_iff_iff]
    simp only [List.contains_iff_mem, List.mem_map, List.mem_filter]
    constructor
    · rintro ⟨x, hx, hxe⟩; exact ⟨x, ⟨hx, hp x hxe⟩, hxe⟩
    · rintro ⟨x, ⟨hx, _⟩, hxe⟩; exact ⟨x, hx, hxe⟩
  rw [e l, e l', h]

theorem find_of_filter {α : Type} {p : α → Bool} {l l' : List α}
    (h : l.filter p = l'.filter p) : l.find? p = l'.find? p := by
  have e : ∀ m : List α, m.find? p = (m.filter p).head? := by
    intro m
    induction m with
    | nil => rfl
    | cons x xs ih =>
      cases hx : p x <;>
        simp only [List.find?_cons, List.filter_cons, hx, Bool.false_eq_true, ↓reduceIte,
          List.head?_cons, ih]
  rw [e l, e l', h]

/-! ## The act as the gate reads it says the same persons and agents -/

theorem madeStarts_filterMap {β : Type} (f : Start → Option β)
    (hf : ∀ st j, f { st with id := j } = f st) (x : ActId) :
    ∀ (l : List Start) (i : Nat), (madeStarts x i l).filterMap f = l.filterMap f := by
  intro l
  induction l with
  | nil => intro i; rfl
  | cons st rest ih =>
    intro i
    simp only [madeStarts, List.filterMap_cons, hf, ih]

theorem idsOf_starts_v5 (a : Act) : (Table.v5.idsOf a).starts = madeStarts a.id 0 a.starts := rfl

theorem statesOf_idsOf (a : Act) : statesOf (Table.v5.idsOf a) = statesOf a := by
  unfold statesOf
  rw [idsOf_starts_v5]
  exact madeStarts_filterMap _ (fun _ _ => rfl) _ _ _

theorem persons_idsOf (a : Act) : Act.persons (Table.v5.idsOf a) = Act.persons a := by
  unfold Act.persons
  rw [statesOf_idsOf, idsOf_sender, idsOf_starts_v5,
    madeStarts_filterMap _ (fun _ _ => rfl)]

theorem agentsNamed_idsOf (a : Act) : Act.agentsNamed (Table.v5.idsOf a) = Act.agentsNamed a := by
  unfold Act.agentsNamed
  rw [idsOf_sender, idsOf_starts_v5, madeStarts_filterMap _ (fun _ _ => rfl)]

theorem readsItsMakers_idsOf (s : State) (a : Act) :
    Act.readsItsMakers s (Table.v5.idsOf a) = Act.readsItsMakers s a := by
  unfold Act.readsItsMakers
  rw [idsOf_place, idsOf_sender]

theorem sameByLaw3_idsOf {s : State} {a : Act} {x y : Policy} (h : Policy.sameByLaw3 s a x y) :
    Policy.sameByLaw3 s (Table.v5.idsOf a) x y := by
  unfold Policy.sameByLaw3
  rw [persons_idsOf, agentsNamed_idsOf, idsOf_place, idsOf_sender, readsItsMakers_idsOf]
  exact h

/-! ## Who an act names -/

theorem mem_persons_sender {a : Act} {p : Nat} (h : a.sender.who = .person p) : p ∈ a.persons := by
  simp [Act.persons, h]

theorem mem_persons_owner {a : Act} {st : Start} (hst : st ∈ a.starts) (hk : st.kind = .ownership)
    {p : Nat} (h : st.holder = .person p) : p ∈ a.persons := by
  unfold Act.persons
  refine List.mem_append_left _ (List.mem_append_right _ (List.mem_filterMap.2 ⟨st, hst, ?_⟩))
  simp [hk, h]

theorem mem_persons_seat {a : Act} {os : OwnerState} (hos : os ∈ statesOf a) {x : Seat}
    (hx : x ∈ os.seats) : x.person ∈ a.persons := by
  unfold Act.persons
  exact List.mem_append_right _ (List.mem_flatMap.2 ⟨os, hos, List.mem_map.2 ⟨x, hx, rfl⟩⟩)

theorem named_sender {a : Act} {n : AgentId} (h : a.sender.who = .agent n) :
    n ∈ Act.agentsNamed a := by
  simp [Act.agentsNamed, h]

theorem named_holder {a : Act} {st : Start} (hst : st ∈ a.starts) {n : AgentId}
    (h : st.holder = .agent n) : n ∈ Act.agentsNamed a := by
  unfold Act.agentsNamed
  exact List.mem_append_right _ (List.mem_filterMap.2 ⟨st, hst, by simp [h]⟩)

/-! ## Congruences of `Backed` -/

theorem payloadOk_congr {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si si' : SignIns} {st : Start} (h : st.kind = .voice → signed a si = signed a si') :
    payloadOk t a started ended si st = payloadOk t a started ended si' st := by
  by_cases hk : st.kind = .voice
  · unfold payloadOk
    rw [h hk]
  · unfold payloadOk
    cases hk' : st.kind <;> cases hpl : st.payload with
    | body b => cases b <;> first | rfl | exact absurd hk' hk
    | names c u => first | rfl | exact absurd hk' hk

theorem startBacked_congr {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si si' : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)}
    (hml : si.maxLends = si'.maxLends)
    (hag : ∀ n p, st.holder = .agent n → si.agents.contains (n, p) = si'.agents.contains (n, p))
    (h : st.kind = .voice ∨ codeStarter t st.kind (t.entry st.kind).startedBy = .ownKey →
      signed a si = signed a si') :
    startBacked t a started sent ended now si st outside roots =
      startBacked t a started sent ended now si' st outside roots := by
  have hp := payloadOk_congr (t := t) (started := started) (ended := ended) (st := st)
    (fun hk => h (.inl hk))
  dsimp only [startBacked]
  rw [hp]
  have hs := fun hsb => h (.inr hsb)
  cases hh : st.holder with
  | agent n =>
    have hag' : ∀ p, si.agents.contains (n, p) = si'.agents.contains (n, p) :=
      fun p => hag n p hh
    cases hw : a.sender.who with
    | person p =>
      cases hsb : codeStarter t st.kind (t.entry st.kind).startedBy
      case ownKey => simp only [hml, hag', hs hsb]
      all_goals first | rfl | (simp only [hml, hag']; done)
    | _ =>
      cases hsb : codeStarter t st.kind (t.entry st.kind).startedBy
      case ownKey => simp only [hml, hag', hs hsb]
      all_goals first | rfl | (simp only [hml, hag']; done)
  | _ =>
    cases hsb : codeStarter t st.kind (t.entry st.kind).startedBy
    case ownKey => simp only [hml, hs hsb]
    all_goals first | rfl | (simp only [hml]; done)

theorem backed_congr {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si si' : SignIns} {t : Table} {outside : List Id} {roots : List (Id × Nat)}
    (hw : si.ways = si'.ways)
    (hs : placed t a started = true →
      (mustSign t a started = true → signed a si = signed a si') ∧
      (onKeys a started = true → signed a si = signed a si') ∧
      ∀ st ∈ a.starts, startBacked t a started sent ended now si st outside roots =
        startBacked t a started sent ended now si' st outside roots) :
    Backed a started sent ended now si t outside roots =
      Backed a started sent ended now si' t outside roots := by
  unfold Backed
  cases hp : placed t a started
  · simp
  · obtain ⟨h1, h2, h3⟩ := hs hp
    rw [hw]
    have e3 : (!mustSign t a started || signed a si) = (!mustSign t a started || signed a si') := by
      cases hm : mustSign t a started
      · rfl
      · simp [h1 hm]
    have e3' : (!(t.signFixed && onKeys a started) || signed a si) =
        (!(t.signFixed && onKeys a started) || signed a si') := by
      cases hm : onKeys a started
      · simp
      · simp [h2 hm]
    have e4 : a.starts.all (fun st => startBacked t a started sent ended now si st outside roots) =
        a.starts.all (fun st => startBacked t a started sent ended now si' st outside roots) := by
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      exact forall₂_congr fun st hst => by rw [h3 st hst]
    rw [e3, e3', e4]

/-! ## What `placed` says of an act on a part -/

theorem placed_part {t : Table} {a : Act} {started : List Item} (hp : placed t a started = true)
    {st : Start} (hst : st ∈ a.starts) :
    (st.kind ≠ .lent → st.kind ≠ .release → (t.entry st.kind).sits.admits a.place = true) ∧
      ((t.entry st.kind).sits = .person → a.place.owner?.isSome = true) := by
  unfold placed at hp
  simp only [Bool.and_eq_true, List.all_eq_true] at hp
  have h := hp.1 st hst
  constructor
  · intro h1 h2
    have := h.1.1
    simpa [h1, h2] using this
  · intro hs
    have := h.2
    rw [hs] at this
    revert this
    cases a.place.owner? <;> simp

theorem v5_sits_part (n : Nat) :
    (Table.v5.entry .voice).sits.admits (.part n) = false ∧
    (Table.v5.entry .ownership).sits.admits (.part n) = false ∧
    (Table.v5.entry .lane).sits.admits (.part n) = false := ⟨rfl, rfl, rfl⟩

theorem v5_ownKey (k : Kind) (h : codeStarter Table.v5 k (Table.v5.entry k).startedBy = .ownKey) :
    (Table.v5.entry k).sits = .person := by
  revert h; cases k <;> decide

/-! ## The refuser, with what it reads of the persons given as two values -/

/-- The refuser's ownership test, one start. -/
def ownOk (pol : Policy) (o : Open) (os : List OwnerState) (st : Start) : Bool :=
  st.kind != .ownership ||
    (match st.holder with
     | .person p =>
       pol.signedIn.contains p &&
         (!(o == .base || os.any (·.signatures)) || pol.keys.any (fun k => k.1 == p))
     | _ => false)

def refuserW (a : Act) (v : View) (o : Open) (level : Nat) (c : Code) (cap : Option Nat)
    (gr : List Rule) (own mk : Bool) : Option Why :=
  let os := if c.eachStart then statesOf a else (startsState a).toList
  if c.maxAct < a.starts.length + a.ends.length + a.standsOn.length then some .code
  else if c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty then some .code
  else if c.eachStart && !oncePerSlot a then some .code
  else if !os.all (lawfulState c) then some .code
  else if !own then some .code
  else if mk then some .policy
  else if o == .closed && 1 ≤ level then some .close
  else if 2 ≤ level &&
      (match a.place with
       | .part _ => true
       | _ => false) &&
      (match limitInForce v.limit cap with
       | some n => n < v.count + a.starts.length
       | none => false) then some .limit
  else if 3 ≤ level && a.starts.any (fun st =>
      st.kind == .row &&
        (v.rules.any (fun r => r.objects c.rulesBySee st v.rows) ||
          gr.any (fun r =>
            r.objects c.rulesBySee st (if c.globalByAct then none else v.rows)))) then
    some .rule
  else none

theorem refuser_eq (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code) :
    refuser a v o pol level c =
      refuserW a v o level c pol.cap pol.globalRules
        (a.starts.all (ownOk pol o (if c.eachStart then statesOf a else (startsState a).toList)))
        (o == .unmade && a.starts.any (fun st => st.kind == .lane) && !mayMake pol a) := rfl

theorem draft_congr {pol pol' : Policy} {s : State} {a : Act}
    (h : Act.readsItsMakers s a = true →
      pol.makers.filter (fun m => m.2.1 == a.sender.who) =
        pol'.makers.filter (fun m => m.2.1 == a.sender.who)) :
    draftPairs pol s a = draftPairs pol' s a := by
  unfold draftPairs
  split
  · rename_i first x os n h1 h2 hw
    cases hb : (first.holder == Party.agent n)
    · simp
    have hr : Act.readsItsMakers s a = true := by
      unfold Act.readsItsMakers
      rw [h1, hw]
      simp [Party.isPerson, hb]
    have hm := h hr
    rw [hw] at hm
    have e : ∀ l : List (Id × Party × Nat),
        l.filter (fun m => m.2.1 == .agent n && os.seats.any (fun seat => seat.person == m.2.2)) =
          (l.filter (fun m => m.2.1 == .agent n)).filter
            (fun m => os.seats.any (fun seat => seat.person == m.2.2)) := by
      intro l
      rw [List.filter_filter]
      congr 1
      funext m
      exact Bool.and_comm _ _
    simp only [e, hm]
  · rfl

theorem viewOf_congr {t : Table} {s : State} {a : Act} {ag ag' : List (AgentId × Nat)}
    (h : actRoot a s.started ag = actRoot a s.started ag') :
    viewOf t s a ag = viewOf t s a ag' := by
  unfold viewOf countFor
  rw [h]

theorem actRoot_congr {a : Act} {started : List Item} {ag ag' : List (AgentId × Nat)}
    (h : ∀ n ∈ Act.agentsNamed a, ag.filter (fun m => m.1 == n) = ag'.filter (fun m => m.1 == n)) :
    actRoot a started ag = actRoot a started ag' := by
  unfold actRoot
  cases hw : a.sender.who with
  | agent n =>
    dsimp only
    rw [find_of_filter (h n (named_sender hw))]
  | _ => rfl

/-! ## The judge reads of the base only what law 3 names -/

theorem judge_reads (base base' : BaseRecord) (s : State) (a : Act)
    (h : Policy.sameByLaw3 s (Table.v5.idsOf a) (polOf Table.v5 base s a)
      (polOf Table.v5 base' s a)) :
    judge Table.v5 base s a = judge Table.v5 base' s a := by
  have hr : rootsOf Table.v5 base s a = rootsOf Table.v5 base' s a := by
    unfold rootsOf
    simp only [show Table.v5.lanesAreMade = true from rfl, ↓reduceIte]
    exact draft_congr h.2.2.2.2.2.2.2
  rw [judge_eq, judge_eq]
  simp only [refusedLive, backedOk, refusal, outsideOf]
  simp only [hr, siOf_eq_pol v5_signIn]
  generalize rootsOf Table.v5 base' s a = roots
  generalize polOf Table.v5 base s a = pol at h ⊢
  generalize polOf Table.v5 base' s a = pol' at h ⊢
  generalize nowOf Table.v5 s a = now
  generalize Table.v5.idsOf a = A at h ⊢
  obtain ⟨hw, hml, hcap, hg, hlb, hps, hag, -⟩ := h
  have hagc : ∀ n p, n ∈ Act.agentsNamed A →
      pol.agents.contains (n, p) = pol'.agents.contains (n, p) :=
    fun n p hn => contains_of_filter' (hag n hn) (by simp)
  have hview : viewOf Table.v5 s A pol.agents = viewOf Table.v5 s A pol'.agents :=
    viewOf_congr (actRoot_congr hag)
  have hstart : ∀ st ∈ A.starts,
      (st.kind = .voice ∨ codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .ownKey →
        signed A pol.toSignIns = signed A pol'.toSignIns) →
      startBacked Table.v5 A s.started s.sent s.ended now pol.toSignIns st (roots.map (·.1)) roots =
        startBacked Table.v5 A s.started s.sent s.ended now pol'.toSignIns st (roots.map (·.1)) roots :=
    fun st hst hs => startBacked_congr hml (fun n p hh => hagc n p (named_holder hst hh)) hs
  by_cases hpart : A.place.isPart = true
  · -- an act on a part reads no person
    obtain ⟨n, hn⟩ : ∃ n, A.place = .part n := by
      cases hq : A.place with
      | part n => exact ⟨n, rfl⟩
      | _ => rw [hq] at hpart; cases hpart
    have hB : Backed A s.started s.sent s.ended now pol.toSignIns Table.v5 (roots.map (·.1)) roots =
        Backed A s.started s.sent s.ended now pol'.toSignIns Table.v5 (roots.map (·.1)) roots := by
      refine backed_congr hw fun hp => ⟨fun hm => ?_, fun hm => ?_, fun st hst => hstart st hst ?_⟩
      · simp [mustSign, hn] at hm
      · simp [onKeys, hn] at hm
      · intro hk
        rcases hk with hk | hk
        · have := (placed_part hp hst).1 (by rw [hk]; decide) (by rw [hk]; decide)
          rw [hk, hn, (v5_sits_part n).1] at this
          cases this
        · have := (placed_part hp hst).2 (v5_ownKey _ hk)
          rw [hn] at this
          cases this
    rw [hB]
    cases hb : Backed A s.started s.sent s.ended now pol'.toSignIns Table.v5 (roots.map (·.1)) roots
    · simp
    · have hp := Backed_placed hb
      have hno : ∀ st ∈ A.starts, st.kind ≠ .ownership ∧ st.kind ≠ .lane := by
        intro st hst
        constructor
        · intro hk
          have := (placed_part hp hst).1 (by rw [hk]; decide) (by rw [hk]; decide)
          rw [hk, hn, (v5_sits_part n).2.1] at this
          cases this
        · intro hk
          have := (placed_part hp hst).1 (by rw [hk]; decide) (by rw [hk]; decide)
          rw [hk, hn, (v5_sits_part n).2.2] at this
          cases this
      have hown : ∀ (q : Policy) o os, A.starts.all (ownOk q o os) = true := by
        intro q o os
        rw [List.all_eq_true]
        intro st hst
        simp [ownOk, (hno st hst).1]
      have hlane : A.starts.any (fun st => st.kind == .lane) = false := by
        rw [Bool.eq_false_iff]
        intro hl
        obtain ⟨st, hst, hk⟩ := List.any_eq_true.1 hl
        exact (hno st hst).2 (by simpa using hk)
      rw [refuser_eq, refuser_eq, hview, hcap, hg, hown pol, hown pol', hlane]
      simp only [Bool.and_false, Bool.false_and]
  · -- any other act reads the persons it names
    have hin : ∀ p, p ∈ A.persons → p ∈ (if A.place.isPart then [] else A.persons) := by
      intro p hp; simp [hpart, hp]
    have hsig : signed A pol.toSignIns = signed A pol'.toSignIns := by
      unfold signed
      cases hwho : A.sender.who with
      | person p =>
        cases hkey : A.sender.key with
        | none => rfl
        | some k =>
          exact contains_of_filter' (hps p (hin p (mem_persons_sender hwho))).2.1 (by simp)
      | _ => rfl
    have hB : Backed A s.started s.sent s.ended now pol.toSignIns Table.v5 (roots.map (·.1)) roots =
        Backed A s.started s.sent s.ended now pol'.toSignIns Table.v5 (roots.map (·.1)) roots :=
      backed_congr hw fun _ => ⟨fun _ => hsig, fun _ => hsig,
        fun st hst => hstart st hst fun _ => hsig⟩
    have hA : ∀ o os, A.starts.all (ownOk pol o os) = A.starts.all (ownOk pol' o os) := by
      intro o os
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun st hst => ?_
      by_cases hk : st.kind = .ownership
      · cases hh : st.holder with
        | person p =>
          obtain ⟨h1, h2, -⟩ := hps p (hin p (mem_persons_owner hst hk hh))
          simp only [ownOk, hk, hh, h1]
          rw [any_of_filter' (q := fun (k : Nat × Nat) => k.1 == p) (fun x hx => hx) h2]
        | _ => simp [ownOk, hk, hh]
      · simp [ownOk, hk]
    have hM : mayMake pol A = mayMake pol' A := by
      unfold mayMake
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun os hos => ?_
      rw [List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun x hx => ?_
      obtain ⟨h1, -, h3⟩ := hps x.person (hin _ (mem_persons_seat hos hx))
      have hs1 : (pol.makers.map (·.2)).contains (A.sender.who, x.person) =
          (pol'.makers.map (·.2)).contains (A.sender.who, x.person) :=
        mapContains_of_filter (fun m hm => by simp [hm]) h3
      have hs2 : (pol.makers.map (·.2)).contains (.person x.person, x.person) =
          (pol'.makers.map (·.2)).contains (.person x.person, x.person) :=
        mapContains_of_filter (fun m hm => by simp [hm]) h3
      rw [hs1, hs2, h1, hlb]
      cases hwho : A.sender.who with
      | agent n =>
        dsimp only
        rw [hagc n x.person (named_sender hwho)]
      | _ => rfl
    rw [hB, refuser_eq, refuser_eq, hview, hcap, hg, hA, hM]

/-- Laws 3, 7, 30, 32, 55, 60 (fifth pass, K250; after neon). Proved of
every state: the reached-lane hypothesis is not used. -/
theorem aVerdictReadsOnlyThePersonsItNames :
    Machine.Laws.aVerdictReadsOnlyThePersonsItNames := by
  intro b₀ base base' l a _ h
  have hp : ∀ b, policyFor b l.state a = polOf Table.v5 b l.state a := by
    intro b; unfold polOf nowOf; rw [judgingPoint_idsOf]; rfl
  rw [hp, hp] at h
  exact judge_reads base base' l.state a (sameByLaw3_idsOf h)

end Machine.Proofs.Ed3.A_Record3
