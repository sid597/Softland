# B_Judging after neon (run 5, stage 4)

Frozen core `28c5f962`. Neon's report: `R5/check-neon-4.md`, breaks W3, W4,
W5 (`proofs/.lake/scratch/neon-4/WeakABEFG.lean`) and W21
(`WeakExtra.lean`), all checked in Lean. None of the four is on
`R5/cause-map.md` or LawsCheck's list; W3 mirrors a cause on
`R5/next-edition.md` ("prove F tier 1"), but the break is of B's words, not
of the core, so it is not settled.

## After neon

- `anActComesThroughALiveSignInWay` (W3): **3, the statement is weak.** Its
  first case, `a.sender.who.isReaction = true`, let any stored reaction's act
  through, also one naming the deploy, so a judge taking such acts anywhere
  passed. Law 23 takes the deploy's outcome "only in the base, only from the
  base's first owner". Mended: `(a.sender.who.isReaction = true ∧
  a.sender.deploy = false)`. **Expected false on the frozen core** by the
  cause already on `R5/next-edition.md` ("prove F tier 1": `Backed` reads
  `isReaction` before `deploy`); the history is F's
  `Ed4.F_Identity.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false`
  (reaction 3's row sent with `deploy := true`, taken at lane 5). Neon's
  "omits law 30" half was not checked in Lean and was already named as a gap
  in the doc comment: left. Pair: `LawsPairs/B_Judging.lean`, `B5N`.
- `aGlobalRuleLooksOnlyAtTheAct` (W4): **3, weak.** Only a refusal in a
  rule's name was held to a row, so a judge refusing a give in the code's
  name whenever a global rule exists passed. Law 9: "A global rule judges
  rows only". Added a third clause: for an act that starts no row, any list
  of global rules in the base's policy gives the same verdict. Pair: `B5N`
  (person 1's give, taken with no rule, with `[.valueAtMost 10]`, the same).
- `aVerdictReadsHerStandingOnlyFromTheIdsItNames` (W5): **3, weak.** The
  added right had to have her as holder, so a right everyone holds (D6), which
  a person stands on as hers, was never added: a judge letting her write,
  naming nothing, while a give to everyone of write exists passed. Mended:
  `it.heldBy a.sender.who = true`, as `passingARightToAPersonNeedsTheRightToGive`
  reads it. Pair: `B5N` (a give to everyone added unnamed: her bare row is
  `.refused .backed` with it and without it). May turn false on the core by
  the settled D6 line on `maySee` (next-edition, "mend after the read · laws
  25, 35"), which still lets anyone see what everyone holds: not checked.
- `aTakenWriteIsWithinTheLimitInForce` (W21): **3, weak; and then false on
  the frozen core.** B's `countedTo` read "its lend" as the first right the
  reaction stands on and holds, on any part, as the core's `actRoot` does, so
  the statement agreed with the core where a reaction writing into part 5
  from owner 1's lend names person 4's part 6 lend first: owner 1's limit is
  passed and person 4's drained (law 44, "no shared pool exists that one
  party can drain for the others"; law 43, "the person at the root of its
  lend"). Mended in `countedTo`: the lend is one on the part the act writes
  in (`it.place == a.place`); among several there the first named is kept,
  a choice law 43 leaves to section L. The statement's words are kept.
  **To prove false**: `B5N`, checked by `#guard` (evaluation, not a
  theorem): after `hSetup` (7 taken), `rxWriteP4First` is answered
  `.judged .taken`, `countedTo` is `.person 1`, `writesCountedTo … (.part 5)
  (.person 1) = 3`, `limitOf (.part 5) = some 1`: 3 + 1 > 1. The cause is
  new: neon's `Bug2_ActRootHijack` (`actRoot`, Core.lean 1022-1025, reads
  `(stood a started).head?` across parts). Its line for next-edition, for the
  prover to write: in the readers' diff: not checked; one person and her
  agents reach it: no (owner 1, person 4 and a stored reaction); wrongly takes
  an act: yes.

Worked by hand: none in B.

## The judge

`timeout 900 lake build Machine.Laws.B_Judging Machine.LawsPairs.B_Judging`
(with A, F, G): `Build completed successfully (33 jobs)`; every new `#guard`
passed. Not built: `Proofs/Ed4/B_Judging_Proofs.lean`, `B_Judging_Proofs2.lean`,
which prove the old words of the changed statements.

## Recorded (rule 7)

Of neon's checked breaks in B: settled 0, core wrong 0, weak 4, neon wrong 0
(two of the four mended statements are expected false on the core, one by a
settled cause, one by a new one).

## For the prover

Changed: `anActComesThroughALiveSignInWay`, `aGlobalRuleLooksOnlyAtTheAct`,
`aVerdictReadsHerStandingOnlyFromTheIdsItNames`, `countedTo` (so
`aTakenWriteIsWithinTheLimitInForce`). To prove false:
`aTakenWriteIsWithinTheLimitInForce` (`B5N`'s history),
`anActComesThroughALiveSignInWay` (F's deploy history).

## For the arbiter

Nothing.
