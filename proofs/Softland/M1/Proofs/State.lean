import Softland.M1.Basic

/-!
# M1 proofs: the state

RUN 2, 11 December 2026. Lemmas on how M1 keeps its state (`St.get`, `St.set`,
`St.modify`, `insertL`, `insertP`, `setSays`, `lookupS`, `applyCh`, `replay`,
`firstPlace`, `pruneGs`), for every state, reached or not. Nothing here leans
on the state being sorted: `insertL` and `insertP` are read as "put in, once",
and `setSays` only for things other than the one it sets.

No library is used beyond Lean's own.
-/

namespace Softland.M1

/-! ## Layers in a state -/

theorem find_insertL (L M : Layer) (ls : LS) : ∀ l : List (Layer × LS),
    (insertL L ls l).find? (fun e => e.1 == M) =
      if L = M then some (L, ls) else l.find? (fun e => e.1 == M)
  | [] => by by_cases h : L = M <;> simp [insertL, h]
  | (N, n) :: rest => by
    have ih := find_insertL L M ls rest
    by_cases h1 : L = N
    · subst h1; by_cases h : L = M <;> simp [insertL, h]
    · simp only [insertL, beq_iff_eq, h1, ite_false]
      split
      · by_cases h : L = M <;> simp [h]
      · rw [List.find?_cons, List.find?_cons, ih]
        by_cases h : L = M
        · subst h
          have : (N == L) = false := by simpa using fun e => h1 e.symm
          simp [this]
        · simp [h]

namespace St

theorem get_set (s : St) (L M : Layer) (ls : LS) :
    (s.set L ls).get M = if M = L then ls else s.get M := by
  unfold St.get St.set
  simp only [find_insertL]
  by_cases h : L = M
  · subst h; simp
  · have h' : ¬ M = L := fun e => h e.symm
    simp [h, h']

@[simp] theorem get_set_self (s : St) (L : Layer) (ls : LS) : (s.set L ls).get L = ls := by
  simp [get_set]

theorem get_set_ne (s : St) {L M : Layer} (ls : LS) (h : M ≠ L) : (s.set L ls).get M = s.get M := by
  simp [get_set, h]

@[simp] theorem set_here (s : St) (L : Layer) (ls : LS) : (s.set L ls).here = s.here := rfl

theorem get_modify (s : St) (L M : Layer) (f : LS → LS) :
    (s.modify L f).get M = if M = L then f (s.get L) else s.get M := by
  unfold St.modify
  rw [get_set]

@[simp] theorem get_modify_self (s : St) (L : Layer) (f : LS → LS) :
    (s.modify L f).get L = f (s.get L) := by
  simp [get_modify]

theorem get_modify_ne (s : St) {L M : Layer} (f : LS → LS) (h : M ≠ L) :
    (s.modify L f).get M = s.get M := by
  simp [get_modify, h]

@[simp] theorem modify_here (s : St) (L : Layer) (f : LS → LS) : (s.modify L f).here = s.here := rfl

/-- A state with another list of who is here has the same layers. -/
@[simp] theorem get_with_here (s : St) (h : List Party) (L : Layer) :
    ({ s with here := h } : St).get L = s.get L := rfl

end St

/-! ## Who is here -/

theorem mem_insertP (p q : Party) : ∀ l : List Party, q ∈ insertP p l ↔ q = p ∨ q ∈ l
  | [] => by simp [insertP]
  | r :: rest => by
    have ih := mem_insertP p q rest
    by_cases h : p = r
    · subst h; simp [insertP]
    · simp only [insertP, beq_iff_eq, h, ite_false]
      split
      · simp
      · simp only [List.mem_cons, ih]
        constructor
        · rintro (h1 | h1 | h1) <;> simp [h1]
        · rintro (h1 | h1 | h1) <;> simp [h1]

/-! ## What a layer says -/

theorem lookupS_setSays_ne (x y : Thing) (v : S) (h : x ≠ y) :
    ∀ l : List (Thing × S), lookupS (setSays y v l) x = lookupS l x
  | [] => by
    by_cases hv : v = .silent
    · simp [setSays, hv]
    · have : (y == x) = false := by simpa using fun e => h e.symm
      simp [setSays, hv, lookupS, this]
  | (z, w) :: rest => by
    have ih := lookupS_setSays_ne x y v h rest
    by_cases hz : y = z
    · subst hz
      have : (y == x) = false := by simpa using fun e => h e.symm
      by_cases hv : v = .silent <;> simp [setSays, hv, lookupS, this]
    · simp only [setSays, beq_iff_eq, hz, ite_false]
      have : (y == x) = false := by simpa using fun e => h e.symm
      split
      · by_cases hv : v = .silent <;> simp [hv, lookupS, this]
      · simp only [lookupS]
        split <;> simp_all

/-- A write changes what a layer says only at the things it names. -/
theorem lookupS_applyCh_of_not_mem (x : Thing) :
    ∀ (ch : List (Thing × S)) (l : List (Thing × S)), (∀ e ∈ ch, e.1 ≠ x) →
      lookupS (applyCh l ch) x = lookupS l x
  | [], _, _ => rfl
  | (y, v) :: rest, l, h => by
    simp only [applyCh]
    rw [lookupS_applyCh_of_not_mem x rest _ (fun e he => h e (by simp [he]))]
    exact lookupS_setSays_ne x y v (fun e => h (y, v) (by simp) e.symm) l

/-! ## Replaying a line -/

theorem replay_append : ∀ (l₁ l₂ : List Entry) (acc : List (Thing × S)),
    replay (l₁ ++ l₂) acc = replay l₂ (replay l₁ acc)
  | [], _, _ => rfl
  | e :: rest, l₂, acc => by
    simp only [List.cons_append, replay]
    exact replay_append rest l₂ _

/-! ## Places on a line -/

theorem firstPlace_le (b : Act) : ∀ (l : List Entry) (k m : Nat),
    firstPlace b l k = some m → m ≤ k + l.length
  | [], _, _, h => by simp [firstPlace] at h
  | e :: rest, k, m, h => by
    simp only [firstPlace] at h
    split at h
    · simp at h; simp; omega
    · have := firstPlace_le b rest (k + 1) m h
      simp; omega

theorem pointOf_le (s : St) (B : Layer) (b : Act) : pointOf s B b ≤ (s.get B).line.length := by
  unfold pointOf
  cases h : firstPlace b (s.get B).line 0 with
  | none => simp
  | some m =>
    have := firstPlace_le b _ 0 m h
    simp; omega

/-! ## What falls -/

theorem pruneGs_sub (ls : LS) : ∀ (n : Nat) (gs : List Grant) (g : Grant),
    g ∈ pruneGs ls n gs → g ∈ gs
  | 0, _, _, h => h
  | n + 1, gs, g, h => by
    simp only [pruneGs] at h
    split at h
    · exact h
    · have := pruneGs_sub ls n _ g h
      exact (List.mem_filter.mp this).1

theorem prune_grants_sub (ls : LS) (g : Grant) (h : g ∈ (prune ls).grants) : g ∈ ls.grants :=
  pruneGs_sub ls _ _ g h

@[simp] theorem prune_line (ls : LS) : (prune ls).line = ls.line := rfl
@[simp] theorem prune_says (ls : LS) : (prune ls).says = ls.says := rfl
@[simp] theorem prune_below (ls : LS) : (prune ls).below = ls.below := rfl
@[simp] theorem prune_holders (ls : LS) : (prune ls).holders = ls.holders := rfl
@[simp] theorem prune_point (ls : LS) : (prune ls).point = ls.point := rfl

end Softland.M1
