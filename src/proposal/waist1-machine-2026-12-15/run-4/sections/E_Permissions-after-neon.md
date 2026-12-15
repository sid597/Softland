# E_Permissions, after neon (stage 4)

Neon's checked breaks of E (`R4/check-neon-3.md`, breaks 7, 16, 17; rows 60,
61, 65), each held against `R4/cause-map.md`, `R4/next-edition.md` and
LawsCheck's list first. None is settled there: each is a clause the
statement lacks, while the frozen core does what the law asks (neon's own
guards show the core refusing or keeping as the law says; only a mutant
passes).

## After neon

- **Break 7, `aWriteNeedsTheRightToWrite`: the statement is weak (3).** Not
  settled: C3 is the core's cause, and the core has it right
  (`draftNamed`, `Core.lean:1740`, asks `(find started o).isNone`); the
  statement's draft half did not. The history needs C1's lane half
  (`next-edition.md` line 17: a picked id's lane is not held to the lane), but
  the cause map says C3 "must not rest on that, since statements are also said
  of states" (`cause-map.md:136-138`). Mended: the draft half now asks
  `find l.state.started i = none` ("which the lane has not started").
- **Break 16, `eachOfTheFourCanEndAPermission`: the statement is weak (3).**
  Law 28: "can be ended by … The same four can see it." The judge answers an
  end of an item its sender does not see as `.live` (`Core.lean:2287-2288`,
  `hiddenIsMissing` true in `Table.v5`), so the four must see it as the judge
  reads it. Mended: the conclusion is `endBacked … = true ∧ seesItem s
  a.sender.who it = true`. It catches a core whose `seesItem` drops the
  giver's line (the one place a giver's see is). A mutant that rewrites
  `judge` itself to call another function is caught by the pair
  (`judge … giverEnds == .taken`), not by the statement: to say the judge
  takes the end would need a full positive verdict (the kind left stuck in D),
  which I judged out of reach for one prover.
- **Break 17, `aPermissionKeepsWhoGaveItAndWhatFrom`: the statement is weak
  (3).** The statement now covers every kind of `isPermission`: give, lend,
  release, hand. A give or a hand keeps `givenFrom = st.src` and
  `lentFrom = none`, and a lend or a release keeps `lentFrom = st.src`. This
  is the core's `State.take` (`Core.lean:2325-2327`), with `Table.v5`'s
  `lasts`: a lend or a release is `.whileSource`, so it hangs. A give or a
  hand takes the default, so it does not. The ownership half was not checked
  in Lean (neon's mutant touches release and hand only), so I left it; see
  below.

No break of E in neon's table is marked "worked by hand" as a break: rows 56
to 59, 62 to 64, and 66 to 68 hold, and row 69 is settled (K266). None was
taken.

## Pairs (`LawsPairs/E_Permissions.lean`, namespace `E4N`)

The pairs use neon's histories, built on `ReachedExamples`:

- **`hDraftClash` / `draftWriteEnded`.** `lendMkId` is in the draft standing,
  started in the lane, and not standing, and `judge` gives `.refused .live`.
- **`hGiver` / `giverEnds`.** Person 4 sees `g4to5` only through the giver's
  line: she is not its holder, holds no ownership, and the give does not hang
  and comes from `g1to4`. The end is `endBacked` and is taken.
- **`hRelBase` / `relAct`.** The release is answered as taken, and is kept
  under `itemId relAct.id 0` as `(.release, some person 1, none, some s1E)`.

A scratch check (`proofs/.lake/scratch/e-after-neon/Check.lean`, run with
`lake env lean`, exit 0) shows the guards are evaluated. The mutants' sides
print `false`, `false` and `some (person 5, false)`.

## The judge

`timeout 900 lake build Machine.Laws.E_Permissions
Machine.LawsPairs.E_Permissions`: "Build completed successfully (19 jobs)".

## For the prover (statements whose text changed)

- `aWriteNeedsTheRightToWrite`. The draft disjunct has the new
  `find l.state.started i = none`. It comes from `startBacked`'s `writeOk`:
  `draftNamed` filters by `(find started o).isNone`.
- `eachOfTheFourCanEndAPermission`. The new `∧ seesItem s a.sender.who it =
  true`. Each disjunct maps to one line of `seesItem`:
  - holder: the second line.
  - giver: the permission arm. It needs `!it.hangs` for a give on a reached
    state, from `lasts`.
  - lender above: the ancestors arm.
  - `ownsLive`: the first line. It needs `stands` to imply not ended.
- `aPermissionKeepsWhoGaveItAndWhatFrom`. The hypothesis now has four kinds.
  The from-clauses are split by kind and need the kind's `hangs` from `lasts`
  (`startBacked`).

## Recorded (rule 7)

Of neon's 3 checked breaks in E: 0 settled, 0 core wrong, 3 weak, 0 neon
wrong.

## For the arbiter

- Neon wrong: none.
- A reading, not a count: law 26, "every permission, an ownership among them,
  … keeps the name of who gave it". The core keeps `giver = none` for an
  ownership (`Core.lean:2325`, `isPermission` excludes it). Who gives an
  ownership (the maker of the lane, or T of the owners in an owner act) and
  what it is "given from" is not settled by the law's words. It was not
  checked in Lean, and is not stated.
