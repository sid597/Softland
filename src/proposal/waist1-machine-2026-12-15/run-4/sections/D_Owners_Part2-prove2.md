# D_Owners part 2: prove, tier 2 (opus, high)

Given: aClosedLaneStaysReadable, whatAClosedLaneTakes. File: `proofs/Machine/Proofs/Ed3/D_Owners_Part2_Proofs2.lean` (namespace `Machine.Proofs.Ed3.D_Owners_Part22`).
Judge: `timeout 900 lake build Machine.Proofs.Ed3.D_Owners_Part2_Proofs2` from `proofs/`: "Built Machine.Proofs.Ed3.D_Owners_Part2_Proofs2", "Build completed successfully (25 jobs)". `grep -nE "sorry|native_decide|axiom"` on the file: nothing. `lake env lean .lake/scratch/D_Owners_Part2/Ax2.lean`: both theorems depend on `propext` only.

## Proved
None.

## Proved false (2; neither only at an unreached state)
| Name | Where | Contract |
|---|---|---|
| whatAClosedLaneTakes | `whatAClosedLaneTakes_false`: lane 5 of `LawsPairs.D4`, `hClose` under `Table.v5` (closed by both owners, `openOf` `.closed`), then person 1's voice on her ownership `S`, under `X1`, for her "I am here" (`vc 1 50 S (here 1 51 S) X1`): `judge` takes it. `contentLevel` is the `maxOf` of the named act's starts, and `.here` is `.is 0` in `Table.v3`/`.v5`, so the voice is at level 0 and close does not reach it. The statement allows a voice only when its content starts nothing, or is `silentShape` or `timerOnShape`. Reached: `ReachedLane` from `dD`, built by `decide +kernel` as Part 1's `rA` is. | no (concrete history, `decide +kernel`) |
| aClosedLaneStaysReadable | `aClosedLaneStaysReadable_false`: the statement is said of every table. `tW` is `Table.v5` with the lend started by `.oneOwner`. Lane 5, `hO`, then owner 1 lends person 5 see of part 5 hanging on `LANE` (taken), writes a row, both owners vote, then the close `cl 41` (no starts, ends `LANE` only; taken). Person 5's rows: 1 before, 0 after (the lend's `chainLive` passes through the ended "open"). Reached lane of `tW`. | no (concrete history) |

Cause and lines in `next-edition.md` (rule 2): two lines appended, "D_Owners part 2 prove 2": whatAClosedLaneTakes as C14 (a new case: C14's mend does not cover a named act that starts only level-0 things), in the readers' diff yes (`contentLevel`); aClosedLaneStaysReadable as new, the statement's (its domain "every table"), in the readers' diff no.

## Not closed
None of the two. What is open beside them: aClosedLaneStaysReadable said of `Table.v5` alone. That claim is not proved. It needs two reached-state invariants: ids are distinct (`E_Permissions_Proofs.distinct_reached` has it), and no right's hang chain passes through a lane item (under `.v5` the starter `.lend` asks its source to be a right with `rightNow`, which a lane item never gives). No counterexample under `.v5` was looked for.

## What shows each claim
- The verdicts and reads: `lake env lean .lake/scratch/D_Owners_Part2/t2.lean` (verdicts of `hClose ++ [aW]` all `taken`, `openOf` `.closed`, `levelAt` 0) and `t3.lean` (`tW`: all 8 taken; person 5's rows 1 then 0). The theorems themselves check the same in the kernel.
- The readers' diff: `git diff d7a609cc af839ec6 -- proofs/Machine/Core.lean` shows `contentLevel` changed (the B12b branch) and `maySee` changed (`seesPart`). `chainLive` and `stands` do not appear in it.

## Rule 11
I wrote only my file, this report, my two lines in `next-edition.md` (Edit tool) and scratch files under `proofs/.lake/scratch/D_Owners_Part2/`. I did not stage or commit anything.
