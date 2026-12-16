# A_Record, stage 3 prove, tier 1 (run 5, on `Frozen: 28c5f962`)

Sonnet, 16 December 2026. File: `proofs/Machine/Proofs/Ed4/A_Record_Proofs.lean`, namespace `Machine.Proofs.Ed4.A_Record`.
Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.A_Record_Proofs` -> "Build completed successfully (19 jobs)".
No `sorry`, no `native_decide`, no new axiom (grep of the file; `#print axioms` of all nine in
`proofs/.lake/scratch/A_Record/ax5.lean`: only propext, Classical.choice, Quot.sound).

## Proved (9 of 9; none left, none proved false, nothing for `next-edition.md`)

| Statement | Through the contract? | Note |
|---|---|---|
| everyJudgedActIsKept | no (`Line.answer` by hand) | new proof for D2: the lane test is `ownLaneOf`, cased on the line's `.base/.lane/.notSaid` |
| theStateIsAFoldOfTheTakenActs | no | run 4's proof, unchanged in substance |
| aTakenActWritesOnlyAtItsOnePlace | yes (`step_of_taken`, `judge_taken_backed`, `Backed_placed`) | new for D7: `usedBy s k` is `usesUp s k` id by id (`usesUp_of_usedBy`, `usedBy_of_usesUp`, `mem_dedupe`) |
| anActIsJudgedAtTheLaterOfItsStampAndItsPlace | yes (`judge_eq`, `judgingPoint_idsOf`) | |
| anActInTheBaseIsJudgedAtItsOwnPosition | yes (`Line.step_state`) | new for D10: `reached_bound` now says every clock of the base's places is `< b.length` (so `<= b.length - 1`), by induction on arrivals from `Whole.empty` |
| aVerdictReadsTheBaseAtItsJudgingPoint | yes (`judge_eq`) | `policyFor` uses `.v3`'s point: `jp_v3_v5` |
| aVerdictReadsOnlyThePersonsItNames | yes (`judge_eq`, `Backed_placed`) | run 4's after-neon proof, mended: `deployOpen` and `firstOwner` are equal by `Policy.atDeploy` (kept as `hdo`, `hfo`); `startBacked`, `Backed`, `payloadOk` take the line (`ln`); `writerOf` read of the sender's agent (`writerOf_congr`); the refuser's ownership test and limit count follow edition 4 (`ownOk`, `refuserW`) |
| aSecondRunGivesTheSameTables | yes (`Line.step_congr_base`) | run 4's proof, unchanged |
| aResendChangesNothing | no | run 4's proof, unchanged |

Through the contract: 6 yes, 3 no.

## Not closed, proved false, died by evaluation

None of each. No step was tried by `decide +kernel`, `#eval` or `native_decide`.

## Shown by

The build above, run by me from `proofs/`; `lake env lean .lake/scratch/A_Record/ax5.lean` for the axioms.

## Rules

Rule 11, a slip to say: I applied one batch of seven small text replacements to the proof file with a
`python3` script (before the file was whole; each was then checked by the build), and made one scratch file
`proofs/.lake/scratch/A_Record/new_congr.txt` (a placeholder, empty of content that matters) with a shell heredoc.
Everything else was written with Write or Edit. The file `Ed4/A_Record_Proofs.lean` is the only file of the repository
I wrote, beside this report; nothing staged or committed.
