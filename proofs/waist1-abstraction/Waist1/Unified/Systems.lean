/-
  Waist1/Unified/Systems.lean
  -----------------------------------------------------------------------------
  The Exact Specification-Engine Refinement Pair for Softland Waist 1:

  1. `unifiedSpec  : W1System` — Minimal Coalgebraic Fiber-Slice Spec:
     - `SpecLaneState` holds ONLY the pure append-only `AcceptedLog`
       (plus `laneId`, `genesis`, and 1-bit `lastAccepted` polarity).
     - All semantic queries fold over the static 3-way fiber slices
       (`foldGovFiber`, `foldPartFiber`, `sliceRefused`).
     - `specShell` is 100% Airtight G6-V2 Pure (ZERO `Bool.casesOn`,
       `Nat.sub`, `Nat.max`, `Nat.min`, `ite`, `BEq.beq`, `Nat.ble`).
  2. `unifiedEngine : W1System` — Incremental Production Engine:
     - `EngineLaneState` maintains materialized `GovFiber × BinTrie PartFiber`
       updated incrementally in ONE `stepGovFiber` + AT MOST ONE `stepPartFiber`
       call per step ($O(\log |L| + \log |B| + \log |P| + |O| + \text{fuel})$ —
       ZERO full-log rescanning, ZERO retroactive replay!).
     - `engineShell` is 100% Airtight G6-V2 Pure.
  3. 12 Genuine Level-3 Parametricity Certificates (`Law 1, 2, 3, 4, 5, 6, 8,
     31, 41, 47, 48, 51`) proved for EVERY `p : SpecParams` and EVERY
     `p : EngineParams`.
  4. **`unified_bisim : SystemBisim unifiedSpec unifiedEngine`**:
     Exact strong bisimulation refinement via fold-fusion materialization
     (`materializeSpecLane`).

  Zero `sorry`, zero custom axioms, Lean 4.36.0 (`Init`/`Std` only).
-/
import Waist1.Unified.Bisimulation
import Waist1.Unified.Kernels

namespace Waist1.Unified

open Waist1.Courtroom

/-! ===========================================================================
    PART 1 — PURE COALGEBRAIC FIBER-SLICE SPECIFICATION (`UnifiedSpec`)
    =========================================================================== -/

/-- Pure semantic state of a lane in `UnifiedSpec`: ONLY the append-only
    accepted log (`accLog`), with zero mutable materialized tables! -/
structure SpecLaneSem where
  laneId  : LaneId
  genesis : PersonId × KeyId
  accLog  : List StampedAct
  deriving DecidableEq, Repr, Inhabited

/-- Full lane state of `UnifiedSpec`: `SpecLaneSem` plus 1-bit last-step verdict polarity. -/
structure SpecLaneState where
  sem          : SpecLaneSem
  lastAccepted : Bool
  deriving DecidableEq, Repr, Inhabited

structure SpecLaneEntry where
  log   : List LaneLogEntry
  state : SpecLaneState
  deriving DecidableEq, Repr, Inhabited

/-- World state of `UnifiedSpec`: append-only logs + base policy timeline + exterior stores. -/
structure SpecState where
  genesis     : PersonId × KeyId
  baseLog     : List LaneLogEntry
  baseState   : SpecLaneState
  basePolHist : BinTrie BasePolicySlice
  baseLen     : Nat
  latestPol   : BasePolicySlice
  otherLanes  : BinTrie SpecLaneEntry
  blobs       : BinTrie (BinTrie (BinTrie Bytes))
  emails      : BinTrie String
  deriving DecidableEq, Repr, Inhabited

/-- Pluggable algebraic kernel parameters for the 100% G6-V2-pure `specShell`. -/
structure SpecParams where
  crypto           : CryptoPrimitives
  ceilings         : CodeCeilings
  runVM            : EditionId → CodeSite → VMProg → Nat → Nat → ObservableRead → VMResult
  editionOpCost    : EditionId → VMOp → Nat
  judge            : EditionId → SpecLaneSem → BasePolicySlice → StampedAct → Verdict
  mkReceipt        : StampedAct → Verdict → Receipt
  policyOf         : BasePoint → SpecLaneSem → BasePolicySlice
  govOf            : SpecLaneSem → GovState
  limitsOf         : SpecLaneSem → LaneLimits
  basePtOf         : SpecLaneSem → BasePoint
  canSeeOf         : SpecLaneSem → Party → PartId → Bool
  canWriteOf       : SpecLaneSem → Party → PartId → Bool
  permLaneOf       : PermId → LaneId
  hasPermOf        : SpecLaneSem → PermId → Bool
  permGiverOf      : SpecLaneSem → PermId → Option Party
  permKindOf       : SpecLaneSem → PermId → Option GrantKind
  permParentOf     : SpecLaneSem → PermId → Option PermId
  permHolderOf     : SpecLaneSem → PermId → Option Party
  permLaneQueryOf  : SpecLaneSem → PermId → Option LaneId
  readPartOf       : SpecLaneSem → Option SpecLaneSem → Party → PartId → Option Nat → Option ObservableRead
  readRefusedOf    : SpecLaneSem → List LaneLogEntry → Party → ActId → Option Receipt
  indexStaleOf     : SpecLaneSem → PartId → IndexId → Bool
  partyCountOf     : SpecLaneSem → Party → PartId → Nat
  activeRelOf      : SpecLaneSem → List ReleaseSpec
  guardBlobRead    : SpecLaneSem → Party → PartId → Option Bytes → Option Bytes
  ownerHasKeyOf    : SpecLaneSem → PersonId → KeyId → Bool
  hasSignedInOf    : SpecLaneSem → PersonId → Bool
  isActiveVerOf    : BasePolicySlice → VerifierId → Bool
  isOptInSigOf     : SpecLaneSem → LaneId → Bool
  computeReaction  : SpecLaneSem → Nat → Nat → ReactionId → StampedAct → Option ReactionEmission

/-! #### 100% G6-V2-Pure Structural Helpers for `specShell` -/

def initSpecLane (l : LaneId) (gen : PersonId × KeyId) : SpecLaneState :=
  { sem := { laneId := l, genesis := gen, accLog := [] }, lastAccepted := false }

def specParentLane : LaneId → Option LaneId
  | .zero => none
  | .succ .zero => none
  | .succ (.succ .zero) => some 1
  | .succ (.succ (.succ _)) => none

def specLookupPolicy (hist : BinTrie BasePolicySlice) (latest : BasePolicySlice) (bp : BasePoint) :
    BasePolicySlice :=
  match hist.get bp with
  | some pol => { pol with basePt := bp }
  | none     => { latest with basePt := bp }

def specGetLaneState (s : SpecState) : LaneId → SpecLaneState
  | 0     => s.baseState
  | n + 1 =>
      match s.otherLanes.get n with
      | some e => e.state
      | none   => initSpecLane (n + 1) s.genesis

def specGetLaneLog (s : SpecState) : LaneId → List LaneLogEntry
  | 0     => s.baseLog
  | n + 1 =>
      match s.otherLanes.get n with
      | some e => e.log
      | none   => []

def specStepLocal (p : SpecParams) (ed : EditionId) (ls : SpecLaneState)
    (bp : BasePolicySlice) (a : StampedAct) : SpecLaneState × Verdict × Receipt :=
  let v := p.judge ed ls.sem bp a
  let rc := p.mkReceipt a v
  let ls' : SpecLaneState :=
    match v with
    | .accept   => { sem := { ls.sem with accLog := ls.sem.accLog ++ [a] }, lastAccepted := true }
    | .refuse _ => { sem := ls.sem, lastAccepted := false }
  (ls', v, rc)

def specReplayBase (p : SpecParams) (gen : PersonId × KeyId) (acts : List StampedAct) :
    SpecLaneState × BinTrie BasePolicySlice × Nat × BasePolicySlice :=
  let initLs := initSpecLane 0 gen
  let initPol := p.policyOf 0 initLs.sem
  let initHist := BinTrie.set .empty 0 initPol
  acts.foldl (fun (ls, hist, len, latest) a =>
    let bp := specLookupPolicy hist latest a.basePt
    let (ls', _, _) := specStepLocal p a.edition ls bp a
    let len' := len + 1
    let pol' := p.policyOf len' ls'.sem
    (ls', hist.set len' pol', len', pol')) (initLs, initHist, 0, initPol)

def specReplayOther (p : SpecParams) (hist : BinTrie BasePolicySlice) (latest : BasePolicySlice)
    (l : LaneId) (gen : PersonId × KeyId) (acts : List StampedAct) : SpecLaneState :=
  acts.foldl (fun ls a =>
    let bp := specLookupPolicy hist latest a.basePt
    (specStepLocal p a.edition ls bp a).1) (initSpecLane l gen)

def specReplayLane (p : SpecParams) (baseDepot : List StampedAct) (l : LaneId)
    (laneDepot : List StampedAct) (gen : PersonId × KeyId) : SpecLaneState :=
  let (bState, hist, _, latest) := specReplayBase p gen baseDepot
  match l with
  | 0     => bState
  | n + 1 => specReplayOther p hist latest (n + 1) gen laneDepot

def specApplyLaneStep (p : SpecParams) (s : SpecState) (l : LaneId) (a : StampedAct) :
    SpecState × Verdict × Receipt :=
  let bp := specLookupPolicy s.basePolHist s.latestPol a.basePt
  match l with
  | 0 =>
      let (st', v, rc) := specStepLocal p a.edition s.baseState bp a
      let len' := s.baseLen + 1
      let pol' := p.policyOf len' st'.sem
      let s' : SpecState := {
        s with
        baseLog     := s.baseLog ++ [⟨a, v, rc⟩]
        baseState   := st'
        basePolHist := s.basePolHist.set len' pol'
        baseLen     := len'
        latestPol   := pol'
      }
      (s', v, rc)
  | n + 1 =>
      let entry := match s.otherLanes.get n with
        | some e => e
        | none   => { log := [], state := initSpecLane (n + 1) s.genesis }
      let (st', v, rc) := specStepLocal p a.edition entry.state bp a
      let entry' : SpecLaneEntry := { log := entry.log ++ [⟨a, v, rc⟩], state := st' }
      let s' : SpecState := { s with otherLanes := s.otherLanes.set n entry' }
      (s', v, rc)

def specStepReaction (p : SpecParams) (s : SpecState) (l : LaneId) (rid : ReactionId)
    (trigger : StampedAct) : SpecState × Option StampedAct :=
  let ls := specGetLaneState s l
  let log := specGetLaneLog s l
  match p.computeReaction ls.sem s.baseLen log.length rid trigger with
  | none => (s, none)
  | some em =>
      let emitted : StampedAct := {
        actId   := em.actId
        time    := em.time
        edition := em.edition
        basePt  := s.baseLen
        cause   := some em.cause
        raw     := {
          sender       := .reaction rid
          auth         := none
          usedPerm     := em.usedPerm
          payload      := em.payload
          basedOn      := some trigger.actId
          versionParts := em.versionParts
          actSteps     := 1
          actBytes     := 1
          sig          := none
        }
      }
      let (s', v, _) := specApplyLaneStep p s l emitted
      match v with
      | .accept   => (s', some emitted)
      | .refuse _ => (s, none)

/-- **100% Airtight G6-V2-Pure Structural Shell** for `UnifiedSpec`. -/
def specShell (p : SpecParams) : W1System where
  State      := SpecState
  LaneState  := SpecLaneState
  crypto     := p.crypto
  ceilings   := p.ceilings
  deploy     := fun p0 k0 =>
    let initLs := initSpecLane 0 (p0, k0)
    let initPol := p.policyOf 0 initLs.sem
    { genesis     := (p0, k0)
      baseLog     := []
      baseState   := initLs
      basePolHist := BinTrie.set .empty 0 initPol
      baseLen     := 0
      latestPol   := initPol
      otherLanes  := .empty
      blobs       := .empty
      emails      := .empty }
  genesisCfg := fun s => s.genesis
  doorStamp  := fun s _l raw aid t ed _tok =>
    { actId := aid, time := t, edition := ed, basePt := s.baseLen, cause := none, raw := raw }
  basePolicyAt := fun s bp => specLookupPolicy s.basePolHist s.latestPol bp
  laneLog      := specGetLaneLog
  laneState    := specGetLaneState
  laneBasePt   := fun s l => p.basePtOf (specGetLaneState s l).sem
  laneGov      := fun s l => p.govOf (specGetLaneState s l).sem
  laneLimits   := fun s l => p.limitsOf (specGetLaneState s l).sem
  parentLayer  := fun _s l => specParentLane l
  stepLaneLocal := specStepLocal p
  applyLaneStep := specApplyLaneStep p
  runVM        := p.runVM
  editionOpCost := p.editionOpCost
  replayLane   := specReplayLane p
  canSee       := fun s u l pt => p.canSeeOf (specGetLaneState s l).sem u pt
  canWrite     := fun s u l pt => p.canWriteOf (specGetLaneState s l).sem u pt
  hasPerm      := fun s pid => p.hasPermOf (specGetLaneState s (p.permLaneOf pid)).sem pid
  permGiver    := fun s pid => p.permGiverOf (specGetLaneState s (p.permLaneOf pid)).sem pid
  permKind     := fun s pid => p.permKindOf (specGetLaneState s (p.permLaneOf pid)).sem pid
  permParent   := fun s pid => p.permParentOf (specGetLaneState s (p.permLaneOf pid)).sem pid
  permHolder   := fun s pid => p.permHolderOf (specGetLaneState s (p.permLaneOf pid)).sem pid
  permLane     := fun s pid => p.permLaneQueryOf (specGetLaneState s (p.permLaneOf pid)).sem pid
  readPart     := fun s u l pt idx =>
    let childSem := (specGetLaneState s l).sem
    let parSem := (specParentLane l).map (fun par => (specGetLaneState s par).sem)
    p.readPartOf childSem parSem u pt idx
  readRefused  := fun s u l aid => p.readRefusedOf (specGetLaneState s l).sem (specGetLaneLog s l) u aid
  indexIsStale := fun s l pt idx => p.indexStaleOf (specGetLaneState s l).sem pt idx
  stepReaction := specStepReaction p
  activeReleases := fun s =>
    p.activeRelOf s.baseState.sem ++
    s.otherLanes.toList.flatMap (fun e => p.activeRelOf e.state.sem)
  partyCount   := fun s u l pt => p.partyCountOf (specGetLaneState s l).sem u pt
  blobPut      := fun s l pt b =>
    let d := p.crypto.hashBytes b
    ({ s with blobs := BinTrie.set3 s.blobs l pt d b }, d)
  blobRead     := fun s u l pt d =>
    p.guardBlobRead (specGetLaneState s l).sem u pt (BinTrie.get3 s.blobs l pt d)
  blobErase    := fun s _caller l pt d =>
    { s with blobs := BinTrie.del3 s.blobs l pt d }
  emailStore   := fun s pid e => { s with emails := s.emails.set pid e }
  emailErase   := fun s pid => { s with emails := s.emails.del pid }
  emailRead    := fun s pid => s.emails.get pid
  ownerHasKey  := fun s pid k => p.ownerHasKeyOf s.baseState.sem pid k
  hasSignedIn  := fun s pid => p.hasSignedInOf s.baseState.sem pid
  isActiveVerifier := fun s bp vid => p.isActiveVerOf (specLookupPolicy s.basePolHist s.latestPol bp) vid
  isOptInSigLane := fun s l => p.isOptInSigOf s.baseState.sem l

/-! #### Instantiating `specMechanisms` from the 4 Orthogonal Kernels -/

def specGovFiber (sem : SpecLaneSem) : GovFiber :=
  foldGovFiber sem.laneId sem.genesis sem.accLog

def specPartFiber (sem : SpecLaneSem) (pt : PartId) : PartFiber :=
  foldPartFiber sem.accLog pt

def specMechanisms : SpecParams where
  crypto        := unifiedCrypto
  ceilings      := unifiedCeilings
  runVM         := runVMImpl
  editionOpCost := editionOpCostImpl
  judge         := fun ed sem bp a => judgeAct ed (specGovFiber sem) (specPartFiber sem) bp a
  mkReceipt     := mkReceipt
  policyOf      := fun bp sem => policyOfGov bp (specGovFiber sem)
  govOf         := fun sem => (specGovFiber sem).gov
  limitsOf      := fun sem => (specGovFiber sem).limits
  basePtOf      := fun sem => (specGovFiber sem).basePt
  canSeeOf      := fun sem u pt => canSeeGov (specGovFiber sem) u pt
  canWriteOf    := fun sem u pt => canWriteGov (specGovFiber sem) u pt
  permLaneOf    := permHomeLane
  hasPermOf     := fun sem pid => govHasPerm (specGovFiber sem) pid
  permGiverOf   := fun sem pid => (govFindPerm (specGovFiber sem) pid).map PermRecord.giver
  permKindOf    := fun sem pid => (govFindPerm (specGovFiber sem) pid).map PermRecord.kind
  permParentOf  := fun sem pid => (govFindPerm (specGovFiber sem) pid).bind PermRecord.fromPerm
  permHolderOf  := fun sem pid => (govFindPerm (specGovFiber sem) pid).map PermRecord.holder
  permLaneQueryOf := fun sem pid => (govFindPerm (specGovFiber sem) pid).map PermRecord.lane
  readPartOf    := fun cSem pSemOpt u pt idx =>
    let parOpt := pSemOpt.map (fun ps => (specGovFiber ps, specPartFiber ps pt))
    readPartGuarded (specGovFiber cSem) (specPartFiber cSem pt) parOpt u pt idx
  readRefusedOf := fun sem log u aid => readRefusedGuarded (specGovFiber sem) log u aid
  indexStaleOf  := fun sem pt idx => lookupStale (specPartFiber sem pt).cur.indexStale idx
  partyCountOf  := fun sem u pt => lookupCount (specPartFiber sem pt).partyCounts u
  activeRelOf   := fun sem => activeReleasesOfGov (specGovFiber sem)
  guardBlobRead := fun sem u pt bOpt => guardBlobRead (specGovFiber sem) u pt bOpt
  ownerHasKeyOf := fun sem pid k => (specGovFiber sem).registeredKeys.any (fun (p, k') => p == pid && k' == k)
  hasSignedInOf := fun sem pid => (specGovFiber sem).signedInPersons.any (· == pid)
  isActiveVerOf := fun bp vid => bp.activeVerifiers.any (· == vid)
  isOptInSigOf  := fun sem l => (specGovFiber sem).optInSigLanes.any (· == l)
  computeReaction := fun sem bLen logLen rid tr =>
    computeReaction (specGovFiber sem) (specPartFiber sem) bLen logLen rid tr

/-- **The Minimal Mathematical Reference Specification (`unifiedSpec`)**. -/
def unifiedSpec : W1System := specShell specMechanisms

/-! ===========================================================================
    PART 2 — INCREMENTAL PRODUCTION ENGINE (`UnifiedEngine`)
    =========================================================================== -/

/-- Materialized semantic state of one lane in `UnifiedEngine`:
    `GovFiber × BinTrie PartFiber`, maintained incrementally in O(log |P|) per step! -/
structure EngineLaneSem where
  gov   : GovFiber
  parts : BinTrie PartFiber
  deriving DecidableEq, Repr, Inhabited

/-- Full lane state of `UnifiedEngine`: `EngineLaneSem` plus 1-bit last-step verdict polarity. -/
structure EngineLaneState where
  sem          : EngineLaneSem
  lastAccepted : Bool
  deriving DecidableEq, Repr, Inhabited

structure EngineLaneEntry where
  log   : List LaneLogEntry
  state : EngineLaneState
  deriving DecidableEq, Repr, Inhabited

/-- Materialized world state of `UnifiedEngine`: O(log |L| + log |B| + log |P|) per step! -/
structure EngineState where
  genesis     : PersonId × KeyId
  baseLog     : List LaneLogEntry
  baseState   : EngineLaneState
  basePolHist : BinTrie BasePolicySlice
  baseLen     : Nat
  latestPol   : BasePolicySlice
  otherLanes  : BinTrie EngineLaneEntry
  blobs       : BinTrie (BinTrie (BinTrie Bytes))
  emails      : BinTrie String
  deriving DecidableEq, Repr, Inhabited

/-- Pluggable algebraic kernel parameters for the 100% G6-V2-pure `engineShell`. -/
structure EngineParams where
  crypto           : CryptoPrimitives
  ceilings         : CodeCeilings
  runVM            : EditionId → CodeSite → VMProg → Nat → Nat → ObservableRead → VMResult
  editionOpCost    : EditionId → VMOp → Nat
  initSem          : LaneId → (PersonId × KeyId) → EngineLaneSem
  stepSem          : EngineLaneSem → StampedAct → EngineLaneSem
  judge            : EditionId → EngineLaneSem → BasePolicySlice → StampedAct → Verdict
  mkReceipt        : StampedAct → Verdict → Receipt
  policyOf         : BasePoint → EngineLaneSem → BasePolicySlice
  govOf            : EngineLaneSem → GovState
  limitsOf         : EngineLaneSem → LaneLimits
  basePtOf         : EngineLaneSem → BasePoint
  canSeeOf         : EngineLaneSem → Party → PartId → Bool
  canWriteOf       : EngineLaneSem → Party → PartId → Bool
  permLaneOf       : PermId → LaneId
  hasPermOf        : EngineLaneSem → PermId → Bool
  permGiverOf      : EngineLaneSem → PermId → Option Party
  permKindOf       : EngineLaneSem → PermId → Option GrantKind
  permParentOf     : EngineLaneSem → PermId → Option PermId
  permHolderOf     : EngineLaneSem → PermId → Option Party
  permLaneQueryOf  : EngineLaneSem → PermId → Option LaneId
  readPartOf       : EngineLaneSem → Option EngineLaneSem → Party → PartId → Option Nat → Option ObservableRead
  readRefusedOf    : EngineLaneSem → List LaneLogEntry → Party → ActId → Option Receipt
  indexStaleOf     : EngineLaneSem → PartId → IndexId → Bool
  partyCountOf     : EngineLaneSem → Party → PartId → Nat
  activeRelOf      : EngineLaneSem → List ReleaseSpec
  guardBlobRead    : EngineLaneSem → Party → PartId → Option Bytes → Option Bytes
  ownerHasKeyOf    : EngineLaneSem → PersonId → KeyId → Bool
  hasSignedInOf    : EngineLaneSem → PersonId → Bool
  isActiveVerOf    : BasePolicySlice → VerifierId → Bool
  isOptInSigOf     : EngineLaneSem → LaneId → Bool
  computeReaction  : EngineLaneSem → Nat → Nat → ReactionId → StampedAct → Option ReactionEmission

/-! #### 100% G6-V2-Pure Structural Helpers for `engineShell` -/

def initEngineLane (p : EngineParams) (l : LaneId) (gen : PersonId × KeyId) : EngineLaneState :=
  { sem := p.initSem l gen, lastAccepted := false }

def engineGetLaneState (p : EngineParams) (s : EngineState) : LaneId → EngineLaneState
  | 0     => s.baseState
  | n + 1 =>
      match s.otherLanes.get n with
      | some e => e.state
      | none   => initEngineLane p (n + 1) s.genesis

def engineGetLaneLog (s : EngineState) : LaneId → List LaneLogEntry
  | 0     => s.baseLog
  | n + 1 =>
      match s.otherLanes.get n with
      | some e => e.log
      | none   => []

def engineStepLocal (p : EngineParams) (ed : EditionId) (ls : EngineLaneState)
    (bp : BasePolicySlice) (a : StampedAct) : EngineLaneState × Verdict × Receipt :=
  let v := p.judge ed ls.sem bp a
  let rc := p.mkReceipt a v
  let ls' : EngineLaneState :=
    match v with
    | .accept   => { sem := p.stepSem ls.sem a, lastAccepted := true }
    | .refuse _ => { sem := ls.sem, lastAccepted := false }
  (ls', v, rc)

def engineReplayBase (p : EngineParams) (gen : PersonId × KeyId) (acts : List StampedAct) :
    EngineLaneState × BinTrie BasePolicySlice × Nat × BasePolicySlice :=
  let initLs := initEngineLane p 0 gen
  let initPol := p.policyOf 0 initLs.sem
  let initHist := BinTrie.set .empty 0 initPol
  acts.foldl (fun (ls, hist, len, latest) a =>
    let bp := specLookupPolicy hist latest a.basePt
    let (ls', _, _) := engineStepLocal p a.edition ls bp a
    let len' := len + 1
    let pol' := p.policyOf len' ls'.sem
    (ls', hist.set len' pol', len', pol')) (initLs, initHist, 0, initPol)

def engineReplayOther (p : EngineParams) (hist : BinTrie BasePolicySlice) (latest : BasePolicySlice)
    (l : LaneId) (gen : PersonId × KeyId) (acts : List StampedAct) : EngineLaneState :=
  acts.foldl (fun ls a =>
    let bp := specLookupPolicy hist latest a.basePt
    (engineStepLocal p a.edition ls bp a).1) (initEngineLane p l gen)

def engineReplayLane (p : EngineParams) (baseDepot : List StampedAct) (l : LaneId)
    (laneDepot : List StampedAct) (gen : PersonId × KeyId) : EngineLaneState :=
  let (bState, hist, _, latest) := engineReplayBase p gen baseDepot
  match l with
  | 0     => bState
  | n + 1 => engineReplayOther p hist latest (n + 1) gen laneDepot

def engineApplyLaneStep (p : EngineParams) (s : EngineState) (l : LaneId) (a : StampedAct) :
    EngineState × Verdict × Receipt :=
  let bp := specLookupPolicy s.basePolHist s.latestPol a.basePt
  match l with
  | 0 =>
      let (st', v, rc) := engineStepLocal p a.edition s.baseState bp a
      let len' := s.baseLen + 1
      let pol' := p.policyOf len' st'.sem
      let s' : EngineState := {
        s with
        baseLog     := s.baseLog ++ [⟨a, v, rc⟩]
        baseState   := st'
        basePolHist := s.basePolHist.set len' pol'
        baseLen     := len'
        latestPol   := pol'
      }
      (s', v, rc)
  | n + 1 =>
      let entry := match s.otherLanes.get n with
        | some e => e
        | none   => { log := [], state := initEngineLane p (n + 1) s.genesis }
      let (st', v, rc) := engineStepLocal p a.edition entry.state bp a
      let entry' : EngineLaneEntry := { log := entry.log ++ [⟨a, v, rc⟩], state := st' }
      let s' : EngineState := { s with otherLanes := s.otherLanes.set n entry' }
      (s', v, rc)

def engineStepReaction (p : EngineParams) (s : EngineState) (l : LaneId) (rid : ReactionId)
    (trigger : StampedAct) : EngineState × Option StampedAct :=
  let ls := engineGetLaneState p s l
  let log := engineGetLaneLog s l
  match p.computeReaction ls.sem s.baseLen log.length rid trigger with
  | none => (s, none)
  | some em =>
      let emitted : StampedAct := {
        actId   := em.actId
        time    := em.time
        edition := em.edition
        basePt  := s.baseLen
        cause   := some em.cause
        raw     := {
          sender       := .reaction rid
          auth         := none
          usedPerm     := em.usedPerm
          payload      := em.payload
          basedOn      := some trigger.actId
          versionParts := em.versionParts
          actSteps     := 1
          actBytes     := 1
          sig          := none
        }
      }
      let (s', v, _) := engineApplyLaneStep p s l emitted
      match v with
      | .accept   => (s', some emitted)
      | .refuse _ => (s, none)

/-- **100% Airtight G6-V2-Pure Structural Shell** for `UnifiedEngine`. -/
def engineShell (p : EngineParams) : W1System where
  State      := EngineState
  LaneState  := EngineLaneState
  crypto     := p.crypto
  ceilings   := p.ceilings
  deploy     := fun p0 k0 =>
    let initLs := initEngineLane p 0 (p0, k0)
    let initPol := p.policyOf 0 initLs.sem
    { genesis     := (p0, k0)
      baseLog     := []
      baseState   := initLs
      basePolHist := BinTrie.set .empty 0 initPol
      baseLen     := 0
      latestPol   := initPol
      otherLanes  := .empty
      blobs       := .empty
      emails      := .empty }
  genesisCfg := fun s => s.genesis
  doorStamp  := fun s _l raw aid t ed _tok =>
    { actId := aid, time := t, edition := ed, basePt := s.baseLen, cause := none, raw := raw }
  basePolicyAt := fun s bp => specLookupPolicy s.basePolHist s.latestPol bp
  laneLog      := engineGetLaneLog
  laneState    := engineGetLaneState p
  laneBasePt   := fun s l => p.basePtOf (engineGetLaneState p s l).sem
  laneGov      := fun s l => p.govOf (engineGetLaneState p s l).sem
  laneLimits   := fun s l => p.limitsOf (engineGetLaneState p s l).sem
  parentLayer  := fun _s l => specParentLane l
  stepLaneLocal := engineStepLocal p
  applyLaneStep := engineApplyLaneStep p
  runVM        := p.runVM
  editionOpCost := p.editionOpCost
  replayLane   := engineReplayLane p
  canSee       := fun s u l pt => p.canSeeOf (engineGetLaneState p s l).sem u pt
  canWrite     := fun s u l pt => p.canWriteOf (engineGetLaneState p s l).sem u pt
  hasPerm      := fun s pid => p.hasPermOf (engineGetLaneState p s (p.permLaneOf pid)).sem pid
  permGiver    := fun s pid => p.permGiverOf (engineGetLaneState p s (p.permLaneOf pid)).sem pid
  permKind     := fun s pid => p.permKindOf (engineGetLaneState p s (p.permLaneOf pid)).sem pid
  permParent   := fun s pid => p.permParentOf (engineGetLaneState p s (p.permLaneOf pid)).sem pid
  permHolder   := fun s pid => p.permHolderOf (engineGetLaneState p s (p.permLaneOf pid)).sem pid
  permLane     := fun s pid => p.permLaneQueryOf (engineGetLaneState p s (p.permLaneOf pid)).sem pid
  readPart     := fun s u l pt idx =>
    let childSem := (engineGetLaneState p s l).sem
    let parSem := (specParentLane l).map (fun par => (engineGetLaneState p s par).sem)
    p.readPartOf childSem parSem u pt idx
  readRefused  := fun s u l aid => p.readRefusedOf (engineGetLaneState p s l).sem (engineGetLaneLog s l) u aid
  indexIsStale := fun s l pt idx => p.indexStaleOf (engineGetLaneState p s l).sem pt idx
  stepReaction := engineStepReaction p
  activeReleases := fun s =>
    p.activeRelOf s.baseState.sem ++
    s.otherLanes.toList.flatMap (fun e => p.activeRelOf e.state.sem)
  partyCount   := fun s u l pt => p.partyCountOf (engineGetLaneState p s l).sem u pt
  blobPut      := fun s l pt b =>
    let d := p.crypto.hashBytes b
    ({ s with blobs := BinTrie.set3 s.blobs l pt d b }, d)
  blobRead     := fun s u l pt d =>
    p.guardBlobRead (engineGetLaneState p s l).sem u pt (BinTrie.get3 s.blobs l pt d)
  blobErase    := fun s _caller l pt d =>
    { s with blobs := BinTrie.del3 s.blobs l pt d }
  emailStore   := fun s pid e => { s with emails := s.emails.set pid e }
  emailErase   := fun s pid => { s with emails := s.emails.del pid }
  emailRead    := fun s pid => s.emails.get pid
  ownerHasKey  := fun s pid k => p.ownerHasKeyOf s.baseState.sem pid k
  hasSignedIn  := fun s pid => p.hasSignedInOf s.baseState.sem pid
  isActiveVerifier := fun s bp vid => p.isActiveVerOf (specLookupPolicy s.basePolHist s.latestPol bp) vid
  isOptInSigLane := fun s l => p.isOptInSigOf s.baseState.sem l

/-! #### Instantiating `engineMechanisms` from the EXACT SAME 4 Orthogonal Kernels -/

def engineGetPartFiber (sem : EngineLaneSem) (pt : PartId) : PartFiber :=
  match sem.parts.get pt with
  | some pf => pf
  | none    => initPartFiber

def engineMechanisms : EngineParams where
  crypto        := unifiedCrypto
  ceilings      := unifiedCeilings
  runVM         := runVMImpl
  editionOpCost := editionOpCostImpl
  initSem       := fun l gen => { gov := initGovFiber l gen, parts := .empty }
  stepSem       := fun sem a => { gov := stepGovFiber sem.gov a, parts := stepPartTrie sem.parts a }
  judge         := fun ed sem bp a => judgeAct ed sem.gov (engineGetPartFiber sem) bp a
  mkReceipt     := mkReceipt
  policyOf      := fun bp sem => policyOfGov bp sem.gov
  govOf         := fun sem => sem.gov.gov
  limitsOf      := fun sem => sem.gov.limits
  basePtOf      := fun sem => sem.gov.basePt
  canSeeOf      := fun sem u pt => canSeeGov sem.gov u pt
  canWriteOf    := fun sem u pt => canWriteGov sem.gov u pt
  permLaneOf    := permHomeLane
  hasPermOf     := fun sem pid => govHasPerm sem.gov pid
  permGiverOf   := fun sem pid => (govFindPerm sem.gov pid).map PermRecord.giver
  permKindOf    := fun sem pid => (govFindPerm sem.gov pid).map PermRecord.kind
  permParentOf  := fun sem pid => (govFindPerm sem.gov pid).bind PermRecord.fromPerm
  permHolderOf  := fun sem pid => (govFindPerm sem.gov pid).map PermRecord.holder
  permLaneQueryOf := fun sem pid => (govFindPerm sem.gov pid).map PermRecord.lane
  readPartOf    := fun cSem pSemOpt u pt idx =>
    let parOpt := pSemOpt.map (fun ps => (ps.gov, engineGetPartFiber ps pt))
    readPartGuarded cSem.gov (engineGetPartFiber cSem pt) parOpt u pt idx
  readRefusedOf := fun sem log u aid => readRefusedGuarded sem.gov log u aid
  indexStaleOf  := fun sem pt idx => lookupStale (engineGetPartFiber sem pt).cur.indexStale idx
  partyCountOf  := fun sem u pt => lookupCount (engineGetPartFiber sem pt).partyCounts u
  activeRelOf   := fun sem => activeReleasesOfGov sem.gov
  guardBlobRead := fun sem u pt bOpt => guardBlobRead sem.gov u pt bOpt
  ownerHasKeyOf := fun sem pid k => sem.gov.registeredKeys.any (fun (p, k') => p == pid && k' == k)
  hasSignedInOf := fun sem pid => sem.gov.signedInPersons.any (· == pid)
  isActiveVerOf := fun bp vid => bp.activeVerifiers.any (· == vid)
  isOptInSigOf  := fun sem l => sem.gov.optInSigLanes.any (· == l)
  computeReaction := fun sem bLen logLen rid tr =>
    computeReaction sem.gov (engineGetPartFiber sem) bLen logLen rid tr

/-- **The Incremental Production Engine (`unifiedEngine`)**. -/
def unifiedEngine : W1System := engineShell engineMechanisms

/-! ===========================================================================
    PART 3 — 12 GENUINE LEVEL-3 PARAMETRICITY PROOFS (`specShell` & `engineShell`)
    =========================================================================== -/

/-! #### 3A. Level-3 Parametricity for `specShell` (`∀ p : SpecParams, Law_i (specShell p)`) -/

section SpecLevel3

variable (p : SpecParams)

theorem spec_L3_law1 : Law_1 (specShell p) := by
  intro s _ l
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro a
    cases l with
    | zero => exact ⟨[⟨a, _, _⟩], rfl⟩
    | succ n =>
        simp only [specShell, specApplyLaneStep, specGetLaneLog, BinTrie.get_set_eq]
        cases h : s.otherLanes.get n <;> exact ⟨[⟨a, _, _⟩], rfl⟩
  · intro l2 a hne
    cases l with
    | zero =>
        cases l2 with
        | zero => exact absurd rfl hne
        | succ n2 => rfl
    | succ n =>
        cases l2 with
        | zero => rfl
        | succ n2 =>
            have hn : n2 ≠ n := fun h => hne (congrArg Nat.succ h)
            simp only [specShell, specApplyLaneStep, specGetLaneLog, BinTrie.get_set_ne _ n2 n _ hn]
  · intro rid tr
    simp only [specShell, specStepReaction]
    cases h : p.computeReaction (specGetLaneState s l).sem s.baseLen (specGetLaneLog s l).length rid tr with
    | none => exact ⟨[], by simp⟩
    | some em =>
        dsimp only
        cases hv : (specApplyLaneStep p s l _).2.1 with
        | refuse _ => exact ⟨[], by simp⟩
        | accept =>
            cases l with
            | zero => exact ⟨[_], rfl⟩
            | succ n =>
                simp only [specApplyLaneStep, specGetLaneLog, BinTrie.get_set_eq]
                cases s.otherLanes.get n <;> exact ⟨[_], rfl⟩
  · intro _ _ _; rfl
  · intro _ _ _ _; rfl
  · intro _ _; rfl
  · intro _; rfl

theorem spec_L3_law2 : Law_2 (specShell p) := by
  intro s _ l a
  have hlog : (specShell p).laneLog ((specShell p).applyLaneStep s l a).1 l =
      (specShell p).laneLog s l ++ [⟨a, ((specShell p).applyLaneStep s l a).2.1,
        ((specShell p).applyLaneStep s l a).2.2⟩] := by
    cases l with
    | zero => rfl
    | succ n =>
        simp only [specShell, specApplyLaneStep, specGetLaneLog, BinTrie.get_set_eq]
        cases s.otherLanes.get n <;> rfl
  refine ⟨hlog, ?_⟩
  intro href
  have hsem_eq : ∀ l', (specGetLaneState (specApplyLaneStep p s l a).1 l').sem =
      (specGetLaneState s l').sem := by
    intro l'
    cases l with
    | zero =>
        cases l' with
        | zero =>
            simp only [specApplyLaneStep, specGetLaneState, specStepLocal]
            simp only [specShell, specApplyLaneStep, specStepLocal] at href
            cases hv : p.judge a.edition s.baseState.sem (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
            | accept => simp [hv, Verdict.isAccept] at href
            | refuse _ => rfl
        | succ _ => rfl
    | succ n =>
        cases l' with
        | zero => rfl
        | succ n' =>
            by_cases hnn : n = n'
            · subst hnn
              simp only [specApplyLaneStep, specGetLaneState, BinTrie.get_set_eq, specStepLocal]
              simp only [specShell, specApplyLaneStep, specStepLocal] at href
              cases hget : s.otherLanes.get n with
              | none =>
                  simp only [hget] at href
                  cases hv : p.judge a.edition (initSpecLane (n + 1) s.genesis).sem
                      (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
                  | accept => simp [hv, Verdict.isAccept] at href
                  | refuse _ => rfl
              | some e =>
                  simp only [hget] at href
                  cases hv : p.judge a.edition e.state.sem
                      (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
                  | accept => simp [hv, Verdict.isAccept] at href
                  | refuse _ => rfl
            · simp only [specApplyLaneStep, specGetLaneState, BinTrie.get_set_ne _ n n' _ hnn]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp only [specShell, hsem_eq l]
  · simp only [specShell, hsem_eq l]
  · simp only [specShell, hsem_eq l]
  · intro u pt; simp only [specShell]; rw [hsem_eq l]; exact ⟨rfl, rfl⟩
  · intro pid; simp only [specShell, hsem_eq (p.permLaneOf pid)]
  · intro u pt idx
    simp only [specShell, hsem_eq l]
    cases specParentLane l with
    | none => rfl
    | some par => simp only [Option.map, hsem_eq par]

theorem spec_L3_law3 : Law_3 (specShell p) := by
  have h3a : ∀ s, Reachable (specShell p) s → ∀ l a,
      let loc := (specShell p).stepLaneLocal a.edition ((specShell p).laneState s l)
        ((specShell p).basePolicyAt s a.basePt) a
      let wrd := (specShell p).applyLaneStep s l a
      (specShell p).laneState wrd.1 l = loc.1 ∧ wrd.2.1 = loc.2.1 ∧ wrd.2.2 = loc.2.2 := by
    intro s _ l a
    cases l with
    | zero => exact ⟨rfl, rfl, rfl⟩
    | succ n =>
        simp only [specShell, specApplyLaneStep, specGetLaneState, BinTrie.get_set_eq]
        cases s.otherLanes.get n <;> exact ⟨rfl, rfl, rfl⟩
  refine ⟨h3a, ?_, ?_⟩
  · intro s _ l1 l2 a1 a2 hne h1b h2b
    cases l1 with
    | zero => exact absurd rfl h1b
    | succ n1 =>
        cases l2 with
        | zero => exact absurd rfl h2b
        | succ n2 =>
            have hnn : n1 ≠ n2 := fun h => hne (congrArg Nat.succ h)
            have hnn' : n2 ≠ n1 := fun h => hnn h.symm
            have hcomm : (specApplyLaneStep p (specApplyLaneStep p s (n1 + 1) a1).1 (n2 + 1) a2).1 =
                (specApplyLaneStep p (specApplyLaneStep p s (n2 + 1) a2).1 (n1 + 1) a1).1 := by
              simp only [specApplyLaneStep, BinTrie.get_set_ne _ n1 n2 _ hnn,
                BinTrie.get_set_ne _ n2 n1 _ hnn']
              congr 1
              exact BinTrie.set_comm s.otherLanes n1 n2 _ _ hnn
            simp only [specShell]
            rw [hcomm]
            exact ⟨rfl, rfl, rfl, rfl⟩
  · intro s1 s2 hr1 hr2 l a hls hbp
    obtain ⟨_, hv1, hrc1⟩ := h3a s1 hr1 l a
    obtain ⟨_, hv2, hrc2⟩ := h3a s2 hr2 l a
    exact Prod.ext (by rw [hv1, hv2, hls, hbp]) (by rw [hrc1, hrc2, hls, hbp])

/-- Inductive replay invariant for `specShell p` (holds for EVERY `p : SpecParams`!). -/
def SpecReplayInv (p : SpecParams) (s : SpecState) : Prop :=
  s.baseLen = s.baseLog.length ∧
  (∀ bp, bp ≤ s.baseLen → (s.basePolHist.get bp).isSome = true) ∧
  specReplayBase p s.genesis (s.baseLog.map LaneLogEntry.act) =
    (s.baseState, s.basePolHist, s.baseLen, s.latestPol) ∧
  (∀ n,
    (∀ e ∈ specGetLaneLog s (n + 1), e.act.basePt ≤ s.baseLen) ∧
    specReplayOther p s.basePolHist s.latestPol (n + 1) s.genesis
      ((specGetLaneLog s (n + 1)).map LaneLogEntry.act) = specGetLaneState s (n + 1))

theorem specLookupPolicy_set_gt (hist : BinTrie BasePolicySlice) (latest pol' : BasePolicySlice)
    (len bp : Nat) (hpop : (hist.get bp).isSome = true) (hle : bp ≤ len) :
    specLookupPolicy (hist.set (len + 1) pol') pol' bp = specLookupPolicy hist latest bp := by
  unfold specLookupPolicy
  have hne : len + 1 ≠ bp := by omega
  rw [BinTrie.get_set_ne hist (len + 1) bp pol' hne]
  cases h : hist.get bp with
  | none => simp [h] at hpop
  | some x => rfl

theorem specReplayOther_congr (p : SpecParams) (h1 h2 : BinTrie BasePolicySlice)
    (lat1 lat2 : BasePolicySlice) (l : LaneId) (gen : PersonId × KeyId) :
    ∀ (acts : List StampedAct) (ls : SpecLaneState),
      (∀ a ∈ acts, specLookupPolicy h1 lat1 a.basePt = specLookupPolicy h2 lat2 a.basePt) →
      acts.foldl (fun st a => (specStepLocal p a.edition st (specLookupPolicy h1 lat1 a.basePt) a).1) ls =
      acts.foldl (fun st a => (specStepLocal p a.edition st (specLookupPolicy h2 lat2 a.basePt) a).1) ls
  | [], _, _ => rfl
  | a :: rest, ls, hcongr => by
      simp only [List.foldl]
      rw [hcongr a (List.mem_cons_self ..)]
      exact specReplayOther_congr p h1 h2 lat1 lat2 l gen rest _
        (fun x hx => hcongr x (List.mem_cons_of_mem a hx))

theorem specReplayInv_applyLaneStep (p : SpecParams) {s : SpecState}
    (hinv : SpecReplayInv p s) (l : LaneId) (a : StampedAct)
    (hbp : a.basePt ≤ s.baseLog.length) :
    SpecReplayInv p (specApplyLaneStep p s l a).1 := by
  obtain ⟨hlen, hpop, hbase, hoth⟩ := hinv
  cases l with
  | zero =>
      simp only [specApplyLaneStep]
      refine ⟨by simp [hlen], ?_, ?_, ?_⟩
      · intro bp hle
        dsimp only at hle ⊢
        by_cases heq : bp = s.baseLen + 1
        · subst heq; simp [BinTrie.get_set_eq]
        · have hlt : bp ≤ s.baseLen := by omega
          rw [BinTrie.get_set_ne _ (s.baseLen + 1) bp _ (fun h => heq h.symm)]
          exact hpop bp hlt
      · unfold specReplayBase at hbase ⊢
        dsimp only
        rw [List.map_append, List.foldl_append, hbase]
        rfl
      · intro n
        obtain ⟨hbound, hrep⟩ := hoth n
        refine ⟨fun e he => Nat.le_trans (hbound e he) (Nat.le_succ _), ?_⟩
        simp only [specGetLaneLog, specGetLaneState] at hbound hrep ⊢
        rw [← hrep]
        unfold specReplayOther
        apply specReplayOther_congr p _ _ _ _ (n + 1) s.genesis
        intro act hact
        obtain ⟨e, he, rfl⟩ := List.mem_map.mp hact
        have hle := hbound e he
        exact specLookupPolicy_set_gt s.basePolHist s.latestPol _ s.baseLen e.act.basePt (hpop _ hle) hle
  | succ k =>
      simp only [specApplyLaneStep]
      refine ⟨hlen, hpop, hbase, ?_⟩
      intro n
      by_cases hkn : k = n
      · subst hkn
        obtain ⟨hbound, hrep⟩ := hoth k
        let bp := specLookupPolicy s.basePolHist s.latestPol a.basePt
        let curEntry := match s.otherLanes.get k with
          | some e => e
          | none   => { log := [], state := initSpecLane (k + 1) s.genesis }
        let stepRes := specStepLocal p a.edition curEntry.state bp a
        let newEntry : SpecLaneEntry := { log := curEntry.log ++ [⟨a, stepRes.2.1, stepRes.2.2⟩], state := stepRes.1 }
        let s' : SpecState := { s with otherLanes := s.otherLanes.set k newEntry }
        change (∀ e ∈ specGetLaneLog s' (k + 1), e.act.basePt ≤ s'.baseLen) ∧
          specReplayOther p s'.basePolHist s'.latestPol (k + 1) s'.genesis
            ((specGetLaneLog s' (k + 1)).map LaneLogEntry.act) = specGetLaneState s' (k + 1)
        have hlog_eq : specGetLaneLog s' (k + 1) =
            specGetLaneLog s (k + 1) ++ [⟨a, stepRes.2.1, stepRes.2.2⟩] := by
          simp only [s', newEntry, curEntry, specGetLaneLog, BinTrie.get_set_eq]
          cases s.otherLanes.get k <;> rfl
        have hst_eq : specGetLaneState s' (k + 1) =
            (specStepLocal p a.edition (specGetLaneState s (k + 1)) bp a).1 := by
          simp only [s', newEntry, stepRes, curEntry, specGetLaneState, BinTrie.get_set_eq]
          cases s.otherLanes.get k <;> rfl
        refine ⟨?_, ?_⟩
        · intro e he
          rw [hlog_eq, List.mem_append] at he
          rcases he with he1 | he2
          · exact hbound e he1
          · simp only [List.mem_singleton] at he2
            subst he2; rw [hlen]; exact hbp
        · rw [hlog_eq, hst_eq]
          unfold specReplayOther at hrep ⊢
          rw [List.map_append, List.foldl_append, hrep]
          rfl
      · obtain ⟨hbound, hrep⟩ := hoth n
        simp only [specGetLaneLog, specGetLaneState, BinTrie.get_set_ne _ k n _ hkn] at hbound hrep ⊢
        exact ⟨hbound, hrep⟩

theorem specReplayInv_reachable (p : SpecParams) :
    ∀ s, Reachable (specShell p) s → SpecReplayInv p s := by
  intro s hr
  induction hr with
  | deploy p0 k0 =>
      refine ⟨rfl, ?_, rfl, ?_⟩
      · intro bp hle
        dsimp only [specShell] at hle ⊢
        have hb0 : bp = 0 := by omega
        subst hb0; simp [BinTrie.get_set_eq]
      · intro n
        refine ⟨fun e he => by simp [specShell, specGetLaneLog, BinTrie.get_empty] at he, ?_⟩
        simp [specShell, specGetLaneLog, specGetLaneState, specReplayOther, BinTrie.get_empty]
  | laneStep _ l a hbp ih =>
      exact specReplayInv_applyLaneStep p ih l a hbp
  | @reactionStep s0 _ l rid tr ih =>
      simp only [specShell, specStepReaction]
      cases hcr : p.computeReaction (specGetLaneState s0 l).sem s0.baseLen (specGetLaneLog s0 l).length rid tr with
      | none => exact ih
      | some em =>
          simp only []
          let emitted : StampedAct := {
            actId := em.actId, time := em.time, edition := em.edition, basePt := s0.baseLen,
            cause := some em.cause,
            raw := { sender := .reaction rid, auth := none, usedPerm := em.usedPerm,
                     payload := em.payload, basedOn := some tr.actId, versionParts := em.versionParts,
                     actSteps := 1, actBytes := 1, sig := none } }
          change SpecReplayInv p
            (match (specApplyLaneStep p s0 l emitted).2.1 with
             | .accept => ((specApplyLaneStep p s0 l emitted).1, some emitted)
             | .refuse _ => (s0, none)).1
          cases hv : (specApplyLaneStep p s0 l emitted).2.1 with
          | refuse _ => exact ih
          | accept =>
              have hbp : emitted.basePt ≤ s0.baseLog.length := Nat.le_of_eq ih.1
              exact specReplayInv_applyLaneStep p ih l emitted hbp
  | blobPut _ _ _ _ ih => exact ih
  | blobErase _ _ _ _ _ ih => exact ih
  | emailStore _ _ _ ih => exact ih
  | emailErase _ _ ih => exact ih

theorem spec_L3_law4 : Law_4 (specShell p) := by
  intro s hr l
  obtain ⟨_, _, hbase, hoth⟩ := specReplayInv_reachable p s hr
  cases l with
  | zero =>
      simp only [specShell, W1System.laneActs, specReplayLane, specGetLaneLog, baseLane, hbase]
      rfl
  | succ n =>
      simp only [specShell, W1System.laneActs, specReplayLane, specGetLaneLog, baseLane, hbase]
      exact (hoth n).2

theorem spec_L3_law5 : Law_5 (specShell p) := by
  intro s _ l raw aid t ed tok
  exact ⟨rfl, rfl, rfl, rfl, fun _ => ⟨rfl, rfl, rfl, rfl⟩⟩

theorem spec_L3_law6 : Law_6 (specShell p) := by
  intro s hr l a_old a_new hbp1 _
  dsimp only
  intro hbp2
  have hr1 : Reachable (specShell p) ((specShell p).applyLaneStep s l a_old).1 :=
    .laneStep hr l a_old hbp1
  have hr2 : Reachable (specShell p) ((specShell p).applyLaneStep ((specShell p).applyLaneStep s l a_old).1 l a_new).1 :=
    .laneStep hr1 l a_new hbp2
  refine ⟨spec_L3_law4 p _ hr2 l, ?_⟩
  have hlog1 := (spec_L3_law2 p s hr l a_old).1
  have hlog2 := (spec_L3_law2 p _ hr1 l a_new).1
  refine ⟨⟨a_old, ((specShell p).applyLaneStep s l a_old).2.1,
           ((specShell p).applyLaneStep s l a_old).2.2⟩, ?_, rfl, rfl⟩
  rw [hlog2, hlog1]
  simp

theorem spec_L3_law8 : Law_8 (specShell p) := by
  intro s1 s2 hr1 hr2 l a hls hbp
  exact congrArg Prod.fst ((spec_L3_law3 p).2.2 s1 s2 hr1 hr2 l a hls hbp)

theorem spec_L3_law31 : Law_31 (specShell p) := fun _ _ _ _ _ _ _ _ _ => rfl

theorem spec_L3_law41 : Law_41 (specShell p) := by
  intro s _ l rid tr em hem
  simp only [specShell, specStepReaction] at hem
  cases h : p.computeReaction (specGetLaneState s l).sem s.baseLen (specGetLaneLog s l).length rid tr with
  | none => simp [h] at hem
  | some rec =>
      simp only [h] at hem
      let emitted : StampedAct := {
        actId := rec.actId, time := rec.time, edition := rec.edition, basePt := s.baseLen,
        cause := some rec.cause,
        raw := { sender := .reaction rid, auth := none, usedPerm := rec.usedPerm,
                 payload := rec.payload, basedOn := some tr.actId, versionParts := rec.versionParts,
                 actSteps := 1, actBytes := 1, sig := none } }
      change (match (specApplyLaneStep p s l emitted).2.1 with
              | .accept => ((specApplyLaneStep p s l emitted).1, some emitted)
              | .refuse _ => (s, none)).2 = some em at hem
      cases hv : (specApplyLaneStep p s l emitted).2.1 with
      | refuse _ => simp [hv] at hem
      | accept =>
          simp only [hv, Option.some.injEq] at hem
          rw [← hem]

theorem spec_L3_law47 : Law_47 (specShell p) := by
  intro s _ caller l1 p1 l2 p2 d u hne
  refine ⟨rfl, ?_⟩
  simp only [specShell]
  rw [BinTrie.get3_del3_ne_lp s.blobs l1 p1 d l2 p2 d hne]
  cases l2 <;> rfl

theorem spec_L3_law48 : Law_48 (specShell p) := by
  intro s hr l
  refine ⟨fun caller l2 p2 d => ⟨rfl, ?_⟩, fun pid => ⟨rfl, ?_⟩⟩
  · exact spec_L3_law4 p s hr l
  · exact spec_L3_law4 p s hr l

theorem spec_L3_law51 : Law_51 (specShell p) := by
  intro s1 s2 hr1 hr2 l a hls hbp _
  exact congrArg Prod.fst ((spec_L3_law3 p).2.2 s1 s2 hr1 hr2 l a hls hbp)

end SpecLevel3

/-- All 12 genuine Level-3 parametricity certificates for `specShell`. -/
def specLevel3Certs (i : Fin 51) : OptProof (∀ p : SpecParams, lawByIdx i (specShell p)) :=
  match i with
  | ⟨0, _⟩  => .some spec_L3_law1
  | ⟨1, _⟩  => .some spec_L3_law2
  | ⟨2, _⟩  => .some spec_L3_law3
  | ⟨3, _⟩  => .some spec_L3_law4
  | ⟨4, _⟩  => .some spec_L3_law5
  | ⟨5, _⟩  => .some spec_L3_law6
  | ⟨7, _⟩  => .some spec_L3_law8
  | ⟨30, _⟩ => .some spec_L3_law31
  | ⟨40, _⟩ => .some spec_L3_law41
  | ⟨46, _⟩ => .some spec_L3_law47
  | ⟨47, _⟩ => .some spec_L3_law48
  | ⟨50, _⟩ => .some spec_L3_law51
  | _       => .none

/-! #### 3B. Level-3 Parametricity for `engineShell` (`∀ p : EngineParams, Law_i (engineShell p)`) -/

section EngineLevel3

variable (p : EngineParams)

theorem engine_L3_law1 : Law_1 (engineShell p) := by
  intro s _ l
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro a
    cases l with
    | zero => exact ⟨[⟨a, _, _⟩], rfl⟩
    | succ n =>
        simp only [engineShell, engineApplyLaneStep, engineGetLaneLog, BinTrie.get_set_eq]
        cases s.otherLanes.get n <;> exact ⟨[⟨a, _, _⟩], rfl⟩
  · intro l2 a hne
    cases l with
    | zero =>
        cases l2 with
        | zero => exact absurd rfl hne
        | succ _ => rfl
    | succ n =>
        cases l2 with
        | zero => rfl
        | succ n2 =>
            have hn : n2 ≠ n := fun h => hne (congrArg Nat.succ h)
            simp only [engineShell, engineApplyLaneStep, engineGetLaneLog, BinTrie.get_set_ne _ n2 n _ hn]
  · intro rid tr
    simp only [engineShell, engineStepReaction]
    cases h : p.computeReaction (engineGetLaneState p s l).sem s.baseLen (engineGetLaneLog s l).length rid tr with
    | none => exact ⟨[], by simp⟩
    | some em =>
        dsimp only
        cases hv : (engineApplyLaneStep p s l _).2.1 with
        | refuse _ => exact ⟨[], by simp⟩
        | accept =>
            cases l with
            | zero => exact ⟨[_], rfl⟩
            | succ n =>
                simp only [engineApplyLaneStep, engineGetLaneLog, BinTrie.get_set_eq]
                cases s.otherLanes.get n <;> exact ⟨[_], rfl⟩
  · intro _ _ _; rfl
  · intro _ _ _ _; rfl
  · intro _ _; rfl
  · intro _; rfl

theorem engine_L3_law2 : Law_2 (engineShell p) := by
  intro s _ l a
  have hlog : (engineShell p).laneLog ((engineShell p).applyLaneStep s l a).1 l =
      (engineShell p).laneLog s l ++ [⟨a, ((engineShell p).applyLaneStep s l a).2.1,
        ((engineShell p).applyLaneStep s l a).2.2⟩] := by
    cases l with
    | zero => rfl
    | succ n =>
        simp only [engineShell, engineApplyLaneStep, engineGetLaneLog, BinTrie.get_set_eq]
        cases s.otherLanes.get n <;> rfl
  refine ⟨hlog, ?_⟩
  intro href
  have hsem_eq : ∀ l', (engineGetLaneState p (engineApplyLaneStep p s l a).1 l').sem =
      (engineGetLaneState p s l').sem := by
    intro l'
    cases l with
    | zero =>
        cases l' with
        | zero =>
            simp only [engineApplyLaneStep, engineGetLaneState, engineStepLocal]
            simp only [engineShell, engineApplyLaneStep, engineStepLocal] at href
            cases hv : p.judge a.edition s.baseState.sem (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
            | accept => simp [hv, Verdict.isAccept] at href
            | refuse _ => rfl
        | succ _ => rfl
    | succ n =>
        cases l' with
        | zero => rfl
        | succ n' =>
            by_cases hnn : n = n'
            · subst hnn
              simp only [engineApplyLaneStep, engineGetLaneState, BinTrie.get_set_eq, engineStepLocal]
              simp only [engineShell, engineApplyLaneStep, engineStepLocal] at href
              cases hget : s.otherLanes.get n with
              | none =>
                  simp only [hget] at href
                  cases hv : p.judge a.edition (initEngineLane p (n + 1) s.genesis).sem
                      (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
                  | accept => simp [hv, Verdict.isAccept] at href
                  | refuse _ => rfl
              | some e =>
                  simp only [hget] at href
                  cases hv : p.judge a.edition e.state.sem
                      (specLookupPolicy s.basePolHist s.latestPol a.basePt) a with
                  | accept => simp [hv, Verdict.isAccept] at href
                  | refuse _ => rfl
            · simp only [engineApplyLaneStep, engineGetLaneState, BinTrie.get_set_ne _ n n' _ hnn]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp only [engineShell, hsem_eq l]
  · simp only [engineShell, hsem_eq l]
  · simp only [engineShell, hsem_eq l]
  · intro u pt; simp only [engineShell]; rw [hsem_eq l]; exact ⟨rfl, rfl⟩
  · intro pid; simp only [engineShell, hsem_eq (p.permLaneOf pid)]
  · intro u pt idx
    simp only [engineShell, hsem_eq l]
    cases specParentLane l with
    | none => rfl
    | some par => simp only [Option.map, hsem_eq par]

theorem engine_L3_law3 : Law_3 (engineShell p) := by
  have h3a : ∀ s, Reachable (engineShell p) s → ∀ l a,
      let loc := (engineShell p).stepLaneLocal a.edition ((engineShell p).laneState s l)
        ((engineShell p).basePolicyAt s a.basePt) a
      let wrd := (engineShell p).applyLaneStep s l a
      (engineShell p).laneState wrd.1 l = loc.1 ∧ wrd.2.1 = loc.2.1 ∧ wrd.2.2 = loc.2.2 := by
    intro s _ l a
    cases l with
    | zero => exact ⟨rfl, rfl, rfl⟩
    | succ n =>
        simp only [engineShell, engineApplyLaneStep, engineGetLaneState, BinTrie.get_set_eq]
        cases s.otherLanes.get n <;> exact ⟨rfl, rfl, rfl⟩
  refine ⟨h3a, ?_, ?_⟩
  · intro s _ l1 l2 a1 a2 hne h1b h2b
    cases l1 with
    | zero => exact absurd rfl h1b
    | succ n1 =>
        cases l2 with
        | zero => exact absurd rfl h2b
        | succ n2 =>
            have hnn : n1 ≠ n2 := fun h => hne (congrArg Nat.succ h)
            have hnn' : n2 ≠ n1 := fun h => hnn h.symm
            have hcomm : (engineApplyLaneStep p (engineApplyLaneStep p s (n1 + 1) a1).1 (n2 + 1) a2).1 =
                (engineApplyLaneStep p (engineApplyLaneStep p s (n2 + 1) a2).1 (n1 + 1) a1).1 := by
              simp only [engineApplyLaneStep, BinTrie.get_set_ne _ n1 n2 _ hnn,
                BinTrie.get_set_ne _ n2 n1 _ hnn']
              congr 1
              exact BinTrie.set_comm s.otherLanes n1 n2 _ _ hnn
            simp only [engineShell]
            rw [hcomm]
            exact ⟨rfl, rfl, rfl, rfl⟩
  · intro s1 s2 hr1 hr2 l a hls hbp
    obtain ⟨_, hv1, hrc1⟩ := h3a s1 hr1 l a
    obtain ⟨_, hv2, hrc2⟩ := h3a s2 hr2 l a
    exact Prod.ext (by rw [hv1, hv2, hls, hbp]) (by rw [hrc1, hrc2, hls, hbp])

def EngineReplayInv (p : EngineParams) (s : EngineState) : Prop :=
  s.baseLen = s.baseLog.length ∧
  (∀ bp, bp ≤ s.baseLen → (s.basePolHist.get bp).isSome = true) ∧
  engineReplayBase p s.genesis (s.baseLog.map LaneLogEntry.act) =
    (s.baseState, s.basePolHist, s.baseLen, s.latestPol) ∧
  (∀ n,
    (∀ e ∈ engineGetLaneLog s (n + 1), e.act.basePt ≤ s.baseLen) ∧
    engineReplayOther p s.basePolHist s.latestPol (n + 1) s.genesis
      ((engineGetLaneLog s (n + 1)).map LaneLogEntry.act) = engineGetLaneState p s (n + 1))

theorem engineReplayOther_congr (p : EngineParams) (h1 h2 : BinTrie BasePolicySlice)
    (lat1 lat2 : BasePolicySlice) (l : LaneId) (gen : PersonId × KeyId) :
    ∀ (acts : List StampedAct) (ls : EngineLaneState),
      (∀ a ∈ acts, specLookupPolicy h1 lat1 a.basePt = specLookupPolicy h2 lat2 a.basePt) →
      acts.foldl (fun st a => (engineStepLocal p a.edition st (specLookupPolicy h1 lat1 a.basePt) a).1) ls =
      acts.foldl (fun st a => (engineStepLocal p a.edition st (specLookupPolicy h2 lat2 a.basePt) a).1) ls
  | [], _, _ => rfl
  | a :: rest, ls, hcongr => by
      simp only [List.foldl]
      rw [hcongr a (List.mem_cons_self ..)]
      exact engineReplayOther_congr p h1 h2 lat1 lat2 l gen rest _
        (fun x hx => hcongr x (List.mem_cons_of_mem a hx))

theorem engineReplayInv_applyLaneStep (p : EngineParams) {s : EngineState}
    (hinv : EngineReplayInv p s) (l : LaneId) (a : StampedAct)
    (hbp : a.basePt ≤ s.baseLog.length) :
    EngineReplayInv p (engineApplyLaneStep p s l a).1 := by
  obtain ⟨hlen, hpop, hbase, hoth⟩ := hinv
  cases l with
  | zero =>
      simp only [engineApplyLaneStep]
      refine ⟨by simp [hlen], ?_, ?_, ?_⟩
      · intro bp hle
        dsimp only at hle ⊢
        by_cases heq : bp = s.baseLen + 1
        · subst heq; simp [BinTrie.get_set_eq]
        · have hlt : bp ≤ s.baseLen := by omega
          rw [BinTrie.get_set_ne _ (s.baseLen + 1) bp _ (fun h => heq h.symm)]
          exact hpop bp hlt
      · unfold engineReplayBase at hbase ⊢
        dsimp only
        rw [List.map_append, List.foldl_append, hbase]
        rfl
      · intro n
        obtain ⟨hbound, hrep⟩ := hoth n
        refine ⟨fun e he => Nat.le_trans (hbound e he) (Nat.le_succ _), ?_⟩
        simp only [engineGetLaneLog, engineGetLaneState] at hbound hrep ⊢
        rw [← hrep]
        unfold engineReplayOther
        apply engineReplayOther_congr p _ _ _ _ (n + 1) s.genesis
        intro act hact
        obtain ⟨e, he, rfl⟩ := List.mem_map.mp hact
        have hle := hbound e he
        exact specLookupPolicy_set_gt s.basePolHist s.latestPol _ s.baseLen e.act.basePt (hpop _ hle) hle
  | succ k =>
      simp only [engineApplyLaneStep]
      refine ⟨hlen, hpop, hbase, ?_⟩
      intro n
      by_cases hkn : k = n
      · subst hkn
        obtain ⟨hbound, hrep⟩ := hoth k
        let bp := specLookupPolicy s.basePolHist s.latestPol a.basePt
        let curEntry := match s.otherLanes.get k with
          | some e => e
          | none   => { log := [], state := initEngineLane p (k + 1) s.genesis }
        let stepRes := engineStepLocal p a.edition curEntry.state bp a
        let newEntry : EngineLaneEntry := { log := curEntry.log ++ [⟨a, stepRes.2.1, stepRes.2.2⟩], state := stepRes.1 }
        let s' : EngineState := { s with otherLanes := s.otherLanes.set k newEntry }
        change (∀ e ∈ engineGetLaneLog s' (k + 1), e.act.basePt ≤ s'.baseLen) ∧
          engineReplayOther p s'.basePolHist s'.latestPol (k + 1) s'.genesis
            ((engineGetLaneLog s' (k + 1)).map LaneLogEntry.act) = engineGetLaneState p s' (k + 1)
        have hlog_eq : engineGetLaneLog s' (k + 1) =
            engineGetLaneLog s (k + 1) ++ [⟨a, stepRes.2.1, stepRes.2.2⟩] := by
          simp only [s', newEntry, curEntry, engineGetLaneLog, BinTrie.get_set_eq]
          cases s.otherLanes.get k <;> rfl
        have hst_eq : engineGetLaneState p s' (k + 1) =
            (engineStepLocal p a.edition (engineGetLaneState p s (k + 1)) bp a).1 := by
          simp only [s', newEntry, stepRes, curEntry, engineGetLaneState, BinTrie.get_set_eq]
          cases s.otherLanes.get k <;> rfl
        refine ⟨?_, ?_⟩
        · intro e he
          rw [hlog_eq, List.mem_append] at he
          rcases he with he1 | he2
          · exact hbound e he1
          · simp only [List.mem_singleton] at he2
            subst he2; rw [hlen]; exact hbp
        · rw [hlog_eq, hst_eq]
          unfold engineReplayOther at hrep ⊢
          rw [List.map_append, List.foldl_append, hrep]
          rfl
      · obtain ⟨hbound, hrep⟩ := hoth n
        simp only [engineGetLaneLog, engineGetLaneState, BinTrie.get_set_ne _ k n _ hkn] at hbound hrep ⊢
        exact ⟨hbound, hrep⟩

theorem engineReplayInv_reachable (p : EngineParams) :
    ∀ s, Reachable (engineShell p) s → EngineReplayInv p s := by
  intro s hr
  induction hr with
  | deploy p0 k0 =>
      refine ⟨rfl, ?_, rfl, ?_⟩
      · intro bp hle
        dsimp only [engineShell] at hle ⊢
        have hb0 : bp = 0 := by omega
        subst hb0; simp [BinTrie.get_set_eq]
      · intro n
        refine ⟨fun e he => by simp [engineShell, engineGetLaneLog, BinTrie.get_empty] at he, ?_⟩
        simp [engineShell, engineGetLaneLog, engineGetLaneState, engineReplayOther, BinTrie.get_empty]
  | laneStep _ l a hbp ih =>
      exact engineReplayInv_applyLaneStep p ih l a hbp
  | @reactionStep s0 _ l rid tr ih =>
      simp only [engineShell, engineStepReaction]
      cases hcr : p.computeReaction (engineGetLaneState p s0 l).sem s0.baseLen (engineGetLaneLog s0 l).length rid tr with
      | none => exact ih
      | some em =>
          simp only []
          let emitted : StampedAct := {
            actId := em.actId, time := em.time, edition := em.edition, basePt := s0.baseLen,
            cause := some em.cause,
            raw := { sender := .reaction rid, auth := none, usedPerm := em.usedPerm,
                     payload := em.payload, basedOn := some tr.actId, versionParts := em.versionParts,
                     actSteps := 1, actBytes := 1, sig := none } }
          change EngineReplayInv p
            (match (engineApplyLaneStep p s0 l emitted).2.1 with
             | .accept => ((engineApplyLaneStep p s0 l emitted).1, some emitted)
             | .refuse _ => (s0, none)).1
          cases hv : (engineApplyLaneStep p s0 l emitted).2.1 with
          | refuse _ => exact ih
          | accept =>
              have hbp : emitted.basePt ≤ s0.baseLog.length := Nat.le_of_eq ih.1
              exact engineReplayInv_applyLaneStep p ih l emitted hbp
  | blobPut _ _ _ _ ih => exact ih
  | blobErase _ _ _ _ _ ih => exact ih
  | emailStore _ _ _ ih => exact ih
  | emailErase _ _ ih => exact ih

theorem engine_L3_law4 : Law_4 (engineShell p) := by
  intro s hr l
  obtain ⟨_, _, hbase, hoth⟩ := engineReplayInv_reachable p s hr
  cases l with
  | zero =>
      simp only [engineShell, W1System.laneActs, engineReplayLane, engineGetLaneLog, baseLane, hbase]
      rfl
  | succ n =>
      simp only [engineShell, W1System.laneActs, engineReplayLane, engineGetLaneLog, baseLane, hbase]
      exact (hoth n).2

theorem engine_L3_law5 : Law_5 (engineShell p) := by
  intro s _ l raw aid t ed tok
  exact ⟨rfl, rfl, rfl, rfl, fun _ => ⟨rfl, rfl, rfl, rfl⟩⟩

theorem engine_L3_law6 : Law_6 (engineShell p) := by
  intro s hr l a_old a_new hbp1 _
  dsimp only
  intro hbp2
  have hr1 : Reachable (engineShell p) ((engineShell p).applyLaneStep s l a_old).1 :=
    .laneStep hr l a_old hbp1
  have hr2 : Reachable (engineShell p) ((engineShell p).applyLaneStep ((engineShell p).applyLaneStep s l a_old).1 l a_new).1 :=
    .laneStep hr1 l a_new hbp2
  refine ⟨engine_L3_law4 p _ hr2 l, ?_⟩
  have hlog1 := (engine_L3_law2 p s hr l a_old).1
  have hlog2 := (engine_L3_law2 p _ hr1 l a_new).1
  refine ⟨⟨a_old, ((engineShell p).applyLaneStep s l a_old).2.1,
           ((engineShell p).applyLaneStep s l a_old).2.2⟩, ?_, rfl, rfl⟩
  rw [hlog2, hlog1]
  simp

theorem engine_L3_law8 : Law_8 (engineShell p) := by
  intro s1 s2 hr1 hr2 l a hls hbp
  exact congrArg Prod.fst ((engine_L3_law3 p).2.2 s1 s2 hr1 hr2 l a hls hbp)

theorem engine_L3_law31 : Law_31 (engineShell p) := fun _ _ _ _ _ _ _ _ _ => rfl

theorem engine_L3_law41 : Law_41 (engineShell p) := by
  intro s _ l rid tr em hem
  simp only [engineShell, engineStepReaction] at hem
  cases h : p.computeReaction (engineGetLaneState p s l).sem s.baseLen (engineGetLaneLog s l).length rid tr with
  | none => simp [h] at hem
  | some rec =>
      simp only [h] at hem
      let emitted : StampedAct := {
        actId := rec.actId, time := rec.time, edition := rec.edition, basePt := s.baseLen,
        cause := some rec.cause,
        raw := { sender := .reaction rid, auth := none, usedPerm := rec.usedPerm,
                 payload := rec.payload, basedOn := some tr.actId, versionParts := rec.versionParts,
                 actSteps := 1, actBytes := 1, sig := none } }
      change (match (engineApplyLaneStep p s l emitted).2.1 with
              | .accept => ((engineApplyLaneStep p s l emitted).1, some emitted)
              | .refuse _ => (s, none)).2 = some em at hem
      cases hv : (engineApplyLaneStep p s l emitted).2.1 with
      | refuse _ => simp [hv] at hem
      | accept =>
          simp only [hv, Option.some.injEq] at hem
          rw [← hem]

theorem engine_L3_law47 : Law_47 (engineShell p) := by
  intro s _ caller l1 p1 l2 p2 d u hne
  refine ⟨rfl, ?_⟩
  simp only [engineShell]
  rw [BinTrie.get3_del3_ne_lp s.blobs l1 p1 d l2 p2 d hne]
  cases l2 <;> rfl

theorem engine_L3_law48 : Law_48 (engineShell p) := by
  intro s hr l
  refine ⟨fun caller l2 p2 d => ⟨rfl, ?_⟩, fun pid => ⟨rfl, ?_⟩⟩
  · exact engine_L3_law4 p s hr l
  · exact engine_L3_law4 p s hr l

theorem engine_L3_law51 : Law_51 (engineShell p) := by
  intro s1 s2 hr1 hr2 l a hls hbp _
  exact congrArg Prod.fst ((engine_L3_law3 p).2.2 s1 s2 hr1 hr2 l a hls hbp)

end EngineLevel3

/-- All 12 genuine Level-3 parametricity certificates for `engineShell`. -/
def engineLevel3Certs (i : Fin 51) : OptProof (∀ p : EngineParams, lawByIdx i (engineShell p)) :=
  match i with
  | ⟨0, _⟩  => .some engine_L3_law1
  | ⟨1, _⟩  => .some engine_L3_law2
  | ⟨2, _⟩  => .some engine_L3_law3
  | ⟨3, _⟩  => .some engine_L3_law4
  | ⟨4, _⟩  => .some engine_L3_law5
  | ⟨5, _⟩  => .some engine_L3_law6
  | ⟨7, _⟩  => .some engine_L3_law8
  | ⟨30, _⟩ => .some engine_L3_law31
  | ⟨40, _⟩ => .some engine_L3_law41
  | ⟨46, _⟩ => .some engine_L3_law47
  | ⟨47, _⟩ => .some engine_L3_law48
  | ⟨50, _⟩ => .some engine_L3_law51
  | _       => .none

/-! ===========================================================================
    PART 4 — EXACT STRONG BISIMULATION REFINEMENT (`unified_bisim`)
    =========================================================================== -/

/-- Exact fold-fusion materialization homomorphism `SpecLaneSem → EngineLaneSem`. -/
def materializeSem (sem : SpecLaneSem) : EngineLaneSem where
  gov   := foldGovFiber sem.laneId sem.genesis sem.accLog
  parts := foldPartTrie sem.accLog

/-- Exact fold-fusion materialization homomorphism `SpecLaneState → EngineLaneState`. -/
def materializeLane (ls : SpecLaneState) : EngineLaneState where
  sem          := materializeSem ls.sem
  lastAccepted := ls.lastAccepted

theorem materialize_partFiber_eq (sem : SpecLaneSem) (pt : PartId) :
    engineGetPartFiber (materializeSem sem) pt = specPartFiber sem pt :=
  foldPartTrie_get_eq sem.accLog pt

theorem materialize_judge_eq (ed : EditionId) (sem : SpecLaneSem) (bp : BasePolicySlice) (a : StampedAct) :
    specMechanisms.judge ed sem bp a = engineMechanisms.judge ed (materializeSem sem) bp a := by
  unfold specMechanisms engineMechanisms
  dsimp only
  have hpf : specPartFiber sem = engineGetPartFiber (materializeSem sem) :=
    funext (fun pt => (materialize_partFiber_eq sem pt).symm)
  rw [hpf]
  rfl

/-- **CORE FOLD-FUSION COMMUTATION LEMMA**:
    `stepLaneLocal` on `unifiedSpec` (append to `accLog`) commutes EXACTLY via
    `materializeLane` with `stepLaneLocal` on `unifiedEngine` (1-step `stepGovFiber`
    + 1-step `stepPartTrie`)! -/
theorem materialize_stepLaneLocal (ed : EditionId) (ls : SpecLaneState)
    (bp : BasePolicySlice) (a : StampedAct) :
    materializeLane (specStepLocal specMechanisms ed ls bp a).1 =
      (engineStepLocal engineMechanisms ed (materializeLane ls) bp a).1 ∧
    (specStepLocal specMechanisms ed ls bp a).2 =
      (engineStepLocal engineMechanisms ed (materializeLane ls) bp a).2 := by
  unfold specStepLocal engineStepLocal
  dsimp only [materializeLane]
  rw [← materialize_judge_eq ed ls.sem bp a]
  cases hv : specMechanisms.judge ed ls.sem bp a with
  | refuse code => exact ⟨rfl, rfl⟩
  | accept =>
      refine ⟨?_, rfl⟩
      unfold materializeSem engineMechanisms
      dsimp only
      rw [foldGovFiber_append, foldPartTrie_append]

theorem materialize_initLane (l : LaneId) (gen : PersonId × KeyId) :
    materializeLane (initSpecLane l gen) = initEngineLane engineMechanisms l gen := rfl

theorem materialize_replayBase (gen : PersonId × KeyId) (acts : List StampedAct) :
    let r1 := specReplayBase specMechanisms gen acts
    let r2 := engineReplayBase engineMechanisms gen acts
    materializeLane r1.1 = r2.1 ∧ r1.2 = r2.2 := by
  unfold specReplayBase engineReplayBase
  dsimp only
  suffices ∀ (xs : List StampedAct)
      (ls1 : SpecLaneState) (hist : BinTrie BasePolicySlice) (len : Nat) (lat : BasePolicySlice),
      let r1 := xs.foldl (fun (ls, h, n, l) a =>
        let bp := specLookupPolicy h l a.basePt
        let (ls', _, _) := specStepLocal specMechanisms a.edition ls bp a
        let n' := n + 1
        let pol' := specMechanisms.policyOf n' ls'.sem
        (ls', h.set n' pol', n', pol')) (ls1, hist, len, lat)
      let r2 := xs.foldl (fun (ls, h, n, l) a =>
        let bp := specLookupPolicy h l a.basePt
        let (ls', _, _) := engineStepLocal engineMechanisms a.edition ls bp a
        let n' := n + 1
        let pol' := engineMechanisms.policyOf n' ls'.sem
        (ls', h.set n' pol', n', pol')) (materializeLane ls1, hist, len, lat)
      materializeLane r1.1 = r2.1 ∧ r1.2 = r2.2 by
    exact this acts (initSpecLane 0 gen)
      (BinTrie.set .empty 0 (specMechanisms.policyOf 0 (initSpecLane 0 gen).sem)) 0
      (specMechanisms.policyOf 0 (initSpecLane 0 gen).sem)
  intro xs
  induction xs with
  | nil => intro ls1 hist len lat; exact ⟨rfl, rfl⟩
  | cons a rest ih =>
      intro ls1 hist len lat
      simp only [List.foldl]
      have hst := (materialize_stepLaneLocal a.edition ls1 (specLookupPolicy hist lat a.basePt) a).1
      have hpol : specMechanisms.policyOf (len + 1) (specStepLocal specMechanisms a.edition ls1 (specLookupPolicy hist lat a.basePt) a).1.sem =
          engineMechanisms.policyOf (len + 1) (engineStepLocal engineMechanisms a.edition (materializeLane ls1) (specLookupPolicy hist lat a.basePt) a).1.sem := by
        rw [← congrArg EngineLaneState.sem hst]; rfl
      rw [← hpol, ← hst]
      exact ih _ _ _ _

theorem materialize_replayOther (hist : BinTrie BasePolicySlice) (latest : BasePolicySlice)
    (l : LaneId) (gen : PersonId × KeyId) (acts : List StampedAct) :
    materializeLane (specReplayOther specMechanisms hist latest l gen acts) =
      engineReplayOther engineMechanisms hist latest l gen acts := by
  unfold specReplayOther engineReplayOther
  suffices ∀ (xs : List StampedAct) (ls1 : SpecLaneState),
      materializeLane (xs.foldl (fun ls a =>
        (specStepLocal specMechanisms a.edition ls (specLookupPolicy hist latest a.basePt) a).1) ls1) =
      xs.foldl (fun ls a =>
        (engineStepLocal engineMechanisms a.edition ls (specLookupPolicy hist latest a.basePt) a).1)
        (materializeLane ls1) by
    exact this acts (initSpecLane l gen)
  intro xs
  induction xs with
  | nil => intro _; rfl
  | cons a rest ih =>
      intro ls1
      simp only [List.foldl]
      rw [← (materialize_stepLaneLocal a.edition ls1 (specLookupPolicy hist latest a.basePt) a).1]
      exact ih _

theorem materialize_replayLane (baseD : List StampedAct) (l : LaneId)
    (laneD : List StampedAct) (gen : PersonId × KeyId) :
    materializeLane (specReplayLane specMechanisms baseD l laneD gen) =
      engineReplayLane engineMechanisms baseD l laneD gen := by
  unfold specReplayLane engineReplayLane
  have hb := materialize_replayBase gen baseD
  dsimp only at hb ⊢
  obtain ⟨h1, h2⟩ := hb
  have hhist : (specReplayBase specMechanisms gen baseD).2.1 =
      (engineReplayBase engineMechanisms gen baseD).2.1 := congrArg Prod.fst h2
  have hlat : (specReplayBase specMechanisms gen baseD).2.2.2 =
      (engineReplayBase engineMechanisms gen baseD).2.2.2 := congrArg (fun x => x.2.2) h2
  cases l with
  | zero => exact h1
  | succ n =>
      rw [← hhist, ← hlat]
      exact materialize_replayOther _ _ (n + 1) gen laneD

/-- Exact world-state bisimulation relation `UnifiedR : SpecState → EngineState → Prop`. -/
def UnifiedR (s1 : SpecState) (s2 : EngineState) : Prop :=
  s1.genesis = s2.genesis ∧
  s1.baseLog = s2.baseLog ∧
  materializeLane s1.baseState = s2.baseState ∧
  s1.basePolHist = s2.basePolHist ∧
  s1.baseLen = s2.baseLen ∧
  s1.latestPol = s2.latestPol ∧
  BinTrie.Rel (fun e1 e2 => e1.log = e2.log ∧ materializeLane e1.state = e2.state)
    s1.otherLanes s2.otherLanes ∧
  s1.blobs = s2.blobs ∧
  s1.emails = s2.emails

theorem binTrie_rel_right_unique {α β : Type} {R : α → β → Prop}
    (hru : ∀ a b1 b2, R a b1 → R a b2 → b1 = b2) :
    ∀ {t1 : BinTrie α} {t2a t2b : BinTrie β},
      BinTrie.Rel R t1 t2a → BinTrie.Rel R t1 t2b → t2a = t2b
  | _, _, _, .empty, .empty => rfl
  | .node v1 _ _, .node v2a _ _, .node v2b _ _, .node hva hla hra, .node hvb hlb hrb => by
      have hl := binTrie_rel_right_unique hru hla hlb
      have hr := binTrie_rel_right_unique hru hra hrb
      have hv : v2a = v2b := by
        cases v1 with
        | none =>
            cases v2a <;> cases v2b <;> try rfl
            · cases hvb
            · cases hva
            · cases hva
        | some a =>
            cases v2a with
            | none => cases hva
            | some ba =>
                cases v2b with
                | none => cases hvb
                | some bb => exact congrArg some (hru a ba bb hva hvb)
      rw [hv, hl, hr]

theorem unifiedR_right_unique (s1 : SpecState) (s2a s2b : EngineState)
    (ha : UnifiedR s1 s2a) (hb : UnifiedR s1 s2b) : s2a = s2b := by
  obtain ⟨hg1, hbl1, hbs1, hph1, hlen1, hlat1, hoth1, hblob1, hem1⟩ := ha
  obtain ⟨hg2, hbl2, hbs2, hph2, hlen2, hlat2, hoth2, hblob2, hem2⟩ := hb
  have hoth_eq : s2a.otherLanes = s2b.otherLanes :=
    binTrie_rel_right_unique (fun e1 e2a e2b ⟨hl1, hs1⟩ ⟨hl2, hs2⟩ => by
      cases e2a; cases e2b; simp only [EngineLaneEntry.mk.injEq]
      exact ⟨hl1.symm.trans hl2, hs1.symm.trans hs2⟩) hoth1 hoth2
  cases s2a; cases s2b
  simp only [EngineState.mk.injEq] at *
  exact ⟨hg1.symm.trans hg2, hbl1.symm.trans hbl2, hbs1.symm.trans hbs2,
         hph1.symm.trans hph2, hlen1.symm.trans hlen2, hlat1.symm.trans hlat2,
         hoth_eq, hblob1.symm.trans hblob2, hem1.symm.trans hem2⟩

theorem unifiedR_laneState {s1 : SpecState} {s2 : EngineState} (hR : UnifiedR s1 s2) (l : LaneId) :
    materializeLane (specGetLaneState s1 l) = engineGetLaneState engineMechanisms s2 l := by
  obtain ⟨hgen, _, hbs, _, _, _, hoth, _, _⟩ := hR
  cases l with
  | zero => exact hbs
  | succ n =>
      simp only [specGetLaneState, engineGetLaneState]
      have hget := BinTrie.rel_get hoth n
      cases h1 : s1.otherLanes.get n <;> cases h2 : s2.otherLanes.get n <;> simp [h1, h2] at hget
      · rw [hgen]; rfl
      · exact hget.2

theorem unifiedR_laneLog {s1 : SpecState} {s2 : EngineState} (hR : UnifiedR s1 s2) (l : LaneId) :
    specGetLaneLog s1 l = engineGetLaneLog s2 l := by
  obtain ⟨_, hbl, _, _, _, _, hoth, _, _⟩ := hR
  cases l with
  | zero => exact hbl
  | succ n =>
      simp only [specGetLaneLog, engineGetLaneLog]
      have hget := BinTrie.rel_get hoth n
      cases h1 : s1.otherLanes.get n <;> cases h2 : s2.otherLanes.get n <;> simp [h1, h2] at hget
      · rfl
      · exact hget.1

theorem unifiedR_applyLaneStep {s1 : SpecState} {s2 : EngineState} (hR : UnifiedR s1 s2)
    (l : LaneId) (a : StampedAct) :
    UnifiedR (specApplyLaneStep specMechanisms s1 l a).1
             (engineApplyLaneStep engineMechanisms s2 l a).1 ∧
    (specApplyLaneStep specMechanisms s1 l a).2 =
      (engineApplyLaneStep engineMechanisms s2 l a).2 := by
  obtain ⟨hgen, hbl, hbs, hph, hlen, hlat, hoth, hblob, hem⟩ := hR
  cases l with
  | zero =>
      simp only [specApplyLaneStep, engineApplyLaneStep]
      rw [← hph, ← hlat]
      have hstep := materialize_stepLaneLocal a.edition s1.baseState
        (specLookupPolicy s1.basePolHist s1.latestPol a.basePt) a
      have hv : (specStepLocal specMechanisms a.edition s1.baseState (specLookupPolicy s1.basePolHist s1.latestPol a.basePt) a).2.1 =
          (engineStepLocal engineMechanisms a.edition (materializeLane s1.baseState) (specLookupPolicy s1.basePolHist s1.latestPol a.basePt) a).2.1 :=
        congrArg Prod.fst hstep.2
      have hrc : (specStepLocal specMechanisms a.edition s1.baseState (specLookupPolicy s1.basePolHist s1.latestPol a.basePt) a).2.2 =
          (engineStepLocal engineMechanisms a.edition (materializeLane s1.baseState) (specLookupPolicy s1.basePolHist s1.latestPol a.basePt) a).2.2 :=
        congrArg Prod.snd hstep.2
      have hpol : specMechanisms.policyOf (s1.baseLen + 1)
          (specStepLocal specMechanisms a.edition s1.baseState (specLookupPolicy s1.basePolHist s1.latestPol a.basePt) a).1.sem =
          engineMechanisms.policyOf (s2.baseLen + 1)
          (engineStepLocal engineMechanisms a.edition (materializeLane s1.baseState) (specLookupPolicy s1.basePolHist s1.latestPol a.basePt) a).1.sem := by
        rw [← congrArg EngineLaneState.sem hstep.1, hlen]; rfl
      rw [← hbs]
      refine ⟨⟨hgen, ?_, hstep.1, ?_, by rw [hlen], hpol, hoth, hblob, hem⟩, hstep.2⟩
      · rw [hbl, hv, hrc]
      · rw [hpol, hlen]
  | succ n =>
      simp only [specApplyLaneStep, engineApplyLaneStep]
      rw [← hph, ← hlat]
      have hget := BinTrie.rel_get hoth n
      have hlog_eq : (match s1.otherLanes.get n with | some e => e | none => ⟨[], initSpecLane (n + 1) s1.genesis⟩).log =
          (match s2.otherLanes.get n with | some e => e | none => ⟨[], initEngineLane engineMechanisms (n + 1) s2.genesis⟩).log := by
        cases h1 : s1.otherLanes.get n <;> cases h2 : s2.otherLanes.get n <;> simp [h1, h2] at hget ⊢
        exact hget.1
      have hst_eq : materializeLane (match s1.otherLanes.get n with | some e => e | none => ⟨[], initSpecLane (n + 1) s1.genesis⟩).state =
          (match s2.otherLanes.get n with | some e => e | none => ⟨[], initEngineLane engineMechanisms (n + 1) s2.genesis⟩).state := by
        cases h1 : s1.otherLanes.get n <;> cases h2 : s2.otherLanes.get n <;> simp [h1, h2] at hget ⊢
        · rw [hgen]; rfl
        · exact hget.2
      have hstep := materialize_stepLaneLocal a.edition
        (match s1.otherLanes.get n with | some e => e | none => ⟨[], initSpecLane (n + 1) s1.genesis⟩).state
        (specLookupPolicy s1.basePolHist s1.latestPol a.basePt) a
      rw [hst_eq] at hstep
      have hv := congrArg Prod.fst hstep.2
      have hrc := congrArg Prod.snd hstep.2
      refine ⟨⟨hgen, hbl, hbs, rfl, hlen, rfl, ?_, hblob, hem⟩, hstep.2⟩
      apply BinTrie.rel_set hoth n
      exact ⟨by rw [hlog_eq, hv, hrc], hstep.1⟩

/-- **THE EXACT STRONG BISIMULATION REFINEMENT THEOREM (`unified_bisim`)**:
    Proves that `unifiedSpec` (pure append-only `AcceptedLog` coalgebra) and
    `unifiedEngine` ($O(\log n)$ materialized `BinTrie` fiber engine) are
    strongly bisimilar across `deploy`, all 7 `Reachable` operations,
    `stepLaneLocal`, `replayLane`, and all 27 observational queries! -/
def unified_bisim : SystemBisim unifiedSpec unifiedEngine where
  crypto_eq        := rfl
  ceilings_eq      := rfl
  runVM_eq         := rfl
  editionOpCost_eq := rfl
  R                := UnifiedR
  R_right_unique   := unifiedR_right_unique
  RL               := fun ls1 ls2 => materializeLane ls1 = ls2
  RL_right_unique  := fun _ _ _ h1 h2 => h1.symm.trans h2
  deploy_rel       := fun p0 k0 =>
    ⟨rfl, rfl, rfl, rfl, rfl, rfl, .empty, rfl, rfl⟩
  applyLaneStep_rel := fun _ _ l a hR => unifiedR_applyLaneStep hR l a
  stepReaction_rel := fun s1 s2 l rid tr hR => by
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell, specStepReaction, engineStepReaction]
    have hsem := congrArg EngineLaneState.sem (unifiedR_laneState hR l)
    have hlog := unifiedR_laneLog hR l
    have hcr : specMechanisms.computeReaction (specGetLaneState s1 l).sem s1.baseLen (specGetLaneLog s1 l).length rid tr =
        engineMechanisms.computeReaction (engineGetLaneState engineMechanisms s2 l).sem s2.baseLen (engineGetLaneLog s2 l).length rid tr := by
      rw [← hsem, ← hlog, hR.2.2.2.2.1]
      unfold specMechanisms engineMechanisms
      dsimp only
      have hpf : specPartFiber (specGetLaneState s1 l).sem =
          engineGetPartFiber (materializeSem (specGetLaneState s1 l).sem) :=
        funext (fun pt => (materialize_partFiber_eq _ pt).symm)
      rw [hpf]; rfl
    rw [hcr]
    cases h : engineMechanisms.computeReaction (engineGetLaneState engineMechanisms s2 l).sem s2.baseLen (engineGetLaneLog s2 l).length rid tr with
    | none => exact ⟨hR, rfl⟩
    | some em =>
        dsimp only
        rw [hR.2.2.2.2.1]
        have hstep := unifiedR_applyLaneStep hR l
          { actId := em.actId, time := em.time, edition := em.edition, basePt := s2.baseLen,
            cause := some em.cause,
            raw := { sender := .reaction rid, auth := none, usedPerm := em.usedPerm,
                     payload := em.payload, basedOn := some tr.actId, versionParts := em.versionParts,
                     actSteps := 1, actBytes := 1, sig := none } }
        have hv : (specApplyLaneStep specMechanisms s1 l _).2.1 =
            (engineApplyLaneStep engineMechanisms s2 l _).2.1 := congrArg Prod.fst hstep.2
        rw [hv]
        cases hv2 : (engineApplyLaneStep engineMechanisms s2 l _).2.1 with
        | accept   => exact ⟨hstep.1, rfl⟩
        | refuse _ => exact ⟨hR, rfl⟩
  blobPut_rel      := fun s1 s2 l pt b hR => by
    obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9⟩ := hR
    exact ⟨⟨h1, h2, h3, h4, h5, h6, h7, congrArg (fun m => BinTrie.set3 m l pt _ b) h8, h9⟩, rfl⟩
  blobErase_rel    := fun s1 s2 _ l pt d hR => by
    obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9⟩ := hR
    exact ⟨h1, h2, h3, h4, h5, h6, h7, congrArg (fun m => BinTrie.del3 m l pt d) h8, h9⟩
  emailStore_rel   := fun s1 s2 p e hR => by
    obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9⟩ := hR
    exact ⟨h1, h2, h3, h4, h5, h6, h7, h8, congrArg (fun m => m.set p e) h9⟩
  emailErase_rel   := fun s1 s2 p hR => by
    obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9⟩ := hR
    exact ⟨h1, h2, h3, h4, h5, h6, h7, h8, congrArg (fun m => m.del p) h9⟩
  laneState_rel     := fun _ _ l hR => unifiedR_laneState hR l
  stepLaneLocal_rel := fun ed ls1 ls2 bp a hRL => by
    subst hRL; exact materialize_stepLaneLocal ed ls1 bp a
  replayLane_rel    := fun baseD l laneD gen => materialize_replayLane baseD l laneD gen
  replay_singleton_reflect_ne := fun base1 base2 l a gen hlb hne heq => by
    apply hne
    have hm1 := materialize_replayLane base1 l [a] gen
    have hm2 := materialize_replayLane base2 l [a] gen
    have hla : (specReplayLane specMechanisms base1 l [a] gen).lastAccepted =
        (specReplayLane specMechanisms base2 l [a] gen).lastAccepted := by
      change (materializeLane (specReplayLane specMechanisms base1 l [a] gen)).lastAccepted =
          (materializeLane (specReplayLane specMechanisms base2 l [a] gen)).lastAccepted
      rw [hm1, hm2]
      exact congrArg EngineLaneState.lastAccepted heq
    cases l with
    | zero => exact absurd rfl hlb
    | succ n =>
        simp only [unifiedSpec, specShell] at hla ⊢
        unfold specReplayLane specReplayOther at hla ⊢
        simp only [List.foldl, specStepLocal] at hla ⊢
        cases hv1 : specMechanisms.judge a.edition (initSpecLane (n + 1) gen).sem
            (specLookupPolicy (specReplayBase specMechanisms gen base1).2.1
              (specReplayBase specMechanisms gen base1).2.2.2 a.basePt) a <;>
        cases hv2 : specMechanisms.judge a.edition (initSpecLane (n + 1) gen).sem
            (specLookupPolicy (specReplayBase specMechanisms gen base2).2.1
              (specReplayBase specMechanisms gen base2).2.2.2 a.basePt) a
        · rfl
        · simp [hv1, hv2] at hla
        · simp [hv1, hv2] at hla
        · rfl
  genesisCfg_eq       := fun _ _ hR => hR.1
  doorStamp_eq        := fun _ _ _ _ _ _ _ _ hR => by simp [unifiedSpec, unifiedEngine, specShell, engineShell, hR.2.2.2.2.1]
  basePolicyAt_eq     := fun _ _ bp hR => by simp [unifiedSpec, unifiedEngine, specShell, engineShell, hR.2.2.2.1, hR.2.2.2.2.2.1]
  laneLog_eq          := fun _ _ l hR => unifiedR_laneLog hR l
  laneBasePt_eq       := fun s1 s2 l hR => by
    have h := congrArg EngineLaneState.sem (unifiedR_laneState hR l)
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]; rw [← h]; rfl
  laneGov_eq          := fun s1 s2 l hR => by
    have h := congrArg EngineLaneState.sem (unifiedR_laneState hR l)
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]; rw [← h]; rfl
  laneLimits_eq       := fun s1 s2 l hR => by
    have h := congrArg EngineLaneState.sem (unifiedR_laneState hR l)
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]; rw [← h]; rfl
  parentLayer_eq      := fun _ _ _ _ => rfl
  canSee_eq           := fun s1 s2 u l pt hR => by
    have h := congrArg EngineLaneState.sem (unifiedR_laneState hR l)
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]; rw [← h]; rfl
  canWrite_eq         := fun s1 s2 u l pt hR => by
    have h := congrArg EngineLaneState.sem (unifiedR_laneState hR l)
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]; rw [← h]; rfl
  hasPerm_eq          := fun s1 s2 pid hR => by
    have h := congrArg EngineLaneState.sem (unifiedR_laneState hR (permHomeLane pid))
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    change specMechanisms.hasPermOf (specGetLaneState s1 (permHomeLane pid)).sem pid =
      engineMechanisms.hasPermOf (engineGetLaneState engineMechanisms s2 (permHomeLane pid)).sem pid
    rw [← h]; rfl
  permGiver_eq        := fun s1 s2 pid hR => by
    have h := congrArg EngineLaneState.sem (unifiedR_laneState hR (permHomeLane pid))
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    change specMechanisms.permGiverOf (specGetLaneState s1 (permHomeLane pid)).sem pid =
      engineMechanisms.permGiverOf (engineGetLaneState engineMechanisms s2 (permHomeLane pid)).sem pid
    rw [← h]; rfl
  permKind_eq         := fun s1 s2 pid hR => by
    have h := congrArg EngineLaneState.sem (unifiedR_laneState hR (permHomeLane pid))
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    change specMechanisms.permKindOf (specGetLaneState s1 (permHomeLane pid)).sem pid =
      engineMechanisms.permKindOf (engineGetLaneState engineMechanisms s2 (permHomeLane pid)).sem pid
    rw [← h]; rfl
  permParent_eq       := fun s1 s2 pid hR => by
    have h := congrArg EngineLaneState.sem (unifiedR_laneState hR (permHomeLane pid))
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    change specMechanisms.permParentOf (specGetLaneState s1 (permHomeLane pid)).sem pid =
      engineMechanisms.permParentOf (engineGetLaneState engineMechanisms s2 (permHomeLane pid)).sem pid
    rw [← h]; rfl
  permHolder_eq       := fun s1 s2 pid hR => by
    have h := congrArg EngineLaneState.sem (unifiedR_laneState hR (permHomeLane pid))
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    change specMechanisms.permHolderOf (specGetLaneState s1 (permHomeLane pid)).sem pid =
      engineMechanisms.permHolderOf (engineGetLaneState engineMechanisms s2 (permHomeLane pid)).sem pid
    rw [← h]; rfl
  permLane_eq         := fun s1 s2 pid hR => by
    have h := congrArg EngineLaneState.sem (unifiedR_laneState hR (permHomeLane pid))
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    change specMechanisms.permLaneQueryOf (specGetLaneState s1 (permHomeLane pid)).sem pid =
      engineMechanisms.permLaneQueryOf (engineGetLaneState engineMechanisms s2 (permHomeLane pid)).sem pid
    rw [← h]; rfl
  readPart_eq         := fun s1 s2 u l pt idx hR => by
    have hc := congrArg EngineLaneState.sem (unifiedR_laneState hR l)
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    rw [← hc]
    cases hp : specParentLane l with
    | none =>
        unfold specMechanisms engineMechanisms
        dsimp only [materializeLane]
        rw [materialize_partFiber_eq]; rfl
    | some par =>
        have hpar := congrArg EngineLaneState.sem (unifiedR_laneState hR par)
        simp only [Option.map]
        rw [← hpar]
        unfold specMechanisms engineMechanisms
        dsimp only [materializeLane, Option.map]
        rw [materialize_partFiber_eq, materialize_partFiber_eq]; rfl
  readRefused_eq      := fun s1 s2 u l aid hR => by
    have hc := congrArg EngineLaneState.sem (unifiedR_laneState hR l)
    have hlg := unifiedR_laneLog hR l
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    rw [← hc, ← hlg]; rfl
  indexIsStale_eq     := fun s1 s2 l pt idx hR => by
    have hc := congrArg EngineLaneState.sem (unifiedR_laneState hR l)
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    rw [← hc]
    unfold specMechanisms engineMechanisms
    dsimp only [materializeLane]
    rw [materialize_partFiber_eq]
  activeReleases_eq   := fun s1 s2 hR => by
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    have hb := congrArg EngineLaneState.sem hR.2.2.1
    rw [← hb]
    have hoth := BinTrie.rel_toList_eq (f1 := fun e : SpecLaneEntry => specMechanisms.activeRelOf e.state.sem)
      (f2 := fun e : EngineLaneEntry => engineMechanisms.activeRelOf e.state.sem)
      (fun e1 e2 ⟨_, hs⟩ => by rw [← congrArg EngineLaneState.sem hs]; rfl) hR.2.2.2.2.2.2.1
    rw [hoth]; rfl
  partyCount_eq       := fun s1 s2 u l pt hR => by
    have hc := congrArg EngineLaneState.sem (unifiedR_laneState hR l)
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    rw [← hc]
    unfold specMechanisms engineMechanisms
    dsimp only [materializeLane]
    rw [materialize_partFiber_eq]
  blobRead_eq         := fun s1 s2 u l pt d hR => by
    have hc := congrArg EngineLaneState.sem (unifiedR_laneState hR l)
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    rw [← hc, ← hR.2.2.2.2.2.2.2.1]; rfl
  emailRead_eq        := fun s1 s2 p hR => by
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell, hR.2.2.2.2.2.2.2.2]
  ownerHasKey_eq      := fun s1 s2 p k hR => by
    have hb := congrArg EngineLaneState.sem hR.2.2.1
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    rw [← hb]; rfl
  hasSignedIn_eq      := fun s1 s2 p hR => by
    have hb := congrArg EngineLaneState.sem hR.2.2.1
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    rw [← hb]; rfl
  isActiveVerifier_eq := fun s1 s2 bp v hR => by
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell, hR.2.2.2.1, hR.2.2.2.2.2.1]; rfl
  isOptInSigLane_eq   := fun s1 s2 l hR => by
    have hb := congrArg EngineLaneState.sem hR.2.2.1
    simp only [unifiedSpec, unifiedEngine, specShell, engineShell]
    rw [← hb]; rfl

end Waist1.Unified
