# Release Checkpoint · Waist 1 Act-1 Ready (18 December 2026)

> **Sid (18 December 2026, verbatim):**
> "yeah ok so that would be the easy part now and this is a time for celebration yaaaaayyyyyyyyy lets make it a release checkoint even though no one is checking it out but somehow we need to have this momment captured where both ME and My agents thought we have the base verified for eterninty and all that is left is to use and build on top instead of always circling back to are we missing something are there bugs can i build anything on top is the spectrum all possible should i question the waist again etc. etc."

This checkpoint marks the moment **Waist 1 engineering before Act 1 finished**. Both Sid and the sessions that built, broke, mended, proved, and rehearsed the system agree: **the foundation is verified and closed for Act 1.** What remains is deploying it, using it, and building Softland on top of it — not circling back to question the waist.

---

## 1. Cryptographic & Git Anchor

| Artifact | Ref / Path | Exact Digest / SHA |
|---|---|---|
| **Release tag (deployable tree)** | `waist-1-act-1-ready-2026-12-18` (`path2/deploy`) | `487e5933` (merges `path2/module` + `path2/callers` + `D2`) |
| Store (`H4m`, pure + Lean + 4 cluster proofs) | `path2/module` | `03a31dad` |
| Callers & outer boundary (`C2b` + `C2m`) | `path2/callers` | `a0806a63` |
| Deploy rehearsal & runbook (`D1` + `D1m` + `D2`) | `path2/deploy` (pre-C2m merge) | `06d6f4d5` |
| Store + Auth deployable jar (`252 KB`) | `target/softland-modules.jar` | `sha256:cabb89c39b0ceba13243daec8a67c4beba48cc287bee78e6212cafada35974ee` |
| Runtime + CLI bare-VM uberjar (`243 MB`) | `target/softland-runtime.jar` | `sha256:09484ec8df04837fea29c6caf14dbea488f785ab750e2dae0a7aca959da78c57` |
| Rules Edition 1 pinned fixture | `test-store/softland/store/editions/edition_1.edn` | `c277a34b768ccae564a852a02271ebec924d25c40a21ad816d52526ff399f917` |
| Laws (sixth pass) | `proofs/LAWS.md` | 60 laws (permanent authority) |

---

## 2. Why You Can Build on Top Without Circling Back to the Waist

1. **The permanent boundary is minimal, clean, and verified.**
   What is kept forever once Act 1 lands is ONLY:
   - The act form (`:version 1`), deterministic opaque IDs (Laws 54, 60, K283), canonical digest, and Ed25519 signature (key schemes extensible — `:webauthn-p256` Passkeys add cleanly after Act 1 without altering kept acts).
   - The door's stamps (`:base-point`, `:rules-edition`, `:door-time`, `:signed-in`) and ceilings (including the confirmed `1,024`-byte UTF-8 keyword ceiling, `1 MiB` value, `18 MiB` act, `256` depth — all proven live on a real 32-task node and through backup/restore).
   - `32` Rama tasks across two depots (`*microbatch-depot` for `:base`, `*streaming-depot` for lanes), road (b) 5 first acts (`setup`), and Auth's keyed-email/pick records.
2. **The full spectrum stays open above the waist — nothing product-level is hardcoded into the floor.**
   The floor enforces only what must hold when actors are untrusted. Everything about how people, groups, tools, and agents use Softland — lanes, parts, weights, quorums (`T`), timers, staleness rules, speeds, lane makers, sign-in ways, and future policies — lives in Softland as data, changeable by its holders.
3. **Everything else is reversible by construction.**
   - **Law 4 (rebuildability):** Every PState table and read-path index rebuilds identically from the two depots (proven by `second-run-proof`, `D1`, `D1m`, `D2`).
   - **Law 6 (rules editions):** Any judge-rule fix or extension ships as rules edition `2+` while every historical act keeps its exact edition-1 answer.
   - **Zero truth outside Rama:** The wire, runtime, CLI, and every UI/medium built on top hold no permanent truth outside the depots. Bugs above the depots are freely fixable forever.

---

## 3. Verification Record at This Checkpoint

Every pre-Act-1 proof, cross-model adversarial review, and bare-VM rehearsal is green:

- **Store (`H4m`, `03a31dad`):**
  - 11 pure store proofs (`act`, `allowed`, `cover-fence`, `door` 49/49 incl. 250 ms, `editions`, `intents`, `pins`, `read-path-pure`, `seam`, `stands`, `voices`).
  - Lean conformance harness (`step-conform`: `as-the-lean`, `keep-base-signed-T?`, `live-way-counts-as-signed-in?`, 724 histories).
  - 4 Rama cluster proofs (`gates-proof` 14/14 incl. `:ways`, `second-run-proof` 4/4, `weight-proof` incl. sentence 20, `read-path-proof` 6/6).
  - All 11 door ceilings + `1 MiB` value + `18 MiB` act on a real 32-task node: 41/41 populate + 23/23 restored + `HELD` (`D2`).
- **Callers, Auth & Outer Boundary (`C2b` `1636ff6f` + `C2m` `a0806a63`):**
  - 5 pure proofs (`wire` 70/0, `command` 71/0, `runtime` 72/0, `auth.reference` 243/0, `auth.module-check` 51/0).
  - Auth IPC cluster (`module-check 11 200` across 200 histories + all 9 `module_harness` modes incl. `own-lane-refused`).
  - 16 runtime IPC cluster proofs (`road-proof`, `proof` 80/0, `command-proof`, `command-review-proof`, `line-review-proof`, `review-faults-proof`, `two-lines-proof`, `open-session-proof`, `clock-ahead-proof`, all 7 `attacks/*`).
  - Real 32-task node proofs (`D2`): `cluster-proof` 84/84, `worker-kill-proof` 7/7.
- **Deploy Rehearsal (`D1`, `D1m` `0ad2aef9`, `D2` `06d6f4d5`):**
  - Full cold walk on bare `ubuntu:24.04` (zero `.m2`, zero `clojure`, `nofile=65536`): `Store` + `Auth` + `Runtime` (`setup`, `serve`, browser + CLI `who`/`held`/`write`/`read`/`give`/`run end`) + live updates + worker SIGKILLs (385/385 acts, 0 lost) + `flock`/two-step `rsync` backup & cold restore (`HELD`).
  - `SoftlandRocksDBOptionsBuilder` tuned 2.4 GiB (160 × 16 MiB) restore worker RSS from 9.0 GiB → 6.1 GiB; Store direct memory `2048m`, Auth `1024m` (after 451 MiB NMT peak); streaming Store & Auth depot backups with atomic manifest verification and post-replay gate wait.
  - Real `nftables` IPv4/IPv6 default-deny firewall + external scan (`443` only open), Nginx TLS + `X-Forwarded-For` + two-IP rate test + slow-header timeout, systemd units, and complete runbook (`src/proposal/waist1-machine-2026-12-15/run-5/deploy-steps.md`).
- **Cross-model adversarial reviews (all 4 before Act 1 closed and mended under `ACT-1-CUT.md`):**
  - Store: `RH1`, `RH2`, `RH3`, `RH4a` (0 before Act 1; both deployed base rules held).
  - Callers: `RC1`, `RC1b`, `RC2a` (all pre-Act-1 findings mended in `C2b` + `C2m`).
  - Deploy: `RD1` (all pre-Act-1 findings mended in `D1m` + `D2`).
  - Outer-boundary attack: `ROB` (Claude Fable 5.2 — sign-in, cookies, CSRF, Origin, CSWSH, and JWT all held; all 5 DoS code fixes mended in `C2m` and all deploy-perimeter checks enforced in `D2`).

---

## 4. Known Boundaries & Parked Post-Act-1 Work (No Surprises)

Nothing was swept under the rug. Every deferred item is cataloged with its exact trigger:
- **Act-1 operating preconditions (`ACT-1-CUT.md`):** only Sid is invited in Auth, no part is given to everyone (`--allow-visitors` stays off), and Rama's ports stay behind the IPv4/IPv6 firewall.
- **Early after Act 1 (`R5/later.md`):** WebAuthn Passkeys (`:webauthn-p256`) to replace and shred the Day-1 Ed25519 keyfile; act readback (`raised` / `:based-on`).
- **Before Person #2 (or making any part public / un-firewalling):** the 56 rows in `src/proposal/waist1-machine-2026-12-15/run-5/ACT-1-CUT.md` ("After act 1") + `R5/later.md` (rules edition 2 + index rebuild, pacing, `make_lane_proof`, agent `lane new`, Lean core edition 5 + fusion proof, scaling to 3 nodes / 3 copies via `rama scaleExecutors`).

---

## 5. For Future Sessions Reading This Checkpoint

**Waist 1 is closed for Act 1.** Do not reopen settled Waist-1 design questions, act forms, IDs, or ceilings unless a live production failure breaks a permanent invariant or Sid explicitly opens a new rules edition or Waist 2. The work from here forward is **deploying Act 1, using Softland, and building the medium on top.**
