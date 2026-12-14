/-
  Softland Clean-Room Formal Kernel — Stage 4 (`Model.lean`)
  Pure Lean 4 + Std executable & deductive model encoding `M1..M24`
  (`03-math-problem.md` `rev: 4`, `02-prose-axioms.md` `rev: 3`).
  Invariants: `0 sorry`, `0 axiom`, `0 partial`, `0 unsafe`, `autoImplicit = false`.
-/

namespace Softland

/-! ## Computable List-Backed Finite Sets & Association Maps -/

def dedup {α : Type} [DecidableEq α] : List α → List α
  | [] => []
  | x :: xs => if x ∈ xs then dedup xs else x :: dedup xs

def noDupList {α : Type} [DecidableEq α] : List α → Bool
  | [] => true
  | x :: xs => (!decide (x ∈ xs)) && noDupList xs

def subsetOf {α : Type} [DecidableEq α] (s1 s2 : List α) : Bool :=
  s1.all (fun x => decide (x ∈ s2))

def setInsert {α : Type} [DecidableEq α] (x : α) (s : List α) : List α :=
  if x ∈ s then s else x :: s

def setUnion {α : Type} [DecidableEq α] (s1 s2 : List α) : List α :=
  s1.foldr setInsert s2

def setInter {α : Type} [DecidableEq α] (s1 s2 : List α) : List α :=
  s1.filter (fun x => decide (x ∈ s2))

def setErase {α : Type} [DecidableEq α] (x : α) (s : List α) : List α :=
  s.filter (fun y => decide (y ≠ x))

def mapLookup {κ ν : Type} [DecidableEq κ] (k : κ) : List (κ × ν) → Option ν
  | [] => none
  | (k', v) :: rest => if k = k' then some v else mapLookup k rest

def mapErase {κ ν : Type} [DecidableEq κ] (k : κ) : List (κ × ν) → List (κ × ν)
  | [] => []
  | (k', v) :: rest => if k = k' then mapErase k rest else (k', v) :: mapErase k rest

def mapSet {κ ν : Type} [DecidableEq κ] (k : κ) (v : ν) (m : List (κ × ν)) : List (κ × ν) :=
  (k, v) :: mapErase k m

def mapDom {κ ν : Type} [DecidableEq κ] (m : List (κ × ν)) : List κ :=
  dedup (m.map Prod.fst)

/-! ## `M1` · Unbounded Carrier Domains, Foundation Index, & Stream/Scope/Node Separation -/

/- @tracks M1 -> [C1, P1, P4, P5, P6, P9] -/
structure PrincipalId where
  val : Nat
  deriving DecidableEq, Repr, Inhabited

/- @tracks M1 -> [C1, P1, P4, P5, P6, P9] -/
structure AgentId where
  val : Nat
  deriving DecidableEq, Repr, Inhabited

/- @tracks M1 -> [C1, P1, P4, P5, P6, P9] -/
inductive ActorId where
  | root (p : PrincipalId)
  | agent (a : AgentId)
  deriving DecidableEq, Repr, Inhabited

/- @tracks M1 -> [C1, P1, P4, P5, P6, P9] -/
structure LogId where
  kind : Nat
  val : Nat
  deriving DecidableEq, Repr, Inhabited

def LogId.lt (a b : LogId) : Bool :=
  if a.kind == b.kind then decide (a.val < b.val) else decide (a.kind < b.kind)

/- @tracks M1 -> [C1, P1, P4, P5, P6, P9] -/
def bndLog : LogId := ⟨0, 0⟩

/- @tracks M1 -> [C1, P1, P4, P5, P6, P9] -/
def prinLog (p : PrincipalId) : LogId := ⟨1, p.val⟩

/- @tracks M1 -> [C1, P1, P4, P5, P6, P9] -/
def agentLog (a : AgentId) : LogId := ⟨2, a.val⟩

def actorLog : ActorId → LogId
  | .root p => prinLog p
  | .agent a => agentLog a

def isCustomStream (ℓ : LogId) : Bool :=
  decide (ℓ.kind ≥ 3)

/- @tracks M1 -> [C1, P1, P4, P5, P6, P9] -/
structure ScopeId where
  val : Nat
  deriving DecidableEq, Repr, Inhabited

/- @tracks M1 -> [C1, P1, P4, P5, P6, P9] -/
inductive ScopeRole where
  | priv
  | exp
  | inb
  deriving DecidableEq, Repr, Inhabited

/- @tracks M1 -> [C1, P1, P4, P5, P6, P9] -/
structure NodeId where
  val : Nat
  deriving DecidableEq, Repr, Inhabited

/- @tracks M1 -> [C1, P1, P4, P5, P6, P9] -/
def v0 : NodeId := ⟨0⟩

/- @tracks M1 -> [C1, P1, P4, P5, P6, P9] -/
structure SymbolKey where
  val : Nat
  deriving DecidableEq, Repr, Inhabited

/- @tracks M1 -> [C1, P1, P4, P5, P6, P9] -/
structure ChannelId where
  val : Nat
  deriving DecidableEq, Repr, Inhabited

def ch0 : ChannelId := ⟨0⟩

/- @tracks M1 -> [C1, P1, P4, P5, P6, P9] -/
structure Digest where
  tokens : List Nat
  deriving DecidableEq, Repr, Inhabited

structure KeyId where val : Nat deriving DecidableEq, Repr, Inhabited
structure SessionId where val : Nat deriving DecidableEq, Repr, Inhabited
structure DelegationId where val : Nat deriving DecidableEq, Repr, Inhabited
structure InboundId where val : Nat deriving DecidableEq, Repr, Inhabited
structure TagId where val : Nat deriving DecidableEq, Repr, Inhabited
structure PropId where val : Nat deriving DecidableEq, Repr, Inhabited
structure CheckId where val : Nat deriving DecidableEq, Repr, Inhabited
structure ReqId where val : Nat deriving DecidableEq, Repr, Inhabited
structure InvId where val : Nat deriving DecidableEq, Repr, Inhabited
structure SubId where val : Nat deriving DecidableEq, Repr, Inhabited
structure WatchId where
  srcScope : ScopeId
  writeEpoch : Nat
  subId : SubId
  seq : Nat
  deriving DecidableEq, Repr, Inhabited
structure RegId where val : Nat deriving DecidableEq, Repr, Inhabited
structure IssuerId where val : Nat deriving DecidableEq, Repr, Inhabited
structure SubjectId where val : Nat deriving DecidableEq, Repr, Inhabited

/-! ## `M2` · Primitive Universe, Deployed Subset, & Constructive Symbolic Keys -/

/- @tracks M2 -> [C1, C2, P3, P7, P13, P14, P30] -/
structure PrimId where
  val : Nat
  deriving DecidableEq, Repr, Inhabited

def uBoot : PrimId := ⟨0⟩
def uPure : PrimId := ⟨1⟩

/- @tracks M2 -> [C1, C2, P3, P7, P13, P14, P30] -/
structure PubKey where
  id : KeyId
  deriving DecidableEq, Repr, Inhabited

/- @tracks M2 -> [C1, C2, P3, P7, P13, P14, P30] -/
structure PrivKey where
  id : KeyId
  deriving DecidableEq, Repr, Inhabited

/-! ## `M3` · Distributive Product-Lattice `Visibility`, `VisSubsumes`, `EnrollmentPolicy`, & Defaults -/

/- @tracks M3 -> [C2, P4, P6, P9, P10, P22, P23, P26] -/
inductive ToppedFinset (α : Type) where
  | finSet (elems : List α)
  | allPrin
  deriving DecidableEq, Repr, Inhabited

/- @tracks M3 -> [C2, P4, P6, P9, P10, P22, P23, P26] -/
structure Visibility where
  includeSub : Bool
  extraReaders : ToppedFinset PrincipalId
  deriving DecidableEq, Repr, Inhabited

namespace Visibility

def norm (v : Visibility) : Visibility :=
  match v.extraReaders with
  | .allPrin => ⟨true, .allPrin⟩
  | .finSet ps => ⟨v.includeSub, .finSet (dedup ps)⟩

def ownerOnly : Visibility := ⟨false, .finSet []⟩
def submitterAndStewards : Visibility := ⟨true, .finSet []⟩
def scopedSet (ps : List PrincipalId) : Visibility := ⟨false, .finSet (dedup ps)⟩
def submitterAndScoped (ps : List PrincipalId) : Visibility := ⟨true, .finSet (dedup ps)⟩
def publicAuth : Visibility := ⟨true, .allPrin⟩

def isPublic (v : Visibility) : Bool :=
  match v.extraReaders with
  | .allPrin => true
  | .finSet _ => false

def le (v1 v2 : Visibility) : Bool :=
  match v1.extraReaders, v2.extraReaders with
  | _, .allPrin => true
  | .allPrin, .finSet _ => false
  | .finSet p1, .finSet p2 => (!v1.includeSub || v2.includeSub) && subsetOf p1 p2

def meet (v1 v2 : Visibility) : Visibility :=
  match v1.extraReaders, v2.extraReaders with
  | .allPrin, _ => v2.norm
  | _, .allPrin => v1.norm
  | .finSet p1, .finSet p2 => ⟨v1.includeSub && v2.includeSub, .finSet (setInter (dedup p1) (dedup p2))⟩

def join (v1 v2 : Visibility) : Visibility :=
  match v1.extraReaders, v2.extraReaders with
  | .allPrin, _ => publicAuth
  | _, .allPrin => publicAuth
  | .finSet p1, .finSet p2 => ⟨v1.includeSub || v2.includeSub, .finSet (dedup (setUnion p1 p2))⟩

end Visibility

/- @tracks M3 -> [C2, P4, P6, P9, P10, P22, P23, P26] -/
def visAllows (vis : Visibility) (admins : List PrincipalId) (subLineage : List PrincipalId)
    (pRead : PrincipalId) : Bool :=
  match vis.extraReaders with
  | .allPrin => true
  | .finSet p0 =>
    decide (pRead ∈ admins) ||
    (vis.includeSub && decide (pRead ∈ subLineage)) ||
    decide (pRead ∈ p0)

/- @tracks M3 -> [C2, P4, P6, P9, P10, P22, P23, P26] -/
def visSubsumes (vis1 : Visibility) (adm1 sub1 : List PrincipalId)
    (vis2 : Visibility) (adm2 sub2 : List PrincipalId) : Bool :=
  match vis1.extraReaders, vis2.extraReaders with
  | _, .allPrin => true
  | .allPrin, .finSet _ => false
  | .finSet p1, .finSet p2 =>
    let r1 := setUnion adm1 (setUnion (if vis1.includeSub then sub1 else []) p1)
    let r2 := setUnion adm2 (setUnion (if vis2.includeSub then sub2 else []) p2)
    subsetOf r1 r2

/- @tracks M3 -> [C2, P4, P6, P9, P10, P22, P23, P26] -/
inductive EnrollmentPolicy where
  | openSelfEnrollment
  | stewardSponsored (sponsorScope : ScopeId)
  deriving DecidableEq, Repr, Inhabited

def d0Enroll : EnrollmentPolicy := .openSelfEnrollment
def d0VisPriv : Visibility := Visibility.ownerOnly
def d0VisInb : Visibility := Visibility.submitterAndStewards

/-! ## `M4` · 8-Coordinate Product Capability Lattice (`CapMask`) & Confined Defaults -/

/- @tracks M4 -> [C2, P4, P8, P11, P12, P22] -/
inductive DeclassTarget where
  | toScope (σ : ScopeId)
  | toInbox (v : NodeId)
  | toExtIO (u : PrimId)
  deriving DecidableEq, Repr, Inhabited

/- @tracks M4 -> [C2, P4, P8, P11, P12, P22] -/
structure CapMask where
  readScopes : List ScopeId
  writeScopes : List ScopeId
  emitAskCaps : List (NodeId × Visibility)
  extIOPrims : List PrimId
  declassifyEdges : List (ScopeId × DeclassTarget)
  delegateScopes : List ScopeId
  managePolicyScopes : List ScopeId
  triageNodes : List NodeId
  deriving DecidableEq, Repr, Inhabited

namespace CapMask

def bot : CapMask :=
  { readScopes := []
    writeScopes := []
    emitAskCaps := []
    extIOPrims := []
    declassifyEdges := []
    delegateScopes := []
    managePolicyScopes := []
    triageNodes := [] }

def emitAskLe (m1 m2 : List (NodeId × Visibility)) : Bool :=
  (mapDom m1).all fun v =>
    match mapLookup v m1, mapLookup v m2 with
    | some vis1, some vis2 => Visibility.le vis1 vis2
    | none, _ => true
    | some _, none => false

def emitAskMeet (m1 m2 : List (NodeId × Visibility)) : List (NodeId × Visibility) :=
  (mapDom m1).foldr (fun v acc =>
    match mapLookup v m1, mapLookup v m2 with
    | some vis1, some vis2 => mapSet v (Visibility.meet vis1 vis2) acc
    | _, _ => acc) []

def emitAskJoin (m1 m2 : List (NodeId × Visibility)) : List (NodeId × Visibility) :=
  let allKeys := dedup (mapDom m1 ++ mapDom m2)
  allKeys.foldr (fun v acc =>
    match mapLookup v m1, mapLookup v m2 with
    | some vis1, some vis2 => mapSet v (Visibility.join vis1 vis2) acc
    | some vis1, none => mapSet v vis1.norm acc
    | none, some vis2 => mapSet v vis2.norm acc
    | none, none => acc) []

def le (c1 c2 : CapMask) : Bool :=
  subsetOf c1.readScopes c2.readScopes &&
  subsetOf c1.writeScopes c2.writeScopes &&
  emitAskLe c1.emitAskCaps c2.emitAskCaps &&
  subsetOf c1.extIOPrims c2.extIOPrims &&
  subsetOf c1.declassifyEdges c2.declassifyEdges &&
  subsetOf c1.delegateScopes c2.delegateScopes &&
  subsetOf c1.managePolicyScopes c2.managePolicyScopes &&
  subsetOf c1.triageNodes c2.triageNodes

def meet (c1 c2 : CapMask) : CapMask :=
  { readScopes := dedup (setInter c1.readScopes c2.readScopes)
    writeScopes := dedup (setInter c1.writeScopes c2.writeScopes)
    emitAskCaps := emitAskMeet c1.emitAskCaps c2.emitAskCaps
    extIOPrims := dedup (setInter c1.extIOPrims c2.extIOPrims)
    declassifyEdges := dedup (setInter c1.declassifyEdges c2.declassifyEdges)
    delegateScopes := dedup (setInter c1.delegateScopes c2.delegateScopes)
    managePolicyScopes := dedup (setInter c1.managePolicyScopes c2.managePolicyScopes)
    triageNodes := dedup (setInter c1.triageNodes c2.triageNodes) }

def join (c1 c2 : CapMask) : CapMask :=
  { readScopes := dedup (setUnion c1.readScopes c2.readScopes)
    writeScopes := dedup (setUnion c1.writeScopes c2.writeScopes)
    emitAskCaps := emitAskJoin c1.emitAskCaps c2.emitAskCaps
    extIOPrims := dedup (setUnion c1.extIOPrims c2.extIOPrims)
    declassifyEdges := dedup (setUnion c1.declassifyEdges c2.declassifyEdges)
    delegateScopes := dedup (setUnion c1.delegateScopes c2.delegateScopes)
    managePolicyScopes := dedup (setUnion c1.managePolicyScopes c2.managePolicyScopes)
    triageNodes := dedup (setUnion c1.triageNodes c2.triageNodes) }

def d0Pure (inputs : List ScopeId) : CapMask :=
  { bot with readScopes := dedup inputs }

def d0Local (σ : ScopeId) : CapMask :=
  { bot with readScopes := [σ], writeScopes := [σ] }

end CapMask

/-! ## `M5` & `M6` · Non-Conflated `VerifierRef`, `CredRule`, `DepEdgeMode`, & `OverlayCell` -/

/- @tracks M5 -> [C2, P3, P6, P7, P8, P16, P30] -/
inductive VerifierRef where
  | pinVerifierDigest (d : Digest)
  | trackVerifierSym (v : NodeId) (ch : ChannelId) (k : SymbolKey)
  deriving DecidableEq, Repr, Inhabited

def d0VerifierRef (d : Digest) : VerifierRef := .pinVerifierDigest d

/- @tracks M5 -> [C2, P3, P6, P7, P8, P16, P30] -/
inductive CredRule where
  | bootKey (pk : PubKey)
  | extClaim (verRef : VerifierRef) (iss : IssuerId) (sub : SubjectId)
  deriving DecidableEq, Repr, Inhabited

/- @tracks M5 -> [C2, P3, P6, P7, P8, P16, P30] -/
structure AnchorPossessionSig where
  signer : PrivKey
  targetNode : NodeId
  recEpoch : Nat
  custodian : PrincipalId
  pubKey : PubKey
  deriving DecidableEq, Repr, Inhabited

def verifyAnchorPossession (v : NodeId) (ep : Nat) (p : PrincipalId) (pk : PubKey)
    (sig : AnchorPossessionSig) : Bool :=
  (sig.signer.id == pk.id) &&
  (sig.targetNode == v) &&
  (sig.recEpoch == ep) &&
  (sig.custodian == p) &&
  (sig.pubKey == pk)

/- @tracks M6 -> [C1, C2, C3, P9, P15, P16, P17, P18, P19, P29] -/
inductive DepEdgeMode where
  | track (ch : ChannelId)
  | pinSnap (t0 : Nat)
  | pinKeyDigest (k0 : SymbolKey) (d0 : Digest)
  deriving DecidableEq, Repr, Inhabited

def d0DepEdgeMode : DepEdgeMode := .track ch0

/- @tracks M6 -> [C1, C2, C3, P9, P15, P16, P17, P18, P19, P29] -/
inductive OverlayCell where
  | inherit
  | suppress
  | localValue (d : Digest)
  deriving DecidableEq, Repr, Inhabited

def d0OverlayCell : OverlayCell := .inherit

/- @tracks M6 -> [C1, C2, C3, P9, P15, P16, P17, P18, P19, P29] -/
inductive CycleDiag where
  | backEdge (src : NodeId) (dst : NodeId)
  deriving DecidableEq, Repr, Inhabited

/-! ## `M12` & `M7` · Total Values, Total Expressions, & Content-Addressed Artifacts -/

/- @tracks M12 -> [P2, P11, P12, P13, P27] -/
inductive Value where
  | valNat (n : Nat)
  | valBytes (tag : Nat) (byteLen : Nat)
  | valNone
  | valSome (v : Value)
  | valPair (v1 v2 : Value)
  | valErr
  deriving DecidableEq, Repr, Inhabited

def payloadSize : Value → Nat
  | .valNat _ => 1
  | .valBytes _ len => len + 1
  | .valNone => 1
  | .valSome v => 1 + payloadSize v
  | .valPair v1 v2 => 1 + payloadSize v1 + payloadSize v2
  | .valErr => 1

/- @tracks M12 -> [P2, P11, P12, P13, P27] -/
inductive PureOp where
  | add
  | sub
  | mul
  | div
  | eqOp
  deriving DecidableEq, Repr, Inhabited

/- @tracks M12 -> [P2, P11, P12, P13, P27] -/
inductive Expr where
  | const (v : Value)
  | reg (r : RegId)
  | combine (op : PureOp) (e1 e2 : Expr)
  deriving DecidableEq, Repr, Inhabited

def extractNatForPureOp : Value → Option Nat
  | .valNat n => some n
  | .valSome (.valNat n) => some n
  | _ => none

/- @tracks M12 -> [P2, P11, P12, P13, P27] -/
def evalExpr (e : Expr) (readBuf : List (RegId × Value)) : Value :=
  match e with
  | .const v => v
  | .reg r =>
    match mapLookup r readBuf with
    | some v => v
    | none => .valNone
  | .combine op e1 e2 =>
    let v1 := evalExpr e1 readBuf
    let v2 := evalExpr e2 readBuf
    match op with
    | .add =>
      match extractNatForPureOp v1, extractNatForPureOp v2 with
      | some n1, some n2 => .valNat (n1 + n2)
      | _, _ => .valErr
    | .sub =>
      match extractNatForPureOp v1, extractNatForPureOp v2 with
      | some n1, some n2 => .valNat (n1 - n2)
      | _, _ => .valErr
    | .mul =>
      match extractNatForPureOp v1, extractNatForPureOp v2 with
      | some n1, some n2 => .valNat (n1 * n2)
      | _, _ => .valErr
    | .div =>
      match extractNatForPureOp v1, extractNatForPureOp v2 with
      | some n1, some n2 => if n2 == 0 then .valErr else .valNat (n1 / n2)
      | _, _ => .valErr
    | .eqOp =>
      .valNat (if v1 == v2 then 1 else 0)

/- @tracks M7 -> [P1, P2, P11, P17, P26] -/
inductive ArtKind where
  | operator
  | verifier
  | schema
  | document
  deriving DecidableEq, Repr, Inhabited

/- @tracks M7 -> [P1, P2, P11, P17, P26] -/
structure Artifact where
  kind : ArtKind
  author : PrincipalId
  reqPrims : List PrimId
  declCaps : CapMask
  depRefs : List (SymbolKey × Option Digest)
  payload : Value
  deriving DecidableEq, Repr, Inhabited

/-- Untruncated prefix-free list encoder over `List Nat` for collision-free `artifactDigest`. -/
def encList {α : Type} (enc : α → List Nat) : List α → List Nat
  | [] => [0]
  | x :: xs => 1 :: (enc x ++ encList enc xs)

theorem encList_append_inj {α : Type} {enc : α → List Nat}
    (hEnc : ∀ {x1 x2 : α} {r1 r2 : List Nat}, enc x1 ++ r1 = enc x2 ++ r2 → x1 = x2 ∧ r1 = r2) :
    ∀ {l1 l2 : List α} {r1 r2 : List Nat},
      encList enc l1 ++ r1 = encList enc l2 ++ r2 → l1 = l2 ∧ r1 = r2
  | [], [], _, _, h => by
    simp [encList] at h
    exact ⟨rfl, h⟩
  | [], _ :: _, _, _, h => by
    simp [encList] at h
  | _ :: _, [], _, _, h => by
    simp [encList] at h
  | _ :: _, _ :: _, _, _, h => by
    simp only [encList, List.cons_append, List.append_assoc, List.cons.injEq] at h
    obtain ⟨hx, hr⟩ := hEnc h.2
    obtain ⟨hxs, hrest⟩ := encList_append_inj hEnc hr
    exact ⟨by rw [hx, hxs], hrest⟩

def valueTokens : Value → List Nat
  | .valNat n => [0, n]
  | .valBytes tag len => [1, tag, len]
  | .valNone => [2]
  | .valSome v => 3 :: valueTokens v
  | .valPair v1 v2 => 4 :: (valueTokens v1 ++ valueTokens v2)
  | .valErr => [5]

theorem valueTokens_append_inj :
    ∀ {v1 v2 : Value} {r1 r2 : List Nat},
      valueTokens v1 ++ r1 = valueTokens v2 ++ r2 → v1 = v2 ∧ r1 = r2
  | .valNat n1, v2, r1, r2, h => by
    cases v2 <;> simp [valueTokens] at h
    exact ⟨by rw [h.1], h.2⟩
  | .valBytes t1 l1, v2, r1, r2, h => by
    cases v2 <;> simp [valueTokens] at h
    exact ⟨by rw [h.1, h.2.1], h.2.2⟩
  | .valNone, v2, r1, r2, h => by
    cases v2 <;> simp [valueTokens] at h
    exact ⟨rfl, h⟩
  | .valSome u1, v2, r1, r2, h => by
    cases v2 <;> simp [valueTokens] at h
    obtain ⟨hu, hr⟩ := valueTokens_append_inj h
    exact ⟨by rw [hu], hr⟩
  | .valPair a1 b1, v2, r1, r2, h => by
    cases v2 with
    | valPair a2 b2 =>
      simp only [valueTokens, List.cons_append, List.append_assoc, List.cons.injEq] at h
      obtain ⟨ha, hrem⟩ := valueTokens_append_inj h.2
      obtain ⟨hb, hr⟩ := valueTokens_append_inj hrem
      exact ⟨by rw [ha, hb], hr⟩
    | _ => simp [valueTokens] at h
  | .valErr, v2, r1, r2, h => by
    cases v2 <;> simp [valueTokens] at h
    exact ⟨rfl, h⟩

def artKindToken : ArtKind → Nat
  | .operator => 0
  | .verifier => 1
  | .schema => 2
  | .document => 3

theorem artKindToken_inj {k1 k2 : ArtKind} (h : artKindToken k1 = artKindToken k2) : k1 = k2 := by
  cases k1 <;> cases k2 <;> simp [artKindToken] at h <;> rfl

def toppedPrinTokens : ToppedFinset PrincipalId → List Nat
  | .allPrin => [0]
  | .finSet ps => 1 :: encList (fun p => [p.val]) ps

theorem toppedPrinTokens_append_inj {t1 t2 : ToppedFinset PrincipalId} {r1 r2 : List Nat}
    (h : toppedPrinTokens t1 ++ r1 = toppedPrinTokens t2 ++ r2) : t1 = t2 ∧ r1 = r2 := by
  have hPrin : ∀ {p1 p2 : PrincipalId} {q1 q2 : List Nat},
      [p1.val] ++ q1 = [p2.val] ++ q2 → p1 = p2 ∧ q1 = q2 := by
    intro ⟨a⟩ ⟨b⟩ q1 q2 hp
    simp at hp
    exact ⟨by rw [hp.1], hp.2⟩
  cases t1 with
  | allPrin =>
    cases t2 <;> simp [toppedPrinTokens] at h
    exact ⟨rfl, h⟩
  | finSet ps1 =>
    cases t2 with
    | allPrin => simp [toppedPrinTokens] at h
    | finSet ps2 =>
      simp only [toppedPrinTokens, List.cons_append, List.cons.injEq] at h
      obtain ⟨hps, hr⟩ := encList_append_inj hPrin h.2
      exact ⟨by rw [hps], hr⟩

def visTokens (vis : Visibility) : List Nat :=
  (if vis.includeSub then 1 else 0) :: toppedPrinTokens vis.extraReaders

theorem visTokens_append_inj {v1 v2 : Visibility} {r1 r2 : List Nat}
    (h : visTokens v1 ++ r1 = visTokens v2 ++ r2) : v1 = v2 ∧ r1 = r2 := by
  rcases v1 with ⟨b1, t1⟩
  rcases v2 with ⟨b2, t2⟩
  simp only [visTokens, List.cons_append, List.cons.injEq] at h
  have hb : b1 = b2 := by
    cases b1 <;> cases b2 <;> simp at h <;> rfl
  obtain ⟨ht, hr⟩ := toppedPrinTokens_append_inj h.2
  exact ⟨by rw [hb, ht], hr⟩

def declassTargetTokens : DeclassTarget → List Nat
  | .toScope σ => [0, σ.val]
  | .toInbox v => [1, v.val]
  | .toExtIO u => [2, u.val]

theorem declassTargetTokens_append_inj {d1 d2 : DeclassTarget} {r1 r2 : List Nat}
    (h : declassTargetTokens d1 ++ r1 = declassTargetTokens d2 ++ r2) : d1 = d2 ∧ r1 = r2 := by
  cases d1 with
  | toScope s1 =>
    cases s1
    cases d2 with
    | toScope s2 => cases s2; simp [declassTargetTokens] at h; exact ⟨by rw [h.1], h.2⟩
    | _ => simp [declassTargetTokens] at h
  | toInbox v1 =>
    cases v1
    cases d2 with
    | toInbox v2 => cases v2; simp [declassTargetTokens] at h; exact ⟨by rw [h.1], h.2⟩
    | _ => simp [declassTargetTokens] at h
  | toExtIO u1 =>
    cases u1
    cases d2 with
    | toExtIO u2 => cases u2; simp [declassTargetTokens] at h; exact ⟨by rw [h.1], h.2⟩
    | _ => simp [declassTargetTokens] at h

def capMaskTokens (c : CapMask) : List Nat :=
  encList (fun σ => [σ.val]) c.readScopes ++
  encList (fun σ => [σ.val]) c.writeScopes ++
  encList (fun (v, vis) => v.val :: visTokens vis) c.emitAskCaps ++
  encList (fun u => [u.val]) c.extIOPrims ++
  encList (fun (σ, dst) => σ.val :: declassTargetTokens dst) c.declassifyEdges ++
  encList (fun σ => [σ.val]) c.delegateScopes ++
  encList (fun σ => [σ.val]) c.managePolicyScopes ++
  encList (fun v => [v.val]) c.triageNodes

theorem capMaskTokens_append_inj {c1 c2 : CapMask} {r1 r2 : List Nat}
    (h : capMaskTokens c1 ++ r1 = capMaskTokens c2 ++ r2) : c1 = c2 ∧ r1 = r2 := by
  have hSc : ∀ {s1 s2 : ScopeId} {q1 q2 : List Nat},
      [s1.val] ++ q1 = [s2.val] ++ q2 → s1 = s2 ∧ q1 = q2 := by
    intro ⟨a⟩ ⟨b⟩ q1 q2 hs; simp at hs; exact ⟨by rw [hs.1], hs.2⟩
  have hNd : ∀ {v1 v2 : NodeId} {q1 q2 : List Nat},
      [v1.val] ++ q1 = [v2.val] ++ q2 → v1 = v2 ∧ q1 = q2 := by
    intro ⟨a⟩ ⟨b⟩ q1 q2 hv; simp at hv; exact ⟨by rw [hv.1], hv.2⟩
  have hPr : ∀ {u1 u2 : PrimId} {q1 q2 : List Nat},
      [u1.val] ++ q1 = [u2.val] ++ q2 → u1 = u2 ∧ q1 = q2 := by
    intro ⟨a⟩ ⟨b⟩ q1 q2 hu; simp at hu; exact ⟨by rw [hu.1], hu.2⟩
  have hAsk : ∀ {e1 e2 : NodeId × Visibility} {q1 q2 : List Nat},
      (e1.1.val :: visTokens e1.2) ++ q1 = (e2.1.val :: visTokens e2.2) ++ q2 →
      e1 = e2 ∧ q1 = q2 := by
    intro ⟨⟨v1⟩, vis1⟩ ⟨⟨v2⟩, vis2⟩ q1 q2 he
    simp only [List.cons_append, List.cons.injEq] at he
    obtain ⟨hvis, hq⟩ := visTokens_append_inj he.2
    exact ⟨by rw [he.1, hvis], hq⟩
  have hDec : ∀ {e1 e2 : ScopeId × DeclassTarget} {q1 q2 : List Nat},
      (e1.1.val :: declassTargetTokens e1.2) ++ q1 = (e2.1.val :: declassTargetTokens e2.2) ++ q2 →
      e1 = e2 ∧ q1 = q2 := by
    intro ⟨⟨s1⟩, d1⟩ ⟨⟨s2⟩, d2⟩ q1 q2 he
    simp only [List.cons_append, List.cons.injEq] at he
    obtain ⟨hd, hq⟩ := declassTargetTokens_append_inj he.2
    exact ⟨by rw [he.1, hd], hq⟩
  rcases c1 with ⟨rs1, ws1, ea1, io1, de1, ds1, mp1, tn1⟩
  rcases c2 with ⟨rs2, ws2, ea2, io2, de2, ds2, mp2, tn2⟩
  simp only [capMaskTokens, List.append_assoc] at h
  obtain ⟨h1, h⟩ := encList_append_inj hSc h
  obtain ⟨h2, h⟩ := encList_append_inj hSc h
  obtain ⟨h3, h⟩ := encList_append_inj hAsk h
  obtain ⟨h4, h⟩ := encList_append_inj hPr h
  obtain ⟨h5, h⟩ := encList_append_inj hDec h
  obtain ⟨h6, h⟩ := encList_append_inj hSc h
  obtain ⟨h7, h⟩ := encList_append_inj hSc h
  obtain ⟨h8, h⟩ := encList_append_inj hNd h
  exact ⟨by rw [h1, h2, h3, h4, h5, h6, h7, h8], h⟩

def depRefTokens : SymbolKey × Option Digest → List Nat
  | (k, none) => [k.val, 0]
  | (k, some d) => k.val :: 1 :: encList (fun t => [t]) d.tokens

theorem depRefTokens_append_inj {p1 p2 : SymbolKey × Option Digest} {r1 r2 : List Nat}
    (h : depRefTokens p1 ++ r1 = depRefTokens p2 ++ r2) : p1 = p2 ∧ r1 = r2 := by
  have hNat : ∀ {n1 n2 : Nat} {q1 q2 : List Nat},
      [n1] ++ q1 = [n2] ++ q2 → n1 = n2 ∧ q1 = q2 := by
    intro n1 n2 q1 q2 hn; simp at hn; exact hn
  rcases p1 with ⟨⟨k1⟩, d1?⟩
  rcases p2 with ⟨⟨k2⟩, d2?⟩
  cases d1? with
  | none =>
    cases d2? with
    | none =>
      simp [depRefTokens] at h
      exact ⟨by rw [h.1], h.2⟩
    | some _ => simp [depRefTokens] at h
  | some d1 =>
    cases d2? with
    | none => simp [depRefTokens] at h
    | some d2 =>
      rcases d1 with ⟨toks1⟩
      rcases d2 with ⟨toks2⟩
      simp only [depRefTokens, List.cons_append, List.cons.injEq] at h
      obtain ⟨ht, hr⟩ := encList_append_inj hNat h.2.2
      exact ⟨by rw [h.1, ht], hr⟩

/- @tracks M7 -> [P1, P2, P11, P17, P26] -/
def artifactDigest (a : Artifact) : Digest :=
  ⟨artKindToken a.kind ::
   a.author.val ::
   (encList (fun u => [u.val]) a.reqPrims ++
    capMaskTokens a.declCaps ++
    encList depRefTokens a.depRefs ++
    valueTokens a.payload)⟩

/- @tracks M7 -> [P1, P2, P11, P17, P26] -/
theorem artifactDigest_injective {a1 a2 : Artifact}
    (h : artifactDigest a1 = artifactDigest a2) : a1 = a2 := by
  have hPr : ∀ {u1 u2 : PrimId} {q1 q2 : List Nat},
      [u1.val] ++ q1 = [u2.val] ++ q2 → u1 = u2 ∧ q1 = q2 := by
    intro ⟨a⟩ ⟨b⟩ q1 q2 hu; simp at hu; exact ⟨by rw [hu.1], hu.2⟩
  rcases a1 with ⟨k1, ⟨au1⟩, rp1, dc1, dr1, pay1⟩
  rcases a2 with ⟨k2, ⟨au2⟩, rp2, dc2, dr2, pay2⟩
  have hToks : (artifactDigest ⟨k1, ⟨au1⟩, rp1, dc1, dr1, pay1⟩).tokens ++ [] =
               (artifactDigest ⟨k2, ⟨au2⟩, rp2, dc2, dr2, pay2⟩).tokens ++ [] := by
    rw [h]
  simp only [artifactDigest, List.append_assoc, List.append_nil, List.cons.injEq] at hToks
  have hk : k1 = k2 := artKindToken_inj hToks.1
  have hau : au1 = au2 := hToks.2.1
  have hRem :
      encList (fun u => [u.val]) rp1 ++ (capMaskTokens dc1 ++ (encList depRefTokens dr1 ++ (valueTokens pay1 ++ []))) =
      encList (fun u => [u.val]) rp2 ++ (capMaskTokens dc2 ++ (encList depRefTokens dr2 ++ (valueTokens pay2 ++ []))) := by
    simpa only [List.append_nil] using hToks.2.2
  obtain ⟨hrp, hRem⟩ := encList_append_inj hPr hRem
  obtain ⟨hdc, hRem⟩ := capMaskTokens_append_inj hRem
  obtain ⟨hdr, hRem⟩ := encList_append_inj depRefTokens_append_inj hRem
  obtain ⟨hpay, _⟩ := valueTokens_append_inj hRem
  rw [hk, hau, hrp, hdc, hdr, hpay]

/-! ## `M8` · Bounds, Persistence, GrantHistoryMode, ACL Grants, & Multi-Scope Delegation Links -/

/- @tracks M8 -> [C2, C3, P6, P8, P28, P29] -/
inductive Bound where
  | finite (b : Nat)
  | unbounded
  deriving DecidableEq, Repr, Inhabited

def withinBound (n : Nat) : Bound → Bool
  | .unbounded => true
  | .finite b => decide (n ≤ b)

/- @tracks M8 -> [C2, C3, P6, P8, P28, P29] -/
inductive Persistence where
  | maxTriggers (b : Nat)
  | standingUntilRevoked
  deriving DecidableEq, Repr, Inhabited

def d0Persistence : Persistence := .standingUntilRevoked

/- @tracks M8 -> [C2, C3, P6, P8, P28, P29] -/
inductive GrantHistoryMode where
  | forwardFromGrantEpoch
  | historicalFrom (e0 : Nat)
  deriving DecidableEq, Repr, Inhabited

def d0GrantHistory : GrantHistoryMode := .forwardFromGrantEpoch

/- @tracks M8 -> [C2, C3, P6, P8, P28, P29] -/
structure AclGrant where
  grantee : PrincipalId
  mask : CapMask
  grantEpoch : Nat
  historyMode : GrantHistoryMode
  leaseExpiry : Bound
  revoked : Bool
  deriving DecidableEq, Repr, Inhabited

def grantWatermark (g : AclGrant) : Nat :=
  match g.historyMode with
  | .forwardFromGrantEpoch => g.grantEpoch
  | .historicalFrom e0 => e0

/- @tracks M8 -> [C2, C3, P6, P8, P28, P29] -/
structure ScopeLinkSlice where
  mask : CapMask
  grantEpoch : Nat
  historyMode : GrantHistoryMode
  revokedOnScope : Bool
  deriving DecidableEq, Repr, Inhabited

def sliceWatermark (s : ScopeLinkSlice) : Nat :=
  match s.historyMode with
  | .forwardFromGrantEpoch => s.grantEpoch
  | .historicalFrom e0 => e0

/- @tracks M8 -> [C2, C3, P6, P8, P28, P29] -/
structure DelegationLinkSpec where
  id : DelegationId
  delegator : ActorId
  delegatee : ActorId
  scopeCapMap : List (ScopeId × (CapMask × GrantHistoryMode))
  canSubdelegate : Bool
  persistence : Persistence
  leaseExpiry : Bound
  deriving DecidableEq, Repr, Inhabited

/- @tracks M8 -> [C2, C3, P6, P8, P28, P29] -/
structure LinkCore where
  id : DelegationId
  delegator : ActorId
  delegatee : ActorId
  parentLinkId? : Option DelegationId := none
  scopes : List ScopeId
  canSubdelegate : Bool
  persistence : Persistence
  triggersUsed : Nat
  leaseExpiry : Bound
  globalRevoked : Bool
  deriving DecidableEq, Repr, Inhabited

/-! ## `M9`..`M12` · Inbound Store, Tripartite Classifier, Promotion, Watches, & `InvCtx` -/

/- @tracks M9 -> [C2, P14, P20, P21, P22, P23, P24, P25, P28] -/
structure InboundQuota where
  maxOpenPerSender : Bound
  maxPayloadUnits : Bound
  deriving DecidableEq, Repr, Inhabited

def d0InboundQuota : InboundQuota :=
  { maxOpenPerSender := .finite 16, maxPayloadUnits := .finite 1024 }

/- @tracks M9 -> [C2, P14, P20, P21, P22, P23, P24, P25, P28] -/
inductive TriClass where
  | cat1 (ptrs : List (ScopeId × SymbolKey × Digest))
  | cat2 (subTag : TagId) (foundPtrs : List (ScopeId × SymbolKey × Digest))
      (watchPtr? : Option (ScopeId × SymbolKey))
  | cat3 (uObs : PrimId)
  deriving DecidableEq, Repr, Inhabited

def tagMissingArtifact : TagId := ⟨0⟩
def tagMissingGrant : TagId := ⟨1⟩

structure TriageEntry where
  responderRoot : PrincipalId
  triClass : TriClass
  replyEpoch : Nat
  closedAsk : Bool
  deriving DecidableEq, Repr, Inhabited

/- @tracks M9 -> [C2, P14, P20, P21, P22, P23, P24, P25, P28] -/
structure InboundRecord where
  rootSubmitter : PrincipalId
  forwarders : List PrincipalId
  quotaSender : PrincipalId
  allowUpstreamForward : Bool
  reqPrims : List PrimId
  payload : Value
  vis : Visibility
  writeEpoch : Nat
  isOpen : Bool
  replies : List TriageEntry
  deriving DecidableEq, Repr, Inhabited

/- @tracks M10 -> [C2, P20, P21, P26, P28] -/
structure PromoProposal where
  proposer : PrincipalId
  target : NodeId
  bundle : List (SymbolKey × Digest)
  approvals : List PrincipalId
  passedChecks : List CheckId
  committed : Bool
  deriving DecidableEq, Repr, Inhabited

/- @tracks M11 -> [C2, C3, P20, P27, P28] -/
structure WatchSub where
  subId : SubId
  owner : PrincipalId
  agent : AgentId
  watchNode : NodeId
  watchChain : List DelegationId
  srcScope : ScopeId
  srcKey : SymbolKey
  deriving DecidableEq, Repr, Inhabited

/- @tracks M11 -> [C2, C3, P20, P27, P28] -/
structure WatchEvent where
  evId : WatchId
  srcScope : ScopeId
  writeEpoch : Nat
  agent : AgentId
  watchChain : List DelegationId
  hopsRem : Nat
  consumed : Bool
  deriving DecidableEq, Repr, Inhabited

/- @tracks M12 -> [P2, P11, P12, P13, P27] -/
structure InvCtx where
  invId : InvId
  hostScope : ScopeId
  caller : ActorId
  rootPrin : PrincipalId
  chain? : Option (List DelegationId)
  digest : Digest
  cap : CapMask
  frameFuel : Nat
  hopBudget : Nat
  readBuf : List (RegId × Value)
  taintedBy : List ScopeId
  deriving DecidableEq, Repr, Inhabited

/-! ## Boundary Requests, Policy Patches, Core Operations, Micro-Ops, & Signatures (`M2`, `M14`..`M23`) -/

inductive BoundaryOutcome where
  | dataResult (payload : Value)
  | authVerified (dVer : Digest) (iss : IssuerId) (sub : SubjectId) (pkEph : PubKey)
  | authFailed
  deriving DecidableEq, Repr, Inhabited

inductive PolicyPatch where
  | setAdmins (newAdmins : List PrincipalId)
  | setVis (newVis : Visibility) (histMode : GrantHistoryMode)
  | addAclGrant (grantee : PrincipalId) (mask : CapMask) (histMode : GrantHistoryMode) (leaseExpiry : Bound)
  | revokeAclGrant (grantee : PrincipalId)
  | setQuota (newQuota : InboundQuota)
  | setAllowReaderAsks (allow : Bool) (maxVis : Visibility)
  | setWatchQuota (newWatchQuota : Bound)
  | setQuorum (newQuorum : Nat)
  | setRequiredChecks (newChecks : List CheckId)
  | setCascadeSteps (newCascadeSteps : Nat)
  | setEnrollPolicy (newPolicy : EnrollmentPolicy)
  deriving DecidableEq, Repr, Inhabited

/- @tracks M15 -> [C2, P3, P6, P7, P8, P10, P30] -/
/- @tracks M16 -> [C2, C3, P1, P2, P3, P4, P5, P9, P10, P11, P15, P16, P17, P18, P29] -/
inductive CoreOp where
  | opUpdateAuthBinding (newRules : List CredRule)
  | opRecoverPrincipal (newRules : List CredRule) (newPkPrec : PubKey)
  | opRegisterAgent (aNew : AgentId) (pkA : PubKey)
  | opAllocateFuel (aTarget : AgentId) (delta : Nat)
  | opSplitFuelToSubAgent (aChild : AgentId) (fSub : Nat)
  | opCreateNode (vNew : NodeId) (nodeLog : LogId)
      (privScope : ScopeId) (privLog : LogId)
      (expScope : ScopeId) (expLog : LogId)
      (inbScope : ScopeId) (inbLog : LogId)
      (anchors : List (PrincipalId × PubKey)) (possSigs : List AnchorPossessionSig)
  | opRotateRecoveryAnchors (v : NodeId) (newAnchors : List (PrincipalId × PubKey))
      (possSigs : List AnchorPossessionSig)
  | opRecoverNode (v : NodeId) (newAdmins : List PrincipalId) (resetVis : Bool)
  | opWriteData (σ : ScopeId) (k : SymbolKey) (val : Value)
  | opStoreArtifact (σ : ScopeId) (art : Artifact)
  | opSetOverlay (σ : ScopeId) (k : SymbolKey) (cell : OverlayCell)
  | opUnoverride (σ : ScopeId) (k : SymbolKey)
  | opPublishChannel (v : NodeId) (ch : ChannelId) (cursor : Nat)
  | opSetDeps (v : NodeId) (newDeps : List (NodeId × DepEdgeMode))
  | opManagePolicy (σ : ScopeId) (patch : PolicyPatch)
  | opCreateDelegation (spec : DelegationLinkSpec)
  | opRevokeDelegation (σ? : Option ScopeId) (targetLinkId : DelegationId)
  | opBeginInvoke (invId : InvId) (σHost : ScopeId) (dArt : Digest)
      (hReq : CapMask) (fAlloc : Nat) (argVals : List (RegId × Value)) (argTaints : List ScopeId)
  | opEndInvoke (invId : InvId)
  | opRequestExternalIO (reqId : ReqId) (σDst : ScopeId) (prim : PrimId) (params : Value)
  | opSubmitInbound (vTgt : NodeId) (reqId : InboundId) (reqPrims : List PrimId)
      (payload : Value) (declaredSizeHint : Nat) (visAsk : Visibility) (allowFwd : Bool)
  | opForwardInbound (vMid : NodeId) (pQSender : PrincipalId) (origId : InboundId)
      (vUp : NodeId) (newId : InboundId)
  | opClarifyInbound (vTgt : NodeId) (pQSender : PrincipalId) (reqId : InboundId)
      (newReqPrims : List PrimId) (newPayload : Value)
  | opTriageInbound (vTgt : NodeId) (pQSender : PrincipalId) (reqId : InboundId)
      (triClass : TriClass) (closeFlag : Bool)
  | opProposePromotion (vTgt : NodeId) (propId : PropId) (bundle : List (SymbolKey × Digest))
  | opRecordPromoCheck (vTgt : NodeId) (propId : PropId) (expectedBundle : List (SymbolKey × Digest))
      (chk : CheckId)
  | opApprovePromotion (vTgt : NodeId) (propId : PropId) (expectedBundle : List (SymbolKey × Digest))
  | opCommitPromotion (vTgt : NodeId) (propId : PropId) (payloads : List (SymbolKey × Artifact))
  | opSubscribeWatch (subId : SubId) (agent : AgentId) (vWatch : NodeId)
      (watchChain : List DelegationId) (σSrc : ScopeId) (kSrc : SymbolKey)
  | opUnsubscribeWatch (σSrc : ScopeId) (subId : SubId)
  deriving DecidableEq, Repr, Inhabited

/- @tracks M18 -> [P2, P11, P12, P13, P22, P27] -/
inductive ArtifactMicroOp where
  | mopRead (σ : ScopeId) (k : SymbolKey) (dstReg : RegId)
  | mopWrite (σDst : ScopeId) (k : SymbolKey) (expr : Expr)
  | mopEmitAsk (vTgt : NodeId) (reqId : InboundId) (reqPrims : List PrimId)
      (visAsk : Visibility) (allowFwd : Bool) (expr : Expr)
  | mopExternalIO (reqId : ReqId) (σDst : ScopeId) (prim : PrimId) (expr : Expr)
  | mopDelegate (spec : DelegationLinkSpec)
  | mopManagePolicy (σ : ScopeId) (patch : PolicyPatch)
  | mopMutateAuthBinding (targetPrin : PrincipalId) (newRules : List CredRule)
  | mopRecoverNode (targetNode : NodeId) (newAdmins : List PrincipalId) (resetVis : Bool)
  | mopForgeObservation (reqId : ReqId) (prim : PrimId) (outcome : BoundaryOutcome)
  deriving DecidableEq, Repr, Inhabited

/- @tracks M2 -> [C1, C2, P3, P7, P13, P14, P30] -/
inductive SignableMsg where
  | msgEnroll (pNew : PrincipalId) (initBind : List CredRule) (pkPrec : PubKey)
  | msgEnrollSponsor (pSp : PrincipalId) (prinNonce : Nat) (vTarget : NodeId) (pNew : PrincipalId)
  | msgExtClaim (dVer : Digest) (iss : IssuerId) (sub : SubjectId) (pkEph : PubKey)
  | msgAuthInit (reqId : ReqId) (p : PrincipalId) (dVer : Digest) (iss : IssuerId)
      (sub : SubjectId) (pkEph : PubKey)
  | msgAuthDone (p : PrincipalId) (reqId : ReqId) (tokNew : SessionId)
  | msgBoot (p : PrincipalId) (prinNonce : Nat) (op : CoreOp)
  | msgPrinRec (p : PrincipalId) (prinNonce : Nat) (newRules : List CredRule) (newPkPrec : PubKey)
  | msgScopeRec (v : NodeId) (recEpoch : Nat) (op : CoreOp)
  | msgAgentOp (a : AgentId) (agentNonce : Nat) (chain : List DelegationId) (op : CoreOp)
  | msgAgentRevoke (a : AgentId) (agentNonce : Nat) (σ? : Option ScopeId) (targetLinkId : DelegationId)
  | msgAgentReactive (a : AgentId) (agentNonce : Nat) (evId : WatchId)
      (chain : List DelegationId) (rop : CoreOp)
  | msgBoundaryObs (reqId : ReqId) (prim : PrimId) (outcome : BoundaryOutcome)
  | msgClockTick (tNew : Nat)
  deriving DecidableEq, Repr, Inhabited

/- @tracks M2 -> [C1, C2, P3, P7, P13, P14, P30] -/
structure Sig where
  signer : PrivKey
  msg : SignableMsg
  deriving DecidableEq, Repr, Inhabited

/- @tracks M2 -> [C1, C2, P3, P7, P13, P14, P30] -/
structure BoundarySeal where
  signer : PrivKey
  msg : SignableMsg
  deriving DecidableEq, Repr, Inhabited

/- @tracks M2 -> [C1, C2, P3, P7, P13, P14, P30] -/
def verifySig (pk : PubKey) (m : SignableMsg) (sig : Sig) : Bool :=
  (pk.id == sig.signer.id) && (m == sig.msg)

/- @tracks M2 -> [C1, C2, P3, P7, P13, P14, P30] -/
def verifyBoundarySeal (kBnd : KeyId) (m : SignableMsg) (bseal : BoundarySeal) : Bool :=
  (bseal.signer.id == kBnd) && (m == bseal.msg)

/- @tracks M5 -> [C2, P3, P6, P7, P8, P16, P30] -/
inductive AgentProof where
  | agentKeySig (pk : PubKey) (sig : Sig)
  deriving DecidableEq, Repr, Inhabited

/- @tracks M15 -> [C2, P3, P6, P7, P8, P10, P30] -/
inductive PrinProof where
  | activeSess (tok : SessionId)
  | bootSig (pk : PubKey) (sig : Sig)
  | prinRecSig (pkPrec : PubKey) (sig : Sig)
  | scopeRecSig (v : NodeId) (pkRec : PubKey) (sig : Sig)
  deriving DecidableEq, Repr, Inhabited

/- @tracks M19 -> [C1, P6, P7, P13, P27] -/
inductive BoundaryEvent where
  | boundaryObs (bseal : BoundarySeal) (reqId : ReqId) (prim : PrimId) (outcome : BoundaryOutcome)
  | clockTick (bseal : BoundarySeal) (tNew : Nat)
  deriving DecidableEq, Repr, Inhabited

/- @tracks M14 -> [C1, P6, P7, P8] -/
inductive Label where
  | lblEnrollPrincipal (pNew : PrincipalId) (initBind : List CredRule)
      (pkPrec : PubKey) (sigSelf : Sig) (sponsor? : Option (PrincipalId × PrinProof))
  | lblAuthInit (reqId : ReqId) (p : PrincipalId) (dVer : Digest)
      (iss : IssuerId) (sub : SubjectId) (extProof : Sig) (pkEph : PubKey) (sigInit : Sig)
  | lblAuthComplete (p : PrincipalId) (reqId : ReqId) (tokNew : SessionId) (sigEph : Sig)
  | lblPrincipal (p : PrincipalId) (auth : PrinProof) (op : CoreOp)
  | lblDelegated (a : AgentId) (chain : List DelegationId) (sess : AgentProof) (op : CoreOp)
  | lblAgentRevoke (a : AgentId) (sess : AgentProof) (σ? : Option ScopeId) (targetLinkId : DelegationId)
  | lblReactive (evId : WatchId) (a : AgentId) (chainAct : List DelegationId)
      (sess : AgentProof) (rop : CoreOp)
  | lblArtifactOp (invId : InvId) (mop : ArtifactMicroOp)
  | lblBoundary (bev : BoundaryEvent)
  deriving DecidableEq, Repr, Inhabited

/- @tracks M14 -> [C1, P6, P7, P8] -/
def isAutoLabel : Label → Bool
  | .lblDelegated _ _ _ _ => true
  | .lblAgentRevoke _ _ _ _ => true
  | .lblReactive _ _ _ _ _ => true
  | .lblArtifactOp _ _ => true
  | _ => false

/-! ## `M13` · Stream-Local States, `CommittedEvent`, `foldLocal`, `materialize`, & `WF` -/

inductive PendingAuthStatus where
  | waitingObs
  | verified
  | consumed
  deriving DecidableEq, Repr, Inhabited

/- @tracks M5 -> [C2, P3, P6, P7, P8, P16, P30] -/
structure PendingAuthChallenge where
  reqId : ReqId
  targetPrin : PrincipalId
  uIO : PrimId
  dVer : Digest
  iss : IssuerId
  sub : SubjectId
  extProof : Sig
  pkEph : PubKey
  expiresAt : Nat
  status : PendingAuthStatus
  deriving DecidableEq, Repr, Inhabited

structure ScopeBoundaryReq where
  reqId : ReqId
  dstScope : ScopeId
  prim : PrimId
  params : Value
  originHops : Nat
  fulfilled : Bool
  outcome? : Option Value
  deriving DecidableEq, Repr, Inhabited

/- @tracks M6 -> [C1, C2, C3, P9, P15, P16, P17, P18, P19, P29] -/
structure ExpSnapshot where
  ov : List (SymbolKey × (OverlayCell × Nat))
  deps : List (NodeId × DepEdgeMode)
  chanCursor : List (ChannelId × Nat)
  vis : Visibility
  admins : List PrincipalId
  scopeArtifacts : List (Digest × (Artifact × Nat))
  anchoredClosure : List (SymbolKey × (Digest × Nat))
  deriving DecidableEq, Repr, Inhabited

structure BoundaryLocalState where
  clock : Nat
  enrolledPrincipals : List PrincipalId
  enrollPolicy : EnrollmentPolicy
  pendingAuth : List (ReqId × PendingAuthChallenge)
  usedReqIds : List ReqId
  deriving DecidableEq, Repr, Inhabited

structure PrinLocalState where
  authBinding : List CredRule
  prinRecKey : PubKey
  prinNonce : Nat
  sessions : List (SessionId × Nat)
  heldLinks : List (DelegationId × LinkCore)
  deriving DecidableEq, Repr, Inhabited

structure AgentLocalState where
  agentPubKey : PubKey
  agentNonce : Nat
  agentFuel : Nat
  heldLinks : List (DelegationId × LinkCore)
  deriving DecidableEq, Repr, Inhabited

structure NodeLocalState where
  homeLog : LogId
  privScope : ScopeId
  expScope : ScopeId
  inbScope : ScopeId
  recoveryAnchors : List (PrincipalId × PubKey)
  recoveryEpoch : Nat
  deriving DecidableEq, Repr, Inhabited

structure ScopeLocalState where
  homeLog : LogId
  owner : NodeId
  role : ScopeRole
  initDefaultVis : Visibility
  initDefaultVisPub : Option Nat
  scopeEpoch : Nat
  vis : Visibility
  visPubEpoch : Option Nat
  visReaderEpoch : List (PrincipalId × Nat)
  admins : List PrincipalId
  aclGrants : List (PrincipalId × AclGrant)
  revEpoch : Nat
  linkSlices : List (DelegationId × ScopeLinkSlice)
  data : List (SymbolKey × (Value × Nat))
  ov : List (SymbolKey × (OverlayCell × Nat))
  deps : List (NodeId × DepEdgeMode)
  chanCursor : List (ChannelId × Nat)
  scopeArtifacts : List (Digest × (Artifact × Nat))
  anchoredClosure : List (SymbolKey × (Digest × Nat))
  expSnaps : List (Nat × ExpSnapshot)
  quota : InboundQuota
  allowReaderAsks : Bool
  readerAskMaxVis : Visibility
  inbox : List ((PrincipalId × InboundId) × InboundRecord)
  quorum : Nat
  requiredChecks : List CheckId
  proposals : List (PropId × PromoProposal)
  cascadeSteps : Nat
  watchQuota : Bound
  watchSubs : List (SubId × WatchSub)
  watchEvents : List (WatchId × WatchEvent)
  consumedWatchIds : List WatchId
  nextWatchSeq : Nat
  invFrames : List (InvId × InvCtx)
  boundaryReqs : List (ReqId × ScopeBoundaryReq)
  boundaryObs : List (ReqId × (Value × Nat))
  deriving DecidableEq, Repr, Inhabited

def mkExpSnapshot (sst : ScopeLocalState) : ExpSnapshot :=
  { ov := sst.ov
    deps := sst.deps
    chanCursor := sst.chanCursor
    vis := sst.vis
    admins := sst.admins
    scopeArtifacts := sst.scopeArtifacts
    anchoredClosure := sst.anchoredClosure }

def bumpScopeEpoch (sst : ScopeLocalState) : ScopeLocalState :=
  let eNew := sst.scopeEpoch + 1
  let ch' := if sst.role == .exp then mapSet ch0 eNew sst.chanCursor else sst.chanCursor
  let sst1 := { sst with scopeEpoch := eNew, chanCursor := ch' }
  if sst1.role == .exp then
    { sst1 with expSnaps := mapSet eNew (mkExpSnapshot sst1) sst1.expSnaps }
  else sst1

def mkInitialScopeState (homeLog : LogId) (owner : NodeId) (role : ScopeRole)
    (initVis : Visibility) (initVisPub : Option Nat) (admins : List PrincipalId)
    (initDeps : List (NodeId × DepEdgeMode)) : ScopeLocalState :=
  let base : ScopeLocalState :=
    { homeLog := homeLog
      owner := owner
      role := role
      initDefaultVis := initVis
      initDefaultVisPub := initVisPub
      scopeEpoch := 0
      vis := initVis
      visPubEpoch := initVisPub
      visReaderEpoch := []
      admins := dedup admins
      aclGrants := []
      revEpoch := 0
      linkSlices := []
      data := []
      ov := []
      deps := initDeps
      chanCursor := if role == .exp then [(ch0, 0)] else []
      scopeArtifacts := []
      anchoredClosure := []
      expSnaps := []
      quota := d0InboundQuota
      allowReaderAsks := true
      readerAskMaxVis := Visibility.publicAuth
      inbox := []
      quorum := 1
      requiredChecks := []
      proposals := []
      cascadeSteps := 8
      watchQuota := .finite 64
      watchSubs := []
      watchEvents := []
      consumedWatchIds := []
      nextWatchSeq := 0
      invFrames := []
      boundaryReqs := []
      boundaryObs := [] }
  if role == .exp then
    { base with expSnaps := [(0, mkExpSnapshot base)] }
  else base

structure StreamState where
  bnd : BoundaryLocalState
  prins : List (PrincipalId × PrinLocalState)
  agents : List (AgentId × AgentLocalState)
  nodes : List (NodeId × NodeLocalState)
  scopes : List (ScopeId × ScopeLocalState)
  deriving DecidableEq, Repr, Inhabited

/- @tracks M13 -> [C1, C3, P1, P2, P6, P8, P9, P13, P30] -/
structure Config where
  uDep : List PrimId
  kBnd : KeyId
  actorKeyPool : List KeyId
  extClaimMap : List ((IssuerId × SubjectId) × PubKey)
  extClaimFallbackBase : Nat
  authTTL : Nat
  sessTTL : Nat
  initPrincipals : List (PrincipalId × List CredRule × PubKey)
  initV0Admins : List PrincipalId
  initV0Anchors : List (PrincipalId × PubKey)
  v0NodeLog : LogId
  v0PrivScope : ScopeId
  v0PrivLog : LogId
  v0ExpScope : ScopeId
  v0ExpLog : LogId
  v0InbScope : ScopeId
  v0InbLog : LogId
  deriving DecidableEq, Repr, Inhabited

def Config.extClaimKey (cfg : Config) (iss : IssuerId) (sub : SubjectId) : PubKey :=
  match mapLookup (iss, sub) cfg.extClaimMap with
  | some pk => pk
  | none => ⟨⟨cfg.extClaimFallbackBase + iss.val * 10007 + sub.val + 1⟩⟩

def Config.valid (cfg : Config) : Bool :=
  let initPrinIds := cfg.initPrincipals.map (·.1)
  decide (uBoot ∈ cfg.uDep) &&
  decide (uPure ∈ cfg.uDep) &&
  (!decide (cfg.kBnd ∈ cfg.actorKeyPool)) &&
  decide (cfg.authTTL ≥ 1) &&
  decide (cfg.sessTTL ≥ 1) &&
  noDupList initPrinIds &&
  (!cfg.initV0Anchors.isEmpty) &&
  subsetOf cfg.initV0Admins initPrinIds &&
  (cfg.initV0Anchors.all fun (p, _) => decide (p ∈ initPrinIds)) &&
  isCustomStream cfg.v0NodeLog &&
  isCustomStream cfg.v0PrivLog &&
  isCustomStream cfg.v0ExpLog &&
  isCustomStream cfg.v0InbLog &&
  noDupList [cfg.v0PrivScope, cfg.v0ExpScope, cfg.v0InbScope]

/- @tracks M13 -> [C1, C3, P1, P2, P6, P8, P9, P13, P30] -/
inductive CommittedEvent where
  -- Boundary stream `bndLog`
  | evClockTick (stream : LogId) (tNew : Nat)
  | evBndEnroll (stream : LogId) (pNew : PrincipalId)
  | evBndSetEnrollPolicy (stream : LogId) (newPolicy : EnrollmentPolicy)
  | evAuthReq (stream : LogId) (ch : PendingAuthChallenge)
  | evAuthObsVerified (stream : LogId) (reqId : ReqId)
  | evAuthObsFailed (stream : LogId) (reqId : ReqId)
  | evAuthConsumed (stream : LogId) (reqId : ReqId)
  -- Principal streams `prinLog p`
  | evInitPrincipal (stream : LogId) (p : PrincipalId) (bind : List CredRule) (pkPrec : PubKey)
  | evIncPrinNonce (stream : LogId) (p : PrincipalId)
  | evUpdateAuthBinding (stream : LogId) (p : PrincipalId) (newRules : List CredRule)
  | evRecoverPrincipal (stream : LogId) (p : PrincipalId) (newRules : List CredRule) (newPkPrec : PubKey)
  | evSessionMinted (stream : LogId) (p : PrincipalId) (tok : SessionId) (expiresAt : Nat)
  -- Agent streams `agentLog a` (and link cores on `actorLog delegatee`)
  | evRegisterAgent (stream : LogId) (a : AgentId) (pkA : PubKey)
  | evIncAgentNonce (stream : LogId) (a : AgentId)
  | evAddAgentFuel (stream : LogId) (a : AgentId) (delta : Nat)
  | evSpendAgentFuel (stream : LogId) (a : AgentId) (cost : Nat)
  | evLinkCoreCreated (stream : LogId) (delegatee : ActorId) (core : LinkCore)
  | evLinkTriggerInc (stream : LogId) (delegatee : ActorId) (linkId : DelegationId)
  | evLinkGlobalRevoked (stream : LogId) (delegatee : ActorId) (linkId : DelegationId)
  -- Node streams `homeLog_V(v)`
  | evInitNode (stream : LogId) (v : NodeId) (nst : NodeLocalState)
  | evIncRecoveryEpoch (stream : LogId) (v : NodeId)
  | evRotateAnchors (stream : LogId) (v : NodeId) (newAnchors : List (PrincipalId × PubKey))
  -- Scope streams `homeLog_Σ(σ)`
  | evInitScope (stream : LogId) (σ : ScopeId) (sst : ScopeLocalState)
  | evRecoverScope (stream : LogId) (σ : ScopeId) (newAdmins : List PrincipalId) (resetVis : Bool)
  | evDataWrite (stream : LogId) (σ : ScopeId) (k : SymbolKey) (val : Value)
  | evStoreArtifact (stream : LogId) (σ : ScopeId) (d : Digest) (art : Artifact)
  | evSetOverlay (stream : LogId) (σ : ScopeId) (k : SymbolKey) (cell : OverlayCell)
      (art? : Option (Digest × Artifact))
  | evUnoverride (stream : LogId) (σ : ScopeId) (k : SymbolKey)
  | evPublishChannel (stream : LogId) (σ : ScopeId) (ch : ChannelId) (cursor : Nat)
  | evSetDeps (stream : LogId) (σ : ScopeId) (newDeps : List (NodeId × DepEdgeMode))
  | evManagePolicy (stream : LogId) (σ : ScopeId) (patch : PolicyPatch)
  | evScopeLinkSlice (stream : LogId) (σ : ScopeId) (linkId : DelegationId) (slice : ScopeLinkSlice)
  | evScopeLinkRevoke (stream : LogId) (σ : ScopeId) (linkId : DelegationId)
  | evInboundSubmitted (stream : LogId) (σ : ScopeId) (qSender : PrincipalId)
      (reqId : InboundId) (rec : InboundRecord)
  | evInboundClarified (stream : LogId) (σ : ScopeId) (qSender : PrincipalId)
      (reqId : InboundId) (newReqPrims : List PrimId) (newPayload : Value)
  | evInboundTriaged (stream : LogId) (σ : ScopeId) (qSender : PrincipalId)
      (reqId : InboundId) (entry : TriageEntry)
  | evProposePromo (stream : LogId) (σ : ScopeId) (propId : PropId) (prop : PromoProposal)
  | evRecordPromoCheck (stream : LogId) (σ : ScopeId) (propId : PropId) (chk : CheckId)
  | evApprovePromo (stream : LogId) (σ : ScopeId) (propId : PropId) (approver : PrincipalId)
  | evCommitPromo (stream : LogId) (σ : ScopeId) (propId : PropId)
      (bundle : List (SymbolKey × Digest))
      (aClos : List (Digest × Artifact))
      (kExt : List (SymbolKey × Digest))
  | evSubscribeWatch (stream : LogId) (σ : ScopeId) (sub : WatchSub)
  | evUnsubscribeWatch (stream : LogId) (σ : ScopeId) (subId : SubId)
  | evWatchEmitted (stream : LogId) (σ : ScopeId) (ev : WatchEvent)
  | evWatchConsumed (stream : LogId) (σ : ScopeId) (evId : WatchId)
  | evOpenFrame (stream : LogId) (σ : ScopeId) (ctx : InvCtx)
  | evFrameStep (stream : LogId) (σ : ScopeId) (invId : InvId)
      (newReadBuf : List (RegId × Value)) (newTaintedBy : List ScopeId)
  | evCloseFrame (stream : LogId) (σ : ScopeId) (invId : InvId)
  | evScopeBoundaryReq (stream : LogId) (σ : ScopeId) (req : ScopeBoundaryReq)
  | evScopeBoundaryObs (stream : LogId) (σ : ScopeId) (reqId : ReqId) (payload : Value)
  deriving DecidableEq, Repr, Inhabited

/- @tracks M13 -> [C1, C3, P1, P2, P6, P8, P9, P13, P30] -/
def eventStream : CommittedEvent → LogId
  | .evClockTick s _ => s
  | .evBndEnroll s _ => s
  | .evBndSetEnrollPolicy s _ => s
  | .evAuthReq s _ => s
  | .evAuthObsVerified s _ => s
  | .evAuthObsFailed s _ => s
  | .evAuthConsumed s _ => s
  | .evInitPrincipal s _ _ _ => s
  | .evIncPrinNonce s _ => s
  | .evUpdateAuthBinding s _ _ => s
  | .evRecoverPrincipal s _ _ _ => s
  | .evSessionMinted s _ _ _ => s
  | .evRegisterAgent s _ _ => s
  | .evIncAgentNonce s _ => s
  | .evAddAgentFuel s _ _ => s
  | .evSpendAgentFuel s _ _ => s
  | .evLinkCoreCreated s _ _ => s
  | .evLinkTriggerInc s _ _ => s
  | .evLinkGlobalRevoked s _ _ => s
  | .evInitNode s _ _ => s
  | .evIncRecoveryEpoch s _ => s
  | .evRotateAnchors s _ _ => s
  | .evInitScope s _ _ => s
  | .evRecoverScope s _ _ _ => s
  | .evDataWrite s _ _ _ => s
  | .evStoreArtifact s _ _ _ => s
  | .evSetOverlay s _ _ _ _ => s
  | .evUnoverride s _ _ => s
  | .evPublishChannel s _ _ _ => s
  | .evSetDeps s _ _ => s
  | .evManagePolicy s _ _ => s
  | .evScopeLinkSlice s _ _ _ => s
  | .evScopeLinkRevoke s _ _ => s
  | .evInboundSubmitted s _ _ _ _ => s
  | .evInboundClarified s _ _ _ _ _ => s
  | .evInboundTriaged s _ _ _ _ => s
  | .evProposePromo s _ _ _ => s
  | .evRecordPromoCheck s _ _ _ => s
  | .evApprovePromo s _ _ _ => s
  | .evCommitPromo s _ _ _ _ _ => s
  | .evSubscribeWatch s _ _ => s
  | .evUnsubscribeWatch s _ _ => s
  | .evWatchEmitted s _ _ => s
  | .evWatchConsumed s _ _ => s
  | .evOpenFrame s _ _ => s
  | .evFrameStep s _ _ _ _ => s
  | .evCloseFrame s _ _ => s
  | .evScopeBoundaryReq s _ _ => s
  | .evScopeBoundaryObs s _ _ _ => s

def projectStream (ℓ : LogId) (Λ : List (LogId × CommittedEvent)) : List CommittedEvent :=
  (Λ.filter (fun (ℓ', _) => ℓ' == ℓ)).map Prod.snd

def emptyStreamState : StreamState :=
  { bnd := { clock := 0, enrolledPrincipals := [], enrollPolicy := d0Enroll, pendingAuth := [], usedReqIds := [] }
    prins := []
    agents := []
    nodes := []
    scopes := [] }

/- @tracks M13 -> [C1, C3, P1, P2, P6, P8, P9, P13, P30] -/
def initLocal (cfg : Config) (ℓ : LogId) : StreamState :=
  let bnd : BoundaryLocalState :=
    if ℓ == bndLog then
      { clock := 0
        enrolledPrincipals := dedup (cfg.initPrincipals.map (·.1))
        enrollPolicy := d0Enroll
        pendingAuth := []
        usedReqIds := [] }
    else
      { clock := 0, enrolledPrincipals := [], enrollPolicy := d0Enroll, pendingAuth := [], usedReqIds := [] }
  let prins : List (PrincipalId × PrinLocalState) :=
    cfg.initPrincipals.foldr (fun (p, bind, pkRec) acc =>
      if prinLog p == ℓ then
        mapSet p { authBinding := dedup bind, prinRecKey := pkRec, prinNonce := 0, sessions := [], heldLinks := [] } acc
      else acc) []
  let nodes : List (NodeId × NodeLocalState) :=
    if cfg.v0NodeLog == ℓ then
      [(v0, { homeLog := cfg.v0NodeLog
              privScope := cfg.v0PrivScope
              expScope := cfg.v0ExpScope
              inbScope := cfg.v0InbScope
              recoveryAnchors := cfg.initV0Anchors
              recoveryEpoch := 0 })]
    else []
  let s0 : List (ScopeId × ScopeLocalState) := []
  let s1 :=
    if cfg.v0PrivLog == ℓ then
      mapSet cfg.v0PrivScope
        (mkInitialScopeState cfg.v0PrivLog v0 .priv d0VisPriv none cfg.initV0Admins []) s0
    else s0
  let s2 :=
    if cfg.v0ExpLog == ℓ then
      mapSet cfg.v0ExpScope
        (mkInitialScopeState cfg.v0ExpLog v0 .exp Visibility.publicAuth (some 0) cfg.initV0Admins []) s1
    else s1
  let scopes :=
    if cfg.v0InbLog == ℓ then
      mapSet cfg.v0InbScope
        (mkInitialScopeState cfg.v0InbLog v0 .inb d0VisInb none cfg.initV0Admins []) s2
    else s2
  { bnd := bnd, prins := prins, agents := [], nodes := nodes, scopes := scopes }

def prevVisWatermarkForReader (sst : ScopeLocalState) (p : PrincipalId) : Nat :=
  if p ∈ sst.admins then 0
  else
    let c1 := match sst.vis.extraReaders, sst.visPubEpoch with
      | .allPrin, some ep => [ep]
      | _, _ => []
    let c2 := match mapLookup p sst.visReaderEpoch with
      | some ep => [ep]
      | none => []
    match c1 ++ c2 with
    | [] => sst.scopeEpoch + 1
    | x :: xs => xs.foldl Nat.min x

def applyPolicyPatch (sst : ScopeLocalState) (patch : PolicyPatch) : ScopeLocalState :=
  let eNew := sst.scopeEpoch + 1
  let updated : ScopeLocalState :=
    match patch with
    | .setAdmins newAdmins =>
      let removed := sst.admins.any (fun p => !decide (p ∈ newAdmins))
      { sst with
        admins := dedup newAdmins
        revEpoch := if removed then sst.revEpoch + 1 else sst.revEpoch }
    | .setVis newVisRaw histMode =>
      let newVis := newVisRaw.norm
      let wStamp := match histMode with
        | .forwardFromGrantEpoch => eNew
        | .historicalFrom e0 => e0
      match newVis.extraReaders with
      | .allPrin =>
        let newPubEp :=
          match sst.vis.extraReaders, sst.visPubEpoch with
          | .allPrin, some ep => some ep
          | _, _ => some wStamp
        let prevReaders :=
          match sst.vis.extraReaders with
          | .finSet ps => dedup (sst.admins ++ ps)
          | .allPrin => mapDom sst.visReaderEpoch
        let preservedMap :=
          prevReaders.foldr (fun p acc =>
            if visAllows sst.vis sst.admins [] p then
              mapSet p (prevVisWatermarkForReader sst p) acc
            else acc) []
        { sst with vis := newVis, visPubEpoch := newPubEp, visReaderEpoch := preservedMap }
      | .finSet newPs =>
        let narrowed :=
          (sst.vis.extraReaders == .allPrin) ||
          (match sst.vis.extraReaders with
           | .finSet oldPs => oldPs.any (fun p => !decide (p ∈ newPs))
           | .allPrin => true)
        let newReaderMap :=
          (dedup newPs).foldr (fun p acc =>
            let ep :=
              if visAllows sst.vis sst.admins [] p then
                prevVisWatermarkForReader sst p
              else wStamp
            mapSet p ep acc) []
        { sst with
          vis := newVis
          visPubEpoch := none
          visReaderEpoch := newReaderMap
          revEpoch := if narrowed then sst.revEpoch + 1 else sst.revEpoch }
    | .addAclGrant grantee mask histMode leaseExpiry =>
      let g : AclGrant :=
        { grantee := grantee
          mask := mask
          grantEpoch := eNew
          historyMode := histMode
          leaseExpiry := leaseExpiry
          revoked := false }
      { sst with aclGrants := mapSet grantee g sst.aclGrants }
    | .revokeAclGrant grantee =>
      match mapLookup grantee sst.aclGrants with
      | some g =>
        { sst with
          aclGrants := mapSet grantee { g with revoked := true } sst.aclGrants
          revEpoch := sst.revEpoch + 1 }
      | none => { sst with revEpoch := sst.revEpoch + 1 }
    | .setQuota newQuota => { sst with quota := newQuota }
    | .setAllowReaderAsks allow maxVis =>
      { sst with allowReaderAsks := allow, readerAskMaxVis := maxVis.norm }
    | .setWatchQuota newWQ => { sst with watchQuota := newWQ }
    | .setQuorum newQ => { sst with quorum := newQ }
    | .setRequiredChecks newChks => { sst with requiredChecks := dedup newChks }
    | .setCascadeSteps newCS => { sst with cascadeSteps := newCS }
    | .setEnrollPolicy _ => sst
  bumpScopeEpoch updated

/- @tracks M13 -> [C1, C3, P1, P2, P6, P8, P9, P13, P30] -/
def applyLocal (_cfg : Config) (ℓ : LogId) (st : StreamState) (ev : CommittedEvent) : StreamState :=
  if eventStream ev != ℓ then st
  else
    match ev with
    | .evClockTick _ tNew =>
      let livePending := st.bnd.pendingAuth.filter fun (_, c) =>
        (c.status != .consumed) && decide (tNew < c.expiresAt)
      { st with bnd := { st.bnd with clock := tNew, pendingAuth := livePending } }
    | .evBndEnroll _ pNew =>
      { st with bnd := { st.bnd with enrolledPrincipals := setInsert pNew st.bnd.enrolledPrincipals } }
    | .evBndSetEnrollPolicy _ pol =>
      { st with bnd := { st.bnd with enrollPolicy := pol } }
    | .evAuthReq _ ch =>
      let cleaned := st.bnd.pendingAuth.filter fun (_, c) =>
        (c.status != .consumed) && decide (st.bnd.clock < c.expiresAt)
      { st with bnd :=
        { st.bnd with
          pendingAuth := mapSet ch.reqId ch cleaned
          usedReqIds := setInsert ch.reqId st.bnd.usedReqIds } }
    | .evAuthObsVerified _ reqId =>
      match mapLookup reqId st.bnd.pendingAuth with
      | some ch =>
        { st with bnd := { st.bnd with pendingAuth := mapSet reqId { ch with status := .verified } st.bnd.pendingAuth } }
      | none => st
    | .evAuthObsFailed _ reqId =>
      { st with bnd := { st.bnd with pendingAuth := mapErase reqId st.bnd.pendingAuth } }
    | .evAuthConsumed _ reqId =>
      match mapLookup reqId st.bnd.pendingAuth with
      | some ch =>
        { st with bnd := { st.bnd with pendingAuth := mapSet reqId { ch with status := .consumed } st.bnd.pendingAuth } }
      | none => st
    | .evInitPrincipal _ p bind pkPrec =>
      let pst : PrinLocalState :=
        { authBinding := dedup bind, prinRecKey := pkPrec, prinNonce := 0, sessions := [], heldLinks := [] }
      { st with prins := mapSet p pst st.prins }
    | .evIncPrinNonce _ p =>
      match mapLookup p st.prins with
      | some pst => { st with prins := mapSet p { pst with prinNonce := pst.prinNonce + 1 } st.prins }
      | none => st
    | .evUpdateAuthBinding _ p newRules =>
      match mapLookup p st.prins with
      | some pst => { st with prins := mapSet p { pst with authBinding := dedup newRules } st.prins }
      | none => st
    | .evRecoverPrincipal _ p newRules newPkPrec =>
      match mapLookup p st.prins with
      | some pst =>
        { st with prins := mapSet p { pst with authBinding := dedup newRules, prinRecKey := newPkPrec } st.prins }
      | none => st
    | .evSessionMinted _ p tok expAt =>
      match mapLookup p st.prins with
      | some pst =>
        { st with prins := mapSet p { pst with sessions := mapSet tok expAt pst.sessions } st.prins }
      | none => st
    | .evRegisterAgent _ a pkA =>
      let ast : AgentLocalState :=
        { agentPubKey := pkA, agentNonce := 0, agentFuel := 0, heldLinks := [] }
      { st with agents := mapSet a ast st.agents }
    | .evIncAgentNonce _ a =>
      match mapLookup a st.agents with
      | some ast => { st with agents := mapSet a { ast with agentNonce := ast.agentNonce + 1 } st.agents }
      | none => st
    | .evAddAgentFuel _ a delta =>
      match mapLookup a st.agents with
      | some ast => { st with agents := mapSet a { ast with agentFuel := ast.agentFuel + delta } st.agents }
      | none => st
    | .evSpendAgentFuel _ a cost =>
      match mapLookup a st.agents with
      | some ast => { st with agents := mapSet a { ast with agentFuel := ast.agentFuel - cost } st.agents }
      | none => st
    | .evLinkCoreCreated _ delegatee core =>
      match delegatee with
      | .agent a =>
        match mapLookup a st.agents with
        | some ast =>
          { st with agents := mapSet a { ast with heldLinks := mapSet core.id core ast.heldLinks } st.agents }
        | none => st
      | .root p =>
        match mapLookup p st.prins with
        | some pst =>
          { st with prins := mapSet p { pst with heldLinks := mapSet core.id core pst.heldLinks } st.prins }
        | none => st
    | .evLinkTriggerInc _ delegatee linkId =>
      match delegatee with
      | .agent a =>
        match mapLookup a st.agents with
        | some ast =>
          match mapLookup linkId ast.heldLinks with
          | some lc =>
            let lc' := { lc with triggersUsed := lc.triggersUsed + 1 }
            { st with agents := mapSet a { ast with heldLinks := mapSet linkId lc' ast.heldLinks } st.agents }
          | none => st
        | none => st
      | .root p =>
        match mapLookup p st.prins with
        | some pst =>
          match mapLookup linkId pst.heldLinks with
          | some lc =>
            let lc' := { lc with triggersUsed := lc.triggersUsed + 1 }
            { st with prins := mapSet p { pst with heldLinks := mapSet linkId lc' pst.heldLinks } st.prins }
          | none => st
        | none => st
    | .evLinkGlobalRevoked _ delegatee linkId =>
      match delegatee with
      | .agent a =>
        match mapLookup a st.agents with
        | some ast =>
          match mapLookup linkId ast.heldLinks with
          | some lc =>
            let lc' := { lc with globalRevoked := true }
            { st with agents := mapSet a { ast with heldLinks := mapSet linkId lc' ast.heldLinks } st.agents }
          | none => st
        | none => st
      | .root p =>
        match mapLookup p st.prins with
        | some pst =>
          match mapLookup linkId pst.heldLinks with
          | some lc =>
            let lc' := { lc with globalRevoked := true }
            { st with prins := mapSet p { pst with heldLinks := mapSet linkId lc' pst.heldLinks } st.prins }
          | none => st
        | none => st
    | .evInitNode _ v nst =>
      { st with nodes := mapSet v nst st.nodes }
    | .evIncRecoveryEpoch _ v =>
      match mapLookup v st.nodes with
      | some nst =>
        { st with nodes := mapSet v { nst with recoveryEpoch := nst.recoveryEpoch + 1 } st.nodes }
      | none => st
    | .evRotateAnchors _ v newAnchors =>
      match mapLookup v st.nodes with
      | some nst =>
        { st with nodes := mapSet v { nst with recoveryAnchors := newAnchors } st.nodes }
      | none => st
    | .evInitScope _ σ sst =>
      { st with scopes := mapSet σ sst st.scopes }
    | .evRecoverScope _ σ newAdmins resetVis =>
      match mapLookup σ st.scopes with
      | some sst =>
        let sst1 :=
          if resetVis then
            { sst with
              admins := dedup newAdmins
              vis := sst.initDefaultVis
              visPubEpoch := sst.initDefaultVisPub
              visReaderEpoch := [] }
          else
            { sst with admins := dedup newAdmins }
        { st with scopes := mapSet σ (bumpScopeEpoch sst1) st.scopes }
      | none => st
    | .evDataWrite _ σ k val =>
      match mapLookup σ st.scopes with
      | some sst =>
        let eNew := sst.scopeEpoch + 1
        let sst1 := bumpScopeEpoch { sst with data := mapSet k (val, eNew) sst.data }
        { st with scopes := mapSet σ sst1 st.scopes }
      | none => st
    | .evStoreArtifact _ σ d art =>
      match mapLookup σ st.scopes with
      | some sst =>
        let eNew := sst.scopeEpoch + 1
        let sst1 := bumpScopeEpoch { sst with scopeArtifacts := mapSet d (art, eNew) sst.scopeArtifacts }
        { st with scopes := mapSet σ sst1 st.scopes }
      | none => st
    | .evSetOverlay _ σ k cell art? =>
      match mapLookup σ st.scopes with
      | some sst =>
        let eNew := sst.scopeEpoch + 1
        let arts' :=
          match art? with
          | some (d, art) => mapSet d (art, eNew) sst.scopeArtifacts
          | none => sst.scopeArtifacts
        let sst1 := bumpScopeEpoch { sst with ov := mapSet k (cell, eNew) sst.ov, scopeArtifacts := arts' }
        { st with scopes := mapSet σ sst1 st.scopes }
      | none => st
    | .evUnoverride _ σ k =>
      match mapLookup σ st.scopes with
      | some sst =>
        let eNew := sst.scopeEpoch + 1
        let sst1 := bumpScopeEpoch { sst with ov := mapSet k (.inherit, eNew) sst.ov }
        { st with scopes := mapSet σ sst1 st.scopes }
      | none => st
    | .evPublishChannel _ σ ch cursor =>
      match mapLookup σ st.scopes with
      | some sst =>
        let sst1 := bumpScopeEpoch { sst with chanCursor := mapSet ch cursor sst.chanCursor }
        { st with scopes := mapSet σ sst1 st.scopes }
      | none => st
    | .evSetDeps _ σ newDeps =>
      match mapLookup σ st.scopes with
      | some sst =>
        let sst1 := bumpScopeEpoch { sst with deps := newDeps }
        { st with scopes := mapSet σ sst1 st.scopes }
      | none => st
    | .evManagePolicy _ σ patch =>
      match mapLookup σ st.scopes with
      | some sst =>
        { st with scopes := mapSet σ (applyPolicyPatch sst patch) st.scopes }
      | none => st
    | .evScopeLinkSlice _ σ linkId slice =>
      match mapLookup σ st.scopes with
      | some sst =>
        { st with scopes := mapSet σ { sst with linkSlices := mapSet linkId slice sst.linkSlices } st.scopes }
      | none => st
    | .evScopeLinkRevoke _ σ linkId =>
      match mapLookup σ st.scopes with
      | some sst =>
        let slices' :=
          match mapLookup linkId sst.linkSlices with
          | some sl => mapSet linkId { sl with revokedOnScope := true } sst.linkSlices
          | none =>
            mapSet linkId
              { mask := CapMask.bot
                grantEpoch := sst.scopeEpoch + 1
                historyMode := .forwardFromGrantEpoch
                revokedOnScope := true }
              sst.linkSlices
        { st with scopes := mapSet σ { sst with linkSlices := slices', revEpoch := sst.revEpoch + 1 } st.scopes }
      | none => st
    | .evInboundSubmitted _ σ qSender reqId rec =>
      match mapLookup σ st.scopes with
      | some sst =>
        let sst1 := bumpScopeEpoch { sst with inbox := mapSet (qSender, reqId) rec sst.inbox }
        { st with scopes := mapSet σ sst1 st.scopes }
      | none => st
    | .evInboundClarified _ σ qSender reqId newReqPrims newPayload =>
      match mapLookup σ st.scopes with
      | some sst =>
        match mapLookup (qSender, reqId) sst.inbox with
        | some rec =>
          let rec' := { rec with reqPrims := dedup newReqPrims, payload := newPayload }
          { st with scopes := mapSet σ (bumpScopeEpoch { sst with inbox := mapSet (qSender, reqId) rec' sst.inbox }) st.scopes }
        | none => st
      | none => st
    | .evInboundTriaged _ σ qSender reqId entry =>
      match mapLookup σ st.scopes with
      | some sst =>
        match mapLookup (qSender, reqId) sst.inbox with
        | some rec =>
          let rec' :=
            { rec with
              isOpen := if entry.closedAsk then false else rec.isOpen
              replies := rec.replies ++ [entry] }
          { st with scopes := mapSet σ (bumpScopeEpoch { sst with inbox := mapSet (qSender, reqId) rec' sst.inbox }) st.scopes }
        | none => st
      | none => st
    | .evProposePromo _ σ propId prop =>
      match mapLookup σ st.scopes with
      | some sst =>
        { st with scopes := mapSet σ { sst with proposals := mapSet propId prop sst.proposals } st.scopes }
      | none => st
    | .evRecordPromoCheck _ σ propId chk =>
      match mapLookup σ st.scopes with
      | some sst =>
        match mapLookup propId sst.proposals with
        | some prop =>
          let prop' := { prop with passedChecks := setInsert chk prop.passedChecks }
          { st with scopes := mapSet σ { sst with proposals := mapSet propId prop' sst.proposals } st.scopes }
        | none => st
      | none => st
    | .evApprovePromo _ σ propId approver =>
      match mapLookup σ st.scopes with
      | some sst =>
        match mapLookup propId sst.proposals with
        | some prop =>
          let prop' := { prop with approvals := setInsert approver prop.approvals }
          { st with scopes := mapSet σ { sst with proposals := mapSet propId prop' sst.proposals } st.scopes }
        | none => st
      | none => st
    | .evCommitPromo _ σ propId bundle aClos kExt =>
      match mapLookup σ st.scopes with
      | some sst =>
        let ePromo := sst.scopeEpoch + 1
        let props' :=
          match mapLookup propId sst.proposals with
          | some prop => mapSet propId { prop with committed := true } sst.proposals
          | none => sst.proposals
        let arts' := aClos.foldr (fun (d, art) acc => mapSet d (art, ePromo) acc) sst.scopeArtifacts
        let ov' := bundle.foldr (fun (k, d) acc => mapSet k (.localValue d, ePromo) acc) sst.ov
        let anc' := kExt.foldr (fun (k, d) acc => mapSet k (d, ePromo) acc) sst.anchoredClosure
        let sst1 := bumpScopeEpoch
          { sst with
            proposals := props'
            scopeArtifacts := arts'
            ov := ov'
            anchoredClosure := anc' }
        { st with scopes := mapSet σ sst1 st.scopes }
      | none => st
    | .evSubscribeWatch _ σ sub =>
      match mapLookup σ st.scopes with
      | some sst =>
        { st with scopes := mapSet σ { sst with watchSubs := mapSet sub.subId sub sst.watchSubs } st.scopes }
      | none => st
    | .evUnsubscribeWatch _ σ subId =>
      match mapLookup σ st.scopes with
      | some sst =>
        { st with scopes := mapSet σ { sst with watchSubs := mapErase subId sst.watchSubs } st.scopes }
      | none => st
    | .evWatchEmitted _ σ wev =>
      match mapLookup σ st.scopes with
      | some sst =>
        let wev' :=
          if decide (wev.evId ∈ sst.consumedWatchIds) then { wev with consumed := true }
          else wev
        let sst1 :=
          { sst with
            watchEvents := mapSet wev'.evId wev' sst.watchEvents
            nextWatchSeq := sst.nextWatchSeq + 1 }
        { st with scopes := mapSet σ sst1 st.scopes }
      | none => st
    | .evWatchConsumed _ σ evId =>
      match mapLookup σ st.scopes with
      | some sst =>
        let evs' :=
          match mapLookup evId sst.watchEvents with
          | some wev => mapSet evId { wev with consumed := true } sst.watchEvents
          | none => sst.watchEvents
        let sst1 :=
          { sst with
            watchEvents := evs'
            consumedWatchIds := setInsert evId sst.consumedWatchIds }
        { st with scopes := mapSet σ sst1 st.scopes }
      | none => st
    | .evOpenFrame _ σ ctx =>
      match mapLookup σ st.scopes with
      | some sst =>
        { st with scopes := mapSet σ { sst with invFrames := mapSet ctx.invId ctx sst.invFrames } st.scopes }
      | none => st
    | .evFrameStep _ σ invId newReadBuf newTaintedBy =>
      match mapLookup σ st.scopes with
      | some sst =>
        match mapLookup invId sst.invFrames with
        | some ctx =>
          let ctx' :=
            { ctx with
              frameFuel := ctx.frameFuel - 1
              readBuf := newReadBuf
              taintedBy := newTaintedBy }
          { st with scopes := mapSet σ { sst with invFrames := mapSet invId ctx' sst.invFrames } st.scopes }
        | none => st
      | none => st
    | .evCloseFrame _ σ invId =>
      match mapLookup σ st.scopes with
      | some sst =>
        { st with scopes := mapSet σ { sst with invFrames := mapErase invId sst.invFrames } st.scopes }
      | none => st
    | .evScopeBoundaryReq _ σ req =>
      match mapLookup σ st.scopes with
      | some sst =>
        { st with scopes := mapSet σ { sst with boundaryReqs := mapSet req.reqId req sst.boundaryReqs } st.scopes }
      | none => st
    | .evScopeBoundaryObs _ σ reqId payload =>
      match mapLookup σ st.scopes with
      | some sst =>
        match mapLookup reqId sst.boundaryReqs with
        | some req =>
          let req' := { req with fulfilled := true, outcome? := some payload }
          let eNew := sst.scopeEpoch + 1
          let sst1 := bumpScopeEpoch
            { sst with
              boundaryReqs := mapSet reqId req' sst.boundaryReqs
              boundaryObs := mapSet reqId (payload, eNew) sst.boundaryObs }
          { st with scopes := mapSet σ sst1 st.scopes }
        | none => st
      | none => st

/- @tracks M13 -> [C1, C3, P1, P2, P6, P8, P9, P13, P30] -/
def foldLocal (cfg : Config) (ℓ : LogId) (streamEvs : List CommittedEvent) : StreamState :=
  streamEvs.foldl (applyLocal cfg ℓ) (initLocal cfg ℓ)

/-! ### Canonical Sorted Stream Map (`MatState`) & `materialize` -/

def streamSortedInsert (k : LogId) (v : StreamState) :
    List (LogId × StreamState) → List (LogId × StreamState)
  | [] => [(k, v)]
  | (k', v') :: rest =>
    if LogId.lt k k' then (k, v) :: (k', v') :: rest
    else (k', v') :: streamSortedInsert k v rest

def streamMapSet (k : LogId) (v : StreamState)
    (m : List (LogId × StreamState)) : List (LogId × StreamState) :=
  streamSortedInsert k v (mapErase k m)

/- @tracks M13 -> [C1, C3, P1, P2, P6, P8, P9, P13, P30] -/
structure MatState where
  streams : List (LogId × StreamState)
  deriving DecidableEq, Repr, Inhabited

def localAt (cfg : Config) (M : MatState) (ℓ : LogId) : StreamState :=
  match mapLookup ℓ M.streams with
  | some st => st
  | none => initLocal cfg ℓ

def genesisStreams (cfg : Config) : List LogId :=
  dedup ([bndLog, cfg.v0NodeLog, cfg.v0PrivLog, cfg.v0ExpLog, cfg.v0InbLog] ++
         cfg.initPrincipals.map (fun (p, _, _) => prinLog p))

def initMat (cfg : Config) : MatState :=
  let s0 := (genesisStreams cfg).foldl
    (fun acc ℓ => streamMapSet ℓ (initLocal cfg ℓ) acc) []
  { streams := s0 }

def applyGlobal (cfg : Config) (M : MatState) (entry : LogId × CommittedEvent) : MatState :=
  let (ℓ, ev) := entry
  let cur := localAt cfg M ℓ
  let next := applyLocal cfg ℓ cur ev
  { streams := streamMapSet ℓ next M.streams }

/- @tracks M13 -> [C1, C3, P1, P2, P6, P8, P9, P13, P30] -/
def materialize (cfg : Config) (Λ : List (LogId × CommittedEvent)) : MatState :=
  Λ.foldl (applyGlobal cfg) (initMat cfg)

/-! ### Materialized State Accessors & `E_fuel` (`M11`) -/

def MatState.bnd (cfg : Config) (M : MatState) : BoundaryLocalState :=
  (localAt cfg M bndLog).bnd

def MatState.clock (cfg : Config) (M : MatState) : Nat :=
  (M.bnd cfg).clock

def MatState.activePrincipals (cfg : Config) (M : MatState) : List PrincipalId :=
  (M.bnd cfg).enrolledPrincipals

def MatState.prinState (cfg : Config) (M : MatState) (p : PrincipalId) : Option PrinLocalState :=
  mapLookup p (localAt cfg M (prinLog p)).prins

def MatState.agentState (cfg : Config) (M : MatState) (a : AgentId) : Option AgentLocalState :=
  mapLookup a (localAt cfg M (agentLog a)).agents

def MatState.allNodes (M : MatState) : List (NodeId × NodeLocalState) :=
  M.streams.flatMap (fun (_, st) => st.nodes)

def MatState.activeNodes (M : MatState) : List NodeId :=
  dedup (M.allNodes.map Prod.fst)

def MatState.nodeState (M : MatState) (v : NodeId) : Option NodeLocalState :=
  let rec go : List (LogId × StreamState) → Option NodeLocalState
    | [] => none
    | (ℓ, st) :: rest =>
      match mapLookup v st.nodes with
      | some nst => if ℓ == nst.homeLog then some nst else go rest
      | none => go rest
  go M.streams

def MatState.allScopes (M : MatState) : List (ScopeId × ScopeLocalState) :=
  M.streams.flatMap (fun (_, st) => st.scopes)

def MatState.activeScopes (M : MatState) : List ScopeId :=
  dedup (M.allScopes.map Prod.fst)

def MatState.scopeState (M : MatState) (σ : ScopeId) : Option ScopeLocalState :=
  let rec go : List (LogId × StreamState) → Option ScopeLocalState
    | [] => none
    | (ℓ, st) :: rest =>
      match mapLookup σ st.scopes with
      | some sst => if ℓ == sst.homeLog then some sst else go rest
      | none => go rest
  go M.streams

def MatState.nodeScopes (M : MatState) (v : NodeId) : List ScopeId :=
  match M.nodeState v with
  | some nst => [nst.privScope, nst.expScope, nst.inbScope]
  | none => []

def MatState.findLinkCore (M : MatState) (id : DelegationId) : Option LinkCore :=
  let rec go : List (LogId × StreamState) → Option LinkCore
    | [] => none
    | (_, st) :: rest =>
      match st.agents.findSome? (fun (_, ast) => mapLookup id ast.heldLinks) with
      | some lc => some lc
      | none =>
        match st.prins.findSome? (fun (_, pst) => mapLookup id pst.heldLinks) with
        | some lc => some lc
        | none => go rest
  go M.streams

def MatState.findOpenFrame (M : MatState) (invId : InvId) : Option (LogId × ScopeId × InvCtx) :=
  let rec go : List (LogId × StreamState) → Option (LogId × ScopeId × InvCtx)
    | [] => none
    | (ℓ, st) :: rest =>
      match st.scopes.findSome? (fun (σ, sst) =>
        match mapLookup invId sst.invFrames with
        | some ctx => if ℓ == sst.homeLog then some (σ, ctx) else none
        | none => none) with
      | some (σ, ctx) => some (ℓ, σ, ctx)
      | none => go rest
  go M.streams

def MatState.findWatchEvent (M : MatState) (evId : WatchId) : Option (LogId × ScopeId × WatchEvent) :=
  match M.scopeState evId.srcScope with
  | some sst =>
    match mapLookup evId sst.watchEvents with
    | some wev => some (sst.homeLog, evId.srcScope, wev)
    | none => none
  | none => none

def MatState.findScopeBoundaryReq (M : MatState) (reqId : ReqId) :
    Option (LogId × ScopeId × ScopeBoundaryReq) :=
  let rec go : List (LogId × StreamState) → Option (LogId × ScopeId × ScopeBoundaryReq)
    | [] => none
    | (ℓ, st) :: rest =>
      match st.scopes.findSome? (fun (σ, sst) =>
        match mapLookup reqId sst.boundaryReqs with
        | some req => if ℓ == sst.homeLog then some (σ, req) else none
        | none => none) with
      | some (σ, req) => some (ℓ, σ, req)
      | none => go rest
  go M.streams

def MatState.reqIdUsed (cfg : Config) (M : MatState) (reqId : ReqId) : Bool :=
  decide (reqId ∈ (M.bnd cfg).usedReqIds) ||
  (mapLookup reqId (M.bnd cfg).pendingAuth).isSome ||
  (M.findScopeBoundaryReq reqId).isSome

def sumAgentsFuel : List (AgentId × AgentLocalState) → Nat
  | [] => 0
  | (_, ast) :: rest => ast.agentFuel + sumAgentsFuel rest

def sumFramesFuel : List (InvId × InvCtx) → Nat
  | [] => 0
  | (_, ctx) :: rest => ctx.frameFuel + sumFramesFuel rest

def sumScopesFrameFuel : List (ScopeId × ScopeLocalState) → Nat
  | [] => 0
  | (_, sst) :: rest => sumFramesFuel sst.invFrames + sumScopesFrameFuel rest

def streamFuel (st : StreamState) : Nat :=
  sumAgentsFuel st.agents + sumScopesFrameFuel st.scopes

def sumStreamsFuel : List (LogId × StreamState) → Nat
  | [] => 0
  | (_, st) :: rest => streamFuel st + sumStreamsFuel rest

/- @tracks M11 -> [C2, C3, P20, P27, P28] -/
def eFuel (M : MatState) : Nat :=
  sumStreamsFuel M.streams

/- @tracks M13 -> [C1, C3, P1, P2, P6, P8, P9, P13, P30] -/
structure State where
  cfg : Config
  log : List (LogId × CommittedEvent)
  mat : MatState
  deriving DecidableEq, Repr, Inhabited

def initState (cfg : Config) : State :=
  { cfg := cfg, log := [], mat := initMat cfg }

def commitEvents (s : State) (evs : List CommittedEvent) : State :=
  let tagged := evs.map (fun e => (eventStream e, e))
  { cfg := s.cfg
    log := s.log ++ tagged
    mat := tagged.foldl (applyGlobal s.cfg) s.mat }

/- @tracks M13 -> [C1, C3, P1, P2, P6, P8, P9, P13, P30] -/
def WF (s : State) : Prop :=
  s.cfg.valid = true ∧
  s.mat = materialize s.cfg s.log ∧
  (∀ p ∈ s.log, p.1 = eventStream p.2) ∧
  v0 ∈ s.mat.activeNodes ∧
  (∀ v ∈ s.mat.activeNodes,
    ∃ nst, s.mat.nodeState v = some nst ∧
      nst.recoveryAnchors ≠ [] ∧
      mapLookup nst.homeLog s.mat.streams ≠ none ∧
      (∃ sPriv, s.mat.scopeState nst.privScope = some sPriv ∧ sPriv.owner = v ∧ sPriv.role = .priv) ∧
      (∃ sExp, s.mat.scopeState nst.expScope = some sExp ∧ sExp.owner = v ∧ sExp.role = .exp) ∧
      (∃ sInb, s.mat.scopeState nst.inbScope = some sInb ∧ sInb.owner = v ∧ sInb.role = .inb))

/-! ## `M8` & `M6` · `RootAuth`, `EvalChain`, `CheckScopeRead`, & Cycle-Cutting `resolve` -/

def allDeclassTargetsForScope (cfg : Config) (M : MatState) (σ : ScopeId) :
    List (ScopeId × DeclassTarget) :=
  let toScopes := M.activeScopes.map (fun σDst => (σ, DeclassTarget.toScope σDst))
  let toInboxes := M.activeNodes.map (fun vDst => (σ, DeclassTarget.toInbox vDst))
  let toIO := cfg.uDep.map (fun u => (σ, DeclassTarget.toExtIO u))
  dedup (toScopes ++ toInboxes ++ toIO)

/-- Capabilities bounded strictly to a single scope `σ` (and its owner node's inbox when `role == .inb`),
    preventing any ACL grant on `σ` from forging authority over an unrelated scope `σ' ≠ σ`. -/
def scopeMaxAuthority (cfg : Config) (M : MatState) (σ : ScopeId) (sst : ScopeLocalState) : CapMask :=
  { readScopes := [σ]
    writeScopes := [σ]
    emitAskCaps := if sst.role == .inb then [(sst.owner, Visibility.publicAuth)] else []
    extIOPrims := cfg.uDep
    declassifyEdges := allDeclassTargetsForScope cfg M σ
    delegateScopes := [σ]
    managePolicyScopes := [σ]
    triageNodes := if sst.role == .inb then [sst.owner] else [] }

def checkRootScopeReadWatermark (cfg : Config) (M : MatState) (p : PrincipalId) (σ : ScopeId) :
    Option Nat :=
  match M.scopeState σ with
  | none => none
  | some sst =>
    if p ∈ sst.admins then some 0
    else
      let clk := M.clock cfg
      let grantWms : List Nat :=
        match mapLookup p sst.aclGrants with
        | some g =>
          if (!g.revoked) && withinBound (clk + 1) g.leaseExpiry && decide (σ ∈ g.mask.readScopes) then
            [grantWatermark g]
          else []
        | none => []
      let visWms : List Nat :=
        if visAllows sst.vis sst.admins [] p then
          let cPub := match sst.vis.extraReaders, sst.visPubEpoch with
            | .allPrin, some ep => [ep]
            | _, _ => []
          let cRdr := match mapLookup p sst.visReaderEpoch with
            | some ep => [ep]
            | none => []
          let cands := cPub ++ cRdr
          if cands.isEmpty then [sst.scopeEpoch + 1] else cands
        else []
      match grantWms ++ visWms with
      | [] => none
      | w :: ws => some (ws.foldl Nat.min w)

def principalReaderAskCaps (cfg : Config) (M : MatState) (p : PrincipalId) :
    List (NodeId × Visibility) :=
  if !(p ∈ M.activePrincipals cfg) then []
  else
    M.activeNodes.foldr (fun v acc =>
      match M.nodeState v with
      | none => acc
      | some nst =>
        match M.scopeState nst.inbScope with
        | none => acc
        | some sstInb =>
          if p ∈ sstInb.admins then
            mapSet v Visibility.publicAuth acc
          else if sstInb.allowReaderAsks && (checkRootScopeReadWatermark cfg M p nst.expScope).isSome then
            mapSet v sstInb.readerAskMaxVis acc
          else acc) []

/- @tracks M16 -> [C2, C3, P1, P2, P3, P4, P5, P9, P10, P11, P15, P16, P17, P18, P29] -/
def rootAuthOnScope (cfg : Config) (M : MatState) (p : PrincipalId) (σ : ScopeId) : CapMask :=
  match M.scopeState σ with
  | none => CapMask.bot
  | some sst =>
    let bound := scopeMaxAuthority cfg M σ sst
    let adminPart : CapMask :=
      if p ∈ sst.admins then
        { bound with emitAskCaps := CapMask.emitAskJoin bound.emitAskCaps (principalReaderAskCaps cfg M p) }
      else CapMask.bot
    let grantPart : CapMask :=
      match mapLookup p sst.aclGrants with
      | some g =>
        if (!g.revoked) && withinBound (M.clock cfg + 1) g.leaseExpiry then
          CapMask.meet g.mask bound
        else CapMask.bot
      | none => CapMask.bot
    let visReadPart : CapMask :=
      if (checkRootScopeReadWatermark cfg M p σ).isSome then
        { CapMask.bot with readScopes := [σ] }
      else CapMask.bot
    let readerAskPart : CapMask :=
      if sst.role == .inb && sst.allowReaderAsks && decide (p ∈ M.activePrincipals cfg) then
        match M.nodeState sst.owner with
        | some nst =>
          if (checkRootScopeReadWatermark cfg M p nst.expScope).isSome then
            { CapMask.bot with emitAskCaps := [(sst.owner, sst.readerAskMaxVis)] }
          else CapMask.bot
        | none => CapMask.bot
      else CapMask.bot
    CapMask.join (CapMask.join adminPart grantPart) (CapMask.join visReadPart readerAskPart)

def rootAuthGlobal (cfg : Config) (M : MatState) (p : PrincipalId) : CapMask :=
  M.activeScopes.foldl (fun acc σ => CapMask.join acc (rootAuthOnScope cfg M p σ)) CapMask.bot

/- @tracks M8 -> [C2, C3, P6, P8, P28, P29] -/
def evalChain (cfg : Config) (M : MatState) (α : ActorId)
    (chain : List DelegationId) (σ : ScopeId) : Option (PrincipalId × CapMask × Nat) :=
  if chain.isEmpty || !noDupList chain then none
  else
    match M.scopeState σ with
    | none => none
    | some sst =>
      let clk := M.clock cfg
      let rec checkLinks (prevDelegatee : ActorId) (isFirst : Bool)
          (cAcc : CapMask) (eAcc : Nat) : List DelegationId → Option (CapMask × Nat)
        | [] =>
          if prevDelegatee == α then some (cAcc, eAcc) else none
        | lid :: rest =>
          match M.findLinkCore lid, mapLookup lid sst.linkSlices with
          | some lc, some sl =>
            let chainConnOk :=
              if isFirst then lc.parentLinkId?.isNone
              else prevDelegatee == lc.delegator
            let subdelOk :=
              match rest with
              | [] => true
              | nextId :: _ =>
                lc.canSubdelegate &&
                (match M.findLinkCore nextId with
                 | some lcNext => lcNext.parentLinkId? == some lid
                 | none => false)
            let trigOk :=
              match lc.persistence with
              | .maxTriggers b => decide (lc.triggersUsed < b)
              | .standingUntilRevoked => true
            if chainConnOk && subdelOk && (!lc.globalRevoked) && (!sl.revokedOnScope) &&
               withinBound (clk + 1) lc.leaseExpiry && trigOk then
              checkLinks lc.delegatee false (CapMask.meet cAcc sl.mask)
                (Nat.max eAcc (sliceWatermark sl)) rest
            else none
          | _, _ => none
      match chain with
      | [] => none
      | firstId :: _ =>
        match M.findLinkCore firstId with
        | some firstCore =>
          match firstCore.delegator with
          | .root p0 =>
            let rAuth := rootAuthOnScope cfg M p0 σ
            match checkLinks (.root p0) true rAuth 0 chain with
            | some (cEff, eMin) => some (p0, cEff, eMin)
            | none => none
          | .agent _ => none
        | none => none

def liveAuthOnScope (cfg : Config) (M : MatState) (α : ActorId)
    (chain? : Option (List DelegationId)) (σ : ScopeId) : Option (PrincipalId × CapMask) :=
  match α, chain? with
  | .root p, none => some (p, rootAuthOnScope cfg M p σ)
  | .agent a, some C =>
    match evalChain cfg M (.agent a) C σ with
    | some (p0, cEff, _) => some (p0, cEff)
    | none => none
  | _, _ => none

/- @tracks M6 -> [C1, C2, C3, P9, P15, P16, P17, P18, P19, P29] -/
def checkScopeRead (cfg : Config) (M : MatState) (α : ActorId)
    (chain? : Option (List DelegationId)) (σ : ScopeId) : Option Nat :=
  match α, chain? with
  | .root p, none => checkRootScopeReadWatermark cfg M p σ
  | .agent a, some C =>
    match evalChain cfg M (.agent a) C σ with
    | some (p0, cEff, eChain) =>
      if σ ∈ cEff.readScopes then
        match checkRootScopeReadWatermark cfg M p0 σ with
        | some eRoot => some (Nat.max eRoot eChain)
        | none => none
      else none
    | none => none
  | _, _ => none

def callerRootPrincipal (cfg : Config) (M : MatState) (α : ActorId)
    (chain? : Option (List DelegationId)) (σ : ScopeId) : Option PrincipalId :=
  match α, chain? with
  | .root p, none => some p
  | .agent a, some C =>
    match evalChain cfg M (.agent a) C σ with
    | some (p0, _, _) => some p0
    | none => none
  | _, _ => none

/-- Recursive export-snapshot resolution helper (`M6`) with structural fuel + ancestor/visited cycle cutting. -/
def resExpKey (cfg : Config) (M : MatState) (α : ActorId) (chain? : Option (List DelegationId))
    (k : SymbolKey) (fuel : Nat) (v : NodeId) (t : Nat)
    (ancestors : List NodeId) (visited : List (NodeId × Nat)) :
    Option Digest × List CycleDiag × List (NodeId × Nat) :=
  match fuel with
  | 0 => (none, [], visited)
  | fuel' + 1 =>
    match M.nodeState v with
    | none => (none, [], visited)
    | some nst =>
      match M.scopeState nst.expScope with
      | none => (none, [], visited)
      | some sst =>
        if decide (t > sst.scopeEpoch) then (none, [], visited)
        else
          match checkScopeRead cfg M α chain? nst.expScope,
                callerRootPrincipal cfg M α chain? nst.expScope,
                mapLookup t sst.expSnaps with
          | some eMin, some _, some snap =>
              let localCellDecided : Option (Option Digest) :=
                match mapLookup k snap.ov with
                | some (.localValue d, ew) => if decide (ew ≥ eMin) then some (some d) else none
                | some (.suppress, ew) => if decide (ew ≥ eMin) then some none else none
                | _ => none
              match localCellDecided with
              | some res? => (res?, [], visited)
              | none =>
                let (edgeFound?, diagsOut, visOut) :=
                  snap.deps.foldl (fun (found?, diagsAcc, visAcc) (vUp, mode) =>
                    match found? with
                    | some dDone => (some dDone, diagsAcc, visAcc)
                    | none =>
                      match mode with
                      | .pinKeyDigest k0 d0 =>
                        if k == k0 then
                          match mapLookup d0 snap.scopeArtifacts with
                          | some (_, ewArt) =>
                            if decide (ewArt ≥ eMin) then (some d0, diagsAcc, visAcc)
                            else (none, diagsAcc, visAcc)
                          | none => (none, diagsAcc, visAcc)
                        else (none, diagsAcc, visAcc)
                      | .track ch =>
                        if vUp ∈ ancestors then
                          (none, diagsAcc ++ [.backEdge v vUp], visAcc)
                        else
                          match M.nodeState vUp with
                          | none => (none, diagsAcc, visAcc)
                          | some nstUp =>
                            match M.scopeState nstUp.expScope with
                            | none => (none, diagsAcc, visAcc)
                            | some sstUp =>
                              match mapLookup ch sstUp.chanCursor with
                              | none => (none, diagsAcc, visAcc)
                              | some tUp =>
                                if (vUp, tUp) ∈ visAcc then
                                  (none, diagsAcc, visAcc)
                                else
                                  let (resUp, dUp, visNext) :=
                                    resExpKey cfg M α chain? k fuel' vUp tUp
                                      (vUp :: ancestors) ((vUp, tUp) :: visAcc)
                                  (resUp, diagsAcc ++ dUp, visNext)
                      | .pinSnap t0 =>
                        if vUp ∈ ancestors then
                          (none, diagsAcc ++ [.backEdge v vUp], visAcc)
                        else
                          match M.nodeState vUp with
                          | none => (none, diagsAcc, visAcc)
                          | some nstUp =>
                            match M.scopeState nstUp.expScope with
                            | none => (none, diagsAcc, visAcc)
                            | some sstUp =>
                              if decide (t0 ≤ sstUp.scopeEpoch) then
                                if (vUp, t0) ∈ visAcc then
                                  (none, diagsAcc, visAcc)
                                else
                                  let (resUp, dUp, visNext) :=
                                    resExpKey cfg M α chain? k fuel' vUp t0
                                      (vUp :: ancestors) ((vUp, t0) :: visAcc)
                                  (resUp, diagsAcc ++ dUp, visNext)
                              else
                                (none, diagsAcc, visAcc)) (none, [], visited)
                match edgeFound? with
                | some dFound => (some dFound, diagsOut, visOut)
                | none =>
                  match mapLookup k snap.anchoredClosure with
                  | some (dAnc, ewa) =>
                    if decide (ewa ≥ eMin) then (some dAnc, diagsOut, visOut)
                    else (none, diagsOut, visOut)
                  | none => (none, diagsOut, visOut)
          | _, _, _ => (none, [], visited)

/- @tracks M6 -> [C1, C2, C3, P9, P15, P16, P17, P18, P19, P29] -/
def resolve (cfg : Config) (M : MatState) (α : ActorId) (chain? : Option (List DelegationId))
    (σStart : ScopeId) (k : SymbolKey) : Option Digest × List CycleDiag :=
  match checkScopeRead cfg M α chain? σStart, M.scopeState σStart with
  | some eMinStart, some sstStart =>
    let maxFuel := M.activeNodes.length + 1
    match sstStart.role with
    | .inb => (none, [])
    | .exp =>
      let (res, diags, _) :=
        resExpKey cfg M α chain? k maxFuel sstStart.owner sstStart.scopeEpoch
          [sstStart.owner] [(sstStart.owner, sstStart.scopeEpoch)]
      (res, diags)
    | .priv =>
      let privDecided : Option (Option Digest) :=
        match mapLookup k sstStart.ov with
        | some (.localValue d, ew) => if decide (ew ≥ eMinStart) then some (some d) else none
        | some (.suppress, ew) => if decide (ew ≥ eMinStart) then some none else none
        | _ => none
      match privDecided with
      | some res? => (res?, [])
      | none =>
        match M.nodeState sstStart.owner with
        | none => (none, [])
        | some nst =>
          match M.scopeState nst.expScope with
          | none => (none, [])
          | some sstExp =>
            let (res, diags, _) :=
              resExpKey cfg M α chain? k maxFuel sstStart.owner sstExp.scopeEpoch
                [sstStart.owner] [(sstStart.owner, sstExp.scopeEpoch)]
            (res, diags)
  | _, _ => (none, [])

/- @tracks M6 -> [C1, C2, C3, P9, P15, P16, P17, P18, P19, P29] -/
def resolveAtCursor (cfg : Config) (M : MatState) (α : ActorId) (chain? : Option (List DelegationId))
    (v : NodeId) (ch : ChannelId) (k : SymbolKey) : Option Digest × List CycleDiag :=
  match M.nodeState v with
  | none => (none, [])
  | some nst =>
    match M.scopeState nst.expScope with
    | none => (none, [])
    | some sstExp =>
      match mapLookup ch sstExp.chanCursor with
      | none => (none, [])
      | some tCh =>
        let maxFuel := M.activeNodes.length + 1
        let (res, diags, _) :=
          resExpKey cfg M α chain? k maxFuel v tCh [v] [(v, tCh)]
        (res, diags)

/-! ## `M7` · Scoped Digest Presence (`canReadDigest`) & Visibility-Subsumed `transClosure` -/

/- @tracks M7 -> [P1, P2, P11, P17, P26] -/
def lookupReadableArtifact (cfg : Config) (M : MatState) (α : ActorId)
    (chain? : Option (List DelegationId)) (d : Digest) : Option Artifact :=
  M.activeScopes.findSome? fun σ =>
    match checkScopeRead cfg M α chain? σ, M.scopeState σ with
    | some eMin, some sst =>
      match mapLookup d sst.scopeArtifacts with
      | some (art, ew) => if decide (ew ≥ eMin) then some art else none
      | none => none
    | _, _ => none

/- @tracks M7 -> [P1, P2, P11, P17, P26] -/
def canReadDigest (cfg : Config) (M : MatState) (α : ActorId)
    (chain? : Option (List DelegationId)) (d : Digest) : Bool :=
  (lookupReadableArtifact cfg M α chain? d).isSome

/-- Visibility-subsumed upstream resolution for promotion closure (`M7`, `M22`) via structural fuel. -/
def resExpSubsumed (cfg : Config) (M : MatState) (α : ActorId) (chain? : Option (List DelegationId))
    (tgtVis : Visibility) (tgtAdmins : List PrincipalId)
    (k : SymbolKey) (fuel : Nat) (v : NodeId) (t : Nat)
    (ancestors : List NodeId) (visited : List (NodeId × Nat)) :
    Option Digest × List (NodeId × Nat) :=
  match fuel with
  | 0 => (none, visited)
  | fuel' + 1 =>
    match M.nodeState v with
    | none => (none, visited)
    | some nst =>
      match M.scopeState nst.expScope with
      | none => (none, visited)
      | some sst =>
        if decide (t > sst.scopeEpoch) then (none, visited)
        else if !visSubsumes tgtVis tgtAdmins [] sst.vis sst.admins [] then (none, visited)
        else
          match checkScopeRead cfg M α chain? nst.expScope, mapLookup t sst.expSnaps with
          | some eMin, some snap =>
            if !visSubsumes tgtVis tgtAdmins [] snap.vis snap.admins [] then (none, visited)
            else
              let localDec : Option (Option Digest) :=
                match mapLookup k snap.ov with
                | some (.localValue d, ew) => if decide (ew ≥ eMin) then some (some d) else none
                | some (.suppress, ew) => if decide (ew ≥ eMin) then some none else none
                | _ => none
              match localDec with
              | some res? => (res?, visited)
              | none =>
                let (edgeFound?, visOut) :=
                  snap.deps.foldl (fun (found?, visAcc) (vUp, mode) =>
                    match found? with
                    | some dDone => (some dDone, visAcc)
                    | none =>
                      match mode with
                      | .pinKeyDigest k0 d0 =>
                        if k == k0 then
                          match mapLookup d0 snap.scopeArtifacts with
                          | some (_, ewA) =>
                            if decide (ewA ≥ eMin) then (some d0, visAcc) else (none, visAcc)
                          | none => (none, visAcc)
                        else (none, visAcc)
                      | .track ch =>
                        if vUp ∈ ancestors then (none, visAcc)
                        else
                          match M.nodeState vUp with
                          | none => (none, visAcc)
                          | some nstUp =>
                            match M.scopeState nstUp.expScope with
                            | none => (none, visAcc)
                            | some sstUp =>
                              match mapLookup ch sstUp.chanCursor with
                              | none => (none, visAcc)
                              | some tUp =>
                                if (vUp, tUp) ∈ visAcc then (none, visAcc)
                                else
                                  resExpSubsumed cfg M α chain? tgtVis tgtAdmins k fuel'
                                    vUp tUp (vUp :: ancestors) ((vUp, tUp) :: visAcc)
                      | .pinSnap t0 =>
                        if vUp ∈ ancestors then (none, visAcc)
                        else
                          match M.nodeState vUp with
                          | none => (none, visAcc)
                          | some nstUp =>
                            match M.scopeState nstUp.expScope with
                            | none => (none, visAcc)
                            | some sstUp =>
                              if decide (t0 ≤ sstUp.scopeEpoch) && !decide ((vUp, t0) ∈ visAcc) then
                                resExpSubsumed cfg M α chain? tgtVis tgtAdmins k fuel'
                                  vUp t0 (vUp :: ancestors) ((vUp, t0) :: visAcc)
                              else (none, visAcc)) (none, visited)
                match edgeFound? with
                | some dF => (some dF, visOut)
                | none =>
                  match mapLookup k snap.anchoredClosure with
                  | some (dAnc, ewa) =>
                    if decide (ewa ≥ eMin) then (some dAnc, visOut) else (none, visOut)
                  | none => (none, visOut)
          | _, _ => (none, visited)

def totalStoredArtifactsCount (M : MatState) : Nat :=
  M.allScopes.foldl (fun acc (_, sst) => acc + sst.scopeArtifacts.length) 0

/- @tracks M7 -> [P1, P2, P11, P17, P26] -/
def transClosure (cfg : Config) (M : MatState) (vTgt : NodeId)
    (α : ActorId) (chain? : Option (List DelegationId))
    (bundle : List (SymbolKey × Digest))
    (payloads : List (SymbolKey × Artifact)) :
    Option (List (Digest × Artifact) × List (SymbolKey × Digest)) :=
  if bundle.isEmpty then none
  else
    match M.nodeState vTgt with
    | none => none
    | some nstTgt =>
      match M.scopeState nstTgt.expScope with
      | none => none
      | some sstTgt =>
        let domOk :=
          subsetOf (mapDom bundle) (mapDom payloads) &&
          subsetOf (mapDom payloads) (mapDom bundle)
        if !domOk then none
        else
          let initCheck : Option (List (Digest × Artifact)) :=
            bundle.foldr (fun (k, d) acc? =>
              match acc?, mapLookup k payloads with
              | some acc, some art =>
                if artifactDigest art == d &&
                   canReadDigest cfg M α chain? d &&
                   subsetOf art.reqPrims cfg.uDep then
                  some (mapSet d art acc)
                else none
              | _, _ => none) (some [])
          match initCheck with
          | none => none
          | some initArts =>
            let maxBfsFuel := totalStoredArtifactsCount M + bundle.length + 1
            let maxNodeFuel := M.activeNodes.length + 1
            let rec bfs (fuel : Nat) (queue : List (Digest × Artifact))
                (aClos : List (Digest × Artifact))
                (kExt : List (SymbolKey × Digest)) :
                Option (List (Digest × Artifact) × List (SymbolKey × Digest)) :=
              match fuel with
              | 0 =>
                match queue with
                | [] => some (aClos, kExt)
                | _ :: _ => none
              | fuel' + 1 =>
                match queue with
                | [] => some (aClos, kExt)
                | (_dCur, artCur) :: restQ =>
                  let stepDeps : Option (List (Digest × Artifact) × List (Digest × Artifact) × List (SymbolKey × Digest)) :=
                    artCur.depRefs.foldl (fun st? (kDep, dOpt) =>
                      match st? with
                      | none => none
                      | some (qAcc, aAcc, kAcc) =>
                        match mapLookup kDep bundle with
                        | some dBund =>
                          let matchOpt := match dOpt with | none => true | some dReq => dBund == dReq
                          if matchOpt then some (qAcc, aAcc, kAcc) else none
                        | none =>
                          match (resExpSubsumed cfg M α chain? sstTgt.vis sstTgt.admins
                              kDep maxNodeFuel vTgt sstTgt.scopeEpoch [vTgt] [(vTgt, sstTgt.scopeEpoch)]).1 with
                          | none => none
                          | some dRes =>
                            let matchOpt := match dOpt with | none => true | some dReq => dRes == dReq
                            let consistentExt :=
                              match mapLookup kDep kAcc with
                              | none => true
                              | some dPrev => dPrev == dRes
                            if !matchOpt || !consistentExt then none
                            else
                              match mapLookup dRes aAcc with
                              | some _ => some (qAcc, aAcc, mapSet kDep dRes kAcc)
                              | none =>
                                match lookupReadableArtifact cfg M α chain? dRes with
                                | some artDep =>
                                  if artifactDigest artDep == dRes && subsetOf artDep.reqPrims cfg.uDep then
                                    some (qAcc ++ [(dRes, artDep)], mapSet dRes artDep aAcc, mapSet kDep dRes kAcc)
                                  else none
                                | none => none) (some (restQ, aClos, kExt))
                  match stepDeps with
                  | none => none
                  | some (qNext, aNext, kNext) => bfs fuel' qNext aNext kNext
            let _ := initArts
            bfs maxBfsFuel initArts initArts []

/-! ## `M14`..`M23` · Watch Emission, Helpers, & Unified Small-Step `step` -/

/- @tracks M14 -> [C1, P6, P7, P8] -/
def verifyAgentAuth (cfg : Config) (M : MatState) (a : AgentId)
    (sess : AgentProof) (expectedMsg : SignableMsg) : Bool :=
  match M.agentState cfg a, sess with
  | some ast, .agentKeySig pk sig =>
    (pk == ast.agentPubKey) && verifySig pk expectedMsg sig
  | _, _ => false

def resolvedExtClaims (cfg : Config) (M : MatState) (p : PrincipalId) :
    List (Digest × IssuerId × SubjectId) :=
  match M.prinState cfg p with
  | none => []
  | some pst =>
    pst.authBinding.foldr (fun rule acc =>
      match rule with
      | .bootKey _ => acc
      | .extClaim verRef iss sub =>
        let d? :=
          match verRef with
          | .pinVerifierDigest d => some d
          | .trackVerifierSym v ch k => (resolveAtCursor cfg M (.root p) none v ch k).1
        match d? with
        | some d => setInsert (d, iss, sub) acc
        | none => acc) []

def climbLinkAncestor (M : MatState) (actor : ActorId) : Nat → DelegationId → Bool
  | 0, _ => false
  | fuel' + 1, curId =>
    match M.findLinkCore curId with
    | none => false
    | some lc =>
      if lc.delegator == actor then true
      else
        match lc.parentLinkId? with
        | none => false
        | some parentId => climbLinkAncestor M actor fuel' parentId

def totalStoredLinksCount (M : MatState) : Nat :=
  M.streams.foldl (fun acc (_, st) =>
    let agLinks := st.agents.foldl (fun a (_, ast) => a + ast.heldLinks.length) 0
    let prLinks := st.prins.foldl (fun a (_, pst) => a + pst.heldLinks.length) 0
    acc + agLinks + prLinks) 0

def isLinkAncestorActor (M : MatState) (actor : ActorId) (targetId : DelegationId) : Bool :=
  climbLinkAncestor M actor (totalStoredLinksCount M + 1) targetId

def resolveDelegationParentLink (cfg : Config) (M : MatState) (caller : ActorId)
    (chain? : Option (List DelegationId)) : Option (Option DelegationId) :=
  match caller, chain? with
  | .root _, none => some none
  | .agent a, some C =>
    match C.getLast? with
    | some dLeaf =>
      match M.findLinkCore dLeaf with
      | some lcLeaf =>
        let trigOk := match lcLeaf.persistence with
          | .maxTriggers b => decide (lcLeaf.triggersUsed < b)
          | .standingUntilRevoked => true
        if (lcLeaf.delegatee == .agent a) && lcLeaf.canSubdelegate &&
           (!lcLeaf.globalRevoked) && withinBound (M.clock cfg + 1) lcLeaf.leaseExpiry && trigOk then
          some (some dLeaf)
        else none
      | none => none
    | none => none
  | _, _ => none

inductive HopOrigin where
  | directOrDelegated
  | boundaryObs (originHops : Nat)
  | reactive (parentHopsRem : Nat)
  | artifactOp (frameHopBudget : Nat)
  deriving DecidableEq, Repr

/- @tracks M23 -> [C2, C3, P8, P11, P20, P27, P28, P29] -/
def emitWatchEventsForWrite (cfg : Config) (M : MatState)
    (σSrc : ScopeId) (kSrc : SymbolKey) (eWrite : Nat) (origin : HopOrigin) :
    List CommittedEvent :=
  match M.scopeState σSrc with
  | none => []
  | some sstSrc =>
    let matchingSubs := sstSrc.watchSubs.filter fun (_, sub) =>
      (sub.srcScope == σSrc) && (sub.srcKey == kSrc)
    let (evs, _) := matchingSubs.foldl (fun (acc, seqOffset) (_, sub) =>
      let cascWatch : Nat :=
        match M.nodeState sub.watchNode with
        | none => 0
        | some nstW =>
          match M.scopeState nstW.inbScope with
          | some sstW => sstW.cascadeSteps
          | none => 0
      let hParent : Nat :=
        match origin with
        | .directOrDelegated => cascWatch
        | .boundaryObs oh => oh
        | .reactive hRem => hRem - 1
        | .artifactOp hBud => if hBud ≥ 1 then hBud - 1 else 0
      let hOut := Nat.min cascWatch hParent
      let readOk : Bool :=
        match checkScopeRead cfg M (.agent sub.agent) (some sub.watchChain) σSrc with
        | some eMin => decide (eWrite ≥ eMin)
        | none => false
      if decide (hOut ≥ 1) && readOk then
        let wid : WatchId := ⟨σSrc, eWrite, sub.subId, seqOffset⟩
        let wev : WatchEvent :=
          { evId := wid
            srcScope := σSrc
            writeEpoch := eWrite
            agent := sub.agent
            watchChain := sub.watchChain
            hopsRem := hOut
            consumed := false }
        (acc ++ [CommittedEvent.evWatchEmitted sstSrc.homeLog σSrc wev], seqOffset + 1)
      else
        (acc, seqOffset)) ([], sstSrc.nextWatchSeq)
    evs

def openInboundCount (sstInb : ScopeLocalState) (qSender : PrincipalId) : Nat :=
  (sstInb.inbox.filter fun ((ps, _), rec) => (ps == qSender) && rec.isOpen).length

def watchSubCountForOwner (sstSrc : ScopeLocalState) (pOwner : PrincipalId) : Nat :=
  (sstSrc.watchSubs.filter fun (_, sub) => sub.owner == pOwner).length

def checkCat1Pointers (cfg : Config) (M : MatState) (vTgt : NodeId)
    (pSub : PrincipalId) (ptrs : List (ScopeId × SymbolKey × Digest)) : Bool :=
  match M.nodeState vTgt with
  | none => false
  | some nstTgt =>
    ptrs.all fun (σWit, kWit, dWit) =>
      (checkScopeRead cfg M (.root pSub) none σWit).isSome &&
      ((resolve cfg M (.root pSub) none nstTgt.expScope kWit).1 == some dWit) &&
      canReadDigest cfg M (.root pSub) none dWit

def recoveryMaskForNode (M : MatState) (v : NodeId) : CapMask :=
  let scopes := M.nodeScopes v
  { readScopes := scopes
    writeScopes := scopes
    emitAskCaps := []
    extIOPrims := []
    declassifyEdges := []
    delegateScopes := []
    managePolicyScopes := scopes
    triageNodes := [] }

def checkReactiveTaintFor (reactiveTaint? : Option ScopeId)
    (capAtScope : ScopeId → Option CapMask) (dst : DeclassTarget) : Bool :=
  match reactiveTaint? with
  | none => true
  | some σTaint =>
    match dst with
    | .toScope σDst =>
      if σDst == σTaint then true
      else
        match capAtScope σTaint with
        | some cT => decide ((σTaint, dst) ∈ cT.declassifyEdges)
        | none => false
    | _ =>
      match capAtScope σTaint with
      | some cT => decide ((σTaint, dst) ∈ cT.declassifyEdges)
      | none => false

def stepCreateDelegationSlice (cfg : Config) (M : MatState) (caller : ActorId)
    (capAtScope : ScopeId → Option CapMask) (reactiveTaint? : Option ScopeId)
    (linkId : DelegationId)
    (entry : ScopeId × (CapMask × GrantHistoryMode))
    (acc? : Option (List CommittedEvent × List ScopeId)) :
    Option (List CommittedEvent × List ScopeId) :=
  let (σ, (reqMask, hMode)) := entry
  match acc?, M.scopeState σ, capAtScope σ with
  | some (evAcc, scAcc), some sst, some cCaller =>
    let bound := scopeMaxAuthority cfg M σ sst
    let delegatorAdminOk :=
      match caller with
      | .root p => decide (p ∈ sst.admins)
      | .agent _ => true
    if (σ ∈ cCaller.delegateScopes) &&
       CapMask.le reqMask cCaller &&
       (delegatorAdminOk || CapMask.le reqMask bound) &&
       checkReactiveTaintFor reactiveTaint? capAtScope (.toScope σ) then
      let sl : ScopeLinkSlice :=
        { mask := reqMask
          grantEpoch := sst.scopeEpoch + 1
          historyMode := hMode
          revokedOnScope := false }
      some (.evScopeLinkSlice sst.homeLog σ linkId sl :: evAcc, setInsert σ scAcc)
    else none
  | _, _, _ => none

def foldCreateDelegationSlices (cfg : Config) (M : MatState) (caller : ActorId)
    (capAtScope : ScopeId → Option CapMask) (reactiveTaint? : Option ScopeId)
    (linkId : DelegationId)
    (entries : List (ScopeId × (CapMask × GrantHistoryMode))) :
    Option (List CommittedEvent × List ScopeId) :=
  entries.foldr (stepCreateDelegationSlice cfg M caller capAtScope reactiveTaint? linkId) (some ([], []))

def collectActiveLinkCores (cfg : Config) (M : MatState)
    (chain : List DelegationId) : Option (List LinkCore) :=
  chain.foldr (fun lid acc? =>
    match acc?, M.findLinkCore lid with
    | some acc, some lc =>
      let trigOk := match lc.persistence with
        | .maxTriggers b => decide (lc.triggersUsed < b)
        | .standingUntilRevoked => true
      if (!lc.globalRevoked) && withinBound (M.clock cfg + 1) lc.leaseExpiry && trigOk then
        some (lc :: acc)
      else none
    | _, _ => none) (some [])

def chainRootCapFn (cfg : Config) (M : MatState) (a : AgentId) (pReq : PrincipalId)
    (chain : List DelegationId) (σ : ScopeId) : Option CapMask :=
  match evalChain cfg M (.agent a) chain σ with
  | some (pRoot, cEff, _) => if pRoot == pReq then some cEff else none
  | none => none

def reactiveTaintOpt (sstSrc : ScopeLocalState) (σSrc : ScopeId) : Option ScopeId :=
  if Visibility.isPublic sstSrc.vis then none else some σSrc

/-- Execute a `CoreOp` given resolved caller identity, capability lookup `(ScopeId → Option CapMask)`,
    whether caller is direct human root, whether caller is `ScopeRecSig(v)`, and reactive taint/hop context. -/
def execCoreOp (s : State) (caller : ActorId) (rootPrin : PrincipalId)
    (chain? : Option (List DelegationId))
    (capAtScope : ScopeId → Option CapMask)
    (isDirectHuman : Bool)
    (scopeRecNode? : Option NodeId)
    (reactiveTaint? : Option ScopeId)
    (hopOrigin : HopOrigin)
    (op : CoreOp) : Option (List CommittedEvent × Nat) :=
  let cfg := s.cfg
  let M := s.mat
  let checkReactiveTaint (dst : DeclassTarget) : Bool :=
    checkReactiveTaintFor reactiveTaint? capAtScope dst
  match op with
  | .opUpdateAuthBinding newRules =>
    if isDirectHuman && scopeRecNode?.isNone && decide (rootPrin ∈ M.activePrincipals cfg) then
      some ([.evUpdateAuthBinding (prinLog rootPrin) rootPrin newRules], 0)
    else none

  | .opRecoverPrincipal _ _ =>
    -- Handled solely under `PrinRecSig` in `step`
    none

  | .opRegisterAgent aNew pkA =>
    if isDirectHuman && scopeRecNode?.isNone && (M.agentState cfg aNew).isNone then
      some ([.evRegisterAgent (agentLog aNew) aNew pkA], 0)
    else none

  | .opAllocateFuel aTarget delta =>
    if isDirectHuman && scopeRecNode?.isNone && (M.agentState cfg aTarget).isSome then
      some ([.evAddAgentFuel (agentLog aTarget) aTarget delta], 0)
    else none

  | .opSplitFuelToSubAgent aChild fSub =>
    match caller with
    | .agent aParent =>
      if scopeRecNode?.isNone && reactiveTaint?.isNone &&
         (aChild != aParent) && (M.agentState cfg aChild).isSome &&
         M.activeScopes.any (fun σ => (capAtScope σ).isSome) then
        some ([.evAddAgentFuel (agentLog aChild) aChild fSub], fSub)
      else none
    | .root _ => none

  | .opCreateNode vNew nodeLog privScope privLog expScope expLog inbScope inbLog anchors possSigs =>
    if !isDirectHuman || scopeRecNode?.isSome then none
    else if decide (vNew ∈ M.activeNodes) || anchors.isEmpty then none
    else if !isCustomStream nodeLog || !isCustomStream privLog || !isCustomStream expLog || !isCustomStream inbLog then none
    else if !noDupList [privScope, expScope, inbScope] then none
    else if [privScope, expScope, inbScope].any (fun σ => decide (σ ∈ M.activeScopes)) then none
    else if !(anchors.all fun (pA, pkA) =>
        decide (pA ∈ M.activePrincipals cfg) &&
        possSigs.any (fun ps => verifyAnchorPossession vNew 0 pA pkA ps)) then none
    else
      let nst : NodeLocalState :=
        { homeLog := nodeLog
          privScope := privScope
          expScope := expScope
          inbScope := inbScope
          recoveryAnchors := dedup anchors
          recoveryEpoch := 0 }
      let sPriv := mkInitialScopeState privLog vNew .priv d0VisPriv none [rootPrin] []
      let sExp := mkInitialScopeState expLog vNew .exp Visibility.ownerOnly none [rootPrin] [(v0, d0DepEdgeMode)]
      let sInb := mkInitialScopeState inbLog vNew .inb d0VisInb none [rootPrin] []
      some ([ .evInitNode nodeLog vNew nst
            , .evInitScope privLog privScope sPriv
            , .evInitScope expLog expScope sExp
            , .evInitScope inbLog inbScope sInb ], 0)

  | .opRotateRecoveryAnchors v newAnchors possSigs =>
    if scopeRecNode? != some v || newAnchors.isEmpty then none
    else
      match M.nodeState v with
      | none => none
      | some nst =>
        match capAtScope nst.expScope with
        | none => none
        | some cEff =>
          if !(nst.expScope ∈ cEff.managePolicyScopes) ||
             !checkReactiveTaint (.toScope nst.expScope) then none
          else
            let epForPoss := nst.recoveryEpoch + 1
            let allPossOk := newAnchors.all fun (pA, pkA) =>
              decide (pA ∈ M.activePrincipals cfg) &&
              possSigs.any (fun ps => verifyAnchorPossession v epForPoss pA pkA ps)
            if allPossOk then
              some ([.evRotateAnchors nst.homeLog v (dedup newAnchors)], 0)
            else none

  | .opRecoverNode v newAdmins resetVis =>
    if scopeRecNode? != some v || newAdmins.isEmpty then none
    else
      match M.nodeState v with
      | none => none
      | some nst =>
        match M.scopeState nst.privScope, M.scopeState nst.expScope, M.scopeState nst.inbScope with
        | some sPriv, some sExp, some sInb =>
          some ([ .evRecoverScope sPriv.homeLog nst.privScope newAdmins resetVis
                , .evRecoverScope sExp.homeLog nst.expScope newAdmins resetVis
                , .evRecoverScope sInb.homeLog nst.inbScope newAdmins resetVis ], 0)
        | _, _, _ => none

  | .opWriteData σ k val =>
    match M.scopeState σ, capAtScope σ with
    | some sst, some cEff =>
      if (σ ∈ cEff.writeScopes) && checkReactiveTaint (.toScope σ) then
        let eWrite := sst.scopeEpoch + 1
        let wEvs := emitWatchEventsForWrite cfg M σ k eWrite hopOrigin
        some (.evDataWrite sst.homeLog σ k val :: wEvs, 0)
      else none
    | _, _ => none

  | .opStoreArtifact σ art =>
    match M.scopeState σ, capAtScope σ with
    | some sst, some cEff =>
      if (σ ∈ cEff.writeScopes) && (art.author == rootPrin) && checkReactiveTaint (.toScope σ) then
        let d := artifactDigest art
        some ([.evStoreArtifact sst.homeLog σ d art], 0)
      else none
    | _, _ => none

  | .opSetOverlay σ k cell =>
    match M.scopeState σ, capAtScope σ with
    | some sst, some cEff =>
      if (sst.role == .inb) || !(σ ∈ cEff.writeScopes) || !checkReactiveTaint (.toScope σ) then none
      else
        let eWrite := sst.scopeEpoch + 1
        match cell with
        | .localValue d =>
          match lookupReadableArtifact cfg M caller chain? d with
          | some art =>
            let wEvs := emitWatchEventsForWrite cfg M σ k eWrite hopOrigin
            some (.evSetOverlay sst.homeLog σ k cell (some (d, art)) :: wEvs, 0)
          | none => none
        | _ =>
          let wEvs := emitWatchEventsForWrite cfg M σ k eWrite hopOrigin
          some (.evSetOverlay sst.homeLog σ k cell none :: wEvs, 0)
    | _, _ => none

  | .opUnoverride σ k =>
    match M.scopeState σ, capAtScope σ with
    | some sst, some cEff =>
      if (sst.role != .inb) && (σ ∈ cEff.writeScopes) && checkReactiveTaint (.toScope σ) then
        let eWrite := sst.scopeEpoch + 1
        let wEvs := emitWatchEventsForWrite cfg M σ k eWrite hopOrigin
        some (.evUnoverride sst.homeLog σ k :: wEvs, 0)
      else none
    | _, _ => none

  | .opPublishChannel v ch cursor =>
    match M.nodeState v with
    | none => none
    | some nst =>
      match M.scopeState nst.expScope, capAtScope nst.expScope with
      | some sstExp, some cEff =>
        if (nst.expScope ∈ cEff.managePolicyScopes) && (ch != ch0) &&
           decide (cursor ≤ sstExp.scopeEpoch) && checkReactiveTaint (.toScope nst.expScope) then
          some ([.evPublishChannel sstExp.homeLog nst.expScope ch cursor], 0)
        else none
      | _, _ => none

  | .opSetDeps v newDeps =>
    match M.nodeState v with
    | none => none
    | some nst =>
      match M.scopeState nst.expScope, capAtScope nst.expScope with
      | some sstExp, some cEff =>
        if !(nst.expScope ∈ cEff.managePolicyScopes) || !checkReactiveTaint (.toScope nst.expScope) then none
        else
          let depsValid := newDeps.all fun (vUp, mode) =>
            match M.nodeState vUp with
            | none => false
            | some nstUp =>
              match M.scopeState nstUp.expScope with
              | none => false
              | some sstUp =>
                match mode with
                | .track _ => true
                | .pinSnap t0 => decide (t0 ≤ sstUp.scopeEpoch)
                | .pinKeyDigest _ d0 =>
                  canReadDigest cfg M caller chain? d0 && (mapLookup d0 sstExp.scopeArtifacts).isSome
          if depsValid then
            some ([.evSetDeps sstExp.homeLog nst.expScope newDeps], 0)
          else none
      | _, _ => none

  | .opManagePolicy σ patch =>
    match M.scopeState σ, capAtScope σ with
    | some sst, some cEff =>
      if !(σ ∈ cEff.managePolicyScopes) || !checkReactiveTaint (.toScope σ) then none
      else
        match patch with
        | .setEnrollPolicy pol =>
          if (sst.owner == v0) && scopeRecNode?.isNone then
            some ([.evManagePolicy sst.homeLog σ patch, .evBndSetEnrollPolicy bndLog pol], 0)
          else none
        | .setCascadeSteps newCS =>
          match M.nodeState sst.owner with
          | none => none
          | some nst =>
            match M.scopeState nst.privScope, M.scopeState nst.expScope, M.scopeState nst.inbScope,
                  capAtScope nst.privScope, capAtScope nst.expScope, capAtScope nst.inbScope with
            | some sPriv, some sExp, some sInb, some cPriv, some cExp, some cInb =>
              if decide (nst.privScope ∈ cPriv.managePolicyScopes) &&
                 decide (nst.expScope ∈ cExp.managePolicyScopes) &&
                 decide (nst.inbScope ∈ cInb.managePolicyScopes) &&
                 checkReactiveTaint (.toScope nst.privScope) &&
                 checkReactiveTaint (.toScope nst.expScope) &&
                 checkReactiveTaint (.toScope nst.inbScope) then
                some ([ .evManagePolicy sPriv.homeLog nst.privScope (.setCascadeSteps newCS)
                      , .evManagePolicy sExp.homeLog nst.expScope (.setCascadeSteps newCS)
                      , .evManagePolicy sInb.homeLog nst.inbScope (.setCascadeSteps newCS) ], 0)
              else none
            | _, _, _, _, _, _ => none
        | _ =>
          some ([.evManagePolicy sst.homeLog σ patch], 0)
    | _, _ => none

  | .opCreateDelegation spec =>
    if scopeRecNode?.isSome || spec.scopeCapMap.isEmpty || (M.findLinkCore spec.id).isSome then none
    else if spec.delegator != caller then none
    else
      let delegateeActive : Bool :=
        match spec.delegatee with
        | .agent a => (M.agentState cfg a).isSome
        | .root p => decide (p ∈ M.activePrincipals cfg)
      let parentLinkOpt? := resolveDelegationParentLink cfg M caller chain?
      if !delegateeActive || parentLinkOpt?.isNone then none
      else
        let slicesCheck : Option (List CommittedEvent × List ScopeId) :=
          foldCreateDelegationSlices cfg M caller capAtScope reactiveTaint? spec.id spec.scopeCapMap
        match slicesCheck with
        | none => none
        | some (sliceEvs, domScopes) =>
          let lc : LinkCore :=
            { id := spec.id
              delegator := spec.delegator
              delegatee := spec.delegatee
              parentLinkId? := parentLinkOpt?.getD none
              scopes := domScopes
              canSubdelegate := spec.canSubdelegate
              persistence := spec.persistence
              triggersUsed := 0
              leaseExpiry := spec.leaseExpiry
              globalRevoked := false }
          some (.evLinkCoreCreated (actorLog spec.delegatee) spec.delegatee lc :: sliceEvs, 0)

  | .opRevokeDelegation σ? targetLinkId =>
    if !isDirectHuman || scopeRecNode?.isSome then none
    else
      match M.findLinkCore targetLinkId with
      | none => none
      | some lc =>
        let isDirectOrAnc :=
          (lc.delegator == .root rootPrin) || isLinkAncestorActor M (.root rootPrin) targetLinkId
        match σ? with
        | some σ =>
          match M.scopeState σ with
          | none => none
          | some sst =>
            if decide (rootPrin ∈ sst.admins) || (isDirectOrAnc && decide (σ ∈ lc.scopes)) then
              some ([.evScopeLinkRevoke sst.homeLog σ targetLinkId], 0)
            else none
        | none =>
          if isDirectOrAnc then
            let scEvs := lc.scopes.filterMap fun σ =>
              match M.scopeState σ with
              | some sst => some (CommittedEvent.evScopeLinkRevoke sst.homeLog σ targetLinkId)
              | none => none
            some (.evLinkGlobalRevoked (actorLog lc.delegatee) lc.delegatee targetLinkId :: scEvs, 0)
          else none

  | .opBeginInvoke invId σHost dArt hReq fAlloc argVals argTaints =>
    if scopeRecNode?.isSome || (M.findOpenFrame invId).isSome then none
    else
      match M.scopeState σHost, capAtScope σHost, lookupReadableArtifact cfg M caller chain? dArt with
      | some sstHost, some cHost, some art =>
        let hostAccess := decide (σHost ∈ cHost.readScopes) || decide (σHost ∈ cHost.writeScopes)
        if !hostAccess || !subsetOf art.reqPrims cfg.uDep || !checkReactiveTaint (.toScope σHost) then none
        else
          let hopBud : Nat :=
            match hopOrigin with
            | .directOrDelegated =>
              match M.nodeState sstHost.owner with
              | some nstH =>
                match M.scopeState nstH.inbScope with
                | some sstInb => sstInb.cascadeSteps
                | none => 0
              | none => 0
            | .reactive hRem => hRem - 1
            | .boundaryObs oh => oh
            | .artifactOp hb => if hb ≥ 1 then hb - 1 else 0
          let initTaints :=
            match reactiveTaint? with
            | some σT => setInsert σT (dedup argTaints)
            | none => dedup argTaints
          let ctx : InvCtx :=
            { invId := invId
              hostScope := σHost
              caller := caller
              rootPrin := rootPrin
              chain? := chain?
              digest := dArt
              cap := hReq
              frameFuel := fAlloc
              hopBudget := hopBud
              readBuf := argVals
              taintedBy := initTaints }
          let extraAgentFuelCost := if isDirectHuman then 0 else fAlloc
          some ([.evOpenFrame sstHost.homeLog σHost ctx], extraAgentFuelCost)
      | _, _, _ => none

  | .opEndInvoke invId =>
    if scopeRecNode?.isSome then none
    else
      match M.findOpenFrame invId with
      | some (ℓHost, σHost, ctx) =>
        if (capAtScope σHost).isSome &&
           ((ctx.caller == caller) || (ctx.rootPrin == rootPrin && isDirectHuman)) &&
           checkReactiveTaint (.toScope σHost) then
          some ([.evCloseFrame ℓHost σHost invId], 0)
        else none
      | none => none

  | .opRequestExternalIO reqId σDst prim params =>
    if scopeRecNode?.isSome || M.reqIdUsed cfg reqId then none
    else
      match M.scopeState σDst, capAtScope σDst with
      | some sstDst, some cEff =>
        if decide (prim ∈ cEff.extIOPrims) && decide (prim ∈ cfg.uDep) &&
           decide (σDst ∈ cEff.writeScopes) && checkReactiveTaint (.toExtIO prim) &&
           checkReactiveTaint (.toScope σDst) then
          let oHops : Nat :=
            match hopOrigin with
            | .directOrDelegated =>
              match M.nodeState sstDst.owner with
              | some nstD =>
                match M.scopeState nstD.inbScope with
                | some sstInb => sstInb.cascadeSteps
                | none => 0
              | none => 0
            | .reactive hRem => hRem - 1
            | .boundaryObs oh => oh
            | .artifactOp hb => if hb ≥ 1 then hb - 1 else 0
          let req : ScopeBoundaryReq :=
            { reqId := reqId
              dstScope := σDst
              prim := prim
              params := params
              originHops := oHops
              fulfilled := false
              outcome? := none }
          some ([.evScopeBoundaryReq sstDst.homeLog σDst req], 0)
        else none
      | _, _ => none

  | .opSubmitInbound vTgt reqId reqPrims payload _declaredSizeHint visAskRaw allowFwd =>
    if scopeRecNode?.isSome then none
    else
      match M.nodeState vTgt with
      | none => none
      | some nstTgt =>
        let emitCap? : Option Visibility :=
          match capAtScope nstTgt.inbScope with
          | some cEff => mapLookup vTgt cEff.emitAskCaps
          | none => none
        match M.scopeState nstTgt.inbScope, emitCap? with
        | some sstInb, some maxVis =>
          let visAsk := visAskRaw.norm
          if !Visibility.le visAsk maxVis || !checkReactiveTaint (.toInbox vTgt) then none
          else if (mapLookup (rootPrin, reqId) sstInb.inbox).isSome then none
          else
            let nOpen := openInboundCount sstInb rootPrin
            let actualSize := payloadSize payload
            if withinBound (nOpen + 1) sstInb.quota.maxOpenPerSender &&
               withinBound actualSize sstInb.quota.maxPayloadUnits then
              let inbRec : InboundRecord :=
                { rootSubmitter := rootPrin
                  forwarders := []
                  quotaSender := rootPrin
                  allowUpstreamForward := allowFwd
                  reqPrims := dedup reqPrims
                  payload := payload
                  vis := visAsk
                  writeEpoch := sstInb.scopeEpoch + 1
                  isOpen := true
                  replies := [] }
              some ([.evInboundSubmitted sstInb.homeLog nstTgt.inbScope rootPrin reqId inbRec], 0)
            else none
        | _, _ => none

  | .opForwardInbound vMid pQSender origId vUp newId =>
    if scopeRecNode?.isSome then none
    else
      match M.nodeState vMid, M.nodeState vUp with
      | some nstMid, some nstUp =>
        match M.scopeState nstMid.inbScope, M.scopeState nstMid.expScope, M.scopeState nstUp.inbScope,
              capAtScope nstMid.inbScope with
        | some sstMidInb, some sstMidExp, some sstUpInb, some cMid =>
          let maxVisUp? :=
            match mapLookup vUp cMid.emitAskCaps with
            | some mv => some mv
            | none =>
              match capAtScope nstUp.inbScope with
              | some cUp => mapLookup vUp cUp.emitAskCaps
              | none => none
          match mapLookup (pQSender, origId) sstMidInb.inbox, maxVisUp? with
          | some orig, some maxVisUp =>
            let isDeclaredDep := sstMidExp.deps.any (fun (vDep, _) => vDep == vUp)
            let consentOrDeclass : Bool :=
              if Visibility.isPublic orig.vis || isDirectHuman then true
              else
                orig.allowUpstreamForward ||
                decide ((nstMid.inbScope, DeclassTarget.toInbox vUp) ∈ cMid.declassifyEdges)
            let revokedOnUp : Bool :=
              match chain? with
              | none => false
              | some C =>
                C.any fun lid =>
                  match mapLookup lid sstUpInb.linkSlices with
                  | some sl => sl.revokedOnScope
                  | none => false
            if !orig.isOpen || !(vMid ∈ cMid.triageNodes) || !Visibility.le orig.vis maxVisUp ||
               revokedOnUp || !isDeclaredDep || !consentOrDeclass || !checkReactiveTaint (.toInbox vUp) then none
            else if (mapLookup (rootPrin, newId) sstUpInb.inbox).isSome then none
            else
              let nOpen := openInboundCount sstUpInb rootPrin
              let actualSize := payloadSize orig.payload
              if withinBound (nOpen + 1) sstUpInb.quota.maxOpenPerSender &&
                 withinBound actualSize sstUpInb.quota.maxPayloadUnits then
                let fwdRec : InboundRecord :=
                  { rootSubmitter := orig.rootSubmitter
                    forwarders := setInsert rootPrin orig.forwarders
                    quotaSender := rootPrin
                    allowUpstreamForward := orig.allowUpstreamForward
                    reqPrims := orig.reqPrims
                    payload := orig.payload
                    vis := orig.vis
                    writeEpoch := sstUpInb.scopeEpoch + 1
                    isOpen := true
                    replies := [] }
                some ([.evInboundSubmitted sstUpInb.homeLog nstUp.inbScope rootPrin newId fwdRec], 0)
              else none
          | _, _ => none
        | _, _, _, _ => none
      | _, _ => none

  | .opClarifyInbound vTgt pQSender reqId newReqPrims newPayload =>
    if !isDirectHuman || scopeRecNode?.isSome then none
    else
      match M.nodeState vTgt with
      | none => none
      | some nstTgt =>
        match M.scopeState nstTgt.inbScope with
        | none => none
        | some sstInb =>
          match mapLookup (pQSender, reqId) sstInb.inbox with
          | none => none
          | some rec =>
            if rec.isOpen && (rec.rootSubmitter == rootPrin) &&
               withinBound (payloadSize newPayload) sstInb.quota.maxPayloadUnits then
              some ([.evInboundClarified sstInb.homeLog nstTgt.inbScope pQSender reqId newReqPrims newPayload], 0)
            else none

  | .opTriageInbound vTgt pQSender reqId triClass closeFlag =>
    if scopeRecNode?.isSome then none
    else
      match M.nodeState vTgt with
      | none => none
      | some nstTgt =>
        match M.scopeState nstTgt.inbScope, capAtScope nstTgt.inbScope with
        | some sstInb, some cEff =>
          if !(vTgt ∈ cEff.triageNodes) || !checkReactiveTaint (.toScope nstTgt.inbScope) then none
          else
            match mapLookup (pQSender, reqId) sstInb.inbox with
            | none => none
            | some rec =>
              if !rec.isOpen then none
              else
                let pSub := rec.rootSubmitter
                let witnessOk : Bool :=
                  match triClass with
                  | .cat1 ptrs =>
                    (!ptrs.isEmpty) && checkCat1Pointers cfg M vTgt pSub ptrs
                  | .cat2 _ foundPtrs watchPtr? =>
                    let primsInFloor := subsetOf rec.reqPrims cfg.uDep
                    let foundOk := checkCat1Pointers cfg M vTgt pSub foundPtrs
                    let watchOk :=
                      match watchPtr? with
                      | none => true
                      | some (σW, _) =>
                        match M.scopeState σW with
                        | some sstW =>
                          (sstW.owner == vTgt) && (checkScopeRead cfg M (.root pSub) none σW).isSome
                        | none => false
                    primsInFloor && foundOk && watchOk
                  | .cat3 uObs =>
                    decide (uObs ∈ rec.reqPrims) && (!decide (uObs ∈ cfg.uDep))
                if witnessOk then
                  let eWrite := sstInb.scopeEpoch + 1
                  let entry : TriageEntry :=
                    { responderRoot := rootPrin
                      triClass := triClass
                      replyEpoch := eWrite
                      closedAsk := closeFlag }
                  let wEvs := emitWatchEventsForWrite cfg M nstTgt.inbScope ⟨reqId.val⟩ eWrite hopOrigin
                  some (.evInboundTriaged sstInb.homeLog nstTgt.inbScope pQSender reqId entry :: wEvs, 0)
                else none
        | _, _ => none

  | .opProposePromotion vTgt propId bundle =>
    if scopeRecNode?.isSome || bundle.isEmpty then none
    else
      match M.nodeState vTgt with
      | none => none
      | some nstTgt =>
        match M.scopeState nstTgt.expScope, capAtScope nstTgt.inbScope with
        | some sstExp, some cInb =>
          let canPropose :=
            (mapLookup vTgt cInb.emitAskCaps).isSome ||
            (match capAtScope nstTgt.expScope with
             | some cExp => decide (nstTgt.expScope ∈ cExp.managePolicyScopes)
             | none => false)
          let allDigestsReadable := bundle.all (fun (_, d) => canReadDigest cfg M caller chain? d)
          if canPropose && (mapLookup propId sstExp.proposals).isNone &&
             allDigestsReadable && checkReactiveTaint (.toScope nstTgt.expScope) then
            let prop : PromoProposal :=
              { proposer := rootPrin
                target := vTgt
                bundle := bundle
                approvals := []
                passedChecks := []
                committed := false }
            some ([.evProposePromo sstExp.homeLog nstTgt.expScope propId prop], 0)
          else none
        | _, _ => none

  | .opRecordPromoCheck vTgt propId expectedBundle chk =>
    if scopeRecNode?.isSome then none
    else
      match M.nodeState vTgt with
      | none => none
      | some nstTgt =>
        match M.scopeState nstTgt.expScope, capAtScope nstTgt.expScope with
        | some sstExp, some cExp =>
          match mapLookup propId sstExp.proposals with
          | some prop =>
            if (!prop.committed) && (nstTgt.expScope ∈ cExp.managePolicyScopes) &&
               (prop.bundle == expectedBundle) &&
               bundle.allReadable cfg M caller chain? prop.bundle &&
               checkReactiveTaint (.toScope nstTgt.expScope) then
              some ([.evRecordPromoCheck sstExp.homeLog nstTgt.expScope propId chk], 0)
            else none
          | none => none
        | _, _ => none

  | .opApprovePromotion vTgt propId expectedBundle =>
    if !isDirectHuman || scopeRecNode?.isSome then none
    else
      match M.nodeState vTgt with
      | none => none
      | some nstTgt =>
        match M.scopeState nstTgt.expScope with
        | none => none
        | some sstExp =>
          match mapLookup propId sstExp.proposals with
          | some prop =>
            if (!prop.committed) && decide (rootPrin ∈ sstExp.admins) &&
               (prop.bundle == expectedBundle) &&
               (prop.bundle.all fun (_, d) => canReadDigest cfg M caller chain? d) &&
               checkReactiveTaint (.toScope nstTgt.expScope) then
              some ([.evApprovePromo sstExp.homeLog nstTgt.expScope propId rootPrin], 0)
            else none
          | none => none

  | .opCommitPromotion vTgt propId payloads =>
    if scopeRecNode?.isSome then none
    else
      match M.nodeState vTgt with
      | none => none
      | some nstTgt =>
        match M.scopeState nstTgt.expScope, capAtScope nstTgt.expScope with
        | some sstExp, some cExp =>
          match mapLookup propId sstExp.proposals with
          | none => none
          | some prop =>
            if prop.committed || !(nstTgt.expScope ∈ cExp.managePolicyScopes) ||
               !checkReactiveTaint (.toScope nstTgt.expScope) then none
            else
              let activeAdminApprovals :=
                (dedup (setInter prop.approvals sstExp.admins)).length
              let quorumOk := decide (activeAdminApprovals ≥ sstExp.quorum)
              let checksOk := subsetOf sstExp.requiredChecks prop.passedChecks
              if !quorumOk || !checksOk then none
              else
                match transClosure cfg M vTgt caller chain? prop.bundle payloads with
                | none => none
                | some (aClos, kExt) =>
                  let ePromo := sstExp.scopeEpoch + 1
                  let wEvs := prop.bundle.flatMap fun (kB, _) =>
                    emitWatchEventsForWrite cfg M nstTgt.expScope kB ePromo hopOrigin
                  some (.evCommitPromo sstExp.homeLog nstTgt.expScope propId prop.bundle aClos kExt :: wEvs, 0)
        | _, _ => none

  | .opSubscribeWatch subId agent vWatch watchChain σSrc kSrc =>
    if scopeRecNode?.isSome then none
    else
      match M.nodeState vWatch, M.scopeState σSrc with
      | some nstWatch, some sstSrc =>
        match capAtScope nstWatch.privScope with
        | none => none
        | some cWatch =>
          let subExists := (mapLookup subId sstSrc.watchSubs).isSome
          let liveWatchRead := (checkScopeRead cfg M (.agent agent) (some watchChain) σSrc).isSome
          let curCount := watchSubCountForOwner sstSrc rootPrin
          if (!subExists) && (nstWatch.privScope ∈ cWatch.managePolicyScopes) &&
             liveWatchRead && withinBound (curCount + 1) sstSrc.watchQuota &&
             checkReactiveTaint (.toScope σSrc) then
            let sub : WatchSub :=
              { subId := subId
                owner := rootPrin
                agent := agent
                watchNode := vWatch
                watchChain := watchChain
                srcScope := σSrc
                srcKey := kSrc }
            some ([.evSubscribeWatch sstSrc.homeLog σSrc sub], 0)
          else none
      | _, _ => none

  | .opUnsubscribeWatch σSrc subId =>
    if scopeRecNode?.isSome then none
    else
      match M.scopeState σSrc, capAtScope σSrc with
      | some sstSrc, some cSrc =>
        match mapLookup subId sstSrc.watchSubs with
        | none => none
        | some sub =>
          let canRemove := (sub.owner == rootPrin) || decide (σSrc ∈ cSrc.managePolicyScopes)
          if canRemove && checkReactiveTaint (.toScope σSrc) then
            some ([.evUnsubscribeWatch sstSrc.homeLog σSrc subId], 0)
          else none
      | _, _ => none
where
  bundle.allReadable (cfg : Config) (M : MatState) (caller : ActorId)
      (chain? : Option (List DelegationId)) (b : List (SymbolKey × Digest)) : Bool :=
    b.all (fun (_, d) => canReadDigest cfg M caller chain? d)

/-- Execute an `ArtifactMicroOp` inside an active `InvCtx` (`M18`). -/
def execArtifactMicroOp (s : State) (ℓHost : LogId) (σHost : ScopeId) (ctx : InvCtx)
    (mop : ArtifactMicroOp) : Option (List CommittedEvent) :=
  let cfg := s.cfg
  let M := s.mat
  let hLive (σ : ScopeId) : Option CapMask :=
    match liveAuthOnScope cfg M ctx.caller ctx.chain? σ with
    | some (_, cLive) => some (CapMask.meet ctx.cap cLive)
    | none => none
  let checkFrameTaint (dst : DeclassTarget) : Bool :=
    ctx.taintedBy.all fun σSrc =>
      match dst with
      | .toScope σDst =>
        if σSrc == σDst then true
        else
          match hLive σSrc with
          | some hS => decide ((σSrc, dst) ∈ hS.declassifyEdges)
          | none => false
      | _ =>
        match hLive σSrc with
        | some hS => decide ((σSrc, dst) ∈ hS.declassifyEdges)
        | none => false
  match mop with
  | .mopRead σ k dstReg =>
    match hLive σ, checkScopeRead cfg M ctx.caller ctx.chain? σ, M.scopeState σ with
    | some hS, some eMin, some sst =>
      if !(σ ∈ hS.readScopes) then none
      else
        let newTaints :=
          if Visibility.isPublic sst.vis then ctx.taintedBy
          else setInsert σ ctx.taintedBy
        let readVal : Value :=
          match mapLookup k sst.data with
          | some (v, ew) => if decide (ew ≥ eMin) then .valSome v else .valNone
          | none => .valNone
        let newBuf := mapSet dstReg readVal ctx.readBuf
        some [.evFrameStep ℓHost σHost ctx.invId newBuf newTaints]
    | _, _, _ => none

  | .mopWrite σDst k expr =>
    match hLive σDst, M.scopeState σDst with
    | some hD, some sstDst =>
      if (σDst ∈ hD.writeScopes) && checkFrameTaint (.toScope σDst) then
        let outVal := evalExpr expr ctx.readBuf
        let eWrite := sstDst.scopeEpoch + 1
        let wEvs := emitWatchEventsForWrite cfg M σDst k eWrite (.artifactOp ctx.hopBudget)
        some (.evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy ::
              .evDataWrite sstDst.homeLog σDst k outVal :: wEvs)
      else none
    | _, _ => none

  | .mopEmitAsk vTgt reqId reqPrims visAskRaw allowFwd expr =>
    match M.nodeState vTgt with
    | none => none
    | some nstTgt =>
      let maxVis? : Option Visibility :=
        match hLive nstTgt.inbScope with
        | some hI => mapLookup vTgt hI.emitAskCaps
        | none => none
      match M.scopeState nstTgt.inbScope, maxVis? with
      | some sstInb, some maxVis =>
        let visAsk := visAskRaw.norm
        -- Taint check runs strictly BEFORE evaluating `expr` or quota (`M18.3`)
        if !Visibility.le visAsk maxVis || !checkFrameTaint (.toInbox vTgt) then none
        else if (mapLookup (ctx.rootPrin, reqId) sstInb.inbox).isSome then none
        else
          let outVal := evalExpr expr ctx.readBuf
          let nOpen := openInboundCount sstInb ctx.rootPrin
          let actualSize := payloadSize outVal
          if withinBound (nOpen + 1) sstInb.quota.maxOpenPerSender &&
             withinBound actualSize sstInb.quota.maxPayloadUnits then
            let inbRec : InboundRecord :=
              { rootSubmitter := ctx.rootPrin
                forwarders := []
                quotaSender := ctx.rootPrin
                allowUpstreamForward := allowFwd
                reqPrims := dedup reqPrims
                payload := outVal
                vis := visAsk
                writeEpoch := sstInb.scopeEpoch + 1
                isOpen := true
                replies := [] }
            some [ .evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy
                 , .evInboundSubmitted sstInb.homeLog nstTgt.inbScope ctx.rootPrin reqId inbRec ]
          else none
      | _, _ => none

  | .mopExternalIO reqId σDst prim expr =>
    if M.reqIdUsed cfg reqId then none
    else
      match M.scopeState σDst, hLive σDst with
      | some sstDst, some hD =>
        if decide (prim ∈ hD.extIOPrims) && decide (prim ∈ cfg.uDep) &&
           decide (σDst ∈ hD.writeScopes) && checkFrameTaint (.toExtIO prim) &&
           checkFrameTaint (.toScope σDst) then
          let outVal := evalExpr expr ctx.readBuf
          let oHops := if ctx.hopBudget ≥ 1 then ctx.hopBudget - 1 else 0
          let req : ScopeBoundaryReq :=
            { reqId := reqId
              dstScope := σDst
              prim := prim
              params := outVal
              originHops := oHops
              fulfilled := false
              outcome? := none }
          some [ .evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy
               , .evScopeBoundaryReq sstDst.homeLog σDst req ]
        else none
      | _, _ => none

  | .mopDelegate spec =>
    match execCoreOp s ctx.caller ctx.rootPrin ctx.chain? hLive false none none
        (.artifactOp ctx.hopBudget) (.opCreateDelegation spec) with
    | some (evs, _) =>
      if checkFrameTaint (.toScope σHost) &&
         (spec.scopeCapMap.all fun (σ, _) => checkFrameTaint (.toScope σ)) then
        some (.evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy :: evs)
      else none
    | none => none

  | .mopManagePolicy σ patch =>
    match patch with
    | .setEnrollPolicy _ => none
    | .setCascadeSteps _ => none
    | _ =>
      match M.scopeState σ, hLive σ with
      | some sst, some hS =>
        if (σ ∈ hS.managePolicyScopes) && checkFrameTaint (.toScope σ) then
          some [ .evFrameStep ℓHost σHost ctx.invId ctx.readBuf ctx.taintedBy
               , .evManagePolicy sst.homeLog σ patch ]
        else none
      | _, _ => none

  | .mopMutateAuthBinding _ _ => none
  | .mopRecoverNode _ _ _ => none
  | .mopForgeObservation _ _ _ => none

def verifyDirectPrinAuth (cfg : Config) (M : MatState) (p : PrincipalId)
    (auth : PrinProof) (op : CoreOp) : Option (List CommittedEvent) :=
  if !(p ∈ M.activePrincipals cfg) then none
  else
    match M.prinState cfg p, auth with
    | some pst, .activeSess tok =>
      match mapLookup tok pst.sessions with
      | some expAt => if decide (M.clock cfg < expAt) then some [] else none
      | none => none
    | some pst, .bootSig pk sig =>
      if decide (CredRule.bootKey pk ∈ pst.authBinding) &&
         verifySig pk (.msgBoot p pst.prinNonce op) sig then
        some [.evIncPrinNonce (prinLog p) p]
      else none
    | _, _ => none

def verifySponsorPrinAuth (cfg : Config) (M : MatState) (pSp : PrincipalId)
    (auth : PrinProof) (vTarget : NodeId) (pNew : PrincipalId) : Option (List CommittedEvent) :=
  if !(pSp ∈ M.activePrincipals cfg) then none
  else
    match M.prinState cfg pSp, auth with
    | some pst, .activeSess tok =>
      match mapLookup tok pst.sessions with
      | some expAt => if decide (M.clock cfg < expAt) then some [] else none
      | none => none
    | some pst, .bootSig pk sig =>
      if decide (CredRule.bootKey pk ∈ pst.authBinding) &&
         verifySig pk (.msgEnrollSponsor pSp pst.prinNonce vTarget pNew) sig then
        some [.evIncPrinNonce (prinLog pSp) pSp]
      else none
    | _, _ => none

/- @tracks M14 -> [C1, P6, P7, P8] -/
/- @tracks M15 -> [C2, P3, P6, P7, P8, P10, P30] -/
/- @tracks M17 -> [C3, P8, P27, P28, P29] -/
/- @tracks M18 -> [P2, P11, P12, P13, P22, P27] -/
/- @tracks M19 -> [C1, P6, P7, P13, P27] -/
/- @tracks M20 -> [C2, P11, P20, P21, P22, P23] -/
/- @tracks M21 -> [C2, P14, P20, P21, P24, P25, P28] -/
/- @tracks M22 -> [C2, P11, P20, P21, P26, P28] -/
/- @tracks M23 -> [C2, C3, P8, P11, P20, P27, P28, P29] -/
def step (s : State) (lbl : Label) : Option State :=
  let cfg := s.cfg
  let M := s.mat
  match lbl with
  | .lblEnrollPrincipal pNew initBind pkPrec sigSelf sponsor? =>
    if decide (pNew ∈ M.activePrincipals cfg) then none
    else if !verifySig pkPrec (.msgEnroll pNew initBind pkPrec) sigSelf then none
    else
      let sponsorEvs? : Option (List CommittedEvent) :=
        match (M.bnd cfg).enrollPolicy with
        | .openSelfEnrollment => some []
        | .stewardSponsored σS =>
          match sponsor?, M.scopeState σS with
          | some (pSp, spProof), some sstS =>
            if !(pSp ∈ sstS.admins) then none
            else verifySponsorPrinAuth cfg M pSp spProof sstS.owner pNew
          | _, _ => none
      match sponsorEvs? with
      | none => none
      | some spEvs =>
        some (commitEvents s (spEvs ++
          [ .evBndEnroll bndLog pNew
          , .evInitPrincipal (prinLog pNew) pNew initBind pkPrec ]))

  | .lblAuthInit reqId p dVer iss sub extProof pkEph sigInit =>
    if !(p ∈ M.activePrincipals cfg) || M.reqIdUsed cfg reqId then none
    else if !verifySig pkEph (.msgAuthInit reqId p dVer iss sub pkEph) sigInit then none
    else if !decide ((dVer, iss, sub) ∈ resolvedExtClaims cfg M p) then none
    else
      let verArt? := M.allScopes.findSome? fun (_, sst) =>
        match mapLookup dVer sst.scopeArtifacts with
        | some (art, _) => if art.kind == .verifier then some art else none
        | none => none
      match verArt? with
      | none => none
      | some verArt =>
        if !subsetOf verArt.reqPrims cfg.uDep then none
        else
          match verArt.reqPrims.find? (fun u => decide (u ∈ cfg.uDep)) with
          | none => none
          | some uIO =>
            let ch : PendingAuthChallenge :=
              { reqId := reqId
                targetPrin := p
                uIO := uIO
                dVer := dVer
                iss := iss
                sub := sub
                extProof := extProof
                pkEph := pkEph
                expiresAt := M.clock cfg + cfg.authTTL
                status := .waitingObs }
            some (commitEvents s [.evAuthReq bndLog ch])

  | .lblAuthComplete p reqId tokNew sigEph =>
    match mapLookup reqId (M.bnd cfg).pendingAuth, M.prinState cfg p with
    | some ch, some pst =>
      if (ch.targetPrin == p) && (ch.status == .verified) &&
         decide (M.clock cfg < ch.expiresAt) &&
         (mapLookup tokNew pst.sessions).isNone &&
         verifySig ch.pkEph (.msgAuthDone p reqId tokNew) sigEph &&
         decide ((ch.dVer, ch.iss, ch.sub) ∈ resolvedExtClaims cfg M p) then
        some (commitEvents s
          [ .evAuthConsumed bndLog reqId
          , .evSessionMinted (prinLog p) p tokNew (M.clock cfg + cfg.sessTTL) ])
      else none
    | _, _ => none

  | .lblPrincipal p auth op =>
    match auth with
    | .prinRecSig pkPrec sig =>
      match op, M.prinState cfg p with
      | .opRecoverPrincipal newRules newPkPrec, some pst =>
        if decide (p ∈ M.activePrincipals cfg) &&
           (pkPrec == pst.prinRecKey) &&
           verifySig pkPrec (.msgPrinRec p pst.prinNonce newRules newPkPrec) sig then
          some (commitEvents s
            [ .evIncPrinNonce (prinLog p) p
            , .evRecoverPrincipal (prinLog p) p newRules newPkPrec ])
        else none
      | _, _ => none

    | .scopeRecSig v pkRec sig =>
      match M.nodeState v with
      | none => none
      | some nst =>
        if decide (v ∈ M.activeNodes) &&
           (mapLookup nst.homeLog M.streams).isSome &&
           decide ((p, pkRec) ∈ nst.recoveryAnchors) &&
           verifySig pkRec (.msgScopeRec v nst.recoveryEpoch op) sig then
          let recCap := recoveryMaskForNode M v
          let capFn (σ : ScopeId) : Option CapMask :=
            if σ ∈ M.nodeScopes v then some recCap else none
          match execCoreOp s (.root p) p none capFn true (some v) none .directOrDelegated op with
          | some (opEvs, _) =>
            some (commitEvents s (.evIncRecoveryEpoch nst.homeLog v :: opEvs))
          | none => none
        else none

    | _ =>
      match verifyDirectPrinAuth cfg M p auth op with
      | none => none
      | some authEvs =>
        let capFn (σ : ScopeId) : Option CapMask := some (rootAuthOnScope cfg M p σ)
        match execCoreOp s (.root p) p none capFn true none none .directOrDelegated op with
        | some (opEvs, _) => some (commitEvents s (authEvs ++ opEvs))
        | none => none

  | .lblDelegated a chain sess op =>
    if !verifyAgentAuth cfg M a sess (.msgAgentOp a (match M.agentState cfg a with | some ast => ast.agentNonce | none => 0) chain op) then
      none
    else
      match mapLookup (agentLog a) M.streams with
      | none => none
      | some stAg =>
        match mapLookup a stAg.agents with
        | none => none
        | some ast =>
          if chain.isEmpty || !noDupList chain || decide (ast.agentFuel < 1) then none
          else
            match chain with
            | [] => none
            | firstId :: _ =>
              match M.findLinkCore firstId with
              | none => none
              | some firstCore =>
                match firstCore.delegator with
                | .agent _ => none
                | .root p0 =>
                  let capFn : ScopeId → Option CapMask :=
                    chainRootCapFn cfg M a p0 chain
                  let allLinkCores? : Option (List LinkCore) :=
                    collectActiveLinkCores cfg M chain
                  match allLinkCores?, execCoreOp s (.agent a) p0 (some chain) capFn false none none .directOrDelegated op with
                  | some lcs, some (opEvs, extraFuel) =>
                    let totalCost := 1 + extraFuel
                    if decide (ast.agentFuel < totalCost) then none
                    else
                      let trigEvs := lcs.map fun lc =>
                        CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id
                      some (commitEvents s
                        ( [ .evIncAgentNonce (agentLog a) a
                          , .evSpendAgentFuel (agentLog a) a totalCost ] ++ trigEvs ++ opEvs ))
                  | _, _ => none

  | .lblAgentRevoke a sess σ? targetLinkId =>
    let curNonce := match M.agentState cfg a with | some ast => ast.agentNonce | none => 0
    if !verifyAgentAuth cfg M a sess (.msgAgentRevoke a curNonce σ? targetLinkId) then none
    else
      match mapLookup (agentLog a) M.streams with
      | none => none
      | some stAg =>
        match mapLookup a stAg.agents with
        | none => none
        | some ast =>
          if decide (ast.agentFuel < 1) then none
          else
            match M.findLinkCore targetLinkId with
            | none => none
            | some lc =>
              let authorized :=
                (lc.delegator == .agent a) || isLinkAncestorActor M (.agent a) targetLinkId
              if !authorized then none
              else
                match σ? with
                | some σ =>
                  if !decide (σ ∈ lc.scopes) then none
                  else
                    match M.scopeState σ with
                    | some sst =>
                      some (commitEvents s
                        [ .evIncAgentNonce (agentLog a) a
                        , .evSpendAgentFuel (agentLog a) a 1
                        , .evScopeLinkRevoke sst.homeLog σ targetLinkId ])
                    | none => none
                | none =>
                  let scEvs := lc.scopes.filterMap fun σ =>
                    match M.scopeState σ with
                    | some sst => some (CommittedEvent.evScopeLinkRevoke sst.homeLog σ targetLinkId)
                    | none => none
                  some (commitEvents s
                    ( [ .evIncAgentNonce (agentLog a) a
                      , .evSpendAgentFuel (agentLog a) a 1
                      , .evLinkGlobalRevoked (actorLog lc.delegatee) lc.delegatee targetLinkId ] ++ scEvs ))

  | .lblReactive evId a chainAct sess rop =>
    let curNonce := match M.agentState cfg a with | some ast => ast.agentNonce | none => 0
    if !verifyAgentAuth cfg M a sess (.msgAgentReactive a curNonce evId chainAct rop) then none
    else
      match mapLookup (agentLog a) M.streams, M.findWatchEvent evId with
      | some stAg, some (ℓSrc, σSrc, wev) =>
        match mapLookup a stAg.agents, M.scopeState σSrc with
        | some ast, some sstSrc =>
          if wev.consumed || decide (evId ∈ sstSrc.consumedWatchIds) ||
             (wev.agent != a) || decide (wev.hopsRem < 1) ||
             decide (ast.agentFuel < 1) || chainAct.isEmpty || !noDupList chainAct then none
          else
            match evalChain cfg M (.agent a) wev.watchChain σSrc,
                  checkScopeRead cfg M (.agent a) (some wev.watchChain) σSrc with
            | some (pWatch, _, _), some eMinWatch =>
              if decide (wev.writeEpoch < eMinWatch) then none
              else
                let capFn : ScopeId → Option CapMask :=
                  chainRootCapFn cfg M a pWatch chainAct
                let allActCores? : Option (List LinkCore) :=
                  collectActiveLinkCores cfg M chainAct
                let firstRootMatches : Bool :=
                  match chainAct with
                  | [] => false
                  | firstId :: _ =>
                    match M.findLinkCore firstId with
                    | some fc => fc.delegator == .root pWatch
                    | none => false
                let taintOpt : Option ScopeId :=
                  reactiveTaintOpt sstSrc σSrc
                if !firstRootMatches then none
                else
                  match allActCores?,
                        execCoreOp s (.agent a) pWatch (some chainAct) capFn false none
                          taintOpt (.reactive wev.hopsRem) rop with
                  | some lcs, some (opEvs, extraFuel) =>
                    let totalCost := 1 + extraFuel
                    if decide (ast.agentFuel < totalCost) then none
                    else
                      let trigEvs := lcs.map fun lc =>
                        CommittedEvent.evLinkTriggerInc (actorLog lc.delegatee) lc.delegatee lc.id
                      some (commitEvents s
                        ( [ .evIncAgentNonce (agentLog a) a
                          , .evSpendAgentFuel (agentLog a) a totalCost
                          , .evWatchConsumed ℓSrc σSrc evId ] ++ trigEvs ++ opEvs ))
                  | _, _ => none
            | _, _ => none
        | _, _ => none
      | _, _ => none

  | .lblArtifactOp invId mop =>
    match M.findOpenFrame invId with
    | none => none
    | some (ℓHost, σHost, ctx) =>
      match mapLookup ℓHost M.streams with
      | none => none
      | some stHost =>
        match mapLookup σHost stHost.scopes with
        | none => none
        | some sstHost =>
          if (ctx.invId != invId) || (mapLookup invId sstHost.invFrames != some ctx) ||
             decide (ctx.frameFuel < 1) then none
          else
            match execArtifactMicroOp s ℓHost σHost ctx mop with
            | some evs => some (commitEvents s evs)
            | none => none

  | .lblBoundary bev =>
    match bev with
    | .clockTick bseal tNew =>
      if verifyBoundarySeal cfg.kBnd (.msgClockTick tNew) bseal &&
         decide (tNew > M.clock cfg) then
        some (commitEvents s [.evClockTick bndLog tNew])
      else none

    | .boundaryObs bseal reqId prim outcome =>
      if !decide (prim ∈ cfg.uDep) ||
         !verifyBoundarySeal cfg.kBnd (.msgBoundaryObs reqId prim outcome) bseal then none
      else
        match mapLookup reqId (M.bnd cfg).pendingAuth with
        | some ch =>
          if (ch.status != .waitingObs) || (ch.uIO != prim) then none
          else
            match outcome with
            | .authVerified dVer iss sub pkEph =>
              if (dVer == ch.dVer) && (iss == ch.iss) && (sub == ch.sub) && (pkEph == ch.pkEph) &&
                 verifySig (cfg.extClaimKey iss sub) (.msgExtClaim dVer iss sub pkEph) ch.extProof then
                some (commitEvents s [.evAuthObsVerified bndLog reqId])
              else none
            | .authFailed =>
              some (commitEvents s [.evAuthObsFailed bndLog reqId])
            | .dataResult _ => none
        | none =>
          match M.findScopeBoundaryReq reqId with
          | some (ℓDst, σDst, sreq) =>
            if sreq.fulfilled || (sreq.prim != prim) then none
            else
              match outcome, M.scopeState σDst with
              | .dataResult payload, some _ =>
                some (commitEvents s [.evScopeBoundaryObs ℓDst σDst reqId payload])
              | _, _ => none
          | none => none

/-! ## `M24` · Pure Authoritative-Epoch Scope Read, Inbound Read, & Self-Knowledge Evaluators -/

/- @tracks M24 -> [C1, C3, P9, P10, P14, P15, P16, P19, P21, P22, P29] -/
def evalRead (s : State) (α : ActorId) (chain? : Option (List DelegationId))
    (σ : ScopeId) (_staleEpochHint? : Option Nat := none) :
    Option (List (SymbolKey × (Value × Nat))) :=
  match checkScopeRead s.cfg s.mat α chain? σ, s.mat.scopeState σ with
  | some eMin, some sst =>
    some (sst.data.filter fun (_, (_, ew)) => decide (ew ≥ eMin))
  | _, _ => none

/- @tracks M24 -> [C1, C3, P9, P10, P14, P15, P16, P19, P21, P22, P29] -/
def evalReadBoundaryObs (s : State) (α : ActorId) (chain? : Option (List DelegationId))
    (σ : ScopeId) : Option (List (ReqId × (Value × Nat))) :=
  match checkScopeRead s.cfg s.mat α chain? σ, s.mat.scopeState σ with
  | some eMin, some sst =>
    some (sst.boundaryObs.filter fun (_, (_, ew)) => decide (ew ≥ eMin))
  | _, _ => none

/- @tracks M24 -> [C1, C3, P9, P10, P14, P15, P16, P19, P21, P22, P29] -/
def evalReadInbound (s : State) (α : ActorId) (chain? : Option (List DelegationId))
    (vTgt : NodeId) (pQSender : PrincipalId) (reqId : InboundId) : Option InboundRecord :=
  match s.mat.nodeState vTgt with
  | none => none
  | some nstTgt =>
    match s.mat.scopeState nstTgt.inbScope, liveAuthOnScope s.cfg s.mat α chain? nstTgt.inbScope with
    | some sstInb, some (p0, cEff) =>
      match mapLookup (pQSender, reqId) sstInb.inbox with
      | none => none
      | some rec =>
        let subLineage := setInsert rec.rootSubmitter rec.forwarders
        let visOk := visAllows rec.vis sstInb.admins subLineage p0
        let hasTriage := decide (vTgt ∈ cEff.triageNodes)
        match α, chain? with
        | .root _, none =>
          if visOk then some rec
          else if hasTriage then
            match checkScopeRead s.cfg s.mat (.root p0) none nstTgt.inbScope with
            | some eMin => if decide (rec.writeEpoch ≥ eMin) then some rec else none
            | none => none
          else none
        | .agent a, some C =>
          match checkScopeRead s.cfg s.mat (.agent a) (some C) nstTgt.inbScope with
          | some eMin =>
            if (hasTriage || visOk) && decide (rec.writeEpoch ≥ eMin) then some rec
            else none
          | none => none
        | _, _ => none
    | _, _ => none

/-- Pure dependency-graph DFS collecting all reachable dependency back-edges (`M6`, `M24`),
    independent of whether any symbol key is locally bound in `snap.ov`. -/
def collectDepCycleDiags (cfg : Config) (M : MatState) (α : ActorId)
    (chain? : Option (List DelegationId)) (fuel : Nat) (v : NodeId) (t : Nat)
    (ancestors : List NodeId) (visited : List (NodeId × Nat)) :
    List CycleDiag × List (NodeId × Nat) :=
  match fuel with
  | 0 => ([], visited)
  | fuel' + 1 =>
    match M.nodeState v with
    | none => ([], visited)
    | some nst =>
      match M.scopeState nst.expScope with
      | none => ([], visited)
      | some sst =>
        if decide (t > sst.scopeEpoch) then ([], visited)
        else
          match checkScopeRead cfg M α chain? nst.expScope, mapLookup t sst.expSnaps with
          | some _, some snap =>
            snap.deps.foldl (fun (diagsAcc, visAcc) (vUp, mode) =>
              match mode with
              | .pinKeyDigest _ _ => (diagsAcc, visAcc)
              | .track ch =>
                if vUp ∈ ancestors then
                  (diagsAcc ++ [.backEdge v vUp], visAcc)
                else
                  match M.nodeState vUp with
                  | none => (diagsAcc, visAcc)
                  | some nstUp =>
                    match M.scopeState nstUp.expScope with
                    | none => (diagsAcc, visAcc)
                    | some sstUp =>
                      match mapLookup ch sstUp.chanCursor with
                      | none => (diagsAcc, visAcc)
                      | some tUp =>
                        if (vUp, tUp) ∈ visAcc then
                          (diagsAcc, visAcc)
                        else
                          let (dUp, visNext) :=
                            collectDepCycleDiags cfg M α chain? fuel' vUp tUp
                              (vUp :: ancestors) ((vUp, tUp) :: visAcc)
                          (diagsAcc ++ dUp, visNext)
              | .pinSnap t0 =>
                if vUp ∈ ancestors then
                  (diagsAcc ++ [.backEdge v vUp], visAcc)
                else
                  match M.nodeState vUp with
                  | none => (diagsAcc, visAcc)
                  | some nstUp =>
                    match M.scopeState nstUp.expScope with
                    | none => (diagsAcc, visAcc)
                    | some sstUp =>
                      if decide (t0 ≤ sstUp.scopeEpoch) then
                        if (vUp, t0) ∈ visAcc then
                          (diagsAcc, visAcc)
                        else
                          let (dUp, visNext) :=
                            collectDepCycleDiags cfg M α chain? fuel' vUp t0
                              (vUp :: ancestors) ((vUp, t0) :: visAcc)
                          (diagsAcc ++ dUp, visNext)
                      else
                        (diagsAcc, visAcc)) ([], visited)
          | _, _ => ([], visited)

structure SelfKnowledgeReport where
  resolvedCatalog : List (SymbolKey × Digest)
  visibleDepSubgraph : List (NodeId × List (NodeId × DepEdgeMode) × List (ChannelId × Nat))
  cycleDiagnostics : List CycleDiag
  deployedPrims : List PrimId
  deriving DecidableEq, Repr, Inhabited

/- @tracks M24 -> [C1, C3, P9, P10, P14, P15, P16, P19, P21, P22, P29] -/
def evalSelfKnowledge (s : State) (α : ActorId) (chain? : Option (List DelegationId))
    (σStart : ScopeId) : Option SelfKnowledgeReport :=
  match checkScopeRead s.cfg s.mat α chain? σStart, s.mat.scopeState σStart with
  | some _, some sstStart =>
    let allCandidateKeys : List SymbolKey :=
      dedup (s.mat.allScopes.flatMap fun (σ, sst) =>
        if (checkScopeRead s.cfg s.mat α chain? σ).isSome then
          mapDom sst.ov ++ mapDom sst.anchoredClosure
        else [])
    let (cat, diags) :=
      allCandidateKeys.foldl (fun (cAcc, dAcc) k =>
        let (d?, ds) := resolve s.cfg s.mat α chain? σStart k
        let cNext := match d? with | some d => cAcc ++ [(k, d)] | none => cAcc
        (cNext, dedup (dAcc ++ ds))) ([], [])
    let maxFuel := s.mat.activeNodes.length + 1
    let graphDiags : List CycleDiag :=
      match sstStart.role with
      | .inb => []
      | .exp =>
        (collectDepCycleDiags s.cfg s.mat α chain? maxFuel sstStart.owner sstStart.scopeEpoch
          [sstStart.owner] [(sstStart.owner, sstStart.scopeEpoch)]).1
      | .priv =>
        match s.mat.nodeState sstStart.owner with
        | none => []
        | some nst =>
          match s.mat.scopeState nst.expScope with
          | none => []
          | some sstExp =>
            (collectDepCycleDiags s.cfg s.mat α chain? maxFuel sstStart.owner sstExp.scopeEpoch
              [sstStart.owner] [(sstStart.owner, sstExp.scopeEpoch)]).1
    let visibleGraph :=
      s.mat.activeNodes.filterMap fun v =>
        match s.mat.nodeState v with
        | none => none
        | some nst =>
          match checkScopeRead s.cfg s.mat α chain? nst.expScope, s.mat.scopeState nst.expScope with
          | some _, some sstExp => some (v, sstExp.deps, sstExp.chanCursor)
          | _, _ => none
    some { resolvedCatalog := cat
           visibleDepSubgraph := visibleGraph
           cycleDiagnostics := dedup (diags ++ graphDiags)
           deployedPrims := s.cfg.uDep }
  | _, _ => none

/-! ## Multi-Step Traces (`Steps`) & Reachability (`Reachable`) -/

def runTrace (s : State) : List Label → Option State
  | [] => some s
  | lbl :: rest =>
    match step s lbl with
    | some s' => runTrace s' rest
    | none => none

inductive Steps : State → List Label → State → Prop where
  | nil (s : State) : Steps s [] s
  | cons {s s1 s2 : State} {lbl : Label} {rest : List Label} :
      step s lbl = some s1 → Steps s1 rest s2 → Steps s (lbl :: rest) s2

def Reachable (cfg : Config) (s : State) : Prop :=
  cfg.valid = true ∧ ∃ trace : List Label, Steps (initState cfg) trace s

end Softland
