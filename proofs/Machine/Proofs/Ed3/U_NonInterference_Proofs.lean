import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct
import Machine.Laws.U_NonInterference
import Machine.LawsPairs.T_NonEscalation
import Machine.LawsPairs.U_NonInterference

/-!
# U. Non-interference (`Machine/Laws/U_NonInterference.lean`), run 4, tier 1

Both statements are false on the frozen core, at reached lines (the breaker's
pair, `BreakU` of `proofs/.lake/scratch/T_NonEscalation+U_NonInterference/breakU.lean`):
lane 5 of the pairs (`U4.hB`), then person 4 lends see and write of part 5 to
the stored reaction 3 (taken). In one run the reaction sends a row into part 6,
which is refused `.backed`. The two lines hold the same state; the record of
one holds the refused act, whose root is person 4 (`actRoot`: the root of the
reaction's lend, C12). `Line.receiptsHersUnder` (law 40) does not count it and
`Line.seenBy 4` does, so the first conclusion fails. The two lines are reached
(`ReachedWhole`), and `sent` is equal as the states are. Cause: C12 (law 40,
`Line.seenBy` reads `Judged.root`); it is not an unreached state.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.U_NonInterference
open Machine Machine.Laws Machine.LawsPairs.U4

def LR : Id := mid (pers 4) 30
def lendR : Act :=
  { id := aid (pers 4) 30, sender := pers 4, place := .part 5,
    starts := [{ id := LR, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨5, true, true, false⟩), src := some G, hangs := true }],
    standsOn := [G] }
def rid : ActId := .caused (.reaction 3) (aid (pers 4) 99)
def reactRow : Act :=
  { id := rid, sender := { who := .reaction 3 }, place := .part 6,
    starts := [{ id := ⟨rid, 0⟩, kind := .row, holder := .reaction 3,
                 payload := .body (.row (.value 1)), slot := some (2, 2), src := some LR }],
    standsOn := [LR], cause := some { act := aid (pers 4) 99, place := none, depth := 1 } }
def hRB : List Act := hB ++ [lendR]
def hRA : List Act := hRB ++ [reactRow]
def b : BaseRecord := bOf hRB
def l₁ : Line := lineOf hRA
def l₂ : Line := lineOf hRB

theorem hyps : twoReachedLinesOfOnePlace Table.v5 b l₁ l₂ ∧
    Line.differOnlyInHiddenUnder (b.flatMap (·.agents)) 4 l₁ l₂ = true ∧
    Sent.butBefore l₁.state.sent = Sent.butBefore l₂.state.sent ∧ l₁.seenBy 4 ≠ l₂.seenBy 4 := by
  refine ⟨Or.inr ⟨wOf hRA, wOf hRB, 5,
    ⟨tD, [5], hRA.map (.lane 5), by decide +kernel, by decide +kernel, rfl⟩,
    ⟨tD, [5], hRB.map (.lane 5), by decide +kernel, by decide +kernel, rfl⟩,
    by decide +kernel, rfl, by decide +kernel, by decide +kernel⟩,
    by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- Laws 40, 43, 60; C12: false at a reached line (the reaction's refused row
is counted to person 4 on her lend, and her `seenBy` holds its receipt). -/
theorem nonInterference_false : ¬ Machine.Laws.nonInterference := fun h =>
  hyps.2.2.2 (h b l₁ l₂ 4 hyps.1 hyps.2.1 hyps.2.2.1).1

/-- The same pair: the first conclusion is the same. -/
theorem nonInterferenceForNamesNotHidden_false :
    ¬ Machine.Laws.nonInterferenceForNamesNotHidden := fun h =>
  hyps.2.2.2 (h b l₁ l₂ 4 hyps.1 hyps.2.1 hyps.2.2.1).1

end Machine.Proofs.Ed3.U_NonInterference
