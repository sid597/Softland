import Lanes.SBreak.Common

/-!
# Break 5: When the lane's epoch has moved, `Model.lean` can still judge the act and burn its id

- **Page:** `proposal/LANES-UNDER-LANES.md`, Rule 4 (lines 90-92: "When the
  lane's epoch has moved, the act is not judged and its id is not used, so the
  same act can be sent again.").
- **Lean:** `proofs/Lanes/Model.lean`, `LLine.answer` (lines 366-381) runs
  `answerWith` *before* `LLine.judgeL`'s epoch check (`r.reading.epoch ≠
  ll.facts.epoch`), and `LLine.step` (lines 403, 415) also mutates `ll.mem` and
  `ll.pos` even on `.sendAgain`. `thm8_an_old_epoch_takes_nothing`
  (`proofs/Lanes/Statements.lean`, lines 221-226) proves less than Rule 4
  because it checks only `state` and `facts`, omitting `line.record` / `held`
  (whether the act was judged and its id used!).
- **Case:** A stored reaction's caused act `r` whose stage 1 ran at `epoch = 0`
  lands out of order (before its cause) after `L` left its parent (`epoch = 1`).
  `answerWith` sees `!l.causeOk` before `judgeL`, judges `r` as `.refused
  .code`, records `r`'s id in `line.record`, and permanently prevents `r` from
  being sent again after its cause lands under `epoch = 1`.
-/

namespace Lanes.SBreak.B05

open Machine Lanes Lanes.SBreak

/-- Rule 4's second sentence as `proposal/LANES-UNDER-LANES.md` states it: when
the lane's epoch has moved (`r.reading.epoch ≠ ll.facts.epoch`) for a fresh act
id, the act is not judged (`record` unchanged) and its id is not used. -/
def PageOldEpochUsesNoId (t : Table) : Prop :=
  ∀ (ll : LLine) (r : LRecord),
    r.reading.epoch ≠ ll.facts.epoch →
    ll.line.held r.coreAct.id = none →
    (ll.step t r).line.record = ll.line.record ∧
    (ll.step t r).line.held r.coreAct.id = none

def P : LaneId := 1
def L : LaneId := 2

def makeP := mkMakeAct P 1 (.person 1) 1
def ownP : Id := ⟨makeP.1, 0⟩
def lendMakerP := mkLendRightAct P 2 (.person 1) makerPart (.person 1) ownP [ownP] true true false

def makeL := mkMakeAct L 1 (.person 1) 1
def ownL : Id := ⟨makeL.1, 0⟩

def lendReactL := mkLendRightAct L 2 (.person 1) 0 (.reaction 5) ownL [ownL] true true false
def reactPermId : Id := ⟨lendReactL.1, 0⟩

def leavePL := mkHereAct L 3 1 ownL

/-- Owner 1's cause write on `.part 0` of `L`. -/
def causeAct := mkRowWriteAct L 4 (.person 1) 0 ownL [ownL] (0, 0) 10

/-- Reaction 5's caused write on `.part 0` of `L`. -/
def reactAct : ActId × Act :=
  let who : Party := .reaction 5
  let aid : ActId := .caused who causeAct.1
  let st : Start :=
    { id := ⟨aid, 0⟩, kind := .row, holder := who,
      payload := .body (.row (.value 20) none),
      slot := some (0, 1), src := some reactPermId, hangs := false }
  (aid, { id := aid, sender := { who := who, verifier := 0 }, place := .part 0,
          starts := [st], standsOn := [reactPermId],
          cause := some { act := causeAct.1, place := some (.part 0), depth := 1 } })

def setupEvs : List Ev :=
  let e1 : List Ev :=
    [ .writeCopy P (basePolReading 0),
      .writeCopy L (basePolReading 0),
      .arrive 1 (mkJob P makeP.2 (.make [])),
      .begin 1 0, .readPolicy 1 (basePolReading 0), .land 1, .judge P,
      .arrive 2 (mkJob P lendMakerP.2),
      .begin 2 0, .readPolicy 2 (basePolReading 0), .land 2, .judge P ]
  let vP := ((Sys.run Table.v5 Sys.init e1).lanes P).view
  let e2 : List Ev :=
    [ .arrive 3 (mkJob L makeL.2 (.make [P])),
      .begin 3 0, .visit 3 vP, .readPolicy 3 (basePolReading 0), .land 3, .judge L,
      .arrive 4 (mkJob L lendReactL.2),
      .begin 4 0, .visit 4 vP, .readPolicy 4 (basePolReading 0), .land 4, .judge L,
      -- L leaves P: L.facts.epoch moves from 0 to 1
      .arrive 5 (mkJob L leavePL.2 (.leave P)),
      .begin 5 0, .readPolicy 5 (basePolReading 0), .land 5, .judge L ]
  e1 ++ e2

/-- Even though `rStale.reading.epoch = 0 ≠ 1 = ll.facts.epoch`, landing
`rStale` before its cause judges it as `.refused .code`, records and burns its
act id, and causes the same act resent at `epoch = 1` (after its cause lands)
to get `.again (.refused .code)` instead of being judged and taken! -/
theorem old_epoch_judges_and_burns_act_id :
    let ll := (Sys.run Table.v5 Sys.init setupEvs).lanes L
    let rStale := mkRecord 6 reactAct.2 .none 0 []
    let rCause := mkRecord 7 causeAct.2 .none 1 []
    let rResent := mkRecord 8 reactAct.2 .none 1 []
    rStale.reading.epoch ≠ ll.facts.epoch ∧
    ll.line.held rStale.coreAct.id = none ∧
    ll.answer Table.v5 rStale = .core (.judged (.refused .code)) ∧
    ((ll.step Table.v5 rStale).line.held rStale.coreAct.id).isSome = true ∧
    -- Without the stale landing, cause + resent at epoch 1 is TAKEN:
    ((ll.step Table.v5 rCause).answer Table.v5 rResent) = .core (.judged .taken) ∧
    -- With the stale landing, the resent act's id was already burned:
    (((ll.step Table.v5 rStale).step Table.v5 rCause).answer Table.v5 rResent) =
      .core (.again (.refused .code)) ∧
    ¬ PageOldEpochUsesNoId Table.v5 := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, ?_⟩
  intro hPage
  let ll := (Sys.run Table.v5 Sys.init setupEvs).lanes L
  let rStale := mkRecord 6 reactAct.2 .none 0 []
  have hrec := (hPage ll rStale (by decide) (by decide)).2
  revert hrec
  decide

end Lanes.SBreak.B05
