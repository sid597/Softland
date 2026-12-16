# Run 5: costs against the targets, and what the changes and rules recorded

Read at 20:59 IST on 16 December 2026 with `R3/tools/usage.py`, over M1's
subagents folder (21 transcripts), M2's subagents folder (25) and the stage 3
workflow's folder `wf_27a14282-dd3` (54), and over each runner's own
transcript (`--main`): 100 worker transcripts and two runners. Output counts
thinking. **Counted as they stood:** M2 is still running (its line below is a
lower bound that grows), and this costs session (sonnet) is in the count at
19,525 output and 3,648,091 cache read at 20:59. **Left out, as the runner
asked:** the two other stage 6 sessions that run beside this one and finish
after it, "Stage 6: run 5's rows into the ledger" (opus; its row is in the
usage output below, 27,601 output and 1,321,612 cache read at 20:58, and is
subtracted from every opus and cache total) and the page for Sid (sonnet; not
started at 20:59). Times are the transcripts' own timestamps and
`R5/START.md`. Neon (Gemini, through `agy`) is not a Claude session and is
read from `R5/START.md`. Run 4's column is `R4/costs.md` and the table of
`R5/M-edition-4.md`, "What done is".

## The table

| | Run 4 | Target | Run 5 | Held? |
|---|---:|---:|---:|---|
| Statements proved false of the core | 10 | 0 | **12** of 125 (`gate.md` section 1: `LawsCheck.lean:74`, 20:55; by LawsCheck's reason lines 10 name the core, 2 say the statement is the one to change; 9 at 20:19 before neon's check, `lawscheck-report.md`) | no |
| Stuck, of the laws' statements | 16 | under 8 | **21** (same line; 18 at 20:19) | no |
| The older 75, proved | 53 | 64 or more | **46** (`gate.md` section 1: `Check.lean:22`) | no |
| Fable output (M1's workers 192,854; stage 3 workflow 476,789; M2's workers 0) | 1,086,468 | under 600,000 | **669,643** | no, by 11.6% |
| Opus output (workers 2,429,534: M1's 648,382, M2's 870,612, workflow 910,540; runners 169,445: M1 63,083, M2 106,362) | 3,439,759 | under 2,500,000 | **2,598,979** | no, by 4.0% (down 24% from run 4) |
| Cache read, all Claude sessions (M1's workers 89,194,563; M2's workers 100,916,574; workflow 223,489,165; runners 62,588,263) | 539,671,872 | under 350 million | **476,188,565** | no (down 12%) |
| M1's own cache read, and turns (stages 0 and 1) | (one runner: 92.6 million, 303 turns) | under 40 million | **16,961,424 over 115 turns** (121 tool calls, 99 min, 17:46 to 19:24) | yes |
| M2's own cache read, and turns (stages 2 to 6) | (same) | under 40 million | **45,626,839 over 209 turns** (207 tool calls, 91 min, 19:25 to 20:56, still running) | no, by 14%, a lower bound |
| Longest empty slot with work ready | 35 min | under 15 min | longest stretch with no Claude worker running: **1.6 min** (19:23:42 to 19:25:18, M1's end to M2's start); the next, 1.3 min (20:55:09 to 20:56:25). Neon's slot was full 19:52 to 20:34 and the stuck tier ran inside it | yes |
| Weak at the breaker's last round | 18% | under 20% | neon's check: **22 of 54 statements read, 40.7%, all 22 checked in Lean** (`check-neon-4.md` "Summary"); the fable section breakers' counts are under rule 7 below | no |

No target, beside the table:

- Sonnet output: 1,172,204 (M1's workers 266,420, the ten tries among them;
  M2's workers 55,202; workflow 850,582, the 13 first provers among them).
  Run 4: 834,015. Haiku (the workflow's `neon-list`): 1,965.
- Waits on an approval, the `wait` column of the outputs below: none in any of
  the 100 worker transcripts or in either runner.
- Clock: 17:46 (M1 starts) to 20:59, 3 h 13 min and running. Run 4: at least
  4 h 41 min.
- Longest single Claude session of the 100: 33 min (M1's mend, 207,419
  output), then 29 (the contract's session), 22 (the mend after the reads;
  the workflow's first prover for H+I). Neon's check through `agy`: 42 min
  (19:52 to 20:34, `START.md`; no transcript read).
- Gemini's week (`START.md`, `agy usage`): neon's read 18:47 to 19:05, 5%
  before and 5% after; neon's check 19:52 to 20:34, 5% before and 4% after.
  One point over both runs, read four times. An interactive `agy` from
  11:34 also ran in the second window and was not this run's (`START.md`
  19:52), so the point is not all neon's.
- The two fable sessions Sid's word stopped (`START.md` 19:54: "its taking
  tooo much tokens ... yes switch to opus-max"): the transcripts hold one,
  the workflow's `stuck2` at 20:08, 115 output and stopped by the runner by
  its id; the arbiter was never started on fable. Both steps ran on opus at
  max (the stuck tier's second try 62,832 output, the arbiter 62,258).

## Why each missed target was missed

Reasons are from the per-session lines below, the group sums of the sessions'
`description` in their `.meta.json`, and the run's own files.

- **Statements proved false, 12.** Found by the provers and breakers after
  the freeze, each with a line in `next-edition.md` (lines 27 to 45). By
  `gate.md` section 1: the core's 10 are D6 five times (E's three, U's two),
  D1 twice (`theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay`,
  `anActComesThroughALiveSignInWay`), law 49's fold once (J), `actRoot`
  across parts twice (H's `oneCountAppliesToEveryParty`, B's
  `aTakenWriteIsWithinTheLimitInForce`); the statement's 2 are E's two (a use
  set apart from an end, D7; `it.holder` on a right held by everyone, D6).
  Neon's check and the arbiter took the count from 9 to 12: two of its causes
  (`liveRows`, `actRoot` across parts) were on neither the map nor
  `next-edition.md` (`check-neon-4.md`). The ten tries before the freeze found
  none of these; D6 (everyone) turned K336's two false again and is "a cause
  the map did not name" (`lawscheck-report.md`, rule 1).
- **Stuck, 21.** 18 at 20:19; neon's check and the arbiter put three more back
  to stuck or false (`gate.md`, 20:55: 98 proved before, 92 after). None is
  listed for memory or time (`lawscheck-report.md`); four name one invariant,
  `whatHangsHangsOnAnEarlierSource Table.v5`, which no session proved. Tier 2
  of the stuck tier proved 2 lemmas and none of its four statements
  (`sections/stuck2.md`). By Sid's word on tokens (`START.md` 20:19) no
  further tier was started.
- **The older 75, 46.** The core's D6 and D7 took seven out, each listed with
  what it needs (`older-report.md`); tier 1 (sonnet) spent its budget with
  `Grounding` red, tier 2 (opus) brought it to green and the count line;
  no further tier by Sid's word. Run 4's 53 is 7 more than run 5's 46.
- **Fable output, 669,643.** Three steps make 669,528 of it: the cause map
  118,681 (20 min), the fable read of the core 74,173 (13 min), the nine
  section breakers 476,674 (31,750 to 68,617 each, 6 to 12 min; the pipelines
  I+H and T+U are one breaker each). The map, the read and the breakers
  alone are 69,528 over the target. Run 4's fable also had the stuck tier
  (213,720 + 37,480) and the arbiter (44,357); here those went to opus.
- **Opus output, 2,598,979.** By group (output): the core's mend 207,419, its
  D15 session 55,820 and the mend after the reads 151,908 (415,147 together);
  the contract's session 58,937; red first 42,968; the briefs 131,330; the
  workflow's 9 mends 336,994, 8 re-mends 84,866, 12 second provers 366,887
  and the stuck tier 1 121,793 (910,540); the 3 sessions after neon 129,980
  and their 3 provers 129,616; the stuck tier 2 62,832 and the arbiter 62,258
  (125,090 together, which Sid's word moved from fable to opus; more than the
  98,979 by which opus misses); stage 5, 11 sessions, 379,850 (run 4: 29
  sessions, 829,072); the pages 40,826; the forms 37,280; one Lean file
  27,970; the two runners 169,445.
- **Cache read, 476,188,565.** 99 workers read 413,600,302, an average of
  4.2 million; the workflow's 13 sonnet first provers alone 127,798,308
  (the H+I prover 26.6 million over 135 turns, 22 min); M1's sonnet
  sessions (the ten tries and the tree) 36,873,946 (the try for K339 9.7
  million); stage 5's 11 sessions 54.5 million (sum of their lines). The
  cuts held (stage 5 from 111 million to 54.5, the runner from 92.6 million
  to 62.6); the workflow of 54 agents still read 223 million and the ten
  tries with the rest of M1's workers 89 million, which is most of the miss.
- **M2's cache read, 45.6 million over 209 turns.** An average of about
  218,000 read per turn, against M1's 147,000. M2 ran each judge itself
  (`lake build Machine`, the harness's whole run three times, `run build` for
  each build), read each return, and wrote `START.md` (748 lines at 20:58).
  It is still running, so the figure grows.
- **Weak at the breaker's last round, 40.7%.** 17 of neon's 22 weak were
  statements already proved in stage 3 (`check-neon-4.md`): the proof stood
  and the statement said less than its law (a mutant of the core passes
  it). The files do not show how many of the 22 the fable breakers had
  counted: not compared by name.

## What the changes recorded

One line each, with its source.

- **Change 1, two runners.** M1: 16,961,424 cache read over 115 turns (121
  tool calls, 99 min). M2: 45,626,839 over 209 turns (207 tool calls, 91 min,
  running). Together 62,588,263 over 324 turns, against run 4's one runner
  of 92,597,230 over 303 turns, 282 min. (`usage.py --main`, below.)
- **Change 2, the contract and the invariants before the freeze.** Found
  before it: the contract had six red proofs (`startBacked_payloadOk`,
  `startBacked_starterOk`, `Backed_starts`, `Backed_ends`, `Backed_signed_in`,
  `judge_congr_base`), all mended; one was false of edition 4 as stated,
  `Backed_signed_in`, restated, run 4's meaning kept as
  `Backed_signed_in_of_notDeploy`; three more restated after the mend after
  the read (`contract-report.md`, `START.md` 19:01 and 19:23); invariants
  proved from the empty machine: run 4's three, `aReachedLaneSaysItsNumber`,
  `aReachedBaseIsNeverClosed`, two more and `voicesSlotless`; seven stated
  and not proved. The
  ten tries (`tries/`, `START.md` 18:47): no fault of the mended core, run 4's
  ten histories all closed; three still false of their own text by new
  histories (K340's `heldCount`, K338 at a state no lane reaches, K339's
  literal reading), one restatement proved (K339), six open with what each
  needs. The readers: fable 4 breaks, neon 14 (13 checked in Lean, 1 by hand),
  16 of the 17 checked closed by the mend after the read, one the statement's
  (neon's B13) (`mend-report.md`, "After the read", "Recorded"). **Found
  after the freeze** (`next-edition.md`, lines 26 to 45, 20 lines): 15 before
  neon's check (the workflow's menders, breakers and provers, the older tier,
  the pages) and 5 after it (lines 41 to 45: H, U twice, B, the arbiter). 16 of
  the 20 are tagged "in the readers' diff: yes" (two of those are stage 2's
  text notes, lines 29 and 30), 3 no, 1 not checked.
- **Change 3, only what changed.** Sections on the full road (mend, break,
  re-mend, prove): 11 (A, B, D, E, F, G, H, I, J, T, U). On the contract road:
  2 (C and S; C 7 of 7 theorems, S 5 of 5 brought back, none sent to the full
  road). (`lawscheck-report.md`, "Change 3".) The workflow ran 54 agents of
  the 60 allowed.
- **Change 4, two rounds for a build.** Rounds against the frozen core: B 1
  (`8f81a9b2`), C 2 (`f14ff2d7`, `6872e21e`), D 1 (`97595be7`), E 1
  (`41fe4d02`), F 1 (`8e06c82a`): 6 builder sessions, where run 4 took three
  or four for each. B, D, E and F took no second round: the step showed no
  difference of theirs (`START.md` 20:24; also Sid's word on tokens). Harness
  rounds: 5 sessions (the frozen core, change 7, rounds 2, 3, 4). Stage 5 in
  all: 11 sessions, 379,850 output, 54.5 million cache read; run 4: 29
  sessions, 829,072, 111 million. What a third round would mend, from the
  build reports: C K319, the deploy stamp and F1; E K329; D the harness's
  road (b) on the Clojure side; B and F nothing of their own (F: the step's
  `count-for` inputs, the harness's).
- **Change 5, no empty slot while neon runs.** Neon's check 19:52 to 20:34
  (42 min). The stuck tier ran inside it: tier 1 (opus max, in the workflow)
  19:51 to 20:08, 16 min, 121,793 output, 1 of 5 proved; tier 2 (opus max,
  outside it, after Sid's word) 20:08 to 20:17, 9 min, 62,832 output, 0 of 4
  proved. The sections' provers and the builds ran beside both. The longest
  stretch with no Claude worker running: 1.6 min.
- **Change 6, a proof that died by evaluation.** Two steps, both listed with
  what they need and not tried again: `theBaseAtItsOwnPositionDoesNot` (older
  tier 1: `whnf` limit at 2,000,000 heartbeats, 61 s; needs `hrun`/`hways`
  through a lemma for each step of `runBase`; `older-report.md`) and J's
  `cap_G` and `answer_G` at a free cap (`rfl` on `Whole.run`, timeout at
  2,000,000 heartbeats, about 30 s each; needs the judge's congruence under
  a `.num` payload change; `sections/J_Limits-prove1.md`, `-prove2.md`).
  Neither came back another way: 0 of 2. Every other prove report says none
  died by evaluation (grep of `sections/*prove*`). Run 4: eleven of the older
  proofs and one `_false` theorem. No exit 137 or 30 GB stop found in the
  reports (the older tier's watch: every build under 0.6 GB).
- **Change 7, one table.** Sentences 3 to 7 held their build under `Table.v5`
  (`harness-table.md`: T1 to T4 and T7 done; T5 through A's JVM and T6 not).
  At change 7's own run B, C, D and E passed under `.v5` and F failed (3,086);
  in the runner's own run at `c31fb0e5` (`gate.md` 2), sentences
  3, 4, 5, 6, 7 PASSED, 0 differences each under `.v5` and `.v3` counted
  apart. Sentences 8 and 9 (the step) FAILED, their `.v5` histories still
  judged under `.v3`.
- **Change 8, the forms against the act as built.** 38 fields of `Act` the core
  reads, against `act.clj` at `c65e9157` and against `shapes.md` alike: 18
  kept, 15 kept otherwise, 5 not kept; of the laws, 55 statable on the forms,
  4 not (8, 14, 15, 41); one gap neither store lists, V1 (the vault entry of
  the base's acts 5 and 6, no kind in `act.clj`); closed since run 4: G1, D1,
  D2, D3. All by hand, none in Lean (`forms.md`).

## What the rules recorded

- **Rule 1, causes, and how many of the 10 and the 16 each turned.** 15 causes
  (D1 to D15), all closed in edition 4 (`cause-map.md`, `mend-report.md`). Of
  run 4's 10 false at LawsCheck's 20:19 count (98 proved, 9 false, 18
  stuck): 3 proved (K339, K340, K341), 2 proved false again (K336's two, by
  D6), 5 stuck; by cause: D11 turned 2 (K334 stuck, K340 proved), D12 2 (0
  proved, both false by D6), D13 1 (K338, stuck), the statements' own
  restatements 5 (K339, K341 proved; K337, K342, K343 stuck). Of the 16
  stuck: 6 proved, 1 proved false (D7), 9 stuck; D3 turned 1 (proved), D10 1
  (stuck). **Not recounted after neon's check** (92 proved, 12 false, 21
  stuck): the map of the 10 and the 16 to causes was not redone.
- **Rule 2, lines in `next-edition.md` at the end.** 41 entries (lines 5 to
  45). 21 before the freeze (the map's 10, the mender's own 6, D15's second
  session 2, after the read 3); 20 after it (15 before neon's check, 5 after).
  Open at the end: not counted; the file marks none closed except line 15
  (by line 21) and keeps line 23 (neon's B13) as not mended.
- **Rule 3, what each reader found** (`core-read-fable.md` 15 changes read,
  D1 to D15; `core-read-neon.md` D1 to D14, "Summary"). Fable: 4 breaks, all 4
  checked in Lean (5 guards), 4 mended (two with a conjunct held wrong). Neon:
  14 breaks, 13 checked in Lean and 1 by hand (B14), 12 of the 13 mended, B13
  the statement's and left. **Faults after the freeze that a reader could have
  seen:** of the 20 lines written after it, 16 are tagged "in the readers'
  diff: yes" (lines 27, 28, 29, 30, 32 to 36, 38 to 43, 45), 3 no (26, 31,
  37), 1 not checked (44). The tag is the writing session's own call; I did
  not check it. By the cut of 16 December (the last two tags): one person and
  her agents reach it, yes for 2 (37, 40); it wrongly takes an act or
  touches a stored form, yes for 8 (27, 34, 40, 41, 42, 43, 44, 45); **both
  yes, so holding act 1: 1 line after the freeze (40, F's deploy test with a
  stored reaction)** and 1 before it (line 9, K280's second half, left out by
  the map).
- **Rule 4, statements that failed only at an unreached state.** 0 of the 12
  proved false (`gate.md` section 1: each is a reached lane or line); 0 of 9
  at 20:19 (`lawscheck-report.md`, "Rule 4"). The one statement of the tries
  false only at a state no lane reaches, `aVerdictReadsHerStandingOnlyFromTheIdsItNames`,
  is not among the 12: it is stuck (`tries/`).
- **Rule 5, the share of proofs that use the contract.** 79 of 98 (80.6%),
  counted in Lean at 20:19 (`lawscheck-report.md`, "Rule 5"); run 4: 80%.
  **Not recounted at 92 proved.**
- **Rule 7, both counts.**
  *Fable's section breakers* (11 files, 9 sessions; `sections/*-break.md`):
  **the statement is weak 22 breaks, 13 checked in Lean and 9 by hand; the
  core is wrong 1 (F), checked in Lean.** Per file (weak: Lean + hand): A 1+0,
  B 1+1, D 1+6, E 1+0, F 0, G 7+1, H 0, I 0, J 1+0, T 1+1, U 0; core wrong F
  1 (Lean). Settled and not counted: E 3, H 2, I 2, J 2, U 3; holds 33 by
  hand (T and U give no holds row). Statements read: 56; by statement the
  weak ones are about 17 (B's two breaks on one, G's seven on five, T's two
  on one), so about 30% of the statements read, my sum of the tables and not
  a figure the reports give. D's report says that if its one Lean-checked
  break counts as settled by line 23 its count is weak 6, all by hand.
  *Neon's check* (`check-neon-4.md`, "Summary"): 54 statements read (59
  names, 5 helpers); **weak 22 of 54 (40.7%), all 22 checked in Lean; core
  wrong 2 (U's two), both checked in Lean;** settled and not counted 5; holds
  25 by hand. The three sessions after neon found 0 of neon's breaks wrong
  (`START.md` 20:41, 20:43, 20:48); the arbiter: of D's `maxLends` and
  `distances`, neon right on one, both wrong on the other; U's first cause
  the core's (`arbiter.md`). Neon's and fable's read of the core (stage 1) is
  under rule 3.
- **Rule 8, rows of `R5/builds-lists.md` done, by build** (the first table of
  each round's report, `build-reports/` on each build's branch). B (28 items,
  26 rows and "Exact cover", "Everyone"): 7 done (K175, K267, K294, K295,
  K317, the two named), 21 already so; `START.md` 19:54 says 30 entries,
  the report's table has 28. C (33 rows and 3 act-1 rows, rounds 1 and 2):
  5 done (K347; K293, K341, K321 and the voice on nothing in round 2), 5 not
  (K346, K324, K319, the deploy stamp, F1), 5 already so (K316, K349, K189,
  K179, K348), 22 left as they stand. D (26): 7 done (K200, K344, K249, K269,
  K286, K332, F1), 12 already so, 3 left (K225, K236, K327), 4 followed
  through the harness (K263, K312, K271, K283). E (17): 1 done (K336, pinned
  by a doc and a sentence), 1 not (K329, waiting on the core), 15 already so
  or left. F (29): 4 done or followed (K334, K340, K348, K321 at level 0),
  25 already so or left. All five: 136 items, 24 done this run, against run
  4's 33 of 105. The harness's rows have no tally; not counted.
- **Rule 9, the runner's own cache read and turns.** M1 16,961,424 and 115
  turns; M2 45,626,839 and 209 turns at 20:56; run 4's 92,597,230 and 303 turns.

## Counts I could not find

- Rule 1's map of the 10 and the 16 to causes after neon's check (92 proved).
- Rule 5's share at 92 proved.
- Rule 2's open lines at the end.
- Rule 8 for the harness's rows.
- How many of neon's 22 weak the fable breakers had already counted.
- Whether work stood ready in any slot: the runner's call; the files give only
  when no Claude worker ran.
- M2's final cache read and turns, and the costs of the ledger's session and
  the page for Sid's session: they finish after this page.
- A second fable session stopped in the transcripts: only the one at 20:08.

## The output of `usage.py`

`usage.py <M1's subagents folder>` (21 workers: stage 0, the ten tries, stage 1):

```
label                    model        start end    min turns tools cache-write   cache-read    output  wait
(COMMON.md               sonnet-5-5   18:47 18:49    1    15    17      77,047      866,172    10,056    0m
(COMMON.md               sonnet-5-5   18:47 18:50    3    32    39     108,065    2,344,896    17,996    0m
(COMMON.md               sonnet-5-5   18:47 18:52    5    55    56     133,154    5,170,749    30,940    0m
(COMMON.md               opus-5-5     18:59 19:21   22    45    65     277,645    7,409,607   151,908    0m
(COMMON.md               sonnet-5-5   18:47 18:50    3    29    32     106,575    2,267,826    21,236    0m
(COMMON.md               sonnet-5-5   18:47 18:51    3    35    37     130,205    3,133,930    21,516    0m
Your whole brief is the  opus-5-5     17:48 17:57    9    41    61     231,099    6,493,714    70,097    0m
(COMMON.md               sonnet-5-5   18:47 18:51    4    42    45     116,106    3,501,439    26,649    0m
builds-lists.md          opus-5-5     17:51 17:55    4    16    21     122,132    1,370,720    29,529    0m
(COMMON.md               opus-5-5     18:12 18:45   33    85   224     492,029   13,243,937   207,419    0m
(COMMON.md               sonnet-5-5   18:47 18:52    5    44    55     149,435    4,382,080    31,096    0m
(COMMON.md               sonnet-5-5   18:47 18:57   10    78    84     189,204    9,726,027    62,344    0m
Your whole brief is the  sonnet-5-5   17:48 17:48    1    10    12      56,436      443,373     5,217    0m
COMMON.md                fable-5-2    17:51 18:12   20    19    43     647,928    4,335,014   118,681    0m
(COMMON.md               opus-5-5     18:46 18:54    8    51    63     148,727    5,636,404    55,820    0m
(COMMON.md               opus-5-5     17:57 18:04    6    28    33     129,382    2,576,714    42,968    0m
(COMMON.md               sonnet-5-5   18:47 18:50    3    28    30     119,516    2,300,488    21,290    0m
(COMMON.md               fable-5-2    18:46 18:59   13    19    31     205,979    2,675,744    74,173    0m
(COMMON.md               opus-5-5     18:55 19:23   29    52    80     313,394    6,032,860    58,937    0m
3-sections.md            opus-5-5     17:51 17:55    4    30    31     122,975    2,545,903    31,704    0m
(COMMON.md               sonnet-5-5   18:47 18:50    3    34    36     113,366    2,736,966    18,080    0m
ALL fable-5-2                                                          853,907    7,010,758   192,854
ALL opus-5-5                                                         1,837,383   45,309,859   648,382
ALL sonnet-5-5                                                       1,299,109   36,873,946   266,420
```

`usage.py <M2's subagents folder>` (25 workers; read 20:59). The opus row
"You are a worker of run" 20:54 is the ledger's session, left out of the
totals above; the sonnet row 20:56 is this session:

```
label                    model        start end    min turns tools cache-write   cache-read    output  wait
3-stuck.md               opus-5-5     20:08 20:17    9    26    39     160,685    2,392,096    62,832    0m
2-pages.md               opus-5-5     19:26 19:31    5    24    88     166,828    2,193,812    40,826    0m
5-harness-frozen.md      opus-5-5     20:30 20:41   12    32    32     109,362    2,608,924    25,246    0m
5-build.md               opus-5-5     19:47 19:53    6    51    53     120,946    4,812,864    27,537    0m
3-prove.md               opus-5-5     20:40 20:53   13    52    57     262,450    5,358,346    41,500    0m
5-harness-frozen.md      opus-5-5     20:09 20:23   15    43    45     136,618    4,561,407    32,698    0m
5-harness-frozen.md      opus-5-5     19:26 19:37   11    59    78     181,274    7,809,187    38,656    0m
6-forms.md               opus-5-5     20:19 20:25    6    29    40     167,773    3,377,255    37,280    0m
5-build.md               opus-5-5     19:47 19:55    7    51    75     146,218    5,381,220    35,361    0m
4-arbiter.md             opus-5-5     20:42 20:51    9    21    26     147,613    1,958,001    62,258    0m
You write one Lean file, opus-5-5     19:29 19:32    4    20    22     110,385    1,806,578    27,970    0m
You are a worker of run  opus-5-5     20:54 20:58    4    15    18     125,813    1,321,612    27,601    0m
5-build.md               opus-5-5     19:47 19:55    7    36    52     126,333    3,550,186    37,767    0m
3-prove.md               opus-5-5     20:40 20:55   15    48    52     139,334    5,355,281    38,257    0m
4-after-neon.md          opus-5-5     20:34 20:40    6    33    44     150,100    3,729,436    39,843    0m
3-lawscheck.md           sonnet-5-5   20:15 20:19    4    32    35     158,714    3,012,637    35,677    0m
5-build.md               opus-5-5     19:47 19:53    6    38    50     136,060    4,024,561    33,802    0m
5-harness-frozen.md      opus-5-5     19:47 20:01   13    74    92     179,745    9,036,392    53,908    0m
5-table.md               opus-5-5     19:38 19:47    9    49    63     134,837    4,883,329    36,357    0m
4-after-neon.md          opus-5-5     20:34 20:40    6    42    53     153,072    4,568,410    37,554    0m
You are a worker of run  sonnet-5-5   20:56 20:59    3    30    34     177,840    3,648,091    19,525    0m
3-prove.md               opus-5-5     20:42 20:49    7    42    67     156,329    4,677,505    49,859    0m
4-after-neon.md          opus-5-5     20:34 20:41    7    36    63     176,484    4,306,984    52,583    0m
5-build.md               opus-5-5     19:47 19:53    5    39    45     120,944    3,533,052    27,725    0m
5-build.md               opus-5-5     20:23 20:29    6    44    56     124,070    4,331,020    30,793    0m
ALL opus-5-5                                                         3,433,273   95,577,458   898,213
ALL sonnet-5-5                                                         336,554    6,660,728    55,202
```

`usage.py <workflow folder wf_27a14282-dd3>` (stage 3's 54 agents; the label
column reads "[Workflow harness — user" for each; the sessions' names are in
their `.meta.json`: `break:*`, `mend:*`, `remend:*`, `prove1:*`, `prove2:*`,
`stuck1`, `stuck2` (stopped, the 115-output fable row at 20:08), `neon-list`
(haiku)):

```
label                    model        start end    min turns tools cache-write   cache-read    output  wait
[Workflow harness — user opus-5-5     19:49 19:50    1    11    11      57,303      619,324     3,865    0m
[Workflow harness — user sonnet-5-5   19:50 20:00   10    59    85     241,668    9,872,347    84,834    0m
[Workflow harness — user opus-5-5     19:32 19:37    5    33    50     140,802    3,430,265    36,333    0m
[Workflow harness — user fable-5-2    19:39 19:49   10    20    28     171,970    2,288,084    58,355    0m
[Workflow harness — user opus-5-5     19:46 19:48    2    19    23      87,414    1,438,338    14,701    0m
[Workflow harness — user sonnet-5-5   19:51 19:55    4    28    51     143,992    3,192,145    39,003    0m
[Workflow harness — user opus-5-5     19:47 19:50    3    17    25     101,882    1,302,959    23,258    0m
[Workflow harness — user fable-5-2    19:38 19:46    9    15    21     158,243    1,473,678    52,069    0m
[Workflow harness — user sonnet-5-5   19:51 19:58    7    66    80     206,693    9,536,968    57,832    0m
[Workflow harness — user opus-5-5     19:55 20:01    6    37    50     135,538    3,885,944    36,288    0m
[Workflow harness — user fable-5-2    19:38 19:50   12    14    20     210,608    1,689,925    68,617    0m
[Workflow harness — user opus-5-5     19:48 19:54    6    47    58     139,085    4,934,424    40,680    0m
[Workflow harness — user opus-5-5     19:37 19:42    5    31    47     119,342    2,872,755    31,696    0m
[Workflow harness — user opus-5-5     20:00 20:03    4    33    41     130,088    3,315,809    25,396    0m
[Workflow harness — user opus-5-5     19:50 19:51    1    11    13      69,820      672,042     6,632    0m
[Workflow harness — user sonnet-5-5   19:42 19:51   10    80   129     263,561   13,651,954    73,547    0m
[Workflow harness — user sonnet-5-5   19:48 19:57    9    62    74     232,121   10,099,713    75,561    0m
[Workflow harness — user sonnet-5-5   19:27 19:31    4    36    45     155,530    3,549,370    39,142    0m
[Workflow harness — user opus-5-5     19:51 19:55    4    34    41     116,507    3,191,435    26,579    0m
[Workflow harness — user opus-5-5     19:50 19:55    5    31    44     129,105    3,073,082    33,690    0m
[Workflow harness — user sonnet-5-5   19:27 19:37   10    81   119     193,164   10,831,030    55,431    0m
[Workflow harness — user opus-5-5     19:51 20:08   16    27    46     409,074    3,535,243   121,793    0m
[Workflow harness — user haiku-5-5    19:51 19:51    0     1     2      39,355            0     1,965    0m
[Workflow harness — user fable-5-2    19:36 19:41    6    16    22     106,062    1,208,755    31,750    0m
[Workflow harness — user fable-5-2    19:38 19:47    9    21    27     150,899    2,007,173    55,340    0m
[Workflow harness — user sonnet-5-5   19:46 19:48    2    25    27     108,924    2,255,369    13,674    0m
[Workflow harness — user sonnet-5-5   19:50 19:59    8    84   123     228,795   12,887,060    63,405    0m
[Workflow harness — user fable-5-2    19:38 19:49   11    17    20     191,240    1,888,252    60,847    0m
[Workflow harness — user opus-5-5     19:41 19:43    1    11    13      70,748      671,374     9,029    0m
[Workflow harness — user opus-5-5     19:58 20:04    6    39    53     155,461    4,353,265    40,655    0m
[Workflow harness — user opus-5-5     20:09 20:14    5    31    35     127,958    2,958,697    30,897    0m
[Workflow harness — user opus-5-5     19:32 19:38    6    28    31     150,444    2,847,331    44,705    0m
[Workflow harness — user opus-5-5     19:32 19:38    5    38    49     147,710    4,093,885    36,112    0m
[Workflow harness — user fable-5-2    19:32 19:40    8    17    24     158,184    1,613,712    49,476    0m
[Workflow harness — user opus-5-5     19:32 19:37    5    36    40     146,753    3,748,904    37,048    0m
[Workflow harness — user opus-5-5     19:27 19:32    5    27    35     141,088    2,559,860    34,639    0m
[Workflow harness — user opus-5-5     19:59 20:02    4    26    29     108,315    2,209,765    24,923    0m
[Workflow harness — user sonnet-5-5   19:43 19:50    7    44    57     167,045    5,439,648    50,053    0m
[Workflow harness — user opus-5-5     19:40 19:42    1    14    15      69,269      888,050     7,083    0m
[Workflow harness — user fable-5-2    20:08 20:08    0     2     1      43,870       37,866       115    0m
[Workflow harness — user opus-5-5     19:31 19:35    3    22    29      92,523    1,622,368    23,341    0m
[Workflow harness — user opus-5-5     19:44 19:46    1    13    19      78,538      874,211     8,597    0m
[Workflow harness — user sonnet-5-5   19:50 19:58    7    57    90     218,651    8,370,936    57,473    0m
[Workflow harness — user sonnet-5-5   19:48 20:09   22   135   141     437,135   26,628,186   170,669    0m
[Workflow harness — user fable-5-2    19:37 19:44    7    14    22     140,946    1,285,768    41,208    0m
[Workflow harness — user opus-5-5     19:58 20:02    4    38    40     131,677    3,861,428    26,577    0m
[Workflow harness — user opus-5-5     20:00 20:04    4    30    36     118,762    2,840,351    26,165    0m
[Workflow harness — user fable-5-2    19:37 19:48   10    21    29     151,712    2,135,445    59,012    0m
[Workflow harness — user opus-5-5     19:32 19:36    4    27    30     102,550    2,057,716    23,368    0m
[Workflow harness — user sonnet-5-5   19:51 20:00    9    73   128     235,390   11,483,582    69,958    0m
[Workflow harness — user opus-5-5     19:32 19:39    7    40    55     163,891    4,892,908    47,834    0m
[Workflow harness — user opus-5-5     19:49 19:50    2    19    25      75,312    1,244,909    11,701    0m
[Workflow harness — user opus-5-5     19:32 19:38    5    32    38     144,027    3,345,850    37,486    0m
[Workflow harness — user opus-5-5     19:32 19:38    6    28    40     134,644    2,719,707    39,469    0m
ALL fable-5-2                                                        1,483,734   15,628,658   476,789
ALL haiku-5-5                                                           39,355            0     1,965
ALL opus-5-5                                                         3,795,630   80,062,199   910,540
ALL sonnet-5-5                                                       2,832,669  127,798,308   850,582
```

`usage.py --main <M1's session>.jsonl` and `usage.py --main <M2's session>.jsonl`
(the runners' own turns; M2's read at 20:59, its last turn 20:56):

```
label                    model        start end    min turns tools cache-write   cache-read    output  wait
Read and execute src/pro opus-5-5,<sy 17:46 19:24   99   115   121     207,473   16,961,424    63,083    0m
ALL opus-5-5,<synthetic>                                               207,473   16,961,424    63,083
Read and execute src/pro opus-5-5,<sy 19:25 20:56   91   209   207     443,257   45,626,839   106,362    0m
ALL opus-5-5,<synthetic>                                               443,257   45,626,839   106,362
```
