import Machine.LawsDefs
import Machine.Reached

namespace Machine.Laws

/-- The next act the machine judges at a reached line (laws 3, 5, 7): at the
base, stamped at its own position (`baseStep`); at a lane, judged at a base
point that exists in the base's record as it then stands (`Whole.pointsExist`),
which `b` is. `Reached.lean` (frozen) says the line, not the act that arrives
at it, so the statements of every section say it here, once (rule 4). Written
by run 4's pilot (E's mend) and moved here by the runner, unchanged. -/
def nextActAt (t : Table) (b : BaseRecord) (l : Line) (a : Act) : Prop :=
  -- edition 4 (D10, law 5): stamped at the newest point that exists
  (ReachedBase t b l ∧ (t.baseAtOwnPosition = true → a.stamp.base = b.length - 1)) ∨
  (ReachedLane t b l ∧ (judgingPoint t l.state a).base < b.length)

end Machine.Laws
