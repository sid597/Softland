# The steps of the real deploy: Act 1 (Store + Auth + Runtime)

Written by D1 (17 December 2026), mended by D1m (17 December 2026), and
completed for the full Act-1 stack by D2 (18 December 2026) from cold
rehearsals on bare `ubuntu:24.04` with zero `.m2`, zero `clojure` CLI, and
zero repository checkout on the server. Every command below ran on a throwaway
32-task node; logs and scripts live under
`/mnt/data/projects/research/softland/deploy-rehearsal/d2/` (and earlier
store-only logs under `logs/` and `d1m/`).

`<root>` is the folder of the Rama node on the server (e.g. `/srv/softland/node`).
No command below has a default root. Never give it `/mnt/data/rama`:
`bin/store-node` refuses any folder its own `install` did not make, refuses
`up` when another cluster holds ports 2000, 1973 or 8888, and refuses every
command that speaks to Rama unless `<root>`'s own conductor holds port 1973.

---

## 0. The machine, swap, open-file limit, firewall, and Google OAuth

### 0a. Machine sizing (Sid's pick — see `deploy-report.md` "D2" for full measured table)

- **OS:** Ubuntu 24.04 LTS (`ubuntu:24.04`, rehearsed bare).
- **CPU:** 4 vCPU cores.
- **Disk:** 100 GB SSD/NVMe (Store + Auth touched across all 32 tasks + 2.4 GiB
  of 16 MiB acts measured 21 GB actual; with `SecondRun` + cold backup keep
  at least 100 GB).
- **RAM:**
  - **16 GB RAM + 8 GB swap (minimum viable, tested):** With D2's
    `SoftlandRocksDBOptionsBuilder` and Runtime `-Xmx1g`, idle/normal runs at
    **5.2 GiB anon**, live updates peak at **6.4–9.1 GiB** (normal) or
    **12.7 GiB anon** immediately after a 2.4 GiB 16-MiB-act restore, leaving
    ~3.3 GiB free RAM plus 8 GB swap. Do not run `SecondRun` + Store update +
    `depots-copy` simultaneously on 16 GB.
  - **32 GB RAM + 8 GB swap (recommended):** Holds Store + Auth + Runtime
    (`-Xmx1g` or `-Xmx2g`) + `SecondRun` + live Store update (**9.6–12.7 GiB
    anon**) with ~19 GiB free for OS/RocksDB page cache and zero swap pressure.

### 0b. Swap space (8 GB)

```bash
fallocate -l 8G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab
swapon --show
```

### 0c. Packages on bare Ubuntu 24.04 (rehearsed with nothing else installed)

```bash
apt-get update && apt-get install -y \
    openjdk-21-jre-headless python3 unzip procps rsync coreutils \
    util-linux gawk nginx openssl iproute2 nftables certbot
```

(Use `openjdk-21-jdk-headless` instead of `jre` if you also want `jcmd` /
`jstack` on the server.) No `clojure` CLI and no `~/.m2` cache are needed on
the server.

### 0d. Dedicated service user & open-file limit (`nofile >= 65536`)

Ubuntu 24.04 defaults to soft `1024`, hard `4096`. On 32 tasks, Store + Auth
open **5,516 FDs** at launch, **6,258 FDs** after large acts, **8,138 FDs**
during an Auth update, **12,008 FDs** during a Store update, and **13,674 FDs**
during a Store update beside `SecondRun` (`d2/logs/02-*`, `03-*`, `06-*`). At
Ubuntu's default `4096` limit, the first update crashes RocksDB with
`Too many open files` and wedges the node.

```bash
useradd --system --home /srv/softland --shell /bin/bash softland
mkdir -p /srv/softland/backups/{store,auth} /etc/softland
chown -R softland:softland /srv/softland
chmod 0750 /etc/softland && chown root:softland /etc/softland

cat >/etc/security/limits.d/99-softland.conf <<'EOF'
* soft nofile 65536
* hard nofile 65536
EOF
```

Log out and back in (or start via the systemd units below, which all set
`LimitNOFILE=65536`), and verify `ulimit -Sn` and `ulimit -Hn` both print at
least `65536`. `bin/store-node up` refuses to start if `ulimit -Hn < 65536`.

### 0e. Firewall (IPv4 + IPv6 default-deny inbound) — APPLY BEFORE `store-node up`

**Rama asks nobody who they are.** Measured via `ss -tulpn` inside the bare
Ubuntu 24.04 rehearsal (`d2/logs/03-exp-b-bare-ubuntu-full-stack.log`):

| Port | Bind address | Process | External exposure |
|---|---|---|---|
| `443` (TCP) | `0.0.0.0:443`, `[::]:443` | `nginx` (TLS proxy) | **ALLOW** (public HTTPS + WSS `/line`) |
| `22` (TCP) | `0.0.0.0:22`, `[::]:22` | `sshd` | **ALLOW** (your SSH; restrict by IP if possible) |
| `80` (TCP) | `0.0.0.0:80`, `[::]:80` | `nginx` (HTTP→HTTPS redirect / ACME) | Optional (open temporarily for certbot HTTP-01 if not using DNS-01) |
| `1973` (TCP) | `*:1973` (IPv4 + IPv6) | Rama Conductor | **DROP** (local only) |
| `8888` (TCP) | `*:8888` (IPv4 + IPv6) | Rama Conductor Web UI | **DROP** (read only via SSH tunnel `ssh -L 8888:127.0.0.1:8888`) |
| `3000` (TCP) | `*:3000` (IPv4 + IPv6) | Rama Supervisor | **DROP** (local only) |
| `3001+` (TCP) | `*:3001`, `*:3002`, … | Rama Workers (Store, Auth, …) | **DROP** (local only) |
| `2000` (TCP) | `127.0.0.1:2000` | ZooKeeper | Loopback only (**DROP** externally) |
| `8500` (TCP) | `127.0.0.1:8500` | Softland Runtime (`serve`) | Loopback only (**DROP** externally) |

Apply a default-deny inbound `nftables` ruleset covering **both IPv4 and IPv6**
(`table inet`, rehearsed in `d2/logs/07-exp-e2-firewall-scan.log`) **before**
running `store-node up`:

```bash
cat >/etc/nftables.conf <<'NFT'
#!/usr/sbin/nft -f
flush ruleset

table inet softland_fw {
    chain input {
        type filter hook input priority 0; policy drop;
        iifname "lo" accept
        ct state established,related accept
        ip protocol icmp accept
        ip6 nexthdr ipv6-icmp accept
        # Allow SSH and HTTPS only (add 80 temporarily only during certbot HTTP-01)
        tcp dport { 22, 443 } accept
    }

    chain forward {
        type filter hook forward priority 0; policy drop;
    }

    chain output {
        type filter hook output priority 0; policy accept;
    }
}
NFT
nft -f /etc/nftables.conf
systemctl enable --now nftables
nft list ruleset
```

*(Also mirror the exact same default-deny rule in your cloud provider's
network firewall / security group — allow only TCP `22` and `443` inbound on
IPv4 and IPv6 — so both host and cloud layers enforce it independently.)*

**Mandatory external port-scan check #1 (run from another machine BEFORE `store-node up`):**

```bash
nmap -Pn -sT -p 22,80,443,1973,2000,3000-3010,8500,8888 <SERVER_IPV4>
nmap -6 -Pn -sT -p 22,80,443,1973,2000,3000-3010,8500,8888 <SERVER_IPV6>
```

Confirm nothing is `open` except `22` (SSH) on both IPv4 and IPv6. (You will
re-run this exact scan in Step 7 after `serve` and `nginx` are up.)

### 0f. System clock & Google OAuth client (`ROB` Finding 2)

- Verify NTP clock sync (`timedatectl status` → `System clock synchronized: yes`;
  the door stamps `:door-time` on every act).
- In Google Cloud Console, create the OAuth 2.0 Web Client:
  - **Publishing status:** keep in **"Testing"** mode (NOT "In production") with
    **Sid's Google account as the sole Test User**, so no stranger can obtain a
    valid Google ID token for this client ID (`ROB` Finding 2).
  - **Authorized JavaScript origins:** `https://<your-domain>` (exact `--origin`,
    no trailing slash).
  - **Authorized redirect URIs:** `https://<your-domain>/sign-in/google`.

---

## 1. Build the jars and copy deploy files to the server

On the machine with the repository (after merging `C2m` + `D2`):

```bash
clojure -X:build softland-modules-jar
clojure -X:build runtime-jar
```

- `target/softland-modules.jar` (~250 KB, 2 s): packs `src-store`, `src-auth`,
  and compiled `softland.deploy.SoftlandRocksDBOptionsBuilder` (no libraries;
  Rama's unpacked release supplies Clojure, Rama, RocksDB, and Nippy).
- `target/softland-runtime.jar` (~243 MB, 19 s): self-contained uberjar for
  `setup`, `serve` (`softland.runtime.main`), and the Clojure CLI
  (`softland.command.main`) with Jetty 11 and merged `Log4j2Plugins.dat` — runs
  cold on bare Ubuntu 24.04 with no `.m2`, no `clojure` CLI, and no classpath
  collision with Rama's bundled Jetty 9.4.

Copy these files to `/srv/softland` on the server:

- `target/softland-modules.jar` → `/srv/softland/target/softland-modules.jar`
- `target/softland-runtime.jar` → `/srv/softland/target/softland-runtime.jar`
- `bin/store-node` → `/srv/softland/bin/store-node`
- `ops/store-worker.yaml` → `/srv/softland/ops/store-worker.yaml`
- `ops/auth-worker.yaml` → `/srv/softland/ops/auth-worker.yaml`
- `ops/nginx-softland.conf` → `/srv/softland/ops/nginx-softland.conf`
- `ops/systemd/*` → `/etc/systemd/system/`
- `rama-1.6.0.zip` → `/srv/softland/rama-1.6.0.zip`

---

## 2. Install and start the Rama node

Run as `softland` inside `/srv/softland` (with `<root>` = `/srv/softland/node`,
or a throwaway root for Step 5's dry run first):

```bash
bin/store-node <root> install rama-1.6.0.zip
bin/store-node <root> up
```

```
a node at /srv/node-1, its data in /srv/node-1/data
19:34:40 the node is up: /srv/node-1
```

26 s on bare Ubuntu 24.04 (`d2/logs/03-exp-b-bare-ubuntu-full-stack.log`).
ZooKeeper (bound to `127.0.0.1:2000`), the Conductor, and one Supervisor run
under Rama's free license.

---

## 3. Launch Store (32 tasks) and Auth (32 tasks)

```bash
bin/store-node <root> launch target/softland-modules.jar \
    softland.store.module/Store ops/store-worker.yaml 32 2 1

bin/store-node <root> launch target/softland-modules.jar \
    softland.auth.module/Auth ops/auth-worker.yaml 32 2 1
```

```
19:34:43 launch of softland.store.module/Store --tasks 32 --threads 2 --workers 1
19:35:02 softland.store.module/Store runs as instance 56674a50-…
19:35:04 launch of softland.auth.module/Auth --tasks 32 --threads 2 --workers 1
19:35:31 softland.auth.module/Auth runs as instance faeecea7-…
```

22 s for `Store`, 29 s for `Auth` (`d2/logs/03-exp-b-bare-ubuntu-full-stack.log`).
**32 tasks is fixed for each module's life** (must be a power of two).

- `ops/store-worker.yaml`: `-Xmx2048m -Xss2m`, `worker.max.direct.memory.size:
  "2048m"` (NMT peaked at `1,115 MiB` during 2.4 GiB large-act restore),
  `replication.replog.recency.cache.size: 4`, and
  `pstate.rocksdb.options.builder: "softland.deploy.SoftlandRocksDBOptionsBuilder"`
  (512 MiB shared `WriteBufferManager` + 256 MiB block cache, `allow.stall=false`).
- `ops/auth-worker.yaml`: `-Xmx1024m -Xss2m`, `worker.max.direct.memory.size:
  "1024m"` (NMT peaked at `451 MiB` during live update — right under Rama's
  500 MB default), `replication.replog.recency.cache.size: 16`, and
  `SoftlandRocksDBOptionsBuilder` (128 MiB write buffers + 128 MiB block cache).

---

## 4. Check node status and pre-setup guard

```bash
bin/store-node <root> status
```

```
quorum.QuorumPeerMain    pid 2982   resident    157 MiB
daemon.conductor         pid 3029   resident    816 MiB
daemon.supervisor        pid 3309   resident    806 MiB
daemon.worker (Auth)     pid 11652  resident   1092 MiB
daemon.worker (Store)    pid 3932   resident   1488 MiB
```

Idle after launching Store + Auth: **4,356 MiB** tracked RSS, **4,208 MiB**
cgroup anon, **5,516** open FDs. Confirm `serve` refuses to start before
`setup` (exits `1` with `"This store is not born: it has no base."`).

---

## 5. Dry-run off-machine backup and restore BEFORE Act 1 is kept

Before Act 1 is kept, rehearse the entire off-machine backup + restore path on
a throwaway root `/srv/softland/dry-run-1` (do not run a second root while the
first runs):

1. Run Steps 2–3 on `/srv/softland/dry-run-1`, run Step 6 `setup` into a
   throwaway `--key-out /tmp/dry-owner.edn` (using a throwaway email key), and
   confirm the base is born.
2. Run Step 11 (`copy` Store + `copy-auth` Auth + two-step `rsync` to your
   off-machine backup host), then fetch both folders back to `/srv/softland/fetched/{store,auth}`.
3. **Stop `/srv/softland/dry-run-1` cleanly:**
   ```bash
   bin/store-node /srv/softland/dry-run-1 stop
   ```
4. Run Step 12 (`install`, `up`, `launch` Store + Auth, `put-back` Store,
   `put-back-auth` Auth) into `/srv/softland/dry-run-2` from `/srv/softland/fetched/{store,auth}`.
5. Start `serve` briefly against `/srv/softland/dry-run-2` with the throwaway
   key and verify `/health` returns `{:ready true}` (store is born!).
6. Stop `serve` and stop `/srv/softland/dry-run-2` cleanly (`bin/store-node
   /srv/softland/dry-run-2 stop`), and remove `/tmp/dry-owner.edn` and the
   throwaway offsite copies before installing the real Act-1 root
   `/srv/softland/node`.

---

## 6. Birth the real Act-1 deployment (`setup`, road (b))

### 6a. Generate `SOFTLAND_EMAIL_KEY` and store runtime config (`0600`)

Generate one 32-byte key (43 base64url characters). **Keep a backup copy of
this key apart from Rama backups** (e.g. password manager / offline USB; Rama
cannot recover it, and every `setup` and `serve` invocation on this deployment
must use the exact same key):

```bash
EMAIL_KEY="$(openssl rand -base64 32 | tr '+/' '-_' | tr -d '=')"
install -m 0600 -o root -g softland /dev/null /etc/softland/runtime.conf
cat >/etc/softland/runtime.conf <<EOF
SOFTLAND_EMAIL_KEY=${EMAIL_KEY}
SOFTLAND_GOOGLE_CLIENT_ID=<YOUR_GOOGLE_CLIENT_ID>
SOFTLAND_ORIGIN=https://<YOUR_DOMAIN>
EOF
unset EMAIL_KEY
```

### 6b. Run `setup` interactively at an unredirected terminal (`ROB` Findings 12 & 14)

- **Assert `--key-out` does NOT exist before the first `setup`** (`ROB`
  Finding 12: if a file already exists there, `setup` reuses its keys without
  generating new ones).
- **Run `setup` directly at an interactive terminal with NOTHING redirected
  (`no tee`, no `script`, no systemd/journald)** (`ROB` Finding 14) so the
  spare private key is printed once to your screen, written to paper or an
  offline USB stick, and never written to any log file.

```bash
# 1. Confirm key file does not exist yet
test ! -e /etc/softland/owner-key.edn || { echo "STOP: owner-key.edn already exists!"; exit 1; }

# 2. Run setup interactively (reads SOFTLAND_EMAIL_KEY from /etc/softland/runtime.conf)
( set -a; source /etc/softland/runtime.conf; set +a
  java -Xmx1g -Xss2m -cp /srv/softland/target/softland-runtime.jar \
    clojure.main -m softland.runtime.main setup \
    --conductor localhost --conductor-port 1973 \
    --first-person-email <YOUR_GOOGLE_EMAIL> \
    --key-out /etc/softland/owner-key.edn )
```

Expected output (rehearsed in `d2/logs/03-exp-b-bare-ubuntu-full-stack.log`):

```
Addresses are hashed under the key whose mark is <8-hex-chars>.
Her active key is in /etc/softland/owner-key.edn. Her spare key, printed this once and kept nowhere: put it away apart, on paper or a USB stick, before anything else.
  spare private key (PKCS#8, hex): <hex — copy offline now, then clear terminal>
Setup: the first person is <person-uuid>. Her first acts: accepted, accepted, accepted, accepted, accepted. She signs in before <7-day-ISO-time>; later, her sign-in is turned away as not invited, and this command, run again, invites her anew. The base: born.
```

Verify key-file permissions (`0600`) and protect `/etc/softland/owner-key.edn`
offline as well:

```bash
stat -c '%a %U:%G %n' /etc/softland/owner-key.edn   # must show 600
```

If `setup` is interrupted mid-way (or the 7-day invitation expires before first
sign-in), re-run the **exact same command with the same `--key-out`** — it
replays the same five deterministic acts cleanly.

---

## 7. Reverse proxy (TLS + Nginx), `serve`, systemd supervision, and outer-boundary checks

### 7a. TLS certificate and Nginx reverse proxy (`ROB` Findings 6, 7, 15)

Obtain a Let's Encrypt certificate for `<YOUR_DOMAIN>` (open TCP 80 briefly or
use DNS-01):

```bash
certbot certonly --standalone -d <YOUR_DOMAIN>
```

Install `ops/nginx-softland.conf` (rehearsed verbatim in
`d2/logs/03-exp-b-bare-ubuntu-full-stack.log`):

```bash
sed "s/SOFTLAND_DOMAIN/<YOUR_DOMAIN>/g" /srv/softland/ops/nginx-softland.conf \
  >/etc/nginx/sites-available/softland.conf
ln -sf /etc/nginx/sites-available/softland.conf /etc/nginx/sites-enabled/softland.conf
rm -f /etc/nginx/sites-enabled/default   # or move to sites-available/default.disabled
nginx -t && systemctl reload nginx
```

What `ops/nginx-softland.conf` enforces:
- TLS 1.2/1.3 on IPv4 (`0.0.0.0:443`) and IPv6 (`[::]:443`), HSTS
  (`max-age=63072000; includeSubDomains`), and `X-Content-Type-Options: nosniff`.
- `proxy_set_header X-Forwarded-For $remote_addr;` — **overwrites** any
  client-forged `X-Forwarded-For` header cleanly (paired with `serve
  --trusted-proxy 127.0.0.1`).
- Per-IP connection cap (`limit_conn softland_conn 24;`), per-IP request cap
  (`limit_req zone=softland_req`), and short slow-socket timeouts
  (`client_header_timeout 10s; client_body_timeout 15s;`, rehearsed closing an
  incomplete HTTP header in 10.0 s).
- Unbuffered HTTP/1.1 WebSocket upgrade on `location = /line` (`proxy_read_timeout 90s;`).

### 7b. Enable systemd units (Rama node + Runtime + hourly/daily off-machine backup)

Before enabling the Rama systemd units, stop the foreground-started node cleanly
(`bin/store-node /srv/softland/node stop`), then install and start the units
under `ops/systemd/` (do **not** use `Type=simple` on `bin/store-node up`):

- `softland-zookeeper.service` (`LimitNOFILE=65536`, `-Xmx512m -XX:+ExitOnOutOfMemoryError`)
- `softland-conductor.service` (`LimitNOFILE=65536`)
- `softland-supervisor.service` (`LimitNOFILE=65536`, `KillMode=process` so
  restarting Supervisor never kills running workers)
- `softland-runtime.service` (`LimitNOFILE=65536`,
  `-Xmx1g -Xss2m -XX:+ExitOnOutOfMemoryError`, `Restart=always`, `RestartSec=3`,
  `--host 127.0.0.1 --port 8500 --trusted-proxy 127.0.0.1 --origin ${SOFTLAND_ORIGIN}`)
- `softland-backup.service` + `softland-backup.timer` (reads
  `SOFTLAND_BACKUP_REMOTE` from `/etc/softland/backup.conf`, `0600`)

```bash
cp /srv/softland/ops/systemd/softland-*.{service,timer} /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now softland-zookeeper softland-conductor softland-supervisor softland-runtime
systemctl enable --now softland-backup.timer
```

Check health through TLS:

```bash
curl -fsSI https://<YOUR_DOMAIN>/health
curl -fsS  https://<YOUR_DOMAIN>/health   # expects {:ready true}
```

Confirm `Strict-Transport-Security` and `X-Content-Type-Options: nosniff` appear
in the headers, and note the runtime's open-file hard limit in
`/proc/$(pgrep -f softland.runtime.main)/limits` (`Max open files: 65536`).

### 7c. Mandatory outer-boundary checks AFTER `serve` (`ROB` Findings 3 & 6)

1. **External port-scan check #2 (from another machine, IPv4 + IPv6):**
   ```bash
   nmap -Pn -sT -p 22,80,443,1973,2000,3000-3010,8500,8888 <SERVER_IPV4>
   nmap -6 -Pn -sT -p 22,80,443,1973,2000,3000-3010,8500,8888 <SERVER_IPV6>
   ```
   Confirm **only** `22` and `443` (and `80` if left open for HTTP→HTTPS
   redirect) are `open`; `1973`, `2000`, `3000–3010`, `8500`, and `8888` MUST
   all be `filtered`/`closed` on **both** IPv4 and IPv6.
2. **Two-IP rate-limit check (`ROB` Finding 6):**
   From outside IP A, send 31 `POST https://<YOUR_DOMAIN>/sign-in/program`
   requests (valid EDN body) until the 31st returns `429 {:why :sign-in-paced
   ...}`, and verify a 32nd from IP A with a forged `X-Forwarded-For: 203.0.113.99`
   still returns `429`. Immediately send one from outside IP B (e.g. phone on
   cellular) and confirm IP B receives `200` (not blocked by IP A).
   *(Note: once `C2m` merges, its global unauthenticated ask window cap also
   bounds total asks across all IPs — run this check within that global cap.)*

---

## 8. First sign-in and first kept act (Act 1)

1. Open `https://<YOUR_DOMAIN>/` in your browser and sign in with your Google
   account (the sole Test User on the OAuth client).
2. Confirm the cookie attributes in browser DevTools: `Path=/; HttpOnly;
   SameSite=Lax; Secure`.
3. Your own lane's making act is sent automatically; confirm your name on
   `/sign-in/name`.
4. To connect the Clojure CLI from any machine with Java 21 + `softland-runtime.jar`
   (no `.m2`, no `clojure` CLI):
   ```bash
   java -XX:TieredStopAtLevel=1 -cp softland-runtime.jar \
     clojure.main -m softland.command.main sign-in https://<YOUR_DOMAIN>
   ```
   Open the printed `/yes?code=...` link in your browser and approve it, then
   verify:
   ```bash
   java -XX:TieredStopAtLevel=1 -cp softland-runtime.jar clojure.main -m softland.command.main who
   java -XX:TieredStopAtLevel=1 -cp softland-runtime.jar clojure.main -m softland.command.main held
   java -XX:TieredStopAtLevel=1 -cp softland-runtime.jar clojure.main -m softland.command.main write :hello :first :kept
   java -XX:TieredStopAtLevel=1 -cp softland-runtime.jar clojure.main -m softland.command.main read :hello :first
   ```

---

## 9. Live updates (Store and Auth)

**Take a backup first (Step 11):** both `copy`/`copy-auth` (seconds) and, before
major code or Rama upgrades, a whole-node cold `backup`.

```bash
# Update Store (34-47 s rehearsed; ~8.5 s write pause; 0 lost acked acts)
bin/store-node <root> update target/softland-modules.jar \
    softland.store.module/Store ops/store-worker.yaml

# Update Auth (33-36 s rehearsed; 0 lost acked acts)
bin/store-node <root> update target/softland-modules.jar \
    softland.auth.module/Auth ops/auth-worker.yaml
```

**Always pass the overrides YAML file on every update: Rama does not inherit
overrides across updates.** Before deploying a module with additional PStates,
raise `worker.max.direct.memory.size` in its overrides file first. Do not run
Store and Auth updates simultaneously.

---

## 10. Restarts and supervision

- **Worker crash:** Rama's Supervisor restarts any exited Store or Auth worker
  automatically (~11–16 s write pause, zero lost acked acts; proven in
  `cluster-proof`, `worker-kill-proof`, and the bare-Ubuntu walk).
- **Runtime crash / OOM:** `-XX:+ExitOnOutOfMemoryError` terminates the JVM
  immediately instead of wedging, and `softland-runtime.service` (`Restart=always`,
  `RestartSec=3`) restarts it automatically (`ROB` Finding 1).
- **Clean node stop / start:**
  Wait at least 15 s after any recent worker crash/restart before running a
  clean stop (running `shutdownCluster` immediately after a `SIGKILL` can leave
  Conductor in `cluster-wait-for-unseen`; observed in `d2/logs/05-exp-d-*`).
  ```bash
  systemctl stop softland-runtime
  bin/store-node <root> stop     # 6-8 s clean stop; kills nothing on timeout
  # ... or via systemd:
  systemctl start softland-zookeeper softland-conductor softland-supervisor softland-runtime
  ```
- **Emergency stop (hung update only, Step 14):**
  ```bash
  bin/store-node <root> force-stop
  ```

---

## 11. Backups (Store AND Auth, off-machine)

Two complementary backup layers (both free; Rama's built-in backup requires its
paid license). **Keep `SOFTLAND_EMAIL_KEY` and `/etc/softland/owner-key.edn`
apart from all Rama backups.**

### 11a. Hourly / daily live off-machine depots copy (Store + Auth, zero downtime)

Automated by `softland-backup.timer` (`ops/systemd/softland-backup.service`),
holding one `flock` across both copies and two-step `rsync` (chunk files first,
`manifest.edn` last, never `--delete`):

```bash
flock /srv/softland/backups/backup.lock bash -euo pipefail -c '
  /srv/softland/bin/store-node <root> copy /srv/softland/target/softland-modules.jar /srv/softland/backups/store
  /srv/softland/bin/store-node <root> copy-auth /srv/softland/target/softland-modules.jar /srv/softland/backups/auth
  rsync -a --exclude="*.part" --exclude="manifest.edn" --exclude="manifest.edn.tmp" \
      /srv/softland/backups/store/ "${SOFTLAND_BACKUP_REMOTE}/store/"
  rsync -a /srv/softland/backups/store/manifest.edn "${SOFTLAND_BACKUP_REMOTE}/store/manifest.edn"
  rsync -a --exclude="*.part" --exclude="manifest.edn" --exclude="manifest.edn.tmp" \
      /srv/softland/backups/auth/ "${SOFTLAND_BACKUP_REMOTE}/auth/"
  rsync -a /srv/softland/backups/auth/manifest.edn "${SOFTLAND_BACKUP_REMOTE}/auth/manifest.edn"
'
```

- Rehearsed on bare Ubuntu 24.04 (`d2/logs/03-exp-b-bare-ubuntu-full-stack.log`):
  Store `copy` took **386 ms**, Auth `copy-auth` took **541 ms**, total with
  JVM startup + two-step `rsync` **13 s**.
- Both copies use framed `SLDC0001` byte-bounded chunks, per-file SHA-256
  digests, store/module identity anchors, and atomic `manifest.edn` committed
  last. Store reads `*streaming-depot` before `*microbatch-depot`; Auth reads
  in reverse causal order (`*root-events`, `*asks`, `*enters`, `*invites`).

### 11b. Pre-update / pre-upgrade whole-node cold backup (38–45 s write pause)

```bash
systemctl stop softland-runtime
bin/store-node <root> backup <new-folder>
systemctl start softland-runtime
```

**Never copy `<root>/data` while the node is running.** A running filesystem
copy fails to start (`53-node-live-restore`).

---

## 12. Restore (Store AND Auth)

**On the same machine, stop `softland-runtime` and any running node first**
(`bin/store-node <old-root> stop`, or `force-stop` if hung in an update) before
starting `<new-root>`.

### 12a. Cold restore from daily off-machine depots copies (Store + Auth)

```bash
bin/store-node <new-root> install rama-1.6.0.zip
bin/store-node <new-root> up
bin/store-node <new-root> launch target/softland-modules.jar \
    softland.store.module/Store ops/store-worker.yaml 32 2 1
bin/store-node <new-root> launch target/softland-modules.jar \
    softland.auth.module/Auth ops/auth-worker.yaml 32 2 1

bin/store-node <new-root> put-back target/softland-modules.jar <fetched-store-dir>
bin/store-node <new-root> put-back-auth target/softland-modules.jar <fetched-auth-dir>
```

Rehearsed end-to-end on bare Ubuntu 24.04 (`d2/logs/03-exp-b-bare-ubuntu-full-stack.log`):
**89 s** from empty root to both modules restored (`put-back` 4.3 s,
`put-back-auth` 1.1 s), with all 385 acts, existing CLI credentials, and fresh
browser re-sign-in working immediately.

- **Let no writer (`softland-runtime`) start until BOTH `put-back` and
  `put-back-auth` exit `0`.**
- `put-back` verifies the entire Store manifest, every chunk SHA-256, and both
  target depots empty before appending; waits for `microbatch-gate` + `$$copy`
  convergence across all tasks before appending `*streaming-depot`; and waits
  until every lane's last act is judged (including `[:refused-unheld]` ceiling
  refusals) with `$$streaming-waiting` empty.
- `put-back-auth` verifies the entire Auth manifest, every chunk SHA-256, and
  all 4 target depots empty before appending; then replays every record via a
  streaming k-way merge in monotone per-partition `:at` and causal event-rank
  order with `:ack` on every append, rebuilding identical Auth PStates (even on
  a different power-of-two task count).
- Ensure `/etc/softland/runtime.conf` holds the **same `SOFTLAND_EMAIL_KEY`**
  before starting `softland-runtime`.

### 12b. Cold restore from a whole-node `backup` (46 s)

```bash
bin/store-node <new-root> install rama-1.6.0.zip
cp -a <copy>/data/. <new-root>/data/
bin/store-node <new-root> up
```

No `launch` needed (the copy holds both modules). Same Rama version (1.6.0).

---

## 13. A second run of the gates over the kept depots (`SecondRun`)

```bash
bin/store-node <root> launch target/softland-modules.jar \
    softland.store.second-run/SecondRun ops/store-worker.yaml 32 2 1
bin/store-node <root> destroy softland.store.second-run/SecondRun
```

- **Launch `SecondRun` with Store's exact task count (`32`).** Rama accepts a
  different task count without error and silently routes mirrored depot
  partitions to the wrong tasks.
- Measured in D2 (`d2/logs/06-exp-e1-sizing-32g.log`): `SecondRun` adds
  ~1.5 GiB RSS and ~3,140 open FDs; a live Store update beside Auth +
  `SecondRun` + Runtime (`-Xmx2g`) peaked at **9,578 MiB anon** (**10,707 MiB**
  cgroup peak, **13,674 open FDs**). On a 16 GB VM, destroy `SecondRun` before
  updating `Store` or `Auth`.

---

## 14. When a worker does not come back

Check `<root>/release/logs/worker-*.log` for `"Cannot reserve … bytes of direct
buffer memory"` (or `OutOfMemoryError`).

- **Outside an update:** raise the limit in `ops/store-worker.yaml` or
  `ops/auth-worker.yaml` and apply without redeploying:
  ```bash
  <root>/release/rama changeConfigOverrides softland.store.module/Store ops/store-worker.yaml
  # or:
  <root>/release/rama changeConfigOverrides softland.auth.module/Auth ops/auth-worker.yaml
  ```
- **Stuck inside an update (`UPDATE_FLUSH_FALLING`):** Rama refuses
  `changeConfigOverrides` and clean `stop` hangs, but depots remain readable.
  In order:
  1. Copy **both** Store and Auth depots into new folders:
     ```bash
     bin/store-node <root> copy target/softland-modules.jar <new-store-folder>
     bin/store-node <root> copy-auth target/softland-modules.jar <new-auth-folder>
     ```
  2. Stop `softland-runtime` and force-stop the hung node (freeing ports 2000,
     1973, 8888):
     ```bash
     systemctl stop softland-runtime
     bin/store-node <root> force-stop
     ```
  3. Raise the direct-memory setting in `ops/store-worker.yaml` /
     `ops/auth-worker.yaml`, then restore both Store and Auth into `<new-root>`
     using Step 12a before starting `softland-runtime`.

---

## What was not rehearsed on rented cloud hardware

- Rented cloud VM reboot / power-loss recovery and live Let's Encrypt ACME
  issuance against public DNS (systemd units, firewall rules, Nginx TLS, and
  cold restore were all rehearsed locally inside isolated Ubuntu 24.04
  containers; verify once on the rented VM before Act 1 via Step 5 and Step 7c).
- Live Google OAuth round-trip against `accounts.google.com` (rehearsed with
  `--stand-in-google --thrown-away`, which runs the identical RS256 JWT path;
  real Google OAuth with Sid as sole Test User is verified at Step 8).
- Tables holding a year of production history (largest measured here: 95,934
  small acts in D1 and 2.4 GiB of 160 × 16 MiB ceiling acts in D1m/D2).
