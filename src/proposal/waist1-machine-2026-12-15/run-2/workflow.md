# Run 2 of the Waist 1 work: how it was run

Written 15 December 2026 by the main session of the run, at Sid's word, so
that the process can be looked at and made better. Every line is a
session's. The numbers come from the sessions' own transcripts; the last
section says how they were read and what they do not show.

What the run found is not here: that is [MORNING.md](MORNING.md). What ran
when, step by step, is [START.md](START.md). This page is about the way of
working.

## 1. What the work was for

Sid answered the third pass of the laws of Waist 1 on 15 December. The
first run had left a machine under the older laws, proved in Lean, and a
build spec for the store that the new answers had turned. The second run
was to do, unattended and overnight, what follows from his answers:

1. check that the new laws say what he was asked and no more;
2. sort every finding of the first run;
3. bring the machine page and its Lean in line with the laws, and prove it
   again;
4. state every law on the machine and prove those;
5. hold the build spec against the laws, write the build briefs again, and
   build the pieces that wait on nothing;
6. have two other models check the work: one to break the statements, one
   to prove that the machine can be a store of tables.

The prompt for it ([OPENER.md](OPENER.md)) was written by an earlier
session and pasted by Sid. It fixed the steps, the models, the cap of four
sessions at a time, and what was not to be touched.

## 2. The mechanics

**One orchestrator and many workers.** The main session (fable 5.2) sorted,
decided, wrote briefs, started workers, committed, and kept the state. By
the prompt it was not to prove or build. It did two small things itself: it
added a Lake library entry for the fusion, and at the end it wrote the last
check file over the 99 statements from the pattern of the one beside it.

**A brief is a file.** Every worker was started with one sentence: "your
whole brief is this file". Each brief has the same parts: the goal, what
exists with paths, what done is, what comes to Sid, what not to touch, the
judge, and a last reply of at most 15 lines. Everything longer went into a
report file. The main session read a report only to decide something, and
then only the section it needed.

**Three state files.** `OPENER.md` is the prompt, word for word.
`START.md` is the state: which brief waits for what, what ran, what
returned. `MORNING.md` is what comes to Sid. The first line of `START.md`
says what to read after a compaction. The main session's context was
summarized at least once during the run, and went on from those files.

**Who commits.** No worker in the main tree staged or committed. The main
session committed after each return, files by name, 24 commits in all. The
builders committed on their own branches in their own worktrees. Nothing
was pushed or merged.

**How a worker reached another.** Only through the main session. Seven
times a builder found that the Lean and a law differed; the main session
passed each on to the session mending the Lean while it was still running,
and three were mended in the same run.

**Other models.** Carbon and neon (Gemini) ran through the `agy` command
line in the background, their output to a log file. `--mode auto` was not
available on this machine, so both ran in agy's default mode, with no
sandbox. After each, the main session read `git status`, built what could
be built, and read the report, not the log.

**Waking.** The main session did nothing between replies. Each worker's
return woke it over its whole context. It set no timer.

## 3. The sessions

Times are IST. "Set by" says who chose the model and effort.

| Session | Model, effort | Set by | Its job | It wrote | Ran | Result |
|---|---|---|---|---|---|---|
| Orchestrator | fable | — | sort, decide, brief, start, commit, record | `sort.md`, `mend-list.md`, `reconcile-inputs.md`, 10 briefs, `START.md`, `MORNING.md`, 4 choices and 14 lines in `PASS-3.md`, `LawsCheck.lean` | 02:37 to 10:25 | done |
| check-laws | opus, xhigh | prompt | hold each changed law against the record of what was put to Sid | `check-laws-v3.md` | 02:42 to 02:56 | 5 laws and 5 lines fail |
| gather-math | opus, high | orchestrator | copy the source passages of the left-out math from the record | `math-sources.md` (153 KB) | 02:48 to 02:56 | all 8 items found |
| mend-core | fable, xhigh | prompt | bring `MACHINE.md`, the Lean core, statements and pairs in line with the laws | 5 files, `mend-core-report.md` | 02:57 to 04:24 | done; 75 statements |
| seeds | fable, high | orchestrator | write the left-out math in symbols | `seeds-in-symbols.md` | 03:01 to 03:14 | done |
| reconcile | fable, xhigh | prompt | hold the build spec against the laws; rewrite briefs A to H; one page of stored shapes | `reconcile-report.md`, `shapes.md`, 8 briefs | 03:04 to 03:44 | done |
| builds B, C, D, E, F | opus, high | prompt | one piece of the store each, as new pure files with a proof, in a worktree | 5 branches, 1,038 to 1,618 lines each | 03:45 to 04:15, 9 to 18 min each | each passes its own sentences |
| reprove | opus, high | prompt | find the proofs of the 75 again | 12 proof files, `reprove-report.md` | 04:24 to 04:45 | 75 of 75 |
| harness G | opus, max | prompt | run the five builds against the Lean machine | a branch, 7,615 lines | 04:24 to 05:47 | red on 7 of 10 |
| gate 1 | fable, max | prompt | a statement and a test pair for every law | `Laws.lean`, `LawsDefs.lean`, `LawsPairs.lean`, `gate-1-report.md` | 04:25 to 09:56 | 99 statements; stopped by the orchestrator |
| fusion | carbon, through agy | prompt | prove the fold machine equals a store of tables; replay | `proofs/Fusion/`, 16,322 lines, `fusion-report.md` | 04:26 to 10:16 | green, no open goal |
| check | neon, through agy | prompt | break the new statements three ways | `check-neon.md` (1,890 lines) | 09:50 to 10:20 | 95 of 138 broken |
| proofs A to D | opus, high | prompt; the split is the orchestrator's | prove sections A to D of `Laws.lean` | 7 proof files, a report | 09:50 to 10:17 | 45 proved, 3 false |
| proofs E to the end | opus, high | same | prove the rest | 13 proof files, a report | 09:51 to 10:22 | 48 proved, 3 false |

Written and not run: briefs A and H. They wait for Sid.

## 4. The order it ran in

```
02:37  opener saved; tree checked; agy smoke test
02:42  check-laws ─┐  gather-math ─┐         (orchestrator sorts findings a to n)
02:57  mend-core ──────────────────────────────────────────────┐ 86 min
03:01  seeds ──┐   03:04 reconcile ─────────┐ 40 min            │
03:45                builds B C D ──┐  E F ──┐  (done 04:15)    │
04:24  mend returns ───────────────────────────────────────────┘
04:24  reprove ─┐ 20 min    harness G ─────────┐ 83 min
04:25  gate 1 ────────────────────────────────────────────────────────────┐ 5 h 31 min
04:26  fusion (carbon) ─────────────────────────────────────────────────────────┐ 5 h 50 min
05:48  harness returns. Two sessions run, two slots empty.                │      │
        ... 3 h 56 min in which nothing was started ...                    │      │
09:44  Sid asks why the proof loop has not started                        │      │
09:50  gate 1 told to stop; neon's check, proofs A-D and E-Z started      │      │
09:56  gate 1 returns ────────────────────────────────────────────────────┘      │
10:16  fusion returns ───────────────────────────────────────────────────────────┘
10:17  proofs A-D   10:20 neon   10:22 proofs E-Z
10:24  one check over the 99; lake build Machine green; run ended
```

The run took 7 h 48 min. With gate 1 ended at about two hours, which is
what its own work took, and the proof loop started then, the same work fits
in about four and a half hours.

## 5. Tokens

Read from each session's transcript. "Turns" is the number of model
replies. "Cache write" is context sent and stored for reuse, "cache read"
is stored context read again on a later turn, "output" is what the model
wrote, thinking included. Plain input was under 600 tokens for every
session and is left out.

| Session | Model | Min | Turns | Tool calls | Cache write | Cache read | Output |
|---|---|---:|---:|---:|---:|---:|---:|
| Orchestrator | fable | 476 | 113 | 155 | 1,326,823 | 39,793,385 | 248,573 |
| mend-core | fable | 86 | 97 | 107 | 896,196 | 47,318,460 | 474,625 |
| gate 1 | fable | 331 | 134 | 194 | 4,617,008 | 44,167,723 | 692,276 |
| reconcile | fable | 40 | 82 | 129 | 837,060 | 28,956,519 | 221,600 |
| seeds | fable | 13 | 18 | 23 | 368,823 | 2,797,365 | 85,803 |
| **fable, all** | | | 444 | 608 | **8,045,910** | **163,033,452** | **1,722,877** |
| check-laws | opus | 14 | 54 | 84 | 249,165 | 7,484,545 | 88,841 |
| gather-math | opus | 9 | 72 | 80 | 383,592 | 14,845,632 | 52,150 |
| build B | opus | 15 | 52 | 60 | 221,833 | 6,785,929 | 100,668 |
| build C | opus | 18 | 45 | 62 | 394,417 | 6,520,295 | 118,874 |
| build D | opus | 14 | 46 | 52 | 240,799 | 6,634,092 | 94,657 |
| build E | opus | 9 | 28 | 33 | 118,559 | 2,135,859 | 60,545 |
| build F | opus | 14 | 40 | 53 | 225,191 | 5,734,609 | 96,571 |
| reprove | opus | 20 | 65 | 72 | 390,109 | 17,085,496 | 146,851 |
| harness G | opus | 83 | 260 | 277 | 1,125,882 | 89,364,375 | 480,622 |
| proofs A to D | opus | 26 | 82 | 85 | 461,553 | 25,250,772 | 190,703 |
| proofs E to the end | opus | 31 | 98 | 106 | 428,908 | 28,687,406 | 206,083 |
| **opus, all** | | | 842 | 964 | **4,240,008** | **210,529,010** | **1,636,565** |

Carbon and neon ran on Gemini through agy. Their tokens are not in any
file this session can read.

**What the table shows.**

- **Where the fable went.** By output, gate 1 took 40%, mend-core 28%, the
  orchestrator 14%, reconcile 13% and the seeds page 5%. By cache write,
  gate 1 alone took 57%.
- **Gate 1's cache write is five times any other session's.** It wrote
  34,000 tokens of context a turn, where mend-core and reconcile wrote
  about 10,000. The likely cause: its three long waits on an approval (122,
  69 and 22 minutes) and its long thinking at max effort let the stored
  context lapse, so the whole context was sent and stored again each time.
  This was not measured directly. The orchestrator told Sid during the run
  that waiting costs no tokens; that was wrong.
- **Cache read follows turns times context.** The harness has the most
  turns (260) and the largest cache read (89 million) for 83 minutes of
  work: many small tool calls, each one reading its whole context again.
- **The orchestrator read as much stored context as the mend did.** It was
  woken about 25 times (17 returns of a worker and 8 messages of Sid's),
  each time over a context that only grew, and at each it wrote long
  entries into two pages and a long note to Sid.
- **The proofs were cheap.** 174 statements were proved or refuted by
  three opus sessions in 77 minutes of session time and about 540,000
  tokens of output. Writing the statements (gate 1) cost more than proving
  them, and the check says the statements are the weak part.

The figures Sid was given during the run (mend-core 710k, gate 1 540k and
so on) were the harness's one number for each worker. They are not totals
of use; the table above is.

## 6. Who checked whom

| What was checked | By whom | Independent of its writer? | What it found |
|---|---|---|---|
| The laws page against Sid's words | check-laws (opus), from the record | yes: another model, the record as judge | 5 laws and 5 lines that say more or less |
| The mended core | its own pairs, each shown to fail on a weakened core; then the reprove | partly: the reprove is another model, but proves the mender's sentences | 3 statements false as first written |
| Each build | its own proof, each sentence shown red once | no: the builder wrote both | — |
| The five builds against the Lean | harness G (opus) | yes | 7 of 10 sentences red; 9 questions no law answers |
| The Lean against the laws | the builders, in passing | yes | 7 differences, 3 mended in the run |
| Gate 1's statements | gate 1's own pairs and a search for counter-cases | no | 3 false of the core |
| Gate 1's statements | neon | yes: another vendor's model, asked only to break | 95 of 138 broken, 6 false |
| Gate 1's statements | the proof loop | yes, but it proves what is written | the same 6 false |
| Carbon's fusion | the build, and the axioms under 7 theorems | no reader at all | — |
| The orchestrator's own sort, briefs and questions | nobody | no | — |

The check that found most came last and from the most different model.
Two things have had no second reader: carbon's 16,322 lines, and the 18
items the orchestrator put into `PASS-3.md`.

## 7. What worked

- **Briefs as files, replies of 15 lines, reports on disk.** The main
  thread never held a worker's work in its context, and after its context
  was summarized it went on from `START.md` without loss.
- **A check by another model against a judge that is not a model.** The
  record for the laws, Lean for the statements, a running comparison for
  the builds. Each found what its writer had not.
- **Two different checks landing on the same six.** Neon and the proof
  loop found the same false statements apart from each other. That is the
  strongest evidence in the run that those six are real.
- **Gate 1's statements in files of their own, with their own check.** The
  75 proved statements stayed green while 99 unproved ones were added, and
  gate 1 could run beside the reprove.
- **Findings passed sideways while the mend still ran.** Three faults in
  the Lean were mended in the same run that found them.
- **The orchestrator rebuilt and re-read before it committed.** Every "it
  is green" in the record was run by the orchestrator too.
- **Splitting the proof loop in two halves by file.** 99 statements in 31
  minutes, with no clash between the halves.
- **The harness was allowed to be red.** It fixed nothing and listed every
  difference with its smallest case, which is what the next mend needs.

## 8. What went wrong

Largest first. Each with its cause and what it cost.

1. **Gate 1 ran five and a half hours, three and a half of them waiting on
   an approval.**
   - Cause: the orchestrator's brief told it to break the core "in a
     scratch copy outside the repository" for each statement. It made a
     folder under `/mnt/data/projects/research/`. Three shell commands
     there sat for 122, 69 and 22 minutes until someone approved them. The
     same sentence is in the briefs for the mend, the reprove and the proof
     loop.
   - Cost: three and a half hours of clock, and most of gate 1's 4.6
     million tokens of cache write.
2. **The orchestrator did not look for four hours.**
   - Cause: it wakes only on a reply and had set no time after which to
     look at a session that had not replied. From 05:48 to 09:44 two slots
     were empty and gate 1's Lean files were on disk and building.
   - Cost: the proof loop and neon's check started four hours late. Sid
     found it, not the orchestrator.
3. **The statements were proved before they were checked.**
   - Cause: the prompt's order put the proof loop and neon's check side by
     side after gate 1. The orchestrator kept that order.
   - Cost: 93 proofs of sentences of which neon then reported most too
     weak. The proofs are not wasted, but "93 of 99" says less than it
     seems, and the check should gate the proving.
4. **Gate 1 wrote the statements, their tests and the test of their tests.**
   - Cause: one brief gave one session all three, at max effort.
   - Cost: 124 breaks of the core by its own hand found 3 false
     statements; 30 minutes of another model found 6 and 89 weak ones.
     Self-checking at max effort was the dearest and the weakest check in
     the run.
5. **The builds ran before the Lean was mended.**
   - Cause: the orchestrator started the reconcile and then the builds
     while the mend still ran, "to give the builds the night". Each builder
     found the Lean half changed and took its rules from the laws and its
     brief.
   - Cost: some of the harness's red is this and not a real difference: a
     chain of causes not checked, a making act refused, levels that moved.
     The night was not needed: all five builds took 30 minutes.
6. **Too much fable where it was not needed.**
   - The seeds page (86k of output): opus would have done it.
   - The orchestrator: about 25 wake-ups on fable, most of them to record
     that another session had returned.
   - Gate 1 at max: set by the prompt. Its own report says where the
     effort went.
7. **The orchestrator said things it had not checked.**
   - "Waiting costs no tokens." Wrong (section 5).
   - "Roughly 3 to 5 more hours" for the proofs. They took 31 minutes. It
     had the reprove's rate in front of it (39 proofs in 20 minutes) and
     did not use it.
   - Token figures given to Sid were the harness's one number, called
     totals.
8. **Five sessions ran for six minutes against a cap of four,** when the
   orchestrator started the second half of the proof loop before gate 1
   had replied. It said so at the time.
9. **agy had no sandbox.** `--mode auto` fell back to the default mode. The
   orchestrator ran both briefs anyway, on the prompt's "if that prints
   OK", and checked `git status` after. Nothing went wrong; nothing would
   have stopped it.
10. **What comes to Sid is long.** `MORNING.md` is 540 lines. Beside it
    stand 4 choices and 14 lines in `PASS-3.md`, 11 open forms in
    `shapes.md`, and lists "for Sid" of 22, 9, 9 and 6 points in four
    reports. Nothing sorted these against each other or put them in the
    order he should take them. Much of it is the same few questions seen
    from several sides: what an act stands on, where the base's own kinds
    sit, what the core's runner is believed for.

## 9. What to change

**The briefs.**

- No brief sends a session outside the repository. A scratch copy goes in
  a folder the session may write without asking, named in the brief, or
  the check is dropped.
- A brief says what to do when a command has not returned after ten
  minutes: treat it as blocked, say so, go on.
- A brief gives a budget in time, and the session is to reply with what it
  has when the budget is spent.
- The writer of a statement does not also test whether its tests bite.
  That goes to the session whose only job is to break.

**The order.**

- Break before prove. The statements go to the breaking model first, come
  back to be mended, and only then to the proof loop.
- Build after the thing built against is committed. A build that starts
  from a file that is still changing is checked against something else
  later.
- A statement brief of this size is split by section from the start, as
  the proof loop was at the end.

**The orchestrator.**

- It sets a time to look at any session that has run longer than a stated
  bound, and looks at file dates and at the gap since the session's last
  action, as it did by hand at 09:44.
- When a slot is empty and something could start on what is on disk, it
  starts it and says so. Waiting for a reply is not a reason by itself.
- It runs on a cheaper model, or it writes less each time it wakes: one
  line in `START.md` for a routine return, and `MORNING.md` once at the
  end from the reports.
- It gives an estimate only from a rate it has measured, and says which.
- It reports token use from the transcripts, not from the harness's one
  number.

**The models.**

- Fable for the work that decides what the machine is (the mend, the
  reconcile) and for sorting. Opus for proving, building and copying.
- Max effort only where a second, different check follows it.
- The breaking model is from another vendor and is asked only to break.
  That was the best return of the run for its time.

**What reaches Sid.**

- One session at the end reads every "for Sid" list and writes one page:
  the questions, each once, in the order to take them, each with where it
  was found. The reports stay as the grounds.
- A count of how many things are being put to him, at the top.

## 10. Open, about the process itself

Not decided here. Each is Sid's or the next session's to settle.

- Whether the orchestrator should be a session at all, or a script that
  starts each brief when its files exist. Most of what it did after step 3
  was start, wait, check and commit.
- Whether agy runs with no sandbox are acceptable for a model that writes
  16,000 lines unattended, or whether the AppArmor setting is changed
  first. That needs `sudo` and is his.
- Who reads carbon's fusion. It is the largest thing the run made and has
  had no reader.
- Whether a run this size should be one night or three shorter ones with
  him between them. Step 0 alone changed what every later step should have
  been marked with, and the largest finding of the builds (what an act
  stands on) is a question for him that the harness then spent 83 minutes
  measuring the consequences of.

## 11. Where the numbers come from

- **Tokens, turns and tool calls:** each session's transcript, a JSONL
  file; for each model reply, the `usage` fields, counted once for each
  reply id. Worker transcripts are under the session's task folder in
  `/tmp` and are lost at a restart. The main session's is
  `~/.claude/projects/-mnt-data-projects-Softland/7ee16b1d-d3be-40c5-9229-716822362eb5.jsonl`.
  Its figures run to 10:33 and so include answering Sid's questions that
  morning.
- **Times:** the first and last model reply in each transcript; for agy,
  the process's start and the file dates.
- **The waits inside gate 1:** gaps between a tool call and the next line
  of its transcript. A foreground shell command is cut off after ten
  minutes, so a longer gap is taken as a wait on an approval. That is an
  inference.
- **Not known:** how Sid's weekly limit weighs cache reads, cache writes
  and output against each other; what the Gemini runs used; how much of
  gate 1's cache write was caused by the waits and how much by its own
  long thinking.
