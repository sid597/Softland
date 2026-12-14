# 05 — Derived Engineering Specification: Softland Waist 1 & Day-1 Waist 2

rev: 2
depends_on_rev: 1

This document specifies the complete, implementation-ready engineering contract for **Waist 1** (the minimal compiled Clojure + Rama redeployment core) and **Waist 2** (the Day-1 `:base` living medium and protocols `W2.1–W2.8` stored as mutable data and 15-node code-as-data bundles on top of Waist 1). It incorporates every falsification repair (`A0.1–A3.5`) and required core hook (`H1–H7`) uncovered by the cold two-sided audit, while keeping Sid's open decisions (`What Must Never Be` §2.2 and Calls 1–7) explicitly parameterized rather than silently settled.

---

## 0 · Plain Word Key, Inlined Provenance Key, & End-to-End Dataflow

### 0.1 Plain Word Key
- **`layer`**: Sid's product word for *a group of acts of any size* (never hijacked for a single storage table or partition).
- **`lane`**: A container people inhabit, own, and build on (`:base`, `:person.sid`, `:group.research`). One lane hashes to one Rama partition and owns one total ordering log (`line`).
- **`part`**: A named visibility slice inside a lane (`:private`, `:export`, `:inbox`, or any open ID value such as `[:thread ask-uuid]` or `:room-epoch-2`) where everyone currently holding `:see` sees the exact same contiguous facts `[1 .. head-part-seq]`.
- **`line`**: A lane's append-only judged ordering record (`Taken` and `Refused` acts).
- **`release`**: An authorized human/owner grant permitting specific content-addressed pure code (`via-code`) to read specified hidden parts (`from-parts`) and emit a derived answer, verdict, or sanitized outbound network request to a narrower/external sink (`to-sink`).
- **`voucher`**: A first-class tagged capability token `[:waist1/voucher ...]` carried inside ordinary values, attenuated from a standing permission on a target lane, and verified, spent, or ended **locally on the target lane** with zero cross-line mutable lookups.
- **`base-point`**: A node `[base-genesis-id, base-stamp]` in `:base`'s causal partial order naming the exact cluster-binding policy (`A6`: active sign-in verifiers and deployment ceilings) under which an act was judged.
- **`rev-seq`**: A per-part monotonic integer incremented atomically in the gate event whenever any permission or clearance on `(lane, part)` is revoked or narrowed, gating live `foreign-proxy` streams against post-revoke push leaks.

### 0.2 Inlined Provenance Rule Key (Zero External Lookup Required)
- **`A5` (Upward-ending loan ban):** *"Nothing that is lent can be used to end what it is lent from."* (And separately in `src-store` history, rules-edition marking on recorded acts so gate rules can evolve without invalidating historical logs.)
- **`A6` (Cluster-binding `:base` rules):** *"The one exception: what the software decides by (a sign-in way, a limit) reaches everyone."*
- **`A7` (Recorded verdicts stand):** Past acts whose verdicts are recorded on a judged line are never retroactively re-judged when a new evaluator edition, cost table, or domain validator deploys; rebuilding state folds `Taken` acts directly.
- **`B3` (Monotonic causal `base-point`):** Every judged act records a `base-point` that never moves backward in `:base`'s causal partial order (kept strictly separate from a lane's voluntary shared-ground channel/digest pin).
- **`B8` (Scoped scarce admission & session-grant lifecycle):** Scarce single-use admission tokens (e.g., 1-use invites) are spent once on `:base`'s line inside `:base/admission` so only readers of `:base/admission` learn who joined; lent session/run permissions remain strictly bounded by live session/verifier validity and never outlive revocation or sub-lend unchecked to foreign agents.
- **`S33` (Recorded raisable refusals):** A `Refused` act changes zero domain state or permissions, does not gap visible per-part numbering for unauthorized readers, and stays on the record with a gate-sealed refusal receipt so its sender can raise it in an ask to the target or upstream lane.
- **`S72` (Intentional personal lane closure):** *"A person's own lane is closed for good only on purpose. Closing it stays a choice she can make"* (and `:base` can never be closed).
- **`S73` (Multi-owner anti-coup floor — Open Call 4):** *"One owner alone cannot close a lane for good against its other owners, or hand it away from them"* — requiring any co-owner addition, removal, threshold change, or closure when `|owners| >= 2` to be ratified by `threshold_k >= 2` pre-existing distinct owners.
- **`X51` (No central lane registry):** Uncounted lane births and ordinary lane acts never wait on `:base`'s queue or register private lane existence in a global `:base` directory.

### 0.3 End-to-End Waist-1 & Waist-2 Architecture Diagram

```text
  Maker / Browser / Agent CLI             Outside World (OIDC, HTTP/APIs, Clock, 120fps/Blobs)
              │                                                   │                     ▲
   (1) Pre-append Edge Guard                                      │ Operator-sealed     │ Committed-Intent
       • UTF-16 surrogate check                                   │ boundary obs        │ Executor (taint=∅
       • BigDec/BigInt bit/scale cap (<1ms)                       ▼                     │ requires Release!)
       • Frame byte ceiling & envelope                            │                     │
              │                                                   │                     │
              ▼                                                   ▼                     │
  ┌─────────────────────────────────────────────────────────────────────────────────────┴──────────┐
  │ RAMA MODULE: Store                                                                             │
  │                                                                                                │
  │  *microbatch-depot (hash-by :lane; :base)         *streaming-depot (hash-by :lane; all others) │
  │         │                                                     │                                │
  │         ▼                                                     ▼                                │
  │  [microbatch-gate]                                     [streaming-gate] (1 task, 1 event)      │
  │   • Evaluates :base acts in Eval15                      • local-select> $$base-policy-head     │
  │   • |all replicates $$base-policy-head & $$base-cas     • Checks sigs, auth-verifier, quorum   │
  │                                                         • Checks CAS (:see req), quotas, taint │
  │                                                         • Runs Eval15 validators & index steps │
  │                                                         • Atomically writes colocated PStates: │
  │                                                           $$answers, $$line, $$part-log,       │
  │                                                           $$part-facts, $$index-meta,          │
  │                                                           $$index-buckets (with rev-seq)       │
  └───────────────────────────────────────────────────────────────┬────────────────────────────────┘
                                                                  │
                    foreign-proxy [(keypath lane [part idx] bkt)] │ (bounded BucketPage <= 64 items)
                                                                  ▼
  ┌────────────────────────────────────────────────────────────────────────────────────────────────┐
  │ e/server (JVM Reactive Seam — ZERO middle-tier data cache)                                     │
  │  • Holds BucketPage diffs if page.rev-seq > verified-rev-seq until lane-rights re-verifies     │
  │  • Diffs BucketPage.items by EntryKey -> emits {EntryKey -> [:upsert val] | [:remove]}         │
  └───────────────────────────────────────────────────────────────┬────────────────────────────────┘
                                                                  │ WebSocket reactive flow
                                                                  ▼
  ┌────────────────────────────────────────────────────────────────────────────────────────────────┐
  │ e/client -> Softland WebGPU Renderer & Sibling Physical Seams (capability-ticketed blobs/120Hz)│
  └────────────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## §1 · Waist-1 Value Domain, Canonical Encoding, & Edge Hygiene

### 1.1 Closed Total `Value` Grammar (Incorporating Hooks `H2` & `H6`)
Waist 1 enforces a total, canonical `Value` type across all facts, code-as-data ASTs, and index entries:

| Tag Byte | Variant | Constraints & Canonical Normalization |
| :---: | :--- | :--- |
| `0x00` | `Nil` | Singleton `nil`. |
| `0x01` | `Bool` | `false` (`0x00`) or `true` (`0x01`). |
| `0x02` | `Int64` | Signed 64-bit two's-complement integer (big-endian). |
| `0x03` | `Float64` | Finite IEEE-754 double (`NaN`, `+Inf`, `-Inf` **rejected**; `-0.0` normalized to `+0.0`). |
| `0x04` | `BigInt` | Two's-complement bit-length **`<= 4,096` bits** (`<= 512` bytes); fits-in-`Int64` normalized or tagged distinctly with exact byte length. |
| `0x05` | `BigDec` | `(unscaled: BigInt, scale: Int32)` with `bitLength(unscaled) <= 4,096` and **`|scale| <= 1,024`**, normalized by stripping trailing base-10 fractional/exponent zeros in `O(<= 1,234 digits)` (`< 50 µs`, permanently closing `main`'s 47s `65,533`-zero `BigDecimal` task-thread stall). |
| `0x06` | `String` | Well-formed UTF-16 / UTF-8 (`well-formed-string?`: zero unpaired surrogates `U+D800..U+DFFF`), `<= max-value-bytes` (`64 KiB` default). |
| `0x07` | `Keyword` | Namespace + name UTF-8 strings, no unpaired surrogates. When used as an **ID** (`Id`: lane, part, entity, key, principal), holds no UTF-16 code unit `>= U+D800` so Java UTF-16 and UTF-8 lexicographic range orders coincide. |
| `0x08` | `Symbol` | Namespace + name UTF-8 strings, no unpaired surrogates (**Hook `H2`**, enabling direct Clojure S-expression code-as-data). |
| `0x09` | `UUID` | 128-bit big-endian `(msb, lsb)`. |
| `0x0A` | `Bytes` | Raw immutable byte slice `<= 64 KiB` (larger binaries live in Sibling Physical Seams referenced by witness maps). |
| `0x10` | `Vec` | Ordered vector `[v_0 ... v_{m-1}]`. Carries cached 1-bit `has_vouchers? = OR_i(v_i.has_vouchers?)`. |
| `0x11` | `List` | S-expression list `(v_0 ... v_{m-1})` (**Hook `H2`** for pleasant Clojure quoting `'(let [x 1] (+ x 2))`). Carries `has_vouchers?`. |
| `0x12` | `Set` | Canonical set sorted strictly by canonical `Value` byte order; duplicate elements rejected/deduped at parse. Carries `has_vouchers?`. |
| `0x13` | `Map` | Canonical key-value map sorted strictly by canonical key byte order. Carries `has_vouchers?`. |
| `0x1F` | `Voucher` | First-class capability token `[:waist1/voucher VoucherRecord]` (**Hook `H6`**), always sets `has_vouchers? = true`. |

### 1.2 Prefix-Free Canonical Digest (`:digest/sha256-canon`)
Every `Value` serializes deterministically to `[tag_byte][u32_be_payload_len][payload_bytes...]`. Because every scalar and container carries its explicit tag byte and exact byte length before its children, the encoding is **strictly prefix-free** (impossible for `["ab", "c"]` and `["a", "bc"]` or a map and a vector to collide, and immune to EDN namespaced-map expansion bombs). `digest(v) = "sha256:" || hex(SHA256(canon_bytes(v)))`.

### 1.3 Two-Layer Pre-Reader & Pre-Gate Edge Hygiene (`$rama-pitfalls` #12 & #14, `[R1]`)
1. **Single-Pass Pre-Reader Raw Frame Guard (`scan-raw-edn-safety` before `edn/read-string` and `foreign-append!`, [edge.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe/src/waist_probe/edge.clj#L113-L216)):** Checks `(.length raw) <= max-frame-bytes` in `O(1)`, then in **one single linear pass** (zero upfront `.getBytes`) verifies UTF-16 surrogate pairing, UTF-8 byte ceiling, and aborts any numeric/radix/hex token run (`[0-9A-Za-z.+/_-]` starting with a digit or `[+-]`+digit) exceeding `512` characters at char `~513` (`~0.25–0.31 ms` cold / `~0.01 ms` warm) — blocking **both** `65,533`-zero `BigDecimal` bombs (`10000...M`) **and** `40,000`-char `36rZZZZ...` / `-0xFFFF...N` radix `BigInteger` reader stalls before Clojure's reader ever runs. Also enforces `BigInt`/`BigDec` bounds (`<= 4096` bits, `|scale| <= 1024`), finite floats, and caller signature envelopes.
2. **Gate Defensive Guard (step 0 inside topology, [waist1_module.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe/src/waist_probe/waist1_module.clj#L373-L405)):** Wraps record decoding in total nil/shape/type predicates (`:door-time`, `:witness-base-points`, `:threshold-k`, `:wake`, `:based-on`, `:base-op`) plus fail-safe outer `try/catch` returning `:refused` (`[R7]`) so arbitrary poison records appended directly to `*lane-depot` or `*base-depot` never throw uncaught exceptions into a `:retry-mode :all-after` stream topology.

---

## §2 · The 15-Node Metered Evaluator (`Eval15`) & Host Primitives (`H1–H3`)

### 2.1 Complete 15-Node Tagged AST & Tree-Shape Cost Model
Code-as-data stored in `$$cas[lane]` and `$$base-cas` uses exactly 15 tagged AST forms. Every turn starts with `(fuel_steps, fuel_bytes)` bounded by the lane/edition ceiling (e.g., `50,000` steps and `2 MiB` transient allocation for gate validators/index-steps; `500,000` steps and `16 MiB` for read views/compilers). Exceeding either counter immediately returns `[:fault :out-of-fuel]` or `[:fault :out-of-bytes]` deterministically.

| # | AST Form | Step Cost | Byte Cost | Operational Semantics |
| :-: | :--- | :---: | :---: | :--- |
| 1 | `[:lit val]` | `1` | `0` | Returns literal `val` (shared immutable reference). |
| 2 | `[:var sym-or-idx]` | `1` | `0` | Reads lexical binding `sym-or-idx`; returns `[:fault :unbound-var]` if absent. |
| 3 | `[:let [[k1 e1] ...] body]` | `1 + m` | `32 * m` | Evaluates `e1..em` sequentially, extends lexical env, evaluates `body`. |
| 4 | `[:if c-expr t-expr f-expr]` | `1` | `0` | Evaluates `c-expr`; `false` and `nil` branch to `f-expr`, all other values to `t-expr`. |
| 5 | `[:do [e1 ... em]]` | `1` | `0` | Evaluates `e1..em` in order (`m >= 1`), returning `em`'s value. |
| 6 | `[:fn [p1 ... pk] body]` | `1` | `64 + 16*|env|` | Captures current lexical environment into an **opaque** non-recursive closure (`deftype Closure`, `(map? cl) == false` so `:get`/`:update-coll` can never dump `:lex-env` or forge `:body`, `[R10]`; `arity = k <= 16`). |
| 7 | `[:app fn-expr [a1 ... ak]]` | `2 + k` | `32 * k` | Evaluates `fn-expr` and args, checks closure arity & call-stack depth (`<= 32`), runs closure `body`. |
| 8 | `[:call-digest d [a1 ... ak]]` | `5 + k` | `64 + 32*k` | Resolves bundle `d` from colocated `$$lane-cas[lkey] ∪ $$base-cas`, checks call depth (`<= 32`), invokes `d`'s entry closure. Acyclic by SHA-256 preimage resistance. |
| 9 | `[:fold coll init step-fn cap]` | `2 + iters` | `32 * iters` | Total bounded fold: iterates canonical order of `coll` (`Vec`, `List`, `Set`, `Map`, or `Int` range `0..n-1`) for at most `min(count(coll), cap)` steps, calling `(step-fn acc item)`. Unwraps and halts early on opaque `deftype ReducedBox` (`[:prim :fold/reduced [acc']]`, `[R10]`). |
| 10 | `[:coll kind [e1 ... em]]` | `1 + m` | `64 + 24*m` | Builds `:vec`, `:list`, `:set`, or `:map` (even `m` key/val pairs), propagating `has_vouchers?`. |
| 11 | `[:get coll-expr k-expr dflt]` | `2` | `0` | Looks up `k-expr` in data `Map`/`Vec`/`Set` (rejecting opaque `Closure`/`ReducedBox`; returning `dflt` on miss). |
| 12 | `[:update-coll op c k v]` | `3` | `128` | Persistent `:assoc`, `:dissoc`, or `:conj` on data `Map`/`Vec`/`Set` (rejecting `Closure`/`ReducedBox`), recomputing `has_vouchers?`. |
| 13 | `[:cmp op a-expr b-expr]` | `2` | `0` | `:eq`, `:lt`, `:lte`, or `:type` using exact `Long/compare` and `BigDecimal/.compareTo` (never coercing 64-bit `Long > 2^53` to `double`, preserving exact trichotomy `[R10]`). |
| 14 | `[:prim kw [a1 ... ak]]` | `prim_steps` | `prim_bytes` | Calls pure deterministic zero-I/O host primitive `kw` (§2.2). Unknown `kw` returns `[:fault :unknown-prim]`. |
| 15 | `[:env-read op spec-expr]` | `read_steps` | `read_bytes` | Clearance-gated read (§2.3). Outside `allowed_read_parts`, returns `[:unreadable]` in `1` step with zero leak. |

*Totality Theorem:* Because `[:fn ...]` has no self-reference, `[:call-digest ...]` forms a finite DAG of depth `<= 32`, and `[:fold ...]` executes at most `min(|coll|, cap)` steps under strictly decreasing `fuel_steps`, every `Eval15` execution terminates in `<= initial_fuel_steps` transitions.

*JVM Bytecode Fast Path (Line 6):* Hot bundle digests may compile asynchronously in a background `TaskGlobal` thread to straight-line JVM bytecode that decrements the **exact same** `(fuel_steps, fuel_bytes)` counters at each AST node boundary before performing the operation, guaranteeing bit-for-bit identical results and fuel-exhaustion verdicts across interpreted and compiled tasks.

### 2.2 Published Zero-I/O Host Primitive Manifest (`Hooks H1–H3`)
Every host primitive is a pure function `List<Value> -> [:ok Value] | [:err Keyword]` (never reading clocks, random generators, sockets, or mutable globals):

| Primitive Keyword | Signature | Step Cost (`B` = input bytes) | Purpose |
| :--- | :--- | :---: | :--- |
| `:sys/edition-manifest` | `[] -> Map` | `2` | Returns `{:edition-digest str, :ast-ops set, :primitives map, :ceilings map}` (**Hook `H1`**). |
| `:math/add`, `:sub`, `:mul`, `:quot`, `:rem`, `:bit-and`, `:bit-or`, `:bit-xor` | `[num, num] -> num` | `2 + B/32` | Checked exact arithmetic (returns `[:err :overflow]` or `[:err :div-by-zero]` rather than throwing). |
| `:str/concat`, `:slice`, `:utf8-len`, `:lower-root` | `[str, ...] -> str\|int` | `2 + B/64` | UTF-8/codepoint-safe slicing and `Locale/ROOT` case-folding (`$rama-pitfalls` #14). |
| `:edn/read-bounded` | `[str, max-nodes] -> Value` | `10 + B/16` | Parses pleasant Clojure code-as-data strings into canonical `Value` ASTs (**Hook `H2`**). |
| `:json/parse-bounded` | `[str-or-bytes] -> Value` | `10 + B/16` | Deterministic RFC 8259 JSON parser for OIDC JWT payloads / WebAuthn `clientDataJSON` / sealed API observations. |
| `:bytes/b64url-decode`, `:b64url-encode`, `:utf8-bytes` | `[str\|bytes] -> bytes\|str` | `5 + B/64` | Wire decoding for JWTs, Passkeys, and hashes. |
| `:digest/sha256-canon` | `[Value] -> String` | `20 + B/32` | Prefix-free canonical `Value` SHA-256 (`"sha256:<hex>"`) (**Hook `H3`**). |
| `:crypto/sha256`, `:hmac-sha256` | `[bytes] / [key, bytes] -> bytes` | `20 + B/32` | Raw byte SHA-256 (WebAuthn `rpIdHash` / `clientDataHash`) & salted commitments. |
| `:crypto/ed25519-verify` | `[pub-bytes, msg-bytes, sig-bytes] -> Bool` | `250 + B/64` | Ed25519 signature verification (personal keys, Passkeys, EdDSA OIDC, vouchers). |
| `:crypto/p256-sha256-verify` | `[pub-bytes, msg-bytes, sig-bytes] -> Bool` | `400 + B/64` | ECDSA P-256 / ES256 verification (WebAuthn Passkeys, Apple/Enterprise OIDC). |
| `:crypto/rs256-verify` | `[mod-bytes, exp-bytes, msg-bytes, sig-bytes] -> Bool` | `500 + B/64` | RSASSA-PKCS1-v1_5 SHA-256 (`<= 4096`-bit RSA modulus; Google/Microsoft OIDC JWKS). |
| `:crypto/verify-boundary-seal` | `[domain-kw, payload-val, seal-bytes] -> Bool` | `250 + B/64` | Verifies operator boundary key (`PK_op` or trusted federated epoch key) on challenges, clock ticks, `S33` refusal receipts, and off-turn compute witnesses. |
| `:voucher/has?`, `:inspect`, `:strip` | `[Value] -> Bool \| Vec \| Value` | `1` (`has?`), `1 + visited` | `O(1)` voucher presence test via cached `has_vouchers?`; `:strip` replaces every embedded `[:waist1/voucher ...]` with `nil` in `O(1)` when `has_vouchers? == false` (**Hook `H6`**). |

### 2.3 Clearance-Gated `[:env-read op spec]` & Context Scoping
`[:env-read op spec]` supports five operations, all gated by the evaluation turn's `allowed_read_parts : Set<[LaneId, PartId]>`:
1. `:ctx-input` (`spec = nil`): returns the turn's input argument map (cost `1` step).
2. `:get` (`spec = [lane part entity key]`): if `[lane, part] ∉ allowed_read_parts`, returns `[:unreadable]` (`1` step); otherwise reads `$$part-facts` (`25` steps + returned value byte weight) and returns `[:ok {:op (:value|:hide|:inherit), :val v, :part-seq s}]` (or `[:ok nil]` if never written).
3. `:scan-range` (`spec = [lane part [start-e start-k] [end-e end-k] limit]` with `limit <= 256`): if `[lane, part] ∉ allowed_read_parts`, returns `[:unreadable]`; otherwise performs one RocksDB subindex seek + `<= limit` sequential `Next` steps (`50 + 3 * count` steps + byte weight).
4. `:index-get` (`spec = [lane part index-id bucket-key]`): returns `[:unreadable]` outside `allowed_read_parts`; otherwise returns the bounded `BucketPage` (`<= 64` entries, `40` steps + byte weight).
5. `:part-meta` (`spec = [lane part]`): returns `[:unreadable]` outside `allowed_read_parts`; otherwise returns `{:head-part-seq s, :rev-seq r}`.

**Context-by-Context `allowed_read_parts` Assignment (Enforcing Line 4 & §2.2 #6):**
- **Validator judging incoming act `A` by `who` on `(L, P)`:**
  `allowed_read_parts = (see_clearance_colocated(who, L)) ∪ released_verdict_parts(L, P)`.
  *(Critical consequence: if `who` has only `:append-own` blind write on `(L, :inbox)` without `:see` on `(L, :inbox)`, `[L, :inbox] ∉ allowed_read_parts`! The validator can validate `A`'s payload against `:base/:export` and `L/:export` schemas, and **cannot** peek at other users' items in `(L, :inbox)` unless `L`'s owner explicitly attached a `:verdict-of :inbox` `Release`!)*
- **Incremental Index Fold (`W2.7`) on `(L, P)`:**
  `allowed_read_parts = {[L, P]} ∪ public_anyone_parts(:base)`. Thus every entry produced in `$$index-buckets[L, [P, idx]]` depends solely on `[L, P]` and public `:base`, inheriting uniform clearance `[L, P]`.
- **Read Query / `W2.2` Overlay View by `asker`:**
  `allowed_read_parts = see_clearance(asker)` across the queried lanes (`{:allow-yield? true}` on large multi-range view queries).

---

## §3 · Act Envelope, Multi-Part Projection, Read Slice, `Release`, Vouchers, & Quiescence

### 3.1 Act Envelope & Duplicate-ID Replay / Conflict Rules
Every arrived request at a gate has 8 validated fields (plus door-stamped `:act-id [lane uuid]` and `:door-time Long`):

```clojure
{:version   2
 :who       :person.<id> | :agent.<id> | :run.<id>
 :signers   {principal-id {:alg :ed25519|:p256, :pub bytes, :sig bytes, :nonce Long}, ...}
 :lane      lane-id
 :under     nil | perm-uuid | [:waist1/voucher {...}]
 :releases  [release-uuid ...]           ;; optional standing release IDs invoked by this act
 :based-on  [[part-id e k expected-part-seq-or-nil] ...] ;; optional CAS guards
 :wake      nil | {:from [w-lane w-part w-part-seq watch-id]
                   :hop-depth Int        ;; 1 .. 8
                   :cascade-budget Int}  ;; 0 .. 64 (intra-principal split)
 :facts     [{:part part-id, :e entity-id, :k key-id, :op (:value | :hide | :inherit), :v Value} ...]}
```

**Idempotency & Conflict Rule (`$rama-pitfalls` #13):**
`act-digest` is `:digest/sha256-canon` over the 8-field act map (excluding `:door-time`). Before running any check, the gate looks up `$$answers[lane, act-uuid]`:
- If present with `stored.act-digest == arrived.act-digest`: no-op replay (writes zero rows; returns the stored caller-filtered answer).
- If present with `stored.act-digest != arrived.act-digest`: returns `[:conflict-act-id]` immediately without overwriting `$$answers` or `$$line`.

### 3.2 Multi-Part Projection, Non-Gapping `part-seq`, & Blind `:append-own` (`Hook H4`)
1. **Strict Gate Check Order (Zero Pre-Standing Oracle Leaks):**
   For every distinct `part-id` touched by `:facts` or `:based-on`:
   - **Step A (Standing first):** Verify `:who` (and `:signers`, plus `:auth-verifier` unrevoked at `new_base_point`!) holds standing permission on `(lane, part-id)`:
     - `:write` allows full `:facts` mutations on `part-id`;
     - `:append-own` allows writes **only** where `entity-id == [:own root-principal act-uuid sub-key]` and `:op == :value` (blind inbox mode);
     - Any `:based-on` CAS entry on `part-id` **additionally requires `:see` on `(lane, part-id)`** (or an explicit `:verdict-of part-id` `Release`).
     - If standing fails on **any** referenced part, the gate immediately records `Refused` with constant reason `:no-standing` **before** reading any target entity, CAS stamp, or validator!
   - **Step B (Per-root-lender quota):** Trace `:under`'s `:lent-from` chain (`<= 32` hops) to `root_principal`. Check `$$part-quotas[lane, part-id, root_principal]` (strictly isolated per `root_principal` so neither `:run.<id>` Sybil spawning nor other senders' inbox volume affects or leaks to `root_principal`).
   - **Step C (CAS & Validators):** Evaluate `:based-on` checks (only on `:see`-cleared parts) and part validators under `Eval15` (§2.3).
2. **Dual Log Projection (`$$line` vs `$$part-log`):**
   - `$$line[lane, line-seq]` increments `line-seq` (`1, 2, ...`) on **every** non-duplicate judged act (`Taken` or `Refused`), storing `{act-id, verdict, reason, rule-digest, base-point, part-seqs, raw-act}`. `$$line` is readable **only** by full-lane `:owner` / `:audit-line` holders (and multi-part `Refused` acts require refusal-read clearance on *every* part touched by the act).
   - `$$part-log[lane, part-id, part-seq]` increments `part-seq` (`1, 2, ...`) **only when `verdict == :taken` AND `act` wrote `>= 1` fact to `part-id`**. Its stored entry projects **only** `part-id`'s facts (re-indexed `0 .. m_p - 1` locally within `part-id`, eliminating cross-part `fact-id` index gaps!), `part-id`-local `:based-on` stamps (enabling `Call 6b` conflict views!), `:who`, `rule-digest`, `base-point`, and `rev-seq`.
3. **Stamp-Free Sealed `$$answers[lane, act-uuid]`:**
   Stores `{verdict, sanitized-reason, act-digest, rule-digest, base-point, door-time, visible-part-seqs, refusal-seal}` where:
   - `line-seq` is **never** stored in or returned by `$$answers`;
   - `visible-part-seqs` includes `part-id -> part-seq` **only** for parts where `:who` held `:see` at decision time (so both `Refused` probes by strangers and `Taken` blind `:append-own` writes into `:base/inbox` receive `visible-part-seqs = {}`, leaking **zero** hidden activity counts!);
   - On `Refused`, `refusal-seal` is an operator/gate-MACed/signed witness over `[:refusal lane act-id act-digest sanitized-reason rule-digest base-point]` so the sender can prove a genuine refusal when raising an `S33` ask (`W2.5`) without exposing `line-seq`.

### 3.3 Permission Lattice, Transitive Part/Chain Narrowing (`A5`, `[L1]–[L3]`), `#voucher` (`H6`), & `Release`
1. **Rights, Mandatory Non-Owner Chaining, & Transitive Part Intersection (`Never 3`, `A5`, `[L1]`, `[L3]`, `[R2]`, `[R3]`, `[R12]`):**
   - Part rights form a finite bitmask lattice: `#{:see, :append-own, :write, :give}`. (Lane-level `:owner` lives exclusively on the fixed governance record `[:gov :owners]`, §4.1; `:perm/grant` and `:birth` `:initial-perms` reject `:owner`, reject `:system`, and never overwrite an owner's or existing principal's public key `[R2]`, `[R12]`.)
   - Granting to another `:person.<id>` requires `:give` covering the granted rights (plus `:give-public` to grant to `:anyone` or `:anyone-signed-in`; `:anyone` is capped at `#{:see}` and `:anyone-signed-in` at `#{:see, :append-own, :write}`).
   - **Mandatory Non-Owner Sub-Grant Chaining (`[L3]`, `[R3]`):** Whenever an act grants a permission while acting `:under u` (`u != nil` — including 1st-hop non-owner givers and owners acting under a lent token), the gate **forces `:lent-from u`** (`Safe_Never3_NonOwnerGrantMustChainFromActedPerm`, `Safe_Never3_SubGrantUnderLoanRemainsLent`). Only a direct standing lane owner acting with `:under == nil` mints a root `:lent-from nil` grant. Thus non-owner sub-grants can never outlive `u`, escape `A5`, or reset `rootAccountablePrincipal` to multiply `:inbox` quotas!
   - **Transitive Rights & Parts Intersection (`[L1]`):** Lending (`:lent-from parent-uuid`, mandatory for `:agent.<id>` and `:run.<id>`, depth `<= 32`) evaluates **both** effective rights `INTERSECT_{anc ∈ chain(perm)} anc.allows` **and** effective part coverage `INTERSECT_{anc ∈ chain(perm)} anc.parts` (`effectivePermCoversPart`, `Safe_Never3_GrantAndLoanCannotWidenParts` — granting `:all` parts requires every ancestor in the chain to cover `:all`), falls immediately when any ancestor ends or its `:auth-verifier` is revoked, and **can never end, narrow, or mutate `parent-uuid` or any ancestor (`A5`)**.
   - Revoking a permission `P` prunes `P` and its dependent `:lent-from` subtree out of active `$$lane-meta` (`<= 32` active perms) while recording `"p|<uuid>"` tombstones in subindexed `$$lane-consumed` (preventing UUID reuse with zero `$$lane-meta` bloat, `[R9]`) and increments `rev-seq` on every narrowed part.
2. **Zero-Roundtrip Local-Redemption Vouchers (`[:waist1/voucher ...]`):**
   ```clojure
   [:waist1/voucher
     {:voucher-id   uuid
      :target-lane  lane-id
      :target-part  part-id
      :holder       party-id | :bearer
      :allows       #{:see | :append-own | :write} ;; strictly subset of parent, never :owner
      :mode         :once | [:until-tick Long]
      :parent-perm  perm-uuid                      ;; standing permission on target-lane
      :giver        party-id
      :giver-pub    bytes
      :giver-sig    bytes}]                        ;; Ed25519/P-256 sig over canonical fields above
   ```
   - **Redemption on `target-lane` (zero cross-line read):** When presented in `:under` on `target-lane`, `target-lane`'s gate checks locally: (a) `giver-sig` matches `giver`'s key on `parent-perm`, (b) `parent-perm` currently stands on `target-lane` with `allows ⊆ effective_allows(parent-perm)`, (c) `:holder` is `:bearer` or `:who`, (d) `voucher-id ∉ $$spent-vouchers[target-lane]`, and (e) for `:once`, records `voucher-id` in `$$spent-vouchers[target-lane]`; for `[:until-tick T]`, verifies `colocated_clock_tick <= T`. A giver or `target-lane` owner can revoke `voucher-id` early by inserting `voucher-id` into `$$spent-vouchers[target-lane]`.
3. **Explicit `Release`, External Egress `= ∅`, & Draft-Fork `clearance-floor` (`A1.7`, `H6`, `[L2]`, `[L4]`, `[R4]`, `[R5]`, `[R12]`, `[R13]`):**
   - **Human Non-Taint & Granting/Ending `Release`s (`[L2]`, `[L4]`, `[R5]`):** Direct acts signed by a human `:person.<id>` with `:wake == nil` have `turn_taint = ∅`. Granting a `Release` over `from-parts` requires standing lane ownership (with `:under == nil`) **or** an acted permission holding transitive `:see` + `:give` covering **every** `src ∈ from-parts` (`Safe_Never6_GrantReleaseRequiresSourcePartAuthority`) — **and when any `src` carries a foreign `clearance-floor`, even a local lane owner cannot grant a `Release` or clear that floor without an action-bound origin seal** (`Safe_Never6_LocalOwnerCannotReleaseForeignClearanceFloor`, `[R5]`). Ending a `Release` (`.endRelease`, `[L4]`) is authorized for standing lane owners or `release.given-by` and bumps `rev-seq`.
   - **Unspoofable Automated Wakeup & Fail-Closed Run Taint (`[R4]`):**
     - Stateless automated reaction turn (`:wake {:from [wl wp wseq wid] ...}`): **ignores any caller-supplied `:source-public?` flag**, derives publicness solely from colocated `public-part?` / `[:base :export]` / action-bound `:public-seal`, folds `effective-part-floor(wp)` into wakeup taint, checks `[wl wp wseq wid] ∉ $$lane-consumed[lkey]`, marks it consumed, and sets `turn_taint = (∅ if verified_public else {[wl, wp]} ∪ floor(wp)) ∪ parts_read_during_turn`.
     - Stateful agent session (`:run.<id>`): `(:run-taints lane-meta)` updates existing runs in-place and **fails closed (`:run-taint-table-full`)** if a 65th distinct tainted run arrives before prior runs close (`[R4]`).
   - **Sink Check (`Never 6` + External Egress Fix `A1.7`):**
     - Writing to `[lane, part]` requires: for every `[sl, sp] ∈ turn_taint`, either `[sl, sp] == [lane, part]`, or `[sl, sp]` is verified `:anyone`-public, or `effective_part_floor(lane, part) ⊇ {[sl, sp]}`, **or** `:releases` names an active `Release` covering `from-parts ⊇ {[sl, sp]}`, `via-code ∋ current_tool_digest`, and `to-sink == [:part lane part]`.
     - **External-Network Egress Rule:** Any fact written to the reserved external-intent namespace (`:e == [:waist1/net-intent id]`), **even if written inside `:private`**, has effective sink `[:external endpoint]` (clearance `∅`!). If `turn_taint` or `effective_part_floor(lane, part)` is non-empty, the gate **refuses** the external intent (`:tainted-external-egress-needs-release`) unless covered by an authorized `Release` (and origin floor seal if foreign-floored) with `to-sink == [:external endpoint-pattern]`!
     - **Fork `clearance-floor` Across All Parts & Co-Owners (`W2.8`, `[R5]`, `[R12]`, `[R13]`):** Forking sealed outside observations from `[L, :private]` into draft lane `D` sets `lane-clearance-floor = #{[L, :private]}` inherited by **all** parts of `D` (including custom/unborn parts!). `:birth` (`>= init-k` owner sigs, sanitized `:initial-perms`) and `:gov/add-owner` refuse un-attested co-owners or public grants on floored lanes unless accompanied by an action-bound `:floor-grant-seal` (`:floor-cleared-owners`), while `lane-rights` grants `:allowed? true` to floor-attested holders (`[R13]`).

### 3.4 Split Cascade Budgets vs. Subscriber Watch Quotas (`Hook H6` — `S4` Quiescence at `N = 10,000`)
To guarantee finite quiescence (`S4`) **without** letting `> 64` watchers on `:base/:stable` starve each other (or letting 1 hostile user register 64 dummy watches to DoS `:base` broadcasts):
1. **Intra-Principal Sub-Task Fan-Out (`cascade-budget`):** Each human/external act starts with `cascade_budget = B_0` (`<= 64`, `0` = manual-only) and `hop_depth = 0`. When an agent explicitly spawns `m` child sub-task acts under the **same** root principal, `sum_{i=1}^m child_budget_i <= parent_budget - 1`.
2. **Cross-Lane Subscription Watches (`watch-quota` + `hop-depth`):** When a mutation on `[wl, wp]` at `hop_depth = d < 8` wakes `N` independent subscribers across lanes:
   - Each subscriber `S_j` wakes at `hop_depth = d + 1` (hard-stopped at `H_max = 8`),
   - Draws `1` token from **`S_j`'s own lane/principal rolling-window `watch_quota`** (`<= Q_epoch`, e.g. `64` reactive turns per operator clock-tick epoch — consuming **zero** tokens from `[wl, wp]`'s publisher or other subscribers!), and
   - Receives `child_cascade_budget = min(16, S_j.remaining_epoch_quota)` for local sub-steps.
3. *Per-Epoch Quiescence Proof:* Within any operator clock-tick epoch, every principal `p` has finite `Q_epoch(p)` tokens and every intra-principal branch strictly decreases `cascade_budget`, so total automated transitions across all `N` lanes before quiescence is bounded by `64 * sum_p Q_epoch(p) < ∞` while all `N = 10,000` watchers on `:base/:stable` wake independently in `1` hop.

---

## §4 · Closed Fixed Governance Path (`Hook H7`) & Causal `base-point` DAG (`B3`)

### 4.1 Declarative `threshold_k` Governance Record in Reserved Room
Governance acts (`:e == :waist1/governance`) execute purely in Waist-1 compiled code inside reserved byte/step room that no user validator, `:base` datum, or inbox traffic can block or intercept:

```clojure
{:owners              {principal-id {:kind (:core-key | :group-snapshot)
                                     :keys #{pub-bytes ...}          ;; or {:group-lane L :epoch e :threshold gk :keys ...}
                                     :added-at-line-seq Long}}
 :threshold-k         Int            ;; invariant: 1 <= threshold-k <= count(owners)
 :enforce-s73?        Bool           ;; Call 4 parameter: if true & count(owners) >= 2, threshold-k >= 2
 :closable?           Bool           ;; false for :base; true for user/group lanes (S72)
 :closed?             Bool           ;; sticky terminal state ($rama-pitfalls #13)
 :inactivity-fallback nil | {:after-ticks Long, :fallback-k Int}     ;; invariant: fallback-k >= (2 if S73 & rem>=2 else 1)
 :liveness-challenges {principal-id {:challenged-at-tick Long}}
 :pending-proposals   {prop-digest {:action GovAction, :ratified-by #{principal-id ...}, :expires-tick Long}}}
```

**Anti-Coup Quorum Closure Rules (`A1.3`, `A1.8`):**
1. **Every owner-set or threshold mutation** — **(a) adding an owner**, **(b) removing/demoting an owner**, **(c) changing `:threshold-k` or `:inactivity-fallback`**, **(d) updating a witnessed `:group-snapshot`**, or **(e) closing the lane (`:closed? true`)** — requires ratification by **`>= threshold_k` distinct pre-existing standing owners** (owners already in `:owners` *before* the proposal; newly added owners in the same proposal never count toward ratifying their own addition!).
2. Ratification succeeds either in **one multi-signed act** (`count(valid_preexisting_owner_sigs) >= threshold_k`) or across **sequential single-owner ratification acts** in `:pending-proposals` (bounded to `<= 16` active proposals, evicted by expiry tick).
3. **No Dead-End Governance (`Never 4`):** Any transition leaving `closed? == false` with `count(owners') == 0` or `threshold_k' < 1` or `threshold_k' > count(owners')` (or `enforce_s73? && count(owners') >= 2 && threshold_k' < 2`) is **refused**. `:base` forces `closable? == false` permanently.
4. **Liveness-Challenged Clock-Inactivity Fallback:** An owner `O_i` can only be excluded under `:inactivity-fallback` after (i) a standing co-owner records an on-line liveness challenge for `O_i` at operator tick `T_0` in reserved governance room, and (ii) at tick `T_1 >= T_0 + after_ticks`, no heartbeat or act signed by `O_i`'s core key has arrived on the lane (which user validators/quotas can never block because heartbeats take the reserved governance path!).

### 4.2 Causal Partial-Order `base-point` DAG, Skew Guard, & Verifier Revocation
1. **`base-point` Shape (`A1.6`, `H7`):** `BasePoint = {:genesis-id UUID, :stamp Long, :ancestors Map<UUID, Long>}`.
   - Partial order `p1 <= p2` holds iff `(p1.genesis-id == p2.genesis-id && p1.stamp <= p2.stamp)` **or** `p2.ancestors.get(p1.genesis-id) >= Some(p1.stamp)`, **and** for every `(g, s)` in `p1.ancestors`, `effective_stamp(p2, g) >= s`.
   - When two deployments `Alpha` and `Beta` merge, `:base_alpha` commits an explicit merge-join governance act adding `(G_beta -> head_stamp_beta)` into `:base_alpha`'s `:ancestors` map (alongside trusted federated operator key epoch `[PK_op_beta, up_to_stamp]`), making `p_alpha_merged >= p_beta` cleanly without integer stamp collisions!
2. **Colocated Gate Stamping & Cross-Task Skew Guard (`A3.2`, `A3.4`):**
   - `microbatch_gate` replicates `$$base-policy-head` (`{:base-point p, :active-verifiers Map<Digest, VerifierMeta>, :cluster-ceilings Map, :trusted-op-keys Map}`) via `|all` to every task in the same microbatch commit as `$$base-cas` and `:base`'s `$$part-facts`.
   - On `streaming_gate` (Task `T_k`), for an incoming act on lane `L` citing cross-line act witnesses `{w_1 ... w_r}`:
     - Let `p_local = local-select>($$base-policy-head)` on `T_k`.
     - Verify `L.prev_base_point <= p_local` (always true on `T_k`).
     - **Skew Check:** If any cited witness `w_i` has `NOT (w_i.base_point <= p_local)` (because `w_i`'s task committed `:base` microbatch `p` up to `3.4s` before `T_k`!), the gate returns transient refusal `:base-point-not-yet-replicated` without recording a permanent payload refusal, instructing the door/client to retry once `T_k` commits `p`.
     - Otherwise, the gate stamps `act.base_point = p_local` and updates `L.prev_base_point = p_local`.
3. **Session / Run `auth-verifier` Revocation Binding (`A1.4`):**
   - Any session/run permission minted via a `:base` sign-in verifier `D` (`W2.4`) stores `:auth-verifier D` on the permission row (core-key grants store `:auth-verifier :core-key`).
   - On **every** act and **every** `lane-rights` read/re-verification check on Task `T_k`, if `perm.auth-verifier != :core-key` and `perm.auth-verifier ∉ p_local.active-verifiers`, the permission evaluates as **revoked** immediately!

---

## §5 · Rama Module Inventory, Subindexed PStates, Electric/WebGPU Seam, & Sibling Seams

### 5.1 Complete `$rama-pitfalls` Module Inventory (`Store`)

- **Depots (2):**
  1. `*microbatch-depot`: `(hash-by :lane)` — receives acts for `:base` (and any opted-in high-fanout broadcast lane). Appended with `:append-ack`; caller polls `door-answer` query on `:base`'s task for decision confirmation.
  2. `*streaming-depot`: `(hash-by :lane)` — receives acts for all streaming user/group/draft lanes. Appended with `:ack` for interactive writes (single-event colocated completion!) or `:append-ack` for high-rate observation streams.
- **Topologies (3 — strict single-owner PState rule, `$rama-pitfalls` #3):**
  1. `microbatch-gate` (microbatch ETL over `*microbatch-depot`): single owner of `$$mb-answers`, `$$mb-line`, `$$mb-part-log`, `$$mb-part-facts`, `$$mb-permissions`, `$$mb-governance`, `$$mb-cas`, `$$mb-index-meta`, `$$mb-index-buckets`, and `|all`-replicated `$$base-policy-head` + `$$base-cas`.
  2. `streaming-gate` (stream ETL over `*streaming-depot`, **zero partitioner hops inside event**, 1 act = 1 atomic task event): single owner of `$$st-answers`, `$$st-line`, `$$st-part-log`, `$$st-part-facts`, `$$st-permissions`, `$$st-governance`, `$$st-spent-vouchers`, `$$st-consumed-watches`, `$$st-run-taint`, `$$st-part-quotas`, `$$st-cas`, `$$st-index-meta`, `$$st-index-buckets`. Reads `$$base-policy-head` and `$$base-cas` via same-task `local-select>`.
  3. Query topologies (`door-answer`, `lane-rights`, `overlay-query`): read-only, colocated on `lane`'s task (`overlay-query` uses bounded `K <= 16` hops with `{:allow-yield? true}` on range scans).
- **External Actors (Back-Arrow Committed-Intent Pattern, `$rama-pitfalls` #2, #4, #11):**
  - `NetIntentWorker`, `OffTurnComputeWorker`, and `IndexBackfillDriver` never mutate PStates directly and are never spawned inline inside gate topologies. Gate events write committed intent rows (`:status :pending`) in `$$part-facts` / `$$index-meta`; external workers observe committed rows, dedupe by deterministic `[lane intent-id]` in their local `spawn-if-absent` registry, execute off-task, and append operator-sealed result acts back through `*streaming-depot` (`:append-ack`), where the gate guards transitions on `:status == :pending` (sticky `:completed`/`:failed` terminals, `$rama-pitfalls` #13).

### 5.2 Naturally-Partitioned Two-Tier Subindexed PState Schema & Fault-Isolated `W2.7` Folds (`Hook H5`, `[R6]`, `[R9]`, `[R14]`)

Every PState uses `*lkey = (pr-str lane)` as its **top-level outer key** (`[R6]`) so depot partitioning `(hash-by extract-lane-key)`, single-event `local-select>`/`local-transform>`, plain `foreign-select-one`, and `foreign-proxy-async` align naturally across all tasks with **zero `{:pkey}` overrides**:

```clojure
;; Colocated per *lkey on streaming-gate (and |all replicated on microbatch-gate for :base):
$$part-places
  {StringLKey ->
    (map-schema PartPlaceSubKey      ;; canonical [part-id entity-id key-id]
      (fixed-keys-schema
        {:part-seq Long
         :rev-seq  Long
         :op       Keyword           ;; :value | :hide | :inherit
         :val      Object
         :who      Object})
      {:subindex? true})}

$$lane-cas                           ;; subindexed CAS ([R9], keeping $$lane-meta small & bounded)
  {StringLKey -> (map-schema DigestStr BundleMap {:subindex? true})}

$$lane-consumed                      ;; subindexed spent vouchers "v|...", watches "w|...", revoked perm tombstones "p|..." ([R9])
  {StringLKey -> (map-schema ConsumedKey Boolean {:subindex? true})}

$$index-meta
  {StringLKey ->
    (map-schema PartIndexSubKey      ;; canonical [part-id index-id]
      (fixed-keys-schema
        {:fold-digest  String        ;; content digest in $$lane-cas / $$base-cas
         :edition      String
         :status       Keyword       ;; :live | :backfilling | :stale
         :fault        Object        ;; nil or {:reason Keyword, :at-part-seq Long}
         :at-part-seq  Long
         :rev-seq      Long})
      {:subindex? true})}

$$index-buckets
  {StringLKey ->
    (map-schema PartIdxBucketSubKey  ;; canonical [part-id index-id bucket-key]
      (fixed-keys-schema
        {:at-part-seq Long
         :rev-seq     Long           ;; stamped identically to part rev-seq
         :items       Map})          ;; plain canonical hash-map {} of <= 64 EntryKey -> EntryVal (NEVER sorted-map-by closure! [R14])
      {:subindex? true})}
```

**Why this schema satisfies every Rama and Electric/WebGPU constraint:**
1. **`foreign-proxy` safety (`$rama-pitfalls` #8, `[R6]`) + Canonical Bounded Subindexing (`#9`, `[R14]`):** Every `foreign-proxy` subscribes to `[(keypath lkey part-idx-bucket-subkey)]` — naturally aligned with `*lkey`, never root `[]`, and never an unbounded millions-key subindex. Each `BucketPage` holds a **plain canonical Clojure hash-map `{}`** (`<= 64` entries; deterministic transient `(first (sort-by pr-str (keys m)))` eviction/split on write so zero `sorted-map-by` comparator closures ever enter PState storage or break `Eval15` `:index-get`, `[R14]`), while `{:subindex? true}` scales to millions of buckets in RocksDB with `O(1)` (~0.5ms) seeks.
2. **Fault-Isolated Incremental Step (`W2.7` Condition b):** On a `Taken` act touching `(lane, part)`, for each `:live` index `[part, idx]`, the gate runs `(eval15 fold-digest {:prev-facts ..., :new-facts ..., :part-seq s})` in an isolated scratch map with per-index step/byte sub-budget (e.g. `15,000` steps, `<= 16` bucket writes). If `eval15` returns `[:fault reason]` or exceeds bucket bounds, the gate **discards** that index's scratch edits, sets `$$st-index-meta[lane, [part, idx]]` to `{:status :stale, :fault {:reason reason, :at-part-seq s}}`, and **still commits the underlying act `:taken`**.
3. **Cooperative Chunked Backfill (`Hook H5`):** Registering a new index (or resetting `:stale`) sets `:status :backfilling, :at-part-seq 0`. Chunked backfill acts fold `<= 100` `$$st-part-log` entries per event, advancing `:at-part-seq` without holding the task thread past ~5ms until `:at-part-seq == head-part-seq`, then flip `:status :live`.
4. **Off-Turn `>1`-Turn Pure Compute (`W2.7` Condition c):** Heavy pure folds/transforms write a committed compute intent `(input-digest, code-digest, edition-digest)`; `OffTurnComputeWorker` runs `Eval15` off-task with extended fuel and appends an **operator-sealed** result act verified by `:crypto/verify-boundary-seal` at the gate (unsealed user compute claims are recorded only as accountable maker assertions, never trusted as gate-verified reductions).

### 5.3 Zero-Cache `foreign-proxy` -> Electric v3 / Missionary -> WebGPU Contract
1. **Session Subscription Lifecycle (`e/server`):**
   - Calls `lane-rights(lane, part, asker, colocated-base-point)` on `lane`'s task -> returns `{:allowed? true, :verified-rev-seq R_0}` (or refuses, closing `A4-bis` pre-grant leak because zero cross-user shared `:pushes` cache exists).
   - Opens `foreign-proxy` on demanded `bucket-key`s via Missionary `m/observe`, registering `(.close proxy)` on teardown (`e/on-unmount`).
2. **Zero-Leak `rev-seq` Hold Gate (Closing `A4` Post-Revoke Push Race & `A3` `NONE>` ABA):**
   - Whenever `proxy` emits `BucketPage` with `page.rev-seq <= verified_rev_seq` (and `:auth-verifier` remains active in colocated `$$base-policy-head`), `e/server` immediately diffs `prev_page.items` vs `page.items` by `EntryKey` and emits `{EntryKey -> [:upsert val] | [:remove]}` downstream.
   - Whenever `page.rev-seq > verified_rev_seq` (meaning a permission narrowing occurred on `(lane, part)` at or before this write!), **`e/server` holds `page` in-flight (emitting 0 bytes to `e/client`)** and invokes `lane-rights(lane, part, asker)`. If still `:allowed?` at `R_1 >= page.rev-seq`, updates `verified_rev_seq = R_1` and releases the diff; if `:denied`, closes `proxy` and emits `:access-ended` — **0 post-revoke bytes ever cross the wire**.
3. **WebGPU Target Realization (`$electric-docs`):** Because `e/client` receives keyed `{EntryKey -> [:upsert val] | [:remove]}` patches per visible spatial tile / discourse neighborhood bucket rather than `incseq` positional sequence permutations, Softland's WebGPU adapter maps `EntryKey -> GPUSlotHandle` directly (mutating/freeing only changed slots, zero spurious buffer reallocations on sibling insertions).

### 5.4 Sibling Physical Seams, Call 6a Erasable Vaults, & Restated `run_again_proof`
1. **Sibling Physical Seams (120fps Streams & Multi-GB Tensors):** Never stored inline in Rama depots or dereferenced by gate validators / `Taken` folds (`A1.2`). Lines store only immutable witness maps `{:seam :blob|:stream-ckpt, :salted-digest d, :byte-len n}`. Reading bytes from the physical blob/stream store requires a short-lived HMAC/Ed25519 capability lease minted by `(lane, part)`'s read seam after verifying `:see` standing on `(lane, part)` and witness presence in `$$part-facts[lane, part]`.
2. **Call 6a Erasable Identity & Email Privacy Architecture (`A1.1` De-Conflated):**
   - **Sign-in lookup path:** Either signs in via immutable OIDC `(issuer, sub)` + non-authoritative routing hint `SHA256(pepper, issuer, sub) -> candidate-lane-id`, **or** for email lookup before `person-id` is known, stores `HMAC(K_vault_pepper, lower_root(email)) -> person-id` inside an **erasable external vault PState/table** outside the untrimmed line (deletable in `O(1)`).
   - **On-line display/mention ciphertexts:** Any email or PII written inside an untrimmed line fact is encrypted as `AEAD(K_person, random_nonce, email)` where `K_person` lives in the erasable personal key vault and is **decrypted exclusively at the client/edge UI boundary** — never inside gate code or `W2.7` folds — so deleting `K_person` cryptographically erases all historical email ciphertexts across the untrimmed line while keeping deterministic line rebuilds 100% intact.
3. **Judged-Line `run_again_proof` Restatement (`A3.3`):** Deterministic rebuild takes a snapshot/backup of the **judged line records** (`$$mb-line` + `$$st-line`, containing `(verdict, rule-digest, base-point, part-seqs)`) and folds all `Taken` acts in `line-seq` order without consulting clocks, sockets, or old validators — reproducing `$$part-log`, `$$part-facts`, `$$permissions`, `$$governance`, and all `:live` `$$index-buckets` bit-for-bit identically.

---

## §6 · Day-1 Waist-2 Genesis Bundles (`W2.1–W2.8` Expressive Sufficiency on `Eval15`)

All eight Waist-2 capabilities boot on Day 1 as mutable data and `Eval15` bundles in `:base` (`$$base-cas` + `:base/:export`), requiring **zero** additional Clojure opcodes:

1. **`W2.1` Queryable Self-Knowledge (`bundle/self-knowledge-query`):**
   - Stored manifest facts at `[:bundle/<sha256> :bundle/meta {:kind ..., :in-schema X, :out-schema Y, :deps #{...}, :primitives #{...}}]`, indexed by a `W2.7` signature index `[X, Y] -> bundle-digest`.
   - `Eval15` view uses `[:prim :sys/edition-manifest]` (`H1`) to verify primitive availability, `[:env-read :scan-range]` + `[:fold]` over caller-cleared parts to compute `{:local-values ..., :local-hides ..., :inherited ...}`, and compares pinned `(channel, part-seq)` against upstream `:part-meta` to report channel drift while returning `nil` for unreadable parts.
2. **`W2.2` `K`-Deep Named-Channel Overlays (`bundle/overlay-resolve`):**
   - Lanes publish channels as ordinary facts in `:export`: `[:channel/:head :channel/target {:part :export, :at-part-seq s}]`, `[:channel/:stable :channel/target {:part :export, :at-part-seq s, :overrides Map}]`, and dependencies at `[:lane/self :lane/builds-on [{:lane L_up, :part :export, :track (:head | :stable | [:pin-seq s] | [:pin-digest d])} ...]]`.
   - `Eval15` view folds over hop budget `1..16` carrying `visited : Set<[LaneId, PartId]>`: on `[L, P] ∈ visited`, records `{:diagnostic :cycle-cut, :edge [cur -> [L, P]]}` and skips; on `[:unreadable]`, records `{:diagnostic :unreadable-upstream, :target [L, P]}` and skips; on local `:op == :value` returns `val`, on `:op == :hide` stops and returns `:not-found`, and on `:op == :inherit` falls cleanly through to upstream (`Un-override`). Write-path gate validators resolve pinned bundle digests directly from colocated `$$cas` without cross-task reads.
3. **`W2.3` Clojure-to-Tree Compiler & Promotion Checker (`bundle/clj-compiler`, `bundle/promote-check`):**
   - `Eval15` recursive-descent/stack `:fold` compiler transforms `Symbol`/`List`/`Vec`/`Map` S-expressions (`fn`, `let`, `if`, `do`, `fold`, primitive calls, map/vec destructuring) into validated 15-node `Eval15` trees and computes `:digest/sha256-canon` over `{:ast tree, :in-schema X, :out-schema Y, :deps dep-set, :primitives prim-set}`.
   - Promotion validator on `:base` runs `[:prim :voucher/has? bundle]` (refusing or `:voucher/strip`-ping live vouchers in `O(1)`), verifies every digest in transitive `:deps` exists in `$$base-cas` or the promotion act's CAS payload, and verifies commitment openings `HMAC-SHA256(revealed_salt, canon_bytes(bundle)) == draft_commitment`.
4. **`W2.4` `:base` Sign-In Verifiers & `2k > n` Default Seeding (`bundle/verify-oidc`, `bundle/verify-passkey`, `bundle/gov-defaults`):**
   - `verify-oidc` decodes JWT via `:bytes/b64url-decode` + `:json/parse-bounded`, checks operator-sealed challenge nonce & expiry tick via `:crypto/verify-boundary-seal`, verifies signature against `:base`'s JWKS (`:crypto/rs256-verify` / `:p256-sha256-verify` / `:ed25519-verify`), and emits `{:verifier-digest D, :issuer Y, :subject Z, :ephemeral-pub K_sess, :req-id req}` — never naming a `:person.<id>`. Personal lane birth/login checks `(D, Y, Z) ∈ trusted_identities(personal_lane)` and unused `req-id`, binding `:auth-verifier D` onto the session grant.
   - `:base` genesis sets `:lane-birth/default-governance {:threshold-fn :majority-2k-gt-n, :inactivity-ticks 90-days}`, computing `threshold_k = floor(n / 2) + 1` whenever owners are added/removed unless the lane owners vote to set a custom `threshold_k` (`>= 2` under `S73`).
5. **`W2.5` Bidirectional `K`-Hop Asks & Falsifiable 3-Bucket Triage (`bundle/ask-forward`, `bundle/triage-verify`):**
   - Asks enter `target-lane/:inbox` under `:append-own` (entity `[:own root-sender act-uuid :ask]`), carrying optional refusal seal verified via `:crypto/verify-boundary-seal` and naming reply target `[:thread act-uuid]` (or `asker-lane/:inbox`). Forwarding `K` hops carries `visited-lanes` and strips intermediate lane metadata unless covered by a `Release`.
   - Triage writes Bucket 1 (`{:bucket 1, :recipe-digest D, :query ...}`), Bucket 2 (`{:bucket 2, :bundle-or-voucher ..., :watch-target [lane part key]}`), or Bucket 3 (`{:bucket 3, :missing-primitive prim-kw, :spec-check-digest D_check, :status :open-needs-code}`).
   - **Falsification & Auto-Wake:** Any builder can post a candidate Waist-2 bundle `D_cand` against a Bucket-3 ask; `triage-verify` checks `prim-kw ∉ (:primitives (:sys/edition-manifest))` and runs `(call-digest D_check [D_cand])` — flipping status to `:falsified-solved-in-waist2` on pass! Conversely, when a Clojure deploy appends a new `:waist1/edition-manifest` witness (`H1`) adding `prim-kw`, watches on `[:waist1/primitives prim-kw]` auto-wake blocked Bucket-3 asks.
6. **`W2.6` `"Watch This State"` Multi-Agent Coordination (`bundle/watch-registry`):**
   - Agents register single-fire watches `{:watch/id wid, :target [lane part prefix], :filter-digest D_pred, :wake-agent agent-id}` on parts where they hold `:see`.
   - Waking reactions carry `:wake {:from [lane part part-seq wid], :hop-depth d+1, :cascade-budget b}`, enforcing single-fire consumption, automated wakeup taint (`Never 6`), and subscriber-funded epoch watch quotas (`§3.4`).
7. **`W2.7` Native Discourse-Graph & View Index Folds (`bundle/discourse-graph-fold`):**
   - `Eval15` incremental `index-step` indexes `:discourse/node` (`:question | :claim | :evidence | :source`) and `:discourse/edge` (`:informs | :supports | :opposes | :grounds-in`) facts into `$$st-index-buckets` keyed by `[:node node-id]` (adjacency neighborhood `<= 64` edges, spilling overflow pages to `[:node-page node-id page-no]`) and `[:by-kind kind page-no]`, streaming live keyed diffs through `foreign-proxy` -> `e/server` `rev-seq` gate -> Electric -> WebGPU.
8. **`W2.8` Vouchers in Values, Forked Sealed Replay, & Sibling Seams (`bundle/replay-harness`):**
   - Bucket-2 triage replies and discourse nodes embed attenuated `[:waist1/voucher ...]` tokens directly in `:v` (redeemed locally on target lines per §3.3, stripped automatically on `:base` promotion by `:voucher/strip`).
   - Multi-agent external web/API runs record operator-sealed responses `[:obs req-fingerprint sealed-resp]` in the lane; draft forks copy those facts (inheriting `clearance-floor` when forked by an automated agent) and `replay-harness` resolves matching `req-fingerprint`s purely from the forked sealed observations with zero live network calls.
