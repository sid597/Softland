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

# B_Judging: stage 2, prove (second try, opus)

File: `proofs/Machine/Proofs/Laws/B_Judging_Proofs2.lean` (namespace `Machine.Proofs.BJudging2`). Judge: `timeout 900 lake build Machine.Proofs.Laws.B_Judging_Proofs2` builds; no `sorry`, no `native_decide`; axioms propext, Quot.sound only. `B_Judging_Proofs.lean`: the two negations of the old forms (`theBaseJudgesAnActByItsNewestPolicy_false`, `aBasePointCountsTheActsThatChangeThePolicy_false`) taken out, nothing else changed (their fixtures stay, unused; its header still names the old verdicts); it builds again.

## Proved false (`theorem <name>_false : ¬ <name>`)
- `aTakenWriteIsWithinTheLimitInForce_false`: the core's `countFor` counts rows, gives and lends to the root, not releases; `writesCountedTo` counts releases (as the statement's own text says, F033). Base `bCap` (cap 1), `lane3`: A's release 333 from part 5 is taken (core count 0), then A's row 502 is taken (core count still 0), while the statement's count is 1 and 1 + 1 > 1. Either the core counts releases (a core change, next edition) or the statement drops them. Not checked: a second likely gap for agents, whose `countedTo` reads the policy's agents at the new act's point while the core stamped the root with the agents at each earlier act's point (a base that moves an agent to another person between the two); persons are not touched by it.
- `theBaseJudgesAnActByItsNewestPolicy_false` and `aBasePointCountsTheActsThatChangeThePolicy_false`, with `BaseStart s`: `BaseStart` places every policy item but does not keep ids apart. The deployed base `aBase3` plus a give of A's under id 777 in part 5 and a sign-in way 9 under the same id in the policy meets `BaseStart`. A ends 777 from part 5: `find` returns the give, so `placed` and `endBacked` read the give; the end is taken, adds no base point, and way 9 is no longer live in `policyOf` (ended is by id). A row through way 9 is then taken under the base's record and refused `.backed` under `[policyOf state]`. The state is not sound (ids not distinct); no run from a sound start reaches it. Fix: add `s.sound = true` (or distinct ids) to both statements; the proof of the restated forms is the invariant below.

## Proved (of a sound start, in the same file)
- `theBaseJudgesAnActByItsNewestPolicy_ofSound` and `aBasePointCountsTheActsThatChangeThePolicy_ofSound`: the two statements with `s.sound = true` beside `BaseStart s` (axioms propext, Classical.choice, Quot.sound). The invariant `Inv` over `runBase`: the state stays well placed (a taken start of a policy kind sits in the policy or a person's record: `placed` plus the shape check, no policy kind hangs) and sound (`soundIsKept`), and the base's record ends with `policyOf` of the state (an act with no point is taken in a part or not taken; with distinct ids, `placed` keeps its ends off every policy item, so `policyOf` does not move). The mend's unchecked assumption ("no taken act in a part can end a policy item of a well-placed state") holds exactly when ids are distinct.

## For the mender
- Add `s.sound = true` to both base statements; the `_ofSound` theorems are then their proofs as they stand.
- The limit statement: count releases in the core's `countFor`, or drop `.release` from `writesCountedTo`; the agent case (above) is still to be checked.

## Remend (the two base statements now take `s.sound = true`)
In `B_Judging_Proofs2.lean`: the negations `theBaseJudgesAnActByItsNewestPolicy_false` and `aBasePointCountsTheActsThatChangeThePolicy_false` are taken out, with their now-unused fixtures (`give777`, `way777`, `sTwice`, `endTwice`, `rowWay9`, `sTwice_baseStart`, `baseStart_of_all`); `aTakenWriteIsWithinTheLimitInForce_false` and the rest stay. `theBaseJudgesAnActByItsNewestPolicy` and `aBasePointCountsTheActsThatChangeThePolicy` are now theorems (in `Machine.Proofs.BJudging2`) of the statements as they stand, wrapping the `_ofSound` proofs. Judge: `lake build Machine.Proofs.Laws.B_Judging_Proofs Machine.Proofs.Laws.B_Judging_Proofs2` clean (two deprecation warnings only; no `sorry`).

## After neon (three statements changed, one new; frozen core d7a609cc)
Judge: `timeout 900 lake build Machine.Proofs.Laws.B_Judging_Proofs Machine.Proofs.Laws.B_Judging_Proofs2 Machine.Proofs.Laws.B_Judging_Proofs3` clean (old deprecation and unused-simp warnings only); no `sorry`, no `native_decide`; axioms at most propext, Classical.choice, Quot.sound.
- `aGlobalRuleLooksOnlyAtTheAct` (now with `inBase`): proved, in `B_Judging_Proofs.lean`. The one edit: a third conjunct read from `startBacked`'s first test, `!e.baseOnly || inBase t started`, with `globalRule`'s entry `baseOnly := true`.
- `aVerdictReadsHerStandingOnlyFromTheIdsItNames_false` (now allowing a hanging lend): unchanged and still builds. Its fixture `itSee` does not hang, so the new hypothesis holds trivially; the `maySee` break stands.
- `aTakenWriteIsWithinTheLimitInForce_false` (`writesCountedTo` now takes the BaseRecord): unchanged and still builds. The release 333 is A's own act, so it counts to A under whatever policy it was judged at. The core's `countFor` still counts no release.
- `nobodyElseUsesHerIds`: proved, in the new `B_Judging_Proofs3.lean` (namespace `Machine.Proofs.BJudging3`; axioms propext, Quot.sound). `.used` and `.again` come only after `a.idOk` and `l.held a.id = some j`. `held` finds only entries whose act passed `idOk` under the same id, so `j.act.sender.who = a.id.sender = a.sender.who`.
- Untouched: everything else in both older files. The header of `B_Judging_Proofs.lean` still lists the old verdicts of the two base statements, which are proved in `B_Judging_Proofs2.lean`.

## After the arbiter (arbiter-1.md): B_Judging_Proofs.lean and B_Judging_Proofs4.lean
- `anActStandsOnlyOnRightsSheHolds_false` (B_Judging_Proofs.lean): not edited. With `.maker` in `isHeldRight` the file still builds: the proof's break (a release held by B, named by A) is a release, which was and is a held right, so the changed statement is still false by it.
- `anIdIsMadeForItsLane_false` (B_Judging_Proofs4.lean, new): proved false by the pair: `[r3]` then `r7`, two rows of A with ids `.picked (.person 1) 3 530` and `.picked (.person 1) 7 531`; the second is answered taken after the first, the first is in the record taken. `decide +kernel` throughout.
- Judge: `lake build` of `B_Judging_Proofs`, `_Proofs2`, `_Proofs3`, `_Proofs4` all green; no `sorry`, no `native_decide`.
