# Stage 2, section F_Identity: prove (sonnet, first try)

Judge: `timeout 900 lake build Machine.Proofs.Laws.F_Identity_Proofs` clean (33 jobs).
Files: `proofs/Machine/Proofs/Laws/F_Identity_Proofs.lean` (false ones, imports
`F_Identity_Proofs2.lean`, which holds the true ones). No sorry, no native_decide,
axioms only propext/Classical.choice/Quot.sound. Namespace `Machine.Proofs.FIdentity`.

## Proved
- `severalKeysAreOneVoice`, `aRevokedKeyStopsWorkingWithinTheDoorsLag`,
  `onlyAPersonAddsAKeyForHerself`, `onlyAPersonSaysWhoseAgentIsHers` (with `s.sound`),
  `aLendToAnAgentNotHersNeedsTheRightToGive` (give read through `rightNow_give`).
- Parts: `anOwnerCountsOnce_first` (conjunct 1); `theBasesRecord_parts2to5`
  (the prefix part and keys, ways, agents).

## Proved false (`theorem X_false : ¬ X`, `decide +kernel`)
- `everyActOnTheFixedPathIsSigned_false`: `:system` closes `lane3s` unsigned (mender's history).
- `anActOnHerKeysIsSigned_false`: keyless owner's unsigned revoke (breaker's history).
- `everyKindSitsWhereTheTableSays_false`, `noRightReachesThePolicyOrAPersonsRecord_false`:
  a hand lent to one's own agent (breaker's histories).
- NEW, not found by the breaker: `theBasesRecordIsItsLinesPolicy_false` (first conjunct)
  and `anActOnAPartOrThePolicyIsUnsigned_false`. Both are false because the statements
  quantify over every `State`, including one with an item out of its place:
  a key sitting in `.part 0` is ended by an act in that part: taken, no point added
  (law 7), policy changed; an ownership in `.part 0` lets a voice start there, where
  `voiceSigned` asks a signature though the place is not fixed: unsigned refused, signed taken.
  Fix: state them of a placed state (items where their kinds sit), or of reached states.

## Not closed
- `anOwnerCountsOnce` (second conjunct, judge level): not tried beyond reading; needs
  `tBacked`, `refuser` and `liveWith` to be shown unchanged when a second voice of one
  ownership is dropped from `standsOn`. It may fail likewise on a state that is not placed.
