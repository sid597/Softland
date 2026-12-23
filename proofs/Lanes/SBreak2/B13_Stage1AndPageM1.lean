import Lanes

/-!
# Break B13: Stage 1 in `Sys` violates M3/M7 (half-record landing loses an act), lets a grandchild use a left grandparent's grant, and separates the page's M1 ("read after") from Lean's M1 ("arrives after")

Three trace-level breaks on `Sys`:

1. **Half-record landing under `M1 + M2` permanently loses the act (breaks M3 & M7):**
   `Sys.exec` allows `Ev.land k` before `Ev.visit` visits child `L`'s parent `P`,
   satisfying `Along M1` and `Along M2`. Stage 2 refuses the half-record with
   `.code` and burns the `actId` in `ll.line.record`; when stage 1 completes its
   visit and lands the full record, stage 2 returns `.core (.again (.refused .code))`.
2. **Grandparent leave (`P` leaves `G`) invisible to grandchild `L`'s epoch:**
   In `G -> P -> L`, stage 1 for an act in `L` reads `L.epoch = 1` and visits `P`
   (while `P.parents = [G]`); then `P` leaves `G` (`P.parents = []`, so `G` is no
   longer an ancestor of `L`!); then stage 1 visits `G` and lands at `L`. Under
   `Along M1` and `Along M2`, `L.epoch` never moved from `1`, so `L` **accepts**
   the act on `G`'s `[:beneath]` grant after `P` already left `G`.
3. **Page's M1 vs Lean's M1 separates "arrives after" from "read after":**
   `proposal/LANES-UNDER-LANES.md` M1 (line 125) says only:
   "A read at stage 1 sees only what was kept at that lane."
   Under `M1_page` (seeing a kept prefix `m ≤ done P` of `P`) and `M2`, an act in
   child `L` **arriving after** `P` kept a cut of `[:beneath]` grant `x` can read
   an earlier kept prefix of `P` and be **`.taken`**, refuting
   `thm4_no_act_arriving_after_a_cut` on a genuine parent/child pair `(P, L)`.
-/

namespace Lanes.SBreak2.B13

open Machine Lanes

def G : LaneId := 1
def P : LaneId := 2
def L : LaneId := 3

def pol : PolicyReading :=
  { pos := 1, values := { ways := [1], signedIn := [1, 2] } }

def aliceSign : SignedIn := { who := .person 1, verifier := 1, person := 1 }
def bobSign : SignedIn := { who := .person 2, verifier := 1, person := 2 }

-- Helper making jobs:
def mkGId : ActId := .picked (.person 1) G 0
def ownGId : Id := ⟨mkGId, 0⟩

def jobMakeG : Job :=
  { lane := G, door := .fast, op := .make []
    stamps := { actId := mkGId, signedIn := aliceSign }
    act := {
      id := mkGId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      starts := [
        { id := ownGId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := ⟨mkGId, 1⟩, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownGId, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨mkGId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

def giveXGId : ActId := .picked (.person 1) G 1
def xGId : Id := ⟨giveXGId, 0⟩

def jobGiveXG : Job :=
  { lane := G, door := .fast, op := .none
    stamps := { actId := giveXGId, signedIn := aliceSign }
    act := {
      id := giveXGId, sender := { who := .person 1, verifier := 1 }, place := .part beneathPart
      standsOn := [ownGId]
      starts := [{
        id := xGId, kind := .given, holder := .person 2, src := some ownGId,
        payload := .body (.right { covers := .part beneathPart, see := true, write := true })
      }]
    } }

def mkPId : ActId := .picked (.person 1) P 0
def ownPId : Id := ⟨mkPId, 0⟩
def osPId : Id := ⟨mkPId, 1⟩

def jobMakePUnderG : Job :=
  { lane := P, door := .fast, op := .make [G]
    stamps := { actId := mkPId, signedIn := aliceSign }
    act := {
      id := mkPId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownGId]
      starts := [
        { id := ownPId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := osPId, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownPId, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨mkPId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

def mkLId : ActId := .picked (.person 1) L 0
def ownLId : Id := ⟨mkLId, 0⟩

def jobMakeLUnderP : Job :=
  { lane := L, door := .fast, op := .make [P]
    stamps := { actId := mkLId, signedIn := aliceSign }
    act := {
      id := mkLId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownPId]
      starts := [
        { id := ownLId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := ⟨mkLId, 1⟩, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownLId, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨mkLId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

-- Build `G -> P -> L`:
def σG : Sys := Sys.run Table.v5 Sys.init
  [ .writeCopy G pol, .writeCopy P pol, .writeCopy L pol,
    .arrive 0 jobMakeG, .begin 0 0, .readPolicy 0 pol, .land 0, .judge G,
    .arrive 1 jobGiveXG, .begin 1 0, .readPolicy 1 pol, .land 1, .judge G ]

def σGP : Sys := Sys.run Table.v5 σG
  [ .arrive 2 jobMakePUnderG, .begin 2 0, .visit 2 ((σG.lanes G).viewFor [ownGId]),
    .readPolicy 2 pol, .land 2, .judge P ]

def σGPL : Sys := Sys.run Table.v5 σGP
  [ .arrive 3 jobMakeLUnderP, .begin 3 0,
    .visit 3 ((σGP.lanes P).viewFor [ownPId]),
    .visit 3 ((σGP.lanes G).viewFor [ownPId]),
    .readPolicy 3 pol, .land 3, .judge L ]

/-! ## 1. Half-record landing under `M1 + M2` burns `actId` and loses the act -/

def aliceWriteLId : ActId := .picked (.person 1) L 1
def jobAliceWriteL : Job :=
  { lane := L, door := .fast, op := .none
    stamps := { actId := aliceWriteLId, signedIn := aliceSign }
    act := {
      id := aliceWriteLId, sender := { who := .person 1, verifier := 1 }, place := .part 0
      standsOn := [ownLId]
      starts := [{
        id := ⟨aliceWriteLId, 0⟩, kind := .row, holder := .person 1,
        slot := some (0, 0), src := some ownLId,
        payload := .body (.row (.value 11) none)
      }]
    } }

def halfRecordStep : List Ev :=
  [ .arrive 4 jobAliceWriteL,
    .begin 4 1,
    .readPolicy 4 pol,
    -- Half record lands BEFORE visiting P or G, and stage 2 judges it:
    .land 4, .judge L,
    -- Stage 1 now finishes visiting P and G and lands the full record:
    .visit 4 ((σGPL.lanes P).viewFor [ownLId]),
    .visit 4 ((σGPL.lanes G).viewFor [ownLId]),
    .land 4, .judge L ]

def fullRecordOnlyStep : List Ev :=
  [ .arrive 4 jobAliceWriteL,
    .begin 4 1,
    .visit 4 ((σGPL.lanes P).viewFor [ownLId]),
    .visit 4 ((σGPL.lanes G).viewFor [ownLId]),
    .readPolicy 4 pol,
    .land 4, .judge L ]

theorem halfRecordStep_M1_M2 :
    Along M1 Table.v5 σGPL halfRecordStep ∧ Along M2 Table.v5 σGPL halfRecordStep := by
  constructor
  · refine ⟨trivial, ?_, ?_, trivial, trivial, ?_, ?_, trivial, trivial, trivial⟩
    all_goals (intro j hj; injection hj with hj'; subst hj'; rfl)
  · refine ⟨trivial, rfl, rfl, trivial, trivial, rfl, rfl, trivial, trivial, trivial⟩

theorem half_record_burns_actId_and_loses_act :
    -- With the full record alone, the write is `.taken` and starts the row:
    (find ((Sys.run Table.v5 σGPL fullRecordOnlyStep).lanes L).line.state.started
      ⟨aliceWriteLId, 0⟩).isSome = true ∧
    -- When a half record lands first (still satisfying M1 and M2!), the act is
    -- permanently refused and no row is ever started:
    (find ((Sys.run Table.v5 σGPL halfRecordStep).lanes L).line.state.started
      ⟨aliceWriteLId, 0⟩).isNone = true ∧
    ((((Sys.run Table.v5 σGPL halfRecordStep).lanes L).line.held aliceWriteLId).map (·.verdict)) =
      some (.refused .code) := by
  decide

/-! ## 2. `P` leaves `G`, yet `L`'s epoch stays `1` and `L` accepts `G`'s grant after `P` left `G` -/

def leaveGActId : ActId := .picked (.person 1) P 2
def leaveGSample : Act :=
  { id := leaveGActId, sender := { who := .person 1, verifier := 1 },
    place := .fixed, stamp := { base := 1 }, starts := [opStart (.leave G)] }

def voiceLeaveGId : ActId := .picked (.person 1) P 1
def jobVoiceLeaveG : Job :=
  { lane := P, door := .fast, op := .none
    stamps := { actId := voiceLeaveGId, signedIn := aliceSign }
    act := {
      id := voiceLeaveGId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownPId]
      starts := [{
        id := ⟨voiceLeaveGId, 0⟩, kind := .voice, holder := .person 1,
        hangs := true, src := some ownPId,
        payload := .names (contentOf (Table.v5.idsOf leaveGSample)) (some osPId)
      }]
    } }

def jobPLeaveG : Job :=
  { lane := P, door := .fast, op := .leave G
    stamps := { actId := leaveGActId, signedIn := aliceSign }
    act := {
      id := leaveGActId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [⟨voiceLeaveGId, 0⟩]
    } }

def bobWriteLId : ActId := .picked (.person 2) L 2
def jobBobWriteLFromG : Job :=
  { lane := L, door := .fast, op := .none
    stamps := { actId := bobWriteLId, signedIn := bobSign }
    act := {
      id := bobWriteLId, sender := { who := .person 2, verifier := 1 }, place := .part 0
      standsOn := [xGId]
      starts := [{
        id := ⟨bobWriteLId, 0⟩, kind := .row, holder := .person 2,
        slot := some (0, 0), src := some xGId,
        payload := .body (.row (.value 88) none)
      }]
    } }

def grandparentLeaveInterleaving : List Ev :=
  [ -- Stage 1 of Bob's act in L begins (`L.epoch = 1`) and visits P BEFORE P leaves G:
    .arrive 10 jobBobWriteLFromG,
    .begin 10 1,
    .visit 10 ((σGPL.lanes P).viewFor [xGId]),
    -- Now P voices and executes `.leave G`! G is NO LONGER an ancestor of L!
    .arrive 11 jobVoiceLeaveG, .begin 11 1,
    .visit 11 ((σGPL.lanes G).viewFor []), .readPolicy 11 pol, .land 11, .judge P,
    .arrive 12 jobPLeaveG, .begin 12 1, .readPolicy 12 pol, .land 12, .judge P,
    -- AFTER P has already left G, stage 1 of Bob's act visits G, reads policy, lands, and is judged:
    .visit 10 ((σGPL.lanes G).viewFor [xGId]),
    .readPolicy 10 pol,
    .land 10,
    .judge L ]

theorem grandparentLeave_M1_M2 :
    Along M1 Table.v5 σGPL grandparentLeaveInterleaving ∧
    Along M2 Table.v5 σGPL grandparentLeaveInterleaving := by
  constructor
  · refine ⟨trivial, ?_, ?_,
            trivial, ?_, ?_, ?_, trivial, trivial,
            trivial, ?_, ?_, trivial, trivial,
            ?_, ?_, trivial, trivial, trivial⟩
    all_goals (intro j hj; injection hj with hj'; subst hj'; rfl)
  · refine ⟨trivial, rfl, rfl,
            trivial, rfl, rfl, rfl, trivial, trivial,
            trivial, rfl, rfl, trivial, trivial,
            rfl, rfl, trivial, trivial, trivial⟩

def σAfterPLeftG : Sys := Sys.run Table.v5 σGPL grandparentLeaveInterleaving

theorem grandchild_takes_left_grandparents_grant :
    -- `P` has no parents (`[P]` is `L`'s only parent, so `G` is no longer an ancestor of `L`!):
    (σAfterPLeftG.lanes P).facts.parents = [] ∧
    (σAfterPLeftG.lanes L).facts.parents = [P] ∧
    -- Yet `L`'s epoch never changed from `1`, and Bob's write in `L` using `G`'s grant `xGId` WAS TAKEN!
    (σAfterPLeftG.lanes L).facts.epoch = 1 ∧
    (((σAfterPLeftG.lanes L).line.held bobWriteLId).map (·.verdict)) = some .taken := by
  decide

/-! ## 3. Page's M1 ("sees only what was kept at that lane") vs Lean's M1 ("at the moment it reads") -/

/-- `proposal/LANES-UNDER-LANES.md` M1 (line 125):
    "A read at stage 1 sees only what was kept at that lane" — i.e., a prefix
    `m ≤ σ.done x.lane` of what stage 2 of `x.lane` has kept (without Lean's
    added instantaneous-latest requirement `m = σ.done x.lane`). -/
def M1_page (t : Table) (σ : Sys) : Ev → Prop
  | .visit k x => ∀ j, σ.jobOf k = some j →
      ∃ m ≤ σ.done x.lane,
        x = ((LLine.empty x.lane).run t ((σ.log x.lane).take m)).viewFor j.act.standsOn
  | .begin k e => ∀ j, σ.jobOf k = some j → e = (σ.lanes j.lane).facts.epoch
  | .readPolicy k p => ∀ j, σ.jobOf k = some j → p = σ.copy j.lane
  | _ => True

-- Starting from `σGP` (where `G` holds `xGId` and `P` is a child of `G`),
-- Alice ends `xGId` in `G` (`done G = 3`), and AFTER that cut is kept at `G`,
-- Bob's write arrives at child `P` and reads `G`'s kept prefix `m = 2 ≤ done G = 3`:
def endXGId : ActId := .picked (.person 1) G 2
def jobEndXG : Job :=
  { lane := G, door := .fast, op := .none
    stamps := { actId := endXGId, signedIn := aliceSign }
    act := {
      id := endXGId, sender := { who := .person 1, verifier := 1 }, place := .part beneathPart
      standsOn := [ownGId], ends := [xGId]
    } }

def preCutFromGP : List Ev :=
  [ .arrive 3 jobEndXG, .begin 3 0, .readPolicy 3 pol, .land 3, .judge G ]

def σAfterCut : Sys := Sys.run Table.v5 σGP preCutFromGP

def bobWritePId : ActId := .picked (.person 2) P 3
def jobBobWriteP : Job :=
  { lane := P, door := .fast, op := .none
    stamps := { actId := bobWritePId, signedIn := bobSign }
    act := {
      id := bobWritePId, sender := { who := .person 2, verifier := 1 }, place := .part 0
      standsOn := [xGId]
      starts := [{
        id := ⟨bobWritePId, 0⟩, kind := .row, holder := .person 2,
        slot := some (0, 0), src := some xGId,
        payload := .body (.row (.value 55) none)
      }]
    } }

def ancG_prefix2 : AncReading := (σG.lanes G).viewFor [xGId]

def postAfterCut : List Ev :=
  [ .arrive 4 jobBobWriteP,
    .begin 4 1,
    .visit 4 ancG_prefix2, -- prefix m = 2 ≤ 3 of G's log!
    .readPolicy 4 pol,
    .land 4,
    .judge P ]

theorem pageM1_post_holds :
    Along (M1_page Table.v5) Table.v5 σAfterCut postAfterCut ∧
    Along M2 Table.v5 σAfterCut postAfterCut := by
  constructor
  · refine ⟨trivial, ?_, ?_, ?_, trivial, trivial, trivial⟩
    · intro j hj; injection hj with hj'; subst hj'; rfl
    · intro j hj; injection hj with hj'; subst hj'
      exact ⟨2, by decide, by decide⟩
    · intro j hj; injection hj with hj'; subst hj'; rfl
  · refine ⟨trivial, rfl, rfl, rfl, trivial, trivial, trivial⟩

theorem arrives_after_cut_still_taken_under_page_M1 :
    -- `xGId` is already cut at `G` at `σAfterCut` and throughout `postAfterCut`:
    (∀ i ≤ postAfterCut.length,
      stands ((Sys.run Table.v5 σAfterCut (postAfterCut.take i)).lanes G).line.state.started
        ((Sys.run Table.v5 σAfterCut (postAfterCut.take i)).lanes G).line.state.ended
        xGId = false) ∧
    -- Arrival `4` arrived at child `P` strictly AFTER `σAfterCut`:
    σAfterCut.jobOf 4 = none ∧
    -- Yet under the page's M1 + M2, Bob's write on `xGId` is TAKEN!
    ((((Sys.run Table.v5 σAfterCut postAfterCut).lanes P).line.held bobWritePId).map
      (·.verdict)) = some .taken := by
  refine ⟨?_, rfl, by decide⟩
  intro i hi
  match i with
  | 0 | 1 | 2 | 3 | 4 | 5 | 6 => decide
  | n + 7 => simp [postAfterCut] at hi

end Lanes.SBreak2.B13
