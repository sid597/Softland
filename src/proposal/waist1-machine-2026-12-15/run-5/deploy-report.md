# D1's report: the store alone on a real Rama cluster

17 December 2026, branch `path2/deploy` from `b19682b1`. A step named like
`24-update` is a log in
`/mnt/data/projects/research/softland/deploy-rehearsal/logs/`. Times are UTC.
What to do at the real deploy is in `deploy-steps.md`; the scripts that ran are
in `rehearsal/`.

## At the top

1. **The store runs on a real cluster, and every comparison held.** One node,
   Rama 1.6.0, 32 tasks. After each launch, update, killed worker, second run
   and restore, every table on every task was what the pure step makes of the
   two depots. The only one that did not come back is the copy that should not
   be taken (point 4).
2. **The memory outside the heap: 1,536 MB for each worker.** At Rama's default
   of 500 MB the store launches and then cannot be updated: it was closed to
   writes for 115 s and the update was given up. A worker that ended did not come
   back at all. At 700 MB an update hung with the store closed for 25 minutes,
   until I cut the node. 900 passed.
3. **The machine: 4 cores, 16 GB, 100 GB of disk.** The most that all of Rama
   held was 5.6 GiB in an update and 8.4 GiB in an update beside a second run.
4. **The backup: copy the two depots while the store runs, every day or more
   often, and the whole node stopped before each update.** The first takes a
   second, holds up no act, and comes back on any number of tasks. A copy of a
   running node's files did not start again.
5. **The hazard that the brief names is real, and the order of the copy rules it
   out.** Base first and lanes 5 s later: 878 acts in 64 lanes name a point that
   the copy does not have. Lanes first: none.

## What it started from (step 0)

- The worktree at `b19682b1`. `H4a` has since landed on `path2/module`
  (`1546126a`); it is not in this rehearsal. See "What D2 runs again".
- One container stood for the deploy's one machine (`rehearsal/box.sh`, image
  `n3-rama-node:1`). It had no network but its own loopback, so it took no port
  of this machine. Of the disk it saw one root under
  `…/deploy-rehearsal/`, the worktree and the Maven jars, the last two to read
  only. So `/mnt/data/rama` could not be reached from it. The zip was copied out
  of that folder once; nothing else was done there.
- 12 GiB was its limit, and no step met it.
- Each step that loads the machine ran behind the cluster's one lock
  (`rehearsal/step.sh`). The lock was waited for 253 s in all. One step, the
  update that hung, held it for 25 minutes; nobody stood behind it when I looked.

## Each step

| Step | Ran | How long | What it showed |
|---|---|---|---|
| 1. The jar | yes | 3 s | `clojure -X:build softland-modules-jar`: 57 files, 600 KB. Of `fcffdef8` only that function came over, and it packs `src-store` alone |
| 1. The node up, the launch | yes | 18 to 38 s; 22 to 28 s | `bin/store-node`; tasks, threads and workers are arguments |
| 2. Red | yes, three times | 190 s; 160 s; 25 min | An update at 500 MB is given up; a killed worker at 500 does not come back; an update at 700 hangs |
| 2. The value | yes | 40 s an update | See "The memory" |
| 3. Acts | yes | 28 s | 27 first acts, then 4,096 of lanes and 667 of the base, 222 a second, two lanes on every task. A lane's act took 26 ms at the median, 364 ms for 99 in 100 |
| 3. The comparison | yes | 11 to 43 s | 22 times on eight nodes; held each time |
| 4. An update, acts arriving | yes | 40 s | No writes for 8.5 s; held |
| 4. A worker killed, acts arriving | yes | 16 s | No writes for 16.0 s; held |
| 5. A second run, acts arriving | yes | 63 s with the sender | 26,259 + 2,509 things; its tables held; the store's acts waited 0.6 s at most |
| 5. An update of the store beside it | yes | 39 s | Passed; held |
| 6. Copies: four ways | yes | below | |
| 6. Restores: six | yes | below | Five held, one did not start |
| 7. Stopped | yes | 6 to 7 s a node | Every container is gone; the folders are left |

Not run: a machine of its own, a reboot, a real loss of power, Auth, the
callers, the second of the two live file copies put back (the first had already
failed), and an update at 600 MB (700 had failed).

**The hands took the real cluster as they were.** `cluster_hand.clj` was given
a real cluster manager and nothing in it was changed. Only its `launch!` and
its wait for the base's batches are for the in-process cluster; the rehearsal's
hand (`test-store/softland/store/node_hand.clj`) waits for every answer
instead.

## The memory

### Red, at Rama's default of 500 MB

`06-update-default`. At rest the worker held 482 of the 500 MiB. The update's
new workers died, again and again, with

```
Cannot reserve 1048576 bytes of direct buffer memory (allocated: 523792643, limit: 524288000)
```

and the conductor wrote "Data transfer stalled during module update, aborting".
The store took no act for 115.5 s. Then the old module went on; 152 sends were
sent again, nothing was lost, and the tables held (`07-hold`).

### Red, a worker that ends at the default

`64-kill-worker-at-the-default`. The worker of a store with about 4,800 acts was
killed. Its successor died of the same error, and the next: six starts in 60 s,
none through. Then the setting was given to the running module with Rama's own
command, `rama changeConfigOverrides`. The next worker came up and acts were
taken again 17 s later; the store had been closed for 106 s, 75 of them my
wait. The tables held (`65-hold`).

So at the default it is not only the update. **One crash of a worker closes the
store until someone acts.**

### Red, an update with 700 MB

`66-update-700m`. The new workers died of the same error (limit 734003200), 45
starts in 20 minutes. Rama did not give up. The module stood in
`UPDATE_FLUSH_FALLING` and took no act from 10:10:55 until I cut the node at
10:36. Rama refused another setting ("Module operation in progress"), has no
command that ends an update, and a new start of the conductor changed nothing
(`66b-way-out-of-a-stuck-update`).

**The way out that worked:** the depots of the hanging store could still be
read. They were copied (13,801 + 1,217 things, 0.4 s) and put back into a new
node, which held (`66c`, `70-…`); 95 s from the empty root to the last act.

### What it needs

| Limit | Launch | Update, acts arriving | Worker killed | Held outside the heap at the most |
|---|---|---|---|---:|
| 500 MB (Rama's) | passes | **given up**, 115.5 s without writes | **does not come back** | the limit |
| 700 MB | not run | **hangs**, 25 min without writes until cut | not run | the limit |
| 900 MB | not run | passes, 8.5 s | not run | not kept |
| 1,000 MB | not run | passes, 7.0 s | not run | 892 MiB |
| 1,536 MB | passes | passes, 8.5 s | passes, 16.0 s | not kept |
| 2,000 MB | not run | passes, 7.2 s; again 7.1 s | passes, 16.2 s | 965 MiB |

- At rest it is about 1 MiB for each table on each task: 482 to 486 MiB for 15
  tables on 32. The probe's rule holds.
- A worker that starts over kept tables takes about twice that while it has the
  room, and makes do with less. 965 MiB is the most it took with 2,000 to take
  from.
- The least that passes an update is between 700 and 900.
- **1,536 is 965 with half as much again**, and 1.7 times the 900 that passed on
  tables that were small and warm. It is a limit and not a
  reservation: the worker's memory was the same under 1,536 as under 2,000.
- The rule for another number of tables: tables × tasks × 2 × 1.6 MiB. At 24
  tables on 32 tasks that is 2,460 MB. It is raised before the module with more
  tables is deployed, since the update that brings them needs it.

**My position:** keep 1,536. It stands in `ops/store-worker.yaml`, and
`bin/store-node` launches and updates with no file that lacks the setting, so
the step cannot be forgotten. It cannot see that a value is too low: that is the
rule above, and a copy of the depots before each update.

## What the node needs

| | All of Rama, resident, at the most |
|---|---:|
| Just launched | 3.3 GiB |
| At rest, after acts | 3.9 GiB |
| An update (three workers for a while) | 5.6 GiB (6.3 under the 2,000 limit) |
| A second run beside it | 6.4 GiB |
| An update of the store beside a second run (four workers) | 8.4 GiB |

At rest: ZooKeeper 0.15, the conductor 0.8, the supervisor 0.8, the worker 1.6
to 2.3 GiB.

- **Memory.** Auth's worker comes on top, and the runtime. I take Auth's as 1.5
  GiB at rest and the runtime's as 2; neither was measured. An update beside a
  second run is then 12 GiB. **16 GB is my position.** 8 GB holds the store
  alone and no update beside anything.
- **Disk.** Every table partition that has been written to holds about 75 MiB
  that RocksDB sets aside and has not used. That is 19 GB for a nearly empty
  store, twice that with a second run beside it (40,837 MiB) and 42 GB with an
  update then (41,901). The acts are small: 87,000 acts are 7 MB in a copy and
  370 MB as the whole node. **100 GB.** A disk of 40 GB would fill at the first
  second run.
- **Cores.** Not measured by itself. 2 task threads, and the rest for an
  update's second set of workers: 4.

## The copies

| | What | No act acked for | Comes back |
|---|---|---|---|
| **The two depots, while it runs** (`40`, `41`) | 86,979 things in 1.1 s, what came since in 0.4 s; 7 MB | nothing beyond the usual (0.6 s at most) | yes: on 32 tasks and on 16 |
| **The whole node, stopped** (`48`) | 370 MB; 7 s to stop, under 1 s to copy, 38 s to start | 38.4 s | yes |
| The whole node, every process frozen while the last changes are copied (`46`) | 370 MB; frozen for 0.5 s | 0.8 s | yes |
| The files of a running node (`45`) | 1.0 s | nothing beyond the usual | **no** |

| Restore into an empty root | Until it answers | Held | After 2,000 acts more |
|---|---|---|---|
| Stopped copy (`51`) | 46 s | 72,044 + 7,504 things | held |
| Frozen copy (`52`) | 33 s | 65,976 + 6,917 | held |
| Running copy (`53`) | never | — | — |
| Depots, 32 tasks (`54`) | 284 s: 27 up, 22 launch, 235 to put back | 86,752 + 9,182 | held |
| Depots, 16 tasks (`55`) | 244 s | 86,752 + 9,182 | held |
| Depots of the store that hung (`70`) | 95 s | 13,801 + 1,217 | held (9,500 more) |

On 32 tasks and on 16 the depots' copy gave the same verdicts: 32,425 taken,
24,045 refused by `:live`, 12,920 by `:limit`, 3,807 by `:backed`.

**The files of a running node.** The worker started and stopped without end on
"Streaming offset verification failed", `:current-offset 1555, :expected-offset
1556`: a table's files were copied a moment earlier than those that say how far
the gate had come. It was stopped after two minutes, and its clean stop did not
end either. This is one copy, of one second; I expect a slower one to be worse.
Do not take it.

**What Rama gives.** Its built-in backups are behind the paid licence
(`rama-reference/docs`, "Backups"). The free road that its pages leave is the
clean stop, `shutdownCluster`, and a copy of the files.

### The hazard, by name

A lane's act names a base point that the copy's base does not have.

- **In a copy of a running node's files:** could not be looked at, since that
  copy does not start.
- **In a frozen or a stopped copy:** none. Every process stands still, so the
  files are of one moment.
- **In a copy of the depots:** it depends on which is read first. A lane's act
  names a point only after the base made it, so reading where the lanes end and
  then where the base ends cannot cut a point off. Looked for in the copy taken
  while acts arrived: 4,839 points, no act ahead (`42-ahead`).
- **Red** (`71-…`): the base's depot copied first and the lanes' 5 s later, acts
  arriving. The copied base makes 912 points; 878 acts in 64 lanes name a later
  one, up to 962. Put back, each would wait in its lane with every later act of
  the lane behind it, and be judged when the base reaches that number again, by
  another policy. That last is read in the code (`module/README.md`, "Failure"),
  not run. Without the 5 s the wrong order also came out whole (`44`): a point
  takes about 0.7 s to reach the lanes, so it would be a fault that shows
  rarely.

### My position

- **Daily, or every hour: `depots-copy` into one folder, and that folder sent
  off the machine.** It holds up nobody, it is small, it writes only what is
  new, it can be read and held to the pure step on any machine without a
  cluster, and it depends neither on Rama's version nor on the number of tasks.
  What it costs is the restore: the gates judge everything again, about 4
  minutes for each 100,000 acts here. At a million acts that is 40 minutes, and
  putting back with more than one act in flight for each task is then worth
  building.
- **Before an update or a new Rama: `store-node backup` too.** 38 s closed, at a
  time you choose. It is the quick way back, and the only one that holds Auth.
- **A copy that has never been put back is not a backup.** Put one back before
  act 1 is kept, from where it lies off the machine.
- **What is lost** when the disk dies is what came since the last copy. With one
  copy of the data there is no way round that; an hourly copy costs a second.
- The frozen copy works and is the fastest to come back. I leave it out: it is
  not a road that Rama's pages give.

## What else it showed

- **A depots' copy also lifts the number of tasks.** Rama fixes it for a
  module's life. The copy of a 32-task store came back on 16 and held, so 32 can
  be left later, for the time of one restore.
- **An acked act is on the disk.** In 15 s, each of 2,978 writes to a depot and
  4,066 to Rama's replication log was followed by a forced write (JFR,
  `39-forced-writes`). RocksDB's own files were not seen.
- **Rama asks nobody who they are.** Its ports listen on every address. The
  firewall is a condition of the first act, not a nicety.
- **Two settings that Rama's pages advise for production are not set** and stand
  at their defaults: `pstate.maximal.schema.validations` and
  `pstate.validate.subindexed.structure.locations`. They check more and cost
  speed. I left them on: a wrong row is worse than a slow one now.

## Where this differs from `R4/night/two-nodes.md`

| | The probe: 13 tables, two nodes, a stand-in | Here: 15 tables, one node, the store |
|---|---|---|
| A failed update at the default closes the store for | about 11 minutes | 115.5 s |
| A start over kept tables, one act waited at most | 7.9 s | 8.5 s |
| A killed worker, appends stood still | 15.9 s | 16.0 to 16.2 s |
| Buffers outside the heap at rest | 421 MiB for 416 partitions | 482 to 486 for 480 |
| An act through the door, median; 99 in 100 | 5.6 ms; 9.3 ms | 20 to 26 ms; 320 to 420 ms |
| What an update needs outside the heap | not looked for | 965 MiB |

- **How long a failed update closes the store** has no bound that I can give: 115
  s and 25 minutes here, 11 minutes in the probe. Both here stood in the same state,
  `update-flush-falling`. What makes Rama give up was not found.
- **An act costs four times the stand-in's.** One sender waited there; here 8
  sent at once over 64 lanes, and one to the base, and the store's gate does the
  real work. The two are not one measure, and this is no ceiling.
- The base's delay was not measured by itself here. The last act of the base
  was answered 0.9 to 1.0 s after the last append, in each run.

## Chosen for someone who runs Softland

Each is a default in a file or an argument, and theirs to change:

- 2 threads and 1 worker for 32 tasks: what the probe measured. Changed later
  with `rama scaleExecutors`.
- A heap of 2,048 MB for a worker (Rama's default is 4,096). The most in use
  was 315 MB. Raise it when tables are large.
- 1,536 MB outside the heap, in `ops/store-worker.yaml`; another file can be
  given.
- ZooKeeper by itself, from the release's own jars, clearing its old snapshots.
  Rama's `devZookeeper` is, by its own page, not for production.
- Every host is `localhost`, so a copy starts on another machine as it is. A
  second node needs real addresses, and so a change of the configuration.
- A clean stop is waited for 15 minutes and nothing is killed after it.
- The depots' copy is in Nippy, as Rama writes a value. It is read by this
  code; a form that another program reads is not made.

## What D2 runs again

`H4a` (`path2/module` at `1546126a`) changes the gates (`join`, `seam`,
`stands`, `voices`) and neither `module.clj` nor `tables.clj`: still 15 tables.

- **As it stands now:** the comparison after a launch, an update and a put-back
  (`rehearsal/hand.sh … hold`), since the verdicts are the gates'. Not the
  memory.
- **If a later mend adds a table or an index:** the value first, by the rule
  above; then the launch, the update and the killed worker with acts arriving;
  the second run, since `second_run.clj` takes its tables from the same list.
- **In any case, with Auth beside it:** the memory of the whole node, the copy
  before an update, and what of Auth a depots' copy lacks.

## What stands between this and D2

- The callers (`C1b`, `C2`) and Sid's merges.
- Auth: its module in the jar, its memory, its copy.
- The machine: its firewall, a unit that starts the node after a reboot, the
  timer that sends the copy away and the place that it goes to.
- The deploy branch's `bin/land deploy runtime` still says `--tasks 4` and names
  no memory. It was not changed here. `bin/store-node` should take its place, or
  it must be given both.
- A fresh session of another model reads this branch before the real deploy.

## Checked, and assumed

**Checked by a run:** every number above, in the log beside it, but for those
named here as not measured.

**Assumed:** that a container on this machine stands for a small server: its
disk is an NVMe and its cores are fast, so the times will be longer there. That
tables with a year's acts in them still start over in about the memory measured
with 98,000. Auth's and the runtime's memory.

**Mended on the way:** `depots_copy.clj` hid `partition` behind a parameter of
that name and its first run failed; the run in the logs is the one after.
`kill-worker.sh` found its own shell among the workers once, so
`11-kill-worker` ends with 137; the worker was killed as meant.

## What is left on disk

`…/deploy-rehearsal/`: the nodes' folders, the copies and the logs, **134 GB**.
Nothing of it is needed once this is read; deleting it is yours. No container
and no process of this session runs. `NOW.md` was not touched, since nothing
was committed outside `path2/deploy`.
