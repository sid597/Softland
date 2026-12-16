# G_PartsReading after neon (run 5, stage 4)

Frozen core `28c5f962`. Neon's report: `R5/check-neon-4.md`, breaks W9 and
W10, both checked in Lean (`proofs/.lake/scratch/neon-4/WeakABEFG.lean`,
`W9_G_EndedSeeReplaces`, `W10_G_OnePlace`). Neither is on the cause map,
`next-edition.md` or LawsCheck's list.

## After neon

- `replacesNamesARowOfItsCellAndNeedsSee` (W9): **3, the statement is
  weak.** The see right the act names was not asked to stand, so a judge
  taking a replacing row that names only an ended see, while she holds
  another live see she does not name, passed. Law 39 ("needs see") read
  with law 59 (her standing from the ids she names). Mended: the named right
  also has `stands l.state.started l.state.ended i = true`. Pair:
  `LawsPairs/G_PartsReading.lean`, `G5N` (neon's `lG`: g1 see and write, g2
  see, r0, g2 ended, 5 taken; she may see part 5, g2 does not stand, and
  `repOnDeadSee` is `.refused .live`).
- `anActHasOnePlace` (W10): **3, weak.** The first half held of every place
  whatever a line does; the second asked only that other clocks stand still,
  so a line taking a sign-in way at the policy in a lane, kept at the fixed
  path's clock, passed. Law 57: "one part of its lane or the lane's fixed
  path, and in the base also the base's policy or one person's record … Each
  is judged at its own place." Mended: the type tautology is replaced by "at
  a line that is not the base, an act the line takes is on a part or the
  fixed path"; the clock clause is kept; a third clause says the point the
  line keeps for a judged act is the later of its stamp and its own place's
  clock, or its own stamp (a writer who may not see). Pair: `G5N`
  (`policyActInLane` at lane 5: `[.taken, .refused .backed]`; its kept point
  is read from the policy's clock or its stamp).

Worked by hand: none in G.

## The judge

`timeout 900 lake build Machine.Laws.G_PartsReading Machine.LawsPairs.G_PartsReading`
(with A, B, F): `Build completed successfully (33 jobs)`; every new `#guard`
passed. Not built: `Proofs/Ed4/G_PartsReading_Proofs.lean`, which proves the
old words of both.

## Recorded (rule 7)

Of neon's checked breaks in G: settled 0, core wrong 0, weak 2, neon wrong 0.

## For the prover

Changed: `replacesNamesARowOfItsCellAndNeedsSee`, `anActHasOnePlace`. To
prove false: none known. The third clause of `anActHasOnePlace` reads the
record entry's `point` against `judgingPoint`'s two branches (Core.lean
2368-2370); the first needs that the table's `sits` refuses a policy or
person place in a lane.

## For the arbiter

Nothing.
