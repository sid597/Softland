/-
  RedTeam/AttackWaist2.lean
  Round-2 Independent Red-Team Re-Verification & Fresh Adversarial Suite vs. `Waist2`.

  PART A (`closed_w2_1` .. `closed_w2_11_12`):
    Compiling verification checks confirming that Round-1 exploits W2-1 through W2-12
    (where remediated) are genuinely blocked by the updated `Waist2` formalization.

  PART B (`break_w2_new_1` .. `break_w2_new_7`):
    Compiling fresh Round-2 adversarial counterexamples proving 7 NEW / SURVIVING
    `CRITICAL-BREAK`s in the remediated `Waist2` code:
      - `W2-NEW-1`: `w2_5_check_bucket3` does NOT deduplicate test cases (so `.lit 42` STILL
        falsifies `"gpu-fft"` on `[(21, 42), (21, 42)]`), AND a 4-node 2-branch lookup table
        `.ifE (eq input 21) 42 20` falsifies ANY distinct 2-case suite (`[(21, 42), (10, 20)]`)!
      - `W2-NEW-2`: `extraEval` lacks `subByteBudget` + 1-fuel `.lit` byte amplification
        crashes BOTH outer `w2_5_check_bucket3` and outer `w2_7_verify_receipt` with top-level
        `.outOfBytes` despite tiny `subFuel = 20` and ample `outerFuel = 50000`!
      - `W2-NEW-3`: `w2_3_compile` checks ONLY top-level `.tagOf` on `"quote"`, allowing
        nested `("quote", (0, adminVoucher))` to compile cleanly into a decodable `Expr`
        containing an embedded live `Val.voucher`!
      - `W2-NEW-4`: (a) `w2_4_signin_check` omits `person` from `"auth-claim"` seal, allowing
        a sealed claim already spent (`used-req`) on `personA` to replay cleanly on `personB`;
        (b) `w2_4_quorum_check` with `enableFb = true, enforceS73 = true` STILL allows a 2-of-5
        minority coup/closure breaking `2k > nOrig` quorum intersection!
      - `W2-NEW-5`: `w2_5_route_ask_mended`'s global `tSeen` aborts immediately on revisit,
        producing a FALSE `("cycle-cut", askId)` on a 100% ACYCLIC diamond DAG where `target`
        is reachable in 2 hops!
      - `W2-NEW-6`: `w2_6_watch_splitter` does NOT deduplicate `watchId`, so 4 duplicate
        `("evil", 4)` entries 100% STARVE `"honest"` (`alloc = 0`) under `fairMode = true`
        AND emit 4 duplicate fires for `"evil"` on one `wakingEventId`!
      - `W2-NEW-7`: (a) `w2_8_check_voucher` accepts ANY historical sealed clock tick (`t = 10`),
        permanently defeating voucher `leaseUntil = 50` expiration; (b) `w2_8_replay_obs`
        omits `(laneId, partId)` from `"outside-obs"` seal, allowing cross-lane laundering!

  ZERO `sorry`, ZERO `native_decide`, ZERO custom axioms.
-/

import Waist2.Env
import Waist2.TreeEval
import Waist2.AstLib
import Waist2.Seeds
import Waist2.Theorems

namespace RedTeam.Waist2Attacks

open Waist2

set_option maxRecDepth 200000

private def okVal : EvalResult → Option Val
  | .ok v _ _ => some v
  | _         => none

-- ============================================================================
-- PART A: ROUND-1 CLOSURE VERIFICATION CHECKS (`W2-1` .. `W2-12`)
-- ============================================================================

/-- W2-1 CLOSED: `Env.projectView` strictly ignores `Refused` acts (even from the caller
    itself!) and strictly isolates `(lane, part, slot)` scopes against cross-lane shadowing. -/
theorem closed_w2_1_refused_and_cross_lane_shadowing_blocked :
    let eveCaller : CallerSpec :=
      { callerId := "eve", clearance := fun _ _ => some 5 }
    let realBase : WorldEntry :=
      { lane := "base", part := "inbox", clearance := 0, isRefused := false,
        sender := "base", key := Val.tagged "inbox-count" (.str "eve"), val := .nat 5 }
    let refusedPoison : WorldEntry :=
      { lane := "base", part := "inbox", clearance := 0, isRefused := true,
        sender := "eve", key := Val.tagged "inbox-count" (.str "eve"), val := .nat 0 }
    let eveLanePoison : WorldEntry :=
      { lane := "eve", part := "inbox", clearance := 0, isRefused := false,
        sender := "eve", key := Val.tagged "inbox-count" (.str "eve"), val := .nat 0 }
    let k := Val.scopedKey "base" "inbox" (Val.tagged "inbox-count" (.str "eve"))
    projectView eveCaller [refusedPoison, eveLanePoison, realBase] k = some (.nat 5) := by
  rfl

/-- W2-2 CLOSED: Dual-budget `eval` blocks `pairBombExpr` universally whenever `bytes + 1 < 2 ^ k`
    and bounds every `.ok` output by `v.valSize ≤ maxLocSize loc + (bytes - bl)`. -/
theorem closed_w2_2_pair_bomb_blocked_and_valSize_bounded (fuel bytes k : Nat) (env : EvalEnv)
    (hCap : bytes + 1 < 2 ^ k) :
    (∀ v fl bl, eval fuel bytes env [("input", .nat k)] pairBombExpr ≠ .ok v fl bl) ∧
    (∀ loc e v fl bl, eval fuel bytes env loc e = .ok v fl bl →
      v.valSize ≤ maxLocSize loc + (bytes - bl)) :=
  ⟨eval_pair_bomb_blocked fuel bytes k env hCap,
   fun loc e _ _ _ h => (eval_valSize_bounded fuel bytes env loc e h).1⟩

/-- W2-3 CLOSED (`w2_3_promote_check_mended`): Smuggling an admin `Val.voucher` inside
    `codeTree` is REFUSED in strict mode (`stripMode = false`) and STRIPPED in `stripMode = true`. -/
theorem closed_w2_3_codeTree_voucher_smuggling_blocked :
    let adminV : Val := .voucher ⟨"v-admin", "base", "export", ["owner"], 999999, false⟩
    let evilCode : Val := encodeExpr (.lit adminV)
    let rawBundle : Val := .pair evilCode (.pair (Val.ofStrList ["dep-1"]) (.pair (.str "s") (.str "p")))
    let cleanPub : Val := Val.stripVouchersSpec (.pair evilCode (.pair (Val.ofStrList ["dep-1"]) (.str "p")))
    let pubDig : String := Val.defaultDigest cleanPub
    let env := EvalEnv.fromAssoc
      [ (Val.scopedKey "draft" "draft" (Val.tagged "bundle" (.str "b1")), rawBundle)
      , (Val.scopedKey "base" "export" (Val.tagged "base-dep" (.str "dep-1")), .bool true) ]
    let rStrict := eval 10000 10000 env [("input",
      .pair (.str "draft") (.pair (.str "b1") (.pair (.str pubDig) (.pair (Val.tagged "none" .nil) (.bool false)))))]
      w2_3_promote_check_mended
    let rStrip := eval 10000 10000 env [("input",
      .pair (.str "draft") (.pair (.str "b1") (.pair (.str pubDig) (.pair (Val.tagged "none" .nil) (.bool true)))))]
      w2_3_promote_check_mended
    okVal rStrict = some (Val.tagged "refused" (.str "voucher-smuggled")) ∧
    okVal rStrip = some (Val.tagged "ok" (.pair (.str pubDig) cleanPub)) ∧
    Val.containsVoucher cleanPub = false := by
  exact ⟨rfl, rfl, rfl⟩

/-- W2-4 CLOSED (`inactWindow = 0` & 1-of-5 `S73` under `enforceS73 = true`):
    `gov-policy` is read from `(laneId, "meta")`; `inactWindow = 0` is refused with
    `"invalid-inact-window"`, and 1-of-5 close under `enforceS73 = true` is refused! -/
theorem closed_w2_4_inact_zero_and_1of5_s73_blocked :
    let fiveOwners := Val.ofStrList ["o1", "o2", "o3", "o4", "o5"]
    let seal100 := mkTestSeal (Val.tagged "clock" (.nat 100))
    let polZero := .pair (.bool false) (.pair (.bool true) (.pair (.bool true) (.pair (.nat 0) (.pair (.nat 10) (.bool true)))))
    let polS73  := .pair (.bool false) (.pair (.bool true) (.pair (.bool true) (.pair (.nat 50) (.pair (.nat 10) (.bool true)))))
    let env := EvalEnv.fromAssoc
      [ (Val.scopedKey "L0" "meta" (Val.tagged "gov-policy" .nil), polZero)
      , (Val.scopedKey "L1" "meta" (Val.tagged "gov-policy" .nil), polS73)
      , (Val.scopedKey "L1" "meta" (Val.tagged "owner-last-active" (.str "o1")), .nat 100)
      , (Val.scopedKey "L1" "meta" (Val.tagged "owner-last-active" (.str "o2")), .nat 10)
      , (Val.scopedKey "L1" "meta" (Val.tagged "owner-last-active" (.str "o3")), .nat 10)
      , (Val.scopedKey "L1" "meta" (Val.tagged "owner-last-active" (.str "o4")), .nat 10)
      , (Val.scopedKey "L1" "meta" (Val.tagged "owner-last-active" (.str "o5")), .nat 10)
      ] (verifySealFn := testVerifySeal)
    let rZero := eval 10000 10000 env [("input",
      .pair (.str "L0") (.pair fiveOwners (.pair (Val.ofStrList ["o1"]) (.pair .nil (.pair (.nat 100) (.str seal100))))))]
      w2_4_quorum_check
    let r1of5 := eval 10000 10000 env [("input",
      .pair (.str "L1") (.pair fiveOwners (.pair (Val.ofStrList ["o1"]) (.pair .nil (.pair (.nat 100) (.str seal100))))))]
      w2_4_quorum_check
    okVal rZero = some (Val.tagged "refused" (.str "invalid-inact-window")) ∧
    okVal r1of5 = some (Val.tagged "refused" (.str "single-owner-cannot-close")) := by
  exact ⟨rfl, rfl⟩

/-- W2-5 CLOSED: `w2_2_resolve` keys `anc`/`explored` by `(curLane, curPt)`, resolving
    both multi-channel diamonds (`base@1` + `base@:stable=5`) and historical self-pins! -/
theorem closed_w2_5_diamond_and_self_pin_fixed :
    let env := EvalEnv.fromAssoc
      [ (Val.scopedKey "sid" "meta" (Val.tagged "channel" (.str ":head")), .nat 1)
      , (Val.scopedKey "sid" "meta" (Val.tagged "builds-on" (.nat 1)),
          Val.ofList [.pair (.str "teamA") (Val.tagged "pin" (.nat 1)),
                      .pair (.str "teamB") (Val.tagged "pin" (.nat 1))])
      , (Val.scopedKey "teamA" "meta" (Val.tagged "builds-on" (.nat 1)),
          Val.ofList [.pair (.str "base") (Val.tagged "pin" (.nat 1))])
      , (Val.scopedKey "teamB" "meta" (Val.tagged "builds-on" (.nat 1)),
          Val.ofList [.pair (.str "base") (Val.tagged "chan" (.str ":stable"))])
      , (Val.scopedKey "base" "meta" (Val.tagged "channel" (.str ":stable")), .nat 5)
      , (Val.scopedKey "base" "export" (Val.tagged "slot" (.pair (.nat 5) (.str "tool"))), Val.tagged "Value" (.str "v5"))
      , (Val.scopedKey "laneA" "meta" (Val.tagged "builds-on" (.nat 2)),
          Val.ofList [.pair (.str "laneA") (Val.tagged "pin" (.nat 1))])
      , (Val.scopedKey "laneA" "export" (Val.tagged "slot" (.pair (.nat 1) (.str "k"))), Val.tagged "Value" (.str "v1"))
      ]
    let rDiam := eval 10000 10000 env [("input",
      .pair (.str "sid") (.pair (Val.tagged "chan" (.str ":head")) (.pair (.str "tool") (.nat 10))))] w2_2_resolve
    let rSelf := eval 10000 10000 env [("input",
      .pair (.str "laneA") (.pair (Val.tagged "pin" (.nat 2)) (.pair (.str "k") (.nat 10))))] w2_2_resolve
    okVal rDiam = some (Val.tagged "found" (.pair (.str "v5") (.pair (.str "base") (.nat 5)))) ∧
    okVal rSelf = some (Val.tagged "found" (.pair (.str "v1") (.pair (.str "laneA") (.nat 1)))) := by
  exact ⟨rfl, rfl⟩

/-- W2-6 PARTIALLY CLOSED (`extraEval` exfiltration): `extraEval` runs strictly inside
    `env.pureSandbox`, so untrusted code calling `eReadSlice` sees ZERO caller secrets! -/
theorem closed_w2_6_extraEval_exfil_blocked (env1 env2 : EvalEnv)
    (hP : env1.corePrims = env2.corePrims) (hH : env1.hashFn = env2.hashFn) (hS : env1.verifySealFn = env2.verifySealFn)
    (fuel bytes : Nat) (inp : Val) :
    eval fuel bytes env1 [("input", inp)] w2_5_check_bucket3 =
    eval fuel bytes env2 [("input", inp)] w2_5_check_bucket3 :=
  w2_5_bucket3_extraEval_zero_exfiltration env1 env2 hP hH hS fuel bytes inp

/-- W2-7 PARTIALLY CLOSED (fresh 2-node cycle & host `release-auth`): `w2_5_route_ask_mended`
    catches a fresh 2-node cycle `loopA -> loopB -> loopA` and strips private ctx without `release-auth`. -/
theorem closed_w2_7_fresh_cycle_and_relFlag_fixed :
    let env := EvalEnv.fromAssoc
      [ (Val.scopedKey "loopA" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["loopB"])
      , (Val.scopedKey "loopB" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["loopA"])
      , (Val.scopedKey "sid" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["base"])
      , (Val.scopedKey "base" "inbox" (Val.tagged "inbox-quota" .nil), .nat 5)
      , (Val.scopedKey "base" "inbox" (Val.tagged "inbox-count" (.str "alice")), .nat 0)
      ]
    let rCyc := eval 10000 10000 env [("input",
      .pair (.str "alice") (.pair (.str "ask-1") (.pair (.str "loopA") (.pair (.str "base")
        (.pair (.pair (.str "q") (.str "SECRET")) (.nat 6))))))] w2_5_route_ask_mended
    let rStrip := eval 10000 10000 env [("input",
      .pair (.str "alice") (.pair (.str "ask-2") (.pair (.str "sid") (.pair (.str "base")
        (.pair (.pair (.str "q") (.str "SECRET")) (.nat 6))))))] w2_5_route_ask_mended
    okVal rCyc = some (Val.tagged "cycle-cut" (.str "ask-1")) ∧
    okVal rStrip = some (Val.tagged "delivered" (.pair (.str "base") (.pair (.str "ask-2") (.pair (.str "q") .nil)))) := by
  exact ⟨rfl, rfl⟩

/-- W2-8 PARTIALLY CLOSED (0-cap dummies & host `principal-kind`): 4 zero-cap dummies no longer
    starve `legit-agent`, and automated `legit-agent` cannot zero its taint! -/
theorem closed_w2_8_zero_cap_starvation_and_taint_fixed :
    let env := EvalEnv.fromAssoc
      [ (Val.scopedKey "lane1" "meta" (Val.tagged "principal-kind" (.str "legit-agent")), .str "agent") ]
    let watches := Val.ofList
      [ .pair (.str "legit-agent") (.nat 4)
      , .pair (.str "d1") (.nat 0), .pair (.str "d2") (.nat 0)
      , .pair (.str "d3") (.nat 0), .pair (.str "d4") (.nat 0) ]
    let res := eval 10000 10000 env [("input",
      .pair (.str "lane1") (.pair (.nat 5) (.pair (.nat 0) (.pair (.nat 8) (.pair (.str "ev-1")
        (.pair (.nat 2) (.pair (.nat 1) (.pair (.nat 0) (.pair (.nat 100) (.pair (.bool true) watches))))))))))]
      w2_6_watch_splitter
    okVal res = some (Val.tagged "ok"
      (Val.ofList [.pair (.str "legit-agent") (.pair (.nat 4) (.pair (.nat 1) (.nat 2)))])) := by
  rfl

/-- W2-9 CLOSED: Unknown op `"Update"` leaves `"Q1"` intact, and unsealed fabricated receipt
    (`1 + 1 = 999999`) is refused with `"unsealed-receipt"`. -/
theorem closed_w2_9_unknown_op_and_fake_receipt_blocked :
    let log := Val.ofList
      [ .pair (.str "Taken") (.pair (.nat 0) (.pair (.str "export") (.pair (.str "Q1") (.pair (.str "Put") (.str "v1")))))
      , .pair (.str "Taken") (.pair (.nat 0) (.pair (.str "export") (.pair (.str "Q1") (.pair (.str "Update") (.str "v2"))))) ]
    let code := encodeExpr (.add (.var "input") (eNat 1))
    let fakeDig := Val.defaultDigest (.pair (.str (Val.defaultDigest (.nat 1)))
      (.pair (.str (Val.defaultDigest code)) (.str (Val.defaultDigest (.nat 999999)))))
    let rFold := eval 10000 10000 (EvalEnv.fromAssoc []) [("input", .pair (.nat 0) (.pair (.str "export") log))] w2_7_index_fold
    let rRec := eval 10000 10000 (EvalEnv.fromAssoc [] (verifySealFn := testVerifySeal)) [("input",
      .pair (.nat 1) (.pair code (.pair (.nat 999999) (.pair (.str fakeDig) (.pair (.bool false) (.pair (.nat 0) (.str "forged")))))))]
      w2_7_verify_receipt
    okVal rFold = some (Val.tagged "index" (.pair (.nat 0) (Val.ofList [.pair (.str "Q1") (.str "v1")]))) ∧
    okVal rRec = some (Val.tagged "refused" (.str "unsealed-receipt")) := by
  exact ⟨rfl, rfl⟩

/-- W2-10 PARTIALLY CLOSED: Cross-part voucher replay refused (`"wrong-part"`), clearance-0 Bob
    refused on clearance-5 obs (`"clearance-denied"`), and unsealed/rollback seam witness refused. -/
theorem closed_w2_10_part_voucher_and_seam_rollback_blocked :
    let vc : Val := .voucher ⟨"v-7", "proj", "inbox", ["comment"], 100, true⟩
    let env := EvalEnv.fromAssoc
      [ (Val.scopedKey "proj" "export" (Val.tagged "reader-clearance" (.str "bob")), .nat 0)
      , (Val.scopedKey "proj" "meta" (Val.tagged "seam-prev-ckpt" (.str "erasable-vault")), .nat 10)
      , (Val.scopedKey "proj" "meta" (Val.tagged "vault-ext-key" .nil), .bool true)
      ] (verifySealFn := testVerifySeal)
    let seal50 := mkTestSeal (Val.tagged "clock" (.nat 50))
    let obsSeal := mkTestSeal (Val.tagged "outside-obs" (.pair (.nat 5) (.str "sec")))
    let seamSeal := mkTestSeal (Val.tagged "seam-witness"
      (.pair (.str "proj") (.pair (.str "erasable-vault") (.pair (.str (Val.defaultDigest (.str "pay"))) (.nat 5)))))
    let rPart := eval 10000 10000 env [("input",
      .pair (.str "proj") (.pair (.str "private") (.pair (.str "comment") (.pair vc (.pair (.nat 50) (.str seal50))))))]
      w2_8_check_voucher
    let rObs := eval 10000 10000 env [("input",
      .pair (.str "proj") (.pair (.str "export") (.pair (.str "bob") (.pair (.str "sec") (.pair (.nat 5) (.str obsSeal))))))]
      w2_8_replay_obs
    let rSeam := eval 10000 10000 env [("input",
      .pair (.str "proj") (.pair (.str "erasable-vault") (.pair (.str (Val.defaultDigest (.str "pay")))
        (.pair (.str "pay") (.pair (.nat 5) (.str seamSeal))))))] w2_8_check_seam_witness
    okVal rPart = some (Val.tagged "refused" (.str "wrong-part")) ∧
    okVal rObs = some (Val.tagged "refused" (.str "clearance-denied")) ∧
    okVal rSeam = some (Val.tagged "refused" (.str "checkpoint-rollback")) := by
  exact ⟨rfl, rfl, rfl⟩

/-- W2-11 & W2-12 PARTIALLY CLOSED: `w2_1_discover` detects `"missing-dep"`, `w2_3_compile`
    rejects `("sym", 42)` and compiles `loop`/`host`, and `div` by 0 faults with `.err "div-by-zero"`. -/
theorem closed_w2_11_12_discover_deps_compile_sym_and_div0_fixed :
    let cat := Val.ofList
      [ .pair (.str "broken-tool") (.pair (.str "pdf") (.pair (.str "md")
          (.pair (Val.ofStrList ["absent-dep"]) (Val.ofStrList ["read-slice"])))) ]
    let env := EvalEnv.fromAssoc
      [ (Val.scopedKey "base" "export" (Val.tagged "catalog" .nil), cat) ]
      (corePrims := ["read-slice"])
    let rDisc := eval 10000 10000 env [("input", .pair (.str "base") (.pair (.str "export") (.pair (.str "pdf") (.str "md"))))] w2_1_discover
    let rSym := eval 10000 10000 env [("input", Val.tagged "sym" (.nat 42))] w2_3_compile
    let rDiv0 := eval 100 100 env [] (.div (eNat 7) (eNat 0))
    okVal rDisc = some (Val.ofList [.pair (.str "missing-dep") (.str "broken-tool")]) ∧
    okVal rSym = some (Val.tagged "compile-err" (.str "sym-expected-str")) ∧
    rDiv0 = .err "div-by-zero" := by
  exact ⟨rfl, rfl, rfl⟩

-- ============================================================================
-- PART B: FRESH ROUND-2 ADVERSARIAL BREAKS (`W2-NEW-1` .. `W2-NEW-7`)
-- ============================================================================

/-- **NEW `CRITICAL-BREAK` W2-NEW-1** (`Waist2/SeedsB.lean:202-218`):
    (a) Duplicate test cases bypass `nCases ≥ 2`: `w2_5_check_bucket3` NEVER deduplicates
        `cases`, so trivial constant `.lit (.nat 42)` STILL falsifies `"gpu-fft"` on
        `[(21, 42), (21, 42)]` -> `("falsified-by-waist2", 2)`!
    (b) Even on a genuinely DISTINCT 2-case suite (`[(21, 42), (10, 20)]`), a 4-node hardcoded
        lookup table `.ifE (eq input 21) 42 20` (which returns wrong `20` on `0` and `5`!)
        falsifies `"gpu-fft"` -> `("falsified-by-waist2", 2)`! -/
theorem break_w2_new_1_bucket3_dup_cases_and_lookup_table_cheat :
    let env := EvalEnv.fromAssoc [] (corePrims := ["read-slice", "digest"])
    let dupCases := Val.ofList [.pair (.nat 21) (.nat 42), .pair (.nat 21) (.nat 42)]
    let distinctCases := Val.ofList [.pair (.nat 21) (.nat 42), .pair (.nat 10) (.nat 20)]
    let const42 := encodeExpr (.lit (.nat 42))
    let lookupCheat := encodeExpr (.ifE (.eq (.var "input") (.lit (.nat 21))) (.lit (.nat 42)) (.lit (.nat 20)))
    let rDup := eval 10000 10000 env [("input",
      .pair (.str "gpu-fft") (.pair dupCases (.pair (Val.tagged "some" const42) (.nat 200))))] w2_5_check_bucket3
    let rCheat := eval 10000 10000 env [("input",
      .pair (.str "gpu-fft") (.pair distinctCases (.pair (Val.tagged "some" lookupCheat) (.nat 200))))] w2_5_check_bucket3
    okVal rDup = some (Val.tagged "falsified-by-waist2" (.nat 2)) ∧
    okVal rCheat = some (Val.tagged "falsified-by-waist2" (.nat 2)) := by
  exact ⟨rfl, rfl⟩

/-- **NEW `CRITICAL-BREAK` W2-NEW-2** (`Waist2/TreeEval.lean:280, 429-461, 478-486`):
    `extraEval` has NO `subByteBudget` cap and `.sub` NEVER catches `.outOfBytes`!
    Furthermore, `.eval (.lit bigStr)` charges ONLY `1` `stepFuel` while charging
    `bigStr.valSize` against the **OUTER** `byteBudget`!
    Consequence: At `(outerFuel = 5000, outerBytes = 350)` — where a benign candidate
    `tinyCand = encodeExpr (.lit (.nat 0))` succeeds cleanly on BOTH `w2_5_check_bucket3`
    (`139` bytes) AND `w2_7_verify_receipt` (`86` bytes) — an untrusted 5-iteration loop
    evaluating an 80-char literal with tiny `subFuel := 200` **CRASHES BOTH OUTER CALLERS**
    with top-level `.outOfBytes` instead of returning `("stands-needs-code", ...)` / `("refused", ...)`! -/
theorem break_w2_new_2_extraEval_lit_byte_amplification_outer_crash :
    let bigStr := "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
    let byteLoopAst : Expr :=
      .loop (.lit (.nat 5)) "i"
        (.ifE (.eq (.var "i") (.lit (.nat 0)))
          (.pair (.lit (.bool false)) (.lit (.nat 0)))
          (.letE "junk" (.lit (.str bigStr))
            (.pair (.lit (.bool true)) (.sub (.var "i") (.lit (.nat 1))))))
    let byteBombCand := encodeExpr byteLoopAst
    let tinyCand := encodeExpr (.lit (.nat 0))
    let cases := Val.ofList [.pair (.nat 1) (.nat 1), .pair (.nat 2) (.nat 2)]
    let env := EvalEnv.fromAssoc [] (corePrims := ["read-slice"]) (hashFn := fun _ => "h")
    -- Benign candidate succeeds comfortably at `(outerFuel = 5000, outerBytes = 350)`:
    let rB3Safe := eval 5000 350 env [("input",
      .pair (.str "gpu-fft") (.pair cases (.pair (Val.tagged "some" tinyCand) (.nat 200))))] w2_5_check_bucket3
    let rRecSafe := eval 5000 350 env [("input",
      .pair (.nat 1) (.pair tinyCand (.pair (.nat 99) (.pair (.str "h") (.pair (.bool true) (.pair (.nat 200) (.str "")))))))]
      w2_7_verify_receipt
    -- Untrusted `byteBombCand` at the EXACT SAME `(5000, 350)` crashes BOTH outer callers with `.outOfBytes`!
    let rB3Crash := eval 5000 350 env [("input",
      .pair (.str "gpu-fft") (.pair cases (.pair (Val.tagged "some" byteBombCand) (.nat 200))))] w2_5_check_bucket3
    let rRecCrash := eval 5000 350 env [("input",
      .pair (.nat 1) (.pair byteBombCand (.pair (.nat 99) (.pair (.str "h") (.pair (.bool true) (.pair (.nat 200) (.str "")))))))]
      w2_7_verify_receipt
    okVal rB3Safe = some (Val.tagged "stands-needs-code" (.str "gpu-fft")) ∧
    okVal rRecSafe = some (Val.tagged "refused" (.str "recompute-mismatch")) ∧
    rB3Crash = .outOfBytes ∧
    rRecCrash = .outOfBytes := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- **NEW `CRITICAL-BREAK` W2-NEW-3** (`Waist2/SeedsA.lean:250-253`):
    `w2_3_compile` ONLY checks whether the TOP-LEVEL tag of `"quote"`'s argument is `"voucher"`
    (`.eq (.tagOf (.var "args")) (eStr "voucher")`), NEVER walking nested pairs!
    Passing `("quote", (0, adminVoucher))` compiles cleanly into `encodeExpr (.lit (.pair (.nat 0) adminVoucher))`,
    decodes cleanly via `decodeExpr`, and carries a live `Val.voucher` (`containsVoucher = true`)! -/
theorem break_w2_new_3_compile_nested_quote_voucher_smuggling :
    let adminV : Val := .voucher ⟨"v-admin", "base", "export", ["owner"], 999999, false⟩
    let nestedQuote := Val.tagged "quote" (.pair (.nat 0) adminV)
    let compiled := encodeExpr (.lit (.pair (.nat 0) adminV))
    let res := eval 10000 10000 (EvalEnv.fromAssoc []) [("input", nestedQuote)] w2_3_compile
    okVal res = some compiled ∧
    decodeExpr compiled = some (.lit (.pair (.nat 0) adminV)) ∧
    Val.containsVoucher compiled = true := by
  exact ⟨rfl, rfl, rfl⟩

/-- **NEW `CRITICAL-BREAK` W2-NEW-4** (`Waist2/SeedsA.lean:522, 586-624`):
    (a) `w2_4_signin_check` does NOT bind `person` (`personLane`) inside the operator-sealed
        `"auth-claim"` payload! A valid sealed claim ALREADY marked spent (`used-req`) on
        `"personA"` replays cleanly against `"personB"` sharing the same trusted credential!
    (b) `w2_4_quorum_check` with `enableFb = true` AND `enforceS73 = true` STILL allows
        **2 out of 5** owners (`o1, o2`) to close a 5-owner lane for good (`("taken", (2, 2))`),
        breaking `2k > nOrig` quorum intersection against `{o3, o4, o5}`! -/
theorem break_w2_new_4_signin_cross_person_replay_and_2of5_fallback_coup :
    -- Part A: Cross-person sealed claim replay
    let claim := .pair (.str "vDig1") (.pair (.str "idp") (.pair (.str "shared-sub") (.pair (.str "ephK1") (.str "req-9"))))
    let claimSeal := mkTestSeal (Val.tagged "auth-claim" claim)
    let cred := .pair (.str "vDig1") (.pair (.str "idp") (.str "shared-sub"))
    let signEnv := EvalEnv.fromAssoc
      [ (Val.scopedKey "base" "export" (Val.tagged "base-verifier" (.str "vDig1")), .bool true)
      -- Already spent on personA!
      , (Val.scopedKey "personA" "meta" (Val.tagged "used-req" (.str "req-9")), .bool true)
      , (Val.scopedKey "personA" "meta" (Val.tagged "trusted-creds" .nil), Val.ofList [cred])
      , (Val.scopedKey "personB" "meta" (Val.tagged "trusted-creds" .nil), Val.ofList [cred])
      ] (verifySealFn := testVerifySeal)
    let rPersonA := eval 10000 10000 signEnv [("input", .pair (.str "personA") (.pair claim (.str claimSeal)))] w2_4_signin_check
    let rPersonB := eval 10000 10000 signEnv [("input", .pair (.str "personB") (.pair claim (.str claimSeal)))] w2_4_signin_check
    -- Part B: 2-of-5 minority close under `enableFb = true, enforceS73 = true`
    let fiveOwners := Val.ofStrList ["o1", "o2", "o3", "o4", "o5"]
    let polFbS73 := .pair (.bool false) (.pair (.bool true) (.pair (.bool true) (.pair (.nat 50) (.pair (.nat 10) (.bool true)))))
    let seal100 := mkTestSeal (Val.tagged "clock" (.nat 100))
    let govEnv := EvalEnv.fromAssoc
      [ (Val.scopedKey "L5" "meta" (Val.tagged "gov-policy" .nil), polFbS73)
      , (Val.scopedKey "L5" "meta" (Val.tagged "owner-last-active" (.str "o1")), .nat 100)
      , (Val.scopedKey "L5" "meta" (Val.tagged "owner-last-active" (.str "o2")), .nat 100)
      , (Val.scopedKey "L5" "meta" (Val.tagged "owner-last-active" (.str "o3")), .nat 10)
      , (Val.scopedKey "L5" "meta" (Val.tagged "owner-last-active" (.str "o4")), .nat 10)
      , (Val.scopedKey "L5" "meta" (Val.tagged "owner-last-active" (.str "o5")), .nat 10)
      ] (verifySealFn := testVerifySeal)
    let r2of5Close := eval 10000 10000 govEnv [("input",
      .pair (.str "L5") (.pair fiveOwners (.pair (Val.ofStrList ["o1", "o2"]) (.pair .nil (.pair (.nat 100) (.str seal100))))))]
      w2_4_quorum_check
    okVal rPersonA = some (Val.tagged "refused" (.str "replayed-req-id")) ∧
    okVal rPersonB = some (Val.tagged "ok" (.pair (.str "personB") (.str "ephK1"))) ∧
    okVal r2of5Close = some (Val.tagged "taken" (.pair (.nat 2) (.nat 2))) := by
  exact ⟨rfl, rfl, rfl⟩

/-- **NEW `CRITICAL-BREAK` W2-NEW-5** (`Waist2/SeedsB.lean:133-144`):
    `w2_5_route_ask_mended` tracks a global visited list `tSeen` across ALL DFS branches and
    IMMEDIATELY aborts with `("cycle-cut", askId)` upon revisiting ANY node in `tSeen`!
    Consequence: On a 100% ACYCLIC diamond DAG
      `origin -> [teamA, teamB]`, `teamA -> [shared]`, `teamB -> [shared, target]`, `shared -> []`
    where `target` IS reachable in 2 hops (`origin -> teamB -> target`), `w2_5_route_ask_mended`
    aborts with FALSE `("cycle-cut", "ask-diam")` and NEVER delivers to `target`! -/
theorem break_w2_new_5_route_ask_mended_diamond_false_cycle_cut :
    let env := EvalEnv.fromAssoc
      [ (Val.scopedKey "origin" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["teamA", "teamB"])
      , (Val.scopedKey "teamA"  "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["shared"])
      , (Val.scopedKey "teamB"  "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["shared", "target"])
      , (Val.scopedKey "shared" "meta" (Val.tagged "ask-upstreams" .nil), .nil)
      , (Val.scopedKey "target" "inbox" (Val.tagged "inbox-quota" .nil), .nat 10)
      , (Val.scopedKey "target" "inbox" (Val.tagged "inbox-count" (.str "alice")), .nat 0)
      ]
    let res := eval 10000 10000 env [("input",
      .pair (.str "alice") (.pair (.str "ask-diam") (.pair (.str "origin") (.pair (.str "target")
        (.pair (.pair (.str "hello") .nil) (.nat 10))))))] w2_5_route_ask_mended
    okVal res = some (Val.tagged "cycle-cut" (.str "ask-diam")) := by
  rfl

/-- **NEW `CRITICAL-BREAK` W2-NEW-6** (`Waist2/SeedsB.lean:264-309`):
    `w2_6_watch_splitter` NEVER deduplicates `watches` by `watchId`!
    Under `fairMode = true` with `pBud = 5` (`rem = 4`), registering 4 duplicate `("evil", 4)`
    entries before `("honest", 4)` sets `m = 5`, `fairShare = max 1 (4 / 5) = 1`, emitting
    **4 duplicate child fires for `"evil"` (taking 100% of remaining budget = 4)** while
    **100% STARVING `"honest"` (`alloc = 0`, dropped completely!)**! -/
theorem break_w2_new_6_watch_splitter_duplicate_watchId_sybil_starvation :
    let env := EvalEnv.fromAssoc
      [ (Val.scopedKey "lane1" "meta" (Val.tagged "principal-kind" (.str "evil")), .str "agent")
      , (Val.scopedKey "lane1" "meta" (Val.tagged "principal-kind" (.str "honest")), .str "agent") ]
    let sybilWatches := Val.ofList
      [ .pair (.str "evil") (.nat 4), .pair (.str "evil") (.nat 4)
      , .pair (.str "evil") (.nat 4), .pair (.str "evil") (.nat 4)
      , .pair (.str "honest") (.nat 4) ]
    let res := eval 10000 10000 env [("input",
      .pair (.str "lane1") (.pair (.nat 5) (.pair (.nat 0) (.pair (.nat 8) (.pair (.str "ev-1")
        (.pair (.nat 2) (.pair (.nat 1) (.pair (.nat 0) (.pair (.nat 100) (.pair (.bool true) sybilWatches))))))))))]
      w2_6_watch_splitter
    let evilFire := Val.pair (.str "evil") (.pair (.nat 1) (.pair (.nat 1) (.nat 2)))
    okVal res = some (Val.tagged "ok" (Val.ofList [evilFire, evilFire, evilFire, evilFire])) := by
  rfl

/-- **NEW `CRITICAL-BREAK` W2-NEW-7** (`Waist2/SeedsB.lean:451-455, 470-477`):
    (a) Stale sealed-clock replay permanently defeats voucher expiration in `w2_8_check_voucher`:
        `w2_8_check_voucher` NEVER checks `nowTick` against a stored monotonic lane clock
        (unlike `Waist1.Core.currentSealedTick` and unlike `w2_8_check_seam_witness`!).
        An expired voucher (`leaseUntil = 50`) at real time `1000` is redeemed FOREVER by
        replaying any historical operator-sealed tick (`nowTick = 10`, `seal10`)!
    (b) `w2_8_replay_obs` omits `(laneId, partId)` from the `"outside-obs"` seal! A clearance-5
        observation from `"alice-lane"` (`bob` has clearance `0` -> refused!) replays cleanly as
        `("ok", (5, "alice-secret"))` when `bob` submits it under `"bob-lane"` (clearance `5`)! -/
theorem break_w2_new_7_voucher_stale_clock_replay_and_obs_cross_lane_launder :
    let expVc : Val := .voucher ⟨"v-exp", "proj", "export", ["write"], 50, false⟩
    let seal1000 := mkTestSeal (Val.tagged "clock" (.nat 1000))
    let staleSeal10 := mkTestSeal (Val.tagged "clock" (.nat 10))
    let obsSeal := mkTestSeal (Val.tagged "outside-obs" (.pair (.nat 5) (.str "alice-secret")))
    let env := EvalEnv.fromAssoc
      [ (Val.scopedKey "alice-lane" "private" (Val.tagged "reader-clearance" (.str "bob")), .nat 0)
      , (Val.scopedKey "bob-lane"   "export"  (Val.tagged "reader-clearance" (.str "bob")), .nat 5)
      ] (verifySealFn := testVerifySeal)
    -- Voucher IS expired at tick 1000...
    let rAt1000 := eval 10000 10000 env [("input",
      .pair (.str "proj") (.pair (.str "export") (.pair (.str "write") (.pair expVc (.pair (.nat 1000) (.str seal1000))))))]
      w2_8_check_voucher
    -- ...yet succeeds FOREVER by replaying old sealed tick 10!
    let rReplay10 := eval 10000 10000 env [("input",
      .pair (.str "proj") (.pair (.str "export") (.pair (.str "write") (.pair expVc (.pair (.nat 10) (.str staleSeal10))))))]
      w2_8_check_voucher
    -- Alice's obs refused on alice-lane...
    let rAliceLane := eval 10000 10000 env [("input",
      .pair (.str "alice-lane") (.pair (.str "private") (.pair (.str "bob") (.pair (.str "alice-secret") (.pair (.nat 5) (.str obsSeal))))))]
      w2_8_replay_obs
    -- ...yet accepted on bob-lane because `(laneId, partId)` is unbound in `"outside-obs"` seal!
    let rBobLane := eval 10000 10000 env [("input",
      .pair (.str "bob-lane") (.pair (.str "export") (.pair (.str "bob") (.pair (.str "alice-secret") (.pair (.nat 5) (.str obsSeal))))))]
      w2_8_replay_obs
    okVal rAt1000 = some (Val.tagged "refused" (.str "voucher-expired")) ∧
    okVal rReplay10 = some (Val.tagged "ok" (.pair (.str "v-exp") (.bool false))) ∧
    okVal rAliceLane = some (Val.tagged "refused" (.str "clearance-denied")) ∧
    okVal rBobLane = some (Val.tagged "ok" (.pair (.nat 5) (.str "alice-secret"))) := by
  exact ⟨rfl, rfl, rfl, rfl⟩

end RedTeam.Waist2Attacks
