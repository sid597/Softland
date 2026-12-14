rev: 2
depends_on_rev: 3

# 05 — Clean-Room Derived Softland Specification

## Preamble & Scope

This specification re-derives the complete, implementation-ready Softland core contract strictly inside the Clean-Room firewall from:

- **Machine-Proved Lean 4 Kernel:** `04-lean/MANIFEST.md` (`rev: 3`, `depends_on_rev: 5`) and `04-lean/Softland/{Types,Fold,Exec,Step}.lean` (`41/41` top-level theorems proved with `0` incomplete proofs and `0` custom axioms; `22/22` executable Gear 4A kernel `rfl` traces; `19/19` Gate G1 Round-1 and Round-2 red-team exploits closed).
- **Mathematical Problem Formulation:** `03-math-problem.md` (`rev: 5`, `depends_on_rev: 5`, `M1–M15`).
- **Canonical Prose Axioms & Tensions:** `02-prose-axioms.md` (`rev: 5`, `depends_on_rev: 1`, `C1–C3`, `P1–P44`, `T1–T9`, `H1–H12`, `§5.5`, `§6`).

Zero legacy repository code, namespaces, or historical constraints enter this document. A cold engineer reading **only** this specification has every data schema, deterministic fold equation, capability and scope-taint check, view-resolution and joint-triage algorithm, promotion closure predicate, delegation and fuel conservation rule, atomic failure/refusal contract, and lock-free concurrency rule required to build the system with zero guessing.

### Notation Conventions

1. **Clean Data Notation:** Concrete schemas use Softland EDN map and tagged-variant notation (`{:field-name Type}` for records; `[:variant-tag arg1 arg2]` or `:keyword` for sum-type variants). Map keys are `:kebab-case` keywords corresponding 1-to-1 to the machine-checked fields in `Softland/Types.lean`, `Softland/Fold.lean`, `Softland/Exec.lean`, and `Softland/Step.lean`.
2. **Deterministic Ordered Collections & Indexing (`Types.lean:19–75`):**
   - `Vector T` denotes an ordered, 0-indexed finite sequence (`[x_0 x_1 ... x_{n-1}]`, length `|v| = n`).
   - `Set T` (duplicate-free list `[T ...]` with decidable equality) uses **exact deterministic list operations** so iteration order is bit-identical across implementations:
     - `insertUnique(x, xs) := if (x ∈ xs) then xs else ([x] ++ xs)` (prepends unseen element at head; leaves `xs` unchanged if `x ∈ xs`).
     - `unionUnique(xs, ys) := foldr(insertUnique, ys, xs)`.
     - `dedupList([]) := []`; `dedupList([x] ++ xs) := insertUnique(x, dedupList(xs))`.
     - `interList(xs, ys) := filter(λ x → x ∈ ys, xs)` (preserves `xs` order).
     - `eraseAll(x, xs) := filter(λ y → y ≠ x, xs)` (removes all occurrences of `x`, preserving order of remaining elements).
   - `Map K V` denotes a **first-insertion-ordered** finite association mapping (`[[k_0 v_0] ... [k_{n-1} v_{n-1}]]`, written `{k0 v0, ...}`) with decidable key equality:
     - `m[k]` (`assocLookup(m, k)`): returns `[:some v]` for the first `[k' v]` with `k' == k`, else `:none`; `get(m, k, default)` unwraps `[:some v] -> v` and `:none -> default`.
     - `assocSet(m, k, v)`: if `k` already exists in `m`, overwrites its value **in-place** at its existing position without moving `k`; if `k` is unseen, appends `[k v]` at the **tail** of `m`.
     - `assocErase(m, k)`: removes all pairs with `k' == k` while preserving the exact relative order of remaining entries.
     - `keys(m)` (`assocKeys(m)`): returns `[k_0 ... k_{n-1}]` in exact map iteration order.
3. **Atomic Refusal Rule:** Every state transition is a deterministic partial function `execStep(W, act) -> [:some W'] | :none`. Whenever **any** precondition fails (returns `:none`), the transition is a **strictly atomic no-op**: zero events enter any log, zero async envelopes enter or leave queues, zero delegation usage counters increment, and zero observations enter `obsBuf`.

---

## 1. Core Job Separations & Append-Only Log Topology (`C1, C3, P8–P10`)

### 1.1 Constitutional Commitments (`C1–C3`)

1. **`C1` · Append-Only Log Is Sole Truth:** Every durable mutation enters one of four strictly append-only log families `Λ`. Materialized state `MatState = fold(F, Λ)` is a pure, total, deterministic function of immutable deploy-time `FloorConfig` `F` and log prefix `Λ` alone — taking zero input from the mutable external world `E`, transient delivery queues `(qNotify, qReact)`, or wall-clock time outside logged `:clock-tick` events. Physical external I/O outcomes enter state materialization exclusively as Floor-attested `[:attested-ext-obs ...]` events in `writeLogs`.
2. **`C2` · Parameterized Spectrums + One Mutable Day-1 Default (Minimal Floor):** Every policy dimension where independent users, groups, views, or tools may legitimately diverge lives as mutable in-land data inside `MatState` over a uniform value domain with one explicit day-1 default (Section 3.8). The deploy-time Floor `F` enforces **only** bootstrap authentication/verification and invariants that must survive actively hostile users, stewards, agents, and stored code-as-data (Section 2.4).
3. **`C3` · Lock-Free Independent Layers:** Independent streams and inbound channels commit events without any global multi-layer synchronous lock or cross-layer atomic transaction. Dependency cycle cutting, permission-cut filtering, promotion closure, revocation cutoff, and finite reactive quiescence hold under arbitrary concurrent interleavings.

### 1.2 Four Separated Layer Container Handles & Fresh-ID Creation (`P9`, `M1`)

The informal notion of a "layer", "lane", or "group" is strictly de-conflated into **four disjoint container handle types** with distinct lifecycles and cardinalities:

| Handle Type | Schema | Single Job | Cardinality & Lifecycle Relationship |
|---|---|---|---|
| **`StreamId`** | `{:stream-id Nat}` | Append-only write-ordering log (`writeLogs[s]`), assigning contiguous 0-based `seq = 0, 1, ...` to `WriteEvent`s. | Each `StreamId` belongs immutably to one `ScopeId` (`StreamMeta`). One `ScopeId` may own **multiple** streams: 1 primary `:control-stream` plus `0..N` secondary streams added via `CreateExtraStream`. |
| **`ScopeId`** | `{:scope-id Nat}` | Access-control, visibility, stewardship, grant-cut, promotion-governance, external-I/O, and fuel-budget boundary (`ScopeState`). | Owns `1..N` `StreamId`s, `0..N` `ViewId`s, and `0..N` `ChanId`s. Scope policy mutations (`UpdatePolicy`, `GrantAccess`, `RevokeAccess`, `AddGroupMember`, `RemoveGroupMember`) take effect **only** when written to `scope.controlStream`. |
| **`ViewId`** | `{:view-id Nat}` | Read-time dependency-overlay composition handle (`ViewMeta`), resolving symbols across local bindings and an ordered upstream `(ViewId, EdgeBind)` list. | Bound to one `:local-stream` (`StreamId`) and its owning `:scope-id` (`ScopeId`). Multiple `ViewId`s may share the same `:local-stream` via `CreateViewOnStream` (maintaining per-`ViewId` dependency edge lists while reading the stream's symbol bindings and published channel cursors). |
| **`ChanId`** | `{:chan-id Nat}` | Separated append-only inbound ask, clarification, reply, and promotion-proposal log (`inboundChanLogs[c]`). | Targets one `:target-scope` (`ScopeId`) and one `:target-stream` (`StreamId`, where internal `recordTriage` audit records land). Read-only ask senders append to `inboundChanLogs[c]` without holding `:write-data` on `targetScope`. |

**Fresh-ID Creation Invariants (Anti-Collision Floor Gate):**
- **`CreateBundle`:** Given `{:str s, :scp scp, :vw v, :ch c}`, the Floor requires **all four** IDs to be strictly unused in current `MatState`:
  `¬streamExists(m, s) ∧ ¬scopeExists(m, scp) ∧ ¬viewExists(m, v) ∧ ¬chanExists(m, c)`.
- **`CreateExtraStream`:** Given `(scp, newStream)`, requires `scopeExists(m, scp) ∧ ¬streamExists(m, newStream)`.
- **`CreateViewOnStream`:** Given `(s, newView, edges)`, requires `streamScope(m, s) = [:some scp] ∧ ¬viewExists(m, newView)`.

### 1.3 Four Separated Principal & Recovery Anchor Kinds & Zero Ambient `:system` (`P8–P9`, `M1`)

Identity and authority are partitioned into **four disjoint kinds**, with **zero post-genesis omniscient `:system` super-principal**:

1. **`HumanId` (`{:human-id Nat}`):** Accountable human root principal (unbounded cardinality $N$). Authenticates via Floor-isolated `PrincipalAuthBinding` (`creds[p]`) to open human sessions (`SessOwner = [:human p]`, `:scope-restriction :none`).
2. **`AgentId` (`{:agent-id Nat}`):** Non-ambient delegated agent principal. Holds **zero** intrinsic or ambient permissions, cannot open sessions, and cannot fire fuel-injecting external actions (`AgentFuelAttempt` is unconditionally `:none`). Acts exclusively as `[:agt agentId delId]` inside `AutoAct.ExecReactAgent` when `validChain(m, tau, agentId, delId)` resolves to an unbroken, unexpired, unexhausted delegation chain rooted in an enrolled `HumanId`.
3. **`ScopeRecoveryAnchor` (`R_scope`, stored in `scopeRecs[scp]`, keyed by `[:scope-rec-key scp idx]`):** Per-scope offline cryptographic recovery anchor. Guaranteed present and valid for `:base` (`F.root.scp`) across all reachable states; optional for user/group scopes. Authorizes `RecoverScope` and `RotateScopeRecovery` on `scp` alone (`ProvRoot = [:scope-recovery scp]`), and optionally opens a strictly scope-locked session (`SessOwner = [:rec-anchor scp]`, `:scope-restriction [:some scp]`).
4. **`PrincipalRecoveryAnchor` (`R_human`, stored in `humRecs[p]`, keyed by `[:hum-rec-key p idx]`):** Per-human personal offline recovery anchor bound at enrollment/genesis. Authorizes **only** `RecoverPrincipal` on `p` itself (`ProvRoot = [:hum-recovery p]`), appending a fresh `CredBind` to `creds[p]` without touching any scope or any other human.

**Zero Post-Genesis `:system` Oracle (`P8`, `O2`):**
- Shared ground `:base` is simply the genesis root bundle `F.root = {:str s_0, :scp scp_0, :vw v_0, :ch c_0}` governed by the exact same `ScopeState` and Floor rules as every other scope.
- `ProvRoot = :genesis` appears **exclusively** on the single genesis bootstrap event at `seq = 0` of `F.root.str`. No transition in `execStep` can emit `:genesis` provenance or bypass `stewards(scp)` / `FloorConfig` gates after genesis.

### 1.4 Four Append-Only Log Families (`Λ`) & State Partition Invariant (`M3`)

All durable history lives in `Logs`:

```edn
;; Schema L0: Complete Durable Log Tuple (Logs)
{:write-logs             {StreamId [WriteEvent ...]}   ;; Λ_write (writeLogs)
 :auth-log               [AuthEvent ...]               ;; Λ_auth  (authLog)
 :inbound-chan-logs      {ChanId [ChanEvent ...]}      ;; Λ_in    (inLogs)
 :outside-escalation-log [EscEvent ...]}               ;; Λ_esc   (escLog)
```

1. **`writeLogs` (`Map StreamId (Vector WriteEvent)`):** Per-stream append-only write logs (18 `WritePayload` variants). Each append to stream `s` sets `ev.seq = |writeLogs[s]|` and appends `ev` at the tail.
2. **`authLog` (`Vector AuthEvent`):** Floor-isolated append-only log for enrollments, vouches, enrollment approvals, credential binds/revokes, session opens/revokes, logical `:clock-tick`s, scope recovery initializations/rotations, delegation grants/revokes/usage increments, Floor-emitted obstruction records, and watch registrations (15 `AuthEvent` variants).
3. **`inboundChanLogs` (`Map ChanId (Vector ChanEvent)`):** Separated per-channel append-only logs for ask submissions/forwards, requester clarifications, steward triage replies, promotion proposals, steward approvals, check passes, and one-shot promotion commit markers (7 `ChanEvent` variants).
4. **`outsideEscalationLog` (`Vector EscEvent`):** Append-only queue/log of manifest-verified `FloorEscalation` records handed across the boundary to `Outside Softland Repo`.

**Four-Log Disjoint State Partition Invariant (Why `C1` + `C3` Commutes Without Global Locks):**
In `fold(F, Λ)`, the four log families populate **mutually disjoint fields** of `MatState`:
- `authLog` materializes exclusively: `clock, creds, humRecs, scopeRecs, vouched, approvedEnrolls, sessions, revokedSessions, delegations, revokedDels, delUses, obstructions, watches`.
- `writeLogs` materializes exclusively: `rawWriteLogs, scopes, streams, views, chans, revs, revAnchors, authCatalog, triageRecords` (with `scopes[scp]` mutated solely by `scp.controlStream`, `authCatalog` mutated solely by `F.root.str`, `revs` content-addressed/write-once per `RevId`, and `revAnchors[r]` queried existentially).
- `inboundChanLogs` materializes exclusively: `asks, replies, proposals, committedProposals, approvals, checkPasses` (each partitioned by `ChanId`).
- `outsideEscalationLog` materializes exclusively: `escalations`.

### 1.5 Pure Deterministic Fold (`fold`), Genesis (`W0`), & Prefix Immutability (`M3, M13`)

**Genesis World Construction (`genesis(F, E0, initQuota = 16, initFuel = 8) -> W0`):**
Given a well-formed `FloorConfig` `F` (`FloorWF(F)`), let `owner = head(F.genesis-stewards)` (fallback `{:human-id 0}` if empty):
1. Create `rootInitEv` (using Schema S31's exact 11-argument positional `:init-bundle` payload):
   ```edn
   {:seq     0
    :prov    {:root :genesis, :chain []}
    :payload [:init-bundle
              F.root.scp
              owner
              :pub
              F.root.vw
              []
              F.root.ch
              F.genesis-stewards
              {:min-approvals 1, :required-checks []}
              initQuota
              (min initFuel F.b-max)
              [:some {:mode :open-enroll, :untrusted-quota 4}]]}
   ```
2. Set `W0`:
   - `F = F`
   - `logs = {:write-logs {F.root.str [rootInitEv]}, :auth-log [], :inbound-chan-logs {F.root.ch []}, :outside-escalation-log []}`
   - `tau = 0`, `qNotify = []`, `qReact = []`, `obsBuf = {}`, `E = E0`.

**Deterministic Total Fold (`fold(F, logs) -> MatState`):**
1. `m0 = initMatState(F, logs.write-logs)`: seeds Floor constants (`pi-pure, pi-ver, pi-io, b-max, q-cap, m-pay, root`), retains `raw-write-logs = logs.write-logs`, sets `clock = 0`, left-folds `F.genesis-creds` via `initCreds = foldl(λ acc [p b] → assocSet(acc, p, insertUnique(b, get(acc, p, []))), {}, F.genesis-creds)`, left-folds `F.genesis-hum-recs` via `initHumRecs = foldl(λ acc [p r] → assocSet(acc, p, r), {}, F.genesis-hum-recs)` (last entry wins in-place on duplicate `HumanId`), sets `scope-recs = {F.root.scp F.genesis-root-rec}`, and initializes all other collections empty.
2. `m1 = foldl(applyAuthEvent, m0, logs.authLog)`.
3. `m2 = foldl(λ acc (s, evs) → foldl(applyWriteEvent(s), acc, evs), m1, logs.writeLogs)`.
4. `m3 = foldl(λ acc (c, evs) → foldl(applyChanEvent(c), acc, evs), m2, logs.inboundChanLogs)`.
5. Return `{m3 with :escalations logs.outsideEscalationLog}`.

*(Synchronization Invariant: In every reachable world `W`, `W.tau == fold(W.F, W.logs).clock`.)*

**Filtered Immutable Stream Prefix Fold (`foldStreamPrefix`) & Prefix Immutability:**
For any `rawWriteLogs`, stream `s : StreamId`, optional prefix cursor `kOpt : [:some k] | :none`, and event sequence visibility predicate `visPred : Nat -> Bool`:
1. `evs = get(rawWriteLogs, s, [])`
2. `pref = evs` if `kOpt = :none`, else `take(k, evs)` (first `k` events, `seq = 0 .. k-1`)
3. `filtered = filter(λ ev → visPred(ev.seq), pref)`
4. Return `foldl(applyPrefixWrite, emptyStreamPrefixState, filtered)`.

**Pointwise Prefix Order (`Λ₁ ⊑ Λ₂`) & Immutability Guarantee (`O1, O8`):**
`Λ₁ ⊑ Λ₂` holds iff `Λ₁.authLog` is a list prefix of `Λ₂.authLog`, `Λ₁.outsideEscalationLog` is a list prefix of `Λ₂.outsideEscalationLog`, every `(s, evs₁) ∈ Λ₁.writeLogs` has `Λ₂.writeLogs[s] = [:some (evs₁ ++ suf_s)]`, and every `(c, evs₁) ∈ Λ₁.inboundChanLogs` has `Λ₂.inboundChanLogs[c] = [:some (evs₁ ++ suf_c)]`.
- **Step Monotonicity (`Safe_LogMonotonicity_And_ReplayDeterminism`):** Every valid transition `step(W, act, W')` satisfies `W.logs ⊑ W'.logs` and `W'.F == W.F`.
- **Prefix Immutability (`foldStreamPrefix_append_of_le`):** Whenever `Λ₁ ⊑ Λ₂` and `k ≤ |Λ₁.writeLogs[s]|`, `take(k, Λ₂.writeLogs[s]) == take(k, Λ₁.writeLogs[s])`, so `foldStreamPrefix(Λ₂.writeLogs, s, [:some k], visPred) == foldStreamPrefix(Λ₁.writeLogs, s, [:some k], visPred)` unconditionally.

---

## 2. Irreducible Floor Contract (`C2` — Exact State, Gates, & Proved Necessity)

### 2.1 Deploy-Time `FloorConfig` & `FloorWF` Well-Formedness (`M2`)

`FloorConfig` is fixed immutably at deployment and never altered by any in-land transition:

```edn
;; Schema F1: Deploy-Time Immutable FloorConfig
{:pi-pure           [PrimId ...]                 ;; Π_pure: deployed pure compute primitives
 :pi-ver            [PrimId ...]                 ;; Π_ver:  deployed auth/crypto verifier primitives
 :pi-io             [PrimId ...]                 ;; Π_io:   deployed external-world I/O primitives
 :floor-obstructed  (TaskReq -> Bool)            ;; Pure deterministic deploy-time obstruction predicate
 :root              BundleIds                    ;; :base genesis handles {:str :scp :vw :ch}
 :genesis-stewards  [HumanId ...]                ;; Initial :base human stewards
 :genesis-creds     [[HumanId CredBind] ...]     ;; Genesis human PrincipalAuthBindings
 :genesis-root-rec  RecoveryAnchor               ;; Guaranteed :base ScopeRecoveryAnchor
 :genesis-hum-recs  [[HumanId RecoveryAnchor] ...] ;; Genesis human PrincipalRecoveryAnchors
 :b-max             Nat                          ;; Hard ceiling on per-trigger reaction fuel
 :q-cap             Nat                          ;; Hard ceiling on per-sender open asks per channel
 :m-pay             Nat}                         ;; Hard ceiling on Floor-measured ask payload bytes
```

- **Unforgeable Deployed Primitive Manifest (`F.piAll`):** `piAll(F) = F.piPure ++ F.piVer ++ F.piIO`. Exposed read-only in every `ExportInventory` (`:floor-prims`) and checked directly by `validTriageBoundary` and `checkCapHandle`.
- **Genesis Well-Formedness (`FloorWF(F)` — Required at Deployment Startup):**
  1. `F.b-max > 0`, `F.q-cap > 0`, `F.m-pay > 0`.
  2. `F.genesis-stewards ≠ []` (non-empty initial `:base` stewardship).
  3. `F.genesis-root-rec.verifier ∈ F.pi-ver`, `F.genesis-root-rec.cfg.valid == true`, and `F.genesis-root-rec.key == [:scope-rec-key F.root.scp n]` for some `n : Nat`.
  4. For every `[p b] ∈ F.genesis-creds`: `b.verifier ∈ F.pi-ver`, `b.cfg.valid == true`, and `b.key == [:priv-key p n]` for some `n : Nat`.
  5. For every `[p r] ∈ F.genesis-hum-recs`: `r.verifier ∈ F.pi-ver`, `r.cfg.valid == true`, and `r.key == [:hum-rec-key p n]` for some `n : Nat`.

### 2.2 Floor Payload Sizing (`payloadBytes`), Verifier (`verify`), & Possession (`possesses`)

1. **Direct Floor Payload Measurement (`payloadBytes : Val -> Nat`):**
   The Floor never trusts caller-declared byte sizes; it measures actual stored `Val` payloads directly:
   - `[:nat _]` $\mapsto$ `8`
   - `[:str s]` $\mapsto$ `utf8OrCharLength(s)` (`s.length`)
   - `[:pair a b]` $\mapsto$ `payloadBytes(a) + payloadBytes(b)`
   - `[:bytes len _]` $\mapsto$ `len`.
2. **Bootstrap Cryptographic Verifier (`F.verify(verifier, cfg, expectedKey, proof) -> Bool`):**
   Returns `true` iff:
   `(verifier ∈ F.pi-ver) && (cfg.valid == true) && (proof.key == expectedKey) && (proof.valid-sig == true)`.
3. **Cryptographic Key Possession Boundary (`possesses(caller, proof) -> Bool`):**
   Models unforgeable private-key ownership across physical callers:
   - `caller = [:human p]` with `proof.key = [:priv-key q _]` $\mapsto$ `p == q`
   - `caller = [:human p]` with `proof.key = [:hum-rec-key q _]` $\mapsto$ `p == q`
   - `caller = [:hum-custodian p]` with `proof.key = [:hum-rec-key q _]` $\mapsto$ `p == q`
   - `caller = [:scope-custodian scp]` with `proof.key = [:scope-rec-key scp' _]` $\mapsto$ `scp == scp'`
   - All other `(caller, proof.key)` combinations $\mapsto$ `false`.

### 2.3 Three-Tier Authentication, Uniform `adminLoginMethods`, & Anti-Hijack Recovery (`M5`, `O3`, `O4`)

Authentication and recovery separate strictly into three tiers so `:base` stewards can extend sign-in methods post-genesis without ever gaining the ability to impersonate users or brick `:base`:

#### Tier 1 · Mutable `:base` Sign-In Catalog (`authCatalog`) & Uniform Per-Scope `adminLoginMethods`
- `:base` stewards (or `:base` recovery) publish `AuthDesc = {:verifier PrimId, :cfg AuthCfg, :hash MethodHash}` descriptors under `MethodLabel`s into `F.root.str` via `PublishAuthCatalog`, materializing `m.authCatalog`. Publishing or mutating a catalog entry does **not** alter any user's existing `CredBind` and never asserts a `HumanId`.
- Every scope `scp` independently maintains mutable `stewards : [HumanId ...]` and `adminLoginMethods : [:some [MethodHash ...]] | :none`.
- Define `passesAdminLogin(m, scp, methHashOpt) -> Bool`:
  - Lookup `sc = m.scopes[scp]` (if `:none` $\mapsto$ `false`).
  - If `sc.adminLoginMethods == :none` $\mapsto$ `true`.
  - If `sc.adminLoginMethods == [:some allowed]` $\mapsto$ `methHashOpt == [:some h] && h ∈ allowed`.
- **Uniform Non-Bypassability Across ALL Admin / Write / Delegation / Tool / Vouch Paths (`Exploit 6` & `Exploit 5`):**
  Define administrative capabilities `isAdminCap(cap)`:
  - `false` for `:read-data`, `:emit-ask`, `:clarify-ask`
  - `true` for `:write-data`, `:invoke-external-io`, `:declassify`, `:delegate-authority`, `:manage-policy`, `:triage-reply`.
  A human session `(p, meth)` is enforced against `passesAdminLogin` on **every** transition exercising or delegating privileged scope authority:
  1. **Direct scope/stream/channel steward operations:** `UpdatePolicy`, `PublishAuthCatalog` (on `F.root.scp`), `ApproveEnroll` (on `F.root.scp`), `CreateExtraStream`, `CreateViewOnStream`, `AppendFact`, `PublishRev`, `PublishChannel`, `SetLocalBind`, `AddDepEdge`, `RemoveDepEdge`, `GrantAccess`, `RevokeAccess`, `AddGroupMember`, `RemoveGroupMember`, `ReplyAndTriage`, `ApprovePromotion`, `RecordCheckPass`, `CommitPromotion`, and steward-authorized `ForwardAsk` (on `cSrc.targetScope`).
  2. **`InvokeTool` (`capHandlePassesAdminLogin(m, meth, h)`):** Returns `true` iff ALL hold:
     - for every `[s _] ∈ h.write-targets`: `streamScope(m, s) = [:some scp] && passesAdminLogin(m, scp, meth)` (`false` if `streamScope(m, s) == :none`),
     - for every `[_ obsS] ∈ h.ext-io`: `streamScope(m, obsS) = [:some scp] && passesAdminLogin(m, scp, meth)` (`false` if `streamScope(m, obsS) == :none`),
     - for every `[scp _] ∈ h.declassify`: `passesAdminLogin(m, scp, meth)`,
     - for every `scp ∈ h.manage-policy`: `passesAdminLogin(m, scp, meth)`, AND
     - when `h.delegate-caps = [:some capCeil]`, for every `[scp cs] ∈ capCeil`: `sessionCanExerciseCaps(m, scp, meth, cs)` (`any(isAdminCap, cs) → passesAdminLogin(m, scp, meth)`).
  3. **`GrantDelegation`:** Requires `sessionCanExerciseCaps(m, scp, meth, cs)` (`any(isAdminCap, cs) → passesAdminLogin(m, scp, meth)`) for every `(scp, cs) ∈ caps`.
  4. **`RevokeDelegation` (`canRevokeDelegationHumanSession`):** Allowed if `p` is an **ancestor grantor** of `targetDelId` (no `passesAdminLogin` needed to revoke one's own delegation chain), OR if `p` acts as a **scope steward** on some `(scp, _) ∈ d.caps` satisfying BOTH `actorHasCap(m, tau, [:hum p], scp, :manage-policy)` AND `passesAdminLogin(m, scp, meth)`.
  5. **Root-Steward `VouchPrincipal` (`canVouchBySession`):** If `isSteward(m, F.root.scp, p)` is `true`, vouching requires `passesAdminLogin(m, F.root.scp, meth)` (preventing a locked-out root steward session from exercising steward vouching); otherwise requires `isAdmittedPrincipal(m, p)`.

#### Tier 2 · Floor-Isolated Per-Human `PrincipalAuthBinding` (`creds[p]`) Pinning Immutable Snapshots
- Folded exclusively from `F.genesisCreds` and `authLog` (`EnrollPrincipal`, `BindCred`, `RevokeCred`).
- Each `CredBind = {:verifier PrimId, :cfg AuthCfg, :key AuthKey, :method-hash MethodHash}` satisfies `validCredBindForHuman(F, p, bind)`:
  `bind.key == [:priv-key p idx] && bind.verifier ∈ F.pi-ver && bind.cfg.valid == true`.
- **Snapshot Pinning Law:** `Login(caller, p, bind, proof, newSid, ttl)` verifies `bind ∈ m.creds[p]`, `possesses(caller, proof)`, and `F.verify(bind.verifier, bind.cfg, bind.key, proof)` directly against the immutable `(verifier, cfg)` stored inside `bind` — **never** looking up `m.authCatalog`. Hostile edits to `m.authCatalog` in `:base` cannot hijack `Login` for any enrolled `HumanId` or lock `p` out of `p`'s own scopes.
- **Strict Self-Sovereignty:** `BindCred` and `RevokeCred` require `activeHumanSession` (`owner = [:human p]` AND `scopeRestriction = :none`), modifying **only** `m.creds[p]`.

#### Tier 3 · Split Non-Lockout & Anti-Hijack Recovery (`RecoverScope`, `RotateScopeRecovery`, `RecoverPrincipal`)
1. **`RecoverScope(caller, scp, proof, repair)`:**
   - Verifies `m.scopeRecs[scp] = [:some anc]`, `scopeControlStream(m, scp) = [:some cs]`, `possesses(caller, proof)`, and `F.verify(anc.verifier, anc.cfg, anc.key, proof)`.
   - Applies `repair` strictly to `scp` under `prov = {:root [:scope-recovery scp], :chain []}`:
     - `newCatalogEntry`: appends `publishAuthCatalog` to `F.root.str` **only if** `scp == F.root.scp` (no-op otherwise).
     - `newStewards`: appends `updatePolicy([:set-stewards st])` to `cs`.
     - `newAdm`: appends `updatePolicy([:set-admin-login-methods adm])` to `cs`.
     - `newEnrollPolicy`: appends `updatePolicy([:set-enroll-policy ep])` to `cs` **only if** `scp == F.root.scp` (no-op otherwise).
     - `openRecoverySess = [:some [recSid ttl]]`: requires `ttl > 0` and `recSid ∉ m.sessions`; opens `{:sid recSid, :owner [:rec-anchor scp], :scope-restriction [:some scp], :method-hash :none, :expires-at (tau + ttl)}`.
   - **Hard Anti-Hijack Boundary:** `activeHumanSession` rejects every session with `owner ≠ [:human _]` or `scopeRestriction ≠ :none`. A recovery session is accepted **solely** by `canAdminScopeBySession(m, tau, sid, targetScp)` when `owner == [:rec-anchor scp] && scopeRestriction == [:some scp] && targetScp == scp`. Thus `RecoverScope` can **never** open a session as any existing `HumanId`, touch any `m.creds[u]`, or mutate/read any `scp' ≠ scp`. When all existing stewards of `:base` have lost credentials, the `:base` custodian runs `EnrollPrincipal` with `caller = [:scope-custodian F.root.scp]` for a **fresh** `pFresh ∉ m.creds` and adds `pFresh` to `stewards(scp)` via `RecoverScope`.
2. **`RotateScopeRecovery(caller, scp, proofOld, newAnchorOpt, proofNewOpt)`:**
   - Requires `m.scopeRecs[scp] = [:some curAnc]`, `possesses(caller, proofOld)`, and `F.verify(curAnc.verifier, curAnc.cfg, curAnc.key, proofOld)`.
   - Removal (`newAnchorOpt = :none`): **unconditionally refused if `scp == F.root.scp`** (`:base` recovery anchor can never become empty!); permitted for `scp ≠ F.root.scp`.
   - Replacement (`newAnchorOpt = [:some newAnc]`): requires `proofNewOpt = [:some proofNew]`, `validScopeRecForScope(F, scp, newAnc)` (`newAnc.key == [:scope-rec-key scp idx] && newAnc.verifier ∈ F.pi-ver && newAnc.cfg.valid == true`), `possesses(caller, proofNew)`, **and** `F.verify(newAnc.verifier, newAnc.cfg, newAnc.key, proofNew)` (preventing rotation into an invalid or unpossessed key that would brick future recovery).
3. **`RecoverPrincipal(caller, p, proof, newBind)`:**
   - Verifies `m.humRecs[p] = [:some anc]`, `possesses(caller, proof)`, `F.verify(anc.verifier, anc.cfg, anc.key, proof)`, and `validCredBindForHuman(F, p, newBind)`.
   - Appends `[:bind-cred p newBind {:root [:hum-recovery p], :chain []}]` to `authLog`, modifying **only** `m.creds[p]`.

### 2.4 Complete Proved Floor Minimality Table (`O1–O14`, `Break_M15_1..9`, Gate G1 `Exploit 1..14` & `R2-1..5`)

Every rule in the Floor is backed by both a machine-checked unbounded safety/reachability proof pair (`O1–O14`) and an executable relaxed-transition counterexample (`Break_M15_1..9` in `Softland.TheoremsAgents`, plus all 19 closed Gate G1 exploits indexed in `04-lean/MANIFEST.md` `rev: 3`) proving what breaks if moved into mutable `:base` data:

| # | Irreducible Floor Gate | Proved Lean `Safe_*` & `Reach_*` Theorems | Proved Ablation & Closed Gate G1 Exploit Coverage (`MANIFEST.md` `rev: 3`) | Concrete Break If Moved Into Mutable `:base` Data | What Lives as Mutable In-Land Data (With Day-1 Default) |
|---|---|---|---|---|---|
| **F-1** | Append-only 4-log prefix monotonicity, pure `fold(F, Λ)` independent of `E`, Floor-only `AttestedExtObs`, & unconditional `ForgeExtObs` refusal | `O1`: `Safe_LogMonotonicity_And_ReplayDeterminism`, `Reach_ExternalIngestAndReplay` | `Break_M15_1_ForgedExtObs` (`Softland.TheoremsAgents`) | Hostile user or tool rewrites prior events or appends unattested external auth/ingest observations, corrupting auditability and breaking cold replay (`H11`). | Ingestor pipelines, parsers, schemas, and per-scope `ExtGrantPolicy` allowlists (default `[]` pure-only). |
| **F-2** | Bootstrap `F.verify`, snapshot-pinned `creds[p]`, uniform `passesAdminLogin`, scope-locked `RecoverScope`, verified-successor `RotateScopeRecovery`, & self-only `RecoverPrincipal` | `O2`: `Safe_PostGenesisBootstrapAuthority`, `Reach_PostGenesisBootstrap`; `O3`: `Safe_RecoveryAnchorImmutability_And_Isolation`, `Reach_UniversalScopeNonLockout`, `Reach_UniversalNonLockout`, `Reach_LockoutThenRecover`; `O4`: `Safe_AntiImpersonation_And_PrivateNonInterference`, `Reach_StewardAndPrivateUserCoexistence` | `Break_M15_2_UnpinnedAuth`; closes `Exploit 6` (`Softland.Step` + `O3` clause `(f)` & `Reach_LockoutThenRecover`) | Rogue `:base` steward edits `authCatalog` or uses `RecoverScope` to hijack User $i$'s session/private scope (`H3`); locked-out session bypasses `adminLoginMethods` via `InvokeTool` or `GrantDelegation`; or bad `:base` edit permanently bricks `:base` (`H2`). | `:base` `authCatalog` descriptors, per-scope `stewards` & `adminLoginMethods` (default `:none`), and `EnrollPolicy` (default `:open-enroll`). |
| **F-3** | Zero-ambient 7-dim `CapHandle` (disjoint `writeTargets` vs `managePolicy` vs `delegateCaps`), `visLeq` ask ceiling, per-register scope taint + `Declassify`, & `usedIds` intra-step freshness | `O5`: `Safe_CodeAsData_Confinement_Taint_And_NonInterference`, `Reach_UntrustedTool_DeniedAttacks_And_ExplicitDeclassify` | `Break_M15_3_NoScopeTaint`; closes `Exploit 12` (`Softland.Step` + `O5` `applyStagedEffectsGo_consumed_nodup`) | Trojan community tool reads private `S_i` slice and exfiltrates secrets via cross-scope writes, `:pub` asks, or external I/O, mutates ACLs via `:write-data`, or overwrites intra-batch IDs (`H4`). | Stored `Prog` code-as-data artifacts and caller-selected `CapHandle` grants (default `defaultCapHandle` pure confined). |
| **F-4** | Multi-scope `validChain` linkage, `grantee == caller`, clamped expiry, live `humanRights` intersection, non-ambient agent `:read-data`, `RegisterWatch` agent ownership, ancestor `recordDelUse`, & transitive revocation | `O12`: `Safe_AccountableDelegation_Attenuation_And_Cutoff`, `Reach_MultiHopDelegation_AncestorUsage_And_MidFlightRevoke`; `O10` (agent read gate) | `Break_M15_4_NoAncestorUsage`; closes `Exploit 10` (`Softland.Step` + `O12`), `Minor §3.10` (`Softland.Fold` + `O10`), & `Exploit R2-3` (`Softland.Fold` + `O7, O4`) | Ghost acts mutate state; `bounded(5)` root delegation is laundered into infinite turns via `standing` child; peer hijacks victim's agent via `RegisterWatch` to drain uses; write-only or revoked/ex-steward agents read or act (`H12`). | Delegation graph topology, `ScopeCapMap` breadth, optional `expiresAt`, and `DelegationLife` (`[:bounded n] \| :standing`, default `:standing`). |
| **F-5** | Per-stream `ResolvedGrantCut` (snapshotting `scp` & `.group scp` streams against live `writeLogs`), separated `inboundChanLogs`, Floor-stamped sender, admitted-only vouching, forwarder-charged non-widening `ForwardAsk`, cumulative `ClarifyAsk ≤ M_pay`, & per-sender `Q_cap` | `O6`: `Safe_InboundChannelIsolation_AntiSpoof_And_Quota`, `Reach_DualAskTriageUnderFlood`; `O10`: `Safe_AsyncPermissionSkew_NonExposure`, `Reach_AsyncGrantWindow_And_RevokedInFlightDrop` | `Break_M15_5_NoGrantCut`; closes `Exploit 2, 3, 4, 5` (`Softland.{Fold,Step}` + `O6, O9`) & `Exploit 11, R2-1, R2-2` (`Softland.{Types,Fold,Step}` + `O10`) | Pre-grant secrets leak on secondary streams, `.group scp` scopes, or intra-tool writes (`H8`); attacker forwards victim's asks to starve victim's quota or widen `:bilateral` asks to `:pub`; repeated `ClarifyAsk` exceeds `M_pay`; or unvouched Sybils vouch each other (`H5`). | `Visibility` (default `:priv`/`:pub`/`:bilateral`), `GrantCut` (`:full-history \| :forward-only \| :per-stream`, default `:forward-only`), `QuotaPolicy` (`≤ Q_cap`), and `WatchMode` (default `:notify-on-change`). |
| **F-6** | `visited`-set cycle cutting & `unauthEdge` skipping in `resolveView`, Floor `PublishChannel` cursor clamping `cursor ≤ |stream|`, immutable prefix `pin(k)`, & 3-state `Unoverride -> :inherit` | `O8`: `Safe_PinnedStability_LiveTracking_And_LosslessOverride`, `Reach_EvolutionSpectrum_PinLiveOverrideRetract`; `O9`: `Safe_KDeepComposition_CycleTermination_And_NoLaundering`, `Reach_KDeepProtocol_And_ConcurrentCycleRecovery` | `Break_M15_6_NoCursorClamp` (`Softland.TheoremsAgents`) | Lock-free concurrent dependency cycles hang reads in infinite recursion (`H10`); future channel cursors (`cursor > |stream|`) corrupt downstream views; or upstream upgrades silently break pinned views (`H7`). | Arbitrary $K$-deep dependency graph edges, `EdgeBind` (`[:pin k] \| [:track ch]`, default `[:track :stable]`), and `LocalBind` (`:inherit \| [:override r] \| :suppress`, default `:inherit`). |
| **F-7** | Unforgeable `F.piAll` manifest check, immutable `ForwardAsk` `req`, single jointly-readable `resolveViewJoint` / `canReadPtrJoint` triage check, & `(chan, askId, req)`-bound `FloorObstruction` guarded by `F.floorObstructed(req)` | `O11`: `Safe_UnfakeableExternalEscalation`, `Reach_AllThreeBoundaries_And_ValidEscalation`; `O4` (joint-triage NI) | `Break_M15_7_NoManifestCheck`; closes `Exploit 1` (`Softland.{Fold,Exec}` + `O4, O11`) & `Exploit 13` (`Softland.{Types,Exec}` + `O11`) | Lazy/hostile steward fakes `FloorEscalation` for in-land work, tampers with forwarded `req`, replays cross-channel obstructions, or probes existence of private bindings in requester's scope via dual-walk `.viewSymPtr` triage (`H3, H9`). | In-land triage `WorkflowSubTag`s (`:requester-buildable`, `:provider-build-inland`, `:policy-blocked`, `:discussion`) and backlog workflows. |
| **F-8** | Exact `(Sym, RevId)` `ApprovalKey`, one-shot `committedProposals`, `canReadBundle` anti-theft gate, non-bypassable `PromoGov` on `PublishRev`/`SetLocalBind`, `depsClosedForTarget` vs `revsClosedWithoutReanchor`, & immutable `committedPub` + `chainRawHasCap` | `O7`: `Safe_TOCTOUFree_And_DepClosedPromotion`, `Reach_Promotion_SwapReject_CloseAndCommit`; `O9` (multi-hop no-laundering) | `Break_M15_8_NoReadBundleGate`; closes `Exploit 7, 8, R2-3, R2-5` (`Softland.{Types,Fold,Exec,Step}` + `O7`) | Mid-review draft swap, symbol-swap hijack, or committed-proposal replay lands unreviewed/downgraded bindings; `directCommit` steals unreadable private revisions; direct `PublishRev`/`SetLocalBind` bypasses quorum or leaks dangling private deps; or `UpdatePolicy` narrowing breaks promoted tools (`H6, H10`). | Per-scope `PromoGov = {:min-approvals Nat, :required-checks [PredId ...]}` (defaults: personal `{0, []}`, shared/`:base` `{1, []}`). |
| **F-9** | Unified positive linear reaction fuel (`Φ`, `Ψ`), `0` fuel on `ClockTick` & `AutoStep`-`ExtObs`, human/physical-only injection, & post-effect `fold(F, l')` per-target-scope `scopeFuelBudget` (`0..B_max`) across `ExtAct` and `AutoStep` | `O13`: `Safe_ReactiveQuiescence_And_LinearFuelBound`, `Reach_CyclicAgentQuiescence_And_FreshTriggerReuse`; `O14`: `Safe_SpectrumUniformity`, `Safe_O14_PolicyUpdatesPreserveFullSafety`, `Reach_SpectrumDiversity_CoexistingLayers` | `Break_M15_9_SelfMintingFuel`; closes `Exploit 9, 14, R2-4` (`Softland.Step` + `O13`) | Cyclic watch agents, fan-out, `AutoStep` external I/O, clock ticks, `AutoStep` writes to `FuelBudget = 0` scopes, multi-target `InvokeTool` `maxTargetBudget`, or intra-tool `setFuelBudget 0` bypasses drive unbounded or over-budget automated turns (`H8`). | Per-scope `FuelBudget ∈ {0 .. F.b-max}` (`0` = manual-only; day-1 default `8` clamped to `F.b-max`). |

---

## 3. Shared-Ground (`:base`), Layer Data Schemas, & All 11 Mutable Policy Spectrums (`C2`)

### 3.1 Primitive Identifier, Value, & Provenance Schemas (Schemas S1–S7)

```edn
;; Schema S1: Disjoint Tagged Identifiers (all wrap Nat with decidable equality; never interchangeable)
HumanId        {:human-id Nat}
AgentId        {:agent-id Nat}
StreamId       {:stream-id Nat}
ScopeId        {:scope-id Nat}
ViewId         {:view-id Nat}
ChanId         {:chan-id Nat}
RevId          {:rev-id Nat}
DelId          {:del-id Nat}
AskId          {:ask-id Nat}
PropId         {:prop-id Nat}
SessId         {:sess-id Nat}
WatchId        {:watch-id Nat}
ObsId          {:obs-id Nat}

;; Schema S2: Domain Keys, Labels, Primitives, Registers, & Logical Clock
Sym            {:sym Nat}
FactKey        {:fact-key Nat}
ChanName       {:chan-name Nat}      ;; Day-1 canonical stable channel: {:chan-name 0} (:stable)
TaskTag        {:task-tag Nat}
WorkflowSubTag {:workflow-sub-tag Nat} ;; Day-1 defaults: 0=:requester-buildable, 1=:provider-build-inland,
                                       ;;                 2=:policy-blocked, 3=:discussion
PredId         {:pred-id Nat}
PrimId         {:prim-id Nat}
MethodHash     {:method-hash Nat}
MethodLabel    {:method-label Nat}
Reg            {:reg Nat}
Tick           Nat

;; Schema S3: Bundle Container Quartet (BundleIds)
{:str StreamId, :scp ScopeId, :vw ViewId, :ch ChanId}

;; Schema S4: Stored Values (Val) & Pure Built-In Combinators (PureFnId)
Val      [:nat Nat]
       | [:str String]
       | [:pair Val Val]
       | [:bytes Nat Nat]            ;; [:bytes byteLength contentTag]

PureFnId :id | :mk-pair | :fst | :snd | [:const-nat Nat] | [:tag-with Nat]
;; Deterministic evaluation evalPureFn(fn, args : [Val ...]) -> Val:
;;   :id             -> args[0] if non-empty else [:nat 0]
;;   :mk-pair        -> [:pair args[0] args[1]] (missing slots padded with [:nat 0])
;;   :fst            -> a if args[0] = [:pair a _], else args[0] (or [:nat 0] if empty)
;;   :snd            -> b if args[0] = [:pair _ b], else args[0] (or [:nat 0] if empty)
;;   [:const-nat n]  -> [:nat n]
;;   [:tag-with t]   -> [:pair [:nat t] args[0]] if non-empty else [:nat t]

;; Schema S5: Runtime Actor & Physical Bootstrap Caller
Actor          [:hum HumanId]
             | [:agt AgentId DelId]

CallerIdentity [:human HumanId]
             | [:hum-custodian HumanId]
             | [:scope-custodian ScopeId]

;; Schema S6: Immutable Event Provenance (ProvRoot & Provenance)
ProvRoot   [:human HumanId]
         | [:scope-recovery ScopeId]
         | [:hum-recovery HumanId]
         | :genesis                  ;; Permitted ONLY on genesis seq=0 of F.root.str

Provenance {:root ProvRoot, :chain [DelId ...]}

;; Schema S7: Disjoint Capability Atoms (Cap, CapSet, ScopeCapMap)
Cap :read-data
  | :write-data
  | :emit-ask
  | :invoke-external-io
  | :declassify
  | :delegate-authority
  | :manage-policy
  | :triage-reply
  | :clarify-ask

CapSet      [Cap ...]                ;; allStewardCaps = all 9 Cap atoms above
ScopeCapMap {ScopeId CapSet}
```

### 3.2 Authentication, Session, & Recovery Schemas (Schemas S8–S12)

```edn
;; Schema S8: Tagged Cryptographic Keys, Verifier Config, & Proofs
AuthKey   [:priv-key HumanId Nat]
        | [:scope-rec-key ScopeId Nat]
        | [:hum-rec-key HumanId Nat]

AuthCfg   {:valid Bool, :config-tag Nat}
AuthProof {:key AuthKey, :nonce Nat, :valid-sig Bool}

;; Schema S9: Mutable :base Sign-In Catalog Descriptor (AuthDesc / SignInWaySpec)
{:verifier PrimId, :cfg AuthCfg, :hash MethodHash}

;; Schema S10: Floor-Isolated Per-Human Credential Binding (CredBind / PrincipalAuthBinding)
;; Invariant (validCredBindForHuman F p b):
;;   b.key = [:priv-key p idx] ∧ b.verifier ∈ F.pi-ver ∧ b.cfg.valid = true
{:verifier PrimId, :cfg AuthCfg, :key AuthKey, :method-hash MethodHash}

;; Schema S11: Split Recovery Anchor (RecoveryAnchor) & Scoped Repair Payload (RepairSpec)
;; Invariant for R_scope(scp) (validScopeRecForScope F scp a):
;;   a.key = [:scope-rec-key scp idx] ∧ a.verifier ∈ F.pi-ver ∧ a.cfg.valid = true
;; Invariant for R_human(p) (validHumRecForHuman F p a):
;;   a.key = [:hum-rec-key p idx] ∧ a.verifier ∈ F.pi-ver ∧ a.cfg.valid = true
RecoveryAnchor {:verifier PrimId, :cfg AuthCfg, :key AuthKey}

RepairSpec {:new-catalog-entry  (Option [MethodLabel AuthDesc])   ;; Honored ONLY when scp = F.root.scp
            :new-stewards       (Option [HumanId ...])
            :new-adm            (Option (Option [MethodHash ...]))
            :new-enroll-policy  (Option EnrollPolicy)             ;; Honored ONLY when scp = F.root.scp
            :open-recovery-sess (Option [SessId Tick])}           ;; [recSid ttl], ttl > 0

;; Schema S12: Session Ownership & Session Record
SessOwner     [:human HumanId] | [:rec-anchor ScopeId]

SessionRecord {:sid               SessId
               :owner             SessOwner
               :scope-restriction (Option ScopeId) ;; :none for human; [:some scp] for recovery
               :method-hash       (Option MethodHash)
               :expires-at        Tick}
;; Active at tau iff: (sid ∉ m.revoked-sessions) && (tau < sess.expires-at)
```

### 3.3 Container Metadata, `ScopeState`, `RevRecord`, & `ViewState` Schemas (Schemas S13–S19)

```edn
;; Schema S13: Container Ownership Metadata
StreamMeta {:stream-id StreamId, :scope-id ScopeId}
ViewMeta   {:view-id ViewId, :local-stream StreamId, :scope-id ScopeId}
ChanMeta   {:chan-id ChanId, :target-scope ScopeId, :target-stream StreamId}

;; Schema S14: Eleven-Spectrum Policy Value Schemas
EdgeBind       [:pin Nat] | [:track ChanName]
LocalBind      :inherit | [:override RevId] | :suppress
Visibility     [:priv HumanId] | [:bilateral HumanId HumanId] | [:group ScopeId] | :pub
EnrollMode     :open-enroll | :vouched-invite | :steward-approved
EnrollPolicy   {:mode EnrollMode, :untrusted-quota Nat}
QuotaPolicy    {:default-quota Nat, :overrides {HumanId Nat}}
PromoGov       {:min-approvals Nat, :required-checks [PredId ...]}
WatchMode      :pull-only | :notify-on-change | [:auto-react AgentId DelId]
ExtGrantPolicy [PrimId ...]
DelegationLife [:bounded Nat] | :standing
FuelBudget     Nat

;; Schema S15: PolicyUpdate Union (applied on scope.controlStream)
PolicyUpdate [:set-visibility Visibility]
           | [:set-stewards [HumanId ...]]
           | [:set-admin-login-methods (Option [MethodHash ...])]
           | [:set-enroll-policy EnrollPolicy]
           | [:set-quota-default Nat]
           | [:set-quota-override HumanId Nat]
           | [:set-promo-gov PromoGov]
           | [:set-ext-grant-policy ExtGrantPolicy]
           | [:set-fuel-budget FuelBudget]

;; Schema S16: Materialized Per-Scope State (ScopeState)
{:scope-id            ScopeId
 :control-stream      StreamId
 :vis                 Visibility
 :stewards            [HumanId ...]
 :admin-login-methods (Option [MethodHash ...])
 :read-grants         {HumanId ResolvedGrantCut}
 :group-members       {HumanId ResolvedGrantCut}
 :quota-policy        QuotaPolicy
 :promo-gov           PromoGov
 :ext-grant-policy    ExtGrantPolicy
 :fuel-budget         FuelBudget
 :enroll-policy       EnrollPolicy}

;; Schema S17: Stored Artifact Payloads, Immutable RevRecord, & Multi-Scope RevAnchor
ArtifactPayload [:code Prog]
              | [:query QueryDef]
              | [:auth-desc AuthDesc]
              | [:doc Val]

RevRecord {:rev-id        RevId
           :origin-stream StreamId
           :origin-seq    Nat
           :origin-scope  ScopeId
           :committed-pub Bool             ;; Immutable birth bit: true iff originScope vis == :pub at publish
           :payload       ArtifactPayload
           :direct-deps   [RevId ...]
           :prov          Provenance}

RevAnchor {:stream        StreamId
           :seq           Nat
           :scope         ScopeId
           :committed-pub Bool}            ;; Immutable anchor bit: true iff target scope vis == :pub at anchor time
;; MatState.rev-anchors : {RevId [RevAnchor ...]} (birth anchor from publishRev + re-anchors from commitPromotion)

;; Schema S18: Actor-Filtered Prefix Stream / View State (StreamPrefixState / ViewState)
;; Derived on demand via foldStreamPrefix(rawWriteLogs, localStream, kOpt, visPred)
{:facts      {FactKey [Nat Val]}                   ;; FactKey -> [latestVisibleSeq latestVisibleVal]
 :local-bind {Sym LocalBind}                       ;; Unpresent Sym defaults to :inherit
 :view-edges {ViewId [[ViewId EdgeBind] ...]}      ;; Ordered dependency list per ViewId on this stream
 :pub-chans  {ChanName Nat}}                       ;; Clamped cursors: cursor ≤ |localStream| at publish

;; Schema S19: View Resolution Diagnostics & Result
ResolveDiag   [:cycle-cut ViewId ViewId]           ;; [:cycle-cut fromView toView]
            | [:unauth-edge ViewId]                ;; [:unauth-edge skippedUpstreamView]

ResolveResult [:found RevId [ResolveDiag ...]]
            | [:not-found [ResolveDiag ...]]
            | :unauthorized
```

### 3.4 Per-Stream `GrantCut`, Live Multi-Scope Resolution, & Unified Read Predicates (Schema S20)

Keeping `ScopeId` and `StreamId` un-conflated (`P9`, `P24`), read-history cutoffs are stored per stream rather than as a single scope-wide scalar:

```edn
;; Schema S20: Caller GrantCut Request vs. Log-Recorded ResolvedGrantCut
GrantCut         :full-history
               | :forward-only
               | [:per-stream {StreamId Nat} Nat]  ;; [:per-stream streamCuts defaultCut] (defaultCut := 0)

ResolvedGrantCut {:default-cut Nat
                  :stream-cuts {StreamId Nat}}
```

- **Per-Stream Cutoff Lookup:** `cutForStream(rc, s) = get(rc.stream-cuts, s, rc.default-cut)`.
- **Exact Snapshot Function (`resolveGrantCut(m, liveWriteLogs, scp, controlStream, grantCut) -> ResolvedGrantCut`):**
  1. `:full-history` $\mapsto$ `{:default-cut 0, :stream-cuts {}}` (every stream cut is `0`).
  2. `[:per-stream cuts defCut]` $\mapsto$ `{:default-cut defCut, :stream-cuts cuts}`.
  3. `:forward-only` $\mapsto$ `{:default-cut 0, :stream-cuts cuts}` where `cuts` iterates over **every** registered stream `(s, sm) ∈ m.streams` satisfying:
     `sm.scope-id == scp || scopeVis(m, sm.scope-id) == [:some [:group scp]]`
     and binds `s` to:
     - `len + 1` if `s == controlStream` (accounting for the grant/member event itself being appended at `seq = len` on `controlStream`), or
     - `len` if `s ≠ controlStream`,
     where `len = |get(liveWriteLogs, s, [])|`.
  - **Two Critical Exploit Closures:**
    - *Multi-Scope Group Closure (`Exploit_R2_1`):* Including `scopeVis(m, sm.scope-id) == [:some [:group scp]]` snapshots existing data streams in secondary group-visible scopes when `AddGroupMember(scp, member, :forward-only)` runs, preventing `default-cut = 0` from leaking pre-join group secrets.
    - *Intra-Tool Live-Log Closure (`Exploit_R2_2`):* Passing **live `l.write-logs`** (instead of pre-step `m.raw-write-logs`) during `applyStagedEffectsGo` inside `InvokeTool` ensures facts written earlier in the same tool invocation before `Op.grantAccess(..., :forward-only)` are strictly excluded from the grantee's cut.
    - Streams created strictly *after* the grant are not in `stream-cuts` and resolve to `default-cut = 0`, making all post-grant events on newly created streams readable.

**Unified Cut-Time Read Predicates (`Fold.lean` lines 456–638):**

1. **Coarse Visibility Check (`canReadVis(m, p, vis) -> Bool`):**
   - `[:priv q]` $\mapsto$ `p == q`
   - `[:bilateral p1 p2]` $\mapsto$ `p == p1 || p == p2`
   - `[:group g]` $\mapsto$ `m.scopes[g] = [:some sg]` AND `(p ∈ sg.stewards || sg.group-members[p] ≠ :none)`
   - `:pub` $\mapsto$ `true`.
2. **Coarse Scope Read Check (`canReadScopeHuman(m, p, scp)` & `canReadScopeActor(m, tau, actor, scp)`):**
   - `canReadScopeHuman(m, p, scp)`: `m.scopes[scp] = [:some sc]` AND `(p ∈ sc.stewards || canReadVis(m, p, sc.vis) || sc.read-grants[p] ≠ :none)`.
   - `canReadScopeActor(m, tau, [:hum p], scp)` := `canReadScopeHuman(m, p, scp)`.
   - `canReadScopeActor(m, tau, [:agt a delId], scp)` := `validChain(m, tau, a, delId) = [:some [root effR _]]` AND `(:read-data ∈ get(effR, scp, []))` AND `canReadScopeHuman(m, root, scp)`.
3. **Cut-Time Fact Read Check (`canReadFactHuman(m, p, s, seq)` & `canReadFact(m, tau, actor, s, seq)`):**
   - Lookup `sm = m.streams[s]` and `sc = m.scopes[sm.scope-id]` (if either `:none` $\mapsto$ `false`).
   - For human `p`:
     - If `p ∈ sc.stewards` $\mapsto$ `true`.
     - Else `byVis || byGrant`, where:
       - `byVis` is: `:pub -> true`; `[:priv q] -> (p == q)`; `[:bilateral p1 p2] -> (p == p1 || p == p2)`; `[:group g] -> (m.scopes[g] = [:some sg] && (p ∈ sg.stewards || (sg.group-members[p] = [:some rc] && seq ≥ cutForStream(rc, s))))`.
       - `byGrant` is: `sc.read-grants[p] = [:some rc] && seq ≥ cutForStream(rc, s)`.
   - For agent `[:agt a delId]`:
     `validChain(m, tau, a, delId) = [:some [root effR _]]` AND `(:read-data ∈ get(effR, sm.scope-id, []))` AND `canReadFactHuman(m, root, s, seq)`.
4. **Latest Visible Fact (`latestVisibleFact(m, tau, actor, s, k) -> Option [Nat Val]`):**
   `pf = foldStreamPrefix(m.raw-write-logs, s, :none, λ seq → canReadFact(m, tau, actor, s, seq))`; return `pf.facts[k]`.

### 3.5 Floor-Filtered Derived Queries & Self-Knowledge Export Inventory (Schemas S21–S22)

```edn
;; Schema S21: Derived Query Definition (QueryDef & QueryProj)
QueryProj :all-vals
        | :count-facts
        | [:first-by-key FactKey]
        | [:apply-pure PureFnId [FactKey ...]]

QueryDef  {:target-streams [StreamId ...]
           :proj           QueryProj}

;; Schema S22: Layer Self-Knowledge Export Inventory (ExportInventory)
InventoryEntry  {:sym Sym, :rev-id RevId}
ExportInventory {:entries     [InventoryEntry ...]
                 :floor-prims [PrimId ...]          ;; Always m.piAll = F.piPure ++ F.piVer ++ F.piIO
                 :diags       [ResolveDiag ...]}    ;; Deduplicated cycleCut & unauthEdge diagnostics
```

- **Derived Query Evaluation (`evalQuery(m, tau, actor, q) -> Val`):**
  1. Compute `visibleFacts = foldl(λ acc s → acc ++ map(λ [k [seq v]] → [s k v], foldStreamPrefix(m.raw-write-logs, s, :none, λ seq → canReadFact(m, tau, actor, s, seq)).facts), [], q.target-streams)`.
  2. Evaluate `q.proj` purely over `visibleFacts`:
     - `:all-vals` $\mapsto$ right-fold `[s k v]` into nested `[:pair v acc]` ending in `[:nat 0]`
     - `:count-facts` $\mapsto$ `[:nat |visibleFacts|]`
     - `[:first-by-key k]` $\mapsto$ `v` of first `[s k' v]` with `k' == k`, else `[:nat 0]`
     - `[:apply-pure fn keys]` $\mapsto$ `evalPureFn(fn, map(λ k → firstMatchingValOrNat0(visibleFacts, k), keys))`.
  - Unreadable facts and pre-`GrantCut` facts are stripped **before** projection, guaranteeing unconditional non-interference (`O4, O10`).
- **Self-Knowledge Export Inventory (`exportInventory(m, tau, actor, v) -> Option ExportInventory`):**
  1. Require `m.views[v] = [:some vm]` and `canReadScopeActor(m, tau, actor, vm.scope-id) == true` (else `:none`).
  2. Collect deduplicated candidate symbols `syms = collectVisibleSymsAux(|m.views|, m, tau, actor, v, :none, [])`:
     - If `fuel == 0`, `m.views[cur] == :none`, or `¬canReadScopeActor(m, tau, actor, curVm.scope-id)` $\mapsto$ `[]`.
     - Fold `pf = foldStreamPrefix(m.raw-write-logs, curVm.local-stream, kOpt, λ seq → canReadFact(m, tau, actor, curVm.local-stream, seq))`.
     - Seed `acc0 = dedupList(keys(pf.local-bind))`, `edges = get(pf.view-edges, cur, [])`, `visited' = [cur] ++ visited`.
     - Left-fold `[u bind] ∈ edges` from `acc0`: if `u ∈ visited'` keep `acc`; else let `upPref = [:some k]` (for `[:pin k]`) or `lookupPubChan(m, tau, actor, u, ch)` (for `[:track ch]`) and accumulate `unionUnique(acc, collectVisibleSymsAux(fuel - 1, m, tau, actor, u, upPref, visited'))`.
  3. Keep `{:sym sym, :rev-id r}` for every `sym ∈ syms` where `resolveView(m, tau, actor, v, sym, :none) == [:found r _]`.
  4. Scan deduplicated diagnostics `diags = dedupList(scanViewDiagsAux(|m.views|, m, tau, actor, v, :none, []))`:
     - If `fuel == 0` or `m.views[cur] == :none` $\mapsto$ `[]`; if `¬canReadScopeActor(m, tau, actor, curVm.scope-id)` $\mapsto$ `[[:unauth-edge cur]]`.
     - Fold `pf` at `kOpt`, let `edges = get(pf.view-edges, cur, [])`, `visited' = [cur] ++ visited`, and left-fold `[u bind] ∈ edges` from `[]`:
       - If `u ∈ visited'` $\mapsto$ `acc ++ [[:cycle-cut cur u]]`;
       - Else if `m.views[u] == :none` $\mapsto$ `acc`;
       - Else if `¬canReadScopeActor(m, tau, actor, uVm.scope-id)` $\mapsto$ `acc ++ [[:unauth-edge u]]`;
       - Else recurse with `upPref` and `visited'`: `acc ++ scanViewDiagsAux(fuel - 1, m, tau, actor, u, upPref, visited')`.
  5. Return `[:some {:entries entries, :floor-prims m.piAll, :diags diags}]`.

### 3.6 Execution, Protocol, Promotion, Delegation, Watch, Log, & World Schemas (Schemas S23–S38)

```edn
;; Schema S23: Stored Code-as-Data Program AST (Op & Prog)
Op   [:read-fact StreamId FactKey Reg]
   | [:compute-pure PureFnId [Reg ...] Reg]
   | [:write-fact StreamId FactKey Reg]
   | [:submit-ask ChanId TaskReq Visibility Reg]
   | [:call-external PrimId Reg StreamId FactKey Reg]  ;; [π argReg obsStream factKey dstReg]
   | [:mint-delegate AgentId ScopeCapMap DelegationLife (Option Tick)]
   | [:update-policy ScopeId PolicyUpdate]
   | [:grant-access ScopeId HumanId GrantCut]
   | [:forge-ext-obs StreamId PrimId Val Val]          ;; Always unconditionally refused

Prog [Op ...]

;; Schema S24: 7-Dimension Invocation Capability Handle (CapHandle), DestTarget, & TVal
DestTarget [:to-stream StreamId] | [:to-chan ChanId] | [:to-ext-io PrimId]

CapHandle  {:read-slices   [[StreamId FactKey] ...]
            :write-targets [[StreamId FactKey] ...]
            :ask-chans     [[ChanId Visibility] ...]   ;; [chan maxVisCeiling]
            :ext-io        [[PrimId StreamId] ...]     ;; [extPrim authorizedObsStream]
            :declassify    [[ScopeId DestTarget] ...]
            :delegate-caps (Option ScopeCapMap)
            :manage-policy [ScopeId ...]}              ;; Strictly disjoint from :write-targets

TVal       {:val Val, :taint [ScopeId ...]}

;; Schema S25: Multi-Scope Delegation Record (Delegation)
{:del-id     DelId
 :grantor    Actor                  ;; [:hum root] when :parent = :none; [:agt parAg parDel] when [:some parDel]
 :grantee    AgentId
 :parent     (Option DelId)
 :caps       ScopeCapMap            ;; {ScopeId [Cap ...]}
 :life       DelegationLife         ;; [:bounded limit] | :standing
 :expires-at (Option Tick)}

;; Schema S26: Inbound Ask, Typed Requirement, Triage Pointers, & 3-Boundary Triage
TaskReq    {:tag TaskTag, :req-prims [PrimId ...], :req-ext-prims [PrimId ...]}
AskStatus  :open-ask | :triaged

AskRecord  {:ask-id     AskId
            :chan       ChanId
            :requester  HumanId
            :prov       Provenance
            :vis        Visibility
            :req        TaskReq
            :payload    Val
            :parent-ref (Option [ChanId AskId])
            :status     AskStatus}

ExportPtr  [:rev-ptr RevId]
         | [:view-sym-ptr ViewId Sym]
         | [:fact-ptr StreamId FactKey]

WatchRef   {:stream StreamId}

FloorGapWitness [:missing-primitive PrimId]
              | [:bound-obstruction ObsId]

TriageBoundary  [:answerable-now ExportPtr]
              | [:in-land WorkflowSubTag [ExportPtr ...] (Option WatchRef)]
              | [:floor-escalation FloorGapWitness]

;; Schema S27: ReplyRecord, TriageRecord, & Channel-Bound FloorObstruction
ReplyRecord      {:ask-id AskId, :chan ChanId, :boundary TriageBoundary, :prov Provenance}
TriageRecord     {:chan ChanId, :ask-id AskId, :boundary TriageBoundary, :prov Provenance}
FloorObstruction {:obs-id       ObsId
                  :bound-chan   ChanId
                  :bound-ask-id AskId
                  :bound-req    TaskReq
                  :reason       Nat}

;; Schema S28: Content-Addressed Exact-Bundle Promotion Proposal & ApprovalKey
PromotionProposal {:prop-id  PropId
                   :chan     ChanId
                   :proposer HumanId
                   :bundle   [[Sym RevId] ...]
                   :prov     Provenance}

ApprovalKey       {:chan ChanId, :prop-id PropId, :bundle [[Sym RevId] ...]}

;; Schema S29: Watch Subscriptions & Async Notification / Reactive Envelopes
WatchTarget [:watch-stream StreamId] | [:watch-chan ChanId]

WatchSub    {:wid WatchId, :subscriber Actor, :target WatchTarget, :mode WatchMode}

;; Note on :event-seq semantics:
;;   When :target = [:watch-stream s], :event-seq is the 0-based WriteEvent.seq in writeLogs[s].
;;   When :target = [:watch-chan c],   :event-seq is askId.id (looked up via asks[[c {:ask-id eventSeq}]]).
NotifyEnv   {:wid WatchId, :subscriber HumanId, :target WatchTarget, :event-seq Nat}

ReactEnv    {:wid          WatchId
             :agent-id     AgentId
             :agent-del-id DelId
             :target       WatchTarget
             :event-seq    Nat
             :fuel         Nat}      ;; Invariant: fuel ≥ 1

;; Schema S30: External Principal Observation Log Entries (Observation)
Observation [:obs-fact StreamId FactKey Val]
          | [:obs-query Val]
          | [:obs-resolve ViewId Sym ResolveResult]
          | [:obs-inventory ViewId ExportInventory]
          | [:obs-ask ChanId AskRecord]
          | [:obs-reply ChanId ReplyRecord]
          | [:obs-watch-stream StreamId Nat (Option Val)]
          | [:obs-watch-chan ChanId AskId]

;; Schema S31: WritePayload (18 Variants) & WriteEvent
WritePayload [:init-bundle ScopeId HumanId Visibility ViewId [[ViewId EdgeBind] ...]
                           ChanId [HumanId ...] PromoGov Nat FuelBudget (Option EnrollPolicy)]
           | [:init-extra-stream ScopeId]
           | [:create-view ViewId ScopeId [[ViewId EdgeBind] ...]]
           | [:append-fact FactKey Val]
           | [:attested-ext-obs PrimId Val Val FactKey]        ;; [π arg obs factKey]
           | [:publish-rev RevId ArtifactPayload [RevId ...] Bool (Option Sym)]
           | [:reanchor-rev RevId Bool (Option Sym)]
           | [:publish-channel ChanName Nat]
           | [:set-local-bind Sym LocalBind]
           | [:add-dep-edge ViewId ViewId EdgeBind]
           | [:remove-dep-edge ViewId ViewId]
           | [:publish-auth-catalog MethodLabel AuthDesc]
           | [:update-policy PolicyUpdate]
           | [:grant-access HumanId ResolvedGrantCut]
           | [:revoke-access HumanId]
           | [:add-group-member HumanId ResolvedGrantCut]
           | [:remove-group-member HumanId]
           | [:record-triage ChanId AskId TriageBoundary]

WriteEvent {:seq Nat, :prov Provenance, :payload WritePayload}

;; Schema S32: AuthEvent (15 Variants)
AuthEvent [:enroll-principal HumanId CredBind RecoveryAnchor Provenance]
        | [:vouch-principal HumanId HumanId Provenance]        ;; [voucher target prov]
        | [:approve-enroll HumanId HumanId Provenance]         ;; [steward target prov]
        | [:bind-cred HumanId CredBind Provenance]
        | [:revoke-cred HumanId CredBind Provenance]
        | [:open-session SessionRecord]
        | [:revoke-session SessId]
        | :clock-tick
        | [:init-scope-recovery ScopeId RecoveryAnchor]
        | [:rotate-scope-recovery ScopeId (Option RecoveryAnchor) Provenance]
        | [:grant-delegation Delegation]
        | [:revoke-delegation DelId Provenance]
        | [:record-del-use [DelId ...]]
        | [:record-floor-obstruction FloorObstruction]
        | [:register-watch WatchSub]

;; Schema S33: ChanEvent (7 Variants)
ChanEvent [:submit-ask AskRecord]
        | [:clarify-ask AskId TaskReq Val Provenance]          ;; [askId newReq extraPayload prov]
        | [:reply-ask ReplyRecord]
        | [:propose-promotion PromotionProposal]
        | [:approve-promotion PropId [[Sym RevId] ...] HumanId Provenance]
        | [:record-check-pass PropId [[Sym RevId] ...] PredId Provenance]
        | [:commit-promotion PropId [[Sym RevId] ...] Provenance]

;; Schema S34: EscEvent (Outside Softland Repo Escalation Record)
EscEvent {:chan ChanId, :ask-id AskId, :req TaskReq, :witness FloorGapWitness, :prov Provenance}

;; Schema S35: StagedEffect (Internal to Confined InvokeTool Execution)
StagedEffect [:stage-write-fact StreamId FactKey Val]
           | [:stage-submit-ask ChanId TaskReq Visibility Val]
           | [:stage-ext-obs StreamId PrimId Val Val FactKey]
           | [:stage-mint-delegate AgentId ScopeCapMap DelegationLife (Option Tick)]
           | [:stage-update-policy ScopeId PolicyUpdate]
           | [:stage-grant-access ScopeId HumanId GrantCut]

;; Schema S36: Partitioned System Actions (Act = ExtAct | AutoAct | DeliverAct)
Act [:ext ExtAct] | [:auto AutoAct] | [:deliver DeliverAct]    ;; Full signatures in Section 6

;; Schema S37: Complete Materialized State (MatState — Output of fold(F, logs))
{:floor-pi-pure       [PrimId ...]
 :floor-pi-ver        [PrimId ...]
 :floor-pi-io         [PrimId ...]
 :floor-b-max         Nat
 :floor-q-cap         Nat
 :floor-m-pay         Nat
 :root-ids            BundleIds
 :raw-write-logs      {StreamId [WriteEvent ...]}
 ;; Folded from authLog:
 :clock               Tick
 :creds               {HumanId [CredBind ...]}
 :hum-recs            {HumanId RecoveryAnchor}
 :scope-recs          {ScopeId RecoveryAnchor}
 :vouched             {HumanId [HumanId ...]}                  ;; target -> deduplicated [voucher ...]
 :approved-enrolls    [HumanId ...]
 :sessions            {SessId SessionRecord}
 :revoked-sessions    [SessId ...]
 :delegations         [Delegation ...]
 :revoked-dels        [DelId ...]
 :del-uses            {DelId Nat}
 :obstructions        [FloorObstruction ...]
 :watches             [WatchSub ...]
 ;; Folded from writeLogs:
 :scopes              {ScopeId ScopeState}
 :streams             {StreamId StreamMeta}
 :views               {ViewId ViewMeta}
 :chans               {ChanId ChanMeta}
 :revs                {RevId RevRecord}
 :rev-anchors         {RevId [RevAnchor ...]}
 :auth-catalog        {MethodLabel AuthDesc}
 :triage-records      [TriageRecord ...]
 ;; Folded from inboundChanLogs:
 :asks                {[ChanId AskId] AskRecord}
 :replies             {[ChanId AskId] [ReplyRecord ...]}
 :proposals           {[ChanId PropId] PromotionProposal}
 :committed-proposals [[ChanId PropId] ...]
 :approvals           {ApprovalKey [HumanId ...]}
 :check-passes        {ApprovalKey [PredId ...]}
 ;; Folded from outsideEscalationLog:
 :escalations         [EscEvent ...]}

;; Schema S38: Complete Runtime World Configuration (World)
{:F        FloorConfig
 :logs     Logs
 :tau      Tick
 :q-notify [NotifyEnv ...]
 :q-react  [ReactEnv ...]
 :obs-buf  {HumanId [Observation ...]}
 :E        (PrimId -> Val -> Val)}
```

### 3.7 Exact Event Fold Rules (`applyAuthEvent`, `applyWriteEvent`, `applyChanEvent`, `applyPrefixWrite`)

1. **`applyAuthEvent(m, ev)`:**
   - `[:enroll-principal p bind rec _]`: inserts `bind` uniquely into `m.creds[p]`; sets `m.hum-recs[p] := rec`.
   - `[:vouch-principal voucher target _]`: inserts `voucher` uniquely into `m.vouched[target]`.
   - `[:approve-enroll _ target _]`: inserts `target` uniquely into `m.approved-enrolls`.
   - `[:bind-cred p bind _]`: sets `m.creds := assocSet(m.creds, p, insertUnique(bind, get(m.creds, p, [])))`.
   - `[:revoke-cred p bind _]`: sets `m.creds := assocSet(m.creds, p, eraseAll(bind, get(m.creds, p, [])))` — **strictly retaining key `p` mapped to `[]` (`m.creds[p] == [:some []]`) even when the last credential is revoked, NEVER erasing key `p` via `assocErase`!** *(Retaining `p ↦ []` ensures `isEnrolled(m, p)` stays permanently `true` once enrolled, preventing attackers from re-enrolling `p` via `EnrollPrincipal` after last-credential revocation while preserving `RecoverPrincipal` on `p`.)*
   - `[:open-session sess]`: sets `m.sessions[sess.sid] := sess`.
   - `[:revoke-session sid]`: inserts `sid` uniquely into `m.revoked-sessions`.
   - `:clock-tick`: sets `m.clock := m.clock + 1`.
   - `[:init-scope-recovery scp anc]`: sets `m.scope-recs[scp] := anc`.
   - `[:rotate-scope-recovery scp [:some anc] _]`: sets `m.scope-recs[scp] := anc`; `[:rotate-scope-recovery scp :none _]`: erases key `scp` from `m.scope-recs`.
   - `[:grant-delegation del]`: appends `del` to `m.delegations`.
   - `[:revoke-delegation delId _]`: inserts `delId` uniquely into `m.revoked-dels`.
   - `[:record-del-use chain]`: for every `d ∈ chain`, sets `m.del-uses[d] := get(m.del-uses, d, 0) + 1`.
   - `[:record-floor-obstruction obs]`: appends `obs` to `m.obstructions`.
   - `[:register-watch sub]`: appends `sub` to `m.watches`.

2. **`applyWriteEvent(s, m, ev)`:**
   - `[:init-bundle scp _ vis vw _ ch stewards promoGov quotaDef fuelBudget enrollOpt]`:
     initializes `ScopeState` for `scp` (`:control-stream s`, `:admin-login-methods :none`, `:read-grants {}`, `:group-members {}`, `:quota-policy {:default-quota quotaDef, :overrides {}}`, `:ext-grant-policy []`, `:enroll-policy` defaulting to `{:mode :open-enroll, :untrusted-quota 4}` when `enrollOpt = :none`), registers `m.streams[s]`, `m.views[vw]`, and `m.chans[ch]`.
   - `[:init-extra-stream scp]`: registers `m.streams[s] := {:stream-id s, :scope-id scp}`.
   - `[:create-view v scp _]`: registers `m.views[v] := {:view-id v, :local-stream s, :scope-id scp}`.
   - `[:publish-rev r payload directDeps committedPub _]`: if `m.streams[s] = [:some sm]`, inserts `RevRecord` into `m.revs[r]` (if not already present) and appends `{:stream s, :seq ev.seq, :scope sm.scope-id, :committed-pub committedPub}` to `m.rev-anchors[r]`.
   - `[:reanchor-rev r committedPub _]`: if `m.streams[s] = [:some sm]`, appends `{:stream s, :seq ev.seq, :scope sm.scope-id, :committed-pub committedPub}` to `m.rev-anchors[r]`.
   - `[:publish-auth-catalog label desc]`: **only if `s == m.root-ids.str`**, sets `m.auth-catalog[label] := desc`.
   - `[:update-policy upd]`, `[:grant-access p cut]`, `[:revoke-access p]`, `[:add-group-member p cut]`, `[:remove-group-member p]`: **only if `m.streams[s] = [:some sm]`, `m.scopes[sm.scope-id] = [:some sc]`, and `sc.control-stream == s`**, updates `sc` accordingly (`set`/`erase` on `read-grants` or `group-members`, or `applyPolicyUpdate(sc, upd)`).
   - `[:record-triage c askId boundary]`: appends `{:chan c, :ask-id askId, :boundary boundary, :prov ev.prov}` to `m.triage-records`.
   - `[:append-fact ...]`, `[:attested-ext-obs ...]`, `[:publish-channel ...]`, `[:set-local-bind ...]`, `[:add-dep-edge ...]`, `[:remove-dep-edge ...]`: no change to top-level `MatState` metadata (materialized per-reader via `foldStreamPrefix`).

3. **`applyPrefixWrite(st, ev)` (inside `foldStreamPrefix`):**
   - `[:init-bundle _ _ _ vw initEdges ...]` $\mapsto$ `st.view-edges[vw] := initEdges`.
   - `[:create-view v _ edges]` $\mapsto$ `st.view-edges[v] := edges`.
   - `[:append-fact k v]` $\mapsto$ `st.facts[k] := [ev.seq v]`.
   - `[:attested-ext-obs _ _ obs factKey]` $\mapsto$ `st.facts[factKey] := [ev.seq obs]`.
   - `[:publish-rev r _ _ _ [:some sym]]` or `[:reanchor-rev r _ [:some sym]]` $\mapsto$ `st.local-bind[sym] := [:override r]` (no-op on `st` if `:none`).
   - `[:publish-channel ch cursor]` $\mapsto$ `st.pub-chans[ch] := cursor`.
   - `[:set-local-bind sym bind]` $\mapsto$ `st.local-bind[sym] := bind`.
   - `[:add-dep-edge v target bind]` $\mapsto$ removes any existing `[u _]` with `u == target` from `get(st.view-edges, v, [])` and appends `[target bind]` at the tail.
   - `[:remove-dep-edge v target]` $\mapsto$ filters out `[u _]` with `u == target` from `get(st.view-edges, v, [])`.

4. **`applyChanEvent(c, m, ev)`:**
   - `[:submit-ask ask]` $\mapsto$ `m.asks[[c ask.ask-id]] := ask`.
   - `[:clarify-ask askId newReq extraPayload _]` $\mapsto$ if `m.asks[[c askId]] = [:some ask]`, updates `ask.req := newReq` and `ask.payload := [:pair ask.payload extraPayload]`.
   - `[:reply-ask reply]` $\mapsto$ sets `m.asks[[c reply.ask-id]].status := :triaged` (if present) and appends `reply` to `m.replies[[c reply.ask-id]]`.
   - `[:propose-promotion prop]` $\mapsto$ `m.proposals[[c prop.prop-id]] := prop`.
   - `[:approve-promotion propId bundle approver _]` $\mapsto$ inserts `approver` uniquely into `m.approvals[{:chan c, :prop-id propId, :bundle bundle}]`.
   - `[:record-check-pass propId bundle pred _]` $\mapsto$ inserts `pred` uniquely into `m.check-passes[{:chan c, :prop-id propId, :bundle bundle}]`.
   - `[:commit-promotion propId _ _]` $\mapsto$ inserts `[c propId]` uniquely into `m.committed-proposals`.

5. **Basic Materialized Lookups (`Fold.lean:392–447`):**
   Every transition and predicate reads `MatState` through these exact total lookup functions:
   - `m.piAll := m.floor-pi-pure ++ m.floor-pi-ver ++ m.floor-pi-io`
   - `scopeExists(m, scp) := (m.scopes[scp] ≠ :none)`
   - `streamExists(m, s) := (m.streams[s] ≠ :none)`
   - `viewExists(m, v) := (m.views[v] ≠ :none)`
   - `chanExists(m, c) := (m.chans[c] ≠ :none)`
   - `revExists(m, r) := (m.revs[r] ≠ :none)`
   - `isEnrolled(m, p) := (m.creds[p] ≠ :none)` *(tests key presence in `m.creds`; remains `true` even when `m.creds[p] == [:some []]` after revoking all active credentials)*
   - `isSteward(m, scp, p) := (m.scopes[scp] = [:some sc] && p ∈ sc.stewards)`
   - `scopeVis(m, scp) := [:some sc.vis]` if `m.scopes[scp] = [:some sc]`, else `:none`
   - `streamScope(m, s) := [:some sm.scope-id]` if `m.streams[s] = [:some sm]`, else `:none`
   - `scopeControlStream(m, scp) := [:some sc.control-stream]` if `m.scopes[scp] = [:some sc]`, else `:none`
   - `streamLen(m, s) := |get(m.raw-write-logs, s, [])|`
   - `lookupDel(m, delId) :=` first `d ∈ m.delegations` with `d.del-id == delId` (`[:some d]` or `:none`)
   - `lookupDelUses(m, delId) := get(m.del-uses, delId, 0)`
   - `allViewIds(m) := keys(m.views)`, `allScopeIds(m) := keys(m.scopes)`, `allStreamIds(m) := keys(m.streams)`, `allChanIds(m) := keys(m.chans)`.

### 3.8 Unified Table of All 11 Parameterized Policy Spectrums & Day-1 Mutable Defaults (`M4`, `O14`)

All 13 safety invariants (`O1–O13`) hold across the full Cartesian product of the 11 mutable policy spectrums (`Safe_SpectrumUniformity` & `Safe_O14_PolicyUpdatesPreserveFullSafety`):

| # | Policy Spectrum | Schema / Domain | Where Stored & How Mutated | Hard Floor Ceiling / Invariant | Day-1 Mutable Default |
|---|---|---|---|---|---|
| **1** | **Dependency Edge Binding** (`P13`) | `EdgeBind`: `[:pin cursor] \| [:track chanName]` | `StreamPrefixState.view-edges[v]`; mutated via `CreateBundle`, `CreateViewOnStream`, `AddDepEdge`, `RemoveDepEdge` | `PublishChannel` enforces `cursor ≤ streamLen(localStream)` | `[:track {:chan-name 0}]` (`:stable` channel of `:base`) |
| **2** | **Per-Symbol Local Overlay** (`P14–P15`) | `LocalBind`: `:inherit \| [:override RevId] \| :suppress` | `StreamPrefixState.local-bind[sym]`; mutated via `SetLocalBind`, `PublishRev`, `CommitPromotion` | Non-bypassable `PromoGov` + `canReadBundle` + `revsClosedWithoutReanchor` on non-private `:override` | `:inherit` (unbound keys fall through to upstream edges) |
| **3** | **Scope & Ask Visibility** (`P23`) | `Visibility`: `[:priv p] \| [:bilateral p1 p2] \| [:group scp] \| :pub` | `ScopeState.vis` (`UpdatePolicy [:set-visibility ...]`) & `AskRecord.vis` (`SubmitAsk`, `ForwardAsk`) | `ForwardAsk` & `Op.submitAsk` enforce principal-preserving `visLeq`; `:pub` birth stamps immutable `committed-pub = true` | Personal scope: `[:priv owner]`; `:base`: `:pub`; inbound asks: `[:bilateral requester steward]` |
| **4** | **Per-Stream Read-Grant History Cut** (`P24`) | `GrantCut`: `:full-history \| :forward-only \| [:per-stream cuts defCut]` $\to$ `ResolvedGrantCut` | `ScopeState.read-grants[p]` & `group-members[p]`; mutated via `GrantAccess`, `RevokeAccess`, `AddGroupMember`, `RemoveGroupMember` | `:forward-only` snapshots all `scp` & `[:group scp]` streams against live `writeLogs`; enforced across all 7 read/view/query/watch paths | `:forward-only` for bilateral/watch grants; `:full-history` (`0`) optional for shared groups |
| **5** | **Principal Enrollment Admission** (`P20`) | `EnrollPolicy`: `{:mode (:open-enroll \| :vouched-invite \| :steward-approved), :untrusted-quota Nat}` | `ScopeState(F.root.scp).enroll-policy`; mutated via `UpdatePolicy [:set-enroll-policy ...]` or `RecoverScope` | Fresh `pFresh ∉ creds`; admitted-only `canVouchBySession`; `:steward-approved` strictly ignores peer vouches | `{:mode :open-enroll, :untrusted-quota 4}` (steward-mutable) |
| **6** | **Inbound Per-Sender Ask Quota** (`P30`) | `QuotaPolicy`: `{:default-quota Nat, :overrides {HumanId Nat}}` (`0` = closed) | `ScopeState.quota-policy`; mutated via `UpdatePolicy [:set-quota-default ...]` / `[:set-quota-override p q]` | Strictly per-sender (`ask.prov.root`), clamped by `min(rawQ, F.q-cap)` and `payloadBytes ≤ F.m-pay` | `{:default-quota 16, :overrides {}}` (clamped by `F.q-cap`) |
| **7** | **Promotion Governance** (`P36`) | `PromoGov`: `{:min-approvals Nat, :required-checks [PredId ...]}` | `ScopeState.promo-gov`; mutated via `UpdatePolicy [:set-promo-gov ...]` | Refuses direct `PublishRev`/`SetLocalBind` whenever `minApprovals > 0 ∨ requiredChecks ≠ []`; exact-bundle `ApprovalKey` + one-shot `committedProposals` | Personal scopes: `{:min-approvals 0, :required-checks []}`; `:base` & shared groups: `{:min-approvals 1, :required-checks []}` |
| **8** | **Watch Delivery Mode** (`P33`) | `WatchMode`: `:pull-only \| :notify-on-change \| [:auto-react AgentId DelId]` | `MatState.watches`; registered via `RegisterWatch` | `watchTargetAllowed` + `watchModeAllowed` (ancestor ownership of `DelId` on `:auto-react`) + cut-time re-verification | `:notify-on-change` (automated reaction opt-in) |
| **9** | **External-Effect Invocation Allowlist** (`P38`) | `ExtGrantPolicy`: `[PrimId ...]` | `ScopeState.ext-grant-policy`; mutated via `UpdatePolicy [:set-ext-grant-policy ...]` | Intersected with `F.pi-io`, `CapHandle.ext-io`, caller `:invoke-external-io` + `:write-data` on `obsStream`, & taint `Declassify` | `[]` (`pure-only`) |
| **10** | **Delegation Lifespan** (`P42`) | `DelegationLife`: `[:bounded limit] \| :standing` (`[:bounded 1]` = single-act) | `MatState.delegations`; created via `GrantDelegation` or `Op.mintDelegate` | Ancestor usage increments across **all** links in `chain` (`recordDelUse`); expiry clamping `tc ≤ tp`; immediate transitive revocation | Scope-narrow revocable `:standing` |
| **11** | **Per-Scope Reaction Fuel Budget** (`P44`) | `FuelBudget`: `Nat` (`0` = manual-only / zero automated chaining) | `ScopeState.fuel-budget`; mutated via `CreateBundle` or `UpdatePolicy [:set-fuel-budget b]` | Clamped to `min(b, F.b-max)`; evaluated on **post-effect** `fold(F, l')` per target scope across both `ExtAct` and `AutoAct` | `8` (clamped to `min(8, F.b-max)`) |

---

## 4. Capability-Scoped Code-as-Data Execution & External-World I/O Seam (`O1, O5`)

### 4.1 Seven-Dimension `InvocationCapHandle` & Strict Dimension Disjointness (`M8`, `P21–P22`)

Stored code-as-data (`RevRecord` with `:payload [:code Prog]`) carries **zero** ambient authority of either the revision's author or the invoking caller. Every `InvokeTool` invocation supplies an explicit 7-dimension `CapHandle` (Schema S24):

| Dimension | Field & Type | Authorized `Op`s | Day-1 Default (`defaultCapHandle`) |
|---|---|---|---|
| **1. Read Slices** | `:read-slices [[StreamId FactKey] ...]` | `[:read-fact s k dst]` | Caller-selected `reads` |
| **2. Write Targets** | `:write-targets [[StreamId FactKey] ...]` | `[:write-fact s k src]` **ONLY** (never policy or delegation!) | Caller-selected `writes` |
| **3. Ask Channels & Visibility Ceiling** | `:ask-chans [[ChanId Visibility] ...]` | `[:submit-ask c req vis reg]` with `visLeq(vis, maxVis)` | `[]` (when granted, day-1 `maxVis` default is `:bilateral`) |
| **4. External I/O & Destination Stream** | `:ext-io [[PrimId StreamId] ...]` | `[:call-external π argReg obsStream fk dst]` | `[]` (`pure-only`) |
| **5. Explicit Scope Declassification** | `:declassify [[ScopeId DestTarget] ...]` | Releases non-`:pub` register taint from `ScopeId` to `DestTarget` | `[]` (zero cross-scope exfiltration) |
| **6. Sub-Delegation Ceiling** | `:delegate-caps (Option ScopeCapMap)` | `[:mint-delegate grantee caps life tExp]` (`caps ⊆ capCeil`) | `:none` |
| **7. Policy Management Scopes** | `:manage-policy [ScopeId ...]` | `[:update-policy scp upd]`, `[:grant-access scp p cut]` | `[]` |

**Hard Disjointness Law (`O5(a)`):** `:write-targets`, `:manage-policy`, and `:delegate-caps` are strictly orthogonal. Granting `:write-targets` on `(s, k)` inside scope `S` **never** authorizes `[:update-policy S ...]`, `[:grant-access S ...]`, or `[:mint-delegate ...]`.

### 4.2 Pre-Invocation Attenuation & `adminLoginMethods` Gates (`checkCapHandle`)

Define live principal capabilities on scope `scp`:
- **`humanRights(m, p, scp) -> CapSet`:**
  - If `m.scopes[scp] = :none` $\mapsto$ `[]`.
  - If `p ∈ sc.stewards` $\mapsto$ `allStewardCaps` (all 9 `Cap` atoms).
  - Else $\mapsto$ `(if canReadScopeHuman(m, p, scp) then [:read-data] else []) ++ (if isEnrolled(m, p) then [:emit-ask :clarify-ask] else [])`.
- **`actorRights(m, tau, actor, scp) -> CapSet`:**
  - For `[:hum p]` $\mapsto$ `humanRights(m, p, scp)`.
  - For `[:agt a delId]` $\mapsto$ `get(effR, scp, [])` when `validChain(m, tau, a, delId) = [:some [_ effR _]]`, else `[]`.
- **`actorHasCap(m, tau, actor, scp, cap)`:** `cap ∈ actorRights(m, tau, actor, scp)`.
- **`canWriteStream(m, tau, actor, s)`:** `streamScope(m, s) = [:some scp] && actorHasCap(m, tau, actor, scp, :write-data)`.

Before executing instruction `0` of `prog`, tool invocation (`E43 ExtAct.InvokeTool` and `AA17 AgentAction.InvokeTool`) enforces **three** atomic pre-gates:
1. **Artifact Readability & Type Check (Both `E43` & `AA17`):** `canReadRev(m, tau, actor, revId) == true` AND `m.revs[revId] = [:some revRec]` with `revRec.payload == [:code prog]`.
2. **Human `adminLoginMethods` Gate (`E43` Human Sessions Only):** `capHandlePassesAdminLogin(m, sess.method-hash, h) == true` (Section 2.3 Tier 1).
3. **7-Dimension Handle Attenuation Gate (`checkCapHandle(F, m, tau, actor, h) == true` — Enforced Inside `execProg` on Both `E43` & `AA17`, Even When `prog == []`):**
   - `okReads`: `∀ [s _] ∈ h.read-slices`: `streamScope(m, s) = [:some scp] && canReadScopeActor(m, tau, actor, scp)`.
   - `okWrites`: `∀ [s _] ∈ h.write-targets`: `canWriteStream(m, tau, actor, s)`.
   - `okAsks`: `∀ [c _] ∈ h.ask-chans`: `m.chans[c] = [:some cm] && actorHasCap(m, tau, actor, cm.target-scope, :emit-ask)`.
   - `okExtIO`: `∀ [π obsS] ∈ h.ext-io`: `streamScope(m, obsS) = [:some scp]`, `m.scopes[scp] = [:some sc]`, `π ∈ F.pi-io`, `π ∈ sc.ext-grant-policy`, `canWriteStream(m, tau, actor, obsS)`, AND `actorHasCap(m, tau, actor, scp, :invoke-external-io)`.
   - `okDeclassify`: `∀ [scp _] ∈ h.declassify`: `actorHasCap(m, tau, actor, scp, :declassify)`.
   - `okDelegate`: if `h.delegate-caps = :none` then `true`; if `[:some capCeil]` then `∀ [scp caps] ∈ capCeil: actorHasCap(m, tau, actor, scp, :delegate-authority) && (caps ⊆ actorRights(m, tau, actor, scp))`.
   - `okManage`: `∀ scp ∈ h.manage-policy`: `actorHasCap(m, tau, actor, scp, :manage-policy)`.

### 4.3 Small-Step `Prog` Execution, Principal-Preserving `visLeq`, & Scope Taint (`execProg`)

**Top-Level Program Evaluator (`execProg(F, m, tau, actor, root, h, E, prog) -> Option [StagedEffect ...]` — `Exec.lean:198–211`):**
1. **Mandatory Entry Gate (Enforced Unconditionally on Both `E43` & `AA17`, Even When `prog == []`):**
   If `¬checkCapHandle(F, m, tau, actor, h)`, immediately return `:none`!
2. **Instruction Loop (`execProgLoop`):** Starting from `initExecState = {:regs {}, :staged []}`, evaluate `[op & rest]` left-to-right via `execOp(F, m, tau, actor, root, h, E, st, op)`:
   - If `prog == []` $\mapsto$ return `[:some st.staged]`.
   - If `execOp` returns `:none` $\mapsto$ abort immediately and return `:none`.
   - If `execOp` returns `[:some st']` $\mapsto$ continue with `st'` on `rest`.

1. **Scope Taint Seeding (`scopeTaint(m, scp) -> [ScopeId ...]`):**
   - If `scopeVis(m, scp) == [:some :pub]` $\mapsto$ `[]` (public data carries zero confidential scope taint).
   - Otherwise $\mapsto$ `[scp]`.
2. **Taint Release Predicates:**
   - `taintAllowedForStream(h, destScp, destStream, taint)`: `∀ scp ∈ taint: (scp == destScp) || ([scp [:to-stream destStream]] ∈ h.declassify)`.
   - `taintAllowedForChan(h, c, taint)`: `∀ scp ∈ taint: ([scp [:to-chan c]] ∈ h.declassify)`.
   - `taintAllowedForExtIO(h, π, obsScp, obsStream, taint)`: `∀ scp ∈ taint: ([scp [:to-ext-io π]] ∈ h.declassify) && ((scp == obsScp) || ([scp [:to-stream obsStream]] ∈ h.declassify))`.
3. **Principal-Preserving Visibility Partial Order (`visLeq(v1, v2) -> Bool`):**
   - Returns `true` iff `v1 == v2`, OR `v2 == :pub`, OR (`v1 == [:priv p]` AND `v2 == [:bilateral p1 p2]` with `(p == p1 || p == p2)`).
   - Returns `false` in all other cases (preventing a hostile tool granted `maxVis = [:bilateral u_i steward]` from emitting `[:bilateral u_i attacker]` or `:pub`!).

**Exact Per-Instruction Operational Rules (`execOp(F, m, tau, actor, root, h, E, st, op) -> Option ExecState`):**
- **`[:read-fact s k dst]`:** Requires `[s k] ∈ h.read-slices`, `streamScope(m, s) = [:some scp]`, and `latestVisibleFact(m, tau, actor, s, k) = [:some [_ v]]` (enforcing `canReadFact` and per-stream `GrantCut`!). Sets `st.regs[dst] := {:val v, :taint scopeTaint(m, scp)}`.
- **`[:compute-pure fn srcs dst]`:** Requires every `r ∈ srcs` present in `st.regs`. Collects `vals = [st.regs[r].val ...]` and union `ts = ⋃_{r ∈ srcs} st.regs[r].taint`. Sets `st.regs[dst] := {:val evalPureFn(fn, vals), :taint ts}`.
- **`[:write-fact s k src]`:** Requires `[s k] ∈ h.write-targets`, `streamScope(m, s) = [:some destScp]`, `st.regs[src] = [:some tv]`, and `taintAllowedForStream(h, destScp, s, tv.taint) == true`. Appends `[:stage-write-fact s k tv.val]` to `st.staged`.
- **`[:submit-ask c req vis payloadReg]`:** Requires `∃ [c' maxVis] ∈ h.ask-chans` with `c' == c && visLeq(vis, maxVis)`, `m.chans[c] = [:some cm]`, `st.regs[payloadReg] = [:some tv]`, `taintAllowedForChan(h, c, tv.taint) == true`, `payloadBytes(tv.val) ≤ F.m-pay`, AND **cumulative intra-batch quota check**:
  `openAskCount(m, c, root) + stagedAsksToChan(st.staged, c) < effectiveQuota(m, cm.target-scope, root)`.
  Appends `[:stage-submit-ask c req vis tv.val]` to `st.staged`.
- **`[:call-external π argReg obsStream factKey dst]`:** Requires `[π obsStream] ∈ h.ext-io && π ∈ F.pi-io`, `streamScope(m, obsStream) = [:some obsScp]`, `st.regs[argReg] = [:some tv]`, and `taintAllowedForExtIO(h, π, obsScp, obsStream, tv.taint) == true`. Evaluates `vObs = E(π, tv.val)`, sets `st.regs[dst] := {:val vObs, :taint scopeTaint(m, obsScp)}`, and appends `[:stage-ext-obs obsStream π tv.val vObs factKey]` to `st.staged`.
- **`[:mint-delegate grantee caps life tExp]`:** Requires `h.delegate-caps = [:some capCeil]`, `∀ [scp cs] ∈ caps: cs ⊆ get(capCeil, scp, [])`, AND if `actor = [:agt _ parDelId]`, `lookupDel(m, parDelId) = [:some parRec]` with expiry clamping (`parRec.expires-at = [:some tp] → tExp = [:some tc] ∧ tc ≤ tp`). Appends `[:stage-mint-delegate grantee caps life tExp]` to `st.staged`.
- **`[:update-policy scp upd]`:** Requires `scp ∈ h.manage-policy && scopeExists(m, scp)`. Appends `[:stage-update-policy scp upd]` to `st.staged`.
- **`[:grant-access scp p kSince]`:** Requires `scp ∈ h.manage-policy && scopeExists(m, scp)`. Appends `[:stage-grant-access scp p kSince]` to `st.staged`.
- **`[:forge-ext-obs _ _ _ _]`:** Unconditionally returns `:none`.

If **any** instruction returns `:none`, `execProg` immediately aborts and returns `:none`.

### 4.4 Intra-Invocation `freshIds` Uniqueness, Live `writeLogs` Threading, & Post-Effect Re-Fold (`applyStagedEffectsGo`)

Once `execProg` returns `[:some effects]`, `applyStagedEffectsGo(m, actor, root, prov, effects, logs, freshIds, usedIds = [], tgts = [])` commits staged effects left-to-right while threading live `logs`, remaining `freshIds`, consumed `usedIds`, and watch targets `tgts`:

1. **`[:stage-write-fact s k v]`:** Appends `[:append-fact k v]` to `l.write-logs[s]` at `seq`, appends `[[:watch-stream s] seq]` to `tgts`.
2. **`[:stage-submit-ask c req vis payload]`:** Pops `idNat :: restIds` from `freshIds` (`:none` if `freshIds == []`). Let `askId = {:ask-id idNat}`. **Intra-invocation duplicate & collision gate (`Exploit 12`):** requires `idNat ∉ usedIds && m.asks[[c askId]] == :none` (else `:none`). Records `idNat :: usedIds`, appends `[:submit-ask askRec]` (`requester = root`, `prov = prov`, `status = :open-ask`) to `l.inbound-chan-logs[c]`, and appends `[[:watch-chan c] idNat]` to `tgts`.
3. **`[:stage-ext-obs obsS π arg obs fk]`:** Appends `[:attested-ext-obs π arg obs fk]` to `l.write-logs[obsS]` at `seq`, appends `[[:watch-stream obsS] seq]` to `tgts`.
4. **`[:stage-mint-delegate grantee caps life tExp]`:** Pops `idNat :: restIds` (`:none` if empty). Let `delId = {:del-id idNat}`. Requires `idNat ∉ usedIds && lookupDel(m, delId) == :none`. Records `idNat :: usedIds`, sets `parent = :none` (if `actor = [:hum _]`) or `[:some d]` (if `actor = [:agt _ d]`), and appends `[:grant-delegation del]` to `l.auth-log`.
5. **`[:stage-update-policy scp upd]`:** Requires `scopeControlStream(m, scp) = [:some cs]`; appends `[:update-policy upd]` to `l.write-logs[cs]`.
6. **`[:stage-grant-access scp p grantCut]`:** Requires `scopeControlStream(m, scp) = [:some cs]`; computes `resolved = resolveGrantCut(m, l.write-logs, scp, cs, grantCut)` against **live `l.write-logs`** (`Exploit_R2_2`!), and appends `[:grant-access p resolved]` to `l.write-logs[cs]`.

**Post-Effect State Re-Fold for Fuel & Notifications (`Exploit_R2_4`):**
After `applyStagedEffects` yields `[:some [l' tgts]]`, `InvokeTool` (and `ExecReactAgent`) **re-folds `m' = fold(W.F, l')`** and evaluates `buildReactEnvs` and `buildNotifyEnvs` against **`m'`** (never stale pre-step `m`), so any intra-tool `[:set-fuel-budget 0]` or watch mutation takes effect immediately before spawning reactive envelopes.

### 4.5 External-World I/O Seam, Cold Replay Determinism, & `ForgeExtObs` Refusal (`O1`)

- **Exclusive Attestation Seam:** `[:attested-ext-obs π arg vObs factKey]` can enter `writeLogs[obsStream]` **solely** through:
  1. `Op.callExternal` inside `execProg` (verified against `h.ext-io`, `F.pi-io`, `sc.ext-grant-policy`, `:invoke-external-io`, `:write-data`, and `taintAllowedForExtIO`), OR
  2. `ExtAct.UnsolicitedExtTrigger(π, arg, obsStream, factKey, fuelAllocs)` (verified against `π ∈ F.pi-io && π ∈ sc.ext-grant-policy`, evaluating `vObs = W.E(π, arg)` directly in the Floor).
- **Unconditional Spoof Refusal:** Both `Op.forgeExtObs` and `ExtAct.ForgeExtObs` return `:none` in 100% of worlds.
- **Bit-Identical Cold Replay (`C1`, `O1`):** During live execution, `E(π, arg)` produces `vObs`, which is persisted immutably inside `[:attested-ext-obs π arg vObs factKey]`. During cold replay or `fold(F, logs)`, `applyPrefixWrite` reads `obs` directly from the logged event and **never** invokes `E`. Consequently, `MutateExtWorld(E -> E')` has zero effect on `fold(F, logs)` (`fold_mutateExtWorld_eq`).

---

## 5. Arbitrary $K$-Deep View Resolution, Bidirectional RFC / Ask / Triage / Watch / Promote Protocol, Delegation, & Linear Fuel Algebra (`O6–O13`)

### 5.1 Total Cycle-Safe $K$-Deep View Resolution, `pin` vs. `track`, & Lossless `Unoverride` (`M7`, `O8, O9`)

**Channel Cursor Lookup (`lookupPubChan(m, tau, actor, u, ch) -> Option Nat`):**
If `m.views[u] == :none` return `:none`; else let `vm = m.views[u]`, compute `pf = foldStreamPrefix(m.raw-write-logs, vm.local-stream, :none, λ seq → canReadFact(m, tau, actor, vm.local-stream, seq))`, and return `pf.pub-chans[ch]`. *(Note: if `ch` has been published via `PublishChannel`, its cursor is guaranteed `≤ |vm.local-stream|`; if `ch` has not yet been published on `u`, returns `:none`, which resolves `u`'s live head!)*

**Total Terminating View Resolution (`resolveView(m, tau, actor, v, sym, kOpt = :none) -> ResolveResult`):**
Calls `resolveViewAux(fuel = |m.views|, m, tau, actor, v, sym, kOpt, visited = [])`:
1. If `fuel == 0` or `m.views[v] == :none` $\mapsto$ `[:not-found []]`.
2. Let `vm = m.views[v]`. If `¬canReadScopeActor(m, tau, actor, vm.scope-id)` $\mapsto$ `:unauthorized`.
3. Compute `pf = foldStreamPrefix(m.raw-write-logs, vm.local-stream, kOpt, λ seq → canReadFact(m, tau, actor, vm.local-stream, seq))`.
4. Let `localState = get(pf.local-bind, sym, :inherit)`:
   - **`[:override r]`:** If `canReadRev(m, tau, actor, r) == true` return `[:found r []]`, else return `[:not-found []]` (hiding unreadable revision pointers).
   - **`:suppress`:** Return `[:not-found []]` immediately (halts upstream fall-through).
   - **`:inherit`:** Let `edges = get(pf.view-edges, v, [])` and `visited' = [v] ++ visited`. Walk `[u bind] ∈ edges` left-to-right with accumulator `diags = []`:
     - **Back-Edge Cycle Cut:** If `u ∈ visited'`, set `diags := diags ++ [[:cycle-cut v u]]` and **continue** to next sibling edge.
     - **Upstream Prefix Selection:** `upPref = [:some k]` if `bind == [:pin k]`, else `lookupPubChan(m, tau, actor, u, ch)` if `bind == [:track ch]`.
     - **Recursive Step:** Evaluate `res = resolveViewAux(fuel - 1, m, tau, actor, u, sym, upPref, visited')`:
       - `[:found r ds]` $\mapsto$ return `[:found r (diags ++ ds)]`
       - `:unauthorized` $\mapsto$ set `diags := diags ++ [[:unauth-edge u]]` and **continue** to next sibling edge (zero crash, zero leak)
       - `[:not-found ds]` $\mapsto$ set `diags := diags ++ ds` and **continue** to next sibling edge.
     - After exhausting `edges`: return `[:not-found diags]`.

**Key Resolution Guarantees (`O8, O9`):**
- **Bounded Termination Under Lock-Free Cycles (`C3`, `P12`):** Every recursive call inserts a distinct unvisited view `v ∉ visited` into `visited' ⊆ dom(m.views)`, terminating deterministically in `≤ |m.views|` hops even when concurrent `AddDepEdge` commits create mutual cycles.
- **Exact 1-Hop vs. Transitive `pin(k)` Semantics (`P13`):** `[:pin k]` freezes `u.local-stream` at immutable prefix `k`, guaranteeing complete invariance against all future appends to `u.local-stream` for every symbol overridden or suppressed directly in `u` at `≤ k`. If `u` at `≤ k` leaves `sym` as `:inherit` over a `[:track ch]` edge to `w`, resolution follows `u`'s declared live edge to `w`; full multi-hop snapshot invariance holds whenever all edges along the path are `[:pin _]`.
- **Lossless `Unoverride` (`SetLocalBind(v, sym, :inherit)`, `P14`):** Appends `[:set-local-bind sym :inherit]` to `v.local-stream`, restoring upstream fall-through for `sym` while preserving every other symbol's `:suppress` or `[:override r]` state intact.

### 5.2 Separated Inbound Ask Channels, Admitted-Only Vouching, Per-Sender Quotas, `ClarifyAsk`, & `ForwardAsk` (`M9`, `O6, O9`)

1. **Principal Admission & Admitted-Only Vouching (`isAdmittedPrincipal`, `canVouchBySession`, `Exploit 5`):**
   - `isAdmittedPrincipal(m, p) -> Bool`:
     Lookup `rootSc = m.scopes[m.root-ids.scp]` (`false` if `:none`). If `p ∈ rootSc.stewards` $\mapsto$ `true`; else match `rootSc.enroll-policy.mode`:
     - `:open-enroll` $\mapsto$ `isEnrolled(m, p)`
     - `:vouched-invite` $\mapsto$ `(get(m.vouched, p, []) ≠ []) || (p ∈ m.approved-enrolls)`
     - `:steward-approved` $\mapsto$ `p ∈ m.approved-enrolls` (**strictly ignores `m.vouched[p]`**!).
   - `canVouchBySession(m, p, meth) -> Bool`:
     - If `isSteward(m, m.root-ids.scp, p)` $\mapsto$ `passesAdminLogin(m, m.root-ids.scp, meth)`.
     - Else $\mapsto$ `isAdmittedPrincipal(m, p)`.
     *(Blocks zero-quota unvouched Sybils from vouching for peer Sybils, and blocks previously vouched principals from vouching once `:base` tightens policy to `:steward-approved`.)*
2. **Per-Sender Effective Quota & Sender-Root `openAskCount` (`Exploit 2`):**
   - `effectiveQuota(m, scp, p) -> Nat`:
     Lookup `sc = m.scopes[scp]` (`0` if `:none`). Let `rawQ` be `q` if `sc.quota-policy.overrides[p] = [:some q]`; else if `p ∈ sc.stewards || isAdmittedPrincipal(m, p)` then `sc.quota-policy.default-quota`, else `rootSc.enroll-policy.untrusted-quota` (fallback `sc.quota-policy.default-quota`). Return `min(rawQ, m.floor-q-cap)`.
   - `openAskCount(m, c, sender) -> Nat`:
     Counts entries `[[c' _] ask] ∈ m.asks` where:
     `c' == c && ask.prov.root == [:human sender] && ask.status == :open-ask`.
     **Crucial Anti-Starvation Property:** Because `openAskCount` charges `ask.prov.root` (the submitting or forwarding human) rather than `ask.requester`, forwarding User $i$'s ask onto `cDst` charges the **forwarder's** quota on `cDst` and leaves `openAskCount(m', cDst, u_i)` completely unchanged.
3. **Ask Confidentiality (`canReadAsk(m, tau, actor, c, ask) -> Bool`, Non-Ambient Agent Reads):**
   Lookup `cm = m.chans[c]` (`false` if `:none`). Returns `isRequesterSide || isTargetTriage || byVis`:
   - `isRequesterSide`:
     - `[:hum p]` $\mapsto$ `p == ask.requester`
     - `[:agt a delId]` $\mapsto$ `validChain(m, tau, a, delId) = [:some [root effR _]] && root == ask.requester && (:read-data ∈ get(effR, cm.target-scope, []))`
   - `isTargetTriage`:
     - `[:hum p]` $\mapsto$ `isSteward(m, cm.target-scope, p)`
     - `[:agt _ _]` $\mapsto$ `actorHasCap(m, tau, actor, cm.target-scope, :triage-reply)`
   - `byVis` (matching `ask.vis`):
     - `[:priv q]`: human `p == q`; agent `root == q && (:read-data ∈ get(effR, cm.target-scope, []))`
     - `[:bilateral p1 p2]`: human `(p == p1 || p == p2)`; agent `(root == p1 || root == p2) && (:read-data ∈ get(effR, cm.target-scope, []))`
     - `[:group g]`: human `canReadVis(m, p, [:group g])`; agent `canReadVis(m, root, [:group g]) && (:read-data ∈ get(effR, g, []))`
     - `:pub`: human `true`; agent `validChain` valid AND `(:read-data ∈ get(effR, cm.target-scope, []))` (blocks write-only agents from reading even `:pub` asks!).
4. **Cumulative `ClarifyAsk` Cap (`Exploit 4`) & Hardened `ForwardAsk` (`Exploit 2 & 3`):**
   - **`ClarifyAsk(c, askId, newReq, extraPayload)`:** Requires `ask.status == :open-ask`, **`actorRoot == ask.requester`** (plus `:clarify-ask` cap on `cm.target-scope` for agents), AND cumulative payload check:
     `payloadBytes([:pair ask.payload extraPayload]) ≤ F.m-pay`.
   - **`ForwardAsk(cSrc, srcAskId, cDst, dstAskId, vis, attemptedReq)`:** Requires:
     1. `cSrc ≠ cDst`, `orig = m.asks[[cSrc srcAskId]]` with `orig.status == :open-ask`, and `m.asks[[cDst dstAskId]] == :none`.
     2. `attemptedReq == orig.req` (immutable requirement lock) AND `visLeq(vis, orig.vis) == true` (non-widening visibility).
     3. **Authorized forwarder:** human `(isSteward(m, srcCm.target-scope, p) && passesAdminLogin(m, srcCm.target-scope, meth)) || p == orig.requester`; agent `actorHasCap(srcCm.target-scope, :triage-reply) || (root == orig.requester && actorHasCap(srcCm.target-scope, :emit-ask))` plus `actorHasCap(dstCm.target-scope, :emit-ask)`.
     4. `canReadAsk(m, tau, actor, cSrc, orig) == true` and `payloadBytes(orig.payload) ≤ F.m-pay`.
     5. **Forwarder quota check:** `openAskCount(m, cDst, forwarderRoot) < effectiveQuota(m, dstCm.target-scope, forwarderRoot)`.
     6. Preserves `requester = orig.requester`, sets `prov = forwarderProv`, `req = orig.req`, `parent-ref = [:some [cSrc srcAskId]]`, `status = :open-ask`.

### 5.3 Three Irreducible Triage Boundaries, Single Jointly-Readable Traversal, & Channel-Bound Escalations (`M9`, `O4, O11`)

#### Single Jointly-Readable View & Pointer Validation (`resolveViewJoint`, `canReadPtrJoint`, `Exploit 1`)
Validating a `.viewSymPtr(v, sym)` triage pointer via two separate `resolveView(triager)` and `resolveView(requester)` calls creates an **existence-probing side channel**: a steward can construct a public composite view `V_probe -> [V_requester_priv, V_steward_priv]` (where `V_steward_priv` defines `sym`), so `resolveView(triager)` skips `V_requester_priv` (`unauthEdge`) and succeeds via `V_steward_priv`, whereas `resolveView(requester)` succeeds iff `sym` exists inside `V_requester_priv`!

The Floor closes this side channel unconditionally via **`lookupPubChanJoint`** and **`resolveViewJoint(m, tau, a1 = triager, a2 = [:hum ask.requester], v, sym, kOpt = :none)`** (`Fold.lean:992–1041`):
- **`lookupPubChanJoint(m, tau, a1, a2, u, ch) -> Option Nat`:**
  If `m.views[u] == :none` return `:none`; let `vm = m.views[u]`; if `¬(canReadScopeActor(m, tau, a1, vm.scope-id) && canReadScopeActor(m, tau, a2, vm.scope-id))` return `:none`; else compute `pf = foldStreamPrefix(m.raw-write-logs, vm.local-stream, :none, λ seq → canReadFact(m, tau, a1, vm.local-stream, seq) && canReadFact(m, tau, a2, vm.local-stream, seq))` and return `pf.pub-chans[ch]`.
- **`resolveViewJoint(m, tau, a1, a2, v, sym, kOpt = :none) -> ResolveResult`:**
  Calls `resolveViewJointAux(fuel = |m.views|, m, tau, a1, a2, v, sym, kOpt, visited = [])`:
  1. If `fuel == 0` or `m.views[v] == :none` $\mapsto$ `[:not-found []]`.
  2. Let `vm = m.views[v]`. If `¬(canReadScopeActor(m, tau, a1, vm.scope-id) && canReadScopeActor(m, tau, a2, vm.scope-id))` $\mapsto$ `:unauthorized`.
  3. Compute `pf = foldStreamPrefix(m.raw-write-logs, vm.local-stream, kOpt, λ seq → canReadFact(m, tau, a1, vm.local-stream, seq) && canReadFact(m, tau, a2, vm.local-stream, seq))`.
  4. Match `get(pf.local-bind, sym, :inherit)`:
     - `[:override r]` $\mapsto$ if `revExists(m, r) && canReadRev(m, tau, a1, r) && canReadRev(m, tau, a2, r)` return `[:found r []]`, else `[:not-found []]`.
     - `:suppress` $\mapsto$ return `[:not-found []]`.
     - `:inherit` $\mapsto$ let `edges = get(pf.view-edges, v, [])` and `visited' = [v] ++ visited`; walk `[u bind] ∈ edges` left-to-right with `diags = []` via `walkResolveEdges`:
       - If `u ∈ visited'` $\mapsto$ append `[:cycle-cut v u]` to `diags` and continue to next sibling edge (before recursing!).
       - Else let `upPref = [:some k]` (if `bind == [:pin k]`) or `lookupPubChanJoint(m, tau, a1, a2, u, ch)` (if `bind == [:track ch]`), and evaluate `resolveViewJointAux(fuel - 1, m, tau, a1, a2, u, sym, upPref, visited')`:
         - `[:found r ds]` $\mapsto$ return `[:found r (diags ++ ds)]`;
         - `:unauthorized` $\mapsto$ append `[:unauth-edge u]` to `diags` and continue to next sibling edge;
         - `[:not-found ds]` $\mapsto$ set `diags := diags ++ ds` and continue to next sibling edge.
       - After exhausting `edges`: return `[:not-found diags]`.

Define **`canReadPtrJoint(m, tau, triager, requester, ptr) -> Bool`**:
- `[:rev-ptr r]` $\mapsto$ `revExists(m, r) && canReadRev(m, tau, [:hum requester], r) && canReadRev(m, tau, triager, r)`
- `[:view-sym-ptr v sym]` $\mapsto$ `resolveViewJoint(m, tau, triager, [:hum requester], v, sym, :none) == [:found _ _]`
- `[:fact-ptr s k]` $\mapsto$ `latestVisibleFact(m, tau, [:hum requester], s, k) ≠ :none && latestVisibleFact(m, tau, triager, s, k) ≠ :none`.

Define **`canReadWatchRefJoint(m, tau, triager, requester, wr) -> Bool`**:
`streamScope(m, wr.stream) = [:some scp] && canReadScopeHuman(m, requester, scp) && canReadScopeActor(m, tau, triager, scp)`.

#### Exact Validation Rules Across All 3 Triage Boundaries (`validTriageBoundary`)
`ReplyAndTriage(c, askId, boundary)` requires `ask.status == :open-ask`, `TriageReply` / steward+`passesAdminLogin` authority on `cm.target-scope`, and `validTriageBoundary(F, m, tau, triager, ask, boundary) == true`:

1. **Boundary 1 · `[:answerable-now ptr]`:**
   `canReadPtrJoint(m, tau, triager, ask.requester, ptr) == true`.
2. **Boundary 2 · `[:in-land subTag foundationPtrs watchPtrOpt]`:**
   - `(ask.req.req-prims ⊆ F.piAll) && (ask.req.req-ext-prims ⊆ F.pi-io)`
   - `∀ p ∈ foundationPtrs: canReadPtrJoint(m, tau, triager, ask.requester, p) == true`
   - `watchPtrOpt == :none || (watchPtrOpt == [:some wr] && canReadWatchRefJoint(m, tau, triager, ask.requester, wr))`.
   *(Mutable `subTag : WorkflowSubTag` carries in-land workflow disposition — day-1 defaults `:requester-buildable`, `:provider-build-inland`, `:policy-blocked`, `:discussion` — without adding Floor boundary types.)*
3. **Boundary 3 · `[:floor-escalation witness]` (`validEscalation`):**
   - `[:missing-primitive π]` $\mapsto$ `(π ∈ ask.req.req-prims && π ∉ F.piAll) || (π ∈ ask.req.req-ext-prims && π ∉ F.pi-io)`.
   - `[:bound-obstruction obsId]` $\mapsto$ `F.floor-obstructed(ask.req) == true` AND `∃ o ∈ m.obstructions` satisfying **`o.obs-id == obsId && o.bound-chan == ask.chan && o.bound-ask-id == ask.ask-id && o.bound-req == ask.req`** (`Exploit 13` channel-bound triple, preventing cross-channel or cross-ask replay!).

On success, `ReplyAndTriage` atomically: (i) appends `[:reply-ask rep]` to `inboundChanLogs[c]` (marking `ask.status := :triaged`), (ii) appends `[:record-triage c askId boundary]` to `cm.target-stream`, and (iii) appends `EscEvent` to `outsideEscalationLog` **if and only if** `boundary == [:floor-escalation w]`.

### 5.4 Content-Addressed, TOCTOU-Free, Anti-Theft, & `UpdatePolicy`-Safe Promotion (`M10`, `O7, O9`)

1. **Terminating Transitive Revision Dependencies (`transDeps(m, r) -> [RevId ...]` — `Exec.lean:253–265`):**
   `transDeps(m, r) := transDepsAux(|m.revs| + 1, m, r, [])`, where:
   - `transDepsAux(0, m, cur, visited) := visited`
   - `transDepsAux(fuel + 1, m, cur, visited)`:
     - If `m.revs[cur] == :none` $\mapsto$ `visited`
     - If `m.revs[cur] == [:some revRec]` $\mapsto$ `foldl(λ vis d → if (d ∈ vis) then vis else transDepsAux(fuel, m, d, [d] ++ vis), visited, revRec.direct-deps)`.
   *(Exact edge behavior: `r` itself is not seeded in initial `visited = []` unless reachable via a dependency cycle; and each `d ∈ revRec.direct-deps` (`d ∉ vis`) is prepended into `[d] ++ vis` **before** looking up `m.revs[d]`, so any unregistered/missing `RevId` referenced in `direct-deps` is retained in `transDeps(m, r)` and caught by `canReadBundle` / `isAnchorClosedForTarget`.)*
2. **Anti-Theft Read Gate (`canReadBundle(m, tau, actor, scpT, revs) -> Bool`):**
   Enforced on **proposer** (`ProposePromotion`), **every approver** (`ApprovePromotion`), **committer** (`CommitPromotion`), and **direct publisher/binder** (`PublishRev`, `SetLocalBind`):
   `∀ r ∈ revs`:
   - `revExists(m, r) && canReadRev(m, tau, actor, r)` AND
   - `∀ d ∈ transDeps(m, r): (d ∈ revs) || any(λ a → a.scope == scpT, get(m.rev-anchors, d, [])) || canReadRev(m, tau, actor, d)`.
   *(Prevents an attacker from configuring personal scope `S_j` with `PromoGov = {0, []}` and promoting User $i$'s unreadable secret `RevId` into `S_j`!)*
3. **Re-Anchoring Closure (`depsClosedForTarget`) vs. Non-Re-Anchoring Closure (`revsClosedWithoutReanchor`, `Exploit_R2_5`):**
   Define single-revision target anchor closure:
   `isAnchorClosedForTarget(m, scpT, r) := any(λ a → (a.scope == scpT || a.committed-pub == true), get(m.rev-anchors, r, []))`.
   - **`depsClosedForTarget(m, scpT, bRevs)` (for `CommitPromotion`, which atomically re-anchors every `r ∈ bRevs` into `scpT`):**
     `∀ r ∈ bRevs: revExists(m, r) && ∀ d ∈ transDeps(m, r): (d ∈ bRevs) || isAnchorClosedForTarget(m, scpT, d)`.
   - **`revsClosedWithoutReanchor(m, scpT, revs)` (for direct `PublishRev` on `directDeps` and `SetLocalBind([:override r])` on `[r]`, which do NOT re-anchor `revs` into `scpT`!):**
     `∀ r ∈ revs: revExists(m, r) && isAnchorClosedForTarget(m, scpT, r) && ∀ d ∈ transDeps(m, r): isAnchorClosedForTarget(m, scpT, d)`.
4. **Exact `(Sym, RevId)` Bundle Governance & One-Shot Non-Replay (`govSatisfied`, `Exploit 7`):**
   `govSatisfied(m, scpT, c, propId, bundle) -> Bool`:
   - `[c propId] ∉ m.committed-proposals` (one-shot commit; blocks replay downgrades!)
   - `m.proposals[[c propId]] = [:some prop]` AND `m.scopes[scpT] = [:some sc]`
   - **`prop.bundle == bundle`** (exact ordered `[[Sym RevId] ...]` match; blocks both content-swap TOCTOU and symbol-swap hijacks!)
   - Let `key = {:chan c, :prop-id propId, :bundle bundle}`:
     - `liveApprovers = filter(λ p → p ∈ sc.stewards, get(m.approvals, key, []))` has `|liveApprovers| ≥ sc.promo-gov.min-approvals`
     - `sc.promo-gov.required-checks ⊆ get(m.check-passes, key, [])`.
5. **Non-Bypassable `PromoGov` on Direct `PublishRev` & `SetLocalBind` (`Exploit 8`):**
   Define `isDirectCommitGov(gov) := (gov.min-approvals == 0) && (gov.required-checks == [])` and `isNonPrivateVis(vis) := (vis ≠ [:priv _])`.
   - Both `PublishRev` and `SetLocalBind` require `isDirectCommitGov(sc.promo-gov) == true` (refusing direct bypass whenever `min-approvals > 0` or `required-checks ≠ []`!).
   - Additionally, `PublishRev` requires `canReadBundle(m, tau, [:hum p], scp, directDeps)` and `(isNonPrivateVis(sc.vis) → revsClosedWithoutReanchor(m, scp, directDeps))`; `SetLocalBind` on `[:override r]` requires `canReadBundle(m, tau, [:hum p], scp, [r])` and `(isNonPrivateVis(sc.vis) → revsClosedWithoutReanchor(m, scp, [r]))` (while `:suppress` and `:inherit` require only `isDirectCommitGov` + steward auth).
6. **`committedPub` Revision Read Preservation Across Post-Promotion `UpdatePolicy` Narrowing (`canReadRev` & `chainRawHasCap`, `Exploit_R2_3`):**
   Define raw chain capability check:
   ```edn
   chainRawHasCap(m, chain, scp, cap) :=
     (chain ≠ []) &&
     (∀ did ∈ chain: lookupDel(m, did) = [:some d] && cap ∈ get(d.caps, scp, []))
   ```
   Define **`canReadRev(m, tau, actor, r) -> Bool`**:
   Lookup `anchors = m.rev-anchors[r]` (`false` if `:none`). Returns `true` iff `∃ a ∈ anchors`:
   - If **`a.committed-pub == true`**:
     - `actor = [:hum _]` $\mapsto$ `true`
     - `actor = [:agt ag delId]` $\mapsto$ `validChain(m, tau, ag, delId) = [:some [_ effR chain]]` AND **`(any(λ [_ cs] → :read-data ∈ cs, effR) || chainRawHasCap(m, chain, a.scope, :read-data))`**.
   - If **`a.committed-pub == false`**:
     - `canReadFact(m, tau, actor, a.stream, a.seq) == true`.
   *(Why both disjuncts are required: if source scope `S_d` was `:pub` when `r` was published and later narrows to `[:priv owner]` via `UpdatePolicy`, `effR[S_d]` drops `:read-data` for non-owners. A `:base` steward agent with zero `S_d` caps satisfies `effR.any(:read-data)` via `:base`; an `S_d`-only reader agent delegated `[(S_d, [:read-data])]` satisfies `chainRawHasCap(m, chain, S_d, :read-data)` while `validChain` still enforces non-revocation/expiry/usage and blocks reading any post-narrowing private facts on `S_d`; meanwhile write-only, expired, exhausted, and revoked agents still get `false`!)*

### 5.5 Multi-Scope Delegation (`validChain`), Ancestor Usage Charging, & Transitive Revocation (`M6`, `O12`)

**Complete Multi-Scope Chain Validator (`validChain(m, tau, callerAgent, delId) -> Option [HumanId ScopeCapMap [DelId ...]]`):**
Evaluates `validChainAux(fuel = |m.delegations|, m, tau, callerAgent, delId)`:
1. If `fuel == 0` or `lookupDel(m, delId) == :none` $\mapsto$ `:none`. Let `d = lookupDel(m, delId)`.
2. Check per-link liveness gates:
   - `d.grantee == callerAgent` (blocks `DelId` hijacking)
   - `d.del-id ∉ m.revoked-dels`
   - `d.expires-at == :none || (d.expires-at == [:some tExp] && tau < tExp)`
   - `d.life == :standing || (d.life == [:bounded limit] && get(m.del-uses, d.del-id, 0) < limit)`.
   If any fails $\mapsto$ `:none`.
3. Match `[d.parent d.grantor]`:
   - **Root Link (`[:none [:hum root]]`):**
     If `isEnrolled(m, root)` return `[:some [root intersectHumanRights(m, root, d.caps) [d.del-id]]]`, else `:none` — where `intersectHumanRights` maps each `[scp cs] ∈ d.caps` to `[scp (cs ∩ humanRights(m, root, scp))]` (live root-human intersection: removing `root` from `stewards(scp)` immediately strips steward caps from all standing agents!).
   - **Child Link (`[[:some parId] [:agt parAgent parDelId]]`):**
     Require `parId == parDelId`, `lookupDel(m, parId) = [:some parRec]`, and `validChainAux(fuel - 1, m, tau, parAgent, parId) = [:some [root parEff parChain]]`:
     - `d.del-id ∉ parChain` (acyclicity)
     - Expiry clamping: `parRec.expires-at == :none`, OR `(parRec.expires-at == [:some tp] && d.expires-at == [:some tc] && tc ≤ tp)` (`parRec.expires-at = [:some _]` with `d.expires-at = :none` is rejected!)
     - Sub-delegation & pointwise attenuation: `∀ [scp childCaps] ∈ d.caps: (:delegate-authority ∈ get(parEff, scp, [])) && (childCaps ⊆ get(parEff, scp, []))`.
     If all hold, return `[:some [root intersectScopeMaps(parEff, d.caps) (parChain ++ [d.del-id])]]` — where `intersectScopeMaps(parEff, childCaps)` maps each `[scp caps] ∈ childCaps` to `[scp interList(caps, get(parEff, scp, []))]` — else `:none`.
   - Any other `[parent grantor]` shape $\mapsto$ `:none`.

**Ancestor Usage Charging (`recordDelUse`, `O12(c)`):**
Every `AutoAct.ExecReactAgent` authorized via `chain = [d_1 ... d_m]` (including `AgentAction.GrantDelegation` minting `d_{m+1}`) appends `[:record-del-use chain]` to `authLog`, incrementing `m.del-uses[d_i]` by `+1` for **every** ancestor and leaf link `d_1 ... d_m`. Thus a `[:bounded 5]` root link `d_1` can never be laundered past `5` total descendant actions via `:standing` sub-delegations.

**Authorized Atomic Transitive Revocation (`canRevokeDelegation` / `canRevokeDelegationHumanSession`, `O12(d)`):**
Define `isAncestorDelAux(fuel, m, curId, actor) -> Bool`: if `fuel == 0` or `lookupDel(m, curId) == :none` return `false`; let `d = lookupDel(m, curId)`; if `d.grantor == actor` return `true`; else if `d.parent == [:some parId]` return `isAncestorDelAux(fuel - 1, m, parId, actor)`, else `false`.
- An agent `actor = [:agt ag delId]` may revoke `targetDelId` (`canRevokeDelegation(m, tau, actor, targetDelId)`) iff `lookupDel(m, targetDelId) = [:some targetDel]` (`false` if `:none`), `validChain(m, tau, ag, delId) ≠ :none`, AND `(isAncestorDelAux(|m.delegations|, m, targetDelId, actor) || any(λ [scp _] → actorHasCap(m, tau, actor, scp, :manage-policy), targetDel.caps))`.
- A human session `(p, meth)` may revoke `targetDelId` (`canRevokeDelegationHumanSession(m, tau, p, meth, targetDelId)`) iff `lookupDel(m, targetDelId) = [:some targetDel]` (`false` if `:none`), `isEnrolled(m, p) == true`, AND `(isAncestorDelAux(|m.delegations|, m, targetDelId, [:hum p]) || any(λ [scp _] → actorHasCap(m, tau, [:hum p], scp, :manage-policy) && passesAdminLogin(m, scp, meth), targetDel.caps))`.
- Appending `[:revoke-delegation targetDelId prov]` immediately causes `validChain` to return `:none` for `targetDelId` and every transitive descendant `d_{k+1}..d_m`, disabling all queued `ReactEnv` envelopes under those links.

### 5.6 Watch Ownership, Cut-Time Async Delivery (`Q_notify`, `Q_react`), & Post-Effect Linear Fuel Algebra (`Φ`, `Ψ`, `O10, O12, O13`)

1. **Watch Registration Ownership Gate (`RegisterWatch(sid, wid, target, mode)`, `Exploit 10`):**
   Requires active human session `(p, _)`, fresh `wid` (`∀ w ∈ m.watches: w.wid ≠ wid`), AND:
   - **`watchTargetAllowed(m, p, target)`:**
     - `[:watch-stream s]` $\mapsto$ `streamScope(m, s) = [:some scp] && canReadScopeHuman(m, p, scp)`
     - `[:watch-chan c]` $\mapsto$ `m.chans[c] = [:some cm] && (isSteward(m, cm.target-scope, p) || canReadScopeHuman(m, p, cm.target-scope))`.
   - **`watchModeAllowed(m, p, mode)`:**
     - `:pull-only | :notify-on-change` $\mapsto$ `true` (creates `WatchSub` with `:subscriber [:hum p]`)
     - `[:auto-react ag d]` $\mapsto$ `isAncestorDelAux(|m.delegations|, m, d, [:hum p]) == true` (creates `WatchSub` with `:subscriber [:agt ag d]`; prevents peer User $j$ from attaching User $i$'s agent `(ag, d)` onto a public stream to hijack or drain `d`'s bounded uses!).

2. **Three-Mode Queue Enqueueing (`buildNotifyEnvs` vs. `buildReactEnvs`) & Cut-Time Delivery (`DeliverWatchNotify`, `ExecReactAgent`, `DropStaleReact`):**
   - **Enqueueing by `WatchMode`:** When a transition produces triggered `[tgt evSeq] ∈ targets`:
     - `:pull-only` watches enqueue **zero** envelopes in `q-notify` or `q-react` (subscribers read on demand).
     - `:notify-on-change` human watches are collected automatically by `buildNotifyEnvs(m_post, targets)` via an **outer** `foldl` over `[tgt evSeq] ∈ targets` in target-emission order and an **inner** scan over `w ∈ m_post.watches` in watch-registration order (emitting `{:wid w.wid, :subscriber p, :target tgt, :event-seq evSeq}` whenever `w.target == tgt && w.mode == :notify-on-change && w.subscriber == [:hum p]`, `0` fuel).
     - `[:auto-react ag delId]` watches enqueue into `q-react` **only** as explicitly allocated in `fuelAllocs` and validated by `buildReactEnvs(m_post, targets, budgetCap, fuelAllocs)`.
   - Under `C3`, queue items may be popped at **any** valid index `0 ≤ idx < |queue|` (modeling arbitrary network/scheduler reordering):
   - **`DeliverWatchNotify(idx)`:** Pops `env = W.q-notify[idx]`. Evaluates against authoritative current `m = fold(W.F, W.logs)`:
     - `[:watch-stream s]`: if `canReadFactHuman(m, env.subscriber, s, env.event-seq) == true`, extracts `valOpt` (`[:some v]` for `:append-fact` / `:attested-ext-obs` at `seq == env.event-seq`, else `:none`) and appends `[:obs-watch-stream s env.event-seq valOpt]` to `W.obs-buf[env.subscriber]`; else drops silently.
     - `[:watch-chan c]`: if `m.asks[[c {:ask-id env.event-seq}]] = [:some ask]` and `canReadAsk(m, W.tau, [:hum env.subscriber], c, ask) == true`, appends `[:obs-watch-chan c ask.ask-id]` to `W.obs-buf[env.subscriber]`; else drops silently.
   - **`reactEnvAuthorized(m, tau, env) -> Option [HumanId ScopeCapMap [DelId ...]]`:**
     Requires `validChain(m, tau, env.agent-id, env.agent-del-id) = [:some [root effR chain]]` AND:
     - If `env.target == [:watch-stream s]`: `streamScope(m, s) = [:some scp] && (:read-data ∈ get(effR, scp, [])) && canReadFactHuman(m, root, s, env.event-seq)`.
     - If `env.target == [:watch-chan c]`: `m.chans[c] = [:some cm] && m.asks[[c {:ask-id env.event-seq}]] = [:some ask] && ((:read-data ∈ get(effR, cm.target-scope, [])) || (:triage-reply ∈ get(effR, cm.target-scope, []))) && canReadAsk(m, tau, [:agt env.agent-id env.agent-del-id], c, ask)`.
   - If `reactEnvAuthorized` returns `[:some ...]`, `ExecReactAgent` is enabled (and `DropStaleReact(idx)` is disabled, returning `:none`); if `reactEnvAuthorized` returns `:none` (revoked grant, revoked/expired/exhausted delegation, or pre-`GrantCut` event), `ExecReactAgent` returns `:none` and `DropStaleReact(idx)` pops `env` cleanly with zero writes, zero usage charges, and zero observations.

3. **Post-Effect Per-Target-Scope `FuelBudget` (`0..B_max`) & Linear Fuel Conservation (`buildReactEnvs`, `Φ`, `Ψ`, `Exploit 9, 14, R2_4`):**
   - `scopeFuelBudget(m_post, scp) := min(sc.fuel-budget, m_post.floor-b-max)` (or `0` if `m_post.scopes[scp] == :none`).
   - `targetScopeOf(m_post, [:watch-stream s]) := streamScope(m_post, s)`; `targetScopeOf(m_post, [:watch-chan c]) := m_post.chans[c].target-scope`.
   - `maxTargetBudget(m_post, targets) := min(max({scopeFuelBudget(m_post, scp) | [tgt _] ∈ targets, targetScopeOf(m_post, tgt) = [:some scp]} ∪ {0}), m_post.floor-b-max)`.
   - **`buildReactEnvs(m_post, targets, budgetCap, fuelAllocs) -> Option [ReactEnv ...]`:**
     Walks `[wid f] ∈ fuelAllocs` maintaining total `used = 0` and per-scope `usedByScp = {}`:
     1. **Positivity:** if `f == 0` $\mapsto$ `:none` (every spawned `ReactEnv` satisfies `fuel ≥ 1`).
     2. **Total Linear Cap:** if `used + f > budgetCap` $\mapsto$ `:none`.
     3. **Triggered Watch Match:** find first `[tgt evSeq] ∈ targets` and `w ∈ m_post.watches` with `w.wid == wid && w.target == tgt && w.mode == [:auto-react ag delId]` and `targetScopeOf(m_post, tgt) == [:some scp]` (if none $\mapsto$ `:none`).
     4. **Per-Target-Scope Cumulative Cap (`Exploit 9 & 14`):** let `scpUsed = get(usedByScp, scp, 0)`. If `scpUsed + f > scopeFuelBudget(m_post, scp)` $\mapsto$ `:none`!
     5. Advance `used := used + f`, `usedByScp[scp] := scpUsed + f`, and append `{:wid wid, :agent-id ag, :agent-del-id delId, :target tgt, :event-seq evSeq, :fuel f}`.
   - **Well-Founded Termination Potentials (`O13`):**
     $$\Phi(W) = \sum_{e \in W.\text{q-react}} e.\text{fuel} \in \mathbb{N}, \qquad \Psi(W) = \bigl(\Phi(W),\; |W.\text{q-notify}|\bigr) \in \mathbb{N} \times \mathbb{N}$$
     - Only the 8 human/physical fuel-bearing `ExtAct` transitions (`AppendFact`, `PublishRev`, `SubmitAsk`, `ForwardAsk`, `ClarifyAsk`, `CommitPromotion`, `InvokeTool`, `UnsolicitedExtTrigger`) can inject fresh fuel (`budgetCap ≤ F.b-max`, with per-scope `scpUsed + f ≤ scopeFuelBudget(m_post, scp)`).
     - `ClockTick`, `MutateExtWorld`, `ReplyAndTriage`, all auth/policy/read `ExtAct`s, and `AutoStep`-triggered `Op.callExternal` inject **`0` fresh fuel**.
     - Every `AutoAct` pops `env` (`env.fuel ≥ 1`) and passes `budgetCap = env.fuel - 1` into `buildReactEnvs(m', tgts, env.fuel - 1, fuelAllocs)` (evaluated on **post-effect `m' = fold(W.F, l2)`**!), guaranteeing $\Phi(W') + 1 \le \Phi(W)$ on every `AutoAct`, while every `DeliverAct` satisfies $\Phi(W') = \Phi(W) \land |W'.\text{q-notify}| + 1 = |W.\text{q-notify}|$. Thus $\Psi(W') <_{\text{lex}} \Psi(W)$ on every non-external transition, guaranteeing finite quiescence without global locks.

---

## 6. Complete Transition Precondition, Refusal, & `C3` Concurrency Reference

### 6.1 Universal Atomic Refusal & Determinism Contract

Every system transition evaluates against authoritative folded state `m = fold(W.F, W.logs)` via the deterministic partial function `execStep(W, act) -> [:some W'] | :none` (`step_deterministic`).
- **Total Count:** **51 top-level `Act` constructors** (`48 ExtAct` + `2 AutoAct` + `1 DeliverAct`), expanding across the `17 AgentAction` variants inside `AutoAct.ExecReactAgent` to **67 leaf transition branches**.
- **Atomic Refusal Guarantee:** Whenever any precondition listed below evaluates to `false` (or any sub-lookup / `buildReactEnvs` / `execProg` / `applyStagedEffects` returns `:none`), `execStep` returns `:none` and **zero** fields of `W` (`logs`, `tau`, `q-notify`, `q-react`, `obs-buf`, `E`) change.
- **Session Abbreviations Used Below:**
  - `activeHuman(sid) => [p meth]`: `m.sessions[sid] = [:some sess]` with `sid ∉ m.revoked-sessions`, `W.tau < sess.expires-at`, `sess.owner == [:human p]`, `sess.scope-restriction == :none`, and `isEnrolled(m, p) == true`.
  - `canAdminSession(sid, scp) => prov`: either `activeHuman(sid) => [p meth]` with `isSteward(m, scp, p) && passesAdminLogin(m, scp, meth)` (`prov = {:root [:human p], :chain []}`), OR active recovery session with `sess.owner == [:rec-anchor scp] && sess.scope-restriction == [:some scp]` (`prov = {:root [:scope-recovery scp], :chain []}`).

### 6.2 `ExtAct` Reference — Auth, Recovery, & Logical Clock (`E1–E10`)

| ID | Transition & Exact Inputs | Atomic Floor Preconditions (All Required; Failure $\to$ `:none`) | Committed Log / Queue / State Effects |
|---|---|---|---|
| **E1** | `EnrollPrincipal` `(caller, pFresh, bind, recAnchor, vouchOpt)` | `¬isEnrolled(m, pFresh)`; `validCredBindForHuman(W.F, pFresh, bind)`; `validHumRecForHuman(W.F, pFresh, recAnchor)`; `m.scopes[W.F.root.scp] = [:some rootSc]`; `caller` is `[:human pFresh]` or `[:scope-custodian W.F.root.scp]`; admission holds on `rootSc.enroll-policy.mode` (`:open-enroll -> true`; `:vouched-invite -> vouchOpt = [:some v] ∧ v ≠ pFresh ∧ v ∈ get(m.vouched, pFresh, []) ∧ isAdmittedPrincipal(m, v)`; `:steward-approved -> pFresh ∈ m.approved-enrolls`). | Appends `[:enroll-principal pFresh bind recAnchor prov]` to `authLog` (`prov.root` = `[:scope-recovery root.scp]` for custodian, else `[:human pFresh]`). `0` fuel. |
| **E2** | `VouchPrincipal` `(sid, target)` | `activeHuman(sid) => [p meth]`; `p ≠ target`; `canVouchBySession(m, p, meth)` (if `isSteward(m, root.scp, p)` then `passesAdminLogin(m, root.scp, meth)`, else `isAdmittedPrincipal(m, p)`). | Appends `[:vouch-principal p target {:root [:human p], :chain []}]` to `authLog`. `0` fuel. |
| **E3** | `ApproveEnroll` `(sid, target)` | `canAdminSession(sid, W.F.root.scp) => prov` (`prov.root` is `[:human p]` or `[:scope-recovery _]`). | Appends `[:approve-enroll stewardId target prov]` to `authLog` (`stewardId = p`, or `{:human-id 0}` under recovery). `0` fuel. |
| **E4** | `Login` `(caller, p, bind, proof, newSid, ttl)` | `ttl > 0`; `m.sessions[newSid] == :none`; `bind ∈ get(m.creds, p, [])`; `possesses(caller, proof)`; `W.F.verify(bind.verifier, bind.cfg, bind.key, proof)`. (Never consults `m.auth-catalog`!) | Appends `[:open-session {:sid newSid, :owner [:human p], :scope-restriction :none, :method-hash [:some bind.method-hash], :expires-at (W.tau + ttl)}]` to `authLog`. `0` fuel. |
| **E5** | `BindCred` `(sid, newBind)` | `activeHuman(sid) => [p _]`; `validCredBindForHuman(W.F, p, newBind)`. (Recovery sessions rejected!) | Appends `[:bind-cred p newBind {:root [:human p], :chain []}]` to `authLog`. `0` fuel. |
| **E6** | `RevokeCred` `(sid, oldBind)` | `activeHuman(sid) => [p _]`. (Recovery sessions rejected!) | Appends `[:revoke-cred p oldBind {:root [:human p], :chain []}]` to `authLog`. `0` fuel. |
| **E7** | `RecoverScope` `(caller, scp, proof, repair)` | `m.scope-recs[scp] = [:some anc]`; `scopeControlStream(m, scp) = [:some cs]`; `possesses(caller, proof)`; `W.F.verify(anc.verifier, anc.cfg, anc.key, proof)`; if `repair.open-recovery-sess = [:some [recSid ttl]]`, requires `ttl > 0 && m.sessions[recSid] == :none`. | Under `prov = {:root [:scope-recovery scp], :chain []}`: appends optional `publishAuthCatalog` to `F.root.str` (only if `scp == F.root.scp`), optional `setStewards` / `setAdminLoginMethods` to `cs`, optional `setEnrollPolicy` to `cs` (only if `scp == F.root.scp`), and optional scope-locked `[:open-session {:sid recSid, :owner [:rec-anchor scp], :scope-restriction [:some scp], :method-hash :none, :expires-at (W.tau + ttl)}]` to `authLog`. `0` fuel. |
| **E8** | `RotateScopeRecovery` `(caller, scp, proofOld, newAnchorOpt, proofNewOpt)` | `m.scope-recs[scp] = [:some curAnc]`; `possesses(caller, proofOld)`; `W.F.verify(curAnc.verifier, curAnc.cfg, curAnc.key, proofOld)`. If `newAnchorOpt = :none`: requires `scp ≠ W.F.root.scp`. If `newAnchorOpt = [:some newAnc]`: requires `proofNewOpt = [:some proofNew]`, `validScopeRecForScope(W.F, scp, newAnc)`, `possesses(caller, proofNew)`, and `W.F.verify(newAnc.verifier, newAnc.cfg, newAnc.key, proofNew)`. | Appends `[:rotate-scope-recovery scp newAnchorOpt {:root [:scope-recovery scp], :chain []}]` to `authLog`. `0` fuel. |
| **E9** | `RecoverPrincipal` `(caller, p, proof, newBind)` | `m.hum-recs[p] = [:some anc]`; `possesses(caller, proof)`; `W.F.verify(anc.verifier, anc.cfg, anc.key, proof)`; `validCredBindForHuman(W.F, p, newBind)`. | Appends `[:bind-cred p newBind {:root [:hum-recovery p], :chain []}]` to `authLog`. `0` fuel. |
| **E10** | `ClockTick` `()` | Always enabled (`true`). | Appends `:clock-tick` to `authLog`; sets `W.tau := W.tau + 1`. Strictly `0` fuel injected. |

### 6.3 `ExtAct` Reference — Lock-Free Bundle, Stream, View, Fact, Policy, Delegation, & Watch Commits (`E11–E28`)

| ID | Transition & Exact Inputs | Atomic Floor Preconditions (All Required; Failure $\to$ `:none`) | Committed Log / Queue / State Effects |
|---|---|---|---|
| **E11** | `CreateBundle` `(sid, ids, vis, initEdges, promoGov, quotaDef, fuelBudget, scopeRecOpt)` | `activeHuman(sid) => [p _]`; `¬streamExists(m, ids.str) && ¬scopeExists(m, ids.scp) && ¬viewExists(m, ids.vw) && ¬chanExists(m, ids.ch)`; if `scopeRecOpt = [:some anc]`, `validScopeRecForScope(W.F, ids.scp, anc)`. | Initializes `writeLogs[ids.str] = [ev_0]` (`:init-bundle` with `stewards = [p]`, `fuelBudget = min(fuelBudget, W.F.b-max)`, `enrollOpt = :none`) and `inboundChanLogs[ids.ch] = []`; if `scopeRecOpt = [:some anc]`, appends `[:init-scope-recovery ids.scp anc]` to `authLog`. `0` fuel. |
| **E12** | `CreateExtraStream` `(sid, scp, newStream)` | `activeHuman(sid) => [p meth]`; `¬streamExists(m, newStream) && scopeExists(m, scp)`; `isSteward(m, scp, p) && passesAdminLogin(m, scp, meth)`. | Initializes `writeLogs[newStream] = [{:seq 0, :prov humanProv(p), :payload [:init-extra-stream scp]}]`. `0` fuel. |
| **E13** | `CreateViewOnStream` `(sid, s, newView, edges)` | `activeHuman(sid) => [p meth]`; `streamScope(m, s) = [:some scp]`; `¬viewExists(m, newView)`; `isSteward(m, scp, p) && passesAdminLogin(m, scp, meth)`. | Appends `[:create-view newView scp edges]` to `writeLogs[s]`. `0` fuel. |
| **E14** | `AppendFact` `(sid, s, k, v, fuelAllocs)` | `activeHuman(sid) => [p meth]`; `streamScope(m, s) = [:some scp]`; `isSteward(m, scp, p) && passesAdminLogin(m, scp, meth)`; `buildReactEnvs(m, [[[:watch-stream s] seq]], scopeFuelBudget(m, scp), fuelAllocs) = [:some newReacts]`. | Appends `[:append-fact k v]` at `seq` to `writeLogs[s]`; appends `buildNotifyEnvs` to `q-notify` and `newReacts` to `q-react`. |
| **E15** | `PublishRev` `(sid, s, r, payload, directDeps, bindSym, fuelAllocs)` | `activeHuman(sid) => [p meth]`; `streamScope(m, s) = [:some scp]`; `m.scopes[scp] = [:some sc]`; `¬revExists(m, r)`; `isSteward(m, scp, p) && passesAdminLogin(m, scp, meth)`; `isDirectCommitGov(sc.promo-gov)`; `canReadBundle(m, W.tau, [:hum p], scp, directDeps)`; `(isNonPrivateVis(sc.vis) → revsClosedWithoutReanchor(m, scp, directDeps))`; `buildReactEnvs(m, [[[:watch-stream s] seq]], scopeFuelBudget(m, scp), fuelAllocs) = [:some newReacts]`. | Appends `[:publish-rev r payload directDeps (sc.vis == :pub) bindSym]` at `seq` to `writeLogs[s]`; enqueues `buildNotifyEnvs` and `newReacts`. |
| **E16** | `PublishAuthCatalog` `(sid, label, desc)` | `canAdminSession(sid, W.F.root.scp) => prov` (allows root steward passing `passesAdminLogin` OR root recovery session). | Appends `[:publish-auth-catalog label desc]` to `writeLogs[W.F.root.str]`. `0` fuel. |
| **E17** | `PublishChannel` `(sid, v, ch, cursor)` | `activeHuman(sid) => [p meth]`; `m.views[v] = [:some vm]`; `isSteward(m, vm.scope-id, p) && passesAdminLogin(m, vm.scope-id, meth)`; **`cursor ≤ streamLen(m, vm.local-stream)`** (Floor cursor clamp!). | Appends `[:publish-channel ch cursor]` to `writeLogs[vm.local-stream]`. `0` fuel. |
| **E18** | `SetLocalBind` `(sid, v, sym, bind)` | `activeHuman(sid) => [p meth]`; `m.views[v] = [:some vm]`; `m.scopes[vm.scope-id] = [:some sc]`; `isSteward(m, vm.scope-id, p) && passesAdminLogin(m, vm.scope-id, meth)`; `isDirectCommitGov(sc.promo-gov)`; if `bind = [:override r]`, `canReadBundle(m, W.tau, [:hum p], sc.scope-id, [r]) && (isNonPrivateVis(sc.vis) → revsClosedWithoutReanchor(m, sc.scope-id, [r]))`. | Appends `[:set-local-bind sym bind]` to `writeLogs[vm.local-stream]`. (`bind = :inherit` performs lossless `Unoverride`.) `0` fuel. |
| **E19** | `AddDepEdge` `(sid, v, target, bind)` | `activeHuman(sid) => [p meth]`; `m.views[v] = [:some vm]`; `viewExists(m, target)`; `isSteward(m, vm.scope-id, p) && passesAdminLogin(m, vm.scope-id, meth)`. (Zero global cycle lock!) | Appends `[:add-dep-edge v target bind]` to `writeLogs[vm.local-stream]`. `0` fuel. |
| **E20** | `RemoveDepEdge` `(sid, v, target)` | `activeHuman(sid) => [p meth]`; `m.views[v] = [:some vm]`; `isSteward(m, vm.scope-id, p) && passesAdminLogin(m, vm.scope-id, meth)`. | Appends `[:remove-dep-edge v target]` to `writeLogs[vm.local-stream]`. `0` fuel. |
| **E21** | `UpdatePolicy` `(sid, scp, upd)` | `canAdminSession(sid, scp) => prov`; `scopeControlStream(m, scp) = [:some cs]`. (Allows steward passing `passesAdminLogin` OR `scp`'s recovery session.) | Appends `[:update-policy upd]` to `writeLogs[cs]`. `0` fuel. |
| **E22** | `GrantAccess` `(sid, scp, target, kSince)` | `activeHuman(sid) => [p meth]`; `scopeControlStream(m, scp) = [:some cs]`; `isSteward(m, scp, p) && passesAdminLogin(m, scp, meth)`. | Resolves `rc = resolveGrantCut(m, m.raw-write-logs, scp, cs, kSince)` (snapshotting `scp` & `[:group scp]` streams); appends `[:grant-access target rc]` to `writeLogs[cs]`. `0` fuel. |
| **E23** | `RevokeAccess` `(sid, scp, target)` | `activeHuman(sid) => [p meth]`; `scopeControlStream(m, scp) = [:some cs]`; `isSteward(m, scp, p) && passesAdminLogin(m, scp, meth)`. | Appends `[:revoke-access target]` to `writeLogs[cs]`. `0` fuel. |
| **E24** | `AddGroupMember` `(sid, scp, member, kSince)` | `activeHuman(sid) => [p meth]`; `scopeControlStream(m, scp) = [:some cs]`; `isSteward(m, scp, p) && passesAdminLogin(m, scp, meth)`. | Resolves `rc = resolveGrantCut(m, m.raw-write-logs, scp, cs, kSince)` (snapshotting `scp` & `[:group scp]` streams); appends `[:add-group-member member rc]` to `writeLogs[cs]`. `0` fuel. |
| **E25** | `RemoveGroupMember` `(sid, scp, member)` | `activeHuman(sid) => [p meth]`; `scopeControlStream(m, scp) = [:some cs]`; `isSteward(m, scp, p) && passesAdminLogin(m, scp, meth)`. | Appends `[:remove-group-member member]` to `writeLogs[cs]`. `0` fuel. |
| **E26** | `GrantDelegation` `(sid, delId, grantee, caps, life, expiresAt)` | `activeHuman(sid) => [p meth]`; `lookupDel(m, delId) == :none`; `∀ [scp cs] ∈ caps: (cs ⊆ humanRights(m, p, scp)) && sessionCanExerciseCaps(m, scp, meth, cs)`. | Appends `[:grant-delegation {:del-id delId, :grantor [:hum p], :grantee grantee, :parent :none, :caps caps, :life life, :expires-at expiresAt}]` to `authLog`. `0` fuel. |
| **E27** | `RevokeDelegation` `(sid, targetDelId)` | `activeHuman(sid) => [p meth]`; `canRevokeDelegationHumanSession(m, W.tau, p, meth, targetDelId)`. | Appends `[:revoke-delegation targetDelId {:root [:human p], :chain []}]` to `authLog`. `0` fuel. |
| **E28** | `RegisterWatch` `(sid, wid, target, mode)` | `activeHuman(sid) => [p _]`; `∀ w ∈ m.watches: w.wid ≠ wid`; `watchTargetAllowed(m, p, target) && watchModeAllowed(m, p, mode)`. | Appends `[:register-watch {:wid wid, :subscriber ([:agt a d] if mode=[:auto-react a d] else [:hum p]), :target target, :mode mode}]` to `authLog`. `0` fuel. |

### 6.4 `ExtAct` Reference — Cross-Layer Ask, Triage, & Promotion Protocol (`E29–E36`)

| ID | Transition & Exact Inputs | Atomic Floor Preconditions (All Required; Failure $\to$ `:none`) | Committed Log / Queue / State Effects |
|---|---|---|---|
| **E29** | `SubmitAsk` `(sid, c, askId, vis, req, payload, fuelAllocs)` | `activeHuman(sid) => [p _]`; `m.chans[c] = [:some cm]`; `m.asks[[c askId]] == :none`; `payloadBytes(payload) ≤ W.F.m-pay`; `openAskCount(m, c, p) < effectiveQuota(m, cm.target-scope, p)`; `buildReactEnvs(m, [[[:watch-chan c] askId.id]], scopeFuelBudget(m, cm.target-scope), fuelAllocs) = [:some newReacts]`. | Appends `[:submit-ask ask]` (`requester = p`, `prov.root = [:human p]`, `parent-ref = :none`, `status = :open-ask`) to `inboundChanLogs[c]`; enqueues `buildNotifyEnvs` and `newReacts`. |
| **E30** | `ForwardAsk` `(sid, cSrc, srcAskId, cDst, dstAskId, vis, attemptedReq, fuelAllocs)` | `cSrc ≠ cDst`; `activeHuman(sid) => [p meth]`; `m.chans[cSrc] = [:some srcCm]`, `m.asks[[cSrc srcAskId]] = [:some orig]`, `m.chans[cDst] = [:some dstCm]`; `orig.status == :open-ask`; `m.asks[[cDst dstAskId]] == :none`; `attemptedReq == orig.req`; `visLeq(vis, orig.vis)`; `((isSteward(m, srcCm.target-scope, p) && passesAdminLogin(m, srcCm.target-scope, meth)) || p == orig.requester)`; `canReadAsk(m, W.tau, [:hum p], cSrc, orig)`; `payloadBytes(orig.payload) ≤ W.F.m-pay`; `openAskCount(m, cDst, p) < effectiveQuota(m, dstCm.target-scope, p)`; `buildReactEnvs(m, [[[:watch-chan cDst] dstAskId.id]], scopeFuelBudget(m, dstCm.target-scope), fuelAllocs) = [:some newReacts]`. | Appends `[:submit-ask fwd]` (`requester = orig.requester`, `prov.root = [:human p]`, `req = orig.req`, `parent-ref = [:some [cSrc srcAskId]]`, `status = :open-ask`) to `inboundChanLogs[cDst]`; enqueues `buildNotifyEnvs` and `newReacts`. |
| **E31** | `ClarifyAsk` `(sid, c, askId, newReq, extraPayload, fuelAllocs)` | `activeHuman(sid) => [p _]`; `m.chans[c] = [:some cm]`; `m.asks[[c askId]] = [:some ask]`; `ask.status == :open-ask`; `p == ask.requester`; `payloadBytes([:pair ask.payload extraPayload]) ≤ W.F.m-pay`; `buildReactEnvs(m, [[[:watch-chan c] askId.id]], scopeFuelBudget(m, cm.target-scope), fuelAllocs) = [:some newReacts]`. | Appends `[:clarify-ask askId newReq extraPayload humanProv(p)]` to `inboundChanLogs[c]`; enqueues `buildNotifyEnvs` and `newReacts`. |
| **E32** | `ReplyAndTriage` `(sid, c, askId, boundary)` | `activeHuman(sid) => [p meth]`; `m.chans[c] = [:some cm]`; `m.asks[[c askId]] = [:some ask]`; `ask.status == :open-ask`; `isSteward(m, cm.target-scope, p) && passesAdminLogin(m, cm.target-scope, meth)`; `validTriageBoundary(W.F, m, W.tau, [:hum p], ask, boundary)`. | Appends `[:reply-ask rep]` to `inboundChanLogs[c]`, appends `[:record-triage c askId boundary]` to `writeLogs[cm.target-stream]`, and if `boundary = [:floor-escalation w]`, appends `EscEvent` to `outsideEscalationLog`. `0` fuel. |
| **E33** | `ProposePromotion` `(sid, c, propId, bundle)` | `activeHuman(sid) => [p _]`; `m.chans[c] = [:some cm]`; `bundle ≠ []`; `m.proposals[[c propId]] == :none`; `canReadBundle(m, W.tau, [:hum p], cm.target-scope, bundleRevs(bundle))`. | Appends `[:propose-promotion {:prop-id propId, :chan c, :proposer p, :bundle bundle, :prov humanProv(p)}]` to `inboundChanLogs[c]`. `0` fuel. |
| **E34** | `ApprovePromotion` `(sid, c, propId, bundle)` | `activeHuman(sid) => [p meth]`; `m.chans[c] = [:some cm]`; `m.proposals[[c propId]] = [:some prop]`; `[c propId] ∉ m.committed-proposals`; `prop.bundle == bundle`; `isSteward(m, cm.target-scope, p) && passesAdminLogin(m, cm.target-scope, meth)`; `canReadBundle(m, W.tau, [:hum p], cm.target-scope, bundleRevs(bundle))`. | Appends `[:approve-promotion propId bundle p humanProv(p)]` to `inboundChanLogs[c]`. `0` fuel. |
| **E35** | `RecordCheckPass` `(sid, c, propId, bundle, pred)` | `activeHuman(sid) => [p meth]`; `m.chans[c] = [:some cm]`; `m.proposals[[c propId]] = [:some prop]`; `[c propId] ∉ m.committed-proposals`; `prop.bundle == bundle`; `isSteward(m, cm.target-scope, p) && passesAdminLogin(m, cm.target-scope, meth)`. | Appends `[:record-check-pass propId bundle pred humanProv(p)]` to `inboundChanLogs[c]`. `0` fuel. |
| **E36** | `CommitPromotion` `(sid, c, sT, propId, bundle, fuelAllocs)` | `activeHuman(sid) => [p meth]`; `m.chans[c] = [:some cm]`; `streamScope(m, sT) = [:some scpT]`; `bundle ≠ [] && scpT == cm.target-scope`; `isSteward(m, scpT, p) && passesAdminLogin(m, scpT, meth)`; `canReadBundle(m, W.tau, [:hum p], scpT, bRevs)`; `govSatisfied(m, scpT, c, propId, bundle)`; `depsClosedForTarget(m, scpT, bRevs)`; let `tgts = [[[:watch-stream sT] seq_i] ...]` from folding `bundle`; `buildReactEnvs(m, tgts, scopeFuelBudget(m, scpT), fuelAllocs) = [:some newReacts]`. | Left-folds `[sym r] ∈ bundle` appending `[:reanchor-rev r (scopeVis(m, scpT) == [:some :pub]) [:some sym]]` at `seq_i` to `writeLogs[sT]`, appends `[:commit-promotion propId bundle humanProv(p)]` to `inboundChanLogs[c]`, and enqueues `buildNotifyEnvs(m, tgts)` and `newReacts`. |

### 6.5 `ExtAct` Reference — Reads, Queries, Inventory, Confined Tools, External I/O, & Refusal Boundaries (`E37–E48`)

| ID | Transition & Exact Inputs | Atomic Floor Preconditions (All Required; Failure $\to$ `:none`) | Committed Log / Queue / State Effects |
|---|---|---|---|
| **E37** | `ReadFact` `(sid, s, k)` | `activeHuman(sid) => [p _]`; `latestVisibleFact(m, W.tau, [:hum p], s, k) = [:some [_ v]]` (`:none` if missing or unreadable/pre-`GrantCut`). | Appends `[:obs-fact s k v]` to `obs-buf[p]`. Logs & queues unchanged. |
| **E38** | `ReadAsk` `(sid, c, askId)` | `activeHuman(sid) => [p _]`; `m.asks[[c askId]] = [:some ask]`; `canReadAsk(m, W.tau, [:hum p], c, ask)`. | Appends `[:obs-ask c ask]` to `obs-buf[p]`. Logs & queues unchanged. |
| **E39** | `ReadReplies` `(sid, c, askId)` | `activeHuman(sid) => [p _]`; `m.asks[[c askId]] = [:some ask]`; `canReadAsk(m, W.tau, [:hum p], c, ask)`. | Appends `[[:obs-reply c r] | r ∈ get(m.replies, [c askId], [])]` to `obs-buf[p]`. Logs & queues unchanged. |
| **E40** | `ResolveSymbol` `(sid, v, sym)` | `activeHuman(sid) => [p _]`. (`resolveView` is total, returning `:found`, `:not-found`, or `:unauthorized`.) | Appends `[:obs-resolve v sym resolveView(m, W.tau, [:hum p], v, sym, :none)]` to `obs-buf[p]`. |
| **E41** | `RunQuery` `(sid, q)` | `activeHuman(sid) => [p _]`. (`evalQuery` filters facts via `canReadFact` prior to projection.) | Appends `[:obs-query evalQuery(m, W.tau, [:hum p], q)]` to `obs-buf[p]`. |
| **E42** | `InspectInventory` `(sid, v)` | `activeHuman(sid) => [p _]`; `exportInventory(m, W.tau, [:hum p], v) = [:some inv]` (`:none` if view missing or `vm.scope-id` unreadable). | Appends `[:obs-inventory v inv]` to `obs-buf[p]`. |
| **E43** | `InvokeTool` `(sid, revId, h, freshIds, fuelAllocs)` | `activeHuman(sid) => [p meth]`; `canReadRev(m, W.tau, [:hum p], revId)`; `capHandlePassesAdminLogin(m, meth, h)`; `m.revs[revId] = [:some revRec] && revRec.payload == [:code prog]`; `execProg(W.F, m, W.tau, [:hum p], p, h, W.E, prog) = [:some effects]` *(enforcing `checkCapHandle(W.F, m, W.tau, [:hum p], h) == true` first, even when `prog == []`)*; `applyStagedEffects(m, [:hum p], p, humanProv(p), W.logs, freshIds, effects) = [:some [l' tgts]]`; let **`m' = fold(W.F, l')`**; `buildReactEnvs(m', tgts, maxTargetBudget(m', tgts), fuelAllocs) = [:some newReacts]`. | Updates `logs := l'`; appends `buildNotifyEnvs(m', tgts)` to `q-notify` and `newReacts` to `q-react` (evaluated strictly on post-effect `m'`). |
| **E44** | `UnsolicitedExtTrigger` `(π, arg, obsStream, factKey, fuelAllocs)` | `streamScope(m, obsStream) = [:some scp]`; `m.scopes[scp] = [:some sc]`; `π ∈ W.F.pi-io && π ∈ sc.ext-grant-policy`; `buildReactEnvs(m, [[[:watch-stream obsStream] seq]], scopeFuelBudget(m, scp), fuelAllocs) = [:some newReacts]`. | Evaluates `vObs = W.E(π, arg)`; appends `[:attested-ext-obs π arg vObs factKey]` (`prov.root = [:scope-recovery scp]`) to `writeLogs[obsStream]`; enqueues `buildNotifyEnvs` and `newReacts`. |
| **E45** | `ForgeExtObs` `(sid, s, π, arg, fakeVal)` | **Unconditionally `false` (`:none`).** | Always refused (`execStep_forgeExtObs_none`). |
| **E46** | `AgentFuelAttempt` `(a, delId, s, k, v)` | **Unconditionally `false` (`:none`).** | Always refused (`execStep_agentFuelAttempt_none`): agents cannot fire fuel-injecting `ExtAct`s. |
| **E47** | `MutateExtWorld` `(E')` | Always enabled (`true`, physical environment change outside Softland). | Sets `W.E := E'`. `logs`, `tau`, `q-notify`, `q-react`, `obs-buf`, and `fold(W.F, W.logs)` are 100% invariant. |
| **E48** | `RecordFloorObstruction` `(obsId, c, askId, req, reason)` | `∀ o ∈ m.obstructions: o.obs-id ≠ obsId`; **`W.F.floor-obstructed(req) == true`**; `m.asks[[c askId]] = [:some ask]` with `ask.req == req`. | Appends `[:record-floor-obstruction {:obs-id obsId, :bound-chan c, :bound-ask-id askId, :bound-req req, :reason reason}]` to `authLog`. `0` fuel. |

### 6.6 `AutoAct` & `AgentAction` Reference — Automated Reactive Turns & Stale Drop (`A1` [`AA1–AA17`] & `A2`)

**Transition `A1` · `ExecReactAgent(idx, act, fuelAllocs)`:**
1. **Envelope & Cut-Time Authority Gate:** `W.q-react[idx] = [:some env]`, `env.fuel ≥ 1`, and `reactEnvAuthorized(m, W.tau, env) = [:some [root effR chain]]` (let `actor = [:agt env.agent-id env.agent-del-id]` and `prov = {:root [:human root], :chain chain}`).
2. **Sub-Action Gate (`execAgentAction` -> `[:some [l1 tgts obs']]`, `AA1–AA17`):**
   - **`AA1` `:idle`:** Always succeeds (`l1 = W.logs`, `tgts = []`, `obs' = W.obs-buf`).
   - **`AA2` `[:append-fact s k v]`:** Requires `canWriteStream(m, W.tau, actor, s)`; appends `[:append-fact k v]` at `seq` to `writeLogs[s]`, `tgts = [[[:watch-stream s] seq]]`.
   - **`AA3` `[:grant-delegation newDelId grantee caps life expiresAt]`:** Requires `lookupDel(m, newDelId) == :none`, `lookupDel(m, env.agent-del-id) = [:some parRec]`, expiry clamped (`parRec.expires-at = [:some tp] → expiresAt = [:some tc] ∧ tc ≤ tp`), and `∀ [scp cs] ∈ caps: (:delegate-authority ∈ get(effR, scp, [])) && (cs ⊆ get(effR, scp, []))`; appends child `Delegation` (`grantor = actor`, `parent = [:some env.agent-del-id]`) to `authLog`, `tgts = []`.
   - **`AA4` `[:revoke-delegation targetDelId]`:** Requires `canRevokeDelegation(m, W.tau, actor, targetDelId)`; appends `[:revoke-delegation targetDelId prov]` to `authLog`, `tgts = []`.
   - **`AA5` `[:submit-ask c askId vis req payload]`:** Requires `m.chans[c] = [:some cm]`, `m.asks[[c askId]] == :none`, `actorHasCap(m, W.tau, actor, cm.target-scope, :emit-ask)`, `payloadBytes(payload) ≤ W.F.m-pay`, `openAskCount(m, c, root) < effectiveQuota(m, cm.target-scope, root)`; appends `[:submit-ask ask]` to `inboundChanLogs[c]`, `tgts = [[[:watch-chan c] askId.id]]`.
   - **`AA6` `[:forward-ask cSrc srcAskId cDst dstAskId vis attemptedReq]`:** Requires `cSrc ≠ cDst`, `m.chans[cSrc] = [:some srcCm]`, `m.asks[[cSrc srcAskId]] = [:some orig]`, `m.chans[cDst] = [:some dstCm]`, `orig.status == :open-ask`, `m.asks[[cDst dstAskId]] == :none`, `attemptedReq == orig.req`, `visLeq(vis, orig.vis)`, `(actorHasCap(srcCm.target-scope, :triage-reply) || (root == orig.requester && actorHasCap(srcCm.target-scope, :emit-ask)))`, `canReadAsk(m, W.tau, actor, cSrc, orig)`, `actorHasCap(dstCm.target-scope, :emit-ask)`, `payloadBytes(orig.payload) ≤ W.F.m-pay`, `openAskCount(m, cDst, root) < effectiveQuota(m, dstCm.target-scope, root)`; appends forwarded ask (`requester = orig.requester`, `prov = prov`, `parent-ref = [:some [cSrc srcAskId]]`) to `inboundChanLogs[cDst]`, `tgts = [[[:watch-chan cDst] dstAskId.id]]`.
   - **`AA7` `[:clarify-ask c askId newReq extraPayload]`:** Requires `m.chans[c] = [:some cm]`, `m.asks[[c askId]] = [:some ask]`, `ask.status == :open-ask`, `root == ask.requester`, `actorHasCap(cm.target-scope, :clarify-ask)`, `payloadBytes([:pair ask.payload extraPayload]) ≤ W.F.m-pay`; appends `[:clarify-ask askId newReq extraPayload prov]` to `inboundChanLogs[c]`, `tgts = [[[:watch-chan c] askId.id]]`.
   - **`AA8` `[:reply-and-triage c askId boundary]`:** Requires `m.chans[c] = [:some cm]`, `m.asks[[c askId]] = [:some ask]`, `ask.status == :open-ask`, `actorHasCap(cm.target-scope, :triage-reply)`, `validTriageBoundary(W.F, m, W.tau, actor, ask, boundary)`; appends `[:reply-ask rep]` to `c`, `[:record-triage c askId boundary]` at `seq` to `cm.target-stream` (and `EscEvent` to `outsideEscalationLog` if `:floor-escalation`), `tgts = [[[:watch-stream cm.target-stream] seq]]`.
   - **`AA9` `[:propose-promotion c propId bundle]`:** Requires `m.chans[c] = [:some cm]`, `bundle ≠ []`, `m.proposals[[c propId]] == :none`, `canReadBundle(m, W.tau, actor, cm.target-scope, bundleRevs(bundle))`; appends proposal (`proposer = root`, `prov = prov`) to `c`, `tgts = []`.
   - **`AA10` `[:approve-promotion c propId bundle]`:** Requires `m.chans[c] = [:some cm]`, `m.proposals[[c propId]] = [:some prop]`, `[c propId] ∉ m.committed-proposals`, `prop.bundle == bundle`, `actorHasCap(cm.target-scope, :manage-policy)`, `canReadBundle(m, W.tau, actor, cm.target-scope, bundleRevs(bundle))`; appends approval (`approver = root`, `prov = prov`) to `c`, `tgts = []`.
   - **`AA11` `[:commit-promotion c sT propId bundle]`:** Requires `m.chans[c] = [:some cm]`, `streamScope(m, sT) = [:some scpT]`, `bundle ≠ []`, `scpT == cm.target-scope`, `canWriteStream(m, W.tau, actor, sT)`, `canReadBundle(m, W.tau, actor, scpT, bRevs)`, `govSatisfied(m, scpT, c, propId, bundle)`, `depsClosedForTarget(m, scpT, bRevs)`; left-folds `[sym r] ∈ bundle` appending `[:reanchor-rev r (scopeVis(m, scpT) == [:some :pub]) [:some sym]]` at `seq_i` to `sT` (`tgts = [[[:watch-stream sT] seq_i] ...]`) and appends `[:commit-promotion propId bundle prov]` to `c`.
   - **`AA12` `[:update-policy scp upd]`:** Requires `scopeControlStream(m, scp) = [:some cs]` and `actorHasCap(m, W.tau, actor, scp, :manage-policy)`; appends `[:update-policy upd]` to `cs`, `tgts = []`.
   - **`AA13` `[:read-fact s k]`:** Requires `latestVisibleFact(m, W.tau, actor, s, k) = [:some [_ v]]`; appends `[:obs-fact s k v]` to `obs-buf[root]`, `tgts = []`.
   - **`AA14` `[:resolve-symbol v sym]`:** Appends `[:obs-resolve v sym resolveView(m, W.tau, actor, v, sym, :none)]` to `obs-buf[root]`, `tgts = []`.
   - **`AA15` `[:run-query q]`:** Appends `[:obs-query evalQuery(m, W.tau, actor, q)]` to `obs-buf[root]`, `tgts = []`.
   - **`AA16` `[:inspect-inventory v]`:** Requires `exportInventory(m, W.tau, actor, v) = [:some inv]`; appends `[:obs-inventory v inv]` to `obs-buf[root]`, `tgts = []`.
   - **`AA17` `[:invoke-tool revId h freshIds]`:** Requires `canReadRev(m, W.tau, actor, revId)`, `m.revs[revId] = [:some revRec] && revRec.payload == [:code prog]`, `execProg(W.F, m, W.tau, actor, root, h, W.E, prog) = [:some effects]` *(enforcing `checkCapHandle(W.F, m, W.tau, actor, h) == true` as its first check even when `prog == []`, and injecting `0` fresh fuel even if `prog` executes `Op.callExternal`!)*, and `applyStagedEffects(m, actor, root, prov, W.logs, freshIds, effects) = [:some [l1 tgts]]`.
3. **Ancestor Usage Charge & Post-Effect Strict Linear Fuel Descent:**
   - Appends `l2 = appendAuthEvent(l1, [:record-del-use chain])` (incrementing `del-uses` on every link in `chain`).
   - Re-folds **`m' = fold(W.F, l2)`** and requires `buildReactEnvs(m', tgts, env.fuel - 1, fuelAllocs) = [:some newReacts]`.
   - Updates `W.logs := l2`, `W.q-notify := W.q-notify ++ buildNotifyEnvs(m', tgts)`, `W.q-react := removeAt(W.q-react, idx) ++ newReacts`, `W.obs-buf := obs'`.

**Transition `A2` · `DropStaleReact(idx)`:**
- **Preconditions:** `W.q-react[idx] = [:some env]`, `env.fuel ≥ 1`, AND `reactEnvAuthorized(m, W.tau, env) == :none`.
- **Effects:** Sets `W.q-react := removeAt(W.q-react, idx)`. Zero log appends, zero usage charges, zero observations (`Φ` strictly decreases by `env.fuel ≥ 1`).

### 6.7 `DeliverAct` Reference — Passive Watch Notification Delivery (`D1`)

**Transition `D1` · `DeliverWatchNotify(idx)`:**
- **Preconditions:** `W.q-notify[idx] = [:some env]`.
- **Effects:** Removes `W.q-notify[idx]`. Evaluates cut-time `canReadFactHuman` (for `[:watch-stream s]`) or `canReadAsk` (for `[:watch-chan c]`) on current `m = fold(W.F, W.logs)`: appends `[:obs-watch-stream ...]` or `[:obs-watch-chan ...]` to `W.obs-buf[env.subscriber]` iff currently authorized; otherwise drops silently.

### 6.8 Lock-Free Concurrency, Single-Log Optimistic Ordering, & Retry Semantics Under `C3`

1. **Per-Log Partitioned Serialization Without Global Locks:**
   - Most writes (`AppendFact`, `PublishRev`, `PublishChannel`, `SetLocalBind`, `AddDepEdge`, `RemoveDepEdge`, `UpdatePolicy`, `GrantAccess`, `RevokeAccess`, `AddGroupMember`, `RemoveGroupMember`) append to **a single stream `writeLogs[s]`**. Independent streams commit in parallel with zero cross-stream synchronization.
   - Inbound asks, clarifications, proposals, approvals, and check passes (`SubmitAsk`, `ForwardAsk`, `ClarifyAsk`, `ProposePromotion`, `ApprovePromotion`, `RecordCheckPass`) append to **a single channel `inboundChanLogs[c]`**.
   - Single-scope coupled transitions (`ReplyAndTriage` appending to `c` + `cm.target-stream` + optional `outsideEscalationLog`; `CommitPromotion` appending `reanchorRev`s to `sT` + `commitPromotion` to `c`) operate strictly inside **one target scope `cm.target-scope`** (`scpT == cm.target-scope`), requiring only single-scope partition atomicity — never a multi-layer lock.
2. **Deterministic Optimistic Concurrency & Retry Rules for Implementers:**
   - **Sequence & Cursor Validation:** Every stream append assigns `seq = |writeLogs[s]|`. If a concurrent writer advances `|writeLogs[s]|`, `PublishChannel` remains valid whenever `cursor ≤ newLen`; `:forward-only` `GrantAccess` / `AddGroupMember` MUST resolve `resolveGrantCut` at the **actual commit cut** of `writeLogs` so concurrent pre-grant writes are never leaked.
   - **Fresh-ID Collision Retries:** `CreateBundle`, `CreateExtraStream`, `CreateViewOnStream`, `Login` (`newSid`), `GrantDelegation` (`delId`), `RegisterWatch` (`wid`), `SubmitAsk`/`ForwardAsk` (`askId`), `ProposePromotion` (`propId`), `PublishRev` (`revId`), and `InvokeTool` (`freshIds`) reject duplicate IDs atomically (`:none`). On an ID collision race, a client safely retries by allocating a fresh unused ID and re-submitting (for content-addressed `RevId`, if identical revision `r` was already published to a readable scope, the client simply binds or promotes `r`).
   - **Idempotency & Non-Replay Guards:** `ReplyAndTriage` is guarded by `ask.status == :open-ask` (concurrent duplicate triage attempts see `:triaged` and return `:none` cleanly). `CommitPromotion` is guarded by `[c propId] ∉ m.committed-proposals` (concurrent or replayed commit attempts return `:none`, guaranteeing exact one-shot promotion).
   - **Arbitrary Queue Reordering Tolerance:** Both `Q_notify` and `Q_react` support out-of-order pop at arbitrary `idx`, re-verifying live `MatState` (`GrantCut`, `RevokeAccess`, `RevokeDelegation`, `stewards`, expiry, `del-uses`) at delivery/execution time (`O10, O12`).

---

## 7. Empirical Semantic Cut & Complete 1-to-1 Traceability Reference

### 7.1 Explicit Empirical Semantic Cut Boundary (`02 §6`)

| Boundary Side | Exact Domain Scope |
|---|---|
| **Outside Mechanical Formalization** *(Empirical / Human / Operational)* | **1. Prose-to-`TaskReq` Translation:** Mapping open-ended human language (*"import a PDF"*) into typed `{:tag :req-prims :req-ext-prims}`. **2. Physical Sybil Identity Proofing:** Social/external verification of whether two external identities belong to one human (backed mechanically by `EnrollPolicy` + per-sender `QuotaPolicy`). **3. Domain Quality & Taste:** Converter accuracy, guide clarity, and community choice of mutable defaults. **4. Physical Key Custody & Host Security:** Offline protection of `R_scope` / `R_human` keys, OS/hardware integrity beneath the Floor, and engineering review of `Outside Softland Repo` code deployments. **5. Broader Spatial Medium UX:** Renderer, visual trails, and spatial layout (unconstrained per `P7`). **6. Concrete Numeric Tuning & Hardware Latency:** Wall-clock throughput and tuning `initQuota = 16`, `initFuel = 8`, `B_max`, `Q_cap`, `M_pay`. |
| **Inside Mechanical Formalization** *(Specified Above & Machine-Proved in `04-lean/`)* | **1.** Pure deterministic 4-log `fold(F, Λ)`, `AttestedExtObs` cold replay, & `ForgeExtObs` refusal (`O1`). **2.** Post-genesis extensibility without redeploy & universal arbitrary-scope non-lockout + anti-hijack recovery (`O2, O3`). **3.** Unbounded $N$-user private non-interference (incl. joint-triage `.viewSymPtr`), uniform `passesAdminLogin`, 7-dim `CapHandle` + scope taint/`Declassify`, & live multi-scope per-stream `GrantCut` (`O4, O5, O10`). **4.** Arbitrary $K$-deep cycle-safe `resolveView`, 1-hop vs. transitive `pin`, 3-state `Unoverride`, per-sender quotas, admitted-only vouching, cumulative `ClarifyAsk`, forwarder-charged non-widening `ForwardAsk`, channel-bound 3-boundary triage, & one-shot `(Sym, RevId)` `UpdatePolicy`-safe promotion (`O6–O9, O11`). **5.** Arbitrary-$D$ multi-scope delegation, ancestor usage charging, watch ownership, transitive revocation, post-effect per-scope `FuelBudget` (`0..B_max`), & well-founded `<_lex` linear-fuel quiescence (`O12–O14`, `M15.1–9`). |

### 7.2 Constitutional & Product Statement Traceability Matrix (`C1–C3`, `P1–P44`)

| Statement | Tag | Derived Spec Sections, Schemas, & Transitions | Math & Lean Verification (`03 rev: 5`, `04-lean rev: 3`) |
|---|---|---|---|
| **C1** | Constitutional | §§1.1, 1.4–1.5, 3.6–3.7, 4.5 (`Logs`, `fold`, `foldStreamPrefix`, `E44, E45, E47`) | `M3, M7–M9, M13`; `O1`, `O8`, `M15.1`, `M15.6` |
| **C2** | Constitutional | §§1.1, 2.1–2.4, 3.8 (`FloorConfig`, 11 policy spectrums, `E21`) | `M2, M4, M14, M15`; `O14`, `Break_M15_1..9` |
| **C3** | Constitutional | §§1.1, 1.4, 5.1, 5.4, 5.6, 6.8 (`E19, A1, A2, D1`, lock-free retries) | `M3, M7, M10–M13`; `O7, O9, O10, O12, O13`, `M15.6` |
| **P1** | `LOCKED-SID` | §§1.3, 1.5, 3.3, 3.8 (`F.root` genesis `:base` bundle, `ScopeState`, `RevRecord`) | `M4, M5, M13`; `O2, O14` (empirical richness: §7.1 #3) |
| **P2** | `LOCKED-SID` | §§1.3, 2.3, 4.2, 5.2 (`HumanId`, `stewards`, `humanRights`, `E29`) | `M1, M6, M9, M13`; `O2, O6` |
| **P3** | `LOCKED-SID` | §§3.3, 3.5–3.6, 4.1–4.4 (`ArtifactPayload`, `Prog`, `QueryDef`, `E15, E43`) | `M7, M8, M10`; `O2, O5` (empirical prose: §7.1 #1) |
| **P4** | `LOCKED-SID` | §§1.4, 3.3, 3.6 (`WritePayload`, `RevRecord`, `:code` & `:append-fact` in `writeLogs`) | `M3, M8, M10`; `O1, O5` |
| **P5** | `LOCKED-SID` | §§2.1, 2.3, 3.7, 6.3 (`E15, E16, E21, E36` with fixed `FloorConfig`) | `M2, M5, M7, M13`; `O2` |
| **P6** | `LOCKED-SID` | §§1.5, 3.3, 5.1, 5.4 (`EdgeBind`, `LocalBind`, `committed-pub`, `O7, O8`) | `M7, M10`; `O7, O8` |
| **P7** | `LOCKED-SID` | §§1.2–1.3, 2.4, 3.8, 7.1 (minimal Floor, separated containers, 11 spectrums) | `M1, M2, M4`; `O2, O14` (spatial UI cut: §7.1 #5) |
| **P8** | `DERIVED-DEFAULT` | §§1.3, 2.1, 2.3 (`FloorConfig` vs uniform per-scope `stewards` & `admin-login-methods`) | `M1, M2, M5`; `O2, O3, O4`, `M15.2` |
| **P9** | `DERIVED-DEFAULT` | §§1.2–1.3, 3.1 (`HumanId`/`AgentId`/`R_scope`/`R_human`; fresh `StreamId`/`ScopeId`/`ViewId`/`ChanId`, `E11–E13`) | `M1, M3, M4`; `O14` |
| **P10** | `DERIVED-DEFAULT` | §§1.4–1.5, 3.3, 3.7 (immutable `RevRecord`/`AskRecord`/`WriteEvent` vs folded bindings) | `M1, M3, M10`; `O1, O7, O8` |
| **P11** | `SEED-PROPOSED` | §§5.1–5.4 (`resolveView`, `ForwardAsk`, `CommitPromotion` across arbitrary $K$ hops) | `M7, M9, M10`; `O9` |
| **P12** | `SEED-PROPOSED` | §§5.1, 6.3, 6.8 (`E19 AddDepEdge` lock-free; `visited` `[:cycle-cut v u]` & `[:unauth-edge u]`) | `M7, M13`; `O9`, `M15.6` |
| **P13** | `DERIVED-DEFAULT` | §§3.3, 3.8 #1, 5.1, 6.3 (`EdgeBind`, `E17 PublishChannel` `cursor ≤ |stream|`, 1-hop vs transitive `pin`) | `M4, M7`; `O8, O14`, `M15.6` |
| **P14** | `SEED-PROPOSED` | §§3.3, 3.8 #2, 5.1, 6.3 (`LocalBind` `:override \| :suppress \| :inherit`, `E18` lossless `Unoverride`) | `M4, M7`; `O8, O14` |
| **P15** | `DERIVED-DEFAULT` | §§3.3, 3.8 #2, 5.1 (`get(pf.local-bind, sym, :inherit)` default fall-through) | `M4, M7`; `O8, O14` |
| **P16** | `LOCKED-SID` | §§2.4, 3.3–3.4, 4.1–4.2 (`ScopeState`, `Cap`, `humanRights`, `actorRights`) | `M6, M13`; `O2, O4` |
| **P17** | `SEED-PROPOSED` | §§3.4–3.5, 4.3, 5.1, 5.3 (`canReadFact`, `evalQuery`, `resolveView`, `resolveViewJoint`) | `M5–M8, M11`; `O4, O5, O10`, `M15.3, M15.5`, `Exploit 1` |
| **P18** | `SEED-PROPOSED` | §§2.3 Tiers 1–2, 3.2, 6.2 (`AuthDesc`, pinned `CredBind`, uniform `passesAdminLogin`, `E4–E6`) | `M5`; `O2, O3, O4`, `M15.2`, `Exploit 6` |
| **P19** | `SEED-PROPOSED` | §§2.3 Tier 3, 3.2, 6.2 (`scope-recs`, `hum-recs`, `E7 RecoverScope`, `E8 RotateScopeRecovery`, `E9 RecoverPrincipal`) | `M2, M5`; `O3, O4`, `M15.2` (key custody: §7.1 #4) |
| **P20** | `DERIVED-DEFAULT` | §§3.8 #5, 5.2, 6.2 (`EnrollPolicy`, `isAdmittedPrincipal`, `canVouchBySession`, `E1–E3`) | `M4, M5, M9`; `O6, O14`, `Exploit 5` (Sybil cut: §7.1 #2) |
| **P21** | `SEED-PROPOSED` | §§4.1–4.4 (`CapHandle`, disjoint caps, `visLeq`, `TVal` scope taint + `Declassify`, `usedIds`) | `M8`; `O5`, `M15.3`, `Exploit 12` |
| **P22** | `DERIVED-DEFAULT` | §§3.8 #9, 4.1 (`defaultCapHandle` pure confined day-1 execution) | `M4, M8`; `O5, O14` |
| **P23** | `DERIVED-DEFAULT` | §§3.3, 3.4, 3.8 #3, 4.3 (`Visibility` `:priv \| :bilateral \| :group \| :pub`, `canReadVis`, `visLeq`) | `M4, M6, M9`; `O6, O14` |
| **P24** | `DERIVED-DEFAULT` | §§3.4, 3.8 #4, 4.4, 6.3 (`GrantCut`, `ResolvedGrantCut`, `resolveGrantCut` on `scp` + `.group scp` & live `writeLogs`) | `M4, M6, M7, M11`; `O10, O14`, `M15.5`, `Exploit 11, R2_1, R2_2` |
| **P25** | `LOCKED-SID` | §§3.5, 6.5–6.6 (`ExportInventory`, `exportInventory`, `E42, AA16`) | `M7, M9`; `O2, O9, O11` |
| **P26** | `LOCKED-SID` | §§5.3, 6.4 (`TaskReq`, `TriageBoundary`, `validTriageBoundary`, `E32, AA8`) | `M9`; `O11` (prose-to-`TaskReq` cut: §7.1 #1) |
| **P27** | `SEED-PROPOSED` | §§2.1, 3.5, 5.3 (`F.piAll = piPure ++ piVer ++ piIO` unforgeable manifest) | `M2, M9`; `O11`, `M15.7` |
| **P28** | `LOCKED-SID` | §§1.4, 5.2–5.4, 6.4 (`inboundChanLogs`, asks/clarifications/replies/watches/promotions) | `M3, M9, M10`; `O6–O9` |
| **P29** | `SEED-PROPOSED` | §§5.2, 6.4 (`E29–E32, AA5–AA8`: Floor-stamped requester, `:open-ask` gate, locked non-widening `ForwardAsk`, requester-only `ClarifyAsk`) | `M1, M3, M9`; `O6, O9, O11`, `M15.5, M15.7`, `Exploit 2, 3` |
| **P30** | `DERIVED-DEFAULT` | §§2.2, 3.8 #6, 5.2, 6.4 (`payloadBytes`, `effectiveQuota ≤ F.q-cap`, forwarder-charged `openAskCount`, cumulative `ClarifyAsk ≤ F.m-pay`) | `M2, M4, M9`; `O6, O14`, `M15.5`, `Exploit 2, 4` |
| **P31** | `LOCKED-SID` | §§5.3, 6.4–6.5 (`TriageBoundary`, `resolveViewJoint`, `canReadPtrJoint`, `(chan, askId, req)`-bound `FloorObstruction`, `E32, E48`) | `M3, M9`; `O4, O6, O11`, `M15.7`, `Exploit 1, 13` |
| **P32** | `SEED-PROPOSED` | §§5.6, 6.3, 6.6–6.7 (`watchTargetAllowed`, `watchModeAllowed`, `reactEnvAuthorized`, `E28, A1, A2, D1`) | `M6, M11`; `O10, O12`, `M15.4, M15.5`, `Exploit 10` |
| **P33** | `DERIVED-DEFAULT` | §§3.3, 3.8 #8, 5.6 (`WatchMode` `:pull-only \| :notify-on-change \| [:auto-react ag d]`) | `M4, M11, M12`; `O10, O13, O14` |
| **P34** | `SEED-PROPOSED` | §§3.6, 5.4, 6.4 (`ApprovalKey` binding `[[Sym RevId] ...]`, one-shot `committed-proposals`, `canReadBundle`, `E33–E36`) | `M10`; `O7`, `M15.8`, `Exploit 7` |
| **P35** | `SEED-PROPOSED` | §§3.3, 5.4, 6.3–6.4 (`committed-pub`, `chainRawHasCap`, `depsClosedForTarget` vs `revsClosedWithoutReanchor`, `E15, E18, E36`) | `M6, M10`; `O7, O9`, `M15.8`, `Exploit 8, R2_3, R2_5` |
| **P36** | `DERIVED-DEFAULT` | §§3.3, 3.8 #7, 5.4 (`PromoGov = {:min-approvals :required-checks}`, `isDirectCommitGov`, `govSatisfied`) | `M4, M10`; `O7, O14`, `M15.8`, `Exploit 8` |
| **P37** | `SEED-PROPOSED` | §§4.1–4.3, 4.5, 6.5 (`Op.callExternal`, `h.ext-io`, explicit `obsStream`, `E43, E44`) | `M2, M8`; `O1, O5, O11`, `M15.1` |
| **P38** | `DERIVED-DEFAULT` | §§3.3, 3.8 #9, 4.2 (`ExtGrantPolicy ⊆ F.pi-io`, default `[]` pure-only) | `M4, M8`; `O1, O5, O11, O14` |
| **P39** | `SEED-PROPOSED` | §§1.5, 4.3, 4.5, 6.5 (`[:attested-ext-obs ...]`, `Op.forgeExtObs` & `E45 ForgeExtObs` refusal, cold replay) | `M3, M8`; `O1`, `M15.1` |
| **P40** | `LOCKED-SID` | §§1.3, 5.5–5.6, 6.6 (`AgentId`, `ReactEnv`, `A1 ExecReactAgent` over `AA1–AA17`) | `M6, M11, M12`; `O12, O13` |
| **P41** | `SEED-PROPOSED` | §§3.6, 5.2, 5.4–5.6, 6.3, 6.6 (`Delegation`, `validChain`, non-ambient `:read-data`, `recordDelUse`, `E26, E27, AA3, AA4`) | `M1, M6, M11`; `O10, O12`, `M15.4` |
| **P42** | `DERIVED-DEFAULT` | §§3.3, 3.8 #10, 5.5 (`DelegationLife` `[:bounded limit] \| :standing`) | `M4, M6`; `O12, O13, O14` |
| **P43** | `SEED-PROPOSED` | §§5.6, 6.2, 6.5–6.6 (`Φ`, `Ψ`, `E10 ClockTick` `0` fuel, `E46 AgentFuelAttempt` `:none`, `AA17` `0` fresh fuel, `env.fuel - 1`) | `M2, M12, M13`; `O13`, `M15.9` |
| **P44** | `DERIVED-DEFAULT` | §§3.8 #11, 4.4, 5.6, 6.5–6.6 (`FuelBudget ∈ {0..F.b-max}`, post-effect `fold(F, l')` per-scope `buildReactEnvs`) | `M2, M4, M12`; `O13, O14`, `Exploit 9, 14, R2_4` |

### 7.3 Complete Machine-Checked Lean 4 Theorem (`41/41`) & Closed Exploit (`19/19`) Verification Index

#### A. All 41/41 Top-Level Audited Lean 4 Theorems (`04-lean/MANIFEST.md` `rev: 3`)

| # | Lean 4 Fully-Qualified Theorem | Hostile Story / Role | Specified In Sections |
|---:|---|---|---|
| 1 | `Softland.Falsify.gear4A_all_pass` | Gear 4A `22/22` executable kernel `rfl` traces (`H1–H12`, `O14`, `M15.1–9`) | §§1–6 |
| 2 | `Softland.TheoremsCore.Safe_LogMonotonicity_And_ReplayDeterminism` | `O1` Safety (`H11`: `Λ ⊑ Λ'`, `ForgeExtObs = none`, `fold` independent of `E`) | §§1.5, 4.5, 6.5 (`E44, E45, E47`) |
| 3 | `Softland.TheoremsCore.Reach_ExternalIngestAndReplay` | `O1` Reachability (`H11`: pure-only refusal, spoof refusal, I/O ingest, cold replay) | §§4.3, 4.5, 6.5 (`E43–E45, E47`) |
| 4 | `Softland.TheoremsCore.Safe_PostGenesisBootstrapAuthority` | `O2` Safety (`H1`: all 11 non-steward `:base` mutation classes refused; zero `:system` oracle) | §§1.3, 2.3, 6.3–6.4 |
| 5 | `Softland.TheoremsCore.Reach_PostGenesisBootstrap` | `O2` Reachability (`H1`: add steward, auth catalog + login, query, quota, tool run) | §§2.3, 3.5, 4.3, 6.2–6.5 |
| 6 | `Softland.TheoremsCore.Safe_RecoveryAnchorImmutability_And_Isolation` | `O3` Safety (`H2`: `R_scope(:base)` persistence, anti-hijack `scopeRestriction`, uniform `passesAdminLogin`) | §§2.3, 6.2–6.5 (`E7–E9, E21, E26, E43`) |
| 7 | `Softland.TheoremsCore.Reach_UniversalScopeNonLockout` | `O3` Universal Reachability (`∀` reachable `W`, `∀ scp` with valid possessed `R_scope(scp)`) | §§2.3 Tier 3, 6.2 (`E1, E4, E7`) |
| 8 | `Softland.TheoremsCore.Reach_UniversalNonLockout` | `O3` Root Universal Non-Lockout (`∀` reachable `W`, `:base` stewardship recoverable) | §§2.1, 2.3 Tier 3, 6.2 (`E1, E4, E7`) |
| 9 | `Softland.TheoremsCore.Reach_LockoutThenRecover` | `O3` Concrete Reachability (`H2`: lockout + `InvokeTool`/`GrantDelegation` refusal + recovery + anti-hijack) | §§2.3, 6.2–6.5 |
| 10 | `Softland.TheoremsCore.Safe_AntiImpersonation_And_PrivateNonInterference` | `O4` Safety (`H3, H9`: snapshot-pinned auth + unconditional `ObsBuf`/query/view/`resolveViewJoint` triage NI) | §§2.3, 3.4–3.5, 5.1, 5.3 |
| 11 | `Softland.TheoremsCore.Reach_StewardAndPrivateUserCoexistence` | `O4` Reachability (`H3`: rogue `:base` catalog edit & `.viewSymPtr` probe refused; User $i$ unaffected) | §§2.3, 5.3, 6.2–6.5 |
| 12 | `Softland.TheoremsCore.Safe_CodeAsData_Confinement_Taint_And_NonInterference` | `O5` Safety (`H4, H11`: 7-dim confinement, disjoint `managePolicy`, taint/`Declassify`, slice NI, `usedIds` nodup) | §§4.1–4.4, 6.5 (`E43, AA17`) |
| 13 | `Softland.TheoremsCore.Reach_UntrustedTool_DeniedAttacks_And_ExplicitDeclassify` | `O5` Reachability (`H4`: trojan 5-attack denial, pure confined success, explicit `Declassify` success) | §§4.1–4.4, 6.5 (`E43`) |
| 14 | `Softland.TheoremsProtocol.Safe_InboundChannelIsolation_AntiSpoof_And_Quota` | `O6` Safety (`H5`: channel isolation, `visLeq`, forwarder `openAskCount`, cumulative `ClarifyAsk ≤ M_pay`, vouch gates) | §§5.2, 6.2, 6.4 (`E1–E3, E29–E32`) |
| 15 | `Softland.TheoremsProtocol.Reach_DualAskTriageUnderFlood` | `O6` Reachability (`H5`: flood/snoop/spoof/Sybil denial while honest peer asks + `ClarifyAsk` deliver & triage) | §§5.2, 6.4 (`E29–E32`) |
| 16 | `Softland.TheoremsProtocol.Safe_TOCTOUFree_And_DepClosedPromotion` | `O7` Safety (`H6, H10`: exact `(Sym, RevId)`, one-shot `propId`, `canReadBundle`, `PromoGov`, `revsClosedWithoutReanchor`, post-`UpdatePolicy` human & agent `committedPub`) | §§5.4, 6.3–6.4 (`E15, E18, E21, E33–E36`) |
| 17 | `Softland.TheoremsProtocol.Reach_Promotion_SwapReject_CloseAndCommit` | `O7` Reachability (`H6`: swap/symbol-hijack/replay/theft/dangling refusal; closed commit + post-narrowing read) | §§5.4, 6.3–6.4 |
| 18 | `Softland.TheoremsProtocol.Safe_PinnedStability_LiveTracking_And_LosslessOverride` | `O8` Safety (`H7`: clamped `cursor ≤ \|stream\|`, 1-hop & multi-hop `pin` invariance, 3-state `Unoverride`) | §§1.5, 5.1, 6.3 (`E17, E18`) |
| 19 | `Softland.TheoremsProtocol.Reach_EvolutionSpectrum_PinLiveOverrideRetract` | `O8` Reachability (`H7`: `V_pin`, `V_live`, `V_work`, `V_2hop`, future-cursor refusal, `Unoverride` preserving `:suppress`) | §§5.1, 6.3 (`E17, E18`) |
| 20 | `Softland.TheoremsProtocol.Safe_KDeepComposition_CycleTermination_And_NoLaundering` | `O9` Safety (`H10`: `≤ \|views\|` cycle-cut termination, `step`-linked `StepForwardTrace`, multi-hop no-laundering) | §§5.1, 5.2, 5.4 |
| 21 | `Softland.TheoremsProtocol.Reach_KDeepProtocol_And_ConcurrentCycleRecovery` | `O9` Reachability (`H10`: constructive arbitrary-$K$ `Reachable` chain + $K=3$ concurrent cycle cut & promotion) | §§5.1, 5.2, 5.4, 6.3–6.4 |
| 22 | `Softland.TheoremsProtocol.Safe_AsyncPermissionSkew_NonExposure` | `O10` Safety (`H8`: live multi-scope per-stream `GrantCut`, non-ambient agent `:read-data`, cut-time async queue gates) | §§3.4, 4.4, 5.6, 6.3, 6.6–6.7 |
| 23 | `Softland.TheoremsProtocol.Reach_AsyncGrantWindow_And_RevokedInFlightDrop` | `O10` Reachability (`H8`: multi-stream grant window `[k_1..k_2)`, pre-grant hiding, revoked in-flight drop, re-grant) | §§3.4, 5.6, 6.3, 6.6–6.7 |
| 24 | `Softland.TheoremsProtocol.Safe_UnfakeableExternalEscalation` | `O11` Safety (`H9`: `:open-ask` gate, `resolveViewJoint` NI, `F.piAll` manifest + `(chan, askId, req)`-bound `FloorObstruction`) | §§5.3, 6.4–6.5 (`E32, E48, AA8`) |
| 25 | `Softland.TheoremsProtocol.Reach_AllThreeBoundaries_And_ValidEscalation` | `O11` Reachability (`H9`: fake escalation, probe, & cross-channel replay refused; valid 3 boundaries + `ClarifyAsk` succeed) | §§5.3, 6.4–6.5 (`E31, E32, E48`) |
| 26 | `Softland.TheoremsAgents.Safe_AccountableDelegation_Attenuation_And_Cutoff` | `O12` Safety (`H12`: `validChain` attenuation + `humanRights`, `RegisterWatch` ownership, post-state ancestor `delUses`, transitive revoke) | §§5.5, 5.6, 6.3, 6.6 (`E26–E28, A1`) |
| 27 | `Softland.TheoremsAgents.Reach_MultiHopDelegation_AncestorUsage_And_MidFlightRevoke` | `O12` Reachability (`H12`: constructive arbitrary-$D$ chain + 3-hop `bounded(5)` Sub-trace A & mid-flight revoke Sub-trace B) | §§5.5, 5.6, 6.3, 6.6 |
| 28 | `Softland.TheoremsAgents.Safe_ReactiveQuiescence_And_LinearFuelBound` | `O13` Safety (`H8`: all-`ExtAct` + `AutoAct` post-state `fold(F, l')` per-scope `scopeFuelBudget`, `<_lex` well-founded descent on `Ψ`) | §§4.4, 5.6, 6.2–6.7 |
| 29 | `Softland.TheoremsAgents.Reach_CyclicAgentQuiescence_And_FreshTriggerReuse` | `O13` Reachability (`H8`: cyclic multi-scope ping-pong quiescence, `0`-fuel `ClockTick`/`ExtObs`, `FuelBudget = 0` manual-only) | §§5.6, 6.2–6.6 |
| 30 | `Softland.TheoremsAgents.Safe_SpectrumUniformity` | `O14` Safety (`C2`: uniform safety across all 11 parameterized policy spectrums) | §3.8 |
| 31 | `Softland.TheoremsAgents.Reach_SpectrumDiversity_CoexistingLayers` | `O14` Reachability (`C2`: contrasting valid policy points across all 11 spectrums coexisting under one `F`) | §3.8 |
| 32 | `Softland.AllTheorems.Safe_O14_PolicyUpdatesPreserveFullSafety` | `O14` Master Suite Preservation (`UpdatePolicy` across all spectrums preserves `CoreInv` & `O1–O13`) | §§3.7, 3.8, 6.3 (`E21, AA12`) |
| 33 | `Softland.TheoremsAgents.Break_M15_1_ForgedExtObs` | `M15.1` Ablation (dropping `ForgeExtObs` refusal breaks `O1` replay/attestation integrity) | §2.4 `F-1`, §4.5 |
| 34 | `Softland.TheoremsAgents.Break_M15_2_UnpinnedAuth` | `M15.2` Ablation (dereferencing mutable `authCatalog` at login breaks `O3, O4` anti-impersonation) | §2.4 `F-2`, §2.3 Tier 2 |
| 35 | `Softland.TheoremsAgents.Break_M15_3_NoScopeTaint` | `M15.3` Ablation (dropping register scope taint / `Declassify` breaks `O4, O5` private isolation) | §2.4 `F-3`, §4.3 |
| 36 | `Softland.TheoremsAgents.Break_M15_4_NoAncestorUsage` | `M15.4` Ablation (charging only leaf delegation link breaks `O12` via `bounded -> standing` laundering) | §2.4 `F-4`, §5.5 |
| 37 | `Softland.TheoremsAgents.Break_M15_5_NoGrantCut` | `M15.5` Ablation (dropping per-stream `GrantCut` filtering breaks `O4, O6, O10` pre-grant secrecy) | §2.4 `F-5`, §3.4 |
| 38 | `Softland.TheoremsAgents.Break_M15_6_NoCursorClamp` | `M15.6` Ablation (dropping `cursor ≤ \|stream\|` clamp on `PublishChannel` breaks `O8, O9` prefix stability) | §2.4 `F-6`, §6.3 `E17` |
| 39 | `Softland.TheoremsAgents.Break_M15_7_NoManifestCheck` | `M15.7` Ablation (dropping `F.piAll` check on `:floor-escalation` breaks `O4, O11` unfakeable escalation) | §2.4 `F-7`, §5.3 |
| 40 | `Softland.TheoremsAgents.Break_M15_8_NoReadBundleGate` | `M15.8` Ablation (dropping `canReadBundle` on `directCommit` promotion breaks `O7, O9` via private rev theft) | §2.4 `F-8`, §5.4 |
| 41 | `Softland.TheoremsAgents.Break_M15_9_SelfMintingFuel` | `M15.9` Ablation (allowing `AutoStep` fuel self-minting breaks `O13` linear fuel descent) | §2.4 `F-9`, §5.6 |

#### B. All 19/19 Closed Gate G1 Red-Team Kernel Exploits (`04-lean/MANIFEST.md` `rev: 3` §§3.1 & 3.3)

| Gate G1 Exploit ID | Kernel Modules & Audited Theorems (`04-lean/MANIFEST.md` `rev: 3`) | Exact Specification Rule Closing the Exploit |
|---|---|---|
| **Exploit 1** | `Softland.{Fold,Exec}`; `O4` (`Safe_AntiImpersonation_And_PrivateNonInterference`) & `O11` (`Safe_UnfakeableExternalEscalation`) | §5.3 `lookupPubChanJoint` / `resolveViewJoint` / `canReadPtrJoint` single jointly-readable traversal on `[:view-sym-ptr v sym]`. |
| **Exploit 2** | `Softland.{Fold,Step}`; `O6` (`Safe_InboundChannelIsolation_AntiSpoof_And_Quota`) | §5.2 `openAskCount` charges `ask.prov.root`; `E30`/`AA6` require `cSrc ≠ cDst`, `:open-ask`, authorized forwarder, and forwarder's own `cDst` quota. |
| **Exploit 3** | `Softland.{Exec,Step}`; `O6` & `O9` (`Safe_KDeepComposition_CycleTermination_And_NoLaundering`) | §4.3 & §5.2 `visLeq(vis, orig.vis)` enforced on both `E30` and `AA6` `ForwardAsk`. |
| **Exploit 4** | `Softland.Step`; `O6` (`Safe_InboundChannelIsolation_AntiSpoof_And_Quota`) | §5.2 & §6.4 `E31`/`AA7` enforce cumulative `payloadBytes([:pair ask.payload extraPayload]) ≤ F.m-pay`. |
| **Exploit 5** | `Softland.{Fold,Step}`; `O6` (`Safe_InboundChannelIsolation_AntiSpoof_And_Quota`) | §5.2 `isAdmittedPrincipal` (`:steward-approved` ignores peer vouches) + unified `canVouchBySession` (`p ≠ target`). |
| **Exploit 6** | `Softland.Step`; `O3` (`Safe_RecoveryAnchorImmutability_And_Isolation` & `Reach_LockoutThenRecover`) | §2.3 Tier 1 `isAdminCap`, `sessionCanExerciseCaps`, `capHandlePassesAdminLogin`, `canRevokeDelegationHumanSession`, `canVouchBySession`. |
| **Exploit 7** | `Softland.{Types,Fold,Exec,Step}`; `O7` (`Safe_TOCTOUFree_And_DepClosedPromotion`) | §3.6 `ApprovalKey` binding exact `[[Sym RevId] ...]`, `prop.bundle == bundle`, and one-shot `m.committed-proposals` (`E34–E36, AA10–AA11`). |
| **Exploit 8** | `Softland.Step`; `O7` (`Safe_TOCTOUFree_And_DepClosedPromotion`) | §5.4 `isDirectCommitGov(sc.promo-gov)` + `canReadBundle` enforced on direct `E15 PublishRev` and `E18 SetLocalBind`. |
| **Exploit 9** | `Softland.Step`; `O13` (`Safe_ReactiveQuiescence_And_LinearFuelBound`) | §5.6 `buildReactEnvs` unconditionally enforces `scpUsed + f ≤ scopeFuelBudget(m_post, scp)` on `AutoAct` (including `FuelBudget = 0`). |
| **Exploit 10** | `Softland.Step`; `O12` (`Safe_AccountableDelegation_Attenuation_And_Cutoff`) | §5.6 `watchTargetAllowed` + `watchModeAllowed` (`isAncestorDelAux` ownership of `DelId` on `:auto-react` in `E28 RegisterWatch`). |
| **Exploit 11** | `Softland.{Types,Fold,Step}`; `O10` (`Safe_AsyncPermissionSkew_NonExposure`) | §3.4 per-stream `GrantCut` / `ResolvedGrantCut` snapshotting every stream in `scp` (`cutForStream`). |
| **Exploit 12** | `Softland.Step`; `O5` (`Safe_CodeAsData_Confinement_Taint_And_NonInterference`) | §4.4 `usedIds` tracking inside `applyStagedEffectsGo` rejecting duplicate intra-invocation `freshIds`. |
| **Exploit 13** | `Softland.{Types,Exec,Step}`; `O11` (`Safe_UnfakeableExternalEscalation`) | §3.6 & §5.3 `:bound-chan` on `FloorObstruction` verified via `o.bound-chan == ask.chan` in `validEscalation`. |
| **Exploit 14** | `Softland.{Fold,Step}`; `O13` (`Safe_ReactiveQuiescence_And_LinearFuelBound`) & `O10` | §5.6 per-scope `usedByScp` cumulative cap in `buildReactEnvs` preventing multi-target `InvokeTool` `maxTargetBudget` spillover + §5.2/§5.4 non-ambient agent `:read-data` on `:pub` asks/`committedPub` revs. |
| **Exploit R2-1** | `Softland.Step`; `O10` (`Safe_AsyncPermissionSkew_NonExposure`) | §3.4 `resolveGrantCut` `:forward-only` snapshots both `sm.scope-id == scp` AND `scopeVis(m, sm.scope-id) == [:some [:group scp]]` streams. |
| **Exploit R2-2** | `Softland.Step`; `O10` (`Safe_AsyncPermissionSkew_NonExposure`) | §3.4 & §4.4 `applyStagedEffectsGo` passes live `l.write-logs` into `resolveGrantCut`, hiding intra-tool writes prior to `Op.grantAccess`. |
| **Exploit R2-3** | `Softland.Fold`; `O7` (`Safe_TOCTOUFree_And_DepClosedPromotion` part 5) & `O4` | §5.4 `canReadRev` on `a.committed-pub == true` accepts valid agents satisfying `effR.any(:read-data) || chainRawHasCap(m, chain, a.scope, :read-data)`. |
| **Exploit R2-4** | `Softland.Step`; `O13` (`Safe_ReactiveQuiescence_And_LinearFuelBound`) | §4.4, §6.5 `E43`, & §6.6 `A1` fold post-effect `m' = fold(W.F, l')` / `fold(W.F, l2)` before `maxTargetBudget`, `buildReactEnvs`, and `buildNotifyEnvs`. |
| **Exploit R2-5** | `Softland.{Exec,Step}`; `O7` (`Safe_TOCTOUFree_And_DepClosedPromotion` part 4) | §5.4 `revsClosedWithoutReanchor` checks BOTH each `r ∈ revs` itself AND every `d ∈ transDeps(m, r)` on non-re-anchoring `E15 PublishRev` and `E18 SetLocalBind`. |
