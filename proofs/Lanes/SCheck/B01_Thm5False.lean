import Lanes.Statements

/-!
# Guard B01: `thm5_nothing_beneath_exceeds_its_giver` is false as stated

`Statements.lean:117` quantifies `∀ e ∈ (ll.inForce r).getD [], ∀ g ∈ e.grants`
without requiring grant ids across the reading to be distinct. Because
`LLine.judgingState` appends every grant in `ll.grantsFor r` and `Machine.find`
returns the *first* matching id, a second grant with the same id and narrower
rights breaks the conclusion even though `ll.answer Table.v5 r = .core (.judged .taken)`.
-/

namespace Lanes.SCheck.B01

open Machine Lanes

private def pol : Policy :=
  { ways := [1], signedIn := [1, 2] }

private def laneL : LaneId := 10
private def parentP : LaneId := 20

private def grantId : Id := ⟨.picked (.person 1) parentP 1, 0⟩

private def wideGrant : Grant :=
  { id := grantId, holder := .person 1, see := true, write := true, give := true, root := .person 1 }

private def narrowGrant : Grant :=
  { id := grantId, holder := .person 1, see := false, write := false, give := false, root := .person 1 }

private def ancP : AncReading :=
  { lane := parentP, pos := 1, made := true, closed := false, dropped := [],
    level := 1, parents := [], cap := none,
    grants := [wideGrant, narrowGrant], makers := [] }

private def ll : LLine :=
  { id := laneL,
    line := ⟨{ line := .lane laneL,
               started :=
                 [ { id := ⟨.picked (.person 1) laneL 0, 0⟩, kind := .ownership,
                     holder := .person 1, payload := .body .none, place := .fixed },
                   { id := ⟨.picked (.person 1) laneL 0, 1⟩, kind := .ownerState,
                     holder := .person 1,
                     payload := .body (.owners { seats := [⟨⟨.picked (.person 1) laneL 0, 0⟩, 1, 1⟩], T := 1 }),
                     slot := some (0, 0), place := .fixed },
                   { id := ⟨.picked (.person 1) laneL 0, 2⟩, kind := .lane,
                     holder := .person 1, payload := .body .none, place := .fixed } ] }, []⟩,
    facts := { made := true, parents := [parentP], madeOn := [parentP], level := 2, epoch := 0 } }

private def giveRight : Right :=
  { covers := .part 0, see := true, write := true, give := true }

private def actId1 : ActId := .picked (.person 1) laneL 1

private def rec : LRecord :=
  { job := 0,
    act := { id := actId1,
             sender := { who := .person 1, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨actId1, 0⟩, kind := .given, holder := .person 2,
                          payload := .body (.right giveRight), src := some grantId }],
             standsOn := [grantId] },
    op := .none,
    stamps := { actId := actId1, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [ancP] } }

theorem rec_place : rec.coreAct.place = .part 0 := rfl

theorem rec_taken : ll.answer Table.v5 rec = .core (.judged .taken) := by
  decide

/-- The exact statement of `thm5_nothing_beneath_exceeds_its_giver` is false. -/
theorem thm5_is_false :
    ¬ (∀ (ll : LLine) (r : LRecord) (n : Nat),
        r.coreAct.place = .part n →
        ll.answer Table.v5 r = .core (.judged .taken) →
        ∀ e ∈ (ll.inForce r).getD [], ∀ g ∈ e.grants,
          find ll.line.state.started g.id = none →
          ∀ st ∈ r.coreAct.starts, (st.kind = .given ∨ st.kind = .lent) → st.src = some g.id →
          ∀ rs : Right, st.payload = .body (.right rs) →
            rs.within { covers := .part n, see := g.see, write := g.write, give := g.give } = true) := by
  intro h
  have hwithin := h ll rec 0 rec_place rec_taken
    ancP (by decide)
    narrowGrant (by decide)
    (by decide)
    { id := ⟨actId1, 0⟩, kind := .given, holder := .person 2,
      payload := .body (.right giveRight), src := some grantId }
    (by decide)
    (Or.inl rfl)
    rfl
    giveRight
    rfl
  exact absurd hwithin (by decide)

end Lanes.SCheck.B01
