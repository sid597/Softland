# E_Permissions, prove after neon (run 5, stage 4; opus, one session for E, H, T, U)

Frozen core `28c5f962`. File `proofs/Machine/Proofs/Ed4/E_Permissions_Proofs3.lean`
(namespace `Machine.Proofs.Ed4.E_Permissions3`), builds alone; no `sorry`, no `native_decide`.

- Proved: `agentsRunsAndReactionsOnlyBorrow` (W6's new clause: `give_src`, from `starterOk`'s
  give branch, `!it.hangs` for a give to a person and `it.kind == .ownership` for a give to
  everyone, with `ownership_hangs_false` from the reached shape and `distinct_reached` to match
  `stood`'s item with `find`'s). Contract: yes (`startBacked_starterOk`, `taken_start`).
- Proved: `eachOfTheFourCanEndAPermission` (W7, a release as well: `codeEnders_lent`'s release
  case, `four_see'`). Contract: yes (`endBacked_iff`).
- Taken out of `E_Permissions_Proofs.lean` (their proofs read the old words and no longer
  built): `agentsRunsAndReactionsOnlyBorrow`, `eachOfTheFourCanEndAPermission`. Nothing else.
- Proved false: none. Not closed: none. Steps that died by evaluation: none.
