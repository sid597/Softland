Written on 18 December 2026, after `H4m done` (`03a31dad` on `path2/module`), `C2 done:` (`1636ff6f` on `path2/callers`), `D1m done:` (`0ad2aef9` on `path2/deploy`), and `ROB` (`/mnt/data/projects/research/softland/reviews/rob/ROB-report.md`). It is the second and final half of the deploy rehearsal (`R5/drafts/D-rehearsal.md`, `R5/ACT-1-CUT.md`): the full stack (Store + Auth + Runtime) on a real throwaway one-node 32-task cluster, ending in a cold-runnable `R5/deploy-steps.md` and real memory numbers for Sid's VM size decision.

Started by `launch D2` on Sid's machine, in the worktree `/mnt/data/projects/Softland-path2-deploy` on `path2/deploy`, once Sid has merged `path2/module` and `path2/callers` into `path2/deploy`. Rehearsal clusters and outputs live under `/mnt/data/projects/research/softland/deploy-rehearsal/d2/` and nowhere else. It runs in parallel beside `C2m` (on `path2/callers`).

# Run 5 · D2: full-stack real-node rehearsal (Store + Auth + Runtime)

## The goal

`D1` and `D1m` rehearsed `Store` alone (at `b19682b1`) on a real 32-task node. Now `Store` (`H4m`), `Auth`, and `Runtime` (`C2b`) are merged onto `path2/deploy`. Run the **entire** Act-1 stack cold on a bare Ubuntu 24.04 container/node with zero `.m2` and zero `clojure` CLI, measure real memory/RocksDB/FD peaks under updates and large acts so Sid can pick the VM size with hard numbers, close every remaining owed check (`H4m`'s real-node ceiling acts, `C2b`'s `cluster_proof`/`worker_kill_proof`, `RD1` #7/#8/#10, and `ROB`'s deploy-perimeter items), and leave `R5/deploy-steps.md` completely ready for Act 1. Nothing is launched for real data, and nothing is kept.

Paths are from `/mnt/data/projects/Softland-path2-deploy`; `R5` is `src/proposal/waist1-machine-2026-12-15/run-5`.

Work in this one session. Start no subagent. Load the `rama` and `rama-pitfalls` skills before reading or editing any Rama code.

## What exists

- **Merged `path2/deploy`:** holds `H4m` (`src-store`), `C2b` (`src-auth`, `src-wire`, `src-runtime`, `src-command`, `test-runtime`), and `D1m` (`bin/store-node`, `ops/store-worker.yaml`, `src-store/softland/store/depots_copy.clj`, `src-build/build.clj`, `R5/deploy-steps.md`, `R5/deploy-report.md`, `R5/rehearsal/`).
- **`D1m`'s handoff (`R5/deploy-report.md`, "What D2 must run again"):**
  - Restoring 160 × 16 MiB acts grew Store worker native RSS (RocksDB write buffers across 480 DBs) to **9.0 GiB**, OOM-killing a 12 GiB container with no swap (passed in 20 GiB). Measure RocksDB tuning + swap + Store/Auth/Runtime together.
  - `replication.replog.recency.cache.size: 4` is set in `ops/store-worker.yaml`.
  - `src-build/build.clj`'s `softland-modules-jar` currently packs only `src-store` (not `src-auth` and not a standalone runtime jar for a bare server with no `.m2`/`clojure`).
- **`C2b`'s handoff (`R5/callers-report.md`, "What D2 needs to know to run `setup` and `serve` on a real node"):**
  - `SOFTLAND_EMAIL_KEY` (43-char base64url, same key for `setup` and `serve`, kept apart from backups), `setup --conductor ... --first-person-email ... --key-out <path>`, `serve --conductor ... --stand-in-google --thrown-away` (rehearsal) or real Google client ID (prod).
  - `softland.runtime.cluster-proof` and `softland.runtime.worker-kill-proof` are moved to the new forms and ready to run against a real node's `--conductor`.
- **`ROB`'s deploy-perimeter items (`/mnt/data/projects/research/softland/reviews/rob/ROB-report.md`):**
  - Findings 1 (launch flags `-XX:+ExitOnOutOfMemoryError` + restart supervision), 2 (Google OAuth client in "Testing" mode with Sid as sole test user), 3 (explicit IPv4 + IPv6 default-deny firewall commands BEFORE `store-node up` + outside port scan before & after `serve`), 6 (reverse proxy config + `--trusted-proxy` + exact `https` `--origin` + two-IP rate-limit check), 7 (proxy per-IP connection/rate/header-body timeouts + documented `nofile`), 12 & 14 (`--key-out` absent before first `setup`, run at an unredirected terminal so spare private key is seen printed and never logged).
- **Rama 1.6.0:** `/mnt/data/rama/rama-1.6.0.zip` (copy only; never touch anything else under `/mnt/data/rama`).

## The work

Keep all rehearsal logs, scripts, and measurements under `/mnt/data/projects/research/softland/deploy-rehearsal/d2/`. Run every heavy / cluster step behind `flock /mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock …`.

1. **Deployable jars for a bare VM (`src-build/build.clj`):**
   - Pack `Auth`'s source (`src-auth` and any shared source it requires, excluding `env.clj`) alongside `src-store` in `softland-modules-jar` (or a dedicated `auth-module-jar` — whichever keeps Rama deploys cleanest), and add a self-contained **runtime jar** target (e.g. `runtime-jar` uberjar containing `src-runtime`, `src-command`, `src-wire`, `src-auth`, `src-store` + Ring/Jetty/Missionary/JSON deps, excluding `com.rpl/rama` which `<root>/release/rama.jar:<root>/release/lib/*` supplies — or full uberjar if cleaner) so `setup`, `serve`, and the Clojure CLI run cold on bare Ubuntu 24.04 with **no `.m2` and no `clojure` CLI**.
   - Test both jars cold on bare `ubuntu:24.04`.
2. **Auth module config, direct-memory overrides, and backup/restore (`ops/auth-worker.yaml`, `bin/store-node`, `depots_copy.clj` or Auth backup step; `RD1 #8`):**
   - Auth has 7 PStates × 32 tasks = 224 RocksDB instances (~450 MiB on update, right under Rama's 500 MB default). Measure Auth's launch and update on 32 tasks beside Store, create `ops/auth-worker.yaml` (safe `worker.max.direct.memory.size`, `-Xmx`, `-Xss2m`, `replication.replog.recency.cache.size`), and add clean Auth launch/update/backup/restore support in `bin/store-node` + `deploy-steps.md` (Auth's depots must also be covered by daily off-machine backup — either via `depots_copy.clj` or cold/depot copy — and restore-tested!).
3. **Full-stack Store + Auth + Runtime cold rehearsal on bare Ubuntu 24.04:**
   - On a fresh bare `ubuntu:24.04` container (`nofile=65536`, no `.m2`, no `clojure`), walk the full road:
     - `store-node install` → `up` → launch `Store` (32 tasks, `H4m`) + `Auth` (32 tasks) → verify `serve` exits non-zero before `setup`.
     - Run `setup` with `SOFTLAND_EMAIL_KEY`, `--conductor`, `--first-person-email`, `--key-out <new-path>` (assert absent before run, `0600` after, spare key printed once to stdout) → all 5 road-(b) first acts taken.
     - Start `serve` with `-XX:+ExitOnOutOfMemoryError`, `SOFTLAND_EMAIL_KEY`, `--stand-in-google --thrown-away`, `--trusted-proxy 127.0.0.1` behind a real local reverse proxy (e.g. Caddy or Nginx) terminating TLS / setting `X-Forwarded-For` / enforcing per-IP connection & request timeouts.
     - Full user walk through the proxy + `serve`: sign in as Sid → her making act → confirm name → `POST /sign-in/program` → `POST /yes` → CLI `who`, `held`, `write`, `read`, `give`, `run end`.
     - Live `Store` update + live `Auth` update + worker kill under active writes → verify zero lost acked acts.
     - Take off-machine daily backup (`flock` + `copy` + two-step `rsync`, Store + Auth) → stop old node → cold restore into a brand-new root → verify `HELD` and read back Sid's acts + sign in again cleanly.
4. **Real cgroup RAM, RocksDB native RSS, direct memory, FD, and swap sizing (`RD1 #7`, `RD1 #10`, `D1m` finding):**
   - Fix `peak.sh` and `memory.sh` self-matching (`RD1 #10`) before measuring.
   - Measure **cgroup peak RSS, per-process RSS, direct buffers (NMT if available), and open FDs** with Store + Auth + Runtime running together across: idle, normal writes, Store update, Auth update, and large-act `put-back`.
   - Test whether tuning RocksDB (`pstate.rocksdb.options.builder` or shared write-buffer / block-cache cap) and capping Runtime heap (`-Xmx1g` or `-Xmx2g` instead of `-Xmx4g`) plus swap (e.g. 8 GB) fits safely in **16 GB RAM**, vs what **32 GB RAM** gives. Give Sid one crisp recommendation table so he can pick the VM size immediately.
5. **`H4m`'s last owed check (`ACT-1-CUT.md`):**
   - Send **one act at each of the door's ceilings** (`src-store/softland/store/door/ceilings.clj` at `03a31dad`, including the 1,024-byte UTF-8 keyword ceiling, 256-deep nested collection, max string, max parts, max act bytes) through the real 32-task node, verify each is taken (and one just over each ceiling is refused at the door), and verify they survive `depots-copy` backup and `put-back` restore.
6. **`C2b`'s last owed check (`C2b` report):**
   - Run `softland.runtime.cluster-proof` and `softland.runtime.worker-kill-proof` against the real rehearsal node (`--conductor`) and keep their green outputs.
7. **Outer-boundary deploy perimeter (`ROB` Findings 1, 2, 3, 6, 7, 12, 14):**
   - Add exact **IPv4 + IPv6 default-deny inbound firewall commands** (e.g. `ufw` or `nftables`) to `R5/deploy-steps.md` BEFORE `store-node up`, plus the exact external port-scan check (`nmap` or `nc`/`ss` verifying only 443 and SSH are externally reachable, before and after `serve`). Verify listening sockets (`ss -tulpn`) inside the rehearsal container so every port Rama, ZK, Auth, and Runtime open is documented!
   - Add the exact **reverse proxy configuration** (TLS, `X-Forwarded-For` overwrite, per-IP rate & connection limits, header/body timeouts, WebSocket `/line` proxy) + matching `serve --trusted-proxy` + exact `https` `--origin`, and test two distinct client IPs through the proxy confirming one IP hitting `429` does not block the other (`ROB` Finding 6).
   - Add runtime launch flags (`-XX:+ExitOnOutOfMemoryError`, measured `-Xmx`, `LimitNOFILE=65536`), systemd unit templates (for Store node, Runtime, and daily backup timer), and the operator checklist items: Google OAuth client in **"Testing"** mode with Sid as sole test user, `--key-out` absent before first `setup`, and running `setup` at an unredirected terminal.

## Not here

- Editing `src-runtime/`, `src-command/`, `src-wire/`, `src-auth/`, or `src-store/` judge/read-path code (`C2m` owns `path2/callers` fixes in parallel; do not edit callers code here — only deploy scripts, `ops/`, `src-build/build.clj`, `depots_copy.clj` if Auth backup needs it, `R5/rehearsal/`, `R5/deploy-steps.md`, and `R5/deploy-report.md`).
- If you encounter a genuine callers/runtime bug that `C2m` is already mending (`RC2a` 1–4, 6; `ROB` 1, 2, 4, 5, 7), note it and work around only if needed for the rehearsal (remember `C2m` lands on `path2/callers` beside you, and merges in before Act 1). Any **new** bug outside `C2m` that meets Tests 1–5 is reported prominently.

## What done is

- Commits on `path2/deploy`, in its worktree, by concern. Last commit message begins `D2 done:`. Nothing merged, nothing pushed.
- Every item 1–7 executed on a real throwaway node, with commands and logs kept under `/mnt/data/projects/research/softland/deploy-rehearsal/d2/`.
- `R5/deploy-steps.md` completely updated as the exact, copy-pasteable Act-1 runbook from bare Ubuntu 24.04 to first kept act (Store + Auth + Runtime + reverse proxy + firewall + daily off-machine backup + restore).
- A section "D2" in `R5/deploy-report.md`: measured RAM/RocksDB/FD/disk table + clear 16 GB+swap vs 32 GB sizing call for Sid; every check 1–7 passed; every change beyond this page; what still waits for the final merge of `C2m` (a quick smoke re-run of `ROB`'s scripts on the final merged jar if desired).
- Every container and process you started is stopped, by its id. The folders stay.
- Your last reply in at most ten lines: items 1–7 done or not, the measured VM size recommendation for Sid, and anything found that meets Tests 1–5. Per `R5/ACT-1-CUT.md`, no further review after `D2` + `C2m`.

## What not to touch

- Everything under "What not to touch" in `R5/D1-rehearsal-cluster.md` and `R5/D1m-deploy-mend-act-1.md`: never touch `/mnt/data/rama` except copying `rama-1.6.0.zip`; stop only what you started; take no port held by anything else; `cluster.lock` on heavy steps; no `rm`, `rmdir`, `unlink`, `git checkout`, `restore`, `reset`, `clean`; nothing kept under `/tmp`; zsh.
- `path2/module`, `path2/callers`, `main`, and their worktrees: read only, change none. Commit only on `path2/deploy`, your own paths by name. No push, no merge, no attribution line.
- `proofs/LAWS.md`, `proofs/PASS-3.md`, any "Decisions of …" section. Never read `src/app/server/env.clj` or any `.env` file.
