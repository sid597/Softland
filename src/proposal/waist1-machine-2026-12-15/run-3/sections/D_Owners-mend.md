# D_Owners: the mend of the statements (stage 2)

Judge: `timeout 900 lake build Machine.Laws.D_Owners Machine.LawsPairs.D_Owners`, clean (15 jobs). Frozen core d7a609cc. No proofs. Every name kept; four new statements, two helper predicates.

## One row per statement
- `aWellMadeStateStaysWellMade`, `everyWeightIsAtLeastOne`, `theOwnerStateSaysWhoOwns`, `theBaseNeverCloses`, `aClosedLaneStaysReadable`, `noSetOfOwnersGainsByAShorterTimer`, `anIAmHereIsTakenWhileSheOwns` (P18 mark dropped, Q1), `aLimitAppliesOnlyToWritesAndGives` (now true of edition 2; note changed): unchanged, neon held them up.
- `onlyAPersonIsAnOwner`: neon wrong. In its fourth pass, law 16 asks for a key "when she is seated". A lane that turns signatures on later keeps a keyless owner, and the pair already records that reading. F047 (Q14, a new first key by T) is law 56's `keyLeave`, so it belongs to section F.
- `onlyAnOwnerActChangesTheOwnerState`: mended. The old tautology stays as the first part. A second part (v3, read through `judge`): a taken act that changes the owner state is the making of the lane, or takes T and stands on the state that was current.
- `anActThatTakesTPassesInOneWay`: mended (F040). It now covers an act that takes T or ends an ownership. Every start has a body, so no voices are smuggled. A cited voice hangs, is held by its seat's person, and names the current state where `voiceDiesWithState` holds. Needs `s.wellMade`. Pending marks dropped: Q3, Q11/Q16, Q1. The `contentOf` piece is Q13, below.
- `aVoiceIsItsOwnersOwnAct`: mended. The line must have an owner state, and the voice's `under` must name an owner state of the line. A dead voice is kept (law 53), and a pair shows it. The sender is the holder only where `voiceLent = false`, since edition 2 lets a lane lend voices, so the old form was false there. Neon's "an act of its own" (no bundling) is not stated: the core does not enforce it (see below).
- `onlyItsOwnerTakesAVoiceBack`: mended. Now said where `voiceLent = false`. The liveness half is the new `herVoiceIsTakenBack`.
- `anOwnerActIsJudgedByTheStateItLeaves`: mended (neon 47). `Backed` is replaced by `anOwnerActAsSaid` (the act's shape plus `seatsAccount`) and `votedAsSaid` (sender, way, signature, live voices for this content under x, held by seats), and the voices win. The question in the old pending mark is answered by the law's own words "the code holds no rule".
- `aRemovalBySilenceIsTaken`: mended (neon 46). Same two helpers in place of `Backed`, plus `removesBySilence`. L23 mark dropped.
- `onlyTheMakingOfALaneIsJudgedByThePolicy`: mended (F038). Added: two bases that differ only in cap, global rules and `lanesByRight` give the same verdict on every act on the fixed path that is not a making act. Ways, keys, persons and makers stay equal: the sign-in check and the draft's standing are law 19's and law 55's own.
- `whatOnlyTakesAwayIsAtLevelZero`: neon wrong. It is about the level by design, and the verdict is `mustTake`'s. A voice for a removal by silence does not only take away. The marks now point at their answers.
- `aClosedLaneStaysClosed`: mended (neon 32). The tautology stays as part 1. Part 2 (v3): every "open" a closed, well-made lane ever holds is ended.
- `whatAClosedLaneTakes`: mended (F041). A voice must be for an act that only takes away, for a removal by silence (`silentShape`) or for timer-on (`timerOnShape`). An act that switches the timer on is allowed (Q15). L23 mark dropped.
- `aRemovalWithoutTheVoicesRestsOnSilence`: unchanged. Neon wrong on both points. The clock is law 21's own function, pinned by `herAnswerStopsHerClock` and `aSecondChallengeChangesNothing`. Checking the voices is `anActThatTakesTPassesInOneWay`'s job.
- `onlyAnOwnerChallengesAnother`: mended. The liveness half is the new `anOwnerMayChallengeAnother`. L32 is answered in the core (F002).
- `aSecondChallengeChangesNothing`: unchanged, neon wrong (F039). Under law 21's fourth pass the fixed path's clock moves forward with every taken act, and a removal counts the later of the clock and its own stamp as now. So a second challenge moving the clock is the law. That a challenge cannot change the timer is now in `onlyAnOwnerActChangesTheOwnerState`. L32 mark answered.
- `herAnswerStopsHerClock`: mended (F042, Q4). Part 1: any taken act of hers on the fixed path stops her clock, where `stops` is the default before and after. Part 2: an act on a part, by anyone, changes nothing of her clock. A doc reference now points to `nonEscalation`'s fifth part, as the runner asked.
- `systemOwnsNothingAndWritesNoFact`: mended (F037). Added hand, voice, key, maker and vault. The "False of the core" note is dropped.
- `whoMayMakeALaneIsThePolicys`: mended (neon 72, F044/Q6). It now requires one owner state of one seat and no lend, and the sender must be the owner or one the base holds as making lanes for her. Step 0, Q6 and L28 marks dropped.
- `aPersonWhoHasSignedInMakesALane`: mended (neon 73). It now covers any owner state of one seat with 1 ≤ T ≤ weight and any settings. With signatures on, she signs with her key. The agent's making is `whoMayMake`'s, and its liveness is not stated.
- `aLaneIsMadeOnce`: unchanged. Neon is right that law 55's lane id from its maker is not modelled. That belongs to the core (below).

## New statements
`theOwnerStateIsWhatTheActSays` (F045, Q11 row 3), `aVoiceIsUsedUpByTheActItLetsThrough` (F046, Q13: no act with the same content is taken after it, by anyone), `herVoiceIsTakenBack` (law 53 liveness), `anOwnerMayChallengeAnother` (law 21 liveness). Helpers: `anOwnerActAsSaid`, `votedAsSaid`. Each has pairs in `LawsPairs/D_Owners.lean`, all of which pass. The helpers' hypotheses are Props, so their guards check only the decidable parts (`seatsAccount`, the voters win).

## Not stated / what the core still needs
- F043 (Q3): there is no statement that no table value lifts the three rules (policy change, handing, revoking another's key). The core keeps them under the `tInCode` flag, and "giving a permission is a default a lane may raise" has no data in a lane (`Power` is in `Table`).
- Law 53's "a voice is an act of its own": the core takes an act that starts a voice beside other items.
- Law 55's lane id (hash of maker and her pick): `Store` keys lanes by a raw `Nat` (Q9).
- Not checked: whether `whoMayMake`'s one-seat shape and the voice-holder clause hold in every reachable state. They are written as the laws ask, not proved.

## After the break (`D_Owners-break.md`: the ten checked in Lean)
- (a) Marked **False of the frozen core**, sentence kept, the fix named for the next edition: `aWellMadeStateStaysWellMade` (b4a, a lent hand; `hangsOnEarlier`), `aLimitAppliesOnlyToWritesAndGives` (b1, narrowing at level 2), `whatAClosedLaneTakes` (b7, `contentLevel` of an end nobody can make), `systemOwnsNothingAndWritesNoFact` (b2, `payloadOk` on a maker's holder).
- (a) Restated under law 53's default that a voice cannot be lent (`voiceLent = false`): `aSecondChallengeChangesNothing` (b8, on the owner state after `h`), `herAnswerStopsHerClock` part 1 (b9). What a lent voice does to the clock is the core's next edition.
- (b) Now said of a reached state. New helper `reachedLane`: a `Table.v3` run from a well-begun state with at most one "open". `anActThatTakesTPassesInOneWay` (b4b) also leaves out an act that stands on a lent piece of a hand, because `takesT`/`standsOnHandOf` misread it (LawsDefs, next edition). `herVoiceIsTakenBack` (b5) also asks `v.place = .fixed`. `aClosedLaneStaysClosed` part 2 (b6).
- (c) `whoMayMakeALaneIsThePolicys`: the second disjunct now asks for an agent. This makes it false of the frozen core (`mayMake` asks for no agent), and it is marked so.
- No disagreement with the ten. The four rows found by hand (9, 10, 12, 20) are not mended in this pass.
- After prover 1 (`D_Owners-prove-1.md`): `aVoiceIsItsOwnersOwnAct` is now said of a `reachedLane`. The prover had shown it false of a hand-made state whose owner state reads as none. The name is kept. New pair: `lane3` is well begun with one "open", and A's voice in a run from it is taken, held by A, hanging on 101, under owner state 100.

## After neon (`check-neon-2.md` §3 D; the nine checked in Lean, against `lawscheck-report.md`)
- `onlyAPersonIsAnOwner` (18): 4, neon is wrong. Law 16 in its fourth pass asks for a key "when she is seated", and a lane that opts in later keeps a seated owner. The doc now quotes the fourth-pass words.
- `theOwnerStateIsWhatTheActSays` (19): 4, neon is wrong. Its "never passes" side is not this statement's job: `anOwnerActIsJudgedByTheStateItLeaves` takes an owner act with any `os'`, voice defaults and `stops` included, and `counting` has one value.
- `anActThatTakesTPassesInOneWay` (20): 3, mended. The exemption now covers only an act that changes a piece of the policy on a lent hand of that same piece. A keyLeave start (law 56, Q14, by T) is added to what takes T.
- `aVoiceIsUsedUpByTheActItLetsThrough` (21): 1, already proved false for the same cause (`contentOf` drops voice starts).
- `anOwnerActIsJudgedByTheStateItLeaves` (24): 3, mended. `anOwnerActAsSaid` now asks for exactly one owner-state start, and the statement is said of a `reachedLane`. Pair: the act with a second, empty owner state is refused. The base is no longer covered.
- `whatAClosedLaneTakes` (28): 1, already settled (b7). Also mended: a removal by silence or a timer-on may stand only for the act's own owner-state start, so a voice smuggled beside it falls outside the statement (pair). Neon's liveness ask (a): taking the timer-on act is pinned only by a pair.
- `aRemovalBySilenceIsTaken` (29): 3, mended. Said of a `reachedLane`, and the helper fix above applies.
- `aSecondChallengeChangesNothing` (31): 1 for break 1, already proved false (`aSecondChallengeChangesNothing_false`: `timedOut`'s `since` once her seat changes). Neon is wrong on break 2: in law 21's fourth pass the clock moves forward by taken acts.
- `herAnswerStopsHerClock` (32): 3, mended. Both parts are said of a `reachedLane`, since neon's states are hand-made. It stays false of the frozen core for prover 5's cause (`stoppedBySent`), already in `next-edition.md`, and its doc now says so.
- Counts: 1: 3; 2: 0; 3: 4; 4: 2. Changed: anActThatTakesTPassesInOneWay, anOwnerActAsSaid (so anOwnerActIsJudgedByTheStateItLeaves and aRemovalBySilenceIsTaken), whatAClosedLaneTakes, herAnswerStopsHerClock, and onlyAPersonIsAnOwner (doc only).
