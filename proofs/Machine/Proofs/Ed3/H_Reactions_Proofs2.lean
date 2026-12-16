import Machine.Contract
import Machine.Laws.H_Reactions
import Machine.LawsPairs.H_Reactions

/-!
# H. Reactions: stage 3, prove 2 (tier 2)

Of the four names given: `oneCountAppliesToEveryParty` is false at a reached
lane (C13 of `R4/cause-map.md`: the refuser of a limit counts every start of
the act, `a.starts.length`, not the counted ones). The other three are not in
this file (`R4/sections/H_Reactions-prove2.md`, `I_Beside-prove2.md`).
-/

namespace Machine.Proofs.Ed3.H_Reactions2

open Machine Machine.Laws Machine.LawsPairs.H4

/-- Person 4 uploads into part 5 on her right `G`: a row that names bytes by
digest 77 (counted) and a hold on it (not counted, `countedKind`). -/
def upl : Act :=
  { id := aid (pers 4) 70, sender := pers 4, place := .part 5,
    starts := [{ id := mid (pers 4) 70, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 1) (some 77)), slot := some (1, 1),
                 src := some G },
               { id := mid (pers 4) 70 1, kind := .hold, holder := .person 4,
                 payload := .body .none, src := some (mid (pers 4) 70) }],
    standsOn := [G] }

/-- `hL` of the pairs (lane 5 made by person 1, `G` given to person 4, a limit
of 1 on part 5) is a reached lane, and `upl` the next act at it. -/
theorem upl_next : nextActAt Table.v5 (bOf .v5 hL) (lineOf .v5 hL) upl :=
  Or.inr ⟨⟨wOf .v5 hL, 5, ⟨eD, [5], hL.map (.lane 5), by decide +kernel, by decide +kernel, rfl⟩,
    rfl, by decide +kernel⟩, by decide +kernel⟩

theorem upl_refused :
    (lineOf .v5 hL).answer Table.v5 (bOf .v5 hL) upl = .judged (.refused .limit) := by
  decide +kernel

theorem upl_inForce :
    limitInForce (viewOf Table.v5 (lineOf .v5 hL).state upl
        ((bOf .v5 hL).at (judgingPoint Table.v5 (lineOf .v5 hL).state upl).base).agents).limit
      (policyFor (bOf .v5 hL) (lineOf .v5 hL).state upl).cap = some 1 := by
  decide +kernel

theorem upl_count :
    heldCount (lineOf .v5 hL).state upl.place (.person 4) +
      (upl.starts.filter (fun st => countedKind st.kind)).length = 1 := by
  decide +kernel

/-- Laws 43, 44, C13: false at a reached lane. Under a limit of 1, with nothing
counted to her in part 5, person 4's upload (one row, one hold) is refused by
the limit: the refuser reads `0 + a.starts.length = 2`, while the count the
statement holds to her, with what she starts of the counted kinds, is
`0 + 1 = 1`, within the limit. -/
theorem oneCountAppliesToEveryParty_false : ¬ Machine.Laws.oneCountAppliesToEveryParty := by
  intro h
  obtain ⟨root, hr, hs⟩ := h _ _ upl upl_next
  have hl : ∀ ags, lawRoots upl (lineOf .v5 hL).state.started ags = [.person 4] := fun _ => rfl
  rw [hl] at hr
  simp only [List.mem_singleton] at hr
  subst hr
  obtain ⟨n, hn, hlt⟩ := hs.2 upl_refused
  rw [upl_inForce] at hn
  cases hn
  have := upl_count
  omega

end Machine.Proofs.Ed3.H_Reactions2
