/-
  Waist1/Verify.lean

  Complete axiom audit (`#print axioms`) for EVERY main theorem in the Waist-1
  Lean 4 formalization (including all red-team `W1-1`..`W1-15` anti-regression,
  non-circular `ReadSlice`, and `Core → ReadSlice` bridge theorems), plus `#eval`
  execution of all minimal leak counterexample traces and the multi-branch
  conserved cascade witness.

  Included directly in `Waist1.lean` so `lake build` ALWAYS verifies `Verify.lean`!

  Expected verification criteria:
  - ZERO `sorryAx`
  - ZERO `Lean.ofReduceBool` / `Lean.trustCompiler` (no `native_decide`)
  - ZERO custom axioms (ONLY standard Lean kernel axioms: `propext`, `Quot.sound`, `Classical.choice`, or none)
-/

import Waist1.Interfaces
import Waist1.Core
import Waist1.Cascade
import Waist1.Safety
import Waist1.ReadSlice

open Waist1

-- ============================================================================
-- 1. Open Algebraic Interface Theorems (`Waist1/Interfaces.lean`)
-- ============================================================================
#print axioms VoucherValue.strip_isClean
#print axioms VoucherValue.strip_not_contains
#print axioms RightLattice.le_refl
#print axioms RightLattice.le_antisymm
#print axioms RightLattice.le_trans
#print axioms RightLattice.meet_le_left
#print axioms RightLattice.meet_le_right
#print axioms RightLattice.meet_mono
#print axioms RightLattice.chainMeet_le_init
#print axioms RightLattice.chainMeet_le_mem
#print axioms RightLattice.chainMeet_mono
#print axioms RightLattice.no_give_escalation
#print axioms RightLattice.no_owner_escalation
#print axioms RightLattice.operableOwner_mono
#print axioms partScopeContains_refl
#print axioms partScopeContains_trans
#print axioms slotsBudget_append
#print axioms stdRight_see_write_not_give_owner
#print axioms CausalPoint.monotonic_head_le_mem
#print axioms CausalPoint.monotonic_append
#print axioms MeteredEvaluator.deterministic
#print axioms evalDomainValidator_bounds
#print axioms call4_call5_threshold_separation

-- ============================================================================
-- 2. Core Lending, Part-Scope Containment & Transition Laws (`Waist1/Core.lean`)
-- ============================================================================
#print axioms effectiveRights_le_parent
#print axioms effectiveRights_le_ancestor
#print axioms partScope_le_ancestor
#print axioms isLentAncestor_of_LentAncestor
#print axioms LentAncestor_of_isLentAncestorFuel
#print axioms runTrace_reachable

-- ============================================================================
-- 3. Conserved Branching Cascade Budget & Taint (`Waist1/Cascade.lean`)
-- ============================================================================
#print axioms cascade_tree_total_turns_le_budget
#print axioms cascade_zero_budget_manual_only
#print axioms cascade_closes_fanout_bomb
#print axioms cascade_depth_bounded
#print axioms cascadeStep_potential_strict_decrease
#print axioms cascade_trace_total_turns_bound
#print axioms cascade_seed_quiescence_bound
#print axioms cascade_terminates_in_at_most_budget_steps
#print axioms cascade_single_fire_unique
#print axioms cascade_automated_taint_safe
#print axioms cascade_human_never_tainted
#print axioms Reach_cascade_multibranch
#print axioms attack_C06_cross_lane_budget_cloning_blowup
#print axioms cascade_slotted_no_equivocation
#print axioms cascade_slotted_cross_lane_conservation
#print axioms cascade_tier2_anonymous_watcher_quiescence
#print axioms Reach_cascade_slotted_cross_lane

-- ============================================================================
-- 4. Paired `Safe_*` & `Reach_*` for EVERY §2.2 Item + Red-Team Closures (`Waist1/Safety.lean`)
-- ============================================================================
#print axioms reachable_preserves_inv
#print axioms Safe_1_no_forged_sender_or_unsealed_outside
#print axioms Reach_1_auth_and_sealed_outside
#print axioms Safe_2a_no_hidden_cross_boundary_peek
#print axioms Safe_2b_no_base_point_rollback
#print axioms Safe_2c_outsider_uniform_refusal
#print axioms Reach_2_cross_boundary_and_monotonic_basepoint
#print axioms Safe_3a_rights_only_narrow_on_lending
#print axioms Safe_3b_ending_preserves_parent_chain
#print axioms Safe_3c_A5_no_upward_loan_end
#print axioms Reach_3_lending_chain_revocation_and_A5
#print axioms Safe_4a_no_dead_end_governance
#print axioms Safe_4b_S72_purposeful_closure_only
#print axioms Safe_4c_S73_no_unilateral_multi_owner_close_or_handaway
#print axioms Reach_4_governance_S72_S73_reserved_room
#print axioms Safe_5a_all_turns_within_budget
#print axioms Safe_5b_A7_no_retroactive_rejudge
#print axioms Safe_5c_S33_refusal_changes_no_domain_state
#print axioms Reach_5_budgets_and_edition_upgrade_A7
#print axioms Safe_6_reactions_vouchers_and_base_clean
#print axioms Reach_6_reactions_vouchers_and_release
#print axioms call4_A5_disabled_allows_upward_end
#print axioms attack_A5_disabled_allows_in_place_ancestor_lowering
#print axioms call4_S73_disabled_allows_unilateral_close
#print axioms attack_C01_owner_stuffing_coup_without_addOwner_quorum
#print axioms call4_call5_2of5_separation_traces
#print axioms RedTeam_W1_1_through_W1_13_all_blocked

-- ============================================================================
-- 5. Line-4 Leak Counterexamples, Non-Circular Non-Interference & Core Bridge (`Waist1/ReadSlice.lean`)
-- ============================================================================
#print axioms leak_1a_visible_act_unscrubbed_ref_pointer
#print axioms leak_1b_deref_existence_oracle_may_not_see_vs_not_made
#print axioms leak_2a_lane_global_stamp_gap
#print axioms leak_2b_proposed_absolute_partSeq_pregrant_and_revoked_gap
#print axioms leak_2c_s33_refused_act_stamp_probe
#print axioms leak_3a_sender_own_answer_validator_and_shared_quota
#print axioms leak_3b_main_push_A3_none_aba
#print axioms leak_3c_main_push_A4_post_revoke
#print axioms leak_3d_main_push_A4bis_shared_pushes_pregrant
#print axioms mended_numbering_contiguous_no_gaps
#print axioms rawSecretStep_preserves
#print axioms mended_slice_noninterference
#print axioms mended_slice_closes_W1_11_startStamp_and_actId
#print axioms core_hidden_write_preserves_mendedView
#print axioms Reach_core_to_readslice_bridge
#print axioms Reach_mended_slice

-- ============================================================================
-- 6. Executable `#eval` Witnesses & Minimal Counterexample Traces
-- ============================================================================
#eval IO.println "=== MULTI-BRANCH CONSERVED CASCADE WITNESS ==="
#eval IO.println cascadeWitnessSummary
#eval IO.println "\n=== LINE-4 LEAK COUNTEREXAMPLES & MENDED NON-INTERFERENCE ==="
#eval IO.println leakCounterexampleReport
