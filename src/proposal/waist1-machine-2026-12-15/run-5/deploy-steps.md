# The steps of the real deploy: the store alone

Written by D1 (17 December 2026) from a rehearsal on a cluster that is thrown
away. Each step stands beside the command that ran and what it printed. `D2`
adds its own where a line begins **[D2]**. What each number rests on is in
`deploy-report.md`; the whole output of every step is in
`/mnt/data/projects/research/softland/deploy-rehearsal/logs/`, under the name
given here.

`<root>` is the folder of the node on its machine. In the rehearsal it was
`…/deploy-rehearsal/node-2`, inside a container that stood for the machine.
No command below has a default root. Never give it `/mnt/data/rama`:
`bin/store-node` refuses a folder that its own `install` did not make.

## 0. The machine (not rehearsed: yours to choose)

- Linux, 4 cores, 16 GB of memory, 100 GB of disk. Grounds in the report.
- Java 21, Python 3, `unzip`, `pgrep` (procps). `rsync` for the copies.
- **A firewall that lets in nothing but the runtime's HTTPS and your SSH.**
  Rama asks nobody who they are, and these ports were open on every address of
  the machine: 1973 (conductor), 8888 (its page), 3000 and up (supervisor and
  workers). Whoever reaches them can append to a depot and read every table.
  ZooKeeper's, 2000, is held to the machine itself.
- The clock kept by the system (the door stamps it on each act).
- Something that starts the node after a reboot. The rehearsal started it by
  hand; a systemd unit that calls `up` is not written. **[D2]**

## 1. The jar

On the machine with the repository, then copied over with `bin/store-node` and
`ops/store-worker.yaml`:

```
clojure -X:build softland-modules-jar
```

3 s. It wrote `target/softland-modules.jar`: the store's source, no library.
**[D2]** adds Auth's source to it.

## 2. The node

```
bin/store-node <root> install rama-1.6.0.zip
bin/store-node <root> up
```

```
a node at …/node-2, its data in …/node-2/data
09:25:43 the node is up: …/node-2
```

27 s (`20-up`). ZooKeeper, the conductor and one supervisor run. The licence
is the free one inside the release: nothing is installed and nothing is paid.

## 3. The launch

```
bin/store-node <root> launch target/softland-modules.jar \
    softland.store.module/Store ops/store-worker.yaml 32 2 1
```

```
09:25:45 launch of softland.store.module/Store --tasks 32 --threads 2 --workers 1
09:26:10 softland.store.module/Store runs as instance 50182f62-…
```

27 s (`21-launch`). **32 is for the module's life.** 2 threads and 1 worker can
be changed later (`rama scaleExecutors`). The memory setting is in the
overrides file, and a file without it is refused.

**[D2]** Auth's launch; the runtime's `setup`, which sends the base's first
acts as the base's first owner; `serve`; the first sign-in. In the rehearsal
the proofs' hand sent the base's first acts through the door (`22-first-acts`).

## 4. Look that it stands

```
bin/store-node <root> status
```

```
quorum.QuorumPeerMain    pid 18     resident    160 MiB
daemon.conductor         pid 72     resident    810 MiB
daemon.supervisor        pid 358    resident    767 MiB
daemon.worker            pid 711    resident   2247 MiB
```

(From the restored node `node-cold`, with 75,000 acts. A store just launched
showed 1,613 MiB for its worker.)

In the rehearsal every table on every task was then held to what the pure step
makes of the two depots (`… softland.store.node-hand hold`). It only reads, so
it can be run on the real store too, while that is small.

## 5. A copy before the first act that stays

Step 8, once by hand, and one put back, before act 1 is kept.

## 6. An update

```
bin/store-node <root> update target/softland-modules.jar \
    softland.store.module/Store ops/store-worker.yaml
```

```
09:27:19 update of softland.store.module/Store
09:27:58 softland.store.module/Store runs as instance a6d24842-…
```

40 s; the store took no act for 8.5 s of them, and each sender's act went
through when it came back (`24-update`). **The overrides file is given again
every time: an update does not inherit it.** Before a module with more tables
is deployed, raise the value in it first; the file says by how much.

**Take a copy of the depots first (step 8): it takes seconds.** An update whose
new workers have too little memory leaves the store closed to writes. Rama gave
it up after 115 s once, and the old module went on with nothing lost; another
time it was still closed after 25 minutes. What to do then is in step 11.

## 7. A restart

A worker that ends is started again by the supervisor: nothing to do. It was
killed under load and the store took acts again after 16 s (`26-kill-worker`).

To stop the node, and to start it:

```
bin/store-node <root> stop
bin/store-node <root> up
```

The stop took 6 to 7 s. If it does not come to its end it kills nothing and
says so; leave it running and read the conductor's log.

## 8. The copies

Two kinds. Both are free; Rama's own backups need its paid licence.

**Every day, and as often as you like: the two depots, while the store runs.**

```
java -Xmx2g -cp <the store's classpath> clojure.main -m \
    softland.store.depots-copy copy <folder>
```

```
copy 78732 things of *streaming-depot, 8247 things of *microbatch-depot in 1113 ms
```

and half a minute later, into the same folder, only what had come since:

```
copy 8020 things of *streaming-depot, 935 things of *microbatch-depot in 426 ms
```

(`40-depots-copy`, `41-…`; 7 s each with the start of the JVM.) Acts went on
arriving; none was held up. Then the folder goes off the machine. Files in it
never change once written, so an `rsync` sends the new ones only, and it must
not be told to delete. Where it goes, and the timer that does it, are not
written. **[D2]** The classpath is the one `clojure -Spath -M:store-module`
prints; on the real machine it is the runtime's own.

**Before every update of a module, and before a new Rama: the whole node,
stopped.**

```
bin/store-node <root> backup <new folder>
```

```
09:36:56 the node is stopped, cleanly: …/node-2
09:36:56 copied: 370M in …/node-2/copies/cold
09:37:34 the node is up: …/node-2
```

The store took no act for 38 s (`48-cold-copy`). This is the only copy here
that holds Auth's tables, and what `depots-copy` lacks of Auth is open. **[D2]**

**Never copy the data folder of a node that runs.** A store put back from such
a copy did not start (`53-node-live-restore`).

## 9. A restore

Try it once from the copy that left the machine, before act 1 is kept.

**From the depots' copy**, into a new root, with a new launch:

```
bin/store-node <new root> install rama-1.6.0.zip
bin/store-node <new root> up
bin/store-node <new root> launch target/softland-modules.jar \
    softland.store.module/Store ops/store-worker.yaml 32 2 1
java … -m softland.store.depots-copy put-back <folder>
```

```
put-back 9182 things of *microbatch-depot, 86752 things of *streaming-depot in 229574 ms
```

27 s, 22 s and 235 s (`54-node-depots-…`): **50 s, and 4 minutes for each
100,000 acts.** Nothing else may write to the store until it ends, and it
refuses a store that is not empty. The jar must be of the edition of the gates
that ran when the copy was taken.

**From the whole node's copy**, into a new root:

```
bin/store-node <new root> install rama-1.6.0.zip
cp -a <copy>/data/. <new root>/data/
bin/store-node <new root> up
```

46 s until the store answered (`51-node-cold-restore`). No launch: the copy
holds the modules. The same Rama, 1.6.0.

After either: `status`, and the tables held to the pure step as in step 4.

## 10. A second run of the gates over the kept depots

For tables to be made again by other code, beside the store that goes on:

```
bin/store-node <root> launch target/softland-modules.jar \
    softland.store.second-run/SecondRun ops/store-worker.yaml 32 2 1
bin/store-node <root> destroy softland.store.second-run/SecondRun
```

Its tables were the store's own (`29-hold-second-run`), and no act of the
store waited longer for it. The number of tasks is the store's. It needs 2.3
GiB more while it stands; look at the machine's memory first, and do not update
the store while it stands unless 9 GiB are free for Rama.

## 11. When a worker does not come back

The sign is in `<root>/release/logs/worker-*.log`: "Cannot reserve … bytes of
direct buffer memory", and the supervisor starts the worker again every 10 s.

**Outside an update**, give the module more, without a deploy:

```
<root>/release/rama changeConfigOverrides softland.store.module/Store <overrides file>
```

The store took acts again about 20 s later (`64-kill-worker-at-the-default`).

**In an update**, Rama refuses that ("Module operation in progress"), it has no
command that ends an update, and a new start of the conductor changed nothing
(`66b-way-out-of-a-stuck-update`). But the depots can still be read. So:

1. `depots-copy copy` into a new folder, from the node that hangs: 0.4 s for
   15,000 things (`66c-depots-copy-of-a-stuck-store`).
2. A new root with enough memory in the overrides, and step 9's first road:
   `install`, `up`, `launch`, `put-back`. 95 s, and every act was there
   (`70-…`).

This brings back the store. What it means for Auth is open. **[D2]**

## What this half does not show

- A second machine, its network, its firewall, its disk.
- A start after a reboot, and a real loss of power. The nearest that ran: every
  process stopped at one moment and the files of that moment put back, which
  came up whole (`52-node-frozen-…`).
- Auth, `setup`, `serve`, a sign-in, the callers. **[D2]**
- Tables with a year's data. The largest here held 98,000 things.
