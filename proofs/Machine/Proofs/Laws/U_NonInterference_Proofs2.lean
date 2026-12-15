import Machine.LawsPairs
import Machine.Laws.U_NonInterference

/-!
# `nonInterferenceForNamesNotHidden` is false on the frozen core

`nonInterferenceForNamesNotHidden_false`: the pair `uRunRow` of
`LawsPairs/U_NonInterference.lean` (neon's break 2, laws 43, 60), as for
`nonInterference_false` in `U_NonInterference_Proofs.lean`. The statement now
stands on the laws' hiding (`Line.differOnlyInHiddenUnder`) and compares
receipts by law 40. Agent 9, which the base `uCap2` keeps for nobody, writes on
D's lend in part 5, which she may not see; the core counts the row to her, so
her own row `uDRow`, which names nothing hidden, is taken after `[]` and refused
`.limit` after `[uRunRow]`.

The second try's witness below still goes through under the new hiding
(`nonInterferenceForNamesNotHidden_false_bySent`): the new hypothesis does not
hold `State.sent` equal either.

Second try of stage 2, section U. The break does not go through an id that
her act names, nor through anything hidden: the judge reads `State.sent`, the
fold of the taken acts on the fixed path with who sent each (law 21), and
`Line.differOnlyInHiddenFor` does not hold `sent` the same. A person who owns
nothing reads no receipt of an owner's close, so two lines can differ only in
which owner sent the close.

Lane `lane3t` (A, B, C, T = 2, the silence timer at 10). A challenges B at
time 0; A and C give voices for a close and for a removal of B by silence,
whose new owner state is D's own (law 21's setting). Then the lane is closed
on A's and C's voices: in `hB` B sends the close, in `hA` A does. For D
(person 4) the two lines are alike: the same items, ends, clocks and receipts
(none). D sends the removal at time 20. In `hA` B's time has run out: the act
rests on silence, is at level 0, and the closed lane takes it. In `hB` B's
own close stopped her clock: the act is at level 1 and is refused `.close`.

No `sorry`, no `native_decide`, no axiom of ours (`decide +kernel` only).
-/

namespace Machine.Proofs.Laws
open Machine Machine.Pairs Machine.LawsPairs

/-- The owner state of `lane3t` without B's seat, T kept at 2. -/
def u2OsB : OwnerState :=
  match ownerState lane3t.started with
  | some (_, os) => { os with seats := os.seats.filter (·.id != 102), T := 2 }
  | none => { seats := [], T := 0 }

/-- D's removal of B by silence at time 20, citing the voices `v`. -/
def u2RmB (v : List Id) : Act := ownerAct 370 (me 4) 100 u2OsB v [] [102] { time := 20 }

/-- The close the voices agree to (its content does not name its sender). -/
def u2Close : Act := close 351 (me 1) none []

/-- A challenges B; A and C give voices for the close and for the removal. -/
def u2Pre : List Act :=
  [challenge 360 1 101 2, voice 811 1 101 u2Close (some 100),
   voice 813 3 103 u2Close (some 100),
   voice 814 1 101 (u2RmB []) (some 100), voice 815 3 103 (u2RmB []) (some 100)]

/-- B sends the close. -/
def u2HB : List Act := u2Pre ++ [close 351 (me 2) none [811, 813]]
/-- A sends the close. -/
def u2HA : List Act := u2Pre ++ [close 351 (me 1) none [811, 813]]

theorem nonInterferenceForNamesNotHidden_false :
    ¬ Machine.Laws.nonInterferenceForNamesNotHidden := by
  intro h
  have := h uCap2 uState [] [uRunRow] 4 (by decide +kernel) (by decide +kernel)
  have h4 := this.2.2.2 uDRow rfl (by decide +kernel) (by decide +kernel) (by decide +kernel)
  have e1 : answerAfter .v3 uCap2 uState [] uDRow = .judged T := by decide +kernel
  have e2 : answerAfter .v3 uCap2 uState [uRunRow] uDRow = .judged (R .limit) := by
    decide +kernel
  rw [e1, e2] at h4
  cases h4

/-- The second try's witness (the sender of the close, `State.sent`), still a
counterexample under the laws' hiding. -/
theorem nonInterferenceForNamesNotHidden_false_bySent :
    ¬ Machine.Laws.nonInterferenceForNamesNotHidden := by
  intro h
  have := h b0 lane3t u2HB u2HA 4 (by decide +kernel) (by decide +kernel)
  have h4 := this.2.2.2 (u2RmB [814, 815]) rfl (by decide +kernel) (by decide +kernel)
    (by decide +kernel)
  have e1 : answerAfter .v3 b0 lane3t u2HB (u2RmB [814, 815]) = .judged (R .close) := by
    decide +kernel
  have e2 : answerAfter .v3 b0 lane3t u2HA (u2RmB [814, 815]) = .judged T := by
    decide +kernel
  rw [e1, e2] at h4
  cases h4

end Machine.Proofs.Laws
