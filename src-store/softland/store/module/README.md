# Module — what runs in Rama

[Parent: store](../README.md) · [Store source entry](../../../README.md).

The topologies of the store's module: the base's gate, the lanes' gate, what
the door reads, and what a reader asks. Every file here requires Rama. [module.clj](../module.clj),
one folder up, declares the module `Store` with its two depots of acts and
adds these to it. No topology appends to a depot.

| File | What it does | What it owns |
|---|---|---|
| [walk.clj](walk.clj) | Judges one arrival: makes the reads that the seam asks for, then the writes that it gives. Both gates call it. It names no key of the judge. | Nothing. It borrows the calling gate's tables for one call. |
| [waiting.clj](waiting.clj) | The lanes' gate's two operations: an act that arrives is judged, or waits in its lane when its point is not here yet; and the look at the lanes that wait. | Nothing. It borrows the lanes' gate's tables. |
| [streaming_gate.clj](streaming_gate.clj) | The lanes' gate, for every lane but the base: one act is one event on its lane's task. | The six tables of the lanes' record, and two for what waits. |
| [microbatch_gate.clj](microbatch_gate.clj) | The base's gate: one act is one event on the base's task; then what the act changed in the policy goes to every task, under its new base point. | The six tables of the base's record, and `$$copy`, on every task. |
| [door_reads.clj](door_reads.clj) | Three query topologies: what the door reads before a send, the depot of a lane, and the answer to an act by its id. | Nothing. It borrows both gates' tables. |
| [lane_reads.clj](lane_reads.clj) | One query topology, `ask-a-lane`: one question of a reader, answered in one turn of the lane's task. It is the one file that reads a gate's index. | Nothing. It borrows both gates' tables. |

What a gate decides is in no file here. The reads and the writes of an act
are the seam's ([gate/seam.clj](../gate/seam.clj)) and the rules edition's
([gate/join.clj](../gate/join.clj)); where each lands in a table is
[record/keys.clj](../record/keys.clj)'s. So a new key of the judge changes
nothing in this folder.

A reader's question is [read_path/lanes.clj](../read_path/lanes.clj)'s in the
same way: this folder makes the reads that it asks for. While it runs the task
does nothing else, so a question is held to the number of reads that one act may
cost. Pushes watch the index and the rights points directly and cost no query.

## One act

1. The depots partition by lane, so an act arrives on its lane's task, in the
   lane's order.
2. The seam checks its form and its ceilings. A thing refused there is a row
   beside the line and holds no id.
3. One read by its id. An act judged before is found there and writes nothing.
4. Its point is the later of its stamp and its place's clock. When this task's
   copy of the base does not hold that point, the act waits (below).
5. The rules edition at that point asks for reads, in rounds, and answers. All
   rows of the act are written.

Steps 2 to 5 are one event: no other act runs on the task between the first
read and the last write, and a reader sees all its rows or none.

## The base's copy

Every change of the policy or of a person's record makes the next base point.
The base's gate writes what changed on every task, under that point. A lanes'
gate reads its own task's copy at the act's point and never asks another task.
Only what a gate reads is copied.

A door stamps the point that the lane's own task holds (`door-read`), so in a
live store the point is always there.

## An act whose point is not here yet

It waits in a run of its lane, and the lane's later acts behind it. Twice a
second each task looks at its waiting lanes and judges, in order, what can be
judged by then. Other lanes go on. The sender's append is acked and her act has
no answer yet; `answer-by-act-id` gives nil for it.

An operator sees what waits in `$$streaming-waiting-lanes` under `lanes`. In a
live store it is empty. A lane that stays there holds an act that no door
stamped, or the module lacks a rules edition that it once had.

Why it is not failed and run again: [waiting.clj](waiting.clj).

## Failure

| What fails | What Rama does | What is left |
|---|---|---|
| A worker, at the lanes' gate | Runs its records again from its last checkpoint, in order. | An act already judged is found by its id. The count of strays can be too high. |
| A worker, or a batch, at the base's gate | Sets every table of the gate back, on all tasks, and runs the batch again. | Nothing twice. |
| An act whose judging throws | Nothing: the seam refuses it in the code's name, at its position. | A row with `:the-judge-threw` or `:a-fold-threw`. |
| A stream batch, for want of a copy on another node | Keeps the worker, holds later records back, and runs the batch again. | Nothing: the order of every lane held (`R4/night/two-nodes.md`, question 11). |
| A stream batch in which an event waits for something | Fails it after 5 seconds, keeps the worker, and runs it again after later records. | A lane's order is lost. No event of the gates may wait, and none does. |

## Starting a second run

A second module over the same depots makes the same tables (law 4). It is a
module that mirrors the two depots under the same names and calls
`softland.store.module/add-gates-and-reads`.
`softland.store.second-run/SecondRun` is one, for the same number of tasks.

- With the same number of tasks, give it `softland.store.module/given`.
- With another number, give it `{:hop? true}` beside the table of editions.
  Each act then goes to its lane's task first, and the lanes' gate is a
  microbatch topology. Rama takes only a power of two as a number of tasks.
- Both gates can be started at once; acts then wait for the base. To keep
  that short, launch it with `add-base-gate` alone, wait until the base's
  depot is read, and add `add-lanes-gate` by an update.

`test-store/softland/store/second_run_proof.clj` does each of these.

## Launching

- The number of tasks is the launch's and is fixed for the module's life. Sid
  gave 32 (16 December 2026). Nothing in the code names it.
- A table of rules editions with a gap throws where the module is defined, so
  it cannot be deployed.
- The module sets `pstate.proxy.limit` to 20,000 pushes on one table on one
  task; Rama's own default is 1,000. The read path stops at 18,000 for a table
  on all tasks together.
- Set `worker.max.direct.memory.size` with `--configOverrides`, at the launch
  and again at every update: `ops/store-worker.yaml` holds the value and how
  it was found, and `bin/store-node` deploys with no file that lacks it. At
  Rama's default of 500 MB this module launches, and then neither an update
  nor the restart of a worker that ended comes through
  (`R5/deploy-report.md`). It cannot be raised through `worker.child.opts`.

## A copy of the store

Rama's own backups need its paid licence. Two roads without it, both run in
`R5/deploy-report.md`:

- [depots_copy.clj](../depots_copy.clj) writes the two depots into files while
  the store runs, the lanes' first, and puts them back into an empty store, on
  any number of tasks. It holds the store and no other module.
- `bin/store-node <root> backup <folder>` stops the node, copies its data
  folder and starts it. It holds every module of the node, at the cost of the
  time that the store is closed.
