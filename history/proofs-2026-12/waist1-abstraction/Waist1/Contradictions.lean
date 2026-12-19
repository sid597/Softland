/-!
# Waist 1 Formal Contradictions, Exact Characterizations & Positive Fixes

Cleanroom Lean 4.36.0 (`Init`-only, zero `sorry`, zero custom axioms) formalization
of the mathematical discoveries from `/mnt/data/projects/Softland/proofs/LAWS.md`:

1. **Theorem D1** (`trapped_genesis_n1_to_n2`, `n2_single_remove_impossible`):
   Single-operation Law 17 acts permanently trap genesis at `n = 1` and block `n = 2 → 1`.
2. **Theorem D2** (`law18_base_threshold_iff_no_majority`, `n4_equal_single_remove_blocked`,
   `n4_two_step_blocked`, `n4_5511_silence_no_threshold_exists`, `law18_readingC_forces_two_of_n`,
   `law18_readingC_equal_weights_two_of_n`):
   Exact algebraic characterization of Law 18(3) and its `n ≥ 4` non-composability cliffs.
3. **Theorem D3** (`silence_timer_catch22`, `silence_timer_dead_on_all_n2`,
   `silence_timer_dead_on_veto_owner`):
   Law 21 silence timer is mathematically self-defeating whenever active weight `< T`.
4. **Positive Connectivity & Silence Projection** (`viable_base_reachable_from_genesis`,
   `viable_base_connected`, `silenceProject_viable`, `silenceProject_preserves_weights_when_possible`):
   Unified atomic governance restores full connectivity from `n = 1` genesis to any viable
   base configuration, and minimal L1 projection makes silence recovery always land in `V`.
5. **Four Join-Crack Counterexamples**:
   - `write_only_stored_rule_oracle` (Laws 13 + 29 + 40 vs 37/45)
   - `shared_lender_quota_covert_channel` (Laws 43 + 50 vs 36/44/45)
   - `dynamic_audience_drift_leak` (Laws 45 + 35)
   - `single_owner_limit_zero_bricking` (Laws 50 + 19)
-/

namespace Waist1.Contradictions

/-! ## 0. Self-contained List Arithmetic Helpers -/

def listSum : List Nat → Nat
  | [] => 0
  | x :: xs => x + listSum xs

def listMax : List Nat → Nat
  | [] => 0
  | x :: xs => max x (listMax xs)

def allPos (l : List Nat) : Prop :=
  ∀ x ∈ l, x ≥ 1

theorem listSum_append (a b : List Nat) : listSum (a ++ b) = listSum a + listSum b := by
  induction a with
  | nil => simp [listSum]
  | cons x xs ih => simp [listSum, ih, Nat.add_assoc]

theorem mem_le_listMax {l : List Nat} {x : Nat} (h : x ∈ l) : x ≤ listMax l := by
  induction l with
  | nil => cases h
  | cons y ys ih =>
    simp only [listMax]
    cases h with
    | head => exact Nat.le_max_left x (listMax ys)
    | tail _ hm => exact Nat.le_trans (ih hm) (Nat.le_max_right y (listMax ys))

theorem listMax_mem {l : List Nat} (hne : l ≠ []) : listMax l ∈ l := by
  induction l with
  | nil => exact absurd rfl hne
  | cons y ys ih =>
    cases ys with
    | nil =>
      have : listMax [y] = y := by simp [listMax]
      rw [this]; exact List.mem_cons_self ..
    | cons z zs =>
      have hne' : z :: zs ≠ [] := List.cons_ne_nil _ _
      have hrec := ih hne'
      change max y (listMax (z :: zs)) ∈ y :: z :: zs
      by_cases hle : y ≤ listMax (z :: zs)
      · rw [Nat.max_eq_right hle]
        exact List.mem_cons_of_mem y hrec
      · have hge : listMax (z :: zs) ≤ y := Nat.le_of_lt (Nat.lt_of_not_ge hle)
        rw [Nat.max_eq_left hge]
        exact List.mem_cons_self ..

theorem listMax_le_of_forall {l : List Nat} {k : Nat} (h : ∀ x ∈ l, x ≤ k) : listMax l ≤ k := by
  induction l with
  | nil => simp [listMax]
  | cons y ys ih =>
    simp only [listMax]
    exact Nat.max_le.mpr
      ⟨h y (List.mem_cons_self ..), ih (fun x hx => h x (List.mem_cons_of_mem y hx))⟩

theorem mem_le_listSum {l : List Nat} {x : Nat} (h : x ∈ l) : x ≤ listSum l := by
  induction l with
  | nil => cases h
  | cons y ys ih =>
    simp only [listSum]
    cases h with
    | head => omega
    | tail _ hm => have := ih hm; omega

theorem listSum_ge_length_of_pos {l : List Nat} (hp : allPos l) : listSum l ≥ l.length := by
  induction l with
  | nil => simp [listSum]
  | cons y ys ih =>
    have hy : y ≥ 1 := hp y (List.mem_cons_self ..)
    have ih' := ih (fun x hx => hp x (List.mem_cons_of_mem y hx))
    simp [listSum]
    omega

theorem listSum_eraseIdx : ∀ (l : List Nat) (i : Nat) (hi : i < l.length),
    listSum (l.eraseIdx i) + l[i] = listSum l
  | [], _, hi => absurd hi (Nat.not_lt_zero _)
  | _ :: xs, 0, _ => by
    simp [List.eraseIdx, listSum, Nat.add_comm]
  | x :: xs, i + 1, hi => by
    have hi' : i < xs.length := Nat.lt_of_succ_lt_succ hi
    have ih := listSum_eraseIdx xs i hi'
    simp only [List.eraseIdx, listSum, List.getElem_cons_succ]
    omega

theorem eraseIdx_mem_of_mem {α : Type} : ∀ (l : List α) (i : Nat) {x : α},
    x ∈ l.eraseIdx i → x ∈ l
  | [], _, _, hx => by simp [List.eraseIdx] at hx
  | _ :: xs, 0, _, hx => List.mem_cons_of_mem _ hx
  | y :: xs, i + 1, _, hx => by
    simp only [List.eraseIdx] at hx
    cases hx with
    | head => exact List.mem_cons_self ..
    | tail _ hm => exact List.mem_cons_of_mem y (eraseIdx_mem_of_mem xs i hm)

theorem allPos_eraseIdx {l : List Nat} {i : Nat} (hp : allPos l) : allPos (l.eraseIdx i) :=
  fun x hx => hp x (eraseIdx_mem_of_mem l i hx)

theorem listSum_replicate (n c : Nat) : listSum (List.replicate n c) = n * c := by
  induction n with
  | zero => simp [listSum]
  | succ k ih =>
    simp [List.replicate_succ, listSum, ih, Nat.succ_mul, Nat.add_comm]

theorem eraseIdx_getElem_lt {α : Type} : ∀ (l : List α) (k j : Nat)
    (hk : k < l.length) (hj : j < k),
    (l.eraseIdx k)[j]'(by rw [List.length_eraseIdx_of_lt hk]; omega) = l[j]'(Nat.lt_trans hj hk)
  | [], _, _, hk, _ => absurd hk (Nat.not_lt_zero _)
  | _ :: _, 0, _, _, _hj => absurd _hj (Nat.not_lt_zero _)
  | _ :: _, _ + 1, 0, _, _ => rfl
  | _ :: xs, k + 1, j + 1, hk, hj => by
    exact eraseIdx_getElem_lt xs k j (Nat.lt_of_succ_lt_succ hk) (Nat.lt_of_succ_lt_succ hj)

theorem eraseIdx_getElem_ge {α : Type} : ∀ (l : List α) (k j : Nat)
    (hk : k < l.length) (_hj : k ≤ j) (hj1 : j + 1 < l.length),
    (l.eraseIdx k)[j]'(by rw [List.length_eraseIdx_of_lt hk]; omega) = l[j + 1]'hj1
  | [], _, _, hk, _, _ => absurd hk (Nat.not_lt_zero _)
  | _ :: _, 0, _, _, _, _ => rfl
  | _ :: xs, k + 1, 0, _, hj, _ => absurd hj (Nat.not_succ_le_zero k)
  | _ :: xs, k + 1, j + 1, hk, hj, hj1 => by
    exact eraseIdx_getElem_ge xs k j
      (Nat.lt_of_succ_lt_succ hk) (Nat.le_of_succ_le_succ hj) (Nat.lt_of_succ_lt_succ hj1)

/-- Pulling a pair of distinct elements from `l` into `l.eraseIdx k` when `k ∉ {i, j}`. -/
theorem exists_pair_in_eraseIdx {α : Type} (l : List α) (i j k : Nat)
    (hi : i < l.length) (hj : j < l.length) (hk : k < l.length)
    (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) :
    ∃ (i' j' : Nat) (hi' : i' < (l.eraseIdx k).length) (hj' : j' < (l.eraseIdx k).length),
      i' ≠ j' ∧ (l.eraseIdx k)[i']'hi' = l[i]'hi ∧ (l.eraseIdx k)[j']'hj' = l[j]'hj := by
  have hlen : (l.eraseIdx k).length = l.length - 1 := List.length_eraseIdx_of_lt hk
  let mapIdx (m : Nat) : Nat := if m < k then m else m - 1
  have hmap : ∀ (m : Nat) (hm : m < l.length) (hmk : m ≠ k),
      ∃ hm' : mapIdx m < (l.eraseIdx k).length, (l.eraseIdx k)[mapIdx m]'hm' = l[m]'hm := by
    intro m hm hmk
    by_cases hlt : m < k
    · refine ⟨by simp [mapIdx, hlt, hlen]; omega, ?_⟩
      simpa [mapIdx, hlt] using eraseIdx_getElem_lt l k m hk hlt
    · have hgt : k < m := by omega
      have hm1 : (m - 1) + 1 = m := by omega
      refine ⟨by simp [mapIdx, hlt, hlen]; omega, ?_⟩
      have heq := eraseIdx_getElem_ge l k (m - 1) hk (by omega) (by omega)
      simp only [mapIdx, hlt, ↓reduceIte]
      simpa [hm1] using heq
  obtain ⟨hi', hvi⟩ := hmap i hi hik
  obtain ⟨hj', hvj⟩ := hmap j hj hjk
  refine ⟨mapIdx i, mapIdx j, hi', hj', ?_, hvi, hvj⟩
  dsimp [mapIdx]
  split <;> split <;> omega

/-! ## 1. Law 17 & Law 18 Formal Definitions -/

/-- Law 18(1)+(2): applies to EVERY lane (base and non-base). -/
def Law18Any (w : List Nat) (T : Nat) : Prop :=
  w ≠ [] ∧
  allPos w ∧
  T ≥ 1 ∧
  listSum w ≥ T ∧
  (w.length ≥ 2 → ∀ x ∈ w, x < T)

/-- Law 18(1)+(2)+(3) Reading A (static no-veto quorum): applies to the base lane. -/
def Law18Base (w : List Nat) (T : Nat) : Prop :=
  Law18Any w T ∧
  (w.length ≥ 3 → ∀ x ∈ w, listSum w - x ≥ T)

/-- Law 18(3) Reading C (inductive strong legality: removing ANY owner stays in Reading C). -/
def Law18ReadingC (w : List Nat) (T : Nat) : Prop :=
  Law18Base w T ∧
  (w.length ≥ 3 → ∀ (i : Nat) (hi : i < w.length),
    have : (w.eraseIdx i).length < w.length := by
      rw [List.length_eraseIdx_of_lt hi]; omega
    Law18ReadingC (w.eraseIdx i) T)
termination_by w.length

/-! ## 2. Theorem D1 — Trapped Genesis & `n = 2` Deadlock -/

/-- **Theorem D1a (`trapped_genesis_n1_to_n2`)**:
Starting from ANY valid `n = 1` state `[w1], T` (Law 23 genesis + Law 18(1)),
NO single-operation `add_owner` leaving `w1` and `T` unchanged can satisfy Law 18(2).
Thus, under single-op Law 17 acts, the base is permanently trapped at 1 owner! -/
theorem trapped_genesis_n1_to_n2 (w1 w2 T : Nat)
    (h1 : Law18Any [w1] T) :
    ¬ Law18Any [w1, w2] T := by
  intro h2
  have hw1_ge_T : w1 ≥ T := by
    have := h1.2.2.2.1
    simp [listSum] at this
    exact this
  have hw1_lt_T : w1 < T :=
    h2.2.2.2.2 (by simp) w1 (List.mem_cons_self ..)
  omega

/-- Corollary for the base lane specifically. -/
theorem trapped_genesis_base_n1_to_n2 (w1 w2 T : Nat)
    (h1 : Law18Base [w1] T) :
    ¬ Law18Base [w1, w2] T :=
  fun h2 => trapped_genesis_n1_to_n2 w1 w2 T h1.1 h2.1

/-- **Theorem D1b (`n2_single_remove_impossible`)**:
From ANY valid `n = 2` state `[w1, w2], T`, NO single-operation `remove_owner`
leaving `T` unchanged can satisfy Law 18(1) (for removing either owner). -/
theorem n2_single_remove_impossible (w1 w2 T : Nat)
    (h2 : Law18Any [w1, w2] T) :
    ¬ Law18Any [w1] T ∧ ¬ Law18Any [w2] T := by
  have hw1_lt : w1 < T := h2.2.2.2.2 (by simp) w1 (List.mem_cons_self ..)
  have hw2_lt : w2 < T := h2.2.2.2.2 (by simp) w2 (List.mem_cons_of_mem w1 (List.mem_cons_self ..))
  constructor
  · intro h1
    have := h1.2.2.2.1
    simp [listSum] at this
    omega
  · intro h1
    have := h1.2.2.2.1
    simp [listSum] at this
    omega

/-! ## 3. Theorem D2 — Exact Law 18(3) Characterization & `n ≥ 4` Crises -/

/-- **Theorem D2a (`law18_base_threshold_iff_no_majority`)**:
For any positive weight list `w` of length `n ≥ 3`, there exists a valid Base threshold `T > 0`
satisfying Law 18(1)+(2)+(3) **if and only if** no single owner holds ≥ 50% of total weight
(`2 * max(w) < sum(w)`). -/
theorem law18_base_threshold_iff_no_majority (w : List Nat)
    (hlen : w.length ≥ 3) (hpos : allPos w) :
    (∃ T : Nat, T > 0 ∧ Law18Base w T) ↔ 2 * listMax w < listSum w := by
  have hne : w ≠ [] := by intro h; subst h; simp at hlen
  constructor
  · rintro ⟨T, _, hbase⟩
    have hm_mem : listMax w ∈ w := listMax_mem hne
    have hm_lt_T : listMax w < T := hbase.1.2.2.2.2 (by omega) (listMax w) hm_mem
    have hrest_ge_T : listSum w - listMax w ≥ T := hbase.2 hlen (listMax w) hm_mem
    have hm_le_sum : listMax w ≤ listSum w := mem_le_listSum hm_mem
    omega
  · intro hnomaj
    refine ⟨listMax w + 1, by omega, ?_, ?_⟩
    · refine ⟨hne, hpos, by omega, ?_, ?_⟩
      · omega
      · intro _ x hx
        have := mem_le_listMax hx
        omega
    · intro _ x hx
      have hxm : x ≤ listMax w := mem_le_listMax hx
      omega

/-- Concrete prompt checks: `[3,2,2], T=5` and `[4,3,2], T=6` fail Base 18(3) (pass non-base),
whereas `[3,2,2], T=4` and `[4,3,2], T=5` pass Base 18(1)-(3). -/
theorem concrete_322_T5_fails_base : Law18Any [3, 2, 2] 5 ∧ ¬ Law18Base [3, 2, 2] 5 := by
  constructor
  · refine ⟨by decide, ?_, by omega, by simp [listSum], ?_⟩
    · intro x hx; simp at hx; omega
    · intro _ x hx; simp at hx; omega
  · intro h
    have := h.2 (by decide) 3 (by simp)
    simp [listSum] at this

theorem concrete_432_T6_fails_base : Law18Any [4, 3, 2] 6 ∧ ¬ Law18Base [4, 3, 2] 6 := by
  constructor
  · refine ⟨by decide, ?_, by omega, by simp [listSum], ?_⟩
    · intro x hx; simp at hx; omega
    · intro _ x hx; simp at hx; omega
  · intro h
    have := h.2 (by decide) 4 (by simp)
    simp [listSum] at this

theorem concrete_322_T4_and_432_T5_pass_base :
    Law18Base [3, 2, 2] 4 ∧ Law18Base [4, 3, 2] 5 := by
  constructor
  · refine ⟨⟨by decide, ?_, by omega, by simp [listSum], ?_⟩, ?_⟩
    · intro x hx; simp at hx; omega
    · intro _ x hx; simp at hx; omega
    · intro _ x hx; simp at hx; simp [listSum]; omega
  · refine ⟨⟨by decide, ?_, by omega, by simp [listSum], ?_⟩, ?_⟩
    · intro x hx; simp at hx; omega
    · intro _ x hx; simp at hx; omega
    · intro _ x hx; simp at hx; simp [listSum]; omega

/-- **Theorem D2b (`n4_equal_single_remove_blocked`)**:
Even for standard 3-of-4 equal weights `[1, 1, 1, 1], T = 3`, `Law18Base` holds,
YET single-step removal of ANY of the 4 owners fails Law 18(3)! -/
theorem n4_equal_single_remove_blocked :
    Law18Base [1, 1, 1, 1] 3 ∧
    ∀ (i : Nat), i < 4 → ¬ Law18Base ([1, 1, 1, 1].eraseIdx i) 3 := by
  constructor
  · refine ⟨⟨by decide, ?_, by omega, by simp [listSum], ?_⟩, ?_⟩
    · intro x hx; simp at hx; omega
    · intro _ x hx; simp at hx; omega
    · intro _ x hx; simp at hx; simp [listSum]; omega
  · intro i hi hrem
    have heq : [1, 1, 1, 1].eraseIdx i = [1, 1, 1] := by
      match i, hi with
      | 0, _ => rfl
      | 1, _ => rfl
      | 2, _ => rfl
      | 3, _ => rfl
    rw [heq] at hrem
    have hfail := hrem.2 (by decide) 1 (by simp)
    simp [listSum] at hfail

/-- **Theorem D2c (`n4_two_step_blocked`)**:
On valid Base state `[2, 1, 1, 1], T = 3`, even 2-step `(change_T → remove owner 0)` is
impossible: NO intermediate threshold `T'` satisfies both `Law18Base [2, 1, 1, 1] T'`
and `Law18Base [1, 1, 1] T'`. -/
theorem n4_two_step_blocked :
    Law18Base [2, 1, 1, 1] 3 ∧
    ∀ T' : Nat, ¬ (Law18Base [2, 1, 1, 1] T' ∧ Law18Base [1, 1, 1] T') := by
  constructor
  · refine ⟨⟨by decide, ?_, by omega, by simp [listSum], ?_⟩, ?_⟩
    · intro x hx; simp at hx; omega
    · intro _ x hx; simp at hx; omega
    · intro _ x hx; simp at hx; simp [listSum]; omega
  · rintro T' ⟨h4, h3⟩
    have hT_gt2 : 2 < T' := h4.1.2.2.2.2 (by decide) 2 (by simp)
    have hT_le2 : listSum [1, 1, 1] - 1 ≥ T' := h3.2 (by decide) 1 (by simp)
    simp [listSum] at hT_le2
    omega

/-- **Theorem D2d (`n4_5511_silence_no_threshold_exists`)**:
Starting from valid Base state `[5, 5, 1, 1], T = 6`, removing one weight-5 owner yields
`[5, 1, 1]`, for which NO threshold `T : Nat` exists satisfying Law 18(2) ∧ Law 18(3)!
Even simultaneous `(remove + change_T)` fails — reweighting is mathematically forced. -/
theorem n4_5511_silence_no_threshold_exists :
    Law18Base [5, 5, 1, 1] 6 ∧
    ∀ T : Nat, ¬ Law18Base [5, 1, 1] T := by
  constructor
  · refine ⟨⟨by decide, ?_, by omega, by simp [listSum], ?_⟩, ?_⟩
    · intro x hx; simp at hx; omega
    · intro _ x hx; simp at hx; omega
    · intro _ x hx; simp at hx; simp [listSum]; omega
  · intro T h
    have hT_gt5 : 5 < T := h.1.2.2.2.2 (by decide) 5 (by simp)
    have hT_le2 : listSum [5, 1, 1] - 5 ≥ T := h.2 (by decide) 5 (by simp)
    simp [listSum] at hT_le2
    omega

/-- **Theorem D2e (`law18_readingC_forces_two_of_n`)**:
Inductive strong Reading C forces EVERY pair of distinct owners (hence the two smallest
weights `w_(n-1) + w_(n)`) to reach `T`! -/
theorem law18_readingC_forces_two_of_n :
    ∀ (n : Nat) (w : List Nat) (T : Nat),
      w.length = n → n ≥ 3 → Law18ReadingC w T →
      ∀ (i j : Nat) (hi : i < w.length) (hj : j < w.length),
        i ≠ j → w[i]'hi + w[j]'hj ≥ T
  | 0, _, _, _, h3, _ => by omega
  | 1, _, _, _, h3, _ => by omega
  | 2, _, _, _, h3, _ => by omega
  | 3, w, T, hlen, _, hrc => by
    intro i j hi hj hij
    match w, hlen with
    | [a, b, c], _ =>
      rw [Law18ReadingC] at hrc
      have h3 := hrc.1.2 (by simp)
      have ha : listSum [a, b, c] - a ≥ T := h3 a (by simp)
      have hb : listSum [a, b, c] - b ≥ T := h3 b (by simp)
      have hc : listSum [a, b, c] - c ≥ T := h3 c (by simp)
      simp [listSum] at ha hb hc
      match i, j, hi, hj, hij with
      | 0, 1, _, _, _ => simp; omega
      | 0, 2, _, _, _ => simp; omega
      | 1, 0, _, _, _ => simp; omega
      | 1, 2, _, _, _ => simp; omega
      | 2, 0, _, _, _ => simp; omega
      | 2, 1, _, _, _ => simp; omega
      | 0, 0, _, _, h => exact absurd rfl h
      | 1, 1, _, _, h => exact absurd rfl h
      | 2, 2, _, _, h => exact absurd rfl h
      | i + 3, _, hi, _, _ => simp at hi; omega
      | _, j + 3, _, hj, _ => simp at hj; omega
  | n + 4, w, T, hlen, _, hrc => by
    intro i j hi hj hij
    -- Since w.length = n + 4 ≥ 4, pick k ∈ {0, 1, 2} distinct from both i and j
    have hk_exists : ∃ k : Nat, k < w.length ∧ i ≠ k ∧ j ≠ k := by
      by_cases h0 : i ≠ 0 ∧ j ≠ 0
      · exact ⟨0, by omega, h0.1, h0.2⟩
      · by_cases h1 : i ≠ 1 ∧ j ≠ 1
        · exact ⟨1, by omega, h1.1, h1.2⟩
        · exact ⟨2, by omega, by omega, by omega⟩
    obtain ⟨k, hk, hik, hjk⟩ := hk_exists
    rw [Law18ReadingC] at hrc
    have hrc' : Law18ReadingC (w.eraseIdx k) T := hrc.2 (by omega) k hk
    have hlen' : (w.eraseIdx k).length = n + 3 := by
      rw [List.length_eraseIdx_of_lt hk]; omega
    obtain ⟨i', j', hi', hj', hij', hvi, hvj⟩ :=
      exists_pair_in_eraseIdx w i j k hi hj hk hij hik hjk
    have ih := law18_readingC_forces_two_of_n (n + 3) (w.eraseIdx k) T hlen' (by omega) hrc'
      i' j' hi' hj' hij'
    rw [hvi, hvj] at ih
    exact ih

/-- **Corollary (`law18_readingC_equal_weights_two_of_n`)**:
Under Reading C, equal unit weights `[1, ..., 1]` of ANY size `n ≥ 3` are forced to `T = 2`
(2-of-`n`), destroying higher threshold quorums like 3-of-5 or majority! -/
theorem law18_readingC_equal_weights_two_of_n (n T : Nat) (hn : n ≥ 3)
    (hrc : Law18ReadingC (List.replicate n 1) T) :
    T = 2 := by
  have hlen : (List.replicate n 1).length = n := List.length_replicate
  have hpair := law18_readingC_forces_two_of_n n (List.replicate n 1) T hlen hn hrc
    0 1 (by rw [hlen]; omega) (by rw [hlen]; omega) (by omega)
  simp at hpair
  rw [Law18ReadingC] at hrc
  have h1_lt : 1 < T := hrc.1.1.2.2.2.2 (by rw [hlen]; omega) 1
    (List.mem_replicate.mpr ⟨by omega, rfl⟩)
  omega

/-! ## 4. Theorem D3 — Law 21 Silence Timer Catch-22 -/

/-- **Theorem D3 (`silence_timer_catch22`)**:
Partition an owner set into active weights `A` and silent weights `S` with fixed threshold `T`.
Whenever active weight `listSum A < T` (the ONLY regime where active owners cannot already act
under Law 17 without Law 21!):
1. Removing all silent owners `S` (leaving `A`) with unchanged `T` ALWAYS violates Law 18(1)
   (both in base and non-base lanes).
2. Removing ANY subset of silent owners (leaving `A ++ S_kept`) cannot raise `listSum A`, so
   active owners remain strictly below `T` (permanently deadlocked on all Law 17 acts). -/
theorem silence_timer_catch22 (A S : List Nat) (T : Nat)
    (hdead : listSum A < T) :
    listSum (A ++ S) - listSum S < T ∧
    ¬ Law18Any A T ∧
    (∀ S_kept : List Nat, Law18Any (A ++ S_kept) T → S_kept ≠ [] ∧ listSum A < T) := by
  refine ⟨by rw [listSum_append]; omega, ?_, ?_⟩
  · intro hA
    have := hA.2.2.2.1
    omega
  · intro S_kept hvalid
    refine ⟨?_, hdead⟩
    intro hnil
    subst hnil
    have := hvalid.2.2.2.1
    simp at this
    omega

/-- **Corollary D3a**: 100% of valid 2-owner states (base or non-base) fail Law 21 removal
for BOTH owners. -/
theorem silence_timer_dead_on_all_n2 (w1 w2 T : Nat) (h2 : Law18Any [w1, w2] T) :
    ¬ Law18Any [w1] T ∧ ¬ Law18Any [w2] T :=
  n2_single_remove_impossible w1 w2 T h2

/-- **Corollary D3b**: Any owner `i` with a veto (`listSum w - w[i] < T`) in ANY lane
(e.g., `[3,2,2], T=5` or `[4,3,2], T=6`) CANNOT be removed under Law 21 without changing `T`. -/
theorem silence_timer_dead_on_veto_owner (w : List Nat) (T i : Nat) (hi : i < w.length)
    (hveto : listSum w - w[i] < T) :
    ¬ Law18Any (w.eraseIdx i) T := by
  intro hrem
  have hsum := listSum_eraseIdx w i hi
  have hge := hrem.2.2.2.1
  omega

/-! ## 5. Positive Connectivity Theorem & Viability-Preserving Silence Projection -/

structure GovState where
  owners : List (Nat × Nat)  -- (ownerId, weight)
  T      : Nat
  deriving Repr, DecidableEq

def GovState.ids (g : GovState) : List Nat := g.owners.map Prod.fst
def GovState.weights (g : GovState) : List Nat := g.owners.map Prod.snd

def ViableBase (g : GovState) : Prop :=
  g.ids.Nodup ∧ Law18Base g.weights g.T

/-- A winning coalition of `g` is a duplicate-free sublist of `g.owners` whose weights reach `g.T`. -/
def WinningCoalition (g : GovState) (coal : List (Nat × Nat)) : Prop :=
  (coal.map Prod.fst).Nodup ∧
  (∀ p ∈ coal, p ∈ g.owners) ∧
  listSum (coal.map Prod.snd) ≥ g.T

/-- **Unified Incremental Atomic Governance Step** (Amendment A1):
Each transition is authorized by a winning coalition of `g`, lands in `ViableBase g'`,
and performs ONE atomic governance operation (adding 1 owner, removing 1 owner, or
reweighting/retargeting) together with any needed `(w, T)` adjustment. -/
inductive AtomicGovStep : GovState → GovState → Prop
  | addOwner (g g' : GovState) (coal : List (Nat × Nat)) (oid : Nat)
      (hwin : WinningCoalition g coal)
      (hfresh : oid ∉ g.ids)
      (hids : g'.ids = oid :: g.ids)
      (hviable : ViableBase g') :
      AtomicGovStep g g'
  | removeOwner (g g' : GovState) (coal : List (Nat × Nat)) (oid : Nat)
      (hwin : WinningCoalition g coal)
      (hmem : oid ∈ g.ids)
      (hids : g'.ids = g.ids.filter (· != oid))
      (hviable : ViableBase g') :
      AtomicGovStep g g'
  | reweightAndRetarget (g g' : GovState) (coal : List (Nat × Nat))
      (hwin : WinningCoalition g coal)
      (hids : g'.ids = g.ids)
      (hviable : ViableBase g') :
      AtomicGovStep g g'

/-- Multi-step reachability under `AtomicGovStep`. -/
inductive AtomicReach : GovState → GovState → Prop
  | refl (g : GovState) : AtomicReach g g
  | step {g1 g2 g3 : GovState} : AtomicGovStep g1 g2 → AtomicReach g2 g3 → AtomicReach g1 g3

theorem AtomicReach.trans {a b c : GovState}
    (h1 : AtomicReach a b) (h2 : AtomicReach b c) : AtomicReach a c := by
  induction h1 with
  | refl => exact h2
  | step hs _ ih => exact AtomicReach.step hs (ih h2)

theorem winning_full (g : GovState) (hv : ViableBase g) : WinningCoalition g g.owners :=
  ⟨hv.1, fun _ hp => hp, hv.2.1.2.2.2.1⟩

/-- Uniform unit-weight viable state for any non-empty duplicate-free owner ID list. -/
def uniformGov (ids : List Nat) : GovState :=
  { owners := ids.map (fun id => (id, 1))
    T := if ids.length ≤ 1 then 1 else 2 }

theorem uniformGov_ids (ids : List Nat) : (uniformGov ids).ids = ids := by
  induction ids with
  | nil => rfl
  | cons x xs ih =>
    simp [uniformGov, GovState.ids] at ih ⊢
    exact ih

theorem uniformGov_weights (ids : List Nat) :
    (uniformGov ids).weights = List.replicate ids.length 1 := by
  induction ids with
  | nil => rfl
  | cons x xs ih =>
    simp only [uniformGov, GovState.weights, List.map_cons, List.length_cons, List.replicate_succ]
    exact congrArg (1 :: ·) ih

theorem uniformGov_viable (ids : List Nat) (hne : ids ≠ []) (hnodup : ids.Nodup) :
    ViableBase (uniformGov ids) := by
  refine ⟨by rw [uniformGov_ids]; exact hnodup, ?_⟩
  rw [uniformGov_weights]
  have hlen : (List.replicate ids.length 1).length = ids.length := List.length_replicate
  have hsum : listSum (List.replicate ids.length 1) = ids.length := by
    rw [listSum_replicate]; omega
  have hpos_len : ids.length ≥ 1 := by
    cases ids with
    | nil => exact absurd rfl hne
    | cons _ _ => simp
  have hrep_ne : List.replicate ids.length 1 ≠ [] := by
    intro h
    have := congrArg List.length h
    simp at this
    exact hne this
  have hall1 : allPos (List.replicate ids.length 1) := by
    intro x hx
    have := (List.mem_replicate.mp hx).2
    omega
  by_cases h1 : ids.length ≤ 1
  · have hT : (uniformGov ids).T = 1 := by simp [uniformGov, h1]
    rw [hT]
    refine ⟨⟨hrep_ne, hall1, by omega, by omega, ?_⟩, ?_⟩
    · intro h2; rw [hlen] at h2; omega
    · intro h3; rw [hlen] at h3; omega
  · have hT : (uniformGov ids).T = 2 := by simp [uniformGov, h1]
    rw [hT]
    refine ⟨⟨hrep_ne, hall1, by omega, by omega, ?_⟩, ?_⟩
    · intro _ x hx
      have := (List.mem_replicate.mp hx).2
      omega
    · intro h3 x hx
      have := (List.mem_replicate.mp hx).2
      rw [hlen] at h3
      omega

private theorem nodup_filter_ne {l : List Nat} {x : Nat} (h : l.Nodup) :
    (l.filter (· != x)).Nodup := by
  induction l with
  | nil => exact List.nodup_nil
  | cons y ys ih =>
    rw [List.nodup_cons] at h
    simp only [List.filter]
    by_cases hne : (y != x) = true
    · rw [hne]
      rw [List.nodup_cons]
      refine ⟨?_, ih h.2⟩
      intro hmem
      exact h.1 (List.mem_filter.mp hmem).1
    · have hfalse : (y != x) = false := by cases h' : (y != x) <;> simp_all
      rw [hfalse]
      exact ih h.2

/-- Add a list of fresh owners one by one to a uniform state. -/
private theorem add_owners_uniform (toAdd base : List Nat)
    (hne : base ≠ []) (hnd_base : base.Nodup)
    (hnd_add : toAdd.Nodup) (hdisj : ∀ x ∈ toAdd, x ∉ base) :
    AtomicReach (uniformGov base) (uniformGov (toAdd ++ base)) := by
  induction toAdd with
  | nil => exact AtomicReach.refl _
  | cons a rest ih =>
    rw [List.nodup_cons] at hnd_add
    have hdisj_rest : ∀ x ∈ rest, x ∉ base :=
      fun x hx => hdisj x (List.mem_cons_of_mem a hx)
    have hreach1 := ih hnd_add.2 hdisj_rest
    have hcur_ids : (rest ++ base).Nodup := by
      rw [List.nodup_append]
      exact ⟨hnd_add.2, hnd_base, fun x hx y hy hxy => hdisj_rest x hx (hxy ▸ hy)⟩
    have hcur_ne : rest ++ base ≠ [] := by
      intro h
      have := List.append_eq_nil_iff.mp h
      exact hne this.2
    have hv_cur : ViableBase (uniformGov (rest ++ base)) :=
      uniformGov_viable (rest ++ base) hcur_ne hcur_ids
    have ha_fresh : a ∉ (uniformGov (rest ++ base)).ids := by
      rw [uniformGov_ids]
      intro hmem
      cases List.mem_append.mp hmem with
      | inl h => exact hnd_add.1 h
      | inr h => exact hdisj a (List.mem_cons_self ..) h
    have hnext_nd : (a :: (rest ++ base)).Nodup := by
      rw [List.nodup_cons]
      exact ⟨by simpa [uniformGov_ids] using ha_fresh, hcur_ids⟩
    have hv_next : ViableBase (uniformGov (a :: (rest ++ base))) :=
      uniformGov_viable (a :: (rest ++ base)) (List.cons_ne_nil _ _) hnext_nd
    have hstep : AtomicGovStep (uniformGov (rest ++ base)) (uniformGov (a :: (rest ++ base))) :=
      AtomicGovStep.addOwner _ _ (uniformGov (rest ++ base)).owners a
        (winning_full _ hv_cur) ha_fresh
        (by simp [uniformGov_ids]) hv_next
    exact hreach1.trans (AtomicReach.step hstep (AtomicReach.refl _))

/-- **Positive Connectivity Theorem (`viable_base_reachable_from_genesis`)**:
From ANY valid `n = 1` genesis state (Law 23: `[(o0, w0)], T0`), ANY viable Base target
configuration `target` (of ANY size `n ≥ 1` and ANY valid positive weights & threshold) is
reachable via a finite chain of `AtomicGovStep` transitions, with every intermediate state
strictly in `ViableBase`! -/
theorem viable_base_reachable_from_genesis (o0 w0 T0 : Nat) (target : GovState)
    (hgen : ViableBase { owners := [(o0, w0)], T := T0 })
    (htgt : ViableBase target) :
    AtomicReach { owners := [(o0, w0)], T := T0 } target := by
  let g0 : GovState := { owners := [(o0, w0)], T := T0 }
  -- Step 1: Normalize genesis to uniformGov [o0]
  have hv_u0 : ViableBase (uniformGov [o0]) :=
    uniformGov_viable [o0] (List.cons_ne_nil _ _) (by simp)
  have h1 : AtomicReach g0 (uniformGov [o0]) :=
    AtomicReach.step
      (AtomicGovStep.reweightAndRetarget g0 (uniformGov [o0]) g0.owners
        (winning_full g0 hgen) (by rw [uniformGov_ids]; rfl) hv_u0)
      (AtomicReach.refl _)
  -- Step 2: Add all target IDs that differ from o0, preserving target's exact order!
  have htgt_ne : target.ids ≠ [] := by
    intro hnil
    have hwnil : target.weights = [] := by
      have : target.owners = [] := by
        cases ho : target.owners with
        | nil => rfl
        | cons _ _ => simp [GovState.ids, ho] at hnil
      simp [GovState.weights, this]
    exact htgt.2.1.1 hwnil
  by_cases ho0_in : o0 ∈ target.ids
  · -- Case A: o0 is already in target.ids!
    -- Split target.ids as `before ++ o0 :: after`, or simply add `target.ids.filter (· != o0)`
    -- and note we need exact list order for `reweightAndRetarget`? Let's put `target.ids`
    -- into exact order by first adding a fresh ID if needed? Wait: `reweightAndRetarget`
    -- matches `g'.ids = g.ids`, so let's add all of `target.ids` cleanly:
    -- Add `other := target.ids.filter (· != o0)` to `[o0]`, giving `other ++ [o0]`.
    -- Actually, removing `o0` when `other ≠ []` gives `other`, then re-adding in reverse...
    -- Even simpler: pick `aux := listMax (o0 :: target.ids) + 1` (fresh from both!),
    -- add `aux`, remove `o0` -> `[aux]`, add all of `target.ids` -> `target.ids ++ [aux]`,
    -- remove `aux` -> `target.ids` in EXACT order!
    let aux : Nat := listMax (o0 :: target.ids) + 1
    have haux_gt : ∀ x ∈ o0 :: target.ids, x < aux := fun x hx =>
      Nat.lt_succ_of_le (mem_le_listMax hx)
    have haux_ne_o0 : aux ≠ o0 := by
      have := haux_gt o0 (List.mem_cons_self ..); omega
    have haux_not_tgt : aux ∉ target.ids := fun hm =>
      Nat.lt_irrefl aux (haux_gt aux (List.mem_cons_of_mem o0 hm))
    -- 2a: [o0] -> [aux, o0]
    have hv_ao : ViableBase (uniformGov [aux, o0]) :=
      uniformGov_viable [aux, o0] (by simp) (by simp [haux_ne_o0])
    have h2a : AtomicReach (uniformGov [o0]) (uniformGov [aux, o0]) :=
      AtomicReach.step
        (AtomicGovStep.addOwner _ _ (uniformGov [o0]).owners aux
          (winning_full _ hv_u0) (by simp [uniformGov_ids, haux_ne_o0])
          (by simp [uniformGov_ids]) hv_ao)
        (AtomicReach.refl _)
    -- 2b: [aux, o0] -> [aux]
    have hv_a : ViableBase (uniformGov [aux]) :=
      uniformGov_viable [aux] (by simp) (by simp)
    have hfilt_ao : [aux, o0].filter (· != o0) = [aux] := by
      have hb : (aux != o0) = true := bne_iff_ne.mpr haux_ne_o0
      simp [List.filter, hb]
    have h2b : AtomicReach (uniformGov [aux, o0]) (uniformGov [aux]) :=
      AtomicReach.step
        (AtomicGovStep.removeOwner _ _ (uniformGov [aux, o0]).owners o0
          (winning_full _ hv_ao) (by simp [uniformGov_ids])
          (by simp [uniformGov_ids, hfilt_ao]) hv_a)
        (AtomicReach.refl _)
    -- 2c: [aux] -> target.ids ++ [aux]
    have hdisj : ∀ x ∈ target.ids, x ∉ [aux] := by
      intro x hx hm
      simp at hm
      subst hm
      exact haux_not_tgt hx
    have h2c : AtomicReach (uniformGov [aux]) (uniformGov (target.ids ++ [aux])) :=
      add_owners_uniform target.ids [aux] (by simp) (by simp) htgt.1 hdisj
    -- 2d: target.ids ++ [aux] -> target.ids (filter out aux!)
    have hta_nd : (target.ids ++ [aux]).Nodup := by
      rw [List.nodup_append]
      exact ⟨htgt.1, by simp, fun x hx y hy hxy => by
        simp at hy; subst hy; subst hxy; exact haux_not_tgt hx⟩
    have hv_ta : ViableBase (uniformGov (target.ids ++ [aux])) :=
      uniformGov_viable _ (by intro h; have := List.append_eq_nil_iff.mp h; simp at this) hta_nd
    have hfilt_ta : (target.ids ++ [aux]).filter (· != aux) = target.ids := by
      rw [List.filter_append]
      have h1f : target.ids.filter (· != aux) = target.ids := by
        apply List.filter_eq_self.mpr
        intro x hx
        simp only [bne_iff_ne]
        intro hxe; subst hxe; exact haux_not_tgt hx
      simp [h1f]
    have hv_ut : ViableBase (uniformGov target.ids) :=
      uniformGov_viable target.ids htgt_ne htgt.1
    have h2d : AtomicReach (uniformGov (target.ids ++ [aux])) (uniformGov target.ids) :=
      AtomicReach.step
        (AtomicGovStep.removeOwner _ _ (uniformGov (target.ids ++ [aux])).owners aux
          (winning_full _ hv_ta) (by simp [uniformGov_ids])
          (by simp [uniformGov_ids, hfilt_ta]) hv_ut)
        (AtomicReach.refl _)
    -- 2e: uniformGov target.ids -> target
    have h2e : AtomicReach (uniformGov target.ids) target :=
      AtomicReach.step
        (AtomicGovStep.reweightAndRetarget _ target (uniformGov target.ids).owners
          (winning_full _ hv_ut) (by simp [uniformGov_ids]) htgt)
        (AtomicReach.refl _)
    exact h1.trans (h2a.trans (h2b.trans (h2c.trans (h2d.trans h2e))))
  · -- Case B: o0 ∉ target.ids directly!
    have hdisj : ∀ x ∈ target.ids, x ∉ [o0] := by
      intro x hx hm; simp at hm; subst hm; exact ho0_in hx
    have h2 : AtomicReach (uniformGov [o0]) (uniformGov (target.ids ++ [o0])) :=
      add_owners_uniform target.ids [o0] (by simp) (by simp) htgt.1 hdisj
    have hto_nd : (target.ids ++ [o0]).Nodup := by
      rw [List.nodup_append]
      exact ⟨htgt.1, by simp, fun x hx y hy hxy => by
        simp at hy; subst hy; subst hxy; exact ho0_in hx⟩
    have hv_to : ViableBase (uniformGov (target.ids ++ [o0])) :=
      uniformGov_viable _ (by intro h; have := List.append_eq_nil_iff.mp h; simp at this) hto_nd
    have hfilt_to : (target.ids ++ [o0]).filter (· != o0) = target.ids := by
      rw [List.filter_append]
      have h1f : target.ids.filter (· != o0) = target.ids := by
        apply List.filter_eq_self.mpr
        intro x hx
        simp only [bne_iff_ne]
        intro hxe; subst hxe; exact ho0_in hx
      simp [h1f]
    have hv_ut : ViableBase (uniformGov target.ids) :=
      uniformGov_viable target.ids htgt_ne htgt.1
    have h3 : AtomicReach (uniformGov (target.ids ++ [o0])) (uniformGov target.ids) :=
      AtomicReach.step
        (AtomicGovStep.removeOwner _ _ (uniformGov (target.ids ++ [o0])).owners o0
          (winning_full _ hv_to) (by simp [uniformGov_ids])
          (by simp [uniformGov_ids, hfilt_to]) hv_ut)
        (AtomicReach.refl _)
    have h4 : AtomicReach (uniformGov target.ids) target :=
      AtomicReach.step
        (AtomicGovStep.reweightAndRetarget _ target (uniformGov target.ids).owners
          (winning_full _ hv_ut) (by simp [uniformGov_ids]) htgt)
        (AtomicReach.refl _)
    exact h1.trans (h2.trans (h3.trans h4))

/-- Corollary: ANY two viable Base governance states are mutually reachable! -/
theorem viable_base_connected (g1 g2 : GovState)
    (h1 : ViableBase g1) (h2 : ViableBase g2) :
    AtomicReach g1 g2 := by
  -- Reduce g1 down to a single-owner uniform state [o0] (via an auxiliary fresh owner `aux`),
  -- then apply `viable_base_reachable_from_genesis`!
  let aux : Nat := listMax g1.ids + 1
  have haux_not : aux ∉ g1.ids := fun hm =>
    Nat.lt_irrefl aux (Nat.lt_succ_of_le (mem_le_listMax hm))
  have hv_u1 : ViableBase (uniformGov g1.ids) := by
    have hne : g1.ids ≠ [] := by
      intro hnil
      have hwnil : g1.weights = [] := by
        cases ho : g1.owners with
        | nil => simp [GovState.weights, ho]
        | cons _ _ => simp [GovState.ids, ho] at hnil
      exact h1.2.1.1 hwnil
    exact uniformGov_viable g1.ids hne h1.1
  have hstep_norm : AtomicReach g1 (uniformGov g1.ids) :=
    AtomicReach.step
      (AtomicGovStep.reweightAndRetarget g1 (uniformGov g1.ids) g1.owners
        (winning_full g1 h1) (by simp [uniformGov_ids]) hv_u1)
      (AtomicReach.refl _)
  have hv_plus : ViableBase (uniformGov (aux :: g1.ids)) :=
    uniformGov_viable (aux :: g1.ids) (by simp) (List.nodup_cons.mpr ⟨haux_not, h1.1⟩)
  have hstep_add : AtomicReach (uniformGov g1.ids) (uniformGov (aux :: g1.ids)) :=
    AtomicReach.step
      (AtomicGovStep.addOwner _ _ (uniformGov g1.ids).owners aux
        (winning_full _ hv_u1) (by simpa [uniformGov_ids] using haux_not)
        (by simp [uniformGov_ids]) hv_plus)
      (AtomicReach.refl _)
  -- Remove every owner in `g1.ids` one by one while keeping `aux`
  have hrem_all : ∀ (rem : List Nat), rem.Nodup → aux ∉ rem →
      AtomicReach (uniformGov (aux :: rem)) (uniformGov [aux]) := by
    intro rem
    induction rem with
    | nil => intros; exact AtomicReach.refl _
    | cons r rs ih =>
      intro hnd hnot
      rw [List.nodup_cons] at hnd
      have hr_ne_aux : aux ≠ r := fun heq => hnot (heq ▸ List.mem_cons_self ..)
      have hnot_rs : aux ∉ rs := fun hm => hnot (List.mem_cons_of_mem r hm)
      have hv_cur : ViableBase (uniformGov (aux :: r :: rs)) :=
        uniformGov_viable _ (by simp)
          (List.nodup_cons.mpr ⟨hnot, List.nodup_cons.mpr hnd⟩)
      have hv_nxt : ViableBase (uniformGov (aux :: rs)) :=
        uniformGov_viable _ (by simp) (List.nodup_cons.mpr ⟨hnot_rs, hnd.2⟩)
      have hfilt : (aux :: r :: rs).filter (· != r) = aux :: rs := by
        have hrs_f : rs.filter (· != r) = rs := by
          apply List.filter_eq_self.mpr
          intro x hx
          simp only [bne_iff_ne]
          intro hxe; subst hxe; exact hnd.1 hx
        have hb : (aux != r) = true := bne_iff_ne.mpr hr_ne_aux
        simp [List.filter, hb, hrs_f]
      have hst : AtomicGovStep (uniformGov (aux :: r :: rs)) (uniformGov (aux :: rs)) :=
        AtomicGovStep.removeOwner _ _ (uniformGov (aux :: r :: rs)).owners r
          (winning_full _ hv_cur) (by simp [uniformGov_ids])
          (by simp [uniformGov_ids, hfilt]) hv_nxt
      exact AtomicReach.step hst (ih hnd.2 hnot_rs)
  have hto_aux : AtomicReach g1 (uniformGov [aux]) :=
    hstep_norm.trans (hstep_add.trans (hrem_all g1.ids h1.1 haux_not))
  have hv_aux : ViableBase { owners := [(aux, 1)], T := 1 } :=
    uniformGov_viable [aux] (by simp) (by simp)
  exact hto_aux.trans (viable_base_reachable_from_genesis aux 1 1 g2 hv_aux h2)

/-! ### Constructive Viability-Preserving Silence-Removal Projection (Amendment A2) -/

/-- Minimal viability-preserving projection after silence removal leaves active owners `A`:
- `n = 1`: keep weight, clamp `T' := min oldT w1`.
- `n = 2`: keep both weights unchanged, set `T' := max w1 w2 + 1`.
- `n ≥ 3`, no majority (`2 * max < sum`): keep ALL weights unchanged, clamp `oldT` into `[max+1, sum-max]`.
- `n ≥ 3`, dominant owner (`2 * max ≥ sum`, e.g. `[5,1,1]`): cap ONLY the unique dominant owner
  down to `rest - 1` (leaving every other owner's weight unchanged!) and set `T' := rest`. -/
def silenceProject3 (A : List (Nat × Nat)) (oldT : Nat) : GovState :=
  let ws := A.map Prod.snd
  let m := listMax ws
  let s := listSum ws
  if 2 * m < s then
    { owners := A, T := max (m + 1) (min oldT (s - m)) }
  else
    let rest := s - m
    { owners := A.map (fun (o, w) => (o, min w (rest - 1))), T := rest }

def silenceProject (A : List (Nat × Nat)) (oldT : Nat) : GovState :=
  match A with
  | [] => { owners := [], T := 1 }
  | [(o1, w1)] => { owners := [(o1, w1)], T := max 1 (min oldT w1) }
  | [(o1, w1), (o2, w2)] => { owners := [(o1, w1), (o2, w2)], T := max w1 w2 + 1 }
  | _ => silenceProject3 A oldT

private theorem list_split_of_mem {α : Type} {l : List α} {x : α} (h : x ∈ l) :
    ∃ l1 l2 : List α, l = l1 ++ x :: l2 := by
  induction l with
  | nil => cases h
  | cons y ys ih =>
    cases h with
    | head => exact ⟨[], ys, rfl⟩
    | tail _ hm =>
      obtain ⟨l1, l2, heq⟩ := ih hm
      exact ⟨y :: l1, l2, by simp [heq]⟩

private theorem mem_le_sum_sub_one_of_len_ge_two {l : List Nat} {x : Nat}
    (hlen : l.length ≥ 2) (hpos : allPos l) (hx : x ∈ l) :
    x ≤ listSum l - 1 := by
  obtain ⟨a, b, heq⟩ := list_split_of_mem hx
  subst heq
  have hab_len : a.length + b.length ≥ 1 := by
    simp at hlen
    omega
  have ha_pos : allPos a := fun y hy => hpos y (List.mem_append_left _ hy)
  have hb_pos : allPos b := fun y hy => hpos y (List.mem_append_right _ (List.mem_cons_of_mem x hy))
  have ha_sum := listSum_ge_length_of_pos ha_pos
  have hb_sum := listSum_ge_length_of_pos hb_pos
  have hsum : listSum (a ++ x :: b) = listSum a + x + listSum b := by
    simp [listSum_append, listSum, Nat.add_assoc]
  omega

private theorem map_min_eq_self {l : List Nat} {cap : Nat} (hle : ∀ x ∈ l, x ≤ cap) :
    l.map (fun w => min w cap) = l := by
  induction l with
  | nil => rfl
  | cons y ys ih =>
    have hy : y ≤ cap := hle y (List.mem_cons_self ..)
    have hys : ∀ x ∈ ys, x ≤ cap := fun x hx => hle x (List.mem_cons_of_mem y hx)
    simp [Nat.min_eq_left hy, ih hys]

/-- **Silence Projection Soundness (`silenceProject_viable`)**:
For ANY non-empty duplicate-free set of remaining active owners `A` with positive weights
and ANY previous threshold `oldT`, `silenceProject A oldT` ALWAYS lands in `ViableBase`
and preserves the exact set of surviving owner IDs `A.map Prod.fst`! -/
theorem silenceProject_viable (A : List (Nat × Nat)) (oldT : Nat)
    (hne : A ≠ []) (hnd : (A.map Prod.fst).Nodup) (hpos : allPos (A.map Prod.snd)) :
    ViableBase (silenceProject A oldT) ∧ (silenceProject A oldT).ids = A.map Prod.fst := by
  match A with
  | [] => exact absurd rfl hne
  | [(o1, w1)] =>
    have hw1 : w1 ≥ 1 := hpos w1 (by simp)
    refine ⟨⟨?_, ⟨by simp [silenceProject, GovState.weights], ?_, by simp [silenceProject]; omega, ?_, ?_⟩, ?_⟩, rfl⟩
    · simp [silenceProject, GovState.ids]
    · intro x hx; simp [silenceProject, GovState.weights] at hx; omega
    · simp [silenceProject, GovState.weights, listSum]; omega
    · intro h2; simp [silenceProject, GovState.weights] at h2
    · intro h3; simp [silenceProject, GovState.weights] at h3
  | [(o1, w1), (o2, w2)] =>
    have hw1 : w1 ≥ 1 := hpos w1 (by simp)
    have hw2 : w2 ≥ 1 := hpos w2 (by simp)
    refine ⟨⟨?_, ⟨by simp [silenceProject, GovState.weights], ?_, by simp [silenceProject], ?_, ?_⟩, ?_⟩, rfl⟩
    · simpa [silenceProject, GovState.ids] using hnd
    · intro x hx; simp [silenceProject, GovState.weights] at hx; omega
    · simp [silenceProject, GovState.weights, listSum]; omega
    · intro _ x hx; simp [silenceProject, GovState.weights] at hx ⊢; omega
    · intro h3; simp [silenceProject, GovState.weights] at h3
  | (o1, w1) :: (o2, w2) :: (o3, w3) :: restA =>
    let As := (o1, w1) :: (o2, w2) :: (o3, w3) :: restA
    let ws := As.map Prod.snd
    let m := listMax ws
    let s := listSum ws
    have hws_len : ws.length ≥ 3 := by simp [ws, As]
    have hws_ne : ws ≠ [] := by simp [ws, As]
    have hproj_eq : silenceProject As oldT = silenceProject3 As oldT := rfl
    change ViableBase (silenceProject As oldT) ∧ (silenceProject As oldT).ids = As.map Prod.fst
    rw [hproj_eq]
    by_cases hnomaj : 2 * m < s
    · -- Subcase A: no owner holds ≥ 50%; weights unchanged, clamp T into [m+1, s-m]
      have hsp : silenceProject3 As oldT = { owners := As, T := max (m + 1) (min oldT (s - m)) } := by
        unfold silenceProject3
        dsimp only
        rw [ite_eq_left_iff]
        intro h; exact absurd hnomaj h
      have hT_ge : max (m + 1) (min oldT (s - m)) ≥ m + 1 := Nat.le_max_left _ _
      have hT_le : max (m + 1) (min oldT (s - m)) ≤ s - m := by
        apply Nat.max_le.mpr
        exact ⟨by omega, Nat.min_le_right _ _⟩
      rw [hsp]
      refine ⟨⟨hnd, ⟨hws_ne, hpos, by dsimp only; omega, by change s ≥ max (m + 1) (min oldT (s - m)); omega, ?_⟩, ?_⟩, rfl⟩
      · intro _ x hx
        have hxm : x ≤ m := mem_le_listMax hx
        change x < max (m + 1) (min oldT (s - m))
        omega
      · intro _ x hx
        have hxm : x ≤ m := mem_le_listMax hx
        change s - x ≥ max (m + 1) (min oldT (s - m))
        omega
    · -- Subcase B: unique dominant owner has 2*m ≥ s; cap only that owner to rest - 1, T' := rest
      let r := s - m
      let cap := r - 1
      have hsp : silenceProject3 As oldT =
          { owners := As.map (fun (o, w) => (o, min w cap)), T := r } := by
        unfold silenceProject3
        dsimp only
        rw [ite_eq_right_iff]
        intro h; exact absurd h hnomaj
      have hm_mem : m ∈ ws := listMax_mem hws_ne
      obtain ⟨l1, l2, hsplit⟩ := list_split_of_mem hm_mem
      have hsum_split : s = listSum l1 + m + listSum l2 := by
        change listSum ws = _
        rw [hsplit, listSum_append, listSum]
        omega
      have hr_eq : r = listSum (l1 ++ l2) := by
        rw [listSum_append]; omega
      have hl12_len : (l1 ++ l2).length ≥ 2 := by
        have hlen_split : ws.length = l1.length + 1 + l2.length := by
          rw [hsplit, List.length_append, List.length_cons]
          omega
        rw [List.length_append]
        omega
      have hl12_pos : allPos (l1 ++ l2) := by
        intro x hx
        apply hpos x
        change x ∈ ws
        rw [hsplit]
        cases List.mem_append.mp hx with
        | inl h => exact List.mem_append_left _ h
        | inr h => exact List.mem_append_right _ (List.mem_cons_of_mem m h)
      have hr_ge2 : r ≥ 2 := by
        rw [hr_eq]
        have := listSum_ge_length_of_pos hl12_pos
        omega
      have hcap_ge1 : cap ≥ 1 := by omega
      have hm_ge_r : m ≥ r := by omega
      have hcap_lt_m : cap < m := by omega
      have hl1_le : ∀ x ∈ l1, x ≤ cap := fun x hx => by
        have := mem_le_sum_sub_one_of_len_ge_two hl12_len hl12_pos (List.mem_append_left l2 hx)
        omega
      have hl2_le : ∀ x ∈ l2, x ≤ cap := fun x hx => by
        have := mem_le_sum_sub_one_of_len_ge_two hl12_len hl12_pos (List.mem_append_right l1 hx)
        omega
      have hmap_ws : ws.map (fun w => min w cap) = l1 ++ cap :: l2 := by
        rw [hsplit, List.map_append, List.map_cons]
        rw [map_min_eq_self hl1_le, map_min_eq_self hl2_le, Nat.min_eq_right (Nat.le_of_lt hcap_lt_m)]
      have hsum_new : listSum (ws.map (fun w => min w cap)) = 2 * r - 1 := by
        rw [hmap_ws, listSum_append, listSum]
        have : listSum l1 + listSum l2 = r := by rw [← listSum_append]; exact hr_eq.symm
        omega
      have hids : (As.map (fun (o, w) => (o, min w cap))).map Prod.fst = As.map Prod.fst := by
        clear hsp hm_mem l1 l2 hsplit hsum_split hr_eq hl12_len hl12_pos hr_ge2 hcap_ge1 hm_ge_r
          hcap_lt_m hl1_le hl2_le hmap_ws hsum_new hws_len hws_ne hnomaj hpos hnd hne
        induction As with
        | nil => rfl
        | cons p ps ih => simp [ih]
      have hweights : (As.map (fun (o, w) => (o, min w cap))).map Prod.snd = ws.map (fun w => min w cap) := by
        change (As.map (fun (o, w) => (o, min w cap))).map Prod.snd = (As.map Prod.snd).map (fun w => min w cap)
        clear hsp hm_mem l1 l2 hsplit hsum_split hr_eq hl12_len hl12_pos hr_ge2 hcap_ge1 hm_ge_r
          hcap_lt_m hl1_le hl2_le hmap_ws hsum_new hws_len hws_ne hnomaj hpos hnd hne hids
        induction As with
        | nil => rfl
        | cons p ps ih => simp [ih]
      rw [hsp]
      change ViableBase { owners := As.map (fun (o, w) => (o, min w cap)), T := r } ∧
        (As.map (fun (o, w) => (o, min w cap))).map Prod.fst = As.map Prod.fst
      refine ⟨⟨?_, ⟨?_, ?_, by dsimp only; omega, ?_, ?_⟩, ?_⟩, hids⟩
      · change ((As.map (fun (o, w) => (o, min w cap))).map Prod.fst).Nodup
        rw [hids]; exact hnd
      · change (As.map (fun (o, w) => (o, min w cap))).map Prod.snd ≠ []
        rw [hweights, hmap_ws]
        intro h
        have := List.append_eq_nil_iff.mp h
        simp at this
      · change allPos ((As.map (fun (o, w) => (o, min w cap))).map Prod.snd)
        rw [hweights]
        intro x hx
        obtain ⟨w, hw, rfl⟩ := List.mem_map.mp hx
        have hwp := hpos w hw
        omega
      · change listSum ((As.map (fun (o, w) => (o, min w cap))).map Prod.snd) ≥ r
        rw [hweights, hsum_new]; omega
      · intro _ x hx
        change x ∈ (As.map (fun (o, w) => (o, min w cap))).map Prod.snd at hx
        rw [hweights] at hx
        obtain ⟨w, _, rfl⟩ := List.mem_map.mp hx
        have : min w cap ≤ cap := Nat.min_le_right _ _
        change min w cap < r; omega
      · intro _ x hx
        change x ∈ (As.map (fun (o, w) => (o, min w cap))).map Prod.snd at hx
        rw [hweights] at hx
        obtain ⟨w, _, rfl⟩ := List.mem_map.mp hx
        have : min w cap ≤ cap := Nat.min_le_right _ _
        change listSum ((As.map (fun (o, w) => (o, min w cap))).map Prod.snd) - min w cap ≥ r
        rw [hweights, hsum_new]; omega

/-- When `n ≥ 3` and no remaining owner holds ≥ 50%, `silenceProject` leaves ALL weights untouched! -/
theorem silenceProject_preserves_weights_when_possible (A : List (Nat × Nat)) (oldT : Nat)
    (hlen : A.length ≥ 3) (hnomaj : 2 * listMax (A.map Prod.snd) < listSum (A.map Prod.snd)) :
    (silenceProject A oldT).owners = A := by
  match A, hlen with
  | (o1, w1) :: (o2, w2) :: (o3, w3) :: restA, _ =>
    let As := (o1, w1) :: (o2, w2) :: (o3, w3) :: restA
    have hsp : silenceProject As oldT =
        { owners := As, T := max (listMax (As.map Prod.snd) + 1) (min oldT (listSum (As.map Prod.snd) - listMax (As.map Prod.snd))) } := by
      change silenceProject3 As oldT = _
      unfold silenceProject3
      dsimp only
      rw [ite_eq_left_iff]
      intro h; exact absurd hnomaj h
    change (silenceProject As oldT).owners = As
    rw [hsp]

/-- Concrete check on `[5, 1, 1]` (from `[5, 5, 1, 1]`): projects cleanly to `[1, 1, 1], T = 2`! -/
theorem silenceProject_511_example :
    silenceProject [(1, 5), (2, 1), (3, 1)] 6 = { owners := [(1, 1), (2, 1), (3, 1)], T := 2 } := by
  decide

/-! ## 6. Four Join-Crack Counterexamples (Proved in Lean) -/

/-! ### Crack 1: Write-Only Stored-Rule Oracle (Laws 13 + 29 + 40 vs Laws 37 & 45) -/

namespace Crack1_WriteOnlyOracle

structure PartState where
  secret : Bool
  deriving DecidableEq

structure Perms where
  seeP   : Bool
  writeP : Bool
  deriving DecidableEq

/-- Law 37 observer view of Part P: `none` when caller lacks `see`. -/
def obsPart (perms : Perms) (st : PartState) : Option PartState :=
  if perms.seeP then some st else none

/-- A valid Law 13 stored rule on Part P: refuses only, reads Part P as P's readers see it. -/
def law13StoredRule (readerView : PartState) (_payload : Unit) : Bool :=
  !readerView.secret  -- true = accept, false = refuse

/-- Verdict returned to sender via Law 40 refusal receipt (`true` = accepted, `false` = refused). -/
def judgeWrite (perms : Perms) (st : PartState) (payload : Unit) : Bool :=
  perms.writeP && law13StoredRule st payload

/-- **Crack 1 (`write_only_stored_rule_oracle`)**:
Under Law 29 (`writeP = true, seeP = false`), Law 13 (stored rule reads Part P as readers see it),
and Law 40 (sender sees own verdict/receipt), two histories with identical `see`-views for `bob`
yield DIFFERENT verdicts — leaking 1 bit of secret state from Part P to a write-only sender
(violating Law 37 / Law 45 non-interference)! -/
theorem write_only_stored_rule_oracle :
    let bobPerms : Perms := { seeP := false, writeP := true }
    let h0 : PartState := { secret := false }
    let h1 : PartState := { secret := true }
    obsPart bobPerms h0 = obsPart bobPerms h1 ∧
    judgeWrite bobPerms h0 () ≠ judgeWrite bobPerms h1 () := by
  decide

end Crack1_WriteOnlyOracle

/-! ### Crack 2: Shared Lender Quota Covert Channel (Laws 43 + 50 vs Laws 36, 44 & 45) -/

namespace Crack2_SharedLenderQuota

inductive Part | pubA | secB deriving DecidableEq

structure LaneQuotaState where
  pubAData     : Nat
  secBData     : Nat
  aliceUsed    : Nat   -- Law 43: one count for alice, shared across all borrowers of alice
  aliceCap     : Nat   -- Law 50: cap = 1
  deriving DecidableEq

/-- Public agent `ag` only has `see` on `pubA` (not `secB`). -/
def agObs (s : LaneQuotaState) : Nat := s.pubAData

/-- A secret act on `secB` triggers Alice's stored reaction `R`, charging Alice's shared count. -/
def secretActAndReaction (s : LaneQuotaState) : LaneQuotaState :=
  { s with secBData := s.secBData + 1, aliceUsed := s.aliceUsed + 1 }

/-- Agent `ag` (borrowing from Alice) submits an act to `pubA`; accepted iff `aliceUsed < aliceCap`. -/
def judgeAgentOnPubA (s : LaneQuotaState) : Bool :=
  s.aliceUsed < s.aliceCap

/-- **Crack 2 (`shared_lender_quota_covert_channel`)**:
Even with hidden counts in receipts (Law 36/40), Law 43's single lender-attributed count
lets secret activity on `secB` (firing Alice's stored reaction) exhaust Alice's budget and
flip the accept/refuse verdict of Alice's public agent `ag` on `pubA`, leaking `secB` across parts! -/
theorem shared_lender_quota_covert_channel :
    let s0 : LaneQuotaState := { pubAData := 0, secBData := 0, aliceUsed := 0, aliceCap := 1 }
    let s1 : LaneQuotaState := secretActAndReaction s0
    agObs s0 = agObs s1 ∧
    judgeAgentOnPubA s0 ≠ judgeAgentOnPubA s1 := by
  decide

end Crack2_SharedLenderQuota

/-! ### Crack 3: Dynamic Audience Drift Leak (Laws 45 + 35) -/

namespace Crack3_DynamicAudienceDrift

inductive Person | alice | dave | eve deriving DecidableEq

structure TwoPartWorld where
  partPVal : Bool              -- secret on Lane 1 Part P
  partQVal : Option Bool       -- target on Lane 2 Part Q (starts empty)
  audP     : Person → Bool     -- Lane 1 Part P audience
  audQ     : Person → Bool     -- Lane 2 Part Q audience
  ownerL2  : Person            -- owner of Lane 2 (does NOT hold see on Lane 1 Part P!)

/-- Naive dynamic IFC check: allows stored code to copy `P -> Q` without release iff `audQ ⊆ audP` NOW. -/
def dynamicSubAud (w : TwoPartWorld) : Bool :=
  (List.all [Person.alice, Person.dave, Person.eve] (fun p => !w.audQ p || w.audP p))

/-- Step 1: Stored reaction copies `partPVal` into `partQVal` when `dynamicSubAud` passes (no release!). -/
def reactionCopyPtoQ (w : TwoPartWorld) : TwoPartWorld :=
  if dynamicSubAud w then { w with partQVal := some w.partPVal } else w

/-- Step 2: Lane 2 owner `dave` (who lacks `see(P)`) grants `see(Q)` to `eve`. -/
def grantSeeQ (w : TwoPartWorld) (target : Person) : TwoPartWorld :=
  { w with audQ := fun p => w.audQ p || (p == target) }

/-- Law 35 read-whole on Part Q: whoever holds `see(Q)` reads all Q ever said! -/
def readPartQ (w : TwoPartWorld) (p : Person) : Option Bool :=
  if w.audQ p then w.partQVal else none

/-- **Crack 3 (`dynamic_audience_drift_leak`)**:
Write-time dynamic `Aud(Q) ⊆ Aud(P)` passes at Step 1 (`{alice} ⊆ {alice}`), letting stored
code copy secret `s` from `P` to `Q` with NO release. At Step 2, Lane 2's owner `dave`
(who NEVER held `see(P)` and cannot release `P`!) grants `see(Q)` to `eve` (who NEVER held `see(P)`).
By Law 35 (read whole), `eve` reads `s` — distinguishing `s = false` from `s = true`! -/
theorem dynamic_audience_drift_leak :
    let mk (s : Bool) : TwoPartWorld :=
      { partPVal := s
        partQVal := none
        audP := fun p => p == Person.alice
        audQ := fun p => p == Person.alice
        ownerL2 := Person.dave }
    let w0 := grantSeeQ (reactionCopyPtoQ (mk false)) Person.eve
    let w1 := grantSeeQ (reactionCopyPtoQ (mk true)) Person.eve
    -- Neither dave (grantor) nor eve (reader) ever held see(P):
    (mk false).audP Person.dave = false ∧
    (mk false).audP Person.eve = false ∧
    w0.audP Person.eve = false ∧
    -- Dynamic check passed at Step 1:
    dynamicSubAud (mk false) = true ∧
    -- Yet eve observes different values on Part Q, extracting secret `s`!
    readPartQ w0 Person.eve ≠ readPartQ w1 Person.eve := by
  decide

end Crack3_DynamicAudienceDrift

/-! ### Crack 4: Single-Owner Limit-Zero Bricking (Laws 50 + 19) -/

namespace Crack4_LimitZeroBricking

inductive ActKind
  | addOwner | removeOwner | reweight | changeT | close   -- the 5 acts (Law 17 & 19)
  | setLaneLimit (newLim : Nat)                           -- Law 50 (NOT one of the 5!)
  | ordinaryWrite                                         -- regular act
  deriving DecidableEq

structure Act where
  kind     : ActKind
  size     : Nat
  size_pos : size ≥ 1    -- every serialized act has positive size (≥ 1 byte / 1 unit)

def isOneOfFive : ActKind → Bool
  | .addOwner | .removeOwner | .reweight | .changeT | .close => true
  | _ => false

structure LaneState where
  laneLimit : Nat
  closed    : Bool
  deriving DecidableEq

/-- Literal Law 19 + Law 50 step:
ONLY the 5 acts bypass `laneLimit`. `setLaneLimit` (by any single owner per Law 50!) is NOT
exempt from `laneLimit`, so once `laneLimit = 0`, no act with `size ≥ 1` can change it back! -/
def step (s : LaneState) (a : Act) : LaneState :=
  if s.closed then s
  else if !isOneOfFive a.kind && a.size > s.laneLimit then s  -- refused by lane limit!
  else
    match a.kind with
    | .setLaneLimit n => { s with laneLimit := n }
    | .close => { s with closed := true }
    | _ => s

def runTrace (s : LaneState) : List Act → LaneState
  | [] => s
  | a :: rest => runTrace (step s a) rest

theorem step_preserves_zero_limit (s : LaneState) (a : Act)
    (h0 : s.laneLimit = 0) : (step s a).laneLimit = 0 := by
  unfold step
  split
  · exact h0
  · split
    · exact h0
    · rename_i _ hnotref
      cases hk : a.kind with
      | setLaneLimit n =>
        have hgt : a.size > s.laneLimit := by have := a.size_pos; omega
        simp [hk, isOneOfFive, hgt] at hnotref
      | close => simp [h0]
      | addOwner => exact h0
      | removeOwner => exact h0
      | reweight => exact h0
      | changeT => exact h0
      | ordinaryWrite => exact h0

/-- **Crack 4 (`single_owner_limit_zero_bricking`)**:
Starting from an open lane with `laneLimit = 100`, ONE owner executes `setLaneLimit 0` (Law 50).
Thereafter, across EVERY possible future trace `tr : List Act` (even backed by unanimous `T`!),
`laneLimit` stays permanently `0` — recovery is bricked because Law 19 exempts only the 5 acts! -/
theorem single_owner_limit_zero_bricking :
    let s0 : LaneState := { laneLimit := 100, closed := false }
    let attack : Act := { kind := .setLaneLimit 0, size := 1, size_pos := by omega }
    let s1 := step s0 attack
    s1.laneLimit = 0 ∧ ∀ tr : List Act, (runTrace s1 tr).laneLimit = 0 := by
  intro s0 attack s1
  have hs1 : s1.laneLimit = 0 := by decide
  refine ⟨hs1, ?_⟩
  intro tr
  suffices ∀ s : LaneState, s.laneLimit = 0 → (runTrace s tr).laneLimit = 0 from this s1 hs1
  induction tr with
  | nil => intro s hs; exact hs
  | cons a rest ih =>
    intro s hs
    exact ih (step s a) (step_preserves_zero_limit s a hs)

end Crack4_LimitZeroBricking

end Waist1.Contradictions

/-! ## 7. Axiom Hygiene Verification (zero `sorry`, zero custom axioms) -/

#print axioms Waist1.Contradictions.trapped_genesis_n1_to_n2
#print axioms Waist1.Contradictions.n2_single_remove_impossible
#print axioms Waist1.Contradictions.law18_base_threshold_iff_no_majority
#print axioms Waist1.Contradictions.n4_equal_single_remove_blocked
#print axioms Waist1.Contradictions.n4_two_step_blocked
#print axioms Waist1.Contradictions.n4_5511_silence_no_threshold_exists
#print axioms Waist1.Contradictions.law18_readingC_forces_two_of_n
#print axioms Waist1.Contradictions.law18_readingC_equal_weights_two_of_n
#print axioms Waist1.Contradictions.silence_timer_catch22
#print axioms Waist1.Contradictions.viable_base_reachable_from_genesis
#print axioms Waist1.Contradictions.viable_base_connected
#print axioms Waist1.Contradictions.silenceProject_viable
#print axioms Waist1.Contradictions.Crack1_WriteOnlyOracle.write_only_stored_rule_oracle
#print axioms Waist1.Contradictions.Crack2_SharedLenderQuota.shared_lender_quota_covert_channel
#print axioms Waist1.Contradictions.Crack3_DynamicAudienceDrift.dynamic_audience_drift_leak
#print axioms Waist1.Contradictions.Crack4_LimitZeroBricking.single_owner_limit_zero_bricking

