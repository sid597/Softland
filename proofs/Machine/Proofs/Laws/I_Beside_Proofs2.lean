import Machine.Laws.I_Beside
import Machine.Pairs

/-!
# I. Beside the lines, second file (`Machine/Laws/I_Beside.lean`; laws 47, 48, 52)

`bytesAndAVaultEntryAreErasedByTheirPersonOrByT`, restated with D's condition on
the owner state a voice names, is still false on the frozen core (d7a609cc) and
is proved false here.

The statement asks every voice an erase cites to stand (`stands`). The core's
`liveWith` asks that of each id an act stands on, except an id of `outside`:
in a draft lane (the first owner state held by an agent, law 55) `outside` is
`draftStanding`, the ids of the base's makers for that agent, and `tBacked`
asks nothing of a voice's standing. So a voice whose id is also a maker id of
the base, and that is ended, still counts for an agent in a draft lane. D's
`anActThatTakesTPassesInOneWay` asks `stands` of the voices it cites too and so
meets the same history (not checked here).

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.IBeside
open Machine Machine.Pairs

namespace EndedVoiceInADraft

/-- D lends full rights on part 5 to agent 9. -/
def g2f : Act := lend 302 (me 4) 301 (.agent 9) full

/-- Agent 9 erases D's hold 401 in part 5 by T, standing on owner state 100
and the voices `v`. -/
def er (v : List Id) : Act := endOf 420 (agent 9) (.part 5) [401] (100 :: v)

/-- A gives D rights, D lends them to agent 9, D uploads bytes (hold 401), and
A and B give voices 421, 422 to erase them under owner state 100. -/
def hist : List Act :=
  [g1, g2f, up, voice 421 1 101 (er []) (some 100), voice 422 2 102 (er []) (some 100)]

/-- The state of `hist`, made a draft lane (the first owner state held by agent
9), with A's voice 421 ended. Well-made. -/
def s0 : State := stateOf hist
def s : State :=
  { s0 with
    started := s0.started.map (fun it =>
      if it.kind == .ownerState then { it with holder := .agent 9 } else it),
    ended := 421 :: s0.ended }

/-- A base whose maker id 421 is agent 9's, for person 1, who holds a seat. -/
def bs : BaseRecord := [{ pol0 with makers := [(421, .agent 9, 1)] }]

#guard s.wellMade == true
#guard judge .v3 bs s (er [421, 422]) == .taken
#guard stands s.started s.ended 421 == false

end EndedVoiceInADraft

open EndedVoiceInADraft in
/-- Laws 47, 48, 52: **false on the frozen core**, also with D's condition. In a
well-made draft lane, agent 9 erases D's bytes by T, citing A's voice, which is
ended and whose id is a maker id of the base (so `outside` lets it stand), and
B's. The erase is taken; D is not its sender, and a cited voice does not stand. -/
theorem bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false :
    ¬ Machine.Laws.bytesAndAVaultEntryAreErasedByTheirPersonOrByT := by
  intro h
  obtain ⟨it, hit⟩ := Option.isSome_iff_exists.mp
    (show (find s.started 401).isSome = true by decide +kernel)
  have hk : (find s.started 401).map (·.kind) = some .hold := by decide +kernel
  have hh : (find s.started 401).map (·.holder) = some (.person 4) := by decide +kernel
  rw [hit] at hk hh
  simp only [Option.map_some, Option.some.injEq] at hk hh
  have := h bs s (er [421, 422]) 401 it (by decide +kernel) (by decide +kernel)
    (by decide) hit (.inl hk)
  rcases this with h1 | ⟨x, o, -, hall, -⟩
  · rw [hh] at h1
    simp [er, endOf, agent] at h1
  · obtain ⟨v, hv, hid⟩ := List.any_eq_true.mp
      (show ((citedVoices (er [421, 422]) s.started).any (fun v => v.id == 421)) = true by
        decide +kernel)
    have h2 := (hall v hv).1
    have hid' : v.id = 421 := by simpa using hid
    rw [hid'] at h2
    revert h2
    decide +kernel

end Machine.Proofs.IBeside
