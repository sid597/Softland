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

---

## D1m

Model: Gemini 4 Neon (`gemini-4-neon`), 17 December 2026, on branch
`path2/deploy` from `3c5710ca` (against `RD1` at `origin/cloud/rd1`,
`25a256dc`, and `R5/ACT-1-CUT.md`). Every red and green log, helper script and
node folder is kept under
`/mnt/data/projects/research/softland/deploy-rehearsal/d1m/`. Every step that
loaded the machine ran behind `cluster.lock` inside isolated containers; every
container started in this session was stopped by ID.

### The six mends, red and green

1. **A root reaches its own cluster and no other (`RD1` 1).**
   - **Red** (`d1m/red/item1-red-rd1-probe.log`): unedited
     `rd1_probe_store_node.sh` in a loopback-only `ubuntu:24.04` container
     showed Probe 1A (`store-node up` exited `0` and ran conductor/supervisor
     against foreign listeners on ports 2000/1973) and Probe 1B (`destroy` on a
     never-started root destroyed `softland.store.module/Store` on
     `localhost:1973`).
   - **Mend** (`bin/store-node`): exact argv matching in `/proc/*/cmdline`
     (`pids()`, immune to regex injection, prefix collisions and shell
     self-matching); `/proc/net/tcp{,6}` + `/proc/*/fd` socket-inode ownership
     checks (`port_in_use`, `owns_port`); `up` refuses before starting any
     daemon if ports 2000, 1973 or 8888 are held by another process and waits
     until this root's own daemons own ports 2000 and 1973; `launch`, `update`,
     `destroy`, `stop`, `backup`, `copy` and `put-back` all require
     `need_own_conductor`; added `force-stop` (ends only this root's processes,
     supervisor first, without speaking to `localhost:1973`); updated Steps 5,
     9 and 11 in `deploy-steps.md` with explicit stop-before-second-root order.
   - **Green** (`d1m/green/item1-green-probes.log`,
     `d1m/green/item1-4-5-green-real-cluster.log`): unedited
     `rd1_probe_store_node.sh` Probes 1A & 1B both refuse (`exit 1`, 0 calls to
     `rama`); extra probe verifies all 7 commands refuse even with a fake
     non-owning conductor and `force-stop` leaves prefix-similar roots
     untouched; on a real 32-task cluster (`green-45-a` / `green-45-b`), a
     second root is refused on `up`, `destroy`, `stop`, `copy` and `put-back`
     while `green-45-a` runs, and `green-45-a force-stop` frees ports cleanly
     so `green-45-b up` succeeds.

2. **A copy says what it holds, and `put-back` holds it to that (`RD1` 2 & first
   half of 5).**
   - **Red** (`d1m/red/item2-red-rd1-probe.log`): unedited
     `rd1_probe_depots_copy.clj` reproduced all six breaks (Probes A–F):
     nonexistent folder exited `0`, missing prefix chunk restored silently,
     torn Day-2 incremental copy restored streaming ahead of base, partial
     empty check mutated `*microbatch-depot` before rejecting non-empty
     `*streaming-depot`, copying a 1-part cluster into a 2-part folder stitched
     a Frankenstein mix, and `.DS_Store` created a phantom empty partition.
   - **Mend** (`src-store/softland/store/depots_copy.clj`): framed chunk files
     (`SLDC0001` magic + internal header `{:format :store-id :module :depot
     :partition :from}` + length-prefixed `[offset thing]` records + trailer
     `{:to :count}`), written via `.part` + `fsync` + atomic move;
     `manifest.edn` written last via `.tmp` + `fsync` + atomic move + dir
     `fsync` only after both `*streaming-depot` and `*microbatch-depot` finish,
     holding store identity, partition counts, start/end offsets, anchor/tail
     record digests, and every file's size and SHA-256; `copy!` refuses another
     store's folder before writing anything; `put-back!` calls `verify-copy!`
     and checks both target depots empty across all partitions before appending
     anything; Step 8 in `deploy-steps.md` uses a shared `flock` and two-step
     `rsync` (chunk files first, `manifest.edn` last, no `--delete`).
   - **Green** (`d1m/green/item2-green-probes.log`): unedited
     `rd1_probe_depots_copy.clj` immediately throws at Probe A
     (`:copy-folder-missing`); exhaustive runner (`green2_probe_depots_copy.clj`)
     passes 22/22 checks (Probes A–F individually, failed initial copy with no
     manifest, torn Day-2 restoring only consistent Day-1 + Day-3 recovery,
     same-partition-count foreign store rejected, missing file, truncated file,
     1-byte trailer flip, 1-byte payload flip -> `:file-digest-mismatch`,
     missing partition dir, wrong first-file offset, foreign file even with
     tampered manifest, and extra unlisted foreign chunk file).

3. **A copy of large acts (`RD1` 3).**
   - **Red** (`d1m/red/item3-red-large-acts.log`,
     `d1m/red/item3-red-worker-oom-trace.log`): a real 32-task node
     (`d1m/nodes/red-large`) holding 160 × 16 MiB incompressible acts
     (16 rows × 1 MB each, near `:value-bytes` 1 MiB and `:act-bytes` 18 MiB;
     2.56 GiB raw across all 32 partitions) crashed unmodified `depots-copy
     copy` under `-Xmx2g` (`EXIT=1`, `CallbackException`) and OOM-killed the
     live worker inside `depot_partition_read_range`
     (`java.lang.OutOfMemoryError: Java heap space`).
   - **Mend** (`src-store/softland/store/depots_copy.clj`,
     `ops/store-worker.yaml`): bounded fixed thread pool
     (`max-concurrent-partitions = 2`), adaptive byte-bounded reads starting at
     1 record (`target-read-bytes = 512 KiB`, `max-read-count = 8`), streaming
     record-by-record framed chunk writes (`max-file-bytes = 16 MiB`, never
     materializing a chunk in heap), and streaming record-by-record verification
     and `put-back!` (never thawing whole files). Also set
     `replication.replog.recency.cache.size: 4` in `ops/store-worker.yaml` (see
     "Changes beyond this page" below).
   - **Green** (`d1m/green/item3-green-large-acts-attempt1.log`,
     `d1m/green/item3-green-large-acts.log`): on the exact same `red-large`
     node, mended `bin/store-node ... copy` (`-Xss2m -Xmx2g`) copied all 192
     streaming + 27 microbatch things (2.4 GiB on disk across 96 chunk files of
     16–31 MiB) in 9,972 ms (`EXIT=0`, 0 worker OOMs); mended
     `bin/store-node ... put-back` (`-Xss2m -Xmx2g`) restored all 2.4 GiB into
     empty `green-3-full` in 30,516 ms (`EXIT=0`, 0 worker OOMs), with 160/160
     16 MiB acts immediately `:accepted` and all 32 tasks at `:base-point 25`.
     (Note: restoring 2.56 GiB of large acts needed a 20 GiB container because
     RocksDB native write buffers grew worker RSS to 9,241 MiB; see findings
     below.)

4. **`put-back` is done when the store has judged what was put back (`RD1` 5,
   second half).**
   - **Red** (`d1m/red/item4-red-put-back-early.log`): on a base-heavy store
     (227 base acts, 16 lanes / 32 lane acts), unmodified `put-back!` exited
     `0` in 2,451 ms while `answer-by-act-id` was still `nil` for the last base
     act and all 16/16 lanes, and `door-read :base-point` was still `72`
     instead of `125`.
   - **Mend** (`src-store/softland/store/depots_copy.clj`, `deploy-steps.md`):
     `put-back!` appends `*microbatch-depot`, polls
     `rama/microbatch-depot-info` until every partition's processed offset
     reaches the appended end, checks the last non-stray base act's answer and
     that `door-read :base-point` has converged across all tasks; only then
     appends `*streaming-depot` (using `:ack` on strays and each partition's
     last record), polls `answer-by-act-id` for every lane's last non-stray
     act, and verifies `$$streaming-waiting` and `$$streaming-waiting-lanes`
     are empty on every task, failing non-zero on timeout. Step 9 lets no
     writer in before `put-back` exits `0`.
   - **Green** (`d1m/green/item1-4-5-green-real-cluster.log`,
     `d1m/green/item4-green-negative-waiting.log`): on the same base-heavy
     store (227 base acts, 17 lanes), immediately on `put-back!` return
     (3,705 ms): last base act answered (`true`), `0 / 17` lanes unanswered,
     all tasks converged at `:base-point 125`, and `node-hand hold` `HELD`. On
     an IPC negative test with an act stamped ahead of base (`:base-point 999`),
     `put-back!` refused to finish and exited non-zero
     (`:streaming-gate-not-caught-up`).

5. **The worker's stack (`RD1` 8).**
   - **Red** (`d1m/red/item5-red-worker-stack.log`): worker launched with
     `3c5710ca`'s `ops/store-worker.yaml` had `ThreadStackSize = 1024` KiB
     (JVM default 1 MiB, no `-Xss`) and Step 8 named no `-Xss` for
     `depots-copy`.
   - **Mend** (`ops/store-worker.yaml`, `bin/store-node`, `deploy-steps.md`):
     set `-Xss2m` in `worker.child.opts` (`"-Xmx2048m -Xss2m"`) and in
     `bin/store-node`'s `copy`/`put-back` JVM (`-Xss2m -Xmx2g`).
   - **Green** (`d1m/green/item1-4-5-green-real-cluster.log`): `jcmd VM.flags`
     verified `ThreadStackSize = 2048 {command line}` (`-Xss2m`); the deepest
     acts the door lets in (256 nested sets, 256 nested maps, 256 nested
     vectors -> `:accepted`; 257 nested sets at door depth ceiling 260 ->
     `:refused :malformed`) were sent through the real node, held, copied via
     `bin/store-node ... copy` (`-Xss2m`), put back via `put-back!` (`-Xss2m`),
     and held to the pure step (`HELD`, no difference).

6. **The steps run on a new machine (`RD1` 4).**
   - **Bare image chosen:** Ubuntu 24.04 LTS (`ubuntu:24.04`,
     `sha256:b70dd3c4c01054b2d52f59986b17a9b070612a0a8eee1bc8a8dde885bd120e18`),
     with no `.m2`, no Clojure CLI, and no git repo mounted.
   - **Red** (`d1m/red/item6-red-bare-ubuntu.log`,
     `d1m/red/item6-red-fd-limit.log`): following `3c5710ca`'s Step 1 omitted
     `rama-1.6.0.zip` (`store-node install` exited 2); after supplying the zip
     under Ubuntu 24.04's default `nofile=1024:4096`, OpenJDK bumped soft to
     4096 so empty launch barely passed (3,170 FDs), 4,096 acts reached 3,335
     FDs, and the **very first module update crashed with
     `org.rocksdb.RocksDBException: Too many open files`** and wedged the
     cluster in `UPDATE_FLUSH_FALLING`; Step 8/9 commands had placeholders with
     no `clojure` or `.m2`.
   - **Mend** (`bin/store-node`, `R5/deploy-steps.md`): Step 0 lists exact apt
     packages (`openjdk-21-jre-headless python3 unzip procps rsync coreutils
     util-linux gawk`) and raises `nofile` to `65536`
     (`/etc/security/limits.d/99-softland.conf` and `LimitNOFILE=65536`);
     `bin/store-node up` enforces `ulimit -Hn >= 65536` and raises soft to
     `65536`; Step 1 lists `rama-1.6.0.zip`; Steps 8 and 9 run via
     `bin/store-node <root> copy` and `bin/store-node <root> put-back` against
     `target/softland-modules.jar:<root>/release/rama.jar:<root>/release/lib/*`
     with no placeholders. Also updated Step 4's unlogged status numbers,
     Step 9's task-count claim (power of two; 32 and down to 16 run), and
     Step 10's `SecondRun` task-count warning.
   - **Green** (`d1m/green/item6-green-bare-ubuntu.log`): every step from bare
     `ubuntu:24.04` (`nofile=65536`, no `.m2`, no `clojure`, no repo, only the
     4 Step-1 files) ran cold to `BARE_WALK_EXIT=0`: `install` + `up` (26 s),
     `launch` (27 s), `status`, 1,092 real acts across all 32 tasks, `update`
     (42 s; measured open FDs: **3,170** worker / **3,816** total at launch,
     **3,309** / **3,955** after acts, **4,933** single-worker peak / **8,750**
     total Rama peak during update), `flock` + `copy` + two-step `rsync` (6 s),
     clean `stop` (6 s), full `install` + `up` + `launch` + `put-back` from the
     off-machine copy into `/srv/node-2` (74 s total, 8,675 ms `put-back`),
     64/64 restored lanes verified `:accepted` + a new act accepted on top,
     whole-node `backup` (45 s), and clean `stop` (6 s).

### Changes beyond this page

- **`replication.replog.recency.cache.size: 4` in `ops/store-worker.yaml`:**
  Not in D1m's six items, but Item 3's `put-back` of 160 × 16 MiB ceiling acts
  could not be shown without it. Rama's default (`500` replog entries per task
  thread = 1,000 cached in heap) OOM-killed the `-Xmx2048m` worker after ~40
  consecutive 16 MiB acts during both live writes (`d1m/red/item3-red-large-acts.log`)
  and `put-back` (`d1m/green/item3-green-large-acts-attempt1.log`). Setting `4`
  (on a 1-node `replicationFactor=1` cluster no follower reads this cache)
  eliminated the worker JVM OOM completely (`d1m/green/item3-green-large-acts.log`).
- **`bin/store-node` `copy` / `put-back` subcommands, exact `pids()`, exact
  `one_supervisor == "1"`, and `ulimit -Hn >= 65536` guard:** added alongside
  Items 1, 5 and 6 so that `copy`/`put-back` share root-isolation, `-Xss2m`,
  and placeholder-free release classpath, and `up` fails fast on default
  Ubuntu `nofile=4096`.
- **`test-store/softland/store/node_hand.clj` (`copy-in-the-wrong-order`):**
  updated to call the new 4-arity options map `{:in-order [base lanes]
  :between-depots #(Thread/sleep 5000)}` because `copy!` now refuses 1-depot
  partial copies.

### Chosen for someone who runs Softland

Each is a default in code or config and theirs to change:

- `STORE_NODE_MIN_NOFILE` = `65536` (`bin/store-node`); raised in
  `/etc/security/limits.d/99-softland.conf` and systemd `LimitNOFILE`.
- `worker.child.opts: "-Xmx2048m -Xss2m"`, `worker.max.direct.memory.size:
  "1536m"`, `replication.replog.recency.cache.size: 4` (`ops/store-worker.yaml`;
  raise the replog cache when adding replicas).
- `depots_copy.clj` bounds: `max-concurrent-partitions = 2`,
  `target-read-bytes = 512 KiB`, `max-read-count = 8`, `max-file-bytes = 16 MiB`,
  `STORE_PUT_BACK_WAIT_MS` = `1800000` (30 min); chunk format `SLDC0001` with
  `manifest.edn` committed last.
- `bin/store-node <root> copy` and `put-back` JVM flags: `-Xss2m -Xmx2g`,
  client logs routed to `<root>/release/logs/depots-copy.log`.

### What D2 must run again

- Everything listed in D1's "What D2 runs again" (after merging `path2/module`
  with `H4m`, `path2/callers`, and `path2/deploy`), plus:
- **Store + Auth + Runtime (`serve`) together under real load, updates, and
  large acts**, recording cgroup peak RSS and open FDs (Auth adds 7 × 32 = 224
  RocksDB instances on top of Store's 480) to give Sid the final machine size
  (16 GB + swap vs 32 GB) and check whether `pstate.rocksdb.options.builder`
  should cap RocksDB's shared write-buffer / block-cache footprint.
- **One act at each of the door's ceilings** on the merged `H4m` store through
  a real node (including the 1,024-byte keyword ceiling from `H4m`, not present
  in `b19682b1`).
- **Auth's own direct-memory overrides and backup/restore story**, systemd
  units with `LimitNOFILE=65536` and reboot test, and the `flock` + two-step
  `rsync` off-machine timer.

### Found and not mended, sorted by `ACT-1-CUT.md`

- **RocksDB native memory on 32 tasks × 15 tables under sustained large acts**
  (`d1m/green/item3-exp-replog4-depotcache1.log`,
  `d1m/green/item3-green-large-acts.log`): restoring 160 × 16 MiB acts (2.56
  GiB) grew one Store worker's resident memory to **9,241 MiB (9.0 GiB)** via
  RocksDB C++ write buffers across the 480 DB instances, triggering a Linux
  cgroup OOM kill in a 12 GiB container with no swap (succeeded cleanly in a
  20 GiB container with 0 Java OOMs). **Meets Tests 2 and 5** (worker kill /
  machine sizing with no swap); not mended here because machine sizing, swap
  and RocksDB tuning with Store + Auth + Runtime belong to `D2` (and Sid's
  machine-size call).
- **In `b19682b1`, a newly added `:sign-in-way` in `:base` was not visible to
  a lane until the following base point** (observed while writing
  `bare_smoke.clj`; already mended on `path2/module` in `H4a`, not touched
  here — **resolved on merge**).
- **Intentionally left for after Act 1 per `ACT-1-CUT.md` ("Not here"):**
  `RD1` 6 (`store-node` `before` probe false-success, rotated-log `stop`,
  `backup` trap on copy failure, numeric `need_memory` check), `RD1` 9 guard in
  `second_run.clj`, `RD1` 10 D1 report numbers (D1's prose above was left
  untouched), `RD1` 11 (`node-hand` gaps and smaller faults), and systemd
  reboot supervision.

