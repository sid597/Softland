import Lanes.Statements

/-!
# Guard B04: `beneathGrants` + `Grant.toItem` escalate rights across parent → child
(violating Rule 5 "Along any path rights only narrow", Law 25, Law 26, Law 29, Law 35)

Two concrete escalations built directly from `LLine.view` (`beneathGrants`) and
`Grant.toItem`:

1. **Borrowed (`.lent`) becomes permanent (`.given`) beneath.**
   In parent `P`, owner 1 *lends* (`kind = .lent`, `hangs = true`) a `[:beneath]`
   right with `give = true` to person 2. In `P`, person 2 CANNOT give a permanent
   `.given` right from it (Law 25: `startBacked` checks `!it.hangs`). Yet `P.view`
   strips `kind`/`hangs`/`src`, and `Grant.toItem` injects it into child `L` as
   `kind := .given, hangs := false`. Person 2 then *gives* person 3 a permanent
   `.given` right in `L`; after owner 1 *cuts* the lend in `P`, person 3 STILL
   writes in `L`!
2. **Exact-act cover (`.exact`) becomes full part cover (`.part n`) beneath.**
   In parent `P`, owner 1 gives person 2 a `[:beneath]` right covering *one exact
   act* (`.exact beneathPart d`). In `P`, `seesPart` is `false` and it covers only
   digest `d`. Yet `beneathGrants` drops `r.covers`, and `Grant.toItem` turns it
   into `covers := .part 0` with `see = true, write = true`: in child `L`, person 2
   writes *two* arbitrary rows (unlimited uses, wrong digest) and sees the part.
-/

namespace Lanes.SCheck.B04

open Machine Lanes

private def pol : Policy := { ways := [1], signedIn := [1, 2, 3] }
private def parentP : LaneId := 20
private def childL : LaneId := 10

private def pOwn : Id := ⟨.picked (.person 1) parentP 0, 0⟩
private def pStateId : Id := ⟨.picked (.person 1) parentP 0, 1⟩
private def pLaneId : Id := ⟨.picked (.person 1) parentP 0, 2⟩
private def pLentId : Id := ⟨.picked (.person 1) parentP 1, 0⟩

/-- Parent `P` where owner 1 lent (`kind = .lent, hangs = true`) a `[:beneath]` right
with `give = true` to person 2. -/
private def parentWithLend : LLine :=
  { id := parentP,
    line := ⟨{ line := .lane parentP,
               started :=
                 [ { id := pOwn, kind := .ownership, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := pStateId, kind := .ownerState, holder := .person 1,
                     payload := .body (.owners { seats := [⟨pOwn, 1, 1⟩], T := 1 }),
                     slot := some (0, 0), place := .fixed },
                   { id := pLaneId, kind := .lane, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := pLentId, kind := .lent, holder := .person 2,
                     payload := .body (.right { covers := .part beneathPart,
                                                see := true, write := true, give := true }),
                     src := some pOwn, hangs := true, place := .part beneathPart,
                     giver := some (.person 1), lentFrom := some pOwn, root := .person 1 } ] }, []⟩,
    facts := { made := true, parents := [], madeOn := [], level := 1, epoch := 0 },
    pos := 2 }

/-- Parent `P` after owner 1 cuts `pLentId`. -/
private def parentAfterCut : LLine :=
  { parentWithLend with
    line := { parentWithLend.line with
              state := { parentWithLend.line.state with ended := [pLentId] } },
    pos := 3 }

/-- In `P` itself, person 2 CANNOT give a permanent `.given` right from `pLentId`
because `pLentId` is a hanging lend (`!it.hangs` fails in `startBacked`, Law 25). -/
private def giveInParentRec : LRecord :=
  let aid : ActId := .picked (.person 2) parentP 2
  { job := 0,
    act := { id := aid,
             sender := { who := .person 2, verifier := 1 },
             place := .part beneathPart,
             starts := [{ id := ⟨aid, 0⟩, kind := .given, holder := .person 3,
                          payload := .body (.right { covers := .part beneathPart,
                                                     see := true, write := true }),
                          src := some pLentId }],
             standsOn := [pLentId] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 2, verifier := 1, person := 2 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [] } }

private def childInit : LLine :=
  let a0 : ActId := .picked (.person 1) childL 0
  { id := childL,
    line := ⟨{ line := .lane childL,
               started :=
                 [ { id := ⟨a0, 0⟩, kind := .ownership, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := ⟨a0, 1⟩, kind := .ownerState, holder := .person 1,
                     payload := .body (.owners { seats := [⟨⟨a0, 0⟩, 1, 1⟩], T := 1 }),
                     slot := some (0, 0), place := .fixed },
                   { id := ⟨a0, 2⟩, kind := .lane, holder := .person 1,
                     payload := .body .none, place := .fixed } ] }, []⟩,
    facts := { made := true, parents := [parentP], madeOn := [parentP], level := 2, epoch := 0 } }

/-- In child `L`, person 2 gives person 3 a permanent `.given` right on `.part 0`,
citing the lent grant `pLentId` read from `parentWithLend.view`! -/
private def giveInChildAid : ActId := .picked (.person 2) childL 1
private def permanentPermId : Id := ⟨giveInChildAid, 0⟩

private def giveInChildRec : LRecord :=
  { job := 1,
    act := { id := giveInChildAid,
             sender := { who := .person 2, verifier := 1 },
             place := .part 0,
             starts := [{ id := permanentPermId, kind := .given, holder := .person 3,
                          payload := .body (.right { covers := .part 0,
                                                     see := true, write := true }),
                          src := some pLentId }],
             standsOn := [pLentId] },
    op := .none,
    stamps := { actId := giveInChildAid, signedIn := { who := .person 2, verifier := 1, person := 2 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [parentWithLend.view] } }

private def childAfterGive : LLine := childInit.step Table.v5 giveInChildRec

/-- After owner 1 cuts `pLentId` in `P` (`parentAfterCut.view.grants = []`),
person 3 STILL writes in `L` using `permanentPermId`! -/
private def writeAfterCutRec : LRecord :=
  let aid : ActId := .picked (.person 3) childL 2
  { job := 2,
    act := { id := aid,
             sender := { who := .person 3, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .person 3,
                          payload := .body (.row (.value 99)), slot := some (0, 0),
                          src := some permanentPermId }],
             standsOn := [permanentPermId] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 3, verifier := 1, person := 3 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [parentAfterCut.view] } }

/-- Case 1: In parent `P`, person 2 cannot `.given` from the lend `pLentId`,
yet in child `L`, person 2 converts `pLentId` into a permanent `.given` right
for person 3 that survives cutting `pLentId` in `P`! -/
theorem lent_escalated_to_permanent_given_beneath :
    parentWithLend.answer Table.v5 giveInParentRec = .core (.judged (.refused .backed)) ∧
    childInit.answer Table.v5 giveInChildRec = .core (.judged .taken) ∧
    parentAfterCut.view.grants = [] ∧
    childAfterGive.answer Table.v5 writeAfterCutRec = .core (.judged .taken) := by
  decide

/-! ### Case 2: Exact-act cover (`.exact`) becomes full unlimited `.part` cover beneath -/

private def pExactId : Id := ⟨.picked (.person 1) parentP 5, 0⟩
private def dummyDigest : Digest := ⟨[12345]⟩

private def parentWithExactGrant : LLine :=
  { id := parentP,
    line := ⟨{ line := .lane parentP,
               started :=
                 [ { id := pOwn, kind := .ownership, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := pStateId, kind := .ownerState, holder := .person 1,
                     payload := .body (.owners { seats := [⟨pOwn, 1, 1⟩], T := 1 }),
                     slot := some (0, 0), place := .fixed },
                   { id := pLaneId, kind := .lane, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := pExactId, kind := .given, holder := .person 2,
                     payload := .body (.right { covers := .exact beneathPart dummyDigest,
                                                see := true, write := true }),
                     place := .part beneathPart,
                     giver := some (.person 1), givenFrom := some pOwn, root := .person 1 } ] }, []⟩,
    facts := { made := true, parents := [], madeOn := [], level := 1, epoch := 0 },
    pos := 2 }

private def childWrite1 : LRecord :=
  let aid : ActId := .picked (.person 2) childL 10
  { job := 10,
    act := { id := aid,
             sender := { who := .person 2, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .person 2,
                          payload := .body (.row (.value 1)), slot := some (0, 0),
                          src := some pExactId }],
             standsOn := [pExactId] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 2, verifier := 1, person := 2 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [parentWithExactGrant.view] } }

private def childWrite2 : LRecord :=
  let aid : ActId := .picked (.person 2) childL 11
  { job := 11,
    act := { id := aid,
             sender := { who := .person 2, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .person 2,
                          payload := .body (.row (.value 2)), slot := some (0, 1),
                          src := some pExactId }],
             standsOn := [pExactId] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 2, verifier := 1, person := 2 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [parentWithExactGrant.view] } }

/-- Case 2: In parent `P`, person 2 holds an `.exact` single-act right (no `seesPart`,
covers only `dummyDigest`). In child `L`, `beneathGrants` + `Grant.toItem` widen it
to a full `.part 0` right with `seesPart = true`, taking arbitrary rows repeatedly. -/
theorem exact_cover_widened_to_full_part_beneath :
    maySee parentWithExactGrant.line.state (.person 2) (.part beneathPart) = false ∧
    maySee (childInit.judgingState childWrite1) (.person 2) (.part 0) = true ∧
    childInit.answer Table.v5 childWrite1 = .core (.judged .taken) ∧
    (childInit.step Table.v5 childWrite1).answer Table.v5 childWrite2 = .core (.judged .taken) := by
  decide

end Lanes.SCheck.B04
