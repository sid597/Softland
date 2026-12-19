/-
  Softland/Exec.lean
  Clean-room pure Lean 4 specification of:
  - M8: Adversarial capability-scoped Prog execution, 7-dim CapHandle,
        principal-preserving visLeq, per-register scope taint + Declassify,
        and gated External I/O seam
  - M9: Decidable 3-boundary triage & validEscalation Floor gates
  - M10: Content-addressed, read-checked (canReadBundle), UpdatePolicy-safe
         (depsClosedForTarget) promotion algebra
-/

import Softland.Fold

namespace Softland

/-! ## M8 · Adversarial Capability-Scoped `Prog` Semantics -/

/- @tracks M8 -> [C1, P3, P4, P17, P21, P22, P37, P38, P39] -/

/-- Exact principal-preserving visibility order (03 M8.2): blocks hostile `Prog`
    from widening `bilateral(u_i, target)` to `pub` or `bilateral(u_i, attacker)`. -/
def visLeq (v1 v2 : Visibility) : Bool :=
  if v1 = v2 then true
  else
    match v1, v2 with
    | _, .pub => true
    | .priv p, .bilateral p1 p2 => decide (p = p1) || decide (p = p2)
    | _, _ => false

/-- Pre-invocation 7-dimension capability attenuation check (M8.1). -/
def checkCapHandle (F : FloorConfig) (m : MatState) (τ : Tick) (actor : Actor)
    (h : CapHandle) : Bool :=
  let okReads := h.readSlices.all (fun (s, _) =>
    match streamScope m s with
    | none => false
    | some scp => canReadScopeActor m τ actor scp)
  let okWrites := h.writeTargets.all (fun (s, _) =>
    canWriteStream m τ actor s)
  let okAsks := h.askChans.all (fun (c, _) =>
    match assocLookup m.chans c with
    | none => false
    | some cm => actorHasCap m τ actor cm.targetScope Cap.emitAsk)
  let okExtIO := h.extIO.all (fun (π, obsS) =>
    match streamScope m obsS with
    | none => false
    | some scp =>
        match assocLookup m.scopes scp with
        | none => false
        | some sc =>
            memB π F.piIO &&
            memB π sc.extGrantPolicy &&
            canWriteStream m τ actor obsS &&
            actorHasCap m τ actor scp Cap.invokeExternalIO)
  let okDeclassify := h.declassify.all (fun (scp, _) =>
    actorHasCap m τ actor scp Cap.declassify)
  let okDelegate :=
    match h.delegateCaps with
    | none => true
    | some capCeil =>
        capCeil.all (fun (scp, caps) =>
          actorHasCap m τ actor scp Cap.delegateAuthority &&
          subsetB caps (actorRights m τ actor scp))
  let okManage := h.managePolicy.all (fun scp =>
    actorHasCap m τ actor scp Cap.managePolicy)
  okReads && okWrites && okAsks && okExtIO && okDeclassify && okDelegate && okManage

inductive StagedEffect where
  | stageWriteFact (s : StreamId) (k : FactKey) (v : Val)
  | stageSubmitAsk (c : ChanId) (req : TaskReq) (vis : Visibility) (payload : Val)
  | stageExtObs (obsStream : StreamId) (π : PrimId) (arg : Val) (obs : Val) (factKey : FactKey)
  | stageMintDelegate (grantee : AgentId) (caps : ScopeCapMap) (life : DelegationLife) (tExp : Option Tick)
  | stageUpdatePolicy (scp : ScopeId) (upd : PolicyUpdate)
  | stageGrantAccess (scp : ScopeId) (p : HumanId) (kSince : GrantCut)
  deriving DecidableEq, Repr

structure ExecState where
  regs : List (Reg × TVal)
  staged : List StagedEffect
  deriving DecidableEq, Repr

def initExecState : ExecState := { regs := [], staged := [] }

def stagedAsksToChan (staged : List StagedEffect) (c : ChanId) : Nat :=
  (staged.filter (fun eff =>
    match eff with
    | .stageSubmitAsk c' _ _ _ => decide (c' = c)
    | _ => false)).length

/-- Check scope-taint release rules against `h.declassify`. -/
def taintAllowedForStream (h : CapHandle) (destScp : ScopeId) (destStream : StreamId)
    (taint : List ScopeId) : Bool :=
  taint.all (fun scp => decide (scp = destScp) || memB (scp, DestTarget.toStream destStream) h.declassify)

def taintAllowedForChan (h : CapHandle) (c : ChanId) (taint : List ScopeId) : Bool :=
  taint.all (fun scp => memB (scp, DestTarget.toChan c) h.declassify)

def taintAllowedForExtIO (h : CapHandle) (π : PrimId) (obsScp : ScopeId)
    (obsStream : StreamId) (taint : List ScopeId) : Bool :=
  taint.all (fun scp =>
    memB (scp, DestTarget.toExtIO π) h.declassify &&
    (decide (scp = obsScp) || memB (scp, DestTarget.toStream obsStream) h.declassify))

def scopeTaint (m : MatState) (scp : ScopeId) : List ScopeId :=
  match scopeVis m scp with
  | some .pub => []
  | _ => [scp]

def collectRegs (regs : List (Reg × TVal)) : List Reg → Option (List Val × List ScopeId)
  | [] => some ([], [])
  | r :: rs =>
      match assocLookup regs r, collectRegs regs rs with
      | some tv, some (vs, ts) => some (tv.val :: vs, unionUnique tv.taint ts)
      | _, _ => none

def execOp (F : FloorConfig) (m : MatState) (τ : Tick) (actor : Actor) (root : HumanId)
    (h : CapHandle) (E : PrimId → Val → Val) (st : ExecState) : Op → Option ExecState
  | .readFact s k dst =>
      if !(memB (s, k) h.readSlices) then none
      else
        match streamScope m s, latestVisibleFact m τ actor s k with
        | some scp, some (_, v) =>
            let tv : TVal := { val := v, taint := scopeTaint m scp }
            some { st with regs := assocSet st.regs dst tv }
        | _, _ => none
  | .computePure fn srcs dst =>
      match collectRegs st.regs srcs with
      | none => none
      | some (vs, ts) =>
          let tv : TVal := { val := evalPureFn fn vs, taint := ts }
          some { st with regs := assocSet st.regs dst tv }
  | .writeFact s k src =>
      if !(memB (s, k) h.writeTargets) then none
      else
        match streamScope m s, assocLookup st.regs src with
        | some scp, some tv =>
            if taintAllowedForStream h scp s tv.taint then
              some { st with staged := st.staged ++ [.stageWriteFact s k tv.val] }
            else none
        | _, _ => none
  | .submitAsk c req vis payloadReg =>
      let okChanVis := h.askChans.any (fun (c', maxVis) => decide (c' = c) && visLeq vis maxVis)
      if !okChanVis then none
      else
        match assocLookup m.chans c, assocLookup st.regs payloadReg with
        | some cm, some tv =>
            let okTaint := taintAllowedForChan h c tv.taint
            let okSize := decide (payloadBytes tv.val ≤ F.M_pay)
            let okQuota :=
              decide (openAskCount m c root + stagedAsksToChan st.staged c <
                      effectiveQuota m cm.targetScope root)
            if okTaint && okSize && okQuota then
              some { st with staged := st.staged ++ [.stageSubmitAsk c req vis tv.val] }
            else none
        | _, _ => none
  | .callExternal π argReg obsStream factKey dst =>
      if !(memB (π, obsStream) h.extIO && memB π F.piIO) then none
      else
        match streamScope m obsStream, assocLookup st.regs argReg with
        | some obsScp, some tv =>
            if taintAllowedForExtIO h π obsScp obsStream tv.taint then
              let vObs := E π tv.val
              let outTv : TVal := { val := vObs, taint := scopeTaint m obsScp }
              some { regs := assocSet st.regs dst outTv
                     staged := st.staged ++ [.stageExtObs obsStream π tv.val vObs factKey] }
            else none
        | _, _ => none
  | .mintDelegate grantee caps life tExp =>
      match h.delegateCaps with
      | none => none
      | some capCeil =>
          let okCeil := caps.all (fun (scp, cs) => subsetB cs (lookupScopeCaps capCeil scp))
          let okClamp : Bool :=
            match actor with
            | .hum _ => true
            | .agt _ parDelId =>
                match lookupDel m parDelId with
                | none => false
                | some parRec =>
                    match parRec.expiresAt, tExp with
                    | none, _ => true
                    | some tp, some tc => decide (tc ≤ tp)
                    | some _, none => false
          if okCeil && okClamp then
            some { st with staged := st.staged ++ [.stageMintDelegate grantee caps life tExp] }
          else none
  | .updatePolicy scp upd =>
      if memB scp h.managePolicy && scopeExists m scp then
        some { st with staged := st.staged ++ [.stageUpdatePolicy scp upd] }
      else none
  | .grantAccess scp p kSince =>
      if memB scp h.managePolicy && scopeExists m scp then
        some { st with staged := st.staged ++ [.stageGrantAccess scp p kSince] }
      else none
  | .forgeExtObs _ _ _ _ =>
      -- Unconditionally refused: only Floor's callExternal seam may emit AttestedExtObs (P39, O1).
      none

def execProgLoop (F : FloorConfig) (m : MatState) (τ : Tick) (actor : Actor) (root : HumanId)
    (h : CapHandle) (E : PrimId → Val → Val) (st : ExecState) : Prog → Option ExecState
  | [] => some st
  | op :: rest =>
      match execOp F m τ actor root h E st op with
      | none => none
      | some st' => execProgLoop F m τ actor root h E st' rest

/-- Top-level non-ambient capability-scoped execution of `prog : Prog` (M8.2). -/
def execProg (F : FloorConfig) (m : MatState) (τ : Tick) (actor : Actor) (root : HumanId)
    (h : CapHandle) (E : PrimId → Val → Val) (prog : Prog) : Option (List StagedEffect) :=
  if !(checkCapHandle F m τ actor h) then none
  else
    (execProgLoop F m τ actor root h E initExecState prog).map ExecState.staged

/-! ## M9 · 3-Boundary Triage Validation & Escalation Gate -/

/- @tracks M9 -> [C1, P2, P11, P20, P23, P25, P26, P27, P28, P29, P30, P31] -/

/-- Decidable Floor gate for Boundary 3 (`floorEscalation`) (M9.4, P31, O11).
    Binds obstructions strictly to exact `(chan, askId, req)`. -/
def validEscalation (F : FloorConfig) (m : MatState) (chan : ChanId) (askId : AskId) (req : TaskReq) :
    FloorGapWitness → Bool
  | .missingPrimitive π =>
      (memB π req.reqPrims && !(memB π F.piAll)) ||
      (memB π req.reqExtPrims && !(memB π F.piIO))
  | .boundObstruction obsId =>
      F.floorObstructed req &&
      m.obstructions.any (fun o =>
        decide (o.obsId = obsId) && decide (o.boundChan = chan) &&
        decide (o.boundAskId = askId) && decide (o.boundReq = req))

/-- Decidable Floor validation across all 3 irreducible triage boundaries (M9.3-9.4).
    Uses jointly-readable pointer validation (`canReadPtrJoint`) so `.viewSymPtr`
    traverses ONLY views readable by BOTH `triager` and `ask.requester` at every hop,
    closing private-slot existence probing. -/
def validTriageBoundary (F : FloorConfig) (m : MatState) (τ : Tick)
    (triager : Actor) (ask : AskRecord) : TriageBoundary → Bool
  | .answerableNow ptr =>
      canReadPtrJoint m τ triager ask.requester ptr
  | .internalWorkflow _ foundation watchPtrOpt =>
      subsetB ask.req.reqPrims F.piAll &&
      subsetB ask.req.reqExtPrims F.piIO &&
      foundation.all (fun p => canReadPtrJoint m τ triager ask.requester p) &&
      match watchPtrOpt with
      | none => true
      | some wr => canReadWatchRef m ask.requester wr && canReadWatchRefActor m τ triager wr
  | .floorEscalation w =>
      validEscalation F m ask.chan ask.askId ask.req w

/-! ## M10 · Content-Addressed, Read-Checked, `UpdatePolicy`-Safe Promotion Algebra -/

/- @tracks M10 -> [C3, P10, P11, P28, P34, P35, P36] -/

/-- Structurally terminating DFS over immutable revision `directDeps` (M10.2). -/
def transDepsAux : Nat → MatState → RevId → List RevId → List RevId
  | 0, _, _, visited => visited
  | fuel + 1, m, r, visited =>
      match assocLookup m.revs r with
      | none => visited
      | some revRec =>
          revRec.directDeps.foldl (fun vis d =>
            if memB d vis then vis
            else transDepsAux fuel m d (d :: vis)
          ) visited

def transDeps (m : MatState) (r : RevId) : List RevId :=
  transDepsAux (m.revs.length + 1) m r []

def bundleRevs (B : List (Sym × RevId)) : List RevId :=
  B.map Prod.snd

/-- Anti-theft read gate on proposer, approvers, and committer (M10.3, H6(b), O7(b)). -/
def canReadBundle (m : MatState) (τ : Tick) (actor : Actor) (scpT : ScopeId)
    (revs : List RevId) : Bool :=
  revs.all (fun r =>
    revExists m r &&
    canReadRev m τ actor r &&
    (transDeps m r).all (fun d =>
      memB d revs ||
      ((assocLookup m.revAnchors d).getD []).any (fun a => decide (a.scope = scpT)) ||
      canReadRev m τ actor d))

/-- Target-scope anchor closure predicate for a single revision: already anchored in `scpT`
    or born with an immutable `committedPub` anchor. -/
def isAnchorClosedForTarget (m : MatState) (scpT : ScopeId) (r : RevId) : Bool :=
  ((assocLookup m.revAnchors r).getD []).any (fun a =>
    decide (a.scope = scpT) || a.committedPub)

/-- `UpdatePolicy`-safe transitive dependency closure via bundle re-anchoring or
    immutable `committedPub` anchors (M10.3, H6(c), H10, O7(c)) — for `commitPromotion`,
    which atomically re-anchors every `r ∈ revs` into `scpT`. -/
def depsClosedForTarget (m : MatState) (scpT : ScopeId) (revs : List RevId) : Bool :=
  revs.all (fun r =>
    revExists m r &&
    (transDeps m r).all (fun d =>
      memB d revs || isAnchorClosedForTarget m scpT d))

/-- Strict closure check when `revs` are NOT re-anchored into `scpT` (direct `publishRev`
    on `directDeps` and `setLocalBind (.override r)` on `[r]`): BOTH each `r ∈ revs` itself
    AND every `d ∈ transDeps m r` must already be anchored in `scpT` or `committedPub`. -/
def revsClosedWithoutReanchor (m : MatState) (scpT : ScopeId) (revs : List RevId) : Bool :=
  revs.all (fun r =>
    revExists m r &&
    isAnchorClosedForTarget m scpT r &&
    (transDeps m r).all (isAnchorClosedForTarget m scpT))

/-- Content-addressed, exact `(Sym × RevId)`-bound, one-shot approval & required-check
    gate matching `PromoGov` (M10.4, O7(a)). -/
def govSatisfied (m : MatState) (scpT : ScopeId) (c : ChanId) (propId : PropId)
    (bundle : List (Sym × RevId)) : Bool :=
  if memB (c, propId) m.committedProposals then false
  else
    match assocLookup m.proposals (c, propId), assocLookup m.scopes scpT with
    | some prop, some sc =>
        if prop.bundle ≠ bundle then false
        else
          let key : ApprovalKey := { chan := c, propId := propId, bundle := bundle }
          let approvers := ((assocLookup m.approvals key).getD []).filter (fun p => memB p sc.stewards)
          let checks := (assocLookup m.checkPasses key).getD []
          decide (approvers.length ≥ sc.promoGov.minApprovals) &&
          subsetB sc.promoGov.requiredChecks checks
    | _, _ => false

end Softland
