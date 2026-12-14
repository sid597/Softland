/-
  Softland Waist 1 — Repaired Multi-Part Line, Gate, Governance, Taint, & Index Kernel (`Floor.lean`)
  Side A Clean-Room Formalization:
  Implements the unified executable small-step transition system (`def step`) closing all 16
  Side A findings (`A0.1–A3.5`) and providing Hooks `H1–H7` for Waist 2 (`W2.1–W2.8`):
  - Uniform `[1..headPartSeq]` per-part numbering (`A2.1`), re-indexed per-part fact projections (`A2.2`),
    non-gapping `Refused` acts kept on `line` with stamp-free sealed `AnswerReceipt`s (`A2.3`, `S33`, `H4`),
    and `:appendOwn` blind-inbox mode blocking CAS oracles & scoping validators to `seeClearance` (`A2.4`).
  - Two-tier `<= 64`-item bucketed materialized indexes with fault isolation (`.stale` on budget/eval fault,
    never refusing the act) and atomic `revSeq` permission-revocation epoch push gating (`A3`, `A4`, `A4-bis`, `H5`).
  - Causal partial-order `BasePoint` DAG (`(genesisId, stamp)` + merge joins, `A1.6`, `H7`), cross-task
    microbatch replication skew guard (`.basePointNotYetReplicated`, `A3.2`, `A3.4`), and session
    `authVerifier` revocation kill-switch (`A1.4`).
  - Closed fixed governance path with native `thresholdK` over distinct pre-existing owners (parameterized
    by `enforceS73 : Bool` for Sid's Call 4), witnessed group-epoch snapshots, liveness-challenged
    inactivity fallback, `:base` non-closability (`S72`, `S73`, `A1.3`, `A1.8`), and `A5` loan narrowing (`Never 3`).
  - Wakeup taint (humans never tainted), `Release` (`fromParts`, `viaCode`, `sink`), external-network
    egress `∅`-clearance enforcement even inside `private` parts (`A1.7`), draft-fork `clearanceFloor` (`H6`),
    local `#voucher` redemption (`W2.8`), and split intra-swarm conserved `cascadeBudget` vs.
    subscriber-funded per-epoch watch quotas + `hopDepth <= maxHopDepth` (`S4`, `A0.2`, `H6`).
  - Zero magic `:system` principal (`Never 1`, `A0.1`: per-lane limit raises via `:base` limit vouchers;
    operator boundary seals verified against `trustedOpKeys`).
-/

import Waist1.Eval15

namespace Waist1

/-! ## 1. Floor Configuration & Causal Partial-Order `BasePoint` DAG (`H7`, `A1.6`) -/

/-- Parameterized Waist-1 Floor settings (`enforceS73` keeps Sid's Call 4 open as an explicit parameter). -/
structure FloorConfig where
  enforceS73      : Bool := true
  maxHopDepth     : Nat  := 8
  epochWatchQuota : Nat  := 64
  reservedGovFuel : Nat  := 512
  hardFuelCeiling : Nat  := 10000
  hardByteCeiling : Nat  := 65536
  deriving DecidableEq, Repr, Inhabited

/-- Origin-qualified `:base` policy point (`A1.6` fix: prevents integer collision across merged deployments). -/
structure BasePoint where
  genesisId : String
  stamp     : Nat
  deriving DecidableEq, Repr, Inhabited

/-- Explicit merge-join witness recorded on `:base` when merging an independent deployment (`A1.6`). -/
structure BaseMergeEdge where
  child          : BasePoint
  importedParent : BasePoint
  deriving DecidableEq, Repr, Inhabited

/-- Fuel-bounded causal partial order `p1 <= p2` over same-genesis stamps and cross-deployment merge edges. -/
def basePointLeAux : Nat → List BaseMergeEdge → BasePoint → BasePoint → Bool
  | 0, _, p1, p2 =>
      (p1.genesisId == p2.genesisId) && decide (p1.stamp ≤ p2.stamp)
  | n + 1, edges, p1, p2 =>
      if (p1.genesisId == p2.genesisId) && decide (p1.stamp ≤ p2.stamp) then true
      else edges.any (fun e =>
        basePointLeAux n edges p1 e.importedParent && basePointLeAux n edges e.child p2)

def basePointLe (edges : List BaseMergeEdge) (p1 p2 : BasePoint) : Bool :=
  basePointLeAux (edges.length + 1) edges p1 p2

theorem basePointLeAux_refl (fuel : Nat) (edges : List BaseMergeEdge) (p : BasePoint) :
    basePointLeAux fuel edges p p = true := by
  cases fuel <;> simp [basePointLeAux]

theorem basePointLe_refl (edges : List BaseMergeEdge) (p : BasePoint) :
    basePointLe edges p p = true :=
  basePointLeAux_refl (edges.length + 1) edges p

/-! ## 2. Task-Colocated `:base` Policy Head (`A3.2`, `A3.4`, `A1.4`, `H1`) -/

abbrev TaskId := Nat

/-- Replicated `:base` Bin-2 policy state colocated on each Rama task (`|all` microbatch replica). -/
structure ColocatedBaseHead where
  point           : BasePoint
  editionDigest   : String
  primSuite       : HostPrimSuite
  activeVerifiers : List String           -- active `:base` sign-in verifier digests (`A6`, `W2.4`)
  defaultFuel     : Nat
  defaultBytes    : Nat
  baseCas         : List (String × Expr15) -- `|all` content-addressed `:base` code bundles (`W2.3`)
  dagEdges        : List BaseMergeEdge
  trustedOpKeys   : List String           -- local + federated operator boundary keys (`Never 1`, `A1.6`)

/-! ## 3. Permissions, Lending Chains (`A5`), `Release`, & Fixed Governance (`H7`) -/

/-- Stored permission grant on a lane. -/
structure PermissionRecord where
  permId       : String
  holder       : Holder
  parts        : Option (List PartId) -- `none` = all parts of lane; `some ps` = listed parts
  allows       : List RightAtom
  givenBy      : PrincipalId
  underPermId  : Option String
  lentFromId   : Option String        -- mandatory for `agent` and `run` holders (`A5`)
  authVerifier : Option String        -- `none` = core key; `some d` = `:base` sign-in verifier `d` (`A1.4`)
  active       : Bool
  deriving DecidableEq, Repr, Inhabited

def permCoversPart (p : PermissionRecord) (part : PartId) : Bool :=
  match p.parts with
  | none => true
  | some ps => ps.contains part

def holderMatches (h : Holder) (who : PrincipalId) : Bool :=
  match h with
  | .party p => p == who
  | .anyone =>
      match who with
      | .person _ => true
      | _ => false
  | .anyoneSignedIn =>
      match who with
      | .person _ => true
      | _ => false

def intersectRights (r1 r2 : List RightAtom) : List RightAtom :=
  r1.filter (fun a => r2.contains a)

/-- Checks that a permission's `:base` sign-in verifier (if any) has NOT been revoked at `baseHead` (`A1.4`). -/
def verifierStillActive (p : PermissionRecord) (baseHead : ColocatedBaseHead) : Bool :=
  match p.authVerifier with
  | none => true
  | some verDigest => baseHead.activeVerifiers.contains verDigest

/-- Computes dynamic effective rights along a `<= 32`-deep `:lent-from` chain (`Never 3`). -/
def effectivePermRightsAux : Nat → List PermissionRecord → ColocatedBaseHead → String → List RightAtom
  | 0, _, _, _ => []
  | n + 1, perms, baseHead, pid =>
      match perms.find? (fun p => p.permId == pid) with
      | none => []
      | some p =>
          if !p.active || !verifierStillActive p baseHead then []
          else
            let cappedSelf : List RightAtom :=
              match p.holder with
              | .anyone => p.allows.filter (· == .see)
              | .anyoneSignedIn => p.allows.filter (fun r => r == .see || r == .write || r == .appendOwn)
              | .party _ => p.allows
            match p.lentFromId with
            | none => cappedSelf
            | some parentId =>
                intersectRights cappedSelf (effectivePermRightsAux n perms baseHead parentId)

def effectivePermRights (perms : List PermissionRecord) (baseHead : ColocatedBaseHead) (pid : String) :
    List RightAtom :=
  effectivePermRightsAux 32 perms baseHead pid

/-- Computes transitive part-scope coverage along a `<= 32`-deep `:lent-from` chain (`Never 3`, `[L1]`):
    A child permission covers `part` ONLY if `child` AND EVERY ancestor along `lentFromId` is active and covers `part`! -/
def effectivePermCoversPartAux : Nat → List PermissionRecord → String → PartId → Bool
  | 0, _, _, _ => false
  | n + 1, perms, pid, part =>
      match perms.find? (fun p => p.permId == pid) with
      | none => false
      | some p =>
          if !p.active || !permCoversPart p part then false
          else
            match p.lentFromId with
            | none => true
            | some parentId => effectivePermCoversPartAux n perms parentId part

def effectivePermCoversPart (perms : List PermissionRecord) (pid : String) (part : PartId) : Bool :=
  effectivePermCoversPartAux 32 perms pid part

/-- A permission transitively covers `none` (ALL parts — including future custom parts) ONLY if
    it AND every ancestor along `lentFromId` is active and has `parts == none` (`[L1]`). -/
def effectivePermCoversAllPartsAux : Nat → List PermissionRecord → String → Bool
  | 0, _, _ => false
  | n + 1, perms, pid =>
      match perms.find? (fun p => p.permId == pid) with
      | none => false
      | some p =>
          if !p.active || p.parts.isSome then false
          else
            match p.lentFromId with
            | none => true
            | some parentId => effectivePermCoversAllPartsAux n perms parentId

def effectivePermCoversAllParts (perms : List PermissionRecord) (pid : String) : Bool :=
  effectivePermCoversAllPartsAux 32 perms pid

def effectivePermCoversTargetParts (perms : List PermissionRecord) (pid : String)
    (targetParts : Option (List PartId)) : Bool :=
  match targetParts with
  | none => effectivePermCoversAllParts perms pid
  | some ps => ps.all (effectivePermCoversPart perms pid)

/-- Checks whether `ancPermId` is on `childPermId`'s `:lent-from` ancestor chain (`A5` upward-end check). -/
def isLoanAncestorAux : Nat → List PermissionRecord → String → String → Bool
  | 0, _, _, _ => false
  | n + 1, perms, ancId, curId =>
      if ancId == curId then true
      else
        match perms.find? (fun p => p.permId == curId) with
        | none => false
        | some p =>
            match p.lentFromId with
            | none => false
            | some parentId => isLoanAncestorAux n perms ancId parentId

def isLoanAncestor (perms : List PermissionRecord) (ancId curId : String) : Bool :=
  isLoanAncestorAux 32 perms ancId curId

/-- Walks `:lent-from` to the root accountable human/steward principal for Sybil-proof isolated quotas (`A2.4`). -/
def rootAccountablePrincipalAux : Nat → List PermissionRecord → PrincipalId → Option String → PrincipalId
  | 0, _, fallbackWho, _ => fallbackWho
  | _, _, fallbackWho, none => fallbackWho
  | n + 1, perms, fallbackWho, some pid =>
      match perms.find? (fun p => p.permId == pid) with
      | none => fallbackWho
      | some p =>
          let curWho := match p.holder with | .party w => w | _ => fallbackWho
          match p.lentFromId with
          | none => curWho
          | some parentId => rootAccountablePrincipalAux n perms p.givenBy (some parentId)

def rootAccountablePrincipal (perms : List PermissionRecord) (who : PrincipalId) (permIdOpt : Option String) :
    PrincipalId :=
  rootAccountablePrincipalAux 32 perms who permIdOpt

/-- Release sink destination (`Line 4`, `Never 6`, `A1.7` external egress `∅` gate). -/
inductive ReleaseSink where
  | toPart      (target : PartRef)
  | toVerdictOf (part : PartId)
  | toExternal  (endpointPrefix : String)
  deriving DecidableEq, Repr, Inhabited

/-- Explicit human/owner-granted `release` authorizing specific pure bundle digest(s) to compute over hidden parts. -/
structure ReleaseRecord where
  releaseId : String
  fromParts : List PartRef
  viaCode   : List String       -- empty = direct authorized copy; non-empty = pinned pure bundle digest(s)
  sink      : ReleaseSink
  givenBy   : PrincipalId
  active    : Bool
  untilTick : Option Nat
  deriving DecidableEq, Repr, Inhabited

/-- Owner cryptographic / group authentication descriptor on the fixed governance path (`Hard Case b`). -/
inductive OwnerAuth where
  | coreKey        (pubKey : String)
  | witnessedGroup (groupLane : LaneId) (epochStamp : Nat) (memberPubKeys : List String) (groupK : Nat)
  deriving DecidableEq, Repr, Inhabited

/-- Liveness-challenged clock-inactivity fallback (`Call 5`, `W2.4`). -/
structure InactivityFallback where
  challengeIssuedAtTick : Option Nat
  challengedResponded   : List PrincipalId
  afterTicks            : Nat
  fallbackK             : Nat
  deriving DecidableEq, Repr, Inhabited

/-- Per-lane fixed governance state stored in reserved Waist-1 room (`A1.3`, `A1.8`, `S72`, `S73`). -/
structure GovState where
  closedForGood : Bool
  owners        : List (PrincipalId × OwnerAuth)
  thresholdK    : Nat
  fallback      : Option InactivityFallback
  deriving DecidableEq, Repr, Inhabited

/-- Fixed-governance operations (never gated by mutable Waist-2 domain validators, `A1.3`). -/
inductive GovOp where
  | addOwner               (newOwner : PrincipalId) (auth : OwnerAuth) (newThresholdK : Nat)
  | removeOwner            (targetOwner : PrincipalId) (newThresholdK : Nat)
  | setThreshold           (newThresholdK : Nat) (newFallback : Option InactivityFallback)
  | issueLivenessChallenge
  | recordHeartbeat        (owner : PrincipalId)
  | closeLaneForGood
  deriving DecidableEq, Repr, Inhabited

def verifySingleCoreSig (pubKey msg sig : String) : Bool :=
  sig == expectedSigToken "ed25519" pubKey msg

/-- Verifies an owner's direct core key or `groupK`-of-`memberPubKeys` witnessed group signature. -/
def verifyOwnerAuth (auth : OwnerAuth) (msg : String) (sigs : List (String × String)) : Bool :=
  match auth with
  | .coreKey pk =>
      sigs.any (fun (k, sig) => k == pk && verifySingleCoreSig pk msg sig)
  | .witnessedGroup _ _ memberKeys gk =>
      let validMembers := memberKeys.filter (fun pk =>
        sigs.any (fun (k, sig) => k == pk && verifySingleCoreSig pk msg sig))
      decide (gk ≥ 1) && decide (validMembers.length ≥ gk)

def eraseDupPrincipals : List PrincipalId → List PrincipalId
  | [] => []
  | p :: ps =>
      let rest := eraseDupPrincipals ps
      if rest.contains p then rest else p :: rest

/-- Counts DISTINCT PRE-EXISTING standing owners in `gov.owners` who signed `govMsg` (`A1.8` fix). -/
def validPreExistingOwnerSigners (gov : GovState) (govMsg : String)
    (ownerSigs : List (PrincipalId × List (String × String))) : List PrincipalId :=
  let matched := gov.owners.filterMap (fun (ownerId, auth) =>
    match ownerSigs.find? (fun (p, _) => p == ownerId) with
    | none => none
    | some (_, sigPairs) =>
        if verifyOwnerAuth auth govMsg sigPairs then some ownerId else none)
  eraseDupPrincipals matched

/-- Effective required owner quorum `k`, enforcing `S73` (`n >= 2 -> k >= 2`) when `cfg.enforceS73 = true`. -/
def requiredOwnerQuorum (cfg : FloorConfig) (gov : GovState) (currentTick : Nat) : Nat :=
  let rawK : Nat :=
    match gov.fallback with
    | none => gov.thresholdK
    | some fb =>
        match fb.challengeIssuedAtTick with
        | none => gov.thresholdK
        | some t0 =>
            if currentTick ≥ t0 + fb.afterTicks then Nat.max 1 fb.fallbackK
            else gov.thresholdK
  if cfg.enforceS73 && gov.owners.length ≥ 2 then Nat.max 2 rawK
  else Nat.max 1 rawK

/-- Well-formedness invariant of `GovState` (`Never 4`: never zero valid signer sets unless `closedForGood`,
    never `closedForGood` on `:base`, and `n >= 2 -> thresholdK >= 2` when `enforceS73`). -/
def GovState.WellFormed (cfg : FloorConfig) (laneId : LaneId) (gov : GovState) : Bool :=
  if gov.closedForGood then
    laneId != .base
  else
    decide (1 ≤ gov.thresholdK) &&
    decide (gov.thresholdK ≤ gov.owners.length) &&
    (!cfg.enforceS73 || decide (gov.owners.length < 2) || decide (gov.thresholdK ≥ 2))

/-- Executes and checks a fixed-governance transition in reserved room (`A1.3`, `A1.8`, `S72`, `S73`). -/
def applyGovOp (cfg : FloorConfig) (laneId : LaneId) (gov : GovState) (currentTick : Nat)
    (govMsg : String) (ownerSigs : List (PrincipalId × List (String × String)))
    (op : GovOp) : Except String GovState :=
  if gov.closedForGood then .error "lane-closed-for-good"
  else
    let signers := validPreExistingOwnerSigners gov govMsg ownerSigs
    let reqK := requiredOwnerQuorum cfg gov currentTick
    match op with
    | .issueLivenessChallenge =>
        if signers.isEmpty then .error "gov-no-valid-owner-sig"
        else
          let nextFb := gov.fallback.map (fun fb =>
            { fb with challengeIssuedAtTick := some currentTick, challengedResponded := signers })
          .ok { gov with fallback := nextFb }
    | .recordHeartbeat owner =>
        if !signers.contains owner then .error "gov-heartbeat-not-signed-by-owner"
        else
          let nextFb := gov.fallback.map (fun fb =>
            if fb.challengedResponded.contains owner then fb
            else { fb with challengedResponded := owner :: fb.challengedResponded })
          .ok { gov with fallback := nextFb }
    | .closeLaneForGood =>
        if laneId == .base then .error "base-never-closes"
        else if signers.length < reqK then .error "gov-quorum-not-met"
        else .ok { gov with closedForGood := true }
    | .addOwner newOwner auth newK =>
        if signers.length < reqK then .error "gov-quorum-not-met-for-add-owner"
        else if gov.owners.any (fun (p, _) => p == newOwner) then .error "owner-already-present"
        else
          let nextOwners := gov.owners ++ [(newOwner, auth)]
          let nextGov := { gov with owners := nextOwners, thresholdK := newK }
          if nextGov.WellFormed cfg laneId then .ok nextGov
          else .error "gov-invalid-post-threshold"
    | .removeOwner targetOwner newK =>
        if signers.length < reqK then .error "gov-quorum-not-met-for-remove-owner"
        else if !gov.owners.any (fun (p, _) => p == targetOwner) then .error "owner-not-found"
        else
          let nextOwners := gov.owners.filter (fun (p, _) => p != targetOwner)
          let nextGov := { gov with owners := nextOwners, thresholdK := newK }
          if nextGov.WellFormed cfg laneId then .ok nextGov
          else .error "gov-would-leave-dead-end-or-violate-s73"
    | .setThreshold newK newFb =>
        if signers.length < reqK then .error "gov-quorum-not-met-for-threshold"
        else
          let nextGov := { gov with thresholdK := newK, fallback := newFb }
          if nextGov.WellFormed cfg laneId then .ok nextGov
          else .error "gov-invalid-threshold"

/-! ## 4. Judged Lines, Per-Part Projected Logs, Materialized Indexes, & Receipts -/

/-- Individual fact write inside an arrived act (`Call 3`: carries target `part` and 3-state `op`). -/
structure FactWrite where
  part   : PartId
  entity : String
  key    : String
  op     : FactOp
  deriving Repr, BEq, Inhabited

/-- Compare-and-set precondition (`Call 6b`: requires `:see` on `part` to prevent `A2.4` CAS read oracles!). -/
structure CasExpect where
  part            : PartId
  entity          : String
  key             : String
  expectedPartSeq : Nat -- `0` = expect not yet written
  deriving DecidableEq, Repr, Inhabited

/-- Automated wakeup provenance & cascade/hop accounting (`Line 7`, `W2.6`, `Hook H6`). -/
structure WakeEnvelope where
  fromPart      : PartRef
  fromPartSeq   : Nat
  watchId       : String
  isCrossLane   : Bool -- `true` = draws from subscriber's epoch watch quota; `false` = intra-swarm cascade split
  hopDepth      : Nat
  cascadeBudget : Nat
  childBudgets  : List Nat
  deriving DecidableEq, Repr, Inhabited

/-- Authority claimed by an act (`underPermId`, inline `Voucher`, or fixed-governance signatures). -/
inductive ActAuth where
  | byPerm    (permId : String)
  | byVoucher (v : Voucher)
  | byGov     (ownerSigs : List (PrincipalId × List (String × String)))
  deriving DecidableEq, Repr, Inhabited

/-- Permission or `Release` mutation carried by an act (`Never 3`). -/
inductive PermMutation where
  | grantPerm    (rec : PermissionRecord)
  | endPerm      (targetPermId : String)
  | grantRelease (rel : ReleaseRecord)
  | endRelease   (releaseId : String)
  | redeemBaseLimitVoucher (newFuelLimit : Nat) (newByteLimit : Nat) (opSeal : String)
  deriving DecidableEq, Repr, Inhabited

/-- Registered Waist-2 pure index fold (`W2.7`, `Hook H5`). -/
structure IndexRegistration where
  indexId    : String
  foldDigest : String
  status     : IndexStatus
  atPartSeq  : Nat
  revSeq     : Nat
  deriving DecidableEq, Repr, Inhabited

/-- Watch subscription registered on a readable part (`W2.6`). -/
structure WatchSub where
  watchId        : String
  watchedPart    : PartRef
  subscriberLane : LaneId
  agentWho       : PrincipalId
  deriving DecidableEq, Repr, Inhabited

/-- Arrived act submitted to a lane's gate. -/
structure ArrivedAct where
  actId               : String
  who                 : PrincipalId
  callerSigValid      : Bool             -- verified caller session/core key (`Never 1`)
  lane                : LaneId
  auth                : ActAuth
  basedOn             : List CasExpect   -- optional CAS (`Call 6b`)
  facts               : List FactWrite
  permMutations       : List PermMutation
  govOp               : Option GovOp
  witnessBasePoints   : List BasePoint   -- cross-line act witnesses cited (`Line 2`, `A3.4`)
  sealedObs           : List (Val × String × String) -- `(payload, opPubKey, seal)` (`Never 1`, `W2.8`)
  outboundNetEndpoint : Option String    -- external-world HTTP/network egress intent (`A1.7`)
  codeDigestUsed      : Option String    -- bundle digest if executed by a tool/reaction (`Release.viaCode`)
  registerIndexes     : List (PartId × String × String) -- `(part, indexId, foldDigest)`
  forkFromParts       : List (PartId × PartRef)         -- `(localDraftPart, upstreamSourcePart)` (`H6`)
  doorTime            : Nat
  wake                : Option WakeEnvelope
  deriving Repr, Inhabited

/-- Gate verdict (`Line 1`). -/
inductive GateVerdict where
  | taken
  | refused (reason : String)
  deriving DecidableEq, Repr, Inhabited

/-- Internal full-line decision record (`$$line[lane, lineSeq]` — visible ONLY to full-part owners/auditors). -/
structure JudgedLineEntry where
  lineSeq    : Nat
  actId      : String
  actDigest  : String
  verdict    : GateVerdict
  ruleDigest : String
  basePoint  : BasePoint
  rawAct     : ArrivedAct
  deriving Repr, Inhabited

/-- Projected per-part `Taken` log entry (`$$part-log[lane, part, partSeq]` — uniform per-part clearance!).
    Notice: zero `lineSeq`, zero sibling-part facts, re-indexed local facts `0..m-1`, and `part`-only `basedOn`! -/
structure PartLogEntry where
  partSeq        : Nat
  revSeq         : Nat
  actId          : String
  who            : PrincipalId
  ruleDigest     : String
  basePoint      : BasePoint
  projectedFacts : List (Nat × String × String × FactOp) -- `(partFactIdx, entity, key, op)` (`A2.2`)
  partBasedOn    : List CasExpect                        -- retained for `Call 6b` conflict visibility!
  deriving Repr, BEq, Inhabited

/-- Stamp-scrubbed gate-sealed receipt returned to `act.who` (`$$answers[lane, actId]`, `A2.3` + `H4` fix):
    Contains ZERO `lineSeq`, and includes `(part, partSeq)` ONLY for parts where `act.who` holds `:see`! -/
structure AnswerReceipt where
  actId           : String
  actDigest       : String
  verdict         : GateVerdict
  ruleDigest      : String
  basePoint       : BasePoint
  doorTime        : Nat
  visiblePartSeqs : List (PartId × Nat) -- scrubbed unless `:who` holds `:see` on `part`!
  gateSeal        : String              -- verifiable by `W2.5` triage on `S33` raised refusals (`H4`)
  deriving DecidableEq, Repr, Inhabited

/-- Mutable materialized state of one `part` inside a lane. -/
structure PartState where
  headPartSeq    : Nat := 0
  revSeq         : Nat := 0
  immutablePublic: Bool := false
  clearanceFloor : List PartRef := []            -- `Hook H6` draft-fork anti-laundering floor
  partValidator  : Option String := none         -- optional Waist-2 validator digest in `cas`
  places         : List PlaceCell := []
  partLog        : List PartLogEntry := []       -- contiguous `1..headPartSeq` (`Taken` only!)
  indexes        : List IndexRegistration := []
  indexBuckets   : List (String × BucketPage) := []
  senderQuotas   : List (PrincipalId × Nat) := [] -- keyed by `rootAccountablePrincipal` (`A2.4`)
  maxQuotaPerRoot: Nat := 64

/-- Per-lane durable state on its assigned Rama task. -/
structure LaneState where
  laneId              : LaneId
  taskId              : TaskId
  lastLineSeq         : Nat := 0
  lastBasePoint       : BasePoint
  gov                 : GovState
  permissions         : List PermissionRecord := []
  releases            : List ReleaseRecord := []
  spentVouchers       : List String := []         -- single-use `#voucher` spend set (`W2.8`)
  consumedWakeups     : List (String × Nat) := [] -- `(watchId, fromPartSeq)` single-fire guard (`Line 7`)
  watchQuotaRemaining : Nat := 64                 -- subscriber-funded per-epoch watch quota (`H6`)
  customFuelLimit     : Option Nat := none
  customByteLimit     : Option Nat := none
  localCas            : List (String × Expr15) := []
  line                : List JudgedLineEntry := []
  answers             : List (String × AnswerReceipt) := []
  parts               : List (PartId × PartState) := []

/-- Global multi-task cluster state (`World`). -/
structure World where
  cfg           : FloorConfig
  currentTick   : Nat
  operatorKey   : String
  colocatedBase : TaskId → ColocatedBaseHead
  lanes         : List LaneState
  runTaints     : List (PrincipalId × List PartRef) -- stateful `:run.<id>` / `:agent.<id>` accumulated taint
  watches       : List WatchSub
  inFlightCascades : List Nat                       -- pending intra-swarm child cascade budgets

/-! ## 5. Pure Lookup, Clearance, Rebuild, & Live-Proxy Helpers -/

def LaneState.getPart (ls : LaneState) (p : PartId) : PartState :=
  match ls.parts.find? (fun (pid, _) => pid == p) with
  | some (_, ps) => ps
  | none => {}

def LaneState.setPart (ls : LaneState) (p : PartId) (ps : PartState) : LaneState :=
  let filtered := ls.parts.filter (fun (pid, _) => pid != p)
  { ls with parts := (p, ps) :: filtered }

def World.getLane? (w : World) (lid : LaneId) : Option LaneState :=
  w.lanes.find? (fun l => l.laneId == lid)

def World.setLane (w : World) (ls : LaneState) : World :=
  let filtered := w.lanes.filter (fun l => l.laneId != ls.laneId)
  { w with lanes := ls :: filtered }

def PartState.toSnapshot (ps : PartState) : PartSnapshot where
  headPartSeq    := ps.headPartSeq
  revSeq         := ps.revSeq
  clearanceFloor := ps.clearanceFloor
  places         := ps.places
  indexBuckets   := ps.indexBuckets

def World.toStoreSnapshot (w : World) : StoreSnapshot where
  partView := fun pref =>
    match w.getLane? pref.lane with
    | none => { headPartSeq := 0, revSeq := 0, clearanceFloor := [], places := [], indexBuckets := [] }
    | some ls => (ls.getPart pref.part).toSnapshot

/-- Direct `:see` check on a single `(lane, part)` (ignoring `clearanceFloor` recursion). -/
def holdsDirectPartRight (ls : LaneState) (baseHead : ColocatedBaseHead)
    (who : PrincipalId) (part : PartId) (right : RightAtom) : Bool :=
  let isStandingOwner := !ls.gov.closedForGood && ls.gov.owners.any (fun (p, _) => p == who)
  if isStandingOwner then true
  else
    ls.permissions.any (fun pr =>
      holderMatches pr.holder who &&
      effectivePermCoversPart ls.permissions pr.permId part &&
      (effectivePermRights ls.permissions baseHead pr.permId).contains right)

/-- Full Line-4 `:see` clearance including `Hook H6` draft-fork `clearanceFloor` anti-laundering check:
    `who` may see `target` iff `who` holds `:see` on `target` AND on every `floorRef ∈ target.clearanceFloor`! -/
def maySeePart (w : World) (who : PrincipalId) (target : PartRef) : Bool :=
  match w.getLane? target.lane with
  | none => false
  | some ls =>
      let baseHead := w.colocatedBase ls.taskId
      let ps := ls.getPart target.part
      (ps.immutablePublic || holdsDirectPartRight ls baseHead who target.part .see) &&
      ps.clearanceFloor.all (fun floorRef =>
        match w.getLane? floorRef.lane with
        | none => false
        | some fls =>
            let fBase := w.colocatedBase fls.taskId
            let fps := fls.getPart floorRef.part
            fps.immutablePublic || holdsDirectPartRight fls fBase who floorRef.part .see)

/-- `e/server` `revSeq` live-proxy gate (`A4` post-revoke push-leak elimination, `Hook H5`):
    Emits `BucketPage` to client ONLY while `page.revSeq <= verifiedRevSeq`! -/
def serverProxyEmitGate (verifiedRevSeq : Nat) (page : BucketPage) : Option BucketPage :=
  if page.revSeq ≤ verifiedRevSeq then some page else none

/-- Deterministic fold rebuilding current places from `PartLogEntry`s (`Line 1`, `A3.3`, `Never 5`):
    Consults ZERO live clocks, ZERO sockets, ZERO external Call-6a vault keys, and NEVER re-runs validators! -/
def applyPlaceWrite (places : List PlaceCell) (partSeq revSeq : Nat) (who : PrincipalId)
    (entity key : String) (op : FactOp) : List PlaceCell :=
  let filtered := places.filter (fun c => !(c.entity == entity && c.key == key))
  { entity := entity, key := key, partSeq := partSeq, revSeq := revSeq, op := op, who := who } :: filtered

def rebuildPlacesFromPartLog (entries : List PartLogEntry) : List PlaceCell :=
  entries.foldl (fun acc entry =>
    entry.projectedFacts.foldl (fun acc2 (_, e, k, op) =>
      applyPlaceWrite acc2 entry.partSeq entry.revSeq entry.who e k op) acc) []

/-! ## 6. Pre-Gate Hygiene, Taint / `Release`, `#voucher` Redemption, & Index Folds -/

def factOpWellFormed : FactOp → Bool
  | .value v => v.WellFormed
  | .hide | .inherit => true

/-- Pre-evaluator edge & value hygiene (`A3.5`, `Hook H2`: blocks 65,533-zero BigDecimal stalls in O(size)). -/
def actValuesWellFormed (act : ArrivedAct) : Bool :=
  act.facts.all (fun fw => factOpWellFormed fw.op) &&
  act.sealedObs.all (fun (v, _, _) => v.WellFormed)

def actTotalFactBytes (act : ArrivedAct) : Nat :=
  act.facts.foldl (fun acc fw =>
    acc + 16 + fw.entity.utf8ByteSize + fw.key.utf8ByteSize +
    match fw.op with | .value v => v.byteWeight | _ => 4) 0

def actDigestOf (act : ArrivedAct) : String :=
  s!"act-digest:{act.actId}:who={reprStr act.who}:lane={reprStr act.lane}:facts={reprStr act.facts}:perms={reprStr act.permMutations}:gov={reprStr act.govOp}:net={reprStr act.outboundNetEndpoint}:cas={reprStr act.basedOn}:idx={reprStr act.registerIndexes}:fork={reprStr act.forkFromParts}"

def makeReceipt (opKey : String) (act : ArrivedAct) (verdict : GateVerdict)
    (ruleDigest : String) (bp : BasePoint) (visSeqs : List (PartId × Nat)) : AnswerReceipt :=
  let d := actDigestOf act
  let payload := Val.mkVec [.vstr act.actId, .vstr d, .vstr (reprStr verdict), .vstr ruleDigest, .vstr bp.genesisId, .vint (Int.ofNat bp.stamp)]
  { actId := act.actId
    actDigest := d
    verdict := verdict
    ruleDigest := ruleDigest
    basePoint := bp
    doorTime := act.doorTime
    visiblePartSeqs := visSeqs
    gateSeal := expectedBoundarySeal opKey payload }

/-- Lookup accumulated session taint for stateful `:run.<id>` / `:agent.<id>`; humans are NEVER tainted (`Line 7`). -/
def getPrincipalTaint (w : World) (who : PrincipalId) : List PartRef :=
  match who with
  | .person _ => [] -- Line 7: "A human person is never tainted — she is the one who authorizes a release."
  | _ =>
      match w.runTaints.find? (fun (p, _) => p == who) with
      | none => []
      | some (_, ts) => ts

def setPrincipalTaint (w : World) (who : PrincipalId) (ts : List PartRef) : World :=
  match who with
  | .person _ => w
  | _ =>
      let filtered := w.runTaints.filter (fun (p, _) => p != who)
      { w with runTaints := (who, ts) :: filtered }

/-- Non-subsumption across distinct mutable parts (`W2.6` Side B derivation + `Hook H6` fork floor):
    `src` flows to `dst` without a `release` iff `src == dst`, `src` is immutable-public,
    or `dst` carries `src` in its structural `clearanceFloor`! -/
def partFlowAllowedWithoutRelease (w : World) (src dst : PartRef) : Bool :=
  if src == dst then true
  else
    match w.getLane? src.lane, w.getLane? dst.lane with
    | some srcLs, some dstLs =>
        (srcLs.getPart src.part).immutablePublic ||
        (dstLs.getPart dst.part).clearanceFloor.contains src
    | _, _ => false

def releaseCoversFlow (currentTick : Nat) (rels : List ReleaseRecord)
    (src : PartRef) (sink : ReleaseSink) (codeDigestOpt : Option String) : Bool :=
  rels.any (fun r =>
    r.active &&
    (match r.untilTick with | none => true | some maxT => decide (currentTick ≤ maxT)) &&
    r.fromParts.contains src &&
    (match r.sink, sink with
     | .toPart t1, .toPart t2 => t1 == t2
     | .toVerdictOf p1, .toVerdictOf p2 => p1 == p2
     | .toExternal pref, .toExternal ep => ep.startsWith pref
     | _, _ => false) &&
    (r.viaCode.isEmpty ||
      match codeDigestOpt with
      | none => false
      | some cd => r.viaCode.contains cd))

/-- Enforces `Never 6` & `A1.7` (outbound external-world egress = clearance `∅`, requiring `release` whenever tainted!). -/
def checkTaintFlows (w : World) (ls : LaneState) (taintSources : List PartRef)
    (writtenParts : List PartId) (outboundNet : Option String) (codeDigestOpt : Option String) :
    Except String Unit :=
  let internalOk := writtenParts.all (fun dstPart =>
    let dstRef : PartRef := ⟨ls.laneId, dstPart⟩
    taintSources.all (fun src =>
      partFlowAllowedWithoutRelease w src dstRef ||
      releaseCoversFlow w.currentTick ls.releases src (.toPart dstRef) codeDigestOpt))
  if !internalOk then .error "tainted-cross-part-write-without-release"
  else
    match outboundNet with
    | none => .ok ()
    | some endpoint =>
        let egressOk := taintSources.all (fun src =>
          (match w.getLane? src.lane with
           | some srcLs => (srcLs.getPart src.part).immutablePublic
           | none => false) ||
          releaseCoversFlow w.currentTick ls.releases src (.toExternal endpoint) codeDigestOpt)
        if egressOk then .ok ()
        else .error "unreleased-tainted-external-egress"

/-- Local target-line capability `#voucher` verification (`W2.8`, `Hook H6` — zero cross-line mutable lookup!). -/
def verifyLocalVoucher (ls : LaneState) (baseHead : ColocatedBaseHead) (currentTick : Nat)
    (who : PrincipalId) (v : Voucher) : Except String (List RightAtom) :=
  if v.target.lane != ls.laneId then .error "voucher-wrong-target-lane"
  else if ls.spentVouchers.contains v.voucherId then .error "voucher-already-spent"
  else if !(match v.holder with | none => true | some h => h == who) then .error "voucher-holder-mismatch"
  else if !(match v.mode with | .once => true | .untilTick maxT => decide (currentTick ≤ maxT)) then
    .error "voucher-expired"
  else
    let sigMsg := s!"voucher:{v.voucherId}:parent={v.parentPermId}"
    let giverKey := reprStr v.giver
    if !verifySingleCoreSig giverKey sigMsg v.giverSig then .error "voucher-bad-signature"
    else
      match ls.permissions.find? (fun p => p.permId == v.parentPermId) with
      | none => .error "voucher-parent-perm-missing"
      | some parentPerm =>
          if parentPerm.holder != .party v.giver then .error "voucher-giver-not-parent-holder"
          else if !effectivePermCoversPart ls.permissions v.parentPermId v.target.part then .error "voucher-parent-part-mismatch"
          else
            let parentEff := effectivePermRights ls.permissions baseHead v.parentPermId
            if v.allows.all (fun r => parentEff.contains r && r != .owner) then
              .ok v.allows
            else .error "voucher-widens-beyond-parent"

/-- Upsert/delete inside `<= 64`-entry subindexed `BucketPage`s (`$rama-pitfalls` #8/#9). -/
def applyBucketEdits (partSeq revSeq : Nat) (indexId : String)
    (buckets : List (String × BucketPage)) (outputVal : Val) : List (String × BucketPage) :=
  outputVal.toSeqItems.foldl (fun acc editItem =>
    match editItem.toSeqItems with
    | [.vkw ":put", .vstr bKey, .vstr eKey, eVal] =>
        let compKey := indexId ++ ":" ++ bKey
        let prevPage : BucketPage :=
          match acc.find? (fun (k, _) => k == compKey) with
          | some (_, pg) => pg
          | none => { bucketKey := bKey, atPartSeq := partSeq, revSeq := revSeq, items := [] }
        let withoutKey := prevPage.items.filter (fun (ek, _) => ek != eKey)
        let cappedItems := ((eKey, eVal) :: withoutKey).take maxBucketPageItems
        let newPage : BucketPage :=
          { bucketKey := bKey, atPartSeq := partSeq, revSeq := revSeq, items := cappedItems }
        (compKey, newPage) :: acc.filter (fun (k, _) => k != compKey)
    | [.vkw ":del", .vstr bKey, .vstr eKey] =>
        let compKey := indexId ++ ":" ++ bKey
        match acc.find? (fun (k, _) => k == compKey) with
        | none => acc
        | some (_, prevPage) =>
            let newPage : BucketPage :=
              { prevPage with
                atPartSeq := partSeq
                revSeq := revSeq
                items := prevPage.items.filter (fun (ek, _) => ek != eKey) }
            (compKey, newPage) :: acc.filter (fun (k, _) => k != compKey)
    | _ => acc) buckets

/-- Fault-isolated incremental `W2.7` index fold execution (`W2.7` Condition b, `Hook H5`):
    Over-budget or faulting index folds NEVER refuse the act — they discard partial edits and mark `.stale`! -/
def runPartIndexesFaultIsolated (storeSnap : StoreSnapshot) (baseHead : ColocatedBaseHead)
    (localCas : List (String × Expr15)) (laneId : LaneId) (partId : PartId)
    (fuelBudget byteBudget : Nat) (deltaVal : Val) (ps : PartState) : PartState :=
  let casLookup := fun d =>
    match localCas.find? (fun (k, _) => k == d) with
    | some (_, ast) => some ast
    | none => (baseHead.baseCas.find? (fun (k, _) => k == d)).map Prod.snd
  let allowedForIndex : PartRef → Bool := fun pref =>
    pref == ⟨laneId, partId⟩ || pref == ⟨.base, .exportPart⟩
  let evalCfg : EvalConfig := {
    primSuite := baseHead.primSuite
    casLookup := casLookup
    ctxInput := deltaVal
    allowedReadParts := allowedForIndex
    store := storeSnap
  }
  let (nextRegs, nextBuckets) := ps.indexes.foldl
    (fun (regsAcc, bAcc) reg =>
      match reg.status with
      | .stale r => (regsAcc ++ [{ reg with status := .stale r }], bAcc)
      | .live | .backfilling =>
          match casLookup reg.foldDigest with
          | none =>
              (regsAcc ++ [{ reg with status := .stale "missing-fold-digest" }], bAcc)
          | some foldAst =>
              match runTree15 fuelBudget byteBudget 16 evalCfg foldAst with
              | .error err =>
                  -- W2.7 Condition (b): fault marks ONLY this index `.stale`, preserving committed act!
                  (regsAcc ++ [{ reg with status := .stale (reprStr err) }], bAcc)
              | .ok (editsVal, _, _) =>
                  let updatedB := applyBucketEdits ps.headPartSeq ps.revSeq reg.indexId bAcc editsVal
                  (regsAcc ++ [{ reg with status := .live, atPartSeq := ps.headPartSeq, revSeq := ps.revSeq }],
                   updatedB))
    ([], ps.indexBuckets)
  { ps with indexes := nextRegs, indexBuckets := nextBuckets }

/-! ## 7. Unified Gate Decision & Multi-Part Commit (`judgeAndApplyAct`) -/

def enumerateFactsWithLocalIndex : Nat → List FactWrite → List (Nat × String × String × FactOp)
  | _, [] => []
  | idx, fw :: rest => (idx, fw.entity, fw.key, fw.op) :: enumerateFactsWithLocalIndex (idx + 1) rest

def eraseDupParts : List PartId → List PartId
  | [] => []
  | p :: ps =>
      let rest := eraseDupParts ps
      if rest.contains p then rest else p :: rest

/-- Transient cross-task microbatch skew outcome vs. durable recorded gate verdict (`A3.4`). -/
inductive GateOutcome where
  | transientSkew (reason : String) -- `:base-point-not-yet-replicated` (retried when task replica catches up)
  | recorded      (world' : World) (receipt : AnswerReceipt)

/-- Helper recording a `Refused` act on internal `line` WITHOUT touching any `PartState`, `partSeq`,
    `gov`, `permissions`, or `indexBuckets`, and scrubbing all hidden `partSeq`s from `AnswerReceipt` (`A2.3`). -/
def recordRefusedOnLane (w : World) (ls : LaneState) (baseHead : ColocatedBaseHead)
    (act : ArrivedAct) (ruleDigest : String) (reason : String) : GateOutcome :=
  let receipt := makeReceipt w.operatorKey act (.refused reason) ruleDigest baseHead.point []
  let nextLineSeq := ls.lastLineSeq + 1
  let lineEntry : JudgedLineEntry := {
    lineSeq := nextLineSeq
    actId := act.actId
    actDigest := receipt.actDigest
    verdict := .refused reason
    ruleDigest := ruleDigest
    basePoint := baseHead.point
    rawAct := act
  }
  let ls' : LaneState := {
    ls with
    lastLineSeq := nextLineSeq
    lastBasePoint := baseHead.point
    line := ls.line ++ [lineEntry]
    answers := (act.actId, receipt) :: ls.answers
  }
  .recorded (w.setLane ls') receipt

/-- Checks permission mutations against `Never 3` (`A5`: rights only narrow on lending, ending preserves
    parent chain, nothing lent can end what it is lent from, and `clearanceFloor` parts cannot open to `:anyone`!). -/
def checkAndApplyPermMutations (cfg : FloorConfig) (ls : LaneState) (baseHead : ColocatedBaseHead)
    (actorWho : PrincipalId) (actedUnderPermOpt : Option String) (actorRights : List RightAtom)
    (muts : List PermMutation) : Except String (LaneState × List PartId) :=
  muts.foldlM
    (fun (curLs, narrowedParts) m =>
      match m with
      | .grantPerm newRec =>
          if curLs.permissions.any (fun p => p.permId == newRec.permId) then
            .error "perm-id-already-used"
          else if newRec.allows.contains .owner then
            -- A1.8: Owner additions MUST go through `GovOp.addOwner` with `thresholdK` quorum!
            .error "owner-grant-must-use-fixed-gov-quorum"
          else
            -- Hook H6 anti-laundering: cannot open a fork-tainted (`clearanceFloor != []`) part to `:anyone`!
            let opensPublic := newRec.holder == .anyone || newRec.holder == .anyoneSignedIn
            let violatesFloor := opensPublic &&
              curLs.parts.any (fun (pid, ps) =>
                !ps.clearanceFloor.isEmpty && permCoversPart newRec pid)
            if violatesFloor then .error "cannot-open-fork-tainted-part-to-anyone"
            else
              let isLoanToAgentOrRun :=
                match newRec.holder with
                | .party (.agent _) | .party (.run _) => true
                | _ => false
              if isLoanToAgentOrRun && newRec.lentFromId.isNone then
                .error "agent-or-run-grant-must-be-lent"
              else if !newRec.allows.all (fun r => actorRights.contains r) then
                .error "grant-widens-beyond-giver"
              else if !isLoanToAgentOrRun && !actorRights.contains .give then
                .error "sharing-to-person-requires-give-right"
              else
                let isStandingOwner : Bool :=
                  !curLs.gov.closedForGood && curLs.gov.owners.any (fun (p, _) => p == actorWho)
                let partsNarrowOk : Bool :=
                  match actedUnderPermOpt with
                  | some actedId => effectivePermCoversTargetParts curLs.permissions actedId newRec.parts
                  | none => isStandingOwner || actorRights.contains .owner
                if !partsNarrowOk then .error "grant-widens-parts-beyond-acted-permission"
                else
                  let actedIsLent : Bool :=
                    match actedUnderPermOpt with
                    | none => false
                    | some actedId =>
                        curLs.permissions.any (fun p => p.permId == actedId && p.lentFromId.isSome)
                  let validParentLink : Bool :=
                    match newRec.lentFromId, actedUnderPermOpt with
                    | none, some _ => isStandingOwner && !actedIsLent
                    | none, none   => isStandingOwner
                    | some lf, some actedId => lf == actedId
                    | some lf, none =>
                        isStandingOwner &&
                        curLs.permissions.any (fun p => p.permId == lf && p.active && p.holder == .party actorWho)
                  if !validParentLink then .error "loan-must-chain-from-acted-permission"
                  else
                    .ok ({ curLs with permissions := newRec :: curLs.permissions }, narrowedParts)
      | .endPerm targetId =>
          match curLs.permissions.find? (fun p => p.permId == targetId && p.active) with
          | none => .error "target-perm-not-active"
          | some targetPerm =>
              -- A5 ("Nothing that is lent can be used to end what it is lent from")!
              let violatesA5 : Bool :=
                match actedUnderPermOpt with
                | none => false
                | some actedId =>
                    actedId != targetId && isLoanAncestor curLs.permissions targetId actedId
              if violatesA5 then .error "a5-lent-cannot-end-ancestor"
              else
                let mayEnd :=
                  (targetPerm.holder == .party actorWho) ||
                  actorRights.contains .owner ||
                  (match actedUnderPermOpt with
                   | some actedId => isLoanAncestor curLs.permissions actedId targetId
                   | none => false)
                if !mayEnd then .error "not-authorized-to-end-perm"
                else
                  let updatedPerms := curLs.permissions.map (fun p =>
                    if p.permId == targetId then { p with active := false } else p)
                  let affected : List PartId :=
                    match targetPerm.parts with
                    | some ps => ps
                    | none => curLs.parts.map Prod.fst
                  .ok ({ curLs with permissions := updatedPerms },
                       eraseDupParts (narrowedParts ++ affected))
      | .grantRelease rel =>
          let isStandingOwner :=
            !curLs.gov.closedForGood && curLs.gov.owners.any (fun (p, _) => p == actorWho)
          let isHumanOrOwner :=
            (match actorWho with | .person _ => true | _ => false) &&
            (isStandingOwner || actorRights.contains .owner || actorRights.contains .give)
          let hasSourcePartAuth : Bool :=
            isStandingOwner ||
            (match actedUnderPermOpt with
             | none => false
             | some actedId =>
                 let eff := effectivePermRights curLs.permissions baseHead actedId
                 eff.contains .see && eff.contains .give &&
                 rel.fromParts.all (fun pf => effectivePermCoversPart curLs.permissions actedId pf.part))
          if !isHumanOrOwner || rel.givenBy != actorWho then
            .error "release-requires-human-owner-or-giver"
          else if !rel.fromParts.all (fun pf => pf.lane == curLs.laneId) then
            .error "release-must-cover-own-lane-parts"
          else if rel.fromParts.any (fun pf =>
              (curLs.getPart pf.part).clearanceFloor.any (fun fl => fl.lane != curLs.laneId)) then
            .error "cannot-locally-release-foreign-clearance-floor"
          else if !hasSourcePartAuth then
            .error "release-missing-source-part-authority"
          else
            .ok ({ curLs with releases := rel :: curLs.releases }, narrowedParts)
      | .endRelease relId =>
          match curLs.releases.find? (fun r => r.releaseId == relId && r.active) with
          | none => .error "target-release-not-active"
          | some targetRel =>
              let isStandingOwner :=
                !curLs.gov.closedForGood && curLs.gov.owners.any (fun (p, _) => p == actorWho)
              let mayEndRel :=
                isStandingOwner || actorRights.contains .owner || (targetRel.givenBy == actorWho)
              if !mayEndRel then .error "end-release-requires-owner-or-giver"
              else
                let updatedRels := curLs.releases.map (fun r =>
                  if r.releaseId == relId then { r with active := false } else r)
                let allPs := curLs.parts.map Prod.fst
                .ok ({ curLs with releases := updatedRels }, eraseDupParts (narrowedParts ++ allPs))
      | .redeemBaseLimitVoucher newFuel newBytes opSeal =>
          let voucherPayload := Val.mkVec [
            .vstr (reprStr curLs.laneId), .vint (Int.ofNat newFuel), .vint (Int.ofNat newBytes)
          ]
          let sealedOk := baseHead.trustedOpKeys.any (fun pk =>
            opSeal == expectedBoundarySeal pk voucherPayload)
          if !sealedOk then .error "unsealed-limit-voucher"
          else
            .ok ({ curLs with
                   customFuelLimit := some (Nat.min cfg.hardFuelCeiling newFuel)
                   customByteLimit := some (Nat.min cfg.hardByteCeiling newBytes) },
                 narrowedParts))
    (ls, [])

/-- Single-task atomic gate judgment & commit for an arrived act (`Line 1–7`, `Never 1–6`). -/
def judgeAndApplyAct (w : World) (act : ArrivedAct) : GateOutcome :=
  match w.getLane? act.lane with
  | none => .transientSkew "lane-not-found"
  | some ls =>
      -- Duplicate `actId` idempotency (`$rama-pitfalls` #13): return recorded standing receipt!
      match ls.answers.find? (fun (aid, _) => aid == act.actId) with
      | some (_, existingReceipt) => .recorded w existingReceipt
      | none =>
          let baseHead := w.colocatedBase ls.taskId
          let ruleDigest := baseHead.editionDigest
          -- 1. Monotonic `BasePoint` & cross-task witness skew check (`Never 2`, `A3.4`)
          if !basePointLe baseHead.dagEdges ls.lastBasePoint baseHead.point then
            .transientSkew "colocated-base-point-behind-lane"
          else if !act.witnessBasePoints.all (fun wp => basePointLe baseHead.dagEdges wp baseHead.point) then
            .transientSkew "base-point-not-yet-replicated"
          -- 2. Never 1 & Never 5 pre-gate checks (verified caller key, operator-sealed obs, scale/byte bounds)
          else if !act.callerSigValid then
            recordRefusedOnLane w ls baseHead act ruleDigest "unverified-caller-signature"
          else if !actValuesWellFormed act then
            recordRefusedOnLane w ls baseHead act ruleDigest "malformed-or-oversized-decimal-scale"
          else
            let maxBytes := Nat.min w.cfg.hardByteCeiling (ls.customByteLimit.getD baseHead.defaultBytes)
            let maxFuel  := Nat.min w.cfg.hardFuelCeiling (ls.customFuelLimit.getD baseHead.defaultFuel)
            if actTotalFactBytes act > maxBytes then
              recordRefusedOnLane w ls baseHead act ruleDigest "act-exceeds-byte-budget"
            else if !act.sealedObs.all (fun (payload, opPk, sealTok) =>
                baseHead.trustedOpKeys.contains opPk && sealTok == expectedBoundarySeal opPk payload) then
              recordRefusedOnLane w ls baseHead act ruleDigest "unsealed-outside-observation"
            else if ls.gov.closedForGood then
              recordRefusedOnLane w ls baseHead act ruleDigest "lane-closed-for-good"
            else
              -- 3. Wakeup consumption, hop-depth, conserved cascade split, & subscriber watch quota (`Line 7`, `H6`)
              let wakeCheck : Except String (Option (String × Nat) × Nat × List PartRef) :=
                match act.wake with
                | none =>
                    .ok (none, ls.watchQuotaRemaining, getPrincipalTaint w act.who)
                | some wk =>
                    if ls.consumedWakeups.contains (wk.watchId, wk.fromPartSeq) then
                      .error "wakeup-already-consumed"
                    else if wk.hopDepth > w.cfg.maxHopDepth then
                      .error "hop-depth-exceeded"
                    else
                      let childSum := wk.childBudgets.foldl (· + ·) 0
                      if wk.isCrossLane then
                        if ls.watchQuotaRemaining == 0 || 1 + childSum > ls.watchQuotaRemaining then
                          .error "subscriber-epoch-watch-quota-exhausted"
                        else
                          let baseT := getPrincipalTaint w act.who
                          let t' := if baseT.contains wk.fromPart then baseT else wk.fromPart :: baseT
                          .ok (some (wk.watchId, wk.fromPartSeq), ls.watchQuotaRemaining - (1 + childSum), t')
                      else
                        if !w.inFlightCascades.contains wk.cascadeBudget ||
                           wk.cascadeBudget == 0 || childSum + 1 > wk.cascadeBudget then
                          .error "conserved-cascade-budget-exhausted"
                        else
                          let baseT := getPrincipalTaint w act.who
                          let t' := if baseT.contains wk.fromPart then baseT else wk.fromPart :: baseT
                          .ok (some (wk.watchId, wk.fromPartSeq), ls.watchQuotaRemaining, t')
              match wakeCheck with
              | .error wErr => recordRefusedOnLane w ls baseHead act ruleDigest wErr
              | .ok (consumedOpt, nextWatchQuota, effectiveTaint) =>
                  -- 4. Authority & Fixed Governance Path (`Line 3`, `A1.3`, `A1.4`, `A1.8`, `A5`, `W2.8`)
                  let touchedParts := eraseDupParts (
                    act.facts.map FactWrite.part ++
                    act.registerIndexes.map (fun (p, _, _) => p) ++
                    act.forkFromParts.map Prod.fst)
                  let authResult : Except String (List RightAtom × Option String × Option String × GovState) :=
                    match act.auth with
                    | .byGov ownerSigs =>
                        match act.govOp with
                        | none => .error "by-gov-requires-gov-op"
                        | some gop =>
                            if !act.facts.isEmpty || !act.permMutations.isEmpty then
                              .error "fixed-gov-path-takes-pure-gov-op-only"
                            else
                              let govMsg := s!"gov:{act.actId}:{reprStr gop}"
                              match applyGovOp w.cfg ls.laneId ls.gov w.currentTick govMsg ownerSigs gop with
                              | .error gErr => .error gErr
                              | .ok nextGov => .ok ([.see, .write, .appendOwn, .give, .owner], none, none, nextGov)
                    | .byPerm pid =>
                        if act.govOp.isSome then .error "gov-op-requires-core-key-gov-auth"
                        else
                          match ls.permissions.find? (fun p => p.permId == pid) with
                          | none => .error "no-standing"
                          | some pr =>
                              if !holderMatches pr.holder act.who then .error "no-standing"
                              else if !touchedParts.all (effectivePermCoversPart ls.permissions pid) then .error "no-standing"
                              else
                                let eff := effectivePermRights ls.permissions baseHead pid
                                if eff.isEmpty then .error "no-standing"
                                else .ok (eff, some pid, none, ls.gov)
                    | .byVoucher v =>
                        if act.govOp.isSome then .error "voucher-cannot-execute-gov-op"
                        else if !touchedParts.all (· == v.target.part) then .error "no-standing"
                        else
                          match verifyLocalVoucher ls baseHead w.currentTick act.who v with
                          | .error _ => .error "no-standing"
                          | .ok vRights =>
                              let spendOpt := match v.mode with | .once => some v.voucherId | .untilTick _ => none
                              .ok (vRights, some v.parentPermId, spendOpt, ls.gov)
                  match authResult with
                  | .error authErr =>
                      -- Leak Case (c1) guard: constant refusal BEFORE any place, CAS, quota, or validator read!
                      recordRefusedOnLane w ls baseHead act ruleDigest authErr
                  | .ok (actorRights, actedPermOpt, spentVoucherOpt, nextGov) =>
                      -- 5. Part write / `:appendOwn` blind-inbox / CAS oracle / root-sender quota checks (`A2.4`, `H4`)
                      let hasWrite := actorRights.contains .write || actorRights.contains .owner
                      let hasAppendOwn := actorRights.contains .appendOwn
                      let rootWho := rootAccountablePrincipal ls.permissions act.who actedPermOpt
                      let rootPrefix := reprStr rootWho
                      let writeRightOk :=
                        act.facts.isEmpty ||
                        hasWrite ||
                        (hasAppendOwn && act.facts.all (fun fw => fw.entity.startsWith rootPrefix))
                      if !writeRightOk then
                        recordRefusedOnLane w ls baseHead act ruleDigest "insufficient-write-or-append-own-namespace"
                      else if (!act.registerIndexes.isEmpty || !act.forkFromParts.isEmpty) && !hasWrite then
                        recordRefusedOnLane w ls baseHead act ruleDigest "index-or-fork-requires-write"
                      -- CAS (`Call 6b`) requires `:see` on every CAS-inspected part to block 1-bit blind-write oracles!
                      else if !act.basedOn.all (fun ce => maySeePart w act.who ⟨ls.laneId, ce.part⟩) then
                        recordRefusedOnLane w ls baseHead act ruleDigest "cas-requires-see-on-part"
                      else
                        let casMatches := act.basedOn.all (fun ce =>
                          let ps := ls.getPart ce.part
                          let curSeq := match ps.places.find? (fun c => c.entity == ce.entity && c.key == ce.key) with
                            | none => 0
                            | some c => c.partSeq
                          curSeq == ce.expectedPartSeq)
                        if !casMatches then
                          recordRefusedOnLane w ls baseHead act ruleDigest "cas-conflict-stale-seq"
                        else
                          -- Per-root-sender isolated quota check (`A2.4`)
                          let quotaOk := touchedParts.all (fun pid =>
                            let ps := ls.getPart pid
                            let used := match ps.senderQuotas.find? (fun (p, _) => p == rootWho) with
                              | none => 0
                              | some (_, c) => c
                            used + 1 ≤ ps.maxQuotaPerRoot)
                          if !quotaOk then
                            recordRefusedOnLane w ls baseHead act ruleDigest "sender-isolated-quota-exceeded"
                          else
                            -- 6. Fork `clearanceFloor` attachment (`Hook H6`) & Taint / `Release` / Egress `∅` check (`Never 6`, `A1.7`)
                            let lsWithForks := act.forkFromParts.foldl (fun accLs (dstPart, srcRef) =>
                              let ps := accLs.getPart dstPart
                              let nextFloor :=
                                if ps.clearanceFloor.contains srcRef then ps.clearanceFloor
                                else srcRef :: ps.clearanceFloor
                              accLs.setPart dstPart { ps with clearanceFloor := nextFloor }) ls
                            let wForTaint := w.setLane lsWithForks
                            let expandedTaint := effectiveTaint.foldr (fun src acc =>
                              let floors := match wForTaint.getLane? src.lane with
                                | none => []
                                | some sls => (sls.getPart src.part).clearanceFloor
                              floors.foldr (fun fl a2 => if a2.contains fl then a2 else fl :: a2) acc) effectiveTaint
                            match checkTaintFlows wForTaint lsWithForks expandedTaint touchedParts act.outboundNetEndpoint act.codeDigestUsed with
                            | .error taintErr =>
                                recordRefusedOnLane w ls baseHead act ruleDigest taintErr
                            | .ok () =>
                                -- 7. Permission & `Release` mutations (`Never 3`, `A5`)
                                match checkAndApplyPermMutations w.cfg lsWithForks baseHead act.who actedPermOpt actorRights act.permMutations with
                                | .error permErr =>
                                    recordRefusedOnLane w ls baseHead act ruleDigest permErr
                                | .ok (lsAfterPerms, narrowedParts) =>
                                    -- 8. Fuel-bounded Waist-2 domain validators (STRICTLY OFF fixed governance path, `Line 3`,
                                    --    and strictly scoped to `maySeePart w act.who` + explicit `.toVerdictOf` releases, `Line 4`!)
                                    let storeSnap := w.toStoreSnapshot
                                    let casLookup := fun d =>
                                      match lsAfterPerms.localCas.find? (fun (k, _) => k == d) with
                                      | some (_, ast) => some ast
                                      | none => (baseHead.baseCas.find? (fun (k, _) => k == d)).map Prod.snd
                                    let validatorCheck : Except String Unit :=
                                      if act.govOp.isSome then .ok () -- Fixed governance path NEVER runs user validators!
                                      else
                                        touchedParts.foldlM (fun _ pid =>
                                          let ps := lsAfterPerms.getPart pid
                                          match ps.partValidator with
                                          | none => .ok ()
                                          | some valDigest =>
                                              match casLookup valDigest with
                                              | none => .error "missing-validator-bundle"
                                              | some valAst =>
                                                  let allowedForVal : PartRef → Bool := fun pref =>
                                                    maySeePart w act.who pref ||
                                                    releaseCoversFlow w.currentTick lsAfterPerms.releases pref (.toVerdictOf pid) (some valDigest)
                                                  let vCfg : EvalConfig := {
                                                    primSuite := baseHead.primSuite
                                                    casLookup := casLookup
                                                    ctxInput := .vstr act.actId
                                                    allowedReadParts := allowedForVal
                                                    store := storeSnap
                                                  }
                                                  match runTree15 maxFuel maxBytes 16 vCfg valAst with
                                                  | .error err => .error s!"validator-fault:{reprStr err}"
                                                  | .ok (verdictVal, _, _) =>
                                                      if verdictVal.truthy then .ok ()
                                                      else .error "validator-refused") ()
                                    match validatorCheck with
                                    | .error valErr =>
                                        recordRefusedOnLane w ls baseHead act ruleDigest valErr
                                    | .ok () =>
                                        -- 9. COMMIT `Taken` ACT ATOMICALLY ON LANE'S TASK!
                                        -- First bump `revSeq` on any part whose permissions/releases narrowed (`A4` fix!)
                                        let lsRevBumped := narrowedParts.foldl (fun accLs pid =>
                                          let ps := accLs.getPart pid
                                          let nextRev := ps.revSeq + 1
                                          let bumpedBuckets := ps.indexBuckets.map (fun (bk, pg) =>
                                            (bk, { pg with revSeq := nextRev }))
                                          accLs.setPart pid { ps with revSeq := nextRev, indexBuckets := bumpedBuckets }) lsAfterPerms
                                        -- Register any new `W2.7` indexes
                                        let lsIdxReg := act.registerIndexes.foldl (fun accLs (pid, idxId, foldDig) =>
                                          let ps := accLs.getPart pid
                                          let reg : IndexRegistration := {
                                            indexId := idxId
                                            foldDigest := foldDig
                                            status := if ps.headPartSeq == 0 then .live else .backfilling
                                            atPartSeq := 0
                                            revSeq := ps.revSeq
                                          }
                                          accLs.setPart pid { ps with indexes := reg :: ps.indexes.filter (·.indexId != idxId) }) lsRevBumped
                                        -- Project and commit per-part `Taken` facts (`1..headPartSeq`, re-indexed `0..m-1`, `A2.2`)
                                        let partsWithFacts := eraseDupParts (act.facts.map FactWrite.part)
                                        let (lsFactsCommitted, committedPartSeqs) := partsWithFacts.foldl
                                          (fun (accLs, seqAcc) pid =>
                                            let ps := accLs.getPart pid
                                            let nextSeq := ps.headPartSeq + 1
                                            let partFacts := act.facts.filter (fun fw => fw.part == pid)
                                            let projFacts := enumerateFactsWithLocalIndex 0 partFacts
                                            let nextPlaces := projFacts.foldl (fun plAcc (_, e, k, op) =>
                                              applyPlaceWrite plAcc nextSeq ps.revSeq act.who e k op) ps.places
                                            let partCas := act.basedOn.filter (fun ce => ce.part == pid)
                                            let logEntry : PartLogEntry := {
                                              partSeq := nextSeq
                                              revSeq := ps.revSeq
                                              actId := act.actId
                                              who := act.who
                                              ruleDigest := ruleDigest
                                              basePoint := baseHead.point
                                              projectedFacts := projFacts
                                              partBasedOn := partCas
                                            }
                                            let prevUsed := match ps.senderQuotas.find? (fun (p, _) => p == rootWho) with
                                              | none => 0
                                              | some (_, c) => c
                                            let nextQuotas := (rootWho, prevUsed + 1) :: ps.senderQuotas.filter (fun (p, _) => p != rootWho)
                                            let psCommitted : PartState := {
                                              ps with
                                              headPartSeq := nextSeq
                                              places := nextPlaces
                                              partLog := ps.partLog ++ [logEntry]
                                              senderQuotas := nextQuotas
                                            }
                                            -- Run fault-isolated `W2.7` index folds (`Hook H5`: never refuses act!)
                                            let deltaVal := Val.mkVec (projFacts.map (fun (_, e, k, op) =>
                                              Val.mkVec [.vstr e, .vstr k, encodeFactOp op]))
                                            let snapNow := (w.setLane (accLs.setPart pid psCommitted)).toStoreSnapshot
                                            let psIndexed := runPartIndexesFaultIsolated snapNow baseHead accLs.localCas
                                              accLs.laneId pid maxFuel maxBytes deltaVal psCommitted
                                            (accLs.setPart pid psIndexed, seqAcc ++ [(pid, nextSeq)]))
                                          (lsIdxReg, [])
                                        -- Scrub `visiblePartSeqs` in `AnswerReceipt` to ONLY parts `act.who` may `:see` (`A2.3`)!
                                        let wTemp := w.setLane { lsFactsCommitted with gov := nextGov }
                                        let scrubbedSeqs := committedPartSeqs.filter (fun (pid, _) =>
                                          maySeePart wTemp act.who ⟨ls.laneId, pid⟩)
                                        let receipt := makeReceipt w.operatorKey act .taken ruleDigest baseHead.point scrubbedSeqs
                                        let nextLineSeq := ls.lastLineSeq + 1
                                        let lineEntry : JudgedLineEntry := {
                                          lineSeq := nextLineSeq
                                          actId := act.actId
                                          actDigest := receipt.actDigest
                                          verdict := .taken
                                          ruleDigest := ruleDigest
                                          basePoint := baseHead.point
                                          rawAct := act
                                        }
                                        let finalLs : LaneState := {
                                          lsFactsCommitted with
                                          laneId := ls.laneId
                                          taskId := ls.taskId
                                          lastLineSeq := nextLineSeq
                                          lastBasePoint := baseHead.point
                                          gov := nextGov
                                          spentVouchers := match spentVoucherOpt with
                                            | none => lsFactsCommitted.spentVouchers
                                            | some vid => vid :: lsFactsCommitted.spentVouchers
                                          consumedWakeups := match consumedOpt with
                                            | none => lsFactsCommitted.consumedWakeups
                                            | some wkKey => wkKey :: lsFactsCommitted.consumedWakeups
                                          watchQuotaRemaining := nextWatchQuota
                                          line := ls.line ++ [lineEntry]
                                          answers := (act.actId, receipt) :: ls.answers
                                        }
                                        let wUpdated := setPrincipalTaint (w.setLane finalLs) act.who expandedTaint
                                        let nextCascades :=
                                          match act.wake with
                                          | none => wUpdated.inFlightCascades
                                          | some wk =>
                                              if wk.isCrossLane then wUpdated.inFlightCascades ++ wk.childBudgets
                                              else (wUpdated.inFlightCascades.erase wk.cascadeBudget) ++ wk.childBudgets
                                        .recorded { wUpdated with inFlightCascades := nextCascades } receipt

/-! ## 8. Small-Step Cluster Transition Relation (`StepEvent`, `step`, `Reachable`) -/

/-- Physical external and cluster events (`00-CONSTITUTION`: zero magic `:system` post-genesis oracle!). -/
inductive StepEvent where
  | submitAct          (act : ArrivedAct)
  | advanceClockEpoch  (newTick : Nat) (opSeal : String)
  | commitBasePolicy   (baseTask : TaskId) (newHead : ColocatedBaseHead) (ownerSigs : List (PrincipalId × List (String × String)))
  | replicateBaseTask  (fromTask toTask : TaskId)
  | publishCasBundle   (lane : LaneId) (who : PrincipalId) (ast : Expr15)
  | registerWatch      (sub : WatchSub)

/-- Executable small-step cluster transition function. -/
def stepWorld (w : World) (ev : StepEvent) : Option World :=
  match ev with
  | .submitAct act =>
      match judgeAndApplyAct w act with
      | .transientSkew _ => none
      | .recorded w' _   => some w'
  | .advanceClockEpoch newTick opSeal =>
      if newTick ≤ w.currentTick then none
      else
        let payload := Val.mkVec [.vkw ":clock-tick", .vint (Int.ofNat newTick)]
        if opSeal != expectedBoundarySeal w.operatorKey payload then none
        else
          -- Advancing an operator-sealed clock-tick epoch refreshes per-lane subscriber watch quotas (`A0.2`, `H6`)
          let refreshedLanes := w.lanes.map (fun l =>
            { l with watchQuotaRemaining := w.cfg.epochWatchQuota })
          some { w with currentTick := newTick, lanes := refreshedLanes }
  | .commitBasePolicy baseTask newHead ownerSigs =>
      match w.getLane? .base with
      | none => none
      | some baseLs =>
          if baseLs.taskId != baseTask || baseLs.gov.closedForGood then none
          else
            let curHead := w.colocatedBase baseTask
            if !basePointLe newHead.dagEdges curHead.point newHead.point then none
            else
              let reqK := requiredOwnerQuorum w.cfg baseLs.gov w.currentTick
              let govMsg := s!"base-policy:{newHead.point.genesisId}:{newHead.point.stamp}:{newHead.editionDigest}"
              let signers := validPreExistingOwnerSigners baseLs.gov govMsg ownerSigs
              if signers.length < reqK then none
              else
                let nextColoc : TaskId → ColocatedBaseHead := fun tid =>
                  if tid == baseTask then newHead else w.colocatedBase tid
                let nextBaseLs := { baseLs with lastBasePoint := newHead.point }
                some ((w.setLane nextBaseLs) |> fun w1 => { w1 with colocatedBase := nextColoc })
  | .replicateBaseTask fromTask toTask =>
      let srcHead := w.colocatedBase fromTask
      let dstHead := w.colocatedBase toTask
      if basePointLe srcHead.dagEdges dstHead.point srcHead.point then
        let nextColoc : TaskId → ColocatedBaseHead := fun tid =>
          if tid == toTask then srcHead else w.colocatedBase tid
        some { w with colocatedBase := nextColoc }
      else none
  | .publishCasBundle lane who ast =>
      match w.getLane? lane with
      | none => none
      | some ls =>
          let baseHead := w.colocatedBase ls.taskId
          if !holdsDirectPartRight ls baseHead who .priv .write &&
             !holdsDirectPartRight ls baseHead who .exportPart .write then none
          else
            let dig := ast.digest
            if ls.localCas.any (fun (k, _) => k == dig) then some w
            else some (w.setLane { ls with localCas := (dig, ast) :: ls.localCas })
  | .registerWatch sub =>
      if !maySeePart w sub.agentWho sub.watchedPart then none
      else some { w with watches := sub :: w.watches }

end Waist1
