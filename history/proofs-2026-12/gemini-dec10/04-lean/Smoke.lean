/- Phase 0 minimal pure-Lean 4 toolchain smoke test. -/

namespace SoftlandSmoke

inductive Step where
  | inc : Step
  | noop : Step
  deriving DecidableEq, Repr

def applyStep (s : Nat) : Step → Nat
  | .inc => s + 1
  | .noop => s

def runTrace (s : Nat) (ts : List Step) : Nat :=
  ts.foldl applyStep s

theorem applyStep_mono (s : Nat) (st : Step) : s ≤ applyStep s st := by
  cases st <;> simp [applyStep]

theorem runTrace_mono (s : Nat) (ts : List Step) : s ≤ runTrace s ts := by
  induction ts generalizing s with
  | nil =>
    simp [runTrace]
  | cons st rest ih =>
    simp only [runTrace, List.foldl_cons]
    exact Nat.le_trans (applyStep_mono s st) (ih (applyStep s st))

theorem runTrace_reachable :
    ∃ ts : List Step, runTrace 0 ts = 3 :=
  ⟨[.inc, .noop, .inc, .inc], rfl⟩

#eval runTrace 0 [.inc, .noop, .inc, .inc]
#print axioms runTrace_mono
#print axioms runTrace_reachable

end SoftlandSmoke
