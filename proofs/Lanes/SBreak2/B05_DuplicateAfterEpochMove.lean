import Lanes

/-!
# Break B05: Duplicate landing of an already-judged act after an epoch move answers `.sendAgain` instead of its kept verdict

- `proposal/LANES-UNDER-LANES.md` Rule 4 (line 83):
  "When the lane's epoch has moved, the act is not judged and its id is not used,
  so the same act can be sent again."
- `proposal/LANES-UNDER-LANES.md` M3 (line 127):
  "Every appended act lands in the lane log at least once, and an act id is
  answered once."
- `A-assumptions.md` (lines 91–92):
  "an act that lands twice finds its id held and gets its kept verdict (law 54)."

In `proofs/Lanes/Model.lean` (lines 694–696), `LLine.answer` checks
`r.reading.epoch ≠ ll.facts.epoch` *before* checking `ll.line.held r.sentAct.id`
(`answerWith`). When arrival `k` lands at `epoch = 1`, stage 2 judges and takes
it (using up its `actId` in `ll.line.record`). After the lane leaves its parent
(`epoch = 2`), a duplicate landing (`Ev.land k`) of that same arrival `k` is
answered `.sendAgain` instead of `.core (.again .taken)`, directly falsifying
Law 54, M3, and `A-assumptions.md`.
-/

namespace Lanes.SBreak2.B05

open Machine Lanes

def P : LaneId := 1
def L : LaneId := 2

def pol : PolicyReading :=
  { pos := 1, values := { ways := [1], signedIn := [1] } }

def aliceSign : SignedIn := { who := .person 1, verifier := 1, person := 1 }

def actMakePId : ActId := .picked (.person 1) P 0
def ownPId : Id := ⟨actMakePId, 0⟩

def jobMakeP : Job :=
  { lane := P, door := .fast, op := .make []
    stamps := { actId := actMakePId, signedIn := aliceSign }
    act := {
      id := actMakePId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      starts := [
        { id := ownPId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := ⟨actMakePId, 1⟩, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownPId, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨actMakePId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

def actMakeLId : ActId := .picked (.person 1) L 0
def ownLId : Id := ⟨actMakeLId, 0⟩
def osLId : Id := ⟨actMakeLId, 1⟩

def jobMakeL : Job :=
  { lane := L, door := .fast, op := .make [P]
    stamps := { actId := actMakeLId, signedIn := aliceSign }
    act := {
      id := actMakeLId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownPId]
      starts := [
        { id := ownLId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := osLId, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownLId, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨actMakeLId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

-- Arrival 2: Alice sends an "I am here" act in L at epoch = 1.
def actHereId : ActId := .picked (.person 1) L 1

def jobHere : Job :=
  { lane := L, door := .fast, op := .none
    stamps := { actId := actHereId, signedIn := aliceSign }
    act := {
      id := actHereId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownLId]
      starts := [
        { id := ⟨actHereId, 0⟩, kind := .here, holder := .person 1, payload := .body .none }
      ]
    } }

-- Arrival 3: Alice voices `.leave P` in L.
def actLeaveId : ActId := .picked (.person 1) L 3

def leaveDummySentAct : Act :=
  { id := actLeaveId
    sender := { who := .person 1, verifier := 1 }
    place := .fixed
    stamp := { base := 1 }
    starts := [opStart (.leave P)] }

def actVoiceId : ActId := .picked (.person 1) L 2
def voiceId : Id := ⟨actVoiceId, 0⟩

def jobVoiceLeave : Job :=
  { lane := L, door := .fast, op := .none
    stamps := { actId := actVoiceId, signedIn := aliceSign }
    act := {
      id := actVoiceId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownLId]
      starts := [
        { id := voiceId, kind := .voice, holder := .person 1,
          hangs := true, src := some ownLId,
          payload := .names (contentOf (Table.v5.idsOf leaveDummySentAct)) (some osLId) }
      ]
    } }

-- Arrival 4: Alice leaves P (`epoch` moves from 1 to 2).
def jobLeave : Job :=
  { lane := L, door := .fast, op := .leave P
    stamps := { actId := actLeaveId, signedIn := aliceSign }
    act := {
      id := actLeaveId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [voiceId]
    } }

def ancP_empty : AncReading :=
  ((Sys.run Table.v5 Sys.init
    [.writeCopy P pol, .arrive 0 jobMakeP, .begin 0 0, .readPolicy 0 pol, .land 0, .judge P]).lanes P).viewFor []

def ancP_own : AncReading :=
  ((Sys.run Table.v5 Sys.init
    [.writeCopy P pol, .arrive 0 jobMakeP, .begin 0 0, .readPolicy 0 pol, .land 0, .judge P]).lanes P).viewFor [ownPId]

def fullTrace : List Ev :=
  [ .writeCopy P pol, .writeCopy L pol,
    .arrive 0 jobMakeP, .begin 0 0, .readPolicy 0 pol, .land 0, .judge P,
    .arrive 1 jobMakeL, .begin 1 0, .visit 1 ancP_own, .readPolicy 1 pol, .land 1, .judge L,
    -- Arrival 2 lands and is judged (.taken!) at epoch 1:
    .arrive 2 jobHere, .begin 2 1, .visit 2 ancP_empty, .readPolicy 2 pol, .land 2, .judge L,
    -- Alice voices and executes `.leave P`, moving L's epoch to 2:
    .arrive 3 jobVoiceLeave, .begin 3 1, .visit 3 ancP_empty, .readPolicy 3 pol, .land 3, .judge L,
    .arrive 4 jobLeave, .begin 4 1, .readPolicy 4 pol, .land 4, .judge L,
    -- Arrival 2 lands a SECOND time (at-least-once delivery under M3):
    .land 2 ]

theorem fullTrace_M1 : Along M1 Table.v5 Sys.init fullTrace := by
  refine ⟨trivial, trivial,
    trivial, ?_, ?_, trivial, trivial,
    trivial, ?_, ?_, ?_, trivial, trivial,
    trivial, ?_, ?_, ?_, trivial, trivial,
    trivial, ?_, ?_, ?_, trivial, trivial,
    trivial, ?_, ?_, trivial, trivial,
    trivial, trivial⟩
  all_goals (intro j hj; injection hj with hj'; subst hj'; rfl)

theorem fullTrace_M2 : Along M2 Table.v5 Sys.init fullTrace := by
  refine ⟨trivial, trivial,
    trivial, rfl, rfl, trivial, trivial,
    trivial, rfl, rfl, rfl, trivial, trivial,
    trivial, rfl, rfl, rfl, trivial, trivial,
    trivial, rfl, rfl, rfl, trivial, trivial,
    trivial, rfl, rfl, trivial, trivial,
    trivial, trivial⟩

def σBeforeDupJudge : Sys := Sys.run Table.v5 Sys.init fullTrace

/-- At the end of `fullTrace` (an M1+M2 execution), `actHereId` is ALREADY held
    as `.taken` in `L`'s record, yet the duplicate record waiting at `log L[done L]`
    is answered `.sendAgain` instead of `.core (.again .taken)`. -/
theorem duplicate_landing_gets_sendAgain_instead_of_kept_verdict :
    (((σBeforeDupJudge.lanes L).line.held actHereId).map (·.verdict)) = some .taken ∧
    ∃ r, (σBeforeDupJudge.log L)[σBeforeDupJudge.done L]? = some r ∧
      r.stamps.actId = actHereId ∧
      (σBeforeDupJudge.lanes L).answer Table.v5 r = .sendAgain := by
  refine ⟨by decide, ?_⟩
  refine ⟨(σBeforeDupJudge.log L)[4]'(by decide), by decide, by decide, by decide⟩

end Lanes.SBreak2.B05
