import Lanes.SBreak.Common

/-!
# Break 10: Duplicate parent in `:parents` survives `.leave` (`List.erase`)

- **Page:** `proposal/LANES-UNDER-LANES.md`, Rule 7 (lines 99-100: "The lane's
  owners remove a parent by an act on its own fixed path") and Call e (line 118:
  "Leaving frees a lane from that parent's limits as well as its grants").
- **Lean:** `proofs/Lanes/Model.lean` allows `.make [P, P]` without
  deduplicating `:parents`, while `.leave P` (`applyOp`, line 392) and
  `LLine.withoutParent` (`Statements.lean`, line 172) call `List.erase`, which
  removes only the *first* copy of `P`. After `.leave P` is `.taken`, `P` is
  still in `L.facts.parents`, and closing `P` still refuses acts in `L`!
  (`Statements.lean` also has no theorem for Call e that leaving frees a lane
  from that parent's limits.)
-/

namespace Lanes.SBreak.B10

open Machine Lanes Lanes.SBreak

def P : LaneId := 1
def L : LaneId := 2

def makeP := mkMakeAct P 1 (.person 1) 1
def ownP : Id := ⟨makeP.1, 0⟩
def stateP : Id := ⟨makeP.1, 1⟩
def openP : Id := ⟨makeP.1, 2⟩
def lendMakerP := mkLendRightAct P 2 (.person 1) makerPart (.person 1) ownP [ownP] true true false

def closePAct : Act :=
  let closeAid : ActId := .picked (.person 1) P 4
  let voiceAid : ActId := .picked (.person 1) P 3
  { id := closeAid, sender := { who := .person 1, verifier := 7 },
    place := .fixed, ends := [openP], standsOn := [⟨voiceAid, 0⟩] }

def voiceClosePAct : Act :=
  let aid : ActId := .picked (.person 1) P 3
  { id := aid, sender := { who := .person 1, verifier := 7 },
    place := .fixed,
    starts := [ { id := ⟨aid, 0⟩, kind := .voice, holder := .person 1,
                  payload := .names (contentOf closePAct) (some stateP),
                  src := some ownP, hangs := true } ],
    standsOn := [ownP] }

def makeLDup := mkMakeAct L 1 (.person 1) 1
def ownL : Id := ⟨makeLDup.1, 0⟩
def leaveP := mkHereAct L 2 1 ownL
def writeRowL := mkRowWriteAct L 3 (.person 1) 0 ownL [ownL] (0, 0) 1

def evs : List Ev :=
  let e1 : List Ev :=
    [ .writeCopy P (basePolReading 0),
      .writeCopy L (basePolReading 0),
      .arrive 1 (mkJob P makeP.2 (.make [])),
      .begin 1 0, .readPolicy 1 (basePolReading 0), .land 1, .judge P,
      .arrive 2 (mkJob P lendMakerP.2),
      .begin 2 0, .readPolicy 2 (basePolReading 0), .land 2, .judge P ]
  let vPOpen := ((Sys.run Table.v5 Sys.init e1).lanes P).view
  let e2 : List Ev :=
    [ -- Make L with duplicate parent list [P, P]
      .arrive 3 (mkJob L makeLDup.2 (.make [P, P])),
      .begin 3 0, .visit 3 vPOpen, .readPolicy 3 (basePolReading 0), .land 3, .judge L,
      -- L leaves P (TAKEN, epoch moves to 1)
      .arrive 4 (mkJob L leaveP.2 (.leave P)),
      .begin 4 0, .readPolicy 4 (basePolReading 0), .land 4, .judge L,
      -- Now P closes
      .arrive 5 (mkJob P voiceClosePAct),
      .begin 5 0, .readPolicy 5 (basePolReading 0), .land 5, .judge P,
      .arrive 6 (mkJob P closePAct),
      .begin 6 0, .readPolicy 6 (basePolReading 0), .land 6, .judge P ]
  e1 ++ e2

theorem evs_meets_M1_and_M2 :
    Along M1 Table.v5 Sys.init evs ∧ Along M2 Table.v5 Sys.init evs :=
  ⟨alongM1_of_bool Table.v5 Sys.init evs (by decide),
   alongM2_of_bool Table.v5 Sys.init evs (by decide)⟩

/-- After `.leave P` is `.taken` (`epoch = 1`), `P` is still a parent of `L`,
and `P`'s close still refuses `L`'s writes with `.close`! -/
theorem leaving_parent_does_not_free_lane_when_named_twice :
    let σ := Sys.run Table.v5 Sys.init evs
    let ll := σ.lanes L
    let vPClosed := (σ.lanes P).view
    let rWrite := mkRecord 7 writeRowL.2 .none 1 [vPClosed]
    (ll.line.record.map (·.verdict)) = [.taken, .taken] ∧
    ll.facts.epoch = 1 ∧
    P ∈ ll.facts.parents ∧
    ll.answer Table.v5 rWrite = .core (.judged (.refused .close)) := by
  decide

end Lanes.SBreak.B10
