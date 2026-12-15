# B_Judging: the statements mended (stage 2)

Against the frozen core `d7a609cc`. Judge: `lake build Machine.Laws.B_Judging Machine.LawsPairs.B_Judging`, clean.

## Each statement

| statement | row |
|---|---|
| `theBaseJudgesAnActByItsNewestPolicy` (3, 7, 30) | unchanged: neon holds it up |
| `anActComesThroughALiveSignInWay` (9, 23, 30) | mended (neon 65): the `:system` exemption now covers only the door's own acts, which start only vault entries and end nothing. The law-30 half ("ends no ownership or permission") is F's statement, said in the comment. New pair: a `:system` row, with or without standing, refused |
| `aTakenRowMeetsEveryRule` (9, 13, 39) | neon wrong (58/59): flipping `rulesBySee` or `staleIsARule` only refuses more, and law 9 ("a lane can lift none of it") allows that. That a part's `.stale .never` lets a write through is law 13/39's statement, in C (F036) |
| `aTakenWriteIsWithinTheLimitInForce` (9, 19, 43, 50) | mended (neon 14, F033): it now uses its own count, not `countFor`. That count (`writesCountedTo`) covers the rows, gives, lends and releases that stand in the part and that a taken act in the line's record started, where that act's sender has the same root (`countedTo`: a person is her own root; an agent's root is the person the policy says it belongs to). Stated over a `Line` with `answer`, only for acts in a part. Pending section L stays. New pairs show it evaluating |
| `aGlobalRuleLooksOnlyAtTheAct` (9) | mended (neon 66/67): adds "only into the base's policy" (`a.place = .policy`) and "judges rows only" (`.refused .rule` → the act starts a row). Rules given no rows are already in `aTakenRowMeetsEveryRule`. New pair: a global rule into a lane part is refused |
| `anIdComesFromItsSenderAndItsCause` (42, 54) | mended (neon 67/68): the split is now on `isReaction` instead of `cause`: a reaction's act has a cause and a `.caused` id; anyone else's act has no cause and a `.picked` id. Pending L26/L30 stays. Opacity and the lane's id: neon is right about the law, but the model has no hash (see "the core") |
| `aBasePointCountsTheActsThatChangeThePolicy` (5, 7) | **new** (F035, Q11 row 2): a base act adds a point exactly when it is taken and its place is the policy or a person's record; the point is the policy after it. An act that adds no point leaves `policyOf` unchanged. Pairs: the voices add no point, a taken end of a way adds one, a refused rule adds none, a taken rule adds one |
| `anActStandsOnlyOnRightsSheHolds` (59) | **new** (F067, F017): for a taken act, each id it stands on is either started or part of its draft standing. None is a row, and each right among them (ownership, given, lent, release, hand) is held by the sender. Pairs: taken; B names A's ownership → refused `.backed`; naming a row → refused `.live` |
| `aVerdictReadsHerStandingOnlyFromTheIdsItNames` (59) | **new**, **pending a question of this stage** (below). Adding a fresh permission or hand that she holds, under an id the act does not name, nothing hangs on, and counted to another root, leaves `judge` unchanged. Pairs: D holds 301 and 304. Naming nothing she is refused, naming 301 she is taken; a `#guard` shows the hypotheses holding together |

Name changes: none. Of the old statements, 4 keep their names with new shapes: `anActComesThroughALiveSignInWay`, `aTakenWriteIsWithinTheLimitInForce` (now over `Line`), `aGlobalRuleLooksOnlyAtTheAct` and `anIdComesFromItsSenderAndItsCause`. Their proofs in `Machine/Proofs/Laws/ADRecord.lean` (lines 273, 339, 368, 386) are against the old shapes and must be redone in the prove stage. New helpers in `Machine.Laws`: `countedTo`, `writesCountedTo`, `isHeldRight`. The pairs file now imports `Machine.Laws.B_Judging`.

## The question law 59 raises (for the runner)

Law 13 runs a part's rule on what the sender may see, and law 36 hides from her what she may not see. Law 59 says a verdict reads her standing only from the ids the act names. Is that seeing read from the named ids, or from every right she holds? Checked by evaluation (scratch, `proofs/.lake/scratch/b59.lean`): D stands on a write-only right, and part 5 has a rule that reads the part (`rowsAtMost 9`). Without an unnamed see right she is refused `.rule`; with one she is taken. So the core reads `maySee` from rights she does not name. The statement follows law 59's words and is **false on today's core** until this is answered.

## What the core still needs (next edition)

- `Backed` checks the holder only for an ownership, given or lent right that is named. A named release or hand held by someone else is not refused unless something else uses it. `anActStandsOnlyOnRightsSheHolds` asks for all five kinds (not tested by evaluation).
- `maySee` / `seesItem` read every right she holds (the question above).
- `countFor` leaves out `.release`, and it reads the root that the gate stamps. The new statement counts releases. If the core keeps leaving them out, the statement is false (law 19: is a release a give?).
- `Backed` lets `:system` through with no sign-in check, whatever it starts. The mended sign-in statement holds only if `:system` cannot stand on anything. `systemOwnsNothingAndWritesNoFact` (D) is known false: a lend to `:system` is taken.
- Law 54 / Q9: `ActId.picked` carries the lane inside the id, and the model has no hash. The 16-byte opaque id, "the lane is not inside it" and a lane's own id cannot be stated until the core models the id as a digest with the pick riding beside it.

## After the break (`B_Judging-break.md`, all marks checked in Lean)

- K1, mended: `aTakenWriteIsWithinTheLimitInForce` is now said of `run Table.v3 base s h`, a line that a history reaches.
- K2, mended: `countedTo` now takes the act. A run or stored reaction (and an agent the policy does not list) is counted to the person at the root of its lend, found by walking `src` up from the first right it stands on and holds (`rootOfLend`). New pair: agent 9 is counted to D and refused `.limit` under the cap of 1.
- K5, mended: every act that is not a reaction carries a way the base holds, `:system` included. `:system`'s act starts only vault entries and ends nothing. **False on the frozen core**: its `Backed` asks no way of `:system`, so the core needs that check.
- K3, disagreement, kept: a `Line` does not know its lane's number, so "the lane inside the id" cannot be stated over a line. It is a core finding: nothing ties the picked id's lane to the lane the act arrives in. Stating it needs the store's step, or the hashed id of Q9.
- K4, mended: each id stood on must `stands` (still stands, up its chain), not merely be started. New pair: D's row on 301 is taken, and refused `.live` once 301 is ended.
- K6, mended: ownership is added to the kinds. The statement stays **false on the frozen core** (the unnamed see right or ownership moves a `.rule` refusal to taken) and stays pending on the question above. Not mended: the by-hand point that an unnamed right of hers being ended is also "nowhere else" (not checked in Lean).
- Judge after the mend: `lake build Machine.Laws.B_Judging Machine.LawsPairs.B_Judging` clean.

## After the prove stage

- `theBaseJudgesAnActByItsNewestPolicy` and `aBasePointCountsTheActsThatChangeThePolicy` (names kept) now take the hypothesis `BaseStart s`: every item `policyOf` reads from (`isPolicyKind`) sits in the policy or in a person's record. Both statements run `runBase` from `s`, so "a reached state" here means a history run from a start like that, not `run` as in the limit statement. New pair: `aBase3` meets the hypothesis. This assumes no taken act in a part can end a policy item of a well-placed state; that is not checked.
- After the second prover: both statements also take `s.sound = true`, beside `BaseStart s`. The only counterexample left was an unsound start where two items share an id, and the `_ofSound` theorems in `B_Judging_Proofs2.lean` prove both statements under soundness. New pair: `#guard aBase3.sound`. `aTakenWriteIsWithinTheLimitInForce` is unchanged and stays false on the frozen core, which counts no release.

## After neon (`check-neon-2.md` §3 B; each break checked in Lean)

- `anActComesThroughALiveSignInWay`: **1**. Both breaks (a vault entry through a bad way, and an unsigned owner act by `:system`) have the proved cause: `Backed` asks no way of `:system`. The doc no longer promises a law-30 statement "in F" (there is none): it now names the gap.
- `aTakenWriteIsWithinTheLimitInForce`: break 1 (release) is **1**. Break 2 is **3**, mended: each item is counted to its act's root under the policy at the point that act was judged (`base.at j.point.base`). Break 3 is **3**, mended: `rootOfLend` walks up the lend chain to its top. Too weak, **3**, mended: items of the starting state count by the root they carry, and ended writes count, as `countHeld` is off in v3; the false doc line about that is fixed. New pair: agent 10 on a two-lend chain is counted to D.
- `aGlobalRuleLooksOnlyAtTheAct`: **3**, mended: adds `inBase Table.v3 s.started = true`. New pairs: a global rule sent to `.policy` in a lane is refused, and `inBase` is false of `lane3` and true of `aBase3`.
- `anIdComesFromItsSenderAndItsCause`: the lane is **4**, the K3 disagreement kept (a Line has no lane number; already in `next-edition.md`). "Nobody else can use her ids" is **3**: new statement `nobodyElseUsesHerIds`. New pair: D's act under A's id is refused, A's act under it is then taken, and her resend is answered again.
- `anActStandsOnlyOnRightsSheHolds`: breaks 1 and 2 (release, hand) are **1**, the proved cause (`Backed`'s holder check). Break 3 (a draft id that is also a row) is **2**: marked in the doc and added to `next-edition.md`. Maker is **4**: in a draft an agent stands on its person's right to make lanes (law 55). "None where it needs one" is **4**: `aVerdictReadsHerStandingOnlyFromTheIdsItNames` carries it, with its pair.
- `aVerdictReadsHerStandingOnlyFromTheIdsItNames`: break 1 (`maySee`) is **1**. Break 2 (`seatsAccount` reads every live ownership) is **2**: marked in the doc and added to `next-edition.md`. Too weak (`hangs = false`) is **3**, mended: a hanging lend or release is allowed when its source is started. New pair: a hanging lend on 301.
- Judge after: clean. Changed: `aTakenWriteIsWithinTheLimitInForce` (`writesCountedTo` now takes the BaseRecord), `aGlobalRuleLooksOnlyAtTheAct` and `aVerdictReadsHerStandingOnlyFromTheIdsItNames`, plus the new `nobodyElseUsesHerIds`. Only their docs changed: `anActComesThroughALiveSignInWay` and `anActStandsOnlyOnRightsSheHolds`.
