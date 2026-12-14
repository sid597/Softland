/-
  SoftlandWaist.Waist2.SignInAndQuorum (W2.4)
  -------------------------------------------
  Constructive Waist-2 model for `:base` sign-in verifiers separated from self-owned
  personal keys + day-1 `2k > n` majority quorum seed:
  1. Concrete `:base` OIDC/Passkey verifier 15-node AST bundle (`oidcPasskeyVerifierAst`)
     verifying operator-sealed assertion structure and outputting ONLY the 4-tuple
     `(verifierDigest, issuer, subject, ephemeralKey)` — structurally NEVER naming a
     Softland person or lane (proven invariant to spoofed `:person`/`:target-lane` fields!).
  2. Self-owned personal-lane trust binding `(verifierDigest, issuer, subject)` + non-reuse
     request nonce tracking + Waist-1 `SessionLease` minting.
  3. `:base` day-1 `2k > n` majority threshold seed + full pigeonhole quorum-intersection
     theorem (`majority_quorums_must_intersect`) proving any two distinct-owner majorities
     share at least one common `OwnerPrincipalId` (blocking split coups & 2-of-5 takeovers).
  4. Security theorems:
     - `base_owners_cannot_impersonate_personal_lane`: hostile `:base` owners registering
       arbitrary malicious verifiers `D_evil` or modifying `:base` policy CANNOT log into a
       personal lane without a binding explicitly trusted by that personal lane.
     - `request_nonce_replay_blocked`: accepted auth request IDs can never be replayed.
     - `revoking_verifier_kills_minted_sessions_and_preserves_core_gov`: revoking verifier
       digest `D` at `base-point` immediately kills EVERY active session minted by `D`
       while leaving `:core-key` governance untouched.
-/

import SoftlandWaist.Waist1.Types
import SoftlandWaist.Waist1.Eval
import SoftlandWaist.Waist1.Governance

namespace SoftlandWaist.Waist2

open SoftlandWaist.Waist1

/-! ## §1. Concrete `:base` OIDC/Passkey Verifier 15-Node AST Bundle -/

/-- Concrete Waist-2 `:base` OIDC/Passkey verifier stored as a Waist-1 15-node tagged tree:
    `(fn [verifierDigest assertionMap]
       (if (map.has assertionMap :issuer)
         (if (map.has assertionMap :subject)
           (if (map.has assertionMap :ephemeral-key)
             (if (val.eq (map.get assertionMap :seal-ok) true)
               [verifierDigest
                (map.get assertionMap :issuer)
                (map.get assertionMap :subject)
                (map.get assertionMap :ephemeral-key)]
               (fail "invalid-auth-seal"))
             (fail "missing-ephemeral-key"))
           (fail "missing-subject"))
         (fail "missing-issuer")))`
    Crucially: outputs ONLY `[verifierDigest, issuer, subject, ephemeralKey]` and NEVER
    reads or names any Softland `PersonId` or `LaneId`!
    De Bruijn indices: `var 1 = verifierDigest`, `var 0 = assertionMap`. -/
def oidcPasskeyVerifierAst : Expr :=
  .fnE 2
    (.ifE (.primE ⟨"map.has"⟩ [.var 0, .lit (.kw ":issuer")])
      (.ifE (.primE ⟨"map.has"⟩ [.var 0, .lit (.kw ":subject")])
        (.ifE (.primE ⟨"map.has"⟩ [.var 0, .lit (.kw ":ephemeral-key")])
          (.ifE (.primE ⟨"val.eq"⟩ [.primE ⟨"map.get"⟩ [.var 0, .lit (.kw ":seal-ok")], .lit (.bool true)])
            (.vecE
              [ .var 1
              , .primE ⟨"map.get"⟩ [.var 0, .lit (.kw ":issuer")]
              , .primE ⟨"map.get"⟩ [.var 0, .lit (.kw ":subject")]
              , .primE ⟨"map.get"⟩ [.var 0, .lit (.kw ":ephemeral-key")] ])
            (.failE (.lit (.str "invalid-auth-seal"))))
          (.failE (.lit (.str "missing-ephemeral-key"))))
        (.failE (.lit (.str "missing-subject"))))
      (.failE (.lit (.str "missing-issuer"))))

theorem oidcPasskeyVerifierAst_verifies :
    verifyAst corePrimitives .tool 16 0 none false oidcPasskeyVerifierAst = true := by
  decide

private theorem lookup_mapHas_w24 : corePrimitives.lookup ⟨"map.has"⟩ = some primMapHas := rfl
private theorem lookup_mapGet_w24 : corePrimitives.lookup ⟨"map.get"⟩ = some primMapGet := rfl
private theorem lookup_valEq_w24  : corePrimitives.lookup ⟨"val.eq"⟩  = some primValEq  := rfl

private theorem sz_iss_kw  : ":issuer".utf8ByteSize        = 7  := rfl
private theorem sz_sub_kw  : ":subject".utf8ByteSize       = 8  := rfl
private theorem sz_eph_kw  : ":ephemeral-key".utf8ByteSize = 14 := rfl
private theorem sz_seal_kw : ":seal-ok".utf8ByteSize       = 8  := rfl
private theorem sz_fail1   : "invalid-auth-seal".utf8ByteSize = 17 := rfl

/-- **W2.4 AST Execution & Non-Naming Theorem:**
    Even when a hostile `:base` assertion map injects extra spoofed `:person` / `:target-lane`
    fields, `oidcPasskeyVerifierAst` executed via Waist-1's `evalTop` returns ONLY the exact
    4-tuple `[.digest D, .str issuer, .str subject, .str ephKey]` — completely ignoring any
    person/lane name! -/
theorem oidcPasskeyVerifierAst_outputs_only_4tuple (ctx : PrimContext)
    (D : Digest) (issuer subject ephKey : String)
    (spoofedTarget : String) :
    let cleanMap := Val.map
      [ (.kw ":issuer",        .str issuer)
      , (.kw ":subject",       .str subject)
      , (.kw ":ephemeral-key", .str ephKey)
      , (.kw ":seal-ok",       .bool true) ]
    let spoofedMap := Val.map
      [ (.kw ":person",        .str spoofedTarget)
      , (.kw ":target-lane",   .str spoofedTarget)
      , (.kw ":issuer",        .str issuer)
      , (.kw ":subject",       .str subject)
      , (.kw ":ephemeral-key", .str ephKey)
      , (.kw ":seal-ok",       .bool true) ]
    let expected := Val.vec [.digest D, .str issuer, .str subject, .str ephKey]
    let B := 128 + 4 * (Val.byteSize (.digest D) + Val.byteSize cleanMap + Val.byteSize spoofedMap + Val.byteSize expected)
    (evalTop corePrimitives .tool ctx 128 B []
      (.callE oidcPasskeyVerifierAst [.lit (.digest D), .lit cleanMap])).outcome = .ok (.data expected) ∧
    (evalTop corePrimitives .tool ctx 128 B []
      (.callE oidcPasskeyVerifierAst [.lit (.digest D), .lit spoofedMap])).outcome = .ok (.data expected) := by
  intro cleanMap spoofedMap expected B
  have hRun : ∀ (m : Val),
      Val.byteSize m ≤ Val.byteSize cleanMap + Val.byteSize spoofedMap →
      (match m with
       | .map kvs =>
           Val.lookupMap (.kw ":issuer") kvs = some (.str issuer) ∧
           Val.lookupMap (.kw ":subject") kvs = some (.str subject) ∧
           Val.lookupMap (.kw ":ephemeral-key") kvs = some (.str ephKey) ∧
           Val.lookupMap (.kw ":seal-ok") kvs = some (.bool true)
       | _ => False) →
      (evalTop corePrimitives .tool ctx 128 B []
        (.callE oidcPasskeyVerifierAst [.lit (.digest D), .lit m])).outcome = .ok (.data expected) := by
    intro m hmSz hmLu
    cases m with
    | map kvs =>
        rcases hmLu with ⟨hIss, hSub, hEph, hSeal⟩
        have hSzIss  : Val.byteSize (.str issuer)  ≤ Val.byteSize expected := by
          simp [expected, Val.byteSize, Val.byteSizeList]; omega
        have hSzSub  : Val.byteSize (.str subject) ≤ Val.byteSize expected := by
          simp [expected, Val.byteSize, Val.byteSizeList]; omega
        have hSzEph  : Val.byteSize (.str ephKey)  ≤ Val.byteSize expected := by
          simp [expected, Val.byteSize, Val.byteSizeList]; omega
        let rem0 := B - 1 - (Val.byteSize (.digest D) + Val.byteSize (Val.map kvs))
        have hRem0 : rem0 ≥ 127 + 4 * Val.byteSize expected := by omega
        have hKwIss  : Val.byteSize (.kw ":issuer")        = 8  := by simp [Val.byteSize, sz_iss_kw]
        have hKwSub  : Val.byteSize (.kw ":subject")       = 9  := by simp [Val.byteSize, sz_sub_kw]
        have hKwEph  : Val.byteSize (.kw ":ephemeral-key") = 15 := by simp [Val.byteSize, sz_eph_kw]
        have hKwSeal : Val.byteSize (.kw ":seal-ok")       = 9  := by simp [Val.byteSize, sz_seal_kw]
        have hBoolSz : Val.byteSize (.bool true)           = 1  := rfl
        have h1 : 1 ≤ B := by omega
        have h2 : Val.byteSize (.digest D) ≤ B - 1 := by omega
        have h3 : Val.byteSize (Val.map kvs) ≤ B - 1 - Val.byteSize (.digest D) := by omega
        have h4 : Val.byteSize (.kw ":issuer") ≤ rem0 := by omega
        have h5 : Val.byteSize (.kw ":issuer") + Val.byteSize (.bool true) ≤ rem0 := by omega
        let rem1 := rem0 - (Val.byteSize (.kw ":issuer") + Val.byteSize (.bool true))
        have h6 : Val.byteSize (.kw ":subject") ≤ rem1 := by omega
        have h7 : Val.byteSize (.kw ":subject") + Val.byteSize (.bool true) ≤ rem1 := by omega
        let rem2 := rem1 - (Val.byteSize (.kw ":subject") + Val.byteSize (.bool true))
        have h8 : Val.byteSize (.kw ":ephemeral-key") ≤ rem2 := by omega
        have h9 : Val.byteSize (.kw ":ephemeral-key") + Val.byteSize (.bool true) ≤ rem2 := by omega
        let rem3 := rem2 - (Val.byteSize (.kw ":ephemeral-key") + Val.byteSize (.bool true))
        have hc1 : Val.byteSize (.kw ":seal-ok") ≤ rem3 := by omega
        have hc2 : Val.byteSize (.kw ":seal-ok") + Val.byteSize (.bool true) ≤ rem3 := by omega
        have hc3 : Val.byteSize (.bool true) ≤ rem3 - (Val.byteSize (.kw ":seal-ok") + Val.byteSize (.bool true)) := by omega
        have hc4 : Val.byteSize (.kw ":seal-ok") + Val.byteSize (.bool true) + Val.byteSize (.bool true) + Val.byteSize (.bool true) ≤ rem3 := by omega
        let rem4 := rem3 - (Val.byteSize (.kw ":seal-ok") + Val.byteSize (.bool true) + Val.byteSize (.bool true) + Val.byteSize (.bool true))
        have hc8 : Val.byteSize (.kw ":issuer") ≤ rem4 := by omega
        have hc9 : Val.byteSize (.kw ":issuer") + Val.byteSize (.str issuer) ≤ rem4 := by omega
        let rem5 := rem4 - (Val.byteSize (.kw ":issuer") + Val.byteSize (.str issuer))
        have hc10 : Val.byteSize (.kw ":subject") ≤ rem5 := by omega
        have hc11 : Val.byteSize (.kw ":subject") + Val.byteSize (.str subject) ≤ rem5 := by omega
        let rem6 := rem5 - (Val.byteSize (.kw ":subject") + Val.byteSize (.str subject))
        have hc12 : Val.byteSize (.kw ":ephemeral-key") ≤ rem6 := by omega
        have hc13 : Val.byteSize (.kw ":ephemeral-key") + Val.byteSize (.str ephKey) ≤ rem6 := by omega
        have hc14 :
            (Val.byteSize (.kw ":issuer") + Val.byteSize (.str issuer) +
              (Val.byteSize (.kw ":subject") + Val.byteSize (.str subject) +
                (Val.byteSize (.kw ":ephemeral-key") + Val.byteSize (.str ephKey)))) +
            Val.byteSize expected ≤ rem4 := by omega
        dsimp only [rem0, rem1, rem2, rem3, rem4, rem5, rem6] at h4 h5 h6 h7 h8 h9 hc1 hc2 hc3 hc4 hc8 hc9 hc10 hc11 hc12 hc13 hc14
        simp only [oidcPasskeyVerifierAst, evalTop, evalExpr, evalList,
                   lookup_mapHas_w24, lookup_mapGet_w24, lookup_valEq_w24,
                   primMapHas, primMapGet, primValEq, modeAllows,
                   Bool.not_true, Bool.false_eq_true, extractDataVals, chargeBytes,
                   RVal.isTruthy, List.length_cons, List.length_nil,
                   List.reverse_cons, List.reverse_nil, List.nil_append, List.cons_append,
                   List.getElem?_cons_zero, List.getElem?_cons_succ, beq_self_eq_true,
                   Nat.zero_add, Nat.add_zero, Nat.sub_zero, Nat.reduceSub, Nat.reduceAdd,
                   gt_iff_lt, Nat.reduceLT,
                   hIss, hSub, hEph, hSeal, Option.isSome_some, Option.getD_some,
                   decide_true, expected,
                   h1, h2, h3, h4, h5, h6, h7, h8, h9,
                   hc1, hc2, hc3, hc4, hc8, hc9, hc10, hc11, hc12, hc13, hc14,
                   ↓reduceIte]
    | _ => exact False.elim hmLu
  constructor
  · apply hRun cleanMap (by omega)
    have h1 : Val.kw ":subject" ≠ Val.kw ":issuer" := by decide
    have h2 : Val.kw ":ephemeral-key" ≠ Val.kw ":issuer" := by decide
    have h3 : Val.kw ":ephemeral-key" ≠ Val.kw ":subject" := by decide
    have h4 : Val.kw ":seal-ok" ≠ Val.kw ":issuer" := by decide
    have h5 : Val.kw ":seal-ok" ≠ Val.kw ":subject" := by decide
    have h6 : Val.kw ":seal-ok" ≠ Val.kw ":ephemeral-key" := by decide
    simp [cleanMap, Val.lookupMap, h1, h2, h3, h4, h5, h6]
  · apply hRun spoofedMap (by omega)
    have hp1 : Val.kw ":issuer" ≠ Val.kw ":person" := by decide
    have hp2 : Val.kw ":issuer" ≠ Val.kw ":target-lane" := by decide
    have hp3 : Val.kw ":subject" ≠ Val.kw ":person" := by decide
    have hp4 : Val.kw ":subject" ≠ Val.kw ":target-lane" := by decide
    have hp5 : Val.kw ":subject" ≠ Val.kw ":issuer" := by decide
    have hp6 : Val.kw ":ephemeral-key" ≠ Val.kw ":person" := by decide
    have hp7 : Val.kw ":ephemeral-key" ≠ Val.kw ":target-lane" := by decide
    have hp8 : Val.kw ":ephemeral-key" ≠ Val.kw ":issuer" := by decide
    have hp9 : Val.kw ":ephemeral-key" ≠ Val.kw ":subject" := by decide
    have hp10 : Val.kw ":seal-ok" ≠ Val.kw ":person" := by decide
    have hp11 : Val.kw ":seal-ok" ≠ Val.kw ":target-lane" := by decide
    have hp12 : Val.kw ":seal-ok" ≠ Val.kw ":issuer" := by decide
    have hp13 : Val.kw ":seal-ok" ≠ Val.kw ":subject" := by decide
    have hp14 : Val.kw ":seal-ok" ≠ Val.kw ":ephemeral-key" := by decide
    simp [spoofedMap, Val.lookupMap, hp1, hp2, hp3, hp4, hp5, hp6, hp7, hp8, hp9,
          hp10, hp11, hp12, hp13, hp14]

/-- Unsealed assertion (`:seal-ok = false`) is rejected by `oidcPasskeyVerifierAst` with `.fail`. -/
theorem oidcPasskeyVerifierAst_rejects_unsealed (ctx : PrimContext) (D : Digest) :
    let badMap := Val.map
      [ (.kw ":issuer",        .str "https://idp.example")
      , (.kw ":subject",       .str "sub-1")
      , (.kw ":ephemeral-key", .str "eph-1")
      , (.kw ":seal-ok",       .bool false) ]
    let B := 256 + 4 * (Val.byteSize (.digest D) + Val.byteSize badMap)
    (evalTop corePrimitives .tool ctx 128 B []
      (.callE oidcPasskeyVerifierAst [.lit (.digest D), .lit badMap])).outcome =
    .fail (.str "invalid-auth-seal") := by
  intro badMap B
  have h1 : 1 ≤ B := by omega
  have h2 : Val.byteSize (.digest D) ≤ B - 1 := by omega
  have h3 : Val.byteSize badMap ≤ B - 1 - Val.byteSize (.digest D) := by omega
  have hIss  : Val.lookupMap (.kw ":issuer")
      [(.kw ":issuer", .str "https://idp.example"), (.kw ":subject", .str "sub-1"),
       (.kw ":ephemeral-key", .str "eph-1"), (.kw ":seal-ok", .bool false)] =
      some (.str "https://idp.example") := by decide
  have hSub  : Val.lookupMap (.kw ":subject")
      [(.kw ":issuer", .str "https://idp.example"), (.kw ":subject", .str "sub-1"),
       (.kw ":ephemeral-key", .str "eph-1"), (.kw ":seal-ok", .bool false)] =
      some (.str "sub-1") := by decide
  have hEph  : Val.lookupMap (.kw ":ephemeral-key")
      [(.kw ":issuer", .str "https://idp.example"), (.kw ":subject", .str "sub-1"),
       (.kw ":ephemeral-key", .str "eph-1"), (.kw ":seal-ok", .bool false)] =
      some (.str "eph-1") := by decide
  have hSeal : Val.lookupMap (.kw ":seal-ok")
      [(.kw ":issuer", .str "https://idp.example"), (.kw ":subject", .str "sub-1"),
       (.kw ":ephemeral-key", .str "eph-1"), (.kw ":seal-ok", .bool false)] =
      some (.bool false) := by decide
  have hne : Val.bool false ≠ Val.bool true := by decide
  let rem0 := B - 1 - (Val.byteSize (.digest D) + Val.byteSize badMap)
  have hRem0   : rem0 ≥ 200 := by omega
  have hKwIss  : Val.byteSize (.kw ":issuer")        = 8  := by simp [Val.byteSize, sz_iss_kw]
  have hKwSub  : Val.byteSize (.kw ":subject")       = 9  := by simp [Val.byteSize, sz_sub_kw]
  have hKwEph  : Val.byteSize (.kw ":ephemeral-key") = 15 := by simp [Val.byteSize, sz_eph_kw]
  have hKwSeal : Val.byteSize (.kw ":seal-ok")       = 9  := by simp [Val.byteSize, sz_seal_kw]
  have hFailSz : Val.byteSize (.str "invalid-auth-seal") = 18 := by simp [Val.byteSize, sz_fail1]
  have hBoolT  : Val.byteSize (.bool true)  = 1 := rfl
  have hBoolF  : Val.byteSize (.bool false) = 1 := rfl
  have h4 : Val.byteSize (.kw ":issuer") ≤ rem0 := by omega
  have h5 : Val.byteSize (.kw ":issuer") + Val.byteSize (.bool true) ≤ rem0 := by omega
  let rem1 := rem0 - (Val.byteSize (.kw ":issuer") + Val.byteSize (.bool true))
  have h6 : Val.byteSize (.kw ":subject") ≤ rem1 := by omega
  have h7 : Val.byteSize (.kw ":subject") + Val.byteSize (.bool true) ≤ rem1 := by omega
  let rem2 := rem1 - (Val.byteSize (.kw ":subject") + Val.byteSize (.bool true))
  have h8 : Val.byteSize (.kw ":ephemeral-key") ≤ rem2 := by omega
  have h9 : Val.byteSize (.kw ":ephemeral-key") + Val.byteSize (.bool true) ≤ rem2 := by omega
  let rem3 := rem2 - (Val.byteSize (.kw ":ephemeral-key") + Val.byteSize (.bool true))
  have hb1 : Val.byteSize (.kw ":seal-ok") ≤ rem3 := by omega
  have hb2 : Val.byteSize (.kw ":seal-ok") + Val.byteSize (.bool false) ≤ rem3 := by omega
  have hb3 : Val.byteSize (.bool true) ≤ rem3 - (Val.byteSize (.kw ":seal-ok") + Val.byteSize (.bool false)) := by omega
  have hb4 : Val.byteSize (.kw ":seal-ok") + Val.byteSize (.bool false) + Val.byteSize (.bool true) + Val.byteSize (.bool false) ≤ rem3 := by omega
  have hb5 : Val.byteSize (.str "invalid-auth-seal") ≤
      rem3 - (Val.byteSize (.kw ":seal-ok") + Val.byteSize (.bool false) + Val.byteSize (.bool true) + Val.byteSize (.bool false)) := by omega
  dsimp only [rem0, rem1, rem2, rem3] at h4 h5 h6 h7 h8 h9 hb1 hb2 hb3 hb4 hb5
  dsimp only [badMap] at h3 h4 h5 h6 h7 h8 h9 hb1 hb2 hb3 hb4 hb5 ⊢
  simp only [oidcPasskeyVerifierAst, evalTop, evalExpr, evalList,
             lookup_mapHas_w24, lookup_mapGet_w24, lookup_valEq_w24,
             primMapHas, primMapGet, primValEq, modeAllows,
             Bool.not_true, Bool.false_eq_true, extractDataVals, chargeBytes,
             RVal.isTruthy, List.length_cons, List.length_nil,
             List.reverse_cons, List.reverse_nil, List.nil_append, List.cons_append,
             List.getElem?_cons_zero, beq_self_eq_true,
             Nat.zero_add, Nat.add_zero, Nat.sub_zero, Nat.reduceSub, Nat.reduceAdd,
             gt_iff_lt, Nat.reduceLT,
             hIss, hSub, hEph, hSeal, Option.isSome_some, Option.getD_some,
             h1, h2, h3, h4, h5, h6, h7, h8, h9, hb1, hb2, hb3, hb4, hb5,
             hne, decide_false, ↓reduceIte]

/-! ## §2. Self-Owned Personal-Lane Trust Binding & Impersonation Impossibility -/

/-- Exact 4-tuple output of any `:base` sign-in verifier (never names a Softland person/lane!). -/
structure VerifierOutput where
  verifierDigest : Digest
  issuer         : String
  subject        : String
  ephemeralKey   : PubKey
deriving DecidableEq, Repr, BEq, Inhabited

/-- Self-owned trust binding recorded on a person's OWN personal lane. -/
structure TrustedBinding where
  verifierDigest : Digest
  issuer         : String
  subject        : String
deriving DecidableEq, Repr, BEq, Inhabited

/-- Personal lane authentication state (strictly self-owned; `:base` owners have zero write power here). -/
structure PersonalLaneAuthState where
  owner           : PrincipalId
  gov             : LaneGovState
  trustedBindings : List TrustedBinding
  usedRequestIds  : List String

/-- Operator-sealed sign-in request carrying the verifier output and a single-use request nonce. -/
structure SignInAttempt where
  requestId : String
  output    : VerifierOutput
  opSeal    : OperatorSeal
  expiresAt : Nat
deriving DecidableEq, Repr, BEq, Inhabited

/-- Personal lane gate check for accepting a `:base` sign-in attempt:
    1. Valid operator seal,
    2. Request nonce never previously consumed,
    3. Verifier digest `D` is currently active in `:base/:policy` at `bp`,
    4. `(D, issuer, subject)` is explicitly listed in the person's OWN `trustedBindings`! -/
def personalLaneAcceptsSignIn [SigVerifier PubKey Digest Sig]
    (opPubKey : PubKey) (policy : BaseVerifierPolicy) (bp : BasePoint)
    (st : PersonalLaneAuthState) (req : SignInAttempt) : Bool :=
  (req.opSeal.opPubKey == opPubKey) &&
  SigVerifier.verify opPubKey req.opSeal.payloadDigest req.opSeal.sig &&
  !listHas req.requestId st.usedRequestIds &&
  policy bp req.output.verifierDigest &&
  listHas ⟨req.output.verifierDigest, req.output.issuer, req.output.subject⟩ st.trustedBindings

/-- Mint a Waist-1 cross-lane `SessionLease` and record `req.requestId` as consumed upon acceptance. -/
def tryMintSession [SigVerifier PubKey Digest Sig]
    (opPubKey : PubKey) (policy : BaseVerifierPolicy) (bp : BasePoint)
    (st : PersonalLaneAuthState) (req : SignInAttempt) (sessionId : String) :
    Option (PersonalLaneAuthState × SessionLease) :=
  if personalLaneAcceptsSignIn opPubKey policy bp st req then
    let st' := { st with usedRequestIds := req.requestId :: st.usedRequestIds }
    let lease : SessionLease :=
      { sessionId      := sessionId
      , principal      := st.owner
      , ephemeralKey   := req.output.ephemeralKey
      , verifierDigest := req.output.verifierDigest
      , mintedAt       := bp
      , expiresAt      := req.expiresAt
      , opSeal         := req.opSeal }
    some (st', lease)
  else
    none

/-- **W2.4 Theorem 1 (`:base` Owners Cannot Impersonate a Personal Lane):**
    Even if hostile `:base` owners publish ANY malicious verifier bundle `D_evil` and set
    `:base`'s policy `policyEvil := fun _ _ => true` (trusting EVERY verifier!), and even if
    they obtain a valid operator seal for ANY `(D_evil, issuer, subject, ephKey)`, login to
    `personalLane` ALWAYS FAILS whenever `(D_evil, issuer, subject)` was not explicitly added
    to `personalLane.trustedBindings` by the person herself! -/
theorem base_owners_cannot_impersonate_personal_lane [SigVerifier PubKey Digest Sig]
    (opPubKey : PubKey) (hostilePolicy : BaseVerifierPolicy) (bp : BasePoint)
    (st : PersonalLaneAuthState) (req : SignInAttempt) (sessionId : String)
    (huntrusted : ⟨req.output.verifierDigest, req.output.issuer, req.output.subject⟩ ∉ st.trustedBindings) :
    personalLaneAcceptsSignIn opPubKey hostilePolicy bp st req = false ∧
    tryMintSession opPubKey hostilePolicy bp st req sessionId = none := by
  have hFalse : listHas ⟨req.output.verifierDigest, req.output.issuer, req.output.subject⟩
      st.trustedBindings = false :=
    (listHas_false_iff _ _).2 huntrusted
  have hAcc : personalLaneAcceptsSignIn opPubKey hostilePolicy bp st req = false := by
    simp [personalLaneAcceptsSignIn, hFalse]
  exact ⟨hAcc, by simp [tryMintSession, hAcc]⟩

/-- **W2.4 Theorem 2 (Single-Use Request Nonce Replay Protection):**
    Once `tryMintSession` succeeds for `req`, replaying `req` (or any request reusing `req.requestId`)
    is unconditionally rejected. -/
theorem signIn_request_nonce_no_replay [SigVerifier PubKey Digest Sig]
    (opPubKey : PubKey) (policy : BaseVerifierPolicy) (bp : BasePoint)
    (st st' : PersonalLaneAuthState) (req reqReplay : SignInAttempt)
    (sid1 sid2 : String) (lease : SessionLease)
    (hmint : tryMintSession opPubKey policy bp st req sid1 = some (st', lease))
    (hsameNonce : reqReplay.requestId = req.requestId) :
    tryMintSession opPubKey policy bp st' reqReplay sid2 = none := by
  unfold tryMintSession at hmint
  split at hmint
  · injection hmint with hp
    injection hp with hst _
    subst hst
    have hused : listHas reqReplay.requestId (req.requestId :: st.usedRequestIds) = true := by
      simp [listHas, hsameNonce]
    simp [tryMintSession, personalLaneAcceptsSignIn, hused]
  · cases hmint

/-- **W2.4 Theorem 3 (Revoking Verifier `D` Kills Active Sessions Minted by `D` While Leaving `:core-key` Governance Untouched):**
    Composes W2.4 session minting with Waist-1 `Governance.revoke_verifier_invalidates_active_sessions`
    and `Governance.revoke_verifier_leaves_core_key_governance_untouched`:
    1. Every `SessionLease` minted from a `SignInAttempt` using verifier `D` carries `lease.verifierDigest = D`.
    2. Once `:base` revokes `D` at policy point `bp'` (`policy bp' D = false`), that active session
       fails `sessionValidAt` IMMEDIATELY (even before `lease.expiresAt`!).
    3. Meanwhile, `:core-key` governance transitions on the person's lane remain 100% unaffected! -/
theorem revoking_verifier_kills_minted_sessions [SigVerifier PubKey Digest Sig]
    (opPubKey : PubKey) (policy : BaseVerifierPolicy) (bp bp' : BasePoint) (now : Nat)
    (st st' : PersonalLaneAuthState) (req : SignInAttempt) (sid : String)
    (lease : SessionLease) (D : Digest)
    (hD : req.output.verifierDigest = D)
    (hmint : tryMintSession opPubKey policy bp st req sid = some (st', lease))
    (hrevoked : policy bp' D = false) :
    lease.verifierDigest = D ∧
    sessionValidAt opPubKey policy bp' now lease = false ∧
    (∀ (op : GovOp) (d : Digest) (approvals : List GovApproval) (gov' : LaneGovState),
      ({ gov := st'.gov, basePoint := bp', policy := policy } : LaneWithPolicy).govStep op d approvals gov' ↔
      ({ gov := st'.gov, basePoint := bp,  policy := policy } : LaneWithPolicy).govStep op d approvals gov') := by
  have hLeaseD : lease.verifierDigest = D := by
    unfold tryMintSession at hmint
    split at hmint
    · injection hmint with hp
      injection hp with _ hL
      subst hL
      exact hD
    · cases hmint
  refine ⟨hLeaseD,
          revoke_verifier_invalidates_active_sessions opPubKey policy bp' now lease D hLeaseD hrevoked,
          fun op d approvals gov' =>
            revoke_verifier_leaves_core_key_governance_untouched
              ⟨st'.gov, bp, policy⟩ bp' policy op d approvals gov'⟩

/-! ## §3. `:base` Day-1 `2k > n` Majority Threshold Seed & Quorum Intersection Theorem -/

/-- `:base`'s day-1 default governance threshold seeded onto newly created multi-owner lanes
    (evaluated natively by Waist 1's fixed governance path — zero `:base` code executed!). -/
def baseDefaultGovThreshold : GovThreshold := .majority

def seedLaneGovState (laneId : LaneId) (owners : List OwnerPrincipalId)
    (coreKeys : OwnerPrincipalId → List PubKey) (reservedRoom : Nat) : LaneGovState :=
  { laneId           := laneId
  , closed           := false
  , owners           := dedupOwners owners
  , threshold        := baseDefaultGovThreshold
  , coreKeys         := coreKeys
  , groupSnapshots   := fun _ => none
  , reservedRoom     := max reservedRoom 1
  , lastClockTick    := 0
  , pendingChallenge := none }

private theorem nodup_subset_length_le {α : Type} [DecidableEq α] :
    ∀ (xs ys : List α), xs.Nodup → (∀ a ∈ xs, a ∈ ys) → xs.length ≤ ys.length
  | [], _, _, _ => Nat.zero_le _
  | x :: xs, ys, hnd, hsub => by
      have hx_in_ys : x ∈ ys := hsub x (List.mem_cons_self ..)
      have hx_not_xs : x ∉ xs := (List.nodup_cons.1 hnd).1
      have hnd_xs : xs.Nodup := (List.nodup_cons.1 hnd).2
      have hsub' : ∀ a ∈ xs, a ∈ ys.erase x := by
        intro a ha
        have hne : a ≠ x := fun h => hx_not_xs (h ▸ ha)
        exact (List.mem_erase_of_ne hne).2 (hsub a (List.mem_cons_of_mem x ha))
      have hih := nodup_subset_length_le xs (ys.erase x) hnd_xs hsub'
      have herase : (ys.erase x).length + 1 = ys.length := by
        have h1 := List.length_erase_of_mem hx_in_ys
        have hpos : ys.length ≥ 1 := by
          cases ys with
          | nil => cases hx_in_ys
          | cons _ _ => simp
        omega
      simp only [List.length_cons]
      omega

private theorem disjoint_nodup_subsets_sum_le {α : Type} [DecidableEq α] :
    ∀ (a b u : List α),
      a.Nodup → b.Nodup →
      (∀ x ∈ a, x ∈ u) →
      (∀ x ∈ b, x ∈ u) →
      (∀ x ∈ a, x ∉ b) →
      a.length + b.length ≤ u.length
  | [], b, u, _, hndB, _, hsubB, _ => by
      simpa using nodup_subset_length_le b u hndB hsubB
  | x :: xs, b, u, hndA, hndB, hsubA, hsubB, hdisj => by
      have hx_in_u : x ∈ u := hsubA x (List.mem_cons_self ..)
      have hx_not_xs : x ∉ xs := (List.nodup_cons.1 hndA).1
      have hnd_xs : xs.Nodup := (List.nodup_cons.1 hndA).2
      have hx_not_b : x ∉ b := hdisj x (List.mem_cons_self ..)
      have hsub_xs : ∀ y ∈ xs, y ∈ u.erase x := by
        intro y hy
        have hne : y ≠ x := fun h => hx_not_xs (h ▸ hy)
        exact (List.mem_erase_of_ne hne).2 (hsubA y (List.mem_cons_of_mem x hy))
      have hsub_b : ∀ y ∈ b, y ∈ u.erase x := by
        intro y hy
        have hne : y ≠ x := fun h => hx_not_b (h ▸ hy)
        exact (List.mem_erase_of_ne hne).2 (hsubB y hy)
      have hdisj_xs : ∀ y ∈ xs, y ∉ b := fun y hy => hdisj y (List.mem_cons_of_mem x hy)
      have hih := disjoint_nodup_subsets_sum_le xs b (u.erase x) hnd_xs hndB hsub_xs hsub_b hdisj_xs
      have herase : (u.erase x).length + 1 = u.length := by
        have h1 := List.length_erase_of_mem hx_in_u
        have hpos : u.length ≥ 1 := by
          cases u with
          | nil => cases hx_in_u
          | cons _ _ => simp
        omega
      simp only [List.length_cons]
      omega

/-- **W2.4 Theorem 4 (`2k > n` Majority Quorum Intersection Theorem):**
    Under `:base`'s day-1 `baseDefaultGovThreshold` (`2k > n`), ANY two distinct-owner
    quorums `q1, q2 ⊆ owners` MUST share at least one common `OwnerPrincipalId` —
    making conflicting simultaneous governance decisions and split-brain coups impossible! -/
theorem majority_quorums_must_intersect
    (owners q1 q2 : List OwnerPrincipalId)
    (hnd1 : q1.Nodup) (hnd2 : q2.Nodup)
    (hsub1 : ∀ o ∈ q1, o ∈ owners) (hsub2 : ∀ o ∈ q2, o ∈ owners)
    (hq1 : baseDefaultGovThreshold.satisfied q1.length owners.length = true)
    (hq2 : baseDefaultGovThreshold.satisfied q2.length owners.length = true) :
    ∃ common : OwnerPrincipalId, common ∈ q1 ∧ common ∈ q2 := by
  simp only [baseDefaultGovThreshold, GovThreshold.satisfied, decide_eq_true_eq] at hq1 hq2
  by_cases hInt : q1.any (fun o => listHas o q2) = true
  · rw [List.any_eq_true] at hInt
    rcases hInt with ⟨o, ho1, ho2b⟩
    exact ⟨o, ho1, (listHas_iff o q2).1 ho2b⟩
  · have hDisj : ∀ o ∈ q1, o ∉ q2 := by
      intro o ho1 ho2
      have hb : listHas o q2 = true := (listHas_iff o q2).2 ho2
      have hany : q1.any (fun x => listHas x q2) = true :=
        List.any_eq_true.2 ⟨o, ho1, hb⟩
      exact hInt hany
    have hsum := disjoint_nodup_subsets_sum_le q1 q2 owners hnd1 hnd2 hsub1 hsub2 hDisj
    omega

/-- `:base`'s seeded majority threshold satisfies S73 (blocks solo owner when `n ≥ 2`) and blocks 2-of-5 coups. -/
theorem base_default_majority_blocks_solo_and_2of5
    (s : LaneGovState) (signers : List OwnerPrincipalId)
    (hth : s.threshold = baseDefaultGovThreshold) :
    (s.owners.length ≥ 2 → signers.length ≤ 1 → ¬ floorStructuralQuorumMet s signers) ∧
    (s.owners.length = 5 → signers.length ≤ 2 → ¬ floorStructuralQuorumMet s signers) := by
  constructor
  · intro hn hsig hq
    have hsat := hq.2.2.1
    rw [hth] at hsat
    simp [baseDefaultGovThreshold, GovThreshold.satisfied] at hsat
    omega
  · intro hn hsig
    exact majority_blocks_2_of_5_coup s signers hth hn hsig

end SoftlandWaist.Waist2
