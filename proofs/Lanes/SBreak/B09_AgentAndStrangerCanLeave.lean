import Lanes.SBreak.Common

/-!
# Break 9: An agent (and an unprivileged stranger or minority owner) can execute `.leave`

- **Page:** `proposal/LANES-UNDER-LANES.md`, Facts `:parents` (line 45: "Later
  an owner act may remove one"), Rule 7 (lines 99-100: "The lane's owners remove
  a parent by an act on its own fixed path"), and Call e (lines 118-119: "**An
  agent cannot leave: a lane it made is owned by its person.**"). Also
  `A-report.md`, item 10 (line 207: "Call e's 'an agent cannot leave' is left to
  the core's owner checks").
- **Lean:** `proofs/Lanes/Model.lean` puts `TreeOp` outside `Act` (so neither
  `contentOf` nor `Act.sent` covers `r.op`!) and `LLine.treeRefusal` (lines
  327-331) accepts `.leave p` on *any* `.fixed` act that `Core.judge` takes.
  This yields three violations on `Table.v5`:
  1. An **agent** `Party.agent ⟨1, 1⟩` executes `.leave P` itself (via a lent
     voice when `voiceLent = true`), directly refuting Call e ("An agent cannot
     leave") and `A-report.md` item 10;
  2. An **agent of a stranger** `Party.agent ⟨99, 1⟩` (with zero rights in `L`)
     submits a voiced owner act while piggybacking an unvoiced `op = .leave P`
     (since `contentOf` ignores `r.op`) and removes `P`;
  3. In a multi-owner lane (`3` owners of weight `1`, `T = 2`), `1` minority
     owner alone unilaterally removes `P` via an `"I am here"` act.
-/

namespace Lanes.SBreak.B09

open Machine Lanes Lanes.SBreak

def P : LaneId := 1
def L : LaneId := 2
def agent1 : Party := .agent ⟨1, 1⟩

def makeP := mkMakeAct P 1 (.person 1) 1
def ownP : Id := ⟨makeP.1, 0⟩
def lendAgentMakerP :=
  mkLendRightAct P 2 (.person 1) makerPart agent1 ownP [ownP] true true false

/-- `agent1` makes `L` under `[P]` (owned by person 1, with `voiceLent = true`
on `L`'s owner state). -/
def makeL := mkMakeAct L 1 agent1 1 (voiceLent := true)
def ownL : Id := ⟨makeL.1, 0⟩
def stateL : Id := ⟨makeL.1, 1⟩
def openL : Id := ⟨makeL.1, 2⟩

/-- Person 1 lends from `ownL` on `.part 0` to `agent1`, enabling `voiceLentBy`. -/
def lendFromOwnL :=
  mkLendRightAct L 2 (.person 1) 0 agent1 ownL [ownL] true false false
def lentFromOwnId : Id := ⟨lendFromOwnL.1, 0⟩

/-- Dummy close content for `agent1`'s voice act on `.fixed`. -/
def dummyCloseForContent : Act :=
  { id := .picked (.person 1) L 999, sender := { who := .person 1, verifier := 7 },
    place := .fixed, ends := [openL] }

/-- **Agent `agent1` itself** sends an act on `.fixed` with `op = .leave P`! -/
def agentLeaveAct : ActId × Act :=
  let aid : ActId := .picked agent1 L 3
  let st : Start :=
    { id := ⟨aid, 0⟩, kind := .voice, holder := .person 1,
      payload := .names (contentOf dummyCloseForContent) (some stateL),
      src := some ownL, hangs := true }
  (aid, { id := aid, sender := { who := agent1, verifier := 7 },
          place := .fixed, starts := [st], standsOn := [lentFromOwnId] })

def evsAgentLeave : List Ev :=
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
      .arrive 4 (mkJob L lendFromOwnL.2),
      .begin 4 0, .visit 4 vP, .readPolicy 4 (basePolReading 0), .land 4, .judge L,
      -- Agent `agent1` executes `.leave P`!
      .arrive 5 (mkJob L agentLeaveAct.2 (.leave P)),
      .begin 5 0, .readPolicy 5 (basePolReading 0), .land 5, .judge L ]
  e1 ++ e2

theorem evsAgentLeave_meets_M1_and_M2 :
    Along M1 Table.v5 Sys.init evsAgentLeave ∧ Along M2 Table.v5 Sys.init evsAgentLeave :=
  ⟨alongM1_of_bool Table.v5 Sys.init evsAgentLeave (by decide),
   alongM2_of_bool Table.v5 Sys.init evsAgentLeave (by decide)⟩

/-- Refutation of Call e ("An agent cannot leave") in `Model.lean`: the act that
removes `P` from `L.facts.parents` has `sender.who = .agent ⟨1, 1⟩` and is
`.taken` under `Table.v5`! -/
theorem agent_leaves_parent_in_model :
    let σBefore := Sys.run Table.v5 Sys.init (evsAgentLeave.take 22)
    let σAfter := Sys.run Table.v5 Sys.init evsAgentLeave
    (σBefore.lanes L).facts.parents = [P] ∧
    agentLeaveAct.2.sender.who = .agent ⟨1, 1⟩ ∧
    ((σAfter.lanes L).line.record.getLast?.map (fun j => (j.act.sender.who, j.verdict))) =
      some (.agent ⟨1, 1⟩, .taken) ∧
    (σAfter.lanes L).facts.parents = [] ∧
    (σAfter.lanes L).facts.epoch = 1 := by
  decide

/-! ## Second witness: minority owner (`1 < T = 2`) and stranger piggybacking `.leave` -/

def L2 : LaneId := 3
def selfMakerP := mkLendRightAct P 3 (.person 1) makerPart (.person 1) ownP [ownP] true true false
def makeL2 := mkMakeAct L2 1 (.person 1) 1
def own1L2 : Id := ⟨makeL2.1, 0⟩
def state1L2 : Id := ⟨makeL2.1, 1⟩

/-- Owner act expanding `L2` to 3 owners (persons 1, 2, 3, each weight 1) with
`T = 2` (and `voiceLent = false`, `signatures = false`). -/
def expandAid : ActId := .picked (.person 1) L2 3
def own2L2 : Id := ⟨expandAid, 0⟩
def own3L2 : Id := ⟨expandAid, 1⟩
def state2L2 : Id := ⟨expandAid, 2⟩

def expandToThreeOwners : Act :=
  let os : OwnerState :=
    { seats := [ { id := own1L2, person := 1, weight := 1 },
                 { id := own2L2, person := 2, weight := 1 },
                 { id := own3L2, person := 3, weight := 1 } ],
      T := 2 }
  let voiceAid : ActId := .picked (.person 1) L2 2
  { id := expandAid,
    sender := { who := .person 1, verifier := 7 },
    place := .fixed,
    starts := [ { id := own2L2, kind := .ownership, holder := .person 2, payload := .body .none },
                { id := own3L2, kind := .ownership, holder := .person 3, payload := .body .none },
                { id := state2L2, kind := .ownerState, holder := .person 1,
                  slot := some (0, 0), replaces := some state1L2,
                  payload := .body (.owners os) } ],
    standsOn := [state1L2, ⟨voiceAid, 0⟩] }

def voiceForExpand : Act :=
  let aid : ActId := .picked (.person 1) L2 2
  { id := aid,
    sender := { who := .person 1, verifier := 7 },
    place := .fixed,
    starts := [ { id := ⟨aid, 0⟩, kind := .voice, holder := .person 1,
                  payload := .names (contentOf expandToThreeOwners) (some state1L2),
                  src := some own1L2, hangs := true } ],
    standsOn := [own1L2] }

/-- Minority owner 2 alone (`weight = 1 < T = 2`) sends `"I am here"` with
`op = .leave P`! -/
def minorityOwnerLeave := mkHereAct L2 4 2 own2L2

theorem minority_owner_below_T_leaves_parent :
    let rMakeP := mkRecord 1 makeP.2 (.make []) 0 []
    let rSelfP := mkRecord 2 selfMakerP.2 .none 0 []
    let llP := ((LLine.empty P).step Table.v5 rMakeP).step Table.v5 rSelfP
    let rMakeL2 := mkRecord 3 makeL2.2 (.make [P]) 0 [llP.view]
    let rVoice := mkRecord 4 voiceForExpand .none 0 [llP.view]
    let rExpand := mkRecord 5 expandToThreeOwners .none 0 [llP.view]
    let ll3 := (((LLine.empty L2).step Table.v5 rMakeL2).step Table.v5 rVoice).step Table.v5 rExpand
    let rMinLeave := mkRecord 6 minorityOwnerLeave.2 (.leave P) 0 []
    (ownerState ll3.line.state.started).map (fun x => (x.2.seats.length, x.2.T)) = some (3, 2) ∧
    ll3.facts.parents = [P] ∧
    ll3.answer Table.v5 rMinLeave = .core (.judged .taken) ∧
    (ll3.step Table.v5 rMinLeave).facts.parents = [] := by
  decide

end Lanes.SBreak.B09
