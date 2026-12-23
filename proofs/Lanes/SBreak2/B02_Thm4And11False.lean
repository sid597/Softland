import Lanes

/-!
# Break B02: `thm4_cut_holds`, `thm4_no_act_arriving_after_a_cut`, and `thm11_the_makers_standing_ends_with_its_right` are ALL THREE FALSE

`proofs/Lanes/Statements.lean` states:
- `thm4_cut_holds` (lines 118–129)
- `thm4_no_act_arriving_after_a_cut` (lines 137–153)
- `thm11_the_makers_standing_ends_with_its_right` (lines 365–377)

None of the three requires `P` to be an ancestor of the lane (nor
`ll.facts.madeOn ≠ []`), and neither `M1` nor `M2` constrains `Ev.writeCopy`
(`A-assumptions.md` line 134 states that `M9` is used by no statement).

When lane `L = 2` (`2 ≠ P = 1`) is a flat draft lane made by agent `⟨1, 1⟩`
(`madeOn = []`), `LLine.policyFor` (Model.lean line 606) leaves `Policy.makers`
intact from the task's `PolicyReading`, so `judge9` feeds `Policy.makers` into
`draftPairs` (`outside`). If `copy 2` lists `(x, .agent ⟨1, 1⟩, 1)` where
`x.act.lane? = some 1` and `x` never stands at lane `1`, an act arriving at
lane `2` after `pre` with `standsOn = [x]` and `src = some x` has
`x ∈ standingOf ...` and is `.taken` (`answer = .core (.judged .taken)`),
refuting all three theorems in `Statements.lean`.
-/

namespace Lanes.SBreak2.B02

open Machine Lanes

def P : LaneId := 1
def L : LaneId := 2
def ag : AgentId := ⟨1, 1⟩

def cutId : Id := ⟨.picked (.person 1) P 0, 0⟩

def polWithMaker : PolicyReading :=
  { pos := 1
    values := {
      ways := [1]
      signedIn := [1]
      makers := [(cutId, .agent ag, 1)]
    } }

def agSignedIn : SignedIn :=
  { who := .agent ag, verifier := 1, person := 1, pick := some 1 }

def makeActId : ActId := .picked (.agent ag) L 0

def makeDraftAct : Act :=
  { id := makeActId
    sender := { who := .agent ag, verifier := 1 }
    place := .fixed
    starts := [
      { id := ⟨makeActId, 0⟩, kind := .ownership, holder := .person 1,
        payload := .body .none },
      { id := ⟨makeActId, 1⟩, kind := .ownerState, holder := .agent ag,
        slot := some (0, 0),
        payload := .body (.owners {
          seats := [{ id := ⟨makeActId, 0⟩, person := 1, weight := 1 }],
          T := 1, signatures := false }) },
      { id := ⟨makeActId, 2⟩, kind := .lane, holder := .agent ag,
        payload := .body .none }
    ] }

def makeDraftJob : Job :=
  { lane := L
    door := .fast
    act := makeDraftAct
    op := .make []
    stamps := { actId := makeActId, signedIn := agSignedIn } }

def pre : List Ev :=
  [ .writeCopy L polWithMaker,
    .arrive 0 makeDraftJob,
    .begin 0 0,
    .readPolicy 0 polWithMaker,
    .land 0,
    .judge L ]

def writeActId : ActId := .picked (.agent ag) L 1

def writeDraftAct : Act :=
  { id := writeActId
    sender := { who := .agent ag, verifier := 1 }
    place := .part 0
    starts := [
      { id := ⟨writeActId, 0⟩, kind := .row, holder := .agent ag,
        slot := some (0, 0), src := some cutId,
        payload := .body (.row (.value 42) none) }
    ]
    standsOn := [cutId] }

def writeDraftJob : Job :=
  { lane := L
    door := .fast
    act := writeDraftAct
    op := .none
    stamps := { actId := writeActId, signedIn := agSignedIn } }

def post : List Ev :=
  [ .arrive 1 writeDraftJob,
    .begin 1 0,
    .readPolicy 1 polWithMaker,
    .land 1,
    .judge L ]

def writeRecord : LRecord :=
  { job := 1
    act := writeDraftAct
    op := .none
    stamps := { actId := writeActId, signedIn := agSignedIn }
    reading := { epoch := 0, policy := polWithMaker, ancestors := [] } }

theorem trace_M1 : Along M1 Table.v5 Sys.init (pre ++ post) := by
  refine ⟨trivial, trivial, ?_, ?_, trivial, trivial,
          trivial, ?_, ?_, trivial, trivial, trivial⟩
  · intro j hj; injection hj with hj'; subst hj'; rfl
  · intro j hj; injection hj with hj'; subst hj'; rfl
  · intro j hj; injection hj with hj'; subst hj'; rfl
  · intro j hj; injection hj with hj'; subst hj'; rfl

theorem trace_M2 : Along M2 Table.v5 Sys.init (pre ++ post) := by
  refine ⟨trivial, trivial, rfl, rfl, trivial, trivial,
          trivial, rfl, rfl, trivial, trivial, trivial⟩

theorem cut_along_post :
    ∀ i ≤ post.length,
      stands ((Sys.run Table.v5 Sys.init (pre ++ post.take i)).lanes P).line.state.started
        ((Sys.run Table.v5 Sys.init (pre ++ post.take i)).lanes P).line.state.ended cutId = false := by
  intro i hi
  match i with
  | 0 | 1 | 2 | 3 | 4 | 5 => rfl
  | n + 6 => simp [post] at hi

/-- Refutation of the exact statement of `Lanes.thm4_no_act_arriving_after_a_cut`. -/
theorem not_thm4_no_act_arriving_after_a_cut :
    ¬ (∀ (pre post : List Ev) (P : LaneId) (x : Id),
        Along M1 Table.v5 Sys.init (pre ++ post) →
        Along M2 Table.v5 Sys.init (pre ++ post) →
        (∀ i ≤ post.length,
          stands ((Sys.run Table.v5 Sys.init (pre ++ post.take i)).lanes P).line.state.started
            ((Sys.run Table.v5 Sys.init (pre ++ post.take i)).lanes P).line.state.ended x = false) →
        x.act.lane? = some P →
        ∀ (k : Nat) (j : Job),
          (Sys.run Table.v5 Sys.init pre).jobOf k = none →
          (Sys.run Table.v5 Sys.init (pre ++ post)).jobOf k = some j →
          j.lane ≠ P →
          ∀ (i : Nat) (r : LRecord),
            i < (Sys.run Table.v5 Sys.init (pre ++ post)).done j.lane →
            ((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane)[i]? = some r →
            r.job = k →
            x ∈ standingOf (((LLine.empty j.lane).run Table.v5
                (((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane).take i)).judgingState r)
              r.coreAct →
            ((LLine.empty j.lane).run Table.v5
                (((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane).take i)).answer Table.v5 r ≠
              .core (.judged .taken)) := by
  intro h
  have hne := h pre post P cutId trace_M1 trace_M2 cut_along_post rfl 1 writeDraftJob
    rfl rfl (by decide) 1 writeRecord (by decide) rfl rfl (by decide)
  exact hne (by decide)

def llAfterPre : LLine := (Sys.run Table.v5 Sys.init pre).lanes L

/-- Refutation of the exact statement of `Lanes.thm4_cut_holds`. -/
theorem not_thm4_cut_holds :
    ¬ (∀ (ll : LLine) (r : LRecord) (P : LaneId) (logP : List LRecord) (x : Id) (n : Nat),
        (∀ m, n ≤ m →
          stands ((LLine.empty P).run Table.v5 (logP.take m)).line.state.started
            ((LLine.empty P).run Table.v5 (logP.take m)).line.state.ended x = false) →
        (∀ e ∈ r.reading.ancestors, e.lane = P →
          n ≤ e.pos ∧ e = ((LLine.empty P).run Table.v5 (logP.take e.pos)).viewFor r.act.standsOn) →
        (∀ e ∈ r.reading.ancestors, e.lane ≠ P → ∀ it ∈ e.items, it.id ≠ x) →
        find ll.line.state.started x = none →
        x ∈ standingOf (ll.judgingState r) r.coreAct →
        ll.answer Table.v5 r ≠ .core (.judged .taken)) := by
  intro h
  have hne := h llAfterPre writeRecord P [] cutId 0
    (fun m _ => by cases m <;> rfl)
    (fun e he => by cases he)
    (fun e he => by cases he)
    rfl
    (by decide)
  exact hne (by decide)

def llWithMadeWith : LLine :=
  { llAfterPre with facts := { llAfterPre.facts with madeWith := [cutId] } }

/-- Refutation of the exact statement of `Lanes.thm11_the_makers_standing_ends_with_its_right`. -/
theorem not_thm11_the_makers_standing_ends_with_its_right :
    ¬ (∀ (ll : LLine) (r : LRecord) (P : LaneId) (logP : List LRecord) (m : Id) (n : Nat),
        m ∈ ll.facts.madeWith →
        (∀ k, n ≤ k →
          stands ((LLine.empty P).run Table.v5 (logP.take k)).line.state.started
            ((LLine.empty P).run Table.v5 (logP.take k)).line.state.ended m = false) →
        (∀ e ∈ r.reading.ancestors, e.lane = P →
          n ≤ e.pos ∧ e = ((LLine.empty P).run Table.v5 (logP.take e.pos)).viewFor r.act.standsOn) →
        (∀ e ∈ r.reading.ancestors, e.lane ≠ P → ∀ it ∈ e.items, it.id ≠ m) →
        find ll.line.state.started m = none →
        m ∈ standingOf (ll.judgingState r) r.coreAct →
        ll.answer Table.v5 r ≠ .core (.judged .taken)) := by
  intro h
  have hne := h llWithMadeWith writeRecord P [] cutId 0
    (by decide)
    (fun k _ => by cases k <;> rfl)
    (fun e he => by cases he)
    (fun e he => by cases he)
    rfl
    (by decide)
  exact hne (by decide)

end Lanes.SBreak2.B02
