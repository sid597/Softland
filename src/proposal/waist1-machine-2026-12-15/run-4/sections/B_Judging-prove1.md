# B_Judging: stage 3, prove 1 (sonnet, high)

File: `proofs/Machine/Proofs/Ed3/B_Judging_Proofs.lean` (namespace `Machine.Proofs.Ed3.B_Judging`; the false one in `….B_Judging.Break`).
Judge: `timeout 900 lake build Machine.Proofs.Ed3.B_Judging_Proofs` from `proofs/`: "Build completed successfully (25 jobs)", warnings only (deprecated `if_pos`/`if_neg`, unused simp arguments). `grep -nE "sorry|native_decide|axiom"` on the file: only the header comment's words. `#print axioms` not run (no round left).

## Proved (9 of 11; contract: does the proof go through `Machine.Contract`?)
| Statement | Contract | How |
|---|---|---|
| nobodyElseUsesHerIds | no | unfolds `Line.answer` and `Line.held`; `idOk` of both acts gives both senders |
| anIdComesFromItsSenderAndItsCause | yes | `judge_taken_backed`, `Backed_iff` (the causes conjunct), `Line.answer_taken`, `take_started`; `madeStarts` lemmas of its own (kth start, ids = `range'`) |
| anActComesThroughALiveSignInWay | yes | `Backed_iff` (sign-in conjunct, `:system` conjunct); `siOf` ways = `policyFor` ways |
| anActStandsOnlyOnRightsSheHolds | yes | `liveWith_iff` (standsOn conjunct), `refusedLive_eq_false_iff`, `judge_refused_live_iff`; `outsideOf` = `draftStanding` |
| aGlobalRuleLooksOnlyAtTheAct | yes | `startBacked_iff`, `Backed_iff`, `judge_refused_rule_iff`, `refuser_rule_iff` |
| anIdIsMadeForItsLane | no (own tool) | true on the frozen core (the lane check of `Line.answer`, C1): invariant `LaneKept` of every reached line, carried by `reached_line_inv` (a copy of `whole_inv` on lines, built on `Reached_Proofs`' `baseStep_line`, `Store.line_step`, `begin_line`) |
| theBaseJudgesAnActByItsNewestPolicy | partly | `stamp_base_le_judgingPoint`, `judgingPoint_idsOf`; NOT `judge_congr_base`/`Line.step_congr_base`: they ask the two records to agree at every point up to the judging point, which `b` and `[policyOf l.state]` do not (a verdict reads the one point). I proved `judge_congr_at`/`lineStep_congr_at` (agree at the judging point). Needs the invariant `lastIsPolicy` (the third conjunct of `theBaseStaysPlacedAndSound`, which the contract left out): proved here for `ReachedBase`, `Table.v5` |
| aBasePointCountsTheActsThatChangeThePolicy | no | `baseStep_split` (unfold) and `step_policy_changed` (a step that moves the policy added one taken entry) |

Finding for the contract: a lemma `Line.step_congr_at` (agreement at the judging point alone, for tables with `signInAtJudging`) would serve any statement about a base read at one point; `lastIsPolicy` is a ready piece of `theBaseStaysPlacedAndSound`.

## Proved false (1, at a reached line)
- `Break.aVerdictReadsHerStandingOnlyFromTheIdsItNames_false`: the breaker's history `hStand` (lane 5 reached by `ReachedLane`, with `nextAtLane`; `decide +kernel`): not at an unreached state. Contract: no. Cause: new (beside C5), line appended to `next-edition.md` (the judge's test of what an act ends reads `seesItem`).

## Not closed (2)
- `aTakenRowMeetsEveryRule`: not begun past reading. It needs `levelAt` of a row start at least 3 (run 3's `levelAt_of_row`, `start_level`: not rebuilt) and then `Rule.objects` on the rows the judge's view gives (`viewOf`: rows only by a see the act names) against `State.rowsFor` (every see she holds); the breaker's argument (equal rows when both are `some`; a rule that does not read says the same on `none`) is the part to prove.
- `aTakenWriteIsWithinTheLimitInForce`: not begun. Needs the count `countFor` against `writesCountedTo` over the line's record, with `countedTo` and the item's stamped root (`actRoot`), through every taken act of a reached line: an invariant of the record, the biggest of the section.

## Recorded
- Rule 4: the one false statement is false at a reached line (checked, `decide +kernel`).
- Rule 5: contract yes for 4 (anIdComes…, anActComes…, anActStands…, aGlobalRule…), partly for 1 (theBaseJudges…), no for 3 (nobodyElse…, anIdIsMadeForItsLane, aBasePoint…) and for the `_false`.
- Rule 2: one line added to `R4/next-edition.md` ("B_Judging prove 1 · stage 3 · law 59 · new (beside C5)"); readers' diff: no for the test of ends, yes for `namesHers` (read, not run); one person and her agents: not checked.
- Rule 11: no breach known; one `python3` heredoc was used to write the Lean file in pieces (COMMON says Write/Edit only): this is a breach, owned here.
