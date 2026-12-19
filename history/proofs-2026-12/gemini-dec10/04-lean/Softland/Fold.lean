/-
  Softland/Fold.lean
  Clean-room pure Lean 4 specification of M3 (fold/prefix fold), M5 (auth state),
  M6 (visibility, GrantCut, multi-scope delegation chains), and M7 (K-deep view
  resolution, 3-state overlays, cycle cutting, export inventory, and queries).

  Pure, total, deterministic functions of (FloorConfig, Logs) only — strictly
  independent of external world E, async queues Q, and observations ObsBuf.
-/

import Softland.Types

namespace Softland

/-! ## Materialized State Structures -/

/- @tracks M3 -> [C1, C3, P4, P9, P10, P28, P29, P31, P39] -/

/-- Immutable birth/promotion anchor record for a revision (M6.1, M10). -/
structure RevAnchor where
  stream : StreamId
  seq : Nat
  scope : ScopeId
  committedPub : Bool
  deriving DecidableEq, Repr

structure RevRecord where
  revId : RevId
  originStream : StreamId
  originSeq : Nat
  originScope : ScopeId
  committedPub : Bool
  payload : ArtifactPayload
  directDeps : List RevId
  prov : Provenance
  deriving DecidableEq, Repr

structure ScopeState where
  scopeId : ScopeId
  controlStream : StreamId
  vis : Visibility
  stewards : List HumanId
  adminLoginMethods : Option (List MethodHash)
  readGrants : List (HumanId × ResolvedGrantCut)
  groupMembers : List (HumanId × ResolvedGrantCut)
  quotaPolicy : QuotaPolicy
  promoGov : PromoGov
  extGrantPolicy : ExtGrantPolicy
  fuelBudget : FuelBudget
  enrollPolicy : EnrollPolicy
  deriving DecidableEq, Repr

structure StreamMeta where
  streamId : StreamId
  scopeId : ScopeId
  deriving DecidableEq, Repr

structure ViewMeta where
  viewId : ViewId
  localStream : StreamId
  scopeId : ScopeId
  deriving DecidableEq, Repr

structure ChanMeta where
  chanId : ChanId
  targetScope : ScopeId
  targetStream : StreamId
  deriving DecidableEq, Repr

structure TriageRecord where
  chan : ChanId
  askId : AskId
  boundary : TriageBoundary
  prov : Provenance
  deriving DecidableEq, Repr

structure ApprovalKey where
  chan : ChanId
  propId : PropId
  bundle : List (Sym × RevId)
  deriving DecidableEq, Repr

structure MatState where
  floorPiPure : List PrimId
  floorPiVer : List PrimId
  floorPiIO : List PrimId
  floorBMax : Nat
  floorQCap : Nat
  floorMPay : Nat
  rootIds : BundleIds
  rawWriteLogs : List (StreamId × List WriteEvent)
  -- Folded from Λ_auth
  clock : Tick
  creds : List (HumanId × List CredBind)
  humRecs : List (HumanId × RecoveryAnchor)
  scopeRecs : List (ScopeId × RecoveryAnchor)
  vouched : List (HumanId × List HumanId) -- target -> vouchers
  approvedEnrolls : List HumanId
  sessions : List (SessId × SessionRecord)
  revokedSessions : List SessId
  delegations : List Delegation
  revokedDels : List DelId
  delUses : List (DelId × Nat)
  obstructions : List FloorObstruction
  watches : List WatchSub
  -- Folded from Λ_write
  scopes : List (ScopeId × ScopeState)
  streams : List (StreamId × StreamMeta)
  views : List (ViewId × ViewMeta)
  chans : List (ChanId × ChanMeta)
  revs : List (RevId × RevRecord)
  revAnchors : List (RevId × List RevAnchor)
  authCatalog : List (MethodLabel × AuthDesc)
  triageRecords : List TriageRecord
  -- Folded from Λ_in
  asks : List ((ChanId × AskId) × AskRecord)
  replies : List ((ChanId × AskId) × List ReplyRecord)
  proposals : List ((ChanId × PropId) × PromotionProposal)
  committedProposals : List (ChanId × PropId)
  approvals : List (ApprovalKey × List HumanId)
  checkPasses : List (ApprovalKey × List PredId)
  -- Folded from Λ_esc
  escalations : List EscEvent
  deriving DecidableEq, Repr

/-! ## Pure Deterministic State Fold (`fold : FloorConfig → Logs → MatState`) -/

def initMatState (F : FloorConfig) (rawWrites : List (StreamId × List WriteEvent)) : MatState :=
  let initCreds : List (HumanId × List CredBind) :=
    F.genesisCreds.foldl (fun acc (p, b) =>
      let cur := (assocLookup acc p).getD []
      assocSet acc p (insertUnique b cur)
    ) []
  let initHumRecs : List (HumanId × RecoveryAnchor) :=
    F.genesisHumRecs.foldl (fun acc (p, r) => assocSet acc p r) []
  { floorPiPure := F.piPure
    floorPiVer := F.piVer
    floorPiIO := F.piIO
    floorBMax := F.B_max
    floorQCap := F.Q_cap
    floorMPay := F.M_pay
    rootIds := F.root
    rawWriteLogs := rawWrites
    clock := 0
    creds := initCreds
    humRecs := initHumRecs
    scopeRecs := [(F.root.scp, F.genesisRootRec)]
    vouched := []
    approvedEnrolls := []
    sessions := []
    revokedSessions := []
    delegations := []
    revokedDels := []
    delUses := []
    obstructions := []
    watches := []
    scopes := []
    streams := []
    views := []
    chans := []
    revs := []
    revAnchors := []
    authCatalog := []
    triageRecords := []
    asks := []
    replies := []
    proposals := []
    committedProposals := []
    approvals := []
    checkPasses := []
    escalations := [] }

def applyPolicyUpdate (sc : ScopeState) : PolicyUpdate → ScopeState
  | .setVisibility vis => { sc with vis := vis }
  | .setStewards st => { sc with stewards := st }
  | .setAdminLoginMethods adm => { sc with adminLoginMethods := adm }
  | .setEnrollPolicy pol => { sc with enrollPolicy := pol }
  | .setQuotaDefault q => { sc with quotaPolicy := { sc.quotaPolicy with defaultQuota := q } }
  | .setQuotaOverride p q =>
      { sc with quotaPolicy := { sc.quotaPolicy with overrides := assocSet sc.quotaPolicy.overrides p q } }
  | .setPromoGov gov => { sc with promoGov := gov }
  | .setExtGrantPolicy prims => { sc with extGrantPolicy := prims }
  | .setFuelBudget b => { sc with fuelBudget := b }

def applyAuthEvent (m : MatState) : AuthEvent → MatState
  | .enrollPrincipal p bind recAnchor _ =>
      let cur := (assocLookup m.creds p).getD []
      { m with
        creds := assocSet m.creds p (insertUnique bind cur)
        humRecs := assocSet m.humRecs p recAnchor }
  | .vouchPrincipal voucher target _ =>
      let cur := (assocLookup m.vouched target).getD []
      { m with vouched := assocSet m.vouched target (insertUnique voucher cur) }
  | .approveEnroll _ target _ =>
      { m with approvedEnrolls := insertUnique target m.approvedEnrolls }
  | .bindCred p bind _ =>
      let cur := (assocLookup m.creds p).getD []
      { m with creds := assocSet m.creds p (insertUnique bind cur) }
  | .revokeCred p bind _ =>
      let cur := (assocLookup m.creds p).getD []
      { m with creds := assocSet m.creds p (eraseAll bind cur) }
  | .openSession sess =>
      { m with sessions := assocSet m.sessions sess.sid sess }
  | .revokeSession sid =>
      { m with revokedSessions := insertUnique sid m.revokedSessions }
  | .clockTick =>
      { m with clock := m.clock + 1 }
  | .initScopeRecovery scp anchor =>
      { m with scopeRecs := assocSet m.scopeRecs scp anchor }
  | .rotateScopeRecovery scp newAnchorOpt _ =>
      match newAnchorOpt with
      | some a => { m with scopeRecs := assocSet m.scopeRecs scp a }
      | none => { m with scopeRecs := assocErase m.scopeRecs scp }
  | .grantDelegation del =>
      { m with delegations := m.delegations ++ [del] }
  | .revokeDelegation delId _ =>
      { m with revokedDels := insertUnique delId m.revokedDels }
  | .recordDelUse chain =>
      let uses' := chain.foldl (fun acc d =>
        let n := (assocLookup acc d).getD 0
        assocSet acc d (n + 1)
      ) m.delUses
      { m with delUses := uses' }
  | .recordFloorObstruction obs =>
      { m with obstructions := m.obstructions ++ [obs] }
  | .registerWatch sub =>
      { m with watches := m.watches ++ [sub] }

def applyWriteEvent (s : StreamId) (m : MatState) (ev : WriteEvent) : MatState :=
  match ev.payload with
  | .initBundle scp _ vis vw _ ch stewards promoGov quotaDef fuelBudget enrollOpt =>
      let sc : ScopeState :=
        { scopeId := scp
          controlStream := s
          vis := vis
          stewards := stewards
          adminLoginMethods := none
          readGrants := []
          groupMembers := []
          quotaPolicy := defaultQuotaPolicy quotaDef
          promoGov := promoGov
          extGrantPolicy := defaultExtGrantPolicy
          fuelBudget := fuelBudget
          enrollPolicy := enrollOpt.getD defaultEnrollPolicy }
      { m with
        scopes := assocSet m.scopes scp sc
        streams := assocSet m.streams s { streamId := s, scopeId := scp }
        views := assocSet m.views vw { viewId := vw, localStream := s, scopeId := scp }
        chans := assocSet m.chans ch { chanId := ch, targetScope := scp, targetStream := s } }
  | .initExtraStream scp =>
      { m with streams := assocSet m.streams s { streamId := s, scopeId := scp } }
  | .createView v scp _ =>
      { m with views := assocSet m.views v { viewId := v, localStream := s, scopeId := scp } }
  | .appendFact _ _ => m
  | .attestedExtObs _ _ _ _ => m
  | .publishRev r payload directDeps committedPub _ =>
      match assocLookup m.streams s with
      | none => m
      | some sm =>
          let revRec : RevRecord :=
            { revId := r
              originStream := s
              originSeq := ev.seq
              originScope := sm.scopeId
              committedPub := committedPub
              payload := payload
              directDeps := directDeps
              prov := ev.prov }
          let anch : RevAnchor :=
            { stream := s, seq := ev.seq, scope := sm.scopeId, committedPub := committedPub }
          let curAnchors := (assocLookup m.revAnchors r).getD []
          let revs' :=
            match assocLookup m.revs r with
            | some _ => m.revs
            | none => assocSet m.revs r revRec
          { m with
            revs := revs'
            revAnchors := assocSet m.revAnchors r (curAnchors ++ [anch]) }
  | .reanchorRev r committedPub _ =>
      match assocLookup m.streams s with
      | none => m
      | some sm =>
          let anch : RevAnchor :=
            { stream := s, seq := ev.seq, scope := sm.scopeId, committedPub := committedPub }
          let curAnchors := (assocLookup m.revAnchors r).getD []
          { m with revAnchors := assocSet m.revAnchors r (curAnchors ++ [anch]) }
  | .publishChannel _ _ => m
  | .setLocalBind _ _ => m
  | .addDepEdge _ _ _ => m
  | .removeDepEdge _ _ => m
  | .publishAuthCatalog label desc =>
      if s = m.rootIds.str then
        { m with authCatalog := assocSet m.authCatalog label desc }
      else m
  | .updatePolicy upd =>
      match assocLookup m.streams s with
      | none => m
      | some sm =>
          match assocLookup m.scopes sm.scopeId with
          | none => m
          | some sc =>
              if sc.controlStream = s then
                { m with scopes := assocSet m.scopes sm.scopeId (applyPolicyUpdate sc upd) }
              else m
  | .grantAccess p cut =>
      match assocLookup m.streams s with
      | none => m
      | some sm =>
          match assocLookup m.scopes sm.scopeId with
          | none => m
          | some sc =>
              if sc.controlStream = s then
                let sc' := { sc with readGrants := assocSet sc.readGrants p cut }
                { m with scopes := assocSet m.scopes sm.scopeId sc' }
              else m
  | .revokeAccess p =>
      match assocLookup m.streams s with
      | none => m
      | some sm =>
          match assocLookup m.scopes sm.scopeId with
          | none => m
          | some sc =>
              if sc.controlStream = s then
                let sc' := { sc with readGrants := assocErase sc.readGrants p }
                { m with scopes := assocSet m.scopes sm.scopeId sc' }
              else m
  | .addGroupMember p cut =>
      match assocLookup m.streams s with
      | none => m
      | some sm =>
          match assocLookup m.scopes sm.scopeId with
          | none => m
          | some sc =>
              if sc.controlStream = s then
                let sc' := { sc with groupMembers := assocSet sc.groupMembers p cut }
                { m with scopes := assocSet m.scopes sm.scopeId sc' }
              else m
  | .removeGroupMember p =>
      match assocLookup m.streams s with
      | none => m
      | some sm =>
          match assocLookup m.scopes sm.scopeId with
          | none => m
          | some sc =>
              if sc.controlStream = s then
                let sc' := { sc with groupMembers := assocErase sc.groupMembers p }
                { m with scopes := assocSet m.scopes sm.scopeId sc' }
              else m
  | .recordTriage c askId boundary =>
      { m with triageRecords := m.triageRecords ++ [{ chan := c, askId := askId, boundary := boundary, prov := ev.prov }] }

def applyChanEvent (c : ChanId) (m : MatState) : ChanEvent → MatState
  | .submitAsk ask =>
      { m with asks := assocSet m.asks (c, ask.askId) ask }
  | .clarifyAsk askId newReq extraPayload _ =>
      match assocLookup m.asks (c, askId) with
      | none => m
      | some ask =>
          let ask' := { ask with req := newReq, payload := .pair ask.payload extraPayload }
          { m with asks := assocSet m.asks (c, askId) ask' }
  | .replyAsk reply =>
      let m1 :=
        match assocLookup m.asks (c, reply.askId) with
        | none => m
        | some ask =>
            { m with asks := assocSet m.asks (c, reply.askId) { ask with status := .triaged } }
      let cur := (assocLookup m1.replies (c, reply.askId)).getD []
      { m1 with replies := assocSet m1.replies (c, reply.askId) (cur ++ [reply]) }
  | .proposePromotion prop =>
      { m with proposals := assocSet m.proposals (c, prop.propId) prop }
  | .approvePromotion propId bundle approver _ =>
      let key : ApprovalKey := { chan := c, propId := propId, bundle := bundle }
      let cur := (assocLookup m.approvals key).getD []
      { m with approvals := assocSet m.approvals key (insertUnique approver cur) }
  | .recordCheckPass propId bundle pred _ =>
      let key : ApprovalKey := { chan := c, propId := propId, bundle := bundle }
      let cur := (assocLookup m.checkPasses key).getD []
      { m with checkPasses := assocSet m.checkPasses key (insertUnique pred cur) }
  | .commitPromotion propId _ _ =>
      { m with committedProposals := insertUnique (c, propId) m.committedProposals }

/-- Pure deterministic fold of `(FloorConfig, Logs)` into `MatState` (`C1`, `M3`). -/
def fold (F : FloorConfig) (logs : Logs) : MatState :=
  let m0 := initMatState F logs.writeLogs
  let m1 := logs.authLog.foldl applyAuthEvent m0
  let m2 := logs.writeLogs.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) m1
  let m3 := logs.inLogs.foldl (fun acc (c, evs) => evs.foldl (applyChanEvent c) acc) m2
  { m3 with escalations := logs.escLog }

/-! ## Basic Materialized Lookups -/

def MatState.piAll (m : MatState) : List PrimId :=
  m.floorPiPure ++ m.floorPiVer ++ m.floorPiIO

def scopeExists (m : MatState) (scp : ScopeId) : Bool :=
  (assocLookup m.scopes scp).isSome

def streamExists (m : MatState) (s : StreamId) : Bool :=
  (assocLookup m.streams s).isSome

def viewExists (m : MatState) (v : ViewId) : Bool :=
  (assocLookup m.views v).isSome

def chanExists (m : MatState) (c : ChanId) : Bool :=
  (assocLookup m.chans c).isSome

def revExists (m : MatState) (r : RevId) : Bool :=
  (assocLookup m.revs r).isSome

def isEnrolled (m : MatState) (p : HumanId) : Bool :=
  (assocLookup m.creds p).isSome

def isSteward (m : MatState) (scp : ScopeId) (p : HumanId) : Bool :=
  match assocLookup m.scopes scp with
  | none => false
  | some sc => memB p sc.stewards

def scopeVis (m : MatState) (scp : ScopeId) : Option Visibility :=
  (assocLookup m.scopes scp).map ScopeState.vis

def streamScope (m : MatState) (s : StreamId) : Option ScopeId :=
  (assocLookup m.streams s).map StreamMeta.scopeId

def scopeControlStream (m : MatState) (scp : ScopeId) : Option StreamId :=
  (assocLookup m.scopes scp).map ScopeState.controlStream

def streamLen (m : MatState) (s : StreamId) : Nat :=
  ((assocLookup m.rawWriteLogs s).getD []).length

def lookupDel (m : MatState) (delId : DelId) : Option Delegation :=
  m.delegations.find? (fun d => decide (d.delId = delId))

def lookupDelUses (m : MatState) (delId : DelId) : Nat :=
  (assocLookup m.delUses delId).getD 0

def allViewIds (m : MatState) : List ViewId :=
  assocKeys m.views

def allScopeIds (m : MatState) : List ScopeId :=
  assocKeys m.scopes

def allStreamIds (m : MatState) : List StreamId :=
  assocKeys m.streams

def allChanIds (m : MatState) : List ChanId :=
  assocKeys m.chans

def allStewardCaps : CapSet :=
  [ .readData, .writeData, .emitAsk, .invokeExternalIO,
    .declassify, .delegateAuthority, .managePolicy, .triageReply, .clarifyAsk ]

/-! ## M6 · Visibility, Uniform `GrantCut`, & Multi-Scope Delegation Chains -/

/- @tracks M6 -> [P2, P16, P17, P23, P24, P32, P35, P40, P41, P42] -/

def canReadVis (m : MatState) (p : HumanId) : Visibility → Bool
  | .priv q => decide (p = q)
  | .bilateral p1 p2 => decide (p = p1) || decide (p = p2)
  | .group g =>
      match assocLookup m.scopes g with
      | none => false
      | some sg => memB p sg.stewards || (assocLookup sg.groupMembers p).isSome
  | .pub => true

/-- Coarse scope-level read check (any active visibility or grant on `scp`). -/
def canReadScopeHuman (m : MatState) (p : HumanId) (scp : ScopeId) : Bool :=
  match assocLookup m.scopes scp with
  | none => false
  | some sc =>
      memB p sc.stewards || canReadVis m p sc.vis || (assocLookup sc.readGrants p).isSome

/-- Unified cut-time human fact read check enforcing `GrantCut` (`k_since`) & `bilateral` (M6.2). -/
def canReadFactHuman (m : MatState) (p : HumanId) (s : StreamId) (seq : Nat) : Bool :=
  match assocLookup m.streams s with
  | none => false
  | some sm =>
      match assocLookup m.scopes sm.scopeId with
      | none => false
      | some sc =>
          if memB p sc.stewards then true
          else
            let byVis : Bool :=
              match sc.vis with
              | .pub => true
              | .priv q => decide (p = q)
              | .bilateral p1 p2 => decide (p = p1) || decide (p = p2)
              | .group g =>
                  match assocLookup m.scopes g with
                  | none => false
                  | some sg =>
                      if memB p sg.stewards then true
                      else
                        match assocLookup sg.groupMembers p with
                        | some rc => decide (seq ≥ cutForStream rc s)
                        | none => false
            let byGrant : Bool :=
              match assocLookup sc.readGrants p with
              | some rc => decide (seq ≥ cutForStream rc s)
              | none => false
            byVis || byGrant

/-- Live human authority on scope `scp` in `m` (M6.3). -/
def humanRights (m : MatState) (p : HumanId) (scp : ScopeId) : CapSet :=
  match assocLookup m.scopes scp with
  | none => []
  | some sc =>
      if memB p sc.stewards then
        allStewardCaps
      else
        let readCap := if canReadScopeHuman m p scp then [Cap.readData] else []
        let askCaps := if isEnrolled m p then [Cap.emitAsk, Cap.clarifyAsk] else []
        readCap ++ askCaps

def lookupScopeCaps (cm : ScopeCapMap) (scp : ScopeId) : CapSet :=
  (assocLookup cm scp).getD []

def intersectHumanRights (m : MatState) (root : HumanId) (cm : ScopeCapMap) : ScopeCapMap :=
  cm.map (fun (scp, caps) => (scp, interList caps (humanRights m root scp)))

def intersectScopeMaps (par child : ScopeCapMap) : ScopeCapMap :=
  child.map (fun (scp, caps) => (scp, interList caps (lookupScopeCaps par scp)))

/-- Structurally terminating multi-scope delegation chain validator (M6.3). -/
def validChainAux : Nat → MatState → Tick → AgentId → DelId →
    Option (HumanId × ScopeCapMap × List DelId)
  | 0, _, _, _, _ => none
  | fuel + 1, m, τ, caller, delId =>
      match lookupDel m delId with
      | none => none
      | some d =>
          let okGrantee := decide (d.grantee = caller)
          let okNotRevoked := !(memB d.delId m.revokedDels)
          let okExpiry :=
            match d.expiresAt with
            | none => true
            | some tExp => decide (τ < tExp)
          let okUses :=
            match d.life with
            | .standing => true
            | .bounded limit => decide (lookupDelUses m d.delId < limit)
          if !(okGrantee && okNotRevoked && okExpiry && okUses) then
            none
          else
            match d.parent, d.grantor with
            | none, .hum root =>
                if isEnrolled m root then
                  some (root, intersectHumanRights m root d.caps, [d.delId])
                else none
            | some parId, .agt parAgent parDelId =>
                if parId ≠ parDelId then none
                else
                  match lookupDel m parId, validChainAux fuel m τ parAgent parId with
                  | some parRec, some (root, parEff, parChain) =>
                      let okAcyclic := !(memB d.delId parChain)
                      let okClamp :=
                        match parRec.expiresAt, d.expiresAt with
                        | none, _ => true
                        | some tp, some tc => decide (tc ≤ tp)
                        | some _, none => false
                      let okSubCaps :=
                        d.caps.all (fun (scp, childCaps) =>
                          let pCaps := lookupScopeCaps parEff scp
                          memB Cap.delegateAuthority pCaps && subsetB childCaps pCaps)
                      if okAcyclic && okClamp && okSubCaps then
                        some (root, intersectScopeMaps parEff d.caps, parChain ++ [d.delId])
                      else none
                  | _, _ => none
            | _, _ => none

def validChain (m : MatState) (τ : Tick) (caller : AgentId) (delId : DelId) :
    Option (HumanId × ScopeCapMap × List DelId) :=
  validChainAux m.delegations.length m τ caller delId

def actorRights (m : MatState) (τ : Tick) (actor : Actor) (scp : ScopeId) : CapSet :=
  match actor with
  | .hum p => humanRights m p scp
  | .agt a delId =>
      match validChain m τ a delId with
      | none => []
      | some (_, effR, _) => lookupScopeCaps effR scp

def actorHasCap (m : MatState) (τ : Tick) (actor : Actor) (scp : ScopeId) (cap : Cap) : Bool :=
  memB cap (actorRights m τ actor scp)

def actorRoot (m : MatState) (τ : Tick) (actor : Actor) : Option HumanId :=
  match actor with
  | .hum p => if isEnrolled m p then some p else none
  | .agt a delId => (validChain m τ a delId).map (fun (root, _, _) => root)

def canReadScopeActor (m : MatState) (τ : Tick) (actor : Actor) (scp : ScopeId) : Bool :=
  match actor with
  | .hum p => canReadScopeHuman m p scp
  | .agt a delId =>
      match validChain m τ a delId with
      | none => false
      | some (root, effR, _) =>
          memB Cap.readData (lookupScopeCaps effR scp) && canReadScopeHuman m root scp

/-- Unified non-ambient fact read check across human and agent actors (M6.2, P24, P41). -/
def canReadFact (m : MatState) (τ : Tick) (actor : Actor) (s : StreamId) (seq : Nat) : Bool :=
  match actor with
  | .hum p => canReadFactHuman m p s seq
  | .agt a delId =>
      match streamScope m s, validChain m τ a delId with
      | some scp, some (root, effR, _) =>
          memB Cap.readData (lookupScopeCaps effR scp) && canReadFactHuman m root s seq
      | _, _ => false

/-- Check whether every delegation link in `chain` carries `cap` on `scp` in its raw
    delegation record (used for immutable `committedPub` reads after `UpdatePolicy` narrowing). -/
def chainRawHasCap (m : MatState) (chain : List DelId) (scp : ScopeId) (cap : Cap) : Bool :=
  !(chain.isEmpty) &&
  chain.all (fun did =>
    match lookupDel m did with
    | some d => memB cap (lookupScopeCaps d.caps scp)
    | none => false)

/-- Unified revision read check honoring immutable `committedPub` birth anchors (M6.1-6.2, O7, O10).
    Agents remain non-ambient: a write-only / zero-`readData` agent cannot read `committedPub`
    revisions, while any valid agent holding active `Cap.readData` (or an explicit `a.scope`
    `Cap.readData` chain unaffected by post-commit `UpdatePolicy` narrowing) retains access. -/
def canReadRev (m : MatState) (τ : Tick) (actor : Actor) (r : RevId) : Bool :=
  match assocLookup m.revAnchors r with
  | none => false
  | some anchors =>
      anchors.any (fun a =>
        if a.committedPub then
          match actor with
          | .hum _ => true
          | .agt ag delId =>
              match validChain m τ ag delId with
              | some (_, effR, chain) =>
                  effR.any (fun (_, cs) => memB Cap.readData cs) ||
                  chainRawHasCap m chain a.scope Cap.readData
              | none => false
        else
          canReadFact m τ actor a.stream a.seq)

def canWriteStream (m : MatState) (τ : Tick) (actor : Actor) (s : StreamId) : Bool :=
  match streamScope m s with
  | none => false
  | some scp => actorHasCap m τ actor scp Cap.writeData

def isAncestorDelAux : Nat → MatState → DelId → Actor → Bool
  | 0, _, _, _ => false
  | fuel + 1, m, curId, actor =>
      match lookupDel m curId with
      | none => false
      | some d =>
          if d.grantor = actor then true
          else
            match d.parent with
            | none => false
            | some parId => isAncestorDelAux fuel m parId actor

/-- Authorized `RevokeDelegation` check (M6.3, H12). -/
def canRevokeDelegation (m : MatState) (τ : Tick) (actor : Actor) (targetDelId : DelId) : Bool :=
  match lookupDel m targetDelId with
  | none => false
  | some d =>
      let actorValid : Bool :=
        match actor with
        | .hum p => isEnrolled m p
        | .agt ag delId => (validChain m τ ag delId).isSome
      if !actorValid then false
      else
        let isAnc := isAncestorDelAux m.delegations.length m targetDelId actor
        let isScopeSteward := d.caps.any (fun (scp, _) => actorHasCap m τ actor scp Cap.managePolicy)
        isAnc || isScopeSteward

/-- Admitted principal check under root `EnrollPolicy` (M4.#5, M5, P20, H5).
    Under `.stewardApproved`, peer vouches are strictly ignored. -/
def isAdmittedPrincipal (m : MatState) (p : HumanId) : Bool :=
  match assocLookup m.scopes m.rootIds.scp with
  | none => false
  | some rootSc =>
      if memB p rootSc.stewards then true
      else
        match rootSc.enrollPolicy.mode with
        | .openEnroll => isEnrolled m p
        | .vouchedInvite =>
            !((assocLookup m.vouched p).getD []).isEmpty || memB p m.approvedEnrolls
        | .stewardApproved =>
            memB p m.approvedEnrolls

/-- Per-sender effective ask quota clamped beneath `F.Q_cap` (M4.#6, M9.2, P20, P30). -/
def effectiveQuota (m : MatState) (scp : ScopeId) (p : HumanId) : Nat :=
  match assocLookup m.scopes scp with
  | none => 0
  | some sc =>
      let rawQ :=
        match assocLookup sc.quotaPolicy.overrides p with
        | some q => q
        | none =>
            match assocLookup m.scopes m.rootIds.scp with
            | some rootSc =>
                if memB p sc.stewards || isAdmittedPrincipal m p then
                  sc.quotaPolicy.defaultQuota
                else
                  rootSc.enrollPolicy.untrustedQuota
            | none => sc.quotaPolicy.defaultQuota
      min rawQ m.floorQCap

/-- Count of open asks on channel `c` submitted/forwarded by `sender` (`ask.prov.root = .human sender`).
    Charging the sender/forwarder (not `orig.requester`) prevents cross-sender quota starvation. -/
def openAskCount (m : MatState) (c : ChanId) (sender : HumanId) : Nat :=
  (m.asks.filter (fun ((c', _), ask) =>
    decide (c' = c) && decide (ask.prov.root = .human sender) && decide (ask.status = .openAsk))).length

/-- Ask confidentiality gate (M9.2, H5). -/
def canReadAsk (m : MatState) (τ : Tick) (actor : Actor) (c : ChanId) (ask : AskRecord) : Bool :=
  match assocLookup m.chans c with
  | none => false
  | some cm =>
      let isRequesterSide : Bool :=
        match actor with
        | .hum p => decide (p = ask.requester)
        | .agt a delId =>
            match validChain m τ a delId with
            | some (root, effR, _) =>
                decide (root = ask.requester) && memB Cap.readData (lookupScopeCaps effR cm.targetScope)
            | none => false
      let isTargetTriage : Bool :=
        match actor with
        | .hum p => isSteward m cm.targetScope p
        | .agt _ _ => actorHasCap m τ actor cm.targetScope Cap.triageReply
      let byVis : Bool :=
        match ask.vis with
        | .priv q =>
            match actor with
            | .hum p => decide (p = q)
            | .agt a delId =>
                match validChain m τ a delId with
                | some (root, effR, _) => decide (root = q) && memB Cap.readData (lookupScopeCaps effR cm.targetScope)
                | none => false
        | .bilateral p1 p2 =>
            match actor with
            | .hum p => decide (p = p1) || decide (p = p2)
            | .agt a delId =>
                match validChain m τ a delId with
                | some (root, effR, _) =>
                    (decide (root = p1) || decide (root = p2)) && memB Cap.readData (lookupScopeCaps effR cm.targetScope)
                | none => false
        | .group g =>
            match actor with
            | .hum p => canReadVis m p (.group g)
            | .agt a delId =>
                match validChain m τ a delId with
                | some (root, effR, _) =>
                    canReadVis m root (.group g) && memB Cap.readData (lookupScopeCaps effR g)
                | none => false
        | .pub =>
            match actor with
            | .hum _ => true
            | .agt a delId =>
                match validChain m τ a delId with
                | some (_, effR, _) => memB Cap.readData (lookupScopeCaps effR cm.targetScope)
                | none => false
      isRequesterSide || isTargetTriage || byVis

/-! ## M7 · Filtered Prefix Fold, Arbitrary K-Deep `resolveView`, Inventory, & Queries -/

/- @tracks M7 -> [C1, C3, P3, P5, P6, P11, P12, P13, P14, P15, P17, P24, P25] -/

structure StreamPrefixState where
  facts : List (FactKey × (Nat × Val))
  localBind : List (Sym × LocalBind)
  viewEdges : List (ViewId × List (ViewId × EdgeBind))
  pubChans : List (ChanName × Nat)
  deriving DecidableEq, Repr

def emptyStreamPrefixState : StreamPrefixState :=
  { facts := [], localBind := [], viewEdges := [], pubChans := [] }

def applyPrefixWrite (st : StreamPrefixState) (ev : WriteEvent) : StreamPrefixState :=
  match ev.payload with
  | .initBundle _ _ _ vw initEdges _ _ _ _ _ _ =>
      { st with viewEdges := assocSet st.viewEdges vw initEdges }
  | .createView v _ edges =>
      { st with viewEdges := assocSet st.viewEdges v edges }
  | .appendFact k v =>
      { st with facts := assocSet st.facts k (ev.seq, v) }
  | .attestedExtObs _ _ obs factKey =>
      { st with facts := assocSet st.facts factKey (ev.seq, obs) }
  | .publishRev r _ _ _ bindSym =>
      match bindSym with
      | some sym => { st with localBind := assocSet st.localBind sym (.override r) }
      | none => st
  | .reanchorRev r _ bindSym =>
      match bindSym with
      | some sym => { st with localBind := assocSet st.localBind sym (.override r) }
      | none => st
  | .publishChannel ch cursor =>
      { st with pubChans := assocSet st.pubChans ch cursor }
  | .setLocalBind sym bind =>
      { st with localBind := assocSet st.localBind sym bind }
  | .addDepEdge v target bind =>
      let cur := (assocLookup st.viewEdges v).getD []
      let cleaned := cur.filter (fun (u, _) => !(decide (u = target)))
      { st with viewEdges := assocSet st.viewEdges v (cleaned ++ [(target, bind)]) }
  | .removeDepEdge v target =>
      let cur := (assocLookup st.viewEdges v).getD []
      let cleaned := cur.filter (fun (u, _) => !(decide (u = target)))
      { st with viewEdges := assocSet st.viewEdges v cleaned }
  | _ => st

/-- Filtered immutable prefix fold over a single stream (M3, M7.1). -/
def foldStreamPrefix (rawWrites : List (StreamId × List WriteEvent))
    (s : StreamId) (kOpt : Option Nat) (visPred : Nat → Bool) : StreamPrefixState :=
  let evs := (assocLookup rawWrites s).getD []
  let pref := match kOpt with | none => evs | some k => evs.take k
  let filtered := pref.filter (fun e => visPred e.seq)
  filtered.foldl applyPrefixWrite emptyStreamPrefixState

/-- Algebraic Lemma (M3 Prefix Immutability): appends past `k` never alter `foldStreamPrefix`. -/
theorem foldStreamPrefix_append_of_le
    (rawWrites rawWrites' : List (StreamId × List WriteEvent))
    (s : StreamId) (k : Nat) (visPred : Nat → Bool)
    (evs suf : List WriteEvent)
    (h1 : assocLookup rawWrites s = some evs)
    (h2 : assocLookup rawWrites' s = some (evs ++ suf))
    (hk : k ≤ evs.length) :
    foldStreamPrefix rawWrites' s (some k) visPred =
    foldStreamPrefix rawWrites s (some k) visPred := by
  simp [foldStreamPrefix, h1, h2, List.take_append_of_le_length hk]

def latestVisibleFact (m : MatState) (τ : Tick) (actor : Actor) (s : StreamId) (k : FactKey) :
    Option (Nat × Val) :=
  let pf := foldStreamPrefix m.rawWriteLogs s none (fun seq => canReadFact m τ actor s seq)
  assocLookup pf.facts k

def lookupPubChan (m : MatState) (τ : Tick) (actor : Actor) (u : ViewId) (ch : ChanName) :
    Option Nat :=
  match assocLookup m.views u with
  | none => none
  | some vm =>
      let pf := foldStreamPrefix m.rawWriteLogs vm.localStream none
                  (fun seq => canReadFact m τ actor vm.localStream seq)
      assocLookup pf.pubChans ch

/-- Helper structurally recursive on `edges` so `resolveViewAux` compiles to pure
    structural `Nat.rec` (no `WellFounded.fix`), enabling kernel `rfl` and clean induction. -/
def walkResolveEdges (stepFn : ViewId → EdgeBind → ResolveResult)
    (v : ViewId) (visited' : List ViewId) :
    List (ViewId × EdgeBind) → List ResolveDiag → ResolveResult
  | [], diags => .notFound diags
  | (u, bind) :: rest, diags =>
      if memB u visited' then
        walkResolveEdges stepFn v visited' rest (diags ++ [.cycleCut v u])
      else
        match stepFn u bind with
        | .found r ds => .found r (diags ++ ds)
        | .unauthorized => walkResolveEdges stepFn v visited' rest (diags ++ [.unauthEdge u])
        | .notFound ds => walkResolveEdges stepFn v visited' rest (diags ++ ds)

/-- Total terminating view resolution with 3-state overlay, cycle cutting, & `unauthEdge` skipping (M7.2). -/
def resolveViewAux : Nat → MatState → Tick → Actor → ViewId → Sym →
    Option Nat → List ViewId → ResolveResult
  | 0, _, _, _, _, _, _, _ => .notFound []
  | fuel + 1, m, τ, actor, v, sym, kOpt, visited =>
      match assocLookup m.views v with
      | none => .notFound []
      | some vm =>
          if !(canReadScopeActor m τ actor vm.scopeId) then
            .unauthorized
          else
            let pf := foldStreamPrefix m.rawWriteLogs vm.localStream kOpt
                        (fun seq => canReadFact m τ actor vm.localStream seq)
            let localState := (assocLookup pf.localBind sym).getD .inherit
            match localState with
            | .override r =>
                if canReadRev m τ actor r then .found r [] else .notFound []
            | .suppress =>
                .notFound []
            | .inherit =>
                let edges := (assocLookup pf.viewEdges v).getD []
                let visited' := v :: visited
                walkResolveEdges (fun u bind =>
                  let upPref : Option Nat :=
                    match bind with
                    | .pin k => some k
                    | .track ch => lookupPubChan m τ actor u ch
                  resolveViewAux fuel m τ actor u sym upPref visited'
                ) v visited' edges []

def resolveView (m : MatState) (τ : Tick) (actor : Actor) (v : ViewId) (sym : Sym)
    (kOpt : Option Nat := none) : ResolveResult :=
  resolveViewAux m.views.length m τ actor v sym kOpt []

/-- Cycle & unauthorized-edge diagnostic scan from view `v` for `exportInventory` (M7.3, H10). -/
def scanViewDiagsAux : Nat → MatState → Tick → Actor → ViewId →
    Option Nat → List ViewId → List ResolveDiag
  | 0, _, _, _, _, _, _ => []
  | fuel + 1, m, τ, actor, v, kOpt, visited =>
      match assocLookup m.views v with
      | none => []
      | some vm =>
          if !(canReadScopeActor m τ actor vm.scopeId) then
            [.unauthEdge v]
          else
            let pf := foldStreamPrefix m.rawWriteLogs vm.localStream kOpt
                        (fun seq => canReadFact m τ actor vm.localStream seq)
            let edges := (assocLookup pf.viewEdges v).getD []
            let visited' := v :: visited
            edges.foldl (fun acc (u, bind) =>
              if memB u visited' then
                acc ++ [.cycleCut v u]
              else
                match assocLookup m.views u with
                | none => acc
                | some uvm =>
                    if !(canReadScopeActor m τ actor uvm.scopeId) then
                      acc ++ [.unauthEdge u]
                    else
                      let upPref :=
                        match bind with
                        | .pin k => some k
                        | .track ch => lookupPubChan m τ actor u ch
                      acc ++ scanViewDiagsAux fuel m τ actor u upPref visited'
            ) []

def collectVisibleSymsAux : Nat → MatState → Tick → Actor → ViewId →
    Option Nat → List ViewId → List Sym
  | 0, _, _, _, _, _, _ => []
  | fuel + 1, m, τ, actor, v, kOpt, visited =>
      match assocLookup m.views v with
      | none => []
      | some vm =>
          if !(canReadScopeActor m τ actor vm.scopeId) then []
          else
            let pf := foldStreamPrefix m.rawWriteLogs vm.localStream kOpt
                        (fun seq => canReadFact m τ actor vm.localStream seq)
            let localSyms := assocKeys pf.localBind
            let edges := (assocLookup pf.viewEdges v).getD []
            let visited' := v :: visited
            edges.foldl (fun acc (u, bind) =>
              if memB u visited' then acc
              else
                let upPref :=
                  match bind with
                  | .pin k => some k
                  | .track ch => lookupPubChan m τ actor u ch
                unionUnique acc (collectVisibleSymsAux fuel m τ actor u upPref visited')
            ) (dedupList localSyms)

/-- Deterministic, permission-filtered self-knowledge export inventory (M7.3, P25). -/
def exportInventory (m : MatState) (τ : Tick) (actor : Actor) (v : ViewId) :
    Option ExportInventory :=
  match assocLookup m.views v with
  | none => none
  | some vm =>
      if !(canReadScopeActor m τ actor vm.scopeId) then none
      else
        let syms := collectVisibleSymsAux m.views.length m τ actor v none []
        let entries := syms.filterMap (fun sym =>
          match resolveView m τ actor v sym none with
          | .found r _ => some { sym := sym, revId := r }
          | _ => none)
        let diags := dedupList (scanViewDiagsAux m.views.length m τ actor v none [])
        some { entries := entries, floorPrims := m.piAll, diags := diags }

/-- Floor-filtered candidate facts for any derived query over `streams` (M7.4, O4, O10). -/
def visibleFactsForQuery (m : MatState) (τ : Tick) (actor : Actor) (streams : List StreamId) :
    List (StreamId × FactKey × Val) :=
  streams.foldl (fun acc s =>
    let pf := foldStreamPrefix m.rawWriteLogs s none (fun seq => canReadFact m τ actor s seq)
    acc ++ pf.facts.map (fun (k, (_, v)) => (s, k, v))
  ) []

def evalQueryProj (proj : QueryProj) (facts : List (StreamId × FactKey × Val)) : Val :=
  match proj with
  | .allVals =>
      facts.foldr (fun (_, _, v) acc => .pair v acc) (.nat 0)
  | .countFacts =>
      .nat facts.length
  | .firstByKey k =>
      match facts.find? (fun (_, k', _) => decide (k' = k)) with
      | some (_, _, v) => v
      | none => .nat 0
  | .applyPure fn keys =>
      let vals := keys.map (fun k =>
        match facts.find? (fun (_, k', _) => decide (k' = k)) with
        | some (_, _, v) => v
        | none => .nat 0)
      evalPureFn fn vals

/-- Access-isolated derived query evaluator (M7.4). -/
def evalQuery (m : MatState) (τ : Tick) (actor : Actor) (q : QueryDef) : Val :=
  evalQueryProj q.proj (visibleFactsForQuery m τ actor q.targetStreams)

/-- Jointly-readable published channel lookup for triage resolution (M9.4, P31). -/
def lookupPubChanJoint (m : MatState) (τ : Tick) (a1 a2 : Actor) (u : ViewId) (ch : ChanName) :
    Option Nat :=
  match assocLookup m.views u with
  | none => none
  | some vm =>
      if !(canReadScopeActor m τ a1 vm.scopeId && canReadScopeActor m τ a2 vm.scopeId) then none
      else
        let pf := foldStreamPrefix m.rawWriteLogs vm.localStream none
                    (fun seq => canReadFact m τ a1 vm.localStream seq &&
                                canReadFact m τ a2 vm.localStream seq)
        assocLookup pf.pubChans ch

/-- Jointly-readable view resolution traversing ONLY views/facts/revisions readable
    by BOTH `a1` (triager) and `a2` (requester) at every hop (closing dual-walk probing). -/
def resolveViewJointAux : Nat → MatState → Tick → Actor → Actor → ViewId → Sym →
    Option Nat → List ViewId → ResolveResult
  | 0, _, _, _, _, _, _, _, _ => .notFound []
  | fuel + 1, m, τ, a1, a2, v, sym, kOpt, visited =>
      match assocLookup m.views v with
      | none => .notFound []
      | some vm =>
          if !(canReadScopeActor m τ a1 vm.scopeId && canReadScopeActor m τ a2 vm.scopeId) then
            .unauthorized
          else
            let pf := foldStreamPrefix m.rawWriteLogs vm.localStream kOpt
                        (fun seq => canReadFact m τ a1 vm.localStream seq &&
                                    canReadFact m τ a2 vm.localStream seq)
            let localState := (assocLookup pf.localBind sym).getD .inherit
            match localState with
            | .override r =>
                if revExists m r && canReadRev m τ a1 r && canReadRev m τ a2 r then
                  .found r []
                else .notFound []
            | .suppress =>
                .notFound []
            | .inherit =>
                let edges := (assocLookup pf.viewEdges v).getD []
                let visited' := v :: visited
                walkResolveEdges (fun u bind =>
                  let upPref : Option Nat :=
                    match bind with
                    | .pin k => some k
                    | .track ch => lookupPubChanJoint m τ a1 a2 u ch
                  resolveViewJointAux fuel m τ a1 a2 u sym upPref visited'
                ) v visited' edges []

def resolveViewJoint (m : MatState) (τ : Tick) (a1 a2 : Actor) (v : ViewId) (sym : Sym)
    (kOpt : Option Nat := none) : ResolveResult :=
  resolveViewJointAux m.views.length m τ a1 a2 v sym kOpt []

/-- Floor pointer readability checks for 3-boundary triage (M9.4, P31). -/
def canReadPtrActor (m : MatState) (τ : Tick) (actor : Actor) : ExportPtr → Bool
  | .revPtr r => revExists m r && canReadRev m τ actor r
  | .viewSymPtr v sym =>
      match resolveView m τ actor v sym none with
      | .found _ _ => true
      | _ => false
  | .factPtr s k =>
      (latestVisibleFact m τ actor s k).isSome

def canReadPtr (m : MatState) (τ : Tick) (requester : HumanId) (ptr : ExportPtr) : Bool :=
  canReadPtrActor m τ (.hum requester) ptr

/-- Jointly-readable triage pointer check enforcing shared-readable traversal on `.viewSymPtr`
    and dual readability on `.revPtr` and `.factPtr` (closing private-slot existence probing). -/
def canReadPtrJoint (m : MatState) (τ : Tick) (triager : Actor) (requester : HumanId) :
    ExportPtr → Bool
  | .revPtr r => revExists m r && canReadRev m τ (.hum requester) r && canReadRev m τ triager r
  | .viewSymPtr v sym =>
      match resolveViewJoint m τ triager (.hum requester) v sym none with
      | .found _ _ => true
      | _ => false
  | .factPtr s k =>
      (latestVisibleFact m τ (.hum requester) s k).isSome &&
      (latestVisibleFact m τ triager s k).isSome

def canReadWatchRefActor (m : MatState) (τ : Tick) (actor : Actor) (wr : WatchRef) : Bool :=
  match streamScope m wr.stream with
  | none => false
  | some scp => canReadScopeActor m τ actor scp

def canReadWatchRef (m : MatState) (requester : HumanId) (wr : WatchRef) : Bool :=
  match streamScope m wr.stream with
  | none => false
  | some scp => canReadScopeHuman m requester scp

end Softland
