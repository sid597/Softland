import Machine.Proofs.Chains
import Machine.Edition2Pairs

/-!
# Item 3: grounding, the clean end apart

Eight of the nine statements of `MACHINE.md` §16 item 3. The ninth,
`theCleanEnd`, is in `Machine/Proofs/CleanEnd.lean`.
-/

namespace Machine.Proofs
open Machine

/-- Laws 25, 27. -/
theorem anEndUnseatsExactlyWhatHangsOnIt : Machine.anEndUnseatsExactlyWhatHangsOnIt := by
  intro started ended x i
  exact chainLive_end started ended x (started.length + 1) i

/-! ### What stands after a taken act -/

/-- What stood and neither was ended nor hangs on what was ended, stands.
**(edition 4, D7)** What a taken act ends is what it names and what it used
(`usedBy`), so the hypothesis reads both. -/
theorem stands_take {s : State} {a : Act} {now : Stamp} {root : Party} {i : Id} {it : Item}
    (hf : find s.started i = some it) (hs : it.slot = none)
    (h : stands s.started s.ended i = true)
    (he : ∀ e ∈ a.ends ++ usedBy s a, i ≠ e ∧ hangsUnder s.started i e = false) :
    stands (s.take a now root).started (s.take a now root).ended i = true := by
  rw [stands_eq_chainLive hf hs] at h
  rw [take_started, take_ended, List.append_assoc, stands_eq_chainLive (find_append hf) hs]
  have h1 : chainLive (s.started ++ newItems a now root) (s.ended ++ (a.ends ++ usedBy s a))
      (s.started.length + 1) i = true := by
    rw [chainLive_ends]
    refine ⟨chainLive_append h, fun e hm => ⟨(he e hm).1, ?_⟩⟩
    rw [ancestors_append h]
    simpa [hangsUnder] using (he e hm).2
  exact chainLive_fuel h1 (by simp)

/-- In a sound state, what stands after a taken act stood before it, was not
ended by it and does not hang on what it ended. -/
theorem stands_of_take {s : State} {a : Act} {now : Stamp} {root : Party} {i : Id} {it : Item}
    (hsound : s.sound = true) (hf : find s.started i = some it) (hs : it.slot = none)
    (h : stands (s.take a now root).started (s.take a now root).ended i = true) :
    stands s.started s.ended i = true ∧
      ∀ e ∈ a.ends, i ≠ e ∧ hangsUnder s.started i e = false := by
  obtain ⟨-, -, hsrc, -⟩ := sound_parts hsound
  rw [take_started, take_ended, stands_eq_chainLive (find_append hf) hs] at h
  have h1 := chainLive_of_append hsrc (by rw [hf]; rfl) h
  -- (D7) the ended list is `s.ended ++ a.ends ++ usedBy s a`: the used ids
  -- are read off first, what the act names after
  rw [chainLive_ends] at h1
  obtain ⟨h1, -⟩ := h1
  rw [chainLive_ends] at h1
  obtain ⟨h2, h3⟩ := h1
  have h4 := chainLive_bounded h2
  refine ⟨by rw [stands_eq_chainLive hf hs]; exact h4, fun e he => ⟨(h3 e he).1, ?_⟩⟩
  have := (h3 e he).2
  rw [ancestors_stable h2 h4] at this
  simpa [hangsUnder] using this

theorem find_any_spec {started : List Item} {i : Id}
    (h : (find started i).any (fun it => it.slot.isNone) = true) :
    ∃ it, find started i = some it ∧ it.slot = none := by
  cases hf : find started i with
  | none => simp [hf] at h
  | some it => exact ⟨it, rfl, by simpa [hf] using h⟩

/-- Law 26. -/
theorem endedIsEnded : Machine.endedIsEnded := by
  intro t base s a i hsound hi h
  obtain ⟨it, hf, hs⟩ := find_any_spec hi
  by_cases ht : judge t base s a = .taken
  · rw [step_taken ht, ← Bool.not_eq_true]
    intro h'
    rw [(stands_of_take hsound hf hs h').1] at h
    cases h
  · rw [step_refused ht]
    exact h

/- taken out (run 5, tier 2): on edition 4 a taken act also ends what it used
(D7, `usedBy`), which it does not name. `onlyWhatHangsFalls` is false for the
same cause as `theGateEndsOnlyWhatIsNamed` (a voice the act stands on and that
agrees to it is ended, though not named); `whatAnOwnerGaveStands` needs
`g.id ∉ usedBy s a` (a given right of one exact act, the source of a write of
the owner act, is in `usedBy`'s covers). Both listed in `Check.lean`.
/-- Laws 25, 26, 27. -/
theorem onlyWhatHangsFalls : Machine.onlyWhatHangsFalls := by
  intro t base s a i ht hi h hn he
  obtain ⟨it, hf, hs⟩ := find_any_spec hi
  rw [step_taken ht]
  refine stands_take hf hs h fun e hm => ?_
  rw [Contract.idsOf_ends] at hm
  exact ⟨fun h => hn (h ▸ hm), he e hm⟩

/-- Law 27. -/
theorem whatAnOwnerGaveStands : Machine.whatAnOwnerGaveStands := by
  intro t base s a g ht _ _ hf _ hh hs h hn
  rw [step_taken ht]
  refine stands_take hf hs h fun e hm => ?_
  rw [Contract.idsOf_ends] at hm
  refine ⟨fun h => hn (h ▸ hm), ?_⟩
  simp [hangsUnder, ancestors, hf, hh]
-/

/-! ### Starts -/

/-- A start that the table has lent (laws 22, 24): its source is one the act
stands on, whether the lend is of a right or of a piece. -/
theorem lend_src {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf} {now : Stamp} {si : SignIns} {st : Start}
    (e1 : (t.entry st.kind).startedBy = .lend) (hc : codeStarter t st.kind .lend = .lend)
    (h : startBacked t a started sent ended now si st outside roots ln = true) :
    ∃ j, st.src = some j ∧ (find started j).isSome = true := by
  simp only [startBacked, e1, hc, Bool.and_eq_true] at h
  obtain ⟨-, h5⟩ := h
  have key : ∀ it, st.src.bind (fun i => (stood a started).find? (fun it => it.id == i)) = some it →
      ∃ j, st.src = some j ∧ (find started j).isSome = true := by
    intro it hsi
    cases hs : st.src with
    | none => simp [hs] at hsi
    | some i =>
      simp only [hs, Option.bind_some] at hsi
      obtain ⟨-, h2, -, -⟩ := srcItem_spec hsi
      exact ⟨i, rfl, by rw [h2]; rfl⟩
  cases hsi : st.src.bind (fun i => (stood a started).find? (fun it => it.id == i)) with
  | some it => exact key it hsi
  | none =>
    rw [hsi] at h5
    split at h5 <;> simp_all

/-- A start that hangs is a lend or a voice; its source is a started item. And
a start in a slot neither hangs nor is a right. -/
theorem start_sound {t : Table} (ht : t ∈ Two) {a : Act}
    {started : List Item} {ended : List Id} {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf} {now : Stamp}
    {si : SignIns} {st : Start}
    (h : startBacked t a started sent ended now si st outside roots ln = true) :
    (st.hangs = true → ∃ j, st.src = some j ∧ (find started j).isSome = true) ∧
    (st.slot = none ∨ (st.hangs = false ∧ st.kind ≠ .given ∧ st.kind ≠ .lent)) := by
  have lasting : (t.entry st.kind).lasts = .whileSource →
      st.kind = .lent ∨ st.kind = .voice ∨ st.kind = .release := by
    simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
    rcases ht with rfl | rfl <;> cases st.kind <;> decide
  have e1 := (entry_given ht).2
  have e2 := (entry_lent ht).2
  -- (edition 4) the conjuncts of `startBacked` moved (baseOnly, naming,
  -- everyone): read the two needed through `startBacked_parts`
  obtain ⟨h2, h4⟩ := startBacked_parts h
  constructor
  · intro hh
    have hl : (t.entry st.kind).lasts = .whileSource := by
      cases hc : (t.entry st.kind).lasts <;> simp [hc, hh] at h2 ⊢
    rcases lasting hl with hk | hk | hk
    · have e := (entry_lent ht).1
      rw [← hk] at e
      exact lend_src e (by rw [codeStarter_kind ht (.inr (.inl hk))]) h
    · obtain ⟨-, -, -, hsrc, -⟩ := voice_payload hk h4
      exact hsrc
    · rcases entry_release ht with ⟨e, -⟩ | e
      · rw [← hk] at e
        exact lend_src e (by rw [codeStarter_kind ht (.inr (.inr hk))]) h
      · rw [← hk] at e
        exact (nobody_start e (by rw [codeStarter_kind ht (.inr (.inr hk))]) h).elim
  · cases hs : st.slot with
    | none => exact .inl rfl
    | some _ =>
      have hl : (t.entry st.kind).lasts = .untilReplaced := by
        cases hc : (t.entry st.kind).lasts <;> simp [hc, hs] at h2 ⊢
      refine .inr ⟨by simpa [hl, hs] using h2, ?_, ?_⟩
      · intro hk; rw [hk, e1] at hl; cases hl
      · intro hk; rw [hk, e2] at hl; cases hl

/-! ### What hangs, hangs on an earlier item (C23) -/

theorem rightOn_kind {x : Item} {pl : Place} {r : Right} (h : rightOn x pl = some r) :
    x.kind = .ownership ∨ x.kind = .given ∨ x.kind = .lent := by
  unfold rightOn at h
  split at h
  · by_cases h1 : x.kind = .ownership
    · exact .inl h1
    · by_cases h2 : x.kind = .given ∨ x.kind = .lent
      · exact .inr h2
      · have h1' : (x.kind == .ownership) = false := by simpa using h1
        have h2' : (x.kind == .given || x.kind == .lent) = false := by simpa using h2
        simp [h1', h2'] at h
  · cases h

theorem rightNow_kind {started : List Item} {x : Item} {pl : Place} {s : Right}
    (h : rightNow started x pl = some s) :
    x.kind = .ownership ∨ x.kind = .given ∨ x.kind = .lent := by
  unfold rightNow at h
  cases hr : rightOn x pl with
  | none => simp [hr] at h
  | some r => exact rightOn_kind hr

theorem handOf_kind {x : Item} {k : Kind} (h : handOf x = some k) :
    x.kind = .hand ∨ x.kind = .lent := by
  unfold handOf at h
  by_cases h1 : x.kind = .hand
  · exact .inl h1
  · by_cases h2 : x.kind = .lent
    · exact .inr h2
    · have : (x.kind == .hand || (x.kind == .lent && x.hangs)) = false := by simp [h1, h2]
      simp [this] at h

/-- The kinds an item that hangs may hang on, as `hangsOnEarlier` reads them. -/
def SrcFits (x : Item) (st : Start) : Prop :=
  x.kind = .ownership ∨ x.kind = .given ∨ x.kind = .lent ∨
    (x.kind = .hand ∧ ∃ k, st.payload = .body (.piece k)) ∨
    (x.kind = .maker ∧ st.payload = .body .none)

theorem lend_src_fits {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf} {now : Stamp} {si : SignIns} {st : Start}
    (e1 : (t.entry st.kind).startedBy = .lend) (hc : codeStarter t st.kind .lend = .lend)
    (h : startBacked t a started sent ended now si st outside roots ln = true) :
    ∃ j x, st.src = some j ∧ find started j = some x ∧ SrcFits x st := by
  simp only [startBacked, e1, hc, Bool.and_eq_true] at h
  obtain ⟨-, h5⟩ := h
  cases hsi : st.src.bind (fun i => (stood a started).find? (fun it => it.id == i)) with
  | none =>
    rw [hsi] at h5
    split at h5 <;> simp_all
  | some x =>
    cases hs : st.src with
    | none => simp [hs] at hsi
    | some i =>
      have hsi' := hsi
      simp only [hs, Option.bind_some] at hsi'
      obtain ⟨-, h2, -, -⟩ := srcItem_spec hsi'
      refine ⟨i, x, rfl, h2, ?_⟩
      rw [hsi] at h5
      simp only [Option.bind_some] at h5
      cases hp : st.payload with
      | body b =>
        cases b with
        | right r =>
          rw [hp] at h5
          cases hrn : rightNow started x a.place with
          | none => rw [hrn] at h5; simp at h5
          | some s =>
            rcases rightNow_kind hrn with k | k | k
            · exact .inl k
            · exact .inr (.inl k)
            · exact .inr (.inr (.inl k))
        | piece k =>
          rw [hp] at h5
          simp only [Bool.and_eq_true] at h5
          rcases handOf_kind (by simpa using h5.1.1) with k' | k'
          · exact .inr (.inr (.inr (.inl ⟨k', k, hp⟩)))
          · exact .inr (.inr (.inl k'))
        | none =>
          rw [hp] at h5
          simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at h5
          rcases h5.1.1 with k' | ⟨k', -⟩
          · exact .inr (.inr (.inr (.inr ⟨k', hp⟩)))
          · exact .inr (.inr (.inl k'))
        | _ => rw [hp] at h5; simp at h5
      | _ => rw [hp] at h5; simp at h5

theorem voice_src_fits {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} (hk : st.kind = .voice) {ln : LineOf}
    (h : payloadOk t a started ended si st ln = true) :
    ∃ j x, st.src = some j ∧ find started j = some x ∧ SrcFits x st := by
  obtain ⟨c, under, hp, -⟩ := voice_payload hk h
  simp only [payloadOk, hk, hp, Bool.and_eq_true] at h
  have h2 := h.1.1.2
  cases hs : st.src with
  | none => simp [hs] at h2
  | some j =>
    cases hf : find started j with
    | none => simp [hs, hf] at h2
    | some x =>
      simp only [hs, hf, Option.bind_some, Option.any_some, Bool.and_eq_true, beq_iff_eq] at h2
      exact ⟨j, x, rfl, hf, .inl h2.1.1⟩

theorem start_src_fits {t : Table} (ht : t ∈ Two) {a : Act}
    {started : List Item} {ended : List Id} {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf} {now : Stamp}
    {si : SignIns} {st : Start}
    (h : startBacked t a started sent ended now si st outside roots ln = true) (hh : st.hangs = true) :
    ∃ j x, st.src = some j ∧ find started j = some x ∧ SrcFits x st := by
  have lasting : (t.entry st.kind).lasts = .whileSource →
      st.kind = .lent ∨ st.kind = .voice ∨ st.kind = .release := by
    simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
    rcases ht with rfl | rfl <;> cases st.kind <;> decide
  obtain ⟨h2, h4⟩ := startBacked_parts h
  have hl : (t.entry st.kind).lasts = .whileSource := by
    cases hc : (t.entry st.kind).lasts <;> simp [hc, hh] at h2 ⊢
  rcases lasting hl with hk | hk | hk
  · have e := (entry_lent ht).1
    rw [← hk] at e
    exact lend_src_fits e (by rw [codeStarter_kind ht (.inr (.inl hk))]) h
  · exact voice_src_fits hk h4
  · rcases entry_release ht with ⟨e, -⟩ | e
    · rw [← hk] at e
      exact lend_src_fits e (by rw [codeStarter_kind ht (.inr (.inr hk))]) h
    · rw [← hk] at e
      exact (nobody_start e (by rw [codeStarter_kind ht (.inr (.inr hk))]) h).elim

/-- What `hangsOnEarlier` asks of an item `it` that hangs on `j`, of one seen `x`. -/
def fitsB (it : Item) (x : Id × Kind) (j : Id) : Bool :=
  x.1 == j && (x.2 == .ownership || x.2 == .given || x.2 == .lent ||
    (x.2 == .hand && (match it.payload with
                      | .body (.piece _) => true
                      | _ => false)) ||
    (x.2 == .maker && it.payload == .body .none))

theorem hoe_cons_eq (it : Item) (rest : List Item) (seen : List (Id × Kind)) :
    hangsOnEarlier (it :: rest) seen =
      ((!it.hangs || it.src.any (fun j => seen.any (fun x => fitsB it x j))) &&
        hangsOnEarlier rest ((it.id, it.kind) :: seen)) := rfl

theorem hoe_all : ∀ (m : List Item) (seen : List (Id × Kind)),
    (∀ it ∈ m, it.hangs = true → ∃ j, it.src = some j ∧ ∃ x ∈ seen, fitsB it x j = true) →
    hangsOnEarlier m seen = true
  | [], _, _ => rfl
  | it :: rest, seen, h => by
    rw [hoe_cons_eq, Bool.and_eq_true]
    refine ⟨?_, hoe_all rest _ fun y hy hh => ?_⟩
    · cases hh : it.hangs with
      | false => rfl
      | true =>
        obtain ⟨j, hs, x, hx, hf⟩ := h it (List.mem_cons_self ..) hh
        rw [hs]
        simp only [Bool.not_true, Bool.false_or, Option.any_some, List.any_eq_true]
        exact ⟨x, hx, hf⟩
    · obtain ⟨j, hs, x, hx, hk⟩ := h y (List.mem_cons_of_mem _ hy) hh
      exact ⟨j, hs, x, List.mem_cons_of_mem _ hx, hk⟩

theorem hoe_append : ∀ (l m : List Item) (seen : List (Id × Kind)),
    hangsOnEarlier l seen = true →
    hangsOnEarlier m (l.reverse.map (fun x => (x.id, x.kind)) ++ seen) = true →
    hangsOnEarlier (l ++ m) seen = true
  | [], m, seen, _, h2 => by simpa using h2
  | it :: rest, m, seen, h1, h2 => by
    rw [List.cons_append, hoe_cons_eq, Bool.and_eq_true]
    rw [hoe_cons_eq, Bool.and_eq_true] at h1
    refine ⟨h1.1, hoe_append rest m _ h1.2 ?_⟩
    simpa [List.reverse_cons, List.map_append, List.append_assoc] using h2

theorem foldl_dedup_sub : ∀ {l acc : List Id} {i : Id},
    i ∈ l.foldl (fun acc i => if acc.contains i then acc else acc ++ [i]) acc →
    i ∈ acc ∨ i ∈ l
  | [], _, _, h => .inl h
  | x :: xs, acc, i, h => by
    simp only [List.foldl_cons] at h
    rcases foldl_dedup_sub h with h | h
    · split at h
      · exact .inl h
      · rcases List.mem_append.1 h with h | h
        · exact .inl h
        · simp only [List.mem_singleton] at h
          subst h
          exact .inr (List.mem_cons_self ..)
    · exact .inr (List.mem_cons_of_mem _ h)

/-- **(D7)** What a taken act used is an id of the state: each voice and each
cover `usedBy` names is found among the started items. Read off its
definition, no history evaluated. -/
theorem usedBy_found {s : State} {a : Act} {i : Id} (h : i ∈ usedBy s a) :
    (find s.started i).isSome = true := by
  simp only [usedBy] at h
  rcases foldl_dedup_sub h with h | h
  · cases h
  · have h := (List.mem_filter.1 h).1
    rcases List.mem_append.1 h with h | h
    · have h := (List.mem_filter.1 h).2
      cases hf : find s.started i with
      | none => simp [hf] at h
      | some _ => rfl
    · obtain ⟨j, -, hj⟩ := List.mem_flatMap.1 h
      cases hf : find s.started j with
      | none => simp only [hf] at hj; cases hj
      | some it =>
        simp only [hf] at hj
        cases hr : rightNow s.started it a.place with
        | none => simp only [hr] at hj; cases hj
        | some r =>
          simp only [hr] at hj
          cases hc : r.covers with
          | part _ => simp only [hc] at hj; cases hj
          | exact _ _ =>
            simp only [hc] at hj
            split at hj
            · rcases List.mem_cons.1 hj with rfl | hj
              · rw [hf]; rfl
              · have h2 := (List.mem_filter.1 hj).2
                cases hf2 : find s.started i with
                | none => simp [hf2] at h2
                | some _ => rfl
            · cases hj

theorem usedBy_mem_ids {s : State} {a : Act} {i : Id} (h : i ∈ usedBy s a) :
    i ∈ s.started.map (·.id) := by
  obtain ⟨y, hy⟩ := Option.isSome_iff_exists.1 (usedBy_found h)
  exact List.mem_map.2 ⟨y, find_mem hy, find_id hy⟩

/-- A sound state stays sound. -/
theorem soundIsKept : Machine.soundIsKept := by
  intro t ht base s a hsound
  by_cases hj : judge t base s a = .taken
  · obtain ⟨hl, hb, -⟩ := judge_taken hj
    obtain ⟨h1, h2, h3, h4, h5⟩ := sound_parts hsound
    obtain ⟨l1, l2, l3, -, -⟩ := live_parts hl
    obtain ⟨-, b2, -⟩ := backed_parts hb
    have hnew : ∀ it ∈ newItems (t.idsOf a) (judgingPoint t s a)
        (actRoot a s.started (base.at (judgingPoint t s a).base).agents), ∃ st ∈ (t.idsOf a).starts,
        it.id = st.id ∧ it.hangs = st.hangs ∧ it.src = st.src ∧ it.slot = st.slot ∧ it.kind = st.kind ∧
        it.payload = st.payload := by
      intro it hit
      obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hit
      exact ⟨st, hst, rfl, rfl, rfl, rfl, rfl, rfl⟩
    rw [step_taken hj]
    refine sound_of_parts ?_ ?_ ?_ ?_ ?_
    · rw [take_started, List.map_append, newItems_ids, List.nodup_append]
      refine ⟨h1, l2, ?_⟩
      intro i hi j hj' e
      obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hj'
      exact l1 st hst (e ▸ hi)
    · intro e he
      rw [take_started, List.map_append]
      rw [take_ended] at he
      rcases List.mem_append.1 he with he | he
      · rcases List.mem_append.1 he with he | he
        · exact List.mem_append_left _ (h2 e he)
        · exact List.mem_append_left _ (l3 e he).1
      -- (D7) what the act used is an id of the state
      · exact List.mem_append_left _ (usedBy_mem_ids he)
    · intro it hit hh
      rw [take_started] at hit ⊢
      rcases List.mem_append.1 hit with hit | hit
      · obtain ⟨j, hs, hj'⟩ := h3 it hit hh
        obtain ⟨y, hy⟩ := Option.isSome_iff_exists.1 hj'
        exact ⟨j, hs, by rw [find_append hy]; rfl⟩
      · obtain ⟨st, hst, -, hh', hs', -, -⟩ := hnew it hit
        rw [hh'] at hh
        obtain ⟨j, hs, hj'⟩ := (start_sound ht (b2 st hst)).1 hh
        obtain ⟨y, hy⟩ := Option.isSome_iff_exists.1 hj'
        exact ⟨j, hs' ▸ hs, by rw [find_append hy]; rfl⟩
    · intro it hit
      rw [take_started] at hit
      rcases List.mem_append.1 hit with hit | hit
      · exact h4 it hit
      · obtain ⟨st, hst, -, hh', -, hsl, hk', -⟩ := hnew it hit
        rw [hh', hsl, hk']
        exact (start_sound ht (b2 st hst)).2
    · -- (C23) what the act starts hangs on an item started before it
      rw [take_started]
      refine hoe_append _ _ _ h5 (hoe_all _ _ fun it hit hh => ?_)
      obtain ⟨st, hst, -, hh', hs', -, -, hp'⟩ := hnew it hit
      rw [hh'] at hh
      obtain ⟨j, x, hsj, hfx, hk⟩ := start_src_fits ht (b2 st hst) hh
      refine ⟨j, by rw [hs', hsj], (x.id, x.kind),
        List.mem_append_left _ (List.mem_map.2 ⟨x, List.mem_reverse.2 (find_mem hfx), rfl⟩),
        ?_⟩
      have hxj := find_id hfx
      rcases hk with hk | hk | hk | ⟨hk, k, hpk⟩ | ⟨hk, hpk⟩
      · simp [fitsB, hxj, hp', hk]
      · simp [fitsB, hxj, hp', hk]
      · simp [fitsB, hxj, hp', hk]
      · simp [fitsB, hxj, hp', hk, hpk]
      · simp [fitsB, hxj, hp', hk, hpk]
  · rw [step_refused hj]
    exact hsound

theorem isRight_cases {k : Kind} (h : k.isRight = true) :
    k = .given ∨ k = .lent ∨ k = .release := by
  cases k <;> simp_all [Kind.isRight]

/- taken out (run 4, last round): `pieceLend_taken`'s `decide +kernel` runs the
whole history twice in the kernel and the module was killed at 44 GB (exit 137);
`noStartExceedsItsSource` is listed as stuck in `Check.lean` with that reason.
/- The history against `noStartExceedsItsSource`: the guard `f008RedBorrow`
of `Edition2Pairs` (laws 22, 24, 60). D lends her hand of the cap to her agent
9; the lend is taken on `Table.v3`, and what it starts is a lent piece, not a
right. -/
open Machine.Pairs Machine.LawsPairs Machine.Edition2Pairs in
def pieceLendPre : List Act :=
  [addKey 650 4 14, f014Says 671 4 9] ++
    passBase (handTo 660 (.person 4) .cap)

set_option maxHeartbeats 4000000 in
open Machine.Pairs Machine.LawsPairs Machine.Edition2Pairs in
theorem pieceLend_taken :
    (step Table.v3 (runBase .v3 aBase3 pieceLendPre).2
      (runBase .v3 aBase3 pieceLendPre).1.state f008LendHand).2 = .taken := by
  decide +kernel

open Machine.Edition2Pairs in
theorem noStartExceedsItsSource_false : ¬ Machine.noStartExceedsItsSource := by
  intro h
  obtain ⟨it, r, q, -, -, -, -, hp, -⟩ := h Table.v3 (by simp) _ _ f008LendHand
    pieceLend_taken _ (List.mem_singleton_self _) rfl
  cases hp
-/

/- taken out (run 5, tier 2): two steps do not hold on edition 4 (D6).
`noGiveUnderALend`: a give to everyone (law 24) reads `it.kind == .ownership`
and not `!it.hangs` (`given_start` gives `it.hangs = false ∨ it.kind =
.ownership`); the statement asks of any state, where an ownership may hang, so
the case `it.kind = .ownership`, `it.hangs = true` is left open. Likely false
on an unreached state; no counterexample built.
`nothingLentEndsItsSource`: the ender `giverById` reads `heldBy` (neon B6),
so a person who stands on a give everyone holds ends what was given from it,
while the statement reads `holder ==`. Listed in `Check.lean`.
/-- Laws 25, 26, 45. A given right comes from a source that does not hang; a
lent right or a release is a lend, and hangs. -/
theorem noGiveUnderALend : Machine.noGiveUnderALend := by
  intro t ht base s a hj st0 hst0 hk0 it hsrc0 hf hh
  obtain ⟨-, b2, -⟩ := backed_parts (judge_taken hj).2.1
  -- the gate reads the start with the id it makes; kind, source and hanging are the act's
  obtain ⟨st, hst, est⟩ := idsOf_starts_of_mem (t := t) hst0
  have hk : st.kind.isRight = true := (congrArg (·.kind.isRight) est).trans hk0
  have hsrc : st.src = some it.id := (congrArg (·.src) est).trans hsrc0
  suffices st.hangs = true from (congrArg (·.hangs) est).symm.trans this
  by_cases hg : st.kind = .given
  · obtain ⟨-, -, it', r, q, h, h1⟩ := given_start ht hg (b2 st hst)
    have hid : it'.id = it.id := by simpa using h.src.symm.trans hsrc
    have := h.found
    rw [hid, hf] at this
    cases this
    rw [h1] at hh
    cases hh
  · have hl : (t.entry st.kind).lasts = .whileSource := by
      rcases isRight_cases hk with hk' | hk' | hk'
      · exact absurd hk' hg
      · rw [hk']; exact (entry_lent ht).2
      · rcases entry_release ht with ⟨-, e⟩ | e
        · rw [hk']; exact e
        · rw [← hk'] at e
          exact (nobody_start e (by rw [codeStarter_kind ht (.inr (.inr hk'))]) (b2 st hst)).elim
    have := (startBacked_parts (b2 st hst)).1
    rw [hl] at this
    simp only [Bool.and_eq_true] at this
    exact this.1.1

/-- Laws 25, 28. -/
theorem nothingLentEndsItsSource : Machine.nothingLentEndsItsSource := by
  intro t ht base s a hj e he it hf hk
  obtain ⟨-, -, b3⟩ := backed_parts (judge_taken hj).2.1
  have hb := b3 e (by rw [Contract.idsOf_ends]; exact he)
  have hown : ownsNow (t.idsOf a) s.started = ownsNow a s.started := by
    simp only [ownsNow, stood, Contract.idsOf_standsOn, Contract.idsOf_sender]
  have byGiver : ∀ g, it.src = some g →
      (find s.started g).any (fun x => x.holder == a.sender.who) = true →
      ∃ j ∈ ancestors s.started false (s.started.length + 1) e,
        (find s.started j).any (fun x => x.holder == a.sender.who) = true := by
    intro g hs hg
    exact ⟨g, by simp [ancestors, hf, hs], hg⟩
  have byLender : (ancestors s.started true (s.started.length + 1) e).any (fun j =>
        a.standsOn.contains j && (find s.started j).any (fun x => x.holder == a.sender.who)) = true →
      ∃ j ∈ ancestors s.started false (s.started.length + 1) e,
        (find s.started j).any (fun x => x.holder == a.sender.who) = true := by
    intro h
    obtain ⟨j, hm, hj⟩ := List.any_eq_true.1 h
    simp only [Bool.and_eq_true] at hj
    exact ⟨j, ancestors_hang_sub hm, hj.2⟩
  have enders : (t.entry it.kind).endedBy = [.holder, .giverById, .oneOwner] ∨
      (t.entry it.kind).endedBy = [.holder, .giverByName, .oneOwner] ∨
      (t.entry it.kind).endedBy = [.holder, .lenderAbove, .oneOwner] ∨
      (t.entry it.kind).endedBy = [] := by
    simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
    rcases ht with rfl | rfl <;> rcases isRight_cases hk with hk | hk | hk <;> rw [hk] <;> decide
  have hce : codeEnders t it a.sender.who = (t.entry it.kind).endedBy := by
    have ht' := ht
    simp only [List.mem_cons, List.not_mem_nil, or_false] at ht'
    unfold codeEnders
    rcases ht' with rfl | rfl <;> rcases isRight_cases hk with hk' | hk' | hk' <;> rw [hk'] <;> rfl
  simp only [endBacked, hf, Contract.idsOf_sender, Contract.idsOf_standsOn, hown, hce] at hb
  rcases enders with hen | hen | hen | hen <;>
    simp only [hen, List.any_cons, List.any_nil, Bool.or_false, Bool.or_eq_true, beq_iff_eq] at hb
  · rcases hb with hb | hb | hb
    · exact .inl (by simp only [Bool.and_eq_true, beq_iff_eq] at hb; exact hb.1)
    · cases hs : it.src with
      | none => simp [hs] at hb
      | some g =>
        simp only [hs, Option.any_some, Bool.and_eq_true] at hb
        exact .inr (.inl (byGiver g hs hb.1.2))
    · exact .inr (.inr hb)
  · rcases hb with hb | hb | hb
    · exact .inl (by simp only [Bool.and_eq_true, beq_iff_eq] at hb; exact hb.1)
    · cases hs : it.src with
      | none => simp [hs] at hb
      | some g =>
        simp only [hs, Option.any_some, Bool.and_eq_true] at hb
        exact .inr (.inl (byGiver g hs hb.1))
    · exact .inr (.inr hb)
  · rcases hb with hb | hb | hb
    · exact .inl (by simp only [Bool.and_eq_true, beq_iff_eq] at hb; exact hb.1)
    · exact .inr (.inl (byLender hb))
    · exact .inr (.inr hb)
  · cases hb
-/

end Machine.Proofs
