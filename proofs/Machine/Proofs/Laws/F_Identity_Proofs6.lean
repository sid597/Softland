import Machine.Laws.F_Identity
import Machine.LawsPairs.F_Identity
import Machine.Proofs.Basic

/-!
# Section F, proofs 6: `anAgentIsOnePersonsAgent` (laws 40, 43, 55, 60; the arbiter of run 3)

False on the frozen core (negation proved): from `aBase3`, whose policy holds
no agent, persons 1 and 2 each keep that agent 9 is theirs, in their own
records; both acts are taken, and the base's policy holds `(9, 1)` and `(9, 2)`.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.FIdentity6
open Machine Machine.Proofs Machine.Pairs Machine.LawsPairs

def twoClaims : List Act := [agentIsHers 670 1 9, agentIsHers 672 2 9 (me 2) 2]

theorem anAgentIsOnePersonsAgent_false :
    ¬ Machine.Laws.anAgentIsOnePersonsAgent := by
  intro h
  have hn : (policyOf aBase3).agents = [] := by decide +kernel
  have := h aBase3 twoClaims 9 1 2 (by decide +kernel)
    (by intro m x y hx; rw [hn] at hx; simp at hx)
    (by decide +kernel) (by decide +kernel)
  revert this
  decide +kernel

end Machine.Proofs.FIdentity6
