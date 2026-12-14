# Waist-1 + Waist-2 Executable Clojure & Rama 1.6.0 IPC Probe Report (v2 Red-Team Hardened)

## 1. Reproduction Command

Run 100% offline against the locally cached Clojure 1.12.4, Rama 1.6.0, `data.json` 2.4.0, and `test.check` 1.1.1 artifacts:

```bash
cd /mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe && clojure -M:run
```

**Observed Cold-JVM Run Outcome:** `ALL 35/35 WAIST-1 + WAIST-2 PROBE GROUPS PASSED` (`exit 0`, 4-task / 2-worker Rama 1.6.0 `InProcessCluster`, zero `{:pkey}` overrides on any PState read or `foreign-proxy`, zero closure comparators in any PState, 200 concurrent `foreign-proxy` revocation-race trials, 200-watcher `:base` broadcast scalability probe, 250 `clojure.test.check` generative state-machine trials, and 14/14 red-team exploit regressions `S4.1–S4.14` closing `[R1]–[R14]`).

---

## 2. Module & File Inventory (`$rama-pitfalls` Minimum Inputs)

- **Files in `07-rama-probe/` (`6,068` LOC total):**
  - [deps.edn](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe/deps.edn) — Standalone classpath (`-Xss16m -Xmx4g`, zero edits to repo root).
  - [edge.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe/src/waist_probe/edge.clj) — Single-pass O(1)-length-checked pre-reader raw EDN UTF-8/surrogate/numeric+radix scanner (`scan-raw-edn-safety`, aborting at char `~513` in `~0.31ms` cold / `~0.01ms` warm on both `10000...M` BigDecimal bombs and `36rZZZZ...` radix BigInteger bombs), `Value` validator (`Symbol` + `List` enabled for `W2.3` `H2`; `BigDecimal` scale `<= 1024` & unscaled `<= 128B`), prefix-free binary canonical SHA-256 digester, `[:waist1/voucher ...]` scan/strip (`H6`), and Ed25519/P-256/RS256/HMAC crypto helpers (`H3`, `H4`).
  - [eval15.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe/src/waist_probe/eval15.clj) — Exact 15-node tagged AST metered evaluator (`:lit :var :let :if :do :fn :app :call-digest :fold :coll :get :update-coll :cmp :prim :env-read`), opaque `deftype Closure` & `deftype ReducedBox` (`(map? cl) == false`, blocking `:get`/`:update-coll` lexical-env extraction or AST forgery), exact 64-bit `Long/compare` & `BigDecimal/.compareTo` trichotomy (`[R10]`), `allowed-read-parts` clearance gate, self-hosted `W2.3` Clojure-to-tree compiler bundle, and Day-1 `W2.1`, `W2.2`, `W2.4`, `W2.7` 15-node bundles.
  - [waist1_module.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe/src/waist_probe/waist1_module.clj) — Rama 1.6.0 `Waist1Store` module (with natural top-level `*lkey` alignment on all 14 PStates), product-path door helpers (`open-client`, `submit-base!`, `submit-lane!`), `backfill-index-chunk`, and exact `rebuild-from-judged-line`.
  - [w27_proxy_gate.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe/src/waist_probe/w27_proxy_gate.clj) & [w27_proxy_probe.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe/src/waist_probe/w27_proxy_probe.clj) — Zero-middle-tier-cache `foreign-proxy-async` at natural path `[(keypath lkey bsub)]` (zero `{:pkey}`) -> `lane-rights` clearance-floor & `rev-seq` revocation epoch gate -> `{EntryKey -> [:upsert val] | [:remove]}` Electric/WebGPU patch emitter.
  - [run_all.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe/test/waist_probe/run_all.clj) — 35-group automated benchmark, adversarial falsification, red-team exploit regression (`[R1]–[R14]`), and `test.check` runner.

```text
depots:
  *base-depot -> (hash-by extract-lane-key) -> :base authenticated 2k>n genesis, policy, CAS promotion, DAG merge, H1 deploy/clock acts
  *lane-depot -> (hash-by extract-lane-key) -> streaming user/group lane acts

topologies:
  microbatch-base-gate -> microbatch -> *base-depot {:start-from :beginning} -> batch rollback/retry
  streaming-lane-gate  -> stream     -> *lane-depot {:start-from :beginning :retry-mode :all-after}
  lane-rights          -> query      -> [*lane *part *asker :> *rights] (single-task |hash -> |origin)

PStates (EVERY lane/base keyed PState uses `*lkey = (pr-str lane)` as its top-level key — zero `{:pkey}` overrides anywhere):
  $$base-answers          -> owner: microbatch-base-gate -> {String lkey -> (map-schema String IPersistentMap {:subindex? true})}
  $$base-policy-head      -> owner: microbatch-base-gate -> {Keyword :global -> head}; replicated (|all) to every task; read via local-select>
  $$base-cas              -> owner: microbatch-base-gate -> {Keyword :global -> cas}; replicated (|all) to every task; read via local-select>
  $$lane-answers          -> owner: streaming-lane-gate  -> {String lkey -> (map-schema String IPersistentMap {:subindex? true})} (0 line-seq, filtered part-seqs, sealed S33 receipt)
  $$lane-meta             -> owner: streaming-lane-gate  -> {String lkey -> bounded config/gov/active-perms (all maps hard-capped: owners<=32, active perms<=32, keys<=64, releases<=32, validators<=16, indexes<=16, parts<=64, run-taints<=64, inbox-senders<=128)}
  $$lane-cas              -> owner: streaming-lane-gate  -> {String lkey -> (map-schema String IPersistentMap {:subindex? true})} (lane-local CAS bundles)
  $$lane-consumed         -> owner: streaming-lane-gate  -> {String lkey -> (map-schema String Boolean {:subindex? true})} ("v|<id>" spent vouchers, "w|<4tuple>" single-fire watches, "p|<uuid>" historical permission tombstones)
  $$lane-line             -> owner: streaming-lane-gate  -> {String lkey -> (map-schema Long IPersistentMap {:subindex? true})}
  $$part-places           -> owner: streaming-lane-gate  -> {String lkey -> (map-schema String IPersistentMap {:subindex? true})}
  $$part-log              -> owner: streaming-lane-gate  -> {String lkey -> (map-schema String IPersistentMap {:subindex? true})}
  $$index-meta            -> owner: streaming-lane-gate  -> {String lkey -> (map-schema String IPersistentMap {:subindex? true})}
  $$index-buckets         -> owner: streaming-lane-gate  -> {String lkey -> (map-schema String IPersistentMap {:subindex? true})} (each BucketPage <= 64 items)
  $$lane-transient-skews  -> owner: streaming-lane-gate  -> {String lkey -> (map-schema String IPersistentMap {:subindex? true})}
  $$lane-strays           -> owner: streaming-lane-gate  -> {String lkey -> (set-schema String {:subindex? true})}

partitioners:
  microbatch-base-gate: decides on :base partition, then (|all) replicates $$base-policy-head & $$base-cas to non-deciding tasks
  streaming-lane-gate : ZERO partitioner hops (100% single-task atomic event)
  lane-rights         : (|hash *lkey) -> single-task local-select> on $$lane-meta & $$base-policy-head -> (|origin)

foreign clients (product-path door in `waist1_module.clj` & `w27_proxy_gate.clj`):
  *base-depot     : submit-base! -> foreign-append! with :append-ack + wait-for-microbatch-processed-count + [(keypath ":base" asub)]
  *lane-depot     : submit-lane! -> foreign-append! with :ack + [(keypath lkey asub)] digest-verified conflict check (zero {:pkey})
  $$index-buckets : open-bucket-subscription! -> lane-rights clearance-floor check + foreign-proxy-async on [(keypath lkey bsub)] (zero {:pkey}), AtomicBoolean once-only close!
```

---

## 3. Probe Results & Latency Measurements (35/35 Green)

### Suites 1–3: Core Waist 1 + Waist 2 Verification (`S1.1–S3.4`)

| Probe ID | Verified Invariant / Closed Side A Finding | Measured Result |
| :--- | :--- | :--- |
| `S1.1-BIGDEC-BOMB` | `A3.5` & `[R1]`: 65,533-zero `BigDecimal` raw frame aborts at char `~513` (`< 2ms` cold, `< 0.5ms` warm vs `main`'s `47,000ms`) | **PASS** (`0.313 ms` cold, `0.010 ms` warm) |
| `S1.2-BIGDEC-VALUE` | `A3.5`: In-memory `1E+50000M` rejected in `O(1)` without `.stripTrailingZeros` | **PASS** (`0.056 ms`, `:bigdec-exceeds-bounds`) |
| `S1.3-UTF16-AND-IDS` | `$rama-pitfalls` #14 & `H4`: Unpaired UTF-16 surrogates & `>= U+D800` IDs rejected; BMP Chinese & tuple `part-id`s accepted | **PASS** |
| `S1.4-PREFIX-FREE-AND-VOUCHER` | `W2.3a` & `H6`: Prefix-free digest separates types/boundaries; `[:waist1/voucher]` detected & stripped | **PASS** |
| `S1.5-W23-SELF-HOSTED-COMPILER` | `W2.3` & `H2`: Self-hosted Clojure-to-15-node compiler (`499` AST nodes) runs *inside* `Eval15` (`1,445` steps) & compiles runnable AST | **PASS** (`{:ans 84}`) |
| `S1.6-W24-CRYPTO-VERIFIERS` | `W2.4` & `H3`: `:base` 15-node verifier checks real `EdDSA`, `ES256` (P-256 Passkey), and `RS256` (OIDC) JWTs & rejects forgeries | **PASS** |
| `S1.7-W21-AND-W22-OVERLAY` | `W2.1` & `W2.2`: 3-hop DAG overlay cuts cycle `[[:sid :export]]`, skips unreadable private upstream, & `Un-overrides` (`:inherit`) | **PASS** |
| `S2.1-BASE-ALL-TASK-REPLICA` | `A3.2` & `[R8]`: Authenticated `2k > n` `:base/genesis` commits & replicates `$$base-policy-head` + `$$base-cas` via `\|all` across all 4 tasks | **PASS** (`[:alpha 1]` on 6 task probes) |
| `S2.2-POISON-AND-NO-SYSTEM` | `$rama-pitfalls` #14 & `Never 1`: Non-map/malformed depot records safely absorbed; `:system` sender refused | **PASS** |
| `S2.3-DAG-MERGE-SKEW-AND-IDEMPOTENCY` | `A1.6`, `A3.4`, `#13`: Unreplicated witness returns `:base-point-not-yet-replicated`; `:base` DAG merge unblocks `[:beta 50000]`; duplicate `act-id` replays on match & rejects `:act-id-payload-conflict` on mismatch | **PASS** |
| `S2.4-VERIFIER-REVOCATION-KILLS-SESSIONS` | `A1.4`: Revoking `:base` verifier `D_bad` immediately blocks writes & `lane-rights` reads of sessions minted via `D_bad`, while core keys survive | **PASS** |
| `S2.5-GOVERNANCE-QUORUMS-AND-A5` | `A1.3`, `A1.8`, `A5`: 1-owner Sybil dilution & 2-of-5 coups refused (`:insufficient-pre-existing-owner-quorum`); 3-of-5 succeeds; `A5` blocks lent end of parent | **PASS** |
| `S2.6-LINE4-THREE-LEAK-CASES` | `A2.1–A2.4`, `H4`: Cross-part act re-indexes `0..m-1` & leaks 0 hidden facts/stamps; stranger probes get `:part-seqs {}` + valid sealed `S33` receipt; blind `:append-own` inbox blocks CAS oracle & scopes validator reads | **PASS** |
| `S2.7-EGRESS-VOUCHERS-FORK-FLOOR-AND-200-WATCHERS` | `A1.7`, `H6`: Tainted HTTP egress inside `:private` refused without `Release`; single-fire & `hop-depth <= 8` enforced; `#voucher` spent once; draft `clearance-floor` blocks `:anyone` laundering; **all 200 watcher lanes wake** past 64 griefer watches | **PASS** (`200/200` woke) |
| `S2.8-JUDGED-LINE-DETERMINISTIC-REBUILD` | `Line 1`, `A3.3`: Rebuilding from judged `Taken` line reproduces exact places & `W2.7` Discourse Graph buckets after validator changes to reject-all | **PASS** |
| `S2.9-W25-BUCKET3-FALSIFY-AND-H1-DEPLOY-WAKE` | `W2.5`, `H1`: Promoted pure Waist-2 bundle falsifies Bucket-3 claim; operator-sealed `H1` deploy updates `:edition-manifest` across tasks | **PASS** |
| `S2.10-BOUNDED-COLLECTION-CAP` | `$rama-pitfalls` #9 & #15: Pushing active permissions past hard cap (`32`) refuses `#33` (`:too-many-active-permissions`) | **PASS** |
| `S3.1-W27-SUBINDEX-PROXY-PATCHES` | `A4-bis`, `H5`, `[R6]`: Pre-grant proxy refused; 160 claims split across `<= 64` subindexed buckets; live `foreign-proxy` (zero `{:pkey}`) emits keyed `:upsert`/`:remove` patches & closes once | **PASS** |
| `S3.2-A4-POST-REVOKE-200-RACE-HAMMER` | `A3`, `A4`: **200 concurrent `Revoke(Bob) + WriteSecret` races** (100 atomic single-act + 100 back-to-back) on live Rama `foreign-proxy` | **PASS** (`0` leaked bytes, `200/200` clean revocations) |
| `S3.3-FOLD-FAULT-ISOLATION-AND-BACKFILL` | `W2.7b`, `H5`: Over-budget `W2.7` fold (>4,000 steps) marks *only* that index `:stale` while committing act `:taken`; post-history index backfills to `:live` | **PASS** |
| `S3.4-TEST-CHECK-250-TRIALS` | `250`-trial `clojure.test.check` generative state-machine property (`seed 20261212`) across multi-part `Value \| Hide \| Inherit`, `W2.2` `Un-override`, `Refused` probes, & `#voucher` spending | **PASS** (`250/250`) |

### Suite 4: Red-Team Exploit & Pitfall Regressions (`S4.1–S4.14` closing `[R1]–[R14]`)

| Probe ID | Closed Red-Team Finding | Measured Result |
| :--- | :--- | :--- |
| `S4.1-R1-RADIX-AND-HEX-BIGINT-BOMB` | **`[R1]`**: 40,000-char `36rZZZZ...` & `-0xFFFF...N` radix/hex bombs abort at char `~513` in `< 0.5ms` before `edn/read-string` | **PASS** (`0.249 ms`, `:numeric-token-exceeds-scale-bound`) |
| `S4.2-R2-KEY-OVERWRITE-TAKEOVER-BLOCKED` | **`[R2]`**: `:perm/grant` `:holder-pub-b64` refuses rebinding owner keys (`:cannot-rebind-owner-key`) or existing principal keys (`:principal-key-already-bound`); spoofed owner signature refused | **PASS** |
| `S4.3-R3-A5-SUBLEND-CHAIN-AND-ROOT-QUOTA` | **`[R3]`**: Grants `:under p-lent` force `:lent-from p-lent`, pin `:append-own` entity namespace & 32-item quota across Sybil sub-grants to root holder, block `A5` upward revoke, & die transitively (`:no-standing`) when `p-root` revokes | **PASS** |
| `S4.4-R4-TAINT-SPOOF-AND-FAIL-CLOSED-CAP` | **`[R4]`**: Caller `:source-public? true` completely ignored on private part (`:tainted-external-egress`); 65th distinct tainted run fails closed (`:run-taint-table-full`) while existing run at 64/64 updates in-place (`:taken`) | **PASS** |
| `S4.5-R5-CLEARANCE-FLOOR-ANTI-LAUNDERING` | **`[R5]`**: Custom parts inherit `lane-clearance-floor`; unilateral `:clear-part-floor`, replayed `:s33-receipt` seals on `:perm/grant-release`, & un-released HTTP egress from floored parts all refused | **PASS** |
| `S4.6-R6-NATURAL-PARTITION-ALIGNMENT-16-OF-16` | **`[R6]`**: 16/16 lane answers & 16/16 places across all 4 tasks resolve via plain `foreign-select-one` with **ZERO** `{:pkey}` overrides | **PASS** (`16/16`) |
| `S4.7-R7-POISON-DEPOT-MATRIX` | **`[R7]`**: 8 malformed `:door-time`, `:witness-base-points`, `:threshold-k`, `:wake`, `:based-on`, & `:base-op` records throw `0` uncaught exceptions on `*lane-depot` & `*base-depot` | **PASS** (`8/8` survived) |
| `S4.8-R8-AUTHENTICATED-BASE-GENESIS` | **`[R8]`**: 0-sig & 1-of-3 `:base/genesis` refused (`:insufficient-base-genesis-signatures`); 2-of-3 genesis taken; post-genesis `:base/genesis` refused (`:base-already-initialized`) | **PASS** |
| `S4.9-R9-BOUNDED-META-PRUNING-AND-UUID-TOMBSTONES` | **`[R9]`**: After 80 `grant -> revoke` cycles, `(:perms lane-meta)` has `0` entries (zero bloat) and `(:cas lane-meta)` is `nil` (moved to subindexed `$$lane-cas`), while subindexed `$$lane-consumed` refuses UUID reuse (`:permission-id-already-used`) | **PASS** |
| `S4.10-R10-CLOSURE-OPACITY-AND-64BIT-TRICHOTOMY` | **`[R10]`**: `deftype Closure` is opaque to `:get` (`:opaque`) & `:update-coll` (`:assoc-type-error`); 64-bit `Long` `9007199254740992` vs `9007199254740993` holds exact trichotomy (`[true false false true false]`) | **PASS** |
| `S4.11-R11-EXACT-REBUILD-PARITY` | **`[R11]`**: `rebuild-from-judged-line` reproduces custom local CAS index bucket (`{:at-part-seq 1, :rev-seq 3, :items {:doc42 99}}`), `:rev-seq` (`3`), & `:threshold-k` (`2`) byte-for-byte identically to live gate | **PASS** |
| `S4.12-R12-BIRTH-PERMS-AND-QUORUM` | **`[R12]`**: `:birth` enforces `>= init-k` multi-owner signatures (`1-of-5` refused, `3-of-5` taken) & sanitizes `:initial-perms` (rejecting forged `:floor-cleared? true`, `:owner` smuggling, & unlent `:agent.*`) | **PASS** |
| `S4.13-R13-CO-OWNER-FLOOR-AND-ATTESTED-LANE-RIGHTS` | **`[R13]`**: Un-attested co-owner `:birth` & `:gov/add-owner` on floored draft lanes refused (`:clearance-floor-blocks-unattested-owner`); floor-attested non-owner Carol gets `:allowed? true` on `lane-rights` | **PASS** |
| `S4.14-R14-CANONICAL-BUCKET-PAGE-MAP` | **`[R14]`**: `BucketPage` `:items` in `$$index-buckets` is a canonical hash-map (`(sorted? items) == false`) passing `edge/validate-value` with deterministic 64-entry eviction | **PASS** |

---

## 4. `$rama-pitfalls` 15-Point Verdict

```text
RAMA-PITFALLS VERDICT for Waist1Store + W2.7 Proxy Gate (07-rama-probe v2)

  1. EVENT BOUNDARY & HOP RETRY : PASS — `streaming-lane-gate` ([waist1_module.clj:2150-2274]) has zero partitioner calls; all reads (`$$lane-answers`, `$$lane-meta`, `$$base-policy-head`, `$$base-cas`, `$$lane-consumed`, `$$lane-cas`, `$$part-places`) and writes (`$$lane-answers`, `$$lane-meta`, `$$lane-consumed`, `$$lane-cas`, `$$lane-line`, `$$part-places`, `$$part-log`, `$$index-meta`, `$$index-buckets`) execute in one single-task event. `microbatch-base-gate` ([waist1_module.clj:2113-2135]) replicates `$$base-policy-head` and `$$base-cas` via `(|all)` after local commit under microbatch batch-wide rollback/retry.
  2. SIDE-EFFECT RETRY TRACE    : PASS — Zero external I/O, HTTP calls, process spawns, or depot appends execute inside any topology ([eval15.clj:338-595], [waist1_module.clj:2099-2274]); outbound HTTP effects are written as committed intent rows (`:effect/external-http`) subject to egress taint, foreign `clearance-floor`, and action-bound `Release` checks ([waist1_module.clj:1414-1444]).
  3. PSTATE & MODULE OWNERSHIP  : PASS — Every PState has a single owning topology: `microbatch-base-gate` alone writes the 3 `$$base-*` PStates ([waist1_module.clj:2109-2111]); `streaming-lane-gate` alone writes the 11 `$$lane-*`/`$$part-*`/`$$index-*` PStates ([waist1_module.clj:2138-2148]). `streaming-lane-gate` and `lane-rights` only `local-select>` colocated `$$base-policy-head` and `$$base-cas`.
  4. BACK-ARROW CHECK           : PASS — Rama PStates are sole durable truth; outside observations, cross-lane public wake attestations, and foreign clearance-floor releases enter only as action-bound operator-sealed depot facts verified by `valid-boundary-seal?` + exact payload matching ([waist1_module.clj:958-961, 1055-1059, 1201-1220, 1409-1411]); `w27_proxy_gate` holds zero middle-tier shared cache ([w27_proxy_gate.clj:35-126]).
  5. RETRY IDEMPOTENCE OF IDs   : PASS — Zero random UUIDs or wall-clock calls inside topology code; `act-id` is minted by the caller/door prior to `foreign-append!`, and all `part-seq`, `line-seq`, and `rev-seq` counters derive deterministically from durable PState state ([waist1_module.clj:483-1601]).
  6. ACK & READ-AFTER-WRITE     : PASS — Product-path `submit-lane!` ([waist1_module.clj:2345-2363]) uses `:ack` followed by natural `[(keypath lkey asub)]` `$$lane-answers` verification; `submit-base!` ([waist1_module.clj:2324-2343]) uses `:append-ack` and awaits microbatch commit before reading `$$base-answers` at `[(keypath ":base" asub)]`.
  7. STREAM vs MICROBATCH       : PASS — Stream topology (`:retry-mode :all-after`) used for low-latency single-partition user/group lanes; microbatch topology used for `:base` so `(|all)` policy/CAS replication commits atomically per microbatch.
  8. PROXYSTATE PATH SHAPE      : PASS — `foreign-proxy-async` navigates to concrete non-root naturally-partitioned per-bucket path `[(path/keypath lkey bsub)]` with zero `{:pkey}` overrides ([w27_proxy_gate.clj:107-111]), never `[]`, and guards `rama/close!` with an `AtomicBoolean` once-only teardown ([w27_proxy_gate.clj:48-55, 117-120]).
  9. SUBINDEXING & BOUNDS       : PASS — All unbounded structures (`$$base-answers`, `$$lane-answers`, `$$lane-cas`, `$$lane-consumed`, `$$lane-line`, `$$part-places`, `$$part-log`, `$$index-meta`, `$$index-buckets`, `$$lane-transient-skews`, `$$lane-strays`) use `{:subindex? true}`; revoked permissions are pruned from `$$lane-meta` into subindexed `$$lane-consumed` tombstones (`S4.9`), each `BucketPage` is bounded to `<= 64` entries ([waist1_module.clj:320-335]), and every remaining map in `$$lane-meta` is hard-capped (`owners<=32`, `perms<=32`, `keys<=64`, `releases<=32`, `validators<=16`, `indexes<=16`, `parts<=64`, `run-taints<=64` fail-closed, `inbox-senders<=128`).
 10. HASH DETERMINISM & LOCALITY: PASS — Top-level `extract-lane-key` ([waist1_module.clj:75-80]) extracts canonical `(pr-str (:lane record))` (returning `"__stray__"` on invalid/non-map inputs, never `nil`), and EVERY PState uses that exact `*lkey` as its top-level outer key (`S4.6`, zero `{:pkey}` overrides anywhere).
 11. TASKGLOBAL HANDOFF         : N/A — No `TaskGlobalObject` or inline external runner inside the module; external observations and deploy manifests cross via operator-sealed depot records.
 12. POLICY & DURABLE OUTCOMES  : PASS — Single-pass pre-reader edge scanner (`scan-raw-edn-safety`, [edge.clj:113-216]) stops `65,533`-zero `BigDecimal` AND `40,000`-char `36rZZZ...` radix bombs at char `~513` in `~0.25–0.31ms` cold / `~0.01ms` warm (`S1.1`, `S4.1`); authoritative `2k > n` `:base/genesis` (`S4.8`), lane permissions/quorums, and validators execute post-depot inside Rama, recording durable `Taken` and stamp-free `Refused` outcomes.
 13. LIFECYCLE & DUPLICATE IDs  : PASS — Terminal closed lanes (`:closed? true`) reject all post-close acts (`:lane-closed-for-good`, [waist1_module.clj:701-705]); duplicate `act-id` with matching `act-digest` replays idempotently while mismatched `act-digest` never overwrites standing state and returns `:act-id-payload-conflict` (`S2.3`, [waist1_module.clj:512-521, 2339-2362]).
 14. UNTRUSTED OBS & POISON REC : PASS — `preflight-record` + total field type checks + fail-safe `try/catch` wrappers absorb arbitrary poison depot records on both `*lane-depot` and `*base-depot` (`S2.2`, `S4.7`, [waist1_module.clj:373-405, 1603-1623, 1848-1857]); unpaired UTF-16 surrogates rejected inline (`S1.3`); `Locale/ROOT` used for case-folding ([edge.clj:513-515]); `Eval15` `deftype Closure` is opaque and catches all runtime faults as data (`S4.10`).
 15. RUNTIME PROBE & TEST BAR   : PASS — All 5 namespaces compile cleanly, and 35/35 runtime IPC + 200-race `A4` concurrency + 250-trial `test.check` + 14/14 red-team regression probes (`S4.1–S4.14`) pass on cold JVM (`exit 0`).

OVERALL: READY-TO-CODE
RESIDUAL RISKS (acknowledged, deferred): Multi-node JVM process-kill / leader-switch ordering under streaming replication wait (documented in `src-store` README L521-531; mitigated by recording judged `$$lane-line` truth per Line 1 + exact `rebuild-from-judged-line` parity verified in `S2.8` & `S4.11`) and production chunked-backfill scheduler tick pacing when migrating >10^6 historical part-log rows.
```
