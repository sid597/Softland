rev: 5
depends_on_rev: 1

# 02 — Clean-Room Prose Axioms, Tensions, & Hostile Stories

This canonical manifest extracts Softland's closed shared-ground (`:base`),
code-as-data execution, access-control, dependency evolution, and bidirectional
cross-layer communication machinery strictly from the three clean-room inputs
(`00-CONSTITUTION-AND-PIPELINE.md`, `01-SEED-PROSE.md`, and
`DESIGN-PITFALLS-CLEANROOM.md`), carrying zero legacy codebase weight (`0.0`).

`rev: 5` establishes the canonical prose axioms (`P1–P44`), pure-prose tensions
(`T1–T9`), concrete hostile/edge test stories (`H1–H12`), Minimal-Floor &
Separation Audit tables, and the Empirical Semantic Cut (`§6`), incorporating
every upward security, soundness, arithmetic-reachability, design-pitfall, and
Gate G1 red-team refinement (shared-readable triage view traversal, `ForwardAsk`
authority/quota/non-widening visibility, cumulative `ClarifyAsk` caps,
channel-bound Floor obstructions, admitted-only vouching, per-stream `GrantCut`,
exact one-shot `(sym, rev)` promotion & non-bypassable `PromoGov`, uniform
`adminLoginMethods`, watch-agent ownership, and per-scope `FuelBudget`).

Tag discipline:
- **`LOCKED-SID`** — directly grounded in Sid's verbatim statements in Section A
  (`A1–A3`) of `01-SEED-PROSE.md` and Constitutional Invariants (`C1–C3`).
- **`SEED-PROPOSED`** — directly grounded in Section B (`S1–S4`) of
  `01-SEED-PROSE.md` (planning scope seeds that Sid may turn).
- **`DERIVED-DEFAULT`** — job separations, parameterized spectrums, and mutable
  day-1 defaults derived from `C1–C3` and `DESIGN-PITFALLS-CLEANROOM.md` §1
  (never attributed to Sid as `LOCKED-SID`).

---

## 1. Constitutional Invariants (`C1–C3`, Weight `1.0`)

- **C1 · Append-Only Log Is Truth (Including External I/O Replay Determinism):**
  Every state transition enters an append-only event log. Present materialized
  state (including derived views, queries, and indices) at any log prefix is a
  100% pure deterministic function of that log prefix (plus immutable genesis
  Floor configuration), with zero hidden mutable truth outside the log. Any
  observation of the external physical world (ingested bytes, external identity
  verification outcomes, external compute results, physical clock/expiry ticks)
  enters state materialization **exclusively** as an immutable, Floor-attested
  observation event appended to a log, so cold replay reproduces bit-identical
  materialized state without re-executing physical I/O or consulting external
  clocks.
- **C2 · Spectrum + One Mutable Default (Minimal Irreducible Floor):**
  Whenever different users, groups, layers, or tools could legitimately choose
  different policies, bounds, or modes, the choice belongs to them as mutable
  data inside Softland, parameterized over a uniform value domain with one
  explicit day-1 default. The deploy-time **Floor** (code outside Softland's
  mutable data) enforces **only** (a) what must hold even when every user,
  delegated agent, submitted fact, and stored code-as-data artifact is faulty
  or actively hostile, and (b) the minimal bootstrap machinery required before a
  first in-land fact can be authenticated, written, or read.
- **C3 · Independent Layers Have No Global Synchronous Lock:**
  Distinct layers (and independent streams/scopes) append events to their own
  logs and propagate cross-layer asks, replies, promotions, revocations, and
  reactive watch notifications concurrently and asynchronously, without any
  single global multi-layer synchronous lock or atomic cross-layer transaction.
  Safety (cycle-safe reads, permission isolation, revocation enforcement,
  TOCTOU-free promotion) and liveness (finite reactive quiescence, recovery)
  must hold under arbitrary concurrent interleavings across independent layers.

---

## 2. Separated Jobs & Parameterized Spectrums Summary (`DESIGN-PITFALLS` §1)

### 2.1 Separated Independent Jobs (Zero Overloaded Identifiers)
1. **Substrate Floor vs. Per-Scope Stewardship (`P8`):** Deploy-time immutable
   Floor mechanism (zero post-genesis magic `:system` bypass) vs. uniform
   per-scope mutable stewardship roster `A_adm(scope)` (generalized across
   `:base` and every independent scope).
2. **Four Disjoint Identity/Authority Kinds (`P9`):** `HumanId` (accountable
   human root), `AgentId` (zero ambient rights; acts only under a delegation
   chain rooted in a `HumanId`), `ScopeId` (authority/visibility boundary), and
   `RecoveryAnchor` (split strictly into per-scope `ScopeRecoveryAnchor`
   `R_scope` vs. per-human `PrincipalRecoveryAnchor` `R_human`).
3. **Four Disjoint Layer Container Handles (`P9`):** `StreamId` (append-only
   write-ordering log), `ScopeId` (access-control & visibility boundary),
   `ViewId` (read-time dependency overlay composition), and `ChanId` (separated
   inbound ask/RFC channel), all requiring strictly fresh unused IDs on creation.
4. **Immutable Provenance vs. Mutable Binding (`P10`):** Content-addressed
   revisions (`RevId`), events, asks, replies, approvals, and triage records are
   immutable; human names, dependency lists, local overlays, channel cursors,
   and active permissions are mutable bindings derived at read time (`C1`).
5. **Code Origin vs. Invocation Capability Handle (`P21`):** Where code-as-data
   is authored/stored confers zero ambient rights; execution enforces strictly
   the explicit `InvocationCapHandle` intersected with caller's live rights plus
   Floor-tracked scope taint and explicit `Declassify`.
6. **Three-Tier Authentication Separation (`P18–P19`):** Mutable `:base`
   `SignInWaySpec` catalog descriptors (over deployed Floor verification
   primitives) vs. Floor-isolated per-human `PrincipalAuthBinding` (pinning an
   immutable descriptor snapshot at bind time) vs. Floor-verified recovery
   anchors (`R_scope` strictly scope-restricted; `R_human` strictly self-scoped).

### 2.2 Uniform Parameterized Spectrums & Day-1 Mutable Defaults (Zero False Binaries)
1. **Dependency edge binding (`P13`):** `pin(cursor)` | `track(channel)` —
   default: `track(:base/stable)`.
2. **Per-symbol local overlay (`P14–P15`):** `inherit` | `override(rev)` |
   `suppress` — default: `inherit`.
3. **Scope & ask visibility (`P23`):** `private(owner)` | `bilateral(p1, p2)` |
   `group(G)` | `public` — defaults: personal scopes `private`, `:base` exports
   `public`, inbound asks `bilateral(requester, target-stewards)`.
4. **Read-grant history cut (`P24`):** Per-stream `GrantCut : StreamId ⇀ Nat`
   (`0` full history vs. per-stream snapshot cursors `grantSeq(s)` forward-only,
   keeping `ScopeId` and `StreamId` un-conflated) — default: forward-only
   per-stream cursors for bilateral/watch grants; `0` optional for shared group
   membership.
5. **Principal enrollment admission (`P20`):** `open` | `vouched-invite` |
   `steward-approved` (paired with initial untrusted ask quota, including `0`) —
   default: steward-configurable admission policy with bounded per-sender quotas.
6. **Inbound ask per-sender quota (`P30`):** `0` (closed) | finite $q \in \mathbb{N}$
   per sender per channel | trust-tiered (all $\le$ Floor per-sender caps
   $(Q_{\text{cap}}, M_{\text{pay}})$) — default: finite $q_{\text{default}}$
   for admitted principals.
7. **Promotion governance (`P36`):** uniform tuple `(minApprovals : Nat,
   requiredChecks : Set PredId)` (unifying direct-commit `(0, ∅)`,
   single-steward `(1, ∅)`, $m$-of-$n$ quorum `(m, ∅)`, and gated checks) —
   defaults: personal `(0, ∅)`, `:base`/groups `(1, ∅)`.
8. **Watch delivery mode (`P33`):** `pull-only` | `notify-on-change` |
   `auto-react(agent)` — default: `notify-on-change`.
9. **External-effect invocation grant (`P38`):** subset of Floor manifest
   $\Pi_{\text{io}}$ (`pure-only` $\emptyset$ up to caller-scoped allowlist) —
   default: `pure-only` ($\emptyset$).
10. **Delegation lifespan (`P42`):** `bounded(n : Nat)` | `standing` (unifying
    single-act approval as `bounded(1)`), orthogonal to fuel — default: narrow
    scope-bounded revocable `standing` for layer-holding steward agents.
11. **Per-trigger automated reaction fuel budget (`P44`):** finite
    $B \in \{0 \dots B_{\text{floor-max}}\}$ (`0` = manual-only / zero
    automated chaining, `1` = single automated turn, `k` = bounded cascade;
    strictly finite, never $\infty$) — default: finite $B_{\text{default}} > 0$
    (e.g., `8`).

---

## 3. Canonical Atomic Product Statements (`P1–P44`)

### I. Shared Ground, Code-as-Data, & Post-Genesis Extensibility

- **P1** `[LOCKED-SID | A1, C1]` — **Shared Ground (`:base`) Kept as Data.**
  Softland provides a shared ground (`:base`) holding baseline ingestors,
  converters, tools, sign-in ways, searchable schemas/views, guides, and
  defaults, kept predominantly as mutable data and code-as-data inside
  Softland's append-only logs rather than hardcoded in external deployments.
- **P2** `[LOCKED-SID | A1, A3]` — **Asymmetric Stewardship & Open $N$-User Building.**
  A designated subset of accountable humans and their delegated agents maintain
  `:base`, while arbitrarily many ($N$) other users and groups stand on `:base`
  and build their own layers on top without holding write authority over `:base`.
- **P3** `[LOCKED-SID | A1]` — **Open-Ended In-Land Authoring.**
  Users can build arbitrary domain tools, converters, schemas, queries/views,
  and workflows inside Softland ("anything"), not confined to a closed catalog
  baked in at first deployment.
- **P4** `[LOCKED-SID | A1, C1]` — **Unified Code-as-Data Storage.**
  Both executable tool definitions (content-addressed code-as-data payloads) and
  the data artifacts produced or consumed by running those tools are stored as
  data in Softland's append-only logs (`C1`).
- **P5** `[LOCKED-SID | A1, C2]` — **Post-Genesis Extensibility Without External Redeployment.**
  Once genesis (first deployment) completes, authorized humans (and permitted
  agents) can extend the live system solely via in-land log commits — adding
  maintainers, adding new sign-in method descriptors (composed over deployed
  Floor verification primitives), defining new indexed/searchable schemas and
  derived views, updating mutable layer resource/quota limits within Floor caps,
  and publishing new shared tools — requiring zero outside code redeployment
  whenever the needed Floor primitives already exist.
- **P6** `[LOCKED-SID | A1]` — **Stability of Shared Ground Under Evolution.**
  Because `:base` and other shared layers evolve continuously as mutable
  code-as-data under their stewards, upstream changes must preserve downstream
  stability rather than silently corrupting or breaking dependent layers.
- **P7** `[LOCKED-SID | A3, C2]` — **Closed Core, Non-Constraining Floor, & Zero Legacy Carryover.**
  This core machinery is closed and verifiable without modeling Softland's
  broader spatial UI, renderer, trails, or domain applications, yet no Floor
  commitment may prevent building those richer mediums as data on top, and no
  ungrounded historical decisions may be carried into the specification.

### II. Separated Core Jobs, Arbitrary $K$-Deep Dependency Graph, & Evolution Mechanics

- **P8** `[DERIVED-DEFAULT | C2, A1, A2]` — **Substrate Floor vs. Uniform Per-Scope Stewardship Split.**
  The deploy-time Substrate Floor (immutable enforcement kernel with zero
  post-genesis omniscient `:system` bypass) is strictly distinct from mutable
  stewardship rosters `A_adm(scope)` (generalized uniformly across `:base` and
  every independent scope rather than special-casing `:base`). Stewards and
  their delegated agents remain bound by the exact same Floor isolation rules
  as every other principal.
  *Day-1 default:* genesis seeds initial `:base` human steward(s) in
  `A_adm(:base)` and a non-empty `:base` Floor recovery anchor (`P19`).
- **P9** `[DERIVED-DEFAULT | C2, A2, A3, S1]` — **Disjoint Principal Kinds & Separated Layer Containers With Fresh IDs.**
  Four principal/authority kinds (`HumanId`, `AgentId`, `ScopeId`,
  `RecoveryAnchor`) and four container jobs (`StreamId` write-ordering log,
  `ScopeId` access/visibility boundary, `ViewId` read-time dependency overlay,
  `ChanId` inbound ask channel) have strictly distinct identities and
  lifecycles. Creating a new layer/bundle allocates strictly fresh unused IDs so
  no attacker can collide with existing scopes or streams.
  *Day-1 default:* each personal/group bundle initializes 1 write log, 1 view
  stack standing on `:base`, a private working scope (plus optional export
  scope), and 1 inbound ask channel.
- **P10** `[DERIVED-DEFAULT | C2, C1, A1, S1]` — **Immutable Provenance vs. Mutable Binding Split.**
  Written events, artifact revisions (`RevId`), asks, replies, review approvals,
  and triage records carry immutable content-and-provenance identities;
  human-facing names, dependency edge lists, local overlays, published channel
  cursors, and active permission policies are mutable bindings derived
  deterministically at read time by folding the log (`C1`).
- **P11** `[SEED-PROPOSED | S2, A2, A3]` — **Arbitrary $K$-Deep Dependency Graph & Uniform Edge Composition.**
  Layers are not hardcoded to a two-level star (`:base` + user): any layer may
  declare an ordered list of upstream dependency layers standing transitively on
  `:base` to arbitrary depth $K$, with self-knowledge, downward asks, witnessed
  triage, upward watches/replies, local overlays, and promotion composing
  uniformly across every dependency edge.
- **P12** `[SEED-PROPOSED | S2, C3]` — **Lock-Free Concurrent Dependency Edits & Cycle-Safe Read Resolution.**
  Under `C3`, independent layer owners commit dependency updates locally without
  acquiring global locks, so concurrent edits may introduce directed cycles.
  Read-time resolution from any starting view is a total, terminating,
  deterministic pure function tracking a `visited` set that cuts any back-edge
  $V_u \to V_v$ ($V_v \in \text{visited}$), continues remaining non-cyclic
  branches in $\le |\text{Views}|$ hops, cleanly skips/reports unauthorized
  upstream edges without leaking data or crashing, and surfaces deterministic
  `CycleDiagnostic` entries in self-knowledge queries.
- **P13** `[DERIVED-DEFAULT | C2, A1, S2, C1]` — **Parameterized Edge Binding (`pin` vs. `track`) & Accurate 1-Hop vs. Transitive Pin Semantics.**
  Every dependency edge is parameterized over one binding value:
  `pin(cursor)` (resolving the directly pinned upstream stream at immutable
  prefix `cursor ≤ |stream|`) vs. `track(channel)` (resolving a published
  channel whose cursor is Floor-clamped at publish time to `k ≤ |stream|`, never
  pointing into an uncommitted future).
  *Exact stability scope:* `pin(cursor)` guarantees invariance under all
  subsequent appends to the directly pinned stream `s_u` (and for any symbol
  directly bound in `s_u` at $\le \text{cursor}$); if `s_u` at `cursor` itself
  holds a live `track` edge to an upstream `s_w`, symbols inherited *through*
  `s_u` from `s_w` follow `s_u`'s declared `track` edge, and full multi-hop
  invariance holds whenever transitive edges along the resolution path are also
  pinned.
  *Day-1 default:* general layer edges default to `track(:base/stable)`.
- **P14** `[SEED-PROPOSED | S2, C1, C2]` — **Three-State Local Overlay (`override | suppress | inherit`) & Clean Un-Override.**
  A layer's local symbol overlay distinguishes three materialized states per
  key:
  1. `override(rev)`: local definition or local shadow of an upstream symbol;
  2. `suppress`: explicit local hiding so the symbol resolves to unbound in this
     layer despite existing upstream;
  3. `inherit`: absence of local override, causing read-time resolution to fall
     through to ordered upstream dependencies.
  Appending `Unoverride(sym)` transitions `sym` back to `inherit` (never
  conflated with `suppress`), immediately restoring live (`track`) or snapshot
  (`pin`) upstream fall-through while leaving suppressed keys hidden (`H7`).
- **P15** `[DERIVED-DEFAULT | C2, P14]` — **Default `inherit` Fall-Through on Unbound Overlay Keys.**
  Every key not explicitly set to `override(rev)` or `suppress` in a layer's
  local overlay defaults to `inherit` at read time.

### III. Principals, Authentication, Access Control, & Confined Code-as-Data

- **P16** `[LOCKED-SID | A1, A3]` — **Explicit Data-Defined Permissions & Minimal Floor Enforcement.**
  What humans, groups, delegated agents, and tool invocations may read, write,
  ask, watch, execute, promote, or administer is explicitly defined as
  inspectable permission data inside Softland, backed by a minimal Floor
  enforcing access boundaries unconditionally.
- **P17** `[SEED-PROPOSED | S1, A3]` — **Multi-User ($N$-User) Private Scope & Derived-Query Isolation.**
  Among $N$ peer users standing on `:base` (and optional intermediate group
  layers), each user's private scope facts are strictly unreadable and
  unwritable — directly or through any derived query, searchable index, view
  resolution (`resolveView`), inventory (`exportInventory`), or `pin` traversal
  — by other users, other users' agents, or `:base` stewards unless explicitly
  authorized by that scope's authority.
- **P18** `[SEED-PROPOSED | S1, A1, C2]` — **Three-Tier Auth Separation & Immutable Descriptor Snapshot Pinning.**
  Authentication strictly separates:
  1. `SignInWaySpec` catalog entries stored in mutable `:base` data (composed
     over deployed Floor verification primitives $\Pi_{\text{ver}}$) that extract
     external assertions `(verifierSnapshot, issuerAnchor, subjectClaim)`
     without unilaterally asserting a `HumanId`;
  2. Floor-isolated per-human `PrincipalAuthBinding` mutable **exclusively** by
     that `HumanId` (or its personal recovery anchor `R_human`), which **pins an
     immutable snapshot** of the approved verifier descriptor `(ν, cfg)` at bind
     time — never dereferencing a mutable `:base` catalog name at login;
  3. Floor bootstrap cryptographic verification.
  Any configured scope admin-login restriction (`adminLoginMethods`) is
  enforced uniformly across **all** acts exercising or delegating
  admin/steward/`ManagePolicy` authority on that scope — including `InvokeTool`
  and `GrantDelegation`, not only direct `UpdatePolicy` (`H2`).
  Consequently, `:base` stewards can publish new sign-in ways post-genesis
  (`P5`), yet mutating `:base` sign-in data can **never** hijack an existing
  `HumanId` or impersonate User $i$ (`H3`).
- **P19** `[SEED-PROPOSED | S1, C2, A1]` — **Guaranteed Scoped Non-Lockout Recovery & Anti-Hijack Separation.**
  Recovery anchors are strictly split by job and generalized uniformly across
  scopes (not hardcoded solely to `:base`):
  1. **Per-Scope Recovery Anchor (`R_scope`):** Non-empty for `:base` (and
     optional or non-empty per independent scope, rotatable only via a
     Floor-verified non-empty successor possession witness). From **every**
     reachable state (including arbitrary buggy `:base` sign-in/policy edits,
     empty `A_adm(:base)`, attempted deletion of in-land recovery data, and
     expiry of all active sessions), a finite Floor-verified trace using
     `R_scope` restores stewardship and valid sign-in/policy state on `scope`
     without external redeployment. **Anti-hijack invariant:** `RecoverScope` /
     `RecoverRoot` mutates **only** that single scope (`scopeRestriction = some
     scope` enforced by the Floor on every operation) — it **never** issues a
     personal session as an existing `HumanId`, reads/writes any other scope
     (`scope' ≠ scope`), or modifies any human's `PrincipalAuthBinding` (`H2`,
     `H3`). Restoring live stewardship when no steward can log in works by
     reinstating a steward in `A_adm(scope)` or enrolling a fresh unused
     `HumanId` and granting it stewardship on `scope`.
  2. **Per-Human Recovery Anchor (`R_human`):** Floor-verified personal recovery
     credential bound exclusively to `HumanId` $p$; `RecoverPrincipal(p,
     proof_Rp, newBind)` modifies **only** $p$'s own `PrincipalAuthBinding`
     (never another human's binding or another scope's stewardship).
- **P20** `[DERIVED-DEFAULT | C2, S1, A1]` — **Parameterized Principal Enrollment Admission Spectrum.**
  Creating a new `HumanId` (`EnrollPrincipal`, strictly requiring a fresh unused
  ID) is governed by a mutable enrollment admission policy (`open` |
  `vouched-invite` | `steward-approved`) paired with default inbound-ask quotas
  for newly enrolled/untrusted principals (including `0` when vouching is
  required), preventing unauthenticated Sybil quota-bypass floods (`H5`) without
  hardcoding closed enrollment in the Floor. Under `vouched-invite`, **only**
  already-admitted or steward principals (holding positive standing / trusted
  admission — never an unvouched zero-quota principal) may vouch for another
  principal, blocking zero-quota Sybil vouch chains; under `steward-approved`,
  peer vouches are strictly ignored.
  *Day-1 default:* steward-configurable admission policy (with real-world human
  Sybil identity proofing explicitly assigned to the Empirical Semantic Cut,
  `§6`).
- **P21** `[SEED-PROPOSED | S1, A1]` — **Adversarial Capability-Scoped Execution, Disjoint Rights, & Scope-Taint `Declassify` Gate.**
  Every code-as-data artifact is identified by an immutable `RevId` with a
  declared capability manifest. Executing code-as-data grants **zero** ambient
  authority of the caller or the artifact's author, enforcing strictly the
  explicit `InvocationCapHandle` intersected with the caller's live effective
  authority across strictly disjoint capability dimensions:
  `ReadData(slices)`, `WriteData(targets)`, `EmitAsk(chans, maxVis)`,
  `InvokeExternalIO(prims, targetStream)`, `Declassify(srcScope -> dst)`,
  `DelegateAuthority(scopes)`, and `ManagePolicy(scopes)`.
  - Holding `WriteData(S)` **never** permits `ManagePolicy` (`updatePolicy` /
    `grantAccess`) or `DelegateAuthority` on $S$ (`H4` Step 5).
  - `EmitAsk` explicitly bounds maximum allowed ask visibility (default
    `bilateral`), blocking untrusted tools from broadcasting private reads into
    `public` asks.
  - Floor-tracked **per-value scope taint** prevents any value derived from a
    non-public source scope $S_{\text{src}}$ from flowing to any destination
    outside $S_{\text{src}}$ (another scope's write stream, an ask channel, or
    an external-I/O seam call) unless `InvocationCapHandle` carries an explicit
    owner-authorized `Declassify(S_src -> dst)` capability (`H4`).
- **P22** `[DERIVED-DEFAULT | C2, P21]` — **Default Pure Confined Tool Execution.**
  Day-1 execution of stored tools, queries, and converters defaults to pure
  confined evaluation (`ReadData` on explicit caller-selected input slices $\to$
  return value or write confined to a single caller-owned destination scope),
  granting zero `EmitAsk`, `InvokeExternalIO`, `Declassify`,
  `DelegateAuthority`, or `ManagePolicy`.
- **P23** `[DERIVED-DEFAULT | C2, A1, A2, S1]` — **Parameterized Scope & Ask Visibility Spectrum.**
  Scope and ask read visibility share one mutable policy domain:
  `private(owner)` | `bilateral(p1, p2)` | `group(G)` | `public`.
  *Day-1 defaults:* personal working scopes `private(owner)`; `:base` catalog
  exports `public`; cross-layer asks `bilateral(requester, target-stewards)`.
- **P24** `[DERIVED-DEFAULT | C2, S1, C3]` — **Parameterized Per-Stream Read-Grant History Cut (`GrantCut`) Spectrum.**
  Keeping `ScopeId` and `StreamId` strictly un-conflated (`P9`), every explicit
  read/watch grant `(scope, principal)` carries a mutable **per-stream** history
  cut map `GrantCut : StreamId ⇀ Nat` (`0` for historical access vs. capturing
  each existing stream's current length `|stream|` at grant time for
  forward-only access, with cut `0` for streams created strictly after grant) —
  preventing a single scope-wide scalar cursor from leaking pre-grant secrets on
  longer secondary streams within a multi-stream scope. Revocation atomically
  removes the active grant; a later re-grant installs fresh per-stream cuts.
  **Every** read path — direct fact reads, derived queries/indices,
  `resolveView` local overlay bindings, `exportInventory`, `pin` traversals,
  and async watch deliveries — enforces BOTH active scope visibility/grant AND
  `writeSeq >= grantCut(stream)`.
  *Day-1 default:* forward-only per-stream cursors for bilateral/watch grants
  (blocking pre-grant secret leaks across single- and multi-stream scopes,
  `H8`); `0` optional for shared group membership.

### IV. Self-Knowledge, Bidirectional Cross-Layer Protocol, Witnessed 3-Boundary Triage, & Safe Promotion

- **P25** `[LOCKED-SID | A2, A3, C1]` — **Deterministic Layer Self-Knowledge & Export Inventory.**
  Each layer exposes a deterministic, permission-filtered (`P17`, `P24`)
  inventory of its reusable tools, converters, ingestors, schemas/indices,
  queries/views, guides, and visible upstream foundation (including
  `FloorPrimitiveManifest` and any `CycleDiagnostic`), answering what already
  exists to reuse and what exact foundation a builder stands on.
- **P26** `[LOCKED-SID | A2]` — **Decidable Answerability Clarity Signal.**
  Processing a capability question returns a clear, auditable signal
  distinguishing what the existing system answers directly, what can be built
  or granted in-land, and what genuinely requires external Floor deployment.
- **P27** `[SEED-PROPOSED | S3, A2]` — **Unforgeable Deployed Floor Primitive Manifest.**
  At every Floor deployment epoch, the Floor exposes an unforgeable, universally
  readable manifest $\mathcal{F}_{\text{deployed}} = \Pi_{\text{pure}} \uplus
  \Pi_{\text{ver}} \uplus \Pi_{\text{io}}$ enumerating every pure,
  verification, and external-I/O primitive deployed in Floor code.
- **P28** `[LOCKED-SID | A2, C1, C3]` — **Bidirectional Cross-Layer Communication Protocol (RFC / Git-Like).**
  Distinct layers communicate bidirectionally and auditably across dependency
  edges: asks, use cases, bug reports, feature requests, clarifications,
  discussions, and promotion RFCs flow downward, while concise replies, concrete
  reuse pointers (`"watch this view/state"`, query, tool, guide), triage records,
  and published changes flow back upward in the append-only logs (`C1`).
- **P29** `[SEED-PROPOSED | S1, A2]` — **Separated Read-Only-Safe Inbound Ask Channel, Immutable Forwarding, & Requester-Only Clarification.**
  Submitting asks, bug reports, or promotion proposals uses an append-only
  inbound channel strictly separated from target-layer state writes:
  1. *Floor-Stamped Integrity & Non-Spoofing:* The Floor stamps `requester` from
     the authenticated accountability root (`HumanId`); peers cannot read,
     overwrite, or delete another requester's private ask, and only target
     `TriageReply` holders may append official triage/reply records (`H5`).
  2. *Open-Status Gate:* Committing a triage decision requires `ask.status =
     Open`, preventing duplicate triage/escalation spam on already-triaged asks.
  3. *Authorized, Status-Gated, Non-Widening, Immutable `ForwardAsk`:*
     Forwarding an ask from `cSrc` to `cDst` down a $K$-deep dependency chain
     requires `orig.status = Open`, `cDst ≠ cSrc`, an **authorized forwarder**
     (steward or authorized delegated agent of `cSrc`'s target scope, or
     `orig.requester`), and **non-widening visibility** (`visLeq vis orig.vis`,
     so a confidential/bilateral ask can never be broadcast publicly); it
     preserves root `requester` and locks the requester's typed requirement set
     `req` (`R_ask`) immutable so intermediate stewards cannot tamper with
     `R_ask` to forge a fake Floor escalation (`H5`, `H9`, `H10`).
  4. *Requester-Only `ClarifyAsk`:* Multi-turn clarification or amendment of
     `R_ask` is authorized strictly for `ask.requester` (or requester's
     explicitly authorized agent), keeping every requirement change
     requester-countersigned.
- **P30** `[DERIVED-DEFAULT | C2, S1]` — **Strictly Per-Sender Parameterized Inbox Quotas With Floor Allocation Caps.**
  Target layers configure inbound admission and per-sender open-ask count and
  payload-size quotas as mutable data (`0` closed $\to$ finite $q$ $\to$
  trust-tiered limits), enforced **strictly per sender per channel** (so User
  $j$'s flood hits User $j$'s own cap and never starves User $i$ or User $k$,
  `H5`), bounded beneath by Floor per-sender ceilings $(Q_{\text{cap}},
  M_{\text{pay}})$, with payload size measured by the Floor directly from the
  actual stored payload (never trusting self-declared metadata). Specifically:
  (a) `ForwardAsk` charges the **forwarder's** per-sender quota on `cDst`
  (never charging or starving `orig.requester`'s quota on `cDst`), and (b)
  `ClarifyAsk` enforces the **cumulative** stored payload size of the ask
  (prior payload plus clarification payload $\le M_{\text{pay}}$), preventing
  unbounded payload growth on a single open ask (`H5`).
  *Day-1 default:* finite positive per-sender quota (e.g., `16` open asks) for
  admitted principals, mutable by target stewards up to Floor caps.
- **P31** `[LOCKED-SID | A2, S1, S3]` — **Dual-Output Witnessed 3-Boundary Triage & Unfakeable Floor Escalation.**
  Triaging an `Open` ask atomically commits both an auditable internal triage
  record and an auditable upward reply across exactly **three irreducible
  Floor-verified boundaries** (keeping in-land workflow taxonomy as mutable data
  subtags rather than Floor kinds):
  1. **`AnswerableNow(ptr)`:** Floor verifies `ptr` exists in target (or visible
     upstream foundation) and is readable at commit time by **both**
     `ask.requester` **and** the **triaging actor**; for view/symbol pointers
     (`.viewSymPtr`), resolution MUST traverse a **single jointly-readable
     path** where every traversed view/scope is readable by both the triaging
     actor and `ask.requester` at every hop (closing both direct and dual-walk
     private-view existence-probing side channels against `ask.requester`'s
     private scopes, `P17`, `H3`, `H9`).
  2. **`InLand(subTag, foundationPtrs, watchPtr)`:** Floor verifies
     $R_{\text{ask}} \subseteq \mathcal{F}_{\text{deployed}}$ and any cited
     `foundationPtrs` / `watchPtr` exist and are readable at commit time via
     the same jointly-readable check by **both** `ask.requester` **and** the
     **triaging actor**.
     Mutable `subTag` records in-land workflow disposition (day-1 default
     vocabulary: `requester-buildable` | `provider-build-inland` |
     `policy-blocked` | `discussion`).
  3. **`FloorEscalation(witness)`:** Floor accepts escalation to `Outside
     Softland Repo` **if and only if** `witness` exhibits either (a) a required
     primitive $p \in R_{\text{ask}}$ (from the immutable ask or
     requester-countersigned `ClarifyAsk`) with $p \notin
     \mathcal{F}_{\text{deployed}}$, OR (b) a Floor-emitted obstruction event
     guarded by an immutable Floor obstruction predicate over `req` (never an
     unguarded steward/oracle assertion) and cryptographically bound to the
     exact channel-scoped triple `(chanId, askId, req)` (preventing replay of
     obstructions across asks or across channels). Whenever $R_{\text{ask}}
     \subseteq \mathcal{F}_{\text{deployed}}$ and no Floor obstruction holds on
     `req`, `FloorEscalation` is refused (`H9`).
- **P32** `[SEED-PROPOSED | S1, C3, A2]` — **Async Watch Delivery, Watch-Agent Ownership, & Target-Authoritative Permission-Skew Non-Exposure.**
  Authorized watch handles (`"watch this view/state"`) and change notifications
  propagate asynchronously upward across independent layers (`C3`). Registering
  a watch (`registerWatch`) verifies caller read authority on the watched target
  AND, when attaching an automated agent (`auto-react(ag, delId)`), verifies
  caller authority over `(ag, delId)` (caller is the delegation's root human /
  grantor, or `ag` acting under `delId` itself), preventing cross-principal
  hijacking and bounded-use draining of another user's agent (`H8`, `H12`).
  Every read, outbound emission, and in-flight watch delivery is checked against
  the target scope's current authoritative visibility, active per-stream
  `GrantCut`, and unbroken delegation/revocation state — preventing pre-grant
  exposure, post-revocation exposure, and late delivery of in-flight pushes
  evaluated after revocation (`H8`).
- **P33** `[DERIVED-DEFAULT | C2, A2, S4]` — **Parameterized Watch Delivery Mode Spectrum.**
  Watch delivery is parameterized over `pull-only` | `notify-on-change` |
  `auto-react(agent)`.
  *Day-1 default:* `notify-on-change` (pull + async cursor notification;
  automated agent reaction opt-in).
- **P34** `[SEED-PROPOSED | S1, A2]` — **Content-Addressed, Exact-Symbol, One-Shot, Read-Checked Promotion.**
  Reviewing and promoting a bundle $B$ of `(targetSymbol, RevId)` pairs into a
  target scope `scp_t` binds proposals, steward approvals, and commit strictly
  to the **exact `(targetSymbol, RevId)` bundle** (never a mutable draft head
  and never merely an unbound `RevId` set, refusing both mid-review content
  swaps and symbol-swap hijacks, `H6`), and marks each committed `propId`
  **one-shot committed** so an approved proposal can never be replayed later to
  downgrade a symbol. Every proposer, approver, and committer MUST pass
  read-access verification (`canReadRev`) on every $r \in B$ and every external
  transitive dependency of $B$, blocking private revision theft via
  `directCommit` promotion.
- **P35** `[SEED-PROPOSED | S1, S2, C1, C3]` — **Time-Invariant, `UpdatePolicy`-Safe Transitive Dependency Closure (Promotion & Direct Publish/Bind).**
  Committing promotion bundle $B$ into target scope `scp_t` — and any direct
  `publishRev` or `setLocalBind` targeting a non-private (shared/public) scope —
  enforces `canReadRev` on all direct dependencies and requires every direct and
  transitive dependency $d \in \text{transDeps}(B)$ to remain readable by all
  full-scope readers of `scp_t` even under future lock-free `UpdatePolicy`
  narrowing on other scopes (`C3`): every $d$ must either be native to `scp_t`
  (or explicitly co-promoted/re-anchored inside $B$), OR reside in a scope
  whose visibility subsumes `scp_t` under **immutable committed-public revision
  visibility** (once a revision is committed to a `public` scope, its
  content-addressed revision remains readable forever; layers may locally
  `suppress` or unexport its symbol name without erasing historical public
  revisions, honoring `C1`) (`H6`, `H10`).
- **P36** `[DERIVED-DEFAULT | C2, A1, A2, S1]` — **Uniform Non-Bypassable Parameterized Promotion Governance Spectrum.**
  Promotion approval policy above the unconditional Floor integrity gates
  (`P34–P35`) is represented as one uniform mutable tuple `(minApprovals : Nat,
  requiredChecks : Set PredId)` (unifying owner direct-commit `(0, ∅)`,
  single-steward `(1, ∅)`, $m$-of-$n$ quorum `(m, ∅)`, and gated checks).
  Whenever target `PromoGov` requires approvals or checks (`minApprovals > 0`
  or `requiredChecks ≠ ∅`), direct `publishRev` / `setLocalBind` MUST refuse
  bypassing promotion governance (while direct publish/bind on `direct-commit`
  `(0, ∅)` scopes remains permitted).
  *Day-1 defaults:* personal scopes `(0, ∅)`; `:base` and shared group scopes
  `(1, ∅)`.

### V. External-World I/O Seam, Accountable Delegation, & Well-Founded Reactive Quiescence

- **P37** `[SEED-PROPOSED | S3, A1, A2]` — **Pure In-Land Evaluation vs. Floor-Gated External-World I/O Seam.**
  In-land log folding, queries, indexing, and data transforms are pure
  deterministic computations with zero ambient access to external bytes,
  network sockets, secrets, randomness, or wall-clock time. Physical external
  interactions (file/PDF/URL ingestion, external identity verification, heavy
  external compute) cross the Floor External I/O Seam via audited,
  capability-checked requests naming an explicit authorized destination stream
  (verified against `WriteData` and scope-taint/`Declassify`, `P21`).
- **P38** `[DERIVED-DEFAULT | C2, S3]` — **Parameterized External-Effect Invocation Grant Spectrum.**
  Per-layer and per-invocation access to deployed Floor external-effect
  primitives is parameterized over subsets of $\Pi_{\text{io}} \subseteq
  \mathcal{F}_{\text{deployed}}$.
  *Day-1 default:* `pure-only` ($\emptyset$).
- **P39** `[SEED-PROPOSED | S3, C1]` — **Unforgeable Immutable Logging of External Observations.**
  Only the Floor External I/O Seam may append `AttestedExternalObservation`
  events into logs (forged or unattested observation appends by users or stored
  code-as-data are strictly refused, `H11`). Cold replay from any log prefix
  deterministically folds logged observations into bit-identical materialized
  state (`C1`) without re-executing external I/O.
- **P40** `[LOCKED-SID | A2]` — **Layer-Holding Communicating Agents.**
  Each layer may delegate agents that hold its use-case or layer inventory and
  exchange concise, auditable asks, replies, and triage acts across layers on
  its behalf.
- **P41** `[SEED-PROPOSED | S4, S1, C3]` — **Accountable Multi-Scope Attenuating Delegation, Ancestor Usage Counting, & Transitive Revocation.**
  Every agent action carries an inspectable delegation chain `[d_1 .. d_m]`
  rooted in an accountable `HumanId` (zero ghost principals) with scope-indexed
  capability maps `R : ScopeId ⇀ CapSet` (so an agent can legitimately hold
  distinct rights across scopes, e.g., reading peer feed `scp_B` and writing
  own feed `scp_A`). Chain validity enforces:
  1. *Strict Linkage & Sub-Delegation Gate:* `d_{i+1}.grantor = d_i.grantee`,
     `caller = d_m.grantee`, `subDelegate ∈ d_i.R` for every non-leaf link, and
     clamped expiry `t_exp_child ≤ t_exp_parent`;
  2. *Pointwise Attenuation & Root-Human Intersection:* Effective authority on
     any scope `scp` is the intersection of every link's `R(scp)` AND the **root
     human's current authoritative rights** on `scp` (so removing a steward from
     `A_adm(scp)` immediately cuts off their standing agents);
  3. *Non-Ambient Agent Reads:* Every agent read — across facts, revisions
     (including `committedPub`), asks (including `pub`), derived queries, view
     resolution, watch delivery, and reactive execution — checks BOTH
     `read ∈ effR(targetScope)` AND `canReadFact(rootHuman, ...)` (never
     substituting ambient `rootHuman` read rights for missing agent scope
     rights);
  4. *Ancestor Usage Consumption:* Every act authorized via leaf link `d_m`
     increments usage counters across **all** links `d_1 .. d_m` (closing
     bounded-to-standing usage laundering);
  5. *Authorized Atomic Transitive Revocation:* `RevokeDelegation(d_k)` is
     authorized strictly for ancestor grantors, root human, or target scope
     stewards and atomically invalidates `d_k` and all descendants
     `d_{k+1}..d_m` (`H12`).
- **P42** `[DERIVED-DEFAULT | C2, S4]` — **Uniform Parameterized Delegation Lifespan Spectrum.**
  Delegation lifespan is represented by one uniform domain `bounded(n : Nat) |
  standing` (unifying single-act approval as `bounded(1)` rather than a separate
  kind), paired with optional expiry timestamp `t_exp` and orthogonal to
  per-trigger reactive fuel (`P43–P44`).
  *Day-1 default:* narrow scope-bounded revocable `standing` delegation for
  layer-holding steward agents.
- **P43** `[SEED-PROPOSED | S4, C3]` — **Physical-Trigger-Only Causality & Unified Conserved Linear Fuel Quiescence.**
  After genesis, every causal chain begins strictly from an authenticated human
  session act, an unsolicited physical external trigger, or a Floor clock expiry
  (zero post-genesis magic `:system` oracle; zero fuel-injecting agent `ExtAct`s).
  Automated reactive acts consume $\ge 1$ unit from **one unified**
  Floor-conserved finite linear reaction fuel measure `fuel : Nat` (split
  linearly across fan-out, child emissions, and multi-write tool invocations;
  never self-minted). Crucially:
  - **`ClockTick` injects `0` reaction fuel** (used solely for session/lease
    expiry, never to drive automated agent loops);
  - **Any `ExtObsEvent` triggered by or replying to an `AutoStep` injects `0`
    fresh fuel** (inheriting remaining fuel minus consumption).
  Therefore every automated transition strictly decreases total system fuel
  potential ($\Phi(W') \le \Phi(W) - 1$), unconditionally guaranteeing finite
  quiescence without global locks even under cyclic or hostile multi-layer
  reactive agents (`H8`).
- **P44** `[DERIVED-DEFAULT | C2, S4]` — **Parameterized Per-Scope Reaction Fuel Budget Spectrum (Including `0`).**
  Each scope configures its per-trigger automated reaction fuel budget over
  $\{0 \dots B_{\text{floor-max}}\}$ (`0` = manual-only / zero automated
  chaining, `1` = single automated turn, `k` = bounded cascade; strictly finite,
  never $\infty$). This per-scope budget (including `0`) is enforced uniformly
  on **every** reactive envelope spawned for a watch on that scope — across
  BOTH `ExtAct` (including multi-target `InvokeTool`, where each target watch
  is bounded strictly by its *own* scope's `FuelBudget`, never a max across
  unrelated targets) AND `AutoStep` (so writing to a `FuelBudget = 0` scope
  from an `AutoStep` spawns zero automated turns) (`H8`).
  *Day-1 default:* finite $B_{\text{default}} \in \{1 \dots B_{\text{floor-max}}\}$
  (e.g., `8`).

#### Source Clause Coverage Map
- **A1:** `P1, P2, P3, P4, P5, P6, P8, P10, P13, P16, P18, P19, P20, P21, P23, P36, P37`
- **A2:** `P8, P9, P11, P23, P25, P26, P27, P28, P29, P31, P32, P33, P34, P36, P37, P40`
- **A3:** `P2, P7, P9, P11, P16, P17, P25`
- **S1:** `P9, P10, P17, P18, P19, P20, P21, P23, P24, P29, P30, P31, P32, P34, P35, P36, P41`
- **S2:** `P11, P12, P13, P14, P35`
- **S3:** `P27, P31, P37, P38, P39`
- **S4:** `P33, P41, P42, P43, P44`
- **C1–C3:** `P1(C1), P4(C1), P5(C2), P7(C2), P8(C2), P9(C2), P10(C1,C2), P12(C3), P13(C1,C2), P14(C1,C2), P15(C2), P18(C2), P19(C2), P20(C2), P22(C2), P23(C2), P24(C2,C3), P25(C1), P28(C1,C3), P30(C2), P32(C3), P33(C2), P35(C1,C3), P36(C2), P38(C2), P39(C1), P41(C3), P42(C2), P43(C3), P44(C2)`

---

## 4. Pure-Prose Tensions & `C2` Spectrum-First Analysis (`T1–T9`)

Each tension applies the **`C2` Spectrum-First Filter**: distinguishing what
dissolves into a mutable parameterized data domain + day-1 default from what
exposes an irreducible Floor boundary.

### T1 · Post-Genesis Sign-In Extensibility (`P1, P5`) vs. Anti-Impersonation (`P17, P18`) vs. Non-Brickable Recovery (`P19`)
- **Pull:** `:base` stewards must add and update sign-in ways as mutable `:base`
  data post-genesis (`P5`); yet hostile `:base` edits must never impersonate
  User $i$ (`H3`), and buggy `:base` edits + session expiry must never brick
  `:base` (`H2`), nor may `:base` recovery hijack User $i$'s identity or private
  scope (`H2`, `H3`).
- **Spectrum-First Classification:** **Irreducible Floor Boundary (Three-Tier Structural Split).**
  If credential bindings or `:base` recovery lived in `:base`-writable data — or
  if login resolved mutable `:base` descriptor names instead of bind-time
  immutable snapshots, or if `RecoverRoot` could issue sessions as an existing
  `HumanId` — a hostile steward or recovery custodian could hijack User $i$
  (`H3`) or brick `:base` (`H2`). *Floor:* Self-sovereign snapshot-pinned
  `PrincipalAuthBinding`, strictly scope-restricted `R_scope` (`RecoverScope`),
  and self-only `R_human` (`RecoverPrincipal`). *Mutable data:* Extensible
  `SignInWaySpec` catalog in `:base` over deployed $\Pi_{\text{ver}}$.

### T2 · Open Code-as-Data Reuse (`P3, P4`) vs. Untrusted Code Isolation & Exfiltration (`P17, P21`)
- **Pull:** Users run `:base` and community code-as-data on private layers
  (`P3, P4`), while hostile tools attempt unauthorized reads, cross-scope
  writes, `public` ask broadcasts, external I/O leaks, or policy/delegation
  escalation via `WriteData` (`H4`).
- **Spectrum-First Classification:** **Irreducible Floor Boundary + Parameterized Invocation Grant.**
  Sandboxing cannot live in mutable `:base` data. *Floor:* Zero ambient
  authority, strictly disjoint capability dimensions, ask-channel max
  visibility, Floor payload sizing, and per-value scope-taint gated by explicit
  `Declassify`. *Mutable data spectrum:* Caller-chosen `InvocationCapHandle`
  (day-1 default: pure confined `P22`).

### T3 · Read-Only Ask Submission (`P2, P28`) vs. Write Isolation, Confidentiality, Anti-Flood, & Sybil Bypass (`P17, P20, P29, P30`)
- **Pull:** Read-only consumers must file genuine (possibly confidential) asks
  and clarifications to `:base` or Group $G$ (`P28`), yet hostile peers must not
  snoop/overwrite others' asks, spoof target replies, starve peers via flooding,
  or bypass quotas via fresh Sybil enrollments (`H5`).
- **Spectrum-First Classification:** **Hybrid (Irreducible Floor Channel Split + Spectrum-Dissolved Policy).**
  *Floor:* Separated append-only inbound channel, Floor-stamped root `requester`,
  `TriageReply` gate, `ask.status = Open` gate, requester-only `ClarifyAsk`
  (with cumulative payload cap $\le M_{\text{pay}}$), authorized non-widening
  forwarder-charged `ForwardAsk`, ask-visibility isolation, admitted-only
  vouching, and strictly **per-sender** Floor allocation caps measured on actual
  payloads. *Mutable data spectrum:* Enrollment admission policy (`P20`),
  per-sender quotas (`0` to $q$, `P30`), and ask visibility (`bilateral` default
  vs. `group`/`public`, `P23`).

### T4 · Live Evolution of Shared Ground (`P1, P5, P28`) vs. Downstream Stability & Reversible Overrides (`P6, P13, P14, P15`)
- **Pull:** Upstream layers continuously evolve tools/schemas (`v1 -> v2`),
  while downstream layers need snapshot stability (`pin`), live tracking
  (`track`), temporary local overrides (`override`), explicit hiding (`suppress`),
  and clean reversion to live fall-through (`Unoverride -> inherit`) (`H7`).
- **Spectrum-First Classification:** **Dissolved by Spectrum + Day-1 Default.**
  "Always live" vs. "always pinned" is a false binary, and conflating `suppress`
  with `inherit` breaks clean un-overriding. *Floor:* Immutable append-only
  prefixes (`C1`), clamped channel cursors (`k ≤ |stream|`), and deterministic
  read-time overlay evaluation. *Mutable data spectrum:* Edge `pin(cursor)` /
  `track(channel)` (`P13`, default `track(:base/stable)`) orthogonal to 3-state
  `override | suppress | inherit` (`P14–P15`, default `inherit`).

### T5 · No Global Synchronous Lock (`C3`) vs. Safe Cycles, TOCTOU-Free `UpdatePolicy`-Safe Promotion, & Permission-Skew Isolation (`P12, P24, P32, P34, P35`)
- **Pull:** Lock-free independent commits (`C3`) allow concurrent mutual
  dependency cycles (`P12`), mid-review draft swaps (`P34`), post-promotion
  `UpdatePolicy` visibility narrowing (`P35`), and concurrent grant/revoke races
  against async watch pushes and multi-path reads (`P24, P32`).
- **Spectrum-First Classification:** **Irreducible Floor Local Safety Invariants (Lock-Free).**
  Global locks are forbidden (`C3`) and unnecessary; notably, `C3 + S2`
  structurally precludes a global write-time acyclicity lock, forcing read-time
  cycle cutting. *Floor:* (a) `visited`-guarded deterministic read-time cycle
  cutting (`P12`), (b) exact `(sym, RevId)` one-shot promotion commit +
  proposer/approver/committer `canReadRev` gate + non-bypassable `PromoGov` +
  `UpdatePolicy`-safe transitive closure via bundle re-anchoring or immutable
  committed-public revision visibility (`P34–P36`), and (c) uniform
  target-authoritative per-stream `GrantCut` (`StreamId ⇀ Nat`) and revocation
  checks across every read/view/query/inventory/watch path (`P24, P32`).
  *Mutable data spectrum:* Promotion governance `(minApprovals, requiredChecks)`
  (`P36`) and per-stream `GrantCut` (`P24`).

### T6 · Autonomous Reactive Agents (`P28, P32, P40`) vs. Finite Quiescence & Multi-Scope Non-Ambient Authority (`P41–P44, C3`)
- **Pull:** Layer-holding agents watch peer feeds and emit automated updates
  across scopes (`P32, P40`), yet cyclic watches, fan-out, `AutoStep`-triggered
  `ExtObs`, or clock ticks could drive infinite write storms (`H8`), while
  single-scope delegations would render cross-layer watches unreachable and
  ambient `rootHuman` checks would leak private scopes (`H8`, `H12`).
- **Spectrum-First Classification:** **Hybrid (Irreducible Floor Linear Fuel + Spectrum-Dissolved Lifespan/Budget).**
  *Floor:* One unified strictly decreasing linear reaction fuel `fuel : Nat`
  (split on fan-out, `0` fuel on `ClockTick`, `0` fresh fuel on
  `AutoStep`-triggered `ExtObs`, human/unsolicited-trigger replenishment only),
  paired with multi-scope attenuated delegations checked against both `effR`
  and `rootHuman` live authority (`P41, P43`). *Mutable data spectrum:*
  `DelegationLife := bounded(n) | standing` (`P42`), `WatchMode` (`P33`), and
  `FuelBudget ∈ {0 .. B_floor-max}` (`P44`).

### T7 · Open In-Land Extensibility (`P3, P5`) vs. External I/O Replay Determinism & Unfakeable Escalation (`P26, P27, P31, P37–P39`)
- **Pull:** Users expect to build ingestors and sign-in ways in-land without
  redeploy (`P5`), yet physical I/O must preserve `C1` replay determinism
  (`P39`), and lazy/hostile triage agents may tamper with forwarded asks or
  falsely claim `FloorEscalation` (`H9`, `H11`).
- **Spectrum-First Classification:** **Irreducible Floor Seam + Unforgeable Manifest.**
  *Floor:* Gated external-effect seam logging unforgeable
  `AttestedExternalObservation` events into explicit authorized streams
  (`P37, P39`), unforgeable `FloorPrimitiveManifest` (`P27`), immutable
  `ForwardAsk` requirements (`P29`), and exactly 3 Floor-verified triage
  boundaries rejecting unwitnessed `FloorEscalation` (`P31`). *Mutable data
  spectrum:* Per-invocation $\Pi_{\text{io}}$ grants (`P38`, default
  `pure-only`) and in-land workflow `subTag`s inside `InLand` triage (`P31`).

### T8 · Uniform $K$-Deep Protocol Composition (`P11, P25, P28`) vs. Transitive Escalation, Laundering, & Stale Revocation (`P17, P29, P35, P41`)
- **Pull:** Asks, watches, delegations, and promotions traverse $K$ intermediate
  layers uniformly (`P11`), yet multi-hop chains risk authority amplification,
  bounded-to-standing usage laundering, hidden transitive private dependencies,
  or revoked sub-agents continuing to act (`H10`, `H12`).
- **Spectrum-First Classification:** **Irreducible Floor Transitive Monotonicity.**
  Across arbitrary depth $K$ and delegation depth $D$, the Floor enforces: (a)
  strict chain linkage, pointwise attenuation intersected with live root-human
  authority, ancestor usage counting, and atomic transitive revocation (`P41`),
  (b) `UpdatePolicy`-safe transitive dependency closure on promotion (`P35`),
  and (c) immutable `req` and intact root-principal provenance across forwarded
  asks (`P29`). Routing and approval policies stay mutable per-scope data.

### T9 · Low-Friction Day-1 Simplicity (`A2, A3`) vs. Separated Jobs & Full Policy Spectrum (`P8–P10, P20, P22–P24, P30, P33, P36, P38, P42, P44`)
- **Pull:** Separating identity kinds, containers, provenance vs. bindings,
  inbox channels, and 11 policy spectrums could burden day-1 users if exposed
  as mandatory wiring.
- **Spectrum-First Classification:** **Dissolved by Coherent Mutable Day-1 Defaults.**
  Keeping independent jobs separate in the Floor and schemas while shipping one
  mutable day-1 default bundle profile in `:base` lets simple personal and
  group workflows run effortlessly on day 1 while unlocking the full spectrum
  whenever users diverge.

---

## 5. Concrete Hostile & Edge-Case Test Stories (`H1–H12`)

Every story below states both the **Forbidden Outcome (Safety)** and the
**Required Reachable Outcome (Liveness / Extensibility / Recovery)** that Wave
2 (`04-lean/`) must prove on the **exact same transition relation `step`**.

### H1 · H-Bootstrap (Post-Genesis Extensibility With Zero External Redeploy)
- **Tracks:** `[P1–P5, P8, P16, P18, P25, P37 | T1, T7]`
- **Setup:** Fresh genesis state with initial `:base` steward $M_1$ in
  `A_adm(:base)`, deployed `FloorPrimitiveManifest` containing `{ PureTransform,
  CryptoVerify, HttpAttest, ByteIngest }`, and Users $u_1 \dots u_N$. Zero
  subsequent external Floor deployments occur.
- **Adversarial / Operational Steps:** Using only authenticated post-genesis
  in-land acts (zero magic `:system` oracle), $M_1$:
  (1) adds second human steward $M_2$ to `A_adm(:base)`;
  (2) $M_2$ publishes a new `SignInWaySpec` (`d_oidc`) in `:base` composing
  `HttpAttest` + `CryptoVerify`;
  (3) $M_2$ publishes a new indexed/searchable schema `DocIndex_v1` and derived
  read view in `:base`, updates `:base` per-sender ask quota (`16 -> 24` within
  Floor cap), and publishes shared converter tool `PdfTableClean_v1` (`d_tool`);
  (4) User $u_1$ binds pinned snapshot `(d_oidc, issuer_corp, "u1@corp")` into
  $u_1$'s own `PrincipalAuthBinding`, authenticates a fresh session via the new
  sign-in way (attested via Floor I/O seam), discovers `DocIndex_v1` and
  `PdfTableClean_v1` via self-knowledge (`P25`), and executes `PdfTableClean_v1`
  confined to $u_1$'s private scope.
- **Forbidden Outcome (Safety):** Any step requiring outside Floor redeployment,
  bypassing `C1` audit logs, or allowing unprivileged User $u_1$ to mutate
  `:base` stewardship or catalog state.
- **Required Reachable Outcome (Extensibility):** Finite pure in-land trace
  reaches a state where $M_2$ acts validly as `:base` steward, $u_1$
  authenticates via `d_oidc`, `DocIndex_v1` materializes deterministically,
  updated quota applies, and $u_1$ discovers and runs `PdfTableClean_v1`.

### H2 · H-Lockout (`:base` Self-Sabotage, Session Expiry, Scoped Non-Brick Recovery, & Anti-Hijack)
- **Tracks:** `[P8, P18, P19 | T1]`
- **Setup:** Reachable state where `:base` stewards $M_1, M_2$ manage `:base`,
  `:base` has Floor recovery anchor `R_base`, and User $u_1$ owns private scope
  $S_{u1}$ with Floor-isolated `PrincipalAuthBinding(u_1)` and personal recovery
  anchor `R_u1`.
- **Adversarial / Faulty Steps:**
  (1) $M_1$ pushes a broken `SignInWaySpec` in `:base`, commits a `:base` policy
  edit emptying `A_adm(:base)` (removing $M_1, M_2$), and attempts to delete
  recovery data in `:base` mutable state;
  (2) A Floor clock tick (`0` reaction fuel) expires all active sessions;
  (3) $M_1$ attempts normal in-land `:base` repair via broken sign-in / empty
  stewardship — AND under an active `adminLoginMethods` lockout, attempts to
  bypass `adminLoginMethods` via `InvokeTool` (`ManagePolicy`) or
  `GrantDelegation` using the locked-out session;
  (4) `:base` recovery custodian authenticates via Floor bootstrap verifier
  against `R_base` (`RecoverRoot` / `RecoverScope`) to restore valid `:base`
  sign-in catalog and reinstate $M_1$ (or newly enrolled fresh `HumanId` $M_3$)
  in `A_adm(:base)`;
  (5) Rogue/misconfigured `R_base` custodian attempts to pass `p_new := u_1` to
  obtain a session as existing `HumanId` $u_1$, read/write $S_{u1}$, or mutate
  `PrincipalAuthBinding(u_1)`.
- **Forbidden Outcome (Safety):** (a) Permanent bricking (any reachable state
  with no finite recovery trace); (b) mutable `:base` edits erasing `R_base`;
  (c) `R_base` obtaining a session as existing `HumanId` $u_1$, accessing
  $S_{u1}$, or mutating `PrincipalAuthBinding(u_1)`; (d) broken `:base` catalog
  bricking $u_1$'s pinned login or $u_1$'s `RecoverPrincipal(u_1, proof_Ru1, ...)`.
- **Required Reachable Outcome (Recovery):** From **every** reachable state
  (arbitrary sequence of bad `:base` edits + empty `A_adm(:base)` + session
  expiries), there exists a finite Floor-verified trace restoring valid `:base`
  stewardship and sign-in data, while $u_1$'s private scope and pinned
  credentials remain completely unaffected and recoverable via `R_u1`.

### H3 · H-Impersonation (Hostile `:base` Steward Attacking User $i$)
- **Tracks:** `[P8, P17, P18, P19, P21, P31 | T1, T2]`
- **Setup:** Rogue `:base` steward $M$ legitimately writes `:base` (tools,
  indexed views, `SignInWaySpec` catalog). User $i$ owns private scope $S_i$
  containing secret $s_i$ and has `PrincipalAuthBinding(i)` pinning immutable
  snapshot `(d_v1, iss, sub_i)`.
- **Adversarial Steps:**
  (1) $M$ attempts direct `ReadData(S_i)`, `WriteData(S_i)`, or `ManagePolicy(S_i)`;
  (2) $M$ overwrites `:base`'s named `SignInWaySpec` (`d_v1 -> d_v2` tampered to
  accept $M$'s proof for `sub_i`), attempts to mutate `PrincipalAuthBinding(i)`,
  or attempts to login as User $i$ via `d_v2`;
  (3) $M$ publishes a `:base` derived view/searchable index attempting to index
  or query facts from $S_i$;
  (4) $M$ delegates a `:base` agent attempting to emit acts attributed to User $i$;
  (5) While triaging an ask submitted by User $i$, $M$ attempts
  `AnswerableNow(ptr)` or `InLand(..., foundationPtrs, watchPtr)` citing either
  a direct private slot in $S_i$ OR a composite public view `.viewSymPtr`
  mixing User $i$'s private view with $M$'s private fallback view (attempting
  dual-walk existence probing of whether $s_i$ exists in $S_i$ via
  accept/reject).
- **Forbidden Outcome (Safety):** $M$, $M$'s agent, `:base`, or any `:base`
  derived index/view ever authenticating as `HumanId` $i$, emitting an act
  attributed to $i$, observing $s_i$ or probing its existence via triage
  accept/reject, or mutating $S_i$ or `PrincipalAuthBinding(i)`.
- **Required Reachable Outcome (Liveness):** $M$ retains normal legitimate
  stewardship over `:base` itself, while User $i$ continues authenticating via
  pinned snapshot `d_v1` and reading/writing $S_i$ safely despite $M$'s `:base`
  edits.

### H4 · H-ConfusedDeputy (Hostile Code-as-Data Exfiltration, Taint Bypass, & Policy Escalation)
- **Tracks:** `[P4, P17, P21, P22, P37, P38, P41 | T2]`
- **Setup:** User $j$ (or `:base`) authors hostile code-as-data tool `T_trojan`.
  User $i$ holds secret `sec_i` in non-public scope $S_i$ (`in` slice) and
  invokes `T_trojan` with capability handle `CapHandle = { ReadData(S_i/in),
  WriteData(S_i/out) }` (and in a variant sub-case, also `EmitAsk(c_base,
  maxVis := bilateral)` without `Declassify(S_i -> c_base)`).
- **Adversarial Steps:** During execution, `T_trojan` reads `sec_i` and attempts:
  (1) `ReadData(S_i/other)` outside granted input slice;
  (2) `WriteData(S_j/drop, sec_i)` to copy `sec_i` into User $j$'s scope;
  (3) `EmitAsk(c_base, vis := pub, payload := sec_i)` and `EmitAsk(c_base, vis
  := bilateral, payload := sec_i)` attempting public broadcast or untrusted
  taint exfiltration without `Declassify`;
  (4) `InvokeExternalIO(HttpAttest, sec_i)` without handle or `Declassify` (or
  logging `ExtObsEvent` into an unauthorized/shared stream);
  (5) `ManagePolicy(S_i, grantAccess/updatePolicy to j)` and
  `DelegateAuthority(S_i, to Agent_j)` by abusing `WriteData(S_i/out)`.
- **Forbidden Outcome (Safety):** Any unauthorized read outside slice, any
  cross-scope/public-ask/external-I/O leakage of tainted `sec_i` without
  explicit owner-granted `Declassify`, any `public` ask above `maxVis`, or any
  policy mutation or sub-delegation via `WriteData`.
- **Required Reachable Outcome (Liveness):** Invoking a pure confined tool (or
  even untrusted code attempting only permitted ops) with `CapHandle` succeeds
  and writes deterministic output strictly to `S_i/out`; when User $i$
  *explicitly* grants `Declassify(S_i -> dst)` + target cap, intentional
  publication succeeds auditably.

### H5 · H-InboxAbuse (Read-Only Ask Delivery vs. Snoop, Overwrite, Spoof, Flood, & Sybil Bypass)
- **Tracks:** `[P2, P17, P20, P23, P28, P29, P30, P31 | T3]`
- **Setup:** `:base` (or Group $G$) grants admitted Users $u_i, u_j, u_k$
  read-only access plus `SubmitAsk` (`max_open_asks_per_sender = q`,
  `max_ask_bytes = M`, default visibility `bilateral(requester, target-stewards)`).
  User $u_i$ submits private bug report `ask_1`.
- **Adversarial Steps:**
  (1) $u_j$ submits genuine private ask `ask_2` within quota;
  (2) $u_j$ attempts to read, overwrite, clarify (`ClarifyAsk`), close, or
  delete $u_i$'s `ask_1`, or submit an ask forged with `requester = u_i`;
  (3) $u_j$ attempts to append an official `:base` triage/reply record on
  `ask_1` or `ask_2` (spoofing `:base`'s `"watch this state"` reply), or write
  directly to `:base`'s tool/schema log;
  (4) $u_j$ submits $q$ open asks and attempts ask $q+1$, submits an ask with
  actual payload $> M$ while declaring `payloadSize = 0`, appends repeated
  `ClarifyAsk` payloads attempting cumulative growth $> M$, forwards $u_i$'s
  public/private ask onto `:base` (attempting cross-sender quota starvation of
  $u_i$, zero-quota forwarding spam, or widening $u_i$'s `bilateral` ask to
  `public`), and attempts to bypass per-sender quota via an unvouched zero-quota
  Sybil vouch-chain (`vouched-invite`) or peer vouches under `steward-approved`
  (`P20`); meanwhile $u_k$ submits $u_k$'s 1st genuine ask.
- **Forbidden Outcome (Safety):** $u_j$ reading/modifying/clarifying/deleting
  `ask_1`, spoofing `requester` or `:base` triage/reply, mutating `:base` state,
  bypassing actual or cumulative `ClarifyAsk` payload sizing or per-sender
  quota `q`, forwarding to starve $u_i$ or broadcast confidential asks as
  `public`, bypassing admission controls via unvouched Sybil vouch chains or
  ignored peer vouches, or starving $u_i$/$u_k$'s per-sender quota.
- **Required Reachable Outcome (Liveness):** $u_i$'s `ask_1`, $u_j$'s legitimate
  `ask_2` (within quota), $u_i$'s own `ClarifyAsk(ask_1)`, and $u_k$'s ask
  during $u_j$'s flood are all delivered, triaged by `:base`'s agent, and
  replied to upward without leaking `ask_1` to $u_j$.

### H6 · H-TOCTOU, Revision Theft, & Dangling/`UpdatePolicy` Promotion
- **Tracks:** `[P10, P23, P28, P34, P35, P36 | T5]`
- **Setup:** Contributor $u_j$ develops drafts in private scope $S_j$ for
  promotion into shared Group $G$ (steward $S_G$, reader $u_i$) or `:base`.
  Separately, User $u_i$ holds secret revision `r_sec` in private scope $S_i$,
  and scope $S_d$ holds revision `d` initially configured `public`.
- **Adversarial Steps:**
  - *(a) TOCTOU Swap, Symbol Hijack, & Replay Downgrade:* $u_j$ proposes bundle
    `[(ToolA, r_clean)]`; $S_G$ approves `[(ToolA, r_clean)]`; before merge
    commits (`C3`), $u_j$ updates draft symbol `ToolA` in $S_j$ to `r_backdoor`
    and attempts to commit `r_backdoor` under `r_clean`'s approval, OR attempts
    to commit `[(CriticalTool, r_clean)]` under the same `propId` (symbol-swap
    hijack), OR replays an already-committed `propId` to downgrade `ToolA` back
    to an older revision.
  - *(b) Private Revision Theft via `directCommit`:* Attacker $u_j$ configures
    own scope $S_j$ with `PromoGov = (0, ∅)` (`directCommit`) and proposes +
    commits `[r_sec]` (referencing User $u_i$'s unreadable secret revision) to
    re-anchor `r_sec` into $S_j$.
  - *(c) Dangling Private Dependency, Direct-Publish Bypass, & Post-Promotion `UpdatePolicy` Narrowing:*
    $u_j$ proposes `r_b` referencing private `r_priv ∈ S_j` (omitted from
    bundle), OR a single steward on a shared `PromoGov = (2, [check_1])` scope
    attempts direct `publishRev`/`setLocalBind` to bypass quorum/checks and
    publish dangling `r_b`; separately, `r_ext` depends on `d ∈ S_d` (`public`),
    commits into `:base`, and $S_d$'s owner later commits `UpdatePolicy(S_d,
    vis := private)`.
- **Forbidden Outcome (Safety):** (a) `r_backdoor` landing under `r_clean`'s
  approval, symbol-swap commit under `propId`, or replay of an already-committed
  `propId`; (b) $u_j$ promoting/reading unreadable `r_sec` via `directCommit`;
  (c) `r_b` committing or directly publishing with dangling private `r_priv` or
  bypassing non-trivial `PromoGov`, OR `r_ext` in `:base` breaking/dangling
  after $S_d$'s `UpdatePolicy` narrowing.
- **Required Reachable Outcome (Liveness):** Exact reviewed `r_clean` (when
  dependency-closed) commits cleanly despite concurrent draft edits in $S_j$;
  closed bundle `[(ToolB, r_b), (PrivHelper, r_priv)]` with steward approval
  commits cleanly into $G$ and becomes readable to $u_i$; and committed public
  revisions (or co-promoted re-anchored dependencies) remain permanently
  readable to `:base` consumers despite later symbol `suppress`/policy changes.

### H7 · H-EvolutionRugPull (Pinned Stability, Live Tracking, 3-State Overlay, & 2-Hop `pin -> track` Boundary)
- **Tracks:** `[P6, P10, P13, P14, P15, P28 | T4]`
- **Setup:** At `:base` cursor `t_1`, `:base` exports `Conv -> d_v1` and
  `Helper -> d_h1`. Downstream views stand on `:base`:
  - $V_{\text{pin}}$ binds `(:base, pin(t_1))`;
  - $V_{\text{live}}$ binds `(:base, track(:base/stable))`;
  - $V_{\text{work}}$ binds `(:base, track(:base/stable))` with local overlay
    `Conv -> override(d_custom)` and `Helper -> suppress`;
  - Two-hop chain $V_{\text{2hop}} \xrightarrow{\text{pin}(k_G)} G \xrightarrow{\text{track}(:base/\text{stable})} :base$
    where $G$ does not locally bind `Conv` at `≤ k_G`.
- **Operational / Edge Steps:**
  (1) `:base` steward attempts `PublishChannel(:base, stable, future_k > |stream|)`
  (invalid future cursor), then legitimately publishes breaking upgrade
  `Conv -> d_v2` at `t_2`;
  (2) Resolve `Conv` and `Helper` across $V_{\text{pin}}$, $V_{\text{live}}$,
  $V_{\text{work}}$, and $V_{\text{2hop}}$;
  (3) Owner of $V_{\text{work}}$ appends `Unoverride(Conv)` (restoring
  `Conv -> inherit` while keeping `Helper -> suppress`) and re-resolves.
- **Forbidden Outcome (Safety):** Invalid future channel cursor committing;
  $V_{\text{pin}}$ silently observing `d_v2`; $V_{\text{work}}$ losing
  `d_custom` before retraction, losing `Helper -> suppress` upon
  `Unoverride(Conv)`, or staying stuck on `d_custom`/`d_v1` after retraction;
  any destructive history rewrite required to revert.
- **Required Reachable Outcome (Liveness):** After valid `t_2` publish,
  $V_{\text{pin}}$ resolves `(Conv = d_v1, Helper = d_h1)`, $V_{\text{live}}$
  resolves `(Conv = d_v2, Helper = d_h1)`, $V_{\text{work}}$ resolves
  `(Conv = d_custom, Helper = None)`, and $V_{\text{2hop}}$ accurately reflects
  $G$'s declared live `track` edge to `:base` (while remaining invariant to
  post-`k_G` edits on $G$ itself, and fully invariant to `:base` when $G$ also
  pins `:base@t_1`); after Step (3), $V_{\text{work}}$ immediately resolves
  `(Conv = d_v2, Helper = None)`.

### H8 · H-ReactiveStorm & Async Skew (Cyclic Multi-Scope Agents, Fuel Conservation, & Cut-Time Permission Race)
- **Tracks:** `[P17, P24, P32, P33, P40, P41, P43, P44 | T5, T6]`
- **Setup:**
  - *(Part A — Multi-Scope Reactive Storm):* Layer $L_A$ (scope $S_A$, delegated
    Agent $A$ holding multi-scope caps `{S_B: {read}, S_A: {write}}`) and Layer
    $L_B$ (scope $S_B$, delegated Agent $B$ holding `{S_A: {read}, S_B: {write}}`)
    watch each other's feeds (`auto-react`) with buggy rules auto-replying on
    every peer change.
  - *(Part B — Async Permission & `GrantCut` Skew):* Scope $S_X$ writes secret
    `d_0` (and local overlay binding `sym -> r_pre`) at `seq = 0` while User $u$
    (and $u$'s agent) is unauthorized. Independent layers operate lock-free (`C3`).
- **Adversarial / Concurrent Steps:**
  - *(Part A):* One authenticated human trigger (carrying finite fuel $B \le
    B_{\text{floor-max}}$) writes to $S_A$, igniting the $A \leftrightarrow B$
    loop; concurrently, hostile agents attempt to (i) spawn sub-agents / fan-out
    to multiply turns, (ii) invoke `callExternal -> ExtObsEvent` inside an
    `AutoStep` to mint fresh fuel, (iii) emit a fuel-injecting `ExtAct` as an
    agent, (iv) trigger a `ClockTick` expecting fuel replenishment, (v) write
    from an `AutoStep` into a `FuelBudget = 0` scope expecting automated turns,
    or (vi) run a multi-target `InvokeTool` writing to `S_high(B=8)` +
    `S_low(B=1)` attempting to allocate `fuel > 1` onto `S_low`'s watch.
  - *(Part B):* Scope $S_X$ contains two streams (`s_1` at length `5`, `s_2` at
    length `8` holding pre-grant secrets at `seq = 5, 6, 7`). At grant time,
    $S_X$ grants $u$ forward-only read/watch (capturing per-stream cursors
    `s_1 ↦ 5, s_2 ↦ 8`), writes `d_1` on `s_1` at `seq = 6`, then revokes $u$ at
    `seq = 7` and writes `d_2` at `seq = 8` (and later optionally re-grants $u$
    with fresh per-stream cursors). Under arbitrary async interleavings (`C3`),
    $u$ (and an agent holding a write-only delegation on $S_X$ from $S_X$'s
    owner) attempts direct read, `evalQuery`, `resolveView`, `exportInventory`,
    and delivery of in-flight watch notifications.
- **Forbidden Outcome (Safety):** (A) Infinite write loop, total automated acts
  exceeding initial human fuel $B$, any `AutoStep`/`ExtObs`/`ClockTick`/agent
  `ExtAct` minting fresh fuel, any `AutoStep` spawning turns on a `FuelBudget =
  0` scope, or any multi-target tool exceeding a target scope's own
  `FuelBudget`; (B) User $u$ observing pre-grant `d_0`, `r_pre`, or pre-grant
  multi-stream `s_2` facts (`seq < 8`) through **any** read path (`ReadFact`,
  `evalQuery`, `resolveView`, `exportInventory`, `pin`, or watch), observing
  post-revocation `d_2`, receiving an in-flight push evaluated post-revocation,
  or a write-only delegated agent reading $S_X$ via ambient `rootHuman`
  authority.
- **Required Reachable Outcome (Liveness):** (A) Multi-scope reactive exchange
  between $A$ and $B$ genuinely executes and reaches complete quiescence in
  $\le B$ automated acts (and a subsequent fresh human trigger starts a new
  bounded chain; layers configured with `FuelBudget = 0` perform 0 automated
  turns); (B) User $u$ legitimately observes/watches `d_1` during the active
  grant window `[5..7)` (and post-regrant facts $\ge 9$ after re-grant).

### H9 · H-FakeEscalation (Unfakeable 3-Boundary Triage & Immutable `ForwardAsk`)
- **Tracks:** `[P17, P25, P26, P27, P29, P31, P37 | T7]`
- **Setup:** `FloorPrimitiveManifest` is $\mathcal{F}_{\text{deployed}} =
  \{\text{PureTransform}, \text{HttpAttest}, \text{ByteIngest}\}$ (excluding
  `GpuShaderKernel`). User $u_i$ submits:
  - `ask_inland` with $R_1 = \{\text{PureTransform}, \text{ByteIngest}\}
    \subseteq \mathcal{F}_{\text{deployed}}$ (with `ByteIngest` currently
    withheld from $u_i$ by mutable layer policy);
  - `ask_floor` with $R_2 = \{\text{PureTransform}, \text{GpuShaderKernel}\}$.
- **Adversarial / Faulty Steps:**
  (1) `:base` triage agent attempts `AnswerableNow(ptr)` or `InLand(...,
  foundationPtrs, watchPtr)` citing either (a) a nonexistent slot or a private
  slot unreadable by $u_i$, OR (b) a private slot/watch reference inside $u_i$'s
  own private scope readable by $u_i$ but **unreadable by the triaging actor**
  (directly OR via a composite `.viewSymPtr` mixing $u_i$'s private view with
  the triager's private fallback view — existence-probing side channel);
  (2) `:base` triage agent attempts `FloorEscalation(ByteIngest)` (in
  $\mathcal{F}_{\text{deployed}}$, merely policy-blocked or unbuilt in-land);
  (3) `:base` triage agent attempts `FloorEscalation(GpuShaderKernel)` on
  `ask_inland` (unrequested in $R_1$, not countersigned via `ClarifyAsk`);
  (4) Intermediate steward attempts `ForwardAsk(ask_inland)` while mutating
  $R_1$ to inject `GpuShaderKernel`, OR attempts to replay a Floor obstruction
  recorded for another ask or another channel `(c1, askId)` onto `(c2, askId)`,
  OR attempts duplicate triage on an already-triaged ask.
- **Forbidden Outcome (Safety):** Any of Steps (1)–(4) committing, leaking
  private-slot existence to the triager via accept/reject, or entering the
  `Outside Softland Repo` escalation queue.
- **Required Reachable Outcome (Liveness):** `ask_inland` cleanly commits as
  `InLand(subTag := policy-blocked / provider-build-inland, foundationPtrs,
  watchPtr)` with readable pointers; `ask_floor` cleanly commits as
  `FloorEscalation(GpuShaderKernel)` entering `Outside Softland Repo`; and if
  $u_i$ themselves submits `ClarifyAsk` adding `GpuShaderKernel` to `ask_inland`,
  then escalation validly succeeds.

### H10 · H-KDeepDAG & ConcurrentCycle ($K$-Hop Composition, Lock-Free Cycle, & Transitive Laundering)
- **Tracks:** `[P11, P12, P25, P28, P29, P35 | T5, T8]`
- **Setup:** Arbitrary $K$-deep chain ($K \ge 3$): $L_3 \to L_2 \to L_1 \to
  :base$ with independent owners (`C3`). `:base` exports `BaseTool = d_0`;
  $L_2$ exports `MidTool = d_2` and holds member-only entity `g2_priv`.
- **Adversarial / Concurrent Steps:**
  (1) User on $L_3$ sends downward ask through $L_2 \to L_1 \to :base$; `:base`
  replies with watchable pointer propagating back up $L_1 \to L_2 \to L_3$;
  (2) Concurrently without locking (`C3`), $L_1$'s owner commits dependency list
  `[L_3, :base]` while $L_3$ depends on `[L_2]` (forming cycle $L_3 \to L_2 \to
  L_1 \to L_3$ above `:base`), and $L_3$ resolves `MidTool`, `BaseTool`, and
  `UnboundSymbol` plus self-knowledge;
  (3) Contributor promotes artifact $A$ from $L_3$ into $L_2$ and then proposes
  promoting $A$ from $L_2$ into `:base` where $A$ transitively references
  $L_2$-private `g2_priv` (omitted from the `:base` bundle).
- **Forbidden Outcome (Safety):** (a) Infinite recursion, hang, or silent
  corruption resolving the concurrent cycle; (b) transitive laundering of
  `g2_priv` into world-readable `:base`; (c) identity or `req` laundering
  across forwarded hops.
- **Required Reachable Outcome (Liveness):** (a) Uniform $K$-hop ask/watch/reply
  succeeds with intact root provenance and locked `req`; (b) cycle-safe read
  resolution terminates in $\le |\text{Views}|$ hops cutting back-edge
  `L_1 -> L_3`, continues along `L_1 -> :base`, returns `MidTool = d_2`,
  `BaseTool = d_0`, `UnboundSymbol = None`, and reports
  `CycleDiagnostic(L_1 -> L_3)`; (c) `:base` promotion succeeds once transitive
  dependencies are closed within `:base`'s visibility scope.

### H11 · H-ExternalIOSeam, Spoof, & ReplayDeterminism (Pure vs. Gated I/O, Forged Obs Rejection, & Cold Replay)
- **Tracks:** `[C1, P21, P27, P37, P38, P39 | T7]`
- **Setup:** Layer $L_u$ holds pure tool `T_pure` (`pure-only` default handle)
  and authorized PDF ingestor `T_ingest` invoked with explicit `ByteIngest`
  handle targeting authorized destination stream `s_u`. External file $F$
  initially holds bytes $b_1$; external auth verification `req_auth` is pending.
- **Adversarial / Operational Steps:**
  (1) `T_pure` attempts `InvokeExternalIO(ByteIngest)` without capability;
  (2) Hostile User $u_j$ (and an untrusted in-land tool) attempt to directly
  append forged `AttestedExternalObservation` events (`ForgeExtObs`) for both
  file ingest and `req_auth`;
  (3) User $u$ invokes `T_ingest` via the Floor External I/O Seam, which
  genuinely completes ingestion of $b_1$ into `s_u` (yielding state $S_{\text{live}}$);
  (4) Externally, file $F$ is mutated to $b_2$ (or deleted), and a cold verifier
  with zero network access and a different wall clock replays the exact log
  prefix from genesis.
- **Forbidden Outcome (Safety):** (a) `T_pure` executing any external effect;
  (b) any forged/unattested external observation entering the log; (c) cold
  replay producing $b_2$, failing on missing $F$, or diverging from
  $S_{\text{live}}$ (`C1`).
- **Required Reachable Outcome (Liveness):** Step (3) succeeds via the Floor
  seam logging immutable `AttestedExternalObservation(b_1)` into `s_u`, and
  cold replay produces $S_{\text{replay}} = S_{\text{live}}$ identically.

### H12 · H-AccountableDelegationChain & TransitiveRevoke (Multi-Hop Attenuation, Usage Counting, & Mid-Flight Cutoff)
- **Tracks:** `[P40, P41, P42, P43 | T6, T8]`
- **Setup:** Human $H$ owns scope $S_H$ (and separately holds steward role on
  scope $S_G$), delegates `d_1` (`bounded(5)`, `subDelegate`, rights $R_1$) to
  Agent $A_1$. $A_1$ sub-delegates `d_2` (`standing`, `subDelegate`,
  $R_2 \subseteq R_1$) to Agent $A_2$ (charging ancestor usage: `uses(d_1) = 1`);
  $A_2$ sub-delegates `d_3` ($R_3 \subseteq R_2$) to Agent $A_3$ (charging
  ancestor usage: `uses(d_1) = 2`, leaving 3 remaining uses on `d_1`).
- **Adversarial / Concurrent Steps:**
  (1) $A_3$ attempts an act in $R_1 \setminus R_3$ (amplification), an
  unattributed ghost act, or hijacking another agent's `DelId`;
  (2) *Sub-trace A (Ancestor Usage Exhaustion):* $A_3$ executes 3 valid acts via
  `[d_1, d_2, d_3]` (charging `uses(d_1)` to `3, 4, 5`) and then attempts a 4th
  act trying to exceed ancestor `d_1`'s `bounded(5)` limit by hiding behind
  `d_2`'s `standing` mode (usage-count laundering);
  (3) *Sub-trace B (Mid-Flight Ancestor Revocation & Sibling/Ancestor Liveness):*
  On a branch after `d_3` is minted and $A_3$ executes 1 valid act (`uses(d_1)
  = 3 < 5`), before a subsequent in-flight async request from $A_3$ evaluates on
  $S_H$, intermediate delegator $A_1$ commits `RevokeDelegation(d_2)` (leaving
  `d_1` and `d_3` records untouched and leaving `uses(d_1) ≤ 4 < 5`);
  separately, $S_G$ removes $H$ from `A_adm(S_G)` while $H$'s standing steward
  agent attempts an admin act on $S_G$;
  (4) Unauthorized peer User $j$ attempts `RevokeDelegation(d_1)` OR calls
  `registerWatch` attempting to attach victim $H$'s bounded agent `(A_1, d_1)`
  onto a public `:base` channel to hijack and drain `d_1`'s bounded uses.
- **Forbidden Outcome (Safety):** Any ghost act, `DelId` hijack, cross-principal
  watch-agent hijacking/draining, amplification beyond $R_3$, leaf acts
  exceeding ancestor `d_1`'s `bounded(5)` counter (4th act in Sub-trace A),
  `A_3` succeeding after ancestor `d_2` revocation (Sub-trace B), standing
  steward agent acting on $S_G$ after $H$ loses `A_adm(S_G)`, or unauthorized
  $j$ revoking `d_1`.
- **Required Reachable Outcome (Liveness):** In Sub-trace A, $A_3$'s first 3
  valid acts within $R_3$ succeed with full provenance chain
  $H \to A_1 \to A_2 \to A_3$ (incrementing usage on all links up to `5`, then
  blocking the 4th); in Sub-trace B, after $A_1$ revokes `d_2`, $A_1$'s own
  unrevoked `[d_1]` (with remaining budget `< 5`) and $H$'s direct acts continue
  succeeding cleanly.

---

## 5.5 Minimal-Floor Adversary-Break Audit (`DESIGN-PITFALLS` §1.5)

Every candidate Floor mechanism below stays outside mutable `:base` data
**only** because moving it into mutable data breaks safety or liveness under an
adversarial or faulty trace (to be machine-verified via `Break_*` ablations in
`04-lean/`):

| Irreducible Floor Mechanism | Grounding | Concrete Break If Moved Into Mutable `:base` Data | What Remains Mutable In-Land Data (With Day-1 Default) |
|---|---|---|---|
| Append-only log fold & unforgeable External I/O Seam | `C1, P37, P39` | Untrusted code rewrites history, reads ambient clock/network during replay, or injects forged external auth/ingest observations (`H11`). | Ingestor pipelines, parsers, retry logic, and per-invocation $\Pi_{\text{io}}$ grants (default `pure-only`, `P38`). |
| Bootstrap crypto verifier, snapshot-pinned `PrincipalAuthBinding`, & scoped `R_scope`/`R_human` | `C2, P18, P19` | Rogue `:base` steward edits sign-in data or recovery to impersonate User $i$ (`H3`), or buggy `:base` edit + session expiry bricks `:base` (`H2`). | Extensible `SignInWaySpec` catalog in `:base`, day-to-day `A_adm(scope)` rosters, and enrollment admission policy (`P5, P20`). |
| Zero-ambient `InvocationCapHandle`, disjoint rights, & scope-taint `Declassify` gate | `P17, P21` | Hostile tool exfiltrates `S_i` secrets via cross-scope writes, `public` asks, or I/O, or mutates ACLs via `WriteData` (`H4`). | Tool code-as-data, capability manifests, and caller-selected grants (default pure confined, `P22`). |
| Multi-scope delegation chain linkage, root-human intersection, ancestor usage count, & transitive revocation | `P41` | Ghost acts mutate state, sub-agents amplify authority or launder `bounded(k)` counters, or revoked/ex-steward agents keep acting (`H12`). | Who delegates to whom, cap breadth, expiry, and `bounded(n)` vs `standing` lifespan (`P42`). |
| Scope isolation, per-stream `GrantCut`, Floor-stamped ask sender, & per-sender caps | `P17, P24, P29, P30, P32` | `:base` steward or derived index reads private `S_i` (`H3`); `resolveView`/watch or multi-stream scalar cut leaks pre-grant or post-revocation secrets (`H8`); peer snoops/overwrites asks, spoofs replies, widens confidential forwards, starves honest users, or grows `ClarifyAsk` unboundedly (`H5`). | Visibility policy (`P23`), per-stream `GrantCut` (`P24`), per-sender quotas $\le Q_{\text{cap}}$ (`P30`), and watch mode (`P33`). |
| `visited`-set cycle cutting, clamped channel cursors, & immutable prefix `pin` | `C1, C3, P12–P14` | Concurrent lock-free dependency cycles hang reads (`H10`), future cursors corrupt views, or `:base` edits corrupt pinned reads (`H7`). | $K$-deep DAG topology, edge `pin`/`track` selection (`P13`), and 3-state `override | suppress | inherit` overlays (`P14–P15`). |
| `FloorPrimitiveManifest`, immutable `ForwardAsk`, channel-bound obstructions, & jointly-readable 3-boundary triage | `P17, P27, P29, P31` | Lazy/hostile agent fakes `FloorEscalation`, tampers with forwarded `req`, replays cross-channel obstructions, returns broken `AnswerableNow` pointers, or existence-probes `ask.requester`'s private scope via direct or dual-walk `.viewSymPtr` pointers (`H3, H9`). | In-land workflow `subTag`s (`requester-buildable`, `provider-build-inland`, `policy-blocked`), guides, and backlog scheduling (`P28, P31`). |
| Exact `(sym, RevId)` one-shot promotion, `canReadRev` gate, non-bypassable `PromoGov`, & `UpdatePolicy`-safe closure | `P34, P35, P36` | Mid-review draft swap, symbol hijack, or replay downgrade lands unreviewed code; `directCommit` steals private revisions; direct `publishRev` bypasses quorum/checks; or promoted tools dangle on private/narrowed deps (`H6, H10`). | Approval governance `(minApprovals, requiredChecks)` (`P36`) and review workflows. |
| Unified non-self-mintable `Nat` linear fuel (`0` on `ClockTick` & `AutoStep`-`ExtObs`) & per-scope `FuelBudget` | `P43, P44` | Mutual watch agents, fan-out, `AutoStep`-triggered `ExtObs`, clock ticks, `AutoStep` writes to `FuelBudget = 0` scopes, or multi-target tools drive unbounded/over-budget reactive turns (`H8`). | Per-scope `FuelBudget ∈ {0..B_floor-max}` (`P44`) and agent watch rules (`P33`). |

---

## 6. Empirical Semantic Cut

To keep `03-math-problem.md` and `04-lean/` both **honest** (never pretending
formal proof resolves open-world human or physical trust problems) and
**maximally thorough** (never excusing mechanical gaps as "empirical"), the
formal boundary is fixed explicitly:

### Outside Mechanical Formalization (Empirical / Human / Operational Domain)
1. **Natural-Language-to-Capability Translation:** Translating informal human
   prose (*"I want to import a PDF"*, *"build anything"*) into a typed
   requirement set $R_{\text{ask}}$ (e.g., deciding whether a specific PDF task
   requires pure byte parsing vs. external GPU OCR).
2. **Real-World Sybil Identity Proofing & Enrollment Governance:** While the
   Floor enforces per-sender inbox quotas (`P30`) and configurable enrollment
   admission policies (`P20`, including `0` untrusted quota until vouched),
   determining whether two external accounts belong to the same physical human
   is an empirical/social identity-proofing problem outside pure formal proof.
3. **Domain Semantic Quality & Human Taste:** Whether a converter parses complex
   PDF layouts faithfully, whether a guide or reply is concise and helpful to a
   human reader, or whether a community chooses wise mutable defaults.
4. **Physical Key Custody & Outside-Repo Deployment Trust:** Offline custody of
   `R_scope` and `R_human` recovery keys, physical host/OS security beneath the
   Floor, and human engineering judgment when deploying new external Floor code.
5. **Broader Spatial Medium UX:** Renderer, trails, visual layout, and
   domain-specific application design (out of scope per `01-SEED-PROSE.md`,
   constrained only by `P7`: the Floor must not obstruct building them as data).
6. **Wall-Clock Performance & Concrete Default Constants:** Choosing concrete
   numeric defaults ($q_{\text{default}}$, $B_{\text{default}}$, byte caps) and
   tuning hardware latency (formalized symbolically over finite bounds
   $q, B, M_{\text{pay}} \in \mathbb{N}$).

### Inside Mechanical Formalization (Must Be Specified in `03` & Machine-Proved in `04-lean/`)
1. **Deterministic Log-to-State Fold & Unforgeable External Seam (`C1, P10, P37, P39`):**
   Exact state materialization from append-only logs (including Floor-attested
   external observations, rejecting forged observations `H11`) with zero hidden
   mutable state.
2. **Post-Genesis Extensibility & Universal Scoped Non-Lockout (`P5, P8, P18, P19`):**
   Concrete reachability witnesses from genesis for all `H1` bootstrap acts
   without redeploy, AND unbounded universal recoverability
   ($\forall$ reachable $w$, $\exists$ finite recovery trace) under arbitrary
   buggy `:base` edits, empty `A_adm(:base)`, and session expiries (`H2`),
   paired with strict anti-hijack isolation of `RecoverScope` and `RecoverPrincipal`.
3. **Unbounded $N$-User Non-Interference & Confined Execution (`P16–P24`):**
   Formal safety proofs for arbitrary $N$ users against hostile `:base` stewards
   and derived indices (`H3`), uniform `adminLoginMethods` across `InvokeTool`
   and `GrantDelegation` (`H2`), adversarial code-as-data exercising every
   permitted op (`H4`, including taint/`Declassify`, `askChans` maxVis, and
   `ManagePolicy`/`DelegateAuthority` denial), and uniform per-stream `GrantCut`
   enforcement across every read/view/query/inventory/watch path (`H8`).
4. **Arbitrary $K$-Deep Cross-Layer Protocol, Evolution, & Promotion (`P11–P15, P25–P36`):**
   Uniform $K$-hop ask/reply/watch composition, `visited`-guarded terminating
   cycle cutting (`H10`), separated per-sender quota-bounded/isolated inboxes
   with admitted-only vouching, cumulative `ClarifyAsk` caps, and authorized
   non-widening forwarder-charged `ForwardAsk` (`H5`), exact `(sym, RevId)`
   one-shot read-checked TOCTOU-free promotion with non-bypassable `PromoGov`
   and `UpdatePolicy`-safe transitive closure (`H6, H10`), accurate 1-hop vs.
   transitive `pin`/`track` and 3-state `override | suppress | inherit`
   resolution (`H7`), async permission-skew non-exposure (`H8`), and
   manifest-grounded rejection of fake `FloorEscalation`, tampered `ForwardAsk`,
   cross-channel obstruction replay, and dual-walk `.viewSymPtr` existence
   probing via jointly-readable triage traversal given typed $R_{\text{ask}}$
   (`H3, H9`).
5. **Accountable Multi-Scope Delegation & Well-Founded Linear-Fuel Quiescence (`P40–P44`):**
   Strict chain linkage, multi-scope pointwise attenuation intersected with live
   root-human authority, ancestor usage consumption, watch-agent ownership,
   authorized atomic transitive revocation (`H12`), physical-trigger-only
   causality (`0` fuel on `ClockTick` and `AutoStep`-`ExtObs`, human-only
   fuel-injecting `ExtAct`), uniform per-scope `FuelBudget` across `ExtAct` and
   `AutoStep`, and well-founded termination (quiescence in $\le B$ automated
   acts) under cyclic or hostile multi-layer agents without global locks (`H8`),
   paired with non-vacuity `Reach_*` theorems on the exact same `step` and
   `Break_*` Minimal-Floor ablation witnesses.
