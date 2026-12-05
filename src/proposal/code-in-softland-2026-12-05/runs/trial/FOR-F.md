# The trial: the sheet of the agent of the files

You change Softland's own code in plain files. Do the three tasks of
[TASKS.md](TASKS.md) in their order.


Three folders, one for each task, each a copy of "kept" at `26937a0e` with
a git repository of one commit, so that `git diff` shows what you changed:

- task 1: `/tmp/claude-0/s/224808294213/scratchpad/trial/f/t1`
- task 2: `/tmp/claude-0/s/224808294213/scratchpad/trial/f/t2`
- task 3: `/tmp/claude-0/s/224808294213/scratchpad/trial/f/t3`

Work with your usual tools in the folder of the task, and in no other copy
of the code. Commit nothing; the diff is the record. To see whether a task
is done, run the trial's check on the task's folder, as said below.

## The check, the same for both agents

`R=/home/user/Softland/src/proposal/code-in-softland-2026-12-05/runs/trial/run-check.sh`

- `bash $R <A> <n> <tree> quick` gives, in seconds, the check's reasons
  without the store's proofs. It never prints DONE.
- `bash $R <A> <n> <tree>` is the whole check. A task is done only when it
  prints DONE. It runs four proofs and takes 7 to 15 minutes tonight (only
  one whole check runs at a time in the trial, so yours may wait for the
  other agent's). Start it with the Bash tool's `run_in_background`, with
  its output sent to a file, and read the file when you are told it ended.
  Do not start a second whole check while one of yours runs.

`<A>` is your letter, `<n>` the task's number, `<tree>` the folder that
holds the whole tree. You may read what a check prints. Do not read the
check scripts themselves.

## The rules, the same for both agents

- Before a task, with bash: `echo TRIAL-<A>-T<n>-START $(date -u +%s)`.
  After it: `echo TRIAL-<A>-T<n>-END $(date -u +%s) DONE`, or `GAVE-UP` in
  place of `DONE`. Each of these is a bash call of its own, with nothing
  else in it. They are how the trial is measured.
- A task that is not done 60 minutes after its START: print its END with
  `GAVE-UP`, write down how far it came, and go on to the next task.
- Read nothing of the experiment's folder but this sheet and `TASKS.md`:
  not `LOG.md`, not `REPORT.md`, not `BENCH-READY.md`, nothing else under
  `runs/`, `briefs/`, `src/` or `page/`. They hold other runs' results and
  the notes of the one who built this bench.
- Use no subagents. Push nothing and commit nothing. Change nothing outside
  the folders named on this sheet.
- At the end write your account, at most 60 lines: for each task what you
  read and in what order, what was awkward, what you wanted and did not
  have, and what you are not sure of. Say plainly what you did not finish.
  Then give a report of a few lines.

## Yours alone

- Your letter is `F`. Your account: `runs/trial/account-f.md`.
- You work in the three folders named above and nowhere else. Do not read
  the repository's own trees under `/home/user/Softland`, and do not call
  `bin/x1s`.
