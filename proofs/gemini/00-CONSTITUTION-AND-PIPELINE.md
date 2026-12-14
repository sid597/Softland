# 00 — Constitution, Clean-Room Pipeline, & Swarm Autorun Contract

rev: 1

## 1. Purpose

Derive Softland's shared-ground (`:base`), code-as-data execution, access-control,
and bidirectional cross-layer evolution/RFC specification from first principles:
1. Extract atomic product statements and tensions from `01-SEED-PROSE.md`.
2. Generalize them into a noun-free pure mathematical problem with a strict
   two-way dictionary.
3. Falsify, refine, and machine-prove the mathematical theory in **Lean 4**
   (both executable counterexample search and arbitrary-$N$, arbitrary-depth
   deductive proofs, `0 sorry`, `0 custom axiom`).
4. Re-derive the concrete Softland Floor + In-Land Data spec from the proved
   Lean kernel.
5. Only after the clean-room spec passes all gates, diff it against the existing
   repository (`src-store/`, `src-runtime/`, `src-auth/`, `OPEN-FOR-SID.md`).

All generated files live strictly inside `proof/gemini/`. Do not edit
`src-store/`, `src-runtime/`, `src-auth/`, `docs/`, or `.claude/memory/`.

---

## 2. Constitutional Invariants (Weight `1.0` Across All Stages)

Only three architectural commitments enter the Clean-Room from Softland's stack:

- **C1 · Append-Only Log Is Truth:** Events enter append-only logs; present
  materialized state is a deterministic function of the log, with no hidden
  truth outside the log.
- **C2 · Spectrum + One Mutable Default (Floor Is Minimal):** Where different
  users, groups, layers, or tools could rightly want different policies, the
  choice belongs to them as mutable data inside Softland, with one explicit
  day-1 default. The Floor (code outside Softland's mutable data) enforces
  **only** what must hold when every user/fact is hostile or wrong, and what is
  required before a first fact can be read.
- **C3 · Independent Layers Have No Global Synchronous Lock:** Distinct layers
  may commit and push observations concurrently without a single global atomic
  transaction across all layers.

Everything in existing Clojure trees (`src-store/`, `src-runtime/`, `src-auth/`)
carries **weight `0.0`** during Stages 1–5A: existing code tells what changing
costs at Stage 5B, never what should exist.

---

## 3. Hard Security & Clean-Room Boundaries

1. **Never in any stage or worker:** Read `src/app/server/env.clj` or any `.env`
   file. Refer to environment symbols by name only.
2. **Never ask a worker for its "thinking" or "reasoning":** Ask for its view,
   definitions, counterexample traces, proofs, and grounds.
3. **Clean-Room Firewall (Stages 1, 2, 3, 4, and 5A):**
   Neither the coordinator nor any swarm worker may read or grep:
   - `src-store/`, `test-store/`
   - `src-runtime/`, `test-runtime/`
   - `src-auth/`, `test-auth/`
   - `src-wire/`, `src-command/`, `src-server/`, `src-inland/`, `src/`
   - `history/`
   - `proof/gemini/stage5b-only/`
   `check-pipeline.sh` scans Stages 1–5A outputs for leaked repo identifiers and
   fails the pipeline on contamination.
4. **Repo Comparison Zone (Stage 5B only):**
   Unlocked **only** after `./proof/gemini/check-pipeline.sh --through 5a` exits `0`.

---

## 4. Artifact Dependency DAG & Revision Headers

Every generated markdown manifest MUST begin with two metadata lines at the top
of the file (`rev: <int>` and `depends_on_rev: <int>` matching its upstream
parent's `rev`):

```text
01-SEED-PROSE.md                 (rev: 1 — immutable unless Sid answers an interrupt)
       │
       ▼
02-prose-axioms.md               (rev: R2, depends_on_rev: 1)
       │
       ▼
03-math-problem.md               (rev: R3, depends_on_rev: R2)
       │
       ▼
04-lean/MANIFEST.md + *.lean     (rev: R4, depends_on_rev: R3; `lake build` = 0 sorry, 0 axiom)
       │
       ▼
05-derived-spec.md               (rev: R5, depends_on_rev: R4)
       │
       ▼  [Clean-Room ends; Repo unlocked]
06-repo-diff.md                  (rev: R6, depends_on_rev: R5)
```

**Cascade Invalidation Rule:** Whenever an upward update modifies file `K` and
increments its `rev`, every downstream file `> K` is immediately **STALE** and
must be re-derived and re-verified before the pipeline can advance.

---

## 5. Stage Specifications & Swarm Wave Plan

Leave `model` unset when adding swarm workers so every worker runs on the
coordinator's top model. Do not pass `fork: "coordinator"` to clean-room
auditors/breakers (`cleanroom-critic`, `redteam-g1`, `cold-implementer-g2`) —
they must start with fresh context containing only the artifacts they audit.

### Wave 1 — Clean-Room Prose & Mathematical Generalization (Stages 1–3)

1. **`prose-auditor` $\to$ writes `proof/gemini/02-prose-axioms.md`:**
   - Reads `00-CONSTITUTION-AND-PIPELINE.md`, `01-SEED-PROSE.md`, and
     `DESIGN-PITFALLS-CLEANROOM.md`.
   - Extracts numbered atomic product statements `P1..Pn`, tagging each
     `LOCKED-SID` (from Section A of `01-SEED-PROSE.md`), `SEED-PROPOSED` (from
     Section B), or `DERIVED-DEFAULT`.
   - Lists pure-prose tensions `T1..Tm` (where statements pull against each
     other) and concrete hostile test stories `H1..Hr` (rogue user among $N$,
     hostile/buggy code-as-data tool, maintainer self-lockout edit, cross-layer
     ask flooding/spoofing, mid-review TOCTOU swap, infinite reactive agent
     ping-pong, breaking `:base` upgrade).
2. **`math-generalizer` $\to$ writes `proof/gemini/03-math-problem.md`:**
   - Strips all product nouns ("PDF", "OAuth", "Clojure", "Rama") into minimal,
     exact mathematical structures (algebraic, order/lattice, coalgebraic/lens,
     fibration/indexed-fiber, causal partial-order / sheaf, and well-founded
     measure structures as warranted — dropping any decorative category theory
     that carries no theorem).
   - Provides a **2-Way Traceability Table**: every mathematical object/axiom
     `M1..Mk` lists `encodes: [P_i, ...]`, and every `P1..Pn` is accounted for
     (or explicitly listed under **Empirical Semantic Cut** — e.g. open-world
     prose-to-spec translation — with justification).
3. **`cleanroom-critic` (Fresh adversarial check on `02` & `03`):**
   - Applies `DESIGN-PITFALLS-CLEANROOM.md` to `02` and `03`.
   - Rejects orphan math axioms, hidden binary choices where a parameterized
     spectrum works, or missing hostile stories. Loop Wave 1 until clean and
     `./proof/gemini/check-pipeline.sh --through 3` passes. Kill Wave 1 workers
     once landed.

### Wave 2 — Two-Gear Lean 4 Engine & Red-Team Breaker (Stage 4)

**Lean 4 Encoding Rule:** Do **not** encode layer stacks or fibers via abstract
1-categorical `Mathlib.CategoryTheory` (`Category.{v,u}`, `eqToHom` transport
obligations burn proof search on coherence noise and disable `#eval`). Use pure
Lean 4 (`Std` / computable `Type` `structure`s, `inductive`s, `DecidableEq`,
finite lattices/sets, indexed families, and `WellFounded` relations) so the
**same** definitions run `#eval` trace falsification and deductive `theorem`
proofs.

1. **`lean-kernel` $\to$ builds `proof/gemini/04-lean/` + `04-lean/MANIFEST.md`:**
   - **Gear 4A (`Model.lean`, `Falsify.lean`):** Executable small-step
     transition system (`def step`) where:
     - Only physical external triggers exist after genesis (human actions,
       agent/program actions, external I/O outcomes, clock expiry — **no magic
       post-genesis `:system` oracle**).
     - Stored code-as-data has **adversarial capability semantics** (an
       untrusted artifact exercises every read/write/delegate/auth action
       permitted by the capability handle handed to its execution context).
     - `#eval` bounded BFS / trace checker tests candidate designs against
       `H1..Hr` first, shrinking counterexamples before proving theorems.
   - **Gear 4B (`Theorems.lean`):** Unbounded machine-checked `theorem`s (`0
     sorry`, `0 axiom`) for arbitrary $N$ users, arbitrary $K$-deep dependency
     DAGs, arbitrary delegation depth, and unbounded log length:
     - Every safety theorem (`Safe_*`) MUST be paired with a non-vacuity
       reachability/extensibility theorem (`Reach_*`) on the **exact same
       `step`** (proving post-genesis extensibility without redeploy, cross-layer
       ask delivery + triage + upward reply/watch, local override + clean
       promotion, recoverability against self-lockout `∀ reachable w, ∃ recovery
       trace`, private-layer non-interference under untrusted code-as-data,
       pinned vs. live evolution stability,well-founded multi-agent reactive
       quiescence, and unfakeable Floor-obstruction separation).
     - Tag Lean declarations with `/- @tracks M_j -> [P_i] -/`.
2. **`redteam-g1` (Gate G1 — Fresh breaker worker, blind to `lean-kernel`'s chat):**
   - Reads **only** `02-prose-axioms.md`, `DESIGN-PITFALLS-CLEANROOM.md`, and
     `04-lean/`.
   - Hunts for vacuous definitions (e.g., benign-code assumptions, unreachable
     states, trivially true hypotheses, unexpressed hostile stories `H1..Hr`).
   - Can add adversarial witness checks in `04-lean/RedTeamCheck.lean`. Stage 4
     passes **only** when `redteam-g1` signs off and
     `./proof/gemini/check-pipeline.sh --through 4` exits `0`. Kill Wave 2
     workers once landed.

### Wave 3 — Spec Re-Derivation & Existing-Repo Diff (Stages 5A & 5B)

1. **`spec-deriver` (Clean-Room — Stage 5A) $\to$ writes `proof/gemini/05-derived-spec.md`:**
   - Translates the proved `04-lean/` model back across `03-math-problem.md` into
     an implementation-ready Softland specification:
     1. **Irreducible Floor Contract** (exact state, gate checks, identity/auth
        floor, external I/O seam triggers, and why each item provably cannot live
        in mutable layer data).
     2. **Shared-Ground (`:base`) & Layer Data Schemas** (code-as-data
        representation, export/capability manifests, Floor manifest, live vs.
        pinned dependency bindings, mutable defaults).
     3. **Cross-Layer Bidirectional RFC / Watch / Promote Protocol & Permission
        Algebra** (tamper- & spam-safe asks across read-only boundaries,
        witnessed triage buckets, TOCTOU-free & dependency-closed promotion,
        reactive watch propagation, and linear reaction fuel).
2. **`cold-implementer-g2` (Gate G2 — Fresh clean-room check on `05`):**
   - Verifies a cold engineer/agent can implement `05-derived-spec.md` with zero
     guessing on failure cases, retries, async races, or authority edges.
   - Run `./proof/gemini/check-pipeline.sh --through 5a` (must exit `0` **before**
     Stage 5B starts!).
3. **`repo-differ` (Repo Unlocked — Stage 5B) $\to$ writes `proof/gemini/06-repo-diff.md`:**
   - Now opens `src-store/`, `src-runtime/`, `src-auth/`, `src/proposal/OPEN-FOR-SID.md`,
     and `proof/gemini/stage5b-only/known-main-probes.md`.
   - Maps `05-derived-spec.md` item-by-item against `main`:
     1. What on `main` already satisfies the proved spec.
     2. Which historical/Slice-1 constraints on `main` are unnecessary baggage.
     3. Every live bug, deadlock, or missing piece on `main` (verifying all
        probes in `stage5b-only/known-main-probes.md` plus any newly uncovered
        gaps), with exact file and line citations.
     4. Recommended minimal, staged build sequence (separating Sid's decisions of
        weight from engineering choices).
   - Run `./proof/gemini/check-pipeline.sh --all`.

---

## 6. Upward Dependency-Update & Sid-Interrupt Rules

When Stage 3, Gear 4A/4B, Gate G1, or Gate G2 hits a contradiction or missing
premise:

1. **Pure Encoding / Lemma Fault:** Fix inside Stage 3 or 4 and re-verify. Do
   not touch `02-prose-axioms.md`.
2. **Product Tension $\to$ Run Spectrum-First Filter (`C2`):**
   Ask: *Can the Floor support the full spectrum via a data parameter + one
   mutable day-1 default (so users/layers choose for themselves)?*
   - **If YES:** Do **NOT** halt for Sid. Update `02-prose-axioms.md` (`rev++`)
     with the parameterized spectrum and explicit default, cascade re-derivation
     through `03 -> 04 -> 05`, and continue autorunning.
3. **Hard Floor Impossibility / Irreversible Pareto Fork $\to$ Pause for Sid:**
   - **Only** when Lean / counterexample proves that **no** single Floor (even
     parameterized) can simultaneously satisfy two `LOCKED-SID` statements in
     `01-SEED-PROSE.md`, OR when a toolchain block prevents running Lean 4:
   - First prove each minimal Pareto relaxation consistent in `04-lean/` (so Sid
     is never handed untested patches).
   - Write `proof/gemini/INTERRUPT-FOR-SID.md` containing:
     1. What is being asked of Sid and why (1 plain paragraph, zero math jargon),
     2. The concrete hostile/edge trace where the statements collide,
     3. The Lean-verified Pareto options (`A`, `B`, ...), what each preserves,
        and what each costs,
     4. This session's recommended position with its grounds.
   - Stop autorun and present `INTERRUPT-FOR-SID.md` to Sid.
