# The four probes of brief H's design: what was run and what it gave

Run on 15 December 2026 by S3 (run 4, track S), for
`src/proposal/waist1-machine-2026-12-15/run-4/H-design.md` on `main`.
Rama 1.6.0, the in-process cluster, one machine (AMD Ryzen 9 9900X, 24
threads, 62 GiB; OpenJDK 21.0.13.1). Nothing here ran on a real cluster,
and nothing ran with more than one copy of a task.

**What ran.** A stand-in module (`src/probe/gate.clj`), not the store:

- a base's gate, a microbatch topology, that gives each record of the base
  the next base point and writes, on every task, the record's piece at
  that point and one entry of a run `point`;
- a lanes' gate, a stream topology, that reads on its lane's task how far
  that copy is whole, guards a stamp that is ahead, and reads the act's
  piece as of the stamp;
- the door's read, a query on the lane's task.

A probe is not a design. No table, name or form here is a proposal for the
store.

**How to run one.** From this folder: `./run.sh p1`, `./run.sh p2`,
`./run.sh p3`, `./run.sh "p4 <tasks> <threads> <workers> <idle tables> <label>"`.
Each run waits on the one cluster lock. The probe's own lines go to
`/mnt/data/projects/research/softland/path2-module/logs/<name>.log`, and
the whole stdout beside it.

**Marks.** [ran] a line of a log named here. [read] Rama's pages. Nothing
else is claimed.

---

## Probe 1. A read as of a point, of another topology's table

Log: `p1-as-of.log`. 4 tasks, 2 threads, 2 workers.

**A. The read is right** [ran]. 2,000 base points, 16 pieces written in
turn. 4,000 acts, each with a stamp from 0 to 2,000 and one of the pieces:
every read gave the entry at the greatest point not above the stamp (16
gave none: their stamp was before the piece's first entry). The read is
one select:

```clojure
(local-select> [(keypath *key) (sorted-map-range-to *stamp {:max-amt 1 :inclusive? true})] $$copy :> *found)
```

**A trap** [ran]. 200 acts whose stamp was an Integer, where the run's
points are Longs: 200 of 200 reads gave no entry, with no error. The first
run of this probe sent every stamp so (`p1-as-of-first-run-integer-stamps.log`:
4,000 of 4,000 gave none). A gate has to make the stamp a Long before it
reads.

**B. The read's time does not grow with the run** [ran]. `System/nanoTime`
before and after the select, inside the event, 2,000 reads each:

| The run | Median | 9 in 10 under | Slowest |
|---|---:|---:|---:|
| a piece, 125 entries | 14.8 µs | 23.8 µs | 207 µs |
| `point`, 2,000 entries | 10.3 µs | 15.6 µs | 179 µs |
| a piece, 2,500 entries | 12.9 µs | 18.7 µs | 349 µs |
| `point`, 40,000 entries | 9.6 µs | 12.9 µs | 51 µs |
| `point`, 40,000 entries, stamps among its first 2,000 | 8.8 µs | 11.2 µs | 44 µs |

The data was in memory. This shows that the read does not walk the run. It
does not show what a seek on a cold disk costs.

**C. Only what is committed** [ran]. The base's gate slept 2 ms on the
task's thread after each copy it wrote, to stretch the time in which a
batch is written and not committed. 400 base points were made while one
thread sent acts. In 183 events of the lanes' gate:

- the copy moved inside an event (the tail of `point` read first and last):
  0 times;
- the tail of the piece's run was not the entry that a copy whole up to
  the point read holds: 0 times;
- the events saw 14 different values of "whole" for 400 points made: the
  end of a batch, and no point inside one.

**D. A batch that fails** [ran]. 500 records of the base were in the depot
before the gate ran, so they were one batch. The gate threw once where a
copy arrived on task 2, after 462 copies of the attempt had been written
on the tasks. 570 acts were sent meanwhile and all were answered. No event
saw the copy move, none saw a copy that was not whole up to its point, and
no event saw a point from inside the 500: an event saw the point before
them or, 157 times, the point after the retry had committed.

**What it does not show.** That a commit of the base's gate cannot land
between two reads of one stream event is seen (0 of 753), and follows from
a task having one thread [read: the `rama` skill, "Every task is
single-threaded"]. No page of Rama that was read says it in those words.

---

## Probe 2. The door's read and its append

Log: `p2-door.log`. 8 tasks, 2 threads, 2 workers; 32 lanes, 4 on each
task. The door: one query on the lane's task gives how far the copy there
is whole; the act is appended with that point as its stamp, with `:ack`.
The guard only counted, so a stamp ahead would show and not stop the run.

**A. The door reads on the lane's own task** [ran]. 8 threads, 12,000
acts, while one thread appended records of the base without a pause
(3,936 base points in that time).

- Stamps ahead of the copy on the lane's task when the gate ran: **0**.
- Reads as of the stamp that were not the right entry: 0.
- How far the copy had moved on between the door's read and the gate: not
  at all for 10,623 acts; 99 in 100 under 22 points; the most, 29.
- The door's read: a median of 5.5 ms, 99 in 100 under 19 ms. The append
  with `:ack`: 11.9 ms and 69 ms. These are of 9 client threads on a
  module with 2 task threads in the same process; probe 4 has the times of
  one sender.

**B. A door that reads on another lane's task** [ran]. 4,000 acts, the
base changing as in A. Stamps ahead: 0. This door was not caught. A batch
of the base's gate reached every task within a few milliseconds of the
first (probe 4), and a door's read and append took longer than that. So a
run with no stamp ahead does not show that a door reads the right task.

**C. Red: a door that stamps one point more than it read** [ran]. 2,000
acts. Stamps ahead when the gate ran: **1,783**, and the guard counted
1,783.

---

## Probe 3. A second module over mirrors of the two depots

Log: `p3-again.log` (the last of three runs; `p3-again-run-1-S-and-tail.log`
is the first, which gave the same for S and the tail). Every module: 4
tasks, 2 threads, 2 workers.

**The first module** [ran]. 3,000 records of the base and 6,000 acts
through the door, sent at the same time: the acts carry stamps from 0 to
3,000, 177 different ones. Its guard counted 0.

**S. Stepwise: the base's gate first** [ran].

- A second module was launched over mirrors of the two depots with the
  base's gate alone (`AgainBaseOnly`). It read the 3,000 records in 0.9 s,
  launch included, and every task was whole up to 3,000.
- A module update to the same module with the lanes' gate and the door's
  read added (`AgainBoth`, the same module name): accepted, 4.8 s.
- The lanes' gate then answered the 6,000 acts in 0.4 s. The guard fired 0
  times.
- Held against the first module: answers that differ (the number in the
  lane, the stamp, the entry read) 0; lanes whose last number differs 0;
  runs of the copy that differ, on all tasks, 0; base points that differ
  0.

**The tail** [ran]. 500 more records of the base and 2,000 more acts were
sent to the first module while the second followed. The second module's
guard fired 6 times. It had answered all 8,000 acts 1.6 s after the first
module had. Differences: 0, 0, 0, 0.

**T. Together: both gates from the launch, the guard throws** [ran]. Over
the same depots (8,000 acts, 3,500 records of the base):

- the call that launches the module failed after 0.5 s
  (`CallbackException: Callback failure`, the connection to a worker that
  had gone down); the guard had fired 2 times by then;
- Rama started the workers again. 21.2 s after the launch began, every act
  was answered. The guard fired 2 times in all;
- differences from the first module: 0, 0, 0, 0.

**N. No guard** [ran]. The same, with a gate that judges at whatever its
copy holds: 7,963 of 8,000 answers differ from the first module's. Last
numbers, the copy and the base points do not differ.

**What a throw in the lanes' gate does** [ran]. Rama logs "Unexpected
throwable! Will be treated as a fatal!" for the task thread, then the
worker's watchdog: "One or more monitored components have become
unhealthy! Triggering system shutdown", and the worker is launched again.
In the tail the three shutdowns were 0.6 s and 1.3 s apart.

**What it does not show.** A second module with another number of tasks;
the copy of the depots for a cut-over; a base's depot long enough that
"together" keeps failing for minutes. The update that adds a stream
topology was run on the in-process cluster only.

---

## Probe 4. The number of tasks

Logs: `p4-t*.log` (one launch each, everything measured) and `p4-q*.log`
(the quiet runs: only a change of the base). One JVM (`-Xmx12g`), one copy
of each task. Other sessions ran on the machine at the same time.

The stand-in has 6 tables. `Sized7` adds 7 that nothing writes (13 in all,
what the design page counts) on two more topologies, one stream and one
microbatch; `Sized40` adds 40 (46). `Sized0` adds none, and so has one
microbatch topology, as the design has.

**One launch each: 2 threads in 1 worker, 13 tables** [ran].

| | 4 tasks | 16 tasks | 32 tasks | 64 tasks |
|---|---:|---:|---:|---:|
| The launch | 1.6 s | 3.0 s | 5.0 s | 8.6 s |
| Heap in use at rest, over the cluster with no module | 12 MiB | 25 MiB | 56 MiB | 91 MiB |
| Resident memory at rest, over the cluster with no module | 344 MiB | 373 MiB | 684 MiB | 1,380 MiB |
| A change of the base visible on EVERY task, each task polled every 5 ms: median | 119 ms | 405 ms | 777 ms | 1,062 ms |
| the same, 9 in 10 under | 133 ms | 430 ms | 809 ms | 2,107 ms |
| the same, slowest | 154 ms | 455 ms | 885 ms | 2,912 ms |
| From the first task that shows it to the last: median, most | 2, 7 ms | 7, 76 ms | 8, 29 ms | 14, 92 ms |
| An act through the door, one sender: median | 3.39 ms | 3.31 ms | 3.65 ms | 4.01 ms |
| the same, 99 in 100 under | 35 ms | 117 ms | 141 ms | 528 ms |
| Stamps ahead in those 2,000 acts | 0 | 0 | 0 | 0 |
| 5,000 more changes of the base, appended one after the other | 12.4 s | 23.0 s | 32.5 s | 178.9 s |
| A start over what is kept (a module update with the same module) | 5.8 s | 10.3 s | 18.9 s | 37.7 s |

- "At rest" is 10 s after the launch with nothing written, after three
  runs of the collector. The cluster with no module held 175 to 181 MiB of
  heap and 1,135 to 1,200 MiB resident.
- The 4-task run polled every task without a pause; the others every 5 ms.
  Polls are events on the task's thread, so the rows of a change in this
  table are loaded by the measuring. The quiet runs below are not.
- 32 tasks with 4 threads in 2 workers (`p4-t032-4threads.log`): launch
  3.4 s; at rest 762 MiB resident; every task shows a change at a median of
  528 ms; an act 3.82 ms; 5,000 changes 31.5 s; a start 12.1 s.
- 32 tasks with 46 tables (`p4-t032-46tables.log`, stopped after its first
  lines): launch 12.2 s; at rest 1,885 MiB resident, 61 MiB of heap. Against
  the 13 tables: (1,885 − 684) MiB for 1,056 more table partitions, 1.1 MiB
  each.

**A change of the base, with nothing else running** [ran]. One record
appended to the base's depot; the probe's own journal says when every task
had written its copy; one task is asked every 2 ms until it shows the
point. 120 changes each, after 20 not counted. Milliseconds from just
before the append.

| Tasks, threads, workers | Tables (microbatch topologies) | The depot's ack | Every task had written: median, 9 in 10, slowest | Visible on the polled task: median, 9 in 10, slowest |
|---|---|---:|---:|---:|
| 4, 2, 1 | 13 (2) | 2.0 | 57, 80, 94 | 105, 130, 140 |
| 16, 2, 1 | 13 (2) | 2.9 | 288, 333, 362 | 394, 431, 468 |
| 16, 2, 1 | 6 (1) | 2.6 | 224, 237, 328 | 318, 334, 429 |
| 32, 2, 1 | 13 (2) | 8.3 | 585, 606, 674 | 747, 768, 828 |
| 32, 2, 1 | 6 (1) | 9.8 | 448, 485, 546 | 609, 660, 722 |
| 32, 4, 2 | 13 (2) | 2.8 | 383, 401, 506 | 501, 519, 627 |
| 64, 2, 1 | 13 (2) | 194.5 | 691, 1,658, 1,751 | 1,009, 1,967, 2,079 |
| 64, 2, 1 | 6 (1) | 36.5 | 316, 977, 1,121 | 663, 1,328, 1,452 |
| 64, 4, 2 | 13 (2) | 61.3 | 742, 832, 1,139 | 948, 1,056, 1,348 |

From the first task's write of a change to the last's: a median of 0.06 to
0.88 ms, at most 3.44 ms, in every run.

**What it does not show.** A real cluster; more than one copy of a task;
tables with data on disk; the store's own walk; how many acts a task
thread carries in a second. The two traps of this probe: `slurp` fails on
a file of `/proc`; and polling every task without a pause held the base's
gate back, so the first run with 32 tasks was stopped and is not in the
table.

---

## Two traps for whoever writes Rama dataflow next

- A range select whose end is an Integer finds nothing in a run keyed by
  Longs, with no error (probe 1, A).
- A call of a Clojure function with 20 arguments from the dataflow failed
  at run time (`NoSuchMethodError` on `SemiFunction.invokeBasic`), and the
  worker started again for ever (probe 1, first run; `gate.clj` now builds
  the answer from three maps).
