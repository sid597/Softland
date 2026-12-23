import Lanes.Statements

/-!
# Guard B05: `TreeOp` sits outside `Act`/`contentOf`/`Act.sent`, breaking Rule 1,
Rule 7, Call b, Call e, and Law 54

Five concrete Lean-verified breaks caused by `LRecord.op` being disconnected from
`Act` and unchecked by `treeRefusal`:

1. **An agent can execute `.leave` (violates Call e: "An agent cannot leave" and
   `A-report.md` item 10: "Call e's 'an agent cannot leave' is left to the core's
   owner checks").** Because `contentOf` ignores `r.op`, any agent can send a
   T-voiced `.fixed` act (e.g. owners voiced turning on the silence timer — NOT a
   leave!) with `r.op = .leave P` attached, and `Table.v5` takes it and removes `P`.
2. **A single owner in a 2-of-2 (`T = 2`) lane can `.leave`, `.drop`, `.setCap`,
   or `.setDepot` alone** by piggybacking `r.op` onto a level-0 `.here` ("I am here").
3. **An unmade lane is marked `made = true` by a `.part 0` row write (violates Rule 1
   and bypasses `mayMake`).** `TreeOp.onFixedPath` excludes `.make`, and `treeRefusal`
   never checks that `r.coreAct` starts `.lane`. So an unmade lane takes a `.part 0`
   row write with `op = .make [P]` (using a `[:beneath]` grant from `P`), sets
   `facts.made = true, parents = [P], level = 2`, while bypassing `mayMake`
   (`signedIn = []`, `lanesByRight = true`) and leaving `openOf = .unmade` with no owner!
4. **A parent is added to an already-existing open lane without moving `epoch`
   (violates Call b: "No parent is added to an existing lane in edition 1").**
   A real making act with `op = .none` leaves `facts.made = false`; a later `.here`
   with `op = .make [P]` adds parent `P` while `epoch` remains `0`.
5. **Duplicate parent `[P, P]` survives `.leave P`** (`List.erase` removes only one),
   and **two records with the same `actId` and `act` but different `op` return
   `.again` instead of `.used`** (violating Law 54 / M3).
-/

namespace Lanes.SCheck.B05

open Machine Lanes

private def pol : Policy := { ways := [1], signedIn := [1, 2] }
private def laneL : LaneId := 10
private def parentP : LaneId := 20
private def ag : AgentId := ⟨9, 1⟩

private def own1 : Id := ⟨.picked (.person 1) laneL 0, 0⟩
private def own2 : Id := ⟨.picked (.person 1) laneL 0, 1⟩
private def osId : Id := ⟨.picked (.person 1) laneL 0, 2⟩
private def laneItemId : Id := ⟨.picked (.person 1) laneL 0, 3⟩
private def voiceId : Id := ⟨.picked (.person 1) laneL 1, 0⟩

/-! ### Case 1: Agent executes `.leave P` by piggybacking on an owner's voice for a timer-on act -/

private def baseOs : OwnerState :=
  { seats := [⟨own1, 1, 1⟩], T := 1, timer := none }

private def timerOnOs : OwnerState :=
  { baseOs with timer := some 100 }

private def timerOnActId : ActId := .picked (.agent ag) laneL 2

private def timerOnAct : Act :=
  { id := timerOnActId,
    sender := { who := .agent ag, verifier := 1 },
    place := .fixed,
    starts := [{ id := ⟨timerOnActId, 0⟩, kind := .ownerState, holder := .agent ag,
                 payload := .body (.owners timerOnOs),
                 slot := some (0, 0), replaces := some osId }],
    standsOn := [osId, voiceId] }

/-- Owner 1 voiced *only* turning on the silence timer (note: `contentOf` has no `TreeOp`). -/
private def laneWithVoice : LLine :=
  { id := laneL,
    line := ⟨{ line := .lane laneL,
               started :=
                 [ { id := own1, kind := .ownership, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := osId, kind := .ownerState, holder := .person 1,
                     payload := .body (.owners baseOs), slot := some (0, 0), place := .fixed },
                   { id := laneItemId, kind := .lane, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := voiceId, kind := .voice, holder := .person 1,
                     payload := .names (contentOf (Table.v5.idsOf timerOnAct)) (some osId),
                     src := some own1, hangs := true, place := .fixed } ] }, []⟩,
    facts := { made := true, parents := [parentP], madeOn := [parentP], level := 2, epoch := 0 } }

/-- Agent `ag` (not even owner 1's agent — person 9!) sends the voiced act with `op = .leave parentP`. -/
private def agentLeaveRec : LRecord :=
  { job := 0,
    act := timerOnAct,
    op := .leave parentP,
    stamps := { actId := timerOnActId,
                signedIn := { who := .agent ag, verifier := 1, person := 9, pick := some 1 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [] } }

theorem agent_can_leave_parent :
    agentLeaveRec.coreAct.sender.who = .agent ag ∧
    laneWithVoice.facts.parents = [parentP] ∧
    laneWithVoice.answer Table.v5 agentLeaveRec = .core (.judged .taken) ∧
    (laneWithVoice.step Table.v5 agentLeaveRec).facts.parents = [] := by
  decide

/-! ### Case 2: One owner in a 2-of-2 (`T = 2`) lane leaves via `.here` -/

private def twoOwnerLane : LLine :=
  { id := laneL,
    line := ⟨{ line := .lane laneL,
               started :=
                 [ { id := own1, kind := .ownership, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := own2, kind := .ownership, holder := .person 2,
                     payload := .body .none, place := .fixed },
                   { id := osId, kind := .ownerState, holder := .person 1,
                     payload := .body (.owners { seats := [⟨own1, 1, 1⟩, ⟨own2, 2, 1⟩], T := 2 }),
                     slot := some (0, 0), place := .fixed },
                   { id := laneItemId, kind := .lane, holder := .person 1,
                     payload := .body .none, place := .fixed } ] }, []⟩,
    facts := { made := true, parents := [parentP], madeOn := [parentP], level := 2, epoch := 0 } }

private def singleOwnerHereLeave : LRecord :=
  let aid : ActId := .picked (.person 1) laneL 5
  { job := 5,
    act := { id := aid,
             sender := { who := .person 1, verifier := 1 },
             place := .fixed,
             starts := [{ id := ⟨aid, 0⟩, kind := .here, holder := .person 1,
                          payload := .body .none }],
             standsOn := [own1] },
    op := .leave parentP,
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [] } }

theorem single_owner_leaves_two_of_two_lane_via_here :
    twoOwnerLane.answer Table.v5 singleOwnerHereLeave = .core (.judged .taken) ∧
    (twoOwnerLane.step Table.v5 singleOwnerHereLeave).facts.parents = [] := by
  decide

/-! ### Case 3: Unmade lane marked `made = true` by a `.part 0` row write, bypassing `mayMake` -/

private def strictPol : Policy :=
  { ways := [1], signedIn := [], lanesByRight := true }

private def grantId : Id := ⟨.picked (.person 1) parentP 1, 0⟩
private def makerId : Id := ⟨.picked (.person 1) parentP 2, 0⟩

private def ancP : AncReading :=
  { lane := parentP, pos := 2, made := true, closed := false, dropped := [],
    level := 1, parents := [], cap := none,
    grants := [{ id := grantId, holder := .person 1, see := true, write := true, root := .person 1 }],
    makers := [(makerId, .person 1, 1)] }

private def bogusMakeRowRec : LRecord :=
  let aid : ActId := .picked (.person 1) laneL 9
  { job := 9,
    act := { id := aid,
             sender := { who := .person 1, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .person 1,
                          payload := .body (.row (.value 7)), slot := some (0, 0),
                          src := some grantId }],
             standsOn := [grantId] },
    op := .make [parentP],
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 0, policy := ⟨0, strictPol⟩, ancestors := [ancP] } }

theorem unmade_lane_becomes_made_ownerless_via_part_row :
    let ll0 := LLine.empty laneL
    let ll1 := ll0.step Table.v5 bogusMakeRowRec
    ll0.answer Table.v5 bogusMakeRowRec = .core (.judged .taken) ∧
    ll1.facts.made = true ∧
    ll1.facts.parents = [parentP] ∧
    ll1.facts.level = 2 ∧
    openOf ll1.line.state = .unmade ∧
    ownerState ll1.line.state.started = none := by
  decide

/-! ### Case 4: Adding a parent to an already-existing open lane without moving `epoch` -/

private def realMakeWithNoneOp : LRecord :=
  let aid : ActId := .picked (.person 1) laneL 20
  { job := 20,
    act := { id := aid,
             sender := { who := .person 1, verifier := 1 },
             place := .fixed,
             starts :=
               [ { id := ⟨aid, 0⟩, kind := .ownership, holder := .person 1,
                   payload := .body .none },
                 { id := ⟨aid, 1⟩, kind := .ownerState, holder := .person 1,
                   payload := .body (.owners { seats := [⟨⟨aid, 0⟩, 1, 1⟩], T := 1 }),
                   slot := some (0, 0) },
                 { id := ⟨aid, 2⟩, kind := .lane, holder := .person 1,
                   payload := .body .none } ] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [] } }

private def addParentLaterRec : LRecord :=
  let a0 : ActId := .picked (.person 1) laneL 20
  let aid : ActId := .picked (.person 1) laneL 21
  { job := 21,
    act := { id := aid,
             sender := { who := .person 1, verifier := 1 },
             place := .fixed,
             starts := [{ id := ⟨aid, 0⟩, kind := .here, holder := .person 1,
                          payload := .body .none }],
             standsOn := [⟨a0, 0⟩] },
    op := .make [parentP],
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [ancP] } }

theorem parent_added_to_existing_lane_without_moving_epoch :
    let ll1 := (LLine.empty laneL).step Table.v5 realMakeWithNoneOp
    let ll2 := ll1.step Table.v5 addParentLaterRec
    openOf ll1.line.state = .open ∧
    ll1.facts.parents = [] ∧ ll1.facts.epoch = 0 ∧
    ll1.answer Table.v5 addParentLaterRec = .core (.judged .taken) ∧
    ll2.facts.parents = [parentP] ∧ ll2.facts.epoch = 0 := by
  decide

/-! ### Case 5: Duplicate parents survive `.leave`, and differing `TreeOp` under same `actId` returns `.again` -/

private def dupParentLane : LLine :=
  { twoOwnerLane with
    facts := { twoOwnerLane.facts with parents := [parentP, parentP], madeOn := [parentP, parentP] } }

theorem duplicate_parent_survives_leave :
    dupParentLane.answer Table.v5 singleOwnerHereLeave = .core (.judged .taken) ∧
    parentP ∈ (dupParentLane.step Table.v5 singleOwnerHereLeave).facts.parents := by
  decide

private def singleOwnerHereNone : LRecord :=
  { singleOwnerHereLeave with
    op := .none,
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [ancP] } }

theorem different_treeop_same_actId_returns_again_not_used :
    let ll1 := twoOwnerLane.step Table.v5 singleOwnerHereNone
    singleOwnerHereNone.op ≠ singleOwnerHereLeave.op ∧
    twoOwnerLane.answer Table.v5 singleOwnerHereNone = .core (.judged .taken) ∧
    ll1.answer Table.v5 singleOwnerHereLeave = .core (.again .taken) := by
  decide

end Lanes.SCheck.B05
