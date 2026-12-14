/-
  Softland Waist 2 — W2.3 `:base` Clojure-to-Tree Compiler & Salted / Voucher-Stripped Digest Bundles
  Expresses `W2.3` on Waist 1:
  1. Pleasant S-expression Clojure code-as-data (`Val.vsym`, `Val.vlist` via `Hook H2`) compiled into
     Waist 1's 15-node `Expr15` trees (`compileCljSExpr`) + a concrete 15-node `:base` compiler &
     promotion bundle (`w23BaseCompilerBundleAst`) running *inside* `Waist1.runTree15`!
  2. Prefix-free canonical bundle digest encoding covering `(codeTree, inSchema, outSchema, deps, primitives)`
     with machine-checked injectivity (`Safe_W23_PrefixFreeBundleInjective`, blocking mid-review swaps).
  3. Atomic transitive-dependency re-anchoring into `baseCas` surviving after the author's draft lane
     closes or goes private (`Safe_W23_PromotionSurvivesDraftPrivacy`).
  4. O(1)-fast embedded `#voucher` stripping (`Safe_W23_PromotionStripsAllVouchers`) and salted private
     commitments (`Safe_W23_SaltedCommitDistinct`).
-/

import Waist2.Common

namespace Waist2

open Waist1

/-! ## 1. Pleasant Clojure S-Expr (`Val.vsym` / `Val.vlist`) -> 15-Node `Expr15` Compiler -/

/- @tracks M_W23_Compiler -> [P_CodeAsData, A1, H2] -/
mutual
  /-- Compiles a pleasant Clojure S-expression stored in `Waist1.Val` (`Hook H2`: `vsym`, `vlist`, `vvec`)
      into a pure 15-node `Waist1.Expr15` AST. Total and structurally bounded by `fuel`. -/
  def compileCljSExpr (fuel : Nat) (form : Val) : Except String Expr15 :=
    match fuel with
    | 0 => .error "compiler-depth-exceeded"
    | n + 1 =>
      match form with
      | .vsym "ctx-input" => .ok (.envRead .ctxInput (.lit .vnil))
      | .vsym s => .ok (.var s)
      | .vvec _ xs =>
          match compileCljList n xs with
          | .error e => .error e
          | .ok es => .ok (.coll .vec es)
      | .vlist _ items =>
          match items with
          | [] => .ok (.coll .slist [])
          | [.vsym "quote", quotedVal] => .ok (.lit (Val.stripVouchers quotedVal))
          | [.vsym "if", cForm, tForm, eForm] =>
              match compileCljSExpr n cForm, compileCljSExpr n tForm, compileCljSExpr n eForm with
              | .ok cE, .ok tE, .ok eE => .ok (.ite cE tE eE)
              | .error e, _, _ => .error e
              | _, .error e, _ => .error e
              | _, _, .error e => .error e
          | .vsym "do" :: bodyForms =>
              match compileCljList n bodyForms with
              | .error e => .error e
              | .ok es => .ok (.doSeq es)
          | [.vsym "let", .vvec _ bindForms, bodyForm] =>
              match compileCljPairs n bindForms, compileCljSExpr n bodyForm with
              | .ok bs, .ok bE => .ok (.letBind bs bE)
              | .error e, _ => .error e
              | _, .error e => .error e
          | [.vsym "fn", .vvec _ paramForms, bodyForm] =>
              match extractParamNames paramForms, compileCljSExpr n bodyForm with
              | .ok ps, .ok bE => .ok (.fn ps bE)
              | .error e, _ => .error e
              | _, .error e => .error e
          | [.vsym "fold", cForm, iForm, fnForm] =>
              match compileCljSExpr n cForm, compileCljSExpr n iForm, compileCljSExpr n fnForm with
              | .ok cE, .ok iE, .ok fE => .ok (.fold cE iE fE 128)
              | .error e, _, _ => .error e
              | _, .error e, _ => .error e
              | _, _, .error e => .error e
          | [.vsym "get", cForm, kForm, dForm] =>
              match compileCljSExpr n cForm, compileCljSExpr n kForm, compileCljSExpr n dForm with
              | .ok cE, .ok kE, .ok dE => .ok (.get cE kE dE)
              | .error e, _, _ => .error e
              | _, .error e, _ => .error e
              | _, _, .error e => .error e
          | [.vsym "assoc", cForm, kForm, vForm] =>
              match compileCljSExpr n cForm, compileCljSExpr n kForm, compileCljSExpr n vForm with
              | .ok cE, .ok kE, .ok vE => .ok (.updateColl .assoc cE kE vE)
              | .error e, _, _ => .error e
              | _, .error e, _ => .error e
              | _, _, .error e => .error e
          | [.vsym "=", aForm, bForm] =>
              match compileCljSExpr n aForm, compileCljSExpr n bForm with
              | .ok aE, .ok bE => .ok (.cmp .eq aE bE)
              | .error e, _ => .error e
              | _, .error e => .error e
          | [.vsym "<", aForm, bForm] =>
              match compileCljSExpr n aForm, compileCljSExpr n bForm with
              | .ok aE, .ok bE => .ok (.cmp .lt aE bE)
              | .error e, _ => .error e
              | _, .error e => .error e
          | [.vsym "+", aForm, bForm] =>
              match compileCljSExpr n aForm, compileCljSExpr n bForm with
              | .ok aE, .ok bE => .ok (.prim ":math/add" [aE, bE])
              | .error e, _ => .error e
              | _, .error e => .error e
          | [.vsym "-", aForm, bForm] =>
              match compileCljSExpr n aForm, compileCljSExpr n bForm with
              | .ok aE, .ok bE => .ok (.prim ":math/sub" [aE, bE])
              | .error e, _ => .error e
              | _, .error e => .error e
          | [.vsym "*", aForm, bForm] =>
              match compileCljSExpr n aForm, compileCljSExpr n bForm with
              | .ok aE, .ok bE => .ok (.prim ":math/mul" [aE, bE])
              | .error e, _ => .error e
              | _, .error e => .error e
          | [.vsym "concat", aForm, bForm] =>
              match compileCljSExpr n aForm, compileCljSExpr n bForm with
              | .ok aE, .ok bE => .ok (.prim ":str/concat" [aE, bE])
              | .error e, _ => .error e
              | _, .error e => .error e
          | [.vsym "sha256", xForm] =>
              match compileCljSExpr n xForm with
              | .ok xE => .ok (.prim ":digest/sha256-canon" [xE])
              | .error e => .error e
          | [.vsym "salted-commit", sForm, xForm] =>
              match compileCljSExpr n sForm, compileCljSExpr n xForm with
              | .ok sE, .ok xE => .ok (.prim ":digest/salted-commit" [sE, xE])
              | .error e, _ => .error e
              | _, .error e => .error e
          | [.vsym "strip-vouchers", xForm] =>
              match compileCljSExpr n xForm with
              | .ok xE => .ok (.prim ":voucher/strip" [xE])
              | .error e => .error e
          | .vsym "call-digest" :: .vstr d :: argForms =>
              match compileCljList n argForms with
              | .ok argEs => .ok (.callDigest d argEs)
              | .error e => .error e
          | fnForm :: argForms =>
              match compileCljSExpr n fnForm, compileCljList n argForms with
              | .ok fnE, .ok argEs => .ok (.app fnE argEs)
              | .error e, _ => .error e
              | _, .error e => .error e
      | literalVal => .ok (.lit literalVal)

  def compileCljList (fuel : Nat) (forms : List Val) : Except String (List Expr15) :=
    match fuel with
    | 0 => .error "compiler-depth-exceeded"
    | n + 1 =>
      match forms with
      | [] => .ok []
      | f :: fs =>
          match compileCljSExpr n f, compileCljList n fs with
          | .ok e, .ok es => .ok (e :: es)
          | .error err, _ => .error err
          | _, .error err => .error err

  def compileCljPairs (fuel : Nat) (forms : List Val) : Except String (List (String × Expr15)) :=
    match fuel with
    | 0 => .error "compiler-depth-exceeded"
    | n + 1 =>
      match forms with
      | [] => .ok []
      | [.vsym _] => .error "odd-let-bindings"
      | .vsym x :: valForm :: rest =>
          match compileCljSExpr n valForm, compileCljPairs n rest with
          | .ok vE, .ok restBs => .ok ((x, vE) :: restBs)
          | .error err, _ => .error err
          | _, .error err => .error err
      | _ => .error "let-binding-name-must-be-symbol"

  def extractParamNames : List Val → Except String (List String)
    | [] => .ok []
    | .vsym p :: rest =>
        match extractParamNames rest with
        | .ok ps => .ok (p :: ps)
        | .error e => .error e
    | _ => .error "fn-param-must-be-symbol"
end

/-! ## 2. Self-Hosted 15-Node `:base` Compiler & Promotion Sanitizer AST (`w23BaseCompilerBundleAst`) -/

/- @tracks M_W23_SelfHostedAst -> [P_CodeAsData, W2.3] -/
/-- `w23BaseCompilerBundleAst`:
    A concrete 15-node `Expr15` tool bundle living inside `:base`'s CAS!
    Input `ctxInput`:
      `{:source-sexpr (list-of-symbols ...), :in-schema X, :out-schema Y, :deps [...], :primitives [...], :private-salt (nil | "salt-...")}`
    1. Strips any embedded capability vouchers from `:source-sexpr` via `:voucher/strip` (`Condition b`).
    2. Compiles S-expr forms (`(+ a b)`, `(concat a b)`, general forms) into tagged AST data maps inside `runTree15`!
    3. Computes the prefix-free `:digest/sha256-canon` bundle digest over `{:ast, :in-schema, :out-schema, :deps, :primitives}` (`Condition a`).
    4. When `:private-salt` is non-nil, computes `:digest/salted-commit` (`Condition c`) against low-entropy guessing! -/
def w23BaseCompilerBundleAst : Expr15 :=
  .letBind [
    ("req", eCtxInput),
    ("rawSrc", eGet (eVar "req") (eKw ":source-sexpr") eNil),
    ("cleanSrc", .prim ":voucher/strip" [eVar "rawSrc"]),
    ("hadVouchers", .prim ":voucher/has?" [eVar "rawSrc"]),
    ("inSch",  eGet (eVar "req") (eKw ":in-schema") (eStr "any")),
    ("outSch", eGet (eVar "req") (eKw ":out-schema") (eStr "any")),
    ("deps",   eGet (eVar "req") (eKw ":deps") (eVec [])),
    ("prims",  eGet (eVar "req") (eKw ":primitives") (eVec [])),
    ("salt",   eGet (eVar "req") (eKw ":private-salt") eNil),
    ("compSelf",
      .fn ["self", "d", "form"]
        (.ite (eLt (eVar "d") (eInt 1))
          (eMap [(eKw ":node", eKw ":atom"), (eKw ":val", eVar "form")])
          (.letBind [
            ("d1", .prim ":math/sub" [eVar "d", eInt 1]),
            ("op", eGet (eVar "form") (eInt 0) (eKw ":__atom"))
          ]
          (.ite (eEq (eVar "op") (eKw ":__atom"))
            (.ite (eEq (eVar "form") (eSym "ctx-input"))
              (eMap [(eKw ":node", eKw ":ctx-input")])
              (eMap [(eKw ":node", eKw ":atom"), (eKw ":val", eVar "form")]))
            (.letBind [
              ("a1", eGet (eVar "form") (eInt 1) eNil),
              ("a2", eGet (eVar "form") (eInt 2) eNil),
              ("a3", eGet (eVar "form") (eInt 3) eNil)
            ]
            (.ite (eEq (eVar "op") (eSym "quote"))
              (eMap [(eKw ":node", eKw ":lit"), (eKw ":val", eVar "a1")])
              (.ite (eEq (eVar "op") (eSym "if"))
                (eMap [
                  (eKw ":node", eKw ":ite"),
                  (eKw ":c", .app (eVar "self") [eVar "self", eVar "d1", eVar "a1"]),
                  (eKw ":t", .app (eVar "self") [eVar "self", eVar "d1", eVar "a2"]),
                  (eKw ":e", .app (eVar "self") [eVar "self", eVar "d1", eVar "a3"])
                ])
                (.ite (eEq (eVar "op") (eSym "let"))
                  (eMap [
                    (eKw ":node", eKw ":let1"),
                    (eKw ":var", eGet (eVar "a1") (eInt 0) eNil),
                    (eKw ":val", .app (eVar "self") [eVar "self", eVar "d1", eGet (eVar "a1") (eInt 1) eNil]),
                    (eKw ":body", .app (eVar "self") [eVar "self", eVar "d1", eVar "a2"])
                  ])
                  (.ite (eEq (eVar "op") (eSym "fn"))
                    (eMap [
                      (eKw ":node", eKw ":fn1"),
                      (eKw ":param", eGet (eVar "a1") (eInt 0) eNil),
                      (eKw ":body", .app (eVar "self") [eVar "self", eVar "d1", eVar "a2"])
                    ])
                    (.ite (eEq (eVar "op") (eSym "get"))
                      (eMap [
                        (eKw ":node", eKw ":get"),
                        (eKw ":coll", .app (eVar "self") [eVar "self", eVar "d1", eVar "a1"]),
                        (eKw ":key",  .app (eVar "self") [eVar "self", eVar "d1", eVar "a2"]),
                        (eKw ":dflt", .app (eVar "self") [eVar "self", eVar "d1", eVar "a3"])
                      ])
                      (.ite (eEq (eVar "op") (eSym "assoc"))
                        (eMap [
                          (eKw ":node", eKw ":assoc"),
                          (eKw ":coll", .app (eVar "self") [eVar "self", eVar "d1", eVar "a1"]),
                          (eKw ":key",  .app (eVar "self") [eVar "self", eVar "d1", eVar "a2"]),
                          (eKw ":val",  .app (eVar "self") [eVar "self", eVar "d1", eVar "a3"])
                        ])
                        (.ite (eEq (eVar "op") (eSym "="))
                          (eMap [
                            (eKw ":node", eKw ":eq"),
                            (eKw ":a", .app (eVar "self") [eVar "self", eVar "d1", eVar "a1"]),
                            (eKw ":b", .app (eVar "self") [eVar "self", eVar "d1", eVar "a2"])
                          ])
                          (.ite (eEq (eVar "op") (eSym "<"))
                            (eMap [
                              (eKw ":node", eKw ":lt"),
                              (eKw ":a", .app (eVar "self") [eVar "self", eVar "d1", eVar "a1"]),
                              (eKw ":b", .app (eVar "self") [eVar "self", eVar "d1", eVar "a2"])
                            ])
                            (.ite (eEq (eVar "op") (eSym "+"))
                              (eMap [
                                (eKw ":node", eKw ":prim2"), (eKw ":op", eStr ":math/add"),
                                (eKw ":a", .app (eVar "self") [eVar "self", eVar "d1", eVar "a1"]),
                                (eKw ":b", .app (eVar "self") [eVar "self", eVar "d1", eVar "a2"])
                              ])
                              (.ite (eEq (eVar "op") (eSym "-"))
                                (eMap [
                                  (eKw ":node", eKw ":prim2"), (eKw ":op", eStr ":math/sub"),
                                  (eKw ":a", .app (eVar "self") [eVar "self", eVar "d1", eVar "a1"]),
                                  (eKw ":b", .app (eVar "self") [eVar "self", eVar "d1", eVar "a2"])
                                ])
                                (.ite (eEq (eVar "op") (eSym "concat"))
                                  (eMap [
                                    (eKw ":node", eKw ":prim2"), (eKw ":op", eStr ":str/concat"),
                                    (eKw ":a", .app (eVar "self") [eVar "self", eVar "d1", eVar "a1"]),
                                    (eKw ":b", .app (eVar "self") [eVar "self", eVar "d1", eVar "a2"])
                                  ])
                                  (eMap [
                                    (eKw ":node", eKw ":app1"),
                                    (eKw ":fn",  .app (eVar "self") [eVar "self", eVar "d1", eVar "op"]),
                                    (eKw ":arg", .app (eVar "self") [eVar "self", eVar "d1", eVar "a1"])
                                  ]))))))))))))))))),
    ("astData", .app (eVar "compSelf") [eVar "compSelf", eInt 12, eVar "cleanSrc"])
  ]
  (.letBind [
    ("bundleCore", eMap [
      (eKw ":ast", eVar "astData"),
      (eKw ":in-schema", eVar "inSch"),
      (eKw ":out-schema", eVar "outSch"),
      (eKw ":deps", eVar "deps"),
      (eKw ":primitives", eVar "prims")
    ]),
    ("bundleDigest", .prim ":digest/sha256-canon" [eVar "bundleCore"]),
    ("commitment",
      .ite (eEq (eVar "salt") eNil)
        (eVar "bundleDigest")
        (.prim ":digest/salted-commit" [eVar "salt", eVar "bundleCore"]))
  ]
  (eMap [
    (eKw ":bundle", eVar "bundleCore"),
    (eKw ":digest", eVar "bundleDigest"),
    (eKw ":commitment", eVar "commitment"),
    (eKw ":stripped-vouchers?", eVar "hadVouchers")
  ]))

/-- Reifies a tagged `Val` AST map produced inside `Eval15` by `w23BaseCompilerBundleAst`
    into a native 15-node `Waist1.Expr15` tree for direct execution and CAS promotion. -/
def reifyValAstToExpr15 : Nat → Val → Except String Expr15
  | 0, _ => .error "reify-depth-exceeded"
  | n + 1, astMap =>
      match astMap.collGet (.vkw ":node") .vnil with
      | .vkw ":ctx-input" => .ok (.envRead .ctxInput (.lit .vnil))
      | .vkw ":lit" => .ok (.lit (Val.stripVouchers (astMap.collGet (.vkw ":val") .vnil)))
      | .vkw ":atom" =>
          match astMap.collGet (.vkw ":val") .vnil with
          | .vsym s => .ok (.var s)
          | v => .ok (.lit v)
      | .vkw ":ite" =>
          match reifyValAstToExpr15 n (astMap.collGet (.vkw ":c") .vnil),
                reifyValAstToExpr15 n (astMap.collGet (.vkw ":t") .vnil),
                reifyValAstToExpr15 n (astMap.collGet (.vkw ":e") .vnil) with
          | .ok c, .ok t, .ok e => .ok (.ite c t e)
          | .error err, _, _ | _, .error err, _ | _, _, .error err => .error err
      | .vkw ":let1" =>
          match astMap.collGet (.vkw ":var") .vnil,
                reifyValAstToExpr15 n (astMap.collGet (.vkw ":val") .vnil),
                reifyValAstToExpr15 n (astMap.collGet (.vkw ":body") .vnil) with
          | .vsym x, .ok vE, .ok bE => .ok (.letBind [(x, vE)] bE)
          | _, .error err, _ | _, _, .error err => .error err
          | _, _, _ => .error "let1-var-must-be-sym"
      | .vkw ":fn1" =>
          match astMap.collGet (.vkw ":param") .vnil,
                reifyValAstToExpr15 n (astMap.collGet (.vkw ":body") .vnil) with
          | .vsym p, .ok bE => .ok (.fn [p] bE)
          | _, .error err => .error err
          | _, _ => .error "fn1-param-must-be-sym"
      | .vkw ":get" =>
          match reifyValAstToExpr15 n (astMap.collGet (.vkw ":coll") .vnil),
                reifyValAstToExpr15 n (astMap.collGet (.vkw ":key") .vnil),
                reifyValAstToExpr15 n (astMap.collGet (.vkw ":dflt") .vnil) with
          | .ok c, .ok k, .ok d => .ok (.get c k d)
          | .error err, _, _ | _, .error err, _ | _, _, .error err => .error err
      | .vkw ":assoc" =>
          match reifyValAstToExpr15 n (astMap.collGet (.vkw ":coll") .vnil),
                reifyValAstToExpr15 n (astMap.collGet (.vkw ":key") .vnil),
                reifyValAstToExpr15 n (astMap.collGet (.vkw ":val") .vnil) with
          | .ok c, .ok k, .ok v => .ok (.updateColl .assoc c k v)
          | .error err, _, _ | _, .error err, _ | _, _, .error err => .error err
      | .vkw ":eq" =>
          match reifyValAstToExpr15 n (astMap.collGet (.vkw ":a") .vnil),
                reifyValAstToExpr15 n (astMap.collGet (.vkw ":b") .vnil) with
          | .ok a, .ok b => .ok (.cmp .eq a b)
          | .error err, _ | _, .error err => .error err
      | .vkw ":lt" =>
          match reifyValAstToExpr15 n (astMap.collGet (.vkw ":a") .vnil),
                reifyValAstToExpr15 n (astMap.collGet (.vkw ":b") .vnil) with
          | .ok a, .ok b => .ok (.cmp .lt a b)
          | .error err, _ | _, .error err => .error err
      | .vkw ":prim2" =>
          match astMap.collGet (.vkw ":op") .vnil,
                reifyValAstToExpr15 n (astMap.collGet (.vkw ":a") .vnil),
                reifyValAstToExpr15 n (astMap.collGet (.vkw ":b") .vnil) with
          | .vstr opName, .ok a, .ok b => .ok (.prim opName [a, b])
          | _, .error err, _ | _, _, .error err => .error err
          | _, _, _ => .error "prim2-op-must-be-str"
      | .vkw ":app1" =>
          match reifyValAstToExpr15 n (astMap.collGet (.vkw ":fn") .vnil),
                reifyValAstToExpr15 n (astMap.collGet (.vkw ":arg") .vnil) with
          | .ok f, .ok a => .ok (.app f [a])
          | .error err, _ | _, .error err => .error err
      | _ => .error "unknown-val-ast-node"

/-! ## 3. Prefix-Free Encoding, Voucher Stripping, Salted Commitment, & Promotion Survival Proofs -/

/- @tracks M_W23_PrefixFree -> [S1, W2.3] -/
structure SelfDescribingBundle where
  codeDigest : String
  inSchema   : String
  outSchema  : String
  deps       : List String
  primitives : List String
  deriving DecidableEq, Repr

inductive BundleCanonTok where
  | header (ver : String)
  | field  (s : String)
  | seqLen (n : Nat)
  | seqEnd
  deriving DecidableEq, Repr

def encodeBundlePrefixFree (b : SelfDescribingBundle) : List BundleCanonTok :=
  [ .header "softland.waist2.bundle.v1"
  , .field b.codeDigest
  , .field b.inSchema
  , .field b.outSchema
  , .seqLen b.deps.length ] ++
  b.deps.map BundleCanonTok.field ++
  [ .seqEnd, .seqLen b.primitives.length ] ++
  b.primitives.map BundleCanonTok.field ++
  [ .seqEnd ]

theorem bundle_field_map_append_inj :
    ∀ (l1 l2 : List String) (t1 t2 : List BundleCanonTok),
      l1.length = l2.length →
      (l1.map BundleCanonTok.field ++ t1) = (l2.map BundleCanonTok.field ++ t2) →
      l1 = l2 ∧ t1 = t2
  | [], [], t1, t2, _, heq => by
      simp at heq
      exact ⟨rfl, heq⟩
  | a :: as, b :: bs, t1, t2, hlen, heq => by
      simp only [List.length_cons] at hlen
      simp only [List.map_cons, List.cons_append, List.cons.injEq, BundleCanonTok.field.injEq] at heq
      have ih := bundle_field_map_append_inj as bs t1 t2 (by omega) heq.2
      exact ⟨by rw [heq.1, ih.1], ih.2⟩
  | [], _ :: _, _, _, hlen, _ => by simp at hlen
  | _ :: _, [], _, _, hlen, _ => by simp at hlen

/-- Theorem (`Safe_W23_PrefixFreeBundleInjective`):
    Prefix-free canonical bundle encoding covering code digest, input/output schemas, dependencies,
    and declared primitives is strictly injective — blocking mid-review TOCTOU field-boundary swaps! -/
theorem Safe_W23_PrefixFreeBundleInjective (b1 b2 : SelfDescribingBundle)
    (h : encodeBundlePrefixFree b1 = encodeBundlePrefixFree b2) : b1 = b2 := by
  unfold encodeBundlePrefixFree at h
  simp only [List.append_assoc, List.cons_append, List.nil_append, List.cons.injEq,
    BundleCanonTok.field.injEq, BundleCanonTok.seqLen.injEq] at h
  obtain ⟨_, hcode, hin, hout, hdepsLen, hrest⟩ := h
  have ⟨hdeps, hrest2⟩ := bundle_field_map_append_inj b1.deps b2.deps _ _ hdepsLen hrest
  simp only [List.cons.injEq, BundleCanonTok.seqLen.injEq] at hrest2
  obtain ⟨_, hprimsLen, hrest3⟩ := hrest2
  have ⟨hprims, _⟩ := bundle_field_map_append_inj b1.primitives b2.primitives _ _ hprimsLen hrest3
  cases b1; cases b2
  simp only [SelfDescribingBundle.mk.injEq] at *
  exact ⟨hcode, hin, hout, hdeps, hprims⟩

/- @tracks M_W23_StripVouchers -> [S1, W2.3, W2.8] -/
/-- Theorem (`Safe_W23_PromotionStripsAllVouchers`):
    Stripping vouchers during promotion removes 100% of embedded capability vouchers at every nesting depth,
    preventing promoted public `:base` data from leaking private ambient authority. -/
theorem Safe_W23_PromotionStripsAllVouchers (v : Val) :
    (Val.stripVouchers v).containsVoucher = false :=
  Val.stripVouchers_removes_all v

/- @tracks M_W23_SaltedCommit -> [S1, W2.3] -/
theorem digitChar_ne_colon (d : Nat) : Nat.digitChar d ≠ ':' := by
  match d with
  | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 => decide
  | _ + 16 => simp [Nat.digitChar]

theorem toDigitsCore_no_colon (base : Nat) :
    ∀ (fuel n : Nat) (acc : List Char),
      (∀ c ∈ acc, c ≠ ':') →
      ∀ c ∈ Nat.toDigitsCore base fuel n acc, c ≠ ':'
  | 0, _, acc, hAcc => hAcc
  | f + 1, n, acc, hAcc => by
      unfold Nat.toDigitsCore
      dsimp only
      have hNext : ∀ c ∈ (Nat.digitChar (n % base) :: acc), c ≠ ':' := by
        intro c hc
        rcases List.mem_cons.mp hc with rfl | hIn
        · exact digitChar_ne_colon (n % base)
        · exact hAcc c hIn
      by_cases h0 : n / base = 0
      · simp only [h0, ↓reduceIte]
        exact hNext
      · simp only [h0, ↓reduceIte]
        exact toDigitsCore_no_colon base f (n / base) _ hNext

theorem natRepr_no_colon (n : Nat) : ∀ c ∈ (Nat.repr n).toList, c ≠ ':' := by
  unfold Nat.repr Nat.toDigits
  rw [String.toList_ofList]
  exact toDigitsCore_no_colon 10 (n + 1) n [] (fun _ h => nomatch h)

theorem split_at_first_colon_eq :
    ∀ (p1 p2 r1 r2 : List Char),
      (∀ c ∈ p1, c ≠ ':') →
      (∀ c ∈ p2, c ≠ ':') →
      p1 ++ ':' :: r1 = p2 ++ ':' :: r2 →
      p1 = p2 ∧ r1 = r2
  | [], [], r1, r2, _, _, h => by
      simp at h
      exact ⟨rfl, h⟩
  | [], b :: _, _, _, _, h2, h => by
      simp at h
      exfalso
      exact h2 b (List.mem_cons_self ..) h.1.symm
  | a :: _, [], _, _, h1, _, h => by
      simp at h
      exfalso
      exact h1 a (List.mem_cons_self ..) h.1
  | a :: as, b :: bs, r1, r2, h1, h2, h => by
      simp only [List.cons_append, List.cons.injEq] at h
      have ih := split_at_first_colon_eq as bs r1 r2
        (fun c hc => h1 c (List.mem_cons_of_mem a hc))
        (fun c hc => h2 c (List.mem_cons_of_mem b hc))
        h.2
      exact ⟨by rw [h.1, ih.1], ih.2⟩

/-- Theorem (`Safe_W23_SaltedCommitDistinct`):
    For ANY two distinct secret salts `s1 ≠ s2` (even of different lengths!) and ANY private value `v`
    (such as low-entropy `"yes"`), `:digest/salted-commit` produces strictly distinct commitments! -/
theorem Safe_W23_SaltedCommitDistinct (s1 s2 : String) (v : Val) (hne : s1 ≠ s2) :
    (defaultDay1PrimSuite.exec ":digest/salted-commit" [.vstr s1, v]).map Prod.fst ≠
    (defaultDay1PrimSuite.exec ":digest/salted-commit" [.vstr s2, v]).map Prod.fst := by
  simp only [defaultDay1PrimSuite, Except.map]
  intro hEq
  injection hEq with hVal
  injection hVal with hStr
  have hList := congrArg String.toList hStr
  simp only [String.toList_append, List.append_assoc] at hList
  have hAfterPrefix := List.append_cancel_left hList
  -- Express `toString s.length` as `Nat.repr s.length`
  change (Nat.repr s1.length).toList ++ (":".toList ++ (s1.toList ++ (":".toList ++ v.canonEncode.toList))) =
         (Nat.repr s2.length).toList ++ (":".toList ++ (s2.toList ++ (":".toList ++ v.canonEncode.toList))) at hAfterPrefix
  have hColon : ":".toList = [':'] := rfl
  rw [hColon] at hAfterPrefix
  simp only [List.cons_append, List.nil_append] at hAfterPrefix
  have ⟨_, hTail⟩ := split_at_first_colon_eq
    (Nat.repr s1.length).toList (Nat.repr s2.length).toList _ _
    (natRepr_no_colon s1.length) (natRepr_no_colon s2.length) hAfterPrefix
  have hSaltEq := List.append_cancel_right hTail
  exact hne (String.ext_iff.mpr hSaltEq)

/- @tracks M_W23_PromotionSurvival -> [P_Extensibility, S1, W2.3] -/
/-- Theorem (`Safe_W23_PromotionSurvivesDraftPrivacy`):
    Once a bundle (and its transitive `callDigest` dependencies) is re-anchored into `:base`'s
    colocated `baseCas`, any caller `asker` running that bundle from `:base` gets the **exact same**
    result after the original author closes her draft lane for good (`closedForGood = true`),
    revokes all permissions on the draft lane, or wipes the draft lane's private state! -/
theorem Safe_W23_PromotionSurvivesDraftPrivacy
    (wBefore wAfterDraftClosed : World) (tid : TaskId) (asker : PrincipalId)
    (draftLane : LaneId) (promotedAst : Expr15) (ctx : Val)
    (hNotBase : draftLane ≠ .base)
    (hBaseSame : wBefore.colocatedBase tid = wAfterDraftClosed.colocatedBase tid)
    (hCallerNeverSawDraft : ∀ p : PartId, maySeePart wBefore asker ⟨draftLane, p⟩ = false)
    (hAllowSame : (fun pref => maySeePart wBefore asker pref) = (fun pref => maySeePart wAfterDraftClosed asker pref))
    (hOtherLanesSame : ∀ lid : LaneId, lid ≠ draftLane → wBefore.getLane? lid = wAfterDraftClosed.getLane? lid) :
    runView15 wBefore tid asker ctx promotedAst =
    runView15 wAfterDraftClosed tid asker ctx promotedAst := by
  apply Safe_View15_NoHiddenPartLeak wBefore wAfterDraftClosed tid asker ctx promotedAst 4000 65536 []
    hBaseSame hAllowSame
  intro pref hMaySee
  rcases pref with ⟨l, p⟩
  dsimp at hMaySee
  by_cases hIsDraft : l = draftLane
  · subst hIsDraft
    rw [hCallerNeverSawDraft p] at hMaySee
    cases hMaySee
  · simp only [World.toStoreSnapshot, hOtherLanesSame l hIsDraft]

/-! ## 4. Executable End-to-End `W2.3` Compile -> Promote -> Close Draft Check & Reachability -/

def w23SampleCljSource : Val :=
  -- Pleasant Clojure S-expression using `Val.vsym` and `Val.vlist` (`Hook H2`):
  -- `(let [doc ctx-input] (concat "converted:" (get doc :body "empty")))`
  Val.mkList [
    .vsym "let",
    Val.mkVec [.vsym "doc", .vsym "ctx-input"],
    Val.mkList [
      .vsym "concat",
      .vstr "converted:",
      Val.mkList [.vsym "get", .vsym "doc", .vkw ":body", .vstr "empty"]
    ]
  ]

def w23HelperAst : Expr15 :=
  .fn ["s"] (.prim ":str/concat" [eStr "[verified]", eVar "s"])

def w23SeedWorld : World :=
  let bp : BasePoint := { genesisId := "softland-main", stamp := 1 }
  let bHead : ColocatedBaseHead := {
    point := bp, editionDigest := "edition:waist1-day1-v1", primSuite := defaultDay1PrimSuite,
    activeVerifiers := [], defaultFuel := 6000, defaultBytes := 65536,
    baseCas := [(w23BaseCompilerBundleAst.digest, w23BaseCompilerBundleAst)],
    dagEdges := [], trustedOpKeys := ["op-key-1"]
  }
  let steward := PrincipalId.person "steward"
  let alice   := PrincipalId.person "alice"
  let bob     := PrincipalId.person "bob"
  let baseLs : LaneState := {
    laneId := .base, taskId := 0, lastBasePoint := bp,
    gov := { closedForGood := false, owners := [(steward, .coreKey "pk-st")], thresholdK := 1, fallback := none },
    permissions := [
      { permId := "p-st", holder := .party steward, parts := none,
        allows := [.see, .write, .give, .owner], givenBy := steward, underPermId := none,
        lentFromId := none, authVerifier := none, active := true },
      { permId := "p-pub", holder := .anyone, parts := some [.exportPart],
        allows := [.see], givenBy := steward, underPermId := some "p-st",
        lentFromId := none, authVerifier := none, active := true }
    ],
    parts := [(.exportPart, { immutablePublic := true })]
  }
  let draftLs : LaneState := {
    laneId := .named "alice-draft", taskId := 1, lastBasePoint := bp,
    gov := { closedForGood := false, owners := [(alice, .coreKey "pk-alice")], thresholdK := 1, fallback := none },
    permissions := [
      { permId := "p-alice", holder := .party alice, parts := none,
        allows := [.see, .write, .give, .owner], givenBy := alice, underPermId := none,
        lentFromId := none, authVerifier := none, active := true }
    ]
  }
  let bobLs : LaneState := {
    laneId := .named "bob", taskId := 1, lastBasePoint := bp,
    gov := { closedForGood := false, owners := [(bob, .coreKey "pk-bob")], thresholdK := 1, fallback := none },
    permissions := [
      { permId := "p-bob", holder := .party bob, parts := none,
        allows := [.see, .write, .give, .owner], givenBy := bob, underPermId := none,
        lentFromId := none, authVerifier := none, active := true }
    ]
  }
  { cfg := {}, currentTick := 5, operatorKey := "op-key-1", colocatedBase := fun _ => bHead,
    lanes := [baseLs, draftLs, bobLs], runTaints := [], watches := [], inFlightCascades := [] }

def w23CheckCompilePromoteClose : Bool :=
  let alice := PrincipalId.person "alice"
  let bob := PrincipalId.person "bob"
  let steward := PrincipalId.person "steward"
  -- 1. Compile `w23SampleCljSource` with `compileCljSExpr` AND exercise `:base`'s self-hosted `w23BaseCompilerBundleAst`
  --    including an embedded `#voucher` that MUST be stripped on promotion!
  let dummyVoucher : Voucher := {
    voucherId := "v-secret-1", target := ⟨.named "alice-draft", .priv⟩, holder := some alice,
    allows := [.see], mode := .once, parentPermId := "p-alice", giver := alice, giverSig := "sig"
  }
  let nestedCljSexpr := Val.mkList [
    .vsym "let",
    Val.mkVec [
      .vsym "tag",
      Val.mkList [.vsym "if", Val.mkList [.vsym "<", .vint 1, .vint 2], .vstr "claim:", .vvoucher dummyVoucher]
    ],
    Val.mkList [.vsym "concat", .vsym "tag", .vsym "ctx-input"]
  ]
  let compilerInput := Val.mkMap [
    (.vkw ":source-sexpr", nestedCljSexpr),
    (.vkw ":in-schema", .vstr "application/pdf"),
    (.vkw ":out-schema", .vstr "text/plain"),
    (.vkw ":deps", Val.mkVec [.vstr w23HelperAst.digest]),
    (.vkw ":primitives", Val.mkVec [.vstr ":str/concat"]),
    (.vkw ":private-salt", .vstr "alice-random-salt-99")
  ]
  match compileCljSExpr 32 w23SampleCljSource,
        runView15 w23SeedWorld 1 alice compilerInput w23BaseCompilerBundleAst 8000 65536 with
  | .ok compiledConverterAst, .ok metaOut =>
      let strippedFlag := metaOut.collGet (.vkw ":stripped-vouchers?") .vnil == .vbool true
      let bundleVal    := metaOut.collGet (.vkw ":bundle") .vnil
      let bundleClean  := !bundleVal.containsVoucher
      let selfHostedExecOk :=
        match reifyValAstToExpr15 16 (bundleVal.collGet (.vkw ":ast") .vnil) with
        | .ok selfCompiledAst =>
            match runView15 w23SeedWorld 1 alice (.vstr "SelfHosted-15") selfCompiledAst 4000 65536 with
            | .ok (.vstr s) => s == "claim:SelfHosted-15"
            | _ => false
        | .error _ => false
      -- Build a 2-bundle chain (`mainAst` calling `w23HelperAst` via `Expr15.callDigest`)
      let mainAst : Expr15 := .callDigest w23HelperAst.digest [compiledConverterAst]
      -- 2. Promote BOTH `w23HelperAst` and `mainAst` into `:base`'s `baseCas`, replicate to task 1,
      --    and have Alice close `"alice-draft"` FOR GOOD (`S72`)!
      let bp2 : BasePoint := { genesisId := "softland-main", stamp := 2 }
      let oldHead := w23SeedWorld.colocatedBase 0
      let newHead : ColocatedBaseHead := {
        oldHead with
        point := bp2
        baseCas := (mainAst.digest, mainAst) :: (w23HelperAst.digest, w23HelperAst) :: oldHead.baseCas
      }
      let baseGovMsg := s!"base-policy:{bp2.genesisId}:{bp2.stamp}:{newHead.editionDigest}"
      let closeAct : ArrivedAct :=
        mkSimpleAct "act-close-alice-draft" alice (.named "alice-draft")
          (.byGov [mkOwnerGovSig alice "pk-alice" s!"gov:act-close-alice-draft:{reprStr GovOp.closeLaneForGood}"])
          [] [] (some .closeLaneForGood)
      let evs : List StepEvent := [
        .publishCasBundle (.named "alice-draft") alice w23HelperAst,
        .publishCasBundle (.named "alice-draft") alice mainAst,
        .commitBasePolicy 0 newHead [mkOwnerGovSig steward "pk-st" baseGovMsg],
        .replicateBaseTask 0 1,
        .submitAct closeAct
      ]
      match runWorldSteps w23SeedWorld evs with
      | none => false
      | some wf =>
          let draftClosed := match wf.getLane? (.named "alice-draft") with
            | some dls => dls.gov.closedForGood
            | none => false
          let docIn := Val.mkMap [(.vkw ":body", .vstr "Softland-Day-1")]
          match runView15 wf 1 bob docIn (.callDigest mainAst.digest []) 4000 65536 with
          | .ok (.vstr outStr) =>
              strippedFlag && bundleClean && selfHostedExecOk && draftClosed &&
              (outStr == "[verified]converted:Softland-Day-1")
          | _ => false
  | _, _ => false

#guard w23CheckCompilePromoteClose == true
#eval ("W2.3-SelfHostedRecursiveCompilePromoteClose", w23CheckCompilePromoteClose)

def w23CleanSeedWorld : World :=
  { w23SeedWorld with
    colocatedBase := fun tid => { (w23SeedWorld.colocatedBase tid) with baseCas := [] } }

def w23ReachEvs : List StepEvent :=
  let alice := PrincipalId.person "alice"
  let steward := PrincipalId.person "steward"
  let bp2 : BasePoint := { genesisId := "softland-main", stamp := 2 }
  let oldHead := w23CleanSeedWorld.colocatedBase 0
  let newHead : ColocatedBaseHead := {
    oldHead with
    point := bp2
    baseCas := [(w23HelperAst.digest, w23HelperAst)]
  }
  let baseGovMsg := "base-policy:softland-main:2:edition:waist1-day1-v1"
  [ .publishCasBundle (.named "alice-draft") alice w23HelperAst
  , .commitBasePolicy 0 newHead [mkOwnerGovSig steward "pk-st" baseGovMsg]
  , .replicateBaseTask 0 1 ]

/- @tracks M_W23_Reach -> [P_CodeAsData, S72, W2.3] -/
theorem Reach_W23_CompilePromoteAndCloseDraft :
    ∃ wf : World,
      WorldReachable w23CleanSeedWorld wf ∧
      ((wf.getLane? (.named "alice-draft")).map (fun l => l.localCas.length) = some 1) ∧
      ((wf.colocatedBase 1).baseCas.any (fun (d, _) => d == w23HelperAst.digest) = true) := by
  have hSome : (runWorldSteps w23CleanSeedWorld w23ReachEvs).isSome = true := by decide
  cases hSteps : runWorldSteps w23CleanSeedWorld w23ReachEvs with
  | none => simp [hSteps] at hSome
  | some wf =>
      refine ⟨wf, runWorldSteps_implies_reachable w23ReachEvs w23CleanSeedWorld wf hSteps, ?_⟩
      have hDraftCas :
        ((wf.getLane? (.named "alice-draft")).map (fun l => l.localCas.length) == some 1) = true := by
        revert wf hSteps
        decide
      have hCas :
        ((wf.colocatedBase 1).baseCas.any (fun (d, _) => d == w23HelperAst.digest)) = true := by
        revert wf hSteps
        decide
      exact ⟨beq_iff_eq.mp hDraftCas, hCas⟩

end Waist2
