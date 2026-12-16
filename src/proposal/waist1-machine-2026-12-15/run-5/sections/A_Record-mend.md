# A_Record, stage 3 mend (run 5, on `Frozen: 28c5f962`)

Opus, 16 December 2026. Files: `proofs/Machine/Laws/A_Record.lean`,
`proofs/Machine/LawsPairs/A_Record.lean` (new namespace `A5`, edition 4's
reached lines from `ReachedExamples.firstActs`/`wE`/`laneE`). Judge:
`timeout 900 lake build Machine.Laws.A_Record Machine.LawsPairs.A_Record`,
exit 0, no warning in either file (`proofs/.lake/scratch/A_Record/build2.log`).
Every "old words false" below is a `#guard` in `A5` that the build ran: checked in Lean.

## The nine statements

| Statement | This step | Why |
|---|---|---|
| everyJudgedActIsKept | **changed**: "new to the line" and the refused case hold a picked id's lane against `ownLaneOf t l` (the line's own number, the base's `code.baseLane`, or for a hand-written line the first taken id's lane), not `l.laneOf` | cause D2: `Line.answer` now refuses an id picked for another lane at a lane that has taken nothing; the old words claimed it judged (`A5`: at reached empty lane 5, `mkL 6` judged `.taken` by the gate, answered `.refused .code`) |
| theStateIsAFoldOfTheTakenActs | unchanged; said of every state | law 1 "an act in a line is never erased", law 2 "kept whether taken or refused" |
| aTakenActWritesOnlyAtItsOnePlace | **changed**: the `Table.v5` conjunct says `ended = s.ended ++ a.ends ++ used`, each used id one the act stands on (or above it in its chain of lends) that is a voice whose content is `Table.v5.idsOf a`, or a right whose right now covers one exact act; what it names still sits at its own place. Comment takes law 57's sixth-pass words | cause D7 (law 53: a voice is used up by the act it lets through; law 29). Old words false (`A5`: way 7 on the policy ends her voice on the fixed path). Law 57's "one person's record": comment only, the place `.person p` is the same. Said of every state: law 57 "an act has one place … each is judged at its own place" |
| anActIsJudgedAtTheLaterOfItsStampAndItsPlace | unchanged; said of every state | law 7 "never judges below them: an act is judged at the later of its own stamps and what its part has reached" |
| anActInTheBaseIsJudgedAtItsOwnPosition | **changed**: `b.length` → `b.length - 1` in both places; two conjuncts added: the act is `nextActAt Table.v5 b l` and its point exists (`b.length - 1 < b.length`) | cause D10, law 5 "it stamps only a base point that exists". Old words false (`A5`: the base after the first acts, person 4's key; `baseStep` ≠ `step` at `atBasePoint b.length`). Said of reached bases (D1's) |
| aVerdictReadsTheBaseAtItsJudgingPoint | unchanged; said of every state | law 3 "a verdict reads only" |
| aVerdictReadsOnlyThePersonsItNames | unchanged in words (comment only: law 16's sixth pass, D1, D15); its body went to `Policy.sameFor` in stage 1 (D15) and means the same as run 4's | law 16's lock is set by the judge from the state, off in a lane, so a lane still reads her standing only from the base's record. New pairs on an edition 4 reached lane (`A5`) |
| aSecondRunGivesTheSameTables | unchanged; said of every whole | law 3 "lanes have no order between them" |
| aResendChangesNothing | unchanged; said of every state | law 54 "an id is used once in a line" |

New definition (in the section's file, `LawsDefs.lean` frozen): `ownLaneOf`.
New statements: none.

## False and stuck

None of A's statements is proved false or stuck (`3-sections.md`'s table;
`LawsCheck.lean`). The cause map names none of the 10 in A.

## For the breaker

Read `everyJudgedActIsKept`, `aTakenActWritesOnlyAtItsOnePlace`,
`anActInTheBaseIsJudgedAtItsOwnPosition`. `aVerdictReadsOnlyThePersonsItNames`
changed text in this run only through stage 1's D15 move (same meaning).

## What the core still needs

Nothing found. Assumed, not checked: that `contentOf (Table.v5.idsOf a)` and
the content the judge compares a voice with agree for the acts a reached line
takes (the used clause is said of the kept act, as `State.take` is given it).

## Rule kept and broken

One breach of COMMON's write rule: the statement
`anActInTheBaseIsJudgedAtItsOwnPosition` was written by a python one-liner,
not the Edit tool (content as above). The first judge log went to
`proofs/.lake/scratch-A-build0.log`, outside the scratch folder.
