import Machine.Laws.B_Judging
import Machine.LawsPairs.B_Judging
import Machine.Proofs.Basic

/-!
# Section B, proofs 4: `anIdIsMadeForItsLane` (law 54, the arbiter of run 3)

False on the frozen core (negation proved): two rows of A in one line, under
ids made for lanes 3 and 7, are both taken.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.BJudging4
open Machine Machine.Proofs Machine.Pairs Machine.LawsPairs

def r3 : Act := { rowIn 530 (me 1) 5 101 1 with id := .picked (.person 1) 3 530 }
def r7 : Act := { rowIn 531 (me 1) 5 101 2 with id := .picked (.person 1) 7 531 }

/-- Law 54: the second row is taken after the first, though their ids carry lanes 3 and 7. -/
theorem anIdIsMadeForItsLane_false :
    ¬ Machine.Laws.anIdIsMadeForItsLane := by
  intro h
  have hj : ∃ j ∈ (run Table.v3 b0 lane3 [r3]).record,
      j.verdict = .taken ∧ j.act.id = .picked (.person 1) 3 530 := by decide +kernel
  obtain ⟨j, hm, hv, hid⟩ := hj
  have := h b0 lane3 [r3] r7 j (by decide +kernel) hm hv (.person 1) (.person 1) 7 531 3 530
    (by decide +kernel) hid
  revert this
  decide +kernel

end Machine.Proofs.BJudging4
