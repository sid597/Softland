import Lanes.Statements

/-!
# Guard B06: Stale epoch burns act id and records a judgment (violating Rule 4)

`proposal/LANES-UNDER-LANES.md` Rule 4:
> "When the lane's epoch has moved, the act is not judged and its id is not
> used, so the same act can be sent again."

`Model.lean:352` (`LLine.answer`) calls `answerWith` *before* `LLine.judgeL`
checks `r.reading.epoch ≠ ll.facts.epoch`. When a stored reaction's act lands
with a stale epoch *and* its cause has not landed yet (`!causeOk`), `answerWith`
returns `.core (.judged (.refused .code))` instead of `.sendAgain`, writes it
to `ll.line.record`, and burns its act id so resending the exact same act at
the current epoch (after the cause lands!) returns `.core (.again (.refused .code))`.

Meanwhile `thm8_an_old_epoch_takes_nothing` (`Statements.lean:219`) still holds
for this step — proving `thm8` is weaker than Rule 4.
-/

namespace Lanes.SCheck.B06

open Machine Lanes

private def pol : Policy := { ways := [1], signedIn := [1] }
private def laneL : LaneId := 10
private def rx : Party := .reaction 1

private def ownId : Id := ⟨.picked (.person 1) laneL 0, 0⟩
private def osId : Id := ⟨.picked (.person 1) laneL 0, 1⟩
private def laneItemId : Id := ⟨.picked (.person 1) laneL 0, 2⟩
private def rxPermId : Id := ⟨.picked (.person 1) laneL 1, 0⟩

private def causeActId : ActId := .picked (.person 1) laneL 2
private def rxActId : ActId := .caused rx causeActId

private def laneAtEpoch1 : LLine :=
  { id := laneL,
    line := ⟨{ line := .lane laneL,
               started :=
                 [ { id := ownId, kind := .ownership, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := osId, kind := .ownerState, holder := .person 1,
                     payload := .body (.owners { seats := [⟨ownId, 1, 1⟩], T := 1 }),
                     slot := some (0, 0), place := .fixed },
                   { id := laneItemId, kind := .lane, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := rxPermId, kind := .lent, holder := rx,
                     payload := .body (.right { covers := .part 0, see := true, write := true }),
                     src := some ownId, hangs := true, place := .part 0,
                     giver := some (.person 1), lentFrom := some ownId, root := .person 1 } ] }, []⟩,
    facts := { made := true, parents := [], madeOn := [20], level := 2, epoch := 1 } }

private def rxAct : Act :=
  { id := rxActId,
    sender := { who := rx, verifier := 0 },
    place := .part 0,
    starts := [{ id := ⟨rxActId, 0⟩, kind := .row, holder := rx,
                 payload := .body (.row (.value 7)), slot := some (0, 0),
                 src := some rxPermId }],
    standsOn := [rxPermId],
    cause := some { act := causeActId, place := some (.part 0), depth := 1 } }

private def causeRec : LRecord :=
  { job := 10,
    act := { id := causeActId,
             sender := { who := .person 1, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨causeActId, 0⟩, kind := .row, holder := .person 1,
                          payload := .body (.row (.value 1)), slot := some (0, 1),
                          src := some ownId }],
             standsOn := [ownId] },
    op := .none,
    stamps := { actId := causeActId, signedIn := { who := .person 1, verifier := 1, person := 1 } },
    reading := { epoch := 1, policy := ⟨0, pol⟩, ancestors := [] } }

/-- The reaction act landing with stale `epoch = 0` (lane is at `epoch = 1`) before its cause. -/
private def rxStaleRec : LRecord :=
  { job := 11,
    act := rxAct,
    op := .none,
    stamps := { actId := rxActId, signedIn := { who := rx, verifier := 0, person := 0 } },
    reading := { epoch := 0, policy := ⟨0, pol⟩, ancestors := [] } }

/-- The exact same reaction act resent at fresh `epoch = 1` after its cause has landed. -/
private def rxFreshRec : LRecord :=
  { rxStaleRec with job := 12, reading := { epoch := 1, policy := ⟨0, pol⟩, ancestors := [] } }

/-- If `rxStaleRec` had not been judged (as Rule 4 requires), `rxFreshRec` would be `.taken`
after `causeRec` lands. -/
theorem fresh_alone_is_taken :
    let ll1 := laneAtEpoch1.step Table.v5 causeRec
    ll1.answer Table.v5 rxFreshRec = .core (.judged .taken) := by
  decide

/-- Instead, landing `rxStaleRec` with stale epoch `0 ≠ 1` judges it `.refused .code`,
appends to `record`, and permanently burns `rxActId`, so resending `rxFreshRec`
at epoch `1` after `causeRec` returns `.again (.refused .code)`. Meanwhile,
`thm8_an_old_epoch_takes_nothing`'s conclusion still holds! -/
theorem stale_epoch_burns_id_while_satisfying_thm8 :
    let llAfterStale := laneAtEpoch1.step Table.v5 rxStaleRec
    let llAfterCause := llAfterStale.step Table.v5 causeRec
    rxStaleRec.reading.epoch ≠ laneAtEpoch1.facts.epoch ∧
    -- Model violates Rule 4: not `sendAgain`, record grows, id is used up
    laneAtEpoch1.answer Table.v5 rxStaleRec = .core (.judged (.refused .code)) ∧
    llAfterStale.line.record.length = laneAtEpoch1.line.record.length + 1 ∧
    llAfterCause.answer Table.v5 rxFreshRec = .core (.again (.refused .code)) ∧
    -- Yet `thm8_an_old_epoch_takes_nothing`'s conclusion is still satisfied!
    laneAtEpoch1.answer Table.v5 rxStaleRec ≠ .core (.judged .taken) ∧
    llAfterStale.line.state = laneAtEpoch1.line.state ∧
    llAfterStale.facts = laneAtEpoch1.facts := by
  decide

end Lanes.SCheck.B06
