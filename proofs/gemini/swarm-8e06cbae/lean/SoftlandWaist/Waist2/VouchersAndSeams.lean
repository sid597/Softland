/-
  SoftlandWaist.Waist2.VouchersAndSeams (W2.8)
  --------------------------------------------
  Constructive Waist-2 model for:
  1. Attenuated `#softland/voucher` values inside ordinary data values (`Val.voucher`),
     checked, spent (single-use or clock-tick lease), and revoked strictly locally on
     the target resource's own line (zero cross-line mutable lookup!), obeying Waist-1's
     non-tautological acyclic A5 delegation (`DelegationWF`, `GrantRevokeStep`,
     `a5_lent_grant_cannot_end_strict_ancestor`, `revoke_preserves_ancestor_effectiveActive`).
  2. Forkable clearance-labeled sealed outside observations enabling 100% deterministic
     draft-lane replay with zero live network egress (concrete 15-node AST replay bundle
     `replaySealedObsAst` verified & executed on `evalTop`), while preserving input
     clearance taint across forks so private observations cannot leak publicly without
     an authorized `ReleaseGrant`.
  3. Master Sibling Physical Seam Safety Theorem covering 120fps WebGPU/cursor streams,
     large binary/tensor blob stores, and Call 6a per-person erasable key vaults:
     - Back-arrow immutable witnesses only (seams never reverse-mutate judged lines),
     - Clearance + `perm-epoch` cut on 120fps streams and seam reads,
     - Pure `EvalMode.fold` rebuilds & `EvalMode.validator` checks never dereference
       crypto-shredded vaults or evicted blobs!
-/

import SoftlandWaist.Waist1.Types
import SoftlandWaist.Waist1.Eval
import SoftlandWaist.Waist1.Governance
import SoftlandWaist.Waist1.ReadSlice
import SoftlandWaist.Waist1.Budgets

namespace SoftlandWaist.Waist2

open SoftlandWaist.Waist1

/-! ## §1. Attenuated `#softland/voucher` Inside Values (Local Target-Line Spend & Non-Tautological A5) -/

/-- Local voucher redemption state stored exclusively on a target lane's own line
    (zero cross-line mutable lookups!). -/
structure TargetLineVoucherState where
  laneId         : LaneId
  grants         : GrantTable
  spentSingleUse : List String
  clockTick      : Nat

/-- Explicit failure reasons when locally validating/spending an embedded `#softland/voucher`. -/
inductive VoucherRedeemError where
  | wrongTargetLane
  | rightsExceeded
  | callerMismatch
  | alreadySpent
  | leaseExpired
  | grantInactive
deriving DecidableEq, Repr, BEq

/-- Check and spend an attenuated `#softland/voucher` strictly locally on `line.laneId`. -/
def redeemLocalVoucher (line : TargetLineVoucherState) (caller : PrincipalId)
    (requested : RightSet) (v : VoucherRef) :
    Except VoucherRedeemError TargetLineVoucherState :=
  if decide (v.targetLane ≠ line.laneId) then
    .error .wrongTargetLane
  else if !RightSet.leBool requested v.maxRights then
    .error .rightsExceeded
  else if (match v.boundTo with | none => false | some b => decide (b ≠ caller)) then
    .error .callerMismatch
  else if v.singleUse && listHas v.grantId line.spentSingleUse then
    .error .alreadySpent
  else if (match v.expiresAt with | none => false | some exp => decide (line.clockTick > exp)) then
    .error .leaseExpired
  else
    match line.grants.lookup v.grantId with
    | some rec =>
        if rec.active then
          let nextSpent := if v.singleUse then v.grantId :: line.spentSingleUse else line.spentSingleUse
          .ok { line with spentSingleUse := nextSpent }
        else
          .error .grantInactive
    | none => .error .grantInactive

/-- **W2.8 Theorem 1a (Non-Bearer Target-Line Locality & Promotion Stripping):**
    1. Possessing a `#softland/voucher` embedded in a `Val` grants zero authority on any lane
       other than `v.targetLane` (fails immediately with `.wrongTargetLane`).
    2. Requesting rights wider than `v.maxRights` fails with `.rightsExceeded`.
    3. Mechanically stripping embedded vouchers (`Val.stripVouchers`) leaves zero vouchers at
       any nesting depth. -/
theorem voucher_non_bearer_local_and_strippable
    (line : TargetLineVoucherState) (caller : PrincipalId)
    (requested : RightSet) (v : VoucherRef) (container : Val) :
    (v.targetLane ≠ line.laneId →
      redeemLocalVoucher line caller requested v = .error .wrongTargetLane) ∧
    (v.targetLane = line.laneId → RightSet.leBool requested v.maxRights = false →
      redeemLocalVoucher line caller requested v = .error .rightsExceeded) ∧
    Val.extractVouchers (Val.stripVouchers container) = [] := by
  refine ⟨?_, ?_, Val.extractVouchers_strip_empty container⟩
  · intro hne
    simp [redeemLocalVoucher, hne]
  · intro heq hwide
    simp [redeemLocalVoucher, heq, hwide]

/-- **W2.8 Theorem 1b (Single-Use Consumption & Clock-Tick Lease Expiry on Target Line):**
    1. After a single-use voucher (`v.singleUse = true`) succeeds on `line`, ANY subsequent
       redemption attempt fails with `.error .alreadySpent`.
    2. For a lease voucher (`v.expiresAt = some exp`), once the target line's sealed clock
       passes `exp` (`line.clockTick > exp`), redemption fails with `.error .leaseExpired`. -/
theorem voucher_single_use_and_lease_expiry
    (line line' : TargetLineVoucherState) (caller1 caller2 : PrincipalId)
    (req1 req2 : RightSet) (v : VoucherRef) :
    (v.singleUse = true →
      redeemLocalVoucher line caller1 req1 v = .ok line' →
      v.targetLane = line'.laneId →
      RightSet.leBool req2 v.maxRights = true →
      (∀ b, v.boundTo = some b → b = caller2) →
      redeemLocalVoucher line' caller2 req2 v = .error .alreadySpent) ∧
    (∀ exp, v.expiresAt = some exp → line.clockTick > exp →
      v.targetLane = line.laneId →
      RightSet.leBool req1 v.maxRights = true →
      (∀ b, v.boundTo = some b → b = caller1) →
      (v.singleUse && listHas v.grantId line.spentSingleUse) = false →
      redeemLocalVoucher line caller1 req1 v = .error .leaseExpired) := by
  have hBoundFalse : ∀ (caller : PrincipalId),
      (∀ b, v.boundTo = some b → b = caller) →
      (match v.boundTo with | none => false | some b => decide (b ≠ caller)) = false := by
    intro caller hb
    cases hv : v.boundTo with
    | none => rfl
    | some b =>
        have hEq := hb b hv
        simp [hEq]
  constructor
  · intro hsu hok hlane hle hbound
    have hbf2 := hBoundFalse caller2 hbound
    unfold redeemLocalVoucher at hok
    by_cases h1 : decide (v.targetLane ≠ line.laneId) = true
    · simp only [h1, ↓reduceIte] at hok; cases hok
    · simp only [h1] at hok
      by_cases h2 : (!RightSet.leBool req1 v.maxRights) = true
      · simp only [h2, ↓reduceIte] at hok; cases hok
      · simp only [h2] at hok
        by_cases h3 : (match v.boundTo with | none => false | some b => decide (b ≠ caller1)) = true
        · simp only [h3, ↓reduceIte] at hok; cases hok
        · simp only [h3] at hok
          by_cases h4 : (v.singleUse && listHas v.grantId line.spentSingleUse) = true
          · simp only [h4, ↓reduceIte] at hok; cases hok
          · simp only [h4] at hok
            by_cases h5 : (match v.expiresAt with | none => false | some exp => decide (line.clockTick > exp)) = true
            · simp only [h5, ↓reduceIte] at hok; cases hok
            · simp only [h5] at hok
              cases hlu : line.grants.lookup v.grantId with
              | none => simp only [hlu] at hok; cases hok
              | some rec =>
                  simp only [hlu] at hok
                  cases hact : rec.active with
                  | false => simp only [hact, Bool.false_eq_true, ↓reduceIte] at hok; cases hok
                  | true =>
                      simp only [hact, hsu, ↓reduceIte] at hok
                      injection hok with hEq
                      subst hEq
                      have hsp : listHas v.grantId (v.grantId :: line.spentSingleUse) = true := by
                        simp [listHas]
                      unfold redeemLocalVoucher
                      simp only [hlane, ne_eq, not_true_eq_false, decide_false, hle,
                                 Bool.not_true, hbf2, hsu, hsp, Bool.and_self,
                                 Bool.false_eq_true, ↓reduceIte]
  · intro exp hexp hgt hlane hle hbound hnotsp
    have hbf1 := hBoundFalse caller1 hbound
    have hlt : decide (line.clockTick > exp) = true := by simp [hgt]
    unfold redeemLocalVoucher
    simp only [hlane, ne_eq, not_true_eq_false, decide_false, hle, Bool.not_true,
               hbf1, hnotsp, hexp, hlt, Bool.false_eq_true, ↓reduceIte]

private theorem strictAncestor_to_ancestor {t : GrantTable} {anc desc : String}
    (h : IsStrictAncestor t anc desc) : IsAncestor t anc desc := by
  induction h with
  | parent hl hp => exact IsAncestor.parentStep hl hp (IsAncestor.refl _)
  | step hl hp _ ih => exact IsAncestor.parentStep hl hp ih

/-- **W2.8 Theorem 1c (Attenuated `#softland/voucher` Obeys Non-Tautological A5 Delegation):**
    In any acyclic well-formed `DelegationWF line.grants` table on the target line, for any
    voucher grant `desc` lent from a strict ancestor `anc` (`IsStrictAncestor line.grants anc desc`):
    1. `NarrowingLattice.le v.maxRights gAnc.rights` (vouchers can only narrow ancestor rights).
    2. NO `GrantRevokeStep line.grants desc anc t'` exists (the lent voucher can NEVER end its ancestor!).
    3. Locally ending the voucher (`GrantRevokeStep.selfEnd` or downward revoke) preserves `anc` as
       `EffectiveActive` all the way to root! -/
theorem voucher_obeys_a5_local_delegation
    (line : TargetLineVoucherState) (hwf : DelegationWF line.grants)
    {anc desc : String} {gAnc gDesc : GrantRecord} {v : VoucherRef}
    (hstrict : IsStrictAncestor line.grants anc desc)
    (hAnc : line.grants.lookup anc = some gAnc)
    (hDesc : line.grants.lookup desc = some gDesc)
    (hv : gDesc.kind = .voucher v) :
    NarrowingLattice.le v.maxRights gAnc.rights ∧
    (∀ t', ¬ GrantRevokeStep line.grants desc anc t') ∧
    (EffectiveActive line.grants anc →
      EffectiveActive (revokeGrantInTable line.grants desc) anc) := by
  have hancRefl : IsAncestor line.grants anc desc :=
    strictAncestor_to_ancestor hstrict
  refine ⟨voucher_rights_bounded_by_ancestor line.grants hwf hancRefl hAnc hDesc hv,
          fun t' => a5_lent_grant_cannot_end_strict_ancestor line.grants hwf hstrict t',
          fun heff => revoke_preserves_ancestor_effectiveActive line.grants hwf hstrict heff⟩

/-! ## §2. Forkable Clearance-Labeled Sealed Outside Observations & Deterministic Draft Replay -/

/-- Operator-sealed outside-world observation carrying an explicit clearance label `(lane, part)`. -/
structure SealedOutsideObs where
  obsId     : String
  endpoint  : String
  opSeal    : OperatorSeal
  clearance : LaneId × PartId
  payload   : Val
deriving DecidableEq, Repr, BEq, Inhabited

/-- Draft lane state holding forked sealed observations and their propagated clearance taint. -/
structure DraftReplayState where
  originLane : LaneId
  draftLane  : LaneId
  sealedObs  : List SealedOutsideObs
  taint      : List (LaneId × PartId)
deriving DecidableEq, Repr, BEq, Inhabited

/-- Fork a list of sealed outside observations into a draft lane for offline replay:
    preserves every `obs.clearance` verbatim and adds all of them to `draft.taint`. -/
def forkSealedObsToDraft (originLane draftLane : LaneId)
    (obs : List SealedOutsideObs) : DraftReplayState :=
  { originLane := originLane
  , draftLane  := draftLane
  , sealedObs  := obs
  , taint      := obs.map (·.clearance) }

/-- Concrete Waist-2 15-node tagged-tree AST bundle replaying a forked sealed observation
    payload `{ :status int, :body str }` purely offline (zero `net.egress`, zero `lane.read`!):
    `(fn [obsPayload]
       (if (val.eq (map.get obsPayload :status) 200)
         {:replayed true, :body (map.get obsPayload :body)}
         {:replayed false, :body nil}))` -/
def replaySealedObsAst : Expr :=
  .fnE 1
    (.ifE (.primE ⟨"val.eq"⟩ [.primE ⟨"map.get"⟩ [.var 0, .lit (.kw ":status")], .lit (.int 200)])
      (.mapE
        [ (.lit (.kw ":replayed"), .lit (.bool true))
        , (.lit (.kw ":body"),     .primE ⟨"map.get"⟩ [.var 0, .lit (.kw ":body")]) ])
      (.mapE
        [ (.lit (.kw ":replayed"), .lit (.bool false))
        , (.lit (.kw ":body"),     .lit .nil) ]))

theorem replaySealedObsAst_verifies_offline :
    verifyAst corePrimitives .validator 16 0 none false replaySealedObsAst = true ∧
    verifyAst corePrimitives .tool 16 0 none false replaySealedObsAst = true := by
  decide

private theorem lookup_valEq_w28  : corePrimitives.lookup ⟨"val.eq"⟩  = some primValEq  := rfl
private theorem lookup_mapGet_w28 : corePrimitives.lookup ⟨"map.get"⟩ = some primMapGet := rfl
private theorem sz_stat_kw : ":status".utf8ByteSize   = 7 := rfl
private theorem sz_body_kw : ":body".utf8ByteSize     = 5 := rfl
private theorem sz_rep_kw  : ":replayed".utf8ByteSize = 9 := rfl
private theorem sz_ok_str  : "cached-pdf".utf8ByteSize = 10 := rfl

/-- **W2.8 Theorem 2a (Deterministic Offline Draft-Lane Replay Without Live Egress):**
    1. Replaying a forked sealed observation through `replaySealedObsAst` via Waist-1's `evalTop`
       in `.validator` mode produces the exact deterministic output `{:replayed true, :body "cached-pdf"}`
       with ZERO live network egress and is completely invariant to `ctx.otherLanes` (`Never 2`).
    2. Any attempt to invoke `net.egress` directly inside the draft replay is unconditionally
       blocked with `.capabilityDenied` (`all_pure_modes_deny_external_egress`). -/
theorem draft_replay_deterministic_no_egress
    (c1 c2 : PrimContext) (heq : PrimContext.ownEq c1 c2) :
    let obsPayload := Val.map [(.kw ":status", .int 200), (.kw ":body", .str "cached-pdf")]
    let expected := Val.map (Val.canonicalMap [(.kw ":replayed", .bool true), (.kw ":body", .str "cached-pdf")])
    let callE := Expr.callE replaySealedObsAst [.lit obsPayload]
    (evalTop corePrimitives .validator c1 128 1024 [] callE).outcome = .ok (.data expected) ∧
    evalTop corePrimitives .validator c1 128 1024 [] callE =
      evalTop corePrimitives .validator c2 128 1024 [] callE ∧
    (evalTop corePrimitives .tool c1 64 256 []
      (.primE ⟨"net.egress"⟩ [.lit (.str "https://api.example"), .lit .nil])).outcome =
      .capabilityDenied ⟨"net.egress"⟩ .tool := by
  intro obsPayload expected callE
  have hne : Val.kw ":body" ≠ Val.kw ":status" := by decide
  have hszExp : 34 + (1 + Val.byteSizePairs (Val.canonicalMap
      [(.kw ":replayed", .bool true), (.kw ":body", .str "cached-pdf")])) ≤ 964 := by decide
  refine ⟨?_, ?_, ?_⟩
  · simp [callE, obsPayload, expected, replaySealedObsAst, evalTop, evalExpr, evalList, evalPairs,
          lookup_valEq_w28, lookup_mapGet_w28, primValEq, primMapGet, modeAllows,
          extractDataVals, chargeBytes, RVal.isTruthy, Val.lookupMap,
          Val.byteSize, Val.byteSizePairs, sz_stat_kw, sz_body_kw, sz_rep_kw, sz_ok_str,
          hne, hszExp]
  · exact validator_mode_noninterference_other_lanes corePrimitives corePrimitives_wf
      c1 c2 heq 128 1024 [] callE
  · exact all_pure_modes_deny_external_egress corePrimitives .tool c1 64 256 (by omega) []
      ⟨"net.egress"⟩ [.lit (.str "https://api.example"), .lit .nil] primNetEgress rfl rfl

/-- **W2.8 Theorem 2b (Fork Preserves Clearance Labels & Prevents Private-to-Public Leak):**
    Forking a private sealed observation (`obs.clearance = (lPriv, pPriv)`) into a draft lane
    retains `(lPriv, pPriv)` in `draft.taint`, so an automated draft agent replaying that
    observation CANNOT write the result to a public part `(lPub, pPub)` without an explicit
    authorized `ReleaseGrant`! -/
theorem fork_preserves_clearance_blocks_public_leak
    (st : StoreState) (grants : List ReleaseGrant)
    (originLane draftLane lPriv lPub : LaneId) (pPriv pPub : PartId)
    (agent pubViewer : PrincipalId) (codeDigest : Digest)
    (obsList : List SealedOutsideObs) (privObs : SealedOutsideObs)
    (hmem : privObs ∈ obsList)
    (hclr : privObs.clearance = (lPriv, pPriv))
    (hagent : agent.kind = .agent)
    (hpubSee : (st.rights pubViewer lPub pPub).canSee = true)
    (hprivHidden : (st.rights pubViewer lPriv pPriv).canSee = false)
    (hnoRelease : ∀ g ∈ grants,
      ¬ releaseAuthorized st g codeDigest (forkSealedObsToDraft originLane draftLane obsList).taint
          (.part lPub pPub)) :
    let draft := forkSealedObsToDraft originLane draftLane obsList
    (lPriv, pPriv) ∈ draft.taint ∧
    ¬ reactionWritePermitted st grants { actor := agent, taint := draft.taint }
        codeDigest lPub pPub := by
  intro draft
  have htainted : (lPriv, pPriv) ∈ draft.taint := by
    unfold draft forkSealedObsToDraft
    exact List.mem_map.2 ⟨privObs, hmem, hclr⟩
  exact ⟨htainted,
         automated_wakeup_taint_blocks_private_to_public_leak
           st grants { actor := agent, taint := draft.taint }
           codeDigest lPriv lPub pPriv pPub pubViewer hagent htainted hpubSee hprivHidden hnoRelease⟩

/-! ## §3. Sibling Physical Seam Safety Theorem (120fps Streams, Blobs/Tensors, & Call 6a Erasable Vaults) -/

/-- The three black-hole sibling physical seam classes attached alongside lines exclusively
    via immutable witnesses. -/
inductive SeamKind where
  | stream120fps
  | blobTensorStore
  | erasableKeyVault
deriving DecidableEq, Repr, BEq, Inhabited

def SeamKind.tagKw : SeamKind → Val
  | .stream120fps     => .kw ":seam/stream-120fps"
  | .blobTensorStore  => .kw ":seam/blob-tensor"
  | .erasableKeyVault => .kw ":seam/erasable-vault"

/-- Immutable back-arrow witness emitted by a sibling physical seam onto a line. -/
structure SeamWitness where
  kind          : SeamKind
  witnessDigest : Digest
  keyId         : String
  checkpointSeq : Nat
  opSeal        : OperatorSeal
deriving DecidableEq, Repr, BEq, Inhabited

/-- Encode a `SeamWitness` as pure immutable line data (digest + metadata ONLY, zero raw blobs!). -/
def SeamWitness.toVal (w : SeamWitness) : Val :=
  .vec [w.kind.tagKw, .digest w.witnessDigest, .str w.keyId, .int (Int.ofNat w.checkpointSeq)]

/-- Full system pairing Waist-1 judged lines (`StoreState`) with all three sibling physical seams:
    120fps WebGPU/cursor stream, large binary/tensor blob store, and Call 6a per-person erasable vault. -/
structure FullSeamSystem where
  store     : StoreState
  stream120 : SiblingSeamState
  blobStore : SiblingSeamState
  keyVault  : SiblingSeamState

/-- Emit an immutable back-arrow witness from a sibling seam onto a judged line. -/
def emitBackArrowWitness (sys : FullSeamSystem) (actId : ActId)
    (lane : LaneId) (part : PartId) (sender : PrincipalId)
    (ruleDigest : Digest) (w : SeamWitness) : FullSeamSystem × SenderAnswer :=
  let act : OrdinaryAct :=
    { actId := actId, lane := lane, part := part, sender := sender
    , seenBasePoint := sys.store.currentBasePoint, payload := w.toVal }
  let (st', ans) := appendJudgedAct sys.store act .taken ruleDigest
  ({ sys with store := st' }, ans)

/-- Mutate or crypto-shred ALL three sibling physical seams (evicting blobs, rotating 120fps
    buffers, and crypto-shredding a person's Call 6a vault key -> `fun _ => none`). -/
def shredAndEvictAllSeams (sys : FullSeamSystem)
    (newStreamBlobs newBlobStore newVaultBlobs : Digest → Option (List UInt8)) : FullSeamSystem :=
  { sys with
    stream120 := { sys.stream120 with blobs := newStreamBlobs }
    blobStore := { sys.blobStore with blobs := newBlobStore }
    keyVault  := { sys.keyVault  with blobs := newVaultBlobs } }

/-- **W2.8 Theorem 3 (Master Sibling Physical Seam Safety Theorem):**
    1. **Back-Arrow Witnesses Only:** Mutating, evicting, or crypto-shredding ANY or ALL sibling
       physical seams (`stream120`, `blobStore`, `keyVault`) NEVER reverse-mutates `sys.store`
       (judged lines, `part-seq`, verdicts, and witnesses remain bit-for-bit identical!).
    2. **Clearance + `perm-epoch` Read / 120fps Cut:** Revoking `:see` at `perm-epoch` immediately
       cuts off live 120fps streams, blob reads, AND vault reads (`seamStreamDeliver = false`)
       with zero A4 leak.
    3. **Pure Folds & Validators Never Dereference Erasable Blobs/Vaults:** Even after Call 6a
       crypto-shredding (`keyVault.blobs := fun _ => none`) and total blob eviction
       (`blobStore.blobs := fun _ => none`), EVERY `EvalMode.fold` index rebuild AND EVERY
       `EvalMode.validator` check over `sys.store` returns the exact identical `(outcome, fuelUsed, bytesUsed)`! -/
theorem sibling_physical_seam_safety
    (sys : FullSeamSystem)
    (newStreamBlobs newBlobStore newVaultBlobs : Digest → Option (List UInt8))
    (hist : ServerPermHistory) (viewer : PrincipalId)
    (g : PermEpochGateState) (hsync : GateEpochSynced hist viewer g)
    (table : PrimTable) (ownLane : LaneId) (ownPart otherPart : PartId)
    (catalog : List (String × String)) (fuelLimit byteLimit : Nat)
    (env : List RVal) (foldExpr valExpr : Expr) :
    let sysShredded := shredAndEvictAllSeams sys newStreamBlobs newBlobStore newVaultBlobs
    -- (1) Back-arrow only: seam mutations/erasure never reverse-mutate judged lines
    sysShredded.store = sys.store ∧
    -- (2) Clearance + `perm-epoch` cuts 120fps streams, blob store, and key vault on revocation
    (hist.permAt sys.stream120.streamEpoch viewer sys.stream120.seamPart = false →
      seamStreamDeliver g sys.stream120 = false) ∧
    (hist.permAt sys.blobStore.streamEpoch viewer sys.blobStore.seamPart = false →
      seamStreamDeliver g sys.blobStore = false) ∧
    (hist.permAt sys.keyVault.streamEpoch viewer sys.keyVault.seamPart = false →
      seamStreamDeliver g sys.keyVault = false) ∧
    -- (3) Pure folds & validators over judged lines never dereference erasable blobs/vaults
    (evalTop table .fold
      (buildAuthorizedContext sysShredded.store viewer ownLane ownPart otherPart catalog)
      fuelLimit byteLimit env foldExpr =
     evalTop table .fold
      (buildAuthorizedContext sys.store viewer ownLane ownPart otherPart catalog)
      fuelLimit byteLimit env foldExpr) ∧
    (evalTop table .validator
      (buildAuthorizedContext sysShredded.store viewer ownLane ownPart otherPart catalog)
      fuelLimit byteLimit env valExpr =
     evalTop table .validator
      (buildAuthorizedContext sys.store viewer ownLane ownPart otherPart catalog)
      fuelLimit byteLimit env valExpr) := by
  intro sysShredded
  have hFold := sibling_seam_erasure_preserves_lines_and_pure_folds
    ⟨sys.store, sys.keyVault⟩ newVaultBlobs viewer table ownLane ownPart otherPart catalog
    fuelLimit byteLimit env foldExpr
  refine ⟨rfl,
          sibling_seam_stream_cut_sound hist viewer g hsync sys.stream120,
          sibling_seam_stream_cut_sound hist viewer g hsync sys.blobStore,
          sibling_seam_stream_cut_sound hist viewer g hsync sys.keyVault,
          hFold.2,
          rfl⟩

/-- **W2.8 Theorem 3b (Concrete Call 6a Crypto-Shredding Witness):**
    After emitting a `SeamWitness` for a Call 6a key vault onto `(lane, part)`, completely
    crypto-shredding the vault (`blobs := fun _ => none`) preserves the witness entry intact
    inside `visiblePartSlice` for any authorized `:see` viewer! -/
theorem witness_survives_call6a_vault_shredding
    (sys : FullSeamSystem) (actId : ActId) (lane : LaneId) (part : PartId)
    (sender viewer : PrincipalId) (ruleDigest : Digest) (w : SeamWitness)
    (hsee : (sys.store.rights viewer lane part).canSee = true) :
    let emitted := (emitBackArrowWitness sys actId lane part sender ruleDigest w).1
    let shredded := shredAndEvictAllSeams emitted (fun _ => none) (fun _ => none) (fun _ => none)
    ∃ ve ∈ visiblePartSlice shredded.store viewer lane part, ve.payload = w.toVal := by
  intro emitted shredded
  have hMem :
      { partSeq    := sys.store.nextPartSeq lane part
      , actId      := actId
      , sender     := sender
      , ruleDigest := ruleDigest
      , basePoint  := sys.store.currentBasePoint
      , payload    := w.toVal } ∈ visiblePartSlice shredded.store viewer lane part := by
    simp [shredded, shredAndEvictAllSeams, emitted, emitBackArrowWitness,
          appendJudgedAct, visiblePartSlice, hsee, List.filterMap_append]
  exact ⟨_, hMem, rfl⟩

end SoftlandWaist.Waist2
