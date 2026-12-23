import Lanes.SBreak.Common

/-!
# Break 12: "Arrives after" vs "Read after", repeated Stage-1 visits, diamond duplication, and root policy lag

Checks four mismatches around Brief S's timing and DAG bullets:

1. **Theorem 4 in the machine proves "arrives after" (needing `M2`) where Rule 6
   of the page states "read after" (needing no `M2`):**
   An act `k` that **arrived before** the cut (`pre.jobOf k = some j`) and
   **read `P` after** the cut does not satisfy `thm4_no_act_arriving_after_a_cut`'s
   hypothesis `hnew`, even though Rule 6 covers it.
2. **A repeated visit in Stage 1 defeats a post-cut reading (`Model.lean:226`):**
   Rule 3 says Stage 1 "visits each ancestor once", which `Ev.visit` does not
   enforce (`A-report.md`, line 234). Under `Along M1` and `Along M2`, when job
   `k` visits `P` before the cut (`e₁`) and visits `P` again *after* the cut
   (`e₂`), `walk` picks `e₁` via `List.find?` and **takes the act on the cut
   grant `x`** (`ll.acceptedOn Table.v5 r x` is `True`!) despite holding the
   post-cut `M1` reading `e₂` — while `levelOf` (`Model.lean:383`) reads *all*
   entries of `anc`, disagreeing with `walk`.
3. **Diamond DAG with one visit per ancestor duplicates `G` in `inForce`:**
   Even when `G` is visited **once** (Rule 3) in a diamond `L -> [P1, P2] -> G`,
   `walk` outputs `G` twice in `inForce`, injecting duplicate item ids into
   `(ll.judgingState r).started` so `(ll.judgingState r).sound = false`!
4. **Refutation of `A-assumptions.md` lines 69-71 ("arrives after" is FALSE for
   a cut at the root policy, even under `M1 + M2 + M6 + M9`):**
   Because Stage 1 reads the task's local policy copy (`σ.copy L`), an act that
   **arrives after** the root policy revokes a sign-in way is still `.taken`
   under `M1 ∧ M2 ∧ M6 ∧ M9` while the task's copy lags behind the root; only
   "policy read at or after the cut" holds.
-/

namespace Lanes.SBreak.B12

open Machine Lanes Lanes.SBreak

def P : LaneId := 1
def L : LaneId := 2

def makeP := mkMakeAct P 1 (.person 1) 1
def ownP : Id := ⟨makeP.1, 0⟩
def selfMakerP := mkLendRightAct P 2 (.person 1) makerPart (.person 1) ownP [ownP] true true false
def giveBobP := mkGiveRightAct P 3 (.person 1) beneathPart (.person 2) ownP [ownP] true true false
def grantX : Id := ⟨giveBobP.1, 0⟩
def cutXInP := mkEndAct P 4 (.person 1) (.part beneathPart) grantX [ownP]

def makeL := mkMakeAct L 1 (.person 1) 1
def bobWriteOnX := mkRowWriteAct L 2 (.person 2) 0 grantX [grantX] (0, 0) 88

/-! ## 12a & 12b. Arriving before the cut + double visit under `M1` & `M2` accepts cut `grantX` -/

def preDoubleVisit : List Ev :=
  let e1 : List Ev :=
    [ .writeCopy P (basePolReading 0),
      .writeCopy L (basePolReading 0),
      .arrive 1 (mkJob P makeP.2 (.make [])),
      .begin 1 0, .readPolicy 1 (basePolReading 0), .land 1, .judge P,
      .arrive 2 (mkJob P selfMakerP.2),
      .begin 2 0, .readPolicy 2 (basePolReading 0), .land 2, .judge P,
      .arrive 3 (mkJob P giveBobP.2),
      .begin 3 0, .readPolicy 3 (basePolReading 0), .land 3, .judge P ]
  let vPBefore := ((Sys.run Table.v5 Sys.init e1).lanes P).view
  let e2 : List Ev :=
    [ .arrive 4 (mkJob L makeL.2 (.make [P])),
      .begin 4 0, .visit 4 vPBefore, .readPolicy 4 (basePolReading 0), .land 4, .judge L,
      -- Job 5 arrives BEFORE the cut and visits P once before the cut:
      .arrive 5 (mkJob L bobWriteOnX.2),
      .begin 5 0, .visit 5 vPBefore,
      -- Now P cuts grantX:
      .arrive 6 (mkJob P cutXInP.2),
      .begin 6 0, .readPolicy 6 (basePolReading 0), .land 6, .judge P ]
  e1 ++ e2

def postDoubleVisit : List Ev :=
  let vPAfter := ((Sys.run Table.v5 Sys.init preDoubleVisit).lanes P).view
  [ -- Job 5 visits P AGAIN after the cut (`vPAfter.pos = 4`, `grantX` ended!), then lands:
    .visit 5 vPAfter, .readPolicy 5 (basePolReading 0), .land 5, .judge L ]

theorem doubleVisit_meets_M1_and_M2 :
    Along M1 Table.v5 Sys.init (preDoubleVisit ++ postDoubleVisit) ∧
    Along M2 Table.v5 Sys.init (preDoubleVisit ++ postDoubleVisit) :=
  ⟨alongM1_of_bool Table.v5 Sys.init (preDoubleVisit ++ postDoubleVisit) (by decide),
   alongM2_of_bool Table.v5 Sys.init (preDoubleVisit ++ postDoubleVisit) (by decide)⟩

/-- Under `Along M1` and `Along M2`:
1. `thm4_no_act_arriving_after_a_cut`'s hypothesis `hnew` (`pre.jobOf 5 = none`)
   fails whenever an act arrived before the cut (even if it only read `P` after
   the cut);
2. Here job 5 took a post-cut `M1` reading `e₂` (`e₂.pos = 4`, `grantX ∈ P.ended`)
   after an earlier visit `e₁`, and `Model.lean` **still accepts job 5 on `grantX`**
   (`llBefore.acceptedOn Table.v5 r5 grantX` is `True`!) because `walk` picks `e₁`! -/
theorem post_cut_second_visit_still_accepted_on_cut_grant :
    let sPre := Sys.run Table.v5 Sys.init preDoubleVisit
    let σ := Sys.run Table.v5 Sys.init (preDoubleVisit ++ postDoubleVisit)
    let llBefore := (LLine.empty L).run Table.v5 ((σ.log L).take 1)
    let r5 := mkRecord 5 bobWriteOnX.2 .none 0
      [ ((Sys.run Table.v5 Sys.init (preDoubleVisit.take 20)).lanes P).view,
        (sPre.lanes P).view ]
    grantX ∈ (sPre.lanes P).line.state.ended ∧
    (sPre.jobOf 5).isSome = true ∧
    (σ.log L)[1]? = some r5 ∧
    (∃ e ∈ r5.reading.ancestors, e.lane = P ∧ 4 ≤ e.pos ∧ e.grants = []) ∧
    llBefore.acceptedOn Table.v5 r5 grantX := by
  refine ⟨by decide, by decide, by decide, by decide, ?_⟩
  exact ⟨by decide, by decide, by decide⟩

/-! ## 12c. Diamond DAG with ONE visit per ancestor duplicates `G` in `inForce` and breaks `State.sound` -/

theorem diamond_single_visit_duplicates_grant_and_breaks_sound :
    let G : LaneId := 1
    let P1 : LaneId := 2
    let P2 : LaneId := 3
    let LD : LaneId := 4
    let g : Grant := { id := grantX, holder := .person 2, see := true, write := true }
    let eG : AncReading :=
      { lane := G, pos := 1, made := true, closed := false, dropped := [],
        level := 1, parents := [], cap := none, grants := [g], makers := [] }
    let eP1 : AncReading :=
      { lane := P1, pos := 1, made := true, closed := false, dropped := [],
        level := 2, parents := [G], cap := none, grants := [],
        makers := [(⟨.picked (.person 1) P1 1, 0⟩, .person 1, 1)] }
    let eP2 : AncReading :=
      { lane := P2, pos := 1, made := true, closed := false, dropped := [],
        level := 2, parents := [G], cap := none, grants := [],
        makers := [(⟨.picked (.person 1) P2 1, 0⟩, .person 1, 1)] }
    -- Each ancestor visited ONCE (`[eP1, eP2, eG]`):
    let rMake := mkRecord 1 (mkMakeAct LD 1 (.person 1) 1).2 (.make [P1, P2]) 0 [eP1, eP2, eG]
    let llD := (LLine.empty LD).step Table.v5 rMake
    let rRow := mkRecord 2 (mkRowWriteAct LD 2 (.person 2) 0 grantX [grantX]).2 .none 0 [eP1, eP2, eG]
    ((llD.inForce rRow).map (fun es => es.map (·.lane))) = some [P1, G, P2, G] ∧
    (llD.grantsFor rRow).length = 2 ∧
    (llD.judgingState rRow).sound = false := by
  decide

/-! ## 12d. "Arrives after" is FALSE for a root policy cut even under `M1 + M2 + M6 + M9` -/

/-- **M6:** The policy copy written on a lane's task never goes backwards. -/
def M6 (σ : Sys) : Ev → Prop
  | .writeCopy L p => (σ.copy L).pos ≤ p.pos
  | _ => True

/-- **M9:** Every policy copy at version `n` equals the root's policy `rootLog[n]`. -/
def M9 (rootLog : Nat → Policy) (_σ : Sys) : Ev → Prop
  | .writeCopy _ p => p.values = rootLog p.pos
  | _ => True

def rootPolicyAt : Nat → Policy
  | 0 => { ways := [7], signedIn := [1, 2] }   -- version 0: verifier 7 is live
  | _ => { ways := [], signedIn := [1, 2] }    -- version 1+: verifier 7 is REVOKED!

/-- Even when root policy version `1` (revoking verifier `7`) is already written
on another lane's task in `preRootCut` (so the cut at the root has already
happened!), job `2` **arriving after** `preRootCut` on lane `L = 2` (whose task
copy is still at version `0`) satisfies `M1`, `M2`, `M6` and `M9` and **is
still `.taken`** — refuting `A-assumptions.md` lines 69-71! -/
theorem root_policy_cut_arriving_after_still_taken_under_M1_M2_M6_M9 :
    let preRoot : List Ev :=
      [ .writeCopy L ( { pos := 0, values := rootPolicyAt 0 } ),
        -- Root policy version 1 (verifier 7 revoked!) is already live and copied to task 1:
        .writeCopy 1 ( { pos := 1, values := rootPolicyAt 1 } ) ]
    let postRoot : List Ev :=
      [ -- Job 1 arrives on L AFTER root version 1 exists, through revoked verifier 7:
        .arrive 1 (mkJob L (mkMakeAct L 1 (.person 1) 1).2 (.make [])),
        .begin 1 0,
        .readPolicy 1 ( { pos := 0, values := rootPolicyAt 0 } ),
        .land 1,
        .judge L ]
    let allEvs := preRoot ++ postRoot
    Along M1 Table.v5 Sys.init allEvs ∧
    Along M2 Table.v5 Sys.init allEvs ∧
    Along M6 Table.v5 Sys.init allEvs ∧
    Along (M9 rootPolicyAt) Table.v5 Sys.init allEvs ∧
    (Sys.run Table.v5 Sys.init preRoot).jobOf 1 = none ∧
    (((Sys.run Table.v5 Sys.init allEvs).lanes L).line.record.map (·.verdict)) = [.taken] := by
  refine ⟨alongM1_of_bool Table.v5 Sys.init _ (by decide),
          alongM2_of_bool Table.v5 Sys.init _ (by decide),
          ?_, ?_, by decide, by decide⟩
  · simp [Along, M6, Sys.exec, Sys.init, upd, L]
  · simp [Along, M9, rootPolicyAt]

end Lanes.SBreak.B12
