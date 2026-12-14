/-
  Softland/Step.lean
  Clean-room pure Lean 4 specification of:
  - M11: Asynchronous watch/notification queues & non-ambient cut-time delivery
  - M12: Unified conserved linear reaction fuel & well-founded potentials Φ, Ψ
  - M13: World configuration, genesis, partitioned computable `execStep`,
         relational `step := execStep = some`, and `Reachable` closure
-/

import Softland.Exec

namespace Softland

/-! ## World Configuration, Fuel Potentials (M12), & Genesis (M13) -/

/- @tracks M12 -> [C3, P33, P40, P43, P44] -/
/- @tracks M13 -> [C1, C2, C3] -/

abbrev ExtWorld := PrimId → Val → Val

structure World where
  F : FloorConfig
  logs : Logs
  tau : Tick
  qNotify : List NotifyEnv
  qReact : List ReactEnv
  obsBuf : List (HumanId × List Observation)
  E : ExtWorld

/-- Linear total reactive fuel potential `Φ(W)` (M12). -/
def sumFuel : List ReactEnv → Nat
  | [] => 0
  | e :: rest => e.fuel + sumFuel rest

def phi (W : World) : Nat := sumFuel W.qReact

/-- Lexicographic termination potential `Ψ(W) = (Φ(W), |Q_notify|)` (M12). -/
def psi (W : World) : Nat × Nat := (phi W, W.qNotify.length)

def allReactPos (q : List ReactEnv) : Prop :=
  ∀ e, e ∈ q → e.fuel ≥ 1

theorem sumFuel_append (q1 q2 : List ReactEnv) :
    sumFuel (q1 ++ q2) = sumFuel q1 + sumFuel q2 := by
  induction q1 with
  | nil => simp [sumFuel]
  | cons e rest ih => simp [sumFuel, ih, Nat.add_assoc]

def removeAt {α : Type} : List α → Nat → List α
  | [], _ => []
  | _ :: xs, 0 => xs
  | x :: xs, n + 1 => x :: removeAt xs n

theorem removeAt_length {α : Type} (xs : List α) (idx : Nat) (h : idx < xs.length) :
    (removeAt xs idx).length + 1 = xs.length := by
  induction xs generalizing idx with
  | nil => cases h
  | cons x rest ih =>
    cases idx with
    | zero => simp [removeAt]
    | succ n =>
      have hn : n < rest.length := Nat.lt_of_succ_lt_succ h
      simp [removeAt, ih n hn]

theorem sumFuel_removeAt (q : List ReactEnv) (idx : Nat) (e : ReactEnv)
    (h : q[idx]? = some e) :
    sumFuel (removeAt q idx) + e.fuel = sumFuel q := by
  induction q generalizing idx with
  | nil => simp at h
  | cons x rest ih =>
    cases idx with
    | zero =>
      simp only [List.getElem?_cons_zero, Option.some.injEq] at h
      subst h
      simp [removeAt, sumFuel, Nat.add_comm]
    | succ n =>
      simp only [List.getElem?_cons_succ] at h
      have ih' := ih n h
      simp [removeAt, sumFuel]
      omega

theorem mem_removeAt {α : Type} {xs : List α} {idx : Nat} {a : α}
    (h : a ∈ removeAt xs idx) : a ∈ xs := by
  induction xs generalizing idx with
  | nil => cases h
  | cons x rest ih =>
    cases idx with
    | zero => exact List.mem_cons_of_mem x h
    | succ n =>
      simp only [removeAt, List.mem_cons] at h
      cases h with
      | inl heq => subst heq; exact List.mem_cons_self
      | inr hmem => exact List.mem_cons_of_mem x (ih hmem)

/-- Construct genesis world `W₀(F, E₀)` (M13). -/
def genesis (F : FloorConfig) (E0 : ExtWorld)
    (initQuota : Nat := 16) (initFuel : Nat := 8) : World :=
  let owner := F.genesisStewards.headD ⟨0⟩
  let rootInitEv : WriteEvent :=
    { seq := 0
      prov := { root := .genesis, chain := [] }
      payload := .initBundle F.root.scp owner .pub F.root.vw [] F.root.ch
                   F.genesisStewards defaultPromoGovShared initQuota (min initFuel F.B_max)
                   (some defaultEnrollPolicy) }
  { F := F
    logs :=
      { writeLogs := [(F.root.str, [rootInitEv])]
        authLog := []
        inLogs := [(F.root.ch, [])]
        escLog := [] }
    tau := 0
    qNotify := []
    qReact := []
    obsBuf := []
    E := E0 }

/-! ## Log Append & Observation Helpers -/

def appendWriteEvent (logs : Logs) (s : StreamId) (prov : Provenance)
    (payload : WritePayload) : Logs × Nat :=
  let cur := (assocLookup logs.writeLogs s).getD []
  let seq := cur.length
  let ev : WriteEvent := { seq := seq, prov := prov, payload := payload }
  ({ logs with writeLogs := assocSet logs.writeLogs s (cur ++ [ev]) }, seq)

def appendAuthEvent (logs : Logs) (ev : AuthEvent) : Logs :=
  { logs with authLog := logs.authLog ++ [ev] }

def appendChanEvent (logs : Logs) (c : ChanId) (ev : ChanEvent) : Logs × Nat :=
  let cur := (assocLookup logs.inLogs c).getD []
  let seq := cur.length
  ({ logs with inLogs := assocSet logs.inLogs c (cur ++ [ev]) }, seq)

def appendEscEvent (logs : Logs) (ev : EscEvent) : Logs :=
  { logs with escLog := logs.escLog ++ [ev] }

def appendObs (obsBuf : List (HumanId × List Observation)) (p : HumanId) (o : Observation) :
    List (HumanId × List Observation) :=
  let cur := (assocLookup obsBuf p).getD []
  assocSet obsBuf p (cur ++ [o])

def appendObsList (obsBuf : List (HumanId × List Observation)) (p : HumanId)
    (os : List Observation) : List (HumanId × List Observation) :=
  let cur := (assocLookup obsBuf p).getD []
  assocSet obsBuf p (cur ++ os)

/-! ## Session, Scope-Restriction, & Auth Helpers (M5) -/

def lookupActiveSession (m : MatState) (τ : Tick) (sid : SessId) : Option SessionRecord :=
  match assocLookup m.sessions sid with
  | none => none
  | some sess =>
      if !(memB sid m.revokedSessions) && decide (τ < sess.expiresAt) then
        some sess
      else none

def activeHumanSession (m : MatState) (τ : Tick) (sid : SessId) :
    Option (HumanId × Option MethodHash) :=
  match lookupActiveSession m τ sid with
  | some sess =>
      match sess.owner, sess.scopeRestriction with
      | .human p, none => if isEnrolled m p then some (p, sess.methodHash) else none
      | _, _ => none
  | none => none

def passesAdminLogin (m : MatState) (scp : ScopeId) (methHashOpt : Option MethodHash) : Bool :=
  match assocLookup m.scopes scp with
  | none => false
  | some sc =>
      match sc.adminLoginMethods with
      | none => true
      | some allowed =>
          match methHashOpt with
          | some h => memB h allowed
          | none => false

/-- Check stewardship on `scp` for either a normal human session (passing `A_adm`)
    or a strictly scope-restricted recovery session for `scp` ONLY (M5.1-5.3). -/
def canAdminScopeBySession (m : MatState) (τ : Tick) (sid : SessId) (scp : ScopeId) :
    Option Provenance :=
  match lookupActiveSession m τ sid with
  | none => none
  | some sess =>
      match sess.owner, sess.scopeRestriction with
      | .human p, none =>
          if isEnrolled m p && isSteward m scp p && passesAdminLogin m scp sess.methodHash then
            some { root := .human p, chain := [] }
          else none
      | .recAnchor sr, some sr' =>
          if sr = scp && sr' = scp then
            some { root := .scopeRecovery scp, chain := [] }
          else none
      | _, _ => none

def validCredBindForHuman (F : FloorConfig) (p : HumanId) (bind : CredBind) : Bool :=
  match bind.key with
  | .privKey q _ => decide (p = q) && memB bind.verifier F.piVer && bind.cfg.valid
  | _ => false

def validHumRecForHuman (F : FloorConfig) (p : HumanId) (anc : RecoveryAnchor) : Bool :=
  match anc.key with
  | .humRecKey q _ => decide (p = q) && memB anc.verifier F.piVer && anc.cfg.valid
  | _ => false

def validScopeRecForScope (F : FloorConfig) (scp : ScopeId) (anc : RecoveryAnchor) : Bool :=
  match anc.key with
  | .scopeRecKey scp' _ => decide (scp = scp') && memB anc.verifier F.piVer && anc.cfg.valid
  | _ => false

/-- Capabilities requiring `passesAdminLogin` when exercised or delegated by a human session. -/
def isAdminCap : Cap → Bool
  | .readData | .emitAsk | .clarifyAsk => false
  | .writeData | .invokeExternalIO | .declassify | .delegateAuthority
  | .managePolicy | .triageReply => true

def sessionCanExerciseCaps (m : MatState) (scp : ScopeId) (meth : Option MethodHash)
    (caps : CapSet) : Bool :=
  if caps.any isAdminCap then passesAdminLogin m scp meth else true

/-- Enforce `passesAdminLogin` uniformly on every admin/write/ext/declassify/delegate/managePolicy
    dimension of a human `invokeTool` handle (closing `adminLoginMethods` bypass). -/
def capHandlePassesAdminLogin (m : MatState) (meth : Option MethodHash) (h : CapHandle) : Bool :=
  let okWrites := h.writeTargets.all (fun (s, _) =>
    match streamScope m s with
    | some scp => passesAdminLogin m scp meth
    | none => false)
  let okExtIO := h.extIO.all (fun (_, obsS) =>
    match streamScope m obsS with
    | some scp => passesAdminLogin m scp meth
    | none => false)
  let okDeclassify := h.declassify.all (fun (scp, _) => passesAdminLogin m scp meth)
  let okDelegate :=
    match h.delegateCaps with
    | none => true
    | some cm => cm.all (fun (scp, cs) => sessionCanExerciseCaps m scp meth cs)
  let okManage := h.managePolicy.all (fun scp => passesAdminLogin m scp meth)
  okWrites && okExtIO && okDeclassify && okDelegate && okManage

def canRevokeDelegationHumanSession (m : MatState) (τ : Tick) (p : HumanId)
    (meth : Option MethodHash) (targetDelId : DelId) : Bool :=
  match lookupDel m targetDelId with
  | none => false
  | some d =>
      if !(isEnrolled m p) then false
      else
        let isAnc := isAncestorDelAux m.delegations.length m targetDelId (.hum p)
        let isScopeSteward := d.caps.any (fun (scp, _) =>
          actorHasCap m τ (.hum p) scp Cap.managePolicy && passesAdminLogin m scp meth)
        isAnc || isScopeSteward

/-- Snapshot a `GrantCut` into concrete per-stream cursors across every stream currently
    in `scp` AND every stream in any scope whose visibility references `.group scp`, using
    live write logs `wls` so intra-tool writes prior to `grantAccess` are strictly excluded
    from `.forwardOnly` cuts (M4.#4, P24). -/
def resolveGrantCut (m : MatState) (wls : List (StreamId × List WriteEvent))
    (scp : ScopeId) (cs : StreamId) : GrantCut → ResolvedGrantCut
  | .fullHistory => { defaultCut := 0, streamCuts := [] }
  | .forwardOnly =>
      let cuts := m.streams.filterMap (fun (s, sm) =>
        if sm.scopeId = scp || scopeVis m sm.scopeId = some (.group scp) then
          let len := ((assocLookup wls s).getD []).length
          some (s, if s = cs then len + 1 else len)
        else none)
      { defaultCut := 0, streamCuts := cuts }
  | .perStream cuts defCut => { defaultCut := defCut, streamCuts := cuts }

def isDirectCommitGov (g : PromoGov) : Bool :=
  decide (g.minApprovals = 0) && g.requiredChecks.isEmpty

def isNonPrivateVis : Visibility → Bool
  | .priv _ => false
  | _ => true

/-! ## Watch Enqueueing & Linear Fuel Conservation Helpers (M11-M12) -/

def targetScopeOf (m : MatState) : WatchTarget → Option ScopeId
  | .watchStream s => streamScope m s
  | .watchChan c => (assocLookup m.chans c).map ChanMeta.targetScope

def scopeFuelBudget (m : MatState) (scp : ScopeId) : Nat :=
  match assocLookup m.scopes scp with
  | none => 0
  | some sc => min sc.fuelBudget m.floorBMax

def buildNotifyEnvs (m : MatState) (targets : List (WatchTarget × Nat)) : List NotifyEnv :=
  targets.foldl (fun acc (tgt, evSeq) =>
    let matching := m.watches.filterMap (fun w =>
      if w.target = tgt then
        match w.mode, w.subscriber with
        | .notifyOnChange, .hum p =>
            some { wid := w.wid, subscriber := p, target := tgt, eventSeq := evSeq }
        | _, _ => none
      else none)
    acc ++ matching
  ) []

/-- Find a matching autoReact watch for `(wid, f)` among triggered `targets`,
    paired with the watch target's owning scope for uniform per-scope fuel caps. -/
def matchReactWatch (m : MatState) (targets : List (WatchTarget × Nat))
    (wid : WatchId) (f : Nat) : Option (ReactEnv × ScopeId) :=
  targets.findSome? (fun (tgt, evSeq) =>
    m.watches.findSome? (fun w =>
      if w.wid = wid && w.target = tgt then
        match w.mode with
        | .autoReact ag delId =>
            match targetScopeOf m tgt with
            | some scp =>
                some ({ wid := wid
                        agentId := ag
                        agentDelId := delId
                        target := tgt
                        eventSeq := evSeq
                        fuel := f }, scp)
            | none => none
        | _ => none
      else none))

theorem findSome?_spec {α β : Type} (f : α → Option β) (xs : List α) (b : β)
    (h : xs.findSome? f = some b) : ∃ a, a ∈ xs ∧ f a = some b := by
  induction xs with
  | nil => simp at h
  | cons x rest ih =>
    simp only [List.findSome?_cons] at h
    cases hx : f x with
    | some y =>
      rw [hx] at h
      cases h
      exact ⟨x, List.mem_cons_self, hx⟩
    | none =>
      rw [hx] at h
      rcases ih h with ⟨a, hmem, hfa⟩
      exact ⟨a, List.mem_cons_of_mem x hmem, hfa⟩

theorem matchReactWatch_spec (m : MatState) (targets : List (WatchTarget × Nat))
    (wid : WatchId) (f : Nat) (env : ReactEnv) (scp : ScopeId)
    (h : matchReactWatch m targets wid f = some (env, scp)) :
    env.fuel = f ∧ targetScopeOf m env.target = some scp := by
  unfold matchReactWatch at h
  rcases findSome?_spec _ targets (env, scp) h with ⟨⟨t, seq⟩, _, hInner⟩
  rcases findSome?_spec _ m.watches (env, scp) hInner with ⟨w, _, hW⟩
  split at hW
  · cases hw : w.mode with
    | pullOnly => rw [hw] at hW; cases hW
    | notifyOnChange => rw [hw] at hW; cases hW
    | autoReact ag delId =>
      rw [hw] at hW; dsimp only at hW
      cases hTgt : targetScopeOf m t with
      | none => rw [hTgt] at hW; cases hW
      | some scp' =>
        rw [hTgt] at hW
        injection hW with hPair
        injection hPair with hEnv hScp
        subst hEnv; subst hScp
        exact ⟨rfl, hTgt⟩
  · cases hW

/-- Build validated reactive envelopes enforcing:
    1. strict positivity (`f ≥ 1`),
    2. total linear conservation (`∑ fuel ≤ budgetCap`), AND
    3. per-target-scope fuel budget (`∑_{target ∈ scp} fuel ≤ scopeFuelBudget m scp`,
       blocking `fuelBudget = 0` scopes and multi-target over-allocation across BOTH `ExtAct` and `AutoStep`). -/
def buildReactEnvs (m : MatState) (targets : List (WatchTarget × Nat))
    (budgetCap : Nat) (allocs : List (WatchId × Nat)) : Option (List ReactEnv) :=
  let rec go : List (WatchId × Nat) → Nat → List (ScopeId × Nat) → List ReactEnv → Option (List ReactEnv)
    | [], _, _, acc => some acc
    | (wid, f) :: rest, used, usedByScp, acc =>
        if f = 0 then none
        else if used + f > budgetCap then none
        else
          match matchReactWatch m targets wid f with
          | none => none
          | some (env, scp) =>
              let scpUsed := (assocLookup usedByScp scp).getD 0
              if scpUsed + f > scopeFuelBudget m scp then none
              else go rest (used + f) (assocSet usedByScp scp (scpUsed + f)) (acc ++ [env])
  go allocs 0 [] []

theorem buildReactEnvs_go_spec (m : MatState) (targets : List (WatchTarget × Nat))
    (budgetCap : Nat)
    (allocs : List (WatchId × Nat)) (used : Nat) (usedByScp : List (ScopeId × Nat))
    (acc res : List ReactEnv)
    (h : buildReactEnvs.go m targets budgetCap allocs used usedByScp acc = some res)
    (hAccPos : allReactPos acc) (hAccSum : sumFuel acc = used) (hUsedLe : used ≤ budgetCap)
    (hAccScp : ∀ e, e ∈ acc → ∃ scp, targetScopeOf m e.target = some scp ∧ e.fuel ≤ scopeFuelBudget m scp) :
    allReactPos res ∧ sumFuel res ≤ budgetCap ∧
    (∀ e, e ∈ res → ∃ scp, targetScopeOf m e.target = some scp ∧ e.fuel ≤ scopeFuelBudget m scp) := by
  induction allocs generalizing used usedByScp acc with
  | nil =>
    simp [buildReactEnvs.go] at h
    subst h
    exact ⟨hAccPos, hAccSum ▸ hUsedLe, hAccScp⟩
  | cons wf rest ih =>
    rcases wf with ⟨wid, f⟩
    unfold buildReactEnvs.go at h
    split at h
    · cases h
    · rename_i hfNe
      split at h
      · cases h
      · rename_i hNotGt
        have hLe : used + f ≤ budgetCap := Nat.le_of_not_gt hNotGt
        have hfPos : f ≥ 1 := Nat.pos_of_ne_zero hfNe
        cases hm : matchReactWatch m targets wid f with
        | none => rw [hm] at h; cases h
        | some p =>
          rcases p with ⟨env, scp⟩
          rw [hm] at h; dsimp at h
          split at h
          · cases h
          · rename_i hNotScpGt
            have hScpLe : (assocLookup usedByScp scp).getD 0 + f ≤ scopeFuelBudget m scp :=
              Nat.le_of_not_gt hNotScpGt
            have ⟨hEnvFuel, hEnvTgt⟩ := matchReactWatch_spec m targets wid f env scp hm
            have hAccPos' : allReactPos (acc ++ [env]) := by
              intro e he
              simp only [List.mem_append, List.mem_singleton] at he
              cases he with
              | inl h1 => exact hAccPos e h1
              | inr h2 => subst h2; rw [hEnvFuel]; exact hfPos
            have hAccSum' : sumFuel (acc ++ [env]) = used + f := by
              rw [sumFuel_append, hAccSum]
              simp [sumFuel, hEnvFuel]
            have hAccScp' : ∀ e, e ∈ acc ++ [env] →
                ∃ s', targetScopeOf m e.target = some s' ∧ e.fuel ≤ scopeFuelBudget m s' := by
              intro e he
              simp only [List.mem_append, List.mem_singleton] at he
              cases he with
              | inl h1 => exact hAccScp e h1
              | inr h2 =>
                subst h2
                exact ⟨scp, hEnvTgt, by omega⟩
            exact ih (used + f) (assocSet usedByScp scp ((assocLookup usedByScp scp).getD 0 + f))
              (acc ++ [env]) h hAccPos' hAccSum' hLe hAccScp'

theorem buildReactEnvs_spec (m : MatState) (targets : List (WatchTarget × Nat))
    (budgetCap : Nat) (allocs : List (WatchId × Nat)) (res : List ReactEnv)
    (h : buildReactEnvs m targets budgetCap allocs = some res) :
    allReactPos res ∧ sumFuel res ≤ budgetCap ∧
    (∀ e, e ∈ res → ∃ scp, targetScopeOf m e.target = some scp ∧ e.fuel ≤ scopeFuelBudget m scp) :=
  buildReactEnvs_go_spec m targets budgetCap allocs 0 [] [] res h
    (by intro e he; cases he) rfl (Nat.zero_le _) (by intro e he; cases he)

def maxTargetBudget (m : MatState) (targets : List (WatchTarget × Nat)) : Nat :=
  let bs := targets.filterMap (fun (tgt, _) =>
    (targetScopeOf m tgt).map (scopeFuelBudget m))
  min (listMaxNat bs) m.floorBMax

/-- Cut-time watch authorization check for `ReactEnv` (M11.3, O10, O12). -/
def reactEnvAuthorized (m : MatState) (τ : Tick) (env : ReactEnv) :
    Option (HumanId × ScopeCapMap × List DelId) :=
  match validChain m τ env.agentId env.agentDelId with
  | none => none
  | some (root, effR, chain) =>
      match env.target with
      | .watchStream s =>
          match streamScope m s with
          | none => none
          | some scp =>
              if memB Cap.readData (lookupScopeCaps effR scp) &&
                 canReadFactHuman m root s env.eventSeq then
                some (root, effR, chain)
              else none
      | .watchChan c =>
          match assocLookup m.chans c, assocLookup m.asks (c, ⟨env.eventSeq⟩) with
          | some cm, some ask =>
              let hasRight :=
                memB Cap.readData (lookupScopeCaps effR cm.targetScope) ||
                memB Cap.triageReply (lookupScopeCaps effR cm.targetScope)
              if hasRight && canReadAsk m τ (.agt env.agentId env.agentDelId) c ask then
                some (root, effR, chain)
              else none
          | _, _ => none

/-! ## Partitioned Action Algebra (`ExtAct`, `AutoAct`, `DeliverAct`) (M13) -/

structure RepairSpec where
  newCatalogEntry : Option (MethodLabel × AuthDesc)
  newStewards : Option (List HumanId)
  newAdm : Option (Option (List MethodHash))
  newEnrollPolicy : Option EnrollPolicy
  openRecoverySess : Option (SessId × Tick)
  deriving DecidableEq, Repr

/-- Actions executable by an authorized delegated agent inside `ExecReactAgent` (`AutoStep`). -/
inductive AgentAction where
  | idle
  | appendFact (s : StreamId) (k : FactKey) (v : Val)
  | grantDelegation (delId : DelId) (grantee : AgentId) (caps : ScopeCapMap)
                    (life : DelegationLife) (expiresAt : Option Tick)
  | revokeDelegation (targetDelId : DelId)
  | submitAsk (c : ChanId) (askId : AskId) (vis : Visibility) (req : TaskReq) (payload : Val)
  | forwardAsk (cSrc : ChanId) (srcAskId : AskId) (cDst : ChanId) (dstAskId : AskId)
               (vis : Visibility) (attemptedReq : TaskReq)
  | clarifyAsk (c : ChanId) (askId : AskId) (newReq : TaskReq) (extraPayload : Val)
  | replyAndTriage (c : ChanId) (askId : AskId) (boundary : TriageBoundary)
  | proposePromotion (c : ChanId) (propId : PropId) (bundle : List (Sym × RevId))
  | approvePromotion (c : ChanId) (propId : PropId) (bundle : List (Sym × RevId))
  | commitPromotion (c : ChanId) (sT : StreamId) (propId : PropId) (bundle : List (Sym × RevId))
  | updatePolicy (scp : ScopeId) (upd : PolicyUpdate)
  | readFact (s : StreamId) (k : FactKey)
  | resolveSymbol (v : ViewId) (sym : Sym)
  | runQuery (q : QueryDef)
  | inspectInventory (v : ViewId)
  | invokeTool (revId : RevId) (h : CapHandle) (freshIds : List Nat)
  deriving DecidableEq, Repr

inductive ExtAct where
  -- Auth, recovery, & clock (M5)
  | enrollPrincipal (caller : CallerIdentity) (pFresh : HumanId)
                    (bind : CredBind) (recAnchor : RecoveryAnchor) (vouchOpt : Option HumanId)
  | vouchPrincipal (sid : SessId) (target : HumanId)
  | approveEnroll (sid : SessId) (target : HumanId)
  | login (caller : CallerIdentity) (p : HumanId) (bind : CredBind)
          (proof : AuthProof) (newSid : SessId) (ttl : Tick)
  | bindCred (sid : SessId) (newBind : CredBind)
  | revokeCred (sid : SessId) (oldBind : CredBind)
  | recoverScope (caller : CallerIdentity) (scp : ScopeId) (proof : AuthProof) (repair : RepairSpec)
  | rotateScopeRecovery (caller : CallerIdentity) (scp : ScopeId) (proofOld : AuthProof)
                        (newAnchorOpt : Option RecoveryAnchor) (proofNewOpt : Option AuthProof)
  | recoverPrincipal (caller : CallerIdentity) (p : HumanId) (proof : AuthProof) (newBind : CredBind)
  | clockTick
  -- Lock-free single-stream / scope commits (C3)
  | createBundle (sid : SessId) (ids : BundleIds) (vis : Visibility)
                 (initEdges : List (ViewId × EdgeBind)) (promoGov : PromoGov)
                 (quotaDef : Nat) (fuelBudget : FuelBudget) (scopeRecOpt : Option RecoveryAnchor)
  | createExtraStream (sid : SessId) (scp : ScopeId) (newStream : StreamId)
  | createViewOnStream (sid : SessId) (s : StreamId) (newView : ViewId) (edges : List (ViewId × EdgeBind))
  | appendFact (sid : SessId) (s : StreamId) (k : FactKey) (v : Val) (fuelAllocs : List (WatchId × Nat))
  | publishRev (sid : SessId) (s : StreamId) (r : RevId) (payload : ArtifactPayload)
               (directDeps : List RevId) (bindSym : Option Sym) (fuelAllocs : List (WatchId × Nat))
  | publishAuthCatalog (sid : SessId) (label : MethodLabel) (desc : AuthDesc)
  | publishChannel (sid : SessId) (v : ViewId) (ch : ChanName) (cursor : Nat)
  | setLocalBind (sid : SessId) (v : ViewId) (sym : Sym) (bind : LocalBind)
  | addDepEdge (sid : SessId) (v : ViewId) (target : ViewId) (bind : EdgeBind)
  | removeDepEdge (sid : SessId) (v : ViewId) (target : ViewId)
  | updatePolicy (sid : SessId) (scp : ScopeId) (upd : PolicyUpdate)
  | grantAccess (sid : SessId) (scp : ScopeId) (target : HumanId) (kSince : GrantCut)
  | revokeAccess (sid : SessId) (scp : ScopeId) (target : HumanId)
  | addGroupMember (sid : SessId) (scp : ScopeId) (member : HumanId) (kSince : GrantCut)
  | removeGroupMember (sid : SessId) (scp : ScopeId) (member : HumanId)
  | grantDelegation (sid : SessId) (delId : DelId) (grantee : AgentId) (caps : ScopeCapMap)
                    (life : DelegationLife) (expiresAt : Option Tick)
  | revokeDelegation (sid : SessId) (targetDelId : DelId)
  | registerWatch (sid : SessId) (wid : WatchId) (target : WatchTarget) (mode : WatchMode)
  -- Cross-scope protocol & promotion (M9-M10)
  | submitAsk (sid : SessId) (c : ChanId) (askId : AskId) (vis : Visibility)
              (req : TaskReq) (payload : Val) (fuelAllocs : List (WatchId × Nat))
  | forwardAsk (sid : SessId) (cSrc : ChanId) (srcAskId : AskId) (cDst : ChanId)
               (dstAskId : AskId) (vis : Visibility) (attemptedReq : TaskReq)
               (fuelAllocs : List (WatchId × Nat))
  | clarifyAsk (sid : SessId) (c : ChanId) (askId : AskId) (newReq : TaskReq)
               (extraPayload : Val) (fuelAllocs : List (WatchId × Nat))
  | replyAndTriage (sid : SessId) (c : ChanId) (askId : AskId) (boundary : TriageBoundary)
  | proposePromotion (sid : SessId) (c : ChanId) (propId : PropId) (bundle : List (Sym × RevId))
  | approvePromotion (sid : SessId) (c : ChanId) (propId : PropId) (bundle : List (Sym × RevId))
  | recordCheckPass (sid : SessId) (c : ChanId) (propId : PropId) (bundle : List (Sym × RevId)) (pred : PredId)
  | commitPromotion (sid : SessId) (c : ChanId) (sT : StreamId) (propId : PropId)
                    (bundle : List (Sym × RevId)) (fuelAllocs : List (WatchId × Nat))
  -- Reads, queries, confined tools, & external seam (M7, M8, M13)
  | readFact (sid : SessId) (s : StreamId) (k : FactKey)
  | readAsk (sid : SessId) (c : ChanId) (askId : AskId)
  | readReplies (sid : SessId) (c : ChanId) (askId : AskId)
  | resolveSymbol (sid : SessId) (v : ViewId) (sym : Sym)
  | runQuery (sid : SessId) (q : QueryDef)
  | inspectInventory (sid : SessId) (v : ViewId)
  | invokeTool (sid : SessId) (revId : RevId) (h : CapHandle) (freshIds : List Nat)
               (fuelAllocs : List (WatchId × Nat))
  | unsolicitedExtTrigger (π : PrimId) (arg : Val) (obsStream : StreamId) (factKey : FactKey)
                          (fuelAllocs : List (WatchId × Nat))
  | forgeExtObs (sid : SessId) (s : StreamId) (π : PrimId) (arg : Val) (fakeVal : Val)
  | agentFuelAttempt (a : AgentId) (delId : DelId) (s : StreamId) (k : FactKey) (v : Val)
  | mutateExtWorld (E' : ExtWorld)
  | recordFloorObstruction (obsId : ObsId) (c : ChanId) (askId : AskId) (req : TaskReq) (reason : Nat)

inductive AutoAct where
  | execReactAgent (idx : Nat) (act : AgentAction) (fuelAllocs : List (WatchId × Nat))
  | dropStaleReact (idx : Nat)
  deriving DecidableEq, Repr

inductive DeliverAct where
  | deliverWatchNotify (idx : Nat)
  deriving DecidableEq, Repr

inductive Act where
  | ext (a : ExtAct)
  | auto (a : AutoAct)
  | deliver (a : DeliverAct)

/-! ## Applying Staged Effects From Confined `execProg` (M8) -/

def applyStagedEffectsGo (m : MatState) (actor : Actor) (root : HumanId) (prov : Provenance) :
    List StagedEffect → Logs → List Nat → List Nat → List (WatchTarget × Nat) →
    Option (Logs × List (WatchTarget × Nat))
  | [], l, _, _, tgts => some (l, tgts)
  | eff :: rest, l, ids, usedIds, tgts =>
      match eff with
      | .stageWriteFact s k v =>
          let (l', seq) := appendWriteEvent l s prov (.appendFact k v)
          applyStagedEffectsGo m actor root prov rest l' ids usedIds (tgts ++ [(.watchStream s, seq)])
      | .stageSubmitAsk c req vis payload =>
          match ids with
          | [] => none
          | idNat :: restIds =>
              let askId : AskId := ⟨idNat⟩
              if memB idNat usedIds || (assocLookup m.asks (c, askId)).isSome then none
              else
                let askRec : AskRecord :=
                  { askId := askId, chan := c, requester := root, prov := prov
                    vis := vis, req := req, payload := payload, parentRef := none, status := .openAsk }
                let (l', _) := appendChanEvent l c (.submitAsk askRec)
                applyStagedEffectsGo m actor root prov rest l' restIds (idNat :: usedIds)
                  (tgts ++ [(.watchChan c, askId.id)])
      | .stageExtObs obsS π arg obs fk =>
          let (l', seq) := appendWriteEvent l obsS prov (.attestedExtObs π arg obs fk)
          applyStagedEffectsGo m actor root prov rest l' ids usedIds (tgts ++ [(.watchStream obsS, seq)])
      | .stageMintDelegate grantee caps life tExp =>
          match ids with
          | [] => none
          | idNat :: restIds =>
              let delId : DelId := ⟨idNat⟩
              if memB idNat usedIds || (lookupDel m delId).isSome then none
              else
                let parOpt : Option DelId :=
                  match actor with
                  | .hum _ => none
                  | .agt _ d => some d
                let del : Delegation :=
                  { delId := delId, grantor := actor, grantee := grantee,
                    parent := parOpt, caps := caps, life := life, expiresAt := tExp }
                let l' := appendAuthEvent l (.grantDelegation del)
                applyStagedEffectsGo m actor root prov rest l' restIds (idNat :: usedIds) tgts
      | .stageUpdatePolicy scp upd =>
          match scopeControlStream m scp with
          | none => none
          | some cs =>
              let (l', _) := appendWriteEvent l cs prov (.updatePolicy upd)
              applyStagedEffectsGo m actor root prov rest l' ids usedIds tgts
      | .stageGrantAccess scp p grantCut =>
          match scopeControlStream m scp with
          | none => none
          | some cs =>
              let resolved := resolveGrantCut m l.writeLogs scp cs grantCut
              let (l', _) := appendWriteEvent l cs prov (.grantAccess p resolved)
              applyStagedEffectsGo m actor root prov rest l' ids usedIds tgts

def applyStagedEffects (m : MatState) (actor : Actor) (root : HumanId) (prov : Provenance)
    (logs : Logs) (freshIds : List Nat) (effects : List StagedEffect) :
    Option (Logs × List (WatchTarget × Nat)) :=
  applyStagedEffectsGo m actor root prov effects logs freshIds [] []

/-! ## Shared Core Action Logic for `AgentAction` (Inside `AutoStep`) -/

def execAgentAction (W : World) (m : MatState) (ag : AgentId) (delId : DelId)
    (root : HumanId) (effR : ScopeCapMap) (chain : List DelId) :
    AgentAction → Option (Logs × List (WatchTarget × Nat) × List (HumanId × List Observation))
  | .idle =>
      some (W.logs, [], W.obsBuf)
  | .appendFact s k v =>
      let actor := Actor.agt ag delId
      let prov : Provenance := { root := .human root, chain := chain }
      if canWriteStream m W.tau actor s then
        let (l', seq) := appendWriteEvent W.logs s prov (.appendFact k v)
        some (l', [(.watchStream s, seq)], W.obsBuf)
      else none
  | .grantDelegation newDelId grantee caps life expiresAt =>
      if (lookupDel m newDelId).isSome then none
      else
        match lookupDel m delId with
        | none => none
        | some parRec =>
            let okClamp : Bool :=
              match parRec.expiresAt, expiresAt with
              | none, _ => true
              | some tp, some tc => decide (tc ≤ tp)
              | some _, none => false
            let okCaps := caps.all (fun (scp, cs) =>
              let pCaps := lookupScopeCaps effR scp
              memB Cap.delegateAuthority pCaps && subsetB cs pCaps)
            if okClamp && okCaps then
              let del : Delegation :=
                { delId := newDelId, grantor := .agt ag delId, grantee := grantee,
                  parent := some delId, caps := caps, life := life, expiresAt := expiresAt }
              some (appendAuthEvent W.logs (.grantDelegation del), [], W.obsBuf)
            else none
  | .revokeDelegation targetDelId =>
      let actor := Actor.agt ag delId
      let prov : Provenance := { root := .human root, chain := chain }
      if canRevokeDelegation m W.tau actor targetDelId then
        some (appendAuthEvent W.logs (.revokeDelegation targetDelId prov), [], W.obsBuf)
      else none
  | .submitAsk c askId vis req payload =>
      let actor := Actor.agt ag delId
      let prov : Provenance := { root := .human root, chain := chain }
      match assocLookup m.chans c with
      | none => none
      | some cm =>
          if (assocLookup m.asks (c, askId)).isSome then none
          else if !(actorHasCap m W.tau actor cm.targetScope Cap.emitAsk) then none
          else if !(decide (payloadBytes payload ≤ W.F.M_pay)) then none
          else if !(decide (openAskCount m c root < effectiveQuota m cm.targetScope root)) then none
          else
            let ask : AskRecord :=
              { askId := askId, chan := c, requester := root, prov := prov,
                vis := vis, req := req, payload := payload, parentRef := none, status := .openAsk }
            let (l', _) := appendChanEvent W.logs c (.submitAsk ask)
            some (l', [(.watchChan c, askId.id)], W.obsBuf)
  | .forwardAsk cSrc srcAskId cDst dstAskId vis attemptedReq =>
      let actor := Actor.agt ag delId
      let prov : Provenance := { root := .human root, chain := chain }
      if cSrc = cDst then none
      else
        match assocLookup m.chans cSrc, assocLookup m.asks (cSrc, srcAskId), assocLookup m.chans cDst with
        | some srcCm, some orig, some dstCm =>
            let authorizedForwarder : Bool :=
              actorHasCap m W.tau actor srcCm.targetScope Cap.triageReply ||
              (decide (root = orig.requester) && actorHasCap m W.tau actor srcCm.targetScope Cap.emitAsk)
            if orig.status ≠ .openAsk then none
            else if (assocLookup m.asks (cDst, dstAskId)).isSome then none
            else if attemptedReq ≠ orig.req then none
            else if !(visLeq vis orig.vis) then none
            else if !authorizedForwarder then none
            else if !(canReadAsk m W.tau actor cSrc orig) then none
            else if !(actorHasCap m W.tau actor dstCm.targetScope Cap.emitAsk) then none
            else if !(decide (payloadBytes orig.payload ≤ W.F.M_pay)) then none
            -- Charge the forwarder's own quota on cDst (never starving orig.requester).
            else if !(decide (openAskCount m cDst root < effectiveQuota m dstCm.targetScope root)) then none
            else
              let fwd : AskRecord :=
                { askId := dstAskId, chan := cDst, requester := orig.requester, prov := prov,
                  vis := vis, req := orig.req, payload := orig.payload,
                  parentRef := some (cSrc, srcAskId), status := .openAsk }
              let (l', _) := appendChanEvent W.logs cDst (.submitAsk fwd)
              some (l', [(.watchChan cDst, dstAskId.id)], W.obsBuf)
        | _, _, _ => none
  | .clarifyAsk c askId newReq extraPayload =>
      let actor := Actor.agt ag delId
      let prov : Provenance := { root := .human root, chain := chain }
      match assocLookup m.chans c, assocLookup m.asks (c, askId) with
      | some cm, some ask =>
          if ask.status ≠ .openAsk then none
          else if root ≠ ask.requester then none
          else if !(actorHasCap m W.tau actor cm.targetScope Cap.clarifyAsk) then none
          else if !(decide (payloadBytes (.pair ask.payload extraPayload) ≤ W.F.M_pay)) then none
          else
            let (l', _) := appendChanEvent W.logs c (.clarifyAsk askId newReq extraPayload prov)
            some (l', [(.watchChan c, askId.id)], W.obsBuf)
      | _, _ => none
  | .replyAndTriage c askId boundary =>
      let actor := Actor.agt ag delId
      let prov : Provenance := { root := .human root, chain := chain }
      match assocLookup m.chans c, assocLookup m.asks (c, askId) with
      | some cm, some ask =>
          if ask.status ≠ .openAsk then none
          else if !(actorHasCap m W.tau actor cm.targetScope Cap.triageReply) then none
          else if !(validTriageBoundary W.F m W.tau actor ask boundary) then none
          else
            let rep : ReplyRecord := { askId := askId, chan := c, boundary := boundary, prov := prov }
            let (l1, _) := appendChanEvent W.logs c (.replyAsk rep)
            let (l2, seq) := appendWriteEvent l1 cm.targetStream prov (.recordTriage c askId boundary)
            let l3 :=
              match boundary with
              | .floorEscalation w =>
                  appendEscEvent l2 { chan := c, askId := askId, req := ask.req, witness := w, prov := prov }
              | _ => l2
            some (l3, [(.watchStream cm.targetStream, seq)], W.obsBuf)
      | _, _ => none
  | .proposePromotion c propId bundle =>
      let actor := Actor.agt ag delId
      let prov : Provenance := { root := .human root, chain := chain }
      match assocLookup m.chans c with
      | none => none
      | some cm =>
          if bundle.isEmpty || (assocLookup m.proposals (c, propId)).isSome then none
          else if !(canReadBundle m W.tau actor cm.targetScope (bundleRevs bundle)) then none
          else
            let prop : PromotionProposal :=
              { propId := propId, chan := c, proposer := root, bundle := bundle, prov := prov }
            let (l', _) := appendChanEvent W.logs c (.proposePromotion prop)
            some (l', [], W.obsBuf)
  | .approvePromotion c propId bundle =>
      let actor := Actor.agt ag delId
      let prov : Provenance := { root := .human root, chain := chain }
      match assocLookup m.chans c, assocLookup m.proposals (c, propId) with
      | some cm, some prop =>
          if memB (c, propId) m.committedProposals || prop.bundle ≠ bundle then none
          else if !(actorHasCap m W.tau actor cm.targetScope Cap.managePolicy) then none
          else if !(canReadBundle m W.tau actor cm.targetScope (bundleRevs bundle)) then none
          else
            let (l', _) := appendChanEvent W.logs c (.approvePromotion propId bundle root prov)
            some (l', [], W.obsBuf)
      | _, _ => none
  | .commitPromotion c sT propId bundle =>
      let actor := Actor.agt ag delId
      let prov : Provenance := { root := .human root, chain := chain }
      match assocLookup m.chans c, streamScope m sT with
      | some cm, some scpT =>
          let bRevs := bundleRevs bundle
          if bundle.isEmpty || scpT ≠ cm.targetScope then none
          else if !(canWriteStream m W.tau actor sT) then none
          else if !(canReadBundle m W.tau actor scpT bRevs) then none
          else if !(govSatisfied m scpT c propId bundle) then none
          else if !(depsClosedForTarget m scpT bRevs) then none
          else
            let isPub := decide (scopeVis m scpT = some .pub)
            let (l1, tgts) := bundle.foldl (fun (accL, accT) (sym, r) =>
              let (lNext, seq) := appendWriteEvent accL sT prov (.reanchorRev r isPub (some sym))
              (lNext, accT ++ [(.watchStream sT, seq)])
            ) (W.logs, [])
            let (l2, _) := appendChanEvent l1 c (.commitPromotion propId bundle prov)
            some (l2, tgts, W.obsBuf)
      | _, _ => none
  | .updatePolicy scp upd =>
      let actor := Actor.agt ag delId
      let prov : Provenance := { root := .human root, chain := chain }
      match scopeControlStream m scp with
      | none => none
      | some cs =>
          if actorHasCap m W.tau actor scp Cap.managePolicy then
            let (l', _) := appendWriteEvent W.logs cs prov (.updatePolicy upd)
            some (l', [], W.obsBuf)
          else none
  | .readFact s k =>
      let actor := Actor.agt ag delId
      match latestVisibleFact m W.tau actor s k with
      | none => none
      | some (_, v) => some (W.logs, [], appendObs W.obsBuf root (.obsFact s k v))
  | .resolveSymbol v sym =>
      let actor := Actor.agt ag delId
      let res := resolveView m W.tau actor v sym none
      some (W.logs, [], appendObs W.obsBuf root (.obsResolve v sym res))
  | .runQuery q =>
      let actor := Actor.agt ag delId
      let val := evalQuery m W.tau actor q
      some (W.logs, [], appendObs W.obsBuf root (.obsQuery val))
  | .inspectInventory v =>
      let actor := Actor.agt ag delId
      match exportInventory m W.tau actor v with
      | none => none
      | some inv => some (W.logs, [], appendObs W.obsBuf root (.obsInventory v inv))
  | .invokeTool revId h freshIds =>
      let actor := Actor.agt ag delId
      let prov : Provenance := { root := .human root, chain := chain }
      if !(canReadRev m W.tau actor revId) then none
      else
        match assocLookup m.revs revId with
        | some revRec =>
            match revRec.payload with
            | .code prog =>
                match execProg W.F m W.tau actor root h W.E prog with
                | none => none
                | some effects =>
                    match applyStagedEffects m actor root prov W.logs freshIds effects with
                    | none => none
                    | some (l', tgts) => some (l', tgts, W.obsBuf)
            | _ => none
        | none => none

def watchTargetAllowed (m : MatState) (p : HumanId) : WatchTarget → Bool
  | .watchStream s =>
      match streamScope m s with
      | some scp => canReadScopeHuman m p scp
      | none => false
  | .watchChan c =>
      match assocLookup m.chans c with
      | some cm => isSteward m cm.targetScope p || canReadScopeHuman m p cm.targetScope
      | none => false

def watchModeAllowed (m : MatState) (p : HumanId) : WatchMode → Bool
  | .pullOnly | .notifyOnChange => true
  | .autoReact _ d => isAncestorDelAux m.delegations.length m d (.hum p)

def canVouchBySession (m : MatState) (p : HumanId) (meth : Option MethodHash) : Bool :=
  if isSteward m m.rootIds.scp p then
    passesAdminLogin m m.rootIds.scp meth
  else
    isAdmittedPrincipal m p

def localBindAllowed (m : MatState) (τ : Tick) (p : HumanId) (sc : ScopeState) : LocalBind → Bool
  | .override r =>
      canReadBundle m τ (.hum p) sc.scopeId [r] &&
      (!(isNonPrivateVis sc.vis) || revsClosedWithoutReanchor m sc.scopeId [r])
  | .suppress | .inherit => true

/-! ## Computable Small-Step Transition Function `execStep` (M13) -/

def execExtAct (W : World) (m : MatState) : ExtAct → Option World
  | .enrollPrincipal caller pFresh bind recAnchor vouchOpt =>
      if isEnrolled m pFresh then none
      else if !(validCredBindForHuman W.F pFresh bind) then none
      else if !(validHumRecForHuman W.F pFresh recAnchor) then none
      else
        match assocLookup m.scopes W.F.root.scp with
        | none => none
        | some rootSc =>
            let okAdmit : Bool :=
              match rootSc.enrollPolicy.mode with
              | .openEnroll => true
              | .vouchedInvite =>
                  match vouchOpt with
                  | some v =>
                      decide (v ≠ pFresh) &&
                      memB v ((assocLookup m.vouched pFresh).getD []) &&
                      isAdmittedPrincipal m v
                  | none => false
              | .stewardApproved =>
                  memB pFresh m.approvedEnrolls
            let okCaller : Bool :=
              match caller with
              | .human p => decide (p = pFresh)
              | .scopeCustodian scp => decide (scp = W.F.root.scp)
              | .humCustodian _ => false
            if okAdmit && okCaller then
              let prov : Provenance :=
                match caller with
                | .scopeCustodian scp => { root := .scopeRecovery scp, chain := [] }
                | _ => { root := .human pFresh, chain := [] }
              some { W with logs := appendAuthEvent W.logs (.enrollPrincipal pFresh bind recAnchor prov) }
            else none
  | .vouchPrincipal sid target =>
      match activeHumanSession m W.tau sid with
      | none => none
      | some (p, meth) =>
          if p = target || !(canVouchBySession m p meth) then none
          else
            let prov : Provenance := { root := .human p, chain := [] }
            some { W with logs := appendAuthEvent W.logs (.vouchPrincipal p target prov) }
  | .approveEnroll sid target =>
      match canAdminScopeBySession m W.tau sid W.F.root.scp with
      | none => none
      | some prov =>
          match prov.root with
          | .human p => some { W with logs := appendAuthEvent W.logs (.approveEnroll p target prov) }
          | .scopeRecovery _ =>
              some { W with logs := appendAuthEvent W.logs (.approveEnroll ⟨0⟩ target prov) }
          | _ => none
  | .login caller p bind proof newSid ttl =>
      if ttl = 0 || (assocLookup m.sessions newSid).isSome then none
      else
        let binds := (assocLookup m.creds p).getD []
        if !(memB bind binds) then none
        else if !(possesses caller proof) then none
        else if !(W.F.verify bind.verifier bind.cfg bind.key proof) then none
        else
          let sess : SessionRecord :=
            { sid := newSid
              owner := .human p
              scopeRestriction := none
              methodHash := some bind.methodHash
              expiresAt := W.tau + ttl }
          some { W with logs := appendAuthEvent W.logs (.openSession sess) }
  | .bindCred sid newBind =>
      match activeHumanSession m W.tau sid with
      | none => none
      | some (p, _) =>
          if validCredBindForHuman W.F p newBind then
            let prov : Provenance := { root := .human p, chain := [] }
            some { W with logs := appendAuthEvent W.logs (.bindCred p newBind prov) }
          else none
  | .revokeCred sid oldBind =>
      match activeHumanSession m W.tau sid with
      | none => none
      | some (p, _) =>
          let prov : Provenance := { root := .human p, chain := [] }
          some { W with logs := appendAuthEvent W.logs (.revokeCred p oldBind prov) }
  | .recoverScope caller scp proof repair =>
      match assocLookup m.scopeRecs scp, scopeControlStream m scp with
      | some anc, some cs =>
          if !(possesses caller proof) then none
          else if !(W.F.verify anc.verifier anc.cfg anc.key proof) then none
          else
            let prov : Provenance := { root := .scopeRecovery scp, chain := [] }
            let l1 :=
              match repair.newCatalogEntry with
              | some (lbl, desc) =>
                  if scp = W.F.root.scp then
                    (appendWriteEvent W.logs W.F.root.str prov (.publishAuthCatalog lbl desc)).1
                  else W.logs
              | none => W.logs
            let l2 :=
              match repair.newStewards with
              | some st => (appendWriteEvent l1 cs prov (.updatePolicy (.setStewards st))).1
              | none => l1
            let l3 :=
              match repair.newAdm with
              | some adm => (appendWriteEvent l2 cs prov (.updatePolicy (.setAdminLoginMethods adm))).1
              | none => l2
            let l4 :=
              match repair.newEnrollPolicy with
              | some ep =>
                  if scp = W.F.root.scp then
                    (appendWriteEvent l3 cs prov (.updatePolicy (.setEnrollPolicy ep))).1
                  else l3
              | none => l3
            match repair.openRecoverySess with
            | none => some { W with logs := l4 }
            | some (recSid, ttl) =>
                if ttl = 0 || (assocLookup m.sessions recSid).isSome then none
                else
                  let recSess : SessionRecord :=
                    { sid := recSid
                      owner := .recAnchor scp
                      scopeRestriction := some scp
                      methodHash := none
                      expiresAt := W.tau + ttl }
                  some { W with logs := appendAuthEvent l4 (.openSession recSess) }
      | _, _ => none
  | .rotateScopeRecovery caller scp proofOld newAnchorOpt proofNewOpt =>
      match assocLookup m.scopeRecs scp with
      | none => none
      | some curAnc =>
          if !(possesses caller proofOld) then none
          else if !(W.F.verify curAnc.verifier curAnc.cfg curAnc.key proofOld) then none
          else
            let prov : Provenance := { root := .scopeRecovery scp, chain := [] }
            match newAnchorOpt, proofNewOpt with
            | none, _ =>
                -- Root scope recovery anchor can never be removed (O3, P19).
                if scp = W.F.root.scp then none
                else some { W with logs := appendAuthEvent W.logs (.rotateScopeRecovery scp none prov) }
            | some newAnc, some proofNew =>
                if !(validScopeRecForScope W.F scp newAnc) then none
                else if !(possesses caller proofNew) then none
                else if !(W.F.verify newAnc.verifier newAnc.cfg newAnc.key proofNew) then none
                else
                  some { W with logs := appendAuthEvent W.logs (.rotateScopeRecovery scp (some newAnc) prov) }
            | some _, none => none
  | .recoverPrincipal caller p proof newBind =>
      match assocLookup m.humRecs p with
      | none => none
      | some anc =>
          if !(possesses caller proof) then none
          else if !(W.F.verify anc.verifier anc.cfg anc.key proof) then none
          else if !(validCredBindForHuman W.F p newBind) then none
          else
            let prov : Provenance := { root := .humRecovery p, chain := [] }
            some { W with logs := appendAuthEvent W.logs (.bindCred p newBind prov) }
  | .clockTick =>
      -- Advances logical clock in Λ_auth; strictly injects 0 reaction fuel (P43, O13).
      some { W with logs := appendAuthEvent W.logs .clockTick, tau := W.tau + 1 }
  | .createBundle sid ids vis initEdges promoGov quotaDef fuelBudget scopeRecOpt =>
      match activeHumanSession m W.tau sid with
      | none => none
      | some (p, _) =>
          let allFresh :=
            !(streamExists m ids.str) && !(scopeExists m ids.scp) &&
            !(viewExists m ids.vw) && !(chanExists m ids.ch)
          let okScopeRec :=
            match scopeRecOpt with
            | none => true
            | some anc => validScopeRecForScope W.F ids.scp anc
          if !(allFresh && okScopeRec) then none
          else
            let prov : Provenance := { root := .human p, chain := [] }
            let ev : WriteEvent :=
              { seq := 0
                prov := prov
                payload := .initBundle ids.scp p vis ids.vw initEdges ids.ch [p]
                             promoGov quotaDef (min fuelBudget W.F.B_max) none }
            let l1 : Logs :=
              { W.logs with
                writeLogs := assocSet W.logs.writeLogs ids.str [ev]
                inLogs := assocSet W.logs.inLogs ids.ch [] }
            let l2 :=
              match scopeRecOpt with
              | none => l1
              | some anc => appendAuthEvent l1 (.initScopeRecovery ids.scp anc)
            some { W with logs := l2 }
  | .createExtraStream sid scp newStream =>
      match activeHumanSession m W.tau sid with
      | none => none
      | some (p, meth) =>
          if streamExists m newStream || !(scopeExists m scp) then none
          else if !(isSteward m scp p && passesAdminLogin m scp meth) then none
          else
            let prov : Provenance := { root := .human p, chain := [] }
            let ev : WriteEvent := { seq := 0, prov := prov, payload := .initExtraStream scp }
            some { W with logs := { W.logs with writeLogs := assocSet W.logs.writeLogs newStream [ev] } }
  | .createViewOnStream sid s newView edges =>
      match activeHumanSession m W.tau sid, streamScope m s with
      | some (p, meth), some scp =>
          if viewExists m newView then none
          else if !(isSteward m scp p && passesAdminLogin m scp meth) then none
          else
            let prov : Provenance := { root := .human p, chain := [] }
            let (l', _) := appendWriteEvent W.logs s prov (.createView newView scp edges)
            some { W with logs := l' }
      | _, _ => none
  | .appendFact sid s k v fuelAllocs =>
      match activeHumanSession m W.tau sid, streamScope m s with
      | some (p, meth), some scp =>
          if !(isSteward m scp p && passesAdminLogin m scp meth) then none
          else
            let prov : Provenance := { root := .human p, chain := [] }
            let (l', seq) := appendWriteEvent W.logs s prov (.appendFact k v)
            let tgts := [(WatchTarget.watchStream s, seq)]
            let cap := scopeFuelBudget m scp
            match buildReactEnvs m tgts cap fuelAllocs with
            | none => none
            | some newReacts =>
                some { W with
                  logs := l'
                  qNotify := W.qNotify ++ buildNotifyEnvs m tgts
                  qReact := W.qReact ++ newReacts }
      | _, _ => none
  | .publishRev sid s r payload directDeps bindSym fuelAllocs =>
      match activeHumanSession m W.tau sid, streamScope m s with
      | some (p, meth), some scp =>
          match assocLookup m.scopes scp with
          | none => none
          | some sc =>
              if revExists m r then none
              else if !(isSteward m scp p && passesAdminLogin m scp meth) then none
              else if !(isDirectCommitGov sc.promoGov) then none
              else if !(canReadBundle m W.tau (.hum p) scp directDeps) then none
              else if isNonPrivateVis sc.vis && !(revsClosedWithoutReanchor m scp directDeps) then none
              else
                let prov : Provenance := { root := .human p, chain := [] }
                let isPub := decide (scopeVis m scp = some .pub)
                let (l', seq) := appendWriteEvent W.logs s prov (.publishRev r payload directDeps isPub bindSym)
                let tgts := [(WatchTarget.watchStream s, seq)]
                let cap := scopeFuelBudget m scp
                match buildReactEnvs m tgts cap fuelAllocs with
                | none => none
                | some newReacts =>
                    some { W with
                      logs := l'
                      qNotify := W.qNotify ++ buildNotifyEnvs m tgts
                      qReact := W.qReact ++ newReacts }
      | _, _ => none
  | .publishAuthCatalog sid label desc =>
      match canAdminScopeBySession m W.tau sid W.F.root.scp with
      | none => none
      | some prov =>
          let (l', _) := appendWriteEvent W.logs W.F.root.str prov (.publishAuthCatalog label desc)
          some { W with logs := l' }
  | .publishChannel sid v ch cursor =>
      match activeHumanSession m W.tau sid, assocLookup m.views v with
      | some (p, meth), some vm =>
          if !(isSteward m vm.scopeId p && passesAdminLogin m vm.scopeId meth) then none
          -- Floor cursor clamping: never points into an uncommitted future (P13, O8).
          else if !(decide (cursor ≤ streamLen m vm.localStream)) then none
          else
            let prov : Provenance := { root := .human p, chain := [] }
            let (l', _) := appendWriteEvent W.logs vm.localStream prov (.publishChannel ch cursor)
            some { W with logs := l' }
      | _, _ => none
  | .setLocalBind sid v sym bind =>
      match activeHumanSession m W.tau sid, assocLookup m.views v with
      | some (p, meth), some vm =>
          match assocLookup m.scopes vm.scopeId with
          | none => none
          | some sc =>
              if !(isSteward m vm.scopeId p && passesAdminLogin m vm.scopeId meth) then none
              else if !(isDirectCommitGov sc.promoGov) then none
              else if !(localBindAllowed m W.tau p sc bind) then none
              else
                let prov : Provenance := { root := .human p, chain := [] }
                let (l', _) := appendWriteEvent W.logs vm.localStream prov (.setLocalBind sym bind)
                some { W with logs := l' }
      | _, _ => none
  | .addDepEdge sid v target bind =>
      match activeHumanSession m W.tau sid, assocLookup m.views v with
      | some (p, meth), some vm =>
          if !(viewExists m target) then none
          else if !(isSteward m vm.scopeId p && passesAdminLogin m vm.scopeId meth) then none
          else
            -- Lock-free local commit: no global acyclicity lock (C3, P12).
            let prov : Provenance := { root := .human p, chain := [] }
            let (l', _) := appendWriteEvent W.logs vm.localStream prov (.addDepEdge v target bind)
            some { W with logs := l' }
      | _, _ => none
  | .removeDepEdge sid v target =>
      match activeHumanSession m W.tau sid, assocLookup m.views v with
      | some (p, meth), some vm =>
          if !(isSteward m vm.scopeId p && passesAdminLogin m vm.scopeId meth) then none
          else
            let prov : Provenance := { root := .human p, chain := [] }
            let (l', _) := appendWriteEvent W.logs vm.localStream prov (.removeDepEdge v target)
            some { W with logs := l' }
      | _, _ => none
  | .updatePolicy sid scp upd =>
      match canAdminScopeBySession m W.tau sid scp, scopeControlStream m scp with
      | some prov, some cs =>
          let (l', _) := appendWriteEvent W.logs cs prov (.updatePolicy upd)
          some { W with logs := l' }
      | _, _ => none
  | .grantAccess sid scp target grantCut =>
      match activeHumanSession m W.tau sid, scopeControlStream m scp with
      | some (p, meth), some cs =>
          if isSteward m scp p && passesAdminLogin m scp meth then
            let prov : Provenance := { root := .human p, chain := [] }
            let resolved := resolveGrantCut m m.rawWriteLogs scp cs grantCut
            let (l', _) := appendWriteEvent W.logs cs prov (.grantAccess target resolved)
            some { W with logs := l' }
          else none
      | _, _ => none
  | .revokeAccess sid scp target =>
      match activeHumanSession m W.tau sid, scopeControlStream m scp with
      | some (p, meth), some cs =>
          if isSteward m scp p && passesAdminLogin m scp meth then
            let prov : Provenance := { root := .human p, chain := [] }
            let (l', _) := appendWriteEvent W.logs cs prov (.revokeAccess target)
            some { W with logs := l' }
          else none
      | _, _ => none
  | .addGroupMember sid scp member grantCut =>
      match activeHumanSession m W.tau sid, scopeControlStream m scp with
      | some (p, meth), some cs =>
          if isSteward m scp p && passesAdminLogin m scp meth then
            let prov : Provenance := { root := .human p, chain := [] }
            let resolved := resolveGrantCut m m.rawWriteLogs scp cs grantCut
            let (l', _) := appendWriteEvent W.logs cs prov (.addGroupMember member resolved)
            some { W with logs := l' }
          else none
      | _, _ => none
  | .removeGroupMember sid scp member =>
      match activeHumanSession m W.tau sid, scopeControlStream m scp with
      | some (p, meth), some cs =>
          if isSteward m scp p && passesAdminLogin m scp meth then
            let prov : Provenance := { root := .human p, chain := [] }
            let (l', _) := appendWriteEvent W.logs cs prov (.removeGroupMember member)
            some { W with logs := l' }
          else none
      | _, _ => none
  | .grantDelegation sid delId grantee caps life expiresAt =>
      match activeHumanSession m W.tau sid with
      | none => none
      | some (p, meth) =>
          if (lookupDel m delId).isSome then none
          else
            let okCaps := caps.all (fun (scp, cs) =>
              subsetB cs (humanRights m p scp) && sessionCanExerciseCaps m scp meth cs)
            if okCaps then
              let del : Delegation :=
                { delId := delId, grantor := .hum p, grantee := grantee,
                  parent := none, caps := caps, life := life, expiresAt := expiresAt }
              some { W with logs := appendAuthEvent W.logs (.grantDelegation del) }
            else none
  | .revokeDelegation sid targetDelId =>
      match activeHumanSession m W.tau sid with
      | none => none
      | some (p, meth) =>
          if canRevokeDelegationHumanSession m W.tau p meth targetDelId then
            let prov : Provenance := { root := .human p, chain := [] }
            some { W with logs := appendAuthEvent W.logs (.revokeDelegation targetDelId prov) }
          else none
  | .registerWatch sid wid target mode =>
      match activeHumanSession m W.tau sid with
      | none => none
      | some (p, _) =>
          if m.watches.any (fun w => decide (w.wid = wid)) then none
          else if !(watchTargetAllowed m p target && watchModeAllowed m p mode) then none
          else
            let sub : WatchSub :=
              match mode with
              | .autoReact a d => { wid := wid, subscriber := .agt a d, target := target, mode := mode }
              | _ => { wid := wid, subscriber := .hum p, target := target, mode := mode }
            some { W with logs := appendAuthEvent W.logs (.registerWatch sub) }
  | .submitAsk sid c askId vis req payload fuelAllocs =>
      match activeHumanSession m W.tau sid, assocLookup m.chans c with
      | some (p, _), some cm =>
          if (assocLookup m.asks (c, askId)).isSome then none
          else if !(decide (payloadBytes payload ≤ W.F.M_pay)) then none
          else if !(decide (openAskCount m c p < effectiveQuota m cm.targetScope p)) then none
          else
            let prov : Provenance := { root := .human p, chain := [] }
            let ask : AskRecord :=
              { askId := askId, chan := c, requester := p, prov := prov,
                vis := vis, req := req, payload := payload, parentRef := none, status := .openAsk }
            let (l', _) := appendChanEvent W.logs c (.submitAsk ask)
            let tgts := [(WatchTarget.watchChan c, askId.id)]
            let cap := scopeFuelBudget m cm.targetScope
            match buildReactEnvs m tgts cap fuelAllocs with
            | none => none
            | some newReacts =>
                some { W with
                  logs := l'
                  qNotify := W.qNotify ++ buildNotifyEnvs m tgts
                  qReact := W.qReact ++ newReacts }
      | _, _ => none
  | .forwardAsk sid cSrc srcAskId cDst dstAskId vis attemptedReq fuelAllocs =>
      if cSrc = cDst then none
      else
        match activeHumanSession m W.tau sid with
        | none => none
        | some (p, meth) =>
            match assocLookup m.chans cSrc with
            | none => none
            | some srcCm =>
                match assocLookup m.asks (cSrc, srcAskId) with
                | none => none
                | some orig =>
                    match assocLookup m.chans cDst with
                    | none => none
                    | some dstCm =>
                        let authorizedForwarder : Bool :=
                          (isSteward m srcCm.targetScope p && passesAdminLogin m srcCm.targetScope meth) ||
                          decide (p = orig.requester)
                        if orig.status ≠ .openAsk then none
                        else if (assocLookup m.asks (cDst, dstAskId)).isSome then none
                        -- Immutable ForwardAsk req lock (P29, M9.2, H9) + non-widening visibility.
                        else if attemptedReq ≠ orig.req then none
                        else if !(visLeq vis orig.vis) then none
                        else if !authorizedForwarder then none
                        else if !(canReadAsk m W.tau (.hum p) cSrc orig) then none
                        else if !(decide (payloadBytes orig.payload ≤ W.F.M_pay)) then none
                        -- Charge forwarder p's own quota on cDst (never starving orig.requester).
                        else if !(decide (openAskCount m cDst p < effectiveQuota m dstCm.targetScope p)) then none
                        else
                          let prov : Provenance := { root := .human p, chain := [] }
                          let fwd : AskRecord :=
                            { askId := dstAskId, chan := cDst, requester := orig.requester, prov := prov,
                              vis := vis, req := orig.req, payload := orig.payload,
                              parentRef := some (cSrc, srcAskId), status := .openAsk }
                          let (l', _) := appendChanEvent W.logs cDst (.submitAsk fwd)
                          let tgts := [(WatchTarget.watchChan cDst, dstAskId.id)]
                          let cap := scopeFuelBudget m dstCm.targetScope
                          match buildReactEnvs m tgts cap fuelAllocs with
                          | none => none
                          | some newReacts =>
                              some { W with
                                logs := l'
                                qNotify := W.qNotify ++ buildNotifyEnvs m tgts
                                qReact := W.qReact ++ newReacts }
  | .clarifyAsk sid c askId newReq extraPayload fuelAllocs =>
      match activeHumanSession m W.tau sid, assocLookup m.chans c, assocLookup m.asks (c, askId) with
      | some (p, _), some cm, some ask =>
          if ask.status ≠ .openAsk then none
          -- Requester-only clarification (P29, M9.2, H5, H9) + cumulative payload bound.
          else if p ≠ ask.requester then none
          else if !(decide (payloadBytes (.pair ask.payload extraPayload) ≤ W.F.M_pay)) then none
          else
            let prov : Provenance := { root := .human p, chain := [] }
            let (l', _) := appendChanEvent W.logs c (.clarifyAsk askId newReq extraPayload prov)
            let tgts := [(WatchTarget.watchChan c, askId.id)]
            let cap := scopeFuelBudget m cm.targetScope
            match buildReactEnvs m tgts cap fuelAllocs with
            | none => none
            | some newReacts =>
                some { W with
                  logs := l'
                  qNotify := W.qNotify ++ buildNotifyEnvs m tgts
                  qReact := W.qReact ++ newReacts }
      | _, _, _ => none
  | .replyAndTriage sid c askId boundary =>
      match activeHumanSession m W.tau sid, assocLookup m.chans c, assocLookup m.asks (c, askId) with
      | some (p, meth), some cm, some ask =>
          if ask.status ≠ .openAsk then none
          else if !(isSteward m cm.targetScope p && passesAdminLogin m cm.targetScope meth) then none
          else if !(validTriageBoundary W.F m W.tau (.hum p) ask boundary) then none
          else
            let prov : Provenance := { root := .human p, chain := [] }
            let rep : ReplyRecord := { askId := askId, chan := c, boundary := boundary, prov := prov }
            let (l1, _) := appendChanEvent W.logs c (.replyAsk rep)
            let (l2, _) := appendWriteEvent l1 cm.targetStream prov (.recordTriage c askId boundary)
            let l3 :=
              match boundary with
              | .floorEscalation w =>
                  appendEscEvent l2 { chan := c, askId := askId, req := ask.req, witness := w, prov := prov }
              | _ => l2
            some { W with logs := l3 }
      | _, _, _ => none
  | .proposePromotion sid c propId bundle =>
      match activeHumanSession m W.tau sid, assocLookup m.chans c with
      | some (p, _), some cm =>
          if bundle.isEmpty || (assocLookup m.proposals (c, propId)).isSome then none
          else if !(canReadBundle m W.tau (.hum p) cm.targetScope (bundleRevs bundle)) then none
          else
            let prov : Provenance := { root := .human p, chain := [] }
            let prop : PromotionProposal :=
              { propId := propId, chan := c, proposer := p, bundle := bundle, prov := prov }
            let (l', _) := appendChanEvent W.logs c (.proposePromotion prop)
            some { W with logs := l' }
      | _, _ => none
  | .approvePromotion sid c propId bundle =>
      match activeHumanSession m W.tau sid, assocLookup m.chans c, assocLookup m.proposals (c, propId) with
      | some (p, meth), some cm, some prop =>
          if memB (c, propId) m.committedProposals || prop.bundle ≠ bundle then none
          else if !(isSteward m cm.targetScope p && passesAdminLogin m cm.targetScope meth) then none
          else if !(canReadBundle m W.tau (.hum p) cm.targetScope (bundleRevs bundle)) then none
          else
            let prov : Provenance := { root := .human p, chain := [] }
            let (l', _) := appendChanEvent W.logs c (.approvePromotion propId bundle p prov)
            some { W with logs := l' }
      | _, _, _ => none
  | .recordCheckPass sid c propId bundle pred =>
      match activeHumanSession m W.tau sid, assocLookup m.chans c, assocLookup m.proposals (c, propId) with
      | some (p, meth), some cm, some prop =>
          if memB (c, propId) m.committedProposals || prop.bundle ≠ bundle then none
          else if !(isSteward m cm.targetScope p && passesAdminLogin m cm.targetScope meth) then none
          else
            let prov : Provenance := { root := .human p, chain := [] }
            let (l', _) := appendChanEvent W.logs c (.recordCheckPass propId bundle pred prov)
            some { W with logs := l' }
      | _, _, _ => none
  | .commitPromotion sid c sT propId bundle fuelAllocs =>
      match activeHumanSession m W.tau sid, assocLookup m.chans c, streamScope m sT with
      | some (p, meth), some cm, some scpT =>
          let bRevs := bundleRevs bundle
          if bundle.isEmpty || scpT ≠ cm.targetScope then none
          else if !(isSteward m scpT p && passesAdminLogin m scpT meth) then none
          else if !(canReadBundle m W.tau (.hum p) scpT bRevs) then none
          else if !(govSatisfied m scpT c propId bundle) then none
          else if !(depsClosedForTarget m scpT bRevs) then none
          else
            let prov : Provenance := { root := .human p, chain := [] }
            let isPub := decide (scopeVis m scpT = some .pub)
            let (l1, tgts) := bundle.foldl (fun (accL, accT) (sym, r) =>
              let (lNext, seq) := appendWriteEvent accL sT prov (.reanchorRev r isPub (some sym))
              (lNext, accT ++ [(.watchStream sT, seq)])
            ) (W.logs, [])
            let (l2, _) := appendChanEvent l1 c (.commitPromotion propId bundle prov)
            let cap := scopeFuelBudget m scpT
            match buildReactEnvs m tgts cap fuelAllocs with
            | none => none
            | some newReacts =>
                some { W with
                  logs := l2
                  qNotify := W.qNotify ++ buildNotifyEnvs m tgts
                  qReact := W.qReact ++ newReacts }
      | _, _, _ => none
  | .readFact sid s k =>
      match activeHumanSession m W.tau sid with
      | none => none
      | some (p, _) =>
          match latestVisibleFact m W.tau (.hum p) s k with
          | none => none
          | some (_, v) => some { W with obsBuf := appendObs W.obsBuf p (.obsFact s k v) }
  | .readAsk sid c askId =>
      match activeHumanSession m W.tau sid, assocLookup m.asks (c, askId) with
      | some (p, _), some ask =>
          if canReadAsk m W.tau (.hum p) c ask then
            some { W with obsBuf := appendObs W.obsBuf p (.obsAsk c ask) }
          else none
      | _, _ => none
  | .readReplies sid c askId =>
      match activeHumanSession m W.tau sid, assocLookup m.asks (c, askId) with
      | some (p, _), some ask =>
          if canReadAsk m W.tau (.hum p) c ask then
            let reps := (assocLookup m.replies (c, askId)).getD []
            let obs := reps.map (Observation.obsReply c)
            some { W with obsBuf := appendObsList W.obsBuf p obs }
          else none
      | _, _ => none
  | .resolveSymbol sid v sym =>
      match activeHumanSession m W.tau sid with
      | none => none
      | some (p, _) =>
          let res := resolveView m W.tau (.hum p) v sym none
          some { W with obsBuf := appendObs W.obsBuf p (.obsResolve v sym res) }
  | .runQuery sid q =>
      match activeHumanSession m W.tau sid with
      | none => none
      | some (p, _) =>
          let val := evalQuery m W.tau (.hum p) q
          some { W with obsBuf := appendObs W.obsBuf p (.obsQuery val) }
  | .inspectInventory sid v =>
      match activeHumanSession m W.tau sid with
      | none => none
      | some (p, _) =>
          match exportInventory m W.tau (.hum p) v with
          | none => none
          | some inv => some { W with obsBuf := appendObs W.obsBuf p (.obsInventory v inv) }
  | .invokeTool sid revId h freshIds fuelAllocs =>
      match activeHumanSession m W.tau sid with
      | none => none
      | some (p, meth) =>
          let actor := Actor.hum p
          if !(canReadRev m W.tau actor revId) then none
          else if !(capHandlePassesAdminLogin m meth h) then none
          else
            match assocLookup m.revs revId with
            | some revRec =>
                match revRec.payload with
                | .code prog =>
                    match execProg W.F m W.tau actor p h W.E prog with
                    | none => none
                    | some effects =>
                        let prov : Provenance := { root := .human p, chain := [] }
                        match applyStagedEffects m actor p prov W.logs freshIds effects with
                        | none => none
                        | some (l', tgts) =>
                            let m' := fold W.F l'
                            let cap := maxTargetBudget m' tgts
                            match buildReactEnvs m' tgts cap fuelAllocs with
                            | none => none
                            | some newReacts =>
                                some { W with
                                  logs := l'
                                  qNotify := W.qNotify ++ buildNotifyEnvs m' tgts
                                  qReact := W.qReact ++ newReacts }
                | _ => none
            | none => none
  | .unsolicitedExtTrigger π arg obsStream factKey fuelAllocs =>
      match streamScope m obsStream with
      | none => none
      | some scp =>
          match assocLookup m.scopes scp with
          | none => none
          | some sc =>
              if !(memB π W.F.piIO && memB π sc.extGrantPolicy) then none
              else
                let vObs := W.E π arg
                let prov : Provenance := { root := .scopeRecovery scp, chain := [] }
                let (l', seq) := appendWriteEvent W.logs obsStream prov (.attestedExtObs π arg vObs factKey)
                let tgts := [(WatchTarget.watchStream obsStream, seq)]
                let cap := scopeFuelBudget m scp
                match buildReactEnvs m tgts cap fuelAllocs with
                | none => none
                | some newReacts =>
                    some { W with
                      logs := l'
                      qNotify := W.qNotify ++ buildNotifyEnvs m tgts
                      qReact := W.qReact ++ newReacts }
  | .forgeExtObs _ _ _ _ _ =>
      -- Unconditionally refused (P39, O1).
      none
  | .agentFuelAttempt _ _ _ _ _ =>
      -- Agents cannot fire fuel-injecting ExtActs (P43, O13).
      none
  | .mutateExtWorld E' =>
      -- Changes external environment E only; 0 fuel, logs untouched (C1, O1, O13).
      some { W with E := E' }
  | .recordFloorObstruction obsId c askId req reason =>
      -- Guarded strictly by immutable F.floorObstructed(req) = true (no post-genesis oracle, O11).
      if m.obstructions.any (fun o => decide (o.obsId = obsId)) then none
      else if !(W.F.floorObstructed req) then none
      else
        match assocLookup m.asks (c, askId) with
        | none => none
        | some ask =>
            if ask.req ≠ req then none
            else
              let obs : FloorObstruction :=
                { obsId := obsId, boundChan := c, boundAskId := askId, boundReq := req, reason := reason }
              some { W with logs := appendAuthEvent W.logs (.recordFloorObstruction obs) }

def execAutoAct (W : World) (m : MatState) : AutoAct → Option World
  | .execReactAgent idx act fuelAllocs =>
      match W.qReact[idx]? with
      | none => none
      | some env =>
          if env.fuel = 0 then none
          else
            match reactEnvAuthorized m W.tau env with
            | none => none
            | some (root, effR, chain) =>
                match execAgentAction W m env.agentId env.agentDelId root effR chain act with
                | none => none
                | some (l1, tgts, obs') =>
                    -- Record ancestor usage across all links in `chain` (P41, M6.3, O12).
                    let l2 := appendAuthEvent l1 (.recordDelUse chain)
                    let m' := fold W.F l2
                    -- Strict linear descent AND uniform post-effect per-scope fuel budget (M12.4, O13).
                    match buildReactEnvs m' tgts (env.fuel - 1) fuelAllocs with
                    | none => none
                    | some newReacts =>
                        some { W with
                          logs := l2
                          qNotify := W.qNotify ++ buildNotifyEnvs m' tgts
                          qReact := removeAt W.qReact idx ++ newReacts
                          obsBuf := obs' }
  | .dropStaleReact idx =>
      match W.qReact[idx]? with
      | none => none
      | some env =>
          if env.fuel = 0 then none
          else
            match reactEnvAuthorized m W.tau env with
            | some _ => none
            | none => some { W with qReact := removeAt W.qReact idx }

def extractStreamEventVal (evs : List WriteEvent) (seq : Nat) : Option Val :=
  match evs.find? (fun e => decide (e.seq = seq)) with
  | none => none
  | some ev =>
      match ev.payload with
      | .appendFact _ v => some v
      | .attestedExtObs _ _ obs _ => some obs
      | _ => none

def execDeliverAct (W : World) (m : MatState) : DeliverAct → Option World
  | .deliverWatchNotify idx =>
      match W.qNotify[idx]? with
      | none => none
      | some env =>
          let q' := removeAt W.qNotify idx
          let obs' :=
            match env.target with
            | .watchStream s =>
                if canReadFactHuman m env.subscriber s env.eventSeq then
                  let evs := (assocLookup m.rawWriteLogs s).getD []
                  let valOpt := extractStreamEventVal evs env.eventSeq
                  appendObs W.obsBuf env.subscriber (.obsWatchStream s env.eventSeq valOpt)
                else W.obsBuf
            | .watchChan c =>
                match assocLookup m.asks (c, ⟨env.eventSeq⟩) with
                | some ask =>
                    if canReadAsk m W.tau (.hum env.subscriber) c ask then
                      appendObs W.obsBuf env.subscriber (.obsWatchChan c ask.askId)
                    else W.obsBuf
                | none => W.obsBuf
          some { W with qNotify := q', obsBuf := obs' }

/-- Exact computable small-step transition function powering Gear 4A & Gear 4B (M13). -/
def execStep (W : World) (a : Act) : Option World :=
  let m := fold W.F W.logs
  match a with
  | .ext ea => execExtAct W m ea
  | .auto aa => execAutoAct W m aa
  | .deliver da => execDeliverAct W m da

/-- Relational step defined directly as `execStep W a = some W'` (zero model drift). -/
def step (W : World) (a : Act) (W' : World) : Prop :=
  execStep W a = some W'

/-- Reachability closure `W₀ →* W`. -/
inductive Reachable : World → World → Prop where
  | refl (W : World) : Reachable W W
  | tail {W₀ W₁ W₂ : World} {a : Act} :
      Reachable W₀ W₁ → step W₁ a W₂ → Reachable W₀ W₂

/-! ## Foundational Structural Lemmas -/

theorem step_deterministic {W W₁ W₂ : World} {a : Act}
    (h1 : step W a W₁) (h2 : step W a W₂) : W₁ = W₂ := by
  unfold step at h1 h2
  rw [h1] at h2
  exact Option.some.inj h2

theorem step_preserves_F {W W' : World} {a : Act} (h : step W a W') :
    W'.F = W.F := by
  unfold step execStep at h
  cases a with
  | ext ea =>
    cases ea <;> dsimp only [execExtAct] at h <;>
      repeat (first | (injection h with hEq; subst hEq; rfl) | (cases h) | split at h)
  | auto aa =>
    cases aa <;> dsimp only [execAutoAct] at h <;>
      repeat (first | (injection h with hEq; subst hEq; rfl) | (cases h) | split at h)
  | deliver da =>
    cases da <;> dsimp only [execDeliverAct] at h <;>
      repeat (first | (injection h with hEq; subst hEq; rfl) | (cases h) | split at h)

theorem execStep_forgeExtObs_none (W : World) (sid : SessId) (s : StreamId)
    (π : PrimId) (arg fakeVal : Val) :
    execStep W (.ext (.forgeExtObs sid s π arg fakeVal)) = none := rfl

theorem execStep_agentFuelAttempt_none (W : World) (a : AgentId) (delId : DelId)
    (s : StreamId) (k : FactKey) (v : Val) :
    execStep W (.ext (.agentFuelAttempt a delId s k v)) = none := rfl

theorem fold_mutateExtWorld_eq (W : World) (E' : ExtWorld) :
    ∃ W', step W (.ext (.mutateExtWorld E')) W' ∧
      fold W'.F W'.logs = fold W.F W.logs ∧
      W'.E = E' ∧ phi W' = phi W := by
  refine ⟨{ W with E := E' }, rfl, rfl, rfl, rfl⟩

/-- Immediate proof of M12.4: every `AutoStep` strictly decreases total linear fuel `Φ`. -/
theorem autoStep_strictly_decreases_phi {W W' : World} {aa : AutoAct}
    (h : step W (.auto aa) W') :
    phi W' + 1 ≤ phi W := by
  unfold step execStep at h
  cases aa with
  | execReactAgent idx act fuelAllocs =>
    dsimp [execAutoAct] at h
    cases hGet : W.qReact[idx]? with
    | none => rw [hGet] at h; cases h
    | some env =>
      rw [hGet] at h; dsimp at h
      split at h
      · cases h
      · rename_i hfNe
        have hfPos : env.fuel ≥ 1 := Nat.pos_of_ne_zero hfNe
        cases hAuth : reactEnvAuthorized (fold W.F W.logs) W.tau env with
        | none => rw [hAuth] at h; cases h
        | some r =>
          rw [hAuth] at h; dsimp at h
          rcases r with ⟨root, effR, chain⟩
          cases hAct : execAgentAction W (fold W.F W.logs) env.agentId env.agentDelId root effR chain act with
          | none => rw [hAct] at h; cases h
          | some res =>
            rw [hAct] at h; dsimp at h
            rcases res with ⟨l1, tgts, obs'⟩
            cases hReacts : buildReactEnvs (fold W.F (appendAuthEvent l1 (.recordDelUse chain))) tgts (env.fuel - 1) fuelAllocs with
            | none => rw [hReacts] at h; cases h
            | some newReacts =>
              rw [hReacts] at h
              cases h
              have ⟨_, hSumLe, _⟩ := buildReactEnvs_spec _ _ _ _ _ hReacts
              have hRem := sumFuel_removeAt W.qReact idx env hGet
              dsimp [phi]
              rw [sumFuel_append]
              omega
  | dropStaleReact idx =>
    dsimp [execAutoAct] at h
    cases hGet : W.qReact[idx]? with
    | none => rw [hGet] at h; cases h
    | some env =>
      rw [hGet] at h; dsimp at h
      split at h
      · cases h
      · rename_i hfNe
        have hfPos : env.fuel ≥ 1 := Nat.pos_of_ne_zero hfNe
        cases hAuth : reactEnvAuthorized (fold W.F W.logs) W.tau env with
        | some _ => rw [hAuth] at h; cases h
        | none =>
          rw [hAuth] at h
          cases h
          have hRem := sumFuel_removeAt W.qReact idx env hGet
          dsimp [phi]
          omega

/-- Immediate proof of M12.5: every `DeliverNotify` leaves `Φ` unchanged and drops `|Q_notify|` by 1. -/
theorem deliverStep_strictly_decreases_notify {W W' : World} {da : DeliverAct}
    (h : step W (.deliver da) W') :
    phi W' = phi W ∧ W'.qNotify.length + 1 = W.qNotify.length := by
  unfold step execStep at h
  cases da with
  | deliverWatchNotify idx =>
    dsimp [execDeliverAct] at h
    cases hGet : W.qNotify[idx]? with
    | none => rw [hGet] at h; cases h
    | some env =>
      rw [hGet] at h; dsimp at h
      cases h
      have hLt : idx < W.qNotify.length := by
        by_cases hlt : idx < W.qNotify.length
        · exact hlt
        · have hNone : W.qNotify[idx]? = none := List.getElem?_eq_none (Nat.le_of_not_lt hlt)
          rw [hNone] at hGet
          cases hGet
      exact ⟨rfl, removeAt_length W.qNotify idx hLt⟩

end Softland
