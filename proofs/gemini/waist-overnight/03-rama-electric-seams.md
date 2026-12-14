# Wave 3 — Stack Seam Verification: Rama 1.6.0, `src-store/`, Missionary, & Electric v3

**Target Under Audit:** [00-WAIST-1-AND-WAIST-2.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L1-L169)  
**Cold-Room Inputs:** [00-WAIST-1-AND-WAIST-2.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md), [01-SEED-PROSE.md](file:///mnt/data/projects/Softland/proofs/gemini/01-SEED-PROSE.md), `$rama` ([SKILL.md](file:///mnt/data/projects/Softland/.agents/skills/rama/SKILL.md)), `$rama-pitfalls` ([SKILL.md](file:///mnt/data/projects/Softland/.agents/skills/rama-pitfalls/SKILL.md)), `$design-pitfalls` ([SKILL.md](file:///mnt/data/projects/Softland/.agents/skills/design-pitfalls/SKILL.md)), `$electric-docs` ([SKILL.md](file:///mnt/data/projects/Softland/.agents/skills/electric-docs/SKILL.md)), and `src-store/` ([MODEL.md](file:///mnt/data/projects/Softland/src-store/MODEL.md), [README.md](file:///mnt/data/projects/Softland/src-store/README.md), [softland/store/](file:///mnt/data/projects/Softland/src-store/softland/store/README.md)).  
**Call Neutrality:** None of Sid's `§2.2` Floor items or `Calls 1–7` (§5) are settled here; every open branch is parameterized with its exact Rama / `src-store` / Electric v3 cost and break condition.

---

## §0 · Executive Claim Verdict Ledger

Every Rama, `src-store/`, Missionary, and Electric v3 claim in [00-WAIST-1-AND-WAIST-2.md](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md) is graded below as **`Stands`**, **`False`**, **`Unproved`**, or **`Unformed`**, with the exact defect and mended architecture detailed in §§1–5.

| # | Claim in `00-WAIST-1-AND-WAIST-2.md` | Verdict | Exact Seam Finding & Required Mend |
|---|---|---|---|
| **S1.1** | `src-store` already decides each act once and records `(verdict, reason, stamp, time, act-digest)` in durable `answers`/`line` PStates, so recording `(verdict, rule-digest, base-point)` adds 2 fields ([L37](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L37), [L153](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L153)). | **`Stands` (with schema note)** | `answers` ([tables.clj#L39-L48](file:///mnt/data/projects/Softland/src-store/softland/store/record/tables.clj#L39-L48)) stores `{:refused :stamp :time :digest}` (deriving `:verdict` in [rows.clj#L75](file:///mnt/data/projects/Softland/src-store/softland/store/record/rows.clj#L75)) and `line` ([tables.clj#L99-L115](file:///mnt/data/projects/Softland/src-store/softland/store/record/tables.clj#L99-L115)) stores `{:act :refused :time :digest :who :weight :not-kept}`. Both `fixed-keys-schema` PStates add `:rule-digest` (`String`, hex — **not** `byte[]`, due to Rama 1.6.0's `byte[]` 1Hz proxy resync bug in [tables.clj#L55-L60](file:///mnt/data/projects/Softland/src-store/softland/store/record/tables.clj#L55-L60)) and `:base-point` (`Long`), **omitting** `:base-point` (and `:rule-digest`, or using a floor-barrier sentinel) on pre-judgment readiness refusals (`:base-not-ready`, `:base-replica-behind`) just as `:time` is omitted on `:no-door-time` ([rows.clj#L66-L69](file:///mnt/data/projects/Softland/src-store/softland/store/record/rows.clj#L66-L69)), so judged `base-point`s on `$$line` never regress. |
| **S1.2** | *"because `:base`'s microbatch commits replicate `:base` rows to every task (`|all`, `store/README.md#L190-L200`), the gate itself stamps each judged act with the newest `:base` policy point `p` colocated on its task"* ([L39](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L39), [L72](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L72)). | **`False` against `src-store` today; `Stands` once `[:policy-point]` is `|all`-copied** | In `src-store` today, `microbatch-gate` replicates **only** `:fact`, `:by-value`, and `:holder-permission` across `(|all)` ([walk.clj#L60-L70](file:///mnt/data/projects/Softland/src-store/softland/store/module/walk.clj#L60-L70), [microbatch_gate.clj#L167-L190](file:///mnt/data/projects/Softland/src-store/softland/store/module/microbatch_gate.clj#L167-L190)); `:base`'s `[:last-stamp ":base"]` in `$$microbatch-task` stays **on `:base`'s deciding task alone** ([microbatch_gate.clj#L26-L30](file:///mnt/data/projects/Softland/src-store/softland/store/module/microbatch_gate.clj#L26-L30)). Non-deciding tasks have **no O(1) key** naming `:base`'s newest `p`. Mend: replicate a scalar `[:policy-point ":base"] -> {:base-point p :policy-digest d}` across `(|all)` on every `Taken` `:base` act. |
| **S1.3** | `streaming-gate` reading a `microbatch-gate`-owned `|all` PState on the same task is safe, atomic per act, and retry-idempotent ([L37](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L37), [L39](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L39)). | **`Stands` for live task execution; `False` for raw 2-depot `run-again` replay** | Single-threaded Rama task execution ([rama/SKILL.md#L28](file:///mnt/data/projects/Softland/.agents/skills/rama/SKILL.md#L28)) + zero-yield `walk/decide` ([walk.clj#L17-L19](file:///mnt/data/projects/Softland/src-store/softland/store/module/walk.clj#L17-L19)) + `$$answers` short-circuit before deciding ([gate/walk.clj#L233-L235](file:///mnt/data/projects/Softland/src-store/softland/store/gate/walk.clj#L233-L235)) makes same-task cross-gate PState reads atomic and prevents stream retries from re-judging committed acts under a newer `p`. **However**, reading `$$microbatch-*` inside `streaming-gate` breaks `src-store`'s iron rule *"no gate reads... a table of the other gate"* ([src-store/README.md#L915-L916](file:///mnt/data/projects/Softland/src-store/README.md#L915-L916)): raw `*streaming-depot` + `*microbatch-depot` replay (`StoreAgain` / task scaling) is no longer deterministic (`A7` violation) unless `$$line`+`$$things` (or a post-commit judged log) is the migration source. |
| **S1.4** | *"if judged decisions are also logged to an internal rebuild depot, consumers dedupe by `[lane stamp]` / `act-id` because Rama microbatch depot appends can repeat on retry"* ([L37](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L37)). | **`False` if appended inline inside gate event** | By `$rama-pitfalls` #2 ([SKILL.md#L84-L100](file:///mnt/data/projects/Softland/.agents/skills/rama-pitfalls/SKILL.md#L84-L100)), `depot-partition-append!` inside a topology persists even if the gate's PState commit fails and rolls back. If `:base` advances `p_1 -> p_2` before `streaming-gate` retries the rolled-back act, the retry records `(Refused, p_2)` in PStates while `*judged-depot` already holds `(Taken, p_1)` — permanent split-brain on `[lane stamp]` dedupe. Mend: never append inline; tail **committed** `$$line`+`$$things` via a `TaskGlobal` cursor after PState commit. |
| **S1.5** | Monotonic `base-point` (`p >=` line's previous `base-point`) across task lag, cross-lane witnesses, and read-side checks ([L39](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L39), [L54](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L54)). | **`Unproved` (forging hazard if `max` is used naively)** | Microbatch commits become visible task-by-task (up to 3.4s skew observed on commit retry, [store/README.md#L384-L395](file:///mnt/data/projects/Softland/src-store/softland/store/README.md#L384-L395)). If `task_base_p < required_p` (on task migration, cross-lane witness `p_w` such as a 1-use `:base` invite, or genesis boot `task_base_p == nil`), stamping `max(task_base_p, required_p)` would **lie**, evaluating stale `task_base_p` rules under a newer label `required_p`, while stamping `task_base_p` would record a regressed `base-point` on `$$line` (§2.2 #2 violation). Mend: enforce hard **barrier** `task_base_p != nil && task_base_p >= max(line_prev_base_p, witness_base_p)` (refusing retryably `:base-replica-behind` / `:base-not-ready` with `:base-point` omitted/absent on the unjudged barrier row), and on reads fallback `routing-id` from `home` to `:base` whenever `p_home < max_seen_base_p`. |
| **S1.6** | `Refused` acts are kept on the record (`S33`) and **do not consume or gap visible per-part fact numbering** for readers who may not see them ([L37](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L37), [L47](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L47)). | **`False` on `src-store` today; `Stands` with split counters** | In `src-store` today, `stamp/next-stamp` increments one lane-wide counter for **both** accepted and refused acts ([stamp.clj#L5-L10](file:///mnt/data/projects/Softland/src-store/softland/store/gate/stamp.clj#L5-L10), [gate/walk.clj#L102](file:///mnt/data/projects/Softland/src-store/softland/store/gate/walk.clj#L102)) and exposes `:stamp` on every read ([answer.clj#L98](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/answer.clj#L98)), leaking exact refusal and sibling-part write counts. Mend (`$design-pitfalls` Q1/Q2): split internal `line-seq` (`$$line`, `$$task[:by-who]`) from visible contiguous per-part `part-seq` (`$$task[:last-part-seq "<lane> <part>"]`, incremented **only** on `Taken` writes to `part`). |
| **S2.1** | Universal subindexed Rama PStates `([part-id index-id key] -> value)` materialize pure data folds without Clojure deploys ([L114](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L114)). | **`False` / partition-misaligned as `[part-id index-id key]`** | Depots hash by `:lane` ([module.clj#L89-L90](file:///mnt/data/projects/Softland/src-store/softland/store/module.clj#L89-L90)). Keying a PState by `part-id` (or `[lane-id part-id]`) misaligns with `task(lane-id)` ([rama/SKILL.md#L67](file:///mnt/data/projects/Softland/.agents/skills/rama/SKILL.md#L67)) or forces a `(|hash ...)` hop that breaks single-event atomicity (`$rama-pitfalls` #1) and `:ack` visibility (`$rama-pitfalls` #6). Mend: route via `{:pkey lane}` on `task(lane)` using 2-seek `{scope-key (map-schema String IndexRow {:subindex? true :subindex-options {:track-size? false}})}` where `scope-key = "<lane> <part> <index>"` (or 1-seek flat `"<lane> <part> <index> <gen> <key>"`). |
| **S2.2** | Tree-shape cost + background JVM compilation of hot digests + over-budget/faulting fold marks *that index* `:stale` without refusing the `Taken` act ([L49](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L49), [L114-L116](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L114-L116)). | **`Unformed` on aggregate turn cap & single-owner catch-up; `False` until `BigDecimal` stall fixed** | (1) `BigDecimal.stripTrailingZeros` at [act.clj#L284](file:///mnt/data/projects/Softland/src-store/softland/store/act.clj#L284) and [door/text.clj#L113](file:///mnt/data/projects/Softland/src-store/softland/store/door/text.clj#L113) stalls a task thread 47–95s before any gate rule runs ([src-store/README.md#L2253-L2257](file:///mnt/data/projects/Softland/src-store/README.md#L2253-L2257)). (2) Without a **per-act aggregate fold budget `B_act_folds`**, 500 indexes each under `B_single_fold` still stall the task thread. (3) JVM bytecode compilation must embed exact AST-node step/byte decrements for cross-task determinism. (4) By `$rama-pitfalls` #3 ([SKILL.md#L113-L121](file:///mnt/data/projects/Softland/.agents/skills/rama-pitfalls/SKILL.md#L113-L121)), catch-up of `:stale` indexes must run as a **second `source>` block (`*index-catchup-depot`, `(hash-by :lane)`) inside the SAME owning gate topology**, folding bounded pages of `Taken` acts from `$$line`+`$$things`. |
| **S2.3** | Heavy `>1`-turn pure compute runs off-turn and returns as a verifiable deterministic act `(input-digest, code-digest -> output-digest)` ([L116](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L116)). | **`Unformed` verification seam** | A single-threaded Rama gate bounded by `B_turn` (§2.2 #5) **cannot** re-execute a `>1`-turn computation inline to verify `output-digest`. Requires either an operator-sealed deterministic compute-runner attestation (`Never 1` / Line 2c) or a multi-act checkpointed reduction where each step is `<= B_turn`. |
| **S3.1** | `foreign-proxy` on subindexed PStates streams fine-grained diffs straight into Electric v3 / WebGPU with zero middle-tier cache ([L114](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L114)). | **`Unproved` (two concrete traps: root submap OOM & `e/diff-by` $O(N)$ rescan)** | (1) Calling `foreign-proxy` on `[(keypath scope-key)]` deserializes and holds the **entire submap** in `@proxy` (`$rama-pitfalls` #8/#9); fine-grained `KeyDiff` streaming requires bounded `[(keypath scope-key) (sorted-map-range from to)]` (with pre-checked size) or point `keypath`, plus zero `byte[]` fields ([tables.clj#L55-L60](file:///mnt/data/projects/Softland/src-store/softland/store/record/tables.clj#L55-L60)). (2) Electric v3 `e/diff-by` ([electric-docs/SKILL.md#L100-L116](file:///mnt/data/projects/Softland/.agents/skills/electric-docs/SKILL.md#L100-L116)) rescans a whole collection in $O(N)$ to produce positional `incseq` diffs, not `{key -> delta}` maps; preserving $O(|\Delta|)$ requires feeding `KeyDiff` patches directly into a key-delta channel (for WebGPU) or an $O(|\Delta|\log N)$ B-tree->`incseq` adapter (for `e/for`). |
| **S3.2** | Input clearance labels on index entries + zero middle-tier cache eliminate `main`'s `A3`, `A4`, and `A4-bis` live push leaks ([L116](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L116), [L141](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L141)). | **`False` by input labels alone; `Stands` with `:perm-epoch` barrier + tombstone `KeyDiff`s** | Input clearance labels alone close `A4-bis` (pre-grant / cross-reader leak) only when `[min-input-seq, max-input-seq] ⊆ [grant-from, grant-to]`, and **do not by themselves close `A4`**! Because Rama delivers `foreign-proxy` callbacks **independently across proxies** ([read_path/README.md#L172](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/README.md#L172)), a post-revocation data/index `KeyDiff` (or `NONE>` `KeyRemoveDiff`) can arrive at the client **before** the permission-revocation proxy callback (`A4`, verified in [read_path.clj#L821-L846](file:///mnt/data/projects/Softland/src-store/softland/store/read_path.clj#L821-L846)). Mend: stamp every row (and tombstone — never raw `NONE>`) with monotonic `:perm-epoch` + `:base-point` + `:part-seq`, and hold any diff with `row.perm-epoch > verified-perm-epoch` at the per-subscriber Missionary transducer until `lane-rights` re-verifies standing. |
| **S4.1** | Line 3 closed governance path runs in *"reserved minimum room that user data cannot lower"*, plus `A5`, `S72`, `S73`, and `main` defect citations ([L44](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L44), [L140-L141](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L140-L141)). | **`False` against current `floor` in `declaration.clj#L113-L122`** | Today `floor` is `{:facts 1 :value-bytes 0 :act-bytes 1024}` ([declaration.clj#L113-L122](file:///mnt/data/projects/Softland/src-store/softland/store/door/declaration.clj#L113-L122)), which blocks 2-fact owner handovers ([decision.clj#L696-L698](file:///mnt/data/projects/Softland/src-store/softland/store/gate/decision.clj#L696-L698)). Also `chain.clj#L120-L137` loses `:lent-from` on `nil`-value end rows (mid-chain orphans), and `decision.clj#L368-L369` is `may-pass?` while the 32-slot victim DoS is at [decision.clj#L764-L788](file:///mnt/data/projects/Softland/src-store/softland/store/gate/decision.clj#L764-L788) / [rows.clj#L504-L522](file:///mnt/data/projects/Softland/src-store/softland/store/record/rows.clj#L504-L522) and `:exact-act` `|all` bloat is at [microbatch_gate.clj#L167-L176](file:///mnt/data/projects/Softland/src-store/softland/store/module/microbatch_gate.clj#L167-L176). |

---

## §1 · Seam 1 — Recorded Verdicts `(verdict, rule-digest, base-point)`, Gate-Stamped Monotonic `base-point`, & Non-Gapping `Refused` Acts

### 1.1 Ground-Truth Audit of `src-store/` Today

1. **Two Depots, Hash-Partitioned by `:lane` ([module.clj#L88-L91](file:///mnt/data/projects/Softland/src-store/softland/store/module.clj#L88-L91)):**
   - `*streaming-depot` and `*microbatch-depot` both partition via `(hash-by :lane)`. Every act targeting `lane` lands on one depot partition whose task is `task(lane)`, giving one total depot order per lane ([module.clj#L34-L38](file:///mnt/data/projects/Softland/src-store/softland/store/module.clj#L34-L38)).
   - `:base` starts on `:microbatch` and every other lane starts on `:streaming`, determined purely from the lane ID by `depot-at-making` ([gate/first_act.clj#L30-L42](file:///mnt/data/projects/Softland/src-store/softland/store/gate/first_act.clj#L30-L42)).
2. **Two Separate Topologies, 14 PStates (7 per Gate), Zero Cross-Gate Reads ([streaming_gate.clj#L96-L108](file:///mnt/data/projects/Softland/src-store/softland/store/module/streaming_gate.clj#L96-L108), [microbatch_gate.clj#L146-L190](file:///mnt/data/projects/Softland/src-store/softland/store/module/microbatch_gate.clj#L146-L190)):**
   - `streaming-gate` is a `stream-topology` with `{:start-from :beginning :retry-mode :all-after}` ([streaming_gate.clj#L105](file:///mnt/data/projects/Softland/src-store/softland/store/module/streaming_gate.clj#L105)). Each event runs `walk/decide` on `task(lane)` with zero partitioners, zero yields, and zero depot appends ([walk.clj#L17-L19](file:///mnt/data/projects/Softland/src-store/softland/store/module/walk.clj#L17-L19), [walk.clj#L78](file:///mnt/data/projects/Softland/src-store/softland/store/module/walk.clj#L78)).
   - `microbatch-gate` is a `microbatch-topology` with `{:start-from :beginning}` ([microbatch_gate.clj#L155](file:///mnt/data/projects/Softland/src-store/softland/store/module/microbatch_gate.clj#L155)). It runs the exact same `walk/decide` on `task(:base)` for each record in partition order, and then fans out `*copies` via `(|all)` to every task except `*deciding-task` ([microbatch_gate.clj#L167-L190](file:///mnt/data/projects/Softland/src-store/softland/store/module/microbatch_gate.clj#L167-L190)).
3. **Break #1 (`False` against `src-store` today): `:base`'s newest point `p` is NOT replicated across `(|all)` today!**
   - Look at `copies-of` in [module/walk.clj#L60-L70](file:///mnt/data/projects/Softland/src-store/softland/store/module/walk.clj#L60-L70) and the `<<cond` in [microbatch_gate.clj#L173-L190](file:///mnt/data/projects/Softland/src-store/softland/store/module/microbatch_gate.clj#L173-L190):
     `copies-of` filters writes strictly to `:fact`, `:by-value`, and `:holder-permission`.
   - As explicitly documented in [microbatch_gate.clj#L26-L30](file:///mnt/data/projects/Softland/src-store/softland/store/module/microbatch_gate.clj#L26-L30), `$$microbatch-answers`, `$$microbatch-line`, `$$microbatch-things`, and **`$$microbatch-task` (which holds `[:last-stamp ":base"]`, [tables.clj#L182](file:///mnt/data/projects/Softland/src-store/softland/store/record/tables.clj#L182)) stay on `:base`'s deciding task alone**.
   - Consequently, on any task `T != task(:base)`, `$$microbatch-task[:last-stamp ":base"]` is always `nil`, and there is no single colocated key from which `streaming-gate` on task `T` can read `:base`'s newest policy point `p` in O(1).
   - **Mend:** Add `:policy-point` to `$$microbatch-task` (or a dedicated `$$microbatch-policy` PState `{String (fixed-keys-schema {:base-point Long :policy-digest String})}` owned by `microbatch-gate`), written on `task(:base)` and included in `copies-of` so `(|all)` replicates `{:base-point p :policy-digest d}` atomically in the **same microbatch commit** as `:base`'s accepted `:fact` and `:holder-permission` rows on every task.

### 1.2 Can `streaming-gate` Safely Read a `microbatch-gate` `|all` PState on the Same Task?

Testing against `$rama` ([SKILL.md#L28-L36](file:///mnt/data/projects/Softland/.agents/skills/rama/SKILL.md#L28-L36)) and `$rama-pitfalls` (#1, #2, #3, #5, #7, #13):

1. **Same-Task Thread & Ownership Safety (`Stands`):**
   - `$rama-pitfalls` #3 ([SKILL.md#L113](file:///mnt/data/projects/Softland/.agents/skills/rama-pitfalls/SKILL.md#L113)) restricts **writes** to a PState's single owning topology (`microbatch-gate`), not same-module reads (`door_reads.clj#L118-L144` already reads both `$$streaming-facts` and `$$microbatch-facts` on one task).
   - Because every Rama task is single-threaded ([rama/SKILL.md#L28](file:///mnt/data/projects/Softland/.agents/skills/rama/SKILL.md#L28)), and `microbatch-gate` exposes a batch's writes on task `T` all together only when task `T` commits its microbatch ([microbatch_gate.clj#L86-L90](file:///mnt/data/projects/Softland/src-store/softland/store/module/microbatch_gate.clj#L86-L90)), a non-yielding `streaming-gate` event on task `T` reads an atomic, committed snapshot of `$$microbatch-policy` + `$$microbatch-facts` on task `T` with zero cross-task hops.
2. **Stream & Microbatch Retry Idempotency (`Stands` for PStates; `False` if an inline rebuild depot is appended!):**
   - **`streaming-gate` retry after PState commit:** Under `:retry-mode :all-after` ([streaming_gate.clj#L105](file:///mnt/data/projects/Softland/src-store/softland/store/module/streaming_gate.clj#L105)), a failure on act `A_2` replays earlier committed act `A_1` on the same partition — potentially *after* `:base` has committed a newer policy `p_2 > p_1` on that task. Because `walk/begin` checks `[:answer (answer-key lane act-uuid)]` in `$$streaming-answers` as **Step 1 before any policy read or validator evaluation** ([gate/walk.clj#L218](file:///mnt/data/projects/Softland/src-store/softland/store/gate/walk.clj#L218), [gate/walk.clj#L233-L235](file:///mnt/data/projects/Softland/src-store/softland/store/gate/walk.clj#L233-L235)), the retry hits `:repeat true` and writes nothing. `A_1`'s committed `(verdict, rule-digest, base-point = p_1)` is sticky (`$rama-pitfalls` #13) and never double-stamps or re-judges under `p_2`.
   - **`streaming-gate` retry before PState commit:** All uncommitted PState writes of the failed event are discarded by Rama ([streaming_gate.clj#L39-L41](file:///mnt/data/projects/Softland/src-store/softland/store/module/streaming_gate.clj#L39-L41)); no external reader ever observed them, so judging at current `p` on retry is linearizable. *(Note on [store/README.md#L521-L532](file:///mnt/data/projects/Softland/src-store/softland/store/README.md#L521-L532): because `topology.stream.max.executing.per.task > 1`, if in-flight `A_2` committed at `stamp 5, p_2` before failed `A_1` retried, `A_1` is decided at `stamp 6` against `line_prev_base_p = p_2`, preserving monotonic `base-point` along `stamp` order.)*
   - **`microbatch-gate` retry:** On any throw/failure in `microbatch-gate`, Rama rolls back **every** `$$microbatch-*` PState on **every** task to pre-batch state and re-runs the exact batch ([microbatch_gate.clj#L64-L70](file:///mnt/data/projects/Softland/src-store/softland/store/module/microbatch_gate.clj#L64-L70)). Because `:base` only reads its own `$$microbatch-*` PStates, retry produces identical `(verdict, rule-digest, base-point)`.
   - **Break #2 (`False` — Inline Rebuild-Depot Split-Brain, [00-WAIST-1-AND-WAIST-2.md#L37](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L37)):** Line 37 suggests: *"if judged decisions are also logged to an internal rebuild depot, consumers dedupe by `[lane stamp]` / `act-id` because Rama microbatch depot appends can repeat on retry."* By `$rama-pitfalls` #2 ([SKILL.md#L84-L100](file:///mnt/data/projects/Softland/.agents/skills/rama-pitfalls/SKILL.md#L84-L100)), `depot-partition-append!` inside `streaming-gate` is **not** rolled back if the stream event crashes before PState commit:
     - `t=0`: `streaming-gate` judges `A` at `p_1 -> (Taken, stamp 5, p_1)` and appends to `*judged-depot` (persists!).
     - `t=1`: Worker crashes before `$$streaming-answers` commits (PState rolled back to `nil`).
     - `t=2`: `microbatch-gate` commits `p_2` revoking `A`'s sign-in verifier.
     - `t=3`: `streaming-gate` retries `A`, sees `$$streaming-answers[A] == nil`, judges `A` under `p_2 -> (Refused, stamp 5, p_2)`, and appends again to `*judged-depot`.
     - Deduplicating `*judged-depot` by `[lane stamp]` keeps `(Taken, p_1)` while live PStates hold `(Refused, p_2)`!
   - **Break #3 (`False` — Raw 2-Depot `run-again` Determinism Lost):** In `src-store` today, scaling task counts (`N -> M`, [src-store/README.md#L992-L995](file:///mnt/data/projects/Softland/src-store/README.md#L992-L995), [microbatch_gate.clj#L125-L130](file:///mnt/data/projects/Softland/src-store/softland/store/module/microbatch_gate.clj#L125-L130)) or `StoreAgain` rebuilds tables by re-running `add-gates-and-reads` over raw `*streaming-depot` + `*microbatch-depot`. Once `streaming-gate` reads `$$microbatch-policy`, the two unjudged depots have **no relative cross-depot order**, so raw replay re-judges historical acts at different `:base` points `p'`, violating `A7` (§2.2 #5).
   - **Mend for Breaks #2 & #3:**
     1. Keep `module.clj`'s rule **zero inline topology depot appends** ([module.clj#L25](file:///mnt/data/projects/Softland/src-store/softland/store/module.clj#L25)). `$$line` + `$$things` are durable RocksDB PStates ([rama/SKILL.md#L32](file:///mnt/data/projects/Softland/.agents/skills/rama/SKILL.md#L32)), and `not-kept-whole` ([gate/decision.clj#L1112-L1125](file:///mnt/data/projects/Softland/src-store/softland/store/gate/decision.clj#L1112-L1125)) already guarantees **100% of `Taken` acts are kept whole in `$$things`**.
     2. If an external/task-scaling `*judged-depot` is kept, populate it strictly via the **Committed-State Tail pattern** (`$rama-pitfalls` #2 & #11): a `TaskGlobalObject` ticker reads **already-committed** `$$line` + `$$things` rows in `line-seq` order, appends to `*judged-depot` (`:append-ack`), and advances a durable cursor after ack (`$rama-pitfalls` #13). Because committed `$$line` rows never change verdict or `base-point`, `[lane line-seq]` dedupe is then 100% sound.

### 1.3 Cross-Task `:base` Lag (`p_task < required_p`), Genesis Race, & Why Naive `max(task_base_p, line_prev_base_p)` Forges Policy

Rama commits a microbatch task-by-task, not simultaneously across all `N` tasks ([microbatch_gate.clj#L88-L95](file:///mnt/data/projects/Softland/src-store/softland/store/module/microbatch_gate.clj#L88-L95)); when a commit retries on some tasks, [store/README.md#L384-L386](file:///mnt/data/projects/Softland/src-store/softland/store/README.md#L384-L386) measured **3.4 seconds** of inter-task visibility skew.

Four cases arise where a task's local `:base` replica `task_base_p` can lag:
1. **Cold-boot / Genesis Race (`task_base_p == nil`):** A non-`:base` act arrives on `task(L)` before `:base`'s genesis microbatch (`p = 0`) has committed on `task(L)`. Stamping `0` or `nil` would bypass `:base`'s day-1 `A6` cluster limits and sign-in verifiers.
2. **Cross-Lane `:base` Witness Skew (e.g., 1-use invite on `:base`, [L40](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L40)):** Alice consumes a single-use invite on `:base` (`task(:base)` commits `p = 42` and `answer-by-act-id` returns `:accepted`), then immediately submits her lane-birth act to `task(:person.alice)` citing witness `p_w = 42` while `task(:person.alice)` is still at `task_base_p = 41`.
3. **Task Migration / Depot Handover ([src-store/README.md#L1469-L1501](file:///mnt/data/projects/Softland/src-store/README.md#L1469-L1501)):** A lane previously judged at `line_prev_base_p = 42` moves to a task or replica currently at `task_base_p = 41`.
4. **Read-Side `home`-Task Skew ([read_path/sources.clj#L55](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/sources.clj#L55)):** `read_path` reads `:base` (`$$microbatch-facts`) using `routing-id = home` (`task(home)`). If `Ben` (`home = :ben-notes`, `p_home = 41`) reads `[:ben-notes :asha-draft :base]` where `:asha-draft` already judged an act at `base-point = 42` on `task(:asha-draft)`, `Ben` reads `:asha-draft` at `42` alongside `:base` rules from `41`!

> [!CAUTION]
> **Why `base_point := max(task_base_p, line_prev_base_p)` is UNSAFE when `task_base_p < required_p`:**  
> If `required_p = 42` and `task_base_p = 41`, the colocated `$$microbatch-facts` on that task still hold `:base`'s policy rows from **`p = 41`** (for example, *before* a compromised OIDC key was revoked at `p = 42`). Stamping `max(41, 42) = 42` while evaluating `p = 41`'s rows **forges a false audit record** claiming `p = 42` judged the act and violates §2.2 #2 (*no `:base` policy rollback*).

**Exact Mended Write & Read Barrier Conditions:**
- **Write-Side Gate Barrier (inside `walk/decide` on `task(lane)`, zero yield):**
  Let `required_p = max(line_prev_base_p, witness_min_base_p)` (where `line_prev_base_p` lives in `$$streaming-task[:last-base-point lane-text]`, defaulting to `0`).
  - If `lane != :base` and `task_base_p == nil`: refuse `:base-not-ready`.
  - If `lane != :base` and `task_base_p < required_p`: refuse transiently `:base-replica-behind` (domain state and `line_prev_base_p` unchanged; caller retries under a fresh `act-id` once the microbatch propagation window closes, matching `src-store`'s standard refusal-retry contract in [MODEL.md#L236-L238](file:///mnt/data/projects/Softland/src-store/MODEL.md#L236-L238)).
  - **What `$$answers` and `$$line` record on `:base-not-ready` / `:base-replica-behind` (preserving monotonic `base-point`, §2.2 #2):** Neither readiness refusal evaluated `:base` policy; stamping `task_base_p` (`nil`, `0`, or `41 < 42`) onto `$$line` would record a regressed `base-point` on the line (`41 < 42`, violating §2.2 #2!). Because Rama `fixed-keys-schema` permits absent optional keys ([tables.clj#L27](file:///mnt/data/projects/Softland/src-store/softland/store/record/tables.clj#L27), just as `:time` is omitted on `:no-door-time` in [rows.clj#L66-L69](file:///mnt/data/projects/Softland/src-store/softland/store/record/rows.clj#L66-L69)), pre-judgment readiness refusals (`:base-not-ready`, `:base-replica-behind`) **omit `:base-point` and `:rule-digest`** (leaving both keys absent in `$$answers` and `$$line`, or setting `:rule-digest` to a fixed `"waist1/pre-policy-barrier"` sentinel with `:base-point` absent) and do **not** touch `$$streaming-task[:last-base-point lane-text]`. Every judged act on `$$line` that carries a `:base-point` is therefore strictly monotonic (`p_k >= p_{k-1}`).
  - Otherwise (`task_base_p >= required_p`, which **always holds in steady state on a fixed task without future cross-task witnesses** because `task_base_p` on `T_L` is monotonic): evaluate under `p = task_base_p`, record `:base-point p` and `:rule-digest d` in `$$answers` and `$$line`, and write `$$streaming-task[:last-base-point lane-text] = p`.
- **Read-Side Skew Barrier:**
  `lane-rights` on each lane `L_i` returns `:last-base-point` alongside `:read-set`, and on `:base`'s `home` replica returns `p_home`. Whenever `p_home < max_{L_i in visible lanes}(last_base_point(L_i))`, `read-path` re-routes `:base` selects/proxies for that read from `routing-id = home` to `routing-id = :base` (the deciding task, guaranteed `p_deciding >= all replicas`), closing the read-side skew window in **1 round trip with zero `Thread/sleep`**.

### 1.4 Non-Gapping `Refused` Acts (`S33`, Line 4) vs `src-store/` Stamp Numbering

In `src-store` today, `stamp/next-stamp` ([gate/stamp.clj#L5-L10](file:///mnt/data/projects/Softland/src-store/softland/store/gate/stamp.clj#L5-L10), [gate/walk.clj#L102](file:///mnt/data/projects/Softland/src-store/softland/store/gate/walk.clj#L102)) assigns one gapless per-lane integer `0, 1, 2, ...` to **both accepted and refused acts**, writes it into `:stamp` on every `fact-row` ([rows.clj#L113](file:///mnt/data/projects/Softland/src-store/softland/store/record/rows.clj#L113)), and returns it in `place-answer` ([read_path/answer.clj#L98](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/answer.clj#L98)). Under `$design-pitfalls` Q1 & Q2 ([SKILL.md#L53-L63](file:///mnt/data/projects/Softland/.agents/skills/design-pitfalls/SKILL.md#L53-L63)), **one number (`stamp`) is doing two incompatible jobs**:
1. **Total line decision order** (including `Refused` acts and acts in hidden sibling parts), and
2. **Visible fact/clearance sequence** shown to part readers (where gaps leak exact counts of hidden refused attempts and hidden sibling-part writes!).

**Exact Mended PState Split (parameterized for Call 3):**
- **`line-seq` (`$$task[:last-line-seq lane-text]` -> `$$line["<lane> <19-digit-line-seq>"]`):** Incremented on every `Taken` and `Refused` decision. Indexed per-sender in `$$task[:by-who "<lane> <who> <19-digit-line-seq>"]` ([rows.clj#L411-L413](file:///mnt/data/projects/Softland/src-store/softland/store/record/rows.clj#L411-L413)) so a refused sender can always read and raise her own `Refused` act (`S33`, [read_path/acts.clj#L300-L319](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/acts.clj#L300-L319)) while **never** exposing `line-seq` on fact or index reads (and changing [acts.clj#L112](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/acts.clj#L112) & [acts.clj#L266](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/acts.clj#L266) so non-owner part readers never receive `{:stamp s}` stubs or strangers' refusals).
- **`part-seq` (`$$task[:last-part-seq "<lane> <part>"]`, `(map-schema String Long {:subindex? true :subindex-options {:track-size? false}})`):** Incremented (`1, 2, 3, ...`) **only** when a `Taken` act writes to `(lane, part)` (simplifying to `"<lane>"` if Sid picks Call 3 Branch B [separate lanes]). Refused acts and `Taken` acts in other parts advance `part-seq(lane, part)` by `0` — **zero visible numbering gaps**.

---

## §2 · Seam 2 — Universal Subindexed PStates & Metered Non-Blocking Data Folds (`W2.7`, Line 6)

### 2.1 Partition Alignment & Subindex Depth Analysis

`W2.7` ([00-WAIST-1-AND-WAIST-2.md#L114](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L114)) writes the universal materialized index PState shape as `([part-id index-id key] -> value)`. Against `$rama` ([SKILL.md#L40-L45](file:///mnt/data/projects/Softland/.agents/skills/rama/SKILL.md#L40-L45), [SKILL.md#L64-L74](file:///mnt/data/projects/Softland/.agents/skills/rama/SKILL.md#L64-L74)), `$rama-pitfalls` (#1, #6, #8, #9, #10), and [tables.clj#L8-L31](file:///mnt/data/projects/Softland/src-store/softland/store/record/tables.clj#L8-L31):

1. **Why Partitioning by `part-id` or `[lane-id part-id]` Fails:**
   - Both gates execute on `task(lane-id)` ([module.clj#L89-L90](file:///mnt/data/projects/Softland/src-store/softland/store/module.clj#L89-L90)). Writing a PState partitioned by `part-id` without a `(|hash *part-id)` hop silently writes to the **wrong task partition** (`$rama` [SKILL.md#L67](file:///mnt/data/projects/Softland/.agents/skills/rama/SKILL.md#L67): *"Misalignment is silent — it compiles, runs, and produces wrong results"*).
   - Adding a `(|hash *part-id)` hop splits the `Taken` fact write (`$$facts`) and index fold (`$$indexes`) across **two separate events** (`$rama-pitfalls` #1, [SKILL.md#L63-L79](file:///mnt/data/projects/Softland/.agents/skills/rama-pitfalls/SKILL.md#L63-L79)), destroying read-your-writes `:ack` completion (`$rama-pitfalls` #6, [SKILL.md#L165](file:///mnt/data/projects/Softland/.agents/skills/rama-pitfalls/SKILL.md#L165)) and creating partial-retry split-brain.
   - Therefore, **all index PStates MUST stay colocated on `task(lane-id)`** (and for `:base`, replicated via `(|all)` in `microbatch-gate` alongside `$$microbatch-facts`).

2. **Subindexing Depth & RocksDB Seek Comparison on `task(lane-id)`:**
   In Rama, every top-level key lookup and every `{:subindex? true}` nested level incurs **one RocksDB seek (~0.3–0.5 ms on SSD)**, whereas sequential iteration (`Next`) inside a subindexed sorted map costs **~1–10 µs** (50–100× cheaper, [rama/SKILL.md#L40-L45](file:///mnt/data/projects/Softland/.agents/skills/rama/SKILL.md#L40-L45), [tables.clj#L11-L13](file:///mnt/data/projects/Softland/src-store/softland/store/record/tables.clj#L11-L13)). Conversely, leaving any outer/intermediate map with `>50` unbounded elements **un-subindexed** rewrites the entire nested structure on every write (`$rama-pitfalls` #9, [SKILL.md#L199-L207](file:///mnt/data/projects/Softland/.agents/skills/rama-pitfalls/SKILL.md#L199-L207)).

   | Candidate Schema (placed on `task(lane)`) | Point Read / Write Cost | Range Scan (`k` rows) | O(1) Stale Reset / Drop | Verdict |
   |---|---|---|---|---|
   | **4-level nested subindexed:** `{lane {part {index {key row}}}}` (3 nested `subindex?` maps) | **4 seeks** (~1.2–2.0 ms) | 4 seeks + `k × 5µs` | 3 seeks (`NONE>` at `index`) | **Suboptimal** (2×–4× extra disk I/O per write & query) |
   | **Option A — 2-seek Scope-Subindexed (Recommended):** `{scope-key (map-schema String IndexRow {:subindex? true :subindex-options {:track-size? false}})}` where `scope-key = "<lane> <part> <index>"` | **2 seeks** (~0.6–1.0 ms); 1 write with `termval` | **2 seeks + `k × 5µs`** via `[(keypath scope) (sorted-map-range a b)]` | **1 write:** `[(keypath scope) NONE>]` | **`Stands` (Best balance of submap lifecycle + range scan)** |
   | **Option B — 1-seek Generation-Prefixed Flat Map:** `{"<lane> <part> <index> <gen> <key>" IndexRow}` (matching `facts-by-value` in [tables.clj#L71-L88](file:///mnt/data/projects/Softland/src-store/softland/store/record/tables.clj#L71-L88)) | **1 seek** (~0.3–0.5 ms); 1 write with `termval` | **1 seek + `k × 5µs`** via `(sorted-map-range a b)` | Bump `:gen` in `$$index-status` (dead `<gen>` rows inert or lazily swept) | **`Stands` (Lowest seek latency; trades inert disk bytes on reset)** |

   **Exact Mended Rama PState Declarations (Option A shown; zero `byte[]` fields per [tables.clj#L55-L60](file:///mnt/data/projects/Softland/src-store/softland/store/record/tables.clj#L55-L60)):**
   ```clojure
   (defn index-row-schema []
     (fixed-keys-schema
       {:value          String   ;; canonical EDN text (nil when :tombstone? true)
        :tombstone?     Boolean  ;; true on removal so foreign-proxy emits KeyDiff, never unlabeled KeyRemoveDiff
        :part-seq       Long     ;; contiguous Taken seq of (lane, part) that wrote this entry
        :min-input-seq  Long     ;; earliest (lane, part) input seq folded into this entry
        :max-input-seq  Long     ;; latest (lane, part) input seq folded into this entry
        :perm-epoch     Long     ;; monotonic permission epoch of lane at commit (closes A3 + A4)
        :base-point     Long}))  ;; gate-stamped :base policy point at commit (closes A6 revoke race)

   (defn indexes-schema []
     ;; Top-level key: "<lane-text> <part-text> <index-text>", routed with {:pkey lane}.
     ;; Explicit :subindex? true is mandatory ($rama SKILL.md#L64-L65, $rama-pitfalls SKILL.md#L202)
     ;; so Rama 1.6.0 stores inner entries individually in RocksDB rather than rewriting the submap whole.
     (map-schema String
                 (map-schema String (index-row-schema)
                             {:subindex? true
                              :subindex-options {:track-size? false}})))

   (defn index-status-schema []
     ;; Top-level key: "<lane-text> <part-text> <index-text>", routed with {:pkey lane}
     {String (fixed-keys-schema
               {:code-digest      String
                :edition-digest   String
                :state            Keyword  ;; :live | :catching-up | :stale
                :applied-part-seq Long
                :applied-line-seq Long
                :fault            Keyword})})

   ;; Note: all unbounded per-lane maps inside $$task (:last-line-seq, :last-part-seq,
   ;; :last-base-point, :perm-epoch, :by-who, :consumed-watches) likewise declare explicit
   ;; {:subindex? true :subindex-options {:track-size? false}} (and {:subindex? true} on :owners / :strays sets).
   ```

### 2.2 Task-Thread Stall Isolation, Aggregate Fold Budgets, JVM Compilation Determinism, & Single-Owner Catch-Up

1. **Pre-Gate `BigDecimal` Task-Thread Stall (`False` until patched at [act.clj#L284](file:///mnt/data/projects/Softland/src-store/softland/store/act.clj#L284) & [door/text.clj#L113](file:///mnt/data/projects/Softland/src-store/softland/store/door/text.clj#L113)):**
   - Before any metered tree runs, `act/normal-scalar` ([act.clj#L284](file:///mnt/data/projects/Softland/src-store/softland/store/act.clj#L284)) and `text/scalar-text` ([door/text.clj#L113](file:///mnt/data/projects/Softland/src-store/softland/store/door/text.clj#L113)) call `(.stripTrailingZeros ^BigDecimal x)`. A 65,533-zero decimal under `max-token-text = 65536` ([declaration.clj#L144-L154](file:///mnt/data/projects/Softland/src-store/softland/store/door/declaration.clj#L144-L154)) stalls the single-threaded Rama task thread for **47s in `declaration/check` + 48s in `digest/weighed`** ([src-store/README.md#L2253-L2257](file:///mnt/data/projects/Softland/src-store/README.md#L2253-L2257)), even from an unauthenticated stranger.
   - **Mend:** Bound `BigDecimal` precision/scale (e.g., `(.bitLength (.unscaledValue bd)) <= 256` and `Math/abs(.scale bd) <= 256`) inside `scalar-value?` ([act.clj#L240](file:///mnt/data/projects/Softland/src-store/softland/store/act.clj#L240)) and `feed-leaf!` ([door/text.clj#L567](file:///mnt/data/projects/Softland/src-store/softland/store/door/text.clj#L567)) *before* `.stripTrailingZeros` is ever invoked (or replace `BigDecimal` in core scalars). Also enforce stack-safe iterative AST evaluation (matching [act.clj#L36-L60](file:///mnt/data/projects/Softland/src-store/softland/store/act.clj#L36-L60)'s 1 MiB worker-thread Nippy stack budget).
2. **Non-Throwing Metered Fold & Aggregate Per-Act Budget (`B_act_folds`):**
   - Because any uncaught throw in `streaming-gate` or `microbatch-gate` kills and restarts the Rama worker ([streaming_gate.clj#L46-L50](file:///mnt/data/projects/Softland/src-store/softland/store/module/streaming_gate.clj#L46-L50), [microbatch_gate.clj#L72-L80](file:///mnt/data/projects/Softland/src-store/softland/store/module/microbatch_gate.clj#L72-L80)), `eval-fold` must return pure data `{:ok writes :steps s :bytes b}` or `{:fault reason}`.
   - **Missing Condition Caught (`Unproved` without aggregate cap):** Capping each individual fold at `B_single_fold` is **not sufficient** — 200 active indexes on one part each burning `0.9 × B_single_fold` would still stall the single-threaded task for seconds on one `Taken` act! Waist 1 must enforce **both** a single-fold cap `B_single_fold` **and** a per-act total inline fold cap `B_act_folds` (plus max inline indexes per part, e.g., `16`):
     - If an individual fold returns `{:fault r}`, discard *only* that index's pending writes, set `$$index-status[scope] = {:state :stale :fault r}`, and **commit the `Taken` act normally**.
     - If `B_act_folds` is exhausted before remaining indexes run, mark remaining indexes `:state :catching-up` (leaving their `:applied-part-seq` unchanged) and **commit the `Taken` act immediately**.
3. **Deterministic Background JVM Compilation (`Line 6`, [L49](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L49)):**
   - Background compilation of hot code digests runs on an off-task thread pool inside a `TaskGlobalObject` (`$rama-pitfalls` #11, [SKILL.md#L226-L238](file:///mnt/data/projects/Softland/.agents/skills/rama-pitfalls/SKILL.md#L226-L238)). To preserve bit-exact determinism across `:base`'s `(|all)` replicas and interpreted vs compiled tasks, emitted JVM bytecode **must decrement the exact tree-shape step and byte counters at every AST node** (never wall-clock time or JVM heap sensors).
4. **Single-Owner Incremental Catch-Up & Stale Rebuild (`$rama-pitfalls` #3, [SKILL.md#L113-L121](file:///mnt/data/projects/Softland/.agents/skills/rama-pitfalls/SKILL.md#L113-L121)):**
   - Because **only** `streaming-gate` (and `microbatch-gate` for `:base`) may write `$$indexes` and `$$index-status`, catch-up **cannot** live in a separate topology.
   - **Exact Topology Wiring:** Add `*streaming-index-catchup-depot` (and `*microbatch-index-catchup-depot`), partitioned `(hash-by :lane)`, as a **second `(source> ...)` block inside the same `<<sources` of `streaming-gate` / `microbatch-gate`**.
   - When an owner updates a `:stale` index's `code-digest` (or creates a new index on an existing part), the gate clears `[(keypath scope) NONE>]` in `$$indexes` and sets `:state :catching-up, :applied-part-seq 0, :applied-line-seq -1`. A `TaskGlobalObject` ticker observes `:catching-up` scopes and appends `{:lane L :part P :index I :from-line-seq s}` (`:append-ack`); each catch-up event reads a bounded window (e.g., `32` rows) from `$$line` + `$$things`, folds `Taken` acts of `P` within `B_catchup_turn`, advances `:applied-line-seq` / `:applied-part-seq`, and flips `:state -> :live` once `:applied-part-seq == $$task[:last-part-seq "<lane> <part>"]`.
5. **Single-Part Fold Locality vs Cross-Lane Overlay Discourse Graphs (`Line 2` + `W2.7`):**
   - By `Line 2` (no cross-line mutable reads in gate topologies) and `Line 4` (no cross-part leak without a `release`), a Rama gate-time index fold on `(lane, part)` folds **only `Taken` acts recorded on `(lane, part)`** (including authorized `release` outputs committed into `part`). Cross-lane `K`-deep overlay composition (`W2.2` discourse graphs across `Sid -> Group -> :base`) merges per-`(lane_i, part_i)` subindexed `foreign-proxy` streams reactively in Electric v3 / Missionary at read time.
6. **Off-Turn `>1`-Turn Pure Compute Seam (`W2.7` Condition (c), [L116](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L116)):**
   - Because the single-threaded gate cannot re-run `>1`-turn fuel inline (§2.2 #5), `(input-digest, code-digest -> output-digest)` acts require either **(a)** an operator-key-sealed deterministic compute worker (`Never 1` / Line 2c, $O(1)$ Ed25519 signature check in gate) or **(b)** a sequence of single-turn checkpoint acts each `<= B_turn` steps verified directly by the gate.

---

## §3 · Seam 3 — `foreign-proxy` -> Missionary -> Electric v3 Streaming (Zero Middle-Tier Cache & Closing `A3`, `A4`, `A4-bis`)

### 3.1 Exact Code Audit of `A3`, `A4`, and `A4-bis` in `src-store/` Today

Auditing [read_path.clj](file:///mnt/data/projects/Softland/src-store/softland/store/read_path.clj), [read_path/sources.clj](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/sources.clj), [read_path/lanes.clj](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/lanes.clj), and [read_path/acts.clj](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/acts.clj) reveals how all three push/read leaks operate mechanically:

1. **`A3` — `NONE>` ABA on Permission State ([module/walk.clj#L142-L145](file:///mnt/data/projects/Softland/src-store/softland/store/module/walk.clj#L142-L145), [read_path/sources.clj#L231-L234](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/sources.clj#L231-L234)):**
   - When a default-group permission `P_1` is ended, `walk/decide` removes its entry from `$$permissions-by-holder` via `NONE>` ([walk.clj#L143](file:///mnt/data/projects/Softland/src-store/softland/store/module/walk.clj#L143)).
   - If holder `Ben` starts with an empty run `{}`, is granted `P_1` (`{k_1 10}`), and has `P_1` revoked via `NONE>` (`{}`), the holder-run map returns to `{}` — value-identical (`=`) to its pre-grant state (`sources.clj#L234`: `(= expected (rows/clean-holder-run ...))` matches `(= {} {})`). Any state transitions during the `A -> B -> A` window leave zero monotonic trace in `$$permissions-by-holder`.
2. **`A4` — Post-Revoke Live Push Leak Across Independent `ProxyState` Callbacks ([read_path.clj#L821-L846](file:///mnt/data/projects/Softland/src-store/softland/store/read_path.clj#L821-L846), [read_path/sources.clj#L248-L258](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/sources.clj#L248-L258), [read_path/README.md#L172](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/README.md#L172)):**
   - Even after `src-store`'s 26–28 Nov `lane-rights` `:read-set` stamp check, a live read opens **separate `foreign-proxy-async` handles** for permission rows (`Proxy 1`) and fact/run rows (`Proxy 2`) ([read_path.clj#L406-L410](file:///mnt/data/projects/Softland/src-store/softland/store/read_path.clj#L406-L410)).
   - As [read_path/README.md#L172](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/README.md#L172) notes, *"Rama tells each push by itself"* — Rama provides **no atomic cross-proxy delivery barrier** on the client!
   - **Concrete Exploit Trace on Current `read_path.clj`:**
     1. `Ben` holds live read `id` watching `:vault :secret` (`Proxy 2`) under permission `P_ben` at stamp `10` (`Proxy 1`, `:read-set` expects `P_ben -> stamp 10`).
     2. Owner `Asha` submits an act at stamp `50` revoking `P_ben` **and** writing `{:e :vault :k :secret :v "POST-REVOKE-SECRET"}` (either in one multi-fact act at stamp `50`, allowed by [decision.clj#L30-L35](file:///mnt/data/projects/Softland/src-store/softland/store/gate/decision.clj#L30-L35), or in stamps `50` and `51`).
     3. `Proxy 2` (`:vault :secret`) delivers its callback to `on-callback` -> `on-change` ([read_path.clj#L821](file:///mnt/data/projects/Softland/src-store/softland/store/read_path.clj#L821)) **before** `Proxy 1` (`P_ben` end) fires on the client.
     4. Inside `on-change`, `settle!` reads `known-of` ([read_path.clj#L578-L590](file:///mnt/data/projects/Softland/src-store/softland/store/read_path.clj#L578-L590)): `@Proxy_1` **still holds stamp `10`**, so `snapshot-matches?` ([sources.clj#L248-L258](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/sources.clj#L248-L258)) returns `true` (`:standing = :yes`)!
     5. `after-step!` calls `tell!`, **pushing `"POST-REVOKE-SECRET"` directly to revoked `Ben`**!
   - Additionally, while `:standing` is `:not-known-yet` during an async `lane-rights` re-check, [sources.clj#L410](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/sources.clj#L410) keeps existing fact proxies open in `:sources`.
3. **`A4-bis` — Shared-`:pushes` Middle-Tier Map & Pre-Grant Leak ([read_path.clj#L28-L31](file:///mnt/data/projects/Softland/src-store/softland/store/read_path.clj#L28-L31), [read_path.clj#L494-L535](file:///mnt/data/projects/Softland/src-store/softland/store/read_path.clj#L494-L535), [read_path/acts.clj#L112](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/acts.clj#L112)):**
   - `read_path.clj` holds a process-wide `held` atom ([read_path.clj#L927](file:///mnt/data/projects/Softland/src-store/softland/store/read_path.clj#L927)) whose `:pushes` map keys `ProxyState` instances solely by `source = {:gate :table :lane :routing-id :path}` — **with no `:asker` and no clearance interval**.
   - When `Ben` (granted access at `part-seq = 100`) joins a `source` already opened by `Asha` (owner since `part-seq = 1`), `join!` ([read_path.clj#L514](file:///mnt/data/projects/Softland/src-store/softland/store/read_path.clj#L514)) attaches `Ben` to `Asha`'s live `ProxyState`, and `known-of` hands `Ben` `@push` containing **all pre-grant rows (`part-seq < 100`)** unfiltered (matching [acts.clj#L112](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/acts.clj#L112), where any holder also reads all pre-grant decisions).

### 3.2 Exact Rama `foreign-proxy` Mechanics on Subindexed Maps

Checking `$rama` ([SKILL.md#L64-L74](file:///mnt/data/projects/Softland/.agents/skills/rama/SKILL.md#L64-L74)), `$rama-pitfalls` #8 & #9 ([SKILL.md#L184-L208](file:///mnt/data/projects/Softland/.agents/skills/rama-pitfalls/SKILL.md#L184-L208)), [tables.clj#L55-L60](file:///mnt/data/projects/Softland/src-store/softland/store/record/tables.clj#L55-L60), and [read_path.clj#L848-L870](file:///mnt/data/projects/Softland/src-store/softland/store/read_path.clj#L848-L870):

- **Whole-Submap OOM Hazard:** Even on a `{:subindex? true}` PState `$$indexes`, calling `(foreign-proxy-async [(keypath scope-key)] $$indexes ...)` navigates to the **entire inner submap** as its single watched value! On initial `ResyncDiff`, Rama scans and transfers the entire submap into client heap `@proxy` — stalling the single-threaded task and causing client OOM on large indexes.
- **How to Get True Key-Level `KeyDiff` Streaming:** Every `foreign-proxy-async` path on `$$indexes` **must** narrow inside the subindexed map to either:
  1. **Point watch:** `[(keypath scope-key) (keypath entry-key)]` (2 seeks, 1 `IndexRow`), or
  2. **Bounded sorted range watch:** `[(keypath scope-key) (sorted-map-range from to)]` (or `sorted-map-range-from` with `{:max-amt limit}`), preceded by a bounded `:size` `foreign-select-async` check (`count <= max-places-of-one-run`, as in [read_path.clj#L425-L449](file:///mnt/data/projects/Softland/src-store/softland/store/read_path.clj#L425-L449)).
  On a bounded `sorted-map-range`, Rama initializes `@proxy` with only `[from, to)` (2 seeks + `k` sequential `Next` steps) and streams subsequent single-entry updates as `KeyDiff` (`.getKey`, `.getNewValue`)!
- **Why Deletions Must Use Tombstone `(termval row)` Instead of `NONE>`:** In Rama's diff hierarchy ([read_path.clj#L858-L859](file:///mnt/data/projects/Softland/src-store/softland/store/read_path.clj#L858-L859)), `NONE>` emits a `KeyRemoveDiff` carrying **only `.getKey` and zero row metadata** (no `:perm-epoch`, `:base-point`, or `:part-seq`!). Writing `{:tombstone? true :value nil :part-seq s :perm-epoch E :base-point p}` via `(termval *row)` (matching how `$$facts` already represents retracts in [rows.clj#L100-L101](file:///mnt/data/projects/Softland/src-store/softland/store/record/rows.clj#L100-L101) and [walk.clj#L133](file:///mnt/data/projects/Softland/src-store/softland/store/module/walk.clj#L133)) forces Rama to emit a **`KeyDiff` carrying full epoch metadata**, so even deletions are epoch-gated against `A4`!

### 3.3 Exact Architectural Condition & Missionary / Electric v3 Wiring (Zero Middle-Tier Cache)

#### Necessary & Sufficient Epoch-Barrier Invariant (Closing `A3`, `A4`, `A4-bis`, & `A6` Revocation)

1. **Monotonic Gate-Stamped `:perm-epoch` (`$$task[:perm-epoch lane-text]`, `Long`, never `NONE>`):**
   - Initialized to `0` at lane birth; incremented by `+1` inside `walk/decide` whenever an accepted act mutates any permission (give, in-place change, or end) on `lane`.
   - **Intra-act ordering rule:** If one act both mutates permissions and writes data/index rows, `perm-epoch` increments **first**, so every data/index row (and tombstone) written by that act carries the **post-change `E_new`**.
   - Closes **`A3`**: `perm-epoch` moves `0 -> 1 -> 2` strictly monotonically in $\mathbb{N}$; `NONE>` ABA on `$$permissions-by-holder` can never alias `E = 2` to `E = 0`.
2. **Per-Row Epoch & Input-Clearance Metadata (`IndexRow` / `FactRow`):**
   - Every row carries `{:part-seq s, :min-input-seq s_min, :max-input-seq s_max, :perm-epoch E, :base-point p}`.
   - **Uniform vs Forward-Only Grant Nuance (`Line 4` vs `Line 5`):**
     - Under **full-part-history clearance** (`grant_from = 0`, matching Sid's uniform-clearance note in [src-store/README.md#L1181-L1188](file:///mnt/data/projects/Softland/src-store/README.md#L1181-L1188)), `0 <= min-input-seq` holds identically for all standing readers of `part`.
     - Under **forward-only grants** (`grant_from = S_0 > 0`, `Line 5` option), the predicate **`S_0 <= row.min-input-seq && row.max-input-seq <= grant_to`** prevents `A4-bis` pre-grant leakage on every entry; note that any running fold aggregating facts from `seq < S_0` has `min-input-seq < S_0` and is rightly withheld from a forward-only reader unless folded over windowed/per-item keys.
3. **Per-Subscriber Causal Epoch Barrier (Closing `A4` with 0 Extra Round Trips on Normal Writes):**
   - Each subscriber holds `{:verified-perm-epoch E_v, :verified-base-point P_v, :grant-from S_from, :grant-to (:open | S_rev)}`, obtained from `lane-rights` on `task(lane)` *before* opening `foreign-proxy`.
   - On every incoming `KeyDiff(k, row)` from `foreign-proxy`:
     - **Fast path (99.99% of writes — no permission or `:base` change):** `row.perm-epoch <= E_v && row.base-point <= P_v`. Check `[row.min-input-seq, row.max-input-seq] ⊆ [S_from, grant_to]`; if true, emit immediately into Electric v3 with **zero queries and zero middle-tier cache**!
     - **Barrier path (`row.perm-epoch > E_v` or `row.base-point > P_v`, or proactive `perm-epoch` / `:base` policy proxy tick):** **PARK/HOLD `row` (never emit!)** and invoke single-flight `lane-rights` on `task(lane)` (plus session `:base` standing check whenever `row.base-point > P_v` or `$$microbatch-policy[":base"]` advances on `task(lane)` — so an `A6` `:base` sign-in/session revocation proactively tears down live streams even on write-idle lanes within the microbatch propagation window, [00-WAIST-1-AND-WAIST-2.md#L39](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L39)):
       - If **revoked** at `S_rev` (or session invalid under `:base` point `P_1`): **drop `row`**, emit `{:revoked true}`, and immediately cancel/close all `ProxyState` handles! Even if `Proxy 2` beat `Proxy 1` across the network, `"POST-REVOKE-SECRET"` had `row.perm-epoch = E_1 > E_v` and **cannot pass the barrier (`A4` impossible)**.
       - If **still standing** at `(E_1, P_1)`: advance `E_v := E_1, P_v := P_1` and flush held rows within `[S_from, :open]`.

#### Concrete Missionary (`b.46`) -> Electric v3 (`v3-alpha-20260519.115706-45`) Flow Wiring

```clojure
(defn- open-proxy-async!
  "Non-blocking foreign-proxy-async acquisition with mid-flight cancellation safety
   (matching read_path.clj#L406-L410,L537-L545 and $electric-docs SKILL.md#L33-L34)."
  [closed? the-path pstate pkey callback-fn on-error!]
  (let [^CompletableFuture fut
        (rama/foreign-proxy-async the-path pstate {:pkey pkey :callback-fn callback-fn})]
    (.whenComplete fut
      (reify java.util.function.BiConsumer
        (accept [_ proxy thrown]
          (cond
            thrown      (on-error! thrown)
            (.get ^AtomicBoolean closed?)
            (try (rama/close! proxy) (catch Throwable _ nil))))))
    fut))

(defn- close-future-proxy! [^CompletableFuture fut]
  (.thenAccept fut
    (reify java.util.function.Consumer
      (accept [_ proxy]
        (when proxy (try (rama/close! proxy) (catch Throwable _ nil)))))))

;; Per-mount scoped Missionary flow (ZERO shared middle-tier :pushes cache)
(defn part-index-deltas
  "Streams verified {entry-key -> (IndexRow | :tombstone)} patches for one asker
   over [(keypath scope-key) (sorted-map-range from to)] on task(lane)."
  [pstate-indexes pstate-task pstate-base-policy lane-rights-q session-check
   {:keys [asker lane part index-id from to max-range]}]
  (m/ap
    ;; 1. Non-blocking standing & bounded-size check BEFORE allocating any ProxyState slot
    (let [scope (str (id-text lane) " " (id-text part) " " (id-text index-id))
          init  (m/? (check-rights-and-size lane-rights-q pstate-indexes pstate-base-policy
                                            lane part asker scope from to max-range))]
      (if (not= :yes (:standing init))
        {:denied (:standing init)}
        ;; 2. Non-blocking m/observe opens 3 colocated async proxies on task(lane):
        ;;    (a) subindexed data range, (b) lane :perm-epoch, (c) colocated :base :policy-point
        ;;    (so A6 :base sign-in revocations cut off write-idle lanes too!).
        (let [state (atom {:perm-epoch (:perm-epoch init)
                           :base-point (:base-point init)
                           :grant-from (:grant-from init)
                           :grant-to   :open
                           :held-diffs {}})]
          (m/?>
            (m/relieve merge ;; Non-blocking associative key-patch conflation under WS backpressure!
              (m/observe
                (fn [emit!]
                  (let [closed? (AtomicBoolean. false)
                        on-err! (fn [t] (when-not (.get closed?) (emit! {::proxy-error t})))
                        f-data  (open-proxy-async!
                                  closed?
                                  [(path/keypath scope) (path/sorted-map-range from to)]
                                  pstate-indexes lane
                                  (fn [new-map diff _old]
                                    (when-not (.get closed?)
                                      (emit-raw-key-diffs! emit! new-map diff)))
                                  on-err!)
                        f-epoch (open-proxy-async!
                                  closed?
                                  (path/keypath :perm-epoch (id-text lane))
                                  pstate-task lane
                                  (fn [new-ep _diff _old]
                                    (when-not (.get closed?)
                                      (emit! {::epoch-tick new-ep})))
                                  on-err!)
                        f-base  (open-proxy-async!
                                  closed?
                                  (path/keypath ":base")
                                  pstate-base-policy lane
                                  (fn [new-pol _diff _old]
                                    (when (and new-pol (not (.get closed?)))
                                      (emit! {::base-tick (:base-point new-pol)})))
                                  on-err!)]
                    ;; Non-blocking teardown runs immediately on Electric unmount, disconnect, or mid-acquisition cancel
                    (fn cleanup! []
                      (when (.compareAndSet closed? false true)
                        (close-future-proxy! f-data)
                        (close-future-proxy! f-epoch)
                        (close-future-proxy! f-base))))))))))))))
```

*(Downstream of `m/relieve merge`, an `m/ap` stage checks each batch's `max(:perm-epoch)` / `::epoch-tick` and `max(:base-point)` / `::base-tick` against `@state`: batches within `(:perm-epoch @state)` and `(:base-point @state)` filter by `[min-input-seq, max-input-seq] ⊆ [grant-from, grant-to]` and emit straight to `e/input`; any epoch, `:base` tick, or `::proxy-error` exceeding `@state` parks data diffs and awaits `(m/? (recheck-rights-and-session ...))` before either advancing `@state` or terminating and closing all three `ProxyState` futures!)*

#### Electric v3 `incseq` vs Key-Delta Seam & `pstate.proxy.limit` Scaling Boundary

1. **Avoiding Hidden $O(N)$ Rescans in Electric v3 ([electric-docs/SKILL.md#L100-L116](file:///mnt/data/projects/Softland/.agents/skills/electric-docs/SKILL.md#L100-L116)):**
   - On checked Electric `v3-alpha-20260519.115706-45`, `e/diff-by` takes a full sequential collection and rescans it in **$O(N)$** to compute positional `incseq` permutations — it **does not** consume `{entry-key -> delta}` maps!
   - Therefore:
     - **For Softland WebGPU / spatial renderers & `W2.6` watching agents:** Consume `(e/input (part-index-deltas ...))` **directly as `{entry-key -> delta}` batches** across `e/server -> e/client`, updating GPU instance slots in **$O(|\Delta|)$** without `e/diff-by` or positional permutation churn ([electric-docs/SKILL.md#L114-L116](file:///mnt/data/projects/Softland/.agents/skills/electric-docs/SKILL.md#L114-L116)).
     - **For Electric `e/for` tables:** Translate `{entry-key -> delta}` into `incseq` diffs inside a per-flow sorted-key order-statistic tree in **$O(|\Delta|\log N)$** rather than passing `(vals @proxy)` into $O(N)$ `e/diff-by`.
2. **Quantitative `pstate.proxy.limit` Boundary Without `:pushes` Sharing ([module.clj#L58-L70](file:///mnt/data/projects/Softland/src-store/softland/store/module.clj#L58-L70), [read_path/README.md#L305-L331](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/README.md#L305-L331)):**
   - Each open `ProxyState` takes 1 of `20,000` slots per PState per task (`pstate.proxy.limit`, [module.clj#L70](file:///mnt/data/projects/Softland/src-store/softland/store/module.clj#L70)) and adds ~6–12 µs per write on watched keys ([read_path/README.md#L324-L328](file:///mnt/data/projects/Softland/src-store/softland/store/read_path/README.md#L324-L328)).
   - Because `:base` is `|all`-replicated across all `N` tasks, `:base` index proxies route via `{:pkey viewer-home}` (provided `p_home >= max_seen_base_p`) and scale across `N × 20,000` slots.
   - For a **single hot public streaming lane** exceeding ~5,000 concurrent viewers on one task, zero-cache fan-out can optionally share a **stateless Missionary `m/stream` multicast** keyed strictly by **`[lane part verified-perm-epoch grant-from grant-to scope from to]`** (holding zero rows once the last subscriber cancels, and **never** mixing distinct clearance spans so `A4-bis` remains impossible).

---

## §4 · Open Branch Matrix for Sid's Calls (`§2.2` & `Calls 1–7` — None Settled Here)

Per Cold-Room Rule 4, every open architectural call is left for Sid with its exact Rama / `src-store` / Electric v3 seam implications:

| Open Call | Branch A (Page's Converged Proposal) | Branch B (Alternative Branch) | Stack Seam Cost & Break Condition |
|---|---|---|---|
| **Call 1** ([L153](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L153)) | Metered evaluator at gate + record `(verdict, rule-digest, base-point)` in `answers` & `line`. | Fixed Clojure gate rules versioned by act `:version` ([src-store/README.md#L997-L1009](file:///mnt/data/projects/Softland/src-store/README.md#L997-L1009)). | **Branch A** enables zero-deploy validators/folds & non-frozen editions (`A7`), but drops raw 2-depot `StoreAgain` replay (requiring `$$line`+`$$things` migration) and requires `[:policy-point]` `|all` replication + `B_act_folds` cap. **Branch B** preserves raw 2-depot `run-again` today, but requires a Clojure redeploy for every new grammar/validator/index ([01-SEED-PROSE.md#L43-L45](file:///mnt/data/projects/Softland/proofs/gemini/01-SEED-PROSE.md#L43-L45)). |
| **Call 2** ([L155](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L155)) | ~15-node tagged AST in Waist 1 + `:base` Clojure-to-tree compiler (`W2.3`). | Evaluate a Clojure subset directly in Waist 1. | **Branch A** makes tree-shape step/byte metering & AST-instrumented JVM bytecode compilation trivial and stack-bounded on 1 MiB Rama worker threads ([act.clj#L44-L57](file:///mnt/data/projects/Softland/src-store/softland/store/act.clj#L44-L57)), provided Waist 1 exposes native SHA-256 / signature / voucher primitives so tree code doesn't burn fuel hashing bytes. **Branch B** avoids bootstrapping a compiler in `:base` data, but widens Waist-1 Clojure surface and macro/reader edge cases. |
| **Call 3** ([L157](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L157)) | One `lane` owning named `part`s (`private`, `export`, `inbox`, custom). | Every distinct reader-set is its own separate `lane`. | **Branch A** keeps cross-part transactions on one lane atomic in **one single-task Rama event** (`task(lane)`), requiring split `line-seq` vs `part-seq(lane, part)` and `scope-key = "<lane> <part> <index>"`. **Branch B** reuses `src-store`'s 1-clearance-per-lane `lane-rights` model (still needing `line-seq` vs `taken-seq` so `Refused` acts don't gap stamps!), but cross-part writes (`private` + `export`) become **two unlocked lines across different Rama tasks** with zero cross-lane write atomicity (`$rama-pitfalls` #1). |
| **Call 4 & Call 5** ([L159-L161](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L159-L161)) | `A5`, `S73`, `S72` in Waist-1 Floor (§2.2); `2k > n` + Invite/Open in `:base` data. | Keep `S73` / `S72` or `2k > n` in Waist-2 `:base` data (or `2k > n` in Floor). | Either way, `src-store` must fix `floor` in [declaration.clj#L113-L122](file:///mnt/data/projects/Softland/src-store/softland/store/door/declaration.clj#L113-L122) (`:facts 1` blocks multi-fact governance handovers!) and preserve `:lent-from` on ended rows in [chain.clj#L120-L137](file:///mnt/data/projects/Softland/src-store/softland/store/gate/chain.clj#L120-L137). In **Branch A**, `$$task[:owners]` enforces `>1` owner co-signing when `|owners| >= 2` (`S73`) and sticky terminal `:closed` (`S72`). In **Branch B**, hostile lane overrides can revert to 1-of-`n` owner removal ([decision.clj#L397](file:///mnt/data/projects/Softland/src-store/softland/store/gate/decision.clj#L397)). |
| **Call 6a** ([L164](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L164)) | 1 key per person outside the line (sibling physical seam). | 1 cluster-wide secret key **vs.** external link table ([src-store/README.md#L396-L410](file:///mnt/data/projects/Softland/src-store/README.md#L396-L410)). | Because `*streaming-depot`, `*microbatch-depot`, and `$$things` are **never trimmed** ([module.clj#L26-L32](file:///mnt/data/projects/Softland/src-store/softland/store/module.clj#L26-L32)), any plain or cluster-key-hashed email inside an act stays linkable forever if the cluster key lives. **Per-person external vault** or **external link table** (never putting email bytes in acts at all, matching 9 Oct `?4 A`) erases linkability without depot rewrite; note that `foreign-proxy` must store ciphertext/commitments as hex `String`, never `byte[]` ([tables.clj#L55-L60](file:///mnt/data/projects/Softland/src-store/softland/store/record/tables.clj#L55-L60)). |
| **Call 6b** ([L165](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L165)) | Every write records `:based-on` (`seen`) + optional CAS (`:replaces`), LWW default + conflict view. | Strict CAS required on every replace, or LWW without conflict retention. | `src-store` already accepts `:based-on` + optional `:replaces` CAS ([act.clj#L89-L100](file:///mnt/data/projects/Softland/src-store/softland/store/act.clj#L89-L100), [decision.clj#L507-L513](file:///mnt/data/projects/Softland/src-store/softland/store/gate/decision.clj#L507-L513)), **but** `$$facts` currently overwrites the single place row ([tables.clj#L50-L69](file:///mnt/data/projects/Softland/src-store/softland/store/record/tables.clj#L50-L69)), discarding sibling concurrent values! Raising conflicts at read time requires either a bounded sibling set in `$$facts` or folding conflict branches into a `W2.7` index PState. Also `:based-on` fact-ids naming hidden parts must be redacted for readers lacking clearance on those parts (`Line 4`). |
| **Call 7** ([L167](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L167)) | Adopt Two-Waist 7-line base after §4 obligations close. | Turn/revise specific lines or Floor placements first. | Purely Sid's scope call; no code or `src/proposal/` touched before his word. |

---

## §5 · Full `$rama-pitfalls` & `$design-pitfalls` Protocol Audit

### 5.1 Minimum Rama Inventory (Mended Stack Seam Architecture)

```text
depots:
  *streaming-depot               -> (hash-by :lane) -> arrived act envelope {:act-id :door-time ...}
  *microbatch-depot              -> (hash-by :lane) -> arrived :base act envelope
  *streaming-index-catchup-depot -> (hash-by :lane) -> bounded catch-up cursor {:lane :part :index :from-line-seq}
  *microbatch-index-catchup-depot-> (hash-by :lane) -> bounded :base catch-up cursor

topologies:
  streaming-gate  -> stream (:start-from :beginning, :retry-mode :all-after) -> 2 source> blocks (*streaming-depot, *streaming-index-catchup-depot)
  microbatch-gate -> microbatch (:start-from :beginning) -> 2 source> blocks (*microbatch-depot, *microbatch-index-catchup-depot) + (|all) replica fan-out
  door-reads      -> query topologies: "answer-by-act-id", "depot-of-lane", "lane-rights" (single-task |hash -> |origin, 0 yields)

PStates (each 2x: $$streaming-* owned ONLY by streaming-gate; $$microbatch-* owned ONLY by microbatch-gate):
  $$*-answers, $$*-line, $$*-things -> on task(lane) alone; carry (:verdict, :rule-digest, :base-point)
  $$*-task                          -> on task(lane) alone; subindexed :last-line-seq, :last-part-seq, :last-base-point, :perm-epoch, :owners, :by-who, :consumed-watches, :strays
  $$*-facts, $$*-facts-by-value, $$*-permissions-by-holder -> task(lane) for streaming; (|all) every task for microbatch; rows carry (:part-seq, :perm-epoch, :base-point)
  $$*-indexes, $$*-index-status     -> task(lane) for streaming; (|all) every task for microbatch; scope-key -> subindexed {entry-key -> IndexRow}
  $$microbatch-policy               -> owned by microbatch-gate, copied via (|all) to every task; {":base" {:base-point Long :policy-digest String}}

partitioners:
  streaming-gate  : ZERO partitioners (1 task = 1 atomic event for decision + inline Taken index folds)
  microbatch-gate : decision + inline folds on task(:base), then ONE (|all) copying facts, by-value, holder-perms, indexes, index-status, and :policy-point to tasks != deciding-task

external actors:
  TaskGlobalObject (JVM hot-digest compiler + committed-state catch-up/archive ticker), off-turn W2.6 agents & W2.7(c) compute workers, Electric v3 server/client

foreign clients:
  door: foreign-append! (:ack on streaming, :append-ack on microbatch), foreign-invoke-query ("answer-by-act-id", "depot-of-lane")
  Electric/Missionary read seam: foreign-invoke-query-async ("lane-rights"), foreign-select-async (:size guard), foreign-proxy-async (per-mount m/observe with close! on unmount + :perm-epoch/:base-point barrier)
```

### 5.2 15-Section `$rama-pitfalls` Verdict Block

```text
RAMA-PITFALLS VERDICT for 00-WAIST-1-AND-WAIST-2 (Unmended Page -> Mended Seam Design)

  1. EVENT BOUNDARY & HOP RETRY : FAIL unmended (`W2.7` `[part-id index-id key]` misaligns with `(hash-by :lane)` or adds a `|hash` hop breaking single-event atomicity, `rama/SKILL.md#L67`, `rama-pitfalls#L63-L79`) -> PASS mended (all `$$facts`, `$$line`, `$$indexes`, `$$index-status` writes share `task(lane)` with 0 hops in `streaming-gate` and atomic microbatch `|all` in `microbatch-gate`).
  2. SIDE-EFFECT RETRY TRACE    : FAIL unmended (Line 37's optional inline rebuild-depot append persists across failed PState commits, causing `(Taken, p_1)` vs `(Refused, p_2)` split-brain on retry, `rama-pitfalls#L84-L100`) -> PASS mended (zero inline depot appends in gates; optional archive tails already-committed `$$line`+`$$things` via `TaskGlobal`).
  3. PSTATE & MODULE OWNERSHIP  : FAIL unmended (stale index recovery left unspecified; separate catch-up topology writing `$$indexes` violates single-owner rule, `rama-pitfalls#L113-L121`) -> PASS mended (`*index-catchup-depot` runs as a second `source>` block inside the single owning gate topology; `streaming-gate` only reads `$$microbatch-policy`/`$$microbatch-facts`).
  4. BACK-ARROW CHECK           : PASS (off-turn `W2.6` agents and `W2.7(c)` compute workers observe committed PStates and submit acts back through depots; UI reads Rama PStates directly with zero middle-tier truth cache, `rama-pitfalls#L130-L140`).
  5. RETRY IDEMPOTENCE OF IDs   : PASS (`act-id` `[lane uuid]` minted by door before append, `door.clj#L243-L257`; `line-seq`, `part-seq`, `perm-epoch`, and `base-point` guarded behind Step-1 `$$answers[act-id]` dedupe check, `gate/walk.clj#L233-L235`).
  6. ACK & READ-AFTER-WRITE     : PASS mended (`streaming-gate` keeps 0 hops so `:ack` guarantees local `$$facts` + `live` `$$indexes` visibility; `:microbatch` uses `:append-ack` + `answer-by-act-id` poll, `door.clj#L110-L127`, plus read-side fallback to `routing-id = :base` when `p_home < max_seen_base_p`).
  7. STREAM vs MICROBATCH       : PASS (`streaming-gate` for low-latency personal/group lanes with `$$answers` idempotency; `microbatch-gate` for `:base` so `|all` replica copies commit atomically per batch, `microbatch_gate.clj#L146-L190`).
  8. PROXYSTATE PATH SHAPE      : FAIL unmended (watching root of `$$indexes` or `[scope-key]` submap whole causes `RocksDBWrapper` crash / whole-submap OOM, `rama-pitfalls#L185-L193`) -> PASS mended (bounded `[(keypath scope) (sorted-map-range from to)]` after `:size` guard, zero `byte[]` fields per `tables.clj#L55-L60`, non-blocking `foreign-proxy-async` + cancellation-safe `.thenAccept` `rama/close!` in `m/observe` teardown across data, `:perm-epoch`, and colocated `$$microbatch-policy[":base"]`).
  9. SUBINDEXING & BOUNDS       : PASS mended (inner index map `{String IndexRow}` and `$$task` per-lane maps `:last-part-seq`, `:perm-epoch`, `:consumed-watches` are `{:subindex? true}` with explicit `fixed-keys-schema`, zero `{String Object}` rows, `rama-pitfalls#L199-L207`).
 10. HASH DETERMINISM & LOCALITY: PASS (all depots hash by deterministic entity locality key `:lane`, never `:request/id` or `:act-id`, `module.clj#L89-L90`, `rama-pitfalls#L217-L220`).
 11. TASKGLOBAL HANDOFF         : PASS mended (background JVM hot-digest compiler and index-catchup ticker run off-thread in `TaskGlobalObject`; topology calls are non-blocking cache lookups with interpreter fallback, `rama-pitfalls#L226-L238`).
 12. POLICY & DURABLE OUTCOMES  : FAIL unmended (`BigDecimal` 47s stall at `act.clj#L284` & `door/text.clj#L113`, plus unbounded sum of per-index fold steps on 1 act) -> PASS mended (pre-strip `BigDecimal` bit/scale cap + `B_act_folds` aggregate turn cap + durable `Refused` outcomes in `$$line`).
 13. LIFECYCLE & DUPLICATE IDs  : PASS mended (Step-1 `$$answers` check prevents duplicate replay; `task_base_p >= required_p` barrier prevents `:base` rollback; `$$task[:consumed-watches]` makes single-fire watch consumption sticky; `S72` lane closure is a sticky terminal, `rama-pitfalls#L274-L280`).
 14. UNTRUSTED OBS & POISON REC : PASS (`stray-reason` + `declaration/check` + non-throwing `eval-tree` catch all malformed records before destructuring, turning every fault into data rather than a worker-killing throw, `declaration.clj#L712-L741`, `rama-pitfalls#L286-L291`).
 15. RUNTIME PROBE & TEST BAR   : NEEDS-PROBE (§4 Obligation 3: paired Lean + Rama `test.check` IPC probes must test cross-task `p_home < max_seen_base_p` skew, same-act revoke+secret `A4` race across two `ProxyState` handles, `B_act_folds` cap + `*index-catchup-depot` recovery, and `BigDecimal` DoS inputs).

OVERALL: UNSAFE-AS-DESIGNED (unmended `00-WAIST-1-AND-WAIST-2.md` prose) -> READY-TO-SPEC/PROTOTYPE (with §§1–3 mends, pending Sid's §2.2 + Calls 1–7 turns).
```

### 5.3 `$design-pitfalls` Conflation Check ([design-pitfalls/SKILL.md#L51-L114](file:///mnt/data/projects/Softland/.agents/skills/design-pitfalls/SKILL.md#L51-L114))

1. **Q1 & Q2 — One number (`stamp`) doing two jobs with different visibilities:**
   - *Jobs:* (a) ordering all arrived decisions (`Taken` + `Refused`, across all parts of a lane) in `$$line`, vs. (b) numbering visible facts inside one part for uniform `[grant-from .. grant-to]` reader clearance.
   - *Cost of conflating:* Refused attempts (`S33`) and hidden sibling-part writes create visible gaps (`10 -> 12`) for every part reader ([stamp.clj#L5-L10](file:///mnt/data/projects/Softland/src-store/softland/store/gate/stamp.clj#L5-L10)).
   - *Split:* `line-seq` (per-lane decision log) vs. `part-seq` (per-`(lane, part)` contiguous `Taken` sequence).
2. **Q1 & Q2 — One pin doing two jobs (`base-point` vs. `builds-on` channel/pin):**
   - [00-WAIST-1-AND-WAIST-2.md#L38](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L38) and [L72](file:///mnt/data/projects/Softland/proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md#L72) **correctly split** cluster-binding `base-point` (`B3`, monotonic at gate) from voluntary `builds-on` shared-ground pin/channel (`W2.2`, chosen by lane owners) — passing `$design-pitfalls` Q1/Q2 cleanly.
3. **Q1 & Q2 — Shared `:pushes` in `read_path.clj#L494-L535` doing two jobs:**
   - *Jobs:* (a) Rama transport subscription (`ProxyState`), vs. (b) authorization-checked view state handed to distinct callers.
   - *Split:* Per-mount `m/observe` `ProxyState` gated by `(verified-perm-epoch, verified-base-point, [grant-from, grant-to])` — zero cross-clearance sharing.
4. **Q4, Q5, & Q6 — What write-time must record vs. what read-time composes:**
   - At write time ("one present moment" at the gate), an act must record `(verdict, rule-digest, base-point)` and stamp rows with `(part-seq, min/max-input-seq, perm-epoch, base-point)` because none of those can be reconstructed after rules or permissions mutate. Cross-lane `K`-deep overlay resolution and cycle diagnostics (`W2.2`, `W2.7`) need **not** be fixed at write time and compose cleanly at read time across per-part reactive streams.
