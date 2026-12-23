import Lanes.SBreak.Common

/-!
# Break 6: Maker's standing survives leaving and being dropped when a `:made-on` lane remains a grandparent

- **Page:** `proposal/LANES-UNDER-LANES.md`, Rule 8 (lines 102-105: "An agent's
  see and write in a lane it made come from the right it made the lane on, read
  on every act at **a parent in `:made-on` that is still its parent**. When none
  is left it has no such standing, and nothing of the root's stands in for it.").
- **Lean:** `proofs/Lanes/Model.lean`, `LLine.policyFor` (lines 289-296) sets
  `makers := (es.filter (fun e => ps.contains e.lane)).flatMap (·.makers)`,
  filtering *all* in-force ancestors `es` (including grandparents!) by
  `ps = ll.madeOnFor r`, without checking that `e.lane` is still a **parent** of
  `ll` (`ll.facts.parents.contains e.lane` and `!e.dropped.contains ll.id`).
- **Case (multiple parents):** Agent `A1` makes `L` under `[G, P]` (where `P`
  is a child of `G`). Later `P` revokes `A1`'s right in `P`, `G` drops `L`, and
  `L`'s owner leaves `G`. Now `L`'s only parent is `P`, and `P` holds no maker
  right for `A1`. Under Rule 8, `A1` has no maker standing left in `L`; yet
  `Model.lean` reads `G` as a grandparent through `P`, sees `G ∈ madeOn`, and
  still takes `A1`'s write in `L`!
-/

namespace Lanes.SBreak.B06

open Machine Lanes Lanes.SBreak

/-- Rule 8's maker-standing filter as `proposal/LANES-UNDER-LANES.md` states it:
only a lane in `:made-on` that is **still `ll`'s parent** (and has not dropped
`ll`) contributes maker standing to `ll`. -/
def pageMakerSources (ll : LLine) (r : LRecord) : List MakerRight :=
  let es := (ll.inForce r).getD []
  let ps := ll.madeOnFor r
  let curParents := ll.parentsFor r
  (es.filter (fun e =>
    ps.contains e.lane && curParents.contains e.lane && !e.dropped.contains ll.id)).flatMap
    (·.makers)

def G : LaneId := 1
def P : LaneId := 2
def L : LaneId := 3

def agent1 : Party := .agent ⟨1, 1⟩

def makeG := mkMakeAct G 1 (.person 1) 1
def ownG : Id := ⟨makeG.1, 0⟩
def selfMakerG := mkLendRightAct G 2 (.person 1) makerPart (.person 1) ownG [ownG] true true false
def agentMakerG := mkLendRightAct G 3 (.person 1) makerPart agent1 ownG [ownG] true true false
def mGId : Id := ⟨agentMakerG.1, 0⟩
def dropLInG := mkHereAct G 4 1 ownG

def makeP := mkMakeAct P 1 (.person 1) 1
def ownP : Id := ⟨makeP.1, 0⟩
def agentMakerP := mkLendRightAct P 2 (.person 1) makerPart agent1 ownP [ownP] true true false
def mPId : Id := ⟨agentMakerP.1, 0⟩
def revokeAgentInP := mkEndAct P 3 (.person 1) (.part makerPart) mPId [ownP]

/-- Agent `A1` makes `L` under TWO parents `[G, P]`. -/
def makeL := mkMakeAct L 1 agent1 1
def ownL : Id := ⟨makeL.1, 0⟩
def leaveGInL := mkHereAct L 2 1 ownL

/-- After `P` revoked `mPId`, `G` dropped `L`, and `L` left `G`, `A1` attempts
to write a row in `L` standing on `mGId`. -/
def agentWriteAfterLeave :=
  mkRowWriteAct L 3 agent1 0 mGId [mGId] (0, 0) 77

def evs : List Ev :=
  let eG : List Ev :=
    [ .writeCopy G (basePolReading 0),
      .writeCopy P (basePolReading 0),
      .writeCopy L (basePolReading 0),
      .arrive 1 (mkJob G makeG.2 (.make [])),
      .begin 1 0, .readPolicy 1 (basePolReading 0), .land 1, .judge G,
      .arrive 2 (mkJob G selfMakerG.2),
      .begin 2 0, .readPolicy 2 (basePolReading 0), .land 2, .judge G,
      .arrive 3 (mkJob G agentMakerG.2),
      .begin 3 0, .readPolicy 3 (basePolReading 0), .land 3, .judge G ]
  let vG0 := ((Sys.run Table.v5 Sys.init eG).lanes G).view
  let eP : List Ev :=
    [ .arrive 4 (mkJob P makeP.2 (.make [G])),
      .begin 4 0, .visit 4 vG0, .readPolicy 4 (basePolReading 0), .land 4, .judge P,
      .arrive 5 (mkJob P agentMakerP.2),
      .begin 5 0, .visit 5 vG0, .readPolicy 5 (basePolReading 0), .land 5, .judge P ]
  let vP0 := ((Sys.run Table.v5 Sys.init (eG ++ eP)).lanes P).view
  let eLMake : List Ev :=
    [ -- Agent A1 makes L on [G, P]
      .arrive 6 (mkJob L makeL.2 (.make [G, P])),
      .begin 6 0, .visit 6 vG0, .visit 6 vP0, .readPolicy 6 (basePolReading 0), .land 6, .judge L,
      -- P revokes A1's maker right mPId
      .arrive 7 (mkJob P revokeAgentInP.2),
      .begin 7 0, .visit 7 vG0, .readPolicy 7 (basePolReading 0), .land 7, .judge P,
      -- G drops L
      .arrive 8 (mkJob G dropLInG.2 (.drop L)),
      .begin 8 0, .readPolicy 8 (basePolReading 0), .land 8, .judge G,
      -- L leaves G (L.facts.parents becomes [P], L.facts.epoch becomes 1)
      .arrive 9 (mkJob L leaveGInL.2 (.leave G)),
      .begin 9 0, .readPolicy 9 (basePolReading 0), .land 9, .judge L ]
  eG ++ eP ++ eLMake

theorem evs_meets_M1_and_M2 :
    Along M1 Table.v5 Sys.init evs ∧ Along M2 Table.v5 Sys.init evs :=
  ⟨alongM1_of_bool Table.v5 Sys.init evs (by decide),
   alongM2_of_bool Table.v5 Sys.init evs (by decide)⟩

/-- Separation between Rule 8 on the page and `Model.lean`: `G` is no longer in
`L`'s `:parents` (and `G` also dropped `L`), `P` is `L`'s only remaining parent
and holds no maker right for `agent1` (`pageMakerSources ll rWrite = []`), yet
`Model.lean` still takes `agent1`'s write in `L` on `mGId`! -/
theorem agent_keeps_maker_standing_via_former_parent_now_grandparent :
    let σ := Sys.run Table.v5 Sys.init evs
    let vP1 := (σ.lanes P).view
    let vG1 := (σ.lanes G).view
    let ll := σ.lanes L
    let rWrite := mkRecord 10 agentWriteAfterLeave.2 .none 1 [vP1, vG1]
    ll.facts.madeOn = [G, P] ∧
    ll.facts.parents = [P] ∧
    L ∈ vG1.dropped ∧
    vP1.makers = [] ∧
    pageMakerSources ll rWrite = [] ∧
    ll.answer Table.v5 rWrite = .core (.judged .taken) := by
  decide

end Lanes.SBreak.B06
