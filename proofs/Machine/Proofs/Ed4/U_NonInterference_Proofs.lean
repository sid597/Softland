import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct
import Machine.Laws.U_NonInterference
import Machine.LawsPairs.T_NonEscalation
import Machine.LawsPairs.U_NonInterference

/-!
# U. Non-interference, run 5, tier 1, on `Frozen: 28c5f962`

Both statements are false on the frozen core, by one cause (D6, the map's
"mend E (pilot) ... law 28" and "mend U" lines of `R5/next-edition.md`): the
pair is `LawsPairs.U5`'s last one. Lane 5, from the empty machine and the
base's first acts; owner 1 gives everyone give (no see) on part 5; person 4
gives person 9 from it. Against the line without person 4's give, person 7
(who holds nothing and is none of law 28's four) meets every hypothesis, the
give being hidden from her (`State.rightHiddenUnder`), but the core's
`Line.rightsSeenBy (.person 7)` shows it to her (its giver branch reads
`x.heldBy who`, and everyone holds the give to everyone). So the second
conclusion of both statements fails. The two lines are reached
(`ReachedWhole`, the first arrivals being `firstActs`). It is a state a lane
reaches (rule 4: not an unreached state).

The step that checks the two lines (reached, hiding, `sent`, the reads) is
`decide +kernel` on one closed history, as `Ed3/U_NonInterference_Proofs.lean`
and the pairs' `#guard`s do; it ranges over no history, and ran in seconds.
No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed4.U_NonInterference
open Machine Machine.Laws Machine.ReachedExamples Machine.LawsPairs.T6 Machine.LawsPairs.U5

def b : BaseRecord := Machine.LawsPairs.T6.bOf hG
def l₁ : Line := Machine.LawsPairs.T6.run hG9
def l₂ : Line := Machine.LawsPairs.T6.run hG

theorem hyps : twoReachedLinesOfOnePlace Table.v5 b l₁ l₂ ∧
    Line.differOnlyInHiddenUnder (b.flatMap (·.agents)) 7 l₁ l₂ = true ∧
    Sent.butBefore l₁.state.sent = Sent.butBefore l₂.state.sent ∧
    l₁.rightsSeenBy (.person 7) ≠ l₂.rightsSeenBy (.person 7) := by
  refine ⟨Or.inr ⟨wE Table.v5 (hG9.map (.lane 5)), wE Table.v5 (hG.map (.lane 5)), 5,
    ⟨[5], firstActs ++ hG9.map (.lane 5), by decide +kernel, rfl⟩,
    ⟨[5], firstActs ++ hG.map (.lane 5), by decide +kernel, rfl⟩,
    by decide +kernel, rfl, by decide +kernel, by decide +kernel⟩,
    by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- Laws 24, 28; D6: false at a reached pair of lines. Person 7 is none of the
four who may see person 4's give from a give to everyone, and the core shows
it to her. -/
theorem nonInterference_false : ¬ Machine.Laws.nonInterference := fun h =>
  hyps.2.2.2 (h b l₁ l₂ 7 hyps.1 hyps.2.1 hyps.2.2.1).2.1

/-- The same pair: the second conclusion is the same. -/
theorem nonInterferenceForNamesNotHidden_false :
    ¬ Machine.Laws.nonInterferenceForNamesNotHidden := fun h =>
  hyps.2.2.2 (h b l₁ l₂ 7 hyps.1 hyps.2.1 hyps.2.2.1).2.1

end Machine.Proofs.Ed4.U_NonInterference
