# D_Owners: prove, second half (first try, sonnet, 45 rounds)

File: `proofs/Machine/Proofs/Laws/D_Owners_Proofs2.lean` (does not import the other session's file). Judge: `lake build Machine.Proofs.Laws.D_Owners_Proofs2` clean; no `sorry`, no new axiom, no `native_decide` (concrete facts by `decide +kernel`; `#print axioms` shows only the standard ones).

## Proved (2 of 18)
- `whatOnlyTakesAwayIsAtLevelZero`: run-2 proof (ADOwners) as it stood.
- `aClosedLaneStaysReadable`: run-2 proof (ADClock), mended for `State.take`'s root argument and `rightNow` (new lemma `rightNow_some`).

## Proved false (3, named `_false`)
- `systemOwnsNothingAndWritesNoFact_false` (break b2: a maker held by `:system`, in the base).
- `whoMayMakeALaneIsThePolicys_false` (break b3: `:system` makes a lane for person 4 on a base row `(:system, 4)`; the statement asks for an agent).
- `whatAClosedLaneTakes_false` (break b7: a voice for an act that ends the owner state is taken in a closed lane; the new fact needed is that `isRemovalBySilence` needs `a.ends ≠ []`).

## Not closed (13)
`onlyTheMakingOfALaneIsJudgedByThePolicy`, `theBaseNeverCloses`, `aClosedLaneStaysClosed`, `aRemovalBySilenceIsTaken`, `aRemovalWithoutTheVoicesRestsOnSilence`, `onlyAnOwnerChallengesAnother`, `anOwnerMayChallengeAnother`, `aSecondChallengeChangesNothing`, `herAnswerStopsHerClock`, `anIAmHereIsTakenWhileSheOwns`, `noSetOfOwnersGainsByAShorterTimer`, `aPersonWhoHasSignedInMakesALane`, `aLaneIsMadeOnce`.

## Where it stuck (for the next session)
- A port of run 2's `ADRecord`/`ADOwners`/`ADMustTake`/`ADClock` is in `proofs/.lake/scratch/D_Owners/old.lean` (git-ignored). With `judgeWith` mended for the new `judge` (draft standing, hidden-is-missing, `viewOf` with agents) and the extra `sent` argument added to `bySilence`, `removesBySilence`, `restsOnSilence`, `tBacked`, `startBacked`, `endBacked`, the helper section errors left are: `lineStep_congr`, `runBase_last` (step now reads the base's agents through `actRoot`), `levelAt_of_start` (levelAt now has a second disjunct, `timerOnShape`), `tBacked_parts` (voice payload test changed), `oneOwner_start` and `endBacked_tBacked` (`startedBy`/`endedBy` are now read through `codeStarter`/`codeEnders`, not the entry), `takesT_tBacked`, `winningOrHanded_start` (gone), `openChallenges_*` and `start_holder` (clock now `openChallengesBy` with `stops`, `stoppedBySent`; a voice can be lent: `voiceLentBy`).
- The statements `herAnswerStopsHerClock` and `aSecondChallengeChangesNothing` changed shape (conjunction, lend hypotheses), so run 2's proofs need a rewrite on `openChallengesBy`/`timedOut`, not a patch.
- `theBaseNeverCloses`, `aClosedLaneStaysClosed` (old proofs use a `stood` membership that no longer typechecks), `aPersonWhoHasSignedInMakesALane` and `anIAmHereIsTakenWhileSheOwns` (need `startBacked`'s `codeStarter` match) were not started beyond reading the errors.
