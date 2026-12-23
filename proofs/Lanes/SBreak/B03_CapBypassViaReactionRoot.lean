import Lanes.SBreak.Common

/-!
# Break 3: Ancestor cap bypassed via `LLine.step`'s `actRoot`

- **Page:** `proposal/LANES-UNDER-LANES.md`, Rule 5 (lines 93-94: "A limit from
  every ancestor applies: the lowest cap"), with law 43 (what a stored reaction
  does counts against the person at the root of its lend).
- **Lean:** `proofs/Lanes/Model.lean`, line 407 computes
  `let root := actRoot a ll.line.state.started (base.at now.base).agents`
  using `ll.line.state.started` (which lacks `grantsFor r`) instead of
  `s'.started` (`(ll.judgingState r).started`). During `Core.judge`, `countFor`
  resolves `rootHolder` in `s'.started` through the ancestor's `[:beneath]`
  grant `g` to `g.holder` (`.person 2`), whereas `LLine.step` cannot find `g`
  in `ll.line.state.started` and stores every item the reaction starts under
  `it.root = .reaction 5`. Subsequent writes by `.reaction 5` see `count = 1`
  forever and exceed the ancestor's cap without bound.
  `thm6_cap_is_never_above_an_ancestors` (`Statements.lean`, lines 145-150)
  misses this because it states only an arithmetic inequality on `limitInForce`,
  not that taken writes in the lane obey the ancestor's cap.
-/

namespace Lanes.SBreak.B03

open Machine Lanes Lanes.SBreak

def P : LaneId := 1
def L : LaneId := 2

def makeP := mkMakeAct P 1 (.person 1) 1
def ownP : Id := ⟨makeP.1, 0⟩

/-- Parent `P` sets its cap beneath to `2`. -/
def setCapP := mkHereAct P 2 1 ownP
def lendMakerP := mkLendRightAct P 3 (.person 1) makerPart (.person 1) ownP [ownP] true true false
def giveBeneathBob := mkGiveRightAct P 4 (.person 1) beneathPart (.person 2) ownP [ownP] true true true
def bobGrantId : Id := ⟨giveBeneathBob.1, 0⟩

def makeL := mkMakeAct L 1 (.person 1) 1

/-- In `L`, Bob lends write on `.part 0` to stored reaction `.reaction 5`
(counted item #1 on `.part 0` from Bob's chain). -/
def bobLendsReaction :=
  mkLendRightAct L 2 (.person 2) 0 (.reaction 5) bobGrantId [bobGrantId] true true false
def reactLendId : Id := ⟨bobLendsReaction.1, 0⟩

def mkReactionRow (causeId : ActId) (depth : Nat) (cellCol : Nat) : ActId × Act :=
  let who : Party := .reaction 5
  let aid : ActId := .caused who causeId
  let st : Start :=
    { id := ⟨aid, 0⟩, kind := .row, holder := who,
      payload := .body (.row (.value (100 + cellCol)) none),
      slot := some (0, cellCol), src := some reactLendId, hangs := false }
  (aid, { id := aid,
          sender := { who := who, verifier := 0 },
          place := .part 0,
          starts := [st],
          standsOn := [reactLendId],
          cause := some { act := causeId, place := some (.part 0), depth := depth } })

def rRow1 := mkReactionRow bobLendsReaction.1 1 1
def rRow2 := mkReactionRow rRow1.1 2 2

def evsP : List Ev :=
  [ .writeCopy P (basePolReading 0),
    .writeCopy L (basePolReading 0),
    .arrive 1 (mkJob P makeP.2 (.make [])),
    .begin 1 0, .readPolicy 1 (basePolReading 0), .land 1, .judge P,
    .arrive 2 (mkJob P setCapP.2 (.setCap (some 2))),
    .begin 2 0, .readPolicy 2 (basePolReading 0), .land 2, .judge P,
    .arrive 3 (mkJob P lendMakerP.2),
    .begin 3 0, .readPolicy 3 (basePolReading 0), .land 3, .judge P,
    .arrive 4 (mkJob P giveBeneathBob.2),
    .begin 4 0, .readPolicy 4 (basePolReading 0), .land 4, .judge P ]

def vPCapped : AncReading :=
  { lane := P,
    pos := 4,
    made := true,
    closed := false,
    dropped := [],
    level := 1,
    parents := [],
    cap := some 2,
    grants := [{ id := bobGrantId, holder := .person 2, see := true, write := true, give := true,
                 root := .person 1 }],
    makers := [(⟨lendMakerP.1, 0⟩, .person 1, 1)] }

def evsL : List Ev :=
  [ .arrive 5 (mkJob L makeL.2 (.make [P])),
    .begin 5 0, .visit 5 vPCapped, .readPolicy 5 (basePolReading 0), .land 5, .judge L,
    .arrive 6 (mkJob L bobLendsReaction.2),
    .begin 6 0, .visit 6 vPCapped, .readPolicy 6 (basePolReading 0), .land 6, .judge L,
    .arrive 7 (mkJob L rRow1.2),
    .begin 7 0, .visit 7 vPCapped, .readPolicy 7 (basePolReading 0), .land 7, .judge L,
    .arrive 8 (mkJob L rRow2.2),
    .begin 8 0, .visit 8 vPCapped, .readPolicy 8 (basePolReading 0), .land 8, .judge L ]

def evs : List Ev := evsP ++ evsL

theorem along_append (Pred : Sys → Ev → Prop) (t : Table) :
    ∀ (σ : Sys) (xs ys : List Ev),
      Along Pred t σ xs → Along Pred t (Sys.run t σ xs) ys → Along Pred t σ (xs ++ ys)
  | _, [], _, _, hy => hy
  | σ, x :: xs, ys, ⟨hx, hxs⟩, hy =>
    ⟨hx, along_append Pred t (σ.exec t x) xs ys hxs hy⟩

theorem trace_meets_M1_and_M2 :
    Along M1 Table.v5 Sys.init evs ∧ Along M2 Table.v5 Sys.init evs := by
  constructor
  · exact along_append M1 Table.v5 Sys.init evsP evsL
      (alongM1_of_bool Table.v5 Sys.init evsP (by decide))
      (alongM1_of_bool Table.v5 (Sys.run Table.v5 Sys.init evsP) evsL (by decide))
  · exact along_append M2 Table.v5 Sys.init evsP evsL
      (alongM2_of_bool Table.v5 Sys.init evsP (by decide))
      (alongM2_of_bool Table.v5 (Sys.run Table.v5 Sys.init evsP) evsL (by decide))

/-- Parent `P` has `cap = some 2`, every act in `L` was judged under `P`'s
reading with `cap = some 2`, yet `.part 0` of `L` takes **3** live counted
items all backed by Bob's single `[:beneath]` grant `bobGrantId` (exceeding
`P`'s cap of `2`), because `LLine.step` mis-records the reaction's rows with
`root = .reaction 5`. -/
theorem reaction_exceeds_ancestor_cap :
    let σ := Sys.run Table.v5 Sys.init evs
    let sL := (σ.lanes L).line.state
    (σ.lanes P).facts.cap = some 2 ∧
    ((σ.lanes L).line.record.map (·.verdict)) =
      [.taken, .taken, .taken, .taken] ∧
    (sL.started.filter (fun it => it.place == .part 0 && it.kind.counted)).length = 3 := by
  decide

end Lanes.SBreak.B03
