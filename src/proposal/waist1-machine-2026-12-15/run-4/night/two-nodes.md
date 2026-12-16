# The number of tasks, on two nodes with two copies

Written 16 December 2026 by N3 (the night of run 4), for Sid. It measures
again what S3 measured in one process (`R4/builds/H-tasks.md`), on a real
Rama cluster of two nodes with two copies of each task, and runs question
11. `R4` is `src/proposal/waist1-machine-2026-12-15/run-4`. Logs are under
`/mnt/data/projects/research/softland/path2-module/logs/`; a name below
such as `n3-t032-13tables-d2000` is the file `<name>.log` there.

## At the top

**32 still stands, with one condition that S3's run could not show.**

| The base's delay, median (13 tables, 2 threads) | 16 tasks | 32 tasks | 64 tasks |
|---|---:|---:|---:|
| S3, one process, one copy | 394 ms | 747 ms | 1,009 ms |
| Two nodes, two copies | 385 ms | 724 ms | 1,418 ms |

- At 16 and 32 a second copy on a second node adds nothing to the base's
  delay. At 64 it adds 0.4 s, and 64 is then over the second that you said
  is fine for the base, for every change and not for one in ten.
- **The condition.** Rama gives each worker process 500 MB of memory
  outside its heap by default, and each table on each task takes about
  1 MiB of it. With 13 tables, 32 tasks launch and run under that default,
  but a module update fails: twice of two, and the store stood closed to
  writes for about 11 minutes each time before Rama gave the update up.
  64 tasks do not start at all. With the setting raised
  (`worker.max.direct.memory.size`) both launch and update. So whatever
  the number, the deploy must set that value, and the store's own count of
  tables decides how high.
- **Question 11:** a stream batch can fail with no restart of its worker.
  In eight runs with a fault the order of every lane's acts was kept.

## What ran

- Rama 1.6.0. One ZooKeeper, one conductor and two supervisors, each in a
  container of its own on one Docker network, on this machine (12 cores,
  24 threads, 62 GiB; data on an NVMe disk). The measuring client ran on
  the host.
- The licence: `LICENSE.txt` of the release, section 2, grants "the
  running of clusters of at most 2 nodes each". Rama's page on operating a
  cluster says the limit counts supervisors only. The conductor reported
  one licence, active, for 2 nodes. No money was spent.
- The stand-in module of probe 4, written again so that it runs in worker
  processes (`two-node/src/twonode/module.clj` on `path2/module-probes`).
  Not the store. Launched with 2 threads in 1 worker and two copies, so
  one worker process on each node, each leading half of the tasks.
- Every run held the cluster lock from its launch to its destroy. The
  machine's load is written in each log beside each measure; it was
  between 4 and 9 while N1 and N2 ran.

## The table, beside S3's

Two nodes: the runs `n3-t016-13tables`, `n3-t032-13tables-d2000` and
`n3-t064-13tables-d2000`. S3: `H-tasks.md`.

| | 16: S3 | 16: two nodes | 32: S3 | 32: two nodes | 64: S3 | 64: two nodes |
|---|---:|---:|---:|---:|---:|---:|
| The launch | 3.0 s | 14.5 s | 5.0 s | 15.1 s | 8.6 s | 18.3 s |
| Memory at rest, resident | 373 MiB | 1,259 + 1,228 MiB | 684 MiB | 1,560 + 1,516 MiB | 1,380 MiB | 2,061 + 2,060 MiB |
| A start over kept tables | 10.3 s | 26.3 s | 18.9 s | 33.0 s | 37.7 s | 50.1 s |
| One act through the door, median | 3.3 ms | 6.7 ms | 3.7 ms | 5.6 ms | 4.0 ms | 5.5 ms |
| The same, 99 in 100 under | 117 ms | 14.5 ms | 141 ms | 9.3 ms | 528 ms | 9.3 ms |
| 5,000 changes of the base | 23.0 s | 38.7 s | 32.5 s | 39.6 s | 178.9 s | 44.7 s |
| An append to the base's depot, median wait for its ack | 2.9 ms | 5.2 ms | 8.3 ms | 19.1 ms | 194.5 ms | 53.6 ms |

How to read it:

- **The launch** is from the start of the deploy command to a first
  record written on every task, on both copies. About 6 s of it is the
  command itself.
- **Memory** is not the same quantity as S3's. S3 gave what the module
  added to one process. Here it is the whole of each worker process, one
  on each node. A worker with 4 tasks already holds about 1,000 MiB
  (`n3-dry-t004-13tables`), so from 16 to 64 tasks a node needs 1.3 to
  2.1 GiB, and during an update twice that, since the new workers start
  beside the old.
- **A start over kept tables** is a module update with the same module.
  While it ran, one sender went on sending acts: the longest that one act
  waited was 4.2 s at 16 tasks, 7.9 s at 32 and 15.7 s at 64.
- **An act through the door** costs about 2 ms more with a second copy,
  and no longer depends on the number of tasks. Its slow tail, which S3
  saw grow with tasks, is gone: that was the one process, not Rama.
- **5,000 changes** take about 40 s at any number of tasks: the time is
  the sender's 5,000 appends, and the base's gate keeps up.

## The base's delay

One record appended with nothing else running; one task asked every 2 ms
until it shows the new point; 120 changes after 20 not counted.

| Tasks | Tables (microbatch topologies) | S3: median, 9 in 10, slowest | Two nodes: median, 9 in 10, slowest | Log |
|---|---|---|---|---|
| 4 | 13 (2) | 105, 130, 140 ms | 125, 140, 164 ms | `n3-dry-t004-13tables` |
| 16 | 13 (2) | 394, 431, 468 | 388, 405, 551 | `n3-t016-13tables` |
| 16 | 13 (2), again | | 385, 408, 489 | `n3-t016-13tables-2g` |
| 16 | 6 (1) | 318, 334, 429 | 399, 422, 506 | `n3-q016-6tables` |
| 32 | 13 (2) | 747, 768, 828 | 744, 791, 1,016 | `n3-t032-13tables` |
| 32 | 13 (2), again | | 741, 773, 1,061 | `n3-t032-13tables-2g` |
| 32 | 13 (2), again | | 724, 751, 855 | `n3-t032-13tables-d2000` |
| 32 | 6 (1) | 609, 660, 722 | 735, 762, 816 | `n3-q032-6tables` |
| 64 | 13 (2) | 1,009, 1,967, 2,079 | 1,418, 1,455, 2,022 | `n3-t064-13tables-d2000` |
| 64 | 6 (1) | 663, 1,328, 1,452 | 1,428, 1,482, 1,574 | `n3-q064-6tables` |

- The delay is about 22 ms for each task at 2 threads, in a straight line
  from 16 to 64. About two thirds of it passes before the last task has
  written its copy and one third in the commit.
- On the cluster one microbatch topology is no faster than two. S3's
  lower row (the design's one topology) does not carry over: take the
  13-table row as the store's.
- At 32, three runs gave 724 to 744 ms at the median, and the slowest
  single change was 0.86 to 1.06 s. So 32 sits under a second with little
  room: one change in a hundred or so touches it.

## The memory outside the heap

| | Table partitions on a worker | In buffers outside the heap, at rest |
|---|---:|---:|
| 16 tasks × 13 tables | 208 | 212 MiB |
| 32 × 13 | 416 | 421 MiB |
| 64 × 13 | 832 | 839 MiB |

Rama's default limit is 500 MB for each worker. What happened under it:

| | Launch | Update |
|---|---|---|
| 16 × 13 | works | works, 26 s |
| 32 × 13 | works | **fails.** The new workers die with "Cannot reserve … bytes of direct buffer memory (… limit: 524288000)", start again without end, and Rama aborts after about 13 minutes ("Data transfer stalled during module update, aborting"). The module goes back to its old workers with nothing lost. Seen twice; in the second, one act waited 657 s |
| 64 × 13 | **fails.** Both workers die 3 s after they start, again and again | — |
| 64 × 6 | works | not run |

Evidence: `n3-evidence-update-32x13-default-options.txt`,
`n3-evidence-update-32x13-second.txt`,
`n3-evidence-launch-64x13-default-options.txt`.

A trap for run 5: the limit cannot be raised through `worker.child.opts`.
Rama puts its own `-XX:MaxDirectMemorySize=500m` after those options and
the JVM takes the last. The setting is `worker.max.direct.memory.size`,
given with `--configOverrides` at the launch and again at every update,
since an update does not inherit it. My first try used the wrong one, so
the two runs named `-2g` ran at 500 MB; they are in the tables as such.

## Question 11

Can a stream batch fail with no restart of its worker, and what happens
then to the order of a lane's acts (`src-store/OPEN-QUESTIONS-rama.md`,
11). 4 tasks, two lanes on each, one sender a lane appending without
waiting for the gate, so that acts are in flight. After each fault the
depot's own partition was read for the true order, and held against the
number the gate gave each act.

| The fault | Batch failed? | Worker restarted? | Appends stood still | Order kept | Log (`n3-q11-q11-…`) |
|---|---|---|---:|---|---|
| None | no | no | — | 8 of 8 lanes | `none` |
| Follower stopped 4 s, Rama's defaults | no: the leader went on alone | no | 2.5 s | 8 of 8 | `fp4-default-b` |
| Follower stopped 4 s, min-ISR 2 | no: the leader waited | no | 4.1 s | 8 of 8 | `fp4-minisr2` |
| Follower stopped 9 s, min-ISR 2 | **yes** | **no** | 9.1 s | 8 of 8 | `fp9-minisr2` |
| Follower stopped 6 s, min-ISR 2, timeout 1.5 s | **yes** | **no** | 6.1 s | 8 of 8 | `fp6-minisr2-t1500` |
| Follower stopped 25 s, min-ISR 2 | **yes** | **no** | 25.1 s | 8 of 8 | `fp25-minisr2` |
| Follower's worker killed, defaults | no | the follower's | 2.5 s | 8 of 8 | `fk-default` |
| A leader stopped 8 s, defaults | no | no | 8.2 s | 8 of 8 | `np8-default` |
| A leader's worker killed, defaults | rows of 2 acts dropped and run again | the leader's | 15.9 s | 8 of 8 | `nk-default` |

- **Yes, it can.** When the leader may not go on without its follower
  (min-ISR equal to the number of copies), Rama fails the batch after a
  replication timeout of 5 s. Its log says "streaming-batch-failed …
  ReplicationFailed … :replication-timeout", and the worker's process is
  the same before and after.
- **The order held**, in all 72 lanes of the nine runs, over about
  100,000 acts. Two things did it. The failed batch's rows were not
  dropped: no act ran as new a second time, and the acts handed again
  found their answers. And Rama held later records back: its log says
  "Not allowed to process due to earlier offsets not being processed in
  :all-after".
- **With two copies and Rama's default min-ISR of 1** the case does not
  arise: the leader drops a silent follower after 2.5 s and goes on.
  It arises with three copies and min-ISR 2 when two followers are lost.
- A sender whose append failed sent it again, and the depot then held the
  act twice (8 to 32 repeats a run). Each repeat was answered and not
  judged. That rests on the gate's first step, the lookup by act id.

## One task thread's load

`n3-load-load-32`: 32 tasks, 6 tables. Senders each send acts through the
door one after the other into a lane of their own, all on tasks of one
thread.

| Senders | Acts answered in a second | One act waited, median |
|---:|---:|---:|
| 1 | 154 | 6.1 ms |
| 16 | 342 | 46 ms |
| 64 | 664 | 90 ms |
| 256 | 2,412 | 104 ms |

The thread was not full at any step: each worker used under one core, and
the rate was still rising at 256 senders. So this gives no ceiling, only
that one thread carries 2,400 of the stand-in's acts a second with a
tenth of a second's wait. With few senders the rate is set by the wait
for the second copy, not by the thread.

## Whether 32 still stands

Yes. My position is 32, on these grounds:

- It keeps the base under a second on two nodes (0.72 to 0.74 s). 64 does
  not (1.42 s).
- It needs half the memory outside the heap that 64 needs, and its update
  closes the store for 8 s where 64's closes it for 16 s.
- An act costs the same at any number, so tasks buy no speed for acts.

**When 16 wins.** If the base's delay must stay well under a second, or
if the first deploy is one small machine: 16 halves the delay and runs
under Rama's default memory, update included. It caps the store at 16
threads.

**When 64 wins.** Only with more threads from the first day. That was not
measured here: S3 saw 64 tasks on 4 threads at 0.95 s in one process.

## What this still does not show

- Two machines. Both nodes shared one machine's cores, disk and clock,
  and the network between them was a bridge.
- Three copies, which your decision of 12 October names and which needs a
  paid licence.
- The store's own module, and tables with real data on disk.
- More than 2 threads, or more than one worker on a node.
- A ceiling for one thread: the load run did not reach it.
- How much memory outside the heap an update needs. It is more than at
  rest and under 2,000 MB; the number between was not looked for.
- A second run into a module with another number of tasks.

## What was checked and what was assumed

**Checked, by a run:** every number above, each in the log named beside
it; that both nodes led half of the tasks (the task groups are in each
log); that the update kept every base point (5,140 on every task after
it); that every act sent had its answer and no stamp was ahead; the
cause of the two failures, in the workers' and the conductor's own logs.

**Assumed:** that the stand-in's delay stands for the store's. That two
containers on one machine stand for two nodes. That 4 tasks are enough
for question 11, since the question is about one lane on one task.

**Faults of my own, mended:** the first two runs of question 11 named
their probing lanes alike, so their line on which node leads is wrong
(`none`, `fp4-default`); the run was made again as `fp4-default-b`. The
machine was shut down at 03:05 during the killed-follower run; it was
run again at 11:33.

## What is left on disk, and what is stopped

- The probe: `src/proposal/path2-module-probes-2026-12-15/two-node/` on
  `path2/module-probes`, committed (`f8ac7444`). Its README says how to
  run each part.
- The unpacked release, the nodes' folders and the logs, under
  `/mnt/data/projects/research/softland/path2-module/`.
- A Docker image `n3-rama-node:1` and the base image it was built from.
  They hold nothing of Rama.
- Stopped: the four containers and their network. Nothing of this run is
  running.
