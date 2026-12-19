/- Minimal pure-Lean 4 smoke check for Softland formal kernel target. -/
import Std.Data.TreeMap

namespace Softland.Smoke

inductive Action where
  | advance : Action
  | hold : Action
  deriving DecidableEq, Repr

structure BoundedState where
  epoch : Nat
  limit : Nat
  deriving DecidableEq, Repr

def BoundedState.withinLimit (s : BoundedState) : Bool :=
  decide (s.epoch ≤ s.limit)

def step (s : BoundedState) : Action → BoundedState
  | .advance =>
    if s.epoch < s.limit then
      { s with epoch := s.epoch + 1 }
    else
      s
  | .hold => s

def run (s : BoundedState) (trace : List Action) : BoundedState :=
  trace.foldl step s

theorem step_preserves_bound (s : BoundedState) (a : Action)
    (h : s.epoch ≤ s.limit) :
    (step s a).epoch ≤ (step s a).limit := by
  cases a with
  | advance =>
    simp only [step]
    split
    · next hlt => exact Nat.succ_le_of_lt hlt
    · exact h
  | hold =>
    exact h

theorem run_preserves_bound (s : BoundedState) (trace : List Action)
    (h : s.epoch ≤ s.limit) :
    (run s trace).epoch ≤ (run s trace).limit := by
  induction trace generalizing s with
  | nil =>
    exact h
  | cons a rest ih =>
    simp only [run, List.foldl_cons]
    exact ih (step s a) (step_preserves_bound s a h)

theorem run_reaches_limit :
    ∃ trace : List Action,
      run { epoch := 0, limit := 2 } trace = { epoch := 2, limit := 2 } :=
  ⟨[.advance, .hold, .advance, .advance], rfl⟩

#eval (run { epoch := 0, limit := 2 } [.advance, .hold, .advance, .advance],
       (run { epoch := 0, limit := 2 } [.advance, .hold, .advance, .advance]).withinLimit)
#print axioms step_preserves_bound
#print axioms run_preserves_bound
#print axioms run_reaches_limit

end Softland.Smoke
