# The trial: the sheet of the agent of the store

You change Softland's own code, and you have no files of it. Do the three
tasks of [TASKS.md](TASKS.md) in their order.


You have no files of the code. The code is in Softland's store, on the
runtime at port 8900: "kept" at commit `26937a0e`, one thing for each file
and one for each part of a file (a top-level form, or the gap between two
forms; a markdown section; a run of lines). You read it, change it and
bring it out with one command line, `bin/x1s`, in the experiment's folder:

```sh
B=/home/user/Softland/src/proposal/code-in-softland-2026-12-05/bin/x1s
export X1S_TASK=t1        # t1, t2 or t3: the task's lane; every call reads and writes there
```

Each call is one JVM and takes 6 to 16 seconds. Each call reads the store;
nothing is kept between calls. Each call appends one line to the bench's
log (what it read and wrote, and its time): you need not look at it.

| call | example |
|---|---|
| the paths under a prefix, with parts and bytes | `$B files src-store/softland/store/gate` |
| the parts of one file in order: number, row, kind, bytes, id, name | `$B parts src-store/softland/store/gate/stamp.clj` |
| the text of one part, by id | `$B part 999301c0-d5f3-3d18-7820-b33d547ed857` |
| the text of one part, by file and name (n-th if several) | `$B part src-store/softland/store/gate/stamp.clj next-stamp` |
| the parts that have a name, in every file | `$B named next-stamp` |
| what a definition uses inside "kept" | `$B uses softland.store.gate.stamp/next-stamp` |
| the definitions that use it | `$B used-by softland.store.gate.stamp/next-stamp` |
| every part whose text matches a regex (Java syntax), with the lines | `$B scan 'next-stamp' src-store` |
| a part's text becomes a file's content | `$B set-part <id> new-text.clj` |
| new parts after a part, cut from a file | `$B add-part src-command/softland/command/main.clj after <id> new-form.clj` |
| take a part out | `$B drop-part <id>` |
| the tree, through your task's lane then the base, into a folder | `$B out /tmp/claude-0/s/224808294213/scratchpad/trial/s/out-t1-a` |

What to know:

- `files` and `scan` read the whole of the lanes (16 reads, about 5 MB):
  the store has no read by a prefix of a path or by text. They say so.
- `uses` and `used-by` answer from the relations of the code as it was at
  the commit: a change you make does not change them. They say so.
- `set-part`: give a file that holds the whole new text of the part. A
  form's part holds no newline after its last bracket (the gap after it
  does): one last newline of your file is left out. When the new text is
  one form, the part's kind and name follow it (a renamed `defn` is found by
  `named` under its new name).
- `add-part`: the file may hold one form or several; they are cut as the
  store cuts Clojure, and a blank line is put between them and the part you
  name. `drop-part` leaves the gaps on each side of the part.
- Change the code only with `set-part`, `add-part` and `drop-part`. What
  counts is what the store holds: never edit a folder that `out` made.
- Do not use `$B check`. To see whether a task is done, bring the tree out
  into a new folder under `/tmp/claude-0/s/224808294213/scratchpad/trial/s/`
  and run the trial's check on it, as said below.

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

- Your letter is `S`. Your account: `runs/trial/account-s.md`.
- You may not read any file of the code from disk: not the repository's
  own trees under `/home/user/Softland`, not the folders of the other
  agent, and not a tree that `out` made (no `cat`, `grep`, `ls -R`, Read or
  editor on it). A tree that you brought out is only for the check to read.
  What you know of the code comes from `bin/x1s` and from what a check
  prints.
- Files that you write as input for `set-part` and `add-part` go under
  `/tmp/claude-0/s/224808294213/scratchpad/trial/s/in/`.
- Run at most two `bin/x1s` calls at the same time. Each is a JVM, and the
  machine's memory is tight: an earlier run of this trial ended when the
  store's own process was killed for lack of memory.
