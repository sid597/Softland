# The steps of the real deploy: the store alone

Written by D1 (17 December 2026) and mended by D1m (17 December 2026) from
rehearsals on clusters that are thrown away, including a cold run on a bare
Ubuntu 24.04 image with no `.m2` and no Clojure CLI. Each step stands beside
the command that ran and what it printed. `D2` adds its own where a line
begins **[D2]**. What each number rests on is in `deploy-report.md`; D1's logs
are in `/mnt/data/projects/research/softland/deploy-rehearsal/logs/` and
D1m's red/green logs (including the bare-machine walk) are in
`/mnt/data/projects/research/softland/deploy-rehearsal/d1m/`.

`<root>` is the folder of the node on its machine. No command below has a
default root. Never give it `/mnt/data/rama`: `bin/store-node` refuses a
folder that its own `install` did not make, refuses `up` when another cluster
holds ports 2000, 1973 or 8888, and refuses every command that speaks to Rama
unless `<root>`'s own conductor holds port 1973.

## 0. The machine (not rehearsed on rented hardware: yours to choose)

- Linux (**Ubuntu 24.04 LTS** rehearsed bare: `ubuntu:24.04`), 4 cores,
  100 GB of disk. Memory is Sid's to choose after `D2` measures Store, Auth
  and the runtime together (D1's 16 GB estimate had no Auth, no runtime, no
  swap, and only 80-byte acts; writing 160 × 16 MiB ceiling acts grew one
  Store worker's native RSS to 9.0 GiB via RocksDB write buffers). Configure
  swap space (e.g. 8 GB) so updates and large restores cannot trigger the
  Linux OOM-killer.
- Packages on bare Ubuntu 24.04 (tested with nothing else installed):

  ```
  apt-get update && apt-get install -y \
      openjdk-21-jre-headless python3 unzip procps rsync coreutils util-linux gawk
  ```

  (Use `openjdk-21-jdk-headless` instead of `jre` if you also want `jcmd` /
  `jstack` on the machine.) No `clojure` CLI and no `~/.m2` cache are needed
  on the server.
- **Open-file limit (`nofile`): at least 65,536.** Ubuntu 24.04 defaults to
  soft `1024`, hard `4096`. On 32 tasks (15 tables = 480 RocksDB instances),
  the Store worker opened **3,170** FDs at empty launch (**3,816** across all
  Rama processes), **3,309** after 1,092 acts (**3,955** total), and peaked at
  **4,933** in one worker (**8,750** total) during a module update
  (`d1m/green/item6-green-bare-ubuntu.log`). At Ubuntu's default `4096` hard
  limit, launch passes and the **first module update crashes with
  `RocksDBException: Too many open files` and wedges the node**
  (`d1m/red/item6-red-fd-limit.log`).
  - Set permanently for login shells in `/etc/security/limits.d/99-softland.conf`:

    ```
    * soft nofile 65536
    * hard nofile 65536
    ```

    Then log in again and verify `ulimit -Sn` and `ulimit -Hn` both print at
    least `65536`. `bin/store-node up` refuses to start if `ulimit -Hn < 65536`
    and raises the soft limit to `65536` automatically when the hard limit
    allows it.
  - Set `LimitNOFILE=65536` in any systemd unit (`[D2]`).
- **A firewall that lets in nothing but the runtime's HTTPS and your SSH.**
  Rama asks nobody who they are, and these ports listen on every address of
  the machine: 1973 (conductor), 8888 (its page), 3000 and up (supervisor and
  workers). Whoever reaches them can append to a depot and read every table.
  ZooKeeper's, 2000, is held to `127.0.0.1`.
- The clock kept by the system (the door stamps it on each act).
- Something that starts the node after a reboot (e.g. systemd units with
  `LimitNOFILE=65536`; do not use `Type=simple` on `bin/store-node up`).
  **[D2]**

## 1. The jar and files copied to the server

On the machine with the repository:

```
clojure -X:build softland-modules-jar
```

3 s. It writes `target/softland-modules.jar` (~210 KB, 57 entries: the store's
source, no library; Rama's unpacked release supplies Clojure, Rama and Nippy).
**[D2]** adds Auth's source to it.

Copy all four to the server (into one deploy folder, e.g. `/srv/softland`):

- `target/softland-modules.jar`
- `bin/store-node`
- `ops/store-worker.yaml`
- `rama-1.6.0.zip`

## 2. The node

```
bin/store-node <root> install rama-1.6.0.zip
bin/store-node <root> up
```

```
a node at /srv/node-1, its data in /srv/node-1/data
18:17:35 the node is up: /srv/node-1
```

26 s on bare Ubuntu 24.04 (`d1m/green/item6-green-bare-ubuntu.log`; 27 s in
D1 `20-up`). ZooKeeper, the conductor and one supervisor run. The licence is
the free one inside the release: nothing is installed and nothing is paid.

## 3. The launch

```
bin/store-node <root> launch target/softland-modules.jar \
    softland.store.module/Store ops/store-worker.yaml 32 2 1
```

```
18:17:37 launch of softland.store.module/Store --tasks 32 --threads 2 --workers 1
18:18:02 softland.store.module/Store runs as instance 9ba872b7-…
```

27 s (`d1m/green/item6-green-bare-ubuntu.log`; 27 s in D1 `21-launch`). **32
is for the module's life** (must be a power of two). 2 threads and 1 worker
can be changed later (`rama scaleExecutors`). `ops/store-worker.yaml` sets
`-Xmx2048m -Xss2m`, `worker.max.direct.memory.size: "1536m"`, and
`replication.replog.recency.cache.size: 4`; a file without direct memory is
refused.

**[D2]** Auth's launch; the runtime's `setup`, which sends the base's first
acts as the base's first owner; `serve`; the first sign-in.

## 4. Look that it stands

```
bin/store-node <root> status
```

```
quorum.QuorumPeerMain    pid 2853   resident    150 MiB
daemon.conductor         pid 2898   resident    844 MiB
daemon.supervisor        pid 3189   resident    780 MiB
daemon.worker            pid 3752   resident   1482 MiB
```

(From bare Ubuntu 24.04 just after launch; after 1,092 acts the worker stood
at `1562 MiB`, `d1m/green/item6-green-bare-ubuntu.log`. In D1, a store just
launched held `1569 MiB` in `02-memory`, `1613 MiB` after 4,817 acts in
`23-memory`, and `2316 MiB` after ~29,000 acts in `29-memory`.)

In the rehearsal, every table on every task was also held to what the pure
step makes of the two depots (`softland.store.node-hand hold`). Note that
`node-hand` lives in `test-store/` and is not inside `softland-modules.jar`;
run it only from a machine with the repository, while the store is small.

## 5. A copy and put-back before the first act that stays

Before Act 1 is kept, rehearse a non-empty copy off the machine and a restore
back on a throwaway root `<test-root>`:

1. Install, `up` and `launch` `<test-root>` (Steps 2–3), and send at least one
   throwaway act so the copy is non-empty.
2. Run Step 8 (`copy` + two-step `rsync` off the machine), then fetch that
   off-machine folder back to `<fetched>`.
3. **Stop `<test-root>` cleanly before starting a second root on the same
   machine:**

   ```
   bin/store-node <test-root> stop
   ```

4. Run Step 9 (`install`, `up`, `launch`, `put-back`) into `<test-restore>`
   from `<fetched>`, and check `status` (and that the throwaway act answers).
5. **Stop `<test-restore>` cleanly (`bin/store-node <test-restore> stop`)**
   before installing and launching the real `<root>` for Act 1.

## 6. An update

```
bin/store-node <root> update target/softland-modules.jar \
    softland.store.module/Store ops/store-worker.yaml
```

```
18:18:28 update of softland.store.module/Store
18:19:07 softland.store.module/Store runs as instance ebb46282-…
```

42 s on bare Ubuntu (`d1m/green/item6-green-bare-ubuntu.log`); 40 s in D1,
where the store took no act for 8.5 s and each sender's act went through when
it came back (`24-update`). **The overrides file is given again every time: an
update does not inherit it.** Before a module with more tables is deployed,
raise `worker.max.direct.memory.size` in it first; the file says by how much.

**Take a copy of the depots first (Step 8): it takes seconds.** An update
whose new workers have too little direct memory leaves the store closed to
writes. Rama gave it up after 115.5 s once (`06-update-default`), and the old
module went on with nothing lost; another time it was still closed after 25
minutes (`66-update-700m`). What to do then is in Step 11.

## 7. A restart

A worker that ends is started again by the supervisor: nothing to do. It was
killed under load and the store took acts again after 16 s (`26-kill-worker`).

To stop the node cleanly, and to start it again:

```
bin/store-node <root> stop
bin/store-node <root> up
```

The clean stop took 6 s on bare Ubuntu (`d1m/green/item6-green-bare-ubuntu.log`;
6 to 7 s in D1). If it does not come to its end it kills nothing and says so;
leave it running and read `<root>/release/logs/conductor.log`.

Only when a node hangs in an update and cannot be stopped cleanly (Step 11),
end its own processes after taking a depots copy:

```
bin/store-node <root> force-stop
```

## 8. The copies

Two kinds. Both are free; Rama's own backups need its paid licence.

**Every day, and as often as you like: the two depots, while the store runs.**

```
bin/store-node <root> copy target/softland-modules.jar <folder>
```

```
copy 1088 things of *streaming-depot, 5 things of *microbatch-depot in 435 ms
```

(From bare Ubuntu 24.04, 6 s total with JVM start and `rsync`,
`d1m/green/item6-green-bare-ubuntu.log`. On D1's larger store: 78,732 + 8,247
things in 1,113 ms and an incremental 8,020 + 935 in 426 ms, `40-depots-copy`
and `41-depots-copy-what-came-since`; on D1m's 2.4 GiB store of 160 × 16 MiB
ceiling acts: 192 + 27 things in 9,972 ms, `d1m/green/item3-green-large-acts-attempt1.log`.)

Under the hood `bin/store-node <root> copy` verifies `<root>`'s own conductor
holds port 1973 and runs with `-Xss2m -Xmx2g` against
`target/softland-modules.jar:<root>/release/rama.jar:<root>/release/lib/*`
(no `.m2` and no Clojure CLI). Chunk files are bounded by bytes (16 MiB) and
written via `.part` + `fsync` + atomic move; `<folder>/manifest.edn` is
written last and in one move only after both `*streaming-depot` and
`*microbatch-depot` finish. A copy into a folder belonging to another store is
refused before anything is written.

**Sending the copy off the machine so only a finished one lands there:**
hold one `flock` across `copy` and a two-step `rsync` (chunk files first,
`manifest.edn` second, never `--delete`):

```
flock <folder>.lock bash -c '
  bin/store-node <root> copy target/softland-modules.jar <folder>
  rsync -a --exclude="*.part" --exclude="manifest.edn" --exclude="manifest.edn.tmp" \
      <folder>/ <remote>:<dest>/
  rsync -a <folder>/manifest.edn <remote>:<dest>/manifest.edn
'
```

Because `manifest.edn` is synced only after all chunk files it names have
finished transferring, even an interrupted `rsync` leaves `<remote>:<dest>`
with the previous complete copy (or no `manifest.edn` on the first run), never
a torn one. Where `<remote>:<dest>` lives and the timer that runs this are
**[D2]**.

**Before every update of a module, and before a new Rama: the whole node,
stopped.**

```
bin/store-node <root> backup <new folder>
```

```
18:20:48 the node is stopped, cleanly: /srv/node-2
18:20:48 copied: 71M in /srv/copies/cold
18:21:27 the node is up: /srv/node-2
```

45 s on bare Ubuntu (`d1m/green/item6-green-bare-ubuntu.log`; 38 s closed and
`370M` in D1 `48-cold-copy`). This is the only copy here that holds Auth's
tables, and what `depots-copy` lacks of Auth is open. **[D2]**

**Never copy the data folder of a node that runs.** A store put back from such
a copy did not start (`53-node-live-restore`).

## 9. A restore

Try it once from the copy that left the machine, before Act 1 is kept (Step 5).

**On the same machine, stop any running node first** (`bin/store-node <old root> stop`,
or `bin/store-node <old root> force-stop` if hung in an update) before bringing
up `<new root>`. `bin/store-node <new root> up` refuses while ports 2000, 1973
or 8888 are held by another root.

**From the depots' copy**, into a new root, with a new launch:

```
bin/store-node <new root> install rama-1.6.0.zip
bin/store-node <new root> up
bin/store-node <new root> launch target/softland-modules.jar \
    softland.store.module/Store ops/store-worker.yaml 32 2 1
bin/store-node <new root> put-back target/softland-modules.jar <folder>
```

```
put-back 5 things of *microbatch-depot, 1088 things of *streaming-depot in 8675 ms
```

74 s total on bare Ubuntu (`d1m/green/item6-green-bare-ubuntu.log`); on D1's
95,934-thing copy, 27 s `up`, 22 s `launch`, and 235 s `put-back`
(`54-node-depots-…`, roughly 4 minutes per 100,000 small acts); on D1m's
2.4 GiB copy of 160 × 16 MiB ceiling acts, 30.5 s `put-back`
(`d1m/green/item3-green-large-acts.log`).

`put-back` verifies the folder, `manifest.edn`, every partition, every file's
size, SHA-256 digest and internal store header, and that both target depots
are empty before appending anything. It appends `*microbatch-depot` first and
waits until `microbatch-gate` has processed every offset and propagated
`$$copy` to every task; then it appends `*streaming-depot` and waits until
`streaming-gate` has judged every lane and nothing remains waiting, failing
non-zero otherwise. **Let no writer (`serve`) in until `put-back` exits 0.**

The jar must hold every rules edition present in the copy. The number of tasks
must be a **power of two**; what was rehearsed is **32 and scaling down to 16**
(`55-node-depots-on-16-tasks-…`; scaling up was not run and requires raising
`worker.max.direct.memory.size` first).

**From the whole node's copy**, into a new root (after stopping any running
node on the machine):

```
bin/store-node <new root> install rama-1.6.0.zip
cp -a <copy>/data/. <new root>/data/
bin/store-node <new root> up
```

46 s until the store answered (`51-node-cold-restore`). No launch: the copy
holds the modules. The same Rama, 1.6.0.

After either: `bin/store-node <new root> status` (and verify the store answers
before opening `serve`).

## 10. A second run of the gates over the kept depots

For tables to be made again by other code, beside the store that goes on:

```
bin/store-node <root> launch target/softland-modules.jar \
    softland.store.second-run/SecondRun ops/store-worker.yaml 32 2 1
bin/store-node <root> destroy softland.store.second-run/SecondRun
```

**Launch `SecondRun` with the store's exact number of tasks (32).** Rama
accepts another task count without error and silently routes mirrored depot
partitions to the wrong tasks.

Its tables matched the store's own (`29-hold-second-run`), and no act of the
store waited longer for it. In D1's rehearsal, `SecondRun`'s worker added
1,939 MiB resident (`29-memory`: 6,048 MiB without page cache, 6,452 MiB with
page cache), and updating `Store` beside it peaked at 8,645 MiB (8.44 GiB) in
Rama RSS (`30-update-beside`). Check free memory first, and do not update
`Store` while `SecondRun` stands unless at least 9 GiB are free for Rama
alone.

## 11. When a worker does not come back

The sign is in `<root>/release/logs/worker-*.log`: "Cannot reserve … bytes of
direct buffer memory", and the supervisor starts the worker again every 10 s.

**Outside an update**, give the module more, without a deploy:

```
<root>/release/rama changeConfigOverrides softland.store.module/Store ops/store-worker.yaml
```

The store took acts again ~17–20 s after `changeConfigOverrides`
(`64-kill-worker-at-the-default`).

**In an update**, Rama refuses that ("Module operation in progress"), clean
`stop` hangs, and restarting the conductor changes nothing
(`66b-way-out-of-a-stuck-update`). But the depots can still be read. In order:

1. Copy the depots from the node that hangs into a new folder:

   ```
   bin/store-node <root> copy target/softland-modules.jar <new folder>
   ```

   (`66c-depots-copy-of-a-stuck-store`: 13,801 + 1,217 things in 398 ms.)
2. **End the hanging node's own processes and free ports 2000, 1973 and 8888:**

   ```
   bin/store-node <root> force-stop
   ```

3. Bring up `<new root>` with enough memory in `ops/store-worker.yaml` and
   restore with Step 9's first road: `install`, `up`, `launch`, `put-back`.
   (95 s from empty root to last act in D1 `70-…`.)

This brings back the store. What it means for Auth is open. **[D2]**

## What this half does not show

- A second machine, its network, its firewall, its disk.
- A start after a reboot, and a real loss of power. The nearest that ran: every
  process stopped at one moment and the files of that moment put back, which
  came up whole (`52-node-frozen-…`).
- Auth, `setup`, `serve`, a sign-in, the callers. **[D2]**
- Tables with a year's data. The largest here held 95,934 small acts (D1) and
  2.4 GiB of 16 MiB ceiling acts (D1m).
