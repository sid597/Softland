# E_Permissions: the mend (stage 3, the pilot), on `Frozen: 28c5f962`

Judge: `timeout 900 lake build Machine.Laws.E_Permissions Machine.LawsPairs.E_Permissions`:
"Build completed successfully (19 jobs)"; one warning, in frozen `Reached.lean:283`
(an unused simp argument), not this section's. Histories first run with
`lake env lean proofs/.lake/scratch/E_Permissions/Try.lean`.

## The statements (`proofs/Machine/Laws/E_Permissions.lean`)

| Statement | What | Why |
|---|---|---|
| passingARightToAPersonNeedsTheRightToGive | changed: the source is held by her or by everyone (`it.heldBy a.sender.who`) | sixth pass, law 24; D6: a person gives from a give to everyone that carries give (Lean: `E5`, taken) |
| onlyAnOwnerGivesToEveryone | new: a taken give to everyone comes from a live ownership of the sender's own, named, whose right now carries give | sixth pass, law 24 (3rd line 7); D6. A lend to everyone is not said: the law is silent, the map refuses it (ledger row 1) |
| agentsRunsAndReactionsOnlyBorrow | changed: a give goes to a person or to everyone | D6: the old text is false on the core (a give to everyone is taken, `E5`); law 16 (first acts judged) needs no change of words |
| anOwnerHoldsEveryPartOfHerLane | unchanged | law 28 and its core did not move for an owner |
| aPermissionIsEndedByOneOfFour | changed: (1) the giver is `it.giver`, with the source held by her or by everyone; (2) new half: a permission the step ends and the act does not name is a cover of one exact act that reaches this act and that it stands on or sits above what it stands on | D6 (giver); D7 (`State.take` ends `usedBy`), as the map names |
| eachOfTheFourCanEndAPermission | changed: the see half reads `namesSee s a it` (was `seesItem`); the giver as above | D13: the judge reads `namesSee` (`Core.lean:2513`), so `seesItem` no longer tied the statement to the judge; D6 |
| whoMayEndAPermissionMaySeeIt | unchanged | reads `rightsSeenBy`, which D6 changed; the statement's words still say law 28 |
| aPermissionIsSeenByTheSameFour | changed: holder by `it.heldBy who`; giver by `it.giver = some who` with the source held by her or everyone | D6 |
| anOwnershipIsEndedOnlyByAnOwnerAct | unchanged | |
| aPermissionIsOnOnePartAndGivesWhatItSays | unchanged; parts 2 and 3 of every item / every table (rule 4: "a permission covers" names no state; part 3 holds of every table) | |
| aPermissionKeepsWhoGaveItAndWhatFrom | unchanged | |
| aNarrowingKeepsTheIdAndCapsWhatWasLent **S** | unchanged; stuck, the map's route 8 (two invariants had, one new: a lend sits on its source's part), E's prover | |
| whoMaySee | changed: a right she holds is hers or everyone's (`it.heldBy who`) | D6, laws 24, 25 (the map names it) |
| aWriteNeedsTheRightToWrite | unchanged | |
| onlyAnOwnerSetsARuleALimitOrASetting | unchanged | |

Rule 4: every statement is said of reached states and `Table.v5`, but the
second and third parts of `aPermissionIsOnOnePartAndGivesWhatItSays` (as before).
Rule 6: E has no false statement; its one stuck is above. No pending marks were left to drop.

## The pairs (`proofs/Machine/LawsPairs/E_Permissions.lean`, namespace `E5`)

On E4's lane 5 under `Table.v5`; `ok Table.v5 hAll` with all taken shows the
hypotheses hold together. Taken and refused for each changed or new statement:
give to everyone by the owner / by a person with give; give from everyone's give
with give / without; give to everyone / lend to everyone / lend from it; the giver
ends / a person naming nothing does not; `namesSee` and `endBacked` of the giver;
who sees the everyone give (persons yes, agent no); maySee by everyone's give and
not once it is ended. Not paired: the D7 half of `aPermissionIsEndedByOneOfFour`
(a used cover of one exact act); its histories are `Edition4Pairs.lean`'s D7 guards.

## False on the frozen core (checked in Lean, guards marked "the core's" in `E5`)

- `aPermissionIsEndedByOneOfFour`, `aPermissionIsSeenByTheSameFour`: a person who
  only holds a give to everyone ends (taken) and sees a give another person made
  from it. Two new lines in `R5/next-edition.md` (mend E (pilot)).
- `whoMaySee`: `maySee` lets an agent and a stored reaction see by a give to
  everyone. Already a line of `next-edition.md` ("mend after the read · laws 25,
  35 · D6"); the statement takes law 25's reading, which `Item.heldBy` states.
- `eachOfTheFourCanEndAPermission`: not broken by these; `seesItem` (unread by
  the judge) does not show the giver her give from everyone's give.

## What the core still needs

The two lines above: read the giver as `it.giver` in `endBacked`'s `.giverById`,
`namesSee` and `Line.rightsSeenBy`; and the earlier `maySee` line.
