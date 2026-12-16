# Stage 6: what run 5 cost, and what its changes recorded (sonnet, high; 15 minutes, 40 tool rounds)

Read `R5/briefs/COMMON.md` first. You count and copy; you judge nothing
anew. Every number you write says where it came from.

## Goal

`R5/costs.md`: the run's costs against run 4's and against the targets,
by the script run 3 and run 4 used, and the counts each change and rule
records, so that the page for Sid is copied from one file.

## What exists

- `R3/tools/usage.py`: tokens, turns, tool calls and waits of Claude Code
  sessions from their transcripts. `usage.py <file-or-dir> …` reads worker
  transcripts; `usage.py --main <session>.jsonl` a runner's own turns
  only. The folders and the two runners' transcripts (M1's and M2's) are
  named in the sentence that started you (the subagents' task folders,
  the workflow's folder).
- `R4/costs.md`: run 4's table, its reasons, and its rule counts, as a
  model.
- `R5/M-edition-4.md`, "What done is": the table of targets, and "What
  changes from run 4's way": what each change records.
- `R5/START.md`: the runners' log, with `agy usage` before and after each
  neon run, and the start and end times.

## The work

1. Run `usage.py` over the folders and each runner's transcript; keep its
   output in the page.
2. The table of `M-edition-4.md`, with a column for run 5 and one
   "held?", each row from the output: statements proved false of the core;
   stuck of the laws' statements; the older 75 proved; fable output; opus
   output (workers and runners); cache read, all Claude sessions; **each
   runner's own cache read and turns, M1 and M2 apart**; the longest empty
   slot with work ready (from `R5/START.md`'s times and the transcripts,
   as `R4/costs.md` did); weak at the breaker's last round. Sonnet output
   and Gemini's week beside it.
3. For each target missed, its reason in one or two lines, from what the
   files show (a session's length, a resumed context, a wait).
4. **What the changes recorded,** one line each, copied with its source:
   - change 1: each runner's cache read and turns;
   - change 2: what the contract, the invariants and the ten tries found
     before the freeze (`R5/contract-report.md`, `R5/tries/`,
     `R5/mend-report.md` "After the read"), and what was still found after
     (the lines of `R5/next-edition.md` written after the freeze);
   - change 3: sections on each road (`R5/lawscheck-report.md`);
   - change 4: rounds for each build (the build reports, `R5/START.md`);
   - change 5: the stuck tier's times beside neon's;
   - change 6: proofs that died by evaluation and what became of them
     (`R5/older-report.md`, the stuck reports);
   - change 7: the sentences held under `.v5` (`R5/harness-table.md`);
   - change 8: the act's fields against `act.clj` (`R5/forms.md`).
5. **What the rules recorded,** as `R4/costs.md` did: rule 1 (causes, and
   how many of the 10 and the 16 each turned), rule 2 (lines of
   `next-edition.md` at the end), rule 3 (each reader's finds; faults after
   the freeze tagged "in the readers' diff: yes"), rule 4, rule 5, rule 7
   (both counts, fable and neon, each with how many were checked in Lean),
   rule 8 (rows of `R5/builds-lists.md` done, by build), rule 9.

## Files you may write

`R5/costs.md`.

## Reply

At most ten lines: the targets held and missed, and the counts you could
not find.
