import Lanes.Statements

/-!
# Guard B09: Rule 9 mismatches (`agent → agent` lend refused, `pick = none`
collides with `pick = some 0`) and `flat_run`'s `AgreesAlong` is unsatisfiable

1. **Rule 9, second sentence:** "A lend between two agents of one person is not
   a passing on." In `Model.lean` + `Table.v5`, agent `⟨1, 1⟩` holding a lent
   write right (with `give = false`) is REFUSED (`.backed`) when lending it to
   agent `⟨1, 2⟩` of the *same* person `1`.
2. **Rule 9, `pick = none` collides with `pick = some 0`:** `SignedIn.sender`
   maps `{ who := .agent _, person := 1, pick := none }` and
   `{ who := .agent _, person := 1, pick := some 0 }` to the exact same `Party`.
3. **`flat_run` / `flat_run_empty` (`Flat.lean:155, 174`) hypothesis `AgreesAlong`
   is unsatisfiable on a 2-act flat log at one policy point:**
   Record 1 (person 1 makes a flat lane at policy point 0) requires
   `(B.at 0).agents = []`, while Record 2 (person 1 lends to her own agent
   `⟨1, 1⟩` at policy point 0) requires `(B.at 0).agents = [(⟨1, 1⟩, 1)]`.
   No `BaseRecord` `B` can satisfy `AgreesAlong`.
-/

namespace Lanes.SCheck.B09

open Machine Lanes

private def pol : Policy := { ways := [1], signedIn := [1] }
private def laneL : LaneId := 10
private def ag1 : AgentId := ⟨1, 1⟩
private def ag2 : AgentId := ⟨1, 2⟩

/-! ### Case 1: Lend between two agents of one person is refused without `give` -/

private def own1 : Id := ⟨.picked (.person 1) laneL 0, 0⟩
private def osId : Id := ⟨.picked (.person 1) laneL 0, 1⟩
private def laneItemId : Id := ⟨.picked (.person 1) laneL 0, 2⟩
private def lentToAg1 : Id := ⟨.picked (.person 1) laneL 1, 0⟩

private def laneWithAg1Lend : LLine :=
  { id := laneL,
    line := ⟨{ line := .lane laneL,
               started :=
                 [ { id := own1, kind := .ownership, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := osId, kind := .ownerState, holder := .person 1,
                     payload := .body (.owners { seats := [⟨own1, 1, 1⟩], T := 1 }),
                     slot := some (0, 0), place := .fixed },
                   { id := laneItemId, kind := .lane, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := lentToAg1, kind := .lent, holder := .agent ag1,
                     payload := .body (.right { covers := .part 0, see := true, write := true, give := false }),
                     src := some own1, hangs := true, place := .part 0,
                     giver := some (.person 1), lentFrom := some own1, root := .person 1 } ] }, []⟩,
    facts := { made := true, parents := [], madeOn := [], level := 1, epoch := 0 } }

/-- Agent `⟨1, 1⟩` lends its write right (no `give`) to sibling agent `⟨1, 2⟩` of person `1`. -/
private def ag1ToAg2LendRec : LRecord :=
  let aid : ActId := .picked (.agent ag1) laneL 2
  { job := 2,
    act := { id := aid,
             sender := { who := .agent ag1, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .lent, holder := .agent ag2,
                          payload := .body (.right { covers := .part 0, see := true, write := true, give := false }),
                          src := some lentToAg1, hangs := true }],
             standsOn := [lentToAg1] },
    op := .none,
    stamps := { actId := aid,
                signedIn := { who := .agent ag1, verifier := 1, person := 1, pick := some 1 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [] } }

theorem same_person_agent_to_agent_lend_refused :
    ag1.person = ag2.person ∧
    laneWithAg1Lend.answer Table.v5 ag1ToAg2LendRec = .core (.judged (.refused .backed)) := by
  decide

/-! ### Case 2: `pick = none` collides with `pick = some 0` -/

theorem missing_pick_collides_with_zero_pick :
    let sNone : SignedIn := { who := .agent ⟨99, 99⟩, verifier := 1, person := 1, pick := none }
    let sZero : SignedIn := { who := .agent ⟨99, 99⟩, verifier := 1, person := 1, pick := some 0 }
    sNone ≠ sZero ∧ sNone.sender = sZero.sender := by
  decide

/-! ### Case 3: `AgreesAlong` in `flat_run` / `flat_run_empty` is unsatisfiable on a 2-act flat log -/

private def makeActId : ActId := .picked (.person 1) laneL 0
private def lendActId : ActId := .picked (.person 1) laneL 1

private def rec1MakeFlat : LRecord :=
  { job := 0,
    act := { id := makeActId,
             sender := { who := .person 1, verifier := 1 },
             place := .fixed,
             starts :=
               [ { id := ⟨makeActId, 0⟩, kind := .ownership, holder := .person 1,
                   payload := .body .none },
                 { id := ⟨makeActId, 1⟩, kind := .ownerState, holder := .person 1,
                   payload := .body (.owners { seats := [⟨⟨makeActId, 0⟩, 1, 1⟩], T := 1 }),
                   slot := some (0, 0) },
                 { id := ⟨makeActId, 2⟩, kind := .lane, holder := .person 1,
                   payload := .body .none } ] },
    op := .make [],
    stamps := { actId := makeActId, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [] } }

private def rec2LendToAgent : LRecord :=
  { job := 1,
    act := { id := lendActId,
             sender := { who := .person 1, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨lendActId, 0⟩, kind := .lent, holder := .agent ag1,
                          payload := .body (.right { covers := .part 0, see := true, write := true }),
                          src := some ⟨makeActId, 0⟩, hangs := true }],
             standsOn := [⟨makeActId, 0⟩] },
    op := .none,
    stamps := { actId := lendActId, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [] } }

/-- Both records are valid, flat, taken acts at policy point 0, yet NO `BaseRecord`
`B` can satisfy `AgreesAlong` for `[rec1MakeFlat, rec2LendToAgent]`. -/
theorem flat_run_agreesAlong_unsatisfiable :
    FlatLog (LLine.empty laneL) [rec1MakeFlat, rec2LendToAgent] ∧
    (LLine.empty laneL).answer Table.v5 rec1MakeFlat = .core (.judged .taken) ∧
    ((LLine.empty laneL).step Table.v5 rec1MakeFlat).answer Table.v5 rec2LendToAgent = .core (.judged .taken) ∧
    ¬ ∃ B : BaseRecord, AgreesAlong Table.v5 B (LLine.empty laneL) [rec1MakeFlat, rec2LendToAgent] := by
  refine ⟨?_, by decide, by decide, ?_⟩
  · refine ⟨rfl, rfl, ?_⟩
    intro r hr
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr
    rcases hr with rfl | rfl
    · exact ⟨Or.inr rfl, rfl⟩
    · exact ⟨Or.inl rfl, rfl⟩
  · rintro ⟨B, _, h1, _, h2, _⟩
    have ha1 : (B.at 0).agents = [] := by
      have h : (((LLine.empty laneL).baseFor rec1MakeFlat).at 0).agents = (B.at 0).agents :=
        congrArg (fun p : Policy => p.agents) h1
      have heval : (((LLine.empty laneL).baseFor rec1MakeFlat).at 0).agents = [] := by decide
      rw [← h]; exact heval
    have ha2 : (B.at 0).agents = [(ag1, 1)] := by
      have h : ((((LLine.empty laneL).step Table.v5 rec1MakeFlat).baseFor rec2LendToAgent).at 0).agents =
          (B.at 0).agents :=
        congrArg (fun p : Policy => p.agents) h2
      have heval : ((((LLine.empty laneL).step Table.v5 rec1MakeFlat).baseFor rec2LendToAgent).at 0).agents =
          [(ag1, 1)] := by decide
      rw [← h]; exact heval
    rw [ha1] at ha2
    cases ha2

end Lanes.SCheck.B09
