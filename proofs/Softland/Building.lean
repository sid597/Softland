/-!
# What can be built from what

"Built from" is a closure on sets of things: what you have you can use, more
ground gives more, and what is built from built things is built. Adoption, a
built thing taken into the ground, then widens nothing.

No library is used here.
-/

namespace Softland

/-- What can be built from a set of things. -/
structure Building (θ : Type) where
  built : (θ → Prop) → (θ → Prop)
  /-- What you have, you can use. -/
  has : ∀ X x, X x → built X x
  /-- More ground, more built. -/
  more : ∀ X Y, (∀ x, X x → Y x) → ∀ x, built X x → built Y x
  /-- What is built from built things is built. -/
  again : ∀ X x, built (built X) x → built X x

namespace Building

variable {θ : Type}

/-- Tools on tools on tools stay inside what the ground gives: building on
what was built adds nothing beyond building. -/
theorem built_built (b : Building θ) (G : θ → Prop) (y : θ) :
    b.built (b.built G) y ↔ b.built G y :=
  ⟨b.again G y, b.has (b.built G) y⟩

/-- **Adoption never widens what can be built.** Taking a thing `x` that was
built from the ground `G` into the ground changes who has it and who keeps it,
and nothing about what can be built. -/
theorem adoption (b : Building θ) (G : θ → Prop) (x : θ) (hx : b.built G x) (y : θ) :
    b.built (fun z => G z ∨ z = x) y ↔ b.built G y := by
  constructor
  · intro hy
    apply b.again G y
    refine b.more (fun z => G z ∨ z = x) (b.built G) ?_ y hy
    intro z hz
    rcases hz with hz | hz
    · exact b.has G z hz
    · rw [hz]
      exact hx
  · intro hy
    exact b.more G (fun z => G z ∨ z = x) (fun z hz => Or.inl hz) y hy

end Building

end Softland
