import Machine.Laws.D_Owners
import Machine.Pairs

/-!
# D. Owners, sixth file (`Machine/Laws/D_Owners.lean`; core d7a609cc)

`anActThatTakesTPassesInOneWay`, as mended after neon (said of a reached
state, the exemption narrowed to a lent hand of the piece the act changes),
is false on the frozen core, and is proved false here.

The statement asks every voice an act that takes T cites to stand. The core's
`liveWith` asks that of each id an act stands on, except an id of `outside`:
in a draft lane (the first owner state held by an agent, law 55) `outside` is
`draftStanding`, the ids of the base's makers for that agent, and `tBacked`
asks nothing more of a voice's standing. So a voice that its person has taken
back, and whose id is also a maker id of the base for the agent, still counts
for the agent. This is the history section I met (`I_Beside_Proofs2`), here
reached: the first state is a draft lane with no voice, and the voice is taken
back by an act of the line.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.D6
open Machine Machine.Pairs

namespace Draft

/-- Agent 9 erases D's hold 401 in part 5, standing on owner state 100 and
the voices `v`. -/
def er (v : List Id) : Act := endOf 420 (agent 9) (.part 5) [401] (100 :: v)

/-- D lends full rights on part 5 to agent 9. -/
def g2f : Act := lend 302 (me 4) 301 (.agent 9) full

/-- A gives D rights, D lends them to agent 9, D uploads (hold 401), A and B
give voices 421 and 422 for the erase under owner state 100, and A takes her
voice 421 back. -/
def hist : List Act :=
  [g1, g2f, up, voice 421 1 101 (er []) (some 100), voice 422 2 102 (er []) (some 100),
   endOf 430 (me 1) .fixed [421]]

/-- The first state: the lane of the fixtures, made a draft (its owner state
held by agent 9). No voice in it. -/
def s0 : State :=
  { lane3 with started := lane3.started.map (fun it =>
      if it.kind == .ownerState then { it with holder := .agent 9 } else it) }

/-- A base whose maker id 421 is agent 9's, for person 1. -/
def bs : BaseRecord := [{ pol0 with makers := [(421, .agent 9, 1)] }]

def s : State := (run Table.v3 bs s0 hist).state

end Draft

open Draft in
/-- Laws 17, 52, 53: **false on the frozen core**. In a reached draft lane,
agent 9 erases D's bytes by T, citing A's voice 421, which A has taken back
and whose id is a maker id of the base for agent 9 (so `outside` lets it
stand), and B's 422. The erase takes T and is taken; a cited voice does not
stand. -/
theorem anActThatTakesTPassesInOneWay_false : ¬ Machine.Laws.anActThatTakesTPassesInOneWay := by
  intro h
  have hr : Machine.Laws.reachedLane bs s :=
    ⟨s0, hist, by decide +kernel, by decide +kernel, rfl⟩
  have hj : judge Table.v3 bs s (er [421, 422]) = .taken := by decide +kernel
  have hnl : ∀ it ∈ stood (er [421, 422]) s.started, it.kind ≠ .lent := by decide +kernel
  have ht : takesT s (er [421, 422]) = true := by decide +kernel
  obtain ⟨x, os, -, -, hall, -⟩ := h bs s (er [421, 422]) hr hj
    (fun ⟨it, hit, _, hk, _⟩ => hnl it hit hk) (.inl ht)
  obtain ⟨v, hv, hid⟩ := List.any_eq_true.mp
    (show ((citedVoices (er [421, 422]) s.started).any (fun v => v.id == 421)) = true by
      decide +kernel)
  have h2 := (hall v hv).1
  have hid' : v.id = 421 := by simpa using hid
  rw [hid'] at h2
  revert h2
  decide +kernel

end Machine.Proofs.D6
