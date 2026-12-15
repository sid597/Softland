import Machine.Laws.I_Beside
import Machine.Pairs

/-!
# I. Beside the lines, second file (`Machine/Laws/I_Beside.lean`; laws 47, 48, 52)

`bytesAndAVaultEntryAreErasedByTheirPersonOrByT` is false on the frozen core
(d7a609cc) and is proved false here, by a history from `lane3` in which every
act is taken.

The statement asks every voice an erase cites to name the current owner state.
The core's `tBacked` (under `Table.v3`: `voiceKeepsState` and
`voiceDiesWithState` on) asks that only where the current owner state's own
`voiceDiesWithState` is on: `!(t.voiceDiesWithState && os.voiceDiesWithState)
|| under == some sid`. An owner act may replace the state with one where it is
off (law 53's default made a setting of the owner state), and from then on a
voice given under the older state still counts. D's
`anActThatTakesTPassesInOneWay` carries that condition
(`os.voiceDiesWithState = true → u = some x`); this statement does not.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.IBeside
open Machine Machine.Pairs

namespace ErasedUnderAnOlderState

/-- The lane's three owners, T = 2, with voices that outlive their state. -/
def osKeep : OwnerState := { os3 2 with voiceDiesWithState := false }

/-- B's owner act that keeps the owners and turns law 53's first default off. -/
def keep (v : List Id) : Act := ownerAct 612 (me 2) 100 osKeep v

/-- A erases D's hold 401 in part 5, citing voices `v`. -/
def er (v : List Id) : Act := endOf 420 (me 1) (.part 5) [401] v

/-- A gives D full rights; D uploads bytes (hold 401); A and B give voices to
erase them under owner state 100; B and C pass `keep`, which replaces state
100 by state 612. -/
def hist : List Act :=
  [g1, up, voice 421 1 101 (er []) (some 100), voice 422 2 102 (er []) (some 100),
   voice 613 2 102 (keep []) (some 100), voice 614 3 103 (keep []) (some 100), keep [613, 614]]

def s : State := stateOf hist

-- every act of the history is taken, and so is the erase after it
#guard verdicts .v3 b0 lane3 (hist ++ [er [421, 422]]) == List.replicate 8 .taken

end ErasedUnderAnOlderState

open ErasedUnderAnOlderState in
/-- Laws 47, 48, 52: **false on the frozen core.** In a well-made state that a
history of taken acts reaches from `lane3`, A erases D's bytes by T, citing
A's and B's voices given under owner state 100, after an owner act has
replaced it by state 612 whose `voiceDiesWithState` is off. The erase is
taken; D is not its sender, and the voices do not name the current state. -/
theorem bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false :
    ¬ Machine.Laws.bytesAndAVaultEntryAreErasedByTheirPersonOrByT := by
  intro h
  obtain ⟨it, hit⟩ := Option.isSome_iff_exists.mp
    (show (find s.started 401).isSome = true by decide +kernel)
  have hk : (find s.started 401).map (·.kind) = some .hold := by decide +kernel
  have hh : (find s.started 401).map (·.holder) = some (.person 4) := by decide +kernel
  rw [hit] at hk hh
  simp only [Option.map_some, Option.some.injEq] at hk hh
  have := h b0 s (er [421, 422]) 401 it (by decide +kernel) (by decide +kernel)
    (by decide) hit (.inl hk)
  rcases this with h1 | ⟨x, o, ho, hw, -⟩
  · rw [hh] at h1
    simp [er, endOf, me] at h1
  · have e : ownerState s.started = some (612, osKeep) := by decide +kernel
    rw [e] at ho
    cases ho
    revert hw
    decide +kernel

end Machine.Proofs.IBeside
