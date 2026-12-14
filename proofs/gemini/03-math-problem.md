rev: 5
depends_on_rev: 5

# 03 — Clean-Room Mathematical Problem Formulation

This document translates `02-prose-axioms.md` (`rev: 5`) into a **noun-free, computable pure mathematical specification** (`M1–M15`) directly encodable as pure Lean 4 `structure` / `inductive` / `DecidableEq` types (supporting both executable `#eval` trace falsification and unbounded deductive proofs with zero Mathlib and zero decorative category theory).

**Clean-Room Structural Rule:** Sections 1–4 contain **only** pure mathematical terminology (zero product nouns and zero overloaded spatial/organizational nouns). Section 5 supplies the exact two-way dictionary and 100% forward/reverse traceability against `02-prose-axioms.md` (`rev: 5`: `C1–C3`, `P1–P44`, `T1–T9`, `H1–H12`, `§5.5`, and `§6` Empirical Semantic Cut). Section 6 documents the exact resolution of every Wave 1C, Gear 4A, and Gate G1 audit item.

---

## 1. Separated Entity Algebras, Substrate Floor, & Log-Fold Semantics (`M1–M4`)

Throughout Sections 1–4, finite maps $A \rightharpoonup_{\text{fin}} B$ and finite sets $\mathcal{P}_{\text{fin}}(A)$ denote computable finite representations over types with decidable equality (realizable directly in pure Lean 4 via `List (A × B)` / `List A` for simultaneous `#eval` execution and structural induction).

### M1 · Disjoint Principal Kinds, Container Handles, & Immutable Identity Domains
Let the countable, pairwise-disjoint tagged identifier domains (each isomorphic to $\mathbb{N}$ with decidable equality) be:

1. **Four Disjoint Authority / Principal Kinds (No Ambient Super-Principal):**
   - $\mathcal{P}_{\text{hum}}$ (`HumanId`): accountable human principals (unbounded cardinality $N \in \mathbb{N}$).
   - $\mathcal{P}_{\text{agt}}$ (`AgentId`): delegated agent principals (zero ambient rights; always act under a human-rooted delegation chain).
   - $\mathcal{I}_{\text{scp}}$ (`ScopeId`): access-control, policy, and visibility boundaries.
   - $\mathcal{K}_{\text{rec}}$ (`RecoveryAnchor`): split strictly into per-scope recovery anchors $R_{\text{scp}} \in \mathcal{K}_{\text{scp}}$ and per-human recovery anchors $R_{\text{hum}} \in \mathcal{K}_{\text{hum}}$.
   - Write $\mathrm{Actor} ::= \mathrm{hum}(p \in \mathcal{P}_{\text{hum}}) \mid \mathrm{agt}(a \in \mathcal{P}_{\text{agt}}, d \in \mathcal{I}_{\text{del}})$.
2. **Four Disjoint Container Handles (Fresh-ID Enforced on Creation):**
   - $\mathcal{I}_{\text{str}}$ (`StreamId`): append-only write-ordering log identities.
   - $\mathcal{I}_{\text{scp}}$ (`ScopeId`): access-control, stewardship, and visibility boundaries.
   - $\mathcal{I}_{\text{vw}}$ (`ViewId`): read-time dependency-overlay composition views.
   - $\mathcal{I}_{\text{ch}}$ (`ChanId`): separated append-only inbound request/proposal channel identities.
3. **Immutable Content & Provenance Identities:**
   - $\mathcal{H}$ (`RevId`): immutable content-addressed revision identities.
   - $\mathcal{I}_{\text{del}}, \mathcal{I}_{\text{ask}}, \mathcal{I}_{\text{prop}}, \mathcal{I}_{\text{sess}}, \mathcal{I}_{\text{wat}}, \mathcal{I}_{\text{obs}}$: delegation, request, promotion-proposal, session, watch, and Floor-obstruction identities.
4. **Names, Keys, Tags, Primitives, & Logical Time:**
   - $\mathrm{Sym}$, $\mathrm{FactKey}$, $\mathrm{ChanName}$, $\mathrm{TaskTag}$, $\mathrm{WorkflowSubTag}$, $\mathrm{PredId}$, $\mathrm{Val}$ (with computable Floor size function $\mathrm{payloadBytes} : \mathrm{Val} \to \mathbb{N}$), and $\mathrm{Tick} := \mathbb{N}$.
   - Pairwise-disjoint deployed primitive sets $\Pi_{\text{pure}}, \Pi_{\text{ver}}, \Pi_{\text{io}}$ inside universal primitive universe $\Pi_{\text{univ}} \supseteq \Pi_{\text{all}} := \Pi_{\text{pure}} \uplus \Pi_{\text{ver}} \uplus \Pi_{\text{io}}$.

### M2 · Immutable Substrate Configuration (The Floor $\mathcal{F}$) & Unforgeable Manifest
A **substrate configuration** $\mathcal{F}$ is fixed immutably at genesis and never mutated by any transition in `step`:

$$
\mathcal{F} := \bigl(\Pi_{\text{pure}},\; \Pi_{\text{ver}},\; \Pi_{\text{io}},\; \mathrm{Verify},\; \mathrm{floorObstructed},\; \ell_0,\; S_0,\; C_0,\; R_0^{\text{scp}},\; R_0^{\text{hum}},\; B_{\text{max}},\; Q_{\text{cap}},\; M_{\text{pay}}\bigr)
$$

where:
1. **Unforgeable Deployed Primitive Manifest & Obstruction Predicate:** $\mathcal{F}.\Pi_{\text{all}} := \Pi_{\text{pure}} \uplus \Pi_{\text{ver}} \uplus \Pi_{\text{io}} \subseteq \Pi_{\text{univ}}$ is finite, universally readable, and immutable; $\mathcal{F}.\mathrm{floorObstructed} : \mathrm{TaskReq} \to \mathrm{Bool}$ is a pure, immutable substrate-level obstruction predicate fixed at deployment time (zero post-genesis magic oracle).
2. **Bootstrap Verification Semantics:** $\mathrm{Verify} : \Pi_{\text{ver}} \times \mathrm{AuthCfg} \times \mathrm{Key} \times \mathrm{Proof} \to \mathrm{Bool}$ is pure and deterministic over tagged keys:
   $$
   \mathrm{Key} ::= \mathrm{privKey}(p \in \mathcal{P}_{\text{hum}}, n \in \mathbb{N}) \mid \mathrm{scopeRecKey}(scp \in \mathcal{I}_{\text{scp}}, n \in \mathbb{N}) \mid \mathrm{humRecKey}(p \in \mathcal{P}_{\text{hum}}, n \in \mathbb{N}).
   $$
   $\mathrm{Verify}(\nu, c, k, \pi) = \mathrm{true}$ requires $\nu \in \mathcal{F}.\Pi_{\text{ver}}$, $c.\mathrm{valid} = \mathrm{true}$, and $\pi.\mathrm{key} = k$. An explicit adversary knowledge predicate $\mathrm{Possesses}(\text{caller}, \pi)$ models unforgeability: human $p$ possesses proofs only for $\mathrm{privKey}(p, \_)$ (and its own $\mathrm{humRecKey}(p, \_)$ when custodian), and scope recovery custodians possess proofs only for their scope's $\mathrm{scopeRecKey}(scp, \_)$.
3. **Genesis Root Anchor:** $\ell_0 = (\ell_0^{\text{str}}, \ell_0^{\text{scp}}, \ell_0^{\text{vw}}, \ell_0^{\text{ch}})$ is the initial shared root bundle; $S_0 \subseteq \mathcal{P}_{\text{hum}}$ ($S_0 \neq \emptyset$) initializes $\mathrm{stewards}(\ell_0^{\text{scp}})$; $C_0$ seeds genesis Floor credential bindings for $S_0$; $R_0^{\text{scp}} = (\nu_{\text{rec}}, c_{\text{rec}}, \mathrm{scopeRecKey}(\ell_0^{\text{scp}}, 0))$ (with $\nu_{\text{rec}} \in \Pi_{\text{ver}}, c_{\text{rec}}.\mathrm{valid} = \mathrm{true}$) seeds the guaranteed non-empty recovery anchor for $\ell_0^{\text{scp}}$; $R_0^{\text{hum}}$ seeds personal recovery anchors for $S_0$.
4. **Hard Per-Sender Substrate Resource Ceilings:** $B_{\text{max}} \in \mathbb{N}^+$ (max per-trigger automated reaction fuel), $Q_{\text{cap}} \in \mathbb{N}^+$ (max per-sender open inbound requests per channel), and $M_{\text{pay}} \in \mathbb{N}^+$ (max Floor-measured payload bytes per request).

### M3 · Append-Only Log Family ($\Lambda$) & Deterministic State Fold ($\mathrm{fold}$)
All durable system history resides in four strictly append-only log structures:

$$
\Lambda := \bigl(\Lambda_{\text{write}},\; \Lambda_{\text{auth}},\; \Lambda_{\text{in}},\; \Lambda_{\text{esc}}\bigr)
$$

- $\Lambda_{\text{write}} : \mathcal{I}_{\text{str}} \rightharpoonup_{\text{fin}} \mathrm{List}\;\mathrm{WriteEvent}$ — independent per-stream logs (lock-free concurrent commits across distinct streams). Every `WriteEvent` is indexed by its stream sequence number $\mathrm{seq} \in \mathbb{N}$; external physical results enter solely as Floor-attested `AttestedExtObs` write events.
- $\Lambda_{\text{auth}} : \mathrm{List}\;\mathrm{AuthEvent}$ — Floor-isolated append-only log of principal enrollments, credential bindings/revocations, recovery-anchor rotations, sessions, delegation grants/revocations/uses, and Floor-emitted obstruction events.
- $\Lambda_{\text{in}} : \mathcal{I}_{\text{ch}} \rightharpoonup_{\text{fin}} \mathrm{List}\;\mathrm{ChanEvent}$ — separated per-channel inbound request, forwarding, clarification, reply, and promotion-proposal logs.
- $\Lambda_{\text{esc}} : \mathrm{List}\;\mathrm{EscEvent}$ — append-only log of manifest-validated external-boundary escalations.

**Append-Only Prefix Order ($\sqsubseteq$):** $l_1 \sqsubseteq l_2 :\iff \exists s,\; l_2 = l_1 \mathbin{+\!\!+} s$; extended pointwise across $\Lambda$ (new stream/channel keys may be added; existing keys grow strictly by suffix append).

**Deterministic Materialized State Fold:**

$$
\mathrm{fold} : \mathcal{F} \times \Lambda \to \mathrm{MatState}
$$

is a pure, total left fold over $(\mathcal{F}, \Lambda)$ alone — explicitly taking **neither** the mutable external world $E$, **nor** transient queues $Q$, **nor** wall-clock time outside logged clock/expiry records. For any stream $s$, prefix length $k \le |\Lambda_{\text{write}}(s)|$, and computable event-visibility predicate $\mathrm{visPred} : \mathbb{N} \to \mathrm{Bool}$, define the **filtered immutable prefix fold**:

$$
\mathrm{foldStreamPrefix}(\Lambda, s, k, \mathrm{visPred}) := \mathrm{List.foldl}\;\mathrm{applyWrite}\;\mathrm{emptyStream}\;\bigl(\mathrm{filterBySeq}\;\mathrm{visPred}\;((\Lambda_{\text{write}}(s)).\mathrm{take}\;k)\bigr).
$$

**Algebraic Lemma (Prefix Immutability):** Whenever $\Lambda \sqsubseteq \Lambda'$ and $k \le |\Lambda_{\text{write}}(s)|$, $(\Lambda'_{\text{write}}(s)).\mathrm{take}\;k = (\Lambda_{\text{write}}(s)).\mathrm{take}\;k$, hence $\mathrm{foldStreamPrefix}(\Lambda', s, k, \mathrm{visPred}) = \mathrm{foldStreamPrefix}(\Lambda, s, k, \mathrm{visPred})$.

### M4 · Eleven Uniform Parameterized Policy Spectrums & Day-1 Default Bundle
Every policy domain where independent scopes, views, or principals may legitimately diverge is modeled as a uniform mutable value domain in $\mathrm{MatState}$ (with separate-kind range constructors collapsed), paired with one explicit day-1 default:

| # | Spectrum Domain (Mutable Data Type) | Exact Uniform Value Domain | Day-1 Mutable Default |
|---|---|---|---|
| 1 | `EdgeBind` (dependency edge mode) | $\mathrm{pin}(k \in \mathbb{N}) \mid \mathrm{track}(ch \in \mathrm{ChanName})$ | $\mathrm{track}(\mathrm{stable})$ |
| 2 | `LocalBind` (3-state local overlay) | $\mathrm{inherit} \mid \mathrm{override}(r \in \mathcal{H}) \mid \mathrm{suppress}$ | $\mathrm{inherit}$ |
| 3 | `Visibility` (scope & request visibility) | $\mathrm{priv}(p) \mid \mathrm{bilateral}(p_1, p_2) \mid \mathrm{group}(scp) \mid \mathrm{pub}$ | personal: $\mathrm{priv}(p)$; root: $\mathrm{pub}$ read / steward write; requests: $\mathrm{bilateral}$ |
| 4 | `GrantCut` (per-stream read-grant history cut) | $\mathcal{I}_{\text{str}} \rightharpoonup_{\text{fin}} \mathbb{N}$ ($0$ = full history vs. per-stream snapshot $|\Lambda_{\text{write}}(s)|$ = forward-only; $0$ for streams created after grant) | forward-only per-stream cursors for bilateral/watch grants; $0$ optional for group membership |
| 5 | `EnrollPolicy` (principal enrollment admission) | $\mathrm{open} \mid \mathrm{vouchedInvite} \mid \mathrm{stewardApproved}$, paired with `untrustedQuota : Nat` | steward-configurable admission with bounded per-sender quota |
| 6 | `QuotaPolicy` (per-sender inbound quota) | $\mathcal{P}_{\text{hum}} \to \mathbb{N}$ ($0$ closed, uniform $q$, or trust-tiered), clamped by $\min(\cdot, \mathcal{F}.Q_{\text{cap}})$ | uniform $q_{\text{def}} \in [1, \mathcal{F}.Q_{\text{cap}}]$ for admitted principals |
| 7 | `PromoGov` (collapsed promotion governance) | $(\mathrm{minApprovals} : \mathbb{N},\; \mathrm{requiredChecks} : \mathcal{P}_{\text{fin}}(\mathrm{PredId}))$ — unifies direct-commit $(0, \emptyset)$, single-steward $(1, \emptyset)$, quorum $(m, \emptyset)$, & gated checks | personal: $(0, \emptyset)$; root/group: $(1, \emptyset)$ |
| 8 | `WatchMode` (observation delivery mode) | $\mathrm{pullOnly} \mid \mathrm{notifyOnChange} \mid \mathrm{autoReact}(a \in \mathcal{P}_{\text{agt}}, d \in \mathcal{I}_{\text{del}})$ | $\mathrm{notifyOnChange}$ |
| 9 | `ExtGrantPolicy` (external-effect allowlist) | $\mathcal{P}_{\text{fin}}(\mathcal{F}.\Pi_{\text{io}})$ | $\emptyset$ (pure-only) |
| 10 | `DelegationLife` (collapsed lifespan) | $\mathrm{bounded}(n \in \mathbb{N}^+) \mid \mathrm{standing}$ — unifies single-act as $\mathrm{bounded}(1)$ | scope-narrow revocable $\mathrm{standing}$ |
| 11 | `FuelBudget` (per-trigger reaction budget) | $B \in \{0, 1, \dots, \mathcal{F}.B_{\text{max}}\}$ ($0$ = manual-only; strictly finite, never $\infty$) | $B_{\text{def}} \in [1, \mathcal{F}.B_{\text{max}}]$ |

**Day-1 Default Bundle Constructor (`CreateBundle`):** Requires strictly **fresh unused IDs** $(s \notin \mathrm{Dom}(\Lambda_{\text{write}}),\; scp \notin \mathrm{allScopes},\; v \notin \mathrm{allViews},\; c \notin \mathrm{Dom}(\Lambda_{\text{in}}))$, linking $v \to s$ with default edge $(\ell_0^{\text{vw}}, \mathrm{track}(\mathrm{stable}))$, assigning $s, v$ to scope $scp$ and $c$ to target $scp$ under the day-1 default profile above. Sharing one stream across views or placing multiple streams in one scope remains natively supported.

---

## 2. Three-Tier Auth, Access Control, View Resolution, & Confined Execution (`M5–M8`)

### M5 · Three-Tier Authentication, Immutable Snapshot Pinning, & Scoped Anti-Hijack Recovery
Authentication and recovery separate strictly into three strata generalized uniformly across scopes:

1. **Mutable Authenticator Catalog ($\mathcal{A}_{\text{cat}}$) & Uniform Per-Scope Stewardship Admission ($\mathcal{A}_{\text{adm}}$):**
   - $\mathcal{A}_{\text{cat}}$ lives in $\Lambda_{\text{write}}(\ell_0^{\text{str}})$ and maps method labels to descriptors $\alpha = (\nu, c)$ with $\nu \in \mathcal{F}.\Pi_{\text{ver}}$ and $c : \mathrm{AuthCfg}$, each carrying content hash $h_\alpha$.
   - Every scope $scp \in \mathcal{I}_{\text{scp}}$ independently maintains a mutable stewardship roster $\mathrm{stewards}(scp) \subseteq \mathcal{P}_{\text{hum}}$ and a mutable stewardship-login admission set $\mathcal{A}_{\text{adm}}(scp) : \mathrm{Option}\;(\mathrm{List}\;\mathrm{MethodHash})$ (generalized uniformly across $\ell_0^{\text{scp}}$ and all scopes; `none` = accept any valid Floor-bound credential, `some hs` = require `h_α ∈ hs` for **all** normal operations exercising or delegating steward/admin/`ManagePolicy` rights on `scp` — explicitly including `UpdatePolicy`, `InvokeTool`, and `GrantDelegation`).
2. **Floor-Isolated Per-Human Credential Store ($\mathcal{B}_{\text{cred}} : \mathcal{P}_{\text{hum}} \rightharpoonup_{\text{fin}} \mathcal{P}_{\text{fin}}(\mathrm{CredBind})$, folded from $\Lambda_{\text{auth}}$):**
   - Each binding $\mathrm{CredBind} := (\nu \in \mathcal{F}.\Pi_{\text{ver}},\; c : \mathrm{AuthCfg},\; k : \mathrm{Key},\; h_\alpha : \mathrm{MethodHash})$ **pins the immutable snapshot** $(\nu, c)$ at enrollment/bind time — login NEVER dereferences a mutable catalog pointer in $\ell_0^{\text{str}}$.
   - **`EnrollPrincipal(p_fresh, bind, recKey_p, vouchOpt)` & `VouchPrincipal(p_target)`:** `EnrollPrincipal` requires $p_{\text{fresh}} \notin \mathrm{Dom}(\mathcal{B}_{\text{cred}})$ (existing human IDs can never be overwritten), `bind.ν ∈ F.Π_ver ∧ bind.c.valid = true ∧ bind.k = privKey(p_fresh, _)`, `recKey_p.ν ∈ F.Π_ver ∧ recKey_p.c.valid = true ∧ recKey_p.k = humRecKey(p_fresh, _)`, and satisfaction of root `EnrollPolicy` (`open` | valid `vouchedInvite` | `stewardApproved` | explicit recovery-vouched admission). `VouchPrincipal` requires the voucher to already be a root steward or an admitted positive-standing principal (never an unvouched zero-quota principal, blocking zero-quota Sybil vouch chains); under `stewardApproved`, peer vouches are strictly ignored when computing effective inbound quotas.
   - **`BindCred(p, bind)` / `RevokeCred(p, bind)`:** Authorized **strictly** for an active **human** session of $p$ itself (with `scopeRestriction = none` — never a scope-recovery session!) or `RecoverPrincipal(p, ...)`, requiring `bind.ν ∈ F.Π_ver ∧ bind.c.valid = true ∧ bind.k = privKey(p, _)` on bind. No steward or scope recovery anchor can touch $\mathcal{B}_{\text{cred}}(u)$ for $u \neq \text{self}$.
   - **`Login(p, bind, proof)`:** Verifies `bind ∈ B_cred(p)`, `F.Verify(bind.ν, bind.c, bind.k, proof) = true`, and `Possesses(caller, proof)`, issuing a human session `(sid, owner := hum(p), scopeRestriction := none, h_α := bind.h_α, expiresAt)`. Every normal operation exercising or delegating steward/admin/`ManagePolicy` rights on scope $scp$ (including `InvokeTool` and `GrantDelegation`) checks `bind.h_α` against $\mathcal{A}_{\text{adm}}(scp)$ (so corrupting $\ell_0$'s $\mathcal{A}_{\text{cat}}/\mathcal{A}_{\text{adm}}$ genuinely locks out all normal root-steward admin paths without affecting any peer user $u$'s authentication on $u$'s own scopes).
3. **Split Anti-Hijack Floor Recovery Anchors (`R_scope` vs. `R_human`, folded from $\Lambda_{\text{auth}}$):**
   - **Per-Scope Recovery Anchor `R_scope(scp) : Option RecoveryAnchor`:** Guaranteed `some r` ($\neq \mathrm{none}$) for $\ell_0^{\text{scp}}$ (initialized to $\mathcal{F}.R_0^{\text{scp}}$) and optional or non-empty for every other scope; rotatable ONLY via `RotateScopeRecovery(scp, proof_old, newAnchor, proof_new)` requiring BOTH a Floor-verified possession proof of the current anchor AND (whenever `newAnchor = some r_new`) `r_new.k = scopeRecKey(scp, _) ∧ F.Verify(r_new.ν, r_new.c, r_new.k, proof_new) = true ∧ Possesses(caller, proof_new)` (and refusing `newAnchor = none` for $\ell_0^{\text{scp}}$). Hence `R_scope(ℓ_0^scp)` remains invariant as a valid, verifiable, possessed anchor across all reachable states. Mutable stream writes never alter `R_scope`.
   - **`RecoverScope(scp, proof_Rscp, repair)`** (specializing to `RecoverRoot` when $scp = \ell_0^{\text{scp}}$):
     - Verifies `R_scope(scp) = some r ∧ F.Verify(r.ν, r.c, r.k, proof_Rscp) = true ∧ Possesses(caller, proof_Rscp)`.
     - Permitted `repair` effects are **strictly confined to `scp`**: (i) reinstate valid catalog descriptor(s) into $\ell_0^{\text{str}}$ (when $scp = \ell_0^{\text{scp}}$), (ii) update $\mathcal{A}_{\text{adm}}(scp)$, `EnrollPolicy` (for $\ell_0^{\text{scp}}$), and `stewards(scp)` (reinstating an existing steward or designating a freshly enrolled unused `HumanId`), and (iii) optionally issue a **strictly scope-restricted recovery session** `(sid, owner := recAnchor(scp), scopeRestriction := some scp, expiresAt)`.
     - **Hard Anti-Hijack Invariant:** `RecoverScope` **never** issues a human session as any existing `HumanId`, **never** modifies any $\mathcal{B}_{\text{cred}}(u)$, and **never** reads or writes any scope $scp' \neq scp$. Every Floor transition gate checks: if `sess.scopeRestriction = some s_r`, any operation targeting $scp' \neq s_r$ or invoking `BindCred`/`RevokeCred` is **unconditionally rejected**.
   - **`RecoverPrincipal(p, proof_Rp, newBind)`:**
     - Verifies `R_human(p) = some r_p ∧ F.Verify(r_p.ν, r_p.c, r_p.k, proof_Rp) = true ∧ Possesses(caller, proof_Rp)` with `newBind.ν ∈ F.Π_ver ∧ newBind.c.valid = true ∧ newBind.k = privKey(p, _)`.
     - Modifies **exclusively** $\mathcal{B}_{\text{cred}}(p)$ (never another human's credentials, never any scope's stewardship or data).
4. **Sessions ($\Sigma_{\text{sess}}$, folded from $\Lambda_{\text{auth}}$):**
   Active at clock $\tau$ iff $\tau < \mathrm{expiresAt}$ and not revoked; `ClockTick` advances $\tau \mapsto \tau + 1$ in $\Lambda_{\text{auth}}$ (injecting `0` fuel).

### M6 · Visibility, Uniform `GrantCut` Access Control, & Multi-Scope Delegation Chains
1. **Visibility Predicates & Immutable Committed-Public Revision Visibility:**
   Define computable $\mathrm{canReadVis}(\mathrm{mat}, p, vis) : \mathrm{Bool}$:
   - $\mathrm{priv}(q) \mapsto (p = q)$
   - $\mathrm{bilateral}(p_1, p_2) \mapsto (p = p_1 \lor p = p_2)$
   - $\mathrm{group}(g) \mapsto (p \in \mathrm{stewards}(\mathrm{mat}, g)) \lor (p \in \mathrm{Dom}(\mathrm{groupMembers}(\mathrm{mat}, g)))$
   - $\mathrm{pub} \mapsto \mathrm{true}$.

   Every committed revision anchor `RevAnchor := (stream : StreamId, seq : Nat, scope : ScopeId, committedPub : Bool)` records an **immutable birth bit** `committedPub : Bool`, set to `true` at append time iff `vis(mat, scope) = pub` (and preserved immutably across all future `UpdatePolicy` mutations). A content-addressed revision $r \in \mathcal{H}$ has a non-empty append-only anchor list `revAnchors(mat, r) : List RevAnchor` (its birth anchor plus any promotion re-anchors in target streams).
   **Time-Invariant Revision Visibility Lemma:** Whenever $\exists a \in \mathrm{revAnchors}(\mathrm{mat}, r),\; a.\mathrm{committedPub} = \mathrm{true}$, $\forall \mathrm{mat}' \text{ reachable from } \mathrm{mat},\; \forall p \in \mathcal{P}_{\text{hum}},\; \mathrm{canReadRevHuman}(\mathrm{mat}', p, r) = \mathrm{true}$.
2. **Unified Cut-Time Read & Write Predicates (Per-Stream `GrantCut` + `bilateral` + Revoke/Regrant):**
   Keeping `ScopeId` and `StreamId` strictly un-conflated, `MatState` maintains explicit active per-stream cut maps:
   - `readGrants : (ScopeId × HumanId) ⇀_fin (StreamId ⇀_fin Nat)` (storing per-stream cutoff `k_map(s)` — forward-only grants snapshot `|Λ_write(s)|` for every existing stream in `scp`, defaulting to `0` for streams created strictly after the grant; `RevokeAccess(scp, p)` removes key `(scp, p)`; subsequent `GrantAccess(scp, p, cutMap')` overwrites with fresh per-stream cuts).
   - `groupMembers : (ScopeId × HumanId) ⇀_fin (StreamId ⇀_fin Nat)` (storing per-stream join cuts, default `0`; removing member deletes key).

   Define `canReadFactHuman(mat, p, s, seq) : Bool` (with `scp := scopeOf(s)`): holds iff ANY of:
   - (a) `p ∈ stewards(mat, scp)`, OR
   - (b) `vis(mat, scp) = pub`, OR
   - (c) `vis(mat, scp) = priv(p)`, OR
   - (d) `vis(mat, scp) = bilateral(p1, p2) ∧ (p = p1 ∨ p = p2)`, OR
   - (e) `vis(mat, scp) = group(g) ∧ groupMembers[(g, p)] = some k_map ∧ seq ≥ k_map.getD s 0`, OR
   - (f) `readGrants[(scp, p)] = some k_map ∧ seq ≥ k_map.getD s 0`.

   Define unified `canReadFact(mat, τ, actor, s, seq) : Bool`:
   - If `actor = hum(p)`: `canReadFactHuman(mat, p, s, seq)`.
   - If `actor = agt(a, delId)`: `∃ root, effR, validChain(mat, τ, a, delId) = some (root, effR, _) ∧ ReadData ∈ effR(scopeOf(s)) ∧ canReadFactHuman(mat, root, s, seq)`.

   Define `canReadRev(mat, τ, actor, r) : Bool`: holds iff $\exists a \in \mathrm{revAnchors}(\mathrm{mat}, r)$ such that:
   - `a.committedPub = true` (always `true` for `hum(p)`; for `agt(ag, delId)` requires `∃ root, effR, validChain(mat, τ, ag, delId) = some (root, effR, _) ∧ ReadData ∈ effR(a.scope)`), OR
   - `canReadFact(mat, τ, actor, a.stream, a.seq) = true`.

   Define `canWriteStream(mat, τ, actor, s) : Bool`: for `hum(p)`, active write/steward right on `scopeOf(s)`; for `agt(a, delId)`, `validChain` returns `some (root, effR, _)` with `WriteData ∈ effR(scopeOf(s))` (note `effR` already intersects with `humanRights(mat, root, scopeOf(s))`).
3. **Accountable Multi-Scope Attenuating Delegation Chains (`validChain`):**
   ```
   structure Delegation where
     delId     : DelId
     grantor   : Actor                       -- hum(p) | agt(a_par, d_par)
     grantee   : AgentId
     parent    : Option DelId
     caps      : ScopeId ⇀_fin CapSet        -- multi-scope capability map
     life      : DelegationLife              -- bounded(n : Nat) | standing
     expiresAt : Option Tick
   ```
   where disjoint capability atoms are `Cap ::= ReadData | WriteData | EmitAsk | InvokeExternalIO | Declassify | DelegateAuthority | ManagePolicy | TriageReply | ClarifyAsk`.
   - **Creation Gate (`GrantDelegation`):**
     - If `grantor = hum(p)`: `parent = none` and $\forall (scp, R) \in \mathrm{caps},\; R \subseteq \mathrm{humanRights}(\mathrm{mat}, p, scp)$.
     - If `grantor = agt(a_par, d_par)`: `parent = some d_par`, `validChain(mat, τ, a_par, d_par) = some (root, effPar, chain)`, $\forall (scp, R) \in \mathrm{caps},\; \mathrm{DelegateAuthority} \in \mathrm{effPar}(scp) \land R \subseteq \mathrm{effPar}(scp)$, **clamped expiry** (`d_par.expiresAt = some t_p → expiresAt = some t_c ∧ t_c ≤ t_p`), AND minting increments usage on **all** links in `chain`.
   - **Complete Chain Validator (`validChain(mat, τ, callerAgent, delId)`):**
     Walks `d_m = lookup(delId) → d_{m-1} → ... → d_1` (terminating by strict creation-index descent):
     1. `callerAgent = d_m.grantee` (blocks `DelId` hijack).
     2. For each adjacent `(d_i, d_{i+1})`: `d_{i+1}.grantor = agt(d_i.grantee, d_i.delId)`, $\forall (scp, R) \in d_{i+1}.\mathrm{caps},\; \mathrm{DelegateAuthority} \in d_i.\mathrm{caps}(scp) \land R \subseteq d_i.\mathrm{caps}(scp)$, and expiry clamped `t_{i+1} ≤ t_i`.
     3. Root `d_1` has `d_1.parent = none` and `d_1.grantor = hum(p)`.
     4. Every link $d_i \in [d_1 \dots d_m]$ satisfies: $d_i.\mathrm{delId} \notin \mathrm{mat.revokedDels}$, expiry unelapsed ($\tau < t_{\text{exp}}$), and usage within lifespan (`mat.delUses(d_i.delId) < n` for `bounded(n)`).
     5. Pointwise effective rights:
        $$
        \mathrm{effR}(scp) := \mathrm{humanRights}(\mathrm{mat}, p, scp) \cap \bigcap_{i=1}^{m} d_i.\mathrm{caps}(scp).
        $$
   - **Ancestor Usage Consumption:** Every executed act authorized via chain `[d_1..d_m]` appends `RecordDelUse([d_1..d_m])` to $\Lambda_{\text{auth}}$, incrementing `delUses` on **every** link `d_1..d_m`.
   - **Authorized `RevokeDelegation(d_k)`:** Authorized **strictly** for an ancestor grantor of `d_k` (including root human $p$ or valid ancestor agent $d_j$ with $j < k$) or a current steward of any scope in $\mathrm{Dom}(d_k.\mathrm{caps})$. Every committed event records immutable `Provenance := (root : HumanId, chain : List DelId)`.

### M7 · Arbitrary $K$-Deep View Resolution, 3-State Overlay, Cycle Cutting, Inventory, & Queries
1. **View State (Prefix-Folded with `GrantCut` Filtering):**
   For view $v \in \mathcal{I}_{\text{vw}}$, stream $s_v := \mathrm{localStream}(v)$, prefix $k_{\text{opt}}$, and actor $a$, fold $s_v$ via $\mathrm{foldStreamPrefix}(\Lambda, s_v, k_{\text{eff}}, \lambda \mathrm{seq}.\; \mathrm{canReadFact}(\mathrm{mat}, \tau, a, s_v, \mathrm{seq}))$ (where $k_{\text{eff}} = k$ if `some k`, else $|\Lambda_{\text{write}}(s_v)|$). This yields actor-visible `localBind : Sym ⇀ LocalBind`, `edges : List (ViewId × EdgeBind)`, and `pubChan : ChanName ⇀ Nat` — **simultaneously enforcing `GrantCut` (`k_since`) and agent `effR` on local overlays, `edges`, and `pin(k)` traversals!**
   - `PublishChannel(v, ch, k)` enforces **Floor cursor clamping** `k ≤ |Λ_write(s_v)|` (rejecting future cursors).
   - `Unoverride(v, sym)` appends `localBind(sym) := inherit` without modifying any other key (preserving any `suppress` keys intact).
2. **Total Terminating Resolution (`resolveView`):**
   Return type: `ResolveResult ::= Found(r : RevId, diags : List ResolveDiag) | NotFound(diags) | Unauthorized`, where `ResolveDiag ::= cycleCut(fromView, toView) | unauthEdge(u)`.
   Algorithm for `resolveView(mat, τ, actor, v, sym, k_opt, visited)`:
   1. If `actor` has no active read visibility/grant (or agent lacks `ReadData`) on `localScope(v)`, return `Unauthorized`.
   2. Compute filtered prefix fold of `localStream(v)` at `k_opt` for `actor`.
   3. Inspect `localBind(sym)` (default `inherit`):
      - `override(r)` $\mapsto$ if `canReadRev(mat, τ, actor, r)` then return `Found(r, [])` else return `NotFound([])` (closing pre-grant revision pointer leaks).
      - `suppress` $\mapsto$ return `NotFound([])` (stops fall-through cleanly).
      - `inherit` $\mapsto$ iterate left-to-right over folded `edges`:
        - For `(u, bind)`:
          - If $u \in \mathrm{visited}$: append `cycleCut(v, u)` to `diags` and continue to next sibling edge (cutting the cycle without aborting non-cyclic branches!).
          - Compute upstream prefix: `pin(k) ↦ some k`; `track(ch) ↦ some (pubChan(u, ch))` (or `none` if default live head).
          - Recurse on `(u, upstreamPrefix, v :: visited)`:
            - `Found(r, ds)` $\mapsto$ return `Found(r, diags ++ ds)`.
            - `Unauthorized` $\mapsto$ append `unauthEdge(u)` to `diags` and continue to next sibling edge (zero leak, zero crash).
            - `NotFound(ds)` $\mapsto$ `diags := diags ++ ds` and continue.
   4. Return `NotFound(diags)`.
   - **Termination Bound:** Every recursive call strictly enlarges `visited ⊆ allViews(mat)` by a fresh node $u \notin \mathrm{visited}$, so recursion terminates deterministically in $\le |\mathrm{allViews}(\mathrm{mat})|$ hops on **every** graph (acyclic of arbitrary depth $K$, or arbitrarily cyclic).
3. **Self-Knowledge Export Inventory (`exportInventory`):**
   Returns all `(sym, r, sig, originView)` with `resolveView(mat, τ, actor, v, sym, none, []) = Found(r, diags)` together with `F.Π_all` and accumulated `CycleDiag` entries — automatically inheriting `GrantCut` and agent `effR` filtering.
4. **Access-Isolated Derived Queries & Indices (`evalQuery`):**
   `QueryDef := (targetStreams : List StreamId, proj : List (StreamId × FactKey × Val) → Val)`. Evaluating `evalQuery(mat, τ, actor, q)` filters every candidate fact `(s, seq, k, val)` strictly through `canReadFact(mat, τ, actor, s, seq) = true` inside the Floor before applying pure `q.proj`.

### M8 · Adversarial Capability-Scoped `Prog` Semantics, Scope Taint + `Declassify`, & External Seam
Stored executable artifacts are arbitrary finite lists of adversarial operations — **including policy, delegation, and forged-observation attacks** (zero benign-code assumption):

```
inductive Op where
  | readFact     (s : StreamId) (k : FactKey) (dst : Reg)
  | computePure  (f : PureFnId) (srcs : List Reg) (dst : Reg)
  | writeFact    (s : StreamId) (k : FactKey) (src : Reg)
  | submitAsk    (c : ChanId) (req : TaskReq) (vis : Visibility) (payloadReg : Reg)
  | callExternal (π : ExtPrimId) (argReg : Reg) (obsStream : StreamId) (dst : Reg)
  | mintDelegate (grantee : AgentId) (caps : ScopeId ⇀ CapSet) (life : DelegationLife) (tExp : Option Tick)
  | updatePolicy (scp : ScopeId) (upd : PolicyUpdate)
  | grantAccess  (scp : ScopeId) (p : HumanId) (cutMode : GrantCutMode)
  | forgeExtObs  (s : StreamId) (π : ExtPrimId) (arg : Val) (fakeVal : Val)

abbrev Prog := List Op
```

An explicit caller-supplied **Invocation Capability Handle** separates all seven capability dimensions:

```
inductive DestTarget where
  | toStream (s : StreamId) | toChan (c : ChanId) | toExtIO (π : ExtPrimId)

structure CapHandle where
  readSlices   : List (StreamId × FactKey)
  writeTargets : List (StreamId × FactKey)
  askChans     : List (ChanId × Visibility)         -- paired with maxVis ceiling (default: bilateral)
  extIO        : List (ExtPrimId × StreamId)        -- explicit authorized destination stream for AttestedExtObs
  declassify   : List (ScopeId × DestTarget)        -- explicit owner-authorized taint release (default: [])
  delegateCaps : Option (ScopeId ⇀ CapSet)          -- explicit sub-delegation ceiling (default: none)
  managePolicy : List ScopeId                       -- strictly disjoint from writeTargets (default: [])
```

*(Day-1 default handle: `askChans = []`, `extIO = []`, `declassify = []`, `delegateCaps = none`, `managePolicy = []`.)*

1. **Pre-Invocation Attenuation Gate:** Invoking revision `r` (`code(prog)`) with handle `h` requires caller `(actor, prov)` to hold active live rights in `mat` (including `A_adm(scp)` satisfaction for every scope where steward/admin/`ManagePolicy` rights are exercised or delegated!) for every slice in `h.readSlices`, every target in `h.writeTargets`, every `(c, _)` in `h.askChans`, every `(π, obsS)` in `h.extIO` (`π ∈ F.Π_io ∩ extGrantPolicy(scopeOf(obsS))` AND `canWriteStream(obsS)`), explicit `Declassify` right on every `scp` in `h.declassify`, `DelegateAuthority` + subset check for `h.delegateCaps`, and `ManagePolicy` for every `scp ∈ h.managePolicy`.
2. **Non-Ambient Execution With Per-Register Scope Taint & Distinct Fresh IDs (`execProg`):**
   Registers hold tainted values `TVal := (val : Val, taint : FinSet ScopeId)`, initialized to empty $\rho_0 := \emptyset$ (zero ambient caller or author rights). Applying staged effects from `execProg` requires strictly distinct fresh IDs (`freshIds.Nodup`) and threads updated live `MatState` sequentially across staged effects so intra-step duplicate IDs can never collide or overwrite. Define exact principal-preserving visibility ordering:
   $$
   \mathrm{visLeq}(v_1, v_2) :\iff (v_1 = v_2) \lor (v_2 = \mathrm{pub}) \lor \bigl(\exists p, q,\; v_1 = \mathrm{priv}(p) \land (v_2 = \mathrm{bilateral}(p, q) \lor v_2 = \mathrm{bilateral}(q, p))\bigr)
   $$
   (so hostile `Prog` cannot pass `bilateral(u_i, attacker_j)` or `pub` when `maxVis = bilateral(u_i, target)`!).
   - `readFact s k dst`: requires `(s, k) ∈ h.readSlices` AND latest write `(seq, v)` of `(s, k)` satisfies `canReadFact(mat, τ, actor, s, seq)`. Stores `(v, if vis(scopeOf(s)) == pub then ∅ else {scopeOf(s)})` in `ρ[dst]`; else `Denied`.
   - `computePure f srcs dst`: stores `(⟦f⟧(vals), ⋃_{r ∈ srcs} taint(ρ[r]))` in `ρ[dst]`.
   - `writeFact s k src`: requires `(s, k) ∈ h.writeTargets` AND **taint check** `∀ scp ∈ taint(ρ[src]), scp = scopeOf(s) ∨ (scp, toStream(s)) ∈ h.declassify`. Stages `WriteFactEvent(s, k, ρ[src].val)`; else `Denied`.
   - `submitAsk c req vis payloadReg`: requires `∃ maxVis, (c, maxVis) ∈ h.askChans ∧ visLeq(vis, maxVis)`, **taint check** `∀ scp ∈ taint(ρ[payloadReg]), (scp, toChan(c)) ∈ h.declassify`, Floor-measured `payloadBytes(ρ[payloadReg].val) ≤ F.M_pay`, and per-sender quota (`M9`); else `Denied`.
   - `callExternal π argReg obsStream dst`: requires `(π, obsStream) ∈ h.extIO ∧ π ∈ F.Π_io`, **taint check** `∀ scp ∈ taint(ρ[argReg]), (scp, toExtIO(π)) ∈ h.declassify ∧ (scp = scopeOf(obsStream) ∨ (scp, toStream(obsStream)) ∈ h.declassify)`. Evaluates physical oracle $E(\pi, \rho[\mathrm{argReg}].\mathrm{val}) = v_{\text{obs}}$, stages Floor-attested `AttestedExtObs(π, arg, v_obs)` strictly into `obsStream`, and stores `(v_obs, if vis(scopeOf(obsStream)) == pub then ∅ else {scopeOf(obsStream)})` into `ρ[dst]`; else `Denied`.
   - `mintDelegate g caps life tExp`: requires `h.delegateCaps = some C` and pointwise `caps ⊆ C` + delegation creation rules (`M6.3`); else `Denied`.
   - `updatePolicy scp upd` / `grantAccess scp p kSince`: requires `scp ∈ h.managePolicy` (disjoint from `writeTargets`!); else `Denied`.
   - `forgeExtObs ...`: **unconditionally `Denied`** (only Floor's `callExternal` seam can emit `AttestedExtObs`).

---

## 3. Cross-Scope Protocol, Safe Promotion, Async Queues, Fuel, & Transition System (`M9–M13`)

### M9 · Separated Inbound Request Channel, 3-Boundary Witnessed Triage, & Escalation Gate
1. **Typed Request & Actual Payload:**
   `TaskReq := (tag : TaskTag, reqPrims : List PrimId, reqExtPrims : List ExtPrimId)`.
   `AskRecord := (askId, c, requester : HumanId, prov : Provenance, vis : Visibility, req : TaskReq, payload : Val, parentRef : Option (ChanId × AskId), status : Open | Triaged)`.
2. **Floor Submission, Forwarding, Clarification, & Isolation Gates:**
   - **Separated Append-Only Channel:** `SubmitAsk`, `ForwardAsk`, and `ClarifyAsk` append **only** to $\Lambda_{\text{in}}(c)$, never to any $\Lambda_{\text{write}}(s)$; no overwrite or delete transition exists.
   - **Floor-Stamped Attribution & Payload Sizing:** `SubmitAsk` stamps `requester := prov.root` (`HumanId`) from Floor authentication and computes size directly via `payloadBytes(payload) ≤ F.M_pay` (never trusting self-declared metadata).
   - **Strictly Per-Sender Anti-Flood Cap:** Admission requires:
     $$
     \mathrm{openCount}(\mathrm{mat}, c, \mathrm{requester}) < \min\bigl(\mathrm{quotaPolicy}(\mathrm{mat}, \mathrm{targetScope}(c), \mathrm{requester}),\; \mathcal{F}.Q_{\text{cap}}\bigr).
     $$
     Because the quota is strictly **per-sender per-channel**, hostile sender $j$'s flood saturates only $j$'s slots and never reduces honest sender $i$'s or $k$'s available slots.
   - **Confidentiality:** Reading `AskRecord` $a$ on $c$ requires `canReadAsk(mat, τ, actor, c, a)` — for `hum(p)`, satisfied iff `p = a.requester`, OR `p ∈ stewards(targetScope(c))`, OR (`a.vis = group/pub` and `canReadVis(mat, p, a.vis)`); for `agt(ag, delId)`, requires `validChain(mat, τ, ag, delId) = some (root, effR, _) ∧ ReadData ∈ effR(targetScope(c))` AND (`canReadAsk(hum(root))` or `TriageReply ∈ effR(targetScope(c))`) (non-ambient agent read even on `pub` asks!).
   - **Authorized, Status-Gated, Non-Widening, Immutable `ForwardAsk(c_src, srcAskId, c_dst, vis)`:** Forwarding `srcAskId` from `c_src` to `c_dst` enforces: (i) `orig.status = Open`, (ii) `c_dst ≠ c_src`, (iii) **authorized forwarder** (steward/authorized delegated agent of `targetScope(c_src)`, or `orig.requester`), (iv) **non-widening visibility** `visLeq(vis, orig.vis) = true` (blocking confidential-to-public broadcast), (v) **forwarder quota charging** `openCount(mat, c_dst, forwarder.root) < effectiveQuota(c_dst, forwarder.root)` (never charging or starving `orig.requester`), (vi) immutable `req_fwd = orig.req` verbatim, preserving `requester := orig.requester`, and chaining `parentRef := some (c_src, srcAskId)`.
   - **Requester-Only Cumulative-Bounded `ClarifyAsk(c, askId, newReq, extraPayload)`:** Authorized **strictly** when `ask.status = Open` AND `actor.root = ask.requester` (plus `ClarifyAsk ∈ effR` if agent) and **cumulative** `payloadBytes(combine(ask.payload, extraPayload)) ≤ F.M_pay` (preventing unbounded payload growth on a single open ask), keeping every amendment of `req` requester-countersigned.
3. **Dual-Output Witnessed 3-Boundary Triage (`ReplyAndTriage`):**
   Requires `ask.status = Open` AND `TriageReply` authority on `targetScope(c)`. Atomically transitions `ask.status := Triaged`, appends an upward `ReplyEvent` to $\Lambda_{\text{in}}(c)$ (visible to requester & target stewards), and appends an internal `TriageEvent` to target scope's stream across **exactly three irreducible Floor-verified boundaries**:
   ```
   inductive FloorGapWitness where
     | missingPrimitive (π : PrimId)
     | boundObstruction (obsId : ObstructionId)

   inductive TriageBoundary where
     | answerableNow    (ptr : ExportPtr)
     | internalWorkflow (subTag : WorkflowSubTag) (foundation : List ExportPtr) (watchPtr : Option WatchRef)
     | floorEscalation  (w : FloorGapWitness)
   ```
   *(with day-1 mutable `WorkflowSubTag` values: `requesterBuildable | providerBuildInternal | policyBlocked | discussion`.)*
4. **Decidable Floor Validation Gates Across All Three Boundaries:**
   - **`answerableNow(ptr)`:** Floor verifies `ptr` exists in target (or visible upstream foundation) AND is readable at commit time by **both** the requester and the triaging actor; specifically, for any view/symbol pointer `.viewSymPtr(v, sym)`, resolution traverses a **single jointly-readable path** where every traversed view/scope $u$ satisfies BOTH `canReadScope(mat, τ, triager, u)` AND `canReadScope(mat, τ, hum(ask.requester), u)` (and `canReadRev` for both on the resolved revision) — closing both direct and dual-walk private-view existence-probing side channels against `ask.requester`'s private scopes!
   - **`internalWorkflow(subTag, foundation, watchPtr)`:** Floor verifies `ask.req.reqPrims ⊆ F.Π_all ∧ ask.req.reqExtPrims ⊆ F.Π_io` AND every `p ∈ foundation` and `watchPtr` (if `some`) exists and passes the same **jointly-readable** check for both `hum(ask.requester)` and the triaging actor (`canReadPtrJoint` / `canReadWatchRefJoint`).
   - **`floorEscalation(w)`:** Admitted (and appended to $\Lambda_{\text{esc}}$) **if and only if** `validEscalation(F, Λ, c, askId, ask.req, w) = true`:
     - `missingPrimitive(π)`: `(π ∈ ask.req.reqPrims ∧ π ∉ F.Π_all) ∨ (π ∈ ask.req.reqExtPrims ∧ π ∉ F.Π_io)` (checked against immutable `F.Π_all` and original/requester-clarified `ask.req`);
     - `boundObstruction(obsId)`: `obsId` resolves to an authentic Floor-emitted `FloorObstructionEvent(obsId, boundChan, boundAskId, boundReq, reason)` in $\Lambda_{\text{auth}}$ with **`boundChan = c ∧ boundAskId = askId ∧ boundReq = ask.req ∧ F.floorObstructed(ask.req) = true`** (guarded by immutable $\mathcal{F}.\mathrm{floorObstructed}$ and preventing cross-channel or cross-ask replay of past obstructions).

### M10 · Content-Addressed, Read-Checked, `UpdatePolicy`-Safe Promotion Algebra
1. **Immutable Revision Record:**
   $$
   \mathrm{RevRecord} := \bigl(r \in \mathcal{H},\; \mathrm{originStream} \in \mathcal{I}_{\text{str}},\; \mathrm{originSeq} \in \mathbb{N},\; \mathrm{originScope} \in \mathcal{I}_{\text{scp}},\; \mathrm{committedPub} : \mathrm{Bool},\; \mathrm{payload} : \mathrm{ArtifactPayload},\; \mathrm{directDeps} : \mathrm{List}\;\mathcal{H},\; \mathrm{prov} : \mathrm{Provenance}\bigr)
   $$
   where `ArtifactPayload ::= code(Prog) | query(QueryDef) | authDesc(AuthDesc) | doc(Val)`.
2. **Terminating Transitive Dependency Closure (`transDeps`):**
   Visited-guarded DFS over `directDeps` returning all direct and transitive revision IDs referenced by $r$.
3. **Read-Check & `UpdatePolicy`-Safe Closure Gates:**
   For proposed bundle $B : \mathrm{List}\;(\mathrm{Sym} \times \mathcal{H})$ (with revision projection $B_{\text{revs}} := \mathrm{map}\;\mathrm{snd}\;B$) targeting scope $scp_t$:
   - **Anti-Theft Read Gate (`canReadBundle`):** Actor $a$ satisfies `canReadBundle(mat, τ, a, scp_t, B_revs)` iff $\forall r \in B_{\text{revs}},\; \mathrm{canReadRev}(\mathrm{mat}, \tau, a, r) \land \forall d \in \mathrm{transDeps}(\mathrm{mat}, r),\; d \in B_{\text{revs}} \lor (\exists \alpha \in \mathrm{revAnchors}(\mathrm{mat}, d),\; \alpha.\mathrm{scope} = scp_t) \lor \mathrm{canReadRev}(\mathrm{mat}, \tau, a, d)$.
   - **`UpdatePolicy`-Safe Transitive Closure (`depsClosedForTarget`):**
     $$
     \mathrm{depsClosedForTarget}(\mathrm{mat}, scp_t, B_{\text{revs}}) :\iff \forall r \in B_{\text{revs}},\; \mathrm{exists}(\mathrm{mat}, r) \land \forall d \in \mathrm{transDeps}(\mathrm{mat}, r),\; d \in B_{\text{revs}} \lor \exists \alpha \in \mathrm{revAnchors}(\mathrm{mat}, d),\; (\alpha.\mathrm{scope} = scp_t \lor \alpha.\mathrm{committedPub} = \mathrm{true}).
     $$
     Because `α.committedPub = true` is immutable on the append-only anchor record (and `d ∈ B_revs` gains a new native anchor in `scp_t`), subsequent `UpdatePolicy` visibility narrowings on any other scope can **never** dangle promoted dependencies!
4. **Exact-Symbol, One-Shot Promotion Governance & Non-Bypassable Direct Publish/Bind:**
   - `ProposePromotion(c, B)` requires `canReadBundle(proposer, scp_t, B_revs)` and binds strictly to the exact `(Sym × RevId)` list $B$.
   - `ApprovePromotion(scp_t, propId, B)` requires steward authority + `canReadBundle(approver, scp_t, B_revs)` and binds strictly to exact `prop.bundle = B`.
   - `CommitPromotion(s_t, propId, B)` requires: (i) **`propId ∉ mat.committedProps`** (one-shot commit — blocks replay downgrades!), (ii) `canReadBundle(committer, scp_t, B_revs)`, (iii) `govSatisfied(mat, scp_t, propId, B)` matching `PromoGov = (minApprovals, requiredChecks)` for **exact `prop.bundle = B`** (blocking both content swaps and symbol-swap TOCTOU hijacks!), AND (iv) `depsClosedForTarget(mat, scp_t, B_revs)`.
   - On success, marks `propId` committed in `MatState`, appends re-anchored immutable records for $B_{\text{revs}}$ into `s_t` (adding anchor `(s_t, seq_t, scp_t, vis(scp_t) == pub)` to `revAnchors(mat, r)` for each $r \in B_{\text{revs}}$, preserving original anchors append-only), and binds every `(sym, r) ∈ B`.
   - **Non-Bypassable Direct `PublishRev` / `SetOverride` Gate:** Direct `PublishRev` and `SetOverride` enforce (a) `canReadRev` on every `directDep`, (b) `depsClosedForTarget` whenever target scope `scp_t` is non-private (`vis(scp_t) ≠ priv _`), AND (c) refuse direct bypass whenever `scp_t`'s `PromoGov` requires approvals or checks (`minApprovals > 0 ∨ requiredChecks ≠ ∅`), while remaining permitted on `directCommit` `(0, ∅)` scopes.

### M11 · Asynchronous Watch Queues, Watch-Agent Ownership, & Non-Ambient Cut-Time Delivery
Independent streams commit lock-free (`C3`) and propagate observations asynchronously through two explicit queues:

1. **Watch Subscriptions (`WatchSub`) & Registration Ownership Gate:** `(wid, subscriber : Actor, targetStream : StreamId, mode : WatchMode)`. `RegisterWatch(targetStream, mode)` requires caller to hold active read authority on `targetStream` AND, whenever `mode = autoReact(ag, delId)`, requires caller to hold authority over `(ag, delId)` (caller is `delId`'s root human or ancestor grantor, or `ag` acting under `delId` itself) — preventing cross-principal hijacking and bounded-use draining of another principal's agent!
2. **Passive Notification Queue (`Q_notify : List NotifyEnv`):**
   `NotifyEnv := (wid, subscriber : HumanId, targetStream, eventSeq : Nat)` enqueued when a write appends at `eventSeq` to `targetStream` for a `notifyOnChange` subscriber.
   - **`DeliverWatchNotify(idx)`:** Pops any chosen index $idx < |Q_{\text{notify}}|$ (arbitrary async reordering). Re-evaluates `canReadFactHuman(fold(F, Λ), subscriber, targetStream, eventSeq)` (including active grant & per-stream `GrantCut`) at the **authoritative current cut**. If `true`, appends to `ObsBuf(subscriber)`; else drops silently with zero observation and zero write.
3. **Active Reactive Queue (`Q_react : List ReactEnv`):**
   `ReactEnv := (wid, agentId : AgentId, agentDelId : DelId, targetStream, eventSeq : Nat, fuel : Nat)`.
   - **`ExecReactAgent(idx, agentAct, fuelShares)`:** Pops any chosen index $idx < |Q_{\text{react}}|$. Re-evaluates **all three** authoritative cut-time checks:
     1. `validChain(fold(F, Λ), τ, agentId, agentDelId) = some (root, effR, chain)`,
     2. **`ReadData ∈ effR(scopeOf(targetStream))`** (non-ambient agent scope read right!), AND
     3. `canReadFactHuman(fold(F, Λ), root, targetStream, eventSeq)` (active grant & per-stream `GrantCut`!).
     If ANY fails, `ExecReactAgent` is disabled and `DropStaleReact(idx)` drops the envelope cleanly with zero write and zero observation.

### M12 · Unified Conserved Linear Reaction Fuel, Per-Scope Budget, & Well-Founded Potential ($\Phi, \Psi$)
Define computable potentials over any world $W$:

$$
\Phi(W) := \sum_{e \in W.Q_{\text{react}}} e.\mathrm{fuel} \in \mathbb{N}, \qquad \Psi(W) := \bigl(\Phi(W),\; |W.Q_{\text{notify}}|\bigr) \in \mathbb{N} \times \mathbb{N}
$$

ordered by lexicographic $<_{\mathrm{lex}}$ on $\mathbb{N} \times \mathbb{N}$ (well-founded directly in Lean 4 core via `Prod.lex_wf Nat.lt_wfRel.wf Nat.lt_wfRel.wf`).

**Floor Fuel Conservation & Per-Scope Budget Laws:**
1. **Positivity & Per-Scope Ceiling Invariant:** Every reactive envelope $e \in Q_{\text{react}}$ targeting stream $s_e$ (in scope $scp_e := \mathrm{scopeOf}(s_e)$) MUST satisfy at enqueue time (on BOTH `ExtAct` AND `AutoStep`):
   $$
   1 \le e.\mathrm{fuel} \le \min\bigl(\mathrm{fuelBudget}(scp_e),\; \mathcal{F}.B_{\text{max}}\bigr).
   $$
   Consequently, whenever $\mathrm{fuelBudget}(scp_e) = 0$, **zero** reactive envelopes can be spawned for watches on $scp_e$ by either `ExtAct` or `AutoStep`; and in a multi-target `InvokeTool`, each target watch is bounded strictly by its *own* target scope's `fuelBudget` (never a maximum across unrelated targets).
2. **Human / Unsolicited-Trigger-Only Injection:** Only an authenticated **human** `ExtAct` (with `scopeRestriction = none`) or an unsolicited external physical trigger may inject fresh reactive fuel into `Q_react`, subject to $\sum_{i=1}^{m} f_i \le \min(B_{\text{trigger}}, \mathcal{F}.B_{\text{max}})$ alongside the per-target-scope ceiling above for every spawned $e_i$. A multi-write `InvokeTool` batch shares this single trigger budget.
3. **Zero Fuel on `ClockTick`, `MutateExtWorld`, & `AutoStep`-Triggered `ExtObs`:**
   - `ClockTick` and `MutateExtWorld` inject **`0`** fuel.
   - Any `AttestedExtObs` emitted during (or in reply to) an `AutoStep` injects **`0` fresh fuel**.
4. **Strict Linear Descent on Every `AutoStep`:** Every `AutoStep` pops $e \in Q_{\text{react}}$ ($e.\mathrm{fuel} = f \ge 1$) and may enqueue downstream reactive envelopes $e'_1, \dots, e'_m$ across the **entire** step (including any multi-write tool invocation or `callExternal` observation) **only if** every $e'_j$ obeys the per-target-scope ceiling (`M12.1`) AND:
   $$
   \bigl(\forall j,\; e'_j.\mathrm{fuel} \ge 1\bigr) \;\land\; \sum_{j=1}^{m} e'_j.\mathrm{fuel} \le f - 1.
   $$
   Hence on **every** `AutoStep` $W \to W'$, $\Phi(W') \le \Phi(W) - 1 < \Phi(W)$ (and $\Psi(W') <_{\mathrm{lex}} \Psi(W)$ regardless of passive `Q_notify` enqueues).
5. **Read-Only Passive Delivery:** Every `DeliverNotify` pops 1 item from `Q_notify`, leaving $\Phi$ unchanged and strictly decreasing $|Q_{\text{notify}}|$ by $1$, hence $\Psi(W') <_{\mathrm{lex}} \Psi(W)$.

### M13 · World Configuration & Partitioned Computable Transition System (`execStep` / `step`)
A **world configuration** is:

$$
W := \bigl(\mathcal{F},\; \Lambda,\; \tau : \mathrm{Tick},\; Q_{\text{notify}},\; Q_{\text{react}},\; \mathrm{ObsBuf},\; E\bigr)
$$

where $\mathrm{ObsBuf} : \mathcal{P}_{\text{hum}} \rightharpoonup_{\text{fin}} \mathrm{List}\;\mathrm{Observation}$ records every fact, query result, resolved symbol, ask, reply, or delivered watch event exposed to each human principal, and $E : \mathcal{F}.\Pi_{\text{io}} \times \mathrm{Val} \to \mathrm{Val}$ models the mutable physical external environment.

**Genesis World $W_0(\mathcal{F}, E_0)$:** Initializes $\Lambda$ with genesis root bundle $\ell_0$, stewards $S_0$, credentials $C_0$, recovery anchors $R_0^{\text{scp}}, R_0^{\text{hum}}$, $\tau = 0$, empty queues $Q_{\text{notify}} = Q_{\text{react}} = []$, $\mathrm{ObsBuf} = \emptyset$, and $E = E_0$.

**Exact Executable-Relational Alignment:** Define a single computable partial function `execStep : World → Act → Option World`, and define:

$$
\mathrm{step}(W, a, W') :\iff \mathrm{execStep}(W, a) = \mathrm{some}\;W', \qquad \mathrm{Reachable}(W_0, W) :\iff W_0 \xrightarrow{\mathrm{step}^*} W.
$$

Actions `Act` partition into three disjoint classes (zero post-genesis ambient oracle; zero fuel-injecting agent `ExtAct`):

1. **`ExtAct` (`ExtStep` — Authenticated Human Sessions, Scoped Recovery, Unsolicited External Triggers, & Clock):**
   - *Auth, Recovery, & Clock:* `EnrollPrincipal` (subject to `EnrollPolicy`), `VouchPrincipal` (admitted/steward-only), `Login`, `BindCred`, `RevokeCred`, `RecoverScope` (scope-restricted), `RotateScopeRecovery`, `RecoverPrincipal` (self-only), `ClockTick` (`0` fuel).
   - *Lock-Free Single-Stream / Scope Commits (`C3`, human session):* `CreateBundle` (fresh unused IDs), `AppendFact`, `PublishRev` (non-bypassable `PromoGov` + `canReadRev`/`depsClosed`), `PublishChannel` (clamped `k ≤ |stream|`), `SetOverride` (non-bypassable `PromoGov` + closure), `SetSuppress`, `Unoverride`, `AddDepEdge` (local commit, no global cycle lock), `RemoveDepEdge`, `UpdatePolicy` (all 11 spectrums in `M4`), `GrantAccess` (per-stream `GrantCut`), `RevokeAccess`, `GrantDelegation` (multi-scope + `A_adm`), `RevokeDelegation` (authorized), `RegisterWatch` (read auth + agent ownership).
   - *Cross-Scope Protocol & Promotion:* `SubmitAsk`, `ForwardAsk` (`Open`, `c_dst ≠ c_src`, authorized forwarder, `visLeq`, forwarder quota, immutable `req`), `ClarifyAsk` (requester-only, `Open`, cumulative `≤ M_pay`), `ReplyAndTriage` (3 boundaries, `Open`, jointly-readable `.viewSymPtr`), `ProposePromotion`, `ApprovePromotion`, `CommitPromotion` (exact `prop.bundle = B`, one-shot `propId`).
   - *Reads, Queries, Confined Tools, & External Seam:* `ReadFact`, `ResolveSymbol`, `RunQuery`, `InspectInventory`, `InvokeTool(revId, capHandle)` (runs `execProg` with `A_adm`, `freshIds.Nodup`, live state threading, & per-target `FuelBudget`), `UnsolicitedExtTrigger` (physical external observation not triggered by an `AutoStep`), `ForgeExtObs` (**unconditionally refused**, `none`), `MutateExtWorld(E')` (changes `E` only, `0` fuel), `RecordFloorObstruction(c, askId, req, reason)` (strictly guarded by `ask exists on c ∧ ask.req = req ∧ F.floorObstructed(req) = true`; zero post-genesis oracle).
2. **`AutoAct` (`AutoStep` — Fuel-Consuming Automated Agent Reactions):**
   - `ExecReactAgent(idx, agentAct, fuelShares)`: pops `Q_react[idx]` ($f \ge 1$), enforces `validChain` + `ReadData ∈ effR` + cut-time `canReadFactHuman` + Floor gates for `agentAct` (including multi-scope writes, asks, replies, or confined `InvokeTool`) + ancestor usage increment + strict linear fuel conservation $\sum \text{fuelShares} \le f - 1$ (`0` fresh fuel even if `agentAct` runs `callExternal`).
   - `DropStaleReact(idx)`: pops `Q_react[idx]` when cut-time checks fail (`0` writes, `0` observations, strictly decreases $\Phi$).
3. **`DeliverAct` (`DeliverNotify` — Read-Only Async Watch Delivery):**
   - `DeliverWatchNotify(idx)`: pops `Q_notify[idx]`, enforces cut-time `canReadFactHuman`, appends to `ObsBuf` iff authorized, else drops silently (`0` writes, `0` new envelopes).

---

## 4. Paired Theorem Obligations (`M14`) & Minimal-Floor Necessity Obligations (`M15`)

### M14 · Paired Safety (`Safe_*`) & Non-Vacuity Reachability (`Reach_*`) Theorem Suite
Every safety theorem below MUST be machine-proved in pure Lean 4 (`0 sorry`, `0 custom axiom`) for **arbitrary $N$ principals, arbitrary $K$-deep dependency graphs, arbitrary delegation depth $D$, and unbounded log length**, AND paired with its mandatory non-vacuity witness theorem on the **exact same `step`**.

| ID | Safety Obligation (`Safe_*`) | Paired Reachability / Non-Vacuity Obligation (`Reach_*`) | Proof Strategy |
|---|---|---|---|
| **O1** | **`Safe_LogMonotonicity_UnforgeableObs_And_ReplayDeterminism`**: (a) $\forall W, a, W',\; \mathrm{step}(W, a, W') \implies W.\Lambda \sqsubseteq W'.\Lambda$; (b) `ForgeExtObs` and `Op.forgeExtObs` are unconditionally refused; (c) $\mathrm{fold}(\mathcal{F}, W.\Lambda)$ is invariant under `MutateExtWorld(E_1 → E_2)` and reproduces identical state on cold replay from genesis. | **`Reach_ExternalIngest_SpoofReject_And_ColdReplay`**: Finite trace from $W_0$ where `pure-only` tool fails external I/O, `ForgeExtObs` is rejected, authorized tool invokes $\pi \in \mathcal{F}.\Pi_{\text{io}}$ observing $b_1$ into explicit target stream `s_u`, survives `MutateExtWorld(b_1 → b_2)`, and cold replay reproduces exact $b_1$. | Case split on `execStep`; syntactic independence of `fold` from `E`; explicit `#eval`-checked trace. |
| **O2** | **`Safe_PostGenesisBootstrapAuthority`**: With fixed $\mathcal{F}$ (zero redeploy) and zero ambient oracle, for every reachable $W$ and every principal $p \notin \mathrm{stewards}(\ell_0^{\text{scp}})$, all root-mutating acts (`AppendFact`, `PublishRev`, `SetOverride`/`SetSuppress`/`Unoverride`, `PublishChannel`, `AddDepEdge`, `CommitPromotion`) on $\ell_0^{\text{str}}$ are refused, and every committed root mutation appears in $\Lambda_{\text{write}}(\ell_0^{\text{str}})$ with accountable `Provenance`. | **`Reach_PostGenesisBootstrap`**: With fixed $\mathcal{F}$, finite post-genesis trace performing all 5 acts: (1) add steward $M_2$ to $\mathrm{stewards}(\ell_0^{\text{scp}})$, (2) publish new auth descriptor + peer binds immutable snapshot & logs in via attested external verification, (3) publish indexed `QueryDef` & evaluate it, (4) update mutable per-sender quota within $\mathcal{F}.Q_{\text{cap}}$, (5) publish shared tool discovered via `exportInventory` and executed confined to peer's scope. | Inductive invariant on `canWriteStream`; constructive multi-step trace from $W_0$. |
| **O3** | **`Safe_ScopedRecoveryImmutability_And_AntiHijack`**: For every reachable $W$: (a) `R_scope(ℓ_0^scp)` remains non-empty and unalterable by mutable stream writes; (b) `RecoverScope(scp, ...)` NEVER issues a human session for any existing `HumanId`, NEVER touches any $\mathcal{B}_{\text{cred}}(u)$, and NEVER accesses any scope $scp' \neq scp$ (enforcing `scopeRestriction = some scp`); (c) `RecoverPrincipal(p, ...)` modifies ONLY $\mathcal{B}_{\text{cred}}(p)$; (d) configured `A_adm(scp)` governs **all** normal admin/steward/`ManagePolicy` acts on `scp` including `InvokeTool` and `GrantDelegation`. | **`Reach_UniversalNonLockout`** ($\forall W, scp,\; \mathrm{Reachable}(W_0, W) \land \mathrm{ValidPossessedAnchor}(W, scp) \implies \exists W',\; W \to^* W' \land \mathrm{ValidStewardLogin}(scp, W')$, with $\ell_0^{\text{scp}}$ as unconditional corollary) **AND `Reach_LockoutThenRecover_And_AntiHijackCheck`** (concrete trace: corrupt $\mathcal{A}_{\text{cat}}/\mathcal{A}_{\text{adm}}$, empty stewards, expire sessions $\to$ normal root login, `InvokeTool`, and `GrantDelegation` admin bypasses all fail $\to$ rogue `R_root` attempt targeting existing $u_1$ fails $\to$ valid `RecoverScope` restores root stewardship while $u_1$'s pinned login & `RecoverPrincipal(u_1)` remain intact). | Constructive $\le 3$-step recovery witness picking fresh `p_fresh = 1 + max Dom(B_cred)`; concrete lockout + anti-hijack trace. |
| **O4** | **`Safe_AntiImpersonation_And_PrivateNonInterference`**: For arbitrary $N$ principals, any hostile root steward $M$ (making arbitrary mutations to $\ell_0^{\text{str}}$, $\mathcal{A}_{\text{cat}}$, tools, queries, delegations, and triage replies), and any principal $i$ not granting $M$ access to private scope $scp_i$: (a) $M$ never obtains a session for $i$, mutates $\mathcal{B}_{\text{cred}}(i)$, or emits an event with `provenance.root = i`; (b) **Non-Interference (Zero Vacuous Exclusions):** across any two reachable worlds $W_1 \approx_{scp_i} W_2$ differing arbitrarily on facts/revisions in $scp_i$, `ObsBuf(M)`, `ObsBuf(j)` ($\forall j \neq i$), `evalQuery(M, q)`, `resolveView(M, ...)`, `exportInventory(M, ...)`, and `ReplyAndTriage` accept/reject outcomes for $M$ — **explicitly including `.viewSymPtr` on asks submitted by `i` itself** via jointly-readable traversal — are identical. | **`Reach_StewardAndPrivateUserCoexistence`**: Finite trace where steward $M$ actively mutates $\mathcal{A}_{\text{cat}}$ (tampering with named descriptor `d_v1 -> d_v2`), publishes queries/tools, and attempts impersonation and dual-walk `.viewSymPtr` triage probing (all denied), while User $i$ continues authenticating via pinned snapshot `d_v1` and reading/writing $scp_i$ cleanly. | Bisimulation $W_1 \approx_{scp_i} W_2$ preserved by `step` + Floor `B_cred(i)` snapshot isolation + jointly-readable `.viewSymPtr` triage gate + `Possesses` unforgeability. |
| **O5** | **`Safe_CodeAsData_Confinement_Taint_And_NonInterference`**: For **every** arbitrary adversarial `prog : Prog` (including `updatePolicy`, `grantAccess`, `mintDelegate`, `submitAsk`, `callExternal`, `forgeExtObs`) executed under handle `h`: (a) **Disjoint Confinement:** writes $\subseteq h.\mathrm{writeTargets}$, asks $\subseteq h.\mathrm{askChans}$ with `vis ≤ maxVis`, external calls $\subseteq h.\mathrm{extIO} \cap \mathcal{F}.\Pi_{\text{io}}$, delegations $\subseteq h.\mathrm{delegateCaps}$, policy edits $\subseteq h.\mathrm{managePolicy}$ (disjoint from `writeTargets`!), zero `forgeExtObs`, intra-step fresh IDs `Nodup` without overwrite; (b) **Taint / `Declassify`:** no value derived from non-public $scp$ leaves $scp$ (to another stream, ask channel, or external I/O) absent explicit `(scp, dst) ∈ h.declassify`; (c) **Non-Interference:** execution is invariant under arbitrary modifications to all facts $\notin h.\mathrm{readSlices}$. | **`Reach_UntrustedTool_DeniedAttacks_And_ExplicitDeclassify`**: Finite traces invoking (a) hostile `T_trojan` attempting all 5 attacks (out-of-slice read, cross-scope write, `pub` & untrusted `bilateral` ask leak, external I/O leak, `updatePolicy`/`grantAccess`/`mintDelegate` via `WriteData`) — all denied while permitted confined output succeeds; (b) intentional cross-scope publication succeeding when owner explicitly grants `Declassify`. | Structural induction on `prog : List Op` tracking register taint invariant + `CapHandle` guards; concrete traces. |
| **O6** | **`Safe_InboundChannelIsolation_Admission_And_PerSenderQuota`**: For arbitrary $N$ principals and target `(v, scp, c)` (across human, agent, and `InvokeTool` ask paths): (a) `SubmitAsk`/`ForwardAsk`/`ClarifyAsk` never modify any $\Lambda_{\text{write}}(s)$; (b) no peer $j \neq i$ reads, overwrites, clarifies, or deletes $i$'s bilateral request, and `ForwardAsk` enforces `visLeq(vis, orig.vis)` (no confidential-to-public broadcast); (c) Floor-stamped `requester = prov.root` and `TriageReply` prevent sender/reply spoofing; (d) Floor-measured `payloadBytes ≤ F.M_pay` (including **cumulative** `ClarifyAsk` payloads), per-sender `openCount(c, j) ≤ min(quota(j), F.Q_cap)` with `ForwardAsk` charging the **forwarder** (zero cross-sender starvation!), and `VouchPrincipal`/`EnrollPolicy` blocking unvouched Sybil vouch chains and ignoring vouches under `stewardApproved`. | **`Reach_DualAsk_Clarify_And_TriageUnderFlood`**: Finite trace where $i$ submits bilateral `ask_1` and calls `ClarifyAsk`, $j$ submits valid `ask_2`, $j$ attempts snoop/clarify/spoof/oversized-cumulative-payload/forward-starvation/public-broadcast/flood-past-`q`/Sybil-vouch-chain (all rejected), AND $k$'s ask during $j$'s flood + `ask_1` + `ask_2` are all delivered, triaged, and replied to without leaking `ask_1` to $j$. | Per-step preservation on $\Lambda_{\text{write}}$ / $\Lambda_{\text{in}}$ + forwarder quota isolation + cumulative payload bound + `EnrollPolicy` guard; concrete trace. |
| **O7** | **`Safe_TOCTOUFree_AntiTheft_And_UpdatePolicySafePromotion`**: For every reachable $W$ and every `PromoGov = (m, preds)` (across human and agent `CommitPromotion`): (a) proposals bind exact `(Sym × RevId)` `prop.bundle = B` and are **one-shot** (`propId ∉ committedProps`, blocking content swaps, symbol-swap TOCTOU, and replay downgrades); (b) no actor without `canReadRev` can propose, approve, or commit private revision `r_sec` even under `(0, ∅)` (zero `directCommit` theft); (c) direct `PublishRev`/`SetOverride` enforces `canReadRev` on `directDeps`, `depsClosedForTarget` on non-private scopes, and cannot bypass non-trivial `PromoGov`; (d) for every committed bundle $B$ in `scp_t` and **every** subsequent `step W (UpdatePolicy ...) W'`, every dependency remains readable in **post-state `W'`** to every full-scope reader of `scp_t` (stewards, all `pub` readers when `vis = pub`, and members/grantees authorized at the dependency's anchor sequence). | **`Reach_Promotion_SwapTheftNarrowReject_And_CleanCommit`**: Finite traces verifying (a) mid-review content swap, symbol-swap hijack, and post-commit replay all fail while exact `r_clean` commits once; (b) `directCommit` private revision theft and direct `PublishRev` governance bypass are rejected; (c) dangling private dep fails, closed bundle commits cleanly across `(0, ∅)`, `(1, ∅)`, `(m, ∅)`, AND committed-`pub` dependency stays readable in `W'` after source scope narrows `UpdatePolicy`. | Exact-bundle & one-shot `propId` invariant + `canReadBundle` gate + post-state `W'` immutable `committedPub` lemma + induction on `transDeps`. |
| **O8** | **`Safe_AccuratePinStability_ClampedCursor_And_3StateOverlay`**: (a) `PublishChannel` rejects `k > |stream|`; (b) appends to directly pinned stream $s_u$ never alter `foldStreamPrefix(s_u, k)` or `resolveView` of any symbol directly bound in $s_u$ at $\le k$, and when all edges along a multi-hop path are pinned, `resolveView` is invariant under appends to every upstream stream; (c) `override(r)` resolves $r$, `suppress` resolves `NotFound` without upstream fall-through, and `step ... (Unoverride sym) W'` strictly appends (`C1`), restores upstream `resolveView` fall-through in `W'` for `sym`, and leaves all other `suppress` keys intact. | **`Reach_Evolution_PinLiveWork2Hop_And_Unoverride`**: Finite trace reproducing $V_{\text{pin}}$, $V_{\text{live}}$, $V_{\text{work}}$ (`sym_1 -> override`, `sym_2 -> suppress`), and 2-hop $V_{\text{2hop}} \xrightarrow{\text{pin}} G \xrightarrow{\text{track}} \ell_0$ across invalid future cursor rejection, breaking upgrade `d_v1 -> d_v2`, and `Unoverride(sym_1)` preserving `sym_2 -> suppress`. | `List.take_append_of_le_length` + `resolveView` prefix invariance + post-`Unoverride` fall-through lemma; concrete trace. |
| **O9** | **`Safe_KDeepComposition_CycleCutting_And_NoLaundering`**: For arbitrary $K$-deep dependency graphs (including lock-free concurrent cycles): (a) `resolveView` terminates deterministically in $\le |\mathrm{allViews}|$ hops, cuts back-edges with `cycleCut` diagnostics, skips `unauthEdge` safely without leaks, and continues non-cyclic sibling branches; (b) every `Reachable` $K$-hop chain of `ForwardAsk` steps preserves root `requester` and locks `req` verbatim (proved directly over `step`/`Reachable`, never assumed as a datatype constructor!); (c) multi-hop promotion ($V_3 \to V_2 \to \ell_0$) never launders $V_2$-private dependencies into `pub`. | **`Reach_KDeepProtocol_CycleCutContinue_And_Recovery`**: Parametric `Reachable` $K$-hop chain construction + concrete $K = 3$ trace executing downward ask + upward watch/reply, genuinely reaching concurrent cycle $V_3 \to V_2 \to V_1 \to V_3$ with sibling edge `V_1 -> ℓ_0` resolving both `sym_2` and `sym_0` alongside `cycleCut(V_1, V_3)`, and closing $V_2$ deps to commit cleanly into $\ell_0$. | Finite `visited` cardinality measure `|allViews| - |visited|`; induction on `Reachable` `ForwardAsk` steps; concrete trace. |
| **O10** | **`Safe_UniformPerStreamGrantCut_And_AsyncPermissionSkew_NonExposure`**: Under arbitrary async interleavings of writes across single- or multi-stream scopes, `GrantAccess` (per-stream `GrantCut`), `RevokeAccess`, re-grants, and `Q_notify`/`Q_react` deliveries: no human principal $u$ and no agent (including agents lacking `ReadData ∈ effR` across facts, `committedPub` revs, and `pub` asks) ever observes via `ReadFact`, `evalQuery`, `resolveView`, `exportInventory`, `canReadRev`, `DeliverWatchNotify`, or `ExecReactAgent` any pre-grant fact/binding ($\mathrm{seq} < k_{\text{map}}(s)$), any post-revocation fact, or any in-flight push evaluated after revocation. | **`Reach_AsyncGrantWindow_RevokeRegrant_And_InFlightDrop`**: Finite trace across both single-stream and multi-stream scopes where $S_X$ writes `d_0` + `sym -> r_pre` pre-grant (including on a longer secondary stream `s_2`), grants $u$ forward-only per-stream cuts, writes `d_1`, $u$ observes `d_1` (while pre-grant facts on `s_1` and `s_2` fail across all read paths!), a second in-flight push races past revocation and drops silently, post-revoke `d_2` is unseen, write-only agent read is denied, and re-grant exposes only post-regrant seqs. | Unified `canReadFact` + per-stream `GrantCut` map + filtered `foldStreamPrefix` invariant across all 7 read/observation paths; concrete async race trace. |
| **O11** | **`Safe_Unfakeable3BoundaryTriage_And_ImmutableForwardAsk`**: For every reachable $W$ and request `ask` on channel `c`: (a) triage requires `ask.status = Open` (no duplicate triage); (b) `answerableNow(ptr)` and `internalWorkflow(..., foundation, watchPtr)` succeed only if every cited pointer / watch reference exists & passes **jointly-readable** verification for both `ask.requester` and the triaging actor (single shared-readable path for `.viewSymPtr`); (c) `floorEscalation(w)` enters $\Lambda_{\text{esc}}$ **iff** `validEscalation(F, Λ, c, askId, ask.req, w) = true` — specifically, whenever `ask.req.reqPrims ⊆ F.Π_all ∧ ask.req.reqExtPrims ⊆ F.Π_io ∧ F.floorObstructed(ask.req) = false`, NO `floorEscalation` can enter $\Lambda_{\text{esc}}$ (rejecting fake escalations, tampered `ForwardAsk`, unguarded obstructions, and cross-channel or cross-ask replay of valid obstructions bound to `(c', askId', req') ≠ (c, askId, ask.req)`). | **`Reach_All3TriageBoundaries_ClarifyAndValidEscalation`**: Finite trace rejecting (1) missing/requester-unreadable `answerableNow` AND dual-walk `.viewSymPtr` private-slot existence probe, (2) fake escalation for in-manifest/policy-blocked primitive, (3) unrequested missing primitive, (4) tampered `ForwardAsk`, cross-channel/cross-ask replayed obstruction, & duplicate triage — while accepting `internalWorkflow`, genuine `floorEscalation`, and escalation after requester's own `ClarifyAsk`. | Direct inversion on `ReplyAndTriage` / `ForwardAsk` / `ClarifyAsk` / `RecordFloorObstruction` Floor gates + jointly-readable traversal + immutable $\mathcal{F}.\Pi_{\text{all}}$ and $\mathcal{F}.\mathrm{floorObstructed}$. |
| **O12** | **`Safe_MultiScopeDelegation_UsageCount_And_TransitiveRevoke`**: For arbitrary delegation depth $D \ge 1$: (a) zero ghost acts; (b) `DelId` hijack blocked (`caller = grantee`), strict linkage & expiry clamping enforced, pointwise attenuation intersected with live root-human rights (`effR(scp) ⊆ humanRights(root, scp) ∩ ⋂ d_i.caps(scp)`), non-ambient agent `ReadData ∈ effR` enforced uniformly across facts, `committedPub` revs, and `pub` asks, and `RegisterWatch` verifies agent ownership (blocking cross-principal agent hijacking/draining); (c) every act increments usage on **all** ancestor links `[d_1..d_m]` in **post-state `fold W'.F W'.logs`**; (d) `RevokeDelegation` (both human and agent) is strictly authorized and yields **`validChain = none` in post-state `W'`** for all descendants (and removing root human from `stewards(scp)` cuts off standing agents). | **`Reach_MultiHopDelegation_AncestorUsage_And_MidFlightRevoke`**: Parametric `Reachable` $D$-hop chain + concrete 3-hop trace $H \to A_1 (\text{bounded}(5)) \to A_2 (\text{standing}) \to A_3$ (minting `d_2` sets `uses(d_1) = 1`, minting `d_3` sets `uses(d_1) = 2`): *Sub-trace A* — `A_3` executes 3 valid acts (`uses(d_1) = 3, 4, 5`) and 4th act is blocked by `d_1`'s `bounded(5)`; *Sub-trace B* — branching after 1 valid act by `A_3` (`uses(d_1) = 3`), `A_1` revokes `d_2` (`uses(d_1) ≤ 4 < 5`), blocking in-flight `A_3` while `A_1`'s unrevoked `[d_1]` act and `H` survive; cross-principal `RegisterWatch` hijack fails; removing `H` from `stewards(S_G)` cuts off `H`'s standing steward agent; unauthorized `j` fails `RevokeDelegation`. | Structural induction on delegation parent chain + post-state `W'` usage-counter & revocation lemmas + `RegisterWatch` ownership gate. |
| **O13** | **`Safe_UnifiedLinearFuelQuiescence_And_ZeroAmplification`**: (a) Every `AutoStep` (including multi-write `InvokeTool` and `AutoStep`-triggered `callExternal` / `AttestedExtObs`) strictly decreases $\Phi(W)$ by $\ge 1$, and every `AutoStep ∪ DeliverNotify` strictly decreases $\Psi(W)$ under $<_{\mathrm{lex}}$ (unconditional well-founded termination); (b) `ClockTick`, `MutateExtWorld`, and `AutoStep`-`ExtObs` inject `0` fuel, and agents cannot fire fuel-injecting `ExtAct`; (c) **every** fuel-bearing `ExtAct` (`AppendFact`, `PublishRev`, `SubmitAsk`, `ForwardAsk`, `ClarifyAsk`, `CommitPromotion`, `InvokeTool`, `UnsolicitedExtTrigger`) bounds injected fuel by $\le \min(B_{\text{trigger}}, \mathcal{F}.B_{\text{max}})$, AND every reactive envelope spawned on **either `ExtAct` or `AutoStep`** obeys its own target scope's `FuelBudget` (`0` envelopes when target `FuelBudget = 0`, never `maxTargetBudget` across unrelated targets); (d) no `AutoStep` fires from $\Phi = 0$. | **`Reach_MultiScopeCyclicAgents_Quiescence_And_ZeroBudget`**: Finite trace with multi-scope cyclic agents $A$ (`{S_B: read, S_A: write}`) $\leftrightarrow$ $B$ (`{S_A: read, S_B: write}`) ignited by one human trigger ($B \ge 2$): genuine cross-scope ping-pong executes, fan-out/`callExternal`/`ClockTick`/agent-`ExtAct` amplification attempts fail to mint fuel, system reaches exact quiescence ($\Phi = 0$), fresh human trigger starts a new cascade, AND a `FuelBudget = 0` scope runs `0` automated turns even when written by an `AutoStep` or a multi-target `InvokeTool`. | Linear fuel sum conservation ($\sum f'_j \le f - 1$) + uniform per-target-scope ceiling + `Prod.lex_wf Nat.lt_wfRel.wf Nat.lt_wfRel.wf`; concrete traces. |
| **O14** | **`Safe_UniformSpectrumCompleteness`**: All thirteen safety theorems (`O1–O13`) hold uniformly across the **entire** Cartesian product of all 11 mutable policy spectrum domains (`M4.#1–#11`) with fixed $\mathcal{F}$. | **`Reach_SpectrumDiversity_CoexistingBundles`**: Finite trace under a single fixed $\mathcal{F}$ where distinct bundles concurrently adopt contrasting valid points across all 11 spectrums (`pin`/`track`, `override`/`suppress`/`inherit`, `priv`/`bilateral`/`group`/`pub`, per-stream `GrantCut=0`/`cut`, `open`/`vouchedInvite`, `quota=0`/`q`, `(0,∅)`/`(2,preds)`, `pullOnly`/`autoReact`, `∅`/`extPrim`, `bounded(1)`/`standing`, `B=0`/`B=4`) and operate validly. | Universal quantification over mutable policy fields in `O1–O13`; constructive trace. |

### M15 · Minimal-Floor Necessity Obligations (`Break_*` Ablation Counterexamples)
Aligned 1-to-1 with the 9 irreducible Floor mechanisms, Wave 2 must verify nine **executable ablation counterexample theorems** — each explicitly constructing and running a relaxed transition function (relaxing ONLY the targeted Floor gate into mutable root-scope data) to witness a concrete reachable trace breaking the corresponding safety/liveness obligation:

1. **`Break_LogMutabilityOrForgedExtObs`**: Allowing log mutation or unattested external-observation appends yields a reachable trace breaking `O1` (replay determinism / auditability).
2. **`Break_UnisolatedAuthOrHijackRecovery`**: Relaxing snapshot pinning, $\mathcal{B}_{\text{cred}}$ / `R_scope` isolation, `A_adm` enforcement, or scoped recovery yields a reachable trace breaking `O3` / `O4` (permanent lockout or steward/recovery impersonation).
3. **`Break_AmbientCodeOrTaintOrPolicyBypass`**: Relaxing zero-ambient `Prog` execution, disjoint `WriteData`/`ManagePolicy`/`DelegateAuthority`, scope-taint/`Declassify`, or `askChans` `maxVis` yields a reachable trace breaking `O4` / `O5` (private secret exfiltration or ACL hijack).
4. **`Break_UncheckedDelegationOrUsageLaundering`**: Relaxing chain linkage, root-human intersection, non-ambient agent `ReadData ∈ effR`, `RegisterWatch` agent ownership, ancestor usage counting, or atomic transitive revocation yields a reachable trace breaking `O12` (ghost acts, usage laundering, agent hijacking, or post-revocation/ex-steward acts).
5. **`Break_ScopeOrGrantCutOrInboxBypass`**: Relaxing per-stream `GrantCut` filtering, Floor-stamped sender attribution, `ForwardAsk` forwarder-quota/non-widening visibility, cumulative `ClarifyAsk` payload caps, admitted-only vouching, or per-sender Floor slot caps yields a reachable trace breaking `O4` / `O6` / `O10`.
6. **`Break_UnboundedCycleOrFutureCursorOrMutablePin`**: Relaxing `visited` cycle cutting, channel cursor clamping, or immutable prefix `pin` yields a reachable trace breaking `O8` / `O9`.
7. **`Break_FakeEscalationOrMutableForwardAsk`**: Relaxing Floor manifest checks, immutable `ForwardAsk` `req`, channel-bound `(c, askId, req)` obstruction checks, or jointly-readable `.viewSymPtr` triage verification yields a reachable trace breaking `O4` / `O11`.
8. **`Break_TOCTOUOrRevTheftOrPolicyNarrowingDangle`**: Relaxing exact `(Sym × RevId)` one-shot promotion, `canReadBundle` on `directCommit`, non-bypassable `PromoGov` on `PublishRev`, or `UpdatePolicy`-safe dependency closure yields a reachable trace breaking `O7` / `O9`.
9. **`Break_UnboundedOrSelfMintingOrClockFuel`**: Relaxing finite fuel, per-scope `FuelBudget` (including `0`), or `0`-fuel `ClockTick`/`AutoStep`-`ExtObs` yields a reachable trace breaking `O13`.

---

## 5. Strict Two-Way Dictionary & Traceability Tables (`02-prose-axioms.md` `rev: 5`)

### 5.1 Noun-Free Mathematical Term $\leftrightarrow$ Product Terminology Dictionary
*(Product terms drawn strictly from `01-SEED-PROSE.md` and `02-prose-axioms.md` `rev: 5`.)*

| Pure Mathematical Term (Sections 1–4) | Product Term (`02-prose-axioms.md` `rev: 5`) |
|---|---|
| Transition system $\mathcal{S}$ / mutable data domain | Softland / in-land mutable data |
| Immutable substrate configuration $\mathcal{F}$ (The Floor) | Deploy-time Softland Floor (outside mutable data) |
| External substrate boundary $\partial\mathcal{F}$ / escalation log $\Lambda_{\text{esc}}$ | `Outside Softland Repo` code deployment boundary & escalation queue |
| Root bundle $\ell_0 = (\ell_0^{\text{str}}, \ell_0^{\text{scp}}, \ell_0^{\text{vw}}, \ell_0^{\text{ch}})$ | Shared ground (`:base`) default write log, scope, read view, & inbox |
| Per-scope stewardship roster $\mathrm{stewards}(scp)$ & admission $\mathcal{A}_{\text{adm}}(scp)$ | Generalized per-scope mutable stewardship `A_adm(scope)` (`:base` and independent scopes) |
| Absence of ambient super-principal | Zero post-genesis omniscient `:system` oracle |
| 4 disjoint kinds: $\mathcal{P}_{\text{hum}}, \mathcal{P}_{\text{agt}}, \mathcal{I}_{\text{scp}}, \mathcal{K}_{\text{rec}}$ | De-conflated `HumanId`, `AgentId`, `ScopeId`, `RecoveryAnchor` (`R_scope` vs `R_human`) (`P9`) |
| 4 disjoint containers: $\mathcal{I}_{\text{str}}, \mathcal{I}_{\text{scp}}, \mathcal{I}_{\text{vw}}, \mathcal{I}_{\text{ch}}$ (`CreateBundle`) | Split of "layer/lane/group" into write log, access scope, read view, & inbound ask channel (`P9`) |
| Append-only log family $\Lambda$ & `fold(F, Λ)` | Append-only event logs & deterministic materialized state / cold replay (`C1`) |
| Immutable `RevRecord` ($\mathcal{H}$, `committedPub`) | Content-addressed immutable artifact / event provenance & committed-public visibility (`P10, P35`) |
| $\Pi_{\text{ver}}$, catalog $\mathcal{A}_{\text{cat}}$, pinned $\mathcal{B}_{\text{cred}}(p)$, `R_scope` / `R_human` | Three-tier auth: Floor verifiers, mutable `SignInWaySpec`, snapshot-pinned `PrincipalAuthBinding`, scoped recovery (`P18–P19`) |
| `EnrollPolicy` (`open \| vouchedInvite \| stewardApproved`) | Principal enrollment admission spectrum (`P20`) |
| Stored `Prog` (`List Op`), 7-dim `CapHandle`, scope taint + `declassify` | Stored code-as-data tool, disjoint `InvocationCapHandle`, & scope-taint `Declassify` gate (`P4, P21–P22`) |
| $\Pi_{\text{io}}$, world $E$, `AttestedExtObs`, `ForgeExtObs` | Floor External I/O Seam (files/PDFs/network/auth), attested observations, & spoof refusal (`P37–P39`) |
| Unforgeable manifest $\mathcal{F}.\Pi_{\text{all}}$ | Unforgeable `FloorPrimitiveManifest` ($\mathcal{F}_{\text{deployed}}$) (`P27`) |
| `TaskReq`, `ForwardAsk` (locked `req`), `ClarifyAsk`, 3-boundary `TriageBoundary` | Typed $R_{\text{ask}}$, immutable forwarding, requester-only clarification, & 3-boundary witnessed triage (`P26, P29, P31`) |
| `WorkflowSubTag` (`requesterBuildable \| providerBuildInternal \| policyBlocked \| discussion`) | Mutable in-land workflow `subTag`s inside `InLand` triage (`P31`) |
| `EdgeBind` (`pin`/`track`, clamped cursor) & 3-state `LocalBind` (`override`/`suppress`/`inherit`) | Pinned vs live dependency binding & 3-state local overlay with clean `Unoverride` (`P13–P15`) |
| Per-stream `GrantCut` ($\mathcal{I}_{\text{str}} \rightharpoonup \mathbb{N}$), `Q_notify`, `Q_react`, cut-time delivery | Per-stream read-grant history cut & async watch permission-skew non-exposure (`P24, P32–P33`) |
| `PromoGov = (minApprovals, requiredChecks)`, exact one-shot `prop.bundle`, `canReadBundle`, `depsClosedForTarget` | Non-bypassable promotion governance, exact `(sym, RevId)` one-shot promotion, anti-theft read check, & `UpdatePolicy`-safe closure (`P34–P36`) |
| Multi-scope `Delegation`, `validChain`, `RecordDelUse`, `DelegationLife` | Multi-scope attenuating delegation, ancestor usage counting, & transitive revocation (`P40–P42`) |
| Linear fuel conservation (`0` on `ClockTick`/`AutoStep`-`ExtObs`) & $\Phi, \Psi$ | Unified conserved linear reaction fuel, `FuelBudget ∈ {0..B_max}`, & quiescence (`P43–P44`) |

### 5.2 Forward Traceability Map (`M1–M15` $\to$ `C1–C3, P1–P44`) — Zero Orphan Math Axioms

| Math ID | Mathematical Structure / Obligation | `encodes:` (`02-prose-axioms.md` `rev: 5`) |
|---|---|---|
| **M1** | Disjoint Principal Kinds, Container Handles, & Immutable Identity Domains | `[P2, P7, P8, P9, P10, P29, P41]` |
| **M2** | Immutable Substrate Floor $\mathcal{F}$, Unforgeable Manifest, & Resource Ceilings | `[C2, P5, P7, P8, P19, P27, P30, P37, P43, P44]` |
| **M3** | Append-Only Log Family $\Lambda$ & Deterministic Filtered Prefix `fold` | `[C1, C3, P4, P9, P10, P28, P29, P31, P39]` |
| **M4** | 11 Uniform Parameterized Policy Spectrums & Fresh-ID Default `CreateBundle` | `[C2, P1, P9, P13, P14, P15, P20, P22, P23, P24, P30, P33, P36, P38, P42, P44]` |
| **M5** | Three-Tier Auth, Immutable Snapshot Pinning, & Anti-Hijack Scoped Recovery | `[P1, P5, P8, P10, P17, P18, P19, P20]` |
| **M6** | Visibility, Immutable `committedPub`, Uniform `GrantCut`, & Multi-Scope `validChain` | `[P2, P16, P17, P23, P24, P32, P35, P40, P41, P42]` |
| **M7** | Arbitrary $K$-Deep `resolveView`, 3-State Overlay, Cycle Cutting, Inventory, & Queries | `[C1, C3, P3, P5, P6, P11, P12, P13, P14, P15, P17, P24, P25]` |
| **M8** | Adversarial `Prog` AST, 7-Dim `CapHandle`, Scope Taint + `Declassify`, & External Seam | `[C1, P3, P4, P17, P21, P22, P37, P38, P39]` |
| **M9** | Separated Inbound Channel, Locked `ForwardAsk`, `ClarifyAsk`, & 3-Boundary Triage | `[C1, P2, P11, P20, P23, P25, P26, P27, P28, P29, P30, P31]` |
| **M10** | Content-Addressed, `canReadBundle`-Checked, `UpdatePolicy`-Safe Promotion Algebra | `[C3, P10, P11, P28, P34, P35, P36]` |
| **M11** | Async Watch/Notification Queues & Non-Ambient Cut-Time Delivery | `[C3, P17, P24, P32, P33, P40, P41]` |
| **M12** | Unified Conserved Linear Reaction Fuel & Well-Founded Potential $\Phi, \Psi$ | `[C3, P33, P40, P43, P44]` |
| **M13** | Complete World Configuration & Partitioned Computable `execStep` / `step` | `[C1–C3, P1–P44]` (system integration) |
| **M14** | 14 Paired `Safe_*` + `Reach_*` Theorem Obligations (`O1–O14`) | `[C1–C3, P1–P44]` (formal verification suite) |
| **M15** | 9 Minimal-Floor Necessity Ablation Witnesses (`Break_*`, matching `§5.5`) | `[C1–C3, P12–P14, P17–P19, P21, P24, P27, P29–P32, P34–P35, P37, P39, P41, P43]` |

*Orphan Check:* Every `M1–M15` encodes explicit constitutional invariants and atomic statements from `02-prose-axioms.md` (`rev: 5`). **Orphan count = 0.**

### 5.3 Reverse Traceability Map (`C1–C3` & `P1–P44` $\to$ `M1–M15` / Empirical Semantic Cut `§6`)

| Source ID | Tag | Encoded By (`M` Objects & `O` / `M15` Obligations) | Empirical Semantic Cut (`02 §6`) |
|---|---|---|---|
| **C1** | Constitutional | `M3, M7, M8, M9, M13, M14(O1), M15(1, 6)` | Fully formalized. |
| **C2** | Constitutional | `M2, M4, M13, M14(O14), M15(1–9)` | Concrete numeric defaults (`q_def, B_def`) empirical (`§6.6`); symbolic finite bounds formalized. |
| **C3** | Constitutional | `M3, M7, M10, M11, M12, M13, M14(O9, O10, O13), M15(6)` | Fully formalized via lock-free single-stream commits & arbitrary async queue interleaving. |
| **P1** | `LOCKED-SID` | `M4, M5, M13, M14(O2)` | Domain richness of baseline tools empirical (`§6.3`); data storage & stewardship formalized. |
| **P2** | `LOCKED-SID` | `M1, M6, M9, M13, M14(O2, O6)` | Fully formalized for arbitrary $N$ principals. |
| **P3** | `LOCKED-SID` | `M7, M8, M10, M13, M14(O2, O5)` | Open-world meaning of "anything" empirical (`§6.1`); arbitrary `Prog`/`QueryDef`/`ArtifactPayload` formalized. |
| **P4** | `LOCKED-SID` | `M3, M8, M10, M13, M14(O1, O5)` | Fully formalized. |
| **P5** | `LOCKED-SID` | `M2, M5, M7, M13, M14(O2)` | Fully formalized with fixed $\mathcal{F}$ (zero redeploy). |
| **P6** | `LOCKED-SID` | `M7, M10, M13, M14(O8)` | Fully formalized via prefix pinning & 3-state overlays. |
| **P7** | `LOCKED-SID` | `M1, M2, M13, M14(O2, O14)` | Broader spatial UI/renderer/trails out of scope (`§6.5`); non-constraining Floor formalized. |
| **P8** | `DERIVED-DEFAULT` | `M1, M2, M5, M13, M14(O2, O3, O4), M15(2)` | Fully formalized (uniform per-scope `A_adm(scope)`). |
| **P9** | `DERIVED-DEFAULT` | `M1, M3, M4, M13, M14(O14)` | Fully formalized (4 disjoint principal kinds + 4 fresh-ID containers). |
| **P10** | `DERIVED-DEFAULT` | `M1, M3, M5, M10, M13, M14(O1, O7, O8)` | Fully formalized. |
| **P11** | `SEED-PROPOSED` | `M7, M9, M10, M13, M14(O9)` | Fully formalized for arbitrary $K$-deep graphs. |
| **P12** | `SEED-PROPOSED` | `M7, M13, M14(O9), M15(6)` | Fully formalized via lock-free `AddDepEdge` & `visited`-cut `resolveView`. |
| **P13** | `DERIVED-DEFAULT` | `M4, M7, M13, M14(O8, O14), M15(6)` | Fully formalized (clamped cursor + accurate 1-hop vs transitive `pin`). |
| **P14** | `SEED-PROPOSED` | `M4, M7, M13, M14(O8, O14), M15(6)` | Fully formalized (`override \| suppress \| inherit` + clean `Unoverride`). |
| **P15** | `DERIVED-DEFAULT` | `M4, M7, M13, M14(O8, O14)` | Fully formalized (default `inherit`). |
| **P16** | `LOCKED-SID` | `M6, M13, M14(O2, O4)` | Fully formalized. |
| **P17** | `SEED-PROPOSED` | `M5, M6, M7, M8, M11, M13, M14(O4, O5, O10), M15(3, 5)` | Fully formalized via non-interference & Floor filtering across all read paths. |
| **P18** | `SEED-PROPOSED` | `M5, M13, M14(O2, O3, O4), M15(2)` | Physical key custody/OS security empirical (`§6.4`); three-tier snapshot-pinned binding formalized. |
| **P19** | `SEED-PROPOSED` | `M2, M5, M13, M14(O3, O4), M15(2)` | Offline key custody empirical (`§6.4`); universal scoped recovery (`R_scope` + `R_human`) & anti-hijack formalized. |
| **P20** | `DERIVED-DEFAULT` | `M4, M5, M9, M13, M14(O6, O14)` | Real-world physical Sybil proofing empirical (`§6.2`); `EnrollPolicy` spectrum formalized. |
| **P21** | `SEED-PROPOSED` | `M8, M13, M14(O5), M15(3)` | Fully formalized (7 disjoint caps, `askChans` maxVis, scope taint + `Declassify`). |
| **P22** | `DERIVED-DEFAULT` | `M4, M8, M13, M14(O5, O14)` | Fully formalized (pure confined day-1 default). |
| **P23** | `DERIVED-DEFAULT` | `M4, M6, M9, M13, M14(O6, O14)` | Fully formalized. |
| **P24** | `DERIVED-DEFAULT` | `M4, M6, M7, M11, M13, M14(O10, O14), M15(5)` | Fully formalized (per-stream `GrantCut : StreamId ⇀ Nat` enforced across all read/view/watch paths). |
| **P25** | `LOCKED-SID` | `M7, M9, M13, M14(O2, O9, O11)` | Human guide prose clarity empirical (`§6.3`); permission-filtered inventory formalized. |
| **P26** | `LOCKED-SID` | `M9, M13, M14(O11)` | Prose-to-$R_{\text{ask}}$ translation empirical (`§6.1`); decidable signal given `TaskReq` formalized. |
| **P27** | `SEED-PROPOSED` | `M2, M9, M13, M14(O11), M15(7)` | Fully formalized via immutable $\mathcal{F}.\Pi_{\text{all}}$. |
| **P28** | `LOCKED-SID` | `M3, M9, M10, M13, M14(O6, O7, O8, O9)` | Prose conciseness empirical (`§6.3`); bidirectional auditable protocol formalized. |
| **P29** | `SEED-PROPOSED` | `M1, M3, M9, M13, M14(O6, O9, O11), M15(5, 7)` | Fully formalized (separated channel, `Open` gate, authorized non-widening `ForwardAsk`, requester-only `ClarifyAsk`). |
| **P30** | `DERIVED-DEFAULT` | `M2, M4, M9, M13, M14(O6, O14), M15(5)` | Numeric constant $q_{\text{def}}$ empirical (`§6.6`); per-sender caps, forwarder quota charging, & cumulative `ClarifyAsk ≤ M_pay` formalized. |
| **P31** | `LOCKED-SID` | `M3, M9, M13, M14(O4, O6, O11), M15(7)` | Reply prose & deployment judgment empirical (`§6.3–6.4`); jointly-readable `.viewSymPtr` 3-boundary triage & `(c, askId, req)`-bound escalation formalized. |
| **P32** | `SEED-PROPOSED` | `M6, M11, M13, M14(O10, O12), M15(4, 5)` | Fully formalized via async queues, `RegisterWatch` agent ownership, & per-stream `GrantCut` cut-time checks. |
| **P33** | `DERIVED-DEFAULT` | `M4, M11, M12, M13, M14(O10, O13, O14)` | Fully formalized. |
| **P34** | `SEED-PROPOSED` | `M10, M13, M14(O7), M15(8)` | Fully formalized (exact `(Sym × RevId)` one-shot promotion + `canReadBundle` anti-theft). |
| **P35** | `SEED-PROPOSED` | `M6, M10, M13, M14(O7, O9), M15(8)` | Fully formalized (`UpdatePolicy`-safe closure on promotion & direct non-private `PublishRev`/`SetOverride`). |
| **P36** | `DERIVED-DEFAULT` | `M4, M10, M13, M14(O7, O14), M15(8)` | Fully formalized (non-bypassable `PromoGov = (minApprovals, requiredChecks)`). |
| **P37** | `SEED-PROPOSED` | `M2, M8, M13, M14(O1, O5, O11), M15(1)` | Physical OS/hardware I/O fidelity empirical (`§6.4`); pure vs gated external seam with explicit stream formalized. |
| **P38** | `DERIVED-DEFAULT` | `M4, M8, M13, M14(O1, O5, O11, O14)` | Fully formalized. |
| **P39** | `SEED-PROPOSED` | `M3, M8, M13, M14(O1), M15(1)` | Fully formalized (`AttestedExtObs` & unconditional `ForgeExtObs` refusal). |
| **P40** | `LOCKED-SID` | `M6, M11, M12, M13, M14(O12, O13)` | Agent semantic intelligence empirical (`§6.1, §6.3`); accountable agent transitions formalized. |
| **P41** | `SEED-PROPOSED` | `M1, M6, M11, M13, M14(O12), M15(4)` | Fully formalized (multi-scope `caps`, linkage, root-human intersection, non-ambient reads, ancestor usage, authorized revoke). |
| **P42** | `DERIVED-DEFAULT` | `M4, M6, M13, M14(O12, O13, O14)` | Fully formalized (`bounded(n) \| standing`). |
| **P43** | `SEED-PROPOSED` | `M2, M12, M13, M14(O13), M15(9)` | Fully formalized (`0` fuel on `ClockTick` & `AutoStep`-`ExtObs`; human-only fuel-injecting `ExtAct`; $\Phi, \Psi$ descent). |
| **P44** | `DERIVED-DEFAULT` | `M2, M4, M12, M13, M14(O13, O14)` | Numeric constant $B_{\text{def}}$ empirical (`§6.6`); finite domain $\{0 \dots B_{\text{max}}\}$ formalized. |

*Coverage Check:* All 3 constitutional invariants (`C1–C3`) and all 44 atomic product statements (`P1–P44`) map explicitly with zero gaps and exact alignment to `02-prose-axioms.md` (`rev: 5`).

### 5.4 Hostile Story Verification Matrix (`H1–H12`, Canonical `rev: 5` Numbering)

| Story (`02 rev: 5`) | Primary Paired Theorem Obligation(s) | Ablation Necessity Witness (`M15`) |
|---|---|---|
| **H1 · H-Bootstrap** | `O2` (`Safe_PostGenesisBootstrapAuthority` + `Reach_PostGenesisBootstrap`), `O14` | `M15.1`, `M15.2` |
| **H2 · H-Lockout** | `O3` (`Safe_ScopedRecoveryImmutability_And_AntiHijack` + `Reach_UniversalNonLockout` + `Reach_LockoutThenRecover_And_AntiHijackCheck`) | `M15.2` |
| **H3 · H-Impersonation** | `O4` (`Safe_AntiImpersonation_And_PrivateNonInterference` + `Reach_StewardAndPrivateUserCoexistence`) | `M15.2`, `M15.3`, `M15.5` |
| **H4 · H-ConfusedDeputy** | `O5` (`Safe_CodeAsData_Confinement_Taint_And_NonInterference` + `Reach_UntrustedTool_DeniedAttacks_And_ExplicitDeclassify`) | `M15.3` |
| **H5 · H-InboxAbuse** | `O6` (`Safe_InboundChannelIsolation_Admission_And_PerSenderQuota` + `Reach_DualAsk_Clarify_And_TriageUnderFlood`) | `M15.5` |
| **H6 · H-TOCTOU, Revision Theft, & Dangling/`UpdatePolicy` Promotion** | `O7` (`Safe_TOCTOUFree_AntiTheft_And_UpdatePolicySafePromotion` + `Reach_Promotion_SwapTheftNarrowReject_And_CleanCommit`) | `M15.8` |
| **H7 · H-EvolutionRugPull** | `O8` (`Safe_AccuratePinStability_ClampedCursor_And_3StateOverlay` + `Reach_Evolution_PinLiveWork2Hop_And_Unoverride`) | `M15.1`, `M15.6` |
| **H8 · H-ReactiveStorm & Async Skew** | `O10` (`Safe_UniformGrantCut_And_AsyncPermissionSkew_NonExposure` + `Reach_AsyncGrantWindow_RevokeRegrant_And_InFlightDrop`) & `O13` (`Safe_UnifiedLinearFuelQuiescence_And_ZeroAmplification` + `Reach_MultiScopeCyclicAgents_Quiescence_And_ZeroBudget`) | `M15.5`, `M15.9` |
| **H9 · H-FakeEscalation** | `O11` (`Safe_Unfakeable3BoundaryTriage_And_ImmutableForwardAsk` + `Reach_All3TriageBoundaries_ClarifyAndValidEscalation`) | `M15.7` |
| **H10 · H-KDeepDAG & ConcurrentCycle** | `O9` (`Safe_KDeepComposition_CycleCutting_And_NoLaundering` + `Reach_KDeepProtocol_CycleCutContinue_And_Recovery`) & `O7` | `M15.6`, `M15.8` |
| **H11 · H-ExternalIOSeam, Spoof, & ReplayDeterminism** | `O1` (`Safe_LogMonotonicity_UnforgeableObs_And_ReplayDeterminism` + `Reach_ExternalIngest_SpoofReject_And_ColdReplay`) & `O5` | `M15.1`, `M15.3` |
| **H12 · H-AccountableDelegationChain & TransitiveRevoke** | `O12` (`Safe_MultiScopeDelegation_UsageCount_And_TransitiveRevoke` + `Reach_MultiHopDelegation_AncestorUsage_And_MidFlightRevoke`) | `M15.4` |

---

## 6. Reconciliation Log Against Wave 1C, Gear 4A, & Gate G1 Audits (`rev: 1` $\to$ `rev: 5`)

Every blocker, kernel exploit, and theorem-precision item surfaced during Wave 1C, Gear 4A, and Gate G1 (`redteam-g1`) audits is resolved and synchronized with `02-prose-axioms.md` (`rev: 5`), with zero remaining contradictions and zero Sid interrupts required:

1. **Canonical Synchronization:** `03` (`rev: 5`, `depends_on_rev: 5`) aligns 1-to-1 with `02` (`rev: 5`): `C1–C3`, `P1–P44`, `T1–T9`, `H1–H12`, `§5.5` (9 Minimal-Floor rows $\leftrightarrow$ `M15.1–9`), and `§6` (6 Outside / 5 Inside Empirical Semantic Cut items).
2. **Anti-Hijack Scoped Recovery, Safe Rotation, & Uniform `A_adm` (`M5, O3`):** `RecoverScope` is strictly scope-restricted (`scopeRestriction = some scp`, never issuing existing-human sessions or touching any $\mathcal{B}_{\text{cred}}(u)$); `RecoverPrincipal(p, proof_Rp, newBind)` is strictly self-only; `RotateScopeRecovery` requires both current and verified possessed successor proofs (`c.valid = true`); `A_adm(scp)` governs ALL normal admin/steward/`ManagePolicy` acts including `InvokeTool` and `GrantDelegation`; `Reach_UniversalNonLockout` generalizes across any scope holding a valid possessed `R_scope(scp)`.
3. **Exact One-Shot `(Sym × RevId)` Promotion, Anti-Theft, & Non-Bypassable `PromoGov` (`M6, M10, O7`):** Proposals bind exact `(Sym × RevId)` bundles (`prop.bundle = B`) and mark `propId` one-shot committed (blocking symbol-swap TOCTOU & replay downgrades); `canReadBundle` blocks `directCommit` private revision theft; direct `PublishRev`/`SetOverride` enforces `canReadRev` on `directDeps`, `depsClosedForTarget` on non-private targets, and refuses bypassing non-trivial `PromoGov`; `O7` proves post-state `W'` preservation under `UpdatePolicy` via immutable `committedPub` + multi-anchor closure.
4. **Confined `Prog` Execution, Intra-Step Freshness, & External Seam (`M8, M13, O1, O5`):** Separated all 7 capability dimensions (with `updatePolicy`, `grantAccess`, `forgeExtObs` ops + explicit `ForgeExtObs` refusal), exact principal-preserving `visLeq` on `askChans`, `extGrantPolicy(scopeOf(obsS))`, Floor-computed `payloadBytes`, per-register scope taint + `Declassify`, explicit target stream for `AttestedExtObs`, and `freshIds.Nodup` + live state threading across staged effects.
5. **Per-Stream `GrantCut` & Uniform Non-Ambient Agent Reads (`M4, M6, M7, M11, O10, O12`):** Replaced scope-wide scalar `k_since` with per-stream `GrantCut : StreamId ⇀ Nat` (keeping `ScopeId` vs `StreamId` un-conflated, closing multi-stream pre-grant leaks); enforced non-ambient agent `ReadData ∈ effR` uniformly across facts, `committedPub` revs, `pub` asks, queries, `resolveView`, `exportInventory`, and `ExecReactAgent`.
6. **Multi-Scope Delegation, Watch Ownership, Exact `bounded(5)` Arithmetic, & Per-Scope `FuelBudget` (`M6, M11, M12, M13, O12, O13`):** Multi-scope `Delegation` (`ScopeId ⇀ CapSet`), full linkage/grantee/expiry-clamping/`DelegateAuthority`, root-human live intersection, post-state `W'` ancestor usage counting (`bounded(5)` Sub-trace A/B) & descendant cutoff, authorized `RevokeDelegation` (human & agent), `RegisterWatch` read + agent-ownership gate, human-only fuel-injecting `ExtAct` (across all fuel-bearing actions), `0` fuel on `ClockTick` & `AutoStep`-`ExtObs`, and per-target-scope `FuelBudget ∈ {0..B_max}` enforced uniformly across both `ExtAct` (including multi-target `InvokeTool`) and `AutoStep`.
7. **Hardened Request Protocol, Channel-Bound Obstructions, & Jointly-Readable `.viewSymPtr` Triage (`M2, M4, M9, O4, O6, O11`):** Hardened `ForwardAsk` (`Open`, `c_dst ≠ c_src`, authorized forwarder, `visLeq(vis, orig.vis)`, forwarder quota charging, locked `req`), cumulative `ClarifyAsk ≤ M_pay`, admitted-only `VouchPrincipal` & vouch-ignoring `stewardApproved`, channel-bound `(c, askId, req)` Floor obstructions guarded by immutable `F.floorObstructed(req)`, and single jointly-readable `.viewSymPtr` traversal closing dual-walk existence-probing side channels (`O4(b)` with zero vacuous requester exclusions).
8. **3-State Overlays, Accurate `Pin`, Executable Ablations, & Pitfall Cleanups (`M4, M7, M13, M15, O8`):** 3-state `override | suppress | inherit` + clean post-`Unoverride` fall-through restoration in `W'`, accurate 1-hop vs transitive `pin` stability, clamped `PublishChannel` (`k ≤ |stream|`), `unauthEdge` skipping in `resolveView`, fresh unused IDs on `CreateBundle`, collapsed `DelegationLife` (`bounded(n) | standing`) and `PromoGov` (`(minApprovals, requiredChecks)`), executable relaxed-transition ablation theorems in `M15.1–9`, and zero residual `"layer"` or product nouns in §§1–4.
