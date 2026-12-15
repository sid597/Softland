# B_Judging: stage 2, prove (tier 1, one attempt)

File: `proofs/Machine/Proofs/Laws/B_Judging_Proofs.lean` (namespace `Machine.Proofs.BJudging`).
Judge: `timeout 900 lake build Machine.Proofs.Laws.B_Judging_Proofs`: builds, no `sorry`, no `native_decide`, no new axiom
(the false ones use `decide +kernel`; axioms are only propext, Classical.choice, Quot.sound).

## Proved
- `aTakenRowMeetsEveryRule`
- `aGlobalRuleLooksOnlyAtTheAct` (both halves: place is `.policy`; refused `.rule` starts a row)
- `anIdComesFromItsSenderAndItsCause`

## Proved false (`theorem <name>_false : ¬ <name>`)
- `anActComesThroughALiveSignInWay_false`: a `:system` vault act through way 99, after way 8 is ended, is taken (K5).
- `aVerdictReadsHerStandingOnlyFromTheIdsItNames_false`: an unnamed see right of D's moves `.refused .rule` to `.taken` (K6; the mender's finding).
- `anActStandsOnlyOnRightsSheHolds_false`: a release held by B, named by A's row, is taken. `Backed` checks the holder only for ownership, given and lent (the report's "core still needs" point, now checked).
- `theBaseJudgesAnActByItsNewestPolicy_false`: NEW finding, not in the mend or break. The statement is said of every `State`. `runBase` adds a point only when a taken act is in the policy or a person's record, so the base's record need not end with `policyOf` of its state. A state with a sign-in way placed in a part, ended by a hand-standing act in that part, makes the base keep the old point: the next act is taken (record) and refused (`[policyOf state]`). Fix: say it of states a history of the base reaches, or of states whose policy items sit where the table says.
- `aBasePointCountsTheActsThatChangeThePolicy_false`: same cause. A maker right placed in part 5 of the starting state, ended by its holder from part 5: taken, no point, and `policyOf` changes. The first half (point added exactly when `changes`) is not what fails; the "unchanged policy" half is false of unplaced states.

## Not closed
- `aTakenWriteIsWithinTheLimitInForce`: stuck at the link between the core's `countFor` (reads the stamped root of each item in the state, with the act's own policy agents) and `writesCountedTo`/`countedTo` (read from the line's record with the final state and policy). Needs an invariant over `run`: each started item came from a taken act of the record, and `countedTo` at the end equals the root stamped then (the policy's agents and the lend chain are read at different points; may itself be false when the base lists an agent later). The limit/cap refuser (`refuser_none_iff`, conjunct 8) and `limitInForce` are already in hand. A tier-2 session takes it.

## Notes for the next edition
- Statements 1 and 7 are true only of reached states (or well-placed ones); the mender can add that hypothesis and the proofs of `runBase` invariants (`x.2` ends with `policyOf x.1.state`) go through then.
- `levelAt` has a second silent case (`timerOnShape` over `contentOf`, which drops non-body starts): `levelAt_of_row` needs the row's payload to be a body, which `payloadOk` gives.
