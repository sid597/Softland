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

## Second try (opus): the three left (`F_Identity_Proofs3.lean`, judge clean, 17 jobs)
The two negations of the old forms are taken out of `F_Identity_Proofs.lean` (with their
witnesses `sW endW sV vV`); it still builds (33 jobs). No sorry, `decide +kernel` only.
- `theBasesRecordIsItsLinesPolicy_false` (first conjunct, **still false with `placedStart`**):
  `placedStart` says where items sit, not that ids are distinct. `sD` = `aBase3` with a
  permission of person 1 in part 0 put first under 91, her key's id. Her act in part 0
  ends 91: `find` reads the permission (placed, ended by its holder, taken), `ended` kills
  the key too; keys go from 3 to 2, no point (law 7). Mend: `placedStart s ∧ s.sound`.
- `anOwnerCountsOnce_false` (second conjunct, over a reached state: `sO_reached`, the
  base from a placed start, no act): `sO` = `aBase3` plus two voices of person 1 from
  ownership 101, ids 555 and 101 (the ownership's own id). Her voice act standing on
  [101, 555] is taken; drop 101 as "the second voice" and `find` drops her ownership:
  refused `.backed`. Mend: of a sound state (and `ReachedState` should ask distinct ids).
  On a sound state it is not closed: dropping a voice v' touches `stood`, `tBacked`'s
  `vs`/voters (wins is by membership for weighted, `anOwnerCountsOnce_first`; `bySilence`
  and the other families not checked), `endBacked` `.giverById`/`.lenderAbove` (an item
  hanging on v'), and `levelAt`/`refuser`; no counterexample found, no proof written.
- `anActOnAPartOrThePolicyIsUnsigned` (with `ReachedState`): **not closed**; I believe it
  true, the same-id trick does not break it. Plan: the key is read only by `signed`, in
  four places of `Backed`: `mustSign` (false under the hypothesis: off `unmade`,
  `inBase` = `isBase`, so its else-branch is `signaturesOn`), the `onKeys` clause (off),
  `.ownKey` (a key start sits in a person's record by `placed`, so `onKeys` would be true),
  and `payloadOk .voice`'s `voiceSigned`. For the voice one needs the invariant "every
  ownership of a reached state sits at `.fixed`" (true of a placed start and of `{}`, kept
  since an ownership neither hangs nor sits elsewhere); then the voice's src is at
  `.fixed`, so `a.place = .fixed`, `signaturesOn` false forces `isBase ∧ unmade`, no
  owner state exists, and `voiceKeepsState`'s `under` check fails both ways. Stuck on
  size: the invariant over `run`/`runBase` and a `Backed (withKey a k) = Backed a` lemma
  (the existing `judge_key_sig` needs `signed` equal, which does not hold here).
