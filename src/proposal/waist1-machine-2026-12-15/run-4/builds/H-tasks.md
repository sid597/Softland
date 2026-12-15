# The number of tasks: what was measured, what Rama says, and one number

Written 15 December 2026 by S3 (run 4, track S), for Sid. It is brief H's
step 1: the measurement behind the one number that Rama cannot change
after launch (answer 9; `proofs/LAWS.md`, section L). The design it
belongs to is `R4/H-design.md`.

## The number

**32.**

What is asked of you is one power of two. It is the most task threads the
store's module can ever have, and every task holds a copy of the base's
policy and of each person's record. More tasks is more room later and more
cost from the first day; the measurement below is of that cost.

## What Rama says

From its page on operating a cluster
(`/mnt/data/projects/research/softland/rama-reference/docs/19-operating-rama.md`):

- "The number of tasks specified must be a power of two." (line 242)
- "Currently Rama does not support changing the number of tasks for a
  module" (line 483). Threads, workers and copies can be changed later
  (`rama scaleExecutors`, line 449); tasks cannot.
- "you should choose a number in anticipation of how much your application
  will grow in the next couple years. Note that there is some overhead per
  task, so you shouldn't set the number of tasks too high. Having
  something like 16 tasks per thread is reasonable though." (line 485)
- "there's overhead per task so you don't want too many tasks. We
  recommend starting off with no more than 32 tasks per thread." (line
  246)
- The way to more tasks later is "a new module with the same code and more
  tasks that recomputes all PStates from scratch", over mirrors of the
  depots. It "only works if your processing is deterministic" and needs
  "careful coding and significant downtime" (lines 487 to 491).
- Rama's free licence runs a cluster of up to two nodes (line 110).

The deploy branch launches with 2 threads in 1 worker
(`fix/auth-and-deploy-readiness`, `bin/land deploy`). At 2 threads, 16
tasks is 8 a thread, 32 is 16 a thread (Rama's "reasonable"), and 64 is 32
a thread (the most Rama recommends to start with).

## What was measured

Probe 4 of `path2/module-probes`
(`src/proposal/path2-module-probes-2026-12-15/`, `RESULTS.md`; logs in
`/mnt/data/projects/research/softland/path2-module/logs/p4-*.log`). A
stand-in module, not the store: a base's gate that writes a copy on every
task, a lanes' gate that reads it, the door's read, and tables that
nothing writes to make up the design's 13. Rama 1.6.0, the in-process
cluster, one JVM, one copy of each task, on this machine (12 cores, 24
threads) while other sessions also ran on it.

### One launch each, with 2 threads in 1 worker and 13 tables

| | 4 tasks | 16 tasks | **32 tasks** | **64 tasks** |
|---|---:|---:|---:|---:|
| The launch | 1.6 s | 3.0 s | 5.0 s | 8.6 s |
| Memory at rest, over the cluster with no module (resident) | 344 MiB | 373 MiB | 684 MiB | 1,380 MiB |
| A start over kept tables (a module update with the same module) | 5.8 s | 10.3 s | 18.9 s | 37.7 s |
| One act through the door, median (the read, then the append with its ack) | 3.4 ms | 3.3 ms | 3.7 ms | 4.0 ms |
| The same, 99 in 100 under | 35 ms | 117 ms | 141 ms | 528 ms |
| 5,000 changes of the base, one after the other, copied to every task | 12.4 s | 23.0 s | 32.5 s | 178.9 s |
| An append to the base's depot, median wait for its ack | 2.0 ms | 2.9 ms | 8.3 ms | 194.5 ms |

- "At rest" is 10 s after the launch with nothing written, after three
  runs of the collector. It is the whole process, so it holds the module's
  threads and Rama's own memory beside the tables.
- With 46 tables in place of 13, 32 tasks took 1,885 MiB at rest and 12.2 s
  to launch: about 1 MiB for each table on each task. That is why the
  design has 13 tables and not one for each thing the judge reads.
- The act through the door does not get slower with more tasks at the
  median; its slow tail does.

### How long a change of the base takes to reach a task

One record appended to the base's depot, with nothing else running, and
one task asked every 2 ms until it shows the new base point. 120 changes
each, after 20 not counted. Two rows for each number of tasks: the
stand-in as above, which has two microbatch topologies, and the stand-in
with one, as the design has (6 tables). The store's own delay lies
between the two rows or under them.

| Tasks, threads | Microbatch topologies | Visible: median | 9 in 10 under | Slowest |
|---|---:|---:|---:|---:|
| 4, 2 | 2 | 105 ms | 130 ms | 140 ms |
| 16, 2 | 2 | 394 ms | 431 ms | 468 ms |
| 16, 2 | 1 | 318 ms | 334 ms | 429 ms |
| **32, 2** | 2 | 747 ms | 768 ms | 828 ms |
| **32, 2** | 1 | 609 ms | 660 ms | 722 ms |
| 32, 4 | 2 | 501 ms | 519 ms | 627 ms |
| **64, 2** | 2 | 1,009 ms | 1,967 ms | 2,079 ms |
| **64, 2** | 1 | 663 ms | 1,328 ms | 1,452 ms |
| 64, 4 | 2 | 948 ms | 1,056 ms | 1,348 ms |

- The delay grows with the tasks on a thread: about 20 ms for each task at
  2 threads up to 32 tasks. A microbatch topology goes round every task,
  whether a task has work or not.
- From the first task that had written its copy to the last: under 1 ms at
  the median, at most 3.4 ms. The tasks get a change together; what takes
  the time is the round.
- With 64 tasks on 2 threads the times spread: one change in ten took
  twice the median. The threads were busy with the tasks themselves (the
  append's wait for its ack, in the table above).
- This delay is also what an act in the base waits for its answer, and how
  long a revoked key or an ended sign-in way goes on working in the other
  lanes (law 32: "stops working in every lane" from that point on).

## What is Softland's own in it

- **Every task holds a copy** of the policy and of each person's record
  (answer 11). A change of them is a write on every task, and they are
  stored once for each task.
- **The base's delay.** You said of the base on 12 October that a second
  is fine (11 and 12 October, entry 8). With 32 tasks it is 0.6 to 0.75 s
  on this machine; with 64, 0.7 to 1.0 s at the median and 1.3 to 2 s for
  one change in ten.
- **The way out exists, and the store needs it anyway.** A second run of
  the gates over the depots (law 4) is Rama's road to another number of
  tasks. Probe 3 ran a second module over mirrors of both depots, with the
  same number of tasks, and its tables were the same. With another number
  of tasks it was run in October on a stand-in
  (`src-store/OPEN-QUESTIONS-rama.md`, question 14) and not again here;
  the copy of the depots that a cut-over needs is not built. So the number
  is a door that is costly to reopen, with the store closed to writes
  while it is cut over; it is not shut for good.

## Why 32

- It is the number at which the deploy's two threads carry 16 tasks each,
  which Rama calls reasonable. 64 starts at the most Rama recommends.
- At 64 every cost measured is about double or worse, from the first day:
  memory at rest, the start, the base's delay; a burst of base changes
  took more than five times as long, and an append waited 195 ms for its
  ack where it waited 8 ms.
- 32 keeps the base under the second that you said is fine. 64 does not,
  for one change in ten.
- What 32 caps: 32 task threads. That is more than two machines like this
  one have cores (12 each), and two machines is where Rama's free licence
  ends. Nothing measured so far says how many acts one thread carries, so
  how far 32 threads reach is not known; the act through the door took
  3.7 ms end to end for one sender.

**When 64 wins.** If the store is to need more than 32 task threads before
a second run into a larger module is acceptable. More threads also bring
64's delay down (64 tasks on 4 threads: 0.95 s; on 8 it was not run). So
64 is the pick for a store that is launched on many cores from the start.
That is not the deploy that exists.

**When 16 wins.** If the base's delay matters more than room. 16 halves
it (0.3 to 0.4 s), and halves memory and the start. It caps the store at
16 threads, which is less than this one machine has.

## What was not measured

- A real cluster, and more than one copy of a task. With copies, a commit
  waits for its followers, so every time here is a floor.
- The store's own module. The stand-in's walk is a few reads and writes.
- Tables that hold data at the size of a real store, on disk and not in
  memory.
- How many acts one task thread carries in a second.
- A second run into a module with another number of tasks.

None of these needs a paid machine to start: a cluster of two nodes is
inside the free licence and fits on this machine in two containers. It is
about half a day of work and is named in `R4/H-design.md`, section 10. A
cluster of three machines with three copies (12 October, entry 5) needs a
paid licence, and its price was not looked up: that is yours.
