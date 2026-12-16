import Machine.Laws.H_Reactions
import Machine.LawsPairs.H_Reactions
import Machine.Reached

/-!
# H_Reactions, run 5, stage 4, after neon (opus)

`oneCountAppliesToEveryParty`, mended through `lawRoots` after neon (W20,
`R5/sections/H_Reactions-after-neon.md`), is false of the frozen core `28c5f962`:
`actRoot` (`Core.lean` 1015-1025) counts a stored reaction's act to the root of
`(stood a started).head?`, whatever its part. Neon's history `H6N` (lane 5 after the
base's first acts, seven taken acts): reaction 3 writes a row into part 5 under owner 1's
lend, standing first on person 4's lend on part 6; the only root the statement offers is
person 1, who holds 3 counted on part 5 under a limit of 1, and the core takes the row
(counting it to person 4). So `3 + 1 ≤ 1` would have to hold. Reached by a lane (no
unreached state); by evaluation through `decide +kernel` on the closed history, not through
the contract.
-/

namespace Machine.Proofs.Ed4.H_Reactions3

open Machine Machine.Laws Machine.LawsPairs.H6N

theorem reachedSetup : ReachedWhole Table.v5 wSetup :=
  ⟨[5], hSetup, by decide +kernel, rfl⟩

theorem next : nextActAt Table.v5 bSetup lSetup rxWriteP4First :=
  Or.inr ⟨⟨wSetup, 5, reachedSetup, rfl, by decide +kernel⟩, by decide +kernel⟩

theorem oneCountAppliesToEveryParty_false : ¬ Machine.Laws.oneCountAppliesToEveryParty := by
  intro H
  obtain ⟨root, hmem, hc⟩ := H bSetup lSetup rxWriteP4First next
  have hroots : lawRoots rxWriteP4First lSetup.state.started
      (bSetup.at (judgingPoint Table.v5 lSetup.state rxWriteP4First).base).agents = [.person 1] := by
    decide +kernel
  rw [hroots, List.mem_singleton] at hmem
  subst hmem
  have hA := (hc.1 (by decide +kernel)).1 1 (by decide +kernel) (by decide +kernel)
    (by decide +kernel)
  revert hA
  decide +kernel

end Machine.Proofs.Ed4.H_Reactions3
