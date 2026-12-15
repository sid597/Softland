# D_Owners: prove, fifth file (opus, six statements)

File: `proofs/Machine/Proofs/Laws/D_Owners_Proofs5.lean` (namespace `Machine.Proofs.D5`; imports only `Machine.Laws.D_Owners`, no other D proof file). Judge: `timeout 900 lake build Machine.Proofs.Laws.D_Owners_Proofs5` completed successfully. There is no `sorry`, no new axiom and no `native_decide`. `#print axioms` shows only `propext`, `Classical.choice` and `Quot.sound`. The concrete facts are proved by `decide +kernel`. The helpers were written fresh here: `taken_parts`, `backed_starts`, `startBacked_ownerState`/`_lane`, `not_unmade_of` and `kind_of_statesOf`. Nothing was taken from `old.lean`.

## Proved (3)
- `noSetOfOwnersGainsByAShorterTimer`: an owner-state start is `.winning` in code. Birth is ruled out because an owner state exists, so the line is not unmade. That leaves `tBacked`. Its `bySilence` branch needs one start whose state equals `{os with seats, T}`, so the timer is unchanged. Only `wins` is left.
- `aLaneIsMadeOnce`: a lane start is `.making`, which gives `makes` (so unmade) and one lane start. After the step, the first lane is the new one. Its id is new (`liveWith`). It is not in `s.ended` (`sound`) and not in `a.ends` (an end is already started).
- `anIAmHereIsTakenWhileSheOwns`: shown by unfolding `judge` with the table's facts for `.here` (fixed, mark, `.herself`, level 0, naming never). The signature branch is closed through `signaturesOn = inBase || …` when the line is not unmade.

## Proved false (2, named `_false`)
- `herAnswerStopsHerClock_false` (first conjunct). Owner 1 is challenged by 2. She then ends, on the fixed path, a lend to her agent 9 that hangs on her ownership (`endedBy` `.oneOwner`). The act is hers, taken, on the fixed path, and `stops = FixedAct.all` before and after. It starts no answering item and ends neither a voice of hers nor the lane, so `stoppedBySent` misses it and `timedOut (some 0) {}` stays true. For the next edition: `stoppedBySent` (or `answers`) has to count every taken fixed act of hers, as law 21 Q4 says ("any taken act of hers on the fixed path"), not a list of kinds. The second conjunct (acts on a part) was not proved separately.
- `aSecondChallengeChangesNothing_false`. The lane is `State.lane [⟨1,1,1⟩,⟨2,2,1⟩] 0 3 4`. Owner 2 challenges 1, then sends an owner act that gives 1 a new ownership (id 10) and ends id 1. With `challengesOwnership`, `timedOut` reads only what comes after her seat's ownership id, so the open challenge drops out: true before, false after. The witness uses T = 0 in the first state, so `wins []` holds with no voices. The same re-seating with winning voices under a lawful T was not built. The cause is that `since` is keyed on the current seat id, which another owner's act can move.

## Not closed (1)
- `aPersonWhoHasSignedInMakesALane`: not started (out of rounds). The route is the same full unfolding of `judge` on `{}` as for `anIAmHere…`, plus `payloadOk` for the owner state (`seatsAccount`, holder = sender), `lawfulState` (1 ≤ T ≤ w, one seat), `mayMake`, and the `mustSign` branch through `statesOf a`. No counterexample was seen in reading. `os.family`, timer, stops and voiceLent are not checked by `refuser`.

Scratch (git-ignored): `proofs/.lake/scratch/D5/` (`c.lean`, the evaluations behind the two counterexamples; `h.lean`, the draft of the "I am here" proof).
