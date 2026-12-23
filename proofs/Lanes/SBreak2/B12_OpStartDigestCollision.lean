import Lanes

/-!
# Break B12: `opStart` device collides with `Act.starts` in Law 54's `sentAct` digest

`A-report.md` (line 97) claims:
"This is today's `Line.answer`, applied to the act with its tree op written in
(`LRecord.sentAct`). So two records under one id that differ only in their op
are two different things."

Because `LRecord.sentAct` (Model.lean lines 231–234) simply appends `opStart op`
to `r.coreAct.starts`, a core act `rBogus` (`op = .none`,
`starts = [opStart (.leave P)]`, which `judge9` refuses with `.backed`) and a
genuine leave `rRealLeave` (`op = .leave P`, `starts = []`, which `judgeTreeAct`
takes!) produce **identical** `sentAct`s (`rBogus.sentAct = rRealLeave.sentAct`).

Under Law 54, two different acts arriving under the same `actId` must answer
`.used` on the second arrival. Instead, after `rBogus` is refused, `rRealLeave`
is answered `.core (.again (.refused .backed))` as though it were the same act.
-/

namespace Lanes.SBreak2.B12

open Machine Lanes

def P : LaneId := 1
def L : LaneId := 2

def pol : PolicyReading :=
  { pos := 1, values := { ways := [1], signedIn := [1] } }

def aliceSign : SignedIn := { who := .person 1, verifier := 1, person := 1 }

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
def ownLId : Id := ⟨makeLId, 0⟩
def osLId : Id := ⟨makeLId, 1⟩

def recMakeL : LRecord :=
  { job := 1, op := .make [P]
    stamps := { actId := makeLId, signedIn := aliceSign }
    reading := { epoch := 0, policy := pol, ancestors := [llP.viewFor [ownPId]] }
    act := {
      id := makeLId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownPId]
      starts := [
        { id := ownLId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := osLId, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownLId, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨makeLId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

def sharedActId : ActId := .picked (.person 1) L 2
def leaveSample : Act :=
  { id := sharedActId, sender := { who := .person 1, verifier := 1 },
    place := .fixed, stamp := { base := 1 }, starts := [opStart (.leave P)] }

def voiceId : ActId := .picked (.person 1) L 1
def recVoice : LRecord :=
  { job := 2, op := .none
    stamps := { actId := voiceId, signedIn := aliceSign }
    reading := { epoch := 1, policy := pol, ancestors := [llP.viewFor []] }
    act := {
      id := voiceId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownLId]
      starts := [{
        id := ⟨voiceId, 0⟩, kind := .voice, holder := .person 1,
        hangs := true, src := some ownLId,
        payload := .names (contentOf (Table.v5.idsOf leaveSample)) (some osLId)
      }]
    } }

def llVoiced : LLine := ((LLine.empty L).step Table.v5 recMakeL).step Table.v5 recVoice

-- Record 1: ordinary act (`op = .none`) explicitly starting `opStart (.leave P)`
def recBogusCore : LRecord :=
  { job := 3, op := .none
    stamps := { actId := sharedActId, signedIn := aliceSign }
    reading := { epoch := 1, policy := pol, ancestors := [llP.viewFor []] }
    act := {
      id := sharedActId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [⟨voiceId, 0⟩]
      starts := [opStart (.leave P)]
    } }

-- Record 2: genuine tree act (`op = .leave P`, `starts = []`) under the same `actId`
def recRealLeave : LRecord :=
  { job := 4, op := .leave P
    stamps := { actId := sharedActId, signedIn := aliceSign }
    reading := { epoch := 1, policy := pol, ancestors := [] }
    act := {
      id := sharedActId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [⟨voiceId, 0⟩]
      starts := []
    } }

theorem opStart_collides_with_core_starts_in_law54 :
    recBogusCore.op ≠ recRealLeave.op ∧
    recBogusCore.sentAct = recRealLeave.sentAct ∧
    -- Judged fresh, `recBogusCore` is refused while `recRealLeave` is taken:
    llVoiced.answer Table.v5 recBogusCore = .core (.judged (.refused .code)) ∧
    llVoiced.answer Table.v5 recRealLeave = .core (.judged .taken) ∧
    -- After `recBogusCore` lands, `recRealLeave` gets `.again` instead of `.used`!
    (llVoiced.step Table.v5 recBogusCore).answer Table.v5 recRealLeave =
      .core (.again (.refused .code)) := by
  decide

end Lanes.SBreak2.B12
