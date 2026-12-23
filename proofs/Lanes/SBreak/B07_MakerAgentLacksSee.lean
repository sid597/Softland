import Lanes.SBreak.Common

/-!
# Break 7: Maker's standing in `Model.lean` gives an agent `write` without `see`

- **Page:** `proposal/LANES-UNDER-LANES.md`, Rule 8 (lines 102-105: "An agent's
  **see and write** in a lane it made come from the right it made the lane on,
  read on every act at a parent in `:made-on` that is still its parent.").
- **Lean:** `proofs/Lanes/Model.lean`, `LLine.policyFor` (lines 289-296) feeds
  the parent's `makers` only into `Policy.makers`, which `Core.lean`
  (`startBacked`, lines 1966-1971: "only where the act names it: write, and no
  see") uses exclusively for `writeOk`, never for `see`. As a consequence, an
  agent in a lane it made under a parent cannot see any part of that lane
  (`maySee = false`, `seenByParty.rows = []`) and is refused with `.live` on any
  replacing write (`replaces = some prevRow`)!
-/

namespace Lanes.SBreak.B07

open Machine Lanes Lanes.SBreak

def P : LaneId := 1
def L : LaneId := 2
def agent1 : Party := .agent ⟨1, 1⟩

def makeP := mkMakeAct P 1 (.person 1) 1
def ownP : Id := ⟨makeP.1, 0⟩

/-- In `P`, owner 1 lends `agent1` a `makerPart` right with `see = true` and
`write = true`. -/
def lendAgentMakerP :=
  mkLendRightAct P 2 (.person 1) makerPart agent1 ownP [ownP] true true false
def mId : Id := ⟨lendAgentMakerP.1, 0⟩

/-- `agent1` makes child lane `L` under `[P]`. -/
def makeL := mkMakeAct L 1 agent1 1

/-- `agent1` writes a first row at cell `(0, 0)` on `.part 0` of `L` standing on
`mId`. -/
def row1Act := mkRowWriteAct L 2 agent1 0 mId [mId] (0, 0) 11 none
def row1Id : Id := ⟨row1Act.1, 0⟩

/-- `agent1` then tries to replace `row1Id` at cell `(0, 0)` (which requires
`see` under law 39), standing on the same `mId`. -/
def row2ReplaceAct := mkRowWriteAct L 3 agent1 0 mId [mId] (0, 0) 22 (some row1Id)

def evs : List Ev :=
  let e1 : List Ev :=
    [ .writeCopy P (basePolReading 0),
      .writeCopy L (basePolReading 0),
      .arrive 1 (mkJob P makeP.2 (.make [])),
      .begin 1 0, .readPolicy 1 (basePolReading 0), .land 1, .judge P,
      .arrive 2 (mkJob P lendAgentMakerP.2),
      .begin 2 0, .readPolicy 2 (basePolReading 0), .land 2, .judge P ]
  let vP := ((Sys.run Table.v5 Sys.init e1).lanes P).view
  let e2 : List Ev :=
    [ .arrive 3 (mkJob L makeL.2 (.make [P])),
      .begin 3 0, .visit 3 vP, .readPolicy 3 (basePolReading 0), .land 3, .judge L,
      .arrive 4 (mkJob L row1Act.2),
      .begin 4 0, .visit 4 vP, .readPolicy 4 (basePolReading 0), .land 4, .judge L ]
  e1 ++ e2

theorem evs_meets_M1_and_M2 :
    Along M1 Table.v5 Sys.init evs ∧ Along M2 Table.v5 Sys.init evs :=
  ⟨alongM1_of_bool Table.v5 Sys.init evs (by decide),
   alongM2_of_bool Table.v5 Sys.init evs (by decide)⟩

/-- `agent1` made `L` on `mId` (`see = true, write = true` in `P`) and wrote
`row1` in `L`, yet `Model.lean` gives `agent1` no `see` on `.part 0` of `L`
(even in `judgingState`), serves `agent1` zero rows of `L`, and refuses
`agent1`'s replacing write on `L` with `.refused .live`. -/
theorem maker_agent_has_no_see_in_lane_it_made :
    let σ := Sys.run Table.v5 Sys.init evs
    let vP := (σ.lanes P).view
    let ll := σ.lanes L
    let rReplace := mkRecord 5 row2ReplaceAct.2 .none 0 [vP]
    (ll.line.record.map (·.verdict)) = [.taken, .taken] ∧
    maySee (ll.judgingState rReplace) agent1 (.part 0) = false ∧
    (ll.line.seenByParty agent1).rows = [] ∧
    ll.answer Table.v5 rReplace = .core (.judged (.refused .live)) := by
  decide

end Lanes.SBreak.B07
