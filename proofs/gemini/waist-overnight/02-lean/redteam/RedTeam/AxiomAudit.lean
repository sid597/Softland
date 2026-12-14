/-
  RedTeam/AxiomAudit.lean
  Round-2 Independent Mechanical Trust Audit (Axis 1):
  Runs `#print axioms` directly against ALL 89 `Waist1` headline theorems and
  ALL 66 `Waist2` headline theorems (155 total) from an external consumer package.
  Expected: ZERO `sorryAx`, ZERO `Lean.ofReduceBool` / `Lean.trustCompiler`,
  ZERO custom axioms — strictly standard Lean kernel axioms (`propext`,
  `Classical.choice`, `Quot.sound`, or none).
-/

import Waist1.Interfaces
import Waist1.Core
import Waist1.Cascade
import Waist1.Safety
import Waist1.ReadSlice
import Waist2.Env
import Waist2.TreeEval
import Waist2.AstLib
import Waist2.Seeds
import Waist2.Theorems

-- ============================================================================
-- WAIST 1 HEADLINE THEOREMS (89 total)
-- ============================================================================
#print axioms Waist1.VoucherValue.strip_isClean
#print axioms Waist1.VoucherValue.strip_not_contains
#print axioms Waist1.RightLattice.le_refl
#print axioms Waist1.RightLattice.le_antisymm
#print axioms Waist1.RightLattice.le_trans
#print axioms Waist1.RightLattice.meet_le_left
#print axioms Waist1.RightLattice.meet_le_right
#print axioms Waist1.RightLattice.meet_mono
#print axioms Waist1.RightLattice.chainMeet_le_init
#print axioms Waist1.RightLattice.chainMeet_le_mem
#print axioms Waist1.RightLattice.chainMeet_mono
#print axioms Waist1.RightLattice.no_give_escalation
#print axioms Waist1.RightLattice.no_owner_escalation
#print axioms Waist1.RightLattice.operableOwner_mono
#print axioms Waist1.partScopeContains_refl
#print axioms Waist1.partScopeContains_trans
#print axioms Waist1.slotsBudget_append
#print axioms Waist1.stdRight_see_write_not_give_owner
#print axioms Waist1.CausalPoint.monotonic_head_le_mem
#print axioms Waist1.CausalPoint.monotonic_append
#print axioms Waist1.MeteredEvaluator.deterministic
#print axioms Waist1.evalDomainValidator_bounds
#print axioms Waist1.call4_call5_threshold_separation
#print axioms Waist1.effectiveRights_le_parent
#print axioms Waist1.effectiveRights_le_ancestor
#print axioms Waist1.partScope_le_ancestor
#print axioms Waist1.isLentAncestor_of_LentAncestor
#print axioms Waist1.LentAncestor_of_isLentAncestorFuel
#print axioms Waist1.runTrace_reachable
#print axioms Waist1.cascade_tree_total_turns_le_budget
#print axioms Waist1.cascade_zero_budget_manual_only
#print axioms Waist1.cascade_closes_fanout_bomb
#print axioms Waist1.cascade_depth_bounded
#print axioms Waist1.cascadeStep_potential_strict_decrease
#print axioms Waist1.cascade_trace_total_turns_bound
#print axioms Waist1.cascade_seed_quiescence_bound
#print axioms Waist1.cascade_terminates_in_at_most_budget_steps
#print axioms Waist1.cascade_single_fire_unique
#print axioms Waist1.cascade_automated_taint_safe
#print axioms Waist1.cascade_human_never_tainted
#print axioms Waist1.Reach_cascade_multibranch
#print axioms Waist1.attack_C06_cross_lane_budget_cloning_blowup
#print axioms Waist1.cascade_slotted_no_equivocation
#print axioms Waist1.cascade_slotted_cross_lane_conservation
#print axioms Waist1.cascade_tier2_anonymous_watcher_quiescence
#print axioms Waist1.Reach_cascade_slotted_cross_lane
#print axioms Waist1.reachable_preserves_inv
#print axioms Waist1.Safe_1_no_forged_sender_or_unsealed_outside
#print axioms Waist1.Reach_1_auth_and_sealed_outside
#print axioms Waist1.Safe_2a_no_hidden_cross_boundary_peek
#print axioms Waist1.Safe_2b_no_base_point_rollback
#print axioms Waist1.Safe_2c_outsider_uniform_refusal
#print axioms Waist1.Reach_2_cross_boundary_and_monotonic_basepoint
#print axioms Waist1.Safe_3a_rights_only_narrow_on_lending
#print axioms Waist1.Safe_3b_ending_preserves_parent_chain
#print axioms Waist1.Safe_3c_A5_no_upward_loan_end
#print axioms Waist1.Reach_3_lending_chain_revocation_and_A5
#print axioms Waist1.Safe_4a_no_dead_end_governance
#print axioms Waist1.Safe_4b_S72_purposeful_closure_only
#print axioms Waist1.Safe_4c_S73_no_unilateral_multi_owner_close_or_handaway
#print axioms Waist1.Reach_4_governance_S72_S73_reserved_room
#print axioms Waist1.Safe_5a_all_turns_within_budget
#print axioms Waist1.Safe_5b_A7_no_retroactive_rejudge
#print axioms Waist1.Safe_5c_S33_refusal_changes_no_domain_state
#print axioms Waist1.Reach_5_budgets_and_edition_upgrade_A7
#print axioms Waist1.Safe_6_reactions_vouchers_and_base_clean
#print axioms Waist1.Reach_6_reactions_vouchers_and_release
#print axioms Waist1.call4_A5_disabled_allows_upward_end
#print axioms Waist1.attack_A5_disabled_allows_in_place_ancestor_lowering
#print axioms Waist1.call4_S73_disabled_allows_unilateral_close
#print axioms Waist1.attack_C01_owner_stuffing_coup_without_addOwner_quorum
#print axioms Waist1.call4_call5_2of5_separation_traces
#print axioms Waist1.RedTeam_W1_1_through_W1_13_all_blocked
#print axioms Waist1.leak_1a_visible_act_unscrubbed_ref_pointer
#print axioms Waist1.leak_1b_deref_existence_oracle_may_not_see_vs_not_made
#print axioms Waist1.leak_2a_lane_global_stamp_gap
#print axioms Waist1.leak_2b_proposed_absolute_partSeq_pregrant_and_revoked_gap
#print axioms Waist1.leak_2c_s33_refused_act_stamp_probe
#print axioms Waist1.leak_3a_sender_own_answer_validator_and_shared_quota
#print axioms Waist1.leak_3b_main_push_A3_none_aba
#print axioms Waist1.leak_3c_main_push_A4_post_revoke
#print axioms Waist1.leak_3d_main_push_A4bis_shared_pushes_pregrant
#print axioms Waist1.mended_numbering_contiguous_no_gaps
#print axioms Waist1.rawSecretStep_preserves
#print axioms Waist1.mended_slice_noninterference
#print axioms Waist1.mended_slice_closes_W1_11_startStamp_and_actId
#print axioms Waist1.core_hidden_write_preserves_mendedView
#print axioms Waist1.Reach_core_to_readslice_bridge
#print axioms Waist1.Reach_mended_slice

-- ============================================================================
-- WAIST 2 HEADLINE THEOREMS (66 total)
-- ============================================================================
#print axioms Waist2.projectVisibleEntries_ignores_refused
#print axioms Waist2.projectView_ignores_refused
#print axioms Waist2.projectView_cross_lane_part_isolated
#print axioms Waist2.eval_deterministic
#print axioms Waist2.eval_zero_fuel
#print axioms Waist2.eval_fuel_strict_decrease
#print axioms Waist2.eval_fuel_bound
#print axioms Waist2.eval_fuel_mono
#print axioms Waist2.eval_unique_ok
#print axioms Waist2.eval_valSize_bounded
#print axioms Waist2.eval_env_congr
#print axioms Waist2.eval_world_noninterference
#print axioms Waist2.eval_hidden_entry_invisible
#print axioms Waist2.eval_refused_act_invisible
#print axioms Waist2.eval_noReadSlice_invariant
#print axioms Waist2.decodeExpr_encodeExpr
#print axioms Waist2.step_only_meter_vulnerable_to_exp_bomb
#print axioms Waist2.eval_pair_bomb_blocked
#print axioms Waist2.core_15_ops_suffice_outside_dynamic_eval
#print axioms Waist2.w2_1_self_knowledge_noninterference
#print axioms Waist2.w2_1_slot_status_overrides
#print axioms Waist2.w2_1_slot_status_hides
#print axioms Waist2.w2_1_slot_status_absent_inherits
#print axioms Waist2.w2_1_discover_sound
#print axioms Waist2.w2_1_pin_drift_hides_inaccessible_channels
#print axioms Waist2.w2_2_value_wins_over_upstream
#print axioms Waist2.w2_2_hide_blocks_upstream
#print axioms Waist2.w2_2_diamond_self_pin_and_cycle_kernel_checked
#print axioms Waist2.w2_3_strip_vouchers_zero_vouchers
#print axioms Waist2.w2_3_strip_vouchers_preserves_clean
#print axioms Waist2.w2_3_compile_validates_sym_and_voucher
#print axioms Waist2.w2_3_compile_and_run_sugar_gt
#print axioms Waist2.w2_3_promote_blocks_hidden_bundle
#print axioms Waist2.w2_3_orig_strip_mode_digest_drift
#print axioms Waist2.w2_3_promote_mended_integrity
#print axioms Waist2.w2_4_signin_sound
#print axioms Waist2.w2_4_signin_rejects_untrusted_even_if_base_hostile
#print axioms Waist2.w2_4_quorum_check_sound
#print axioms Waist2.w2_4_blocks_inact_window_zero_and_s73_1_of_5
#print axioms Waist2.w2_4_blocks_2_of_5_coup_and_puppet_stuffing
#print axioms Waist2.w2_4_principal_quorum_sound
#print axioms Waist2.w2_4_principal_quorum_blocks_sybil_uuids
#print axioms Waist2.w2_4_sybil_uuid_counterexample_on_raw_pairs
#print axioms Waist2.w2_4_quorum_intersection
#print axioms Waist2.w2_5_triage_sound
#print axioms Waist2.w2_5_bucket3_wakes_on_deployed_prim
#print axioms Waist2.w2_5_bucket3_rejects_single_case_suite
#print axioms Waist2.w2_5_bucket3_falsified_by_waist2_bundle
#print axioms Waist2.w2_5_bucket3_constant_cannot_falsify_distinct_outputs
#print axioms Waist2.w2_5_bucket3_extraEval_zero_exfiltration
#print axioms Waist2.w2_5_mended_zero_ttl_opaque
#print axioms Waist2.w2_5_mended_strips_private_without_release_auth
#print axioms Waist2.w2_5_raw_visited_leaks_intermediate_lanes
#print axioms Waist2.w2_5_mended_fresh_cycle_and_topology_opacity
#print axioms Waist2.w2_6_single_fire_blocks_replay
#print axioms Waist2.w2_6_watch_splitter_budget_conserved_on_eval
#print axioms Waist2.w2_7_clearance_noninterference_on_eval
#print axioms Waist2.w2_7_unknown_op_preserves_index
#print axioms Waist2.w2_7_readview_zero_fuel_leak
#print axioms Waist2.w2_7_verify_receipt_sound
#print axioms Waist2.w2_7_verify_receipt_extraEval_zero_exfiltration
#print axioms Waist2.w2_7_overbudget_yields_stale_independently
#print axioms Waist2.w2_8_check_voucher_sound
#print axioms Waist2.w2_8_check_voucher_rejects_non_voucher
#print axioms Waist2.w2_8_replay_obs_sound
#print axioms Waist2.w2_8_check_seam_witness_sound
