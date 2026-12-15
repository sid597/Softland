# G_PartsReading after neon (run 4, stage 4)

Neon's G breaks (`R4/check-neon-3.md`), all "the statement is weak", all
checked in Lean (`proofs/.lake/scratch/neon-3/Break_G_H_I_J_T_U.lean`): 10, 11,
18. Each was first held against `R4/cause-map.md`, `R4/next-edition.md` and
LawsCheck's list (rule 6). None is there: the map's row 31 (C3) is a draft
lane's standing, not see read from a right she does not name; K261 is
aStaleWriteIsRefusedByDefault's fault, not this statement's; `next-edition.md`
L22 is a stored reaction's receipt, not an agent the base keeps for nobody;
nothing on the map or in the list names `Line.hersToLearnAt`.

## After neon

- Break 10, `replacesNamesARowOfItsCellAndNeedsSee` (laws 39, 59): **3, the
  statement is weak.** It asked `maySee`, see on any right she holds; law 59
  reads her standing from the ids she names only. Mended: a conjunct added,
  one of `a.standsOn` is hers and its right on the part now sees the part
  (`seesPart`), the test `namesHers` and `startBacked`'s `seeOk` make. Words
  of law 39 kept; `maySee` kept beside it.
- Break 11, `aReceiptIsReadByItsSenderAndTheOwners` (laws 40, 60): **3, the
  statement is weak.** Its hypothesis held only acts of persons and of agents
  the base keeps for a person, and its comment still said the core gives an
  agent kept for nobody to the lender (stale since C12). Mended: a second
  conjunct, for an agent the base keeps for nobody at the judging point, the
  receipt (root `.agent n`) is read by persons exactly when owners, and by any
  party exactly when the agent itself or an owner. The comment says so; the
  stored reaction stays "not said here" (L22).
- Break 18, `whatJudgesAWriterIsHersToLearn` (law 36): **3, the statement is
  weak.** It read only `Line.hersToLearn` and its comment said the cap and
  global rules were not in any read (stale since C20). Mended: two conjuncts
  added. For the next act at a reached line judged at the base's newest point
  (`b.length ≤ judgingPoint.base + 1`), `Line.hersToLearnAt` is the part's
  limit and act-only rules as `viewOf` gives them and the cap and global
  rules of `b.at` the judging point's base, the policy `judge` reads
  (`Core.lean` `judge`: `let pol := base.at now.base`). And for two reached
  lines under one base that agree on everything but rows, `hersToLearnAt`
  agrees. An act judged at an older base point is not covered: the read is of
  the newest point (said in the comment).

No break was settled, none is "the core is wrong", none "neon is wrong".
Nothing to prove false.

## Pairs

`proofs/Machine/LawsPairs/G_PartsReading.lean`, namespace
`Machine.LawsPairs.G4N`, on neon's own reached histories (fixtures copied
under new names):

- 10: `hRep`: `maySee` person 4 part 5 is true, `namedSee` of the row
  standing only on the write-only give is false, the core refuses it
  `.live`; standing on both gives, `namedSee` holds.
- 11: `hUnrec`: the agent is kept for nobody at the judging point, the row is
  refused `.backed`; the receipt `jUn` (root `.agent ⟨4, 9⟩`) is in owner 1's
  and the agent's read, not in person 4's by either read.
- 18: `hCap`: `hersToLearn` gives `(none, [])`; `hersToLearnAt` gives cap 3
  and `[.valueAtMost 10]`, equal to `b.at` the judging point's base, for a row
  stamped at the newest base point.

## The judge

From `proofs/`: `timeout 900 lake build Machine.Laws.G_PartsReading
Machine.LawsPairs.G_PartsReading`: "Build completed successfully (19 jobs)",
every `#guard` passing.

## For the prover

Statements whose text changed: `replacesNamesARowOfItsCellAndNeedsSee` (new
last conjunct), `aReceiptIsReadByItsSenderAndTheOwners` (now `(old) ∧ (agent
kept for nobody)`), `whatJudgesAWriterIsHersToLearn` (now four conjuncts, the
last two about `hersToLearnAt`). All three are expected true on the frozen
core (by hand: the first from `namesHers`'s `seePart` on a taken act; the
second from `Line.step`'s root `actRoot … = .agent n` when `find?` is
`none`, and the filters of `seenBy`/`seenByParty`; the third by unfolding
`hersToLearnAt` and `BaseRecord.at` with `min`). None proved here.

## For the arbiter

Nothing.

## Recorded (rule 7)

Neon's checked breaks in G: 3. Settled 0, core wrong 0, weak 3, neon wrong 0.
None was worked by hand only.
