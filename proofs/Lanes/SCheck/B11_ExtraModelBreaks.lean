import Lanes.Statements

/-!
# Guard B11: Additional model breaks (M1 without M2 breaks Theorem 8's machine
claim; `.sendAgain` mutates `mem` and poisons `polAt`; `Grant.toItem` resets
Law 44 `maxChain`; parent owner cannot make a child lane under `Table.v5`)

1. **`M1` without `M2` is vacuous on `begin`/`readPolicy` before `arrive`,
   breaking `A-assumptions.md`'s Theorem 8 claim:**
   `A-assumptions.md` (line 39) claims `thm8` + part 2 of `M1` (without `M2`!)
   gives "a taken act was read under the parents its lane has when it is judged".
   Because `M1` gates `.begin k e` on `∀ j, σ.jobOf k = some j → ...`, calling
   `.begin` *before* `.arrive` satisfies `Along M1` vacuously with a fabricated
   future epoch `1` while visiting parent `P` before `L` leaves `P`!
2. **`.sendAgain` mutates `mem` and `pos` (contradicting Rule 4 / `A-report.md`
   item 4 "nothing changes") and can poison `LLine.polAt`:**
   Because `LLine.step` unconditionally appends `(pos, values)` to `ll.mem` even
   on `.sendAgain`, a stale-epoch record with `(1, badPol)` poisons `polAt _ 1`
   and changes a later valid act's verdict from `.taken` to `.refused .backed`.
3. **Law 44 (`maxChain = 8`) is reset to 0 across parent → child:**
   A depth-8 lend chain in parent `P` cannot be lent further in `P`, yet
   `Grant.toItem` injects it in child `L` with `src := none, hangs := false`,
   allowing a 9th lend in `L` (and 8 more at every level).
4. **A parent's sole owner cannot make a child lane under her own lane:**
   `makerRights` excludes `.ownership`, and `Table.v5` has `noSelfGive = true`,
   so person 1 (sole owner of `P`) cannot give herself `makerPart` in `P` and is
   refused `.policy` when making child `L` under `P`.
-/

namespace Lanes.SCheck.B11

open Machine Lanes

private def pol : Policy := { ways := [1], signedIn := [1, 2] }
private def parentP : LaneId := 20
private def childL : LaneId := 10

/-! ### Case 1: Under `Along M1` (without `M2`), a taken act is NOT read under current parents -/

private def makePJob : Job :=
  let aid : ActId := .picked (.person 1) parentP 0
  { lane := parentP, door := .fast,
    act := { id := aid, sender := { who := .person 1, verifier := 1 }, place := .fixed,
             starts :=
               [ { id := ⟨aid, 0⟩, kind := .ownership, holder := .person 1, payload := .body .none },
                 { id := ⟨aid, 1⟩, kind := .ownerState, holder := .person 1,
                   payload := .body (.owners { seats := [⟨⟨aid, 0⟩, 1, 1⟩], T := 1 }),
                   slot := some (0, 0) },
                 { id := ⟨aid, 2⟩, kind := .lane, holder := .person 1, payload := .body .none } ] },
    op := .make [],
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } } }

private def giveMakerPJob : Job :=
  let a0 : ActId := .picked (.person 1) parentP 0
  let aid : ActId := .picked (.person 1) parentP 1
  { lane := parentP, door := .fast,
    act := { id := aid, sender := { who := .person 1, verifier := 1 }, place := .part makerPart,
             starts := [{ id := ⟨aid, 0⟩, kind := .given, holder := .person 2,
                          payload := .body (.right { covers := .part makerPart, write := true }),
                          src := some ⟨a0, 0⟩ }],
             standsOn := [⟨a0, 0⟩] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } } }

private def makeLUnderPJob : Job :=
  let aid : ActId := .picked (.person 2) childL 0
  { lane := childL, door := .fast,
    act := { id := aid, sender := { who := .person 2, verifier := 1 }, place := .fixed,
             starts :=
               [ { id := ⟨aid, 0⟩, kind := .ownership, holder := .person 2, payload := .body .none },
                 { id := ⟨aid, 1⟩, kind := .ownerState, holder := .person 2,
                   payload := .body (.owners { seats := [⟨⟨aid, 0⟩, 2, 1⟩], T := 1 }),
                   slot := some (0, 0) },
                 { id := ⟨aid, 2⟩, kind := .lane, holder := .person 2, payload := .body .none } ] },
    op := .make [parentP],
    stamps := { actId := aid, signedIn := { who := .person 2, verifier := 1, person := 2 } } }

private def leavePJob : Job :=
  let a0 : ActId := .picked (.person 2) childL 0
  let aid : ActId := .picked (.person 2) childL 1
  { lane := childL, door := .fast,
    act := { id := aid, sender := { who := .person 2, verifier := 1 }, place := .fixed,
             starts := [{ id := ⟨aid, 0⟩, kind := .here, holder := .person 2,
                          payload := .body .none }],
             standsOn := [⟨a0, 0⟩] },
    op := .leave parentP,
    stamps := { actId := aid, signedIn := { who := .person 2, verifier := 1, person := 2 } } }

private def writeLJob : Job :=
  let a0 : ActId := .picked (.person 2) childL 0
  let aid : ActId := .picked (.person 2) childL 2
  { lane := childL, door := .fast,
    act := { id := aid, sender := { who := .person 2, verifier := 1 }, place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .person 2,
                          payload := .body (.row (.value 5)), slot := some (0, 0),
                          src := some ⟨a0, 0⟩ }],
             standsOn := [⟨a0, 0⟩] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 2, verifier := 1, person := 2 } } }

/-- Trace where job 4 executes `.begin 4 1` (fabricating epoch 1!) and `.readPolicy`
*before* `.arrive 4` — while `childL` STILL has `parents = [parentP]` and `epoch = 0`!
Then `childL` leaves `parentP` (moving to `epoch = 1, parents = []`), job 4 arrives,
lands, and is TAKEN! Every event satisfies `M1`! -/
private def preSetup : List Ev :=
  [ .writeCopy parentP ⟨0, pol⟩, .writeCopy childL ⟨0, pol⟩,
    .arrive 0 makePJob, .begin 0 0, .readPolicy 0 ⟨0, pol⟩, .land 0, .judge parentP,
    .arrive 1 giveMakerPJob, .begin 1 0, .readPolicy 1 ⟨0, pol⟩, .land 1, .judge parentP ]

private def pViewAfterGive : AncReading :=
  ((Sys.run Table.v5 Sys.init preSetup).lanes parentP).view

private def m1WithoutM2Trace : List Ev :=
  preSetup ++
  [ .arrive 2 makeLUnderPJob, .begin 2 0, .visit 2 pViewAfterGive, .readPolicy 2 ⟨0, pol⟩, .land 2, .judge childL,
    -- At this moment `childL.facts.parents = [parentP]` and `childL.facts.epoch = 0`!
    -- Job 4 begins stage 1 with fabricated epoch 1 BEFORE arriving (satisfies M1 vacuously!):
    .begin 4 1, .visit 4 pViewAfterGive, .readPolicy 4 ⟨0, pol⟩,
    -- Now `childL` leaves `parentP` (epoch moves 0 → 1, parents becomes []):
    .arrive 3 leavePJob, .begin 3 0, .readPolicy 3 ⟨0, pol⟩, .land 3, .judge childL,
    -- Now job 4 arrives, lands, and is TAKEN under epoch 1!
    .arrive 4 writeLJob, .land 4, .judge childL ]

private def M1b (σ : Sys) : Ev → Bool
  | .visit _ x => x == (σ.lanes x.lane).view
  | .begin k e => match σ.jobOf k with | none => true | some j => e == (σ.lanes j.lane).facts.epoch
  | .readPolicy k p => match σ.jobOf k with | none => true | some j => p == σ.copy j.lane
  | _ => true

private theorem M1_of_M1b {σ : Sys} {ev : Ev} (h : M1b σ ev = true) : M1 σ ev := by
  cases ev with
  | visit _ x => simpa [M1b, M1] using h
  | begin k e =>
    intro j hj
    simp only [M1b, hj, beq_iff_eq] at h
    exact h
  | readPolicy k p =>
    intro j hj
    simp only [M1b, hj, beq_iff_eq] at h
    exact h
  | arrive _ _ => trivial
  | land _ => trivial
  | judge _ => trivial
  | writeCopy _ _ => trivial

private def alongM1b (t : Table) : Sys → List Ev → Bool
  | _, [] => true
  | σ, e :: es => M1b σ e && alongM1b t (σ.exec t e) es

private theorem alongM1_of_bool (t : Table) :
    ∀ (evs : List Ev) (σ : Sys), alongM1b t σ evs = true → Along M1 t σ evs
  | [], _, _ => trivial
  | e :: es, σ, h => by
    simp only [alongM1b, Bool.and_eq_true] at h
    exact ⟨M1_of_M1b h.1, alongM1_of_bool t es (σ.exec t e) h.2⟩

theorem m1_without_m2_accepts_fabricated_epoch :
    Along M1 Table.v5 Sys.init m1WithoutM2Trace ∧
    ((Sys.run Table.v5 Sys.init m1WithoutM2Trace).lanes childL).facts.epoch = 1 ∧
    ((Sys.run Table.v5 Sys.init m1WithoutM2Trace).lanes childL).facts.parents = [] ∧
    ((Sys.run Table.v5 Sys.init m1WithoutM2Trace).lanes childL).line.verdicts = [.taken, .taken, .taken] := by
  refine ⟨alongM1_of_bool Table.v5 m1WithoutM2Trace Sys.init (by decide),
    by decide, by decide, by decide⟩

/-! ### Case 2: `.sendAgain` mutates `mem`/`pos` and poisons `polAt` -/

private def goodPol : Policy := { ways := [1], signedIn := [1] }
private def badPol : Policy := { ways := [], signedIn := [1] }

private def laneAtEpoch1WithReached1 : LLine :=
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
                     payload := .body .none, place := .fixed } ],
               reached := [(.part 0, { base := 1 })] }, []⟩,
    facts := { made := true, parents := [], madeOn := [], level := 1, epoch := 1 },
    mem := [],
    pos := 1 }

private def sendAgainPoisonRec : LRecord :=
  let a0 : ActId := .picked (.person 1) childL 0
  let aid : ActId := .picked (.person 1) childL 10
  { job := 10,
    act := { id := aid, sender := { who := .person 1, verifier := 1 }, place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .person 1,
                          payload := .body (.row (.value 1)), slot := some (0, 0),
                          src := some ⟨a0, 0⟩ }],
             standsOn := [⟨a0, 0⟩] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 0, policy := ⟨1, badPol⟩, ancestors := [] } }

private def laterValidRec : LRecord :=
  let a0 : ActId := .picked (.person 1) childL 0
  let aid : ActId := .picked (.person 1) childL 11
  { job := 11,
    act := { id := aid, sender := { who := .person 1, verifier := 1 }, place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .person 1,
                          payload := .body (.row (.value 2)), slot := some (0, 1),
                          src := some ⟨a0, 0⟩ }],
             standsOn := [⟨a0, 0⟩] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 1, policy := ⟨0, goodPol⟩, ancestors := [] } }

theorem sendAgain_mutates_mem_and_poisons_polAt :
    let llWithGood := { laneAtEpoch1WithReached1 with mem := [(1, goodPol)] }
    -- Without the `.sendAgain` record (when `mem` already has `(1, goodPol)`), `laterValidRec` is TAKEN:
    llWithGood.answer Table.v5 laterValidRec = .core (.judged .taken) ∧
    -- On `laneAtEpoch1WithReached1`, `sendAgainPoisonRec` gets `.sendAgain`...
    laneAtEpoch1WithReached1.answer Table.v5 sendAgainPoisonRec = .sendAgain ∧
    -- ...yet `step` mutates `mem` and `pos` and poisons `polAt _ 1` permanently!
    (laneAtEpoch1WithReached1.step Table.v5 sendAgainPoisonRec).pos = laneAtEpoch1WithReached1.pos + 1 ∧
    (laneAtEpoch1WithReached1.step Table.v5 sendAgainPoisonRec).mem = [(1, badPol)] ∧
    let llAfter := { (laneAtEpoch1WithReached1.step Table.v5 sendAgainPoisonRec) with
                     mem := (laneAtEpoch1WithReached1.step Table.v5 sendAgainPoisonRec).mem ++ [(1, goodPol)] }
    llAfter.answer Table.v5 laterValidRec = .core (.judged (.refused .backed)) := by
  decide

/-! ### Case 3: Law 44 (`maxChain = 8`) is reset to 0 across parent → child -/

private def chainId (k : Nat) : Id := ⟨.picked (.person 1) parentP (100 + k), 0⟩

private def chainItems : List Item :=
  let r : Right := { covers := .part beneathPart, see := true, write := true, give := true }
  let own : Item := { id := chainId 0, kind := .ownership, holder := .person 1,
                      payload := .body .none, place := .fixed }
  let os : Item := { id := ⟨.picked (.person 1) parentP 99, 0⟩, kind := .ownerState,
                     holder := .person 1,
                     payload := .body (.owners { seats := [⟨chainId 0, 1, 1⟩], T := 1 }),
                     slot := some (0, 0), place := .fixed }
  let ln : Item := { id := ⟨.picked (.person 1) parentP 99, 1⟩, kind := .lane,
                     holder := .person 1, payload := .body .none, place := .fixed }
  let lends : List Item := (List.range 8).map (fun i =>
    { id := chainId (i + 1), kind := .lent, holder := .person 2,
      payload := .body (.right r), src := some (chainId i), hangs := true,
      place := .part beneathPart, giver := some (.person 1), lentFrom := some (chainId i),
      root := .person 1 })
  [own, os, ln] ++ lends

private def parentDepth8 : LLine :=
  { id := parentP,
    line := ⟨{ line := .lane parentP, started := chainItems }, []⟩,
    facts := { made := true, parents := [], madeOn := [], level := 1, epoch := 0 } }

private def childUnderDepth8 : LLine :=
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

private def lend9InParent : LRecord :=
  let aid : ActId := .picked (.person 2) parentP 200
  { job := 200,
    act := { id := aid, sender := { who := .person 2, verifier := 1 }, place := .part beneathPart,
             starts := [{ id := ⟨aid, 0⟩, kind := .lent, holder := .person 3,
                          payload := .body (.right { covers := .part beneathPart, see := true, write := true }),
                          src := some (chainId 8), hangs := true }],
             standsOn := [chainId 8] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 2, verifier := 1, person := 2 } },
    reading := { epoch := 0, policy := ⟨0, { ways := [1], signedIn := [1, 2, 3] }⟩, ancestors := [] } }

private def lend9InChild : LRecord :=
  let aid : ActId := .picked (.person 2) childL 201
  { job := 201,
    act := { id := aid, sender := { who := .person 2, verifier := 1 }, place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .lent, holder := .person 3,
                          payload := .body (.right { covers := .part 0, see := true, write := true }),
                          src := some (chainId 8), hangs := true }],
             standsOn := [chainId 8] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 2, verifier := 1, person := 2 } },
    reading := { epoch := 0, policy := ⟨0, { ways := [1], signedIn := [1, 2, 3] }⟩,
                 ancestors := [parentDepth8.view] } }

theorem maxChain_reset_to_zero_across_parent_to_child :
    chainLength parentDepth8.line.state.started (chainId 8) = 8 ∧
    parentDepth8.answer Table.v5 lend9InParent = .core (.judged (.refused .backed)) ∧
    chainLength (childUnderDepth8.judgingState lend9InChild).started (chainId 8) = 0 ∧
    childUnderDepth8.answer Table.v5 lend9InChild = .core (.judged .taken) := by
  decide

/-! ### Case 4: Sole owner of parent `P` cannot give herself `makerPart` or make a child lane under `P` -/

private def parentSoleOwner : LLine :=
  (Sys.run Table.v5 Sys.init
    [ .writeCopy parentP ⟨0, pol⟩,
      .arrive 0 makePJob, .begin 0 0, .readPolicy 0 ⟨0, pol⟩, .land 0, .judge parentP ]).lanes parentP

private def ownerSelfGiveMakerRec : LRecord :=
  let a0 : ActId := .picked (.person 1) parentP 0
  let aid : ActId := .picked (.person 1) parentP 50
  { job := 50,
    act := { id := aid, sender := { who := .person 1, verifier := 1 }, place := .part makerPart,
             starts := [{ id := ⟨aid, 0⟩, kind := .given, holder := .person 1,
                          payload := .body (.right { covers := .part makerPart, write := true }),
                          src := some ⟨a0, 0⟩ }],
             standsOn := [⟨a0, 0⟩] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [] } }

private def ownerMakesChildUnderOwnParent : LRecord :=
  let aid : ActId := .picked (.person 1) childL 51
  { job := 51,
    act := { id := aid, sender := { who := .person 1, verifier := 1 }, place := .fixed,
             starts :=
               [ { id := ⟨aid, 0⟩, kind := .ownership, holder := .person 1, payload := .body .none },
                 { id := ⟨aid, 1⟩, kind := .ownerState, holder := .person 1,
                   payload := .body (.owners { seats := [⟨⟨aid, 0⟩, 1, 1⟩], T := 1 }),
                   slot := some (0, 0) },
                 { id := ⟨aid, 2⟩, kind := .lane, holder := .person 1, payload := .body .none } ] },
    op := .make [parentP],
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [parentSoleOwner.view] } }

theorem sole_parent_owner_cannot_make_child_or_self_give_maker :
    parentSoleOwner.view.makers = [] ∧
    parentSoleOwner.answer Table.v5 ownerSelfGiveMakerRec = .core (.judged (.refused .backed)) ∧
    (LLine.empty childL).answer Table.v5 ownerMakesChildUnderOwnParent = .core (.judged (.refused .policy)) := by
  decide

end Lanes.SCheck.B11
