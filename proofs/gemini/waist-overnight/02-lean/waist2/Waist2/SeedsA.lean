/-
  Waist2/SeedsA.lean
  Constructive executable AST seed programs (built strictly from the 15 core
  tagged-tree nodes + explicit HostHooks — ZERO extra opcodes, ZERO extraEval!)
  for Waist-2 capabilities W2.1, W2.2, W2.3, and W2.4, hardened against ALL
  Wave 1 Side B and blind red-team findings (`W2-1`, `W2-3`, `W2-4`, `W2-5`, `W2-11`):
    - Strict `(lane, (part, slot))`-scoped `eReadScoped` on every lookup (`W2-1`),
    - `w2_1_discover` checks BOTH `reqPrims ⊆ corePrims` AND declared `deps` (`W2-11`),
    - `w2_2_resolve` keys `anc` & `explored` by `(curLane, curPt)` (fixes multi-channel
      diamonds and historical self-pins, `W2-5`),
    - `w2_3_compile` validates string symbols, forbids voucher literals, and supports
      compiling `loop` and `host` forms (`W2-11`),
    - `w2_3_promote_check_mended` strips/rejects `Val.voucher` across the ENTIRE
      bundle `(codeTree, deps, payload)` and validates `privOpt` tags (`W2-3`),
    - `w2_4_quorum_check` & `w2_4_quorum_check_by_principal` read authoritative
      `gov-policy` from `(laneId, "meta")`, enforce strict positive `minInactWindow`,
      default missing activity records to ACTIVE, and parameterize `enforceS73OnFallback`
      explicitly for Sid's Call 4–5 (`W2-4`).

  Pure Lean 4 (no Mathlib, no axioms, no sorry, no native_decide).
-/

import Waist2.AstLib

namespace Waist2

/-! ============================================================================
    W2.1 · Queryable Self-Knowledge Inside the Medium [Forming]
    ============================================================================ -/

/-- W2.1(a) Hardened (`W2-1`, `W2-11`): Tool/Converter/Schema discovery (`X -> Y`)
    over caller's `(lane, part)`-scoped catalog.
    Checks BOTH `reqPrims ⊆ corePrims` AND that every declared dependency `d ∈ deps`
    exists in `("base", "export", ("base-dep", d))`, tagging each match
    `"runnable"`, `"missing-prim"`, or `"missing-dep"`.
    Input: `(lane . (part . (inType . outType)))`.
    Catalog entry: `(tName . (tIn . (tOut . (deps . reqPrims))))`. -/
def w2_1_discover : Expr :=
  .letE "lane" (.fst (.var "input"))
    (.letE "part" (.fst (.snd (.var "input")))
      (.letE "inT" (.fst (.snd (.snd (.var "input"))))
        (.letE "outT" (.snd (.snd (.snd (.var "input"))))
          (.letE "catRes" (eReadScoped (.var "lane") (.var "part") (eTag "catalog" eNil))
            (.ifE (.fst (.var "catRes"))
              (.letE "prims" eCorePrims
                (eRev
                  (.loop (.pair (.snd (.var "catRes")) eNil) "st"
                    (.ifE (.eq (.fst (.var "st")) eNil)
                      (eDone (.snd (.var "st")))
                      (.letE "entry" (.fst (.fst (.var "st")))
                        (.letE "rest" (.snd (.fst (.var "st")))
                          (.letE "acc" (.snd (.var "st"))
                            (.letE "tName" (.fst (.var "entry"))
                              (.letE "tIn" (.fst (.snd (.var "entry")))
                                (.letE "tOut" (.fst (.snd (.snd (.var "entry"))))
                                  (.letE "deps" (.fst (.snd (.snd (.snd (.var "entry")))))
                                    (.letE "reqPrims" (.snd (.snd (.snd (.snd (.var "entry")))))
                                      (.ifE (eAnd (.eq (.var "tIn") (.var "inT"))
                                                  (.eq (.var "tOut") (.var "outT")))
                                        (.letE "status"
                                          (.ifE (eNot (eSubset (.var "reqPrims") (.var "prims")))
                                            (eStr "missing-prim")
                                            (.letE "depsOk"
                                              (.loop (.var "deps") "ds"
                                                (.ifE (.eq (.var "ds") eNil)
                                                  (eDone (eBool true))
                                                  (.letE "dRes" (eReadScoped (eStr "base") (eStr "export") (eTag "base-dep" (.fst (.var "ds"))))
                                                    (.ifE (.fst (.var "dRes"))
                                                      (eCont (.snd (.var "ds")))
                                                      (eDone (eBool false))))))
                                              (.ifE (.var "depsOk") (eStr "runnable") (eStr "missing-dep"))))
                                          (eCont (.pair (.var "rest")
                                                        (.pair (.pair (.var "status") (.var "tName"))
                                                               (.var "acc")))))
                                        (eCont (.pair (.var "rest") (.var "acc"))))))))))))))))
              eNil)))))

/-- W2.1(b): Local slot inspection (`overrides` vs `hides` vs `inherits`),
    strictly scoped to `(lane, "export", ("slot", (pt, key)))`.
    Input: `(lane . (point . key))`. -/
def w2_1_slot_status : Expr :=
  .letE "lane" (.fst (.var "input"))
    (.letE "pt" (.fst (.snd (.var "input")))
      (.letE "key" (.snd (.snd (.var "input")))
        (.letE "res" (eReadScoped (.var "lane") (eStr "export") (eTag "slot" (.pair (.var "pt") (.var "key"))))
          (.ifE (.fst (.var "res"))
            (.letE "tag" (.fst (.snd (.var "res")))
              (.ifE (.eq (.var "tag") (eStr "Value"))
                (eTag "overrides" (.var "key"))
                (.ifE (.eq (.var "tag") (eStr "Hide"))
                  (eTag "hides" (.var "key"))
                  (eTag "inherits" (.var "key")))))
            (eTag "inherits" (.var "key"))))))

/-- W2.1(c): Upstream channel drift detector — reports where visible upstream
    channels have moved ahead of this lane's pins (revealing zero hidden lanes),
    strictly scoped to `(lane, "meta")` and `(upLane, "meta")`.
    Input: `lane`. Reads `(lane, "meta", ("pins", nil))` = list of `(upLane . (chanName . pinnedPt))`. -/
def w2_1_pin_drift : Expr :=
  .letE "pinsRes" (eReadScoped (.var "input") (eStr "meta") (eTag "pins" eNil))
    (.ifE (.fst (.var "pinsRes"))
      (eRev
        (.loop (.pair (.snd (.var "pinsRes")) eNil) "st"
          (.ifE (.eq (.fst (.var "st")) eNil)
            (eDone (.snd (.var "st")))
            (.letE "pin" (.fst (.fst (.var "st")))
              (.letE "rest" (.snd (.fst (.var "st")))
                (.letE "acc" (.snd (.var "st"))
                  (.letE "upLane" (.fst (.var "pin"))
                    (.letE "chName" (.fst (.snd (.var "pin")))
                      (.letE "pinPt" (.snd (.snd (.var "pin")))
                        (.letE "chRes" (eReadScoped (.var "upLane") (eStr "meta") (eTag "channel" (.var "chName")))
                          (.ifE (.fst (.var "chRes"))
                            (.ifE (eLt (.var "pinPt") (.snd (.var "chRes")))
                              (eCont (.pair (.var "rest")
                                            (.pair (eTag "ahead" (.pair (.var "upLane")
                                                                        (.pair (.var "chName")
                                                                               (.pair (.var "pinPt") (.snd (.var "chRes"))))))
                                                   (.var "acc"))))
                              (eCont (.pair (.var "rest") (.var "acc"))))
                            (eCont (.pair (.var "rest") (.var "acc"))))))))))))))
      eNil)

/-- Unified W2.1 Self-Knowledge dispatcher (`"discover" | "slot-status" | "pin-drift"`). -/
def w2_1_self_knowledge : Expr :=
  .letE "kind" (.fst (.var "input"))
    (.letE "input" (.snd (.var "input"))
      (.ifE (.eq (.var "kind") (eStr "discover"))
        w2_1_discover
        (.ifE (.eq (.var "kind") (eStr "slot-status"))
          w2_1_slot_status
          (.ifE (.eq (.var "kind") (eStr "pin-drift"))
            w2_1_pin_drift
            (eTag "err" (eStr "unknown-w21-query"))))))

/-! ============================================================================
    W2.2 · K-Deep Named-Channel Overlays (`:head`/`:stable`), Cycle Diagnostics,
           & 3-State `Value | Hide | Inherit` (`W2-5` Hardened!)
    ============================================================================ -/

/-- Helper AST macro: wrap each `(upLane . upSpec)` in `upListE` with ancestor
    list `ancE` and prepend onto `tailStackE` in exact nearest-first order. -/
private def ePushUpstreams (upListE ancE tailStackE : Expr) : Expr :=
  .letE "_pu_anc" ancE
    (.letE "_pu_rev" (eRev upListE)
      (.loop (.pair (.var "_pu_rev") tailStackE) "_pu_st"
        (.ifE (.eq (.fst (.var "_pu_st")) eNil)
          (eDone (.snd (.var "_pu_st")))
          (.letE "_pu_u" (.fst (.fst (.var "_pu_st")))
            (eCont (.pair (.snd (.fst (.var "_pu_st")))
                          (.pair (.pair (.fst (.var "_pu_u"))
                                        (.pair (.snd (.var "_pu_u")) (.var "_pu_anc")))
                                 (.snd (.var "_pu_st")))))))))

/-- W2.2 Hardened (`W2-1`, `W2-5`): K-deep named-channel (`:head`/`:stable`/pin)
    overlay resolver with `(curLane, curPt)`-keyed `anc` & `explored` sets!
    - Resolves `curSpec` to concrete `curPt` FIRST, then keys cycle detection
      (`anc`) and diamond deduplication (`explored`) by `(curLane, curPt)`.
    - Multi-channel diamonds (`base@1` vs `base@:stable=5`) resolve cleanly without
      dropping values, AND historical self-pins (`laneA@2 -> laneA@1`) resolve
      cleanly without false cycles, while true cycles `(A,1) -> (B,1) -> (A,1)`
      still produce exact cycle diagnostics!
    Input: `(startLane . (startSpec . (key . maxHops)))`
    where `startSpec` is `("chan" . chanName)` or `("pin" . pt)`. -/
def w2_2_resolve : Expr :=
  .letE "startLane" (.fst (.var "input"))
    (.letE "startSpec" (.fst (.snd (.var "input")))
      (.letE "key" (.fst (.snd (.snd (.var "input"))))
        (.letE "maxHops" (.snd (.snd (.snd (.var "input"))))
          (.loop (.pair (.pair (.pair (.var "startLane") (.pair (.var "startSpec") eNil)) eNil)
                        (.pair eNil (.var "maxHops"))) "st"
            (.letE "stack" (.fst (.var "st"))
              (.letE "explored" (.fst (.snd (.var "st")))
                (.letE "hops" (.snd (.snd (.var "st")))
                  (.ifE (.eq (.var "stack") eNil)
                    (eDone (eTag "not-found" eNil))
                    (.ifE (.eq (.var "hops") (eNat 0))
                      (eDone (eTag "hop-limit" (.var "explored")))
                      (.letE "frame" (.fst (.var "stack"))
                        (.letE "restStack" (.snd (.var "stack"))
                          (.letE "curLane" (.fst (.var "frame"))
                            (.letE "curSpec" (.fst (.snd (.var "frame")))
                              (.letE "anc" (.snd (.snd (.var "frame")))
                                (.letE "ptRes"
                                  (.ifE (.eq (.fst (.var "curSpec")) (eStr "pin"))
                                    (.pair (eBool true) (.snd (.var "curSpec")))
                                    (eReadScoped (.var "curLane") (eStr "meta") (eTag "channel" (.snd (.var "curSpec")))))
                                  (.ifE (.fst (.var "ptRes"))
                                    (.letE "curPt" (.snd (.var "ptRes"))
                                      (.letE "nodeKey" (.pair (.var "curLane") (.var "curPt"))
                                        (.ifE (eMem (.var "nodeKey") (.var "anc"))
                                          -- True cycle: exact `(curLane, curPt)` is its own ancestor!
                                          (eDone (eTag "cycle" (.pair (.var "nodeKey") (.var "anc"))))
                                          (.ifE (eMem (.var "nodeKey") (.var "explored"))
                                            -- Same `(curLane, curPt)` already explored as Inherit: skip cleanly
                                            (eCont (.pair (.var "restStack")
                                                          (.pair (.var "explored") (.var "hops"))))
                                            (.letE "slotRes"
                                              (eReadScoped (.var "curLane") (eStr "export")
                                                           (eTag "slot" (.pair (.var "curPt") (.var "key"))))
                                              (.ifE (eAnd (.fst (.var "slotRes"))
                                                          (.eq (.fst (.snd (.var "slotRes"))) (eStr "Value")))
                                                (eDone (eTag "found" (.pair (.snd (.snd (.var "slotRes")))
                                                                            (.var "nodeKey"))))
                                                (.ifE (eAnd (.fst (.var "slotRes"))
                                                            (.eq (.fst (.snd (.var "slotRes"))) (eStr "Hide")))
                                                  (eDone (eTag "hidden" (.var "nodeKey")))
                                                  -- Inherit or absent: push builds-on upstreams nearest-first
                                                  (.letE "upRes"
                                                    (eReadScoped (.var "curLane") (eStr "meta") (eTag "builds-on" (.var "curPt")))
                                                    (.letE "nextStack"
                                                      (.ifE (.fst (.var "upRes"))
                                                        (ePushUpstreams (.snd (.var "upRes"))
                                                                        (.pair (.var "nodeKey") (.var "anc"))
                                                                        (.var "restStack"))
                                                        (.var "restStack"))
                                                      (eCont (.pair (.var "nextStack")
                                                                    (.pair (.pair (.var "nodeKey") (.var "explored"))
                                                                           (.sub (.var "hops") (eNat 1))))))))))))))
                                    -- Hidden/unreadable upstream lane/channel: skip cleanly without leaking!
                                    (eCont (.pair (.var "restStack")
                                                  (.pair (.var "explored")
                                                         (.sub (.var "hops") (eNat 1)))))))))))))))))))))

/-! ============================================================================
    W2.3 · `:base` Clojure-to-Tree Compiler & Digest-Named Bundles +
           Whole-Bundle Voucher-Stripping Promotion Check (`W2-3`, `W2-11` Hardened!)
    ============================================================================ -/

/-- W2.3(a) Hardened (`W2-11`): Constructive `:base` Clojure-like S-Expr to
    15-node tagged-tree compiler written purely in the 15-node AST!
    Compiles ALL 15 core nodes (`quote`, `sym`, `let`, `if`, `pair`, `fst`, `snd`,
    `tag`, `=`, `<=`, `+`, `-`, `/`, `loop`, `host`) PLUS Clojure sugar (`not`,
    `and`, `gt`), while validating string identifiers (never emitting undecodable
    `("var", 42)`!), forbidding `Val.voucher` literals in `quote`, and validating
    `host` hook names against the 5 known Waist-1 hooks! -/
def w2_3_compile : Expr :=
  .loop (.pair (.pair (eTag "c" (.var "input")) eNil) eNil) "st"
    (.letE "work" (.fst (.var "st"))
      (.letE "out" (.snd (.var "st"))
        (.ifE (.eq (.var "work") eNil)
          (eDone (.fst (.var "out")))
          (.letE "fr" (.fst (.var "work"))
            (.letE "wRest" (.snd (.var "work"))
              (.letE "fk" (.fst (.var "fr"))
                (.letE "fp" (.snd (.var "fr"))
                  (.ifE (.eq (.var "fk") (eStr "c"))
                    (.letE "op" (.fst (.var "fp"))
                      (.letE "args" (.snd (.var "fp"))
                        (.ifE (.eq (.var "op") (eStr "quote"))
                          (.ifE (.eq (.tagOf (.var "args")) (eStr "voucher"))
                            (eDone (eTag "compile-err" (eStr "voucher-literal-forbidden")))
                            (eCont (.pair (.var "wRest") (.pair (eTag "lit" (.var "args")) (.var "out")))))
                        (.ifE (.eq (.var "op") (eStr "sym"))
                          (.ifE (.eq (.tagOf (.var "args")) (eStr "str"))
                            (eCont (.pair (.var "wRest") (.pair (eTag "var" (.var "args")) (.var "out"))))
                            (eDone (eTag "compile-err" (eStr "sym-expected-str"))))
                        (.ifE (.eq (.var "op") (eStr "+"))
                          (eCont (.pair (.pair (eTag "c" (.fst (.var "args")))
                                        (.pair (eTag "c" (.snd (.var "args")))
                                        (.pair (eTag "b2" (eStr "add")) (.var "wRest")))) (.var "out")))
                        (.ifE (.eq (.var "op") (eStr "-"))
                          (eCont (.pair (.pair (eTag "c" (.fst (.var "args")))
                                        (.pair (eTag "c" (.snd (.var "args")))
                                        (.pair (eTag "b2" (eStr "sub")) (.var "wRest")))) (.var "out")))
                        (.ifE (.eq (.var "op") (eStr "/"))
                          (eCont (.pair (.pair (eTag "c" (.fst (.var "args")))
                                        (.pair (eTag "c" (.snd (.var "args")))
                                        (.pair (eTag "b2" (eStr "div")) (.var "wRest")))) (.var "out")))
                        (.ifE (.eq (.var "op") (eStr "<="))
                          (eCont (.pair (.pair (eTag "c" (.fst (.var "args")))
                                        (.pair (eTag "c" (.snd (.var "args")))
                                        (.pair (eTag "b2" (eStr "le")) (.var "wRest")))) (.var "out")))
                        (.ifE (.eq (.var "op") (eStr "="))
                          (eCont (.pair (.pair (eTag "c" (.fst (.var "args")))
                                        (.pair (eTag "c" (.snd (.var "args")))
                                        (.pair (eTag "b2" (eStr "eq")) (.var "wRest")))) (.var "out")))
                        (.ifE (.eq (.var "op") (eStr "pair"))
                          (eCont (.pair (.pair (eTag "c" (.fst (.var "args")))
                                        (.pair (eTag "c" (.snd (.var "args")))
                                        (.pair (eTag "b2" (eStr "pair")) (.var "wRest")))) (.var "out")))
                        (.ifE (.eq (.var "op") (eStr "fst"))
                          (eCont (.pair (.pair (eTag "c" (.var "args"))
                                        (.pair (eTag "b1" (eStr "fst")) (.var "wRest"))) (.var "out")))
                        (.ifE (.eq (.var "op") (eStr "snd"))
                          (eCont (.pair (.pair (eTag "c" (.var "args"))
                                        (.pair (eTag "b1" (eStr "snd")) (.var "wRest"))) (.var "out")))
                        (.ifE (.eq (.var "op") (eStr "tag"))
                          (eCont (.pair (.pair (eTag "c" (.var "args"))
                                        (.pair (eTag "b1" (eStr "tagOf")) (.var "wRest"))) (.var "out")))
                        (.ifE (.eq (.var "op") (eStr "not"))
                          (eCont (.pair (.pair (eTag "c" (.var "args"))
                                        (.pair (eTag "notF" eNil) (.var "wRest"))) (.var "out")))
                        (.ifE (.eq (.var "op") (eStr "and"))
                          (eCont (.pair (.pair (eTag "c" (.fst (.var "args")))
                                        (.pair (eTag "c" (.snd (.var "args")))
                                        (.pair (eTag "andF" eNil) (.var "wRest")))) (.var "out")))
                        (.ifE (.eq (.var "op") (eStr "gt"))
                          (eCont (.pair (.pair (eTag "c" (.fst (.var "args")))
                                        (.pair (eTag "c" (.snd (.var "args")))
                                        (.pair (eTag "gtF" eNil) (.var "wRest")))) (.var "out")))
                        (.ifE (.eq (.var "op") (eStr "if"))
                          (eCont (.pair (.pair (eTag "c" (.fst (.var "args")))
                                        (.pair (eTag "c" (.fst (.snd (.var "args"))))
                                        (.pair (eTag "c" (.snd (.snd (.var "args"))))
                                        (.pair (eTag "ifF" eNil) (.var "wRest"))))) (.var "out")))
                        (.ifE (.eq (.var "op") (eStr "let"))
                          (.ifE (.eq (.tagOf (.fst (.var "args"))) (eStr "str"))
                            (eCont (.pair (.pair (eTag "c" (.fst (.snd (.var "args"))))
                                          (.pair (eTag "c" (.snd (.snd (.var "args"))))
                                          (.pair (eTag "letF" (.fst (.var "args"))) (.var "wRest")))) (.var "out")))
                            (eDone (eTag "compile-err" (eStr "let-var-expected-str"))))
                        (.ifE (.eq (.var "op") (eStr "loop"))
                          -- ("loop", (init, (sv, step)))
                          (.ifE (.eq (.tagOf (.fst (.snd (.var "args")))) (eStr "str"))
                            (eCont (.pair (.pair (eTag "c" (.fst (.var "args")))
                                          (.pair (eTag "c" (.snd (.snd (.var "args"))))
                                          (.pair (eTag "loopF" (.fst (.snd (.var "args")))) (.var "wRest")))) (.var "out")))
                            (eDone (eTag "compile-err" (eStr "loop-var-expected-str"))))
                        (.ifE (.eq (.var "op") (eStr "host"))
                          -- ("host", (hookName, arg))
                          (.letE "hName" (.fst (.var "args"))
                            (.ifE (eOr (.eq (.var "hName") (eStr "read-slice"))
                                  (eOr (.eq (.var "hName") (eStr "core-primitives"))
                                  (eOr (.eq (.var "hName") (eStr "digest"))
                                  (eOr (.eq (.var "hName") (eStr "verify-seal"))
                                       (.eq (.var "hName") (eStr "inspect-voucher"))))))
                              (eCont (.pair (.pair (eTag "c" (.snd (.var "args")))
                                            (.pair (eTag "hostF" (.var "hName")) (.var "wRest"))) (.var "out")))
                              (eDone (eTag "compile-err" (eStr "unknown-host-hook")))))
                          (eDone (eTag "compile-err" (.var "op")))))))))))))))))))))))
                  -- Reduction frames assembling compiled AST nodes from `out` stack
                  (.ifE (.eq (.var "fk") (eStr "b1"))
                    (eCont (.pair (.var "wRest")
                                  (.pair (.pair (.var "fp") (.fst (.var "out"))) (.snd (.var "out")))))
                  (.ifE (.eq (.var "fk") (eStr "b2"))
                    (eCont (.pair (.var "wRest")
                                  (.pair (.pair (.var "fp") (.pair (.fst (.snd (.var "out"))) (.fst (.var "out"))))
                                         (.snd (.snd (.var "out"))))))
                  (.ifE (.eq (.var "fk") (eStr "notF"))
                    (eCont (.pair (.var "wRest")
                                  (.pair (eTag "ifE" (.pair (.fst (.var "out"))
                                                            (.pair (eTag "lit" (eBool false))
                                                                   (eTag "lit" (eBool true)))))
                                         (.snd (.var "out")))))
                  (.ifE (.eq (.var "fk") (eStr "andF"))
                    (eCont (.pair (.var "wRest")
                                  (.pair (eTag "ifE" (.pair (.fst (.snd (.var "out")))
                                                            (.pair (.fst (.var "out"))
                                                                   (eTag "lit" (eBool false)))))
                                         (.snd (.snd (.var "out"))))))
                  (.ifE (.eq (.var "fk") (eStr "gtF"))
                    (eCont (.pair (.var "wRest")
                                  (.pair (eTag "ifE" (.pair (eTag "le" (.pair (.fst (.snd (.var "out"))) (.fst (.var "out"))))
                                                            (.pair (eTag "lit" (eBool false))
                                                                   (eTag "lit" (eBool true)))))
                                         (.snd (.snd (.var "out"))))))
                  (.ifE (.eq (.var "fk") (eStr "ifF"))
                    (eCont (.pair (.var "wRest")
                                  (.pair (eTag "ifE" (.pair (.fst (.snd (.snd (.var "out"))))
                                                            (.pair (.fst (.snd (.var "out")))
                                                                   (.fst (.var "out")))))
                                         (.snd (.snd (.snd (.var "out")))))))
                  (.ifE (.eq (.var "fk") (eStr "letF"))
                    (eCont (.pair (.var "wRest")
                                  (.pair (eTag "letE" (.pair (.var "fp")
                                                             (.pair (.fst (.snd (.var "out")))
                                                                    (.fst (.var "out")))))
                                         (.snd (.snd (.var "out"))))))
                  (.ifE (.eq (.var "fk") (eStr "loopF"))
                    (eCont (.pair (.var "wRest")
                                  (.pair (eTag "loop" (.pair (.fst (.snd (.var "out")))
                                                             (.pair (.var "fp") (.fst (.var "out")))))
                                         (.snd (.snd (.var "out"))))))
                    -- hostF: fp = hookName, out = [argAst, ...]
                    (eCont (.pair (.var "wRest")
                                  (.pair (eTag "host" (.pair (.var "fp") (.fst (.var "out"))))
                                         (.snd (.var "out")))))))))))))))))))))

/-- W2.3(b): Pure recursive tree-walker that strips EVERY `Val.voucher`
    anywhere inside an arbitrarily nested `Val` (replacing it with `Val.nil`),
    built purely from `loop`, `tagOf`, `pair`, `fst`, `snd`, `eq`, `ifE`.
    Input: arbitrary `Val`. Output: voucher-free `Val` equal to `Val.stripVouchersSpec input`. -/
def w2_3_strip_vouchers_expr (vE : Expr) : Expr :=
  .loop (.pair (.pair (eTag "v" vE) eNil) eNil) "_sv_st"
    (.letE "_sv_w" (.fst (.var "_sv_st"))
      (.letE "_sv_r" (.snd (.var "_sv_st"))
        (.ifE (.eq (.var "_sv_w") eNil)
          (eDone (.fst (.var "_sv_r")))
          (.letE "_sv_fr" (.fst (.var "_sv_w"))
            (.letE "_sv_wr" (.snd (.var "_sv_w"))
              (.ifE (.eq (.fst (.var "_sv_fr")) (eStr "v"))
                (.letE "_sv_x" (.snd (.var "_sv_fr"))
                  (.ifE (.eq (.tagOf (.var "_sv_x")) (eStr "voucher"))
                    (eCont (.pair (.var "_sv_wr") (.pair eNil (.var "_sv_r"))))
                    (.ifE (.eq (.tagOf (.var "_sv_x")) (eStr "pair"))
                      (eCont (.pair (.pair (eTag "v" (.fst (.var "_sv_x")))
                                    (.pair (eTag "v" (.snd (.var "_sv_x")))
                                    (.pair (eTag "p" eNil) (.var "_sv_wr"))))
                                    (.var "_sv_r")))
                      (eCont (.pair (.var "_sv_wr") (.pair (.var "_sv_x") (.var "_sv_r")))))))
                -- "p" frame: pop right, pop left, push (left . right)
                (eCont (.pair (.var "_sv_wr")
                              (.pair (.pair (.fst (.snd (.var "_sv_r"))) (.fst (.var "_sv_r")))
                                     (.snd (.snd (.var "_sv_r"))))))))))))

def w2_3_strip_vouchers : Expr :=
  w2_3_strip_vouchers_expr (.var "input")

/-- W2.3(c) Legacy Promotion Check (retained for `F-W2.3b` drift contrast theorem;
    scoped to `(draftLane, "draft")` and `("base", "export")`). -/
def w2_3_promote_check : Expr :=
  .letE "draftLane" (.fst (.var "input"))
    (.letE "bundleId" (.fst (.snd (.var "input")))
      (.letE "expDigest" (.fst (.snd (.snd (.var "input"))))
        (.letE "reqSaltClear" (.fst (.snd (.snd (.snd (.var "input")))))
          (.letE "stripMode" (.snd (.snd (.snd (.snd (.var "input")))))
            (.letE "bRes" (eReadScoped (.var "draftLane") (eStr "draft") (eTag "bundle" (.var "bundleId")))
              (.ifE (eNot (.fst (.var "bRes")))
                (eTag "refused" (eStr "bundle-not-visible"))
                (.letE "bundle" (.snd (.var "bRes"))
                  (.ifE (eNot (.eq (eDigest (.var "bundle")) (.var "expDigest")))
                    (eTag "refused" (eStr "digest-mismatch"))
                    (.letE "codeTree" (.fst (.var "bundle"))
                      (.letE "deps" (.fst (.snd (.var "bundle")))
                        (.letE "salt" (.fst (.snd (.snd (.var "bundle"))))
                          (.letE "payload" (.snd (.snd (.snd (.var "bundle"))))
                            (.ifE (eAnd (.var "reqSaltClear") (eNot (.eq (.var "salt") (eStr ""))))
                              (eTag "refused" (eStr "private-salt-not-cleared"))
                              (.letE "depCheck"
                                (.loop (.var "deps") "ds"
                                  (.ifE (.eq (.var "ds") eNil)
                                    (eDone (eTag "ok" eNil))
                                    (.letE "d" (.fst (.var "ds"))
                                      (.letE "dRes" (eReadScoped (eStr "base") (eStr "export") (eTag "base-dep" (.var "d")))
                                        (.ifE (.fst (.var "dRes"))
                                          (eCont (.snd (.var "ds")))
                                          (eDone (eTag "missing" (.var "d"))))))))
                                (.ifE (eNot (.eq (.fst (.var "depCheck")) (eStr "ok")))
                                  (eTag "refused" (eTag "missing-dep" (.snd (.var "depCheck"))))
                                  (.letE "cleanPayload" (w2_3_strip_vouchers_expr (.var "payload"))
                                    (.ifE (eAnd (eNot (.var "stripMode"))
                                                (eNot (.eq (.var "cleanPayload") (.var "payload"))))
                                      (eTag "refused" (eStr "voucher-smuggled"))
                                      (eTag "ok" (.pair (.var "expDigest")
                                                        (.pair (.var "codeTree")
                                                               (.pair (.var "deps") (.var "cleanPayload"))))))))))))))))))))))

/-- W2.3(d) HARDENED (`F-W2.3b` + `W2-3` Whole-Bundle Voucher-Free Promotion):
    - Strips/checks `Val.voucher` across the ENTIRE salt-free public bundle
      `rawPub = (codeTree . (deps . payload))` — closing `codeTree` & `deps`
      voucher smuggling even in strict `stripMode = false`!
    - Canonical public digest `D_pub = digest(pubBundle)` (salt-free &
      whole-bundle voucher-free, ZERO drift!).
    - Validates `privOpt` tag strictly (`"none"` or `"some"`), verifying
      `digest((salt . pubDig)) == expPriv` when `"some"` without mutating `D_pub`!
    Input: `(draftLane . (bundleId . (expPubDigest . (privCommitOpt . stripMode))))`
    Stored at `(draftLane, "draft", ("bundle", bundleId))`:
      `(codeTree . (depsList . (saltStr . payload)))`. -/
def w2_3_promote_check_mended : Expr :=
  .letE "draftLane" (.fst (.var "input"))
    (.letE "bundleId" (.fst (.snd (.var "input")))
      (.letE "expPubDig" (.fst (.snd (.snd (.var "input"))))
        (.letE "privOpt" (.fst (.snd (.snd (.snd (.var "input")))))
          (.letE "stripMode" (.snd (.snd (.snd (.snd (.var "input")))))
            (.letE "bRes" (eReadScoped (.var "draftLane") (eStr "draft") (eTag "bundle" (.var "bundleId")))
              (.ifE (eNot (.fst (.var "bRes")))
                (eTag "refused" (eStr "bundle-not-visible"))
                (.letE "bundle" (.snd (.var "bRes"))
                  (.letE "codeTree" (.fst (.var "bundle"))
                    (.letE "deps" (.fst (.snd (.var "bundle")))
                      (.letE "salt" (.fst (.snd (.snd (.var "bundle"))))
                        (.letE "payload" (.snd (.snd (.snd (.var "bundle"))))
                          -- Step 1: Strip vouchers across the ENTIRE `(codeTree, deps, payload)` bundle!
                          (.letE "rawPub" (.pair (.var "codeTree") (.pair (.var "deps") (.var "payload")))
                            (.letE "pubBundle" (w2_3_strip_vouchers_expr (.var "rawPub"))
                              (.ifE (eAnd (eNot (.var "stripMode"))
                                          (eNot (.eq (.var "pubBundle") (.var "rawPub"))))
                                (eTag "refused" (eStr "voucher-smuggled"))
                                -- Step 2: Canonical salt-free, whole-bundle-voucher-free digest check
                                (.letE "pubDig" (eDigest (.var "pubBundle"))
                                  (.ifE (eNot (.eq (.var "pubDig") (.var "expPubDig")))
                                    (eTag "refused" (eStr "pub-digest-mismatch"))
                                    -- Step 3: Strict `privOpt` tag check + optional salted envelope commitment
                                    (.letE "pTag" (.fst (.var "privOpt"))
                                      (.ifE (eNot (eOr (.eq (.var "pTag") (eStr "none"))
                                                       (.eq (.var "pTag") (eStr "some"))))
                                        (eTag "refused" (eStr "invalid-priv-opt"))
                                        (.ifE (eAnd (.eq (.var "pTag") (eStr "some"))
                                                    (eNot (.eq (eDigest (.pair (.var "salt") (.var "pubDig")))
                                                               (.snd (.var "privOpt")))))
                                          (eTag "refused" (eStr "priv-commit-mismatch"))
                                          -- Step 4: Transitive dependency re-anchoring in `:base`
                                          (.letE "depCheck"
                                            (.loop (.var "deps") "ds"
                                              (.ifE (.eq (.var "ds") eNil)
                                                (eDone (eTag "ok" eNil))
                                                (.letE "d" (.fst (.var "ds"))
                                                  (.letE "dRes" (eReadScoped (eStr "base") (eStr "export") (eTag "base-dep" (.var "d")))
                                                    (.ifE (.fst (.var "dRes"))
                                                      (eCont (.snd (.var "ds")))
                                                      (eDone (eTag "missing" (.var "d"))))))))
                                            (.ifE (eNot (.eq (.fst (.var "depCheck")) (eStr "ok")))
                                              (eTag "refused" (eTag "missing-dep" (.snd (.var "depCheck"))))
                                              (eTag "ok" (.pair (.var "pubDig") (.var "pubBundle"))))))))))))))))))))))))

/-! ============================================================================
    W2.4 · `:base` Sign-In Verifiers Separated from Self-Owned Personal Keys +
           `2k > n` Majority Intersecting Governance (`W2-1`, `W2-4` Hardened!)
    ============================================================================ -/

/-- W2.4(a) Hardened (`W2-1`): Sign-in claim check using strict scoped lookups:
      - `("base", "export", ("base-verifier", vDig))`
      - `(person, "meta", ("used-req", reqId))`
      - `(person, "meta", ("trusted-creds", nil))`
    Input: `(personLane . (claim . sealTag))`
    where `claim = (D . (Y . (Z . (K . reqId))))`. -/
def w2_4_signin_check : Expr :=
  .letE "person" (.fst (.var "input"))
    (.letE "claim" (.fst (.snd (.var "input")))
      (.letE "sealTag" (.snd (.snd (.var "input")))
        (.ifE (eNot (eVerifySeal (eTag "auth-claim" (.var "claim")) (.var "sealTag")))
          (eTag "refused" (eStr "unsealed-claim"))
          (.letE "vDig" (.fst (.var "claim"))
            (.letE "issuer" (.fst (.snd (.var "claim")))
              (.letE "subj" (.fst (.snd (.snd (.var "claim"))))
                (.letE "ephemK" (.fst (.snd (.snd (.snd (.var "claim")))))
                  (.letE "reqId" (.snd (.snd (.snd (.snd (.var "claim")))))
                    (.letE "vRes" (eReadScoped (eStr "base") (eStr "export") (eTag "base-verifier" (.var "vDig")))
                      (.ifE (eNot (eAnd (.fst (.var "vRes")) (.eq (.snd (.var "vRes")) (eBool true))))
                        (eTag "refused" (eStr "verifier-inactive"))
                        (.letE "uRes" (eReadScoped (.var "person") (eStr "meta") (eTag "used-req" (.var "reqId")))
                          (.ifE (.fst (.var "uRes"))
                            (eTag "refused" (eStr "replayed-req-id"))
                            (.letE "tRes" (eReadScoped (.var "person") (eStr "meta") (eTag "trusted-creds" eNil))
                              (.ifE (eNot (.fst (.var "tRes")))
                                (eTag "refused" (eStr "no-trusted-creds"))
                                (.ifE (eMem (.pair (.var "vDig") (.pair (.var "issuer") (.var "subj")))
                                            (.snd (.var "tRes")))
                                  (eTag "ok" (.pair (.var "person") (.var "ephemK")))
                                  (eTag "refused" (eStr "untrusted-cred")))))))))))))))))

/-- W2.4(b) HARDENED (`W2-1`, `W2-4`): `2k > n` Majority Intersecting Quorum +
    Authoritative Lane Governance Policy (NO caller-supplied `isBase`,
    `allowSoleClose`, or `inactWindow`!).
    Input: `(laneId . (owners . (approvers . (newOwners . (nowTick . nowSeal)))))`.
    Reads authoritative policy at `(laneId, "meta", ("gov-policy", nil))`:
      `(isBase . (allowSoleClose . (enableFallback . (inactWindow . (minInactWindow . enforceS73OnFallback)))))`.
    - Enforces strict positive floor `0 < inactWindow ∧ minInactWindow ≤ inactWindow`.
    - Missing `owner-last-active` defaults to ACTIVE (never silently drops an owner!).
    - An owner `o` is dropped ONLY when `lastAct + inactWindow < nowTick` under an
      operator-sealed clock!
    - When `enableFallback = false` OR `enforceS73OnFallback = true`, Floor `S73`
      is enforced unconditionally against the ORIGINAL `nOrig > 1` owner count
      (preventing 1-of-5 unilateral coups & closures!).
    - Parameterizes `enforceS73OnFallback : Bool` so Sid's Call 4–5 tradeoff
      (`S73` vs Call-5 last-survivor recovery) stays explicit, not hardcoded! -/
def w2_4_quorum_check : Expr :=
  .letE "laneId" (.fst (.var "input"))
    (.letE "owners" (.fst (.snd (.var "input")))
      (.letE "approvers" (.fst (.snd (.snd (.var "input"))))
        (.letE "newOwners" (.fst (.snd (.snd (.snd (.var "input")))))
          (.letE "nowTick" (.fst (.snd (.snd (.snd (.snd (.var "input"))))))
            (.letE "nowSeal" (.snd (.snd (.snd (.snd (.snd (.var "input"))))))
              (.letE "polRes" (eReadScoped (.var "laneId") (eStr "meta") (eTag "gov-policy" eNil))
                (.ifE (eNot (.fst (.var "polRes")))
                  (eTag "refused" (eStr "missing-gov-policy"))
                  (.letE "pol" (.snd (.var "polRes"))
                    (.letE "isBase" (.fst (.var "pol"))
                      (.letE "allowSoleClose" (.fst (.snd (.var "pol")))
                        (.letE "enableFb" (.fst (.snd (.snd (.var "pol"))))
                          (.letE "inactWin" (.fst (.snd (.snd (.snd (.var "pol")))))
                            (.letE "minWin" (.fst (.snd (.snd (.snd (.snd (.var "pol"))))))
                              (.letE "enforceS73" (.snd (.snd (.snd (.snd (.snd (.var "pol"))))))
                                (.letE "uniqOwners" (eDedup (.var "owners"))
                                  (.letE "nOrig" (eLen (.var "uniqOwners"))
                                    -- Validate fallback preconditions BEFORE filtering!
                                    (.ifE (eAnd (.var "enableFb")
                                                (eNot (eVerifySeal (eTag "clock" (.var "nowTick")) (.var "nowSeal"))))
                                      (eTag "refused" (eStr "unsealed-clock"))
                                      (.ifE (eAnd (.var "enableFb")
                                                  (eNot (eAnd (eGt (.var "inactWin") (eNat 0))
                                                              (.le (.var "minWin") (.var "inactWin")))))
                                        (eTag "refused" (eStr "invalid-inact-window"))
                                        (.letE "effOwners"
                                          (.ifE (.var "enableFb")
                                            (.letE "active"
                                              (eRev
                                                (.loop (.pair (.var "uniqOwners") eNil) "ast"
                                                  (.ifE (.eq (.fst (.var "ast")) eNil)
                                                    (eDone (.snd (.var "ast")))
                                                    (.letE "o" (.fst (.fst (.var "ast")))
                                                      (.letE "tl" (.snd (.fst (.var "ast")))
                                                        (.letE "acc" (.snd (.var "ast"))
                                                          (.letE "laRes" (eReadScoped (.var "laneId") (eStr "meta") (eTag "owner-last-active" (.var "o")))
                                                            -- Drop ONLY if activity record exists AND `lastAct + inactWin < nowTick`!
                                                            (.ifE (eAnd (.fst (.var "laRes"))
                                                                        (eLt (.add (.snd (.var "laRes")) (.var "inactWin")) (.var "nowTick")))
                                                              (eCont (.pair (.var "tl") (.var "acc")))
                                                              (eCont (.pair (.var "tl") (.pair (.var "o") (.var "acc"))))))))))))
                                              (.ifE (.eq (.var "active") eNil) (.var "uniqOwners") (.var "active")))
                                            (.var "uniqOwners"))
                                          (.letE "n" (eLen (.var "effOwners"))
                                            (.letE "k" (eCountUniqueIn (.var "approvers") (.var "effOwners"))
                                              (.letE "m" (eLen (eDedup (.var "newOwners")))
                                                (.letE "s73Block"
                                                  (eOr (eAnd (eOr (eNot (.var "enableFb")) (.var "enforceS73"))
                                                             (eAnd (eGt (.var "nOrig") (eNat 1)) (.le (.var "k") (eNat 1))))
                                                       (eAnd (eGt (.var "n") (eNat 1)) (.le (.var "k") (eNat 1))))
                                                  (.ifE (.eq (.var "m") (eNat 0))
                                                    (.ifE (.var "isBase")
                                                      (eTag "refused" (eStr "cannot-close-base"))
                                                      (.ifE (eNot (.var "allowSoleClose"))
                                                        (eTag "refused" (eStr "zero-owners-forbidden"))
                                                        (.ifE (.var "s73Block")
                                                          (eTag "refused" (eStr "single-owner-cannot-close"))
                                                          (.ifE (eGt (.add (.var "k") (.var "k")) (.var "n"))
                                                            (eTag "taken" (.pair (.var "k") (.var "n")))
                                                            (eTag "refused" (eStr "quorum-not-met"))))))
                                                    (.ifE (.var "s73Block")
                                                      (eTag "refused" (eStr "single-owner-cannot-override-multi"))
                                                      (.ifE (eGt (.add (.var "k") (.var "k")) (.var "n"))
                                                        (eTag "taken" (.pair (.var "k") (.var "n")))
                                                        (eTag "refused" (eStr "quorum-not-met"))))))))))))))))))))))))))))

/-- Helper AST macro: map `snd` over a list of `(permUuid . principalId)` pairs
    so quorum counts distinct PRINCIPALS rather than Sybil permission UUIDs! -/
def eMapSnd (xsE : Expr) : Expr :=
  eRev
    (.loop (.pair xsE eNil) "_ms_st"
      (.ifE (.eq (.fst (.var "_ms_st")) eNil)
        (eDone (.snd (.var "_ms_st")))
        (eCont (.pair (.snd (.fst (.var "_ms_st")))
                      (.pair (.snd (.fst (.fst (.var "_ms_st")))) (.snd (.var "_ms_st")))))))

/-- W2.4(c) HARDENED (`W2-4` + Sybil UUID protection): Principal-projected `2k > n`
    quorum check! Accepts `(laneId . (ownersPairs . (approversPairs . (newOwnersPairs . (nowTick . nowSeal)))))`,
    projects `(permUuid . principalId)` to canonical `principalId` (`.snd`) BEFORE
    deduplication, and delegates to hardened `w2_4_quorum_check`! -/
def w2_4_quorum_check_by_principal : Expr :=
  .letE "laneId" (.fst (.var "input"))
    (.letE "ownersP" (eMapSnd (.fst (.snd (.var "input"))))
      (.letE "approversP" (eMapSnd (.fst (.snd (.snd (.var "input")))))
        (.letE "newOwnersP" (eMapSnd (.fst (.snd (.snd (.snd (.var "input"))))))
          (.letE "clockTail" (.snd (.snd (.snd (.snd (.var "input")))))
            (.letE "input" (.pair (.var "laneId")
                                  (.pair (.var "ownersP")
                                         (.pair (.var "approversP")
                                                (.pair (.var "newOwnersP") (.var "clockTail")))))
              w2_4_quorum_check)))))

/-! ============================================================================
    `#eval` Verification Tests for W2.1–W2.4 (Happy Paths & Red-Team Scenarios)
    ============================================================================ -/

section EvalTestsA

private def runSeed (prog : Expr) (env : EvalEnv) (input : Val)
    (fuel : Nat := 100000) (bytes : Nat := 100000) : EvalResult :=
  eval fuel bytes env [("input", input)] prog

-- W2.1 Test Environment (strictly `(lane, (part, slot))`-scoped!)
private def w21Catalog : Val :=
  Val.ofList [
    .pair (.str "pdf-to-md") (.pair (.str "pdf") (.pair (.str "md") (.pair (Val.ofStrList ["lib-pdf"]) (Val.ofStrList ["read-slice", "digest"])))),
    .pair (.str "pdf-ocr-gpu") (.pair (.str "pdf") (.pair (.str "md") (.pair .nil (Val.ofStrList ["gpu-tensor-op"])))),
    .pair (.str "pdf-broken-dep") (.pair (.str "pdf") (.pair (.str "md") (.pair (Val.ofStrList ["nonexistent-lib"]) (Val.ofStrList ["read-slice"])))),
    .pair (.str "csv-to-tbl") (.pair (.str "csv") (.pair (.str "tbl") (.pair .nil (Val.ofStrList ["read-slice"]))))
  ]

private def w21Env : EvalEnv :=
  EvalEnv.fromAssoc [
    (Val.scopedKey "base" "export" (Val.tagged "catalog" .nil), w21Catalog),
    (Val.scopedKey "base" "export" (Val.tagged "base-dep" (.str "lib-pdf")), .bool true),
    (Val.scopedKey "sid" "export" (Val.tagged "slot" (.pair (.nat 5) (.str "theme"))), Val.tagged "Value" (.str "dark")),
    (Val.scopedKey "sid" "export" (Val.tagged "slot" (.pair (.nat 5) (.str "telemetry"))), Val.tagged "Hide" .nil),
    (Val.scopedKey "sid" "meta" (Val.tagged "pins" .nil), Val.ofList [
      .pair (.str "base") (.pair (.str ":stable") (.nat 3)),
      .pair (.str "secret-group") (.pair (.str ":head") (.nat 1))
    ]),
    (Val.scopedKey "base" "meta" (Val.tagged "channel" (.str ":stable")), .nat 7)
  ] (corePrims := ["read-slice", "core-primitives", "digest", "verify-seal", "inspect-voucher"])

-- W2.1(a): runnable, missing-prim, AND missing-dep (`W2-11` fixed!)
#eval runSeed w2_1_discover w21Env (.pair (.str "base") (.pair (.str "export") (.pair (.str "pdf") (.str "md"))))
-- W2.1(b): Hide detection
#eval runSeed w2_1_slot_status w21Env (.pair (.str "sid") (.pair (.nat 5) (.str "telemetry")))
-- W2.1(c): Pin drift (hidden secret-group never leaked)
#eval runSeed w2_1_pin_drift w21Env (.str "sid")

-- W2.2 Test Environment (including multi-channel diamond & historical self-pin, `W2-5`!)
private def w22Env : EvalEnv :=
  EvalEnv.fromAssoc [
    (Val.scopedKey "sid" "meta" (Val.tagged "channel" (.str ":head")), .nat 1),
    (Val.scopedKey "sid" "meta" (Val.tagged "builds-on" (.nat 1)), Val.ofList [
      .pair (.str "teamA") (Val.tagged "pin" (.nat 1)),
      .pair (.str "teamB") (Val.tagged "pin" (.nat 1))
    ]),
    (Val.scopedKey "teamA" "meta" (Val.tagged "builds-on" (.nat 1)), Val.ofList [
      .pair (.str "base") (Val.tagged "pin" (.nat 1))
    ]),
    (Val.scopedKey "teamB" "meta" (Val.tagged "builds-on" (.nat 1)), Val.ofList [
      .pair (.str "base") (Val.tagged "chan" (.str ":stable"))
    ]),
    (Val.scopedKey "base" "meta" (Val.tagged "channel" (.str ":stable")), .nat 5),
    (Val.scopedKey "base" "meta" (Val.tagged "channel" (.str ":head")), .nat 9),
    (Val.scopedKey "base" "export" (Val.tagged "slot" (.pair (.nat 5) (.str "new-tool"))), Val.tagged "Value" (.str "v5")),
    (Val.scopedKey "base" "export" (Val.tagged "slot" (.pair (.nat 9) (.str "new-tool"))), Val.tagged "Value" (.str "bleeding-head")),
    -- Historical self-pin: laneA@2 -> laneA@1 (acyclic!)
    (Val.scopedKey "laneA" "meta" (Val.tagged "builds-on" (.nat 2)), Val.ofList [
      .pair (.str "laneA") (Val.tagged "pin" (.nat 1))
    ]),
    (Val.scopedKey "laneA" "export" (Val.tagged "slot" (.pair (.nat 1) (.str "k"))), Val.tagged "Value" (.str "v1")),
    -- True cycle: cycA@1 -> cycB@1 -> cycA@1
    (Val.scopedKey "cycA" "meta" (Val.tagged "builds-on" (.nat 1)), Val.ofList [.pair (.str "cycB") (Val.tagged "pin" (.nat 1))]),
    (Val.scopedKey "cycB" "meta" (Val.tagged "builds-on" (.nat 1)), Val.ofList [.pair (.str "cycA") (Val.tagged "pin" (.nat 1))])
  ]

-- Multi-channel diamond now resolves `("found", ("v5", ("base", 5)))` (`W2-5` fixed!)
#eval runSeed w2_2_resolve w22Env (.pair (.str "sid") (.pair (Val.tagged "chan" (.str ":head")) (.pair (.str "new-tool") (.nat 10))))
-- Historical self-pin `laneA@2 -> laneA@1` now resolves `("found", ("v1", ("laneA", 1)))` (`W2-5` fixed!)
#eval runSeed w2_2_resolve w22Env (.pair (.str "laneA") (.pair (Val.tagged "pin" (.nat 2)) (.pair (.str "k") (.nat 10))))
-- True cycle still caught cleanly!
#eval runSeed w2_2_resolve w22Env (.pair (.str "cycA") (.pair (Val.tagged "pin" (.nat 1)) (.pair (.str "k") (.nat 10))))

-- W2.3(a): Compile sugar `(gt (+ 3 4) 5)` AND reject bad `("sym", 42)` (`W2-11` fixed!)
#eval runSeed w2_3_compile (EvalEnv.fromAssoc [])
  (Val.tagged "gt" (.pair (Val.tagged "+" (.pair (Val.tagged "quote" (.nat 3)) (Val.tagged "quote" (.nat 4))))
                          (Val.tagged "quote" (.nat 5))))
#eval runSeed w2_3_compile (EvalEnv.fromAssoc []) (Val.tagged "sym" (.nat 42))

-- W2.3(d) Hardened (`W2-3` fixed!): smuggled admin voucher inside `codeTree` is REFUSED in strict mode & STRIPPED in stripMode!
private def testAdminVoucher : Val :=
  .voucher ⟨"v-admin-0", "base", "export", ["owner", "write"], 999999, false⟩
private def smuggledCodeTreeTest : Val := encodeExpr (.lit testAdminVoucher)
private def cleanCodeTreeTest : Val := Val.stripVouchersSpec smuggledCodeTreeTest
private def smuggledBundle : Val :=
  .pair smuggledCodeTreeTest (.pair (Val.ofStrList ["dep-1"]) (.pair (.str "salt-1") (.str "innocent")))
private def cleanPubBundle : Val :=
  .pair cleanCodeTreeTest (.pair (Val.ofStrList ["dep-1"]) (.str "innocent"))
private def cleanPubDig : String := Val.defaultDigest cleanPubBundle
private def privCommitMended : String := Val.defaultDigest (.pair (.str "salt-1") (.str cleanPubDig))
private def w23Env : EvalEnv :=
  EvalEnv.fromAssoc [
    (Val.scopedKey "draft" "draft" (Val.tagged "bundle" (.str "evil")), smuggledBundle),
    (Val.scopedKey "base" "export" (Val.tagged "base-dep" (.str "dep-1")), .bool true)
  ]
-- Strict reject (`stripMode = false`) catches voucher inside `codeTree` -> `("refused", "voucher-smuggled")`!
#eval runSeed w2_3_promote_check_mended w23Env
  (.pair (.str "draft") (.pair (.str "evil") (.pair (.str cleanPubDig) (.pair (Val.tagged "some" (.str privCommitMended)) (.bool false)))))
-- Strip mode (`stripMode = true`) strips voucher from `codeTree` and matches canonical `D_pub` + `D_priv`!
#eval runSeed w2_3_promote_check_mended w23Env
  (.pair (.str "draft") (.pair (.str "evil") (.pair (.str cleanPubDig) (.pair (Val.tagged "some" (.str privCommitMended)) (.bool true)))))

-- W2.4 Hardened (`W2-4` fixed!): authoritative `gov-policy`, positive `minInactWindow`, `S73` vs fallback!
private def fiveOwners : Val := Val.ofStrList ["o1", "o2", "o3", "o4", "o5"]
private def polStrict : Val :=
  .pair (.bool false) (.pair (.bool true) (.pair (.bool false) (.pair (.nat 100) (.pair (.nat 10) (.bool true)))))
private def polBadWin : Val :=
  .pair (.bool false) (.pair (.bool true) (.pair (.bool true) (.pair (.nat 0) (.pair (.nat 10) (.bool true)))))
private def polFbS73 : Val :=
  .pair (.bool false) (.pair (.bool true) (.pair (.bool true) (.pair (.nat 50) (.pair (.nat 10) (.bool true)))))
private def w24Env : EvalEnv :=
  EvalEnv.fromAssoc [
    (Val.scopedKey "lane-strict" "meta" (Val.tagged "gov-policy" .nil), polStrict),
    (Val.scopedKey "lane-badwin" "meta" (Val.tagged "gov-policy" .nil), polBadWin),
    (Val.scopedKey "lane-fb-s73" "meta" (Val.tagged "gov-policy" .nil), polFbS73),
    (Val.scopedKey "lane-fb-s73" "meta" (Val.tagged "owner-last-active" (.str "o1")), .nat 100),
    (Val.scopedKey "lane-fb-s73" "meta" (Val.tagged "owner-last-active" (.str "o2")), .nat 10),
    (Val.scopedKey "lane-fb-s73" "meta" (Val.tagged "owner-last-active" (.str "o3")), .nat 10),
    (Val.scopedKey "lane-fb-s73" "meta" (Val.tagged "owner-last-active" (.str "o4")), .nat 10),
    (Val.scopedKey "lane-fb-s73" "meta" (Val.tagged "owner-last-active" (.str "o5")), .nat 10)
  ] (verifySealFn := testVerifySeal)
private def seal100 : String := mkTestSeal (Val.tagged "clock" (.nat 100))

-- `inactWindow = 0` refused (`"invalid-inact-window"`)!
#eval runSeed w2_4_quorum_check w24Env
  (.pair (.str "lane-badwin") (.pair fiveOwners (.pair (Val.ofStrList ["o1"]) (.pair (Val.ofStrList ["o1"]) (.pair (.nat 100) (.str seal100))))))
-- 1-of-5 coup/close under `enableFallback = true` with `enforceS73 = true` STILL REFUSED (`"single-owner-cannot-close"`)!
#eval runSeed w2_4_quorum_check w24Env
  (.pair (.str "lane-fb-s73") (.pair fiveOwners (.pair (Val.ofStrList ["o1"]) (.pair .nil (.pair (.nat 100) (.str seal100))))))
-- 2-of-5 coup refused (`"quorum-not-met"`), 3-of-5 taken (`("taken", (3, 5))`)!
#eval runSeed w2_4_quorum_check w24Env
  (.pair (.str "lane-strict") (.pair fiveOwners (.pair (Val.ofStrList ["o1", "o2"]) (.pair (Val.ofStrList ["o1", "o2"]) (.pair (.nat 100) (.str ""))))))
#eval runSeed w2_4_quorum_check w24Env
  (.pair (.str "lane-strict") (.pair fiveOwners (.pair (Val.ofStrList ["o1", "o2", "o3"]) (.pair (Val.ofStrList ["o1", "o2", "o3"]) (.pair (.nat 100) (.str ""))))))

end EvalTestsA

end Waist2
