rev: 2
depends_on_rev: 4

# 05 — Clean-Room Derived Softland Implementation Specification

This document translates the machine-proved and red-team-hardened Lean 4 transition kernel (`04-lean/`, `MANIFEST.md` `rev: 4` — `0 sorry`, `0 axiom`, `0 partial`, `0 unsafe`, `39,446` lines pure Lean 4 + `Std`) back across the two-way formal dictionary (`03-math-problem.md` `rev: 4`) and product axioms (`02-prose-axioms.md` `rev: 3`) into an implementation-ready specification for Softland's **Irreducible Floor**, **Shared-Ground (`:base`) & Layer Mutable Data Schemas**, **Confined Code-as-Data Execution**, **Accountable Multi-Scope Delegation**, **Bidirectional Cross-Layer RFC / Triage / Promote Protocol**, and **Well-Founded Reactive Quiescence**.

Every data schema, transition gate, watermark formula, digest rule, refusal condition, and query evaluator below is in exact 1-to-1 correspondence with `Softland.step` and the pure query projections (`evalRead`, `evalReadBoundaryObs`, `evalReadInbound`, `resolve`, `resolveAtCursor`, `evalSelfKnowledge`) proved in `Softland/Model.lean` and audited in `Softland/RedTeamCheck.lean` (`CE1..CE11`).

---

## §1 · System Architecture, Log-Fold Determinism, & Non-Conflated Stream / Scope / Layer Model (`C1..C3`, `P1..P5`, `P9`)

### 1.1 Architectural Commitments & Execution Model

1. **Append-Only Log Is Truth (`C1`):** All state enters Softland exclusively by appending immutable, home-stream-tagged events `(LogId, CommittedEvent)` to append-only logs. Every stream's materialized state is a pure deterministic left fold (`foldLocal`) of that stream's own event prefix alone, with zero hidden out-of-log state, zero ambient wall-clock reads, and zero physical I/O calls during folding.
2. **Parameterized Spectrums + One Mutable Default, Minimal Irreducible Floor (`C2`):** Wherever two principals, groups, layers, or tools could legitimately want different policies, the Floor exposes a single parameterized data structure inside Softland's mutable log-backed state initialized to one explicit day-1 default (`d_0`). The **Floor** (deployed Clojure code outside Softland's mutable data) enforces **only** what must hold when every user, agent, fact, and code-as-data artifact is faulty or actively hostile, plus the cryptographic and I/O bootstrap required before a first in-land fact can be read or trusted.
3. **Lock-Free Independent Layers (`C3`):** Distinct layers and scopes commit events to their home streams and propagate asks, forwards, replies, promotions, revocations, and watch reactions without a global multi-layer synchronous lock. Cross-stream invariants (such as checking boundary clock expiry on sessions/leases, joining delegation link cores with per-scope link slices, or traversing $K$-deep upstream export snapshots) are evaluated via pure read-time / transition-validation joins against current stream-local states.

### 1.2 Unbounded Carrier Identifiers & Strict Non-Conflation of `LogId`, `ScopeId`, & `LayerId` (`M1`, `P5`, `P9`)

All carrier identifiers MUST be implemented over unbounded discrete domains (e.g., arbitrary-precision integers, UUIDs/128-bit+ IDs, or canonical byte/token sequences with decidable equality `=`), never fixed small bit-widths or finite `0..k-1` enums:

| Identifier Type | Carrier Representation | Single Architectural Job | Explicitly Distinct From |
| :--- | :--- | :--- | :--- |
| `PrincipalId` | Unbounded discrete ID (`Nat` / bytes) | Immutable accountability root for a human, group root, or recovery custodian (`P6`). | `SignInWaySpec`, `PrincipalAuthBinding`, `AgentId`, `LayerId`. |
| `AgentId` | Unbounded discrete ID | Identity of a registered automated/delegated actor holding its own keypair, nonce, and fuel (`P8`, `P27`). | `PrincipalId`, `DelegationId`, `InvId`. |
| `ActorId` | Sum type: `Root(PrincipalId) \| Agent(AgentId)` | Unified caller/delegator/delegatee subject across transitions and queries. | `ScopeId`, `LayerId`. |
| `LogId` | Tagged pair `{ kind : Nat, val : Nat }` with strict total order `LogId.lt` | Append-only event persistence & stream-local fold partition (`C1`, `C3`). | `ScopeId` and `LayerId`. |
| `ScopeId` | Unbounded discrete ID | Unit of ACL administration, `Visibility`, `scopeEpoch`, watermarks, `revEpoch`, `scopeArtifacts` (`CanReadDigest`), key-value `data`, 3-state `ov`, `boundaryObs`, watches, and invocation frames (`P9`–`P11`). | `LogId` and `LayerId`. |
| `LayerId` (`NodeId`) | Unbounded discrete ID; `:base` = `v_0` (`⟨0⟩`) | Dependency-graph node owning a disjoint scope fiber $\Sigma(L)$ and layer-scoped recovery anchors (`P1`, `P9`, `P15`, `P30`). | `LogId`, `ScopeId`, `PrincipalId`. |
| `SymbolKey` | Unbounded discrete ID / symbol | Named slot inside scope `data`, `ov`, `anchoredClosure`, and promotion bundles. | `Digest`, `ScopeId`. |
| `ChannelId` | Unbounded discrete ID; `:head` = `ch_0` (`⟨0⟩`) | Named export release cursor on a layer's `expScope` (`P16`). | `DepEdgeMode`, `LayerId`. |
| `Digest` | Untruncated canonical token/byte sequence (`List Nat` / 256-bit cryptographic digest over prefix-free encoding) | Content-addressed identity of an immutable `Artifact` (`P11`, `CE1`). | `SymbolKey`, `PropId`. |
| `WatchId` | Structured 4-tuple `{ srcScope : ScopeId, writeEpoch : Nat, subId : SubId, seq : Nat }` | Globally collision-free reactive watch event identifier (`P27`, `CE6`). | Unstructured `Nat` counters, `SubId`. |
| Auxiliary IDs | `KeyId`, `SessionId`, `DelegationId`, `InboundId`, `TagId`, `PropId`, `CheckId`, `ReqId`, `InvId`, `SubId`, `RegId`, `IssuerId`, `SubjectId`, `PrimId` | Single-purpose discrete identifiers for keys, sessions, delegation links, asks, triage tags, proposals, checks, boundary requests, invocation frames, watch subscriptions, frame registers, external IdP claims, and Floor primitives. | Pairwise disjoint types (never cast or reused across domains). |

#### Stream Partitioning (`LogId`), Scope Fibers (`ScopeId`), & Distinguished `:base` Layer (`LayerId`)

1. **Five Logical Stream Partitions (`LogId`):**
   - **Boundary Stream (`bndLog := ⟨0, 0⟩`):** Folds `BoundaryLocalState` (monotonic attested `clock`, `enrolledPrincipals`, global `enrollPolicy`, active `pendingAuth` challenges, and permanent `usedReqIds` anti-replay tombstones).
   - **Per-Principal Streams (`prinLog(p) := ⟨1, p.val⟩`):** Injective per-principal home log folding `PrinLocalState` (`authBinding`, `prinRecKey`, monotonic `prinNonce`, minted `sessions`, and `heldLinks` where `delegatee == Root(p)`).
   - **Per-Agent Streams (`agentLog(a) := ⟨2, a.val⟩`):** Injective per-agent home log folding `AgentLocalState` (`agentPubKey`, monotonic `agentNonce`, `agentFuel`, and `heldLinks` where `delegatee == Agent(a)`). Helper `actorLog` maps `Root(p) -> prinLog(p)` and `Agent(a) -> agentLog(a)`.
   - **Custom Layer & Scope Streams (`isCustomStream(ℓ) := ℓ.kind >= 3`):**
     - Each active layer $L$ designates a custom stream `homeLog_V(L)` (`kind >= 3`) folding its `LayerLocalState` (`NodeLocalState`).
     - Each active scope $\sigma$ designates a custom stream `homeLog_Σ(σ)` (`kind >= 3`) folding its `ScopeLocalState`.
     - *Placement Invariant & Day-1 Default:* `StreamState` indexes `nodes` by `LayerId` and `scopes` by `ScopeId`, and state lookups (`nodeState(L)`, `scopeState(σ)`) verify `ℓ == nst.homeLog` / `ℓ == sst.homeLog`. Day-1 layer creation provisions separate custom `LogId`s for `nodeLog`, `privLog`, `expLog`, and `inbLog`, while multiple custom entities may also share a custom `LogId` (`kind >= 3`) without state collision (`MatPlacementWF`, verified in `RedTeamCheck.minStreamConfig`).
2. **Per-Layer Disjoint Scope Fiber ($\Sigma(L)$) & Optional Custom Scopes:**
   - Every active layer $L$ owns three distinct canonical scopes with distinct `ScopeRole ∈ {Priv, Exp, Inb}`:
     - `privScope(L)` (`role = Priv`): private working data, private overlay overrides, private artifacts, and scratch execution;
     - `expScope(L)` (`role = Exp`): exported catalog overlay, ordered dependency list `deps`, channel cursors `chanCursor`, self-contained historical `expSnaps`, re-anchored promotion closures `anchoredClosure`, and `proposals`;
     - `inbScope(L)` (`role = Inb`): sender-partitioned cross-layer inbound ask `inbox`, `quota`, `allowReaderAsks`, `readerAskMaxVis`, and layer `cascadeSteps`.
   - Fiber disjointness holds unconditionally across all active layers: `privScope(L) ≠ expScope(L) ≠ inbScope(L)`, and $L_1 \neq L_2 \implies \Sigma(L_1) \cap \Sigma(L_2) = \emptyset$. Because `ScopeLocalState` explicitly stores `owner : LayerId` and `role : ScopeRole`, additional custom scopes owned by $L$ require zero change to `LogId`, `CheckScopeRead`, or `CapMask`.
3. **Status of `:base` (`v_0 := ⟨0⟩`):**
   - `:base` is the distinguished shared-ground genesis layer initialized in `initLocal` with `vis(expScope(:base)) = PublicAuth` (`visPubEpoch = some 0`), `vis(privScope(:base)) = OwnerOnly`, and `vis(inbScope(:base)) = SubmitterAndStewards`.
   - **Zero Special-Case Transition Privilege:** In `step`, `CheckScopeRead`, `resolve`, `evalRead`, `evalReadInbound`, and `evalSelfKnowledge`, `:base` carries **zero** cross-layer read, write, policy, delegation, recovery, or impersonation authority over any independent layer $L \neq \text{:base}$ (`Safe_NoImpersonationByFoundationSteward`, `Safe_RecoveryScopeIsolation`). The **only** two references to `v_0` in the transition kernel are:
     1. Newly created layers `CreateLayer(L_new, ...)` initialize their mutable default dependency list to `[(:base, Track(:head))]` (`[(v_0, Track(ch_0))]`); and
     2. Updating the deployment-wide `EnrollmentPolicy` via `ManagePolicy(σ, SetEnrollPolicy(pol))` requires `σ` to be a `:base` scope (`sst.owner == v_0`) under normal non-recovery authority (`scopeRecNode? == none`), atomically appending `evBndSetEnrollPolicy(bndLog, pol)`.

### 1.3 Committed Event Algebra & Deterministic Stream-Local Fold (`M13`, `M25`)

Every state transition follows a strict two-phase pre-state evaluation and left-fold commit discipline (`Model.lean:2094-2098, 3676`):
1. **Pure Pre-State Validation & Event Generation:** `step(s, lbl)` evaluates all guards and constructs the **entire** non-empty ordered list `evs : List<CommittedEvent>` purely against the immutable pre-state `(s.cfg, s.mat)`. If any guard fails, `step` returns `none` (`0` events committed).
2. **Left-to-Right `commitEvents` Fold:** `commitEvents(s, evs)` tags each event `(eventStream(e), e)`, appends `tagged` to `s.log`, and folds `applyGlobal(s.cfg)` left-to-right across `tagged` starting from `s.mat`.

**Canonical Association-List & Finite-Set Ordering Discipline (`Model.lean:12-48`):**
To guarantee bit-identical state materialization and digest hashing across runtimes (`C1`), all finite sets and finite maps inside `StreamState`, `Artifact`, `CapMask`, and `Visibility` use deterministic list-backed representations rather than unordered hash-table iteration:
- `dedup(xs)`: keeps the **last** occurrence of any duplicate element (`x :: xs -> if x ∈ xs then dedup(xs) else x :: dedup(xs)`).
- `setInsert(x, s)`: `if x ∈ s then s else x :: s`; `setUnion(s1, s2) := s1.foldr(setInsert, s2)`; `setInter(s1, s2) := s1.filter(x => x ∈ s2)`.
- `mapLookup(k, m)`: returns `some(v)` for the **first** `(k', v) ∈ m` with `k == k'` (`none` if absent).
- `mapErase(k, m)`: removes all pairs `(k', _)` with `k == k'`, preserving relative order of remaining entries.
- `mapSet(k, v, m) := (k, v) :: mapErase(k, m)`: **MRU prepend order** (places `(k, v)` at the head and erases prior entries for `k`).
- `MatState.streams`: maintained in strict ascending `LogId.lt` key order via `streamMapSet`.

Each of the **49** `CommittedEvent` constructors carries its target `stream : LogId` (`eventStream(ev)`), and `applyLocal(cfg, ℓ, st, ev)` is a no-op whenever `eventStream(ev) ≠ ℓ`.

#### Helper `bumpScopeEpoch(sst : ScopeLocalState) -> ScopeLocalState`
```text
function bumpScopeEpoch(sst):
  eNew := sst.scopeEpoch + 1
  ch'  := if sst.role == Exp then sst.chanCursor.set(:head, eNew) else sst.chanCursor
  sst1 := { sst with scopeEpoch := eNew, chanCursor := ch' }
  if sst1.role == Exp:
    snap := { ov := sst1.ov, deps := sst1.deps, chanCursor := sst1.chanCursor,
              vis := sst1.vis, admins := sst1.admins,
              scopeArtifacts := sst1.scopeArtifacts, anchoredClosure := sst1.anchoredClosure }
    return { sst1 with expSnaps := sst1.expSnaps.set(eNew, snap) }
  else:
    return sst1
```

#### Complete 49-Constructor `CommittedEvent` Routing & Stream-Local Fold Table

| Home `LogId` | `CommittedEvent` Variant & Payload | Exact `applyLocal` State Transition | Bumps `scopeEpoch`? |
| :--- | :--- | :--- | :---: |
| `bndLog` | `evClockTick(ℓ, tNew)` | Sets `bnd.clock := tNew`; filters `bnd.pendingAuth` to entries with `status ≠ Consumed ∧ tNew < expiresAt`; **preserves `bnd.usedReqIds` unchanged** (`CE5`). | — |
| `bndLog` | `evBndEnroll(ℓ, pNew)` | Inserts `pNew` into `bnd.enrolledPrincipals`. | — |
| `bndLog` | `evBndSetEnrollPolicy(ℓ, newPolicy)` | Sets `bnd.enrollPolicy := newPolicy`. | — |
| `bndLog` | `evAuthReq(ℓ, ch)` | Filters `bnd.pendingAuth` to `status ≠ Consumed ∧ bnd.clock < expiresAt`, sets `pendingAuth[ch.reqId] := ch`, and permanently inserts `ch.reqId` into `bnd.usedReqIds` (`CE5`). | — |
| `bndLog` | `evAuthObsVerified(ℓ, reqId)` | Sets `bnd.pendingAuth[reqId].status := Verified` (if present). | — |
| `bndLog` | `evAuthObsFailed(ℓ, reqId)` | Erases `reqId` from `bnd.pendingAuth` (reclaiming slot); **preserves `bnd.usedReqIds`** (`CE5`). | — |
| `bndLog` | `evAuthConsumed(ℓ, reqId)` | Sets `bnd.pendingAuth[reqId].status := Consumed` (if present). | — |
| `prinLog(p)` | `evInitPrincipal(ℓ, p, bind, pkPrec)` | Initializes `prins[p] := { authBinding := dedup(bind), prinRecKey := pkPrec, prinNonce := 0, sessions := ∅, heldLinks := ∅ }`. | — |
| `prinLog(p)` | `evIncPrinNonce(ℓ, p)` | Increments `prins[p].prinNonce := prinNonce + 1`. | — |
| `prinLog(p)` | `evUpdateAuthBinding(ℓ, p, newRules)` | Sets `prins[p].authBinding := dedup(newRules)`. | — |
| `prinLog(p)` | `evRecoverPrincipal(ℓ, p, newRules, newPkPrec)` | Sets `prins[p].authBinding := dedup(newRules)` and `prins[p].prinRecKey := newPkPrec`. | — |
| `prinLog(p)` | `evSessionMinted(ℓ, p, tok, expiresAt)` | Sets `prins[p].sessions[tok] := expiresAt`. | — |
| `agentLog(a)` | `evRegisterAgent(ℓ, a, pkA)` | Initializes `agents[a] := { agentPubKey := pkA, agentNonce := 0, agentFuel := 0, heldLinks := ∅ }`. | — |
| `agentLog(a)` | `evIncAgentNonce(ℓ, a)` | Increments `agents[a].agentNonce := agentNonce + 1`. | — |
| `agentLog(a)` | `evAddAgentFuel(ℓ, a, delta)` | Sets `agents[a].agentFuel := agentFuel + delta`. | — |
| `agentLog(a)` | `evSpendAgentFuel(ℓ, a, cost)` | Sets `agents[a].agentFuel := agentFuel - cost` (saturating `Nat` subtraction, pre-validated `agentFuel >= cost`). | — |
| `actorLog(del)` | `evLinkCoreCreated(ℓ, delegatee, core)` | Inserts `heldLinks[core.id] := core` on `agents[a]` (if `delegatee = Agent(a)`) or `prins[p]` (if `delegatee = Root(p)`). | — |
| `actorLog(del)` | `evLinkTriggerInc(ℓ, delegatee, linkId)` | Increments `heldLinks[linkId].triggersUsed := triggersUsed + 1` on `delegatee`'s stream. | — |
| `actorLog(del)` | `evLinkGlobalRevoked(ℓ, delegatee, linkId)` | Sets `heldLinks[linkId].globalRevoked := true` on `delegatee`'s stream. | — |
| `homeLog_V(L)` | `evInitNode(ℓ, L, nst)` | Sets `nodes[L] := nst` (`recoveryEpoch = 0`, `recoveryAnchors ≠ []`). | — |
| `homeLog_V(L)` | `evIncRecoveryEpoch(ℓ, L)` | Increments `nodes[L].recoveryEpoch := recoveryEpoch + 1`. | — |
| `homeLog_V(L)` | `evRotateAnchors(ℓ, L, newAnchors)` | Sets `nodes[L].recoveryAnchors := newAnchors`. | — |
| `homeLog_Σ(σ)` | `evInitScope(ℓ, σ, sst)` | Sets `scopes[σ] := sst` (`scopeEpoch = 0`, and `expSnaps[0]` if `role == Exp`). | No (`= 0`) |
| `homeLog_Σ(σ)` | `evRecoverScope(ℓ, σ, newAdmins, resetVis)` | Sets `admins := dedup(newAdmins)`; if `resetVis`, resets `vis := initDefaultVis`, `visPubEpoch := initDefaultVisPub`, `visReaderEpoch := ∅`; calls `bumpScopeEpoch`. | **Yes** |
| `homeLog_Σ(σ)` | `evDataWrite(ℓ, σ, k, val)` | Sets `data[k] := (val, scopeEpoch + 1)` and calls `bumpScopeEpoch`. | **Yes** |
| `homeLog_Σ(σ)` | `evStoreArtifact(ℓ, σ, d, art)` | Sets `scopeArtifacts[d] := (art, scopeEpoch + 1)` and calls `bumpScopeEpoch`. | **Yes** |
| `homeLog_Σ(σ)` | `evSetOverlay(ℓ, σ, k, cell, art?)` | Sets `ov[k] := (cell, scopeEpoch + 1)`; if `art? = some (d, art)`, sets `scopeArtifacts[d] := (art, scopeEpoch + 1)`; calls `bumpScopeEpoch`. | **Yes** |
| `homeLog_Σ(σ)` | `evUnoverride(ℓ, σ, k)` | Sets `ov[k] := (Inherit, scopeEpoch + 1)` and calls `bumpScopeEpoch`. | **Yes** |
| `homeLog_Σ(σ)` | `evPublishChannel(ℓ, σ, ch, cursor)` | Sets `chanCursor[ch] := cursor` and calls `bumpScopeEpoch`. | **Yes** |
| `homeLog_Σ(σ)` | `evSetDeps(ℓ, σ, newDeps)` | Sets `deps := newDeps` and calls `bumpScopeEpoch` (capturing `newDeps` in `expSnaps[eNew]`). | **Yes** |
| `homeLog_Σ(σ)` | `evManagePolicy(ℓ, σ, patch)` | Applies `applyPolicyPatch(sst, patch)` (updating watermarks/`revEpoch` as specified in §3.3) and calls `bumpScopeEpoch`. | **Yes** |
| `homeLog_Σ(σ)` | `evScopeLinkSlice(ℓ, σ, linkId, slice)` | Sets `linkSlices[linkId] := slice` (where `slice.grantEpoch` was stamped to `sst.scopeEpoch + 1` at validation [`CE11`]). | No |
| `homeLog_Σ(σ)` | `evScopeLinkRevoke(ℓ, σ, linkId)` | If `linkSlices[linkId]` exists, sets `revokedOnScope := true`; else inserts explicit tombstone `{ mask := CapMask.bot, grantEpoch := scopeEpoch + 1, historyMode := ForwardFromGrantEpoch, revokedOnScope := true }` (`CE2`); increments `revEpoch := revEpoch + 1`. | No |
| `homeLog_Σ(σ)` | `evInboundSubmitted(ℓ, σ, qSender, reqId, rec)` | Sets `inbox[(qSender, reqId)] := rec` (`rec.writeEpoch = scopeEpoch + 1`) and calls `bumpScopeEpoch`. | **Yes** |
| `homeLog_Σ(σ)` | `evInboundClarified(ℓ, σ, qSender, reqId, newPrims, newPay)` | Updates `inbox[(qSender, reqId)]` with `reqPrims := dedup(newPrims)`, `payload := newPay` and calls `bumpScopeEpoch`. | **Yes** |
| `homeLog_Σ(σ)` | `evInboundTriaged(ℓ, σ, qSender, reqId, entry)` | Appends `entry` to `rec.replies`, sets `isOpen := false` if `entry.closedAsk`, and calls `bumpScopeEpoch`. | **Yes** |
| `homeLog_Σ(σ)` | `evProposePromo(ℓ, σ, propId, prop)` | Sets `proposals[propId] := prop`. | No |
| `homeLog_Σ(σ)` | `evRecordPromoCheck(ℓ, σ, propId, chk)` | Inserts `chk` into `proposals[propId].passedChecks`. | No |
| `homeLog_Σ(σ)` | `evApprovePromo(ℓ, σ, propId, approver)` | Inserts `approver` into `proposals[propId].approvals`. | No |
| `homeLog_Σ(σ)` | `evCommitPromo(ℓ, σ, propId, bundle, aClos, kExt)` | With `ePromo := scopeEpoch + 1`: marks `proposals[propId].committed := true`, inserts all `(d, art) ∈ aClos` into `scopeArtifacts` at `ePromo`, sets `ov[k] := (LocalValue(d), ePromo)` for `(k, d) ∈ bundle`, sets `anchoredClosure[k] := (d, ePromo)` for `(k, d) ∈ kExt`, and calls `bumpScopeEpoch`. | **Yes** |
| `homeLog_Σ(σ)` | `evSubscribeWatch(ℓ, σ, sub)` | Sets `watchSubs[sub.subId] := sub`. | No |
| `homeLog_Σ(σ)` | `evUnsubscribeWatch(ℓ, σ, subId)` | Erases `subId` from `watchSubs`. | No |
| `homeLog_Σ(σ)` | `evWatchEmitted(ℓ, σ, wev)` | Sets `wev' := if wev.evId ∈ consumedWatchIds then { wev with consumed := true } else wev`, stores `watchEvents[wev'.evId] := wev'`, and increments `nextWatchSeq := nextWatchSeq + 1`. | No |
| `homeLog_Σ(σ)` | `evWatchConsumed(ℓ, σ, evId)` | Marks `watchEvents[evId].consumed := true` (if present) and permanently inserts `evId` into `consumedWatchIds` (`CE6`). | No |
| `homeLog_Σ(σ)` | `evOpenFrame(ℓ, σ, ctx)` | Sets `invFrames[ctx.invId] := ctx`. | No |
| `homeLog_Σ(σ)` | `evFrameStep(ℓ, σ, invId, newBuf, newTaints)` | Updates `invFrames[invId]` with `frameFuel := frameFuel - 1`, `readBuf := newBuf`, `taintedBy := newTaints`. | No |
| `homeLog_Σ(σ)` | `evCloseFrame(ℓ, σ, invId)` | Erases `invId` from `invFrames`. | No |
| `homeLog_Σ(σ)` | `evScopeBoundaryReq(ℓ, σ, req)` | Sets `boundaryReqs[req.reqId] := req`. | No |
| `homeLog_Σ(σ)` | `evScopeBoundaryObs(ℓ, σ, reqId, payload)` | Marks `boundaryReqs[reqId]` (`fulfilled := true, outcome? := some payload`), sets **dedicated `boundaryObs[reqId] := (payload, scopeEpoch + 1)`** (never touching `sst.data` [`CE7`]), and calls `bumpScopeEpoch`. | **Yes** |

**Stream-Local Fold Equivalence Law (`Safe_ReplayDeterminism`, `Safe_ReplayDeterminism_ColdInterleaving`):**
For every stream $\ell \in \mathcal{L}$ and global log $\Lambda$, `localAt(cfg, materialize(cfg, Λ), ℓ) == foldLocal(cfg, ℓ, projectStream(ℓ, Λ))`. Any two global log interleavings $\Lambda_1, \Lambda_2$ whose per-stream projections agree ($\forall \ell,\ \Lambda_1|_{\ell} = \Lambda_2|_{\ell}$) produce bit-identical `MatState` maps (canonicalized in `LogId.lt` sorted order) and bit-identical outputs across all query functions without executing external I/O or reading system clocks.

---

## §2 · Irreducible Floor Contract (State, Exact Transition Gate Table, Auth/Enrollment/Recovery, & External I/O Seam)

### 2.1 Static Floor Configuration (`Config`) & Cryptographic / Structural Invariants

At each Clojure Floor deployment epoch, the Floor holds an immutable `Config` satisfying `Config.valid == true`:

1. **`FloorPrimitiveManifest` (`F_deployed` / `cfg.uDep : Set PrimId`, `P14`):** Read-only set of primitive identifiers implemented by deployed Floor code. MUST contain at least `uBoot` (`⟨0⟩`, bootstrap digital signature verifier) and `uPure` (`⟨1⟩`, pure total expression evaluator). Universally readable via `evalSelfKnowledge.deployedPrims` and immutable across all in-land transitions (`s'.cfg.uDep == s.cfg.uDep`).
2. **Boundary Attestation Seal Key (`k_bnd : KeyId`, `P13`):** Private sealing key held exclusively by the Floor External I/O & Clock Boundary runtime (`k_bnd ∉ actorKeyPool`). Used solely to seal `.msgClockTick` and `.msgBoundaryObs`; never exposed to any artifact, register, or principal.
3. **External IdP Verification Authority (`extClaimKey(iss, sub) -> PubKey`, `P7`):** Floor cryptographic verifier (e.g., OIDC/JWKS/WebAuthn signature verification) checking external identity provider proofs `extProof` over `.msgExtClaim(dVer, iss, sub, pkEph)`.
4. **Finite Challenge & Session Lifetimes:** `authTTL >= 1` and `sessTTL >= 1` (measured in `bnd.clock` units).
5. **Genesis Seed:** Unique `initPrincipals : List (PrincipalId × List CredRule × PubKey_prinRec)`, `initV0Admins ⊆ initPrincipals`, non-empty `initV0Anchors : List (PrincipalId × PubKey_scopeRec)` (`initV0Anchors ≠ []`, `∀ (p, _) ∈ initV0Anchors, p ∈ initPrincipals`), custom stream IDs `v0NodeLog, v0PrivLog, v0ExpLog, v0InbLog` (`kind >= 3`), and pairwise distinct `[v0PrivScope, v0ExpScope, v0InbScope]`.

#### Domain-Separated `SignableMsg` Envelope (`CE4`, `Model.lean:982-998`)
Every cryptographic signature MUST verify over a strict domain-separated tagged serialization so no signature produced for one action can ever verify for another:
- `MsgEnroll(pNew, initBind, pkPrec)` — self-signed by `pkPrec` during `lblEnrollPrincipal`
- `MsgEnrollSponsor(pSp, prinNonce, layerTarget, pNew)` — signed by sponsor `pSp`'s `BootKey` when `enrollPolicy = StewardSponsored(σS)` (`layerTarget = owner(σS)`) [`CE4`]
- `MsgExtClaim(dVer, iss, sub, pkEph)` — signed/attested by external IdP authority `extClaimKey(iss, sub)` binding the caller's ephemeral public key `pkEph`
- `MsgAuthInit(reqId, p, dVer, iss, sub, pkEph)` — signed by ephemeral `skEph` during `lblAuthInit`
- `MsgAuthDone(p, reqId, tokNew)` — signed by ephemeral `skEph` during `lblAuthComplete`
- `MsgBoot(p, prinNonce, op)` — signed by `BootKey` in `authBinding(p)` for `lblPrincipal`
- `MsgPrinRec(p, prinNonce, newRules, newPkPrec)` — signed by `prinRecKey(p)` solely for `opRecoverPrincipal`
- `MsgScopeRec(layer, recoveryEpoch, op)` — signed by `(p, pkRec) ∈ recoveryAnchors(layer)` for `ScopeRecSig`
- `MsgAnchorPossession(targetLayer, recEpoch, custodian, pubKey)` — signed by `pubKey`'s private key proving key custody on `opCreateNode` (`recEpoch = 0`) and `opRotateRecoveryAnchors` (`recEpoch = nst.recoveryEpoch + 1`)
- `MsgAgentOp(a, agentNonce, chain, op)` — signed by `agentPubKey(a)` for `lblDelegated`
- `MsgAgentRevoke(a, agentNonce, σ?, targetLinkId)` — signed by `agentPubKey(a)` for `lblAgentRevoke`
- `MsgAgentReactive(a, agentNonce, evId, chainAct, rop)` — signed by `agentPubKey(a)` for `lblReactive`
- `MsgBoundaryObs(reqId, prim, outcome)` & `MsgClockTick(tNew)` — sealed exclusively by Floor key `k_bnd`

#### Untruncated Prefix-Free Injective `artifactDigest` (`CE1`, `Model.lean:492-726`)
`artifactDigest(a : Artifact) -> Digest` serializes **all 6** `Artifact` fields and **all 8** `CapMask` fields in exact canonical `List` order (never unordered hash-set/hash-map iteration, preserving `C1` determinism!) using the following exact prefix-free `List<Nat>` sub-encoders from `Model.lean:492-702`:
```text
function encList<T>(enc : T -> List<Nat>, xs : List<T>) -> List<Nat>:
  match xs:
    | []       => [0]
    | x :: rem => 1 :: (enc(x) ++ encList(enc, rem))

function artKindToken(k : ArtKind) -> Nat:
  match k { Operator => 0, Verifier => 1, Schema => 2, Document => 3 }

function toppedPrinTokens(t : ToppedFinset<PrincipalId>) -> List<Nat>:
  match t:
    | AllPrin    => [0]
    | FinSet(ps) => 1 :: encList(fun p => [p.val], ps)

function visTokens(vis : Visibility) -> List<Nat>:
  return (if vis.includeSub then 1 else 0) :: toppedPrinTokens(vis.extraReaders)

function declassTargetTokens(dst : DeclassTarget) -> List<Nat>:
  match dst { ToScope(σ) => [0, σ.val], ToInbox(v) => [1, v.val], ToExtIO(u) => [2, u.val] }

function capMaskTokens(c : CapMask) -> List<Nat>:
  return encList(fun σ => [σ.val],                             c.readScopes)
      ++ encList(fun σ => [σ.val],                             c.writeScopes)
      ++ encList(fun (v, vis) => v.val :: visTokens(vis),      c.emitAskCaps)
      ++ encList(fun u => [u.val],                             c.extIOPrims)
      ++ encList(fun (σ, dst) => σ.val :: declassTargetTokens(dst), c.declassifyEdges)
      ++ encList(fun σ => [σ.val],                             c.delegateScopes)
      ++ encList(fun σ => [σ.val],                             c.managePolicyScopes)
      ++ encList(fun v => [v.val],                             c.triageNodes)

function depRefTokens(pair : (SymbolKey, Option<Digest>)) -> List<Nat>:
  match pair:
    | (k, none)    => [k.val, 0]
    | (k, some(d)) => k.val :: 1 :: encList(fun t => [t], d.tokens)

function valueTokens(v : Value) -> List<Nat>:
  match v:
    | ValNat(n)           => [0, n]
    | ValBytes(tag, len)  => [1, tag, len]   -- concrete raw-bytes runtime: [1, tag, bytes.length] ++ bytes_as_u8_nats
    | ValNone             => [2]
    | ValSome(u)          => 3 :: valueTokens(u)
    | ValPair(v1, v2)     => 4 :: (valueTokens(v1) ++ valueTokens(v2))
    | ValErr              => [5]

function artifactDigest(a : Artifact) -> Digest:
  return Digest {
    tokens := artKindToken(a.kind) :: a.author.val ::
              (encList(fun u => [u.val], a.reqPrims)
               ++ capMaskTokens(a.declCaps)
               ++ encList(depRefTokens, a.depRefs)
               ++ valueTokens(a.payload))
  }
```
*Invariant (`artifactDigest_injective`, `AttackRejected_CE1_DigestCollisionAndTOCTOU`):* Every sub-encoder is strictly prefix-free (`enc(x1) ++ r1 == enc(x2) ++ r2 => x1 == x2 ∧ r1 == r2`), so `artifactDigest(a1) == artifactDigest(a2) => a1 == a2` unconditionally. Never truncate integers modulo $2^{64}$ before encoding, and never omit any `CapMask` coordinate. In a byte-level cryptographic implementation, serialize this exact prefix-free canonical token stream (with raw byte length-prefixing on `ValBytes`) and hash with untruncated 256-bit SHA-256 or BLAKE3.

#### Monotonic Permanent Anti-Replay Tombstones (`usedReqIds` [`CE5`] & `consumedWatchIds` [`CE6`])
1. **`usedReqIds` (`CE5`):** `MatState.reqIdUsed(cfg, M, reqId)` returns `true` iff `reqId ∈ bnd.usedReqIds ∨ reqId ∈ dom(bnd.pendingAuth) ∨ findScopeBoundaryReq(M, reqId).isSome`. `bnd.usedReqIds` is **append-only forever**: when `evClockTick` or `evAuthObsFailed` prunes `pendingAuth` entries to reclaim challenge memory/quota, `usedReqIds` MUST retain `reqId` so historical `lblAuthInit` packets and `BoundaryObs` events can never be replayed (`Safe_AuthInitReqIdPermanentAntiReplay`).
2. **`WatchId` & `consumedWatchIds` (`CE6`):** Every emitted watch event receives structured `WatchId := { srcScope := σSrc, writeEpoch := eWrite, subId := sub.subId, seq := sstSrc.nextWatchSeq + offset }`, and `sstSrc.consumedWatchIds` is **append-only forever**, guaranteeing every `WatchId` fires at most once (`Safe_PermanentWatchSingleConsumption`).

---

### 2.2 Self-Sovereign Identity, Sponsored Enrollment, 2-Phase External Login, & Non-Brickable Scoped Recovery (`M5`, `M15`, `M27`, `M28`)

#### A. Separation of `PrincipalId`, `SignInWaySpec`, & `PrincipalAuthBinding` (`P7`)
1. **`SignInWaySpec`:** An in-land `Artifact` with `kind == Verifier` stored in `scopeArtifacts` (e.g., in `expScope(:base)`), content-addressed by `dVer : Digest`, declaring `reqPrims ⊆ F_deployed` (`reqPrims ≠ []`). A verifier extracts `(dVer, iss : IssuerId, sub : SubjectId)` and **cannot** output a `PrincipalId`.
2. **`VerifierRef` (Strictly Distinct from Layer `DepEdgeMode`, `P7` vs `P16`):**
   - `PinVerifierDigest(d : Digest)` — **day-1 default (`d_0`)**: pins exact verifier digest `d`, immune to `:base` overlay edits (`Safe_NoImpersonationByFoundationSteward`).
   - `TrackVerifierSym(layer : LayerId, ch : ChannelId, key : SymbolKey)` — opt-in live tracking: resolves `key` at `layer`'s exact published channel cursor `chanCursor[ch]` via `resolveAtCursor(cfg, M, Root(p), none, layer, ch, key)`.
3. **`PrincipalAuthBinding` & `PrincipalRecoveryKey`:** Folded on `prinLog(p)`:
   - `authBinding : Set CredRule` where `CredRule := BootKey(PubKey) | ExtClaim(verRef : VerifierRef, iss : IssuerId, sub : SubjectId)`.
   - `resolvedExtClaims(cfg, M, p)` evaluates every `ExtClaim(verRef, iss, sub) ∈ authBinding(p)` to its live `(dVer, iss, sub)` triple.
   - Mutable **solely** by `p` via `opUpdateAuthBinding(newRules)` under `ActiveSess` or `BootSig` (incrementing `prinNonce(p)`), OR via `opRecoverPrincipal(newRules, newPkPrec)` under `PrinRecSig` signed by `prinRecKey(p)` over `MsgPrinRec(p, prinNonce(p), newRules, newPkPrec)` (incrementing `prinNonce(p)`). Neither `:base` stewards nor any `ScopeRecSig` custodian can ever mutate `authBinding(p)`.

#### B. Post-Genesis Principal Enrollment (`lblEnrollPrincipal`, `P6`, `P10`, `CE4`)
- **Day-1 Default (`d0Enroll`):** `OpenSelfEnrollment`.
- **Gate (`lblEnrollPrincipal(pNew, initBind, pkPrec, sigSelf, sponsor?)`):**
  1. Require `pNew ∉ bnd.enrolledPrincipals`.
  2. Require `verifySig(pkPrec, MsgEnroll(pNew, initBind, pkPrec), sigSelf) == true`.
  3. Match `bnd.enrollPolicy`:
     - `OpenSelfEnrollment`: `spEvs := []`.
     - `StewardSponsored(σS)`: require `sponsor? = some (pSp, spProof)`, `scopeState(σS) = some sstS`, `pSp ∈ sstS.admins`, `pSp ∈ bnd.enrolledPrincipals`, and valid `verifySponsorPrinAuth`:
       - `ActiveSess(tok)`: `prins[pSp].sessions[tok] = some expAt ∧ bnd.clock < expAt` (`spEvs := []`);
       - `BootSig(pk, sig)`: `BootKey(pk) ∈ prins[pSp].authBinding ∧ verifySig(pk, MsgEnrollSponsor(pSp, prins[pSp].prinNonce, sstS.owner, pNew), sig)` (`spEvs := [evIncPrinNonce(prinLog(pSp), pSp)]`) [`CE4`].
  4. Commit `spEvs ++ [evBndEnroll(bndLog, pNew), evInitPrincipal(prinLog(pNew), pNew, initBind, pkPrec)]`.

#### C. Verified Two-Phase Ephemeral-Key External Login (`P7`, `CE5`)
Enables cold sign-in by external-IdP-only principals holding zero active session and zero daily `BootKey`, without hijack, replay, or pending-queue DoS:
1. **Phase 1 — `lblAuthInit(reqId, p, dVer, iss, sub, extProof, pkEph, sigInit)`:**
   - Caller generates fresh ephemeral keypair `(pkEph, skEph)`.
   - Floor verifies: `p ∈ bnd.enrolledPrincipals`, `!reqIdUsed(cfg, M, reqId)` (`CE5`), `verifySig(pkEph, MsgAuthInit(reqId, p, dVer, iss, sub, pkEph), sigInit)`, `(dVer, iss, sub) ∈ resolvedExtClaims(cfg, M, p)`, and `∃` stored `Artifact` `verArt` at `dVer` in some scope's `scopeArtifacts` with `verArt.kind == Verifier`, `verArt.reqPrims ≠ []`, and `verArt.reqPrims ⊆ cfg.uDep`, selecting deterministic boundary primitive `uIO := verArt.reqPrims[0]` (the head element of `verArt.reqPrims`, which `BoundaryObs` MUST match via `prim == ch.uIO`).
   - Commits `[evAuthReq(bndLog, PendingAuthChallenge { reqId, targetPrin := p, uIO, dVer, iss, sub, extProof, pkEph, expiresAt := bnd.clock + cfg.authTTL, status := WaitingObs })]` (simultaneously pruning expired/consumed `pendingAuth` challenges and recording `reqId ∈ bnd.usedReqIds`).
   - *Transport Quota Note:* Any physical transport-level pending-challenge rate/slot limit per target principal counts only live `WaitingObs` challenges (`clock < expiresAt`); bogus challenges fail to `AuthFailed` or expire at `clock >= expiresAt`, reclaiming slots immediately while keeping `reqId ∈ usedReqIds`.
2. **Phase 1.5 — `lblBoundary(BoundaryObs(bseal, reqId, prim, outcome))`:**
   - Floor verifies `prim ∈ cfg.uDep`, `verifyBoundarySeal(cfg.kBnd, MsgBoundaryObs(reqId, prim, outcome), bseal)`, `bnd.pendingAuth[reqId] = some ch` with `ch.status == WaitingObs` and `ch.uIO == prim`.
   - If `outcome == AuthVerified(dVer, iss, sub, pkEph)`: requires `(dVer, iss, sub, pkEph) == (ch.dVer, ch.iss, ch.sub, ch.pkEph)` **AND** `verifySig(cfg.extClaimKey(iss, sub), MsgExtClaim(dVer, iss, sub, pkEph), ch.extProof) == true`; commits `[evAuthObsVerified(bndLog, reqId)]`.
   - If `outcome == AuthFailed`: commits `[evAuthObsFailed(bndLog, reqId)]` (erasing `reqId` from `pendingAuth` while preserving `reqId ∈ usedReqIds`). (`DataResult` is rejected on auth challenges.)
3. **Phase 2 — `lblAuthComplete(p, reqId, tokNew, sigEph)`:**
   - Floor verifies `bnd.pendingAuth[reqId] = some ch`, `prins[p] = some pst`, `ch.targetPrin == p`, `ch.status == Verified`, `bnd.clock < ch.expiresAt`, `pst.sessions[tokNew] == none`, `verifySig(ch.pkEph, MsgAuthDone(p, reqId, tokNew), sigEph) == true`, and live `(ch.dVer, ch.iss, ch.sub) ∈ resolvedExtClaims(cfg, M, p)`.
   - Commits `[evAuthConsumed(bndLog, reqId), evSessionMinted(prinLog(p), p, tokNew, bnd.clock + cfg.sessTTL)]`.

#### D. Non-Brickable Layer-Scoped Recovery (`RootRecoveryAnchor` & `ScopeRecSig`, `P30`, `M28`, `CE7`)
- **Per-Layer State (`homeLog_V(L)`):** Non-empty `recoveryAnchors : List (PrincipalId × PubKey)` (`≠ []` invariant across all reachable states) and monotonic `recoveryEpoch : Nat`.
- **Authentication Gate (`lblPrincipal(p, ScopeRecSig(L, pkRec, sig), op)`):**
  - Verifies `L ∈ activeNodes`, `nodeState(L) = some nst` (with `nst.homeLog ∈ dom(M.streams)`), `(p, pkRec) ∈ nst.recoveryAnchors`, and `verifySig(pkRec, MsgScopeRec(L, nst.recoveryEpoch, op), sig) == true`.
  - Grants strictly scoped capability function `capFn(σ) := if σ ∈ [nst.privScope, nst.expScope, nst.inbScope] then some { CapMask.bot with readScopes := Σ(L), writeScopes := Σ(L), managePolicyScopes := Σ(L) } else none` and sets `scopeRecNode? := some L`.
  - Every accepted `ScopeRecSig(L)` transition prepends `evIncRecoveryEpoch(nst.homeLog, L)` (`recoveryEpoch + 1`), permanently invalidating replay of `sig`.
- **Permitted vs. Forbidden Operations under `ScopeRecSig(L)`:**
  - **Exclusive to `ScopeRecSig(L)` (`scopeRecNode? == some L`):**
    1. `opRecoverNode(L, newAdmins, resetVis)`: requires `newAdmins ≠ []`; emits `evRecoverScope` across all 3 scopes `[privScope(L), expScope(L), inbScope(L)]` restoring `admins := dedup(newAdmins)` (and if `resetVis == true`, restoring `vis := initDefaultVis`, `visPubEpoch := initDefaultVisPub`, `visReaderEpoch := []`).
    2. `opRotateRecoveryAnchors(L, newAnchors, possSigs)` (`CE7` — **strictly refused** under normal `ActiveSess`/`BootSig` so a compromised daily admin session can never usurp recovery anchors!): requires `newAnchors ≠ []`, `nst.expScope ∈ cEff.managePolicyScopes`, and for every `(pA, pkA) ∈ newAnchors`: `pA ∈ bnd.enrolledPrincipals` and a valid `AnchorPossessionSig` signed by `pkA`'s private key over `(targetNode := L, recEpoch := nst.recoveryEpoch + 1, custodian := pA, pubKey := pkA)`.
  - **Also Permitted inside $\Sigma(L)$ for Full Functional Repair (`H2`):** `opWriteData`, `opStoreArtifact`, `opSetOverlay`, `opUnoverride`, `opPublishChannel`, `opSetDeps`, and `opManagePolicy` (excluding `SetEnrollPolicy`) strictly on scopes $\sigma \in \Sigma(L)$ (enabling repair of broken `:base` `SignInWaySpec` overlays and policies when all sessions have expired and all stewards are `ExtClaim`-only!).
  - **Strictly Refused (`= none`) under `ScopeRecSig(L)`:** Any operation targeting $\sigma' \notin \Sigma(L)$ or $L' \neq L$, plus `opUpdateAuthBinding`, `opRecoverPrincipal`, `opRegisterAgent`, `opAllocateFuel`, `opSplitFuelToSubAgent`, `opCreateNode`, `SetEnrollPolicy`, delegation create/revoke, artifact invoke/end, external I/O, inbound asks/forwards/clarify/triage, promotion ops, and watch subscribe/unsubscribe (`Safe_RecoveryScopeIsolation`).

---

### 2.3 Floor External I/O & Monotonic Clock Seam (`P13`, `M19`, `M25`, `CE7`, `CE8`)

1. **Outbound Request (`opRequestExternalIO(reqId, σDst, prim, params)`):**
   - Requires `scopeRecNode? == none`, `!reqIdUsed(cfg, M, reqId)` (`CE5`), `scopeState(σDst) = some sstDst`, `capAtScope(σDst) = some cEff`, `prim ∈ cEff.extIOPrims`, `prim ∈ cfg.uDep`, `σDst ∈ cEff.writeScopes`, **AND BOTH** `checkReactiveTaint(.toExtIO(prim))` **AND** `checkReactiveTaint(.toScope(σDst))` (`CE8`).
   - Computes `originHops` (`cascadeSteps(owner(σDst))` on direct/delegated, `hRem - 1` on reactive, `oh` on boundaryObs, `if hb >= 1 then hb - 1 else 0` on artifactOp) and appends `[evScopeBoundaryReq(sstDst.homeLog, σDst, ScopeBoundaryReq { reqId, dstScope := σDst, prim, params, originHops, fulfilled := false, outcome? := none })]`.
2. **Inbound Attested Scope Observation (`lblBoundary(BoundaryObs(bseal, reqId, prim, DataResult(payload)))`):**
   - Requires `prim ∈ cfg.uDep`, `verifyBoundarySeal(cfg.kBnd, MsgBoundaryObs(reqId, prim, DataResult(payload)), bseal)`, `reqId ∉ dom(bnd.pendingAuth)`, and `findScopeBoundaryReq(M, reqId) = some (ℓDst, σDst, sreq)` with `!sreq.fulfilled` and `sreq.prim == prim`.
   - Commits `[evScopeBoundaryObs(ℓDst, σDst, reqId, payload)]`, storing `(payload, scopeEpoch + 1)` in **dedicated `ScopeLocalState.boundaryObs`** (queried via `evalReadBoundaryObs(s, α, chain?, σDst)`, never colliding with or overwriting user keys in `sstDst.data` [`CE7`]), advancing `scopeEpoch`, and minting **zero** fuel (`ΔE_fuel = 0`).
3. **Inbound Monotonic Clock Tick (`lblBoundary(ClockTick(bseal, tNew))`):**
   - Requires `verifyBoundarySeal(cfg.kBnd, MsgClockTick(tNew), bseal)` and strict monotonicity `tNew > bnd.clock`.
   - Commits `[evClockTick(bndLog, tNew)]` (`ΔE_fuel = 0`).

---

### 2.4 Master Top-Level `Label` Transition Gate Summary (`M14`..`M23`)

There are **exactly 9** top-level `Label` entry points into `step(s, lbl)` (zero `:system` ghost oracles). Four of them (`lblDelegated`, `lblAgentRevoke`, `lblReactive`, `lblArtifactOp`) constitute `isAutoLabel(lbl) == true` and MUST strictly decrease `E_fuel(M)` by $\ge 1$:

| `Label` Constructor | `isAuto`? | Auth & Structural Preconditions | Fuel / Nonce / Trigger Accounting | Dispatched Transition |
| :--- | :---: | :--- | :--- | :--- |
| `lblEnrollPrincipal(pNew, initBind, pkPrec, sigSelf, sponsor?)` | No | `pNew` fresh; `sigSelf` valid under `pkPrec`; sponsor check if `StewardSponsored(σS)` (`MsgEnrollSponsor`, `CE4`). | Sponsor `prinNonce + 1` if sponsor used `BootSig`; `ΔE_fuel = 0`. | `evBndEnroll` + `evInitPrincipal`. |
| `lblAuthInit(reqId, p, dVer, iss, sub, extProof, pkEph, sigInit)` | No | `p` active; `!reqIdUsed(reqId)` (`CE5`); `sigInit` valid under `pkEph`; `(dVer, iss, sub) ∈ resolvedExtClaims(p)`; `dVer` is stored `Verifier` with `reqPrims ⊆ uDep` (`≠ []`). | Inserts `reqId ∈ usedReqIds`; `ΔE_fuel = 0`. | `evAuthReq` on `bndLog`. |
| `lblAuthComplete(p, reqId, tokNew, sigEph)` | No | `pendingAuth[reqId]` is `Verified` for `p` with `clock < expiresAt`; `tokNew` fresh on `p`; `sigEph` valid under `ch.pkEph`; live `(dVer, iss, sub) ∈ resolvedExtClaims(p)`. | Marks challenge `Consumed`; `ΔE_fuel = 0`. | `evAuthConsumed` + `evSessionMinted`. |
| `lblPrincipal(p, auth, op)` | No | `PrinRecSig` -> only `opRecoverPrincipal`; `ScopeRecSig(L)` -> `(p, pkRec) ∈ recoveryAnchors(L)` at `recoveryEpoch(L)`, scoped to `Σ(L)`; `ActiveSess` -> `clock < expAt`; `BootSig` -> `BootKey ∈ authBinding(p)` at `prinNonce(p)`. | `prinNonce + 1` on `BootSig`/`PrinRecSig`; `recoveryEpoch + 1` on `ScopeRecSig`; `ΔE_fuel >= 0` (`+delta` only on `opAllocateFuel` / `+fAlloc` on `opBeginInvoke`). | `execCoreOp` (`isDirectHuman = true`). |
| `lblDelegated(a, chain, sess, op)` | **Yes** | `AgentKeySig` over `MsgAgentOp(a, agentNonce, chain, op)`; `chain` non-empty & `noDupList`; `d_1.delegator == Root(p0)`; `collectActiveLinkCores(chain)` succeeds; `execCoreOp` succeeds under `chainRootCapFn(a, p0, chain)` (`CE9`). | `agentNonce(a) + 1`; `agentFuel(a) >= 1 + extraFuel` deducted (`ΔE_fuel = -1`); `triggersUsed + 1` on **every** link in `chain`. | `evIncAgentNonce` + `evSpendAgentFuel` + `evLinkTriggerInc*` + `opEvs`. |
| `lblAgentRevoke(a, sess, σ?, targetLinkId)` | **Yes** | `AgentKeySig` over `MsgAgentRevoke(a, agentNonce, σ?, targetLinkId)`; `agentFuel(a) >= 1`; `lc.delegator == Agent(a) ∨ isLinkAncestorActor(M, Agent(a), targetLinkId)` (`CE10`); if `σ? = some σ`, `σ ∈ lc.scopes` (`CE2`). | `agentNonce(a) + 1`; `agentFuel(a) - 1` (`ΔE_fuel = -1`); **exempt from `evalChain` & `MaxTriggers` (`0` triggers consumed)**. | `evScopeLinkRevoke` (or `evLinkGlobalRevoked` + `evScopeLinkRevoke*`). |
| `lblReactive(evId, a, chainAct, sess, rop)` | **Yes** | `AgentKeySig` over `MsgAgentReactive`; `wev` unconsumed & `evId ∉ consumedWatchIds` (`CE6`); `wev.agent == a`, `wev.hopsRem >= 1`; live `evalChain` & `checkScopeRead` (`wev.writeEpoch >= eMinWatch`) on `wev.watchChain` yielding `pWatch`; `chainAct` non-empty `noDupList` rooted at `Root(pWatch)`; `collectActiveLinkCores(chainAct)` & `execCoreOp` succeed under `reactiveTaintOpt(σSrc)` (`CE6`, `CE9`). | `agentNonce(a) + 1`; `agentFuel(a) >= 1 + extraFuel` deducted (`ΔE_fuel = -1`); `evId` added to `consumedWatchIds`; `triggersUsed + 1` on **every** link in `chainAct`. | `evIncAgentNonce` + `evSpendAgentFuel` + `evWatchConsumed` + `evLinkTriggerInc*` + `opEvs`. |
| `lblArtifactOp(invId, mop)` | **Yes** | Open frame `(ℓHost, σHost, ctx)` exists with `ctx.frameFuel >= 1`; `execArtifactMicroOp` succeeds under `ctx.cap ⊓ liveAuthOnScope` and `checkFrameTaint` (`CE6`, `CE8`). | `ctx.frameFuel - 1` (`ΔE_fuel = -1`). | `evFrameStep` + micro-op events. |
| `lblBoundary(bev)` | No | Valid `k_bnd` `BoundarySeal`; `ClockTick(tNew > clock)` or `BoundaryObs` for `prim ∈ uDep` matching unfulfilled request (+ valid `extClaimKey` sig on `AuthVerified`). | **Mints zero fuel (`ΔE_fuel = 0`)**; preserves `originHops` and `usedReqIds` (`CE5`). | `evClockTick`, `evAuthObsVerified`, `evAuthObsFailed`, or `evScopeBoundaryObs`. |

#### Complete 30-Constructor `CoreOp` Gate, Caller Mode, Extra Fuel, & Event Reference (`Model.lean:922-966, 2853-3497`)

| # | `CoreOp` Constructor | Direct Human Only? | Allowed Under `ScopeRecSig(L)`? | Required `CapMask` / Structural Gate & Reactive Taint Check | `extraFuel` Charged to Agent | Emitted `CommittedEvent`s |
|---:|:---|:---:|:---:|:---|:---:|:---|
| 1 | `opUpdateAuthBinding(newRules)` | **Yes** | No | `rootPrin ∈ enrolledPrincipals`. | `0` | `[evUpdateAuthBinding(prinLog(p), p, newRules)]` |
| 2 | `opRecoverPrincipal(newRules, newPkPrec)` | **Yes (`PrinRecSig` only)** | No | Valid **only** under `lblPrincipal(p, PrinRecSig(pkPrec, sig), ...)` at `prinNonce(p)` (refused in `execCoreOp` under all other auth modes). | `0` | `[evIncPrinNonce(prinLog(p), p), evRecoverPrincipal(prinLog(p), p, newRules, newPkPrec)]` |
| 3 | `opRegisterAgent(aNew, pkA)` | **Yes** | No | `agentState(aNew) == none`. | `0` | `[evRegisterAgent(agentLog(aNew), aNew, pkA)]` |
| 4 | `opAllocateFuel(aTarget, delta)` | **Yes** | No | `agentState(aTarget).isSome`. | `0` | `[evAddAgentFuel(agentLog(aTarget), aTarget, delta)]` |
| 5 | `opSplitFuelToSubAgent(aChild, fSub)` | **Agent only** | No | `caller == Agent(aParent)`, `aChild ≠ aParent`, `agentState(aChild).isSome`, `reactiveTaint? == none` (`CE9b`), `∃ σ ∈ activeScopes, capAtScope(σ).isSome` (`CE9a`). | `fSub` | `[evAddAgentFuel(agentLog(aChild), aChild, fSub)]` |
| 6 | `opCreateNode(vNew, nodeLog, privScope, privLog, expScope, expLog, inbScope, inbLog, anchors, possSigs)` | **Yes** | No | `vNew ∉ activeNodes`, `anchors ≠ []`; all 4 logs have `kind >= 3`; `[privScope, expScope, inbScope]` pairwise distinct and `∉ activeScopes`; `∀ (pA, pkA) ∈ anchors`: `pA ∈ enrolledPrincipals` and valid `AnchorPossessionSig(vNew, recEpoch := 0, pA, pkA)`. | `0` | `[evInitNode(nodeLog, vNew, nst), evInitScope(privLog, privScope, sPriv), evInitScope(expLog, expScope, sExp), evInitScope(inbLog, inbScope, sInb)]` |
| 7 | `opRotateRecoveryAnchors(L, newAnchors, possSigs)` | **Yes (`ScopeRecSig` only)** | **Exclusive (`some L`)** | `scopeRecNode? == some L` (`CE7`), `newAnchors ≠ []`, `expScope(L) ∈ managePolicyScopes`, `checkReactiveTaint(ToScope(expScope(L)))`, `∀ (pA, pkA) ∈ newAnchors`: `pA ∈ enrolledPrincipals` and valid `AnchorPossessionSig(L, recEpoch := nst.recoveryEpoch + 1, pA, pkA)`. | `0` | `[evRotateAnchors(nst.homeLog, L, dedup(newAnchors))]` |
| 8 | `opRecoverNode(L, newAdmins, resetVis)` | **Yes (`ScopeRecSig` only)** | **Exclusive (`some L`)** | `scopeRecNode? == some L`, `newAdmins ≠ []`, all 3 scopes of `L` active. | `0` | `[evRecoverScope(priv), evRecoverScope(exp), evRecoverScope(inb)]` |
| 9 | `opWriteData(σ, k, val)` | No | Yes (`σ ∈ Σ(L)`) | `σ ∈ capAtScope(σ).writeScopes`, `checkReactiveTaint(ToScope(σ))`. | `0` | `evDataWrite(homeLog, σ, k, val) :: wEvs` |
| 10 | `opStoreArtifact(σ, art)` | No | Yes (`σ ∈ Σ(L)`) | `σ ∈ capAtScope(σ).writeScopes`, `art.author == rootPrin`, `checkReactiveTaint(ToScope(σ))`. | `0` | `[evStoreArtifact(homeLog, σ, artifactDigest(art), art)]` |
| 11 | `opSetOverlay(σ, k, cell)` | No | Yes (`σ ∈ {priv,exp}(L)`) | `sst.role != Inb`, `σ ∈ capAtScope(σ).writeScopes`, `checkReactiveTaint(ToScope(σ))`; if `LocalValue(d)`, `lookupReadableArtifact(d) = some art`. | `0` | `evSetOverlay(homeLog, σ, k, cell, art?) :: wEvs` |
| 12 | `opUnoverride(σ, k)` | No | Yes (`σ ∈ {priv,exp}(L)`) | `sst.role != Inb`, `σ ∈ capAtScope(σ).writeScopes`, `checkReactiveTaint(ToScope(σ))`. | `0` | `evUnoverride(homeLog, σ, k) :: wEvs` |
| 13 | `opPublishChannel(L, ch, cursor)` | No | Yes (`L`) | `expScope(L) ∈ managePolicyScopes`, `ch != :head`, `cursor <= sstExp.scopeEpoch`, `checkReactiveTaint(ToScope(expScope(L)))`. | `0` | `[evPublishChannel(sstExp.homeLog, expScope(L), ch, cursor)]` |
| 14 | `opSetDeps(L, newDeps)` | No | Yes (`L`) | `expScope(L) ∈ managePolicyScopes`, `checkReactiveTaint(ToScope(expScope(L)))`, all `(vUp, mode)` valid (`PinSnap <= scopeEpoch`, `PinKeyDigest` readable & in `sstExp.scopeArtifacts`). | `0` | `[evSetDeps(sstExp.homeLog, expScope(L), newDeps)]` |
| 15 | `opManagePolicy(σ, patch)` | No | Yes (`σ ∈ Σ(L)`, except `SetEnrollPolicy`) | `σ ∈ managePolicyScopes`, `checkReactiveTaint(ToScope(σ))`; `SetCascadeSteps` requires all 3 scopes of `owner(σ)` (`CE6`); `SetEnrollPolicy` requires `owner(σ) == :base ∧ scopeRecNode? == none`. | `0` | `[evManagePolicy(...)]` (`×3` on `SetCascadeSteps`; `+ evBndSetEnrollPolicy` on `SetEnrollPolicy`) |
| 16 | `opCreateDelegation(spec)` | No | No | `spec.scopeCapMap ≠ []`, `spec.id` fresh, `spec.delegator == caller`, active `delegatee`, valid `parentLinkId?` (`CE3`), per-slice `delegateScopes` + attenuation + taint (`CE6`), `grantEpoch := scopeEpoch + 1` (`CE11`). | `0` | `evLinkCoreCreated :: evScopeLinkSlice*` |
| 17 | `opRevokeDelegation(σ?, targetLinkId)` | **Yes** (agents use `lblAgentRevoke`) | No | `some σ`: `rootPrin ∈ admins(σ) ∨ ((delegator ∨ ancestor) ∧ σ ∈ lc.scopes)` (`CE2`, `CE10`); `none`: `delegator ∨ ancestor`. | `0` | `[evScopeLinkRevoke]` or `evLinkGlobalRevoked :: evScopeLinkRevoke*` |
| 18 | `opBeginInvoke(invId, σHost, dArt, hReq, fAlloc, argVals, argTaints)` | No | No | `invId` fresh, `σHost ∈ readScopes ∪ writeScopes`, `CanReadDigest(dArt)`, `art.reqPrims ⊆ uDep`, `checkReactiveTaint(ToScope(σHost))`. | `fAlloc` (if agent) | `[evOpenFrame(sstHost.homeLog, σHost, ctx)]` |
| 19 | `opEndInvoke(invId)` | No | No | `capAtScope(σHost).isSome` (`CE9a`), `ctx.caller == caller ∨ (ctx.rootPrin == rootPrin ∧ isDirectHuman)`, `checkReactiveTaint(ToScope(σHost))` (`CE6`). | `0` | `[evCloseFrame(ℓHost, σHost, invId)]` |
| 20 | `opRequestExternalIO(reqId, σDst, prim, params)` | No | No | `!reqIdUsed(reqId)` (`CE5`), `prim ∈ extIOPrims ∩ uDep`, `σDst ∈ writeScopes`, `checkReactiveTaint(ToExtIO(prim)) && checkReactiveTaint(ToScope(σDst))` (`CE8`). | `0` | `[evScopeBoundaryReq(sstDst.homeLog, σDst, req)]` |
| 21 | `opSubmitInbound(vTgt, reqId, reqPrims, payload, _hint, visAsk, allowFwd)` | No | No | `capAtScope(inbScope(vTgt)).emitAskCaps[vTgt] = some maxVis` (`CE2`), `visAsk <= maxVis`, `checkReactiveTaint(ToInbox(vTgt))`, `(rootPrin, reqId)` fresh, Floor `payloadSize` + open-count quota. | `0` | `[evInboundSubmitted(...)]` |
| 22 | `opForwardInbound(vMid, pQSender, origId, vUp, newId)` | No | No | `orig.isOpen`, `vMid ∈ triageNodes`, `orig.vis <= maxVisUp`, `!revokedOnUp` (`CE2`), `(vUp, _) ∈ deps(vMid)`, `consentOrDeclass`, `checkReactiveTaint(ToInbox(vUp))`, `(rootPrin, newId)` fresh + quota. | `0` | `[evInboundSubmitted(sstUpInb.homeLog, ...)]` |
| 23 | `opClarifyInbound(vTgt, pQSender, reqId, newPrims, newPayload)` | **Yes** | No | `rec.isOpen`, `rec.rootSubmitter == rootPrin`, `payloadSize(newPayload) <= maxPayloadUnits`. | `0` | `[evInboundClarified(...)]` |
| 24 | `opTriageInbound(vTgt, pQSender, reqId, triClass, closeFlag)` | No | No | `rec.isOpen`, `vTgt ∈ capAtScope(inbScope(vTgt)).triageNodes`, `checkReactiveTaint(ToScope(inbScope(vTgt)))`, valid `Cat1` / `Cat2` / `Cat3` witness (§4.3). | `0` | `evInboundTriaged :: wEvs` |
| 25 | `opProposePromotion(vTgt, propId, bundle)` | No | No | `bundle ≠ []`, `propId` fresh, `capAtScope(inbScope(vTgt)) = some cInb` with `(vTgt ∈ dom(cInb.emitAskCaps) ∨ expScope(vTgt) ∈ capAtScope(expScope(vTgt)).managePolicyScopes)`, `CanReadDigest` on all bundle digests, `checkReactiveTaint(ToScope(expScope(vTgt)))`. | `0` | `[evProposePromo(...)]` |
| 26 | `opRecordPromoCheck(vTgt, propId, expectedBundle, chk)` | No | No | `!prop.committed`, `expScope(vTgt) ∈ managePolicyScopes`, `prop.bundle == expectedBundle`, `CanReadDigest` on all bundle digests, `checkReactiveTaint(ToScope(expScope(vTgt)))` (`CE6`). | `0` | `[evRecordPromoCheck(...)]` |
| 27 | `opApprovePromotion(vTgt, propId, expectedBundle)` | **Yes** | No | `!prop.committed`, `rootPrin ∈ sstExp.admins`, `prop.bundle == expectedBundle`, `CanReadDigest` on all bundle digests, `checkReactiveTaint(ToScope(expScope(vTgt)))`. | `0` | `[evApprovePromo(...)]` |
| 28 | `opCommitPromotion(vTgt, propId, payloads)` | No | No | `!prop.committed`, `expScope(vTgt) ∈ managePolicyScopes`, `checkReactiveTaint(ToScope(expScope(vTgt)))`, `|approvals ∩ admins| >= quorum`, `requiredChecks ⊆ passedChecks`, `transClosure` succeeds (`CE1`, `CE7`). | `0` | `evCommitPromo :: wEvs` |
| 29 | `opSubscribeWatch(subId, agent, vWatch, watchChain, σSrc, kSrc)` | No | No | `subId` fresh on `σSrc`, `privScope(vWatch) ∈ managePolicyScopes`, live `checkScopeRead(Agent(agent), some watchChain, σSrc)`, owner watch quota, `checkReactiveTaint(ToScope(σSrc))`. | `0` | `[evSubscribeWatch(sstSrc.homeLog, σSrc, sub)]` |
| 30 | `opUnsubscribeWatch(σSrc, subId)` | No | No | `sub.owner == rootPrin ∨ σSrc ∈ capAtScope(σSrc).managePolicyScopes`, `checkReactiveTaint(ToScope(σSrc))` (`CE6`). | `0` | `[evUnsubscribeWatch(sstSrc.homeLog, σSrc, subId)]` |

---

### 2.5 Minimal-Floor Justification Table (`DESIGN-PITFALLS-CLEANROOM §1.5`)

Every state slot and validation gate in the Floor is justified below by the exact machine-checked Lean 4 theorem (`04-lean/`) demonstrating what breaks under an adversarial actor if moved into mutable `:base` data:

| Floor State / Gate | Concrete Adversarial Failure If Moved to Mutable `:base` Data | Proving Lean 4 `Safe_*` / `Reach_*` / `AttackRejected_CE*` Theorems | What Lives as Mutable In-Land Data (`C2` Spectrum + Day-1 Default) |
| :--- | :--- | :--- | :--- |
| Explicit `LogId` routing, stream-local `foldLocal`, `k_bnd` seal on `BoundaryObs`/`ClockTick`, dedicated `boundaryObs` map | Non-deterministic replay across concurrent streams, forged external I/O or auth observations by untrusted actors, or user data overwritten by `ReqId` collisions. | `Safe_ReplayDeterminism`, `Safe_ReplayDeterminism_ColdInterleaving`, `Safe_UnforgedObservations`, `AttackRejected_CE7_AclResolveWatermarkOrAnchorUsurp` | All ingestor logic, data parsers, external API workflows, and schema projections. |
| Permanent `usedReqIds` tombstone set (`CE5`) | After `ClockTick` expires an old attested `AuthInit` challenge, an observer replays the old `lblAuthInit` + `BoundaryObs` to resurrect or hijack authentication. | `Safe_AuthInitReqIdPermanentAntiReplay`, `Safe_NoImpersonationByFoundationSteward`, `AttackRejected_CE5_AuthObsDuplicateReplayResurrection` | `SignInWaySpec` verifier artifacts (`ArtKind.Verifier`) and external IdP configs. |
| Self-sovereign `PrincipalAuthBinding` (`prinNonce`), `extClaimKey` check, `pk_eph`/`sk_eph` 2-phase challenge, `MsgEnrollSponsor` (`CE4`) | Rogue `:base` maintainer edits `:base` sign-in data to impersonate User $i$, hijacks User $i$'s attested login challenge, front-runs sponsored enrollment, or wipes sponsor's `authBinding`. | `Safe_NoImpersonationByFoundationSteward`, `Reach_SelfBoundVerifierLogin`, `AttackRejected_CE4_StewardSponsoredFrontRunOrWipe` | `VerifierRef` (`PinVerifierDigest` default vs `TrackVerifierSym`), `EnrollmentPolicy` (`OpenSelfEnrollment` default vs `StewardSponsored`). |
| Layer-scoped non-empty `recoveryAnchors(L)` (`recoveryEpoch + 1`) & exclusive `ScopeRecSig` gate on `RotateRecoveryAnchors` (`CE7`) | Corrupted `:base` verifiers + wiped `admins` + expired sessions permanently brick `:base`; or unscoped recovery snoops private layer $L_u$; or compromised daily admin usurps recovery anchors. | `Reach_UniversalScopedRecovery`, `Safe_RecoveryScopeIsolation`, `Safe_RecoveryScopeIsolation_RejectsOutsideScope`, `AttackRejected_CE7_AclResolveWatermarkOrAnchorUsurp` | Day-to-day scope `admins` rosters, `aclGrants`, and anchor custodian rotations. |
| Untruncated prefix-free `artifactDigest` over all `Artifact` + 8 `CapMask` fields (`CE1`) & `CanReadDigest` | Contributor swaps `declassifyEdges`/`emitAskCaps` or high-bit payload without changing digest (TOCTOU backdoor), or steals private artifact `d_sec` by guessing hash. | `artifactDigest_injective`, `Safe_PromotionDigestMatchAntiTOCTOU`, `AttackRejected_CE1_DigestCollisionAndTOCTOU`, `RedTeam_BaselinePitfallsProbes_verified` | All code-as-data `Operator`, `Verifier`, `Schema`, and `Document` payloads and manifests. |
| Zero-ambient `ctx.cap ⊓ cLive`, taint-before-lookup total `mopRead`/`evalExpr`, dual `Declassify` on `mopExternalIO` (`CE8`) & `mopDelegate` (`CE6`) | Untrusted community tool copies private data out, leaks secret bits via missing-key/div-by-zero aborts, exfiltrates tainted params into public `boundaryObs`, or escalates ACLs. | `Safe_ArtifactForbiddenMicroOps`, `Safe_ArtifactCapabilityConfinement`, `Safe_NoUnauthorizedDeclassification_NonInterference`, `Safe_NoUnauthorizedDeclassification_SelectiveNonInterference`, `Safe_NoPolicyEscalationFromWrite`, `AttackRejected_CE8_And_PositiveDualDeclass_verified` | Caller-chosen `CapMask` handles (`CapMask.d0Pure` / `CapMask.d0Local` defaults) and owner-granted `declassifyEdges`. |
| `AgentKeySig` (`agentNonce`), `parentLinkId?` causal lineage (`CE3`), universal `evalChain` (`CE9`), `grantEpoch := scopeEpoch + 1` (`CE11`), `totalStoredLinksCount + 1` defensive revoke (`CE10`) | Forged agent acts, cross-agent `MaxTriggers` sabotage, rogue unsolicited-link revocation, pre-grant secret leakage under `ForwardFromGrantEpoch`, or deep-chain defensive revoke failure. | `evalChain_parentLink_provenance`, `Safe_DelegatedAndReactiveRequireValidEvalChain`, `Safe_DelegationAttenuation`, `Safe_TransitiveRevocation`, `Safe_AncestorDefensiveRevokeCompleteness`, `Safe_DelegationForwardFromGrantEpochExcludesPreGrant`, `AttackRejected_CE3_*`, `CE9a/b_*`, `CE10_*`, `CE11_*` | Multi-scope `scopeCapMap`, `Persistence` (`StandingUntilRevoked` default vs `MaxTriggers(b)`), `leaseExpiry`, `GrantHistoryMode` (`ForwardFromGrantEpoch` default vs `HistoricalFrom(e0)`). |
| Scope-separated `privScope`/`expScope`/`inbScope`, `AclGrant`-compatible `resolve` (`CE7`), non-clamped `PinSnap(t0 <= scopeEpoch)`, `activeLayers.length + 1` cycle cut | Private working overrides leak to export readers, concurrent dependency cycles hang reads, or clamped future `PinSnap(999)` silently drifts with `:head`. | `Safe_ResolutionTotalAndCycleBounded`, `Safe_PinnedPrefixInvariance`, `Safe_UnoverrideRestoresUpstream`, `AttackRejected_CE7_AclResolveWatermarkOrAnchorUsurp` | Arbitrary $K$-deep `deps` (`[(:base, Track(:head))]` default), `PublishChannel` cursors, `DepEdgeMode`, 3-state `OverlayCell` (`Inherit` default). |
| Inbox-scope `emitAskCaps` + tombstones (`CE2`), Floor-measured `payloadSize` per-sender quota, dependency-gated `opForwardInbound`, watermarked `evalReadInbound` (`CE7`) | Revoked agent bypasses inbox block via unrelated scope slice, peer snoops private bug report or starves inbox with fake size `0`, or triage agent forwards private ask to attacker layer. | `evalReadInbound_agent_respects_watermark`, `Safe_InboxSenderIsolation`, `Safe_NoReplySpoofing`, `Safe_PerSenderQuotaNonStarvation`, `AttackRejected_CE2_InboxScopeRevocationBypass` | `allowReaderAsks` (`true` default), `readerAskMaxVis` (`PublicAuth` default), `Visibility` (`SubmitterAndStewards` default), `InboundQuota` (`16`, `1024` defaults). |
| `FloorPrimitiveManifest` (`uDep`), submitter-readable Bucket-1/2 witness check, Bucket-3 `uObs ∈ reqPrims \ uDep` biconditional, `VisSubsumes` promotion re-anchoring | Lazy triage agent fakes Bucket 3 ("requires Clojure deploy") on in-land asks, hands submitter `OwnerOnly` watch pointers, or promoted `:base` tool breaks when contributor narrows source layer. | `Safe_Bucket1ValidVisibleWitness`, `Safe_Bucket3IffUniverseObstruction`, `Safe_PromotionDependencyClosure` | Open Bucket-2 `subTag` vocabulary, triage workflows, target `quorum : Nat` (`0..k`, `1` default), and `requiredChecks` (`∅` default). |
| Structured `WatchId` + `consumedWatchIds` (`CE6`), `min(cascadeSteps, h_parent)` clamp, uniform `checkReactiveTaint` (`CE6`, `CE9b`), strict `Nat` `E_fuel` decrease | Infinite multi-agent reactive ping-pong, manual-only (`cascadeSteps = 0`) layer auto-triggered by external writer, double-fired watch event, or non-public reactive fuel-split covert channel. | `Safe_ReactiveFuelStrictDecrease`, `Safe_ReactiveWellFoundedQuiescence`, `Safe_PermanentWatchSingleConsumption`, `AttackRejected_CE6_*`, `AttackRejected_CE9a_And_CE9b_verified` | Human `AllocateFuel` budgets, `cascadeSteps : Nat` (`8` default; `0` = manual-only), `watchQuota` (`Finite(64)` default), `WatchSub` registrations. |

---

## §3 · Shared-Ground (`:base`) & Layer Mutable Data Schemas, Confined Code-as-Data Runtime, & $K$-Deep Dependency Resolution

### 3.1 Core Value, Lattice, Artifact, Overlay, & Dependency Schemas (`M3`..`M7`, `M12`)

#### A. Total Values, Floor Size Function, & Total Pure Expressions (`M12`, `Model.lean:404-472`)
```text
type Value =
  | ValNat(n : Nat)
  | ValBytes(tag : Nat, byteLen : Nat)   -- concrete runtime: raw byte array of length `byteLen`
  | ValNone
  | ValSome(v : Value)
  | ValPair(v1 : Value, v2 : Value)
  | ValErr

function payloadSize(v : Value) -> Nat:
  match v:
    | ValNat(_)             => 1
    | ValBytes(_, byteLen)  => byteLen + 1
    | ValNone               => 1
    | ValSome(inner)        => 1 + payloadSize(inner)
    | ValPair(v1, v2)       => 1 + payloadSize(v1) + payloadSize(v2)
    | ValErr                => 1

type PureOp = Add | Sub | Mul | Div | EqOp
type Expr   = Const(v : Value) | Reg(r : RegId) | Combine(op : PureOp, e1 : Expr, e2 : Expr)
```
**Total Expression Evaluator (`evalExpr(expr, readBuf) -> Value`):**
- `Const(v) -> v`
- `Reg(r) -> readBuf.lookup(r).unwrapOr(ValNone)` (never throws on unbound register!)
- `Combine(op, e1, e2)`: recursively evaluates `v1 := evalExpr(e1, readBuf)`, `v2 := evalExpr(e2, readBuf)`. Helper `extractNat(ValNat(n) | ValSome(ValNat(n))) = some n` (else `none`):
  - `Add / Sub / Mul`: if both yield `some n1, some n2`, returns `ValNat(n1 + n2)` / `ValNat(n1 - n2)` (saturating `0` floor on `Nat`) / `ValNat(n1 * n2)`; else `ValErr`.
  - `Div`: if `some n1, some n2`, returns `if n2 == 0 then ValErr else ValNat(n1 / n2)` (never traps or aborts on division by zero!); else `ValErr`.
  - `EqOp`: returns `ValNat(if v1 == v2 then 1 else 0)`.

#### B. Distributive Product-Lattice `Visibility` & `VisSubsumes` (`M3`, `P10`, `Model.lean:172-241`)
```text
type ToppedFinset<T> = FinSet(elems : List<T>) | AllPrin   -- canonical List order via dedup (C1)

record Visibility {
  includeSub   : Bool
  extraReaders : ToppedFinset<PrincipalId>
}
```
- **Canonical Normalization (`Visibility.norm`):** Any `{ includeSub := _, extraReaders := AllPrin }` normalizes to `{ includeSub := true, extraReaders := AllPrin }` (`PublicAuth`); `FinSet(ps)` deduplicates `ps`.
- **Named Points & Mutable Day-1 Defaults (`d_0`):**
  - `OwnerOnly := { includeSub := false, extraReaders := FinSet(∅) }` (`⊥_vis`; **day-1 default** for `privScope(L)` across all layers and `expScope(L)` for $L \neq \text{:base}$).
  - `SubmitterAndStewards := { includeSub := true, extraReaders := FinSet(∅) }` (**day-1 default** for `inbScope(L)` across all layers and inbound asks).
  - `ScopedSet(P) := { includeSub := false, extraReaders := FinSet(P) }`.
  - `SubmitterAndScoped(P) := { includeSub := true, extraReaders := FinSet(P) }`.
  - `PublicAuth := { includeSub := true, extraReaders := AllPrin }` (`⊤_vis`; **day-1 genesis value** for `expScope(:base)` with `visPubEpoch = some 0`).
- **Distributive Lattice Operations (`le`, `meet`, `join`):**
  - `le(v1, v2)`: `true` if `v2.extraReaders == AllPrin`; `false` if `v1.extraReaders == AllPrin ∧ v2.extraReaders == FinSet(_)`; `(!v1.includeSub || v2.includeSub) && (P1 ⊆ P2)` when `FinSet(P1), FinSet(P2)`.
  - `meet(v1, v2)`: `v2.norm` if `v1 == AllPrin`; `v1.norm` if `v2 == AllPrin`; `{ includeSub := v1.includeSub && v2.includeSub, extraReaders := FinSet(P1 ∩ P2) }` otherwise.
  - `join(v1, v2)`: `PublicAuth` if either is `AllPrin`; `{ includeSub := v1.includeSub || v2.includeSub, extraReaders := FinSet(P1 ∪ P2) }` otherwise.
- **Read Admissibility (`visAllows`) & Concrete Reader-Set Inclusion (`visSubsumes`):**
  - `visAllows(vis, admins, subLineage, pRead)`: returns `true` if `vis.extraReaders == AllPrin`, else `(pRead ∈ admins) || (vis.includeSub && pRead ∈ subLineage) || (pRead ∈ P0)`.
  - `visSubsumes(vis1, adm1, sub1, vis2, adm2, sub2)`: returns `true` if `vis2.extraReaders == AllPrin`; `false` if `vis1.extraReaders == AllPrin ∧ vis2.extraReaders == FinSet(_)`; else checks concrete reader-set inclusion:
    $$(adm_1 \cup (\text{if } vis_1.\text{includeSub} \text{ then } sub_1 \text{ else } \emptyset) \cup P_1) \;\subseteq\; (adm_2 \cup (\text{if } vis_2.\text{includeSub} \text{ then } sub_2 \text{ else } \emptyset) \cup P_2).$$

#### C. Eight-Coordinate Product Capability Lattice (`CapMask`) & Per-Scope Root Authority (`M4`, `P11`, `P12`, `Model.lean:255-343, 2125-2216`)
```text
type DeclassTarget =
  | ToScope(σ : ScopeId)
  | ToInbox(layer : LayerId)
  | ToExtIO(prim : PrimId)

record CapMask {                                           -- canonical List/assoc-list order (C1, CE1)
  readScopes         : List<ScopeId>
  writeScopes        : List<ScopeId>
  emitAskCaps        : List<(LayerId, Visibility)>
  extIOPrims         : List<PrimId>
  declassifyEdges    : List<(ScopeId, DeclassTarget)>
  delegateScopes     : List<ScopeId>
  managePolicyScopes : List<ScopeId>
  triageNodes        : List<LayerId>
}
```
- **Strict Coordinate Orthogonality (`Safe_NoPolicyEscalationFromWrite`):** Holding `σ ∈ writeScopes` grants **zero** authority in `managePolicyScopes`, `delegateScopes`, `declassifyEdges`, `emitAskCaps`, `extIOPrims`, or `triageNodes`.
- **Lattice Operations:** `CapMask.bot` sets all 8 fields to empty; `CapMask.le`, `CapMask.meet` (`⊓`), and `CapMask.join` (`⊔`) operate componentwise (using `Visibility.le`, pointwise domain intersection + `Visibility.meet`, and domain union + `Visibility.join` on `emitAskCaps`).
- **Confined Day-1 Defaults (`d_0`):**
  - `CapMask.d0Pure(inputs) := { CapMask.bot with readScopes := dedup(inputs) }`.
  - `CapMask.d0Local(σ) := { CapMask.bot with readScopes := {σ}, writeScopes := {σ} }`.
- **Scope-Bounded Authority Ceiling (`scopeMaxAuthority(cfg, M, σ, sst)`) & `rootAuthOnScope(cfg, M, p, σ)`:**
  - Every `AclGrant` stored on scope `σ` is intersected (`CapMask.meet`) with `scopeMaxAuthority(cfg, M, σ, sst)`:
    - `readScopes = writeScopes = delegateScopes = managePolicyScopes = {σ}`
    - `emitAskCaps = if sst.role == Inb then { sst.owner -> PublicAuth } else ∅`
    - `triageNodes = if sst.role == Inb then { sst.owner } else ∅`
    - `extIOPrims = cfg.uDep`
    - `declassifyEdges = { (σ, ToScope(σ')) | σ' ∈ activeScopes } ∪ { (σ, ToInbox(L')) | L' ∈ activeNodes } ∪ { (σ, ToExtIO(u)) | u ∈ cfg.uDep }`
    This guarantees that an ACL admin of `σ` can **never** craft an `AclGrant` on `σ` forging rights over any other scope `σ' ≠ σ`!
  - `rootAuthOnScope(cfg, M, p, σ)` joins four components:
    1. `adminPart`: if `p ∈ sst.admins`, `scopeMaxAuthority` (with `emitAskCaps` joined with `principalReaderAskCaps(cfg, M, p)` across active layers whose `expScope` is readable by `p` and whose `inbScope.allowReaderAsks == true`); else `CapMask.bot`.
    2. `grantPart`: if `sst.aclGrants[p] = some g` with `!g.revoked ∧ withinBound(M.clock + 1, g.leaseExpiry)`, `CapMask.meet(g.mask, scopeMaxAuthority)`; else `CapMask.bot`.
    3. `visReadPart`: if `checkRootScopeReadWatermark(cfg, M, p, σ).isSome`, `{ CapMask.bot with readScopes := {σ} }`; else `CapMask.bot`.
    4. `readerAskPart`: if `sst.role == Inb ∧ sst.allowReaderAsks ∧ p ∈ activePrincipals ∧ checkRootScopeReadWatermark(cfg, M, p, owner(σ).expScope).isSome`, `{ CapMask.bot with emitAskCaps := { sst.owner -> sst.readerAskMaxVis } }`; else `CapMask.bot`.

#### D. Immutable Content-Addressed `Artifact` & Scoped `CanReadDigest` (`M7`, `P11`, `Model.lean:474-490, 2450-2463`)
```text
type ArtKind = Operator | Verifier | Schema | Document

record Artifact {
  kind     : ArtKind
  author   : PrincipalId
  reqPrims : List<PrimId>
  declCaps : CapMask
  depRefs  : List<(SymbolKey, Option<Digest>)>
  payload  : Value
}
```
- **Per-Scope Storage (`scopeArtifacts`) & `CanReadDigest`:** Artifacts are never placed in an unscoped global hash table. `opStoreArtifact(σ, art)` verifies `σ ∈ cEff.writeScopes`, `art.author == rootPrin` (caller's accountability root), and `checkReactiveTaint(ToScope(σ))`, computing `d := artifactDigest(art)` (`CE1`) and storing `scopeArtifacts(σ)[d] := (art, scopeEpoch + 1)`.
- **`lookupReadableArtifact(cfg, M, α, chain?, d) -> Option<Artifact>`:** Scans `σ ∈ M.activeScopes`; returns `some art` for the first scope where `checkScopeRead(cfg, M, α, chain?, σ) == some eMin` AND `sst.scopeArtifacts[d] == some (art, ew)` with `ew >= eMin` (else `none`). `canReadDigest(...) := lookupReadableArtifact(...).isSome`.

#### E. Three-State `OverlayCell`, Release Channels, & `DepEdgeMode` (`M6`, `P16`..`P18`, `Model.lean:379-400, 2971-3035`)
```text
type OverlayCell =
  | Inherit                -- day-1 default (d0OverlayCell): fall through dynamically
  | Suppress               -- explicit local hiding: resolves to none without falling through
  | LocalValue(d : Digest) -- local binding or local override

type DepEdgeMode =
  | Track(ch : ChannelId)                       -- day-1 default: Track(:head) where :head = ch_0
  | PinSnap(t0 : Nat)                           -- validated immutable export-epoch snapshot (t0 <= scopeEpoch)
  | PinKeyDigest(k0 : SymbolKey, d0 : Digest)   -- single-symbol digest pin (matches ONLY k == k0)
```
- **Overlay Mutation Rules (`opSetOverlay`, `opUnoverride`):**
  - Permitted **only** on `role ∈ {Priv, Exp}` (strictly refused if `sst.role == Inb`), requiring `σ ∈ cEff.writeScopes` and `checkReactiveTaint(ToScope(σ))`.
  - When `cell == LocalValue(d)`, `opSetOverlay` requires `lookupReadableArtifact(cfg, M, caller, chain?, d) == some art` (`CanReadDigest`) and passes `some (d, art)` inside `evSetOverlay` so `(art, eNew)` is atomically copied into `σ.scopeArtifacts`!
  - `opUnoverride(σ, k)` sets `ov[k] := (Inherit, scopeEpoch + 1)` (restoring upstream fall-through for `k` without disturbing `Suppress` on any sibling key `k' ≠ k`, `Safe_UnoverrideRestoresUpstream`). Both operations emit watch events on `(σ, k)` at `eWrite = scopeEpoch + 1`.
- **Channel Publication (`opPublishChannel(L, ch, cursor)`):**
  - Requires `expScope(L) ∈ cEff.managePolicyScopes`, `ch ≠ :head` (`ch0` is managed exclusively by `bumpScopeEpoch`), `cursor <= sstExp.scopeEpoch`, and `checkReactiveTaint(ToScope(expScope(L)))`. Appends `evPublishChannel` to `sstExp.homeLog` (bumping `sstExp.scopeEpoch`).
- **Validated Lock-Free Dependency Update (`opSetDeps(L, newDeps)`):**
  - Requires `expScope(L) ∈ cEff.managePolicyScopes` and `checkReactiveTaint(ToScope(expScope(L)))`.
  - Validates every `(vUp, mode) ∈ newDeps` against current materialized state: `vUp` must exist with active `sstUp = scopeState(expScope(vUp))`, and:
    - `Track(_)` -> valid (unresolved channel names cleanly yield `none` at read time);
    - `PinSnap(t0)` -> **MUST satisfy `t0 <= sstUp.scopeEpoch`** (refuses future pins cleanly; never clamps `t0` to `:head`!);
    - `PinKeyDigest(k0, d0)` -> **MUST satisfy `canReadDigest(cfg, M, caller, chain?, d0) && d0 ∈ dom(sstExp.scopeArtifacts)`**.
  - Appends `evSetDeps` to `sstExp.homeLog` (bumping `sstExp.scopeEpoch` and recording `newDeps` inside `expSnaps[eNew]`).

---

### 3.2 Complete Stream-Local Materialized Record Schemas & `d_0` Defaults (`M13`, `Model.lean:1096-1237`)

| Record (Stream Home) | Exact Fields & Types | Genesis / Layer-Creation `d_0` Default & Invariants |
| :--- | :--- | :--- |
| `BoundaryLocalState` (`bndLog`) | `clock : Nat`, `enrolledPrincipals : List<PrincipalId>`, `enrollPolicy : EnrollmentPolicy`, `pendingAuth : Map<ReqId, PendingAuthChallenge>`, `usedReqIds : Set<ReqId>` | `clock = 0`, `enrollPolicy = OpenSelfEnrollment`, `pendingAuth = ∅`, `usedReqIds = ∅` (monotonic append-only, `CE5`). |
| `PrinLocalState` (`prinLog(p)`) | `authBinding : List<CredRule>`, `prinRecKey : PubKey`, `prinNonce : Nat`, `sessions : Map<SessionId, Nat_exp>`, `heldLinks : Map<DelegationId, LinkCore>` | `prinNonce = 0` (monotonic `+1` on `BootSig`/`PrinRecSig`), `sessions = ∅`, `heldLinks = ∅`. |
| `AgentLocalState` (`agentLog(a)`) | `agentPubKey : PubKey`, `agentNonce : Nat`, `agentFuel : Nat`, `heldLinks : Map<DelegationId, LinkCore>` | `agentNonce = 0` (monotonic `+1` on every agent label), `agentFuel = 0`, `heldLinks = ∅`. |
| `LayerLocalState` (`homeLog_V(L)`) | `homeLog : LogId`, `privScope : ScopeId`, `expScope : ScopeId`, `inbScope : ScopeId`, `recoveryAnchors : List<(PrincipalId, PubKey)>`, `recoveryEpoch : Nat` | `recoveryAnchors ≠ []` (invariant), `recoveryEpoch = 0` (monotonic `+1` on `ScopeRecSig(L)`), `homeLog.kind >= 3`. |
| `ScopeLocalState` (`homeLog_Σ(σ)`) | `homeLog : LogId`, `owner : LayerId`, `role : ScopeRole`, `initDefaultVis : Visibility`, `initDefaultVisPub : Option<Nat>`, `scopeEpoch : Nat`, `vis : Visibility`, `visPubEpoch : Option<Nat>`, `visReaderEpoch : Map<PrincipalId, Nat>`, `admins : List<PrincipalId>`, `aclGrants : Map<PrincipalId, AclGrant>`, `revEpoch : Nat`, `linkSlices : Map<DelegationId, ScopeLinkSlice>`, `data : Map<SymbolKey, (Value, Nat)>`, `ov : Map<SymbolKey, (OverlayCell, Nat)>`, `deps : List<(LayerId, DepEdgeMode)>`, `chanCursor : Map<ChannelId, Nat>`, `scopeArtifacts : Map<Digest, (Artifact, Nat)>`, `anchoredClosure : Map<SymbolKey, (Digest, Nat)>`, `expSnaps : Map<Nat, ExpSnapshot>`, `quota : InboundQuota`, `allowReaderAsks : Bool`, `readerAskMaxVis : Visibility`, `inbox : Map<(PrincipalId, InboundId), InboundRecord>`, `quorum : Nat`, `requiredChecks : List<CheckId>`, `proposals : Map<PropId, PromoProposal>`, `cascadeSteps : Nat`, `watchQuota : Bound`, `watchSubs : Map<SubId, WatchSub>`, `watchEvents : Map<WatchId, WatchEvent>`, `consumedWatchIds : Set<WatchId>`, `nextWatchSeq : Nat`, `invFrames : Map<InvId, InvCtx>`, `boundaryReqs : Map<ReqId, ScopeBoundaryReq>`, `boundaryObs : Map<ReqId, (Value, Nat)>` | `scopeEpoch = 0`; `vis = OwnerOnly` (`priv`, non-`:base` `exp`), `PublicAuth` (`visPubEpoch = some 0` on `:base` `exp`), `SubmitterAndStewards` (`inb`); `revEpoch = 0`; `deps = [(:base, Track(:head))]` on new `L ≠ :base` `exp` (`[]` on `:base`); `chanCursor = {:head -> 0}` on `exp` (`∅` otherwise); `expSnaps = {0 -> mkExpSnapshot}` on `exp` (`∅` otherwise); `quota = {Finite(16), Finite(1024)}`; `allowReaderAsks = true`; `readerAskMaxVis = PublicAuth`; `quorum = 1`; `requiredChecks = []`; `cascadeSteps = 8`; `watchQuota = Finite(64)`; `consumedWatchIds = ∅` (monotonic, `CE6`); `nextWatchSeq = 0`; `boundaryObs = ∅` (disjoint from `data`, `CE7`). |

#### Exact `mkInitialScopeState`, `:base` Genesis (`initLocal`), & `opCreateNode` Initialization (`Model.lean:1194-1237, 1418-1459, 1940-1948, 2904-2917`)
```text
function mkInitialScopeState(homeLog : LogId, owner : LayerId, role : ScopeRole,
                             initVis : Visibility, initVisPub : Option<Nat>,
                             admins : List<PrincipalId>, initDeps : List<(LayerId, DepEdgeMode)>)
         -> ScopeLocalState:
  base := ScopeLocalState {
    homeLog := homeLog, owner := owner, role := role,
    initDefaultVis := initVis, initDefaultVisPub := initVisPub,
    scopeEpoch := 0, vis := initVis, visPubEpoch := initVisPub, visReaderEpoch := [],
    admins := dedup(admins), aclGrants := [], revEpoch := 0, linkSlices := [],
    data := [], ov := [], deps := initDeps,
    chanCursor := if role == Exp then [(:head, 0)] else [],
    scopeArtifacts := [], anchoredClosure := [], expSnaps := [],
    quota := { maxOpenPerSender := Finite(16), maxPayloadUnits := Finite(1024) },
    allowReaderAsks := true, readerAskMaxVis := PublicAuth, inbox := [],
    quorum := 1, requiredChecks := [], proposals := [],
    cascadeSteps := 8, watchQuota := Finite(64),
    watchSubs := [], watchEvents := [], consumedWatchIds := [], nextWatchSeq := 0,
    invFrames := [], boundaryReqs := [], boundaryObs := []
  }
  return if role == Exp then { base with expSnaps := [(0, mkExpSnapshot(base))] } else base

function initLocal(cfg : Config, ℓ : LogId) -> StreamState:
  bnd := if ℓ == bndLog then
           { clock := 0, enrolledPrincipals := dedup(cfg.initPrincipals.map(·.1)),
             enrollPolicy := OpenSelfEnrollment, pendingAuth := [], usedReqIds := [] }
         else
           { clock := 0, enrolledPrincipals := [], enrollPolicy := OpenSelfEnrollment, pendingAuth := [], usedReqIds := [] }
  prins := foldr (p, bind, pkRec) in cfg.initPrincipals from []:
             if prinLog(p) == ℓ then
               mapSet(p, { authBinding := dedup(bind), prinRecKey := pkRec, prinNonce := 0, sessions := [], heldLinks := [] }, acc)
             else acc
  nodes := if cfg.v0NodeLog == ℓ then
             [(v_0, { homeLog := cfg.v0NodeLog, privScope := cfg.v0PrivScope, expScope := cfg.v0ExpScope,
                      inbScope := cfg.v0InbScope, recoveryAnchors := cfg.initV0Anchors, recoveryEpoch := 0 })]
           else []
  -- Note: independent `if` checks allow any subset of `:base` custom logs to share a `LogId` (`kind >= 3`):
  s0 := []
  s1 := if cfg.v0PrivLog == ℓ then mapSet(cfg.v0PrivScope, mkInitialScopeState(cfg.v0PrivLog, v_0, Priv, OwnerOnly,            none,    cfg.initV0Admins, []), s0) else s0
  s2 := if cfg.v0ExpLog  == ℓ then mapSet(cfg.v0ExpScope,  mkInitialScopeState(cfg.v0ExpLog,  v_0, Exp,  PublicAuth,           some(0), cfg.initV0Admins, []), s1) else s1
  s3 := if cfg.v0InbLog  == ℓ then mapSet(cfg.v0InbScope,  mkInitialScopeState(cfg.v0InbLog,  v_0, Inb,  SubmitterAndStewards, none,    cfg.initV0Admins, []), s2) else s2
  return StreamState { bnd := bnd, prins := prins, agents := [], nodes := nodes, scopes := s3 }
```
- **`:base` Genesis (`initMat(cfg)`) vs. Post-Genesis `opCreateNode(vNew, ...)` Contrast:**
  1. `initMat(cfg)` pre-populates `MatState.streams` (sorted by `LogId.lt`) across `genesisStreams(cfg) := dedup([bndLog, cfg.v0NodeLog, cfg.v0PrivLog, cfg.v0ExpLog, cfg.v0InbLog] ++ cfg.initPrincipals.map(p => prinLog(p)))`. On `:base` (`v_0`), `admins := dedup(cfg.initV0Admins)` (`recoveryAnchors := cfg.initV0Anchors`), `deps := []`, and `v0ExpScope` records `(initDefaultVis := PublicAuth, initDefaultVisPub := some(0))`.
  2. On `opCreateNode(vNew, nodeLog, privScope, privLog, expScope, expLog, inbScope, inbLog, anchors, possSigs)` executed by direct human `rootPrin`:
     - `nst := LayerLocalState { homeLog := nodeLog, privScope, expScope, inbScope, recoveryAnchors := dedup(anchors), recoveryEpoch := 0 }`
     - `sPriv := mkInitialScopeState(privLog, vNew, Priv, OwnerOnly,            none, [rootPrin], [])`
     - `sExp  := mkInitialScopeState(expLog,  vNew, Exp,  OwnerOnly,            none, [rootPrin], [(v_0, Track(:head))])`
     - `sInb  := mkInitialScopeState(inbLog,  vNew, Inb,  SubmitterAndStewards, none, [rootPrin], [])`
     Note that initial scope `admins` on all three scopes is `[rootPrin]` (not `anchors`), and `sExp` records `(initDefaultVis := OwnerOnly, initDefaultVisPub := none)` so `opRecoverNode(..., resetVis := true)` restores `(PublicAuth, some(0))` on `:base` vs. `(OwnerOnly, none)` on user/group layers (`vNew ≠ v_0`).

### 3.3 `PolicyPatch` Semantics, Watermark Stamping, & Atomic 3-Scope `CascadeSteps` (`M16`, `P28`, `P29`, `CE6`, `CE11`)

`opManagePolicy(σ, patch)` requires `σ ∈ cEff.managePolicyScopes` and `checkReactiveTaint(ToScope(σ))`:
1. **`SetAdmins(newAdmins)`:** Sets `admins := dedup(newAdmins)`; if any `p ∈ oldAdmins` is not in `newAdmins`, increments `revEpoch := revEpoch + 1`; calls `bumpScopeEpoch`.
2. **`SetVis(newVisRaw, histMode)` (`Model.lean:1482-1521`):** Normalizes `newVis := newVisRaw.norm` and computes `wStamp := (eNew = sst.scopeEpoch + 1)` if `histMode == ForwardFromGrantEpoch` else `e0` (`HistoricalFrom(e0)`):
   - If `newVis.extraReaders == AllPrin`: preserves existing `visPubEpoch` if already `AllPrin` with `some ep`, else stamps `visPubEpoch := some wStamp`. Computes the exact finite `prevReaders` candidate list:
     ```text
     prevReaders := match sst.vis.extraReaders {
       FinSet(oldPs) => dedup(sst.admins ++ oldPs),
       AllPrin       => mapDom(sst.visReaderEpoch)
     }
     preservedMap := foldr p in prevReaders from []:
       if visAllows(sst.vis, sst.admins, [], p) then mapSet(p, prevVisWatermarkForReader(sst, p), acc) else acc
     ```
     (where `prevVisWatermarkForReader(sst, p)` returns `0` if `p ∈ sst.admins`, else `min` over `[ep | sst.vis.extraReaders == AllPrin ∧ sst.visPubEpoch == some(ep)] ++ [ep | sst.visReaderEpoch[p] == some(ep)]`, or defensive fallback `sst.scopeEpoch + 1` [`CE11`] if empty), setting `visReaderEpoch := preservedMap`; calls `bumpScopeEpoch`.
   - If `newVis.extraReaders == FinSet(newPs)`: sets `visPubEpoch := none`, folds right-to-left over `p ∈ dedup(newPs)` setting `visReaderEpoch := mapSet(p, if visAllows(sst.vis, sst.admins, [], p) then prevVisWatermarkForReader(sst, p) else wStamp, acc)`, and increments `revEpoch := revEpoch + 1` if narrowed from `AllPrin` or if any `p ∈ oldPs` is not in `newPs`. Calls `bumpScopeEpoch`.
3. **`AddAclGrant(grantee, mask, histMode, leaseExpiry)`:** Stores `aclGrants[grantee] := AclGrant { grantee, mask, grantEpoch := sst.scopeEpoch + 1, historyMode := histMode, leaseExpiry, revoked := false }`; calls `bumpScopeEpoch`.
4. **`RevokeAclGrant(grantee)`:** Marks `aclGrants[grantee].revoked := true` (if present), unconditionally increments `revEpoch := revEpoch + 1`, and calls `bumpScopeEpoch`.
5. **`SetQuota(newQuota)` / `SetAllowReaderAsks(allow, maxVis)` / `SetWatchQuota(newWQ)` / `SetQuorum(newQ)` / `SetRequiredChecks(newChks)`:** Updates the corresponding mutable policy field on `sst` and calls `bumpScopeEpoch`.
6. **`SetCascadeSteps(newCS)` (`CE6` Atomic Layer-Wide Update):** Requires caller to hold `managePolicyScopes` and pass `checkReactiveTaint` across **all three** scopes `[privScope(L), expScope(L), inbScope(L)]` of `L = sst.owner`, emitting `[evManagePolicy(priv), evManagePolicy(exp), evManagePolicy(inb)]` atomically so `cascadeSteps` never diverges across a layer's fiber.
7. **`SetEnrollPolicy(pol)`:** Permitted **only** when `sst.owner == :base` (`v_0`) and `scopeRecNode? == none`; emits `[evManagePolicy(sst.homeLog, σ, patch), evBndSetEnrollPolicy(bndLog, pol)]` (note: `applyPolicyPatch` on `evManagePolicy(..., SetEnrollPolicy(pol))` still executes `bumpScopeEpoch(sst)` on `σ`, while `evBndSetEnrollPolicy` updates `bnd.enrollPolicy`).

---

### 3.4 Exact Deterministic Pseudocode for Core Authority Helpers, `CheckScopeRead`, `resolve`, & `evalSelfKnowledge` (`M6`, `M8`, `M24`, `CE7`, `CE11`)

#### A. Core Authority Helpers (`liveAuthOnScope`, `callerRootPrincipal`, `chainRootCapFn`, `capAtScope`) & `CheckScopeRead` (`Model.lean:2135-2302, 2841-2845, 3767-3880`)
```text
function liveAuthOnScope(cfg, M, α : ActorId, chain? : Option<List<DelegationId>>, σ : ScopeId)
         -> Option<(PrincipalId, CapMask)>:
  match (α, chain?):
    | (Root(p), none) =>
        -- CRITICAL INVARIANT: ALWAYS returns `some((p, ...))` for direct root principal `p`
        -- even when `rootAuthOnScope` evaluates to `CapMask.bot` (never return `none` on `CapMask.bot`!)
        return some((p, rootAuthOnScope(cfg, M, p, σ)))
    | (Agent(a), some(C)) =>
        match evalChain(cfg, M, Agent(a), C, σ):
          | some((p0, cEff, _)) => return some((p0, cEff))
          | none                => return none
    | _ => return none

function callerRootPrincipal(cfg, M, α : ActorId, chain? : Option<List<DelegationId>>, σ : ScopeId)
         -> Option<PrincipalId>:
  match (α, chain?):
    | (Root(p), none)     => return some(p)
    | (Agent(a), some(C)) => return evalChain(cfg, M, Agent(a), C, σ).map(fun (p0, _, _) => p0)
    | _                   => return none

function chainRootCapFn(cfg, M, a : AgentId, pReq : PrincipalId,
                        chain : List<DelegationId>, σ : ScopeId) -> Option<CapMask>:
  match evalChain(cfg, M, Agent(a), chain, σ):
    | some((pRoot, cEff, _)) => return if pRoot == pReq then some(cEff) else none
    | none                   => return none
```
**Exact `capAtScope : ScopeId -> Option<CapMask>` Binding Passed into `execCoreOp` Across Caller Contexts:**
1. **`lblPrincipal(p, ActiveSess | BootSig, op)`:** `capAtScope(σ) := some(rootAuthOnScope(cfg, M, p, σ))` (**always `some(...)`, even when `CapMask.bot`**, enabling human `opEndInvoke` and `expScope`-admin `opProposePromotion`).
2. **`lblPrincipal(p, ScopeRecSig(L, ...), op)`:** `capAtScope(σ) := if σ ∈ [privScope(L), expScope(L), inbScope(L)] then some({ CapMask.bot with readScopes := Σ(L), writeScopes := Σ(L), managePolicyScopes := Σ(L) }) else none`.
3. **`lblDelegated(a, chain, sess, op)` (where `chain[0].delegator == Root(p0)`):** `capAtScope(σ) := chainRootCapFn(cfg, M, a, p0, chain, σ)`.
4. **`lblReactive(evId, a, chainAct, sess, rop)` (where `evalChain(..., wev.watchChain, σSrc) = some((pWatch, _, _))`):** `capAtScope(σ) := chainRootCapFn(cfg, M, a, pWatch, chainAct, σ)`.
5. **`mopDelegate(spec)` inside `execArtifactMicroOp`:** `capAtScope(σ) := hLive(σ)` (invoking `execCoreOp` with `caller := ctx.caller, rootPrin := ctx.rootPrin, chain? := ctx.chain?, capAtScope := hLive, isDirectHuman := false, scopeRecNode? := none, reactiveTaint? := none, hopOrigin := ArtifactOp(ctx.hopBudget)`).

```text
function checkRootScopeReadWatermark(cfg, M, p : PrincipalId, σ : ScopeId) -> Option<Nat>:
  sst := M.scopeState(σ) ? return none
  if p ∈ sst.admins:
    return some(0)
  clk := M.clock(cfg)
  grantWms :=
    match sst.aclGrants.lookup(p):
      | some(g) if (!g.revoked) && withinBound(clk + 1, g.leaseExpiry) && (σ ∈ g.mask.readScopes) =>
          [match g.historyMode { ForwardFromGrantEpoch => g.grantEpoch, HistoricalFrom(e0) => e0 }]
      | _ => []
  visWms :=
    if visAllows(sst.vis, sst.admins, [], p):
      cPub := if sst.vis.extraReaders == AllPrin && sst.visPubEpoch == some(ep) then [ep] else []
      cRdr := match sst.visReaderEpoch.lookup(p) { some(ep) => [ep], none => [] }
      cands := cPub ++ cRdr
      if cands.isEmpty then [sst.scopeEpoch + 1] else cands    -- CE11 defensive future-epoch fallback
    else []
  allWms := grantWms ++ visWms
  return if allWms.isEmpty then none else some(min(allWms))

function checkScopeRead(cfg, M, α : ActorId, chain? : Option<List<DelegationId>>, σ : ScopeId) -> Option<Nat>:
  match (α, chain?):
    | (Root(p), none) =>
        return checkRootScopeReadWatermark(cfg, M, p, σ)
    | (Agent(a), some(C)) =>
        (p0, cEff, eChain) := evalChain(cfg, M, Agent(a), C, σ) ? return none
        if σ ∉ cEff.readScopes: return none
        eRoot := checkRootScopeReadWatermark(cfg, M, p0, σ) ? return none
        return some(max(eRoot, eChain))
    | _ => return none

function evalRead(s, α, chain?, σ, _staleEpochHint? := none) -> Option<List<(SymbolKey, (Value, Nat))>>:
  -- Ignores _staleEpochHint? so revoked/narrowed callers never read via historical hints
  eMin := checkScopeRead(s.cfg, s.mat, α, chain?, σ) ? return none
  sst  := s.mat.scopeState(σ) ? return none
  return some(sst.data.filter(fun (_, (_, ew)) => ew >= eMin))

function evalReadBoundaryObs(s, α, chain?, σ) -> Option<List<(ReqId, (Value, Nat))>>:
  -- Dedicated boundary observation projection disjoint from sst.data (CE7)
  eMin := checkScopeRead(s.cfg, s.mat, α, chain?, σ) ? return none
  sst  := s.mat.scopeState(σ) ? return none
  return some(sst.boundaryObs.filter(fun (_, (_, ew)) => ew >= eMin))
```

#### B. Total Cycle-Cutting $K$-Deep Resolution (`resolve`, `resExpKey`, `resolveAtCursor`, `M6`, `M31`, `CE7`)
```text
function resExpKey(cfg, M, α, chain?, k : SymbolKey, fuel : Nat,
                   v : LayerId, t : Nat,
                   ancestors : List<LayerId>, visited : List<(LayerId, Nat)>)
         -> (Option<Digest>, List<CycleDiag>, List<(LayerId, Nat)>):
  if fuel == 0: return (none, [], visited)
  fuel' := fuel - 1
  nst := M.nodeState(v) ? return (none, [], visited)
  sst := M.scopeState(nst.expScope) ? return (none, [], visited)
  if t > sst.scopeEpoch: return (none, [], visited)   -- NEVER clamp future epochs!

  -- Authoritative CheckScopeRead gate (supports BOTH Visibility AND AclGrant readers — CE7!)
  eMin := checkScopeRead(cfg, M, α, chain?, nst.expScope) ? return (none, [], visited)
  _p0  := callerRootPrincipal(cfg, M, α, chain?, nst.expScope) ? return (none, [], visited)
  snap := sst.expSnaps.lookup(t) ? return (none, [], visited)

  -- 1. Inspect 3-state export overlay cell at snapshot epoch t against watermark eMin
  match snap.ov.lookup(k):
    | some((LocalValue(d), ew)) if ew >= eMin => return (some(d), [], visited)
    | some((Suppress, ew))      if ew >= eMin => return (none, [], visited)
    | _ => ()  -- Inherit, unbound, or pre-watermark (ew < eMin): fall through to upstream deps

  -- 2. Ordered left-to-right traversal across snapshot dependency edges
  found?   := none
  diagsAcc := []
  visAcc   := visited
  for (vUp, mode) in snap.deps:
    if found?.isSome: continue
    match mode:
      | PinKeyDigest(k0, d0) =>
          if k == k0:
            match snap.scopeArtifacts.lookup(d0):
              | some((_, ewArt)) if ewArt >= eMin => found? := some(d0)
              | _ => ()
      | Track(ch) =>
          if vUp ∈ ancestors:
            diagsAcc := diagsAcc ++ [BackEdge(v, vUp)]
          else:
            if let some(nstUp) := M.nodeState(vUp):
              if let some(sstUp) := M.scopeState(nstUp.expScope):
                if let some(tUp) := sstUp.chanCursor.lookup(ch):
                  if (vUp, tUp) ∉ visAcc:
                    (resUp, dUp, visNext) :=
                      resExpKey(cfg, M, α, chain?, k, fuel', vUp, tUp,
                                vUp :: ancestors, (vUp, tUp) :: visAcc)
                    found?   := resUp
                    diagsAcc := diagsAcc ++ dUp
                    visAcc   := visNext
      | PinSnap(t0) =>
          if vUp ∈ ancestors:
            diagsAcc := diagsAcc ++ [BackEdge(v, vUp)]
          else:
            if let some(nstUp) := M.nodeState(vUp):
              if let some(sstUp) := M.scopeState(nstUp.expScope):
                if t0 <= sstUp.scopeEpoch && (vUp, t0) ∉ visAcc:   -- non-clamped check
                  (resUp, dUp, visNext) :=
                    resExpKey(cfg, M, α, chain?, k, fuel', vUp, t0,
                              vUp :: ancestors, (vUp, t0) :: visAcc)
                  found?   := resUp
                  diagsAcc := diagsAcc ++ dUp
                  visAcc   := visNext

  if found?.isSome:
    return (found?, diagsAcc, visAcc)

  -- 3. Re-anchored promotion closure fallback (protects promoted deps if upstream narrows later)
  match snap.anchoredClosure.lookup(k):
    | some((dAnc, ewa)) if ewa >= eMin => return (some(dAnc), diagsAcc, visAcc)
    | _ => return (none, diagsAcc, visAcc)

function resolve(cfg, M, α, chain?, σStart : ScopeId, k : SymbolKey) -> (Option<Digest>, List<CycleDiag>):
  -- Step 0: Unconditional start-scope read gate (blocks unauthorized probing of OwnerOnly layers — H10)
  eMinStart := checkScopeRead(cfg, M, α, chain?, σStart) ? return (none, [])
  sstStart  := M.scopeState(σStart) ? return (none, [])
  maxFuel   := M.activeNodes.length + 1
  match sstStart.role:
    | Inb => return (none, [])
    | Exp =>
        (res, diags, _) := resExpKey(cfg, M, α, chain?, k, maxFuel, sstStart.owner, sstStart.scopeEpoch,
                                     [sstStart.owner], [(sstStart.owner, sstStart.scopeEpoch)])
        return (res, diags)
    | Priv =>
        match sstStart.ov.lookup(k):
          | some((LocalValue(d), ew)) if ew >= eMinStart => return (some(d), [])
          | some((Suppress, ew))      if ew >= eMinStart => return (none, [])
          | _ =>
              nst    := M.nodeState(sstStart.owner) ? return (none, [])
              sstExp := M.scopeState(nst.expScope) ? return (none, [])
              (res, diags, _) := resExpKey(cfg, M, α, chain?, k, maxFuel, sstStart.owner, sstExp.scopeEpoch,
                                           [sstStart.owner], [(sstStart.owner, sstExp.scopeEpoch)])
              return (res, diags)

function resolveAtCursor(cfg, M, α, chain?, v : LayerId, ch : ChannelId, k : SymbolKey)
         -> (Option<Digest>, List<CycleDiag>):
  nst    := M.nodeState(v) ? return (none, [])
  sstExp := M.scopeState(nst.expScope) ? return (none, [])
  tCh    := sstExp.chanCursor.lookup(ch) ? return (none, [])
  maxFuel := M.activeNodes.length + 1
  (res, diags, _) := resExpKey(cfg, M, α, chain?, k, maxFuel, v, tCh, [v], [(v, tCh)])
  return (res, diags)
```

#### C. Pure Dependency-Graph DFS & Layer Self-Knowledge (`evalSelfKnowledge`, `P19`, `M24`, `CE7`)
```text
function collectDepCycleDiags(cfg, M, α, chain?, fuel, v, t, ancestors, visited)
         -> (List<CycleDiag>, List<(LayerId, Nat)>):
  -- Traverses snap.deps identically to resExpKey WITHOUT stopping at locally bound symbol keys,
  -- guaranteeing cycle detection even when zero keys are bound or all keys shadow upstream (CE7).
  if fuel == 0: return ([], visited)
  nst  := M.nodeState(v) ? return ([], visited)
  sst  := M.scopeState(nst.expScope) ? return ([], visited)
  if t > sst.scopeEpoch: return ([], visited)
  _eM  := checkScopeRead(cfg, M, α, chain?, nst.expScope) ? return ([], visited)
  snap := sst.expSnaps.lookup(t) ? return ([], visited)
  diagsAcc := []; visAcc := visited
  for (vUp, mode) in snap.deps:
    match mode:
      | PinKeyDigest(_, _) => ()
      | Track(ch) =>
          if vUp ∈ ancestors: diagsAcc := diagsAcc ++ [BackEdge(v, vUp)]
          else if let (some(nstUp), some(sstUp)) := (M.nodeState(vUp), M.nodeState(vUp).bind(n => M.scopeState(n.expScope))):
            if let some(tUp) := sstUp.chanCursor.lookup(ch):
              if (vUp, tUp) ∉ visAcc:
                (dUp, visNext) := collectDepCycleDiags(cfg, M, α, chain?, fuel - 1, vUp, tUp, vUp :: ancestors, (vUp, tUp) :: visAcc)
                diagsAcc := diagsAcc ++ dUp; visAcc := visNext
      | PinSnap(t0) =>
          if vUp ∈ ancestors: diagsAcc := diagsAcc ++ [BackEdge(v, vUp)]
          else if let (some(nstUp), some(sstUp)) := (M.nodeState(vUp), M.nodeState(vUp).bind(n => M.scopeState(n.expScope))):
            if t0 <= sstUp.scopeEpoch && (vUp, t0) ∉ visAcc:
              (dUp, visNext) := collectDepCycleDiags(cfg, M, α, chain?, fuel - 1, vUp, t0, vUp :: ancestors, (vUp, t0) :: visAcc)
              diagsAcc := diagsAcc ++ dUp; visAcc := visNext
  return (diagsAcc, visAcc)

function evalSelfKnowledge(s, α, chain?, σStart : ScopeId) -> Option<SelfKnowledgeReport>:
  _eMin    := checkScopeRead(s.cfg, s.mat, α, chain?, σStart) ? return none
  sstStart := s.mat.scopeState(σStart) ? return none
  candidateKeys := dedup(flatMap (σ, sst) in s.mat.allScopes:
                     if checkScopeRead(s.cfg, s.mat, α, chain?, σ).isSome
                     then dom(sst.ov) ++ dom(sst.anchoredClosure) else [])
  resolvedCatalog := []; keyDiags := []
  for k in candidateKeys:
    (d?, ds) := resolve(s.cfg, s.mat, α, chain?, σStart, k)
    if let some(d) := d?: resolvedCatalog := resolvedCatalog ++ [(k, d)]
    keyDiags := dedup(keyDiags ++ ds)
  maxFuel := s.mat.activeNodes.length + 1
  graphDiags :=
    match sstStart.role:
      | Inb  => []
      | Exp  => collectDepCycleDiags(s.cfg, s.mat, α, chain?, maxFuel, sstStart.owner, sstStart.scopeEpoch,
                                     [sstStart.owner], [(sstStart.owner, sstStart.scopeEpoch)]).1
      | Priv =>
          match s.mat.nodeState(sstStart.owner).bind(n => s.mat.scopeState(n.expScope)):
            | some(sstExp) => collectDepCycleDiags(s.cfg, s.mat, α, chain?, maxFuel, sstStart.owner, sstExp.scopeEpoch,
                                                   [sstStart.owner], [(sstStart.owner, sstExp.scopeEpoch)]).1
            | none => []
  visibleDepSubgraph := filterMap v in s.mat.activeNodes:
    nst    := s.mat.nodeState(v) ? return none
    sstExp := s.mat.scopeState(nst.expScope) ? return none
    _      := checkScopeRead(s.cfg, s.mat, α, chain?, nst.expScope) ? return none
    return some((v, sstExp.deps, sstExp.chanCursor))
  return some(SelfKnowledgeReport {
    resolvedCatalog    := resolvedCatalog,
    visibleDepSubgraph := visibleDepSubgraph,
    cycleDiagnostics   := dedup(keyDiags ++ graphDiags),
    deployedPrims      := s.cfg.uDep
  })
```

---

### 3.5 Confined Code-as-Data Runtime (`BeginInvoke` / `ArtifactMicroOp` / `EndInvoke`, `M12`, `M18`, `M29`, `CE6`, `CE8`, `CE9`)

#### A. Invocation Frame Schema (`InvCtx`) & `opBeginInvoke`
```text
record InvCtx {
  invId     : InvId
  hostScope : ScopeId
  caller    : ActorId
  rootPrin  : PrincipalId
  chain?    : Option<List<DelegationId>>
  digest    : Digest
  cap       : CapMask
  frameFuel : Nat
  hopBudget : Nat
  readBuf   : List<(RegId, Value)>     -- association list: mapLookup takes first match; mopRead updates via mapSet
  taintedBy : List<ScopeId>
}
```
- **`opBeginInvoke(invId, σHost, dArt, hReq, fAlloc, argVals, argTaints)` (`Model.lean:3122-3160`):**
  1. Require `scopeRecNode? == none` and `findOpenFrame(M, invId) == none` (globally fresh `invId` across all active scopes).
  2. Require `scopeState(σHost) = some sstHost`, `capAtScope(σHost) = some cHost` with `(σHost ∈ cHost.readScopes ∨ σHost ∈ cHost.writeScopes)`, `lookupReadableArtifact(cfg, M, caller, chain?, dArt) = some art` (`CanReadDigest`), `art.reqPrims ⊆ cfg.uDep`, and `checkReactiveTaint(ToScope(σHost))`.
  3. Compute `hopBud`: `cascadeSteps(sstHost.owner)` on direct/delegated open; `hRem - 1` on reactive open; `oh` on boundaryObs; `if hb >= 1 then hb - 1 else 0` on nested open.
  4. Initialize `initTaints := if reactiveTaint? == some σT then setInsert(σT, dedup(argTaints)) else dedup(argTaints)`.
  5. Construct the exact `InvCtx` record:
     ```text
     ctx := InvCtx {
       invId     := invId,
       hostScope := σHost,
       caller    := caller,
       rootPrin  := rootPrin,
       chain?    := chain?,
       digest    := dArt,
       cap       := hReq,
       frameFuel := fAlloc,
       hopBudget := hopBud,
       readBuf   := argVals,
       taintedBy := initTaints
     }
     ```
     *Exact Kernel Semantics (`Model.lean:3125-3158`):* `opBeginInvoke` binds `ctx.cap := hReq` directly — it does **not** intersect `hReq` with `art.declCaps` (`art.declCaps` is content-addressed manifest metadata covered by `artifactDigest`), does **not** pre-check `CapMask.le(hReq, cHost)` at open time (dynamic per-target confinement is enforced on every micro-op via `hLive(σ) = ctx.cap ⊓ cLive`), and does **not** restrict `art.kind == Operator`. `ctx.readBuf` is initialized verbatim to `argVals` (`evalExpr` reads `mapLookup(r, readBuf)`, returning the first matching `(r, v)` pair or `ValNone`, while `mopRead` updates via `mapSet(dstReg, readVal, ctx.readBuf)` replacing all prior entries for `dstReg`).
  6. **Fuel Conservation:** If opened by an agent (`!isDirectHuman`), charge `extraAgentFuelCost := fAlloc` (so `lblDelegated`/`lblReactive` requires `agentFuel >= 1 + fAlloc`, deducting `1 + fAlloc` from `agentFuel` and placing `fAlloc` into `ctx.frameFuel` for net `ΔE_fuel = -1`!). If opened by a direct human (`isDirectHuman`), `extraAgentFuelCost := 0`.
  7. Append `[evOpenFrame(sstHost.homeLog, σHost, ctx)]`.

#### B. Zero-Ambient-Authority Micro-Operation Gate (`lblArtifactOp(invId, mop)`)
Requires `findOpenFrame(M, invId) = some (ℓHost, σHost, ctx)` on `ℓHost == sstHost.homeLog` with `ctx.frameFuel >= 1`. At **every** micro-op step, effective authority on any scope $\sigma$ is recomputed dynamically:
$$h_{\text{live}}(\sigma) := \begin{cases} \mathsf{some}(\Gamma.\mathsf{cap} \sqcap c_{\text{live}}) & \text{if } \mathsf{liveAuthOnScope}(\mathsf{cfg}, M, \Gamma.\mathsf{caller}, \Gamma.\mathsf{chain?}, \sigma) = \mathsf{some}(\_, c_{\text{live}}), \\ \mathsf{none} & \text{otherwise.} \end{cases}$$
Thus an artifact has **zero ambient caller or author rights** beyond `ctx.cap`, and mid-invocation revocation or expiry of `ctx.chain?` or caller `aclGrants` takes effect **immediately** on the next micro-op.

**Frame Taint Check (`checkFrameTaint(dst : DeclassTarget) -> Bool`):**
Returns `true` iff for **every** $\sigma_{\text{src}} \in \Gamma.\mathsf{taintedBy}$:
- Either `dst == ToScope(σDst) ∧ σSrc == σDst` (writing back into the exact same scope requires zero declassification),
- **Or** `hLive(σSrc) == some hS ∧ (σSrc, dst) ∈ hS.declassifyEdges`.

| `ArtifactMicroOp` Variant | Exact Guard & Taint / Declassification Check | Emitted Events (`ΔE_fuel = -1`) |
| :--- | :--- | :--- |
| `mopRead(σ, k, dstReg)` | `hLive(σ) = some hS`, `σ ∈ hS.readScopes`, `checkScopeRead(ctx.caller, ctx.chain?, σ) = some eMin`, `scopeState(σ) = some sst`. **Taint-First Rule:** `newTaints := if Visibility.isPublic(sst.vis) then ctx.taintedBy else ctx.taintedBy ∪ {σ}` (**unconditional** before inspecting `k`!). `readVal := match sst.data[k] { some (v, ew) if ew >= eMin => ValSome(v), _ => ValNone }`. | `[evFrameStep(ℓHost, σHost, invId, readBuf[dstReg := readVal], newTaints)]` |
| `mopWrite(σDst, k, expr)` | `hLive(σDst) = some hD`, `σDst ∈ hD.writeScopes`, **`checkFrameTaint(ToScope(σDst))`**. Evaluates total `outVal := evalExpr(expr, ctx.readBuf)` and watch events (`HopOrigin.ArtifactOp(ctx.hopBudget)`). | `[evFrameStep(...), evDataWrite(sstDst.homeLog, σDst, k, outVal)] ++ wEvs` |
| `mopEmitAsk(vTgt, reqId, reqPrims, visAskRaw, allowFwd, expr)` | Evaluates `hLive(nstTgt.inbScope) = some hI` (`CE2`), `hI.emitAskCaps[vTgt] = some maxVis`, `Visibility.le(visAskRaw.norm, maxVis)`, and **`checkFrameTaint(ToInbox(vTgt))` strictly BEFORE evaluating `expr` or quota**; then checks `(ctx.rootPrin, reqId) ∉ dom(sstInb.inbox)` and per-sender open-count + `payloadSize(evalExpr(expr, ctx.readBuf))` quota. | `[evFrameStep(...), evInboundSubmitted(sstInb.homeLog, nstTgt.inbScope, ctx.rootPrin, reqId, inbRec)]` |
| `mopExternalIO(reqId, σDst, prim, expr)` | `!reqIdUsed(cfg, M, reqId)` (`CE5`), `hLive(σDst) = some hD`, `prim ∈ hD.extIOPrims`, `prim ∈ cfg.uDep`, `σDst ∈ hD.writeScopes`, **AND BOTH `checkFrameTaint(ToExtIO(prim))` AND `checkFrameTaint(ToScope(σDst))` (`CE8`)**! Sets `originHops := if ctx.hopBudget >= 1 then ctx.hopBudget - 1 else 0`. | `[evFrameStep(...), evScopeBoundaryReq(sstDst.homeLog, σDst, req)]` |
| `mopDelegate(spec)` | Invokes `execCoreOp(s, caller := ctx.caller, rootPrin := ctx.rootPrin, chain? := ctx.chain?, capAtScope := hLive, isDirectHuman := false, scopeRecNode? := none, reactiveTaint? := none, hopOrigin := ArtifactOp(ctx.hopBudget), op := opCreateDelegation(spec))` **AND** requires **`checkFrameTaint(ToScope(σHost))` AND `∀ (σ, _) ∈ spec.scopeCapMap, checkFrameTaint(ToScope(σ))` (`CE6`)**. | `evFrameStep(...) :: delegationEvs` |
| `mopManagePolicy(σ, patch)` | Refuses `SetEnrollPolicy` and `SetCascadeSteps`; for all other patches requires `hLive(σ) = some hS`, `σ ∈ hS.managePolicyScopes`, and **`checkFrameTaint(ToScope(σ))`**. | `[evFrameStep(...), evManagePolicy(sst.homeLog, σ, patch)]` |
| `mopMutateAuthBinding` / `mopRecoverNode` / `mopForgeObservation` | **Unconditionally refused (`= none`)** regardless of `ctx.cap` (`Safe_ArtifactForbiddenMicroOps`). | Refused (`none`) |

**2-Run Relational Non-Interference Guarantee (`Safe_NoUnauthorizedDeclassification_NonInterference`, `Safe_NoUnauthorizedDeclassification_SelectiveNonInterference`):**
Because `mopRead` adds non-public `σ_priv` to `taintedBy` *before* checking key existence or watermark bounds and returns total `ValSome`/`ValNone` without aborting, `evalExpr` is total (`ValErr` on div-by-0), and every outbound micro-op checks `checkFrameTaint` across *all* affected destinations (`mopDeclassTargets`, including both `ToExtIO(prim)` and `ToScope(σDst)` on `mopExternalIO` [`CE8`]), any two states differing solely inside `σ_priv.data` and `σ_priv`-tainted `readBuf`s produce 100% indistinguishable step outcomes (`none ↔ none`) and low-equivalent post-states whenever any non-`σ_priv` destination lacks an explicit `(σ_priv, dst)` declassification edge.

#### C. Invocation Exit (`opEndInvoke(invId)`, `CE9`)
Requires `scopeRecNode? == none`, `findOpenFrame(M, invId) = some (ℓHost, σHost, ctx)`, **`capAtScope(σHost).isSome` (`CE9a` — ensures a delegated agent closing a frame holds a valid live chain for `a` on `σHost` and cannot pass another agent's chain to burn victim `MaxTriggers`)**, `(ctx.caller == caller ∨ (ctx.rootPrin == rootPrin ∧ isDirectHuman))`, and `checkReactiveTaint(ToScope(σHost))` (`CE6`). Emits `[evCloseFrame(ℓHost, σHost, invId)]` (discarding any remaining `ctx.frameFuel`, so `ΔE_fuel <= 0`).

---

## §4 · Accountable Delegation Algebra, Bidirectional Cross-Layer RFC / Triage / Promote Protocol, & Reactive Quiescence

### 4.1 Multi-Scope Accountable Delegation Algebra (`M8`, `M17`, `M30`, `CE2`, `CE3`, `CE9`..`CE11`)

#### A. Parameterized Bounds, Persistence, Watermark History, & Link Records (`Model.lean:730-807`)
```text
type Bound            = Finite(b : Nat) | Unbounded
type Persistence      = MaxTriggers(b : Nat) | StandingUntilRevoked   -- d_0 = StandingUntilRevoked
type GrantHistoryMode = ForwardFromGrantEpoch | HistoricalFrom(e0 : Nat) -- d_0 = ForwardFromGrantEpoch

function withinBound(n : Nat, bnd : Bound) -> Bool:
  match bnd { Unbounded => true, Finite(b) => n <= b }

record DelegationLinkSpec {
  id             : DelegationId
  delegator      : ActorId
  delegatee      : ActorId
  scopeCapMap    : List<(ScopeId, (CapMask, GrantHistoryMode))>
  canSubdelegate : Bool
  persistence    : Persistence
  leaseExpiry    : Bound
}

record LinkCore {                      -- stored on actorLog(delegatee).heldLinks[id]
  id             : DelegationId
  delegator      : ActorId
  delegatee      : ActorId
  parentLinkId?  : Option<DelegationId>  -- causal lineage (CE3): none for Root, some(dLeaf) for Agent
  scopes         : List<ScopeId>
  canSubdelegate : Bool
  persistence    : Persistence
  triggersUsed   : Nat
  leaseExpiry    : Bound
  globalRevoked  : Bool
}

record ScopeLinkSlice {                -- stored on homeLog_Σ(σ).linkSlices[id]
  mask           : CapMask
  grantEpoch     : Nat                 -- stamped to sst.scopeEpoch + 1 at creation (CE11)
  historyMode    : GrantHistoryMode
  revokedOnScope : Bool
}

function sliceWatermark(sl : ScopeLinkSlice) -> Nat:
  match sl.historyMode { ForwardFromGrantEpoch => sl.grantEpoch, HistoricalFrom(e0) => e0 }
```

#### B. Causal Link Creation & `scopeEpoch + 1` Pre-Grant Exclusion (`opCreateDelegation`, `CE3`, `CE6`, `CE11`)
`opCreateDelegation(spec)` succeeds iff:
1. `scopeRecNode? == none`, `spec.scopeCapMap ≠ []`, `findLinkCore(M, spec.id) == none`, and `spec.delegator == caller`.
2. `spec.delegatee` is active (`agentState(a).isSome` for `Agent(a)`; `p ∈ activePrincipals` for `Root(p)`).
3. **Causal Parent Lineage (`resolveDelegationParentLink`, `CE3`):**
   - If `caller == Root(p)` (`chain? == none`): `parentLinkId? := none`.
   - If `caller == Agent(a)` (`chain? == some C`): let `dLeaf` be `C.last`; require `findLinkCore(M, dLeaf) = some lcLeaf` with `lcLeaf.delegatee == Agent(a)`, `lcLeaf.canSubdelegate == true`, `!lcLeaf.globalRevoked`, `withinBound(M.clock + 1, lcLeaf.leaseExpiry)`, and (`lcLeaf.triggersUsed < b` if `MaxTriggers(b)`); set `parentLinkId? := some(dLeaf)`.
4. **Per-Scope Slice Validation & Strict `scopeEpoch + 1` Stamping (`stepCreateDelegationSlice`, `CE11`):**
   For every `(σ, (reqMask, hMode)) ∈ spec.scopeCapMap`:
   - Require `scopeState(σ) = some sst` and `capAtScope(σ) = some cCaller`;
   - Require `σ ∈ cCaller.delegateScopes` and `CapMask.le(reqMask, cCaller)` (strict attenuation);
   - If `caller == Root(p)` and `p ∉ sst.admins`, require `CapMask.le(reqMask, scopeMaxAuthority(cfg, M, σ, sst))` (prevents a non-admin `AclGrant` holder on `σ` from delegating cross-scope `emitAskCaps` via `σ`);
   - Require `checkReactiveTaint(ToScope(σ))` (`CE6`);
   - Construct `ScopeLinkSlice { mask := reqMask, grantEpoch := sst.scopeEpoch + 1, historyMode := hMode, revokedOnScope := false }`.
   *(Why `sst.scopeEpoch + 1` [`CE11`]: `evScopeLinkSlice` does not increment `sst.scopeEpoch`; all entries already committed on `σ` have `writeEpoch <= sst.scopeEpoch < sst.scopeEpoch + 1`, whereas the very next post-delegation write on `σ` bumps `scopeEpoch` to `sst.scopeEpoch + 1`, guaranteeing zero pre-grant leakage with zero intervening `opManagePolicy` [`Safe_DelegationForwardFromGrantEpochExcludesPreGrant`]!)*
5. Emits `evLinkCoreCreated(actorLog(spec.delegatee), spec.delegatee, lc)` plus `evScopeLinkSlice(sst.homeLog, σ, spec.id, sl)` for each entry.

#### C. Multi-Hop Chain Evaluation (`evalChain`) & Universal Delegated Validation (`CE3`, `CE9`)
```text
function evalChain(cfg, M, α : ActorId, chain : List<DelegationId>, σ : ScopeId)
         -> Option<(PrincipalId, CapMask, Nat)>:
  if chain.isEmpty || !noDupList(chain): return none
  sst := M.scopeState(σ) ? return none
  clk := M.clock(cfg)
  firstCore := M.findLinkCore(chain[0]) ? return none
  p0 := match firstCore.delegator { Root(p) => p, Agent(_) => return none }

  prevDelegatee := Root(p0)
  cAcc          := rootAuthOnScope(cfg, M, p0, σ)
  eAcc          := 0
  for idx in 0 .. chain.length - 1:
    lid := chain[idx]
    lc  := M.findLinkCore(lid) ? return none
    sl  := sst.linkSlices.lookup(lid) ? return none
    connOk := if idx == 0 then lc.parentLinkId?.isNone else (prevDelegatee == lc.delegator)
    subOk  := if idx == chain.length - 1 then true
              else lc.canSubdelegate &&
                   (match M.findLinkCore(chain[idx + 1]) { some(nxt) => nxt.parentLinkId? == some(lid), none => false })
    trigOk := match lc.persistence { MaxTriggers(b) => lc.triggersUsed < b, StandingUntilRevoked => true }
    if !(connOk && subOk && !lc.globalRevoked && !sl.revokedOnScope &&
         withinBound(clk + 1, lc.leaseExpiry) && trigOk):
      return none
    prevDelegatee := lc.delegatee
    cAcc          := CapMask.meet(cAcc, sl.mask)
    eAcc          := max(eAcc, sliceWatermark(sl))

  if prevDelegatee != α: return none
  return some((p0, cAcc, eAcc))
```
- **Universal Leaf & Live-Slice Check Across All 30 `CoreOp`s (`CE9`, `Safe_DelegatedAndReactiveRequireValidEvalChain`):**
  Every `CoreOp` accepted under `lblDelegated(a, chain, ...)` or `lblReactive(evId, a, chainAct, ...)` MUST validate `capAtScope(σ) = some cEff` (which invokes `evalChain(cfg, M, Agent(a), chain, σ)` including `prevDelegatee == Agent(a)`) on at least one active scope:
  - Scope-targeted ops validate `capAtScope(σTarget)`.
  - `opEndInvoke(invId)` validates `capAtScope(σHost).isSome` (`CE9a`).
  - `opSplitFuelToSubAgent(aChild, fSub)` validates `caller == Agent(aParent)`, `scopeRecNode? == none`, **`reactiveTaint? == none` (`CE9b` — blocks non-public watch covert fuel signaling!)**, `aChild ≠ aParent`, `agentState(aChild).isSome`, **AND `∃ σ ∈ M.activeScopes, capAtScope(σ).isSome` (`CE9a`)**, charging `extraFuel := fSub` (so `aParent` spends `1 + fSub` and `aChild` gains `fSub`, `ΔE_fuel = -1`).
  - In addition, `collectActiveLinkCores(cfg, M, chain)` verifies every link in `chain` is active/unexpired/within-`MaxTriggers` and emits `evLinkTriggerInc` for **every** link $d_1 \dots d_m \in \text{chain}$.

#### D. Unbounded $m$-Hop Ancestor & Defensive Revocation (`opRevokeDelegation`, `lblAgentRevoke`, `CE2`, `CE3`, `CE10`)
```text
function totalStoredLinksCount(M : MatState) -> Nat:
  return sum over (_, st) in M.streams:
           (sum over (_, ast) in st.agents: ast.heldLinks.length) +
           (sum over (_, pst) in st.prins:  pst.heldLinks.length)

function climbLinkAncestor(M, actor : ActorId, fuel : Nat, curId : DelegationId) -> Bool:
  if fuel == 0: return false
  lc := M.findLinkCore(curId) ? return false
  if lc.delegator == actor: return true
  parentId := lc.parentLinkId? ? return false
  return climbLinkAncestor(M, actor, fuel - 1, parentId)

function isLinkAncestorActor(M, actor : ActorId, targetId : DelegationId) -> Bool:
  -- Exact total-link fuel bound guarantees completeness across arbitrary m-hop chains
  -- regardless of how many links share fixed agent streams (CE10)!
  return climbLinkAncestor(M, actor, totalStoredLinksCount(M) + 1, targetId)
```
1. **Direct Human Revocation (`opRevokeDelegation(σ?, targetLinkId)` under `lblPrincipal`):**
   - Requires `isDirectHuman && scopeRecNode? == none` and `findLinkCore(M, targetLinkId) = some lc`. Let `isDirectOrAnc := (lc.delegator == Root(rootPrin)) || isLinkAncestorActor(M, Root(rootPrin), targetLinkId)`.
   - If `σ? == some(σ)`: requires `scopeState(σ) = some sst` and `(rootPrin ∈ sst.admins ∨ (isDirectOrAnc ∧ σ ∈ lc.scopes))` (`CE2`: scope admins may pre-emptively/authoritatively tombstone any link on `σ`, whereas non-admin delegators/ancestors may revoke only on `σ ∈ lc.scopes`). Emits `[evScopeLinkRevoke(sst.homeLog, σ, targetLinkId)]` (writing an explicit `CapMask.bot` tombstone with `revokedOnScope := true` if absent [`CE2`] and bumping `sst.revEpoch + 1`).
   - If `σ? == none` (global revocation): requires `isDirectOrAnc`; emits `evLinkGlobalRevoked(actorLog(lc.delegatee), lc.delegatee, targetLinkId)` plus `evScopeLinkRevoke` for every active `σ ∈ lc.scopes`.
2. **Defensive Agent Revocation (`lblAgentRevoke(a, sess, σ?, targetLinkId)`):**
   - Requires valid `AgentKeySig` at `agentNonce(a)`, `agentFuel(a) >= 1`, `findLinkCore(M, targetLinkId) = some lc`, and `lc.delegator == Agent(a) ∨ isLinkAncestorActor(M, Agent(a), targetLinkId)`.
   - **Zero `MaxTriggers` Lockout (`P8`, `M17`, `H11`):** Does **not** run `evalChain` on `a`'s incoming links and consumes **zero** `triggersUsed` on any link, so an agent whose upstream `MaxTriggers` budget is `b == b` (exhausted) can still defensively revoke any sub-delegation it created! Deducts `1` `agentFuel` (`ΔE_fuel = -1`), increments `agentNonce(a) + 1`, requires `σ ∈ lc.scopes` when `σ? == some(σ)` (`CE2`), and emits the exact same revocation events.

---

### 4.2 Cross-Layer Inbound Asks, $K$-Deep Forwarding, Clarification, & `evalReadInbound` (`M9`, `M20`, `M24`, `M32`, `CE2`, `CE7`)

#### A. Inbound Schemas & Defaults (`Model.lean:811-850`)
```text
record InboundQuota {
  maxOpenPerSender : Bound   -- day-1 default: Finite(16)
  maxPayloadUnits  : Bound   -- day-1 default: Finite(1024)
}

record InboundRecord {
  rootSubmitter        : PrincipalId
  forwarders           : List<PrincipalId>
  quotaSender          : PrincipalId
  allowUpstreamForward : Bool              -- day-1 caller default: true
  reqPrims             : List<PrimId>
  payload              : Value
  vis                  : Visibility        -- day-1 default: SubmitterAndStewards
  writeEpoch           : Nat
  isOpen               : Bool
  replies              : List<TriageEntry>
}
```
Entries in `inbScope(vTgt).inbox` are keyed by `(quotaSender : PrincipalId, reqId : InboundId)`. `openInboundCount(sstInb, qSender)` counts entries `((ps, _), rec)` with `ps == qSender ∧ rec.isOpen == true`.

#### B. Direct Submission (`opSubmitInbound`), $K$-Deep Forwarding (`opForwardInbound`), & Clarification (`opClarifyInbound`)
1. **`opSubmitInbound(vTgt, reqId, reqPrims, payload, _declaredSizeHint, visAskRaw, allowFwd)`:**
   - Require `scopeRecNode? == none`, `nodeState(vTgt) = some nstTgt`, `scopeState(nstTgt.inbScope) = some sstInb`.
   - **Strict Inbox-Scope Capability Check (`CE2`):** Evaluate `capAtScope(nstTgt.inbScope) = some cEff` and `cEff.emitAskCaps.lookup(vTgt) = some maxVis` (never falling back to `emitAskCaps` on unrelated scopes, so revoking a link on `nstTgt.inbScope` immediately blocks `opSubmitInbound` and `mopEmitAsk`!).
   - Require `visAsk := visAskRaw.norm`, `Visibility.le(visAsk, maxVis)`, `checkReactiveTaint(ToInbox(vTgt))`, and `(rootPrin, reqId) ∉ dom(sstInb.inbox)`.
   - **Floor-Measured Admission Quota (`H5`):** Ignore `_declaredSizeHint`; verify `withinBound(openInboundCount(sstInb, rootPrin) + 1, sstInb.quota.maxOpenPerSender)` AND `withinBound(payloadSize(payload), sstInb.quota.maxPayloadUnits)`.
   - Append `[evInboundSubmitted(sstInb.homeLog, nstTgt.inbScope, rootPrin, reqId, InboundRecord { rootSubmitter := rootPrin, forwarders := [], quotaSender := rootPrin, allowUpstreamForward := allowFwd, reqPrims := dedup(reqPrims), payload, vis := visAsk, writeEpoch := sstInb.scopeEpoch + 1, isOpen := true, replies := [] })]`.
2. **`opForwardInbound(vMid, pQSender, origId, vUp, newId)` (`P21`, `CE2`):**
   - Require `scopeRecNode? == none`, active `nstMid, nstUp`, active `sstMidInb, sstMidExp, sstUpInb`, `capAtScope(nstMid.inbScope) = some cMid`, and `sstMidInb.inbox[(pQSender, origId)] = some orig` with `orig.isOpen == true`.
   - Require `vMid ∈ cMid.triageNodes`. Resolve `maxVisUp` from `cMid.emitAskCaps.lookup(vUp)` (or fallback `capAtScope(nstUp.inbScope).bind(cUp => cUp.emitAskCaps.lookup(vUp))`), requiring `Visibility.le(orig.vis, maxVisUp)`.
   - **Target-Inbox Tombstone Check (`CE2`):** If `chain? == some(C)`, verify `!revokedOnUp`, i.e., **no** `lid ∈ C` has `sstUpInb.linkSlices.lookup(lid) == some(sl)` with `sl.revokedOnScope == true`.
   - **Declared Upstream Dependency Gate (`H9`):** Require `∃ mode, (vUp, mode) ∈ sstMidExp.deps` (blocks exfiltration forwarding to unrelated attacker layers!).
   - **Consent / Declassification Gate:** Require `Visibility.isPublic(orig.vis) || isDirectHuman || orig.allowUpstreamForward || (nstMid.inbScope, ToInbox(vUp)) ∈ cMid.declassifyEdges`, plus `checkReactiveTaint(ToInbox(vUp))`.
   - Require `(rootPrin, newId) ∉ dom(sstUpInb.inbox)` and admission quota on `(sstUpInb, rootPrin)` for `payloadSize(orig.payload)`.
   - Append `[evInboundSubmitted(sstUpInb.homeLog, nstUp.inbScope, rootPrin, newId, InboundRecord { rootSubmitter := orig.rootSubmitter, forwarders := setInsert(rootPrin, orig.forwarders), quotaSender := rootPrin, allowUpstreamForward := orig.allowUpstreamForward, reqPrims := orig.reqPrims, payload := orig.payload, vis := orig.vis, writeEpoch := sstUpInb.scopeEpoch + 1, isOpen := true, replies := [] })]` (**preserving `orig.rootSubmitter` and `orig.reqPrims` immutably**).
3. **`opClarifyInbound(vTgt, pQSender, reqId, newReqPrims, newPayload)` (`E1`):**
   - Require `isDirectHuman && scopeRecNode? == none` (never delegated to an agent), `rec.isOpen == true`, **`rec.rootSubmitter == rootPrin`**, and `withinBound(payloadSize(newPayload), sstInb.quota.maxPayloadUnits)`. Appends `[evInboundClarified(...)]`.

#### C. Watermark- & Lineage-Aware Inbound Reader (`evalReadInbound`, `M24`, `CE7`, `CE11`)
```text
function evalReadInbound(s, α : ActorId, chain? : Option<List<DelegationId>>,
                         vTgt : LayerId, pQSender : PrincipalId, reqId : InboundId)
         -> Option<InboundRecord>:
  nstTgt     := s.mat.nodeState(vTgt) ? return none
  sstInb     := s.mat.scopeState(nstTgt.inbScope) ? return none
  (p0, cEff) := liveAuthOnScope(s.cfg, s.mat, α, chain?, nstTgt.inbScope) ? return none
  rec        := sstInb.inbox.lookup((pQSender, reqId)) ? return none
  subLineage := setInsert(rec.rootSubmitter, rec.forwarders)
  visOk      := visAllows(rec.vis, sstInb.admins, subLineage, p0)
  hasTriage  := (vTgt ∈ cEff.triageNodes)
  match (α, chain?):
    | (Root(_), none) =>
        if visOk: return some(rec)
        else if hasTriage:
          eMin := checkScopeRead(s.cfg, s.mat, Root(p0), none, nstTgt.inbScope) ? return none
          return if rec.writeEpoch >= eMin then some(rec) else none
        else: return none
    | (Agent(a), some(C)) =>
        -- Unconditional watermark check on agent reads prevents ForwardFromGrantEpoch pre-grant leaks (CE7, CE11)
        eMin := checkScopeRead(s.cfg, s.mat, Agent(a), some(C), nstTgt.inbScope) ? return none
        return if (hasTriage || visOk) && (rec.writeEpoch >= eMin) then some(rec) else none
    | _ => return none
```

---

### 4.3 Proof-Carrying Three-Bucket Triage (`opTriageInbound`, `P24`, `P25`, `M21`, `M33`)

```text
type TriClass =
  | Cat1(ptrs : List<(ScopeId, SymbolKey, Digest)>)                       -- AnswerableNowInLand
  | Cat2(subTag : TagId, foundPtrs : List<(ScopeId, SymbolKey, Digest)>,  -- BuildableOrGrantableInLand
         watchPtr? : Option<(ScopeId, SymbolKey)>)                        -- d_0 tags: tagMissingArtifact=0, tagMissingGrant=1
  | Cat3(uObs : PrimId)                                                   -- RequiresOutsideFloorDeploy

record TriageEntry {
  responderRoot : PrincipalId
  triClass      : TriClass
  replyEpoch    : Nat
  closedAsk     : Bool
}
```
**Gate (`opTriageInbound(vTgt, pQSender, reqId, triClass, closeFlag)`):**
1. Require `scopeRecNode? == none`, `nodeState(vTgt) = some nstTgt`, `scopeState(nstTgt.inbScope) = some sstInb`, `capAtScope(nstTgt.inbScope) = some cEff` with `vTgt ∈ cEff.triageNodes`, `checkReactiveTaint(ToScope(nstTgt.inbScope))`, and `sstInb.inbox[(pQSender, reqId)] = some rec` with `rec.isOpen == true`. Let `pSub := rec.rootSubmitter`.
2. **Helper `checkCat1Pointers(vTgt, pSub, ptrs)`:** For every `(σWit, kWit, dWit) ∈ ptrs`, verifies:
   - `checkScopeRead(cfg, M, Root(pSub), none, σWit).isSome == true`,
   - `resolve(cfg, M, Root(pSub), none, nstTgt.expScope, kWit).1 == some(dWit)`, **AND**
   - `canReadDigest(cfg, M, Root(pSub), none, dWit) == true`.
3. **Floor-Verified Bucket Witness Check:**
   - **Bucket 1 (`Cat1(ptrs)`):** `ptrs ≠ [] ∧ checkCat1Pointers(vTgt, pSub, ptrs)`.
   - **Bucket 2 (`Cat2(subTag, foundPtrs, watchPtr?)`):**
     - `rec.reqPrims ⊆ cfg.uDep` (all requested Floor primitives already exist in `FloorPrimitiveManifest`),
     - `checkCat1Pointers(vTgt, pSub, foundPtrs)` (`foundPtrs` may be `[]`), **AND**
     - If `watchPtr? == some(σW, kW)`: `scopeState(σW) = some sstW` with **`sstW.owner == vTgt ∧ checkScopeRead(cfg, M, Root(pSub), none, σW).isSome`** (refuses `OwnerOnly` private scopes unreadable by `pSub`, and never alters `σW`'s ACLs!). `subTag : TagId` is an open extensible vocabulary.
   - **Bucket 3 (`Cat3(uObs)` — Unfakeable Biconditional `Safe_Bucket3IffUniverseObstruction`):**
     - **`uObs ∈ rec.reqPrims ∧ uObs ∉ cfg.uDep`**.
     - For any step-ready authorized triage caller (`StepReadyTriageCaller`), `∃ uObs, step(s, Triage(Cat3(uObs))) ≠ none` **if and only if** `∃ u ∈ rec.reqPrims, u ∉ s.cfg.uDep`. Whenever `rec.reqPrims ⊆ cfg.uDep`, Bucket 3 is structurally impossible.
4. Appends `evInboundTriaged(sstInb.homeLog, nstTgt.inbScope, pQSender, reqId, TriageEntry { responderRoot := rootPrin, triClass, replyEpoch := eWrite, closedAsk := closeFlag })` plus `emitWatchEventsForWrite(cfg, M, nstTgt.inbScope, SymbolKey(reqId.val), eWrite, hopOrigin)` (`eWrite = sstInb.scopeEpoch + 1`).

---

### 4.4 Digest-Pinned & Target-Re-Anchored Promotion (`P26`, `P28`, `M22`, `M34`, `CE1`, `CE6`, `CE7`)

```text
record PromoProposal {
  proposer     : PrincipalId
  target       : LayerId
  bundle       : List<(SymbolKey, Digest)>   -- non-empty
  approvals    : List<PrincipalId>
  passedChecks : List<CheckId>
  committed    : Bool
}
```

1. **`opProposePromotion(vTgt, propId, bundle)`:**
   - Require `scopeRecNode? == none`, `bundle ≠ []`, `propId ∉ dom(sstExp.proposals)`, `capAtScope(nstTgt.inbScope) = some cInb` (note: delegated callers must hold a live unrevoked slice on `nstTgt.inbScope`), `(cInb.emitAskCaps.lookup(vTgt).isSome ∨ nstTgt.expScope ∈ capAtScope(nstTgt.expScope).managePolicyScopes)`, `∀ (_, d) ∈ bundle, canReadDigest(cfg, M, caller, chain?, d)`, and `checkReactiveTaint(ToScope(nstTgt.expScope))`. Appends `[evProposePromo(...)]`.
2. **`opRecordPromoCheck(vTgt, propId, expectedBundle, chk)` (`CE6`):**
   - Require `scopeRecNode? == none`, `!prop.committed`, `nstTgt.expScope ∈ cExp.managePolicyScopes`, **`prop.bundle == expectedBundle`**, `∀ (_, d) ∈ prop.bundle, canReadDigest(...)`, and **`checkReactiveTaint(ToScope(nstTgt.expScope))`**. Appends `[evRecordPromoCheck(...)]`.
3. **`opApprovePromotion(vTgt, propId, expectedBundle)` (`CE6`):**
   - Require `isDirectHuman && scopeRecNode? == none`, `!prop.committed`, `rootPrin ∈ sstExp.admins`, **`prop.bundle == expectedBundle`**, `∀ (_, d) ∈ prop.bundle, canReadDigest(...)`, and `checkReactiveTaint(ToScope(nstTgt.expScope))`. Appends `[evApprovePromo(...)]`.
4. **`opCommitPromotion(vTgt, propId, payloads)` & `transClosure` (`Safe_PromotionDigestMatchAntiTOCTOU`, `Safe_PromotionDependencyClosure`):**
   - Require `scopeRecNode? == none`, `!prop.committed`, `nstTgt.expScope ∈ cExp.managePolicyScopes`, `checkReactiveTaint(ToScope(nstTgt.expScope))`, **`|dedup(prop.approvals ∩ sstExp.admins)| >= sstExp.quorum`** (`quorum : Nat`, `0` = direct steward commit, `1` = day-1 default, `k > 1` = multi-steward quorum), and `sstExp.requiredChecks ⊆ prop.passedChecks`.
   - **Transitive Visibility-Subsumed Dependency Closure (`transClosure`, `Model.lean:2466-2631`):**
     ```text
     function transClosure(cfg, M, vTgt : LayerId, α : ActorId, chain? : Option<List<DelegationId>>,
                           bundle : List<(SymbolKey, Digest)>, payloads : List<(SymbolKey, Artifact)>)
              -> Option<(List<(Digest, Artifact)>, List<(SymbolKey, Digest)>)>:
       if bundle.isEmpty: return none
       nstTgt := M.nodeState(vTgt) ? return none
       sstTgt := M.scopeState(nstTgt.expScope) ? return none
       if !(subsetOf(mapDom(bundle), mapDom(payloads)) && subsetOf(mapDom(payloads), mapDom(bundle))):
         return none
       initArts := foldr (k, d) in bundle from some([]):
         acc := acc? ? return none
         art := mapLookup(k, payloads) ? return none
         if artifactDigest(art) == d && canReadDigest(cfg, M, α, chain?, d) && subsetOf(art.reqPrims, cfg.uDep):
           return some(mapSet(d, art, acc))
         else: return none
       a0 := initArts ? return none
       maxBfsFuel  := totalStoredArtifactsCount(M) + bundle.length + 1
       maxNodeFuel := M.activeNodes.length + 1

       function bfs(fuel : Nat, queue : List<(Digest, Artifact)>,
                    aClos : List<(Digest, Artifact)>, kExt : List<(SymbolKey, Digest)>):
         if fuel == 0:
           return if queue.isEmpty then some((aClos, kExt)) else none   -- non-empty queue at 0 fuel => none!
         match queue:
           | [] => return some((aClos, kExt))
           | (_dCur, artCur) :: restQ =>
               qAcc := restQ; aAcc := aClos; kAcc := kExt
               for (kDep, dOpt) in artCur.depRefs:
                 match mapLookup(kDep, bundle):
                   | some(dBund) =>
                       if !(dOpt == none || dOpt == some(dBund)): return none
                   | none =>
                       -- External symbol: resolve from vTgt checking VisSubsumes on every visited scope & snapshot
                       dRes := resExpSubsumed(cfg, M, α, chain?, sstTgt.vis, sstTgt.admins, kDep,
                                              maxNodeFuel, vTgt, sstTgt.scopeEpoch,
                                              [vTgt], [(vTgt, sstTgt.scopeEpoch)]).1 ? return none
                       if !(dOpt == none || dOpt == some(dRes)): return none
                       if let some(dPrev) := mapLookup(kDep, kAcc):
                         if dPrev != dRes: return none
                       match mapLookup(dRes, aAcc):
                         | some(_) =>
                             -- CRITICAL: STILL record `kDep -> dRes` in `kExt` even when `dRes ∈ dom(aClos)`
                             -- (covers shared helper digests & external keys pointing to bundled digests!)
                             kAcc := mapSet(kDep, dRes, kAcc)
                         | none =>
                             artDep := lookupReadableArtifact(cfg, M, α, chain?, dRes) ? return none
                             if !(artifactDigest(artDep) == dRes && subsetOf(artDep.reqPrims, cfg.uDep)):
                               return none
                             qAcc := qAcc ++ [(dRes, artDep)]
                             aAcc := mapSet(dRes, artDep, aAcc)
                             kAcc := mapSet(kDep, dRes, kAcc)
               return bfs(fuel - 1, qAcc, aAcc, kAcc)

       return bfs(maxBfsFuel, a0, a0, [])
     ```
     *(Where `resExpSubsumed` mirrors `resExpKey` except every visited export scope `sst` and snapshot `snap` MUST satisfy `visSubsumes(sstTgt.vis, sstTgt.admins, [], sst.vis, sst.admins, []) && visSubsumes(sstTgt.vis, sstTgt.admins, [], snap.vis, snap.admins, [])`, refusing any dangling `OwnerOnly` private dependency.)*
   - **Atomic Target Re-Anchoring (`ePromo = sstExp.scopeEpoch + 1`):**
     Computes `wEvs := prop.bundle.flatMap(fun (kB, _) => emitWatchEventsForWrite(cfg, M, nstTgt.expScope, kB, ePromo, hopOrigin))` against pre-state `M` (where each `kB` starts `seqCursor` at pre-state `sstExp.nextWatchSeq`, while distinct `WatchSub.subId`s across distinct watched keys `kB` keep `WatchId := { srcScope, writeEpoch := ePromo, subId, seq }` globally unique and `applyLocal` increments `nextWatchSeq + 1` per `evWatchEmitted`) and emits `evCommitPromo(sstExp.homeLog, nstTgt.expScope, propId, prop.bundle, aClos, kExt) :: wEvs`. `evCommitPromo` atomically copies all `(d, art) ∈ aClos` into `sstExp.scopeArtifacts` at `ePromo`, binds `sstExp.ov[k] := (LocalValue(d), ePromo)` for `(k, d) ∈ prop.bundle`, and records `sstExp.anchoredClosure[k] := (d, ePromo)` for `(k, d) ∈ kExt`. Consequently, even if contributor layers subsequently narrow their own visibility to `OwnerOnly`, all target-layer readers (`AclGrant` and `Visibility` readers alike [`CE7`]) retain unbroken `CanReadDigest` and `resolve` closure (`H6D`)!

---

### 4.5 Reactive Watch & Multi-Agent Quiescence (`P27`, `P28`, `M11`, `M23`, `M35`, `CE6`, `CE9`)

#### A. Watch Subscriptions (`opSubscribeWatch`, `opUnsubscribeWatch`)
```text
record WatchSub {
  subId      : SubId
  owner      : PrincipalId
  agent      : AgentId
  watchNode  : LayerId
  watchChain : List<DelegationId>
  srcScope   : ScopeId
  srcKey     : SymbolKey
}

record WatchEvent {
  evId       : WatchId       -- { srcScope, writeEpoch, subId, seq } (CE6)
  srcScope   : ScopeId
  writeEpoch : Nat
  agent      : AgentId
  watchChain : List<DelegationId>
  hopsRem    : Nat
  consumed   : Bool
}
```
- **`opSubscribeWatch(subId, agent, vWatch, watchChain, σSrc, kSrc)`:** Requires `scopeRecNode? == none`, `subId ∉ dom(sstSrc.watchSubs)`, `nstWatch.privScope ∈ capAtScope(nstWatch.privScope).managePolicyScopes`, `checkScopeRead(cfg, M, Agent(agent), some(watchChain), σSrc).isSome`, `withinBound(watchSubCountForOwner(sstSrc, rootPrin) + 1, sstSrc.watchQuota)` (`d_0 = Finite(64)`), and `checkReactiveTaint(ToScope(σSrc))`. Appends `[evSubscribeWatch(sstSrc.homeLog, σSrc, sub)]`.
- **`opUnsubscribeWatch(σSrc, subId)`:** Requires `scopeRecNode? == none`, `sstSrc.watchSubs[subId] = some sub`, `(sub.owner == rootPrin ∨ σSrc ∈ capAtScope(σSrc).managePolicyScopes)`, and `checkReactiveTaint(ToScope(σSrc))` (`CE6`). Appends `[evUnsubscribeWatch(sstSrc.homeLog, σSrc, subId)]`.

#### B. Watcher-Clamped Hop Emission (`emitWatchEventsForWrite` — Strict `cascadeSteps = 0` Manual-Only Law)
Invoked against pre-state `M` on every `opWriteData`, `mopWrite`, `opSetOverlay`, `opUnoverride`, `opTriageInbound` (`kSrc = SymbolKey(reqId.val)`), and `opCommitPromotion` (`prop.bundle.flatMap` over each `(kB, _) ∈ prop.bundle`) at `eWrite = sstSrc.scopeEpoch + 1` (`Model.lean:2708-2749`):
```text
function emitWatchEventsForWrite(cfg, M, σSrc : ScopeId, kSrc : SymbolKey, eWrite : Nat, origin : HopOrigin)
         -> List<CommittedEvent>:
  sstSrc       := M.scopeState(σSrc) ? return []
  -- Iterates left-to-right (`foldl`) in deterministic `mapSet` MRU prepend order of `sstSrc.watchSubs`:
  matchingSubs := sstSrc.watchSubs.filter(fun (_, sub) => sub.srcScope == σSrc && sub.srcKey == kSrc)
  evs          := []
  seqCursor    := sstSrc.nextWatchSeq
  for (_, sub) in matchingSubs:
    cascWatch := M.nodeState(sub.watchNode).bind(n => M.scopeState(n.inbScope)).map(s => s.cascadeSteps).unwrapOr(0)
    hParent   := match origin {
      DirectOrDelegated       => cascWatch,
      BoundaryObs(originHops) => originHops,
      Reactive(parentHopsRem) => parentHopsRem - 1,
      ArtifactOp(hopBudget)   => if hopBudget >= 1 then hopBudget - 1 else 0
    }
    hOut := min(cascWatch, hParent)
    if hOut >= 1:
      if let some(eMin) := checkScopeRead(cfg, M, Agent(sub.agent), some(sub.watchChain), σSrc):
        if eWrite >= eMin:
          wid := WatchId { srcScope := σSrc, writeEpoch := eWrite, subId := sub.subId, seq := seqCursor }
          evs := evs ++ [evWatchEmitted(sstSrc.homeLog, σSrc, WatchEvent { wid, σSrc, eWrite, sub.agent, sub.watchChain, hOut, false })]
          seqCursor := seqCursor + 1
  return evs
```
*Manual-Only Guarantee:* Whenever `cascadeSteps(vWatch) == 0`, `hOut = min(0, hParent) = 0 < 1`, so **zero** automated `WatchEvent` is ever enqueued for `vWatch` regardless of the writer's layer policy (`H8`).

#### C. Single-Consumption, Taint-Confounded Reactive Execution (`lblReactive`) & Well-Founded `E_fuel` Quiescence
1. **Gate (`lblReactive(evId, a, chainAct, sess, rop)`):**
   - Verifies `AgentKeySig` over `MsgAgentReactive(a, agentNonce(a), evId, chainAct, rop)`.
   - Looks up `findWatchEvent(M, evId) = some (ℓSrc, σSrc, wev)` on `evId.srcScope`: requires **`!wev.consumed ∧ evId ∉ sstSrc.consumedWatchIds` (`CE6`)**, `wev.agent == a`, `wev.hopsRem >= 1`, `ast.agentFuel >= 1`, and non-empty `noDupList(chainAct)`.
   - **Consumption-Time Re-Verification (Closes Async Revocation Race):** Evaluates `evalChain(cfg, M, Agent(a), wev.watchChain, σSrc) = some (pWatch, _, _)` AND `checkScopeRead(cfg, M, Agent(a), some(wev.watchChain), σSrc) = some eMinWatch` with `wev.writeEpoch >= eMinWatch`.
   - **Shared Accountability Root:** Requires `chainAct[0]`'s delegator to be `Root(pWatch)`, evaluates `collectActiveLinkCores(cfg, M, chainAct) = some lcs`, and sets `capFn := chainRootCapFn(cfg, M, a, pWatch, chainAct)`.
   - **Uniform Reactive Taint Gate (`CE6`, `CE9b`):** Computes `taintOpt := if Visibility.isPublic(sstSrc.vis) then none else some(σSrc)` and passes `taintOpt` into `execCoreOp`:
     - Every outbound `CoreOp` checks `checkReactiveTaint(dst)` (requiring `dst == ToScope(σSrc)` or `(σSrc, dst) ∈ capFn(σSrc).declassifyEdges`), **including** `opRecordPromoCheck`, `opApprovePromotion`, `opUnsubscribeWatch`, `opEndInvoke`, `opRequestExternalIO` (`ToExtIO` + `ToScope`), `opCreateDelegation` (all slices), and `opRotateRecoveryAnchors` (`CE6`);
     - `opSplitFuelToSubAgent` requires `reactiveTaint? == none` (`CE9b`).
   - Requires `ast.agentFuel >= 1 + extraFuel`; commits `[evIncAgentNonce, evSpendAgentFuel(1 + extraFuel), evWatchConsumed(ℓSrc, σSrc, evId)] ++ evLinkTriggerInc* ++ opEvs`.
2. **Global Automated Energy & Unconditional Termination (`Safe_ReactiveFuelStrictDecrease`, `Safe_ReactiveWellFoundedQuiescence`):**
   $$E_{\text{fuel}}(M) := \sum_{a} \mathsf{agentFuel}(a) + \sum_{\Gamma} \mathsf{frameFuel}(\Gamma) \in \mathbb{N}.$$
   - Every `isAutoLabel` transition (`lblDelegated`, `lblAgentRevoke`, `lblReactive`, `lblArtifactOp`) satisfies $E_{\text{fuel}}(M') \le E_{\text{fuel}}(M) - 1 < E_{\text{fuel}}(M)$.
   - Every `lblBoundary` transition (`ClockTick`, `BoundaryObs`) satisfies $\Delta E_{\text{fuel}} = 0$.
   - Only direct human `lblPrincipal` acts (`opAllocateFuel`, `opBeginInvoke`) can increase $E_{\text{fuel}}$. Hence from **any** state $s_0$, all automated cascades (even interleaved with arbitrary `ClockTick` and `BoundaryObs` events) terminate in $\le E_{\text{fuel}}(s_0.\mathsf{mat})$ automated steps.

---

## §5 · Cold-Implementer Operational Playbook (Exact Refusal Codes, Idempotency/Retries, Async Skew Races, & Complete `02 <-> 03 <-> 04-lean <-> 05` Traceability Matrix)

### 5.1 Zero-Side-Effect Refusal Law & Complete Deterministic `RefusalCode` Catalog

**Zero-Side-Effect Refusal Law:**
In the Lean 4 transition kernel, `step(s, lbl) == none` leaves `s` completely untouched. In a concrete service/store implementation returning `Result<List<CommittedEvent>, RefusalCode>`, **any refused transition MUST append `0` events across all `LogId` streams** — it MUST NOT increment `prinNonce`, `agentNonce`, `recoveryEpoch`, or `triggersUsed`, MUST NOT deduct `agentFuel` or `frameFuel`, and MUST NOT insert tombstones into `usedReqIds` or `consumedWatchIds`.

Evaluate guards in the exact precedence order below so refusal codes are 100% deterministic:

| `RefusalCode` | Triggering Guard Condition | Applicable Operations |
| :--- | :--- | :--- |
| `ERR_INVALID_SIGNATURE_OR_SEAL` | `verifySig(...) == false`, `verifyAnchorPossession(...) == false`, or `verifyBoundarySeal(k_bnd, ...) == false`. | All signed `Label`s, `opCreateNode`, `opRotateRecoveryAnchors`, `lblBoundary`. |
| `ERR_NONCE_OR_RECOVERY_EPOCH_MISMATCH` | Signed `prinNonce != pst.prinNonce`, `agentNonce != ast.agentNonce`, or `recEpoch != nst.recoveryEpoch` (`+ 1` on anchor rotation possession sigs). | `BootSig`, `PrinRecSig`, `ScopeRecSig`, `MsgEnrollSponsor`, `lblDelegated`, `lblAgentRevoke`, `lblReactive`. |
| `ERR_SESSION_EXPIRED_OR_UNKNOWN` | `pst.sessions[tok] == none` or `!(M.clock < expAt)`. | `ActiveSess` in `lblPrincipal` and sponsor proof in `lblEnrollPrincipal`. |
| `ERR_PRINCIPAL_OR_AGENT_INACTIVE` | `p ∉ bnd.enrolledPrincipals` or `agentState(a) == none` (including missing `agentLog(a)` stream). | Auth, principal/agent ops, `opAllocateFuel`, `opSplitFuelToSubAgent`, `opCreateDelegation`, `opCreateNode` / `opRotateRecoveryAnchors` custodian check. |
| `ERR_TARGET_NOT_FOUND` | Missing/unknown target entity: `nodeState(v) == none` (or `v ∉ activeNodes` / `nst.homeLog ∉ dom(M.streams)`); `scopeState(σ) == none`; `prinState(p) == none`; `bnd.pendingAuth[reqId] == none` (on `lblAuthComplete`); `findLinkCore(id) == none`; `sstInb.inbox[(pQSender, reqId)] == none`; `sstExp.proposals[propId] == none`; `sstSrc.watchSubs[subId] == none`; `findWatchEvent(evId) == none`; or `findOpenFrame(invId) == none` (or `ctx.invId != invId ∨ sstHost.invFrames[invId] != some(ctx)`). | All node-, scope-, link-, challenge-, inbox-, proposal-, watch-, and frame-referencing `Label`s, `CoreOp`s, and `ArtifactMicroOp`s. |
| `ERR_CALLER_MODE_OR_MALFORMED_ARGS` | `!isDirectHuman` on human-only ops (`opUpdateAuthBinding`, `opRegisterAgent`, `opAllocateFuel`, `opCreateNode`, `opRevokeDelegation`, `opClarifyInbound`, `opApprovePromotion`); `op != opRecoverPrincipal` under `PrinRecSig` or `opRecoverPrincipal` under non-`PrinRecSig`; `caller == Root(_)` or `aChild == aParent` on `opSplitFuelToSubAgent`; any log with `kind < 3` (`!isCustomStream`), `!noDupList([privScope, expScope, inbScope])`, or `anchors == []` on `opCreateNode`; `spec.scopeCapMap == []` or `spec.delegator != caller` on `opCreateDelegation`; `bundle == []` or `dom(bundle) != dom(payloads)` on promotion; `rec.rootSubmitter != rootPrin` on `opClarifyInbound`; `!(ctx.caller == caller ∨ (ctx.rootPrin == rootPrin ∧ isDirectHuman))` on `opEndInvoke`; `ch.targetPrin != p` on `lblAuthComplete`; `wev.agent != a`, `wev.hopsRem < 1`, or `chainAct[0].delegator != Root(pWatch)` on `lblReactive`; or `SetEnrollPolicy` on `owner(σ) != :base`. | `lblAuthComplete`, `lblPrincipal`, `lblDelegated`, `lblReactive`, and all structural-argument `CoreOp`s. |
| `ERR_DUPLICATE_ID_OR_REPLAY_TOMBSTONE` | `pNew ∈ enrolledPrincipals`; `reqIdUsed(reqId) == true` (`CE5`); `tokNew ∈ dom(sessions)`; `vNew ∈ activeNodes`; `σ ∈ activeScopes`; `aNew` exists; `spec.id` exists; `(qSender, reqId) ∈ dom(inbox)`; `propId ∈ dom(proposals)`; `subId ∈ dom(watchSubs)`; `invId` open; `wev.consumed ∨ evId ∈ consumedWatchIds` (`CE6`). | Enrollment, `lblAuthInit`, `lblAuthComplete`, `opCreateNode`, `opRegisterAgent`, `opCreateDelegation`, `opRequestExternalIO`, `mopExternalIO`, `opSubmitInbound`, `opForwardInbound`, `opProposePromotion`, `opSubscribeWatch`, `opBeginInvoke`, `lblReactive`. |
| `ERR_SPONSOR_REQUIRED_OR_UNAUTHORIZED` | `enrollPolicy == StewardSponsored(σS)` and (`sponsor? == none` or `pSp ∉ sstS.admins` or sponsor proof fails `MsgEnrollSponsor` [`CE4`]). | `lblEnrollPrincipal`. |
| `ERR_AUTH_CLAIM_OR_VERIFIER_UNBOUND` | `(dVer, iss, sub) ∉ resolvedExtClaims(p)`, or `dVer` is not a stored `Verifier` with `verArt.reqPrims ≠ [] ∧ verArt.reqPrims ⊆ uDep`, or `ch.status != Verified` / `clock >= ch.expiresAt`. | `lblAuthInit`, `lblAuthComplete`. |
| `ERR_RECOVERY_MODE_VIOLATION` | Operation forbidden under `ScopeRecSig(L)` (`scopeRecNode?.isSome`), OR `opRecoverNode` / `opRotateRecoveryAnchors` called *without* `ScopeRecSig(L)` (`scopeRecNode? != some(L)`, `CE7`), OR `newAdmins == []` / `newAnchors == []`. | `lblPrincipal(ScopeRecSig)`, `opRecoverNode`, `opRotateRecoveryAnchors`. |
| `ERR_INSUFFICIENT_AUTOMATED_FUEL` | `ast.agentFuel < 1 + extraFuel` (`extraFuel = fSub` on fuel split, `fAlloc` on `opBeginInvoke`, `0` otherwise), or `ctx.frameFuel < 1`. | `lblDelegated`, `lblAgentRevoke`, `lblReactive`, `lblArtifactOp`. |
| `ERR_INVALID_OR_REVOKED_CHAIN` | `chain == []`, `!noDupList(chain)`, `d_1.delegator != Root(p0)`, broken `parentLinkId?` causal lineage (`CE3`), `lc.canSubdelegate == false`, `lc.globalRevoked`, `sl.revokedOnScope` (including target inbox tombstone [`CE2`]), `!(clock + 1 <= leaseExpiry)`, `triggersUsed >= b` (`MaxTriggers(b)`), leaf `delegatee != Agent(a)`, consumption-time `wev.watchChain` fails `evalChain` / `checkScopeRead` (`wev.writeEpoch < eMinWatch`), or zero valid scope slice on `opEndInvoke`/`opSplitFuelToSubAgent` (`CE9`). | `lblDelegated`, `lblReactive`, `opCreateDelegation` (agent sub-delegation), `opForwardInbound`, `opSubscribeWatch`. |
| `ERR_REVOKE_NOT_AUTHORIZED` | Caller is neither scope admin (for `some(σ)`), direct `lc.delegator`, nor `isLinkAncestorActor` (`totalStoredLinksCount + 1`, `CE10`), or non-admin scope-targeted revoke specifies `σ ∉ lc.scopes` (`CE2`). | `opRevokeDelegation`, `lblAgentRevoke`. |
| `ERR_CAPABILITY_DENIED` | Required coordinate missing in `cEff` / `hLive` (`readScopes`, `writeScopes`, `emitAskCaps[vTgt]` on `inbScope` [`CE2`] with `visAsk <= maxVis`, `extIOPrims`, `delegateScopes`, `managePolicyScopes` across all 3 scopes for `SetCascadeSteps` [`CE6`], `triageNodes`), or `reqMask ⊈ cCaller` / `scopeMaxAuthority`. | All scope/node `CoreOp`s and `ArtifactMicroOp`s. |
| `ERR_UNAUTHORIZED_DECLASSIFICATION` | Non-public reactive taint (`reactiveTaint? == some(σSrc)`) or frame taint (`σSrc ∈ ctx.taintedBy`) lacks `(σSrc, dst) ∈ declassifyEdges` for any target in `DeclassTarget` (including **both** `ToExtIO(prim)` and `ToScope(σDst)` on `opRequestExternalIO`/`mopExternalIO` [`CE8`], all target scopes on `mopDelegate` [`CE6`], or non-public reactive `opSplitFuelToSubAgent` [`CE9b`]). | `lblReactive`, `lblArtifactOp`. |
| `ERR_FORBIDDEN_ARTIFACT_MICRO_OP` | Artifact invokes `mopMutateAuthBinding`, `mopRecoverNode`, `mopForgeObservation`, or `mopManagePolicy` with `SetEnrollPolicy`/`SetCascadeSteps`. | `lblArtifactOp`. |
| `ERR_DIGEST_UNREADABLE_OR_MISMATCH` | `canReadDigest(caller, d) == false` (or `d0 ∉ dom(sstExp.scopeArtifacts)` on `PinKeyDigest`), `art.author != rootPrin` (on `opStoreArtifact`), `art.reqPrims ⊈ uDep` (**checked exclusively on `lblAuthInit`, `opBeginInvoke`, and `opCommitPromotion` `transClosure`** — NOT on `opStoreArtifact`, `opSetOverlay`, `opSetDeps`, or `opProposePromotion`), `artifactDigest(art) != expectedDigest` (`CE1`), or `prop.bundle != expectedBundle`. | `opStoreArtifact`, `opSetOverlay(LocalValue)`, `opSetDeps(PinKeyDigest)`, `opBeginInvoke`, `opProposePromotion`, `opRecordPromoCheck`, `opApprovePromotion`, `opCommitPromotion`. |
| `ERR_INVALID_CHANNEL_OR_FUTURE_PIN` | `ch == :head` or `cursor > sstExp.scopeEpoch` on `opPublishChannel`; `t0 > sstUp.scopeEpoch` on `opSetDeps(PinSnap(t0))`; or `sst.role == Inb` on `opSetOverlay`/`opUnoverride`. | `opPublishChannel`, `opSetDeps`, `opSetOverlay`, `opUnoverride`. |
| `ERR_QUOTA_EXCEEDED` | `!(openInboundCount + 1 <= maxOpenPerSender)`, `!(payloadSize(payload) <= maxPayloadUnits)` (Floor-measured!), or `!(watchSubCount + 1 <= watchQuota)`. | `opSubmitInbound`, `mopEmitAsk`, `opForwardInbound`, `opClarifyInbound`, `opSubscribeWatch`. |
| `ERR_FORWARD_DEPENDENCY_OR_CONSENT` | `(vUp, _) ∉ sstMidExp.deps`, or non-public agent forward lacks both `orig.allowUpstreamForward` and `(inbScope(vMid), ToInbox(vUp)) ∈ declassifyEdges`. | `opForwardInbound`. |
| `ERR_TRIAGE_WITNESS_INVALID` | Ask closed (`!rec.isOpen`); `Cat1` empty or pointer fails submitter `CheckScopeRead`/`resolve`/`CanReadDigest`; `Cat2` fails `reqPrims ⊆ uDep`, `foundPtrs`, or submitter readability on `watchPtr?`; `Cat3(uObs)` fails `uObs ∈ rec.reqPrims ∧ uObs ∉ uDep`. | `opTriageInbound`. |
| `ERR_PROMOTION_QUORUM_OR_CLOSURE` | `prop.committed == true`, `|approvals ∩ sstExp.admins| < sstExp.quorum`, `requiredChecks ⊈ passedChecks`, or `transClosure` fails (`VisSubsumes` violation, `depRefs` digest mismatch/inconsistency, missing dep, or `maxBfsFuel` exhaustion). | `opCommitPromotion`. |
| `ERR_BOUNDARY_CORRELATION_OR_CLOCK` | `ClockTick` has `tNew <= bnd.clock`; `BoundaryObs` has `prim ∉ uDep`, unknown/already-fulfilled `reqId`, mismatched `prim`, invalid outcome variant for request kind, or `AuthVerified` fails tuple equality or `extClaimKey(iss, sub)` verification. | `lblBoundary`. |

---

### 5.2 Idempotency, Network Retries, & Crash-Recovery Semantics

Because distributed clients and boundary workers may time out after a commit succeeds and retry the same request, implementations MUST preserve the exact idempotency/anti-replay semantics below:

1. **Cryptographically Sequenced Exact-Once Envelopes (`BootSig`, `PrinRecSig`, `ScopeRecSig`, `lblDelegated`, `lblAgentRevoke`, `lblReactive`):**
   - Every envelope signs the exact pre-state counter (`prinNonce`, `recoveryEpoch`, or `agentNonce`) and atomically increments that counter by `+1` on commit.
   - **Retry Behavior:** A duplicate network retry after commit fails deterministically with `ERR_NONCE_OR_RECOVERY_EPOCH_MISMATCH` (`0` state mutation, `0` extra fuel spent, `0` extra `triggersUsed`). Clients check whether their prior attempt committed by reading `prinNonce(p)` / `recoveryEpoch(L)` / `agentNonce(a)` from the home stream before re-signing.
2. **Idempotency-Keyed Operations Under `ActiveSess` & Unauthenticated Handshakes:**
   - **Permanent Anti-Replay Keys:** `lblEnrollPrincipal` (`pNew`), `lblAuthInit` (`reqId ∈ bnd.usedReqIds` — permanent across TTL expiry and `AuthFailed` [`CE5`]), `lblAuthComplete` (`ch.status == Consumed` and `tokNew ∈ dom(sessions)`), `opRequestExternalIO` / `mopExternalIO` (`reqIdUsed`), `opCreateNode` (`vNew` and `ScopeId`s), `opRegisterAgent` (`aNew`), `opCreateDelegation` (`spec.id`), `opSubmitInbound` / `opForwardInbound` (`(rootPrin, reqId)`), `opProposePromotion` (`propId`), `opCommitPromotion` (`prop.committed == true`), `opSubscribeWatch` (`subId`), `lblReactive` (`evId ∈ consumedWatchIds` [`CE6`]). Duplicate retries fail closed with `ERR_DUPLICATE_ID_OR_REPLAY_TOMBSTONE` (or `ERR_PROMOTION_QUORUM_OR_CLOSURE` for already-committed proposals).
   - **Set-Idempotent Operations (`ActiveSess`):** `opRecordPromoCheck` (`setInsert chk`) and `opApprovePromotion` (`setInsert rootPrin`) are naturally idempotent while `!prop.committed`.
   - **Non-Idempotent Value/Delta Writes Under `ActiveSess` (`opAllocateFuel`, `opWriteData`, `opSetOverlay`, `opUnoverride`, `opManagePolicy`):** Under `ActiveSess(tok)`, re-submitting `opAllocateFuel(a, delta)` adds `delta` again, and re-submitting `opWriteData` bumps `scopeEpoch` again. If a transport layer offers at-least-once delivery for `ActiveSess` commands, wrap client requests in a transport deduplication token or inspect `scopeEpoch` / `agentFuel` before retrying, OR authenticate high-value fuel/policy mutations via nonce-bound `BootSig`.
3. **Floor External I/O & Clock Worker Crash Recovery (`lblBoundary`):**
   - On restart, the Floor External I/O worker scans `bnd.pendingAuth` entries with `status == WaitingObs` (`clock < expiresAt`) and scope `boundaryReqs` entries with `fulfilled == false`.
   - Re-submitting an already-committed `BoundaryObs(bseal, reqId, ...)` hits `ch.status != WaitingObs` or `sreq.fulfilled == true` and refuses with `ERR_BOUNDARY_CORRELATION_OR_CLOCK` (exact-once observation folding). Re-submitting `ClockTick(bseal, tOld)` with `tOld <= bnd.clock` refuses cleanly without rolling back `bnd.clock`.

---

### 5.3 Concurrent Lock-Free Async Skew Races (`C3`) & How the Kernel Resolves Them

| Async Race Scenario Across Independent Streams | Potential Hazard Under Naive Design | Exact Proved Floor Mechanism Resolving the Race |
| :--- | :--- | :--- |
| **R1 · Write-Then-Delegate / Widening Skew:** Owner writes secret `k_sec` on `σ` at epoch `e_0`, then immediately creates a `ForwardFromGrantEpoch` delegation (with zero intervening `ManagePolicy`) or widens `Visibility`. | Off-by-one `grantEpoch := scopeEpoch` (`= e_0`) leaks `k_sec`, or grantee uses `PinSnap(e_0)` to read historical snapshot before grant! | `stepCreateDelegationSlice` (`CE11`) and `applyPolicyPatch` stamp `grantEpoch / wStamp := sst.scopeEpoch + 1` (`e_0 + 1`). Every query (`evalRead`, `mopRead`, `resExpKey` even on `PinSnap(0)`, `canReadDigest`, `evalReadInbound`) checks `ew >= eMin` against **current** `CheckScopeRead`, hiding all `ew <= e_0` (`Safe_DelegationForwardFromGrantEpochExcludesPreGrant`). |
| **R2 · Mid-Flight Delegation Revocation Skew:** Principal or ancestor revokes `d_k` on `σ` (or target `inbScope`) while sub-agent `a_m` has in-flight reads, writes, frames, asks, or forwards under `[..., d_k, ..., d_m]`. | Stale epoch hint allows post-revocation read, or `opSubmitInbound`/`opForwardInbound` falls back to unrevoked slice on another scope. | `evalRead` ignores `_staleEpochHint?`; `execArtifactMicroOp` recomputes `hLive` at every micro-op; `evScopeLinkRevoke` writes explicit `revokedOnScope := true` tombstones even when no slice existed (`CE2`), checked directly on `nstTgt.inbScope` and `opForwardInbound` (`Safe_TransitiveRevocation`). |
| **R3 · Concurrent Mutual `SetDeps` Cycle:** Layer $A$ sets `deps = [B]` on `homeLog_Σ(exp_A)` concurrently while Layer $B$ sets `deps = [A, :base]` on `homeLog_Σ(exp_B)` (`C3` — no cross-layer lock). | Infinite recursion / stack overflow during `resolve` or `evalSelfKnowledge`, or silent omission of cycle warning when keys resolve early. | Both `SetDeps` commits succeed lock-free; `resExpKey` and pure graph-DFS `collectDepCycleDiags` (`CE7`) bound depth by `activeNodes.length + 1`, cut `vUp ∈ ancestors` emitting `CycleDiag.backEdge`, skip revisited `(vUp, t)`, and fall through cleanly to `:base` (`Safe_ResolutionTotalAndCycleBounded`). |
| **R4 · Post-Promotion Contributor Policy Narrowing:** Group $G$ promotes `Tool` from contributor $u_j$ whose transitive dep `Helper` resolved in `expScope(L_uj)` (`PublicAuth`), after which $u_j$ narrows `expScope(L_uj)` to `OwnerOnly`. | Readers of $G$ (`PublicAuth` or `AclGrant` team members) suddenly get broken `resolve` or `CanReadDigest = false` on `Helper`. | `opCommitPromotion` verifies `VisSubsumes` closure at commit and **atomically re-anchors** all `(d, art) ∈ aClos` into `G.expScope.scopeArtifacts` and `kExt` into `G.expScope.anchoredClosure` at `ePromo = scopeEpoch + 1`, while `resExpKey` admits `AclGrant` readers (`CE7`) (`Safe_PromotionDependencyClosure`). |
| **R5 · Watch Emission Before Revocation, Reaction After Revocation:** Write at `e_2` emits `WatchEvent` `ev_1` to agent `a_B`; before `a_B` reacts, owner revokes `a_B`'s grant or narrows `σ_src`. | `a_B` consumes `ev_1` after revocation to infer/react to `σ_src`, or replays `ev_1` twice across interleavings. | `lblReactive` checks permanent `evId ∉ consumedWatchIds` (`CE6`) AND re-verifies live `evalChain` + `checkScopeRead` (`wev.writeEpoch >= eMinWatch`) at **consumption time**, refusing stale post-revocation reactions (`Safe_GrantWatermarkAndRevocationEpoch`). |
| **R6 · Mid-Review TOCTOU Artifact/Manifest Swap:** Steward approves `(Tool, d_clean)` on `propId`; contributor mutates `L_src` overlay or alters `CapMask.declassifyEdges` / high-bit payload before `CommitPromotion`. | Naive `:head`-based promotion or truncated/partial digest commits backdoored `CapMask` or unapproved code. | Proposals and approvals bind `expectedBundle` of exact `Digest`s; `artifactDigest` is untruncated and provably injective over **all** `Artifact` + 8 `CapMask` fields (`CE1`, `artifactDigest_injective`), verified against supplied `payloads` at commit (`Safe_PromotionDigestMatchAntiTOCTOU`). |
| **R7 · Expired/Bogus `AuthInit` Flood vs. Historical Replay:** Attacker floods `lblAuthInit` for `p_u` and waits for `ClockTick` cleanup to replay an older attested `ReqId`. | Either pending queue stays wedged forever (DoS) OR pruning `pendingAuth` forgets `ReqId` and allows replay resurrection. | `evClockTick` and `evAuthObsFailed` immediately prune expired/failed entries from `pendingAuth` (freeing slots) while **permanently retaining `reqId ∈ bnd.usedReqIds`** (`CE5`, `Safe_AuthInitReqIdPermanentAntiReplay`). |

---

### 5.4 Complete Four-Way Traceability Matrix (`02` $\leftrightarrow$ `03` $\leftrightarrow$ `04-lean` $\leftrightarrow$ `05`)

#### Table 5.4A — Constitutional Invariants (`C1..C3`), Product Axioms (`P1..P30`), & Empirical Cuts (`E1..E3`)

| `02-prose-axioms.md` (`rev: 3`) | `03-math-problem.md` (`rev: 4`) | `04-lean/` Kernel & Deductive Theorems (`rev: 4`) | `05-derived-spec.md` (`rev: 2`) |
| :--- | :--- | :--- | :--- |
| `C1` (Append-Only Log Is Truth & Stream-Local Replay) | `M1, M2, M6, M13, M14, M19, M24, M25, M31, M35` | `CommittedEvent`, `foldLocal`, `materialize`, `Safe_ReplayDeterminism`, `Safe_ReplayDeterminism_ColdInterleaving`, `Safe_UnforgedObservations` | §1.1, §1.3, §2.3, §2.5 |
| `C2` (Spectrum + One Mutable Default, Minimal Floor) | `M2..M6, M8..M11, M15, M16, M20..M23, M26, M28, M30..M35` | `Visibility`, `EnrollmentPolicy`, `CapMask`, `DepEdgeMode`, `OverlayCell`, `Persistence`, `GrantHistoryMode`, `d0*`, `Reach_InSystemExtension` | §1.1, §2.5, §3.1–§3.3, §4.1–§4.5 |
| `C3` (Independent Layers Have No Global Lock) | `M6, M8, M11, M13, M16, M17, M23, M24, M30, M31, M35` | `isCustomStream`, `ExpSnapshot`, `resolve`, `Safe_ResolutionTotalAndCycleBounded`, `Safe_PinnedPrefixInvariance` | §1.1, §1.2, §3.4, §5.3 |
| `P1` (Shared Ground `:base` Kept as Mutable Data) | `M1, M7, M13, M16, M26` | `v0`, `initLocal`, `opStoreArtifact`, `opSetOverlay`, `Reach_InSystemExtension`, `Reach_InSystemExtension_H1` | §1.2, §3.1, §3.2 |
| `P2` (Open-Domain Creation & Code-as-Data Storage) | `M7, M12, M13, M16, M18, M26, M29, M34` | `ArtKind`, `Artifact`, `artifactDigest_injective`, `Safe_ArtifactCapabilityConfinement` | §2.1, §3.1.D, §3.5 |
| `P3` (Post-Genesis Extensibility Without Clojure Redeploy) | `M2, M5, M15, M16, M26` | `opCreateNode`, `CredRule.extClaim`, `VerifierRef`, `Reach_InSystemExtension`, `Reach_SelfBoundVerifierLogin` | §2.2, §3.1, §3.3 |
| `P4` (Access Control Governing `:base` & Layer Autonomy) | `M1, M3, M4, M16, M26, M27, M29` | `rootAuthOnScope`, `scopeMaxAuthority`, `PolicyPatch`, `Safe_NoImpersonationByFoundationSteward`, `Safe_NoPolicyEscalationFromWrite` | §3.1.C, §3.3 |
| `P5` (Closed Composable $N$-User Machinery) | `M1, M16, M26, M31` | `NodeId`, `opCreateNode`, `opUnoverride`, `Safe_UnoverrideRestoresUpstream`, `Safe_ResolutionTotalAndCycleBounded` | §1.2, §3.1.E, §3.4 |
| `P6` (Accountable `PrincipalId`, Enrollment, Zero Ghost Oracles) | `M1, M3, M5, M8, M13..M15, M19, M25..M28, M30, M35` | `Label` (9 grounded constructors), `msgEnrollSponsor`, `verifySponsorPrinAuth`, `Safe_UnforgedObservations` | §1.2, §2.1, §2.2.B, §2.4 |
| `P7` (`PrincipalId` / `SignInWaySpec` / `AuthBinding` + 2-Phase Login) | `M2, M5, M14, M15, M19, M25..M28` | `VerifierRef`, `PendingAuthChallenge`, `usedReqIds`, `lblAuthInit`, `lblAuthComplete`, `Safe_NoImpersonationByFoundationSteward`, `Safe_AuthInitReqIdPermanentAntiReplay` | §2.1, §2.2.A, §2.2.C, §5.2 |
| `P8` (`AgentKeySig` Multi-Scope Delegation, `MaxTriggers`, Defensive Revoke) | `M4, M5, M8, M13..M15, M17, M23, M30, M35` | `LinkCore` (`parentLinkId?`), `evalChain`, `lblAgentRevoke`, `evalChain_parentLink_provenance`, `Safe_DelegationAttenuation`, `Safe_TransitiveRevocation`, `Safe_AncestorDefensiveRevokeCompleteness` | §2.4, §4.1 |
| `P9` (Separation of `LogId`, `ScopeId`, & `LayerId`) | `M1, M3, M6, M13, M16, M24, M27..M29, M31, M32` | `LogId`, `ScopeId`, `ScopeRole`, `NodeId`, `ExpSnapshot`, `Safe_RecoveryScopeIsolation` | §1.2, §1.3, §3.2 |
| `P10` (Product-Lattice `Visibility`, `EnrollmentPolicy`, & $d_0$) | `M3, M15, M16, M24, M26, M27, M29, M32` | `ToppedFinset`, `Visibility`, `visAllows`, `visSubsumes`, `EnrollmentPolicy`, `mkInitialScopeState` | §2.2.B, §3.1.B, §3.2 |
| `P11` (Scoped `CanReadDigest`, Explicit `CapMask`, 2-Run Non-Interference) | `M4, M7, M12, M16, M18, M20, M22, M23, M29, M34, M35` | `canReadDigest`, `InvCtx`, `execArtifactMicroOp`, `Safe_NoUnauthorizedDeclassification_NonInterference`, `Safe_NoUnauthorizedDeclassification_SelectiveNonInterference` | §3.1.C–D, §3.5 |
| `P12` (Default Pure Confined Tool Invocation) | `M4, M12, M18, M29` | `CapMask.d0Pure`, `CapMask.d0Local`, `opBeginInvoke`, `Reach_ConfinedArtifactExecution` | §3.1.C, §3.5 |
| `P13` (Pure Transforms vs. Floor External I/O & Clock Seam) | `M2, M12, M13, M18, M19, M25, M26, M29` | `evalExpr`, `BoundarySeal`, `ScopeLocalState.boundaryObs`, `evalReadBoundaryObs`, `Safe_UnforgedObservations`, `Reach_AttestedObservationFold` | §2.3, §3.1.A, §3.4.A |
| `P14` (Read-Only Deployed `FloorPrimitiveManifest`) | `M2, M9, M21, M24, M33` | `Config.uDep`, `evalSelfKnowledge`, `Safe_Bucket3IffUniverseObstruction` | §2.1, §3.4.C, §4.3 |
| `P15` ($K$-Deep Graph & Scope-Gated Cycle-Safe `resolve`) | `M6, M16, M24, M30, M31` | `opSetDeps`, `checkScopeRead`, `resExpKey`, `resolve`, `Safe_ResolutionTotalAndCycleBounded`, `Reach_ConcurrentCycleCutWithDiagnostic` | §3.1.E, §3.4.A–B |
| `P16` (`DepEdgeMode` Spectrum, Channel Cursors, & Pin Invariance) | `M5, M6, M16, M24, M26, M27, M31` | `DepEdgeMode`, `opPublishChannel`, `resolveAtCursor`, `Safe_PinnedPrefixInvariance`, `Reach_LiveVsPinnedAndUnoverride` | §3.1.E, §3.4.B |
| `P17` (3-State `OverlayCell` & Clean `Unoverride`) | `M6, M7, M16, M31` | `OverlayCell`, `opSetOverlay`, `opUnoverride`, `Safe_UnoverrideRestoresUpstream` | §3.1.E, §3.4.B |
| `P18` (Default `Inherit` Fall-Through on Overlays) | `M6, M16, M31` | `d0OverlayCell`, `resExpKey`, `Safe_UnoverrideRestoresUpstream` | §3.1.E, §3.4.B |
| `P19` (Layer Self-Knowledge & Clarity of Answerability) | `M6, M24, M31, M33` | `collectDepCycleDiags`, `SelfKnowledgeReport`, `evalSelfKnowledge` | §3.4.C |
| `P20` (Bidirectional RFC, Ask, Upward Reply, & Watch Flow) | `M9..M11, M20..M23, M32..M35` | `InboundRecord`, `TriageEntry`, `opSubmitInbound`, `opTriageInbound`, `opSubscribeWatch`, `Reach_AllThreeBuckets` | §4.2, §4.3, §4.5 |
| `P21` (Uniform $K$-Deep Composition & Dependency-Gated Forwarding) | `M9, M10, M20..M22, M24, M32..M35` | `opForwardInbound` (`forwarders`, `!revokedOnUp`), `evalReadInbound`, `Safe_InboxSenderIsolation` | §4.2.B–C |
| `P22` (Non-Spoofable, Submitter-Isolated, Floor-Sized Quota Asks) | `M3, M4, M9, M18, M20, M24, M32` | `payloadSize`, `openInboundCount`, `evalReadInbound_agent_respects_watermark`, `Safe_InboxSenderIsolation`, `Safe_NoReplySpoofing`, `Safe_PerSenderQuotaNonStarvation` | §4.2.A–C |
| `P23` (Default Inbound Ask Eligibility & Anti-Spam Quotas) | `M3, M9, M20, M26, M32` | `d0InboundQuota`, `allowReaderAsks`, `readerAskMaxVis`, `Reach_ReadOnlyCrossNodeSubmission` | §3.1.C, §3.2, §4.2.A |
| `P24` (Three-Bucket Triage Connecting User, Steward, & Repo) | `M9, M21, M33` | `TriClass` (`cat1`, `cat2`, `cat3`), `opTriageInbound`, `Reach_AllThreeBuckets` | §4.3 |
| `P25` (Floor-Verified Triage Witnesses & Unfakeable Bucket 3) | `M9, M21, M33` | `checkCat1Pointers`, `Safe_Bucket1ValidVisibleWitness`, `Safe_Bucket3PointwiseIff`, `Safe_Bucket3IffUniverseObstruction` | §4.3 |
| `P26` (Digest-Pinned, `CanReadDigest`-Gated, Re-Anchored Promotion) | `M3, M7, M10, M22, M34` | `transClosure`, `resExpSubsumed`, `opCommitPromotion`, `Safe_PromotionDigestMatchAntiTOCTOU`, `Safe_PromotionDependencyClosure`, `Reach_ValidPromotion` | §4.4 |
| `P27` (Unified `Nat` Fuel `E_fuel`, Watch Clamping, Quiescence) | `M11, M12, M17..M19, M23, M35` | `eFuel`, `WatchId`, `consumedWatchIds`, `emitWatchEventsForWrite`, `Safe_ReactiveFuelStrictDecrease`, `Safe_ReactiveWellFoundedQuiescence`, `Safe_PermanentWatchSingleConsumption` | §2.1, §2.4, §4.5 |
| `P28` (Parameterized `CascadeSteps`, `Persistence`, `subTag`, `quorum`) | `M8..M11, M17, M21..M23, M30, M33..M35` | `Bound`, `Persistence`, `cascadeSteps`, `quorum`, `requiredChecks`, `PolicyPatch` | §3.2, §3.3, §4.1, §4.3–§4.5 |
| `P29` (Stream-Local Watermarks `GrantHistoryMode` & `revEpoch`) | `M6, M8, M16, M17, M23, M24, M26, M30, M35` | `GrantHistoryMode`, `checkRootScopeReadWatermark`, `Safe_GrantWatermarkAndRevocationEpoch`, `Safe_DelegationForwardFromGrantEpochExcludesPreGrant` | §3.3, §3.4.A, §4.1.B, §5.3 |
| `P30` (Replay-Safe Non-Brickable Scoped Layer & `:base` Recovery) | `M2, M5, M13, M15, M27, M28` | `ScopeRecSig`, `opRecoverNode`, `opRotateRecoveryAnchors`, `Reach_UniversalScopedRecovery`, `Safe_RecoveryScopeIsolation` | §2.2.D, §2.5 |
| `E1` (Human Prose Intent $\to$ Formal `reqPrims`) | §4.2 Cut `E1` (`M20, M21, M33`) | `InboundRecord.reqPrims`, `opClarifyInbound` (root-submitter exclusive), `Safe_Bucket3IffUniverseObstruction` | §4.2.B, §4.3 |
| `E2` (Pre-Attestation External Physical Truth & Key Custody) | §4.2 Cut `E2` (`M2, M5, M14, M15, M19, M25, M27, M28`) | `BoundarySeal` (`kBnd`), `extClaimKey`, `Safe_UnforgedObservations`, `Safe_NoImpersonationByFoundationSteward` | §2.1–§2.3 |
| `E3` (Domain Utility of Pure Outputs & Out-of-Scope Spatial UI) | §4.2 Cut `E3` (`M7, M12, M18, M29, M31, M34`) | `Value`, `evalExpr`, `Safe_NoUnauthorizedDeclassification`, `Safe_PinnedPrefixInvariance` | §3.1.A, §3.5 |

#### Table 5.4B — Hostile Stories (`H1..H12`) & Gate G1 Red-Team Counterexample Closures (`CE1..CE11`)

| Story / Red-Team ID | `04-lean/` Verification Theorems (`Falsify.lean`, `RedTeamCheck.lean`, `Theorems/*.lean`) | Enforcing Mechanism & Section in `05-derived-spec.md` |
| :--- | :--- | :--- |
| `H1` (`H-Bootstrap`) | `Falsify.H1_verified`, `Reach_InSystemExtension`, `Reach_InSystemExtension_H1` | Post-genesis steward grant, new `Verifier`/`Schema`/`Operator`, `PublishChannel`, 2-phase external login, layer creation & execution with fixed `uDep` (§1.2, §2.2, §3.1). |
| `H2` (`H-Lockout`) | `Falsify.H2_verified`, `Reach_UniversalScopedRecovery`, `Safe_RecoveryScopeIsolation`, `Reach_LockoutAndFunctionalRepair_H2` | Replay-safe `ScopeRecSig(L)` (`recoveryEpoch + 1`) restoring admins + functionally repairing `Σ(L)` overlays/policies with zero cross-layer authority (§2.2.D). |
| `H3` (`H-Impersonation`) | `Falsify.H3_verified`, `Safe_NoImpersonationByFoundationSteward`, `Reach_SelfBoundVerifierLogin` | Self-sovereign `PrincipalAuthBinding` (`PinVerifierDigest` default), `extClaimKey` verification, `pkEph`/`skEph` 2-phase binding, TTL/fail slot cleanup (§2.2.A, §2.2.C). |
| `H4` (`H-ConfusedDeputy`) | `Falsify.H4_verified`, `Safe_ArtifactCapabilityConfinement`, `Safe_NoUnauthorizedDeclassification_NonInterference`, `Safe_NoPolicyEscalationFromWrite` | Zero-ambient `ctx.cap ⊓ cLive`, taint-before-lookup total `mopRead`/`evalExpr`, `checkFrameTaint` gate, disjoint `writeScopes` vs `managePolicyScopes` (§3.1.C, §3.5). |
| `H5` (`H-InboxAbuse`) | `Falsify.H5_verified`, `Safe_InboxSenderIsolation`, `Safe_NoReplySpoofing`, `Safe_PerSenderQuotaNonStarvation` | `(quotaSender, reqId)` partitioning, `evalReadInbound` product-lattice check, `triageNodes` gate, Floor-measured `payloadSize` + `openInboundCount` admission gate (§4.2). |
| `H6` (`H-TOCTOU & Promotion`) | `Falsify.H6_verified`, `artifactDigest_injective`, `Safe_PromotionDigestMatchAntiTOCTOU`, `Safe_PromotionDependencyClosure` | `CanReadDigest` gate, injective `artifactDigest` match, `VisSubsumes` BFS `transClosure`, atomic target re-anchoring of `aClos` + `kExt` at `ePromo` (§3.1.D, §4.4). |
| `H7` (`H-EvolutionRugPull`) | `Falsify.H7_verified`, `Safe_PinnedPrefixInvariance`, `Safe_UnoverrideRestoresUpstream`, `Reach_LiveVsPinnedAndUnoverride` | Non-clamped `PinSnap(t0 <= scopeEpoch)`, self-contained `expSnaps`, `PublishChannel`, separated `privScope` vs `expScope` overlays, `opUnoverride` (§3.1.E, §3.4.B). |
| `H8` (`H-ReactiveStorm & Skew`) | `Falsify.H8_verified`, `Safe_ReactiveWellFoundedQuiescence`, `Safe_GrantWatermarkAndRevocationEpoch` | `min(cascadeSteps, hParent)` (`0` = manual-only), single-use `WatchId`, strict `Nat` `E_fuel` decrease across all `isAutoLabel` steps, `scopeEpoch + 1` watermarks (§4.5, §5.3). |
| `H9` (`H-FakeEscalation`) | `Falsify.H9_verified`, `Safe_Bucket1ValidVisibleWitness`, `Safe_Bucket3IffUniverseObstruction`, `Reach_AllThreeBuckets` | Declared-dep `opForwardInbound` preserving `rootSubmitter` & `reqPrims` + `forwarders` lineage, readable Bucket-1/2 pointers, `uObs ∈ reqPrims \ uDep` biconditional (§4.2, §4.3). |
| `H10` (`H-ConcurrentCycle`) | `Falsify.H10_verified`, `Safe_ResolutionTotalAndCycleBounded`, `Reach_ConcurrentCycleCutWithDiagnostic` | Lock-free `opSetDeps`, Step-0 start-scope `CheckScopeRead` gate, `activeNodes.length + 1` fuel + `ancestors`/`visited` cycle cut with `CycleDiag.backEdge` (§3.4.B–C, §5.3). |
| `H11` (`H-TransitiveRevoke`) | `Falsify.H11_verified`, `Safe_DelegationAttenuation`, `Safe_TransitiveRevocation`, `Reach_MultiHopDelegationAndSelectiveRevoke` | `AgentKeySig` (`agentNonce`), multi-scope `triggersUsed + 1` on all chain links, `MaxTriggers`-exempt defensive `lblAgentRevoke`, atomic transitive revocation (§4.1). |
| `H12` (`H-ExternalIOSpoof`) | `Falsify.H12_verified`, `Safe_ReplayDeterminism`, `Safe_UnforgedObservations`, `Reach_AttestedObservationFold` | `k_bnd`-sealed `BoundaryObs`/`ClockTick`, refusal of `mopForgeObservation`, stream-local `foldLocal` cold replay equivalence (§1.3, §2.3, §3.5). |
| `CE1` (Untruncated Injective Digests) | `artifactDigest_injective`, `AttackRejected_CE1_DigestCollisionAndTOCTOU` | Prefix-free untruncated `artifactDigest` covering all 6 `Artifact` fields and all 8 `CapMask` fields (§2.1, §4.4). |
| `CE2` (Inbox Scope & Tombstone Revoke) | `AttackRejected_CE2_InboxScopeRevocationBypass`, `Safe_TransitiveRevocation` | `emitAskCaps` evaluated strictly on `nstTgt.inbScope`; explicit `revokedOnScope := true` tombstones on `evScopeLinkRevoke`; `!revokedOnUp` on `opForwardInbound`; non-admin revoke restricted to `σ ∈ lc.scopes` (§1.3, §3.5.B, §4.1.D, §4.2.B). |
| `CE3` (Causal Delegation Lineage) | `evalChain_parentLink_provenance`, `AttackRejected_CE3_UnsolicitedLinkCrossLayerRevoke` | `LinkCore.parentLinkId?` populated via `resolveDelegationParentLink` and verified in `evalChain` and `climbLinkAncestor` (§4.1.A–D). |
| `CE4` (Domain-Separated Sponsor Sig) | `AttackRejected_CE4_StewardSponsoredFrontRunOrWipe` | Dedicated `MsgEnrollSponsor(pSp, prinNonce, layerTarget, pNew)` in `verifySponsorPrinAuth` (§2.1, §2.2.B). |
| `CE5` (Permanent `usedReqIds`) | `Safe_AuthInitReqIdPermanentAntiReplay`, `AttackRejected_CE5_AuthObsDuplicateReplayResurrection` | Monotonic never-erased `BoundaryLocalState.usedReqIds` preserved across `evClockTick` and `evAuthObsFailed` (§1.3, §2.1, §2.2.C). |
| `CE6` (`WatchId`, `consumedWatchIds`, Full Taint) | `Safe_PermanentWatchSingleConsumption`, `Safe_NoUnauthorizedDeclassification_TaintGate_Full`, `AttackRejected_CE6_*` | Structured 4-tuple `WatchId` + monotonic `consumedWatchIds`; uniform `checkReactiveTaint` across all `CoreOp`s + target-scope taint on `mopDelegate`; atomic 3-scope `SetCascadeSteps` (§1.2, §2.1, §3.3, §3.5.B, §4.5). |
| `CE7` (`AclGrant` Resolve, Watermarks, `boundaryObs`, Anchor Gate, Cycle DFS) | `evalReadInbound_agent_respects_watermark`, `Safe_PromotionDependencyClosure`, `AttackRejected_CE7_*` | `AclGrant`-compatible `resExpKey`; `CheckScopeRead` watermark in `evalReadInbound`; exclusive `ScopeRecSig` gate on `opRotateRecoveryAnchors`; dedicated `ScopeLocalState.boundaryObs`; pure DFS `collectDepCycleDiags` (§1.3, §2.2.D, §2.3, §3.4.B–C, §4.2.C). |
| `CE8` (Dual Declassification on `mopExternalIO`) | `Safe_NoUnauthorizedDeclassification_SelectiveNonInterference`, `AttackRejected_CE8_And_PositiveDualDeclass_verified` | Both `opRequestExternalIO` and `mopExternalIO` enforce taint declassification to **both** `ToExtIO(prim)` **and** `ToScope(σDst)` (§2.3, §3.5.B). |
| `CE9` (Universal `evalChain` & Reactive Fuel-Split Gate) | `Safe_DelegatedAndReactiveRequireValidEvalChain`, `AttackRejected_CE9a_And_CE9b_verified` | `capAtScope(σHost).isSome` on `opEndInvoke`; `activeScopes.any(capAtScope.isSome) && reactiveTaint?.isNone` on `opSplitFuelToSubAgent` (§3.5.C, §4.1.C, §4.5.C). |
| `CE10` (Exact Link-Count Fuel in Defensive Revoke) | `Safe_AncestorDefensiveRevokeCompleteness`, `AttackRejected_CE10_Deep54HopDefensiveRevoke_verified` | `isLinkAncestorActor` uses `totalStoredLinksCount(M) + 1` fuel, succeeding across arbitrary $m$-hop chains on fixed streams (§4.1.D). |
| `CE11` (`scopeEpoch + 1` Delegation Pre-Grant Exclusion) | `Safe_DelegationForwardFromGrantEpochExcludesPreGrant`, `Safe_GrantWatermarkAndRevocationEpoch`, `AttackRejected_CE11_And_PostGrantAdmitted_verified` | `stepCreateDelegationSlice` and defensive watermark/tombstone fallbacks stamp `sst.scopeEpoch + 1`, excluding all pre-grant entries even with zero intervening `opManagePolicy` while admitting immediate post-grant writes (§3.3, §3.4.A, §4.1.B, §5.3). |
