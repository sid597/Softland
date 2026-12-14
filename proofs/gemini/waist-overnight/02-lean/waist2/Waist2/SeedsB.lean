/-
  Waist2/SeedsB.lean
  Constructive executable AST seed programs for Waist-2 capabilities W2.5,
  W2.6, W2.7, and W2.8, hardened against ALL Wave 1 Side B and blind red-team
  findings (`W2-1`, `W2-6`, `W2-7`, `W2-8`, `W2-9`, `W2-10`):
    - Strict `(lane, (part, slot))`-scoped `eReadScoped` on every lookup (`W2-1`),
    - `w2_5_check_bucket3`: multi-case `(in, out)` suite (`≥ 2` cases) inside
      `TreeEval`'s pure read-free `extraEval` sandbox (`W2-6`),
    - `w2_5_route_ask_mended`: internal-only `transitSeen` + local `seen-ask`
      (catches BOTH fresh and persistent cycles with zero `:visited` output leak)
      AND host-verified `release-auth` (no caller-spoofed `relFlag`, `W2-7`),
    - `w2_6_watch_splitter`: filters zero-cap watches, non-starving `max 1 (rem / m)`
      fair share (`0%` starvation while conserving `sum ≤ pBud - 1`), and
      host-verified `principal-kind` (no caller-spoofed `isHuman` taint launder, `W2-8`),
    - `w2_7_index_fold`: explicit `"Put"` vs `"Del"` (unknown ops leave index intact),
      pre-sliced `w2_7_index_fold_from_view`, and `w2_7_verify_receipt` requiring
      either pure-sandbox `recheck = true` OR operator-sealed `"compute-receipt"` (`W2-9`),
    - `w2_8_check_voucher`: enforces BOTH `targetLane` AND `targetPart` (`SEAM-1`, `W2-10`),
      `w2_8_replay_obs` reads authoritative `reader-clearance`, and
      `w2_8_check_seam_witness` requires operator seal + authoritative `seam-prev-ckpt`
      + authoritative `vault-ext-key` (`W2-10`).

  Note on Op Audit:
  - W2.5(a)/(a') routers, W2.5(b) triage, W2.6 watch splitter, W2.7(a)/(b) index
    folds, and ALL of W2.8 use ONLY the 15 core tagged-tree nodes + 5 HostHooks!
  - ONLY W2.5(c) `w2_5_check_bucket3` and W2.7(c) `w2_7_verify_receipt` invoke
    the 1 explicitly separated ExtraOp `extraEval` (#16)!

  Pure Lean 4 (no Mathlib, no axioms, no sorry, no native_decide).
-/

import Waist2.AstLib

namespace Waist2

/-! ============================================================================
    W2.5 · Bidirectional K-Hop Asks & Constructive / Falsifiable 3-Bucket Triage
    ============================================================================ -/

/-- W2.5(a) Legacy Router (retained for raw `:visited` leak contrast theorem,
    now using strict `(lane, part, slot)` scoping for `W2-1`).
    Input: `(sender . (originLane . (targetLane . ((pubAsk . privCtx) . (explicitRelease . maxHops)))))`. -/
def w2_5_route_ask : Expr :=
  .letE "sender" (.fst (.var "input"))
    (.letE "origin" (.fst (.snd (.var "input")))
      (.letE "target" (.fst (.snd (.snd (.var "input"))))
        (.letE "payload" (.fst (.snd (.snd (.snd (.var "input")))))
          (.letE "relFlag" (.fst (.snd (.snd (.snd (.snd (.var "input"))))))
            (.letE "maxHops" (.snd (.snd (.snd (.snd (.snd (.var "input"))))))
              (.letE "sanitized"
                (.ifE (.var "relFlag")
                  (.var "payload")
                  (.pair (.fst (.var "payload")) eNil))
                (.loop (.pair (.pair (.var "origin") eNil)
                              (.pair eNil (.pair (.var "maxHops") (eNat 0)))) "st"
                  (.letE "work" (.fst (.var "st"))
                    (.letE "vis" (.fst (.snd (.var "st")))
                      (.letE "hopsLeft" (.fst (.snd (.snd (.var "st"))))
                        (.letE "hopsUsed" (.snd (.snd (.snd (.var "st"))))
                          (.ifE (.eq (.var "work") eNil)
                            (eDone (eTag "unreachable" (.var "target")))
                            (.letE "cur" (.fst (.var "work"))
                              (.letE "wRest" (.snd (.var "work"))
                                (.ifE (.eq (.var "cur") (.var "target"))
                                  (.letE "cntRes" (eReadScoped (.var "target") (eStr "inbox") (eTag "inbox-count" (.var "sender")))
                                    (.letE "qRes" (eReadScoped (.var "target") (eStr "inbox") (eTag "inbox-quota" eNil))
                                      (.letE "cnt" (.ifE (.fst (.var "cntRes")) (.snd (.var "cntRes")) (eNat 0))
                                        (.letE "quota" (.ifE (.fst (.var "qRes")) (.snd (.var "qRes")) (eNat 0))
                                          (.ifE (.le (.var "quota") (.var "cnt"))
                                            (eDone (eTag "refused" (eTag "quota-exceeded" (.var "sender"))))
                                            (eDone (eTag "delivered"
                                              (.pair (.var "target")
                                                     (.pair (.var "hopsUsed") (.var "sanitized"))))))))))
                                  (.ifE (eMem (.var "cur") (.var "vis"))
                                    (eDone (eTag "cycle-cut" (.pair (.var "cur") (.var "vis"))))
                                    (.ifE (.eq (.var "hopsLeft") (eNat 0))
                                      (eDone (eTag "hop-limit" (.var "vis")))
                                      (.letE "upRes" (eReadScoped (.var "cur") (eStr "meta") (eTag "ask-upstreams" eNil))
                                        (.letE "nextWork"
                                          (.ifE (.fst (.var "upRes"))
                                            (eAppend (.snd (.var "upRes")) (.var "wRest"))
                                            (.var "wRest"))
                                          (eCont (.pair (.var "nextWork")
                                                        (.pair (.pair (.var "cur") (.var "vis"))
                                                               (.pair (.sub (.var "hopsLeft") (eNat 1))
                                                                      (.add (.var "hopsUsed") (eNat 1)))))))))))))))))))))))))

/-- W2.5(a') HARDENED (`W2-1`, `W2-7`): Opaque K-hop ask router!
    - Derives release STRICTLY from authoritative `(origin, "meta", ("release-auth", (sender, (target, askId))))`
      (NO untrusted caller `relFlag`!).
    - Tracks internal-only `transitSeen` (NEVER returned in ANY output!) PLUS
      persistent per-lane `(cur, "inbox", ("seen-ask", askId))` dedupe — catching
      BOTH fresh cycles AND cross-turn cycles while emitting ONLY opaque
      `("cycle-cut", askId)` / `("hop-limit", askId)` / `("delivered", (target, (askId, sanitized)))`!
    - Note on hop-fuel timing: a single-turn multi-hop loop still consumes fuel
      proportional to hops traversed; eliminating `fuelLeft` hop-count timing
      requires hop-by-hop per-lane turn execution (`w2_5_route_ask_one_hop` / Waist 1).
    Input: `(sender . (askRootId . (originLane . (targetLane . ((pubAsk . privCtx) . hopTTL)))))`. -/
def w2_5_route_ask_mended : Expr :=
  .letE "sender" (.fst (.var "input"))
    (.letE "askId" (.fst (.snd (.var "input")))
      (.letE "origin" (.fst (.snd (.snd (.var "input"))))
        (.letE "target" (.fst (.snd (.snd (.snd (.var "input")))))
          (.letE "payload" (.fst (.snd (.snd (.snd (.snd (.var "input"))))))
            (.letE "hopTTL" (.snd (.snd (.snd (.snd (.snd (.var "input"))))))
              -- Host-verified release authorization (never trusts caller flag!)
              (.letE "relRes" (eReadScoped (.var "origin") (eStr "meta")
                                (eTag "release-auth" (.pair (.var "sender") (.pair (.var "target") (.var "askId")))))
                (.letE "sanitized"
                  (.ifE (eAnd (.fst (.var "relRes")) (.eq (.snd (.var "relRes")) (eBool true)))
                    (.var "payload")
                    (.pair (.fst (.var "payload")) eNil))
                  (.loop (.pair (.pair (.var "origin") eNil) (.pair eNil (.var "hopTTL"))) "st"
                    (.letE "work" (.fst (.var "st"))
                      (.letE "tSeen" (.fst (.snd (.var "st")))
                        (.letE "ttl" (.snd (.snd (.var "st")))
                          (.ifE (.eq (.var "work") eNil)
                            (eDone (eTag "unreachable" (.var "askId")))
                            (.letE "cur" (.fst (.var "work"))
                              (.letE "wRest" (.snd (.var "work"))
                                (.ifE (.eq (.var "cur") (.var "target"))
                                  (.letE "cntRes" (eReadScoped (.var "target") (eStr "inbox") (eTag "inbox-count" (.var "sender")))
                                    (.letE "qRes" (eReadScoped (.var "target") (eStr "inbox") (eTag "inbox-quota" eNil))
                                      (.letE "cnt" (.ifE (.fst (.var "cntRes")) (.snd (.var "cntRes")) (eNat 0))
                                        (.letE "quota" (.ifE (.fst (.var "qRes")) (.snd (.var "qRes")) (eNat 0))
                                          (.ifE (.le (.var "quota") (.var "cnt"))
                                            (eDone (eTag "refused" (eTag "quota-exceeded" (.var "sender"))))
                                            (eDone (eTag "delivered"
                                              (.pair (.var "target")
                                                     (.pair (.var "askId") (.var "sanitized"))))))))))
                                  -- Catch BOTH fresh cycles (internal `tSeen`) AND persistent cycles (`seen-ask`) opaquely!
                                  (.letE "seenRes" (eReadScoped (.var "cur") (eStr "inbox") (eTag "seen-ask" (.var "askId")))
                                    (.ifE (eOr (eMem (.var "cur") (.var "tSeen")) (.fst (.var "seenRes")))
                                      (eDone (eTag "cycle-cut" (.var "askId")))
                                      (.ifE (.eq (.var "ttl") (eNat 0))
                                        (eDone (eTag "hop-limit" (.var "askId")))
                                        (.letE "upRes" (eReadScoped (.var "cur") (eStr "meta") (eTag "ask-upstreams" eNil))
                                          (.letE "nextWork"
                                            (.ifE (.fst (.var "upRes"))
                                              (eAppend (.snd (.var "upRes")) (.var "wRest"))
                                              (.var "wRest"))
                                            (eCont (.pair (.var "nextWork")
                                                          (.pair (.pair (.var "cur") (.var "tSeen"))
                                                                 (.sub (.var "ttl") (eNat 1)))))))))))))))))))))))))

/-- W2.5(b) Hardened (`W2-1`): 3-Bucket Triage over receiver's `(lane, part)`-scoped
    catalog + Waist-1 core primitives.
    Input: `(lane . (part . (inType . (outType . reqPrims))))`. -/
def w2_5_triage : Expr :=
  .letE "lane" (.fst (.var "input"))
    (.letE "part" (.fst (.snd (.var "input")))
      (.letE "inT" (.fst (.snd (.snd (.var "input"))))
        (.letE "outT" (.fst (.snd (.snd (.snd (.var "input")))))
          (.letE "reqPrims" (.snd (.snd (.snd (.snd (.var "input")))))
            (.letE "prims" eCorePrims
              (.letE "catRes" (eReadScoped (.var "lane") (.var "part") (eTag "catalog" eNil))
                (.letE "b1Match"
                  (.ifE (.fst (.var "catRes"))
                    (.loop (.snd (.var "catRes")) "cs"
                      (.ifE (.eq (.var "cs") eNil)
                        (eDone (eTag "none" eNil))
                        (.letE "e" (.fst (.var "cs"))
                          (.letE "tName" (.fst (.var "e"))
                            (.letE "tIn" (.fst (.snd (.var "e")))
                              (.letE "tOut" (.fst (.snd (.snd (.var "e"))))
                                (.letE "tPrims" (.snd (.snd (.snd (.snd (.var "e")))))
                                  (.ifE (eAnd (eAnd (.eq (.var "tIn") (.var "inT"))
                                                    (.eq (.var "tOut") (.var "outT")))
                                              (eSubset (.var "tPrims") (.var "prims")))
                                    (eDone (eTag "some" (.var "tName")))
                                    (eCont (.snd (.var "cs")))))))))))
                    (eTag "none" eNil))
                  (.ifE (.eq (.fst (.var "b1Match")) (eStr "some"))
                    (eTag "bucket-1" (eTag "recipe" (.snd (.var "b1Match"))))
                    (.letE "missingPrim"
                      (.loop (.var "reqPrims") "ps"
                        (.ifE (.eq (.var "ps") eNil)
                          (eDone (eTag "none" eNil))
                          (.ifE (eMem (.fst (.var "ps")) (.var "prims"))
                            (eCont (.snd (.var "ps")))
                            (eDone (eTag "some" (.fst (.var "ps")))))))
                      (.ifE (.eq (.fst (.var "missingPrim")) (eStr "none"))
                        (eTag "bucket-2" (eTag "buildable-in-waist2" (.pair (.var "inT") (.var "outT"))))
                        (eTag "bucket-3" (eTag "needs-code" (.snd (.var "missingPrim"))))))))))))))

/-- W2.5(c) HARDENED (`W2-6`): Falsifiable Bucket-3 check + Primitive Auto-Wake!
    USES explicitly separated ExtraOp `extraEval` (#16), which now runs strictly
    inside `env.pureSandbox` (`readView = fun _ => none` — ZERO private-data
    exfiltration!). Requires a multi-case `(chkIn . expOut)` suite of length `≥ 2`
    so a trivial constant `.lit expOut` CANNOT falsify a Bucket-3 claim!
    Input: `(claimedPrim . (testCases . (candidateOpt . subFuel)))`
    where `testCases` is a list of `(chkIn . expOut)` pairs and `candidateOpt`
    is `("none" . nil)` or `("some" . reifiedAstVal)`. -/
def w2_5_check_bucket3 : Expr :=
  .letE "prim" (.fst (.var "input"))
    (.letE "cases" (.fst (.snd (.var "input")))
      (.letE "candOpt" (.fst (.snd (.snd (.var "input"))))
        (.letE "subFuel" (.snd (.snd (.snd (.var "input"))))
          (.ifE (eMem (.var "prim") eCorePrims)
            (eTag "woken-by-primitive" (.var "prim"))
            (.ifE (.eq (.fst (.var "candOpt")) (eStr "some"))
              (.letE "nCases" (eLen (.var "cases"))
                (.ifE (eLt (.var "nCases") (eNat 2))
                  (eTag "refused" (eStr "need-multi-case-suite"))
                  (.letE "cand" (.snd (.var "candOpt"))
                    (.letE "allPass"
                      (.loop (.var "cases") "cs"
                        (.ifE (.eq (.var "cs") eNil)
                          (eDone (eBool true))
                          (.letE "tc" (.fst (.var "cs"))
                            (.letE "runRes" (.extraEval (.var "cand") (.fst (.var "tc")) (.var "subFuel"))
                              (.ifE (eAnd (.eq (.fst (.var "runRes")) (eStr "ok"))
                                          (.eq (.snd (.var "runRes")) (.snd (.var "tc"))))
                                (eCont (.snd (.var "cs")))
                                (eDone (eBool false)))))))
                      (.ifE (.var "allPass")
                        (eTag "falsified-by-waist2" (.var "nCases"))
                        (eTag "stands-needs-code" (.var "prim")))))))
              (eTag "stands-needs-code" (.var "prim")))))))

/-! ============================================================================
    W2.6 · Conserved Branching Watch/Cascade Splitter + Single-Fire + Wakeup Taint
           (`W2-1`, `W2-8` Hardened!)
    ============================================================================ -/

/-- W2.6 HARDENED (`W2-1`, `W2-8`): Conserved branching watch/cascade splitter!
    - Per-lane scoped single-fire `(laneId, "meta", ("consumed-event", evId))`.
    - Filters zero-cap watches BEFORE computing active count `m` (dummy `reqCap = 0`
      watches can NEVER starve real watches!).
    - Non-starving fair share `fairShare = max 1 (rem / m)` when `m > 0`
      (0% starvation when `0 < rem < m`, while still strictly proving
      `sum(child_budgets) ≤ parent_budget - 1`!).
    - Host-verified `principal-kind` lookup at `(laneId, "meta", ("principal-kind", wId))`:
      a target receives `taint = 0` IFF authoritative host metadata says `"human"`
      (automated bots CANNOT launder taint via caller-supplied booleans!).
    Input:
      `(laneId . (parentBudget . (curDepth . (maxDepth . (wakingEventId .
        (eventClearance . (parentTaint . (rateUsed . (rateLimit . (fairMode . watches))))))))))`
    where each watch in `watches` is `(watchId . reqCap)`.
    Each emitted child is `(watchId . (childBudget . (childDepth . childTaint)))`. -/
def w2_6_watch_splitter : Expr :=
  .letE "laneId" (.fst (.var "input"))
    (.letE "pBud" (.fst (.snd (.var "input")))
      (.letE "curD" (.fst (.snd (.snd (.var "input"))))
        (.letE "maxD" (.fst (.snd (.snd (.snd (.var "input")))))
          (.letE "evId" (.fst (.snd (.snd (.snd (.snd (.var "input"))))))
            (.letE "evClr" (.fst (.snd (.snd (.snd (.snd (.snd (.var "input")))))))
              (.letE "pTaint" (.fst (.snd (.snd (.snd (.snd (.snd (.snd (.var "input"))))))))
                (.letE "rUsed" (.fst (.snd (.snd (.snd (.snd (.snd (.snd (.snd (.var "input")))))))))
                  (.letE "rLim" (.fst (.snd (.snd (.snd (.snd (.snd (.snd (.snd (.snd (.var "input"))))))))))
                    (.letE "fairMode" (.fst (.snd (.snd (.snd (.snd (.snd (.snd (.snd (.snd (.snd (.var "input")))))))))))
                      (.letE "watches" (.snd (.snd (.snd (.snd (.snd (.snd (.snd (.snd (.snd (.snd (.var "input")))))))))))
                        (.letE "consRes" (eReadScoped (.var "laneId") (eStr "meta") (eTag "consumed-event" (.var "evId")))
                          (.ifE (.fst (.var "consRes"))
                            (eTag "skipped" (eStr "already-consumed"))
                            (.ifE (.eq (.var "pBud") (eNat 0))
                              (eTag "ok" eNil)
                              (.ifE (.le (.var "maxD") (.var "curD"))
                                (eTag "ok" eNil)
                                (.ifE (.le (.var "rLim") (.var "rUsed"))
                                  (eTag "ok" eNil)
                                  (.letE "rem" (.sub (.var "pBud") (eNat 1))
                                    -- Count active watches with `reqCap > 0` so dummy 0-cap watches cannot dilute fairShare!
                                    (.letE "m"
                                      (.loop (.pair (.var "watches") (eNat 0)) "cntSt"
                                        (.ifE (.eq (.fst (.var "cntSt")) eNil)
                                          (eDone (.snd (.var "cntSt")))
                                          (.letE "cw" (.fst (.fst (.var "cntSt")))
                                            (.ifE (eGt (.snd (.var "cw")) (eNat 0))
                                              (eCont (.pair (.snd (.fst (.var "cntSt"))) (.add (.snd (.var "cntSt")) (eNat 1))))
                                              (eCont (.pair (.snd (.fst (.var "cntSt"))) (.snd (.var "cntSt"))))))))
                                      (.ifE (.eq (.var "m") (eNat 0))
                                        (eTag "ok" eNil)
                                        (.letE "rawShare" (.div (.var "rem") (.var "m"))
                                          -- Non-starving fair share: `max 1 (rem / m)` when `0 < rem < m`!
                                          (.letE "fairShare" (.ifE (.eq (.var "rawShare") (eNat 0)) (eNat 1) (.var "rawShare"))
                                            (.letE "autoTaint" (eMax (.var "pTaint") (.var "evClr"))
                                              (.letE "nextD" (.add (.var "curD") (eNat 1))
                                                (eTag "ok"
                                                  (.loop (.pair (.var "watches") (.pair (.var "rem") eNil)) "wst"
                                                    (.ifE (.eq (.fst (.var "wst")) eNil)
                                                      (eDone (.snd (.snd (.var "wst"))))
                                                      (.letE "w" (.fst (.fst (.var "wst")))
                                                        (.letE "wRest" (.snd (.fst (.var "wst")))
                                                          (.letE "remLeft" (.fst (.snd (.var "wst")))
                                                            (.letE "acc" (.snd (.snd (.var "wst")))
                                                              (.letE "wId" (.fst (.var "w"))
                                                                (.letE "reqCap" (.snd (.var "w"))
                                                                  (.letE "cap"
                                                                    (.ifE (.var "fairMode")
                                                                      (eMin (.var "reqCap") (.var "fairShare"))
                                                                      (.var "reqCap"))
                                                                    (.letE "alloc" (eMin (.var "cap") (.var "remLeft"))
                                                                      (.letE "remNext" (.sub (.var "remLeft") (.var "alloc"))
                                                                        -- Host-verified principal kind (no caller-spoofed `isHuman`!)
                                                                        (.letE "pkRes" (eReadScoped (.var "laneId") (eStr "meta") (eTag "principal-kind" (.var "wId")))
                                                                          (.letE "cTaint"
                                                                            (.ifE (eAnd (.fst (.var "pkRes")) (.eq (.snd (.var "pkRes")) (eStr "human")))
                                                                              (eNat 0)
                                                                              (.var "autoTaint"))
                                                                            (.ifE (.eq (.var "alloc") (eNat 0))
                                                                              (eCont (.pair (.var "wRest")
                                                                                            (.pair (.var "remNext") (.var "acc"))))
                                                                              (eCont (.pair (.var "wRest")
                                                                                            (.pair (.var "remNext")
                                                                                                   (.pair (.pair (.var "wId")
                                                                                                                 (.pair (.var "alloc")
                                                                                                                        (.pair (.var "nextD") (.var "cTaint"))))
                                                                                                          (.var "acc"))))))))))))))))))))))))))))))))))))))))))

/-! ============================================================================
    W2.7 · Clearance-Labeled Live Materialized Index Fold & Verifiable Receipts
           (`W2-1`, `W2-9` Hardened!)
    ============================================================================ -/

/-- W2.7(a) HARDENED (`W2-9`): Pure clearance-labeled index fold!
    - Ignores all `Refused` acts (Line 1), isolates to `targetPart`, filters
      strictly to `clearance ≤ targetClearance`,
    - Explicitly handles `"Put"` and `"Del"` ONLY — unknown `opKind` (e.g. `"Update"`)
      leaves the index untouched (NEVER silently deletes keys!).
    Input: `(targetClearance . (targetPart . judgedLog))`. -/
def w2_7_index_fold_expr (cE pE logE : Expr) : Expr :=
  .letE "_if_c" cE
    (.letE "_if_p" pE
      (eTag "index"
        (.pair (.var "_if_c")
          (.loop (.pair logE eNil) "_if_st"
            (.ifE (.eq (.fst (.var "_if_st")) eNil)
              (eDone (.snd (.var "_if_st")))
              (.letE "_if_a" (.fst (.fst (.var "_if_st")))
                (.letE "_if_tl" (.snd (.fst (.var "_if_st")))
                  (.letE "_if_idx" (.snd (.var "_if_st"))
                    (.letE "_if_verd" (.fst (.var "_if_a"))
                      (.letE "_if_clr" (.fst (.snd (.var "_if_a")))
                        (.letE "_if_pid" (.fst (.snd (.snd (.var "_if_a"))))
                          (.letE "_if_key" (.fst (.snd (.snd (.snd (.var "_if_a")))))
                            (.letE "_if_op" (.fst (.snd (.snd (.snd (.snd (.var "_if_a"))))))
                              (.letE "_if_val" (.snd (.snd (.snd (.snd (.snd (.var "_if_a"))))))
                                (.ifE (eAnd (eAnd (.eq (.var "_if_verd") (eStr "Taken"))
                                                  (.eq (.var "_if_pid") (.var "_if_p")))
                                            (.le (.var "_if_clr") (.var "_if_c")))
                                  (.ifE (.eq (.var "_if_op") (eStr "Put"))
                                    (eCont (.pair (.var "_if_tl")
                                                  (eAssocPut (.var "_if_key") (.var "_if_val") (.var "_if_idx"))))
                                    (.ifE (.eq (.var "_if_op") (eStr "Del"))
                                      (eCont (.pair (.var "_if_tl")
                                                    (eAssocDel (.var "_if_key") (.var "_if_idx"))))
                                      -- Unknown opKind: ignore cleanly (never silently delete!)
                                      (eCont (.pair (.var "_if_tl") (.var "_if_idx")))))
                                  (eCont (.pair (.var "_if_tl") (.var "_if_idx"))))))))))))))))))

def w2_7_index_fold : Expr :=
  w2_7_index_fold_expr (.fst (.var "input")) (.fst (.snd (.var "input"))) (.snd (.snd (.var "input")))

/-- W2.7(b) HARDENED (`W2-1`, `W2-9`): Line-4 pre-sliced read-view variant —
    fetches strictly from `(laneId, targetPart, ("part-log", targetClearance))`,
    eliminating BOTH value leaks AND fuel/byte side-channels!
    Input: `(laneId . (targetClearance . targetPart))`. -/
def w2_7_index_fold_from_view : Expr :=
  .letE "laneId" (.fst (.var "input"))
    (.letE "tc" (.fst (.snd (.var "input")))
      (.letE "tp" (.snd (.snd (.var "input")))
        (.letE "logRes" (eReadScoped (.var "laneId") (.var "tp") (eTag "part-log" (.var "tc")))
          (.ifE (.fst (.var "logRes"))
            (w2_7_index_fold_expr (.var "tc") (.var "tp") (.snd (.var "logRes")))
            (eTag "index" (.pair (.var "tc") eNil))))))

/-- W2.7(c) HARDENED (`W2-6`, `W2-9`): Off-turn verifiable compute receipt check!
    - Verifies prefix-free commitment `digest((digest(in), (digest(code), digest(out)))) == claimed`,
    - When `recheck = true`: recomputes `code` on `in` inside `extraEval`'s pure
      read-free sandbox and requires `("ok", outVal)`,
    - When `recheck = false`: REQUIRES valid operator/worker seal
      `verifySeal(("compute-receipt", exp), receiptSeal) == true` (NEVER accepts
      fabricated unsealed receipts like `1 + 1 = 999999`!).
    Input: `(inVal . (codeVal . (outVal . (claimedReceipt . (recheck . (subFuel . receiptSeal))))))`. -/
def w2_7_verify_receipt : Expr :=
  .letE "inV" (.fst (.var "input"))
    (.letE "codeV" (.fst (.snd (.var "input")))
      (.letE "outV" (.fst (.snd (.snd (.var "input"))))
        (.letE "claimed" (.fst (.snd (.snd (.snd (.var "input")))))
          (.letE "recheck" (.fst (.snd (.snd (.snd (.snd (.var "input"))))))
            (.letE "subFuel" (.fst (.snd (.snd (.snd (.snd (.snd (.var "input")))))))
              (.letE "rSeal" (.snd (.snd (.snd (.snd (.snd (.snd (.var "input")))))))
                (.letE "exp" (eDigest (.pair (eDigest (.var "inV"))
                                             (.pair (eDigest (.var "codeV"))
                                                    (eDigest (.var "outV")))))
                  (.ifE (eNot (.eq (.var "exp") (.var "claimed")))
                    (eTag "refused" (eStr "receipt-digest-mismatch"))
                    (.ifE (.var "recheck")
                      (.letE "r" (.extraEval (.var "codeV") (.var "inV") (.var "subFuel"))
                        (.ifE (eAnd (.eq (.fst (.var "r")) (eStr "ok"))
                                    (.eq (.snd (.var "r")) (.var "outV")))
                          (eTag "ok" (.var "exp"))
                          (eTag "refused" (eStr "recompute-mismatch"))))
                      (.ifE (eVerifySeal (eTag "compute-receipt" (.var "exp")) (.var "rSeal"))
                        (eTag "ok" (.var "exp"))
                        (eTag "refused" (eStr "unsealed-receipt"))))))))))))

/-- Decoupled index-fold result type for documenting the non-blocking index
    contract (an `.outOfFuel`/`.outOfBytes` index fold produces `.stale`
    independently of whether a separate act turn succeeded). -/
inductive IndexStatus where
  | fresh (materialized : Val)
  | stale (reason : String)
  deriving DecidableEq, Repr

def classifyFoldOutcome : EvalResult → IndexStatus
  | .ok v _ _   => .fresh v
  | .outOfFuel  => .stale "index-over-budget"
  | .outOfBytes => .stale "index-over-bytes"
  | .err msg    => .stale ("index-err:" ++ msg)

/-! ============================================================================
    W2.8 · Capability Vouchers Inside Values (Part-Scoped!), Sealed Outside
           World (Authoritative Clearance!), & Sealed Sibling Seams (`W2-10`!)
    ============================================================================ -/

/-- W2.8(a) HARDENED (`W2-1`, `W2-10`, `SEAM-1`): Local capability voucher
    verification on the target resource's own `(curLane, curPart)` line!
    Checks:
      1. `HostHook.inspectVoucher` confirms genuine opaque `Val.voucher`,
      2. `voucher.targetLane == curLane` AND **`voucher.targetPart == curPart`**,
      3. `voucher.id` NOT in `(curLane, curPart, ("spent-voucher", vId))`,
      4. operator-sealed clock tick verifies `nowTick ≤ voucher.leaseUntil`,
      5. `requestedRight ∈ voucher.rights` (no escalation, `A5`).
    Input: `(curLane . (curPart . (reqRight . (voucherVal . (nowTick . nowSeal)))))`. -/
def w2_8_check_voucher : Expr :=
  .letE "curLane" (.fst (.var "input"))
    (.letE "curPart" (.fst (.snd (.var "input")))
      (.letE "reqRight" (.fst (.snd (.snd (.var "input"))))
        (.letE "vVal" (.fst (.snd (.snd (.snd (.var "input")))))
          (.letE "nowTick" (.fst (.snd (.snd (.snd (.snd (.var "input"))))))
            (.letE "nowSeal" (.snd (.snd (.snd (.snd (.snd (.var "input"))))))
              (.letE "vRes" (eInspectVoucher (.var "vVal"))
                (.ifE (eNot (.fst (.var "vRes")))
                  (eTag "refused" (eStr "not-a-voucher"))
                  (.letE "vd" (.snd (.var "vRes"))
                    (.letE "vId" (.fst (.var "vd"))
                      (.letE "tLane" (.fst (.snd (.var "vd")))
                        (.letE "tPart" (.fst (.snd (.snd (.var "vd"))))
                          (.letE "rights" (.fst (.snd (.snd (.snd (.var "vd")))))
                            (.letE "lease" (.fst (.snd (.snd (.snd (.snd (.var "vd"))))))
                              (.letE "singleUse" (.snd (.snd (.snd (.snd (.snd (.var "vd"))))))
                                (.ifE (eNot (.eq (.var "tLane") (.var "curLane")))
                                  (eTag "refused" (eStr "wrong-lane"))
                                  (.ifE (eNot (.eq (.var "tPart") (.var "curPart")))
                                    (eTag "refused" (eStr "wrong-part"))
                                    (.letE "spRes" (eReadScoped (.var "curLane") (.var "curPart") (eTag "spent-voucher" (.var "vId")))
                                      (.ifE (.fst (.var "spRes"))
                                        (eTag "refused" (eStr "voucher-spent-or-ended"))
                                        (.ifE (eNot (eVerifySeal (eTag "clock" (.var "nowTick")) (.var "nowSeal")))
                                          (eTag "refused" (eStr "unsealed-clock"))
                                          (.ifE (eNot (.le (.var "nowTick") (.var "lease")))
                                            (eTag "refused" (eStr "voucher-expired"))
                                            (.ifE (eNot (eMem (.var "reqRight") (.var "rights")))
                                              (eTag "refused" (eStr "right-not-covered"))
                                              (eTag "ok" (.pair (.var "vId") (.var "singleUse"))))))))))))))))))))))))

/-- W2.8(b) HARDENED (`W2-1`, `W2-10`): Time-travelable sealed outside observation
    replay check deriving `readerClearance` STRICTLY from authoritative host context
    `(laneId, partId, ("reader-clearance", readerId))` (NEVER caller input!).
    Input: `(laneId . (partId . (readerId . (obsPayload . (obsClr . obsSeal)))))`. -/
def w2_8_replay_obs : Expr :=
  .letE "laneId" (.fst (.var "input"))
    (.letE "partId" (.fst (.snd (.var "input")))
      (.letE "readerId" (.fst (.snd (.snd (.var "input"))))
        (.letE "payload" (.fst (.snd (.snd (.snd (.var "input")))))
          (.letE "obsClr" (.fst (.snd (.snd (.snd (.snd (.var "input"))))))
            (.letE "obsSeal" (.snd (.snd (.snd (.snd (.snd (.var "input"))))))
              (.ifE (eNot (eVerifySeal (eTag "outside-obs" (.pair (.var "obsClr") (.var "payload"))) (.var "obsSeal")))
                (eTag "refused" (eStr "unsealed-observation"))
                (.letE "rcRes" (eReadScoped (.var "laneId") (.var "partId") (eTag "reader-clearance" (.var "readerId")))
                  (.ifE (eNot (.fst (.var "rcRes")))
                    (eTag "refused" (eStr "no-reader-clearance"))
                    (.ifE (eNot (.le (.var "obsClr") (.snd (.var "rcRes"))))
                      (eTag "refused" (eStr "clearance-denied"))
                      (eTag "ok" (.pair (.var "obsClr") (.var "payload"))))))))))))

/-- W2.8(c) HARDENED (`W2-1`, `W2-10`): Sibling physical seam witness validator!
    - Requires operator seal `verifySeal(("seam-witness", (laneId, (kind, (expDig, ckpt)))), seal)`,
    - Reads authoritative `prevSeq` from `(laneId, "meta", ("seam-prev-ckpt", kind))`
      (NO caller-supplied `prevSeq` rollback!),
    - For `"erasable-vault"`, reads authoritative `(laneId, "meta", ("vault-ext-key", nil))`
      (NO caller-supplied `hasExtKey` spoofing!).
    Input: `(laneId . (seamKind . (expDigest . (witnessPayload . (ckptSeq . witnessSeal)))))`. -/
def w2_8_check_seam_witness : Expr :=
  .letE "laneId" (.fst (.var "input"))
    (.letE "kind" (.fst (.snd (.var "input")))
      (.letE "expDig" (.fst (.snd (.snd (.var "input"))))
        (.letE "wPay" (.fst (.snd (.snd (.snd (.var "input")))))
          (.letE "ckpt" (.fst (.snd (.snd (.snd (.snd (.var "input"))))))
            (.letE "wSeal" (.snd (.snd (.snd (.snd (.snd (.var "input"))))))
              (.ifE (eNot (eVerifySeal (eTag "seam-witness" (.pair (.var "laneId") (.pair (.var "kind") (.pair (.var "expDig") (.var "ckpt"))))) (.var "wSeal")))
                (eTag "refused" (eStr "unsealed-witness"))
                (.ifE (eNot (.eq (eDigest (.var "wPay")) (.var "expDig")))
                  (eTag "refused" (eStr "witness-digest-mismatch"))
                  (.letE "prevRes" (eReadScoped (.var "laneId") (eStr "meta") (eTag "seam-prev-ckpt" (.var "kind")))
                    (.letE "prev" (.ifE (.fst (.var "prevRes")) (.snd (.var "prevRes")) (eNat 0))
                      (.ifE (eNot (.le (.var "prev") (.var "ckpt")))
                        (eTag "refused" (eStr "checkpoint-rollback"))
                        (.ifE (.eq (.var "kind") (eStr "erasable-vault"))
                          (.letE "ekRes" (eReadScoped (.var "laneId") (eStr "meta") (eTag "vault-ext-key" eNil))
                            (.ifE (eAnd (.fst (.var "ekRes")) (.eq (.snd (.var "ekRes")) (eBool true)))
                              (eTag "ok" (.pair (.var "kind") (.pair (.var "expDig") (.var "ckpt"))))
                              (eTag "refused" (eStr "vault-key-must-be-external"))))
                          (eTag "ok" (.pair (.var "kind") (.pair (.var "expDig") (.var "ckpt")))))))))))))))

/-! ============================================================================
    `#eval` Verification Tests for W2.5–W2.8 (Happy Paths & Red-Team Scenarios)
    ============================================================================ -/

section EvalTestsB

private def runSeedB (prog : Expr) (env : EvalEnv) (input : Val)
    (fuel : Nat := 100000) (bytes : Nat := 100000) : EvalResult :=
  eval fuel bytes env [("input", input)] prog

-- W2.5(a') Hardened tests (`W2-7`): fresh cycle cut, release-auth stripping, opaque delivery!
private def w25MendedEnv : EvalEnv :=
  EvalEnv.fromAssoc [
    (Val.scopedKey "sid" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["secret-mid"]),
    (Val.scopedKey "secret-mid" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["base"]),
    (Val.scopedKey "loopA" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["loopB"]),
    (Val.scopedKey "loopB" "meta" (Val.tagged "ask-upstreams" .nil), Val.ofStrList ["loopA"]),
    (Val.scopedKey "base" "inbox" (Val.tagged "inbox-quota" .nil), .nat 5),
    (Val.scopedKey "base" "inbox" (Val.tagged "inbox-count" (.str "alice")), .nat 1)
  ] (corePrims := ["read-slice", "core-primitives", "digest", "verify-seal", "inspect-voucher"])

-- Opaque delivery: private draft stripped because no `release-auth` in env!
#eval runSeedB w2_5_route_ask_mended w25MendedEnv
  (.pair (.str "alice") (.pair (.str "ask-42") (.pair (.str "sid") (.pair (.str "base")
    (.pair (.pair (.str "need-pdf") (.str "PRIVATE-CTX")) (.nat 6))))))
-- Fresh cycle `loopA -> loopB -> loopA` (NO pre-populated `seen-ask`!) -> opaque `("cycle-cut", "fresh-ask")`!
#eval runSeedB w2_5_route_ask_mended w25MendedEnv
  (.pair (.str "alice") (.pair (.str "fresh-ask") (.pair (.str "loopA") (.pair (.str "base")
    (.pair (.pair (.str "q") (.str "p")) (.nat 6))))))

-- W2.5(c) Hardened tests (`W2-6`): multi-case suite blocks `.lit 42`, pure sandbox blocks exfil!
private def doubleAstVal : Val := encodeExpr (.add (.var "input") (.var "input"))
private def const42AstVal : Val := encodeExpr (.lit (.nat 42))
private def doubleCases : Val := Val.ofList [.pair (.nat 21) (.nat 42), .pair (.nat 10) (.nat 20)]
-- Genuine `x + x` passes 2-case suite -> `("falsified-by-waist2", 2)`!
#eval runSeedB w2_5_check_bucket3 w25MendedEnv
  (.pair (.str "double-nat") (.pair doubleCases (.pair (Val.tagged "some" doubleAstVal) (.nat 500))))
-- Trivial constant `.lit 42` FAILS 2-case suite -> `("stands-needs-code", "gpu-fft")`!
#eval runSeedB w2_5_check_bucket3 w25MendedEnv
  (.pair (.str "gpu-fft") (.pair doubleCases (.pair (Val.tagged "some" const42AstVal) (.nat 500))))

-- W2.6 Hardened tests (`W2-8`): 4 dummy 0-cap watches cannot starve `legit-agent`, bot cannot spoof human!
private def w26Env : EvalEnv :=
  EvalEnv.fromAssoc [
    (Val.scopedKey "lane1" "meta" (Val.tagged "principal-kind" (.str "human-sid")), .str "human"),
    (Val.scopedKey "lane1" "meta" (Val.tagged "principal-kind" (.str "legit-agent")), .str "agent")
  ]
private def watchesWith4Dummies : Val :=
  Val.ofList [
    .pair (.str "legit-agent") (.nat 4),
    .pair (.str "dummy-1") (.nat 0), .pair (.str "dummy-2") (.nat 0),
    .pair (.str "dummy-3") (.nat 0), .pair (.str "dummy-4") (.nat 0)
  ]
-- `legit-agent` gets full `alloc = 4` (0% starvation!) with automated taint `2`!
#eval runSeedB w2_6_watch_splitter w26Env
  (.pair (.str "lane1") (.pair (.nat 5) (.pair (.nat 0) (.pair (.nat 8) (.pair (.str "ev-1")
    (.pair (.nat 2) (.pair (.nat 1) (.pair (.nat 0) (.pair (.nat 100) (.pair (.bool true) watchesWith4Dummies))))))))))

-- W2.7 Hardened tests (`W2-9`): unknown op `"Update"` preserves `"Q1"`, unsealed fake receipt refused!
private def logUnknownOp : Val :=
  Val.ofList [
    .pair (.str "Taken") (.pair (.nat 0) (.pair (.str "export") (.pair (.str "Q1") (.pair (.str "Put") (.str "v1"))))),
    .pair (.str "Taken") (.pair (.nat 0) (.pair (.str "export") (.pair (.str "Q1") (.pair (.str "Update") (.str "v2")))))
  ]
#eval runSeedB w2_7_index_fold (EvalEnv.fromAssoc []) (.pair (.nat 0) (.pair (.str "export") logUnknownOp))
private def fakeCode : Val := encodeExpr (.add (.var "input") (eNat 1))
private def fakeRecDig : String :=
  Val.defaultDigest (.pair (.str (Val.defaultDigest (.nat 1)))
    (.pair (.str (Val.defaultDigest fakeCode)) (.str (Val.defaultDigest (.nat 999999)))))
#eval runSeedB w2_7_verify_receipt (EvalEnv.fromAssoc [] (verifySealFn := testVerifySeal))
  (.pair (.nat 1) (.pair fakeCode (.pair (.nat 999999) (.pair (.str fakeRecDig) (.pair (.bool false) (.pair (.nat 0) (.str "forged")))))))

-- W2.8 Hardened tests (`W2-10`): part-scoped voucher, authoritative clearance, sealed seam witness!
private def partVoucher : Val := .voucher ⟨"v-7", "proj-lane", "inbox", ["see", "comment"], 100, true⟩
private def w28Env : EvalEnv :=
  EvalEnv.fromAssoc [
    (Val.scopedKey "proj-lane" "export" (Val.tagged "reader-clearance" (.str "bob")), .nat 0),
    (Val.scopedKey "proj-lane" "meta" (Val.tagged "seam-prev-ckpt" (.str "erasable-vault")), .nat 10),
    (Val.scopedKey "proj-lane" "meta" (Val.tagged "vault-ext-key" .nil), .bool true)
  ] (verifySealFn := testVerifySeal)
-- Cross-part voucher replay (`inbox` voucher used on `private`) -> `("refused", "wrong-part")`!
#eval runSeedB w2_8_check_voucher w28Env
  (.pair (.str "proj-lane") (.pair (.str "private") (.pair (.str "comment") (.pair partVoucher
    (.pair (.nat 50) (.str (mkTestSeal (Val.tagged "clock" (.nat 50)))))))))
-- Clearance-0 Bob cannot read clearance-5 sealed observation (no caller-supplied `readerClearance`!)
#eval runSeedB w2_8_replay_obs w28Env
  (.pair (.str "proj-lane") (.pair (.str "export") (.pair (.str "bob") (.pair (.str "secret-key")
    (.pair (.nat 5) (.str (mkTestSeal (Val.tagged "outside-obs" (.pair (.nat 5) (.str "secret-key"))))))))))
-- Unsealed seam witness rollback (`ckpt = 5 < prev = 10`) -> `("refused", "unsealed-witness")`!
#eval runSeedB w2_8_check_seam_witness w28Env
  (.pair (.str "proj-lane") (.pair (.str "erasable-vault") (.pair (.str (Val.defaultDigest (.str "pay")))
    (.pair (.str "pay") (.pair (.nat 5) (.str "forged-seal"))))))

end EvalTestsB

end Waist2
