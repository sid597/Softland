import Machine.Laws.C_StoredCode
import Machine.Contract

/-!
# Section C (stored code): tier 2, `aStoredRuleCanOnlyRefuse` (run 5)

Not closed here. Run 4's helpers (`Ed3/C_StoredCode_Proofs2.lean`) are copied
with their text: appending one fresh item `it` to `started` leaves every walk
of `find` that never meets `it.id` as it was, at the same fuel, and leaves a
slot that is not `it`'s as it was.

New on the frozen core: the fuel step run 4 stopped on. Where the line's
items keep `hangsOnEarlier` (part of `State.sound`), what an item hangs on
comes first in the list (`src_earlier0`, on the place `rk` of the first item
of an id), so `chainLive`, `ancestors _ true` and `rootHolder` give the same
answer at every fuel above that place (`*_fuel`). With the copies, `stands`,
`hangsUnder` and `chainLength` read the line with `it` appended as they read
it without (`stands_append`, `hangsUnder_append`, `chainLength_append`), at
the fuel `started.length + 1` each one gives itself.

What is left (see `R5/sections/C_StoredCode-reprove2.md`): that every reached
line keeps `hangsOnEarlier` (`whatHangsHangsOnAnEarlierSource Table.v5`,
stated in `Reached.lean`, proved nowhere), and the congruence of `judge`
itself, read by read, through `judge_eq` and `refuser_eq`.

No `sorry`, no `native_decide`, no axiom.
-/

namespace Machine.Proofs.Ed4.C_StoredCode2
open Machine

/-! ## Run 4's helpers, copied -/

/-- No item of `l` names `i` as its source. -/
def srcFree (l : List Item) (i : Id) : Prop := ∀ x ∈ l, x.src ≠ some i

theorem find_append_ne {l : List Item} {it : Item} {i : Id} (h : it.id ≠ i) :
    find (l ++ [it]) i = find l i := by
  unfold find
  rw [List.find?_append]
  cases hf : l.find? (fun x => x.id == i) with
  | some x => rfl
  | none => simp [h]

theorem find_mem {l : List Item} {i : Id} {x : Item} (h : find l i = some x) : x ∈ l :=
  List.mem_of_find?_eq_some h

/-- `chainLive` at the same fuel does not see a fresh item no one hangs on. -/
theorem chainLive_append {l : List Item} {it : Item} (e : List Id) (hs : srcFree l it.id) :
    ∀ (n : Nat) (i : Id), it.id ≠ i → chainLive (l ++ [it]) e n i = chainLive l e n i
  | 0, _, _ => rfl
  | n + 1, i, hi => by
    simp only [chainLive, find_append_ne hi]
    cases hf : find l i with
    | none => rfl
    | some x =>
      simp only
      have hx := hs x (find_mem hf)
      cases hsrc : x.src with
      | none => rfl
      | some j =>
        have hj : it.id ≠ j := fun h => hx (by rw [hsrc, h])
        simp only [chainLive_append e hs n j hj]

theorem ancestors_append {l : List Item} {it : Item} (b : Bool) (hs : srcFree l it.id) :
    ∀ (n : Nat) (i : Id), it.id ≠ i → ancestors (l ++ [it]) b n i = ancestors l b n i
  | 0, _, _ => rfl
  | n + 1, i, hi => by
    simp only [ancestors, find_append_ne hi]
    cases hf : find l i with
    | none => rfl
    | some x =>
      simp only
      have hx := hs x (find_mem hf)
      cases hsrc : x.src with
      | none => rfl
      | some j =>
        have hj : it.id ≠ j := fun h => hx (by rw [hsrc, h])
        simp only [ancestors_append b hs n j hj]

theorem rootHolder_append {l : List Item} {it : Item} (hs : srcFree l it.id) :
    ∀ (n : Nat) (i : Id), it.id ≠ i → rootHolder (l ++ [it]) n i = rootHolder l n i
  | 0, _, _ => rfl
  | n + 1, i, hi => by
    simp only [rootHolder, find_append_ne hi]
    cases hf : find l i with
    | none => rfl
    | some x =>
      simp only
      have hx := hs x (find_mem hf)
      cases hsrc : x.src with
      | none => rfl
      | some j =>
        have hj : it.id ≠ j := fun h => hx (by rw [hsrc, h])
        simp only [rootHolder_append hs n j hj]

/-- Every walk of `ancestors` from an id other than `it.id` stays off `it.id`. -/
theorem not_mem_ancestors {l : List Item} {it : Item} (b : Bool) (hs : srcFree l it.id) :
    ∀ (n : Nat) (i : Id), it.id ∉ ancestors l b n i
  | 0, _ => by simp [ancestors]
  | n + 1, i => by
    simp only [ancestors]
    cases hf : find l i with
    | none => simp
    | some x =>
      simp only
      have hx := hs x (find_mem hf)
      split
      · simp
      · cases hsrc : x.src with
        | none => simp
        | some j =>
          simp only [List.mem_cons, not_or]
          exact ⟨fun h => hx (by rw [hsrc, h]), not_mem_ancestors b hs n j⟩

/-- A slot other than the fresh item's reads the same. -/
theorem slotItems_append {l : List Item} {it : Item} {k : Kind} {pl : Place}
    {sl : Option (Nat × Nat)} (h : ¬ (it.kind = k ∧ it.place = pl ∧ it.slot = sl)) :
    slotItems (l ++ [it]) k pl sl = slotItems l k pl sl := by
  unfold slotItems
  rw [List.filter_append]
  have : (it.kind == k && it.place == pl && it.slot == sl) = false := by
    simp only [Bool.and_eq_false_iff, beq_eq_false_iff_ne]
    by_cases h1 : it.kind = k
    · by_cases h2 : it.place = pl
      · exact .inr (fun h3 => h ⟨h1, h2, h3⟩)
      · exact .inl (.inr h2)
    · exact .inl (.inl h1)
  simp [List.filter_cons, this]

/-- The fresh item's own slot, empty before it, holds only it. -/
theorem slotItems_append_own {l : List Item} {it : Item}
    (h : slotItems l it.kind it.place it.slot = []) :
    slotItems (l ++ [it]) it.kind it.place it.slot = [it] := by
  unfold slotItems at h ⊢
  rw [List.filter_append, h]
  simp

/-- An item of `l` is the latest of its slot after the fresh item as before,
where the fresh item's slot was empty. -/
theorem isLatest_append {l : List Item} {it x : Item} (hx : x ∈ l)
    (h : slotItems l it.kind it.place it.slot = []) :
    isLatest (l ++ [it]) x = isLatest l x := by
  unfold isLatest
  by_cases hk : it.kind = x.kind ∧ it.place = x.place ∧ it.slot = x.slot
  · exfalso
    obtain ⟨h1, h2, h3⟩ := hk
    have : x ∈ slotItems l it.kind it.place it.slot := by
      unfold slotItems
      simp [List.mem_filter, hx, h1, h2, h3]
    rw [h] at this
    exact List.not_mem_nil this
  · rw [slotItems_append hk]

/-! ## The fuel: a walk up what hangs ends before the line does (run 5) -/

/-- The place of the first item of `l` with id `i` (`l.length` when none). -/
def rk : List Item → Id → Nat
  | [], _ => 0
  | it :: rest, i => if it.id == i then 0 else rk rest i + 1

theorem find_cons (it : Item) (rest : List Item) (i : Id) :
    find (it :: rest) i = if it.id == i then some it else find rest i := by
  unfold find
  rw [List.find?_cons]
  cases h : (it.id == i) <;> simp

/-- `rk` never passes the length. -/
theorem rk_le : ∀ (l : List Item) (i : Id), rk l i ≤ l.length
  | [], _ => by simp [rk]
  | it :: rest, i => by
    simp only [rk, List.length_cons]
    split
    · omega
    · have := rk_le rest i; omega

/-- Under `hangsOnEarlier`, what an item hangs on comes first in the list, or
was seen before it. -/
theorem src_earlier : ∀ (l : List Item) (seen : List (Id × Kind)),
    hangsOnEarlier l seen = true → ∀ (i j : Id) (x : Item), find l i = some x →
    x.hangs = true → x.src = some j →
    seen.any (fun p => p.1 == j) = true ∨ rk l j < rk l i
  | [], _, _, i, j, x, hf, _, _ => by simp [find] at hf
  | it :: rest, seen, H, i, j, x, hf, hh, hs => by
    simp only [hangsOnEarlier, Bool.and_eq_true] at H
    obtain ⟨H1, H2⟩ := H
    rw [find_cons] at hf
    by_cases hi : it.id = i
    · simp [hi] at hf
      subst hf
      left
      rw [hh, hs] at H1
      simp only [Bool.not_true, Bool.false_or, Option.any_some, List.any_eq_true,
        Bool.and_eq_true, beq_iff_eq] at H1
      obtain ⟨p, hp, hp1, _⟩ := H1
      simp only [List.any_eq_true, beq_iff_eq]
      exact ⟨p, hp, hp1⟩
    · have hne : (it.id == i) = false := by simpa using hi
      simp only [hne] at hf
      rcases src_earlier rest _ H2 i j x hf hh hs with h | h
      · simp only [List.any_cons, Bool.or_eq_true, beq_iff_eq] at h
        rcases h with h | h
        · right
          simp only [rk]
          by_cases hi' : it.id = i <;> simp_all
        · left; exact h
      · right
        simp only [rk]
        have hi2 : (it.id == i) = false := by simpa using hi
        by_cases hj : it.id = j
        · have hj2 : (it.id == j) = true := by simpa using hj
          rw [hj2, hi2]; simp
        · have hj2 : (it.id == j) = false := by simpa using hj
          rw [hj2, hi2]; simp; omega

theorem src_earlier0 {l : List Item} (H : hangsOnEarlier l [] = true) {i j : Id} {x : Item}
    (hf : find l i = some x) (hh : x.hangs = true) (hs : x.src = some j) : rk l j < rk l i := by
  rcases src_earlier l [] H i j x hf hh hs with h | h
  · simp at h
  · exact h

theorem chainLive_fuel {l : List Item} (e : List Id) (H : hangsOnEarlier l [] = true) :
    ∀ (n m : Nat) (i : Id), rk l i < n → rk l i < m → chainLive l e n i = chainLive l e m i
  | 0, _, _, h, _ => absurd h (Nat.not_lt_zero _)
  | _ + 1, 0, _, _, h => absurd h (Nat.not_lt_zero _)
  | n + 1, m + 1, i, hn, hm => by
    simp only [chainLive]
    cases hf : find l i with
    | none => rfl
    | some x =>
      simp only
      cases hh : x.hangs with
      | false => rfl
      | true =>
        cases hs : x.src with
        | none => rfl
        | some j =>
          have := src_earlier0 H hf hh hs
          simp only [chainLive_fuel e H n m j (by omega) (by omega)]

theorem ancestors_fuel {l : List Item} (H : hangsOnEarlier l [] = true) :
    ∀ (n m : Nat) (i : Id), rk l i < n → rk l i < m →
      ancestors l true n i = ancestors l true m i
  | 0, _, _, h, _ => absurd h (Nat.not_lt_zero _)
  | _ + 1, 0, _, _, h => absurd h (Nat.not_lt_zero _)
  | n + 1, m + 1, i, hn, hm => by
    simp only [ancestors]
    cases hf : find l i with
    | none => rfl
    | some x =>
      simp only
      cases hh : x.hangs with
      | false => rfl
      | true =>
        simp only [Bool.not_true, Bool.and_false, Bool.false_eq_true, ↓reduceIte]
        cases hs : x.src with
        | none => rfl
        | some j =>
          have := src_earlier0 H hf hh hs
          simp only [ancestors_fuel H n m j (by omega) (by omega)]

theorem rootHolder_fuel {l : List Item} (H : hangsOnEarlier l [] = true) :
    ∀ (n m : Nat) (i : Id), rk l i < n → rk l i < m → rootHolder l n i = rootHolder l m i
  | 0, _, _, h, _ => absurd h (Nat.not_lt_zero _)
  | _ + 1, 0, _, _, h => absurd h (Nat.not_lt_zero _)
  | n + 1, m + 1, i, hn, hm => by
    simp only [rootHolder]
    cases hf : find l i with
    | none => rfl
    | some x =>
      simp only
      cases hh : x.hangs with
      | false => rfl
      | true =>
        simp only [↓reduceIte]
        cases hs : x.src with
        | none => rfl
        | some j =>
          have := src_earlier0 H hf hh hs
          simp only [rootHolder_fuel H n m j (by omega) (by omega)]

/-! ## The three reads at the line's own fuel -/

/-- `chainLive` at the fuel `started.length + 1` reads the line with the fresh
item as without it. -/
theorem chainLive_append_len {l : List Item} {it : Item} (e : List Id) (hs : srcFree l it.id)
    (H : hangsOnEarlier l [] = true) {i : Id} (hi : it.id ≠ i) :
    chainLive (l ++ [it]) e ((l ++ [it]).length + 1) i = chainLive l e (l.length + 1) i := by
  rw [chainLive_append e hs _ i hi]
  have := rk_le l i
  exact chainLive_fuel e H _ _ i (by simp; omega) (by omega)

theorem stands_append {l : List Item} {it : Item} (e : List Id) (hs : srcFree l it.id)
    (H : hangsOnEarlier l [] = true) (hslot : slotItems l it.kind it.place it.slot = [])
    {i : Id} (hi : it.id ≠ i) :
    stands (l ++ [it]) e i = stands l e i := by
  unfold stands
  rw [find_append_ne hi]
  cases hf : find l i with
  | none => rfl
  | some x =>
    simp only
    split
    · exact isLatest_append (find_mem hf) hslot
    · exact chainLive_append_len e hs H hi

theorem ancestors_append_len {l : List Item} {it : Item} (hs : srcFree l it.id)
    (H : hangsOnEarlier l [] = true) {i : Id} (hi : it.id ≠ i) :
    ancestors (l ++ [it]) true ((l ++ [it]).length + 1) i =
      ancestors l true (l.length + 1) i := by
  rw [ancestors_append true hs _ i hi]
  have := rk_le l i
  exact ancestors_fuel H _ _ i (by simp; omega) (by omega)

theorem hangsUnder_append {l : List Item} {it : Item} (hs : srcFree l it.id)
    (H : hangsOnEarlier l [] = true) {i : Id} (hi : it.id ≠ i) (x : Id) :
    hangsUnder (l ++ [it]) i x = hangsUnder l i x := by
  unfold hangsUnder
  rw [ancestors_append_len hs H hi]

theorem chainLength_append {l : List Item} {it : Item} (hs : srcFree l it.id)
    (H : hangsOnEarlier l [] = true) {i : Id} (hi : it.id ≠ i) :
    chainLength (l ++ [it]) i = chainLength l i := by
  unfold chainLength
  rw [ancestors_append_len hs H hi]

theorem rootHolder_append_len {l : List Item} {it : Item} (hs : srcFree l it.id)
    (H : hangsOnEarlier l [] = true) {i : Id} (hi : it.id ≠ i) :
    rootHolder (l ++ [it]) ((l ++ [it]).length + 1) i = rootHolder l (l.length + 1) i := by
  rw [rootHolder_append hs _ i hi]
  have := rk_le l i
  exact rootHolder_fuel H _ _ i (by simp; omega) (by omega)

end Machine.Proofs.Ed4.C_StoredCode2
