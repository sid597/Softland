import Lanes.Statements

/-!
# Guard B08: Rule 8 (the maker's standing) mismatches `Model.lean` in three ways

`proposal/LANES-UNDER-LANES.md` Rule 8:
> "An agent's **see and write** in a lane it made come from **the right it made
> the lane on**, read on every act at **a parent in `:made-on` that is still its
> parent**. When none is left it has no such standing, and nothing of the root's
> stands in for it."

Three concrete Lean-checked breaks:

1. **Grandparent leak after leaving (violates "that is still its parent"):**
   `L` is made by agent `ag` with `parents = [P, G]`, `madeOn = [P, G]` where `P`
   itself has parent `G`. Then `L` **leaves `G`**, so `L.facts.parents = [P]`
   (`G` is NO LONGER `L`'s parent!). Because `walk` still reaches `G` through `P`
   and `policyFor` filters `es` by `madeOn.contains e.lane` (not `parents`), `G`'s
   maker right `mG` STILL grants `ag` draft standing in `L` and lets `ag` write!
2. **No `see` from maker's standing (violates "see and write"):**
   In a lane `L` made by `ag` under `P` on maker right `m`, `draftStanding` gives
   only `write`, NEVER `see`: `maySee` is `false`, `viewOf.rows` is `none`, and
   `ag` is REFUSED when replacing its own row or writing under a part-reading
   rule (`rowsAtMost 5`).
3. **Any maker right in `P`, not "the right it made the lane on":**
   After the original maker right `m1` is cut in `P`, a *different* maker right
   `m2` later held by `ag` in `P` STILL gives `ag` draft standing in `L`.
-/

namespace Lanes.SCheck.B08

open Machine Lanes

private def pol : Policy := { ways := [1], signedIn := [1] }
private def gpG : LaneId := 30
private def parentP : LaneId := 20
private def childL : LaneId := 10
private def ag : AgentId := ⟨1, 7⟩

private def mG : Id := ⟨.picked (.person 1) gpG 1, 0⟩
private def mP1 : Id := ⟨.picked (.person 1) parentP 1, 0⟩
private def mP2 : Id := ⟨.picked (.person 1) parentP 2, 0⟩

private def aMake : ActId := .picked (.agent ag) childL 0
private def own1 : Id := ⟨aMake, 0⟩
private def osId : Id := ⟨aMake, 1⟩
private def laneItemId : Id := ⟨aMake, 2⟩

/-! ### Case 1: Grandparent `G` still gives maker standing after `L` leaves `G` -/

/-- `L` was made on `[P, G]` and then left `G`: now `parents = [P]`, `madeOn = [P, G]`. -/
private def laneAfterLeavingG : LLine :=
  { id := childL,
    line := ⟨{ line := .lane childL,
               started :=
                 [ { id := own1, kind := .ownership, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := osId, kind := .ownerState, holder := .agent ag,
                     payload := .body (.owners { seats := [⟨own1, 1, 1⟩], T := 1 }),
                     slot := some (0, 0), place := .fixed },
                   { id := laneItemId, kind := .lane, holder := .agent ag,
                     payload := .body .none, place := .fixed } ] }, []⟩,
    facts := { made := true, parents := [parentP], madeOn := [parentP, gpG],
               level := 3, epoch := 1 } }

/-- `P` has parent `G` and NO maker rights; `G` has maker right `mG` for `ag`. -/
private def ancPNoMakers : AncReading :=
  { lane := parentP, pos := 2, made := true, closed := false, dropped := [],
    level := 2, parents := [gpG], cap := none, grants := [], makers := [] }

private def ancGWithMaker : AncReading :=
  { lane := gpG, pos := 2, made := true, closed := false, dropped := [],
    level := 1, parents := [], cap := none, grants := [],
    makers := [(mG, .agent ag, 1)] }

private def writeOnGRec : LRecord :=
  let aid : ActId := .picked (.agent ag) childL 5
  { job := 5,
    act := { id := aid,
             sender := { who := .agent ag, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .agent ag,
                          payload := .body (.row (.value 11)), slot := some (0, 0),
                          src := some mG }],
             standsOn := [mG] },
    op := .none,
    stamps := { actId := aid,
                signedIn := { who := .agent ag, verifier := 1, person := 1, pick := some 7 } },
    reading := { epoch := 1, policy := ⟨0, pol⟩, ancestors := [ancPNoMakers, ancGWithMaker] } }

theorem grandparent_leaks_maker_standing_after_leave :
    gpG ∉ laneAfterLeavingG.facts.parents ∧
    gpG ∈ laneAfterLeavingG.facts.madeOn ∧
    mG ∈ draftStanding (((laneAfterLeavingG.baseFor writeOnGRec).at 0).atDeploy laneAfterLeavingG.line.state)
            laneAfterLeavingG.line.state writeOnGRec.coreAct ∧
    laneAfterLeavingG.answer Table.v5 writeOnGRec = .core (.judged .taken) := by
  decide

/-! ### Case 2: Maker's standing gives NO `see` (violating Rule 8 "see and write") -/

private def ancPWithM1 : AncReading :=
  { lane := parentP, pos := 1, made := true, closed := false, dropped := [],
    level := 1, parents := [], cap := none, grants := [],
    makers := [(mP1, .agent ag, 1)] }

private def row0Id : Id := ⟨.picked (.agent ag) childL 1, 0⟩
private def ruleId : Id := ⟨.picked (.person 1) childL 2, 0⟩

private def draftLaneWithRowAndRule : LLine :=
  { id := childL,
    line := ⟨{ line := .lane childL,
               started :=
                 [ { id := own1, kind := .ownership, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := osId, kind := .ownerState, holder := .agent ag,
                     payload := .body (.owners { seats := [⟨own1, 1, 1⟩], T := 1 }),
                     slot := some (0, 0), place := .fixed },
                   { id := laneItemId, kind := .lane, holder := .agent ag,
                     payload := .body .none, place := .fixed },
                   { id := row0Id, kind := .row, holder := .agent ag,
                     payload := .body (.row (.value 1)), slot := some (0, 0),
                     src := some mP1, place := .part 0, root := .person 1 },
                   { id := ruleId, kind := .rule, holder := .person 1,
                     payload := .body (.rule (.rowsAtMost 5)), slot := some (1, 0),
                     place := .part 0, root := .person 1 } ] }, []⟩,
    facts := { made := true, parents := [parentP], madeOn := [parentP], level := 2, epoch := 0 } }

/-- `ag` tries to replace its own row `row0Id` standing on its maker right `mP1`. -/
private def replaceOwnRowRec : LRecord :=
  let aid : ActId := .picked (.agent ag) childL 3
  { job := 3,
    act := { id := aid,
             sender := { who := .agent ag, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .agent ag,
                          payload := .body (.row (.value 2)), slot := some (0, 0),
                          src := some mP1, replaces := some row0Id }],
             standsOn := [mP1] },
    op := .none,
    stamps := { actId := aid,
                signedIn := { who := .agent ag, verifier := 1, person := 1, pick := some 7 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [ancPWithM1] } }

/-- `ag` tries to write a new row in a part with `rowsAtMost 5` (only 1 row present!)
standing on its maker right `mP1`. Because `ag` has no `see`, `viewOf.rows = none`,
so the rule refuses it! -/
private def writeUnderRuleRec : LRecord :=
  let aid : ActId := .picked (.agent ag) childL 4
  { job := 4,
    act := { id := aid,
             sender := { who := .agent ag, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .agent ag,
                          payload := .body (.row (.value 3)), slot := some (0, 1),
                          src := some mP1 }],
             standsOn := [mP1] },
    op := .none,
    stamps := { actId := aid,
                signedIn := { who := .agent ag, verifier := 1, person := 1, pick := some 7 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [ancPWithM1] } }

theorem maker_standing_has_no_see :
    maySee draftLaneWithRowAndRule.line.state (.agent ag) (.part 0) = false ∧
    (viewOf Table.v5 (draftLaneWithRowAndRule.judgingState writeUnderRuleRec)
      writeUnderRuleRec.coreAct (hashAgents writeUnderRuleRec.coreAct)).rows = none ∧
    draftLaneWithRowAndRule.answer Table.v5 replaceOwnRowRec = .core (.judged (.refused .live)) ∧
    draftLaneWithRowAndRule.answer Table.v5 writeUnderRuleRec = .core (.judged (.refused .rule)) := by
  decide

/-! ### Case 3: Any new maker right `mP2` in `P` works even after original `mP1` is gone -/

private def ancPWithNewM2 : AncReading :=
  { lane := parentP, pos := 3, made := true, closed := false, dropped := [],
    level := 1, parents := [], cap := none, grants := [],
    makers := [(mP2, .agent ag, 1)] }

private def writeOnNewMakerRightRec : LRecord :=
  let aid : ActId := .picked (.agent ag) childL 6
  { job := 6,
    act := { id := aid,
             sender := { who := .agent ag, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .agent ag,
                          payload := .body (.row (.value 99)), slot := some (0, 2),
                          src := some mP2 }],
             standsOn := [mP2] },
    op := .none,
    stamps := { actId := aid,
                signedIn := { who := .agent ag, verifier := 1, person := 1, pick := some 7 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [ancPWithNewM2] } }

theorem new_maker_right_substitutes_for_original :
    let draftSimple := { draftLaneWithRowAndRule with
      line := ⟨{ draftLaneWithRowAndRule.line.state with
                 started := draftLaneWithRowAndRule.line.state.started.take 3 }, []⟩ }
    mP1 ≠ mP2 ∧
    draftSimple.answer Table.v5 writeOnNewMakerRightRec = .core (.judged .taken) := by
  decide

end Lanes.SCheck.B08
