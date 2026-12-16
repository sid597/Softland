import Machine.Proofs.Ed4.B_Judging_Proofs2
import Machine.Proofs.Ed4.F_Identity_Proofs
import Machine.LawsPairs.B_Judging

/-!
# B_Judging after neon (run 5, stage 4)

Frozen core `28c5f962`. Of the four statements whose words changed after neon:
`anActComesThroughALiveSignInWay` and `aTakenWriteIsWithinTheLimitInForce`
are proved false here, each at a reached lane. `aGlobalRuleLooksOnlyAtTheAct`
(its new third clause) and `aVerdictReadsHerStandingOnlyFromTheIdsItNames`
are not closed (`R5/sections/B_Judging-prove-after-neon.md`).
-/

namespace Machine.Proofs.Ed4.B_Judging3

open Machine Machine.Contract Machine.Laws

section DeployFalse

open Machine.Proofs.Ed4.F_Identity

/-- Laws 9, 23 (after neon, W3). False of the frozen core, by the cause on
`R5/next-edition.md` ("prove F tier 1": `Backed` reads `isReaction` before
`deploy`): F's history, stored reaction 3's row sent with `deploy := true`,
taken at lane 5, which is not the base. -/
theorem anActComesThroughALiveSignInWay_false :
    ¬ Machine.Laws.anActComesThroughALiveSignInWay := by
  intro h
  have h1 := (h W.base.2 L rxRow
    (Or.inr ⟨reachedL, by decide +kernel⟩) (by decide +kernel)).1
  exact absurd h1 (by decide +kernel)

end DeployFalse

section LimitFalse

open Machine.ReachedExamples Machine.LawsPairs.B5N

theorem reachedSetup : ReachedLane Table.v5 bSetup lSetup :=
  ⟨wSetup, 5, ⟨[5], hSetup, by decide +kernel, rfl⟩, rfl, by decide +kernel⟩

/-- Law 43, 44, 51 (after neon, W21). False of the frozen core: `actRoot`
(Core.lean 1022-1025) reads the first right the act stands on across parts.
Owner 1 lends write on part 5 to stored reaction 3, person 4 lends it write on
part 6; the reaction's row in part 5, naming person 4's lend first, is taken
though part 5's limit 1 is already met by owner 1's three writes. -/
theorem aTakenWriteIsWithinTheLimitInForce_false :
    ¬ Machine.Laws.aTakenWriteIsWithinTheLimitInForce := by
  intro h
  have h2 := (h bSetup lSetup rxWriteP4First (Or.inr ⟨reachedSetup, by decide +kernel⟩)
    (by decide +kernel) ⟨5, rfl⟩ (by decide +kernel)).2 1 (by decide +kernel)
  exact absurd h2 (by decide +kernel)

end LimitFalse

end Machine.Proofs.Ed4.B_Judging3
