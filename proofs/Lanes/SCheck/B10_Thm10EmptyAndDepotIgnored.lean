import Lanes.Statements

/-!
# Guard B10: `thm10_the_door_does_not_matter` is empty (holds for ANY judge),
and `:depot` is never enforced (Rule 10)

`proposal/LANES-UNDER-LANES.md` Rule 10:
> "`:depot` picks the door. One judge and one set of six tables. A record does
> not depend on the door it came by."

1. **Empty theorem:** `Job.door` is never read anywhere in `Sys.exec`,
   `Sys.recordOf`, or `LLine.step`. Replacing `LLine.step` by an *arbitrary*
   function `stepFn : LLine → LRecord → LLine` makes `thm10` still hold!
2. **`:depot` is dead data:** Even when a lane's `facts.depot` is set to `.slow`,
   the machine happily lands and takes an arrival whose `Job.door = .fast`!
-/

namespace Lanes.SCheck.B10

open Machine Lanes

/-! ### Part 1: `thm10` holds for ANY arbitrary `stepFn` (whatever the judge does) -/

def execWith (stepFn : LLine → LRecord → LLine) (σ : Sys) : Ev → Sys
  | .arrive k j => if (σ.jobOf k).isSome then σ else { σ with jobs := σ.jobs ++ [(k, j)] }
  | .begin k e => σ.setPending k { epoch := some e }
  | .visit k x =>
    let p := σ.pendingOf k
    σ.setPending k { p with ancestors := p.ancestors ++ [x] }
  | .readPolicy k pr =>
    let p := σ.pendingOf k
    σ.setPending k { p with policy := some pr }
  | .land k =>
    match σ.jobOf k, σ.recordOf k with
    | some j, some r => { σ with log := upd σ.log j.lane (σ.log j.lane ++ [r]) }
    | _, _ => σ
  | .judge L =>
    match (σ.log L)[σ.done L]? with
    | some r => { σ with done := upd σ.done L (σ.done L + 1),
                         lanes := upd σ.lanes L (stepFn (σ.lanes L) r) }
    | none => σ
  | .writeCopy L p => { σ with copy := upd σ.copy L p }

def runWith (stepFn : LLine → LRecord → LLine) (σ : Sys) (evs : List Ev) : Sys :=
  evs.foldl (execWith stepFn) σ

/-- Two `Sys` states agree on everything except `Job.door`. -/
private def SameExceptDoor (σ₁ σ₂ : Sys) : Prop :=
  σ₁.jobs.map (fun x => (x.1, { x.2 with door := .fast })) =
    σ₂.jobs.map (fun x => (x.1, { x.2 with door := .fast })) ∧
  σ₁.stage1 = σ₂.stage1 ∧
  σ₁.log = σ₂.log ∧
  σ₁.done = σ₂.done ∧
  σ₁.lanes = σ₂.lanes ∧
  σ₁.copy = σ₂.copy

private theorem find_job_same {js₁ js₂ : List (Nat × Job)} {k : Nat}
    (h : js₁.map (fun x => (x.1, { x.2 with door := .fast })) =
         js₂.map (fun x => (x.1, { x.2 with door := .fast }))) :
    (js₁.find? (·.1 == k)).map (fun x => { x.2 with door := .fast }) =
    (js₂.find? (·.1 == k)).map (fun x => { x.2 with door := .fast }) := by
  induction js₁ generalizing js₂ with
  | nil =>
    cases js₂ with
    | nil => rfl
    | cons _ _ => cases h
  | cons a as ih =>
    cases js₂ with
    | nil => cases h
    | cons b bs =>
      simp only [List.map_cons, List.cons.injEq] at h
      obtain ⟨hab, htl⟩ := h
      have hk : a.1 = b.1 := by injection hab
      have hjb : { a.2 with door := .fast } = { b.2 with door := .fast } := by injection hab
      simp only [List.find?_cons, hk]
      cases b.1 == k
      · exact ih htl
      · simp [hjb]

private theorem jobOf_same {σ₁ σ₂ : Sys} (h : SameExceptDoor σ₁ σ₂) (k : Nat) :
    (σ₁.jobOf k).map (fun j => { j with door := .fast }) =
    (σ₂.jobOf k).map (fun j => { j with door := .fast }) := by
  unfold Sys.jobOf
  rw [Option.map_map, Option.map_map]
  exact find_job_same h.1

private theorem recordOf_same {σ₁ σ₂ : Sys} (h : SameExceptDoor σ₁ σ₂) (k : Nat) :
    σ₁.recordOf k = σ₂.recordOf k := by
  have hj := jobOf_same h k
  unfold Sys.recordOf Sys.pendingOf
  rw [h.2.1]
  cases h1 : σ₁.jobOf k <;> cases h2 : σ₂.jobOf k
  · rfl
  · simp [h1, h2] at hj
  · simp [h1, h2] at hj
  · rename_i j1 j2
    simp [h1, h2] at hj
    obtain ⟨_, hact, hop, hst, hsig⟩ := hj
    cases ((σ₂.stage1.find? (·.1 == k)).map (·.2)).getD {} with
    | mk e pr anc =>
      cases e <;> cases pr <;> simp [hact, hop, hst, hsig]

private theorem sameExceptDoor_exec (stepFn : LLine → LRecord → LLine) (f : Nat → Door)
    {σ₁ σ₂ : Sys} (h : SameExceptDoor σ₁ σ₂) (ev : Ev) :
    SameExceptDoor (execWith stepFn σ₁ (ev.viaDoor f)) (execWith stepFn σ₂ ev) := by
  cases ev with
  | arrive k j =>
    have hj := jobOf_same h k
    have hsome : (σ₁.jobOf k).isSome = (σ₂.jobOf k).isSome := by
      cases h1 : σ₁.jobOf k <;> cases h2 : σ₂.jobOf k <;> simp [h1, h2] at hj ⊢
    simp only [Ev.viaDoor, execWith, hsome]
    split
    · exact h
    · refine ⟨?_, h.2.1, h.2.2.1, h.2.2.2.1, h.2.2.2.2.1, h.2.2.2.2.2⟩
      simp [h.1]
  | begin k e =>
    exact ⟨h.1, by simp [Ev.viaDoor, execWith, Sys.setPending, h.2.1],
           h.2.2.1, h.2.2.2.1, h.2.2.2.2.1, h.2.2.2.2.2⟩
  | visit k x =>
    exact ⟨h.1, by simp [Ev.viaDoor, execWith, Sys.setPending, Sys.pendingOf, h.2.1],
           h.2.2.1, h.2.2.2.1, h.2.2.2.2.1, h.2.2.2.2.2⟩
  | readPolicy k pr =>
    exact ⟨h.1, by simp [Ev.viaDoor, execWith, Sys.setPending, Sys.pendingOf, h.2.1],
           h.2.2.1, h.2.2.2.1, h.2.2.2.2.1, h.2.2.2.2.2⟩
  | land k =>
    have hj := jobOf_same h k
    have hr := recordOf_same h k
    simp only [Ev.viaDoor, execWith, hr]
    cases h1 : σ₁.jobOf k <;> cases h2 : σ₂.jobOf k
    · exact h
    · simp [h1, h2] at hj
    · simp [h1, h2] at hj
    · rename_i j1 j2
      simp [h1, h2] at hj
      have hlane : j1.lane = j2.lane := hj.1
      cases σ₂.recordOf k with
      | none => exact h
      | some r =>
        exact ⟨h.1, h.2.1, by dsimp only; rw [hlane, h.2.2.1],
               h.2.2.2.1, h.2.2.2.2.1, h.2.2.2.2.2⟩
  | judge L =>
    simp only [Ev.viaDoor, execWith, h.2.2.1, h.2.2.2.1]
    cases (σ₂.log L)[σ₂.done L]? with
    | none => exact h
    | some r =>
      dsimp only
      exact ⟨h.1, h.2.1, rfl, rfl, by rw [h.2.2.2.2.1], h.2.2.2.2.2⟩
  | writeCopy L p =>
    exact ⟨h.1, h.2.1, h.2.2.1, h.2.2.2.1, h.2.2.2.2.1,
           by simp [Ev.viaDoor, execWith, h.2.2.2.2.2]⟩

private theorem sameExceptDoor_run (stepFn : LLine → LRecord → LLine) (f : Nat → Door) :
    ∀ (evs : List Ev) {σ₁ σ₂ : Sys}, SameExceptDoor σ₁ σ₂ →
      SameExceptDoor (runWith stepFn σ₁ (evs.map (Ev.viaDoor f))) (runWith stepFn σ₂ evs)
  | [], _, _, h => h
  | e :: es, _, _, h => sameExceptDoor_run stepFn f es (sameExceptDoor_exec stepFn f h e)

/-- `thm10_the_door_does_not_matter` holds for *any* arbitrary `stepFn`
(even a broken judge), proving the theorem says nothing about the judge. -/
theorem thm10_holds_for_any_judge (stepFn : LLine → LRecord → LLine)
    (evs : List Ev) (f : Nat → Door) :
    (runWith stepFn Sys.init (evs.map (Ev.viaDoor f))).log = (runWith stepFn Sys.init evs).log ∧
    (runWith stepFn Sys.init (evs.map (Ev.viaDoor f))).done = (runWith stepFn Sys.init evs).done ∧
    (runWith stepFn Sys.init (evs.map (Ev.viaDoor f))).lanes = (runWith stepFn Sys.init evs).lanes := by
  have h := sameExceptDoor_run stepFn f evs (σ₁ := Sys.init) (σ₂ := Sys.init)
    ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩
  exact ⟨h.2.2.1, h.2.2.2.1, h.2.2.2.2.1⟩

/-! ### Part 2: `:depot` does NOT pick the door (wrong-door arrival still lands and is taken) -/

private def laneL : LaneId := 10
private def pol : Policy := { ways := [1], signedIn := [1] }

private def makeJob : Job :=
  let aid : ActId := .picked (.person 1) laneL 0
  { lane := laneL, door := .fast,
    act := { id := aid,
             sender := { who := .person 1, verifier := 1 },
             place := .fixed,
             starts :=
               [ { id := ⟨aid, 0⟩, kind := .ownership, holder := .person 1,
                   payload := .body .none },
                 { id := ⟨aid, 1⟩, kind := .ownerState, holder := .person 1,
                   payload := .body (.owners { seats := [⟨⟨aid, 0⟩, 1, 1⟩], T := 1 }),
                   slot := some (0, 0) },
                 { id := ⟨aid, 2⟩, kind := .lane, holder := .person 1,
                   payload := .body .none } ] },
    op := .make [],
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } } }

private def setSlowJob : Job :=
  let a0 : ActId := .picked (.person 1) laneL 0
  let aid : ActId := .picked (.person 1) laneL 1
  { lane := laneL, door := .fast,
    act := { id := aid,
             sender := { who := .person 1, verifier := 1 },
             place := .fixed,
             starts := [{ id := ⟨aid, 0⟩, kind := .here, holder := .person 1,
                          payload := .body .none }],
             standsOn := [⟨a0, 0⟩] },
    op := .setDepot .slow,
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } } }

private def wrongDoorFastJob : Job :=
  let a0 : ActId := .picked (.person 1) laneL 0
  let aid : ActId := .picked (.person 1) laneL 2
  { lane := laneL, door := .fast,
    act := { id := aid,
             sender := { who := .person 1, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .person 1,
                          payload := .body (.row (.value 77)), slot := some (0, 0),
                          src := some ⟨a0, 0⟩ }],
             standsOn := [⟨a0, 0⟩] },
    op := .none,
    stamps := { actId := aid, signedIn := { who := .person 1, verifier := 1, person := 1 } } }

private def evsWrongDoor : List Ev :=
  [ .writeCopy laneL ⟨0, pol⟩,
    .arrive 0 makeJob, .begin 0 0, .readPolicy 0 ⟨0, pol⟩, .land 0, .judge laneL,
    .arrive 1 setSlowJob, .begin 1 0, .readPolicy 1 ⟨0, pol⟩, .land 1, .judge laneL,
    -- Lane's depot is now `.slow`, yet `wrongDoorFastJob` arrives on `.fast` and is TAKEN!
    .arrive 2 wrongDoorFastJob, .begin 2 0, .readPolicy 2 ⟨0, pol⟩, .land 2, .judge laneL ]

theorem depot_setting_never_enforced_on_arrival :
    let σ := Sys.run Table.v5 Sys.init evsWrongDoor
    (σ.lanes laneL).facts.depot = .slow ∧
    wrongDoorFastJob.door = .fast ∧
    (σ.lanes laneL).line.verdicts = [.taken, .taken, .taken] := by
  decide

end Lanes.SCheck.B10
