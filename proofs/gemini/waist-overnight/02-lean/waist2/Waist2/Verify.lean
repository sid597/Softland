/-
  Waist2/Verify.lean
  Complete axiom audit (`#print axioms`) on EVERY main theorem of the hardened
  Waist-2 evaluator (`W2-1`–`W2-12`) and constructive W2.1–W2.8 seed proofs,
  verifying:
    - ZERO `sorryAx`
    - ZERO custom axioms
    - ZERO `Lean.ofReduceBool` / `Lean.trustCompiler`
-/

import Waist2.Env
import Waist2.TreeEval
import Waist2.AstLib
import Waist2.Seeds
import Waist2.Theorems

open Waist2

-- 1. Environment & Line-4 Read-View Hardening (`W2-1`)
#print axioms projectVisibleEntries_ignores_refused
#print axioms projectView_ignores_refused
#print axioms projectView_cross_lane_part_isolated

-- 2. Evaluator Meta-Theorems & Dual-Budget Bomb Closure (`W2-1`, `W2-2`, `W2-6`)
#print axioms eval_deterministic
#print axioms eval_zero_fuel
#print axioms eval_fuel_strict_decrease
#print axioms eval_fuel_bound
#print axioms eval_fuel_mono
#print axioms eval_unique_ok
#print axioms eval_valSize_bounded
#print axioms eval_env_congr
#print axioms eval_world_noninterference
#print axioms eval_hidden_entry_invisible
#print axioms eval_refused_act_invisible
#print axioms eval_noReadSlice_invariant
#print axioms decodeExpr_encodeExpr
#print axioms step_only_meter_vulnerable_to_exp_bomb
#print axioms eval_pair_bomb_blocked

-- 3. AST Op Census Theorem
#print axioms core_15_ops_suffice_outside_dynamic_eval

-- 4. W2.1 Self-Knowledge, Discovery (w/ Deps `W2-11`), & Pin Drift (`Axis 2`)
#print axioms w2_1_self_knowledge_noninterference
#print axioms w2_1_slot_status_overrides
#print axioms w2_1_slot_status_hides
#print axioms w2_1_slot_status_absent_inherits
#print axioms w2_1_discover_sound
#print axioms w2_1_pin_drift_hides_inaccessible_channels

-- 5. W2.2 K-Deep Named-Channel Overlay, Diamonds, Self-Pins, & Cycle Cutting (`W2-5`)
#print axioms w2_2_value_wins_over_upstream
#print axioms w2_2_hide_blocks_upstream
#print axioms w2_2_diamond_self_pin_and_cycle_kernel_checked

-- 6. W2.3 Compiler Validation (`W2-11`), Whole-Bundle Voucher Stripping, & Promotion (`W2-3`)
#print axioms w2_3_strip_vouchers_zero_vouchers
#print axioms w2_3_strip_vouchers_preserves_clean
#print axioms w2_3_compile_validates_sym_and_voucher
#print axioms w2_3_compile_and_run_sugar_gt
#print axioms w2_3_promote_blocks_hidden_bundle
#print axioms w2_3_orig_strip_mode_digest_drift
#print axioms w2_3_promote_mended_integrity

-- 7. W2.4 Sign-In Isolation & Universal `2k > n` Governance (`W2-4`, BOTH `enableFb = false/true`!)
#print axioms w2_4_signin_sound
#print axioms w2_4_signin_rejects_untrusted_even_if_base_hostile
#print axioms w2_4_quorum_check_sound
#print axioms w2_4_blocks_inact_window_zero_and_s73_1_of_5
#print axioms w2_4_blocks_2_of_5_coup_and_puppet_stuffing
#print axioms w2_4_principal_quorum_sound
#print axioms w2_4_principal_quorum_blocks_sybil_uuids
#print axioms w2_4_sybil_uuid_counterexample_on_raw_pairs
#print axioms w2_4_quorum_intersection

-- 8. W2.5 3-Bucket Triage (`Axis 2`), Multi-Case Sandboxed Bucket-3 (`W2-6`), & Opaque Routing (`W2-7`)
#print axioms w2_5_triage_sound
#print axioms w2_5_bucket3_wakes_on_deployed_prim
#print axioms w2_5_bucket3_rejects_single_case_suite
#print axioms w2_5_bucket3_falsified_by_waist2_bundle
#print axioms w2_5_bucket3_constant_cannot_falsify_distinct_outputs
#print axioms w2_5_bucket3_extraEval_zero_exfiltration
#print axioms w2_5_mended_zero_ttl_opaque
#print axioms w2_5_mended_strips_private_without_release_auth
#print axioms w2_5_raw_visited_leaks_intermediate_lanes
#print axioms w2_5_mended_fresh_cycle_and_topology_opacity

-- 9. W2.6 Conserved Branching Watch Splitter, Zero Starvation, & Host-Verified Exact Taint (`W2-8`)
#print axioms w2_6_single_fire_blocks_replay
#print axioms w2_6_watch_splitter_budget_conserved_on_eval

-- 10. W2.7 Clearance Index Non-Interference, Unknown-Op Safety, Receipts, & Decoupled Stale (`W2-9`)
#print axioms w2_7_clearance_noninterference_on_eval
#print axioms w2_7_unknown_op_preserves_index
#print axioms w2_7_readview_zero_fuel_leak
#print axioms w2_7_verify_receipt_sound
#print axioms w2_7_verify_receipt_extraEval_zero_exfiltration
#print axioms w2_7_overbudget_yields_stale_independently

-- 11. W2.8 Part-Scoped Vouchers (`SEAM-1`), Authoritative Clearance Replay, & Sealed Seam Witnesses (`W2-10`)
#print axioms w2_8_check_voucher_sound
#print axioms w2_8_check_voucher_rejects_non_voucher
#print axioms w2_8_replay_obs_sound
#print axioms w2_8_check_seam_witness_sound
