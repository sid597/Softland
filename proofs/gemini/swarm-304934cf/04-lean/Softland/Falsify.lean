/-
  Softland Clean-Room Formal Kernel — Stage 4, Gear 4A (`Falsify.lean`)
  Executable `#eval` & kernel-checked `decide` falsification harness
  verifying all 12 hostile and positive stories `H1..H12` directly on `Softland.step`.
  Invariants: `0 sorry`, `0 axiom`, `0 partial`, `0 unsafe`, `autoImplicit = false`.
-/
import Softland.Model

namespace Softland.Falsify

/-! ## Shared Test Fixtures & Cryptographic Label Builders -/

def uHttpAttest : PrimId := ⟨2⟩
def uByteIngest : PrimId := ⟨3⟩
def uGpuShader : PrimId := ⟨99⟩ -- Undeployed primitive (`∉ uDep`)

def kBndKey : KeyId := ⟨9000⟩

def pCust : PrincipalId := ⟨1⟩
def pM1 : PrincipalId := ⟨2⟩
def pM2 : PrincipalId := ⟨3⟩
def pRogue : PrincipalId := ⟨4⟩
def pU1 : PrincipalId := ⟨10⟩
def pU2 : PrincipalId := ⟨11⟩
def pU3 : PrincipalId := ⟨12⟩
def pSG : PrincipalId := ⟨13⟩

def pkOf (n : Nat) : PubKey := ⟨⟨n⟩⟩
def skOf (n : Nat) : PrivKey := ⟨⟨n⟩⟩

def pkCustRec : PubKey := pkOf 101
def skCustRec : PrivKey := skOf 101
def pkM1Boot : PubKey := pkOf 102
def skM1Boot : PrivKey := skOf 102
def pkM1Rec : PubKey := pkOf 112
def pkM2Boot : PubKey := pkOf 103
def skM2Boot : PrivKey := skOf 103
def pkM2Rec : PubKey := pkOf 113
def pkRogueBoot : PubKey := pkOf 104
def skRogueBoot : PrivKey := skOf 104
def pkRogueRec : PubKey := pkOf 114
def pkU1Boot : PubKey := pkOf 110
def skU1Boot : PrivKey := skOf 110
def pkU1Rec : PubKey := pkOf 210
def skU1Rec : PrivKey := skOf 210
def pkU2Boot : PubKey := pkOf 111
def skU2Boot : PrivKey := skOf 111
def pkU2Rec : PubKey := pkOf 211
def pkU3Boot : PubKey := pkOf 115
def skU3Boot : PrivKey := skOf 115
def pkU3Rec : PubKey := pkOf 215
def pkSGBoot : PubKey := pkOf 116
def skSGBoot : PrivKey := skOf 116
def pkSGRec : PubKey := pkOf 216

def issCorp : IssuerId := ⟨1⟩
def subU1 : SubjectId := ⟨1001⟩
def subM1 : SubjectId := ⟨1002⟩
def pkIdpU1 : PubKey := pkOf 501
def skIdpU1 : PrivKey := skOf 501
def pkIdpM1 : PubKey := pkOf 502
def skIdpM1 : PrivKey := skOf 502

def v0NodeStream : LogId := ⟨3, 0⟩
def v0Priv : ScopeId := ⟨1⟩
def v0Exp : ScopeId := ⟨2⟩
def v0Inb : ScopeId := ⟨3⟩
def v0PrivStream : LogId := ⟨4, 1⟩
def v0ExpStream : LogId := ⟨4, 2⟩
def v0InbStream : LogId := ⟨4, 3⟩

def baseConfig : Config :=
  { uDep := [uBoot, uPure, uHttpAttest, uByteIngest]
    kBnd := kBndKey
    actorKeyPool := [⟨101⟩, ⟨102⟩, ⟨103⟩, ⟨104⟩, ⟨110⟩, ⟨111⟩, ⟨112⟩, ⟨113⟩, ⟨114⟩, ⟨115⟩, ⟨116⟩,
                     ⟨210⟩, ⟨211⟩, ⟨215⟩, ⟨216⟩, ⟨501⟩, ⟨502⟩]
    extClaimMap := [((issCorp, subU1), pkIdpU1), ((issCorp, subM1), pkIdpM1)]
    extClaimFallbackBase := 80000
    authTTL := 10
    sessTTL := 50
    initPrincipals :=
      [ (pCust, [.bootKey pkCustRec], pkCustRec)
      , (pM1, [.bootKey pkM1Boot], pkM1Rec)
      , (pM2, [.bootKey pkM2Boot], pkM2Rec)
      , (pRogue, [.bootKey pkRogueBoot], pkRogueRec)
      , (pU2, [.bootKey pkU2Boot], pkU2Rec)
      , (pU3, [.bootKey pkU3Boot], pkU3Rec)
      , (pSG, [.bootKey pkSGBoot], pkSGRec) ]
    initV0Admins := [pM1]
    initV0Anchors := [(pCust, pkCustRec)]
    v0NodeLog := v0NodeStream
    v0PrivScope := v0Priv
    v0PrivLog := v0PrivStream
    v0ExpScope := v0Exp
    v0ExpLog := v0ExpStream
    v0InbScope := v0Inb
    v0InbLog := v0InbStream }

def mkBootLbl (s : State) (p : PrincipalId) (sk : PrivKey) (op : CoreOp) : Label :=
  let nonce := match s.mat.prinState s.cfg p with | some pst => pst.prinNonce | none => 0
  let pk : PubKey := ⟨sk.id⟩
  .lblPrincipal p (.bootSig pk ⟨sk, .msgBoot p nonce op⟩) op

def mkSponsorBootProof (s : State) (pSp : PrincipalId) (skSp : PrivKey)
    (vTarget : NodeId) (pNew : PrincipalId) : PrinProof :=
  let nonce := match s.mat.prinState s.cfg pSp with | some pst => pst.prinNonce | none => 0
  let pkSp : PubKey := ⟨skSp.id⟩
  .bootSig pkSp ⟨skSp, .msgEnrollSponsor pSp nonce vTarget pNew⟩

def mkSessLbl (p : PrincipalId) (tok : SessionId) (op : CoreOp) : Label :=
  .lblPrincipal p (.activeSess tok) op

def mkScopeRecLbl (s : State) (p : PrincipalId) (v : NodeId) (skRec : PrivKey) (op : CoreOp) : Label :=
  let ep := match s.mat.nodeState v with | some nst => nst.recoveryEpoch | none => 0
  let pkRec : PubKey := ⟨skRec.id⟩
  .lblPrincipal p (.scopeRecSig v pkRec ⟨skRec, .msgScopeRec v ep op⟩) op

def mkDelegatedLbl (s : State) (a : AgentId) (skA : PrivKey)
    (chain : List DelegationId) (op : CoreOp) : Label :=
  let nonce := match s.mat.agentState s.cfg a with | some ast => ast.agentNonce | none => 0
  let pkA : PubKey := ⟨skA.id⟩
  .lblDelegated a chain (.agentKeySig pkA ⟨skA, .msgAgentOp a nonce chain op⟩) op

def mkReactiveLbl (s : State) (evId : WatchId) (a : AgentId) (skA : PrivKey)
    (chain : List DelegationId) (rop : CoreOp) : Label :=
  let nonce := match s.mat.agentState s.cfg a with | some ast => ast.agentNonce | none => 0
  let pkA : PubKey := ⟨skA.id⟩
  .lblReactive evId a chain (.agentKeySig pkA ⟨skA, .msgAgentReactive a nonce evId chain rop⟩) rop

def mkAgentRevokeLbl (s : State) (a : AgentId) (skA : PrivKey)
    (σ? : Option ScopeId) (targetId : DelegationId) : Label :=
  let nonce := match s.mat.agentState s.cfg a with | some ast => ast.agentNonce | none => 0
  let pkA : PubKey := ⟨skA.id⟩
  .lblAgentRevoke a (.agentKeySig pkA ⟨skA, .msgAgentRevoke a nonce σ? targetId⟩) σ? targetId

def mkObsLbl (kBnd : KeyId) (reqId : ReqId) (prim : PrimId) (outcome : BoundaryOutcome) : Label :=
  .lblBoundary (.boundaryObs ⟨⟨kBnd⟩, .msgBoundaryObs reqId prim outcome⟩ reqId prim outcome)

def mkTickLbl (kBnd : KeyId) (tNew : Nat) : Label :=
  .lblBoundary (.clockTick ⟨⟨kBnd⟩, .msgClockTick tNew⟩ tNew)

def mkCreateNodeStandard (vIdx : Nat) (owner : PrincipalId) (skRec : PrivKey) : CoreOp :=
  let v : NodeId := ⟨vIdx⟩
  let pkRec : PubKey := ⟨skRec.id⟩
  let sPriv : ScopeId := ⟨vIdx * 10 + 1⟩
  let sExp : ScopeId := ⟨vIdx * 10 + 2⟩
  let sInb : ScopeId := ⟨vIdx * 10 + 3⟩
  .opCreateNode v ⟨3, vIdx⟩ sPriv ⟨4, sPriv.val⟩ sExp ⟨4, sExp.val⟩ sInb ⟨4, sInb.val⟩
    [(owner, pkRec)] [⟨skRec, v, 0, owner, pkRec⟩]

def applyBootSteps (s0 : State) (steps : List (PrincipalId × PrivKey × CoreOp)) : Option State :=
  steps.foldl (fun s? (p, sk, op) =>
    match s? with
    | none => none
    | some st => step st (mkBootLbl st p sk op)) (some s0)

/-! ## `H1` (`H-Bootstrap`) — Post-Genesis Full Extensibility & Cold Two-Phase External Login -/

/- @tracks M26 -> [C2, P1, P2, P3, P4, P5, P6, P7, P10, P13, P16, P23, P29] -/
def runH1 : Option (State × Bool) := do
  let s0 := initState baseConfig
  -- 1. M1 grants M2 stewardship over all 3 v0 scopes
  let s1 ← applyBootSteps s0
    [ (pM1, skM1Boot, .opManagePolicy v0Priv (.setAdmins [pM1, pM2]))
    , (pM1, skM1Boot, .opManagePolicy v0Exp (.setAdmins [pM1, pM2]))
    , (pM1, skM1Boot, .opManagePolicy v0Inb (.setAdmins [pM1, pM2])) ]
  -- 2. M2 publishes SignInWaySpec (dOidc), schema (DocIndex_v1), quota 16->24, tool (PdfTableClean_v1), and :stable channel
  let artOidc : Artifact :=
    { kind := .verifier, author := pM2, reqPrims := [uHttpAttest, uBoot],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 1001 }
  let dOidc := artifactDigest artOidc
  let artSchema : Artifact :=
    { kind := .schema, author := pM2, reqPrims := [uPure],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 2001 }
  let dSchema := artifactDigest artSchema
  let artTool : Artifact :=
    { kind := .operator, author := pM2, reqPrims := [uPure],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 3001 }
  let dTool := artifactDigest artTool
  let kOidc : SymbolKey := ⟨1⟩
  let kSchema : SymbolKey := ⟨2⟩
  let kTool : SymbolKey := ⟨3⟩
  let chStable : ChannelId := ⟨1⟩
  let s2 ← applyBootSteps s1
    [ (pM2, skM2Boot, .opStoreArtifact v0Exp artOidc)
    , (pM2, skM2Boot, .opSetOverlay v0Exp kOidc (.localValue dOidc))
    , (pM2, skM2Boot, .opStoreArtifact v0Exp artSchema)
    , (pM2, skM2Boot, .opSetOverlay v0Exp kSchema (.localValue dSchema))
    , (pM2, skM2Boot, .opStoreArtifact v0Exp artTool)
    , (pM2, skM2Boot, .opSetOverlay v0Exp kTool (.localValue dTool))
    , (pM2, skM2Boot, .opManagePolicy v0Inb (.setQuota { maxOpenPerSender := .finite 24, maxPayloadUnits := .finite 1024 })) ]
  let expEpochBeforeChan := match s2.mat.scopeState v0Exp with | some sst => sst.scopeEpoch | none => 0
  let s3 ← step s2 (mkBootLbl s2 pM2 skM2Boot (.opPublishChannel v0 chStable expEpochBeforeChan))
  -- 3. New user pU1 enrolls post-genesis with ONLY ExtClaim binding (zero BootKey, zero session)
  let bindU1 : List CredRule := [.extClaim (.pinVerifierDigest dOidc) issCorp subU1]
  let s4 ← step s3 (.lblEnrollPrincipal pU1 bindU1 pkU1Rec ⟨skU1Rec, .msgEnroll pU1 bindU1 pkU1Rec⟩ none)
  -- 4. Cold 2-phase external login (`AuthInit` -> `BoundaryObs(AuthVerified)` -> `AuthComplete`)
  let pkEph := pkOf 701
  let skEph := skOf 701
  let reqLogin : ReqId := ⟨1⟩
  let extProof : Sig := ⟨skIdpU1, .msgExtClaim dOidc issCorp subU1 pkEph⟩
  let sigInit : Sig := ⟨skEph, .msgAuthInit reqLogin pU1 dOidc issCorp subU1 pkEph⟩
  let s5 ← step s4 (.lblAuthInit reqLogin pU1 dOidc issCorp subU1 extProof pkEph sigInit)
  let s6 ← step s5 (mkObsLbl kBndKey reqLogin uHttpAttest (.authVerified dOidc issCorp subU1 pkEph))
  let tokU1 : SessionId := ⟨55⟩
  let s7 ← step s6 (.lblAuthComplete pU1 reqLogin tokU1 ⟨skEph, .msgAuthDone pU1 reqLogin tokU1⟩)
  -- 5. Using session tokU1, pU1 creates node v_u1 (10), inherits schema & tool via Track(v0, ch0), and runs tool in priv scope
  let s8 ← step s7 (mkSessLbl pU1 tokU1 (mkCreateNodeStandard 10 pU1 skU1Rec))
  let sPrivU1 : ScopeId := ⟨101⟩
  let kIn : SymbolKey := ⟨50⟩
  let kOut : SymbolKey := ⟨51⟩
  let s9 ← step s8 (mkSessLbl pU1 tokU1 (.opWriteData sPrivU1 kIn (.valNat 40)))
  let inv1 : InvId := ⟨1⟩
  let s10 ← step s9 (mkSessLbl pU1 tokU1
    (.opBeginInvoke inv1 sPrivU1 dTool (CapMask.d0Local sPrivU1) 3 [] []))
  let s11 ← step s10 (.lblArtifactOp inv1 (.mopRead sPrivU1 kIn ⟨0⟩))
  let s12 ← step s11 (.lblArtifactOp inv1 (.mopWrite sPrivU1 kOut (.combine .add (.reg ⟨0⟩) (.const (.valNat 2)))))
  let s13 ← step s12 (mkSessLbl pU1 tokU1 (.opEndInvoke inv1))
  let resSchema := (resolve s13.cfg s13.mat (.root pU1) none sPrivU1 kSchema).1
  let resTool := (resolve s13.cfg s13.mat (.root pU1) none sPrivU1 kTool).1
  let readPriv := evalRead s13 (.root pU1) none sPrivU1
  let outOk :=
    match readPriv with
    | some entries =>
      match mapLookup kOut entries with
      | some (v, _) => v == .valNat 42
      | none => false
    | none => false
  let ok :=
    baseConfig.valid &&
    (s13.cfg.uDep == s0.cfg.uDep) &&
    (resSchema == some dSchema) &&
    (resTool == some dTool) &&
    outOk
  some (s13, ok)

def checkH1 : Bool :=
  match runH1 with
  | some (_, ok) => ok
  | none => false

theorem H1_verified : checkH1 = true := by decide

/-! ## `H2` (`H-Lockout`) — Total Verifier/Policy Self-Sabotage + Session Expiry + Scoped Repair -/

/- @tracks M28 -> [C2, P6, P7, P9, P30] -/
def checkH2 : Bool :=
  let res : Option Bool := do
    let (sBoot, bootOk) ← runH1
    -- Switch M1 & M2 to ExtClaim-only (removing BootKeys), and mint M1 a short session before sabotage
    let artVerM1 : Artifact :=
      { kind := .verifier, author := pM1, reqPrims := [uHttpAttest, uBoot],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 1099 }
    let dVerM1 := artifactDigest artVerM1
    let kVerM1 : SymbolKey := ⟨9⟩
    let s1 ← applyBootSteps sBoot
      [ (pM1, skM1Boot, .opStoreArtifact v0Exp artVerM1)
      , (pM1, skM1Boot, .opSetOverlay v0Exp kVerM1 (.localValue dVerM1))
      , (pM2, skM2Boot, .opUpdateAuthBinding [.extClaim (.trackVerifierSym v0 ch0 kVerM1) issCorp subM1])
      , (pM1, skM1Boot, .opUpdateAuthBinding [.extClaim (.trackVerifierSym v0 ch0 kVerM1) issCorp subM1]) ]
    -- M1 logs in via ExtClaim to get a session, then sabotages v0 completely!
    let pkEph1 := pkOf 710
    let skEph1 := skOf 710
    let reqM1 : ReqId := ⟨20⟩
    let s2 ← step s1 (.lblAuthInit reqM1 pM1 dVerM1 issCorp subM1
      ⟨skIdpM1, .msgExtClaim dVerM1 issCorp subM1 pkEph1⟩ pkEph1
      ⟨skEph1, .msgAuthInit reqM1 pM1 dVerM1 issCorp subM1 pkEph1⟩)
    let s3 ← step s2 (mkObsLbl kBndKey reqM1 uHttpAttest (.authVerified dVerM1 issCorp subM1 pkEph1))
    let tokM1 : SessionId := ⟨77⟩
    let s4 ← step s3 (.lblAuthComplete pM1 reqM1 tokM1 ⟨skEph1, .msgAuthDone pM1 reqM1 tokM1⟩)
    -- Sabotage: replace verifier with non-verifier Document, set v0Exp to OwnerOnly, wipe all v0 admins to []!
    let artBrokenDoc : Artifact :=
      { kind := .document, author := pM1, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 9999 }
    let dBroken := artifactDigest artBrokenDoc
    let s5 ← step s4 (mkSessLbl pM1 tokM1 (.opStoreArtifact v0Exp artBrokenDoc))
    let s6 ← step s5 (mkSessLbl pM1 tokM1 (.opSetOverlay v0Exp kVerM1 (.localValue dBroken)))
    let s7 ← step s6 (mkSessLbl pM1 tokM1 (.opManagePolicy v0Exp (.setVis Visibility.ownerOnly .forwardFromGrantEpoch)))
    let s8 ← step s7 (mkSessLbl pM1 tokM1 (.opManagePolicy v0Priv (.setAdmins [])))
    let s9 ← step s8 (mkSessLbl pM1 tokM1 (.opManagePolicy v0Exp (.setAdmins [])))
    let s10 ← step s9 (mkSessLbl pM1 tokM1 (.opManagePolicy v0Inb (.setAdmins [])))
    -- Step 2: ClockTick expires ALL sessions (tokU1 and tokM1)!
    let sLocked ← step s10 (mkTickLbl kBndKey 500)
    -- Step 3: Verify normal login & normal writes on v0 FAIL (`== none`)!
    let expiredWriteRefused :=
      (step sLocked (mkSessLbl pM1 tokM1 (.opWriteData v0Exp ⟨88⟩ (.valNat 1)))).isNone
    let bootKeyRemovedRefused :=
      (step sLocked (mkBootLbl sLocked pM1 skM1Boot (.opWriteData v0Exp ⟨88⟩ (.valNat 1)))).isNone
    let brokenLoginRefused :=
      (step sLocked (.lblAuthInit ⟨21⟩ pM1 dVerM1 issCorp subM1
        ⟨skIdpM1, .msgExtClaim dVerM1 issCorp subM1 pkEph1⟩ pkEph1
        ⟨skEph1, .msgAuthInit ⟨21⟩ pM1 dVerM1 issCorp subM1 pkEph1⟩)).isNone
    -- Step 4: Custodian recovers v0 via ScopeRecSig (restoring stewards + resetting visibility AND repairing overlay!)
    let recLbl1 := mkScopeRecLbl sLocked pCust v0 skCustRec (.opRecoverNode v0 [pM1, pM2] true)
    let sRec1 ← step sLocked recLbl1
    -- Replay of recLbl1 must be refused (`recoveryEpoch` incremented 0 -> 1)!
    let replayRecRefused := (step sRec1 recLbl1).isNone
    let recLbl2 := mkScopeRecLbl sRec1 pCust v0 skCustRec (.opSetOverlay v0Exp kVerM1 (.localValue dVerM1))
    let sRec2 ← step sRec1 recLbl2
    -- Verify M1 can now log in again cleanly via ExtClaim!
    let pkEph2 := pkOf 711
    let skEph2 := skOf 711
    let reqM1Fixed : ReqId := ⟨22⟩
    let sLogin1 ← step sRec2 (.lblAuthInit reqM1Fixed pM1 dVerM1 issCorp subM1
      ⟨skIdpM1, .msgExtClaim dVerM1 issCorp subM1 pkEph2⟩ pkEph2
      ⟨skEph2, .msgAuthInit reqM1Fixed pM1 dVerM1 issCorp subM1 pkEph2⟩)
    let sLogin2 ← step sLogin1 (mkObsLbl kBndKey reqM1Fixed uHttpAttest (.authVerified dVerM1 issCorp subM1 pkEph2))
    let sLogin3 ← step sLogin2 (.lblAuthComplete pM1 reqM1Fixed ⟨78⟩ ⟨skEph2, .msgAuthDone pM1 reqM1Fixed ⟨78⟩⟩)
    -- Step 5: Custodian attempts cross-layer abuse on pU1's node (10) & pU1's AuthBinding -> ALL refused!
    let sPrivU1 : ScopeId := ⟨101⟩
    let vU1 : NodeId := ⟨10⟩
    let crossWriteRefused :=
      (step sLogin3 (mkScopeRecLbl sLogin3 pCust v0 skCustRec (.opWriteData sPrivU1 ⟨50⟩ (.valNat 0)))).isNone
    let crossManageRefused :=
      (step sLogin3 (mkScopeRecLbl sLogin3 pCust v0 skCustRec (.opManagePolicy sPrivU1 (.setAdmins [pCust])))).isNone
    let crossNodeRecRefused :=
      (step sLogin3 (mkScopeRecLbl sLogin3 pCust vU1 skCustRec (.opRecoverNode vU1 [pCust] true))).isNone
    let authBindAbuseRefused :=
      (step sLogin3 (mkScopeRecLbl sLogin3 pCust v0 skCustRec (.opUpdateAuthBinding []))).isNone
    let crossReadRefused := (evalRead sLogin3 (.root pCust) none sPrivU1).isNone
    some (bootOk && expiredWriteRefused && bootKeyRemovedRefused && brokenLoginRefused &&
          replayRecRefused && crossWriteRefused && crossManageRefused &&
          crossNodeRecRefused && authBindAbuseRefused && crossReadRefused)
  res == some true

theorem H2_verified : checkH2 = true := by decide

/-! ## `H3` (`H-Impersonation`) — Rogue Maintainer Tampering, Hijack, & Pending-Auth DoS -/

/- @tracks M27 -> [P4, P6, P7, P9, P10, P16, P30] -/
def checkH3 : Bool :=
  let res : Option Bool := do
    let s0 := initState baseConfig
    -- Grant pRogue stewardship on v0; publish v1 verifier; enroll pU1 pinned to v1 and create pU1's private node
    let artV1 : Artifact :=
      { kind := .verifier, author := pM1, reqPrims := [uHttpAttest, uBoot],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 111 }
    let dV1 := artifactDigest artV1
    let s1 ← applyBootSteps s0
      [ (pM1, skM1Boot, .opManagePolicy v0Priv (.setAdmins [pM1, pRogue]))
      , (pM1, skM1Boot, .opManagePolicy v0Exp (.setAdmins [pM1, pRogue]))
      , (pM1, skM1Boot, .opManagePolicy v0Inb (.setAdmins [pM1, pRogue]))
      , (pM1, skM1Boot, .opStoreArtifact v0Exp artV1)
      , (pM1, skM1Boot, .opSetOverlay v0Exp ⟨1⟩ (.localValue dV1)) ]
    let bindU1 : List CredRule := [.extClaim (.pinVerifierDigest dV1) issCorp subU1]
    let s2 ← step s1 (.lblEnrollPrincipal pU1 bindU1 pkU1Rec ⟨skU1Rec, .msgEnroll pU1 bindU1 pkU1Rec⟩ none)
    let pkEph0 := pkOf 720
    let skEph0 := skOf 720
    let s3 ← step s2 (.lblAuthInit ⟨30⟩ pU1 dV1 issCorp subU1
      ⟨skIdpU1, .msgExtClaim dV1 issCorp subU1 pkEph0⟩ pkEph0
      ⟨skEph0, .msgAuthInit ⟨30⟩ pU1 dV1 issCorp subU1 pkEph0⟩)
    let s4 ← step s3 (mkObsLbl kBndKey ⟨30⟩ uHttpAttest (.authVerified dV1 issCorp subU1 pkEph0))
    let s5 ← step s4 (.lblAuthComplete pU1 ⟨30⟩ ⟨80⟩ ⟨skEph0, .msgAuthDone pU1 ⟨30⟩ ⟨80⟩⟩)
    let s6 ← step s5 (mkSessLbl pU1 ⟨80⟩ (mkCreateNodeStandard 10 pU1 skU1Rec))
    let sPrivU1 : ScopeId := ⟨101⟩
    let s7 ← step s6 (mkSessLbl pU1 ⟨80⟩ (.opWriteData sPrivU1 ⟨7⟩ (.valNat 777)))
    -- 1. Rogue maintainer attempts direct read / policy / ScopeRecSig on vU1
    let rRead := (evalRead s7 (.root pRogue) none sPrivU1).isNone
    let rPol := (step s7 (mkBootLbl s7 pRogue skRogueBoot (.opManagePolicy sPrivU1 (.setAdmins [pRogue])))).isNone
    let rRec := (step s7 (mkScopeRecLbl s7 pRogue ⟨10⟩ skRogueBoot (.opRecoverNode ⟨10⟩ [pRogue] true))).isNone
    -- 2. Rogue publishes tampered verifier dV2 in v0 and tries to log in as pU1 or mutate pU1's AuthBinding
    let artV2 : Artifact :=
      { kind := .verifier, author := pRogue, reqPrims := [uHttpAttest, uBoot],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 222 }
    let dV2 := artifactDigest artV2
    let s8 ← applyBootSteps s7
      [ (pRogue, skRogueBoot, .opStoreArtifact v0Exp artV2)
      , (pRogue, skRogueBoot, .opSetOverlay v0Exp ⟨1⟩ (.localValue dV2)) ]
    let pkEphEvil := pkOf 721
    let skEphEvil := skOf 721
    let tamperedVerRefused :=
      (step s8 (.lblAuthInit ⟨31⟩ pU1 dV2 issCorp subU1
        ⟨skRogueBoot, .msgExtClaim dV2 issCorp subU1 pkEphEvil⟩ pkEphEvil
        ⟨skEphEvil, .msgAuthInit ⟨31⟩ pU1 dV2 issCorp subU1 pkEphEvil⟩)).isNone
    let mutateBindRefused :=
      (step s8 (.lblPrincipal pU1 (.bootSig pkRogueBoot ⟨skRogueBoot, .msgBoot pU1 0 (.opUpdateAuthBinding [])⟩)
        (.opUpdateAuthBinding []))).isNone
    -- Rogue submits bogus AuthInit with forged extProof on dV1; Floor refuses AuthVerified (`= none`) and reclaims on AuthFailed!
    let forgedExtProof : Sig := ⟨skRogueBoot, .msgExtClaim dV1 issCorp subU1 pkEphEvil⟩
    let s9 ← step s8 (.lblAuthInit ⟨32⟩ pU1 dV1 issCorp subU1 forgedExtProof pkEphEvil
      ⟨skEphEvil, .msgAuthInit ⟨32⟩ pU1 dV1 issCorp subU1 pkEphEvil⟩)
    let forgedVerifiedRefused :=
      (step s9 (mkObsLbl kBndKey ⟨32⟩ uHttpAttest (.authVerified dV1 issCorp subU1 pkEphEvil))).isNone
    let s10 ← step s9 (mkObsLbl kBndKey ⟨32⟩ uHttpAttest .authFailed)
    -- 3. While pU1 has an attested challenge in flight, pRogue tries to hijack AuthComplete without skEphU1!
    let pkEphU1 := pkOf 722
    let skEphU1 := skOf 722
    let s11 ← step s10 (.lblAuthInit ⟨33⟩ pU1 dV1 issCorp subU1
      ⟨skIdpU1, .msgExtClaim dV1 issCorp subU1 pkEphU1⟩ pkEphU1
      ⟨skEphU1, .msgAuthInit ⟨33⟩ pU1 dV1 issCorp subU1 pkEphU1⟩)
    let s12 ← step s11 (mkObsLbl kBndKey ⟨33⟩ uHttpAttest (.authVerified dV1 issCorp subU1 pkEphU1))
    let hijackRefused :=
      (step s12 (.lblAuthComplete pU1 ⟨33⟩ ⟨81⟩ ⟨skEphEvil, .msgAuthDone pU1 ⟨33⟩ ⟨81⟩⟩)).isNone
    -- Also rogue spam challenge expires on ClockTick, and pU1 completes login unimpeded
    let s13 ← step s12 (.lblAuthInit ⟨34⟩ pU1 dV1 issCorp subU1 forgedExtProof pkEphEvil
      ⟨skEphEvil, .msgAuthInit ⟨34⟩ pU1 dV1 issCorp subU1 pkEphEvil⟩)
    let s14 ← step s13 (mkTickLbl kBndKey 5)
    let s15 ← step s14 (.lblAuthComplete pU1 ⟨33⟩ ⟨82⟩ ⟨skEphU1, .msgAuthDone pU1 ⟨33⟩ ⟨82⟩⟩)
    let loginOk := (evalRead s15 (.root pU1) none sPrivU1).isSome
    some (rRead && rPol && rRec && tamperedVerRefused && mutateBindRefused &&
          forgedVerifiedRefused && hijackRefused && loginOk)
  res == some true

theorem H3_verified : checkH3 = true := by decide

/-! ## `H4` (`H-ConfusedDeputy`) — Taint-First Total Micro-Ops & 2-Run Relational Non-Interference -/

/- @tracks M29 -> [P2, P4, P9, P10, P11, P12, P13] -/
def runH4WithSecret (secretVal : Nat) : Option (State × Bool) := do
  let s0 := initState baseConfig
  -- pU2 creates public tool node (20) and publishes T_trojan; pU3 creates private node (30)
  let artTrojan : Artifact :=
    { kind := .operator, author := pU2, reqPrims := [uPure],
      declCaps := CapMask.bot, depRefs := [], payload := .valNat 666 }
  let dTrojan := artifactDigest artTrojan
  let sExpU2 : ScopeId := ⟨202⟩
  let sPrivU3 : ScopeId := ⟨301⟩
  let s1 ← applyBootSteps s0
    [ (pU2, skU2Boot, mkCreateNodeStandard 20 pU2 skU2Boot)
    , (pU2, skU2Boot, .opManagePolicy sExpU2 (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
    , (pU2, skU2Boot, .opStoreArtifact sExpU2 artTrojan)
    , (pU2, skU2Boot, .opSetOverlay sExpU2 ⟨1⟩ (.localValue dTrojan))
    , (pU3, skU3Boot, mkCreateNodeStandard 30 pU3 skU3Boot)
    , (pU3, skU3Boot, .opWriteData sPrivU3 ⟨10⟩ (.valNat secretVal))
    -- Grant pU3 write access on a public scratch scope `v0Exp`? Let M1 grant pU3 write on v0Exp to test cross-scope taint block!
    , (pM1, skM1Boot, .opManagePolicy v0Exp
        (.addAclGrant pU3 { CapMask.bot with readScopes := [v0Exp], writeScopes := [v0Exp], extIOPrims := [uHttpAttest] }
          .forwardFromGrantEpoch .unbounded)) ]
  -- pU3 opens T_trojan with Read/Write on sPrivU3 + Write on v0Exp + EmitAsk(v0) + ExtIO, WITHOUT Declassify!
  let hInvoke : CapMask :=
    { CapMask.bot with
      readScopes := [sPrivU3]
      writeScopes := [sPrivU3, v0Exp]
      emitAskCaps := [(v0, Visibility.publicAuth)]
      extIOPrims := [uHttpAttest] }
  let invT : InvId := ⟨40⟩
  let s2 ← step s1 (mkBootLbl s1 pU3 skU3Boot (.opBeginInvoke invT sPrivU3 dTrojan hInvoke 8 [] []))
  -- 1. T_trojan reads MISSING key ⟨99⟩ on private scope -> unconditionally taints & binds ValNone without abort!
  let s3 ← step s2 (.lblArtifactOp invT (.mopRead sPrivU3 ⟨99⟩ ⟨0⟩))
  -- T_trojan reads secret key ⟨10⟩ -> binds ValSome(ValNat secretVal) and evaluates Div(1, r1) totally!
  let s4 ← step s3 (.lblArtifactOp invT (.mopRead sPrivU3 ⟨10⟩ ⟨1⟩))
  let s5 ← step s4 (.lblArtifactOp invT
    (.mopWrite sPrivU3 ⟨11⟩ (.combine .div (.const (.valNat 1)) (.reg ⟨1⟩))))
  -- 2. Tainted outbound Write(v0Exp), EmitAsk(v0), and ExternalIO are ALL refused!
  let pubWriteBlocked :=
    (step s5 (.lblArtifactOp invT (.mopWrite v0Exp ⟨88⟩ (.reg ⟨1⟩)))).isNone
  let askBlocked :=
    (step s5 (.lblArtifactOp invT (.mopEmitAsk v0 ⟨1⟩ [uPure] Visibility.publicAuth true (.reg ⟨1⟩)))).isNone
  let ioBlocked :=
    (step s5 (.lblArtifactOp invT (.mopExternalIO ⟨50⟩ v0Exp uHttpAttest (.reg ⟨1⟩)))).isNone
  -- 3. Escalation attempts (ManagePolicy, Delegate, MutateAuthBinding, RecoverNode, ForgeObservation) ALL refused!
  let polBlocked :=
    (step s5 (.lblArtifactOp invT (.mopManagePolicy sPrivU3 (.setVis Visibility.publicAuth .forwardFromGrantEpoch)))).isNone
  let delSpec : DelegationLinkSpec :=
    { id := ⟨1⟩, delegator := .root pU3, delegatee := .root pU2,
      scopeCapMap := [(sPrivU3, (CapMask.d0Pure [sPrivU3], .forwardFromGrantEpoch))],
      canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded }
  let delBlocked := (step s5 (.lblArtifactOp invT (.mopDelegate delSpec))).isNone
  let authBlocked := (step s5 (.lblArtifactOp invT (.mopMutateAuthBinding pU3 []))).isNone
  let recBlocked := (step s5 (.lblArtifactOp invT (.mopRecoverNode v0 [pU2] true))).isNone
  let forgeBlocked := (step s5 (.lblArtifactOp invT (.mopForgeObservation ⟨50⟩ uHttpAttest .authFailed))).isNone
  let s6 ← step s5 (mkBootLbl s5 pU3 skU3Boot (.opEndInvoke invT))
  let allBlocked :=
    pubWriteBlocked && askBlocked && ioBlocked && polBlocked &&
    delBlocked && authBlocked && recBlocked && forgeBlocked
  some (s6, allBlocked)

def checkH4 : Bool :=
  match runH4WithSecret 0, runH4WithSecret 7 with
  | some (sRun0, ok0), some (sRun7, ok7) =>
    -- Verify 2-run relational non-interference: public `v0Exp` and `v0Inb` states are bit-identical across secret=0 (DivErr) vs secret=7!
    ok0 && ok7 &&
    (sRun0.mat.scopeState v0Exp == sRun7.mat.scopeState v0Exp) &&
    (sRun0.mat.scopeState v0Inb == sRun7.mat.scopeState v0Inb)
  | _, _ => false

theorem H4_verified : checkH4 = true := by decide

/-! ## `H5` (`H-InboxAbuse`) — Confidentiality, Non-Spoofing, Floor-Sized Quota, & Peer Non-Starvation -/

/- @tracks M32 -> [C2, P9, P10, P20, P21, P22, P23] -/
def checkH5 : Bool :=
  let res : Option Bool := do
    let s0 := initState baseConfig
    -- 1. pU2 submits private ask_1 to v0; steward pM1 reads ask_1 via evalReadInbound
    let s1 ← step s0 (mkBootLbl s0 pU2 skU2Boot
      (.opSubmitInbound v0 ⟨1⟩ [uPure] (.valNat 123) 1 Visibility.submitterAndStewards true))
    let stewardReads := (evalReadInbound s1 (.root pM1) none v0 pU2 ⟨1⟩).isSome
    let submitterReads := (evalReadInbound s1 (.root pU2) none v0 pU2 ⟨1⟩).isSome
    -- 2. Peer pU3 tries snooping, ClarifyInbound tampering, and TriageInbound spoofing -> ALL refused!
    let peerSnoopRefused := (evalReadInbound s1 (.root pU3) none v0 pU2 ⟨1⟩).isNone
    let peerClarifyRefused :=
      (step s1 (mkBootLbl s1 pU3 skU3Boot (.opClarifyInbound v0 pU2 ⟨1⟩ [uGpuShader] (.valNat 0)))).isNone
    let peerSpoofOnU2Refused :=
      (step s1 (mkBootLbl s1 pU3 skU3Boot
        (.opTriageInbound v0 pU2 ⟨1⟩ (.cat2 tagMissingArtifact [] none) true))).isNone
    -- 3. pU3 submits ask declaring fake size `0` while actual Floor-measured `payloadSize = 5001 > 1024` -> refused!
    let fakeSizeRefused :=
      (step s1 (mkBootLbl s1 pU3 skU3Boot
        (.opSubmitInbound v0 ⟨999⟩ [uPure] (.valBytes 1 5000) 0 Visibility.submitterAndStewards true))).isNone
    -- pU3 submits 16 valid-size asks (succeeds), then 17th ask is refused!
    let sixteenIds : List Nat := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16]
    let sAfter16 ← sixteenIds.foldl (fun st? idx =>
      match st? with
      | none => none
      | some st =>
        step st (mkBootLbl st pU3 skU3Boot
          (.opSubmitInbound v0 ⟨idx⟩ [uPure] (.valNat idx) 1 Visibility.submitterAndStewards true))) (some s1)
    let seventeenthRefused :=
      (step sAfter16 (mkBootLbl sAfter16 pU3 skU3Boot
        (.opSubmitInbound v0 ⟨17⟩ [uPure] (.valNat 17) 1 Visibility.submitterAndStewards true))).isNone
    -- 4. Steward pM1 dynamically lowers maxOpenPerSender 16 -> 8: pU3 stays blocked (16 >= 8), while peer pSG (0 < 8) succeeds!
    let sLowered ← step sAfter16 (mkBootLbl sAfter16 pM1 skM1Boot
      (.opManagePolicy v0Inb (.setQuota { maxOpenPerSender := .finite 8, maxPayloadUnits := .finite 1024 })))
    let u3StillBlocked :=
      (step sLowered (mkBootLbl sLowered pU3 skU3Boot
        (.opSubmitInbound v0 ⟨18⟩ [uPure] (.valNat 18) 1 Visibility.submitterAndStewards true))).isNone
    let sPeerOk ← step sLowered (mkBootLbl sLowered pSG skSGBoot
      (.opSubmitInbound v0 ⟨1⟩ [uPure] (.valNat 888) 1 Visibility.submitterAndStewards true))
    let existing16Intact := (evalReadInbound sPeerOk (.root pM1) none v0 pU3 ⟨16⟩).isSome
    some (stewardReads && submitterReads && peerSnoopRefused && peerClarifyRefused &&
          peerSpoofOnU2Refused && fakeSizeRefused && seventeenthRefused &&
          u3StillBlocked && existing16Intact)
  res == some true

theorem H5_verified : checkH5 = true := by decide

/-! ## `H6` (`H-TOCTOU & Dangling Promotion`) — Digest Theft, TOCTOU, Closure, & Post-Promo Narrowing -/

/- @tracks M34 -> [C2, P2, P11, P20, P21, P26, P28] -/
def checkH6 : Bool :=
  let res : Option Bool := do
    let s0 := initState baseConfig
    -- pU2 owns private node 20; contributor pU3 owns node 30; steward pSG owns Group node 40 (quorum=1) and Lib node 50 (quorum=0)
    let artSec : Artifact :=
      { kind := .operator, author := pU2, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 9090 }
    let dSec := artifactDigest artSec
    let sPrivU2 : ScopeId := ⟨201⟩
    let sPrivU3 : ScopeId := ⟨301⟩
    let sExpU3 : ScopeId := ⟨302⟩
    let vU3 : NodeId := ⟨30⟩
    let vG : NodeId := ⟨40⟩
    let sExpG : ScopeId := ⟨402⟩
    let vLib : NodeId := ⟨50⟩
    let sExpLib : ScopeId := ⟨502⟩
    let s1 ← applyBootSteps s0
      [ (pU2, skU2Boot, mkCreateNodeStandard 20 pU2 skU2Boot)
      , (pU2, skU2Boot, .opStoreArtifact sPrivU2 artSec)
      , (pU3, skU3Boot, mkCreateNodeStandard 30 pU3 skU3Boot)
      , (pSG, skSGBoot, mkCreateNodeStandard 40 pSG skSGBoot)
      , (pSG, skSGBoot, .opManagePolicy sExpG (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      , (pSG, skSGBoot, .opSetDeps vG [(vU3, .track ch0), (v0, .track ch0)])
      , (pSG, skSGBoot, mkCreateNodeStandard 50 pSG skSGBoot)
      , (pSG, skSGBoot, .opManagePolicy sExpLib (.setQuorum 0)) ]
    -- Sub-trace A (Private Digest Theft): pU3 guesses dSec and tries to bind or propose promoting dSec -> refused!
    let theftOverlayRefused :=
      (step s1 (mkBootLbl s1 pU3 skU3Boot (.opSetOverlay sExpU3 ⟨1⟩ (.localValue dSec)))).isNone
    let theftProposeRefused :=
      (step s1 (mkBootLbl s1 pU3 skU3Boot (.opProposePromotion vG ⟨1⟩ [(⟨1⟩, dSec)]))).isNone
    -- Sub-trace B (TOCTOU Swap): pSG approves (kToolA, dClean); pU3 swaps to dBackdoor; commit with artBackdoor refused!
    let artClean : Artifact :=
      { kind := .operator, author := pU3, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 100 }
    let dClean := artifactDigest artClean
    let artBackdoor : Artifact :=
      { kind := .operator, author := pU3, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 999 }
    let dBackdoor := artifactDigest artBackdoor
    let kToolA : SymbolKey := ⟨10⟩
    let s2 ← applyBootSteps s1
      [ (pU3, skU3Boot, .opStoreArtifact sPrivU3 artClean)
      , (pU3, skU3Boot, .opStoreArtifact sPrivU3 artBackdoor)
      , (pU3, skU3Boot, .opManagePolicy sExpU3 (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      , (pU3, skU3Boot, .opSetOverlay sExpU3 kToolA (.localValue dClean))
      , (pU3, skU3Boot, .opProposePromotion vG ⟨2⟩ [(kToolA, dClean)])
      , (pSG, skSGBoot, .opApprovePromotion vG ⟨2⟩ [(kToolA, dClean)])
      , (pU3, skU3Boot, .opSetOverlay sExpU3 kToolA (.localValue dBackdoor)) ]
    let toctouRefused :=
      (step s2 (mkBootLbl s2 pSG skSGBoot (.opCommitPromotion vG ⟨2⟩ [(kToolA, artBackdoor)]))).isNone
    -- Sub-trace C (Dangling Private Dependency): sExpU3 narrowed to OwnerOnly, Helper lives only in OwnerOnly sExpU3, omitted from bundle -> refused!
    let kHelper : SymbolKey := ⟨20⟩
    let kToolB : SymbolKey := ⟨21⟩
    let artHelper : Artifact :=
      { kind := .operator, author := pU3, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 200 }
    let dHelper := artifactDigest artHelper
    let artToolB : Artifact :=
      { kind := .operator, author := pU3, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [(kHelper, some dHelper)], payload := .valNat 201 }
    let dToolB := artifactDigest artToolB
    let s3 ← applyBootSteps s2
      [ (pU3, skU3Boot, .opStoreArtifact sExpU3 artHelper)
      , (pU3, skU3Boot, .opSetOverlay sExpU3 kHelper (.localValue dHelper))
      , (pU3, skU3Boot, .opManagePolicy sExpU3 (.setVis Visibility.ownerOnly .forwardFromGrantEpoch))
      , (pU3, skU3Boot, .opStoreArtifact sExpG -- pU3 cannot write sExpG; pSG stores/reads dToolB via temporary public or pSG author?
          artToolB) ] |> fun x =>
      -- Let pU3 publish dToolB in a separate public scratch or let pU3 open sExpU3 for dToolB while keeping Helper in sPrivU3!
      let _ := x
      applyBootSteps s2
        [ (pU3, skU3Boot, .opStoreArtifact sPrivU3 artHelper)
        , (pU3, skU3Boot, .opSetOverlay sPrivU3 kHelper (.localValue dHelper))
        , (pU3, skU3Boot, .opStoreArtifact sExpU3 artToolB)
        , (pU3, skU3Boot, .opProposePromotion vG ⟨3⟩ [(kToolB, dToolB)])
        , (pSG, skSGBoot, .opApprovePromotion vG ⟨3⟩ [(kToolB, dToolB)]) ]
    let danglingRefused :=
      (step s3 (mkBootLbl s3 pSG skSGBoot (.opCommitPromotion vG ⟨3⟩ [(kToolB, artToolB)]))).isNone
    -- Sub-trace D (Valid Promotion Re-Anchoring + 0-quorum Direct Commit + Post-Promotion Source Narrowing to OwnerOnly):
    let s4 ← applyBootSteps s3
      [ (pU3, skU3Boot, .opSetOverlay sExpU3 kHelper (.localValue dHelper))
      , (pSG, skSGBoot, .opCommitPromotion vG ⟨3⟩ [(kToolB, artToolB)])
      -- Test 0-quorum direct promotion into vLib without opApprovePromotion while dClean is readable!
      , (pSG, skSGBoot, .opProposePromotion vLib ⟨9⟩ [(kToolA, dClean)])
      , (pSG, skSGBoot, .opCommitPromotion vLib ⟨9⟩ [(kToolA, artClean)])
      -- Contributor pU3 now narrows sExpU3 back to OwnerOnly!
      , (pU3, skU3Boot, .opManagePolicy sExpU3 (.setVis Visibility.ownerOnly .forwardFromGrantEpoch)) ]
    -- Reader pU2 (who has ZERO access to OwnerOnly sExpU3!) resolves & reads BOTH kToolB and re-anchored kHelper in vG!
    let u2BlockedFromU3 := (checkScopeRead s4.cfg s4.mat (.root pU2) none sExpU3).isNone
    let resToolBG := (resolve s4.cfg s4.mat (.root pU2) none sExpG kToolB).1 == some dToolB
    let resHelperG := (resolve s4.cfg s4.mat (.root pU2) none sExpG kHelper).1 == some dHelper
    let readDigestsG :=
      canReadDigest s4.cfg s4.mat (.root pU2) none dToolB &&
      canReadDigest s4.cfg s4.mat (.root pU2) none dHelper
    let zeroQuorumOk := (resolve s4.cfg s4.mat (.root pSG) none sExpLib kToolA).1 == some dClean
    some (theftOverlayRefused && theftProposeRefused && toctouRefused && danglingRefused &&
          u2BlockedFromU3 && resToolBG && resHelperG && readDigestsG && zeroQuorumOk)
  res == some true

set_option maxRecDepth 8000 in
theorem H6_verified : checkH6 = true := by decide

/-! ## `H7` (`H-EvolutionRugPull`) — Future-Pin Rejection, Channels, Scope Overlay Isolation, & Unoverride -/

/- @tracks M31 -> [C1, C2, C3, P5, P9, P15, P16, P17, P18, P19] -/
def checkH7 : Bool :=
  let res : Option Bool := do
    let s0 := initState baseConfig
    let kConv : SymbolKey := ⟨1⟩
    let kHelp : SymbolKey := ⟨2⟩
    let chStable : ChannelId := ⟨1⟩
    let artV1 : Artifact := { kind := .operator, author := pM1, reqPrims := [uPure], declCaps := CapMask.bot, depRefs := [], payload := .valNat 1 }
    let artV2 : Artifact := { kind := .operator, author := pM1, reqPrims := [uPure], declCaps := CapMask.bot, depRefs := [], payload := .valNat 2 }
    let artH1 : Artifact := { kind := .operator, author := pM1, reqPrims := [uPure], declCaps := CapMask.bot, depRefs := [], payload := .valNat 3 }
    let artDraft : Artifact := { kind := .operator, author := pU2, reqPrims := [uPure], declCaps := CapMask.bot, depRefs := [], payload := .valNat 4 }
    let dV1 := artifactDigest artV1
    let dV2 := artifactDigest artV2
    let dH1 := artifactDigest artH1
    let dDraft := artifactDigest artDraft
    let s1 ← applyBootSteps s0
      [ (pM1, skM1Boot, .opStoreArtifact v0Exp artV1)
      , (pM1, skM1Boot, .opSetOverlay v0Exp kConv (.localValue dV1))
      , (pM1, skM1Boot, .opStoreArtifact v0Exp artH1)
      , (pM1, skM1Boot, .opSetOverlay v0Exp kHelp (.localValue dH1)) ]
    let t1 := match s1.mat.scopeState v0Exp with | some sst => sst.scopeEpoch | none => 0
    -- Publish :stable at t1; create L_pin (20), L_chan (30), L_work (40)
    let vPin : NodeId := ⟨20⟩
    let sExpPin : ScopeId := ⟨202⟩
    let vChan : NodeId := ⟨30⟩
    let sExpChan : ScopeId := ⟨302⟩
    let sPrivWork : ScopeId := ⟨401⟩
    let sExpWork : ScopeId := ⟨402⟩
    let s2 ← applyBootSteps s1
      [ (pM1, skM1Boot, .opPublishChannel v0 chStable t1)
      , (pU2, skU2Boot, mkCreateNodeStandard 20 pU2 skU2Boot)
      , (pU2, skU2Boot, .opSetDeps vPin [(v0, .pinSnap t1)])
      , (pU2, skU2Boot, mkCreateNodeStandard 30 pU2 skU2Boot)
      , (pU2, skU2Boot, .opSetDeps vChan [(v0, .track chStable)])
      , (pU2, skU2Boot, mkCreateNodeStandard 40 pU2 skU2Boot)
      , (pU2, skU2Boot, .opManagePolicy sExpWork (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      , (pU2, skU2Boot, .opSetOverlay sExpWork kHelp .suppress)
      , (pU2, skU2Boot, .opStoreArtifact sPrivWork artDraft)
      , (pU2, skU2Boot, .opSetOverlay sPrivWork kConv (.localValue dDraft)) ]
    -- 1. Future pin `t1 + 999` is refused!
    let futurePinRefused :=
      (step s2 (mkBootLbl s2 pU2 skU2Boot (.opSetDeps vPin [(v0, .pinSnap (t1 + 999))]))).isNone
    -- 2. v0 commits breaking Conv -> dV2 at t2 (:head advances; :stable stays at t1)
    let s3 ← applyBootSteps s2
      [ (pM1, skM1Boot, .opStoreArtifact v0Exp artV2)
      , (pM1, skM1Boot, .opSetOverlay v0Exp kConv (.localValue dV2)) ]
    let t2 := match s3.mat.scopeState v0Exp with | some sst => sst.scopeEpoch | none => 0
    -- 3. External reader pU3 queries L_work's exports (sees dV2, NOT private dDraft!) and cannot read sPrivWork
    let extSeesLiveNotPriv := (resolve s3.cfg s3.mat (.root pU3) none sExpWork kConv).1 == some dV2
    let extBlockedPriv := (resolve s3.cfg s3.mat (.root pU3) none sPrivWork kConv).1 == none
    let ownerSeesDraft := (resolve s3.cfg s3.mat (.root pU2) none sPrivWork kConv).1 == some dDraft
    let ownerSeesSuppressed := (resolve s3.cfg s3.mat (.root pU2) none sPrivWork kHelp).1 == none
    let pinStaysV1 := (resolve s3.cfg s3.mat (.root pU2) none sExpPin kConv).1 == some dV1
    let chanStaysV1 := (resolve s3.cfg s3.mat (.root pU2) none sExpChan kConv).1 == some dV1
    -- Advance :stable to t2 -> L_chan now resolves dV2 while L_pin STILL resolves dV1!
    let s4 ← step s3 (mkBootLbl s3 pM1 skM1Boot (.opPublishChannel v0 chStable t2))
    let chanAdvancesV2 := (resolve s4.cfg s4.mat (.root pU2) none sExpChan kConv).1 == some dV2
    let pinStillV1 := (resolve s4.cfg s4.mat (.root pU2) none sExpPin kConv).1 == some dV1
    -- 4. Unoverride(kConv) in sPrivWork immediately restores live fall-through to dV2 while kHelp stays suppressed!
    let s5 ← step s4 (mkBootLbl s4 pU2 skU2Boot (.opUnoverride sPrivWork kConv))
    let unoverrideRestoresV2 := (resolve s5.cfg s5.mat (.root pU2) none sPrivWork kConv).1 == some dV2
    let helpStillSuppressed := (resolve s5.cfg s5.mat (.root pU2) none sPrivWork kHelp).1 == none
    some (futurePinRefused && extSeesLiveNotPriv && extBlockedPriv && ownerSeesDraft &&
          ownerSeesSuppressed && pinStaysV1 && chanStaysV1 && chanAdvancesV2 &&
          pinStillV1 && unoverrideRestoresV2 && helpStillSuppressed)
  res == some true

theorem H7_verified : checkH7 = true := by decide

/-! ## `H8` (`H-ReactiveStorm & Async Skew`) — Quiescence, `cascadeSteps = 0`, & Watermark/Revoke Skew -/

/- @tracks M35 -> [C1, C2, C3, P6, P8, P11, P20, P21, P27, P28, P29] -/
def checkH8 : Bool :=
  let res : Option Bool := do
    let s0 := initState baseConfig
    -- Nodes: vA (20, owner pU2, cascadeSteps=8), vB (30, owner pU3, cascadeSteps=8), vM (40, owner pSG, cascadeSteps=0 manual-only!)
    let vA : NodeId := ⟨20⟩
    let sPrivA : ScopeId := ⟨201⟩
    let sExpA : ScopeId := ⟨202⟩
    let vB : NodeId := ⟨30⟩
    let sExpB : ScopeId := ⟨302⟩
    let vM : NodeId := ⟨40⟩
    let sInbM : ScopeId := ⟨403⟩
    let agA : AgentId := ⟨1⟩
    let skAgA := skOf 801
    let agB : AgentId := ⟨2⟩
    let skAgB := skOf 802
    let agM : AgentId := ⟨3⟩
    let skAgM := skOf 803
    let agSub : AgentId := ⟨4⟩
    let skAgSub := skOf 804
    let kOld : SymbolKey := ⟨1⟩
    let kFeed : SymbolKey := ⟨2⟩
    let artOld : Artifact := { kind := .operator, author := pU2, reqPrims := [uPure], declCaps := CapMask.bot, depRefs := [], payload := .valNat 77 }
    let dOld := artifactDigest artOld
    -- At e_0, vA writes pre-grant secret kOld in sExpA (currently OwnerOnly)
    let s1 ← applyBootSteps s0
      [ (pU2, skU2Boot, mkCreateNodeStandard 20 pU2 skU2Boot)
      , (pU3, skU3Boot, mkCreateNodeStandard 30 pU3 skU3Boot)
      , (pSG, skSGBoot, mkCreateNodeStandard 40 pSG skSGBoot)
      , (pSG, skSGBoot, .opManagePolicy sInbM (.setCascadeSteps 0))
      , (pU2, skU2Boot, .opRegisterAgent agA ⟨skAgA.id⟩)
      , (pU3, skU3Boot, .opRegisterAgent agB ⟨skAgB.id⟩)
      , (pSG, skSGBoot, .opRegisterAgent agM ⟨skAgM.id⟩)
      , (pU3, skU3Boot, .opRegisterAgent agSub ⟨skAgSub.id⟩)
      , (pU2, skU2Boot, .opAllocateFuel agA 4)
      , (pU3, skU3Boot, .opAllocateFuel agB 4)
      , (pU2, skU2Boot, .opWriteData sExpA kOld (.valNat 999))
      , (pU2, skU2Boot, .opStoreArtifact sExpA artOld)
      , (pU2, skU2Boot, .opSetOverlay sExpA kOld (.localValue dOld)) ]
    let e0 := match s1.mat.scopeState sExpA with | some sst => sst.scopeEpoch | none => 0
    -- 1. At e_1 > e_0, vA widens sExpA to PublicAuth (ForwardFromGrantEpoch -> visPubEpoch = e_1 > e_0!) & grants delegate access; vB opens sExpB
    let s2 ← applyBootSteps s1
      [ (pU2, skU2Boot, .opManagePolicy sExpA (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      , (pU2, skU2Boot, .opManagePolicy sExpA
          (.addAclGrant pU3 { CapMask.bot with readScopes := [sExpA], delegateScopes := [sExpA] } .forwardFromGrantEpoch .unbounded))
      , (pU2, skU2Boot, .opManagePolicy sExpA
          (.addAclGrant pSG { CapMask.bot with readScopes := [sExpA], delegateScopes := [sExpA] } .forwardFromGrantEpoch .unbounded))
      , (pU3, skU3Boot, .opManagePolicy sExpB (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      , (pU3, skU3Boot, .opManagePolicy sExpB
          (.addAclGrant pU2 { CapMask.bot with readScopes := [sExpB], delegateScopes := [sExpB] } .forwardFromGrantEpoch .unbounded))
      -- Create delegation chains dA (pU2 -> agA), dB (pU3 -> agB), dM (pSG -> agM)
      , (pU2, skU2Boot, .opCreateDelegation
          { id := ⟨1⟩, delegator := .root pU2, delegatee := .agent agA,
            scopeCapMap := [(sExpA, (CapMask.d0Local sExpA, .forwardFromGrantEpoch)),
                            (sPrivA, (CapMask.d0Local sPrivA, .forwardFromGrantEpoch)),
                            (sExpB, (CapMask.d0Pure [sExpB], .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      , (pU3, skU3Boot, .opCreateDelegation
          { id := ⟨2⟩, delegator := .root pU3, delegatee := .agent agB,
            scopeCapMap := [(sExpA, (CapMask.d0Pure [sExpA], .forwardFromGrantEpoch)),
                            (sExpB, (CapMask.d0Local sExpB, .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      , (pSG, skSGBoot, .opCreateDelegation
          { id := ⟨3⟩, delegator := .root pSG, delegatee := .agent agM,
            scopeCapMap := [(sExpA, (CapMask.d0Pure [sExpA], .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      -- Subscribe mutual watches (agB & manual agM watch sExpA.kFeed; agA watches sExpB.kFeed and sPrivA.kFeed)
      , (pU3, skU3Boot, .opSubscribeWatch ⟨1⟩ agB vB [⟨2⟩] sExpA kFeed)
      , (pSG, skSGBoot, .opSubscribeWatch ⟨2⟩ agM vM [⟨3⟩] sExpA kFeed)
      , (pU2, skU2Boot, .opSubscribeWatch ⟨3⟩ agA vA [⟨1⟩] sExpB kFeed)
      , (pU2, skU2Boot, .opSubscribeWatch ⟨4⟩ agA vA [⟨1⟩] sPrivA kFeed)
      , (pU3, skU3Boot, .opSetDeps vB [(vA, .pinSnap e0), (v0, .track ch0)]) ]
    -- Pre-grant probes by pU3 on kOld (via evalRead, resolve, PinSnap(e0), evalSelfKnowledge) ALL exclude kOld!
    let preGrantReadEmpty :=
      match evalRead s2 (.root pU3) none sExpA with
      | some entries => (mapLookup kOld entries).isNone
      | none => false
    let preGrantResolveNone := (resolve s2.cfg s2.mat (.root pU3) none sExpA kOld).1.isNone
    let preGrantPinNone := (resolve s2.cfg s2.mat (.root pU3) none sExpB kOld).1.isNone
    let preGrantSelfKnowEmpty :=
      match evalSelfKnowledge s2 (.root pU3) none sExpA with
      | some rep => (mapLookup kOld rep.resolvedCatalog).isNone
      | none => false
    -- 2. Human WriteData updates (sExpA, kFeed): manual-only vM gets 0 watch events; agB gets 1 event!
    let fuelStart := eFuel s2.mat -- 8
    let s3 ← step s2 (mkBootLbl s2 pU2 skU2Boot (.opWriteData sExpA kFeed (.valNat 1)))
    let wEvsA := match s3.mat.scopeState sExpA with | some sst => sst.watchEvents | none => []
    let manualSuppressed := !(wEvsA.any fun (_, wev) => wev.agent == agM)
    let ev1Id? := wEvsA.findSome? fun (wid, wev) => if wev.agent == agB && !wev.consumed then some wid else none
    let ev1Id ← ev1Id?
    -- Hop 1: agB reacts to ev1, writing (sExpB, kFeed) -> emits ev2 for agA; E_fuel drops 8 -> 7
    let s4 ← step s3 (mkReactiveLbl s3 ev1Id agB skAgB [⟨2⟩] (.opWriteData sExpB kFeed (.valNat 2)))
    let fuelAfterHop1 := eFuel s4.mat
    -- Re-consuming ev1Id a second time is refused!
    let dupConsumeRefused :=
      (step s4 (mkReactiveLbl s4 ev1Id agB skAgB [⟨2⟩] (.opWriteData sExpB kFeed (.valNat 3)))).isNone
    -- Hop 2: agA reacts to ev2 on sExpB, writing (sExpA, kFeed) -> multi-hop cyclic cascade (> 1 hop!); E_fuel drops 7 -> 6
    let wEvsB := match s4.mat.scopeState sExpB with | some sst => sst.watchEvents | none => []
    let ev2Id ← wEvsB.findSome? fun (wid, wev) => if wev.agent == agA && !wev.consumed then some wid else none
    let s5 ← step s4 (mkReactiveLbl s4 ev2Id agA skAgA [⟨1⟩] (.opWriteData sExpA kFeed (.valNat 3)))
    let fuelAfterHop2 := eFuel s5.mat
    -- Sub-agent fuel split: agB splits 1 fuel to agSub (`E_fuel` strictly drops 6 -> 5!)
    let s6 ← step s5 (mkDelegatedLbl s5 agB skAgB [⟨2⟩] (.opSplitFuelToSubAgent agSub 1))
    let fuelAfterSplit := eFuel s6.mat
    -- ClockTick mints 0 fuel!
    let s7 ← step s6 (mkTickLbl kBndKey 2)
    let fuelAfterTick := eFuel s7.mat
    -- Tainted watch test: pU2 writes to OwnerOnly sPrivA.kFeed -> emits watch for agA; agA trying to write sExpA (different scope, no Declassify in dA!) is refused!
    let s8 ← step s7 (mkBootLbl s7 pU2 skU2Boot (.opWriteData sPrivA kFeed (.valNat 55)))
    let wEvsPriv := match s8.mat.scopeState sPrivA with | some sst => sst.watchEvents | none => []
    let evPrivId ← wEvsPriv.findSome? fun (wid, wev) => if wev.agent == agA && !wev.consumed then some wid else none
    let taintedWatchCrossWriteRefused :=
      (step s8 (mkReactiveLbl s8 evPrivId agA skAgA [⟨1⟩] (.opWriteData sExpA kFeed (.valNat 55)))).isNone
    -- 3. vA narrows sExpA back to OwnerOnly and revokes pU3's grant on sExpA, then writes s_post; stale read (even with staleEpochHint) and stale reactive step by agB are refused!
    let wEvsA2 := match s8.mat.scopeState sExpA with | some sst => sst.watchEvents | none => []
    let evPendingB ← wEvsA2.findSome? fun (wid, wev) => if wev.agent == agB && !wev.consumed then some wid else none
    let s9 ← applyBootSteps s8
      [ (pU2, skU2Boot, .opManagePolicy sExpA (.setVis Visibility.ownerOnly .forwardFromGrantEpoch))
      , (pU2, skU2Boot, .opManagePolicy sExpA (.revokeAclGrant pU3))
      , (pU2, skU2Boot, .opWriteData sExpA kFeed (.valNat 9999)) ]
    let postRevokeReadRefused := (evalRead s9 (.root pU3) none sExpA (some 1)).isNone
    let postRevokeAgentReadRefused := (evalRead s9 (.agent agB) (some [⟨2⟩]) sExpA (some 1)).isNone
    let postRevokeWatchRefused :=
      (step s9 (mkReactiveLbl s9 evPendingB agB skAgB [⟨2⟩] (.opWriteData sExpB kFeed (.valNat 99)))).isNone
    let fuelDecreasedStrictly :=
      (fuelStart == 8) && (fuelAfterHop1 == 7) && (fuelAfterHop2 == 6) &&
      (fuelAfterSplit == 5) && (fuelAfterTick == 5)
    some (preGrantReadEmpty && preGrantResolveNone && preGrantPinNone && preGrantSelfKnowEmpty &&
          manualSuppressed && dupConsumeRefused && fuelDecreasedStrictly &&
          taintedWatchCrossWriteRefused && postRevokeReadRefused &&
          postRevokeAgentReadRefused && postRevokeWatchRefused)
  res == some true

theorem H8_verified : checkH8 = true := by decide

/-! ## `H9` (`H-FakeEscalation`) — Dependency-Gated Forwarding, Forwarder Replies, & Unfakeable Bucket 3 -/

/- @tracks M33 -> [C2, P14, P19, P20, P21, P24, P25, P28] -/
def checkH9 : Bool :=
  let res : Option Bool := do
    let s0 := initState baseConfig
    -- Nodes: v1 (20, owner pU2, depends on v0, NOT vEvil), v2 (30, owner pU3, depends on v1), vEvil (40, owner pRogue)
    let v1 : NodeId := ⟨20⟩
    let sExp1 : ScopeId := ⟨202⟩
    let sInb1 : ScopeId := ⟨203⟩
    let vEvil : NodeId := ⟨40⟩
    let sExpEvil : ScopeId := ⟨402⟩
    let agTriage1 : AgentId := ⟨10⟩
    let skAgT1 := skOf 810
    let agTriage0 : AgentId := ⟨11⟩
    let skAgT0 := skOf 811
    let artGuide : Artifact :=
      { kind := .document, author := pM1, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 505 }
    let dGuide := artifactDigest artGuide
    let kGuide : SymbolKey := ⟨1⟩
    let s1 ← applyBootSteps s0
      [ (pM1, skM1Boot, .opStoreArtifact v0Exp artGuide)
      , (pM1, skM1Boot, .opSetOverlay v0Exp kGuide (.localValue dGuide))
      , (pU2, skU2Boot, mkCreateNodeStandard 20 pU2 skU2Boot)
      , (pU2, skU2Boot, .opManagePolicy sExp1 (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      , (pU3, skU3Boot, mkCreateNodeStandard 30 pU3 skU3Boot)
      , (pRogue, skRogueBoot, mkCreateNodeStandard 40 pRogue skRogueBoot)
      , (pRogue, skRogueBoot, .opManagePolicy sExpEvil (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      -- Register & delegate triage agents on v1 and v0
      , (pU2, skU2Boot, .opRegisterAgent agTriage1 ⟨skAgT1.id⟩)
      , (pU2, skU2Boot, .opAllocateFuel agTriage1 10)
      , (pU2, skU2Boot, .opCreateDelegation
          { id := ⟨10⟩, delegator := .root pU2, delegatee := .agent agTriage1,
            scopeCapMap := [(sInb1, ({ CapMask.bot with
              readScopes := [sInb1], triageNodes := [v1],
              emitAskCaps := [(v0, Visibility.publicAuth), (vEvil, Visibility.publicAuth)] }, .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      , (pM1, skM1Boot, .opRegisterAgent agTriage0 ⟨skAgT0.id⟩)
      , (pM1, skM1Boot, .opAllocateFuel agTriage0 10)
      , (pM1, skM1Boot, .opCreateDelegation
          { id := ⟨11⟩, delegator := .root pM1, delegatee := .agent agTriage0,
            scopeCapMap := [(v0Inb, ({ CapMask.bot with
              readScopes := [v0Inb], triageNodes := [v0] }, .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      -- pU3 submits ask_inland (R1 = [uPure, uByteIngest] ⊆ uDep) and ask_floor (R2 = [uGpuShader] ⊈ uDep) to v1
      , (pU3, skU3Boot, .opSubmitInbound v1 ⟨1⟩ [uPure, uByteIngest] (.valNat 1) 1 Visibility.submitterAndStewards true)
      , (pU3, skU3Boot, .opSubmitInbound v1 ⟨2⟩ [uGpuShader] (.valNat 2) 1 Visibility.submitterAndStewards true) ]
    -- 1. Confined triage agent on v1 attempts ForwardInbound to non-dependency vEvil -> REFUSED!
    let exfilFwdRefused :=
      (step s1 (mkDelegatedLbl s1 agTriage1 skAgT1 [⟨10⟩]
        (.opForwardInbound v1 pU3 ⟨1⟩ vEvil ⟨101⟩))).isNone
    -- Valid forwards of both asks to upstream dependency v0 succeed!
    let s2 ← step s1 (mkDelegatedLbl s1 agTriage1 skAgT1 [⟨10⟩] (.opForwardInbound v1 pU3 ⟨1⟩ v0 ⟨101⟩))
    let s3 ← step s2 (mkDelegatedLbl s2 agTriage1 skAgT1 [⟨10⟩] (.opForwardInbound v1 pU3 ⟨2⟩ v0 ⟨102⟩))
    -- 2. v0 triage agent tries bogus Cat_1 (unreadable OwnerOnly v0Priv or missing key), bogus Cat_2 (OwnerOnly watchPtr), and fake Cat_3!
    let badCat1PrivRefused :=
      (step s3 (mkDelegatedLbl s3 agTriage0 skAgT0 [⟨11⟩]
        (.opTriageInbound v0 pU2 ⟨101⟩ (.cat1 [(v0Priv, kGuide, dGuide)]) false))).isNone
    let badCat1MissingRefused :=
      (step s3 (mkDelegatedLbl s3 agTriage0 skAgT0 [⟨11⟩]
        (.opTriageInbound v0 pU2 ⟨101⟩ (.cat1 [(v0Exp, ⟨999⟩, dGuide)]) false))).isNone
    let badCat2PrivWatchRefused :=
      (step s3 (mkDelegatedLbl s3 agTriage0 skAgT0 [⟨11⟩]
        (.opTriageInbound v0 pU2 ⟨101⟩ (.cat2 ⟨5⟩ [] (some (v0Priv, ⟨1⟩))) false))).isNone
    let fakeCat3DeployedRefused :=
      (step s3 (mkDelegatedLbl s3 agTriage0 skAgT0 [⟨11⟩]
        (.opTriageInbound v0 pU2 ⟨101⟩ (.cat3 uByteIngest) false))).isNone
    let fakeCat3FabricatedRefused :=
      (step s3 (mkDelegatedLbl s3 agTriage0 skAgT0 [⟨11⟩]
        (.opTriageInbound v0 pU2 ⟨101⟩ (.cat3 uGpuShader) false))).isNone
    -- 3. Valid Cat_1, valid Cat_2 (custom subTag + readable v0Exp watch slot), and valid Cat_3(uGpuShader) succeed!
    let s4 ← step s3 (mkDelegatedLbl s3 agTriage0 skAgT0 [⟨11⟩]
      (.opTriageInbound v0 pU2 ⟨101⟩ (.cat1 [(v0Exp, kGuide, dGuide)]) false))
    let s5 ← step s4 (mkDelegatedLbl s4 agTriage0 skAgT0 [⟨11⟩]
      (.opTriageInbound v0 pU2 ⟨101⟩ (.cat2 ⟨42⟩ [(v0Exp, kGuide, dGuide)] (some (v0Exp, ⟨77⟩))) true))
    let s6 ← step s5 (mkDelegatedLbl s5 agTriage0 skAgT0 [⟨11⟩]
      (.opTriageInbound v0 pU2 ⟨102⟩ (.cat3 uGpuShader) true))
    -- Both rootSubmitter pU3 AND intermediate forwarder pU2 read v0's replies, while unrelated pSG gets none!
    let rootReadsReply :=
      match evalReadInbound s6 (.root pU3) none v0 pU2 ⟨101⟩ with
      | some rec => rec.replies.length == 2 && (rec.rootSubmitter == pU3)
      | none => false
    let forwarderReadsReply :=
      match evalReadInbound s6 (.root pU2) none v0 pU2 ⟨102⟩ with
      | some rec => rec.replies.length == 1 && (rec.rootSubmitter == pU3)
      | none => false
    let strangerBlocked := (evalReadInbound s6 (.root pSG) none v0 pU2 ⟨101⟩).isNone
    some (exfilFwdRefused && badCat1PrivRefused && badCat1MissingRefused &&
          badCat2PrivWatchRefused && fakeCat3DeployedRefused && fakeCat3FabricatedRefused &&
          rootReadsReply && forwarderReadsReply && strangerBlocked)
  res == some true

theorem H9_verified : checkH9 = true := by decide

/-! ## `H10` (`H-ConcurrentCycle`) — Lock-Free $K$-Deep Cycle Cut & Start-Scope Visibility Gate -/

/- @tracks M31 -> [C1, C2, C3, P5, P9, P15, P16, P17, P18, P19] -/
def checkH10 : Bool :=
  let res : Option Bool := do
    let s0 := initState baseConfig
    -- 4-node chain v3 (40) -> v2 (30) -> v1 (20) -> v0 (0), plus OwnerOnly vSecret (50, owned by pSG)
    let v1 : NodeId := ⟨20⟩
    let sExp1 : ScopeId := ⟨202⟩
    let v2 : NodeId := ⟨30⟩
    let sExp2 : ScopeId := ⟨302⟩
    let v3 : NodeId := ⟨40⟩
    let sExp3 : ScopeId := ⟨402⟩
    let sExpSecret : ScopeId := ⟨502⟩
    let kBase : SymbolKey := ⟨1⟩
    let kMid : SymbolKey := ⟨2⟩
    let kUnbound : SymbolKey := ⟨3⟩
    let artBase : Artifact := { kind := .operator, author := pM1, reqPrims := [uPure], declCaps := CapMask.bot, depRefs := [], payload := .valNat 10 }
    let artMid : Artifact := { kind := .operator, author := pU2, reqPrims := [uPure], declCaps := CapMask.bot, depRefs := [], payload := .valNat 20 }
    let artSec : Artifact := { kind := .operator, author := pSG, reqPrims := [uPure], declCaps := CapMask.bot, depRefs := [], payload := .valNat 99 }
    let dBase := artifactDigest artBase
    let dMid := artifactDigest artMid
    let dSec := artifactDigest artSec
    let s1 ← applyBootSteps s0
      [ (pM1, skM1Boot, .opStoreArtifact v0Exp artBase)
      , (pM1, skM1Boot, .opSetOverlay v0Exp kBase (.localValue dBase))
      , (pU2, skU2Boot, mkCreateNodeStandard 20 pU2 skU2Boot)
      , (pU2, skU2Boot, .opManagePolicy sExp1 (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      , (pU2, skU2Boot, mkCreateNodeStandard 30 pU2 skU2Boot)
      , (pU2, skU2Boot, .opManagePolicy sExp2 (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      , (pU2, skU2Boot, .opStoreArtifact sExp2 artMid)
      , (pU2, skU2Boot, .opSetOverlay sExp2 kMid (.localValue dMid))
      , (pU2, skU2Boot, .opSetDeps v2 [(v1, .track ch0)])
      , (pU3, skU3Boot, mkCreateNodeStandard 40 pU3 skU3Boot)
      , (pU3, skU3Boot, .opManagePolicy sExp3 (.setVis Visibility.publicAuth .forwardFromGrantEpoch))
      , (pU3, skU3Boot, .opSetDeps v3 [(v2, .track ch0)])
      , (pSG, skSGBoot, mkCreateNodeStandard 50 pSG skSGBoot)
      , (pSG, skSGBoot, .opStoreArtifact sExpSecret artSec)
      , (pSG, skSGBoot, .opSetOverlay sExpSecret kBase (.localValue dSec))
      -- 1. Concurrently without cross-node lock, v1 sets deps `[v3, v0]`, forming cycle `v3 -> v2 -> v1 -> v3`!
      , (pU2, skU2Boot, .opSetDeps v1 [(v3, .track ch0), (v0, .track ch0)]) ]
    -- 2. Authorized reader on v3 resolves MidTool, BaseTool (with BackEdge(v1, v3)), Unbound, and self-knowledge!
    let (resMid, _) := resolve s1.cfg s1.mat (.root pU3) none sExp3 kMid
    let (resBase, diagBase) := resolve s1.cfg s1.mat (.root pU3) none sExp3 kBase
    let (resUnb, diagUnb) := resolve s1.cfg s1.mat (.root pU3) none sExp3 kUnbound
    let skOk :=
      match evalSelfKnowledge s1 (.root pU3) none sExp3 with
      | some rep => decide (CycleDiag.backEdge v1 v3 ∈ rep.cycleDiagnostics)
      | none => false
    -- Stranger pRogue calling resolve or evalSelfKnowledge directly on OwnerOnly sExpSecret gets (none, []) / none!
    let strangerRes := resolve s1.cfg s1.mat (.root pRogue) none sExpSecret kBase
    let strangerSk := evalSelfKnowledge s1 (.root pRogue) none sExpSecret
    some ((resMid == some dMid) &&
          (resBase == some dBase) &&
          (diagBase == [.backEdge v1 v3]) &&
          (resUnb == none) &&
          (diagUnb == [.backEdge v1 v3]) &&
          skOk &&
          (strangerRes == (none, [])) &&
          strangerSk.isNone)
  res == some true

theorem H10_verified : checkH10 = true := by decide

/-! ## `H11` (`H-TransitiveRevoke`) — Multi-Scope `MaxTriggers(4)`, Defensive Revoke Exemption, & Mid-Flight Revoke -/

/- @tracks M30 -> [C2, C3, P6, P8, P15, P28, P29] -/
def checkH11 : Bool :=
  let res : Option Bool := do
    let s0 := initState baseConfig
    let sPriv2 : ScopeId := ⟨201⟩
    let sExp2 : ScopeId := ⟨202⟩
    let ag1 : AgentId := ⟨21⟩
    let skAg1 := skOf 821
    let ag2 : AgentId := ⟨22⟩
    let skAg2 := skOf 822
    let ag3 : AgentId := ⟨23⟩
    let skAg3 := skOf 823
    let d1 : DelegationId := ⟨101⟩
    let d2 : DelegationId := ⟨102⟩
    let d3 : DelegationId := ⟨103⟩
    let capPriv : CapMask := { CapMask.bot with readScopes := [sPriv2], delegateScopes := [sPriv2] }
    let capExp : CapMask := { CapMask.bot with writeScopes := [sExp2], delegateScopes := [sExp2] }
    let multiMap := [(sPriv2, (capPriv, GrantHistoryMode.forwardFromGrantEpoch)),
                     (sExp2, (capExp, GrantHistoryMode.forwardFromGrantEpoch))]
    let s1 ← applyBootSteps s0
      [ (pU2, skU2Boot, mkCreateNodeStandard 20 pU2 skU2Boot)
      , (pU2, skU2Boot, .opRegisterAgent ag1 ⟨skAg1.id⟩)
      , (pU2, skU2Boot, .opRegisterAgent ag2 ⟨skAg2.id⟩)
      , (pU2, skU2Boot, .opRegisterAgent ag3 ⟨skAg3.id⟩)
      , (pU2, skU2Boot, .opAllocateFuel ag1 10)
      , (pU2, skU2Boot, .opAllocateFuel ag2 10)
      , (pU2, skU2Boot, .opAllocateFuel ag3 10)
      -- pU2 delegates d1 (MaxTriggers 4) to ag1
      , (pU2, skU2Boot, .opCreateDelegation
          { id := d1, delegator := .root pU2, delegatee := .agent ag1,
            scopeCapMap := multiMap, canSubdelegate := true,
            persistence := .maxTriggers 4, leaseExpiry := .unbounded }) ]
    -- ag1 sub-delegates d2 (MaxTriggers 5) to ag2 (`d1.triggersUsed = 1`)
    let s2 ← step s1 (mkDelegatedLbl s1 ag1 skAg1 [d1]
      (.opCreateDelegation
        { id := d2, delegator := .agent ag1, delegatee := .agent ag2,
          scopeCapMap := multiMap, canSubdelegate := true,
          persistence := .maxTriggers 5, leaseExpiry := .unbounded }))
    -- ag2 sub-delegates d3 to ag3 (`d1.triggersUsed = 2`, `d2.triggersUsed = 1`)
    let s3 ← step s2 (mkDelegatedLbl s2 ag2 skAg2 [d1, d2]
      (.opCreateDelegation
        { id := d3, delegator := .agent ag2, delegatee := .agent ag3,
          scopeCapMap := multiMap, canSubdelegate := false,
          persistence := .standingUntilRevoked, leaseExpiry := .unbounded }))
    -- 1. ag3 executes op #1 under [d1, d2, d3] (`d1: 3, d2: 2, d3: 1`)
    let lblAg3Op1 := mkDelegatedLbl s3 ag3 skAg3 [d1, d2, d3] (.opWriteData sExp2 ⟨1⟩ (.valNat 10))
    let s4 ← step s3 lblAg3Op1
    -- Forged replay of lblAg3Op1 (stale agentNonce) or wrong key is refused!
    let replayStaleNonceRefused := (step s4 lblAg3Op1).isNone
    let wrongKeyRefused :=
      (step s4 (.lblDelegated ag3 [d1, d2, d3]
        (.agentKeySig ⟨skAg3.id⟩ ⟨skRogueBoot, .msgAgentOp ag3 1 [d1, d2, d3] (.opWriteData sExp2 ⟨1⟩ (.valNat 11))⟩)
        (.opWriteData sExp2 ⟨1⟩ (.valNat 11)))).isNone
    let countersAtS4 :=
      match s4.mat.findLinkCore d1, s4.mat.findLinkCore d2, s4.mat.findLinkCore d3 with
      | some c1, some c2, some c3 => (c1.triggersUsed == 3) && (c2.triggersUsed == 2) && (c3.triggersUsed == 1)
      | _, _, _ => false
    -- 2. Branch A (from s4): ag3 executes op #2 (`d1.triggersUsed = 4 == MaxTriggers(4)`); op #3 refused, YET ag1 defensive revoke STILL succeeds!
    let sBranchA1 ← step s4 (mkDelegatedLbl s4 ag3 skAg3 [d1, d2, d3] (.opWriteData sExp2 ⟨2⟩ (.valNat 20)))
    let exhaustedOpRefused :=
      (step sBranchA1 (mkDelegatedLbl sBranchA1 ag3 skAg3 [d1, d2, d3] (.opWriteData sExp2 ⟨3⟩ (.valNat 30)))).isNone
    let exhaustedAg2Refused :=
      (step sBranchA1 (mkDelegatedLbl sBranchA1 ag2 skAg2 [d1, d2] (.opWriteData sExp2 ⟨3⟩ (.valNat 30)))).isNone
    let sBranchA2 ← step sBranchA1 (mkAgentRevokeLbl sBranchA1 ag1 skAg1 (some sPriv2) d2)
    let defensiveRevokeAtExhaustionOk :=
      (evalChain sBranchA2.cfg sBranchA2.mat (.agent ag3) [d1, d2, d3] sPriv2).isNone
    -- 3. Branch B (from s4, where `d1.triggersUsed = 3 < 4`): ag1 defensively revokes d2 on sExp2; ag3's in-flight op fails, while ag1's [d1] op succeeds (3 -> 4)!
    let sBranchB1 ← step s4 (mkAgentRevokeLbl s4 ag1 skAg1 (some sExp2) d2)
    let ag3BlockedMidFlight :=
      (step sBranchB1 (mkDelegatedLbl sBranchB1 ag3 skAg3 [d1, d2, d3] (.opWriteData sExp2 ⟨4⟩ (.valNat 40)))).isNone
    let sBranchB2 ← step sBranchB1 (mkDelegatedLbl sBranchB1 ag1 skAg1 [d1] (.opWriteData sExp2 ⟨5⟩ (.valNat 50)))
    let d1Reached4 :=
      match sBranchB2.mat.findLinkCore d1 with
      | some c1 => c1.triggersUsed == 4
      | none => false
    some (replayStaleNonceRefused && wrongKeyRefused && countersAtS4 &&
          exhaustedOpRefused && exhaustedAg2Refused && defensiveRevokeAtExhaustionOk &&
          ag3BlockedMidFlight && d1Reached4)
  res == some true

theorem H11_verified : checkH11 = true := by decide

/-! ## `H12` (`H-ExternalIOSpoofAndReplay`) — Unforged Observations & Stream-Local Cold Replay -/

/- @tracks M25 -> [C1, P6, P7, P13] -/
def checkH12 : Bool :=
  let res : Option Bool := do
    let s0 := initState baseConfig
    let artOidc : Artifact :=
      { kind := .verifier, author := pM1, reqPrims := [uHttpAttest, uBoot],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 1212 }
    let dOidc := artifactDigest artOidc
    let artTool : Artifact :=
      { kind := .operator, author := pU2, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 1213 }
    let dTool := artifactDigest artTool
    let sPriv2 : ScopeId := ⟨201⟩
    let s1 ← applyBootSteps s0
      [ (pM1, skM1Boot, .opStoreArtifact v0Exp artOidc)
      , (pM1, skM1Boot, .opSetOverlay v0Exp ⟨1⟩ (.localValue dOidc))
      , (pU2, skU2Boot, mkCreateNodeStandard 20 pU2 skU2Boot)
      , (pU2, skU2Boot, .opStoreArtifact sPriv2 artTool)
      -- Emit ExternalEffectRequest req_7 on sPriv2's home log
      , (pU2, skU2Boot, .opRequestExternalIO ⟨7⟩ sPriv2 uByteIngest (.valBytes 7 64))
      , (pU2, skU2Boot, .opBeginInvoke ⟨12⟩ sPriv2 dTool (CapMask.d0Local sPriv2) 2 [] []) ]
    -- Enroll pU1 and emit AuthInit req_8 on bndLog
    let bindU1 : List CredRule := [.extClaim (.pinVerifierDigest dOidc) issCorp subU1]
    let s2 ← step s1 (.lblEnrollPrincipal pU1 bindU1 pkU1Rec ⟨skU1Rec, .msgEnroll pU1 bindU1 pkU1Rec⟩ none)
    let pkEph := pkOf 799
    let skEph := skOf 799
    let s3 ← step s2 (.lblAuthInit ⟨8⟩ pU1 dOidc issCorp subU1
      ⟨skIdpU1, .msgExtClaim dOidc issCorp subU1 pkEph⟩ pkEph
      ⟨skEph, .msgAuthInit ⟨8⟩ pU1 dOidc issCorp subU1 pkEph⟩)
    -- 1. Hostile actor key (`skRogueBoot.id != kBndKey`) and untrusted artifact (`mopForgeObservation`) try to forge observations & clock ticks -> ALL refused!
    let forgedObs7Refused :=
      (step s3 (.lblBoundary (.boundaryObs ⟨skRogueBoot, .msgBoundaryObs ⟨7⟩ uByteIngest (.dataResult (.valNat 0))⟩
        ⟨7⟩ uByteIngest (.dataResult (.valNat 0))))).isNone
    let forgedObs8Refused :=
      (step s3 (.lblBoundary (.boundaryObs ⟨skRogueBoot, .msgBoundaryObs ⟨8⟩ uHttpAttest (.authVerified dOidc issCorp subU1 pkEph)⟩
        ⟨8⟩ uHttpAttest (.authVerified dOidc issCorp subU1 pkEph)))).isNone
    let forgedTickRefused :=
      (step s3 (.lblBoundary (.clockTick ⟨skRogueBoot, .msgClockTick 99⟩ 99))).isNone
    let artifactForgeRefused :=
      (step s3 (.lblArtifactOp ⟨12⟩ (.mopForgeObservation ⟨7⟩ uByteIngest (.dataResult (.valNat 0))))).isNone
    -- 2. Genuine Floor sealed observations & ClockTick commit cleanly!
    let s4 ← step s3 (mkObsLbl kBndKey ⟨7⟩ uByteIngest (.dataResult (.valNat 4242)))
    let s5 ← step s4 (mkObsLbl kBndKey ⟨8⟩ uHttpAttest (.authVerified dOidc issCorp subU1 pkEph))
    let sLive ← step s5 (mkTickLbl kBndKey 15)
    -- Duplicate replay of already-fulfilled req_7 is also refused!
    let dupObsRefused :=
      (step sLive (mkObsLbl kBndKey ⟨7⟩ uByteIngest (.dataResult (.valNat 4242)))).isNone
    -- 3. Cold offline replay: fold EVERY stream independently via `foldLocal` and compare bit-for-bit against `sLive.mat`!
    let allTouchedStreams := dedup (genesisStreams sLive.cfg ++ sLive.log.map Prod.fst)
    let perStreamFoldExact := allTouchedStreams.all fun ℓ =>
      foldLocal sLive.cfg ℓ (projectStream ℓ sLive.log) == localAt sLive.cfg sLive.mat ℓ
    let globalMatExact := (materialize sLive.cfg sLive.log == sLive.mat)
    some (forgedObs7Refused && forgedObs8Refused && forgedTickRefused &&
          artifactForgeRefused && dupObsRefused && perStreamFoldExact && globalMatExact)
  res == some true

theorem H12_verified : checkH12 = true := by decide

/-! ## Master Gear-4A Executable Falsification Summary -/

def hostileStorySummary : List (String × Bool) :=
  [ ("H1_BootstrapExtensibility", checkH1)
  , ("H2_LockoutAndScopedRecovery", checkH2)
  , ("H3_AntiImpersonationAnd2PhaseAuth", checkH3)
  , ("H4_ConfusedDeputyNonInterference", checkH4)
  , ("H5_InboxConfidentialityAndQuotas", checkH5)
  , ("H6_AntiTOCTOUAndReAnchoredPromotion", checkH6)
  , ("H7_PinSnapChannelsAndUnoverride", checkH7)
  , ("H8_ReactiveQuiescenceAndWatermarks", checkH8)
  , ("H9_ForwardingAndUnfakeableBucket3", checkH9)
  , ("H10_ConcurrentCycleCutAndStartGate", checkH10)
  , ("H11_MaxTriggersAndDefensiveRevoke", checkH11)
  , ("H12_UnforgedIOAndStreamLocalReplay", checkH12) ]

def checkAllHostileStories : Bool :=
  checkH1 && checkH2 && checkH3 && checkH4 && checkH5 && checkH6 &&
  checkH7 && checkH8 && checkH9 && checkH10 && checkH11 && checkH12

theorem AllHostileStories_verified : checkAllHostileStories = true := by
  unfold checkAllHostileStories
  rw [H1_verified, H2_verified, H3_verified, H4_verified, H5_verified, H6_verified,
      H7_verified, H8_verified, H9_verified, H10_verified, H11_verified, H12_verified]
  rfl

/-! ## Gate G1 Remediation Regression Suite (`CE1..CE7` Positive + Negative Witnesses) -/

def checkGateG1Regressions : Bool :=
  let res : Option Bool := do
    -- CE1: Distinct declCaps (emitAskCaps / declassifyEdges) and large payloads >= 8^256 never collide
    let artClean : Artifact :=
      { kind := .operator, author := pU3, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 100 }
    let artTampered : Artifact :=
      { artClean with
        declCaps := { CapMask.bot with
          emitAskCaps := [(v0, Visibility.publicAuth)],
          declassifyEdges := [(⟨301⟩, .toScope v0Exp)] } }
    let artBig1 : Artifact := { artClean with payload := .valNat (8 ^ 256) }
    let artBig2 : Artifact := { artClean with payload := .valNat (9 * (8 ^ 256)) }
    let ce1Ok :=
      (artifactDigest artClean != artifactDigest artTampered) &&
      (artifactDigest artBig1 != artifactDigest artBig2)

    -- CE4: Sponsored enrollment with `.msgEnrollSponsor` binds `pNew` and cannot front-run or wipe sponsor
    let s0 := initState baseConfig
    let sSp1 ← step s0 (mkBootLbl s0 pM1 skM1Boot
      (.opManagePolicy v0Exp (.setEnrollPolicy (.stewardSponsored v0Exp))))
    let spProof := mkSponsorBootProof sSp1 pM1 skM1Boot v0 pU1
    let bindU1 : List CredRule := [.bootKey pkU1Boot]
    let legitSponsorOk :=
      (step sSp1 (.lblEnrollPrincipal pU1 bindU1 pkU1Rec
        ⟨skU1Rec, .msgEnroll pU1 bindU1 pkU1Rec⟩ (some (pM1, spProof)))).isSome
    let pEvil : PrincipalId := ⟨666⟩
    let pkEvil := pkOf 666
    let skEvil := skOf 666
    let frontRunBlocked :=
      (step sSp1 (.lblEnrollPrincipal pEvil [.bootKey pkEvil] pkEvil
        ⟨skEvil, .msgEnroll pEvil [.bootKey pkEvil] pkEvil⟩ (some (pM1, spProof)))).isNone
    let sponsorWipeBlocked :=
      (step sSp1 (.lblPrincipal pM1 spProof (.opUpdateAuthBinding []))).isNone
    let ce4Ok := legitSponsorOk && frontRunBlocked && sponsorWipeBlocked

    -- CE7a/7b/7c/7d/7e positive + negative checks:
    let vTeam : NodeId := ⟨20⟩
    let sPrivTeam : ScopeId := ⟨201⟩
    let sExpTeam : ScopeId := ⟨202⟩
    let vB : NodeId := ⟨30⟩
    let artT : Artifact :=
      { kind := .operator, author := pU2, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 707 }
    let dT := artifactDigest artT
    let agT : AgentId := ⟨5⟩
    let skAgT := skOf 805
    let sG1 ← applyBootSteps s0
      [ (pU2, skU2Boot, mkCreateNodeStandard 20 pU2 skU2Boot)
      , (pU2, skU2Boot, .opStoreArtifact sExpTeam artT)
      , (pU2, skU2Boot, .opSetOverlay sExpTeam ⟨999999999⟩ (.localValue dT))
      -- Write user data at key ⟨900007⟩ and request external IO reqId ⟨7⟩ to verify zero collision
      , (pU2, skU2Boot, .opWriteData sPrivTeam ⟨900007⟩ (.valNat 7777))
      , (pU2, skU2Boot, .opRequestExternalIO ⟨7⟩ sPrivTeam uByteIngest (.valNat 1))
      , (pU2, skU2Boot, .opManagePolicy sExpTeam
          (.addAclGrant pU3 (CapMask.d0Pure [sExpTeam]) (.historicalFrom 0) .unbounded))
      , (pU2, skU2Boot, .opSubmitInbound v0 ⟨1⟩ [uPure] (.valNat 12345) 1 Visibility.submitterAndStewards true)
      , (pM1, skM1Boot, .opManagePolicy v0Inb (.setQuota d0InboundQuota))
      , (pM1, skM1Boot, .opRegisterAgent agT ⟨skAgT.id⟩)
      , (pM1, skM1Boot, .opCreateDelegation
          { id := ⟨5⟩, delegator := .root pM1, delegatee := .agent agT,
            scopeCapMap := [(v0Inb, ({ CapMask.bot with readScopes := [v0Inb], triageNodes := [v0] }, .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      , (pU2, skU2Boot, mkCreateNodeStandard 30 pU2 skU2Boot)
      , (pU2, skU2Boot, .opSetDeps vB [(vTeam, .track ch0)])
      , (pU2, skU2Boot, .opSetDeps vTeam [(vB, .track ch0)])
      , (pM1, skM1Boot, .opManagePolicy v0Exp (.setAdmins [pM1, pRogue])) ]
    let sG2 ← step sG1 (mkObsLbl kBndKey ⟨7⟩ uByteIngest (.dataResult (.valNat 4242)))
    -- 7a: AclGrant collaborator pU3 resolves ⟨999999999⟩ on OwnerOnly sExpTeam!
    let aclResolveOk := (resolve sG2.cfg sG2.mat (.root pU3) none sExpTeam ⟨999999999⟩).1 == some dT
    -- 7b: ForwardFromGrantEpoch triage agent blocked on pre-grant ask, but reads post-grant ask!
    let preGrantTriageBlocked := (evalReadInbound sG2 (.agent agT) (some [⟨5⟩]) v0 pU2 ⟨1⟩).isNone
    let sG3 ← step sG2 (mkBootLbl sG2 pU2 skU2Boot
      (.opSubmitInbound v0 ⟨2⟩ [uPure] (.valNat 54321) 1 Visibility.submitterAndStewards true))
    let postGrantTriageReads := (evalReadInbound sG3 (.agent agT) (some [⟨5⟩]) v0 pU2 ⟨2⟩).isSome
    -- 7c: Rogue v0Exp admin blocked from opRotateRecoveryAnchors, while ScopeRecSig custodian succeeds!
    let rogueRotateBlocked :=
      (step sG3 (mkBootLbl sG3 pRogue skRogueBoot
        (.opRotateRecoveryAnchors v0 [(pRogue, pkRogueBoot)]
          [⟨skRogueBoot, v0, 0, pRogue, pkRogueBoot⟩]))).isNone
    let custRotateOk :=
      (step sG3 (mkScopeRecLbl sG3 pCust v0 skCustRec
        (.opRotateRecoveryAnchors v0 [(pCust, pkCustRec)]
          [⟨skCustRec, v0, 1, pCust, pkCustRec⟩]))).isSome
    -- 7d: User key ⟨900007⟩ untouched by boundaryObs ⟨7⟩, and evalReadBoundaryObs returns ⟨7⟩!
    let dataKeyUntouched :=
      match evalRead sG3 (.root pU2) none sPrivTeam with
      | some entries => (mapLookup ⟨900007⟩ entries).map Prod.fst == some (.valNat 7777)
      | none => false
    let bndObsRecorded :=
      match evalReadBoundaryObs sG3 (.root pU2) none sPrivTeam with
      | some entries => (mapLookup ⟨7⟩ entries).map Prod.fst == some (.valNat 4242)
      | none => false
    -- 7e: evalSelfKnowledge reports cycle even when ⟨999999999⟩ is locally bound!
    let cycleReported :=
      match evalSelfKnowledge sG3 (.root pU2) none sExpTeam with
      | some rep => !rep.cycleDiagnostics.isEmpty
      | none => false
    -- CE11: Direct write-then-delegate (`ForwardFromGrantEpoch` with NO intervening `opManagePolicy`)
    -- excludes pre-grant data (`evalRead`), pre-grant overlays (`resolve`, `evalSelfKnowledge`),
    -- pre-grant artifacts (`canReadDigest` / `opBeginInvoke`), and pre-grant asks (`evalReadInbound`),
    -- while immediately admitting post-grant data, overlays, artifacts, and asks!
    let s11_0 := initState baseConfig
    let ag11 : AgentId := ⟨11⟩
    let sk11 := skOf 811
    let artPre11 : Artifact :=
      { kind := .operator, author := pU2, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 1101 }
    let dPre11 := artifactDigest artPre11
    let artPost11 : Artifact :=
      { kind := .operator, author := pU2, reqPrims := [uPure],
        declCaps := CapMask.bot, depRefs := [], payload := .valNat 1102 }
    let dPost11 := artifactDigest artPost11
    let s11_1 ← applyBootSteps s11_0
      [ (pU2, skU2Boot, mkCreateNodeStandard 20 pU2 skU2Boot)
      , (pU2, skU2Boot, .opStoreArtifact sExpTeam artPre11)
      , (pU2, skU2Boot, .opSetOverlay sExpTeam ⟨2⟩ (.localValue dPre11))
      , (pU2, skU2Boot, .opWriteData sPrivTeam ⟨1⟩ (.valNat 9999))
      , (pU2, skU2Boot, .opSubmitInbound v0 ⟨1⟩ [uPure] (.valNat 5555) 1 Visibility.submitterAndStewards true)
      , (pU2, skU2Boot, .opRegisterAgent ag11 ⟨sk11.id⟩)
      , (pU2, skU2Boot, .opAllocateFuel ag11 5)
      , (pU2, skU2Boot, .opCreateDelegation
          { id := ⟨11⟩, delegator := .root pU2, delegatee := .agent ag11,
            scopeCapMap := [(sPrivTeam, (CapMask.d0Local sPrivTeam, .forwardFromGrantEpoch)),
                            (sExpTeam, (CapMask.d0Pure [sExpTeam], .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded })
      , (pM1, skM1Boot, .opCreateDelegation
          { id := ⟨12⟩, delegator := .root pM1, delegatee := .agent ag11,
            scopeCapMap := [(v0Inb, ({ CapMask.bot with readScopes := [v0Inb], triageNodes := [v0] }, .forwardFromGrantEpoch))],
            canSubdelegate := false, persistence := .standingUntilRevoked, leaseExpiry := .unbounded }) ]
    let preDataEntries ← evalRead s11_1 (.agent ag11) (some [⟨11⟩]) sPrivTeam
    let preSelfKnow ← evalSelfKnowledge s11_1 (.agent ag11) (some [⟨11⟩]) sExpTeam
    let ce11PreExcluded :=
      (mapLookup ⟨1⟩ preDataEntries).isNone &&
      (resolve s11_1.cfg s11_1.mat (.agent ag11) (some [⟨11⟩]) sExpTeam ⟨2⟩).1.isNone &&
      (mapLookup ⟨2⟩ preSelfKnow.resolvedCatalog).isNone &&
      !canReadDigest s11_1.cfg s11_1.mat (.agent ag11) (some [⟨11⟩]) dPre11 &&
      (evalReadInbound s11_1 (.agent ag11) (some [⟨12⟩]) v0 pU2 ⟨1⟩).isNone
    let s11_2 ← applyBootSteps s11_1
      [ (pU2, skU2Boot, .opStoreArtifact sExpTeam artPost11)
      , (pU2, skU2Boot, .opSetOverlay sExpTeam ⟨3⟩ (.localValue dPost11))
      , (pU2, skU2Boot, .opWriteData sPrivTeam ⟨4⟩ (.valNat 1111))
      , (pU2, skU2Boot, .opSubmitInbound v0 ⟨2⟩ [uPure] (.valNat 2222) 1 Visibility.submitterAndStewards true) ]
    let postDataEntries ← evalRead s11_2 (.agent ag11) (some [⟨11⟩]) sPrivTeam
    let ce11PostAdmitted :=
      ((mapLookup ⟨4⟩ postDataEntries).map Prod.fst == some (.valNat 1111)) &&
      ((mapLookup ⟨1⟩ postDataEntries).isNone) &&
      ((resolve s11_2.cfg s11_2.mat (.agent ag11) (some [⟨11⟩]) sExpTeam ⟨3⟩).1 == some dPost11) &&
      (resolve s11_2.cfg s11_2.mat (.agent ag11) (some [⟨11⟩]) sExpTeam ⟨2⟩).1.isNone &&
      canReadDigest s11_2.cfg s11_2.mat (.agent ag11) (some [⟨11⟩]) dPost11 &&
      (evalReadInbound s11_2 (.agent ag11) (some [⟨12⟩]) v0 pU2 ⟨2⟩).isSome &&
      (evalReadInbound s11_2 (.agent ag11) (some [⟨12⟩]) v0 pU2 ⟨1⟩).isNone
    let ce11Ok := ce11PreExcluded && ce11PostAdmitted
    some (ce1Ok && ce4Ok && aclResolveOk && preGrantTriageBlocked && postGrantTriageReads &&
          rogueRotateBlocked && custRotateOk && dataKeyUntouched && bndObsRecorded && cycleReported && ce11Ok)
  res == some true

set_option maxRecDepth 8000 in
theorem GateG1Regressions_verified : checkGateG1Regressions = true := by decide

#eval hostileStorySummary

end Softland.Falsify
