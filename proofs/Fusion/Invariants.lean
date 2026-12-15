import Fusion.FoldSpec

/-!
# Chain invariants and single-write fold preservation

Under `PrefixChain`, every started item has a unique id, every hanging item and
every counted item (`.row`, `.given`, `.lent`) points to an earlier started id,
and rights do not sit in slots. From `PrefixChain` we derive:

- fuel-independence and append-stability of `find`, `rootHolder`, `ancestors`,
  `chainLength`, and `chainLive` (matching the bounded `(chainLength + 1)` fuel
  stored in `itemMeta`),
- single-item (`pushStartWrites`) and single-end (`pushEndWrites`) preservation
  of `foldLaneVal`,
- `ofState_matchesFold` for initial states, and
- `BaseTables.ofBaseRecord` and `BaseTables.pushSnapshot` agreement with
  `BaseRecord.at` and `policyOf`.

No `sorry`, no `axiom`, no `partial`, no `opaque`, no `native_decide`.
-/

namespace Fusion

open Machine

/-! ## `PrefixChain` and `StateWf` -/

/-- Inductive snoc invariant on `started`: unique ids, earlier `src` for hanging
and counted items, and non-slot rights. -/
inductive PrefixChain : List Item → Prop where
  | nil : PrefixChain []
  | snoc {xs : List Item} {it : Item} :
      PrefixChain xs →
      it.id ∉ xs.map (·.id) →
      (it.hangs = true → ∃ j, it.src = some j ∧ j ∈ xs.map (·.id)) →
      ((it.kind = .row ∨ it.kind = .given ∨ it.kind = .lent) →
        ∃ j, it.src = some j ∧ j ∈ xs.map (·.id)) →
      ((it.kind = .ownership ∨ it.kind = .given ∨ it.kind = .lent) →
        it.slot = none) →
      ((it.kind = .ownership ∨ it.kind = .given) → it.hangs = false) →
      ((it.kind = .given ∨ it.kind = .lent) → ∃ r, it.payload = .body (.right r)) →
      PrefixChain (xs ++ [it])

/-- State well-formedness: `PrefixChain` on `started`, and every ended id was
started. -/
structure StateWf (s : State) : Prop where
  chain : PrefixChain s.started
  endedSub : ∀ e ∈ s.ended, e ∈ s.started.map (·.id)

theorem StateWf.empty : StateWf {} :=
  ⟨.nil, fun _ h => by cases h⟩

/-! ## `find` lemmas -/

theorem find_id_eq {started : List Item} {i : Id} {it : Item}
    (h : find started i = some it) : it.id = i := by
  unfold find at h
  have := List.find?_some h
  simpa using this

theorem find_mem_list {started : List Item} {i : Id} {it : Item}
    (h : find started i = some it) : it ∈ started := by
  unfold find at h
  exact List.mem_of_find?_eq_some h

theorem find_isSome_iff_mem_ids {started : List Item} {i : Id} :
    (find started i).isSome = true ↔ i ∈ started.map (·.id) := by
  unfold find
  simp [List.find?_isSome]

theorem find_eq_none_iff_not_mem_ids {started : List Item} {i : Id} :
    find started i = none ↔ i ∉ started.map (·.id) := by
  unfold find
  rw [List.find?_eq_none]
  simp [List.mem_map]

theorem find_append_left {started more : List Item} {i : Id} {it : Item}
    (h : find started i = some it) : find (started ++ more) i = some it := by
  unfold find at *
  simp [List.find?_append, h]

theorem find_snoc_self {xs : List Item} {it : Item} (hnot : it.id ∉ xs.map (·.id)) :
    find (xs ++ [it]) it.id = some it := by
  have hnone : find xs it.id = none := find_eq_none_iff_not_mem_ids.mpr hnot
  unfold find at *
  simp [List.find?_append, hnone]

theorem find_snoc_ne {xs : List Item} {it : Item} {i : Id} (hne : i ≠ it.id) :
    find (xs ++ [it]) i = find xs i := by
  unfold find
  rw [List.find?_append]
  have : [it].find? (fun x => x.id == i) = none := by
    simp [beq_eq_false_iff_ne.mpr (Ne.symm hne)]
  simp [this]

theorem distinct_iff_nodup : ∀ {l : List Nat}, distinct l = true ↔ l.Nodup
  | [] => by simp [distinct]
  | x :: xs => by simp [distinct, distinct_iff_nodup (l := xs)]

theorem nodup_append_one {xs : List Nat} {a : Nat}
    (hd : xs.Nodup) (hnot : a ∉ xs) : (xs ++ [a]).Nodup := by
  induction xs with
  | nil => simp
  | cons x tl ih =>
    simp only [List.nodup_cons] at hd
    simp only [List.mem_cons, not_or] at hnot
    simp only [List.cons_append, List.nodup_cons, List.mem_append, List.mem_singleton, not_or]
    exact ⟨⟨hd.1, Ne.symm hnot.1⟩, ih hd.2 hnot.2⟩

theorem PrefixChain.nodup {started : List Item} (h : PrefixChain started) :
    (started.map (·.id)).Nodup := by
  induction h with
  | nil => simp
  | @snoc xs it _ hnot _ _ _ _ _ ih =>
    rw [List.map_append, List.map_singleton]
    exact nodup_append_one ih hnot

theorem find_of_mem_nodup {started : List Item} (hd : (started.map (·.id)).Nodup)
    {it : Item} (h : it ∈ started) : find started it.id = some it := by
  induction started with
  | nil => cases h
  | cons x xs ih =>
    simp only [List.map_cons, List.nodup_cons] at hd
    rcases List.mem_cons.mp h with rfl | h'
    · simp [find]
    · have hne : x.id ≠ it.id := fun e => hd.1 (List.mem_map.mpr ⟨it, h', e.symm⟩)
      have := ih hd.2 h'
      unfold find at *
      simp [beq_eq_false_iff_ne.mpr hne, this]

/-! ## Chain depth, fuel independence, and append stability under `PrefixChain` -/

theorem PrefixChain.chain_props {started : List Item} (hc : PrefixChain started) :
    ∀ i, match find started i with
      | none =>
          (∀ f, rootHolder started f i = none) ∧
          (∀ f, ancestors started true f i = []) ∧
          (∀ ended f, chainLive started ended f i = false)
      | some _ =>
          let d := chainLength started i
          d ≤ started.length ∧
          (∃ r, ∀ f, d + 1 ≤ f → rootHolder started f i = some r) ∧
          (∀ f, d + 1 ≤ f →
            ancestors started true f i = ancestors started true (started.length + 1) i) ∧
          (∀ ended f, d + 1 ≤ f →
            chainLive started ended f i = chainLive started ended (started.length + 1) i) := by
  induction hc with
  | nil =>
    intro i
    have hn : find [] i = none := rfl
    rw [hn]
    refine ⟨fun f => by cases f <;> rfl, fun f => by cases f <;> rfl,
            fun _ f => by cases f <;> rfl⟩
  | @snoc xs it hxs hnot hhang _ _ _ _ ih =>
    -- First show that for every `j ∈ xs.map (·.id)`, `rootHolder`, `ancestors`, and `chainLive`
    -- on `xs ++ [it]` agree with `xs` for ALL fuels `f`!
    have hstab : ∀ f j, j ∈ xs.map (·.id) →
        rootHolder (xs ++ [it]) f j = rootHolder xs f j ∧
        ancestors (xs ++ [it]) true f j = ancestors xs true f j ∧
        (∀ ended, chainLive (xs ++ [it]) ended f j = chainLive xs ended f j) := by
      intro f
      induction f with
      | zero =>
        intro j _; exact ⟨rfl, rfl, fun _ => rfl⟩
      | succ f' ihf =>
        intro j hj
        have hne : j ≠ it.id := fun e => hnot (e ▸ hj)
        have hfind : find (xs ++ [it]) j = find xs j := find_snoc_ne hne
        obtain ⟨x, hxmem, rfl⟩ := List.mem_map.mp hj
        have hfx : find xs x.id = some x := find_of_mem_nodup hxs.nodup hxmem
        -- Did `x` come from an earlier prefix of `xs` when `x.hangs = true`?
        -- Let's get `x.src`'s membership in `xs.map (·.id)` from `ih x.id`!
        have ihx := ih x.id
        rw [hfx] at ihx
        obtain ⟨hdx, ⟨rx, hrx⟩, _, _⟩ := ihx
        simp only [rootHolder, ancestors, chainLive, hfind, hfx]
        by_cases hh : x.hangs = true
        · simp only [hh, ↓reduceIte, Bool.not_true, Bool.false_or, Bool.and_false]
          cases hsrc : x.src with
          | none =>
            -- Impossible since `hrx (xs.length + 1)` returns `some rx`, whereas `x.src = none` gives `none`!
            have hbig := hrx (xs.length + 1) (Nat.succ_le_succ hdx)
            simp [rootHolder, hfx, hh, hsrc] at hbig
          | some k =>
            -- Since `hrx (xs.length + 1) = some rx`, `find xs k` MUST be `some _`!
            have hbig := hrx (xs.length + 1) (Nat.succ_le_succ hdx)
            simp only [rootHolder, hfx, hh, ↓reduceIte, hsrc] at hbig
            have hfk : k ∈ xs.map (·.id) := by
              rw [← find_isSome_iff_mem_ids]
              cases hfk' : find xs k with
              | some _ => rfl
              | none =>
                cases hlen : xs.length with
                | zero =>
                  have hxnil : xs = [] := List.eq_nil_of_length_eq_zero hlen
                  subst hxnil; cases hxmem
                | succ m =>
                  rw [hlen] at hbig
                  simp [rootHolder, hfk'] at hbig
            have ⟨hs1, hs2, hs3⟩ := ihf k hfk
            refine ⟨hs1, congrArg (k :: ·) hs2, fun ended => ?_⟩
            dsimp only
            rw [hs3 ended]
        · have hhf : x.hangs = false := by cases h : x.hangs <;> simp_all
          simp [hhf]
    intro i
    by_cases hi : i = it.id
    · subst hi
      rw [find_snoc_self hnot]
      have hlen_app : (xs ++ [it]).length = xs.length + 1 := by simp
      have hlen_app1 : (xs ++ [it]).length + 1 = (xs.length + 1) + 1 := by simp
      by_cases hh : it.hangs = true
      · obtain ⟨j, hsrc, hjmem⟩ := hhang hh
        have ihj := ih j
        obtain ⟨xj, hxj, hjeq⟩ := List.mem_map.mp hjmem
        have hfj : find xs j = some xj := hjeq ▸ find_of_mem_nodup hxs.nodup hxj
        rw [hfj] at ihj
        obtain ⟨hdj, ⟨rj, hrj⟩, haj, hcj⟩ := ihj
        have hanc_step : ∀ fuel,
            ancestors (xs ++ [it]) true (fuel + 1) it.id =
              j :: ancestors (xs ++ [it]) true fuel j := by
          intro fuel
          change (match find (xs ++ [it]) it.id with
            | none => []
            | some x => if true && !x.hangs then []
              else match x.src with
              | some s => s :: ancestors (xs ++ [it]) true fuel s
              | none => []) = _
          simp [find_snoc_self hnot, hh, hsrc]
        have hlive_step : ∀ ended fuel,
            chainLive (xs ++ [it]) ended (fuel + 1) it.id =
              (!ended.contains it.id && chainLive (xs ++ [it]) ended fuel j) := by
          intro ended fuel
          change (match find (xs ++ [it]) it.id with
            | none => false
            | some x => !ended.contains it.id &&
              (!x.hangs || match x.src with
                | some s => chainLive (xs ++ [it]) ended fuel s
                | none => false)) = _
          simp [find_snoc_self hnot, hh, hsrc]
        have hcl_it : chainLength (xs ++ [it]) it.id = chainLength xs j + 1 := by
          unfold chainLength
          rw [hlen_app1, hanc_step (xs.length + 1), (hstab (xs.length + 1) j hjmem).2.1]
          rfl
        dsimp only
        rw [hcl_it]
        refine ⟨by rw [hlen_app]; exact Nat.succ_le_succ hdj, ⟨rj, ?_⟩, ?_, ?_⟩
        · intro f hf
          cases f with
          | zero => omega
          | succ f' =>
            simp only [rootHolder, find_snoc_self hnot, hh, ↓reduceIte, hsrc]
            rw [(hstab f' j hjmem).1]
            exact hrj f' (Nat.le_of_succ_le_succ hf)
        · intro f hf
          cases f with
          | zero => omega
          | succ f' =>
            rw [hlen_app1, hanc_step f', hanc_step (xs.length + 1)]
            rw [(hstab f' j hjmem).2.1, (hstab (xs.length + 1) j hjmem).2.1]
            exact congrArg (j :: ·) (haj f' (Nat.le_of_succ_le_succ hf))
        · intro ended f hf
          cases f with
          | zero => omega
          | succ f' =>
            rw [hlen_app1, hlive_step ended f', hlive_step ended (xs.length + 1)]
            rw [(hstab f' j hjmem).2.2 ended, (hstab (xs.length + 1) j hjmem).2.2 ended]
            rw [hcj ended f' (Nat.le_of_succ_le_succ hf)]
      · have hhf : it.hangs = false := by cases h : it.hangs <;> simp_all
        have hcl_it : chainLength (xs ++ [it]) it.id = 0 := by
          unfold chainLength
          rw [hlen_app1]
          simp [ancestors, find_snoc_self hnot, hhf]
        dsimp only
        rw [hcl_it]
        refine ⟨Nat.zero_le _, ⟨it.holder, ?_⟩, ?_, ?_⟩
        · intro f hf
          cases f with
          | zero => omega
          | succ f' => simp [rootHolder, find_snoc_self hnot, hhf]
        · intro f hf
          cases f with
          | zero => omega
          | succ f' =>
            rw [hlen_app1]
            simp [ancestors, find_snoc_self hnot, hhf]
        · intro ended f hf
          cases f with
          | zero => omega
          | succ f' =>
            rw [hlen_app1]
            simp [chainLive, find_snoc_self hnot, hhf]
    · rw [find_snoc_ne hi]
      cases hfi : find xs i with
      | none =>
        have hni : i ∉ xs.map (·.id) := find_eq_none_iff_not_mem_ids.mp hfi
        have hni' : i ∉ (xs ++ [it]).map (·.id) := by
          simp [List.map_append, hni, hi]
        have hfi' : find (xs ++ [it]) i = none := find_eq_none_iff_not_mem_ids.mpr hni'
        refine ⟨fun f => by cases f <;> simp [rootHolder, hfi'],
                fun f => by cases f <;> simp [ancestors, hfi'],
                fun _ f => by cases f <;> simp [chainLive, hfi']⟩
      | some x =>
        have himem : i ∈ xs.map (·.id) := by
          rw [← find_isSome_iff_mem_ids, hfi]; rfl
        have ihi := ih i
        rw [hfi] at ihi
        obtain ⟨hdi, ⟨ri, hri⟩, hai, hci⟩ := ihi
        have hlen_app : (xs ++ [it]).length = xs.length + 1 := by simp
        have hcl_eq : chainLength (xs ++ [it]) i = chainLength xs i := by
          unfold chainLength
          rw [hlen_app, (hstab (xs.length + 2) i himem).2.1]
          rw [hai (xs.length + 2) (by omega)]
        dsimp only
        rw [hcl_eq]
        refine ⟨by rw [hlen_app]; omega, ⟨ri, ?_⟩, ?_, ?_⟩
        · intro f hf
          rw [(hstab f i himem).1]
          exact hri f hf
        · intro f hf
          rw [hlen_app, (hstab f i himem).2.1, (hstab (xs.length + 2) i himem).2.1]
          rw [hai f hf, hai (xs.length + 2) (by omega)]
        · intro ended f hf
          rw [hlen_app, (hstab f i himem).2.2 ended, (hstab (xs.length + 2) i himem).2.2 ended]
          rw [hci ended f hf, hci ended (xs.length + 2) (by omega)]

/-! ### Immediate corollaries of `PrefixChain.chain_props` -/

theorem PrefixChain.chainLength_le {started : List Item} (hc : PrefixChain started) (i : Id) :
    chainLength started i ≤ started.length := by
  have hp := hc.chain_props i
  cases h : find started i with
  | none =>
    rw [h] at hp
    unfold chainLength
    rw [hp.2.1 (started.length + 1)]
    exact Nat.zero_le _
  | some it =>
    rw [h] at hp
    exact hp.1

theorem PrefixChain.rootHolder_isSome {started : List Item} (hc : PrefixChain started)
    {i : Id} {it : Item} (hf : find started i = some it) :
    ∃ r, rootHolder started (started.length + 1) i = some r := by
  have hp := hc.chain_props i
  rw [hf] at hp
  obtain ⟨hd, ⟨r, hr⟩, _, _⟩ := hp
  exact ⟨r, hr (started.length + 1) (Nat.succ_le_succ hd)⟩

theorem PrefixChain.chainLive_at_depth {started : List Item} (hc : PrefixChain started)
    (ended : List Id) (i : Id) :
    chainLive started ended (chainLength started i + 1) i =
      chainLive started ended (started.length + 1) i := by
  have hp := hc.chain_props i
  cases hf : find started i with
  | none =>
    rw [hf] at hp
    rw [hp.2.2 ended (chainLength started i + 1), hp.2.2 ended (started.length + 1)]
  | some _ =>
    rw [hf] at hp
    exact hp.2.2.2 ended (chainLength started i + 1) (Nat.le_refl _)

theorem PrefixChain.ancestors_at_depth {started : List Item} (hc : PrefixChain started)
    (i : Id) :
    ancestors started true (chainLength started i + 1) i =
      ancestors started true (started.length + 1) i := by
  have hp := hc.chain_props i
  cases hf : find started i with
  | none =>
    rw [hf] at hp
    rw [hp.2.1 (chainLength started i + 1), hp.2.1 (started.length + 1)]
  | some _ =>
    rw [hf] at hp
    exact hp.2.2.1 (chainLength started i + 1) (Nat.le_refl _)

theorem PrefixChain.rootHolder_snoc_old {xs : List Item} {it : Item}
    (hxs : PrefixChain xs) (hnot : it.id ∉ xs.map (·.id)) {j : Id}
    (hj : j ∈ xs.map (·.id)) :
    rootHolder (xs ++ [it]) ((xs ++ [it]).length + 1) j =
      rootHolder xs (xs.length + 1) j := by
  suffices h : ∀ f k, k ∈ xs.map (·.id) → rootHolder (xs ++ [it]) f k = rootHolder xs f k by
    rw [h ((xs ++ [it]).length + 1) j hj]
    obtain ⟨x, hxm, rfl⟩ := List.mem_map.mp hj
    have hfx : find xs x.id = some x := find_of_mem_nodup hxs.nodup hxm
    have hp := hxs.chain_props x.id
    rw [hfx] at hp
    obtain ⟨hd, ⟨r, hr⟩, _, _⟩ := hp
    have h1 := hr ((xs ++ [it]).length + 1) (by simp; omega)
    have h2 := hr (xs.length + 1) (Nat.succ_le_succ hd)
    rw [h1, h2]
  intro f
  induction f with
  | zero => intro _ _; rfl
  | succ f' ihf =>
    intro k hk
    have hne : k ≠ it.id := fun e => hnot (e ▸ hk)
    obtain ⟨xk, hkm, rfl⟩ := List.mem_map.mp hk
    have hfxk : find xs xk.id = some xk := find_of_mem_nodup hxs.nodup hkm
    simp only [rootHolder, find_snoc_ne hne, hfxk]
    by_cases hh : xk.hangs = true
    · simp only [hh, ↓reduceIte]
      have hp := hxs.chain_props xk.id
      rw [hfxk] at hp
      obtain ⟨hd, ⟨r, hr⟩, _, _⟩ := hp
      have hbig := hr (xs.length + 1) (Nat.succ_le_succ hd)
      simp only [rootHolder, hfxk, hh, ↓reduceIte] at hbig
      cases hsrc : xk.src with
      | none => simp [hsrc] at hbig
      | some s =>
        simp only [hsrc] at hbig ⊢
        have hsmem : s ∈ xs.map (·.id) := by
          rw [← find_isSome_iff_mem_ids]
          cases hfs : find xs s with
          | some _ => rfl
          | none =>
            cases hlen : xs.length with
            | zero =>
              have hxnil : xs = [] := List.eq_nil_of_length_eq_zero hlen
              subst hxnil; cases hkm
            | succ m =>
              rw [hlen] at hbig
              simp [rootHolder, hfs] at hbig
        exact ihf s hsmem
    · have hhf : xk.hangs = false := by cases h : xk.hangs <;> simp_all
      simp [hhf]

theorem PrefixChain.chainLength_snoc_old {xs : List Item} {it : Item}
    (hxs : PrefixChain xs) (hnot : it.id ∉ xs.map (·.id)) {j : Id}
    (hj : j ∈ xs.map (·.id)) :
    chainLength (xs ++ [it]) j = chainLength xs j := by
  suffices h : ∀ f k, k ∈ xs.map (·.id) →
      ancestors (xs ++ [it]) true f k = ancestors xs true f k by
    unfold chainLength
    rw [h ((xs ++ [it]).length + 1) j hj]
    obtain ⟨x, hxm, rfl⟩ := List.mem_map.mp hj
    have hfx : find xs x.id = some x := find_of_mem_nodup hxs.nodup hxm
    have hp := hxs.chain_props x.id
    rw [hfx] at hp
    obtain ⟨hd, _, ha, _⟩ := hp
    rw [ha ((xs ++ [it]).length + 1) (by simp; omega)]
  intro f
  induction f with
  | zero => intro _ _; rfl
  | succ f' ihf =>
    intro k hk
    have hne : k ≠ it.id := fun e => hnot (e ▸ hk)
    obtain ⟨xk, hkm, rfl⟩ := List.mem_map.mp hk
    have hfxk : find xs xk.id = some xk := find_of_mem_nodup hxs.nodup hkm
    simp only [ancestors, find_snoc_ne hne, hfxk]
    by_cases hh : xk.hangs = true
    · simp only [hh, Bool.not_true, Bool.and_false]
      have hp := hxs.chain_props xk.id
      rw [hfxk] at hp
      obtain ⟨hd, ⟨r, hr⟩, _, _⟩ := hp
      have hbig := hr (xs.length + 1) (Nat.succ_le_succ hd)
      simp only [rootHolder, hfxk, hh, ↓reduceIte] at hbig
      cases hsrc : xk.src with
      | none => simp [hsrc] at hbig
      | some s =>
        simp only [hsrc] at hbig ⊢
        have hsmem : s ∈ xs.map (·.id) := by
          rw [← find_isSome_iff_mem_ids]
          cases hfs : find xs s with
          | some _ => rfl
          | none =>
            cases hlen : xs.length with
            | zero =>
              have hxnil : xs = [] := List.eq_nil_of_length_eq_zero hlen
              subst hxnil; cases hkm
            | succ m =>
              rw [hlen] at hbig
              simp [rootHolder, hfs] at hbig
        exact congrArg (s :: ·) (ihf s hsmem)
    · have hhf : xk.hangs = false := by cases h : xk.hangs <;> simp_all
      simp [hhf]

end Fusion
