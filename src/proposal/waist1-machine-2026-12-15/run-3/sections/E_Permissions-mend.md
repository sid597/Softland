# Section E (Permissions): statements mended against the frozen core d7a609cc

Judge: `lake build Machine.Laws.E_Permissions Machine.LawsPairs.E_Permissions` clean. No proofs. No name changed; two statements are new.

| Statement | Neon | Now |
|---|---|---|
| `passingARightToAPersonNeedsTheRightToGive` (24) | holds up | mended: the right to give is read as it stands now (`rightNow`, narrowed and capped), as the core judges it. Lend to an agent (law 60) still not stated. |
| `agentsRunsAndReactionsOnlyBorrow` (16, 25) | broken (`.hand`) | mended: `.hand` and `.maker` join the person-only kinds. Pairs: a hand and a maker right go to a person, not to an agent. |
| `anOwnerHoldsEveryPartOfHerLane` (28) | broken (`ownerGive := .T` passes) | mended: adds `Table.v3.ownerGive = .one` (law 52's default). The table is data, so a mutant table that needs T to give now breaks it. |
| `aPermissionIsEndedByOneOfFour` (28; F048) | broken (dead lender; safety only) | mended: a lender above must name `j` and `j` must stand; a giver must name `g` (law 59). Provable on today's core because `liveWith` asks every id the act stands on to stand. The "can" half is the new `eachOfTheFourCanEndAPermission`. Pending marks kept (step 0: law 52; P18). |
| `eachOfTheFourCanEndAPermission` (28) | new | each of the four, standing on what makes her one, has `endBacked` for an end of a give or lend, in a well-made state. Pairs: the holder, the giver and an owner pass `endBacked`; B fails it. |
| `whoMayEndAPermissionMaySeeIt` (28) | holds up | unchanged |
| `aPermissionIsSeenByTheSameFour` (28) | broken (former lender sees forever) | mended: a lender above sees it only while `j` stands, so the four who see match the four who may end. **False on today's core**: see below. |
| `anOwnershipIsEndedOnlyByAnOwnerAct` (28) | holds up | unchanged |
| `aPermissionIsOnOnePartAndGivesWhatItSays` (29) | broken (never checks `it.place`) | mended: adds an invariant over `everyStateReached Table.v3`: a give or a lend sits on the part its right is on. The item-level iff is kept. |
| `aPermissionKeepsWhoGaveItAndWhatFrom` (26; F009, F049) | new | a taken give or lend is kept with `giver` = sender. A give also keeps `givenFrom` = src and no `lentFrom`; a lend keeps `lentFrom` = src. What a lend keeps as given-from is not said (Q11 row 4). |
| `aNarrowingKeepsTheIdAndCapsWhatWasLent` (25, 26; F050) | new | a taken narrowing of a give or lend `i` (once in the act, `i` not ended by it) leaves `i` not ended. `i` and every lend below it then give no flag that the narrowing drops. |
| `whoMaySee` (25, 29, 35) | broken (empty unfolding) | mended, and neon is half right. A read's meaning is a definition, so an unfolding is its honest form. But the old statement read `rightOn` and was **false on edition 2**: a narrowing or a lender's cap takes see away. It now says see as left by the latest narrowing and capped by each permission above. Pairs: a narrowing to write-only blinds D and her agent. |
| `aWriteNeedsTheRightToWrite` (29, F049) | holds up | mended: write is read now (`rightNow`), and the right must reach the act (`Right.reaches`: the part, or this one exact act by digest, law 29). Adds the draft-lane alternative (`draftStanding`), without which the statement was false for drafts. P18 pending kept. |
| `onlyAnOwnerSetsARuleALimitOrASetting` (50, 52) | broken (`tLimitT` passes) | mended: adds that the table's starter for rule, limit and setting is `.oneOwner` (law 52 default), so a table that needs T breaks it. Pending marks kept. |

Faults F048, F049 and F050 are covered above.

## What the core still needs (next edition)

- `Line.rightsSeenBy` and `seesItem` (the lender-above clause) need `stands started ended j`. Without it, `aPermissionIsSeenByTheSameFour` as mended is false: once a lender's own lend has ended, she still sees what was lent below it. `endBacked`'s `.lenderAbove` should get the same check. Today it holds only through `liveWith`.
- Law 24's lend to one's own agent (law 60, through `si.agents`) has no statement here. Stating it needs the sign-in values at the act's stamp: open for the next pass.

## After the break (E_Permissions-break.md): the breaks checked in Lean

- `aNarrowingKeepsTheIdAndCapsWhatWasLent`: mended. It adds the hypothesis `i ∉ s.ended`, which kills `narrowing_false`. It also now says that the lends below `i` stay not ended, and that after the act no item gives, on any place, a flag it did not give before. **False on the frozen core**, through the later-narrowing widening.
- `anOwnerHoldsEveryPartOfHerLane`: mended. It adds the hypothesis that no narrowing names `o.id`, which kills `owner_false`; the judge's `payloadOk` keeps reached states so. The other points (the first conjunct is an unfolding, give is read as a right) are not checked in Lean, so they are left.
- `whoMaySee`: mended to the law. No narrowing of the right took see away (every narrowing, not the latest), and the same holds for each permission above it. **False on the frozen core**: `narrowedTo` reads only the latest narrowing.
- `aPermissionIsSeenByTheSameFour`: unchanged. It is my own finding, confirmed, and stays false on the core until `stands` is put on the lender-above clause.
- `passingARightToAPersonNeedsTheRightToGive` (part checked): mended. The source must be named in `standsOn` and must stand, as `aWriteNeedsTheRightToWrite` asks.
- No disagreement with the checked breaks. The by-hand rows (`agentsRunsAndReactionsOnlyBorrow`: a borrower giving on; `onlyAnOwner…`: lifting a rule; `aPermissionKeeps…`: an ownership's ids) are left for the next pass.
- For the core's next edition, beyond the items above: `narrowedTo` should take the meet of every narrowing, or `payloadOk` should refuse a narrowing wider than what is left. And a narrowing of an ended permission is taken today (`.mayEnd` does not ask that the id is live).
- After the prover (E_Permissions-prove.md): `onlyAnOwnerSetsARuleALimitOrASetting` kept its name and is now claimed only of `(run Table.v3 b₀ {} h).state`, the states a lane reaches from its empty line. The counterexample was an arbitrary state in which an agent holds an ended ownership named in `draftStanding`, which no history reaches. New pair: in a lane made from `{}`, its owner sets a limit standing on 11; agent 9 and person 4, standing on the same id, do not.

## After neon (check-neon-2.md, the six checked in Lean)

- Row 37 `agentsRunsAndReactionsOnlyBorrow` (a maker held by an agent): 1, already settled (`_false`, same cause).
- Row 39 `aPermissionIsEndedByOneOfFour` (a draft lane's outside id skips `stands`): 1, already settled (`_false`, same cause).
- Row 41 `aPermissionIsSeenByTheSameFour`: 1, already settled.
- Row 43 `aNarrowingKeepsTheIdAndCapsWhatWasLent`: break 1 (widening back) is 1. Break 2 is 3: the statement now also asks that a lend under the narrowing, and the narrowed permission, cover no more than the narrowing (`r.covers.within q.covers`), and that nothing's cover widens. That is false on the core (`Right.meet` drops the cover), so a line goes to next-edition. Pair: the exact act is taken; the refused half is left as a comment.
- Row 44 `whoMaySee`: break 1 is 1. Break 2 is 3: see must cover the whole part, both in the right and in any narrowing of it or above it. Exact-cover see reading the whole part is already in next-edition (1d). Pair: part-wide see sees; an exact give is taken; the refused half is a comment.
- Row 45 `aWriteNeedsTheRightToWrite`: 3. The draft disjunct now asks `i ∈ a.standsOn` (law 59), which is false on the core (a line goes to next-edition). Pair: the draft agent naming 777 is taken; naming nothing should be refused, left as a comment.
- Changed, for a prover: `aNarrowingKeepsTheIdAndCapsWhatWasLent`, `whoMaySee`, `aWriteNeedsTheRightToWrite` (the last was proved before; it is now false on the core).
