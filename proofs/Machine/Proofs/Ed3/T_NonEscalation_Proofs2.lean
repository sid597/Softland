import Machine.Laws.T_NonEscalation
import Machine.LawsPairs.T_NonEscalation

/-!
# T. Non-escalation (`Machine/Laws/T_NonEscalation.lean`), run 4, tier 2

`nonEscalation` is false of the frozen core, at a reached lane. Part 1 reads
the act as it was sent (`backedByTheirOwners l now a` asks each voice it cites
to name `contentOf a`), while the judge of `Table.v5` reads it with the ids it
makes (`judge` reads `Table.v5.idsOf a`, whose `tBacked` asks the voice to name
`contentOf (Table.v5.idsOf a)`), and so does the voice its owner gave
(`LawsPairs.T4.vote` names `contentOf (Table.v5.idsOf target)`). An owner act
whose start was sent with an id other than the one the gate makes
(`⟨aid (pers 1) 999, 0⟩`, where the gate makes `⟨aid (pers 1) 75, 0⟩`) has
another content as sent: the lane takes it on its owner's voice, it takes T,
and part 1 fails for the voice it cites.

The history: lane 5 of `LawsPairs.T4` from the deploy `tD` (person 1 makes the
lane and owns it alone, T = 1); person 1's voice for the owner act; the owner
act (it sets the timer to 5, naming the owner state it replaces). One person,
no agent. Checked by `decide +kernel`; no `sorry`, no `native_decide`, no
axiom of ours. Not through the contract (a closed history, evaluated).
-/

namespace Machine.Proofs.Ed3.T_NonEscalation2
open Machine Machine.Laws Machine.LawsPairs.T4

/-- Person 1's owner act, its one start sent with the id `⟨aid (pers 1) 999, 0⟩`
(the gate makes `⟨aid (pers 1) 75, 0⟩`): the timer set to 5, the current
owner state named, standing on the owner state and her voice. -/
def ownerAct : Act :=
  { id := aid (pers 1) 75, sender := pers 1, place := .fixed,
    starts := [{ id := mid (pers 1) 999 0, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨S, 1, 1⟩], T := 1, timer := some 5 }),
                 slot := some (0, 0), replaces := some OS }],
    standsOn := [OS, V] }

def hist : List Act := h0 ++ [vote ownerAct]
def w : Whole := wOf hist
def b : BaseRecord := w.base.2
def l : Line := lineOf hist

theorem reached : ReachedLane Table.v5 b l :=
  ⟨w, 5, ⟨tD, [5], hist.map (.lane 5), by decide +kernel, by decide +kernel, rfl⟩, rfl,
    by decide +kernel⟩

theorem next : nextActAt Table.v5 b l ownerAct :=
  Or.inr ⟨reached, by decide +kernel⟩

theorem defaults : voicesAtTheirDefaults l.state = true := by decide +kernel

theorem taken : l.answer Table.v5 b ownerAct = .judged .taken := by decide +kernel

theorem takesT_ownerAct : takesT l.state ownerAct = true := by decide +kernel

/-- The voice the owner act cites names its content with the made ids, which
is not its content as sent. -/
theorem voiceNamesOther :
    (citedVoices ownerAct l.state.started).any (fun v =>
      match v.payload with
      | .names c _ => c != contentOf ownerAct
      | _ => true) = true := by decide +kernel

/-- The owner act is taken at the line and the next step shows it: after it
the lane's record ends with it, taken. -/
theorem takenInTheHistory : (lineOf (hist ++ [ownerAct])).verdicts =
    [.taken, .taken, .taken] := by decide +kernel

theorem nonEscalation_false : ¬ nonEscalation := by
  intro h
  have h1 := (((h b l ownerAct next defaults).1 taken).1 takesT_ownerAct).1
  obtain ⟨x, os, -, hv, -⟩ := h1
  obtain ⟨v, hmem, hne⟩ := List.any_eq_true.1 voiceNamesOther
  have hp := (hv v hmem).2.1
  rw [hp] at hne
  simp at hne

end Machine.Proofs.Ed3.T_NonEscalation2
