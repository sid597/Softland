import Machine.Laws.D_Owners
import Machine.Contract
import Machine.Proofs.Ed4.Reached_Proofs

/-! # The stuck statements, tier 1 (run 5, stage 3), on `Frozen: 28c5f962`

The map's rows 2 to 6 (`R5/cause-map.md`, "The 16 stuck"). Closed here:
`theOwnerStateSaysWhoOwns` (row 6), by `reached_of_step` over an invariant
`Inv` of five parts: every item has its shape (`shaped_step`, had), the ids
differ, every ended id is a started one, every narrowing names a given, lent
or release item of the line, and the owner state says who owns
(`State.ownersAsSaid`). The step goes through the contract:
`Line.step_state`, `judge_taken_live`, `judge_taken_backed`,
`liveWith_starts_new`, `liveWith_distinct`, `liveWith_ends_live`,
`Backed_starts`, `Backed_ends`, `startBacked_payloadOk`,
`startBacked_starterOk`, `endBacked_iff`, `take_started`, `take_ended`,
`mem_take_started`. What the contract lacked, proved here: `starter_ownership`
(an ownership is started only beside an owner state), `ender_ownership` (an
ownership is ended only beside one), `payloadOk_ownerState`,
`payloadOk_narrowing`, `mem_usedBy` (what an act uses up is a voice or a right
whose cover is one exact act, D7) and `own_not_usedBy` (no live ownership is
among what an act uses up).

No `sorry`, no `native_decide`, no axiom of ours. -/

namespace Machine.Proofs.Ed4.Stuck
open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.Reached

/-! ## Lists of ids (copied from `Ed3/Invariants.lean`, made generic) -/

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
    exact ⟨by rw [hx]; rfl, ih⟩

theorem distinct_inj {β : Type} (f : β → Id) : ∀ (S : List β), distinct (S.map f) = true →
    ∀ x ∈ S, ∀ y ∈ S, f x = f y → x = y
  | [], _, _, hx, _, _, _ => nomatch hx
  | z :: zs, h, x, hx, y, hy, e => by
    simp only [List.map_cons, distinct, Bool.and_eq_true, Bool.not_eq_true'] at h
    rcases List.mem_cons.mp hx with ex | hx' <;> rcases List.mem_cons.mp hy with ey | hy'
    · rw [ex, ey]
    · exfalso
      have hc : (zs.map f).contains (f z) = true :=
        List.contains_iff_mem.mpr (List.mem_map.mpr ⟨y, hy', by rw [← e, ex]⟩)
      rw [h.1] at hc; cases hc
    · exfalso
      have hc : (zs.map f).contains (f z) = true :=
        List.contains_iff_mem.mpr (List.mem_map.mpr ⟨x, hx', by rw [e, ey]⟩)
      rw [h.1] at hc; cases hc
    · exact distinct_inj f zs h.2 x hx' y hy' e

theorem contains_false_iff {E : List Id} {x : Id} : E.contains x = false ↔ x ∉ E := by
  rw [← List.contains_iff_mem]; cases E.contains x <;> simp

theorem find_some {L : List Item} {j : Id} {x : Item} (h : find L j = some x) :
    x ∈ L ∧ x.id = j := by
  unfold find at h
  exact ⟨List.mem_of_find?_eq_some h, by simpa using List.find?_some h⟩

theorem find_of_mem {L : List Item} (hd : distinct (L.map (·.id)) = true) {x : Item}
    (hx : x ∈ L) : find L x.id = some x := by
  have hs : (find L x.id).isSome = true := by
    unfold find; exact List.find?_isSome.mpr ⟨x, hx, by simp⟩
  obtain ⟨y, hy⟩ := Option.isSome_iff_exists.mp hs
  obtain ⟨hyL, hyid⟩ := find_some hy
  rw [hy, distinct_inj (fun it : Item => it.id) L hd y hyL x hx hyid]

theorem mem_dedup : ∀ (l init : List Id) (x : Id),
    x ∈ l.foldl (fun acc i => if acc.contains i then acc else acc ++ [i]) init →
      x ∈ init ∨ x ∈ l
  | [], _, _, h => Or.inl h
  | y :: ys, init, x, h => by
    rw [List.foldl_cons] at h
    rcases mem_dedup ys _ x h with h | h
    · split at h
      · exact Or.inl h
      · rcases List.mem_append.mp h with h | h
        · exact Or.inl h
        · rw [List.mem_singleton] at h; subst h; exact Or.inr (List.mem_cons_self ..)
    · exact Or.inr (List.mem_cons_of_mem _ h)

/-! ## What an act uses up (D7) -/

/-- What a taken act uses up is an item of the line: a voice, or a right whose
cover, as it stands now, is one exact act. -/
theorem mem_usedBy {s : State} {a : Act} {i : Id} (h : i ∈ usedBy s a) :
    ∃ x, find s.started i = some x ∧
      (x.kind = .voice ∨
        ∃ xr, rightNow s.started x a.place = some xr ∧ ∃ p d, xr.covers = .exact p d) := by
  unfold usedBy at h
  dsimp only at h
  rcases mem_dedup _ [] i h with h | h
  · cases h
  simp only [List.mem_filter] at h
  rcases List.mem_append.mp h.1 with hv | hc
  · simp only [List.mem_filter] at hv
    have hv2 := hv.2
    cases hf : find s.started i with
    | none => simp [hf] at hv2
    | some x =>
      simp only [hf, Option.any_some, Bool.and_eq_true, beq_iff_eq] at hv2
      exact ⟨x, rfl, Or.inl hv2.1⟩
  · simp only [List.mem_flatMap] at hc
    obtain ⟨i', -, hi'⟩ := hc
    cases hf' : find s.started i' with
    | none => simp [hf'] at hi'
    | some it =>
      simp only [hf'] at hi'
      cases hr : rightNow s.started it a.place with
      | none => simp [hr] at hi'
      | some r =>
        simp only [hr] at hi'
        cases hcov : r.covers with
        | part n => simp [hcov] at hi'
        | exact p d =>
          simp only [hcov] at hi'
          split at hi'
          · rcases List.mem_cons.mp hi' with rfl | hj
            · exact ⟨it, hf', Or.inr ⟨r, hr, p, d, hcov⟩⟩
            · simp only [List.mem_filter] at hj
              have hj2 := hj.2
              cases hf : find s.started i with
              | none => simp [hf] at hj2
              | some x =>
                simp only [hf, Option.any_some] at hj2
                cases hx : rightNow s.started x a.place with
                | none => simp [hx] at hj2
                | some xr =>
                  simp only [hx, Option.any_some, beq_iff_eq] at hj2
                  exact ⟨x, rfl, Or.inr ⟨xr, hx, p, d, by
                    first | exact hj2 | (rw [hj2]; exact hcov) | (rw [hj2, hcov])⟩⟩
          · simp at hi'

/-- No live ownership is among what an act uses up: an ownership does not hang
(its shape), no narrowing names it, so its right covers its whole part. -/
theorem own_not_usedBy {s : State} {a : Act} {o : Item}
    (hd : distinct (s.started.map (·.id)) = true)
    (hsh : ∀ it ∈ s.started, it.shaped = true)
    (hn : ∀ n ∈ s.started, n.kind = .narrowing → ∃ g ∈ s.started, n.src = some g.id ∧
      (g.kind = .given ∨ g.kind = .lent ∨ g.kind = .release))
    (ho : o ∈ s.started) (hk : o.kind = .ownership) : o.id ∉ usedBy s a := by
  intro h
  obtain ⟨x, hx, hc⟩ := mem_usedBy h
  rw [find_of_mem hd ho] at hx
  cases hx
  rcases hc with hv | ⟨xr, hr, p, d, hcov⟩
  · rw [hk] at hv; cases hv
  · have hhang : o.hangs = false := by
      have h1 := hsh o ho
      have hl : (Table.v3.entry .ownership).lasts = .once := rfl
      unfold Item.shaped at h1
      rw [hk, hl] at h1
      simp only [Bool.and_eq_true, Bool.not_eq_true'] at h1
      exact h1.1
    have hanc : ancestors s.started true (s.started.length + 1) o.id = [] := by
      simp [ancestors, find_of_mem hd ho, hhang]
    have hnar : s.started.filter (fun n => n.kind == .narrowing && n.src == some o.id) = [] := by
      rw [List.filter_eq_nil_iff]
      intro n hn' hp
      simp only [Bool.and_eq_true, beq_iff_eq] at hp
      obtain ⟨g, hg, hgs, hgk⟩ := hn n hn' hp.1
      rw [hp.2] at hgs
      have hgo : g = o :=
        distinct_inj (fun it : Item => it.id) s.started hd g hg o ho (Option.some.inj hgs).symm
      subst hgo
      rw [hk] at hgk
      rcases hgk with h | h | h <;> cases h
    unfold rightNow narrowedTo at hr
    simp only [hanc, hnar, List.foldl_nil] at hr
    cases hpl : a.place <;> simp [hpl, rightOn, hk] at hr <;> (subst hr; simp at hcov)

/-! ## What the contract lacked: ownerships, owner states, narrowings -/

/-- An ownership is started only by an act that starts an owner state. -/
theorem starter_ownership {A : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)}
    {ln : LineOf} (hk : st.kind = .ownership)
    (h : starterOk Table.v5 A started sent ended now si st outside roots ln = true) :
    (startsState A).isSome = true := by
  have hc : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .ownerAct := by
    rw [hk]; rfl
  simp only [starterOk, hc] at h
  cases hs : startsState A with
  | none => simp [hs] at h
  | some os => rfl

/-- An ownership is ended only by an act that starts an owner state. -/
theorem ender_ownership {A : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {e : Id} {it : Item} (hk : it.kind = .ownership)
    (hf : find started e = some it)
    (h : endBacked Table.v5 A started sent ended now e = true) :
    (startsState A).isSome = true := by
  obtain ⟨it', hf', en, hen, hok⟩ := endBacked_iff.mp h
  rw [hf] at hf'
  cases hf'
  have hce : codeEnders Table.v5 it A.sender.who = [.ownerAct] := by
    unfold codeEnders; rw [hk]; rfl
  rw [hce, List.mem_singleton] at hen
  subst hen
  simp only [enderOk] at hok
  cases hs : startsState A with
  | none => simp [hs] at hok
  | some os => rfl

theorem startsState_some {A : Act} (h : (startsState A).isSome = true) :
    ∃ st ∈ A.starts, st.kind = .ownerState := by
  obtain ⟨os, hos⟩ := Option.isSome_iff_exists.mp h
  unfold startsState at hos
  obtain ⟨st, hst, hf⟩ := List.exists_of_findSome?_eq_some hos
  refine ⟨st, hst, ?_⟩
  split at hf
  · rename_i hk; simpa using hk
  · cases hf

/-- An owner state an act starts holds an owner state's body, and its seats
account for every live ownership (`seatsAccount`). -/
theorem payloadOk_ownerState {t : Table} {A : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} {ln : LineOf} (hk : st.kind = .ownerState)
    (h : payloadOk t A started ended si st ln = true) :
    ∃ os, st.payload = .body (.owners os) ∧ seatsAccount A started ended os = true := by
  obtain ⟨id, kind, holder, payload, slot, src, hangs, replaces⟩ := st
  simp only at hk
  subst hk
  cases payload with
  | names c u => simp [payloadOk] at h
  | body bd =>
    cases bd
    case owners os =>
      simp only [payloadOk, Bool.and_eq_true] at h
      exact ⟨os, rfl, h.1⟩
    all_goals simp [payloadOk] at h

/-- A narrowing an act starts names a given, lent or release item of the line. -/
theorem payloadOk_narrowing {t : Table} {A : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} {ln : LineOf} (hk : st.kind = .narrowing)
    (h : payloadOk t A started ended si st ln = true) :
    ∃ j g, st.src = some j ∧ find started j = some g ∧
      (g.kind = .given ∨ g.kind = .lent ∨ g.kind = .release) := by
  obtain ⟨id, kind, holder, payload, slot, src, hangs, replaces⟩ := st
  simp only at hk
  subst hk
  cases payload with
  | names c u => simp [payloadOk] at h
  | body bd =>
    cases bd
    case right r =>
      simp only [payloadOk] at h
      cases src with
      | none => simp at h
      | some j =>
        cases hf : find started j with
        | none => simp [hf] at h
        | some g =>
          simp only [Option.bind_some, hf, Option.any_some, Bool.and_eq_true, Bool.or_eq_true,
            beq_iff_eq] at h
          refine ⟨j, g, rfl, hf, ?_⟩
          rcases h.1.1 with (h1 | h1) | h1
          · exact Or.inl h1
          · exact Or.inr (Or.inl h1)
          · exact Or.inr (Or.inr h1)
    all_goals simp [payloadOk] at h

/-! ## The owner state says who owns -/

theorem mem_own {S : List Item} {E : List Id} {it : Item} :
    it ∈ S.filter (fun it => it.kind == .ownership && !E.contains it.id) ↔
      it ∈ S ∧ it.kind = .ownership ∧ it.id ∉ E := by
  simp only [List.mem_filter, Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true',
    contains_false_iff]

theorem ownersAsSaid_some {s : State} {x : Id} {os : OwnerState}
    (hos : ownerState s.started = some (x, os)) :
    s.ownersAsSaid = true ↔
      (∀ it ∈ s.started, it.kind = .ownership → it.id ∉ s.ended →
          ∃ y ∈ os.seats, y.id = it.id ∧ it.holder = .person y.person) ∧
      (∀ y ∈ os.seats, ∃ it ∈ s.started, (it.kind = .ownership ∧ it.id ∉ s.ended) ∧
          it.id = y.id ∧ it.holder = .person y.person) := by
  unfold State.ownersAsSaid
  simp only [hos, Bool.and_eq_true, List.all_eq_true, List.any_eq_true, mem_own, beq_iff_eq]
  constructor
  · rintro ⟨h1, h2⟩
    refine ⟨fun it hit hk he => h1 it ⟨hit, hk, he⟩, fun y hy => ?_⟩
    obtain ⟨it, ⟨hit, hk, he⟩, hid, hh⟩ := h2 y hy
    exact ⟨it, hit, ⟨hk, he⟩, hid, hh⟩
  · rintro ⟨h1, h2⟩
    refine ⟨fun it ⟨hit, hk, he⟩ => h1 it hit hk he, fun y hy => ?_⟩
    obtain ⟨it, hit, ⟨hk, he⟩, hid, hh⟩ := h2 y hy
    exact ⟨it, ⟨hit, hk, he⟩, hid, hh⟩

theorem ownersAsSaid_congr {s s' : State} (h1 : ownerState s'.started = ownerState s.started)
    (h2 : s'.started.filter (fun it => it.kind == .ownership && !s'.ended.contains it.id) =
      s.started.filter (fun it => it.kind == .ownership && !s.ended.contains it.id)) :
    s'.ownersAsSaid = s.ownersAsSaid := by
  unfold State.ownersAsSaid
  simp only [h1, h2]

/-- The invariant: shapes, ids that differ, ends of started ids, narrowings
that name a permission, and the owner state that says who owns. -/
abbrev Inv (s : State) : Prop :=
  (∀ it ∈ s.started, it.shaped = true) ∧
  distinct (s.started.map (·.id)) = true ∧
  (∀ e ∈ s.ended, e ∈ s.started.map (·.id)) ∧
  (∀ n ∈ s.started, n.kind = .narrowing → ∃ g ∈ s.started, n.src = some g.id ∧
      (g.kind = .given ∨ g.kind = .lent ∨ g.kind = .release)) ∧
  s.ownersAsSaid = true

theorem inv_empty (ln : LineOf) : Inv { line := ln } := by
  refine ⟨?_, rfl, ?_, ?_, rfl⟩
  · intro it h; simp at h
  · intro e h; simp at h
  · intro n h; simp at h

/-- What a taken act keeps, from what the judge has checked of it. -/
theorem inv_take {s : State} {A : Act} {now : Stamp} {root : Party}
    (hsh : ∀ it ∈ s.started, it.shaped = true) (hd : distinct (s.started.map (·.id)) = true)
    (hend : ∀ e ∈ s.ended, e ∈ s.started.map (·.id))
    (hnar : ∀ n ∈ s.started, n.kind = .narrowing → ∃ g ∈ s.started, n.src = some g.id ∧
      (g.kind = .given ∨ g.kind = .lent ∨ g.kind = .release))
    (hown : s.ownersAsSaid = true)
    (hnew : ∀ st ∈ A.starts, (s.started.map (·.id)).contains st.id = false)
    (hdA : distinct (A.starts.map (·.id)) = true)
    (hlive : ∀ e ∈ A.ends, (s.started.map (·.id)).contains e = true ∧ s.ended.contains e = false)
    (hOS : ∀ st ∈ A.starts, st.kind = .ownerState →
      ∃ os, st.payload = .body (.owners os) ∧ seatsAccount A s.started s.ended os = true)
    (hN : ∀ st ∈ A.starts, st.kind = .narrowing → ∃ g ∈ s.started, st.src = some g.id ∧
      (g.kind = .given ∨ g.kind = .lent ∨ g.kind = .release))
    (hSt : ∀ st ∈ A.starts, st.kind = .ownership → (startsState A).isSome = true)
    (hEn : ∀ e ∈ A.ends, ∀ it, find s.started e = some it → it.kind = .ownership →
      (startsState A).isSome = true) :
    distinct ((s.take A now root).started.map (·.id)) = true ∧
    (∀ e ∈ (s.take A now root).ended, e ∈ (s.take A now root).started.map (·.id)) ∧
    (∀ n ∈ (s.take A now root).started, n.kind = .narrowing →
      ∃ g ∈ (s.take A now root).started, n.src = some g.id ∧
        (g.kind = .given ∨ g.kind = .lent ∨ g.kind = .release)) ∧
    (s.take A now root).ownersAsSaid = true := by
  obtain ⟨N, hT, hN1, hN2⟩ : ∃ N : List Item, (s.take A now root).started = s.started ++ N ∧
      (∀ it ∈ N, ∃ st ∈ A.starts, it.toStartOf = st) ∧
      (∀ st ∈ A.starts, ∃ it ∈ N, it.toStartOf = st) :=
    ⟨_, take_started s A now root, fun it hit => by
      obtain ⟨st, hst, rfl⟩ := List.mem_map.mp hit; exact ⟨st, hst, rfl⟩,
     fun st hst => ⟨_, List.mem_map.mpr ⟨st, hst, rfl⟩, rfl⟩⟩
  have hids : (s.take A now root).started.map (·.id) =
      s.started.map (·.id) ++ A.starts.map (·.id) := by
    rw [take_started, List.map_append, List.map_map]; rfl
  have hold : ∀ x ∈ s.started, x ∈ (s.take A now root).started := fun x hx => by
    rw [hT]; exact List.mem_append_left _ hx
  have hnewMem : ∀ st ∈ A.starts, st.id ∉ s.started.map (·.id) := by
    intro st hst h
    have h2 := List.contains_iff_mem.mpr h
    rw [hnew st hst] at h2; cases h2
  have hUsed : ∀ i ∈ usedBy s A, i ∈ s.started.map (·.id) := by
    intro i hi
    obtain ⟨x, hx, -⟩ := mem_usedBy hi
    obtain ⟨hxm, hxid⟩ := find_some hx
    exact List.mem_map.mpr ⟨x, hxm, hxid⟩
  have hEnded : ∀ e ∈ (s.take A now root).ended, e ∈ s.started.map (·.id) := by
    intro e he
    rw [take_ended, List.mem_append, List.mem_append] at he
    rcases he with (he | he) | he
    · exact hend e he
    · exact List.contains_iff_mem.mp (hlive e he).1
    · exact hUsed e he
  have hStartFree : ∀ st ∈ A.starts, st.id ∉ (s.take A now root).ended := fun st hst h =>
    hnewMem st hst (hEnded _ h)
  have hEnd' : ∀ x ∈ s.started, x.kind = .ownership → x.id ∉ s.ended → x.id ∉ A.ends →
      x.id ∉ (s.take A now root).ended := by
    intro x hx hk he1 he2 h
    rw [take_ended, List.mem_append, List.mem_append] at h
    rcases h with (h | h) | h
    · exact he1 h
    · exact he2 h
    · exact own_not_usedBy hd hsh hnar hx hk h
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [hids]
    exact distinct_append _ _ hd hdA (fun x hx => by
      obtain ⟨st, hst, rfl⟩ := List.mem_map.mp hx
      exact hnew st hst)
  · intro e he
    rw [hids]; exact List.mem_append_left _ (hEnded e he)
  · intro n hn hk
    rcases mem_take_started hn with hn | ⟨st, hst, hts, -, -, -⟩
    · obtain ⟨g, hg, h1, h2⟩ := hnar n hn hk
      exact ⟨g, hold g hg, h1, h2⟩
    · subst hts
      obtain ⟨g, hg, h1, h2⟩ := hN _ hst hk
      exact ⟨g, hold g hg, h1, h2⟩
  · by_cases hB : ∃ st ∈ A.starts, st.kind = .ownerState
    · -- the act starts an owner state: the last it starts is the owner state after it
      obtain ⟨st0, hst0, hk0⟩ := hB
      obtain ⟨it0, hit0, hits0⟩ := hN2 st0 hst0
      have hne : N.filter (fun it => it.kind == .ownerState) ≠ [] := by
        intro h
        apply List.filter_eq_nil_iff.mp h it0 hit0
        subst hits0
        simp [hk0]
      rcases List.eq_nil_or_concat (N.filter (fun it => it.kind == .ownerState)) with
        h0 | ⟨L', y, hL⟩
      · exact absurd h0 hne
      have hyF : y ∈ N.filter (fun it => it.kind == .ownerState) := by
        rw [hL, List.concat_eq_append]; exact List.mem_append_right _ (List.mem_singleton_self _)
      rw [List.mem_filter] at hyF
      obtain ⟨hyN, hyk⟩ := hyF
      obtain ⟨st, hst, hyst⟩ := hN1 y hyN
      have hstk : st.kind = .ownerState := by subst hyst; simpa using hyk
      obtain ⟨os, hpay, hsa⟩ := hOS st hst hstk
      have hOSnew : ownerState (s.take A now root).started = some (y.id, os) := by
        unfold ownerState
        rw [hT, List.filter_append, hL, List.concat_eq_append, ← List.append_assoc,
          List.getLast?_concat]
        subst hyst
        simp only [hpay]
      rw [ownersAsSaid_some hOSnew]
      unfold seatsAccount at hsa
      simp only [Bool.and_eq_true, List.all_eq_true, List.any_eq_true, Bool.or_eq_true, mem_own,
        beq_iff_eq, Bool.not_eq_true', bne_iff_ne] at hsa
      obtain ⟨⟨⟨S1, S2⟩, S3⟩, -⟩ := hsa
      constructor
      · intro it hit hk he
        rcases mem_take_started hit with hit | ⟨st', hst', hts, -, -, -⟩
        · -- an ownership of before, live after: live before, and not ended by the act
          have he1 : it.id ∉ s.ended := fun h => he (by
            rw [take_ended]; exact List.mem_append_left _ (List.mem_append_left _ h))
          have he2 : it.id ∉ A.ends := fun h => he (by
            rw [take_ended]; exact List.mem_append_left _ (List.mem_append_right _ h))
          rcases S2 it ⟨hit, hk, he1⟩ with ⟨y', hy', hyid⟩ | h
          · refine ⟨y', hy', hyid, ?_⟩
            rcases S1 y' hy' with ⟨⟨it2, ⟨hit2, -, -⟩, hid2, hh2⟩, -⟩ | ⟨st2, hst2, ⟨-, hid2⟩, -⟩
            · have h22 : it2 = it :=
                distinct_inj (fun x : Item => x.id) s.started hd it2 hit2 it hit (hid2.trans hyid)
              rw [← h22]; exact hh2
            · exact absurd (show st2.id ∈ s.started.map (·.id) by
                rw [hid2, hyid]; exact List.mem_map.mpr ⟨it, hit, rfl⟩) (hnewMem st2 hst2)
          · exact absurd (List.contains_iff_mem.mp h) he2
        · -- an ownership the act starts: its seat is the one the act names
          subst hts
          rcases S3 _ hst' with h | ⟨y', hy', hyid⟩
          · exact absurd hk h
          · refine ⟨y', hy', hyid, ?_⟩
            rcases S1 y' hy' with ⟨⟨it2, ⟨hit2, -, -⟩, hid2, -⟩, -⟩ | ⟨st2, hst2, ⟨-, hid2⟩, hh2⟩
            · exact absurd (show it.toStartOf.id ∈ s.started.map (·.id) by
                rw [← hyid, ← hid2]; exact List.mem_map.mpr ⟨it2, hit2, rfl⟩) (hnewMem _ hst')
            · have h22 : st2 = it.toStartOf :=
                distinct_inj (fun x : Start => x.id) A.starts hdA st2 hst2 _ hst' (hid2.trans hyid)
              rw [h22] at hh2; exact hh2
      · intro y' hy'
        rcases S1 y' hy' with ⟨⟨it, ⟨hit, hk, he1⟩, hid, hh⟩, hne'⟩ | ⟨st2, hst2, ⟨hk, hid⟩, hh⟩
        · refine ⟨it, hold it hit, ⟨hk, hEnd' it hit hk he1 ?_⟩, hid, hh⟩
          intro h
          rw [hid] at h
          have h3 := List.contains_iff_mem.mpr h
          rw [hne'] at h3; cases h3
        · obtain ⟨it, hit, hits⟩ := hN2 st2 hst2
          subst hits
          refine ⟨it, ?_, ⟨hk, hStartFree _ hst2⟩, hid, hh⟩
          rw [hT]; exact List.mem_append_right _ hit
    · -- the act starts no owner state: it starts and ends no ownership, uses up none
      have hNo : ∀ it ∈ N, it.kind ≠ .ownerState := by
        intro it hit hk
        obtain ⟨st, hst, hts⟩ := hN1 it hit
        subst hts
        exact hB ⟨_, hst, hk⟩
      have hNoOwn : ∀ it ∈ N, it.kind ≠ .ownership := by
        intro it hit hk
        obtain ⟨st, hst, hts⟩ := hN1 it hit
        subst hts
        obtain ⟨st', hst', hk'⟩ := startsState_some (hSt _ hst hk)
        exact hB ⟨st', hst', hk'⟩
      have hOSsame : ownerState (s.take A now root).started = ownerState s.started := by
        unfold ownerState
        rw [hT, List.filter_append,
          List.filter_eq_nil_iff.mpr (fun it hit h => hNo it hit (by simpa using h)),
          List.append_nil]
      have hOwnSame :
          (s.take A now root).started.filter
              (fun it => it.kind == .ownership && !(s.take A now root).ended.contains it.id) =
            s.started.filter (fun it => it.kind == .ownership && !s.ended.contains it.id) := by
        rw [hT, List.filter_append,
          List.filter_eq_nil_iff.mpr (fun it hit h => hNoOwn it hit (by
            simp only [Bool.and_eq_true, beq_iff_eq] at h; exact h.1)),
          List.append_nil]
        apply List.filter_congr
        intro x hx
        by_cases hk : x.kind = .ownership
        · by_cases he : x.id ∈ s.ended
          · have h4 : x.id ∈ (s.take A now root).ended := by
              rw [take_ended]; exact List.mem_append_left _ (List.mem_append_left _ he)
            rw [List.contains_iff_mem.mpr h4, List.contains_iff_mem.mpr he]
          · have he2 : x.id ∉ A.ends := fun h => by
              obtain ⟨st', hst', hk'⟩ := startsState_some (hEn _ h x (find_of_mem hd hx) hk)
              exact hB ⟨st', hst', hk'⟩
            rw [contains_false_iff.mpr (hEnd' x hx hk he he2), contains_false_iff.mpr he]
        · simp [beq_false_of_ne hk]
      rw [ownersAsSaid_congr hOSsame hOwnSame]
      exact hown

/-- Every step of a line keeps `Inv`. -/
theorem inv_step (b : BaseRecord) (l : Line) (a : Act) (h : Inv l.state) :
    Inv (l.step Table.v5 b a).state := by
  obtain ⟨hsh, hd, hend, hnar, hown⟩ := h
  have hsh' := shaped_step (t := Table.v5) (fun _ => rfl) b l a hsh
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact ⟨hsh, hd, hend, hnar, hown⟩
  · have hL := judge_taken_live hj
    have hB := judge_taken_backed hj
    refine ⟨hsh', ?_⟩
    rw [he]
    exact inv_take hsh hd hend hnar hown (liveWith_starts_new hL) (liveWith_distinct hL)
      (liveWith_ends_live hL)
      (fun st hst hk => payloadOk_ownerState hk (startBacked_payloadOk (Backed_starts hB st hst)))
      (fun st hst hk => by
        obtain ⟨j, g, hj', hg, hgk⟩ :=
          payloadOk_narrowing hk (startBacked_payloadOk (Backed_starts hB st hst))
        obtain ⟨hgm, hgid⟩ := find_some hg
        exact ⟨g, hgm, by rw [hj', hgid], hgk⟩)
      (fun st hst hk => starter_ownership hk (startBacked_starterOk (Backed_starts hB st hst)))
      (fun e he' it hf hk => ender_ownership hk hf (Backed_ends hB e he'))

theorem inv_reached : ∀ s, Reached Table.v5 s → Inv s :=
  reached_of_step (inv_empty .base) (fun n => inv_empty (.lane n)) inv_step

/-- **Row 6, law 17.** In every reached state the seats of the owner state are
exactly the live ownerships, each held by the seat's person. Contract: yes. -/
theorem theOwnerStateSaysWhoOwns_holds : theOwnerStateSaysWhoOwns :=
  fun s hs => (inv_reached s hs).2.2.2.2

/-! ## Row 3, the first half of `anOwnerActIsJudgedByTheStateItLeaves`

Run 4's `D_Owners3.anOwnerActIsJudgedByTheStateItLeaves_taken`, brought to
edition 4 with its helpers (`Ed3/D_Owners_Part1_Proofs.lean`): a taken act
leaves only owner states that meet laws 17 and 18. Contract: yes
(`judge_taken_refusal`, `refuser_none_iff`, `codeObjects`). The second half (a
full positive verdict) is not closed: see `R5/sections/stuck.md`. -/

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

/-- Every owner state a taken act starts is lawful (laws 17 and 18's weights). -/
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

theorem lawfulState_v5_meets {os : OwnerState} (h : lawfulState Table.v5.code os = true) :
    os.meetsLaws17And18 = true := by
  have hp : Table.v5.code.perPerson = true := rfl
  simpa [lawfulState, OwnerState.meetsLaws17And18, hp] using h

theorem anOwnerActIsJudgedByTheStateItLeaves_taken :
    ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
      judge Table.v5 b l.state a = .taken →
      ∀ os' ∈ statesOf a, os'.meetsLaws17And18 = true := by
  intro b l a _ hj os' hos'
  exact lawfulState_v5_meets
    (taken_lawful (t := Table.v5) rfl hj os' (by rw [statesOf_idsOf]; exact hos'))

end Machine.Proofs.Ed4.Stuck
