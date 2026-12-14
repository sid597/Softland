# Softland Permissions & Formalization — One-Stop Zoomed-Out Overview

> [!IMPORTANT]
> **Hard Baseline (as of Dec 13, 2026):** **Zero lines of production Clojure code (`src-*` / `test-*`) have changed since `f12eebfb` (Dec 9).** Every formalization result from Dec 10–12 lives inside `proofs/` (125,315 LOC of `0-sorry` Lean 4, two live 4-task Rama 1.6.0 sandbox prototypes, and synthesis docs). `origin/main` still carries 13 verified live security, governance, and engine bugs — all now diagnosed and reproduced.

---

## 1. The 30-Second Zoomed-Out View

| Dimension | Current Reality |
|---|---|
| **Core Goal** | Earn real confidence to **deploy Softland and live/extend it from inside** — without permanent lockouts on an append-only store, silent permission leaks, or endless Clojure redeploys every time a new need appears. |
| **Where the Design Is** | Converged on the **Two-Waist Architecture**: **Waist 1** (compiled Clojure + Rama hostile-case floor + tiny metered pure tree evaluator) + **Waist 2** (Day-1 `:base` shared ground & tools as mutable data, `W2.1–W2.8`). Tested across **6 independent cold adversarial + constructive runs** (including live 4-task Rama 1.6.0 IPC probes). |
| **Where the Docs Are** | All 6 cold runs are folded into [.fold-ledger.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/.fold-ledger.md), and the repaired **18-Law + 8-Fork Product Laws List** was drafted in chat on Dec 12 night — **not yet landed to disk** as a single canonical sheet ([00-WAIST-1-AND-WAIST-2.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md) on disk is still the pre-overnight v1 draft). |
| **Deployment Confidence** | **HIGH** on diagnosis (every live `main` bug reproduced) and **MEDIUM-HIGH** on Two-Waist design validity (constructively proven + live Rama-probed in sandboxes). **LOW / NOT READY** to deploy `main` or work inside today (0 Dec 10–12 fixes in `src-*`, 8 forks undecided, 4 overnight folders unconsolidated + 12 Round-2 red-team catches to fold in, no `src-runtime` deploy files or signed-in browser act UI). |
| **Single Immediate Blocker** | Locking the **18 Product Laws + 8 `[FORK]` decisions** (Section 6 below), which supersedes the older 13-item [Packet B](file:///mnt/data/projects/Softland/proofs/pages/packets/B.md) and unblocks unifying one canonical Lean kernel, spec, and Clojure build. |

---

## 2. Your Top-Down Approach, Root Concerns & Thinking Spine
*Extracted directly from your Dec 7–13 framing, pushbacks, and handwritten notes (cross-checked against [SID.md](file:///mnt/data/projects/recall/persona/SID.md)). This single spine maps **the problem**, **your thinking heuristics**, and **how replies should meet you** all at once.*

### A. Your Top-Down Problem Frame (How Softland Maps Through Your Lens)
1. **Living & extending from inside (3 Work-Layers + Bidirectional Loop):** Missing features aren't what stop you from living inside Softland — missing an *in-system protocol* for needs is. You frame the system as 3 work-layers flowing down and back up: **User Sid** (asks *"does a tool exist or what do I build on?"*) → **User System / `:base` maintainers** (replies *"watch this pstate / reuse this"*, or builds inside Softland, or identifies what genuinely requires new Clojure) → **Outside Softland Repo** (touched *only* when something is provably impossible in existing Softland).
2. **Code is a provider of spectrum, not an opinionated instance:** Always separate **(a) the capability** (belongs in Clojure floor) from **(b) policy, numbers, and who is authorized** (defaults in mutable data). Being silently opinionated while claiming *"anything can be built in Softland"* falsifies the product claim.
3. **Product Laws first → Math / Lean second → Derived Spec third → Build fourth:** *"Lean can formalize a bad idea."* Upper dependencies (what the product promises) must be weighed and owned by you first, with upward back-propagation whenever deep work reveals an upper gap.
4. **Mathematics as a decision-making apparatus (anchor), not a post-hoc bug checker:** You reach for math to stop the waist oscillating between bloated and too-thin — you want an anchoring criterion that tells you *where a thing belongs*, not just whether one arbitrary instance passes tests.
5. **Two Waists in lockstep — never "Waist 2 later":** Splitting compiled Waist 1 from Day-1 `:base` Waist 2 is only trustworthy when both advance together — proving Waist 2's real tools constructively inside Waist 1 immediately checks that Waist 1 isn't too thin.

### B. Your 6 Root Concerns (And Where Each One Drove the Architecture)

| Root Concern (Your Anchor) | What It Exposed in the Work | What Happened After / Still Open |
|---|---|---|
| **1. Stuck outside Softland (amnesia & frustration)** *(with guardrail: never skip cheap Clojure floor work just to go fast)* | Triggered the Dec 9 realization that `:system` owns `:base` with zero in-system path to extend it. | Diagnosed completely (`Probe 1`); **still open on `main`** until Waist 1/2 + browser act UI + deploy config land. |
| **2. "Black-Hole Data" / unknown unknowns** | Showed why proving `"for all histories"` over a fixed 21-act machine (`M1`) misses unnamed future workloads (bulk data, 120fps streams, PDF/LLM ingestors) and falsifies `"anything can be built"`. | Produced **Waist 1 sibling physical seams (`W1-10`)** + **committed-intent outbound workers (`W1-3`)**; cold audits also flagged that the 4-Bin Razor needs an explicit *capability-giving / "still code until data"* stratum. |
| **3. Waist oscillation & no stable decision apparatus** | Killed the 30–45-op Fat Floor (which baked workflows into Clojure) and ended piecemeal limit patching. | Produced the **Two-Waist Split + Lockstep Side-A / Side-B method**. Remaining architectural forks are isolated cleanly to **8 Forks** instead of 57 hidden picks. |
| **4. Valid proofs of the wrong product (stale decisions or silent model picks)** | Exposed 57 unreviewed picks inside `M1`, stale record assumptions, and an uncalled reversal to mandatory cryptographic keys in V1. | Forced **provenance discipline**, comment-stripped **blind read-backs**, and explicit **`[FORK]` tagging** instead of quiet session choices. |
| **5. Opacity of Lean vs. LLM guesses (closed proof in an evolving product)** | Forced honest clarity: Lean verifies multi-step algebraic consistency of a modeled machine; it does *not* invent the model or verify JVM/Rama physics. | Paired Lean proofs with **live 4-task Rama 1.6.0 IPC probes** and explicit **boundary disclaimers** (e.g., external agent out-of-band exfiltration is outside core taint). |
| **6. Covert opinionation hiding inside "full spectrum"** | Caught hardcoded store caps (`32`, `256`, `64 KB`), `:system`-only limit locks, and fixed sign-in/governance rules. | Moved limits into lane settings on `main` (Dec 7–8) and moved sign-in verifiers, compilers, overlays, and triage into **Waist 2 `:base` data** in V2. |

### C. Your 8 Thinking Heuristics (Run These Before Any Design Reaches You)
1. **Question 0ft assumptions first:** Ask *"who is the user here?"*, *"why 32 and not 64k?"*, *"if data lives in Rama, why compute updates outside?"* before accepting a bug list or framing.
2. **Split capability from authorization/default:** Never hardcode a workflow or number in Clojure unless it is proven necessary under a hostile `:base`.
3. **Run the "Black-Hole Data" test:** Ask what happens when an unnamed workload arrives tomorrow — does it require downtime/redeploy or does a witness/sibling seam handle it?
4. **Expose grain & tradeoffs explicitly:** Always distinguish grain (system UUID vs. general KV key, lane vs. part, person vs. agent) and state *what changes on both sides* of a choice.
5. **Pair the meta-map with one concrete end-to-end instance:** Zoomed-out structure lands fastest when anchored to one concrete walk from your seat (e.g., *"Sid wants to import a PDF"*).
6. **Always close the loop ("what happened after the break?"):** Never list a gap or exploit without stating what changed downstream or marking it explicitly open.
7. **Two-mind emergence, not winner-take-all:** Keep a rigorous falsifier AND a generative builder in the room — guard forming ideas from premature shutdown, and never treat two models agreeing as proof.
8. **Cheap floor primitives now; mutable data for everything else:** Impatience to inhabit Softland never justifies skipping low-cost Clojure floor fixes before first kept acts.

### D. Reply & Collaboration Anchor (How Every Reply Should Meet You)
- **Lead with the zoomed-out map in plain English** before any internal labels, followed by one unified argument — never fragmented inline point-by-point replies that miss the big hook.
- **Label epistemic status plainly:** separate *verified on live code*, *proved in formal model*, *proposed*, and *open fork waiting on you*.
- **Write for a reader and decision-maker:** no raw `file.clj:line` citations in decision prose, no 400–700-line flat walls as an entry point, no historical/chronological receipts, and no model-competition framing.
- **For every choice put to you:** state your position/recommendation clearly plus *what concretely changes depending on the answer* — and check the prior record before re-asking settled questions.
- **Execution hygiene:** push bulk gathering to subagents so the main session holds the big picture; fold multiple runs sequentially (one by one) so nothing drops; use ASCII/Mermaid diagrams for loops and topologies.

---

## 3. The Process We Thought Would Work — And How It Iterated

The original bet ([WORK.md](file:///mnt/data/projects/Softland/proofs/WORK.md)) was a clean linear pipeline: **verbatim record → prose statements → math mapping → Lean 4 proofs → derived spec → Clojure build differentially checked against Lean.**

That process evolved through **five methodological shifts** — each triggered directly by one of your concerns above:

```mermaid
flowchart LR
    I1["1. Patch src-store<br/>(Limits & bounds)"] --> I2["2. Model & Mend Gate<br/>(M0 vs Clojure -> M1)"]
    I2 --> I3["3. Clean-Room First Principles<br/>(Zero code bias, Fat Floor)"]
    I3 --> I4["4. Two-Waist V1 + Cold Audits<br/>(Break side & Build side)"]
    I4 --> I5["5. Lockstep V2 + Live Rama Probes<br/>(Hostile ASTs + Day-1 Bundles + 4-Task IPC)"]
    I5 --> NOW["NOW: Lock 18 Laws & 8 Forks<br/>-> Unified Kernel -> Build -> Diff Bridge"]
```

| Iteration | Method Tried | Concrete Value Produced | Why It Wasn't Enough → What It Fed Forward |
|---|---|---|---|
| **1. Direct Store Hardening** *(Dec 7–9)* | Decide concrete rules one by one and land directly in `src-store`. | Hardened store framing, weights, bounds, and proxies on `origin/main` (`f12eebfb`). | Trying to deploy and extend `:base` from inside revealed systemic lockouts (`:system` owns `:base`, no extension protocol) → pivoted to formal modeling. |
| **2. Model & Mend Today's Gate (`M0 → M1`)** *(Committed `proofs/Softland/`)* | Modeled live `src-store` as Lean `M0`, differentially checked **21.26M pairs** against real Clojure (0 diffs), added version staleness ([stale.py](file:///mnt/data/projects/Softland/proofs/scripts/stale.py)) and comment-stripped blind read-backs ([bare.py](file:///mnt/data/projects/Softland/proofs/scripts/bare.py)), then searched mended `M1 (d1–d5)`. *(A parallel code-only export in `soft-land/softland/proofs/` also modeled an ask/reply "Desk" and noninterference.)* | Proved `main` breaks **42/76** product statements and has **4 reproducible lockouts**; locked your core Gate-A rules (`A1–A7`); blind read-backs caught unsatisfiable axioms before proving. | **Instance-testing trap:** `M1` buried **57 unapproved picks** ([choices.md](file:///mnt/data/projects/Softland/proofs/pages/choices.md) / [Packet B](file:///mnt/data/projects/Softland/proofs/pages/packets/B.md)) inside one fixed 21-act machine, universally proved only 8/72 sentences (bounded search missed a 2-of-5 coup), and couldn't handle unknown future workloads → pivoted to clean-room + Two-Waist. *(The stripped-repo track stopped after re-asking already-settled questions.)* |
| **3. Clean-Room First-Principles ("Fat Floor")** *(Early `proofs/gemini/`)* | Firewalled `src-*` until Stage 5B; paired every `Safe_*` theorem with a non-vacuity `Reach_*`; added minimal-floor ablations and blind red-teams, then diffed against `main` ([06-repo-diff.md](file:///mnt/data/projects/Softland/proofs/gemini/06-repo-diff.md)). | Freed design from Slice-1 baggage; closed 30 blind red-team exploits; uncovered 11+ deeper live bugs on `main` (auth takeovers, `A3`/`A4`/`A4-bis` live push leaks, 47s `BigDecimal` stall, `:anyone` DoS). | **Waist bloat:** Without a small data evaluator, the Floor grew to 30–45 hardcoded workflow ops (triage, promotions, auth flows) → triggered the **Two-Waist split**. |
| **4. Two-Waist V1 + Cold Two-Sided Audits** | Split compiled **Waist 1** (hostile-case floor + tiny pure tree evaluator) from **Waist 2** (Day-1 `:base` data). Sent V1 into fresh cold-room audits testing both *Break* (safety + `$rama-pitfalls`) and *Build* (Day-1 sufficiency). | Endorsed the Two-Waist split and Governing-over-Validating hierarchy; collapsed 57 Packet-B picks into 7–8 forks. | **Cold audits returned `NOT READY` on V1:** Exposed missing outbound I/O, raw-depot replay conflict, live-rule AST edition freeze, destination-part validator & stamp leaks, `n=2` vanished-owner impossibility, and uncalled mandatory crypto keys → drove V2 repairs. |
| **5. Lockstep V2 + Live 4-Task Rama 1.6.0 Probes** | Proved **Side A** (Waist-1 safety over arbitrary hostile ASTs) and **Side B** (compiling all 8 Day-1 Waist-2 capabilities as concrete 15/16-node AST bundles) in lockstep, paired with 2 rounds of blind Lean red-teaming **and** live 4-task Rama 1.6.0 IPC + `test.check` suites. | Constructively proved 15–16 pure tree ops express all 8 Day-1 capabilities (incl. a 499-node self-hosted Clojure→tree compiler + real EdDSA/ES256/RS256); closed ~65+ exploits (30-step exponential RAM bombs, Sybil coups, taint/voucher leaks); **live Rama caught engine crashes Lean cannot see**. | Left **4 slightly divergent overnight folders**, **12 unpatched Round-2 red-team catches** in one package, and **8 genuine product forks** awaiting your call before unifying one canonical kernel and building into `src-*`. |

---

## 4. Honest Confidence Assessment

| What You Want Confidence In | Level | Grounded Evidence (Why) |
|---|---|---|
| **Low-level Rama single-task gate mechanics** | **HIGH** | `M0` matched real `src-store` across **21,264,510** pairs (0 diffs); worker-kill proofs pass; two independent live 4-task Rama 1.6.0 V2 prototypes hit **15/15 `$rama-pitfalls` `READY-TO-CODE`**. |
| **Diagnosis of what is broken on `main`** | **VERY HIGH** | Every live vulnerability (Section 5) is concretely reproduced via Clojure replay, live Rama probe, or empirical timing benchmark. |
| **Two-Waist architecture & formal soundness** | **MEDIUM-HIGH** | **125,315 LOC** across 120 `.lean` files verified mechanically (`0 sorry`, `0 custom axioms`, `0 unsafe`, standard 3 axioms only), constructively realizing `W2.1–W2.8` + live Rama revocation/diff probes. **Discounted from High** until the 4 overnight folders are merged into one canonical kernel, the 12 Round-2 red-team catches are patched in, and the 8 forks are resolved. |
| **Confidence to deploy `main` & live inside today** | **LOW (BLOCKED)** | **Zero** Dec 10–12 fixes are in `src-*`. Deploying `f12eebfb` hits `:base`/`:limits` lockout, live `A5` loan coup, 47s `BigDecimal` DoS, `A3`/`A4`/`A4-bis` live push leaks, `:herself` takeover, `Auth` `:all-after` hijack, and unauthenticated Rama depots — plus `src-runtime` has no deploy config and no signed-in browser UI for sending acts. |
| **Formal-to-Code Refinement Guarantee** | **NOT STARTED (for V2)** | The differential harness ([compare/](file:///mnt/data/projects/Softland/proofs/compare/)) proves correspondence ONLY between *broken* `M0` and current `src-store`. Once Waist 1 + Day-1 Waist 2 are built into `src-*`, a new paired Lean-vs-Clojure harness must tie production code to the unified V2 kernel. |

> [!NOTE]
> **Hard Limits of Formal Verification:** Lean guarantees multi-step algebraic consistency across all reachable states of the modeled machine (catching ~95 real bugs prose review missed). It does **not** prove prose-to-math fidelity (only blind read-backs + your review of the Laws List do), multi-node JVM failover timing (only live cluster tests do), or **external agent out-of-band exfiltration** (an external agent reading private data in Session 1 and leaking it in Session 2 is physically outside any core's taint boundary).

---

## 5. Concrete Outcomes Mapped by Architectural Area

Status tags: **`LANDED (main)`** = in `src-*` at `f12eebfb` · **`OPEN BUG (main)`** = verified live on `main` right now · **`PROVED / PROTOTYPED`** = proved in Lean 4 and/or live Rama 1.6.0 sandbox in `proofs/` only · **`OPEN FORK`** = waiting on your call.

### 5.1 Act Envelope, Stored Keys, Decision Rows & Serialization
*Area: [act.clj](file:///mnt/data/projects/Softland/src-store/softland/store/act.clj), [declaration.clj](file:///mnt/data/projects/Softland/src-store/softland/store/door/declaration.clj), [digest.clj](file:///mnt/data/projects/Softland/src-store/softland/store/door/digest.clj), [rows.clj](file:///mnt/data/projects/Softland/src-store/softland/store/record/rows.clj)*

- **`LANDED (main)`** Act envelope remains **6 top-level parts** (`:version :who :lane :permission :based-on :facts`). Added **6th store key** `:softland.store/limits` (floor / default / ceiling tiers).
- **`LANDED (main)`** Input & sizing hygiene: ID keywords `< U+D800` (fixes RocksDB UTF-8 vs. Java UTF-16 range mismatch); unpaired UTF-16 surrogates rejected everywhere; iterative heap-stack walks (`max-depth 256`); `:number-or-keyword-too-long` (`65,536` chars); decimal weight rule restoring **32 MiB** `max-kept-weight` (`:too-heavy-to-keep` guarantees every accepted act is kept whole).
- **`OPEN BUG (main)`** **47–95s single-threaded Rama task stall** via `BigDecimal.stripTrailingZeros` running pre-standing (`893 ms` for a single 65k-zero decimal) plus `36r` radix `BigInteger` stalls (`65 ms`). *(Fixed in prototypes: `O(1)` pre-reader scanner drops 47s → `0.01 ms`, or drop `BigDecimal` from evaluator literals.)*
- **`OPEN BUG (main)`** Limits floor `{:facts 1}` allows bricking atomic 2-fact owner handovers; exact-act digest omits `:act-id`; `Refused` receipts leak lane-global `:stamp`; Rama depots verify zero signatures; legacy `src-server/` is broken on `main` (still attaches removed `:session`).
- **`PROVED / PROTOTYPED` — Proposed New Envelope & Decision-Row KV Pairs (NOT in `src-*` yet):**
  - **Judged decision rows (`answers` & `line` PStates):** add `rule-digest` (splitting lane data-rule digest vs. evaluator code edition) and `base-point` (causal map keyed by `:base/:policy` part-seq — *not* raw `:base` stamp, which leaks private admissions). Requires a 4-table Rama schema migration (**`OPEN FORK 1`**).
  - **Fact values:** 3-state `Value | Hide | Inherit` replacing absorbing `[:nothing-here]` retract rows.
  - **Act envelope additions under Waist 1:**
    - Cryptographic signature / public-key binding under hostile-`:base` model (explicitly reverses Nov 19's no-signature decision — **`OPEN FORK 7`**).
    - Optional `part` audience selector inside a lane (**`OPEN FORK 3`**).
    - Stamp-free `S33` refusal receipts (no leaked lane `:stamp`, still raisable by sender).
    - Reactive causality fields (`waking-act` cause pointer, `taint` label, cascade budget/token — **`OPEN FORK 6`** / **`OPEN FORK 8`**).
    - Operator-sealed boundary facts (clocks, auth proofs, external fetches) distinguished from user-vouched uploads + salted `artifact-digest`.

### 5.2 Permissions Model, Delegation & Governance
*Area: [decision.clj](file:///mnt/data/projects/Softland/src-store/softland/store/gate/decision.clj), [chain.clj](file:///mnt/data/projects/Softland/src-store/softland/store/gate/chain.clj), [first_act.clj](file:///mnt/data/projects/Softland/src-store/softland/store/gate/first_act.clj)*

- **`LANDED (main)`** 32-permission per-holder cap; standing checked *before* reading lane limits; `:limits` writes restricted to `:who :system` (3rd permissionless exception).
- **`OPEN BUG (main)` — 7 Verified Permission/Governance Flaws (reproduced on real Clojure gate):**
  1. **`:base` & `:limits` governance freeze (`Probe 1`):** `:system` is sole owner of `:base` and sole writer of `:limits`, with zero post-setup wire path. Ending the first person's perm locks `:base` forever because keep-an-owner counts `:system`.
  2. **Live `A5` upward-ending loan:** Owner check omits verifying that the acting permission is not lent — an agent lent `:owner` can end its own lender when `>= 2` owners exist.
  3. **Unilateral co-owner theft & `:system` bricking (`S73`):** 1 co-owner can end another co-owner alone or hand a lane to `:system` and end herself in 1 act.
  4. **`:anyone` `:see` 32-slot victim DoS & all-task bloat (`Probe 2`):** Any stranger under `:anyone` `{:see true}` can lend 32 unsolicited `:see` perms to any `:agent` (bricking its 32-slot cap) and write unbounded `[:exact-act]` rows replicated to every task.
  5. **Mid-chain permission tombstone orphans (`Probe 5B`):** Ending middle loan `P1` erases its parent link, permanently blocking ancestor `P0` from cleaning up fallen grandchild `P2` (which still occupies a holder slot).
  6. **`:run.<session>` confused deputy & orphaned grants (`Probe 3`):** A run with empty `:give` can still lend `:write :all` to an attacker agent, and `run end` closes only `Auth`, leaving `Store` grants alive forever.
  7. **Unremovable "planted writer":** A writer *given* (not lent) by a later-removed maintainer stays live forever.
- **`PROVED / PROTOTYPED` — Settled Gate-A Rules (`D2/D3`) + V2 Governance Design:**
  - Retire magic `:system` post-genesis; split its 5 conflated jobs (`A2`).
  - **Strict `A5`:** Loans strictly narrow, forbid `:owner`/`:release`, preserve immutable `:was-lent-from` parent links on tombstones, and enforce operable-owner + orthogonal delegation scopes.
  - **Fixed Governance Path (`W1-4`, `W1-5`):** Native Floor `k`-of-`n` quorum on distinct keyed owner principals gating birth, add/remove owner, threshold change, group-epoch sync, and lane close inside reserved `>= 8`-fact governance room — strictly off user validators so broken validators can never lock out repair. Blocks 2-act Sybil owner-stuffing and 2-of-5 minority coups.
  - **Proved Mathematical Impossibility:** Proved that unconditional Floor `S73` makes rescuing a 2-owner lane when 1 partner vanishes mathematically impossible via `:base` data → surfaces **`OPEN FORK 2`** (opt-in Waist-1 time-locked inactivity hatch vs. accepting deadlock; plus whether `2-of-5` survivor fallback may relax `2k > nOrig`).

### 5.3 Read Path, Privacy Slices, Live Pushes & Overlays
*Area: [read_path.clj](file:///mnt/data/projects/Softland/src-store/softland/store/read_path.clj), [lanes.clj](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/lanes.clj), [answer.clj](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/answer.clj), [module/walk.clj](file:///mnt/data/projects/Softland/src-store/softland/store/module/walk.clj)*

- **`LANDED (main)`** Separate 32-perm counting per holder run; `pstate.proxy.limit = 20,000` (`18,000` read-path cap); explicit `:lanes` capped at 65 while `:from-lane` follows `:builds-on` up to 1,024.
- **`OPEN BUG (main)`:**
  - **Live-push secret leaks (`Probe 4`):** `A3` (deleted-permission `NONE>` ABA skew), `A4` (independent fact vs. permission proxies let a post-revoke secret arrive before revocation), `A4-bis` (shared JVM watch pool leaks a pre-grant retracted secret to a newly granted reader).
  - **Existence & CAS oracles:** `:replaces` CAS checked before `:see`/`:write`; deterministic UUIDv8 permission lifecycle leaked pre-holder-check; `:not-made` vs `:may-not-see` leak; lane-wide value index leaks hidden entities into `:points-at`; unmade lane squatting.
  - **Overlay gaps (`Probe 5`):** Retracting writes absorbing `[:nothing-here]` (cannot un-override back to `:base`); `:builds-on` expands **1 hop only**; `:points-at` misses unmarked nearer-lane writes.
- **`PROVED / PROTOTYPED`:**
  - **Zero-leak live push barrier:** Permanent tombstones + monotonic `perm-epoch`/`rev-seq` stamped on rows + 8-byte per-connection proxy gate + 3rd proxy on `:base/:policy` — verified **0 leaked bytes across 200 concurrent Rama 1.6.0 `Revoke+Write` races** (vs. trial-1 failure on naive proxies).
  - **Destination-part validator rule (`W1-6`):** Because a validator is also a view, its clearance must bind **every reader of the destination part** (not just the sender), and index folds must be strictly **per-part** (merging public + private into one index row creates negative-channel deletion leaks).
  - **Overlays (`W2-2`):** `K`-deep cycle-cut overlays with diamond-safe C3 / per-path ancestor checks (fixing a false-cycle bug on acyclic diamonds caught by red-team) + 3-state `Value | Hide | Inherit`.
  - **Late-joiner contradiction (`OPEN FORK 3` & `OPEN FORK 4`):** Per-reader join-time watermarks mathematically contradict shared `W2.7` materialized indexes and create non-contiguous re-grant gaps — forcing a clean choice between uniform whole-part `[0..now]` visibility (start a new epoch part to hide history) vs. per-reader windows (no shared index).

### 5.4 Waist 1 — Compiled Redeployment Core (ALL `PROVED / PROTOTYPED`, Zero Code on `main`)
*Defined by repaired `W1-1..W1-10`; prototyped in [swarm-8e06cbae](file:///mnt/data/projects/Softland/proofs/gemini/swarm-8e06cbae/00-WAIST-1-AND-WAIST-2-V2.md), [swarm-c5f298c0](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/00-WAIST-1-AND-WAIST-2-V2.md), [waist-overnight](file:///mnt/data/projects/Softland/proofs/gemini/waist-overnight/00-MORNING-FOR-SID.md)*

- **Exact scope:** Compiled Clojure + Rama enforces only hostile-case safety (`W1-1..W1-10`), Fixed Governance Path, physical I/O & sibling seams ("black-hole data" crossing into truth via immutable witnesses), and a tiny deterministic metered tree evaluator.
- **5 High-Impact Structural Catches From Formalization & Cold Audits:**
  1. **Dual `(Steps, Bytes/RAM)` metering is mandatory (`W1-7`):** Lean universally proved step-only metering allows a pure 15-op `x = pair(x, x)` or BigNat squaring AST to allocate `2^k` memory (`134 MB` in 30 steps). Requires limb-sized byte budgets + per-act aggregate fold budget + opaque `deftype` (not forgeable `defrecord`) closures/vouchers.
  2. **Live-rule edition freeze correction (`W1-7`):** Recorded verdicts free *past history*, **NOT** actively running stored rules/validators. Changing an AST op's semantics or cost in Edition 2 silently breaks live pinned rules — so shipped AST editions stay stable forever (making **`OPEN FORK 5`** high-stakes).
  3. **Outbound I/O & Secret Custody Seam (`W1-3`):** Missing in V1 (PDF/URL ingestors and email/OAuth sign-in failed the Build-Side test). Solved via committed-intent outbox + external `NetIntentWorker` / `OffTurnComputeWorker` returning operator-sealed acts + `VaultedCredRef` secret custody (never firing side effects inline on retryable Rama topologies).
  4. **Taint & Egress Boundary (`W1-8`):** Outbound network egress counts as receiver clearance `∅` (blocking private-part HTTP exfiltration); humans are never tainted (they authorize `:release`); external agent sessions are explicitly documented outside core taint enforcement.
  5. **4-Bin Placement Razor gap:** Testing only *"what if `:base` is hostile?"* correctly places *guarding* code, but misclassifies *capability-giving* primitives (GPU, parsers, clocks) and needs an explicit 3rd stratum (*"still code until it can become data"*).

### 5.5 Waist 2 — Day-1 `:base` Shared Ground in Mutable Data (ALL `PROVED / PROTOTYPED`)
*Defined by `W2-1..W2-8` — constructively verified by compiling all 8 Day-1 capabilities as concrete AST bundles inside Waist 1's 15/16-node evaluator:*

- **`W2.1` Queryable Self-Knowledge:** Cold callers inspect existing `X -> Y` tools, overrides/hides/inherits, channel drift, and Waist 1's primitive manifest within read clearance.
- **`W2.2` `K`-Deep Overlays:** Named release channels (`:head`, `:stable`), diamond-safe cycle cutting with diagnostics, 3-state un-override.
- **`W2.3` `:base` Clojure Compiler & Promotion:** Executed a real **499-node self-hosted Clojure→tree compiler** inside `Eval15` (`1,445` steps); promotions atomically re-anchor transitive deps, strip nested `#softland/voucher`s (incl. inside `quote`), and salt private digests (`H(salt || H(clean))`).
- **`W2.4` Extensible Sign-In Verifiers & `2k > n`:** Executed real **EdDSA, ES256 (Passkey), and RS256 (OIDC) JWT verification** inside the 15-node evaluator; revoking a verifier immediately kills its minted sessions without locking out personal core keys; personal login hashes `:base` verifier code directly to prevent digest spoofing.
- **`W2.5` `$K$-Hop` Asks & Falsifiable 3-Bucket Triage:** Refusals/needs escalate cleanly into Bucket 1 (existing recipe), Bucket 2 (buildable in Softland), or Bucket 3 ("needs code" — falsifiable by any builder with a pure Waist-2 bundle, auto-wakes on deploy).
- **`W2.6` Reactive Multi-Agent Watches:** Proved global 64-turn `:base` pools let griefers starve 137+/200 honest followers and rolling refills break quiescence → 3 competing proved mechanisms (**`OPEN FORK 6`**).
- **`W2.7` Zero-Cache Live Materialized Indexes:** Pure data-defined folds write to universal subindexed Rama tables streaming associative `O(1)` diffs to screen; faulting/over-budget folds mark **only that index stale** and never refuse writes.
- **`W2.8` Vouchers Inside Values & Forkable Outside Runs:** Single-use/time-leased vouchers spent locally on target resource lines + clearance-labeled sealed observations forkable offline in draft lanes.

### 5.6 Store & Rama 1.6.0 Engine Mechanics
*Area: [module.clj](file:///mnt/data/projects/Softland/src-store/softland/store/module.clj), [microbatch_gate.clj](file:///mnt/data/projects/Softland/src-store/softland/store/module/microbatch_gate.clj), [streaming_gate.clj](file:///mnt/data/projects/Softland/src-store/softland/store/module/streaming_gate.clj)*

- **`PROVED / PROTOTYPED` — Live 4-Task Rama 1.6.0 Engine Catches (Invisible to Lean):**
  1. **Bare `{:subindex? true}` proxy crash:** Reading/proxying a bare subindexed map crashes wire serialization with `Serializer not defined for RocksDBWrapper`. Fix verified live: terminate every subindexed read/proxy with `sorted-map-range` / `sorted-map-range-from`.
  2. **Partition alignment & key hygiene:** Natural outer lane partition key + subindexed inner map (zero `{:pkey}` overrides — `{:pkey}` mistakes silently missed 9/12 reads across 4 tasks; flat composite keys save 1 RocksDB seek); zero `byte[]` inside watched PStates (1 Hz resync bug); zero `sorted-map-by` closures in PStates; prefix-free `< U+D800` order-preserving keys.
  3. **`:base` `|all` replication:** Today `microbatch_gate` broadcasts *all* `:base` facts (unbounded $N\times$ amplification once shared ground lives in `:base`) while omitting `:base`'s last stamp. Fix verified live: **part-selective `|all`** replicating only `:base/:policy` + fail-closed `:base-point-not-yet-replicated` during Rama's up-to-3.4s cross-task commit skew (never forging `max(task_p, witness_p)`).
  4. **Rebuild-depot split-brain & raw two-depot replay:** Inline appends to a rebuild depot inside a stream topology repeat/diverge on retry (`Taken` vs `Refused` for one `act-id`). Meanwhile, reading colocated `:base` policy inside a streaming gate breaks deterministic raw-depot replay (`run_again_proof`) → forces **`OPEN FORK 1`**.
- **`OPEN BUG (main)`:** Dual-gate conflicting answers for one `act-id` (`B7a`, fixed in V2 via single authoritative `homeLog`); default `18 MiB` `:act-bytes` takes `820–1,365 ms` on streaming gate (8–14× over 100 ms target); rules-edition marking still unbuilt.

### 5.7 Auth, Identity, Wire & Runtime Seam
*Area: [src-auth/](file:///mnt/data/projects/Softland/src-auth/README.md), [seam.clj](file:///mnt/data/projects/Softland/src-runtime/softland/runtime/seam.clj), [sign_in.clj](file:///mnt/data/projects/Softland/src-runtime/softland/runtime/sign_in.clj), [src-wire/](file:///mnt/data/projects/Softland/src-wire/README.md)*

- **`LANDED (main)`** `src-wire` max frame ~28.5 MiB, outside-string token scanner, unpaired surrogate rejection; `:make-lane` and `lane new --limits` (agent-only today — human owners still cannot set or change lane limits).
- **`OPEN BUG (main)`** `:herself` 1-char email typo root takeover (`B1`); `Auth` 5-hop `:all-after` retry silently re-linking an unlinked email to another person (`B2a`); unbounded `$$invite-ops`/`$$enter-ops` (`B2b`); no-op `ration` stub & volatile per-JVM rate limits; no `src-runtime` deploy config; Google sign-in untested live; no signed-in browser UI for sending acts.
- **`OPEN FORK 7` & `OPEN FORK 8`:** Hostile-`:base` identity requires self-held keys, which strands fresh-device email login and reverses Nov 19's no-signature rule; naive per-person email encryption breaks `O(1)` login lookup → reframed as an **Erasable Identity Vault Sibling Seam** (never read by gates/folds). Day-1 `:base` sign-in posture (`Invite-only` vs `Open`) also remains open.

### 5.8 Client / Electric v3 / WebGPU Seam
*Area: [src/app/client/README.md](file:///mnt/data/projects/Softland/src/app/client/README.md)*

- **`PROVED / PROTOTYPED`:** Caught that `e/diff-by` degrades `O(1)` keyed Rama diffs into `O(N)` rescans and naive drop-older `m/relieve` corrupts incremental diffs; verified associative `m/relieve` merging `KeyDiff`/`KeyRemoveDiff` directly into `incseq`/WebGPU handles (`O(1)` on 500-entity scene). Real Electric v3 + Shadow-CLJS + WebGPU browser binding/teardown remains unprobed.

---

## 6. Exact Current Bottleneck: The 8 Open Forks & Path to Deploy

Deciding these **8 Forks** (alongside confirming the repaired 18 Product Laws `W1-1..W1-10` + `W2-1..W2-8` drafted in `304934cf` step 769) **supersedes the 13 items of [Packet B](file:///mnt/data/projects/Softland/proofs/pages/packets/B.md)**:

| Fork | Area | The Actual Choice | What Concretely Changes |
|---|---|---|---|
| **`[FORK 1]`** | Store / Envelope | **Pre-depot door-stamped `base-point`** vs. **Gate-stamped `base-point`** | Door-stamping preserves deterministic raw two-depot replay (`run_again_proof`); gate-stamping retires raw-depot replay and rebuilds from durable judged `$$line` PStates. |
| **`[FORK 2]`** | Permissions / Floor | **2-owner vanished-partner rescue**: opt-in Waist-1 time-locked inactivity hatch vs. strict Floor `S73` deadlock | Proved mathematically that `:base` data cannot solve `n=2` disappearance under unconditional `S73`. (Also decide if `2-of-5` survivor fallback may relax `2k > nOrig`.) |
| **`[FORK 3]`** | Store / Privacy | **One `lane` with named `parts`** vs. **Separate lanes per audience** | Named `parts` give atomic cross-audience transactions & single-task locality; separate lanes keep the lane model simpler but complicate cross-audience atomicity. |
| **`[FORK 4]`** | Read Path / Indexes | **Late-joiner visibility**: uniform whole-part `[0..now]` vs. per-reader join-time windows | Uniform whole-part enables shared `W2.7` materialized indexes (hide history via a new epoch part); per-reader windows break shared indexes and create re-grant gaps. |
| **`[FORK 5]`** | Waist 1 Evaluator | **Stored core tree op set**: `15+1` (sub-byte-capped `extraEval`) vs. `16` (`foldNat` + `runCode`) vs. `15` De Bruijn | Shipped edition semantics stay stable forever for live stored rules; choice sets the permanent primitive floor compiled to by `:base`'s Clojure compiler. |
| **`[FORK 6]`** | Cascades / Watches | **Cascade quiescence**: per-subscriber watch quotas vs. Waist-1 `WakeToken` dispatcher vs. Two-Tier (`Team` + subscriber-funded `hop <= 8`) | How to stop infinite fan-out without a global 64-turn `:base` cap that lets griefers starve honest watchers (plus how `>1`-turn off-turn compute verifies results). |
| **`[FORK 7]`** | Auth / Envelope | **Identity & Erasure**: mandatory self-held cryptographic keys vs. Erasable Identity Vault Sibling Seam + optional self-held key | Hostile-`:base` zero-trust vs. fresh-device email login recovery + `O(1)` OAuth lookup + GDPR-clean email erasure (and explicitly reversing or keeping Nov 19's no-signature act rule). |
| **`[FORK 8]`** | Waist 2 `:base` | **Day-1 `:base` defaults**: `Invite-only` vs. `Open` sign-in (if `Open`, Sybil bounds), plus causal sibling writes default | Sets Day-1 posture on `:base` (changeable later as data, unlike Forks 1–7). |

### The 4 Concrete Steps From Here to "Confidence to Deploy & Work Inside"
1. **Land & lock the canonical Laws Sheet + 8 Forks** (write the repaired `00-PRODUCT-LAWS.md`, answer Forks 1–8, and explicitly retire conflicting Slice-1 store decisions).
2. **Consolidate into one canonical V2 Lean kernel + spec** (merge the 4 overnight folders, fold in the **12 unpatched Round-2 red-team catches** in [RED-TEAM-REPORT.md](file:///mnt/data/projects/Softland/proofs/gemini/waist-overnight/02-lean/redteam/RED-TEAM-REPORT.md), and wire `MeteredEvaluator` directly inside `Core`).
3. **Build Waist 1 + Day-1 Waist 2 + Auth/Runtime fixes into `src-*`** (closing all 13 live bugs on `main`, adding the outbound intent worker seam, `src-runtime` deployment config, and minimal browser act surface).
4. **Close the Refinement & Production-Scale Gap:** Build a **paired Lean-vs-Clojure differential harness** for the new `src-*` (like `compare/` was for `M0`) and run the **4 unprobed production-scale checks**: (a) multi-node Rama worker-kill / leader failover under `:base` 3.4s commit skew, (b) `>10^6`-row chunked index backfill pacing, (c) real Electric v3 + Shadow-CLJS + WebGPU browser binding, and (d) live outbound OAuth/ingestor worker.

---

## 7. Clean File Index (Where Things Actually Live)

| Purpose | Authoritative Files |
|---|---|
| **Live Production Codebase (Baseline `f12eebfb`)** | [MODEL.md](file:///mnt/data/projects/Softland/src-store/MODEL.md) · [src-store/README.md](file:///mnt/data/projects/Softland/src-store/README.md) · [OPEN-FOR-SID.md](file:///mnt/data/projects/Softland/src/proposal/OPEN-FOR-SID.md) · [OPEN-QUESTIONS-rama.md](file:///mnt/data/projects/Softland/src-store/OPEN-QUESTIONS-rama.md) |
| **Master Synthesis & Overnight Fold (Latest Frontier)** | [.fold-ledger.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/.fold-ledger.md) (all 6 cold runs folded) · [00-SOFTLAND-ROAD-READ.html](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-SOFTLAND-ROAD-READ.html) · [00-WAIST-1-AND-WAIST-2.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md) *(stale v1; repaired 18-law + 8-fork list is in `304934cf` step 769)* |
| **Live `main` Audit (Bug Catalog)** | [06-repo-diff.md](file:///mnt/data/projects/Softland/proofs/gemini/06-repo-diff.md) · [swarm-304934cf/06-repo-diff.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/06-repo-diff.md) · [decimal-weight RESULTS.txt](file:///mnt/data/projects/research/softland/decimal-weight-2026-12-08/RESULTS.txt) |
| **Overnight V2 Packs (Unconsolidated — Lean + Live Rama 1.6.0)** | [swarm-c5f298c0/00-MORNING-BRIEF-FOR-SID.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/00-MORNING-BRIEF-FOR-SID.md) & [REPORT.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe/REPORT.md) · [swarm-8e06cbae/00-MORNING-BRIEF-FOR-SID.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-8e06cbae/00-MORNING-BRIEF-FOR-SID.md) & [RAMA-ELECTRIC-VERDICT.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-8e06cbae/proto/RAMA-ELECTRIC-VERDICT.md) · [waist-overnight/00-MORNING-FOR-SID.md](file:///mnt/data/projects/Softland/proofs/gemini/waist-overnight/00-MORNING-FOR-SID.md) & [RED-TEAM-REPORT.md](file:///mnt/data/projects/Softland/proofs/gemini/waist-overnight/02-lean/redteam/RED-TEAM-REPORT.md) |
| **Committed `M0` / `M1` Track (`main` local commits)** | [WORK.md](file:///mnt/data/projects/Softland/proofs/WORK.md) · [m0.md](file:///mnt/data/projects/Softland/proofs/pages/m0.md) (21.26M differential pairs) · [m1.md](file:///mnt/data/projects/Softland/proofs/pages/m1.md) · [A-answers.md](file:///mnt/data/projects/Softland/proofs/pages/packets/A-answers.md) (Sid's Gate-A rulings) · [B.md](file:///mnt/data/projects/Softland/proofs/pages/packets/B.md) *(superseded if Two-Waist adopted)* |
| **Stripped Code-Only Export & Ask-Desk Proofs** | `/mnt/data/projects/soft-land/pure/` (doc/comment-stripping build pipeline) · `/mnt/data/projects/soft-land/softland/proofs/` *(untracked Dec 10 track containing `Ground/Desk/` & `Ground/Form/`)* |
| **Thinking Spine Sources** | [sids-notes-2026-12-10.md](file:///mnt/data/projects/Softland/proofs/pages/sids-notes-2026-12-10.md) · [01-SEED-PROSE.md](file:///mnt/data/projects/Softland/proofs/gemini/01-SEED-PROSE.md) · [SID.md](file:///mnt/data/projects/recall/persona/SID.md) |
