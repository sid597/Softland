import Machine.Laws.S_DualSilence
import Machine.LawsDefs
import Machine.Proofs.Silence

/-!
# The dual game and silence (`Machine/Laws.lean`; laws 17, 18, 21)

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.S_DualSilence
open Machine Machine.Proofs

/-- Laws 17, 18; section L. -/
theorem whoCanBlock : Machine.Laws.whoCanBlock := by
  intro F B hm
  simp only [Family.blockers, Bool.not_eq_true']
  constructor
  · intro h S hS hown
    refine Classical.byContradiction fun hno => ?_
    have hsub : ∀ o ∈ S, o ∈ F.owners.filter (fun o => !B.contains o) := by
      intro o ho
      refine List.mem_filter.2 ⟨hown o ho, ?_⟩
      have : o ∉ B := fun hb => hno ⟨o, ho, hb⟩
      simpa using this
    rw [hm S _ hsub hS] at h
    cases h
  · intro h
    cases hw : F.wins (F.owners.filter (fun o => !B.contains o)) with
    | false => rfl
    | true =>
      exfalso
      obtain ⟨o, ho, hb⟩ := h _ hw (fun o ho => (List.mem_filter.1 ho).1)
      have := (List.mem_filter.1 ho).2
      simp [hb] at this

/-- The weight of the owners outside `B` and the weight of `B` make the whole. -/
theorem sds_weight_split (B : List Nat) :
    ∀ (ws : List (Nat × Nat)) (A : List Nat), (∀ w ∈ ws, w.1 ∈ A) →
      weightOf ws (A.filter (fun o => !B.contains o)) + weightOf ws B = weightOf ws A
  | [], _, _ => rfl
  | w :: ws, A, hA => by
    have h1 := sds_weight_split B ws A (fun x hx => hA x (List.mem_cons_of_mem _ hx))
    have hw := hA w (List.mem_cons_self ..)
    rw [weightOf_cons, weightOf_cons, weightOf_cons]
    by_cases hb : w.1 ∈ B
    · have : w.1 ∉ A.filter (fun o => !B.contains o) := by simp [hb]
      simp only [this, hb, hw, ite_false, ite_true]
      omega
    · have : w.1 ∈ A.filter (fun o => !B.contains o) := by simp [hb, hw]
      simp only [this, hb, hw, ite_false, ite_true]
      omega

/-- Law 17; section L. -/
theorem theBlockersOfWeightsAreANumber : Machine.Laws.theBlockersOfWeightsAreANumber := by
  intro ws T B hT
  have hA : ∀ w ∈ ws, w.1 ∈ ws.map (·.1) := fun w hw => List.mem_map_of_mem hw
  have hs := sds_weight_split B ws (ws.map (·.1)) hA
  have hle := weightOf_le_total ws B (ws.map (·.1)) hA
  simp only [Family.blockers, Family.weighted]
  rw [Bool.eq_iff_iff]
  simp only [Bool.not_eq_true', decide_eq_false_iff_not, decide_eq_true_eq, Nat.not_le]
  unfold blockersT
  constructor <;> intro h <;> omega

/-- Law 17; section L. -/
theorem theBlockersOfTheBlockersAreTheWinners :
    Machine.Laws.theBlockersOfTheBlockersAreTheWinners := by
  intro ws T S
  have e : weightOf ws ((ws.map (·.1)).filter (fun o =>
      !((ws.map (·.1)).filter (fun o => !S.contains o)).contains o)) = weightOf ws S := by
    apply weightOf_congr
    intro w hw
    have : w.1 ∈ ws.map (·.1) := List.mem_map_of_mem hw
    simp [List.mem_filter, this]
  simp only [Family.blockers, Family.weighted, Bool.not_not]
  rw [e]

/-- Laws 18, 21. -/
theorem vetoesAreKeptByARemoval : Machine.Laws.vetoesAreKeptByARemoval := by
  rintro F out B hm hB ⟨o, hoB, hoO, hout⟩
  simp only [Family.blockers, Family.silence, Bool.not_eq_true'] at hB ⊢
  rw [Bool.or_eq_false_iff]
  constructor
  · cases hw : F.wins (((F.owners.filter (fun o => !out.contains o)).filter
        (fun o => !B.contains o)).filter (F.owners.filter (fun o => !out.contains o)).contains) with
    | false => rfl
    | true =>
      refine absurd (hm _ _ ?_ hw) (by rw [hB]; simp)
      intro x hx
      simp only [List.mem_filter, List.contains_iff_mem, Bool.not_eq_true',
        List.contains_eq_mem, decide_eq_false_iff_not] at hx ⊢
      exact ⟨hx.1.1.1, hx.1.2⟩
  · cases hw : (F.owners.filter (fun o => !out.contains o)).all
        ((F.owners.filter (fun o => !out.contains o)).filter (fun o => !B.contains o)).contains with
    | false => rfl
    | true =>
      have hoR : o ∈ F.owners.filter (fun o => !out.contains o) := by simp [hoO, hout]
      have := List.all_eq_true.1 hw o hoR
      simp [hoB] at this

/-- Law 21. -/
theorem removingTwoSetsIsRemovingTheirUnion :
    Machine.Laws.removingTwoSetsIsRemovingTheirUnion := by
  intro F out₁ out₂ S
  have hR : (F.owners.filter (fun o => !out₁.contains o)).filter (fun o => !out₂.contains o) =
      F.owners.filter (fun o => !(out₁ ++ out₂).contains o) := by
    rw [List.filter_filter]
    apply List.filter_congr
    intro x _
    simp [Bool.and_comm]
  refine ⟨hR, ?_⟩
  simp only [Family.silence]
  rw [← hR]
  generalize hR1 : F.owners.filter (fun o => !out₁.contains o) = R₁
  generalize hR2 : R₁.filter (fun o => !out₂.contains o) = R₂
  have hsub : ∀ x ∈ R₂, x ∈ R₁ := fun x hx => by rw [← hR2] at hx; exact (List.mem_filter.1 hx).1
  have e : (S.filter R₂.contains).filter R₁.contains = S.filter R₂.contains := by
    rw [List.filter_filter]
    apply List.filter_congr
    intro x _
    cases h : R₂.contains x
    · simp
    · have := hsub x (by simpa using h)
      simp [this]
  rw [e]
  have hmid : R₁.all (S.filter R₂.contains).contains = true → R₂.all S.contains = true := by
    intro h
    refine List.all_eq_true.2 fun x hx => ?_
    have := List.all_eq_true.1 h x (hsub x hx)
    simp only [List.contains_iff_mem, List.mem_filter] at this
    simpa using this.1
  cases h1 : F.wins (S.filter R₂.contains) <;> cases h2 : R₁.all (S.filter R₂.contains).contains <;>
    cases h3 : R₂.all S.contains <;> simp_all

end Machine.Proofs.Ed3.S_DualSilence
