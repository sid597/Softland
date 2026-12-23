import Lanes

/-!
# Break B08: A closed ancestor lets acts that do NOT "only take away" pass beneath

`proposal/LANES-UNDER-LANES.md`:
- Rule 5 (line 86): "a closed ancestor refuses every act beneath but one that
  only takes away (laws 19, 20, 58)."
- Call d (line 104): "A closed ancestor refuses every act beneath, but one that
  only takes away, until the lane leaves it."

`proofs/LAWS.md` Laws 19 & 20 define acts that "only take away" as ending or
narrowing a permission and erasing bytes/vault/key, listing owner/liveness
actions (`here`, `challenge`, switching the silence timer on, removal by
silence) separately.

Because `LLine.treeRefusal` (Model.lean line 658) and
`thm6_what_only_takes_away_passes_a_closed_ancestor` (Statements.lean line 229)
equate "only takes away" with `levelFor == 0`, acts in child lane `L` that end
nothing and narrow nothing—such as starting an `"I am here"` item, starting a
`challenge` item, or starting a new `OwnerState` switching on the silence timer
(`timerOnShape`)—are `.taken` under a closed parent `P`.
-/

namespace Lanes.SBreak2.B08

open Machine Lanes

def P : LaneId := 1
def L : LaneId := 2

def pol : PolicyReading :=
  { pos := 1, values := { ways := [1], signedIn := [1] } }

def aliceSign : SignedIn := { who := .person 1, verifier := 1, person := 1 }

-- 1. Make parent P and child L under P, then close parent P:
def makePId : ActId := .picked (.person 1) P 0
def ownPId : Id := ⟨makePId, 0⟩
def osPId : Id := ⟨makePId, 1⟩
def laneItemPId : Id := ⟨makePId, 2⟩

def recMakeP : LRecord :=
  { job := 0, op := .make []
    stamps := { actId := makePId, signedIn := aliceSign }
    reading := { epoch := 0, policy := pol }
    act := {
      id := makePId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      starts := [
        { id := ownPId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := osPId, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownPId, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := laneItemPId, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

def llPOpen : LLine := (LLine.empty P).step Table.v5 recMakeP

def makeLId : ActId := .picked (.person 1) L 0
def ownLId : Id := ⟨makeLId, 0⟩
def osLId : Id := ⟨makeLId, 1⟩

def recMakeL : LRecord :=
  { job := 1, op := .make [P]
    stamps := { actId := makeLId, signedIn := aliceSign }
    reading := { epoch := 0, policy := pol, ancestors := [llPOpen.viewFor [ownPId]] }
    act := {
      id := makeLId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownPId]
      starts := [
        { id := ownLId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := osLId, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownLId, person := 1, weight := 1 }],
                                      T := 1, timer := none, signatures := false }) },
        { id := ⟨makeLId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

def llL : LLine := (LLine.empty L).step Table.v5 recMakeL

-- Close parent P:
def closePActId : ActId := .picked (.person 1) P 2
def closePCore : Act :=
  { id := closePActId, sender := { who := .person 1, verifier := 1 }, place := .fixed
    stamp := { base := 1 }, ends := [laneItemPId] }

def voiceClosePId : ActId := .picked (.person 1) P 1
def recVoiceCloseP : LRecord :=
  { job := 2, op := .none
    stamps := { actId := voiceClosePId, signedIn := aliceSign }
    reading := { epoch := 0, policy := pol }
    act := {
      id := voiceClosePId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownPId]
      starts := [{
        id := ⟨voiceClosePId, 0⟩, kind := .voice, holder := .person 1,
        hangs := true, src := some ownPId,
        payload := .names (contentOf (Table.v5.idsOf closePCore)) (some osPId)
      }]
    } }

def recCloseP : LRecord :=
  { job := 3, op := .none
    stamps := { actId := closePActId, signedIn := aliceSign }
    reading := { epoch := 0, policy := pol }
    act := { closePCore with standsOn := [⟨voiceClosePId, 0⟩] } }

def llPClosed : LLine := llPOpen.run Table.v5 [recVoiceCloseP, recCloseP]

theorem parent_P_is_closed : (llPClosed.viewFor []).closed = true := by
  decide

-- 2. Non-take-away acts in child L under closed parent P:
-- (a) Starting `.here` (ends nothing, narrows nothing):
def hereId : ActId := .picked (.person 1) L 1
def recHereUnderClosedP : LRecord :=
  { job := 4, op := .none
    stamps := { actId := hereId, signedIn := aliceSign }
    reading := { epoch := 1, policy := pol, ancestors := [llPClosed.viewFor []] }
    act := {
      id := hereId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownLId]
      starts := [{ id := ⟨hereId, 0⟩, kind := .here, holder := .person 1, payload := .body .none }]
    } }

-- (b) Starting a new `OwnerState` switching on the silence timer (`timerOnShape`):
def timerOnActId : ActId := .picked (.person 1) L 3
def timerOnCore : Act :=
  { id := timerOnActId, sender := { who := .person 1, verifier := 1 }, place := .fixed
    stamp := { base := 1 }, standsOn := [osLId]
    starts := [{
      id := ⟨timerOnActId, 0⟩, kind := .ownerState, holder := .person 1,
      slot := some (0, 0), replaces := some osLId,
      payload := .body (.owners { seats := [{ id := ownLId, person := 1, weight := 1 }],
                                  T := 1, timer := some 30, signatures := false })
    }] }

def voiceTimerId : ActId := .picked (.person 1) L 2
def recVoiceTimerUnderClosedP : LRecord :=
  { job := 5, op := .none
    stamps := { actId := voiceTimerId, signedIn := aliceSign }
    reading := { epoch := 1, policy := pol, ancestors := [llPClosed.viewFor []] }
    act := {
      id := voiceTimerId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownLId]
      starts := [{
        id := ⟨voiceTimerId, 0⟩, kind := .voice, holder := .person 1,
        hangs := true, src := some ownLId,
        payload := .names (contentOf (Table.v5.idsOf timerOnCore)) (some osLId)
      }]
    } }

def recTimerOnUnderClosedP : LRecord :=
  { job := 6, op := .none
    stamps := { actId := timerOnActId, signedIn := aliceSign }
    reading := { epoch := 1, policy := pol, ancestors := [llPClosed.viewFor []] }
    act := { timerOnCore with standsOn := [osLId, ⟨voiceTimerId, 0⟩] } }

theorem non_take_away_acts_taken_under_closed_parent :
    (llPClosed.viewFor []).closed = true ∧
    recHereUnderClosedP.coreAct.ends = [] ∧
    llL.answer Table.v5 recHereUnderClosedP = .core (.judged .taken) ∧
    recTimerOnUnderClosedP.coreAct.ends = [] ∧
    (llL.step Table.v5 recVoiceTimerUnderClosedP).answer Table.v5 recTimerOnUnderClosedP =
      .core (.judged .taken) := by
  decide

end Lanes.SBreak2.B08
