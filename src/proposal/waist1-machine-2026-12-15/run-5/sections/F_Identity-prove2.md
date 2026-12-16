# F_Identity: tier 2 (stage 3, step 4), on `Frozen: 28c5f962`. Only: anOwnerCountsOnce, noRightReachesThePolicyOrAPersonsRecord

File: `proofs/Machine/Proofs/Ed4/F_Identity_Proofs2.lean` (namespace `Machine.Proofs.Ed4.F_Identity2`). Judge, from `proofs/`:
`timeout 900 lake build Machine.Proofs.Ed4.F_Identity_Proofs2` → `Build completed successfully (27 jobs).` No `sorry`, no `native_decide`, no axiom of ours.

**Proved: none. Proved false: none. Not closed: both.** Neither statement is in the file. The file holds the first lemmas of the
congruence both second halves need (the judge on `{a with standsOn := a.standsOn.filter p}`, named `dropIds a p`), all built:
`stood_dropIds` (`stood` of the act = `stood` filtered by `p` on the item's id; via `filterMap_find_filter`, `find_id`),
`rightNow_off_part` (off a part `rightNow` is none; from tier 1's `noRightReaches…_firstHalf`), `liveWith_dropIds` (contract: `liveWith_iff`),
`codeObjects_dropIds` (only the length is read), `voicesAgree_dropIds` (the judge's voice-agreement test, `refusedLive_eq_false_iff`'s third conjunct).

## Where each stuck (worked by hand from `Core.lean`; not checked in Lean)

Readers of `standsOn` in the judge (Core lines): `liveWith` 1149, `stood` 1009 (and through it `actRoot` 1023, `ownsNow` 1052, `namesSee` 1174,
`namesHers` 1200, `released*` 1679/1694, `voiceLentBy` 1751, `endBacked .handed` 1880, `startBacked`'s `mine`/`srcItem` 1914, `viewOf.rows` 2415),
`namesSee` 1182/1185, `votersOf`/`tBacked` 1592/1612/1614, `payloadOk`'s voice case 1829, `endBacked` 1863/1874, `draftNamed` 1885,
`Backed`'s system clause 2079, `codeObjects` 2266, `refusedLive` 2506. Done: 1149, 2266, 2506, and `stood`'s shape.

- **anOwnerCountsOnce** (second half; first half is tier 1's lemma). Left: `tBacked` with `vs` losing `it'` (same `src` as `it`, so the same
  voter set as a set; `wins` by the first half, `bySilence` needs the same of `Family.silence … wins`, and `onState` needs `sid ≠ v'` from distinct
  ids); `levelAt` through `restsOnSilence` (same voters as a set); `Backed`, `namesSee`, `endBacked` reading `standsOn.contains g` where `g` is a
  permission's source (needs the invariant "no reached permission has a voice as its source"; run 3's counterexample
  `Laws/F_Identity_Proofs5.lean` was exactly that). **A suspected gap (hand only):** the statement drops the later voice so the head of
  `standsOn` is kept, but `actRoot` (for a reaction or the system) reads the head of `stood`, which filters by `heldBy`. If `it` is not held by a
  reaction sender and `it'` is (a voice it holds under `voiceLentBy`, lent from the ownership, `voiceLent` on), the head of `stood` is `it'`;
  dropping it changes `actRoot`, so `countFor`, so `limitObjects` in a part with a limit. Not built; needs a reached state with a lend of an
  ownership to a reaction and `voiceLent` on. If it holds, the statement is false only through a stored reaction's count.
- **noRightReachesThePolicyOrAPersonsRecord** (second half; first half is tier 1's lemma). Looks true. Route: off a part `rightNow` is none
  (have), so `seeOk`, `seePart`, `viewOf.rows`, `srcRight` read the same; what is dropped is `given`/`lent` with a right payload, so `ownsNow`,
  `released`, `handOf`, `tBacked`'s `vs` and `onState` (an owner state, with distinct ids) are unchanged; `voiceLentBy` only reads voice starts,
  which sit on `.fixed` (v5 table). Left: `startBacked` where `srcItem` was a dropped item (each starter branch that reads it needs `srcRight`
  some, or `handOf` some, both false for it off a part); `namesSee`/`endBacked` `giverById`/`lenderAbove` (needs "an ended or named item off a
  part is no permission", from where kinds sit: `everyKindSitsWhereTheTableSays` is per act, an invariant over reached items is needed);
  `actRoot`/`countFor` (harmless only if `limitObjects` reads the count only under a limit, and limits sit on parts: to check).

## Recorded

Rule 4: nothing proved false. Rule 5: no statement proved; the lemmas go through `Contract.lean` (`liveWith_iff`, `codeObjects`).
Rule 2: no line added to `next-edition.md` (the `actRoot` gap is suspected, not shown). Change 6: nothing died by evaluation; nothing was
evaluated. Budget: stopped on tool rounds (about 35 of 50) for this report, with the route above for the next session.
