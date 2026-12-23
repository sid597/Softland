import Lanes

/-!
# Break B03: `thm11_only_the_right_it_was_made_on` is FALSE

`proofs/Lanes/Statements.lean` (lines 382–388) states
`thm11_only_the_right_it_was_made_on` for any `n : Nat` with
`r.coreAct.place = .part n` and `distinct r.readIds = true`, omitting both
`isReserved n = false` and `r.op.isMake = false` (unlike
`thm6_a_grant_from_any_one` on line 203), and `A-assumptions.md` (lines 179–181)
asserts only `hids` is needed.

When `n = beneathPart`, `ll = LLine.empty 1` (`ll.facts.made = false`,
`ll.facts.madeWith = []`), and `r.op = .make [0]`, the `.make` branch of
`LLine.injected` (Model.lean lines 548–554) does not check `isReserved` and
injects `anchorOf it`, whose payload is `{ covers := .part beneathPart }`.
Then `(rightOn (anchorOf it) (.part beneathPart)).isSome = true` while
`it.id ∈ ll.facts.madeWith` (`[]`) is `False`.
-/

namespace Lanes.SBreak2.B03

open Machine Lanes

def rightQ : Right := { covers := .part makerPart, write := true }

def makerIt : Item :=
  { id := ⟨.picked (.person 1) 0 0, 0⟩
    kind := .given
    holder := .person 1
    payload := .body (.right rightQ)
    place := .part makerPart }

def anc0 : AncReading :=
  { lane := 0
    pos := 1
    made := true
    closed := false
    dropped := []
    level := 1
    parents := []
    cap := none
    items := [makerIt] }

def recMakeOnBeneath : LRecord :=
  { job := 0
    act := {
      id := .picked (.person 1) 1 0
      sender := { who := .person 1, verifier := 1 }
      place := .part beneathPart
    }
    op := .make [0]
    stamps := {
      actId := .picked (.person 1) 1 0
      signedIn := { who := .person 1, verifier := 1, person := 1 }
    }
    reading := {
      epoch := 0
      policy := { pos := 1, values := {} }
      ancestors := [anc0]
    } }

/-- Refutation of the exact statement of `Lanes.thm11_only_the_right_it_was_made_on`. -/
theorem not_thm11_only_the_right_it_was_made_on :
    ¬ (∀ (ll : LLine) (r : LRecord) (n : Nat),
        r.coreAct.place = .part n →
        distinct r.readIds = true →
        ∀ e ∈ r.reading.ancestors, ∀ it ∈ e.items, ∀ q : Right,
          it.payload = .body (.right q) →
          q.part = makerPart →
          ∀ it' ∈ ll.injected r, it'.id = it.id →
            (rightOn it' (.part n)).isSome = true →
            it.id ∈ ll.facts.madeWith) := by
  intro h
  have hmem := h (LLine.empty 1) recMakeOnBeneath beneathPart
    rfl
    (by decide)
    anc0 (by decide)
    makerIt (by decide)
    rightQ rfl rfl
    (anchorOf makerIt) (by decide) rfl (by decide)
  cases hmem

end Lanes.SBreak2.B03
