import Machine.Proofs.Ed4.E_Permissions_Proofs

/-!
# E_Permissions, run 5, stage 4, after neon (opus)

The two statements whose words changed after neon (`R5/sections/E_Permissions-after-neon.md`),
on the frozen core `28c5f962`. Their proofs of the old words are taken out of
`E_Permissions_Proofs.lean`; the helpers there are used.

- `agentsRunsAndReactionsOnlyBorrow` (W6, a give's source does not hang): through the
  contract (`startBacked_starterOk`): the give's match in `starterOk` asks `!it.hangs` of a give
  to a person and `it.kind == .ownership` of a give to everyone; an ownership of a reached state
  does not hang (`Reached.everyItemHasItsShape_v5`); the item `starterOk` reads (from `stood`) is
  the one `find` gives, ids being distinct (`distinct_reached`).
- `eachOfTheFourCanEndAPermission` (W7, a release as well): the release takes the lend's enders
  (`codeEnders_lent`), and `namesSee` reads a release with the give and the lend.
-/

namespace Machine.Proofs.Ed4.E_Permissions3

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.E_Permissions

theorem mem_of_stood {a : Act} {started : List Item} {y : Item} (h : y ∈ stood a started) :
    y ∈ started := by
  unfold stood at h
  obtain ⟨h1, -⟩ := List.mem_filter.1 h
  obtain ⟨i, -, hi⟩ := List.mem_filterMap.1 h1
  exact find_mem hi

theorem ownership_hangs_false {s : State} (hr : Reached Table.v5 s) {it : Item}
    (hit : it ∈ s.started) (hk : it.kind = .ownership) : it.hangs = false := by
  have := Reached.everyItemHasItsShape_v5 s hr it hit
  unfold Item.shaped at this
  rw [hk] at this
  have e : (Table.v3.entry .ownership).lasts = .once := by decide
  rw [e] at this
  simp at this
  exact this.1

/-- What a give to a person or to everyone comes from: an item she stands on, that does not
hang (a give to a person) or is an ownership (a give to everyone). -/
theorem give_src {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)}
    {ln : LineOf} (hk : st.kind = .given)
    (h : starterOk Table.v5 a started sent ended now si st outside roots ln = true) :
    ∃ it, it ∈ stood a started ∧ st.src = some it.id ∧
      (it.hangs = false ∨ it.kind = .ownership) := by
  unfold starterOk at h
  rw [hk] at h
  simp only [cs_given] at h
  generalize hsi : (st.src.bind fun i => List.find? (fun it => it.id == i) (stood a started)) = si at h
  cases si with
  | none => split at h <;> first | contradiction | (simp at h)
  | some it =>
    obtain ⟨h1, h2⟩ := src_find hsi
    refine ⟨it, h2, h1, ?_⟩
    split at h
    · rename_i hit _
      cases hit
      left
      simp only [Bool.and_eq_true, Bool.not_eq_true'] at h
      exact h.1.1.1.1
    · rename_i hit _
      cases hit
      right
      simp only [Bool.and_eq_true, beq_iff_eq] at h
      exact h.1.1.1.1
    · simp at h

/-- The new clause of W6: what a taken give comes from does not hang. -/
theorem given_src_hangs {b : BaseRecord} {l : Line} {a : Act} (hnx : nextActAt Table.v5 b l a)
    (hj : judge Table.v5 b l.state a = .taken) {st : Start} (hst : st ∈ a.starts)
    (hk : st.kind = .given) (g : Id) (x : Item) (hg : st.src = some g)
    (hx : find l.state.started g = some x) : x.hangs = false := by
  have hR := reached_of_next hnx
  obtain ⟨j, hsb⟩ := taken_start hj hst
  obtain ⟨it, hmem, h1, hor⟩ :=
    give_src (st := { st with id := ⟨a.id, j⟩ }) hk (startBacked_starterOk hsb)
  have h1' : st.src = some it.id := h1
  rw [stood_idsOf] at hmem
  obtain ⟨him, hfind, -, -⟩ := mem_stood hmem
  have hid : it.id = g := by rw [hg] at h1'; exact (Option.some.inj h1').symm
  rw [hid, hx] at hfind
  cases hfind
  rcases hor with h | h
  · exact h
  · exact ownership_hangs_false hR him h

theorem agentsRunsAndReactionsOnlyBorrow : Machine.Laws.agentsRunsAndReactionsOnlyBorrow := by
  intro b l a hnx hj st hst
  obtain ⟨j, hsb⟩ := taken_start hj hst
  refine ⟨fun hk => ?_, fun hk g x hg hx => given_src_hangs hnx hj hst hk g x hg hx, ?_⟩
  · exact given_person (st := { st with id := ⟨a.id, j⟩ }) hk (startBacked_starterOk hsb)
  constructor
  · intro hk
    rcases hk with hk | hk | hk
    · exact ownership_person (st := { st with id := ⟨a.id, j⟩ }) hk (startBacked_starterOk hsb)
    · have h := startBacked_payloadOk hsb
      unfold payloadOk at h
      simp only [hk] at h
      first | exact h | (split at h <;> simp_all [Party.isPerson])
    · have h := startBacked_payloadOk hsb
      unfold payloadOk at h
      simp only [hk] at h
      first | exact h | (split at h <;> simp_all [Party.isPerson])
  · intro hk
    have hs := shapeOk_iff.mp (startBacked_shapeOk hsb)
    have hl : (Table.v5.entry st.kind).lasts = .whileSource := by
      rcases hk with hk | hk <;> rw [hk] <;> decide
    rcases hs with h1 | h1 | h1
    · exact ⟨h1.2.1, h1.2.2.1⟩
    · simp [hl] at h1
    · simp [hl] at h1

/-- `four_see` with a release among the permissions. -/
theorem four_see' {s : State} {a : Act} {e : Id} {it : Item}
    (hr : Reached Table.v5 s) (hf : find s.started e = some it)
    (hk : it.kind = .given ∨ it.kind = .lent ∨ it.kind = .release)
    (hcase : it.holder = a.sender.who ∨
      (it.kind = .given ∧ it.giver = some a.sender.who ∧ ∃ g x, it.src = some g ∧
        g ∈ a.standsOn ∧ find s.started g = some x ∧ x.heldBy a.sender.who = true ∧
        stands s.started s.ended g = true) ∨
      (∃ j ∈ ancestors s.started true (s.started.length + 1) e, j ∈ a.standsOn ∧
        stands s.started s.ended j = true ∧
        ∃ x, find s.started j = some x ∧ x.holder = a.sender.who) ∨
      ownsLive s a) :
    namesSee s a it = true := by
  have hd := distinct_reached s hr
  have hid : it.id = e := find_id hf
  have hperm : (it.kind == .given || it.kind == .lent || it.kind == .release) = true := by
    rcases hk with h | h | h <;> simp [h]
  unfold namesSee
  simp only [hperm, ↓reduceIte, Bool.or_eq_true]
  rcases hcase with h1 | ⟨hkg, -, g, x, hsrc, hgs, hfx, hxh, hst⟩ | ⟨j, hj, hjs, hjst, x, hfx, hxh⟩ |
      hown
  · exact Or.inl (Or.inl (Or.inr (by simp [h1])))
  · have hh := given_hangs_false' hr (find_mem hf) hkg
    exact Or.inr (Or.inl (by simp [hh, hsrc, hgs, hfx, hxh, hst]))
  · refine Or.inr (Or.inr ?_)
    rw [hid]
    simp only [List.any_eq_true, Bool.and_eq_true, Option.any_eq_true, beq_iff_eq,
      List.contains_iff_mem]
    exact ⟨j, hj, ⟨hjs, x, hfx, hxh⟩, hjst⟩
  · refine Or.inl (Or.inl (Or.inl ?_))
    have := ownsNow_of_ownsLive hd hown
    unfold ownsNow at this
    simpa using this

theorem eachOfTheFourCanEndAPermission : Machine.Laws.eachOfTheFourCanEndAPermission := by
  intro s a sent now e it hr hf hk hcase
  have hd := distinct_reached s hr
  refine ⟨?_, four_see' hr hf hk hcase⟩
  rw [endBacked_iff]
  refine ⟨it, hf, ?_⟩
  have hv : (it.kind != .voice) = true := by rcases hk with hk | hk | hk <;> simp [hk]
  rcases hk with hk | hk
  · rw [codeEnders_given hk]
    rcases hcase with h1 | ⟨-, -, g, x, hsrc, hgs, hfx, hxh, hst⟩ | ⟨j, hj, hjs, hjst, x, hfx, hxh⟩ | hown
    · exact ⟨.holder, by simp, by simp [enderOk, h1, hv]⟩
    · exact ⟨.giverById, by simp, by simp [enderOk, hsrc, hgs, hfx, hxh, hst]⟩
    · exfalso
      have hh := given_hangs_false' hr (find_mem hf) hk
      have : ancestors s.started true (s.started.length + 1) e = [] := by
        unfold ancestors; rw [hf]; simp [hh]
      rw [this] at hj; cases hj
    · exact ⟨.oneOwner, by simp, by simpa [enderOk] using ownsNow_of_ownsLive hd hown⟩
  · rw [codeEnders_lent hk]
    rcases hcase with h1 | ⟨hg, -⟩ | ⟨j, hj, hjs, hjst, x, hfx, hxh⟩ | hown
    · exact ⟨.holder, by simp, by simp [enderOk, h1, hv]⟩
    · rcases hk with hk | hk <;> rw [hk] at hg <;> cases hg
    · exact ⟨.lenderAbove, by simp, by
      simp only [enderOk, List.any_eq_true, Bool.and_eq_true, List.contains_iff_mem,
        Option.any_eq_true, beq_iff_eq]
      exact ⟨j, hj, hjs, x, hfx, hxh⟩⟩
    · exact ⟨.oneOwner, by simp, by simpa [enderOk] using ownsNow_of_ownsLive hd hown⟩

end Machine.Proofs.Ed4.E_Permissions3
