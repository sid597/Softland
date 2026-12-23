import Lanes

/-!
# Break B07: One-exact-act `[:beneath]` permission (`Covers.exact`, Law 29) is NOT used up in a child lane and lets the act through repeatedly

`proofs/LAWS.md` Law 29 and `proofs/Machine/Core.lean` (lines 2534–2538):
"a cover of one exact act lets that act through once."

`proofs/Lanes/Model.lean` (lines 496–499) explicitly lifts `Covers.exact beneathPart d`
to `Covers.exact n d` in `onPart` so that one-exact-act permissions work beneath.
However, `LLine.step` (line 728) runs `ll.line.state.take (t.idsOf a) now root`,
which computes `usedBy ll.line.state (t.idsOf a)` on `ll.line.state` (where
injected ancestor items are absent) rather than `ll.judgingState r`.

In a flat lane, a second distinct act under the same one-exact-act permission is
refused with `.live`. In a child lane `L` standing on a parent `P`'s
one-exact-act `[:beneath]` permission, the first act AND the second distinct act
(and arbitrarily many further acts) are ALL `.taken`.
-/

namespace Lanes.SBreak2.B07

open Machine Lanes

def P : LaneId := 1
def L : LaneId := 2

def pol : PolicyReading :=
  { pos := 1, values := { ways := [1], signedIn := [1, 2] } }

def aliceSign : SignedIn := { who := .person 1, verifier := 1, person := 1 }
def bobSign : SignedIn := { who := .person 2, verifier := 1, person := 2 }

-- Exact content digest of Bob writing value 42 to slot (0, 0) of part 0, standing on `exactGrantId`:
def makePId : ActId := .picked (.person 1) P 0
def ownPId : Id := ⟨makePId, 0⟩
def giveExactId : ActId := .picked (.person 1) P 1
def exactGrantId : Id := ⟨giveExactId, 0⟩

def bobRowSampleId : ActId := .picked (.person 2) L 0
def bobRowSampleAct : Act :=
  Table.v5.idsOf {
    id := bobRowSampleId
    sender := { who := .person 2, verifier := 1 }
    place := .part 0
    standsOn := [exactGrantId]
    starts := [{
      id := ⟨bobRowSampleId, 0⟩, kind := .row, holder := .person 2,
      slot := some (0, 0), src := some exactGrantId,
      payload := .body (.row (.value 42) none)
    }]
  }

def exactDigest : Digest := (contentOf bobRowSampleAct).digest

-- 1. Parent P is made by Alice, who gives Bob a one-exact-act `[:beneath]` permission:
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

def recGiveExactBeneath : LRecord :=
  { job := 1, op := .none
    stamps := { actId := giveExactId, signedIn := aliceSign }
    reading := { epoch := 0, policy := pol }
    act := {
      id := giveExactId, sender := { who := .person 1, verifier := 1 }, place := .part beneathPart
      standsOn := [ownPId]
      starts := [{
        id := exactGrantId, kind := .given, holder := .person 2, src := some ownPId,
        payload := .body (.right { covers := .exact beneathPart exactDigest, write := true })
      }]
    } }

def llP : LLine := (LLine.empty P).run Table.v5 [recMakeP, recGiveExactBeneath]

-- 2. Child L is made under P:
def makeLId : ActId := .picked (.person 1) L 0
def ownLId : Id := ⟨makeLId, 0⟩

def recMakeL : LRecord :=
  { job := 2, op := .make [P]
    stamps := { actId := makeLId, signedIn := aliceSign }
    reading := { epoch := 0, policy := pol, ancestors := [llP.viewFor [ownPId]] }
    act := {
      id := makeLId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownPId]
      starts := [
        { id := ownLId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := ⟨makeLId, 1⟩, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownLId, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨makeLId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

def llL0 : LLine := (LLine.empty L).step Table.v5 recMakeL

-- 3. Bob sends TWO distinct acts (id1 ≠ id2) in child lane L using the SAME one-exact-act permission:
def bobAct1Id : ActId := .picked (.person 2) L 1
def bobAct2Id : ActId := .picked (.person 2) L 2

def bobWriteRec (k : Nat) (aid : ActId) : LRecord :=
  { job := k, op := .none
    stamps := { actId := aid, signedIn := bobSign }
    reading := { epoch := 1, policy := pol, ancestors := [llP.viewFor [exactGrantId]] }
    act := {
      id := aid, sender := { who := .person 2, verifier := 1 }, place := .part 0
      standsOn := [exactGrantId]
      starts := [{
        id := ⟨aid, 0⟩, kind := .row, holder := .person 2,
        slot := some (0, 0), src := some exactGrantId,
        payload := .body (.row (.value 42) none)
      }]
    } }

def recBob1 : LRecord := bobWriteRec 3 bobAct1Id
def recBob2 : LRecord := bobWriteRec 4 bobAct2Id

/-- Both distinct acts `recBob1` and `recBob2` are `.taken` in child lane `L`
    under the single one-exact-act `[:beneath]` grant! -/
theorem exact_cover_beneath_taken_twice :
    bobAct1Id ≠ bobAct2Id ∧
    llL0.answer Table.v5 recBob1 = .core (.judged .taken) ∧
    (llL0.step Table.v5 recBob1).answer Table.v5 recBob2 = .core (.judged .taken) := by
  decide

/-! Contrast: in a flat lane, the exact same one-exact-act permission is used up
    on the first act and refuses the second act with `.live`. -/

def flatGiveId : ActId := .picked (.person 1) P 10
def flatExactId : Id := ⟨flatGiveId, 0⟩

def flatSampleAct : Act :=
  Table.v5.idsOf {
    id := .picked (.person 2) P 11
    sender := { who := .person 2, verifier := 1 }
    place := .part 0
    standsOn := [flatExactId]
    starts := [{
      id := ⟨.picked (.person 2) P 11, 0⟩, kind := .row, holder := .person 2,
      slot := some (0, 0), src := some flatExactId,
      payload := .body (.row (.value 42) none)
    }]
  }

def recGiveFlatExact : LRecord :=
  { job := 10, op := .none
    stamps := { actId := flatGiveId, signedIn := aliceSign }
    reading := { epoch := 0, policy := pol }
    act := {
      id := flatGiveId, sender := { who := .person 1, verifier := 1 }, place := .part 0
      standsOn := [ownPId]
      starts := [{
        id := flatExactId, kind := .given, holder := .person 2, src := some ownPId,
        payload := .body (.right { covers := .exact 0 (contentOf flatSampleAct).digest, write := true })
      }]
    } }

def flatBobRec (k : Nat) (aid : ActId) : LRecord :=
  { job := k, op := .none
    stamps := { actId := aid, signedIn := bobSign }
    reading := { epoch := 0, policy := pol }
    act := {
      id := aid, sender := { who := .person 2, verifier := 1 }, place := .part 0
      standsOn := [flatExactId]
      starts := [{
        id := ⟨aid, 0⟩, kind := .row, holder := .person 2,
        slot := some (0, 0), src := some flatExactId,
        payload := .body (.row (.value 42) none)
      }]
    } }

def llFlat : LLine := ((LLine.empty P).step Table.v5 recMakeP).step Table.v5 recGiveFlatExact
def recFlatBob1 : LRecord := flatBobRec 11 (.picked (.person 2) P 11)
def recFlatBob2 : LRecord := flatBobRec 12 (.picked (.person 2) P 12)

theorem exact_cover_in_flat_lane_refuses_second_use :
    llFlat.answer Table.v5 recFlatBob1 = .core (.judged .taken) ∧
    (llFlat.step Table.v5 recFlatBob1).answer Table.v5 recFlatBob2 =
      .core (.judged (.refused .live)) := by
  decide

end Lanes.SBreak2.B07
