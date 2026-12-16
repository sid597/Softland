import Machine.Contract
import Machine.Reached
import Machine.Proofs.Ed3.Reached_Proofs

/-!
# More invariants of a reached state (run 4, stage 3, the tier after two)

Proved here, each through the contract (`Line.step_state`, `judge_taken_live`,
`judge_taken_backed`, `Backed_starts`, `startBacked_*`) and
`Reached_Proofs.reached_of_step`:

- `sound_reached_of`: every reached state is sound (`State.sound`: ids differ,
  only started ids are ended, what hangs names a started id and sits in no
  slot, and hangs on an earlier ownership or permission), for every table
  whose kinds last and are started as in `Table.v3` (so `.v3` and `.v5`).
  This is "a taken act keeps `State.sound`" (`sound_take`).
- `stamped_reached`: every item of a reached state is stamped at or before the
  point its place has reached (so every item on the fixed path is stamped at
  or before the line's reached point there), for every table.
- `reachedWhole_points`: every point of a reached base's record is the policy
  of a state (`policyOf`), and so (`makers_of_reached`) every row of `makers`
  the judge reads at a reached line is a person's own, or an agent's.

- `theBaseStaysPlacedAndSound_of` (`_v3`, `_v5`): the base's invariant of
  `Reached.lean`, whole (`policyPlaced_reached`, `sound_reached_of`,
  `baseLast_inv`).
- `noSystemRight_reached`: no ownership, permission given or lent, hand or
  right to make lanes of a reached state is `:system`'s.
- `rootHolder_person_reached` (through `rootHolder_top`, `hangs_member`,
  `distinct_id_inj`): the top of every lend chain is a person's item, whatever
  the fuel; `rootHolder_notSystem` is the form the hold's `writerOf` uses.
- `unmadeNoOwnership_reached`: a reached line that is not made holds no
  ownership.

Not proved here (see `R4/sections/stuck-invariants.md`):
`aPersonHoldsOneOwnership`, `everyReachedStateIsWellMade` (both wait on the
owner state: `ownersAsSaid`, `oneOwnerSlot`), and "every lend chain ends
within the line's length" as a bound on the fuel.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.Invariants

open Machine Machine.Contract Machine.Proofs.Ed3.Reached

/-! ## Small tools -/

theorem or_of_hangs {b x : Bool} (h : b = true → x = true) : (!b || x) = true := by
  cases b <;> simp_all

theorem hangs_or {b x : Bool} (h : (!b || x) = true) (hb : b = true) : x = true := by
  subst hb; simpa using h

theorem find_some {started : List Item} {j : Id} {x : Item} (h : find started j = some x) :
    x ∈ started ∧ x.id = j := by
  unfold find at h
  exact ⟨List.mem_of_find?_eq_some h, by simpa using List.find?_some h⟩

theorem find_isSome_of_mem {L : List Item} {j : Id} {x : Item} (hx : x ∈ L) (hid : x.id = j) :
    (find L j).isSome = true := by
  unfold find
  exact List.find?_isSome.mpr ⟨x, hx, by simp [hid]⟩

theorem srcFound_mono {S N : List Item} {src : Option Id}
    (h : (src.bind (find S)).isSome = true) : (src.bind (find (S ++ N))).isSome = true := by
  cases src with
  | none => exact absurd h (by simp)
  | some j =>
    have h' : (find S j).isSome = true := h
    obtain ⟨x, hx⟩ := Option.isSome_iff_exists.mp h'
    exact find_isSome_of_mem (List.mem_append_left _ (find_some hx).1) (find_some hx).2

theorem distinct_append : ∀ (l₁ l₂ : List Id), distinct l₁ = true → distinct l₂ = true →
    (∀ x ∈ l₂, l₁.contains x = false) → distinct (l₁ ++ l₂) = true
  | [], _, _, h2, _ => h2
  | x :: xs, l₂, h1, h2, h3 => by
    simp only [distinct, Bool.and_eq_true, Bool.not_eq_true'] at h1
    have hx : (xs ++ l₂).contains x = false := by
      cases hc : (xs ++ l₂).contains x with
      | false => rfl
      | true =>
        exfalso
        rcases List.mem_append.mp (List.contains_iff_mem.mp hc) with h | h
        · have := List.contains_iff_mem.mpr h
          rw [h1.1] at this; cases this
        · have h4 : (x :: xs).contains x = true :=
            List.contains_iff_mem.mpr (List.mem_cons_self ..)
          rw [h3 x h] at h4; cases h4
    have ih := distinct_append xs l₂ h1.2 h2 (fun y hy => by
      have h4 := h3 y hy
      cases hc : xs.contains y with
      | false => rfl
      | true =>
        exfalso
        have h5 : (x :: xs).contains y = true :=
          List.contains_iff_mem.mpr (List.mem_cons_of_mem _ (List.contains_iff_mem.mp hc))
        rw [h4] at h5; cases h5)
    show (!(xs ++ l₂).contains x && distinct (xs ++ l₂)) = true
    rw [Bool.and_eq_true]
    exact ⟨congrArg (fun b => !b) hx, ih⟩

theorem contains_map_append {S N : List Item} {e : Id}
    (h : (S.map (·.id)).contains e = true) : ((S ++ N).map (·.id)).contains e = true := by
  apply List.contains_iff_mem.mpr
  rw [List.map_append]
  exact List.mem_append_left _ (List.contains_iff_mem.mp h)

/-! ## The item a taken act makes of a start -/

/-- What `State.take` writes for one start. -/
def itemOf (a : Act) (now : Stamp) (root : Party) (st : Start) : Item :=
  { st with place := a.place, stamp := now, root := root,
            giver := if isPermission st.kind then some a.sender.who else none,
            givenFrom := if isPermission st.kind && !st.hangs then st.src else none,
            lentFrom := if isPermission st.kind && st.hangs then st.src else none }

theorem take_started_itemOf (s : State) (a : Act) (now : Stamp) (root : Party) :
    (s.take a now root).started = s.started ++ a.starts.map (itemOf a now root) := rfl

theorem map_id_itemOf (a : Act) (now : Stamp) (root : Party) (l : List Start) :
    (l.map (itemOf a now root)).map (·.id) = l.map (·.id) := by
  induction l with
  | nil => rfl
  | cons x xs ih => exact congrArg (x.id :: ·) ih

/-! ## `hangsOnEarlier`, one item at a time -/

/-- The test `hangsOnEarlier` makes of one item, given what came before it. -/
def hangOk (it : Item) (seen : List (Id × Kind)) : Bool :=
  !it.hangs ||
    it.src.any (fun j => seen.any (fun x =>
      x.1 == j && (x.2 == .ownership || x.2 == .given || x.2 == .lent ||
        (x.2 == .hand && (match it.payload with
                          | .body (.piece _) => true
                          | _ => false)) ||
        (x.2 == .maker && it.payload == .body .none))))

theorem hangsOnEarlier_cons (it : Item) (rest : List Item) (seen : List (Id × Kind)) :
    hangsOnEarlier (it :: rest) seen =
      (hangOk it seen && hangsOnEarlier rest ((it.id, it.kind) :: seen)) := rfl

theorem hangs_new : ∀ (N : List Item) (seen : List (Id × Kind)),
    (∀ it ∈ N, ∀ seen', (∀ x ∈ seen, x ∈ seen') → hangOk it seen' = true) →
    hangsOnEarlier N seen = true
  | [], _, _ => rfl
  | it :: rest, seen, h => by
    rw [hangsOnEarlier_cons, Bool.and_eq_true]
    exact ⟨h it (List.mem_cons_self ..) seen (fun _ hx => hx),
      hangs_new rest _ (fun it' hit' seen' hsub =>
        h it' (List.mem_cons_of_mem _ hit') seen'
          (fun x hx => hsub x (List.mem_cons_of_mem _ hx)))⟩

theorem hangs_append : ∀ (S : List Item) (seen : List (Id × Kind)) (N : List Item),
    hangsOnEarlier S seen = true →
    (∀ seen', (∀ x ∈ seen, x ∈ seen') → (∀ y ∈ S, (y.id, y.kind) ∈ seen') →
      hangsOnEarlier N seen' = true) →
    hangsOnEarlier (S ++ N) seen = true
  | [], seen, _, _, hN => hN seen (fun _ h => h) (fun _ h => nomatch h)
  | x :: xs, seen, N, hS, hN => by
    rw [hangsOnEarlier_cons, Bool.and_eq_true] at hS
    show hangsOnEarlier (x :: (xs ++ N)) seen = true
    rw [hangsOnEarlier_cons, Bool.and_eq_true]
    refine ⟨hS.1, hangs_append xs _ N hS.2 (fun seen' h1 h2 =>
      hN seen' (fun z hz => h1 z (List.mem_cons_of_mem _ hz)) (fun y hy => ?_))⟩
    rcases List.mem_cons.mp hy with rfl | hy
    · exact h1 _ (List.mem_cons_self ..)
    · exact h2 y hy

/-! ## What a start that hangs hangs on -/

theorem whileSource_kinds : ∀ k : Kind, (Table.v3.entry k).lasts = .whileSource →
    k = .lent ∨ k = .release ∨ k = .voice := by
  intro k; cases k <;> decide

theorem rightOn_kind {it : Item} {pl : Place} (h : (rightOn it pl).isSome = true) :
    it.kind = .ownership ∨ it.kind = .given ∨ it.kind = .lent := by
  unfold rightOn at h
  by_cases h1 : it.kind = .ownership
  · exact Or.inl h1
  · by_cases h2 : it.kind = .given
    · exact Or.inr (Or.inl h2)
    · by_cases h3 : it.kind = .lent
      · exact Or.inr (Or.inr h3)
      · cases pl <;> simp [h1, h2, h3] at h

theorem rightNow_isSome {started : List Item} {it : Item} {pl : Place} {s : Right}
    (h : rightNow started it pl = some s) : (rightOn it pl).isSome = true := by
  unfold rightNow at h
  cases hr : rightOn it pl with
  | none => rw [hr] at h; simp at h
  | some r => rfl

theorem handOf_kind {it : Item} {k : Kind} (h : handOf it = some k) :
    it.kind = .hand ∨ it.kind = .lent := by
  unfold handOf at h
  by_cases h1 : it.kind = .hand
  · exact Or.inl h1
  · by_cases h2 : it.kind = .lent
    · exact Or.inr h2
    · simp [h1, h2] at h

/-- The item a lend, a release or a lent voice is made from is one the sender
stands on, so an item of the line. -/
theorem srcItem_mem {a : Act} {started : List Item} {src : Option Id} {x : Item}
    (h : src.bind (fun i => (stood a started).find? (fun it => it.id == i)) = some x) :
    ∃ j, src = some j ∧ x ∈ started ∧ x.id = j := by
  cases src with
  | none => simp at h
  | some j =>
    have h' : (stood a started).find? (fun it => it.id == j) = some x := h
    refine ⟨j, rfl, ?_, by simpa using List.find?_some h'⟩
    have hm := List.mem_of_find?_eq_some h'
    simp only [stood, List.mem_filter, List.mem_filterMap] at hm
    obtain ⟨⟨i, -, hi⟩, -⟩ := hm
    exact (find_some hi).1

/-- What a start by `.lend` is made from: an ownership, something given or
lent, a hand (for a piece), or a right to make lanes (with no body). -/
theorem lend_source {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)}
    (hc : codeStarter t st.kind (t.entry st.kind).startedBy = .lend)
    (h : starterOk t a started sent ended now si st outside roots = true) :
    ∃ x, st.src.bind (fun i => (stood a started).find? (fun it => it.id == i)) = some x ∧
      (x.kind = .ownership ∨ x.kind = .given ∨ x.kind = .lent ∨
        (x.kind = .hand ∧ ∃ k, st.payload = .body (.piece k)) ∨
        (x.kind = .maker ∧ st.payload = .body .none)) := by
  simp only [starterOk, hc] at h
  generalize hsi : st.src.bind (fun i => (stood a started).find? (fun it => it.id == i)) =
    srcItem at h
  cases srcItem with
  | none =>
    exfalso
    cases hp : st.payload with
    | names c u => rw [hp] at h; simp at h
    | body bd => rw [hp] at h; cases bd <;> simp at h
  | some x =>
    refine ⟨x, rfl, ?_⟩
    cases hp : st.payload with
    | names c u => rw [hp] at h; simp at h
    | body bd =>
      rw [hp] at h
      cases bd with
      | right r =>
        cases hr : rightNow started x a.place with
        | none => simp [hr] at h
        | some s =>
          rcases rightOn_kind (rightNow_isSome hr) with h1 | h1 | h1
          · exact Or.inl h1
          · exact Or.inr (Or.inl h1)
          · exact Or.inr (Or.inr (Or.inl h1))
      | piece k =>
        have h1 : handOf x = some k := by
          simp only [Bool.and_eq_true, beq_iff_eq] at h
          exact h.1.1
        rcases handOf_kind h1 with hk | hk
        · exact Or.inr (Or.inr (Or.inr (Or.inl ⟨hk, k, rfl⟩)))
        · exact Or.inr (Or.inr (Or.inl hk))
      | none =>
        have h1 : x.kind = .maker ∨ (x.kind = .lent ∧ x.payload = .body .none) := by
          simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at h
          exact h.1.1
        rcases h1 with hk | ⟨hk, -⟩
        · exact Or.inr (Or.inr (Or.inr (Or.inr ⟨hk, rfl⟩)))
        · exact Or.inr (Or.inr (Or.inl hk))
      | _ => simp at h

/-- A voice that is backed names a started ownership as its source. -/
theorem voice_source {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} (hk : st.kind = .voice)
    (h : payloadOk t a started ended si st = true) :
    ∃ x, st.src.bind (find started) = some x ∧ x.kind = .ownership := by
  unfold payloadOk at h
  rcases st with ⟨id, kind, holder, payload, slot, src, hangs, replaces⟩
  simp only at hk
  subst hk
  rcases payload with ⟨bd⟩ | ⟨c, u⟩
  · cases bd <;> simp at h
  · simp only [Bool.and_eq_true] at h
    have h2 := h.1.1.2
    simp only [Option.any_eq_true] at h2
    obtain ⟨x, hx, hxs⟩ := h2
    refine ⟨x, hx, ?_⟩
    simp only [Bool.and_eq_true, beq_iff_eq] at hxs
    exact hxs.1.1

/-- **What hangs, hangs on an item of the line** of a kind `hangsOnEarlier`
admits, for every table whose kinds last and are started as in `Table.v3`. -/
theorem hang_source {t : Table}
    (hl : ∀ k, (t.entry k).lasts = (Table.v3.entry k).lasts)
    (hs : ∀ k, codeStarter t k (t.entry k).startedBy =
      codeStarter Table.v3 k (Table.v3.entry k).startedBy)
    {a : Act} {started : List Item} {sent : List Sent} {ended : List Id} {now : Stamp}
    {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)}
    (h : startBacked t a started sent ended now si st outside roots = true)
    (hh : st.hangs = true) :
    ∃ j x, st.src = some j ∧ x ∈ started ∧ x.id = j ∧
      (x.kind = .ownership ∨ x.kind = .given ∨ x.kind = .lent ∨
        (x.kind = .hand ∧ ∃ k, st.payload = .body (.piece k)) ∨
        (x.kind = .maker ∧ st.payload = .body .none)) := by
  have hw := startBacked_hangs h hh
  rw [hl] at hw
  rcases whileSource_kinds st.kind hw with hk | hk | hk
  · have hc : codeStarter t st.kind (t.entry st.kind).startedBy = .lend := by
      rw [hs, hk]; decide
    obtain ⟨x, hx, hkx⟩ := lend_source hc (startBacked_starterOk h)
    obtain ⟨j, hj, hm, hid⟩ := srcItem_mem hx
    exact ⟨j, x, hj, hm, hid, hkx⟩
  · have hc : codeStarter t st.kind (t.entry st.kind).startedBy = .lend := by
      rw [hs, hk]; decide
    obtain ⟨x, hx, hkx⟩ := lend_source hc (startBacked_starterOk h)
    obtain ⟨j, hj, hm, hid⟩ := srcItem_mem hx
    exact ⟨j, x, hj, hm, hid, hkx⟩
  · obtain ⟨x, hx, hkx⟩ := voice_source hk (startBacked_payloadOk h)
    obtain ⟨j, hj, hfj⟩ := Option.bind_eq_some_iff.mp hx
    exact ⟨j, x, hj, (find_some hfj).1, (find_some hfj).2, Or.inl hkx⟩

/-! ## A taken act keeps `State.sound` -/

theorem sound_take {t : Table}
    (hl : ∀ k, (t.entry k).lasts = (Table.v3.entry k).lasts)
    (hs : ∀ k, codeStarter t k (t.entry k).startedBy =
      codeStarter Table.v3 k (Table.v3.entry k).startedBy)
    {s : State} {a : Act} {now now' : Stamp} {root : Party} {m : Stale} {outside : List Id}
    {sent : List Sent} {si : SignIns} {roots : List (Id × Nat)}
    (hL : liveWith m a s.started s.ended outside = true)
    (hB : ∀ st ∈ a.starts,
      startBacked t a s.started sent s.ended now' si st outside roots = true)
    (h : s.sound = true) : (s.take a now root).sound = true := by
  simp only [State.sound, Bool.and_eq_true] at h ⊢
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
  rw [take_started_itemOf, take_ended]
  refine ⟨⟨⟨?_, ?_⟩, ?_⟩, ?_⟩
  · rw [List.map_append, map_id_itemOf]
    refine distinct_append _ _ h1 (liveWith_distinct hL) ?_
    intro x hx
    obtain ⟨st, hst, rfl⟩ := List.mem_map.mp hx
    exact liveWith_starts_new hL st hst
  · simp only [List.all_append, Bool.and_eq_true, List.all_eq_true]
    exact ⟨fun e he => contains_map_append (List.all_eq_true.mp h2 e he),
      fun e he => contains_map_append (liveWith_ends_live hL e he).1⟩
  · rw [List.all_eq_true]
    intro it hit
    rcases List.mem_append.mp hit with hit | hit
    · have ho := List.all_eq_true.mp h3 it hit
      simp only [Bool.and_eq_true] at ho ⊢
      exact ⟨or_of_hangs (fun hh => srcFound_mono (hangs_or ho.1 hh)), ho.2⟩
    · obtain ⟨st, hst, rfl⟩ := List.mem_map.mp hit
      simp only [Bool.and_eq_true]
      constructor
      · apply or_of_hangs
        intro hh
        obtain ⟨j, x, hsrc, hx, hxid, -⟩ := hang_source hl hs (hB st hst) hh
        show (st.src.bind (find (s.started ++ a.starts.map (itemOf a now root)))).isSome = true
        rw [hsrc]
        exact find_isSome_of_mem (List.mem_append_left _ hx) hxid
      · show (st.slot.isNone || !(st.hangs || st.kind == .given || st.kind == .lent)) = true
        rcases shapeOk_iff.mp (startBacked_shapeOk (hB st hst)) with
          ⟨-, -, -, h5⟩ | ⟨h5, h6, -⟩ | ⟨-, -, -, h5⟩
        · simp [h5]
        · have hg : st.kind ≠ .given := fun hk => by
            rw [hk, hl] at h5; exact absurd h5 (by decide)
          have hle : st.kind ≠ .lent := fun hk => by
            rw [hk, hl] at h5; exact absurd h5 (by decide)
          simp [h6, hg, hle]
        · simp [h5]
  · refine hangs_append _ _ _ h4 (fun seen' _ hS => hangs_new _ _ (fun it hit seen'' hsub => ?_))
    obtain ⟨st, hst, rfl⟩ := List.mem_map.mp hit
    unfold hangOk
    apply or_of_hangs
    intro hh
    obtain ⟨j, x, hsrc, hx, hxid, hk⟩ := hang_source hl hs (hB st hst) hh
    have e : (itemOf a now root st).src = some j := hsrc
    rw [e]
    show List.any seen'' _ = true
    rw [List.any_eq_true]
    refine ⟨(x.id, x.kind), hsub _ (hS x hx), ?_⟩
    subst hxid
    rcases hk with hk | hk | hk | ⟨hk, k, hp⟩ | ⟨hk, hp⟩
    · simp [hk]
    · simp [hk]
    · simp [hk]
    · have hp' : (itemOf a now root st).payload = .body (.piece k) := hp
      simp [hk, hp']
    · have hp' : (itemOf a now root st).payload = .body .none := hp
      simp [hk, hp']

theorem sound_step {t : Table}
    (hl : ∀ k, (t.entry k).lasts = (Table.v3.entry k).lasts)
    (hs : ∀ k, codeStarter t k (t.entry k).startedBy =
      codeStarter Table.v3 k (Table.v3.entry k).startedBy)
    (b : BaseRecord) (l : Line) (a : Act) (h : l.state.sound = true) :
    (l.step t b a).state.sound = true := by
  rcases Line.step_state t b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    exact sound_take hl hs (judge_taken_live hj) (Backed_starts (judge_taken_backed hj)) h

theorem wellMade_sound {s : State} (h : s.wellMade = true) : s.sound = true := by
  simp only [State.wellMade, Bool.and_eq_true] at h
  exact h.1.1.1.1.1

/-- **Every reached state is sound**, for every table whose kinds last and are
started as in `Table.v3`. -/
theorem sound_reached_of {t : Table}
    (hl : ∀ k, (t.entry k).lasts = (Table.v3.entry k).lasts)
    (hs : ∀ k, codeStarter t k (t.entry k).startedBy =
      codeStarter Table.v3 k (Table.v3.entry k).startedBy) :
    ∀ s, Reached t s → s.sound = true :=
  reached_of_step (P := fun s => s.sound = true)
    (fun _ hd => wellMade_sound (Deploy.ok_wellMade hd)) rfl (sound_step hl hs)

theorem sound_reached_v3 : ∀ s, Reached Table.v3 s → s.sound = true :=
  sound_reached_of (fun _ => rfl) (fun _ => rfl)

theorem sound_reached_v5 : ∀ s, Reached Table.v5 s → s.sound = true :=
  sound_reached_of (fun _ => rfl) (fun _ => rfl)

/-- The parts of `State.sound` a proof most uses. -/
theorem sound_parts {s : State} (h : s.sound = true) :
    distinct (s.started.map (·.id)) = true ∧
      (∀ e ∈ s.ended, (s.started.map (·.id)).contains e = true) ∧
      hangsOnEarlier s.started [] = true := by
  simp only [State.sound, Bool.and_eq_true] at h
  exact ⟨h.1.1.1, List.all_eq_true.mp h.1.1.2, h.2⟩

/-! ## Every item is stamped at or before the point its place has reached -/

/-- Every item is stamped at or before the point its place has reached. -/
def StampedBefore (s : State) : Prop :=
  ∀ it ∈ s.started, it.stamp.le (reachedOf s it.place)

theorem le_later_left (a b : Stamp) : a.le (a.later b) := by
  unfold Stamp.le Stamp.later
  exact ⟨Nat.le_max_left _ _, Nat.le_max_left _ _, Nat.le_max_left _ _⟩

theorem le_later_right {c b : Stamp} (a : Stamp) (h : c.le b) : c.le (a.later b) := by
  unfold Stamp.le at h ⊢
  unfold Stamp.later
  exact ⟨Nat.le_trans h.1 (Nat.le_max_right _ _), Nat.le_trans h.2.1 (Nat.le_max_right _ _),
    Nat.le_trans h.2.2 (Nat.le_max_right _ _)⟩

theorem le_of_zero (b : Stamp) : ({} : Stamp).le b := by
  unfold Stamp.le
  exact ⟨Nat.zero_le _, Nat.zero_le _, Nat.zero_le _⟩

theorem find_filter_ne (L : List (Place × Stamp)) (p q : Place) (h : q ≠ p) :
    (L.filter (fun r => r.1 != p)).find? (fun r => r.1 == q) =
      L.find? (fun r => r.1 == q) := by
  induction L with
  | nil => rfl
  | cons r rest ih =>
    by_cases h1 : r.1 = p
    · have hq : (r.1 == q) = false := beq_false_of_ne (fun e => h (e.symm.trans h1))
      have hp : (r.1 != p) = false := by simp [h1]
      simp only [List.filter_cons, List.find?_cons, hq, hp, Bool.false_eq_true, ↓reduceIte]
      exact ih
    · have hp : (r.1 != p) = true := by simpa using h1
      cases hq : (r.1 == q) with
      | true => simp only [List.filter_cons, List.find?_cons, hq, hp, ↓reduceIte]
      | false =>
        simp only [List.filter_cons, List.find?_cons, hq, hp, ↓reduceIte]
        exact ih

/-- What a place has reached after a taken act: the act's place moves to the
later of the judging point and where it was; every other place stays. -/
theorem reachedOf_take (s : State) (a : Act) (now : Stamp) (root : Party) (pl : Place) :
    reachedOf (s.take a now root) pl =
      if pl = a.place then now.later (reachedOf s a.place) else reachedOf s pl := by
  have e : reachedOf (s.take a now root) pl =
      ((((a.place, now.later (reachedOf s a.place)) ::
        s.reached.filter (fun r => r.1 != a.place)).find? (fun r => r.1 == pl)).map
          (·.2)).getD {} := rfl
  rw [e]
  by_cases h : pl = a.place
  · have hb : (a.place == pl) = true := by simp [h]
    simp only [List.find?_cons, hb, if_pos h]
    rfl
  · have hb : (a.place == pl) = false := beq_false_of_ne (fun e' => h e'.symm)
    simp only [List.find?_cons, hb, if_neg h, find_filter_ne _ _ _ h]
    rfl

theorem stamped_step {t : Table} (b : BaseRecord) (l : Line) (a : Act)
    (h : StampedBefore l.state) : StampedBefore (l.step t b a).state := by
  rcases Line.step_state t b l a with he | ⟨-, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit
    rw [reachedOf_take]
    rcases mem_take_started hit with hit | ⟨st, -, -, hpl, hstamp, -⟩
    · by_cases hp : it.place = (t.idsOf a).place
      · rw [if_pos hp, ← hp]; exact le_later_right _ (h it hit)
      · rw [if_neg hp]; exact h it hit
    · rw [if_pos hpl, hstamp]; exact le_later_left _ _

theorem deploy_stamps {d : Deploy} : ∀ it ∈ d.state.started, it.stamp = {} := by
  intro it hit
  simp only [Deploy.state, State.base3, List.mem_append, List.mem_map, List.mem_singleton,
    or_assoc] at hit
  rcases hit with ⟨_, -, rfl⟩ | rfl | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ <;> rfl

/-- **Every item of a reached state is stamped at or before the point its
place has reached**, for every table. -/
theorem stamped_reached {t : Table} : ∀ s, Reached t s → StampedBefore s :=
  reached_of_step (P := StampedBefore)
    (fun _ _ it hit => by rw [deploy_stamps it hit]; exact le_of_zero _)
    (fun _ hit => nomatch hit) stamped_step

/-- Every item on the fixed path of a reached state is stamped at or before
the line's reached point there. -/
theorem fixedStamped_reached {t : Table} {s : State} (h : Reached t s) :
    ∀ it ∈ s.started, it.place = .fixed → it.stamp.le (reachedOf s .fixed) := by
  intro it hit hp
  have := stamped_reached s h it hit
  rw [hp] at this
  exact this

/-! ## The base's record: every point is the policy of a state -/

private theorem ite_append_one {α : Type} (c : Prop) [Decidable c] (b : List α) (u : α) :
    (if c then b ++ [u] else b) = b ∨ (if c then b ++ [u] else b) = b ++ [u] := by
  by_cases h : c
  · exact Or.inr (if_pos h)
  · exact Or.inl (if_neg h)

/-- One act of the base leaves its record, or adds the policy of its state. -/
theorem baseStep_snd (t : Table) (x : Line × BaseRecord) (a : Act) :
    (baseStep t x a).2 = x.2 ∨
      (baseStep t x a).2 = x.2 ++ [policyOf (baseStep t x a).1.state] := by
  unfold baseStep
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

/-- **Every point of a reached base's record is the policy of a state.** -/
theorem reachedWhole_points {t : Table} {w : Whole} (hw : ReachedWhole t w) :
    ∀ p ∈ w.base.2, ∃ s, p = policyOf s := by
  obtain ⟨d, ns, h, -, -, rfl⟩ := hw
  refine baseRecord_inv (Q := fun p => ∃ s, p = policyOf s) (fun s => ⟨s, rfl⟩) h _ ?_
  intro p hp
  have hp' : p ∈ [policyOf d.state] := hp
  exact ⟨_, List.mem_singleton.mp hp'⟩

/-- What holds of every point of a record and of the empty policy holds of the
record read at any point. -/
theorem at_point {b : BaseRecord} {Q : Policy → Prop} (h : ∀ p ∈ b, Q p) (h0 : Q {})
    (n : Nat) : Q (b.at n) := by
  unfold BaseRecord.at
  rw [List.getD_eq_getElem?_getD]
  cases hg : b[min n (b.length - 1)]? with
  | none => exact h0
  | some p => exact h p (List.mem_of_getElem? hg)

/-- A row of `makers` in the policy of a state is a person's own, or an
agent's (laws 55, 60): `policyOf` writes no other. -/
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

/-- **Every party of `makers` in a reached base's record, read at any point,
is a person (her own right) or an agent.** -/
theorem makers_of_reachedWhole {t : Table} {w : Whole} (hw : ReachedWhole t w) (n : Nat) :
    ∀ m ∈ (w.base.2.at n).makers, m.2.1 = .person m.2.2 ∨ ∃ k, m.2.1 = .agent k :=
  at_point (Q := fun p => ∀ m ∈ p.makers, m.2.1 = .person m.2.2 ∨ ∃ k, m.2.1 = .agent k)
    (fun p hp => by
      obtain ⟨s, rfl⟩ := reachedWhole_points hw p hp
      exact policyOf_makers s)
    (fun m hm => by
      have h' : m ∈ ([] : List (Id × Party × Nat)) := hm
      cases h') n

/-- The same, of the record beside a reached line of the base or of a lane. -/
theorem makers_of_reached {t : Table} {b : BaseRecord} {l : Line}
    (h : ReachedBase t b l ∨ ReachedLane t b l) (n : Nat) :
    ∀ m ∈ (b.at n).makers, m.2.1 = .person m.2.2 ∨ ∃ k, m.2.1 = .agent k := by
  rcases h with ⟨w, hw, he⟩ | ⟨w, _, hw, rfl, -⟩
  · have hb : w.base.2 = b := by rw [he]
    subst hb
    exact makers_of_reachedWhole hw n
  · exact makers_of_reachedWhole hw n

/-! ## The base's invariant: `theBaseStaysPlacedAndSound` (laws 3, 7, 22, 56) -/

theorem readByPolicy_sits : ∀ k : Kind, k.readByPolicy = true →
    ((Table.v3.entry k).sits = .policy ∨ (Table.v3.entry k).sits = .person) ∧
      k ≠ .lent ∧ k ≠ .release := by
  intro k; cases k <;> decide

/-- An act that is placed and starts an item the policy is read from sits in
the policy or in a person's record. -/
theorem placed_policyKind {t : Table}
    (hsit : ∀ k, (t.entry k).sits = (Table.v3.entry k).sits)
    {a : Act} {started : List Item} (h : placed t a started = true) {st : Start}
    (hst : st ∈ a.starts) (hk : st.kind.readByPolicy = true) :
    a.place = .policy ∨ ∃ p, a.place = .person p := by
  obtain ⟨hs, hnl, hnr⟩ := readByPolicy_sits st.kind hk
  simp only [placed, Bool.and_eq_true, List.all_eq_true] at h
  have h1 := h.1 st hst
  rw [hsit] at h1
  rcases hs with hs | hs <;> rw [hs] at h1 <;> cases hp : a.place <;> simp_all [Sits.admits]

theorem policyPlaced_step {t : Table}
    (hsit : ∀ k, (t.entry k).sits = (Table.v3.entry k).sits)
    (b : BaseRecord) (l : Line) (a : Act) (h : policyPlaced l.state = true) :
    policyPlaced (l.step t b a).state = true := by
  rcases Line.step_state t b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    unfold policyPlaced at h ⊢
    rw [List.all_eq_true] at h ⊢
    intro it hit
    rcases mem_take_started hit with hit | ⟨st, hst, hts, hpl, -, -⟩
    · exact h it hit
    · cases hk : it.kind.readByPolicy with
      | false => simp [hk]
      | true =>
        have hpd := Backed_placed (judge_taken_backed hj)
        subst hts
        rcases placed_policyKind hsit hpd hst hk with hp | ⟨p, hp⟩
        · have e : it.place = .policy := hpl.trans hp
          simp [e]
        · have e : it.place = .person p := hpl.trans hp
          simp [e, Place.owner?]

theorem policyPlaced_deploy (d : Deploy) : policyPlaced d.state = true := by
  unfold policyPlaced
  rw [List.all_eq_true]
  intro it hit
  simp only [Deploy.state, State.base3, List.mem_append, List.mem_map, List.mem_singleton,
    or_assoc] at hit
  rcases hit with ⟨_, -, rfl⟩ | rfl | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ <;> rfl

/-- Every item the policy is read from, in a reached state, sits in the policy
or in a person's record. -/
theorem policyPlaced_reached {t : Table}
    (hsit : ∀ k, (t.entry k).sits = (Table.v3.entry k).sits) :
    ∀ s, Reached t s → policyPlaced s = true :=
  reached_of_step (P := fun s => policyPlaced s = true)
    (fun d _ => policyPlaced_deploy d) rfl (policyPlaced_step hsit)

/-- A step of a line leaves the state, or adds one entry to the record, a
taken one. -/
theorem line_step_cases (t : Table) (b : BaseRecord) (l : Line) (a : Act) :
    (l.step t b a).state = l.state ∨
      ((l.step t b a).record.length = l.record.length + 1 ∧
        (l.step t b a).record.getLast?.any (·.verdict == .taken) = true) := by
  unfold Line.step
  split
  · rename_i v _
    by_cases hv : v = .taken
    · right; subst hv; simp
    · left; simp [hv]
  · left; rfl

theorem last_of_step {t : Table} {b : BaseRecord} {l : Line} {a' : Act} {pl : Bool}
    (h : b.getLast? = some (policyOf l.state)) :
    (if (!t.pointsOnChange ||
          ((pl || policyOf (l.step t b a').state != policyOf l.state) &&
            (l.step t b a').record.length == l.record.length + 1 &&
            (l.step t b a').record.getLast?.any (·.verdict == .taken))) = true
      then b ++ [policyOf (l.step t b a').state] else b).getLast? =
      some (policyOf (l.step t b a').state) := by
  split
  · simp
  · rename_i hc
    rw [h]
    by_cases hp : policyOf (l.step t b a').state = policyOf l.state
    · rw [hp]
    · exfalso
      apply hc
      rcases line_step_cases t b l a' with e | ⟨e1, e2⟩
      · rw [e] at hp; exact absurd rfl hp
      · simp [e1, e2, hp]

/-- The newest point of the base's record is the policy its state holds, after
one act of the base as before it. -/
theorem baseStep_last (t : Table) (x : Line × BaseRecord) (a : Act)
    (h : x.2.getLast? = some (policyOf x.1.state)) :
    (baseStep t x a).2.getLast? = some (policyOf (baseStep t x a).1.state) := by
  unfold baseStep
  exact last_of_step h

theorem baseLast_inv {t : Table} : ∀ (h : List Arrival) (w : Whole),
    w.base.2.getLast? = some (policyOf w.base.1.state) →
    (Whole.run t w h).base.2.getLast? = some (policyOf (Whole.run t w h).base.1.state) := by
  intro h
  induction h with
  | nil => intro w hw; exact hw
  | cons x rest ih =>
    intro w hw
    apply ih (w.step t x)
    cases x with
    | base a => exact baseStep_last t w.base a hw
    | lane m a => exact hw

/-- **`theBaseStaysPlacedAndSound`** (`Reached.lean`), for every table whose
kinds sit, last and are started as in `Table.v3`. -/
theorem theBaseStaysPlacedAndSound_of {t : Table}
    (hl : ∀ k, (t.entry k).lasts = (Table.v3.entry k).lasts)
    (hs : ∀ k, codeStarter t k (t.entry k).startedBy =
      codeStarter Table.v3 k (Table.v3.entry k).startedBy)
    (hsit : ∀ k, (t.entry k).sits = (Table.v3.entry k).sits) :
    theBaseStaysPlacedAndSound t := by
  rintro b l ⟨w, hw, he⟩
  have hr : Reached t l.state := ⟨b, l, Or.inl ⟨w, hw, he⟩, rfl⟩
  refine ⟨policyPlaced_reached hsit _ hr, sound_reached_of hl hs _ hr, ?_⟩
  obtain ⟨d, ns, h, -, -, rfl⟩ := hw
  have hlast := baseLast_inv (t := t) h (Whole.begin d ns) rfl
  rw [he] at hlast
  exact hlast

theorem theBaseStaysPlacedAndSound_v3 : theBaseStaysPlacedAndSound Table.v3 :=
  theBaseStaysPlacedAndSound_of (fun _ => rfl) (fun _ => rfl) (fun _ => rfl)

theorem theBaseStaysPlacedAndSound_v5 : theBaseStaysPlacedAndSound Table.v5 :=
  theBaseStaysPlacedAndSound_of (fun _ => rfl) (fun _ => rfl) (fun _ => rfl)

/-! ## No right is `:system`'s, and the top of a lend chain is not `:system` -/

/-- The kinds a chain of lends passes through (`hangsOnEarlier`). -/
def chainKind (k : Kind) : Bool :=
  k == .ownership || k == .given || k == .lent || k == .hand || k == .maker

/-- No ownership, nothing given or lent, no hand and no right to make lanes is
held by `:system` (law 23). -/
def NoSystemRight (s : State) : Prop :=
  ∀ it ∈ s.started, chainKind it.kind = true → it.holder ≠ .system

theorem payload_holder {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} (h : payloadOk t a started ended si st = true)
    (hk : st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release ∨ st.kind = .hand ∨
      st.kind = .maker ∨ st.kind = .vault) : st.holder ≠ .system := by
  unfold payloadOk at h
  rcases st with ⟨id, kind, holder, payload, slot, src, hangs, replaces⟩
  intro hsys
  simp only at hk hsys
  subst hsys
  rcases hk with rfl | rfl | rfl | rfl | rfl | rfl <;>
    (rcases payload with ⟨bd⟩ | ⟨c, u⟩ <;> (try cases bd) <;>
      simp [Party.isPerson, Party.isReaction] at h)

theorem key_holder {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)}
    (hc : codeStarter t st.kind (t.entry st.kind).startedBy = .ownKey)
    (h : starterOk t a started sent ended now si st outside roots = true) :
    st.holder ≠ .system := by
  intro hsys
  simp [starterOk, hc, hsys] at h

theorem write_sender {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)}
    (hc : codeStarter t st.kind (t.entry st.kind).startedBy = .write)
    (h : starterOk t a started sent ended now si st outside roots = true) :
    a.sender.who ≠ .system := by
  simp only [starterOk, hc, Bool.and_eq_true, bne_iff_ne, ne_eq] at h
  exact h.2

theorem start_holder {t : Table}
    (hs : ∀ k, codeStarter t k (t.entry k).startedBy =
      codeStarter Table.v3 k (Table.v3.entry k).startedBy)
    {a : Act} {started : List Item} {sent : List Sent} {ended : List Id} {now : Stamp}
    {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)}
    (h : startBacked t a started sent ended now si st outside roots = true)
    (hk : chainKind st.kind = true) : st.holder ≠ .system := by
  simp only [chainKind, Bool.or_eq_true, beq_iff_eq] at hk
  rcases hk with (((hk | hk) | hk) | hk) | hk
  · have hc : codeStarter t st.kind (t.entry st.kind).startedBy = .ownerAct := by
      rw [hs, hk]; decide
    have hso := startBacked_starterOk h
    rw [starterOk_ownerAct hc] at hso
    simp only [Option.any_eq_true, List.any_eq_true, Bool.and_eq_true, beq_iff_eq] at hso
    obtain ⟨os, -, seat, -, -, hh⟩ := hso
    intro hsys; rw [hsys] at hh; cases hh
  · exact payload_holder (startBacked_payloadOk h) (Or.inl hk)
  · exact payload_holder (startBacked_payloadOk h) (Or.inr (Or.inl hk))
  · exact payload_holder (startBacked_payloadOk h) (Or.inr (Or.inr (Or.inr (Or.inl hk))))
  · exact payload_holder (startBacked_payloadOk h)
      (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl hk)))))

theorem noSystemRight_step {t : Table}
    (hs : ∀ k, codeStarter t k (t.entry k).startedBy =
      codeStarter Table.v3 k (Table.v3.entry k).startedBy)
    (b : BaseRecord) (l : Line) (a : Act) (h : NoSystemRight l.state) :
    NoSystemRight (l.step t b a).state := by
  rcases Line.step_state t b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk
    rcases mem_take_started hit with hit | ⟨st, hst, hts, -, -, -⟩
    · exact h it hit hk
    · subst hts
      exact start_holder hs (Backed_starts (judge_taken_backed hj) _ hst) hk

theorem noSystemRight_deploy (d : Deploy) : NoSystemRight d.state := by
  intro it hit hk
  simp only [Deploy.state, State.base3, List.mem_append, List.mem_map, List.mem_singleton,
    or_assoc] at hit
  rcases hit with ⟨_, -, rfl⟩ | rfl | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ <;>
    simp_all [Item.ownership, chainKind]

/-- **No ownership, permission given or lent, hand or right to make lanes of a
reached state is held by `:system`.** -/
theorem noSystemRight_reached {t : Table}
    (hs : ∀ k, codeStarter t k (t.entry k).startedBy =
      codeStarter Table.v3 k (Table.v3.entry k).startedBy) :
    ∀ s, Reached t s → NoSystemRight s :=
  reached_of_step (P := NoSystemRight) (fun d _ => noSystemRight_deploy d)
    (fun _ hit => nomatch hit) (noSystemRight_step hs)

/-- What `hangsOnEarlier` says of one item that hangs: it names an item of the
list (or of what was seen before it) that a chain of lends passes through. -/
theorem hangs_member : ∀ (S : List Item) (seen : List (Id × Kind)),
    hangsOnEarlier S seen = true → ∀ it ∈ S, it.hangs = true →
    ∃ j, it.src = some j ∧
      ((∃ x ∈ S, x.id = j ∧ chainKind x.kind = true) ∨
        (∃ p ∈ seen, p.1 = j ∧ chainKind p.2 = true))
  | [], _, _, _, hit, _ => nomatch hit
  | y :: ys, seen, h, it, hit, hh => by
    rw [hangsOnEarlier_cons, Bool.and_eq_true] at h
    rcases List.mem_cons.mp hit with e | hit'
    · rw [e] at hh
      rw [e]
      have h0 := h.1
      unfold hangOk at h0
      have h1 := hangs_or h0 hh
      simp only [Option.any_eq_true, List.any_eq_true, Bool.and_eq_true, beq_iff_eq] at h1
      obtain ⟨j, hj, p, hp, hpj, hpk⟩ := h1
      refine ⟨j, hj, Or.inr ⟨p, hp, hpj, ?_⟩⟩
      simp only [Bool.or_eq_true, Bool.and_eq_true] at hpk
      simp only [chainKind, Bool.or_eq_true]
      rcases hpk with (((h2 | h2) | h2) | ⟨h2, -⟩) | ⟨h2, -⟩
      · exact Or.inl (Or.inl (Or.inl (Or.inl h2)))
      · exact Or.inl (Or.inl (Or.inl (Or.inr h2)))
      · exact Or.inl (Or.inl (Or.inr h2))
      · exact Or.inl (Or.inr h2)
      · exact Or.inr h2
    · obtain ⟨j, hj, hcase⟩ := hangs_member ys _ h.2 it hit' hh
      rcases hcase with ⟨x, hx, hxj, hxk⟩ | ⟨p, hp, hpj, hpk⟩
      · exact ⟨j, hj, Or.inl ⟨x, List.mem_cons_of_mem _ hx, hxj, hxk⟩⟩
      · rcases List.mem_cons.mp hp with e | hp'
        · rw [e] at hpj hpk
          exact ⟨j, hj, Or.inl ⟨y, List.mem_cons_self .., hpj, hpk⟩⟩
        · exact ⟨j, hj, Or.inr ⟨p, hp', hpj, hpk⟩⟩

/-- Where ids differ, an id names one item. -/
theorem distinct_id_inj : ∀ (S : List Item), distinct (S.map (·.id)) = true →
    ∀ x ∈ S, ∀ y ∈ S, x.id = y.id → x = y
  | [], _, _, hx, _, _, _ => nomatch hx
  | z :: zs, h, x, hx, y, hy, e => by
    simp only [List.map_cons, distinct, Bool.and_eq_true, Bool.not_eq_true'] at h
    rcases List.mem_cons.mp hx with ex | hx' <;> rcases List.mem_cons.mp hy with ey | hy'
    · rw [ex, ey]
    · exfalso
      have hc : (zs.map (·.id)).contains z.id = true :=
        List.contains_iff_mem.mpr (List.mem_map.mpr ⟨y, hy', by rw [← e, ex]⟩)
      rw [h.1] at hc; cases hc
    · exfalso
      have hc : (zs.map (·.id)).contains z.id = true :=
        List.contains_iff_mem.mpr (List.mem_map.mpr ⟨x, hx', by rw [e, ey]⟩)
      rw [h.1] at hc; cases hc
    · exact distinct_id_inj zs h.2 x hx' y hy' e

/-- **The holder at the top of a chain of lends is not `:system`**, in a sound
state where no right is `:system`'s. -/
theorem rootHolder_notSystem {S : List Item} (hd : distinct (S.map (·.id)) = true)
    (hh : hangsOnEarlier S [] = true)
    (hK : ∀ it ∈ S, chainKind it.kind = true → it.holder ≠ .system) :
    ∀ (fuel : Nat) (i : Id) (it : Item) (h : Party), find S i = some it →
      chainKind it.kind = true → rootHolder S fuel i = some h → h ≠ .system
  | 0, _, _, _, _, _, hr => by simp [rootHolder] at hr
  | fuel + 1, i, it, h, hf, hk, hr => by
    simp only [rootHolder, hf] at hr
    split at hr
    · rename_i hhang
      obtain ⟨j, hj, hcase⟩ := hangs_member S [] hh it (find_some hf).1 hhang
      rcases hcase with ⟨x, hx, hxj, hxk⟩ | ⟨p, hp, -, -⟩
      · rw [hj] at hr
        obtain ⟨y, hy⟩ := Option.isSome_iff_exists.mp (find_isSome_of_mem hx hxj)
        have hyx : y = x :=
          distinct_id_inj S hd y (find_some hy).1 x hx ((find_some hy).2.trans hxj.symm)
        exact rootHolder_notSystem hd hh hK fuel j y h hy (by rw [hyx]; exact hxk) hr
      · cases hp
    · cases hr
      exact hK it (find_some hf).1 hk

theorem getD_person_ne {w : Party} (hw : w ≠ .system) (o : Option (Id × Nat)) :
    (o.map (fun r => Party.person r.2)).getD w ≠ .system := by
  cases o <;> simp [hw]

theorem getD_ne {w : Party} (hw : w ≠ .system) (o : Option Party)
    (ho : ∀ h, o = some h → h ≠ .system) : o.getD w ≠ .system := by
  cases o with
  | none => simpa using hw
  | some h => simpa using ho h rfl

theorem writerOf_notSystem {a : Act} {S : List Item} {roots : List (Id × Nat)}
    {row : Option Start} (hs : a.sender.who ≠ .system)
    (hroot : ∀ j it h, row.bind (·.src) = some j → find S j = some it →
      rootHolder S (S.length + 1) it.id = some h → h ≠ .system) :
    writerOf a S roots row ≠ .system := by
  unfold writerOf
  split
  · intro h; cases h
  · split
    · rename_i j hj
      split
      · rename_i it hit
        exact getD_ne hs _ (fun h hrh => hroot j it h hj hit hrh)
      · exact getD_person_ne hs _
    · exact hs

/-- A hold's holder, the writer of its bytes, is not `:system` (laws 23, 47). -/
theorem hold_holder {S : List Item} (hd : distinct (S.map (·.id)) = true)
    (hh : hangsOnEarlier S [] = true)
    (hK : ∀ it ∈ S, chainKind it.kind = true → it.holder ≠ .system)
    {a : Act} {sent : List Sent} {ended : List Id} {now : Stamp} {si : SignIns}
    {outside : List Id} {roots : List (Id × Nat)} {st : Start}
    (hB : ∀ r ∈ a.starts, startBacked Table.v5 a S sent ended now si r outside roots = true)
    (hc : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .upload)
    (h : starterOk Table.v5 a S sent ended now si st outside roots = true) :
    st.holder ≠ .system := by
  simp only [starterOk, hc, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨hrow, hhold⟩ := h
  have hhold' : st.holder = writerOf a S roots (holdRow a st) := hhold
  rw [hhold']
  obtain ⟨r, hr⟩ := Option.isSome_iff_exists.mp hrow
  have hrmem : r ∈ a.starts ∧ r.kind = .row := by
    have hr' := hr
    unfold holdRow at hr'
    obtain ⟨i, -, hfi⟩ := Option.bind_eq_some_iff.mp hr'
    have hrp := List.find?_some hfi
    simp only [Bool.and_eq_true, beq_iff_eq] at hrp
    exact ⟨List.mem_of_find?_eq_some hfi, hrp.1.1⟩
  have hcw : codeStarter Table.v5 r.kind (Table.v5.entry r.kind).startedBy = .write := by
    rw [hrmem.2]; decide
  have hw := startBacked_starterOk (hB r hrmem.1)
  simp only [starterOk, hcw, Bool.and_eq_true, bne_iff_ne, ne_eq] at hw
  obtain ⟨hwrite, hsender⟩ := hw
  rw [hr]
  apply writerOf_notSystem hsender
  intro j it h hj hfind hrh
  have hj' : r.src = some j := hj
  have hid : it.id = j := (find_some hfind).2
  have hmem : it ∈ S := (find_some hfind).1
  refine rootHolder_notSystem hd hh hK _ it.id it h (by rw [hid]; exact hfind) ?_ hrh
  simp only [Bool.or_eq_true, Option.any_eq_true] at hwrite
  rcases hwrite with ⟨rr, hrr, -⟩ | ⟨i, hi, hci⟩
  · obtain ⟨x, hx, hxr⟩ := Option.bind_eq_some_iff.mp hrr
    obtain ⟨j', hj'', hxm, hxid⟩ := srcItem_mem hx
    have hjj : j' = j := Option.some.inj (hj''.symm.trans hj')
    have hxit : x = it := distinct_id_inj S hd x hxm it hmem (by rw [hxid, hid, hjj])
    rw [← hxit]
    rcases rightOn_kind (rightNow_isSome hxr) with hk | hk | hk <;> simp [chainKind, hk]
  · exfalso
    have hij : i = j := Option.some.inj (hi.symm.trans hj')
    have hm := List.contains_iff_mem.mp hci
    simp only [draftNamed, List.mem_filter, Bool.and_eq_true] at hm
    rw [hij, hfind] at hm
    simp at hm

/-- A voice that is backed names a started ownership of its holder. -/
theorem voice_source_holder {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} (hk : st.kind = .voice)
    (h : payloadOk t a started ended si st = true) :
    ∃ x, st.src.bind (find started) = some x ∧ x.kind = .ownership ∧ x.holder = st.holder := by
  unfold payloadOk at h
  rcases st with ⟨id, kind, holder, payload, slot, src, hangs, replaces⟩
  simp only at hk
  subst hk
  rcases payload with ⟨bd⟩ | ⟨c, u⟩
  · cases bd <;> simp at h
  · simp only [Bool.and_eq_true] at h
    have h2 := h.1.1.2
    simp only [Option.any_eq_true] at h2
    obtain ⟨x, hx, hxs⟩ := h2
    simp only [Bool.and_eq_true, beq_iff_eq] at hxs
    exact ⟨x, hx, hxs.1.1, hxs.1.2⟩

/-! ## The top of every lend chain is a person's item -/

/-- Every item a chain of lends can end at (an ownership, a permission, a hand
or a right to make lanes that does not hang) is a person's. -/
def PersonTop (s : State) : Prop :=
  ∀ it ∈ s.started, chainKind it.kind = true → it.hangs = false → it.holder.isPerson = true

theorem give_holder {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)}
    (hc : codeStarter t st.kind (t.entry st.kind).startedBy = .give)
    (h : starterOk t a started sent ended now si st outside roots = true) :
    st.holder.isPerson = true := by
  cases hh : st.holder with
  | person p => rfl
  | _ => simp [starterOk, hc, hh] at h

theorem payload_person {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} (h : payloadOk t a started ended si st = true)
    (hk : st.kind = .hand ∨ st.kind = .maker) : st.holder.isPerson = true := by
  unfold payloadOk at h
  rcases st with ⟨id, kind, holder, payload, slot, src, hangs, replaces⟩
  simp only at hk
  rcases hk with rfl | rfl <;>
    (rcases payload with ⟨bd⟩ | ⟨c, u⟩ <;> (try cases bd) <;> simp at h <;> simp [h])

theorem start_person {t : Table}
    (hl : ∀ k, (t.entry k).lasts = (Table.v3.entry k).lasts)
    (hs : ∀ k, codeStarter t k (t.entry k).startedBy =
      codeStarter Table.v3 k (Table.v3.entry k).startedBy)
    {a : Act} {started : List Item} {sent : List Sent} {ended : List Id} {now : Stamp}
    {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)}
    (h : startBacked t a started sent ended now si st outside roots = true)
    (hk : chainKind st.kind = true) (hn : st.hangs = false) : st.holder.isPerson = true := by
  simp only [chainKind, Bool.or_eq_true, beq_iff_eq] at hk
  rcases hk with (((hk | hk) | hk) | hk) | hk
  · have hc : codeStarter t st.kind (t.entry st.kind).startedBy = .ownerAct := by
      rw [hs, hk]; decide
    have hso := startBacked_starterOk h
    rw [starterOk_ownerAct hc] at hso
    simp only [Option.any_eq_true, List.any_eq_true, Bool.and_eq_true, beq_iff_eq] at hso
    obtain ⟨os, -, seat, -, -, hh⟩ := hso
    simp [hh, Party.isPerson]
  · have hc : codeStarter t st.kind (t.entry st.kind).startedBy = .give := by
      rw [hs, hk]; decide
    exact give_holder hc (startBacked_starterOk h)
  · exfalso
    rcases shapeOk_iff.mp (startBacked_shapeOk h) with ⟨-, h1, -, -⟩ | ⟨h1, -, -⟩ | ⟨h1, -, -, -⟩
    · rw [hn] at h1; cases h1
    · rw [hk, hl] at h1; exact absurd h1 (by decide)
    · rw [hk, hl] at h1; exact h1 (by decide)
  · exact payload_person (startBacked_payloadOk h) (Or.inl hk)
  · exact payload_person (startBacked_payloadOk h) (Or.inr hk)

theorem personTop_step {t : Table}
    (hl : ∀ k, (t.entry k).lasts = (Table.v3.entry k).lasts)
    (hs : ∀ k, codeStarter t k (t.entry k).startedBy =
      codeStarter Table.v3 k (Table.v3.entry k).startedBy)
    (b : BaseRecord) (l : Line) (a : Act) (h : PersonTop l.state) :
    PersonTop (l.step t b a).state := by
  rcases Line.step_state t b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk hn
    rcases mem_take_started hit with hit | ⟨st, hst, hts, -, -, -⟩
    · exact h it hit hk hn
    · subst hts
      exact start_person hl hs (Backed_starts (judge_taken_backed hj) _ hst) hk hn

theorem personTop_deploy (d : Deploy) : PersonTop d.state := by
  intro it hit hk hn
  simp only [Deploy.state, State.base3, List.mem_append, List.mem_map, List.mem_singleton,
    or_assoc] at hit
  rcases hit with ⟨_, -, rfl⟩ | rfl | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ <;>
    simp_all [Item.ownership, chainKind, Party.isPerson]

theorem personTop_reached {t : Table}
    (hl : ∀ k, (t.entry k).lasts = (Table.v3.entry k).lasts)
    (hs : ∀ k, codeStarter t k (t.entry k).startedBy =
      codeStarter Table.v3 k (Table.v3.entry k).startedBy) :
    ∀ s, Reached t s → PersonTop s :=
  reached_of_step (P := PersonTop) (fun d _ => personTop_deploy d)
    (fun _ hit => nomatch hit) (personTop_step hl hs)

/-- What holds of the holder of every item a chain can end at holds of the
holder at the top of a chain of lends, in a sound state, whatever the fuel. -/
theorem rootHolder_top {Q : Party → Prop} {S : List Item}
    (hd : distinct (S.map (·.id)) = true) (hh : hangsOnEarlier S [] = true)
    (hK : ∀ it ∈ S, chainKind it.kind = true → it.hangs = false → Q it.holder) :
    ∀ (fuel : Nat) (i : Id) (it : Item) (h : Party), find S i = some it →
      chainKind it.kind = true → rootHolder S fuel i = some h → Q h
  | 0, _, _, _, _, _, hr => by simp [rootHolder] at hr
  | fuel + 1, i, it, h, hf, hk, hr => by
    simp only [rootHolder, hf] at hr
    split at hr
    · rename_i hhang
      obtain ⟨j, hj, hcase⟩ := hangs_member S [] hh it (find_some hf).1 hhang
      rcases hcase with ⟨x, hx, hxj, hxk⟩ | ⟨p, hp, -, -⟩
      · rw [hj] at hr
        obtain ⟨y, hy⟩ := Option.isSome_iff_exists.mp (find_isSome_of_mem hx hxj)
        have hyx : y = x :=
          distinct_id_inj S hd y (find_some hy).1 x hx ((find_some hy).2.trans hxj.symm)
        exact rootHolder_top hd hh hK fuel j y h hy (by rw [hyx]; exact hxk) hr
      · cases hp
    · rename_i hnh
      cases hr
      exact hK it (find_some hf).1 hk (by simpa using hnh)

/-- **The top of every lend chain is a person's item**: in a reached state,
the holder `rootHolder` finds above an ownership, a permission, a hand or a
right to make lanes is a person. -/
theorem rootHolder_person_reached {t : Table}
    (hl : ∀ k, (t.entry k).lasts = (Table.v3.entry k).lasts)
    (hs : ∀ k, codeStarter t k (t.entry k).startedBy =
      codeStarter Table.v3 k (Table.v3.entry k).startedBy)
    {s : State} (hr : Reached t s) :
    ∀ (fuel : Nat) (i : Id) (it : Item) (h : Party), find s.started i = some it →
      chainKind it.kind = true → rootHolder s.started fuel i = some h → h.isPerson = true :=
  rootHolder_top (Q := fun h => h.isPerson = true)
    (sound_parts (sound_reached_of hl hs s hr)).1
    (sound_parts (sound_reached_of hl hs s hr)).2.2 (personTop_reached hl hs s hr)

theorem rootHolder_person_reached_v5 {s : State} (hr : Reached Table.v5 s) :
    ∀ (fuel : Nat) (i : Id) (it : Item) (h : Party), find s.started i = some it →
      chainKind it.kind = true → rootHolder s.started fuel i = some h → h.isPerson = true :=
  rootHolder_person_reached (t := Table.v5) (fun _ => rfl) (fun _ => rfl) hr

/-! ## A line that is not made holds no ownership -/

/-- A line with no "open" and no owner state holds no ownership. -/
def UnmadeHoldsNoOwnership (s : State) : Prop :=
  unmade s.started = true → ∀ it ∈ s.started, it.kind ≠ .ownership

theorem unmade_append_left {S N : List Item} (h : unmade (S ++ N) = true) :
    unmade S = true := by
  simp only [unmade, List.any_append, Bool.not_eq_true', Bool.or_eq_false_iff] at h ⊢
  exact h.1

theorem not_unmade_of_mem {S : List Item} {x : Item} (hx : x ∈ S)
    (hk : x.kind = .ownerState) : unmade S = false := by
  have : S.any (fun it => it.kind == .lane || it.kind == .ownerState) = true :=
    List.any_eq_true.mpr ⟨x, hx, by simp [hk]⟩
  simp [unmade, this]

theorem not_unmade_take {s : State} {a : Act} {now : Stamp} {root : Party} {x : Start}
    (hx : x ∈ a.starts) (hk : x.kind = .ownerState) :
    unmade (s.take a now root).started = false := by
  rw [take_started_itemOf]
  exact not_unmade_of_mem (x := itemOf a now root x)
    (List.mem_append_right _ (List.mem_map.mpr ⟨x, hx, rfl⟩)) hk

theorem ownerState_of_startsState {a : Act} {os : OwnerState} (h : startsState a = some os) :
    ∃ x ∈ a.starts, x.kind = .ownerState := by
  unfold startsState at h
  obtain ⟨x, hx, hxs⟩ := List.exists_of_findSome?_eq_some h
  refine ⟨x, hx, ?_⟩
  by_cases hk : (x.kind == .ownerState) = true
  · simpa using hk
  · simp [hk] at hxs

theorem unmadeNoOwnership_step {t : Table}
    (hs : ∀ k, codeStarter t k (t.entry k).startedBy =
      codeStarter Table.v3 k (Table.v3.entry k).startedBy)
    (b : BaseRecord) (l : Line) (a : Act) (h : UnmadeHoldsNoOwnership l.state) :
    UnmadeHoldsNoOwnership (l.step t b a).state := by
  rcases Line.step_state t b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro hu it hit hk
    have hu' := hu
    rw [take_started_itemOf] at hu' hit
    rcases List.mem_append.mp hit with hit | hit
    · exact h (unmade_append_left hu') it hit hk
    · obtain ⟨st, hst, rfl⟩ := List.mem_map.mp hit
      have hk' : st.kind = .ownership := hk
      have hc : codeStarter t st.kind (t.entry st.kind).startedBy = .ownerAct := by
        rw [hs, hk']; decide
      have hso := startBacked_starterOk (Backed_starts (judge_taken_backed hj) st hst)
      rw [starterOk_ownerAct hc] at hso
      cases hss : startsState (t.idsOf a) with
      | none => rw [hss] at hso; simp at hso
      | some os =>
        obtain ⟨x, hx, hxk⟩ := ownerState_of_startsState hss
        exact absurd hu (by rw [not_unmade_take hx hxk]; decide)

theorem unmadeNoOwnership_deploy (d : Deploy) : UnmadeHoldsNoOwnership d.state := by
  intro hu
  simp [unmade, Deploy.state, State.base3] at hu

/-- **A reached line that is not made holds no ownership.** -/
theorem unmadeNoOwnership_reached {t : Table}
    (hs : ∀ k, codeStarter t k (t.entry k).startedBy =
      codeStarter Table.v3 k (Table.v3.entry k).startedBy) :
    ∀ s, Reached t s → UnmadeHoldsNoOwnership s :=
  reached_of_step (P := UnmadeHoldsNoOwnership) (fun d _ => unmadeNoOwnership_deploy d)
    (fun _ _ hit => nomatch hit) (unmadeNoOwnership_step hs)

end Machine.Proofs.Ed3.Invariants
