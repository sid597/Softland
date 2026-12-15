# D_Owners: prove, fourth file (opus, one of three side by side)

File: `proofs/Machine/Proofs/Laws/D_Owners_Proofs4.lean` (namespace `Machine.Proofs.DOwners4`; imports `Mend`, `ThirdPass`, `LawsPairs.Fixtures`, no other D proof file). Judge: `timeout 900 lake build Machine.Proofs.Laws.D_Owners_Proofs4` clean. No `sorry`, no `native_decide`, no new axiom (`#print axioms`: propext, Classical.choice, Quot.sound only). Core d7a609cc.

## Proved (4 of 7)
- `onlyTheMakingOfALaneIsJudgedByThePolicy`, both parts. Part 2 through `judgeWith_congr`: on the fixed path a backed act starts no row (`placed` plus `startBacked`'s `untilReplaced` test), so the limit and rule refusers are not reached; `toSignIns`, `makers`, `agents`, `signedIn` are untouched.
- `theBaseNeverCloses` (run 2's proof, with a new `making_full` read off the `.making` branch of `startBacked`).
- `aClosedLaneStaysClosed`, both parts. Part 2: a reached lane holds at most one lane item (the making act starts exactly one, and only while `unmade`), so the closed one is the only one; after it no lane start is backed.
- `aRemovalWithoutTheVoicesRestsOnSilence` (`owner_act_stands` of `Mend`, then `tBacked`'s `bySilence` disjunct read as `removesBySilence`).

## Proved false (1)
- `onlyAnOwnerChallengesAnother_false` (new). In a draft lane made by agent 7 on its lend in the base (maker id 5), a hand-made state that also holds an ended ownership of id 5 held by the agent: the agent's challenge against person 4, standing on 5, is taken. `liveWith` lets 5 through as the draft's `outside` (`draftStanding`) without asking that it stands, and `ownsNow` reads the ended ownership. So `ownsLive` fails. The statement has no `reachedLane`/`wellMade`; said of a reached lane it may hold (an ownership held by an agent cannot be taken, law 16). Fix: the statement's, or `startBacked`'s `.oneOwner` should ask that the ownership stands.

## Not closed (2)
- `aRemovalBySilenceIsTaken`, `anOwnerMayChallengeAnother`: both need a full positive verdict (`liveWith`, every clause of `Backed` incl. `mustSign`/`signed`, `caused`, `startBacked` per start, `refuser = none` at the right level, `hiddenBad`). Not begun beyond reading the clauses. For `anOwnerMayChallengeAnother`: the challenge is at level 0 (close and limits not reached); the work is `Backed` (sign-in way, `mustSign` from `signaturesOn`, `ownsNow` from `find s.started o.id = some o`) and `liveWith` (`stands`, `i` fresh). For `aRemovalBySilenceIsTaken`: `levelAt` is 0 by `restsOnSilence` (from `removesBySilence` back to `bySilence`, the converse of `removes_of_bySilence` here), `tBacked` from `votedAsSaid`, `lawfulState` of the new state from `meetsLaws17And18` (run 2's `silence_lawful` in `old.lean`).

Helpers here another session may copy: `judgeWith`/`judge_v3`, `refuser_not_policy`, `refuser_congr`, `noRow_of_backed`, `making_full`, `newItems_lanes`, `removes_of_bySilence`.
