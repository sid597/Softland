import Lanes

/-!
# Break B14: Vacuous hypotheses (`flat_run_one_base`), `LLine.newPols` backward overwrite, judge-independent / non-cutting statements, `thm12` root vacuity, and unmodeled ceilings

1. **`flat_run_one_base` vacuity (`Flat.lean` line 262, missing from `A-assumptions.md`):**
   `byHash B a` overwrites every `p.agents` in `B` with `hashAgents a` (only the
   agents named by `a`). For any `B ≠ []` and any two records `r₁, r₂` naming
   different lists of agents (e.g. a person's making act and an agent's write),
   `hB : ∀ r ∈ [r₁, r₂], byHash B r.coreAct = B` is `False`!
2. **`LLine.newPols` backward overwrite (`Model.lean` line 716):**
   Under `tBlind := { Table.v5 with blindAtOwnStamp := true }` (included in every
   statement quantifying over `t : Table`), a blind write at policy version `3`
   after a sighted write at version `5` overwrites `ll.pols` for `.part 0`
   backwards from `5` to `3` while `reached` stays at `5`. The next sighted write
   at version `4` is judged at `5`, reads `polAt 5 = {}` (blank policy!), and is
   wrongly refused with `.backed`.
3. **`thm7_being_dropped_raises_no_right` holds even for a no-op drop (`noOpDrop`):**
   Replacing `Reading.withDrop` with `fun rd _ _ => rd` (where dropping a child
   cuts *nothing*) still satisfies `thm7_being_dropped_raises_no_right`, and no
   theorem in `Statements.lean` states that dropping a child cuts `[:beneath]`
   grants (or mentions `TreeOp.drop`, `TreeOp.setCap`, or `TreeOp.setDepot`).
4. **`thm12_neither_holds_more_than_their_person` root-person vacuity:**
   When agent `⟨1, 1⟩` lends to `⟨1, 2⟩` in child `L` from a `[:beneath]` lend
   in parent `P` rooted at Alice's ownership `o_P` of `P`, `o_P` is injected into
   `L` as `anchorOf o_P`, which has `rightOn (anchorOf o_P) (.part 0) = none`,
   making `thm12`'s ancestor-right comparison vacuously true at the root person.
5. **Page's provisional ceiling ("Parents of one lane: at most 4", line 147) unmodeled:**
   A making act in `Table.v5` naming **5 distinct parents** `[1, 2, 3, 4, 5]` is `.taken`.
-/

namespace Lanes.SBreak2.B14

open Machine Lanes

/-! ## 1. `flat_run_one_base` hypothesis `hB` is impossible (`False`) whenever two acts name different agents -/

theorem flat_run_one_base_hB_impossible (B : BaseRecord) (hBne : B ≠ [])
    (r₁ r₂ : LRecord) (hdiff : hashAgents r₁.coreAct ≠ hashAgents r₂.coreAct) :
    ¬ (∀ r ∈ [r₁, r₂], byHash B r.coreAct = B) := by
  intro h
  cases B with
  | nil => exact hBne rfl
  | cons p ps =>
    have h1 := h r₁ (by simp)
    have h2 := h r₂ (by simp)
    simp only [byHash, List.map_cons, List.cons.injEq] at h1 h2
    have ha1 : (hashAgents r₁.coreAct) = p.agents :=
      congrArg (fun q : Policy => q.toSignIns.agents) h1.1
    have ha2 : (hashAgents r₂.coreAct) = p.agents :=
      congrArg (fun q : Policy => q.toSignIns.agents) h2.1
    exact hdiff (ha1.trans ha2.symm)

/-! ## 2. `LLine.newPols` overwrites `pols` backwards under `blindAtOwnStamp = true`, blanking out `polAt` -/

def tBlind : Table := { Table.v5 with blindAtOwnStamp := true }

def polAtVer (v : Nat) : PolicyReading :=
  { pos := v, values := { ways := [1], signedIn := [1, 2] } }

def aliceSign : SignedIn := { who := .person 1, verifier := 1, person := 1 }
def bobSign : SignedIn := { who := .person 2, verifier := 1, person := 2 }

def mkId : ActId := .picked (.person 1) 1 0
def ownId : Id := ⟨mkId, 0⟩

def recMk : LRecord :=
  { job := 0, op := .make []
    stamps := { actId := mkId, signedIn := aliceSign }
    reading := { epoch := 0, policy := polAtVer 1 }
    act := {
      id := mkId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      starts := [
        { id := ownId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := ⟨mkId, 1⟩, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownId, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨mkId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

-- Alice gives Bob blind write (`write = true, see = false`) on `.part 0` at policy version 5:
def giveBobId : ActId := .picked (.person 1) 1 1
def bobBlindRight : Id := ⟨giveBobId, 0⟩

def recGiveBobAt5 : LRecord :=
  { job := 1, op := .none
    stamps := { actId := giveBobId, signedIn := aliceSign }
    reading := { epoch := 0, policy := polAtVer 5 }
    act := {
      id := giveBobId, sender := { who := .person 1, verifier := 1 }, place := .part 0
      standsOn := [ownId]
      starts := [{
        id := bobBlindRight, kind := .given, holder := .person 2, src := some ownId,
        payload := .body (.right { covers := .part 0, see := false, write := true })
      }]
    } }

-- Blind Bob writes on `.part 0` at policy version 3 (overwriting `pols` backwards from 5 to 3!):
def bobWrite3Id : ActId := .picked (.person 2) 1 2
def recBobBlindAt3 : LRecord :=
  { job := 2, op := .none
    stamps := { actId := bobWrite3Id, signedIn := bobSign }
    reading := { epoch := 0, policy := polAtVer 3 }
    act := {
      id := bobWrite3Id, sender := { who := .person 2, verifier := 1 }, place := .part 0
      standsOn := [bobBlindRight]
      starts := [{
        id := ⟨bobWrite3Id, 0⟩, kind := .row, holder := .person 2,
        slot := some (0, 0), src := some bobBlindRight,
        payload := .body (.row (.value 10) none)
      }]
    } }

-- Now sighted Alice writes on `.part 0` at policy version 4 (`judgingPoint = max 4 5 = 5`,
-- where `polAt 5` now returns `{}` with `ways = []`!):
def aliceWrite4Id : ActId := .picked (.person 1) 1 3
def recAliceAt4 : LRecord :=
  { job := 3, op := .none
    stamps := { actId := aliceWrite4Id, signedIn := aliceSign }
    reading := { epoch := 0, policy := polAtVer 4 }
    act := {
      id := aliceWrite4Id, sender := { who := .person 1, verifier := 1 }, place := .part 0
      standsOn := [ownId]
      starts := [{
        id := ⟨aliceWrite4Id, 0⟩, kind := .row, holder := .person 1,
        slot := some (0, 1), src := some ownId,
        payload := .body (.row (.value 20) none)
      }]
    } }

def llAfterBlind3 : LLine :=
  (LLine.empty 1).run tBlind [recMk, recGiveBobAt5, recBobBlindAt3]

theorem newPols_backward_overwrite_blanks_policy :
    -- `reached` for `.part 0` is at version 5, while `polOf (.part 0)` regressed to 3:
    (reachedOf llAfterBlind3.line.state (.part 0)).base = 5 ∧
    (llAfterBlind3.polOf (.part 0)).map (·.pos) = some 3 ∧
    -- `polAt` at the judging point `5` fabricates an empty policy `{}`:
    llAfterBlind3.polAt recAliceAt4 5 = {} ∧
    -- Causing Alice's valid write at version 4 to be refused with `.backed`:
    llAfterBlind3.answer tBlind recAliceAt4 = .core (.judged (.refused .backed)) := by
  decide

/-! ## 3. `thm7_being_dropped_raises_no_right` holds even if dropping a child does NOTHING -/

def noOpDrop (rd : Reading) (_ _ : LaneId) : Reading := rd

theorem thm7_drop_statement_holds_for_noOpDrop (ll : LLine) (r : LRecord) (P c : LaneId) (n : Nat)
    (_ : (ll.inForce r).isSome = true) (_ : r.coreAct.place = .part n) :
    (∀ it ∈ ll.injected { r with reading := noOpDrop r.reading P c }, ∀ q,
      rightOn it (.part n) = some q →
        ∃ it' ∈ ll.injected r, it'.id = it.id ∧ rightOn it' (.part n) = some q) ∧
    (∀ (k : Nat) (m : MakerRight),
      m ∈ ((ll.baseFor { r with reading := noOpDrop r.reading P c }).at k).makers →
        m ∈ ((ll.baseFor r).at k).makers) := by
  refine ⟨fun it hit q hq => ⟨it, hit, rfl, hq⟩, fun _ _ hm => hm⟩

/-! ## 4. `thm12_neither_holds_more_than_their_person` is vacuous at the root when rooted at ancestor ownership -/

def ag1 : AgentId := ⟨1, 1⟩
def ag2 : AgentId := ⟨1, 2⟩
def ag1Sign : SignedIn := { who := .agent ag1, verifier := 1, person := 1, pick := some 1 }

-- Alice owns parent P = 1 and lends `[:beneath]` `x` (with `give = false`) to `ag1`:
def lendAg1Id : ActId := .picked (.person 1) 1 10
def xAg1Id : Id := ⟨lendAg1Id, 0⟩

def recLendAg1Beneath : LRecord :=
  { job := 10, op := .none
    stamps := { actId := lendAg1Id, signedIn := aliceSign }
    reading := { epoch := 0, policy := polAtVer 1 }
    act := {
      id := lendAg1Id, sender := { who := .person 1, verifier := 1 }, place := .part beneathPart
      standsOn := [ownId]
      starts := [{
        id := xAg1Id, kind := .lent, holder := .agent ag1,
        hangs := true, src := some ownId,
        payload := .body (.right { covers := .part beneathPart, see := true, write := true, give := false })
      }]
    } }

def llPWithAg1 : LLine := ((LLine.empty 1).step Table.v5 recMk).step Table.v5 recLendAg1Beneath

-- Bob (Person 2) owns child L = 2 under P = 1 (after Alice gives Bob maker-right in P):
def giveBobMakerId : ActId := .picked (.person 1) 1 11
def bobMakerId : Id := ⟨giveBobMakerId, 0⟩

def recGiveBobMaker : LRecord :=
  { job := 11, op := .none
    stamps := { actId := giveBobMakerId, signedIn := aliceSign }
    reading := { epoch := 0, policy := polAtVer 1 }
    act := {
      id := giveBobMakerId, sender := { who := .person 1, verifier := 1 }, place := .part makerPart
      standsOn := [ownId]
      starts := [{
        id := bobMakerId, kind := .given, holder := .person 2, src := some ownId,
        payload := .body (.right { covers := .part makerPart, see := true, write := true })
      }]
    } }

def llPFull : LLine := llPWithAg1.step Table.v5 recGiveBobMaker

def mkChild2Id : ActId := .picked (.person 2) 2 0
def recBobMkChild2 : LRecord :=
  { job := 12, op := .make [1]
    stamps := { actId := mkChild2Id, signedIn := bobSign }
    reading := { epoch := 0, policy := polAtVer 1, ancestors := [llPFull.viewFor [bobMakerId]] }
    act := {
      id := mkChild2Id, sender := { who := .person 2, verifier := 1 }, place := .fixed
      standsOn := [bobMakerId]
      starts := [
        { id := ⟨mkChild2Id, 0⟩, kind := .ownership, holder := .person 2, payload := .body .none },
        { id := ⟨mkChild2Id, 1⟩, kind := .ownerState, holder := .person 2, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ⟨mkChild2Id, 0⟩, person := 2, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨mkChild2Id, 2⟩, kind := .lane, holder := .person 2, payload := .body .none }
      ]
    } }

def llChild2 : LLine := (LLine.empty 2).step Table.v5 recBobMkChild2

-- In child L = 2 (where Alice has NO item of her own on `.part 0`), `ag1` lends to `ag2` via Rule 9:
def ag1ToAg2Id : ActId := .picked (.agent ag1) 2 1
def recAg1LendAg2 : LRecord :=
  { job := 13, op := .none
    stamps := { actId := ag1ToAg2Id, signedIn := ag1Sign }
    reading := { epoch := 1, policy := polAtVer 1, ancestors := [llPFull.viewFor [xAg1Id]] }
    act := {
      id := ag1ToAg2Id, sender := { who := .agent ag1, verifier := 1 }, place := .part 0
      standsOn := [xAg1Id]
      starts := [{
        id := ⟨ag1ToAg2Id, 0⟩, kind := .lent, holder := .agent ag2,
        hangs := true, src := some xAg1Id,
        payload := .body (.right { covers := .part 0, see := true, write := true })
      }]
    } }

theorem thm12_root_item_has_rightOn_none_in_child_lane :
    llChild2.answer Table.v5 recAg1LendAg2 = .core (.judged .taken) ∧
    ownId ∈ ancestors (llChild2.judgingState recAg1LendAg2).started true
      ((llChild2.judgingState recAg1LendAg2).started.length + 1) xAg1Id ∧
    ∃ y, find (llChild2.judgingState recAg1LendAg2).started ownId = some y ∧
      rightOn y (.part 0) = none := by
  refine ⟨by decide, by decide, ?_⟩
  refine ⟨anchorOf { id := ownId, kind := .ownership, holder := .person 1,
                     payload := .body .none, place := .fixed,
                     stamp := { base := 1 }, root := .person 1 }, by decide, by decide⟩

/-! ## 5. Provisional ceiling ("Parents of one lane: at most 4", line 147) not enforced -/

def ancParent (p : LaneId) : AncReading :=
  { lane := p, pos := 1, made := true, closed := false, dropped := [],
    level := 1, parents := [], cap := none,
    items := [{ id := ⟨.picked (.person 1) p 0, 0⟩, kind := .ownership,
                holder := .person 1, payload := .body .none, place := .fixed }] }

def mkFiveParentsId : ActId := .picked (.person 1) 10 0
def recMakeFiveParents : LRecord :=
  { job := 20, op := .make [1, 2, 3, 4, 5]
    stamps := { actId := mkFiveParentsId, signedIn := aliceSign }
    reading := {
      epoch := 0, policy := polAtVer 1,
      ancestors := [ancParent 1, ancParent 2, ancParent 3, ancParent 4, ancParent 5]
    }
    act := {
      id := mkFiveParentsId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [1, 2, 3, 4, 5].map (fun p => (⟨.picked (.person 1) p 0, 0⟩ : Id))
      starts := [
        { id := ⟨mkFiveParentsId, 0⟩, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := ⟨mkFiveParentsId, 1⟩, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ⟨mkFiveParentsId, 0⟩, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨mkFiveParentsId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

theorem lane_with_five_parents_is_taken :
    4 < (((LLine.empty 10).step Table.v5 recMakeFiveParents).facts.parents).length ∧
    (LLine.empty 10).answer Table.v5 recMakeFiveParents = .core (.judged .taken) := by
  decide

end Lanes.SBreak2.B14
