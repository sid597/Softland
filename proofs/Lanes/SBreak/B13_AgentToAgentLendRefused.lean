import Lanes.SBreak.Common

/-!
# Break 13: Rule 9's second sentence ("A lend between two agents of one person is not a passing on") fails in `Model.lean` and has no theorem

- **Page:** `proposal/LANES-UNDER-LANES.md`, Rule 9 (lines 108-110: "9. Agents.
  The sender is the hash of the stamp's person and pick. **A lend between two
  agents of one person is not a passing on.**") and Decided (line 18: "Agents
  are checked by hash, **at any depth**, with no record in the base").
- **Lean:** `proofs/Lanes/Model.lean` calls `Core.lean`'s `startBacked`
  (lines 2021-2023), which exempts `s.give` on a lend to `.agent n` **only**
  when `a.sender.who = .person p` (`match a.sender.who with | .person p => ...
  | _ => false`), and `proofs/Lanes/Statements.lean` (`thm9_an_agent_names_one_person`,
  lines 245-253) omits Rule 9's second sentence altogether.
- **Case:** Person 1 lends a write right (`give = false`) on `.part 0` and a
  `makerPart` right (`give = false`) to her agent `⟨1, 1⟩` (both `.taken`). When
  `⟨1, 1⟩` lends either right to sibling/sub-agent `⟨1, 2⟩` of the **same
  person 1**, `Model.lean` refuses both with `.refused .backed`!
-/

namespace Lanes.SBreak.B13

open Machine Lanes Lanes.SBreak

def P : LaneId := 1
def agent1 : Party := .agent ⟨1, 1⟩
def agent2 : Party := .agent ⟨1, 2⟩

def makeP := mkMakeAct P 1 (.person 1) 1
def ownP : Id := ⟨makeP.1, 0⟩

/-- Person 1 lends write (`give = false`) on `.part 0` to her agent `⟨1, 1⟩`. -/
def personLendsPartToAgent1 :=
  mkLendRightAct P 2 (.person 1) 0 agent1 ownP [ownP] true true false
def a1PartRight : Id := ⟨personLendsPartToAgent1.1, 0⟩

/-- Person 1 lends `makerPart` (`give = false`) to her agent `⟨1, 1⟩`. -/
def personLendsMakerToAgent1 :=
  mkLendRightAct P 3 (.person 1) makerPart agent1 ownP [ownP] true true false
def a1MakerRight : Id := ⟨personLendsMakerToAgent1.1, 0⟩

/-- Agent `⟨1, 1⟩` lends write on `.part 0` to agent `⟨1, 2⟩` of the **same
person 1**. -/
def agent1LendsPartToAgent2 :=
  mkLendRightAct P 4 agent1 0 agent2 a1PartRight [a1PartRight] true true false

/-- Agent `⟨1, 1⟩` lends `makerPart` to sub-agent `⟨1, 2⟩` of the **same
person 1** (depth-2 agent task lane making). -/
def agent1LendsMakerToAgent2 :=
  mkLendRightAct P 5 agent1 makerPart agent2 a1MakerRight [a1MakerRight] true true false

def setupEvs : List Ev :=
  [ .writeCopy P (basePolReading 0),
    .arrive 1 (mkJob P makeP.2 (.make [])),
    .begin 1 0, .readPolicy 1 (basePolReading 0), .land 1, .judge P,
    .arrive 2 (mkJob P personLendsPartToAgent1.2),
    .begin 2 0, .readPolicy 2 (basePolReading 0), .land 2, .judge P,
    .arrive 3 (mkJob P personLendsMakerToAgent1.2),
    .begin 3 0, .readPolicy 3 (basePolReading 0), .land 3, .judge P ]

theorem setup_meets_M1_and_M2 :
    Along M1 Table.v5 Sys.init setupEvs ∧ Along M2 Table.v5 Sys.init setupEvs :=
  ⟨alongM1_of_bool Table.v5 Sys.init setupEvs (by decide),
   alongM2_of_bool Table.v5 Sys.init setupEvs (by decide)⟩

/-- Person 1's lends to `⟨1, 1⟩` are `.taken`, yet `⟨1, 1⟩`'s lends to `⟨1, 2⟩`
(both agents of person 1!) are refused with `.refused .backed` on both ordinary
parts and `makerPart`. -/
theorem lend_between_two_agents_of_same_person_is_refused :
    let ll := (Sys.run Table.v5 Sys.init setupEvs).lanes P
    let rPart := mkRecord 4 agent1LendsPartToAgent2.2 .none 0 []
    let rMaker := mkRecord 5 agent1LendsMakerToAgent2.2 .none 0 []
    (ll.line.record.map (·.verdict)) = [.taken, .taken, .taken] ∧
    ll.answer Table.v5 rPart = .core (.judged (.refused .backed)) ∧
    ll.answer Table.v5 rMaker = .core (.judged (.refused .backed)) := by
  decide

end Lanes.SBreak.B13
