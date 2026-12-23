import Lanes

/-!
# Break B01: `thm2_parents_are_lower` and `thm2_no_loop` are both FALSE

`proofs/Lanes/Statements.lean` (lines 69–82) states `thm2_parents_are_lower`
and `thm2_no_loop` under `Along M1 t Sys.init evs` alone, without `Along M2`,
and `A-assumptions.md` (lines 53, 73) explicitly asserts that `M2` is used only
by `thm4_no_act_arriving_after_a_cut`.

In `proofs/Lanes/Model.lean` (lines 857–861), `M1` guards `.begin`, `.visit`,
and `.readPolicy` with `∀ j, σ.jobOf k = some j → ...`, while `Sys.exec`
(lines 817–827) records `stage1` state even when `σ.jobOf k = none` and does
not clear `stage1` on `.arrive k j`. Before arrival `k` arrives, `M1` holds
vacuously for arbitrary forged readings, letting a lane make itself with
itself as parent (a self-loop `1 ∈ parents(1)`) or with an unmade lane `99` as
parent. Both theorem statements in `Statements.lean` are therefore refutable.
-/

namespace Lanes.SBreak2.B01

open Machine Lanes

def fakeMakerId : Id := ⟨.picked (.person 1) 99 0, 0⟩

def fakeMakerItem : Item :=
  { id := fakeMakerId
    kind := .ownership
    holder := .person 1
    payload := .body .none
    place := .fixed }

def forgedSelfAnc : AncReading :=
  { lane := 1
    pos := 0
    made := true
    closed := false
    dropped := []
    level := 0
    parents := []
    cap := none
    items := [fakeMakerItem] }

def pol1 : PolicyReading :=
  { pos := 1
    values := { ways := [1], signedIn := [1] } }

def makeSelfActId : ActId := .picked (.person 1) 1 0

def makeSelfAct : Act :=
  { id := makeSelfActId
    sender := { who := .person 1, verifier := 1 }
    place := .fixed
    starts := [
      { id := ⟨makeSelfActId, 0⟩, kind := .ownership, holder := .person 1,
        payload := .body .none },
      { id := ⟨makeSelfActId, 1⟩, kind := .ownerState, holder := .person 1,
        slot := some (0, 0),
        payload := .body (.owners {
          seats := [{ id := ⟨makeSelfActId, 0⟩, person := 1, weight := 1 }],
          T := 1, signatures := false }) },
      { id := ⟨makeSelfActId, 2⟩, kind := .lane, holder := .person 1,
        payload := .body .none }
    ]
    standsOn := [fakeMakerId] }

def makeSelfJob : Job :=
  { lane := 1
    door := .fast
    act := makeSelfAct
    op := .make [1]
    stamps := {
      actId := makeSelfActId
      signedIn := { who := .person 1, verifier := 1, person := 1 }
    } }

def loopTrace : List Ev :=
  [ .begin 0 0,
    .visit 0 forgedSelfAnc,
    .readPolicy 0 pol1,
    .arrive 0 makeSelfJob,
    .land 0,
    .judge 1 ]

theorem loopTrace_M1 : Along M1 Table.v5 Sys.init loopTrace := by
  refine ⟨?_, ?_, ?_, trivial, trivial, trivial, trivial⟩
  · intro j hj; cases hj
  · intro j hj; cases hj
  · intro j hj; cases hj

theorem self_in_parents :
    (1 : LaneId) ∈ ((Sys.run Table.v5 Sys.init loopTrace).lanes 1).facts.parents := by
  decide

theorem self_parent_path :
    ParentPath (Sys.run Table.v5 Sys.init loopTrace) 1 1 :=
  ParentPath.one self_in_parents

/-- Refutation of the exact statement of `Lanes.thm2_parents_are_lower`. -/
theorem not_thm2_parents_are_lower :
    ¬ (∀ (t : Table) (evs : List Ev),
        Along M1 t Sys.init evs →
        ∀ L p : LaneId, p ∈ ((Sys.run t Sys.init evs).lanes L).facts.parents →
          ((Sys.run t Sys.init evs).lanes p).facts.made = true ∧
          ((Sys.run t Sys.init evs).lanes p).facts.level <
            ((Sys.run t Sys.init evs).lanes L).facts.level) := by
  intro h
  have ⟨_, hlt⟩ := h Table.v5 loopTrace loopTrace_M1 1 1 self_in_parents
  exact Nat.lt_irrefl _ hlt

/-- Refutation of the exact statement of `Lanes.thm2_no_loop`. -/
theorem not_thm2_no_loop :
    ¬ (∀ (t : Table) (evs : List Ev),
        Along M1 t Sys.init evs →
        ∀ L : LaneId, ¬ ParentPath (Sys.run t Sys.init evs) L L) := by
  intro h
  exact h Table.v5 loopTrace loopTrace_M1 1 self_parent_path

/-! Also with an unmade lane `99` as parent: `made = true` fails too. -/

def forgedUnmadeAnc : AncReading := { forgedSelfAnc with lane := 99 }

def unmadeParentJob : Job := { makeSelfJob with op := .make [99] }

def unmadeParentTrace : List Ev :=
  [ .begin 0 0,
    .visit 0 forgedUnmadeAnc,
    .readPolicy 0 pol1,
    .arrive 0 unmadeParentJob,
    .land 0,
    .judge 1 ]

theorem unmadeParentTrace_M1 : Along M1 Table.v5 Sys.init unmadeParentTrace := by
  refine ⟨?_, ?_, ?_, trivial, trivial, trivial, trivial⟩
  · intro j hj; cases hj
  · intro j hj; cases hj
  · intro j hj; cases hj

theorem unmade_parent_kept :
    (99 : LaneId) ∈ ((Sys.run Table.v5 Sys.init unmadeParentTrace).lanes 1).facts.parents ∧
    ((Sys.run Table.v5 Sys.init unmadeParentTrace).lanes 99).facts.made = false := by
  decide

end Lanes.SBreak2.B01
