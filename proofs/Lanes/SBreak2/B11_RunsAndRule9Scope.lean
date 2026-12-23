import Lanes

/-!
# Break B11: Conflating runs with agents breaks Laws 43 & 47 and grants runs Rule 9's `agentLend`; meanwhile `agentLend` refuses agent-to-agent lends of base maker-rights

`proposal/LANES-UNDER-LANES.md`:
- Line 30: keeps `run` and `agent` as separate id formulas.
- Line 54: `:signed-in` adds the pick "when the sender is an agent or a run".
- Rule 9 (line 96): "A lend between two agents of one person is not a passing on."

`proofs/LAWS.md`:
- Law 43: "For an agent she is the person whose agent it is (law 60), not the
  person at the root of a lend it uses; for a run or a stored reaction, the
  person at the root of its lend."
- Law 47: "The writer of bytes that an agent uploaded is the person whose agent
  it is (law 60); of bytes that a run uploaded, the person at the root of its lend."

1. Because `Model.lean` models runs as `Party.agent ⟨person, pick⟩` (`A-report.md`
   line 284) and `hashAgents` unconditionally inserts `(n, n.person)` into
   `pol.agents`, a run of Person 1 borrowing a lend from Person 2 has its acts
   counted to Person 1 instead of Person 2 (breaking Law 43), must name Person 1
   rather than Person 2 as the `hold` writer on uploaded bytes (breaking Law 47,
   opposite to today's `Core.judge`!), and is allowed to lend onward without
   `give` via `agentLend`.
2. Conversely, `agentLend` (`Rule9.lean` line 55) matches only `.body (.right r)`,
   so a lend between two agents `⟨1, 1⟩` and `⟨1, 2⟩` of Person 1 of a base
   right-to-make-lanes (`.body .none`) is refused with `.backed`.
-/

namespace Lanes.SBreak2.B11

open Machine Lanes

/-! ## 1. Run borrowing Person 2's lend: `Core.judge` vs `LLine.answer` on Law 47 & Law 43 -/

def L : LaneId := 1
def runOfAlice : AgentId := ⟨1, 9⟩

-- In today's core, `runOfAlice` is NOT registered in `pol.agents` (it is a run, not an agent):
def polNoAgents : Policy := { ways := [1], signedIn := [1, 2], agents := [] }
def polRead : PolicyReading := { pos := 1, values := polNoAgents }

def bobSign : SignedIn := { who := .person 2, verifier := 1, person := 2 }
def runSign : SignedIn := { who := .agent runOfAlice, verifier := 1, person := 1, pick := some 9 }

-- Bob (Person 2) owns flat lane L and lends write on part 0 (with `give = false`) to `runOfAlice`:
def makeLId : ActId := .picked (.person 2) L 0
def bobOwnId : Id := ⟨makeLId, 0⟩

def recMakeL : LRecord :=
  { job := 0, op := .make []
    stamps := { actId := makeLId, signedIn := bobSign }
    reading := { epoch := 0, policy := polRead }
    act := {
      id := makeLId, sender := { who := .person 2, verifier := 1 }, place := .fixed
      starts := [
        { id := bobOwnId, kind := .ownership, holder := .person 2, payload := .body .none },
        { id := ⟨makeLId, 1⟩, kind := .ownerState, holder := .person 2, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := bobOwnId, person := 2, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨makeLId, 2⟩, kind := .lane, holder := .person 2, payload := .body .none }
      ]
    } }

def lendRunId : ActId := .picked (.person 2) L 1
def bobLendId : Id := ⟨lendRunId, 0⟩

def recBobLendToRun : LRecord :=
  { job := 1, op := .none
    stamps := { actId := lendRunId, signedIn := bobSign }
    reading := { epoch := 0, policy := polRead }
    act := {
      id := lendRunId, sender := { who := .person 2, verifier := 1 }, place := .part 0
      standsOn := [bobOwnId]
      starts := [{
        id := bobLendId, kind := .lent, holder := .agent runOfAlice,
        hangs := true, src := some bobOwnId,
        payload := .body (.right { covers := .part 0, see := true, write := true, give := false })
      }]
    } }

def llReady : LLine := (LLine.empty L).run Table.v5 [recMakeL, recBobLendToRun]

-- `runOfAlice` uploads bytes beside a row on Bob's lend:
-- Law 47 says the hold's writer is Bob (`.person 2`, root of the lend).
def uploadId : ActId := .picked (.agent runOfAlice) L 2

def uploadRecWithWriter (writer : Party) : LRecord :=
  { job := 2, op := .none
    stamps := { actId := uploadId, signedIn := runSign }
    reading := { epoch := 0, policy := polRead }
    act := {
      id := uploadId, sender := { who := .agent runOfAlice, verifier := 1 }, place := .part 0
      standsOn := [bobLendId]
      starts := [
        { id := ⟨uploadId, 0⟩, kind := .row, holder := .agent runOfAlice,
          slot := some (0, 0), src := some bobLendId,
          payload := .body (.row (.value 7) (some 12345)) },
        { id := ⟨uploadId, 1⟩, kind := .hold, holder := writer,
          src := some ⟨uploadId, 0⟩,
          payload := .body .none }
      ]
    } }

theorem run_conflation_flips_law47_writer_and_law43_root :
    -- In today's core `judge` (where `runOfAlice` is not in `polNoAgents.agents`),
    -- Law 47 attributes the hold to Bob (`.person 2`, root of the lend):
    judge Table.v5 [polNoAgents, polNoAgents] llReady.line.state
      (uploadRecWithWriter (.person 2)).coreAct = .taken ∧
    judge Table.v5 [polNoAgents, polNoAgents] llReady.line.state
      (uploadRecWithWriter (.person 1)).coreAct = .refused .backed ∧
    -- In `Model.lean`, `hashAgents` forces `runOfAlice` into `pol.agents` as Alice's agent,
    -- refusing Bob as writer, taking Alice as writer, and counting the act to Alice!
    llReady.answer Table.v5 (uploadRecWithWriter (.person 2)) =
      .core (.judged (.refused .backed)) ∧
    llReady.answer Table.v5 (uploadRecWithWriter (.person 1)) =
      .core (.judged .taken) ∧
    (((llReady.step Table.v5 (uploadRecWithWriter (.person 1))).line.record.getLast?).map (·.root)) =
      some (.person 1) := by
  decide

/-! ## 2. Rule 9's `agentLend` refuses lending a base maker-right between two agents of one person -/

def ag1 : AgentId := ⟨1, 1⟩
def ag2 : AgentId := ⟨1, 2⟩

def makerRootId : Id := ⟨.picked (.person 1) 0 1, 0⟩
def makerLentId : Id := ⟨.picked (.person 1) 0 2, 0⟩

def baseState : State :=
  { line := .base
    started := [
      { id := makerRootId, kind := .maker, holder := .person 1,
        payload := .body .none, place := .person 1 },
      { id := makerLentId, kind := .lent, holder := .agent ag1,
        hangs := true, src := some makerRootId,
        payload := .body .none, place := .person 1 }
    ] }

def polBase : Policy :=
  { ways := [1], signedIn := [1], agents := [(ag1, 1), (ag2, 1)] }

def subLendMakerActId : ActId := .picked (.agent ag1) 0 3

def subLendMakerAct : Act :=
  { id := subLendMakerActId
    sender := { who := .agent ag1, verifier := 1 }
    place := .person 1
    standsOn := [makerLentId]
    starts := [{
      id := ⟨subLendMakerActId, 0⟩, kind := .lent, holder := .agent ag2,
      hangs := true, src := some makerLentId,
      payload := .body .none
    }] }

theorem rule9_refuses_agent_to_agent_lend_of_base_maker_right :
    sameAgents subLendMakerAct (subLendMakerAct.starts[0]'(by decide)) = true ∧
    rootHolder baseState.started (baseState.started.length + 1) makerLentId =
      some (.person 1) ∧
    judge9 Table.v5 [polBase] baseState subLendMakerAct = .refused .backed := by
  decide

end Lanes.SBreak2.B11
