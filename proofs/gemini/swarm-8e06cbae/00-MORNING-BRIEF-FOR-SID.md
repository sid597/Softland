# Morning Brief for Sid — Softland Waist 1 & Waist 2 (V2)

**Read time: ~3 minutes.** Zero files in `src/`, `src-store/`, `src-runtime/`, or `src/proposal/` were touched, and **none of your calls were settled for you**. Reply with the 20-second template at the bottom to approve or turn anything before we copy V2 into `src/proposal/` and start building.

- **Standalone V2 spec:** [00-WAIST-1-AND-WAIST-2-V2.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-8e06cbae/00-WAIST-1-AND-WAIST-2-V2.md)
- **Full V1 -> V2 delta, `design-pitfalls` review, & proof/probe index:** [01-DELTA-AND-AUDIT-TRACE.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-8e06cbae/01-DELTA-AND-AUDIT-TRACE.md)

---

## 1. How It Actually Works: One Box & Your "Import a PDF" Walkthrough

Softland splits cleanly into **two waists**:
- **Waist 1 (compiled Clojure + Rama):** stays tiny and rarely redeploys; enforces only what must still hold if every person and piece of data in `:base` is hostile or broken.
- **Waist 2 (`:base` mutable data + pure code-as-data, shipping Day 1):** holds sign-in verifiers, compilers, tools, guides, ask/triage loops, live indexes, and defaults so almost everything evolves inside Softland without a Clojure deploy.

```text
  People & Groups (K hops deep: Sid -> Group -> Library -> :base)
   • Each lane owns named parts (e.g. private drafts, shared exports, write-only inbox)
   • Local overrides can set a Value, Hide upstream, or Inherit (un-override back to :base)
          │ asks + one-use reply vouchers            ▲ live diffs + "watch this state"
          ▼                                          │
  WAIST 2 · Shared Ground (:base Mutable Data — Ships Day 1, Zero Clojure Redeploys)
   • Self-knowledge catalog · K-deep channels & cycle cut · Off-turn Clojure->Tree compiler
   • Sign-in verifiers & majority defaults · 3-bucket triage · Live discourse-graph indexes
          │ runs under metered tree rules            ▲ read-only list of core primitives
          ▼                                          │
  ══════ WAIST 1 · Redeployment Core (Compiled Clojure + Rama) ══════
   • Recorded verdicts · Small 15-node metered evaluator · Native multi-owner quorum
   • Per-part visibility & leak-safe live Rama -> Electric/WebGPU streaming (no cache)
   • Bounded automated agent wakeups · Explicit data-release gate · External I/O seals
```

**One concrete walkthrough from your seat — *"I want to import a PDF"* ([01-SEED-PROSE.md](file:///mnt/data/projects/Softland/proofs/gemini/01-SEED-PROSE.md#L56-L85)):**

1. **You sign in & ask what exists:** You sign in using `:base`'s login verifier (Waist 2 data), bound only to your own personal lane so `:base` maintainers can never impersonate you (enforced by Waist 1). Your agent asks `:base`'s self-knowledge view what tools and core primitives exist — seeing *"byte ingestion exists, no PDF importer yet."*
2. **You send an ask down to `:base`'s inbox:** Your agent posts *"I want to import a PDF — reuse or build on what?"* into `:base`'s inbox (a normal part where outsiders can write without seeing other people's asks — Waist 1) along with a single-use reply voucher so `:base` can answer straight back.
3. **`:base` replies in one of 3 auditable buckets (Waist 2 data, checked by Waist 1):** Bucket 1 (*reuse this visible tool/guide*), Bucket 2 (*buildable inside Softland — start from these byte tools, and "watch this state" when `:base` adds it*), or Bucket 3 (*genuinely needs new Clojure — naming a missing core primitive not in Waist 1's list*). Any watching builder can falsify a lazy Bucket-3 claim by posting a pure Softland solution, and deploying a real new Clojure primitive auto-wakes blocked asks.
4. **You don't wait — you draft & test privately:** You write a PDF importer in Clojure, `:base`'s compiler turns it off-turn into Waist 1's tiny 15-node tree, you override `:pdf-import` in your private part, and test deterministically against a forked copy of sealed PDF bytes (zero live network calls, zero leaks out of your private part — Waist 1).
5. **Promote, un-override, & stream live:** `:base`'s owners approve your exact content hash (Waist 1 strips any stray vouchers and copies needed dependencies into `:base` so `:base` stays whole even if your draft stays private). You reset your local slot back to **Inherit**, watching agents wake up under a strict finite reaction budget, and live discourse-graph index updates stream straight from Rama into Electric/WebGPU with zero middle-tier cache.

---

## 2. Seven Real Bugs We Caught in V1 Overnight (and Fixed in V2)

1. **Rama retry contradiction:** V1 said we could log judged decisions to a second "rebuild depot" and deduplicate by act ID. In Rama, stream depot appends don't roll back when an event fails — so if `:base` policy changes before a retry, the exact same act ID can land twice with *opposite* verdicts (`Taken` and `Refused`). **V2 fix:** Each lane's durable judged history table (committed atomically alongside its facts and live indexes) is rebuild truth — no rebuild depot at all. `:base` replicates its active cluster policy to every task (honestly noting Rama's brief task-by-task microbatch commit window).
2. **One owner could hijack a 2-owner lane in 2 moves (plus a hidden `2`-owner lock-in trap):** V1 only blocked 1 owner alone from closing or handing away a multi-owner lane — so on `{Alice, Bob}`, Alice alone could remove Bob in Act 1, then close or hand away the lane alone in Act 2! V1 also contradicted itself by banning `:base` code from governance while putting majority thresholds in `:base`. **V2 fix:** With 2+ owners, 1 owner alone cannot close, hand away, **or remove/reduce another owner**; ownership counts **distinct owner people** (not raw keys), every change keeps quorum satisfiable (`k <= n`, never leaving a deadlocked `3`-of-`2` lane), group owners require authenticated monotonic epochs, and the `k`-of-`n` check runs natively in Waist 1 (`:base` only provides the default `k`). *(This uncovered a real mathematical tension for 2-owner lanes when one owner vanishes forever — see **Call 4**.)*
3. **Revoking a hacked `:base` login method left existing sessions alive across other lanes:** **V2 fix:** Cross-lane login tokens carry a short-lived signed proof naming which `:base` verifier hash `D` minted them. Revoking `D` in `:base`'s policy kills those sessions across every lane immediately, while your personal hardware/recovery keys stay completely untouched.
4. **Private `:base` invite counts leaked to everyone + merging two deployments deadlocked:** Counting every `:base` write in one global policy number leaked how many private 1-use invites were redeemed, and a single integer couldn't merge two independent Softland deployments. **V2 fix:** Lane and `:base` IDs are deployment-qualified, external seals name which operator signed them, and the cluster policy counter tracks **only** `:base`'s policy part (never its invite-admission part), advancing cleanly across merged deployments.
5. **Two contradictory read rules + live-push leaks after permission removal:** V1 tried to promise both *"everyone with read access sees the same thing"* AND *"a new reader only sees history from when she joined"* — which contradict each other and break shared indexes and shared live proxies. We also caught a subtle leak where returning a part's sequence number to a write-only inbox sender revealed how many other people had written there! **V2 fix:** Everyone with read access to a part sees the same history (to hide older history from a new joiner, start a new part or epoch — **Call 3**); an inbox is just a normal part with write-without-read; refused acts never leave numbering gaps; sequence numbers are hidden from callers without read access; and every live subscription checks a monotonic permission version so an out-of-order Rama update arriving after access is revoked can never leak.
6. **Runaway agent storms & infinite loops:** Without one central budget splitter, 10 agents watching the same write could each claim `B - 1` turns and blow up exponentially (`> 10^8` acts); and letting a time-based rate window refill reaction budgets turned two mutually watching agents into an infinite loop. **V2 fix:** One Waist-1 dispatcher splits `parent_budget - 1` across registered watchers into single-use reaction tokens (unregistered watchers get `0` — read-only, cannot trigger cascades); rolling rate windows only pace throughput and **never** mint new cascade budget.
7. **Un-gated outbound web requests + an `O(N)` login bug in Call 6a:** Outbound HTTP calls carrying private data now require an explicit data-release grant and vaulted API secrets (never readable by untrusted tools). High-speed 120fps streams, large binary stores, and erasable login vaults follow one clean **external-seam contract**: they never edit a lane directly (only write back signed/hashed witnesses), live streams cut immediately on permission revoke, and pure lane rebuilds never depend on reading erasable external data. *(This exposed why V1's Call 6a framing broke login lookup — see **Call 6a**.)*

---

## 3. Check 1: Confirm or Turn "What Must Never Be" (§2.2)

These 6 rules are the **only** laws Waist 1 enforces unconditionally in Clojure even if every person and datum in `:base` is hostile:

1. **No forged sender or unsealed outside fact:** Every act checks a verified personal key or short-lived signed session; every outside observation or clock tick carries an operator signature; no magic `:system` sender.
2. **No hidden cross-boundary peek or `:base` policy rollback:** Write rules never peek into another lane or another part without an explicit release; a lane's cluster-policy frontier never moves backward.
3. **No widened or upward-ending loan:** Lending rights (permissions, vouchers, release grants) can only narrow them, and nothing that is lent can ever be used to end what it was lent from.
4. **No dead-end governance or 1-owner multi-owner takeover:** Never leave 0 valid signers or an impossible quorum (like `3`-of-`2`), except a sole owner purposefully closing her own lane (never `:base`); with 2+ distinct owners, 1 owner alone cannot close, hand away, or remove/reduce another *(exact `2`-owner vanished-owner rule is your **Call 4**)*.
5. **No unbounded turn, runaway agent cascade, or rewriting past verdicts:** Every code turn halts within strict step, byte, and call-depth limits; every automated agent chain halts within its trigger's finite reaction budget `B`; new software editions never re-judge old recorded verdicts.
6. **No silent leak:** No view, write-rule answer, automated reaction, live external stream, or outbound network call may expose anything outside the receiver's read clearance without an explicit hash-pinned release.

---

## 4. Check 2: Your 7 Open Calls

*(**Calls 1–4, 6a, 6b, 7** set irreversible Waist-1 stored shapes, floor laws, product words, or retire past `"Decisions of …"` entries — **your calls alone**. **Call 5** only confirms mutable Day-1 `:base` defaults that owners can change live anytime.)*

1. **Call 1 · Metered Code-as-Data Evaluator & Judged History Tables as Rebuild Truth *(Waist 1)***
   - **Spectrum:** **(A)** Passive data store with no gate code (`main` today) · **(B · Pick)** Metered evaluator at the gate saving `(verdict, rule-hash, policy-point)` in each lane's durable judged history table as rebuild truth · **(C)** Frozen-forever VM/WASM preserving raw input-depot replay forever.
   - **What hangs on it:** **B** lets Softland run validators, converters, and live indexes as data and evolve the evaluator over years without freezing it, retiring *"13 Oct 2026"* raw two-depot rebuild. **C** freezes the language and costs forever; **A** keeps Softland unable to run data-defined rules at the gate.

2. **Call 2 · Stored Form of Code-as-Data *(Waist 1)***
   - **Spectrum:** **(A)** Raw bytecode/WASM · **(B · Pick)** Exact **15-node tagged tree** (index-based variables so identical functions hash the same, deterministic fold order, no `BigDecimal`, fast linear gate check, native JVM compilation matching exact tree costs) + `:base`'s off-turn Clojure compiler · **(C)** Clojure subset evaluated directly in Waist 1.
   - **What hangs on it:** **B** keeps Waist 1 tiny and content hashes clean, needing `:base`'s pretty-printer to inspect raw stored acts; **C** makes raw stored acts directly readable Clojure at a larger Waist-1 code footprint.

3. **Call 3 · Container Grain, Uniform Clearance, & Product Word *(Waist 1)***
   - **Spectrum:** **(A)** One fused lane = one reader group (`main`) · **(B · Pick)** One `lane` owning an **open map of named `part`s** (`{:private, :export, :inbox}` default; **uniform clearance per part** — hiding older history from a new joiner starts a new part/epoch) · **(C)** Per-reader join-time cutoffs inside one part · **(D)** Per-fact access rules.
   - **Product word check:** Keep **`lane` + `part`**, **`lane` + `scope`**, or another plain word? *(Keeping **`layer`** free for "a group of acts of any size".)*
   - **What hangs on it:** **B** lets every reader of a part share one materialized index and one live Rama proxy per bucket; **C** hides pre-join history inside the same part, **but** breaks shared per-part indexes and proxies.

4. **Call 4 · Multi-Owner Floor & the 2-Owner Vanished-Partner Tension *(Waist 1)***
   - **Proven surprise:** Lean proved **unconditional** Floor protection against 1-owner removal makes recovering from a permanently vanished co-owner **mathematically impossible for `n = 2` owners** via any `:base` rule.
   - **Spectrum:** **(A)** Unconditional Floor rule (`2`-owner lanes need a 3rd arbitrator or an offline recovery anchor) · **(B · Pick)** Floor rule **plus an opt-in Waist-1 time-locked inactivity escape hatch** (each lane sets its inactivity window to `∞` [strict A] or a finite wait `Δt` + public challenge window that **any single signed heartbeat** from the silent owner cancels) · **(C)** Drop multi-owner Floor protection (allow `1`-of-`n` co-owner lanes via Waist 1's `k`-of-`n` setting).
   - **What hangs on it:** **A** hard-locks 2-owner lanes with no escape hatch in Waist 1; **B** puts the time-locked challenge mechanism in Waist 1 so lanes can choose anywhere on `[finite wait ... ∞]`; **C** lets a single co-owner unilaterally close/remove on any lane configured with `k = 1`.
   - **Catch on B:** If a co-owner is unreachable longer than `Δt` (or the operator clock is forged), the other could take over — which is why strict lanes opt out with `inactivity-window = ∞`.

5. **Call 5 · Genesis `:base` Defaults *(Mutable Waist-2 Data — Not a Permanent Lock)***
   - **Spectrums + suggested Day-1 seeds (owners can flip any of these live without a Clojure deploy):**
     - *Multi-owner quorum:* `2-of-n` -> **majority `2k > n`** *(suggested Day-1 seed)* -> `supermajority` -> `unanimous`.
     - *Inactivity window (if Call 4 = B):* `[30d ... 90d ... 1y ... ∞]` *(suggested Day-1 seed: **`∞` opt-in**, or **`90d`**)*.
     - *Sign-in enrollment:* `Open` -> `Domain/Proof-gated` -> **`Invite-only`** *(suggested Day-1 seed for hosted alpha; **`Open`** for local/self-hosted)* -> `Steward-approved`.
   - **What hangs on it:** Only the initial `:base` genesis data values — nothing is frozen in Clojure.

6. **Call 6 · Email/OAuth Erasure (`6a`) & Concurrent Edits (`6b`) *(Waist 1 / External Seam)***
   - **`6a` · Unauthenticated Login Lookup vs. Per-Person Erasure (Reframed):** V1's *"one encryption key per person outside the line"* fails at login time: when Google returns `(issuer, subject)`, the server doesn't yet know *which* user's key to try without scanning all `N` users!
     - **Spectrum:** **(A · Pick)** **Erasable Identity Vault Seam** (an external table outside the untrimmed line maps `(issuer, subject) -> person` in `O(1)` at login and hard-deletes on unlink; the untrimmed line keeps only opaque witness IDs that pure rebuilds never look up) · **(B)** One cluster-wide secret HMAC key on the untrimmed line (`O(1)` lookup, no extra table, **cannot** erase one person without rotating for everyone) · **(C)** Separate `Auth` Rama module (`main`).
     - **What hangs on it:** **A** puts a small erasable identity-lookup seam outside the untrimmed line (line-only disaster recovery requires still-linked users to re-link OAuth once unless the vault is backed up alongside lines); **B** gives zero-vault line-only restores at the cost of no single-person erasure; **C** keeps `main`'s cross-module sync complexity.
   - **`6b` · Concurrent Edits:**
     - **Spectrum:** **(A)** Hard refusal when two edits touch the same place (`main`) · **(B · Pick)** Record what each writer had seen as preserved sibling branches by default + an optional strict compare-and-swap flag when a lock/counter needs it, leaving last-write-wins vs. conflict UI as mutable read-time data · **(C)** Silent last-write-wins overwrite.
     - **What hangs on it:** **B** lets offline/concurrent agents work without blocking or silently losing edits while keeping strict compare-and-swap available when requested.

7. **Call 7 · Scope of Approval (Superseded `main` Decisions)**
   - **What hangs on it:** Holding keeps everything strictly inside `proofs/gemini/`; saying yes copies V2 (with your turns above) into `src/proposal/waist-2026-12-12/README.md` as our build base and explicitly retires 7 Slice-1 decisions across [src-store/README.md](file:///mnt/data/projects/Softland/src-store/README.md) & [src-store/softland/store/README.md](file:///mnt/data/projects/Softland/src-store/softland/store/README.md) (*unauthenticated gate [8 Oct, `src-store/README.md:316` & 19 Nov, `store/README.md:261`], mandatory `:replaces` refusal [9 Oct], permanent retract shadow & 1-hop builds-on [11–12 Oct], raw two-depot rebuild [13 Oct], fused `:lane` [25 Nov], free borrower lending & `:run` party [26–28 Nov / 2 Dec], and `:system`-only `:limits` [8 Dec]*).

---

## 5. 20-Second Reply Template

```text
§2.2 Must-Nevers: confirm / change #__ to ___
Call 1 (metered evaluator + judged history rebuild): B (or A / C)
Call 2 (15-node tree + :base Clojure compiler): B (or A / C)
Call 3 (lane + named parts, uniform clearance, word): B, word = lane + part (or lane + scope)
Call 4 (2-owner vanished-partner escape hatch): B (or A / C)
Call 5 (mutable :base genesis seeds): quorum = majority, inactivity = inf (or 90d), enrollment = Invite-only (or Open)
Call 6a (email/OAuth lookup + erasure): A Erasable Identity Vault (or B / C)
Call 6b (concurrent sibling branches + optional strict swap): B (or A / C)
Call 7 (copy V2 to src/proposal/waist-2026-12-12/README.md): yes / hold
```

---

## 6. Compact Overnight Verification Receipt

- **Lean 4 (both waists — `0 sorry`, `0 axiom`, `0 partial`, `0 native_decide`):** `15` files, `10,776` lines, `365` theorems (`279` public + `86` private) — Waist-1 Floor safety (`5,981` lines, `172` theorems, incl. negative counterexamples) + all 8 Day-1 `:base` capabilities expressed and executed as concrete 15-node bundles (`4,795` lines, `193` theorems) with zero extra Clojure opcodes beyond 19 core primitives (lockstep proofing caught and added 3 missing primitives: `vec.get`, `vec.len`, `map.has`).
- **Executable Clojure & live 4-task Rama 1.6.0 IPC ([RAMA-ELECTRIC-VERDICT.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-8e06cbae/proto/RAMA-ELECTRIC-VERDICT.md)):** `20/20` evaluator checks, `7` tests / `108` assertions (`9` `test.check` generative runs incl. `3` broken-design red falsifications caught on trial 1), and `8/8` live Rama 1.6.0 IPC probes (`OVERALL: READY-TO-CODE`, including an empirical Rama 1.6.0 finding that reading/proxying a subindexed bucket requires a `sorted-map-range` terminator to avoid a wire-serialization crash on `RocksDBWrapper`). Full file:line cross-index in [01-DELTA-AND-AUDIT-TRACE.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-8e06cbae/01-DELTA-AND-AUDIT-TRACE.md).
