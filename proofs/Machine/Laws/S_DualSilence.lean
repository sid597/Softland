import Machine.LawsDefs

namespace Machine.Laws

/-! ## The dual game and silence (laws 17, 18, 21; `LAWS.md` section L, "who
could then block every change") -/

/-- Laws 17, 18; section L. Who can block: in a monotone family, a set of
owners blocks every change exactly when it meets every winning set of owners.
A veto player is an owner who blocks alone. Claimed for every monotone
family. -/
def whoCanBlock : Prop :=
  ∀ (F : Family) (B : List Nat), F.Monotone →
    (F.blockers.wins B = true ↔
      ∀ S, F.wins S = true → (∀ o ∈ S, o ∈ F.owners) → ∃ o ∈ S, o ∈ B)

/-- Law 17; section L. For weights, who can block is one number: where the
owners can reach T, a set blocks exactly when its weight reaches the whole
weight less T, plus 1. Claimed for every weighted family that can reach its
T. -/
def theBlockersOfWeightsAreANumber : Prop :=
  ∀ (ws : List (Nat × Nat)) (T : Nat) (B : List Nat),
    T ≤ weightOf ws (ws.map (·.1)) →
    (Family.weighted ws T).blockers.wins B = decide (blockersT ws T ≤ weightOf ws B)

/-- Law 17; section L. The blockers of the blockers are the winning sets
again. Claimed for every weighted family. -/
def theBlockersOfTheBlockersAreTheWinners : Prop :=
  ∀ (ws : List (Nat × Nat)) (T : Nat) (S : List Nat),
    (Family.weighted ws T).blockers.blockers.wins S = (Family.weighted ws T).wins S

/-- Laws 18, 21. Vetoes are kept by a removal: in a monotone family, a set
that blocks every change still blocks after a removal by silence, as long as
one of its owners remains. So an owner who could block alone can still block
alone. Claimed for every monotone family. -/
def vetoesAreKeptByARemoval : Prop :=
  ∀ (F : Family) (out B : List Nat), F.Monotone → F.blockers.wins B = true →
    (∃ o ∈ B, o ∈ F.owners ∧ o ∉ out) →
    (F.silence out).blockers.wins B = true

/-- Law 21. Removing two sets one after the other is removing their union: the
owners who remain are the same, and the same sets win. The result does not
depend on the order. `severalAreRemovedInOneAct` shows that what may be
removed does. Claimed for every family. -/
def removingTwoSetsIsRemovingTheirUnion : Prop :=
  ∀ (F : Family) (out₁ out₂ S : List Nat),
    ((F.silence out₁).silence out₂).owners = (F.silence (out₁ ++ out₂)).owners ∧
    ((F.silence out₁).silence out₂).wins S = (F.silence (out₁ ++ out₂)).wins S

end Machine.Laws
