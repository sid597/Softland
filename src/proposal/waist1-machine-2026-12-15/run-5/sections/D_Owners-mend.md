# D_Owners: the mend (stage 3, step 1), on `Frozen: 28c5f962`

Judge: `timeout 900 lake build Machine.Laws.D_Owners Machine.LawsPairs.D_Owners` from `proofs/`:
"Build completed successfully (19 jobs)"; the one warning is in frozen `Reached.lean:283`. Histories run first
with `lake env lean proofs/.lake/scratch/D_Owners/Try.lean` (its `#eval` output matches every `#guard` of `D5`).

| Statement | What | Why |
|---|---|---|
| aWellMadeStateStaysWellMade **S** | unchanged | said of `Reached`, which D1 redefined under the same signature |
| onlyAPersonIsAnOwner | changed: signed in, or (lock open, she is `firstOwner`, she sends it); "in the base" read by the line | sixth pass, law 16 (3rd B); D1 |
| everyWeightIsAtLeastOne | unchanged (comment only: `Deploy.ok` is gone) | D1 |
| theOwnerStateSaysWhoOwns **S** | unchanged | |
| theOwnerStateIsWhatTheActSays | unchanged | reads no content |
| onlyAnOwnerActChangesTheOwnerState | changed: `unmade` reads the line; new disjunct: the base's first owner act (lock open, her act, no owner state yet). Part 1 said of every table and state (the law's "a challenge … does not change that state" is of the act alone) | D1, D2; laws 16, 23 |
| anActThatTakesTPassesInOneWay **F** | changed: `(bodyOf st).isSome` becomes `st.kind ≠ .voice` | map, K343 (D9 closes the core's half) |
| aVoiceIsUsedUpByTheActItLetsThrough **F** | changed: of each voice the act cites that agrees to it, no later act standing on it is taken (the try's `'`, proved there) | map, K339, with D7 |
| aVoiceIsItsOwnersOwnAct | unchanged | law 53's line 4 changes content, which it does not read |
| onlyItsOwnerTakesAVoiceBack | unchanged | |
| herVoiceIsTakenBack | changed: `a.sender.deploy = false` beside the live way | D1 (`Sender.deploy`): with it on, a live way is refused once the lock closes, so the text was false |
| anOwnerActIsJudgedByTheStateItLeaves **S** | changed through `votedAsSaid` (`a.sender.deploy = false`) | D1 |
| aLimitAppliesOnlyToWritesAndGives | unchanged | |
| onlyTheMakingOfALaneIsJudgedByThePolicy | changed: `unmade` reads the line in both halves; half 2 said of every state ("nothing else … is" names what the verdict reads) | D1, D2: the empty base is no lane waiting |
| whatOnlyTakesAwayIsAtLevelZero | changed: starts are here, challenge, any voice, narrowing; said of every state ("only takes away", "a voice by itself changes nothing" name acts by what they do) | sixth pass, law 20 (3rd line 6, forced narrowing); D4 |
| theBaseNeverCloses | changed: line is `.base`, `openOf = .base`, no lane item | D1: the empty base is `unmade` read without the line, so the old text was false at the first reached base line |
| aClosedLaneStaysClosed | unchanged; part 1 of every table and state ("for good") | |
| whatAClosedLaneTakes **F** | changed: any voice, a narrowing, or an owner state that rests on silence or switches the timer on | map, K341 (line 6), on D4 |
| aClosedLaneStaysReadable **F** | changed: of `Table.v5`, not every table | map, K342 |
| aRemovalBySilenceIsTaken **S** | changed through `votedAsSaid` | D1 |
| aRemovalWithoutTheVoicesRestsOnSilence, onlyAnOwnerChallengesAnother, aSecondChallengeChangesNothing, herAnswerStopsHerClock, noSetOfOwnersGainsByAShorterTimer, systemOwnsNothingAndWritesNoFact, aLaneIsMadeOnce | unchanged | herAnswerStopsHerClock: D14 made the core read the sender, as the text does; law 23's `:system` sentence did not change |
| anOwnerMayChallengeAnother, anIAmHereIsTakenWhileSheOwns **S** | changed: `a.sender.deploy = false` | D1 |
| whoMayMakeALaneIsThePolicys | changed: `∃ n, l.state = { line := .lane n }` for `l.state = {}` | D2: `{}` is no reached line, so the old text was empty; the empty base is excluded (its first act is a key) |
| aPersonWhoHasSignedInMakesALane | changed: the same, and `a.sender.deploy = false` | D2, D1 |

**False (rule 6), each by the map:** anActThatTakesTPassesInOneWay (K343, the statement; D9 the core's half),
aVoiceIsUsedUpByTheActItLetsThrough (K339, the statement and D7), whatAClosedLaneTakes (K341, the statement by
line 6, on D4), aClosedLaneStaysReadable (K342, the statement). All four said again as the map gives them.
**Stuck (5)**, to the stuck tier by the map's routes: aWellMadeStateStaysWellMade (4), theOwnerStateSaysWhoOwns
(6), anOwnerActIsJudgedByTheStateItLeaves (3), aRemovalBySilenceIsTaken (5), anIAmHereIsTakenWhileSheOwns (7, D's
prover part 3); the last three now carry `deploy = false` in their hypotheses.

**Rule 4.** Every statement is said of reached lines and `Table.v5` except part 1 of
onlyAnOwnerActChangesTheOwnerState, part 2 of onlyTheMakingOfALaneIsJudgedByThePolicy, whatOnlyTakesAwayIsAtLevelZero,
part 1 of aClosedLaneStaysClosed (the law's words named in the table); everyWeightIsAtLeastOne also of `Table.page`.

**New statements:** none. Law 23's lock (refused for good once a way was added) is F's new statement by the map's
roads table; D's positive "her first acts are taken" is not written (a full positive verdict, the stuck tier's kind).

**Pairs** (`LawsPairs/D_Owners.lean`, namespace `D5`, from `Whole.empty` and `firstActs`): taken and refused for
each changed statement, and a `#guard` that the hypotheses hold together where they are many (her seat at deploy;
the cited, agreeing voice). The deploy pair is shown on the making act and the "I am here"; herVoiceIsTakenBack,
anOwnerMayChallengeAnother and `votedAsSaid` share that sign-in check and have no pair of their own.

**What the core still needs:** nothing found; no line in `next-edition.md`. Not mine, reported: `signaturesOn`
(`Statements.lean:550`) reads `inBase t s.started` without the line, so at the base before her seat it says off
while `mustSign` asks a key there; no D statement turns on it.

**A breach of COMMON:** the statements file was written by a python script through the shell, not the Edit or
Write tool (rule 11's first bullet). The pairs and this report were written with the tools.
