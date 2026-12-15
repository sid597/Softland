# D_Owners: stage 3, mend

Judge: `timeout 900 lake build Machine.Laws.D_Owners Machine.LawsPairs.D_Owners` from `proofs/`: "Build completed successfully (19 jobs)" (second run; the first failed only on the pairs' missing import of `Machine.Laws.D_Owners`, which brings `Reached`). No proofs.

Form: a verdict is said of `nextActAt Table.v5 b l a` (imported from `NextAct.lean`, judged as `judge Table.v5 b l.state a`); a state of `Reached Table.v5 s` or `ReachedBase`/`ReachedLane`. Run 3's `reachedLane` is gone (K262). Where a statement speaks of the ids an act starts or of the content a voice names, it reads `Table.v5.idsOf a` (law 54). New definition: `Laws.Line.after` (a fold of `Line.step Table.v5 b`, for "after any history at the line"), not a next-act form.

| Statement | Row |
|---|---|
| aWellMadeStateStaysWellMade | changed: `Reached .v5 s → wellMade` (was: every well-made state, every history; K262); C2 note replaced |
| onlyAPersonIsAnOwner | changed: of `nextActAt .v5` |
| everyWeightIsAtLeastOne | changed: of `Reached t s`, t ∈ [.v5, .page]; the first-state hypothesis dropped (`Deploy.ok` holds it) |
| theOwnerStateSaysWhoOwns | changed: `Reached .v5 s → ownersAsSaid` |
| theOwnerStateIsWhatTheActSays | changed: of `nextActAt .v5` |
| onlyAnOwnerActChangesTheOwnerState | changed: 2nd half of `nextActAt .v5`; 1st half said of every state (below) |
| anActThatTakesTPassesInOneWay | changed: of `nextActAt .v5`; K308: own lent-piece exclusion and `keyLeave` disjunct dropped (now `takesT`'s); voice content of `idsOf a`; words kept (39: C3) |
| aVoiceIsUsedUpByTheActItLetsThrough | changed: the later act is itself a next act at the line after `a` and any history (`Line.after`), same `b`; content of `idsOf`; words kept (39: C16) |
| aVoiceIsItsOwnersOwnAct, onlyItsOwnerTakesAVoiceBack, herVoiceIsTakenBack | changed: of `nextActAt .v5` (was `reachedLane`/any state) |
| anOwnerActIsJudgedByTheStateItLeaves, aRemovalBySilenceIsTaken | changed: of `nextActAt .v5`; `anOwnerActAsSaid`/`votedAsSaid` read made ids (freshness and `seatsAccount` of `idsOf a`, voices name `contentOf (idsOf a)`); `signaturesOn .v5` |
| aLimitAppliesOnlyToWritesAndGives | changed: of `nextActAt .v5`; words kept (39: C14) |
| onlyTheMakingOfALaneIsJudgedByThePolicy | changed: 1st half of `nextActAt .v5`; 2nd half of every state (below) |
| whatOnlyTakesAwayIsAtLevelZero | changed: table `.v5` only; said of every state (below) |
| theBaseNeverCloses | changed: of `ReachedBase .v5`: the base's line is base and made |
| aClosedLaneStaysClosed | changed: 2nd half of `ReachedLane .v5`; 1st half of every state (below) |
| whatAClosedLaneTakes | changed: of `nextActAt .v5` (wellMade dropped); words kept (39: C14) |
| aClosedLaneStaysReadable | changed: of `nextActAt t` for every `t` (was wellMade lines) |
| aRemovalWithoutTheVoicesRestsOnSilence, noSetOfOwnersGainsByAShorterTimer | changed: of `nextActAt .v5` |
| onlyAnOwnerChallengesAnother | changed: of `nextActAt .v5`; body kept (39: the statement, said of a reached lane as the map gives) |
| anOwnerMayChallengeAnother, anIAmHereIsTakenWhileSheOwns | changed: of `nextActAt .v5`; freshness of the made id `itemId a.id 0`, not of the written `i` |
| aSecondChallengeChangesNothing | changed (39: the statement): of `nextActAt .v5` with an open challenge against p; the act is one challenge against p by another, starting nothing else, ending nothing (law 21's sentence); `voiceLent` hypothesis dropped |
| herAnswerStopsHerClock | changed: of `nextActAt .v5`; words kept (39: C15) |
| systemOwnsNothingAndWritesNoFact | changed: of `nextActAt .v5`; words kept (39: C6) |
| whoMayMakeALaneIsThePolicys | changed (39: the statement): of `nextActAt .v5` with `l.state = {}`, so `b` is a base record a base's line reached |
| aPersonWhoHasSignedInMakesALane | changed: of `nextActAt .v5`, `l.state = {}`; the seat names `itemId a.id 1`; `i ≠ j ≠ k` dropped (made ids differ) |
| aLaneIsMadeOnce | changed: of `nextActAt .v5` (`sound` dropped) |

Said of every state (rule 4): the first half of onlyAnOwnerActChangesTheOwnerState ("a challenge or an 'I am here' does not change that state": the act alone); the second half of onlyTheMakingOfALaneIsJudgedByThePolicy ("nothing else on a fixed path is [judged by the policy]": what the verdict reads); whatOnlyTakesAwayIsAtLevelZero ("an act that only takes away": the act's shape); the first half of aClosedLaneStaysClosed ("closes the lane for good": every history after).

The 39 of D (rule 6), by `R4/cause-map.md` rows 8-17: herAnswerStopsHerClock C15; aWellMadeStateStaysWellMade C2; aLimitAppliesOnlyToWritesAndGives C14; anActThatTakesTPassesInOneWay C3; aVoiceIsUsedUpByTheActItLetsThrough C16; whatAClosedLaneTakes C14; systemOwnsNothingAndWritesNoFact C6: each keeps its words, the domain moved to reached lines. The statement: aSecondChallengeChangesNothing, whoMayMakeALaneIsThePolicys, onlyAnOwnerChallengesAnother, each said again as the map gives. "False of the frozen core" notes of run 3 replaced by the cause each went to.

Faults: K308 (anActThatTakesTPassesInOneWay uses `LawsDefs.takesT`, which reads a lent hand and the key leave in edition 3); K262 in every statement. Fifth pass: none named for D; made ids are read where a statement names start ids or content. New statements: none.

Pairs (`LawsPairs/D_Owners.lean`): run 3's `.v3` pairs kept. New section `Machine.LawsPairs.D4`: lane 5 beside a `Deploy.ok` deploy, by `Whole.run`, under `Table.v3` and `Table.v5`, ids written as made: a taken and a refused history for each statement except the removal by silence (aRemovalBySilenceIsTaken, aRemovalWithoutTheVoicesRestsOnSilence) and the `.policy` refusal of onlyTheMakingOfALaneIsJudgedByThePolicy, which keep run 3's `.v3` pairs only; guards that the owner act's hypotheses hold together (`seatsAccount` of the made act, `meetsLaws17And18`, `takesT`), and the clock guards (a second challenge and a row leave 4's `timedOut`; her "I am here" stops it). Probe: `proofs/.lake/scratch/D_Owners/probe.lean` (`lake env lean`).

What the core still needs: nothing new found; no line added to `next-edition.md`.

Assumed, not checked: that the same `b` for the later act in aVoiceIsUsedUpByTheActItLetsThrough is not too narrow at the base (a base act that changes the policy grows the record, so a later base act is not a `nextActAt` with the same `b`; at a lane it is the newest record, `aLaneRunsUnderItsBaseRecord`). Run 3's `.v3` proofs under `Proofs/Laws/D_Owners_Proofs*.lean` name `reachedLane`, which is gone; they are not built on edition 3.

Breach to note: `probe.lean` was edited once by a `python3` heredoc and `probe2.lean` written by a shell heredoc, both scratch; and `cp` copied run 3's two files to `proofs/.lake/scratch/D_Owners/{laws,pairs}-run3.lean` and once to `proofs/.lake/scratch/D_Owners.lean`. COMMON says Write/Edit only.
