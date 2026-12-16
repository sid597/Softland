# E_Permissions after neon (run 5, stage 4)

Frozen core `28c5f962`. Neon's report `R5/check-neon-4.md`: two of E's breaks
are checked in Lean and not marked settled (W6, W7; Lean in
`proofs/.lake/scratch/neon-4/WeakABEFG.lean`). Neon's three settled ones
(`aPermissionIsEndedByOneOfFour`, `aPermissionIsSeenByTheSameFour`,
`whoMaySee`, D6, `next-edition.md` lines 25, 27, 28; `LawsCheck.lean`) are not
taken.

## After neon

- `agentsRunsAndReactionsOnlyBorrow` (W6) — **3, the statement is weak.**
  Not on the map nor in `next-edition.md` (line 35 says the core's give to
  everyone asks an ownership and not `!it.hangs`; it does not say the
  statement leaves it out). Law 25: "What a borrower passes on is lent from
  her borrow." Mended: a new conjunct, `st.kind = .given → ∀ g x, st.src =
  some g → find l.state.started g = some x → x.hangs = false`. The core asks
  `!it.hangs` of a give to a person and `it.kind == .ownership` of a give to
  everyone (`startBacked`, `Core.lean` 1955-1967), so it is expected to hold
  on a reached line where no ownership hangs (the invariant `next-edition.md`
  line 35 names, not checked).
- `eachOfTheFourCanEndAPermission` (W7) — **3, the statement is weak.** Law
  45: "The release is lent"; law 28 reads every permission. Mended: the
  hypothesis reads `.given ∨ .lent ∨ .release`, as
  `aPermissionIsEndedByOneOfFour` does. `Table.v5`'s entry for `.release` has
  the enders of `.lent` (`Core.lean` 2960-2963), and `namesSee` takes a
  release with the give and the lend (`Core.lean` 1180), so the proof of the
  lend's case is expected to carry over.

Worked-by-hand breaks: none of E's.

## Pairs

`LawsPairs/E_Permissions.lean`, namespace `E6N` (lane 5 after `firstActs`):
W6, owner 1 lends part 5 with give to agent ⟨4, 9⟩, the agent's give to
person 4 from it is refused `.backed`, and the new clause as a `Bool`
(`givesFromNoBorrow`) is false of it while the old clause holds; W7, owner
1's release to reaction 3, then her end of it: `endBacked` and `namesSee` true,
and the end is taken.

## The judge

`timeout 900 lake build Machine.Laws.E_Permissions Machine.LawsPairs.E_Permissions …`
(with H, T, U): "Build completed successfully (31 jobs)", exit 0.

## Recorded (rule 7)

Of neon's checked breaks in E (2): settled 0, core wrong 0, weak 2, neon
wrong 0.

Changed: `agentsRunsAndReactionsOnlyBorrow`, `eachOfTheFourCanEndAPermission`
(their Ed4 proofs in `Proofs/Ed4/E_Permissions_Proofs.lean` now read the old
words; the prover takes them). To prove false: none.
