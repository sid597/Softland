# Stage 6: what run 4 cost, and what its rules recorded (sonnet, high; 15 minutes, 30 tool rounds)

Read `R4/briefs/COMMON.md` first. You count and copy; you judge nothing
anew. Every number you write says where it came from.

## Goal

`R4/costs.md`: the run's costs against run 3's and against the targets, by
the script run 3 used, and the counts each rule of the opener records, so
that the page for Sid is copied from one file.

## What exists

- `R3/tools/usage.py`: tokens, turns, tool calls and waits of Claude Code
  sessions from their transcripts. `usage.py <file-or-dir> …` reads worker
  transcripts; `usage.py --main <session>.jsonl` the runner's own turns
  only. The folders and the runner's transcript are named in the sentence
  that started you (the subagents' task folder, the workflow's folder).
- `R3/costs.md`: run 3's table and its reasons, as a model.
- `R4/OPENER.md`, "What done is": the table of targets for run 4.
- `R4/START.md`: the runner's log, with its `agy usage` readings before
  and after each neon run, and the start and end times.

## The work

1. Run `usage.py` over the folders and the runner's transcript; keep its
   output in the page.
2. The table of `OPENER.md`, with a column for run 4 and one "held?", each
   row from the output: fable output; opus output (workers and runner);
   cache read, all Claude sessions; the runner's own cache read and turns
   (rule 9); the longest single worker session; the longest time a slot
   stood empty with work ready (from `R4/START.md`'s times); the clock;
   statements found weak at the breaker's last round; statements proved
   false of the core; Gemini's week. Sonnet output beside it.
3. For each target missed, its reason in one or two lines, from what the
   files show (a session's length, a resumed context, a wait).
4. **What the rules recorded,** one line each, copied with its source:
   - rule 1: causes, and how many of the 39 each closed
     (`R4/lawscheck-report.md`);
   - rule 2: lines in `R4/next-edition.md` at the end;
   - rule 3: what each reader found (`R4/core-read-fable.md`,
     `R4/core-read-neon.md`); faults found after the freeze that a reader
     could have seen (the lines of `next-edition.md` tagged "in the
     readers' diff: yes" that were written after the freeze);
   - rule 4: statements that failed only at an unreached state;
   - rule 5: the share of proofs that use the contract;
   - rule 7: both counts, for fable (the sum of `R4/sections/*-break.md`)
     and for neon (`R4/check-neon-3.md`), each with how many were checked
     in Lean;
   - rule 8: rows of `R4/builds-lists.md` done, by build (the build
     reports);
   - rule 9: the runner's own cache read and turns.

## Files you may write

`R4/costs.md`.

## Reply

At most ten lines: the targets held and missed, and the rule counts you
could not find.
