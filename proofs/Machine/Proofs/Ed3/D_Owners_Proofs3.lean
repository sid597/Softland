import Machine.Laws.D_Owners
import Machine.Contract
import Machine.Proofs.Ed3.D_Owners_Part1_Proofs

/-! # D's owner statements after neon (run 4, stage 4)

Neon's break 1 made `anOwnerActIsJudgedByTheStateItLeaves` a conjunction: a
new first half ("the next act at a reached line that is taken leaves only
owner states that meet laws 17 and 18") before the old positive half, which
stays stuck (a full positive `Backed`; LawsCheck's list). The first half is
closed here, through the contract: `judge_taken_refusal`, `refuser_none_iff`
(by tier 1's `D_Owners_Part1.taken_lawful`), `statesOf_idsOf`, and
`lawfulState` with `Table.v5.code.perPerson` on, which is
`OwnerState.meetsLaws17And18` word for word.

The other two names after neon (`whoMayMakeALaneIsThePolicys`,
`aVoiceIsItsOwnersOwnAct`) are mended in place, in `Stuck_Proofs.lean` and
`D_Owners_Stuck2.lean`.

No `sorry`, no `native_decide`, no axiom of ours. -/

namespace Machine.Proofs.Ed3.D_Owners3
open Machine Machine.Contract Machine.Laws

/-- With `perPerson` on, the core's check is laws 17 and 18 as `LawsDefs`
says them. -/
theorem lawfulState_v5_meets {os : OwnerState} (h : lawfulState Table.v5.code os = true) :
    os.meetsLaws17And18 = true := by
  have hp : Table.v5.code.perPerson = true := rfl
  simpa [lawfulState, OwnerState.meetsLaws17And18, hp] using h

/-- The first half of `anOwnerActIsJudgedByTheStateItLeaves` (run 4, after
neon's break 1): a taken act leaves only owner states that meet laws 17 and
18. -/
theorem anOwnerActIsJudgedByTheStateItLeaves_taken :
    ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
      judge Table.v5 b l.state a = .taken →
      ∀ os' ∈ statesOf a, os'.meetsLaws17And18 = true := by
  intro b l a _ hj os' hos'
  have hl := D_Owners_Part1.taken_lawful (t := Table.v5) rfl hj os'
    (by rw [D_Owners_Part1.statesOf_idsOf]; exact hos')
  exact lawfulState_v5_meets hl

/-- So the statement is its old positive half and no more: whoever closes that
half closes the statement. -/
theorem anOwnerActIsJudgedByTheStateItLeaves_of_second
    (h : ∀ (b : BaseRecord) (l : Line) (a : Act) (x : Id) (os os' : OwnerState),
      nextActAt Table.v5 b l a →
      ownerState l.state.started = some (x, os) → openOf l.state ≠ .closed →
      a.starts.length + a.ends.length + a.standsOn.length ≤ Table.v5.code.maxAct →
      anOwnerActAsSaid l.state a x os' → votedAsSaid b l.state a x os →
      os.family.wins (votersOf a l.state.started) = true →
      os'.meetsLaws17And18 = true →
      (∀ st ∈ a.starts, st.kind = .ownership →
        ∃ p, st.holder = .person p ∧ p ∈ (policyFor b l.state a).signedIn ∧
          ((inBase Table.v5 l.state.started = true ∨ os'.signatures = true) →
            ∃ k, (p, k) ∈ (policyFor b l.state a).keys)) →
      judge Table.v5 b l.state a = .taken) :
    anOwnerActIsJudgedByTheStateItLeaves :=
  ⟨anOwnerActIsJudgedByTheStateItLeaves_taken, h⟩

end Machine.Proofs.Ed3.D_Owners3
