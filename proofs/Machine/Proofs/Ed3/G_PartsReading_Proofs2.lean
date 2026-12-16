import Machine.Contract
import Machine.Laws.G_PartsReading

/-!
# Section G, tier 2 (run 4): law 39's `:based-on` on the frozen core

Proved: `theCodeDoesNotCheckBasedOn`, by a congruence of the judge over
"the same act, but for the `:based-on` of its rows" (run 2's `EZBasedOn`,
carried to edition 3: `sent`, `outside`/`roots`, `namesHers`, the voice
check, `holdRow`/`writerOf`, `timerOnShape`, and the made ids of law 54).
The contract carries the ids (`idsOf_standsOn`, `idsOf_place`); the rest is
the congruence, function by function.

Not here: the first conjunct of `aVerdictNeverReadsThroughLayers` (see the
report `R4/sections/G_PartsReading-prove2.md`).

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.G_PartsReading2
open Machine Machine.Contract Machine.Laws

/-- What `Act.withBasedOn` does to one start. -/
def bo (f : Id → Option Id) (st : Start) : Start :=
  match st.payload with
  | .body (.row v d _) => { st with payload := .body (.row v d (f st.id)) }
  | _ => st

theorem wbo_starts (a : Act) (f : Id → Option Id) :
    (a.withBasedOn f).starts = a.starts.map (bo f) := rfl
theorem wbo_standsOn (a : Act) (f : Id → Option Id) :
    (a.withBasedOn f).standsOn = a.standsOn := rfl
theorem wbo_ends (a : Act) (f : Id → Option Id) : (a.withBasedOn f).ends = a.ends := rfl
theorem wbo_sender (a : Act) (f : Id → Option Id) : (a.withBasedOn f).sender = a.sender := rfl
theorem wbo_place (a : Act) (f : Id → Option Id) : (a.withBasedOn f).place = a.place := rfl
theorem wbo_stamp (a : Act) (f : Id → Option Id) : (a.withBasedOn f).stamp = a.stamp := rfl
theorem wbo_id (a : Act) (f : Id → Option Id) : (a.withBasedOn f).id = a.id := rfl

theorem bo_cases (f : Id → Option Id) (st : Start) :
    bo f st = st ∨ ∃ v d b, st.payload = .body (.row v d b) ∧
      bo f st = { st with payload := .body (.row v d (f st.id)) } := by
  unfold bo
  split
  · rename_i v d b h; exact .inr ⟨v, d, b, h, rfl⟩
  · exact .inl rfl

theorem bo_of_row {f : Id → Option Id} {st : Start} {v d b}
    (hp : st.payload = .body (.row v d b)) :
    bo f st = { st with payload := .body (.row v d (f st.id)) } := by
  unfold bo; rw [hp]

theorem bo_of_not_row {f : Id → Option Id} {st : Start}
    (hp : ∀ v d b, st.payload ≠ .body (.row v d b)) : bo f st = st := by
  unfold bo
  split
  · rename_i v d b h; exact absurd h (hp v d b)
  · rfl

@[simp] theorem bo_id (f : Id → Option Id) (st : Start) : (bo f st).id = st.id := by
  rcases bo_cases f st with h | ⟨v, d, b, -, h⟩ <;> rw [h]
@[simp] theorem bo_kind (f : Id → Option Id) (st : Start) : (bo f st).kind = st.kind := by
  rcases bo_cases f st with h | ⟨v, d, b, -, h⟩ <;> rw [h]
@[simp] theorem bo_holder (f : Id → Option Id) (st : Start) : (bo f st).holder = st.holder := by
  rcases bo_cases f st with h | ⟨v, d, b, -, h⟩ <;> rw [h]
@[simp] theorem bo_slot (f : Id → Option Id) (st : Start) : (bo f st).slot = st.slot := by
  rcases bo_cases f st with h | ⟨v, d, b, -, h⟩ <;> rw [h]
@[simp] theorem bo_src (f : Id → Option Id) (st : Start) : (bo f st).src = st.src := by
  rcases bo_cases f st with h | ⟨v, d, b, -, h⟩ <;> rw [h]
@[simp] theorem bo_hangs (f : Id → Option Id) (st : Start) : (bo f st).hangs = st.hangs := by
  rcases bo_cases f st with h | ⟨v, d, b, -, h⟩ <;> rw [h]
@[simp] theorem bo_replaces (f : Id → Option Id) (st : Start) :
    (bo f st).replaces = st.replaces := by
  rcases bo_cases f st with h | ⟨v, d, b, -, h⟩ <;> rw [h]

/-! ## The made ids (law 54) -/

theorem madeStarts_bo (x : ActId) (f g : Id → Option Id) :
    ∀ (l : List Start) (k : Nat),
      (∀ i (h : i < l.length), g ⟨x, k + i⟩ = f (l[i]'h).id) →
      madeStarts x k (l.map (bo f)) = (madeStarts x k l).map (bo g)
  | [], _, _ => rfl
  | st :: rest, k, h => by
    simp only [List.map_cons, madeStarts]
    have h0 : g ⟨x, k⟩ = f st.id := h 0 (by simp)
    have hr : ∀ i (hi : i < rest.length), g ⟨x, k + 1 + i⟩ = f (rest[i]'hi).id := by
      intro i hi
      have := h (i + 1) (by simp; omega)
      simpa [Nat.add_assoc, Nat.add_comm 1 i] using this
    rw [madeStarts_bo x f g rest (k + 1) hr]
    congr 1
    by_cases hrow : ∃ v d b, st.payload = .body (.row v d b)
    · obtain ⟨v, d, b, hp⟩ := hrow
      rw [bo_of_row (f := f) hp, bo_of_row (f := g) (st := { st with id := ⟨x, k⟩ }) hp, h0]
    · have hn : ∀ v d b, st.payload ≠ .body (.row v d b) := fun v d b e => hrow ⟨v, d, b, e⟩
      rw [bo_of_not_row (f := f) hn, bo_of_not_row (f := g) (st := { st with id := ⟨x, k⟩ }) hn]

theorem idsOf_wbo (t : Table) (a : Act) (f : Id → Option Id) :
    ∃ g, t.idsOf (a.withBasedOn f) = (t.idsOf a).withBasedOn g := by
  unfold Table.idsOf
  cases hm : t.madeIds
  · exact ⟨f, rfl⟩
  · refine ⟨fun j => (a.starts[j.index]?).bind (fun st => f st.id), ?_⟩
    simp only [ite_true]
    rw [wbo_starts, wbo_id, madeStarts_bo a.id f (fun j => (a.starts[j.index]?).bind (fun st => f st.id))
      a.starts 0 (by intro i hi; simp [List.getElem?_eq_getElem hi])]
    rfl

/-! ## The parts of the judge that read the starts -/

theorem statesOf_bo (a : Act) (f : Id → Option Id) : statesOf (a.withBasedOn f) = statesOf a := by
  unfold statesOf
  rw [wbo_starts, List.filterMap_map]
  congr 1
  funext st
  rcases bo_cases f st with h | ⟨v, d, b, hp, h⟩
  · simp only [Function.comp_apply, h]
  · simp only [Function.comp_apply, h, hp]

theorem startsState_bo (a : Act) (f : Id → Option Id) :
    startsState (a.withBasedOn f) = startsState a := by
  unfold startsState
  rw [wbo_starts, List.findSome?_map]
  congr 1
  funext st
  rcases bo_cases f st with h | ⟨v, d, b, hp, h⟩
  · simp only [Function.comp_apply, h]
  · simp only [Function.comp_apply, h, hp]

theorem makes_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item) :
    makes t (a.withBasedOn f) started = makes t a started := by
  simp [makes, wbo_starts, List.any_map, Function.comp_def]

theorem bySilence_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item)
    (sent : List Sent) (now : Stamp) (os : OwnerState) (voters : List Nat) :
    bySilence t (a.withBasedOn f) started sent now os voters =
      bySilence t a started sent now os voters := by
  unfold bySilence
  rw [startsState_bo]
  simp only [wbo_starts, List.length_map]
  rfl

theorem tBacked_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item)
    (sent : List Sent) (now : Stamp)
    (hv : ∀ i ∈ a.standsOn, (find started i).all (fun it => it.kind != .voice) = true) :
    tBacked t (a.withBasedOn f) started sent now = tBacked t a started sent now := by
  have hvs : (a.standsOn.filterMap (find started)).filter (fun it => it.kind == .voice) = [] := by
    refine List.filter_eq_nil_iff.2 fun it hit => ?_
    obtain ⟨i, hi, hf⟩ := List.mem_filterMap.1 hit
    have := hv i hi
    rw [hf] at this
    simpa using this
  have hall : (a.withBasedOn f).starts.all (fun st => st.kind != .voice) =
      a.starts.all (fun st => st.kind != .voice) := by
    rw [wbo_starts, List.all_map]; simp [Function.comp_def]
  unfold tBacked
  simp only [wbo_standsOn, hvs, hall, startsState_bo, bySilence_bo, List.all_nil,
    List.filterMap_nil, Bool.and_true]

theorem any_bo (a : Act) (f : Id → Option Id) (P : Start → Bool) (hP : ∀ x, P (bo f x) = P x) :
    (a.withBasedOn f).starts.any P = a.starts.any P := by
  rw [wbo_starts, List.any_map]
  congr 1
  funext x
  exact hP x

theorem all_bo (a : Act) (f : Id → Option Id) (P : Start → Bool) (hP : ∀ x, P (bo f x) = P x) :
    (a.withBasedOn f).starts.all P = a.starts.all P := by
  rw [wbo_starts, List.all_map]
  congr 1
  funext x
  exact hP x

theorem seatsAccount_bo (a : Act) (f : Id → Option Id) (started : List Item) (ended : List Id)
    (os : OwnerState) :
    seatsAccount (a.withBasedOn f) started ended os = seatsAccount a started ended os := by
  unfold seatsAccount
  have e2 : ∀ s : Seat, (a.withBasedOn f).starts.any (fun st =>
      st.kind == .ownership && st.id == s.id && st.holder == .person s.person) =
      a.starts.any (fun st => st.kind == .ownership && st.id == s.id &&
        st.holder == .person s.person) := fun s => any_bo a f _ (fun x => by simp)
  have e3 : (a.withBasedOn f).starts.all (fun st => st.kind != .ownership ||
      os.seats.any (fun s => s.id == st.id)) =
      a.starts.all (fun st => st.kind != .ownership || os.seats.any (fun s => s.id == st.id)) :=
    all_bo a f _ (fun x => by simp)
  simp only [e2, e3, wbo_ends]

theorem payloadOk_act (t : Table) (a : Act) (f : Id → Option Id) (started : List Item)
    (ended : List Id) (si : SignIns) (st : Start) :
    payloadOk t (a.withBasedOn f) started ended si st = payloadOk t a started ended si st := by
  unfold payloadOk
  simp only [seatsAccount_bo]
  rfl

theorem payloadOk_start (t : Table) (a : Act) (f : Id → Option Id) (started : List Item)
    (ended : List Id) (si : SignIns) (st : Start) :
    payloadOk t a started ended si (bo f st) = payloadOk t a started ended si st := by
  rcases bo_cases f st with h | ⟨v, d, b, hp, h⟩
  · rw [h]
  · rw [h]
    unfold payloadOk
    simp only [hp]
    generalize st.kind = k
    cases k <;> rfl

theorem holdRow_act (a : Act) (f : Id → Option Id) (st : Start) :
    holdRow (a.withBasedOn f) st = (holdRow a st).map (bo f) := by
  unfold holdRow
  rw [wbo_starts]
  cases st.src with
  | none => rfl
  | some r =>
    simp only [Option.bind_some, List.find?_map]
    congr 1
    congr 1
    funext x
    rcases bo_cases f x with h | ⟨v, d, b, hp, h⟩
    · simp only [Function.comp_apply, h]
    · simp only [Function.comp_apply, h, hp]
      cases d <;> rfl

theorem holdRow_start (a : Act) (f : Id → Option Id) (st : Start) :
    holdRow a (bo f st) = holdRow a st := by
  unfold holdRow; rw [bo_src]

theorem writerOf_bo (a : Act) (f : Id → Option Id) (started : List Item)
    (roots : List (Id × Nat)) (row : Option Start) :
    writerOf (a.withBasedOn f) started roots (row.map (bo f)) = writerOf a started roots row := by
  unfold writerOf
  cases row <;> simp [wbo_sender]

theorem lanes_bo (a : Act) (f : Id → Option Id) :
    ((a.withBasedOn f).starts.filter (fun x => x.kind == .lane)).length =
      (a.starts.filter (fun x => x.kind == .lane)).length := by
  rw [wbo_starts, List.filter_map, List.length_map]
  congr 1
  apply List.filter_congr
  intro x _
  simp

theorem keys_bo (a : Act) (f : Id → Option Id) :
    ((a.withBasedOn f).starts.filter (fun x => x.kind == .key)).length =
      (a.starts.filter (fun x => x.kind == .key)).length := by
  rw [wbo_starts, List.filter_map, List.length_map]
  congr 1
  apply List.filter_congr
  intro x _
  simp

theorem endBacked_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item)
    (sent : List Sent) (ended : List Id) (now : Stamp)
    (hv : ∀ i ∈ a.standsOn, (find started i).all (fun it => it.kind != .voice) = true) :
    endBacked t (a.withBasedOn f) started sent ended now = endBacked t a started sent ended now := by
  funext e
  unfold endBacked
  simp only [tBacked_bo t a f started sent now hv, startsState_bo]
  rfl

/-- The one place the judge reads a right's cover against the act: an
exact-act right. Where no right she stands on covers one exact act as it
stands now, the write test is the same for the two acts. -/
theorem writeOk_bo (a : Act) (f : Id → Option Id) (started : List Item) (src : Option Id)
    (hx : ∀ i ∈ a.standsOn,
      (find started i).all (fun it => !coversExactNow started it a.place) = true) :
    ((src.bind (fun i => (stood a started).find? (fun it => it.id == i))).bind
        (fun it => rightNow started it a.place)).any
        (fun r => r.write && r.reaches (a.withBasedOn f)) =
      ((src.bind (fun i => (stood a started).find? (fun it => it.id == i))).bind
        (fun it => rightNow started it a.place)).any (fun r => r.write && r.reaches a) := by
  cases src with
  | none => rfl
  | some i =>
    simp only [Option.bind_some]
    cases hf : (stood a started).find? (fun it => it.id == i) with
    | none => rfl
    | some it =>
      have hmem := List.mem_of_find?_eq_some hf
      unfold stood at hmem
      obtain ⟨hm, -⟩ := List.mem_filter.1 hmem
      obtain ⟨j, hj, hfj⟩ := List.mem_filterMap.1 hm
      have hc := hx j hj
      rw [hfj] at hc
      simp only [Option.all_some, Bool.not_eq_true'] at hc
      unfold coversExactNow at hc
      simp only [Option.bind_some]
      cases hr : rightNow started it a.place with
      | none => rfl
      | some r =>
        rw [hr] at hc
        simp only [Option.any_some] at hc ⊢
        unfold Right.reaches
        cases hcov : r.covers with
        | part _ => rfl
        | exact _ _ => rw [hcov] at hc; simp at hc

theorem startBacked_act (t : Table) (a : Act) (f : Id → Option Id) (started : List Item)
    (sent : List Sent) (ended : List Id) (now : Stamp) (si : SignIns) (st : Start)
    (outside : List Id) (roots : List (Id × Nat))
    (hv : ∀ i ∈ a.standsOn, (find started i).all (fun it => it.kind != .voice) = true)
    (hx : ∀ i ∈ a.standsOn,
      (find started i).all (fun it => !coversExactNow started it a.place) = true) :
    startBacked t (a.withBasedOn f) started sent ended now si st outside roots =
      startBacked t a started sent ended now si st outside roots := by
  have hstood : stood (a.withBasedOn f) started = stood a started := rfl
  have hdn : draftNamed (a.withBasedOn f) started outside = draftNamed a started outside := rfl
  unfold startBacked
  simp only [hstood, hdn, wbo_place, wbo_sender]
  simp only [makes_bo, tBacked_bo t a f started sent now hv, startsState_bo, statesOf_bo,
    lanes_bo, keys_bo, payloadOk_act, endBacked_bo t a f started sent ended now hv,
    holdRow_act, writerOf_bo, writeOk_bo a f started st.src hx, Option.isSome_map]
  have ho : ownsNow (a.withBasedOn f) started = ownsNow a started := rfl
  have hl : voiceLentBy (a.withBasedOn f) started st = voiceLentBy a started st := rfl
  have hs : signed (a.withBasedOn f) si = signed a si := rfl
  simp only [ho, hl, hs]

theorem startBacked_start (t : Table) (a : Act) (f : Id → Option Id) (started : List Item)
    (sent : List Sent) (ended : List Id) (now : Stamp) (si : SignIns) (st : Start)
    (outside : List Id) (roots : List (Id × Nat)) :
    startBacked t a started sent ended now si (bo f st) outside roots =
      startBacked t a started sent ended now si st outside roots := by
  rcases bo_cases f st with h | ⟨v, d, b, hp, h⟩
  · rw [h]
  · have hpk := payloadOk_start t a f started ended si st
    rw [h] at hpk ⊢
    obtain ⟨id, kind, holder, payload, slot, src, hangs, replaces⟩ := st
    simp only at hp
    subst hp
    unfold startBacked
    simp only [hpk]
    cases holder <;> rfl

theorem namesOk_bo (m : Stale) (started : List Item) (pl : Place) (f : Id → Option Id)
    (st : Start) : namesOk m started pl (bo f st) = namesOk m started pl st := by
  unfold namesOk
  simp only [bo_replaces, bo_kind, bo_slot]

theorem liveWith_bo (m : Stale) (a : Act) (f : Id → Option Id) (started : List Item)
    (ended : List Id) (outside : List Id) :
    liveWith m (a.withBasedOn f) started ended outside = liveWith m a started ended outside := by
  unfold liveWith
  rw [wbo_starts]
  simp only [List.all_map, List.map_map, Function.comp_def, bo_id, namesOk_bo]
  rfl

theorem namesHers_bo (s : State) (a : Act) (f : Id → Option Id) (outside : List Id) :
    namesHers s (a.withBasedOn f) outside = namesHers s a outside := by
  unfold namesHers
  rw [wbo_starts]
  simp only [List.all_map, List.any_map, Function.comp_def, bo_id, bo_src, bo_kind,
    bo_replaces]
  rfl

theorem placed_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item) :
    placed t (a.withBasedOn f) started = placed t a started := by
  unfold placed
  simp only [wbo_place, wbo_sender, wbo_ends]
  rw [wbo_starts, List.all_map]
  congr 2
  funext st
  rcases bo_cases f st with h | ⟨v, d, b, hp, h⟩
  · simp only [Function.comp_apply, h]
  · simp only [Function.comp_apply, h, hp]

theorem mustSign_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item) :
    mustSign t (a.withBasedOn f) started = mustSign t a started := by
  unfold mustSign
  rw [statesOf_bo]
  rfl

theorem onKeys_bo (a : Act) (f : Id → Option Id) (started : List Item) :
    onKeys (a.withBasedOn f) started = onKeys a started := by
  unfold onKeys
  rw [any_bo a f _ (fun x => by simp)]
  rfl

theorem firstKey_bo (a : Act) (f : Id → Option Id) (started : List Item) (ended : List Id) :
    firstKey (a.withBasedOn f) started ended = firstKey a started ended := by
  unfold firstKey
  rw [all_bo a f _ (fun x => by simp)]
  simp only [wbo_starts, List.length_map]
  rfl

theorem Backed_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item)
    (sent : List Sent) (ended : List Id) (now : Stamp) (si : SignIns)
    (outside : List Id) (roots : List (Id × Nat))
    (hv : ∀ i ∈ a.standsOn, (find started i).all (fun it => it.kind != .voice) = true)
    (hx : ∀ i ∈ a.standsOn,
      (find started i).all (fun it => !coversExactNow started it a.place) = true) :
    Backed (a.withBasedOn f) started sent ended now si t outside roots =
      Backed a started sent ended now si t outside roots := by
  have hs : (a.withBasedOn f).starts.all
      (fun st => startBacked t (a.withBasedOn f) started sent ended now si st outside roots) =
      a.starts.all (fun st => startBacked t a started sent ended now si st outside roots) := by
    rw [wbo_starts, List.all_map]
    congr 1
    funext st
    simp only [Function.comp_apply]
    rw [startBacked_act t a f started sent ended now si _ outside roots hv hx,
      startBacked_start]
  have hdoor : (a.withBasedOn f).starts.all (fun st => (t.entry st.kind).startedBy == .door) =
      a.starts.all (fun st => (t.entry st.kind).startedBy == .door) :=
    all_bo a f _ (fun x => by simp)
  have hvoice : (a.withBasedOn f).starts.any (·.kind == .voice) = a.starts.any (·.kind == .voice) :=
    any_bo a f _ (fun x => by simp)
  unfold Backed
  rw [placed_bo, mustSign_bo, onKeys_bo, firstKey_bo, hs, hdoor, hvoice,
    endBacked_bo t a f started sent ended now hv]
  simp only [wbo_starts, List.length_map]
  rfl

theorem level_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item) :
    (a.withBasedOn f).level t started = a.level t started := by
  unfold Act.level
  rw [wbo_starts, List.map_map]
  simp only [Function.comp_def, bo_kind]
  congr 3
  funext st
  rcases bo_cases f st with h | ⟨v, d, b, hp, h⟩
  · rw [h]
  · rw [h, hp]
    generalize (t.entry st.kind).level = lv
    cases lv <;> rfl

theorem timerOnShape_bo (started : List Item) (a : Act) (f : Id → Option Id) :
    timerOnShape started (contentOf (a.withBasedOn f)) = timerOnShape started (contentOf a) := by
  unfold timerOnShape contentOf
  rw [wbo_starts, wbo_id, wbo_place, wbo_ends, List.map_map]
  generalize a.starts = l
  rcases l with _ | ⟨st, _ | ⟨st2, rest⟩⟩
  · rfl
  · rcases bo_cases f st with h | ⟨v, d, b, hp, h⟩
    · simp only [List.map, Function.comp_apply, h]
    · obtain ⟨id, kind, holder, payload, slot, src, hangs, replaces⟩ := st
      simp only at hp
      subst hp
      simp only [List.map, Function.comp_apply, h, bodyAll, Start.inAct, Body.inAct]
      rcases ownerState started with _ | ⟨_, _⟩ <;> rfl
  · rcases ownerState started with _ | ⟨_, _⟩ <;> rfl

theorem levelAt_bo (t : Table) (s : State) (now : Stamp) (a : Act) (f : Id → Option Id) :
    levelAt t s now (a.withBasedOn f) = levelAt t s now a := by
  unfold levelAt restsOnSilence
  simp only [bySilence_bo, level_bo, timerOnShape_bo]
  rfl

theorem objects_bo (b : Bool) (r : Rule) (f : Id → Option Id) (st : Start)
    (rows : Option (List Item)) : r.objects b (bo f st) rows = r.objects b st rows := by
  rcases bo_cases f st with h | ⟨v, d, bb, hp, h⟩
  · rw [h]
  · rw [h]
    cases r <;> cases rows <;> cases v <;>
      simp [Rule.objects, Rule.reads, Rule.says, Rule.actOnly, hp] <;>
      (cases st.replaces <;> rfl)

theorem oncePerSlot_bo (a : Act) (f : Id → Option Id) :
    oncePerSlot (a.withBasedOn f) = oncePerSlot a := by
  unfold oncePerSlot
  rw [wbo_starts, List.filterMap_map]
  simp only [Function.comp_def, bo_slot, bo_kind]

theorem mayMake_bo (pol : Policy) (a : Act) (f : Id → Option Id) :
    mayMake pol (a.withBasedOn f) = mayMake pol a := by
  unfold mayMake
  rw [statesOf_bo]
  rfl

theorem refuser_bo (a : Act) (f : Id → Option Id) (v : View) (o : Open) (pol : Policy)
    (level : Nat) (c : Code) :
    refuser (a.withBasedOn f) v o pol level c = refuser a v o pol level c := by
  unfold refuser
  simp only [statesOf_bo, startsState_bo, oncePerSlot_bo, mayMake_bo, wbo_starts,
    List.length_map, List.isEmpty_map, List.all_map, List.any_map, Function.comp_def, bo_kind,
    bo_holder, objects_bo]
  rfl

/-- The judge's voice check holds of every act whose named items are no
voice. -/
theorem allNotVoice (started : List Item) (ids : List Id) (P Q : Item → Bool)
    (hv : ∀ i ∈ ids, (find started i).all (fun it => it.kind != .voice) = true) :
    ids.all (fun i => (find started i).all (fun it => it.kind != .voice || P it || Q it)) =
      true := by
  rw [List.all_eq_true]
  intro i hi
  have := hv i hi
  cases hf : find started i with
  | none => rfl
  | some it =>
    rw [hf] at this
    simp only [Option.all_some] at this ⊢
    rw [this]; rfl

/-- The congruence: the judge reads the same of an act and of the same act
with other `:based-on`s, where it stands on no voice and on no right that
covers one exact act as it stands now. -/
theorem judge_bo (t : Table) (base : BaseRecord) (s : State) (a : Act) (f : Id → Option Id)
    (hv : ∀ i ∈ a.standsOn, (find s.started i).all (fun it => it.kind != .voice) = true)
    (hx : ∀ i ∈ a.standsOn,
      (find s.started i).all (fun it => !coversExactNow s.started it a.place) = true) :
    judge t base s (a.withBasedOn f) = judge t base s a := by
  obtain ⟨g, hg⟩ := idsOf_wbo t a f
  have hvA : ∀ i ∈ (t.idsOf a).standsOn,
      (find s.started i).all (fun it => it.kind != .voice) = true := by
    rw [idsOf_standsOn]; exact hv
  have hxA : ∀ i ∈ (t.idsOf a).standsOn,
      (find s.started i).all (fun it => !coversExactNow s.started it (t.idsOf a).place) = true := by
    rw [idsOf_standsOn, idsOf_place]; exact hx
  unfold judge
  rw [hg]
  generalize t.idsOf a = A at hvA hxA ⊢
  dsimp only
  simp only [wbo_standsOn, wbo_sender, wbo_ends, wbo_stamp]
  simp only [allNotVoice _ _ _ _ hvA]
  have hj : judgingPoint t s (A.withBasedOn g) = judgingPoint t s A := rfl
  have hd : ∀ pol, draftPairs pol s (A.withBasedOn g) = draftPairs pol s A := fun _ => rfl
  have hw : ∀ ag, viewOf t s (A.withBasedOn g) ag = viewOf t s A ag := fun _ => rfl
  simp only [hj, hd, hw, liveWith_bo, namesHers_bo, placed_bo, levelAt_bo, refuser_bo,
    wbo_ends, wbo_sender, wbo_stamp,
    Backed_bo t A g s.started s.sent s.ended _ _ _ _ hvA hxA]

/-- Law 39. -/
theorem theCodeDoesNotCheckBasedOn : Machine.Laws.theCodeDoesNotCheckBasedOn := by
  intro b l a f _ h
  apply judge_bo
  · intro i hi
    have := h i hi
    cases hf : find l.state.started i with
    | none => rfl
    | some it =>
      rw [hf] at this
      simp only [Option.all_some, Bool.and_eq_true] at this ⊢
      exact this.1.1
  · intro i hi
    have := h i hi
    cases hf : find l.state.started i with
    | none => rfl
    | some it =>
      rw [hf] at this
      simp only [Option.all_some, Bool.and_eq_true] at this ⊢
      exact this.2

end Machine.Proofs.Ed3.G_PartsReading2
