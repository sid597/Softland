import Machine.LawsPairs
import Machine.Laws.U_NonInterference

/-!
# `nonInterference` is false on the frozen core

The statement now stands on the laws' hiding (`Line.differOnlyInHiddenUnder`,
laws 40, 43, 60) and compares receipts by law 40. The pair `uRunRow` of
`LawsPairs/U_NonInterference.lean` (neon's break 2): D (person 4) may write in
part 5 but not see it, and lends write to agent 9, which the base `uCap2`
keeps for nobody; the cap is 2. Agent 9's row is someone else's agent's
(law 60), so hidden from her, and the lines after `[]` and after `[uRunRow]`
are alike for her by the laws. The core counts agent 9's row to her: her own
row `uDRow` is taken after `[]` and refused `.limit` after `[uRunRow]`.

The older witness, the pair `clash` (B1), still goes through under the new
hiding: `nonInterference_false_clash`. Person 4's new row in part 6 under the
id 500, which person 1's row in part 5 holds in one history and not in the
other, is taken in one and refused `.live` in the other.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Laws
open Machine Machine.Pairs Machine.LawsPairs

theorem nonInterference_false : ¬ Machine.Laws.nonInterference := by
  intro h
  have := h uCap2 uState [] [uRunRow] 4 (by decide +kernel) (by decide +kernel)
  have h4 := this.2.2.2 uDRow rfl (by decide +kernel)
  have e1 : answerAfter .v3 uCap2 uState [] uDRow = .judged T := by decide +kernel
  have e2 : answerAfter .v3 uCap2 uState [uRunRow] uDRow = .judged (R .limit) := by
    decide +kernel
  rw [e1, e2] at h4
  cases h4

/-- The pair `clash` (B1), the first witness, still a counterexample under the
laws' hiding. -/
theorem nonInterference_false_clash : ¬ Machine.Laws.nonInterference := by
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
