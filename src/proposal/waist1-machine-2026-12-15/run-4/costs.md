# Run 4: costs against the targets, and what the rules recorded

Read at 23:48 IST on 15 December 2026 with `R3/tools/usage.py`, over the
subagents' task folder of the runner's session (61 transcripts), the
workflow's folder `wf_470aa77f-5ce` (58 transcripts) and the runner's own
transcript (`--main`). Output counts thinking. **Two sessions were still
running and are counted as they stood:** the arbiter (fable, xhigh; 44,357
output at 23:47, 7 min) and the ledger's second session (opus, 23:48,
2,844 output); this costs session (sonnet) is in the count too (22,737
output, 2,999,525 cache read at 23:48), and the runner itself runs on, so
every total here is a lower bound that grows. Times are read from the
transcripts' own timestamps and from `git log --date=format:%H:%M`, not from
`R4/START.md`'s estimated lines (its header says which ones ran ahead).
Gemini from `agy usage` as `R4/START.md` copies it. Run 3's column is
`R3/costs.md`.

## The table

| | Run 3 | Target for run 4 | Run 4 | Held? |
|---|---:|---:|---:|---|
| Fable output (subagents 500,242; workflow 586,226) | 776,173 | under 500,000 | 1,086,468 | no |
| Opus output (workers 3,275,696: subagents 2,046,832, workflow 1,228,864; runner 164,063) | 2,164,810 | under 2,500,000 | 3,439,759 | no, by 38% |
| Cache read, all Claude sessions (subagents 235,386,339; workflow 211,688,303; runner 92,597,230) | 357 million | under 200 million | 539,671,872 | no |
| The runner's own cache read, and turns (rule 9) | 114 million, 330 turns | under 30 million | 92,597,230 over 303 turns (296 tool calls, 282 min) | no, a fifth under run 3 |
| Longest single worker session | 61 min | under 60 min, but for the core's mend (90) | 31.9 min among the 119 Claude transcripts (fable, the stuck's invariants, 22:23 to 22:55); the core's mend 28.9 min. Neon's second run through agy: about 71 min (22:24 to 23:35 by `date`, START.md; no transcript read) | yes for Claude sessions; no if neon's agy run counts |
| Longest time a slot stood empty with work ready | 29 min | under 15 min | 35 min with no Claude worker running (23:00:20 to 23:35:38) | no |
| Clock, start to end | 2 h 57 min | under 5 h 30 min | at least 4 h 41 min (19:07 to 23:48, the arbiter and the runner still running) | yes |
| Statements found weak at the breaker's last round | 68%, both kinds mixed (neon 79 of 117) | under 20% | neon's check: 20 of 109 statements read, 18%, all 20 checked in Lean (fable's breakers, the round before: 36 breaks, see rule 7) | yes |
| Statements proved false of the core | 39 | 0 | 10 (LawsCheck, 22:22; the count line of 23:44 still says 10) | no |
| Gemini's week used | 1 point | two neon runs, read before and after each | 7% left before neon's read, 7% after; 6% before its check, 6% after: 1 point over both runs, read four times | yes |

Sonnet output, no target: 834,015 (subagents 57,780; workflow 776,235).
Waits on an approval, the `wait` column of the three outputs below: none, in
any of the 119 worker transcripts or the runner's.

## Why each missed target was missed

Reasons are from the per-session lines below and the run's own files; the
groups are made from each session's `description` in its `.meta.json`.

- **Fable output, 1,086,468.** The four steps the target names come to
  835,268 on their own: the cause map 161,312 (30 min); fable's read of the
  core 80,853; the ten section breakers 548,746 (37,480 to 74,655 each, 8 to
  16 min); the arbiter 44,357 so far. The breakers alone are over the
  target. Two fable sessions are outside the list the target names: the
  runner's tier on the stuck statements (`Invariants.lean`, 213,720 output,
  32 min, started 22:24 after LawsCheck) and the workflow's `stuck2:D`
  (37,480).
- **Opus output, 3,439,759.** By group (output): 29 sessions of stage 5 (the
  harness's rounds, the act door's sentence, the sort, and the five builds'
  rounds) 829,072; the
  workflow's 13 opus provers 545,960; its 9 menders 377,663; its 10
  re-menders 147,402; the 13 sessions after neon (7 menders, 6 provers)
  334,676; the core's mend 214,577 and the mend after the read 186,679; the
  briefs 131,799; the runner 164,063. The target counted one core mend, one
  mend per section and a runner. Stage 5 ran seven harness rounds after the
  freeze and, for each of the builds B, C, D and F, three or four rounds
  after it (D four; B, C, F three), which the target does not hold.
- **Cache read, 539,671,872.** The worker count is 119 sessions, each
  re-reading its own context at each turn: 3.8 million on average, 4 to 12
  million for each of the 13 sonnet provers of the workflow (100,426,821 together),
  111 million for the 29 sessions of stage 5, 19.2 million for the core's mend
  alone. 200 million is under what 119 sessions of this length read; the
  target was set on run 3's 93 workers and 330 runner turns and did not
  count the added tiers (stage 5's rounds, the stuck tier, the sessions after
  neon).
- **The runner's cache read, 92,597,230 over 303 turns.** An average of
  about 305,000 tokens read per turn: one session of 282 minutes whose
  context only grew. Down from run 3's 114 million (19%) and 330 turns
  (8%), not near 30 million. It did not wake only at the end of a stage: it
  ran each judge itself (`lake build`, the harness's sentences after each
  round), read each return, and wrote START.md (532 lines).
  START.md says the runner broke rule 9 twice (20:20, 21:15) with a python
  heredoc.
- **Empty slot, 35 min.** From the 119 transcripts, the only time no Claude
  worker ran for more than 5 minutes is 23:00:20 to 23:35:38: the tier on the
  three stuck statements returned at 23:00 (START.md: 1 of 3 proved,
  `aHoldIsMadeOnlyByUploading` needing the bound on a lend chain's length,
  `aNarrowingKeeps…` not begun; 17 stuck), and the next Claude workers
  (seven menders after neon, the ledger) started at 23:35, when neon's check
  returned. Neon's agy session ran 22:24 to 23:35, so neon's slot was full
  throughout and the Claude slots were empty. Whether work was ready is the
  runner's call and the files do not settle it: the stuck statements were
  on disk (17), and `briefs/6-ledger.md` does not name neon's check as an
  input. The next longest gap is 4.4 min (20:43 to 20:47: the fable read had
  returned and the mend after the read started when neon's read returned).
- **Statements proved false of the core, 10.** The ten (`R4/lawscheck-report.md`):
  B `aVerdictReadsHerStandingOnlyFromTheIdsItNames_false`, D
  `aClosedLaneStaysReadable_false`, `whatAClosedLaneTakes_false`,
  `anActThatTakesTPassesInOneWay_false`, `aVoiceIsUsedUpByTheActItLetsThrough_false`,
  H `oneCountAppliesToEveryParty_false`, J `theCodeHoldsNoLifetimeTotal_false`,
  T `nonEscalation_false`, U two. Each has a line in `R4/next-edition.md`
  (lines 15, 18 to 25 of the 26 entries). The lines say whose the mend is:
  the statement's for T's `nonEscalation`, D's `aVoiceIsUsedUp` and
  `aClosedLaneStaysReadable`; the statement's or the core's, the arbiter's,
  for D's `anActThatTakesT…`; the core's for B's, H's, J's and D's
  `whatAClosedLaneTakes`; either reading for U's two. Each is false at a
  state a lane reaches (rule 4: 0 of 10 only at an unreached state). The
  target 0 asked that the mended and frozen core leave none; the readers'
  19 breaks (rule 3) were taken before the freeze, and these ten were found
  by the provers and breakers after it.

## What the rules recorded

One line each, with its source.

- **Rule 1, causes, and how many of the 39 each closed.** 24 causes, 22
  mended in edition 3; of the 39, 31 sorted to a cause and 8 to their
  statement (`R4/cause-map.md`, START.md 20:02). At LawsCheck's count (91
  proved, 10 false, 20 stuck, 22:22): of the 39, **18 proved, 8 proved false
  again, 13 stuck**; by cause, proved of the statements it was to turn: C1 2
  of 2, C2 1 of 2, C3 4 of 6, C4 1 of 2, C6 1 of 2, C7 2 of 2, C8 1 of 1, C9
  1 of 2, C10 0 of 1, C11 1 of 1, C12 0 of 3, C13 0 of 2, C14 1 of 2, C15 1
  of 1, C16 1 of 2, the statement (8) 1 of 8; C5 and C17 to C24 turned none
  of the 39 (`R4/lawscheck-report.md`, "The three counts"). Not recounted
  since: the count line is now 95 proved, 10 false, 16 stuck of 121
  (START.md 23:44), and the map of the 39 to causes was not redone.
- **Rule 2, lines in `R4/next-edition.md` at the end.** 26 entries. 9 were
  written before the freeze (stage 1); 4 of them (the three "mend after the
  read" and "mend, last round") say they were mended before the freeze and
  leave nothing for edition 4. 17 were written after it (stage 3: 16, stage
  5: 1, from build F's report). Open at the end: 22.
- **Rule 3, what each reader found** (`R4/core-read-fable.md`, "Recorded";
  `R4/core-read-neon.md`, "Summary"). Fable: 24 changes read, 4 breaks, 3
  checked in Lean and 1 by hand (B1 C1, B2 C8, B3 C3, B4 C5); all four in
  the readers' diff. Neon: 25 changes read, 15 breaks (25 failing guards), all
  15 checked in Lean. Of the 17 breaks checked (fable 3, neon 14; neon's B5
  is the ledger's L1), the mend after the read mended 13, held 1 wrong
  (neon's B8c, law 21), left 3 red; its last round mended the 3 (fable's B3,
  neon's B2b, B6c): fable 3 of 3, neon 12 of 14, B4b dropped, B8c held wrong
  (START.md 21:10 and 21:13). **Faults after the freeze that a reader could
  have seen:** of the 17 lines of `next-edition.md` written after the freeze,
  tagged "in the readers' diff: yes": 6 (lines 10 K266, 13 B's lane, 15 K270,
  16 A's `sameFor`, 21 D's `Id.inAct`, 23 D's `contentLevel`) and 1 in part
  (line 20: no for the test of ends, yes for `namesHers`); 10 are tagged no.
  The tag is the writing session's own call; I did not check it.
- **Rule 4, statements that failed only at an unreached state.** 0 of the 10
  proved false (`R4/lawscheck-report.md`, "Rule 4": each at a history reached
  by `ReachedLane`, `ReachedWhole` or the base's run). No other statement
  was reported to fail only there in the prove reports I read (greps of
  `R4/sections/*prove*.md` for "unreached").
- **Rule 5, the share of proofs that use the contract.** 73 of 91 (80%),
  counted in Lean at 22:22 (`R4/lawscheck-report.md`, "Rule 5": 50 directly
  in the theorem's own term; 68 of 91 with the `idsOf_*` lemmas not
  counted). The 4 proofs added since (95 proved) were not recounted.
- **Rule 7, both counts.** Fable's breakers, the sum of
  `R4/sections/*-break.md` (11 files; one count table each): **the
  statement is weak 36 breaks, 28 checked in Lean and 8 by hand; the core
  is wrong 3 (B 1, T+U 2), all 3 checked in Lean;** settled and not counted
  8; holds 74. Per file (weak: Lean + hand): A 3+0, B 1+1 (core 1), C 1+0,
  D 3+2, E 5+2, F 1+1, G 6+0, H 2+0, I 1+0, S+J 2+1, T+U 3+1 (core 2). The
  workflow's own count of what was checked, `R4/stage3-returns.md`: 31
  checked, 28 weak, 3 core, which agrees. Neon's check, `R4/check-neon-3.md`
  "Summary": 109 distinct statements read (113 names, 2 helpers, 2
  repeats); **weak 20, all 20 checked in Lean; core wrong, unsettled, 0;**
  settled and not counted 15; holds 74 (by hand). Neon's read of the core
  (stage 1, rule 3) is counted above.
- **Rule 8, rows of `R4/builds-lists.md` done, by build** (the first table of
  each build report, with C's and D's second rounds, which say which rows
  they made; B's, E's and F's later rounds were not read for row changes).
  B (23 rows): 9 done, 8 already so, 1 partly (K294), 2 not done (K175,
  K267), 3 not B's kinds (K289, K287, K295). C (22): 5 done (K189, K182,
  K293; K181, K290 in round 2), 17 already so. D (21): 7 done (K309, K294;
  K023, K194, K030, K198, K197 in round 2), 3 already so, 11 the core's
  through the harness. E (15): 4 done (K203, K204, K277, K209), 7 already
  so, 4 left (K226, K254, K207, K208). F (24): 8 done (K218, K228, K258,
  K210, K217, K282, K293, K289), 10 already so, 6 left as `Table.v3` has
  them (K212, K213, K214, K227, K220, K056). All five: 105 rows; 33 done, 45
  already so, 27 other. The harness's 23 rows have no tally in
  `R4/harness.md` that I found; not counted. K217 is "done" in F and the
  sentence 7 still differs on it, because `Table.v3` has no kind for it
  (next-edition.md line 17).
- **Rule 9, the runner's own cache read and turns.** 92,597,230 and 303
  turns (296 tool calls) at 23:48; run 3 114 million and 330 turns.

## Counts I could not find

- Rule 1's counts of the 39 after the last return (95 proved, 10 false, 16
  stuck): not in any file.
- Rule 5's share at 95 proved: not counted.
- Rule 8 for the harness's 23 rows, and any row changes in the later rounds
  of B, E and F.
- The arbiter's own result: it was running.

## The output of `usage.py`

`usage.py <subagents folder>` (the workers started by the runner):

```
label                    model        start end    min turns tools cache-write   cache-read    output  wait
Your whole brief is /mnt opus-5-5     23:35 23:39    4    23    25     113,361    1,783,221    27,288    0m
Your whole brief is /mnt opus-5-5     21:55 21:59    4    39    42      99,445    2,971,864    21,929    0m
Your whole brief is /mnt sonnet-5-5   23:44 23:48    4    31    32     155,844    2,999,525    22,737    0m
builds-lists.md          opus-5-5     21:50 21:55    4    30    30     123,505    2,882,840    27,601    0m
Your whole brief is /mnt opus-5-5     23:35 23:39    3    22    30     111,864    1,630,956    25,165    0m
harness.md               opus-5-5     22:07 22:16    9    55    75     122,967    5,150,795    35,088    0m
Your whole brief is /mnt opus-5-5     21:40 21:59   19    57    77     272,691    5,397,464    37,101    0m
PASS-3.md                fable-5-2    20:28 20:43   14    17    23     243,303    2,634,405    80,853    0m
next-edition.md          opus-5-5     22:16 22:24    7    44    55     138,507    4,666,275    32,104    0m
Your whole brief is /mnt opus-5-5     20:47 21:14   27    48   104     336,990   10,007,466   186,679    0m
harness.md               opus-5-5     21:30 21:34    4    32    36      96,593    2,424,264    18,023    0m
Your whole brief is /mnt opus-5-5     22:24 22:26    2    17    17      57,890      905,395    10,285    0m
Your whole brief is /mnt opus-5-5     21:14 21:21    6    25    28     139,928    2,333,792    47,017    0m
Your whole brief is /mnt opus-5-5     23:39 23:43    4    29    36     109,982    2,632,290    22,849    0m
Your whole brief is /mnt opus-5-5     21:55 22:06   11    66    91     160,814    8,146,674    47,483    0m
You write one Lean file  opus-5-5     19:30 19:33    3    18    21      95,581    1,614,946    19,846    0m
Your whole brief is /mnt opus-5-5     19:28 19:44   16    74    97     182,855    9,714,534    56,062    0m
Your whole brief is /mnt opus-5-5     23:35 23:39    4    37    46     140,148    3,287,146    29,995    0m
Your whole brief is /mnt opus-5-5     21:50 21:53    3    37    40      81,866    2,598,382    17,761    0m
harness.md               opus-5-5     22:28 22:37    9    57    63     125,692    5,106,460    31,032    0m
Your whole brief is /mnt opus-5-5     19:28 19:31    3    30    31      81,030    2,032,894    14,141    0m
Your whole brief is /mnt opus-5-5     19:08 19:27   19    61    82     347,183   11,954,965   131,799    0m
Your whole brief is /mnt opus-5-5     22:07 22:11    4    36    49      83,544    2,392,961    21,040    0m
contract-report.md       fable-5-2    22:23 22:55   32    36    62     540,045    6,510,977   213,720    0m
harness.md               opus-5-5     21:30 21:35    5    32    43     105,196    2,574,986    26,415    0m
Write one Lean file: /mn opus-5-5     21:19 21:22    3    16    17     107,735    1,349,171    24,069    0m
Your whole brief is /mnt opus-5-5     21:50 21:54    3    38    51      86,742    2,736,278    21,202    0m
Your whole brief is /mnt opus-5-5     21:55 22:00    4    31    37     101,924    2,477,472    26,542    0m
Your whole brief is /mnt opus-5-5     22:28 22:33    5    42    69     109,488    3,605,184    30,471    0m
You write one Lean file  opus-5-5     19:30 19:35    5    41    41     130,564    3,874,664    34,589    0m
Your whole brief is /mnt opus-5-5     19:58 20:27   29    64   147     724,048   19,170,912   214,577    0m
Your whole brief is /mnt opus-5-5     20:28 20:34    6    32    38     140,489    3,259,923    38,660    0m
COMMON.md                opus-5-5     22:07 22:10    3    33    37     102,734    2,625,865    22,571    0m
Your whole brief is /mnt opus-5-5     23:35 23:38    3    34    39     117,339    2,858,598    19,051    0m
Your whole brief is /mnt sonnet-5-5   19:08 19:09    0     9    11      51,937      372,172     2,796    0m
ledger.md                opus-5-5     23:48 23:48    0     5     5      44,812      197,287     2,844    0m
Your whole brief is /mnt opus-5-5     23:39 23:44    5    34    40     115,599    3,000,673    31,797    0m
Your whole brief is /mnt opus-5-5     23:39 23:41    2    20    22      82,394    1,394,061    14,451    0m
older-report.md          opus-5-5     22:23 22:28    5    35    60      94,185    2,496,182    23,101    0m
Your whole brief is /mnt opus-5-5     23:39 23:43    4    31    41      98,509    2,419,666    27,983    0m
arbiter-page.md          fable-5-2    23:40 23:47    7    11    19     124,253      795,771    44,357    0m
harness.md               opus-5-5     21:30 21:37    7    46    59     115,503    3,987,476    26,279    0m
stuck-invariants.md      opus-5-5     22:55 23:00    5    27    28     133,160    2,474,292    32,346    0m
harness.md               opus-5-5     22:07 22:14    8    40    43     148,976    4,488,066    39,209    0m
Your whole brief is /mnt opus-5-5     19:28 19:38   11    33    41     193,464    4,154,115    75,859    0m
Your whole brief is /mnt opus-5-5     23:35 23:38    3    32    37     126,217    2,957,145    22,228    0m
Your whole brief is /mnt opus-5-5     21:55 21:59    4    43    45      99,603    3,508,982    21,717    0m
Your whole brief is /mnt opus-5-5     23:38 23:44    6    37    48     129,630    3,518,488    39,007    0m
shapes.md                opus-5-5     22:28 22:33    5    34    45     122,117    2,923,839    36,037    0m
Your whole brief is /mnt opus-5-5     23:35 23:39    4    35    38     128,590    3,185,913    27,303    0m
harness.md               opus-5-5     21:30 21:40   10    51    60     120,945    4,596,031    32,104    0m
cause-map.md             opus-5-5     19:58 20:07    9    50    56     149,732    4,808,511    34,590    0m
Your whole brief is /mnt opus-5-5     23:38 23:41    3    26    32      98,000    2,094,142    19,714    0m
Your whole brief is /mnt opus-5-5     23:35 23:39    4    26    42     114,319    2,006,887    27,845    0m
Your whole brief is /mnt opus-5-5     21:14 21:30   15    70   130     195,774    9,759,850    58,890    0m
Your whole brief is /mnt opus-5-5     23:35 23:44    8    38    40     148,109    3,574,369    55,141    0m
Your whole brief is /mnt opus-5-5     22:24 22:27    3    35    39      78,811    2,312,306    19,122    0m
harness.md               opus-5-5     21:30 21:36    6    43    50     115,320    3,768,480    29,176    0m
Your whole brief is /mnt opus-5-5     21:14 21:19    4    26    69     125,759    2,211,111    31,654    0m
Your whole brief is /mnt sonnet-5-5   22:04 22:22   18    45    46     167,982    5,020,103    32,247    0m
Your whole brief is /mnt fable-5-2    19:28 19:57   30    34    61     574,509    7,046,877   161,312    0m
ALL fable-5-2                                                        1,482,110   16,988,030   500,242
ALL opus-5-5                                                         7,528,223  210,006,509 2,046,832
ALL sonnet-5-5                                                         375,763    8,391,800    57,780
```

`usage.py <workflow folder wf_470aa77f-5ce>` (stage 3's 58 agents; the label
column is cut at 24 characters and reads "[Workflow harness — comp" for each;
the sessions' names are in their `.meta.json`):

```
label                    model        start end    min turns tools cache-write   cache-read    output  wait
[Workflow harness — comp sonnet-5-5   21:41 21:54   13    73    82     257,156   12,043,374   102,651    0m
[Workflow harness — comp opus-5-5     21:22 21:29    7    33    40     143,390    3,520,757    48,818    0m
[Workflow harness — comp fable-5-2    21:29 21:37    8    18    23     118,844    1,469,102    45,747    0m
[Workflow harness — comp fable-5-2    21:28 21:38   10    16    21     152,969    1,497,336    57,708    0m
[Workflow harness — comp opus-5-5     21:54 22:00    6    41    52     123,139    3,666,884    40,949    0m
[Workflow harness — comp opus-5-5     21:42 21:56   15    43    66     127,968    3,728,664    48,081    0m
[Workflow harness — comp opus-5-5     21:52 21:54    3    22    23      88,817    1,605,704    16,569    0m
[Workflow harness — comp opus-5-5     21:48 21:53    5    43    48     135,274    4,242,623    34,680    0m
[Workflow harness — comp opus-5-5     21:45 21:56   11    43    45     167,209    4,572,211    79,404    0m
[Workflow harness — comp sonnet-5-5   21:40 21:48    8    59    66     186,937    7,919,382    48,591    0m
[Workflow harness — comp opus-5-5     21:41 21:51   10    32    37     161,065    2,999,386    71,850    0m
[Workflow harness — comp fable-5-2    21:29 21:39   10    15    19     158,573    1,451,168    53,900    0m
[Workflow harness — comp opus-5-5     21:37 21:39    2    14    19      77,250      906,933    16,429    0m
[Workflow harness — comp opus-5-5     21:39 21:41    2    13    16      73,461      808,591    12,722    0m
[Workflow harness — comp sonnet-5-5   21:36 21:43    7    45    50     172,278    5,565,874    50,932    0m
[Workflow harness — comp fable-5-2    21:22 21:32   10    20    24     170,626    1,843,656    56,581    0m
[Workflow harness — comp opus-5-5     21:22 21:29    7    28    33     152,718    2,896,906    53,952    0m
[Workflow harness — comp opus-5-5     21:22 21:29    7    30    33     146,787    3,308,073    54,546    0m
[Workflow harness — comp fable-5-2    21:28 21:44   16    18    23     289,158    1,630,588    74,655    0m
[Workflow harness — comp fable-5-2    21:29 21:39   10    21    27     170,333    2,410,703    54,530    0m
[Workflow harness — comp opus-5-5     21:48 21:54    6    41    46     137,082    4,104,568    35,182    0m
[Workflow harness — comp opus-5-5     21:51 22:00    9    37    50     154,916    3,987,295    60,116    0m
[Workflow harness — comp fable-5-2    21:51 21:59    7    20    27     132,553    1,712,027    37,480    0m
[Workflow harness — comp opus-5-5     21:43 21:48    5    38    39     115,693    3,396,746    28,769    0m
[Workflow harness — comp opus-5-5     21:36 21:38    2    18    26      75,855    1,209,750    15,366    0m
[Workflow harness — comp opus-5-5     21:39 21:43    3    16    25      89,963    1,130,202    23,312    0m
[Workflow harness — comp sonnet-5-5   21:41 21:48    8    59    71     193,914    8,561,788    57,479    0m
[Workflow harness — comp opus-5-5     21:22 21:34   12    39    62     191,150    4,750,634    85,989    0m
[Workflow harness — comp sonnet-5-5   21:34 21:45   11    61    66     229,762    9,511,713    86,812    0m
[Workflow harness — comp opus-5-5     21:22 21:28    6    31    36     136,376    3,157,023    41,002    0m
[Workflow harness — comp opus-5-5     21:22 21:27    5    33    36     121,454    3,001,924    35,684    0m
[Workflow harness — comp opus-5-5     21:48 21:55    7    34    47     139,553    3,223,092    49,796    0m
[Workflow harness — comp sonnet-5-5   21:37 21:43    6    58    64     178,159    7,950,712    46,214    0m
[Workflow harness — comp opus-5-5     21:48 21:52    4    37    43     120,819    3,535,986    26,815    0m
[Workflow harness — comp sonnet-5-5   21:41 21:48    7    57    79     173,028    7,145,644    57,567    0m
[Workflow harness — comp fable-5-2    21:27 21:34    7    12    21     124,094      922,277    41,751    0m
[Workflow harness — comp opus-5-5     21:22 21:27    5    21    22     118,034    1,678,755    33,470    0m
[Workflow harness — comp opus-5-5     21:38 21:40    2    17    23      88,514    1,245,887    17,332    0m
[Workflow harness — comp opus-5-5     21:48 22:00   12    48    62     172,171    5,779,790    56,275    0m
[Workflow harness — comp opus-5-5     21:42 21:45    3    30    34     107,877    2,484,398    22,057    0m
[Workflow harness — comp opus-5-5     21:22 21:28    6    36    39     127,587    3,529,944    39,561    0m
[Workflow harness — comp sonnet-5-5   21:46 21:52    6    34    47     169,849    4,451,737    53,129    0m
[Workflow harness — comp opus-5-5     21:22 21:27    5    29    33     112,644    2,522,608    35,747    0m
[Workflow harness — comp opus-5-5     21:22 21:27    5    34    37     118,873    3,112,566    34,883    0m
[Workflow harness — comp sonnet-5-5   21:38 21:42    3    40    44     122,425    3,929,606    22,894    0m
[Workflow harness — comp sonnet-5-5   21:40 21:48    9    67    69     198,937    9,589,875    67,495    0m
[Workflow harness — comp fable-5-2    21:27 21:35    9    18    22     163,114    1,850,541    49,025    0m
[Workflow harness — comp opus-5-5     21:32 21:34    2    13    22      86,074      886,619    16,663    0m
[Workflow harness — comp opus-5-5     21:44 21:45    2    14    16      65,674      827,274    11,729    0m
[Workflow harness — comp sonnet-5-5   21:34 21:42    8    63    66     186,279    7,927,927    41,554    0m
[Workflow harness — comp opus-5-5     21:38 21:40    2    18    24      71,762    1,165,035    11,978    0m
[Workflow harness — comp fable-5-2    21:27 21:36    9    15    23     145,968    1,334,148    51,459    0m
[Workflow harness — comp sonnet-5-5   21:39 21:48    9    53    68     204,065    7,003,174    69,635    0m
[Workflow harness — comp fable-5-2    21:27 21:38   11    17    25     173,830    1,903,248    63,390    0m
[Workflow harness — comp opus-5-5     21:35 21:37    1    16    19      66,277      961,576     9,484    0m
[Workflow harness — comp opus-5-5     21:43 21:50    7    42    47     146,275    4,357,103    47,267    0m
[Workflow harness — comp opus-5-5     21:34 21:36    2    15    15      68,394      931,181    12,387    0m
[Workflow harness — comp sonnet-5-5   21:43 21:51    9    58    66     209,894    8,826,015    71,282    0m
ALL fable-5-2                                                        1,800,062   18,024,794   586,226
ALL opus-5-5                                                         4,030,095   93,236,688 1,228,864
ALL sonnet-5-5                                                       2,482,683  100,426,821   776,235
```

`usage.py --main <runner's session>.jsonl` (the runner's own turns):

```
label                    model        start end    min turns tools cache-write   cache-read    output  wait
Read and execute src/pro opus-5-5,<sy 19:07 23:48  282   303   296     494,805   92,597,230   164,063    0m
ALL opus-5-5,<synthetic>                                               494,805   92,597,230   164,063
```
