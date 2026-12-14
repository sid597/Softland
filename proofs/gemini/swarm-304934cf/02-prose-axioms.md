rev: 3
depends_on_rev: 1

# 02 — Clean-Room Product Axioms, Tensions, & Hostile Traces

This manifest extracts Softland's closed shared-ground (`:base`), code-as-data
execution, access-control, dependency evolution, and bidirectional cross-layer
communication machinery strictly from `00-CONSTITUTION-AND-PIPELINE.md`,
`01-SEED-PROSE.md`, and `DESIGN-PITFALLS-CLEANROOM.md`, with zero legacy
codebase weight (`0.0`).

`rev: 3` incorporates all Wave 1B and Wave 1C clean-room adversarial
refinements: per-scope artifact digest visibility & target-re-anchored promotion
closure; private vs. exported scope overlays, export-epoch-advancing dependency
snapshots, stream-local visibility watermarks, non-conflated `DepEdgeMode` vs.
`VerifierRef`, and qualified non-clamped pin invariance; 2-phase ephemeral-key +
verified-`extProof` external login, replay-safe nonces/epochs (`prinNonce`,
`agentNonce`, `recoveryEpoch`), and full post-recovery layer-scoped repair;
cryptographic `AgentKeySig` auth, defensive `RevokeDelegation` exempt from
`MaxTriggers` lockout, total taint-first non-interference micro-ops, explicit
`WriteData` + quota-bounded `SubscribeWatch`/`UnsubscribeWatch`,
`min(cascadeSteps, h_parent)` manual-only hop clamping, and unified automated
`Nat` fuel; distributive product-lattice `Visibility`, admission-time
Floor-sized ask quotas, dependency-gated & forwarder-readable $K$-deep ask
forwarding, step-ready Bucket-3 obstruction characterization, `quorum : Nat`
including `0`, explicit home log streams, and Empirical Semantic Cuts `E1..E3`.

---

## 1. Constitutional Invariants (`C1..C3`)

These three invariants carry weight `1.0` across every downstream mathematical,
Lean 4, and specification stage:

- **`C1` · Append-Only Log Is Truth (Stream-Local Fold & External I/O Replay Determinism)**
  - *Tag:* `[LOCKED-SID]` · *Source:* `00-CONSTITUTION-AND-PIPELINE.md §2 (C1)`
  - *Operational Statement:* Every state transition in Softland appends one or
    more immutable events to explicit home append-only log streams (`LogId`).
    Each stream's local materialized state at any prefix is a 100% pure,
    deterministic fold of that stream's log prefix alone (joined purely at read
    time where cross-stream watermarks such as attested boundary clock time are
    consulted), with zero hidden mutable truth outside the logs. Any observation
    of the external physical world (ingested bytes, external identity
    verification outcomes, external compute results, physical clock/expiry
    ticks) enters state materialization **exclusively** as an immutable,
    Floor-attested observation fact appended to its home boundary/target log, so
    replaying any log state reproduces bit-identical materialized state without
    re-executing physical I/O or consulting external clocks.

- **`C2` · Spectrum + One Mutable Default (Minimal Irreducible Floor)**
  - *Tag:* `[LOCKED-SID]` · *Source:* `00-CONSTITUTION-AND-PIPELINE.md §2 (C2)`
  - *Operational Statement:* Wherever two users, groups, layers, or tools could
    legitimately want different policies or behaviors, Softland must expose the
    parameterized spectrum as mutable in-land data with **one** explicit day-1
    default value rather than hardcoding a single choice in code outside
    Softland. The **Floor** (deployed Clojure code outside Softland's mutable
    data) enforces **only**:
    1. What must hold when every user, delegated agent, submitted fact, and
       stored code-as-data artifact is buggy, greedy, or actively hostile; and
    2. What is irreducibly required to bootstrap and verify authenticity before
       a first in-land fact can be read or trusted.

- **`C3` · Independent Layers Have No Global Synchronous Lock**
  - *Tag:* `[LOCKED-SID]` · *Source:* `00-CONSTITUTION-AND-PIPELINE.md §2 (C3)`
  - *Operational Statement:* Distinct layers append events to their own logs and
    propagate cross-layer asks, forwards, replies, promotions, revocations, and
    reactive watch notifications asynchronously and concurrently, without any
    global multi-layer synchronous lock or atomic cross-layer transaction.
    Correctness (cycle-safe dependency reads, permission & digest isolation,
    revocation enforcement, and finite automated quiescence) must hold under
    arbitrary concurrent interleavings across independent layers.

---

## 2. Atomic Product Statements (`P1..P30`)

Every statement carries exactly one provenance tag:
- `[LOCKED-SID]` — strictly for verbatim commitments in `01-SEED-PROSE.md`
  Section A (`A1..A3`) and Constitutional Invariants (`C1..C3`), containing
  zero session-invented mechanism shapes.
- `[SEED-PROPOSED]` — strictly for planning scope seeds in `01-SEED-PROSE.md`
  Section B (`S1..S4`) and their direct adversarial/multi-hop operational
  mechanisms.
- `[DERIVED-DEFAULT]` — strictly for parameterized spectrum definitions and
  mutable day-1 default values derived via `C2` (`C2 + P_k`), never conflated
  with Sid's locked words.

### 2.1 Shared Ground (`:base`), Code-as-Data, & Post-Genesis Extensibility

- **`P1` · Shared Ground (`:base`) Kept as Mutable Data**
  - *Tag:* `[LOCKED-SID]` · *Source:* `A1`, `C1`
  - *Requirement:* Softland provides a shared ground (`:base`) that everyone
    stands on, keeping common ingestors, converters, tools, sign-in ways,
    guides, and defaults as mutable data inside Softland, maintained by a subset
    of people and agents while everyone else builds on top of it.

- **`P2` · Open-Domain Creation & Code-as-Data Storage**
  - *Tag:* `[LOCKED-SID]` · *Source:* `A1`, `C1`
  - *Requirement:* Users can build anything inside Softland; both the executable
    tools' code and the data needed or produced by those tools are stored as
    code-as-data and data inside Softland's log-backed store.

- **`P3` · Post-Genesis Extensibility Without Clojure Redeployment**
  - *Tag:* `[LOCKED-SID]` · *Source:* `A1`, `C2`
  - *Requirement:* Softland is not frozen at what shipped on first deployment:
    stewards of `:base` (and users in their layers) can extend the system after
    first deployment by adding maintainers, sign-in ways, tools, converters,
    ingestors, schemas/views, guides, and policy defaults as in-land data
    without requiring a new Clojure deployment whenever existing Softland
    capabilities suffice.

- **`P4` · Access Control Governing `:base` Stability & Layer Autonomy**
  - *Tag:* `[LOCKED-SID]` · *Source:* `A1`
  - *Requirement:* Explicit permissions and access-control rules define what
    users and stewards can do in the system and where those permissions live,
    keeping `:base` stable as it evolves under `:base` stewardship while users
    freely build and evolve work in their own layers.

- **`P5` · Closed Composable $N$-User Machinery Without Stale Baggage**
  - *Tag:* `[LOCKED-SID]` · *Source:* `A3`, `C2`
  - *Requirement:* The closed machinery governing `:base` and $N$ similar user
    or group layers (division of work, permissions, knowing one's own layer, and
    building on top) composes cleanly without carrying over stale historical
    design constraints that do not serve the product vision.

### 2.2 Non-Conflated Identity, Two-Phase Auth, Accountable Delegation, & Scopes

- **`P6` · Accountable Principal Identity, Post-Genesis Enrollment, & Zero Ghost Oracles**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S4`, `A1`, `C1`
  - *Requirement:* Every post-genesis transition is triggered exclusively by a
    physical external event (an authenticated human principal act, a two-phase
    external auth handshake act, an authenticated delegated agent/program or
    micro-op act, a Floor-attested external I/O outcome, or a Floor-attested
    clock/expiry tick), and every committed event is appended to an explicit
    home `LogId` (principal/stewardship stream, target scope stream, or
    Floor boundary stream). There is **no** magic post-genesis unaccountable
    `:system` oracle: Sid's `A1` reference to the owner/steward of `:base`
    resolves strictly to accountable human/group stewardship (and agents
    explicitly delegated by those stewards), so every act traces via an unbroken
    accountability chain to a concrete root principal (`PrincipalId`). New
    principals can enroll post-genesis according to the parameterized
    `EnrollmentPolicy` (`P10`) without Clojure redeployment.

- **`P7` · Strict Separation of `PrincipalId`, `SignInWaySpec`, & `PrincipalAuthBinding` With Verified Two-Phase Ephemeral-Key External Login**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S1`, `A1`, `S3`, `C2`
  - *Requirement:* Three distinct constructs govern authentication:
    1. `PrincipalId`: immutable identity root of an accountable human, group, or
       recovery custodian;
    2. `SignInWaySpec`: versioned in-land code-as-data / verifier configuration
       (e.g. in `:base`) over Floor cryptographic and attested-I/O primitives
       that verifies an external proof and extracts `(VerifierDigest,
       IssuerAnchor, SubjectClaim)` without unilaterally claiming a
       `PrincipalId`;
    3. `PrincipalAuthBinding`: Floor-enforced binding record on `prinLog(p)`,
       mutable **only** by `PrincipalId` (via an active session, a bound Floor
       bootstrap key `BootSig`, or `PrincipalId`'s self-sovereign
       `PrincipalRecoveryKey` `PrinRecSig` — where `prinLog(p)` folds a
       monotonic `prinNonce(p) : Nat` signed inside and incremented by every
       accepted `BootSig` or `PrinRecSig` act so historical signatures cannot be
       replayed), enumerating which Floor public keys or `(VerifierRef,
       IssuerAnchor, SubjectClaim)` tuples may establish an authenticated
       session for `PrincipalId`. Here `VerifierRef :=
       PinVerifierDigest(ArtifactDigest) | TrackVerifierSym(LayerId, ChannelRef,
       Symbol)` is a dedicated single-verifier reference type (distinct from
       layer-to-layer `DepEdgeMode`, `P16`; `TrackVerifierSym` resolves `Symbol`
       at the target layer's `chanCursor(ch)`).
    To enable cold sign-in by principals holding **only** an external claim
    binding and zero active session — without login hijacking, forged external
    requests, or pending-queue denial-of-service:
    - *Phase 1 (`AuthInit`):* Caller generates a fresh ephemeral keypair
      `(pk_eph, sk_eph)`, signs `(targetPrincipal, verifierDigest, iss, sub,
      extProof, pk_eph)` with `sk_eph`, and submits an external verification
      request carrying `extProof` and finite `expiresAt` TTL. The Floor External
      I/O Seam can emit `AttestedExternalObservation(..., AuthVerified)` **only**
      when `extProof` cryptographically verifies under the external identity
      provider authority for `(iss, sub)` (any invalid/forged `extProof` yields
      only `AuthFailed` or TTL expiry), and `AuthFailed` / `clock >= expiresAt`
      immediately reclaim pending challenge slots so unauthenticated attackers
      cannot wedge `targetPrincipal`'s login;
    - *Phase 2 (`AuthComplete`):* After the Floor appends the matching
      `AuthVerified(reqId, VerifierDigest, IssuerAnchor, SubjectClaim, pk_eph)`,
      session issuance requires a valid `sk_eph` signature AND Floor
      verification that `(VerifierDigest, IssuerAnchor, SubjectClaim)` matches a
      live resolved entry of `PrincipalAuthBinding(targetPrincipal)`.
    Consequently, `:base` stewards can publish new `SignInWaySpec`s post-genesis
    (`P3`), yet editing `:base` sign-in data can **never** hijack an existing
    `PrincipalId` or impersonate User $i$ (`H-Impersonation`).

- **`P8` · Authenticated Multi-Scope Delegation Chains, `MaxTriggers` Accounting, Defensive Revocation Exemption, & Atomic Transitive Revocation**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S1`, `S4`, `C3`
  - *Requirement:* Every delegated agent $a$ has an explicit public key
    `agentPubKey(a)` and monotonic counter `agentNonce(a) : Nat` folded on its
    home stream `agentLog(a)`; every act submitted by agent $a$ requires a valid
    `AgentKeySig(pk_a, sig)` over `(a, agentNonce(a), op)` (incrementing
    `agentNonce(a)` on commit so observers cannot forge agent acts). Any
    principal or authorized agent may delegate attenuated capabilities via
    `DelegationLink(id, delegator, delegatee, scopeCapMap : ScopeId -> CapMask,
    canSubdelegate, persistence, triggersUsed, leaseExpiry)`, authorizing
    multi-scope agent operations without ambient rights. Along any chain
    $d_1 \to d_2 \to \dots \to d_m$:
    1. Effective authority on target scope $\sigma$ is monotonically attenuated:
       $\text{RootAuth}(P_0, \sigma) \cap \bigcap_{r=1}^m
       \text{scopeCapMap}(d_r)(\sigma)$;
    2. Every link $d_r$ ($1 \le r \le m$) must be unrevoked on $\sigma$ (and on
       the delegator's stream), unexpired (`clock < d_r.leaseExpiry`), and
       within its trigger bound (`d_r.triggersUsed < B_r` whenever
       `d_r.persistence = MaxTriggers(B_r)`), and every operational or
       sub-delegation act exercising the chain increments `triggersUsed` by `1`
       across **all** links $d_1 \dots d_m$;
    3. *Unconditional Defensive Revocation & Atomic Transitive Invalidation:*
       Any ancestor principal along the chain, $\sigma$'s policy administrator,
       **or link $d_k$'s direct delegator (`d_k.delegator`, including an agent
       authenticated directly by `AgentKeySig`)** can commit defensive
       `RevokeDelegation(σ, d_k)` **without** gating on or consuming ancestor
       `MaxTriggers` (so an agent whose `MaxTriggers` is exhausted is never
       locked out from revoking a sub-delegation!); doing so atomically
       invalidates $d_k$ and **all** transitive sub-delegations $d_{k+1} \dots
       d_m$ for all subsequent operations on $\sigma$.

- **`P9` · Separation of Log Stream (`LogId`), Authority/Visibility Scope (`ScopeId`), & Layer Resolution Context (`LayerId`)**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S1`, `S2`, `C1`, `C2`, `C3`
  - *Requirement:* Write ordering (`LogId`), per-scope access-control, policy
    administration, artifact digest presence, & read-visibility boundaries
    (`ScopeId`), and read-time dependency composition (`LayerId`) are distinct
    mechanisms rather than one fused identifier:
    1. *Scope-Separated Overlays, Data Slots, & Export-Epoch Snapshots:* A layer
       $L$ separates its private working data & overlay scope
       ($\sigma_L^{\text{priv}}$), its exported catalog data & overlay scope
       ($\sigma_L^{\text{exp}}$), and its inbound ask mailbox scope
       ($\sigma_L^{\text{ask}}$). Direct key-value writes (`WriteData(σ, k, v)`)
       and overlay bindings (`SetOverlay`) on $\sigma_L^{\text{priv}}$ never
       mutate or leak into $\sigma_L^{\text{exp}}$. Policy administration
       (`ManagePolicy(σ)`) is tracked per `ScopeId` alongside a monotonic
       per-scope epoch `scopeEpoch(σ)`, and $L$'s dependency list snapshots and
       published channel cursors are folded on `homeLog_Σ(σ_L^exp)` (advancing
       `scopeEpoch(σ_L^exp)` on every dependency or export edit so
       stream-local `foldLocal` indexes export snapshots self-containedly!).
    2. *Cross-Layer Isolation:* Stewardship or recovery authority over `:base`'s
       scopes $\Sigma(:base)$ confers **zero** read, write, policy, or
       impersonation authority over any scope $\sigma \in \Sigma(L_i)$ of any
       independent layer $L_i \neq :base$.

- **`P10` · Distributive Product-Lattice `Visibility`, Enrollment Spectrum, & Day-1 Layer Packaging Defaults**
  - *Tag:* `[DERIVED-DEFAULT]` · *Source:* `C2 + P6`, `C2 + P9`
  - *Requirement:* Scope and ask read visibility is parameterized over the
    distributive bounded product lattice
    `Visibility := (includeSubmitter : Bool) × (extraReaders : ToppedFinset PrincipalId)`
    ordered componentwise (`(b_1 <= b_2) ∧ (R_1 ⊆ R_2)`), unifying:
    - `(false, ∅)` (`OwnerOnly`: scope administrators only),
    - `(true, ∅)` (`SubmitterAndTargetStewards`: scope administrators $\cup$
      ask root submitter & recorded upstream forwarders),
    - `(false, Finite P)` (`ScopedPrincipals(P)`),
    - `(true, Finite P)` (`SubmitterAndScopedPrincipals(P)`), and
    - `(_, ⊤)` (`PublicAllAuthenticated`: all enrolled principals),
    so capability attenuation (`⊓`) and `VisSubsumes` share one exact lattice
    order. Principal creation is parameterized over `EnrollmentPolicy :=
    OpenSelfEnrollment | StewardSponsored(ScopeId)` (day-1 default:
    `OpenSelfEnrollment` for independent user principals). Day-1 creation of a
    user layer $L_u$ provisions `1` home log per scope/layer fiber, `1 LayerId`,
    `OwnerOnly` on $\sigma_{L_u}^{\text{priv}}$ and $\sigma_{L_u}^{\text{exp}}$
    (`PublicAllAuthenticated` with genesis `visWatermark = 0` on
    $\sigma_{:base}^{\text{exp}}$), and `SubmitterAndTargetStewards` on
    $\sigma_{L_u}^{\text{ask}}$, with initial scope administrators $\{u\}$ and
    `RootRecoveryAnchor(L_u)` bound solely to $u$'s recovery key.

### 2.3 Scoped Content Digests, Confined Code-as-Data Execution, & External I/O Seam

- **`P11` · Per-Scope Digest Visibility, Explicit Invocation Capability Handles, & Total Non-Interference Confinement**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S1`, `A1`, `C1`
  - *Requirement:* Code-as-data, schema, and guide artifacts are immutable
    content-addressed values (`ArtifactDigest`) carrying an explicit capability
    and dependency manifest:
    1. *Scoped Digest Presence (`CanReadDigest`):* Storing an artifact commits
       it to a specific authorized `ScopeId` (`d ∈ StoredDigests(σ)`). No actor
       can bind `LocalValue(d)` into an overlay, execute `d`, or propose/commit
       promotion of `d` without live `CanReadDigest` authority on at least one
       scope $\sigma$ currently holding `d` (preventing digest-guessing theft of
       private artifacts!).
    2. *Zero Ambient Authority & Disjoint Capabilities:* Executing artifact `d`
       opens a bounded invocation context operating strictly within the explicit
       `InvocationCapHandle` passed at the call site intersected with the
       caller's live authority at each step. Capability coordinates are strictly
       disjoint: `ReadData(scopes)`, `WriteData(scopes)`,
       `EmitAsk(targets, maxVis)`, `InvokeExternalIO(primitives)`,
       `Declassify(srcScope -> dstScope)`, `DelegateAuthority(scopes)`, and
       `ManagePolicy(scopes)`. `WriteData(σ)` **never** enables mutating
       permissions/policies on $\sigma$ or delegating authority.
    3. *Taint-First Total Micro-Ops & 2-Run Relational Non-Interference:* Every
       authorized `ReadData(σ)` micro-operation on a non-public scope $\sigma$
       **unconditionally** adds $\sigma$ to the invocation's `taintedBy` set
       *before* inspecting key presence or watermarks, and binds a total
       `Option Value` (`None` if unbound or pre-watermark, `Some v` otherwise)
       without aborting; pure expression evaluation over read buffers is a
       **total** function (`-> Value`). Any invocation (or reactive turn) whose
       `taintedBy` contains $\sigma$ is blocked by the Floor from executing
       `WriteData(σ_dst)`, `EmitAsk(L_dst, vis)`, or `InvokeExternalIO` unless
       either $\sigma_{\text{dst}} = \sigma$ (or `VisSubsumes(vis_dst, vis_σ)`
       with zero information widening) **or** the handle carries an explicit
       `Declassify(σ -> dst)` authorized by $\sigma$'s policy administrator
       (`H-ConfusedDeputy`) — guaranteeing strict 2-run relational
       non-interference for all observers unauthorized to read $\sigma$.

- **`P12` · Default Pure Confined Tool Invocation**
  - *Tag:* `[DERIVED-DEFAULT]` · *Source:* `C2 + P11`
  - *Requirement:* Within the parameterized `CapMask` product lattice (`P11`),
    day-1 tool, query, and converter execution defaults to pure confined
    evaluation (`{ ReadData(explicitInputScopes) } -> ReturnValue`, or
    `{ ReadData(σ), WriteData(σ) }` within a single caller-owned scope
    $\sigma$), carrying zero `EmitAsk`, `InvokeExternalIO`, `Declassify`,
    `DelegateAuthority`, or `ManagePolicy` rights unless explicitly passed.

- **`P13` · Pure In-Land Transforms vs. Floor-Gated External-World I/O Seam**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S3`, `C1`
  - *Requirement:* All in-land state materialization, overlay resolution, query
    execution, schema indexing, and data conversion are pure, total,
    deterministic computations with zero ambient access to external bytes,
    network sockets, secrets, randomness, or wall-clock time. Physical
    external-world interactions (file/PDF/URL ingestion, external identity
    verification, external heavy compute, physical clock ticks) cross the
    **Floor External I/O Seam**:
    1. An actor or invocation holding `InvokeExternalIO(primitiveKind)` (or
       `AuthInit` for registered auth verifiers) appends an audited
       `ExternalEffectRequest(reqId, originKind, primitiveKind, paramsDigest)`
       to the home log;
    2. Only the Floor I/O boundary executes the physical effect and appends an
       unforgeable `AttestedExternalObservation(reqId, primitiveKind,
       outcomeDigest, payload)` (or `ClockTick(t)` on the dedicated Floor
       boundary stream $\ell_{\text{bnd}}$), rejecting any unattested or
       duplicate observation injection;
    3. Replay (`C1`) folds recorded `AttestedExternalObservation` and
       `ClockTick` facts purely from the logs with zero physical I/O calls.

- **`P14` · Read-Only Deployed Floor Primitive Manifest**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S3`, `A2`
  - *Requirement:* At every Floor deployment epoch, the Floor exposes an
    unforgeable, universally readable `FloorPrimitiveManifest`
    ($\mathcal{F}_{\text{deployed}}$) enumerating every Floor computational,
    cryptographic, and external-I/O primitive kind currently implemented in
    deployed Clojure code, grounding layer self-knowledge (`P19`) and
    machine-verified triage obstruction witnesses (`P25`).

### 2.4 Arbitrary $K$-Deep Dependency Graph, Validated Pin/Track Spectrum, & Scope Overlays

- **`P15` · Arbitrary $K$-Deep Dependency Graph & Lock-Free, Scope-Gated, Cycle-Safe Read Resolution**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S2`, `C3`, `S1`
  - *Requirement:* Any layer may declare an ordered list of upstream dependency
    layers ($K$ hops deep across user, group, library, and `:base` layers).
    Under `C3`, dependency list edits commit locally to the layer's home log
    without cross-layer locks. Read-time symbol resolution from starting layer
    $L_0$ for `(actor, optionalDelegationChain)` is a total, terminating,
    deterministic pure function:
    1. *Unconditional Scope & Watermark Gate (Including Starting Layer):* At
       **every** consulted scope $\sigma$ — **including** $L_0$'s private scope
       $\sigma_{L_0}^{\text{priv}}$ (consulted only if the caller holds live
       read access to $\sigma_{L_0}^{\text{priv}}$) and $L_0$'s / each upstream
       layer $L_u$'s exported scope $\sigma_{L_u}^{\text{exp}}$ — resolution
       verifies live `Visibility`, active `ReadData(σ)` delegation mask (when
       called by an agent), and `entryWriteEpoch >= effectiveGrantWatermark(σ)`
       (`P29`), treating unauthorized scopes or pre-watermark bindings as
       inaccessible/absent;
    2. *Cycle-Cutting Visited-Set Traversal:* Traversal tracks both the active
       ancestor path (emitting deterministic `CycleDiagnostic(L_u -> L_v)`
       whenever an edge targets an active ancestor $L_v$) and visited
       `(LayerId, EvalEpoch)` states, cutting repeated visits without
       re-entering them and terminating in bounded finite steps across arbitrary
       concurrently formed dependency cycles.

- **`P16` · Non-Conflated `DepEdgeMode` Spectrum (`PinSnap`, `PinKeyDigest`, `Track`), Explicit Channel Cursors, & Qualified Pin Invariance**
  - *Tag:* `[DERIVED-DEFAULT]` · *Source:* `C2 + P15`, `S2`, `C1`
  - *Requirement:* Layer-to-layer dependency edges are parameterized over their
    own dedicated edge mode `DepEdgeMode := PinSnap(t_0 : Epoch) |
    PinKeyDigest(k_0 : Symbol, d_0 : ArtifactDigest) | Track(ch : ChannelRef)`
    (kept strictly distinct from `VerifierRef` in `P7` so a single-verifier
    pin never acts as a wildcard symbol pin on a layer edge, where
    `PinKeyDigest(k_0, d_0)` matches **only** queried symbol `k == k_0`):
    1. *Explicit Channel Publication (`Track`):* Every layer automatically
       exposes `:head` at `scopeEpoch(σ_L^exp)`, and administrators of
       $\sigma_L^{\text{exp}}$ may publish named channels (e.g., `:stable`) via
       `PublishChannel(ch, cursor)` on `homeLog_Σ(σ_L^exp)` gated on `cursor <=
       scopeEpoch(σ_L^exp)`;
    2. *Validated Non-Clamped `PinSnap(t_0)`:* Committing `SetDeps` on $L$
       appends to `homeLog_Σ(σ_L^exp)` (advancing `scopeEpoch(σ_L^exp)`) and
       validates `t_0 <= scopeEpoch(σ_{L_up}^exp)` for every `PinSnap(t_0)`
       edge (failing closed rather than clamping `t_0 > scopeEpoch` to live
       `:head`!);
    3. *Exact Pin Invariance (`C1`):* Because both overlays and dependency lists
       of $\sigma_{L_{\text{up}}}^{\text{exp}}$ are immutably indexed by export
       epoch $t_1$ on `homeLog_Σ(σ_{L_up}^exp)`, an edge `(L_up, PinSnap(t_1))`
       is **strictly invariant under all post-$t_1$ overlay and dependency edits
       to $L_{\text{up}}$ itself** (preserving caller live `CheckScopeRead` on
       consulted export scopes), and is **globally invariant** across all
       mutations to all layers $L' \neq L_{\text{pin}}$ **that preserve the
       caller's live `CheckScopeRead` access on the consulted upstream export
       scopes** whenever key $k$ is locally decided (`LocalValue` or `Suppress`)
       at $(\sigma_{L_{\text{up}}}^{\text{exp}}, t_1)$, bound via
       `PinKeyDigest(k, d)`, or resolved solely along transitively `PinSnap`-bound
       edges (`H-EvolutionRugPull`).
    Day-1 default for general layer inheritance from `:base` is `Track(:head)`,
    whereas `PrincipalAuthBinding` verifier references default to
    `PinVerifierDigest(d_ver)` (`P7`).

- **`P17` · Three-State Scope Overlay (`LocalValue`, `Suppress`, `Inherit`) & Clean Un-Override**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S2`, `S1`, `C1`, `C2`
  - *Requirement:* Within each overlay scope ($\sigma_L^{\text{priv}}$ and
    $\sigma_L^{\text{exp}}$ independently), each symbol key maps to `(cell,
    writeEpoch)` with three explicit states:
    1. `LocalValue(ArtifactDigest)`: local definition or local override
       (admitted only if the writer holds `WriteData(σ)` **and**
       `CanReadDigest` on `ArtifactDigest`, `P11`);
    2. `Suppress`: explicit local hiding so the symbol resolves to unbound in
       that scope/view despite existing upstream;
    3. `Inherit`: absence of local override, causing read-time resolution to
       fall through dynamically to $\sigma_L^{\text{exp}}$ (from
       $\sigma_L^{\text{priv}}$) and then to $L$'s ordered upstream
       dependencies' exported scopes.
    Appending `Unoverride(key)` sets the cell back to `Inherit` (distinct from
    `Suppress`), immediately restoring live (`Track`) or snapshot (`Pin`)
    fall-through (`H-EvolutionRugPull`).

- **`P18` · Default `Inherit` Fall-Through on Scope Overlays**
  - *Tag:* `[DERIVED-DEFAULT]` · *Source:* `C2 + P17`
  - *Requirement:* Every key not explicitly set to `LocalValue` or `Suppress`
    in an overlay scope defaults to `Inherit` at read time.

### 2.5 Bidirectional Cross-Layer RFC / Ask / Triage / Watch / Promote Protocol

- **`P19` · Layer Self-Knowledge & Clarity of Answerability**
  - *Tag:* `[LOCKED-SID]` · *Source:* `A2`, `C1`
  - *Requirement:* When inhabiting Softland, a user or agent can query a
    dependency layer (such as `:base`) to learn whether reusable code, tools,
    converters, queries, materialized states, or guides already exist for a task
    or whether they must build it themselves, what foundation exists to build on
    top of, and which parts of those questions are answerable by the system now
    versus not yet answerable.

- **`P20` · Bidirectional Cross-Layer RFC, Ask, Upward Reply, & `"Watch This State"` Flow**
  - *Tag:* `[LOCKED-SID]` · *Source:* `A2`, `C1`, `C3`
  - *Requirement:* Communication flows bidirectionally across the dependency
    structure: downward from dependent layers (users and layer-holding agents
    submitting questions, use cases, bug reports, feature requests, and
    discussions to a dependency layer) and upward back to dependents (receiving
    stewards and layer-holding agents replying auditably and to the point with
    specific pointers to queries, materialized states, or guides, plus `"watch
    this state"` references through which changes propagate back up).

- **`P21` · Uniform Multi-Hop Protocol Composition & Dependency-Gated, Forwarder-Readable Ask Forwarding**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S2`, `S1`, `A2`, `P14`, `P15`
  - *Requirement:* Self-knowledge queries (`P19`, grounded over `resolve`,
    `CycleDiagnostic`, `FloorPrimitiveManifest`, and full start/upstream scope
    visibility + `grantEpoch` gates), downward asks (`P20`, `P22`), witnessed
    3-bucket triage (`P24`, `P25`), upward replies and post-genesis
    quota-bounded watch subscriptions (`SubscribeWatch` / `UnsubscribeWatch`,
    `P20`, `P27`), local overrides (`P17`), and digest-pinned promotion (`P26`)
    compose identically across **every** edge `(L_child -> L_parent)` of an
    arbitrary $K$-deep dependency graph. When an intermediate layer
    $L_{\text{mid}}$ receives an inbound ask whose resolution depends on an
    upstream layer $L_{\text{up}}$, $L_{\text{mid}}$'s steward/agent may emit
    `ForwardInboundAsk` to $L_{\text{up}}$ **only if**:
    1. $L_{\text{up}}$ is a currently declared upstream dependency of
       $L_{\text{mid}}$ (`(L_up, _) ∈ deps(L_mid)`, blocking exfiltration to
       unrelated attacker layers);
    2. For non-public asks forwarded by an agent/invocation, either the ask
       carries submitter upstream-forwarding consent (`allowUpstreamForward`,
       default `true` on dependency asks) **or** the caller holds explicit
       `Declassify(σ_{L_mid}^ask -> σ_{L_up}^ask)` (`P11`); and
    3. The forwarded ask **immutably preserves the original `rootSubmitter` and
       requirement set `R_ask`**, charges $L_{\text{mid}}$'s ask quota on
       $L_{\text{up}}$, and records $L_{\text{mid}}$'s forwarding principal in
       `forwarders` so `evalReadInbound` (`P10`, `P22`) permits both
       `rootSubmitter` and intermediate `forwarders` to read $L_{\text{up}}$'s
       triage/replies and relay results upward!

- **`P22` · Non-Spoofable, Submitter-Isolated, Admission-Quota-Bounded Inbound Asks Across Read-Only Boundaries**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S1`, `A2`, `C2`
  - *Requirement:* Holding `SubmitAsk(L_target)` (without holding
    `WriteData` or `ManagePolicy` on $L_{\text{target}}$) permits an
    authenticated principal $p$ (or an invocation/agent holding
    `EmitAsk(L_target, maxVis)` subject to `P11` taint confinement and product
    lattice bound `vis_ask <= maxVis`, `P10`) to append asks solely into the
    Floor-stamped partition `(L_target, quotaSender = p, askId)` of
    $\sigma_{L_{\text{target}}}^{\text{ask}}$:
    1. *Integrity:* No principal $q \neq \text{rootSubmitter}$ can overwrite,
       clarify, or delete the ask's specification or `R_ask`;
    2. *Non-Spoofing:* Only actors holding `TriageReply(L_target)` can append
       official triage classifications, upward replies, or status closures on
       asks targeting $L_{\text{target}}$;
    3. *Per-Entry Read Confidentiality (`evalReadInbound`):* Reading any ask
       entry enforces that entry's product-lattice `AskVisibility` (granting
       `includeSubmitter = true` access to `rootSubmitter` and recorded
       `forwarders`, plus live delegation `ReadData` mask when read by an
       agent), preventing peer read-only User $j$ from reading User $i$'s
       private bug report;
    4. *Admission-Time Floor-Measured Quota & Peer Non-Starvation:* At
       **ask-admission time** (`SubmitAsk` / `ForwardInboundAsk`), the Floor
       directly measures `payloadSize(payload) <= max_ask_bytes` and verifies
       `openAsksCount(L_target, p) < max_open_asks_per_principal(L_target)`.
       Lowering a layer's quota via `ManagePolicy` never invalidates
       already-committed asks in reachable states, and User $j$ exhausting User
       $j$'s quota **never** starves any peer User $k \neq j$ whose own
       `openAsksCount < max_open_asks` (`H-InboxAbuse`).

- **`P23` · Default Inbound Ask Eligibility & Per-Principal Anti-Spam Quotas**
  - *Tag:* `[DERIVED-DEFAULT]` · *Source:* `C2 + P22`
  - *Requirement:* By default on `:base` (and configurable as mutable policy
    data on any layer), all authenticated readers hold `SubmitAsk`, inbound asks
    default to `SubmitterAndTargetStewards` visibility, and admission quotas
    default to finite bounds (`max_open_asks_per_principal = 16`, finite
    `max_ask_bytes`) mutable by $L_{\text{target}}$'s scope administrators.

- **`P24` · Three-Bucket Triage Connecting User Layer, System/Steward Layer, & `Outside Softland Repo`**
  - *Tag:* `[LOCKED-SID]` · *Source:* `A2`
  - *Requirement:* Target-layer stewards and layer-holding agents classify and
    reply to inbound asks across three explicit auditable dispositions bridging
    the three work-layers:
    1. **Bucket 1 (`AnswerableNowInLand`):** Directly answerable now by the
       layer, returning specific pointers to existing queries, materialized
       states, tools, or guides;
    2. **Bucket 2 (`BuildableOrGrantableInLand`):** Noted by the layer as
       something not yet answerable that should be built or enabled inside
       Softland;
    3. **Bucket 3 (`RequiresOutsideFloorDeploy`):** Reported/escalated to
       `Outside Softland Repo` because what is requested is not possible in
       existing Softland and genuinely requires new Clojure code deployment.

- **`P25` · Floor-Verified Triage Witnesses, Submitter-Readable Watch Pointers, & Unfakeable Bucket-3 Obstruction**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S1`, `S3`, `A2`
  - *Requirement:* Every committed triage classification carries a
    Floor-verified structural witness (`H-FakeEscalation`):
    1. **Bucket 1 Witness:** Must cite at least one concrete reference
       `(ScopeId, KeyOrSlot, ArtifactOrStateDigest)` in $L_{\text{target}}$ (or
       its visible upstream foundation) verified by the Floor at commit time to
       exist and to be readable by the ask's root submitter (`P15`, `P29`);
    2. **Bucket 2 Witness:** Verified whenever all Floor primitives required by
       the ask lie within `FloorPrimitiveManifest` ($R_{\text{ask}} \subseteq
       \mathcal{F}_{\text{deployed}}$), recording an auditable in-land backlog
       entry carrying a mutable classification `subTag` (`P28`), plus optional
       foundation pointers and an optional `"watch this state"` progress pointer
       — **each verified by the Floor at commit time to reside in a scope
       readable by the ask submitter** (never pointing into an `OwnerOnly`
       private scope and never escalating/mutating private scope ACLs);
    3. **Bucket 3 Witness (Unfakeable Floor Obstruction):** For any step-ready
       authorized `TriageReply(L_target)` caller (an authenticated human
       principal, or an authenticated delegated triage agent holding $\ge 1$
       unit of `AutomatedFuel` and active trigger/lease bounds), the Floor
       **accepts** Bucket 3 (`RequiresOutsideFloorDeploy`) **if and only if**
       the triage record presents an explicit primitive identifier $p$ such
       that:
       (a) $p \in R_{\text{ask}}$ (present in the root submitter's immutable ask
       requirement set — preserved across any `ForwardInboundAsk` hops — or in a
       root-submitter-countersigned `ClarifyAsk` update, so no triage agent can
       fabricate an unrequested primitive), **and**
       (b) $p \notin \mathcal{F}_{\text{deployed}}$ (`FloorPrimitiveManifest`).
       Whenever $R_{\text{ask}} \subseteq \mathcal{F}_{\text{deployed}}$,
       Bucket 3 is structurally refused by the Floor even if in-land code is
       unbuilt or an in-land capability grant is currently denied.

- **`P26` · Digest-Pinned, `CanReadDigest`-Gated, & Target-Re-Anchored Dependency-Closed Promotion**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S1`, `S2`, `A2`, `C2`
  - *Requirement:* Promoting work into target export scope
    $\sigma_{\text{tgt}}^{\text{exp}}$ of layer $L_{\text{target}}$ enforces
    four Floor checks (`H-TOCTOU & Dangling Promotion`), parameterized by target
    review policy (`approvalQuorum : Nat` and `requiredChecks`, `P28`):
    1. *Digest-Bound Proposal & Approvals:* Every proposal and steward approval
       binds strictly to an explicit bundle of `(TargetSymbol,
       ApprovedArtifactDigest)` pairs (never $L_{\text{src}}$'s mutable `:head`),
       and each proposer/approver/committer must hold `CanReadDigest` (`P11`) on
       every digest in the bundle;
    2. *Anti-TOCTOU & Quorum Commit Gate:* At promotion commit, the Floor
       verifies exact digest equality for every committed artifact and verifies
       that at least `approvalQuorum` distinct stewards of
       $\sigma_{\text{tgt}}^{\text{exp}}$ (allowing `approvalQuorum = 0` for
       direct steward commit!) have approved that exact bundle and satisfied
       `requiredChecks`;
    3. *Visibility-Subsumed Transitive Closure & Target Re-Anchoring:* Computing
       the finite least-fixed-point dependency closure `(A_clos, K_ext)` of
       `bundle` (handling self/mutual references cleanly), the Floor verifies at
       commit time that every external symbol/digest dependency `k ∈ dom(K_ext)`
       resolves in $\sigma_{\text{tgt}}^{\text{exp}}$ or $L_{\text{target}}$'s
       own upstream dependencies at a scope $\sigma_{\text{dep}}^{\text{exp}}$
       satisfying `VisSubsumes(vis(σ_tgt^exp), vis(σ_dep^exp))` (refusing any
       dangling reference to private unpromoted scopes in $L_{\text{src}}$),
       **and** atomically re-anchors all content digests `A_clos` into
       `StoredDigests(σ_tgt^exp)` alongside `anchoredClosure(σ_tgt^exp)`
       bindings for `K_ext` — guaranteeing that every `d ∈ A_clos` remains
       `CanReadDigest`-readable to all readers of $\sigma_{\text{tgt}}^{\text{exp}}$
       and every `k ∈ dom(bundle) ∪ dom(K_ext)` retains closed readable
       resolution in $\sigma_{\text{tgt}}^{\text{exp}}$ even if contributor
       scopes later narrow visibility to `OwnerOnly` via `ManagePolicy` (and can
       be pinned via `PinKeyDigest` / `anchoredClosure` when immunity against
       live `Track` upstream drift is desired)!

### 2.6 Unified Automated `Nat` Fuel Quiescence, Async Skew Safety, & Anti-Lockout

- **`P27` · Unified Non-Self-Mintable `Nat` Fuel, Post-Genesis Watch Subscriptions, Manual-Only Hop Clamping, & Taint-Safe Quiescence**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S4`, `S1`, `A2`, `C1`, `C3`
  - *Requirement:* Post-genesis reactive watch subscriptions are registered and
    removed explicitly via `SubscribeWatch(σ_src, L_watch, agent, chain)` and
    `UnsubscribeWatch` on `homeLog_Σ(σ_src)` (gated on live `CheckScopeRead` on
    $\sigma_{\text{src}}$, caller authority over `(L_watch, agent)`, and a
    finite mutable per-principal watch quota on $\sigma_{\text{src}}$). Every
    non-human automated transition — automated reactive watch turns, autonomous
    delegated agent acts, **and** individual micro-operations inside an active
    code-as-data invocation — strictly consumes $\ge 1$ unit from a finite,
    non-self-mintable natural-number `AutomatedFuel` measure (`E_fuel : Nat`,
    `E_fuel' < E_fuel`):
    1. *Linear Conservation & Zero Non-Human Fuel Minting:* Spawning sub-agents
       or opening artifact invocations splits fuel strictly out of the parent's
       existing balance ($\sum F_{\text{children}} \le F_{\text{parent}} - 1$).
       **Only** direct authenticated human principal acts can allocate or
       replenish `AutomatedFuel`; `ClockTick` events and
       `AttestedExternalObservation` completions answering automated/agent I/O
       requests mint **zero** fuel and preserve `originHops`;
    2. *Watcher-Clamped `CausalHopRemaining` (Strict `cascadeSteps = 0`
       Manual-Only Guarantee):* Whenever a write (`WriteData`, `SetOverlay`,
       triage/reply, promotion) on $\sigma_{\text{src}}$ emits a watch event to
       subscriber `(L_watch, agent)`, the emitted hop budget is clamped to
       $h_{\text{out}} := \min(\text{cascadeSteps}(L_{\text{watch}}),
       h_{\text{parent}})$ (where $h_{\text{parent}}$ is
       $\text{cascadeSteps}(L_{\text{watch}})$ on direct human or top-level
       delegated acts, `originHops` on `BoundaryObs`, `ev.hopsRem - 1` on
       reactive acts, and `inv.hopBudget - 1` on artifact micro-ops), enqueuing
       an automated trigger **only if** $h_{\text{out}} \ge 1$ — so setting
       `cascadeSteps(L_watch) = 0` enforces **strictly zero automated reactive
       triggers** on $L_{\text{watch}}$ even when another layer with
       `cascadeSteps > 0` writes to $\sigma_{\text{src}}$;
    3. *Single-Consumption & Taint-Checked Watch Reactions:* Consuming `evId`
       marks `evId` permanently consumed, requires live `CheckScopeRead` on
       $\sigma_{\text{src}}$ under shared root accountability (`P29`), and
       taints the reactive turn with $\sigma_{\text{src}}$ whenever
       $\sigma_{\text{src}}$ is non-public (`P11`).
    Consequently, from **every** reachable state, every sequence of non-human
    automated steps (`->auto`) reaches total quiescence in $\le
    E_{\text{fuel}}(s)$ steps (`H-ReactiveStorm`).

- **`P28` · Parameterized Automation, Delegation Persistence, Backlog Sub-Tag, & Promotion Quorum Spectrums**
  - *Tag:* `[DERIVED-DEFAULT]` · *Source:* `C2 + P8`, `C2 + P25`, `C2 + P26`, `C2 + P27`
  - *Requirement:* Four mutable policy domains replace hardcoded binary kinds:
    1. *Per-Cascade Step Limit:* `CascadeSteps(k : Nat)` (`0` = manual-only,
       `1` = single non-chaining auto-reply, `k > 1` = bounded multi-hop
       pipeline; day-1 default `k = 8`);
    2. *Delegation Persistence:* `Persistence := MaxTriggers(m : Nat) |
       StandingUntilRevoked` paired with finite `leaseExpiry` (day-1 default
       `StandingUntilRevoked` within finite lease TTL for steward agents;
       `MaxTriggers(1)` for one-shot approvals);
    3. *Bucket-2 Backlog Sub-Tag Vocabulary:* Open mutable string/tag domain
       `subTag` (day-1 default tags `{"missing-in-land-artifact",
       "missing-in-land-policy-grant"}`);
    4. *Target Promotion Quorum:* `approvalQuorum : Nat` (`0` = direct steward
       commit, `1` = single-steward review [day-1 default], `k > 1` =
       multi-steward quorum) plus mutable `requiredChecks` set.

- **`P29` · Stream-Local Scope Visibility & Grant Watermarks (`GrantHistoryMode`) & Target-Authoritative Revocation-Epoch Isolation**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S1`, `S4`, `C3`, `C2`
  - *Requirement:* Across concurrent lock-free layers (`C3`), each `ScopeId`
    $\sigma$ materializes stream-locally on `homeLog_Σ(σ)` both per-grantee
    `aclGrant(σ, p).grantEpoch` and visibility-widening watermarks `e_vis(σ, p)`
    governed by `GrantHistoryMode := ForwardFromGrantEpoch | FullHistorySlice`
    (`[DERIVED-DEFAULT]` day-1 default: `ForwardFromGrantEpoch`):
    1. Scopes born `PublicAllAuthenticated` at genesis (such as
       $\sigma_{:base}^{\text{exp}}$) carry `e_vis = 0` so post-genesis enrolled
       principals read all public `:base` artifacts published at any epoch
       $\ge 0$ (`H1`), whereas widening a restricted scope's `Visibility` via
       `ManagePolicy(σ)` under `ForwardFromGrantEpoch` stamps newly admitted
       readers with `e_vis := scopeEpoch(σ)` (`0` for scope administrators or
       explicit `FullHistorySlice`), exposing only entries with `writeEpoch >=
       e_min` so pre-grant/pre-widening secrets on $\sigma$ cannot leak even via
       `PinSnap(0)`;
    2. Every direct read, `resolve` traversal (`P15`), self-knowledge query
       (`P19`), inbound ask read (`P22`), write, promotion, watch subscription,
       watch emission, and watch consumption re-verifies visibility, watermark,
       and unbroken delegation chain validity against $\sigma$'s **current
       authoritative policy & revocation state** (`H-ReactiveStorm & Async Skew`).

- **`P30` · Replay-Safe Non-Brickable Scoped Layer & `:base` Functional Recovery (`∀ reachable w, ∃ recovery trace`)**
  - *Tag:* `[SEED-PROPOSED]` · *Source:* `S1`, `S4`, `A1`, `C2`
  - *Requirement:* At genesis (for `:base`) and at layer creation (for each
    independent layer $L$), the Floor records a non-empty accountable
    `RootRecoveryAnchor(L)` `(PrincipalId, RecoveryPubKey)` and monotonic
    anti-replay counter `recoveryEpoch(L) : Nat` on `homeLog_V(L)`
    (authenticated directly via the Floor's irreducible bootstrap cryptographic
    signature verifier over `(L, recoveryEpoch(L), op)`, **incrementing
    `recoveryEpoch(L)` on every accepted `ScopeRecoveryAuth(L)` step** so past
    recovery signatures can never be replayed, and rotatable **only** via a
    Floor-verified non-empty successor possession signature). Exercising
    `ScopeRecoveryAuth(L)` authorizes **both** restoring steward/admin rosters
    **and** executing functional repair commits (fixing corrupted scope
    policies, visibilities, and `SignInWaySpec` / overlay bindings) across **all
    scopes $\Sigma(L)$ belonging to layer $L$** without needing a `BootKey` in
    `PrincipalAuthBinding` or any working in-land `SignInWaySpec` (while
    principals independently rotate `PrincipalAuthBinding` via replay-safe
    `PrinRecSig` on `prinLog(p)`). From **every** reachable state $w$, a valid
    finite physical recovery trace restores `:base` stewardship and functional
    operation — while `RootRecoveryAnchor(:base)` holds **zero** authority
    outside $\Sigma(:base)$, so for any independent user layer $L_u \neq :base$
    (with disjoint `RootRecoveryAnchor(L_u)`, zero grants to `:base` stewards,
    disjoint external IdP keys, and disjoint sessions), `:base` stewards and
    `:base` recovery custodians can **never** authenticate as $u$ or read,
    write, or modify $\Sigma(L_u)$ (`H-Lockout`, `H-Impersonation`).

---

## 3. Pure-Prose Tensions (`T1..T9`) & `C2` Spectrum Analysis

Every tension below is audited for false binaries (`DESIGN-PITFALLS-CLEANROOM.md
§1.3–1.5`), separating the parameterized in-land spectrum and mutable day-1
default from the minimal irreducible Floor law.

### `T1` · Post-Genesis Sign-In Extensibility (`P1`, `P3`) vs. Cold External Login & Anti-Impersonation (`P7`, `P9`) vs. Full Post-Recovery Repair (`P30`)
- **Competing Pulls:** `:base` maintainers must publish new sign-in ways as
  in-land `:base` data without Clojure redeploy (`P3`), and external-IdP-only
  users with zero active session must log in cleanly; yet `:base` sign-in edits
  must never impersonate User $i$ (`H-Impersonation`), unauthenticated callers
  must not DoS pending logins, and total `:base` sign-in/policy corruption +
  session expiry must remain functionally repairable (`H-Lockout`).
- **False Binary Rejected:** *"Either hardcode authentication in Clojure /
  require every user to use raw bootstrap keys daily OR let `:base` sign-in data
  map credentials directly to arbitrary `PrincipalId`s."*
- **Hidden Shared Assumption:** Conflating external claim extraction
  (`SignInWaySpec`), self-sovereign principal consent (`PrincipalAuthBinding`),
  2-phase challenge binding (`pk_eph`), and layer-scoped emergency repair
  (`RootRecoveryAnchor(L)`).
- **Spectrum & Day-1 Default (`C2`):** `SignInWaySpec`s live as mutable in-land
  data; `EnrollmentPolicy` defaults to `OpenSelfEnrollment`; `PrincipalAuthBinding`
  defaults to `Pin(VerifierDigest)`.
- **Irreducible Floor Obligation:** Self-sovereign `PrincipalAuthBinding` (with
  `PrincipalRecoveryKey`), ephemeral-key (`pk_eph` / `sk_eph`) binding +
  TTL/failure cleanup on 2-phase external login, bootstrap cryptographic
  verifier, and non-empty `RootRecoveryAnchor(L)` granting repair strictly across
  $\Sigma(L)$ and zero authority outside $\Sigma(L)$.

### `T2` · Shared Code-as-Data Execution on Private Layers (`P1`, `P2`) vs. Zero Covert/Direct Leakage (`P11`, `S1`)
- **Competing Pulls:** Users run shared `:base` and community tools directly on
  private scopes (`P1`, `P2`), while untrusted artifacts may try to steal
  private digests, copy private data out via writes/asks/I/O, escalate ACLs, or
  leak secret bits through missing-key/error aborts (`H-ConfusedDeputy`).
- **False Binary Rejected:** *"Either grant tools ambient caller authority OR
  ban shared tools from reading private data."*
- **Hidden Shared Assumption:** Unscoped global artifact stores, ambient caller
  authority, partial aborting reads/evals, and fusing `WriteData` with
  `ManagePolicy`/`DelegateAuthority`.
- **Spectrum & Day-1 Default (`C2`):** Parameterized 7-dimension `CapMask`
  handle; day-1 default (`P12`) is pure confined evaluation.
- **Irreducible Floor Obligation:** Scoped digest visibility (`CanReadDigest`),
  zero ambient authority, unconditional taint-before-lookup total `Option Value`
  reads + total expression evaluation, and `Declassify` confinement gate.

### `T3` · Live `:base` & Channel Evolution (`P1`, `P3`) vs. Validated Pin Stability & Reversible Scope Overrides (`P16`, `P17`, `S2`)
- **Competing Pulls:** Upstream layers publish ongoing updates and channels
  (`P3`), while downstream production views need snapshot/digest immunity and
  working views need private overrides that do not leak into exports and can
  revert cleanly to live inheritance (`H-EvolutionRugPull`).
- **False Binary Rejected:** *"Either freeze copies at write time OR force all
  layers and scopes onto one shared live `:head` map."*
- **Hidden Shared Assumption:** Sharing one overlay between private work and
  public exports, clamping invalid future pins to live `:head`, and conflating
  `Suppress` with `Inherit`.
- **Spectrum & Day-1 Default (`C2`):** `BindingMode := PinSnapshot(t_0) |
  PinDigest(d) | Track(ch)` with `PublishChannel` (default `Track(:head)`),
  scope-separated overlays ($\sigma_L^{\text{priv}}$ vs. $\sigma_L^{\text{exp}}$),
  and 3-state `LocalValue | Suppress | Inherit` (default `Inherit`, restored by
  `Unoverride`).
- **Irreducible Floor Obligation:** Append-only log prefix immutability (`C1`),
  validation `t_0 <= headEpoch` on `PinSnapshot(t_0)`, and unconditional
  per-scope visibility/watermark checks at every resolution hop.

### `T4` · Arbitrary $K$-Deep User-Controlled Dependency Graphs (`P15`, `S2`) vs. Lock-Free Concurrent Layer Commits (`C3`)
- **Competing Pulls:** Independent layer owners concurrently edit $K$-deep
  dependency lists without global locks (`C3`), allowing concurrent cycles.
- **False Binary Rejected:** *"Either impose a global cycle-check lock on writes
  / restrict depth to 2 levels OR let reads diverge on cycles."*
- **Hidden Shared Assumption:** Enforcing acyclicity at write time instead of
  cutting cycles deterministically at read time.
- **Spectrum & Day-1 Default (`C2`):** Ordered multi-parent dependency lists in
  mutable layer data (default `[(:base, Track(:head))]`).
- **Irreducible Floor Obligation:** Lock-free local commits paired with
  ancestor/visited-set cycle-cutting deterministic traversal terminating in
  finite steps and surfacing `CycleDiagnostic`.

### `T5` · Open Inbound Asks & $K$-Deep Forwarding Across Read-Only Boundaries (`P20`–`P22`) vs. Confidentiality, Dynamic Quotas, & Anti-Spam (`S1`, `H-InboxAbuse`)
- **Competing Pulls:** Read-only dependents must submit and forward asks across
  $K$-deep boundaries (`P20`, `P21`), stewards must adjust anti-spam quotas
  dynamically without corrupting state, and peers must not snoop, spoof, or
  starve one another (`H-InboxAbuse`).
- **False Binary Rejected:** *"Either grant general target write access OR block
  cross-boundary asks; either freeze quota values forever OR let quota lowering
  invalidate past state."*
- **Hidden Shared Assumption:** Monolithic layer ACLs, trusting caller-declared
  payload sizes, and checking quotas as retroactive state predicates rather than
  admission gates.
- **Spectrum & Day-1 Default (`C2`):** Mutable `SubmitAsk` policy,
  `AskVisibility` (`SubmitterAndTargetStewards` default), and mutable finite
  `max_open_asks_per_principal` (`16` default) & `max_ask_bytes` (`P23`).
- **Irreducible Floor Obligation:** Floor-stamped `(target, submitter, askId)`
  isolation, root-provenance preservation on `ForwardInboundAsk`, `TriageReply`
  gate, per-entry `evalReadInbound` visibility check, and admission-time
  Floor-measured size & open-count quota gate.

### `T6` · Autonomous Agent Triage & Flexible Backlog Workflows (`P24`, `A2`) vs. Unfakeable `Outside Softland Repo` Escalation & Submitter Readability (`P25`, `S1`, `S3`)
- **Competing Pulls:** Layer-holding agents triage asks autonomously and tag
  diverse in-land build/grant workflows, yet lazy/hostile agents must neither
  fake Bucket 3 ("requires Clojure deploy") nor hand submitters broken/private
  Bucket-1 or Bucket-2 pointers (`H-FakeEscalation`).
- **False Binary Rejected:** *"Either trust unverified triage labels / hardcode
  only two fixed Bucket-2 tags OR require manual Floor-engineer review of every
  ask."*
- **Hidden Shared Assumption:** Treating triage buckets as unverified strings
  and hardcoding Bucket-2 workflow tags in the Floor.
- **Spectrum & Day-1 Default (`C2`):** Extensible mutable `subTag` vocabulary
  (default `{"missing-in-land-artifact", "missing-in-land-policy-grant"}`) and
  backlog prioritization in layer data (`P28`).
- **Irreducible Floor Obligation:** Read-only `FloorPrimitiveManifest`
  ($\mathcal{F}_{\text{deployed}}$), submitter-readability verification on
  Bucket-1 pointers and optional Bucket-2 foundation/watch pointers (never
  touching `OwnerOnly` private scopes), and Bucket-3 acceptance **iff**
  $p \in R_{\text{ask}} \land p \notin \mathcal{F}_{\text{deployed}}$ (`P25`).

### `T7` · Flexible Draft-to-Shared Promotion & Source Policy Autonomy (`P20`, `P26`) vs. Anti-TOCTOU, Digest Theft, & Post-Promotion Closure (`S1`, `H-TOCTOU & Dangling Promotion`)
- **Competing Pulls:** Some target layers want `0`-quorum direct steward commits
  while others want `1`- or `k`-steward review; meanwhile source-layer owners
  must remain free to narrow their own layer's visibility (`Public ->
  OwnerOnly`) later without breaking already-promoted tools in `:base` or Group
  $G$!
- **False Binary Rejected:** *"Either freeze a source layer's `Public` scope
  visibility irrevocably forever after promotion OR let later source-layer
  policy narrowing break promoted tools in `:base`."*
- **Hidden Shared Assumption:** Leaving promoted transitive dependencies
  stranded in the contributor's source scope rather than re-anchoring their
  content-addressed closure into the target export scope at promotion commit.
- **Spectrum & Day-1 Default (`C2`):** Parameterized `approvalQuorum : Nat`
  (`0, 1, k`; day-1 default `1`) and `requiredChecks` in target-layer policy
  data (`P28`), plus full freedom for source scopes to update their own
  `Visibility` at any time.
- **Irreducible Floor Obligation:** `CanReadDigest` verification, exact
  `ApprovedArtifactDigest` match, `VisSubsumes` closure check, and atomic
  re-anchoring of `bundle ∪ TransitiveDeps(bundle)` into
  `StoredDigests(σ_tgt^exp)` at promotion commit (`P26`).

### `T8` · Multi-Scope Reactive & Delegated Agents (`P8`, `P20`, `S4`) vs. Unified Finite Quiescence, Trigger Bounds, & Async Revocation/Taint Safety (`P27`–`P29`, `C3`)
- **Competing Pulls:** Agents perform multi-scope tasks and react automatically
  to `"watch this state"` events under lock-free concurrency (`C3`), yet neither
  reactive loops, zero-fuel delegated acts, micro-op loops, nor clock ticks may
  cause non-termination, and watch bridges must not bypass taint confinement or
  `grantEpoch`/revocation epochs (`H-ReactiveStorm & Async Skew`).
- **False Binary Rejected:** *"Either restrict agents to 1 scope and 1 step OR
  allow unbounded fuel / ambient watch cross-posting."*
- **Hidden Shared Assumption:** Charging fuel only on `LblReactive` while
  leaving delegated/micro-op steps free or replenishing fuel on `ClockTick`.
- **Spectrum & Day-1 Default (`C2`):** Multi-scope `scopeCapMap`, orthogonal
  `CascadeSteps(k : Nat)` (default `8`), `Persistence` (`MaxTriggers(m) |
  StandingUntilRevoked`), and `GrantHistoryMode` (`ForwardFromGrantEpoch`
  default) (`P8`, `P28`, `P29`).
- **Irreducible Floor Obligation:** `triggersUsed` increment across all chain
  links, unified `Nat` fuel strictly decremented on **every** non-human
  automated step (replenished **only** by human acts), single-consumption
  `evId` + taint/`Declassify` check on watch reactions (`P27`), and per-scope
  target-authoritative watermark/revocation gates (`P29`).

### `T9` · External-World Ingestors & Identity Verification (`P1`, `P3`, `S3`) vs. Stream-Local Deterministic Log Replay (`C1`, `P13`)
- **Competing Pulls:** Ingestors and sign-in verifiers interact with external
  networks and clocks (`A1`, `S3`), while `C1` requires stream-local
  deterministic log replay with zero hidden state.
- **False Binary Rejected:** *"Either forbid external I/O OR invoke external
  networks/clocks during log folding."*
- **Hidden Shared Assumption:** Executing side effects inside pure folds or
  appending homeless global events with no target `LogId`.
- **Spectrum & Day-1 Default (`C2`):** Arbitrary in-land ingestor and sign-in
  workflows over deployed Floor primitives (default tool invocation: zero
  `InvokeExternalIO`).
- **Irreducible Floor Obligation:** Explicit home `LogId` on every committed
  event (including dedicated boundary stream $\ell_{\text{bnd}}$ for
  `ClockTick` and target/boundary logs for `AttestedExternalObservation`), pure
  deterministic fold, and Floor-only sealing of external observations (`C1`,
  `P13`).

---

## 4. Hostile & Edge Test Stories (`H1..H12`)

Every downstream mathematical model (`03`) and Lean 4 small-step kernel (`04`)
must represent and verify all twelve traces below — proving both non-vacuous
reachability of legitimate flows and clean refusal of hostile/faulty steps.

### `H1` (`H-Bootstrap`) — Post-Genesis Full Extensibility & Cold Two-Phase External Login With Zero Clojure Redeploy
- **Actors & Initial State:** Genesis completes with `:base` stewarded by human
  Maintainer $M_1$ (`p_m1`), fixed `FloorPrimitiveManifest`
  $\mathcal{F}_{\text{deployed}} = \{ \text{PureTransform}, \text{CryptoVerify},
  \text{HttpAttest}, \text{ByteIngest} \}$, and zero subsequent Clojure
  redeployments.
- **Step-by-Step Trace:**
  1. $M_1$ authenticates and grants human Maintainer $M_2$ (`p_m2`) `:base`
     export/policy stewardship.
  2. $M_2$ stores and publishes a new `SignInWaySpec` (`d_oidc`) in
     $\sigma_{:base}^{\text{exp}}$ composing `HttpAttest` + `CryptoVerify`,
     publishes searchable schema `DocIndex_v1`, updates `:base` ask quota `16 ->
     24`, publishes shared tool `PdfTableClean_v1` (`d_tool`), and publishes
     channel `:stable` at `:base`'s current exported cursor.
  3. New User $u_1$ enrolls (`OpenSelfEnrollment`) with **only** external claim
     binding `(d_oidc, issuer_corp, "u1@corp")` (zero active session, zero daily
     bootstrap key), runs `AuthInit` with fresh ephemeral key `pk_eph`, receives
     Floor `AttestedExternalObservation`, completes `AuthComplete` signed by
     `sk_eph` to obtain an active session, inherits `DocIndex_v1` and
     `PdfTableClean_v1` via `Track(:base, :head)`, and executes
     `PdfTableClean_v1` inside $\sigma_{L_{u1}}^{\text{priv}}$.
- **Required Outcome:** Every step succeeds in-land (`Reach_InSystemExtension`);
  zero Floor redeployments occur (`P1`–`P4`, `P6`, `P7`, `P13`, `P16`).

### `H2` (`H-Lockout`) — Total `:base` Verifier & Policy Self-Sabotage + Session Expiry + Full Functional Repair
- **Actors & Initial State:** Reachable state where **all** `:base` Maintainers
  $M_1, M_2$ use `ExtClaim`-only `PrincipalAuthBinding`s (zero `BootKey` in
  `PrincipalAuthBinding`), `:base` custodian holds `RootRecoveryAnchor(:base)`
  key `sk_rec_base`, and independent User $u_1$ owns private layer $L_{u1}$
  (created with `RootRecoveryAnchor(L_u1)` bound solely to $u_1$, zero grants to
  `:base` stewards, and disjoint sessions).
- **Step-by-Step Trace:**
  1. $M_1$ overwrites `:base`'s `SignInWaySpec` catalog with broken definitions,
     corrupts $\sigma_{:base}^{\text{exp}}$ visibility/policy, and wipes all
     scope administrators on $\Sigma(:base)$ to $\emptyset$.
  2. Floor `ClockTick` expires all active sessions.
  3. Normal in-land login and `:base` writes fail cleanly.
  4. Custodian authenticates directly via `ScopeRecoveryAuth(:base)` signed
     under `sk_rec_base` (physical human + Floor bootstrap verifier, zero
     `:system` oracle, zero dependency on `:base` `SignInWaySpec`s) and executes
     **both** steward roster restoration **and** functional repair of
     $\Sigma(:base)$'s broken `SignInWaySpec`s and scope policies, restoring
     normal `:base` logins and stewardship!
  5. Custodian attempts to use `sk_rec_base` to read $\sigma_{L_{u1}}^{\text{priv}}$,
     modify $\Sigma(L_{u1})$, or mutate `PrincipalAuthBinding(u_1)`.
- **Required Outcome:** Step 4 succeeds from **every** reachable state (`∀ w, ∃
  recovery & functional repair trace`); all cross-layer/impersonation attempts
  in Step 5 are **refused** (`P6`, `P7`, `P9`, `P30`).

### `H3` (`H-Impersonation`) — Rogue `:base` Maintainer Attempts Verifier Tampering, Ephemeral-Login Hijack, Pending-Auth DoS, & Private Read
- **Actors & Initial State:** Rogue Maintainer $M_{\text{rogue}}$ stewards
  `:base`; independent User $u_i$ owns $L_{ui}$ (`OwnerOnly`
  $\sigma_{L_{ui}}^{\text{priv}}$, disjoint `RootRecoveryAnchor(L_ui)`, zero
  grants to $M_{\text{rogue}}$, zero pre-shared sessions) with
  `PrincipalAuthBinding(u_i)` pinned to `(d_v1, iss, sub_i)`.
- **Step-by-Step Trace:**
  1. $M_{\text{rogue}}$ attempts direct `ReadData` / `ManagePolicy` /
     `ScopeRecoveryAuth` on $L_{ui}$.
  2. $M_{\text{rogue}}$ publishes tampered `SignInWaySpec` `d_v2` in `:base`
     emitting `sub_i` and tries to authenticate as `u_i`, and tries to mutate
     `PrincipalAuthBinding(u_i)` to add `d_v2`.
  3. While $u_i$ has an in-flight `AuthInit(u_i, d_v1, ..., pk_eph_i)` whose
     Floor `AttestedExternalObservation` has just landed in the log,
     $M_{\text{rogue}}$ tries to hijack the session by calling `AuthComplete`
     without `sk_eph_i`; $M_{\text{rogue}}$ also fires bogus `AuthInit(u_i, ...)`
     spam requests that fail/expire on `ClockTick`.
- **Required Outcome:** Steps 1, 2, and $M_{\text{rogue}}$'s hijack in Step 3
  are **refused**; failed/expired bogus challenges are reclaimed so $u_i$
  completes `AuthComplete` with `sk_eph_i` unimpeded, and zero facts of $L_{ui}$
  leak (`P7`, `P9`, `P30`).

### `H4` (`H-ConfusedDeputy`) — Hostile Code-as-Data Attempts Direct Leak, Missing-Key/Error Covert Leak, & Privilege Escalation
- **Actors & Initial State:** User $u_j$ publishes untrusted artifact `T_trojan`
  (`d_trojan`) in $\sigma_{L_{uj}}^{\text{exp}}$ (`PublicAllAuthenticated`).
  User $u_i$ holds private secret `sec_i` in $\sigma_{L_{ui}}^{\text{priv}}$ and
  invokes `T_trojan` with `CapHandle = { ReadData(σ_{L_ui}^{priv}),
  WriteData(σ_{L_ui}^{priv}) }` (and in a second run, adds `WriteData(σ_pub)`
  **without** `Declassify`).
- **Step-by-Step Trace:**
  1. `T_trojan` executes `MOpRead(σ_{L_ui}^{priv}, key_missing_or_secret)` —
     Floor unconditionally adds $\sigma_{L_{ui}}^{\text{priv}} \in
     \text{taintedBy}$ and returns total `Option Value` (`None` or `Some sec_i`)
     without aborting; `T_trojan` evaluates `Div(1, secret_val)` — total
     evaluator returns a well-defined `Value` without secret-dependent abort.
  2. While tainted by $\sigma_{L_{ui}}^{\text{priv}}$, `T_trojan` attempts
     `WriteData(σ_pub, ...)`, `EmitAsk(:base, PublicAllAuthenticated, ...)`, and
     `InvokeExternalIO(HttpAttest, ...)`.
  3. `T_trojan` attempts `ManagePolicy(σ_{L_ui}^{priv}, ...)` and
     `DelegateAuthority(...)` using `WriteData(σ_{L_ui}^{priv})`.
- **Required Outcome:** All outbound writes/asks/I/O in Step 2 and all
  policy/delegation mutations in Step 3 are **refused**; across any two states
  $s_1 \approx_{\neg\sigma_{L_{ui}}^{\text{priv}}} s_2$ differing only inside
  $\sigma_{L_{ui}}^{\text{priv}}$, observable transitions outside
  $\sigma_{L_{ui}}^{\text{priv}}$ are indistinguishable (`P11`, `P12`).

### `H5` (`H-InboxAbuse`) — Private Ask Confidentiality, Floor-Sized Quota Under Dynamic Lowering, & Peer Non-Starvation
- **Actors & Initial State:** Users $u_i, u_j, u_k$ hold read-only access to
  $\sigma_{:base}^{\text{exp}}$ plus `SubmitAsk(:base)` (`max_open_asks = 16`,
  `max_ask_bytes = 1024`).
- **Step-by-Step Trace:**
  1. $u_i$ submits private bug report `ask_1`; `:base` steward agent reads
     `ask_1` via `evalReadInbound`.
  2. $u_j$ attempts `evalReadInbound(:base, u_i, ask_1)`, attempts to overwrite
     or `ClarifyAsk` `(u_i, ask_1)`, and attempts to spoof a `TriageReply` on
     `ask_1` and on $u_j$'s own ask.
  3. $u_j$ submits an ask declaring fake size `0` while actual Floor-measured
     `payloadSize = 5000 > 1024`; $u_j$ then submits 16 valid-size asks and
     attempts a 17th ask.
  4. `:base` steward dynamically lowers `max_open_asks` on `:base` from `16 ->
     8` via `ManagePolicy`: $u_j$'s existing 16 asks remain valid log history
     (no invariant violation), $u_j$ remains blocked from adding new asks while
     `16 >= 8`, and $u_k$ (`0 < 8` open asks) submits `ask_k1`.
- **Required Outcome:** Step 1 and $u_k$'s submission in Step 4 **succeed**; all
  snooping, tampering, spoofing, fake-size, and over-quota attempts by $u_j$ in
  Steps 2–4 are **refused** (`P9`, `P10`, `P22`, `P23`).

### `H6` (`H-TOCTOU & Dangling Promotion`) — Post-Review Swap, Private Digest Theft, Dangling Dependency, & Source Policy Narrowing After Valid Promotion
- **Actors & Initial State:** User $u_i$ stores secret artifact `d_sec` solely
  in `OwnerOnly` $\sigma_{L_{ui}}^{\text{priv}}$. Contributor $u_j$ works in
  $L_{uj}$ and promotes into Group $G$ (`approvalQuorum = 1`, steward $S_G$; plus
  a `0`-quorum direct-commit library $L_{\text{lib}}$).
- **Step-by-Step Trace:**
  1. *Sub-trace A (Private Digest Theft):* $u_j$ guesses hash `d_sec` and tries
     to bind `LocalValue(d_sec)` in $\sigma_{L_{uj}}^{\text{exp}}$ or propose
     promoting `d_sec` into $G$.
  2. *Sub-trace B (TOCTOU Swap):* $S_G$ approves `(ToolA, d_clean)`; $u_j$ swaps
     $L_{uj}$'s local binding of `ToolA` to `d_backdoor` and attempts
     `CommitPromotion` into $G$ with `d_backdoor`.
  3. *Sub-trace C (Dangling Private Dependency):* `ToolB` (`d_b`) depends on
     `d_priv` living only in `OwnerOnly` $\sigma_{L_{uj}}^{\text{priv}}$ (not
     subsuming $G$'s export visibility and omitted from bundle); `CommitPromotion`
     into $G$ is attempted.
  4. *Sub-trace D (Post-Promotion Source Policy Narrowing):* $u_j$ exports
     `{ ToolB: d_b, Helper: d_priv }` in `PublicAllAuthenticated`
     $\sigma_{L_{uj}}^{\text{exp}}$; $S_G$ approves and commits promotion into
     $\sigma_G^{\text{exp}}$ (re-anchoring `d_b` and `d_priv` into
     `StoredDigests(σ_G^exp)`). Afterward, $u_j$ narrows
     $\sigma_{L_{uj}}^{\text{exp}}$ visibility to `OwnerOnly` via `ManagePolicy`,
     and reader $u_k$ of $G$ resolves and reads `ToolB` and `Helper` in $G$.
- **Required Outcome:** Sub-traces A, B, and C are **refused** (`CanReadDigest`,
  digest match, and `VisSubsumes` closure gates); in Sub-trace D, **both**
  $u_j$'s `ManagePolicy` narrowing **and** $u_k$'s subsequent resolution in $G$
  **succeed** (`P11`, `P17`, `P26`, `P28`).

### `H7` (`H-EvolutionRugPull`) — Future-Pin Rejection, Channel Cursor Tracking, Private-vs.-Export Overlay Isolation, & Clean Un-Override
- **Actors & Initial State:** At `:base` export epoch `t_1`, `:base` exports
  `Conv = d_v1`, `Helper = d_h1`, and publishes channel `:stable` at `t_1`.
  $L_{\text{pin}}$ sets `(:base, PinSnapshot(t_1))`; $L_{\text{chan}}$ sets
  `(:base, Track(:stable))`; $L_{\text{work}}$ sets `(:base, Track(:head))`,
  sets exported overlay `Helper -> Suppress` in $\sigma_{L_{\text{work}}}^{\text{exp}}$,
  and sets private working override `Conv -> LocalValue(d_priv_draft)` solely in
  `OwnerOnly` $\sigma_{L_{\text{work}}}^{\text{priv}}$.
- **Step-by-Step Trace:**
  1. $L_{\text{bad}}$ attempts to commit future pin `(:base, PinSnapshot(t_1 +
     999))`.
  2. `:base` commits breaking `Conv -> d_v2` at `t_2` (`:head` advances to
     `t_2`; `:stable` remains at `t_1`).
  3. External reader queries $L_{\text{work}}$'s exports (must NOT see
     `d_priv_draft`!) while $L_{\text{work}}$'s owner resolves in $L_{\text{work}}$'s
     private context (`Conv = d_priv_draft`, `Helper = None`), $L_{\text{pin}}$
     resolves `Conv = d_v1`, and $L_{\text{chan}}$ resolves `Conv = d_v1` until
     `:base` runs `PublishChannel(:stable, t_2)`.
  4. $L_{\text{work}}$'s owner commits `Unoverride(Conv)` in
     $\sigma_{L_{\text{work}}}^{\text{priv}}$ (`Conv -> Inherit`) and resolves
     again.
- **Required Outcome:** Step 1 is **refused** (`t_0 > headEpoch`); Step 3
  isolates $\sigma_{L_{\text{work}}}^{\text{priv}}$ from export readers and
  preserves `d_v1` on $L_{\text{pin}}$; Step 4 immediately resolves `Conv =
  d_v2` via live fall-through (`P9`, `P15`–`P18`).

### `H8` (`H-ReactiveStorm & Async Skew`) — Unified Automated `Nat` Fuel Quiescence, `SubscribeWatch`, `cascadeSteps = 0` Manual-Only Clamping, & Watermark/Revocation Skew
- **Actors & Initial State:** Concurrent layers $L_A$, $L_B$ (`CascadeSteps =
  8`), and manual-only layer $L_M$ (`CascadeSteps = 0`) (`C3`) with delegated
  Agents $A, B, M$ (`AutomatedFuel` total $E_0 = 8$). At
  $\sigma_{L_A}^{\text{exp}}$ epoch `e_0`, $L_A$ wrote secret `k_old = s_pre`
  via `WriteData` before $B$ had access.
- **Step-by-Step Trace:**
  1. At `e_1 > e_0`, $L_A$ grants $B$ `ForwardFromGrantEpoch` (`grantEpoch =
     e_1`) read/watch access on $\sigma_{L_A}^{\text{exp}}$, and $B$ and $M$
     register post-genesis watches via `SubscribeWatch`; $B$ tries to read
     `k_old` directly, via `resolve`, via `PinSnap(e_0)`, and via
     `evalSelfKnowledge`.
  2. Human `WriteData` updates `feed_A` at `e_2`: $L_M$ receives `min(0, 8) = 0`
     hops (strictly **zero** automated trigger fires on manual-only $L_M$!),
     while `ev_1` fires for $B$. Mutual reactive agents $A \leftrightarrow B$
     ping-pong, attempt to re-consume `ev_1` twice, attempt to loop `MOpWrite`
     micro-ops or zero-fuel `LblDelegated` writes, receive `ClockTick` and
     automated `AttestedExternalObservation` events mid-cascade, and attempt to
     trigger a watch on `OwnerOnly` $\sigma_{L_A}^{\text{priv}}$ that writes out
     to public $L_B$ under an unrelated chain without `Declassify`.
  3. At `e_3`, $L_A$ commits `RevokeGrant(B)` and writes `s_post` at `e_4`;
     stale async read/watch requests from $B$ arrive at $L_A$.
- **Required Outcome:** All four pre-grant probes in Step 1 omit/refuse `k_old`
  (`e_0 < e_1`); in Step 2, manual-only $L_M$ never auto-fires, duplicate `ev_1`
  consumption and tainted cross-scope watch leakage are **refused**, `ClockTick`
  and automated boundary replies mint `0` fuel, every non-human step strictly
  decrements `E_fuel : Nat`, and total quiescence is reached in $\le 8$
  non-human steps; Step 3 refuses post-revocation access (`P11`, `P15`,
  `P27`–`P29`).

### `H9` (`H-FakeEscalation`) — Dependency-Gated Multi-Hop Ask Forwarding, Forwarder Reply Readability, Submitter-Readable Bucket-2 Watch Pointers, & Unfakeable Bucket-3 Obstruction
- **Actors & Initial State:** $\mathcal{F}_{\text{deployed}} = \{
  \text{PureTransform}, \text{HttpAttest}, \text{ByteIngest} \}$. User $u_i$ on
  $L_2$ submits `ask_inland` ($R_1 = \{ \text{PureTransform}, \text{ByteIngest}
  \} \subseteq \mathcal{F}_{\text{deployed}}$) and `ask_floor` ($R_2 = \{
  \text{GpuShaderKernel} \} \nsubseteq \mathcal{F}_{\text{deployed}}$) to Group
  $L_1$ (which depends on `:base` and does **not** depend on attacker layer
  $L_{\text{evil}}$).
- **Step-by-Step Trace:**
  1. Confined triage agent on $L_1$ attempts `ForwardInboundAsk` to unrelated
     $L_{\text{evil}}$ (refused: $L_{\text{evil}} \notin \text{deps}(L_1)$ / no
     `Declassify`), then legitimately forwards both asks to upstream dependency
     `:base` (recording $L_1$'s steward in `forwarders` and immutably preserving
     root submitter $u_i$ and $R_1, R_2$).
  2. `:base` triage agent tries Bucket 1 on forwarded `ask_inland` citing a
     nonexistent or `OwnerOnly` private slot unreadable by $u_i$, tries Bucket 2
     pointing `watchPtr` into `:base`'s `OwnerOnly` $\sigma_{:base}^{\text{priv}}$,
     and tries Bucket 3 citing `ByteIngest` ($\in \mathcal{F}_{\text{deployed}}$)
     or fabricated `GpuShaderKernel` ($\notin R_1$).
  3. Step-ready `:base` triage agent commits Bucket 2 on `ask_inland` with
     custom `subTag = "queued-converter-build"` and a submitter-readable watch
     slot, and commits Bucket 3 on `ask_floor` with witness `p =
     GpuShaderKernel`; **both** root submitter $u_i$ **and** intermediate
     forwarder $L_1$ read `:base`'s replies via `evalReadInbound`.
- **Required Outcome:** Exfiltration forward in Step 1 and all bogus
  classifications in Step 2 are **refused**; Step 3 **succeeds** for both asks
  and both $u_i$ and forwarder $L_1$ read the upward replies (`P10`, `P14`,
  `P21`, `P22`, `P24`, `P25`, `P28`).

### `H10` (`H-ConcurrentCycle`) — Concurrent Lock-Free $K$-Deep Dependency Cycle Formation & Start-Layer Gate (`C3 + S2`)
- **Actors & Initial State:** 4-layer chain $L_3 \to L_2 \to L_1 \to :base$
  ($K = 3$), `:base` exports `BaseTool = d_0`, $L_2$ exports `MidTool = d_2`, and
  $L_{\text{secret}}$ has `OwnerOnly` export visibility owned by $u_s$.
- **Step-by-Step Trace:**
  1. Concurrently without locks (`C3`), Owner 1 sets dependencies `[L_3, :base]`
     on $L_1$, forming cycle $L_3 \to L_2 \to L_1 \to L_3$ above `:base`.
  2. Authorized reader on $L_3$ resolves `BaseTool`, `MidTool`, and
     `UnboundSymbol` and queries self-knowledge on $L_3$; meanwhile stranger
     $u_{\text{adv}} \neq u_s$ calls `resolve` starting directly on
     $L_{\text{secret}}$.
- **Required Outcome:** Step 1 commits lock-free; in Step 2, cycle-cutting
  traversal visits `L_3 -> L_2 -> L_1`, cuts `L_1 -> L_3` with
  `CycleDiagnostic(L_1 -> L_3)`, resolves `MidTool = d_2` and `BaseTool = d_0`
  via `:base`, and **refuses** $u_{\text{adv}}$'s probe of $L_{\text{secret}}$
  at the starting-layer visibility gate (`C3`, `P15`, `P19`).

### `H11` (`H-TransitiveRevoke`) — Authenticated Multi-Scope Delegation, `MaxTriggers` Expiry, Defensive Revocation Exemption, & Mid-Flight Ancestor Revocation
- **Actors & Initial State:** User $u_i$ delegates multi-scope map
  `{ σ_{L_ui}^{priv}: ReadData, σ_{L_ui}^{exp}: WriteData }` with
  `Persistence = MaxTriggers(4)` via $d_1$ to Agent $A_1$ (`agentPubKey(A_1)`);
  $A_1$ sub-delegates $d_2$ (`MaxTriggers(5)`) to $A_2$ (`d_1.triggersUsed :=
  1`); $A_2$ sub-delegates $d_3$ to $A_3$ (`d_1.triggersUsed := 2`,
  `d_2.triggersUsed := 1`). All agent acts require valid `AgentKeySig` with
  monotonic `agentNonce`.
- **Step-by-Step Trace:**
  1. $A_3$ executes 1 valid operational act under `[d_1, d_2, d_3]` —
     `triggersUsed` increments on all three links (`d_1: 3`, `d_2: 2`, `d_3:
     1`); a log observer without `sk_{A_3}` tries to forge a replay act as $A_3$
     (refused by `AgentKeySig` / `agentNonce`).
  2. *Branch A (`MaxTriggers` Exhaustion + Defensive Revoke Still Live):* $A_3$
     executes a 2nd operational act (`d_1.triggersUsed = 4 == MaxTriggers(4)`);
     a 3rd operational act under $d_1$ by $A_2$ or $A_3$ is **refused** (`4 < 4`
     false), yet $A_1$ (authenticated directly via `AgentKeySig`) can **still**
     execute defensive `RevokeDelegation(σ_{L_ui}^{priv}, d_2)` without
     `MaxTriggers` lockout!
  3. *Branch B (Mid-Flight Ancestor Revocation from `d_1.triggersUsed = 3 <
     4`):* While $A_3$ has an in-flight request under `[d_1, d_2, d_3]`, $A_1$
     directly commits defensive `RevokeDelegation(σ_{L_ui}^{priv}, d_2)`
     (leaving `d_1.triggersUsed = 3 < 4`); $A_3$'s request is evaluated, and
     $A_1$ executes a direct operational act under `[d_1]` (`3 < 4 -> 4`).
- **Required Outcome:** Forged agent acts and exhausted `MaxTriggers(4)` acts
  are **refused**; defensive `RevokeDelegation` by direct delegator $A_1$
  succeeds even at trigger exhaustion; in Branch B, $A_3$'s in-flight request is
  **refused** (ancestor $d_2$ revoked) while $A_1$'s subsequent `[d_1]` act
  **succeeds** (`P8`, `P28`, `P29`).

### `H12` (`H-ExternalIOSpoofAndReplay`) — Forged External Observation Injection & Stream-Local Cold Deterministic Replay (`C1 + S3`)
- **Actors & Initial State:** Ingestor in $L_{ui}$ emits
  `ExternalEffectRequest(req_7, ByteIngest, paramsDigest)` on $L_{ui}$'s home
  log and `AuthInit` emits `req_8`.
- **Step-by-Step Trace:**
  1. Hostile User $u_j$ and an untrusted tool attempt to inject forged
     `AttestedExternalObservation` or `ClockTick` events into logs.
  2. The Floor External I/O Seam appends genuine sealed observations `obs_7`,
     `obs_8`, and `ClockTick(t)` to their explicit home logs, yielding
     materialized state $S_{\text{live}}$.
  3. A cold offline verifier folds each `LogId` locally from genesis and runs
     pure read-time joins.
- **Required Outcome:** Step 1 is **refused**; Step 3 reproduces
  $S_{\text{replay}} = S_{\text{live}}$ bit-identically with zero physical I/O
  or wall-clock calls (`C1`, `P6`, `P7`, `P13`).

---

## 5. Defaults-Not-Conflations & Minimal-Floor Audit Tables

### 5.1 Identifier, Record, & Mechanism Separation Audit (`DESIGN-PITFALLS-CLEANROOM §1.1–1.3`)

| Construct / Identifier | Single Job (What Reads It & To Decide What) | Explicitly Distinct From | Lifecycle | Cardinality & Day-1 Default |
| :--- | :--- | :--- | :--- | :--- |
| `PrincipalId` | Immutable accountability identity root traced on every log act (`P6`). | `SignInWaySpec`, `PrincipalAuthBinding`, `LayerId`, `DelegationLink`. | Permanent / immutable once enrolled. | $1$ per human, group root, or custodian; default `OpenSelfEnrollment` (`P10`). |
| `SignInWaySpec` | In-land verifier spec over Floor crypto/I/O primitives extracting `(VerifierDigest, IssuerAnchor, SubjectClaim)` (`P7`). | `PrincipalId` and `PrincipalAuthBinding` (cannot claim a `PrincipalId`). | Mutable catalog bindings in `:base`/layers; immutable per digest. | Many specs in `:base`; extensible post-genesis (`P3`). |
| `PrincipalAuthBinding`, `VerifierRef`, & `pk_eph` | Self-owned authorization set (+ `PrincipalRecoveryKey` & `prinNonce`) using dedicated `VerifierRef := PinVerifierDigest \| TrackVerifierSym`; `pk_eph` + verified `extProof` binds 2-phase login (`P7`). | `:base` `SignInWaySpec` catalog, layer-edge `DepEdgeMode`, and `RootRecoveryAnchor(L)`. | Mutable **only** by `PrincipalId` (`prinNonce` prevents replay); `pk_eph` ephemeral with TTL. | $1..m$ bindings per principal; defaults to `PinVerifierDigest(d_ver)`. |
| `RootRecoveryAnchor(L)` & `recoveryEpoch(L)` | Accountable bootstrap-key anchor (+ monotonic `recoveryEpoch(L)`) authorizing stewardship & functional policy/overlay repair strictly across $\Sigma(L)$ (`P30`). | Cross-layer superuser, `PrincipalAuthBinding`, or magic `:system` oracle. | `recoveryEpoch(L)` incremented on **every** `ScopeRecoveryAuth(L)` step; rotatable only via non-empty successor signature. | Invariant non-empty set ($\ge 1$) per independent layer $L$. |
| `DelegationLink` (`scopeCapMap`) & `AgentKeySig` | Authenticated agent key/nonce + multi-scope attenuated edge `(delegator -> delegatee, ScopeId -> CapMask, persistence, triggersUsed, leaseExpiry)` (`P8`). | `PrincipalId`, `InvocationCapHandle`, and data writes. | `triggersUsed` incremented per act (defensive `RevokeDelegation` by direct delegator exempt!). | Arbitrary chain depth $m$; `Persistence` parameterized (`P28`). |
| `InvocationCapHandle` & `taintedBy` | Per-call capability limit + non-public read taint set passed into one artifact invocation (`P11`). | Ambient caller authority (zero ambient rights). | Ephemeral per invocation; `taintedBy` grows monotonically before lookup. | $1$ per call; defaults to pure confined `{ ReadData(inputs) }` (`P12`). |
| `LogId` | Explicit home append-only persistence & stream-local fold unit for every event (`C1`, `C3`, `P6`, `P9`). | `ScopeId` (per-scope ACL/epoch/digest unit) and `LayerId`. | Append-only immutable prefix forever. | Boundary stream $\ell_{\text{bnd}}$, principal streams, and layer streams. |
| `ScopeId` & `scopeEpoch(σ)` | Per-scope ACL/admin policy, `Visibility`, `StoredDigests(σ)`, `grantEpoch`, and separated private vs. export vs. ask overlays (`P9`–`P11`, `P29`). | `LogId` and `LayerId` ($\sigma_L^{\text{priv}} \neq \sigma_L^{\text{exp}} \neq \sigma_L^{\text{ask}}$). | Mutable per-scope policy & monotonic per-scope `scopeEpoch`. | Default per layer: `OwnerOnly` private, export, and `SubmitterAndTargetStewards` ask scopes. |
| `LayerId` & Scope Overlay Cell | Read-time composition context mapping keys in $\sigma_L^{\text{priv}}$ / $\sigma_L^{\text{exp}}$ to `(LocalValue(d) \| Suppress \| Inherit, writeEpoch)` + ordered deps (`P15`, `P17`). | `ArtifactDigest` and `LogId`. | Updated via `Bind`, `Suppress`, `Unoverride`. | Arbitrary $N$ layers, $K$-deep graph; unbound keys default to `Inherit` (`P18`). |
| `DepEdgeMode` & `ChannelCursor` | Dedicated layer-edge rule `PinSnap(t_0 <= scopeEpoch) \| PinKeyDigest(k_0, d_0) \| Track(ch)` + export-stream channel cursors (`P16`). | Single-verifier `VerifierRef` (`P7`), separate frozen/live layer kinds, and future pins. | Folded on `homeLog_Σ(σ_L^exp)` (advancing `scopeEpoch(σ_L^exp)` on `SetDeps`/`PublishChannel`). | `:head` automatic; edges default to `Track(:head)`. |
| `ArtifactDigest` | Content-addressed payload + capability/dependency manifest, scoped via `StoredDigests(σ)` (`P11`, `P26`). | Mutable overlay symbol names and unscoped global stores. | Immutable content value; re-anchored into target scope on promotion. | Many digests over time; readable only via `CanReadDigest` (`P11`). |
| `FloorPrimitiveManifest` | Read-only catalog $\mathcal{F}_{\text{deployed}}$ of deployed Clojure Floor primitives (`P14`). | In-land `:base` tool catalog. | Fixed per Floor Clojure deployment epoch. | $1$ manifest per Floor deployment epoch. |
| `InboundAskRecord` | Submitter-stamped `(target, rootSubmitter, askId, R_ask, payload)` across direct submit & $K$-deep `ForwardInboundAsk` (`P21`, `P22`). | `TriageReplyRecord` and target data writes. | Owned/clarified solely by `rootSubmitter`; admission-gated by Floor-measured quota. | Admission cap `max_open_asks_per_principal` (default `16`, `P23`). |
| `TriageReplyRecord` & `TriageWitness` | Steward classification (`Bucket 1 \| 2 \| 3`), Floor-checked witness, open `subTag`, and submitter-readable pointers (`P24`, `P25`, `P28`). | Unverified text labels or pointers into `OwnerOnly` private scopes. | Appended by `TriageReply(target)` holders; witness checked at commit. | $1..k$ witnessed events per ask; extensible `subTag` (`P28`). |
| `AutomatedFuel` (`E_fuel : Nat`) | Unified finite non-self-mintable `Nat` budget across reactive turns, delegated agent acts, and artifact micro-ops (`P27`). | Delegation `Persistence` and `InboundAskQuota`. | Decremented strictly on every non-human step; minted **only** by human acts. | Finite `Nat` pool; default `CascadeSteps(8)` (`P28`). |

### 5.2 Irreducible Floor vs. Mutable In-Land Data Falsification Audit (`DESIGN-PITFALLS-CLEANROOM §1.5`)

| Irreducible Floor Gate / Mechanism | Grounding Axioms | Concrete Failure If Moved Into Mutable `:base` Data | What Remains Mutable In-Land Data (With Day-1 Default) |
| :--- | :--- | :--- | :--- |
| Explicit home `LogId` fold & sealed Floor External I/O / Clock Seam | `C1`, `P6`, `P13` | Ambient I/O or homeless global mutations break stream-local replay (`C1`), or users forge auth/ingest observations (`H12`). | All ingestor pipelines, parsers, retry logic, and endpoint configs (`P1`, `P3`). |
| Bootstrap verifier, self-sovereign `PrincipalAuthBinding`, & `pk_eph` + TTL 2-phase auth | `C2`, `P7` | Rogue `:base` maintainer maps external login to `u_i`, hijacks `u_i`'s post-attestation login, or DoS-wedges `u_i`'s pending logins (`H3`). | All `SignInWaySpec` definitions, external IdP protocols, and `EnrollmentPolicy` (`P3`, `P10`). |
| Non-empty layer-scoped `RootRecoveryAnchor(L)` with $\Sigma(L)$ functional repair | `C2`, `P30` | Broken `:base` verifiers + wiped ACLs + expired sessions permanently brick `:base` (`ExtClaim`-only stewards cannot repair `:base`, `H2`), or unscoped recovery snoops $L_{ui}$ (`H2`, `H3`). | Day-to-day maintainer rosters, scope admin sets, and delegation policies (`P3`, `P4`). |
| Scoped `CanReadDigest`, zero-ambient `InvocationCapHandle`, taint-first total ops, & `Declassify` | `P11` | Attacker steals private `d_sec` by hash (`H6A`), or `T_trojan` leaks secrets directly or via 1-bit missing-key/div-zero aborts or escalates ACLs (`H4`). | Artifact logic, declared manifests, and caller-chosen `CapMask` (default: pure confined, `P12`). |
| Multi-scope delegation attenuation, `triggersUsed` increment, & per-scope watermark/revocation gate | `P8`, `P29` | `MaxTriggers(k)` acts infinitely (`H11`), revoked sub-agent $A_3$ acts mid-flight (`H11`), or new grantee reads pre-grant secrets via `PinSnapshot(0)` (`H8`). | `scopeCapMap` assignments, `Persistence`, `leaseExpiry`, and `GrantHistoryMode` (`P8`, `P28`, `P29`). |
| Separated private/export/ask `ScopeId`s, start-layer visibility gate, & Floor-sized admission quota | `P9`, `P15`, `P22` | Private working overrides leak to export readers (`H7`), strangers probe `OwnerOnly` start layers (`H10`), or fake-size spam starves peers (`H5`). | `Visibility` choices, `SubmitAsk` grants, and mutable quota numbers (`16` default, `P10`, `P23`). |
| Cycle-cutting visited-set traversal & validated `PinSnapshot(t_0 <= headEpoch)` | `C1`, `C3`, `P15`, `P16` | Concurrent cycles hang reads (`H10`), or clamped future `PinSnapshot(999999)` silently mutates as `:head` grows (`H7`). | $K$-deep dependency graph, channel cursors (`PublishChannel`), `Pin`/`Track` choices, and overlays (`P15`–`P18`). |
| `FloorPrimitiveManifest`, root-provenance forwarding, & witnessed 3-bucket triage | `P14`, `P21`, `P25` | Triage agent fakes Bucket 3 on in-land work, fabricates unrequested primitives on forwarded asks, or returns unreadable `OwnerOnly` Bucket-1/2 pointers (`H9`). | Open `subTag` vocabulary, Bucket-2 build scheduling, guides, and grant policies (`P24`, `P28`). |
| `ApprovedArtifactDigest` match, `VisSubsumes` closure, & target digest re-anchoring | `P26` | Mid-review TOCTOU code swap, dangling private dependency, or post-promotion breakage when contributor narrows source layer to `OwnerOnly` (`H6`). | `approvalQuorum : Nat` (`0, 1, k`; default `1`) and `requiredChecks` (`P28`). |
| Unified non-human `Nat` fuel decrement, single-use `evId`, & watch taint gate | `P27` | Infinite ping-pong (`LblReactive`), infinite micro-op / zero-fuel agent loops, `ClockTick` fuel minting, duplicate `evId` firing, or cross-chain watch exfiltration (`H8`). | Human fuel allocations, `CascadeSteps(k)` (`0, 1, 8`), and watch subscriptions (`P20`, `P28`). |

---

## 6. Empirical Semantic Cut (`E1..E3`) & Formal Encapsulation Boundary

To keep the downstream mathematical generalization (`03`) and Lean 4 proofs
(`04`) 100% honest without pretending formal transitions decide physical-world
semantics, three empirical cuts are isolated and encapsulated at the Floor
boundary:

1. **`E1` · Open-World Human Prose Intent $\to$ Formal Requirement Signature `R_ask`**
   - *Empirical Cut:* Whether an open-ended natural-language prompt (*"I want to
     import PDFs..."*, `A2`) semantically corresponds to formal primitive set
     $R_{\text{ask}}$ is an empirical human/agent interpretation step.
   - *Formal Safety Encapsulation:* `R_ask` is stamped exclusively by the root
     submitter (`SubmitAsk` / submitter-countersigned `ClarifyAsk`) and
     preserved immutably across `ForwardInboundAsk` (`P21`, `P22`, `P25`). Thus
     no lazy or hostile triage agent can unilaterally alter `R_ask` to fabricate
     a Bucket-3 Floor obstruction (`H9`).

2. **`E2` · Pre-Attestation External Physical Truth & Cryptographic Key Custody**
   - *Empirical Cut:* Physical truthfulness of external remote servers/files
     prior to Floor observation, real-world Sybil identity proofing behind an
     external IdP, and physical human custody of private keys (`sk_boot`,
     `sk_rec`, `sk_eph`) reside in the physical world outside the log.
   - *Formal Safety Encapsulation:* Modeled via unforgeable Dolev-Yao signature
     verification, Floor-only `AttestedExternalObservation` & `ClockTick`
     sealing (`C1`, `P13`), self-sovereign `PrincipalAuthBinding` + `pk_eph`
     2-phase binding (`P7`), and layer-isolated `RootRecoveryAnchor(L)` (`P30`).

3. **`E3` · Domain Utility of Pure Outputs & Out-of-Scope Spatial UI Ergonomics**
   - *Empirical Cut:* Whether a confined tool's pure return value is useful for
     a user's domain task — as well as Softland's broader spatial UI, renderer,
     and trail ergonomics excluded by `01-SEED-PROSE.md` preamble and `A3` — is
     orthogonal to store/permission/protocol soundness.
   - *Formal Safety Encapsulation:* Total confined execution (`P11`), open
     domain-agnostic payloads (`P2`, `P5`), digest-pinned review (`P26`), and
     reversible local overrides/pins (`P16`, `P17`) prevent faulty outputs from
     violating confidentiality, integrity, quiescence, or non-corner-painting
     extensibility.
