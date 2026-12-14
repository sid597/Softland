/-
  RedTeam/VerifyRedTeam.lean
  Round-2 axiom audit of ALL 36 theorems in the RedTeam verification & attack suite
  (18 against `Waist1`: 13 closures + 5 new/surviving breaks;
   18 against `Waist2`: 11 closures + 7 new/surviving breaks).
  Expected: ZERO `sorryAx`, ZERO `Lean.ofReduceBool` / `Lean.trustCompiler`,
  ZERO custom axioms.
-/

import RedTeam.AttackWaist1
import RedTeam.AttackWaist2

-- Waist1 Round-1 Closure Checks (13)
#print axioms RedTeam.Waist1Attacks.closed_w1_1_part_scope_escalation_blocked
#print axioms RedTeam.Waist1Attacks.closed_w1_2_loan_laundering_and_non_giver_root_blocked
#print axioms RedTeam.Waist1Attacks.closed_w1_3_A5_loan_laundering_blocked
#print axioms RedTeam.Waist1Attacks.closed_w1_4_sole_owner_bricking_blocked
#print axioms RedTeam.Waist1Attacks.closed_w1_5_minority_setLaneLimits_DoS_blocked
#print axioms RedTeam.Waist1Attacks.closed_w1_6_refusal_basePoint_poisoning_blocked
#print axioms RedTeam.Waist1Attacks.closed_w1_7_reactiveAct_base_voucher_blocked
#print axioms RedTeam.Waist1Attacks.closed_w1_8_forged_expired_grain_voucher_blocked
#print axioms RedTeam.Waist1Attacks.closed_w1_9_unminted_cascade_and_spoofed_release_blocked
#print axioms RedTeam.Waist1Attacks.closed_w1_10_wakeId_DoS_and_write_oracles_blocked
#print axioms RedTeam.Waist1Attacks.closed_w1_11_startStamp_and_actId_scrubbed
#print axioms RedTeam.Waist1Attacks.closed_w1_12_unauth_edition_rollback_blocked
#print axioms RedTeam.Waist1Attacks.closed_w1_13_closed_lane_perm_mutation_blocked

-- Waist1 Round-2 Fresh / Surviving Breaks (5)
#print axioms RedTeam.Waist1Attacks.break_w1_new_1_mendedView_authEpoch_leaks_hidden_grants
#print axioms RedTeam.Waist1Attacks.break_w1_new_2_voucher_rights_escalation_and_outsider_theft
#print axioms RedTeam.Waist1Attacks.break_w1_new_3_cross_lane_taint_launder_and_slot_injection
#print axioms RedTeam.Waist1Attacks.break_w1_new_4_nonowner_permanent_unrevocable_release
#print axioms RedTeam.Waist1Attacks.break_w1_new_5_makeLane_existence_oracle

-- Waist2 Round-1 Closure Checks (11)
#print axioms RedTeam.Waist2Attacks.closed_w2_1_refused_and_cross_lane_shadowing_blocked
#print axioms RedTeam.Waist2Attacks.closed_w2_2_pair_bomb_blocked_and_valSize_bounded
#print axioms RedTeam.Waist2Attacks.closed_w2_3_codeTree_voucher_smuggling_blocked
#print axioms RedTeam.Waist2Attacks.closed_w2_4_inact_zero_and_1of5_s73_blocked
#print axioms RedTeam.Waist2Attacks.closed_w2_5_diamond_and_self_pin_fixed
#print axioms RedTeam.Waist2Attacks.closed_w2_6_extraEval_exfil_blocked
#print axioms RedTeam.Waist2Attacks.closed_w2_7_fresh_cycle_and_relFlag_fixed
#print axioms RedTeam.Waist2Attacks.closed_w2_8_zero_cap_starvation_and_taint_fixed
#print axioms RedTeam.Waist2Attacks.closed_w2_9_unknown_op_and_fake_receipt_blocked
#print axioms RedTeam.Waist2Attacks.closed_w2_10_part_voucher_and_seam_rollback_blocked
#print axioms RedTeam.Waist2Attacks.closed_w2_11_12_discover_deps_compile_sym_and_div0_fixed

-- Waist2 Round-2 Fresh / Surviving Breaks (7)
#print axioms RedTeam.Waist2Attacks.break_w2_new_1_bucket3_dup_cases_and_lookup_table_cheat
#print axioms RedTeam.Waist2Attacks.break_w2_new_2_extraEval_lit_byte_amplification_outer_crash
#print axioms RedTeam.Waist2Attacks.break_w2_new_3_compile_nested_quote_voucher_smuggling
#print axioms RedTeam.Waist2Attacks.break_w2_new_4_signin_cross_person_replay_and_2of5_fallback_coup
#print axioms RedTeam.Waist2Attacks.break_w2_new_5_route_ask_mended_diamond_false_cycle_cut
#print axioms RedTeam.Waist2Attacks.break_w2_new_6_watch_splitter_duplicate_watchId_sybil_starvation
#print axioms RedTeam.Waist2Attacks.break_w2_new_7_voucher_stale_clock_replay_and_obs_cross_lane_launder
