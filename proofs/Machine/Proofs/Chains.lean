import Machine.Proofs.Basic

/-!
# Chains of lends, and what the table asks of a start

Lemmas only. Three facts about a chain that is live: it never comes back to
where it began, it is never longer than the list of items, and so a longer
walk over more items finds nothing live that was not. Then what the two tables
(`Table.machine`, `Table.page`) ask of a given and of a lent right.
-/

namespace Machine.Proofs
open Machine

/-! ## A live chain is finite and has no circle -/

theorem chainLive_succ {started : List Item} {ended : List Id} {f : Nat} {i : Id} :
    chainLive started ended (f + 1) i = true ↔
      ∃ it, find started i = some it ∧ i ∉ ended ∧
        (it.hangs = false ∨ ∃ j, it.src = some j ∧ chainLive started ended f j = true) := by
  rw [chainLive]
  cases hf : find started i with
  | none => simp
  | some it =>
    cases hh : it.hangs <;> cases hs : it.src <;> simp [hh, hs]

theorem ancestors_succ {started : List Item} {f : Nat} {i : Id} {it : Item}
    (hf : find started i = some it) :
    ancestors started true (f + 1) i =
      if it.hangs = true then
        (match it.src with
         | some j => j :: ancestors started true f j
         | none => [])
      else [] := by
  rw [ancestors]
  cases hh : it.hangs <;> cases hs : it.src <;> simp [hf, hh, hs]

/-- Over a live chain, a longer walk finds the same ids. -/
theorem ancestors_fuel_succ {started : List Item} {ended : List Id} :
    ∀ {f : Nat} {i : Id}, chainLive started ended f i = true →
      ancestors started true (f + 1) i = ancestors started true f i
  | 0, _, h => by simp [chainLive] at h
  | f + 1, i, h => by
    obtain ⟨it, hf, -, h'⟩ := chainLive_succ.1 h
    rw [ancestors_succ hf, ancestors_succ hf]
    rcases h' with hh | ⟨j, hs, hj⟩
    · simp [hh]
    · simp only [hs, ancestors_fuel_succ hj]

theorem ancestors_fuel {started : List Item} {ended : List Id} {f : Nat} {i : Id}
    (h : chainLive started ended f i = true) {f' : Nat} (hle : f ≤ f') :
    ancestors started true f' i = ancestors started true f i := by
  induction hle with
  | refl => rfl
  | step hle ih => rw [ancestors_fuel_succ (chainLive_fuel h hle), ih]

/-- The walk is the same from any two depths at which the chain is live. -/
theorem ancestors_stable {started : List Item} {ended : List Id} {f f' : Nat} {i : Id}
    (h : chainLive started ended f i = true) (h' : chainLive started ended f' i = true) :
    ancestors started true f i = ancestors started true f' i := by
  rcases Nat.le_total f f' with hle | hle
  · exact (ancestors_fuel h hle).symm
  · exact ancestors_fuel h' hle

/-- What lies above an id in a live chain is live, and the walk goes on from
it. -/
theorem ancestors_split {started : List Item} {ended : List Id} {j : Id} :
    ∀ {f : Nat} {i : Id}, chainLive started ended f i = true →
      j ∈ ancestors started true f i →
      ∃ pre f', chainLive started ended f' j = true ∧
        ancestors started true f i = pre ++ j :: ancestors started true f' j
  | 0, _, h, _ => by simp [chainLive] at h
  | f + 1, i, h, hj => by
    obtain ⟨it, hf, -, h'⟩ := chainLive_succ.1 h
    rw [ancestors_succ hf] at hj ⊢
    rcases h' with hh | ⟨k, hs, hk⟩
    · simp [hh] at hj
    · cases hh : it.hangs with
      | false => simp [hh] at hj
      | true =>
        simp only [hh, hs, ite_true] at hj ⊢
        rcases List.mem_cons.1 hj with rfl | hj
        · exact ⟨[], f, hk, rfl⟩
        · obtain ⟨pre, f', h1, h2⟩ := ancestors_split hk hj
          exact ⟨k :: pre, f', h1, by rw [h2]; rfl⟩

/-- A live chain never comes back to where it began. -/
theorem not_above_itself {started : List Item} {ended : List Id} {f : Nat} {i : Id}
    (h : chainLive started ended f i = true) : i ∉ ancestors started true f i := by
  intro hi
  obtain ⟨pre, f', h1, h2⟩ := ancestors_split h hi
  rw [ancestors_stable h1 h] at h2
  have := congrArg List.length h2
  simp only [List.length_append, List.length_cons] at this
  omega

theorem chain_nodup {started : List Item} {ended : List Id} :
    ∀ {f : Nat} {i : Id}, chainLive started ended f i = true →
      (i :: ancestors started true f i).Nodup ∧
        ∀ j ∈ i :: ancestors started true f i, j ∈ started.map (·.id)
  | 0, _, h => by simp [chainLive] at h
  | f + 1, i, h => by
    have hno := not_above_itself h
    obtain ⟨it, hf, -, h'⟩ := chainLive_succ.1 h
    have hi : i ∈ started.map (·.id) := find_isSome_iff.1 (by rw [hf]; rfl)
    rw [ancestors_succ hf] at hno ⊢
    cases hh : it.hangs with
    | false => simpa [hh] using hi
    | true =>
      rcases h' with hh' | ⟨j, hs, hj⟩
      · rw [hh] at hh'; cases hh'
      · simp only [hh, hs, ite_true] at hno ⊢
        obtain ⟨h1, h2⟩ := chain_nodup hj
        refine ⟨List.nodup_cons.2 ⟨hno, h1⟩, ?_⟩
        intro k hk
        rcases List.mem_cons.1 hk with rfl | hk
        · exact hi
        · exact h2 k hk

theorem chainLive_length {started : List Item} {ended : List Id} :
    ∀ {f : Nat} {i : Id}, chainLive started ended f i = true →
      chainLive started ended ((ancestors started true f i).length + 1) i = true
  | 0, _, h => by simp [chainLive] at h
  | f + 1, i, h => by
    obtain ⟨it, hf, hn, h'⟩ := chainLive_succ.1 h
    rw [ancestors_succ hf]
    refine chainLive_succ.2 ⟨it, hf, hn, ?_⟩
    cases hh : it.hangs with
    | false => exact .inl rfl
    | true =>
      rcases h' with hh' | ⟨j, hs, hj⟩
      · rw [hh] at hh'; cases hh'
      · refine .inr ⟨j, hs, ?_⟩
        simpa [hs] using chainLive_length hj

/-- A chain that is live at any depth is live at the depth `stands` walks. -/
theorem chainLive_bounded {started : List Item} {ended : List Id} {f : Nat} {i : Id}
    (h : chainLive started ended f i = true) :
    chainLive started ended (started.length + 1) i = true := by
  obtain ⟨h1, h2⟩ := chain_nodup h
  have := h1.length_le_of_subset (l₂ := started.map (·.id)) (fun j hj => h2 j hj)
  rw [List.length_cons, List.length_map] at this
  exact chainLive_fuel (chainLive_length h) (by omega)

theorem ancestors_append {started more : List Item} {ended : List Id} :
    ∀ {f : Nat} {i : Id}, chainLive started ended f i = true →
      ancestors (started ++ more) true f i = ancestors started true f i
  | 0, _, h => by simp [chainLive] at h
  | f + 1, i, h => by
    obtain ⟨it, hf, -, h'⟩ := chainLive_succ.1 h
    rw [ancestors_succ hf, ancestors_succ (find_append hf)]
    rcases h' with hh | ⟨j, hs, hj⟩
    · simp [hh]
    · simp only [hs, ancestors_append hj]

/-- Where every item that hangs names a started id, new items revive nothing. -/
theorem chainLive_of_append {started more : List Item} {ended : List Id}
    (hsrc : ∀ it ∈ started, it.hangs = true → ∃ j, it.src = some j ∧ (find started j).isSome) :
    ∀ {f : Nat} {i : Id}, (find started i).isSome = true →
      chainLive (started ++ more) ended f i = true → chainLive started ended f i = true
  | 0, _, _, h => by simp [chainLive] at h
  | f + 1, i, hi, h => by
    obtain ⟨it, hf⟩ := Option.isSome_iff_exists.1 hi
    obtain ⟨it', hf', hn, h'⟩ := chainLive_succ.1 h
    rw [find_append hf] at hf'
    cases hf'
    refine chainLive_succ.2 ⟨it, hf, hn, ?_⟩
    rcases h' with hh | ⟨j, hs, hj⟩
    · exact .inl hh
    · cases hh : it.hangs with
      | false => exact .inl rfl
      | true =>
        obtain ⟨k, hk, hk'⟩ := hsrc it (find_mem hf) hh
        rw [hs] at hk
        cases hk
        exact .inr ⟨j, hs, chainLive_of_append hsrc hk' hj⟩

/-- Every id it hangs on is an id it came from. -/
theorem ancestors_hang_sub {started : List Item} {j : Id} :
    ∀ {f : Nat} {i : Id}, j ∈ ancestors started true f i → j ∈ ancestors started false f i
  | 0, _, h => by simp [ancestors] at h
  | f + 1, i, h => by
    rw [ancestors] at h ⊢
    cases hf : find started i with
    | none => simp [hf] at h
    | some it =>
      cases hh : it.hangs with
      | false => simp [hf, hh] at h
      | true =>
        cases hs : it.src with
        | none => simp [hf, hs] at h
        | some k =>
          simp only [hf, hh, hs, Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false,
            List.mem_cons] at h ⊢
          exact h.imp id ancestors_hang_sub

/-! ## A sound state -/

theorem sound_parts {s : State} (h : s.sound = true) :
    (s.started.map (·.id)).Nodup ∧
    (∀ e ∈ s.ended, e ∈ s.started.map (·.id)) ∧
    (∀ it ∈ s.started, it.hangs = true → ∃ j, it.src = some j ∧ (find s.started j).isSome) ∧
    (∀ it ∈ s.started, it.slot = none ∨
      (it.hangs = false ∧ it.kind ≠ .given ∧ it.kind ≠ .lent)) ∧
    hangsOnEarlier s.started [] = true := by
  simp only [State.sound, Bool.and_eq_true, distinct_iff, List.all_eq_true,
    List.contains_iff_mem] at h
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
  refine ⟨h1, h2, ?_, ?_, h4⟩
  · intro it hit hh
    have := (h3 it hit).1
    cases hs : it.src with
    | none => simp [hh, hs] at this
    | some j => exact ⟨j, rfl, by simpa [hh, hs] using this⟩
  · intro it hit
    have := (h3 it hit).2
    cases hs : it.slot with
    | none => exact .inl rfl
    | some _ => simpa [hs, not_or, and_assoc] using this

theorem sound_of_parts {s : State}
    (h1 : (s.started.map (·.id)).Nodup)
    (h2 : ∀ e ∈ s.ended, e ∈ s.started.map (·.id))
    (h3 : ∀ it ∈ s.started, it.hangs = true → ∃ j, it.src = some j ∧ (find s.started j).isSome)
    (h4 : ∀ it ∈ s.started, it.slot = none ∨
      (it.hangs = false ∧ it.kind ≠ .given ∧ it.kind ≠ .lent))
    (h5 : hangsOnEarlier s.started [] = true) : s.sound = true := by
  simp only [State.sound, Bool.and_eq_true, distinct_iff, List.all_eq_true,
    List.contains_iff_mem]
  refine ⟨⟨⟨h1, h2⟩, fun it hit => ⟨?_, ?_⟩⟩, h5⟩
  · cases hh : it.hangs with
    | false => rfl
    | true =>
      obtain ⟨j, hs, hj⟩ := h3 it hit hh
      simpa [hs] using hj
  · rcases h4 it hit with hs | ⟨a, b, c⟩
    · simp [hs]
    · simp [a, b, c]

/-! ## What the two tables ask of a right -/

/-- The two tables the statements are claimed for. -/
abbrev Two := [Table.v3, Table.page]

theorem entry_given {t : Table} (ht : t ∈ Two) :
    (t.entry .given).startedBy = .give ∧ (t.entry .given).lasts = .once := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl <;> exact ⟨rfl, rfl⟩

theorem entry_lent {t : Table} (ht : t ∈ Two) :
    (t.entry .lent).startedBy = .lend ∧ (t.entry .lent).lasts = .whileSource := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl <;> exact ⟨rfl, rfl⟩

/-- A release (law 45) is lent on `Table.v3`, and not on the page before the
third pass, which has no row for it. -/
theorem entry_release {t : Table} (ht : t ∈ Two) :
    ((t.entry .release).startedBy = .lend ∧ (t.entry .release).lasts = .whileSource) ∨
      (t.entry .release).startedBy = .nobody := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl
  · exact .inl ⟨rfl, rfl⟩
  · exact .inr rfl

/-- The source of a right that is started: a right the act stands on, held by
its sender, that covers what is started. -/
structure Sourced (a : Act) (started : List Item) (st : Start) (it : Item) (r q : Right) :
    Prop where
  src : st.src = some it.id
  found : find started it.id = some it
  stood : it.id ∈ a.standsOn
  holder : it.heldBy a.sender.who = true
  payload : st.payload = .body (.right r)
  covers : rightNow started it a.place = some q
  within : r.within q = true

theorem startBacked_parts {t : Table} {a : Act} {started : List Item} {ended : List Id} {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf}
    {now : Stamp} {si : SignIns} {st : Start}
    (h : startBacked t a started sent ended now si st outside roots ln = true) :
    (match (t.entry st.kind).lasts with
     | .whileSource => st.hangs && st.src.isSome && st.slot.isNone
     | .untilReplaced => !st.hangs && st.slot.isSome
     | _ => !st.hangs && st.slot.isNone) = true ∧
    payloadOk t a started ended si st ln = true := by
  simp only [startBacked, Bool.and_eq_true] at h
  exact ⟨h.1.1.1.1.2, h.1.2⟩

theorem nobody_start {t : Table} {a : Act} {started : List Item} {ended : List Id} {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf}
    {now : Stamp} {si : SignIns} {st : Start} (e : (t.entry st.kind).startedBy = .nobody)
    (hc : codeStarter t st.kind .nobody = .nobody)
    (h : startBacked t a started sent ended now si st outside roots ln = true) : False := by
  simp [startBacked, e, hc] at h

theorem give_start {t : Table} {a : Act} {started : List Item} {ended : List Id} {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf} {now : Stamp}
    {si : SignIns} {st : Start} (e1 : (t.entry st.kind).startedBy = .give)
    (e2 : (t.entry st.kind).lasts = .once)
    (hc : codeStarter t st.kind .give = .give)
    (h : startBacked t a started sent ended now si st outside roots ln = true) :
    st.hangs = false ∧ st.slot = none ∧
      (∃ it r q, Sourced a started st it r q ∧ (it.hangs = false ∨ it.kind = .ownership)) ∧
      (t.noSelfGive = true → a.sender.who ≠ .everyone → st.holder ≠ a.sender.who) := by
  simp only [startBacked, e1, e2, hc, Bool.and_eq_true] at h
  obtain ⟨⟨⟨⟨⟨-, h2⟩, -⟩, -⟩, -⟩, h5⟩ := h
  refine ⟨by simpa using h2.1, by simpa using h2.2, ?_⟩
  split at h5
  · rename_i p r it q _ hp hsi hq
    cases hs : st.src with
    | none => simp [hs] at hsi
    | some i =>
      simp only [hs, Option.bind_some] at hsi
      obtain ⟨h1, h2, h3, h4⟩ := srcItem_spec hsi
      subst h1
      simp only [hs, Option.bind_some, hsi] at hq
      simp only [Bool.and_eq_true, Bool.not_eq_true'] at h5
      obtain ⟨⟨⟨⟨g1, -⟩, g3⟩, -⟩, g5⟩ := h5
      refine ⟨⟨it, r, q, ⟨hs, h2, h3, h4, hp, hq, g3⟩, .inl g1⟩, fun hn _ he => ?_⟩
      simp [hn, he] at g5
  · rename_i r it q hho hp hsi hq
    cases hs : st.src with
    | none => simp [hs] at hsi
    | some i =>
      simp only [hs, Option.bind_some] at hsi
      obtain ⟨h1, h2, h3, h4⟩ := srcItem_spec hsi
      subst h1
      simp only [hs, Option.bind_some, hsi] at hq
      simp only [Bool.and_eq_true] at h5
      obtain ⟨⟨⟨⟨g1, -⟩, -⟩, g3⟩, -⟩ := h5
      refine ⟨⟨it, r, q, ⟨hs, h2, h3, h4, hp, hq, g3⟩, .inr (by simpa using g1)⟩, fun _ hne he => ?_⟩
      rw [hho] at he
      exact hne he.symm
  · cases h5

theorem lend_start {t : Table} {a : Act} {started : List Item} {ended : List Id} {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf} {now : Stamp}
    {si : SignIns} {st : Start} (e1 : (t.entry st.kind).startedBy = .lend)
    (e2 : (t.entry st.kind).lasts = .whileSource)
    (hc : codeStarter t st.kind .lend = .lend)
    (hnp : ∀ k, st.payload ≠ .body (.piece k)) (hnn : st.payload ≠ .body .none)
    (h : startBacked t a started sent ended now si st outside roots ln = true) :
    st.hangs = true ∧ st.slot = none ∧ ∃ it r q, Sourced a started st it r q := by
  simp only [startBacked, e1, e2, hc, Bool.and_eq_true] at h
  obtain ⟨⟨⟨⟨⟨-, h2⟩, -⟩, -⟩, -⟩, h5⟩ := h
  refine ⟨h2.1.1, by simpa using h2.2, ?_⟩
  split at h5
  · rename_i r it q hp hsi hq
    cases hs : st.src with
    | none => simp [hs] at hsi
    | some i =>
      simp only [hs, Option.bind_some] at hsi
      obtain ⟨h1, h2, h3, h4⟩ := srcItem_spec hsi
      subst h1
      simp only [hs, Option.bind_some, hsi] at hq
      simp only [Bool.and_eq_true] at h5
      exact ⟨it, r, q, ⟨hs, h2, h3, h4, hp, hq, h5.1.1.2⟩⟩
  · rename_i k it _ hp _
    exact absurd hp (hnp _)
  · rename_i it _ hp _
    exact absurd hp hnn
  · cases h5

theorem codeStarter_kind {t : Table} (ht : t ∈ Two) {k : Kind}
    (hk : k = .given ∨ k = .lent ∨ k = .release) (x : Starter) :
    codeStarter t k x = x := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl <;> rcases hk with rfl | rfl | rfl <;> rfl

theorem given_start {t : Table} (ht : t ∈ Two) {a : Act}
    {started : List Item} {ended : List Id} {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf} {now : Stamp} {si : SignIns} {st : Start}
    (hk : st.kind = .given) (h : startBacked t a started sent ended now si st outside roots ln = true) :
    st.hangs = false ∧ st.slot = none ∧
      ∃ it r q, Sourced a started st it r q ∧ (it.hangs = false ∨ it.kind = .ownership) := by
  obtain ⟨e1, e2⟩ := entry_given ht
  rw [← hk] at e1 e2
  obtain ⟨h1, h2, h3, -⟩ := give_start e1 e2 (by rw [codeStarter_kind ht (.inl hk)]) h
  exact ⟨h1, h2, h3⟩

theorem lent_start {t : Table} (ht : t ∈ Two) {a : Act}
    {started : List Item} {ended : List Id} {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf} {now : Stamp} {si : SignIns} {st : Start}
    (hk : st.kind = .lent) (hnp : ∀ k, st.payload ≠ .body (.piece k))
    (hnn : st.payload ≠ .body .none) (h : startBacked t a started sent ended now si st outside roots ln = true) :
    st.hangs = true ∧ st.slot = none ∧ ∃ it r q, Sourced a started st it r q := by
  obtain ⟨e1, e2⟩ := entry_lent ht
  rw [← hk] at e1 e2
  exact lend_start e1 e2 (by rw [codeStarter_kind ht (.inr (.inl hk))]) hnp hnn h

/-- A release that is started is lent from a right, as a lent right is. -/
theorem release_start {t : Table} (ht : t ∈ Two) {a : Act}
    {started : List Item} {ended : List Id} {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf} {now : Stamp} {si : SignIns} {st : Start}
    (hk : st.kind = .release) (hnp : ∀ k, st.payload ≠ .body (.piece k))
    (hnn : st.payload ≠ .body .none) (h : startBacked t a started sent ended now si st outside roots ln = true) :
    st.hangs = true ∧ st.slot = none ∧ ∃ it r q, Sourced a started st it r q := by
  rcases entry_release ht with ⟨e1, e2⟩ | e
  · rw [← hk] at e1 e2
    exact lend_start e1 e2 (by rw [codeStarter_kind ht (.inr (.inr hk))]) hnp hnn h
  · rw [← hk] at e
    exact (nobody_start e (by rw [codeStarter_kind ht (.inr (.inr hk))]) h).elim

/-- What a voice has to hold: it names a content, it is her own, it comes from
an ownership of hers that the act stands on, and it is signed where it has to
be. -/
theorem voice_payload {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} (hk : st.kind = .voice)
    {ln : LineOf} (h : payloadOk t a started ended si st ln = true) :
    ∃ c under, st.payload = .names c under ∧
      (∃ j, st.src = some j ∧ (find started j).isSome = true) ∧
      (voiceSigned t started c ln = false ∨ signed a si = true) := by
  simp only [payloadOk, hk] at h
  cases hp : st.payload with
  | body _ => simp [hp] at h
  | names c under =>
    simp only [hp, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true'] at h
    refine ⟨c, under, rfl, ?_, h.2⟩
    have h1 := h.1.1.2
    cases hs : st.src with
    | none => simp [hs] at h1
    | some j =>
      refine ⟨j, rfl, ?_⟩
      cases hf : find started j with
      | none => simp [hs, hf] at h1
      | some _ => rfl

/-- `Backed`, taken apart. -/
theorem backed_all {t : Table} {a : Act} {started : List Item} {ended : List Id} {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf}
    {now : Stamp} {si : SignIns} (h : Backed a started sent ended now si t outside roots ln = true) :
    placed t a started = true ∧
    ((t.causes = true ∧ a.sender.who.isReaction = true) ∨
      (a.sender.deploy = false ∧ a.sender.verifier ∈ si.ways) ∨ a.sender.deploy = true) ∧
    (mustSign t a started ln = true → signed a si = true) ∧
    (t.causes = true → caused t a started = true) ∧
    (∀ st ∈ a.starts, startBacked t a started sent ended now si st outside roots ln = true) ∧
    (∀ e ∈ a.ends, endBacked t a started sent ended now e = true) := by
  simp only [Backed, Bool.and_eq_true, Bool.or_eq_true] at h
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨h1, -⟩, -⟩, h2⟩, h3⟩, -⟩, h4⟩, -⟩, h6⟩, h7⟩ := h
  refine ⟨h1, ?_, ?_, ?_, ?_, ?_⟩
  · rcases h2 with h2 | h2
    · exact .inl h2
    · cases hd : a.sender.deploy
      · simp only [hd, Bool.false_eq_true, ↓reduceIte, List.contains_iff_mem] at h2
        exact .inr (.inl ⟨rfl, h2⟩)
      · exact .inr (.inr rfl)
  · intro hm
    simpa [hm] using h3
  · intro hc
    simpa [hc] using h4
  · simpa [List.all_eq_true] using h6
  · simpa [List.all_eq_true] using h7

/-- Edition 4 (D6): everyone never sends. -/
theorem backed_not_everyone {t : Table} {a : Act} {started : List Item} {ended : List Id} {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf}
    {now : Stamp} {si : SignIns} (h : Backed a started sent ended now si t outside roots ln = true) :
    a.sender.who ≠ .everyone := by
  simp only [Backed, Bool.and_eq_true, Bool.or_eq_true] at h
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨-, h1⟩, -⟩, -⟩, -⟩, -⟩, -⟩, -⟩, -⟩, -⟩ := h
  simpa using h1

theorem backed_parts {t : Table} {a : Act} {started : List Item} {ended : List Id} {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf}
    {now : Stamp} {si : SignIns} (h : Backed a started sent ended now si t outside roots ln = true) :
    ((t.causes = true ∧ a.sender.who.isReaction = true) ∨
      (a.sender.deploy = false ∧ a.sender.verifier ∈ si.ways) ∨ a.sender.deploy = true) ∧
    (∀ st ∈ a.starts, startBacked t a started sent ended now si st outside roots ln = true) ∧
    (∀ e ∈ a.ends, endBacked t a started sent ended now e = true) := by
  obtain ⟨-, h2, -, -, h5, h6⟩ := backed_all h
  exact ⟨h2, h5, h6⟩

/-! ## Where an act sits -/

theorem backed_placed {t : Table} {a : Act} {started : List Item} {ended : List Id} {sent : List Sent} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf}
    {now : Stamp} {si : SignIns} (h : Backed a started sent ended now si t outside roots ln = true) :
    placed t a started = true :=
  (backed_all h).1

theorem placed_lend_parts {t : Table} {a : Act} {started : List Item} (st : Start) (hst : st ∈ a.starts)
    (h : placed t a started = true) :
      ((st.kind = .lent ∧ ∀ r, st.payload ≠ .body (.right r)) →
        st.src.any (fun j => (find started j).any (·.place == a.place)) = true) ∧
      (¬(st.kind = .lent ∧ ∀ r, st.payload ≠ .body (.right r)) →
        ((t.entry st.kind).sits.admits a.place = true ∨
          (st.hangs && st.src.any (fun j => (find started j).any (·.place == a.place))) = true)) := by
  unfold placed at h
  rw [Bool.and_eq_true, List.all_eq_true] at h
  have h1 := (h.1 st hst)
  rw [Bool.and_eq_true, Bool.and_eq_true] at h1
  have h1 := h1.1.1
  have key : ∀ (c : Bool), (if c = true then
        st.src.any (fun j => (find started j).any (·.place == a.place)) else
        (t.entry st.kind).sits.admits a.place ||
          (st.kind == .lent || st.kind == .release) && st.hangs &&
            st.src.any (fun j => (find started j).any (·.place == a.place))) = true →
      (c = true → st.src.any (fun j => (find started j).any (·.place == a.place)) = true) ∧
      (c = false → ((t.entry st.kind).sits.admits a.place = true ∨
          (st.hangs && st.src.any (fun j => (find started j).any (·.place == a.place))) = true)) := by
    intro c hc
    cases c with
    | true => exact ⟨fun _ => by simpa using hc, fun h => (by cases h)⟩
    | false =>
      refine ⟨fun h => (by cases h), fun _ => ?_⟩
      simp only [Bool.false_eq_true, ↓reduceIte, Bool.or_eq_true, Bool.and_eq_true] at hc
      rcases hc with h1 | ⟨⟨_, h1⟩, h1'⟩
      · exact .inl h1
      · exact .inr (by simp [h1, h1'])
  have k := key _ h1
  refine ⟨fun hl => k.1 ?_, fun hn => k.2 ?_⟩
  · cases hp : st.payload with
    | body b => cases b <;> first | (simp [hl.1]; done) | exact absurd hp (hl.2 _)
    | _ => simp [hl.1]
  · cases hp : st.payload with
    | body b =>
      cases b <;> first | (simp; intro hk; exact absurd ⟨hk, by intro r; simp [hp]⟩ hn) | simp
    | _ => simp; intro hk; exact absurd ⟨hk, by intro r; simp [hp]⟩ hn

theorem placed_parts {t : Table} {a : Act} {started : List Item}
    (h : placed t a started = true) :
    (∀ st ∈ a.starts,
      ((st.kind = .lent ∧ ∀ r, st.payload ≠ .body (.right r)) →
        st.src.any (fun j => (find started j).any (·.place == a.place)) = true) ∧
      (¬(st.kind = .lent ∧ ∀ r, st.payload ≠ .body (.right r)) →
        ((t.entry st.kind).sits.admits a.place = true ∨
          (st.hangs && st.src.any (fun j => (find started j).any (·.place == a.place))) = true)) ∧
      (st.kind = .narrowing →
        st.src.any (fun j => (find started j).any (·.place == a.place)) = true) ∧
      ((t.entry st.kind).sits = .person →
        a.place.owner? = some (if st.kind = .agentOf then a.sender.who else st.holder))) ∧
    (∀ e ∈ a.ends, ∃ it, find started e = some it ∧
      ((t.entry it.kind).sits = .anywhere ∨ it.place = a.place)) := by
  have hp := h
  refine ⟨fun st hst => ?_, fun e he => ?_⟩
  · obtain ⟨k1, k2⟩ := placed_lend_parts st hst h
    simp only [placed, Bool.and_eq_true, List.all_eq_true] at hp
    obtain ⟨⟨⟨-, h2⟩, h3⟩, -⟩ := (⟨hp.1 st hst, hp.2⟩ : _ ∧ _)
    refine ⟨k1, k2, fun hn => ?_, fun hp' => ?_⟩
    · simpa [hn] using h2
    · simp only [Bool.or_eq_true, bne_iff_ne, ne_eq, beq_iff_eq] at h3
      rcases h3 with h' | h'
      · exact absurd hp' h'
      · simpa using h'
  · simp only [placed, Bool.and_eq_true, List.all_eq_true] at hp
    have := hp.2 e he
    cases hf : find started e with
    | none => simp [hf] at this
    | some it => exact ⟨it, rfl, by simpa [hf] using this⟩

end Machine.Proofs
