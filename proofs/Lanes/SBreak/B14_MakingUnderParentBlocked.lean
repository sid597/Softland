import Lanes.SBreak.Common

/-!
# Break 14: Making a child lane under a parent is blocked for the parent's own owner and when root `lanesByRight = true`

- **Page:** `proposal/LANES-UNDER-LANES.md`, Rule 1 (lines 84-86: "A lane names
  its parents in its making act, and its maker holds a right to make lanes in
  each of them") and Ruling 5 (line 130: "The right to make a lane is held in
  its parent (law 55)").
- **Lean:**
  1. `makerRights` (`Model.lean`, lines 433-445) reads only `.given` and `.lent`
     items on `makerPart`, ignoring `.ownership` of parent `P`, while
     `Table.v5.noSelfGive = true` (`Core.lean`, line 2002) forbids an owner of
     `P` from giving `makerPart` to herself — so a sole owner of `P` is refused
     both when making a child lane directly and when giving herself `makerPart`!
  2. When the root deployment policy has `lanesByRight = true` (narrowing who
     may make *root* lanes), `LLine.policyFor` (`Model.lean`, lines 289-296)
     replaces `pol.makers` with the parent's `e.makers` while keeping
     `pol.lanesByRight = true`, and `Core.mayMake` (`Core.lean`, line 2228)
     demands `(.person p, p) ∈ pol.makers` — so even when owner 2 of parent `P`
     lends a valid `makerPart` right in `P` to his agent `⟨2, 1⟩`, `⟨2, 1⟩` is
     **refused with `.policy`** from making a child lane under `P`!
-/

namespace Lanes.SBreak.B14

open Machine Lanes Lanes.SBreak

def P : LaneId := 1
def L : LaneId := 2

/-! ## 14a. Sole owner of `P` cannot make a child lane from her ownership nor `.give` herself `makerPart` -/

theorem owner_of_parent_refused_making_child_and_self_giving_makerPart :
    let makeP := mkMakeAct P 1 (.person 1) 1
    let ownP : Id := ⟨makeP.1, 0⟩
    let llP := (LLine.empty P).step Table.v5 (mkRecord 1 makeP.2 (.make []))
    let selfGiveMaker :=
      mkGiveRightAct P 2 (.person 1) makerPart (.person 1) ownP [ownP] true true false
    let makeChild := mkMakeAct L 1 (.person 1) 1
    (llP.line.record.map (·.verdict)) = [.taken] ∧
    llP.answer Table.v5 (mkRecord 2 selfGiveMaker.2) = .core (.judged (.refused .backed)) ∧
    (LLine.empty L).answer Table.v5 (mkRecord 3 makeChild.2 (.make [P]) 0 [llP.view]) =
      .core (.judged (.refused .policy)) := by
  decide

/-! ## 14b. Root `lanesByRight = true` blocks an agent holding a valid maker right in parent `P` -/

def rootNarrowedPol : Policy :=
  { ways := [7],
    signedIn := [1, 2],
    lanesByRight := true,
    -- Person 2 holds a right in the root to make top-level lane P:
    makers := [(⟨.picked (.person 1) 0 1, 0⟩, .person 2, 2)] }

def prNarrowed : PolicyReading := { pos := 0, values := rootNarrowedPol }

/-- Person 2 legitimately makes top-level lane `P` under `rootNarrowedPol`, and
lends a `makerPart` right in `P` to his agent `⟨2, 1⟩` (`llP.view.makers` holds
`(mId, .agent ⟨2, 1⟩, 2)`). Yet `⟨2, 1⟩` making child lane `L` under `[P]` is
refused with `.policy`! -/
theorem root_lanesByRight_blocks_agent_with_parent_maker_right :
    let agent2 : Party := .agent ⟨2, 1⟩
    let makeP := mkMakeAct P 1 (.person 2) 2
    let ownP : Id := ⟨makeP.1, 0⟩
    let lendAgent2 :=
      mkLendRightAct P 2 (.person 2) makerPart agent2 ownP [ownP] true true false
    let mId : Id := ⟨lendAgent2.1, 0⟩
    let llP := ((LLine.empty P).step Table.v5 (mkRecord 1 makeP.2 (.make []) 0 [] prNarrowed)).step
                 Table.v5 (mkRecord 2 lendAgent2.2 .none 0 [] prNarrowed)
    let makeChild := mkMakeAct L 1 agent2 2
    let rMakeChild := mkRecord 3 makeChild.2 (.make [P]) 0 [llP.view] prNarrowed
    (llP.line.record.map (·.verdict)) = [.taken, .taken] ∧
    llP.view.makers = [(mId, agent2, 2)] ∧
    (LLine.empty L).answer Table.v5 rMakeChild = .core (.judged (.refused .policy)) := by
  decide

end Lanes.SBreak.B14
