# F_Identity, prove after neon (run 5, stage 4)

Frozen core `28c5f962`. File: `proofs/Machine/Proofs/Ed4/F_Identity_Proofs3.lean`
(namespace `Machine.Proofs.Ed4.F_Identity3`).

- Proved: `aRevokedKeyStopsWorkingWithinTheDoorsLag`: each of the two cases
  takes its key from `everyActOnTheFixedPathIsSigned` or
  `anActOnHerKeysIsSigned` (both in `F_Identity_Proofs.lean`, through the
  contract), then the lag arithmetic as before. Contract: yes.
- Not closed: `anActOnAPartOrThePolicyIsUnsigned`. The `onKeys = false` case
  is the old proof. Her first key may make it false: `ownKey` (Core.lean 2026)
  takes a key start `signed` or, unsigned, only if she never held a key
  (`firstKeyEver` is on in `Table.v5`) or on the owners' leave, while
  `isHerFirstKey` asks only that she holds no live key. A person whose key was
  ended, adding one with a key the base still holds for her within the door's
  lag, would be taken with the key and refused without it. Not checked in Lean.

Taken out of `F_Identity_Proofs.lean` (block comments, marked):
`aRevokedKeyStopsWorkingWithinTheDoorsLag`, `anActOnAPartOrThePolicyIsUnsigned`.
Steps that died by evaluation: none.
