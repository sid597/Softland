import Lanes

/-!
# Break B04: Cross-lane lend chains are completely unusable under `M1`

`proposal/LANES-UNDER-LANES.md` (line 69) specifies that an ancestor reading's
`:items` holds:
"the standing items that live there: those the act names, and those that what
it names hangs on."

In `proofs/Lanes/Model.lean` (line 858), `M1` instead defines an ancestor visit
as `(σ.lanes x.lane).viewFor j.act.standsOn`. `itemsFor` only walks `ancestors`
inside `x.lane` starting from items in `x.lane` whose ids appear directly in
`j.act.standsOn`.

Consequently, whenever a permission `y` lent in child lane `L` hangs on an
ancestor permission `x` in parent `P` (either a `[:beneath]` permission under
Rule 5, or the maker's right under Rule 8 lent to a sub-agent under Rule 9):
- if the borrower in `L` omits `x.id` from `standsOn`, `M1` reads `[]` at `P`
  (because `y.id` lives in `L`, not `P`), so `x` is missing and `stands` fails;
- if the borrower includes `x.id` in `standsOn`, `liveWith` (Law 59) refuses the
  act because `x.holder` is the lender, not the borrower.

Thus, for **every** `standsOn : List Id`, any act by the borrower using `y` is
refused under `M1`.
-/

namespace Lanes.SBreak2.B04

open Machine Lanes

def P : LaneId := 1
def L : LaneId := 2
def bobAgent : AgentId := ⟨2, 1⟩

def pol : PolicyReading :=
  { pos := 1, values := { ways := [1], signedIn := [1, 2] } }

def aliceSign : SignedIn := { who := .person 1, verifier := 1, person := 1 }
def bobSign : SignedIn := { who := .person 2, verifier := 1, person := 2 }
def bobAgSign : SignedIn := { who := .agent bobAgent, verifier := 1, person := 2, pick := some 1 }

-- 1. Alice makes parent lane P = 1.
def actMakePId : ActId := .picked (.person 1) P 0
def ownPId : Id := ⟨actMakePId, 0⟩

def jobMakeP : Job :=
  { lane := P, door := .fast, op := .make []
    stamps := { actId := actMakePId, signedIn := aliceSign }
    act := {
      id := actMakePId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      starts := [
        { id := ownPId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := ⟨actMakePId, 1⟩, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownPId, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨actMakePId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

-- 2. Alice gives Bob a `[:beneath]` permission `x` in P.
def actGiveXId : ActId := .picked (.person 1) P 1
def xId : Id := ⟨actGiveXId, 0⟩

def jobGiveX : Job :=
  { lane := P, door := .fast, op := .none
    stamps := { actId := actGiveXId, signedIn := aliceSign }
    act := {
      id := actGiveXId, sender := { who := .person 1, verifier := 1 }, place := .part beneathPart
      standsOn := [ownPId]
      starts := [
        { id := xId, kind := .given, holder := .person 2, src := some ownPId,
          payload := .body (.right { covers := .part beneathPart, see := true, write := true }) }
      ]
    } }

-- 3. Alice makes child lane L = 2 under [P].
def actMakeLId : ActId := .picked (.person 1) L 0
def ownLId : Id := ⟨actMakeLId, 0⟩

def jobMakeL : Job :=
  { lane := L, door := .fast, op := .make [P]
    stamps := { actId := actMakeLId, signedIn := aliceSign }
    act := {
      id := actMakeLId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownPId]
      starts := [
        { id := ownLId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := ⟨actMakeLId, 1⟩, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownLId, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨actMakeLId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

-- 4. In child lane L, Bob lends `y` on `.part 0` from `x` to Bob's agent ⟨2, 1⟩.
def actLendYId : ActId := .picked (.person 2) L 0
def yId : Id := ⟨actLendYId, 0⟩

def jobLendY : Job :=
  { lane := L, door := .fast, op := .none
    stamps := { actId := actLendYId, signedIn := bobSign }
    act := {
      id := actLendYId, sender := { who := .person 2, verifier := 1 }, place := .part 0
      standsOn := [xId]
      starts := [
        { id := yId, kind := .lent, holder := .agent bobAgent, hangs := true, src := some xId,
          payload := .body (.right { covers := .part 0, see := true, write := true }) }
      ]
    } }

def σ0 : Sys := Sys.init
def σ1 : Sys := Sys.run Table.v5 σ0
  [ .writeCopy P pol, .writeCopy L pol,
    .arrive 0 jobMakeP, .begin 0 0, .readPolicy 0 pol, .land 0, .judge P,
    .arrive 1 jobGiveX, .begin 1 0, .readPolicy 1 pol, .land 1, .judge P ]
def σ2 : Sys := Sys.run Table.v5 σ1
  [ .arrive 2 jobMakeL, .begin 2 0, .visit 2 ((σ1.lanes P).viewFor [ownPId]),
    .readPolicy 2 pol, .land 2, .judge L ]
def σ3 : Sys := Sys.run Table.v5 σ2
  [ .arrive 3 jobLendY, .begin 3 1, .visit 3 ((σ2.lanes P).viewFor [xId]),
    .readPolicy 3 pol, .land 3, .judge L ]

/-- Bob's lend `y` in child lane `L` is taken under M1 + M2. -/
theorem lend_y_is_taken :
    (find (σ3.lanes L).line.state.started yId).isSome = true ∧
    ((σ3.lanes L).line.record.getLast?.map (·.verdict)) = some .taken := by
  decide

-- 5. Bob's agent ⟨2, 1⟩ now tries to write a row on `.part 0` of `L` using `y`,
--    with ANY `standsOn` list, under an M1 reading of parent `P`.
def actWriteId : ActId := .picked (.agent bobAgent) L 1

def writeStart0 : Start :=
  { id := ⟨actWriteId, 0⟩, kind := .row, holder := .agent bobAgent,
    slot := some (0, 0), src := some yId,
    payload := .body (.row (.value 99) none) }

def agentWriteRecord (standsOn : List Id) : LRecord :=
  { job := 4
    op := .none
    stamps := { actId := actWriteId, signedIn := bobAgSign }
    act := {
      id := actWriteId, sender := { who := .agent bobAgent, verifier := 1 }, place := .part 0
      standsOn := standsOn
      starts := [writeStart0]
    }
    reading := {
      epoch := (σ3.lanes L).facts.epoch
      policy := pol
      ancestors := [(σ3.lanes P).viewFor standsOn]
    } }

/-- Under the natural `standsOn = [yId]` (Law 59), `M1` fails to read `xId` at `P`
    and refuses the borrower's write with `.live`. -/
theorem refused_when_naming_y :
    (σ3.lanes L).answer Table.v5 (agentWriteRecord [yId]) =
      .core (.judged (.refused .live)) := by
  decide

/-- Even if the borrower adds `xId` to `standsOn` to force `M1` to read `xId`,
    Law 59 (`liveWith`) refuses the act with `.live` because `xId` is Bob's, not the agent's. -/
theorem refused_when_naming_y_and_x :
    (σ3.lanes L).answer Table.v5 (agentWriteRecord [yId, xId]) =
      .core (.judged (.refused .live)) := by
  decide

private theorem answer_taken_imp_judgeL {t : Table} {ll : LLine} {r : LRecord}
    (h : ll.answer t r = .core (.judged .taken)) : ll.judgeL t r = .taken := by
  cases hj : ll.judgeL t r with
  | taken => rfl
  | refused w =>
    exfalso
    revert h
    unfold LLine.answer answerWith
    rw [hj]
    split
    · intro h; cases h
    · split
      · intro h; cases h
      · split
        · intro h; cases h
        · split
          · split <;> (intro h; cases h)
          · split <;> (try split) <;> (try split) <;> (intro h; cases h)

private theorem judge9_taken_imp {t : Table} {base : BaseRecord} {s : State} {a₀ : Act}
    (h : judge9 t base s a₀ = .taken) :
    let a := t.idsOf a₀
    let now := judgingPoint t s a
    let pol := (base.at now.base).atDeploy s
    let si := (base.at (if t.signInAtJudging then now.base else a.stamp.base)).toSignIns.atDeploy s
    let roots := if t.lanesAreMade then draftPairs pol s a else []
    let outside := roots.map (·.1)
    liveWith t.staleInLive a s.started s.ended outside = true ∧
    Backed9 a s.started s.sent s.ended now si t outside roots s.line = true := by
  dsimp only
  constructor
  · cases hx : liveWith t.staleInLive (t.idsOf a₀) s.started s.ended
      ((if t.lanesAreMade then
        draftPairs ((base.at (judgingPoint t s (t.idsOf a₀)).base).atDeploy s) s (t.idsOf a₀)
      else []).map (·.1))
    · exfalso; revert h; unfold judge9; dsimp only; rw [hx]; simp
    · rfl
  · cases hx : Backed9 (t.idsOf a₀) s.started s.sent s.ended (judgingPoint t s (t.idsOf a₀))
      ((base.at (if t.signInAtJudging then (judgingPoint t s (t.idsOf a₀)).base
                 else (t.idsOf a₀).stamp.base)).toSignIns.atDeploy s)
      t
      ((if t.lanesAreMade then
        draftPairs ((base.at (judgingPoint t s (t.idsOf a₀)).base).atDeploy s) s (t.idsOf a₀)
      else []).map (·.1))
      (if t.lanesAreMade then
        draftPairs ((base.at (judgingPoint t s (t.idsOf a₀)).base).atDeploy s) s (t.idsOf a₀)
      else [])
      s.line
    · exfalso
      revert h
      unfold judge9
      dsimp only
      rw [hx]
      simp only [Bool.not_false, ↓reduceIte]
      split <;> split <;> (intro h; cases h)
    · rfl

def canonIds (b1 b2 b3 b4 : Bool) : List Id :=
  (if b1 then [ownPId] else []) ++
  (if b2 then [⟨actMakePId, 1⟩] else []) ++
  (if b3 then [⟨actMakePId, 2⟩] else []) ++
  (if b4 then [xId] else [])

private theorem viewP_canonical (standsOn : List Id) :
    (σ3.lanes P).viewFor standsOn =
      (σ3.lanes P).viewFor
        (canonIds (standsOn.contains ownPId)
                  (standsOn.contains ⟨actMakePId, 1⟩)
                  (standsOn.contains ⟨actMakePId, 2⟩)
                  (standsOn.contains xId)) := by
  have hP : (σ3.lanes P).line.state.started.map (·.id) =
      [ownPId, ⟨actMakePId, 1⟩, ⟨actMakePId, 2⟩, xId] := by decide
  have hnamed :
      (σ3.lanes P).line.state.started.filter (fun it =>
        standsOn.contains it.id &&
          stands (σ3.lanes P).line.state.started (σ3.lanes P).line.state.ended it.id) =
      (σ3.lanes P).line.state.started.filter (fun it =>
        (canonIds (standsOn.contains ownPId)
                  (standsOn.contains ⟨actMakePId, 1⟩)
                  (standsOn.contains ⟨actMakePId, 2⟩)
                  (standsOn.contains xId)).contains it.id &&
          stands (σ3.lanes P).line.state.started (σ3.lanes P).line.state.ended it.id) := by
    apply List.filter_congr
    intro it hit
    have hid : it.id ∈ [ownPId, ⟨actMakePId, 1⟩, ⟨actMakePId, 2⟩, xId] := by
      rw [← hP]; exact List.mem_map_of_mem hit
    generalize hc1 : standsOn.contains ownPId = b1
    generalize hc2 : standsOn.contains ⟨actMakePId, 1⟩ = b2
    generalize hc3 : standsOn.contains ⟨actMakePId, 2⟩ = b3
    generalize hc4 : standsOn.contains xId = b4
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hid
    rcases hid with h1 | h2 | h3 | h4
    · rw [h1, hc1]; cases b1 <;> cases b2 <;> cases b3 <;> cases b4 <;> decide
    · rw [h2, hc2]; cases b1 <;> cases b2 <;> cases b3 <;> cases b4 <;> decide
    · rw [h3, hc3]; cases b1 <;> cases b2 <;> cases b3 <;> cases b4 <;> decide
    · rw [h4, hc4]; cases b1 <;> cases b2 <;> cases b3 <;> cases b4 <;> decide
  unfold LLine.viewFor itemsFor
  dsimp only
  rw [hnamed]

private theorem judgingState_canonical (standsOn : List Id) :
    (σ3.lanes L).judgingState (agentWriteRecord standsOn) =
      (σ3.lanes L).judgingState
        (agentWriteRecord (canonIds (standsOn.contains ownPId)
                                    (standsOn.contains ⟨actMakePId, 1⟩)
                                    (standsOn.contains ⟨actMakePId, 2⟩)
                                    (standsOn.contains xId))) := by
  unfold LLine.judgingState LLine.injected LLine.inForce LLine.parentsFor LRecord.coreAct agentWriteRecord
  dsimp only
  rw [viewP_canonical standsOn]

private theorem draftPairs_agentWrite_empty (b1 b2 b3 b4 : Bool) (polv : Policy) (a : Act)
    (hwho : a.sender.who = .agent bobAgent) :
    draftPairs polv ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 b4))) a = [] := by
  unfold draftPairs
  rw [hwho]
  have hhead : (((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 b4))).started.filter
      (fun it => it.kind == .ownerState)).head? =
      some { id := ⟨actMakeLId, 1⟩, kind := .ownerState, holder := .person 1, slot := some (0, 0),
             payload := .body (.owners { seats := [{ id := ownLId, person := 1, weight := 1 }],
                                         T := 1, signatures := false }),
             place := .fixed, stamp := { base := 1 }, root := .person 1 } := by
    cases b1 <;> cases b2 <;> cases b3 <;> cases b4 <;> decide
  rw [hhead]
  cases ownerState ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 b4))).started with
  | none => rfl
  | some pr => rfl

/-- Universal break: for **every** `standsOn : List Id`, the borrower's row write
    under an `M1` ancestor visit is NEVER taken. -/
theorem cross_lane_lend_never_usable (standsOn : List Id) :
    (σ3.lanes L).answer Table.v5 (agentWriteRecord standsOn) ≠ .core (.judged .taken) := by
  intro htaken
  have hjl := answer_taken_imp_judgeL htaken
  unfold LLine.judgeL at hjl
  cases htr : (σ3.lanes L).treeRefusal Table.v5 (agentWriteRecord standsOn) with
  | some w => rw [htr] at hjl; cases hjl
  | none =>
    rw [htr] at hjl
    have hj9 : judge9 Table.v5 ((σ3.lanes L).baseFor (agentWriteRecord standsOn))
        ((σ3.lanes L).judgingState (agentWriteRecord standsOn))
        (agentWriteRecord standsOn).coreAct = .taken := hjl
    obtain ⟨hlw, hbk⟩ := judge9_taken_imp hj9
    have hwho : (Table.v5.idsOf (agentWriteRecord standsOn).coreAct).sender.who = .agent bobAgent := rfl
    have hso : (Table.v5.idsOf (agentWriteRecord standsOn).coreAct).standsOn = standsOn := rfl
    have hstarts : (Table.v5.idsOf (agentWriteRecord standsOn).coreAct).starts = [writeStart0] := rfl
    have hlm : Table.v5.lanesAreMade = true := rfl
    simp only [hlm, ↓reduceIte, judgingState_canonical standsOn] at hlw hbk
    generalize hc1 : standsOn.contains ownPId = b1 at hlw hbk
    generalize hc2 : standsOn.contains ⟨actMakePId, 1⟩ = b2 at hlw hbk
    generalize hc3 : standsOn.contains ⟨actMakePId, 2⟩ = b3 at hlw hbk
    generalize hc4 : standsOn.contains xId = b4 at hlw hbk
    have hdp := draftPairs_agentWrite_empty b1 b2 b3 b4
      ((((σ3.lanes L).baseFor (agentWriteRecord standsOn)).at
        (judgingPoint Table.v5
          ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 b4)))
          (Table.v5.idsOf (agentWriteRecord standsOn).coreAct)).base).atDeploy
        ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 b4))))
      (Table.v5.idsOf (agentWriteRecord standsOn).coreAct) hwho
    rw [hdp] at hlw hbk
    cases b4
    · -- `b4 = false` (`xId ∉ standsOn`): `stands s'.started s'.ended yId = false`
      have hnostand : stands ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 false))).started
          ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 false))).ended yId = false := by
        cases b1 <;> cases b2 <;> cases b3 <;> decide
      by_cases hy : yId ∈ standsOn
      · unfold liveWith at hlw
        simp only [Bool.and_eq_true] at hlw
        have hall := hlw.1.2
        rw [List.all_eq_true, hso] at hall
        have hyok := hall yId hy
        rw [hnostand, hwho] at hyok
        generalize find ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 false))).started yId = oy at hyok
        cases oy <;> cases hyok
      · unfold Backed9 at hbk
        simp only [Bool.and_eq_true] at hbk
        have hsts := hbk.1.2
        rw [List.all_eq_true, hstarts] at hsts
        have hst0 := hsts writeStart0 (List.Mem.head _)
        have hnone : ((standsOn.filterMap (find ((σ3.lanes L).judgingState
            (agentWriteRecord (canonIds b1 b2 b3 false))).started)).filter
            (fun it => it.heldBy (.agent bobAgent))).find? (fun it => it.id == yId) = none := by
          rw [List.find?_eq_none]
          intro it hit
          simp only [List.mem_filter, List.mem_filterMap] at hit
          obtain ⟨⟨i, hi, hfi⟩, _⟩ := hit
          intro heq
          have hf := List.find?_some hfi
          simp only [beq_iff_eq] at hf heq
          have hid : i = yId := hf.symm.trans heq
          exact hy (hid ▸ hi)
        have hsb_false : startBacked Table.v5 (Table.v5.idsOf (agentWriteRecord standsOn).coreAct)
            ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 false))).started
            ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 false))).sent
            ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 false))).ended
            (judgingPoint Table.v5
              ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 false)))
              (Table.v5.idsOf (agentWriteRecord standsOn).coreAct))
            ((((σ3.lanes L).baseFor (agentWriteRecord standsOn)).at
              (if Table.v5.signInAtJudging then
                (judgingPoint Table.v5
                  ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 false)))
                  (Table.v5.idsOf (agentWriteRecord standsOn).coreAct)).base
              else (Table.v5.idsOf (agentWriteRecord standsOn).coreAct).stamp.base)).toSignIns.atDeploy
              ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 false))))
            writeStart0 [] []
            ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 false))).line = false := by
          unfold startBacked stood
          dsimp only
          rw [hwho, hso]
          have hbind : (writeStart0.src.bind (fun i =>
              ((standsOn.filterMap (find ((σ3.lanes L).judgingState
                (agentWriteRecord (canonIds b1 b2 b3 false))).started)).filter
                (fun it => it.heldBy (.agent bobAgent))).find? (fun it => it.id == i))) = none := hnone
          have hcs : codeStarter Table.v5 writeStart0.kind (Table.v5.entry writeStart0.kind).startedBy = .write := rfl
          have hd : draftNamed (Table.v5.idsOf (agentWriteRecord standsOn).coreAct)
              ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 false))).started [] = [] := rfl
          rw [hbind, hcs, hd]
          simp [writeStart0]
        have hal_false : agentLend Table.v5 (Table.v5.idsOf (agentWriteRecord standsOn).coreAct)
            ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 false))).started
            ((((σ3.lanes L).baseFor (agentWriteRecord standsOn)).at
              (if Table.v5.signInAtJudging then
                (judgingPoint Table.v5
                  ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 false)))
                  (Table.v5.idsOf (agentWriteRecord standsOn).coreAct)).base
              else (Table.v5.idsOf (agentWriteRecord standsOn).coreAct).stamp.base)).toSignIns.atDeploy
              ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 false))))
            writeStart0 = false := rfl
        dsimp only [List.map] at hst0
        rw [hsb_false, hal_false] at hst0
        cases hst0
    · -- `b4 = true` (`xId ∈ standsOn`): `find s'.started xId` has holder `.person 2 ≠ .agent bobAgent`
      have hfind : find ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 true))).started xId =
          some { id := xId, kind := .given, holder := .person 2, src := some ownPId,
                 payload := .body (.right { covers := .part 0, see := true, write := true }),
                 place := .fixed, stamp := { base := 1 }, giver := some (.person 1),
                 givenFrom := some ownPId, root := .person 1 } := by
        cases b1 <;> cases b2 <;> cases b3 <;> decide
      unfold liveWith at hlw
      simp only [Bool.and_eq_true] at hlw
      have hall := hlw.1.2
      rw [List.all_eq_true, hso] at hall
      have hmem : xId ∈ standsOn := List.contains_iff_mem.mp hc4
      have hxok := hall xId hmem
      rw [hfind, hwho] at hxok
      generalize stands ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 true))).started
        ((σ3.lanes L).judgingState (agentWriteRecord (canonIds b1 b2 b3 true))).ended xId = bs at hxok
      revert hxok; cases bs <;> decide

end Lanes.SBreak2.B04
