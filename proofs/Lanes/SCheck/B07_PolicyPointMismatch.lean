import Lanes.Statements

/-!
# Guard B07: Policy table shape & poisoning mismatch (`LANES-UNDER-LANES.md:72,85` vs `Model.lean:327,437`)

`proposal/LANES-UNDER-LANES.md`:
- Shapes (line 72): "**One more table for each lane.** For each place, the
  policy reading it has reached. It is made from the lane's own log."
- Rule 4 (line 85): "For the policy it judges at the later of the act's own
  reading and what the act's place has reached (law 7)."

`Model.lean` does NOT keep one policy reading per place reached. Instead,
`LLine.mem : List (Nat × Policy)` appends `(r.reading.policy.pos, r.reading.policy.values)`
for *every* record that lands on *any* place — even refused, `.again`, `.used`,
and `.sendAgain` records — and `LLine.polAt` (`Model.lean:327`) returns the
*first* entry in `mem` matching `pos` (`find?`).

Concrete 3-act separation between the page's per-place reached-policy table and
`Model.lean`:
1. Act 1 on `.part 1` lands with `(pos = 1, badPol)` and is **REFUSED** (`.backed`,
   so neither `.part 1` nor `.part 0` moves `reached`).
2. Act 2 on `.part 0` lands with `(pos = 1, goodPol)` and is **TAKEN** (so
   `.part 0` reaches `pos = 1` with `goodPol`).
3. Act 3 on `.part 0` lands with `pos = 0` (`goodPol`): its judging point is
   `max 0 1 = 1`.
   - Page's per-place reached policy for `.part 0` is `(1, goodPol)` → **TAKEN**.
   - `Model.lean`'s `polAt _ 1` finds Act 1's refused `(1, badPol)` first in `mem`
     → **REFUSED (`.backed`)**!
-/

namespace Lanes.SCheck.B07

open Machine Lanes

private def laneL : LaneId := 10
private def own1 : Id := ⟨.picked (.person 1) laneL 0, 0⟩
private def osId : Id := ⟨.picked (.person 1) laneL 0, 1⟩
private def laneItemId : Id := ⟨.picked (.person 1) laneL 0, 2⟩

private def goodPol : Policy := { ways := [1], signedIn := [1] }
private def badPol : Policy := { ways := [], signedIn := [1] }

private def flatLane : LLine :=
  { id := laneL,
    line := ⟨{ line := .lane laneL,
               started :=
                 [ { id := own1, kind := .ownership, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := osId, kind := .ownerState, holder := .person 1,
                     payload := .body (.owners { seats := [⟨own1, 1, 1⟩], T := 1 }),
                     slot := some (0, 0), place := .fixed },
                   { id := laneItemId, kind := .lane, holder := .person 1,
                     payload := .body .none, place := .fixed } ] }, []⟩,
    facts := { made := true, parents := [], madeOn := [], level := 1, epoch := 0 } }

/-- Act 1 on `.part 1`: lands with `(pos = 1, badPol)` and is REFUSED (`.backed`). -/
private def act1RefusedPart1 : LRecord :=
  let aid : ActId := .picked (.person 1) laneL 1
  { job := 1,
    act := { id := aid,
             sender := { who := .person 1, verifier := 1 },
             place := .part 1,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .person 1,
                          payload := .body (.row (.value 1)), slot := some (0, 0),
                          src := some own1 }],
             standsOn := [own1] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 0, policy := ⟨1, badPol⟩, ancestors := [] } }

/-- Act 2 on `.part 0`: lands with `(pos = 1, goodPol)` and is TAKEN (`.part 0` reaches 1). -/
private def act2TakenPart0 : LRecord :=
  let aid : ActId := .picked (.person 1) laneL 2
  { job := 2,
    act := { id := aid,
             sender := { who := .person 1, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .person 1,
                          payload := .body (.row (.value 2)), slot := some (0, 0),
                          src := some own1 }],
             standsOn := [own1] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 0, policy := ⟨1, goodPol⟩, ancestors := [] } }

/-- Act 3 on `.part 0`: lands with `(pos = 0, goodPol)`, judged at `max 0 1 = 1`. -/
private def act3Part0AtPol0 : LRecord :=
  let aid : ActId := .picked (.person 1) laneL 3
  { job := 3,
    act := { id := aid,
             sender := { who := .person 1, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .person 1,
                          payload := .body (.row (.value 3)), slot := some (0, 1),
                          src := some own1 }],
             standsOn := [own1] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 0, policy := ⟨0, goodPol⟩, ancestors := [] } }

/-- Under the page ("For each place, the policy reading it has reached"), `.part 0`
reached `(1, goodPol)` on Act 2 (Act 1 was refused on `.part 1`), so Act 3 is TAKEN.
Under `Model.lean`, Act 1's refused `(1, badPol)` polluted `ll.mem`, so Act 3 on
`.part 0` is REFUSED (`.backed`)! -/
theorem refused_other_place_poisons_per_place_policy :
    let llPage := flatLane.step Table.v5 act2TakenPart0
    let llModel := (flatLane.step Table.v5 act1RefusedPart1).step Table.v5 act2TakenPart0
    flatLane.answer Table.v5 act1RefusedPart1 = .core (.judged (.refused .backed)) ∧
    -- `.part 0` has the exact same `line.state` in both:
    llPage.line.state = llModel.line.state ∧
    -- Page's per-place reached table (only Act 2 moved `.part 0` to `1`): Act 3 is TAKEN
    llPage.answer Table.v5 act3Part0AtPol0 = .core (.judged .taken) ∧
    -- Model.lean's lane-wide `mem` (poisoned by refused Act 1 on `.part 1`): Act 3 is REFUSED!
    llModel.answer Table.v5 act3Part0AtPol0 = .core (.judged (.refused .backed)) := by
  decide

end Lanes.SCheck.B07
