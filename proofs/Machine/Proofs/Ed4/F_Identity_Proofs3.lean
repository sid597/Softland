import Machine.Proofs.Ed4.F_Identity_Proofs

/-!
# F_Identity after neon (run 5, stage 4)

Frozen core `28c5f962`. `aRevokedKeyStopsWorkingWithinTheDoorsLag` in its new
words: through the two signing statements proved in `F_Identity_Proofs.lean`
(which go through the contract). `anActOnAPartOrThePolicyIsUnsigned` is not
closed (`R5/sections/F_Identity-prove-after-neon.md`).
-/

namespace Machine.Proofs.Ed4.F_Identity3

open Machine Machine.Contract Machine.Laws

/-- Laws 32, 58 (after neon, W19). -/
theorem aRevokedKeyStopsWorkingWithinTheDoorsLag :
    Machine.Laws.aRevokedKeyStopsWorkingWithinTheDoorsLag := by
  intro b l a p k n d hn hrev h1 h2 hw hk hcase hj
  obtain ⟨p', k', h1', h2', h3'⟩ : ∃ p k, a.sender.who = .person p ∧ a.sender.key = some k ∧
      (p, k) ∈ (policyFor b l.state a).keys := by
    rcases hcase with ⟨hp, hon⟩ | ⟨hon, hnf⟩
    · exact F_Identity.everyActOnTheFixedPathIsSigned b l a hn hj hp hon
    · exact F_Identity.anActOnHerKeysIsSigned b l a hn hj hon hnf
  rw [hw] at h1'; cases h1'
  rw [hk] at h2'; cases h2'
  have hjp := stamp_base_le_judgingPoint Table.v3 l.state a
  exact hrev _ (by omega) h3'

end Machine.Proofs.Ed4.F_Identity3
