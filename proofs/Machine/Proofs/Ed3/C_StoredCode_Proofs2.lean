import Machine.Laws.C_StoredCode
import Machine.Contract

/-!
# Section C (stored code): tier 2, `aStoredRuleCanOnlyRefuse` (run 4)

Not closed here. What is here are the first steps of the congruence its first
half needs: appending one fresh item `it` to `started` leaves every walk of
`find` that never meets `it.id` as it was, at the same fuel (`find`,
`chainLive`, `ancestors`, `rootHolder`), and leaves a slot that is not `it`'s
as it was (`slotItems`, `isLatest`).

What stops the rest (see `R4/sections/C_StoredCode-prove2.md`): `stands`,
`hangsUnder`, `chainLength`, `rightNow`, `seesItem` and `rootHolder`'s callers
give the walk the fuel `started.length + 1`, which the appended item raises
by one. The walks agree at the two fuels only where every chain of lends of
the line ends within its length: a reached-state invariant (no lend hangs,
through others, on itself) that neither `Contract.lean` nor
`Reached_Proofs.lean` holds.

No `sorry`, no `native_decide`, no axiom.
-/

namespace Machine.Proofs.Ed3.C_StoredCode2
open Machine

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

end Machine.Proofs.Ed3.C_StoredCode2
