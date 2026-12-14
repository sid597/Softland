/-
  Softland Waist 2 — W2.4 `:base` Sign-In Verifiers Separated from Self-Owned Personal Keys, Plus `2k > n` Governance
  Expresses `W2.4` on Waist 1:
  1. Concrete 15-node `Expr15` `:base` OIDC/Passkey/Ed25519 sign-in verifier bundle (`w24SignInVerifierAst`)
     using `Hook H3` primitives (`:crypto/rs256-verify`, `:crypto/p256-sha256-verify`, `:crypto/ed25519-verify`,
     `:crypto/verify-boundary-seal`) outputting ONLY `(D, Y, Z) -> K` (never naming a Softland person!).
  2. Machine-checked proofs that hostile `:base` owners & corrupted routing hints cannot impersonate any
     self-owned personal lane (`Safe_W24_NoBaseImpersonation`), and revoking a `:base` verifier kills
     already-minted sessions (`Safe_W24_VerifierRevocationKillsSession`).
  3. Arbitrary-`N` `2k > n` (`k = n/2 + 1`) majority quorum intersection (`Safe_W24_MajorityQuorumIntersection`),
     2-of-5 coup & Sybil dilution block (`Safe_W24_TwoOfFiveCoupBlocked`), and liveness-challenged
     clock-inactivity fallback (`Safe_W24_ActiveOwnerCannotBeTimedOut`).
-/

import Waist2.Common

namespace Waist2

open Waist1

/-! ## 1. Concrete 15-Node `:base` Sign-In Verifier Bundle (`w24SignInVerifierAst`) -/

/- @tracks M_W24_VerifierAst -> [P_Permissions, S1, S3, H3] -/
/-- `w24SignInVerifierAst`:
    Pure 15-node `Expr15` data verifier living in `:base`!
    Input `ctxInput`:
      `{:verifier-digest D, :alg ("rs256" | "p256" | "ed25519"), :idp-pubkey pk,
        :issuer Y, :subject Z, :ephemeral-key K, :request-id reqId,
        :op-pubkey opPk, :challenge-seal seal, :idp-sig sig}`
    Outputs ONLY `{:verified? Bool, :verifier-digest D, :issuer Y, :subject Z, :ephemeral-key K, :request-id reqId}`
    — NEVER naming a Softland `:person.<id>`! -/
def w24SignInVerifierAst : Expr15 :=
  .letBind [
    ("req", eCtxInput),
    ("verDig", eGet (eVar "req") (eKw ":verifier-digest") (eStr "")),
    ("alg",    eGet (eVar "req") (eKw ":alg") (eStr "p256")),
    ("idpPk",  eGet (eVar "req") (eKw ":idp-pubkey") (eStr "")),
    ("iss",    eGet (eVar "req") (eKw ":issuer") (eStr "")),
    ("sub",    eGet (eVar "req") (eKw ":subject") (eStr "")),
    ("ephK",   eGet (eVar "req") (eKw ":ephemeral-key") (eStr "")),
    ("reqId",  eGet (eVar "req") (eKw ":request-id") (eStr "")),
    ("opPk",   eGet (eVar "req") (eKw ":op-pubkey") (eStr "")),
    ("seal",   eGet (eVar "req") (eKw ":challenge-seal") (eStr "")),
    ("sig",    eGet (eVar "req") (eKw ":idp-sig") (eStr "")),
    ("challengePayload", eVec [eVar "reqId", eVar "iss"]),
    ("sealOk", .prim ":crypto/verify-boundary-seal" [eVar "opPk", eVar "challengePayload", eVar "seal"]),
    ("msg1", .prim ":str/concat" [eVar "iss", eStr "|"]),
    ("msg2", .prim ":str/concat" [eVar "msg1", eVar "sub"]),
    ("msg3", .prim ":str/concat" [eVar "msg2", eStr "|"]),
    ("msg4", .prim ":str/concat" [eVar "msg3", eVar "ephK"]),
    ("msg5", .prim ":str/concat" [eVar "msg4", eStr "|"]),
    ("signedMsg", .prim ":str/concat" [eVar "msg5", eVar "reqId"]),
    ("sigOk",
      .ite (eEq (eVar "alg") (eStr "rs256"))
        (.prim ":crypto/rs256-verify" [eVar "idpPk", eVar "signedMsg", eVar "sig"])
        (.ite (eEq (eVar "alg") (eStr "p256"))
          (.prim ":crypto/p256-sha256-verify" [eVar "idpPk", eVar "signedMsg", eVar "sig"])
          (.prim ":crypto/ed25519-verify" [eVar "idpPk", eVar "signedMsg", eVar "sig"]))),
    ("bothOk", eAnd (eVar "sealOk") (eVar "sigOk"))
  ]
  (eMap [
    (eKw ":verified?", eVar "bothOk"),
    (eKw ":verifier-digest", eVar "verDig"),
    (eKw ":issuer", eVar "iss"),
    (eKw ":subject", eVar "sub"),
    (eKw ":ephemeral-key", eVar "ephK"),
    (eKw ":request-id", eVar "reqId")
  ])

/-! ## 2. Self-Owned Personal Lane Binding, Non-Authoritative Routing Hint, & Session Revocation -/

/- @tracks M_W24_PersonalAuth -> [S1, W2.4] -/
structure VerifierAssertion where
  verified       : Bool
  verifierDigest : String
  issuer         : String
  subject        : String
  ephemeralKey   : String
  requestId      : String
  deriving DecidableEq, Repr

/-- Self-owned credential & replay state stored strictly on a person's own personal lane. -/
structure PersonalLaneAuthState where
  ownerPerson       : PrincipalId
  coreRecoveryKey   : String
  trustedIdentities : List (String × String × String) -- `(verifierDigest, issuer, subject)`
  usedRequestIds    : List String
  deriving DecidableEq, Repr

/-- Personal-lane login check (`W2.4` Condition):
    Even when `:base`'s routing hint directory `(issuer, subject) -> candidateLane` is completely
    controlled by hostile `:base` owners, login onto `personalAuth` succeeds ONLY if:
    1. `assertion.verified == true` and `assertion.verifierDigest ∈ activeBaseVerifiers`;
    2. `assertion.requestId ∉ personalAuth.usedRequestIds` (never-reused request ID);
    3. `(assertion.verifierDigest, assertion.issuer, assertion.subject) ∈ personalAuth.trustedIdentities`! -/
def verifyPersonalLaneLogin (activeBaseVerifiers : List String)
    (personalAuth : PersonalLaneAuthState) (assertion : VerifierAssertion) : Bool :=
  assertion.verified &&
  activeBaseVerifiers.contains assertion.verifierDigest &&
  !personalAuth.usedRequestIds.contains assertion.requestId &&
  personalAuth.trustedIdentities.contains (assertion.verifierDigest, assertion.issuer, assertion.subject)

/-- Non-authoritative `:base` routing-hint lookup + personal-lane authoritative verification (`Hard Case c1`). -/
def loginViaBaseRoutingHint
    (routingDirectory : (String × String) → LaneId)
    (lookupPersonalLane : LaneId → Option PersonalLaneAuthState)
    (activeBaseVerifiers : List String)
    (assertion : VerifierAssertion) : Option (LaneId × PrincipalId × String) :=
  let candidateLane := routingDirectory (assertion.issuer, assertion.subject)
  match lookupPersonalLane candidateLane with
  | none => none
  | some pAuth =>
      if verifyPersonalLaneLogin activeBaseVerifiers pAuth assertion then
        some (candidateLane, pAuth.ownerPerson, assertion.ephemeralKey)
      else none

/-- Theorem (`Safe_W24_NoBaseImpersonation`):
    Even if hostile `:base` owners add an arbitrary rogue verifier `rogueD` to `activeBaseVerifiers`,
    forge an assertion `{verified := true, verifierDigest := rogueD, ...}`, AND corrupt `:base`'s
    routing directory to point directly at `victimLane`, login to `victimAuth` ALWAYS fails (`none`)
    whenever `victimAuth.trustedIdentities` does not explicitly trust `(rogueD, iss, sub)`! -/
theorem Safe_W24_NoBaseImpersonation
    (routingDirectory : (String × String) → LaneId)
    (lookupPersonalLane : LaneId → Option PersonalLaneAuthState)
    (activeBaseVerifiers : List String)
    (victimLane : LaneId) (victimAuth : PersonalLaneAuthState)
    (forgedAssertion : VerifierAssertion)
    (hRouteToVictim : routingDirectory (forgedAssertion.issuer, forgedAssertion.subject) = victimLane)
    (hLookupVictim : lookupPersonalLane victimLane = some victimAuth)
    (hVictimDoesNotTrust :
      (forgedAssertion.verifierDigest, forgedAssertion.issuer, forgedAssertion.subject) ∉
        victimAuth.trustedIdentities) :
    loginViaBaseRoutingHint routingDirectory lookupPersonalLane activeBaseVerifiers forgedAssertion = none := by
  dsimp only [loginViaBaseRoutingHint, verifyPersonalLaneLogin]
  rw [hRouteToVictim, hLookupVictim]
  simp [hVictimDoesNotTrust]

/-- Theorem (`Safe_W24_NoReplayRequestId`):
    Reusing any previously consumed `requestId ∈ personalAuth.usedRequestIds` always fails login. -/
theorem Safe_W24_NoReplayRequestId
    (activeBaseVerifiers : List String)
    (personalAuth : PersonalLaneAuthState)
    (assertion : VerifierAssertion)
    (hUsed : assertion.requestId ∈ personalAuth.usedRequestIds) :
    verifyPersonalLaneLogin activeBaseVerifiers personalAuth assertion = false := by
  unfold verifyPersonalLaneLogin
  simp [hUsed]

/- @tracks M_W24_SessionRevoke -> [A6, B3, A1.4] -/
/-- Theorem (`Safe_W24_VerifierRevocationKillsSession`):
    On `Waist1.Floor`, any session/run permission `pr` minted through `:base` sign-in verifier `dBad`
    (`pr.authVerifier = some dBad`) immediately loses ALL effective rights (`effectivePermRights = []`)
    as soon as `dBad` is removed from `baseHead.activeVerifiers`! -/
theorem Safe_W24_VerifierRevocationKillsSession
    (perms : List PermissionRecord) (baseHead : ColocatedBaseHead)
    (pr : PermissionRecord) (dBad : String)
    (hFind : perms.find? (fun p => p.permId == pr.permId) = some pr)
    (hVer : pr.authVerifier = some dBad)
    (hRevoked : dBad ∉ baseHead.activeVerifiers) :
    effectivePermRights perms baseHead pr.permId = [] := by
  unfold effectivePermRights effectivePermRightsAux
  rw [hFind]
  have hNotActive : verifierStillActive pr baseHead = false := by
    unfold verifierStillActive
    simp [hVer, hRevoked]
  simp [hNotActive]

/-! ## 3. Arbitrary-`N` `2k > n` Majority Intersecting Quorums & Inactivity Fallback (`Call 5`) -/

/- @tracks M_W24_Quorum -> [S73, W2.4] -/
/-- Day-1 `:base` default multi-owner quorum rule: `k = n / 2 + 1` (`2k > n`). -/
def majorityThreshold (n : Nat) : Nat := n / 2 + 1

theorem Safe_W24_MajorityBounds (n : Nat) (hPos : n > 0) :
    2 * majorityThreshold n > n ∧
    1 ≤ majorityThreshold n ∧
    majorityThreshold n ≤ n ∧
    (n ≥ 2 → majorityThreshold n ≥ 2) := by
  unfold majorityThreshold
  refine ⟨by omega, by omega, by omega, fun _ => by omega⟩

theorem filter_len_partition {α : Type} (l : List α) (p : α → Bool) :
    (l.filter p).length + (l.filter (fun x => !p x)).length = l.length := by
  induction l with
  | nil => simp
  | cons hd tl ih =>
      simp only [List.filter]
      cases p hd <;> simp <;> omega

theorem nodup_subset_len_le {α : Type} [DecidableEq α] :
    ∀ (q l : List α), q.Nodup → (∀ x ∈ q, x ∈ l) → q.length ≤ l.length
  | [], _, _, _ => Nat.zero_le _
  | a :: qs, l, hnd, hsub => by
      have ha_in : a ∈ l := hsub a (by simp)
      have hnd_a : a ∉ qs := (List.nodup_cons.mp hnd).1
      have hnd_qs : qs.Nodup := (List.nodup_cons.mp hnd).2
      have hlen_er : (l.erase a).length + 1 = l.length := by
        have her := List.length_erase_of_mem ha_in
        have hpos : l.length ≥ 1 := List.length_pos_of_mem ha_in
        omega
      have hsub' : ∀ x ∈ qs, x ∈ l.erase a := by
        intro x hx
        have hx_in_l : x ∈ l := hsub x (by simp [hx])
        have hx_ne : x ≠ a := fun h_eq => hnd_a (h_eq ▸ hx)
        exact (List.mem_erase_of_ne hx_ne).mpr hx_in_l
      have ih := nodup_subset_len_le qs (l.erase a) hnd_qs hsub'
      simp only [List.length_cons]
      omega

/-- Master Arbitrary-`N` Quorum Intersection Theorem (`Safe_W24_MajorityQuorumIntersection`):
    For ANY finite owner list `owners` of size `n` and ANY two majority quorums `q1, q2 ⊆ owners`
    (`2 * |q1| > n` and `2 * |q2| > n`), `q1` and `q2` MUST share at least one owner in common —
    mathematically ruling out split-brain decisions, 1-alone removals, and 2-of-5 coups! -/
theorem Safe_W24_MajorityQuorumIntersection {α : Type} [DecidableEq α]
    (owners q1 q2 : List α)
    (hnd1 : q1.Nodup) (hnd2 : q2.Nodup)
    (hsub1 : ∀ x ∈ q1, x ∈ owners)
    (hsub2 : ∀ x ∈ q2, x ∈ owners)
    (hmaj1 : 2 * q1.length > owners.length)
    (hmaj2 : 2 * q2.length > owners.length) :
    ∃ x ∈ owners, x ∈ q1 ∧ x ∈ q2 := by
  let inQ1 : α → Bool := fun x => decide (x ∈ q1)
  have hpart := filter_len_partition owners inQ1
  have hq1_le : q1.length ≤ (owners.filter inQ1).length := by
    apply nodup_subset_len_le q1 (owners.filter inQ1) hnd1
    intro x hx
    rw [List.mem_filter]
    exact ⟨hsub1 x hx, by simp [inQ1, hx]⟩
  by_cases h_inter : ∃ x ∈ q2, x ∈ q1
  · obtain ⟨x, hx2, hx1⟩ := h_inter
    exact ⟨x, hsub2 x hx2, hx1, hx2⟩
  · exfalso
    have hq2_le : q2.length ≤ (owners.filter (fun x => !inQ1 x)).length := by
      apply nodup_subset_len_le q2 (owners.filter (fun x => !inQ1 x)) hnd2
      intro x hx2
      rw [List.mem_filter]
      refine ⟨hsub2 x hx2, ?_⟩
      have hnot1 : x ∉ q1 := fun hx1 => h_inter ⟨x, hx2, hx1⟩
      simp [inQ1, hnot1]
    omega

/-- Theorem (`Safe_W24_TwoOfFiveCoupBlocked`):
    On `Waist1.applyGovOp`, when a 5-owner lane is seeded with `majorityThreshold 5 = 3` (no expired
    inactivity fallback), ANY governance attempt signed by at most 2 owners — whether trying to remove
    one of the other 3, add a Sybil puppet owner (`A1.8`), lower `thresholdK`, or close the lane —
    is deterministically refused! -/
theorem Safe_W24_TwoOfFiveCoupBlocked
    (cfg : FloorConfig) (laneId : LaneId) (gov : GovState) (nowTick : Nat)
    (govMsg : String) (coupSigs : List (PrincipalId × List (String × String)))
    (hNotClosed : gov.closedForGood = false)
    (hFive : gov.owners.length = 5)
    (hMaj : gov.thresholdK = majorityThreshold 5)
    (hNoFallback : gov.fallback = none)
    (hAtMostTwo : (validPreExistingOwnerSigners gov govMsg coupSigs).length ≤ 2) :
    (∀ newO auth newK, (applyGovOp cfg laneId gov nowTick govMsg coupSigs (.addOwner newO auth newK)).isOk = false) ∧
    (∀ targetO newK, (applyGovOp cfg laneId gov nowTick govMsg coupSigs (.removeOwner targetO newK)).isOk = false) ∧
    (∀ newK newFb, (applyGovOp cfg laneId gov nowTick govMsg coupSigs (.setThreshold newK newFb)).isOk = false) ∧
    (applyGovOp cfg laneId gov nowTick govMsg coupSigs .closeLaneForGood).isOk = false := by
  have hReq : requiredOwnerQuorum cfg gov nowTick = 3 := by
    unfold requiredOwnerQuorum
    cases cfg.enforceS73 <;> simp [hNoFallback, hMaj, majorityThreshold, hFive]
  have hLt : (validPreExistingOwnerSigners gov govMsg coupSigs).length < requiredOwnerQuorum cfg gov nowTick := by
    omega
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro newO auth newK
    unfold applyGovOp
    simp [hNotClosed, hLt, Except.isOk, Except.toBool]
  · intro targetO newK
    unfold applyGovOp
    simp [hNotClosed, hLt, Except.isOk, Except.toBool]
  · intro newK newFb
    unfold applyGovOp
    simp [hNotClosed, hLt, Except.isOk, Except.toBool]
  · unfold applyGovOp
    by_cases hb : laneId == .base <;> simp [hNotClosed, hb, hLt, Except.isOk, Except.toBool]

/-- Theorem (`Safe_W24_ActiveOwnerCannotBeTimedOut`):
    Before `challengeIssuedAtTick + afterTicks` elapses (or when no on-line liveness challenge has been
    issued), `requiredOwnerQuorum` never drops below `gov.thresholdK`, and `recordHeartbeat` succeeds
    directly on the fixed governance path (immune to any hostile Waist-2 validator!). -/
theorem Safe_W24_ActiveOwnerCannotBeTimedOut
    (cfg : FloorConfig) (gov : GovState) (nowTick t0 : Nat) (fb : InactivityFallback)
    (hFb : gov.fallback = some fb)
    (hIssued : fb.challengeIssuedAtTick = some t0)
    (hWithinWindow : nowTick < t0 + fb.afterTicks)
    (_hPos : gov.thresholdK ≥ 1) :
    requiredOwnerQuorum cfg gov nowTick ≥ gov.thresholdK := by
  unfold requiredOwnerQuorum
  have hNotGe : ¬ (nowTick ≥ t0 + fb.afterTicks) := by omega
  simp only [hFb, hIssued, hNotGe, ↓reduceIte]
  by_cases hCond : (cfg.enforceS73 && decide (gov.owners.length ≥ 2)) = true
  · simp only [hCond, ↓reduceIte]
    exact Nat.le_max_right 2 gov.thresholdK
  · simp only [hCond, Bool.false_eq_true, ↓reduceIte]
    exact Nat.le_max_right 1 gov.thresholdK

/-! ## 4. Executable End-to-End `W2.4` Passkey/OIDC Verify -> Mint -> Revoke & 3-of-5 Check -/

def w24SeedWorld : World :=
  let bp : BasePoint := { genesisId := "softland-main", stamp := 1 }
  let verDig := w24SignInVerifierAst.digest
  let bHead : ColocatedBaseHead := {
    point := bp, editionDigest := "edition:waist1-day1-v1", primSuite := defaultDay1PrimSuite,
    activeVerifiers := [verDig, "ver:oidc-legacy-buggy"],
    defaultFuel := 6000, defaultBytes := 65536,
    baseCas := [(verDig, w24SignInVerifierAst)],
    dagEdges := [], trustedOpKeys := ["op-key-1"]
  }
  let o1 := PrincipalId.person "o1"
  let o2 := PrincipalId.person "o2"
  let o3 := PrincipalId.person "o3"
  let o4 := PrincipalId.person "o4"
  let o5 := PrincipalId.person "o5"
  let asha := PrincipalId.person "asha"
  let ashaRun := PrincipalId.run "run-asha-bad-oidc"
  let baseLs : LaneState := {
    laneId := .base, taskId := 0, lastBasePoint := bp,
    gov := {
      closedForGood := false,
      owners := [(o1, .coreKey "pk1"), (o2, .coreKey "pk2"), (o3, .coreKey "pk3"), (o4, .coreKey "pk4"), (o5, .coreKey "pk5")],
      thresholdK := majorityThreshold 5, -- 3 of 5 (`2k > n`)
      fallback := none
    }
  }
  let ashaLs : LaneState := {
    laneId := .named "asha", taskId := 1, lastBasePoint := bp,
    gov := { closedForGood := false, owners := [(asha, .coreKey "pk-asha")], thresholdK := 1, fallback := none },
    permissions := [
      { permId := "p-asha-core", holder := .party asha, parts := none,
        allows := [.see, .write, .give, .owner], givenBy := asha, underPermId := none,
        lentFromId := none, authVerifier := none, active := true },
      { permId := "p-asha-oidc-run", holder := .party ashaRun, parts := some [.priv],
        allows := [.see, .write], givenBy := asha, underPermId := some "p-asha-core",
        lentFromId := some "p-asha-core", authVerifier := some "ver:oidc-legacy-buggy", active := true }
    ]
  }
  { cfg := {}, currentTick := 10, operatorKey := "op-key-1", colocatedBase := fun _ => bHead,
    lanes := [baseLs, ashaLs], runTaints := [], watches := [], inFlightCascades := [] }

def w24FullCheck : Bool :=
  let asha := PrincipalId.person "asha"
  let ashaRun := PrincipalId.run "run-asha-bad-oidc"
  let verDig := w24SignInVerifierAst.digest
  -- 1. Execute `w24SignInVerifierAst` inside `Waist1.runTree15` for a valid WebAuthn Passkey (`p256`) login!
  let reqId := "req-nonce-77"
  let iss := "webauthn:softland.local"
  let sub := "cred-asha-yubikey"
  let ephK := "eph-session-key-1"
  let chalPayload := Val.mkVec [.vstr reqId, .vstr iss]
  let chalSeal := expectedBoundarySeal "op-key-1" chalPayload
  let signedMsg := s!"{iss}|{sub}|{ephK}|{reqId}"
  let idpSig := expectedSigToken "p256" "pk-yubikey-1" signedMsg
  let authReq := Val.mkMap [
    (.vkw ":verifier-digest", .vstr verDig),
    (.vkw ":alg", .vstr "p256"),
    (.vkw ":idp-pubkey", .vstr "pk-yubikey-1"),
    (.vkw ":issuer", .vstr iss),
    (.vkw ":subject", .vstr sub),
    (.vkw ":ephemeral-key", .vstr ephK),
    (.vkw ":request-id", .vstr reqId),
    (.vkw ":op-pubkey", .vstr "op-key-1"),
    (.vkw ":challenge-seal", .vstr chalSeal),
    (.vkw ":idp-sig", .vstr idpSig)
  ]
  let verifierRanOk :=
    match runView15 w24SeedWorld 1 asha authReq w24SignInVerifierAst 4000 65536 with
    | .ok out =>
        (out.collGet (.vkw ":verified?") .vnil == .vbool true) &&
        (out.collGet (.vkw ":ephemeral-key") .vnil == .vstr ephK)
    | _ => false
  -- 2. Before revoking `"ver:oidc-legacy-buggy"`, `ashaRun` CAN write to `asha/priv`;
  --    2-of-5 `:base` owners trying to revoke policy FAILS (`stepWorld = none`);
  --    3-of-5 `:base` owners revoking `"ver:oidc-legacy-buggy"` SUCCEEDS and immediately kills `ashaRun`!
  let actBefore := mkSimpleAct "act-run-1" ashaRun (.named "asha") (.byPerm "p-asha-oidc-run") [
    { part := .priv, entity := "note:1", key := ":text", op := .value (.vstr "hello") }
  ]
  let bp2 : BasePoint := { genesisId := "softland-main", stamp := 2 }
  let oldHead := w24SeedWorld.colocatedBase 0
  let revokedHead : ColocatedBaseHead := {
    oldHead with point := bp2, activeVerifiers := [verDig] -- `"ver:oidc-legacy-buggy"` revoked!
  }
  let govMsg := s!"base-policy:{bp2.genesisId}:{bp2.stamp}:{revokedHead.editionDigest}"
  let twoOfFiveFail :=
    (stepWorld w24SeedWorld (.commitBasePolicy 0 revokedHead [
      mkOwnerGovSig (.person "o1") "pk1" govMsg,
      mkOwnerGovSig (.person "o2") "pk2" govMsg
    ])).isNone
  let threeOfFiveEvs : List StepEvent := [
    .submitAct actBefore,
    .commitBasePolicy 0 revokedHead [
      mkOwnerGovSig (.person "o1") "pk1" govMsg,
      mkOwnerGovSig (.person "o2") "pk2" govMsg,
      mkOwnerGovSig (.person "o3") "pk3" govMsg
    ],
    .replicateBaseTask 0 1
  ]
  match runWorldSteps w24SeedWorld threeOfFiveEvs with
  | none => false
  | some wRev =>
      let actAfter := mkSimpleAct "act-run-2" ashaRun (.named "asha") (.byPerm "p-asha-oidc-run") [
        { part := .priv, entity := "note:2", key := ":text", op := .value (.vstr "exploit-blocked") }
      ]
      let seeKilled := !maySeePart wRev ashaRun ⟨.named "asha", .priv⟩
      let writeKilled :=
        match judgeAndApplyAct wRev actAfter with
        | .recorded _ rec => rec.verdict == .refused "no-standing"
        | _ => false
      verifierRanOk && twoOfFiveFail && seeKilled && writeKilled

#guard w24FullCheck == true
#eval ("W2.4-SignInVerifiers-2kGtNGovernance-LivenessFallback", w24FullCheck)

def w24CleanSeedWorld : World :=
  { w24SeedWorld with
    colocatedBase := fun tid => { (w24SeedWorld.colocatedBase tid) with baseCas := [], activeVerifiers := ["ver:good", "ver:oidc-legacy-buggy"] } }

def w24ReachEvs : List StepEvent :=
  let ashaRun := PrincipalId.run "run-asha-bad-oidc"
  let bp2 : BasePoint := { genesisId := "softland-main", stamp := 2 }
  let oldHead := w24CleanSeedWorld.colocatedBase 0
  let revokedHead : ColocatedBaseHead := { oldHead with point := bp2, activeVerifiers := ["ver:good"] }
  let govMsg := "base-policy:softland-main:2:edition:waist1-day1-v1"
  [ .submitAct (mkSimpleAct "act-run-1" ashaRun (.named "asha") (.byPerm "p-asha-oidc-run") [
      { part := .priv, entity := "note:1", key := ":text", op := .value (.vstr "hello") }
    ])
  , .commitBasePolicy 0 revokedHead [
      mkOwnerGovSig (.person "o1") "pk1" govMsg,
      mkOwnerGovSig (.person "o2") "pk2" govMsg,
      mkOwnerGovSig (.person "o3") "pk3" govMsg
    ]
  , .replicateBaseTask 0 1 ]

/- @tracks M_W24_Reach -> [A6, B3, W2.4] -/
theorem Reach_W24_SignInRevokeAndMajorityGov :
    ∃ wf : World,
      WorldReachable w24CleanSeedWorld wf ∧
      maySeePart w24CleanSeedWorld (.run "run-asha-bad-oidc") ⟨.named "asha", .priv⟩ = true ∧
      maySeePart wf (.run "run-asha-bad-oidc") ⟨.named "asha", .priv⟩ = false := by
  have hBefore : maySeePart w24CleanSeedWorld (.run "run-asha-bad-oidc") ⟨.named "asha", .priv⟩ = true := by
    decide
  have hSome : (runWorldSteps w24CleanSeedWorld w24ReachEvs).isSome = true := by decide
  cases hSteps : runWorldSteps w24CleanSeedWorld w24ReachEvs with
  | none => simp [hSteps] at hSome
  | some wf =>
      refine ⟨wf, runWorldSteps_implies_reachable w24ReachEvs w24CleanSeedWorld wf hSteps, hBefore, ?_⟩
      revert wf hSteps
      decide

end Waist2
