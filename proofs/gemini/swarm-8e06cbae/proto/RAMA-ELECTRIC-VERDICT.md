# Softland Waist 1 & Waist 2 — Rama 1.6.0 IPC & Electric/WebGPU Bridge Verdict

**Scope:** Executable verification of Waist-1 Floor safety, the 15-node metered evaluator (`eval15`), Day-1 Waist-2 bundles (`W2.1`, `W2.2`, `W2.3`, `W2.5`, `W2.7`), generative adversarial invariants + red falsifications (`adversarial_test`), and a live 4-task Rama 1.6.0 InProcessCluster probe (`rama_ipc_probe`).

**Files in `proofs/gemini/swarm-8e06cbae/proto/`:**
- [eval15.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-8e06cbae/proto/eval15.clj) — Exact 15-node tagged-tree evaluator, O(AST) static verifier, published typed `core-primitives` table, mode-scoped capabilities, opaque `VoucherRef`/`Closure` anti-forging, dynamic call-depth limit (Never 5 total termination), ahead-of-time compiled Clojure backend proving AST-cost equivalence, canonical EDN/JSON/prefix-free encoding, JDK SHA-256/HMAC/Ed25519 crypto, W2.3 Clojure-subset compiler, and executable Day-1 W2.1/W2.2/W2.5/W2.7 bundles.
- [adversarial_test.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-8e06cbae/proto/adversarial_test.clj) — `clojure.test` + `clojure.test.check` generative suite (7 tests, 108 assertions, 9 generative `test.check` runs) proving BOTH green invariants and red falsifications of broken designs (`rama-pitfalls §15`).
- [rama_ipc_probe.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-8e06cbae/proto/rama_ipc_probe.clj) — Standalone 4-task Rama 1.6.0 IPC module (`Waist1ProbeModule`) exercising colocated `$$lane-index-buckets`, `:base` microbatch `|all` replication + B8 isolation, B3 monotonic `base-point`, guarded `:live -> :stale -> :live` recovery via same-topology bounded-chunk backfill (`anchor>`/`hook>` single status write per chunk), `foreign-proxy` incremental `KeyDiff`/`KeyRemoveDiff` + `perm-epoch` revocation gating, and sticky terminal durable refusals.

---

## 1. Rama-Pitfalls Minimum Inputs Inventory (`Waist1ProbeModule`)

```text
depots:
  *base-depot       -> (hash-by :lane) -> {:act-id String :lane :base :part :policy|:admission :key String :val any :payload-digest String}
  *lane-acts-depot  -> (hash-by :lane) -> {:act-id String :lane Keyword :part Keyword :op Keyword :payload-digest String ...}
  *backfill-depot   -> (hash-by :lane) -> {:lane Keyword :part Keyword :index-id Keyword :chunk-size Long}

topologies:
  base-microbatch-gate -> microbatch -> (source> *base-depot {:start-from :beginning}) -> exactly-once batch retry
  streaming-lane-gate  -> stream     -> (source> *lane-acts-depot {:start-from :beginning :retry-mode :all-after})
                                        (source> *backfill-depot  {:start-from :beginning :retry-mode :all-after})
  policy-on-routing-key -> query     -> (|hash *routing-key) -> local-select> $$base-policy-replica -> (|origin)

PStates:
  $$base-answers        -> owner: base-microbatch-gate -> writes: deciding task       -> readers: door / probe
  $$base-part-seq       -> owner: base-microbatch-gate -> writes: deciding task       -> readers: deciding task
  $$base-admission      -> owner: base-microbatch-gate -> writes: deciding task ONLY  -> readers: :base admission readers (B8 isolated)
  $$base-policy-replica -> owner: base-microbatch-gate -> writes: deciding task + |all non-deciding tasks
                                                       -> readers: streaming-lane-gate (local-select>, 0 hop!), policy-on-routing-key
  $$lane-answers        -> owner: streaming-lane-gate  -> writes: *lane-acts-depot    -> readers: door / probe
  $$lane-meta           -> owner: streaming-lane-gate  -> writes: *lane-acts-depot    -> readers: *lane-acts-depot, *backfill-depot
                                                       -> holds {:last-stamp :last-base-point :closed?}
  $$lane-part-meta      -> owner: streaming-lane-gate  -> writes: *lane-acts-depot    -> readers: *lane-acts-depot
  $$part-perms          -> owner: streaming-lane-gate  -> writes: *lane-acts-depot    -> readers: foreign-proxy (per-reader keypath)
  $$lane-facts          -> owner: streaming-lane-gate  -> writes: *lane-acts-depot    -> readers: read-path
  $$lane-line           -> owner: streaming-lane-gate  -> writes: *lane-acts-depot    -> readers: *backfill-depot, line audit
  $$lane-index-buckets  -> owner: streaming-lane-gate  -> writes: *lane-acts-depot (only while :live!) AND *backfill-depot (SAME owning topology!)
                                                       -> readers: foreign-proxy via [(keypath lane) (keypath group-bucket) (sorted-map-range lo hi)]
  $$index-status        -> owner: streaming-lane-gate  -> writes: *lane-acts-depot (guarded :live -> :stale) AND *backfill-depot (cursor/live, isolated via anchor>/hook>)
                                                       -> readers: *lane-acts-depot, backfill scheduler / UI status

partitioners:
  base-microbatch-gate:
    Event 1 (deciding task): $$base-part-seq, $$base-answers, $$base-admission (if :admission) OR $$base-policy-replica (if :policy)
    --- (|all) boundary (only on :policy) ---
    Event 2 (all tasks != deciding-task): $$base-policy-replica
  streaming-lane-gate (*lane-acts-depot):
    Event 1 (lane's task, ZERO partitioner hops): local-select> $$base-policy-replica (clamped monotonically via :last-base-point), then atomic writes to
    $$lane-meta, $$lane-part-meta, $$part-perms, $$lane-facts, $$lane-answers, $$lane-line, $$lane-index-buckets, $$index-status
  streaming-lane-gate (*backfill-depot):
    Event 1 (lane's task, ZERO partitioner hops): local-select> $$lane-line (bounded range), exploded writes to $$lane-index-buckets isolated via anchor>/hook>,
    then single atomic cursor/status write to $$index-status (chunk-writes incremented exactly once per chunk)

external actors:
  UI / Electric / WebGPU client -> reads Rama PStates via foreign-select / foreign-proxy ONLY; never mutates PStates directly.
  Backfill driver               -> appends bounded chunk requests to *backfill-depot; never mutates $$lane-index-buckets directly.

foreign clients:
  foreign-append! *base-depot      -> :append-ack (microbatch; caller waits on batch commit / answer read)
  foreign-append! *lane-acts-depot -> :ack        (colocated 1-event stream topology; rows visible on return)
  foreign-append! *backfill-depot  -> :ack        (colocated 1-event bounded chunk)
  foreign-proxy $$part-perms       -> [(keypath "<lane>|<part>|<reader>")] (1 value, closed in finally)
  foreign-proxy $$lane-index-buckets -> [(keypath lane) (keypath gbk) (sorted-map-range "" "\uFFFF")] (1 sorted-map value, KeyDiff/KeyRemoveDiff, closed in finally)
```

---

## 2. Live Empirical Finding on Rama 1.6.0 (Falsified & Fixed During IPC Probe)

During real 4-task Rama 1.6.0 IPC execution ([rama_ipc_probe.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-8e06cbae/proto/rama_ipc_probe.clj#L632-L645), probe `(a0)`), directly calling `foreign-select-one` or `foreign-proxy` with a bare path ending on a `{:subindex? true}` map (`[(path/keypath :sid) (path/keypath gbk)]`) **crashes at wire encoding** with:

```text
clojure.lang.ExceptionInfo: Serializer not defined for type class rpl.rama.durable.RocksDBWrapper
```

**Root Cause:** Subindexed PState maps in Rama 1.6.0 are represented on disk by `rpl.rama.durable.RocksDBWrapper`, which has no Nippy wire serializer.

**Proven Fix (Verified in Probes `(a)`, `(d)`, `(c0)`, `(c)`):**
1. Every `foreign-select` and `foreign-proxy` reading a subindexed `EntryKey` bucket MUST terminate with a range navigator such as `(path/sorted-map-range "" "\uFFFF")` (or bounded `(path/sorted-map-range-from "" {:max-amt N})`).
2. Under `[(path/keypath lane) (path/keypath group-bucket-key) (path/sorted-map-range "" "\uFFFF")]`, Rama 1.6.0:
   - returns a single sorted map value (satisfying `rama-pitfalls §8`),
   - emits exact incremental `KeyDiff` (`[[:key-put "c3"]]`) and `KeyRemoveDiff` (`[[:key-remove "c3"]]`) callbacks, AND
   - maintains strict bucket isolation (`(c0)`: writing to `[:by-kind :question]` triggers **0** callbacks on a proxy watching `[:by-kind :claim]`).
3. **Production I/O Cost Optimization Note (`$rama` seek arithmetic):**
   In `Waist1ProbeModule`, the nested schema `{Keyword -> (map-schema GroupKey -> (map-schema EntryKey -> Row {:subindex? true}) {:subindex? true})}` explicitly demonstrates 2-level subindexing, costing ~3 RocksDB seeks per point write (lane -> group -> entry). In production `src-store` (matching [tables.clj](file:///mnt/data/projects/Softland/src-store/softland/store/record/tables.clj#L50-L60)), collapsing `"<lane>|<part>|<index-id>|<group-key>"` into the top-level map key with ONE subindexed inner `{EntryKey -> Row}` saves **1 RocksDB seek (~0.3–0.5 ms)** on every single live write and bucket proxy seek while preserving identical colocation on the lane's task (via `:pkey lane`) and identical `KeyDiff` / `KeyRemoveDiff` proxy behavior.

---

## 3. Full 15-Section `rama-pitfalls` Verdict Block

```text
RAMA-PITFALLS VERDICT for Softland Waist-1 + W2.7 Live Index Architecture (Waist1ProbeModule + eval15 + adversarial_test)

  1. EVENT BOUNDARY & HOP RETRY : PASS — streaming-lane-gate executes all writes ($$lane-meta, $$lane-part-meta, $$part-perms, $$lane-facts, $$lane-answers, $$lane-line, $$lane-index-buckets, $$index-status) in ONE event with ZERO partitioner hops on the lane's task (rama_ipc_probe.clj:353-483; probe (a) verified atomic visibility). base-microbatch-gate has one (|all) hop strictly AFTER deciding-task writes, skipping deciding-task on the (|all) branch to prevent intra-batch regression (rama_ipc_probe.clj:289-294; src-store microbatch_gate.clj:43-47); microbatch commits atomically per task and retries cleanly on failure. No split-brain across partitioner hops.
  2. SIDE-EFFECT RETRY TRACE    : PASS — Zero external side effects (no ProcessBuilder, HTTP, file I/O, or cross-module depot appends) inside either topology. All logic inside <<sources is pure deterministic Clojure / eval15 (rama_ipc_probe.clj:261-514). External/egress work follows back-arrow committed-intent pattern (W2.8 Sibling Physical Seam).
  3. PSTATE & MODULE OWNERSHIP  : PASS — Every PState has exactly one owning topology: base-microbatch-gate owns $$base-* (4 PStates); streaming-lane-gate owns $$lane-*, $$part-perms, $$index-status (8 PStates). Live fold updates (*lane-acts-depot) and bounded-chunk backfill (*backfill-depot) are TWO (source> ...) blocks inside the SAME owning streaming-lane-gate topology (rama_ipc_probe.clj:353, 486; probe (d) PASS). ops/explode in backfill is isolated via anchor>/hook> (rama_ipc_probe.clj:507-513), proven by :chunk-writes = 1 across 2 exploded entries. streaming-lane-gate only performs read-only local-select> on $$base-policy-replica.
  4. BACK-ARROW CHECK           : PASS — UI / Electric / WebGPU consumers read Rama PStates via foreign-select / foreign-proxy and never mutate PStates or keep an authoritative in-memory mirror. External actors/backfill drivers append back into depots; Rama topologies materialize durable truth (adversarial_test.clj Group F; rama_ipc_probe.clj probes (c)-(d)).
  5. RETRY IDEMPOTENCE OF IDs   : PASS — Zero (random-uuid) or (System/currentTimeMillis) inside topology code. Every act-id, payload-digest, and deterministic key (lane-act-key, fact-key, line-key) is derived from the depot record or lane-ordered monotonic state (rama_ipc_probe.clj:61-67).
  6. ACK & READ-AFTER-WRITE     : PASS — *lane-acts-depot and *backfill-depot use :ack (colocated 1-event stream topology: writes visible on ack return). *base-depot uses :append-ack (microbatch) and callers wait for batch commit / answer read rather than assuming synchronous materialization on :append-ack (rama_ipc_probe.clj:578-587; probe (b) PASS). High-volume observation streams are documented to use :append-ack + idempotent sequence keys.
  7. STREAM vs MICROBATCH       : PASS — streaming-lane-gate is stream (:retry-mode :all-after) for low-latency single-lane reactivity and live UI proxies; base-microbatch-gate is microbatch for exactly-once cross-task |all replication of (:policy-point, active-policy) to every task (probe (b) PASS across 24 sampled routing keys on 4 tasks).
  8. PROXYSTATE PATH SHAPE      : PASS — Verified empirically on Rama 1.6.0 IPC! Bare keypath on {:subindex? true} fails RED with RocksDBWrapper (probe (a0)); fixed paths navigate to EXACTLY one value: [(keypath rpk)] on $$part-perms and [(keypath :sid) (keypath gbk) (sorted-map-range "" "\uFFFF")] on $$lane-index-buckets (probe (c) PASS with real KeyDiff & KeyRemoveDiff + RED naive vs GREEN perm-epoch A4 gate on live c-secret row). No byte[] fields in proxied rows (avoids Rama 1.6.0 byte-array resync bug noted in src-store tables.clj:55-60). Both proxies closed cleanly in finally via rama/close! (rama_ipc_probe.clj:832-833).
  9. SUBINDEXING & BOUNDS       : PASS — $$lane-index-buckets declares explicit fixed-keys-schema leaf rows inside {:subindex? true} GroupKey and EntryKey maps; zero catch-all {String Object} rows. $$part-perms uses flat per-reader keys (no unbounded inner reader set). Production recommendation: cap proxy range with :max-amt and flatten top-level bucket key to save 1 seek per op.
 10. HASH DETERMINISM & LOCALITY: PASS — All three depots partition deterministically via (hash-by :lane) (entity locality on target LaneId, NEVER :act-id), eliminating cross-task hops on every streaming act and every backfill chunk (rama_ipc_probe.clj:241-243).
 11. TASKGLOBAL HANDOFF         : N/A (probe module runs pure in-topology eval15 folds with no child processes or external sockets; production Sibling Physical Seams & Wakeup Dispatcher MUST use committed-intent PStates + non-blocking TaskGlobalObject/external worker back-arrow handoff per §2 & §11).
 12. POLICY & DURABLE OUTCOMES  : PASS — Authoritative decisions execute inside the gate topologies against durable PStates (never pre-blessed in client helpers). Refused acts (S33, :unauthorized-write and post-terminal :lane-closed) are durably written to $$lane-answers and $$lane-line with sentinel :part-seq -1 (Leak Case 2: never reveals hidden part-seq; probes (a) and (e) PASS). Over-budget W2.7 index folds mark $$index-status :stale without refusing the underlying Taken act (probe (a2) PASS).
 13. LIFECYCLE & DUPLICATE IDs  : PASS — Duplicate act-id with same payload-digest is an idempotent no-op; duplicate act-id with different payload-digest is conflict-rejected without overwriting the original row (probe (a) PASS). Guarded index lifecycle: live fold runs ONLY when :live; first OOF transitions :live -> :stale with cursor = prev-stamp (lane-stamp), second act while :stale neither overwrites cursor nor mutates buckets (probe (a2) PASS); same-topology backfill recovers :stale -> :live atomically advancing cursor once per chunk via anchor>/hook> (probe (d) PASS). B3 monotonic base-point clamped in $$lane-meta :last-base-point (probe (a) PASS). Terminal :close-lane is sticky with durable refusal for post-terminal acts (probe (e) PASS).
 14. UNTRUSTED OBS & POISON REC : PASS — Explicit nil/shape guards (safe-valid-lane-act?, safe-valid-base-act?, safe-valid-backfill-req?) execute BEFORE any destructuring or casts; malformed poison record {:lane :sid :bad :poison-record} was appended on live IPC and safely dropped without throwing or stalling the stream topology (probe (a) PASS). eval15 enforces valid UTF-8 (rejects lone UTF-16 surrogates), Locale/ROOT case folding (Turkish-I test PASS), rejects BigDecimal everywhere, blocks VoucherRef/Closure forging via defrecord checks, and enforces dynamic call-depth + fuel + byte limits (Never 5 total termination).
 15. RUNTIME PROBE & TEST BAR   : PASS — All three namespaces load cleanly and run end-to-end with 0 failures: eval15 (20/20 checks), adversarial_test (7 tests, 108 assertions, 9 test.check generative runs incl. 3 RED falsifications caught on trial 1 + compiled-backend AST-cost equivalence + opaque-record forging RED/GREEN + inbox part-seq leak RED/GREEN), rama_ipc_probe (8/8 real 4-task Rama 1.6.0 IPC probes incl. RED RocksDBWrapper & live A4 stale-perm falsifications).

OVERALL: READY-TO-CODE (for Waist-1 Floor + W2.7 Rama/Electric milestone; subject to Sid's confirmation of §2.2 + Calls 1–7)

RESIDUAL RISKS (acknowledged, deferred):
  1. Multi-node microbatch commit skew window: during `:base` microbatch commit across physical nodes, two tasks do not flip atomically at the exact same instant (src-store README L388-394). Mitigated by gate-stamped monotonic `base-point` per lane (`$$lane-meta :last-base-point`); full multi-node Jepsen/chaos probe belongs to the production cluster slice.
  2. Production `$$lane-index-buckets` flat-key optimization & bounded proxy window (`:max-amt` + cursor pagination): probe used nested `{Keyword -> GroupKey -> EntryKey}` with `(sorted-map-range "" "\uFFFF")`; production milestone should flatten top-level key to `"<lane>|<part>|<index-id>|<group-key>"` (saving 1 RocksDB seek) and bound proxy window with explicit `:max-amt` + overflow diagnostic (matching src-store `read_path.clj` L413-415).
  3. Real Electric v3 (`v3-alpha-20260519.115706-45`) + Shadow-CLJS WebGPU renderer integration: `adversarial_test.clj` proves the differential `KeyDiff -> O(1) patch -> K-way merge -> clean unmount` state machine in pure Clojure; live browser DOM/WebGPU binding belongs to the `:inland` / `:server-browser` build slice.
  4. Stream-topology failover order under multi-replica replication wait (src-store README L521-541): unchanged Rama 1.6.0 property when `topology.stream.max.executing.per.task` stays at default; mitigated by Line 1 recorded verdicts (`$$lane-line` as rebuild truth rather than re-running gates over raw depots).
```

---

## 4. `electric-docs` Reactive Bridge Contract (`ProxyState -> KeyDiff -> Electric / WebGPU`)

**Resolved Dependency Surface (verified in [deps.edn](file:///mnt/data/projects/Softland/deps.edn#L4-L74)):**
- `com.rpl/rama 1.6.0` — `foreign-proxy`, `KeyDiff`, `KeyRemoveDiff`, `ResyncDiff`, `DestroyedDiff`, `UngracefulTerminationDiff`, `close!`.
- `missionary/missionary b.46` — continuous/discrete flow subscription & cancellation backbone.
- `com.hyperfiddle/electric v3-alpha-20260519.115706-45` (`:inland` / `:server-browser` aliases) — reactive composition, client/server placement, and branch lifetime (`e/on-unmount`).

**Contract Boundaries (Respecting All `electric-docs` Distinctions):**

1. **Identity Separation (No Conflating Sequence Position with GPU Handles):**
   - **Entity identity** is the stable `EntryKey` inside a `GroupKey` bucket (`"q1"`, `"c3"`).
   - **GPU handle identity** (`handle-id`) maps 1-to-1 to visible `(Bucket, EntryKey)` occurrences.
   - A Rama `KeyDiff` (`[:key-put k]`) on an already-mounted `EntryKey` MUST update the existing GPU handle **in-place** (zero re-allocation, zero destroy+create flicker). Only a newly visible `EntryKey` allocates a handle; only `KeyRemoveDiff` (`[:key-remove k]`) or overlay `Hide` frees a handle.
   - *Verified in [adversarial_test.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-8e06cbae/proto/adversarial_test.clj#L1244-L1282):* editing 1 entity in a 500-entity scene touches **1** entity (`last-touched = 1`, `allocs` unchanged at 500), whereas naive `diff-by` full-collection rescan touches all **500** entities (RED).

2. **Direct `ProxyState` `KeyDiff` Ingestion vs. `e/diff-by` Full Rescans:**
   - As `electric-docs` notes, `e/diff-by` turns a collection into an `incseq` table via sequence positions and permutations, and a keyed occurrence alone does not prove the producer avoided an O(N) rescan.
   - Therefore, the server-side Missionary flow wrapping Rama's `foreign-proxy` MUST translate `KeyDiff` / `KeyRemoveDiff` directly into keyed entity deltas (`[:put k row]` / `[:remove k]`) and ONLY fall back to full reconciliation on `ResyncDiff`.
   - Bucket isolation proven on live Rama 1.6.0 IPC (`rama_ipc_probe.clj` probe `(c0)`): writes to bucket `[:by-kind :question]` produce **0** callbacks on a proxy watching `[:by-kind :claim]`.

3. **K-Way Overlay Merge (`Value | Hide | Inherit`) Before Presentation Realization:**
   - A reader's stack of `K` lanes (`[:sid :group :base]`) opens at most `K` bucket proxies (using the local task's `:base` replica for `:base` with zero cross-task fan-out).
   - On any single-lane `KeyDiff` for `entity-id`, the K-way resolver inspects **only `entity-id`** across the `K` local slot maps (O(K), independent of N):
     - Shadowed upstream edit (e.g., `:base` edits `:e10` while `:sid` holds `:value`) -> **0** GPU updates (`last-touched = 0`).
     - `:hide` at an overriding lane -> immediate GPU handle disposal (`frees + 1`).
     - `:inherit` (`Un-override`) -> immediate recovery of the next upstream `:value` and GPU handle allocation.

4. **`perm-epoch` Revocation Fence Ahead of Electric/WebGPU:**
   - Every bucket row carries `(part, perm-epoch)` stamped atomically by `streaming-lane-gate`.
   - The server-side bridge pairs the bucket `foreign-proxy` with the reader's `$$part-perms` `foreign-proxy` and buffers/drops any `KeyDiff` whose `write-perm-epoch != confirmed-perm-epoch` or where `allowed? = false` BEFORE emitting into the Missionary/Electric flow.
   - Proven across 200/200 generative out-of-order schedules (`adversarial_test.clj` Group D: closes A3, A4, A4-bis while naive dual-proxy fails RED on trial 1) AND on live Rama 1.6.0 IPC (`rama_ipc_probe.clj` probe `(c)`: directly on live `c-secret` row `:perm-epoch 3`, stale `{:perm-epoch 2 :allowed? true}` LEAKS under naive check and BLOCKS under `perm-epoch` check).

5. **Clean Reactive Lifetime & Cancellation (`e/on-unmount` / Missionary Cancellation):**
   - Opening a `ProxyState` is owned by a Missionary resource/flow whose cancellation hook (invoked on branch unmount, session close, or mid-acquisition cancellation) unconditionally calls `(rama/close! proxy)` on every underlying Rama `ProxyState` and frees every owned GPU handle.
   - `UngracefulTerminationDiff` (10 errors in 120s per `rama-pitfalls §8`) or `DestroyedDiff` tears down the branch cleanly and surfaces a typed disconnected status rather than silently showing stale accepted truth.
   - *Verified in [adversarial_test.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-8e06cbae/proto/adversarial_test.clj#L1277-L1282) (`open-proxies = 0`, `allocs == frees`) and [rama_ipc_probe.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-8e06cbae/proto/rama_ipc_probe.clj#L832-L833).*

---

## 5. Exact Runnable Commands & Captured Verification Output

All commands run from repo root `/mnt/data/projects/Softland` with zero edits to `deps.edn` or any tracked file.

### 5.1 `eval15` Self-Check (20/20 Passed)

```bash
cd /mnt/data/projects/Softland && clojure -Sdeps '{:paths ["proofs/gemini/swarm-8e06cbae/proto"] :deps {org.clojure/clojure {:mvn/version "1.12.4"} org.clojure/data.json {:mvn/version "2.4.0"}}}' -M -m eval15
```

Captured stdout (exit code `0`):
```text
PASS - Bundle :w2-1 compiled & verified
PASS - Bundle :w2-2 compiled & verified
PASS - Bundle :w2-5 compiled & verified
PASS - Bundle :w2-7 compiled & verified
PASS - Mode soundness: :validator rejects :prim/read-lane-part
PASS - Mode soundness: :fold rejects :prim/read-lane-part
PASS - No BigDecimal in AST literals
PASS - JDK Ed25519 + SHA-256 + Locale/ROOT in eval15
PASS - W2.1 Self-Knowledge execution
PASS - W2.2 Hide stops upstream lookup
PASS - W2.2 K-deep Inherit resolves from :base
PASS - W2.2 Un-override (Inherit) recovers :base value
PASS - W2.2 Cycle emits explicit CycleDiagnostic
PASS - W2.5 Bucket-1 recipe match
PASS - W2.5 Bucket-3 honest needs-code claim
PASS - W2.5 Bucket-3 falsified by pure Waist-2 bundle
PASS - W2.5 Edition-Announcement auto-wake on deployed primitive
PASS - W2.7 Q/C/E/S fold materializes buckets
PASS - W2.7 Over-budget fold returns :out-of-fuel cleanly (index marked stale, act stays Taken)
PASS - W2.3 Promotion re-anchors dep + strips nested VoucherRef + preserves clean TOCTOU digest
eval15 self-check complete: 20/20 passed
```

### 5.2 `adversarial_test` Generative + Red-Falsification Suite (7 Tests, 108 Assertions, 0 Failures)

```bash
cd /mnt/data/projects/Softland && clojure -Sdeps '{:paths ["proofs/gemini/swarm-8e06cbae/proto"] :deps {org.clojure/clojure {:mvn/version "1.12.4"} org.clojure/test.check {:mvn/version "1.1.1"} org.clojure/data.json {:mvn/version "2.4.0"}}}' -M -m adversarial-test
```

Captured stdout (exit code `0`):
```text
Testing adversarial-test
  [GREEN test.check] canonical-compare total order + canonical-encode injectivity -> pass?=true (150/150 trials)
  [RED falsification] naive dual-proxy must leak post-revoke / ABA secrets under out-of-order delivery -> pass?=false (falsified on trial 1, shrunk=true)
  [GREEN test.check] perm-epoch gating leaks zero unauthorized rows across all interleavings -> pass?=true (200/200 trials)
  [GREEN test.check] 1 owner alone (even with 3 keys) cannot close or reduce n>=2 lane across arbitrary act sequences -> pass?=true (100/100 trials)
  [GREEN test.check] minority (< k) coalition cannot stuff owners or close lane across arbitrary act sequences -> pass?=true (100/100 trials)
  [RED falsification] uncoordinated watchers exceed budget B on cyclic/fan-out graphs -> pass?=false (falsified on trial 1, shrunk=true)
  [RED falsification] rolling-window budget refill blows past B / fails to terminate on cyclic graphs -> pass?=false (falsified on trial 1, shrunk=true)
  [GREEN test.check] single-splitter WakeToken guarantees termination, acts <= B, replay idempotence, and 0 wakeup-taint leaks -> pass?=true (200/200 trials)
  [GREEN test.check] Line 4 non-interference across secret writes, S33 refusals, B8 admissions, secret Bob inbox writes, hidden pointers, and write-without-see inbox -> pass?=true (150/150 trials)

Ran 7 tests containing 108 assertions.
0 failures, 0 errors.
adversarial-test summary: 7 tests, 108 assertions passed, 0 fail, 0 error
```

### 5.3 `rama_ipc_probe` Live 4-Task Rama 1.6.0 IPC Probe (8/8 Probes Passed)

```bash
cd /mnt/data/projects/Softland && clojure -Sdeps '{:paths ["proofs/gemini/swarm-8e06cbae/proto"] :deps {org.clojure/clojure {:mvn/version "1.12.4"} org.clojure/data.json {:mvn/version "2.4.0"} com.rpl/rama {:mvn/version "1.6.0"}}}' -J-Xss16m -J-Xmx4g -M -m rama-ipc-probe
```

Captured stdout (exit code `0`; note: Rama worker logs one expected `Encoder exception ... RocksDBWrapper` trace during the deliberate `(a0)` RED falsification probe):
```text
PASS - (b) :base |all replicated {:policy-point 1} to ALL tasks & B8 :admission did NOT bump policy-point => {:sampled-replicas 24, :unique-replicas #{{:policy-point 1, :active-policy {"oidc-v1" :active}}}, :base-admission-isolated? true}
PASS - (a0) RED falsification (Rama 1.6.0): bare keypath on {:subindex? true} map fails without sorted-map-range => {:error-caught true}
PASS - (a) Atomic 1-event write + B3 monotonic base-point=1 + S33 non-gapping & unauthorized part-seq=-1 => {:ans {:verdict :taken, :reason :ok, :part-seq 1, :base-point 1, :digest "dd1"}, :ref-ans {:verdict :refused, :reason :no-standing, :part-seq -1, :base-point 1, :digest "dr1"}, :meta {:last-stamp 3, :last-base-point 1, :closed? false}, :bucket-keys ("q1")}
PASS - (a2) Guarded stale-on-overbudget: cursor pinned to lane-stamp=3 across 2nd act & live writes skipped while :stale => {:index-status {:status :stale, :backfill-cursor 3, :stale-reason :out-of-fuel, :entries-indexed 0, :chunk-writes 0}, :bucket-c-keys ("c1")}
PASS - (d) Same-topology bounded-chunk backfill recovered stale :discourse -> :live (c2 & c2b materialized, chunk-writes=1) => {:backfill-status {:status :live, :backfill-cursor 5, :stale-reason :none, :entries-indexed 2, :chunk-writes 1}, :recovered-claims ("c1" "c2" "c2b")}
PASS - (c0) Bucket isolation: write to [:by-kind :question] emits 0 callbacks on [:by-kind :claim] proxy => {:diffs-before 2, :diffs-after 2}
PASS - (c) foreign-proxy KeyDiff/KeyRemoveDiff + perm-epoch A4 gate (RED naive leaks on stale perm=2 vs GREEN epoch gate blocks 3!=2) => {:diffs [[:resync] [[:key-put "c3"]] [[:key-remove "c3"]] [[:key-put "c-secret"]]], :gated-delivered-keys #{"c3"}, :live-secret-perm-epoch 3, :stale-perm-naive-leaks? true, :stale-perm-epoch-gate-allows? false}
PASS - (e) Sticky terminal state: closed lane writes DURABLE :refused :lane-closed answer (part-seq=-1) without reopening => {:close-ans {:verdict :taken, :reason :closed, :part-seq 6, :base-point 1, :digest "dclose1"}, :post-ans {:verdict :refused, :reason :lane-closed, :part-seq -1, :base-point 1, :digest "dpostclose"}, :post-terminal-fact nil, :meta-after {:last-stamp 12, :last-base-point 1, :closed? true}}
rama-ipc-probe summary: 8/8 probes passed
```
