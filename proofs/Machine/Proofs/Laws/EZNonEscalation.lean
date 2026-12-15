import Machine.Proofs.Laws.EZEscalation
import Machine.Proofs.Laws.ADWellMade

/-!
# Non-escalation, whole

`nonEscalation_of_wellMade` (in `EZEscalation.lean`) with the other half's
proof that a well-made state stays well made (`ADWellMade.lean`). This file is
the only one of the `EZ` files that imports an `AD` file.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Laws

/-- Laws 17, 21, 22, 24, 32, 52, 53, 56. -/
theorem nonEscalation : Machine.Laws.nonEscalation :=
  nonEscalation_of_wellMade aWellMadeStateStaysWellMade

end Machine.Proofs.Laws
