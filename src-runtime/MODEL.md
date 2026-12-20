# Outer spine contract — wire, runtime, and command line

[Store model](../src-store/MODEL.md) · [Store laws](../proofs/LAWS.md) · [Auth spec](../src-auth/SPEC.md) · [Act-1 deploy steps](../proposal/waist1-machine-2026-12-15/run-5/deploy-steps.md)

What crosses the line (`src-wire/`), what serves browsers and programs over
Rama (`src-runtime/`), what the local CLI/client library stores and guarantees
(`src-command/`), and what their checks (`test-wire/`, `test-runtime/`) do and
do not reach. Update this page in the same commit as any boundary change in
those trees.

## Module and dependency boundaries

- **`src-wire/` (`softland.wire.*`):** Pure Clojure, zero state, shared by
  `src-runtime` and `src-command`. Requires only `softland.store.act`,
  `softland.store.door.{ceilings,ids}`, and UTF-8 string validation — never
  Rama, Auth, Jetty, or the CLI. `frame.clj` scans raw text before calling
  EDN's reader: single-line frames only, `#uuid` and `#{` as the sole `#`
  dispatch forms, no metadata, no ratios, and bounded token/number/trailing-zero
  lengths matching the door's ceilings.
- **`src-runtime/` (`softland.runtime.*`):**
  - Only `seam.clj` and `main.clj` (which opens handles) touch the store's
    `door` and `read-path`. `seam.clj` calls `door/send-act` in one site and
    `door/send-acts` in one site.
  - `main.clj` opens only one store query (`door-read`), used for base points
    and `{:who :verifier :at}` sign-in stamps. The runtime never opens Rama
    depots or PStates directly.
  - Only `main.clj`, `seam.clj`, `standing.clj`, and `sign_in.clj` require
    `softland.auth.client`; HTTP/WebSocket faces (`jetty.clj`, `http.clj`,
    `line.clj`) never touch Auth directly.
  - `seam.clj` never mutates `:who` on an act or `:asker` on a query; an act
    naming another `:who` than the authenticated caller is refused at the seam
    without appending a false line to a depot. Only `sign_in.clj` builds
    deployment birth acts (`setup`, road (b) via `first_acts.clj`) and a
    person's own-lane making act; no `:system` act goes out (law 22).
- **`src-command/` (`softland.command.{client,main}`):** Requires JDK
  `java.net.http` and `src-wire` only — never Rama, Auth, or `src-runtime`.
  Runs with `-XX:TieredStopAtLevel=1` for fast short-lived invocations.
  These structural import boundaries are enforced mechanically by
  `test-runtime/softland/runtime/pure_proof.clj`.

## Non-derivable runtime & Auth-seam rules

- **Email privacy (`SOFTLAND_EMAIL_KEY`):** Auth receives only the provider
  account ID and an HMAC of the email under `SOFTLAND_EMAIL_KEY` (Sid,
  15 Dec 2026); raw emails and OAuth payloads never enter Auth or the store.
  Every runtime replica and `setup` on one cluster must share the exact key.
- **Carrier separation & sessions:** Browser credentials travel in cookies
  only; program credentials in HTTP headers only (checked against Auth's
  sign-in kind). Pages act as the person in no session; agents may act in no
  session; only `:run.<session-id>` requires a session (a `/line` connection
  without a session still opens one so its caller can act as a run).
- **Auth watch semantics:** A push from Auth's `$$live` is a signal, never sole
  ground to terminate a caller (Auth thins `$$live` using the writer's clock).
  On signal or watch loss, `standing.clj` re-reads Auth and compares expiry
  against this runtime process's own clock.
- **Operational numbers (`seam.clj`, `line.clj`, `jetty.clj`):** Secret TTL 7d
  (previous secret grace 60s), session idle TTL 24h, program ask TTL 10m,
  invitation TTL 7d; per-connection 256 queued words and 128 watches (visitor
  8), per-root 256 watches and all-visitors 64 watches per runtime copy; rate
  limits per runtime copy: 30 posts / 10s per IP to `/sign-in/*`, 20 polls /
  10s per ask, 30 new sessions / 60s per sign-in; WebSocket ping 20s, idle
  close 60s, frame write timeout 30s.

## Command-line guarantees (`src-command/`)

- **Local state (`sign-in.edn` + `.lock`):** Stores only credential, active
  session id, and `:lent-to-runs` (guarded by `sign-in.edn.lock`). Caller id
  and own-lane id come fresh from the runtime's hello on every command.
- **Exit codes:** `0` accepted/ok, `3` store gate refusal or user "no" at
  sign-in, `1` local/wire/execution failure (including `:not-mine` act id
  collision).
- **Idempotent batch `send` journal:** Before sending any act from a file,
  `send` writes generated `:pick` UUIDs to a sidecar journal atomically so a
  crashed or interrupted `send` re-sends the exact act IDs and recovers their
  original verdicts. Corrupted inputs or unreadable journals abort with exit `1`
  without overwriting the journal.
- **Automatic `--stands-on` & `run end` cleanup:** Without `--stands-on`,
  `write` and `give` query `:held` and pick the newest standing non-exact-act
  permission (or ownership) covering the target part (defaulting to the part
  whose id equals the lane id, law 34). `give` lends when giver or holder is an
  agent/run (law 26) and records run lends in `sign-in.edn` before sending so
  `run end` revokes each lend idempotently before closing the session.
- **Deferred CLI verbs (`ACT-1-CUT.md`):** `raised` (act readback) exits `1`
  unbuilt; `lane new` requires `--stands-on` for a lane-making lend that no UI
  flow issues yet.

## Not built on the outer spine

Per-person act/read metering in Auth (`seam/ration` hook exists; only in-memory
per-copy pacing is built), read trails (piece 5), Waist-1 MCP server (piece 6),
browser `/line` client UI (piece 7), agent branch-lane `promote` (piece 8),
browser secret rotation on HTML pages, and full person-erasure verb.

## Verification and what no check reaches

```sh
clojure -M:wire -m softland.wire.pure-proof
clojure -M:runtime -m softland.runtime.pure-proof
clojure -M:runtime -m softland.runtime.command-pure-proof
flock /mnt/data/projects/Softland/target/cluster.lock clojure -M:runtime -m softland.runtime.road-proof
flock /mnt/data/projects/Softland/target/cluster.lock clojure -M:runtime -m softland.runtime.proof
flock /mnt/data/projects/Softland/target/cluster.lock clojure -M:runtime -m softland.runtime.command-proof
```

What no automated check reaches:

- Live Google OAuth (all automated runs use `google_stand_in.clj` local keys).
- A real browser DOM/cookie jar (`Origin` and cookies are driven by HTTP client).
- Multi-host failover with replicated Rama modules, or deterministic fault
  injection at a chosen bytecode/instruction boundary during worker kills.
- ClojureScript wire reading (browser client is unbuilt) and worst-case O(n^2)
  hash-collision map/set reader inputs (`RC1b` / `ROB #11`, deferred after Act 1).
- Socket-level backpressure under high fan-out slow readers (`watching.clj`
  place-merging is proved purely; `attacks/slow_readers.clj` tests carrier
  starvation).
- Whether an open `/line` watch should close or stay open reporting `:left-out`
  when permission ends (`two_lines_proof.clj` pins current `:left-out` behavior).
