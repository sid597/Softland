/-
  Softland/Types.lean
  Clean-room pure Lean 4 specification of M1-M4:
  - Disjoint principal kinds, container handles, & immutable identity domains (M1)
  - Immutable substrate configuration (The Floor F) & unforgeable manifest (M2)
  - Append-only log family (Λ) & prefix order (M3)
  - All 11 uniform parameterized policy spectrums & day-1 defaults (M4)

  Pure Lean 4 (no Mathlib, complete kernel-checked definitions); computable types supporting both
  Gear 4A (#eval falsification) and Gear 4B (unbounded deductive proofs).
-/

namespace Softland

/-! ## Computable List-Backed Map & Set Helpers -/

section Helpers

def memB {α : Type} [DecidableEq α] (x : α) : List α → Bool
  | [] => false
  | y :: ys => if x = y then true else memB x ys

theorem memB_iff {α : Type} [DecidableEq α] (x : α) (xs : List α) :
    memB x xs = true ↔ x ∈ xs := by
  induction xs with
  | nil => simp [memB]
  | cons y ys ih =>
    simp only [memB, List.mem_cons]
    by_cases h : x = y
    · simp [h]
    · simp [h, ih]

def subsetB {α : Type} [DecidableEq α] (xs ys : List α) : Bool :=
  xs.all (fun x => memB x ys)

theorem subsetB_iff {α : Type} [DecidableEq α] (xs ys : List α) :
    subsetB xs ys = true ↔ ∀ x, x ∈ xs → x ∈ ys := by
  simp [subsetB, List.all_eq_true, memB_iff]

def insertUnique {α : Type} [DecidableEq α] (x : α) (xs : List α) : List α :=
  if memB x xs then xs else x :: xs

def unionUnique {α : Type} [DecidableEq α] (xs ys : List α) : List α :=
  xs.foldr insertUnique ys

def interList {α : Type} [DecidableEq α] (xs ys : List α) : List α :=
  xs.filter (fun x => memB x ys)

def eraseAll {α : Type} [DecidableEq α] (x : α) (xs : List α) : List α :=
  xs.filter (fun y => !(decide (y = x)))

def dedupList {α : Type} [DecidableEq α] : List α → List α
  | [] => []
  | x :: xs => insertUnique x (dedupList xs)

def assocLookup {α β : Type} [DecidableEq α] (m : List (α × β)) (k : α) : Option β :=
  match m with
  | [] => none
  | (k', v) :: rest => if k' = k then some v else assocLookup rest k

def assocSet {α β : Type} [DecidableEq α] (m : List (α × β)) (k : α) (v : β) : List (α × β) :=
  match m with
  | [] => [(k, v)]
  | (k', v') :: rest =>
      if k' = k then (k, v) :: rest else (k', v') :: assocSet rest k v

def assocErase {α β : Type} [DecidableEq α] (m : List (α × β)) (k : α) : List (α × β) :=
  match m with
  | [] => []
  | (k', v') :: rest =>
      if k' = k then assocErase rest k else (k', v') :: assocErase rest k

def assocKeys {α β : Type} (m : List (α × β)) : List α :=
  m.map Prod.fst

theorem assocLookup_set_same {α β : Type} [DecidableEq α]
    (m : List (α × β)) (k : α) (v : β) :
    assocLookup (assocSet m k v) k = some v := by
  induction m with
  | nil => simp [assocSet, assocLookup]
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    by_cases h : k' = k
    · subst h; simp [assocSet, assocLookup]
    · simp [assocSet, assocLookup, h, ih]

theorem assocLookup_set_other {α β : Type} [DecidableEq α]
    (m : List (α × β)) (k k2 : α) (v : β) (hne : k ≠ k2) :
    assocLookup (assocSet m k v) k2 = assocLookup m k2 := by
  induction m with
  | nil =>
    simp [assocSet, assocLookup, hne]
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    by_cases h1 : k' = k
    · subst h1
      simp [assocSet, assocLookup, hne]
    · by_cases h2 : k' = k2
      · subst h2
        simp [assocSet, assocLookup, h1]
      · simp [assocSet, assocLookup, h1, h2, ih]

theorem assocLookup_erase_same {α β : Type} [DecidableEq α]
    (m : List (α × β)) (k : α) :
    assocLookup (assocErase m k) k = none := by
  induction m with
  | nil => simp [assocErase, assocLookup]
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    by_cases h : k' = k
    · subst h; simp [assocErase, ih]
    · simp [assocErase, assocLookup, h, ih]

theorem assocLookup_erase_other {α β : Type} [DecidableEq α]
    (m : List (α × β)) (k k2 : α) (hne : k ≠ k2) :
    assocLookup (assocErase m k) k2 = assocLookup m k2 := by
  induction m with
  | nil => simp [assocErase, assocLookup]
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    by_cases h1 : k' = k
    · subst h1
      simp [assocErase, assocLookup, hne, ih]
    · by_cases h2 : k' = k2
      · subst h2
        simp [assocErase, assocLookup, h1]
      · simp [assocErase, assocLookup, h1, h2, ih]

theorem mem_interList_iff {α : Type} [DecidableEq α] (x : α) (xs ys : List α) :
    x ∈ interList xs ys ↔ x ∈ xs ∧ x ∈ ys := by
  simp [interList, memB_iff]

theorem mem_insertUnique_iff {α : Type} [DecidableEq α] (a x : α) (xs : List α) :
    a ∈ insertUnique x xs ↔ a = x ∨ a ∈ xs := by
  unfold insertUnique
  by_cases h : memB x xs = true
  · simp only [h, ↓reduceIte]
    constructor
    · exact Or.inr
    · rintro (rfl | ha)
      · exact (memB_iff a xs).mp h
      · exact ha
  · simp [h]

def listMaxNat : List Nat → Nat
  | [] => 0
  | x :: xs => max x (listMaxNat xs)

theorem le_listMaxNat {x : Nat} {xs : List Nat} (h : x ∈ xs) :
    x ≤ listMaxNat xs := by
  induction xs with
  | nil => cases h
  | cons y ys ih =>
    simp only [listMaxNat]
    cases h with
    | head => exact Nat.le_max_left _ _
    | tail _ hmem => exact Nat.le_trans (ih hmem) (Nat.le_max_right _ _)

end Helpers

/-! ## M1 · Disjoint Principal Kinds, Container Handles, & Immutable Identity Domains -/

/- @tracks M1 -> [P2, P7, P8, P9, P10, P29, P41] -/

structure HumanId where id : Nat deriving DecidableEq, Repr, Inhabited
structure AgentId where id : Nat deriving DecidableEq, Repr, Inhabited
structure StreamId where id : Nat deriving DecidableEq, Repr, Inhabited
structure ScopeId where id : Nat deriving DecidableEq, Repr, Inhabited
structure ViewId where id : Nat deriving DecidableEq, Repr, Inhabited
structure ChanId where id : Nat deriving DecidableEq, Repr, Inhabited
structure RevId where id : Nat deriving DecidableEq, Repr, Inhabited
structure DelId where id : Nat deriving DecidableEq, Repr, Inhabited
structure AskId where id : Nat deriving DecidableEq, Repr, Inhabited
structure PropId where id : Nat deriving DecidableEq, Repr, Inhabited
structure SessId where id : Nat deriving DecidableEq, Repr, Inhabited
structure WatchId where id : Nat deriving DecidableEq, Repr, Inhabited
structure ObsId where id : Nat deriving DecidableEq, Repr, Inhabited

structure Sym where id : Nat deriving DecidableEq, Repr, Inhabited
structure FactKey where id : Nat deriving DecidableEq, Repr, Inhabited
structure ChanName where id : Nat deriving DecidableEq, Repr, Inhabited
structure TaskTag where id : Nat deriving DecidableEq, Repr, Inhabited
structure WorkflowSubTag where id : Nat deriving DecidableEq, Repr, Inhabited
structure PredId where id : Nat deriving DecidableEq, Repr, Inhabited
structure PrimId where id : Nat deriving DecidableEq, Repr, Inhabited
structure MethodHash where id : Nat deriving DecidableEq, Repr, Inhabited
structure MethodLabel where id : Nat deriving DecidableEq, Repr, Inhabited
structure Reg where id : Nat deriving DecidableEq, Repr, Inhabited

abbrev Tick := Nat

/-- Accountability actor: either a human principal or an agent acting under a delegation. -/
inductive Actor where
  | hum (p : HumanId)
  | agt (a : AgentId) (delId : DelId)
  deriving DecidableEq, Repr, Inhabited

/-- Physical unauthenticated/bootstrap caller identity for `possesses` checks. -/
inductive CallerIdentity where
  | human (p : HumanId)
  | humCustodian (p : HumanId)
  | scopeCustodian (scp : ScopeId)
  deriving DecidableEq, Repr, Inhabited

/-- Root of immutable provenance (strictly separating human, scoped recovery, & genesis). -/
inductive ProvRoot where
  | human (p : HumanId)
  | scopeRecovery (scp : ScopeId)
  | humRecovery (p : HumanId)
  | genesis
  deriving DecidableEq, Repr, Inhabited

structure Provenance where
  root : ProvRoot
  chain : List DelId
  deriving DecidableEq, Repr, Inhabited

/-- Strictly separates human sessions from scope-restricted recovery sessions. -/
inductive SessOwner where
  | human (p : HumanId)
  | recAnchor (scp : ScopeId)
  deriving DecidableEq, Repr, Inhabited

structure SessionRecord where
  sid : SessId
  owner : SessOwner
  scopeRestriction : Option ScopeId
  methodHash : Option MethodHash
  expiresAt : Tick
  deriving DecidableEq, Repr, Inhabited

/-! ## Values, Floor Payload Measurement, & Pure Computation -/

inductive Val where
  | nat (n : Nat)
  | str (s : String)
  | pair (a b : Val)
  | bytes (len : Nat) (tag : Nat)
  deriving DecidableEq, Repr, Inhabited

/-- Floor-measured payload size (never trusts self-declared request metadata). -/
def payloadBytes : Val → Nat
  | .nat _ => 8
  | .str s => s.length
  | .pair a b => payloadBytes a + payloadBytes b
  | .bytes len _ => len

inductive PureFnId where
  | id
  | mkPair
  | fst
  | snd
  | constNat (n : Nat)
  | tagWith (t : Nat)
  deriving DecidableEq, Repr, Inhabited

def evalPureFn : PureFnId → List Val → Val
  | .id, v :: _ => v
  | .id, [] => .nat 0
  | .mkPair, a :: b :: _ => .pair a b
  | .mkPair, a :: [] => .pair a (.nat 0)
  | .mkPair, [] => .pair (.nat 0) (.nat 0)
  | .fst, (.pair a _) :: _ => a
  | .fst, v :: _ => v
  | .fst, [] => .nat 0
  | .snd, (.pair _ b) :: _ => b
  | .snd, v :: _ => v
  | .snd, [] => .nat 0
  | .constNat n, _ => .nat n
  | .tagWith t, v :: _ => .pair (.nat t) v
  | .tagWith t, [] => .nat t

/-! ## M2 & M5 Core Authentication & Substrate Types -/

/- @tracks M2 -> [C2, P5, P7, P8, P19, P27, P30, P37, P43, P44] -/

inductive AuthKey where
  | privKey (p : HumanId) (idx : Nat)
  | scopeRecKey (scp : ScopeId) (idx : Nat)
  | humRecKey (p : HumanId) (idx : Nat)
  deriving DecidableEq, Repr, Inhabited

structure AuthCfg where
  valid : Bool
  configTag : Nat
  deriving DecidableEq, Repr, Inhabited

structure AuthProof where
  key : AuthKey
  nonce : Nat
  validSig : Bool
  deriving DecidableEq, Repr, Inhabited

/-- Mutable catalog descriptor (stored in root stream) over deployed verifier primitive. -/
structure AuthDesc where
  verifier : PrimId
  cfg : AuthCfg
  hash : MethodHash
  deriving DecidableEq, Repr, Inhabited

/-- Floor-isolated per-human credential binding pinning an immutable descriptor snapshot. -/
structure CredBind where
  verifier : PrimId
  cfg : AuthCfg
  key : AuthKey
  methodHash : MethodHash
  deriving DecidableEq, Repr, Inhabited

/-- Floor-isolated recovery anchor (split into scopeRecKey vs humRecKey). -/
structure RecoveryAnchor where
  verifier : PrimId
  cfg : AuthCfg
  key : AuthKey
  deriving DecidableEq, Repr, Inhabited

/-- Unforgeable adversary knowledge predicate: callers possess only their own keys. -/
def possesses (caller : CallerIdentity) (π : AuthProof) : Bool :=
  match caller, π.key with
  | .human p, .privKey q _ => decide (p = q)
  | .human p, .humRecKey q _ => decide (p = q)
  | .humCustodian p, .humRecKey q _ => decide (p = q)
  | .scopeCustodian scp, .scopeRecKey scp' _ => decide (scp = scp')
  | _, _ => false

/-- Typed requirement signature of a request (M9.1). -/
structure TaskReq where
  tag : TaskTag
  reqPrims : List PrimId
  reqExtPrims : List PrimId
  deriving DecidableEq, Repr, Inhabited

structure BundleIds where
  str : StreamId
  scp : ScopeId
  vw : ViewId
  ch : ChanId
  deriving DecidableEq, Repr, Inhabited

/-- Immutable deploy-time Floor configuration (never mutated by `step`). -/
structure FloorConfig where
  piPure : List PrimId
  piVer : List PrimId
  piIO : List PrimId
  floorObstructed : TaskReq → Bool
  root : BundleIds
  genesisStewards : List HumanId
  genesisCreds : List (HumanId × CredBind)
  genesisRootRec : RecoveryAnchor
  genesisHumRecs : List (HumanId × RecoveryAnchor)
  B_max : Nat
  Q_cap : Nat
  M_pay : Nat

def FloorConfig.piAll (F : FloorConfig) : List PrimId :=
  F.piPure ++ F.piVer ++ F.piIO

/-- Pure deterministic bootstrap verifier check (M2.2). -/
def FloorConfig.verify (F : FloorConfig) (ν : PrimId) (c : AuthCfg)
    (k : AuthKey) (π : AuthProof) : Bool :=
  memB ν F.piVer && c.valid && decide (π.key = k) && π.validSig

/-- Well-formedness of an immutable genesis Floor configuration. -/
structure FloorWF (F : FloorConfig) : Prop where
  bMaxPos : F.B_max > 0
  qCapPos : F.Q_cap > 0
  mPayPos : F.M_pay > 0
  rootStewardsNonEmpty : F.genesisStewards ≠ []
  rootRecVer : F.genesisRootRec.verifier ∈ F.piVer
  rootRecValid : F.genesisRootRec.cfg.valid = true
  rootRecKey : ∃ n, F.genesisRootRec.key = AuthKey.scopeRecKey F.root.scp n
  credsValid : ∀ p b, (p, b) ∈ F.genesisCreds →
    b.verifier ∈ F.piVer ∧ b.cfg.valid = true ∧ ∃ n, b.key = AuthKey.privKey p n
  humRecsValid : ∀ p r, (p, r) ∈ F.genesisHumRecs →
    r.verifier ∈ F.piVer ∧ r.cfg.valid = true ∧ ∃ n, r.key = AuthKey.humRecKey p n

/-! ## M4 · Eleven Uniform Parameterized Policy Spectrums & Day-1 Defaults -/

/- @tracks M4 -> [C2, P1, P9, P13, P14, P15, P20, P22, P23, P24, P30, P33, P36, P38, P42, P44] -/

/-- Spectrum 1 (P13): dependency edge binding (`pin` vs `track`). -/
inductive EdgeBind where
  | pin (cursor : Nat)
  | track (ch : ChanName)
  deriving DecidableEq, Repr, Inhabited

/-- Spectrum 2 (P14-P15): 3-state local symbol overlay (`inherit | override | suppress`). -/
inductive LocalBind where
  | inherit
  | override (r : RevId)
  | suppress
  deriving DecidableEq, Repr, Inhabited

/-- Spectrum 3 (P23): uniform scope & request visibility domain. -/
inductive Visibility where
  | priv (owner : HumanId)
  | bilateral (p1 p2 : HumanId)
  | group (scp : ScopeId)
  | pub
  deriving DecidableEq, Repr, Inhabited

/-- Spectrum 4 (P24): per-stream `GrantCut` keeping `ScopeId` and `StreamId` un-conflated. -/
inductive GrantCut where
  | fullHistory
  | forwardOnly
  | perStream (cuts : List (StreamId × Nat)) (defaultCut : Nat := 0)
  deriving DecidableEq, Repr, Inhabited

/-- Concrete per-stream cursor cut recorded deterministically in append-only write events. -/
structure ResolvedGrantCut where
  defaultCut : Nat
  streamCuts : List (StreamId × Nat)
  deriving DecidableEq, Repr, Inhabited

def cutForStream (rc : ResolvedGrantCut) (s : StreamId) : Nat :=
  (assocLookup rc.streamCuts s).getD rc.defaultCut

/-- Spectrum 5 (P20): principal enrollment admission policy. -/
inductive EnrollMode where
  | openEnroll
  | vouchedInvite
  | stewardApproved
  deriving DecidableEq, Repr, Inhabited

structure EnrollPolicy where
  mode : EnrollMode
  untrustedQuota : Nat
  deriving DecidableEq, Repr, Inhabited

/-- Spectrum 6 (P30): per-sender inbound quota policy (clamped by `F.Q_cap`). -/
structure QuotaPolicy where
  defaultQuota : Nat
  overrides : List (HumanId × Nat)
  deriving DecidableEq, Repr, Inhabited

/-- Spectrum 7 (P36): collapsed uniform promotion governance `(minApprovals, requiredChecks)`. -/
structure PromoGov where
  minApprovals : Nat
  requiredChecks : List PredId
  deriving DecidableEq, Repr, Inhabited

/-- Spectrum 8 (P33): watch delivery mode. -/
inductive WatchMode where
  | pullOnly
  | notifyOnChange
  | autoReact (agent : AgentId) (delId : DelId)
  deriving DecidableEq, Repr, Inhabited

/-- Spectrum 9 (P38): external-effect allowlist subset of `F.piIO`. -/
abbrev ExtGrantPolicy := List PrimId

/-- Spectrum 10 (P42): collapsed uniform delegation lifespan (`bounded 1` = single-act). -/
inductive DelegationLife where
  | bounded (limit : Nat)
  | standing
  deriving DecidableEq, Repr, Inhabited

/-- Spectrum 11 (P44): finite per-trigger fuel budget `{0 .. F.B_max}`. -/
abbrev FuelBudget := Nat

/-- Day-1 canonical stable channel name. -/
def stableChan : ChanName := ⟨0⟩

/-- Day-1 default mutable workflow subtags (P31, mutable data). -/
def subTagRequesterBuildable : WorkflowSubTag := ⟨0⟩
def subTagProviderBuildInternal : WorkflowSubTag := ⟨1⟩
def subTagPolicyBlocked : WorkflowSubTag := ⟨2⟩
def subTagDiscussion : WorkflowSubTag := ⟨3⟩

def defaultEdgeBind : EdgeBind := .track stableChan
def defaultLocalBind : LocalBind := .inherit
def defaultEnrollPolicy : EnrollPolicy := { mode := .openEnroll, untrustedQuota := 4 }
def defaultQuotaPolicy (q : Nat) : QuotaPolicy := { defaultQuota := q, overrides := [] }
def defaultPromoGovPersonal : PromoGov := { minApprovals := 0, requiredChecks := [] }
def defaultPromoGovShared : PromoGov := { minApprovals := 1, requiredChecks := [] }
def defaultWatchMode : WatchMode := .notifyOnChange
def defaultExtGrantPolicy : ExtGrantPolicy := []
def defaultDelegationLife : DelegationLife := .standing

/-! ## Capabilities, Delegations, Queries, Code-as-Data AST, & Protocol Records -/

/- @tracks M6 -> [P2, P16, P17, P23, P24, P32, P35, P40, P41, P42] -/

inductive Cap where
  | readData
  | writeData
  | emitAsk
  | invokeExternalIO
  | declassify
  | delegateAuthority
  | managePolicy
  | triageReply
  | clarifyAsk
  deriving DecidableEq, Repr, Inhabited

abbrev CapSet := List Cap
abbrev ScopeCapMap := List (ScopeId × CapSet)

structure Delegation where
  delId : DelId
  grantor : Actor
  grantee : AgentId
  parent : Option DelId
  caps : ScopeCapMap
  life : DelegationLife
  expiresAt : Option Tick
  deriving DecidableEq, Repr, Inhabited

/- @tracks M7 -> [C1, C3, P3, P5, P6, P11, P12, P13, P14, P15, P17, P24, P25] -/

inductive QueryProj where
  | allVals
  | countFacts
  | firstByKey (k : FactKey)
  | applyPure (fn : PureFnId) (keys : List FactKey)
  deriving DecidableEq, Repr, Inhabited

structure QueryDef where
  targetStreams : List StreamId
  proj : QueryProj
  deriving DecidableEq, Repr, Inhabited

/- @tracks M8 -> [C1, P3, P4, P17, P21, P22, P37, P38, P39] -/

inductive PolicyUpdate where
  | setVisibility (vis : Visibility)
  | setStewards (stewards : List HumanId)
  | setAdminLoginMethods (adm : Option (List MethodHash))
  | setEnrollPolicy (pol : EnrollPolicy)
  | setQuotaDefault (q : Nat)
  | setQuotaOverride (p : HumanId) (q : Nat)
  | setPromoGov (gov : PromoGov)
  | setExtGrantPolicy (prims : ExtGrantPolicy)
  | setFuelBudget (b : FuelBudget)
  deriving DecidableEq, Repr

/-- Adversarial stored code-as-data AST (zero benign-code assumption). -/
inductive Op where
  | readFact (s : StreamId) (k : FactKey) (dst : Reg)
  | computePure (f : PureFnId) (srcs : List Reg) (dst : Reg)
  | writeFact (s : StreamId) (k : FactKey) (src : Reg)
  | submitAsk (c : ChanId) (req : TaskReq) (vis : Visibility) (payloadReg : Reg)
  | callExternal (π : PrimId) (argReg : Reg) (obsStream : StreamId) (factKey : FactKey) (dst : Reg)
  | mintDelegate (grantee : AgentId) (caps : ScopeCapMap) (life : DelegationLife) (tExp : Option Tick)
  | updatePolicy (scp : ScopeId) (upd : PolicyUpdate)
  | grantAccess (scp : ScopeId) (p : HumanId) (kSince : GrantCut)
  | forgeExtObs (s : StreamId) (π : PrimId) (arg : Val) (fakeVal : Val)
  deriving DecidableEq, Repr

abbrev Prog := List Op

inductive DestTarget where
  | toStream (s : StreamId)
  | toChan (c : ChanId)
  | toExtIO (π : PrimId)
  deriving DecidableEq, Repr

/-- Seven strictly separated capability dimensions (M8). -/
structure CapHandle where
  readSlices : List (StreamId × FactKey)
  writeTargets : List (StreamId × FactKey)
  askChans : List (ChanId × Visibility)
  extIO : List (PrimId × StreamId)
  declassify : List (ScopeId × DestTarget)
  delegateCaps : Option ScopeCapMap
  managePolicy : List ScopeId
  deriving DecidableEq, Repr

/-- Day-1 default pure confined invocation handle (P22). -/
def defaultCapHandle (reads writes : List (StreamId × FactKey)) : CapHandle :=
  { readSlices := reads
    writeTargets := writes
    askChans := []
    extIO := []
    declassify := []
    delegateCaps := none
    managePolicy := [] }

structure TVal where
  val : Val
  taint : List ScopeId
  deriving DecidableEq, Repr, Inhabited

inductive ArtifactPayload where
  | code (prog : Prog)
  | query (q : QueryDef)
  | authDesc (d : AuthDesc)
  | doc (v : Val)
  deriving DecidableEq, Repr

/- @tracks M9 -> [C1, P2, P11, P20, P23, P25, P26, P27, P28, P29, P30, P31] -/

inductive AskStatus where
  | openAsk
  | triaged
  deriving DecidableEq, Repr, Inhabited

structure AskRecord where
  askId : AskId
  chan : ChanId
  requester : HumanId
  prov : Provenance
  vis : Visibility
  req : TaskReq
  payload : Val
  parentRef : Option (ChanId × AskId)
  status : AskStatus
  deriving DecidableEq, Repr

inductive ExportPtr where
  | revPtr (r : RevId)
  | viewSymPtr (v : ViewId) (sym : Sym)
  | factPtr (s : StreamId) (k : FactKey)
  deriving DecidableEq, Repr

structure WatchRef where
  stream : StreamId
  deriving DecidableEq, Repr, Inhabited

inductive FloorGapWitness where
  | missingPrimitive (π : PrimId)
  | boundObstruction (obsId : ObsId)
  deriving DecidableEq, Repr

/-- Exactly 3 irreducible Floor-verified triage boundaries (P31, M9.3). -/
inductive TriageBoundary where
  | answerableNow (ptr : ExportPtr)
  | internalWorkflow (subTag : WorkflowSubTag) (foundation : List ExportPtr) (watchPtr : Option WatchRef)
  | floorEscalation (w : FloorGapWitness)
  deriving DecidableEq, Repr

structure ReplyRecord where
  askId : AskId
  chan : ChanId
  boundary : TriageBoundary
  prov : Provenance
  deriving DecidableEq, Repr

structure FloorObstruction where
  obsId : ObsId
  boundChan : ChanId
  boundAskId : AskId
  boundReq : TaskReq
  reason : Nat
  deriving DecidableEq, Repr

structure PromotionProposal where
  propId : PropId
  chan : ChanId
  proposer : HumanId
  bundle : List (Sym × RevId)
  prov : Provenance
  deriving DecidableEq, Repr

/-! ## M3 · Append-Only Log Family (Λ) & Prefix Order -/

/- @tracks M3 -> [C1, C3, P4, P9, P10, P28, P29, P31, P39] -/

inductive WatchTarget where
  | watchStream (s : StreamId)
  | watchChan (c : ChanId)
  deriving DecidableEq, Repr

structure WatchSub where
  wid : WatchId
  subscriber : Actor
  target : WatchTarget
  mode : WatchMode
  deriving DecidableEq, Repr

inductive WritePayload where
  | initBundle (scp : ScopeId) (owner : HumanId) (vis : Visibility)
               (vw : ViewId) (initEdges : List (ViewId × EdgeBind))
               (ch : ChanId) (stewards : List HumanId)
               (promoGov : PromoGov) (quotaDef : Nat) (fuelBudget : FuelBudget)
               (enrollPolicyOpt : Option EnrollPolicy)
  | initExtraStream (scp : ScopeId)
  | createView (v : ViewId) (scp : ScopeId) (edges : List (ViewId × EdgeBind))
  | appendFact (k : FactKey) (v : Val)
  | attestedExtObs (π : PrimId) (arg : Val) (obs : Val) (factKey : FactKey)
  | publishRev (r : RevId) (payload : ArtifactPayload) (directDeps : List RevId)
               (committedPub : Bool) (bindSym : Option Sym)
  | reanchorRev (r : RevId) (committedPub : Bool) (bindSym : Option Sym)
  | publishChannel (ch : ChanName) (cursor : Nat)
  | setLocalBind (sym : Sym) (bind : LocalBind)
  | addDepEdge (v : ViewId) (target : ViewId) (bind : EdgeBind)
  | removeDepEdge (v : ViewId) (target : ViewId)
  | publishAuthCatalog (label : MethodLabel) (desc : AuthDesc)
  | updatePolicy (upd : PolicyUpdate)
  | grantAccess (p : HumanId) (cut : ResolvedGrantCut)
  | revokeAccess (p : HumanId)
  | addGroupMember (p : HumanId) (cut : ResolvedGrantCut)
  | removeGroupMember (p : HumanId)
  | recordTriage (c : ChanId) (askId : AskId) (boundary : TriageBoundary)
  deriving DecidableEq, Repr

structure WriteEvent where
  seq : Nat
  prov : Provenance
  payload : WritePayload
  deriving DecidableEq, Repr

inductive AuthEvent where
  | enrollPrincipal (p : HumanId) (bind : CredBind) (recAnchor : RecoveryAnchor) (prov : Provenance)
  | vouchPrincipal (voucher : HumanId) (target : HumanId) (prov : Provenance)
  | approveEnroll (steward : HumanId) (target : HumanId) (prov : Provenance)
  | bindCred (p : HumanId) (bind : CredBind) (prov : Provenance)
  | revokeCred (p : HumanId) (bind : CredBind) (prov : Provenance)
  | openSession (sess : SessionRecord)
  | revokeSession (sid : SessId)
  | clockTick
  | initScopeRecovery (scp : ScopeId) (anchor : RecoveryAnchor)
  | rotateScopeRecovery (scp : ScopeId) (newAnchor : Option RecoveryAnchor) (prov : Provenance)
  | grantDelegation (del : Delegation)
  | revokeDelegation (delId : DelId) (prov : Provenance)
  | recordDelUse (chain : List DelId)
  | recordFloorObstruction (obs : FloorObstruction)
  | registerWatch (sub : WatchSub)
  deriving DecidableEq, Repr

inductive ChanEvent where
  | submitAsk (ask : AskRecord)
  | clarifyAsk (askId : AskId) (newReq : TaskReq) (extraPayload : Val) (prov : Provenance)
  | replyAsk (reply : ReplyRecord)
  | proposePromotion (prop : PromotionProposal)
  | approvePromotion (propId : PropId) (bundle : List (Sym × RevId)) (approver : HumanId) (prov : Provenance)
  | recordCheckPass (propId : PropId) (bundle : List (Sym × RevId)) (pred : PredId) (prov : Provenance)
  | commitPromotion (propId : PropId) (bundle : List (Sym × RevId)) (prov : Provenance)
  deriving DecidableEq, Repr

structure EscEvent where
  chan : ChanId
  askId : AskId
  req : TaskReq
  witness : FloorGapWitness
  prov : Provenance
  deriving DecidableEq, Repr

/-- The four strictly append-only log families (M3). -/
structure Logs where
  writeLogs : List (StreamId × List WriteEvent)
  authLog : List AuthEvent
  inLogs : List (ChanId × List ChanEvent)
  escLog : List EscEvent
  deriving DecidableEq, Repr

/-- List prefix relation (`l₁ ⊑ l₂`). -/
def ListPrefix {α : Type} (l₁ l₂ : List α) : Prop :=
  ∃ s, l₂ = l₁ ++ s

/-- Pointwise append-only prefix order across all four logs (`Λ₁ ⊑ Λ₂`). -/
structure LogPrefix (L₁ L₂ : Logs) : Prop where
  writePrefix : ∀ s evs₁, assocLookup L₁.writeLogs s = some evs₁ →
    ∃ evs₂, assocLookup L₂.writeLogs s = some evs₂ ∧ ListPrefix evs₁ evs₂
  authPrefix : ListPrefix L₁.authLog L₂.authLog
  inPrefix : ∀ c evs₁, assocLookup L₁.inLogs c = some evs₁ →
    ∃ evs₂, assocLookup L₂.inLogs c = some evs₂ ∧ ListPrefix evs₁ evs₂
  escPrefix : ListPrefix L₁.escLog L₂.escLog

theorem ListPrefix.refl {α : Type} (l : List α) : ListPrefix l l :=
  ⟨[], by simp⟩

theorem ListPrefix.trans {α : Type} {l₁ l₂ l₃ : List α}
    (h₁ : ListPrefix l₁ l₂) (h₂ : ListPrefix l₂ l₃) : ListPrefix l₁ l₃ := by
  rcases h₁ with ⟨s₁, rfl⟩
  rcases h₂ with ⟨s₂, rfl⟩
  exact ⟨s₁ ++ s₂, by simp [List.append_assoc]⟩

theorem ListPrefix.append_right {α : Type} (l s : List α) :
    ListPrefix l (l ++ s) :=
  ⟨s, rfl⟩

theorem LogPrefix.refl (L : Logs) : LogPrefix L L where
  writePrefix := fun _ evs h => ⟨evs, h, ListPrefix.refl evs⟩
  authPrefix := ListPrefix.refl _
  inPrefix := fun _ evs h => ⟨evs, h, ListPrefix.refl evs⟩
  escPrefix := ListPrefix.refl _

theorem LogPrefix.trans {L₁ L₂ L₃ : Logs}
    (h₁ : LogPrefix L₁ L₂) (h₂ : LogPrefix L₂ L₃) : LogPrefix L₁ L₃ where
  writePrefix := fun s evs₁ h => by
    rcases h₁.writePrefix s evs₁ h with ⟨evs₂, h2, hp1⟩
    rcases h₂.writePrefix s evs₂ h2 with ⟨evs₃, h3, hp2⟩
    exact ⟨evs₃, h3, ListPrefix.trans hp1 hp2⟩
  authPrefix := ListPrefix.trans h₁.authPrefix h₂.authPrefix
  inPrefix := fun c evs₁ h => by
    rcases h₁.inPrefix c evs₁ h with ⟨evs₂, h2, hp1⟩
    rcases h₂.inPrefix c evs₂ h2 with ⟨evs₃, h3, hp2⟩
    exact ⟨evs₃, h3, ListPrefix.trans hp1 hp2⟩
  escPrefix := ListPrefix.trans h₁.escPrefix h₂.escPrefix

/-! ## Resolution, Inventory, Async Envelopes, & Observations (M7, M11, M13) -/

inductive ResolveDiag where
  | cycleCut (fromView : ViewId) (toView : ViewId)
  | unauthEdge (u : ViewId)
  deriving DecidableEq, Repr

inductive ResolveResult where
  | found (r : RevId) (diags : List ResolveDiag)
  | notFound (diags : List ResolveDiag)
  | unauthorized
  deriving DecidableEq, Repr

structure InventoryEntry where
  sym : Sym
  revId : RevId
  deriving DecidableEq, Repr

structure ExportInventory where
  entries : List InventoryEntry
  floorPrims : List PrimId
  diags : List ResolveDiag
  deriving DecidableEq, Repr

structure NotifyEnv where
  wid : WatchId
  subscriber : HumanId
  target : WatchTarget
  eventSeq : Nat
  deriving DecidableEq, Repr

structure ReactEnv where
  wid : WatchId
  agentId : AgentId
  agentDelId : DelId
  target : WatchTarget
  eventSeq : Nat
  fuel : Nat
  deriving DecidableEq, Repr

inductive Observation where
  | obsFact (s : StreamId) (k : FactKey) (v : Val)
  | obsQuery (v : Val)
  | obsResolve (v : ViewId) (sym : Sym) (res : ResolveResult)
  | obsInventory (v : ViewId) (inv : ExportInventory)
  | obsAsk (c : ChanId) (ask : AskRecord)
  | obsReply (c : ChanId) (reply : ReplyRecord)
  | obsWatchStream (s : StreamId) (seq : Nat) (val : Option Val)
  | obsWatchChan (c : ChanId) (askId : AskId)
  deriving DecidableEq, Repr

end Softland
