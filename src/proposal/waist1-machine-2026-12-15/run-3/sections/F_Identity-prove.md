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

## Third try (opus, last): `F_Identity_Proofs4.lean`, judge clean (53 jobs with Proofs3)
No sorry, no native_decide, axioms propext/Classical.choice/Quot.sound. Namespace `FIdentity4`.
Imports `F_Identity_Proofs2`, `A_Record_Proofs4`, `B_Judging_Proofs2` (B's file is being
edited in the working tree by B's session; it built as it stands now).
- **`theBasesRecordIsItsLinesPolicy` proved.** First conjunct = third part of B's
  `Inv` (`BJudging2.inv_runBase`), with `baseStart_of_placed : placedStart s → BaseStart s`;
  the rest is `theBasesRecord_parts2to5`.
- **`anActOnAPartOrThePolicyIsUnsigned` proved** (the plan above). `NoOwnPart` carried over
  `runBase` from a placed start (`runBase_noOwnPart`, A's `lineStep_inv`) and `run` (A's
  `run_inv`); `mustSign_false`; `payloadOk_key`/`startBacked_key`/`backed_key` give
  `Backed (withKey a k) = Backed a` when `mustSign`, `onKeys` are off, no start is `.ownKey`
  (only `.key` is, which would make `onKeys` true) and the voice clause's `voiceSigned` is
  false (`voiceSigned_false`: source ownership at `.fixed` ⇒ act at `.fixed` ⇒ signatures
  off ⇒ unmade ⇒ no owner state ⇒ `voiceKeepsState` fails). Soundness was not needed.
- `F_Identity_Proofs3.lean`: the two negations and `sO_reached` taken out (no longer
  apply); witnesses `sD`, `sO`, … and `sD_placed`, `sO_placed` kept; builds.
- **Stuck: `anOwnerCountsOnce` (second conjunct)**, not tried in this budget. Still to show,
  for `a'` = `a` with `v'` dropped: `liveWith` and `draftStanding` (outside) on a sublist of
  `standsOn`; `Backed`'s holder check (sublist) and `startBacked` via `stood` (the voice's
  ownership id ≠ `v'` by distinct ids); `tBacked` (`vs`/`voters` lose one voice whose `src` is
  still in `voters`: `wins` by membership for weighted, `anOwnerCountsOnce_first`; other
  families and `bySilence` unchecked); `endBacked`, `refuser`, `levelAt`. `contentOf` does not
  read `standsOn`, so the voices' content still matches.

## Fourth try (opus, after neon): judge clean (Proofs..Proofs5, 57 jobs)
No sorry, no native_decide, axioms propext/Classical.choice/Quot.sound.
- **`onlyAPersonAddsAKeyForHerself` proved** (edited in place in `F_Identity_Proofs2.lean`):
  the leave's new "holds no live key" is the core's own guard in `.ownKey` (Core:1515).
- **`aLendToAnAgentNotHersNeedsTheRightToGive` proved** (in place): `srcItem_spec` gives
  stands-on and holds; `give` is read from `rightNow` directly (`rightNow_give` no longer used).
- **`anOwnerCountsOnce_false`** (new `F_Identity_Proofs5.lean`, `decide +kernel`): the later
  voice does a second job. `sX` = `aBase3` + voices 555, 556 of person 1 (ownership 101) +
  a permission 557 of person 2 in part 0 *given from 556*. Her act ending 557 standing on
  [555, 556] is taken by `.giverById` (Core:1393: stands on the source, holds it); drop
  556 and it is refused `.backed`. `sX` is sound and placed, so `sX_reached`: asking a
  reached state does not mend it (`placedStart` checks places, not sources).
  What else reads `standsOn` was checked: `tBacked`/`bySilence`/`levelAt` by membership
  of voters (weighted, `Family.silence`); `liveWith`, `Backed`'s holder check and the
  length cap by sublist; `stood` loses only a voice, which gives no right, no hand, no
  ownership; the head is kept (index). Left: `endBacked` `.giverById`/`.lenderAbove`
  (an item whose source or ancestor is v'), and `actRoot`'s `stood.head?` for a sender
  that is not a person (via `countFor`) when v is not hers. Mend for the next edition:
  ask that no item of `s.started` hang on or be given from v' (or that a.ends name none),
  or of a reached state whose start has no item sourced from a voice. Not proved for such
  a mend in this budget.

## After the arbiter (arbiter-1.md): F_Identity_Proofs6.lean
- `anAgentIsOnePersonsAgent_false` (F_Identity_Proofs6.lean, new): proved false from `aBase3` (policy holds no agent, sound) with the history `agentIsHers 670 1 9`, `agentIsHers 672 2 9 (me 2) 2`; the policy after holds `(9, 1)` and `(9, 2)`. `decide +kernel` throughout.
- Judge: `lake build` of `F_Identity_Proofs` and `_Proofs2` to `_Proofs6` all green; no `sorry`, no `native_decide`.
