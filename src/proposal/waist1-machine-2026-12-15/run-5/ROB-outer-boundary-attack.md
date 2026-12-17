Written on 17 December 2026, after `H4m done, cluster proofs owed:` (`03a31dad` on `path2/module`), `C2a done, cluster proofs owed:` (`ca21bf99` on `path2/callers`), and `D1 done:` (`3c5710ca` on `path2/deploy`). It is the second and final review named by the cut for act 1 (`R5/ACT-1-CUT.md`, "Where the reviews end"): the attack on the outer boundary.

Run on a model other than `gemini` (since `D1m` and `C2b` are built in pi on Gemini) — ideally `codex`, or `opus`/`claude` (`ACT-1-CUT.md`, last paragraph) — in one session, with no subagent. Started by `launch ROB` (defaults to `codex`; `LAUNCH_AGENT=claude` uses Claude Code) or directly in `/mnt/data/projects/Softland`. Work only in a scratch copy under `/mnt/data/projects/research/softland/reviews/rob/`. Change nothing in `/mnt/data/projects/Softland` or in any worktree. It runs in parallel beside `D1m`, `C2b`, and `RC2a`.

# ROB · Attack the Outer Boundary (`ca21bf99` + `03a31dad` + `3c5710ca`)

## The goal

At act 1, only one person (Sid) is invited in Auth, no part is given to everyone, and Rama's own ports are behind a firewall (`R5/ACT-1-CUT.md`). The internet-facing runtime (`jetty.clj`, `http.clj`, `google.clj`, `sign_in.clj`, `line.clj`, `seam.clj`, `standing.clj`, `main.clj`), the wire (`frame.clj`, `credential.clj`, `words.clj`), Auth's unauthenticated-reachable writes (`src-auth/`), and the deploy perimeter (`bin/store-node`, `deploy-steps.md`) are the **outer boundary**.

Try to break it from the outside, as an unauthenticated attacker on the internet (and, secondarily, as a rogue local process or misconfigured reverse proxy). A review's job is to break the system, not to confirm it (`.claude/skills/staff-product-architect.md`).

Two kinds of break matter most here:
1. **Unauthenticated reachability (Cut Test 4):** anything an attacker on the internet can do without signing in — bypass sign-in, forge/steal a session or cookie, CSRF or cross-site WebSocket hijack Sid's browser, exhaust memory/CPU/threads/file-descriptors/Auth storage, trigger unbounded outbound requests (SSRF / JWKS flood), spoof IP rate limits, or reach Rama/ZK/UI directly.
2. **Loss, lock, or secret exposure (Cut Test 2):** crashing or wedging the runtime or Auth from outside, locking Sid out, leaking `SOFTLAND_EMAIL_KEY`, session cookies, or private keys (`--key-out` / spare key).

Mark every finding with the test of `R5/ACT-1-CUT.md` that it meets (1 to 5), or `"later"` with one line of why. Read `ACT-1-CUT.md`'s five tests and "What does not count" carefully before sorting.

Paths are from `/mnt/data/projects/Softland`; `R5` is `src/proposal/waist1-machine-2026-12-15/run-5`.

## What exists (pinned commits — read from scratch archives only)

- **Callers / Runtime / Wire / Auth (`ca21bf99` on `path2/callers`):**
  - `src-runtime/softland/runtime/{jetty,http,google,google_stand_in,sign_in,line,seam,standing,main,first_acts}.clj`
  - `src-wire/softland/wire/{frame,credential,words,watching,acts}.clj`
  - `src-auth/softland/auth/{module,client,schema,fit}.clj`
- **Store door & ceilings (`03a31dad` on `path2/module`):**
  - `src-store/softland/store/door/{ceilings,declaration,signature,ids,digest,additions}.clj`
- **Deploy perimeter (`3c5710ca` on `path2/deploy`):**
  - `bin/store-node`, `ops/store-worker.yaml`, `R5/deploy-steps.md`, `R5/deploy-report.md`
  - *(Note: `D1m` is actively amending `bin/store-node`, `depots_copy.clj`, and `deploy-steps.md` on `path2/deploy` right now. Inspect `3c5710ca` from your archive for network/bind/firewall/secret-perimeter issues and label deploy-side findings as "check/enforce in D2".)*
- **Prior reviews (do not re-find closed issues):**
  - `R5/reviews/rc1b/RC1b-report.md`
  - `R5/RC2a-review-C2a.md` (`RC2a` is already reviewing the `C2a` diff — `first_acts.clj` five acts, `:ways` shape, `own-lane-refused` logic, CLI journal, `give`/`run end`; focus your effort on the **outer boundary**, not duplicating `RC2a`'s diff checklist, though report any genuine Test 2/4 break you hit anywhere).
- **Existing attack tests (read first so you go beyond them):**
  - `test-runtime/softland/runtime/attacks/` at `ca21bf99`.

## Setup (zero conflict with running sessions `D1m`, `C2b`, `RC2a`)

Extract clean read-only archives into `/mnt/data/projects/research/softland/reviews/rob/`:

```bash
mkdir -p /mnt/data/projects/research/softland/reviews/rob/{callers,store,deploy,scripts}
git -C /mnt/data/projects/Softland archive ca21bf99 | tar -x -C /mnt/data/projects/research/softland/reviews/rob/callers
git -C /mnt/data/projects/Softland archive 03a31dad src-store | tar -x -C /mnt/data/projects/research/softland/reviews/rob/store
git -C /mnt/data/projects/Softland archive 3c5710ca bin ops src/proposal/waist1-machine-2026-12-15/run-5/deploy-steps.md src/proposal/waist1-machine-2026-12-15/run-5/deploy-report.md | tar -x -C /mnt/data/projects/research/softland/reviews/rob/deploy
```

**Hard isolation rules (other sessions are running on this machine right now):**
- **NEVER** load source from `/mnt/data/projects/Softland-path2-callers`, `/mnt/data/projects/Softland-path2-module`, or `/mnt/data/projects/Softland-path2-deploy`. Run Clojure from `/mnt/data/projects/research/softland/reviews/rob/callers` with `-Sdeps` pointing `:replace-paths` at `/mnt/data/projects/research/softland/reviews/rob/store/src-store` (exact alias form in `R5/C-callers.md`, "Loading H's store without merging").
- **NEVER** start a Rama cluster (in-process or real), touch `cluster.lock`, run `bin/store-node`, or bind any fixed port (`2000`, `1973`, `8888`, `8500`).
- **DO** start real Jetty (`softland.runtime.jetty/serve`) on **ephemeral port `0`** (`:host "127.0.0.1" :port 0`) with an in-memory/stubbed seam and Auth client, and fire real HTTP/1.1 + WebSocket client attacks against it! That tests the exact production Jetty, Ring, `http.clj`, `google.clj`, `line.clj`, and `frame.clj` stack with zero cluster contention.

## Where to attack

These are leads, not the boundary of the review. Prove breaks with runnable scripts in `.../rob/scripts/` whenever possible.

1. **Unauthenticated HTTP surface & DoS (`jetty.clj`, `http.clj`, `main.clj`):**
   - **Request body & header limits:** Is `POST` body size bounded anywhere before Ring/Jetty reads it into memory (e.g., `POST /sign-in/google`, `POST /sign-in/program`, `POST /sign-in/program/poll`, `POST /sign-in/name`, `POST /yes`)? Can one or a few unauthenticated POSTs with multi-hundred-MB bodies OOM the runtime JVM?
   - **Virtual-thread & connection exhaustion:** `jetty.clj` uses `Executors/newVirtualThreadPerTaskExecutor` and `(.setIdleTimeout 200000)` (200 s) with no visible connection/concurrency cap. Test slowloris / half-open connections / high-concurrency unauthenticated bursts.
   - **Unauthenticated JWKS / outbound-request amplification (`google.clj` + `http.clj`):** `google/fetch-keys` fetches `https://www.googleapis.com/oauth2/v3/certs` on every sign-in (with a 10 s timeout and no cache). Look at `POST /sign-in/google`: an attacker trivially sets both `g_csrf_token` cookie and `g_csrf_token` form field to `"x"`, and sends a dummy JWT with `{"alg":"RS256","kid":"any"}`. Does every unauthenticated POST trigger an outbound HTTPS call to Google and pin a thread/socket for up to 10 s? Can an attacker starve the runtime or get the server IP rate-limited by Google?
   - **Rate-limit / pacing bypass & memory growth (`http.clj`):** How are sign-in, poll, and program-code endpoints rate-limited? Test `X-Forwarded-For` spoofing, multiple `X-Forwarded-For` headers, whitespace/IPv6 formatting against `--trusted-proxy`, missing proxy config, and whether the rate-limiter's in-memory map grows without bound under random IPs or random codes (OOM!).
   - **Unauthenticated Auth depot / PState growth:** Look at `POST /sign-in/program` and `POST /sign-in/program/poll` (and any other unauthenticated route that calls Auth): can an unauthenticated attacker append unbounded records to Auth's depot or fill Auth's PStates?

2. **Authentication, Google JWT, Cookies, CSRF, XSS, & WebSocket hijacking (`google.clj`, `http.clj`, `jetty.clj`, `sign_in.clj`, `credential.clj`):**
   - **Google ID token verification (`google.clj`):** Inspect `check`, `keys-of`, `key-name`, `decoded`, `json-of`:
     - `alg` confusion, missing/false `email_verified`, `aud` (string vs array, `azp`), `iss`, `exp`/`nbf`/`iat` skew or non-numeric types, missing/empty `sub` or `email`, base64url padding/malleability, RSA signature edge cases, malformed JWKS / huge JWKS response body.
   - **Email hashing & matching (`credential.clj`, `sign_in.clj`, `auth`):** Case sensitivity, whitespace, Unicode normalization, Gmail dots/`+` tags, `SOFTLAND_EMAIL_KEY` handling (constant-time compare? weak key check? accidental logging?).
   - **Cookies & CSRF (`http.clj`):**
     - `cookie-of` parsing (`str/split ... #";"`): duplicate cookies (`g_csrf_token`, sign-in cookie), leading/trailing whitespace, quoted values, cookie tossing from a sibling subdomain/port.
     - `own-origin?` (`(contains? origins (get-in request [:headers "origin"]))`): is EVERY state-changing endpoint protected? What about `GET` endpoints with side effects, `POST /sign-in/google` (uses double-submit `g_csrf_token` — can a login-CSRF or cookie-tossing attack bypass it?), `POST /sign-in/stand-in` (can it EVER be reached if misconfigured?), `POST /yes`, `POST /sign-in/name`, `POST /sign-out`?
     - `Set-Cookie` / `Location` header injection (CRLF, unencoded chars in redirect URLs, open redirect via `offer`, `code`, or query params!).
     - Reflected/stored XSS in HTML pages (`escaped` in `http.clj` — check every interpolated attribute, `data-login_uri`, `action`, `value`, error messages, `Content-Type` / `X-Content-Type-Options` / CSP headers).
   - **WebSocket upgrade & session boundary (`jetty.clj`, `http.clj/accept`, `line.clj`):**
     - Cross-site WebSocket hijacking (CSWSH): can a browser connect with cookie auth and missing/spoofed `Origin`, or via `Upgrade: WebSocket, ...` / whitespace tricks?
     - Can a cookie credential be accepted in `Authorization` or a bearer token in a cookie? Can a non-GET method upgrade `/line`?
     - What if `accept` throws or returns nil? Does `jetty.clj` leak stack traces or leave sessions dangling?
     - Binary frames (`maxBinaryMessageSize 1` — 1-byte vs 2-byte binary frame), Ping/Pong flood (`onWebSocketPing` echoes payload!), `max-frame-bytes` × `max-waiting` (256 queued frames per connection × multiple connections = OOM?), slow-reader / stalled-writer handling, closing race in `standing.clj` (can a signed-out/revoked credential keep sending acts or holding watches?).

3. **Wire parser & framing attacks (`wire/frame.clj`, `wire/words.clj`, `door/ceilings.clj`):**
   - Beyond `RC1b`'s `#:`, `#_`, `##`: can an attacker craft a legal-looking EDN frame under `max-frame-bytes` that blows up CPU, heap, or stack inside `frame/read` or `frame/scan` (deeply nested structures, hash-collision maps/sets — note set/map hash collision is already in `ACT-1-CUT.md` "After act 1", check if anything *worse* or unauthenticated hits `frame/read` before auth, huge regex backtracking, malformed UTF-8 / unpaired surrogates, huge escape sequences, numbers/decimals/ratios/symbols/metadata)?
   - Can an unauthenticated caller reach `frame/read` at all?

4. **Deploy, network, & secret perimeter (`3c5710ca` archive + `runtime/main.clj` + `first_acts.clj`):**
   - **Bind addresses (`0.0.0.0` vs `127.0.0.1`):** Check `bin/store-node` (`rama.yaml`, `zoo.cfg`) and `runtime/main.clj` (`--host` default `127.0.0.1`, Jetty connector). Does Rama's Conductor (`1973`), Supervisor, Worker ports, or Rama Cluster UI (`8888`) bind `0.0.0.0` despite `conductor.host: "localhost"`? Does `deploy-steps.md` actually include firewall steps matching `ACT-1-CUT.md`'s precondition ("Rama's own ports are behind a firewall")?
   - **Reverse proxy & TLS assumptions:** `http.clj` sets `; Secure` only when `(str/starts-with? (str origin) "https://")`. What happens if `--origin` is misconfigured, if reverse proxy doesn't strip client `X-Forwarded-For` or `Origin`, or if HTTP is accidentally reachable without TLS?
   - **Secret handling:** `SOFTLAND_EMAIL_KEY`, `--key-out` file creation/permissions/symlink race (`Files/createFile` vs existing symlink or parent dir permissions), spare private key stdout/log leakage, Google client ID vs secret, Auth credential entropy (`credential.clj`) and comparison.

## Rules and what to give back

- **Change NO file in `/mnt/data/projects/Softland` or in any worktree.** Keep your report at `/mnt/data/projects/research/softland/reviews/rob/ROB-report.md` and every repro script under `/mnt/data/projects/research/softland/reviews/rob/scripts/`.
- Never run `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git reset`, `git clean`, `git push`, `git merge`, or `bin/land`. Never read `src/app/server/env.clj` or any `.env` file.
- Mark each finding **`[run]`** (with exact command, script path, and printed output) or **`[read]`** (with file and line).
- Sort every finding with the test of `R5/ACT-1-CUT.md` it meets (`Test 1`..`Test 5`, plus `(enforce in D2)` for deploy-side items) or `"later"` with one line of why.
- No law is written and no question of Sid's is answered.
- Your last reply (and `ROB-report.md`) gives:
  1. the model you are, and which commits/archives you tested;
  2. verdict: `safe for act 1`, `mend before act 1`, or `do not deploy`;
  3. **findings, worst first**, grouped into **Before Act 1 (Tests 1–5)** and **After Act 1 (`later`)**, each with `[run]`/`[read]`, cut test, file:line, exact exploit/repro, and smallest fix;
  4. **what held** (attacks you tried that failed cleanly);
  5. **what you ran, what you read, and what you did not check** (noting what `D2` must verify on the real node/firewall).
