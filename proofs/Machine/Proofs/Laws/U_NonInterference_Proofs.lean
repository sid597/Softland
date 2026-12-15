import Machine.LawsPairs
import Machine.Laws.U_NonInterference

/-!
# `nonInterference` is false on the frozen core

The pair `clash` of `LawsPairs/U_NonInterference.lean`: person 4's new row in
part 6 under the id 500, which person 1's row in part 5 holds in one history
and not in the other. Person 4 may not see part 5, so the two histories differ
only in what is hidden from her (`Line.differOnlyInHiddenFor`), yet her act
is taken in one and refused `.live` in the other.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Laws
open Machine Machine.Pairs Machine.LawsPairs

theorem nonInterference_false : ¬ Machine.Laws.nonInterference := by
  intro h
  have := h b0 lane3 (hDark ++ [dWrite6]) (hDark ++ [aRow, dWrite6]) 4
    (by decide +kernel) (by decide +kernel)
  have h4 := this.2.2.2 clash rfl (by decide +kernel)
  have e1 : answerAfter .v3 b0 lane3 (hDark ++ [dWrite6]) clash = .judged T := by decide +kernel
  have e2 : answerAfter .v3 b0 lane3 (hDark ++ [aRow, dWrite6]) clash = .judged (R .live) := by
    decide +kernel
  rw [e1, e2] at h4
  cases h4

end Machine.Proofs.Laws
