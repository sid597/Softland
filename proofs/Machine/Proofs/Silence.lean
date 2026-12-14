import Machine.Proofs.Basic

/-!
# Item 2: silence

The eight statements of `MACHINE.md` §16 item 2. The first three hold for
every winning family or every list of weights; the rest are evaluations.
-/

namespace Machine.Proofs
open Machine

/-- The owners left after a removal by silence. -/
theorem mem_rest {F : Family} {out : List Nat} {o : Nat} :
    o ∈ (F.silence out).owners ↔ o ∈ F.owners ∧ o ∉ out := by
  simp [Family.silence, List.mem_filter]

theorem silence_wins {F : Family} {out S : List Nat} :
    (F.silence out).wins S = true ↔
      F.wins (S.filter (F.silence out).owners.contains) = true ∨
        ∀ o ∈ (F.silence out).owners, o ∈ S := by
  show (F.wins (S.filter (F.silence out).owners.contains) ||
    (F.silence out).owners.all S.contains) = true ↔ _
  rw [Bool.or_eq_true, List.all_eq_true]
  simp only [List.contains_iff_mem]

/-- Laws 18, 21. -/
theorem silenceKeepsLaw18 : Machine.silenceKeepsLaw18 := by
  rintro F out ⟨hd, -, h0, h1⟩ ⟨o, ho, hout⟩
  have hor : o ∈ (F.silence out).owners := mem_rest.2 ⟨ho, hout⟩
  have hdr : (F.silence out).owners.Nodup :=
    List.Nodup.sublist (List.filter_sublist (l := F.owners)) (distinct_iff.1 hd)
  refine ⟨distinct_iff.2 hdr, silence_wins.2 (.inr fun _ h => h), ?_, ?_⟩
  · rw [← Bool.not_eq_true, silence_wins]
    rintro (h | h)
    · simp [h0] at h
    · cases h o hor
  · intro h2 p hp
    have hlen : 2 ≤ F.owners.length :=
      Nat.le_trans h2 (List.filter_sublist (l := F.owners)).length_le
    rw [← Bool.not_eq_true, silence_wins]
    rintro (h | h)
    · have : [p].filter (F.silence out).owners.contains = [p] := by simp [hp]
      rw [this, h1 hlen p (mem_rest.1 hp).1] at h
      cases h
    · have hsub : (F.silence out).owners ⊆ [p] := fun x hx => h x hx
      have := hdr.length_le_of_subset hsub
      simp at this
      omega

/-- Law 21. -/
theorem silenceKeepsNoRace : Machine.silenceKeepsNoRace := by
  rintro F out hF ⟨o, ho, hout⟩ S S' hS hS'
  have hor : o ∈ (F.silence out).owners := mem_rest.2 ⟨ho, hout⟩
  have key : ∀ S : List Nat, F.wins (S.filter (F.silence out).owners.contains) = true →
      ∃ x ∈ S, x ∈ (F.silence out).owners := by
    intro S h
    obtain ⟨x, hx, -⟩ := hF _ _ h h
    simp only [List.mem_filter, List.contains_iff_mem] at hx
    exact ⟨x, hx⟩
  rcases silence_wins.1 hS with h | h <;> rcases silence_wins.1 hS' with h' | h'
  · obtain ⟨x, hx, hx'⟩ := hF _ _ h h'
    exact ⟨x, (List.mem_filter.1 hx).1, (List.mem_filter.1 hx').1⟩
  · obtain ⟨x, hx, hr⟩ := key S h
    exact ⟨x, hx, h' x hr⟩
  · obtain ⟨x, hx, hr⟩ := key S' h'
    exact ⟨x, h x hr, hx⟩
  · exact ⟨o, h o hor, h' o hor⟩

/-! ### Weights -/

theorem foldl_weights (l : List (Nat × Nat)) (n : Nat) :
    l.foldl (fun n w => n + w.2) n = n + l.foldl (fun n w => n + w.2) 0 := by
  induction l generalizing n with
  | nil => simp
  | cons w l ih => rw [List.foldl_cons, List.foldl_cons, ih, ih (0 + w.2)]; omega

@[simp] theorem weightOf_nil (S : List Nat) : weightOf [] S = 0 := rfl

theorem weightOf_cons (w : Nat × Nat) (ws : List (Nat × Nat)) (S : List Nat) :
    weightOf (w :: ws) S = (if w.1 ∈ S then w.2 else 0) + weightOf ws S := by
  unfold weightOf
  by_cases h : w.1 ∈ S
  · simp only [List.filter_cons, List.contains_iff_mem, h, ite_true, List.foldl_cons]
    rw [foldl_weights]
    omega
  · simp [h]

/-- Only membership of the voters matters. -/
theorem weightOf_congr {ws : List (Nat × Nat)} {S S' : List Nat}
    (h : ∀ w ∈ ws, (w.1 ∈ S ↔ w.1 ∈ S')) : weightOf ws S = weightOf ws S' := by
  induction ws with
  | nil => rfl
  | cons w ws ih =>
    rw [weightOf_cons, weightOf_cons, ih (fun x hx => h x (List.mem_cons_of_mem _ hx))]
    simp [h w (List.mem_cons_self ..)]

theorem weightOf_le_total (ws : List (Nat × Nat)) (S : List Nat) (A : List Nat)
    (hA : ∀ w ∈ ws, w.1 ∈ A) : weightOf ws S ≤ weightOf ws A := by
  induction ws with
  | nil => exact Nat.le_refl _
  | cons w ws ih =>
    have := ih (fun x hx => hA x (List.mem_cons_of_mem _ hx))
    rw [weightOf_cons, weightOf_cons, ite_eq_left (hA w (List.mem_cons_self ..))]
    split <;> omega

/-- With weights of at least 1, a set has the whole weight only if everyone is
in it. -/
theorem all_of_total {ws : List (Nat × Nat)} {S A : List Nat}
    (hA : ∀ w ∈ ws, w.1 ∈ A) (hp : ∀ w ∈ ws, 1 ≤ w.2)
    (h : weightOf ws A ≤ weightOf ws S) : ∀ w ∈ ws, w.1 ∈ S := by
  induction ws with
  | nil => intro w hw; cases hw
  | cons w ws ih =>
    have hA' := fun x hx => hA x (List.mem_cons_of_mem w hx)
    have hp' := fun x hx => hp x (List.mem_cons_of_mem w hx)
    have hle := weightOf_le_total ws S A hA'
    have h1 := hp w (List.mem_cons_self ..)
    rw [weightOf_cons, weightOf_cons, ite_eq_left (hA w (List.mem_cons_self ..))] at h
    by_cases hw : w.1 ∈ S
    · rw [ite_eq_left hw] at h
      intro x hx
      rcases List.mem_cons.1 hx with rfl | hx
      · exact hw
      · exact ih hA' hp' (by omega) x hx
    · rw [ite_eq_right hw] at h
      omega

/-- The weight of the voters who remain, said over the remaining weights. -/
theorem weightOf_rest (ws : List (Nat × Nat)) (out S : List Nat) :
    weightOf ws (S.filter (fun o => !out.contains o)) =
      weightOf (ws.filter (fun w => !out.contains w.1)) S := by
  induction ws with
  | nil => rfl
  | cons w ws ih =>
    rw [weightOf_cons, ih]
    by_cases ho : w.1 ∈ out <;> simp [ho, weightOf_cons]

theorem min_le_iff {a b c : Nat} : min a b ≤ c ↔ a ≤ c ∨ b ≤ c := by omega

/-- Laws 17, 21. Distinct owners are not needed for it. -/
theorem silenceIsThePagesRule : Machine.silenceIsThePagesRule := by
  intro ws T out S _ hp
  rw [Bool.eq_iff_iff]
  let rest := ws.filter (fun w => !out.contains w.1)
  have hR : ((Family.weighted ws T).silence out).owners = rest.map (·.1) := by
    simp [Family.silence, Family.weighted, rest, List.filter_map, Function.comp_def]
  have hA : ∀ w ∈ rest, w.1 ∈ rest.map (·.1) := fun w hw => List.mem_map.2 ⟨w, hw, rfl⟩
  have hp' : ∀ w ∈ rest, 1 ≤ w.2 := fun w hw => hp w (List.mem_filter.1 hw).1
  have hw : weightOf ws (S.filter (rest.map (·.1)).contains) = weightOf rest S := by
    rw [← weightOf_rest]
    apply weightOf_congr
    intro w hw
    simp only [List.mem_filter, List.contains_iff_mem, rest, List.mem_map]
    constructor
    · rintro ⟨h1, w', ⟨-, h2⟩, h3⟩
      exact ⟨h1, by rw [← h3]; exact h2⟩
    · rintro ⟨h1, h2⟩
      exact ⟨h1, w, ⟨hw, h2⟩, rfl⟩
  rw [silence_wins, hR]
  show decide (T ≤ weightOf ws (S.filter (rest.map (·.1)).contains)) = true ∨ _ ↔
    decide (min T (weightOf rest (rest.map (·.1))) ≤ weightOf rest S) = true
  rw [hw, decide_eq_true_iff, decide_eq_true_iff, min_le_iff]
  refine or_congr Iff.rfl ⟨?_, ?_⟩
  · intro h
    refine Nat.le_of_eq (weightOf_congr fun w hw => ?_)
    exact ⟨fun h' => h _ h', fun _ => hA w hw⟩
  · intro h o ho
    obtain ⟨w, hw, rfl⟩ := List.mem_map.1 ho
    exact all_of_total hA hp' h w hw

/-- Law 17. -/
theorem theFloorOfOneIsNeeded : Machine.theFloorOfOneIsNeeded := by
  unfold Machine.theFloorOfOneIsNeeded
  decide

/-- Law 21. -/
theorem severalAreRemovedInOneAct : Machine.severalAreRemovedInOneAct := by
  unfold Machine.severalAreRemovedInOneAct
  decide

/-- Laws 17, 18. Owners 1 and 2 reach T, and so do owners 3 and 4. -/
theorem aRaceAtFourOwnersOfOne : Machine.aRaceAtFourOwnersOfOne := by
  intro h
  obtain ⟨x, h1, h2⟩ := h [1, 2] [3, 4] (by decide) (by decide)
  simp at h1 h2
  omega

/-- Laws 17, 18. Any two sets that reach 3 hold two of the three owners each. -/
theorem noRaceAtThreeOwnersOfTwo : Machine.noRaceAtThreeOwnersOfTwo := by
  intro S S' h h'
  simp only [Family.weighted, weightOf_cons, weightOf_nil, decide_eq_true_iff] at h h'
  by_cases a1 : 1 ∈ S <;> by_cases b1 : 1 ∈ S'
  · exact ⟨1, a1, b1⟩
  all_goals
    by_cases a2 : 2 ∈ S <;> by_cases b2 : 2 ∈ S' <;>
    by_cases a3 : 3 ∈ S <;> by_cases b3 : 3 ∈ S' <;>
    first
    | exact ⟨2, a2, b2⟩
    | exact ⟨3, a3, b3⟩
    | (simp [a1, a2, a3] at h; done)
    | (simp [b1, b2, b3] at h'; done)

/-- Law 17. Two winning sets and two losing sets have the same members
between them, so any weights give them the same sum. -/
theorem noWeightsForTwoSeatKinds : Machine.noWeightsForTwoSeatKinds := by
  rintro ⟨ws, T, h⟩
  have hw : ∀ S, twoMajorities S = true → T ≤ weightOf ws S := fun S hS => by
    have := h S
    rw [hS] at this
    simpa [Family.weighted] using this
  have hl : ∀ S, twoMajorities S = false → ¬ T ≤ weightOf ws S := fun S hS => by
    have := h S
    rw [hS] at this
    simpa [Family.weighted] using this
  have w1 := hw [1, 2, 4, 5] (by decide)
  have w2 := hw [1, 3, 4, 6] (by decide)
  have l1 := hl [1, 2, 3, 4] (by decide)
  have l2 := hl [1, 4, 5, 6] (by decide)
  have same : ∀ ws : List (Nat × Nat),
      weightOf ws [1, 2, 4, 5] + weightOf ws [1, 3, 4, 6] =
        weightOf ws [1, 2, 3, 4] + weightOf ws [1, 4, 5, 6] := by
    intro ws
    induction ws with
    | nil => rfl
    | cons w ws ih =>
      simp only [weightOf_cons, List.mem_cons, List.not_mem_nil, or_false]
      by_cases h1 : w.1 = 1 <;> by_cases h2 : w.1 = 2 <;> by_cases h3 : w.1 = 3 <;>
        by_cases h4 : w.1 = 4 <;> by_cases h5 : w.1 = 5 <;> by_cases h6 : w.1 = 6 <;>
        simp [h1, h2, h3, h4, h5, h6] <;> omega
  have := same ws
  omega

end Machine.Proofs
