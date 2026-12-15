Model fable, effort xhigh, with the `rama` and `rama-pitfalls` skills loaded before any Rama is read or written. Start it with its launcher: `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-4/night/launch N3` (`launch N3 --print` shows the command and starts nothing). The launcher starts Claude Code in auto mode, with the probes' worktree, the research folder and the folder of the Rama release among its working directories and with settings for this session alone that refuse a question nobody answers (`denyInsteadOfPrompting`), and sends the line `Read and execute src/proposal/waist1-machine-2026-12-15/run-4/night/N3-two-nodes.md`. It waits on nothing. It runs beside N1 and N2.

# N3 · The number of tasks, on two nodes with two copies

## The goal

Rama cannot change a module's number of tasks after launch, and Sid
gives that number before the first kept act. S3 measured it in one
process, with one copy of each task, and recommends 32; its page says
every time there is a floor. Measure the same things on a real cluster
of two nodes with two copies of each task, so that he chooses on numbers
nearer the deploy. Also run the one open question that needs two copies.

No money: two nodes are inside Rama's free licence. No rented machine,
no paid licence.

One page comes out: `R4/night/two-nodes.md`. Paths are from
`/mnt/data/projects/Softland`; `R4` is
`src/proposal/waist1-machine-2026-12-15/run-4`.

Work in this one session. Start no subagent.

## What exists

- S3's pages: `R4/builds/H-tasks.md` (the measurement, and "What was not
  measured") and `R4/H-design.md`, section 10 (question 11, the probes).
- The probes: the worktree
  `/mnt/data/projects/Softland-path2-module-probes`, under
  `src/proposal/path2-module-probes-2026-12-15/` (`RESULTS.md`,
  `run.sh`, `src/probe/p4_tasks.clj`). Logs go to
  `/mnt/data/projects/research/softland/path2-module/logs/`.
- Rama 1.6.0: `/mnt/data/rama/rama-1.6.0.zip`. Unpack a copy under
  `/mnt/data/projects/research/softland/path2-module/two-node/` and work
  there. Read `/mnt/data/rama/` and change nothing in it. Rama's page on
  running a cluster:
  `/mnt/data/projects/research/softland/rama-reference/docs/19-operating-rama.md`.
- Docker is installed. Other containers run on this machine and are not
  yours. 62 GiB of memory, 24 threads. Two other sessions (N1, N2) run
  proofs on it tonight.
- Four traps S3 met: an Integer end of a range reads nothing in a run
  keyed by Longs; a Clojure function with 20 arguments fails from the
  dataflow at run time, and the worker restarts for ever; `slurp` fails
  on a file of `/proc`; polling every task without a pause holds the
  base's gate back.

## The work

1. Read the licence text in the release. If two nodes with two copies is
   not inside it, stop and say so.
2. Bring up a conductor and two supervisors in containers, and the
   stand-in module with two copies of each task.
3. Probe 4's table again, for 16, 32 and 64 tasks: the launch; memory at
   rest; a start over kept tables; one act through the door (median, and
   99 in 100); 5,000 changes of the base; an append's wait for its ack;
   how long a change of the base takes to reach a task. Each measure
   runs behind the cluster lock (below), and the machine's load is
   written beside it.
4. Question 11: a stream batch that fails with no restart of its worker.
   What happens to the order of a lane's acts.
5. If time is left: how many acts one task thread carries in a second.

## What done is

- The probe as new files on `path2/module-probes`, committed in its
  worktree. Logs in the research folder.
- `R4/night/two-nodes.md`, committed on `main` by its path: each number
  beside S3's and beside the log that shows it; whether 32 still stands,
  with your position and when another number wins; what this still does
  not show; what was checked and what was assumed.
- Every container and process you started is stopped, by its id. Nothing
  of yours is left running.
- If the cluster is not up after 90 minutes of trying, stop and write
  what blocked it and what was tried. That page is then the result.
- Your last reply: the base's delay at 16, 32 and 64 beside S3's, and
  your number, in at most ten lines.

## What not to touch

- The existing probes' files, `src-store/`, `test-store/`, `proofs/`,
  `NOW.md`, `R3/ROADMAP.md`, the other files under `R4/`, and every
  other branch and worktree. `/mnt/data/rama/` is read only.
- Containers, images and volumes that you did not start.
- A proof or a measure that needs a cluster runs behind the one lock,
  with `flock`:
  `src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.
- Other sessions commit on `main` while you work. Before your commit
  there read `git log --oneline -3` and `git status --short`, and put
  your path in the commit itself: `git add -- <path> && git commit -m
  "…" -- <path>`. A bare `git commit` after `git add` takes whatever
  another session staged a moment before. No push, no merge, no
  attribution line.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git
  reset`, `git clean`, `git branch -d` or `-D`, `git stash drop` or
  `clear`. Sid's settings ask about each, and this session refuses what
  they would ask, so such a command stops your step. A scratch file is
  left or written over. Nothing you want kept goes under `/tmp`.
- The shell is zsh: an unquoted variable is not split into words. Never
  open a file under a `runs/` folder whose name begins `raw-`. Never
  read `src/app/server/env.clj` or a `.env` file; name an environment
  symbol, never its value.
