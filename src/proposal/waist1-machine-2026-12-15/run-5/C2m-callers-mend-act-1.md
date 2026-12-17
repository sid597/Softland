Written on 18 December 2026, after `C2 done:` (`1636ff6f` on `path2/callers`), `RC2a` (`/mnt/data/projects/research/softland/reviews/rc2a/RC2a-report.md`), and `ROB` (`/mnt/data/projects/research/softland/reviews/rob/ROB-report.md`). It is the single combined callers/runtime mend before act 1 (`R5/ACT-1-CUT.md`).

Started by `launch C2m` on Sid's machine, in the worktree `/mnt/data/projects/Softland-path2-callers` on `path2/callers`, reading `/mnt/data/projects/Softland-path2-module` (`03a31dad`, untouched). It runs in parallel beside `D2` (on `path2/deploy`).

# Run 5 · C2m: the callers and outer-boundary mend before act 1

## The goal

Both reviews of the callers and the outer boundary (`RC2a` and `ROB`) are done. Mend every finding that meets Tests 1–5 of `R5/ACT-1-CUT.md` in one clean pass — 4.5 remaining items from `RC2a` (`C2b` commit `12392dc6` already fixed `RC2a` Finding 5 and the refused-`give` cleanup of Finding 1) and 5 runtime/outer-boundary items from `ROB` — each shown red first using the reviews' own kept scripts, then green, with proofs holding every fix. Touch nothing sorted as `"later"`.

Paths are from `/mnt/data/projects/Softland-path2-callers`; `R5` is `src/proposal/waist1-machine-2026-12-15/run-5`.

Work in this one session. Start no subagent. Load the `rama` and `rama-pitfalls` skills before reading or editing any Rama code.

## What exists

- **The callers**, on `path2/callers` at `1636ff6f` (`C2 done:`). Note commit `12392dc6` already removed `own-holder?` so `give!` always requires `:give` and drops definitively refused lends from `:lent-to-runs`.
- **The store**, `/mnt/data/projects/Softland-path2-module` at `03a31dad` (`H4m done`): read-only, change nothing there. Give its `src-store` to `:runtime` via the `-Sdeps` in `R5/C-callers.md` ("Loading H's store without merging") and `-J-Dsoftland.store.path=/mnt/data/projects/Softland-path2-module/src-store` for subprocess CLI proofs.
- **`RC2a`'s report and kept scripts**: `/mnt/data/projects/research/softland/reviews/rc2a/RC2a-report.md` and `scripts/{probe_command,probe_seam_serve,probe_first_acts,probe_auth,probe_wire,probe_misc,probe_cluster}.clj`.
- **`ROB`'s report, kept scripts, and reference diff**: `/mnt/data/projects/research/softland/reviews/rob/ROB-report.md`, `scripts/README.md`, `scripts/rob/`, and `scripts/mend/jetty.diff` (already verified against `ROB`'s own ping, deflate, and connection-limit attacks).
- **The cut**: `R5/ACT-1-CUT.md` on `main`. Every item listed under "After act 1" stays untouched.

## The work

For each item: reproduce red against `1636ff6f` with the review's kept script (pointing its classpath at this worktree + `03a31dad`'s `src-store`; never edit the reviews' folders in place — copy or pass env/overrides into `/mnt/data/projects/research/softland/path2-callers/c2m/`), mend cleanly, re-run the same script green, and add/strengthen a proof check that fails when the fix is broken.

### Part A — Remaining `RC2a` findings (4.5 items)

1. **`run end` retry, exit status, and answer projection (`RC2a` Finding 1; Test 3; `src-command/softland/command/main.clj`):**
   - Do not close the run's session while lends for that run failed to end (or send the program's own ending acts without depending on the run's session so a retry always works). Never leave retry dead behind `{:could-not :find-her-session :why :closed}`.
   - Fix `status-of` (`main.clj:289-302`) to check every entry of `:ended` and to check `:closed` (`{:could-not …}` → exit `1`, any unsettled/refused/timed-out end → exit `1`).
   - Project `(:could-not (:answer sent))` beside `(:could-not sent)` and `(get-in sent [:answer :answer])` so failed answer reads never print `{:answer nil}`.
   - Handle already-gone / refused-`:live` entries (e.g. crash before `give` send or source already ended) and cross-run lends cleanly instead of silently closing with exit `0`.
   - Re-verify `RC2a` Finding 5 (`give!` always requiring `:give`) stays green.
2. **`send` journal `act-key` & `as-the-wire-reads` (`RC2a` Finding 2; Test 3; `src-command/softland/command/main.clj`):**
   - Include `:signature` in `act-key` (so adding or fixing `:signature` on a previously refused unsigned act gets a fresh pick instead of reusing the dead refused pick) and exclude `:who` (which `sent-of` always overwrites, preventing duplicate sends when adding/removing `:who`).
   - In `as-the-wire-reads`, refuse when `(nil? (digest/readable-hex-of form))` so `#unreadable` / `#other` values (`100E2147483647M`, symbols, characters) cannot collide or pass silently.
3. **Per-lane `door-read` in `send-all-now` + single atomic `door-read` per send (`RC2a` Finding 3; Test 3; `src-runtime/softland/runtime/{seam,main}.clj`):**
   - In `send-all-now`, compute `outcome-of` per distinct lane (or per act when `:lane` changes) instead of once on `(first held)`.
   - Guard `(uuid? lane)` before invoking `door-read` so malformed acts with non-UUID `:lane` fail cleanly at the door (`:make-an-act-id`) without querying task 0.
   - Reuse the single `door-read` result's `:base-point` for the door's `:base-point` stamp in that send so `:signed-in` and `:base-point` always come from the same atomic `door-read` turn (1 `door-read` per send, not 2).
4. **`--sign-in-way` validation & durable `--key-out` (`RC2a` Finding 4; Tests 2 & 5; `src-runtime/softland/runtime/{main,first_acts}.clj`):**
   - Validate `way-word` against `act/id-keyword?` (either stripping one leading `:` or rejecting loudly — pick the cleanest behavior and document it) **before** creating `--key-out` or sending any act; also reject non-`id-keyword?` `:way` in `first-acts/write-keys!`.
   - Write `--key-out` durably via temp file (created `0600` on POSIX, single write handle) + `FileChannel/force` + atomic move (`ATOMIC_MOVE`, never overwriting an existing target — preserve `:file-is-there`!).
   - In `read-keys`, refuse (or fail closed on POSIX) if an existing `--key-out` file has group or other permission bits set (e.g. `0644`).
5. **`main/start` fail-fast on `"door-read"` open (`RC2a` Finding 6, first half; Test 5; `src-runtime/softland/runtime/main.clj`):**
   - Stop swallowing `Throwable` when opening `"door-read"` in `main/start` (`main.clj:143-150`); fail `start` cleanly like `door/open`, `read-path/open`, and `auth/open`.

### Part B — `ROB` outer-boundary code findings (5 items)

6. **Bound pending WebSocket pongs (`ROB` Finding 1; Tests 4 & 2; `src-runtime/softland/runtime/jetty.clj`):**
   - Count in-flight pongs (`AtomicLong` + `WriteCallback`) and disconnect the socket when waiting pongs exceed the bound (default `16`, configurable). See `ROB`'s verified `scripts/mend/jetty.diff` ("ROB mend 1"). Do **not** rely on Jetty's `setMaxOutgoingFrames` (it ignores control frames).
7. **Disable WebSocket `permessage-deflate` (`ROB` Finding 5; Test 4; `src-runtime/softland/runtime/jetty.clj`):**
   - In `createWebSocket`, call `(.setExtensions ^JettyServerUpgradeResponse resp (java.util.Collections/emptyList))` so frame byte bounds apply to wire bytes too (`scripts/mend/jetty.diff`, "ROB mend 2").
8. **Bound concurrent connections & shorten HTTP idle timeout (`ROB` Finding 7; Test 4; `src-runtime/softland/runtime/{jetty,main}.clj`):**
   - Attach Jetty's `ConnectionLimit` to the connector (`scripts/mend/jetty.diff`, "ROB mend 3"), configurable via opener/CLI option (default `2000`, tunable for tests/operators).
   - Lower the connector HTTP idle timeout from `200000` ms to a tight bound for incomplete HTTP requests (e.g. `30000` ms, configurable; keep WebSocket `session.setIdleTimeout` at `60000` ms).
9. **Reject unauthenticated `/line` upgrades by default (`ROB` Finding 4; Test 4; `src-runtime/softland/runtime/{http,main}.clj`):**
   - Add an explicit option `:allow-visitors?` (default `false`; CLI flag `--allow-visitors` off by default until a part is given to everyone). When `false`, the last branch of `http/accept` (no cookie, no `Authorization` header) returns HTTP `401` (`{:could-not :find-her-sign-in :why :no-credential}`) instead of upgrading as `seam/visitor`.
   - Update any existing runtime test that specifically tests visitor reads to pass `:allow-visitors? true`, and add a test proving default `accept` rejects unauthenticated upgrades with `401`.
10. **Global window cap on unauthenticated `POST /sign-in/program` asks (`ROB` Finding 2; Tests 4, 1, 2) + `--trusted-proxy` warning (`ROB` Finding 6) (`src-runtime/softland/runtime/{seam,http,main}.clj`):**
    - Add a configurable global (cross-address) window cap on unauthenticated `POST /sign-in/program` asks (e.g. a seam number default `30` asks per 10 minutes across all addresses, checked **before** calling `way-in` / Auth, returning HTTP `429` `:take-more`). Document plainly in docstring/report that exhausting it blocks new program asks while browser sign-in stays unaffected.
    - In `runtime/main.clj`: if `--origin` starts with `"https://"` and `--trusted-proxy` is empty, print a loud warning at startup (`serve`).

## Not here

- `RC2a` Findings 7, 8, 9 and the HTTP `200` status half of Finding 6 (`later`).
- `ROB` Findings 8–18 (`later`) and deploy-only items (`ROB` Findings 3, 6 proxy config, `-XX:+ExitOnOutOfMemoryError`, Google OAuth Testing mode — those belong to `D2`).
- Any file in `src-store/`, `test-store/`, `bin/`, `ops/`, or `deploy-steps.md`.

## What done is

- Commits on `path2/callers`, in its worktree, by concern. Last commit message begins `C2m done:`. Nothing merged, nothing pushed.
- Every `RC2a` probe (Findings 1–6) and every `ROB` script (`a01`–`a08` — specifically `pings`, `deflate`, `reach`, `limit`, `surface`, `csrf`, `jwt`) run against the mended tree and green; kept outputs under `/mnt/data/projects/research/softland/path2-callers/c2m/`.
- All pure proofs pass: `softland.wire.pure-proof`, `softland.runtime.command-pure-proof`, `softland.runtime.pure-proof`, `softland.auth.reference-proof 7`, `softland.auth.module-check`.
- Cluster proofs behind the one lock (`flock /mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock …`): `road-proof`, `proof`, `command-proof`, `command-review-proof`, `line-review-proof`, `review-faults-proof`, `two-lines-proof`, `open-session-proof`, `clock-ahead-proof`, and all 7 `attacks/*` pass.
- A section "C2m" in `R5/callers-report.md`: each of the 10 items with red/green outputs; every change beyond this page; each default chosen for operators/users and where it lives; anything found and not mended sorted by `ACT-1-CUT.md`.
- Your last reply in at most ten lines. Per `R5/ACT-1-CUT.md`, this mend gets no review of its own — it is held by re-running `RC2a`'s and `ROB`'s kept scripts here and by the proofs.

## What not to touch

- `path2/module`, `path2/deploy`, `main`, and their worktrees: read only, change nothing.
- `/mnt/data/projects/research/softland/reviews/{rc2a,rob}/`: read only; put your own run scripts/outputs under `/mnt/data/projects/research/softland/path2-callers/c2m/`.
- `D2` may run a real Rama node beside you: take no fixed port (`2000`, `1973`, `8888`, `8500`), never run `bin/store-node`, `bin/land`, or `rama`, and run every in-process cluster proof behind `cluster.lock`.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git reset`, `git clean`, `git push`, `git merge`, or attribution line in commits. Nothing kept under `/tmp`. Never read `src/app/server/env.clj` or any `.env` file.
