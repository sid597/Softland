Model: Gemini (Antigravity cloud session — not opus).

**Step 0 (cloud environment):**
- Clone commit: `98c2cd7` (`main`), reviewing `git diff b19682b1..3c5710ca` on `path2/deploy` (detached worktree `../wt-deploy`) against `path2/module` (`1546126a`) and `R5/reviews/d1-logs/` (99 logs).
- `java`: OpenJDK `21.0.13.0.3` runs; `clojure`: installed CLI `1.12.8.1686` under `$HOME/.local`, `:store-module` (`com.rpl/rama 1.6.0`, `taoensso.nippy 3.2.0`) and `:build` resolve and run.
- `lake`: not installed (not required by RD1). No Rama cluster was started (`not run: cloud`).

# RD1 — Review of D1's Real-Cluster Rehearsal (`b19682b1..3c5710ca` on `path2/deploy`)

## 1. Verdict

**`deploy after named changes`**

D1 proved the core path on a real one-node Rama 1.6.0 cluster: standalone ZooKeeper + Conductor + Supervisor, 32 tasks, `worker.max.direct.memory.size` via `--configOverrides`, zero lost acked acts across updates/kills/restores, clean mergeability with `path2/module` (`1546126a`), and the right two-tier free-licence backup architecture (`depots-copy` daily + stopped-node copy before updates; never live `data/` copies).

However, **do not deploy cold from `deploy-steps.md` and `3c5710ca` as written**. Following those steps on a fresh Linux VM will hit immediate blockers (`ulimit -n` 1024 vs 480+ RocksDB instances; unrunnable `java -cp <the store's classpath>` placeholder with no Clojure on the VM), can reach and destroy a running cluster on `localhost:2000/1973` (including `/mnt/data/rama` or the live node during Step 5/9/11), can silently corrupt or zero-restore backups in `depots_copy.clj`, will OOM `depots-copy` on real-sized acts, omits `-Xss` from `ops/store-worker.yaml` against `act.clj:69-81`, and under-budgets 16 GB RAM with no swap once Auth, Runtime (`-Xmx4g`), updates, and `depots-copy` run together. All of these are localized, concrete fixes to carry into `D2` and `deploy-steps.md` before Act 1.

---

## 2. Findings (worst first)

### P0 — Fix before Act 1 / real deploy

#### P0-1 `[run]` `bin/store-node` can reach `/mnt/data/rama` or a running live node over `localhost:2000/1973` (breaks Steps 5, 9, and 11 on one machine)
- **Where:** `bin/store-node:12-13, 49-72` (`up`), `105-126` (`deploy`), `134-137` (`install`), `149-153` (`launch`/`update`/`destroy`); `src-store/softland/store/depots_copy.clj:100`; `R5/deploy-steps.md:12-13, 95-97, 187-195, 251-255`.
- **What goes wrong:** `bin/store-node` claims `"a folder that install did not make is refused, so no command reaches a cluster that it was not told of."` That only checks the filesystem marker `<root>/made-by-store-node`. Every installed root hardcodes `localhost` on ports `2000` (ZooKeeper) and `1973` (Conductor):
  1. `up` never checks whether ports `2000`, `1973`, or `8888` are already bound by another cluster. If another cluster (such as `/mnt/data/rama` or the live production store) is running, `<new root>`'s ZooKeeper and Conductor fail to bind, `port_open 2000` and `port_open 1973` immediately succeed against the *foreign* cluster, and `<new root>`'s **Supervisor connects to and joins the foreign cluster**.
  2. `launch`, `update`, and `destroy` never verify that `<root>`'s own conductor PID (`pids daemon.conductor`) is running. Calling `bin/store-node <any-installed-root> destroy softland.store.module/Store` sends `rama destroy` straight to `localhost:1973` — destroying the module in whichever cluster is listening there.
  3. The Docker rehearsal (`rehearsal/box.sh:21`, `--network none`) hid this because each node had an isolated loopback. On a real single VM, Step 5 (`"one put back, before act 1 is kept"`), Step 9 (`"into a new root"`), and Step 11 (`"In an update: depots-copy, then a new root"`) all tell Sid to bring up `<new root>` without telling him to stop/kill `<root>` first (and in Step 11 `store-node stop` hangs and has no force-stop command).
- **How to see it `[run]`:**
  Command: `src/proposal/waist1-machine-2026-12-15/run-5/reviews/rd1/rd1_probe_store_node.sh ../wt-deploy/bin/store-node`
  Printed:
  ```
  === PROBE 1: Cross-cluster loopback reach (up/launch/update/destroy hit foreign cluster on localhost:2000/1973) ===
  11:09:06 the node is up: /tmp/tmp.LDHcjhIaed/node-other
  RESULT_1A: 'store-node up' SUCCEEDED (exit 0) despite foreign cluster holding localhost:2000 & 1973 and ZK/conductor not belonging to /tmp/tmp.LDHcjhIaed/node-other
  Stub rama calls during 'up':
  RAMA_CALLED_FROM_/tmp/tmp.LDHcjhIaed/node-other/release: conductor
  RAMA_CALLED_FROM_/tmp/tmp.LDHcjhIaed/node-other/release: supervisor
  RAMA_CALLED_FROM_/tmp/tmp.LDHcjhIaed/node-other/release: conductorReady
  RAMA_CALLED_FROM_/tmp/tmp.LDHcjhIaed/node-other/release: numSupervisors
  DESTROYED_ON_LOCALHOST_1973: softland.store.module/Store
  RESULT_1B: 'destroy' exit=0 (no conductor of /tmp/tmp.LDHcjhIaed/node-never-up ever ran, yet it invoked rama destroy against localhost:1973):
  RAMA_CALLED_FROM_/tmp/tmp.LDHcjhIaed/node-never-up/release: destroy softland.store.module/Store
  ```

#### P0-2 `[run]` `depots_copy.clj` allows torn backups that break the lanes-before-base invariant, and silently succeeds (`exit 0`) on missing data, missing prefixes, typo paths, and cross-cluster folder stitching
- **Where:** `src-store/softland/store/depots_copy.clj:31-40` (`runs-of`), `48-63` (`copy-partition!`), `65-75` (`copy!`), `76-80` (`copied`), `82-94` (`put-back!`); `R5/deploy-steps.md:158-160`.
- **What goes wrong:** Because `depots_copy.clj` writes chunk files directly into `<folder>` with **no manifest / commit marker / cluster identity**:
  1. **Torn incremental copy & concurrent `rsync` race (violates lanes-before-base!):** `copy!` writes new `*streaming-depot` files first and `*microbatch-depot` files second. If an incremental `copy!` fails or is killed between the two — or if the off-machine `rsync` (encouraged directly against `<folder>` by `deploy-steps.md:158-160`) runs while `copy!` is mid-way — `<folder>` holds day-2 streaming acts naming base points that day-1 `*microbatch-depot` lacks. `put-back!` restores that torn directory with **zero error**, recreating the exact ahead-of-base hazard `depots-copy` was designed to prevent (lanes wait forever or judge against a later policy).
  2. **Nonexistent / typo / empty `<folder>` exits `0`:** `copied` runs `(sort (.listFiles (io/file dir (subs depot 1))))`. On a typo path or missing depot subdir, `.listFiles` returns `nil`, `(sort nil)` returns `()`, and `put-back!` prints `put-back 0 things ...` and exits `0`.
  3. **Missing prefix chunks, missing tail chunks, and missing whole partitions go undetected:** `runs-of` only checks `(partition 2 1 runs)` between surviving files. Deleting `0000000000000000000-0000000000000020000` (e.g. the base's first acts) or losing an entire partition directory silently passes `put-back!`.
  4. **Reusing a backup folder after a restore onto a different task count (or another cluster) silently corrupts it:** `copy-partition!` only checks `start <= from <= to`. Copying a 16-task cluster (more acts per partition) into an existing 32-task backup folder silently stitches the new cluster's tail offsets onto the old cluster's prefix and leaves stale partitions `00016`–`00031` behind.
- **How to see it `[run]`:**
  Command: `cd ../wt-deploy && clojure -M:store-module ../Softland/src/proposal/waist1-machine-2026-12-15/run-5/reviews/rd1/rd1_probe_depots_copy.clj`
  Printed:
  ```
  === PROBE A: put-back! on nonexistent directory silently succeeds with 0 things ===
  put-back! on nonexistent dir /tmp/rd1-nonexistent-... => {"*microbatch-depot" 0, "*streaming-depot" 0} (NO EXCEPTION THROWN!)

  === PROBE B: missing prefix chunk (offsets 0..20000 deleted) silently passes runs-of & put-back! ===
  put-back! with 0..20000 MISSING => {"*microbatch-depot" 2, "*streaming-depot" 0} restored records: [{:lane :base, :n 20000} {:lane :base, :n 20001}]

  === PROBE C: interrupted incremental copy! leaves folder with streaming ahead of base, undetected by put-back! ===
  Day 1 copy: {"*streaming-depot" 1, "*microbatch-depot" 1}
  Day 2 copy failed mid-way as simulated: clojure.lang.ExceptionInfo: simulated read failure {:depot "*microbatch-depot", :p 0}
  put-back! of torn dir SUCCEEDED without error => {"*microbatch-depot" 1, "*streaming-depot" 2}
    restored microbatch: [{:lane :base, :made-point 1}]
    restored streaming : [{:lane #uuid "...", :base-point 1, :id 1} {:lane #uuid "...", :base-point 2, :id 2}]

  === PROBE E: copy! from different-task-count (or rebuilt) cluster into same folder silently stitches partitions ===
  Cluster A (2 parts) copy: {"*streaming-depot" 2, "*microbatch-depot" 1}
  Cluster B (1 part, >= offsets) copy into SAME folder: {"*streaming-depot" 1, "*microbatch-depot" 1}
  Copied streaming partitions now hold Frankenstein mix of A and B: [[{:cluster :A, :s 0} {:cluster :B, :s 1}] [{:cluster :A, :s 1}]]
  ```

#### P0-3 `[read]` `depots_copy.clj` will OOM or overflow Rama RPC limits on real-sized acts (masked by 80-byte rehearsal acts)
- **Where:** `src-store/softland/store/depots_copy.clj:26-27, 56-61, 74, 80, 93`; `R5/deploy-steps.md:143`; `src-store/softland/store/door/declaration.clj:80-81`; `src-store/softland/store/door/ceilings.clj:87`.
- **What goes wrong:**
  1. `things-in-a-read` is hardcoded to `500` records per `foreign-depot-read` call. Rama's depot docs (`references/depot-reference.md`) recommend ~50 KB per fetch; Softland allows up to **1 MiB per row value** (`declaration.clj:80`) and **18 MiB per act** (`declaration.clj:81`; 25 MiB wire/thing ceiling, `ceilings.clj:87`). Fetching 500 acts of even 1 MiB each asks Rama for a **500 MiB single RPC response**.
  2. `things-in-a-file` is hardcoded to `20,000` records, materialized completely in a Clojure vector before `nippy/freeze-to-file` (and thawed completely in RAM by `nippy/thaw-from-file` during `put-back!`), **across all 32 partitions concurrently via `pmap`** inside `java -Xmx2g` (`deploy-steps.md:143`). At a realistic average of just 10 KiB/act (notes, agent outputs), `20,000 × 10 KiB × 32 = 6.4 GiB` in a 2 GiB heap -> guaranteed `OutOfMemoryError` on both backup and restore. At 100 KiB/act, a single partition chunk is 2 GiB.
  3. The rehearsal missed this because `hand/traffic` acts averaged **~80 bytes** (`87,000 acts = 7 MB`, `deploy-report.md:163`).
  4. Fix direction: chunk files by approximate byte size (e.g. 16–32 MiB) or stream record-by-record with a bounded worker pool (e.g. 4 partitions at a time) and adaptive/small `foreign-depot-read` batch size.

#### P0-4 `[read]` + `[run]` `deploy-steps.md` fails cold on a fresh Linux VM (missing `ulimit -n`, unrunnable `depots-copy` classpath, missing `rama-1.6.0.zip`, broken Step 5/11 order)
- **Where:** `R5/deploy-steps.md:17-26` (Step 0), `28-38` (Step 1), `40-45` (Step 2), `91-97` (Steps 4–5), `142-162` (Step 8), `194` (Step 9), `251-255` (Step 11).
- **What goes wrong:** Reading `deploy-steps.md` with only that page and a fresh Linux VM:
  1. **Immediate crash on default `ulimit -n` (`[run]`):** A 32-task, 15-table `Store` worker opens **480 RocksDB instances** (plus depot logs, replication logs, sockets, and Auth's 7×32 = 224 RocksDB instances), requiring ~2,000–3,000+ open FDs at rest and 4,000–6,000+ during updates / SST compaction. Standard Ubuntu 24.04 defaults to soft `1024`, hard `4096` (verified `[run]` on this VM: `ulimit -n -S` -> `1024`, `ulimit -n -H` -> `4096`). Docker raised `nofile` inside the rehearsal container, masking this completely. Step 0 mentions nothing about `LimitNOFILE` / `ulimit -n` (should be >= `65536`).
  2. **Step 8 & Step 9 `depots-copy` commands cannot run on the server (`[read]`):** Step 0 installs `Java 21, Python 3, unzip, pgrep, rsync` — **no `clojure`, no repo, no `.m2` cache**. Step 1 copies only `target/softland-modules.jar` (source only, zero libraries: `build.clj:45-54`), `bin/store-node`, and `ops/store-worker.yaml` (never mentions copying `rama-1.6.0.zip` needed in Step 2!). Then Step 8 says `java -Xmx2g -cp <the store's classpath> clojure.main -m softland.store.depots-copy copy <folder>` (`"The classpath is the one clojure -Spath -M:store-module prints; on the real machine it is the runtime's own"`), and Step 9 writes `java …`. In the rehearsal `hand.sh` mounted the host's git repo and `~/.m2/repository` into the container. On the real VM, `depots-copy` must run against a concrete, rehearsed classpath (e.g. `target/softland-modules.jar:<root>/release/rama.jar:<root>/release/lib/*`, tested without `.m2`!) or a wrapper subcommand on `bin/store-node`. Step 4's `softland.store.node-hand hold` also lives in `test-store/` and is not in `softland-modules.jar`.
  3. **Step 5 & Step 11 ordering traps (`[read]`):** Step 5 (`"Step 8, once by hand, and one put back, before act 1 is kept"`) runs *after* Step 3's launch & `[D2] setup`. If run before `setup` (empty store), `copy` writes zero files and `put-back` silently restores 0 things (proving nothing); if run after `setup`, Act 1 already ran, and running Step 9 on the same machine while `<root>` is up triggers P0-1. In Step 11 (`"In an update"` hang), the hanging node cannot be stopped cleanly (`53-node-live-stop.log`) and `bin/store-node` has no force-kill command, yet Step 11 omits killing the hanging node and verifying ports 2000/1973 are free between `depots-copy copy` and `<new root> up`.
  4. **Missing OS prerequisites in Step 0 (`[read]`):** `realpath` (`coreutils`), `setsid` (`util-linux`), `awk`, `grep`, `tail`, `du`, `wc` (all called by `bin/store-node`), **swap space** (recommended by Rama ops docs for single-node updates), and **process supervision** (`bin/store-node up` detaches via `setsid ... &`, so crashed ZooKeeper/Conductor/Supervisor never restart, and a naive systemd `Type=simple` unit calling `up` will immediately kill the daemons on exit).

#### P0-5 `[run]` + `[read]` `put-back!` exits `0` before gates finish judging, floods `$$streaming-waiting`, mutates `*microbatch-depot` before rejecting non-empty `*streaming-depot`, and has no partial-failure recovery
- **Where:** `src-store/softland/store/depots_copy.clj:82-105`; `R5/deploy-steps.md:194-204`.
- **What goes wrong:**
  1. **Exits `0` before restore is readable (`[read]`):** `put-back!` uses `:append-ack` (depot replication only, NOT topology completion) for both depots and returns as soon as the appends complete. `deploy-steps.md:202` says `"Nothing else may write to the store until it ends"`. If `serve`/writers open right when `put-back` exits, `microbatch-gate` and `streaming-gate` are still replaying: `door-read` returns a stale intermediate `:base-point`, `answer-by-act-id` returns `nil` for restored acts, and `serve` sees half-populated policy/people/lane tables. (In the rehearsal, `node-hand hold` masked this by calling `answered!` for up to 15 minutes.)
  2. **Floods `$$streaming-waiting` on large restores (`[read]`):** Because `put-back!` appends `*microbatch-depot` with `:append-ack` and immediately blasts `*streaming-depot` via 32-thread `pmap` without waiting for `microbatch-gate` to finish the base, streaming acts arriving ahead of `$$copy` get written into `$$streaming-waiting`, then re-read and deleted by `waiting/wake` (2× RocksDB write amplification).
  3. **Partial empty check mutates `*microbatch-depot` before failing (`[run]`):** `put-back!` checks emptiness one depot at a time; if `*microbatch-depot` is empty and `*streaming-depot` is non-empty, `*microbatch-depot` is fully populated before `ex-info` is thrown.
  4. **Interrupted restore leaves store unresumable (`[read]`):** A crash or transient append error halfway through `put-back!` leaves partial depots across 32 partitions; re-running `put-back!` throws `"the store is not empty"`. Meanwhile other `pmap` futures keep appending after one fails, and `-main` calls `(shutdown-agents)` outside `finally` (`depots_copy.clj:105`), hanging the JVM for 60 seconds after any exception.
- **How to see item 3 `[run]`:**
  Command: `cd ../wt-deploy && clojure -M:store-module ../Softland/src/proposal/waist1-machine-2026-12-15/run-5/reviews/rd1/rd1_probe_depots_copy.clj`
  Printed:
  ```
  === PROBE D: put-back! mutates *microbatch-depot before noticing *streaming-depot is non-empty ===
  put-back! threw: the store is not empty: nothing was put back into this depot {:depot "*streaming-depot", :partition 0, :holds 1}
    YET *microbatch-depot was ALREADY mutated to: [{:lane :base, :a 1} {:lane :base, :a 2}]
  ```

---

### P1 — Fix in `D2` / before relying on updates, backups, or machine sizing

#### P1-1 `[run]` `bin/store-node` failure-mode bugs: false-success updates, broken log-rotated `stop`, stopped-on-error `backup`, and bypassable `need_memory` guard
- **Where:** `bin/store-node:78-91` (`stop`), `93-126` (`status_field`, `need_memory`, `deploy`), `154-161` (`backup`).
- **What goes wrong:**
  1. **`deploy()` false success (`exit 0`) on transient `before` probe error (`[run]` Probe 2):** Line 109 calls `before="$(status_field "$module" readTargetId)"` where `status_field` suppresses errors (`2>/dev/null ... || true`). If that one CLI call fails transiently (`before=""`), the very first loop iteration sees `state=RUNNING` and `target=<old-instance-id> != ""`, prints `runs as instance <old-instance-id>`, and **exits `0`** without waiting for the update — masking a failed or hung update as success. (Also breaks for any module whose `getModuleName` differs from its var name.)
  2. **`stop()` breaks across log rotation and leaves orphans if conductor died (`[run]` Probes 4 & 4B):** `stop()` counts lines `before=$(wc -l < "$log")` (`bin/store-node:81`) and polls `tail -n +$((before + 1)) "$log" | grep -q CLUSTER-SHUTDOWN-COMPLETE`. When log4j2 rotates `conductor.log` on a long-lived cluster, `tail` reads past EOF forever, timing out after 15 minutes (`STOP_WAIT_SECS=900`) and aborting `backup` with the store left down. Also if `conductor.log` doesn't exist yet, `wc -l < "$log"` aborts under `set -e`. And if conductor has already exited (e.g., crash or interrupted `stop`), line 80 refuses to stop remaining workers/ZooKeeper.
  3. **`backup` leaves the live node DOWN if `mkdir` or `cp -a` fails (`[run]` Probe 5):** Under `set -e`, a disk-full or permission failure on line 159 exits immediately after `stop` without running `up`, leaving the production store offline and a half-copied `<new folder>` on disk.
  4. **`need_memory` guard is easily bypassed, and other roads omit it (`[run]` Probe 3 + `[read]`):** `grep -q '^worker.max.direct.memory.size:' "$1"` accepts `"500m"`, `""`, `# comment` (YAML null), and even `workerXmaxXdirectXmemoryXsize: "1536m"` (unescaped `.` regex). Separately, `bin/store-node` has no `upgrade` subcommand (so a Rama version upgrade via `rama deploy --action upgrade` bypasses it), `deploy-steps.md:242` calls `rama changeConfigOverrides` directly, and `bin/land deploy` still points to `ops/worker-overrides.yaml` (no direct memory key).
- **How to see it `[run]`:**
  Command: `src/proposal/waist1-machine-2026-12-15/run-5/reviews/rd1/rd1_probe_store_node.sh ../wt-deploy/bin/store-node`
  Printed:
  ```
  === PROBE 2: deploy() false-success (exit 0) when pre-update readTargetId probe returns empty ===
  11:09:06 softland.store.module/Store runs as instance old-instance-aaa
  RESULT_2: 'update' EXITED 0 (false success!) reporting old-instance-aaa without waiting for update

  === PROBE 3: need_memory guard bypasses ===
  RESULT_3 [empty_val]: BYPASSED need_memory -> reached rama deploy!
  RESULT_3 [low_500m]: BYPASSED need_memory -> reached rama deploy!
  RESULT_3 [comment_null]: BYPASSED need_memory -> reached rama deploy!
  RESULT_3 [regex_dot]: BYPASSED need_memory -> reached rama deploy!

  === PROBE 4: stop() misses CLUSTER-SHUTDOWN-COMPLETE across log rotation ===
  no CLUSTER-SHUTDOWN-COMPLETE in 3 s. Nothing was killed: see /tmp/tmp.LDHcjhIaed/node-logrot/release/logs/conductor.log
  RESULT_4: stop FAILED (exit 1) despite CLUSTER-SHUTDOWN-COMPLETE in rotated conductor.log!

  === PROBE 4B: stop() refuses to clean up orphaned worker/ZK if conductor already exited ===
  RESULT_4B: stop refused ('no conductor of /tmp/tmp.LDHcjhIaed/node-logrot runs') while orphaned worker pid 30313 is STILL ALIVE!

  === PROBE 5: backup leaves node STOPPED if cp fails (e.g. disk full / read-only dest) ===
  RESULT_5: conductor was STOPPED by backup, cp/mkdir failed, and 'up' NEVER RAN -> node left DOWN!
  ```

#### P1-2 `[read]` + `[run]` `16 GB` RAM without swap is unsafe during updates under real load + Auth + Runtime
- **Where:** `R5/deploy-report.md:21-22, 143-167`; `R5/deploy-steps.md:17, 230-232`; `deps.edn:110`; `src-auth/softland/auth/module.clj:546-558`; `R5/reviews/d1-logs/{14,24,29}-memory.log`, `30-update-beside.log`.
- **What goes wrong:** D1 sums `8.4 GiB` (Store update beside `SecondRun`) + `1.5 GiB` (guessed Auth at rest) + `2 GiB` (guessed Runtime) = `12 GiB` and recommends **16 GB RAM** (~15.6 GiB usable on Linux) with no swap mentioned. Six real costs are missing or underestimated:
  1. **Runtime heap is configured as `-Xmx4g` in `deps.edn:110`**, not 2 GiB (plus JVM native/metaspace/Jetty threads).
  2. **Rehearsal workers only used 168–315 MiB of `-Xmx2048m`** (`rd1_audit_logs.py`, memory logs) because acts were 80 bytes and reads weren't running. Under real heap load, 2 workers during an update add ~2–3 GiB over the idle rehearsal numbers.
  3. **Container cgroup peaks already exceeded `peak.sh` by 1.1–1.6 GiB:** `24-memory.log` (`1536m`, no `SecondRun`) hit **6.74 GiB (`6902 MiB`)** vs `peak.sh`'s `5.61 GiB`; `14-memory.log` (no `SecondRun`) hit **7.97 GiB (`8166 MiB`)**. `30-update-beside.log` (`8.44 GiB` Rama RSS) ran **with no traffic** (`rehearsal/3-the-value.sh:21`) and recorded **no post-step `memory.sh` cgroup peak**.
  4. **Auth update (2 Auth workers):** Auth has 7 PStates + 4 depots (`auth/module.clj:539-558`), so an Auth update temporarily runs 2 Auth workers (~3–3.8 GiB), not 1.5 GiB.
  5. **Concurrent transient JVMs:** `rama deploy` CLI (~0.6 GiB) runs during every update; scheduled `depots-copy` (`-Xmx2g`, up to 2 GiB) can fire during an update unless locked out; Linux + RocksDB need >=1 GiB for OS + page cache.
  6. **Total during an update:** `OS/cache (1) + ZK/Cond/Sup (1.9) + Store update under real heap (5–6.5) + Auth at rest (1.6–2.0) + Runtime (2–4) + deploy CLI / depots-copy (0.6–2.0)` = **12.1–17.4 GiB** *without* `SecondRun`, and **14.1–20.4 GiB** *with* `SecondRun`. Without swap, Linux OOM-killer can kill a worker or conductor mid-update.
  7. **Disk (100 GB) tight with Auth + `SecondRun` + cold backup:** Store alone preallocated `18–22 GB` (`24-update.log`), `41.9 GB` with `SecondRun` + update (`30-update-beside.log`). Adding Auth's 7×32 = 224 RocksDB partitions (~17 GB at rest / ~34 GB on update), local `depots-copy`, and pre-update cold backups leaves tight headroom unless old local cold backups are pruned and `SecondRun` isn't updated concurrently with Auth.

#### P1-3 `[read]` + `[run]` `ops/store-worker.yaml` omits `-Xss` (against `act.clj:69-81`), `1,536 MB` direct-memory margin is unmeasured on `1536m` or real data, and Auth has no direct-memory overrides
- **Where:** `ops/store-worker.yaml:13-14`; `src-store/softland/store/act.clj:69-81`; `R5/deploy-report.md:116-141`; `src-auth/softland/auth/module.clj:546-558`; `R5/reviews/d1-logs/{02,05,06,23,24,29,64}-memory.log`.
- **What goes wrong:**
  1. **Missing `-Xss`:** `act.clj:69-81` explicitly warns that Nippy freezing a legal 256-deep act takes ~584 KiB of the 1 MiB Linux default stack (leaving only 440 KiB for all Rama + Clojure frames above it) and states deployments must set `-Xss` (e.g. `-Xss2m`) in `worker.child.opts` via `--configOverrides`. `ops/store-worker.yaml:13` sets only `"-Xmx2048m"`. Likewise `deploy-steps.md:143` omits `-Xss` for `depots-copy` (whereas `rehearsal/hand.sh:8` passed `-Xss16m`).
  2. **Direct-memory margin (`1,536 MB`) is a thin guess:** `1536` is `965 MiB × 1.5` rounded to 1.5 GiB, derived from one tiny workload (80-byte acts, 2 threads, 1 copy, 370 MB total). Even at 12.7k tiny acts, at-rest direct memory rose from `481.8 MiB` (`02-memory`) to **`493.7 MiB`** (`06-memory`, peak `500.3 MiB`) — +12 MiB omitted from `deploy-report.md:125`'s `"482 to 486 MiB"`. Direct-buffer peak under `1536m` was **never recorded** (`23/24/29/64-memory.log` all have blank NMT because `ops/store-worker.yaml` lacks `-XX:NativeMemoryTracking=summary`). Because `MaxDirectMemorySize` is a ceiling rather than a reservation, and undershooting it during an update wedges the cluster in `UPDATE_FLUSH_FALLING` (`66-update-700m.log`), `1536m` risks wedging once tables grow, acts are multi-MB, or `scaleExecutors` adds threads/replicas (which inherit old overrides).
  3. **Auth on 32 tasks sits near Rama's 500 MB default:** Auth has 7 PStates (`auth/module.clj:546-558`). On 32 tasks that is 224 partitions (~224 MiB at rest, ~450 MiB on update — right under the 500 MB wall). `D2` must measure and give Auth explicit `worker.max.direct.memory.size` overrides too (e.g. `1024m` for 32 tasks).

#### P1-4 `[read]` Overstated `"comes back on any number of tasks"` claim, and `second_run.clj` silently misroutes if launched on another task count
- **Where:** `R5/deploy-report.md:25, 243-245`; `src-store/softland/store/second_run.clj:10-13`; `src-store/softland/store/module.clj:39-42`; `R5/deploy-steps.md:224-230`.
- **What goes wrong:**
  1. **"Any number of tasks"** is false in Rama: `--tasks` must be a **power of two** (`module/README.md:88`).
  2. D1 only ran scaling **down** (`32 -> 16`, `55-node-depots-on-16-tasks`), never scaling **up** (`32 -> 64`, where `ops/store-worker.yaml`'s `1536m` will crash-loop because `64 × 15 × 2 × 1.6 = 3,072 MB`). And moving `Store` to a new task count via `depots-copy` excludes **Auth** and requires full write downtime for the restore duration (~4 min/100k acts = ~40 min/1M acts).
  3. `second_run.clj:13` calls `(module/add-gates-and-reads setup topologies)` with `module/given` (`:hop? false`) and starts both gates at once. If an operator launches `SecondRun` with a task count different from `Store`'s, Rama accepts the launch and `SecondRun` **silently reads mirrored partitions on the wrong tasks without `|hash *lane`**, corrupting `SecondRun`'s tables. Also, launching both gates at once on a large production store dumps all lane acts into `$$streaming-waiting` while `microbatch-gate` replays the base (unlike `module/README.md:89-91`'s base-first update pattern).

---

### P2 — Log/report accuracy, measurement bugs, and test blind spots

#### P2-1 `[run]` Claims vs logs discrepancies and self-matching bugs in `peak.sh` and `memory.sh`
- **Where:** `R5/rehearsal/peak.sh:12-14`; `R5/rehearsal/memory.sh:8`; `R5/deploy-report.md:50, 55, 82, 85, 103-105, 125, 148-151, 163, 173, 191, 336`; `R5/deploy-steps.md:82-89`; `R5/reviews/d1-logs/`.
- **What goes wrong:**
  1. **`peak.sh` and `memory.sh` matched their own `bash -c` subshells:** `peak.sh` ran `pgrep -f -- "-Drama.home="` inside a `bash -c` containing both `-Drama.home=` and `daemon.worker`, counting itself as **+1 worker** in every log (`24-update.log`, `09-update-again-2000m.log`, `28-second-run.log`, `30-update-beside.log`). That misled `deploy-report.md:149,151` into writing `"An update (three workers for a while)"` and `"beside a second run (four workers)"` (real worker counts were **2** and **3**). `memory.sh` similarly logged a phantom 4 MiB `QuorumPeerMain` in all 11 `*memory*.log` files.
  2. **10 quoted errors/numbers in `deploy-report.md` and `deploy-steps.md` have 0 hits in `d1-logs/`:**
     - `deploy-steps.md:82-85` `status` example (`pid 711`, `2247 MiB` from `node-cold` `"with 75,000 acts"` — `node-cold` actually held 79,548 / 82,056 things); also line 89 calls `1,613 MiB` `"a store just launched"`, whereas `23-memory.log` ran *after* 4,817 acts (just launched in `02-memory.log` was `1,569 MiB`).
     - `deploy-report.md:50`: Step 1 jar build has no log in `d1-logs/`, and building `softland-modules-jar` on `3c5710ca` yields **57 jar entries (49 `.clj` files + 7 dirs + manifest), `200 KB`** — not `600 KB` (`[run]`).
     - `deploy-report.md:82,85` (`06-update-default`): `"allocated: 523792643"` and `"Data transfer stalled during module update, aborting"` are not in `d1-logs/` (only in unarchived container logs).
     - `deploy-report.md:103-105` (`66-update-700m`): `"limit 734003200"`, `"45 starts in 20 minutes"`, and `"10:10:55"` are not in `d1-logs/` (sender was killed with exit 137 before printing stats).
     - `deploy-report.md:191` (`53-node-live-restore`): `"Streaming offset verification failed"`, `:current-offset 1555, :expected-offset 1556` are not in `d1-logs/` (`53-node-live-restore.log` only shows `== exit 143, 119 s`).
     - `deploy-report.md:163,173,336`: `7 MB` copy size and `134 GB` disk footprint have no logs; line 163 pairs `"87,000 acts"` with `"370 MB as the whole node"`, whereas `48-cold-copy` (`370M`) held 79,548 things and `40+41` depots copy held 95,934 things.
  3. **Direct numeric mismatches with logs:** `hold` duration claimed `"11 to 43 s"` (`deploy-report.md:55`), actual max is **`48 s`** (`55-node-depots-on-16-tasks-hold-again.log`); at-rest direct buffers claimed `"482 to 486 MiB"` (`:125`), omitting `490.0` (`05-memory`) and `493.7 MiB` (`06-memory`); at-rest Rama RSS claimed `3.9 GiB` (`:148`), while `14-memory` and `24-memory` were **4.08–4.09 GiB** (`4.25–4.42 GiB` with page cache).
- **How to see it `[run]`:**
  Command: `python3 src/proposal/waist1-machine-2026-12-15/run-5/reviews/rd1/rd1_audit_logs.py src/proposal/waist1-machine-2026-12-15/run-5/reviews/d1-logs`
  (Also `cd ../wt-deploy && clojure -X:build softland-modules-jar && jar tf target/softland-modules.jar | wc -l && ls -lh target/softland-modules.jar` -> `57`, `200K`.)

#### P2-2 `[read]` + `[run]` Verification blind spots and code hygiene (`node_hand.clj`, `depots_copy.clj`, `bin/store-node`, `ops/`)
- **Where:** `test-store/softland/store/node_hand.clj:143-175`; `src-store/softland/store/depots_copy.clj:20, 42-46, 76-80, 96-105`; `bin/store-node:43, 51, 110, 144-148`; `ops/rama.yaml`, `ops/worker-overrides.yaml`.
- **What goes wrong:**
  1. **`node-hand hold` cannot detect paired depot+table loss (`[read]`):** `hold!` reads the depots back from the same cluster (`node_hand.clj:146-147`) and checks `tables == pure_step(depots)`. It never compares against an external expected count/digest of sent acts, and never tests `ask-a-lane` (read-path query topology). (Our own accounting across `d1-logs/` confirmed no acked acts were lost in D1.)
  2. **`node-hand ahead` exits `0` even when acts are ahead of base (`[read]`):** `node_hand.clj:174` returns `true` unconditionally (`71-ahead-in-the-wrong-order.log` found 878 acts ahead and exited `0`).
  3. **Untested `depots-copy` cases (`[read]`):** Neither strays (non-map / missing `:lane` / wrong gate), waiting acts (`$$streaming-waiting`), nor `put-back` run twice / interrupted halfway were run in D1.
  4. **`depots_copy.clj` hygiene (`[run]` + `[read]`):**
     - `taoensso.nippy` is imported (`depots_copy.clj:20`) without being declared in `deps.edn` (relies on Rama's transitive dependency).
     - `write-file!` (`depots_copy.clj:42-46`) does not `fsync` the file or parent dir before atomic move and omits `StandardCopyOption/REPLACE_EXISTING`.
     - A stray non-numeric file (e.g. `.DS_Store`) in `streaming-depot/` produces `(format "%05d" nil) => " null"` and a phantom empty partition (`[run]` Probe F).
     - `-main` hardcodes `"localhost"` and `"softland.store.module/Store"`, NPEs on unknown verb, and skips `(shutdown-agents)` on throw.
     - Cross-lane causal cut: `copy!` captures the 32 `*streaming-depot` partition ends sequentially (32 RPCs), so lane B can hold an act citing (`:based-on`) a lane A act arriving milliseconds after partition A's end was read (safe for gate judgment, not an instantaneous cross-lane snapshot). Also once lanes can switch depots (`28 Nov 4c`), `put-back!` all-microbatch-then-all-streaming will need revisiting.
  5. **`bin/store-node` & `ops/` hygiene (`[run]` + `[read]`):**
     - Interrupted `install` leaves a wedged directory refused by both `install` and `up` (`[run]` Probe 6).
     - Same-second `launch`/`update` collides on `$ROOT/deploys/$(date +%Y%m%d-%H%M%S)-$action` (`bin/store-node:110`).
     - `one_supervisor` (`== *1*`, `:51`) matches `10`, `11`, `21`; `status` (`:146`) fails under `set -e` if a worker exits between `pgrep` and `awk`; `pids()` (`:43`) treats `$RELEASE` as an unescaped regex.
     - Legacy `ops/rama.yaml` (pointing at `/mnt/data/rama/data`) and `ops/worker-overrides.yaml` (no direct memory) still sit beside `ops/store-worker.yaml` (not used by `bin/store-node`, foot-gun if someone copies `ops/`).

---

## 3. What held

- **Real cluster & standalone ZooKeeper `[read]`:** One-node Rama 1.6.0 with standalone ZooKeeper (`autopurge` on, `clientPortAddress=127.0.0.1`), Conductor, and Supervisor ran cleanly across 8 working nodes and 99 logged steps; cold restore of `node-2/data` into a different `<root>` path (`node-cold`) succeeded (`51-node-cold-restore.log`, 46 s), proving `<root>` is not hardcoded inside Rama's data dir.
- **Act durability & pure-step equivalence `[run]`:** Independent accounting across all 99 logs (`rd1_audit_logs.py` + timeline audit) verifies that every acked act on `node-1` and `node-2` survived updates, worker kills (with +1 and +3 expected duplicate depot entries from `:append-cleanly` retries, deduplicated by gate id lookup), `SecondRun`, cold/frozen restores, and `depots-copy` restores. All 22 `HELD` checks passed.
- **No re-stamping on `depots-copy` restore, and no wall-clock reads in gates `[read]`:** `put-back!` appends thawed depot records directly via `foreign-append!`, preserving `:act-id`, `:door-time`, `:base-point`, `:rules-edition`, `:signed-in`, and `:signature`. Grep across `src-store/softland/store/{gate,module,record}/` confirms no gate reads wall-clock time (`waiting.clj:94` uses `nanoTime` only for its 200 ms loop budget).
- **Lanes-before-base order for a single completed copy `[read]`:** Because the door stamps `:base-point` only from the lane task's `$$copy` (which only reflects committed `*microbatch-depot` records), reading `*streaming-depot` ends before `*microbatch-depot` ends guarantees every valid door-stamped streaming act's base point exists in `*microbatch-depot` — *provided* the copy completes atomically (P0-2).
- **32 -> 16 task restore preserved lane order and verdicts `[read]`:** `54-node-depots-hold.log` (32 tasks) and `55-node-depots-on-16-tasks-hold.log` (16 tasks) produced identical lane verdicts (`{:taken 32425, :live 24045, :limit 12920, :backed 3807}`), zero acts ahead, and `HELD`.
- **Clean branch mergeability & `SecondRun` isolation `[run]`:** `git diff --name-only b19682b1..3c5710ca` and `b19682b1..1546126a` (`path2/module` H4a) touch **0 overlapping files**. `git merge-tree --write-tree` of `3c5710ca` with `1546126a`, `main` (`98c2cd7`), and `path2/callers` (`216d9454`) all exited 0 cleanly. `softland.store.second-run` loads cleanly and does not alter `Store`'s gates (`mirror-depot` is read-only).
- **Forced disk writes `[read]`:** `39-forced-writes.log` confirmed `FileChannel.force` matched `FileWrite` 1:1 on `*streaming-depot` (`2,978`) and replication logs (`4,066`), plus `1,298–1,302` forced writes per microbatch PState.
- **Rejecting live filesystem copies `[read]`:** `53-node-live-restore.log` demonstrated that copying a running node's `data/` fails to start cleanly.
- **`softland-modules-jar` packaging `[run]`:** Packs all 49 `.clj` files under `src-store/` (0 non-`.clj` runtime resources missed); builds cleanly to `target/softland-modules.jar` (57 entries, 200 KB).

---

## 4. Lines to add

### To `D2`'s prompt

- **Harden `bin/store-node` before rehearse/deploy:**
  - In `up`: fail closed if any of ports `2000`, `1973`, `8888` is already open by a process not belonging to `$RELEASE`; verify `pids quorum.QuorumPeerMain`, `pids daemon.conductor`, and `pids daemon.supervisor` are alive after starting them.
  - In `launch`, `update`, `destroy`: require `[[ -n "$(pids daemon.conductor)" ]]` so no command can reach another cluster on `localhost:1973` (including `/mnt/data/rama`).
  - In `deploy`: fail if `action == update` and `before` (`readTargetId`) is empty; add `upgrade` action with the same memory guard; disambiguate `$ROOT/deploys/` dir names with module name + PID; parse and enforce a minimum numeric value in `need_memory` (reject empty/null/`<1024m` and escape regex dots).
  - In `stop`: track `conductor.log` by inode/offset or scan rotated files too, handle missing `conductor.log`, and provide a separate explicit `force-stop` for the Step 11 hung-update escape hatch (killing only `pids` of `$RELEASE`).
  - In `backup`: copy to a staging dir first or run `up` in a trap/fallback so a failed copy never leaves the node stopped.
  - Fix `one_supervisor` exact match (`== "1"`), `pids()` regex escaping, and `status` disappearing-PID handling.
- **Harden `depots_copy.clj` before Act 1:**
  - Write a commit manifest (`manifest.edn` written atomically last, holding cluster/module identity, partition count, and per-partition `[start end]` + file SHA-256) so `copy!` + `rsync` + `put-back!` are atomic, reject nonexistent/empty/prefix-missing/partition-missing/torn folders, and refuse stitching across different clusters or task counts.
  - Check **all** target depots are empty *before* appending to any depot; bound `foreign-depot-read` and file chunks by **bytes** (not 500 / 20,000 fixed record counts) and cap concurrency (e.g. 4 workers) so 1–18 MiB acts do not OOM `-Xmx2g`; test with 1 MiB+ acts, strays, and waiting acts.
  - In `put-back!`: wait for `microbatch-gate` to finish processing restored base acts before appending `*streaming-depot`, and wait until both gates finish judging before exiting `0` (or ship an explicit `wait-caught-up` command). Put `(shutdown-agents)` in `finally`, `fsync` before `ATOMIC_MOVE` + `REPLACE_EXISTING`, reject unknown verbs, and declare `com.taoensso/nippy` explicitly (or serialize via Rama's own API).
  - Decide and build Auth's daily backup + restore story (Auth's 4 depots are outside `depots_copy.clj`).
- **Worker options, Auth, and real sizing in `D2`:**
  - Add `-Xss2m` (per `act.clj:69-81`) to `ops/store-worker.yaml` (and `depots-copy` JVM opts), raise `worker.max.direct.memory.size` to at least `2048m` (or measure on multi-GB tables + large acts with NMT enabled), and create/measure Auth's worker overrides on 32 tasks (7 PStates = 224 partitions).
  - Measure **Store + Auth + Runtime (`serve`) together** under real traffic during both a Store update and an Auth update (recording cgroup peak RSS, not just `peak.sh`), fix the `pgrep` self-match in `peak.sh`/`memory.sh`, and explicitly choose `16 GB + swap` (with capped Runtime `-Xmx` and no `SecondRun` during updates) vs `32 GB`.
  - Test `depots-copy` on a clean container **without** `clojure` or `~/.m2/repository` mounted, using the exact classpath that `deploy-steps.md` gives.
  - Guard `second_run.clj` (or `bin/store-node` / `deploy-steps.md`) against task-count mismatch with `Store`, and consider base-first staging for large restores.
  - Write and test systemd units (with `LimitNOFILE=65536`, `KillMode=process` for Supervisor so workers survive Supervisor restarts, and clean reboot recovery) and the `depots-copy` + `rsync` timer with a shared `flock` so `rsync` never races `copy!`.
  - Archive/remove or clearly label legacy `ops/rama.yaml`, `ops/worker-overrides.yaml`, and `bin/land` so they cannot be used by mistake.

### To `deploy-steps.md`

- **Step 0:** Add `ulimit -n >= 65536` (`LimitNOFILE=65536` in systemd / `/etc/security/limits.conf`), swap space (e.g. 8 GB), `coreutils` (`realpath`) and `util-linux` (`setsid`), and process supervision (`systemd` units for ZK, Conductor, Supervisor — warning not to use `Type=simple` on `bin/store-node up`). Update RAM sizing after `D2` measures Store + Auth + Runtime together.
- **Step 1:** List `rama-1.6.0.zip` among the files copied to the server.
- **Step 4:** Replace the unlogged `status` example and misattributed `1,613 MiB` / `75,000 acts` note with actual logged output, and note that `node-hand hold` is not in `softland-modules.jar`.
- **Step 5:** Specify exact order: run the dry-run backup + restore **into a throwaway root** (or after stopping `<root>` cleanly) *after* writing a throwaway test act, verify it restores non-zero acts, then destroy/wipe the throwaway root before launching the real Act-1 root — never run `<new root> up` while `<root>` is listening on `localhost`.
- **Step 8 & Step 9:** Replace `java -Xmx2g -cp <the store's classpath>` and `java …` with the exact server-side command (including `-Xss2m`, concrete jar classpath, and `flock` around `copy` + `rsync`); note that `rsync` must exclude `*.part` and sync only committed manifests; state that `put-back` is not ready for writers until gate replay catches up; fix Step 9 line 203 to `"must hold every rules edition present in the copy"`; add `"stop the existing node first"` before restoring into `<new root>` on the same machine; note task count must be a power of two and scaling up tasks requires raising `worker.max.direct.memory.size` first.
- **Step 10:** Warn that `SecondRun`'s `--tasks` **must** equal `Store`'s task count (otherwise silent misrouting), and clarify the RAM headroom requirement alongside Auth + Runtime.
- **Step 11:** Between Step 11.1 (`depots-copy copy`) and Step 11.2 (`install`/`up`/`launch`/`put-back`), insert the mandatory step to force-stop the hung node's processes and verify ports `2000`, `1973`, `8888` are closed before bringing up `<new root>` on the same host.

---

## 5. What I ran, what I read, and what I did not check

- **Ran `[run]`** (all scripts kept in `R5/reviews/rd1/`):
  - `R5/reviews/rd1/rd1_probe_store_node.sh ../wt-deploy/bin/store-node` (stubbed `rama` CLI + loopback sockets; reproduced Probes 1A, 1B, 2, 3, 4, 4B, 5, 6).
  - `cd ../wt-deploy && clojure -M:store-module ../Softland/src/proposal/waist1-machine-2026-12-15/run-5/reviews/rd1/rd1_probe_depots_copy.clj` (`with-redefs` on Rama foreign-depot client; verified `depots-copy` & `second-run` load cleanly and reproduced Probes A–G).
  - `python3 R5/reviews/rd1/rd1_audit_logs.py R5/reviews/d1-logs` (audited all 99 logs against `deploy-report.md` and `deploy-steps.md`).
  - `cd ../wt-deploy && clojure -X:build softland-modules-jar` (`57` jar entries, `200K` vs reported `600 KB`).
  - `bash -n` on `bin/store-node` and all `R5/rehearsal/*.sh` (all valid syntax).
  - `git diff --name-only` and `git merge-tree --write-tree` of `3c5710ca` against `path2/module` (`1546126a`), `main` (`98c2cd7`), and `path2/callers` (`216d9454`) (all clean).
  - `ulimit -n -S` (`1024`) and `ulimit -n -H` (`4096`) on Ubuntu 24.04 cloud VM; `jshell` check of `String.format("%05d", (Object) null)` (`" null"`).
- **Read `[read]`:**
  - All 36 files in `git diff b19682b1..3c5710ca` (`bin/store-node`, `ops/store-worker.yaml`, `src-build/build.clj`, `depots_copy.clj`, `second_run.clj`, `node_hand.clj`, `deploy-steps.md`, `deploy-report.md`, `module/README.md`, `test-store/softland/store/README.md`, all 26 files under `R5/rehearsal/`).
  - All 99 log files in `R5/reviews/d1-logs/` (full text of 97 logs; head/tail/grep of `06-update-default.log` and `45b-live-copy-as-slow-as-a-network.log`).
  - Store & Auth context: `module.clj`, `streaming_gate.clj`, `microbatch_gate.clj`, `waiting.clj`, `walk.clj`, `door_reads.clj`, `tables.clj`, `door.clj`, `door/additions.clj`, `door/declaration.clj`, `door/ceilings.clj`, `door/text.clj`, `act.clj`, `gate/seam.clj`, `gate/rules.clj`, `cluster_hand.clj`, `hand.clj`, `second_run_proof.clj`, `src-auth/softland/auth/module.clj`, `src-auth/softland/auth/schema.clj`, `deps.edn`, `ops/rama.yaml`, `ops/worker-overrides.yaml`, `bin/land`, `R5/D1-rehearsal-cluster.md`, `R5/drafts/D-rehearsal.md`, `R5/later.md`, `R4/night/two-nodes.md`, `NOW.md`, and Rama skill references (`operate.md`, `depot-reference.md`, `foreign-client.md`, `depot-migration.md`, `rama-pitfalls`).
- **Did not check:**
  - No live Rama cluster or InProcessCluster run (`not run: cloud`, per `R5/CLOUD.md`).
  - No timing/latency/memory measurements on this VM (`not run: cloud`).
  - Container-internal logs from D1's rehearsal (`node-*/release/logs/{worker,conductor,supervisor,zookeeper}.log`) were not present in `R5/reviews/d1-logs/`, so the 10 unlogged quotes/numbers in P2-1 could not be independently verified.
  - `fix/auth-and-deploy-readiness` (`fcffdef8`) is not on `origin`, so its `bin/land deploy runtime` and `docs/deploy-readiness.md` were not read directly.
  - Never read `src/app/server/env.clj` or any `.env` file.
