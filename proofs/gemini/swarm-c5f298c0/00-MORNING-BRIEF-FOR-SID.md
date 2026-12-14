# Morning Brief for Sid — Cold Check Breaks, Overnight Lean + Rama IPC Runs, & Your Open Calls

Nothing in `src*`, `src/proposal/`, `docs/`, or `.claude/memory/` was touched, and none of your decisions (`What Must Never Be` + Calls 1–7) were settled behind your back. Everything built and verified overnight lives isolated in [swarm-c5f298c0](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/):
- Standalone v2 base page (zero cryptic codenames): [00-WAIST-1-AND-WAIST-2-V2.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/00-WAIST-1-AND-WAIST-2-V2.md)
- Implementation-ready engineering contract: [05-derived-spec.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/05-derived-spec.md)
- Lean 4.36.0 proofs (`9,755` LOC across `Waist1`, `Waist2`, and cold `RedTeam` — `36/36` jobs, `0 sorry, 0 custom axioms`): [MANIFEST.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/04-lean/MANIFEST.md)
- Multi-task Rama 1.6.0 `InProcessCluster` + `test.check` prototype (`6,068` LOC, `35/35` probe groups green, `15/15` `$rama-pitfalls` PASS): [REPORT.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe/REPORT.md) & [08-redteam-audit.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/08-redteam-audit.md)

---

## 1 · What Ran Overnight (Repro Commands & Measured Numbers)

```bash
# 1. Lean 4.36.0 Side A (Waist1) + Side B (W2.1-W2.8) + RedTeam (36/36 jobs, 0 sorry, 0 custom axioms)
cd /mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/04-lean && lake build

# 2. Live 4-task / 2-worker Rama 1.6.0 InProcessCluster + 250-trial test.check suite (35/35 groups in ~24s)
cd /mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe && clojure -M:run
```

- **Cold Red-Team Loop Caught & Closed 20 Extra Implementation Exploits Before Sign-Off** ([08-redteam-audit.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/08-redteam-audit.md#L43-L74)): `6` in Lean `Waist1` (cross-part permission/loan widening, cross-part `.grantRelease`, non-owner detached sub-grants, local owner clearing foreign fork floors) and `14` in Clojure/Rama IPC (`36rZZZZ...` 40,000-char radix `BigInteger` reader bomb, `:holder-pub-b64` owner-key overwrite, wakeup `:source-public?` spoofing, custom-part & co-owner fork-floor laundering, `defrecord Closure` `map?` secret extraction, 64-bit `Long > 2^53` comparison precision loss, `sorted-map-by` comparator closures inside PStates, and composite top-level PState keys replaced with `100%` natural `*lkey` alignment and **zero** `{:pkey}` hacks across all 14 PStates).
- **Key Measured Numbers on 4-Task Rama 1.6.0 IPC ([REPORT.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe/REPORT.md#L66-L110)):**
  - `65,533`-zero `BigDecimal` bomb (`47,000 ms` task stall on `main`): **`0.31 ms` cold / `0.01 ms` warm** (`S1.1`); `40,000`-char `36rZZZZ...` radix bomb: **`0.25 ms`** (`S4.1`).
  - Self-hosted `W2.3` Clojure S-expr -> 15-node compiler (`499` AST nodes) executing *inside* `Eval15`: **`1,445` steps** (`S1.5`).
  - `A4` post-revoke live `foreign-proxy` race hammer (**`200` concurrent `Revoke(Bob) + WriteSecret` trials**): **`0` leaked secret bytes** (`S3.2`).
  - `W2.6` `:base/:stable` broadcast under **`64` hostile griefer watches**: **`200 / 200` honest user watcher lanes woken** (`S2.7`, plus Lean `#guard` `w26RealGate200WatchersVs64Griefers == (8, 56, 200)`).

---

## 2 · What Broke When We Attacked the v1 Base Page Cold (and How v2 Fixes Each)

| # | Plain-English Attack Trace That Broke v1 | Verified Fix in v2 (`04-lean` + `07-rama-probe`) |
| :-: | :--- | :--- |
| **1** | **2-act Sybil owner-dilution coup broke both `S73` ("not 1 owner alone") and `2k > n`:** In `src-store` today, 1 owner can unilaterally add a new owner. In Act 1, 1 rogue co-owner adds her own Sybil key (or 4 puppet keys to a 5-owner lane -> 6-of-9 majority); in Act 2, `{rogue, sybils}` legally vote out all honest co-owners. Plus keeping `2k > n` only in `:base` validators *off* the fixed governance path meant governance acts bypassed `2k > n` completely. | Waist 1's fixed governance record stores integer **`threshold_k`** directly on the lane (`1 <= k <= n`; `k >= 2` when `n >= 2` under Call 4; `:base` seeds `k = floor(n/2)+1` under Call 5), and birthing, **adding** an owner, removing an owner, changing `k`, or closing the lane **all** require `threshold_k` *pre-existing* distinct owners (`Safe_Never4_AntiSybilDilutionAndMinorityCoupBlocked`, `S2.5`, `S4.12`). |
| **2** | **Tainted agent exfiltrating secrets to the internet from inside a `private` part:** An automated reaction wakes on `Alice/:private`, then writes an outbound HTTP fetch intent (`https://evil.example/?leak=...`) *into `Alice/:private`*. Because source and target part were both `Alice/:private`, v1's read/write rule allowed it with zero `release` — and the outside network worker sent the secret out to the internet. | Waist 1 treats **every outbound external-network intent as receiver clearance `∅` (public internet)** regardless of which part stores the intent row; any tainted reaction or floored part is refused without an explicit `release` (`Safe_Never6_TaintedExternalEgressBlockedEvenInPrivatePart`, `S2.7`, `S4.4`). |
| **3** | **65+ watchers on `:base/:stable` starved each other (and 1 griefer DoSed all watchers):** v1 split the publisher's `64`-turn `cascade_budget` across all woken watchers (`sum <= 63`). When `:base` updated `:stable` with `200` users watching, `>= 137` users got `0` budget, and 1 hostile user registering 64 dummy watches stole 100% of `:base`'s wakeup budget. | Split **intra-principal sub-task spawns** (`sum <= parent_budget - 1`) from **cross-lane subscription watches** (each subscriber spends `1` token of *her own* lane's per-epoch watch quota at `hop_depth = d + 1 <= 8`). Finite quiescence holds (`Safe_S4_AutomatedWakeStrictlyDecreasesMeasure`), and `200/200` watchers wake cleanly (`S2.7`). |
| **4** | **Contradiction inside `part` ("everyone sees the same thing" vs. "from when she was let in"):** If Alice joined `L/:export` at fact `#1` and Bob joined at `#100` seeing only `#100..#150`, Bob couldn't even see tools written at `#10`, and sharing `W2.7`'s materialized index PState on `L/:export` with Bob leaked `#1..#99`! | A `part` has strictly **uniform `[1 .. head-part-seq]` visibility** so shared `W2.7` PStates are 100% sound. Want a newcomer to see only from today onward? Rotate to a new open `part-id` value (`:room-epoch-2`) and grant her `:see` there. |
| **5** | **Stranger probing private write counts via `Refused` stamps & blind-`inbox` CAS oracles:** `src-store`'s `answers` returns the lane's `stamp` even on `:no-permission` refusals (2 dummy acts at 9am and 5pm tell a stranger exact private act count!), and built-in compare-and-set (`Call 6b`) on a blind-write `inbox` acted as a 1-bit read oracle over hidden entries. | `$$lane-answers` omits `line-seq`, returns `part-seq` **only** for parts where `:who` holds `:see` (attaching a stamp-free gate seal for raising `Refused` asks), and restricts CAS strictly to `:see`-cleared parts (`Safe_Never6_BlindAppendBlocksCasOracle`, `S2.6`). |
| **6** | **Post-revoke live push race (`A4`) & `foreign-proxy` crash on unbounded subindexes:** Static part labels don't change when Bob's permission on `L/:private` is revoked in `Act_99` while `Act_100` writes a secret across two async `foreign-proxy` handles; and Rama `foreign-proxy` requires one bounded value path (cannot proxy an unbounded millions-key subindex). | Naturally `*lkey`-partitioned `$$index-buckets` (`{:subindex? true}` subkeys -> canonical `{}` `BucketPage` of `<= 64` items) stamped atomically with **`rev-seq`**. `w27_proxy_gate` holds any page with `page.rev-seq > verified-rev-seq` until `lane-rights` re-verifies standing (`0` leaked bytes in `200` races, `S3.1`, `S3.2`, `S4.6`, `S4.14`). |
| **7** | **Revoking a broken `:base` sign-in verifier left exploited sessions alive; cross-task `base-point` skew:** `:base`'s `last-stamp` wasn't `|all`-replicated in `src-store` (`store/README.md:195`), task-by-task microbatch commit skew (up to 3.4s) let cross-task witnesses roll policy backward (`10 -> 9`), and integer `base-point` blocked cross-deployment merges. | `microbatch-base-gate` `|all`-replicates `$$base-policy-head` (`[genesis-id, stamp]` causal DAG); `streaming-lane-gate` returns transient `:base-point-not-yet-replicated` if a witness is ahead of local replica; session grants bind `:auth-verifier D` and die immediately when `D` is revoked (`S2.1`, `S2.3`, `S2.4`). |
| **8** | **Call 6a per-person external key `K_person` couldn't look up `email -> person-id` at login:** Before knowing *which* person owns `alice@example.com`, you don't know which `K_person` to HMAC with — and decrypting `K_person` inside gate folds breaks deterministic rebuild after key deletion. | De-conflated (`Safe_W28_Call6aErasurePreservesLineFoldDeterminism`): login uses `(issuer, sub)` (plus an **erasable external `email -> person-id` vault table** if email lookup/invites are used), while `K_person` encrypts on-line display ciphertexts **decrypted only at client/edge UI**, never inside gates or index folds. |
| **9** | **Self-hosted Clojure compiler (`W2.3`) & OIDC/Passkeys (`W2.4`) hit missing Waist-1 hooks:** `src-store` `value?` rejected Clojure `Symbol`s and `List`s (while allowing 47s `BigDecimal` stalls!), pure AST math couldn't verify RSA/P-256/Ed25519 in turn fuel, and Clojure deploys emitted no event to auto-wake Bucket-3 `"needs code"` asks. | Added `Symbol`/`List` to `Value`, single-pass `<0.4ms` pre-reader decimal/radix guard (`S1.1`, `S4.1`), zero-I/O JDK crypto/JSON/EDN host primitives (`S1.6`), `[:waist1/voucher]` (`O(1)` strip) + lane-wide draft-fork `clearance-floor` (`S4.5`, `S4.13`), and deploy-stamped `:waist1/edition-manifest` acts (`S2.9`). |

---

## 3 · Walk One Concrete Instance End-to-End (Executed in `Day1Loop.lean` & `run_all.clj`)

```text
 [1. Sign in]  Browser Passkey/OIDC ──▶ :base verifier bundle D checks ES256/RS256 sig ((D, issuer, sub) -> K_sess)
                                    ──▶ :person.sid lane trusts (D, issuer, sub), mints session bound to :auth-verifier D
 [2. Inspect]  Query W2.1 view      ──▶ scans :base/:export + :sys/edition-manifest -> "no PDF-table -> Claim tool yet"
 [3. Ask]      Post to :base/:inbox ──▶ :append-own write (0 other asks leaked); triage returns Bucket 2 + #voucher + watch
 [4. Draft]    Write Clojure S-expr ──▶ W2.3 :base compiler turns '(fn [doc] ...) into 15-node Eval15 AST (1,445 steps)
                                    ──▶ test in draft fork against sealed HTTP observations (clearance-floor prevents leak)
 [5. Promote]  :base 3-of-5 quorum  ──▶ strips any live #voucher in O(1), re-anchors transitive deps in $$base-cas -> :stable
 [6. Stream]   Sid sets :inherit    ──▶ 200 watchers on :base/:stable each spend 1 own watch token & wake (hop_depth = 1)
                                    ──▶ W2.7 discourse-graph fold updates <=64-item canonical BucketPage (rev-seq = 4)
                                    ──▶ foreign-proxy -> rev-seq gate -> {EntryKey -> [:upsert node]} -> WebGPU slot
```

---

## 4 · Your Open Decisions (`What Must Never Be` + Calls 1–7)

Each call below is **one plain question + what changes if you say Yes vs. Turn it**:

1. **`What Must Never Be` (§2.2 in [00-WAIST-1-AND-WAIST-2-V2.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/00-WAIST-1-AND-WAIST-2-V2.md#L97-L106)):** Confirm the 6 Floor prohibitions (now repaired to close the 2-act Sybil owner-addition coup, cross-part loan widening, outbound `∅`-clearance network exfiltration from `private` parts, pre-reader decimal/radix stalls, and stamp/CAS read oracles)?
   - *If Yes:* These 6 laws become Waist 1's permanent compiled safety boundary. *If Turned:* Tell us which prohibition is too wide or missing a case.
2. **Call 1 · Gate Evaluator + Judged-Line Replay Truth:** Run validators, converters, and incremental index steps in the metered evaluator at the gate, recording `(verdict, rule-digest, base-point, part-seqs, rev-seq)` on the judged line?
   - *What hangs on it:* Language costs and `:base` rules can evolve anytime without re-judging old acts, **and `run_again_proof` shifts permanently from re-racing the two raw arrival depots to folding the judged line record (`S2.8`, `S4.11`)**. *(Recommended: **Yes**.)*
3. **Call 2 · 15-Node Tagged Tree in Waist 1 vs. Clojure Subset in Waist 1:** Keep Waist 1's evaluator to the **15-node tagged tree + zero-I/O crypto/wire host primitives** (with pleasant Clojure syntax compiled by `:base`'s self-hosted `W2.3` data bundle)?
   - *What hangs on it:* **15-node tree** keeps Waist-1 Clojure tiny while letting Clojure macro/syntax sugar evolve live in `:base` data; **direct Clojure subset** skips compiling before storing but puts parser/macro surface inside Clojure deploys. *(Recommended: **15-node tree + `:base` compiler**.)*
4. **Call 3 · One `lane` with Open-Valued Uniform `parts` vs. Separate `lane` per Reader Set:** Give each `lane` open-valued named `parts` (`:private`, `:export`, `:inbox`, `[:thread ask-id]`, `:room-epoch-2`) where everyone with `:see` on a part sees `[1..head(part)]` uniformly?
   - *What hangs on it:* **Named `parts`** let a person or group atomically update `:private` and `:export` on one ordered line without spinning up 4 lanes per user, while keeping `W2.7` shared PStates leak-free; **1 lane per reader set** removes cross-part projection code from the gate at the cost of losing atomic private+export writes on one line. *(Recommended: **One `lane` with open-valued uniform `parts`**.)*
5. **Call 4 · Multi-Owner Anti-Coup Floor (`S73`) in Waist 1 vs. Allowing `1-of-n` Co-Ownership:** Require `threshold_k >= 2` (`enforceS73 = true` in `Safe_Call4_ParameterSensitivity`) in Waist-1 Floor whenever a lane has `>= 2` owners (blocking 1 co-owner from birthing, closing, removing others, or adding Sybil co-owners alone), alongside `A5` (no upward-ending loan) and `S72` (intentional closure)?
   - *What hangs on it:* **In Floor (`k >= 2`)** makes "co-owner" genuinely mean co-owner everywhere (while a sole-boss setup stays 1 owner + full-permission delegates, and "any 2 of 5" stays `k = 2`); **allowing `k = 1` for `n >= 2`** lets any single co-owner wipe out the rest in 1 act if someone misconfigures `k = 1`. *(Recommended: **`A5`, `S72`, and `S73` (`k >= 2` for `n >= 2`) in Waist-1 Floor**.)*
6. **Call 5 · Day-1 `:base` Quorum Default (`2k > n`) & Sign-In Policy (`Invite-only` vs. `Open`):** Seed new multi-owner lanes from `:base` with `threshold_k = floor(n/2) + 1` (`2k > n`) + challenged inactivity fallback, and start `:base` sign-in as **`Invite-only`** (matching `main`) or **`Open`** (and under `Open`, 1 personal lane per `(issuer, sub)` or unlimited pseudonymous lanes)? *(Pure `:base` data — owners can flip it live without redeploy.)*
7. **Call 6a & 6b · De-Conflated Email Erasure (`6a`) & `:see`-Gated CAS + Conflict Reads (`6b`):**
   - **`6a`:** Use **erasable external `email -> person-id` vault lookup + per-person external key `K_person` (decrypted only at client/edge UI)** so deleting a user's vault entry + `K_person` erases both lookup and historical line mentions without breaking deterministic folds (`Safe_W28_Call6aErasurePreservesLineFoldDeterminism`), vs. cluster-wide HMAC pepper on the line? *(Recommended: **Erasable external vault lookup + client-only `K_person`**.)*
   - **`6b`:** Record per-part `:based-on` stamps on `Taken` entries in `$$part-log` (so reads can show concurrent conflicts while LWW stays default) and require `:see` (or `release`) for optional CAS checks (`S2.6`)? *(Recommended: **Yes**.)*

---

## 5 · `/ask-as-sid` Persona Pre-Check (Sid-Voiced Pushbacks Before You Have to Type Them)

*(Run against `/mnt/data/projects/recall/persona/SID.md` in Softland breadth register.)*

### A. What you'd likely push back on / ask first (and how each stands)

1. *(`§6.4 / §11.1` — Unowned words / codenames · **high**)*
   > "wait wtf is `rev-seq`, `:append-own`, `clearance-floor` ... why are there 3 new mechanism words in waist 1?? can't one thing do this or tell me in plain english what breaks if we remove each one???"
   - **Plain answer:** Each guards a distinct failure lifecycle (`design-pitfalls` brake):
     - **`rev-seq`** (1 integer per part): only bumps when someone's read access is *taken away*, so `e/server` pauses streaming diffs for ~1ms to re-check permissions instead of leaking one post-revoke secret frame (`A4`, verified across `200` concurrent revoke+write races in `S3.2`).
     - **`:append-own`** (drop-box right on `:inbox`): lets strangers drop an ask into `:base/:inbox` without reading other people's asks or using CAS to guess what's inside (`S2.6`).
     - **`clearance-floor`** (on automated draft forks): stops an agent (or added co-owner, `S4.13`) from reading your `:private` API logs, forking a draft lane, and opening a part of that draft lane to `:anyone`.

2. *(`§6.9 / §11.13` — Caching / middle-tier smell check · **high**)*
   > "hold on ... in `w27_proxy_gate` you wrote 'holds `BucketPage` diffs if `page.rev-seq > verified-rev-seq`' ... is `e/server` caching data in the middle tier again???? we killed `read_path` shared `:pushes` cache for a reason"
   - **Plain answer:** Zero middle-tier cache. [w27_proxy_gate.clj](file:///mnt/data/projects/Softland/proofs/gemini/swarm-c5f298c0/07-rama-probe/src/waist_probe/w27_proxy_gate.clj#L45-L126) stores **no cross-user cache and no historical table** — each live connection tracks only its own `verified-rev-seq` integer (`8 bytes`). During normal writes (`rev-seq` unchanged), diffs flow straight through with zero pause; only on the exact millisecond a permission is revoked on that part does the gate hold that single arriving frame until `lane-rights` answers `:allowed` or `:denied`.

3. *(`§6.5 / §11.9` — Budgets / gates cockblocking real work · **high**)*
   > "???? where did `50,000` steps and `hop_depth <= 8` and `<= 64` items per bucket come from??? what if my discourse graph node has 500 evidence edges or an agent team needs 20 hops?? is waist 1 caging that in clojure??"
   - **Plain answer:** Neither `50,000` steps nor `hop_depth = 8` is hardcoded as a fixed product rule: both are **data values** in `:base` / lane limits (up to operator hardware safety ceilings so one bad loop can't freeze a single-threaded Rama task). And for a discourse node with 500 edges, `<= 64` items is just the *RocksDB page size* (`[:node-page id 0]`, `[:node-page id 1]`, ... like 4KB disk pages) so Rama `foreign-proxy` never rewrites a 5,000-edge row on 1 edge add (`rama-pitfalls` #9).

4. *(`§6.1 / §5.5` — Hunting the spine / full-breadth Softland · **medium**)*
   > "ok lean + rama ipc passes for `W2.1–W2.8` ... but step back one notch, if tomorrow i want to build spatial trails or a new renderer shader pipeline or custom crdt merge inside softland as data, what is the FIRST thing that forces a clojure redeploy??"
   - **Plain answer:** Pure CRDT merges, trail graphs, query planners, and shader AST generators require **zero** Clojure redeploy (they are pure `Value -> Value` transforms + `W2.7` bucket folds + `Call 6b` `:based-on` conflict trees). The **only** things that cross Waist 1 (Bucket 3 `"needs code"`) are: **(a)** a new physical hardware/OS driver or wire protocol socket, **(b)** a new native cryptographic curve/hash too heavy for interpreted `Eval15` fuel, or **(c)** sub-millisecond 120Hz WebGPU client-side frame physics (which already attach via `W2.8` Sibling Physical Seams).

### B. The one line you most likely type next
> "ok read the morning brief ... walk me through call 3 and call 4/5 once before i lock them, and show me the actual rama probe output"

### C. What you would NOT object to (that a generic reviewer might try to trim)
- Shipping **all eight `W2.1–W2.8` bundles on Day 1** as `:base` genesis data instead of cutting an "MVP store first, overlays/asks/discourse-graphs later."
- Keeping logs untrimmed for good and shifting `run_again_proof` to judged lines (`S2.8`, `S4.11`) rather than clinging to `main`'s raw two-depot replay once `:base` policy stamps are colocated.
- Putting `Symbol` and `List` straight into Waist-1 `Value` so code-as-data looks like real Clojure instead of JSON-ified vectors (`S1.5`).

### D. What only your vision & altitude can decide (`SID.md §12`)
- Your explicit word on `What Must Never Be` (§2.2) and Calls 1–7 (§4 above).
- Under Open sign-in (Call 5), whether Softland's ethos wants 1 external identity `(issuer, sub)` = 1 accountable personal lane, or free pseudonymous multi-lane births per identity.
- Where Electric v3 stops and Softland's own WebGPU occurrence/lifetime manager takes over (`electric-docs`: consuming `{EntryKey -> patch}` via Missionary directly vs. `e/for` over bucket tables).

---

## 6 · Paste-Able Next-Session Starter (Once You Answer Calls 1–7)

Suggested session title: **`Lock Waist 1+2 Proposal & Slice-1 Rama Build`**

```text
read proofs/gemini/swarm-c5f298c0/00-WAIST-1-AND-WAIST-2-V2.md, proofs/gemini/swarm-c5f298c0/05-derived-spec.md, and proofs/gemini/swarm-c5f298c0/07-rama-probe/REPORT.md.
here are my calls on §2.2 and calls 1-7:
- §2.2: <yes / turns>
- 1-7: <your picks>
fold my calls into src/proposal/waist-2026-12-12/README.md + SPEC.md and show me the exact staged build slice plan against src-store and src-runtime before touching clojure code.
```
