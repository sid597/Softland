import Lanes.SBreak.Common

/-!
# Break 1: `Grant.toItem` launders an ancestor's `.lent` right into `.given`

- **Page:** `proposal/LANES-UNDER-LANES.md`, Rule 5 (lines 93-96: "Along any
  path rights only narrow", with laws 25 and 26: a borrower only lends, and
  what is lent falls when its lender ends) and Rule 6 (lines 97-98: "A cut. It
  holds for every act whose reading of that parent was taken after the cut was
  kept there").
- **Lean:** `proofs/Lanes/Model.lean`, `beneathGrants` (lines 424-430) drops
  whether the ancestor item is `.lent`/`hangs`, and `Grant.toItem` (lines
  262-265) unconditionally injects `kind := .given` (`hangs := false`).
  `LLine.acceptedOn` (lines 592-595) also conjoins
  `stands (ll.judgingState r).started ... x = true`, so `thm4_cut_holds` and
  `thm4_no_act_arriving_after_a_cut` (`proofs/Lanes/Statements.lean`, lines
  78-115) evaluate to `True` even when an act arriving and reading *after* the
  cut is `.taken` on a permission whose `standingOf` chain includes `x`.
-/

namespace Lanes.SBreak.B01

open Machine Lanes Lanes.SBreak

def P : LaneId := 1
def L : LaneId := 2

def makeP := mkMakeAct P 1 (.person 1) 1
def ownP : Id := ⟨makeP.1, 0⟩

def lendMakerP := mkLendRightAct P 2 (.person 1) makerPart (.person 1) ownP [ownP] true true false

/-- In parent `P`, owner 1 **lends** (`Kind.lent`, `hangs = true`) a
`[:beneath]` right `x` to Bob (person 2), with `give = true`. -/
def lendBeneathP := mkLendRightAct P 3 (.person 1) beneathPart (.person 2) ownP [ownP] true true true
def cutId : Id := ⟨lendBeneathP.1, 0⟩

def makeL := mkMakeAct L 1 (.person 1) 1

/-- In child `L`, Bob (person 2) uses his borrowed `[:beneath]` right `cutId`
to **give** (`Kind.given`, `hangs = false`) a permanent right `y` to Carol
(person 3). -/
def bobGivesCarolL :=
  mkGiveRightAct L 2 (.person 2) 0 (.person 3) cutId [cutId] true true false
def carolRightId : Id := ⟨bobGivesCarolL.1, 0⟩

/-- In parent `P`, owner 1 **ends (cuts)** her lend `cutId` to Bob. -/
def cutInP := mkEndAct P 4 (.person 1) (.part beneathPart) cutId [ownP]

/-- After the cut is kept at `P`, Carol arrives at `L` and writes a row on
`.part 0` standing on `carolRightId` (whose `src` is `cutId`). -/
def carolWritesAfterCut :=
  mkRowWriteAct L 3 (.person 3) 0 carolRightId [carolRightId] (0, 0) 99

def pre : List Ev :=
  let s0 := Sys.init
  let e0 : List Ev :=
    [ .writeCopy P (basePolReading 0),
      .writeCopy L (basePolReading 0),
      -- job 1: make P
      .arrive 1 (mkJob P makeP.2 (.make [])),
      .begin 1 0, .readPolicy 1 (basePolReading 0), .land 1, .judge P,
      -- job 2: owner 1 lends makerPart to herself in P
      .arrive 2 (mkJob P lendMakerP.2),
      .begin 2 0, .readPolicy 2 (basePolReading 0), .land 2, .judge P,
      -- job 3: owner 1 lends beneathPart `cutId` to Bob in P
      .arrive 3 (mkJob P lendBeneathP.2),
      .begin 3 0, .readPolicy 3 (basePolReading 0), .land 3, .judge P ]
  let s1 := Sys.run Table.v5 s0 e0
  let viewP1 := (s1.lanes P).view
  let e1 : List Ev :=
    [ -- job 4: make L under [P]
      .arrive 4 (mkJob L makeL.2 (.make [P])),
      .begin 4 0, .visit 4 viewP1, .readPolicy 4 (basePolReading 0), .land 4, .judge L,
      -- job 5: Bob launders lent `cutId` into a permanent `.given` right for Carol in L
      .arrive 5 (mkJob L bobGivesCarolL.2),
      .begin 5 0, .visit 5 viewP1, .readPolicy 5 (basePolReading 0), .land 5, .judge L,
      -- job 6: owner 1 ends (cuts) `cutId` in P
      .arrive 6 (mkJob P cutInP.2),
      .begin 6 0, .readPolicy 6 (basePolReading 0), .land 6, .judge P ]
  e0 ++ e1

def post : List Ev :=
  let sPre := Sys.run Table.v5 Sys.init pre
  let viewPAfterCut := (sPre.lanes P).view
  [ -- job 7 arrives AFTER the cut at P, reads P AFTER the cut, and is judged
    .arrive 7 (mkJob L carolWritesAfterCut.2),
    .begin 7 0, .visit 7 viewPAfterCut, .readPolicy 7 (basePolReading 0), .land 7, .judge L ]

theorem trace_meets_M1 : Along M1 Table.v5 Sys.init (pre ++ post) :=
  alongM1_of_bool Table.v5 Sys.init (pre ++ post) (by decide)

theorem trace_meets_M2 : Along M2 Table.v5 Sys.init (pre ++ post) :=
  alongM2_of_bool Table.v5 Sys.init (pre ++ post) (by decide)

/-- `cutId` was started in `P` as a **lent** (`hangs = true`) permission and
is ended in `P` by the end of `pre`, before arrival `7` exists. -/
theorem cut_is_lent_and_ended_before_job7 :
    (find ((Sys.run Table.v5 Sys.init pre).lanes P).line.state.started cutId).map
      (fun it => (it.kind, it.hangs)) = some (.lent, true) ∧
    cutId ∈ ((Sys.run Table.v5 Sys.init pre).lanes P).line.state.ended ∧
    (Sys.run Table.v5 Sys.init pre).jobOf 7 = none := by
  decide

def r7Expected : LRecord :=
  let sPre := Sys.run Table.v5 Sys.init pre
  mkRecord 7 carolWritesAfterCut.2 .none 0 [(sPre.lanes P).view]

/-- Arrival `7` arrives after the cut, reads `P` at position `4` (after the cut),
still has `cutId` in its `standingOf` chain, and **is accepted (`.taken`)** —
while `¬ ll.acceptedOn Table.v5 r cutId` is vacuously `True`! -/
theorem post_cut_act_is_taken_on_laundered_lend :
    let σ := Sys.run Table.v5 Sys.init (pre ++ post)
    let logL := σ.log L
    let llBefore := (LLine.empty L).run Table.v5 (logL.take 2)
    logL[2]? = some r7Expected ∧
    r7Expected.job = 7 ∧
    (∀ e ∈ r7Expected.reading.ancestors, e.lane = P → 4 ≤ e.pos) ∧
    cutId ∈ standingOf (llBefore.judgingState r7Expected) r7Expected.coreAct ∧
    llBefore.answer Table.v5 r7Expected = .core (.judged .taken) ∧
    ¬ llBefore.acceptedOn Table.v5 r7Expected cutId := by
  unfold LLine.acceptedOn
  decide

end Lanes.SBreak.B01
