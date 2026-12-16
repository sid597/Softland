# H_Reactions, prove after neon (run 5, stage 4; opus, one session for E, H, T, U)

Frozen core `28c5f962`. File `proofs/Machine/Proofs/Ed4/H_Reactions_Proofs3.lean`
(namespace `Machine.Proofs.Ed4.H_Reactions3`), builds alone.

- Proved false: `oneCountAppliesToEveryParty` (`oneCountAppliesToEveryParty_false`), at a
  reached line (lane 5 after `firstActs`, neon's history `H6N.rxWriteP4First` at `H6N.lSetup`,
  imported from `LawsPairs/H_Reactions.lean`): the mended `lawRoots` is `[.person 1]`, the core
  takes the write, and `heldCount` 3 + 1 ≤ limit 1 fails. Cause: `actRoot` reads
  `(stood a started).head?` across parts (new; the same cause as U's second). By `decide +kernel`
  on the closed history, not through the contract. Not only at an unreached state.
- Taken out of `H_Reactions_Proofs.lean` (they read the old `lawRoots` and no longer built):
  `oneCountAppliesToEveryParty` and its helper `actRoot_mem` (the core's root is among
  `lawRoots`, which the mend made false). Nothing else.
- Line added to `R5/next-edition.md`: "after neon H". Steps that died by evaluation: none.
