# B_Judging, stage 3 prove, tier 2 (run 5, frozen core 28c5f962)

Given: aTakenWriteIsWithinTheLimitInForce, anActComesThroughALiveSignInWay, anActStandsOnlyOnRightsSheHolds, aVerdictReadsHerStandingOnlyFromTheIdsItNames.
File: `proofs/Machine/Proofs/Ed4/B_Judging_Proofs2.lean` (namespace `Machine.Proofs.Ed4.B_Judging2`), imports tier 1's file.
Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.B_Judging_Proofs2` printed "Build completed successfully (27 jobs)". No `sorry`, no `native_decide`, no `axiom` (grep empty). `#print axioms` of the theorem (scratch `proofs/.lake/scratch/B_Judging2/ax.lean`, `lake env lean`): propext, Classical.choice, Quot.sound. Budget: the 50 tool rounds are spent.

## Proved (1)
- `anActComesThroughALiveSignInWay` (law 23, D1). Contract: yes (`judge_taken_backed`, `Backed_iff`, `siOf_ways`, `idsOf_*`), plus one new invariant of a reached base, `FirstKeyInv`, by `reachedBase_inv`/`baseStep_split` (tier 1's): the base's first started item is a key; while it has started nothing, its record holds no taken act and no policy of its base record holds a sign-in way. Its step (`taken_at_nil`): at an empty base a taken act is the deploy's first key (one start, a key), since a non-deploy act finds no way and a reaction's cause would be a taken act of the record. With it, `firstOwner = none` at a reached base means `started = []`. Run 4's second conjunct (`:system`) carried over unchanged.

## Proved false: none.

## Not closed (left out of the file)
- `aTakenWriteIsWithinTheLimitInForce`: not begun in this tier. Tier 1's half stands (`taken_write_core`, through the contract: `countFor … + counted starts ≤ limitInForce`). Still missing: tier 1's four invariants: (1) each started item keeps `countedTo` of the record entry that started it (its point existed when judged); (2) started ids are different; (3) the top of a lend chain is held by a person (I_Beside's need too); (4) `holder == sender` against `heldBy`.
- `anActStandsOnlyOnRightsSheHolds`: not begun. Worked by hand, not checked in Lean: probably false. `liveWith` (`Core.lean` about 1153) passes a stood-on item with `holder == .everyone` (D6). `namesAsHers` does not, so clause (1) fails for a taken act that stands on a give to everyone. Clauses 3 to 5 also read `seesItem` where the core reads `namesSee` (D13). A `_false` needs a reached history (a give to everyone, then another person's write on it). I did not try it: there were no tool rounds left. No line added to `next-edition.md`, because no Lean shows it.
- `aVerdictReadsHerStandingOnlyFromTheIdsItNames`: not begun. It needs the judge carried through `started ++ [it]` for an item of hers that no named id reads, the congruence the stuck tier needs for `aStoredRuleCanOnlyRefuse`.

## Recorded
- Rule 4: nothing proved false.
- Rule 5: anActComesThroughALiveSignInWay, contract yes (with `FirstKeyInv`).
- Rule 2: no line added to `R5/next-edition.md`.
- Change 6: no step died by evaluation. Nothing was evaluated (no `decide` on a history). One elaboration hit the heartbeat limit and was rewritten: a `match` on `starts` against `length = 1`, now a match on the list's shape. Scratch: `proofs/.lake/scratch/B_Judging2/` (t1.lean, ax.lean). One scratch rewrite went through a python one-liner (rule 11: Write/Edit only); scratch only, and no kept file was written that way.
