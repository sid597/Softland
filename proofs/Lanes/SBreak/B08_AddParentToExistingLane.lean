import Lanes.SBreak.Common

/-!
# Break 8: Decoupled `TreeOp.make` adds a parent to an existing open lane without moving `epoch`

- **Page:** `proposal/LANES-UNDER-LANES.md`, Facts `:parents`, `:level`,
  `:parents-epoch` (lines 45-48), Rule 1 (lines 84-86: "A lane names its parents
  in its making act"), and Call b (lines 114-115: "No parent is added to an
  existing lane in edition 1").
- **Lean:** `proofs/Lanes/Flat.lean`, line 36 (`Flat`) explicitly allows
  `r.op = .none` on a making act, and `proofs/Lanes/Model.lean` (`TreeOp`,
  `treeRefusal`, `applyOp`, lines 322-354, 387-395) neither sets `facts.made =
  true` / `facts.level = 1` when `Core.makes` runs with `op = .none`, nor
  restricts `op = .make ps` to a making act on `.fixed` of an unmade lane.
  Consequently:
  1. A flat lane made with `op = .none` is `.open` in `Core` yet keeps
     `facts.made = false` and `facts.level = 0` (violating `:level = 1` with no
     parents, and showing `hmade : ll.facts.made = true` in
     `thm2_level_is_kept` and `thm8_the_epoch_counts_every_change` — omitted
     from `A-assumptions.md` — fails on an open lane!);
  2. Later, even a **non-owner** writer on `.part 0` of that already-open lane
     can attach `op = .make [P]` to an ordinary row write, adding parent `P`,
     changing `level` from `0` to `2`, and changing `parents` from `[]` to `[P]`
     **while keeping `facts.epoch = 0`**!
-/

namespace Lanes.SBreak.B08

open Machine Lanes Lanes.SBreak

def P : LaneId := 1
def L : LaneId := 2

/-- Person 2 makes parent lane `P` and holds a maker right in `P`. -/
def makeP := mkMakeAct P 1 (.person 2) 2
def ownP : Id := ⟨makeP.1, 0⟩
def bobMakerP := mkLendRightAct P 2 (.person 2) makerPart (.person 2) ownP [ownP] true true false

/-- Person 1 makes flat lane `L` with `op = .none` (accepted by `Flat`), then
gives non-owner Bob (person 2) a write permission on `.part 0` of `L`. -/
def makeLFlat := mkMakeAct L 1 (.person 1) 1
def ownL : Id := ⟨makeLFlat.1, 0⟩
def giveBobWriteL := mkGiveRightAct L 2 (.person 1) 0 (.person 2) ownL [ownL] true true false
def bobWriteId : Id := ⟨giveBobWriteL.1, 0⟩

/-- Later, non-owner Bob sends an ordinary row write on `.part 0` of the
already-open lane `L` with `op = .make [P]`! -/
def bobRowAttachingParent :=
  mkRowWriteAct L 3 (.person 2) 0 bobWriteId [bobWriteId] (0, 0) 55

def evs : List Ev :=
  let e1 : List Ev :=
    [ .writeCopy P (basePolReading 0),
      .writeCopy L (basePolReading 0),
      .arrive 1 (mkJob P makeP.2 (.make [])),
      .begin 1 0, .readPolicy 1 (basePolReading 0), .land 1, .judge P,
      .arrive 2 (mkJob P bobMakerP.2),
      .begin 2 0, .readPolicy 2 (basePolReading 0), .land 2, .judge P,
      -- Make L with op = .none, and give Bob write on .part 0 of L
      .arrive 3 (mkJob L makeLFlat.2 .none),
      .begin 3 0, .readPolicy 3 (basePolReading 0), .land 3, .judge L,
      .arrive 4 (mkJob L giveBobWriteL.2 .none),
      .begin 4 0, .readPolicy 4 (basePolReading 0), .land 4, .judge L ]
  let vP := ((Sys.run Table.v5 Sys.init e1).lanes P).view
  let e2 : List Ev :=
    [ .arrive 5 (mkJob L bobRowAttachingParent.2 (.make [P])),
      .begin 5 0, .visit 5 vP, .readPolicy 5 (basePolReading 0), .land 5, .judge L ]
  e1 ++ e2

theorem evs_meets_M1_and_M2 :
    Along M1 Table.v5 Sys.init evs ∧ Along M2 Table.v5 Sys.init evs :=
  ⟨alongM1_of_bool Table.v5 Sys.init evs (by decide),
   alongM2_of_bool Table.v5 Sys.init evs (by decide)⟩

/-- Before job 5, `L` is already `.open` (`parents = []`, `level = 0`,
`epoch = 0`). Job 5 (a non-owner row write on `.part 0`) is `.taken` and
retroactively attaches parent `P` to `L`, mutating `level` from `0` to `2` and
`parents` from `[]` to `[P]` while `epoch` stays `0`! -/
theorem parent_added_to_open_lane_without_moving_epoch :
    let rMakeFlat := mkRecord 3 makeLFlat.2 .none 0 []
    let σBefore := Sys.run Table.v5 Sys.init (evs.take 24)
    let σAfter := Sys.run Table.v5 Sys.init evs
    Flat (LLine.empty L) rMakeFlat ∧
    openOf (σBefore.lanes L).line.state = .open ∧
    (σBefore.lanes L).facts.parents = [] ∧
    (σBefore.lanes L).facts.level = 0 ∧
    (σBefore.lanes L).facts.epoch = 0 ∧
    ((σAfter.lanes L).line.record.map (·.verdict)) = [.taken, .taken, .taken] ∧
    (σAfter.lanes L).facts.parents = [P] ∧
    (σAfter.lanes L).facts.level = 2 ∧
    (σAfter.lanes L).facts.epoch = 0 := by
  refine ⟨⟨rfl, rfl, Or.inl rfl, rfl⟩, ?_⟩
  decide

end Lanes.SBreak.B08
