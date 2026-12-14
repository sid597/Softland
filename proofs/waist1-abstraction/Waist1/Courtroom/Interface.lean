/-
  Waist1/Courtroom/Interface.lean
  -----------------------------------------------------------------------------
  Candidate-Independent Semantic Anchor ("The Courtroom") for Softland Waist 1.

  Defines:
  1. Observational boundary types covering all 51 laws of `proofs/LAWS.md`
     (with proposed minimal Amendments A1–A7 documented explicitly).
  2. Fixed `CryptoPrimitives` parameter (zero global axioms!).
  3. Bounded 16-op pure `VMOp` interpreter signature (no BigDecimal, no I/O).
  4. Weighted governance (`GovState`, `ValidGov`) with A1/A2 support.
  5. Purely observational `W1System` interface + fixed `Reachable` relation
     (so candidates cannot cheat via private vacuous `reachable`).
  6. Generic `W1CandidateCore` bundle instantiated in `Witnesses.lean`.

  Zero `sorry`, zero custom axioms, Lean 4.36.0 (`Init`/`Std` only).
-/

namespace Waist1.Courtroom

/-! ### 1. Core Observational Identifiers -/

abbrev PersonId   := Nat
abbrev KeyId      := Nat
abbrev LaneId     := Nat
abbrev PartId     := Nat
abbrev EntityId   := Nat
abbrev FactKey    := Nat
abbrev ActId      := Nat
abbrev EditionId  := Nat
abbrev BasePoint  := Nat
abbrev Timestamp  := Nat
abbrev Digest     := Nat
abbrev PermId     := Nat
abbrev VerifierId := Nat
abbrev IndexId    := Nat
abbrev RuleId     := Nat
abbrev ReactionId := Nat
abbrev Bytes      := List UInt8

/-- The distinguished base lane (Law 3, 9, 20, 23). -/
def baseLane : LaneId := 0

/-- The distinguished policy part inside `baseLane` (Law 9 + A7). -/
def policyPart : PartId := 0

/-! ### 2. Fact Values, Addressing & 3-State Rows (Laws 34, 38, 46) -/

/-- Concrete fact values (supporting digests for beside-the-line bytes, Law 46). -/
inductive Val where
  | nat    (n : Nat)
  | digest (d : Digest)
  | str    (s : String)
  deriving DecidableEq, Repr, BEq, Inhabited

/-- Coordinate `[lane, part, entity, key]` (Law 34). -/
structure FactAddr where
  lane   : LaneId
  part   : PartId
  entity : EntityId
  key    : FactKey
  deriving DecidableEq, Repr, BEq, Inhabited

/-- Three-state fact row (Law 38): `value`, `hide`, `inherit`. -/
inductive RowVal where
  | value (v : Val)
  | hide
  | inherit
  deriving DecidableEq, Repr, BEq, Inhabited

/-- Left-regular band overlay composition for read-time layer resolution (Law 38 + A7). -/
def RowVal.over (child parent : RowVal) : RowVal :=
  match child with
  | .inherit => parent
  | .hide    => .hide
  | .value v => .value v

/-! ### 3. Principals, Parties, Keys & Fixed Cryptographic Primitives -/

/-- Parties in Softland (Laws 16, 23, 25, 30–33, 41–45). -/
inductive Party where
  | person   (id : PersonId)
  | agent    (id : Nat)
  | run      (id : Nat)
  | reaction (id : ReactionId)
  | system
  deriving DecidableEq, Repr, BEq, Inhabited

def Party.isPerson : Party → Bool
  | .person _ => true
  | _         => false

def Party.asPerson? : Party → Option PersonId
  | .person p => some p
  | _         => none

/-- Fixed-code key signature (Law 32). -/
structure Sig where
  key         : KeyId
  payloadHash : Digest
  deriving DecidableEq, Repr, BEq, Inhabited

/--
  Fixed Trusted External Cryptographic Primitives (`C_fixed`).
  Parameterized as a structure (not global `axiom`s!) so all candidates share
  the exact same cryptographic assumptions with zero custom Lean axioms.
-/
structure CryptoPrimitives where
  hashBytes : Bytes → Digest
  verifySig : KeyId → Digest → Sig → Bool
  hash_inj  : ∀ b1 b2, hashBytes b1 = hashBytes b2 → b1 = b2
  sig_sound : ∀ k d s, verifySig k d s = true → s.key = k ∧ s.payloadHash = d

/-- Door authentication outcome sealed onto an act (Laws 30–31).
    Provider tokens and emails NEVER appear here or in `StampedAct`. -/
structure AuthOutcome where
  person   : PersonId
  verifier : VerifierId
  basePt   : BasePoint
  deriving DecidableEq, Repr, BEq, Inhabited

/-! ### 4. Metered 16-Op Pure Interpreter (Laws 11–15, 30, 41, 45) -/

/-- Exact 16-operation core VM instruction set:
    bounded in steps and bytes, pure (no I/O), and NO `BigDecimal` literals (Law 11). -/
inductive VMOp where
  | constNat  (n : Nat)
  | constBool (b : Bool)
  | constStr  (s : String)
  | var       (idx : Nat)
  | add
  | sub
  | eq
  | lt
  | land
  | lor
  | lnot
  | cond
  | readFact
  | emit
  | hash
  | halt
  deriving DecidableEq, Repr, BEq, Inhabited

abbrev VMProg := List VMOp

/-- The four execution sites of the single core interpreter (Law 12). -/
inductive CodeSite where
  | laneRule
  | indexFold
  | signInVerifier
  | storedReaction
  deriving DecidableEq, Repr, BEq, Inhabited

/-- Metered pure evaluation result (Law 11). -/
structure VMResult where
  ok        : Bool
  output    : List Val
  stepsUsed : Nat
  bytesUsed : Nat
  deriving DecidableEq, Repr, BEq, Inhabited

/-! ### 5. Governance, Weighted Voices & Silence Timer (Laws 16–23 + A1, A2) -/

/-- Opt-in silence timer configuration (Law 21 + A2). -/
structure SilenceCfg where
  enabled : Bool
  timeout : Timestamp
  deriving DecidableEq, Repr, BEq, Inhabited

/-- Per-lane fixed-path governance state. -/
structure GovState where
  owners    : List (PersonId × Nat)
  threshold : Nat
  closed    : Bool
  silence   : SilenceCfg
  deriving DecidableEq, Repr, BEq, Inhabited

/-- Sum of weights in an owner table. -/
def totalWeight (owners : List (PersonId × Nat)) : Nat :=
  owners.foldl (fun acc (_, w) => acc + w) 0

/-- Weight of a person in `g` (`0` if not an owner). -/
def ownerWeight (g : GovState) (p : PersonId) : Nat :=
  match g.owners.find? (fun (pid, _) => pid == p) with
  | some (_, w) => w
  | none        => 0

/-- Whether `p` is currently an owner in `g`. -/
def isOwner (g : GovState) (p : PersonId) : Bool :=
  g.owners.any (fun (pid, _) => pid == p)

/-- Deduplicated consenting weight of a list of voices (Law 33: several keys = one voice). -/
def voiceWeight (g : GovState) (voters : List PersonId) : Nat :=
  let uniq := voters.eraseDups
  uniq.foldl (fun acc p => acc + ownerWeight g p) 0

/--
  [PROPOSED AMENDMENT A1] Viable Governance Invariant `ValidGov`:
  - Distinct owner `PersonId`s, every weight `w ≥ 1`, `threshold ≥ 1`.
  - Law 18(1): `totalWeight g.owners ≥ g.threshold`.
  - Law 18(2): if `|O| ≥ 2`, no single owner reaches `T` alone (`w < T`).
  - Law 18(3) (Reading A, no-veto): in `baseLane` with `|O| ≥ 3`, every owner can
    be removed by the rest (`totalWeight - w ≥ T`).
  - Law 20: `baseLane` never closes (`closed = false`).
-/
def ValidGov (isBase : Bool) (g : GovState) : Prop :=
  (g.owners.map Prod.fst).Nodup ∧
  (∀ x ∈ g.owners, x.2 ≥ 1) ∧
  g.threshold ≥ 1 ∧
  totalWeight g.owners ≥ g.threshold ∧
  (g.owners.length ≥ 2 → ∀ x ∈ g.owners, x.2 < g.threshold) ∧
  (isBase = true → g.owners.length ≥ 3 →
    ∀ x ∈ g.owners, totalWeight g.owners - x.2 ≥ g.threshold) ∧
  (isBase = true → g.closed = false)

/--
  Fixed-path governance actions (Laws 17–22 + Amendments A1, A2):
  Includes the 5 classical acts, atomic compound transition (A1),
  silence timer configuration / challenge / removal with atomic projection (A2),
  and base global-rule update / delegation (Law 22).
-/
inductive GovAction where
  | addOwner        (p : PersonId) (w : Nat)
  | removeOwner     (p : PersonId)
  | reweight        (p : PersonId) (w : Nat)
  | changeT         (newT : Nat)
  | closeLane
  | compound        (newOwners : List (PersonId × Nat)) (newT : Nat) (close : Bool)
  | setSilence      (cfg : SilenceCfg)
  | challengeSilent (target : PersonId)
  | removeSilent    (target : PersonId) (projectedT : Nat)
  | updateBaseRules (part : PartId) (ruleId : RuleId) (prog : VMProg) (widens : Bool)
  | delegateBaseRule (part : PartId) (delegate : Party)
  | setOptInSig     (lane : LaneId) (enabled : Bool)
  deriving DecidableEq, Repr, BEq, Inhabited

/-- Whether a `GovAction` is one of the five core fixed-path acts (or atomic compound). -/
def GovAction.isFiveOrCompound : GovAction → Bool
  | .addOwner _ _    => true
  | .removeOwner _   => true
  | .reweight _ _    => true
  | .changeT _       => true
  | .closeLane       => true
  | .compound _ _ _  => true
  | _                => false

/-! ### 6. Permissions, Delegation, Releases & Limits (Laws 24–29, 43–45, 49–51) -/

/-- Separate rights per part (Law 29). -/
inductive Right where
  | see
  | write
  deriving DecidableEq, Repr, BEq, Inhabited

/-- Two delegation modalities (Laws 25–26): standalone `give` vs attenuating `borrow`. -/
inductive GrantKind where
  | give
  | borrow
  deriving DecidableEq, Repr, BEq, Inhabited

structure GrantSpec where
  permId   : PermId
  kind     : GrantKind
  fromPerm : Option PermId
  giver    : Party
  holder   : Party
  part     : PartId
  rights   : List Right
  deriving DecidableEq, Repr, BEq, Inhabited

/--
  [PROPOSED AMENDMENT A6] Declassification / Release Specification (Law 45):
  Active `Borrow`-rooted release granted by a person who holds `see(srcPart)`,
  authorizing core-run stored code to write to `dstPart` or emit a network call-out.
-/
structure ReleaseSpec where
  releaseId : PermId
  srcPart   : PartId
  dstPart   : Option PartId
  toNetwork : Bool
  grantor   : PersonId
  fromPerm  : PermId
  deriving DecidableEq, Repr, BEq, Inhabited

/--
  [PROPOSED AMENDMENT A3, A5] Per-lane configurable limits (Law 50):
  Capped by `baseLane`'s policy slice and isolated per `(root-lender, part)`.
-/
structure LaneLimits where
  maxOpsPerAct        : Nat
  maxBytesPerAct      : Nat
  maxActsPerTurn      : Nat
  maxQuotaPerRootPart : Nat
  deriving DecidableEq, Repr, BEq, Inhabited

def LaneLimits.le (a b : LaneLimits) : Prop :=
  a.maxOpsPerAct ≤ b.maxOpsPerAct ∧
  a.maxBytesPerAct ≤ b.maxBytesPerAct ∧
  a.maxActsPerTurn ≤ b.maxActsPerTurn ∧
  a.maxQuotaPerRootPart ≤ b.maxQuotaPerRootPart

/-- Hard compiled code ceilings (Laws 44, 49). -/
structure CodeCeilings where
  maxActSteps   : Nat
  maxActBytes   : Nat
  maxTurnActs   : Nat
  maxCauseDepth : Nat
  deriving DecidableEq, Repr, BEq, Inhabited

/-! ### 7. Acts, Door Stamps, Causes, Verdicts, Receipts & Base Policy Slice -/

/-- All observable act payloads across Waist 1 (plus extensible `customWaist2`). -/
inductive ActPayload where
  | writeFact      (part : PartId) (entity : EntityId) (key : FactKey)
                   (row : RowVal) (replaces : Option ActId)
  | govAct         (action : GovAction) (voices : List (PersonId × Option Sig))
  | grantPerm      (spec : GrantSpec)
  | revokePerm     (permId : PermId)
  | installCode    (site : CodeSite) (codeId : Nat) (part : PartId)
                   (prog : VMProg) (lenderPerm : Option PermId)
  | revokeVerifier (vid : VerifierId)
  | registerKey    (owner : PersonId) (key : KeyId)
  | signInRecord   (person : PersonId) (verifier : VerifierId)
  | grantRelease   (rel : ReleaseSpec)
  | setLimits      (limits : LaneLimits) (voices : List (PersonId × Option Sig))
  | callOutIntent  (part : PartId) (reqDigest : Digest)
  | callOutResult  (part : PartId) (intentId : ActId) (val : Val)
  | putBlobRef     (part : PartId) (entity : EntityId) (key : FactKey)
                   (digest : Digest) (proofOfPossession : Digest)
  | eraseBlobAct   (part : PartId) (digest : Digest)
  | heartbeat
  | customWaist2   (tag : Nat) (part : PartId) (data : Val)
  deriving DecidableEq, Repr, BEq, Inhabited

/-- Target part of a part-scoped act payload (if any). -/
def ActPayload.targetPart? : ActPayload → Option PartId
  | .writeFact p _ _ _ _          => some p
  | .grantPerm spec               => some spec.part
  | .installCode _ _ p _ _        => some p
  | .callOutIntent p _            => some p
  | .callOutResult p _ _          => some p
  | .putBlobRef p _ _ _ _         => some p
  | .eraseBlobAct p _             => some p
  | .customWaist2 _ p _           => some p
  | _                             => none

/--
  [PROPOSED AMENDMENT A3] Whether an act is on the unblockable fixed/recovery path
  exempt from lane limits and stored rules (Law 19 + A2 + A3).
-/
def ActPayload.isRecoveryOrFixedPath : ActPayload → Bool
  | .govAct _ _        => true
  | .heartbeat         => true
  | .setLimits _ _     => true
  | .revokePerm _      => true
  | .revokeVerifier _  => true
  | .registerKey _ _   => true
  | _                  => false

/-- Maker-supplied raw act before the door stamps it (Laws 5, 31, 39). -/
structure RawAct where
  sender       : Party
  auth         : Option AuthOutcome
  usedPerm     : Option PermId
  payload      : ActPayload
  basedOn      : Option ActId
  versionParts : List PartId
  actSteps     : Nat
  actBytes     : Nat
  sig          : Option Sig
  deriving DecidableEq, Repr, BEq, Inhabited

/-- Cause stamp attached by the core reaction runner (Law 42, 44).
    Person acts carry `none`. -/
structure CauseStamp where
  triggerActId : ActId
  reactionId   : ReactionId
  depth        : Nat
  deriving DecidableEq, Repr, BEq, Inhabited

/-- Door-stamped act entering a lane's depot (Laws 5, 8, 31, 42). -/
structure StampedAct where
  actId   : ActId
  time    : Timestamp
  edition : EditionId
  basePt  : BasePoint
  cause   : Option CauseStamp
  raw     : RawAct
  deriving DecidableEq, Repr, BEq, Inhabited

inductive Verdict where
  | accept
  | refuse (reason : Nat)
  deriving DecidableEq, Repr, BEq, Inhabited

def Verdict.isAccept : Verdict → Bool
  | .accept   => true
  | .refuse _ => false

/-- Refusal/acceptance receipt (Law 40: carries NO hidden-part count). -/
structure Receipt where
  actId          : ActId
  verdict        : Verdict
  sender         : Party
  part           : Option PartId
  visibleDetails : Nat
  deriving DecidableEq, Repr, BEq, Inhabited

structure LaneLogEntry where
  act     : StampedAct
  verdict : Verdict
  receipt : Receipt
  deriving DecidableEq, Repr, BEq, Inhabited

/-- Observable read projection of one part (Laws 35, 38, 39, 14). -/
structure ObservableRead where
  rows       : List (EntityId × FactKey × RowVal)
  basedOns   : List (ActId × Option ActId)
  indexStale : List (IndexId × Bool)
  deriving DecidableEq, Repr, BEq, Inhabited

/--
  [PROPOSED AMENDMENT A7] Compact policy slice copied from `baseLane` to every task
  at a `BasePoint` (Laws 3, 9, 16, 22, 30, 32, 50).
  Non-policy parts of `baseLane` are strictly excluded.
-/
structure BasePolicySlice where
  basePt            : BasePoint
  capLimits         : LaneLimits
  activeVerifiers   : List VerifierId
  registeredKeys    : List (PersonId × KeyId)
  signedInPersons   : List PersonId
  optInSigLanes     : List LaneId
  baseRuleDelegated : List (PartId × Party)
  wideningAllowed   : Bool
  globalRules       : List (RuleId × VMProg)
  deriving DecidableEq, Repr, BEq, Inhabited

/-! ### 8. The Fixed Observational System Interface (`W1System`) -/

/--
  Purely observational boundary for any Softland Waist 1 candidate.
  Note G7 (Partition Locality): `stepLaneLocal` is typed to accept ONLY
  `(EditionId, LaneState, BasePolicySlice, StampedAct)` — other lanes are not in scope.
-/
structure W1System where
  State           : Type
  LaneState       : Type
  crypto          : CryptoPrimitives
  ceilings        : CodeCeilings
  /-- Law 23 + A7: deploy names the base's first owner with her key. -/
  deploy          : PersonId → KeyId → State
  /-- Genesis config accessor for pure depot replay (Law 4, 23). -/
  genesisCfg      : State → (PersonId × KeyId)
  /-- Door stamping (Laws 5, 8, 30, 31). Takes optional raw token/email string at door,
      NEVER inserting it into `StampedAct`. -/
  doorStamp       : State → LaneId → RawAct → ActId → Timestamp → EditionId →
                    Option String → StampedAct
  /-- Base policy slice at a base point (Laws 3, 9 + A7). -/
  basePolicyAt    : State → BasePoint → BasePolicySlice
  /-- Append-only per-lane depot log (Laws 1, 2). -/
  laneLog         : State → LaneId → List LaneLogEntry
  /-- Local state of one lane. -/
  laneState       : State → LaneId → LaneState
  /-- Monotonic base point seen by a lane (Law 7). -/
  laneBasePt      : State → LaneId → BasePoint
  /-- Current governance state of a lane (Laws 16–22). -/
  laneGov         : State → LaneId → GovState
  /-- Current owner-set limits of a lane (Law 50). -/
  laneLimits      : State → LaneId → LaneLimits
  /-- Optional parent layer for read-time inheritance (Laws 37, 38 + A7). -/
  parentLayer     : State → LaneId → Option LaneId
  /-- Partition-local pure gate transition (G7 / Laws 3, 8, 15). -/
  stepLaneLocal   : EditionId → LaneState → BasePolicySlice → StampedAct →
                    (LaneState × Verdict × Receipt)
  /-- World-level lift of `stepLaneLocal` on lane `l`. -/
  applyLaneStep   : State → LaneId → StampedAct → (State × Verdict × Receipt)
  /-- Single core metered pure 16-op interpreter (Laws 11, 12). -/
  runVM           : EditionId → CodeSite → VMProg → (stepBudget : Nat) →
                    (byteBudget : Nat) → ObservableRead → VMResult
  /-- Edition-immutable op semantics / cost tag (Laws 6, 11). -/
  editionOpCost   : EditionId → VMOp → Nat
  /-- Pure deterministic replay from depots alone — ZERO side-stores (Laws 4, 6, 48). -/
  replayLane      : (baseDepot : List StampedAct) → (lane : LaneId) →
                    (laneDepot : List StampedAct) → (PersonId × KeyId) → LaneState
  /-- Current permission / authority observers (Laws 24–29). -/
  canSee          : State → Party → LaneId → PartId → Bool
  canWrite        : State → Party → LaneId → PartId → Bool
  hasPerm         : State → PermId → Bool
  permGiver       : State → PermId → Option Party
  permKind        : State → PermId → Option GrantKind
  permParent      : State → PermId → Option PermId
  permHolder      : State → PermId → Option Party
  permLane        : State → PermId → Option LaneId
  /-- Part read (Laws 34–39), optionally at historical prefix index `atIdx`. -/
  readPart        : State → Party → LaneId → PartId → (atIdx : Option Nat) →
                    Option ObservableRead
  /-- Refused-act receipt lookup (Law 40). -/
  readRefused     : State → Party → LaneId → ActId → Option Receipt
  /-- Index staleness observer per `(lane, part, indexId)` (Law 14). -/
  indexIsStale    : State → LaneId → PartId → IndexId → Bool
  /-- Core stored reaction step (Laws 41–45 + A6). -/
  stepReaction    : State → LaneId → ReactionId → StampedAct →
                    (State × Option StampedAct)
  /-- Active declassification releases (Law 45 + A6). -/
  activeReleases  : State → List ReleaseSpec
  /-- Uniform per-(root-lender, part) resource counter (Law 43 + A5). -/
  partyCount      : State → Party → LaneId → PartId → Nat
  /-- Exterior erasable BlobStore with per-(lane, part) holds (Laws 46–48 + A7). -/
  blobPut         : State → LaneId → PartId → Bytes → (State × Digest)
  blobRead        : State → Party → LaneId → PartId → Digest → Option Bytes
  blobErase       : State → Party → LaneId → PartId → Digest → State
  /-- Exterior erasable EmailVault (Law 48). -/
  emailStore      : State → PersonId → String → State
  emailErase      : State → PersonId → State
  emailRead       : State → PersonId → Option String
  /-- Identity & key observers (Laws 16, 30, 33). -/
  ownerHasKey     : State → PersonId → KeyId → Bool
  hasSignedIn     : State → PersonId → Bool
  isActiveVerifier : State → BasePoint → VerifierId → Bool
  /-- Whether a lane requires signatures on ordinary/fixed-path acts (Law 32). -/
  isOptInSigLane  : State → LaneId → Bool

/-- Extract the raw sequence of stamped acts in a lane's depot. -/
def W1System.laneActs (S : W1System) (s : S.State) (l : LaneId) : List StampedAct :=
  (S.laneLog s l).map LaneLogEntry.act

/--
  Candidate-independent inductive `Reachable` relation.
  Fixed inside the Courtroom so no candidate can cheat by defining `reachable := False`.
-/
inductive Reachable (S : W1System) : S.State → Prop where
  | deploy (p0 : PersonId) (k0 : KeyId) :
      Reachable S (S.deploy p0 k0)
  /-- Door Causality (Laws 3, 4, 5, 7): every act entering a lane's depot carries
      a causal base point `a.basePt ≤ (S.laneLog s baseLane).length` that `baseLane`
      has already reached. -/
  | laneStep {s : S.State} (h : Reachable S s) (l : LaneId) (a : StampedAct)
      (hbp : a.basePt ≤ (S.laneLog s baseLane).length) :
      Reachable S (S.applyLaneStep s l a).1
  | reactionStep {s : S.State} (h : Reachable S s) (l : LaneId)
      (rid : ReactionId) (trigger : StampedAct) :
      Reachable S (S.stepReaction s l rid trigger).1
  | blobPut {s : S.State} (h : Reachable S s) (l : LaneId) (p : PartId) (b : Bytes) :
      Reachable S (S.blobPut s l p b).1
  | blobErase {s : S.State} (h : Reachable S s) (caller : Party)
      (l : LaneId) (p : PartId) (d : Digest) :
      Reachable S (S.blobErase s caller l p d)
  | emailStore {s : S.State} (h : Reachable S s) (p : PersonId) (e : String) :
      Reachable S (S.emailStore s p e)
  | emailErase {s : S.State} (h : Reachable S s) (p : PersonId) :
      Reachable S (S.emailErase s p)

/-! ### 9. Candidate Submission Bundle (Generic Core, Bound in `Witnesses.lean`) -/

/-- Optional proof wrapper (`Prop → Type`) for machine-checked emergence certificates. -/
inductive OptProof (P : Prop) : Type where
  | none
  | some (proof : P)

/-- Self-contained refusal-necessity certificate: proves that relaxing a single
    Waist-1 gate refusal branch admits a concrete violation of some law. -/
structure RefusalCert where
  branchName  : String
  violatedLaw : Fin 51
  statement   : Prop
  proof       : statement

/-- Self-contained mechanism irreducibility certificate: proves that ablating a
    named kernel mechanism breaks at least one law or positive witness. -/
structure IrredCert where
  mechanismName : String
  statement     : Prop
  proof         : statement

/--
  Core candidate submission structure.
  Instantiated concretely as `W1Candidate` in `Waist1.Courtroom.Witnesses`
  with exact closed types `All51Laws`, `AllWitnesses`, `AllAntiAttacks`, and `lawByIdx`.
-/
structure W1CandidateCore
    (AllLawsP     : W1System → Prop)
    (AllWitnessP  : W1System → Prop)
    (AllAttacksP  : W1System → Prop)
    (LawByIdxP    : Fin 51 → W1System → Prop) where
  name          : String
  ShellParams   : Type
  /-- Pure structural shell (`G6`-checked by `#judge_candidate` for zero hidden domain guards). -/
  shell         : ShellParams → W1System
  /-- Pluggable algebraic mechanisms & domain-lock predicates. -/
  mechanisms    : ShellParams
  /-- The assembled system under evaluation. -/
  system        : W1System
  h_system_eq   : system = shell mechanisms
  /-- Exact closed soundness proofs for all 51 laws. -/
  laws          : AllLawsP system
  /-- Exact closed positive realizability proofs (`W+`). -/
  witnesses     : AllWitnessP system
  /-- Exact closed adversarial attack refutations (`W-`). -/
  attacks       : AllAttacksP system
  /-- Machine-checked Level-3 parametricity certificates:
      `.some proof` proves `∀ p : ShellParams, Law_i (shell p)` directly in Lean's kernel! -/
  level3Certs   : (i : Fin 51) → OptProof (∀ p : ShellParams, LawByIdxP i (shell p))
  /-- Total number of Waist-1 refusal branches in `mechanisms` (for `T_nec`). -/
  refusalTotal  : Nat
  /-- Refusal-necessity certificates justifying Waist-1 refusals. -/
  refusalCerts  : List RefusalCert
  /-- Mechanism irreducibility (ablation) certificates. -/
  irredCerts    : List IrredCert

end Waist1.Courtroom
