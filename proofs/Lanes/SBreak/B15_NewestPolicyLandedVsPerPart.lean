import Lanes.SBreak.Common

/-!
# Break 15: Rule 4 ("the newest the lane has landed") vs `Model.lean`'s per-part `judgingPoint` and unbounded `ll.mem`

- **Page:** `proposal/LANES-UNDER-LANES.md`, lines 82-83 ("**One more table for
  each lane.** The **newest policy reading the lane has landed**. It is made
  from the lane's own log.") and Rule 4 (lines 90-91: "For the policy it judges
  at **the later of the act's own reading and the newest the lane has landed**
  (law 7).").
- **Lean:** `proofs/Lanes/Model.lean` instead stores an unbounded list of every
  landed record's policy reading (`ll.mem : List (Nat × Policy)`, lines 210,
  403 — growing even on `.sendAgain`!) and delegates to `Core.lean`'s per-part
  `judgingPoint` (`max r.reading.policy.pos (reachedOf s a.place).base`, line
  304), which reads only what **that single part** has reached on *taken* acts,
  ignoring newer policy readings the **lane** has already landed on other parts!
- **Case:**
  1. Lane `L` is made at policy `pos = 0` (where sign-in verifiers `7` and `8`
     are both live).
  2. An act lands on `.part 2` of `L` carrying policy `pos = 1` (where verifier
     `8` has been **revoked**!). The newest policy reading `L` has landed is now
     `pos = 1`.
  3. An out-of-order act lands on **`.part 1`** of `L` through revoked verifier
     `8`, carrying stale policy reading `pos = 0`:
     - Under Rule 4 as written on the page (`max 0 1 = 1`, the newest policy
       reading the **lane** has landed), it is judged at policy `1` and
       **refused (`.refused .backed`)**;
     - Under `Model.lean`, `.part 1` still has `reached.base = 0`, so it is
       judged at stale policy `0` and **taken (`.taken`)**!
-/

namespace Lanes.SBreak.B15

open Machine Lanes Lanes.SBreak

def pol0 : Policy := { ways := [7, 8], signedIn := [1, 2] }
def pol1Revoked8 : Policy := { ways := [7], signedIn := [1, 2] }

/-- The newest policy point the **lane** has landed so far (lines 82-83 of
`proposal/LANES-UNDER-LANES.md`). -/
def laneNewestLandedPos (ll : LLine) (r : LRecord) : Nat :=
  max r.reading.policy.pos (maxOf (ll.mem.map (·.1)))

/-- Judging `r` at the later of `r`'s own reading and **the newest policy
reading the lane has landed**, as Rule 4 (`proposal/LANES-UNDER-LANES.md:90-91`)
states literally. -/
def judgeAtLaneNewestPolicy (t : Table) (ll : LLine) (r : LRecord) : Verdict :=
  let laneTop := laneNewestLandedPos ll r
  let base : BaseRecord :=
    (List.range (laneTop + 1)).map (fun n => ll.policyFor r (ll.polAt r n))
  let a := { r.coreAct with stamp := { r.coreAct.stamp with base := laneTop } }
  judge t base (ll.judgingState r) a

def L : LaneId := 1
def makeL := mkMakeAct L 1 (.person 1) 1
def ownL : Id := ⟨makeL.1, 0⟩

/-- Act on `.part 2` landing policy version `1` (where verifier `8` is revoked). -/
def writePart2AtPol1 := mkRowWriteAct L 2 (.person 1) 2 ownL [ownL] (0, 0) 10

/-- Out-of-order act on `.part 1` sent through **revoked verifier `8`** with
stale policy reading `pos = 0`. -/
def writePart1ViaRevokedWay8 : Act :=
  let aid : ActId := .picked (.person 1) L 3
  let st : Start :=
    { id := ⟨aid, 0⟩, kind := .row, holder := .person 1,
      payload := .body (.row (.value 99) none),
      slot := some (0, 0), src := some ownL, hangs := false }
  { id := aid, sender := { who := .person 1, verifier := 8 },
    place := .part 1, starts := [st], standsOn := [ownL] }

/-- Witness separating Rule 4's literal wording ("the later of the act's own
reading and the newest the lane has landed") from `Model.lean`: `L` has already
landed policy `pos = 1` (revoking verifier `8`), so Rule 4 as worded refuses
`rStalePart1` with `.backed`, whereas `Model.lean` judges `.part 1` at `pos = 0`
and **takes** it! -/
theorem lane_newest_policy_vs_model_per_part_policy :
    let rMake := mkRecord 1 makeL.2 (.make []) 0 [] { pos := 0, values := pol0 }
    let rPart2 := mkRecord 2 writePart2AtPol1.2 .none 0 [] { pos := 1, values := pol1Revoked8 }
    let ll := ((LLine.empty L).step Table.v5 rMake).step Table.v5 rPart2
    let rStalePart1 : LRecord :=
      { job := 3,
        act := writePart1ViaRevokedWay8,
        op := .none,
        stamps := mkStamps writePart1ViaRevokedWay8.id (personSignIn 1 8),
        reading := { epoch := 0, policy := { pos := 0, values := pol0 }, ancestors := [] } }
    laneNewestLandedPos ll rStalePart1 = 1 ∧
    judgeAtLaneNewestPolicy Table.v5 ll rStalePart1 = .refused .backed ∧
    ll.answer Table.v5 rStalePart1 = .core (.judged .taken) := by
  decide

/-- Furthermore, if a lane stored **only** the page's single-entry table ("the
newest policy reading the lane has landed", line 82) while using `Model.lean`'s
per-part `judgingPoint`, a 3-act out-of-order sequence (`pos = 1` on `.part 1`,
`pos = 2` on `.part 2`, then `pos = 0` on `.part 1`) needs policy `pos = 1`,
which the 1-entry "newest (`pos = 2`)" table has already overwritten! -/
theorem one_slot_newest_table_loses_intermediate_part_policy :
    let pol2 : Policy := { ways := [7], signedIn := [1, 2], cap := some 0 }
    let rMake := mkRecord 1 makeL.2 (.make []) 0 [] { pos := 0, values := pol0 }
    let rP1At1 :=
      mkRecord 2 (mkRowWriteAct L 4 (.person 1) 1 ownL [ownL] (0, 0) 1).2 .none 0 []
        { pos := 1, values := pol1Revoked8 }
    let rP2At2 :=
      mkRecord 3 writePart2AtPol1.2 .none 0 [] { pos := 2, values := pol2 }
    let llFullMem := (((LLine.empty L).step Table.v5 rMake).step Table.v5 rP1At1).step Table.v5 rP2At2
    -- Same lane keeping ONLY the single newest policy reading `(2, pol2)` in `mem`:
    let llOneSlot := { llFullMem with mem := [(2, pol2)] }
    let rP1At0 :=
      mkRecord 4 (mkRowWriteAct L 5 (.person 1) 1 ownL [ownL] (0, 1) 2).2 .none 0 []
        { pos := 0, values := pol0 }
    -- Per-part judgingPoint on `.part 1` asks for `pos = 1`:
    (judgingPoint Table.v5 llFullMem.line.state rP1At0.coreAct).base = 1 ∧
    -- With full `ll.mem`, `rP1At0` finds `pol1Revoked8` and is TAKEN:
    llFullMem.answer Table.v5 rP1At0 = .core (.judged .taken) ∧
    -- With only the 1-slot newest reading `(2, pol2)`, `polAt 1` falls back to `{}` and REFUSES:
    llOneSlot.answer Table.v5 rP1At0 = .core (.judged (.refused .backed)) := by
  decide

end Lanes.SBreak.B15
