/-!
# Standing ties back

A permission stands when it has not ended and, if it is lent, the permission
that it is lent from stands. Nothing else stands. "Nothing else" is the point:
it is the smallest set with that property, so lends in a circle stand nowhere
and every standing permission ties back to one that stands on its own.

No library is used here.
-/

namespace Softland.Standing

variable {π : Type}

/-- The permissions that stand, given what each is lent from and which have
ended. An inductive definition is the smallest set that its rules allow. -/
inductive Stands (lentFrom : π → Option π) (ended : π → Prop) : π → Prop where
  /-- A permission that is not lent and has not ended stands on its own. -/
  | own (p : π) : lentFrom p = none → ¬ ended p → Stands lentFrom ended p
  /-- A lent permission that has not ended stands while its lender stands. -/
  | lent (p q : π) : lentFrom p = some q → ¬ ended p → Stands lentFrom ended q →
      Stands lentFrom ended p

variable {lentFrom : π → Option π} {ended : π → Prop}

/-- **Standing ties back** to a permission that stands on its own. -/
theorem ties_back {p : π} (h : Stands lentFrom ended p) :
    ∃ r, lentFrom r = none ∧ Stands lentFrom ended r := by
  induction h with
  | own p hp he => exact ⟨p, hp, Stands.own p hp he⟩
  | lent p q _ _ _ ih => exact ih

/-- While a lent permission stands, the one that it is lent from stands. -/
theorem lender_stands {p q : π} (h : Stands lentFrom ended p)
    (hpq : lentFrom p = some q) : Stands lentFrom ended q := by
  cases h with
  | own _ hp _ =>
    rw [hpq] at hp
    cases hp
  | lent _ q' hpq' _ hq =>
    have e : q = q' := Option.some.inj (hpq.symm.trans hpq')
    subst e
    exact hq

/-- **What is lent falls with its lender.** -/
theorem falls_with_lender {p q : π} (hpq : lentFrom p = some q)
    (hq : ¬ Stands lentFrom ended q) : ¬ Stands lentFrom ended p :=
  fun hp => hq (lender_stands hp hpq)

/-- **Lends in a circle stand nowhere.** Two permissions lent from each other
give nothing, whatever else the table holds. -/
theorem circle_stands_nowhere {p q : π}
    (hpq : lentFrom p = some q) (hqp : lentFrom q = some p) :
    ¬ Stands lentFrom ended p := by
  have key : ∀ r, Stands lentFrom ended r → r ≠ p ∧ r ≠ q := by
    intro r hr
    induction hr with
    | own r hr _ =>
      constructor
      · intro h
        rw [h, hpq] at hr
        cases hr
      · intro h
        rw [h, hqp] at hr
        cases hr
    | lent r r' hrr' _ _ ih =>
      constructor
      · intro h
        rw [h, hpq] at hrr'
        exact ih.2 (Option.some.inj hrr').symm
      · intro h
        rw [h, hqp] at hrr'
        exact ih.1 (Option.some.inj hrr').symm
  intro hp
  exact (key p hp).1 rfl

end Softland.Standing
