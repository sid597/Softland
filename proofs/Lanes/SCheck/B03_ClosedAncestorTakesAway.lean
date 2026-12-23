import Lanes.Statements

/-!
# Guard B03: Closed ancestor refuses acts that only take away (Rule 5, Call d, Amended after A1)

`proposal/LANES-UNDER-LANES.md`:
- Rule 5: "a closed ancestor refuses every act beneath but one that only takes away (laws 19, 20, 58)."
- Call d: "A closed ancestor refuses every act beneath, but one that only takes away, until the lane leaves it."
- Amended after A1: "The text above now holds its fixes: ... acts that only take away through a closed ancestor ..."

`Model.lean:321` (`LLine.treeRefusal`) refuses *every* non-leave act with `.close`,
and `Statements.lean:159` (`thm6_a_closed_ancestor_refuses`) states that no act with
a closed ancestor in force is ever taken.

Below is the smallest case that separates the page from the model and `thm6`:
person 2 ends her own `.given` permission in an open child lane `L` whose parent `P`
is closed. Today's core `Machine.judge Table.v5` takes this act even when `L` itself
is closed (it is level 0 — it only takes away), whereas `LLine.answer Table.v5`
refuses it with `.close`.
-/

namespace Lanes.SCheck.B03

open Machine Lanes

private def pol : Policy := { ways := [1], signedIn := [1, 2] }
private def laneL : LaneId := 10
private def parentP : LaneId := 20

private def ownId : Id := ⟨.picked (.person 1) laneL 0, 0⟩
private def stateId : Id := ⟨.picked (.person 1) laneL 0, 1⟩
private def laneItemId : Id := ⟨.picked (.person 1) laneL 0, 2⟩
private def permId : Id := ⟨.picked (.person 1) laneL 1, 0⟩

private def laneState (selfClosed : Bool) : State :=
  { line := .lane laneL,
    started :=
      [ { id := ownId, kind := .ownership, holder := .person 1,
          payload := .body .none, place := .fixed },
        { id := stateId, kind := .ownerState, holder := .person 1,
          payload := .body (.owners { seats := [⟨ownId, 1, 1⟩], T := 1 }),
          slot := some (0, 0), place := .fixed },
        { id := laneItemId, kind := .lane, holder := .person 1,
          payload := .body .none, place := .fixed },
        { id := permId, kind := .given, holder := .person 2,
          payload := .body (.right { covers := .part 0, see := true, write := true }),
          place := .part 0, giver := some (.person 1), givenFrom := some ownId,
          root := .person 1 } ],
    ended := if selfClosed then [laneItemId] else [] }

private def endPermId : ActId := .picked (.person 2) laneL 2

private def endPermAct : Act :=
  { id := endPermId,
    sender := { who := .person 2, verifier := 1 },
    place := .part 0,
    ends := [permId] }

private def closedParent : AncReading :=
  { lane := parentP, pos := 1, made := true, closed := true, dropped := [],
    level := 1, parents := [], cap := none, grants := [], makers := [] }

private def openChildUnderClosedParent : LLine :=
  { id := laneL,
    line := ⟨laneState false, []⟩,
    facts := { made := true, parents := [parentP], madeOn := [parentP], level := 2, epoch := 0 } }

private def rec : LRecord :=
  { job := 0,
    act := endPermAct,
    op := .none,
    stamps := { actId := endPermId, signedIn := { who := .person 2, verifier := 1, person := 2 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [closedParent] } }

/-- The act is level 0 (it only takes away): today's core `Table.v5` takes it even
when the lane itself is closed (laws 19, 20). -/
theorem core_takes_even_when_self_closed :
    levelAt Table.v5 (laneState true) {} (Table.v5.idsOf rec.coreAct) = 0 ∧
    openOf (laneState true) = .closed ∧
    judge Table.v5 [pol] (laneState true) rec.coreAct = .taken := by
  decide

/-- Yet `LLine.answer Table.v5` refuses the same take-away act with `.close` when
the parent is closed, matching `thm6_a_closed_ancestor_refuses` and contradicting
Rule 5 / Call d / Amended-after-A1 on the page. -/
theorem model_refuses_takeaway_under_closed_parent :
    openChildUnderClosedParent.inForce rec = some [closedParent] ∧
    closedParent.closed = true ∧
    openChildUnderClosedParent.answer Table.v5 rec = .core (.judged (.refused .close)) := by
  decide

/-- The page's rule ("a closed ancestor refuses every act beneath except one that only
takes away, i.e., level 0") and `thm6_a_closed_ancestor_refuses` contradict each other:
no model can satisfy both on this record. -/
theorem page_vs_thm6_contradiction :
    let pageRule : Prop :=
      ∀ (ll : LLine) (r : LRecord) (es : List AncReading),
        ll.inForce r = some es →
        (∃ e ∈ es, e.closed = true) →
        levelAt Table.v5 (ll.judgingState r) (judgingPoint Table.v5 (ll.judgingState r) (Table.v5.idsOf r.coreAct))
          (Table.v5.idsOf r.coreAct) = 0 →
        judge Table.v5 (ll.baseFor r) (ll.judgingState r) r.coreAct = .taken →
        r.reading.epoch = ll.facts.epoch →
        ll.line.held r.coreAct.id = none →
        ll.answer Table.v5 r = .core (.judged .taken)
    let thm6Stmt : Prop :=
      ∀ (ll : LLine) (r : LRecord) (es : List AncReading),
        ll.inForce r = some es →
        (∃ e ∈ es, e.closed = true) →
        ll.answer Table.v5 r ≠ .core (.judged .taken)
    ¬ (pageRule ∧ thm6Stmt) := by
  intro pageRule thm6Stmt ⟨hPage, hThm6⟩
  have h1 := hPage openChildUnderClosedParent rec [closedParent]
    (by decide) ⟨closedParent, List.Mem.head _, rfl⟩
    (by decide) (by decide) rfl (by decide)
  have h2 := hThm6 openChildUnderClosedParent rec [closedParent]
    (by decide) ⟨closedParent, List.Mem.head _, rfl⟩
  exact h2 h1

end Lanes.SCheck.B03
