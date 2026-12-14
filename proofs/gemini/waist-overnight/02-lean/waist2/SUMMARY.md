# Waist 2 Lean 4 Constructive Formalization — Summary & Verification Audit (Post-Red-Team Hardened)

**Toolchain:** Pure Lean 4 (`leanprover/lean4:v4.36.0`, zero Mathlib, zero external Lake packages)
**Directory:** `/mnt/data/projects/Softland/proofs/gemini/waist-overnight/02-lean/waist2/`
**Build & Audit Status:** `lake build` PASS (**24/24 jobs, 0 errors, 0 warnings**), `lake env lean Waist2/Verify.lean` PASS — **0 `sorry`, 0 `admit`, 0 custom axioms, 0 `unsafe`/`partial`/`implemented_by`, 0 `native_decide` / `Lean.ofReduceBool`** across **9,825 lines** of Lean 4, **23 constructive AST seed programs**, and **66 kernel-checked main theorems** (**60 universal `∀` theorems** + **6 explicitly labeled single-witness/counterexample kernel checks**), closing **all 12 blind red-team findings (`W2-1`–`W2-12`) + Axis 2 gaps** with **zero new core ops and zero new host hooks**.

---

## 1. Exact Verified Tagged-Tree Op Table (15 Core Ops + 1 Explicit `ExtraOp`)

Implemented in [Waist2/TreeEval.lean](file:///mnt/data/projects/Softland/proofs/gemini/waist-overnight/02-lean/waist2/Waist2/TreeEval.lean) as a purely structurally recursive, dual-budgeted (`fuel` + `byteBudget`) small-step frame-stack evaluator (`stepFuel`, `step`, `stepBytes`, `runWait`, `eval`). **Zero domain mega-ops** (no `op_resolve_inherit`, `op_quorum_check`, `op_strip_vouchers`, etc.).

| # | AST Node (`Expr`) | Class | Metering & Semantics (`W2-2`, `W2-6`, `W2-12` Hardened) |
| :-: | :--- | :--- | :--- |
| 1 | `lit (v : Val)` | Core | Constant literal; allocates `v.valSize` bytes |
| 2 | `var (x : String)` | Core | Lexical variable lookup in `Locals` |
| 3 | `letE x rhs body` | Core | Lexical binding |
| 4 | `ifE cond thenE elseE` | Core | Boolean conditional branch |
| 5 | `pair a b` | Core | Cons/pair constructor; charges `1 + a.valSize + b.valSize` fuel AND `1 + a.valSize + b.valSize` bytes (`W2-2`) |
| 6 | `fst e` | Core | Pair head / left projection (faults on non-pair) |
| 7 | `snd e` | Core | Pair tail / right projection (faults on non-pair) |
| 8 | `tagOf e` | Core | Runtime tag (`"nil" \| "bool" \| "nat" \| "str" \| "pair" \| "voucher"`) |
| 9 | `eq a b` | Core | Structural equality; charges `1 + min a.valSize b.valSize` fuel (`W2-2`) |
| 10 | `le a b` | Core | Natural number `≤` comparison (`<`, `>`, `≥` encoded via `ifE`) |
| 11 | `add a b` | Core | Natural number addition (`2k` encoded as `k + k`) |
| 12 | `sub a b` | Core | Saturating natural number subtraction |
| 13 | `div a b` | Core | Natural number integer division; **explicitly faults `.err "div-by-zero"` when `b = 0`** (`W2-12`) |
| 14 | `loop init sv stepE` | Core | Metered bounded state-machine iteration (`(true . nextSt)` continues, `(false . out)` halts) |
| 15 | `host h arg` | Core | Explicit, separated Waist-1 `HostHook` invocation; charges size-proportional fuel (`1 + arg.valSize`) and output `valSize` bytes (`W2-2`) |
| **16** | **`extraEval codeE inE subFuelE`** | **`ExtraOp`** | **Pure-sandboxed (`env.pureSandbox`: `readView := fun _ => none`) metered sub-evaluation of a reified AST under `subFuel` + outer `byteBudget`, charging `1 + inner_stepFuel` outer fuel per inner step and catching sub-`outOfFuel`/`err` cleanly (`W2-2`, `W2-6`)** |

### Exact Expressive Sufficiency Verdict
- **15 core nodes** genuinely suffice (kernel-checked in `core_15_ops_suffice_outside_dynamic_eval`, **zero axioms!**) for **21 of 23** seed programs covering **all of W2.1, W2.2, W2.3, W2.4, W2.5(a)/(a')/(b), W2.6, W2.7(a)/(b), and all of W2.8**. Closing all 12 red-team findings required **0 new ops and 0 new host hooks**.
- **1 explicit `ExtraOp` (`extraEval`, node #16)** is genuinely required **if and only if** Waist-2 programs dynamically execute untrusted reified Waist-2 AST bundles inside `eval` — specifically **W2.5(c)** (`w2_5_check_bucket3`) and **W2.7(c)** (`w2_7_verify_receipt`). Because `Config.sub` executes inner code strictly in `env.pureSandbox` (`readView := fun _ => none`), shares the outer `byteBudget`, and charges outer fuel `1 + inner_stepFuel` per inner step, **determinism, bounded allocation, zero-exfiltration, and Line-4 read-view non-interference all hold unconditionally**.

---

## 2. Exact Discovered Waist-1 Host Hooks (`HostHook`)

Enumerated in [Waist2/Env.lean](file:///mnt/data/projects/Softland/proofs/gemini/waist-overnight/02-lean/waist2/Waist2/Env.lean). Every hook is pure, deterministic, and reads strictly from the caller's `(lane, part, slot)`-scoped Line-4 `EvalEnv`:

| # | `HostHook` | Signature | Capabilities Requiring It | Why It Cannot Live in Pure Tree Ops |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `read-slice` | `(lane . (part . slot)) → (true . val) \| (false . nil)` | W2.1, W2.2, W2.3(c)–(d), W2.4, W2.5(a)–(b), W2.6, W2.7(b), W2.8(a)–(c) | Reads caller's Waist-1 Line-4 pre-sliced view (strictly excluding `Refused` acts and isolating `(lane, part, slot)` scopes, `W2-1`). |
| 2 | `core-primitives` | `nil → List String` | W2.1(a), W2.5(b)–(c) | Publishes Waist 1's active edition primitive list for self-knowledge and Bucket-3 auto-wake. |
| 3 | `digest` | `Val → String` | W2.3(c)–(d), W2.7(c), W2.8(c) | Prefix-free collision-resistant content commitment (canonical bundle digests, salted commitments, receipts, seam witnesses). |
| 4 | `verify-seal` | `(payload . sealTag) → Bool` | W2.4(a)–(c), W2.7(c), W2.8(a)–(c) | Verifies operator boundary signature on auth claims, monotonic clocks, compute receipts, outside observations, and sibling seam witnesses. |
| 5 | `inspect-voucher` | `Val → (true . tuple) \| (false . nil)` | W2.8(a) | Unpacks opaque `Val.voucher` fields `(id, targetLane, targetPart, rights, leaseUntil, singleUse)` locally (`SEAM-1`, `W2-10`). **No `makeVoucher` hook exists**, preventing AST forgery while `tagOf` still lets W2.3's pure 15-op walker strip vouchers at arbitrary depth. |

---

## 3. Red-Team Closure Matrix (`W2-1`–`W2-12` + Axis 2 Upgrades)

| ID | Red-Team Finding | Exact Code Fix | Proved Verification Theorem(s) |
| :--- | :--- | :--- | :--- |
| **W2-1** | Own `Refused` acts polluted `ReadView`; unscoped `readSlice` lookup allowed cross-lane/part key collisions | `WorldEntry.visibleTo` strictly excludes ALL `isRefused = true` entries (own refusals routed to `projectOwnRefusals` for `S33`); `lookupEntries` and every seed strictly match `Val.scopedKey lane part slot` (`Env.lean`, `AstLib.lean`, `SeedsA/B.lean`) | `projectVisibleEntries_ignores_refused`, `projectView_ignores_refused`, `projectView_cross_lane_part_isolated`, `eval_refused_act_invisible` |
| **W2-2** | Step-only meter vulnerable to `O(k)`-fuel `2^k`-node heap bomb; flat-cost `eq`/`digest`/`extraEval` | Dual-budget `eval (fuel byteBudget)` charging `valSize` bytes on allocations, size-proportional fuel on `pair`/`eq`/`host`/`decodeExpr`, and `1 + inner_stepFuel` on `.sub` (`TreeEval.lean`) | `eval_valSize_bounded`, `step_only_meter_vulnerable_to_exp_bomb` *(contrast)*, `eval_pair_bomb_blocked` |
| **W2-3** | `w2_3_promote_check_mended` only stripped `payload`, allowing vouchers in `codeTree`/`deps` and malformed `privOpt` tags | Strips/checks `Val.voucher` across the ENTIRE public bundle `(codeTree, deps, payload)` in BOTH `stripMode = true` and `false`; strictly validates `privOpt` tag ∈ `{"none", "some"}` (`SeedsA.lean`) | `w2_3_promote_mended_integrity` (`Val.containsVoucher outBundle = false` across ALL fields!) |
| **W2-4** | Caller-supplied `inactCfg` allowed `inactWindow = 0` coup and `1-of-5` S73 bypass; `w2_4_quorum_check_sound` only proved `enableFb = false` | Reads authoritative `gov-policy` `(isBase, allowSoleClose, enableFb, inactWin, minWin, enforceS73)` from `(laneId, "meta")`; requires `0 < inactWin ∧ minWin ≤ inactWin`; defaults missing `owner-last-active` to ACTIVE; enforces `S73` against `nOrig` when `enforceS73 = true` (`SeedsA.lean`) | `w2_4_quorum_check_sound` & `w2_4_principal_quorum_sound` *(universal for BOTH `enableFb = false` and `true`!)*, `w2_4_blocks_inact_window_zero_and_s73_1_of_5` |
| **W2-5** | `w2_2_resolve` keyed `explored`/`anc` by `curLane` alone, breaking multi-channel diamonds and historical self-pins | Keys `explored` and `anc` by `(curLane, curPt)` (`SeedsA.lean`) | `w2_2_diamond_self_pin_and_cycle_kernel_checked` *(verifies diamond, self-pin, AND cycle)* |
| **W2-6** | `extraEval` inherited caller's `ReadView` (exfiltration); single-case Bucket-3 falsified by constant `.lit expOut` | `.sub` strictly runs in `env.pureSandbox` (`readView := fun _ => none`); `w2_5_check_bucket3` requires multi-case `(in, out)` suite (`≥ 2` cases) (`TreeEval.lean`, `SeedsB.lean`) | `eval_noReadSlice_invariant`, `w2_5_bucket3_extraEval_zero_exfiltration`, `w2_5_bucket3_rejects_single_case_suite`, `w2_5_bucket3_constant_cannot_falsify_distinct_outputs`, `w2_5_bucket3_falsified_by_waist2_bundle` |
| **W2-7** | `w2_5_route_ask_mended` missed fresh cycles without pre-populated `seen-ask` and trusted caller `relFlag` | Internal-only `transitSeen` (never returned) + persistent `seen-ask` dedupe; authoritative `(origin, "meta", ("release-auth", ...))` lookup (`SeedsB.lean`); hop-fuel timing caveat documented | `w2_5_mended_zero_ttl_opaque`, `w2_5_mended_strips_private_without_release_auth`, `w2_5_mended_fresh_cycle_and_topology_opacity` |
| **W2-8** | `w2_6_watch_splitter` starved when `0 < rem < m` or with dummy `0`-cap watches; trusted caller `isHuman` | Filters `reqCap = 0` watches before counting `m`; non-starving `max 1 (rem / m)` fair share; authoritative `(laneId, "meta", ("principal-kind", wId))` lookup (`SeedsB.lean`) | `w2_6_watch_splitter_budget_conserved_on_eval` *(proves conservation, 0% starvation, AND exact host taint!)*, `w2_6_single_fire_blocks_replay` |
| **W2-9** | `w2_7_index_fold` silently deleted keys on unknown `opKind`; `w2_7_verify_receipt` accepted unsealed fake receipts; tautological `w2_7_overbudget_never_refuses_act` | Explicit `"Put"` vs `"Del"` (ignores unknown `opKind`); `w2_7_verify_receipt` requires `recheck = true` OR operator-sealed `"compute-receipt"`; replaced tautological theorem with direct `eval` theorem (`SeedsB.lean`, `TheoremsB.lean`) | `w2_7_unknown_op_preserves_index`, `w2_7_verify_receipt_sound`, `w2_7_verify_receipt_extraEval_zero_exfiltration`, `w2_7_overbudget_yields_stale_independently` |
| **W2-10** | `VoucherData` lacked `targetPart` (`SEAM-1`); `w2_8_replay_obs` trusted caller `readerClearance`; `w2_8_check_seam_witness` unsealed and trusted caller `prevSeq`/`hasExtKey` | Added `targetPart` to `VoucherData` & enforced in `w2_8_check_voucher`; `w2_8_replay_obs` reads authoritative `reader-clearance`; `w2_8_check_seam_witness` requires operator seal + authoritative `seam-prev-ckpt` + authoritative `vault-ext-key` (`Env.lean`, `SeedsB.lean`) | `w2_8_check_voucher_sound`, `w2_8_check_voucher_rejects_non_voucher`, `w2_8_replay_obs_sound`, `w2_8_check_seam_witness_sound` |
| **W2-11** | `w2_1_discover` ignored declared `deps`; `w2_3_compile` allowed non-string `sym`, voucher quotes, lacked `loop`/`host` | `w2_1_discover` checks declared `deps` against `("base", "export", ("base-dep", d))`; `w2_3_compile` validates `sym` is string, rejects voucher quotes, supports `loop`/`host` (`SeedsA.lean`) | `w2_1_discover_sound`, `w2_3_compile_validates_sym_and_voucher` |
| **W2-12** | `div` by `0` silently returned `0`; unproved seeds (`w2_1_discover`, `w2_1_pin_drift`, `w2_4_signin`, `w2_5_triage`, `w2_7_verify_receipt`); conflating `∀` and `rfl` theorems | `div` by `0` faults `.err "div-by-zero"` (`TreeEval.lean`); added universal `∀` theorems for every previously unproved seed; cleanly split Universal (`∀`) vs Single-Witness (`rfl`) below | `w2_1_discover_sound`, `w2_1_pin_drift_hides_inaccessible_channels`, `w2_4_signin_sound`, `w2_5_triage_sound`, `w2_7_verify_receipt_sound` |

---

## 4. Constructive Executable AST Seed Census (`W2.1–W2.8`, 23 Programs)

Verified programmatically in [Waist2/Seeds.lean](file:///mnt/data/projects/Softland/proofs/gemini/waist-overnight/02-lean/waist2/Waist2/Seeds.lean):

| Capability | Seed AST Program | AST Nodes | Uses `extraEval`? | Waist-1 `HostHook`s Used |
| :--- | :--- | :-: | :-: | :--- |
| **W2.1(a)** | `w2_1_discover` | 212 | `false` | `read-slice`, `core-primitives` |
| **W2.1(b)** | `w2_1_slot_status` | 49 | `false` | `read-slice` |
| **W2.1(c)** | `w2_1_pin_drift` | 119 | `false` | `read-slice` |
| **W2.1** | `w2_1_self_knowledge` | 401 | `false` | `read-slice`, `core-primitives` |
| **W2.2** | `w2_2_resolve` | 309 | `false` | `read-slice` |
| **W2.3(a)** | `w2_3_compile` | 697 | `false` | *(none — pure 15-op AST!)* |
| **W2.3(b)** | `w2_3_strip_vouchers` | 93 | `false` | *(none — pure 15-op AST!)* |
| **W2.3(c)** | `w2_3_promote_check` *(legacy contrast)* | 255 | `false` | `read-slice`, `digest` |
| **W2.3(d)** | **`w2_3_promote_check_mended`** | 283 | `false` | `read-slice`, `digest` |
| **W2.4(a)** | `w2_4_signin_check` | 142 | `false` | `verify-seal`, `read-slice` |
| **W2.4(b)** | `w2_4_quorum_check` | 608 | `false` | `read-slice`, `verify-seal` |
| **W2.4(c)** | **`w2_4_quorum_check_by_principal`** | 789 | `false` | `read-slice`, `verify-seal` |
| **W2.5(a)** | `w2_5_route_ask` *(legacy contrast)* | 259 | `false` | `read-slice` |
| **W2.5(a')** | **`w2_5_route_ask_mended`** | 278 | `false` | `read-slice` |
| **W2.5(b)** | `w2_5_triage` | 215 | `false` | `core-primitives`, `read-slice` |
| **W2.5(c)** | `w2_5_check_bucket3` | 136 | **`true`** | `core-primitives` |
| **W2.6** | `w2_6_watch_splitter` | 320 | `false` | `read-slice` |
| **W2.7(a)** | `w2_7_index_fold` | 251 | `false` | *(none — pure 15-op AST!)* |
| **W2.7(b)** | `w2_7_index_fold_from_view` | 275 | `false` | `read-slice` |
| **W2.7(c)** | `w2_7_verify_receipt` | 98 | **`true`** | `digest`, `verify-seal` |
| **W2.8(a)** | `w2_8_check_voucher` | 172 | `false` | `inspect-voucher`, `read-slice`, `verify-seal` |
| **W2.8(b)** | `w2_8_replay_obs` | 81 | `false` | `verify-seal`, `read-slice` |
| **W2.8(c)** | `w2_8_check_seam_witness` | 127 | `false` | `verify-seal`, `digest`, `read-slice` |

---

## 5. Proved 0-Sorry Theorems (66 Main Theorems — Honestly Separated)

All seed theorems prove properties of the **real AST programs when executed by `eval`** (never separate toy functions). Below we strictly separate **Universal (`∀`) Theorems** from **Single-Witness / Counterexample Kernel Checks (`rfl`)** (closing Axis 2).

### A. Universal (`∀`) Theorems (60 Theorems)

#### Environment & Evaluator Meta-Theorems (`Waist2/Env.lean`, `Waist2/TreeEval.lean`, `Waist2/Seeds.lean` — 19 theorems)
1. `projectVisibleEntries_ignores_refused` — `Refused` acts NEVER enter caller domain visible entries (`W2-1`).
2. `projectView_ignores_refused` — `Refused` acts NEVER enter caller `ReadView` (`W2-1`).
3. `projectView_cross_lane_part_isolated` — inserting entries into any other `(lane, part)` NEVER affects lookups in `(lane, part)` (`W2-1`).
4. `eval_deterministic` — pure determinism of dual-budget `eval`.
5. `eval_zero_fuel` — `eval 0 bytes env loc e = .outOfFuel`.
6. `eval_fuel_strict_decrease` — every `.ok v fl bl` satisfies `fl < fuel ∧ bl ≤ bytes`.
7. `eval_fuel_bound` — exact consumption bounds `1 ≤ fuel - fl ∧ fuel - fl ≤ fuel ∧ bytes - bl ≤ bytes`.
8. `eval_fuel_mono` — dual-budget monotonicity (`eval (fuel + df) (bytes + db) ... = .ok v (fl + df) (bl + db)`).
9. `eval_unique_ok` — result value uniqueness across all `(fuel, bytes)`.
10. `eval_valSize_bounded` — **Universal bounded allocation (`W2-2`)**: every `.ok v fl bl` satisfies `v.valSize ≤ maxLocSize loc + (bytes - bl)` AND `v.leaves ≤ maxLocSize loc + bytes`!
11. `eval_env_congr` — extensional environment congruence.
12. `eval_world_noninterference` — **Line-4 read-view non-interference** (identical value, `fuelLeft`, AND `bytesLeft`).
13. `eval_hidden_entry_invisible` — hidden/above-clearance entries leave `eval` 100% invariant.
14. `eval_refused_act_invisible` — inserting ANY `Refused` act (even caller's own!) into `WorldState` leaves `eval` 100% invariant (`W2-1`).
15. `eval_noReadSlice_invariant` — **Universal `extraEval` pure-sandbox non-exfiltration (`W2-6`)**: any AST with `usesReadSlice = false` (even containing arbitrary `extraEval` calls!) is 100% invariant under arbitrary `env.readView` changes!
16. `decodeExpr_encodeExpr` — exact round-trip AST reification.
17. `step_only_meter_vulnerable_to_exp_bomb` — **Universal `W2-2` contrast**: for ALL `k : Nat`, a pure 15-op AST builds `2^k` leaves in `≤ 40*k + 30` flat steps without `byteBudget`.
18. `eval_pair_bomb_blocked` — **Universal `W2-2` closure**: for ALL `fuel, bytes, k` with `bytes + 1 < 2^k`, dual-budget `eval` NEVER returns `.ok` on `pairBombExpr`.
19. `core_15_ops_suffice_outside_dynamic_eval` — kernel proof (zero axioms!) that all 21 non-dynamic-eval seeds use strictly the 15 core ops.

#### W2.1–W2.4 Universal Theorems (`Waist2/TheoremsA.lean` — 20 theorems)
20. `w2_1_self_knowledge_noninterference` — W2.1 queries are invariant under hidden facts/channels outside caller's Line-4 slice.
21.–23. `w2_1_slot_status_overrides` / `w2_1_slot_status_hides` / `w2_1_slot_status_absent_inherits` (3 theorems) — exact local `Value`/`Hide`/`Inherit` classification.
24. `w2_1_discover_sound` *(NEW `W2-11`/Axis 2)* — exact `runnable` / `missing-prim` / `missing-dep` classification against `env.corePrims` AND scoped `("base", "export", ("base-dep", d))`.
25. `w2_1_pin_drift_hides_inaccessible_channels` *(NEW Axis 2)* — exact drift computation where any inaccessible upstream channel (`readView = none`) NEVER emits an `"ahead"` report.
26. `w2_2_value_wins_over_upstream` — local `Value` wins immediately over any upstream graph.
27. `w2_2_hide_blocks_upstream` — local `Hide` stops inheritance immediately.
28. `w2_3_strip_vouchers_zero_vouchers` — `w2_3_strip_vouchers` ALWAYS outputs `containsVoucher out = false` for ALL `v : Val`.
29. `w2_3_strip_vouchers_preserves_clean` — voucher-free values are preserved identically.
30. `w2_3_compile_validates_sym_and_voucher` *(NEW `W2-11`)* — non-string `sym` ALWAYS returns `("compile-err", "sym-expected-str")`, voucher `quote` ALWAYS returns `("compile-err", "voucher-literal-forbidden")`, and string `sym` decodes cleanly to `.var s`.
31. `w2_3_promote_blocks_hidden_bundle` — knowing a digest grants zero right to promote outside Line-4 read-view.
32. `w2_3_promote_mended_integrity` *(STRENGTHENED `W2-3`)* — for ALL bundles `(codeTree, deps, salt, payload)` and BOTH `stripMode = true/false`, `"ok"` guarantees **whole-bundle** `Val.containsVoucher outBundle = false`, `stripMode = false → Val.containsVoucher rawPub = false`, exact zero-drift `outDig = env.hashFn outBundle = expPubDig`, and exact salted private commitment verification when `privOpt = some expPriv`.
33. `w2_4_signin_sound` *(NEW Axis 2)* — every `"ok"` proves operator seal, active `:base` verifier, unused `reqId`, and non-empty `trusted-creds`.
34. `w2_4_signin_rejects_untrusted_even_if_base_hostile` — hostile `:base` + operator seal still rejected if credential ∉ personal `trusted-creds`.
35. `w2_4_quorum_check_sound` *(STRENGTHENED `W2-4`)* — universal for **BOTH `enableFb = false` AND `enableFb = true`**: proves `2k > n`, `S72`, `allowSoleClose`, `S73` against `nOrig` (when `enableFb = false ∨ enforceS73 = true`) AND `n`, plus sealed clock & `0 < inactWin ∧ minWin ≤ inactWin` when `enableFb = true`.
36. `w2_4_blocks_inact_window_zero_and_s73_1_of_5` *(NEW `W2-4`)* — proves `inactWin = 0` coup AND `1-of-5` fallback takeover (`enforceS73 = true`) can NEVER be `"taken"` for any `(fuel, bytes)`.
37. `w2_4_blocks_2_of_5_coup_and_puppet_stuffing` — proves 2-of-5 owners removing 3 OR stuffing arbitrary puppets `puppets : List Val` can NEVER be `"taken"`.
38. `w2_4_principal_quorum_sound` *(STRENGTHENED `W2-4`)* — universal soundness over deduplicated canonical principal IDs for BOTH `enableFb = false/true`.
39. `w2_4_principal_quorum_blocks_sybil_uuids` — proves Alice's 3-UUID Sybil attack (`u1, u2, u3` vs Bob, Carol) can NEVER be `"taken"` for ANY `enableFb` when `enforceS73 = true`.
40. `w2_4_quorum_intersection` — any two strict-majority subsets `Q1, Q2 ⊆ U` MUST intersect.

#### W2.5–W2.8 Universal Theorems (`Waist2/TheoremsB.lean` — 21 theorems)
41. `w2_5_triage_sound` *(NEW Axis 2)* — exact Bucket 1 / 2 / 3 soundness against `env.corePrims` and scoped catalog.
42. `w2_5_bucket3_wakes_on_deployed_prim` — deployed primitive ALWAYS auto-wakes Bucket-3 asks.
43. `w2_5_bucket3_rejects_single_case_suite` *(NEW `W2-6`)* — `< 2` cases ALWAYS returns `("refused", "need-multi-case-suite")`.
44. `w2_5_bucket3_falsified_by_waist2_bundle` *(STRENGTHENED `W2-6`)* — any AST solving all `≥ 2` cases in `env.pureSandbox` falsifies Bucket-3.
45. `w2_5_bucket3_constant_cannot_falsify_distinct_outputs` *(NEW `W2-6`)* — ANY constant `.lit c` fails on any multi-case suite with two distinct expected outputs (`("stands-needs-code", prim)`).
46. `w2_5_bucket3_extraEval_zero_exfiltration` *(NEW `W2-6`)* — arbitrary private `env.readView` changes leave `w2_5_check_bucket3` 100% invariant (value, fuel, AND bytes!).
47. `w2_5_mended_zero_ttl_opaque` — zero-TTL returns opaque `("hop-limit", askId)` with zero lane names.
48. `w2_5_mended_strips_private_without_release_auth` *(NEW `W2-7`)* — absent `release-auth` ALWAYS strips `privCtx` to `.nil`.
49. `w2_6_single_fire_blocks_replay` — per-lane scoped `consumed-event` ALWAYS returns `("skipped", "already-consumed")`.
50. `w2_6_watch_splitter_budget_conserved_on_eval` *(STRENGTHENED `W2-8`)* — proves `pBud = 0 → []`, `pBud > 0 → sum(child_budgets) ≤ pBud - 1`, `c.depth = curD + 1 ≤ maxD`, **EXACT host-verified taint** (`isHostHuman = true → taint = 0`, `isHostHuman = false → taint = max pTaint evClr`), AND **0% starvation** (`2 ≤ pBud ∧ curD < maxD ∧ rUsed < rLim ∧ (∃ w, 0 < w.reqCap) → children ≠ []`)!
51. `w2_7_clearance_noninterference_on_eval` — logs agreeing on `(Taken ∧ part = p ∧ clearance ≤ c)` produce identical materialized indexes.
52. `w2_7_unknown_op_preserves_index` *(NEW `W2-9`)* — unknown `opKind ∉ {"Put", "Del"}` leaves materialized index 100% unchanged.
53. `w2_7_readview_zero_fuel_leak` — pre-sliced `w2_7_index_fold_from_view` yields identical output, `fuelLeft`, AND `bytesLeft` across worlds.
54. `w2_7_verify_receipt_sound` *(NEW `W2-9`/Axis 2)* — every `"ok"` proves exact digest commitment, pure-sandbox recomputation when `recheck = true`, AND operator seal on `"compute-receipt"` when `recheck = false`.
55. `w2_7_verify_receipt_extraEval_zero_exfiltration` *(NEW `W2-6`/`W2-9`)* — zero private `readView` exfiltration during receipt verification.
56. `w2_7_overbudget_yields_stale_independently` *(REPLACES tautological wrapper — `W2-9`)* — directly on `eval`: `fuel = 0` on `w2_7_index_fold_from_view` yields `.stale "index-over-budget"` while any independently metered act evaluation still succeeds `.ok`.
57. `w2_8_check_voucher_sound` *(STRENGTHENED `W2-10`/`SEAM-1`)* — proves BOTH `vd.targetLane = curLane` AND `vd.targetPart = curPart`, locally unspent, sealed clock, active lease, and `reqRight ∈ vd.rights`.
58. `w2_8_check_voucher_rejects_non_voucher` *(NEW `W2-10`)* — ANY non-voucher value (including identically shaped forged pairs) returns `("refused", "not-a-voucher")`.
59. `w2_8_replay_obs_sound` *(STRENGTHENED `W2-10`)* — proves operator seal AND authoritative `reader-clearance` (`obsClr ≤ rdrClr`) with exact clearance preservation.
60. `w2_8_check_seam_witness_sound` *(STRENGTHENED `W2-10`)* — proves operator seal, digest match, monotone checkpoint against authoritative `seam-prev-ckpt`, AND authoritative `vault-ext-key = some (.bool true)` for `"erasable-vault"`.

### B. Explicitly Labeled Single-Witness / Counterexample Kernel Checks (6 Theorems)

These 6 theorems are concrete end-to-end execution witnesses or counterexamples checked by Lean's kernel (`rfl` — zero `native_decide`), **not** universal `∀` proofs:
1. `w2_2_diamond_self_pin_and_cycle_kernel_checked` — concrete execution witness verifying multi-channel diamond, historical self-pin, and true cycle cutting (`W2-5`).
2. `w2_3_compile_and_run_sugar_gt` — concrete end-to-end compile → decode → eval witness for `(gt (+ 3 4) 5)`.
3. `w2_3_orig_strip_mode_digest_drift` — concrete counterexample demonstrating `F-W2.3b` drift in legacy `w2_3_promote_check`.
4. `w2_4_sybil_uuid_counterexample_on_raw_pairs` — concrete counterexample showing raw-pair Sybil inflation vs `w2_4_quorum_check_by_principal` blocking it.
5. `w2_5_raw_visited_leaks_intermediate_lanes` — concrete counterexample showing legacy `w2_5_route_ask` `:visited` topology leak.
6. `w2_5_mended_fresh_cycle_and_topology_opacity` — concrete execution witness verifying fresh cycle cutting (`loopA -> loopB -> loopA`) and identical opaque outputs across hidden topologies (`W2-7`).

---

## 6. `#eval` Normal & Adversarial Test Results (Dual-Budget: `fuel = 100000, bytes = 100000`)

All `#eval` tests execute inside [Waist2/SeedsA.lean](file:///mnt/data/projects/Softland/proofs/gemini/waist-overnight/02-lean/waist2/Waist2/SeedsA.lean) and [Waist2/SeedsB.lean](file:///mnt/data/projects/Softland/proofs/gemini/waist-overnight/02-lean/waist2/Waist2/SeedsB.lean) during `lake build`:

| Capability | Scenario (Normal / Red-Team Adversarial) | Verified `eval` Output | Fuel Used | Bytes Used |
| :--- | :--- | :--- | :-: | :-: |
| W2.1(a) | Discover `pdf → md` w/ missing prim & missing dep (`W2-11`) | `[("runnable","pdf-to-md"), ("missing-prim","pdf-ocr-gpu"), ("missing-dep","pdf-broken-dep")]` | 5,549 | 3,282 |
| W2.1(b) | Local slot status on `Hide` slot | `("hides", "telemetry")` | 223 | 142 |
| W2.1(c) | Pin drift with hidden upstream `secret-group` | `[("ahead", ("base", (":stable", (3, 7))))]` (0 leak) | 1,099 | 751 |
| W2.2 | **W2-5(a):** Multi-channel diamond (`base@1` vs `base@:stable=5`) | `("found", ("v5", ("base", 5)))` | 6,428 | 3,696 |
| W2.2 | **W2-5(b):** Historical self-pin (`laneA@2 → laneA@1`) | `("found", ("v1", ("laneA", 1)))` | 1,554 | 822 |
| W2.2 | True cycle `cycA@1 → cycB@1 → cycA@1` | `("cycle", [("cycA",1), ("cycB",1), ("cycA",1)])` | 2,522 | 1,390 |
| W2.3(a) | Compile `(gt (+ 3 4) 5)` to 15-op AST | `ifE (le (add (lit 3) (lit 4)) (lit 5)) (lit false) (lit true)` | 2,720 | 1,656 |
| W2.3(a) | **W2-11:** Non-string `("sym", 42)` | `("compile-err", "sym-expected-str")` | 235 | 150 |
| W2.3(d) | **W2-3:** Voucher smuggled inside `codeTree`/`deps` (`stripMode=false`) | `("refused", "voucher-smuggled")` | 4,301 | 2,734 |
| W2.3(d) | **W2-3:** Whole-bundle strip + canonical `D_pub` (`stripMode=true`) | `("ok", ("sha256-sim:13112343956036543233:44", cleanBundle))` | 4,870 | 3,064 |
| W2.4(b) | **W2-4:** `inactWin = 0` policy refused | `("refused", "invalid-inact-window")` | 2,024 | 873 |
| W2.4(b) | **W2-4:** `1-of-5` fallback close refused (`enforceS73 = true`) | `("refused", "single-owner-cannot-close")` | 3,825 | 1,805 |
| W2.4(b) | **Adversarial:** 2-of-5 coup removing 3 | `("refused", "quorum-not-met")` | 3,630 | 1,380 |
| W2.4(b) | Valid 3-of-5 strict majority | `("taken", (3, 5))` | 4,371 | 1,626 |
| W2.5(a') | **W2-7:** Delivery without `release-auth` strips `PRIVATE-CTX` | `("delivered", ("base", ("ask-42", ("need-pdf", nil))))` | 2,218 | 1,342 |
| W2.5(a') | **W2-7:** Fresh cycle `loopA → loopB → loopA` (no `seen-ask`) | `("cycle-cut", "fresh-ask")` | 2,097 | 1,174 |
| W2.5(c) | **W2-6:** Genuine `x + x` passes 2-case suite in pure sandbox | `("falsified-by-waist2", 2)` | 1,104 | 372 |
| W2.5(c) | **W2-6:** Constant `.lit 42` fails 2-case suite | `("stands-needs-code", "gpu-fft")` | 1,015 | 372 |
| W2.6 | **W2-8:** 4 dummy 0-cap watches cannot starve `legit-agent` | `[("legit-agent", (4, (1, 2)))]` (0% starvation, exact taint `2`) | 3,430 | 1,816 |
| W2.7(a) | **W2-9:** Unknown op `"Update"` preserves `"Q1"` | `("index", (0, [("Q1", "v1")]))` | 789 | 291 |
| W2.7(c) | **W2-9:** Forged unsealed receipt (`1+1 = 999999`) | `("refused", "unsealed-receipt")` | 697 | 495 |
| W2.8(a) | **W2-10 / SEAM-1:** Cross-part voucher (`inbox` on `private`) | `("refused", "wrong-part")` | 233 | 86 |
| W2.8(b) | **W2-10:** Clearance-0 Bob reading clearance-5 sealed obs | `("refused", "clearance-denied")` | 453 | 289 |
| W2.8(c) | **W2-10:** Unsealed seam witness rollback | `("refused", "unsealed-witness")` | 520 | 384 |

---

## 7. Key Architectural Findings & Parameterized Tradeoffs for Sid

1. **Step-Only Metering Is Provably Insufficient (`W2-2`, Calls 1–2):**
   - `step_only_meter_vulnerable_to_exp_bomb` proves a pure 15-op AST with ZERO host hooks constructs a `2^k`-leaf DAG/tree in `≤ 40*k + 30` flat steps. Waist 1 MUST meter Waist-2 evaluation with BOTH a `byteBudget` (allocation cap) AND size-proportional fuel on `pair`/`eq`/`host`/`extraEval` (`eval_valSize_bounded`, `eval_pair_bomb_blocked`).
2. **`S73` vs. Clock-Inactivity Fallback Tradeoff (`W2-4`, Calls 4–5):**
   - When `enableFallback = true` and `nOrig = 5` owners shrink to `1` active survivor after `inactWin` ticks, permitting a `1-of-1` sole-survivor decision directly collides with Floor `S73` ("no single owner overrides/closes a multi-owner lane").
   - `w2_4_quorum_check` cleanly parameterizes this choice via authoritative `gov-policy.enforceS73`:
     - `enforceS73 = true` preserves `S73` unconditionally (still allowing `≥ 2` active survivors to take majority action when 3-of-5 go inactive, while blocking `1-of-5` takeover/closure).
     - `enforceS73 = false` permits `1-of-N` emergency sole-survivor recovery once `inactWin ≥ minWin > 0` ticks elapse on an operator-sealed clock.
3. **Single-Turn Hop-Fuel Timing Caveat (`W2-7`):**
   - `w2_5_route_ask_mended` achieves 100% output opacity (`transitSeen` never returned; `hopsUsed` omitted; fresh cycles cut cleanly). However, evaluating a multi-hop loop inside a single caller turn still burns fuel proportional to hops traversed, exposing hop count via `fuelLeft`. Eliminating hop-count timing side-channels requires hop-by-hop per-lane turns scheduled by Waist 1.
4. **Part-Scoped Capability Vouchers (`W2-10`, `SEAM-1`):**
   - `VoucherData` now carries BOTH `targetLane` AND `targetPart`, matching Waist 1's `(lane, part)` resource boundary and preventing cross-part replay within a shared lane.

---

## 8. Verbatim `#print axioms` Audit (`lake env lean Waist2/Verify.lean`, 66 Theorems)

```text
'Waist2.projectVisibleEntries_ignores_refused' depends on axioms: [propext]
'Waist2.projectView_ignores_refused' depends on axioms: [propext]
'Waist2.projectView_cross_lane_part_isolated' depends on axioms: [propext]
'Waist2.eval_deterministic' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.eval_zero_fuel' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.eval_fuel_strict_decrease' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.eval_fuel_bound' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.eval_fuel_mono' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.eval_unique_ok' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.eval_valSize_bounded' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.eval_env_congr' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.eval_world_noninterference' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.eval_hidden_entry_invisible' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.eval_refused_act_invisible' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.eval_noReadSlice_invariant' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.decodeExpr_encodeExpr' depends on axioms: [propext, Quot.sound]
'Waist2.step_only_meter_vulnerable_to_exp_bomb' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.eval_pair_bomb_blocked' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.core_15_ops_suffice_outside_dynamic_eval' does not depend on any axioms
'Waist2.w2_1_self_knowledge_noninterference' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_1_slot_status_overrides' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_1_slot_status_hides' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_1_slot_status_absent_inherits' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_1_discover_sound' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_1_pin_drift_hides_inaccessible_channels' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_2_value_wins_over_upstream' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_2_hide_blocks_upstream' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_2_diamond_self_pin_and_cycle_kernel_checked' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_3_strip_vouchers_zero_vouchers' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_3_strip_vouchers_preserves_clean' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_3_compile_validates_sym_and_voucher' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_3_compile_and_run_sugar_gt' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_3_promote_blocks_hidden_bundle' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_3_orig_strip_mode_digest_drift' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_3_promote_mended_integrity' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_4_signin_sound' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_4_signin_rejects_untrusted_even_if_base_hostile' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_4_quorum_check_sound' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_4_blocks_inact_window_zero_and_s73_1_of_5' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_4_blocks_2_of_5_coup_and_puppet_stuffing' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_4_principal_quorum_sound' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_4_principal_quorum_blocks_sybil_uuids' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_4_sybil_uuid_counterexample_on_raw_pairs' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_4_quorum_intersection' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_5_triage_sound' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_5_bucket3_wakes_on_deployed_prim' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_5_bucket3_rejects_single_case_suite' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_5_bucket3_falsified_by_waist2_bundle' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_5_bucket3_constant_cannot_falsify_distinct_outputs' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_5_bucket3_extraEval_zero_exfiltration' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_5_mended_zero_ttl_opaque' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_5_mended_strips_private_without_release_auth' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_5_raw_visited_leaks_intermediate_lanes' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_5_mended_fresh_cycle_and_topology_opacity' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_6_single_fire_blocks_replay' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_6_watch_splitter_budget_conserved_on_eval' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_7_clearance_noninterference_on_eval' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_7_unknown_op_preserves_index' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_7_readview_zero_fuel_leak' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_7_verify_receipt_sound' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_7_verify_receipt_extraEval_zero_exfiltration' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_7_overbudget_yields_stale_independently' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_8_check_voucher_sound' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_8_check_voucher_rejects_non_voucher' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_8_replay_obs_sound' depends on axioms: [propext, Classical.choice, Quot.sound]
'Waist2.w2_8_check_seam_witness_sound' depends on axioms: [propext, Classical.choice, Quot.sound]
```
