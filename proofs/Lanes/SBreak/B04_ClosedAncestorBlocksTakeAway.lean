import Lanes.SBreak.Common

/-!
# Break 4: A closed ancestor refuses acts that only take away

- **Page:** `proposal/LANES-UNDER-LANES.md`, Rule 5 (lines 93-95: "a closed
  ancestor refuses every act beneath but one that only takes away (laws 19, 20,
  58)") and Call d (lines 116-117: "A closed ancestor refuses every act
  beneath, but one that only takes away, until the lane leaves it").
- **Lean:** `proofs/Lanes/Model.lean`, line 342 (`else if es.any (·.closed)
  then some .close`) and `proofs/Lanes/Statements.lean`, lines 162-166
  (`thm6_a_closed_ancestor_refuses`) unconditionally refuse *every* non-leave
  act when an ancestor in force is closed, including level-0 acts that only end
  or narrow a permission.
-/

namespace Lanes.SBreak.B04

open Machine Lanes Lanes.SBreak

/-- The statement of Rule 5 / Call d as `proposal/LANES-UNDER-LANES.md` has it:
when an ancestor in force is closed, acts above level 0 (that do not only take
away) are refused, whereas an act that only takes away (`starts = []`, level 0,
otherwise live/backed/allowed) is NOT refused with `.close`. -/
def PageClosedAncestorAllowsTakeAway (t : Table) : Prop :=
  ∀ (ll : LLine) (r : LRecord) (es : List AncReading),
    r.reading.epoch = ll.facts.epoch →
    ll.inForce r = some es →
    (∃ e ∈ es, e.closed = true) →
    r.coreAct.starts = [] →
    r.coreAct.ends ≠ [] →
    r.coreAct.level t ll.line.state.started = 0 →
    ll.answer t r ≠ .core (.judged (.refused .close))

def P : LaneId := 1
def L : LaneId := 2

def makeP := mkMakeAct P 1 (.person 1) 1
def ownP : Id := ⟨makeP.1, 0⟩
def stateP : Id := ⟨makeP.1, 1⟩
def openP : Id := ⟨makeP.1, 2⟩

def lendMakerP := mkLendRightAct P 2 (.person 1) makerPart (.person 1) ownP [ownP] true true false

/-- Close act on `P` (1 owner with weight 1, `T = 1`), preceded by owner 1's
voice for closing `P`. -/
def closePAct : ActId × Act :=
  let sender : Party := .person 1
  let closeAid : ActId := .picked sender P 4
  let voiceAid : ActId := .picked sender P 3
  let voiceId : Id := ⟨voiceAid, 0⟩
  (closeAid, { id := closeAid, sender := { who := sender, verifier := 7 },
               place := .fixed, ends := [openP], standsOn := [voiceId] })

def voiceClosePAct : ActId × Act :=
  let sender : Party := .person 1
  let aid : ActId := .picked sender P 3
  let st : Start :=
    { id := ⟨aid, 0⟩, kind := .voice, holder := sender,
      payload := .names (contentOf closePAct.2) (some stateP),
      src := some ownP, hangs := true }
  (aid, { id := aid, sender := { who := sender, verifier := 7 },
          place := .fixed, starts := [st], standsOn := [ownP] })

def makeL := mkMakeAct L 1 (.person 1) 1
def ownL : Id := ⟨makeL.1, 0⟩

/-- In `L`, owner 1 gives Bob (person 2) a permission on `.part 0`. -/
def giveBobL := mkGiveRightAct L 2 (.person 1) 0 (.person 2) ownL [ownL] true true false
def bobPermId : Id := ⟨giveBobL.1, 0⟩

/-- After `P` closes, owner 1 tries to **revoke (end)** Bob's permission in `L`
— a pure take-away act of level 0 (`starts = []`, `ends = [bobPermId]`). -/
def revokeBobL := mkEndAct L 3 (.person 1) (.part 0) bobPermId [ownL]

def setupEvs : List Ev :=
  let e1 : List Ev :=
    [ .writeCopy P (basePolReading 0),
      .writeCopy L (basePolReading 0),
      .arrive 1 (mkJob P makeP.2 (.make [])),
      .begin 1 0, .readPolicy 1 (basePolReading 0), .land 1, .judge P,
      .arrive 2 (mkJob P lendMakerP.2),
      .begin 2 0, .readPolicy 2 (basePolReading 0), .land 2, .judge P ]
  let vPOpen := ((Sys.run Table.v5 Sys.init e1).lanes P).view
  let e2 : List Ev :=
    [ .arrive 3 (mkJob L makeL.2 (.make [P])),
      .begin 3 0, .visit 3 vPOpen, .readPolicy 3 (basePolReading 0), .land 3, .judge L,
      .arrive 4 (mkJob L giveBobL.2),
      .begin 4 0, .visit 4 vPOpen, .readPolicy 4 (basePolReading 0), .land 4, .judge L,
      -- Now close parent P
      .arrive 5 (mkJob P voiceClosePAct.2),
      .begin 5 0, .readPolicy 5 (basePolReading 0), .land 5, .judge P,
      .arrive 6 (mkJob P closePAct.2),
      .begin 6 0, .readPolicy 6 (basePolReading 0), .land 6, .judge P ]
  e1 ++ e2

theorem setup_meets_M1_and_M2 :
    Along M1 Table.v5 Sys.init setupEvs ∧ Along M2 Table.v5 Sys.init setupEvs :=
  ⟨alongM1_of_bool Table.v5 Sys.init setupEvs (by decide),
   alongM2_of_bool Table.v5 Sys.init setupEvs (by decide)⟩

/-- Witness separating the page's Rule 5 / Call d from `Model.lean` and
`thm6_a_closed_ancestor_refuses`: parent `P` is closed, `rRevoke` only takes
away at level 0 (and `Core.judge Table.v5` alone takes it!), yet `Model.lean`
refuses `rRevoke` with `.close`. -/
theorem closed_ancestor_refuses_level0_take_away :
    let σ := Sys.run Table.v5 Sys.init setupEvs
    let vPClosed := (σ.lanes P).view
    let ll := σ.lanes L
    let rRevoke := mkRecord 7 revokeBobL.2 .none 0 [vPClosed]
    vPClosed.closed = true ∧
    rRevoke.coreAct.starts = [] ∧
    rRevoke.coreAct.level Table.v5 ll.line.state.started = 0 ∧
    judge Table.v5 (ll.baseFor rRevoke) (ll.judgingState rRevoke) rRevoke.coreAct = .taken ∧
    ll.answer Table.v5 rRevoke = .core (.judged (.refused .close)) ∧
    ¬ PageClosedAncestorAllowsTakeAway Table.v5 := by
  refine ⟨by decide, rfl, by decide, by decide, by decide, ?_⟩
  intro hPage
  let σ := Sys.run Table.v5 Sys.init setupEvs
  let vPClosed := (σ.lanes P).view
  let ll := σ.lanes L
  let rRevoke := mkRecord 7 revokeBobL.2 .none 0 [vPClosed]
  have hne := hPage ll rRevoke [vPClosed] (by decide) (by decide)
    ⟨vPClosed, by decide, by decide⟩ rfl (by decide) (by decide)
  exact hne (by decide)

end Lanes.SBreak.B04
