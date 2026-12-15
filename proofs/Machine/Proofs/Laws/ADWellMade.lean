import Machine.Proofs.Laws.ADOwners
import Machine.Proofs.Grounding

/-!
# Section D: a well-made state stays well made

`aWellMadeStateStaysWellMade`, and from it `theOwnerStateSaysWhoOwns`. One
step of `Table.v3`, in any base, keeps each of the five parts of
`State.wellMade`; so every run does, beside any base and in the base itself.
-/

namespace Machine.Proofs.Laws.AD
open Machine

/-! ## What hangs, hangs on a right that came earlier -/

/-- What a list adds to the `seen` of `hangsOnEarlier`. -/
def seenAfter (l : List Item) (seen : List (Id × Kind)) : List (Id × Kind) :=
  l.foldl (fun acc it => (it.id, it.kind) :: acc) seen

theorem hangsOnEarlier_append :
    ∀ (l m : List Item) (seen : List (Id × Kind)),
      hangsOnEarlier (l ++ m) seen = (hangsOnEarlier l seen && hangsOnEarlier m (seenAfter l seen))
  | [], m, seen => by simp [hangsOnEarlier, seenAfter]
  | it :: l, m, seen => by
    rw [List.cons_append, hangsOnEarlier, hangsOnEarlier, hangsOnEarlier_append l m]
    simp only [seenAfter, List.foldl_cons, Bool.and_assoc]

theorem mem_seenAfter :
    ∀ (l : List Item) (seen : List (Id × Kind)) (q : Id × Kind),
      q ∈ seenAfter l seen ↔ q ∈ seen ∨ ∃ x ∈ l, (x.id, x.kind) = q
  | [], seen, q => by simp [seenAfter]
  | it :: l, seen, q => by
    have e : seenAfter (it :: l) seen = seenAfter l ((it.id, it.kind) :: seen) := rfl
    rw [e, mem_seenAfter l, List.mem_cons]
    constructor
    · rintro ((rfl | h) | ⟨x, hx, rfl⟩)
      · exact .inr ⟨it, List.mem_cons_self .., rfl⟩
      · exact .inl h
      · exact .inr ⟨x, List.mem_cons_of_mem _ hx, rfl⟩
    · rintro (h | ⟨x, hx, rfl⟩)
      · exact .inl (.inr h)
      · rcases List.mem_cons.1 hx with rfl | hx
        · exact .inl (.inl rfl)
        · exact .inr ⟨x, hx, rfl⟩

theorem hangsOnEarlier_of :
    ∀ (m : List Item) (seen : List (Id × Kind)),
      (∀ y ∈ m, y.hangs = true → ∃ j, y.src = some j ∧
        ∃ q ∈ seen, q.1 = j ∧ (q.2 = .ownership ∨ q.2 = .given ∨ q.2 = .lent)) →
      hangsOnEarlier m seen = true
  | [], _, _ => rfl
  | it :: m, seen, h => by
    rw [hangsOnEarlier, Bool.and_eq_true]
    refine ⟨?_, hangsOnEarlier_of m _ fun y hy hh => ?_⟩
    · cases hh : it.hangs with
      | false => rfl
      | true =>
        obtain ⟨j, hs, q, hq, hq1, hq2⟩ := h it (List.mem_cons_self ..) hh
        simp only [hs, Bool.not_true, Bool.false_or, Option.any_some, List.any_eq_true,
          Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true]
        exact ⟨q, hq, hq1, by rcases hq2 with h | h | h <;> simp [h]⟩
    · obtain ⟨j, hs, q, hq, hq1, hq2⟩ := h y (List.mem_cons_of_mem _ hy) hh
      exact ⟨j, hs, q, List.mem_cons_of_mem _ hq, hq1, hq2⟩

theorem whileSource_kinds (k : Kind) (h : (Table.v3.entry k).lasts = .whileSource) :
    k = .lent ∨ k = .release ∨ k = .voice := by
  revert h; cases k <;> decide

/-- A start that hangs, hangs on a right or an ownership that the state has. -/
theorem hang_source {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v3 base s a = .taken) {st : Start} (hst : st ∈ a.starts)
    (hh : st.hangs = true) :
    ∃ j, st.src = some j ∧ ∃ x ∈ s.started, x.id = j ∧
      (x.kind = .ownership ∨ x.kind = .given ∨ x.kind = .lent) := by
  have hb := (backed_parts (judge_taken hj).2.1).2.1 st hst
  have h1 := (startBacked_parts hb).1
  have hws : (Table.v3.entry st.kind).lasts = .whileSource := by
    cases hl : (Table.v3.entry st.kind).lasts <;> simp [hl, hh] at h1 ⊢
  rcases whileSource_kinds _ hws with hk | hk | hk
  · obtain ⟨-, -, it, r, q, hs⟩ := lent_start v3_mem hk hb
    exact ⟨it.id, hs.src, it, find_mem hs.found, rfl, rightOn_kind' hs.covers⟩
  · obtain ⟨-, -, it, r, q, hs⟩ := release_start v3_mem hk hb
    exact ⟨it.id, hs.src, it, find_mem hs.found, rfl, rightOn_kind' hs.covers⟩
  · have hp := (startBacked_parts hb).2
    unfold payloadOk at hp
    rw [hk] at hp
    cases hpl : st.payload with
    | body _ => rw [hpl] at hp; cases hp
    | names c u =>
      rw [hpl] at hp
      simp only [Bool.and_eq_true, Option.any_eq_true] at hp
      obtain ⟨⟨⟨-, o, hob, ho⟩, -⟩, -⟩ := hp
      simp only [Bool.and_eq_true, beq_iff_eq] at ho
      cases hs : st.src with
      | none => rw [hs] at hob; cases hob
      | some j =>
        rw [hs] at hob
        simp only [Option.bind_some] at hob
        exact ⟨j, rfl, o, find_mem hob, find_id hob, .inl ho.1.1⟩
where
  rightOn_kind' {it : Item} {pl : Place} {r : Right} (h : rightOn it pl = some r) :
      it.kind = .ownership ∨ it.kind = .given ∨ it.kind = .lent := by
    unfold rightOn at h
    cases pl with
    | part n =>
      simp only at h
      split at h
      · rename_i hk; exact .inl (by simpa using hk)
      · split at h
        · rename_i hk
          simp only [Bool.or_eq_true, beq_iff_eq] at hk
          exact .inr hk
        · cases h
    | _ => cases h

/-! ## The owner state says who owns -/

theorem eq_of_nodup_map {α β : Type} {f : α → β} :
    ∀ {l : List α}, (l.map f).Nodup → ∀ {x y : α}, x ∈ l → y ∈ l → f x = f y → x = y
  | [], _, _, _, hx, _, _ => by cases hx
  | z :: l, hd, x, y, hx, hy, he => by
    simp only [List.map_cons, List.nodup_cons, List.mem_map] at hd
    rcases List.mem_cons.1 hx with h1 | h1 <;> rcases List.mem_cons.1 hy with h2 | h2
    · rw [h1, h2]
    · subst h1; exact absurd ⟨y, h2, he.symm⟩ hd.1
    · subst h2; exact absurd ⟨x, h1, he⟩ hd.1
    · exact eq_of_nodup_map hd.2 h1 h2 he

theorem startsState_none {a : Act} (h : ∀ st ∈ a.starts, st.kind ≠ .ownerState) :
    startsState a = none := by
  unfold startsState
  rw [List.findSome?_eq_none_iff]
  intro st hst
  simp [h st hst]

/-- The ownerships that stand, read off a list and what it ended. -/
def ownOf (started : List Item) (ended : List Id) : List Item :=
  started.filter (fun it => it.kind == .ownership && !ended.contains it.id)

theorem ownersAsSaid_iff (s : State) :
    s.ownersAsSaid = true ↔
      match ownerState s.started with
      | none => ownOf s.started s.ended = []
      | some (_, os) =>
        (∀ it ∈ ownOf s.started s.ended, ∃ x ∈ os.seats, x.id = it.id ∧
          it.holder = .person x.person) ∧
        (∀ x ∈ os.seats, ∃ it ∈ ownOf s.started s.ended, it.id = x.id ∧
          it.holder = .person x.person) := by
  unfold State.ownersAsSaid
  cases h : ownerState s.started with
  | none => simp [ownOf, List.isEmpty_iff]
  | some y =>
    obtain ⟨x, os⟩ := y
    simp only [ownOf, Bool.and_eq_true, List.all_eq_true, List.any_eq_true, List.mem_filter,
      beq_iff_eq, Bool.not_eq_true', List.contains_iff_mem, decide_eq_false_iff_not]

/-- One step of `Table.v3` keeps the owner state saying who owns. -/
theorem ownersAsSaid_step {base : BaseRecord} {s : State} {a : Act}
    (hsound : s.sound = true) (hone : oneOwnerSlot s = true) (hown : s.ownersAsSaid = true) :
    (step Table.v3 base s a).1.ownersAsSaid = true := by
  by_cases hj : judge Table.v3 base s a = .taken
  · obtain ⟨hl, hb, -⟩ := judge_taken hj
    obtain ⟨-, -, -, -, hbs, hbe⟩ := backed_all hb
    obtain ⟨hd, hen, -, -⟩ := sound_parts hsound
    obtain ⟨l1, l2, l3, -, -⟩ := live_parts hl
    rw [step_taken hj]
    generalize hN : newItems a (judgingPoint Table.v3 s a) = N
    have hNm : ∀ y ∈ N, ∃ st ∈ a.starts, y = Item.mk st a.place (judgingPoint Table.v3 s a) := by
      intro y hy; rw [← hN] at hy
      obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hy
      exact ⟨st, hst, rfl⟩
    have hstart : (s.take a (judgingPoint Table.v3 s a)).started = s.started ++ N := by
      rw [take_started, hN]
    have hended : (s.take a (judgingPoint Table.v3 s a)).ended = s.ended ++ a.ends := rfl
    -- an ownership that a start makes needs an owner act
    have hownStart : ∀ st ∈ a.starts, st.kind = .ownership →
        ∃ os, startsState a = some os ∧ os.seats.any (fun x => x.id == st.id &&
          st.holder == .person x.person) = true := by
      intro st hst hk
      have h := hbs st hst
      simp only [startBacked, show (Table.v3.entry st.kind).startedBy = .ownerAct by rw [hk]; rfl,
        Bool.and_eq_true, Option.any_eq_true] at h
      obtain ⟨os, hos, h⟩ := h.2
      exact ⟨os, hos, h⟩
    -- an ownership that it ends needs one too
    have hownEnd : ∀ it ∈ s.started, it.kind = .ownership → it.id ∈ a.ends →
        ∃ os, startsState a = some os ∧ os.seats.any (fun x => x.id == it.id) = false := by
      intro it hit hk he
      have h := hbe _ he
      unfold endBacked at h
      rw [find_of_mem hd hit] at h
      simp only at h
      rw [show (Table.v3.entry it.kind).endedBy = [.ownerAct] by rw [hk]; rfl] at h
      simp only [List.any_cons, List.any_nil, Bool.or_false, Option.any_eq_true,
        Bool.not_eq_true'] at h
      exact h
    -- new ids are fresh
    have hfresh : ∀ y ∈ N, y.id ∉ s.started.map (·.id) := by
      intro y hy
      obtain ⟨st, hst, rfl⟩ := hNm y hy
      exact l1 st hst
    have hNend : ∀ y ∈ N, y.id ∉ s.ended ++ a.ends := by
      intro y hy hm
      rcases List.mem_append.1 hm with hm | hm
      · exact hfresh y hy (hen _ hm)
      · exact hfresh y hy (l3 _ hm).1
    have hownT : ownOf (s.started ++ N) (s.ended ++ a.ends) =
        ownOf s.started (s.ended ++ a.ends) ++ N.filter (fun it => it.kind == .ownership) := by
      unfold ownOf
      rw [List.filter_append]
      congr 1
      refine List.filter_congr fun y hy => ?_
      have h2 := hNend y hy
      simp only [List.mem_append, not_or] at h2
      simp [h2]
    by_cases hA : ∀ st ∈ a.starts, st.kind ≠ .ownerState
    · -- no owner act: the ownerships and the owner state are as they were
      have hss := startsState_none hA
      have hNo : N.filter (fun it => it.kind == .ownership) = [] := by
        rw [List.filter_eq_nil_iff]
        intro y hy hk
        obtain ⟨st, hst, rfl⟩ := hNm y hy
        obtain ⟨os, hos, -⟩ := hownStart st hst (by simpa using hk)
        rw [hss] at hos; cases hos
      have hold : ownOf s.started (s.ended ++ a.ends) = ownOf s.started s.ended := by
        unfold ownOf
        refine List.filter_congr fun it hit => ?_
        by_cases hk : it.kind = .ownership
        · have : it.id ∉ a.ends := fun he => by
            obtain ⟨os, hos, -⟩ := hownEnd it hit hk he
            rw [hss] at hos; cases hos
          simp [hk, this]
        · simp [beq_eq_false_iff_ne.2 hk]
      have hos : ownerState (s.take a (judgingPoint Table.v3 s a)).started = ownerState s.started :=
        Machine.Proofs.Laws.onlyAnOwnerActChangesTheOwnerState Table.v3 base s a hA ▸
          (by rw [step_taken hj])
      rw [ownersAsSaid_iff] at hown ⊢
      rw [hos, hstart, hended, hownT, hNo, List.append_nil, hold]
      exact hown
    · -- an owner act: the new state is one it starts, and its seats account
      have hB : ∃ st ∈ a.starts, st.kind = .ownerState := by
        refine Classical.byContradiction fun hn => hA fun st hst hk => hn ⟨st, hst, hk⟩
      obtain ⟨st0, hst0, hk0⟩ := hB
      have hpay : ∀ st ∈ a.starts, st.kind = .ownerState →
          ∃ os, st.payload = .body (.owners os) ∧ seatsAccount a s.started s.ended os = true := by
        intro st hst hk
        have hp := (startBacked_parts (hbs st hst)).2
        unfold payloadOk at hp
        rw [hk] at hp
        cases hpl : st.payload with
        | names _ _ => rw [hpl] at hp; cases hp
        | body b =>
          rw [hpl] at hp
          cases b with
          | owners os => exact ⟨os, rfl, hp⟩
          | _ => cases hp
      -- the owner state after the act
      have hsome : ∃ x os, ownerState (s.started ++ N) = some (x, os) := by
        rw [ownerState_eq, List.filter_append, List.getLast?_append]
        have hne : N.filter (fun it => it.kind == .ownerState) ≠ [] := by
          intro h
          rw [List.filter_eq_nil_iff] at h
          rw [← hN] at h
          exact h _ (List.mem_map.2 ⟨st0, hst0, rfl⟩) (by simp [hk0])
        obtain ⟨z, hz⟩ := Option.isSome_iff_exists.1
          (List.getLast?_isSome.2 hne)
        rw [hz]
        obtain ⟨hzm, hzk⟩ := List.mem_filter.1 (List.mem_of_getLast? hz)
        obtain ⟨st, hst, rfl⟩ := hNm z hzm
        obtain ⟨os, hp, -⟩ := hpay st hst (by simpa using hzk)
        exact ⟨st.id, os, by simp [stateOfItem, hp]⟩
      obtain ⟨x, os, hos⟩ := hsome
      have hos' : ownerState (s.take a (judgingPoint Table.v3 s a)).started = some (x, os) := by
        rw [hstart]; exact hos
      obtain ⟨st1, hst1, hk1, -, hp1⟩ := (ownerState_take hos').resolve_right
        (fun ⟨h, _⟩ => h st0 hst0 hk0)
      obtain ⟨os1, hp1', hacc⟩ := hpay st1 hst1 hk1
      rw [hp1] at hp1'
      cases hp1'
      -- what the seats account says
      unfold seatsAccount at hacc
      simp only [Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true, List.any_eq_true,
        List.mem_filter, beq_iff_eq, Bool.not_eq_true', bne_iff_ne, ne_eq,
        List.contains_iff_mem, decide_eq_true_eq] at hacc
      obtain ⟨⟨⟨hseat, hlive⟩, hstartS⟩, hdist⟩ := hacc
      rw [ownersAsSaid_iff, hos', hstart, hended, hownT]
      simp only
      refine ⟨fun it hit => ?_, fun y hy => ?_⟩
      · rcases List.mem_append.1 hit with hit | hit
        · -- an ownership that stood and was not ended
          simp only [ownOf, List.mem_filter, Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true',
            List.contains_append, Bool.or_eq_false_iff, List.contains_iff_mem] at hit
          obtain ⟨hit, hk, hne, hne'⟩ := hit
          have hne : it.id ∉ s.ended := by simpa using hne
          have hne' : it.id ∉ a.ends := by simpa using hne'
          rcases hlive it ⟨hit, hk, by simpa using hne⟩ with ⟨z, hz, hzi⟩ | h
          · refine ⟨z, hz, hzi, ?_⟩
            rcases hseat z hz with ⟨⟨w, ⟨hw, hwk, -⟩, hwi, hwh⟩, -⟩ | ⟨st, hst, ⟨-, hsi⟩, -⟩
            · have : w = it := by
                have e1 := find_of_mem hd hw
                have e2 := find_of_mem hd hit
                rw [hwi, hzi] at e1
                rw [e1] at e2; cases e2; rfl
              rw [← this]; exact hwh
            · exact absurd (by rw [hsi, hzi]; exact List.mem_map.2 ⟨it, hit, rfl⟩) (l1 st hst)
          · exact absurd h hne'
        · -- an ownership that the act starts
          obtain ⟨hitN, hk⟩ := List.mem_filter.1 hit
          obtain ⟨st, hst, rfl⟩ := hNm it hitN
          have hk : st.kind = .ownership := by simpa using hk
          obtain ⟨z, hz, hzi⟩ := (hstartS st hst).resolve_left (fun h => h hk)
          refine ⟨z, hz, hzi, ?_⟩
          rcases hseat z hz with ⟨⟨w, ⟨hw, -, -⟩, hwi, -⟩, -⟩ | ⟨st', hst', ⟨-, hsi⟩, hsh⟩
          · exact absurd (by rw [← hzi, ← hwi]; exact List.mem_map.2 ⟨w, hw, rfl⟩) (l1 st hst)
          · have : st' = st := eq_of_nodup_map l2 hst' hst (by rw [hsi, hzi])
            rw [this] at hsh
            exact hsh
      · rcases hseat y hy with ⟨⟨w, ⟨hw, hwk, hwn⟩, hwi, hwh⟩, hwe⟩ | ⟨st, hst, ⟨hk, hsi⟩, hsh⟩
        · refine ⟨w, List.mem_append_left _ ?_, hwi, hwh⟩
          simp only [ownOf, List.mem_filter, Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true',
            List.contains_append, Bool.or_eq_false_iff]
          refine ⟨hw, hwk, by simpa using hwn, by rw [hwi]; simpa using hwe⟩
        · have hmemN : Item.mk st a.place (judgingPoint Table.v3 s a) ∈ N := by
            rw [← hN]; exact List.mem_map.2 ⟨st, hst, rfl⟩
          refine ⟨Item.mk st a.place (judgingPoint Table.v3 s a),
            List.mem_append_right _ (List.mem_filter.2 ⟨hmemN, (by simp [hk])⟩), hsi, hsh⟩
  · rw [step_refused hj]; exact hown

/-- One step of `Table.v3` keeps a state well made. -/
theorem wellMade_step {base : BaseRecord} {s : State} {a : Act} (h : s.wellMade = true) :
    (step Table.v3 base s a).1.wellMade = true := by
  have h' := h
  simp only [State.wellMade, Bool.and_eq_true] at h'
  obtain ⟨⟨⟨⟨hsound, hshape⟩, hho⟩, hone⟩, hown⟩ := h'
  simp only [State.wellMade, Bool.and_eq_true]
  refine ⟨⟨⟨⟨Machine.Proofs.soundIsKept _ v3_mem base s a hsound, ?_⟩, ?_⟩, oneOwnerSlot_step v3_mem hone⟩,
    ownersAsSaid_step hsound hone hown⟩
  · by_cases hj : judge Table.v3 base s a = .taken
    · rw [step_taken hj, take_started, List.all_append, hshape, Bool.true_and, List.all_eq_true]
      intro y hy
      obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hy
      have := (startBacked_parts ((backed_parts (judge_taken hj).2.1).2.1 st hst)).1
      exact this
    · rw [step_refused hj]; exact hshape
  · by_cases hj : judge Table.v3 base s a = .taken
    · rw [step_taken hj, take_started, hangsOnEarlier_append, hho, Bool.true_and]
      refine hangsOnEarlier_of _ _ fun y hy hh => ?_
      obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hy
      obtain ⟨j, hs, x, hx, hxi, hxk⟩ := hang_source hj hst hh
      exact ⟨j, hs, (x.id, x.kind), (mem_seenAfter _ _ _).2 (.inr ⟨x, hx, rfl⟩), hxi, hxk⟩
    · rw [step_refused hj]; exact hho

end Machine.Proofs.Laws.AD

namespace Machine.Proofs.Laws
open Machine Machine.Proofs.Laws.AD

/-- A helper of the laws. -/
theorem aWellMadeStateStaysWellMade : Machine.Laws.aWellMadeStateStaysWellMade := by
  intro s hs
  exact ⟨fun base h => run_induct (P := fun st => st.wellMade = true)
      (fun _ _ hst => wellMade_step hst) h s hs,
    fun h => runBase_induct (P := fun st => st.wellMade = true)
      (fun _ _ _ hst => wellMade_step hst) h s hs⟩

/-- Law 17. -/
theorem theOwnerStateSaysWhoOwns : Machine.Laws.theOwnerStateSaysWhoOwns := by
  intro s hs
  obtain ⟨h1, h2⟩ := aWellMadeStateStaysWellMade s hs
  have key : ∀ st : State, st.wellMade = true → st.ownersAsSaid = true := by
    intro st h
    simp only [State.wellMade, Bool.and_eq_true] at h
    exact h.2
  exact ⟨fun base h => key _ (h1 base h), fun h => key _ (h2 h)⟩

end Machine.Proofs.Laws
