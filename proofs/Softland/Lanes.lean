/-!
# Lanes, and why a gate reads its own lane only

Each lane has its own state. An act belongs to one lane, and its gate reads
that lane's state and nothing else. Then acts in two lanes give the same state
in either order, which is what "run again gives the same" needs when no order
holds between lanes. A gate that reads another lane's present loses it.

No library is used here.
-/

namespace Softland.Lanes

section
variable {L σ α : Type} [DecidableEq L]

/-- One act on many lanes: only the act's own lane changes, and the change
depends only on that lane's state. -/
def laneStep (stepL : σ → α → σ) (laneOf : α → L) (st : L → σ) (a : α) : L → σ :=
  fun l => if l = laneOf a then stepL (st l) a else st l

/-- **Acts in two different lanes give the same state in either order.** -/
theorem lanes_commute (stepL : σ → α → σ) (laneOf : α → L) (st : L → σ) (a b : α)
    (hab : laneOf a ≠ laneOf b) :
    laneStep stepL laneOf (laneStep stepL laneOf st a) b
      = laneStep stepL laneOf (laneStep stepL laneOf st b) a := by
  funext l
  by_cases ha : l = laneOf a
  · simp [laneStep, ha, hab]
  · by_cases hb : l = laneOf b
    · simp [laneStep, hb, Ne.symm hab]
    · simp [laneStep, ha, hb]

end

/-! A gate that reads another lane's present. Two lanes, each a Boolean. -/

inductive Toy where
  /-- Lane 0 becomes true. -/
  | set0
  /-- Lane 1 becomes what lane 0 holds at that moment. -/
  | copy

def toyStep (s : Bool × Bool) : Toy → Bool × Bool
  | .set0 => (true, s.2)
  | .copy => (s.1, s.1)

/-- **A gate that reads another lane's present does not come out the same in
every order.** The two acts are in two lanes, and the two orders differ. -/
theorem reading_another_lane_breaks_order :
    toyStep (toyStep (false, false) Toy.set0) Toy.copy
      ≠ toyStep (toyStep (false, false) Toy.copy) Toy.set0 := by
  decide

end Softland.Lanes
