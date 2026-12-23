import Lanes

/-!
# Break B09: Tree acts (`judgeTreeAct` & `LLine.step`) violate Laws 53, 21, 49, 59, and allow a non-owner stranger to submit `.leave`

1. **Unconsumed `.leave` voice defeats Law 21 silence challenge (breaks Law 53 & Law 21):**
   `LLine.step` (Model.lean line 728) runs `State.take` on `r.coreAct` (`starts = []`),
   whereas voices for `.leave P` agreed to `r.sentAct` (`starts = [opStart (.leave P)]`).
   `A-report.md` (line 344) claims "No harm follows, since a leave of the same
   parent cannot be taken twice." In fact, because the voice remains live in
   `started` after `.leave P` is taken, its owner can later end that already-used
   voice to register a `.takeBack` on `Place.fixed`, stopping a subsequent Law 21
   silence challenge and blocking removal by silence!
2. **`maxAct` ceiling bypassed (breaks Law 49):**
   `judgeTreeAct` (Model.lean lines 669–684) never calls `refuser`, so a tree act
   with `17 > Table.v5.code.maxAct` (`16`) entries in `standsOn` is `.taken`.
3. **Foreign voice existence leaked on `.drop` (breaks Law 59):**
   `judgeTreeAct` omits `judge`'s foreign-voice check on `.drop`/`.setCap`/`.setDepot`.
   Non-owner Mallory (`.person 3`) naming Alice's live `.voice` gets `.refused .backed`,
   whereas naming a non-existent id gets `.refused .live`, leaking that Alice's
   voice exists.
4. **Non-owner stranger submits `.leave`:**
   Rule 7 says "The lane's owners remove a parent by an act on its own fixed path"
   and `Statements.lean` names `thm7_only_the_owners_leave`, yet stranger
   Person `999` (never an owner) submits `.leave P` citing Alice's voice and is `.taken`.
-/

namespace Lanes.SBreak2.B09

open Machine Lanes

def P : LaneId := 1
def L : LaneId := 2

def pol : PolicyReading :=
  { pos := 1, values := { ways := [1], signedIn := [1, 2, 3, 999] } }

def aliceSign : SignedIn := { who := .person 1, verifier := 1, person := 1 }
def bobSign : SignedIn := { who := .person 2, verifier := 1, person := 2 }
def mallorySign : SignedIn := { who := .person 3, verifier := 1, person := 3 }
def strangerSign : SignedIn := { who := .person 999, verifier := 1, person := 999 }

-- Setup parent P and child L under P:
def makePId : ActId := .picked (.person 1) P 0
def ownPId : Id := ⟨makePId, 0⟩

def recMakeP : LRecord :=
  { job := 0, op := .make []
    stamps := { actId := makePId, signedIn := aliceSign }
    reading := { epoch := 0, policy := pol }
    act := {
      id := makePId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      starts := [
        { id := ownPId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := ⟨makePId, 1⟩, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownPId, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨makePId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

def llP : LLine := (LLine.empty P).step Table.v5 recMakeP

def makeLId : ActId := .picked (.person 1) L 0
def aliceOwnL : Id := ⟨makeLId, 0⟩
def osL1Id : Id := ⟨makeLId, 1⟩

def recMakeL : LRecord :=
  { job := 1, op := .make [P]
    stamps := { actId := makeLId, signedIn := aliceSign }
    reading := { epoch := 0, policy := pol, ancestors := [llP.viewFor [ownPId]] }
    act := {
      id := makeLId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownPId]
      starts := [
        { id := aliceOwnL, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := osL1Id, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := aliceOwnL, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨makeLId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

def llL1 : LLine := (LLine.empty L).step Table.v5 recMakeL

/-! ## 2, 3, 4 on `llL1` (1-owner child lane) -/

-- (2) `maxAct` ceiling (16) bypassed by 17 `standsOn` entries on `.setCap`:
def overMaxCapId : ActId := .picked (.person 1) L 50
def recSetCap17 : LRecord :=
  { job := 50, op := .setCap (some 5)
    stamps := { actId := overMaxCapId, signedIn := aliceSign }
    reading := { epoch := 1, policy := pol, ancestors := [llP.viewFor []] }
    act := {
      id := overMaxCapId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := List.replicate 17 aliceOwnL
    } }

theorem law49_tree_act_bypasses_maxAct :
    Table.v5.code.maxAct < recSetCap17.coreAct.standsOn.length ∧
    llL1.answer Table.v5 recSetCap17 = .core (.judged .taken) := by
  decide

-- Voice by Alice for `.leave P` in `llL1`:
def strangerLeaveActId : ActId := .picked (.person 999) L 52
def leaveSentSample : Act :=
  { id := strangerLeaveActId, sender := { who := .person 999, verifier := 1 },
    place := .fixed, stamp := { base := 1 }, starts := [opStart (.leave P)] }

def aliceVoice1ActId : ActId := .picked (.person 1) L 51
def aliceVoice1Id : Id := ⟨aliceVoice1ActId, 0⟩

def recAliceVoiceLeave1 : LRecord :=
  { job := 51, op := .none
    stamps := { actId := aliceVoice1ActId, signedIn := aliceSign }
    reading := { epoch := 1, policy := pol, ancestors := [llP.viewFor []] }
    act := {
      id := aliceVoice1ActId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [aliceOwnL]
      starts := [{
        id := aliceVoice1Id, kind := .voice, holder := .person 1,
        hangs := true, src := some aliceOwnL,
        payload := .names (contentOf (Table.v5.idsOf leaveSentSample)) (some osL1Id)
      }]
    } }

def llL1Voiced : LLine := llL1.step Table.v5 recAliceVoiceLeave1

-- (3) Law 59 leak: non-owner Mallory sends `.drop 99` naming `aliceVoice1Id` vs missing id:
def malloryDrop1Id : ActId := .picked (.person 3) L 53
def malloryDrop2Id : ActId := .picked (.person 3) L 54
def missingId : Id := ⟨.picked (.person 1) L 9999, 0⟩

def recMalloryProbeVoice : LRecord :=
  { job := 53, op := .drop 99
    stamps := { actId := malloryDrop1Id, signedIn := mallorySign }
    reading := { epoch := 1, policy := pol, ancestors := [llP.viewFor []] }
    act := {
      id := malloryDrop1Id, sender := { who := .person 3, verifier := 1 }, place := .fixed
      standsOn := [aliceVoice1Id]
    } }

def recMalloryProbeMissing : LRecord :=
  { job := 54, op := .drop 99
    stamps := { actId := malloryDrop2Id, signedIn := mallorySign }
    reading := { epoch := 1, policy := pol, ancestors := [llP.viewFor []] }
    act := {
      id := malloryDrop2Id, sender := { who := .person 3, verifier := 1 }, place := .fixed
      standsOn := [missingId]
    } }

theorem law59_tree_act_leaks_foreign_voice_existence :
    llL1Voiced.answer Table.v5 recMalloryProbeVoice = .core (.judged (.refused .backed)) ∧
    llL1Voiced.answer Table.v5 recMalloryProbeMissing = .core (.judged (.refused .live)) := by
  decide

-- (4) Stranger Person 999 (not an owner) submits `.leave P` and it is `.taken`:
def recStrangerLeave : LRecord :=
  { job := 52, op := .leave P
    stamps := { actId := strangerLeaveActId, signedIn := strangerSign }
    reading := { epoch := 1, policy := pol, ancestors := [] }
    act := {
      id := strangerLeaveActId, sender := { who := .person 999, verifier := 1 }, place := .fixed
      standsOn := [aliceVoice1Id]
    } }

theorem non_owner_stranger_can_submit_leave :
    ownsNow recStrangerLeave.coreAct llL1Voiced.line.state.started = false ∧
    llL1Voiced.answer Table.v5 recStrangerLeave = .core (.judged .taken) := by
  decide

/-! ## 1. Unconsumed `.leave` voice stops a later Law 21 silence challenge -/

-- Upgrade `llL1` to 2 owners (Alice & Bob, T = 2, timer = some 10):
def addBobLId : ActId := .picked (.person 1) L 2
def bobOwnL : Id := ⟨addBobLId, 0⟩
def osL2Id : Id := ⟨addBobLId, 1⟩

def osL2Val : OwnerState :=
  { seats := [{ id := aliceOwnL, person := 1, weight := 1 },
              { id := bobOwnL, person := 2, weight := 1 }],
    T := 2, timer := some 10, signatures := false }

def addBobLCore : Act :=
  { id := addBobLId, sender := { who := .person 1, verifier := 1 }, place := .fixed
    stamp := { base := 1 }, standsOn := [osL1Id]
    starts := [
      { id := bobOwnL, kind := .ownership, holder := .person 2, payload := .body .none },
      { id := osL2Id, kind := .ownerState, holder := .person 1, slot := some (0, 0),
        replaces := some osL1Id, payload := .body (.owners osL2Val) }
    ] }

def vAddBobLId : ActId := .picked (.person 1) L 1
def recVAddBobL : LRecord :=
  { job := 2, op := .none
    stamps := { actId := vAddBobLId, signedIn := aliceSign }
    reading := { epoch := 1, policy := pol, ancestors := [llP.viewFor []] }
    act := {
      id := vAddBobLId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [aliceOwnL]
      starts := [{
        id := ⟨vAddBobLId, 0⟩, kind := .voice, holder := .person 1,
        hangs := true, src := some aliceOwnL,
        payload := .names (contentOf (Table.v5.idsOf addBobLCore)) (some osL1Id)
      }]
    } }

def recAddBobL : LRecord :=
  { job := 3, op := .none
    stamps := { actId := addBobLId, signedIn := aliceSign }
    reading := { epoch := 1, policy := pol, ancestors := [llP.viewFor []] }
    act := { addBobLCore with standsOn := [osL1Id, ⟨vAddBobLId, 0⟩] } }

-- Alice and Bob both voice `.leave P`, and `.leave P` is taken at doorTime = 1:
def leave2ActId : ActId := .picked (.person 1) L 5
def leave2SentSample : Act :=
  { id := leave2ActId, sender := { who := .person 1, verifier := 1 },
    place := .fixed, stamp := { base := 1, time := 1 }, starts := [opStart (.leave P)] }

def vAliceLeaveId : ActId := .picked (.person 1) L 3
def aliceLeaveVoice : Id := ⟨vAliceLeaveId, 0⟩

def recVAliceLeave : LRecord :=
  { job := 4, op := .none
    stamps := { actId := vAliceLeaveId, doorTime := 1, signedIn := aliceSign }
    reading := { epoch := 1, policy := pol, ancestors := [llP.viewFor []] }
    act := {
      id := vAliceLeaveId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [aliceOwnL]
      starts := [{
        id := aliceLeaveVoice, kind := .voice, holder := .person 1,
        hangs := true, src := some aliceOwnL,
        payload := .names (contentOf (Table.v5.idsOf leave2SentSample)) (some osL2Id)
      }]
    } }

def vBobLeaveId : ActId := .picked (.person 2) L 3
def bobLeaveVoice : Id := ⟨vBobLeaveId, 0⟩

def recVBobLeave : LRecord :=
  { job := 5, op := .none
    stamps := { actId := vBobLeaveId, doorTime := 1, signedIn := bobSign }
    reading := { epoch := 1, policy := pol, ancestors := [llP.viewFor []] }
    act := {
      id := vBobLeaveId, sender := { who := .person 2, verifier := 1 }, place := .fixed
      standsOn := [bobOwnL]
      starts := [{
        id := bobLeaveVoice, kind := .voice, holder := .person 2,
        hangs := true, src := some bobOwnL,
        payload := .names (contentOf (Table.v5.idsOf leave2SentSample)) (some osL2Id)
      }]
    } }

def recLeave2 : LRecord :=
  { job := 6, op := .leave P
    stamps := { actId := leave2ActId, doorTime := 1, signedIn := aliceSign }
    reading := { epoch := 1, policy := pol, ancestors := [] }
    act := {
      id := leave2ActId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [aliceLeaveVoice, bobLeaveVoice]
    } }

def llAfterLeave : LLine :=
  llL1.run Table.v5 [recVAddBobL, recAddBobL, recVAliceLeave, recVBobLeave, recLeave2]

-- Now L has left P (epoch = 2, parents = []), YET `aliceLeaveVoice` is STILL live!
-- At doorTime = 5, Bob challenges Alice; at doorTime = 8, Alice ends `aliceLeaveVoice`!
def bobChalLId : ActId := .picked (.person 2) L 6
def recBobChalL : LRecord :=
  { job := 7, op := .none
    stamps := { actId := bobChalLId, doorTime := 5, signedIn := bobSign }
    reading := { epoch := 2, policy := pol }
    act := {
      id := bobChalLId, sender := { who := .person 2, verifier := 1 }, place := .fixed
      standsOn := [bobOwnL]
      starts := [{ id := ⟨bobChalLId, 0⟩, kind := .challenge, holder := .person 2,
                   payload := .body (.person 1) }]
    } }

def endUsedVoiceId : ActId := .picked (.person 1) L 7
def recAliceEndAlreadyUsedVoice : LRecord :=
  { job := 8, op := .none
    stamps := { actId := endUsedVoiceId, doorTime := 8, signedIn := aliceSign }
    reading := { epoch := 2, policy := pol }
    act := {
      id := endUsedVoiceId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      ends := [aliceLeaveVoice]
    } }

-- At doorTime = 20, Bob attempts to remove Alice by silence:
def remLActId : ActId := .picked (.person 2) L 9
def remLCore : Act :=
  { id := remLActId, sender := { who := .person 2, verifier := 1 }, place := .fixed
    stamp := { base := 1, time := 20 }, standsOn := [osL2Id], ends := [aliceOwnL]
    starts := [{
      id := ⟨remLActId, 0⟩, kind := .ownerState, holder := .person 2,
      slot := some (0, 0), replaces := some osL2Id,
      payload := .body (.owners { osL2Val with seats := [{ id := bobOwnL, person := 2, weight := 1 }], T := 1 })
    }] }

def vRemLId : ActId := .picked (.person 2) L 8
def recVRemL : LRecord :=
  { job := 9, op := .none
    stamps := { actId := vRemLId, doorTime := 19, signedIn := bobSign }
    reading := { epoch := 2, policy := pol }
    act := {
      id := vRemLId, sender := { who := .person 2, verifier := 1 }, place := .fixed
      standsOn := [bobOwnL]
      starts := [{
        id := ⟨vRemLId, 0⟩, kind := .voice, holder := .person 2,
        hangs := true, src := some bobOwnL,
        payload := .names (contentOf (Table.v5.idsOf remLCore)) (some osL2Id)
      }]
    } }

def recRemLAt20 : LRecord :=
  { job := 10, op := .none
    stamps := { actId := remLActId, doorTime := 20, signedIn := bobSign }
    reading := { epoch := 2, policy := pol }
    act := { remLCore with standsOn := [osL2Id, ⟨vRemLId, 0⟩] } }

theorem law53_unconsumed_leave_voice_defeats_silence_removal :
    -- `.leave P` succeeded and removed `P`:
    llAfterLeave.facts.parents = [] ∧
    -- Yet `aliceLeaveVoice` was NOT used up (still stands!):
    stands llAfterLeave.line.state.started llAfterLeave.line.state.ended aliceLeaveVoice = true ∧
    -- Alice ending that already-used voice at t = 8 is `.taken`:
    (llAfterLeave.step Table.v5 recBobChalL).answer Table.v5 recAliceEndAlreadyUsedVoice =
      .core (.judged .taken) ∧
    -- And stops her silence challenge clock, blocking Bob's removal at t = 20:
    ((llAfterLeave.run Table.v5 [recBobChalL, recAliceEndAlreadyUsedVoice, recVRemL]).answer
      Table.v5 recRemLAt20) = .core (.judged (.refused .backed)) := by
  decide

end Lanes.SBreak2.B09
