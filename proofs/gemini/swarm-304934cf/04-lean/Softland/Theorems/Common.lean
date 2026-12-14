/-
  Softland Clean-Room Formal Kernel — Stage 4, Gear 4B (`Theorems/Common.lean`)
  Foundational set/map/sorted-stream/fold/fuel/WF lemmas shared across `M25..M35`.
  Invariants: `0 sorry`, `0 axiom`, `0 partial`, `0 unsafe`, `autoImplicit = false`.
-/
import Softland.Model
import Softland.Falsify

namespace Softland

/-! ## 1. Finite Set & Association Map Lemmas -/

theorem listReverseInd {α : Type} (P : List α → Prop)
    (hNil : P [])
    (hSnoc : ∀ (pre : List α) (x : α), P pre → P (pre ++ [x])) :
    ∀ (l : List α), P l := by
  have hRev : ∀ (r : List α), P r.reverse := by
    intro r
    induction r with
    | nil => exact hNil
    | cons x xs ih =>
      simp only [List.reverse_cons]
      exact hSnoc xs.reverse x ih
  intro l
  have h := hRev l.reverse
  rw [List.reverse_reverse] at h
  exact h

theorem mem_dedup {α : Type} [DecidableEq α] (x : α) (s : List α) :
    x ∈ dedup s ↔ x ∈ s := by
  induction s with
  | nil => simp [dedup]
  | cons y ys ih =>
    unfold dedup
    split
    · rename_i hIn
      rw [ih]
      constructor
      · intro h; exact List.mem_cons_of_mem y h
      · intro h
        cases List.mem_cons.mp h with
        | inl hEq => subst hEq; exact hIn
        | inr hTail => exact hTail
    · simp [ih]

theorem dedup_nonempty {α : Type} [DecidableEq α] {s : List α} (h : s ≠ []) :
    dedup s ≠ [] := by
  match s with
  | [] => contradiction
  | x :: xs =>
    intro hEmpty
    have hx : x ∈ x :: xs := List.Mem.head xs
    have hx' : x ∈ dedup (x :: xs) := (mem_dedup x (x :: xs)).mpr hx
    rw [hEmpty] at hx'
    cases hx'

theorem subsetOf_iff {α : Type} [DecidableEq α] (s1 s2 : List α) :
    subsetOf s1 s2 = true ↔ ∀ x ∈ s1, x ∈ s2 := by
  simp [subsetOf]

theorem mem_setInsert {α : Type} [DecidableEq α] (x y : α) (s : List α) :
    y ∈ setInsert x s ↔ y = x ∨ y ∈ s := by
  unfold setInsert
  split
  · rename_i hIn
    constructor
    · intro hy; exact Or.inr hy
    · intro hOr
      cases hOr with
      | inl hEq => subst hEq; exact hIn
      | inr hy => exact hy
  · simp

theorem mem_setUnion {α : Type} [DecidableEq α] (x : α) (s1 s2 : List α) :
    x ∈ setUnion s1 s2 ↔ x ∈ s1 ∨ x ∈ s2 := by
  induction s1 with
  | nil => simp [setUnion]
  | cons y ys ih =>
    have hCons : setUnion (y :: ys) s2 = setInsert y (setUnion ys s2) := rfl
    rw [hCons, mem_setInsert, ih, List.mem_cons, or_assoc]

theorem mem_setInter {α : Type} [DecidableEq α] (x : α) (s1 s2 : List α) :
    x ∈ setInter s1 s2 ↔ x ∈ s1 ∧ x ∈ s2 := by
  simp [setInter]

theorem mapLookup_erase_self {κ ν : Type} [DecidableEq κ] (k : κ) (m : List (κ × ν)) :
    mapLookup k (mapErase k m) = none := by
  induction m with
  | nil => rfl
  | cons hd tl ih =>
    cases hd with
    | mk k' v' =>
      unfold mapErase
      split
      · exact ih
      · rename_i hNe
        simp [mapLookup, hNe, ih]

theorem mapLookup_erase_ne {κ ν : Type} [DecidableEq κ] {k1 k2 : κ} (h : k1 ≠ k2)
    (m : List (κ × ν)) :
    mapLookup k1 (mapErase k2 m) = mapLookup k1 m := by
  induction m with
  | nil => rfl
  | cons hd tl ih =>
    cases hd with
    | mk k' v' =>
      unfold mapErase
      split
      · rename_i hEq2
        subst hEq2
        simp [mapLookup, h, ih]
      · simp only [mapLookup]
        split
        · rfl
        · exact ih

@[simp]
theorem mapLookup_set_self {κ ν : Type} [DecidableEq κ] (k : κ) (v : ν) (m : List (κ × ν)) :
    mapLookup k (mapSet k v m) = some v := by
  simp [mapSet, mapLookup]

theorem mapLookup_set_ne {κ ν : Type} [DecidableEq κ] {k1 k2 : κ} (h : k1 ≠ k2)
    (v : ν) (m : List (κ × ν)) :
    mapLookup k1 (mapSet k2 v m) = mapLookup k1 m := by
  simp [mapSet, mapLookup, h, mapLookup_erase_ne h]

theorem mapLookup_some_mem {κ ν : Type} [DecidableEq κ] {k : κ} {v : ν} {m : List (κ × ν)}
    (h : mapLookup k m = some v) : (k, v) ∈ m := by
  induction m with
  | nil => simp [mapLookup] at h
  | cons hd tl ih =>
    cases hd with
    | mk k' v' =>
      simp only [mapLookup] at h
      split at h
      · rename_i hEq
        injection h with hV
        subst hEq hV
        exact List.Mem.head tl
      · exact List.Mem.tail _ (ih h)

theorem mapLookup_none_of_not_mem_fst {κ ν : Type} [DecidableEq κ] {k : κ} {m : List (κ × ν)}
    (h : ∀ p ∈ m, p.1 ≠ k) : mapLookup k m = none := by
  induction m with
  | nil => rfl
  | cons hd tl ih =>
    cases hd with
    | mk k' v' =>
      have hk' : k ≠ k' := fun heq => h (k', v') (List.Mem.head tl) heq.symm
      simp [mapLookup, hk']
      apply ih
      intro p hp
      exact h p (List.Mem.tail _ hp)

/-! ## 2. `LogId.lt` Total Order & Canonical Sorted Stream Map Lemmas -/

theorem LogId.lt_irrefl (a : LogId) : LogId.lt a a = false := by
  simp [LogId.lt]

theorem LogId.lt_ne {a b : LogId} (h : LogId.lt a b = true) : a ≠ b := by
  intro hEq
  subst hEq
  rw [LogId.lt_irrefl] at h
  contradiction

theorem LogId.lt_trans {a b c : LogId} (hab : LogId.lt a b = true) (hbc : LogId.lt b c = true) :
    LogId.lt a c = true := by
  unfold LogId.lt at *
  by_cases h1 : a.kind == b.kind
  · simp [h1] at hab
    have hk1 : a.kind = b.kind := beq_iff_eq.mp h1
    by_cases h2 : b.kind == c.kind
    · simp [h2] at hbc
      have hk2 : b.kind = c.kind := beq_iff_eq.mp h2
      have hk13 : (a.kind == c.kind) = true := beq_iff_eq.mpr (hk1.trans hk2)
      simp [hk13]; omega
    · simp [h2] at hbc
      have hk13 : (a.kind == c.kind) = false :=
        Bool.eq_false_iff.mpr (fun hc => by have := beq_iff_eq.mp hc; omega)
      simp [hk13]; omega
  · simp [h1] at hab
    by_cases h2 : b.kind == c.kind
    · simp [h2] at hbc
      have hk2 : b.kind = c.kind := beq_iff_eq.mp h2
      have hk13 : (a.kind == c.kind) = false :=
        Bool.eq_false_iff.mpr (fun hc => by have := beq_iff_eq.mp hc; omega)
      simp [hk13]; omega
    · simp [h2] at hbc
      have hk13 : (a.kind == c.kind) = false :=
        Bool.eq_false_iff.mpr (fun hc => by have := beq_iff_eq.mp hc; omega)
      simp [hk13]; omega

theorem LogId.lt_trichotomy (a b : LogId) :
    LogId.lt a b = true ∨ a = b ∨ LogId.lt b a = true := by
  cases a with | mk ka va =>
  cases b with | mk kb vb =>
  unfold LogId.lt
  by_cases hk : ka = kb
  · subst hk
    simp only [beq_self_eq_true, ↓reduceIte, decide_eq_true_eq]
    by_cases hv : va < vb
    · exact Or.inl hv
    · by_cases hveq : va = vb
      · subst hveq; exact Or.inr (Or.inl rfl)
      · exact Or.inr (Or.inr (by omega))
  · have hkf1 : (ka == kb) = false := beq_eq_false_iff_ne.mpr hk
    have hkf2 : (kb == ka) = false := beq_eq_false_iff_ne.mpr (Ne.symm hk)
    simp only [hkf1, hkf2, Bool.false_eq_true, ↓reduceIte, decide_eq_true_eq]
    by_cases hkl : ka < kb
    · exact Or.inl hkl
    · exact Or.inr (Or.inr (by omega))

theorem mapLookup_streamSortedInsert_self (k : LogId) (v : StreamState)
    (m : List (LogId × StreamState))
    (hNotIn : mapLookup k m = none) :
    mapLookup k (streamSortedInsert k v m) = some v := by
  induction m with
  | nil => simp [streamSortedInsert, mapLookup]
  | cons hd tl ih =>
    cases hd with
    | mk k' v' =>
      simp only [mapLookup] at hNotIn
      split at hNotIn
      · contradiction
      · rename_i hNe
        unfold streamSortedInsert
        split
        · simp [mapLookup]
        · simp [mapLookup, hNe, ih hNotIn]

theorem mapLookup_streamSortedInsert_ne {k1 k2 : LogId} (h : k1 ≠ k2) (v : StreamState)
    (m : List (LogId × StreamState)) :
    mapLookup k1 (streamSortedInsert k2 v m) = mapLookup k1 m := by
  induction m with
  | nil => simp [streamSortedInsert, mapLookup, h]
  | cons hd tl ih =>
    cases hd with
    | mk k' v' =>
      unfold streamSortedInsert
      split
      · simp [mapLookup, h]
      · simp only [mapLookup]
        split
        · rfl
        · exact ih

@[simp]
theorem mapLookup_streamMapSet_self (k : LogId) (v : StreamState)
    (m : List (LogId × StreamState)) :
    mapLookup k (streamMapSet k v m) = some v := by
  unfold streamMapSet
  exact mapLookup_streamSortedInsert_self k v (mapErase k m) (mapLookup_erase_self k m)

theorem mapLookup_streamMapSet_ne {k1 k2 : LogId} (h : k1 ≠ k2) (v : StreamState)
    (m : List (LogId × StreamState)) :
    mapLookup k1 (streamMapSet k2 v m) = mapLookup k1 m := by
  unfold streamMapSet
  rw [mapLookup_streamSortedInsert_ne h, mapLookup_erase_ne h]

@[simp]
theorem localAt_streamMapSet_self (cfg : Config) (m : List (LogId × StreamState))
    (k : LogId) (v : StreamState) :
    localAt cfg { streams := streamMapSet k v m } k = v := by
  simp [localAt]

theorem localAt_streamMapSet_ne (cfg : Config) (m : List (LogId × StreamState))
    {k1 k2 : LogId} (h : k1 ≠ k2) (v : StreamState) :
    localAt cfg { streams := streamMapSet k2 v m } k1 = localAt cfg { streams := m } k1 := by
  simp [localAt, mapLookup_streamMapSet_ne h]

inductive SortedStreams : List (LogId × StreamState) → Prop where
  | nil : SortedStreams []
  | cons {k : LogId} {v : StreamState} {rest : List (LogId × StreamState)} :
      (∀ p ∈ rest, LogId.lt k p.1 = true) →
      SortedStreams rest →
      SortedStreams ((k, v) :: rest)

theorem mem_mapErase_sub {κ ν : Type} [DecidableEq κ] (k : κ) {p : κ × ν}
    {m : List (κ × ν)} (h : p ∈ mapErase k m) : p ∈ m ∧ p.1 ≠ k := by
  induction m with
  | nil => simp [mapErase] at h
  | cons hd tl ih =>
    cases hd with
    | mk k' v' =>
      unfold mapErase at h
      split at h
      · obtain ⟨hm, hne⟩ := ih h
        exact ⟨List.Mem.tail _ hm, hne⟩
      · rename_i hNeK
        cases List.mem_cons.mp h with
        | inl hEq =>
          subst hEq
          exact ⟨List.Mem.head tl, fun hEqK => hNeK hEqK.symm⟩
        | inr hTail =>
          obtain ⟨hm, hne⟩ := ih hTail
          exact ⟨List.Mem.tail _ hm, hne⟩

theorem mem_streamSortedInsert {k : LogId} {v : StreamState} {p : LogId × StreamState}
    {m : List (LogId × StreamState)} (h : p ∈ streamSortedInsert k v m) :
    p = (k, v) ∨ p ∈ m := by
  induction m with
  | nil =>
    simp [streamSortedInsert] at h
    exact Or.inl h
  | cons hd tl ih =>
    cases hd with
    | mk k' v' =>
      unfold streamSortedInsert at h
      split at h
      · cases List.mem_cons.mp h with
        | inl hEq => exact Or.inl hEq
        | inr hRest => exact Or.inr hRest
      · cases List.mem_cons.mp h with
        | inl hEq => subst hEq; exact Or.inr (List.Mem.head tl)
        | inr hTail =>
          cases ih hTail with
          | inl hkv => exact Or.inl hkv
          | inr hInTl => exact Or.inr (List.Mem.tail _ hInTl)

theorem SortedStreams_mapErase (k : LogId) {m : List (LogId × StreamState)}
    (hS : SortedStreams m) : SortedStreams (mapErase k m) := by
  induction hS with
  | nil => exact SortedStreams.nil
  | @cons k' v' rest hAll hRest ih =>
    unfold mapErase
    split
    · exact ih
    · apply SortedStreams.cons
      · intro p hp; exact hAll p (mem_mapErase_sub k hp).1
      · exact ih

theorem SortedStreams_insert (k : LogId) (v : StreamState) {m : List (LogId × StreamState)}
    (hS : SortedStreams m) (hNotMem : ∀ p ∈ m, p.1 ≠ k) :
    SortedStreams (streamSortedInsert k v m) := by
  induction hS with
  | nil =>
    apply SortedStreams.cons
    · intro p hp; cases hp
    · exact SortedStreams.nil
  | @cons k' v' rest hAll hRest ih =>
    unfold streamSortedInsert
    split
    · rename_i hLt
      apply SortedStreams.cons
      · intro p hp
        cases List.mem_cons.mp hp with
        | inl hEq => subst hEq; exact hLt
        | inr hIn => exact LogId.lt_trans hLt (hAll p hIn)
      · exact SortedStreams.cons hAll hRest
    · rename_i hNotLt
      have hkNe : k' ≠ k := hNotMem (k', v') (List.Mem.head rest)
      have hK'LtK : LogId.lt k' k = true := by
        cases LogId.lt_trichotomy k k' with
        | inl h1 => exfalso; exact hNotLt h1
        | inr h2 =>
          cases h2 with
          | inl hEq => exfalso; exact hkNe hEq.symm
          | inr h3 => exact h3
      apply SortedStreams.cons
      · intro p hp
        cases mem_streamSortedInsert hp with
        | inl hEq => subst hEq; exact hK'LtK
        | inr hIn => exact hAll p hIn
      · apply ih
        intro p hp
        exact hNotMem p (List.Mem.tail _ hp)

theorem SortedStreams_streamMapSet (k : LogId) (v : StreamState)
    {m : List (LogId × StreamState)} (hS : SortedStreams m) :
    SortedStreams (streamMapSet k v m) := by
  unfold streamMapSet
  apply SortedStreams_insert k v (SortedStreams_mapErase k hS)
  intro p hp
  exact (mem_mapErase_sub k hp).2

theorem SortedStreams_lookup_lt_none {k0 k : LogId} {v : StreamState}
    {rest : List (LogId × StreamState)}
    (hLt : LogId.lt k0 k = true)
    (hAll : ∀ p ∈ rest, LogId.lt k p.1 = true) :
    mapLookup k0 ((k, v) :: rest) = none := by
  have hNe0 : k0 ≠ k := LogId.lt_ne hLt
  simp only [mapLookup, hNe0, ↓reduceIte]
  apply mapLookup_none_of_not_mem_fst
  intro p hp
  have hLtP : LogId.lt k0 p.1 = true := LogId.lt_trans hLt (hAll p hp)
  exact (LogId.lt_ne hLtP).symm

theorem SortedStreams_ext {m1 m2 : List (LogId × StreamState)}
    (h1 : SortedStreams m1) (h2 : SortedStreams m2)
    (hEq : ∀ k : LogId, mapLookup k m1 = mapLookup k m2) :
    m1 = m2 := by
  induction h1 generalizing m2 with
  | nil =>
    cases h2 with
    | nil => rfl
    | @cons k2 v2 r2 _ _ =>
      have hk := hEq k2
      simp [mapLookup] at hk
  | @cons k1 v1 r1 hAll1 hRest1 ih =>
    cases h2 with
    | nil =>
      have hk := hEq k1
      simp [mapLookup] at hk
    | @cons k2 v2 r2 hAll2 hRest2 =>
      cases LogId.lt_trichotomy k1 k2 with
      | inl h12 =>
        have hk := hEq k1
        rw [SortedStreams_lookup_lt_none h12 hAll2] at hk
        simp [mapLookup] at hk
      | inr h21orEq =>
        cases h21orEq with
        | inr h21 =>
          have hk := hEq k2
          rw [SortedStreams_lookup_lt_none h21 hAll1] at hk
          simp [mapLookup] at hk
        | inl hkEq =>
          subst hkEq
          have hvEq : v1 = v2 := by
            have hk := hEq k1
            simp [mapLookup] at hk
            exact hk
          subst hvEq
          congr 1
          apply ih hRest2
          intro k
          by_cases hk1 : k = k1
          · subst hk1
            have hn1 : mapLookup k r1 = none :=
              mapLookup_none_of_not_mem_fst (fun p hp => (LogId.lt_ne (hAll1 p hp)).symm)
            have hn2 : mapLookup k r2 = none :=
              mapLookup_none_of_not_mem_fst (fun p hp => (LogId.lt_ne (hAll2 p hp)).symm)
            rw [hn1, hn2]
          · have hk := hEq k
            simp [mapLookup, hk1] at hk
            exact hk

/-! ## 3. Stream-Local Fold (`foldLocal`) & Global `materialize` Equivalence -/

theorem SortedStreams_initMat (cfg : Config) :
    SortedStreams (initMat cfg).streams := by
  unfold initMat
  suffices ∀ (ls : List LogId) (acc : List (LogId × StreamState)),
      SortedStreams acc →
      SortedStreams (ls.foldl (fun a ℓ => streamMapSet ℓ (initLocal cfg ℓ) a) acc) by
    exact this (genesisStreams cfg) [] SortedStreams.nil
  intro ls
  induction ls with
  | nil => intro acc hAcc; exact hAcc
  | cons ℓ rest ih =>
    intro acc hAcc
    exact ih _ (SortedStreams_streamMapSet ℓ (initLocal cfg ℓ) hAcc)

theorem SortedStreams_materialize (cfg : Config) (Λ : List (LogId × CommittedEvent)) :
    SortedStreams (materialize cfg Λ).streams := by
  unfold materialize
  suffices ∀ (evs : List (LogId × CommittedEvent)) (M : MatState),
      SortedStreams M.streams →
      SortedStreams (evs.foldl (applyGlobal cfg) M).streams by
    exact this Λ (initMat cfg) (SortedStreams_initMat cfg)
  intro evs
  induction evs with
  | nil => intro M hM; exact hM
  | cons entry rest ih =>
    intro M hM
    apply ih
    unfold applyGlobal
    exact SortedStreams_streamMapSet entry.1 _ hM

theorem localAt_initMat (cfg : Config) (ℓ : LogId) :
    localAt cfg (initMat cfg) ℓ = initLocal cfg ℓ := by
  unfold initMat
  suffices ∀ (ls : List LogId) (acc : List (LogId × StreamState)),
      localAt cfg { streams := acc } ℓ = initLocal cfg ℓ →
      localAt cfg { streams := ls.foldl (fun a l => streamMapSet l (initLocal cfg l) a) acc } ℓ = initLocal cfg ℓ by
    apply this
    simp [localAt, mapLookup]
  intro ls
  induction ls with
  | nil => intro acc hAcc; exact hAcc
  | cons l rest ih =>
    intro acc hAcc
    apply ih
    by_cases hEq : ℓ = l
    · subst hEq; simp [localAt]
    · rw [localAt_streamMapSet_ne cfg acc hEq]; exact hAcc

theorem mapLookup_initMat (cfg : Config) (ℓ : LogId) :
    mapLookup ℓ (initMat cfg).streams =
      if ℓ ∈ genesisStreams cfg then some (initLocal cfg ℓ) else none := by
  unfold initMat
  suffices ∀ (ls : List LogId) (acc : List (LogId × StreamState)),
      mapLookup ℓ (ls.foldl (fun a l => streamMapSet l (initLocal cfg l) a) acc) =
        if ℓ ∈ ls then some (initLocal cfg ℓ) else mapLookup ℓ acc by
    rw [this (genesisStreams cfg) []]
    simp [mapLookup]
  intro ls
  induction ls with
  | nil => intro acc; simp
  | cons l rest ih =>
    intro acc
    simp only [List.foldl_cons, ih, List.mem_cons]
    by_cases hInRest : ℓ ∈ rest
    · simp [hInRest]
    · simp only [hInRest, or_false]
      by_cases hEq : ℓ = l
      · subst hEq; simp
      · simp [hEq, mapLookup_streamMapSet_ne hEq]

theorem projectStream_append_singleton (ℓ ℓ0 : LogId) (ev0 : CommittedEvent)
    (Λ : List (LogId × CommittedEvent)) :
    projectStream ℓ (Λ ++ [(ℓ0, ev0)]) =
      if ℓ0 == ℓ then projectStream ℓ Λ ++ [ev0] else projectStream ℓ Λ := by
  unfold projectStream
  rw [List.filter_append, List.map_append]
  by_cases h : (ℓ0 == ℓ) = true
  · simp [h]
  · have hf : (ℓ0 == ℓ) = false := Bool.eq_false_iff.mpr h
    simp [hf]

theorem localAt_materialize_eq_foldLocal (cfg : Config) (Λ : List (LogId × CommittedEvent))
    (hTag : ∀ p ∈ Λ, p.1 = eventStream p.2) (ℓ : LogId) :
    localAt cfg (materialize cfg Λ) ℓ = foldLocal cfg ℓ (projectStream ℓ Λ) := by
  revert hTag
  refine listReverseInd
    (fun L => (∀ p ∈ L, p.1 = eventStream p.2) →
      localAt cfg (materialize cfg L) ℓ = foldLocal cfg ℓ (projectStream ℓ L)) ?_ ?_ Λ
  · intro _
    simp [materialize, projectStream, foldLocal, localAt_initMat]
  · intro pre entry ih hTag
    cases entry with
    | mk ℓ0 ev0 =>
      have hPre : ∀ p ∈ pre, p.1 = eventStream p.2 := fun p hp =>
        hTag p (List.mem_append_left _ hp)
      simp only [materialize, List.foldl_append, List.foldl_cons, List.foldl_nil]
      rw [projectStream_append_singleton]
      by_cases hEq : ℓ = ℓ0
      · subst hEq
        simp only [beq_self_eq_true, ↓reduceIte, foldLocal, List.foldl_append,
          List.foldl_cons, List.foldl_nil]
        have hApp : applyGlobal cfg (List.foldl (applyGlobal cfg) (initMat cfg) pre) (ℓ, ev0) =
            { streams := streamMapSet ℓ
                (applyLocal cfg ℓ (localAt cfg (List.foldl (applyGlobal cfg) (initMat cfg) pre) ℓ) ev0)
                (List.foldl (applyGlobal cfg) (initMat cfg) pre).streams } := rfl
        rw [hApp, localAt_streamMapSet_self]
        have hIh := ih hPre
        unfold materialize foldLocal at hIh
        rw [hIh]
      · have hBeqF : (ℓ0 == ℓ) = false := beq_eq_false_iff_ne.mpr (Ne.symm hEq)
        simp only [hBeqF, Bool.false_eq_true, ↓reduceIte]
        have hApp : applyGlobal cfg (List.foldl (applyGlobal cfg) (initMat cfg) pre) (ℓ0, ev0) =
            { streams := streamMapSet ℓ0
                (applyLocal cfg ℓ0 (localAt cfg (List.foldl (applyGlobal cfg) (initMat cfg) pre) ℓ0) ev0)
                (List.foldl (applyGlobal cfg) (initMat cfg) pre).streams } := rfl
        rw [hApp, localAt_streamMapSet_ne cfg _ hEq]
        exact ih hPre

theorem mapLookup_materialize_characterization (cfg : Config) (Λ : List (LogId × CommittedEvent))
    (hTag : ∀ p ∈ Λ, p.1 = eventStream p.2) (ℓ : LogId) :
    mapLookup ℓ (materialize cfg Λ).streams =
      if ℓ ∈ genesisStreams cfg ∨ projectStream ℓ Λ ≠ [] then
        some (foldLocal cfg ℓ (projectStream ℓ Λ))
      else none := by
  revert hTag
  refine listReverseInd
    (fun L => (∀ p ∈ L, p.1 = eventStream p.2) →
      mapLookup ℓ (materialize cfg L).streams =
        if ℓ ∈ genesisStreams cfg ∨ projectStream ℓ L ≠ [] then
          some (foldLocal cfg ℓ (projectStream ℓ L))
        else none) ?_ ?_ Λ
  · intro _
    simp only [materialize, List.foldl_nil, projectStream, List.filter_nil, List.map_nil,
      ne_eq, not_true_eq_false, or_false, foldLocal]
    exact mapLookup_initMat cfg ℓ
  · intro pre entry ih hTag
    cases entry with
    | mk ℓ0 ev0 =>
      have hPre : ∀ p ∈ pre, p.1 = eventStream p.2 := fun p hp =>
        hTag p (List.mem_append_left _ hp)
      simp only [materialize, List.foldl_append, List.foldl_cons, List.foldl_nil]
      rw [projectStream_append_singleton]
      by_cases hEq : ℓ = ℓ0
      · subst hEq
        have hNonEmpty : projectStream ℓ pre ++ [ev0] ≠ [] :=
          List.append_ne_nil_of_right_ne_nil _ (List.cons_ne_nil ev0 [])
        simp only [beq_self_eq_true, ↓reduceIte, ne_eq, hNonEmpty, not_false_eq_true, or_true]
        have hApp : applyGlobal cfg (List.foldl (applyGlobal cfg) (initMat cfg) pre) (ℓ, ev0) =
            { streams := streamMapSet ℓ
                (applyLocal cfg ℓ (localAt cfg (List.foldl (applyGlobal cfg) (initMat cfg) pre) ℓ) ev0)
                (List.foldl (applyGlobal cfg) (initMat cfg) pre).streams } := rfl
        rw [hApp, mapLookup_streamMapSet_self]
        congr 1
        have hLoc := localAt_materialize_eq_foldLocal cfg pre hPre ℓ
        unfold materialize at hLoc
        rw [hLoc]
        simp [foldLocal]
      · have hBeqF : (ℓ0 == ℓ) = false := beq_eq_false_iff_ne.mpr (Ne.symm hEq)
        simp only [hBeqF, Bool.false_eq_true, ↓reduceIte]
        have hApp : applyGlobal cfg (List.foldl (applyGlobal cfg) (initMat cfg) pre) (ℓ0, ev0) =
            { streams := streamMapSet ℓ0
                (applyLocal cfg ℓ0 (localAt cfg (List.foldl (applyGlobal cfg) (initMat cfg) pre) ℓ0) ev0)
                (List.foldl (applyGlobal cfg) (initMat cfg) pre).streams } := rfl
        rw [hApp, mapLookup_streamMapSet_ne hEq]
        exact ih hPre

theorem materialize_eq_of_projectStream_eq (cfg : Config)
    {Λ1 Λ2 : List (LogId × CommittedEvent)}
    (hTag1 : ∀ p ∈ Λ1, p.1 = eventStream p.2)
    (hTag2 : ∀ p ∈ Λ2, p.1 = eventStream p.2)
    (hProj : ∀ ℓ : LogId, projectStream ℓ Λ1 = projectStream ℓ Λ2) :
    materialize cfg Λ1 = materialize cfg Λ2 := by
  have hS1 : SortedStreams (materialize cfg Λ1).streams := SortedStreams_materialize cfg Λ1
  have hS2 : SortedStreams (materialize cfg Λ2).streams := SortedStreams_materialize cfg Λ2
  have hStreamsEq : (materialize cfg Λ1).streams = (materialize cfg Λ2).streams := by
    apply SortedStreams_ext hS1 hS2
    intro ℓ
    rw [mapLookup_materialize_characterization cfg Λ1 hTag1 ℓ,
        mapLookup_materialize_characterization cfg Λ2 hTag2 ℓ,
        hProj ℓ]
  cases h1 : materialize cfg Λ1 with | mk s1 =>
  cases h2 : materialize cfg Λ2 with | mk s2 =>
  rw [h1, h2] at hStreamsEq
  simp only at hStreamsEq
  subst hStreamsEq
  rfl

/-! ## 4. `commitEvents`, `Steps`, `runTrace`, & `step` Decomposition -/

theorem runTrace_to_Steps {s s' : State} {trace : List Label}
    (h : runTrace s trace = some s') : Steps s trace s' := by
  induction trace generalizing s with
  | nil =>
    simp [runTrace] at h
    subst h
    exact Steps.nil s
  | cons lbl rest ih =>
    unfold runTrace at h
    split at h
    · rename_i s1 hStep
      exact Steps.cons hStep (ih h)
    · contradiction

theorem Steps_append {s1 s2 s3 : State} {t1 t2 : List Label}
    (h1 : Steps s1 t1 s2) (h2 : Steps s2 t2 s3) : Steps s1 (t1 ++ t2) s3 := by
  induction h1 with
  | nil _ => exact h2
  | cons hStep _ ih => exact Steps.cons hStep (ih h2)

@[simp]
theorem commitEvents_cfg (s : State) (evs : List CommittedEvent) :
    (commitEvents s evs).cfg = s.cfg := rfl

theorem commitEvents_preserves_mat (s : State) (evs : List CommittedEvent)
    (hMat : s.mat = materialize s.cfg s.log) :
    (commitEvents s evs).mat = materialize (commitEvents s evs).cfg (commitEvents s evs).log := by
  unfold commitEvents materialize
  simp only [List.foldl_append]
  rw [hMat]
  rfl

theorem commitEvents_preserves_tags (s : State) (evs : List CommittedEvent)
    (hTag : ∀ p ∈ s.log, p.1 = eventStream p.2) :
    ∀ p ∈ (commitEvents s evs).log, p.1 = eventStream p.2 := by
  intro p hp
  simp only [commitEvents, List.mem_append, List.mem_map] at hp
  cases hp with
  | inl hOld => exact hTag p hOld
  | inr hNew =>
    obtain ⟨e, _, hEq⟩ := hNew
    subst hEq
    rfl

theorem step_eq_commitEvents {s s' : State} {lbl : Label}
    (h : step s lbl = some s') : ∃ evs : List CommittedEvent, s' = commitEvents s evs := by
  unfold step at h
  cases lbl with
  | lblEnrollPrincipal pNew initBind pkPrec sigSelf sponsor? =>
    simp only at h
    split at h <;> try contradiction
    split at h <;> try contradiction
    split at h <;> try contradiction
    injection h with hEq; exact ⟨_, hEq.symm⟩
  | lblAuthInit reqId p dVer iss sub extProof pkEph sigInit =>
    simp only at h
    split at h <;> try contradiction
    split at h <;> try contradiction
    split at h <;> try contradiction
    split at h <;> try contradiction
    split at h <;> try contradiction
    split at h <;> try contradiction
    injection h with hEq; exact ⟨_, hEq.symm⟩
  | lblAuthComplete p reqId tokNew sigEph =>
    simp only at h
    split at h <;> try contradiction
    split at h <;> try contradiction
    injection h with hEq; exact ⟨_, hEq.symm⟩
  | lblPrincipal p auth op =>
    cases auth <;> simp only at h
    all_goals
      repeat (first | contradiction | (injection h with hEq; exact ⟨_, hEq.symm⟩) | split at h)
  | lblDelegated a chain sess op =>
    simp only at h
    repeat (first | contradiction | (injection h with hEq; exact ⟨_, hEq.symm⟩) | split at h)
  | lblAgentRevoke a sess σ? targetLinkId =>
    simp only at h
    repeat (first | contradiction | (injection h with hEq; exact ⟨_, hEq.symm⟩) | split at h)
  | lblReactive evId a chainAct sess rop =>
    cases chainAct with
    | nil =>
      dsimp only at h
      repeat (first | contradiction | (injection h with hEq; exact ⟨_, hEq.symm⟩) | split at h)
    | cons firstId restAct =>
      dsimp only at h
      cases hFC : s.mat.findLinkCore firstId <;>
      (simp only [hFC] at h;
       repeat (first | contradiction | (injection h with hEq; exact ⟨_, hEq.symm⟩) | split at h))
  | lblArtifactOp invId mop =>
    simp only at h
    repeat (first | contradiction | (injection h with hEq; exact ⟨_, hEq.symm⟩) | split at h)
  | lblBoundary bev =>
    cases bev <;> simp only at h
    all_goals
      repeat (first | contradiction | (injection h with hEq; exact ⟨_, hEq.symm⟩) | split at h)

theorem step_preserves_cfg {s s' : State} {lbl : Label}
    (h : step s lbl = some s') : s'.cfg = s.cfg := by
  obtain ⟨evs, hEq⟩ := step_eq_commitEvents h
  subst hEq
  rfl

theorem Steps_preserves_cfg {s s' : State} {trace : List Label}
    (h : Steps s trace s') : s'.cfg = s.cfg := by
  induction h with
  | nil _ => rfl
  | cons hStep _ ih => exact ih.trans (step_preserves_cfg hStep)

/-! ## 5. Fuel Sum (`eFuel`) Accounting Lemmas -/

theorem sumAgentsFuel_erase_le (a : AgentId) (m : List (AgentId × AgentLocalState)) :
    sumAgentsFuel (mapErase a m) ≤ sumAgentsFuel m := by
  induction m with
  | nil => simp [mapErase, sumAgentsFuel]
  | cons hd tl ih =>
    cases hd with
    | mk a' ast =>
      unfold mapErase
      split <;> (simp only [sumAgentsFuel]; omega)

theorem sumAgentsFuel_lookup_erase (a : AgentId) (ast : AgentLocalState)
    (m : List (AgentId × AgentLocalState))
    (h : mapLookup a m = some ast) :
    sumAgentsFuel (mapErase a m) + ast.agentFuel ≤ sumAgentsFuel m := by
  induction m with
  | nil => simp [mapLookup] at h
  | cons hd tl ih =>
    cases hd with
    | mk a' ast' =>
      simp only [mapLookup] at h
      unfold mapErase
      split at h
      · rename_i hEq
        injection h with hAst
        subst hEq hAst
        simp only [↓reduceIte, sumAgentsFuel]
        have hLe := sumAgentsFuel_erase_le a tl
        omega
      · rename_i hNe
        simp only [hNe, ↓reduceIte, sumAgentsFuel]
        have hIh := ih h
        omega

@[simp]
theorem sumAgentsFuel_set (a : AgentId) (ast : AgentLocalState)
    (m : List (AgentId × AgentLocalState)) :
    sumAgentsFuel (mapSet a ast m) = ast.agentFuel + sumAgentsFuel (mapErase a m) := rfl

theorem sumFramesFuel_erase_le (id : InvId) (m : List (InvId × InvCtx)) :
    sumFramesFuel (mapErase id m) ≤ sumFramesFuel m := by
  induction m with
  | nil => simp [mapErase, sumFramesFuel]
  | cons hd tl ih =>
    cases hd with
    | mk id' ctx =>
      unfold mapErase
      split <;> (simp only [sumFramesFuel]; omega)

theorem sumFramesFuel_lookup_erase (id : InvId) (ctx : InvCtx)
    (m : List (InvId × InvCtx))
    (h : mapLookup id m = some ctx) :
    sumFramesFuel (mapErase id m) + ctx.frameFuel ≤ sumFramesFuel m := by
  induction m with
  | nil => simp [mapLookup] at h
  | cons hd tl ih =>
    cases hd with
    | mk id' ctx' =>
      simp only [mapLookup] at h
      unfold mapErase
      split at h
      · rename_i hEq
        injection h with hCtx
        subst hEq hCtx
        simp only [↓reduceIte, sumFramesFuel]
        have hLe := sumFramesFuel_erase_le id tl
        omega
      · rename_i hNe
        simp only [hNe, ↓reduceIte, sumFramesFuel]
        have hIh := ih h
        omega

@[simp]
theorem sumFramesFuel_set (id : InvId) (ctx : InvCtx) (m : List (InvId × InvCtx)) :
    sumFramesFuel (mapSet id ctx m) = ctx.frameFuel + sumFramesFuel (mapErase id m) := rfl

theorem sumScopesFrameFuel_erase_le (σ : ScopeId) (m : List (ScopeId × ScopeLocalState)) :
    sumScopesFrameFuel (mapErase σ m) ≤ sumScopesFrameFuel m := by
  induction m with
  | nil => simp [mapErase, sumScopesFrameFuel]
  | cons hd tl ih =>
    cases hd with
    | mk σ' sst =>
      unfold mapErase
      split <;> (simp only [sumScopesFrameFuel]; omega)

theorem sumScopesFrameFuel_lookup_erase (σ : ScopeId) (sst : ScopeLocalState)
    (m : List (ScopeId × ScopeLocalState))
    (h : mapLookup σ m = some sst) :
    sumScopesFrameFuel (mapErase σ m) + sumFramesFuel sst.invFrames ≤ sumScopesFrameFuel m := by
  induction m with
  | nil => simp [mapLookup] at h
  | cons hd tl ih =>
    cases hd with
    | mk σ' sst' =>
      simp only [mapLookup] at h
      unfold mapErase
      split at h
      · rename_i hEq
        injection h with hSst
        subst hEq hSst
        simp only [↓reduceIte, sumScopesFrameFuel]
        have hLe := sumScopesFrameFuel_erase_le σ tl
        omega
      · rename_i hNe
        simp only [hNe, ↓reduceIte, sumScopesFrameFuel]
        have hIh := ih h
        omega

@[simp]
theorem sumScopesFrameFuel_set (σ : ScopeId) (sst : ScopeLocalState)
    (m : List (ScopeId × ScopeLocalState)) :
    sumScopesFrameFuel (mapSet σ sst m) =
      sumFramesFuel sst.invFrames + sumScopesFrameFuel (mapErase σ m) := rfl

theorem sumStreamsFuel_erase_le (ℓ : LogId) (m : List (LogId × StreamState)) :
    sumStreamsFuel (mapErase ℓ m) ≤ sumStreamsFuel m := by
  induction m with
  | nil => simp [mapErase, sumStreamsFuel]
  | cons hd tl ih =>
    cases hd with
    | mk ℓ' st =>
      unfold mapErase
      split <;> (simp only [sumStreamsFuel]; omega)

theorem sumStreamsFuel_lookup_erase (ℓ : LogId) (st : StreamState)
    (m : List (LogId × StreamState))
    (h : mapLookup ℓ m = some st) :
    sumStreamsFuel (mapErase ℓ m) + streamFuel st ≤ sumStreamsFuel m := by
  induction m with
  | nil => simp [mapLookup] at h
  | cons hd tl ih =>
    cases hd with
    | mk ℓ' st' =>
      simp only [mapLookup] at h
      unfold mapErase
      split at h
      · rename_i hEq
        injection h with hSt
        subst hEq hSt
        simp only [↓reduceIte, sumStreamsFuel]
        have hLe := sumStreamsFuel_erase_le ℓ tl
        omega
      · rename_i hNe
        simp only [hNe, ↓reduceIte, sumStreamsFuel]
        have hIh := ih h
        omega

theorem sumStreamsFuel_sortedInsert (ℓ : LogId) (st : StreamState)
    (m : List (LogId × StreamState)) :
    sumStreamsFuel (streamSortedInsert ℓ st m) = streamFuel st + sumStreamsFuel m := by
  induction m with
  | nil => simp [streamSortedInsert, sumStreamsFuel]
  | cons hd tl ih =>
    cases hd with
    | mk ℓ' st' =>
      unfold streamSortedInsert
      split
      · simp [sumStreamsFuel]
      · simp only [sumStreamsFuel, ih]; omega

@[simp]
theorem sumStreamsFuel_streamMapSet (ℓ : LogId) (st : StreamState)
    (m : List (LogId × StreamState)) :
    sumStreamsFuel (streamMapSet ℓ st m) =
      streamFuel st + sumStreamsFuel (mapErase ℓ m) := by
  unfold streamMapSet
  exact sumStreamsFuel_sortedInsert ℓ st (mapErase ℓ m)

theorem streamFuel_initLocal_zero (cfg : Config) (ℓ : LogId) :
    streamFuel (initLocal cfg ℓ) = 0 := by
  unfold streamFuel initLocal
  simp only [sumAgentsFuel, Nat.zero_add]
  have hInitFrames : ∀ hl ow rl iv ivp ad deps,
      sumFramesFuel (mkInitialScopeState hl ow rl iv ivp ad deps).invFrames = 0 := by
    intro hl ow rl iv ivp ad deps
    unfold mkInitialScopeState
    split <;> rfl
  have hSet0 : ∀ (σ : ScopeId) (sst : ScopeLocalState) (m : List (ScopeId × ScopeLocalState)),
      sumFramesFuel sst.invFrames = 0 → sumScopesFrameFuel m = 0 →
      sumScopesFrameFuel (mapSet σ sst m) = 0 := by
    intro σ sst m h0 hm
    rw [sumScopesFrameFuel_set, h0, Nat.zero_add]
    have hLe := sumScopesFrameFuel_erase_le σ m
    omega
  have hs0 : sumScopesFrameFuel ([] : List (ScopeId × ScopeLocalState)) = 0 := rfl
  by_cases h1 : cfg.v0PrivLog == ℓ <;>
  by_cases h2 : cfg.v0ExpLog == ℓ <;>
  by_cases h3 : cfg.v0InbLog == ℓ <;>
  simp only [h1, h2, h3, Bool.false_eq_true, ↓reduceIte]
  all_goals
    repeat (apply hSet0 _ _ _ (hInitFrames _ _ _ _ _ _ _))
    exact hs0

theorem streamFuel_localAt_le_erase (cfg : Config) (M : MatState) (ℓ : LogId) :
    sumStreamsFuel (mapErase ℓ M.streams) + streamFuel (localAt cfg M ℓ) ≤ eFuel M := by
  unfold localAt eFuel
  cases hLook : mapLookup ℓ M.streams with
  | some st =>
    exact sumStreamsFuel_lookup_erase ℓ st M.streams hLook
  | none =>
    rw [streamFuel_initLocal_zero, Nat.add_zero]
    exact sumStreamsFuel_erase_le ℓ M.streams

/-! ## 6. Node/Scope Stream Placement & `WF` Preservation (`Reachable → WF`) -/

structure MatPlacementWF (cfg : Config) (M : MatState) : Prop where
  sorted : SortedStreams M.streams
  genesisPresent : ∀ ℓ ∈ genesisStreams cfg, mapLookup ℓ M.streams ≠ none
  nodeHome : ∀ ℓ st v nst, mapLookup ℓ M.streams = some st → mapLookup v st.nodes = some nst →
      nst.homeLog = ℓ ∧ nst.recoveryAnchors ≠ [] ∧
      (∃ stP sPriv, mapLookup sPriv.homeLog M.streams = some stP ∧
        mapLookup nst.privScope stP.scopes = some sPriv ∧ sPriv.owner = v ∧ sPriv.role = .priv) ∧
      (∃ stE sExp, mapLookup sExp.homeLog M.streams = some stE ∧
        mapLookup nst.expScope stE.scopes = some sExp ∧ sExp.owner = v ∧ sExp.role = .exp) ∧
      (∃ stI sInb, mapLookup sInb.homeLog M.streams = some stI ∧
        mapLookup nst.inbScope stI.scopes = some sInb ∧ sInb.owner = v ∧ sInb.role = .inb)
  nodeUnique : ∀ ℓ1 st1 ℓ2 st2 v n1 n2,
      mapLookup ℓ1 M.streams = some st1 → mapLookup v st1.nodes = some n1 →
      mapLookup ℓ2 M.streams = some st2 → mapLookup v st2.nodes = some n2 →
      ℓ1 = ℓ2
  scopeHome : ∀ ℓ st σ sst, mapLookup ℓ M.streams = some st → mapLookup σ st.scopes = some sst →
      sst.homeLog = ℓ
  scopeUnique : ∀ ℓ1 st1 ℓ2 st2 σ s1 s2,
      mapLookup ℓ1 M.streams = some st1 → mapLookup σ st1.scopes = some s1 →
      mapLookup ℓ2 M.streams = some st2 → mapLookup σ st2.scopes = some s2 →
      ℓ1 = ℓ2
  v0Present : ∃ st0 nst0, mapLookup nst0.homeLog M.streams = some st0 ∧
      mapLookup v0 st0.nodes = some nst0

theorem SortedStreams_mem_iff_lookup {ℓ : LogId} {st : StreamState}
    {m : List (LogId × StreamState)} (hS : SortedStreams m) :
    (ℓ, st) ∈ m ↔ mapLookup ℓ m = some st := by
  constructor
  · intro hMem
    induction hS with
    | nil => cases hMem
    | @cons k v rest hAll _ ih =>
      cases List.mem_cons.mp hMem with
      | inl hEq =>
        injection hEq with hk hv
        subst hk hv
        simp [mapLookup]
      | inr hTail =>
        have hNe : ℓ ≠ k := (LogId.lt_ne (hAll (ℓ, st) hTail)).symm
        simp [mapLookup, hNe, ih hTail]
  · exact mapLookup_some_mem

theorem nodeState_eq_of_placement {cfg : Config} {M : MatState} (hP : MatPlacementWF cfg M)
    {v : NodeId} {ℓ : LogId} {st : StreamState} {nst : NodeLocalState}
    (hL : mapLookup ℓ M.streams = some st)
    (hN : mapLookup v st.nodes = some nst) :
    M.nodeState v = some nst := by
  have hHome : nst.homeLog = ℓ := (hP.nodeHome ℓ st v nst hL hN).1
  have hMem : (ℓ, st) ∈ M.streams := (SortedStreams_mem_iff_lookup hP.sorted).mpr hL
  have hUniq : ∀ ℓ' st' n', (ℓ', st') ∈ M.streams → mapLookup v st'.nodes = some n' → ℓ' = ℓ ∧ st' = st := by
    intro ℓ' st' n' hMem' hN'
    have hL' := (SortedStreams_mem_iff_lookup hP.sorted).mp hMem'
    have hEqL := hP.nodeUnique ℓ' st' ℓ st v n' nst hL' hN' hL hN
    subst hEqL
    rw [hL] at hL'
    injection hL' with hSt
    exact ⟨rfl, hSt.symm⟩
  unfold MatState.nodeState
  revert hMem hUniq
  generalize M.streams = ms
  induction ms with
  | nil => intro hMem; cases hMem
  | cons hd tl ih =>
    cases hd with
    | mk ℓ' st' =>
      intro hMem hUniq
      unfold MatState.nodeState.go
      cases hLook : mapLookup v st'.nodes with
      | some n' =>
        obtain ⟨hL1, hS1⟩ := hUniq ℓ' st' n' (List.Mem.head tl) hLook
        subst hL1 hS1
        rw [hN] at hLook
        injection hLook with hN'
        subst hN'
        simp [hHome]
      | none =>
        cases List.mem_cons.mp hMem with
        | inl hEq =>
          injection hEq with h1 h2
          subst h1 h2
          rw [hN] at hLook
          contradiction
        | inr hTail =>
          apply ih hTail
          intro ℓ'' st'' n'' hm'' hn''
          exact hUniq ℓ'' st'' n'' (List.Mem.tail _ hm'') hn''

theorem scopeState_eq_of_placement {cfg : Config} {M : MatState} (hP : MatPlacementWF cfg M)
    {σ : ScopeId} {ℓ : LogId} {st : StreamState} {sst : ScopeLocalState}
    (hL : mapLookup ℓ M.streams = some st)
    (hS : mapLookup σ st.scopes = some sst) :
    M.scopeState σ = some sst := by
  have hHome : sst.homeLog = ℓ := hP.scopeHome ℓ st σ sst hL hS
  have hMem : (ℓ, st) ∈ M.streams := (SortedStreams_mem_iff_lookup hP.sorted).mpr hL
  have hUniq : ∀ ℓ' st' s', (ℓ', st') ∈ M.streams → mapLookup σ st'.scopes = some s' → ℓ' = ℓ ∧ st' = st := by
    intro ℓ' st' s' hMem' hS'
    have hL' := (SortedStreams_mem_iff_lookup hP.sorted).mp hMem'
    have hEqL := hP.scopeUnique ℓ' st' ℓ st σ s' sst hL' hS' hL hS
    subst hEqL
    rw [hL] at hL'
    injection hL' with hSt
    exact ⟨rfl, hSt.symm⟩
  unfold MatState.scopeState
  revert hMem hUniq
  generalize M.streams = ms
  induction ms with
  | nil => intro hMem; cases hMem
  | cons hd tl ih =>
    cases hd with
    | mk ℓ' st' =>
      intro hMem hUniq
      unfold MatState.scopeState.go
      cases hLook : mapLookup σ st'.scopes with
      | some s' =>
        obtain ⟨hL1, hS1⟩ := hUniq ℓ' st' s' (List.Mem.head tl) hLook
        subst hL1 hS1
        rw [hS] at hLook
        injection hLook with hS'
        subst hS'
        simp [hHome]
      | none =>
        cases List.mem_cons.mp hMem with
        | inl hEq =>
          injection hEq with h1 h2
          subst h1 h2
          rw [hS] at hLook
          contradiction
        | inr hTail =>
          apply ih hTail
          intro ℓ'' st'' s'' hm'' hs''
          exact hUniq ℓ'' st'' s'' (List.Mem.tail _ hm'') hs''

theorem mapLookup_some_of_mem_pairs {κ ν : Type} [DecidableEq κ] {p : κ × ν} {m : List (κ × ν)}
    (h : p ∈ m) : ∃ v, mapLookup p.1 m = some v := by
  induction m with
  | nil => cases h
  | cons hd tl ih =>
    cases hd with
    | mk k' v' =>
      simp only [mapLookup]
      by_cases hEq : p.1 = k'
      · simp [hEq]
      · simp only [hEq, ↓reduceIte]
        cases List.mem_cons.mp h with
        | inl hP => subst hP; exfalso; exact hEq rfl
        | inr hTl => exact ih hTl

theorem activeNodes_iff_lookup {cfg : Config} {M : MatState} (hP : MatPlacementWF cfg M) (v : NodeId) :
    v ∈ M.activeNodes ↔ ∃ ℓ st nst, mapLookup ℓ M.streams = some st ∧ mapLookup v st.nodes = some nst := by
  unfold MatState.activeNodes MatState.allNodes
  rw [mem_dedup]
  constructor
  · intro hMem
    rw [List.mem_map] at hMem
    obtain ⟨⟨v', nst'⟩, hFlat, hEq⟩ := hMem
    simp only at hEq
    subst hEq
    rw [List.mem_flatMap] at hFlat
    obtain ⟨⟨ℓ, st⟩, hStreamMem, hNodeMem⟩ := hFlat
    have hL := (SortedStreams_mem_iff_lookup hP.sorted).mp hStreamMem
    obtain ⟨nst, hLookN⟩ := mapLookup_some_of_mem_pairs hNodeMem
    exact ⟨ℓ, st, nst, hL, hLookN⟩
  · intro ⟨ℓ, st, nst, hL, hN⟩
    rw [List.mem_map]
    refine ⟨(v, nst), ?_, rfl⟩
    rw [List.mem_flatMap]
    exact ⟨(ℓ, st), (SortedStreams_mem_iff_lookup hP.sorted).mpr hL, mapLookup_some_mem hN⟩

theorem activeScopes_iff_lookup {cfg : Config} {M : MatState} (hP : MatPlacementWF cfg M) (σ : ScopeId) :
    σ ∈ M.activeScopes ↔ ∃ ℓ st sst, mapLookup ℓ M.streams = some st ∧ mapLookup σ st.scopes = some sst := by
  unfold MatState.activeScopes MatState.allScopes
  rw [mem_dedup]
  constructor
  · intro hMem
    rw [List.mem_map] at hMem
    obtain ⟨⟨σ', sst'⟩, hFlat, hEq⟩ := hMem
    simp only at hEq
    subst hEq
    rw [List.mem_flatMap] at hFlat
    obtain ⟨⟨ℓ, st⟩, hStreamMem, hScMem⟩ := hFlat
    have hL := (SortedStreams_mem_iff_lookup hP.sorted).mp hStreamMem
    obtain ⟨sst, hLookS⟩ := mapLookup_some_of_mem_pairs hScMem
    exact ⟨ℓ, st, sst, hL, hLookS⟩
  · intro ⟨ℓ, st, sst, hL, hS⟩
    rw [List.mem_map]
    refine ⟨(σ, sst), ?_, rfl⟩
    rw [List.mem_flatMap]
    exact ⟨(ℓ, st), (SortedStreams_mem_iff_lookup hP.sorted).mpr hL, mapLookup_some_mem hS⟩

theorem WF_of_Placement (s : State)
    (hValid : s.cfg.valid = true)
    (hMat : s.mat = materialize s.cfg s.log)
    (hTag : ∀ p ∈ s.log, p.1 = eventStream p.2)
    (hP : MatPlacementWF s.cfg s.mat) : WF s := by
  refine ⟨hValid, hMat, hTag, ?_, ?_⟩
  · obtain ⟨st0, nst0, hL0, hN0⟩ := hP.v0Present
    exact (activeNodes_iff_lookup hP v0).mpr ⟨nst0.homeLog, st0, nst0, hL0, hN0⟩
  · intro v hv
    obtain ⟨ℓ, st, nst, hL, hN⟩ := (activeNodes_iff_lookup hP v).mp hv
    obtain ⟨hHome, hAnc, ⟨stP, sPriv, hLP, hSP, hOwP, hRlP⟩,
                         ⟨stE, sExp, hLE, hSE, hOwE, hRlE⟩,
                         ⟨stI, sInb, hLI, hSI, hOwI, hRlI⟩⟩ := hP.nodeHome ℓ st v nst hL hN
    refine ⟨nst, nodeState_eq_of_placement hP hL hN, hAnc, ?_, ?_, ?_, ?_⟩
    · rw [hHome, hL]; intro hC; cases hC
    · exact ⟨sPriv, scopeState_eq_of_placement hP hLP hSP, hOwP, hRlP⟩
    · exact ⟨sExp, scopeState_eq_of_placement hP hLE hSE, hOwE, hRlE⟩
    · exact ⟨sInb, scopeState_eq_of_placement hP hLI hSI, hOwI, hRlI⟩

def IsNonInitWellFormedEvent (ev : CommittedEvent) : Prop :=
  (∀ s v nst, ev ≠ .evInitNode s v nst) ∧
  (∀ s σ sst, ev ≠ .evInitScope s σ sst) ∧
  (∀ s v anchors, ev = .evRotateAnchors s v anchors → anchors ≠ [])

theorem bumpScopeEpoch_meta (sst : ScopeLocalState) :
    (bumpScopeEpoch sst).homeLog = sst.homeLog ∧
    (bumpScopeEpoch sst).owner = sst.owner ∧
    (bumpScopeEpoch sst).role = sst.role := by
  by_cases hR : sst.role == .exp <;> simp [bumpScopeEpoch, hR]

theorem applyPolicyPatch_meta (sst : ScopeLocalState) (patch : PolicyPatch) :
    (applyPolicyPatch sst patch).homeLog = sst.homeLog ∧
    (applyPolicyPatch sst patch).owner = sst.owner ∧
    (applyPolicyPatch sst patch).role = sst.role := by
  unfold applyPolicyPatch
  cases patch with
  | setVis newVisRaw histMode =>
    simp only
    cases newVisRaw.norm.extraReaders <;> exact bumpScopeEpoch_meta _
  | revokeAclGrant grantee =>
    simp only
    cases mapLookup grantee sst.aclGrants <;> exact bumpScopeEpoch_meta _
  | _ => exact bumpScopeEpoch_meta _

theorem applyLocal_nonInit_nodes (cfg : Config) (ℓ : LogId) (st : StreamState) (ev : CommittedEvent)
    (hEv : IsNonInitWellFormedEvent ev) (v : NodeId) :
    (∃ nst, mapLookup v st.nodes = some nst ∧
      ∃ nst', mapLookup v (applyLocal cfg ℓ st ev).nodes = some nst' ∧
        nst'.homeLog = nst.homeLog ∧ nst'.privScope = nst.privScope ∧
        nst'.expScope = nst.expScope ∧ nst'.inbScope = nst.inbScope ∧
        (nst.recoveryAnchors ≠ [] → nst'.recoveryAnchors ≠ [])) ∨
    (mapLookup v st.nodes = none ∧ mapLookup v (applyLocal cfg ℓ st ev).nodes = none) := by
  rcases hEv with ⟨hNoNode, hNoScope, hRot⟩
  have hUnchanged : ∀ (nodes' : List (NodeId × NodeLocalState)),
      nodes' = st.nodes →
      (∃ nst, mapLookup v st.nodes = some nst ∧
        ∃ nst', mapLookup v nodes' = some nst' ∧
          nst'.homeLog = nst.homeLog ∧ nst'.privScope = nst.privScope ∧
          nst'.expScope = nst.expScope ∧ nst'.inbScope = nst.inbScope ∧
          (nst.recoveryAnchors ≠ [] → nst'.recoveryAnchors ≠ [])) ∨
      (mapLookup v st.nodes = none ∧ mapLookup v nodes' = none) := by
    intro nodes' hEq
    rw [hEq]
    cases mapLookup v st.nodes with
    | some nst => exact Or.inl ⟨nst, rfl, nst, rfl, rfl, rfl, rfl, rfl, id⟩
    | none => exact Or.inr ⟨rfl, rfl⟩
  unfold applyLocal
  by_cases hStream : (eventStream ev != ℓ) = true
  · simp only [hStream, ↓reduceIte]
    exact hUnchanged st.nodes rfl
  · have hStreamF : (eventStream ev != ℓ) = false := Bool.eq_false_iff.mpr hStream
    simp only [hStreamF, Bool.false_eq_true, ↓reduceIte]
    cases ev with
    | evInitNode s v' nst' => exfalso; exact hNoNode s v' nst' rfl
    | evInitScope s σ' sst' => exfalso; exact hNoScope s σ' sst' rfl
    | evIncRecoveryEpoch s vT =>
      simp only
      cases hVT : mapLookup vT st.nodes with
      | none => exact hUnchanged st.nodes rfl
      | some nstT =>
        by_cases hEq : v = vT
        · subst hEq
          rw [hVT]
          exact Or.inl ⟨nstT, rfl, { nstT with recoveryEpoch := nstT.recoveryEpoch + 1 },
            mapLookup_set_self v _ st.nodes, rfl, rfl, rfl, rfl, id⟩
        · rw [mapLookup_set_ne hEq]
          exact hUnchanged st.nodes rfl
    | evRotateAnchors s vT newAnchors =>
      have hNonEmpty : newAnchors ≠ [] := hRot s vT newAnchors rfl
      simp only
      cases hVT : mapLookup vT st.nodes with
      | none => exact hUnchanged st.nodes rfl
      | some nstT =>
        by_cases hEq : v = vT
        · subst hEq
          rw [hVT]
          exact Or.inl ⟨nstT, rfl, { nstT with recoveryAnchors := newAnchors },
            mapLookup_set_self v _ st.nodes, rfl, rfl, rfl, rfl, fun _ => hNonEmpty⟩
        · rw [mapLookup_set_ne hEq]
          exact hUnchanged st.nodes rfl
    | _ =>
      simp only
      apply hUnchanged
      repeat (first | rfl | split)

theorem applyLocal_nonInit_scopes (cfg : Config) (ℓ : LogId) (st : StreamState) (ev : CommittedEvent)
    (hEv : IsNonInitWellFormedEvent ev) (σ : ScopeId) :
    (∃ sst, mapLookup σ st.scopes = some sst ∧
      ∃ sst', mapLookup σ (applyLocal cfg ℓ st ev).scopes = some sst' ∧
        sst'.homeLog = sst.homeLog ∧ sst'.owner = sst.owner ∧ sst'.role = sst.role) ∨
    (mapLookup σ st.scopes = none ∧ mapLookup σ (applyLocal cfg ℓ st ev).scopes = none) := by
  rcases hEv with ⟨hNoNode, hNoScope, _⟩
  have hPreserveSet : ∀ (σT : ScopeId) (sstT sstNew : ScopeLocalState),
      mapLookup σT st.scopes = some sstT →
      sstNew.homeLog = sstT.homeLog → sstNew.owner = sstT.owner → sstNew.role = sstT.role →
      (∃ sst, mapLookup σ st.scopes = some sst ∧
        ∃ sst', mapLookup σ (mapSet σT sstNew st.scopes) = some sst' ∧
          sst'.homeLog = sst.homeLog ∧ sst'.owner = sst.owner ∧ sst'.role = sst.role) ∨
      (mapLookup σ st.scopes = none ∧ mapLookup σ (mapSet σT sstNew st.scopes) = none) := by
    intro σT sstT sstNew hLookT hH hO hR
    by_cases hEq : σ = σT
    · subst hEq
      rw [hLookT]
      exact Or.inl ⟨sstT, rfl, sstNew, mapLookup_set_self σ sstNew st.scopes, hH, hO, hR⟩
    · rw [mapLookup_set_ne hEq]
      cases mapLookup σ st.scopes with
      | some sst => exact Or.inl ⟨sst, rfl, sst, rfl, rfl, rfl, rfl⟩
      | none => exact Or.inr ⟨rfl, rfl⟩
  have hUnchanged : ∀ (scopes' : List (ScopeId × ScopeLocalState)),
      scopes' = st.scopes →
      (∃ sst, mapLookup σ st.scopes = some sst ∧
        ∃ sst', mapLookup σ scopes' = some sst' ∧
          sst'.homeLog = sst.homeLog ∧ sst'.owner = sst.owner ∧ sst'.role = sst.role) ∨
      (mapLookup σ st.scopes = none ∧ mapLookup σ scopes' = none) := by
    intro scopes' hEqS
    rw [hEqS]
    cases mapLookup σ st.scopes with
    | some sst => exact Or.inl ⟨sst, rfl, sst, rfl, rfl, rfl, rfl⟩
    | none => exact Or.inr ⟨rfl, rfl⟩
  unfold applyLocal
  by_cases hStream : (eventStream ev != ℓ) = true
  · simp only [hStream, ↓reduceIte]
    exact hUnchanged st.scopes rfl
  · have hStreamF : (eventStream ev != ℓ) = false := Bool.eq_false_iff.mpr hStream
    simp only [hStreamF, Bool.false_eq_true, ↓reduceIte]
    cases ev with
    | evInitNode s v' nst' => exfalso; exact hNoNode s v' nst' rfl
    | evInitScope s σ' sst' => exfalso; exact hNoScope s σ' sst' rfl
    | evRecoverScope s σT newAdmins resetVis =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        simp only [hT]
        apply hPreserveSet σT sstT _ hT
        · have hb := bumpScopeEpoch_meta (if resetVis then { sstT with admins := dedup newAdmins, vis := sstT.initDefaultVis, visPubEpoch := sstT.initDefaultVisPub, visReaderEpoch := [] } else { sstT with admins := dedup newAdmins })
          rw [hb.1]; split <;> rfl
        · have hb := bumpScopeEpoch_meta (if resetVis then { sstT with admins := dedup newAdmins, vis := sstT.initDefaultVis, visPubEpoch := sstT.initDefaultVisPub, visReaderEpoch := [] } else { sstT with admins := dedup newAdmins })
          rw [hb.2.1]; split <;> rfl
        · have hb := bumpScopeEpoch_meta (if resetVis then { sstT with admins := dedup newAdmins, vis := sstT.initDefaultVis, visPubEpoch := sstT.initDefaultVisPub, visReaderEpoch := [] } else { sstT with admins := dedup newAdmins })
          rw [hb.2.2]; split <;> rfl
    | evDataWrite s σT k val =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        simp only [hT]
        have hb := bumpScopeEpoch_meta { sstT with data := mapSet k (val, sstT.scopeEpoch + 1) sstT.data }
        exact hPreserveSet σT sstT _ hT hb.1 hb.2.1 hb.2.2
    | evStoreArtifact s σT d art =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        simp only [hT]
        have hb := bumpScopeEpoch_meta { sstT with scopeArtifacts := mapSet d (art, sstT.scopeEpoch + 1) sstT.scopeArtifacts }
        exact hPreserveSet σT sstT _ hT hb.1 hb.2.1 hb.2.2
    | evSetOverlay s σT k cell art? =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        cases art? with
        | none =>
          simp only [hT]
          have hb := bumpScopeEpoch_meta { sstT with ov := mapSet k (cell, sstT.scopeEpoch + 1) sstT.ov }
          exact hPreserveSet σT sstT _ hT hb.1 hb.2.1 hb.2.2
        | some da =>
          cases da with | mk d art =>
          simp only [hT]
          have hb := bumpScopeEpoch_meta { sstT with ov := mapSet k (cell, sstT.scopeEpoch + 1) sstT.ov, scopeArtifacts := mapSet d (art, sstT.scopeEpoch + 1) sstT.scopeArtifacts }
          exact hPreserveSet σT sstT _ hT hb.1 hb.2.1 hb.2.2
    | evUnoverride s σT k =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        simp only [hT]
        have hb := bumpScopeEpoch_meta { sstT with ov := mapSet k (.inherit, sstT.scopeEpoch + 1) sstT.ov }
        exact hPreserveSet σT sstT _ hT hb.1 hb.2.1 hb.2.2
    | evPublishChannel s σT ch cursor =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        simp only [hT]
        have hb := bumpScopeEpoch_meta { sstT with chanCursor := mapSet ch cursor sstT.chanCursor }
        exact hPreserveSet σT sstT _ hT hb.1 hb.2.1 hb.2.2
    | evSetDeps s σT newDeps =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        simp only [hT]
        have hb := bumpScopeEpoch_meta { sstT with deps := newDeps }
        exact hPreserveSet σT sstT _ hT hb.1 hb.2.1 hb.2.2
    | evManagePolicy s σT patch =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        simp only [hT]
        have hb := applyPolicyPatch_meta sstT patch
        exact hPreserveSet σT sstT _ hT hb.1 hb.2.1 hb.2.2
    | evScopeLinkSlice s σT _ _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT => simp only [hT]; exact hPreserveSet σT sstT _ hT rfl rfl rfl
    | evScopeLinkRevoke s σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        simp only [hT]
        exact hPreserveSet σT sstT _ hT rfl rfl rfl
    | evInboundSubmitted s σT qs rid inb =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        simp only [hT]
        have hb := bumpScopeEpoch_meta { sstT with inbox := mapSet (qs, rid) inb sstT.inbox }
        exact hPreserveSet σT sstT _ hT hb.1 hb.2.1 hb.2.2
    | evInboundClarified s σT qs rid nrp np =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        cases hI : mapLookup (qs, rid) sstT.inbox with
        | none => simp only [hT, hI]; exact hUnchanged st.scopes rfl
        | some r0 =>
          simp only [hT, hI]
          have hb := bumpScopeEpoch_meta { sstT with inbox := mapSet (qs, rid) { r0 with reqPrims := dedup nrp, payload := np } sstT.inbox }
          exact hPreserveSet σT sstT _ hT hb.1 hb.2.1 hb.2.2
    | evInboundTriaged s σT qs rid ent =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        cases hI : mapLookup (qs, rid) sstT.inbox with
        | none => simp only [hT, hI]; exact hUnchanged st.scopes rfl
        | some r0 =>
          simp only [hT, hI]
          have hb := bumpScopeEpoch_meta { sstT with inbox := mapSet (qs, rid) { r0 with isOpen := if ent.closedAsk then false else r0.isOpen, replies := r0.replies ++ [ent] } sstT.inbox }
          exact hPreserveSet σT sstT _ hT hb.1 hb.2.1 hb.2.2
    | evProposePromo s σT _ _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT => simp only [hT]; exact hPreserveSet σT sstT _ hT rfl rfl rfl
    | evRecordPromoCheck s σT pid _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        cases hP : mapLookup pid sstT.proposals with
        | none => simp only [hT, hP]; exact hUnchanged st.scopes rfl
        | some _ => simp only [hT, hP]; exact hPreserveSet σT sstT _ hT rfl rfl rfl
    | evApprovePromo s σT pid _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        cases hP : mapLookup pid sstT.proposals with
        | none => simp only [hT, hP]; exact hUnchanged st.scopes rfl
        | some _ => simp only [hT, hP]; exact hPreserveSet σT sstT _ hT rfl rfl rfl
    | evCommitPromo s σT pid bnd ac ke =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        cases hP : mapLookup pid sstT.proposals with
        | none =>
          simp only [hT, hP]
          have hb := bumpScopeEpoch_meta
            { sstT with
              scopeArtifacts := ac.foldr (fun (d, art) acc => mapSet d (art, sstT.scopeEpoch + 1) acc) sstT.scopeArtifacts
              ov := bnd.foldr (fun (k, d) acc => mapSet k (.localValue d, sstT.scopeEpoch + 1) acc) sstT.ov
              anchoredClosure := ke.foldr (fun (k, d) acc => mapSet k (d, sstT.scopeEpoch + 1) acc) sstT.anchoredClosure }
          exact hPreserveSet σT sstT _ hT hb.1 hb.2.1 hb.2.2
        | some prop =>
          simp only [hT, hP]
          have hb := bumpScopeEpoch_meta
            { sstT with
              proposals := mapSet pid { prop with committed := true } sstT.proposals
              scopeArtifacts := ac.foldr (fun (d, art) acc => mapSet d (art, sstT.scopeEpoch + 1) acc) sstT.scopeArtifacts
              ov := bnd.foldr (fun (k, d) acc => mapSet k (.localValue d, sstT.scopeEpoch + 1) acc) sstT.ov
              anchoredClosure := ke.foldr (fun (k, d) acc => mapSet k (d, sstT.scopeEpoch + 1) acc) sstT.anchoredClosure }
          exact hPreserveSet σT sstT _ hT hb.1 hb.2.1 hb.2.2
    | evSubscribeWatch s σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT => simp only [hT]; exact hPreserveSet σT sstT _ hT rfl rfl rfl
    | evUnsubscribeWatch s σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT => simp only [hT]; exact hPreserveSet σT sstT _ hT rfl rfl rfl
    | evWatchEmitted s σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT => simp only [hT]; exact hPreserveSet σT sstT _ hT rfl rfl rfl
    | evWatchConsumed s σT wid =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT => simp only [hT]; exact hPreserveSet σT sstT _ hT rfl rfl rfl
    | evOpenFrame s σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT => simp only [hT]; exact hPreserveSet σT sstT _ hT rfl rfl rfl
    | evFrameStep s σT iid _ _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        cases hF : mapLookup iid sstT.invFrames with
        | none => simp only [hT, hF]; exact hUnchanged st.scopes rfl
        | some _ => simp only [hT, hF]; exact hPreserveSet σT sstT _ hT rfl rfl rfl
    | evCloseFrame s σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT => simp only [hT]; exact hPreserveSet σT sstT _ hT rfl rfl rfl
    | evScopeBoundaryReq s σT _ =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT => simp only [hT]; exact hPreserveSet σT sstT _ hT rfl rfl rfl
    | evScopeBoundaryObs s σT rid pay =>
      cases hT : mapLookup σT st.scopes with
      | none => simp only [hT]; exact hUnchanged st.scopes rfl
      | some sstT =>
        cases hB : mapLookup rid sstT.boundaryReqs with
        | none => simp only [hT, hB]; exact hUnchanged st.scopes rfl
        | some req =>
          simp only [hT, hB]
          have hb := bumpScopeEpoch_meta
            { sstT with
              boundaryReqs := mapSet rid { req with fulfilled := true, outcome? := some pay } sstT.boundaryReqs
              boundaryObs := mapSet rid (pay, sstT.scopeEpoch + 1) sstT.boundaryObs }
          exact hPreserveSet σT sstT _ hT hb.1 hb.2.1 hb.2.2
    | _ =>
      simp only
      apply hUnchanged
      repeat (first | rfl | split)

theorem initLocal_outside_genesis (cfg : Config) {ℓ : LogId}
    (hNot : ℓ ∉ genesisStreams cfg) :
    (initLocal cfg ℓ).nodes = [] ∧ (initLocal cfg ℓ).scopes = [] := by
  have hNotMem : ∀ x ∈ [bndLog, cfg.v0NodeLog, cfg.v0PrivLog, cfg.v0ExpLog, cfg.v0InbLog], x ≠ ℓ := by
    intro x hx hEq
    subst hEq
    apply hNot
    unfold genesisStreams
    rw [mem_dedup, List.mem_append]
    exact Or.inl hx
  have h1 : (cfg.v0NodeLog == ℓ) = false :=
    beq_eq_false_iff_ne.mpr (hNotMem cfg.v0NodeLog (by simp))
  have h2 : (cfg.v0PrivLog == ℓ) = false :=
    beq_eq_false_iff_ne.mpr (hNotMem cfg.v0PrivLog (by simp))
  have h3 : (cfg.v0ExpLog == ℓ) = false :=
    beq_eq_false_iff_ne.mpr (hNotMem cfg.v0ExpLog (by simp))
  have h4 : (cfg.v0InbLog == ℓ) = false :=
    beq_eq_false_iff_ne.mpr (hNotMem cfg.v0InbLog (by simp))
  unfold initLocal
  simp [h1, h2, h3, h4]

theorem localAt_nodes_eq {cfg : Config} {M : MatState} (hP : MatPlacementWF cfg M)
    (ℓ : LogId) (v : NodeId) :
    mapLookup v (localAt cfg M ℓ).nodes =
      match mapLookup ℓ M.streams with
      | some st => mapLookup v st.nodes
      | none => none := by
  unfold localAt
  cases hLook : mapLookup ℓ M.streams with
  | some st => rfl
  | none =>
    have hNotGen : ℓ ∉ genesisStreams cfg := fun hG => (hP.genesisPresent ℓ hG) hLook
    rw [(initLocal_outside_genesis cfg hNotGen).1]
    rfl

theorem localAt_scopes_eq {cfg : Config} {M : MatState} (hP : MatPlacementWF cfg M)
    (ℓ : LogId) (σ : ScopeId) :
    mapLookup σ (localAt cfg M ℓ).scopes =
      match mapLookup ℓ M.streams with
      | some st => mapLookup σ st.scopes
      | none => none := by
  unfold localAt
  cases hLook : mapLookup ℓ M.streams with
  | some st => rfl
  | none =>
    have hNotGen : ℓ ∉ genesisStreams cfg := fun hG => (hP.genesisPresent ℓ hG) hLook
    rw [(initLocal_outside_genesis cfg hNotGen).2]
    rfl

theorem applyGlobal_nonInit_preserves_placement (cfg : Config) (M : MatState) (ev : CommittedEvent)
    (hP : MatPlacementWF cfg M) (hEv : IsNonInitWellFormedEvent ev) :
    MatPlacementWF cfg (applyGlobal cfg M (eventStream ev, ev)) := by
  let ℓ0 := eventStream ev
  let cur := localAt cfg M ℓ0
  let next := applyLocal cfg ℓ0 cur ev
  have hAppEq : applyGlobal cfg M (ℓ0, ev) = { streams := streamMapSet ℓ0 next M.streams } := rfl
  rw [hAppEq]
  have hNodePres : ∀ ℓ st v nst,
      mapLookup ℓ M.streams = some st → mapLookup v st.nodes = some nst →
      ∃ st' nst', mapLookup ℓ (streamMapSet ℓ0 next M.streams) = some st' ∧
        mapLookup v st'.nodes = some nst' ∧
        nst'.homeLog = nst.homeLog ∧ nst'.privScope = nst.privScope ∧
        nst'.expScope = nst.expScope ∧ nst'.inbScope = nst.inbScope ∧
        (nst.recoveryAnchors ≠ [] → nst'.recoveryAnchors ≠ []) := by
    intro ℓ st v nst hL hN
    by_cases hEq : ℓ = ℓ0
    · subst hEq
      have hCurN : mapLookup v cur.nodes = some nst := by
        dsimp only [cur]
        rw [localAt_nodes_eq hP ℓ0 v, hL]
        exact hN
      cases applyLocal_nonInit_nodes cfg ℓ0 cur ev hEv v with
      | inl hSome =>
        obtain ⟨nst0, hC0, nst', hN', hH, hPr, hEx, hIn, hAnc⟩ := hSome
        rw [hCurN] at hC0
        injection hC0 with hNstEq
        subst hNstEq
        exact ⟨next, nst', mapLookup_streamMapSet_self ℓ0 next M.streams, hN', hH, hPr, hEx, hIn, hAnc⟩
      | inr hNone =>
        rw [hCurN] at hNone
        cases hNone.1
    · rw [mapLookup_streamMapSet_ne hEq]
      exact ⟨st, nst, hL, hN, rfl, rfl, rfl, rfl, id⟩
  have hNodeRev : ∀ ℓ st' v nst',
      mapLookup ℓ (streamMapSet ℓ0 next M.streams) = some st' → mapLookup v st'.nodes = some nst' →
      ∃ st nst, mapLookup ℓ M.streams = some st ∧ mapLookup v st.nodes = some nst ∧
        nst'.homeLog = nst.homeLog ∧ nst'.privScope = nst.privScope ∧
        nst'.expScope = nst.expScope ∧ nst'.inbScope = nst.inbScope ∧
        (nst.recoveryAnchors ≠ [] → nst'.recoveryAnchors ≠ []) := by
    intro ℓ st' v nst' hL' hN'
    by_cases hEq : ℓ = ℓ0
    · subst hEq
      rw [mapLookup_streamMapSet_self] at hL'
      injection hL' with hStEq
      subst hStEq
      cases applyLocal_nonInit_nodes cfg ℓ0 cur ev hEv v with
      | inl hSome =>
        obtain ⟨nst, hCurN, nst2, hN2, hH, hPr, hEx, hIn, hAnc⟩ := hSome
        rw [hN'] at hN2
        injection hN2 with hEq2
        subst hEq2
        have hCurEq := localAt_nodes_eq hP ℓ0 v
        dsimp only [cur] at hCurN
        rw [hCurEq] at hCurN
        cases hLM : mapLookup ℓ0 M.streams with
        | none => rw [hLM] at hCurN; cases hCurN
        | some st =>
          rw [hLM] at hCurN
          exact ⟨st, nst, rfl, hCurN, hH, hPr, hEx, hIn, hAnc⟩
      | inr hNone =>
        rw [hN'] at hNone
        cases hNone.2
    · rw [mapLookup_streamMapSet_ne hEq] at hL'
      exact ⟨st', nst', hL', hN', rfl, rfl, rfl, rfl, id⟩
  have hScopePres : ∀ ℓ st σ sst,
      mapLookup ℓ M.streams = some st → mapLookup σ st.scopes = some sst →
      ∃ st' sst', mapLookup ℓ (streamMapSet ℓ0 next M.streams) = some st' ∧
        mapLookup σ st'.scopes = some sst' ∧
        sst'.homeLog = sst.homeLog ∧ sst'.owner = sst.owner ∧ sst'.role = sst.role := by
    intro ℓ st σ sst hL hS
    by_cases hEq : ℓ = ℓ0
    · subst hEq
      have hCurS : mapLookup σ cur.scopes = some sst := by
        dsimp only [cur]
        rw [localAt_scopes_eq hP ℓ0 σ, hL]
        exact hS
      cases applyLocal_nonInit_scopes cfg ℓ0 cur ev hEv σ with
      | inl hSome =>
        obtain ⟨sst0, hC0, sst', hS', hH, hOw, hRl⟩ := hSome
        rw [hCurS] at hC0
        injection hC0 with hSstEq
        subst hSstEq
        exact ⟨next, sst', mapLookup_streamMapSet_self ℓ0 next M.streams, hS', hH, hOw, hRl⟩
      | inr hNone =>
        rw [hCurS] at hNone
        cases hNone.1
    · rw [mapLookup_streamMapSet_ne hEq]
      exact ⟨st, sst, hL, hS, rfl, rfl, rfl⟩
  have hScopeRev : ∀ ℓ st' σ sst',
      mapLookup ℓ (streamMapSet ℓ0 next M.streams) = some st' → mapLookup σ st'.scopes = some sst' →
      ∃ st sst, mapLookup ℓ M.streams = some st ∧ mapLookup σ st.scopes = some sst ∧
        sst'.homeLog = sst.homeLog ∧ sst'.owner = sst.owner ∧ sst'.role = sst.role := by
    intro ℓ st' σ sst' hL' hS'
    by_cases hEq : ℓ = ℓ0
    · subst hEq
      rw [mapLookup_streamMapSet_self] at hL'
      injection hL' with hStEq
      subst hStEq
      cases applyLocal_nonInit_scopes cfg ℓ0 cur ev hEv σ with
      | inl hSome =>
        obtain ⟨sst, hCurS, sst2, hS2, hH, hOw, hRl⟩ := hSome
        rw [hS'] at hS2
        injection hS2 with hEq2
        subst hEq2
        have hCurEq := localAt_scopes_eq hP ℓ0 σ
        dsimp only [cur] at hCurS
        rw [hCurEq] at hCurS
        cases hLM : mapLookup ℓ0 M.streams with
        | none => rw [hLM] at hCurS; cases hCurS
        | some st =>
          rw [hLM] at hCurS
          exact ⟨st, sst, rfl, hCurS, hH, hOw, hRl⟩
      | inr hNone =>
        rw [hS'] at hNone
        cases hNone.2
    · rw [mapLookup_streamMapSet_ne hEq] at hL'
      exact ⟨st', sst', hL', hS', rfl, rfl, rfl⟩
  refine
    { sorted := SortedStreams_streamMapSet ℓ0 next hP.sorted
      genesisPresent := ?_
      nodeHome := ?_
      nodeUnique := ?_
      scopeHome := ?_
      scopeUnique := ?_
      v0Present := ?_ }
  · intro ℓ hGen
    by_cases hEq : ℓ = ℓ0
    · subst hEq; simp
    · rw [mapLookup_streamMapSet_ne hEq]; exact hP.genesisPresent ℓ hGen
  · intro ℓ st' v nst' hL' hN'
    obtain ⟨st, nst, hL, hN, hH, hPr, hEx, hIn, hAncImp⟩ := hNodeRev ℓ st' v nst' hL' hN'
    obtain ⟨hHome0, hAnc0, ⟨stP, sPriv, hLP, hSP, hOwP, hRlP⟩,
                           ⟨stE, sExp, hLE, hSE, hOwE, hRlE⟩,
                           ⟨stI, sInb, hLI, hSI, hOwI, hRlI⟩⟩ := hP.nodeHome ℓ st v nst hL hN
    obtain ⟨stP', sPriv', hLP', hSP', hHP, hOP, hRP⟩ := hScopePres sPriv.homeLog stP nst.privScope sPriv hLP hSP
    obtain ⟨stE', sExp', hLE', hSE', hHE, hOE, hRE⟩ := hScopePres sExp.homeLog stE nst.expScope sExp hLE hSE
    obtain ⟨stI', sInb', hLI', hSI', hHI, hOI, hRI⟩ := hScopePres sInb.homeLog stI nst.inbScope sInb hLI hSI
    refine ⟨hH.trans hHome0, hAncImp hAnc0, ?_, ?_, ?_⟩
    · refine ⟨stP', sPriv', ?_, ?_, hOP.trans hOwP, hRP.trans hRlP⟩
      · rw [hHP]; exact hLP'
      · rw [hPr]; exact hSP'
    · refine ⟨stE', sExp', ?_, ?_, hOE.trans hOwE, hRE.trans hRlE⟩
      · rw [hHE]; exact hLE'
      · rw [hEx]; exact hSE'
    · refine ⟨stI', sInb', ?_, ?_, hOI.trans hOwI, hRI.trans hRlI⟩
      · rw [hHI]; exact hLI'
      · rw [hIn]; exact hSI'
  · intro ℓ1 st1' ℓ2 st2' v n1' n2' hL1' hN1' hL2' hN2'
    obtain ⟨st1, n1, hL1, hN1, _⟩ := hNodeRev ℓ1 st1' v n1' hL1' hN1'
    obtain ⟨st2, n2, hL2, hN2, _⟩ := hNodeRev ℓ2 st2' v n2' hL2' hN2'
    exact hP.nodeUnique ℓ1 st1 ℓ2 st2 v n1 n2 hL1 hN1 hL2 hN2
  · intro ℓ st' σ sst' hL' hS'
    obtain ⟨st, sst, hL, hS, hH, _, _⟩ := hScopeRev ℓ st' σ sst' hL' hS'
    exact hH.trans (hP.scopeHome ℓ st σ sst hL hS)
  · intro ℓ1 st1' ℓ2 st2' σ s1' s2' hL1' hS1' hL2' hS2'
    obtain ⟨st1, s1, hL1, hS1, _⟩ := hScopeRev ℓ1 st1' σ s1' hL1' hS1'
    obtain ⟨st2, s2, hL2, hS2, _⟩ := hScopeRev ℓ2 st2' σ s2' hL2' hS2'
    exact hP.scopeUnique ℓ1 st1 ℓ2 st2 σ s1 s2 hL1 hS1 hL2 hS2
  · obtain ⟨st0, nst0, hL0, hN0⟩ := hP.v0Present
    obtain ⟨st0', nst0', hL0', hN0', hH0, _⟩ := hNodePres nst0.homeLog st0 v0 nst0 hL0 hN0
    refine ⟨st0', nst0', ?_, hN0'⟩
    rw [hH0]; exact hL0'

theorem foldNonInitEvents_preserves_placement (cfg : Config) (M : MatState)
    (evs : List CommittedEvent)
    (hP : MatPlacementWF cfg M)
    (hAll : ∀ ev ∈ evs, IsNonInitWellFormedEvent ev) :
    MatPlacementWF cfg ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M) := by
  induction evs generalizing M with
  | nil => exact hP
  | cons ev rest ih =>
    simp only [List.map_cons, List.foldl_cons]
    have h1 := applyGlobal_nonInit_preserves_placement cfg M ev hP (hAll ev (List.Mem.head rest))
    exact ih _ h1 (fun e he => hAll e (List.Mem.tail _ he))

theorem ite_none_eq_some {α : Type} {c : Bool} {x : Option α} {y : α}
    (h : (if c then none else x) = some y) : c = false ∧ x = some y := by
  cases c with
  | true => simp at h
  | false => exact ⟨rfl, h⟩

theorem ite_some_none_eq_some {α : Type} {c : Bool} {x : Option α} {y : α}
    (h : (if c then x else none) = some y) : c = true ∧ x = some y := by
  cases c with
  | true => exact ⟨rfl, h⟩
  | false => simp at h

theorem noDupList3_distinct {α : Type} [DecidableEq α] {a b c : α}
    (h : noDupList [a, b, c] = true) : a ≠ b ∧ a ≠ c ∧ b ≠ c := by
  simp only [noDupList, Bool.and_eq_true, Bool.not_eq_true', decide_eq_false_iff_not,
    List.mem_cons, List.not_mem_nil, or_false] at h
  exact ⟨fun hab => h.1 (Or.inl hab), fun hac => h.1 (Or.inr hac), h.2.1⟩

theorem initMat_placementWF (cfg : Config) (hValid : cfg.valid = true) :
    MatPlacementWF cfg (initMat cfg) := by
  unfold Config.valid at hValid
  simp only [Bool.and_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff,
    decide_eq_true_eq] at hValid
  rcases hValid with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨_, _⟩, _⟩, _⟩, _⟩, _⟩, hAnchNonEmpty⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, hDistinctV0Scopes⟩
  obtain ⟨hPrivNeExp, hPrivNeInb, hExpNeInb⟩ := noDupList3_distinct hDistinctV0Scopes
  have hGenNode : cfg.v0NodeLog ∈ genesisStreams cfg := by
    unfold genesisStreams; rw [mem_dedup, List.mem_append]; exact Or.inl (by simp)
  have hGenPriv : cfg.v0PrivLog ∈ genesisStreams cfg := by
    unfold genesisStreams; rw [mem_dedup, List.mem_append]; exact Or.inl (by simp)
  have hGenExp : cfg.v0ExpLog ∈ genesisStreams cfg := by
    unfold genesisStreams; rw [mem_dedup, List.mem_append]; exact Or.inl (by simp)
  have hGenInb : cfg.v0InbLog ∈ genesisStreams cfg := by
    unfold genesisStreams; rw [mem_dedup, List.mem_append]; exact Or.inl (by simp)
  have hInitScopeMeta : ∀ hl ow rl iv ivp ad deps,
      (mkInitialScopeState hl ow rl iv ivp ad deps).homeLog = hl ∧
      (mkInitialScopeState hl ow rl iv ivp ad deps).owner = ow ∧
      (mkInitialScopeState hl ow rl iv ivp ad deps).role = rl := by
    intro hl ow rl iv ivp ad deps
    unfold mkInitialScopeState
    split <;> exact ⟨rfl, rfl, rfl⟩
  have hLookPriv : mapLookup cfg.v0PrivScope (initLocal cfg cfg.v0PrivLog).scopes =
      some (mkInitialScopeState cfg.v0PrivLog v0 .priv d0VisPriv none cfg.initV0Admins []) := by
    unfold initLocal
    simp only [beq_self_eq_true, ↓reduceIte]
    by_cases hE : (cfg.v0ExpLog == cfg.v0PrivLog) = true
    · by_cases hI : (cfg.v0InbLog == cfg.v0PrivLog) = true
      · simp [hE, hI, mapLookup_set_ne hPrivNeInb, mapLookup_set_ne hPrivNeExp]
      · have hIF : (cfg.v0InbLog == cfg.v0PrivLog) = false := Bool.eq_false_iff.mpr hI
        simp [hE, hIF, mapLookup_set_ne hPrivNeExp]
    · have hEF : (cfg.v0ExpLog == cfg.v0PrivLog) = false := Bool.eq_false_iff.mpr hE
      by_cases hI : (cfg.v0InbLog == cfg.v0PrivLog) = true
      · simp [hEF, hI, mapLookup_set_ne hPrivNeInb]
      · have hIF : (cfg.v0InbLog == cfg.v0PrivLog) = false := Bool.eq_false_iff.mpr hI
        simp [hEF, hIF]
  have hLookExp : mapLookup cfg.v0ExpScope (initLocal cfg cfg.v0ExpLog).scopes =
      some (mkInitialScopeState cfg.v0ExpLog v0 .exp Visibility.publicAuth (some 0) cfg.initV0Admins []) := by
    unfold initLocal
    simp only [beq_self_eq_true, ↓reduceIte]
    by_cases hI : (cfg.v0InbLog == cfg.v0ExpLog) = true
    · simp [hI, mapLookup_set_ne hExpNeInb]
    · have hIF : (cfg.v0InbLog == cfg.v0ExpLog) = false := Bool.eq_false_iff.mpr hI
      simp [hIF]
  have hLookInb : mapLookup cfg.v0InbScope (initLocal cfg cfg.v0InbLog).scopes =
      some (mkInitialScopeState cfg.v0InbLog v0 .inb d0VisInb none cfg.initV0Admins []) := by
    unfold initLocal
    simp
  have hScopeCharacterization : ∀ ℓ σ sst,
      mapLookup σ (initLocal cfg ℓ).scopes = some sst →
      sst.homeLog = ℓ ∧
      ((σ = cfg.v0PrivScope ∧ ℓ = cfg.v0PrivLog) ∨
       (σ = cfg.v0ExpScope ∧ ℓ = cfg.v0ExpLog) ∨
       (σ = cfg.v0InbScope ∧ ℓ = cfg.v0InbLog)) := by
    intro ℓ σ sst hS
    unfold initLocal at hS
    dsimp only at hS
    by_cases hI : (cfg.v0InbLog == ℓ) = true
    · have hIEq : cfg.v0InbLog = ℓ := beq_iff_eq.mp hI
      simp only [hI, ↓reduceIte] at hS
      by_cases hSigI : σ = cfg.v0InbScope
      · subst hSigI
        rw [mapLookup_set_self] at hS
        injection hS with hSst
        subst hSst
        exact ⟨(hInitScopeMeta _ _ _ _ _ _ _).1.trans hIEq, Or.inr (Or.inr ⟨rfl, hIEq.symm⟩)⟩
      · rw [mapLookup_set_ne hSigI] at hS
        by_cases hE : (cfg.v0ExpLog == ℓ) = true
        · have hEEq : cfg.v0ExpLog = ℓ := beq_iff_eq.mp hE
          simp only [hE, ↓reduceIte] at hS
          by_cases hSigE : σ = cfg.v0ExpScope
          · subst hSigE
            rw [mapLookup_set_self] at hS
            injection hS with hSst
            subst hSst
            exact ⟨(hInitScopeMeta _ _ _ _ _ _ _).1.trans hEEq, Or.inr (Or.inl ⟨rfl, hEEq.symm⟩)⟩
          · rw [mapLookup_set_ne hSigE] at hS
            by_cases hP : (cfg.v0PrivLog == ℓ) = true
            · have hPEq : cfg.v0PrivLog = ℓ := beq_iff_eq.mp hP
              simp only [hP, ↓reduceIte] at hS
              by_cases hSigP : σ = cfg.v0PrivScope
              · subst hSigP
                rw [mapLookup_set_self] at hS
                injection hS with hSst
                subst hSst
                exact ⟨(hInitScopeMeta _ _ _ _ _ _ _).1.trans hPEq, Or.inl ⟨rfl, hPEq.symm⟩⟩
              · rw [mapLookup_set_ne hSigP] at hS; simp [mapLookup] at hS
            · have hPF : (cfg.v0PrivLog == ℓ) = false := Bool.eq_false_iff.mpr hP
              simp [hPF, mapLookup] at hS
        · have hEF : (cfg.v0ExpLog == ℓ) = false := Bool.eq_false_iff.mpr hE
          simp only [hEF, Bool.false_eq_true, ↓reduceIte] at hS
          by_cases hP : (cfg.v0PrivLog == ℓ) = true
          · have hPEq : cfg.v0PrivLog = ℓ := beq_iff_eq.mp hP
            simp only [hP, ↓reduceIte] at hS
            by_cases hSigP : σ = cfg.v0PrivScope
            · subst hSigP
              rw [mapLookup_set_self] at hS
              injection hS with hSst
              subst hSst
              exact ⟨(hInitScopeMeta _ _ _ _ _ _ _).1.trans hPEq, Or.inl ⟨rfl, hPEq.symm⟩⟩
            · rw [mapLookup_set_ne hSigP] at hS; simp [mapLookup] at hS
          · have hPF : (cfg.v0PrivLog == ℓ) = false := Bool.eq_false_iff.mpr hP
            simp [hPF, mapLookup] at hS
    · have hIF : (cfg.v0InbLog == ℓ) = false := Bool.eq_false_iff.mpr hI
      simp only [hIF, Bool.false_eq_true, ↓reduceIte] at hS
      by_cases hE : (cfg.v0ExpLog == ℓ) = true
      · have hEEq : cfg.v0ExpLog = ℓ := beq_iff_eq.mp hE
        simp only [hE, ↓reduceIte] at hS
        by_cases hSigE : σ = cfg.v0ExpScope
        · subst hSigE
          rw [mapLookup_set_self] at hS
          injection hS with hSst
          subst hSst
          exact ⟨(hInitScopeMeta _ _ _ _ _ _ _).1.trans hEEq, Or.inr (Or.inl ⟨rfl, hEEq.symm⟩)⟩
        · rw [mapLookup_set_ne hSigE] at hS
          by_cases hP : (cfg.v0PrivLog == ℓ) = true
          · have hPEq : cfg.v0PrivLog = ℓ := beq_iff_eq.mp hP
            simp only [hP, ↓reduceIte] at hS
            by_cases hSigP : σ = cfg.v0PrivScope
            · subst hSigP
              rw [mapLookup_set_self] at hS
              injection hS with hSst
              subst hSst
              exact ⟨(hInitScopeMeta _ _ _ _ _ _ _).1.trans hPEq, Or.inl ⟨rfl, hPEq.symm⟩⟩
            · rw [mapLookup_set_ne hSigP] at hS; simp [mapLookup] at hS
          · have hPF : (cfg.v0PrivLog == ℓ) = false := Bool.eq_false_iff.mpr hP
            simp [hPF, mapLookup] at hS
      · have hEF : (cfg.v0ExpLog == ℓ) = false := Bool.eq_false_iff.mpr hE
        simp only [hEF, Bool.false_eq_true, ↓reduceIte] at hS
        by_cases hP : (cfg.v0PrivLog == ℓ) = true
        · have hPEq : cfg.v0PrivLog = ℓ := beq_iff_eq.mp hP
          simp only [hP, ↓reduceIte] at hS
          by_cases hSigP : σ = cfg.v0PrivScope
          · subst hSigP
            rw [mapLookup_set_self] at hS
            injection hS with hSst
            subst hSst
            exact ⟨(hInitScopeMeta _ _ _ _ _ _ _).1.trans hPEq, Or.inl ⟨rfl, hPEq.symm⟩⟩
          · rw [mapLookup_set_ne hSigP] at hS; simp [mapLookup] at hS
        · have hPF : (cfg.v0PrivLog == ℓ) = false := Bool.eq_false_iff.mpr hP
          simp [hPF, mapLookup] at hS
  refine
    { sorted := SortedStreams_initMat cfg
      genesisPresent := ?_
      nodeHome := ?_
      nodeUnique := ?_
      scopeHome := ?_
      scopeUnique := ?_
      v0Present := ?_ }
  · intro ℓ hGen
    rw [mapLookup_initMat]
    simp [hGen]
  · intro ℓ st v nst hL hN
    rw [mapLookup_initMat] at hL
    split at hL <;> try contradiction
    injection hL with hSt
    subst hSt
    unfold initLocal at hN
    dsimp only at hN
    by_cases hNL : (cfg.v0NodeLog == ℓ) = true
    · have hNLEq : cfg.v0NodeLog = ℓ := beq_iff_eq.mp hNL
      simp only [hNL, ↓reduceIte, mapLookup] at hN
      by_cases hVEq : v = v0
      · simp only [hVEq, ↓reduceIte] at hN
        injection hN with hNst
        subst hVEq hNst hNLEq
        refine ⟨rfl, hAnchNonEmpty, ?_, ?_, ?_⟩
        · refine ⟨initLocal cfg cfg.v0PrivLog,
            mkInitialScopeState cfg.v0PrivLog v0 .priv d0VisPriv none cfg.initV0Admins [], ?_, hLookPriv,
            (hInitScopeMeta _ _ _ _ _ _ _).2.1, (hInitScopeMeta _ _ _ _ _ _ _).2.2⟩
          rw [(hInitScopeMeta _ _ _ _ _ _ _).1, mapLookup_initMat]
          simp [hGenPriv]
        · refine ⟨initLocal cfg cfg.v0ExpLog,
            mkInitialScopeState cfg.v0ExpLog v0 .exp Visibility.publicAuth (some 0) cfg.initV0Admins [], ?_, hLookExp,
            (hInitScopeMeta _ _ _ _ _ _ _).2.1, (hInitScopeMeta _ _ _ _ _ _ _).2.2⟩
          rw [(hInitScopeMeta _ _ _ _ _ _ _).1, mapLookup_initMat]
          simp [hGenExp]
        · refine ⟨initLocal cfg cfg.v0InbLog,
            mkInitialScopeState cfg.v0InbLog v0 .inb d0VisInb none cfg.initV0Admins [], ?_, hLookInb,
            (hInitScopeMeta _ _ _ _ _ _ _).2.1, (hInitScopeMeta _ _ _ _ _ _ _).2.2⟩
          rw [(hInitScopeMeta _ _ _ _ _ _ _).1, mapLookup_initMat]
          simp [hGenInb]
      · simp [hVEq] at hN
    · have hNLF : (cfg.v0NodeLog == ℓ) = false := Bool.eq_false_iff.mpr hNL
      simp [hNLF, mapLookup] at hN
  · intro ℓ1 st1 ℓ2 st2 v n1 n2 hL1 hN1 hL2 hN2
    rw [mapLookup_initMat] at hL1 hL2
    split at hL1 <;> try contradiction
    split at hL2 <;> try contradiction
    injection hL1 with hS1; subst hS1
    injection hL2 with hS2; subst hS2
    unfold initLocal at hN1 hN2
    dsimp only at hN1 hN2
    by_cases h1 : (cfg.v0NodeLog == ℓ1) = true
    · by_cases h2 : (cfg.v0NodeLog == ℓ2) = true
      · exact (beq_iff_eq.mp h1).symm.trans (beq_iff_eq.mp h2)
      · have h2F : (cfg.v0NodeLog == ℓ2) = false := Bool.eq_false_iff.mpr h2
        simp [h2F, mapLookup] at hN2
    · have h1F : (cfg.v0NodeLog == ℓ1) = false := Bool.eq_false_iff.mpr h1
      simp [h1F, mapLookup] at hN1
  · intro ℓ st σ sst hL hS
    rw [mapLookup_initMat] at hL
    split at hL <;> try contradiction
    injection hL with hSt; subst hSt
    exact (hScopeCharacterization ℓ σ sst hS).1
  · intro ℓ1 st1 ℓ2 st2 σ s1 s2 hL1 hS1 hL2 hS2
    rw [mapLookup_initMat] at hL1 hL2
    split at hL1 <;> try contradiction
    split at hL2 <;> try contradiction
    injection hL1 with hSt1; subst hSt1
    injection hL2 with hSt2; subst hSt2
    have c1 := (hScopeCharacterization ℓ1 σ s1 hS1).2
    have c2 := (hScopeCharacterization ℓ2 σ s2 hS2).2
    rcases c1 with ⟨hA1, hB1⟩ | ⟨hA1, hB1⟩ | ⟨hA1, hB1⟩ <;>
    rcases c2 with ⟨hA2, hB2⟩ | ⟨hA2, hB2⟩ | ⟨hA2, hB2⟩
    all_goals
      try (exact hB1.trans hB2.symm)
      try (exfalso; exact hPrivNeExp (hA1.symm.trans hA2))
      try (exfalso; exact hPrivNeInb (hA1.symm.trans hA2))
      try (exfalso; exact hPrivNeExp (hA2.symm.trans hA1))
      try (exfalso; exact hExpNeInb (hA1.symm.trans hA2))
      try (exfalso; exact hPrivNeInb (hA2.symm.trans hA1))
      try (exfalso; exact hExpNeInb (hA2.symm.trans hA1))
  · refine ⟨initLocal cfg cfg.v0NodeLog,
      { homeLog := cfg.v0NodeLog, privScope := cfg.v0PrivScope, expScope := cfg.v0ExpScope,
        inbScope := cfg.v0InbScope, recoveryAnchors := cfg.initV0Anchors, recoveryEpoch := 0 }, ?_, ?_⟩
    · dsimp only
      rw [mapLookup_initMat]
      simp [hGenNode]
    · unfold initLocal
      simp [mapLookup]

theorem opCreateNode_batch_preserves_placement (cfg : Config) (M : MatState)
    (vNew : NodeId) (nodeLog : LogId)
    (privScope : ScopeId) (privLog : LogId)
    (expScope : ScopeId) (expLog : LogId)
    (inbScope : ScopeId) (inbLog : LogId)
    (anchors : List (PrincipalId × PubKey)) (rootPrin : PrincipalId)
    (hP : MatPlacementWF cfg M)
    (hFreshV : vNew ∉ M.activeNodes)
    (hAnch : anchors ≠ [])
    (hDistinct : noDupList [privScope, expScope, inbScope] = true)
    (hFreshPriv : privScope ∉ M.activeScopes)
    (hFreshExp : expScope ∉ M.activeScopes)
    (hFreshInb : inbScope ∉ M.activeScopes) :
    let nst : NodeLocalState :=
      { homeLog := nodeLog, privScope := privScope, expScope := expScope,
        inbScope := inbScope, recoveryAnchors := dedup anchors, recoveryEpoch := 0 }
    let sPriv := mkInitialScopeState privLog vNew .priv d0VisPriv none [rootPrin] []
    let sExp := mkInitialScopeState expLog vNew .exp Visibility.ownerOnly none [rootPrin] [(v0, d0DepEdgeMode)]
    let sInb := mkInitialScopeState inbLog vNew .inb d0VisInb none [rootPrin] []
    let evs : List CommittedEvent :=
      [ .evInitNode nodeLog vNew nst
      , .evInitScope privLog privScope sPriv
      , .evInitScope expLog expScope sExp
      , .evInitScope inbLog inbScope sInb ]
    MatPlacementWF cfg ((evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M) := by
  intro nst sPriv sExp sInb evs
  obtain ⟨hPNeE, hPNeI, hENeI⟩ := noDupList3_distinct hDistinct
  have hInitMeta : ∀ hl ow rl iv ivp ad deps,
      (mkInitialScopeState hl ow rl iv ivp ad deps).homeLog = hl ∧
      (mkInitialScopeState hl ow rl iv ivp ad deps).owner = ow ∧
      (mkInitialScopeState hl ow rl iv ivp ad deps).role = rl := by
    intro hl ow rl iv ivp ad deps
    unfold mkInitialScopeState; split <;> exact ⟨rfl, rfl, rfl⟩
  let M1 := applyGlobal cfg M (nodeLog, .evInitNode nodeLog vNew nst)
  let M2 := applyGlobal cfg M1 (privLog, .evInitScope privLog privScope sPriv)
  let M3 := applyGlobal cfg M2 (expLog, .evInitScope expLog expScope sExp)
  let M4 := applyGlobal cfg M3 (inbLog, .evInitScope inbLog inbScope sInb)
  change MatPlacementWF cfg M4
  have hSorted1 : SortedStreams M1.streams := SortedStreams_streamMapSet _ _ hP.sorted
  have hSorted2 : SortedStreams M2.streams := SortedStreams_streamMapSet _ _ hSorted1
  have hSorted3 : SortedStreams M3.streams := SortedStreams_streamMapSet _ _ hSorted2
  have hSorted4 : SortedStreams M4.streams := SortedStreams_streamMapSet _ _ hSorted3
  have hGen1 : ∀ ℓ ∈ genesisStreams cfg, mapLookup ℓ M1.streams ≠ none := by
    intro ℓ hG; dsimp only [M1, applyGlobal]
    by_cases hEq : ℓ = nodeLog
    · subst hEq; simp
    · rw [mapLookup_streamMapSet_ne hEq]; exact hP.genesisPresent ℓ hG
  have hGen2 : ∀ ℓ ∈ genesisStreams cfg, mapLookup ℓ M2.streams ≠ none := by
    intro ℓ hG; dsimp only [M2, applyGlobal]
    by_cases hEq : ℓ = privLog
    · subst hEq; simp
    · rw [mapLookup_streamMapSet_ne hEq]; exact hGen1 ℓ hG
  have hGen3 : ∀ ℓ ∈ genesisStreams cfg, mapLookup ℓ M3.streams ≠ none := by
    intro ℓ hG; dsimp only [M3, applyGlobal]
    by_cases hEq : ℓ = expLog
    · subst hEq; simp
    · rw [mapLookup_streamMapSet_ne hEq]; exact hGen2 ℓ hG
  have hGen4 : ∀ ℓ ∈ genesisStreams cfg, mapLookup ℓ M4.streams ≠ none := by
    intro ℓ hG; dsimp only [M4, applyGlobal]
    by_cases hEq : ℓ = inbLog
    · subst hEq; simp
    · rw [mapLookup_streamMapSet_ne hEq]; exact hGen3 ℓ hG
  have hInitScopePresNodes : ∀ (Ma : MatState) (ℓS : LogId) (σS : ScopeId) (sstS : ScopeLocalState) (ℓ : LogId) (v : NodeId),
      (∀ l ∈ genesisStreams cfg, mapLookup l Ma.streams ≠ none) →
      (match mapLookup ℓ (applyGlobal cfg Ma (ℓS, .evInitScope ℓS σS sstS)).streams with
       | some st => mapLookup v st.nodes
       | none => none) =
      (match mapLookup ℓ Ma.streams with
       | some st => mapLookup v st.nodes
       | none => none) := by
    intro Ma ℓS σS sstS ℓ v hGenA
    dsimp only [applyGlobal]
    by_cases hEq : ℓ = ℓS
    · subst hEq
      rw [mapLookup_streamMapSet_self]
      dsimp only [applyLocal, eventStream]
      simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte, localAt]
      cases hL : mapLookup ℓ Ma.streams with
      | some st => rfl
      | none =>
        have hNG : ℓ ∉ genesisStreams cfg := fun hG => (hGenA ℓ hG) hL
        rw [(initLocal_outside_genesis cfg hNG).1]; rfl
    · rw [mapLookup_streamMapSet_ne hEq]
  have hM4Nodes : ∀ ℓ v,
      (match mapLookup ℓ M4.streams with | some st => mapLookup v st.nodes | none => none) =
      if v = vNew ∧ ℓ = nodeLog then some nst
      else (match mapLookup ℓ M.streams with | some st => mapLookup v st.nodes | none => none) := by
    intro ℓ v
    rw [hInitScopePresNodes M3 inbLog inbScope sInb ℓ v hGen3,
        hInitScopePresNodes M2 expLog expScope sExp ℓ v hGen2,
        hInitScopePresNodes M1 privLog privScope sPriv ℓ v hGen1]
    dsimp only [M1, applyGlobal]
    by_cases hL : ℓ = nodeLog
    · subst hL
      rw [mapLookup_streamMapSet_self]
      dsimp only [applyLocal, eventStream]
      simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
      by_cases hV : v = vNew
      · subst hV; simp
      · simp only [hV, false_and, ↓reduceIte, mapLookup_set_ne hV]
        exact localAt_nodes_eq hP ℓ v
    · rw [mapLookup_streamMapSet_ne hL]
      by_cases hV : v = vNew
      · subst hV
        simp only [hL, and_false, ↓reduceIte]
      · simp [hV]
  have hVNewAbsentInM : ∀ ℓ st, mapLookup ℓ M.streams = some st → mapLookup vNew st.nodes = none := by
    intro ℓ st hL
    cases hN : mapLookup vNew st.nodes with
    | none => rfl
    | some n0 =>
      exfalso
      exact hFreshV ((activeNodes_iff_lookup hP vNew).mpr ⟨ℓ, st, n0, hL, hN⟩)
  have hScopeAbsentInM : ∀ σ0, σ0 ∉ M.activeScopes → ∀ ℓ st, mapLookup ℓ M.streams = some st → mapLookup σ0 st.scopes = none := by
    intro σ0 hNot ℓ st hL
    cases hS : mapLookup σ0 st.scopes with
    | none => rfl
    | some s0 =>
      exfalso
      exact hNot ((activeScopes_iff_lookup hP σ0).mpr ⟨ℓ, st, s0, hL, hS⟩)
  have hInitNodePresScopes : ∀ ℓ σ,
      (match mapLookup ℓ M1.streams with | some st => mapLookup σ st.scopes | none => none) =
      (match mapLookup ℓ M.streams with | some st => mapLookup σ st.scopes | none => none) := by
    intro ℓ σ
    dsimp only [M1, applyGlobal]
    by_cases hEq : ℓ = nodeLog
    · subst hEq
      rw [mapLookup_streamMapSet_self]
      dsimp only [applyLocal, eventStream]
      simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
      exact localAt_scopes_eq hP ℓ σ
    · rw [mapLookup_streamMapSet_ne hEq]
  have hInitScopeStep : ∀ (Ma : MatState) (ℓS : LogId) (σS : ScopeId) (sstS : ScopeLocalState) (ℓ : LogId) (σ : ScopeId),
      (∀ l ∈ genesisStreams cfg, mapLookup l Ma.streams ≠ none) →
      (match mapLookup ℓ (applyGlobal cfg Ma (ℓS, .evInitScope ℓS σS sstS)).streams with
       | some st => mapLookup σ st.scopes
       | none => none) =
      if σ = σS ∧ ℓ = ℓS then some sstS
      else
        (match mapLookup ℓ Ma.streams with | some st => mapLookup σ st.scopes | none => none) := by
    intro Ma ℓS σS sstS ℓ σ hGenA
    dsimp only [applyGlobal]
    by_cases hEqL : ℓ = ℓS
    · subst hEqL
      rw [mapLookup_streamMapSet_self]
      dsimp only [applyLocal, eventStream]
      simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
      by_cases hEqS : σ = σS
      · subst hEqS; simp
      · simp only [hEqS, false_and, ↓reduceIte, mapLookup_set_ne hEqS, localAt]
        cases hL : mapLookup ℓ Ma.streams with
        | some st => rfl
        | none =>
          have hNG : ℓ ∉ genesisStreams cfg := fun hG => (hGenA ℓ hG) hL
          rw [(initLocal_outside_genesis cfg hNG).2]; rfl
    · rw [mapLookup_streamMapSet_ne hEqL]
      simp [hEqL]
  have hM4Scopes : ∀ ℓ σ,
      (match mapLookup ℓ M4.streams with | some st => mapLookup σ st.scopes | none => none) =
      if σ = inbScope then (if ℓ = inbLog then some sInb else none)
      else if σ = expScope then (if ℓ = expLog then some sExp else none)
      else if σ = privScope then (if ℓ = privLog then some sPriv else none)
      else (match mapLookup ℓ M.streams with | some st => mapLookup σ st.scopes | none => none) := by
    intro ℓ σ
    rw [hInitScopeStep M3 inbLog inbScope sInb ℓ σ hGen3,
        hInitScopeStep M2 expLog expScope sExp ℓ σ hGen2,
        hInitScopeStep M1 privLog privScope sPriv ℓ σ hGen1,
        hInitNodePresScopes ℓ σ]
    by_cases hI : σ = inbScope
    · rw [hI]
      have hNE : inbScope ≠ expScope := hENeI.symm
      have hNP : inbScope ≠ privScope := hPNeI.symm
      by_cases hLI : ℓ = inbLog
      · simp [hLI]
      · simp only [true_and, hLI, ↓reduceIte, hNE, hNP, false_and]
        cases hLM : mapLookup ℓ M.streams with
        | none => rfl
        | some st => exact hScopeAbsentInM inbScope hFreshInb ℓ st hLM
    · simp only [hI, false_and, ↓reduceIte]
      by_cases hE : σ = expScope
      · rw [hE]
        have hNP : expScope ≠ privScope := hPNeE.symm
        by_cases hLE : ℓ = expLog
        · simp [hLE]
        · simp only [true_and, hLE, ↓reduceIte, hNP, false_and]
          cases hLM : mapLookup ℓ M.streams with
          | none => rfl
          | some st => exact hScopeAbsentInM expScope hFreshExp ℓ st hLM
      · simp only [hE, false_and, ↓reduceIte]
        by_cases hPr : σ = privScope
        · rw [hPr]
          by_cases hLP : ℓ = privLog
          · simp [hLP]
          · simp only [true_and, hLP, ↓reduceIte]
            cases hLM : mapLookup ℓ M.streams with
            | none => rfl
            | some st => exact hScopeAbsentInM privScope hFreshPriv ℓ st hLM
        · simp [hPr]
  have hExtractSome : ∀ {α : Type} (opt : Option StreamState) (f : StreamState → Option α) (x : α),
      (match opt with | some st => f st | none => none) = some x →
      ∃ st, opt = some st ∧ f st = some x := by
    intro α opt f x h
    cases opt with
    | none => cases h
    | some st => exact ⟨st, rfl, h⟩
  refine
    { sorted := hSorted4
      genesisPresent := hGen4
      nodeHome := ?_
      nodeUnique := ?_
      scopeHome := ?_
      scopeUnique := ?_
      v0Present := ?_ }
  · intro ℓ st4 v nst4 hL4 hN4
    have hEqN := hM4Nodes ℓ v
    simp only [hL4, hN4] at hEqN
    by_cases hVN : v = vNew ∧ ℓ = nodeLog
    · simp only [hVN, and_self, ↓reduceIte] at hEqN
      injection hEqN with hNstEq
      rcases hVN with ⟨rfl, rfl⟩
      subst hNstEq
      refine ⟨rfl, dedup_nonempty hAnch, ?_, ?_, ?_⟩
      · have hP4 := hM4Scopes privLog privScope
        simp only [hPNeI, hPNeE, ↓reduceIte] at hP4
        obtain ⟨stP, hLP, hSP⟩ := hExtractSome _ _ _ hP4
        exact ⟨stP, sPriv, by dsimp only [sPriv]; rw [(hInitMeta _ _ _ _ _ _ _).1]; exact hLP, hSP,
          (hInitMeta _ _ _ _ _ _ _).2.1, (hInitMeta _ _ _ _ _ _ _).2.2⟩
      · have hE4 := hM4Scopes expLog expScope
        simp only [hENeI, ↓reduceIte] at hE4
        obtain ⟨stE, hLE, hSE⟩ := hExtractSome _ _ _ hE4
        exact ⟨stE, sExp, by dsimp only [sExp]; rw [(hInitMeta _ _ _ _ _ _ _).1]; exact hLE, hSE,
          (hInitMeta _ _ _ _ _ _ _).2.1, (hInitMeta _ _ _ _ _ _ _).2.2⟩
      · have hI4 := hM4Scopes inbLog inbScope
        simp only [↓reduceIte] at hI4
        obtain ⟨stI, hLI, hSI⟩ := hExtractSome _ _ _ hI4
        exact ⟨stI, sInb, by dsimp only [sInb]; rw [(hInitMeta _ _ _ _ _ _ _).1]; exact hLI, hSI,
          (hInitMeta _ _ _ _ _ _ _).2.1, (hInitMeta _ _ _ _ _ _ _).2.2⟩
    · simp only [hVN, ↓reduceIte] at hEqN
      obtain ⟨stM, hLM, hNM⟩ := hExtractSome _ _ _ hEqN.symm
      obtain ⟨hHome, hAncM, ⟨stP, sp0, hLP, hSP, hOP, hRP⟩,
                            ⟨stE, se0, hLE, hSE, hOE, hRE⟩,
                            ⟨stI, si0, hLI, hSI, hOI, hRI⟩⟩ := hP.nodeHome ℓ stM v nst4 hLM hNM
      have hNotInOld : ∀ σ0 sst0 ℓ0 st0, mapLookup ℓ0 M.streams = some st0 → mapLookup σ0 st0.scopes = some sst0 →
          σ0 ≠ inbScope ∧ σ0 ≠ expScope ∧ σ0 ≠ privScope := by
        intro σ0 sst0 ℓ0 st0 hL0 hS0
        have hAct : σ0 ∈ M.activeScopes := (activeScopes_iff_lookup hP σ0).mpr ⟨ℓ0, st0, sst0, hL0, hS0⟩
        exact ⟨fun h => by subst h; exact hFreshInb hAct,
               fun h => by subst h; exact hFreshExp hAct,
               fun h => by subst h; exact hFreshPriv hAct⟩
      refine ⟨hHome, hAncM, ?_, ?_, ?_⟩
      · obtain ⟨n1, n2, n3⟩ := hNotInOld nst4.privScope sp0 sp0.homeLog stP hLP hSP
        have hS4 := hM4Scopes sp0.homeLog nst4.privScope
        simp only [n1, n2, n3, ↓reduceIte, hLP, hSP] at hS4
        obtain ⟨stP4, hLP4, hSP4⟩ := hExtractSome _ _ _ hS4
        exact ⟨stP4, sp0, hLP4, hSP4, hOP, hRP⟩
      · obtain ⟨n1, n2, n3⟩ := hNotInOld nst4.expScope se0 se0.homeLog stE hLE hSE
        have hS4 := hM4Scopes se0.homeLog nst4.expScope
        simp only [n1, n2, n3, ↓reduceIte, hLE, hSE] at hS4
        obtain ⟨stE4, hLE4, hSE4⟩ := hExtractSome _ _ _ hS4
        exact ⟨stE4, se0, hLE4, hSE4, hOE, hRE⟩
      · obtain ⟨n1, n2, n3⟩ := hNotInOld nst4.inbScope si0 si0.homeLog stI hLI hSI
        have hS4 := hM4Scopes si0.homeLog nst4.inbScope
        simp only [n1, n2, n3, ↓reduceIte, hLI, hSI] at hS4
        obtain ⟨stI4, hLI4, hSI4⟩ := hExtractSome _ _ _ hS4
        exact ⟨stI4, si0, hLI4, hSI4, hOI, hRI⟩
  · intro ℓ1 st1 ℓ2 st2 v n1 n2 hL1 hN1 hL2 hN2
    have e1 := hM4Nodes ℓ1 v; simp only [hL1, hN1] at e1
    have e2 := hM4Nodes ℓ2 v; simp only [hL2, hN2] at e2
    by_cases hV : v = vNew
    · subst hV
      by_cases h1 : ℓ1 = nodeLog
      · by_cases h2 : ℓ2 = nodeLog
        · exact h1.trans h2.symm
        · simp only [h2, and_false, ↓reduceIte] at e2
          obtain ⟨stM2, hLM2, hNM2⟩ := hExtractSome _ _ _ e2.symm
          rw [hVNewAbsentInM ℓ2 stM2 hLM2] at hNM2; cases hNM2
      · simp only [h1, and_false, ↓reduceIte] at e1
        obtain ⟨stM1, hLM1, hNM1⟩ := hExtractSome _ _ _ e1.symm
        rw [hVNewAbsentInM ℓ1 stM1 hLM1] at hNM1; cases hNM1
    · simp only [hV, false_and, ↓reduceIte] at e1 e2
      obtain ⟨stM1, hLM1, hNM1⟩ := hExtractSome _ _ _ e1.symm
      obtain ⟨stM2, hLM2, hNM2⟩ := hExtractSome _ _ _ e2.symm
      exact hP.nodeUnique ℓ1 stM1 ℓ2 stM2 v n1 n2 hLM1 hNM1 hLM2 hNM2
  · intro ℓ st4 σ sst4 hL4 hS4
    have eS := hM4Scopes ℓ σ; simp only [hL4, hS4] at eS
    by_cases hI : σ = inbScope
    · simp only [hI, ↓reduceIte] at eS
      by_cases hLI : ℓ = inbLog
      · simp only [hLI, ↓reduceIte] at eS
        injection eS with hEq; subst hEq hLI
        exact (hInitMeta _ _ _ _ _ _ _).1
      · simp [hLI] at eS
    · simp only [hI, ↓reduceIte] at eS
      by_cases hE : σ = expScope
      · simp only [hE, ↓reduceIte] at eS
        by_cases hLE : ℓ = expLog
        · simp only [hLE, ↓reduceIte] at eS
          injection eS with hEq; subst hEq hLE
          exact (hInitMeta _ _ _ _ _ _ _).1
        · simp [hLE] at eS
      · simp only [hE, ↓reduceIte] at eS
        by_cases hPr : σ = privScope
        · simp only [hPr, ↓reduceIte] at eS
          by_cases hLP : ℓ = privLog
          · simp only [hLP, ↓reduceIte] at eS
            injection eS with hEq; subst hEq hLP
            exact (hInitMeta _ _ _ _ _ _ _).1
          · simp [hLP] at eS
        · simp only [hPr, ↓reduceIte] at eS
          obtain ⟨stM, hLM, hSM⟩ := hExtractSome _ _ _ eS.symm
          exact hP.scopeHome ℓ stM σ sst4 hLM hSM
  · intro ℓ1 st1 ℓ2 st2 σ s1 s2 hL1 hS1 hL2 hS2
    have e1 := hM4Scopes ℓ1 σ; simp only [hL1, hS1] at e1
    have e2 := hM4Scopes ℓ2 σ; simp only [hL2, hS2] at e2
    by_cases hI : σ = inbScope
    · simp only [hI, ↓reduceIte] at e1 e2
      by_cases h1 : ℓ1 = inbLog
      · by_cases h2 : ℓ2 = inbLog
        · exact h1.trans h2.symm
        · simp [h2] at e2
      · simp [h1] at e1
    · simp only [hI, ↓reduceIte] at e1 e2
      by_cases hE : σ = expScope
      · simp only [hE, ↓reduceIte] at e1 e2
        by_cases h1 : ℓ1 = expLog
        · by_cases h2 : ℓ2 = expLog
          · exact h1.trans h2.symm
          · simp [h2] at e2
        · simp [h1] at e1
      · simp only [hE, ↓reduceIte] at e1 e2
        by_cases hPr : σ = privScope
        · simp only [hPr, ↓reduceIte] at e1 e2
          by_cases h1 : ℓ1 = privLog
          · by_cases h2 : ℓ2 = privLog
            · exact h1.trans h2.symm
            · simp [h2] at e2
          · simp [h1] at e1
        · simp only [hPr, ↓reduceIte] at e1 e2
          obtain ⟨stM1, hLM1, hSM1⟩ := hExtractSome _ _ _ e1.symm
          obtain ⟨stM2, hLM2, hSM2⟩ := hExtractSome _ _ _ e2.symm
          exact hP.scopeUnique ℓ1 stM1 ℓ2 stM2 σ s1 s2 hLM1 hSM1 hLM2 hSM2
  · obtain ⟨st0, nst0, hL0, hN0⟩ := hP.v0Present
    have hv0Ne : v0 ≠ vNew := by
      intro hEq; subst hEq
      exact hFreshV ((activeNodes_iff_lookup hP v0).mpr ⟨nst0.homeLog, st0, nst0, hL0, hN0⟩)
    have e0 := hM4Nodes nst0.homeLog v0
    simp only [hv0Ne, false_and, ↓reduceIte, hL0, hN0] at e0
    obtain ⟨st04, hL04, hN04⟩ := hExtractSome _ _ _ e0
    exact ⟨st04, nst0, hL04, hN04⟩

theorem emitWatchEventsForWrite_nonInit (cfg : Config) (M : MatState)
    (σSrc : ScopeId) (kSrc : SymbolKey) (eWrite : Nat) (origin : HopOrigin) :
    ∀ ev ∈ emitWatchEventsForWrite cfg M σSrc kSrc eWrite origin, IsNonInitWellFormedEvent ev := by
  unfold emitWatchEventsForWrite
  cases M.scopeState σSrc with
  | none => intro ev h; cases h
  | some sstSrc =>
    dsimp only
    let stepFn := fun (accSeq : List CommittedEvent × Nat) (pair : SubId × WatchSub) =>
      let (a, sOff) := accSeq
      let (_, sub) := pair
      let cascWatch : Nat :=
        match M.nodeState sub.watchNode with
        | none => 0
        | some nstW =>
          match M.scopeState nstW.inbScope with
          | some sstW => sstW.cascadeSteps
          | none => 0
      let hParent : Nat :=
        match origin with
        | .directOrDelegated => cascWatch
        | .boundaryObs oh => oh
        | .reactive hRem => hRem - 1
        | .artifactOp hBud => if hBud ≥ 1 then hBud - 1 else 0
      let hOut := Nat.min cascWatch hParent
      let readOk : Bool :=
        match checkScopeRead cfg M (.agent sub.agent) (some sub.watchChain) σSrc with
        | some eMin => decide (eWrite ≥ eMin)
        | none => false
      if decide (hOut ≥ 1) && readOk then
        let wid : WatchId := ⟨σSrc, eWrite, sub.subId, sOff⟩
        let wev : WatchEvent :=
          { evId := wid, srcScope := σSrc, writeEpoch := eWrite,
            agent := sub.agent, watchChain := sub.watchChain, hopsRem := hOut, consumed := false }
        (a ++ [CommittedEvent.evWatchEmitted sstSrc.homeLog σSrc wev], sOff + 1)
      else (a, sOff)
    suffices ∀ (subs : List (SubId × WatchSub)) (acc : List CommittedEvent) (seq : Nat),
        (∀ e ∈ acc, IsNonInitWellFormedEvent e) →
        ∀ ev ∈ (subs.foldl stepFn (acc, seq)).1, IsNonInitWellFormedEvent ev by
      exact this _ [] sstSrc.nextWatchSeq (fun _ h => by cases h)
    intro subs
    induction subs with
    | nil => intro acc _ hAcc; exact hAcc
    | cons hd tl ih =>
      cases hd with | mk sid sub =>
      intro acc seq hAcc
      rw [List.foldl_cons]
      dsimp only [stepFn]
      by_cases hCond : (decide (Nat.min
        (match M.nodeState sub.watchNode with
         | none => 0
         | some nstW => match M.scopeState nstW.inbScope with | some sstW => sstW.cascadeSteps | none => 0)
        (match origin with
         | .directOrDelegated =>
           match M.nodeState sub.watchNode with
           | none => 0
           | some nstW => match M.scopeState nstW.inbScope with | some sstW => sstW.cascadeSteps | none => 0
         | .boundaryObs oh => oh
         | .reactive hRem => hRem - 1
         | .artifactOp hBud => if hBud ≥ 1 then hBud - 1 else 0) ≥ 1) &&
        (match checkScopeRead cfg M (.agent sub.agent) (some sub.watchChain) σSrc with
         | some eMin => decide (eWrite ≥ eMin) | none => false)) = true
      · simp only [hCond, ↓reduceIte]
        apply ih
        intro e he
        cases List.mem_append.mp he with
        | inl hOld => exact hAcc e hOld
        | inr hSingle =>
          simp only [List.mem_singleton] at hSingle
          subst hSingle
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion,
                 fun _ _ _ => CommittedEvent.noConfusion,
                 fun _ _ _ h => CommittedEvent.noConfusion h⟩
      · have hCondF := Bool.eq_false_iff.mpr hCond
        simp only [hCondF, Bool.false_eq_true, ↓reduceIte]
        exact ih acc seq hAcc

theorem nonInit_preserves_active_membership {cfg : Config} {M : MatState}
    (evs : List CommittedEvent) (hP : MatPlacementWF cfg M)
    (hAll : ∀ e ∈ evs, IsNonInitWellFormedEvent e) :
    let M' := (evs.map (fun e => (eventStream e, e))).foldl (applyGlobal cfg) M
    (∀ v, v ∈ M'.activeNodes ↔ v ∈ M.activeNodes) ∧
    (∀ σ, σ ∈ M'.activeScopes ↔ σ ∈ M.activeScopes) := by
  induction evs generalizing M with
  | nil => exact ⟨fun _ => Iff.rfl, fun _ => Iff.rfl⟩
  | cons ev rest ih =>
    have hEv := hAll ev (List.Mem.head rest)
    let M1 := applyGlobal cfg M (eventStream ev, ev)
    have hP1 : MatPlacementWF cfg M1 := applyGlobal_nonInit_preserves_placement cfg M ev hP hEv
    have ⟨ihN, ihS⟩ := ih hP1 (fun e he => hAll e (List.Mem.tail _ he))
    refine ⟨fun v => (ihN v).trans ?_, fun σ => (ihS σ).trans ?_⟩
    · rw [activeNodes_iff_lookup hP1 v, activeNodes_iff_lookup hP v]
      let ℓ0 := eventStream ev
      constructor
      · intro ⟨ℓ, st1, nst1, hL1, hN1⟩
        by_cases hEq : ℓ = ℓ0
        · subst hEq
          dsimp only [M1, applyGlobal] at hL1
          rw [mapLookup_streamMapSet_self] at hL1
          injection hL1 with hStEq; subst hStEq
          cases applyLocal_nonInit_nodes cfg ℓ0 (localAt cfg M ℓ0) ev hEv v with
          | inl hS =>
            obtain ⟨nst0, hCur, _⟩ := hS
            rw [localAt_nodes_eq hP ℓ0 v] at hCur
            cases hLM : mapLookup ℓ0 M.streams with
            | none => rw [hLM] at hCur; cases hCur
            | some st0 => rw [hLM] at hCur; exact ⟨ℓ0, st0, nst0, hLM, hCur⟩
          | inr hNone => rw [hN1] at hNone; cases hNone.2
        · dsimp only [M1, applyGlobal] at hL1
          rw [mapLookup_streamMapSet_ne hEq] at hL1
          exact ⟨ℓ, st1, nst1, hL1, hN1⟩
      · intro ⟨ℓ, st0, nst0, hL0, hN0⟩
        by_cases hEq : ℓ = ℓ0
        · subst hEq
          have hCur : mapLookup v (localAt cfg M ℓ0).nodes = some nst0 := by
            rw [localAt_nodes_eq hP ℓ0 v, hL0]; exact hN0
          cases applyLocal_nonInit_nodes cfg ℓ0 (localAt cfg M ℓ0) ev hEv v with
          | inl hS =>
            obtain ⟨_, _, nst1, hN1, _⟩ := hS
            exact ⟨ℓ0, _, nst1, by dsimp only [M1, applyGlobal]; exact mapLookup_streamMapSet_self ℓ0 _ M.streams, hN1⟩
          | inr hNone => rw [hCur] at hNone; cases hNone.1
        · exact ⟨ℓ, st0, nst0, by dsimp only [M1, applyGlobal]; rw [mapLookup_streamMapSet_ne hEq]; exact hL0, hN0⟩
    · rw [activeScopes_iff_lookup hP1 σ, activeScopes_iff_lookup hP σ]
      let ℓ0 := eventStream ev
      constructor
      · intro ⟨ℓ, st1, sst1, hL1, hS1⟩
        by_cases hEq : ℓ = ℓ0
        · subst hEq
          dsimp only [M1, applyGlobal] at hL1
          rw [mapLookup_streamMapSet_self] at hL1
          injection hL1 with hStEq; subst hStEq
          cases applyLocal_nonInit_scopes cfg ℓ0 (localAt cfg M ℓ0) ev hEv σ with
          | inl hS =>
            obtain ⟨sst0, hCur, _⟩ := hS
            rw [localAt_scopes_eq hP ℓ0 σ] at hCur
            cases hLM : mapLookup ℓ0 M.streams with
            | none => rw [hLM] at hCur; cases hCur
            | some st0 => rw [hLM] at hCur; exact ⟨ℓ0, st0, sst0, hLM, hCur⟩
          | inr hNone => rw [hS1] at hNone; cases hNone.2
        · dsimp only [M1, applyGlobal] at hL1
          rw [mapLookup_streamMapSet_ne hEq] at hL1
          exact ⟨ℓ, st1, sst1, hL1, hS1⟩
      · intro ⟨ℓ, st0, sst0, hL0, hS0⟩
        by_cases hEq : ℓ = ℓ0
        · subst hEq
          have hCur : mapLookup σ (localAt cfg M ℓ0).scopes = some sst0 := by
            rw [localAt_scopes_eq hP ℓ0 σ, hL0]; exact hS0
          cases applyLocal_nonInit_scopes cfg ℓ0 (localAt cfg M ℓ0) ev hEv σ with
          | inl hS =>
            obtain ⟨_, _, sst1, hS1, _⟩ := hS
            exact ⟨ℓ0, _, sst1, by dsimp only [M1, applyGlobal]; exact mapLookup_streamMapSet_self ℓ0 _ M.streams, hS1⟩
          | inr hNone => rw [hCur] at hNone; cases hNone.1
        · exact ⟨ℓ, st0, sst0, by dsimp only [M1, applyGlobal]; rw [mapLookup_streamMapSet_ne hEq]; exact hL0, hS0⟩

theorem foldCreateDelegationSlices_nonInit {cfg : Config} {M : MatState} {caller : ActorId}
    {capAtScope : ScopeId → Option CapMask} {reactiveTaint? : Option ScopeId}
    {linkId : DelegationId} {entries : List (ScopeId × (CapMask × GrantHistoryMode))}
    {sliceEvs : List CommittedEvent} {domScopes : List ScopeId}
    (h : foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId entries =
      some (sliceEvs, domScopes)) :
    ∀ e ∈ sliceEvs, IsNonInitWellFormedEvent e := by
  induction entries generalizing sliceEvs domScopes with
  | nil =>
    simp [foldCreateDelegationSlices] at h
    rcases h with ⟨rfl, _⟩
    intro e he; cases he
  | cons hd tl ih =>
    rcases hd with ⟨σ, reqMask, hMode⟩
    unfold foldCreateDelegationSlices at h
    rw [List.foldr_cons] at h
    have hFoldEq : List.foldr (stepCreateDelegationSlice cfg M caller capAtScope reactiveTaint? linkId)
        (some ([], [])) tl =
        foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId tl := rfl
    rw [hFoldEq] at h
    unfold stepCreateDelegationSlice at h
    dsimp only at h
    cases hRec : foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? linkId tl with
    | none => rw [hRec] at h; simp at h
    | some pRec =>
      rcases pRec with ⟨evAcc, scAcc⟩
      cases hSc : M.scopeState σ with
      | none => rw [hRec, hSc] at h; simp at h
      | some sst =>
        cases hCC : capAtScope σ with
        | none => rw [hRec, hSc, hCC] at h; simp at h
        | some cCaller =>
          rw [hRec, hSc, hCC] at h
          dsimp only at h
          obtain ⟨_, h⟩ := ite_some_none_eq_some h
          injection h with hP; injection hP with h1 _; subst h1
          intro e he
          cases List.mem_cons.mp he with
          | inl hHead =>
            subst hHead
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion,
                   fun _ _ _ => CommittedEvent.noConfusion,
                   fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
          | inr hTail => exact ih hRec e hTail

theorem execCoreOp_events_characterization {s : State} {caller : ActorId} {rootPrin : PrincipalId}
    {chain? : Option (List DelegationId)} {capAtScope : ScopeId → Option CapMask}
    {isDirectHuman : Bool} {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {op : CoreOp} {evs : List CommittedEvent} {extra : Nat}
    (hExec : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin op = some (evs, extra)) :
    (∀ e ∈ evs, IsNonInitWellFormedEvent e) ∨
    (∃ vNew nodeLog privScope privLog expScope expLog inbScope inbLog anchors,
      vNew ∉ s.mat.activeNodes ∧
      anchors ≠ [] ∧
      noDupList [privScope, expScope, inbScope] = true ∧
      privScope ∉ s.mat.activeScopes ∧
      expScope ∉ s.mat.activeScopes ∧
      inbScope ∉ s.mat.activeScopes ∧
      evs = [ .evInitNode nodeLog vNew
                { homeLog := nodeLog, privScope := privScope, expScope := expScope,
                  inbScope := inbScope, recoveryAnchors := dedup anchors, recoveryEpoch := 0 }
            , .evInitScope privLog privScope (mkInitialScopeState privLog vNew .priv d0VisPriv none [rootPrin] [])
            , .evInitScope expLog expScope (mkInitialScopeState expLog vNew .exp Visibility.ownerOnly none [rootPrin] [(v0, d0DepEdgeMode)])
            , .evInitScope inbLog inbScope (mkInitialScopeState inbLog vNew .inb d0VisInb none [rootPrin] []) ]) := by
  cases op with
  | opCreateNode vNew nodeLog privScope privLog expScope expLog inbScope inbLog anchors possSigs =>
    unfold execCoreOp at hExec
    dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨hNotVAndAnch, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨hNoDup, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨hNoneAct, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    injection hExec with hPair
    injection hPair with hEvs _
    apply Or.inr
    simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at hNotVAndAnch
    have hAnchNE : anchors ≠ [] := by
      intro hNil; subst hNil; simp at hNotVAndAnch
    have hND : noDupList [privScope, expScope, inbScope] = true := by
      cases hB : noDupList [privScope, expScope, inbScope]
      · rw [hB] at hNoDup; simp at hNoDup
      · rfl
    simp only [List.any_cons, List.any_nil, Bool.or_false, Bool.or_eq_false_iff, decide_eq_false_iff_not] at hNoneAct
    exact ⟨vNew, nodeLog, privScope, privLog, expScope, expLog, inbScope, inbLog, anchors,
      hNotVAndAnch.1, hAnchNE, hND, hNoneAct.1, hNoneAct.2.1, hNoneAct.2.2, hEvs.symm⟩
  | opRotateRecoveryAnchors v newAnchors possSigs =>
    unfold execCoreOp at hExec
    dsimp only at hExec
    obtain ⟨hGuard, hExec⟩ := ite_none_eq_some hExec
    cases hNV : s.mat.nodeState v with
    | none => simp [hNV] at hExec
    | some nst =>
      simp only [hNV] at hExec
      cases hCap : capAtScope nst.expScope with
      | none => simp [hCap] at hExec
      | some cEff =>
        simp only [hCap] at hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hPair
        injection hPair with hEvs _
        subst hEvs
        apply Or.inl
        intro e he
        simp only [List.mem_singleton] at he
        subst he
        simp only [Bool.or_eq_false_iff] at hGuard
        have hAnchNE : newAnchors ≠ [] := by
          intro hNil; subst hNil; simp at hGuard
        refine ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, ?_⟩
        intro _ _ a hEq
        injection hEq with _ _ hA
        subst hA
        exact dedup_nonempty hAnchNE
  | opCreateDelegation spec =>
    unfold execCoreOp at hExec
    dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSlices : foldCreateDelegationSlices s.cfg s.mat caller capAtScope reactiveTaint? spec.id spec.scopeCapMap with
    | none => rw [hSlices] at hExec; simp at hExec
    | some pair =>
      rcases pair with ⟨sliceEvs, domScopes⟩
      rw [hSlices] at hExec
      dsimp only at hExec
      injection hExec with hPair
      injection hPair with hEvs _
      subst hEvs
      apply Or.inl
      intro e he
      cases List.mem_cons.mp he with
      | inl hHead =>
        subst hHead
        exact ⟨fun _ _ _ => CommittedEvent.noConfusion,
               fun _ _ _ => CommittedEvent.noConfusion,
               fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
      | inr hTail => exact foldCreateDelegationSlices_nonInit hSlices e hTail
  | opRevokeDelegation σ? targetLinkId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hLC : s.mat.findLinkCore targetLinkId with
    | none => simp [hLC] at hExec
    | some lc =>
      simp only [hLC] at hExec
      cases σ? with
      | some σ =>
        dsimp only at hExec
        cases hSc : s.mat.scopeState σ with
        | none => simp [hSc] at hExec
        | some sst =>
          simp only [hSc] at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
      | none =>
        dsimp only at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        apply Or.inl; intro e he
        cases List.mem_cons.mp he with
        | inl hHead =>
          subst hHead
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
        | inr hTail =>
          rw [List.mem_filterMap] at hTail
          obtain ⟨σ0, _, hOpt⟩ := hTail
          cases hSc0 : s.mat.scopeState σ0 with
          | none => simp [hSc0] at hOpt
          | some _ =>
            simp only [hSc0] at hOpt
            injection hOpt with hEq; subst hEq
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opWriteData σ k val =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => simp [hSc] at hExec
    | some sst =>
      cases hCC : capAtScope σ with
      | none => simp [hSc, hCC] at hExec
      | some _ =>
        simp only [hSc, hCC] at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        apply Or.inl; intro e he
        cases List.mem_cons.mp he with
        | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
        | inr hT => exact emitWatchEventsForWrite_nonInit _ _ _ _ _ _ e hT
  | opSetOverlay σ k cell =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => simp [hSc] at hExec
    | some sst =>
      cases hCC : capAtScope σ with
      | none => simp [hSc, hCC] at hExec
      | some _ =>
        simp only [hSc, hCC] at hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        cases cell with
        | inherit =>
          dsimp only at hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro e he
          cases List.mem_cons.mp he with
          | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
          | inr hT => exact emitWatchEventsForWrite_nonInit _ _ _ _ _ _ e hT
        | suppress =>
          dsimp only at hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro e he
          cases List.mem_cons.mp he with
          | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
          | inr hT => exact emitWatchEventsForWrite_nonInit _ _ _ _ _ _ e hT
        | localValue d =>
          dsimp only at hExec
          cases hArt : lookupReadableArtifact s.cfg s.mat caller chain? d with
          | none => rw [hArt] at hExec; simp at hExec
          | some _ =>
            rw [hArt] at hExec; dsimp only at hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            apply Or.inl; intro e he
            cases List.mem_cons.mp he with
            | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
            | inr hT => exact emitWatchEventsForWrite_nonInit _ _ _ _ _ _ e hT
  | opUnoverride σ k =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => simp [hSc] at hExec
    | some sst =>
      cases hCC : capAtScope σ with
      | none => simp [hSc, hCC] at hExec
      | some _ =>
        simp only [hSc, hCC] at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        apply Or.inl; intro e he
        cases List.mem_cons.mp he with
        | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
        | inr hT => exact emitWatchEventsForWrite_nonInit _ _ _ _ _ _ e hT
  | opTriageInbound vTgt pQSender reqId triClass closeFlag =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hExec
    | some nstTgt =>
      simp only [hNT] at hExec
      cases hSc : s.mat.scopeState nstTgt.inbScope with
      | none => simp [hSc] at hExec
      | some sstInb =>
        cases hCC : capAtScope nstTgt.inbScope with
        | none => simp [hSc, hCC] at hExec
        | some _ =>
          simp only [hSc, hCC] at hExec
          obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
          cases hInb : mapLookup (pQSender, reqId) sstInb.inbox with
          | none => simp [hInb] at hExec
          | some _ =>
            simp only [hInb] at hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            apply Or.inl; intro e he
            cases List.mem_cons.mp he with
            | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
            | inr hT => exact emitWatchEventsForWrite_nonInit _ _ _ _ _ _ e hT
  | opCommitPromotion vTgt propId payloads =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hExec
    | some nstTgt =>
      simp only [hNT] at hExec
      cases hSc : s.mat.scopeState nstTgt.expScope with
      | none => simp [hSc] at hExec
      | some sstExp =>
        cases hCC : capAtScope nstTgt.expScope with
        | none => simp [hSc, hCC] at hExec
        | some _ =>
          simp only [hSc, hCC] at hExec
          cases hPr : mapLookup propId sstExp.proposals with
          | none => simp [hPr] at hExec
          | some prop =>
            simp only [hPr] at hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
            cases hTC : transClosure s.cfg s.mat vTgt caller chain? prop.bundle payloads with
            | none => simp [hTC] at hExec
            | some pair =>
              cases pair with | mk aClos kExt =>
              simp only [hTC] at hExec
              injection hExec with hP; injection hP with hEvs _; subst hEvs
              apply Or.inl; intro e he
              cases List.mem_cons.mp he with
              | inl hH => subst hH; exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
              | inr hT =>
                rw [List.mem_flatMap] at hT
                obtain ⟨⟨_, _⟩, _, hW⟩ := hT
                exact emitWatchEventsForWrite_nonInit _ _ _ _ _ _ e hW
  | opRecoverNode v newAdmins resetVis =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNV : s.mat.nodeState v with
    | none => simp [hNV] at hExec
    | some nst =>
      simp only [hNV] at hExec
      cases h1 : s.mat.scopeState nst.privScope with
      | none => simp [h1] at hExec
      | some _ =>
        cases h2 : s.mat.scopeState nst.expScope with
        | none => simp [h1, h2] at hExec
        | some _ =>
          cases h3 : s.mat.scopeState nst.inbScope with
          | none => simp [h1, h2, h3] at hExec
          | some _ =>
            simp only [h1, h2, h3] at hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            apply Or.inl; intro e he
            simp only [List.mem_cons, List.not_mem_nil, or_false] at he
            rcases he with rfl | rfl | rfl <;>
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opManagePolicy σ patch =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => simp [hSc] at hExec
    | some _ =>
      cases hCC : capAtScope σ with
      | none => simp [hSc, hCC] at hExec
      | some _ =>
        simp only [hSc, hCC] at hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        cases patch with
        | setEnrollPolicy pol =>
          dsimp only at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro e he
          simp only [List.mem_cons, List.not_mem_nil, or_false] at he
          rcases he with rfl | rfl <;>
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
        | setCascadeSteps newCS =>
          dsimp only at hExec
          split at hExec <;> try contradiction
          split at hExec <;> try contradiction
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro e he
          simp only [List.mem_cons, List.not_mem_nil, or_false] at he
          rcases he with rfl | rfl | rfl <;>
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
        | _ =>
          dsimp only at hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opSubmitInbound vTgt reqId reqPrims payload dsh visAskRaw allowFwd =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hExec
    | some nstTgt =>
      simp only [hNT] at hExec
      cases hSc : s.mat.scopeState nstTgt.inbScope with
      | none => simp [hSc] at hExec
      | some _ =>
        simp only [hSc] at hExec
        split at hExec <;> try contradiction
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
        exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opForwardInbound vMid pQSender origId vUp newId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hM1 : s.mat.nodeState vMid with
    | none => simp [hM1] at hExec
    | some nstMid =>
      cases hM2 : s.mat.nodeState vUp with
      | none => simp [hM1, hM2] at hExec
      | some nstUp =>
        simp only [hM1, hM2] at hExec
        cases hS1 : s.mat.scopeState nstMid.inbScope with
        | none => simp [hS1] at hExec
        | some _ =>
          cases hS2 : s.mat.scopeState nstMid.expScope with
          | none => simp [hS1, hS2] at hExec
          | some _ =>
            cases hS3 : s.mat.scopeState nstUp.inbScope with
            | none => simp [hS1, hS2, hS3] at hExec
            | some _ =>
              cases hC1 : capAtScope nstMid.inbScope with
              | none => simp [hS1, hS2, hS3, hC1] at hExec
              | some _ =>
                simp only [hS1, hS2, hS3, hC1] at hExec
                split at hExec <;> try contradiction
                obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
                obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
                obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
                injection hExec with hP; injection hP with hEvs _; subst hEvs
                apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
                exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opProposePromotion vTgt propId bundle =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hExec
    | some nstTgt =>
      simp only [hNT] at hExec
      cases hS1 : s.mat.scopeState nstTgt.expScope with
      | none => simp [hS1] at hExec
      | some _ =>
        cases hC1 : capAtScope nstTgt.inbScope with
        | none => simp [hS1, hC1] at hExec
        | some _ =>
          simp only [hS1, hC1] at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opUpdateAuthBinding newRules =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
    exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opRecoverPrincipal _ _ =>
    unfold execCoreOp at hExec; simp at hExec
  | opRegisterAgent aNew pkA =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
    exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opAllocateFuel aTarget delta =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
    injection hExec with hP; injection hP with hEvs _; subst hEvs
    apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
    exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opSplitFuelToSubAgent aChild fSub =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases caller with
    | root _ => simp at hExec
    | agent _ =>
      dsimp only at hExec
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
      exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opStoreArtifact σ art =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hSc : s.mat.scopeState σ with
    | none => simp [hSc] at hExec
    | some _ =>
      cases hCC : capAtScope σ with
      | none => simp [hSc, hCC] at hExec
      | some _ =>
        simp only [hSc, hCC] at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
        exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opPublishChannel v ch cursor =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hNV : s.mat.nodeState v with
    | none => simp [hNV] at hExec
    | some nst =>
      simp only [hNV] at hExec
      cases hSc : s.mat.scopeState nst.expScope with
      | none => simp [hSc] at hExec
      | some _ =>
        cases hCC : capAtScope nst.expScope with
        | none => simp [hSc, hCC] at hExec
        | some _ =>
          simp only [hSc, hCC] at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opSetDeps v newDeps =>
    unfold execCoreOp at hExec; dsimp only at hExec
    cases hNV : s.mat.nodeState v with
    | none => simp [hNV] at hExec
    | some nst =>
      simp only [hNV] at hExec
      cases hSc : s.mat.scopeState nst.expScope with
      | none => simp [hSc] at hExec
      | some _ =>
        cases hCC : capAtScope nst.expScope with
        | none => simp [hSc, hCC] at hExec
        | some _ =>
          simp only [hSc, hCC] at hExec
          obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opBeginInvoke invId σHost dArt hReq fAlloc argVals argTaints =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSc : s.mat.scopeState σHost with
    | none => simp [hSc] at hExec
    | some _ =>
      cases hCC : capAtScope σHost with
      | none => simp [hSc, hCC] at hExec
      | some _ =>
        cases hArt : lookupReadableArtifact s.cfg s.mat caller chain? dArt with
        | none => simp [hSc, hCC, hArt] at hExec
        | some _ =>
          simp only [hSc, hCC, hArt] at hExec
          obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opEndInvoke invId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hOF : s.mat.findOpenFrame invId with
    | none => simp [hOF] at hExec
    | some triple =>
      rcases triple with ⟨_, _, _⟩
      simp only [hOF] at hExec
      obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
      injection hExec with hP; injection hP with hEvs _; subst hEvs
      apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
      exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opRequestExternalIO reqId σDst prim params =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSc : s.mat.scopeState σDst with
    | none => simp [hSc] at hExec
    | some _ =>
      cases hCC : capAtScope σDst with
      | none => simp [hSc, hCC] at hExec
      | some _ =>
        simp only [hSc, hCC] at hExec
        obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
        injection hExec with hP; injection hP with hEvs _; subst hEvs
        apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
        exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opClarifyInbound vTgt pQSender reqId newReqPrims newPayload =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hExec
    | some nstTgt =>
      simp only [hNT] at hExec
      cases hSc : s.mat.scopeState nstTgt.inbScope with
      | none => simp [hSc] at hExec
      | some sstInb =>
        simp only [hSc] at hExec
        cases hInb : mapLookup (pQSender, reqId) sstInb.inbox with
        | none => simp [hInb] at hExec
        | some _ =>
          simp only [hInb] at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opRecordPromoCheck vTgt propId expectedBundle chk =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hExec
    | some nstTgt =>
      simp only [hNT] at hExec
      cases hSc : s.mat.scopeState nstTgt.expScope with
      | none => simp [hSc] at hExec
      | some sstExp =>
        cases hCC : capAtScope nstTgt.expScope with
        | none => simp [hSc, hCC] at hExec
        | some _ =>
          simp only [hSc, hCC] at hExec
          cases hPr : mapLookup propId sstExp.proposals with
          | none => simp [hPr] at hExec
          | some _ =>
            simp only [hPr] at hExec
            obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
            injection hExec with hP; injection hP with hEvs _; subst hEvs
            apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opApprovePromotion vTgt propId expectedBundle =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at hExec
    | some nstTgt =>
      simp only [hNT] at hExec
      cases hSc : s.mat.scopeState nstTgt.expScope with
      | none => simp [hSc] at hExec
      | some sstExp =>
        simp only [hSc] at hExec
        cases hPr : mapLookup propId sstExp.proposals with
        | none => simp [hPr] at hExec
        | some _ =>
          simp only [hPr] at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opSubscribeWatch subId agent vWatch watchChain σSrc kSrc =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hNW : s.mat.nodeState vWatch with
    | none => simp [hNW] at hExec
    | some nstWatch =>
      cases hSc : s.mat.scopeState σSrc with
      | none => simp [hNW, hSc] at hExec
      | some _ =>
        simp only [hNW, hSc] at hExec
        cases hCC : capAtScope nstWatch.privScope with
        | none => simp [hCC] at hExec
        | some _ =>
          simp only [hCC] at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | opUnsubscribeWatch σSrc subId =>
    unfold execCoreOp at hExec; dsimp only at hExec
    obtain ⟨_, hExec⟩ := ite_none_eq_some hExec
    cases hSc : s.mat.scopeState σSrc with
    | none => simp [hSc] at hExec
    | some sstSrc =>
      cases hCC : capAtScope σSrc with
      | none => simp [hSc, hCC] at hExec
      | some _ =>
        simp only [hSc, hCC] at hExec
        cases hSub : mapLookup subId sstSrc.watchSubs with
        | none => simp [hSub] at hExec
        | some _ =>
          simp only [hSub] at hExec
          obtain ⟨_, hExec⟩ := ite_some_none_eq_some hExec
          injection hExec with hP; injection hP with hEvs _; subst hEvs
          apply Or.inl; intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩

theorem verifyDirectPrinAuth_nonInit {cfg : Config} {M : MatState} {p : PrincipalId}
    {auth : PrinProof} {op : CoreOp} {evs : List CommittedEvent}
    (h : verifyDirectPrinAuth cfg M p auth op = some evs) :
    ∀ e ∈ evs, IsNonInitWellFormedEvent e := by
  unfold verifyDirectPrinAuth at h
  split at h <;> try contradiction
  split at h <;> try contradiction
  · split at h <;> try contradiction
    split at h <;> try contradiction
    injection h with hEq; subst hEq; intro e he; cases he
  · split at h <;> try contradiction
    injection h with hEq; subst hEq; intro e he; simp only [List.mem_singleton] at he; subst he
    exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩

theorem verifySponsorPrinAuth_nonInit {cfg : Config} {M : MatState} {pSp : PrincipalId}
    {auth : PrinProof} {vTarget : NodeId} {pNew : PrincipalId} {evs : List CommittedEvent}
    (h : verifySponsorPrinAuth cfg M pSp auth vTarget pNew = some evs) :
    ∀ e ∈ evs, IsNonInitWellFormedEvent e := by
  unfold verifySponsorPrinAuth at h
  split at h <;> try contradiction
  split at h <;> try contradiction
  · split at h <;> try contradiction
    split at h <;> try contradiction
    injection h with hEq; subst hEq; intro e he; cases he
  · split at h <;> try contradiction
    injection h with hEq; subst hEq; intro e he; simp only [List.mem_singleton] at he; subst he
    exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩

theorem execArtifactMicroOp_nonInit {s : State} {ℓHost : LogId} {σHost : ScopeId} {ctx : InvCtx}
    {mop : ArtifactMicroOp} {evs : List CommittedEvent}
    (h : execArtifactMicroOp s ℓHost σHost ctx mop = some evs) :
    ∀ e ∈ evs, IsNonInitWellFormedEvent e := by
  cases mop with
  | mopWrite σDst k expr =>
    unfold execArtifactMicroOp at h; dsimp only at h
    cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst with
    | none => simp [hLA] at h
    | some pL =>
      cases pL with | mk _ _ =>
      cases hSc : s.mat.scopeState σDst with
      | none => simp [hLA, hSc] at h
      | some _ =>
        simp only [hLA, hSc] at h
        obtain ⟨_, h⟩ := ite_some_none_eq_some h
        injection h with hEq; subst hEq
        intro e he
        rcases List.mem_cons.mp he with rfl | h1
        · exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
        · rcases List.mem_cons.mp h1 with rfl | h2
          · exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
          · exact emitWatchEventsForWrite_nonInit _ _ _ _ _ _ e h2
  | mopDelegate spec =>
    unfold execArtifactMicroOp at h; dsimp only at h
    let hLiveFn : ScopeId → Option CapMask := fun σ =>
      match liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
      | some (_, cLive) => some (CapMask.meet ctx.cap cLive)
      | none => none
    let checkFT (dst : DeclassTarget) : Bool :=
      ctx.taintedBy.all fun σSrc =>
        match dst with
        | .toScope σDst =>
          if σSrc == σDst then true
          else match hLiveFn σSrc with | some hS => decide ((σSrc, dst) ∈ hS.declassifyEdges) | none => false
        | _ => match hLiveFn σSrc with | some hS => decide ((σSrc, dst) ∈ hS.declassifyEdges) | none => false
    change (match execCoreOp s ctx.caller ctx.rootPrin ctx.chain? hLiveFn false none none (.artifactOp ctx.hopBudget) (.opCreateDelegation spec) with
      | some (evs, _) =>
        if checkFT (.toScope σHost) && (spec.scopeCapMap.all fun (σ, _) => checkFT (.toScope σ)) then
          some (CommittedEvent.evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy :: evs)
        else none
      | none => none) = some evs at h
    cases hEx : execCoreOp s ctx.caller ctx.rootPrin ctx.chain? hLiveFn false none none (.artifactOp ctx.hopBudget) (.opCreateDelegation spec) with
    | none => simp [hEx] at h
    | some pair =>
      cases pair with | mk dEvs extra =>
      simp only [hEx] at h
      obtain ⟨_, h⟩ := ite_some_none_eq_some h
      injection h with hEq; subst hEq
      cases execCoreOp_events_characterization hEx with
      | inl hAll =>
        intro e he
        rcases List.mem_cons.mp he with rfl | hTail
        · exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
        · exact hAll e hTail
      | inr hImpossible =>
        exfalso
        unfold execCoreOp at hEx; dsimp only at hEx
        obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
        obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
        obtain ⟨_, hEx⟩ := ite_none_eq_some hEx
        split at hEx <;> try contradiction
        injection hEx with hP; injection hP with hEvEq _
        obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, _, _, hBatch⟩ := hImpossible
        rw [← hEvEq] at hBatch; cases hBatch
  | mopRead σ k dstReg =>
    unfold execArtifactMicroOp at h; dsimp only at h
    cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
    | none => simp [hLA] at h
    | some pL =>
      cases pL with | mk _ _ =>
      cases hCR : checkScopeRead s.cfg s.mat ctx.caller ctx.chain? σ with
      | none => simp [hLA, hCR] at h
      | some _ =>
        cases hSc : s.mat.scopeState σ with
        | none => simp [hLA, hCR, hSc] at h
        | some _ =>
          simp only [hLA, hCR, hSc] at h
          obtain ⟨_, h⟩ := ite_none_eq_some h
          injection h with hEq; subst hEq
          intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | mopEmitAsk vTgt reqId reqPrims visAskRaw allowFwd expr =>
    unfold execArtifactMicroOp at h; dsimp only at h
    cases hNT : s.mat.nodeState vTgt with
    | none => simp [hNT] at h
    | some nstTgt =>
      simp only [hNT] at h
      cases hSc : s.mat.scopeState nstTgt.inbScope with
      | none => simp [hSc] at h
      | some _ =>
        simp only [hSc] at h
        split at h <;> try contradiction
        obtain ⟨_, h⟩ := ite_none_eq_some h
        obtain ⟨_, h⟩ := ite_none_eq_some h
        obtain ⟨_, h⟩ := ite_some_none_eq_some h
        injection h with hEq; subst hEq
        intro e he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
        rcases he with rfl | rfl <;>
        exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | mopExternalIO reqId σDst prim expr =>
    unfold execArtifactMicroOp at h; dsimp only at h
    obtain ⟨_, h⟩ := ite_none_eq_some h
    cases hSc : s.mat.scopeState σDst with
    | none => simp [hSc] at h
    | some _ =>
      cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σDst with
      | none => simp [hSc, hLA] at h
      | some pL =>
        cases pL with | mk _ _ =>
        simp only [hSc, hLA] at h
        obtain ⟨_, h⟩ := ite_some_none_eq_some h
        injection h with hEq; subst hEq
        intro e he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
        rcases he with rfl | rfl <;>
        exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | mopManagePolicy σ patch =>
    unfold execArtifactMicroOp at h; dsimp only at h
    cases patch with
    | setEnrollPolicy _ => simp at h
    | setCascadeSteps _ => simp at h
    | _ =>
      dsimp only at h
      cases hSc : s.mat.scopeState σ with
      | none => rw [hSc] at h; simp at h
      | some _ =>
        cases hLA : liveAuthOnScope s.cfg s.mat ctx.caller ctx.chain? σ with
        | none => rw [hSc, hLA] at h; simp at h
        | some pL =>
          cases pL with | mk _ _ =>
          rw [hSc, hLA] at h; dsimp only at h
          obtain ⟨_, h⟩ := ite_some_none_eq_some h
          injection h with hEq; subst hEq
          intro e he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
          rcases he with rfl | rfl <;>
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | mopMutateAuthBinding _ _ => simp [execArtifactMicroOp] at h
  | mopRecoverNode _ _ _ => simp [execArtifactMicroOp] at h
  | mopForgeObservation _ _ _ => simp [execArtifactMicroOp] at h

theorem applyCoreOpWithPrefix_preserves_placement {s : State}
    (preEvs opEvs : List CommittedEvent) {caller : ActorId} {rootPrin : PrincipalId}
    {chain? : Option (List DelegationId)} {capAtScope : ScopeId → Option CapMask}
    {isDirectHuman : Bool} {scopeRecNode? : Option NodeId} {reactiveTaint? : Option ScopeId}
    {hopOrigin : HopOrigin} {op : CoreOp} {extra : Nat}
    (hP : MatPlacementWF s.cfg s.mat)
    (hPre : ∀ e ∈ preEvs, IsNonInitWellFormedEvent e)
    (hExec : execCoreOp s caller rootPrin chain? capAtScope isDirectHuman scopeRecNode? reactiveTaint? hopOrigin op = some (opEvs, extra)) :
    MatPlacementWF s.cfg ((commitEvents s (preEvs ++ opEvs)).mat) := by
  unfold commitEvents
  dsimp only
  rw [List.map_append, List.foldl_append]
  let Mpre := (preEvs.map (fun e => (eventStream e, e))).foldl (applyGlobal s.cfg) s.mat
  have hPpre : MatPlacementWF s.cfg Mpre := foldNonInitEvents_preserves_placement s.cfg s.mat preEvs hP hPre
  cases execCoreOp_events_characterization hExec with
  | inl hOpNonInit =>
    exact foldNonInitEvents_preserves_placement s.cfg Mpre opEvs hPpre hOpNonInit
  | inr hCreate =>
    obtain ⟨vNew, nodeLog, privScope, privLog, expScope, expLog, inbScope, inbLog, anchors,
      hFV, hAnc, hDist, hFP, hFE, hFI, hEvsEq⟩ := hCreate
    subst hEvsEq
    obtain ⟨hNodesIff, hScopesIff⟩ := nonInit_preserves_active_membership preEvs hP hPre
    have hFV' : vNew ∉ Mpre.activeNodes := fun h => hFV ((hNodesIff vNew).mp h)
    have hFP' : privScope ∉ Mpre.activeScopes := fun h => hFP ((hScopesIff privScope).mp h)
    have hFE' : expScope ∉ Mpre.activeScopes := fun h => hFE ((hScopesIff expScope).mp h)
    have hFI' : inbScope ∉ Mpre.activeScopes := fun h => hFI ((hScopesIff inbScope).mp h)
    exact opCreateNode_batch_preserves_placement s.cfg Mpre vNew nodeLog privScope privLog
      expScope expLog inbScope inbLog anchors rootPrin hPpre hFV' hAnc hDist hFP' hFE' hFI'

theorem step_preserves_placement {s s' : State} {lbl : Label}
    (hP : MatPlacementWF s.cfg s.mat)
    (hStep : step s lbl = some s') :
    MatPlacementWF s'.cfg s'.mat := by
  have hCfg := step_preserves_cfg hStep
  rw [hCfg]
  unfold step at hStep
  cases lbl with
  | lblEnrollPrincipal pNew initBind pkPrec sigSelf sponsor? =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hPol : (s.mat.bnd s.cfg).enrollPolicy with
    | openSelfEnrollment =>
      rw [hPol] at hStep; dsimp only at hStep
      injection hStep with hEq; subst hEq
      apply foldNonInitEvents_preserves_placement s.cfg s.mat _ hP
      intro e he
      simp only [List.nil_append, List.mem_cons, List.not_mem_nil, or_false] at he
      rcases he with rfl | rfl <;>
      exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
    | stewardSponsored σS =>
      rw [hPol] at hStep; dsimp only at hStep
      cases hSP : sponsor? with
      | none => rw [hSP] at hStep; simp at hStep
      | some spPair =>
        rcases spPair with ⟨pSp, spProof⟩
        cases hSS : s.mat.scopeState σS with
        | none => rw [hSP, hSS] at hStep; simp at hStep
        | some sstS =>
          rw [hSP, hSS] at hStep; dsimp only at hStep
          by_cases hAdm : pSp ∈ sstS.admins
          · simp only [hAdm, decide_true, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hStep
            cases hAuth : verifySponsorPrinAuth s.cfg s.mat pSp spProof sstS.owner pNew with
            | none => rw [hAuth] at hStep; simp at hStep
            | some spEvs =>
              rw [hAuth] at hStep; dsimp only at hStep
              injection hStep with hEq; subst hEq
              apply foldNonInitEvents_preserves_placement s.cfg s.mat _ hP
              intro e he
              cases List.mem_append.mp he with
              | inl h1 => exact verifySponsorPrinAuth_nonInit hAuth e h1
              | inr h2 =>
                simp only [List.mem_cons, List.not_mem_nil, or_false] at h2
                rcases h2 with rfl | rfl <;>
                exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
          · simp [hAdm] at hStep
  | lblAuthInit reqId p dVer iss sub extProof pkEph sigInit =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    split at hStep <;> try contradiction
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    split at hStep <;> try contradiction
    injection hStep with hEq; subst hEq
    apply foldNonInitEvents_preserves_placement s.cfg s.mat _ hP
    intro e he; simp only [List.mem_singleton] at he; subst he
    exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | lblAuthComplete p reqId tokNew sigEph =>
    dsimp only at hStep
    cases hPA : mapLookup reqId (s.mat.bnd s.cfg).pendingAuth with
    | none => simp [hPA] at hStep
    | some _ =>
      cases hPS : s.mat.prinState s.cfg p with
      | none => simp [hPA, hPS] at hStep
      | some _ =>
        simp only [hPA, hPS] at hStep
        obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
        injection hStep with hEq; subst hEq
        apply foldNonInitEvents_preserves_placement s.cfg s.mat _ hP
        intro e he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
        rcases he with rfl | rfl <;>
        exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | lblPrincipal p auth op =>
    cases auth with
    | prinRecSig pkPrec sig =>
      dsimp only at hStep
      cases op with
      | opRecoverPrincipal newRules newPkPrec =>
        cases hPS : s.mat.prinState s.cfg p with
        | none => rw [hPS] at hStep; simp at hStep
        | some _ =>
          rw [hPS] at hStep; dsimp only at hStep
          obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
          injection hStep with hEq; subst hEq
          apply foldNonInitEvents_preserves_placement s.cfg s.mat _ hP
          intro e he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
          rcases he with rfl | rfl <;>
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
      | _ => simp at hStep
    | scopeRecSig v pkRec sig =>
      dsimp only at hStep
      cases hNV : s.mat.nodeState v with
      | none => simp [hNV] at hStep
      | some nst =>
        simp only [hNV] at hStep
        obtain ⟨_, hStep⟩ := ite_some_none_eq_some hStep
        cases hEx : execCoreOp s (.root p) p none
            (fun σ => if σ ∈ s.mat.nodeScopes v then some (recoveryMaskForNode s.mat v) else none)
            true (some v) none .directOrDelegated op with
        | none => rw [hEx] at hStep; simp at hStep
        | some pair =>
          cases pair with | mk opEvs extra =>
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq; subst hEq
          have hPre : ∀ e ∈ [CommittedEvent.evIncRecoveryEpoch nst.homeLog v], IsNonInitWellFormedEvent e := by
            intro e he; simp only [List.mem_singleton] at he; subst he
            exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
          exact applyCoreOpWithPrefix_preserves_placement [CommittedEvent.evIncRecoveryEpoch nst.homeLog v] opEvs hP hPre hEx
    | activeSess tok =>
      dsimp only at hStep
      cases hAuth : verifyDirectPrinAuth s.cfg s.mat p (.activeSess tok) op with
      | none => rw [hAuth] at hStep; simp at hStep
      | some authEvs =>
        rw [hAuth] at hStep; dsimp only at hStep
        cases hEx : execCoreOp s (.root p) p none (fun σ => some (rootAuthOnScope s.cfg s.mat p σ))
            true none none .directOrDelegated op with
        | none => rw [hEx] at hStep; simp at hStep
        | some pair =>
          cases pair with | mk opEvs extra =>
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq; subst hEq
          exact applyCoreOpWithPrefix_preserves_placement authEvs opEvs hP (verifyDirectPrinAuth_nonInit hAuth) hEx
    | bootSig pk sig =>
      dsimp only at hStep
      cases hAuth : verifyDirectPrinAuth s.cfg s.mat p (.bootSig pk sig) op with
      | none => rw [hAuth] at hStep; simp at hStep
      | some authEvs =>
        rw [hAuth] at hStep; dsimp only at hStep
        cases hEx : execCoreOp s (.root p) p none (fun σ => some (rootAuthOnScope s.cfg s.mat p σ))
            true none none .directOrDelegated op with
        | none => rw [hEx] at hStep; simp at hStep
        | some pair =>
          cases pair with | mk opEvs extra =>
          rw [hEx] at hStep; dsimp only at hStep
          injection hStep with hEq; subst hEq
          exact applyCoreOpWithPrefix_preserves_placement authEvs opEvs hP (verifyDirectPrinAuth_nonInit hAuth) hEx
  | lblDelegated a chain sess op =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => rw [hStA] at hStep; simp at hStep
    | some stAg =>
      rw [hStA] at hStep; dsimp only at hStep
      cases hAst : mapLookup a stAg.agents with
      | none => rw [hAst] at hStep; simp at hStep
      | some ast =>
        rw [hAst] at hStep; dsimp only at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases chain with
        | nil => simp at hStep
        | cons firstId restChain =>
          dsimp only at hStep
          cases hFC : s.mat.findLinkCore firstId with
          | none => rw [hFC] at hStep; simp at hStep
          | some firstCore =>
            rw [hFC] at hStep; dsimp only at hStep
            cases hDel : firstCore.delegator with
            | agent _ => rw [hDel] at hStep; simp at hStep
            | root p0 =>
              rw [hDel] at hStep; dsimp only at hStep
              cases hLcs : collectActiveLinkCores s.cfg s.mat (firstId :: restChain) with
              | none => rw [hLcs] at hStep; simp at hStep
              | some lcs =>
                cases hEx : execCoreOp s (.agent a) p0 (some (firstId :: restChain))
                    (chainRootCapFn s.cfg s.mat a p0 (firstId :: restChain))
                    false none none .directOrDelegated op with
                | none => rw [hLcs, hEx] at hStep; simp at hStep
                | some pair =>
                  cases pair with | mk opEvs extra =>
                  rw [hLcs, hEx] at hStep; dsimp only at hStep
                  obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                  injection hStep with hEq; subst hEq
                  have hPre : ∀ e ∈ ([CommittedEvent.evIncAgentNonce (agentLog a) a,
                      CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extra)] ++
                      lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id)),
                      IsNonInitWellFormedEvent e := by
                    intro e he
                    cases List.mem_append.mp he with
                    | inl h1 =>
                      simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
                      rcases h1 with rfl | rfl <;>
                      exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
                    | inr h2 =>
                      rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2
                      exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
                  exact applyCoreOpWithPrefix_preserves_placement _ opEvs hP hPre hEx
  | lblAgentRevoke a sess σ? targetLinkId =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => simp [hStA] at hStep
    | some stAg =>
      simp only [hStA] at hStep
      cases hAst : mapLookup a stAg.agents with
      | none => simp [hAst] at hStep
      | some _ =>
        simp only [hAst] at hStep
        obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
        cases hLC : s.mat.findLinkCore targetLinkId with
        | none => simp [hLC] at hStep
        | some lc =>
          simp only [hLC] at hStep
          obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
          cases σ? with
          | some σ =>
            dsimp only at hStep
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases hSc : s.mat.scopeState σ with
            | none => simp [hSc] at hStep
            | some _ =>
              simp only [hSc] at hStep
              injection hStep with hEq; subst hEq
              apply foldNonInitEvents_preserves_placement s.cfg s.mat _ hP
              intro e he; simp only [List.mem_cons, List.not_mem_nil, or_false] at he
              rcases he with rfl | rfl | rfl <;>
              exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
          | none =>
            dsimp only at hStep
            injection hStep with hEq; subst hEq
            apply foldNonInitEvents_preserves_placement s.cfg s.mat _ hP
            intro e he
            cases List.mem_append.mp he with
            | inl h1 =>
              simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
              rcases h1 with rfl | rfl | rfl <;>
              exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
            | inr h2 =>
              rw [List.mem_filterMap] at h2; obtain ⟨σ0, _, hOpt⟩ := h2
              cases hSc0 : s.mat.scopeState σ0 with
              | none => simp [hSc0] at hOpt
              | some _ =>
                simp only [hSc0] at hOpt
                injection hOpt with hE; subst hE
                exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
  | lblReactive evId a chainAct sess rop =>
    dsimp only at hStep
    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
    cases hStA : mapLookup (agentLog a) s.mat.streams with
    | none => simp [hStA] at hStep
    | some stAg =>
      cases hWE : s.mat.findWatchEvent evId with
      | none => simp [hStA, hWE] at hStep
      | some triple =>
        rcases triple with ⟨ℓSrc, σSrc, wev⟩
        simp only [hStA, hWE] at hStep
        cases hAst : mapLookup a stAg.agents with
        | none => simp [hAst] at hStep
        | some ast =>
          cases hSS : s.mat.scopeState σSrc with
          | none => simp [hAst, hSS] at hStep
          | some sstSrc =>
            simp only [hAst, hSS] at hStep
            obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
            cases hEC : evalChain s.cfg s.mat (.agent a) wev.watchChain σSrc with
            | none => simp [hEC] at hStep
            | some wTriple =>
              rcases wTriple with ⟨pWatch, _, _⟩
              cases hCR : checkScopeRead s.cfg s.mat (.agent a) (some wev.watchChain) σSrc with
              | none => simp [hEC, hCR] at hStep
              | some _ =>
                simp only [hEC, hCR] at hStep
                obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                cases hLcs : collectActiveLinkCores s.cfg s.mat chainAct with
                | none => rw [hLcs] at hStep; simp at hStep
                | some lcs =>
                  cases hEx : execCoreOp s (.agent a) pWatch (some chainAct)
                      (chainRootCapFn s.cfg s.mat a pWatch chainAct)
                      false none (reactiveTaintOpt sstSrc σSrc)
                      (.reactive wev.hopsRem) rop with
                  | none => rw [hLcs, hEx] at hStep; simp at hStep
                  | some pair =>
                    cases pair with | mk opEvs extra =>
                    rw [hLcs, hEx] at hStep; dsimp only at hStep
                    obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
                    injection hStep with hEq; subst hEq
                    have hPre : ∀ e ∈ ([CommittedEvent.evIncAgentNonce (agentLog a) a,
                        CommittedEvent.evSpendAgentFuel (agentLog a) a (1 + extra),
                        CommittedEvent.evWatchConsumed ℓSrc σSrc evId] ++
                        lcs.map (fun lc => CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id)),
                        IsNonInitWellFormedEvent e := by
                      intro e he
                      cases List.mem_append.mp he with
                      | inl h1 =>
                        simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
                        rcases h1 with rfl | rfl | rfl <;>
                        exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
                      | inr h2 =>
                        rw [List.mem_map] at h2; obtain ⟨_, _, rfl⟩ := h2
                        exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
                    exact applyCoreOpWithPrefix_preserves_placement _ opEvs hP hPre hEx
  | lblArtifactOp invId mop =>
    dsimp only at hStep
    cases hOF : s.mat.findOpenFrame invId with
    | none => simp [hOF] at hStep
    | some fTriple =>
      rcases fTriple with ⟨ℓHost, σHost, ctx⟩
      simp only [hOF] at hStep
      cases hLH : mapLookup ℓHost s.mat.streams with
      | none => simp [hLH] at hStep
      | some stHost =>
        simp only [hLH] at hStep
        cases hSH : mapLookup σHost stHost.scopes with
        | none => simp [hSH] at hStep
        | some _ =>
          simp only [hSH] at hStep
          obtain ⟨_, hStep⟩ := ite_none_eq_some hStep
          cases hMop : execArtifactMicroOp s ℓHost σHost ctx mop with
          | none => simp [hMop] at hStep
          | some evs =>
            simp only [hMop] at hStep
            injection hStep with hEq; subst hEq
            exact foldNonInitEvents_preserves_placement s.cfg s.mat evs hP (execArtifactMicroOp_nonInit hMop)
  | lblBoundary bev =>
    cases bev with
    | clockTick bseal tNew =>
      dsimp only at hStep
      split at hStep <;> try contradiction
      injection hStep with hEq; subst hEq
      apply foldNonInitEvents_preserves_placement s.cfg s.mat _ hP
      intro e he; simp only [List.mem_singleton] at he; subst he
      exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
    | boundaryObs bseal reqId prim outcome =>
      dsimp only at hStep
      split at hStep <;> try contradiction
      split at hStep
      · split at hStep <;> try contradiction
        cases outcome <;> dsimp only at hStep
        · contradiction
        · split at hStep <;> try contradiction
          injection hStep with hEq; subst hEq
          apply foldNonInitEvents_preserves_placement s.cfg s.mat _ hP
          intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
        · injection hStep with hEq; subst hEq
          apply foldNonInitEvents_preserves_placement s.cfg s.mat _ hP
          intro e he; simp only [List.mem_singleton] at he; subst he
          exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩
      · split at hStep <;> try contradiction
        split at hStep <;> try contradiction
        split at hStep <;> try contradiction
        injection hStep with hEq; subst hEq
        apply foldNonInitEvents_preserves_placement s.cfg s.mat _ hP
        intro e he; simp only [List.mem_singleton] at he; subst he
        exact ⟨fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ => CommittedEvent.noConfusion, fun _ _ _ hc => CommittedEvent.noConfusion hc⟩

theorem Steps_preserves_placement_and_WF {s s' : State} {trace : List Label}
    (hValid : s.cfg.valid = true)
    (hMat : s.mat = materialize s.cfg s.log)
    (hTag : ∀ p ∈ s.log, p.1 = eventStream p.2)
    (hP : MatPlacementWF s.cfg s.mat)
    (hSteps : Steps s trace s') :
    MatPlacementWF s'.cfg s'.mat ∧ WF s' := by
  induction hSteps with
  | nil st =>
    exact ⟨hP, WF_of_Placement st hValid hMat hTag hP⟩
  | @cons s0 s1 s2 lbl rest hStep _ ih =>
    obtain ⟨evs, hCommit⟩ := step_eq_commitEvents hStep
    have hCfg1 : s1.cfg = s0.cfg := step_preserves_cfg hStep
    have hValid1 : s1.cfg.valid = true := by rw [hCfg1]; exact hValid
    have hMat1 : s1.mat = materialize s1.cfg s1.log := by
      rw [hCommit]; exact commitEvents_preserves_mat s0 evs hMat
    have hTag1 : ∀ p ∈ s1.log, p.1 = eventStream p.2 := by
      rw [hCommit]; exact commitEvents_preserves_tags s0 evs hTag
    have hP1 : MatPlacementWF s1.cfg s1.mat := step_preserves_placement hP hStep
    exact ih hValid1 hMat1 hTag1 hP1

theorem reachable_placement_and_WF {cfg : Config} {s : State}
    (hReach : Reachable cfg s) :
    s.cfg = cfg ∧ MatPlacementWF s.cfg s.mat ∧ WF s := by
  obtain ⟨hValid, trace, hSteps⟩ := hReach
  have hCfgEq : s.cfg = cfg := Steps_preserves_cfg hSteps
  have hP0 : MatPlacementWF cfg (initState cfg).mat := initMat_placementWF cfg hValid
  obtain ⟨hPs, hWFs⟩ :=
    Steps_preserves_placement_and_WF hValid rfl (fun _ h => by cases h) hP0 hSteps
  exact ⟨hCfgEq, hPs, hWFs⟩

theorem reachable_WF {cfg : Config} {s : State} (hReach : Reachable cfg s) : WF s :=
  (reachable_placement_and_WF hReach).2.2

end Softland
