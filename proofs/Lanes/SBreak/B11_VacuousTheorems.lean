import Lanes.SBreak.Common

/-!
# Break 11: Empty and vacuous theorems in `Flat.lean` and `Statements.lean`

Checks three instances of Brief S's emptiness criterion ("its hypotheses can
never hold, or its conclusion holds whatever the judge does"):

1. **`flat_run` / `flat_run_empty` (`Flat.lean`, lines 201-221):**
   On a 2-act flat log `[rMake, rLend]` where person 1 makes a flat lane and
   then lends a permission to her agent `⟨1, 1⟩` at the same root policy point
   `pos = 0`, `FlatLog` holds and both acts are `.taken`, yet
   **`∀ B : BaseRecord, ¬ AgreesAlong Table.v5 B (LLine.empty 1) [rMake, rLend]`**
   — the hypothesis `AgreesAlong` is unsatisfiable whenever two acts at one
   policy version name different agent sets!
2. **`thm4_cut_holds` / `thm4_no_act_arriving_after_a_cut` for rights to make
   lanes (`Statements.lean`, lines 78-115; `A-report.md`, item 13, line 217):**
   `A-report.md` claims Theorem 4 states Rule 6 for "the end of a permission or
   a right to make lanes at the parent". In fact, for any `makerPart` right `m`
   of an ancestor, `¬ ll.acceptedOn Table.v5 r m` holds **even when `m` is live
   and `r` is accepted by standing on `m`**, and holds whatever verdict the
   judge returns, because `makerRights` are never placed in `ll.judgingState`.
3. **`thm10_the_door_does_not_matter` (`Statements.lean`, lines 261-265) and
   Rule 10 (`:depot` picks the door):**
   `Job.door` is never read in `Sys.exec`, so Theorem 10 holds for **any**
   arbitrary fake step function `fakeStep : LLine → LRecord → LLine`; and a lane
   whose `facts.depot = .slow` still accepts jobs sent through `.fast` (violating
   Rule 10: "`:depot` picks the door").
-/

namespace Lanes.SBreak.B11

open Machine Lanes Lanes.SBreak

/-! ## 11a. `AgreesAlong` in `flat_run` / `flat_run_empty` is unsatisfiable on a 2-act flat log -/

def LFlat : LaneId := 1
def makeFlat := mkMakeAct LFlat 1 (.person 1) 1
def ownFlat : Id := ⟨makeFlat.1, 0⟩
def lendToAgentFlat :=
  mkLendRightAct LFlat 2 (.person 1) 0 (.agent ⟨1, 1⟩) ownFlat [ownFlat] true true false

def rFlat1 : LRecord := mkRecord 1 makeFlat.2 (.make []) 0 [] (basePolReading 0)
def rFlat2 : LRecord := mkRecord 2 lendToAgentFlat.2 .none 0 [] (basePolReading 0)

theorem flat_log_valid_and_taken_yet_AgreesAlong_impossible :
    FlatLog (LLine.empty LFlat) [rFlat1, rFlat2] ∧
    (((LLine.empty LFlat).run Table.v5 [rFlat1, rFlat2]).line.record.map (·.verdict)) =
      [.taken, .taken] ∧
    ∀ B : BaseRecord, ¬ AgreesAlong Table.v5 B (LLine.empty LFlat) [rFlat1, rFlat2] := by
  refine ⟨?_, by decide, ?_⟩
  · refine ⟨rfl, rfl, ?_⟩
    intro r hr
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr
    rcases hr with rfl | rfl
    · exact ⟨Or.inr rfl, rfl⟩
    · exact ⟨Or.inl rfl, rfl⟩
  · intro B hAg
    have h1 : ((LLine.empty LFlat).baseFor rFlat1).at 0 = B.at 0 := hAg.2.1
    have h2 : (((LLine.empty LFlat).step Table.v5 rFlat1).baseFor rFlat2).at 0 = B.at 0 :=
      hAg.2.2.2.1
    have hEq :
        (((LLine.empty LFlat).baseFor rFlat1).at 0).agents =
        ((((LLine.empty LFlat).step Table.v5 rFlat1).baseFor rFlat2).at 0).agents := by
      rw [h1, h2]
    revert hEq
    decide

/-! ## 11b. Theorem 4's `¬ ll.acceptedOn` is vacuous on every maker right (live or cut) -/

/-- Whatever answer a judge returns (even `.core (.judged .taken)`!), `acceptedOn`
is always `False` for any id `m` outside `ll.line.state.started` and `e.grants`
— which includes *every* right to make lanes! -/
theorem not_acceptedOn_holds_whatever_the_judge_does
    (t : Table) (ll : LLine) (r : LRecord) (m : Id)
    (hNotInL : find ll.line.state.started m = none)
    (hNotGrant : ∀ e ∈ r.reading.ancestors, ∀ g ∈ e.grants, g.id ≠ m) :
    ¬ ll.acceptedOn t r m := by
  intro ⟨_, hStands, _⟩
  unfold stands at hStands
  have hFindNone : find (ll.judgingState r).started m = none := by
    unfold LLine.judgingState inject find
    rw [List.find?_append]
    have h1 : ll.line.state.started.find? (fun it => it.id == m) = none := hNotInL
    rw [h1, Option.none_or]
    unfold LLine.grantsFor
    cases r.coreAct.place with
    | part n =>
      cases hIn : ll.inForce r with
      | none => rfl
      | some es =>
        apply List.find?_eq_none.mpr
        intro it hit
        simp only [List.mem_flatMap, List.mem_map] at hit
        obtain ⟨e, heEs, g, hg, rfl⟩ := hit
        have walk_mem : ∀ (anc : List AncReading) (fuel : Nat) (c : LaneId) (ps : List LaneId)
            (out : List AncReading),
            walk anc fuel c ps = some out → ∀ x ∈ out, x ∈ anc := by
          intro anc fuel
          induction fuel with
          | zero =>
            intro c ps out hw x hx
            unfold walk at hw
            split at hw <;> simp_all
          | succ f ih =>
            intro c ps out hw x hx
            unfold walk at hw
            have hfold : ∀ (qs : List LaneId) (init : Option (List AncReading)),
                (∀ z, init = some z → ∀ y ∈ z, y ∈ anc) →
                qs.foldl (fun acc p => acc.bind (fun xs =>
                  match anc.find? (·.lane == p) with
                  | none => none
                  | some e' =>
                    if e'.dropped.contains c then some xs
                    else (walk anc f p e'.parents).map (fun ys => xs ++ e' :: ys))) init = some out →
                ∀ y ∈ out, y ∈ anc := by
              intro qs
              induction qs with
              | nil =>
                intro init hinit hres y hy
                exact hinit out hres y hy
              | cons q qs' ihq =>
                intro init hinit hres y hy
                simp only [List.foldl] at hres
                apply ihq _ _ hres y hy
                intro z hz w hw'
                cases init with
                | none => simp at hz
                | some xs =>
                  simp only [Option.bind] at hz
                  cases hfind : anc.find? (·.lane == q) with
                  | none => simp [hfind] at hz
                  | some e' =>
                    simp only [hfind] at hz
                    split at hz
                    · injection hz with hz'
                      subst hz'
                      exact hinit xs rfl w hw'
                    · simp only [Option.map_eq_some_iff] at hz
                      obtain ⟨ys, hwalk, rfl⟩ := hz
                      simp only [List.mem_append, List.mem_cons] at hw'
                      rcases hw' with hw1 | rfl | hw2
                      · exact hinit xs rfl w hw1
                      · exact List.mem_of_find?_eq_some hfind
                      · exact ih q e'.parents ys hwalk w hw2
            apply hfold ps (some []) (by intro z hz y hy; injection hz with hz'; subst hz'; simp at hy) hw x hx
        have heAnc : e ∈ r.reading.ancestors := by
          unfold LLine.inForce at hIn
          split at hIn
          · injection hIn with hNil; subst hNil; simp at heEs
          · exact walk_mem _ _ _ _ es hIn e heEs
        have hne := hNotGrant e heAnc g hg
        simp [Grant.toItem, hne]
    | _ => rfl
  simp [hFindNone] at hStands

/-- Concrete live witness: `agent1` writes a row in `L` standing ONLY on its
**live** maker right `mId` in `P`; the judge **takes** the act (`answer = .taken`),
yet `¬ ll.acceptedOn Table.v5 rWrite mId` still holds! -/
theorem live_maker_right_act_is_taken_yet_not_acceptedOn :
    let P : LaneId := 1
    let L : LaneId := 2
    let agent1 : Party := .agent ⟨1, 1⟩
    let makeP := mkMakeAct P 1 (.person 1) 1
    let ownP : Id := ⟨makeP.1, 0⟩
    let lendM := mkLendRightAct P 2 (.person 1) makerPart agent1 ownP [ownP] true true false
    let mId : Id := ⟨lendM.1, 0⟩
    let llP := ((LLine.empty P).step Table.v5 (mkRecord 1 makeP.2 (.make []))).step
                 Table.v5 (mkRecord 2 lendM.2)
    let makeL := mkMakeAct L 1 agent1 1
    let llL := (LLine.empty L).step Table.v5 (mkRecord 3 makeL.2 (.make [P]) 0 [llP.view])
    let writeAct := mkRowWriteAct L 2 agent1 0 mId [mId] (0, 0) 7
    let rWrite := mkRecord 4 writeAct.2 .none 0 [llP.view]
    mId ∈ rWrite.coreAct.standsOn ∧
    llL.answer Table.v5 rWrite = .core (.judged .taken) ∧
    ¬ llL.acceptedOn Table.v5 rWrite mId := by
  unfold LLine.acceptedOn
  decide

/-! ## 11c. Theorem 10 holds for ANY fake judge, and `:depot` never picks the door -/

def execWithFakeJudge (fakeStep : LLine → LRecord → LLine) (σ : Sys) : Ev → Sys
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
                         lanes := upd σ.lanes L (fakeStep (σ.lanes L) r) }
    | none => σ
  | .writeCopy L p => { σ with copy := upd σ.copy L p }

def runWithFakeJudge (fakeStep : LLine → LRecord → LLine) (σ : Sys) (es : List Ev) : Sys :=
  es.foldl (execWithFakeJudge fakeStep) σ

def SameIgnoringDoor (σ₁ σ₂ : Sys) : Prop :=
  (σ₁.jobs.map (fun (k, j) => (k, { j with door := .fast }))) =
    (σ₂.jobs.map (fun (k, j) => (k, { j with door := .fast }))) ∧
  σ₁.stage1 = σ₂.stage1 ∧
  σ₁.log = σ₂.log ∧
  σ₁.done = σ₂.done ∧
  σ₁.lanes = σ₂.lanes ∧
  σ₁.copy = σ₂.copy

theorem jobOf_ignoring_door {σ₁ σ₂ : Sys} (h : SameIgnoringDoor σ₁ σ₂) (k : Nat) :
    (σ₁.jobOf k).map (fun j => { j with door := .fast }) =
    (σ₂.jobOf k).map (fun j => { j with door := .fast }) := by
  have hj := h.1
  unfold Sys.jobOf
  have aux : ∀ (xs ys : List (Nat × Job)),
      xs.map (fun (k', j) => (k', { j with door := .fast })) =
      ys.map (fun (k', j) => (k', { j with door := .fast })) →
      ((xs.find? (·.1 == k)).map (·.2)).map (fun j => { j with door := .fast }) =
      ((ys.find? (·.1 == k)).map (·.2)).map (fun j => { j with door := .fast }) := by
    intro xs
    induction xs with
    | nil =>
      intro ys hmap
      cases ys <;> simp_all
    | cons x xs' ih =>
      intro ys hmap
      cases ys with
      | nil => simp at hmap
      | cons y ys' =>
        simp only [List.map] at hmap
        injection hmap with hxy hrest
        injection hxy with hk hj'
        simp only [List.find?, hk]
        split
        · simp [hj']
        · exact ih ys' hrest
  exact aux σ₁.jobs σ₂.jobs hj

/-- Theorem 10's exact conclusion holds for **any arbitrary `fakeStep`**
(even `fun ll _ => LLine.empty ll.id`, which wipes the lane on every record!),
proving that Theorem 10 tests nothing of the judge. -/
theorem thm10_holds_for_every_fake_judge
    (fakeStep : LLine → LRecord → LLine) (evs : List Ev) (f : Nat → Lanes.Door) :
    (runWithFakeJudge fakeStep Sys.init (evs.map (Ev.viaDoor f))).log =
      (runWithFakeJudge fakeStep Sys.init evs).log ∧
    (runWithFakeJudge fakeStep Sys.init (evs.map (Ev.viaDoor f))).done =
      (runWithFakeJudge fakeStep Sys.init evs).done ∧
    (runWithFakeJudge fakeStep Sys.init (evs.map (Ev.viaDoor f))).lanes =
      (runWithFakeJudge fakeStep Sys.init evs).lanes := by
  have step_inv : ∀ (σ₁ σ₂ : Sys) (e : Ev),
      SameIgnoringDoor σ₁ σ₂ →
      SameIgnoringDoor (execWithFakeJudge fakeStep σ₁ (Ev.viaDoor f e))
                       (execWithFakeJudge fakeStep σ₂ e) := by
    intro σ₁ σ₂ e h
    have hjOpt := jobOf_ignoring_door h
    obtain ⟨hjobs, hst, hlog, hdone, hlanes, hcopy⟩ := h
    cases e with
    | arrive k j =>
      simp only [Ev.viaDoor, execWithFakeJudge]
      have hSome : (σ₁.jobOf k).isSome = (σ₂.jobOf k).isSome := by
        have hk := hjOpt k
        cases h1 : σ₁.jobOf k <;> cases h2 : σ₂.jobOf k
        · rfl
        · rw [h1, h2] at hk; simp at hk
        · rw [h1, h2] at hk; simp at hk
        · rfl
      rw [hSome]
      split
      · exact ⟨hjobs, hst, hlog, hdone, hlanes, hcopy⟩
      · refine ⟨?_, hst, hlog, hdone, hlanes, hcopy⟩
        simp [List.map_append, hjobs]
    | begin k ep =>
      exact ⟨hjobs, by simp [Ev.viaDoor, execWithFakeJudge, Sys.setPending, hst], hlog, hdone, hlanes, hcopy⟩
    | visit k x =>
      exact ⟨hjobs, by simp [Ev.viaDoor, execWithFakeJudge, Sys.setPending, Sys.pendingOf, hst], hlog, hdone, hlanes, hcopy⟩
    | readPolicy k p =>
      exact ⟨hjobs, by simp [Ev.viaDoor, execWithFakeJudge, Sys.setPending, Sys.pendingOf, hst], hlog, hdone, hlanes, hcopy⟩
    | land k =>
      have hrec : σ₁.recordOf k = σ₂.recordOf k := by
        have hpend : σ₁.pendingOf k = σ₂.pendingOf k := by
          unfold Sys.pendingOf; rw [hst]
        unfold Sys.recordOf
        rw [hpend]
        have hk := hjOpt k
        cases h1 : σ₁.jobOf k <;> cases h2 : σ₂.jobOf k
        · rfl
        · rw [h1, h2] at hk; simp at hk
        · rw [h1, h2] at hk; simp at hk
        · rename_i j1 j2
          rw [h1, h2] at hk
          simp only [Option.map_some, Option.some.injEq] at hk
          injection hk with hlane _ hact hop hstamps hsig
          cases (σ₂.pendingOf k).epoch <;>
          cases (σ₂.pendingOf k).policy <;>
          simp [hact, hop, hstamps, hsig]
      simp only [Ev.viaDoor, execWithFakeJudge, hrec]
      have hk := hjOpt k
      cases h1 : σ₁.jobOf k <;> cases h2 : σ₂.jobOf k
      · exact ⟨hjobs, hst, hlog, hdone, hlanes, hcopy⟩
      · rw [h1, h2] at hk; simp at hk
      · rw [h1, h2] at hk; simp at hk
      · rename_i j1 j2
        rw [h1, h2] at hk
        simp only [Option.map_some, Option.some.injEq] at hk
        injection hk with hlane _ _ _ _ _
        cases σ₂.recordOf k with
        | none => exact ⟨hjobs, hst, hlog, hdone, hlanes, hcopy⟩
        | some r =>
          refine ⟨hjobs, hst, ?_, hdone, hlanes, hcopy⟩
          simp [hlane, hlog]
    | judge L =>
      simp only [Ev.viaDoor, execWithFakeJudge, hlog, hdone, hlanes]
      cases (σ₂.log L)[σ₂.done L]? with
      | none => exact ⟨hjobs, hst, hlog, hdone, hlanes, hcopy⟩
      | some r => exact ⟨hjobs, hst, rfl, rfl, rfl, hcopy⟩
    | writeCopy L p =>
      exact ⟨hjobs, hst, hlog, hdone, hlanes, by simp [Ev.viaDoor, execWithFakeJudge, hcopy]⟩
  have fold_inv : ∀ (es : List Ev) (σ₁ σ₂ : Sys),
      SameIgnoringDoor σ₁ σ₂ →
      SameIgnoringDoor (runWithFakeJudge fakeStep σ₁ (es.map (Ev.viaDoor f)))
                       (runWithFakeJudge fakeStep σ₂ es) := by
    intro es
    induction es with
    | nil => intro σ₁ σ₂ h; exact h
    | cons e rest ih =>
      intro σ₁ σ₂ h
      exact ih _ _ (step_inv σ₁ σ₂ e h)
  have hInit : SameIgnoringDoor Sys.init Sys.init := ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩
  have hFinal := fold_inv evs Sys.init Sys.init hInit
  exact ⟨hFinal.2.2.1, hFinal.2.2.2.1, hFinal.2.2.2.2.1⟩

/-- Rule 10 says "`:depot` picks the door", yet in `Model.lean` a lane whose
`facts.depot` is set to `.slow` still accepts and takes arrivals sent through
`.fast`! -/
theorem depot_setting_does_not_pick_door :
    let L : LaneId := 1
    let makeL := mkMakeAct L 1 (.person 1) 1
    let ownL : Id := ⟨makeL.1, 0⟩
    let setSlow := mkHereAct L 2 1 ownL
    let fastWrite := mkRowWriteAct L 3 (.person 1) 0 ownL [ownL] (0, 0) 9
    let evs : List Ev :=
      [ .writeCopy L (basePolReading 0),
        .arrive 1 (mkJob L makeL.2 (.make []) .fast),
        .begin 1 0, .readPolicy 1 (basePolReading 0), .land 1, .judge L,
        .arrive 2 (mkJob L setSlow.2 (.setDepot .slow) .fast),
        .begin 2 0, .readPolicy 2 (basePolReading 0), .land 2, .judge L,
        -- Now L.facts.depot == .slow, yet arrival 3 arrives on .fast and is TAKEN!
        .arrive 3 (mkJob L fastWrite.2 .none .fast),
        .begin 3 0, .readPolicy 3 (basePolReading 0), .land 3, .judge L ]
    let σ := Sys.run Table.v5 Sys.init evs
    (σ.lanes L).facts.depot = .slow ∧
    (σ.jobOf 3).map (·.door) = some .fast ∧
    ((σ.lanes L).line.record.map (·.verdict)) = [.taken, .taken, .taken] := by
  decide

end Lanes.SBreak.B11
