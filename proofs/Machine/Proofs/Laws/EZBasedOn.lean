import Machine.Proofs.Laws.EZCongruence

/-!
# The code does not check `:based-on` (section G of `Machine/Laws.lean`;
law 39)

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Laws
open Machine Machine.Proofs

/-- What `Act.withBasedOn` does to one start. -/
def bo (f : Id → Option Id) (st : Start) : Start :=
  match st.payload with
  | .body (.row v d _) => { st with payload := .body (.row v d (f st.id)) }
  | _ => st

theorem withBasedOn_starts (a : Act) (f : Id → Option Id) :
    (a.withBasedOn f).starts = a.starts.map (bo f) := rfl

theorem bo_cases (f : Id → Option Id) (st : Start) :
    bo f st = st ∨ ∃ v d b, st.payload = .body (.row v d b) ∧
      bo f st = { st with payload := .body (.row v d (f st.id)) } := by
  unfold bo
  split
  · rename_i v d b h; exact .inr ⟨v, d, b, h, rfl⟩
  · exact .inl rfl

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

/-- What a start's payload is, up to its `:based-on`. -/
def shapeOf : Payload → Payload
  | .body (.row v d _) => .body (.row v d none)
  | p => p

@[simp] theorem bo_shape (f : Id → Option Id) (st : Start) :
    shapeOf (bo f st).payload = shapeOf st.payload := by
  rcases bo_cases f st with h | ⟨v, d, b, hp, h⟩
  · rw [h]
  · rw [h, hp]; rfl

theorem statesOf_bo (a : Act) (f : Id → Option Id) : statesOf (a.withBasedOn f) = statesOf a := by
  unfold statesOf
  rw [withBasedOn_starts, List.filterMap_map]
  congr 1
  funext st
  rcases bo_cases f st with h | ⟨v, d, b, hp, h⟩
  · simp only [Function.comp_apply, h]
  · simp only [Function.comp_apply, h, hp]

theorem startsState_bo (a : Act) (f : Id → Option Id) :
    startsState (a.withBasedOn f) = startsState a := by
  unfold startsState
  rw [withBasedOn_starts, List.findSome?_map]
  congr 1
  funext st
  rcases bo_cases f st with h | ⟨v, d, b, hp, h⟩
  · simp only [Function.comp_apply, h]
  · simp only [Function.comp_apply, h, hp]

theorem makes_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item) :
    makes t (a.withBasedOn f) started = makes t a started := by
  simp [makes, withBasedOn_starts, List.any_map, Function.comp_def]

theorem tBacked_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item)
    (now : Stamp)
    (hv : ∀ i ∈ a.standsOn, (find started i).all (fun it => it.kind != .voice) = true) :
    tBacked t (a.withBasedOn f) started now = tBacked t a started now := by
  have hvs : (a.standsOn.filterMap (find started)).filter (fun it => it.kind == .voice) = [] := by
    refine List.filter_eq_nil_iff.2 fun it hit => ?_
    obtain ⟨i, hi, hf⟩ := List.mem_filterMap.1 hit
    have := hv i hi
    rw [hf] at this
    simpa using this
  have hbody : (a.withBasedOn f).starts.all (fun st => (bodyOf st).isSome) =
      a.starts.all (fun st => (bodyOf st).isSome) := by
    rw [withBasedOn_starts, List.all_map]
    congr 1
    funext st
    rcases bo_cases f st with h | ⟨v, d, b, hp, h⟩
    · simp only [Function.comp_apply, h]
    · simp only [Function.comp_apply, h, bodyOf, hp, Option.isSome_some]
  have hsil : ∀ os voters, bySilence t (a.withBasedOn f) started now os voters =
      bySilence t a started now os voters := by
    intro os voters
    unfold bySilence
    rw [startsState_bo]
    simp only [withBasedOn_starts, List.length_map]
    rfl
  unfold tBacked
  have e1 : (a.withBasedOn f).standsOn = a.standsOn := rfl
  rw [e1, hvs, hbody, startsState_bo]
  simp only [hsil, List.all_nil, Bool.and_true]

theorem bySilence_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item)
    (now : Stamp) (os : OwnerState) (voters : List Id) :
    bySilence t (a.withBasedOn f) started now os voters = bySilence t a started now os voters := by
  unfold bySilence
  rw [startsState_bo]
  simp only [withBasedOn_starts, List.length_map]
  rfl

theorem any_bo (a : Act) (f : Id → Option Id) (P : Start → Bool) (hP : ∀ x, P (bo f x) = P x) :
    (a.withBasedOn f).starts.any P = a.starts.any P := by
  rw [withBasedOn_starts, List.any_map]
  congr 1
  funext x
  exact hP x

theorem all_bo (a : Act) (f : Id → Option Id) (P : Start → Bool) (hP : ∀ x, P (bo f x) = P x) :
    (a.withBasedOn f).starts.all P = a.starts.all P := by
  rw [withBasedOn_starts, List.all_map]
  congr 1
  funext x
  exact hP x

theorem seatsAccount_bo (a : Act) (f : Id → Option Id) (started : List Item) (ended : List Id)
    (os : OwnerState) : seatsAccount (a.withBasedOn f) started ended os = seatsAccount a started ended os := by
  unfold seatsAccount
  have e1 : (a.withBasedOn f).ends = a.ends := rfl
  rw [e1]
  have e2 : ∀ s : Seat, (a.withBasedOn f).starts.any (fun st =>
      st.kind == .ownership && st.id == s.id && st.holder == .person s.person) =
      a.starts.any (fun st => st.kind == .ownership && st.id == s.id &&
        st.holder == .person s.person) := fun s => any_bo a f _ (fun x => by simp)
  have e3 : (a.withBasedOn f).starts.all (fun st => st.kind != .ownership ||
      os.seats.any (fun s => s.id == st.id)) =
      a.starts.all (fun st => st.kind != .ownership || os.seats.any (fun s => s.id == st.id)) :=
    all_bo a f _ (fun x => by simp)
  simp only [e2, e3]

theorem payloadOk_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item)
    (ended : List Id) (si : SignIns) (st : Start) :
    payloadOk t (a.withBasedOn f) started ended si (bo f st) = payloadOk t a started ended si st := by
  rcases bo_cases f st with h | ⟨v, d, b, hp, h⟩
  · rw [h]
    unfold payloadOk
    simp only [seatsAccount_bo]
    rfl
  · rw [h]
    unfold payloadOk
    simp only [hp]
    generalize st.kind = k
    cases k <;> rfl

theorem startBacked_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item)
    (ended : List Id) (now : Stamp) (si : SignIns) (st : Start)
    (hv : ∀ i ∈ a.standsOn, (find started i).all (fun it => it.kind != .voice) = true) :
    startBacked t (a.withBasedOn f) started ended now si (bo f st) =
      startBacked t a started ended now si st := by
  have hlane : ((a.withBasedOn f).starts.filter (fun x => x.kind == .lane)).length =
      (a.starts.filter (fun x => x.kind == .lane)).length := by
    rw [withBasedOn_starts, List.filter_map, List.length_map]
    congr 1
    apply List.filter_congr
    intro x _
    simp
  unfold startBacked
  simp only [bo_kind, bo_hangs, bo_src, bo_slot, bo_replaces, bo_holder, payloadOk_bo,
    makes_bo, tBacked_bo t a f started now hv, startsState_bo, statesOf_bo, hlane]
  have hx : ∀ x : Start, ((bo f x).payload matches .body (.row _ (some _) _)) =
      (x.payload matches .body (.row _ (some _) _)) := by
    intro x
    rcases bo_cases f x with h | ⟨v, d, b, hp, h⟩
    · rw [h]
    · rw [h, hp]; cases d <;> rfl
  rcases bo_cases f st with h | ⟨v, d, b, hp, h⟩ <;> rw [h] <;>
    generalize (t.entry st.kind).startedBy = sb <;> cases sb
  all_goals first
    | rfl
    | (simp only [hp]; cases st.holder <;> rfl)
    | (simp only [hp]; rfl)
    | (rw [withBasedOn_starts]
       simp only [List.any_map, Function.comp_def, bo_kind, bo_id]
       congr 1
       congr 1
       congr 1
       funext r
       congr 1
       funext x
       congr 1
       rcases bo_cases f x with h' | ⟨v', d', b', hp', h'⟩
       · rw [h']
       · rw [h', hp']; cases d' <;> rfl)

theorem namesOk_bo (m : Stale) (started : List Item) (pl : Place) (f : Id → Option Id)
    (st : Start) : namesOk m started pl (bo f st) = namesOk m started pl st := by
  unfold namesOk
  simp only [bo_replaces, bo_kind, bo_slot]

theorem liveWith_bo (m : Stale) (a : Act) (f : Id → Option Id) (started : List Item)
    (ended : List Id) : liveWith m (a.withBasedOn f) started ended = liveWith m a started ended := by
  unfold liveWith
  rw [withBasedOn_starts]
  simp only [List.all_map, List.map_map, Function.comp_def, bo_id, namesOk_bo]
  rfl

theorem placed_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item) :
    placed t (a.withBasedOn f) started = placed t a started := by
  unfold placed
  rw [withBasedOn_starts]
  simp only [List.all_map, Function.comp_def, bo_kind, bo_holder]
  rfl

theorem endBacked_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item)
    (ended : List Id) (now : Stamp)
    (hv : ∀ i ∈ a.standsOn, (find started i).all (fun it => it.kind != .voice) = true) :
    endBacked t (a.withBasedOn f) started ended now = endBacked t a started ended now := by
  funext e
  unfold endBacked
  simp only [tBacked_bo t a f started now hv, startsState_bo]
  rfl

theorem mustSign_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item) :
    mustSign t (a.withBasedOn f) started = mustSign t a started := by
  unfold mustSign
  rw [statesOf_bo]
  rfl

theorem Backed_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item)
    (ended : List Id) (now : Stamp) (si : SignIns)
    (hv : ∀ i ∈ a.standsOn, (find started i).all (fun it => it.kind != .voice) = true) :
    Backed (a.withBasedOn f) started ended now si t = Backed a started ended now si t := by
  have hs : (a.withBasedOn f).starts.all (startBacked t (a.withBasedOn f) started ended now si) =
      a.starts.all (startBacked t a started ended now si) := by
    rw [withBasedOn_starts, List.all_map]
    congr 1
    funext st
    exact startBacked_bo t a f started ended now si st hv
  unfold Backed
  rw [placed_bo, mustSign_bo, hs, endBacked_bo t a f started ended now hv]
  rfl

theorem level_bo (t : Table) (a : Act) (f : Id → Option Id) (started : List Item) :
    (a.withBasedOn f).level t started = a.level t started := by
  unfold Act.level
  rw [withBasedOn_starts, List.map_map]
  simp only [Function.comp_def, bo_kind]
  congr 3
  funext st
  rcases bo_cases f st with h | ⟨v, d, b, hp, h⟩
  · rw [h]
  · rw [h, hp]
    generalize (t.entry st.kind).level = lv
    cases lv <;> rfl

theorem levelAt_bo (t : Table) (s : State) (now : Stamp) (a : Act) (f : Id → Option Id) :
    levelAt t s now (a.withBasedOn f) = levelAt t s now a := by
  unfold levelAt restsOnSilence
  simp only [bySilence_bo, level_bo]
  rfl

theorem objects_bo (b : Bool) (r : Rule) (f : Id → Option Id) (st : Start)
    (rows : Option (List Item)) : r.objects b (bo f st) rows = r.objects b st rows := by
  rcases bo_cases f st with h | ⟨v, d, bb, hp, h⟩
  · rw [h]
  · unfold Rule.objects
    rw [h, hp]
    cases v <;> cases r <;> cases rows <;> cases b <;>
      first | rfl | simp [Rule.reads, Rule.says, Rule.actOnly, staleUnder, hp]

theorem oncePerSlot_bo (a : Act) (f : Id → Option Id) :
    oncePerSlot (a.withBasedOn f) = oncePerSlot a := by
  unfold oncePerSlot
  rw [withBasedOn_starts, List.filterMap_map]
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
  simp only [statesOf_bo, startsState_bo, oncePerSlot_bo, mayMake_bo, withBasedOn_starts,
    List.length_map, List.isEmpty_map, List.all_map, List.any_map, Function.comp_def, bo_kind,
    bo_holder, objects_bo]
  rfl

/-- Law 39. -/
theorem theCodeDoesNotCheckBasedOn : Machine.Laws.theCodeDoesNotCheckBasedOn := by
  intro base s a f hv
  rw [judge_eq, judge_eq, liveWith_bo, Backed_bo _ _ _ _ _ _ _ hv, placed_bo, refuser_bo,
    levelAt_bo]
  rfl

end Machine.Proofs.Laws
