/-
  Waist1/Candidates/SliceCoalgebra.lean
  -----------------------------------------------------------------------------
  Candidate 2: `SliceCoalgebra` — The Universal View-Functor / Pure Log-Reading
  Machine for Softland Waist 1.

  Architectural Thesis:
  A lane has ZERO mutable derived state tables. Its entire semantic state
  (`AcceptedLog`) is strictly its append-only accepted act log plus immutable
  `(lane, genesis)` tag. Exterior mutable/erasable reality lives strictly in
  `(BlobMap, EmailMap)` beside the lines.

  Every observer and gate read factors through ONE static fiber classifier
  `actFiber : ActPayload → Option Fiber` and ONE universal view-slice functor
  `slice : Fiber → List StampedAct → List StampedAct`:
    - `Fiber.govAuth` : governance, bimodal permissions, keys, sign-ins, limits,
                        base rule delegations, releases, reactions
    - `Fiber.part p`  : facts (left-regular band `RowVal.over`), `:based-on`,
                        `:replaces`, stored `laneRule`s, per-part `indexFold`s,
                        per-(root-lender, `p`) quota counts, call-out intents

  The structural shell `sliceShell : SliceParams → W1System` is 100% Airtight
  G6-V2 pure (zero `ite`/`BEq`/`Nat.beq`/`Nat.ble`/`Bool.casesOn`/`Nat.sub`/
  `Nat.max`/`Nat.min`/domain guards), yielding 12 genuine Level-3 parametric
  theorems (including full live `baseDepot` deterministic replay!) plus clean
  Level-2 algebraic emergence across all remaining laws.

  Zero `sorry`, zero custom axioms, zero `noncomputable` in kernel, zero warnings.
  Lean 4.36.0 (`Init`/`Std` only).
-/
import Waist1.Courtroom.Judge

namespace Waist1.Candidates.SliceCoalgebra

open Waist1.Courtroom

/-! ===========================================================================
    SECTION 1 — PURE STRUCTURAL DATA STRUCTURES & UNIVERSAL SLICE FUNCTOR
    =========================================================================== -/

/-- Pure structurally-recursive `Nat`-indexed map over standard `List (Option α)`
    (zero `ite`/`BEq`/`Nat.beq`, zero custom inductive overhead). -/
abbrev NatMap (α : Type) := List (Option α)

def nmGet {α : Type} (m : NatMap α) (k : Nat) : Option α :=
  match m[k]? with
  | some v => v
  | none   => none

def nmPut {α : Type} (m : NatMap α) (k : Nat) (v : Option α) : NatMap α :=
  match k with
  | 0     => v :: m.tail
  | n + 1 => m.headD none :: nmPut m.tail n v

abbrev nmSet {α : Type} (m : NatMap α) (k : Nat) (x : α) : NatMap α := nmPut m k (some x)

abbrev nmDel {α : Type} (m : NatMap α) (k : Nat) : NatMap α := nmPut m k none

abbrev nmFold {α β : Type} (f : β → α → β) (m : NatMap α) (init : β) : β :=
  m.foldl (fun acc ox => match ox with | none => acc | some x => f acc x) init

abbrev nmAny {α : Type} (p : α → Bool) (m : NatMap α) : Bool :=
  m.any (fun ox => match ox with | none => false | some x => p x)

/-- Nested per-`(lane, part, digest)` erasable blob store (Laws 46–48). -/
abbrev BlobMap := NatMap (NatMap (NatMap Bytes))

def blobGet (b : BlobMap) (l : LaneId) (p : PartId) (d : Digest) : Option Bytes :=
  (nmGet b l).bind (fun pm => (nmGet pm p).bind (fun dm => nmGet dm d))

def blobPut (b : BlobMap) (l : LaneId) (p : PartId) (d : Digest) (v : Option Bytes) : BlobMap :=
  let pm := (nmGet b l).getD []
  let dm := (nmGet pm p).getD []
  nmSet b l (nmSet pm p (nmPut dm d v))

/-- A lane's ENTIRE semantic state: strictly its accepted act log + immutable tag.
    ZERO mutable derived tables! -/
structure AcceptedLog where
  lane    : LaneId
  genesis : PersonId × KeyId
  entries : List StampedAct
  deriving DecidableEq, Repr, Inhabited

/-- World state: append-only full logs, accepted-only lane states, causal
    base-point snapshot history, and the two exterior erasable stores. -/
structure WorldState where
  genesis  : PersonId × KeyId
  logs     : NatMap (List LaneLogEntry)
  lanes    : NatMap AcceptedLog
  baseHist : List AcceptedLog
  blobs    : BlobMap
  emails   : NatMap String
  deriving Inhabited

/-- Canonical partition of `PermId` onto owning `LaneId` (O(1) partition-local lookup). -/
def permLaneOf (pid : PermId) : LaneId := pid / 256

/-- Static read-time layer hierarchy (lane 2 inherits from lane 1; Laws 37–38).
    Pure `Nat.casesOn` structural match (zero `Nat.decEq`/`dite`). -/
def parentLaneOf (l : LaneId) : Option LaneId :=
  match l with
  | 0 => none
  | n + 1 => match n with
    | 0 => none
    | m + 1 => match m with
      | 0 => some 1
      | _ + 1 => none

/-- Static fiber partition of every accepted act payload. -/
inductive Fiber where
  | govAuth
  | part (p : PartId)

def fiberMatches (f : Fiber) : Option Fiber → Bool
  | none => false
  | some f' =>
      match f with
      | .govAuth => match f' with | .govAuth => true | .part _ => false
      | .part p1 => match f' with | .govAuth => false | .part p2 => p1 == p2

def actFiber : ActPayload → Option Fiber
  | .writeFact p _ _ _ _            => some (.part p)
  | .putBlobRef p _ _ _ _           => some (.part p)
  | .eraseBlobAct p _               => some (.part p)
  | .callOutIntent p _              => some (.part p)
  | .callOutResult p _ _            => some (.part p)
  | .customWaist2 _ p _             => some (.part p)
  | .installCode site _ p _ _       =>
      match site with
      | .laneRule | .indexFold => some (.part p)
      | .signInVerifier | .storedReaction => some .govAuth
  | .govAct _ _                     => some .govAuth
  | .grantPerm _                    => some .govAuth
  | .revokePerm _                   => some .govAuth
  | .revokeVerifier _               => some .govAuth
  | .registerKey _ _                => some .govAuth
  | .signInRecord _ _               => some .govAuth
  | .grantRelease _                 => some .govAuth
  | .setLimits _ _                  => some .govAuth
  | .heartbeat                      => some .govAuth

/-- The Universal View-Slice Functor: retains ONLY accepted acts in fiber `f`. -/
def slice (f : Fiber) (entries : List StampedAct) : List StampedAct :=
  entries.filter (fun a => fiberMatches f (actFiber a.raw.payload))

/-! ===========================================================================
    SECTION 2 — AIRTIGHT G6-V2 PURE STRUCTURAL SHELL (`SliceParams` & `sliceShell`)
    =========================================================================== -/

/-- Decoded per-part sub-operation passed from the G6-pure shell into `judgePart`. -/
inductive PartOp where
  | plain
  | replaces   (e : EntityId) (k : FactKey) (tid : ActId)
  | callOutRes (intentId : ActId)
  | blobRef    (digest pop : Digest)
  deriving DecidableEq, Repr

/-- Orthogonal algebraic mechanisms plugged into the Airtight G6-V2 pure shell. -/
structure SliceParams where
  crypto          : CryptoPrimitives
  ceilings        : CodeCeilings
  runVM           : EditionId → CodeSite → VMProg → Nat → Nat → ObservableRead → VMResult
  opCost          : EditionId → VMOp → Nat
  laneBasePt      : AcceptedLog → BasePoint
  checkPre        : AcceptedLog → List VerifierId → StampedAct → Verdict
  isActiveVer     : BasePolicySlice → VerifierId → Bool
  isOptInSig      : AcceptedLog → LaneId → Bool
  readBasePolicy  : AcceptedLog → BasePoint → BasePolicySlice
  readGov         : AcceptedLog → GovState
  readLimits      : AcceptedLog → LaneLimits
  judgeGov        : Bool → AcceptedLog → BasePolicySlice → GovAction →
                    List (PersonId × Option Sig) → StampedAct → Verdict
  judgeLimits     : AcceptedLog → BasePolicySlice → LaneLimits →
                    List (PersonId × Option Sig) → Verdict
  permMeta        : AcceptedLog → PermId → Option GrantSpec
  canRight        : AcceptedLog → Party → PartId → Right → Bool
  judgePerm       : AcceptedLog → StampedAct → Sum GrantSpec PermId → Verdict
  readPartGate    : AcceptedLog → Option AcceptedLog → Party → PartId → Option Nat → Option ObservableRead
  indexIsStale    : AcceptedLog → PartId → IndexId → Bool
  partyCount      : AcceptedLog → Party → PartId → Nat
  judgePart       : EditionId → AcceptedLog → BasePolicySlice → StampedAct → PartId → PartOp → Verdict
  judgeInstall    : AcceptedLog → StampedAct → CodeSite → Nat → PartId →
                    VMProg → Option PermId → Verdict
  judgeRevVer     : AcceptedLog → StampedAct → VerifierId → Verdict
  judgeRegKey     : AcceptedLog → StampedAct → PersonId → KeyId → Verdict
  judgeSignIn     : List VerifierId → VerifierId → Verdict
  readRefusedIn   : List LaneLogEntry → GovState → Party → ActId → Option Receipt
  laneReleases    : AcceptedLog → List ReleaseSpec
  judgeRelease    : AcceptedLog → ReleaseSpec → Verdict
  mkReaction      : List LaneLogEntry → AcceptedLog → ReactionId →
                    StampedAct → Option StampedAct
  gateBlobRead    : AcceptedLog → Party → PartId → Option Bytes → Option Bytes
  gateBlobErase   : AcceptedLog → Party → PartId → Option Unit
  hasKeyIn        : AcceptedLog → PersonId → KeyId → Bool
  hasSignedInIn   : AcceptedLog → PersonId → Bool

def initLane (l : LaneId) (gen : PersonId × KeyId) : AcceptedLog :=
  ⟨l, gen, []⟩

def getLane (s : WorldState) (l : LaneId) : AcceptedLog :=
  (nmGet s.lanes l).getD (initLane l s.genesis)

def getLog (s : WorldState) (l : LaneId) : List LaneLogEntry :=
  (nmGet s.logs l).getD []

def shellBasePolicyAt (p : SliceParams) (s : WorldState) (bp : BasePoint) : BasePolicySlice :=
  p.readBasePolicy ((s.baseHist[bp]?).getD (getLane s baseLane)) bp

def shellJudge (p : SliceParams) (ed : EditionId) (ls : AcceptedLog)
    (bp : BasePolicySlice) (a : StampedAct) : Verdict :=
  match p.checkPre ls bp.activeVerifiers a with
  | .refuse r => .refuse r
  | .accept =>
    match a.raw.payload with
    | .govAct act voices =>
        match ls.lane with
        | 0     => p.judgeGov true ls bp act voices a
        | _ + 1 => p.judgeGov false ls bp act voices a
    | .setLimits lim voices =>
        p.judgeLimits ls bp lim voices
    | .grantPerm spec => p.judgePerm ls a (.inl spec)
    | .revokePerm pid => p.judgePerm ls a (.inr pid)
    | .writeFact pt e k _ rep =>
        match rep with
        | none     => p.judgePart ed ls bp a pt .plain
        | some tid => p.judgePart ed ls bp a pt (.replaces e k tid)
    | .callOutIntent pt _ => p.judgePart ed ls bp a pt .plain
    | .callOutResult pt iid _ => p.judgePart ed ls bp a pt (.callOutRes iid)
    | .putBlobRef pt _ _ d pop => p.judgePart ed ls bp a pt (.blobRef d pop)
    | .eraseBlobAct pt _ => p.judgePart ed ls bp a pt .plain
    | .customWaist2 _ pt _ => p.judgePart ed ls bp a pt .plain
    | .installCode site cid pt prog lp => p.judgeInstall ls a site cid pt prog lp
    | .revokeVerifier vid => p.judgeRevVer ls a vid
    | .registerKey o k => p.judgeRegKey ls a o k
    | .signInRecord _ vid => p.judgeSignIn bp.activeVerifiers vid
    | .grantRelease rel => p.judgeRelease ls rel
    | .heartbeat => .accept

def shellStepLocal (p : SliceParams) (ed : EditionId) (ls : AcceptedLog)
    (bp : BasePolicySlice) (a : StampedAct) : AcceptedLog × Verdict × Receipt :=
  let v := shellJudge p ed ls bp a
  let rc : Receipt :=
    { actId := a.actId, verdict := v, sender := a.raw.sender,
      part := a.raw.payload.targetPart?, visibleDetails := 0 }
  let ls' := match v with
    | .accept   => { ls with entries := ls.entries ++ [a] }
    | .refuse _ => ls
  (ls', v, rc)

def shellApplyStep (p : SliceParams) (s : WorldState) (l : LaneId) (a : StampedAct) :
    WorldState × Verdict × Receipt :=
  let ls := getLane s l
  let bp := shellBasePolicyAt p s a.basePt
  let (ls', v, rc) := shellStepLocal p a.edition ls bp a
  let log' := getLog s l ++ [⟨a, v, rc⟩]
  let lanes' := match v with
    | .accept   => nmSet s.lanes l ls'
    | .refuse _ => s.lanes
  let hist' := match l with
    | 0     => s.baseHist ++ [ls']
    | _ + 1 => s.baseHist
  ({ s with logs := nmSet s.logs l log', lanes := lanes', baseHist := hist' }, v, rc)

def replayBaseHist (p : SliceParams) (gen : PersonId × KeyId)
    (baseDepot : List StampedAct) : List AcceptedLog :=
  baseDepot.foldl (fun hist a =>
    let cur := hist.getLastD (initLane baseLane gen)
    let bp := p.readBasePolicy ((hist[a.basePt]?).getD cur) a.basePt
    hist ++ [(shellStepLocal p a.edition cur bp a).1]) [initLane baseLane gen]

def shellReplay (p : SliceParams) (baseDepot : List StampedAct) (l : LaneId)
    (laneDepot : List StampedAct) (gen : PersonId × KeyId) : AcceptedLog :=
  let hist := replayBaseHist p gen baseDepot
  let lastBase := hist.getLastD (initLane baseLane gen)
  match l with
  | 0     => lastBase
  | _ + 1 =>
    laneDepot.foldl (fun ls a =>
      let bp := p.readBasePolicy ((hist[a.basePt]?).getD lastBase) a.basePt
      (shellStepLocal p a.edition ls bp a).1) (initLane l gen)

/-- The 100% Airtight G6-V2 pure structural shell of `SliceCoalgebra`. -/
def sliceShell (p : SliceParams) : W1System where
  State := WorldState
  LaneState := AcceptedLog
  crypto := p.crypto
  ceilings := p.ceilings
  deploy p0 k0 :=
    { genesis := (p0, k0), logs := [], lanes := [],
      baseHist := [initLane baseLane (p0, k0)], blobs := [], emails := [] }
  genesisCfg s := s.genesis
  doorStamp s _l raw aid t ed _tok :=
    { actId := aid, time := t, edition := ed,
      basePt := (getLog s baseLane).length, cause := none, raw := raw }
  basePolicyAt s bp := shellBasePolicyAt p s bp
  laneLog s l := getLog s l
  laneState s l := getLane s l
  laneBasePt s l := p.laneBasePt (getLane s l)
  laneGov s l := p.readGov (getLane s l)
  laneLimits s l := p.readLimits (getLane s l)
  parentLayer _s l := parentLaneOf l
  stepLaneLocal ed ls bp a := shellStepLocal p ed ls bp a
  applyLaneStep s l a := shellApplyStep p s l a
  runVM := p.runVM
  editionOpCost := p.opCost
  replayLane := shellReplay p
  canSee s u l pt := p.canRight (getLane s l) u pt .see
  canWrite s u l pt := p.canRight (getLane s l) u pt .write
  hasPerm s pid := (p.permMeta (getLane s (permLaneOf pid)) pid).isSome
  permGiver s pid := (p.permMeta (getLane s (permLaneOf pid)) pid).map GrantSpec.giver
  permKind s pid := (p.permMeta (getLane s (permLaneOf pid)) pid).map GrantSpec.kind
  permParent s pid := (p.permMeta (getLane s (permLaneOf pid)) pid).bind GrantSpec.fromPerm
  permHolder s pid := (p.permMeta (getLane s (permLaneOf pid)) pid).map GrantSpec.holder
  permLane s pid :=
    match p.permMeta (getLane s (permLaneOf pid)) pid with
    | some _ => some (permLaneOf pid)
    | none   => none
  readPart s u l pt idx :=
    p.readPartGate (getLane s l) ((parentLaneOf l).map (getLane s)) u pt idx
  readRefused s u l aid := p.readRefusedIn (getLog s l) (p.readGov (getLane s l)) u aid
  indexIsStale s l pt idxId := p.indexIsStale (getLane s l) pt idxId
  stepReaction s l rid trigger :=
    match p.mkReaction (getLog s l) (getLane s l) rid trigger with
    | none => (s, none)
    | some rawE =>
      let emitted := { rawE with
        basePt := (getLog s baseLane).length
        raw := { rawE.raw with sender := .reaction rid } }
      let res := shellApplyStep p s l emitted
      (res.1, some emitted)
  activeReleases s := nmFold (fun acc ls => acc ++ p.laneReleases ls) s.lanes []
  partyCount s u l pt := p.partyCount (getLane s l) u pt
  blobPut s l pt bs :=
    let d := p.crypto.hashBytes bs
    ({ s with blobs := blobPut s.blobs l pt d (some bs) }, d)
  blobRead s u l pt d :=
    p.gateBlobRead (getLane s l) u pt (blobGet s.blobs l pt d)
  blobErase s caller l pt d :=
    match p.gateBlobErase (getLane s l) caller pt with
    | none    => s
    | some () => { s with blobs := blobPut s.blobs l pt d none }
  emailStore s pid email := { s with emails := nmSet s.emails pid email }
  emailErase s pid := { s with emails := nmDel s.emails pid }
  emailRead s pid := nmGet s.emails pid
  ownerHasKey s pid k := p.hasKeyIn (getLane s baseLane) pid k
  hasSignedIn s pid := nmAny (fun ls => p.hasSignedInIn ls pid) s.lanes
  isActiveVerifier s bp vid := p.isActiveVer (shellBasePolicyAt p s bp) vid
  isOptInSigLane s l := p.isOptInSig (getLane s baseLane) l

/-! ===========================================================================
    SECTION 3 — LEVEL-3 PARAMETRIC SHELL THEOREMS (12 LAWS FOR ALL `p`)
    =========================================================================== -/

private theorem nmGet_put_same {α : Type} (m : NatMap α) (k : Nat) (v : Option α) :
    nmGet (nmPut m k v) k = v := by
  induction k generalizing m with
  | zero => rfl
  | succ n ih => exact ih m.tail

private theorem nmGet_put_ne {α : Type} (m : NatMap α) {k1 k2 : Nat} (h : k1 ≠ k2) (v : Option α) :
    nmGet (nmPut m k1 v) k2 = nmGet m k2 := by
  induction k1 generalizing k2 m with
  | zero =>
    cases k2 with
    | zero => exact absurd rfl h
    | succ m' => cases m <;> rfl
  | succ n ih =>
    cases k2 with
    | zero => cases m <;> rfl
    | succ m' =>
      have hne : n ≠ m' := fun heq => h (congrArg Nat.succ heq)
      cases m with
      | nil => exact ih [] hne
      | cons _ t => exact ih t hne

private theorem natMap_get_set_same {α : Type} (m : NatMap α) (k : Nat) (x : α) :
    nmGet (nmSet m k x) k = some x := nmGet_put_same m k (some x)

private theorem natMap_get_set_ne {α : Type} (m : NatMap α) {k1 k2 : Nat} (h : k1 ≠ k2) (x : α) :
    nmGet (nmSet m k1 x) k2 = nmGet m k2 := nmGet_put_ne m h (some x)

private theorem blobGet_put_ne (b : BlobMap) {l1 l2 : LaneId} {p1 p2 : PartId}
    (h : l1 ≠ l2 ∨ p1 ≠ p2) (d1 d2 : Digest) (v : Option Bytes) :
    blobGet (blobPut b l1 p1 d1 v) l2 p2 d2 = blobGet b l2 p2 d2 := by
  unfold blobGet blobPut
  by_cases hl : l1 = l2
  · subst hl
    have hp : p1 ≠ p2 := h.resolve_left (fun hc => hc rfl)
    rw [natMap_get_set_same]
    simp only [Option.bind_some]
    rw [natMap_get_set_ne _ hp]
    cases nmGet b l1 with
    | none => rfl
    | some _ => rfl
  · rw [natMap_get_set_ne _ hl]

private theorem replayBaseHist_len (p : SliceParams) (gen : PersonId × KeyId)
    (xs : List StampedAct) : (replayBaseHist p gen xs).length = xs.length + 1 := by
  have haux : ∀ (acts : List StampedAct) (hist : List AcceptedLog),
      (acts.foldl (fun h a =>
        let cur := h.getLastD (initLane baseLane gen)
        let bp := p.readBasePolicy ((h[a.basePt]?).getD cur) a.basePt
        h ++ [(shellStepLocal p a.edition cur bp a).1]) hist).length = hist.length + acts.length := by
    intro acts
    induction acts with
    | nil => intro hist; simp
    | cons a rest ih =>
      intro hist
      simp only [List.foldl_cons, List.length_cons]
      rw [ih]
      simp only [List.length_append, List.length_singleton]
      omega
  unfold replayBaseHist
  have h := haux xs [initLane baseLane gen]
  simpa only [List.length_singleton, Nat.add_comm] using h

private theorem replayBaseHist_append (p : SliceParams) (gen : PersonId × KeyId)
    (xs : List StampedAct) (a : StampedAct) :
    replayBaseHist p gen (xs ++ [a]) =
      let hist := replayBaseHist p gen xs
      let cur := hist.getLastD (initLane baseLane gen)
      hist ++ [(shellStepLocal p a.edition cur
        (p.readBasePolicy ((hist[a.basePt]?).getD cur) a.basePt) a).1] := by
  unfold replayBaseHist
  rw [List.foldl_append]; rfl

private theorem foldl_nonBase_hist_append (p : SliceParams)
    (hist : List AcceptedLog) (lsNew d1 d2 init : AcceptedLog) (acts : List StampedAct)
    (hbp : ∀ a ∈ acts, a.basePt < hist.length) :
    acts.foldl (fun ls a =>
      let bp := p.readBasePolicy (((hist ++ [lsNew])[a.basePt]?).getD d1) a.basePt
      (shellStepLocal p a.edition ls bp a).1) init =
    acts.foldl (fun ls a =>
      let bp := p.readBasePolicy ((hist[a.basePt]?).getD d2) a.basePt
      (shellStepLocal p a.edition ls bp a).1) init := by
  induction acts generalizing init with
  | nil => rfl
  | cons a rest ih =>
    have ha : a.basePt < hist.length := hbp a List.mem_cons_self
    have hget1 : (hist ++ [lsNew])[a.basePt]? = some hist[a.basePt] := by
      rw [List.getElem?_append_left ha, List.getElem?_eq_getElem ha]
    have hget2 : hist[a.basePt]? = some hist[a.basePt] := List.getElem?_eq_getElem ha
    simp only [List.foldl_cons, hget1, hget2, Option.getD_some]
    exact ih _ (fun x hx => hbp x (List.mem_cons_of_mem _ hx))

/-- Shell-level structural invariant: lane metadata, exact causal `baseHist`,
    causal door base-points (`e.act.basePt ≤ baseLen`), and live `shellReplay`! -/
private def ShellInv (p : SliceParams) (s : WorldState) : Prop :=
  (∀ l, (getLane s l).lane = l ∧ (getLane s l).genesis = s.genesis) ∧
  s.baseHist = replayBaseHist p s.genesis ((getLog s baseLane).map LaneLogEntry.act) ∧
  s.baseHist.getLastD (initLane baseLane s.genesis) = getLane s baseLane ∧
  (∀ l, ∀ e ∈ getLog s l, e.act.basePt ≤ (getLog s baseLane).length) ∧
  (∀ l, shellReplay p ((getLog s baseLane).map LaneLogEntry.act) l
          ((getLog s l).map LaneLogEntry.act) s.genesis = getLane s l)

private theorem getLane_shellApply_same (p : SliceParams) (s : WorldState) (l : LaneId) (a : StampedAct) :
    getLane (shellApplyStep p s l a).1 l =
      (shellStepLocal p a.edition (getLane s l) (shellBasePolicyAt p s a.basePt) a).1 := by
  unfold shellApplyStep getLane
  dsimp only
  cases hv : (shellStepLocal p a.edition ((nmGet s.lanes l).getD (initLane l s.genesis))
      (shellBasePolicyAt p s a.basePt) a).2.1 with
  | accept => rw [natMap_get_set_same]; rfl
  | refuse _ =>
    unfold shellStepLocal at hv ⊢
    dsimp only at hv ⊢
    rw [hv]

private theorem getLane_shellApply_ne (p : SliceParams) (s : WorldState) {l l' : LaneId}
    (hne : l ≠ l') (a : StampedAct) :
    getLane (shellApplyStep p s l a).1 l' = getLane s l' := by
  unfold shellApplyStep getLane
  dsimp only
  cases (shellStepLocal p a.edition ((nmGet s.lanes l).getD (initLane l s.genesis))
      (shellBasePolicyAt p s a.basePt) a).2.1 with
  | accept => rw [natMap_get_set_ne _ hne]
  | refuse _ => rfl

private theorem getLog_shellApply_same (p : SliceParams) (s : WorldState) (l : LaneId) (a : StampedAct) :
    getLog (shellApplyStep p s l a).1 l =
      getLog s l ++ [⟨a, (shellApplyStep p s l a).2.1, (shellApplyStep p s l a).2.2⟩] := by
  unfold shellApplyStep getLog
  dsimp only
  rw [natMap_get_set_same]; rfl

private theorem getLog_shellApply_ne (p : SliceParams) (s : WorldState) {l l' : LaneId}
    (hne : l ≠ l') (a : StampedAct) :
    getLog (shellApplyStep p s l a).1 l' = getLog s l' := by
  unfold shellApplyStep getLog
  dsimp only
  rw [natMap_get_set_ne _ hne]

private theorem shellApplyStep_preserves_shellInv (p : SliceParams) {s : WorldState}
    (h : ShellInv p s) (l : LaneId) (a : StampedAct)
    (hbp : a.basePt ≤ (getLog s baseLane).length) :
    ShellInv p (shellApplyStep p s l a).1 := by
  rcases h with ⟨hMeta, hHist, hLast, hCausal, hRep⟩
  have hMeta' : ∀ l', (getLane (shellApplyStep p s l a).1 l').lane = l' ∧
      (getLane (shellApplyStep p s l a).1 l').genesis = (shellApplyStep p s l a).1.genesis := by
    intro l'
    by_cases hll : l = l'
    · subst hll
      rw [getLane_shellApply_same]
      unfold shellStepLocal; dsimp only
      cases shellJudge p a.edition (getLane s l) (shellBasePolicyAt p s a.basePt) a with
      | accept => exact hMeta l
      | refuse _ => exact hMeta l
    · rw [getLane_shellApply_ne p s hll]
      exact hMeta l'
  have hHist' : (shellApplyStep p s l a).1.baseHist =
      replayBaseHist p (shellApplyStep p s l a).1.genesis
        ((getLog (shellApplyStep p s l a).1 baseLane).map LaneLogEntry.act) := by
    cases l with
    | zero =>
      have hHist0 : s.baseHist = replayBaseHist p s.genesis ((getLog s 0).map LaneLogEntry.act) := hHist
      have hLast0 : s.baseHist.getLastD (initLane baseLane s.genesis) = getLane s 0 := hLast
      change s.baseHist ++ [(shellStepLocal p a.edition (getLane s 0) (shellBasePolicyAt p s a.basePt) a).1] =
        replayBaseHist p s.genesis ((getLog (shellApplyStep p s 0 a).1 0).map LaneLogEntry.act)
      rw [getLog_shellApply_same, List.map_append, List.map_cons, List.map_nil, replayBaseHist_append]
      dsimp only
      rw [← hHist0, hLast0]
      rfl
    | succ k =>
      have hne : (k + 1) ≠ baseLane := Nat.succ_ne_zero k
      change s.baseHist = replayBaseHist p s.genesis
        ((getLog (shellApplyStep p s (k + 1) a).1 baseLane).map LaneLogEntry.act)
      rw [getLog_shellApply_ne p s hne]
      exact hHist
  have hLast' : (shellApplyStep p s l a).1.baseHist.getLastD
      (initLane baseLane (shellApplyStep p s l a).1.genesis) =
      getLane (shellApplyStep p s l a).1 baseLane := by
    cases l with
    | zero =>
      dsimp only [baseLane]
      rw [getLane_shellApply_same]
      change (s.baseHist ++ [(shellStepLocal p a.edition (getLane s 0) (shellBasePolicyAt p s a.basePt) a).1]).getLastD
        (initLane baseLane s.genesis) = _
      exact List.getLastD_concat ..
    | succ k =>
      have hne : (k + 1) ≠ baseLane := Nat.succ_ne_zero k
      rw [getLane_shellApply_ne p s hne]
      exact hLast
  have hCausal' : ∀ l', ∀ e ∈ getLog (shellApplyStep p s l a).1 l',
      e.act.basePt ≤ (getLog (shellApplyStep p s l a).1 baseLane).length := by
    intro l' e he
    cases l with
    | zero =>
      dsimp only [baseLane]
      rw [getLog_shellApply_same]
      simp only [List.length_append, List.length_singleton]
      by_cases hl0 : l' = 0
      · subst hl0
        rw [getLog_shellApply_same] at he
        rcases List.mem_append.mp he with hold | hnew
        · exact Nat.le_succ_of_le (hCausal 0 e hold)
        · simp only [List.mem_singleton] at hnew; subst hnew; exact Nat.le_succ_of_le hbp
      · rw [getLog_shellApply_ne p s (Ne.symm hl0)] at he
        exact Nat.le_succ_of_le (hCausal l' e he)
    | succ k =>
      have hne : (k + 1) ≠ baseLane := Nat.succ_ne_zero k
      rw [getLog_shellApply_ne p s hne]
      by_cases hll : k + 1 = l'
      · subst hll
        rw [getLog_shellApply_same] at he
        rcases List.mem_append.mp he with hold | hnew
        · exact hCausal (k + 1) e hold
        · simp only [List.mem_singleton] at hnew; subst hnew; exact hbp
      · rw [getLog_shellApply_ne p s hll] at he
        exact hCausal l' e he
  have hRep' : ∀ l', shellReplay p ((getLog (shellApplyStep p s l a).1 baseLane).map LaneLogEntry.act) l'
      ((getLog (shellApplyStep p s l a).1 l').map LaneLogEntry.act)
      (shellApplyStep p s l a).1.genesis = getLane (shellApplyStep p s l a).1 l' := by
    intro l'
    cases l' with
    | zero =>
      unfold shellReplay; dsimp only
      rw [← hHist']; exact hLast'
    | succ m =>
      cases l with
      | zero =>
        have hne : (0 : LaneId) ≠ m + 1 := (Nat.succ_ne_zero m).symm
        rw [getLog_shellApply_ne p s hne, getLane_shellApply_ne p s hne]
        unfold shellReplay; dsimp only
        rw [← hHist']
        change ((getLog s (m + 1)).map LaneLogEntry.act).foldl (fun ls act =>
          let bp := p.readBasePolicy (((s.baseHist ++ [(shellStepLocal p a.edition (getLane s 0) (shellBasePolicyAt p s a.basePt) a).1])[act.basePt]?).getD _) act.basePt
          (shellStepLocal p act.edition ls bp act).1) (initLane (m + 1) s.genesis) = getLane s (m + 1)
        have hlen : s.baseHist.length = (getLog s baseLane).length + 1 := by
          rw [hHist, replayBaseHist_len, List.length_map]
        have hlt : ∀ act ∈ (getLog s (m + 1)).map LaneLogEntry.act, act.basePt < s.baseHist.length := by
          intro act hmem
          rcases List.mem_map.mp hmem with ⟨e, he, rfl⟩
          have hle := hCausal (m + 1) e he
          rw [hlen]; exact Nat.lt_succ_of_le hle
        rw [foldl_nonBase_hist_append p s.baseHist _ _ (s.baseHist.getLastD (initLane baseLane s.genesis)) _ _ hlt]
        have hih := hRep (m + 1)
        unfold shellReplay at hih; dsimp only at hih
        rw [← hHist] at hih
        exact hih
      | succ k =>
        by_cases hkm : k = m
        · subst hkm
          rw [getLog_shellApply_same, getLane_shellApply_same, List.map_append]
          simp only [List.map_cons, List.map_nil]
          unfold shellReplay; dsimp only
          rw [← hHist']
          change (((getLog s (k + 1)).map LaneLogEntry.act) ++ [a]).foldl (fun ls act =>
            let bp := p.readBasePolicy ((s.baseHist[act.basePt]?).getD (s.baseHist.getLastD (initLane baseLane s.genesis))) act.basePt
            (shellStepLocal p act.edition ls bp act).1) (initLane (k + 1) s.genesis) = _
          rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
          have hih := hRep (k + 1)
          unfold shellReplay at hih; dsimp only at hih
          rw [← hHist] at hih
          rw [hih, hLast]
          rfl
        · have hne : (k + 1 : LaneId) ≠ m + 1 := fun heq => hkm (Nat.succ.inj heq)
          rw [getLog_shellApply_ne p s hne, getLane_shellApply_ne p s hne]
          unfold shellReplay; dsimp only
          rw [← hHist']
          have hih := hRep (m + 1)
          unfold shellReplay at hih; dsimp only at hih
          rw [← hHist] at hih
          exact hih
  exact ⟨hMeta', hHist', hLast', hCausal', hRep'⟩

private theorem reachable_shellInv (p : SliceParams) :
    ∀ {s : (sliceShell p).State}, Reachable (sliceShell p) s → ShellInv p s := by
  intro s hr
  induction hr with
  | deploy p0 k0 =>
    refine ⟨fun l => ⟨rfl, rfl⟩, rfl, rfl, fun l e he => ?_, fun l => ?_⟩
    · change e ∈ (getLog { genesis := (p0, k0), logs := [], lanes := [], baseHist := _, blobs := [], emails := [] } l) at he
      simp [getLog, nmGet] at he
    · cases l <;> rfl
  | laneStep _ l a hbp ih =>
    exact shellApplyStep_preserves_shellInv p ih l a hbp
  | reactionStep _ l rid tr ih =>
    dsimp only [sliceShell]
    split
    · exact ih
    · exact shellApplyStep_preserves_shellInv p ih l _ (Nat.le_refl _)
  | blobPut _ _ _ _ ih => exact ih
  | blobErase _ _ _ _ _ ih =>
    dsimp only [sliceShell]
    split <;> exact ih
  | emailStore _ _ _ ih => exact ih
  | emailErase _ _ ih => exact ih

/-- **Level-3 Law 1**: Append-only per-lane logs for ALL `p : SliceParams`. -/
theorem level3_law_1 (p : SliceParams) : Law_1 (sliceShell p) := by
  intro (s : WorldState) _ l
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro a
    exact ⟨[⟨a, (shellApplyStep p s l a).2.1, (shellApplyStep p s l a).2.2⟩],
           getLog_shellApply_same p s l a⟩
  · intro l2 a hne
    exact getLog_shellApply_ne p s hne a
  · intro rid tr
    dsimp only [sliceShell]
    cases p.mkReaction (getLog s l) (getLane s l) rid tr with
    | none => exact ⟨[], (List.append_nil _).symm⟩
    | some rawE =>
      let e : StampedAct := { rawE with
        basePt := (getLog s baseLane).length
        raw := { rawE.raw with sender := .reaction rid } }
      exact ⟨[⟨e, (shellApplyStep p s l e).2.1, (shellApplyStep p s l e).2.2⟩],
             getLog_shellApply_same p s l e⟩
  · intro _ _ _; rfl
  · intro u l2 pt d
    dsimp only [sliceShell]
    cases p.gateBlobErase (getLane s l2) u pt <;> rfl
  · intro _ _; rfl
  · intro _; rfl

/-- **Level-3 Law 2**: Every act kept once; refused act changes ZERO semantic state. -/
theorem level3_law_2 (p : SliceParams) : Law_2 (sliceShell p) := by
  intro (s : WorldState) _ l a
  refine ⟨getLog_shellApply_same p s l a, ?_⟩
  intro href
  dsimp only [sliceShell, shellApplyStep] at href ⊢
  cases hv : (shellStepLocal p a.edition (getLane s l) (shellBasePolicyAt p s a.basePt) a).2.1 with
  | accept => rw [hv] at href; cases href
  | refuse r =>
    refine ⟨rfl, rfl, rfl, fun _ _ => ⟨rfl, rfl⟩, fun _ => rfl, fun _ _ _ => rfl⟩

/-- **Level-3 Law 3**: Local step lift, non-base lane commutativity, 2-state NI. -/
theorem level3_law_3 (p : SliceParams) : Law_3 (sliceShell p) := by
  refine ⟨?_, ?_, ?_⟩
  · intro (s : WorldState) _ l a
    exact ⟨getLane_shellApply_same p s l a, rfl, rfl⟩
  · intro (s : WorldState) _ l1 l2 a1 a2 hne h1b h2b
    have hbp1 : ∀ bp, shellBasePolicyAt p (shellApplyStep p s l1 a1).1 bp = shellBasePolicyAt p s bp := by
      intro bp
      unfold shellBasePolicyAt
      have hhist : (shellApplyStep p s l1 a1).1.baseHist = s.baseHist := by
        cases l1 with
        | zero => exact absurd rfl h1b
        | succ _ => rfl
      rw [hhist, getLane_shellApply_ne p s h1b]
    have hbp2 : ∀ bp, shellBasePolicyAt p (shellApplyStep p s l2 a2).1 bp = shellBasePolicyAt p s bp := by
      intro bp
      unfold shellBasePolicyAt
      have hhist : (shellApplyStep p s l2 a2).1.baseHist = s.baseHist := by
        cases l2 with
        | zero => exact absurd rfl h2b
        | succ _ => rfl
      rw [hhist, getLane_shellApply_ne p s h2b]
    have hstep1 : shellStepLocal p a1.edition (getLane (shellApplyStep p s l2 a2).1 l1)
          (shellBasePolicyAt p (shellApplyStep p s l2 a2).1 a1.basePt) a1 =
        shellStepLocal p a1.edition (getLane s l1) (shellBasePolicyAt p s a1.basePt) a1 := by
      rw [getLane_shellApply_ne p s hne.symm, hbp2]
    have hstep2 : shellStepLocal p a2.edition (getLane (shellApplyStep p s l1 a1).1 l2)
          (shellBasePolicyAt p (shellApplyStep p s l1 a1).1 a2.basePt) a2 =
        shellStepLocal p a2.edition (getLane s l2) (shellBasePolicyAt p s a2.basePt) a2 := by
      rw [getLane_shellApply_ne p s hne, hbp1]
    have hres1 : (shellApplyStep p (shellApplyStep p s l2 a2).1 l1 a1).2 = (shellApplyStep p s l1 a1).2 := by
      change (shellStepLocal p a1.edition (getLane (shellApplyStep p s l2 a2).1 l1)
          (shellBasePolicyAt p (shellApplyStep p s l2 a2).1 a1.basePt) a1).2 =
        (shellStepLocal p a1.edition (getLane s l1) (shellBasePolicyAt p s a1.basePt) a1).2
      rw [hstep1]
    have hres2 : (shellApplyStep p (shellApplyStep p s l1 a1).1 l2 a2).2 = (shellApplyStep p s l2 a2).2 := by
      change (shellStepLocal p a2.edition (getLane (shellApplyStep p s l1 a1).1 l2)
          (shellBasePolicyAt p (shellApplyStep p s l1 a1).1 a2.basePt) a2).2 =
        (shellStepLocal p a2.edition (getLane s l2) (shellBasePolicyAt p s a2.basePt) a2).2
      rw [hstep2]
    refine ⟨?_, ?_, ?_, ?_⟩
    · change getLane (shellApplyStep p (shellApplyStep p s l1 a1).1 l2 a2).1 l1 =
             getLane (shellApplyStep p (shellApplyStep p s l2 a2).1 l1 a1).1 l1
      rw [getLane_shellApply_ne p _ hne.symm, getLane_shellApply_same, getLane_shellApply_same, hstep1]
    · change getLane (shellApplyStep p (shellApplyStep p s l1 a1).1 l2 a2).1 l2 =
             getLane (shellApplyStep p (shellApplyStep p s l2 a2).1 l1 a1).1 l2
      rw [getLane_shellApply_ne p (shellApplyStep p s l2 a2).1 hne,
          getLane_shellApply_same, getLane_shellApply_same, hstep2]
    · change getLog (shellApplyStep p (shellApplyStep p s l1 a1).1 l2 a2).1 l1 =
             getLog (shellApplyStep p (shellApplyStep p s l2 a2).1 l1 a1).1 l1
      rw [getLog_shellApply_ne p _ hne.symm, getLog_shellApply_same, getLog_shellApply_same,
          getLog_shellApply_ne p _ hne.symm, hres1]
    · change getLog (shellApplyStep p (shellApplyStep p s l1 a1).1 l2 a2).1 l2 =
             getLog (shellApplyStep p (shellApplyStep p s l2 a2).1 l1 a1).1 l2
      rw [getLog_shellApply_ne p (shellApplyStep p s l2 a2).1 hne,
          getLog_shellApply_same, getLog_shellApply_same,
          getLog_shellApply_ne p _ hne, hres2]
  · intro (s1 : WorldState) (s2 : WorldState) _ _ l a hls hbp
    change (shellApplyStep p s1 l a).2 = (shellApplyStep p s2 l a).2
    change getLane s1 l = getLane s2 l at hls
    change shellBasePolicyAt p s1 a.basePt = shellBasePolicyAt p s2 a.basePt at hbp
    unfold shellApplyStep; dsimp only; rw [hls, hbp]

/-- **Level-3 Law 4**: Pure deterministic replay from BOTH `baseDepot` and `laneDepot` for ALL `p`. -/
theorem level3_law_4 (p : SliceParams) : Law_4 (sliceShell p) := by
  intro (s : WorldState) hr l
  exact (reachable_shellInv p hr).2.2.2.2 l

/-- **Level-3 Law 5**: Door stamps actId, time, edition, basePt independent of `:version`. -/
theorem level3_law_5 (p : SliceParams) : Law_5 (sliceShell p) := by
  intro _ _ _ _ _ _ _ _
  exact ⟨rfl, rfl, rfl, rfl, fun _ => ⟨rfl, rfl, rfl, rfl⟩⟩

/-- **Level-3 Law 6**: Old acts keep their verdicts and replay deterministically across editions. -/
theorem level3_law_6 (p : SliceParams) : Law_6 (sliceShell p) := by
  intro (s : WorldState) hr l a_old a_new hbp1 _ resOld hbp2
  have hr1 : Reachable (sliceShell p) (shellApplyStep p s l a_old).1 := Reachable.laneStep hr l a_old hbp1
  have hr2 : Reachable (sliceShell p) (shellApplyStep p (shellApplyStep p s l a_old).1 l a_new).1 :=
    Reachable.laneStep hr1 l a_new hbp2
  refine ⟨level3_law_4 p _ hr2 l, ?_⟩
  refine ⟨⟨a_old, (shellApplyStep p s l a_old).2.1, (shellApplyStep p s l a_old).2.2⟩, ?_, rfl, rfl⟩
  change _ ∈ getLog (shellApplyStep p (shellApplyStep p s l a_old).1 l a_new).1 l
  rw [getLog_shellApply_same, getLog_shellApply_same]
  simp

/-- **Level-3 Law 8**: Sealed-world judging. -/
theorem level3_law_8 (p : SliceParams) : Law_8 (sliceShell p) := by
  intro (s1 : WorldState) (s2 : WorldState) _ _ l a hls hbp
  change (shellApplyStep p s1 l a).2.1 = (shellApplyStep p s2 l a).2.1
  change getLane s1 l = getLane s2 l at hls
  change shellBasePolicyAt p s1 a.basePt = shellBasePolicyAt p s2 a.basePt at hbp
  unfold shellApplyStep; dsimp only; rw [hls, hbp]

/-- **Level-3 Law 31**: Door stamping ignores raw token/email string. -/
theorem level3_law_31 (p : SliceParams) : Law_31 (sliceShell p) := by
  intro _ _ _ _ _ _ _ _ _
  rfl

/-- **Level-3 Law 41**: Core reaction runner stamps `Party.reaction rid`. -/
theorem level3_law_41 (p : SliceParams) : Law_41 (sliceShell p) := by
  intro (s : WorldState) _ l rid tr emitted h
  dsimp only [sliceShell] at h
  cases hm : p.mkReaction (getLog s l) (getLane s l) rid tr with
  | none => rw [hm] at h; cases h
  | some rawE =>
    rw [hm] at h
    injection h with heq
    rw [← heq]

/-- **Level-3 Law 47**: Per-`(lane, part)` blob erase preserves logs and isolates sibling holds. -/
theorem level3_law_47 (p : SliceParams) : Law_47 (sliceShell p) := by
  intro (s : WorldState) _ caller l1 p1 l2 p2 d u hne
  dsimp only [sliceShell]
  cases hc : p.gateBlobErase (getLane s l1) caller p1 with
  | none => exact ⟨rfl, rfl⟩
  | some _ =>
    refine ⟨rfl, ?_⟩
    dsimp only
    have hgl : getLane { s with blobs := blobPut s.blobs l1 p1 d none } l2 = getLane s l2 := rfl
    rw [hgl, blobGet_put_ne s.blobs hne d d none]

/-- **Level-3 Law 48**: Erasing exterior `BlobStore` or `EmailVault` preserves logs and replay. -/
theorem level3_law_48 (p : SliceParams) : Law_48 (sliceShell p) := by
  intro (s : WorldState) hr l
  have h4 := level3_law_4 p s hr l
  refine ⟨?_, ?_⟩
  · intro caller l2 p2 d
    dsimp only [sliceShell]
    cases p.gateBlobErase (getLane s l2) caller p2 <;> exact ⟨rfl, h4⟩
  · intro pid
    exact ⟨rfl, h4⟩

/-- **Level-3 Law 51**: No lifetime total (verdict independent of historical log length). -/
theorem level3_law_51 (p : SliceParams) : Law_51 (sliceShell p) := by
  intro (s1 : WorldState) (s2 : WorldState) _ _ l a hls hbp _
  change (shellApplyStep p s1 l a).2.1 = (shellApplyStep p s2 l a).2.1
  change getLane s1 l = getLane s2 l at hls
  change shellBasePolicyAt p s1 a.basePt = shellBasePolicyAt p s2 a.basePt at hbp
  unfold shellApplyStep; dsimp only; rw [hls, hbp]

/-! ===========================================================================
    SECTION 4 — MINIMAL COALGEBRAIC MECHANISMS (`SliceCoalgebra` KERNEL)
    =========================================================================== -/

/-! #### 4.1 Constructive Cryptographic Primitives & Hard Ceilings -/

def sliceHashBytes : Bytes → Digest
  | []      => 0
  | b :: bs => (b.toNat + 1) + 257 * sliceHashBytes bs

theorem sliceHashBytes_inj : ∀ b1 b2, sliceHashBytes b1 = sliceHashBytes b2 → b1 = b2 := by
  intro b1
  induction b1 with
  | nil =>
    intro b2 h
    cases b2 with
    | nil => rfl
    | cons b bs =>
      have h' : (0 : Nat) = b.toNat + 1 + 257 * sliceHashBytes bs := h
      omega
  | cons a as ih =>
    intro b2 h
    cases b2 with
    | nil =>
      have h' : a.toNat + 1 + 257 * sliceHashBytes as = (0 : Nat) := h
      omega
    | cons b bs =>
      have h' : a.toNat + 1 + 257 * (sliceHashBytes as : Nat) = b.toNat + 1 + 257 * (sliceHashBytes bs : Nat) := h
      have ha : a.toNat < 256 := a.toNat_lt
      have hb : b.toNat < 256 := b.toNat_lt
      have h1 : a.toNat = b.toNat := by omega
      have h2 : sliceHashBytes as = sliceHashBytes bs := by
        rw [h1] at h'
        exact Nat.eq_of_mul_eq_mul_left (by decide : 0 < 257) (Nat.add_left_cancel h')
      rw [UInt8.toNat_inj.mp h1, ih bs h2]

def sliceVerifySig (k : KeyId) (d : Digest) (s : Sig) : Bool :=
  s.key == k && s.payloadHash == d

def sliceCrypto : CryptoPrimitives where
  hashBytes := sliceHashBytes
  verifySig := sliceVerifySig
  hash_inj  := sliceHashBytes_inj
  sig_sound := by
    intro k d s h
    unfold sliceVerifySig at h
    simp only [Bool.and_eq_true, beq_iff_eq] at h
    exact h

def sliceCeilings : CodeCeilings :=
  { maxActSteps := 1000, maxActBytes := 4096, maxTurnActs := 64, maxCauseDepth := 8 }

def sliceCapLimits : LaneLimits :=
  { maxOpsPerAct := 1000, maxBytesPerAct := 4096, maxActsPerTurn := 64, maxQuotaPerRootPart := 1000 }

def sliceActiveVerifiers : List VerifierId := [0]

/-- Join-semilattice supremum of `basePt` over an accepted log (Law 7). -/
def sliceLaneBasePt (ls : AcceptedLog) : BasePoint :=
  ls.entries.foldl (fun acc a => Nat.max acc a.basePt) 0

/-! #### 4.2 Metered 16-Op Pure Interpreter (Laws 11–12) -/

def sliceOpCost (_ed : EditionId) (_op : VMOp) : Nat := 1

def vmStepOp (op : VMOp) (stack out : List Val) (view : ObservableRead) :
    Option (Bool × List Val × List Val × Nat) :=
  match op with
  | .constNat n  => some (true, .nat n :: stack, out, 1)
  | .constBool b => some (true, .nat (if b then 1 else 0) :: stack, out, 1)
  | .constStr s  => some (true, .str s :: stack, out, s.length)
  | .var idx     =>
      match stack[idx]? with
      | some v => some (true, v :: stack, out, 1)
      | none   => some (false, stack, out, 0)
  | .add =>
      match stack with
      | .nat b :: .nat a :: rest => some (true, .nat (a + b) :: rest, out, 1)
      | _ => some (false, stack, out, 0)
  | .sub =>
      match stack with
      | .nat b :: .nat a :: rest => some (true, .nat (a - b) :: rest, out, 1)
      | _ => some (false, stack, out, 0)
  | .eq =>
      match stack with
      | b :: a :: rest => some (true, .nat (if a == b then 1 else 0) :: rest, out, 1)
      | _ => some (false, stack, out, 0)
  | .lt =>
      match stack with
      | .nat b :: .nat a :: rest => some (true, .nat (if a < b then 1 else 0) :: rest, out, 1)
      | _ => some (false, stack, out, 0)
  | .land =>
      match stack with
      | .nat b :: .nat a :: rest => some (true, .nat (if a != 0 && b != 0 then 1 else 0) :: rest, out, 1)
      | _ => some (false, stack, out, 0)
  | .lor =>
      match stack with
      | .nat b :: .nat a :: rest => some (true, .nat (if a != 0 || b != 0 then 1 else 0) :: rest, out, 1)
      | _ => some (false, stack, out, 0)
  | .lnot =>
      match stack with
      | .nat a :: rest => some (true, .nat (if a == 0 then 1 else 0) :: rest, out, 1)
      | _ => some (false, stack, out, 0)
  | .cond =>
      match stack with
      | f :: t :: .nat c :: rest => some (true, (if c != 0 then t else f) :: rest, out, 1)
      | _ => some (false, stack, out, 0)
  | .readFact =>
      match stack with
      | .nat k :: .nat e :: rest =>
          match view.rows.find? (fun r => r.1 == e && r.2.1 == k) with
          | some (_, _, .value v) => some (true, v :: rest, out, 1)
          | _                     => some (true, .nat 0 :: rest, out, 1)
      | _ =>
          match view.rows with
          | (_, _, .value v) :: _ => some (true, v :: stack, out, 1)
          | _ => some (true, .nat 0 :: stack, out, 1)
  | .emit =>
      match stack with
      | v :: rest => some (true, rest, out ++ [v], 1)
      | _ => some (false, stack, out, 0)
  | .hash =>
      match stack with
      | .nat n :: rest => some (true, .digest n :: rest, out, 1)
      | _ => some (false, stack, out, 0)
  | .halt => none

def vmLoop (ed : EditionId) (prog : VMProg) (sb bb steps bytes : Nat)
    (stack out : List Val) (view : ObservableRead) : VMResult :=
  match prog with
  | [] => { ok := true, output := out, stepsUsed := steps, bytesUsed := bytes }
  | op :: rest =>
    let ns := steps + sliceOpCost ed op
    if ns > sb then
      { ok := false, output := out, stepsUsed := steps, bytesUsed := bytes }
    else
      match vmStepOp op stack out view with
      | none => { ok := true, output := out, stepsUsed := ns, bytesUsed := bytes }
      | some (ok', stack', out', db) =>
        let nb := bytes + db
        if nb > bb then
          { ok := false, output := out, stepsUsed := ns, bytesUsed := bytes }
        else if !ok' then
          { ok := false, output := out', stepsUsed := ns, bytesUsed := nb }
        else
          vmLoop ed rest sb bb ns nb stack' out' view

def sliceRunVM (ed : EditionId) (_site : CodeSite) (prog : VMProg)
    (sb bb : Nat) (view : ObservableRead) : VMResult :=
  vmLoop ed prog sb bb 0 0 [] [] view

/-! #### 4.3 Universal Act Envelope Pre-Check (Laws 30, 42b, 44, 49) -/

def sliceCheckVerifier (vers : List VerifierId) (vid : VerifierId) : Bool :=
  vers.contains vid

def sliceIsActiveVer (bp : BasePolicySlice) (vid : VerifierId) : Bool :=
  bp.activeVerifiers.contains vid

def sliceJudgeSignIn (vers : List VerifierId) (vid : VerifierId) : Verdict :=
  if vers.contains vid then .accept else .refuse 302

def sliceJudgeRevVer (_ls : AcceptedLog) (_a : StampedAct) (_vid : VerifierId) : Verdict :=
  .accept

def sliceCheckPre (_ls : AcceptedLog) (vers : List VerifierId) (a : StampedAct) : Verdict :=
  if a.raw.actSteps > sliceCeilings.maxActSteps || a.raw.actBytes > sliceCeilings.maxActBytes then .refuse 491
  else if a.raw.sender.isPerson && a.cause.isSome then .refuse 421
  else if (match a.cause with | some c => decide (c.depth > sliceCeilings.maxCauseDepth) | none => false) then .refuse 441
  else if (match a.raw.auth with | some auth => !sliceCheckVerifier vers auth.verifier | none => false) then .refuse 301
  else .accept

/-! #### 4.4 Weighted Governance & Base Policy Projections Over `slice .govAuth` -/

def initGov (p0 : PersonId) : GovState :=
  { owners := [(p0, 1)], threshold := 1, closed := false,
    silence := { enabled := false, timeout := 0 } }

def nodupNat : List Nat → Bool
  | []      => true
  | x :: xs => !(xs.contains x) && nodupNat xs

def validGovB (isBase : Bool) (g : GovState) : Bool :=
  nodupNat (g.owners.map Prod.fst) &&
  g.owners.all (fun x => decide (1 ≤ x.2)) &&
  decide (1 ≤ g.threshold) &&
  decide (g.threshold ≤ totalWeight g.owners) &&
  (if g.owners.length ≥ 2 then g.owners.all (fun x => decide (x.2 < g.threshold)) else true) &&
  (if isBase && (g.owners.length ≥ 3) then
     g.owners.all (fun x => decide (g.threshold ≤ totalWeight g.owners - x.2))
   else true) &&
  (if isBase then !g.closed else true)

/-- Atomic `(w, T)` projection for silence removal (Law 21 + Amendment A2 + W+16):
    tries `(rem, pT)` first, and if no valid threshold exists for the remaining
    weights (e.g. `[5,5,1,1] → [5,1,1]`), atomically projects to equal unit weights
    with strict majority threshold into `ValidGov isBase`! -/
def projectRemoveSilent (isBase : Bool) (g : GovState) (tgt : PersonId) (pT : Nat) : GovState :=
  let rem := g.owners.filter (fun x => x.1 != tgt)
  let g1 := { g with owners := rem, threshold := pT }
  if validGovB isBase g1 then g1
  else
    let eqOs := rem.map (fun x => (x.1, 1))
    let eqT := if eqOs.length ≤ 1 then 1 else eqOs.length / 2 + 1
    { g with owners := eqOs, threshold := eqT }

def hasMatureChallengeB (chals : List (PersonId × Timestamp)) (tgt : PersonId)
    (timeout now : Timestamp) : Bool :=
  chals.any (fun c => c.1 == tgt && decide (now ≥ c.2 + timeout))

/-- Unified coalgebraic view over `slice .govAuth log` (ONE exhaustive `ActPayload` fold!). -/
structure GovFiberView where
  gov              : GovState
  limits           : LaneLimits
  keys             : List (PersonId × KeyId)
  signedIn         : List PersonId
  delegated        : List (PartId × Party)
  globalRules      : List (RuleId × VMProg)
  grants           : List GrantSpec
  revoked          : List PermId
  reactions        : List (ReactionId × PartId × VMProg × PermId)
  releases         : List ReleaseSpec
  revokedVerifiers : List VerifierId
  optInSigLanes    : List LaneId
  challenges       : List (PersonId × Timestamp)

def initGovView (gen : PersonId × KeyId) : GovFiberView :=
  { gov := initGov gen.1, limits := sliceCapLimits, keys := [gen], signedIn := [],
    delegated := [], globalRules := [], grants := [], revoked := [], reactions := [],
    releases := [], revokedVerifiers := [], optInSigLanes := [], challenges := [] }

def stepGovAct (isBase : Bool) (v : GovFiberView) (act : GovAction) (now : Timestamp) : GovFiberView :=
  match act with
  | .addOwner p w        => { v with gov := { v.gov with owners := v.gov.owners ++ [(p, w)] } }
  | .removeOwner p       => { v with gov := { v.gov with owners := v.gov.owners.filter (fun x => x.1 != p) } }
  | .reweight p w        => { v with gov := { v.gov with owners := v.gov.owners.map (fun x => if x.1 == p then (x.1, w) else x) } }
  | .changeT newT        => { v with gov := { v.gov with threshold := newT } }
  | .closeLane           => { v with gov := { v.gov with closed := true } }
  | .compound os newT cl => { v with gov := { v.gov with owners := os, threshold := newT, closed := cl } }
  | .setSilence cfg      => { v with gov := { v.gov with silence := cfg } }
  | .challengeSilent tgt => { v with challenges := v.challenges ++ [(tgt, now)] }
  | .removeSilent tgt pT =>
      { v with
        gov := projectRemoveSilent isBase v.gov tgt pT
        challenges := v.challenges.filter (fun c => c.1 != tgt) }
  | .updateBaseRules _ rid prog _ => { v with globalRules := v.globalRules ++ [(rid, prog)] }
  | .delegateBaseRule pt d        => { v with delegated := v.delegated ++ [(pt, d)] }
  | .setOptInSig l en =>
      let rest := v.optInSigLanes.filter (fun x => x != l)
      { v with optInSigLanes := if en then rest ++ [l] else rest }

def stepGovView (isBase : Bool) (v : GovFiberView) (a : StampedAct) : GovFiberView :=
  match a.raw.payload with
  | .govAct act _ => stepGovAct isBase v act a.time
  | .setLimits lim _ => { v with limits := lim }
  | .registerKey o k => { v with keys := v.keys ++ [(o, k)] }
  | .signInRecord p _ => { v with signedIn := v.signedIn ++ [p] }
  | .grantPerm spec => { v with grants := v.grants ++ [spec] }
  | .revokePerm pid => { v with revoked := v.revoked ++ [pid] }
  | .revokeVerifier vid => { v with revokedVerifiers := v.revokedVerifiers ++ [vid] }
  | .installCode site cid pt prog lperm =>
      match site with
      | .storedReaction =>
          match lperm with
          | some lp => { v with reactions := v.reactions ++ [(cid, pt, prog, lp)] }
          | none => v
      | .laneRule | .indexFold | .signInVerifier => v
  | .grantRelease rel => { v with releases := v.releases ++ [rel] }
  | .heartbeat =>
      match a.raw.sender with
      | .person p => { v with challenges := v.challenges.filter (fun c => c.1 != p) }
      | _         => v
  | .writeFact _ _ _ _ _ | .callOutIntent _ _ | .callOutResult _ _ _
  | .putBlobRef _ _ _ _ _ | .eraseBlobAct _ _ | .customWaist2 _ _ _ => v

def readGovFiber (ls : AcceptedLog) : GovFiberView :=
  (slice .govAuth ls.entries).foldl (stepGovView (ls.lane == baseLane)) (initGovView ls.genesis)

def sliceReadGov (ls : AcceptedLog) : GovState := (readGovFiber ls).gov

def sliceIsOptInSig (baseLs : AcceptedLog) (l : LaneId) : Bool :=
  (readGovFiber baseLs).optInSigLanes.contains l

def sliceHasKeyIn (ls : AcceptedLog) (pid : PersonId) (k : KeyId) : Bool :=
  (readGovFiber ls).keys.any (fun x => x.1 == pid && x.2 == k)

def hasAnyKeyIn (ls : AcceptedLog) (pid : PersonId) : Bool :=
  (readGovFiber ls).keys.any (fun x => x.1 == pid)

def sliceHasSignedInIn (ls : AcceptedLog) (pid : PersonId) : Bool :=
  (readGovFiber ls).signedIn.contains pid

def sliceJudgeRegKey (ls : AcceptedLog) (a : StampedAct) (tgt : PersonId) (_k : KeyId) : Verdict :=
  let gv := readGovFiber ls
  if a.raw.sender == .person tgt || partyIsOwner gv.gov a.raw.sender then .accept
  else .refuse 311

def validVoters (requireSig : Bool) (regKeys : List (PersonId × KeyId))
    (voices : List (PersonId × Option Sig)) : List PersonId :=
  if requireSig then
    (voices.filter (fun (pid, ms) =>
      match ms with
      | some sig => regKeys.any (fun x => x.1 == pid && x.2 == sig.key) &&
                    sliceVerifySig sig.key sig.payloadHash sig
      | none     => false)).map Prod.fst
  else
    voices.map Prod.fst

def ownerPrecondOk (isBase : Bool) (ls : AcceptedLog) (pid : PersonId) : Bool :=
  (pid == ls.genesis.1 || sliceHasSignedInIn ls pid) &&
  (if isBase then hasAnyKeyIn ls pid else true)

def sliceReadBasePolicy (ls : AcceptedLog) (bp : BasePoint) : BasePolicySlice :=
  let v := readGovFiber ls
  { basePt := bp
    capLimits := sliceCapLimits
    activeVerifiers := sliceActiveVerifiers.filter (fun vid => !v.revokedVerifiers.contains vid)
    registeredKeys := v.keys
    signedInPersons := v.signedIn
    optInSigLanes := v.optInSigLanes
    baseRuleDelegated := v.delegated
    wideningAllowed := false
    globalRules := v.globalRules }

def sliceJudgeGov (isBase : Bool) (ls : AcceptedLog) (bp : BasePolicySlice)
    (act : GovAction) (voices : List (PersonId × Option Sig)) (a : StampedAct) : Verdict :=
  let gv := readGovFiber ls
  let g := gv.gov
  let reqSig := isBase || bp.optInSigLanes.contains ls.lane
  let vw := voiceWeight g (validVoters reqSig bp.registeredKeys voices)
  let fiveOk (preOk : Bool) : Verdict :=
    if vw < g.threshold then .refuse 171
    else if !preOk then .refuse 161
    else if !validGovB isBase (stepGovAct isBase gv act a.time).gov then .refuse 181
    else .accept
  match act with
  | .addOwner p _      => fiveOk (ownerPrecondOk isBase ls p)
  | .compound os _ _   => fiveOk (os.all (fun x => ownerPrecondOk isBase ls x.1))
  | .removeOwner _     => fiveOk true
  | .reweight _ _      => fiveOk true
  | .changeT _         => fiveOk true
  | .closeLane         => fiveOk true
  | .setSilence _      => if vw < g.threshold then .refuse 211 else .accept
  | .challengeSilent tgt => if g.silence.enabled && isOwner g tgt then .accept else .refuse 212
  | .removeSilent tgt _ =>
      if g.silence.enabled && isOwner g tgt &&
         hasMatureChallengeB gv.challenges tgt g.silence.timeout a.time &&
         validGovB isBase (stepGovAct isBase gv act a.time).gov
      then .accept else .refuse 213
  | .updateBaseRules pt _ _ widens =>
      if !isBase then .refuse 101
      else if widens && !bp.wideningAllowed then .refuse 103
      else if vw ≥ g.threshold || bp.baseRuleDelegated.contains (pt, a.raw.sender) then .accept
      else .refuse 221
  | .delegateBaseRule _ _ =>
      if isBase && vw ≥ g.threshold then .accept else .refuse 222
  | .setOptInSig _ _ =>
      if isBase && vw ≥ g.threshold then .accept else .refuse 223

def limitsLeB (a b : LaneLimits) : Bool :=
  decide (a.maxOpsPerAct ≤ b.maxOpsPerAct) &&
  decide (a.maxBytesPerAct ≤ b.maxBytesPerAct) &&
  decide (a.maxActsPerTurn ≤ b.maxActsPerTurn) &&
  decide (a.maxQuotaPerRootPart ≤ b.maxQuotaPerRootPart)

def sliceReadLimits (ls : AcceptedLog) : LaneLimits := (readGovFiber ls).limits

def sliceJudgeLimits (ls : AcceptedLog) (bp : BasePolicySlice) (lim : LaneLimits)
    (voices : List (PersonId × Option Sig)) : Verdict :=
  let g := sliceReadGov ls
  if voiceWeight g (voices.map Prod.fst) ≥ g.threshold && limitsLeB lim bp.capLimits then .accept
  else .refuse 501

/-! #### 4.5 Bimodal Permission DAG Over `readGovFiber` (Laws 23–29) -/

def findGrant (grants : List GrantSpec) (pid : PermId) : Option GrantSpec :=
  grants.find? (fun sp => sp.permId == pid)

def isRevoked (revoked : List PermId) (pid : PermId) : Bool :=
  revoked.contains pid

def evalPermFuel : Nat → List GrantSpec → List PermId → PermId → Option (GrantSpec × List Right)
  | 0, _, _, _ => none
  | fuel + 1, grants, revoked, pid =>
    if isRevoked revoked pid then none
    else match findGrant grants pid with
    | none => none
    | some spec =>
      match spec.kind with
      | .give => some (spec, spec.rights)
      | .borrow =>
        match spec.fromPerm with
        | none => none
        | some par =>
          match evalPermFuel fuel grants revoked par with
          | none => none
          | some (_, parRs) => some (spec, spec.rights.filter (fun r => parRs.contains r))

def evalPerm (v : GovFiberView) (pid : PermId) : Option (GrantSpec × List Right) :=
  evalPermFuel v.grants.length v.grants v.revoked pid

def slicePermMeta (ls : AcceptedLog) (pid : PermId) : Option GrantSpec :=
  (evalPerm (readGovFiber ls) pid).map Prod.fst

def sliceCanRight (ls : AcceptedLog) (who : Party) (pt : PartId) (r : Right) : Bool :=
  if who == .system then false
  else
    let v := readGovFiber ls
    partyIsOwner v.gov who ||
    v.grants.any (fun spec =>
      if spec.holder == who && spec.part == pt then
        match evalPerm v spec.permId with
        | some (_, rs) => rs.contains r
        | none => false
      else false)

def permUsedBad (v : GovFiberView) (used : Option PermId) (k : GrantKind) : Bool :=
  match used with
  | none => false
  | some upid =>
    match evalPerm v upid with
    | some (uSpec, _) => uSpec.kind == .borrow && k == .give
    | none => true

def permRevokeBad (v : GovFiberView) (used : Option PermId) (targetPid : PermId) : Bool :=
  match used with
  | none => false
  | some upid =>
    match evalPerm v upid with
    | some (uSpec, _) =>
      uSpec.kind == .borrow && (targetPid == upid || uSpec.fromPerm == some targetPid)
    | none => true

def sliceJudgePerm (ls : AcceptedLog) (a : StampedAct) : Sum GrantSpec PermId → Verdict
  | .inl spec =>
      let v := readGovFiber ls
      if v.gov.closed then .refuse 203
      else if permLaneOf spec.permId != ls.lane then .refuse 241
      else if (findGrant v.grants spec.permId).isSome then .refuse 242
      else if spec.holder == .system then .refuse 231
      else if spec.giver != a.raw.sender then .refuse 243
      else if !spec.rights.all (fun r => sliceCanRight ls spec.giver spec.part r) then .refuse 244
      else if spec.kind == .give && !spec.holder.isPerson then .refuse 251
      else if permUsedBad v a.raw.usedPerm spec.kind then .refuse 252
      else match spec.kind with
      | .give => .accept
      | .borrow =>
          match spec.fromPerm.bind (evalPerm v) with
          | some (parSpec, _) =>
              if parSpec.holder == spec.giver && parSpec.part == spec.part then .accept
              else .refuse 254
          | none => .refuse 253
  | .inr targetPid =>
      let v := readGovFiber ls
      if permRevokeBad v a.raw.usedPerm targetPid then .refuse 255
      else if partyIsOwner v.gov a.raw.sender ||
              (match evalPerm v targetPid with | some (tSpec, _) => tSpec.giver == a.raw.sender | none => false)
      then .accept else .refuse 281

/-! #### 4.6 Per-Part Fiber View-Functor, Three-State Overlay, Indexes, Quotas & Gate -/

def updateRow (rows : List (EntityId × FactKey × RowVal))
    (e : EntityId) (k : FactKey) (rv : RowVal) : List (EntityId × FactKey × RowVal) :=
  if rows.any (fun r => r.1 == e && r.2.1 == k) then
    rows.map (fun r => if r.1 == e && r.2.1 == k then (e, k, rv.over r.2.2) else r)
  else
    rows ++ [(e, k, rv)]

def findRow (rows : List (EntityId × FactKey × RowVal))
    (e : EntityId) (k : FactKey) : Option RowVal :=
  (rows.find? (fun r => r.1 == e && r.2.1 == k)).map (fun r => r.2.2)

/-- Unified coalgebraic view over `slice (.part pt) log` (ONE exhaustive `ActPayload` fold
    with REAL `indexFold` evaluation over real part rows and `.putBlobRef` digest rows!). -/
structure PartFiberView where
  rows         : List (EntityId × FactKey × RowVal)
  basedOns     : List (ActId × Option ActId)
  writes       : List (EntityId × FactKey × ActId × StampedAct)
  intents      : List ActId
  laneRules    : List VMProg
  indexProgs   : List (IndexId × VMProg)
  staleIndices : List IndexId

def emptyPartView : PartFiberView :=
  { rows := [], basedOns := [], writes := [], intents := [], laneRules := [],
    indexProgs := [], staleIndices := [] }

def stepPartView (v : PartFiberView) (a : StampedAct) : PartFiberView :=
  match a.raw.payload with
  | .writeFact _ e k rv _ =>
      let rows' := updateRow v.rows e k rv
      let basedOns' := v.basedOns ++ [(a.actId, a.raw.basedOn)]
      let obs' : ObservableRead := { rows := rows', basedOns := basedOns', indexStale := [] }
      let newlyStale := v.indexProgs.filterMap (fun (cid, prog) =>
        if (sliceRunVM a.edition .indexFold prog
              sliceCeilings.maxActSteps sliceCeilings.maxActBytes obs').ok
        then none else some cid)
      { v with
        rows := rows'
        basedOns := basedOns'
        writes := v.writes ++ [(e, k, a.actId, a)]
        staleIndices := v.staleIndices ++ newlyStale }
  | .putBlobRef _ e k d _ =>
      let rows' := updateRow v.rows e k (.value (.digest d))
      let basedOns' := v.basedOns ++ [(a.actId, a.raw.basedOn)]
      { v with
        rows := rows'
        basedOns := basedOns'
        writes := v.writes ++ [(e, k, a.actId, a)] }
  | .callOutIntent _ _ => { v with intents := v.intents ++ [a.actId] }
  | .installCode site cid _ prog _ =>
      match site with
      | .laneRule  => { v with laneRules := v.laneRules ++ [prog] }
      | .indexFold =>
          let rest := v.indexProgs.filter (fun x => x.1 != cid)
          { v with indexProgs := rest ++ [(cid, prog)] }
      | .signInVerifier | .storedReaction => v
  | .govAct _ _ | .grantPerm _ | .revokePerm _ | .revokeVerifier _ | .registerKey _ _
  | .signInRecord _ _ | .grantRelease _ | .setLimits _ _ | .callOutResult _ _ _
  | .eraseBlobAct _ _ | .heartbeat | .customWaist2 _ _ _ => v

def readPartView (ls : AcceptedLog) (pt : PartId) (atIdx : Option Nat) : PartFiberView :=
  let entries := match atIdx with | none => ls.entries | some n => ls.entries.take n
  (slice (.part pt) entries).foldl stepPartView emptyPartView

def sliceReadPartFiber (ls : AcceptedLog) (pt : PartId) (atIdx : Option Nat) : ObservableRead :=
  let v := readPartView ls pt atIdx
  { rows := v.rows, basedOns := v.basedOns, indexStale := v.staleIndices.map (fun id => (id, true)) }

/-- Three-state overlay (`RowVal.over`) where parent `.hide` never leaks into child. -/
def sliceOverlayRead (child par : ObservableRead) : ObservableRead :=
  let fromChild := child.rows.filterMap (fun (e, k, rvC) =>
    match rvC with
    | .hide    => some (e, k, .hide)
    | .value v => some (e, k, .value v)
    | .inherit =>
      match findRow par.rows e k with
      | some (.value v) => some (e, k, .value v)
      | _               => none)
  let fromPar := par.rows.filterMap (fun (e, k, rvP) =>
    if child.rows.any (fun r => r.1 == e && r.2.1 == k) then none
    else match rvP with
      | .value v => some (e, k, .value v)
      | _        => none)
  { rows := fromChild ++ fromPar, basedOns := child.basedOns, indexStale := child.indexStale }

def sliceReadPartGate (child : AcceptedLog) (parOpt : Option AcceptedLog)
    (u : Party) (pt : PartId) (idx : Option Nat) : Option ObservableRead :=
  if !sliceCanRight child u pt .see then none
  else
    let childRd := sliceReadPartFiber child pt idx
    match parOpt with
    | none => some childRd
    | some par =>
      if sliceCanRight par u pt .see then
        some (sliceOverlayRead childRd (sliceReadPartFiber par pt idx))
      else
        some childRd

def latestCellActId (pv : PartFiberView) (e : EntityId) (k : FactKey) : Option ActId :=
  pv.writes.foldl (fun acc w => if w.1 == e && w.2.1 == k then some w.2.2.1 else acc) none

def rootLenderFuel : Nat → List GrantSpec → PermId → Option Party
  | 0, _, _ => none
  | fuel + 1, grants, pid =>
    match findGrant grants pid with
    | none => none
    | some spec =>
      match spec.kind with
      | .give => some spec.holder
      | .borrow =>
        match spec.fromPerm with
        | none => some spec.holder
        | some par =>
          match rootLenderFuel fuel grants par with
          | some p => some p
          | none   => some spec.holder

def rootLenderOf (gv : GovFiberView) (a : StampedAct) : Party :=
  match a.raw.usedPerm with
  | none => a.raw.sender
  | some pid => (rootLenderFuel gv.grants.length gv.grants pid).getD a.raw.sender

def slicePartyCount (ls : AcceptedLog) (who : Party) (pt : PartId) : Nat :=
  let gv := readGovFiber ls
  let pv := readPartView ls pt none
  pv.writes.foldl (fun acc w => if rootLenderOf gv w.2.2.2 == who then acc + 1 else acc) 0

def sliceIndexIsStale (ls : AcceptedLog) (pt : PartId) (idxId : IndexId) : Bool :=
  (readPartView ls pt none).staleIndices.contains idxId

def sliceJudgePart (ed : EditionId) (ls : AcceptedLog) (bp : BasePolicySlice) (a : StampedAct)
    (pt : PartId) (op : PartOp) : Verdict :=
  let gv := readGovFiber ls
  if gv.gov.closed then .refuse 201
  else if !sliceCanRight ls a.raw.sender pt .write then .refuse 245
  else
    let lim := gv.limits
    if a.raw.actSteps > lim.maxOpsPerAct || a.raw.actBytes > lim.maxBytesPerAct then .refuse 502
    else if slicePartyCount ls (rootLenderOf gv a) pt ≥ lim.maxQuotaPerRootPart then .refuse 503
    else
      let pv := readPartView ls pt none
      let fixedOk : Verdict :=
        match op with
        | .replaces e k tid =>
            if !sliceCanRight ls a.raw.sender pt .see then .refuse 391
            else if latestCellActId pv e k == some tid then .accept
            else .refuse 392
        | .callOutRes intentId =>
            if pv.intents.contains intentId then .accept else .refuse 151
        | .blobRef d pop =>
            if d == pop then .accept else .refuse 461
        | .plain => .accept
      match fixedOk with
      | .refuse r => .refuse r
      | .accept =>
          -- Fundamental Fibration Law (Law 13b + A4): rule sees ONLY Obs(sender) ∩ Obs(pt)
          let emptyRd : ObservableRead := { rows := [], basedOns := [], indexStale := [] }
          let obs := if sliceCanRight ls a.raw.sender pt .see
                     then { rows := pv.rows, basedOns := pv.basedOns, indexStale := [] }
                     else emptyRd
          let allRules := bp.globalRules.map Prod.snd ++ pv.laneRules
          if allRules.all (fun prog =>
              (sliceRunVM ed .laneRule prog lim.maxOpsPerAct lim.maxBytesPerAct obs).ok)
          then .accept
          else .refuse 131

def sliceJudgeInstall (ls : AcceptedLog) (a : StampedAct) (site : CodeSite)
    (_cid : Nat) (pt : PartId) (_prog : VMProg) (lperm : Option PermId) : Verdict :=
  let gv := readGovFiber ls
  let siteOk := match site with
    | .storedReaction => (lperm.bind (evalPerm gv)).isSome
    | .laneRule | .indexFold | .signInVerifier => true
  if !gv.gov.closed && (partyIsOwner gv.gov a.raw.sender || sliceCanRight ls a.raw.sender pt .write) && siteOk
  then .accept else .refuse 422

/-! #### 4.7 Refused Receipts, Blob Gates, IFC Releases & VM-Driven Core Reactions (Laws 40–48) -/

def sliceGateBlobRead (ls : AcceptedLog) (u : Party) (pt : PartId) (val : Option Bytes) : Option Bytes :=
  if sliceCanRight ls u pt .see then val else none

def sliceGateBlobErase (ls : AcceptedLog) (caller : Party) (pt : PartId) : Option Unit :=
  if sliceCanRight ls caller pt .write then some () else none

def sliceReadRefusedIn (log : List LaneLogEntry) (g : GovState)
    (u : Party) (aid : ActId) : Option Receipt :=
  match log.find? (fun e => e.act.actId == aid && !e.verdict.isAccept) with
  | none => none
  | some e =>
    if u == e.receipt.sender || partyIsOwner g u then some e.receipt else none

def sliceLaneReleases (ls : AcceptedLog) : List ReleaseSpec :=
  let gv := readGovFiber ls
  gv.releases.filter (fun rel =>
    (evalPerm gv rel.fromPerm).isSome &&
    sliceCanRight ls (.person rel.grantor) rel.srcPart .see)

def sliceJudgeRelease (ls : AcceptedLog) (rel : ReleaseSpec) : Verdict :=
  let gv := readGovFiber ls
  if (evalPerm gv rel.fromPerm).isSome &&
     sliceCanRight ls (.person rel.grantor) rel.srcPart .see
  then .accept
  else .refuse 451

def findReaction (gv : GovFiberView) (rid : ReactionId) :
    Option (PartId × VMProg × PermId) :=
  (gv.reactions.find? (fun r => r.1 == rid)).map Prod.snd

def sliceMkReaction (fullLog : List LaneLogEntry) (ls : AcceptedLog)
    (rid : ReactionId) (trigger : StampedAct) : Option StampedAct :=
  let alreadyFired := fullLog.any (fun e =>
    match e.act.cause with
    | some c => c.reactionId == rid && c.triggerActId == trigger.actId
    | none   => false)
  if alreadyFired then none
  else
    let nextDepth := match trigger.cause with | none => 1 | some c => c.depth + 1
    if nextDepth > sliceCeilings.maxCauseDepth then none
    else
      let gv := readGovFiber ls
      match findReaction gv rid with
      | none => none
      | some (dstPart, prog, lenderPerm) =>
        if !(evalPerm gv lenderPerm).isSome then none
        else
          let obs : ObservableRead := match trigger.raw.payload.targetPart? with
            | none      => { rows := [], basedOns := [], indexStale := [] }
            | some pSrc => sliceReadPartFiber ls pSrc none
          let res := sliceRunVM trigger.edition .storedReaction prog
            sliceCeilings.maxActSteps sliceCeilings.maxActBytes obs
          if !res.ok then none
          else
            let mkEm (pl : ActPayload) (vpt : PartId) : StampedAct := {
              actId := trigger.actId + 1
              time := trigger.time
              edition := trigger.edition
              basePt := trigger.basePt
              cause := some { triggerActId := trigger.actId, reactionId := rid, depth := nextDepth }
              raw := {
                sender := .reaction rid
                auth := none
                usedPerm := some lenderPerm
                payload := pl
                basedOn := some trigger.actId
                versionParts := [vpt]
                actSteps := 1
                actBytes := 1
                sig := none
              }
            }
            match res.output with
            | .digest d :: _ =>
                let pOut := trigger.raw.payload.targetPart?.getD dstPart
                let netOk := match trigger.raw.payload.targetPart? with
                  | none => true
                  | some pSrc =>
                      (sliceLaneReleases ls).any (fun rel =>
                        rel.srcPart == pSrc && rel.toNetwork)
                if !netOk then none
                else some (mkEm (.callOutIntent pOut d) pOut)
            | _ =>
                let ifcOk := match trigger.raw.payload.targetPart? with
                  | none => true
                  | some pSrc =>
                    pSrc == dstPart ||
                    (sliceLaneReleases ls).any (fun rel =>
                      rel.srcPart == pSrc && rel.dstPart == some dstPart)
                if !ifcOk then none
                else some (mkEm (.writeFact dstPart 0 0 (.value (.nat 1)) none) dstPart)

/-! #### 4.8 Assembling `sliceMechanisms` & `sliceSystem` -/

def sliceMechanisms : SliceParams where
  crypto          := sliceCrypto
  ceilings        := sliceCeilings
  runVM           := sliceRunVM
  opCost          := sliceOpCost
  laneBasePt      := sliceLaneBasePt
  checkPre        := sliceCheckPre
  isActiveVer     := sliceIsActiveVer
  isOptInSig      := sliceIsOptInSig
  readBasePolicy  := sliceReadBasePolicy
  readGov         := sliceReadGov
  readLimits      := sliceReadLimits
  judgeGov        := sliceJudgeGov
  judgeLimits     := sliceJudgeLimits
  permMeta        := slicePermMeta
  canRight        := sliceCanRight
  judgePerm       := sliceJudgePerm
  readPartGate    := sliceReadPartGate
  indexIsStale    := sliceIndexIsStale
  partyCount      := slicePartyCount
  judgePart       := sliceJudgePart
  judgeInstall    := sliceJudgeInstall
  judgeRevVer     := sliceJudgeRevVer
  judgeRegKey     := sliceJudgeRegKey
  judgeSignIn     := sliceJudgeSignIn
  readRefusedIn   := sliceReadRefusedIn
  laneReleases    := sliceLaneReleases
  judgeRelease    := sliceJudgeRelease
  mkReaction      := sliceMkReaction
  gateBlobRead    := sliceGateBlobRead
  gateBlobErase   := sliceGateBlobErase
  hasKeyIn        := sliceHasKeyIn
  hasSignedInIn   := sliceHasSignedInIn

def sliceSystem : W1System := sliceShell sliceMechanisms

/-! Projection lemmas for `sliceMechanisms` so law proofs never unfold the whole struct bundle. -/
private theorem sm_checkPre       : sliceMechanisms.checkPre       = sliceCheckPre       := rfl
private theorem sm_judgeGov       : sliceMechanisms.judgeGov       = sliceJudgeGov       := rfl
private theorem sm_judgeLimits    : sliceMechanisms.judgeLimits    = sliceJudgeLimits    := rfl
private theorem sm_judgePerm      : sliceMechanisms.judgePerm      = sliceJudgePerm      := rfl
private theorem sm_judgePart      : sliceMechanisms.judgePart      = sliceJudgePart      := rfl
private theorem sm_judgeInstall   : sliceMechanisms.judgeInstall   = sliceJudgeInstall   := rfl
private theorem sm_judgeRevVer    : sliceMechanisms.judgeRevVer    = sliceJudgeRevVer    := rfl
private theorem sm_judgeRegKey    : sliceMechanisms.judgeRegKey    = sliceJudgeRegKey    := rfl
private theorem sm_judgeSignIn    : sliceMechanisms.judgeSignIn    = sliceJudgeSignIn    := rfl
private theorem sm_readBasePolicy : sliceMechanisms.readBasePolicy = sliceReadBasePolicy := rfl
private theorem sm_permMeta       : sliceMechanisms.permMeta       = slicePermMeta       := rfl
private theorem sm_readPartGate   : sliceMechanisms.readPartGate   = sliceReadPartGate   := rfl
private theorem sm_readRefusedIn  : sliceMechanisms.readRefusedIn  = sliceReadRefusedIn  := rfl
private theorem sm_mkReaction     : sliceMechanisms.mkReaction     = sliceMkReaction     := rfl
private theorem sm_isActiveVer    : sliceMechanisms.isActiveVer    = sliceIsActiveVer    := rfl
private theorem sm_isOptInSig     : sliceMechanisms.isOptInSig     = sliceIsOptInSig     := rfl
private theorem sm_laneBasePt     : sliceMechanisms.laneBasePt     = sliceLaneBasePt     := rfl
private theorem sm_gateBlobRead   : sliceMechanisms.gateBlobRead   = sliceGateBlobRead   := rfl
private theorem sm_gateBlobErase  : sliceMechanisms.gateBlobErase  = sliceGateBlobErase  := rfl

/-! ===========================================================================
    SECTION 5 — CORE COALGEBRAIC LEMMAS & REACHABILITY INVARIANT
    =========================================================================== -/

private theorem beq_party_iff (a b : Party) : (a == b) = true ↔ a = b := by
  cases a <;> cases b <;> simp [BEq.beq, instBEqParty.beq]

private instance : LawfulBEq Party where
  eq_of_beq h := (beq_party_iff _ _).mp h
  rfl := (beq_party_iff _ _).mpr rfl

private theorem beq_right_iff (a b : Right) : (a == b) = true ↔ a = b := by
  cases a <;> cases b <;> decide

private instance : LawfulBEq Right where
  eq_of_beq h := (beq_right_iff _ _).mp h
  rfl := (beq_right_iff _ _).mpr rfl

private theorem beq_grantKind_iff (a b : GrantKind) : (a == b) = true ↔ a = b := by
  cases a <;> cases b <;> decide

private instance : LawfulBEq GrantKind where
  eq_of_beq h := (beq_grantKind_iff _ _).mp h
  rfl := (beq_grantKind_iff _ _).mpr rfl

/-! #### 5.1 `NatMap` & Universal `slice` Functor Lemmas -/

private theorem natMap_any_of_get {α : Type} {m : NatMap α} {p : α → Bool} {k : Nat} {x : α}
    (hg : nmGet m k = some x) (hp : p x = true) : nmAny p m = true := by
  induction m generalizing k with
  | nil => cases hg
  | cons v t ih =>
    cases k with
    | zero =>
      simp only [nmGet, List.getElem?_cons_zero] at hg; subst hg
      simp only [nmAny, List.any_cons, hp, Bool.true_or]
    | succ n =>
      simp only [nmGet, List.getElem?_cons_succ] at hg
      have ht := ih hg
      simp only [nmAny, List.any_cons, ht, Bool.or_true]

private theorem natMap_any_set {α : Type} (m : NatMap α) (p : α → Bool) (k : Nat) (x : α)
    (hmono : ∀ old, nmGet m k = some old → p old = true → p x = true)
    (hany : nmAny p m = true) : nmAny p (nmSet m k x) = true := by
  induction k generalizing m with
  | zero =>
    cases m with
    | nil => cases hany
    | cons v t =>
      simp only [nmSet, nmPut, List.tail_cons, nmAny, List.any_cons] at hany ⊢
      rcases Bool.or_eq_true_iff.mp hany with hv | ht
      · cases v with
        | none => cases hv
        | some y => exact Bool.or_eq_true_iff.mpr (Or.inl (hmono y rfl hv))
      · exact Bool.or_eq_true_iff.mpr (Or.inr ht)
  | succ n ih =>
    cases m with
    | nil => cases hany
    | cons v t =>
      simp only [nmSet, nmPut, List.headD_cons, List.tail_cons, nmAny, List.any_cons] at hany ⊢
      rcases Bool.or_eq_true_iff.mp hany with hv | ht
      · exact Bool.or_eq_true_iff.mpr (Or.inl hv)
      · exact Bool.or_eq_true_iff.mpr (Or.inr (ih t (fun old hg => hmono old hg) ht))

private theorem natMap_fold_append_acc {α β : Type} (f : α → List β) (m : NatMap α)
    (acc : List β) (r : β) (hr : r ∈ acc) :
    r ∈ nmFold (fun a v => a ++ f v) m acc := by
  induction m generalizing acc with
  | nil => exact hr
  | cons v t ih =>
    cases v with
    | none => exact ih acc hr
    | some x => exact ih (acc ++ f x) (List.mem_append_left _ hr)

private theorem natMap_fold_append_mem {α β : Type} (f : α → List β) (m : NatMap α)
    {k : Nat} {x : α} {r : β} (hg : nmGet m k = some x) (hr : r ∈ f x) (acc : List β) :
    r ∈ nmFold (fun a v => a ++ f v) m acc := by
  induction m generalizing k acc with
  | nil => cases hg
  | cons v t ih =>
    cases k with
    | zero =>
      simp only [nmGet, List.getElem?_cons_zero] at hg
      subst hg
      exact natMap_fold_append_acc f t (acc ++ f x) r (List.mem_append_right _ hr)
    | succ n =>
      simp only [nmGet, List.getElem?_cons_succ] at hg
      cases v with
      | none => exact ih hg acc
      | some y => exact ih hg (acc ++ f y)

/-- Universal Slice Functor Homomorphism: `slice f (xs ++ ys) = slice f xs ++ slice f ys`. -/
private theorem slice_append (f : Fiber) (xs ys : List StampedAct) :
    slice f (xs ++ ys) = slice f xs ++ slice f ys :=
  List.filter_append xs ys

/-- Universal Slice Non-Interference Lemma: appending an act outside fiber `f`
    leaves `slice f` identically unchanged! -/
private theorem slice_append_ne (f : Fiber) (xs : List StampedAct) (a : StampedAct)
    (hne : actFiber a.raw.payload ≠ some f) :
    slice f (xs ++ [a]) = slice f xs := by
  unfold slice
  rw [List.filter_append]
  have hb : fiberMatches f (actFiber a.raw.payload) = false := by
    cases h : actFiber a.raw.payload with
    | none => rfl
    | some f' =>
      cases f with
      | govAuth =>
        cases f' with
        | govAuth => exact absurd h hne
        | part _ => rfl
      | part p1 =>
        cases f' with
        | govAuth => rfl
        | part p2 =>
          have hp : p1 ≠ p2 := fun heq => hne (by rw [h, heq])
          exact beq_false_of_ne hp
  simp [hb]

private theorem slice_append_eq (f : Fiber) (xs : List StampedAct) (a : StampedAct)
    (heq : actFiber a.raw.payload = some f) :
    slice f (xs ++ [a]) = slice f xs ++ [a] := by
  unfold slice
  rw [List.filter_append]
  have hb : fiberMatches f (actFiber a.raw.payload) = true := by
    rw [heq]; cases f <;> simp [fiberMatches]
  simp [hb]

private theorem isPurePartWrite_iff (p : PartId) (pl : ActPayload) :
    pl.isPurePartWrite p = true ↔ ∃ e k rv rep, pl = .writeFact p e k rv rep := by
  cases pl with
  | writeFact p' e k rv rep =>
    simp only [ActPayload.isPurePartWrite, beq_iff_eq]
    constructor
    · intro h; subst h; exact ⟨e, k, rv, rep, rfl⟩
    · rintro ⟨_, _, _, _, h⟩; injection h
  | _ => simp [ActPayload.isPurePartWrite]

/-! #### 5.2 Metered VM Invariant (Laws 11 & 12) -/

private theorem vmLoop_bounds (ed : EditionId) (prog : VMProg) (sb bb steps bytes : Nat)
    (stack out : List Val) (view : ObservableRead)
    (hs : steps ≤ sb) (hb : bytes ≤ bb) :
    let res := vmLoop ed prog sb bb steps bytes stack out view
    res.stepsUsed ≤ sb ∧ res.bytesUsed ≤ bb := by
  induction prog generalizing steps bytes stack out with
  | nil => exact ⟨hs, hb⟩
  | cons op rest ih =>
    unfold vmLoop
    dsimp only
    split
    · exact ⟨hs, hb⟩
    · rename_i hns
      have hns' : steps + sliceOpCost ed op ≤ sb := by omega
      split
      · exact ⟨hns', hb⟩
      · split
        · exact ⟨hns', hb⟩
        · rename_i hnb
          have hnb' := Nat.le_of_not_lt hnb
          split
          · exact ⟨hns', hnb'⟩
          · exact ih (steps + sliceOpCost ed op) _ _ _ hns' hnb'

/-! #### 5.3 Governance & Voice Weight Algebraic Lemmas (Laws 16–23, 32–33, 50) -/

private theorem nodupNat_sound : ∀ xs : List Nat, nodupNat xs = true → xs.Nodup
  | [], _ => List.nodup_nil
  | x :: xs, h => by
    unfold nodupNat at h
    simp only [Bool.and_eq_true, Bool.not_eq_true'] at h
    have hnot : x ∉ xs := by
      intro hmem
      have hc : xs.contains x = true := List.elem_eq_true_of_mem hmem
      rw [h.1] at hc; cases hc
    exact List.nodup_cons.mpr ⟨hnot, nodupNat_sound xs h.2⟩

private theorem nodupNat_complete : ∀ xs : List Nat, xs.Nodup → nodupNat xs = true
  | [], _ => rfl
  | x :: xs, h => by
    have ⟨hnot, htail⟩ := List.nodup_cons.mp h
    unfold nodupNat
    simp only [Bool.and_eq_true, Bool.not_eq_true']
    refine ⟨?_, nodupNat_complete xs htail⟩
    cases hc : xs.contains x with
    | false => rfl
    | true =>
      have hmem : x ∈ xs := List.mem_of_elem_eq_true hc
      exact absurd hmem hnot

private theorem validGovB_sound (isBase : Bool) (g : GovState)
    (h : validGovB isBase g = true) : ValidGov isBase g := by
  unfold validGovB at h
  simp only [Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  rcases h with ⟨⟨⟨⟨⟨⟨hnd, hw1⟩, ht1⟩, htot⟩, hge2⟩, hge3⟩, hcl⟩
  refine ⟨nodupNat_sound _ hnd, hw1, ht1, htot, ?_, ?_, ?_⟩
  · intro hlen x hx
    simp only [hlen, ite_true, List.all_eq_true, decide_eq_true_eq] at hge2
    exact hge2 x hx
  · intro hb hlen x hx
    simp only [hb, hlen, decide_eq_true_eq, and_self, ite_true, List.all_eq_true] at hge3
    exact hge3 x hx
  · intro hb
    simp only [hb, ite_true, Bool.not_eq_true'] at hcl
    exact hcl

private theorem validGovB_complete (isBase : Bool) (g : GovState)
    (h : ValidGov isBase g) : validGovB isBase g = true := by
  rcases h with ⟨hnd, hw1, ht1, htot, hge2, hge3, hcl⟩
  unfold validGovB
  simp only [Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq]
  refine ⟨⟨⟨⟨⟨⟨nodupNat_complete _ hnd, hw1⟩, ht1⟩, htot⟩, ?_⟩, ?_⟩, ?_⟩
  · split
    · rename_i hlen; simp only [List.all_eq_true, decide_eq_true_eq]; exact hge2 hlen
    · rfl
  · split
    · rename_i hcond
      simp only [List.all_eq_true, decide_eq_true_eq]
      exact hge3 hcond.1 hcond.2
    · rfl
  · split
    · rename_i hb; simp [hcl hb]
    · rfl

private theorem validGov_init (isBase : Bool) (p0 : PersonId) :
    ValidGov isBase (initGov p0) := by
  refine ⟨by simp [initGov], ?_, by simp [initGov], by simp [initGov, totalWeight], ?_, ?_, ?_⟩
  · intro x hx; simp [initGov] at hx; subst hx; exact Nat.le_refl 1
  · intro hlen; simp [initGov] at hlen
  · intro _ hlen; simp [initGov] at hlen
  · intro _; rfl

private theorem limitsLeB_sound (a b : LaneLimits) (h : limitsLeB a b = true) : a.le b := by
  unfold limitsLeB at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨h.1.1.1, h.1.1.2, h.1.2, h.2⟩

private theorem limits_le_refl (a : LaneLimits) : a.le a :=
  ⟨Nat.le_refl _, Nat.le_refl _, Nat.le_refl _, Nat.le_refl _⟩

private theorem foldl_add_ge_init (f : PersonId → Nat) (xs : List PersonId) (init : Nat) :
    xs.foldl (fun acc p => acc + f p) init = init + xs.foldl (fun acc p => acc + f p) 0 := by
  induction xs generalizing init with
  | nil => simp
  | cons x rest ih =>
    simp only [List.foldl_cons, Nat.zero_add]
    rw [ih (init + f x), ih (f x), Nat.add_assoc]

private theorem eraseDups_nodup_aux {α : Type} [BEq α] [LawfulBEq α] :
    ∀ n (xs : List α), xs.length ≤ n → xs.eraseDups.Nodup
  | 0, [], _ => by simp [List.eraseDups, List.eraseDupsBy, List.eraseDupsBy.loop]
  | 0, _ :: _, h => by simp at h
  | n + 1, [], _ => by simp [List.eraseDups, List.eraseDupsBy, List.eraseDupsBy.loop]
  | n + 1, a :: rest, h => by
    rw [List.eraseDups_cons]
    have hlen : (rest.filter (fun b => !b == a)).length ≤ n := by
      have h1 := List.length_filter_le (fun b => !b == a) rest
      simp only [List.length_cons] at h
      omega
    refine List.nodup_cons.mpr ⟨?_, eraseDups_nodup_aux n _ hlen⟩
    intro hm
    have hm' := (List.mem_eraseDups.mp hm)
    have hf := (List.mem_filter.mp hm').2
    simp at hf

private theorem eraseDups_nodup {α : Type} [BEq α] [LawfulBEq α] (xs : List α) :
    xs.eraseDups.Nodup :=
  eraseDups_nodup_aux xs.length xs (Nat.le_refl _)

private theorem foldl_add_erase_le (f : PersonId → Nat) (x : PersonId) (ys : List PersonId)
    (hmem : x ∈ ys) :
    f x + (ys.erase x).foldl (fun acc p => acc + f p) 0 ≤
      ys.foldl (fun acc p => acc + f p) 0 := by
  induction ys with
  | nil => cases hmem
  | cons y rest ih =>
    simp only [List.foldl_cons, Nat.zero_add]
    by_cases hxy : y = x
    · subst hxy
      simp only [List.erase_cons_head]
      rw [foldl_add_ge_init f rest (f y)]
      exact Nat.le_refl _
    · have hbeq : (y == x) = false := beq_false_of_ne hxy
      simp only [List.erase_cons, hbeq, Bool.false_eq_true, ite_false, List.foldl_cons, Nat.zero_add]
      have hmem' : x ∈ rest := (List.mem_cons.mp hmem).resolve_left (Ne.symm hxy)
      have hih := ih hmem'
      rw [foldl_add_ge_init f (rest.erase x) (f y), foldl_add_ge_init f rest (f y)]
      omega

private theorem foldl_add_subset (f : PersonId → Nat) {xs ys : List PersonId}
    (hnd : xs.Nodup) (hsub : ∀ x ∈ xs, x ∈ ys) :
    xs.foldl (fun acc p => acc + f p) 0 ≤ ys.foldl (fun acc p => acc + f p) 0 := by
  induction xs generalizing ys with
  | nil => simp
  | cons x rest ih =>
    have ⟨hnot, hnd'⟩ := List.nodup_cons.mp hnd
    have hx : x ∈ ys := hsub x List.mem_cons_self
    have hsub' : ∀ z ∈ rest, z ∈ ys.erase x := by
      intro z hz
      have hzx : z ≠ x := fun heq => hnot (heq ▸ hz)
      exact (List.mem_erase_of_ne hzx).mpr (hsub z (List.mem_cons_of_mem x hz))
    have hih := ih hnd' hsub'
    have her := foldl_add_erase_le f x ys hx
    simp only [List.foldl_cons, Nat.zero_add]
    rw [foldl_add_ge_init f rest (f x)]
    omega

private theorem voiceWeight_subset (g : GovState) {xs ys : List PersonId}
    (hsub : ∀ x ∈ xs, x ∈ ys) :
    voiceWeight g xs ≤ voiceWeight g ys := by
  unfold voiceWeight
  refine foldl_add_subset (ownerWeight g) (eraseDups_nodup xs) ?_
  intro x hx
  exact List.mem_eraseDups.mpr (hsub x (List.mem_eraseDups.mp hx))

private theorem validVoters_sub (requireSig : Bool) (regKeys : List (PersonId × KeyId))
    (voices : List (PersonId × Option Sig)) :
    ∀ x ∈ validVoters requireSig regKeys voices, x ∈ voices.map Prod.fst := by
  unfold validVoters
  split
  · intro x hx
    rcases List.mem_map.mp hx with ⟨pair, hp, rfl⟩
    exact List.mem_map.mpr ⟨pair, (List.mem_filter.mp hp).1, rfl⟩
  · intro x hx; exact hx

private theorem voiceWeight_validVoters_le (requireSig : Bool) (regKeys : List (PersonId × KeyId))
    (g : GovState) (voices : List (PersonId × Option Sig)) :
    voiceWeight g (validVoters requireSig regKeys voices) ≤ voiceWeight g (voices.map Prod.fst) :=
  voiceWeight_subset g (validVoters_sub requireSig regKeys voices)

private theorem ownerWeight_lt_of_validGov {isBase : Bool} {g : GovState}
    (hv : ValidGov isBase g) (hlen : g.owners.length ≥ 2) (pid : PersonId) :
    ownerWeight g pid < g.threshold := by
  unfold ownerWeight
  cases hf : g.owners.find? (fun x => x.1 == pid) with
  | none => exact hv.2.2.1
  | some pair =>
    have hmem : pair ∈ g.owners := List.mem_of_find?_eq_some hf
    exact hv.2.2.2.2.1 hlen pair hmem

private theorem readGovFiber_append_eq (ls : AcceptedLog) (a : StampedAct)
    (hf : actFiber a.raw.payload = some .govAuth) :
    readGovFiber { ls with entries := ls.entries ++ [a] } =
      stepGovView (ls.lane == baseLane) (readGovFiber ls) a := by
  unfold readGovFiber
  rw [slice_append_eq .govAuth ls.entries a hf, List.foldl_append]; rfl

private theorem readGovFiber_append_ne (ls : AcceptedLog) (a : StampedAct)
    (hf : actFiber a.raw.payload ≠ some .govAuth) :
    readGovFiber { ls with entries := ls.entries ++ [a] } = readGovFiber ls := by
  unfold readGovFiber
  rw [slice_append_ne .govAuth ls.entries a hf]

private theorem readPartView_append_eq (ls : AcceptedLog) (a : StampedAct) (pt : PartId)
    (hf : actFiber a.raw.payload = some (.part pt)) :
    readPartView { ls with entries := ls.entries ++ [a] } pt none = stepPartView (readPartView ls pt none) a := by
  unfold readPartView; dsimp only
  rw [slice_append_eq (.part pt) ls.entries a hf, List.foldl_append]; rfl

private theorem readPartView_append_ne (ls : AcceptedLog) (a : StampedAct) (pt : PartId)
    (hf : actFiber a.raw.payload ≠ some (.part pt)) :
    ∀ idx, readPartView { ls with entries := ls.entries ++ [a] } pt idx = readPartView ls pt idx := by
  intro idx; unfold readPartView
  cases idx with
  | none => dsimp only; rw [slice_append_ne (.part pt) ls.entries a hf]
  | some n =>
    dsimp only
    by_cases hle : n ≤ ls.entries.length
    · rw [List.take_append_of_le_length hle]
    · have hgt : ls.entries.length < n := Nat.lt_of_not_ge hle
      rw [List.take_of_length_le (by rw [List.length_append, List.length_singleton]; omega),
          List.take_of_length_le (by omega), slice_append_ne (.part pt) ls.entries a hf]

private theorem sliceReadGov_append_nonGov (ls : AcceptedLog) (a : StampedAct)
    (h : match a.raw.payload with | .govAct _ _ => False | _ => True) :
    sliceReadGov { ls with entries := ls.entries ++ [a] } = sliceReadGov ls := by
  unfold sliceReadGov
  by_cases hf : actFiber a.raw.payload = some .govAuth
  · rw [readGovFiber_append_eq ls a hf]
    unfold stepGovView
    cases hp : a.raw.payload with
    | govAct _ _ => rw [hp] at h; exact False.elim h
    | installCode site _ _ _ lp => cases site <;> cases lp <;> rfl
    | heartbeat => cases a.raw.sender <;> rfl
    | _ => rfl
  · rw [readGovFiber_append_ne ls a hf]

private theorem sliceReadGov_append_gov (ls : AcceptedLog) (a : StampedAct)
    (act : GovAction) (voices : List (PersonId × Option Sig))
    (hp : a.raw.payload = .govAct act voices) :
    sliceReadGov { ls with entries := ls.entries ++ [a] } =
      (stepGovAct (ls.lane == baseLane) (readGovFiber ls) act a.time).gov := by
  unfold sliceReadGov
  rw [readGovFiber_append_eq ls a (by simp [hp, actFiber])]
  unfold stepGovView; rw [hp]

private theorem sliceReadLimits_append_nonLim (ls : AcceptedLog) (a : StampedAct)
    (h : match a.raw.payload with | .setLimits _ _ => False | _ => True) :
    sliceReadLimits { ls with entries := ls.entries ++ [a] } = sliceReadLimits ls := by
  unfold sliceReadLimits
  by_cases hf : actFiber a.raw.payload = some .govAuth
  · rw [readGovFiber_append_eq ls a hf]
    unfold stepGovView
    cases hp : a.raw.payload with
    | setLimits _ _ => rw [hp] at h; exact False.elim h
    | govAct act _ => cases act <;> rfl
    | installCode site _ _ _ lp => cases site <;> cases lp <;> rfl
    | heartbeat => cases a.raw.sender <;> rfl
    | _ => rfl
  · rw [readGovFiber_append_ne ls a hf]

private theorem sliceReadLimits_append_lim (ls : AcceptedLog) (a : StampedAct)
    (lim : LaneLimits) (voices : List (PersonId × Option Sig))
    (hp : a.raw.payload = .setLimits lim voices) :
    sliceReadLimits { ls with entries := ls.entries ++ [a] } = lim := by
  unfold sliceReadLimits
  rw [readGovFiber_append_eq ls a (by simp [hp, actFiber])]
  unfold stepGovView; rw [hp]

private theorem stepGovView_keys_sub (isBase : Bool) (v : GovFiberView) (a : StampedAct) :
    ∀ x ∈ v.keys, x ∈ (stepGovView isBase v a).keys := by
  intro x hx; unfold stepGovView
  cases a.raw.payload with
  | govAct act _ => cases act <;> exact hx
  | registerKey o k => exact List.mem_append_left _ hx
  | installCode site _ _ _ lp => cases site <;> cases lp <;> exact hx
  | heartbeat => cases a.raw.sender <;> exact hx
  | _ => exact hx

private theorem stepGovView_signedIn_sub (isBase : Bool) (v : GovFiberView) (a : StampedAct) :
    ∀ x ∈ v.signedIn, x ∈ (stepGovView isBase v a).signedIn := by
  intro x hx; unfold stepGovView
  cases a.raw.payload with
  | govAct act _ => cases act <;> exact hx
  | signInRecord p _ => exact List.mem_append_left _ hx
  | installCode site _ _ _ lp => cases site <;> cases lp <;> exact hx
  | heartbeat => cases a.raw.sender <;> exact hx
  | _ => exact hx

private theorem sliceHasKeyIn_mono (ls : AcceptedLog) (a : StampedAct) (pid : PersonId) (k : KeyId)
    (h : sliceHasKeyIn ls pid k = true) :
    sliceHasKeyIn { ls with entries := ls.entries ++ [a] } pid k = true := by
  unfold sliceHasKeyIn at h ⊢
  by_cases hf : actFiber a.raw.payload = some .govAuth
  · rw [readGovFiber_append_eq ls a hf]
    rcases List.any_eq_true.mp h with ⟨x, hmem, hx⟩
    exact List.any_eq_true.mpr ⟨x, stepGovView_keys_sub _ _ a x hmem, hx⟩
  · rw [readGovFiber_append_ne ls a hf]; exact h

private theorem sliceHasSignedInIn_mono (ls : AcceptedLog) (a : StampedAct) (pid : PersonId)
    (h : sliceHasSignedInIn ls pid = true) :
    sliceHasSignedInIn { ls with entries := ls.entries ++ [a] } pid = true := by
  unfold sliceHasSignedInIn at h ⊢
  by_cases hf : actFiber a.raw.payload = some .govAuth
  · rw [readGovFiber_append_eq ls a hf]
    exact List.elem_eq_true_of_mem (stepGovView_signedIn_sub _ _ a pid (List.mem_of_elem_eq_true h))
  · rw [readGovFiber_append_ne ls a hf]; exact h

private theorem hasAnyKeyIn_iff (ls : AcceptedLog) (pid : PersonId) :
    hasAnyKeyIn ls pid = true ↔ ∃ k, sliceHasKeyIn ls pid k = true := by
  unfold hasAnyKeyIn sliceHasKeyIn
  constructor
  · intro h
    rcases List.any_eq_true.mp h with ⟨⟨p, k⟩, hmem, hp⟩
    exact ⟨k, List.any_eq_true.mpr ⟨(p, k), hmem, by simp [hp]⟩⟩
  · rintro ⟨k, h⟩
    rcases List.any_eq_true.mp h with ⟨⟨p, k'⟩, hmem, hpk⟩
    simp only [Bool.and_eq_true] at hpk
    exact List.any_eq_true.mpr ⟨(p, k'), hmem, hpk.1⟩

/-! #### 5.4 Bimodal Permission DAG Invariant & Stability (`PermLogInv`) -/

private inductive PermLogInv (l : LaneId) : List GrantSpec → Prop where
  | nil : PermLogInv l []
  | snoc {gs : List GrantSpec} {spec : GrantSpec} :
      PermLogInv l gs →
      permLaneOf spec.permId = l →
      spec.holder ≠ .system →
      findGrant gs spec.permId = none →
      (spec.kind = .borrow →
        ∃ par, spec.fromPerm = some par ∧ (findGrant gs par).isSome = true) →
      PermLogInv l (gs ++ [spec])

private theorem findGrant_append (xs ys : List GrantSpec) (pid : PermId) :
    findGrant (xs ++ ys) pid =
      match findGrant xs pid with | some s => some s | none => findGrant ys pid := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    unfold findGrant at ih ⊢
    simp only [List.cons_append, List.find?_cons]
    cases x.permId == pid with
    | true => rfl
    | false => exact ih

private theorem evalPermFuel_mono :
    ∀ fuel grants revoked pid x, evalPermFuel fuel grants revoked pid = some x →
      evalPermFuel (fuel + 1) grants revoked pid = some x
  | 0, _, _, _, _, h => by cases h
  | fuel + 1, grants, revoked, pid, x, h => by
    unfold evalPermFuel at h ⊢
    split at h
    · cases h
    · rename_i hrev
      simp only [hrev]
      cases hfg : findGrant grants pid with
      | none => rw [hfg] at h; cases h
      | some spec =>
        rw [hfg] at h; dsimp only at h ⊢
        cases hk : spec.kind with
        | give => rw [hk] at h; exact h
        | borrow =>
          rw [hk] at h; dsimp only at h ⊢
          cases hpar : spec.fromPerm with
          | none => rw [hpar] at h; cases h
          | some par =>
            rw [hpar] at h; dsimp only at h ⊢
            cases hev : evalPermFuel fuel grants revoked par with
            | none => rw [hev] at h; cases h
            | some pr =>
              rw [hev] at h
              rw [evalPermFuel_mono fuel grants revoked par pr hev]
              exact h

private theorem evalPermFuel_none_of_findGrant_none (f : Nat) (grants : List GrantSpec)
    (revoked : List PermId) (pid : PermId)
    (h : findGrant grants pid = none) : evalPermFuel f grants revoked pid = none := by
  cases f with
  | zero => rfl
  | succ f' =>
      unfold evalPermFuel
      split
      · rfl
      · rw [h]

private theorem permLogInv_findGrant_props {l : LaneId} {gs : List GrantSpec}
    (h : PermLogInv l gs) {pid : PermId} {spec : GrantSpec}
    (hfg : findGrant gs pid = some spec) :
    permLaneOf spec.permId = l ∧ spec.permId = pid ∧ spec.holder ≠ .system := by
  induction h with
  | nil => simp [findGrant] at hfg
  | @snoc xs sp hxs hlane hsys _ _ ih =>
    rw [findGrant_append] at hfg
    cases h1 : findGrant xs pid with
    | some s => rw [h1] at hfg; injection hfg with heq; subst heq; exact ih h1
    | none =>
      rw [h1] at hfg; unfold findGrant at hfg; simp only [List.find?_cons, List.find?_nil] at hfg
      by_cases hEq : sp.permId = pid
      · simp only [hEq, beq_self_eq_true] at hfg; injection hfg with hsp; subst hsp
        exact ⟨hlane, hEq, hsys⟩
      · have hb : (sp.permId == pid) = false := beq_false_of_ne hEq
        simp only [hb] at hfg; cases hfg

private theorem evalPermFuel_stable_aux {l : LaneId} {gs : List GrantSpec}
    (h : PermLogInv l gs) :
    ∀ (fullGs : List GrantSpec) (revoked : List PermId),
      (∀ p s, findGrant gs p = some s → findGrant fullGs p = some s) →
      ∀ (pid : PermId) (s : GrantSpec), findGrant gs pid = some s →
      ∀ f, gs.length ≤ f →
        evalPermFuel f fullGs revoked pid = evalPermFuel gs.length fullGs revoked pid := by
  induction h with
  | nil => intro _ _ _ _ _ hfg; simp [findGrant] at hfg
  | @snoc xs sp hxs _ _ _ hbor ih =>
    intro fullGs revoked hsub pid s hfg f hf
    have hlen : (xs ++ [sp]).length = xs.length + 1 := by simp
    rw [hlen] at hf ⊢
    rw [findGrant_append] at hfg
    cases h1 : findGrant xs pid with
    | some s0 =>
      rw [h1] at hfg; injection hfg with heq; subst heq
      have hsub' : ∀ p s', findGrant xs p = some s' → findGrant fullGs p = some s' :=
        fun p s' hfp => hsub p s' (by rw [findGrant_append, hfp])
      rw [ih fullGs revoked hsub' pid s0 h1 f (by omega),
          ih fullGs revoked hsub' pid s0 h1 (xs.length + 1) (by omega)]
    | none =>
      rw [h1] at hfg
      have hfull : findGrant fullGs pid = some s := hsub pid s (by rw [findGrant_append, h1]; exact hfg)
      cases f with
      | zero => omega
      | succ f' =>
        unfold evalPermFuel
        split
        · rfl
        · rw [hfull]; dsimp only
          cases hk : s.kind with
          | give => rfl
          | borrow =>
            dsimp only
            unfold findGrant at hfg; simp only [List.find?_cons, List.find?_nil] at hfg
            by_cases hEq : sp.permId = pid
            · simp only [hEq, beq_self_eq_true] at hfg; injection hfg with hsp; subst hsp
              rcases hbor hk with ⟨par, hpar, hparSome⟩
              rw [hpar]; dsimp only
              cases hfgPar : findGrant xs par with
              | none => rw [hfgPar] at hparSome; cases hparSome
              | some parSp =>
                have hsub' : ∀ p s', findGrant xs p = some s' → findGrant fullGs p = some s' :=
                  fun p s' hfp => hsub p s' (by rw [findGrant_append, hfp])
                rw [ih fullGs revoked hsub' par parSp hfgPar f' (by omega)]
            · have hb : (sp.permId == pid) = false := beq_false_of_ne hEq
              simp only [hb] at hfg; cases hfg

private theorem evalPermFuel_stable {l : LaneId} {v : GovFiberView}
    (h : PermLogInv l v.grants) (pid : PermId) (f : Nat) (hf : v.grants.length ≤ f) :
    evalPermFuel f v.grants v.revoked pid = evalPerm v pid := by
  unfold evalPerm
  cases hfg : findGrant v.grants pid with
  | none =>
    rw [evalPermFuel_none_of_findGrant_none f v.grants v.revoked pid hfg,
        evalPermFuel_none_of_findGrant_none v.grants.length v.grants v.revoked pid hfg]
  | some s =>
    exact evalPermFuel_stable_aux h v.grants v.revoked (fun _ _ hx => hx) pid s hfg f hf

private theorem evalPerm_findGrant {v : GovFiberView} {pid : PermId} {x : GrantSpec × List Right}
    (h : evalPerm v pid = some x) : findGrant v.grants pid = some x.1 := by
  unfold evalPerm at h
  cases hlen : v.grants.length with
  | zero => rw [hlen] at h; cases h
  | succ f =>
    rw [hlen] at h; unfold evalPermFuel at h
    split at h; · cases h
    · cases hfg : findGrant v.grants pid with
      | none => rw [hfg] at h; cases h
      | some spec =>
        rw [hfg] at h; dsimp only at h
        cases hk : spec.kind with
        | give => rw [hk] at h; injection h with hx; rw [← hx]
        | borrow =>
          rw [hk] at h; dsimp only at h
          cases hpar : spec.fromPerm with
          | none => rw [hpar] at h; cases h
          | some par =>
            rw [hpar] at h; dsimp only at h
            cases hev : evalPermFuel f v.grants v.revoked par with
            | none => rw [hev] at h; cases h
            | some pr => rw [hev] at h; injection h with hx; rw [← hx]

private theorem evalPerm_rights_sub {f : Nat} {grants : List GrantSpec} {revoked : List PermId}
    {pid : PermId} {spec : GrantSpec} {rs : List Right}
    (h : evalPermFuel f grants revoked pid = some (spec, rs)) :
    ∀ r ∈ rs, r ∈ spec.rights := by
  cases f with
  | zero => cases h
  | succ f' =>
    unfold evalPermFuel at h
    split at h; · cases h
    · cases hfg : findGrant grants pid with
      | none => rw [hfg] at h; cases h
      | some sp =>
        rw [hfg] at h; dsimp only at h
        cases hk : sp.kind with
        | give =>
          rw [hk] at h; injection h with h1
          have hsp : sp = spec := congrArg Prod.fst h1
          have hrs : sp.rights = rs := congrArg Prod.snd h1
          subst hsp; subst hrs; intro r hr; exact hr
        | borrow =>
          rw [hk] at h; dsimp only at h
          cases hpar : sp.fromPerm with
          | none => rw [hpar] at h; cases h
          | some par =>
            rw [hpar] at h; dsimp only at h
            cases hev : evalPermFuel f' grants revoked par with
            | none => rw [hev] at h; cases h
            | some pr =>
              rw [hev] at h; injection h with h1
              have hsp : sp = spec := congrArg Prod.fst h1
              have hrs : sp.rights.filter (fun r => pr.2.contains r) = rs := congrArg Prod.snd h1
              subst hsp; subst hrs; intro r hr; exact (List.mem_filter.mp hr).1

/-! #### 5.5 Five Orthogonal Reachability Invariants (Zero Cross-Fiber Bleed!) -/

private theorem shellApplyStep_preserves_accInLog (p : SliceParams) {s : WorldState}
    (ih : ∀ l a, a ∈ (getLane s l).entries → ∃ e ∈ getLog s l, e.act = a ∧ e.verdict = .accept)
    (l : LaneId) (act : StampedAct) :
    ∀ l' a, a ∈ (getLane (shellApplyStep p s l act).1 l').entries →
      ∃ e ∈ getLog (shellApplyStep p s l act).1 l', e.act = a ∧ e.verdict = .accept := by
  intro l' a hm
  by_cases hll : l = l'
  · subst hll
    rw [getLane_shellApply_same] at hm
    rw [getLog_shellApply_same]
    unfold shellStepLocal at hm
    dsimp only at hm
    cases hv : shellJudge p act.edition (getLane s l) (shellBasePolicyAt p s act.basePt) act with
    | refuse r =>
      rw [hv] at hm
      rcases ih l a hm with ⟨e, he, ha, hva⟩
      exact ⟨e, List.mem_append_left _ he, ha, hva⟩
    | accept =>
      rw [hv] at hm
      rcases List.mem_append.mp hm with hold | hnew
      · rcases ih l a hold with ⟨e, he, ha, hva⟩
        exact ⟨e, List.mem_append_left _ he, ha, hva⟩
      · simp only [List.mem_singleton] at hnew
        subst hnew
        refine ⟨⟨a, (shellApplyStep p s l a).2.1, (shellApplyStep p s l a).2.2⟩,
                List.mem_append_right _ List.mem_cons_self, rfl, ?_⟩
        change shellJudge p a.edition (getLane s l) (shellBasePolicyAt p s a.basePt) a = .accept
        exact hv
  · rw [getLane_shellApply_ne p s hll] at hm
    rw [getLog_shellApply_ne p s hll]
    exact ih l' a hm

/-- Invariant 1 (Pure Shell — zero mechanism dependencies!):
    Every act in `(getLane s l).entries` is an accepted entry in `getLog s l`. -/
private theorem reachable_accInLog (p : SliceParams) :
    ∀ {s : (sliceShell p).State}, Reachable (sliceShell p) s →
      ∀ l a, a ∈ (getLane s l).entries →
        ∃ e ∈ getLog s l, e.act = a ∧ e.verdict = .accept := by
  intro s hr
  induction hr with
  | deploy _ _ =>
    intro l a hm
    change a ∈ (getLane { genesis := _, logs := [], lanes := [], baseHist := _, blobs := [], emails := [] } l).entries at hm
    simp [getLane, initLane, nmGet] at hm
  | laneStep _ l act _ ih =>
    exact shellApplyStep_preserves_accInLog p ih l act
  | reactionStep _ l rid tr ih =>
    dsimp only [sliceShell]
    split
    · exact ih
    · exact shellApplyStep_preserves_accInLog p ih l _
  | blobPut _ _ _ _ ih => exact ih
  | blobErase _ _ _ _ _ ih =>
    dsimp only [sliceShell]; split <;> exact ih
  | emailStore _ _ _ ih => exact ih
  | emailErase _ _ ih => exact ih

/-- Helper: `sliceJudgeGov` acceptance preserves `ValidGov`. -/
private theorem judgeGov_preserves_validGov (isBase : Bool) (ls : AcceptedLog)
    (bp : BasePolicySlice) (act : GovAction)
    (voices : List (PersonId × Option Sig)) (a : StampedAct)
    (hg : ValidGov isBase (sliceReadGov ls))
    (hacc : sliceJudgeGov isBase ls bp act voices a = .accept) :
    ValidGov isBase (stepGovAct isBase (readGovFiber ls) act a.time).gov := by
  have hfive : ∀ preOk,
      (if voiceWeight (readGovFiber ls).gov (validVoters (isBase || bp.optInSigLanes.contains ls.lane) bp.registeredKeys voices) < (readGovFiber ls).gov.threshold then Verdict.refuse 171
       else if !preOk = true then Verdict.refuse 161
       else if !validGovB isBase (stepGovAct isBase (readGovFiber ls) act a.time).gov = true then Verdict.refuse 181
       else Verdict.accept) = Verdict.accept →
      ValidGov isBase (stepGovAct isBase (readGovFiber ls) act a.time).gov := by
    intro preOk h
    split at h; · cases h
    split at h; · cases h
    split at h; · cases h
    rename_i hv
    exact validGovB_sound isBase _ (by cases hv' : validGovB isBase _ <;> simp_all)
  unfold sliceJudgeGov at hacc
  cases act with
  | addOwner _ _ | compound _ _ _ | removeOwner _ | reweight _ _ | changeT _ | closeLane =>
    dsimp only at hacc; exact hfive _ hacc
  | setSilence _ | challengeSilent _ | updateBaseRules _ _ _ _ | delegateBaseRule _ _ | setOptInSig _ _ =>
    exact hg
  | removeSilent tgt pT =>
    dsimp only at hacc
    split at hacc
    · rename_i hc
      simp only [Bool.and_eq_true] at hc
      exact validGovB_sound isBase _ hc.2
    · cases hacc

private theorem shellApplyStep_preserves_govInv {s : WorldState}
    (hMeta : ∀ l, (getLane s l).lane = l)
    (hGov : ∀ l, ValidGov (l == baseLane) (sliceReadGov (getLane s l)))
    (l : LaneId) (a : StampedAct) :
    ∀ l', ValidGov (l' == baseLane) (sliceReadGov (getLane (shellApplyStep sliceMechanisms s l a).1 l')) := by
  intro l'
  by_cases hll : l = l'
  · subst hll
    rw [getLane_shellApply_same]
    unfold shellStepLocal
    dsimp only
    cases hv : shellJudge sliceMechanisms a.edition (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt) a with
    | refuse _ => exact hGov l
    | accept =>
      cases hp : a.raw.payload with
      | govAct act voices =>
        rw [sliceReadGov_append_gov _ a act voices hp]
        unfold shellJudge at hv
        cases hpre : sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
        | refuse _ => rw [hpre] at hv; cases hv
        | accept =>
          rw [hpre, hp] at hv
          dsimp only at hv
          have hln := hMeta l
          cases hl : l with
          | zero =>
            rw [hl] at hln hv; rw [hln, sm_judgeGov] at hv
            simpa [hln, baseLane] using
              judgeGov_preserves_validGov true (getLane s 0) _ act voices a (by simpa [hl, baseLane] using hGov 0) hv
          | succ k =>
            rw [hl] at hln hv; rw [hln, sm_judgeGov] at hv
            simpa [hln, baseLane] using
              judgeGov_preserves_validGov false (getLane s (k + 1)) _ act voices a (by simpa [hl, baseLane] using hGov (k + 1)) hv
      | _ =>
        rw [sliceReadGov_append_nonGov _ a (by simp [hp])]
        exact hGov l
  · rw [getLane_shellApply_ne sliceMechanisms s hll]
    exact hGov l'

/-- Invariant 2 (Governance-only): every reachable lane satisfies `ValidGov (l == baseLane)`. -/
private theorem reachable_govInv :
    ∀ {s : sliceSystem.State}, Reachable sliceSystem s →
      ∀ l, ValidGov (l == baseLane) (sliceReadGov (getLane s l)) := by
  intro s hr
  have hsh := reachable_shellInv sliceMechanisms hr
  induction hr with
  | deploy p0 _ =>
    intro l
    exact validGov_init (l == baseLane) p0
  | laneStep hr0 l a _ ih =>
    have hMeta := fun l' => ((reachable_shellInv sliceMechanisms hr0).1 l').1
    exact shellApplyStep_preserves_govInv hMeta (ih (reachable_shellInv sliceMechanisms hr0)) l a
  | reactionStep hr0 l rid tr ih =>
    have hMeta := fun l' => ((reachable_shellInv sliceMechanisms hr0).1 l').1
    have ih0 := ih (reachable_shellInv sliceMechanisms hr0)
    dsimp only [sliceSystem, sliceShell]
    split
    · exact ih0
    · exact shellApplyStep_preserves_govInv hMeta ih0 l _
  | blobPut hr0 _ _ _ ih => exact ih (reachable_shellInv sliceMechanisms hr0)
  | blobErase hr0 _ _ _ _ ih =>
    have ih0 := ih (reachable_shellInv sliceMechanisms hr0)
    dsimp only [sliceSystem, sliceShell]; split <;> exact ih0
  | emailStore hr0 _ _ ih => exact ih (reachable_shellInv sliceMechanisms hr0)
  | emailErase hr0 _ ih => exact ih (reachable_shellInv sliceMechanisms hr0)

/-- Invariant 3 (Owner Key & Sign-In Preconditions — Law 16). -/
private def OwnersInv (s : WorldState) : Prop :=
  ∀ l pid w, (pid, w) ∈ (sliceReadGov (getLane s l)).owners →
    (l = baseLane → ∃ k, sliceHasKeyIn (getLane s baseLane) pid k = true) ∧
    (pid ≠ s.genesis.1 → nmAny (fun ls => sliceHasSignedInIn ls pid) s.lanes = true)

private theorem projectRemoveSilent_owners_mem (isBase : Bool) (g : GovState)
    (tgt : PersonId) (pT : Nat) {pid : PersonId} {w : Nat}
    (hm : (pid, w) ∈ (projectRemoveSilent isBase g tgt pT).owners) :
    ∃ w0, (pid, w0) ∈ g.owners := by
  unfold projectRemoveSilent at hm
  dsimp only at hm
  split at hm
  · exact ⟨w, (List.mem_filter.mp hm).1⟩
  · rcases List.mem_map.mp hm with ⟨⟨q, w0⟩, hmf, heq⟩
    simp only [Prod.mk.injEq] at heq
    rcases heq with ⟨rfl, _⟩
    exact ⟨w0, (List.mem_filter.mp hmf).1⟩

private theorem signedInIn_implies_lanes_any {s : WorldState} {l : LaneId} {pid : PersonId}
    (h : sliceHasSignedInIn (getLane s l) pid = true) :
    nmAny (fun ls => sliceHasSignedInIn ls pid) s.lanes = true := by
  cases hg : nmGet s.lanes l with
  | none =>
    have heq : getLane s l = initLane l s.genesis := by simp [getLane, hg]
    rw [heq] at h
    simp [sliceHasSignedInIn, readGovFiber, initGovView, initLane, slice] at h
  | some ls =>
    have heq : getLane s l = ls := by simp [getLane, hg]
    rw [heq] at h
    exact natMap_any_of_get hg h

private theorem shellApplyStep_preserves_ownersInv {s : WorldState}
    (hMeta : ∀ l, (getLane s l).lane = l ∧ (getLane s l).genesis = s.genesis)
    (hOwn : OwnersInv s) (l : LaneId) (a : StampedAct) :
    OwnersInv (shellApplyStep sliceMechanisms s l a).1 := by
  have hKeyMono : ∀ pid k, sliceHasKeyIn (getLane s baseLane) pid k = true →
      sliceHasKeyIn (getLane (shellApplyStep sliceMechanisms s l a).1 baseLane) pid k = true := by
    intro pid k hk
    by_cases hlb : l = baseLane
    · subst hlb
      rw [getLane_shellApply_same]
      unfold shellStepLocal; dsimp only
      cases shellJudge sliceMechanisms a.edition (getLane s baseLane)
          (shellBasePolicyAt sliceMechanisms s a.basePt) a with
      | refuse _ => exact hk
      | accept => exact sliceHasKeyIn_mono _ a pid k hk
    · rw [getLane_shellApply_ne sliceMechanisms s hlb]; exact hk
  have hSigMono : ∀ pid, nmAny (fun ls => sliceHasSignedInIn ls pid) s.lanes = true →
      nmAny (fun ls => sliceHasSignedInIn ls pid) (shellApplyStep sliceMechanisms s l a).1.lanes = true := by
    intro pid hsig
    unfold shellApplyStep; dsimp only
    cases hv : (shellStepLocal sliceMechanisms a.edition (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt) a).2.1 with
    | refuse _ => exact hsig
    | accept =>
      refine natMap_any_set s.lanes (fun ls => sliceHasSignedInIn ls pid) l _ ?_ hsig
      intro old hget hold
      have hgl : getLane s l = old := by simp [getLane, hget]
      have hst : (shellStepLocal sliceMechanisms a.edition (getLane s l)
          (shellBasePolicyAt sliceMechanisms s a.basePt) a).1 =
          { old with entries := old.entries ++ [a] } := by
        unfold shellStepLocal at hv ⊢; dsimp only at hv ⊢; rw [hv, hgl]
      rw [hst]
      exact sliceHasSignedInIn_mono old a pid hold
  intro l' pid w hmem
  have liftOld : ∀ w0, (pid, w0) ∈ (sliceReadGov (getLane s l')).owners →
      (l' = baseLane → ∃ k, sliceHasKeyIn (getLane (shellApplyStep sliceMechanisms s l a).1 baseLane) pid k = true) ∧
      (pid ≠ (shellApplyStep sliceMechanisms s l a).1.genesis.1 →
        nmAny (fun ls => sliceHasSignedInIn ls pid) (shellApplyStep sliceMechanisms s l a).1.lanes = true) := by
    intro w0 hold
    rcases hOwn l' pid w0 hold with ⟨hk, hs⟩
    exact ⟨fun hb => let ⟨k, hkk⟩ := hk hb; ⟨k, hKeyMono pid k hkk⟩,
           fun hne => hSigMono pid (hs hne)⟩
  by_cases hll : l = l'
  · subst hll
    rw [getLane_shellApply_same] at hmem
    unfold shellStepLocal at hmem; dsimp only at hmem
    cases hv : shellJudge sliceMechanisms a.edition (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt) a with
    | refuse _ => rw [hv] at hmem; exact liftOld w hmem
    | accept =>
      rw [hv] at hmem
      cases hp : a.raw.payload with
      | govAct act voices =>
        rw [sliceReadGov_append_gov _ a act voices hp] at hmem
        unfold shellJudge at hv
        cases hpre : sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
        | refuse _ => rw [hpre] at hv; cases hv
        | accept =>
          rw [hpre, hp] at hv
          dsimp only at hv
          have hPrecond : ∀ p, ownerPrecondOk (l == baseLane) (getLane s l) p = true →
              (l = baseLane → ∃ k, sliceHasKeyIn (getLane (shellApplyStep sliceMechanisms s l a).1 baseLane) p k = true) ∧
              (p ≠ s.genesis.1 →
                nmAny (fun ls => sliceHasSignedInIn ls p) (shellApplyStep sliceMechanisms s l a).1.lanes = true) := by
            intro p hpc
            unfold ownerPrecondOk at hpc
            simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at hpc
            have hgen := (hMeta l).2
            refine ⟨?_, ?_⟩
            · intro hlb
              subst hlb
              simp only [ite_true] at hpc
              rcases (hasAnyKeyIn_iff _ p).mp hpc.2 with ⟨k, hk⟩
              exact ⟨k, hKeyMono p k hk⟩
            · intro hne
              rw [hgen] at hpc
              rcases hpc.1 with heq | hsig
              · exact absurd heq hne
              · exact hSigMono p (signedInIn_implies_lanes_any hsig)
          have hln := (hMeta l).1
          cases act with
          | addOwner p' w' =>
            simp only [stepGovAct, List.mem_append, List.mem_singleton] at hmem
            rcases hmem with hold | hnew
            · exact liftOld w hold
            · injection hnew with hpeq; subst hpeq
              cases hl : l with
              | zero =>
                subst hl
                rw [hln, sm_judgeGov] at hv
                unfold sliceJudgeGov at hv; dsimp only at hv
                split at hv; · cases hv
                split at hv; · cases hv
                rename_i hok
                have hok' : ownerPrecondOk (0 == baseLane) (getLane s 0) pid = true := by
                  cases h : ownerPrecondOk true (getLane s 0) pid <;> simp_all [baseLane]
                exact hPrecond pid hok'
              | succ k =>
                subst hl
                rw [hln, sm_judgeGov] at hv
                unfold sliceJudgeGov at hv; dsimp only at hv
                split at hv; · cases hv
                split at hv; · cases hv
                rename_i hok
                have hok' : ownerPrecondOk ((k + 1) == baseLane) (getLane s (k + 1)) pid = true := by
                  cases h : ownerPrecondOk false (getLane s (k + 1)) pid <;> simp_all [baseLane]
                exact hPrecond pid hok'
          | removeOwner p' =>
            simp only [stepGovAct, List.mem_filter] at hmem
            exact liftOld w hmem.1
          | reweight p' w' =>
            simp only [stepGovAct, List.mem_map] at hmem
            rcases hmem with ⟨⟨q, wq⟩, hmq, heq⟩
            by_cases hqp : q = p'
            · subst hqp
              simp only [beq_self_eq_true, ite_true, Prod.mk.injEq] at heq
              rcases heq with ⟨rfl, _⟩
              exact liftOld wq hmq
            · have hbf : (q == p') = false := beq_false_of_ne hqp
              simp only [hbf, Bool.false_eq_true, ite_false, Prod.mk.injEq] at heq
              rcases heq with ⟨rfl, rfl⟩
              exact liftOld wq hmq
          | changeT _ => exact liftOld w hmem
          | closeLane => exact liftOld w hmem
          | compound os newT cl =>
            simp only [stepGovAct] at hmem
            cases hl : l with
            | zero =>
              subst hl
              rw [hln, sm_judgeGov] at hv
              unfold sliceJudgeGov at hv; dsimp only at hv
              split at hv; · cases hv
              split at hv; · cases hv
              rename_i hall
              have hall' : os.all (fun x => ownerPrecondOk true (getLane s 0) x.1) = true := by
                cases h : os.all (fun x => ownerPrecondOk true (getLane s 0) x.1) <;> simp_all
              exact hPrecond pid (List.all_eq_true.mp hall' (pid, w) hmem)
            | succ k =>
              subst hl
              rw [hln, sm_judgeGov] at hv
              unfold sliceJudgeGov at hv; dsimp only at hv
              split at hv; · cases hv
              split at hv; · cases hv
              rename_i hall
              have hall' : os.all (fun x => ownerPrecondOk false (getLane s (k + 1)) x.1) = true := by
                cases h : os.all (fun x => ownerPrecondOk false (getLane s (k + 1)) x.1) <;> simp_all
              exact hPrecond pid (List.all_eq_true.mp hall' (pid, w) hmem)
          | setSilence _ => exact liftOld w hmem
          | challengeSilent _ => exact liftOld w hmem
          | removeSilent tgt pT =>
            simp only [stepGovAct] at hmem
            rcases projectRemoveSilent_owners_mem _ _ tgt pT hmem with ⟨w0, hmq⟩
            exact liftOld w0 hmq
          | updateBaseRules _ _ _ _ => exact liftOld w hmem
          | delegateBaseRule _ _ => exact liftOld w hmem
          | setOptInSig _ _ => exact liftOld w hmem
      | _ =>
        rw [sliceReadGov_append_nonGov _ a (by simp [hp])] at hmem
        exact liftOld w hmem
  · rw [getLane_shellApply_ne sliceMechanisms s hll] at hmem
    exact liftOld w hmem

private theorem reachable_ownersInv :
    ∀ {s : sliceSystem.State}, Reachable sliceSystem s → OwnersInv s := by
  intro s hr
  induction hr with
  | deploy p0 k0 =>
    intro l pid w hmem
    have heq : getLane (sliceSystem.deploy p0 k0) l = initLane l (p0, k0) := by
      simp [sliceSystem, sliceShell, getLane, nmGet]
    rw [heq] at hmem
    simp [sliceReadGov, readGovFiber, initGovView, initLane, slice, initGov] at hmem
    rcases hmem with ⟨rfl, rfl⟩
    refine ⟨fun _ => ⟨k0, ?_⟩, fun hne => absurd rfl hne⟩
    simp [sliceHasKeyIn, readGovFiber, initGovView, sliceSystem, sliceShell, getLane, initLane, nmGet, slice]
  | laneStep hr0 l a _ ih =>
    exact shellApplyStep_preserves_ownersInv (reachable_shellInv sliceMechanisms hr0).1 ih l a
  | reactionStep hr0 l rid tr ih =>
    dsimp only [sliceSystem, sliceShell]
    split
    · exact ih
    · exact shellApplyStep_preserves_ownersInv (reachable_shellInv sliceMechanisms hr0).1 ih l _
  | blobPut _ _ _ _ ih => exact ih
  | blobErase _ _ _ _ _ ih =>
    dsimp only [sliceSystem, sliceShell]; split <;> exact ih
  | emailStore _ _ _ ih => exact ih
  | emailErase _ _ ih => exact ih

/-- Invariant 4 (Permissions-only): every lane's `(readGovFiber ls).grants` satisfies `PermLogInv`. -/
private theorem shellApplyStep_preserves_permInv {s : WorldState}
    (hMeta : ∀ l, (getLane s l).lane = l)
    (hPerm : ∀ l, PermLogInv l (readGovFiber (getLane s l)).grants)
    (l : LaneId) (a : StampedAct) :
    ∀ l', PermLogInv l' (readGovFiber (getLane (shellApplyStep sliceMechanisms s l a).1 l')).grants := by
  intro l'
  by_cases hll : l = l'
  · subst hll
    rw [getLane_shellApply_same]
    unfold shellStepLocal; dsimp only
    cases hv : shellJudge sliceMechanisms a.edition (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt) a with
    | refuse _ => exact hPerm l
    | accept =>
      by_cases hf : actFiber a.raw.payload = some .govAuth
      · rw [readGovFiber_append_eq _ a hf]
        unfold stepGovView
        cases hp : a.raw.payload with
        | grantPerm spec =>
          unfold shellJudge at hv
          cases hpre : sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
          | refuse _ => rw [hpre] at hv; cases hv
          | accept =>
            rw [hpre, hp] at hv; dsimp only at hv; rw [sm_judgePerm] at hv
            unfold sliceJudgePerm at hv; dsimp only at hv
            split at hv; · cases hv
            split at hv; · cases hv
            rename_i hlane
            split at hv; · cases hv
            rename_i hdup
            split at hv; · cases hv
            rename_i hsys
            split at hv; · cases hv
            split at hv; · cases hv
            split at hv; · cases hv
            split at hv; · cases hv
            have hlane' : permLaneOf spec.permId = l := by
              have h1 : permLaneOf spec.permId = (getLane s l).lane := by
                cases h : (permLaneOf spec.permId == (getLane s l).lane) <;> simp_all
              rw [h1, hMeta l]
            have hsys' : spec.holder ≠ .system := by intro hc; rw [hc] at hsys; exact hsys rfl
            have hdup' : findGrant (readGovFiber (getLane s l)).grants spec.permId = none := by
              cases h : findGrant (readGovFiber (getLane s l)).grants spec.permId <;> simp_all
            refine PermLogInv.snoc (hPerm l) hlane' hsys' hdup' ?_
            intro hbor; rw [hbor] at hv
            cases hfp : spec.fromPerm with
            | none => simp [hfp] at hv
            | some par =>
              cases he : evalPerm (readGovFiber (getLane s l)) par with
              | none => simp [hfp, he] at hv
              | some pr => exact ⟨par, rfl, by rw [evalPerm_findGrant he]; rfl⟩
        | govAct act _ => cases act <;> exact hPerm l
        | installCode site _ _ _ lp => cases site <;> cases lp <;> exact hPerm l
        | heartbeat => cases a.raw.sender <;> exact hPerm l
        | _ => exact hPerm l
      · rw [readGovFiber_append_ne _ a hf]; exact hPerm l
  · rw [getLane_shellApply_ne sliceMechanisms s hll]
    exact hPerm l'

private theorem reachable_permInv :
    ∀ {s : sliceSystem.State}, Reachable sliceSystem s →
      ∀ l, PermLogInv l (readGovFiber (getLane s l)).grants := by
  intro s hr
  induction hr with
  | deploy _ _ => intro l; exact PermLogInv.nil
  | laneStep hr0 l a _ ih =>
    exact shellApplyStep_preserves_permInv (fun l' => ((reachable_shellInv sliceMechanisms hr0).1 l').1) ih l a
  | reactionStep hr0 l rid tr ih =>
    dsimp only [sliceSystem, sliceShell]
    split
    · exact ih
    · exact shellApplyStep_preserves_permInv (fun l' => ((reachable_shellInv sliceMechanisms hr0).1 l').1) ih l _
  | blobPut _ _ _ _ ih => exact ih
  | blobErase _ _ _ _ _ ih => dsimp only [sliceSystem, sliceShell]; split <;> exact ih
  | emailStore _ _ _ ih => exact ih
  | emailErase _ _ ih => exact ih

/-- Invariant 5 (Limits-only): every reachable lane's limits are capped by `sliceCapLimits`. -/
private theorem shellApplyStep_preserves_limInv {s : WorldState}
    (hLim : ∀ l, (sliceReadLimits (getLane s l)).le sliceCapLimits)
    (l : LaneId) (a : StampedAct) :
    ∀ l', (sliceReadLimits (getLane (shellApplyStep sliceMechanisms s l a).1 l')).le sliceCapLimits := by
  intro l'
  by_cases hll : l = l'
  · subst hll
    rw [getLane_shellApply_same]
    unfold shellStepLocal; dsimp only
    cases hv : shellJudge sliceMechanisms a.edition (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt) a with
    | refuse _ => exact hLim l
    | accept =>
      cases hp : a.raw.payload with
      | setLimits lim voices =>
        rw [sliceReadLimits_append_lim _ a lim voices hp]
        unfold shellJudge at hv
        cases hpre : sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
        | refuse _ => rw [hpre] at hv; cases hv
        | accept =>
          rw [hpre, hp] at hv
          dsimp only at hv
          rw [sm_judgeLimits] at hv
          unfold sliceJudgeLimits at hv
          dsimp only at hv
          split at hv
          · rename_i hc
            simp only [Bool.and_eq_true] at hc
            exact limitsLeB_sound lim sliceCapLimits hc.2
          · cases hv
      | _ =>
        rw [sliceReadLimits_append_nonLim _ a (by simp [hp])]
        exact hLim l
  · rw [getLane_shellApply_ne sliceMechanisms s hll]
    exact hLim l'

private theorem reachable_limInv :
    ∀ {s : sliceSystem.State}, Reachable sliceSystem s →
      ∀ l, (sliceReadLimits (getLane s l)).le sliceCapLimits := by
  intro s hr
  induction hr with
  | deploy _ _ =>
    intro l
    exact limits_le_refl sliceCapLimits
  | laneStep _ l a _ ih => exact shellApplyStep_preserves_limInv ih l a
  | reactionStep _ l rid tr ih =>
    dsimp only [sliceSystem, sliceShell]
    split
    · exact ih
    · exact shellApplyStep_preserves_limInv ih l _
  | blobPut _ _ _ _ ih => exact ih
  | blobErase _ _ _ _ _ ih =>
    dsimp only [sliceSystem, sliceShell]; split <;> exact ih
  | emailStore _ _ _ ih => exact ih
  | emailErase _ _ ih => exact ih

/-- Invariant 6 (Silence Challenges — `W-12`): every `(tgt, t)` in `(readGovFiber ls).challenges`
    corresponds to an accepted `challengeSilent tgt` at `t` in `getLog s l` with no subsequent
    accepted `.heartbeat` from `.person tgt`. -/
private def ChallengesInv (s : WorldState) : Prop :=
  ∀ l tgt t, (tgt, t) ∈ (readGovFiber (getLane s l)).challenges →
    ∃ pre e_c suf,
      getLog s l = pre ++ e_c :: suf ∧
      e_c.verdict = .accept ∧
      (∃ voices, e_c.act.raw.payload = .govAct (.challengeSilent tgt) voices) ∧
      e_c.act.time = t ∧
      ∀ e ∈ suf, e.verdict = .accept → e.act.raw.payload = .heartbeat → e.act.raw.sender ≠ .person tgt

private theorem shellApplyStep_preserves_challengesInv {s : WorldState}
    (hCh : ChallengesInv s) (l : LaneId) (a : StampedAct) :
    ChallengesInv (shellApplyStep sliceMechanisms s l a).1 := by
  intro l' tgt t hmem
  by_cases hll : l = l'
  · subst hll
    rw [getLog_shellApply_same]
    rw [getLane_shellApply_same] at hmem
    unfold shellStepLocal at hmem; dsimp only at hmem
    let newE : LaneLogEntry := ⟨a, (shellApplyStep sliceMechanisms s l a).2.1, (shellApplyStep sliceMechanisms s l a).2.2⟩
    have extendOld : (tgt, t) ∈ (readGovFiber (getLane s l)).challenges →
        (newE.verdict = .accept → newE.act.raw.payload = .heartbeat → newE.act.raw.sender ≠ .person tgt) →
        ∃ pre e_c suf, getLog s l ++ [newE] = pre ++ e_c :: suf ∧
          e_c.verdict = .accept ∧ (∃ voices, e_c.act.raw.payload = .govAct (.challengeSilent tgt) voices) ∧
          e_c.act.time = t ∧
          ∀ e ∈ suf, e.verdict = .accept → e.act.raw.payload = .heartbeat → e.act.raw.sender ≠ .person tgt := by
      intro hold hnewOk
      rcases hCh l tgt t hold with ⟨pre, e_c, suf, hlog, hacc, hchal, htime, hnohb⟩
      refine ⟨pre, e_c, suf ++ [newE], ?_, hacc, hchal, htime, ?_⟩
      · rw [hlog, List.append_assoc, List.cons_append]
      · intro e he
        rcases List.mem_append.mp he with heOld | heNew
        · exact hnohb e heOld
        · rw [List.mem_singleton.mp heNew]; exact hnewOk
    cases hv : shellJudge sliceMechanisms a.edition (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt) a with
    | refuse r =>
      rw [hv] at hmem
      refine extendOld hmem (fun hacc => ?_)
      have hnv : newE.verdict = .refuse r := hv
      rw [hnv] at hacc; cases hacc
    | accept =>
      rw [hv] at hmem
      by_cases hf : actFiber a.raw.payload = some .govAuth
      · rw [readGovFiber_append_eq _ a hf] at hmem
        unfold stepGovView at hmem
        cases hp : a.raw.payload with
        | govAct act voices =>
          rw [hp] at hmem
          cases act with
          | challengeSilent tgt0 =>
            simp only [stepGovAct, List.mem_append, List.mem_singleton] at hmem
            rcases hmem with hold | hnew
            · exact extendOld hold (fun _ hhb => by simp [newE, hp] at hhb)
            · simp only [Prod.mk.injEq] at hnew
              rcases hnew with ⟨rfl, rfl⟩
              refine ⟨getLog s l, newE, [], rfl, hv, ⟨voices, hp⟩, rfl, fun _ hm => nomatch hm⟩
          | removeSilent tgt0 pT =>
            simp only [stepGovAct, List.mem_filter] at hmem
            exact extendOld hmem.1 (fun _ hhb => by simp [newE, hp] at hhb)
          | addOwner _ _ | removeOwner _ | reweight _ _ | changeT _ | closeLane
          | compound _ _ _ | setSilence _ | updateBaseRules _ _ _ _ | delegateBaseRule _ _
          | setOptInSig _ _ =>
            simp only [stepGovAct] at hmem
            exact extendOld hmem (fun _ hhb => by simp [newE, hp] at hhb)
        | heartbeat =>
          rw [hp] at hmem
          cases hsnd : a.raw.sender with
          | person p =>
            rw [hsnd] at hmem
            simp only [List.mem_filter, bne_iff_ne, ne_eq] at hmem
            exact extendOld hmem.1 (fun _ _ heq => hmem.2 (by
              have : Party.person p = Party.person tgt := by rw [← hsnd]; exact heq
              injection this with hpt; exact hpt.symm))
          | agent _ | run _ | reaction _ | system =>
            rw [hsnd] at hmem
            exact extendOld hmem (fun _ _ heq => by change a.raw.sender = .person tgt at heq; rw [hsnd] at heq; cases heq)
        | installCode site _ _ _ lp =>
          rw [hp] at hmem
          cases site with
          | storedReaction =>
            cases lp with
            | none => exact extendOld hmem (fun _ hhb => by simp [newE, hp] at hhb)
            | some _ => exact extendOld hmem (fun _ hhb => by simp [newE, hp] at hhb)
          | laneRule | indexFold | signInVerifier =>
            exact extendOld hmem (fun _ hhb => by simp [newE, hp] at hhb)
        | _ =>
          rw [hp] at hmem
          exact extendOld hmem (fun _ hhb => by simp [newE, hp] at hhb)
      · rw [readGovFiber_append_ne _ a hf] at hmem
        exact extendOld hmem (fun _ hhb => by
          have : actFiber a.raw.payload = some .govAuth := by simp [show a.raw.payload = .heartbeat from hhb, actFiber]
          exact absurd this hf)
  · rw [getLog_shellApply_ne sliceMechanisms s hll]
    rw [getLane_shellApply_ne sliceMechanisms s hll] at hmem
    exact hCh l' tgt t hmem

private theorem reachable_challengesInv :
    ∀ {s : sliceSystem.State}, Reachable sliceSystem s → ChallengesInv s := by
  intro s hr
  induction hr with
  | deploy _ _ =>
    intro l tgt t hm
    change (tgt, t) ∈ (readGovFiber (initLane l _)).challenges at hm
    simp [readGovFiber, initGovView, initLane, slice] at hm
  | laneStep _ l a _ ih => exact shellApplyStep_preserves_challengesInv ih l a
  | reactionStep _ l rid tr ih =>
    dsimp only [sliceSystem, sliceShell]
    split
    · exact ih
    · exact shellApplyStep_preserves_challengesInv ih l _
  | blobPut _ _ _ _ ih => exact ih
  | blobErase _ _ _ _ _ ih => dsimp only [sliceSystem, sliceShell]; split <;> exact ih
  | emailStore _ _ _ ih => exact ih
  | emailErase _ _ ih => exact ih

/-! ===========================================================================
    SECTION 6 — PROOFS OF ALL REMAINING 39 LAWS (`All51Laws sliceSystem`)
    =========================================================================== -/

/-! #### 6.1 Targeted Universal Slice Non-Interference Corollaries (Zero Footprint Bleed!) -/

private theorem sliceReadBasePolicy_append_ne (ls : AcceptedLog) (a : StampedAct)
    (hne : actFiber a.raw.payload ≠ some .govAuth) (bp : BasePoint) :
    sliceReadBasePolicy { ls with entries := ls.entries ++ [a] } bp = sliceReadBasePolicy ls bp := by
  unfold sliceReadBasePolicy; rw [readGovFiber_append_ne ls a hne]

private theorem sliceCanRight_append_ne (ls : AcceptedLog) (a : StampedAct)
    (hne : actFiber a.raw.payload ≠ some .govAuth) (u : Party) (pt : PartId) (r : Right) :
    sliceCanRight { ls with entries := ls.entries ++ [a] } u pt r = sliceCanRight ls u pt r := by
  unfold sliceCanRight; rw [readGovFiber_append_ne ls a hne]

private theorem sliceReadPartFiber_append_ne (ls : AcceptedLog) (a : StampedAct) (pt : PartId)
    (hnp : actFiber a.raw.payload ≠ some (.part pt)) (idx : Option Nat) :
    sliceReadPartFiber { ls with entries := ls.entries ++ [a] } pt idx = sliceReadPartFiber ls pt idx := by
  unfold sliceReadPartFiber; rw [readPartView_append_ne ls a pt hnp idx]

private theorem slicePartyCount_append_ne (ls : AcceptedLog) (a : StampedAct) (pt : PartId)
    (hng : actFiber a.raw.payload ≠ some .govAuth)
    (hnp : actFiber a.raw.payload ≠ some (.part pt)) (u : Party) :
    slicePartyCount { ls with entries := ls.entries ++ [a] } u pt = slicePartyCount ls u pt := by
  unfold slicePartyCount; rw [readGovFiber_append_ne ls a hng, readPartView_append_ne ls a pt hnp none]

private theorem sliceIndexIsStale_append_ne (ls : AcceptedLog) (a : StampedAct) (pt : PartId)
    (hnp : actFiber a.raw.payload ≠ some (.part pt)) (idxId : IndexId) :
    sliceIndexIsStale { ls with entries := ls.entries ++ [a] } pt idxId = sliceIndexIsStale ls pt idxId := by
  unfold sliceIndexIsStale; rw [readPartView_append_ne ls a pt hnp none]

private theorem sliceJudgePart_append_ne (ls : AcceptedLog) (a : StampedAct) (pt : PartId)
    (hng : actFiber a.raw.payload ≠ some .govAuth)
    (hnp : actFiber a.raw.payload ≠ some (.part pt)) (ed : EditionId) (bp : BasePolicySlice)
    (a2 : StampedAct) (op : PartOp) :
    sliceJudgePart ed { ls with entries := ls.entries ++ [a] } bp a2 pt op = sliceJudgePart ed ls bp a2 pt op := by
  have hg := readGovFiber_append_ne ls a hng
  have hcr := sliceCanRight_append_ne ls a hng
  have hp := readPartView_append_ne ls a pt hnp none
  have hpc := slicePartyCount_append_ne ls a pt hng hnp (rootLenderOf (readGovFiber ls) a2)
  unfold sliceJudgePart
  simp only [hg, hcr, hp, hpc]

/-- Helper: `applyLaneStep` either keeps `getLane s l` unchanged or appends `a`. -/
private theorem getLane_shellApply_cases (s : WorldState) (l : LaneId) (a : StampedAct) :
    getLane (shellApplyStep sliceMechanisms s l a).1 l = getLane s l ∨
    getLane (shellApplyStep sliceMechanisms s l a).1 l =
      { getLane s l with entries := (getLane s l).entries ++ [a] } := by
  rw [getLane_shellApply_same]
  unfold shellStepLocal; dsimp only
  cases shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a with
  | accept => exact Or.inr rfl
  | refuse _ => exact Or.inl rfl

/-- Universal base-policy invariance under any lane step whose `baseLane` effect preserves
    `sliceReadBasePolicy` (handles `baseHist` append + `getLane` in one shot!). -/
private theorem shellBasePolicyAt_apply_eq (s : WorldState) (l : LaneId) (a : StampedAct)
    (hbpEq : l = baseLane → ∀ bp,
      sliceReadBasePolicy { getLane s baseLane with entries := (getLane s baseLane).entries ++ [a] } bp =
        sliceReadBasePolicy (getLane s baseLane) bp) (bp : BasePoint) :
    shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l a).1 bp =
      shellBasePolicyAt sliceMechanisms s bp := by
  cases l with
  | succ k =>
    unfold shellBasePolicyAt
    have hne : (k + 1) ≠ baseLane := Nat.succ_ne_zero k
    have hhist : (shellApplyStep sliceMechanisms s (k + 1) a).1.baseHist = s.baseHist := rfl
    rw [hhist, getLane_shellApply_ne sliceMechanisms s hne]
  | zero =>
    unfold shellBasePolicyAt
    rw [sm_readBasePolicy]
    let ls' := (shellStepLocal sliceMechanisms a.edition (getLane s baseLane)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a).1
    have hgl : getLane (shellApplyStep sliceMechanisms s baseLane a).1 baseLane = ls' :=
      getLane_shellApply_same sliceMechanisms s baseLane a
    have hhist : (shellApplyStep sliceMechanisms s baseLane a).1.baseHist = s.baseHist ++ [ls'] := rfl
    have hlsEq : sliceReadBasePolicy ls' bp = sliceReadBasePolicy (getLane s baseLane) bp := by
      dsimp only [ls']; unfold shellStepLocal; dsimp only
      cases shellJudge sliceMechanisms a.edition (getLane s baseLane)
          (shellBasePolicyAt sliceMechanisms s a.basePt) a with
      | refuse _ => rfl
      | accept => exact hbpEq rfl bp
    dsimp only [baseLane] at hgl hhist hlsEq ⊢
    rw [hhist, hgl]
    by_cases hlt : bp < s.baseHist.length
    · rw [List.getElem?_append_left hlt, List.getElem?_eq_getElem hlt, Option.getD_some, Option.getD_some]
    · have hge : s.baseHist.length ≤ bp := Nat.le_of_not_lt hlt
      rw [List.getElem?_eq_none hge, Option.getD_none]
      by_cases heq : bp = s.baseHist.length
      · subst heq
        rw [List.getElem?_append_right (Nat.le_refl _)]
        simp only [Nat.sub_self, List.getElem?_cons_zero, Option.getD_some]
        exact hlsEq
      · have hgt : s.baseHist.length + 1 ≤ bp :=
          Nat.succ_le_of_lt (Nat.lt_of_le_of_ne hge (Ne.symm heq))
        have hlen : (s.baseHist ++ [ls']).length ≤ bp := by
          rw [List.length_append, List.length_singleton]; exact hgt
        rw [List.getElem?_eq_none hlen, Option.getD_none]
        exact hlsEq

/-! #### 6.2 Laws 7 & 9 (Monotone Base Point & Base Non-Policy Non-Interference) -/

theorem slice_law_7 : Law_7 sliceSystem := by
  intro (s : WorldState) _ l a
  change sliceLaneBasePt (getLane s l) ≤ sliceLaneBasePt (getLane (shellApplyStep sliceMechanisms s l a).1 l)
  rcases getLane_shellApply_cases s l a with hsame | happ
  · rw [hsame]; exact Nat.le_refl _
  · rw [happ]
    unfold sliceLaneBasePt
    rw [List.foldl_append]
    exact Nat.le_max_left _ _

theorem slice_law_9 : Law_9 sliceSystem := by
  intro (s : WorldState) _ a pt _ hpw
  dsimp only
  intro bp
  rcases (isPurePartWrite_iff pt a.raw.payload).mp hpw with ⟨e, k, rv, rep, hpl⟩
  have hng : actFiber a.raw.payload ≠ some .govAuth := by simp [hpl, actFiber]
  exact shellBasePolicyAt_apply_eq s baseLane a (fun _ bp' => sliceReadBasePolicy_append_ne _ a hng bp') bp

/-! #### 6.3 Law 10 (Widening Guard) -/

theorem slice_law_10 : Law_10 sliceSystem := by
  intro (s : WorldState) hr l a pt rid prog voices hp
  have hMeta := ((reachable_shellInv sliceMechanisms hr).1 l).1
  refine ⟨?_, ?_⟩
  · intro hne
    change (shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a).isAccept = false
    unfold shellJudge
    cases sliceMechanisms.checkPre (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
    | refuse _ => rfl
    | accept =>
      rw [hp]; dsimp only
      cases hl : l with
      | zero => exact absurd hl hne
      | succ k =>
        rw [hl] at hMeta; rw [hMeta]; rfl
  · intro hlb _
    subst hlb
    change (shellJudge sliceMechanisms a.edition (getLane s baseLane)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a).isAccept = false
    unfold shellJudge
    cases sliceMechanisms.checkPre (getLane s baseLane)
        (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
    | refuse _ => rfl
    | accept =>
      rw [hp]; dsimp only
      rw [hMeta]; dsimp only [baseLane]
      change (sliceJudgeGov true (getLane s 0)
        (shellBasePolicyAt sliceMechanisms s a.basePt)
        (.updateBaseRules pt rid prog true) voices a).isAccept = false
      unfold sliceJudgeGov shellBasePolicyAt; rw [sm_readBasePolicy]; unfold sliceReadBasePolicy
      rfl

/-! #### 6.4 Laws 11 & 12 (Metered 16-Op Pure Interpreter) -/

theorem slice_law_11 : Law_11 sliceSystem := by
  refine ⟨?_, ?_, ?_⟩
  · intro ed _ prog sb bb view
    exact vmLoop_bounds ed prog sb bb 0 0 [] [] view (Nat.zero_le sb) (Nat.zero_le bb)
  · intro _ _; exact Nat.le_refl 1
  · intro ed _ op rest bb view
    rfl

theorem slice_law_12 : Law_12 sliceSystem := by
  intro ed prog sb bb view
  have h := (vmLoop_bounds ed prog sb bb 0 0 [] [] view (Nat.zero_le sb) (Nat.zero_le bb)).1
  exact ⟨h, h, h, h⟩

/-! #### 6.5 Laws 13, 14, 15 (Stored Rules, Index Folds, Call-Out Result) -/

private theorem laneRule_append_part_view (ls : AcceptedLog) (aRule : StampedAct)
    (rid : RuleId) (pt : PartId) (prog : VMProg) (lperm : Option PermId)
    (hp : aRule.raw.payload = .installCode .laneRule rid pt prog lperm) :
    readPartView { ls with entries := ls.entries ++ [aRule] } pt none =
      { readPartView ls pt none with laneRules := (readPartView ls pt none).laneRules ++ [prog] } := by
  rw [readPartView_append_eq ls aRule pt (by simp [hp, actFiber])]
  unfold stepPartView; rw [hp]

theorem slice_law_13 : Law_13 sliceSystem := by
  refine ⟨?_, ?_⟩
  · intro (s : WorldState) _ l aRule rid pt prog lperm a hpRule
    have hng : actFiber aRule.raw.payload ≠ some .govAuth := by simp [hpRule, actFiber]
    have hbp : ∀ bp, shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l aRule).1 bp =
        shellBasePolicyAt sliceMechanisms s bp :=
      fun bp => shellBasePolicyAt_apply_eq s l aRule (fun _ bp' => sliceReadBasePolicy_append_ne _ aRule hng bp') bp
    have hjudge_same_nonPart :
        ∀ (ls : AcceptedLog) (bp : BasePolicySlice),
        let ls' := { ls with entries := ls.entries ++ [aRule] }
        (∀ isBase act voices, sliceJudgeGov isBase ls' bp act voices a = sliceJudgeGov isBase ls bp act voices a) ∧
        (∀ lim voices, sliceJudgeLimits ls' bp lim voices = sliceJudgeLimits ls bp lim voices) ∧
        (∀ op, sliceJudgePerm ls' a op = sliceJudgePerm ls a op) ∧
        (∀ site cid pt2 pr lp, sliceJudgeInstall ls' a site cid pt2 pr lp = sliceJudgeInstall ls a site cid pt2 pr lp) ∧
        (∀ rel, sliceJudgeRelease ls' rel = sliceJudgeRelease ls rel) ∧
        (∀ o k, sliceJudgeRegKey ls' a o k = sliceJudgeRegKey ls a o k) := by
      intro ls bp
      have hg := readGovFiber_append_ne ls aRule hng
      have hcr := sliceCanRight_append_ne ls aRule hng
      refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
      · intro isBase act voices
        unfold sliceJudgeGov ownerPrecondOk hasAnyKeyIn sliceHasSignedInIn
        simp only [hg]
      · intro lim voices; unfold sliceJudgeLimits sliceReadGov; simp only [hg]
      · intro op; cases op <;> (unfold sliceJudgePerm; simp only [hg, hcr])
      · intro site cid pt2 pr lp; unfold sliceJudgeInstall; simp only [hg, hcr]
      · intro rel; unfold sliceJudgeRelease; simp only [hg, hcr]
      · intro o k; unfold sliceJudgeRegKey; simp only [hg]
    have hjudgePart_mono : ∀ (ls : AcceptedLog) (bp : BasePolicySlice) (pt2 : PartId) (op : PartOp),
        (sliceJudgePart a.edition ls bp a pt2 op).isAccept = false →
        (sliceJudgePart a.edition { ls with entries := ls.entries ++ [aRule] } bp a pt2 op).isAccept = false := by
      intro ls bp pt2 op href
      by_cases hpt : pt2 = pt
      · subst hpt
        have hg := readGovFiber_append_ne ls aRule hng
        have hcr := sliceCanRight_append_ne ls aRule hng
        have hrv := laneRule_append_part_view ls aRule rid pt2 prog lperm hpRule
        have hpc : slicePartyCount { ls with entries := ls.entries ++ [aRule] }
            (rootLenderOf (readGovFiber ls) a) pt2 =
            slicePartyCount ls (rootLenderOf (readGovFiber ls) a) pt2 := by
          unfold slicePartyCount; rw [hg, hrv]
        have hlat : ∀ e k, latestCellActId
            { readPartView ls pt2 none with laneRules := (readPartView ls pt2 none).laneRules ++ [prog] } e k =
            latestCellActId (readPartView ls pt2 none) e k := fun _ _ => rfl
        unfold sliceJudgePart at href ⊢
        simp only [hg, hcr, hrv, hpc, hlat] at href ⊢
        cases h1 : (readGovFiber ls).gov.closed with
        | true => simp [Verdict.isAccept]
        | false =>
          rw [h1] at href; simp only [Bool.false_eq_true, ite_false] at href ⊢
          cases h2 : sliceCanRight ls a.raw.sender pt2 .write with
          | false => simp [Verdict.isAccept]
          | true =>
            rw [h2] at href; simp only [Bool.not_true, Bool.false_eq_true, ite_false] at href ⊢
            cases h3 : (decide (a.raw.actSteps > (readGovFiber ls).limits.maxOpsPerAct) ||
                decide (a.raw.actBytes > (readGovFiber ls).limits.maxBytesPerAct)) with
            | true => simp [Verdict.isAccept]
            | false =>
              rw [h3] at href; simp only [Bool.false_eq_true, ite_false] at href ⊢
              by_cases h4 : slicePartyCount ls (rootLenderOf (readGovFiber ls) a) pt2 ≥
                  (readGovFiber ls).limits.maxQuotaPerRootPart
              · simp [h4, Verdict.isAccept]
              · simp only [h4, ite_false] at href ⊢
                cases hfx : (match op with
                  | .replaces e k tid =>
                    if !sliceCanRight ls a.raw.sender pt2 .see then Verdict.refuse 391
                    else if latestCellActId (readPartView ls pt2 none) e k == some tid then Verdict.accept
                    else Verdict.refuse 392
                  | .callOutRes intentId =>
                    if (readPartView ls pt2 none).intents.contains intentId then Verdict.accept else Verdict.refuse 151
                  | .blobRef d pop =>
                    if d == pop then Verdict.accept else Verdict.refuse 461
                  | .plain => Verdict.accept) with
                | refuse r => rfl
                | accept =>
                  rw [hfx] at href
                  dsimp only at href ⊢
                  rw [← List.append_assoc, List.all_append]
                  cases hall : (bp.globalRules.map Prod.snd ++ (readPartView ls pt2 none).laneRules).all
                      (fun pr => (sliceRunVM a.edition .laneRule pr (readGovFiber ls).limits.maxOpsPerAct
                        (readGovFiber ls).limits.maxBytesPerAct
                        (if sliceCanRight ls a.raw.sender pt2 .see then
                          { rows := (readPartView ls pt2 none).rows,
                            basedOns := (readPartView ls pt2 none).basedOns, indexStale := [] }
                         else { rows := [], basedOns := [], indexStale := [] })).ok) with
                  | true => rw [hall] at href; cases href
                  | false => simp [Verdict.isAccept]
      · have hnp : actFiber aRule.raw.payload ≠ some (.part pt2) := by
          simp [hpRule, actFiber, Ne.symm hpt]
        rw [sliceJudgePart_append_ne ls aRule pt2 hng hnp]
        exact href
    refine ⟨?_, ?_⟩
    · intro href
      change (shellJudge sliceMechanisms a.edition
        (getLane (shellApplyStep sliceMechanisms s l aRule).1 l)
        (shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l aRule).1 a.basePt) a).isAccept = false
      change (shellJudge sliceMechanisms a.edition (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt) a).isAccept = false at href
      rw [hbp]
      rcases getLane_shellApply_cases s l aRule with hsame | happ
      · rw [hsame]; exact href
      · rw [happ]
        have hnp := hjudge_same_nonPart (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt)
        unfold shellJudge at href ⊢
        cases hpre : sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
        | refuse _ =>
          have hpre' : sliceMechanisms.checkPre { getLane s l with entries := (getLane s l).entries ++ [aRule] }
              (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a = .refuse _ := hpre
          rw [hpre']; rfl
        | accept =>
          have hpre' : sliceMechanisms.checkPre { getLane s l with entries := (getLane s l).entries ++ [aRule] }
              (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a = .accept := hpre
          rw [hpre] at href; rw [hpre']
          dsimp only at href ⊢
          cases hpl : a.raw.payload with
          | govAct act voices =>
            rw [hpl] at href; dsimp only at href ⊢
            have hlnEq : ({ getLane s l with entries := (getLane s l).entries ++ [aRule] } : AcceptedLog).lane = (getLane s l).lane := rfl
            rw [hlnEq]
            cases hln : (getLane s l).lane with
            | zero =>
              rw [hln] at href; dsimp only at href ⊢
              rw [← hln]
              exact (congrArg Verdict.isAccept (hnp.1 true act voices)).trans href
            | succ _ =>
              rw [hln] at href; dsimp only at href ⊢
              rw [← hln]
              exact (congrArg Verdict.isAccept (hnp.1 false act voices)).trans href
          | setLimits lim voices =>
            rw [hpl] at href; dsimp only at href ⊢
            exact congrArg Verdict.isAccept (hnp.2.1 lim voices) |>.trans href
          | grantPerm spec =>
            rw [hpl] at href; dsimp only at href ⊢
            exact congrArg Verdict.isAccept (hnp.2.2.1 (.inl spec)) |>.trans href
          | revokePerm pid =>
            rw [hpl] at href; dsimp only at href ⊢
            exact congrArg Verdict.isAccept (hnp.2.2.1 (.inr pid)) |>.trans href
          | writeFact pt2 e k rv rep =>
            rw [hpl] at href; dsimp only at href ⊢
            cases rep with
            | none => exact hjudgePart_mono (getLane s l) _ pt2 .plain href
            | some tid => exact hjudgePart_mono (getLane s l) _ pt2 (.replaces e k tid) href
          | callOutIntent pt2 dg =>
            rw [hpl] at href; dsimp only at href ⊢
            exact hjudgePart_mono (getLane s l) _ pt2 .plain href
          | callOutResult pt2 iid v =>
            rw [hpl] at href; dsimp only at href ⊢
            exact hjudgePart_mono (getLane s l) _ pt2 (.callOutRes iid) href
          | putBlobRef pt2 e k d pop =>
            rw [hpl] at href; dsimp only at href ⊢
            exact hjudgePart_mono (getLane s l) _ pt2 (.blobRef d pop) href
          | eraseBlobAct pt2 d =>
            rw [hpl] at href; dsimp only at href ⊢
            exact hjudgePart_mono (getLane s l) _ pt2 .plain href
          | customWaist2 tag pt2 v =>
            rw [hpl] at href; dsimp only at href ⊢
            exact hjudgePart_mono (getLane s l) _ pt2 .plain href
          | installCode site cid pt2 pr lp =>
            rw [hpl] at href; dsimp only at href ⊢
            exact congrArg Verdict.isAccept (hnp.2.2.2.1 site cid pt2 pr lp) |>.trans href
          | revokeVerifier _ => rw [hpl] at href; exact href
          | registerKey o k =>
            rw [hpl] at href; dsimp only at href ⊢
            exact congrArg Verdict.isAccept (hnp.2.2.2.2.2 o k) |>.trans href
          | signInRecord _ _ => rw [hpl] at href; exact href
          | grantRelease rel =>
            rw [hpl] at href; dsimp only at href ⊢
            exact congrArg Verdict.isAccept (hnp.2.2.2.2.1 rel) |>.trans href
          | heartbeat => rw [hpl] at href; exact href
    · intro hrec
      change shellJudge sliceMechanisms a.edition
        (getLane (shellApplyStep sliceMechanisms s l aRule).1 l)
        (shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l aRule).1 a.basePt) a =
        shellJudge sliceMechanisms a.edition (getLane s l)
          (shellBasePolicyAt sliceMechanisms s a.basePt) a
      rw [hbp]
      rcases getLane_shellApply_cases s l aRule with hsame | happ
      · rw [hsame]
      · rw [happ]
        have hnp := hjudge_same_nonPart (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt)
        unfold shellJudge
        have hpreEq : sliceMechanisms.checkPre { getLane s l with entries := (getLane s l).entries ++ [aRule] }
            (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a =
            sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a := rfl
        rw [hpreEq]
        cases sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
        | refuse _ => rfl
        | accept =>
          cases hpl : a.raw.payload with
          | govAct act voices =>
            cases (getLane s l).lane with
            | zero => exact hnp.1 true act voices
            | succ _ => exact hnp.1 false act voices
          | setLimits lim voices => exact hnp.2.1 lim voices
          | revokePerm pid => exact hnp.2.2.1 (.inr pid)
          | revokeVerifier _ => rfl
          | registerKey o k => exact hnp.2.2.2.2.2 o k
          | heartbeat => rfl
          | _ => simp [hpl, ActPayload.isRecoveryOrFixedPath] at hrec
  · intro (s : WorldState) _ l p_sec p_rule a_sec a hpSec hpRule hcond hrep
    rcases (isPurePartWrite_iff p_sec a_sec.raw.payload).mp hpSec with ⟨e1, k1, rv1, rep1, hplSec⟩
    rcases (isPurePartWrite_iff p_rule a.raw.payload).mp hpRule with ⟨e2, k2, rv2, rep2, hplRule⟩
    have hng : actFiber a_sec.raw.payload ≠ some .govAuth := by simp [hplSec, actFiber]
    have hbp : shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l a_sec).1 a.basePt =
        shellBasePolicyAt sliceMechanisms s a.basePt :=
      shellBasePolicyAt_apply_eq s l a_sec (fun _ bp' => sliceReadBasePolicy_append_ne _ a_sec hng bp') a.basePt
    change shellJudge sliceMechanisms a.edition
      (getLane (shellApplyStep sliceMechanisms s l a_sec).1 l)
      (shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l a_sec).1 a.basePt) a =
      shellJudge sliceMechanisms a.edition (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt) a
    rw [hbp]
    rcases getLane_shellApply_cases s l a_sec with hsame | happ
    · rw [hsame]
    · rw [happ]
      unfold shellJudge
      have hpreEq : sliceMechanisms.checkPre { getLane s l with entries := (getLane s l).entries ++ [a_sec] }
          (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a =
          sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a := rfl
      rw [hpreEq]
      cases sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
      | refuse _ => rfl
      | accept =>
        rw [hplRule]; dsimp only
        rw [sm_judgePart]
        rcases hcond with hne | ⟨hnoSee, hneSnd, huSec, huA⟩
        · have hnp : actFiber a_sec.raw.payload ≠ some (.part p_rule) := by
            simp [hplSec, actFiber, hne]
          cases rep2 with
          | none => exact sliceJudgePart_append_ne (getLane s l) a_sec p_rule hng hnp a.edition _ a .plain
          | some tid => exact sliceJudgePart_append_ne (getLane s l) a_sec p_rule hng hnp a.edition _ a (.replaces e2 k2 tid)
        · by_cases hpeq : p_sec = p_rule
          · subst hpeq
            have hg := readGovFiber_append_ne (getLane s l) a_sec hng
            have hcr := sliceCanRight_append_ne (getLane s l) a_sec hng
            have hrv : readPartView { getLane s l with entries := (getLane s l).entries ++ [a_sec] } p_sec none =
                stepPartView (readPartView (getLane s l) p_sec none) a_sec :=
              readPartView_append_eq (getLane s l) a_sec p_sec (by simp [hplSec, actFiber])
            have hrlSec : rootLenderOf (readGovFiber (getLane s l)) a_sec = a_sec.raw.sender := by
              simp [rootLenderOf, huSec]
            have hrlA : rootLenderOf (readGovFiber (getLane s l)) a = a.raw.sender := by
              simp [rootLenderOf, huA]
            have hpc : slicePartyCount { getLane s l with entries := (getLane s l).entries ++ [a_sec] }
                (rootLenderOf (readGovFiber (getLane s l)) a) p_sec =
                slicePartyCount (getLane s l) (rootLenderOf (readGovFiber (getLane s l)) a) p_sec := by
              unfold slicePartyCount
              rw [hg, hrv]; unfold stepPartView; rw [hplSec]
              simp only [List.foldl_append, List.foldl_cons, List.foldl_nil, hrlSec, hrlA]
              have hb : (a_sec.raw.sender == a.raw.sender) = false := beq_false_of_ne hneSnd
              simp [hb]
            have hlr : (readPartView { getLane s l with entries := (getLane s l).entries ++ [a_sec] } p_sec none).laneRules =
                (readPartView (getLane s l) p_sec none).laneRules := by
              rw [hrv]; unfold stepPartView; rw [hplSec]
            have hns : sliceCanRight (getLane s l) a.raw.sender p_sec .see = false := hnoSee
            cases rep2 with
            | none =>
              unfold sliceJudgePart
              simp only [hg, hcr, hpc, hlr, hns, Bool.false_eq_true, ite_false]
            | some tid =>
              unfold sliceJudgePart
              simp only [hg, hcr, hpc, hns, Bool.not_false, ite_true]
          · have hnp : actFiber a_sec.raw.payload ≠ some (.part p_rule) := by
              simp [hplSec, actFiber, hpeq]
            cases rep2 with
            | none => exact sliceJudgePart_append_ne (getLane s l) a_sec p_rule hng hnp a.edition _ a .plain
            | some tid => exact sliceJudgePart_append_ne (getLane s l) a_sec p_rule hng hnp a.edition _ a (.replaces e2 k2 tid)

theorem slice_law_14 : Law_14 sliceSystem := by
  intro (s : WorldState) _ l aFold idxId pt prog lperm hpFold
  have hng : actFiber aFold.raw.payload ≠ some .govAuth := by simp [hpFold, actFiber]
  have hbp : ∀ bp, shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l aFold).1 bp =
      shellBasePolicyAt sliceMechanisms s bp :=
    fun bp => shellBasePolicyAt_apply_eq s l aFold (fun _ bp' => sliceReadBasePolicy_append_ne _ aFold hng bp') bp
  refine ⟨?_, ?_⟩
  · intro a pW hpW
    rcases (isPurePartWrite_iff pW a.raw.payload).mp hpW with ⟨e, k, rv, rep, hplW⟩
    change shellJudge sliceMechanisms a.edition
      (getLane (shellApplyStep sliceMechanisms s l aFold).1 l)
      (shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l aFold).1 a.basePt) a =
      shellJudge sliceMechanisms a.edition (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt) a
    rw [hbp]
    rcases getLane_shellApply_cases s l aFold with hsame | happ
    · rw [hsame]
    · rw [happ]
      unfold shellJudge
      have hpreEq : sliceMechanisms.checkPre { getLane s l with entries := (getLane s l).entries ++ [aFold] }
          (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a =
          sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a := rfl
      rw [hpreEq]
      cases sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
      | refuse _ => rfl
      | accept =>
        rw [hplW]; dsimp only
        rw [sm_judgePart]
        by_cases hpeq : pt = pW
        · subst hpeq
          have hg := readGovFiber_append_ne (getLane s l) aFold hng
          have hcr := sliceCanRight_append_ne (getLane s l) aFold hng
          have hrv : readPartView { getLane s l with entries := (getLane s l).entries ++ [aFold] } pt none =
              { readPartView (getLane s l) pt none with
                indexProgs := (readPartView (getLane s l) pt none).indexProgs.filter (fun x => x.1 != idxId) ++ [(idxId, prog)] } := by
            rw [readPartView_append_eq (getLane s l) aFold pt (by simp [hpFold, actFiber])]
            unfold stepPartView; rw [hpFold]
          have hpcA : slicePartyCount { getLane s l with entries := (getLane s l).entries ++ [aFold] }
              (rootLenderOf (readGovFiber (getLane s l)) a) pt =
              slicePartyCount (getLane s l) (rootLenderOf (readGovFiber (getLane s l)) a) pt := by
            unfold slicePartyCount; rw [hg, hrv]
          cases rep with
          | none =>
            unfold sliceJudgePart
            simp only [hg, hcr, hrv, hpcA]
          | some tid =>
            unfold sliceJudgePart
            simp only [hg, hcr, hrv, hpcA, latestCellActId]
            rfl
        · have hnp : actFiber aFold.raw.payload ≠ some (.part pW) := by
            simp [hpFold, actFiber, hpeq]
          cases rep with
          | none => exact sliceJudgePart_append_ne (getLane s l) aFold pW hng hnp a.edition _ a .plain
          | some tid => exact sliceJudgePart_append_ne (getLane s l) aFold pW hng hnp a.edition _ a (.replaces e k tid)
  · intro p2 idx2 _
    change sliceIndexIsStale (getLane (shellApplyStep sliceMechanisms s l aFold).1 l) p2 idx2 =
           sliceIndexIsStale (getLane s l) p2 idx2
    rcases getLane_shellApply_cases s l aFold with hsame | happ
    · rw [hsame]
    · rw [happ]
      by_cases hpeq : p2 = pt
      · subst hpeq
        unfold sliceIndexIsStale
        rw [readPartView_append_eq (getLane s l) aFold p2 (by simp [hpFold, actFiber])]
        unfold stepPartView; rw [hpFold]
      · have hnp : actFiber aFold.raw.payload ≠ some (.part p2) := by
          simp [hpFold, actFiber, Ne.symm hpeq]
        exact sliceIndexIsStale_append_ne (getLane s l) aFold p2 hnp idx2

private theorem intents_mem_of_foldl (xs : List StampedAct) (init : PartFiberView) (iid : ActId)
    (h : iid ∈ (xs.foldl stepPartView init).intents) :
    iid ∈ init.intents ∨ ∃ a ∈ xs, a.actId = iid ∧ ∃ p d, a.raw.payload = .callOutIntent p d := by
  induction xs generalizing init with
  | nil => exact Or.inl h
  | cons x rest ih =>
    rcases ih (stepPartView init x) h with hinit | ⟨a, hmem, ha⟩
    · unfold stepPartView at hinit
      cases hp : x.raw.payload with
      | callOutIntent p d =>
        rw [hp] at hinit
        rcases List.mem_append.mp hinit with hold | hnew
        · exact Or.inl hold
        · exact Or.inr ⟨x, List.mem_cons_self, (List.mem_singleton.mp hnew).symm, p, d, hp⟩
      | installCode site _ _ _ _ => cases site <;> (rw [hp] at hinit; exact Or.inl hinit)
      | _ => rw [hp] at hinit; exact Or.inl hinit
    · exact Or.inr ⟨a, List.mem_cons_of_mem _ hmem, ha⟩

theorem slice_law_15 : Law_15 sliceSystem := by
  intro (s : WorldState) hr l a pt intentId val hp hacc
  change shellJudge sliceMechanisms a.edition (getLane s l)
    (shellBasePolicyAt sliceMechanisms s a.basePt) a = .accept at hacc
  unfold shellJudge at hacc
  cases hpre : sliceMechanisms.checkPre (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
  | refuse _ => rw [hpre] at hacc; cases hacc
  | accept =>
    rw [hpre, hp] at hacc
    dsimp only at hacc
    rw [sm_judgePart] at hacc
    unfold sliceJudgePart at hacc
    dsimp only at hacc
    split at hacc; · cases hacc
    split at hacc; · cases hacc
    split at hacc; · cases hacc
    split at hacc; · cases hacc
    cases hint : (readPartView (getLane s l) pt none).intents.contains intentId with
    | false => rw [hint] at hacc; simp at hacc
    | true =>
      have hmemI := List.mem_of_elem_eq_true hint
      unfold readPartView at hmemI; dsimp only at hmemI
      rcases intents_mem_of_foldl _ emptyPartView intentId hmemI with hnil | ⟨act, hmemSlice, haid, p, d, hpa⟩
      · cases hnil
      · have hmemEnt : act ∈ (getLane s l).entries := (List.mem_filter.mp hmemSlice).1
        rcases reachable_accInLog sliceMechanisms hr l act hmemEnt with ⟨e, heLog, heAct, heVer⟩
        unfold hasAcceptedIntent
        refine ⟨e, heLog, ?_, heVer, ?_⟩
        · rw [heAct]; exact haid
        · rw [heAct, hpa]

/-! #### 6.6 Laws 16–23 (Governance, Silence, Base Rules & Deploy) -/

theorem slice_law_16 : Law_16 sliceSystem := by
  intro (s : WorldState) hr l pid w hmem
  exact reachable_ownersInv hr l pid w hmem

theorem slice_law_17 : Law_17 sliceSystem := by
  intro (s : WorldState) _ l a act voices hp h5 hacc
  change shellJudge sliceMechanisms a.edition (getLane s l)
    (shellBasePolicyAt sliceMechanisms s a.basePt) a = .accept at hacc
  unfold shellJudge at hacc
  cases hpre : sliceMechanisms.checkPre (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
  | refuse _ => rw [hpre] at hacc; cases hacc
  | accept =>
    rw [hpre, hp] at hacc
    dsimp only at hacc
    rw [sm_judgeGov] at hacc
    have hfrom : ∀ isBase,
        sliceJudgeGov isBase (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt) act voices a = .accept →
        voiceWeight (sliceReadGov (getLane s l)) (voices.map Prod.fst) ≥
          (sliceReadGov (getLane s l)).threshold := by
      intro isBase hj
      have hle := voiceWeight_validVoters_le
        (isBase || (shellBasePolicyAt sliceMechanisms s a.basePt).optInSigLanes.contains (getLane s l).lane)
        (shellBasePolicyAt sliceMechanisms s a.basePt).registeredKeys
        (readGovFiber (getLane s l)).gov voices
      have hfc : ∀ preOk,
          (if voiceWeight (readGovFiber (getLane s l)).gov
                (validVoters (isBase || (shellBasePolicyAt sliceMechanisms s a.basePt).optInSigLanes.contains (getLane s l).lane)
                  (shellBasePolicyAt sliceMechanisms s a.basePt).registeredKeys voices) <
              (readGovFiber (getLane s l)).gov.threshold then Verdict.refuse 171
           else if !preOk = true then Verdict.refuse 161
           else if !validGovB isBase (stepGovAct isBase (readGovFiber (getLane s l)) act a.time).gov = true then Verdict.refuse 181
           else Verdict.accept) = Verdict.accept →
          voiceWeight (readGovFiber (getLane s l)).gov (voices.map Prod.fst) ≥ (readGovFiber (getLane s l)).gov.threshold := by
        intro preOk h; split at h; · cases h
        · rename_i hge; omega
      unfold sliceJudgeGov at hj; dsimp only at hj
      cases act with
      | addOwner _ _ | removeOwner _ | reweight _ _ | changeT _ | closeLane | compound _ _ _ => exact hfc _ hj
      | _ => simp [GovAction.isFiveOrCompound] at h5
    cases hl : (getLane s l).lane with
    | zero => rw [hl] at hacc; exact hfrom true hacc
    | succ _ => rw [hl] at hacc; exact hfrom false hacc

theorem slice_law_18 : Law_18 sliceSystem := by
  intro (s : WorldState) hr l _
  exact reachable_govInv hr l

theorem slice_law_19 : Law_19 sliceSystem := by
  intro (s : WorldState) _ l aLim lim voices a hpLim hrec sLim hacc
  have hvf : ∀ (ls : AcceptedLog),
      readGovFiber { ls with entries := ls.entries ++ [aLim] } =
        { readGovFiber ls with limits := lim } := by
    intro ls
    rw [readGovFiber_append_eq ls aLim (by simp [hpLim, actFiber])]
    unfold stepGovView; rw [hpLim]
  have hbp : shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l aLim).1 a.basePt =
      shellBasePolicyAt sliceMechanisms s a.basePt :=
    shellBasePolicyAt_apply_eq s l aLim (fun _ bp' => by unfold sliceReadBasePolicy; rw [hvf]) a.basePt
  change shellJudge sliceMechanisms a.edition
    (getLane (shellApplyStep sliceMechanisms s l aLim).1 l)
    (shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l aLim).1 a.basePt) a = .accept
  change shellJudge sliceMechanisms a.edition (getLane s l)
    (shellBasePolicyAt sliceMechanisms s a.basePt) a = .accept at hacc
  rw [hbp]
  rcases getLane_shellApply_cases s l aLim with hsame | happ
  · rw [hsame]; exact hacc
  · rw [happ]
    have hvfL := hvf (getLane s l)
    have hgovEq : sliceReadGov { getLane s l with entries := (getLane s l).entries ++ [aLim] } =
        sliceReadGov (getLane s l) := by unfold sliceReadGov; rw [hvfL]
    have hakeyEq : ∀ pid, hasAnyKeyIn { getLane s l with entries := (getLane s l).entries ++ [aLim] } pid =
        hasAnyKeyIn (getLane s l) pid := by intro pid; unfold hasAnyKeyIn; rw [hvfL]
    have hsigEq : ∀ pid, sliceHasSignedInIn { getLane s l with entries := (getLane s l).entries ++ [aLim] } pid =
        sliceHasSignedInIn (getLane s l) pid := by intro pid; unfold sliceHasSignedInIn; rw [hvfL]
    unfold shellJudge at hacc ⊢
    cases hpre : sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
    | refuse _ => rw [hpre] at hacc; cases hacc
    | accept =>
      have hpre' : sliceMechanisms.checkPre { getLane s l with entries := (getLane s l).entries ++ [aLim] }
          (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a = .accept := hpre
      rw [hpre] at hacc; rw [hpre']; dsimp only at hacc ⊢
      cases hpl : a.raw.payload with
      | govAct act vs =>
        rw [hpl] at hacc; dsimp only at hacc ⊢
        have hjg : ∀ isBase bp ln,
            sliceMechanisms.judgeGov isBase { lane := ln, genesis := (getLane s l).genesis, entries := (getLane s l).entries ++ [aLim] } bp act vs a =
            sliceMechanisms.judgeGov isBase { lane := ln, genesis := (getLane s l).genesis, entries := (getLane s l).entries } bp act vs a := by
          intro isBase bp ln
          change sliceJudgeGov isBase _ bp act vs a = sliceJudgeGov isBase _ bp act vs a
          have hvfLn : readGovFiber { lane := ln, genesis := (getLane s l).genesis, entries := (getLane s l).entries ++ [aLim] } =
              { readGovFiber { lane := ln, genesis := (getLane s l).genesis, entries := (getLane s l).entries } with limits := lim } :=
            hvf { lane := ln, genesis := (getLane s l).genesis, entries := (getLane s l).entries }
          have hstep' : (stepGovAct isBase
                { readGovFiber { lane := ln, genesis := (getLane s l).genesis, entries := (getLane s l).entries } with limits := lim } act a.time).gov =
              (stepGovAct isBase (readGovFiber { lane := ln, genesis := (getLane s l).genesis, entries := (getLane s l).entries }) act a.time).gov := by
            cases act <;> rfl
          unfold sliceJudgeGov ownerPrecondOk hasAnyKeyIn sliceHasSignedInIn
          simp only [hvfLn, hstep']
        cases hln : (getLane s l).lane with
        | zero =>
          have hgl : { lane := 0, genesis := (getLane s l).genesis, entries := (getLane s l).entries } = getLane s l := by
            cases hls : getLane s l with | mk ln0 g0 e0 => rw [hls] at hln; dsimp only at hln; subst hln; rfl
          rw [hln] at hacc; dsimp only at hacc ⊢
          rw [hjg true _ 0, hgl]; exact hacc
        | succ n =>
          have hgl : { lane := n + 1, genesis := (getLane s l).genesis, entries := (getLane s l).entries } = getLane s l := by
            cases hls : getLane s l with | mk ln0 g0 e0 => rw [hls] at hln; dsimp only at hln; subst hln; rfl
          rw [hln] at hacc; dsimp only at hacc ⊢
          rw [hjg false _ (n + 1), hgl]; exact hacc
      | setLimits lim2 vs2 =>
        rw [hpl] at hacc; dsimp only at hacc ⊢; rw [sm_judgeLimits] at hacc ⊢
        unfold sliceJudgeLimits at hacc ⊢; rw [hgovEq]; exact hacc
      | revokePerm targetPid =>
        rw [hpl] at hacc; dsimp only at hacc ⊢; rw [sm_judgePerm] at hacc ⊢
        unfold sliceJudgePerm permRevokeBad evalPerm at hacc ⊢
        rw [hvfL]; exact hacc
      | revokeVerifier _ => exact rfl
      | registerKey tgt k =>
        rw [hpl] at hacc; dsimp only at hacc ⊢; rw [sm_judgeRegKey] at hacc ⊢
        unfold sliceJudgeRegKey at hacc ⊢; rw [hvfL]; exact hacc
      | heartbeat => exact rfl
      | _ => rw [hpl] at hrec; simp [ActPayload.isRecoveryOrFixedPath] at hrec

theorem slice_law_20 : Law_20 sliceSystem := by
  refine ⟨?_, ?_⟩
  · intro (s : WorldState) hr
    exact (reachable_govInv hr baseLane).2.2.2.2.2.2 rfl
  · intro (s : WorldState) _ l hcl
    refine ⟨?_, ?_⟩
    · intro a pt hpw
      rcases (isPurePartWrite_iff pt a.raw.payload).mp hpw with ⟨e, k, rv, rep, hpl⟩
      change (shellJudge sliceMechanisms a.edition (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt) a).isAccept = false
      unfold shellJudge
      cases sliceMechanisms.checkPre (getLane s l)
          (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
      | refuse _ => rfl
      | accept =>
        rw [hpl]; dsimp only; rw [sm_judgePart]
        cases rep <;> (unfold sliceJudgePart; dsimp only; have hcl' : (readGovFiber (getLane s l)).gov.closed = true := hcl; simp only [hcl', ite_true]; rfl)
    · intro u pt idx hsee
      change (sliceReadPartGate (getLane s l) ((parentLaneOf l).map (getLane s)) u pt idx).isSome = true
      change sliceCanRight (getLane s l) u pt .see = true at hsee
      unfold sliceReadPartGate
      rw [hsee]; simp only [Bool.not_true, Bool.false_eq_true, ite_false]
      cases parentLaneOf l with
      | none => rfl
      | some par =>
        simp only [Option.map_some]
        cases sliceCanRight (getLane s par) u pt .see <;> rfl

theorem slice_law_21 : Law_21 sliceSystem := by
  refine ⟨fun _ _ => rfl, ?_, ?_⟩
  · intro (s : WorldState) _ l a cfg voices hp hacc
    change voiceWeight (sliceReadGov (getLane s l)) (voices.map Prod.fst) ≥
      (sliceReadGov (getLane s l)).threshold
    change shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a = .accept at hacc
    unfold shellJudge at hacc
    cases hpre : sliceMechanisms.checkPre (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
    | refuse _ => rw [hpre] at hacc; cases hacc
    | accept =>
      rw [hpre, hp] at hacc; dsimp only at hacc; rw [sm_judgeGov] at hacc
      have hfrom : ∀ isBase,
          sliceJudgeGov isBase (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt) (.setSilence cfg) voices a = .accept →
          voiceWeight (readGovFiber (getLane s l)).gov (voices.map Prod.fst) ≥ (readGovFiber (getLane s l)).gov.threshold := by
        intro isBase hj
        unfold sliceJudgeGov at hj; dsimp only at hj
        split at hj; · cases hj
        · have hle := voiceWeight_validVoters_le
            (isBase || (shellBasePolicyAt sliceMechanisms s a.basePt).optInSigLanes.contains (getLane s l).lane)
            (shellBasePolicyAt sliceMechanisms s a.basePt).registeredKeys
            (readGovFiber (getLane s l)).gov voices
          rename_i hge; omega
      cases hl : (getLane s l).lane with
      | zero => rw [hl] at hacc; exact hfrom true hacc
      | succ _ => rw [hl] at hacc; exact hfrom false hacc
  · intro (s : WorldState) hr l a tgt projT voices hp hacc
    refine ⟨?_, shellApplyStep_preserves_govInv (fun l' => ((reachable_shellInv sliceMechanisms hr).1 l').1) (reachable_govInv hr) l a l⟩
    change (readGovFiber (getLane s l)).gov.silence.enabled = true
    change shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a = .accept at hacc
    unfold shellJudge at hacc
    cases hpre : sliceMechanisms.checkPre (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
    | refuse _ => rw [hpre] at hacc; cases hacc
    | accept =>
      rw [hpre, hp] at hacc; dsimp only at hacc; rw [sm_judgeGov] at hacc
      cases hl : (getLane s l).lane with
      | zero =>
        rw [hl] at hacc; dsimp only at hacc; unfold sliceJudgeGov at hacc; dsimp only at hacc
        split at hacc
        · rename_i hc; simp only [Bool.and_eq_true] at hc; exact hc.1.1.1
        · cases hacc
      | succ _ =>
        rw [hl] at hacc; dsimp only at hacc; unfold sliceJudgeGov at hacc; dsimp only at hacc
        split at hacc
        · rename_i hc; simp only [Bool.and_eq_true] at hc; exact hc.1.1.1
        · cases hacc

theorem slice_law_22 : Law_22 sliceSystem := by
  intro (s : WorldState) hr a pt rid prog w voices hp hacc
  have hMeta := ((reachable_shellInv sliceMechanisms hr).1 baseLane).1
  change shellJudge sliceMechanisms a.edition (getLane s baseLane)
    (shellBasePolicyAt sliceMechanisms s a.basePt) a = .accept at hacc
  unfold shellJudge at hacc
  cases hpre : sliceMechanisms.checkPre (getLane s baseLane)
      (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
  | refuse _ => rw [hpre] at hacc; cases hacc
  | accept =>
    rw [hpre, hp] at hacc
    rw [hMeta] at hacc; dsimp only [baseLane] at hacc
    rw [sm_judgeGov] at hacc
    unfold sliceJudgeGov at hacc; dsimp only at hacc
    split at hacc; · cases hacc
    split at hacc; · cases hacc
    by_cases hor : (decide (voiceWeight (readGovFiber (getLane s 0)).gov
          (validVoters (true || (shellBasePolicyAt sliceMechanisms s a.basePt).optInSigLanes.contains (getLane s 0).lane)
            (shellBasePolicyAt sliceMechanisms s a.basePt).registeredKeys voices) ≥
        (readGovFiber (getLane s 0)).gov.threshold) ||
        (shellBasePolicyAt sliceMechanisms s a.basePt).baseRuleDelegated.contains (pt, a.raw.sender)) = true
    · rcases Bool.or_eq_true_iff.mp hor with hvw | hdel
      · left
        have h1 : voiceWeight (readGovFiber (getLane s 0)).gov
            (validVoters (true || (shellBasePolicyAt sliceMechanisms s a.basePt).optInSigLanes.contains (getLane s 0).lane)
              (shellBasePolicyAt sliceMechanisms s a.basePt).registeredKeys voices) ≥
            (readGovFiber (getLane s 0)).gov.threshold := of_decide_eq_true hvw
        have hle := voiceWeight_validVoters_le
          (true || (shellBasePolicyAt sliceMechanisms s a.basePt).optInSigLanes.contains (getLane s 0).lane)
          (shellBasePolicyAt sliceMechanisms s a.basePt).registeredKeys
          (readGovFiber (getLane s 0)).gov voices
        change voiceWeight (readGovFiber (getLane s 0)).gov (voices.map Prod.fst) ≥
          (readGovFiber (getLane s 0)).gov.threshold
        omega
      · right
        exact List.mem_of_elem_eq_true hdel
    · simp only [hor] at hacc; cases hacc

theorem slice_law_23 : Law_23 sliceSystem := by
  refine ⟨fun p0 k0 => ⟨rfl, rfl, ?_⟩, ?_⟩
  · dsimp only [sliceSystem, sliceShell, getLane, initLane, nmGet]
    change sliceHasKeyIn (initLane baseLane (p0, k0)) p0 k0 = true
    simp [sliceHasKeyIn, readGovFiber, initGovView, initLane, slice]
  · intro (s : WorldState) hr
    refine ⟨?_, fun _ _ => ⟨rfl, rfl⟩⟩
    intro pid hhas
    dsimp only [sliceSystem, sliceShell] at hhas ⊢
    rw [sm_permMeta] at hhas ⊢; unfold slicePermMeta at hhas ⊢
    cases hev : evalPerm (readGovFiber (getLane s (permLaneOf pid))) pid with
    | none => rw [hev] at hhas; cases hhas
    | some pr =>
      have hfg := evalPerm_findGrant hev
      have hne := (permLogInv_findGrant_props (reachable_permInv hr (permLaneOf pid)) hfg).2.2
      simp only [Option.map_some, ne_eq, Option.some.injEq]
      exact hne

/-! #### 6.7 Laws 24–29 (Bimodal Permissions) -/

theorem slice_law_24 : Law_24 sliceSystem := by
  intro (s : WorldState) _ l a spec hp hacc
  change shellJudge sliceMechanisms a.edition (getLane s l)
    (shellBasePolicyAt sliceMechanisms s a.basePt) a = .accept at hacc
  unfold shellJudge at hacc
  cases hpre : sliceMechanisms.checkPre (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
  | refuse _ => rw [hpre] at hacc; cases hacc
  | accept =>
    rw [hpre, hp] at hacc; dsimp only at hacc; rw [sm_judgePerm] at hacc
    unfold sliceJudgePerm at hacc; dsimp only at hacc
    split at hacc; · cases hacc
    split at hacc; · cases hacc
    split at hacc; · cases hacc
    split at hacc; · cases hacc
    split at hacc; · cases hacc
    rename_i hgiv
    split at hacc; · cases hacc
    rename_i hrts
    have hgiv' : spec.giver = a.raw.sender := by
      cases h : (spec.giver == a.raw.sender) with
      | true => exact beq_iff_eq.mp h
      | false =>
        have hb : (spec.giver != a.raw.sender) = true := by simp [bne, h]
        exact absurd hb hgiv
    have hrts' : spec.rights.all (fun r => sliceCanRight (getLane s l) spec.giver spec.part r) = true := by
      cases h : spec.rights.all (fun r => sliceCanRight (getLane s l) spec.giver spec.part r) with
      | true => rfl
      | false => simp [h] at hrts
    refine ⟨hgiv', ?_⟩
    intro r hr
    have hcr := List.all_eq_true.mp hrts' r hr
    cases r with
    | see => exact hcr
    | write => exact hcr

theorem slice_law_25 : Law_25 sliceSystem := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · -- (a) Non-person cannot receive `give`
    intro (s : WorldState) _ l a spec hp hnp hgive
    change (shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a).isAccept = false
    unfold shellJudge
    cases sliceMechanisms.checkPre (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
    | refuse _ => rfl
    | accept =>
      rw [hp]; dsimp only; rw [sm_judgePerm]
      unfold sliceJudgePerm; dsimp only
      split; · rfl
      split; · rfl
      split; · rfl
      split; · rfl
      split; · rfl
      split; · rfl
      simp [hgive, hnp, Verdict.isAccept]
  · -- (b) Borrower cannot launder `borrow` into `give`
    intro (s : WorldState) hr l a spec usedPid hp hused hkind hgive
    change (shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a).isAccept = false
    unfold shellJudge
    cases sliceMechanisms.checkPre (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
    | refuse _ => rfl
    | accept =>
      rw [hp]; dsimp only; rw [sm_judgePerm]
      unfold sliceJudgePerm; dsimp only
      split; · rfl
      split; · rfl
      split; · rfl
      split; · rfl
      split; · rfl
      split; · rfl
      split; · rfl
      dsimp only [sliceSystem, sliceShell] at hkind; rw [sm_permMeta] at hkind; unfold slicePermMeta at hkind
      cases hev : evalPerm (readGovFiber (getLane s (permLaneOf usedPid))) usedPid with
      | none => rw [hev] at hkind; cases hkind
      | some pr =>
        rcases pr with ⟨uSpec, uRs⟩
        rw [hev] at hkind
        simp only [Option.map_some, Option.some.injEq] at hkind
        by_cases hln : permLaneOf usedPid = l
        · subst hln
          have hbad : permUsedBad (readGovFiber (getLane s (permLaneOf usedPid))) a.raw.usedPerm spec.kind = true := by
            unfold permUsedBad; rw [hused]; dsimp only; rw [hev]; dsimp only; rw [hkind, hgive]; rfl
          simp [hbad, Verdict.isAccept]
        · have hnone : evalPerm (readGovFiber (getLane s l)) usedPid = none := by
            cases he2 : evalPerm (readGovFiber (getLane s l)) usedPid with
            | none => rfl
            | some pr2 =>
              have hfg2 := evalPerm_findGrant he2
              have hprops := permLogInv_findGrant_props (reachable_permInv hr l) hfg2
              have : permLaneOf usedPid = l := by rw [← hprops.2.1]; exact hprops.1
              exact absurd this hln
          have hbad : permUsedBad (readGovFiber (getLane s l)) a.raw.usedPerm spec.kind = true := by
            unfold permUsedBad; rw [hused]; dsimp only; rw [hnone]
          simp [hbad, Verdict.isAccept]
  · -- (c) Every standing `borrow` has a standing parent
    intro (s : WorldState) hr pid hhas hkind
    dsimp only [sliceSystem, sliceShell] at hhas hkind ⊢
    rw [sm_permMeta] at hhas hkind ⊢; unfold slicePermMeta at hhas hkind ⊢
    cases hev : evalPerm (readGovFiber (getLane s (permLaneOf pid))) pid with
    | none => rw [hev] at hhas; cases hhas
    | some pr =>
      rw [hev] at hkind
      simp only [Option.map_some, Option.some.injEq] at hkind
      unfold evalPerm at hev
      cases hlen : (readGovFiber (getLane s (permLaneOf pid))).grants.length with
      | zero => rw [hlen] at hev; cases hev
      | succ f =>
        rw [hlen] at hev
        unfold evalPermFuel at hev
        split at hev; · cases hev
        cases hfg : findGrant (readGovFiber (getLane s (permLaneOf pid))).grants pid with
        | none => rw [hfg] at hev; cases hev
        | some spec =>
          rw [hfg] at hev; dsimp only at hev
          cases hk : spec.kind with
          | give =>
            rw [hk] at hev; injection hev with hpr; subst hpr; rw [hk] at hkind; cases hkind
          | borrow =>
            rw [hk] at hev; dsimp only at hev
            cases hpar : spec.fromPerm with
            | none => rw [hpar] at hev; cases hev
            | some par =>
              rw [hpar] at hev; dsimp only at hev
              cases hevPar : evalPermFuel f (readGovFiber (getLane s (permLaneOf pid))).grants
                  (readGovFiber (getLane s (permLaneOf pid))).revoked par with
              | none => rw [hevPar] at hev; cases hev
              | some parPr =>
                rw [hevPar] at hev; injection hev with hpr; subst hpr
                have hevParFull : evalPerm (readGovFiber (getLane s (permLaneOf pid))) par = some parPr := by
                  unfold evalPerm; rw [hlen]
                  exact evalPermFuel_mono f _ _ par parPr hevPar
                have hfgPar := evalPerm_findGrant hevParFull
                have hprops := permLogInv_findGrant_props (reachable_permInv hr (permLaneOf pid)) hfgPar
                have hlaneEq : permLaneOf par = permLaneOf pid := by
                  rw [← hprops.2.1]; exact hprops.1
                refine ⟨par, ?_, ?_⟩
                · simp only [Option.map_some, Option.bind_some]; exact hpar
                · rw [hlaneEq, hevParFull]; rfl
  · -- (d) Borrow cannot revoke itself or its parent
    intro (s : WorldState) hr l a usedPid targetPid hp hused hkind hself
    change (shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a).isAccept = false
    unfold shellJudge
    cases sliceMechanisms.checkPre (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
    | refuse _ => rfl
    | accept =>
      rw [hp]; dsimp only; rw [sm_judgePerm]
      unfold sliceJudgePerm; dsimp only
      dsimp only [sliceSystem, sliceShell] at hkind hself; rw [sm_permMeta] at hkind hself; unfold slicePermMeta at hkind hself
      cases hev : evalPerm (readGovFiber (getLane s (permLaneOf usedPid))) usedPid with
      | none => rw [hev] at hkind; cases hkind
      | some pr =>
        rcases pr with ⟨uSpec, uRs⟩
        rw [hev] at hkind hself
        simp only [Option.map_some, Option.some.injEq, Option.bind_some] at hkind hself
        by_cases hln : permLaneOf usedPid = l
        · subst hln
          have hbad : permRevokeBad (readGovFiber (getLane s (permLaneOf usedPid))) a.raw.usedPerm targetPid = true := by
            unfold permRevokeBad; rw [hused]; dsimp only; rw [hev]; dsimp only; rw [hkind]
            rcases hself with rfl | hpar
            · simp
            · rw [hpar]; simp
          simp [hbad, Verdict.isAccept]
        · have hnone : evalPerm (readGovFiber (getLane s l)) usedPid = none := by
            cases he2 : evalPerm (readGovFiber (getLane s l)) usedPid with
            | none => rfl
            | some pr2 =>
              have hfg2 := evalPerm_findGrant he2
              have hprops := permLogInv_findGrant_props (reachable_permInv hr l) hfg2
              have : permLaneOf usedPid = l := by rw [← hprops.2.1]; exact hprops.1
              exact absurd this hln
          have hbad : permRevokeBad (readGovFiber (getLane s l)) a.raw.usedPerm targetPid = true := by
            unfold permRevokeBad; rw [hused]; dsimp only; rw [hnone]
          simp [hbad, Verdict.isAccept]

theorem slice_law_26 : Law_26 sliceSystem := by
  refine ⟨?_, ?_⟩
  · intro (s : WorldState) _ pid hhas
    dsimp only [sliceSystem, sliceShell] at hhas ⊢; rw [sm_permMeta] at hhas ⊢; unfold slicePermMeta at hhas ⊢
    cases hev : evalPerm (readGovFiber (getLane s (permLaneOf pid))) pid with
    | none => rw [hev] at hhas; cases hhas
    | some _ => rfl
  · intro (s : WorldState) _ l a giverPid givePid p hp hne hhas hkind _
    change ((evalPerm (readGovFiber (getLane (shellApplyStep sliceMechanisms s l a).1 (permLaneOf givePid))) givePid).map Prod.fst).isSome = true
    change ((evalPerm (readGovFiber (getLane s (permLaneOf givePid))) givePid).map Prod.fst).isSome = true at hhas
    change ((evalPerm (readGovFiber (getLane s (permLaneOf givePid))) givePid).map Prod.fst).map GrantSpec.kind = some .give at hkind
    by_cases hln : permLaneOf givePid = l
    · rw [hln] at hhas hkind ⊢
      rcases getLane_shellApply_cases s l a with hsame | happ
      · rw [hsame]; exact hhas
      · rw [happ]
        cases hev : evalPerm (readGovFiber (getLane s l)) givePid with
        | none => rw [hev] at hhas; cases hhas
        | some pr =>
          rw [hev] at hkind
          simp only [Option.map_some, Option.some.injEq] at hkind
          have hfg := evalPerm_findGrant hev
          have hvf : readGovFiber { getLane s l with entries := (getLane s l).entries ++ [a] } =
              { readGovFiber (getLane s l) with revoked := (readGovFiber (getLane s l)).revoked ++ [giverPid] } := by
            rw [readGovFiber_append_eq _ a (by simp [hp, actFiber])]; unfold stepGovView; rw [hp]
          rw [hvf]
          unfold evalPerm at hev ⊢
          cases hlen : (readGovFiber (getLane s l)).grants.length with
          | zero => rw [hlen] at hev; cases hev
          | succ f =>
            rw [hlen] at hev
            unfold evalPermFuel at hev ⊢
            cases hr : isRevoked (readGovFiber (getLane s l)).revoked givePid with
            | true => rw [hr] at hev; cases hev
            | false =>
              have hr' : isRevoked ((readGovFiber (getLane s l)).revoked ++ [giverPid]) givePid = false := by
                unfold isRevoked at hr ⊢
                simp only [List.contains_append, List.contains_cons, List.contains_nil, Bool.or_false, hr, Bool.false_or]
                exact beq_false_of_ne hne
              rw [hr', hfg]; simp [hkind]
    · rw [getLane_shellApply_ne sliceMechanisms s (Ne.symm hln)]; exact hhas

theorem slice_law_27 : Law_27 sliceSystem := by
  intro (s : WorldState) _ l a target givePid hact hhas _ _
  change ((evalPerm (readGovFiber (getLane (shellApplyStep sliceMechanisms s l a).1 (permLaneOf givePid))) givePid).map Prod.fst).isSome = true
  change ((evalPerm (readGovFiber (getLane s (permLaneOf givePid))) givePid).map Prod.fst).isSome = true at hhas
  by_cases hln : permLaneOf givePid = l
  · rw [hln] at hhas ⊢
    rcases getLane_shellApply_cases s l a with hsame | happ
    · rw [hsame]; exact hhas
    · rw [happ]
      rcases hact with ⟨voices, hrem | ⟨pt, hsil⟩⟩
      · have hvf : readGovFiber { getLane s l with entries := (getLane s l).entries ++ [a] } =
            stepGovView ((getLane s l).lane == baseLane) (readGovFiber (getLane s l)) a :=
          readGovFiber_append_eq _ a (by simp [hrem, actFiber])
        rw [hvf]; unfold stepGovView; rw [hrem]; exact hhas
      · have hvf : readGovFiber { getLane s l with entries := (getLane s l).entries ++ [a] } =
            stepGovView ((getLane s l).lane == baseLane) (readGovFiber (getLane s l)) a :=
          readGovFiber_append_eq _ a (by simp [hsil, actFiber])
        rw [hvf]; unfold stepGovView; rw [hsil]; exact hhas
  · rw [getLane_shellApply_ne sliceMechanisms s (Ne.symm hln)]; exact hhas

theorem slice_law_28 : Law_28 sliceSystem := by
  intro (s : WorldState) _ l a ownerPid permId hsnd hp hown hhas hpl hcause hused hauth hsteps hbytes _
  change a.raw.actSteps ≤ sliceCeilings.maxActSteps at hsteps
  change a.raw.actBytes ≤ sliceCeilings.maxActBytes at hbytes
  have hpre : sliceCheckPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a = .accept := by
    unfold sliceCheckPre
    have h1 : ¬ (a.raw.actSteps > sliceCeilings.maxActSteps) := by omega
    have h2 : ¬ (a.raw.actBytes > sliceCeilings.maxActBytes) := by omega
    simp only [h1, h2, hcause, Option.isSome_none, Bool.and_false]
    cases ha : a.raw.auth with
    | none => rfl
    | some auth =>
      have hv := hauth auth ha
      change sliceCheckVerifier (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers auth.verifier = true at hv
      simp [hv]
  have hj : shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a = .accept := by
    unfold shellJudge
    have hpre' : sliceMechanisms.checkPre (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a = .accept := hpre
    rw [hpre', hp]; dsimp only; rw [sm_judgePerm]
    unfold sliceJudgePerm permRevokeBad
    rw [hused, hsnd]
    have hpo : partyIsOwner (readGovFiber (getLane s l)).gov (.person ownerPid) = true := hown
    simp [hpo]
  have hlaneEq : permLaneOf permId = l := by
    dsimp only [sliceSystem, sliceShell] at hpl; rw [sm_permMeta] at hpl; unfold slicePermMeta at hpl
    cases hev : evalPerm (readGovFiber (getLane s (permLaneOf permId))) permId with
    | none => rw [hev] at hpl; cases hpl
    | some _ => rw [hev] at hpl; injection hpl
  refine ⟨hj, ?_⟩
  change ((evalPerm (readGovFiber (getLane (shellApplyStep sliceMechanisms s l a).1 (permLaneOf permId))) permId).map Prod.fst).isSome = false
  rw [hlaneEq, getLane_shellApply_same]
  unfold shellStepLocal; dsimp only; rw [hj]
  dsimp only
  have hvf : readGovFiber { getLane s l with entries := (getLane s l).entries ++ [a] } =
      { readGovFiber (getLane s l) with revoked := (readGovFiber (getLane s l)).revoked ++ [permId] } := by
    rw [readGovFiber_append_eq _ a (by simp [hp, actFiber])]; unfold stepGovView; rw [hp]
  rw [hvf]; unfold evalPerm
  cases (readGovFiber (getLane s l)).grants.length with
  | zero => rfl
  | succ f =>
    unfold evalPermFuel
    have hrev : isRevoked ((readGovFiber (getLane s l)).revoked ++ [permId]) permId = true := by
      unfold isRevoked; simp
    rw [hrev]; rfl

private theorem evalPerm_append_grant_ne {l : LaneId} {v : GovFiberView}
    (h : PermLogInv l v.grants) (spec : GrantSpec)
    (_hfresh : findGrant v.grants spec.permId = none)
    {pid : PermId} (hne : pid ≠ spec.permId) :
    evalPerm { v with grants := v.grants ++ [spec] } pid = evalPerm v pid := by
  have hfgPid : findGrant (v.grants ++ [spec]) pid = findGrant v.grants pid := by
    rw [findGrant_append]
    cases h1 : findGrant v.grants pid with
    | some _ => rfl
    | none =>
      unfold findGrant; simp only [List.find?_cons, List.find?_nil]
      have hb : (spec.permId == pid) = false := beq_false_of_ne hne.symm
      simp [hb]
  cases h1 : findGrant v.grants pid with
  | none =>
    rw [h1] at hfgPid
    unfold evalPerm
    rw [evalPermFuel_none_of_findGrant_none _ _ _ pid hfgPid,
        evalPermFuel_none_of_findGrant_none _ _ _ pid h1]
  | some s0 =>
    have hsub : ∀ p sp, findGrant v.grants p = some sp → findGrant (v.grants ++ [spec]) p = some sp := by
      intro p sp hfp; rw [findGrant_append, hfp]
    have hdep : ∀ (f : Nat) (p : PermId) (sp : GrantSpec),
        findGrant v.grants p = some sp →
        evalPermFuel f (v.grants ++ [spec]) v.revoked p = evalPermFuel f v.grants v.revoked p := by
      intro f
      induction f with
      | zero => intro _ _ _; rfl
      | succ f' ihf =>
        intro p sp hfp
        unfold evalPermFuel
        rw [hsub p sp hfp, hfp]
        split
        · rfl
        · dsimp only
          cases hk : sp.kind with
          | give => rfl
          | borrow =>
            have hparEx : ∃ par parSp, sp.fromPerm = some par ∧ findGrant v.grants par = some parSp := by
              rename_i hnr
              clear ihf hsub hfgPid h1 s0 _hfresh hne spec hnr
              generalize hgs : v.grants = gs at h hfp ⊢
              clear hgs
              induction h with
              | nil => simp [findGrant] at hfp
              | @snoc xs sp' hxs _ _ _ hbor ihp =>
                rw [findGrant_append] at hfp
                cases hx : findGrant xs p with
                | some s1 =>
                  rw [hx] at hfp; dsimp only at hfp; injection hfp with heq; subst heq
                  rcases ihp hx with ⟨par, parSp, hpar, hfpPar⟩
                  exact ⟨par, parSp, hpar, by rw [findGrant_append, hfpPar]⟩
                | none =>
                  rw [hx] at hfp; dsimp only at hfp
                  unfold findGrant at hfp; simp only [List.find?_cons, List.find?_nil] at hfp
                  by_cases he : sp'.permId = p
                  · simp only [he, beq_self_eq_true] at hfp
                    injection hfp with hsp; subst hsp
                    rcases hbor hk with ⟨par, hpar, hsome⟩
                    cases hfp2 : findGrant xs par with
                    | none => rw [hfp2] at hsome; cases hsome
                    | some parSp =>
                      exact ⟨par, parSp, hpar, by rw [findGrant_append, hfp2]⟩
                  · have hb : (sp'.permId == p) = false := beq_false_of_ne he
                    simp only [hb] at hfp; cases hfp
            rcases hparEx with ⟨par, parSp, hpar, hfpPar⟩
            rw [hpar]; dsimp only
            rw [ihf par parSp hfpPar]
    unfold evalPerm
    rw [hdep (v.grants ++ [spec]).length pid s0 h1]
    exact evalPermFuel_stable h pid (v.grants ++ [spec]).length (by simp)

theorem slice_law_29 : Law_29 sliceSystem := by
  intro (s : WorldState) hr l a spec hp hacc
  have hPerm := reachable_permInv hr l
  have hfresh : findGrant (readGovFiber (getLane s l)).grants spec.permId = none := by
    change shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a = .accept at hacc
    unfold shellJudge at hacc
    cases hpre : sliceMechanisms.checkPre (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
    | refuse _ => rw [hpre] at hacc; cases hacc
    | accept =>
      rw [hpre, hp] at hacc; dsimp only at hacc; rw [sm_judgePerm] at hacc
      unfold sliceJudgePerm at hacc; dsimp only at hacc
      split at hacc; · cases hacc
      split at hacc; · cases hacc
      split at hacc; · cases hacc
      rename_i hdup
      cases h : findGrant (readGovFiber (getLane s l)).grants spec.permId <;> simp_all
  have hvf : readGovFiber { getLane s l with entries := (getLane s l).entries ++ [a] } =
      { readGovFiber (getLane s l) with grants := (readGovFiber (getLane s l)).grants ++ [spec] } := by
    rw [readGovFiber_append_eq _ a (by simp [hp, actFiber])]; unfold stepGovView; rw [hp]
  have hstep : ∀ (r : Right), r ∉ spec.rights →
      sliceCanRight (getLane s l) spec.holder spec.part r = false →
      sliceCanRight (getLane (shellApplyStep sliceMechanisms s l a).1 l) spec.holder spec.part r = false := by
    intro r hnotIn hfalse
    rcases getLane_shellApply_cases s l a with hsame | happ
    · rw [hsame]; exact hfalse
    · rw [happ]
      cases hwho : spec.holder with
      | system => rfl
      | _ =>
        rw [hwho] at hfalse
        unfold sliceCanRight at hfalse ⊢
        simp only [beq_iff_eq, reduceCtorEq, ite_false] at hfalse ⊢
        rw [hvf]
        simp only [Bool.or_eq_false_iff, List.any_eq_false] at hfalse ⊢
        refine ⟨hfalse.1, ?_⟩
        intro sp hsp
        rcases List.mem_append.mp hsp with hmem | hmem
        · by_cases heqId : sp.permId = spec.permId
          · exfalso
            have hneNone : findGrant (readGovFiber (getLane s l)).grants spec.permId ≠ none := by
              clear hfalse hacc hPerm hr hnotIn hwho hvf
              generalize hlg : (readGovFiber (getLane s l)).grants = lg at hmem ⊢
              clear hlg
              induction lg with
              | nil => cases hmem
              | cons y ys ih =>
                unfold findGrant; simp only [List.find?_cons]
                rcases List.mem_cons.mp hmem with rfl | hmem'
                · rw [heqId]; simp
                · cases y.permId == spec.permId with
                  | true => simp
                  | false => exact ih hmem'
            exact hneNone hfresh
          · have hevEq := evalPerm_append_grant_ne hPerm spec hfresh heqId
            have hfold := hfalse.2 sp hmem
            simp only [hevEq]
            exact hfold
        · have hxa : sp = spec := List.mem_singleton.mp hmem
          rw [hxa]
          split
          · cases he : evalPerm { readGovFiber (getLane s l) with grants := (readGovFiber (getLane s l)).grants ++ [spec] } spec.permId with
            | none => simp
            | some pr =>
              have hfg := evalPerm_findGrant he
              have hfgSpec : findGrant ((readGovFiber (getLane s l)).grants ++ [spec]) spec.permId = some spec := by
                rw [findGrant_append, hfresh]; unfold findGrant; simp
              rw [hfgSpec] at hfg; injection hfg with hpr1
              have hsub := evalPerm_rights_sub (f := ((readGovFiber (getLane s l)).grants ++ [spec]).length)
                (by simpa [evalPerm, hpr1] using he)
              cases hc : pr.2.contains r with
              | false =>
                intro hm; dsimp only at hm; rw [hc] at hm; cases hm
              | true =>
                have hrIn := List.mem_of_elem_eq_true hc
                rw [← hpr1] at hsub
                exact absurd (hsub r hrIn) hnotIn
          · simp
  refine ⟨fun hrw hns => hstep .see (by simp [hrw]) hns,
          fun hrs hnw => hstep .write (by simp [hrs]) hnw⟩

/-! #### 6.8 Laws 30, 32, 33 (Identity, Signatures & Multi-Key One Voice) -/

theorem slice_law_30 : Law_30 sliceSystem := by
  intro (s : WorldState) _ l a auth ha hinv
  change (shellJudge sliceMechanisms a.edition (getLane s l)
    (shellBasePolicyAt sliceMechanisms s a.basePt) a).isAccept = false
  change sliceCheckVerifier (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers auth.verifier = false at hinv
  unfold shellJudge
  have hpre : (sliceCheckPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a).isAccept = false := by
    unfold sliceCheckPre
    split; · rfl
    split; · rfl
    by_cases hc4 : (match a.cause with | some c => decide (c.depth > sliceCeilings.maxCauseDepth) | none => false) = true
    · simp [hc4, Verdict.isAccept]
    · simp only [hc4, ha, hinv, Bool.not_false, ite_true]; rfl
  cases hc : sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
  | refuse _ => rfl
  | accept =>
    have hc' : sliceCheckPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a = .accept := hc
    rw [hc'] at hpre; cases hpre

theorem slice_law_32 : Law_32 sliceSystem := by
  refine ⟨?_, ?_⟩
  · intro (s : WorldState) hr l a act voices hbl hp h5 hacc
    have hGov := reachable_govInv hr l
    have hMeta := ((reachable_shellInv sliceMechanisms hr).1 l).1
    let bp := shellBasePolicyAt sliceMechanisms s a.basePt
    change shellJudge sliceMechanisms a.edition (getLane s l) bp a = .accept at hacc
    unfold shellJudge at hacc
    cases hpre : sliceMechanisms.checkPre (getLane s l) bp.activeVerifiers a with
    | refuse _ => rw [hpre] at hacc; cases hacc
    | accept =>
      rw [hpre, hp] at hacc; dsimp only at hacc; rw [sm_judgeGov] at hacc
      have hReq : ((l == baseLane) || bp.optInSigLanes.contains (getLane s l).lane) = true := by
        rw [hMeta]
        rcases hbl with rfl | hopt
        · simp [baseLane]
        · have hc : bp.optInSigLanes.contains l = true := List.elem_eq_true_of_mem hopt
          rw [hc, Bool.or_true]
      have hge : voiceWeight (sliceReadGov (getLane s l))
          (validVoters true bp.registeredKeys voices) ≥
          (sliceReadGov (getLane s l)).threshold := by
        have hfrom : ∀ isBase (hreq : (isBase || bp.optInSigLanes.contains (getLane s l).lane) = true),
            sliceJudgeGov isBase (getLane s l) bp act voices a = .accept →
            voiceWeight (readGovFiber (getLane s l)).gov (validVoters true bp.registeredKeys voices) ≥
              (readGovFiber (getLane s l)).gov.threshold := by
          intro isBase hreq hj
          unfold sliceJudgeGov at hj; dsimp only at hj
          rw [hreq] at hj
          have hfc : ∀ preOk,
              (if voiceWeight (readGovFiber (getLane s l)).gov (validVoters true bp.registeredKeys voices) < (readGovFiber (getLane s l)).gov.threshold then Verdict.refuse 171
               else if !preOk = true then Verdict.refuse 161
               else if !validGovB isBase (stepGovAct isBase (readGovFiber (getLane s l)) act a.time).gov = true then Verdict.refuse 181
               else Verdict.accept) = Verdict.accept →
              voiceWeight (readGovFiber (getLane s l)).gov (validVoters true bp.registeredKeys voices) ≥ (readGovFiber (getLane s l)).gov.threshold := by
            intro preOk h; split at h; · cases h
            · rename_i hlt; omega
          cases act with
          | addOwner _ _ | removeOwner _ | reweight _ _ | changeT _ | closeLane | compound _ _ _ => exact hfc _ hj
          | _ => simp [GovAction.isFiveOrCompound] at h5
        cases hl : (getLane s l).lane with
        | zero =>
          rw [hl] at hacc; dsimp only at hacc
          exact hfrom true (by simp) hacc
        | succ k =>
          rw [hl] at hacc; dsimp only at hacc
          have hlb : (l == baseLane) = false := by
            have hne : l ≠ 0 := by rw [← hMeta, hl]; exact Nat.succ_ne_zero k
            exact beq_false_of_ne hne
          rw [hlb, Bool.false_or] at hReq
          exact hfrom false (by simpa [hl] using hReq) hacc
      have ht1 : (sliceReadGov (getLane s l)).threshold ≥ 1 := hGov.2.2.1
      have hne : validVoters true bp.registeredKeys voices ≠ [] := by
        intro hempty
        rw [hempty] at hge
        simp [voiceWeight, List.eraseDups, List.eraseDupsBy, List.eraseDupsBy.loop] at hge
        omega
      unfold validVoters at hne
      simp only [ite_true] at hne
      cases hf : voices.filter (fun x => match x.2 with
        | some sig => bp.registeredKeys.any (fun y => y.1 == x.1 && y.2 == sig.key) &&
                      sliceVerifySig sig.key sig.payloadHash sig
        | none => false) with
      | nil => rw [hf] at hne; exact absurd rfl hne
      | cons pair rest =>
        have hmemF : pair ∈ voices.filter (fun x => match x.2 with
            | some sig => bp.registeredKeys.any (fun y => y.1 == x.1 && y.2 == sig.key) &&
                          sliceVerifySig sig.key sig.payloadHash sig
            | none => false) := by rw [hf]; exact List.mem_cons_self
        have ⟨hmemV, hpred⟩ := List.mem_filter.mp hmemF
        cases hms : pair.2 with
        | none => rw [hms] at hpred; cases hpred
        | some sig =>
          rw [hms] at hpred
          simp only [Bool.and_eq_true] at hpred
          rcases List.any_eq_true.mp hpred.1 with ⟨⟨p', k'⟩, hmemK, hpk⟩
          simp only [Bool.and_eq_true, beq_iff_eq] at hpk
          rcases hpk with ⟨rfl, rfl⟩
          exact ⟨pair.1, sig, by rwa [← hms], hmemK, hpred.2⟩
  · intro (s : WorldState) _ l a pt _ _ hpw
    rcases (isPurePartWrite_iff pt a.raw.payload).mp hpw with ⟨e, k, rv, rep, hpl⟩
    change shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a =
      shellJudge sliceMechanisms a.edition (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt) { a with raw := { a.raw with sig := none } }
    unfold shellJudge
    have hpre : sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a =
        sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers
          { a with raw := { a.raw with sig := none } } := rfl
    rw [hpre]
    cases sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers
        { a with raw := { a.raw with sig := none } } with
    | refuse _ => rfl
    | accept =>
      rw [hpl]; dsimp only
      rfl

theorem slice_law_33 : Law_33 sliceSystem := by
  intro (s : WorldState) _ l a act pid s1 s2 rest hk1 hk2 hv1 hv2 hp
  let bp := shellBasePolicyAt sliceMechanisms s a.basePt
  let a2 : StampedAct := { a with raw := { a.raw with payload := .govAct act ((pid, some s1) :: rest) } }
  change shellJudge sliceMechanisms a.edition (getLane s l) bp a =
    shellJudge sliceMechanisms a2.edition (getLane s l) bp a2
  unfold shellJudge
  have hpre : sliceMechanisms.checkPre (getLane s l) bp.activeVerifiers a =
      sliceMechanisms.checkPre (getLane s l) bp.activeVerifiers a2 := rfl
  rw [hpre]
  cases sliceMechanisms.checkPre (getLane s l) bp.activeVerifiers a2 with
  | refuse _ => rfl
  | accept =>
    rw [hp]; dsimp only [a2]
    have herase : ∀ xs : List PersonId, (pid :: pid :: xs).eraseDups = (pid :: xs).eraseDups := by
      intro xs
      rw [List.eraseDups_cons, List.eraseDups_cons]
      simp
    have hvEq : ∀ reqSig,
        voiceWeight (readGovFiber (getLane s l)).gov
          (validVoters reqSig bp.registeredKeys ((pid, some s1) :: (pid, some s2) :: rest)) =
        voiceWeight (readGovFiber (getLane s l)).gov
          (validVoters reqSig bp.registeredKeys ((pid, some s1) :: rest)) := by
      intro reqSig
      cases reqSig with
      | false =>
        unfold validVoters voiceWeight
        simp only [Bool.false_eq_true, ite_false, List.map_cons]
        rw [herase]
      | true =>
        unfold validVoters voiceWeight
        have h1 : (bp.registeredKeys.any (fun x => x.1 == pid && x.2 == s1.key) &&
                   sliceVerifySig s1.key s1.payloadHash s1) = true := by
          simp only [Bool.and_eq_true]
          exact ⟨List.any_eq_true.mpr ⟨(pid, s1.key), hk1, by simp⟩, hv1⟩
        have h2 : (bp.registeredKeys.any (fun x => x.1 == pid && x.2 == s2.key) &&
                   sliceVerifySig s2.key s2.payloadHash s2) = true := by
          simp only [Bool.and_eq_true]
          exact ⟨List.any_eq_true.mpr ⟨(pid, s2.key), hk2, by simp⟩, hv2⟩
        simp only [ite_true, List.filter_cons, h1, h2, List.map_cons]
        rw [herase]
    cases hl : (getLane s l).lane with
    | zero =>
      dsimp only; rw [sm_judgeGov]
      unfold sliceJudgeGov; simp only [hvEq]
    | succ _ =>
      dsimp only; rw [sm_judgeGov]
      unfold sliceJudgeGov; simp only [hvEq]

/-! #### 6.9 Laws 34–40 (Parts, Uniform Reads, Layers, `:replaces`, Refused Receipts) -/

theorem slice_law_34 : Law_34 sliceSystem := by
  intro (s : WorldState) _ l a p1 p2 u idx hne hpw
  rcases (isPurePartWrite_iff p1 a.raw.payload).mp hpw with ⟨e, k, rv, rep, hpl⟩
  have hng : actFiber a.raw.payload ≠ some .govAuth := by simp [hpl, actFiber]
  have hnp : actFiber a.raw.payload ≠ some (.part p2) := by simp [hpl, actFiber, hne]
  have hparNe : ∀ par, parentLaneOf l = some par → l ≠ par := by
    intro par hpl0
    cases l with
    | zero => cases hpl0
    | succ n => cases n with
      | zero => cases hpl0
      | succ m => cases m with
        | zero => simp [parentLaneOf] at hpl0; subst hpl0; decide
        | succ _ => cases hpl0
  change sliceReadPartGate (getLane (shellApplyStep sliceMechanisms s l a).1 l)
           ((parentLaneOf l).map (getLane (shellApplyStep sliceMechanisms s l a).1)) u p2 idx =
         sliceReadPartGate (getLane s l) ((parentLaneOf l).map (getLane s)) u p2 idx
  have hparMap : (parentLaneOf l).map (getLane (shellApplyStep sliceMechanisms s l a).1) =
      (parentLaneOf l).map (getLane s) := by
    cases hpl0 : parentLaneOf l with
    | none => rfl
    | some par =>
      simp only [Option.map_some]
      rw [getLane_shellApply_ne sliceMechanisms s (hparNe par hpl0)]
  rw [hparMap]
  rcases getLane_shellApply_cases s l a with hsame | happ
  · rw [hsame]
  · rw [happ]
    unfold sliceReadPartGate
    rw [sliceCanRight_append_ne (getLane s l) a hng,
        sliceReadPartFiber_append_ne (getLane s l) a p2 hnp idx]

theorem slice_law_35 : Law_35 sliceSystem := by
  intro (s : WorldState) _ l pt u1 u2 idx h1 h2 hpar
  change sliceCanRight (getLane s l) u1 pt .see = true at h1
  change sliceCanRight (getLane s l) u2 pt .see = true at h2
  change sliceReadPartGate (getLane s l) ((parentLaneOf l).map (getLane s)) u1 pt idx =
         sliceReadPartGate (getLane s l) ((parentLaneOf l).map (getLane s)) u2 pt idx
  unfold sliceReadPartGate
  rw [h1, h2]
  simp only [Bool.not_true, Bool.false_eq_true, ite_false]
  cases hpl : parentLaneOf l with
  | none => rfl
  | some par =>
    simp only [Option.map_some]
    have hp : sliceCanRight (getLane s par) u1 pt .see = sliceCanRight (getLane s par) u2 pt .see :=
      hpar par hpl
    rw [hp]

theorem slice_law_36 : Law_36 sliceSystem := by
  intro (s : WorldState) hr l u p_sec p_pub a_sec idx idxId hne _ hpw
  rcases (isPurePartWrite_iff p_sec a_sec.raw.payload).mp hpw with ⟨e, k, rv, rep, hpl⟩
  have hng : actFiber a_sec.raw.payload ≠ some .govAuth := by simp [hpl, actFiber]
  have hnp : actFiber a_sec.raw.payload ≠ some (.part p_pub) := by simp [hpl, actFiber, hne]
  refine ⟨slice_law_34 s hr l a_sec p_sec p_pub u idx hne hpw, ?_, ?_⟩
  · change slicePartyCount (getLane (shellApplyStep sliceMechanisms s l a_sec).1 l) u p_pub =
           slicePartyCount (getLane s l) u p_pub
    rcases getLane_shellApply_cases s l a_sec with hsame | happ
    · rw [hsame]
    · rw [happ]; exact slicePartyCount_append_ne (getLane s l) a_sec p_pub hng hnp u
  · change sliceIndexIsStale (getLane (shellApplyStep sliceMechanisms s l a_sec).1 l) p_pub idxId =
           sliceIndexIsStale (getLane s l) p_pub idxId
    rcases getLane_shellApply_cases s l a_sec with hsame | happ
    · rw [hsame]
    · rw [happ]; exact sliceIndexIsStale_append_ne (getLane s l) a_sec p_pub hnp idxId

theorem slice_law_37 : Law_37 sliceSystem := by
  refine ⟨?_, ?_⟩
  · intro (s : WorldState) _ u l pt idx hsome
    change (sliceReadPartGate (getLane s l) ((parentLaneOf l).map (getLane s)) u pt idx).isSome = true at hsome
    change sliceCanRight (getLane s l) u pt .see = true
    unfold sliceReadPartGate at hsome
    cases hc : sliceCanRight (getLane s l) u pt .see with
    | true => rfl
    | false => rw [hc] at hsome; simp at hsome
  · intro (s : WorldState) _ u l par pt a_par idx hpl hnoSee hpw
    rcases (isPurePartWrite_iff pt a_par.raw.payload).mp hpw with ⟨e, k, rv, rep, hplA⟩
    have hng : actFiber a_par.raw.payload ≠ some .govAuth := by simp [hplA, actFiber]
    have hne : par ≠ l := by
      cases l with
      | zero => cases hpl
      | succ n => cases n with
        | zero => cases hpl
        | succ m => cases m with
          | zero => simp [sliceSystem, sliceShell, parentLaneOf] at hpl; subst hpl; decide
          | succ _ => cases hpl
    change parentLaneOf l = some par at hpl
    change sliceCanRight (getLane s par) u pt .see = false at hnoSee
    change sliceReadPartGate (getLane (shellApplyStep sliceMechanisms s par a_par).1 l)
             ((parentLaneOf l).map (getLane (shellApplyStep sliceMechanisms s par a_par).1)) u pt idx =
           sliceReadPartGate (getLane s l) ((parentLaneOf l).map (getLane s)) u pt idx
    rw [getLane_shellApply_ne sliceMechanisms s hne, hpl]
    have hnoSee' : sliceCanRight (getLane (shellApplyStep sliceMechanisms s par a_par).1 par) u pt .see = false := by
      rcases getLane_shellApply_cases s par a_par with hsame | happ
      · rw [hsame]; exact hnoSee
      · rw [happ, sliceCanRight_append_ne (getLane s par) a_par hng]; exact hnoSee
    unfold sliceReadPartGate
    simp only [Option.map_some, hnoSee, hnoSee', Bool.false_eq_true, ite_false]

private theorem hide_in_overlay_iff (child par : ObservableRead) (e : EntityId) (k : FactKey) :
    (e, k, .hide) ∈ (sliceOverlayRead child par).rows ↔ (e, k, .hide) ∈ child.rows := by
  unfold sliceOverlayRead
  simp only [List.mem_append, List.mem_filterMap]
  constructor
  · rintro (⟨⟨e', k', rv⟩, hmem, hres⟩ | ⟨⟨e', k', rv⟩, _, hres⟩)
    · cases rv with
      | hide =>
        simp only [Option.some.injEq, Prod.mk.injEq] at hres
        rcases hres with ⟨rfl, rfl, _⟩; exact hmem
      | value v => simp at hres
      | inherit =>
        dsimp only at hres
        cases hfr : findRow par.rows e' k' with
        | none => rw [hfr] at hres; cases hres
        | some rvp =>
          rw [hfr] at hres
          cases rvp with
          | value v => simp at hres
          | hide => cases hres
          | inherit => cases hres
    · split at hres
      · cases hres
      · cases rv with
        | value v => simp at hres
        | hide => cases hres
        | inherit => cases hres
  · intro hmem
    left
    exact ⟨(e, k, .hide), hmem, rfl⟩

theorem slice_law_38 : Law_38 sliceSystem := by
  intro (s : WorldState) _ u l par pt e k a_par v_par hpl hseeL hseePar hpPar ⟨rd, hrd, hhide⟩
  have hng : actFiber a_par.raw.payload ≠ some .govAuth := by simp [hpPar, actFiber]
  have hne : par ≠ l := by
    cases l with
    | zero => cases hpl
    | succ n => cases n with
      | zero => cases hpl
      | succ m => cases m with
        | zero => simp [sliceSystem, sliceShell, parentLaneOf] at hpl; subst hpl; decide
        | succ _ => cases hpl
  change parentLaneOf l = some par at hpl
  change sliceCanRight (getLane s l) u pt .see = true at hseeL
  change sliceCanRight (getLane s par) u pt .see = true at hseePar
  change sliceReadPartGate (getLane s l) ((parentLaneOf l).map (getLane s)) u pt none = some rd at hrd
  unfold sliceReadPartGate at hrd
  simp only [hseeL, Bool.not_true, Bool.false_eq_true, ite_false, hpl, Option.map_some, hseePar, ite_true] at hrd
  injection hrd with hrdEq; subst hrdEq
  have hhideChild : (e, k, .hide) ∈ (sliceReadPartFiber (getLane s l) pt none).rows :=
    (hide_in_overlay_iff _ _ e k).mp hhide
  have hseePar' : sliceCanRight (getLane (shellApplyStep sliceMechanisms s par a_par).1 par) u pt .see = true := by
    rcases getLane_shellApply_cases s par a_par with hsame | happ
    · rw [hsame]; exact hseePar
    · rw [happ, sliceCanRight_append_ne (getLane s par) a_par hng]; exact hseePar
  refine ⟨sliceOverlayRead (sliceReadPartFiber (getLane s l) pt none)
            (sliceReadPartFiber (getLane (shellApplyStep sliceMechanisms s par a_par).1 par) pt none),
          ?_, (hide_in_overlay_iff _ _ e k).mpr hhideChild⟩
  change sliceReadPartGate (getLane (shellApplyStep sliceMechanisms s par a_par).1 l)
           ((parentLaneOf l).map (getLane (shellApplyStep sliceMechanisms s par a_par).1)) u pt none = _
  rw [getLane_shellApply_ne sliceMechanisms s hne, hpl]
  unfold sliceReadPartGate
  simp only [hseeL, Bool.not_true, Bool.false_eq_true, ite_false, Option.map_some, hseePar', ite_true]

theorem slice_law_39 : Law_39 sliceSystem := by
  refine ⟨?_, ?_⟩
  · intro (s : WorldState) _ l a pt e k rv tid hp hnoSee
    change (shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a).isAccept = false
    unfold shellJudge
    cases sliceMechanisms.checkPre (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
    | refuse _ => rfl
    | accept =>
      rw [hp]; dsimp only; rw [sm_judgePart]
      unfold sliceJudgePart; dsimp only
      split; · rfl
      split; · rfl
      split; · rfl
      split; · rfl
      have hns : sliceCanRight (getLane s l) a.raw.sender pt .see = false := hnoSee
      simp [hns, Verdict.isAccept]
  · intro (s : WorldState) _ l a pt e k rv rep u hp hacc s' hsee
    dsimp only [s'] at hsee ⊢
    change sliceCanRight (getLane (shellApplyStep sliceMechanisms s l a).1 l) u pt .see = true at hsee
    have hls' : getLane (shellApplyStep sliceMechanisms s l a).1 l =
        { getLane s l with entries := (getLane s l).entries ++ [a] } := by
      rw [getLane_shellApply_same]
      unfold shellStepLocal; dsimp only
      have hj : shellJudge sliceMechanisms a.edition (getLane s l)
          (shellBasePolicyAt sliceMechanisms s a.basePt) a = .accept := hacc
      rw [hj]
    have hmemBased : (a.actId, a.raw.basedOn) ∈
        (sliceReadPartFiber (getLane (shellApplyStep sliceMechanisms s l a).1 l) pt none).basedOns := by
      rw [hls']
      unfold sliceReadPartFiber; dsimp only
      rw [readPartView_append_eq _ a pt (by simp [hp, actFiber])]
      unfold stepPartView; rw [hp]; simp
    change ∃ rd, sliceReadPartGate (getLane (shellApplyStep sliceMechanisms s l a).1 l)
        ((parentLaneOf l).map (getLane (shellApplyStep sliceMechanisms s l a).1)) u pt none = some rd ∧ _
    unfold sliceReadPartGate
    simp only [hsee, Bool.not_true, Bool.false_eq_true, ite_false]
    cases parentLaneOf l with
    | none => exact ⟨_, rfl, hmemBased⟩
    | some par =>
      simp only [Option.map_some]
      cases sliceCanRight (getLane (shellApplyStep sliceMechanisms s l a).1 par) u pt .see with
      | false => exact ⟨_, rfl, hmemBased⟩
      | true => exact ⟨_, rfl, hmemBased⟩

theorem slice_law_40 : Law_40 sliceSystem := by
  refine ⟨?_, ?_⟩
  · intro (s : WorldState) _ u l aid rcpt h
    dsimp only [sliceSystem, sliceShell] at h; rw [sm_readRefusedIn] at h; unfold sliceReadRefusedIn at h
    cases hfind : (getLog s l).find? (fun e => e.act.actId == aid && !e.verdict.isAccept) with
    | none => rw [hfind] at h; cases h
    | some e =>
      rw [hfind] at h; dsimp only at h
      split at h
      · rename_i hor
        injection h with hrc; subst hrc
        simp only [Bool.or_eq_true, beq_iff_eq] at hor
        exact hor
      · cases h
  · intro (s : WorldState) _ l p_sec p_pub a_sec a_u hne _ hpSec hpPub sAfterSec _
    dsimp only [sAfterSec]
    rcases (isPurePartWrite_iff p_sec a_sec.raw.payload).mp hpSec with ⟨e1, k1, rv1, rep1, hplSec⟩
    rcases (isPurePartWrite_iff p_pub a_u.raw.payload).mp hpPub with ⟨e2, k2, rv2, rep2, hplPub⟩
    have hng : actFiber a_sec.raw.payload ≠ some .govAuth := by simp [hplSec, actFiber]
    have hnp : actFiber a_sec.raw.payload ≠ some (.part p_pub) := by simp [hplSec, actFiber, hne]
    have hbp : shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l a_sec).1 a_u.basePt =
        shellBasePolicyAt sliceMechanisms s a_u.basePt :=
      shellBasePolicyAt_apply_eq s l a_sec (fun _ bp' => sliceReadBasePolicy_append_ne _ a_sec hng bp') a_u.basePt
    have hjEq : shellJudge sliceMechanisms a_u.edition
        (getLane (shellApplyStep sliceMechanisms s l a_sec).1 l)
        (shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l a_sec).1 a_u.basePt) a_u =
        shellJudge sliceMechanisms a_u.edition (getLane s l)
          (shellBasePolicyAt sliceMechanisms s a_u.basePt) a_u := by
      rw [hbp]
      rcases getLane_shellApply_cases s l a_sec with hsame | happ
      · rw [hsame]
      · rw [happ]
        unfold shellJudge
        have hpreEq : sliceMechanisms.checkPre { getLane s l with entries := (getLane s l).entries ++ [a_sec] }
            (shellBasePolicyAt sliceMechanisms s a_u.basePt).activeVerifiers a_u =
            sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a_u.basePt).activeVerifiers a_u := rfl
        rw [hpreEq]
        cases sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a_u.basePt).activeVerifiers a_u with
        | refuse _ => rfl
        | accept =>
          rw [hplPub]; dsimp only; rw [sm_judgePart]
          cases rep2 with
          | none => exact sliceJudgePart_append_ne (getLane s l) a_sec p_pub hng hnp a_u.edition _ a_u .plain
          | some tid => exact sliceJudgePart_append_ne (getLane s l) a_sec p_pub hng hnp a_u.edition _ a_u (.replaces e2 k2 tid)
    change (shellStepLocal sliceMechanisms a_u.edition
      (getLane (shellApplyStep sliceMechanisms s l a_sec).1 l)
      (shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l a_sec).1 a_u.basePt) a_u).2.2 =
      (shellStepLocal sliceMechanisms a_u.edition (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a_u.basePt) a_u).2.2
    unfold shellStepLocal; dsimp only; rw [hjEq]

/-! #### 6.10 Laws 42, 43, 44, 45, 46, 49, 50 (Reactions, Accounting, IFC, Blobs, Ceilings & Limits) -/

private theorem sliceMkReaction_some_spec {fullLog : List LaneLogEntry} {ls : AcceptedLog}
    {rid : ReactionId} {trigger rawE : StampedAct}
    (hm : sliceMkReaction fullLog ls rid trigger = some rawE) :
    let nextDepth := match trigger.cause with | none => 1 | some c => c.depth + 1
    nextDepth ≤ sliceCeilings.maxCauseDepth ∧
    rawE.cause = some { triggerActId := trigger.actId, reactionId := rid, depth := nextDepth } ∧
    ∃ dstPart prog lenderPerm,
      findReaction (readGovFiber ls) rid = some (dstPart, prog, lenderPerm) ∧
      (evalPerm (readGovFiber ls) lenderPerm).isSome = true ∧
      rawE.raw.usedPerm = some lenderPerm ∧
      ((∃ d, rawE.raw.payload = .callOutIntent (trigger.raw.payload.targetPart?.getD dstPart) d ∧
             (match trigger.raw.payload.targetPart? with
              | none => True
              | some pSrc => (sliceLaneReleases ls).any (fun rel => rel.srcPart == pSrc && rel.toNetwork) = true)) ∨
       (rawE.raw.payload = .writeFact dstPart 0 0 (.value (.nat 1)) none ∧
        (match trigger.raw.payload.targetPart? with
         | none => True
         | some pSrc =>
           (pSrc == dstPart ||
            (sliceLaneReleases ls).any (fun rel => rel.srcPart == pSrc && rel.dstPart == some dstPart)) = true))) := by
  unfold sliceMkReaction at hm
  by_cases h1 : (fullLog.any (fun e =>
      match e.act.cause with
      | some c => c.reactionId == rid && c.triggerActId == trigger.actId
      | none => false)) = true
  · simp only [h1, ite_true] at hm; cases hm
  · simp only [h1] at hm
    by_cases h2 : (match trigger.cause with | none => 1 | some c => c.depth + 1) > sliceCeilings.maxCauseDepth
    · simp only [h2, ite_true] at hm; cases hm
    · simp only [h2, ite_false] at hm
      cases hfr : findReaction (readGovFiber ls) rid with
      | none => rw [hfr] at hm; cases hm
      | some triple =>
        rcases triple with ⟨dstPart, prog, lenderPerm⟩
        rw [hfr] at hm; dsimp only at hm
        by_cases h3 : (!(evalPerm (readGovFiber ls) lenderPerm).isSome) = true
        · simp only [h3, ite_true] at hm; cases hm
        · simp only [h3] at hm
          have hactLP : (evalPerm (readGovFiber ls) lenderPerm).isSome = true := by
            cases hx : (evalPerm (readGovFiber ls) lenderPerm).isSome <;> simp_all
          let obs : ObservableRead := match trigger.raw.payload.targetPart? with
            | none => { rows := [], basedOns := [], indexStale := [] }
            | some pSrc => sliceReadPartFiber ls pSrc none
          let res := sliceRunVM trigger.edition .storedReaction prog sliceCeilings.maxActSteps sliceCeilings.maxActBytes obs
          change (if !res.ok then none else _) = some rawE at hm
          by_cases h4 : (!res.ok) = true
          · simp only [h4, ite_true] at hm; cases hm
          · simp only [h4, Bool.false_eq_true, ite_false] at hm
            cases hout : res.output with
            | cons v rest =>
              cases v with
              | digest d =>
                rw [hout] at hm; dsimp only at hm
                by_cases hnet : (!(match trigger.raw.payload.targetPart? with
                    | none => true
                    | some pSrc => (sliceLaneReleases ls).any (fun rel => rel.srcPart == pSrc && rel.toNetwork))) = true
                · simp only [hnet, ite_true] at hm; cases hm
                · simp only [hnet, Bool.false_eq_true, ite_false] at hm
                  injection hm with hraw; subst hraw
                  refine ⟨Nat.le_of_not_lt h2, rfl, dstPart, prog, lenderPerm, rfl, hactLP, rfl, Or.inl ⟨d, rfl, ?_⟩⟩
                  cases htp : trigger.raw.payload.targetPart? with
                  | none => trivial
                  | some pSrc =>
                    rw [htp] at hnet
                    cases hx : (sliceLaneReleases ls).any (fun rel => rel.srcPart == pSrc && rel.toNetwork) <;> simp_all
              | nat _ | str _ =>
                rw [hout] at hm; dsimp only at hm
                by_cases hifc : (!(match trigger.raw.payload.targetPart? with
                    | none => true
                    | some pSrc => pSrc == dstPart || (sliceLaneReleases ls).any (fun rel => rel.srcPart == pSrc && rel.dstPart == some dstPart))) = true
                · simp only [hifc, ite_true] at hm; cases hm
                · simp only [hifc, Bool.false_eq_true, ite_false] at hm
                  injection hm with hraw; subst hraw
                  refine ⟨Nat.le_of_not_lt h2, rfl, dstPart, prog, lenderPerm, rfl, hactLP, rfl, Or.inr ⟨rfl, ?_⟩⟩
                  cases htp : trigger.raw.payload.targetPart? with
                  | none => trivial
                  | some pSrc =>
                    rw [htp] at hifc
                    cases hx : (pSrc == dstPart || (sliceLaneReleases ls).any (fun rel => rel.srcPart == pSrc && rel.dstPart == some dstPart)) <;> simp_all
            | nil =>
              rw [hout] at hm; dsimp only at hm
              by_cases hifc : (!(match trigger.raw.payload.targetPart? with
                  | none => true
                  | some pSrc => pSrc == dstPart || (sliceLaneReleases ls).any (fun rel => rel.srcPart == pSrc && rel.dstPart == some dstPart))) = true
              · simp only [hifc, ite_true] at hm; cases hm
              · simp only [hifc, Bool.false_eq_true, ite_false] at hm
                injection hm with hraw; subst hraw
                refine ⟨Nat.le_of_not_lt h2, rfl, dstPart, prog, lenderPerm, rfl, hactLP, rfl, Or.inr ⟨rfl, ?_⟩⟩
                cases htp : trigger.raw.payload.targetPart? with
                | none => trivial
                | some pSrc =>
                  rw [htp] at hifc
                  cases hx : (pSrc == dstPart || (sliceLaneReleases ls).any (fun rel => rel.srcPart == pSrc && rel.dstPart == some dstPart)) <;> simp_all

theorem slice_law_42 : Law_42 sliceSystem := by
  refine ⟨?_, ?_, ?_⟩
  · -- (a) Cause stamp & replay dedup
    intro (s : WorldState) _ l rid trigger s1 emitted h
    dsimp only [sliceSystem, sliceShell] at h
    cases hm : sliceMkReaction (getLog s l) (getLane s l) rid trigger with
    | none => change (match sliceMkReaction _ _ _ _ with | none => _ | some _ => _) = _ at h; rw [hm] at h; cases h
    | some rawE =>
      change (match sliceMkReaction _ _ _ _ with | none => _ | some _ => _) = _ at h
      rw [hm] at h; dsimp only at h
      injection h with hs1 hem
      injection hem with hemEq
      subst hs1; subst hemEq
      rcases sliceMkReaction_some_spec hm with ⟨_, hcause, _⟩
      let em : StampedAct := { rawE with
        basePt := (getLog s baseLane).length
        raw := { rawE.raw with sender := .reaction rid } }
      have hemC : em.cause = some ({ triggerActId := trigger.actId, reactionId := rid, depth := match trigger.cause with | none => 1 | some c => c.depth + 1 } : CauseStamp) := hcause
      refine ⟨⟨_, hemC, rfl, rfl⟩, ?_⟩
      dsimp only [sliceSystem, sliceShell]
      have halready : (getLog (shellApplyStep sliceMechanisms s l em).1 l).any
          (fun e => match e.act.cause with
            | some c => c.reactionId == rid && c.triggerActId == trigger.actId
            | none => false) = true := by
        rw [getLog_shellApply_same, List.any_append]
        simp [hemC]
      change (match sliceMkReaction (getLog (shellApplyStep sliceMechanisms s l em).1 l)
          (getLane (shellApplyStep sliceMechanisms s l em).1 l) rid trigger with
        | none => ((shellApplyStep sliceMechanisms s l em).1, none)
        | some rawE => _).2 = none
      unfold sliceMkReaction
      simp [halready]
  · -- (b) Person's accepted acts carry no cause
    intro (s : WorldState) _ l a pid hsnd hacc
    change shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a = .accept at hacc
    unfold shellJudge at hacc
    cases hpre : sliceMechanisms.checkPre (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
    | refuse _ => rw [hpre] at hacc; cases hacc
    | accept =>
      change sliceCheckPre (getLane s l) _ a = .accept at hpre
      unfold sliceCheckPre at hpre
      split at hpre; · cases hpre
      split at hpre; · cases hpre
      rename_i hpc
      cases hc : a.cause with
      | none => rfl
      | some c => rw [hsnd, hc] at hpc; simp [Party.isPerson] at hpc
  · -- (c) Reaction borrowing falls when lender perm ends
    intro (s : WorldState) hr l rid trigger emitted pid h hused
    dsimp only [sliceSystem, sliceShell] at h
    cases hm : sliceMechanisms.mkReaction (getLog s l) (getLane s l) rid trigger with
    | none => rw [hm] at h; cases h
    | some rawE =>
      rw [hm] at h; dsimp only at h; injection h with hem; subst hem
      rcases sliceMkReaction_some_spec hm with ⟨_, _, dstPart, prog, lenderPerm, _, hactLP, husedRaw, _⟩
      change rawE.raw.usedPerm = some pid at hused
      rw [husedRaw] at hused
      injection hused with hpeq; subst hpeq
      cases hev : evalPerm (readGovFiber (getLane s l)) lenderPerm with
      | none => rw [hev] at hactLP; cases hactLP
      | some pr =>
        have hfg := evalPerm_findGrant hev
        have hprops := permLogInv_findGrant_props (reachable_permInv hr l) hfg
        have hlaneEq : permLaneOf lenderPerm = l := by rw [← hprops.2.1]; exact hprops.1
        dsimp only [sliceSystem, sliceShell]; rw [sm_permMeta]; unfold slicePermMeta
        rw [hlaneEq, hev]; rfl

theorem slice_law_43 : Law_43 sliceSystem := by
  intro (s : WorldState) _ l a p1 p2 who hne hpw
  rcases (isPurePartWrite_iff p1 a.raw.payload).mp hpw with ⟨e, k, rv, rep, hpl⟩
  have hng : actFiber a.raw.payload ≠ some .govAuth := by simp [hpl, actFiber]
  have hnp : actFiber a.raw.payload ≠ some (.part p2) := by simp [hpl, actFiber, hne]
  change slicePartyCount (getLane (shellApplyStep sliceMechanisms s l a).1 l) who p2 =
         slicePartyCount (getLane s l) who p2
  rcases getLane_shellApply_cases s l a with hsame | happ
  · rw [hsame]
  · rw [happ]; exact slicePartyCount_append_ne (getLane s l) a p2 hng hnp who

theorem slice_law_44 : Law_44 sliceSystem := by
  refine ⟨?_, ?_, ?_⟩
  · -- (1) Reaction depth ≤ maxCauseDepth
    intro (s : WorldState) _ l rid trigger emitted c h hc
    dsimp only [sliceSystem, sliceShell] at h; rw [sm_mkReaction] at h
    cases hm : sliceMkReaction (getLog s l) (getLane s l) rid trigger with
    | none => rw [hm] at h; cases h
    | some rawE =>
      rw [hm] at h; injection h with hem; subst hem
      rcases sliceMkReaction_some_spec hm with ⟨hdep, hcause, _⟩
      change rawE.cause = some c at hc
      rw [hcause] at hc; injection hc with hceq; subst hceq
      exact hdep
  · -- (2) Gate refuses cause depth > maxCauseDepth
    intro (s : WorldState) _ l a c hc hgt
    change c.depth > sliceCeilings.maxCauseDepth at hgt
    change (shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a).isAccept = false
    unfold shellJudge
    have hpre : (sliceCheckPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a).isAccept = false := by
      unfold sliceCheckPre
      split; · rfl
      split; · rfl
      rw [hc]; simp [hgt, Verdict.isAccept]
    cases h : sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
    | refuse _ => rfl
    | accept =>
      have h' : sliceCheckPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a = .accept := h
      rw [h'] at hpre; cases hpre
  · -- (3) Cross-part partyCount NI
    intro (s : WorldState) hr l p_a p_b a_other a_me _ hne hpA _
    exact slice_law_43 s hr l a_other p_a p_b a_me.raw.sender hne hpA

theorem slice_law_45 : Law_45 sliceSystem := by
  refine ⟨?_, ?_⟩
  · intro (s : WorldState) hr l rid trigger emitted h
    dsimp only [sliceSystem, sliceShell] at h; rw [sm_mkReaction] at h
    cases hm : sliceMkReaction (getLog s l) (getLane s l) rid trigger with
    | none => rw [hm] at h; cases h
    | some rawE =>
      rw [hm] at h; injection h with hem; subst hem
      rcases sliceMkReaction_some_spec hm with ⟨_, _, dstPart, prog, lenderPerm, _, _, _, hbranch⟩
      have liftRel : ∀ rel, rel ∈ sliceLaneReleases (getLane s l) →
          rel ∈ sliceSystem.activeReleases s ∧
          sliceSystem.canSee s (.person rel.grantor) l rel.srcPart = true ∧
          sliceSystem.hasPerm s rel.fromPerm = true := by
        intro rel hmemRel
        have hgetL : nmGet s.lanes l = some (getLane s l) := by
          cases hg : nmGet s.lanes l with
          | none =>
            have he : getLane s l = initLane l s.genesis := by simp [getLane, hg]
            rw [he] at hmemRel
            simp [sliceLaneReleases, readGovFiber, initGovView, initLane, slice] at hmemRel
          | some ls => simp [getLane, hg]
        have hmemActive : rel ∈ sliceSystem.activeReleases s :=
          natMap_fold_append_mem sliceLaneReleases s.lanes hgetL hmemRel []
        unfold sliceLaneReleases at hmemRel
        have hok := (List.mem_filter.mp hmemRel).2
        simp only [Bool.and_eq_true] at hok
        cases hev : evalPerm (readGovFiber (getLane s l)) rel.fromPerm with
        | none => rw [hev] at hok; cases hok.1
        | some pr =>
          have hfg := evalPerm_findGrant hev
          have hprops := permLogInv_findGrant_props (reachable_permInv hr l) hfg
          have hlaneEq : permLaneOf rel.fromPerm = l := by rw [← hprops.2.1]; exact hprops.1
          refine ⟨hmemActive, hok.2, ?_⟩
          dsimp only [sliceSystem, sliceShell]; rw [sm_permMeta]; unfold slicePermMeta
          rw [hlaneEq, hev]; rfl
      cases htp : trigger.raw.payload.targetPart? with
      | none => trivial
      | some pSrc =>
        rcases hbranch with ⟨d, hpl, hnet⟩ | ⟨hpl, hifc⟩
        · change match some pSrc, rawE.raw.payload with | _, _ => _
          rw [hpl]
          rw [htp] at hnet
          rcases List.any_eq_true.mp hnet with ⟨rel, hmemRel, hmatch⟩
          simp only [Bool.and_eq_true, beq_iff_eq] at hmatch
          rcases liftRel rel hmemRel with ⟨hAct, hSee, hPerm⟩
          exact ⟨rel, hAct, hmatch.1, hmatch.2, by rw [← hmatch.1]; exact hSee, hPerm⟩
        · change match some pSrc, rawE.raw.payload with | _, _ => _
          rw [hpl]; dsimp only [ActPayload.targetPart?]
          rw [htp] at hifc
          simp only [Bool.or_eq_true, beq_iff_eq] at hifc
          rcases hifc with heq | hany
          · exact Or.inl heq.symm
          · right
            rcases List.any_eq_true.mp hany with ⟨rel, hmemRel, hmatch⟩
            simp only [Bool.and_eq_true, beq_iff_eq] at hmatch
            rcases liftRel rel hmemRel with ⟨hAct, hSee, hPerm⟩
            exact ⟨rel, hAct, hmatch.1, hmatch.2, by rw [← hmatch.1]; exact hSee, hPerm⟩
  · -- (2) Granting a release never alters a person's direct write verdict
    intro (s : WorldState) _ l a aRel pid pt e k rv rel _ hpW hpRel
    have hvf : ∀ (ls : AcceptedLog),
        readGovFiber { ls with entries := ls.entries ++ [aRel] } =
          { readGovFiber ls with releases := (readGovFiber ls).releases ++ [rel] } := by
      intro ls
      rw [readGovFiber_append_eq ls aRel (by simp [hpRel, actFiber])]
      unfold stepGovView; rw [hpRel]
    change shellJudge sliceMechanisms a.edition
      (getLane (shellApplyStep sliceMechanisms s l aRel).1 l)
      (shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l aRel).1 a.basePt) a =
      shellJudge sliceMechanisms a.edition (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt) a
    have hbp : shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms s l aRel).1 a.basePt =
        shellBasePolicyAt sliceMechanisms s a.basePt :=
      shellBasePolicyAt_apply_eq s l aRel (fun _ bp' => by unfold sliceReadBasePolicy; rw [hvf]) a.basePt
    rw [hbp]
    rcases getLane_shellApply_cases s l aRel with hsame | happ
    · rw [hsame]
    · rw [happ]
      have hvfL := hvf (getLane s l)
      have hcrEq : ∀ u pt' r, sliceCanRight { getLane s l with entries := (getLane s l).entries ++ [aRel] } u pt' r =
          sliceCanRight (getLane s l) u pt' r := by
        intro u pt' r
        unfold sliceCanRight evalPerm; rw [hvfL]
      have hrlEq : ∀ x, rootLenderOf (readGovFiber { getLane s l with entries := (getLane s l).entries ++ [aRel] }) x =
          rootLenderOf (readGovFiber (getLane s l)) x := by
        intro x; unfold rootLenderOf; rw [hvfL]
      have hpv : readPartView { getLane s l with entries := (getLane s l).entries ++ [aRel] } pt none =
          readPartView (getLane s l) pt none :=
        readPartView_append_ne (getLane s l) aRel pt (by simp [hpRel, actFiber]) none
      unfold shellJudge
      have hpreEq : sliceMechanisms.checkPre { getLane s l with entries := (getLane s l).entries ++ [aRel] }
          (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a =
          sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a := rfl
      rw [hpreEq]
      cases sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
      | refuse _ => rfl
      | accept =>
        rw [hpW]; dsimp only; rw [sm_judgePart]
        have hpc : slicePartyCount { getLane s l with entries := (getLane s l).entries ++ [aRel] }
            (rootLenderOf (readGovFiber (getLane s l)) a) pt =
            slicePartyCount (getLane s l) (rootLenderOf (readGovFiber (getLane s l)) a) pt := by
          unfold slicePartyCount rootLenderOf; dsimp only; rw [hvfL, hpv]
        unfold sliceJudgePart
        dsimp only
        rw [hcrEq, hrlEq, hpc, hpv, hcrEq, hvfL]

theorem slice_law_46 : Law_46 sliceSystem := by
  refine ⟨fun _ _ _ _ _ => rfl, ?_⟩
  intro (s : WorldState) _ u l pt d hsome
  change (sliceGateBlobRead (getLane s l) u pt (blobGet s.blobs l pt d)).isSome = true at hsome
  change sliceCanRight (getLane s l) u pt .see = true
  unfold sliceGateBlobRead at hsome
  cases hc : sliceCanRight (getLane s l) u pt .see with
  | true => rfl
  | false => rw [hc] at hsome; simp at hsome

theorem slice_law_49 : Law_49 sliceSystem := by
  intro (s : WorldState) _ l a hor
  change a.raw.actSteps > sliceCeilings.maxActSteps ∨ a.raw.actBytes > sliceCeilings.maxActBytes at hor
  change (shellJudge sliceMechanisms a.edition (getLane s l)
    (shellBasePolicyAt sliceMechanisms s a.basePt) a).isAccept = false
  unfold shellJudge
  have hpre : (sliceCheckPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a).isAccept = false := by
    unfold sliceCheckPre
    rcases hor with hs | hb
    · simp [hs, Verdict.isAccept]
    · simp [hb, Verdict.isAccept]
  cases h : sliceMechanisms.checkPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
  | refuse _ => rfl
  | accept =>
    have h' : sliceCheckPre (getLane s l) (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a = .accept := h
    rw [h'] at hpre; cases hpre

theorem slice_law_50 : Law_50 sliceSystem := by
  refine ⟨?_, ?_⟩
  · intro (s : WorldState) _ l a lim voices hp hacc
    change shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a = .accept at hacc
    unfold shellJudge at hacc
    cases hpre : sliceMechanisms.checkPre (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
    | refuse _ => rw [hpre] at hacc; cases hacc
    | accept =>
      rw [hpre, hp] at hacc; dsimp only at hacc; rw [sm_judgeLimits] at hacc
      unfold sliceJudgeLimits at hacc; dsimp only at hacc
      split at hacc
      · rename_i hc
        simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
        exact ⟨hc.1, limitsLeB_sound lim _ hc.2⟩
      · cases hacc
  · intro (s : WorldState) hr l
    exact reachable_limInv hr l

/-! #### 6.11 Closed 51-Law Proof Bundle (`All51Laws sliceSystem`) -/

theorem sliceLaws : All51Laws sliceSystem where
  law_1  := level3_law_1 sliceMechanisms
  law_2  := level3_law_2 sliceMechanisms
  law_3  := level3_law_3 sliceMechanisms
  law_4  := level3_law_4 sliceMechanisms
  law_5  := level3_law_5 sliceMechanisms
  law_6  := level3_law_6 sliceMechanisms
  law_7  := slice_law_7
  law_8  := level3_law_8 sliceMechanisms
  law_9  := slice_law_9
  law_10 := slice_law_10
  law_11 := slice_law_11
  law_12 := slice_law_12
  law_13 := slice_law_13
  law_14 := slice_law_14
  law_15 := slice_law_15
  law_16 := slice_law_16
  law_17 := slice_law_17
  law_18 := slice_law_18
  law_19 := slice_law_19
  law_20 := slice_law_20
  law_21 := slice_law_21
  law_22 := slice_law_22
  law_23 := slice_law_23
  law_24 := slice_law_24
  law_25 := slice_law_25
  law_26 := slice_law_26
  law_27 := slice_law_27
  law_28 := slice_law_28
  law_29 := slice_law_29
  law_30 := slice_law_30
  law_31 := level3_law_31 sliceMechanisms
  law_32 := slice_law_32
  law_33 := slice_law_33
  law_34 := slice_law_34
  law_35 := slice_law_35
  law_36 := slice_law_36
  law_37 := slice_law_37
  law_38 := slice_law_38
  law_39 := slice_law_39
  law_40 := slice_law_40
  law_41 := level3_law_41 sliceMechanisms
  law_42 := slice_law_42
  law_43 := slice_law_43
  law_44 := slice_law_44
  law_45 := slice_law_45
  law_46 := slice_law_46
  law_47 := level3_law_47 sliceMechanisms
  law_48 := level3_law_48 sliceMechanisms
  law_49 := slice_law_49
  law_50 := slice_law_50
  law_51 := level3_law_51 sliceMechanisms

/-! ===========================================================================
    SECTION 7 — POSITIVE REALIZABILITY BENCHMARK SUITE (`W+1`..`W+20`)
    =========================================================================== -/

private def mkAct (aid t ed bp : Nat) (sender : Party) (pl : ActPayload)
    (usedPerm : Option PermId := none) (basedOn : Option ActId := none)
    (auth : Option AuthOutcome := none) : StampedAct :=
  { actId := aid, time := t, edition := ed, basePt := bp, cause := none,
    raw := { sender := sender, auth := auth, usedPerm := usedPerm, payload := pl,
             basedOn := basedOn, versionParts := [], actSteps := 1, actBytes := 1, sig := none } }

private def mkSig (k : KeyId) : Sig := { key := k, payloadHash := 0 }

private theorem totalWeight_ge_length : ∀ (xs : List (PersonId × Nat)),
    (∀ x ∈ xs, x.2 ≥ 1) → totalWeight xs ≥ xs.length := by
  have hacc : ∀ (xs : List (PersonId × Nat)) (acc : Nat),
      (∀ x ∈ xs, x.2 ≥ 1) →
      xs.foldl (fun acc (_, w) => acc + w) acc ≥ acc + xs.length := by
    intro xs
    induction xs with
    | nil => intro acc _; simp
    | cons x xs ih =>
      intro acc hpos
      rcases x with ⟨pid, w⟩
      have hx : w ≥ 1 := hpos (pid, w) (List.mem_cons_self ..)
      have hrest : ∀ y ∈ xs, y.2 ≥ 1 := fun y hy => hpos y (List.mem_cons_of_mem _ hy)
      have h1 := ih (acc + w) hrest
      change xs.foldl (fun acc (_, w) => acc + w) (acc + w) ≥ acc + (xs.length + 1)
      omega
  intro xs hpos
  have h1 := hacc xs 0 hpos
  change xs.foldl (fun acc (_, w) => acc + w) 0 ≥ xs.length
  omega

private theorem applyStep_eq_of_accept {s : WorldState} {l : LaneId} {a : StampedAct}
    (hv : (sliceSystem.applyLaneStep s l a).2.1 = .accept) :
    sliceSystem.applyLaneStep s l a =
      ((sliceSystem.applyLaneStep s l a).1, .accept, (sliceSystem.applyLaneStep s l a).2.2) := by
  cases h : sliceSystem.applyLaneStep s l a with
  | mk fst snd =>
    cases snd with
    | mk v rc =>
      simp only [h] at hv ⊢
      subst hv; rfl

/-- W+1: Genesis (n=1) → n=2 → n=3 strictly unequal weighted owners [(0,4),(1,3),(2,2)], T=5. -/
theorem slice_w1 : Witness_GenesisTo3Weighted sliceSystem := by
  let s1 := sliceSystem.deploy 0 0
  let a1 := mkAct 1 1 0 0 (.person 0) (.signInRecord 1 0)
  let s1a := (sliceSystem.applyLaneStep s1 baseLane a1).1
  let a2 := mkAct 2 2 0 1 (.person 0) (.registerKey 1 0)
  let s1b := (sliceSystem.applyLaneStep s1a baseLane a2).1
  let a3 := mkAct 3 3 0 2 (.person 0) (.govAct (.compound [(0, 2), (1, 2)] 3 false) [(0, some (mkSig 0))])
  let s2 := (sliceSystem.applyLaneStep s1b baseLane a3).1
  let a4 := mkAct 4 4 0 3 (.person 0) (.signInRecord 2 0)
  let s2a := (sliceSystem.applyLaneStep s2 baseLane a4).1
  let a5 := mkAct 5 5 0 4 (.person 0) (.registerKey 2 0)
  let s2b := (sliceSystem.applyLaneStep s2a baseLane a5).1
  let a6 := mkAct 6 6 0 5 (.person 0)
    (.govAct (.compound [(0, 4), (1, 3), (2, 2)] 5 false) [(0, some (mkSig 0)), (1, some (mkSig 0))])
  let s3 := (sliceSystem.applyLaneStep s2b baseLane a6).1
  have hr1 : Reachable sliceSystem s1 := .deploy 0 0
  have hr2 : Reachable sliceSystem s2 :=
    ((hr1.laneStep baseLane a1 (by decide)).laneStep baseLane a2 (by decide)).laneStep baseLane a3 (by decide)
  have hr3 : Reachable sliceSystem s3 :=
    ((hr2.laneStep baseLane a4 (by decide)).laneStep baseLane a5 (by decide)).laneStep baseLane a6 (by decide)
  refine ⟨0, 1, 2, 0, by decide, by decide, by decide, s1, s2, s3, rfl, hr2, hr3,
          by decide, by decide, by decide, by decide, ?_, ?_, ?_⟩
  · exact validGovB_sound true _ (by decide)
  · exact validGovB_sound true _ (by decide)
  · exact validGovB_sound true _ (by decide)

/-- W+2: Multi-key one-voice witness on baseLane. -/
theorem slice_w2 : Witness_MultiKeyOneVoice sliceSystem := by
  let s0 := sliceSystem.deploy 0 0
  let a1 := mkAct 1 1 0 0 (.person 0) (.registerKey 0 1)
  let s1 := (sliceSystem.applyLaneStep s0 baseLane a1).1
  let a2 := mkAct 2 2 0 1 (.person 0) (.signInRecord 1 0)
  let s2 := (sliceSystem.applyLaneStep s1 baseLane a2).1
  let a3 := mkAct 3 3 0 2 (.person 0) (.registerKey 1 0)
  let s3 := (sliceSystem.applyLaneStep s2 baseLane a3).1
  let a4 := mkAct 4 4 0 3 (.person 0) (.govAct (.compound [(0, 2), (1, 2)] 3 false) [(0, some (mkSig 0))])
  let s4 := (sliceSystem.applyLaneStep s3 baseLane a4).1
  have hr4 : Reachable sliceSystem s4 :=
    ((((Reachable.deploy 0 0).laneStep baseLane a1 (by decide)).laneStep baseLane a2 (by decide)).laneStep baseLane a3 (by decide)).laneStep baseLane a4 (by decide)
  exact ⟨s4, 0, 0, 1, hr4, by decide, by decide, by decide, by decide, by decide, by decide⟩

/-- W+3: Opt-in silence timer recovery with mature challenge on lane 1. -/
theorem slice_w3 : Witness_SilenceRecovery sliceSystem := by
  let sInit := sliceSystem.deploy 0 0
  let aSign := mkAct 1 1 0 0 (.person 0) (.signInRecord 1 0)
  let sA := (sliceSystem.applyLaneStep sInit 1 aSign).1
  let aComp := mkAct 2 2 0 0 (.person 0) (.govAct (.compound [(0, 2), (1, 2)] 3 false) [(0, none)])
  let s0 := (sliceSystem.applyLaneStep sA 1 aComp).1
  let cfg : SilenceCfg := { enabled := true, timeout := 10 }
  let aSet := mkAct 3 3 0 0 (.person 0) (.govAct (.setSilence cfg) [(0, none), (1, none)])
  let sOn := (sliceSystem.applyLaneStep s0 1 aSet).1
  let aChal := mkAct 4 10 0 0 (.person 0) (.govAct (.challengeSilent 1) [])
  let sChal := (sliceSystem.applyLaneStep sOn 1 aChal).1
  let aRem := mkAct 5 25 0 0 (.person 0) (.govAct (.removeSilent 1 1) [])
  let sAfter := (sliceSystem.applyLaneStep sChal 1 aRem).1
  have hr0 : Reachable sliceSystem s0 :=
    ((Reachable.deploy 0 0).laneStep 1 aSign (by decide)).laneStep 1 aComp (by decide)
  have hrOn : Reachable sliceSystem sOn := hr0.laneStep 1 aSet (by decide)
  have hrChal : Reachable sliceSystem sChal := hrOn.laneStep 1 aChal (by decide)
  refine ⟨s0, sOn, sChal, sAfter, 1, 1, aSet, aChal, aRem, cfg, [(0, none), (1, none)], [], 1, [],
          hr0, hrOn, hrChal, by decide, rfl, rfl, applyStep_eq_of_accept (by decide),
          by decide, by decide, rfl, applyStep_eq_of_accept (by decide), by decide, rfl,
          applyStep_eq_of_accept (by decide), by decide, validGovB_sound false _ (by decide)⟩

/-- W+4: Delegation split — `give` survives giver revocation while `borrow` cascades. -/
theorem slice_w4 : Witness_GiveSurvivesBorrowCascades sliceSystem := by
  let s0 := sliceSystem.deploy 0 0
  let spGiver : GrantSpec :=
    { permId := 256, kind := .give, fromPerm := none, giver := .person 0,
      holder := .person 1, part := 0, rights := [.see, .write] }
  let a1 := mkAct 1 1 0 0 (.person 0) (.grantPerm spGiver)
  let s1 := (sliceSystem.applyLaneStep s0 1 a1).1
  let spGive : GrantSpec :=
    { permId := 257, kind := .give, fromPerm := some 256, giver := .person 1,
      holder := .person 2, part := 0, rights := [.see] }
  let a2 := mkAct 2 2 0 0 (.person 1) (.grantPerm spGive)
  let s2 := (sliceSystem.applyLaneStep s1 1 a2).1
  let spBorrow : GrantSpec :=
    { permId := 258, kind := .borrow, fromPerm := some 256, giver := .person 1,
      holder := .agent 1, part := 0, rights := [.see] }
  let a3 := mkAct 3 3 0 0 (.person 1) (.grantPerm spBorrow)
  let s3 := (sliceSystem.applyLaneStep s2 1 a3).1
  let aRev := mkAct 4 4 0 0 (.person 0) (.revokePerm 256)
  have hr3 : Reachable sliceSystem s3 :=
    (((Reachable.deploy 0 0).laneStep 1 a1 (by decide)).laneStep 1 a2 (by decide)).laneStep 1 a3 (by decide)
  exact ⟨s3, 1, aRev, 256, 257, 258, 2, hr3, by decide, by decide, by decide,
         by decide, by decide, by decide, by decide, by decide, by decide, by decide,
         rfl, by decide, by decide, by decide, by decide⟩

private theorem slice_canSee_eq (s : WorldState) (u : Party) (l : LaneId) (pt : PartId) :
    sliceSystem.canSee s u l pt = sliceCanRight (getLane s l) u pt .see := rfl

private theorem slice_hasPerm_eq (s : WorldState) (pid : PermId) :
    sliceSystem.hasPerm s pid = (slicePermMeta (getLane s (permLaneOf pid)) pid).isSome := rfl

private theorem slice_activeReleases_eq (s : WorldState) :
    sliceSystem.activeReleases s = nmFold (fun acc ls => acc ++ sliceLaneReleases ls) s.lanes [] := rfl

private theorem slice_readPart_eq (s : WorldState) (u : Party) (l : LaneId) (pt : PartId) (idx : Option Nat) :
    sliceSystem.readPart s u l pt idx =
      sliceReadPartGate (getLane s l) ((parentLaneOf l).map (getLane s)) u pt idx := rfl

private theorem slice_stepReaction_eq (s : WorldState) (l : LaneId) (rid : ReactionId) (tr : StampedAct) :
    sliceSystem.stepReaction s l rid tr =
      match sliceMkReaction (getLog s l) (getLane s l) rid tr with
      | none => (s, none)
      | some rawE =>
        let em := { rawE with
          basePt := (getLog s baseLane).length
          raw := { rawE.raw with sender := .reaction rid } }
        ((shellApplyStep sliceMechanisms s l em).1, some em) := rfl

/-- W+5: Three-state row & read-time layer hop from lane 1 (parent) to lane 2 (child). -/
theorem slice_w5 : Witness_ThreeStateLayerHop sliceSystem := by
  let s0 : WorldState := sliceSystem.deploy 0 0
  let a1 := mkAct 1 1 0 0 (.person 0) (.writeFact 0 1 1 (.value (.nat 42)) none)
  let s1 : WorldState := (shellApplyStep sliceMechanisms s0 1 a1).1
  let a2 := mkAct 2 2 0 0 (.person 0) (.writeFact 0 2 1 (.value (.nat 99)) none)
  let s2 : WorldState := (shellApplyStep sliceMechanisms s1 1 a2).1
  let a3 := mkAct 3 3 0 0 (.person 0) (.writeFact 0 1 1 .inherit none)
  let s3 : WorldState := (shellApplyStep sliceMechanisms s2 2 a3).1
  let a4 := mkAct 4 4 0 0 (.person 0) (.writeFact 0 2 1 .hide none)
  let s4 : WorldState := (shellApplyStep sliceMechanisms s3 2 a4).1
  have hr4 : Reachable sliceSystem s4 :=
    ((((Reachable.deploy 0 0).laneStep 1 a1 (by decide)).laneStep 1 a2 (by decide)).laneStep 2 a3 (by decide)).laneStep 2 a4 (by decide)
  have hl1_1 : getLane s1 1 = { lane := 1, genesis := (0, 0), entries := [a1] } := by
    dsimp only [s1]; rw [getLane_shellApply_same]; unfold shellStepLocal
    have hv : shellJudge sliceMechanisms a1.edition (getLane s0 1) (shellBasePolicyAt sliceMechanisms s0 a1.basePt) a1 = .accept := by decide
    rw [hv]; rfl
  have hl2_1 : getLane s2 1 = { lane := 1, genesis := (0, 0), entries := [a1, a2] } := by
    dsimp only [s2]; rw [getLane_shellApply_same]; unfold shellStepLocal
    have hv : shellJudge sliceMechanisms a2.edition (getLane s1 1) (shellBasePolicyAt sliceMechanisms s1 a2.basePt) a2 = .accept := by
      rw [hl1_1]; decide
    rw [hv, hl1_1]; rfl
  have hl2_2 : getLane s2 2 = { lane := 2, genesis := (0, 0), entries := [] } := by
    dsimp only [s2, s1]
    rw [getLane_shellApply_ne (hne := by decide), getLane_shellApply_ne (hne := by decide)]; rfl
  have hl3_2 : getLane s3 2 = { lane := 2, genesis := (0, 0), entries := [a3] } := by
    dsimp only [s3]; rw [getLane_shellApply_same]; unfold shellStepLocal
    have hv : shellJudge sliceMechanisms a3.edition (getLane s2 2) (shellBasePolicyAt sliceMechanisms s2 a3.basePt) a3 = .accept := by
      rw [hl2_2]; decide
    rw [hv, hl2_2]; rfl
  have hl4_2 : getLane s4 2 = { lane := 2, genesis := (0, 0), entries := [a3, a4] } := by
    dsimp only [s4]; rw [getLane_shellApply_same]; unfold shellStepLocal
    have hv : shellJudge sliceMechanisms a4.edition (getLane s3 2) (shellBasePolicyAt sliceMechanisms s3 a4.basePt) a4 = .accept := by
      rw [hl3_2]; decide
    rw [hv, hl3_2]; rfl
  have hl4_1 : getLane s4 1 = { lane := 1, genesis := (0, 0), entries := [a1, a2] } := by
    dsimp only [s4, s3]
    rw [getLane_shellApply_ne (hne := by decide), getLane_shellApply_ne (hne := by decide)]; exact hl2_1
  let rd : ObservableRead :=
    { rows := [(1, 1, .value (.nat 42)), (2, 1, .hide)],
      basedOns := [(3, none), (4, none)],
      indexStale := [] }
  have hsee2 : sliceSystem.canSee s4 (.person 0) 2 0 = true := by
    rw [slice_canSee_eq, hl4_2]; decide
  have hsee1 : sliceSystem.canSee s4 (.person 0) 1 0 = true := by
    rw [slice_canSee_eq, hl4_1]; decide
  have hrd : sliceSystem.readPart s4 (.person 0) 2 0 none = some rd := by
    rw [slice_readPart_eq, hl4_2]; simp only [parentLaneOf, Option.map_some]; rw [hl4_1]; decide
  refine ⟨s4, 2, 1, 0, .person 0, 1, 2, 1, .nat 42, rd,
          hr4, rfl, hsee2, hsee1, hrd, ?_, ?_⟩
  · exact List.mem_cons_self ..
  · exact List.mem_cons_of_mem _ (List.mem_cons_self ..)

/-- W+6: Optional `:replaces` — fresh accepted, stale refused, plain writes both accepted. -/
theorem slice_w6 : Witness_ReplacesOkAndStale sliceSystem := by
  let s0 := sliceSystem.deploy 0 0
  let aInit := mkAct 1 1 0 0 (.person 0) (.writeFact 0 1 1 (.value (.nat 0)) none)
  let s := (sliceSystem.applyLaneStep s0 1 aInit).1
  let aFresh := mkAct 2 2 0 0 (.person 0) (.writeFact 0 1 1 (.value (.nat 1)) (some 1))
  let aStale := mkAct 3 3 0 0 (.person 0) (.writeFact 0 1 1 (.value (.nat 2)) (some 1))
  let aPlain1 := mkAct 4 4 0 0 (.person 0) (.writeFact 0 1 1 (.value (.nat 2)) none)
  let aPlain2 := mkAct 5 5 0 0 (.person 0) (.writeFact 0 1 1 (.value (.nat 3)) none)
  have hrs : Reachable sliceSystem s := (Reachable.deploy 0 0).laneStep 1 aInit (by decide)
  exact ⟨s, 1, 0, 1, 1, .nat 1, .nat 2, .nat 3, aFresh, aStale, aPlain1, aPlain2, 1,
         hrs, rfl, by decide, rfl, by decide, rfl, rfl, by decide, by decide⟩

/-- W+7: Stored lane rule refuses ordinary write while fixed-path/recovery bypasses it. -/
theorem slice_w7 : Witness_StoredRuleRefuse sliceSystem := by
  let s0 := sliceSystem.deploy 0 0
  let aInst := mkAct 1 1 0 0 (.person 0) (.installCode .laneRule 1 0 [.add] none)
  let s := (sliceSystem.applyLaneStep s0 1 aInst).1
  let aWrite := mkAct 2 2 0 0 (.person 0) (.writeFact 0 1 1 (.value (.nat 7)) none)
  let aRec := mkAct 3 3 0 0 (.person 0) .heartbeat
  have hrs : Reachable sliceSystem s := (Reachable.deploy 0 0).laneStep 1 aInst (by decide)
  exact ⟨s, 1, aWrite, aRec, 0, hrs, by decide, by decide, by decide, by decide, by decide⟩

/-- W+8: Failing index fold isolates staleness to `idx1` while `idx2` stays fresh. -/
theorem slice_w8 : Witness_StaleIndexIsolation sliceSystem := by
  let s0 := sliceSystem.deploy 0 0
  let aIdx1 := mkAct 1 1 0 0 (.person 0) (.installCode .indexFold 1 0 [.add] none)
  let s1 := (sliceSystem.applyLaneStep s0 1 aIdx1).1
  let aIdx2 := mkAct 2 2 0 0 (.person 0) (.installCode .indexFold 2 0 [.halt] none)
  let s2 := (sliceSystem.applyLaneStep s1 1 aIdx2).1
  let aWrite := mkAct 3 3 0 0 (.person 0) (.writeFact 0 1 1 (.value (.nat 5)) none)
  have hr2 : Reachable sliceSystem s2 :=
    ((Reachable.deploy 0 0).laneStep 1 aIdx1 (by decide)).laneStep 1 aIdx2 (by decide)
  exact ⟨s2, 1, 0, 1, 2, aWrite, hr2, by decide, by decide, by decide, by decide,
         by decide, by decide, by decide⟩

/-- W+9: Core stored reaction cause-stamping, replay dedup, and authorized IFC release. -/
theorem slice_w9 : Witness_ReactionDedupAndIFCRelease sliceSystem := by
  let s0 : WorldState := sliceSystem.deploy 0 0
  let sp : GrantSpec :=
    { permId := 256, kind := .give, fromPerm := none, giver := .person 0,
      holder := .person 0, part := 0, rights := [.see, .write] }
  let a1 := mkAct 1 1 0 0 (.person 0) (.grantPerm sp)
  let s1 : WorldState := (shellApplyStep sliceMechanisms s0 1 a1).1
  let a2 := mkAct 2 2 0 0 (.person 0) (.installCode .storedReaction 1 1 [.halt] (some 256))
  let s2 : WorldState := (shellApplyStep sliceMechanisms s1 1 a2).1
  let rel : ReleaseSpec :=
    { releaseId := 1, srcPart := 0, dstPart := some 1, toNetwork := false, grantor := 0, fromPerm := 256 }
  let a3 := mkAct 3 3 0 0 (.person 0) (.grantRelease rel)
  let s : WorldState := (shellApplyStep sliceMechanisms s2 1 a3).1
  let trigger := mkAct 10 10 0 0 (.person 0) (.writeFact 0 1 1 (.value (.nat 9)) none)
  let c : CauseStamp := { triggerActId := 10, reactionId := 1, depth := 1 }
  let emitted : StampedAct :=
    { actId := 11, time := 10, edition := 0, basePt := 0, cause := some c,
      raw := { sender := .reaction 1, auth := none, usedPerm := some 256,
               payload := .writeFact 1 0 0 (.value (.nat 1)) none,
               basedOn := some 10, versionParts := [1], actSteps := 1, actBytes := 1, sig := none } }
  have hrs : Reachable sliceSystem s :=
    (((Reachable.deploy 0 0).laneStep 1 a1 (by decide)).laneStep 1 a2 (by decide)).laneStep 1 a3 (by decide)
  have hl1 : getLane s1 1 = { lane := 1, genesis := (0, 0), entries := [a1] } := by
    dsimp only [s1]; rw [getLane_shellApply_same]; unfold shellStepLocal
    have hv : shellJudge sliceMechanisms a1.edition (getLane s0 1) (shellBasePolicyAt sliceMechanisms s0 a1.basePt) a1 = .accept := by decide
    rw [hv]; rfl
  have hl2 : getLane s2 1 = { lane := 1, genesis := (0, 0), entries := [a1, a2] } := by
    dsimp only [s2]; rw [getLane_shellApply_same]; unfold shellStepLocal
    have hv : shellJudge sliceMechanisms a2.edition (getLane s1 1) (shellBasePolicyAt sliceMechanisms s1 a2.basePt) a2 = .accept := by
      rw [hl1]; decide
    rw [hv, hl1]; rfl
  have hl3 : getLane s 1 = { lane := 1, genesis := (0, 0), entries := [a1, a2, a3] } := by
    dsimp only [s]; rw [getLane_shellApply_same]; unfold shellStepLocal
    have hv : shellJudge sliceMechanisms a3.edition (getLane s2 1) (shellBasePolicyAt sliceMechanisms s2 a3.basePt) a3 = .accept := by
      rw [hl2]; decide
    rw [hv, hl2]; rfl
  have hlogBase : (getLog s baseLane).length = 0 := by
    dsimp only [s, s2, s1]
    rw [getLog_shellApply_ne (hne := by decide), getLog_shellApply_ne (hne := by decide),
        getLog_shellApply_ne (hne := by decide)]; rfl
  have hlog3 : (getLog s 1).any (fun e => match e.act.cause with | some c => c.reactionId == 1 && c.triggerActId == 10 | none => false) = false := by
    have hlog1 : getLog s1 1 =
        [{ act := a1,
           verdict := (shellApplyStep sliceMechanisms s0 1 a1).2.1,
           receipt := (shellApplyStep sliceMechanisms s0 1 a1).2.2 }] := by
      dsimp only [s1]; rw [getLog_shellApply_same]; rfl
    have hlog2 : getLog s2 1 = getLog s1 1 ++
        [{ act := a2,
           verdict := (shellApplyStep sliceMechanisms s1 1 a2).2.1,
           receipt := (shellApplyStep sliceMechanisms s1 1 a2).2.2 }] := by
      dsimp only [s2]; rw [getLog_shellApply_same]
    have hlogS : getLog s 1 = getLog s2 1 ++
        [{ act := a3,
           verdict := (shellApplyStep sliceMechanisms s2 1 a3).2.1,
           receipt := (shellApplyStep sliceMechanisms s2 1 a3).2.2 }] := by
      dsimp only [s]; rw [getLog_shellApply_same]
    rw [hlogS, hlog2, hlog1]
    simp [a1, a2, a3, mkAct]
  have hm : sliceMkReaction (getLog s 1) (getLane s 1) 1 trigger = some emitted := by
    unfold sliceMkReaction
    dsimp only [trigger, mkAct] at hlog3 ⊢
    rw [hlog3, hl3]
    decide
  have hstep : sliceSystem.stepReaction s 1 1 trigger =
      ((shellApplyStep sliceMechanisms s 1 emitted).1, some emitted) := by
    rw [slice_stepReaction_eq, hm, hlogBase]; rfl
  have hrelIn : rel ∈ sliceSystem.activeReleases s := by
    rw [slice_activeReleases_eq]
    have hgetSome : nmGet s.lanes 1 = some (getLane s 1) := by
      have hv3 : shellJudge sliceMechanisms a3.edition (getLane s2 1) (shellBasePolicyAt sliceMechanisms s2 a3.basePt) a3 = .accept := by
        rw [hl2]; decide
      dsimp only [s]
      unfold shellApplyStep shellStepLocal
      simp only [hv3]
      unfold getLane
      simp only [natMap_get_set_same, Option.getD_some]
    have hrelInLane : rel ∈ sliceLaneReleases (getLane s 1) := by
      rw [hl3]; change rel ∈ [rel]; exact List.mem_cons_self ..
    exact natMap_fold_append_mem sliceLaneReleases s.lanes hgetSome hrelInLane []
  have hsee : sliceSystem.canSee s (.person 0) 1 0 = true := by
    rw [slice_canSee_eq, hl3]; decide
  have hperm : sliceSystem.hasPerm s 256 = true := by
    rw [slice_hasPerm_eq]; change (slicePermMeta (getLane s 1) 256).isSome = true
    rw [hl3]; decide
  have hdedup : (sliceSystem.stepReaction (shellApplyStep sliceMechanisms s 1 emitted).1 1 1 trigger).2 = none := by
    rw [slice_stepReaction_eq]
    have hlog : getLog (shellApplyStep sliceMechanisms s 1 emitted).1 1 =
        getLog s 1 ++ [{ act := emitted, verdict := (shellApplyStep sliceMechanisms s 1 emitted).2.1,
                         receipt := (shellApplyStep sliceMechanisms s 1 emitted).2.2 }] := by
      rw [getLog_shellApply_same]
    have hmkNone : sliceMkReaction (getLog (shellApplyStep sliceMechanisms s 1 emitted).1 1)
        (getLane (shellApplyStep sliceMechanisms s 1 emitted).1 1) 1 trigger = none := by
      unfold sliceMkReaction
      rw [hlog]
      simp [emitted, c, trigger, mkAct]
    rw [hmkNone]
  refine ⟨s, (shellApplyStep sliceMechanisms s 1 emitted).1, 1, 1, trigger, emitted, c, 0, 1, rel,
          hrs, by decide, rfl, hrelIn, rfl, rfl, hsee, hperm, hstep, rfl, rfl, hdedup⟩

/-- W+10: Per-(lane, part) blob hold isolation & replay invariance. -/
theorem slice_w10 : Witness_BlobIsolationAndReplay sliceSystem := by
  let s := sliceSystem.deploy 0 0
  have hrs : Reachable sliceSystem s := .deploy 0 0
  refine ⟨s, 0, 0, 0, 1, [], .person 0, .person 0, .person 0, hrs, by decide,
          by decide, by decide, ?_⟩
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- W+11: Erasable EmailVault preserves lane log replay. -/
theorem slice_w11 : Witness_EmailEraseAndReplay sliceSystem := by
  let s := sliceSystem.deploy 0 0
  have hrs : Reachable sliceSystem s := .deploy 0 0
  exact ⟨s, 0, "a@b", 0, hrs, rfl, rfl, rfl⟩

private def prepOwners (s : WorldState) : List PersonId → Nat → WorldState
  | [], _ => s
  | p :: rest, t =>
    let a1 := mkAct t t 0 0 (.person 0) (.signInRecord p 0)
    let s1 : WorldState := (sliceSystem.applyLaneStep s baseLane a1).1
    let a2 := mkAct (t + 1) (t + 1) 0 0 (.person 0) (.registerKey p 0)
    let s2 : WorldState := (sliceSystem.applyLaneStep s1 baseLane a2).1
    prepOwners s2 rest (t + 2)

private theorem prepOwners_spec (ps : List PersonId) :
    ∀ (s : WorldState) (t : Nat),
      Reachable sliceSystem s →
      (getLane s baseLane).lane = baseLane →
      (getLane s baseLane).genesis = (0, 0) →
      sliceReadGov (getLane s baseLane) = initGov 0 →
      s.baseHist[0]? = some (initLane baseLane (0, 0)) →
      let s' := prepOwners s ps t
      Reachable sliceSystem s' ∧
      (getLane s' baseLane).lane = baseLane ∧
      (getLane s' baseLane).genesis = (0, 0) ∧
      sliceReadGov (getLane s' baseLane) = initGov 0 ∧
      s'.baseHist[0]? = some (initLane baseLane (0, 0)) ∧
      (∀ q, sliceHasSignedInIn (getLane s baseLane) q = true →
            sliceHasSignedInIn (getLane s' baseLane) q = true) ∧
      (∀ q, hasAnyKeyIn (getLane s baseLane) q = true →
            hasAnyKeyIn (getLane s' baseLane) q = true) ∧
      (∀ q ∈ ps, sliceHasSignedInIn (getLane s' baseLane) q = true ∧
                 hasAnyKeyIn (getLane s' baseLane) q = true) := by
  induction ps with
  | nil =>
    intro s t hr hln hgen hgov hbh0
    exact ⟨hr, hln, hgen, hgov, hbh0, fun _ h => h, fun _ h => h, fun _ hm => nomatch hm⟩
  | cons p rest ih =>
    intro s t hr hln hgen hgov hbh0
    let a1 := mkAct t t 0 0 (.person 0) (.signInRecord p 0)
    let s1 : WorldState := (sliceSystem.applyLaneStep s baseLane a1).1
    let a2 := mkAct (t + 1) (t + 1) 0 0 (.person 0) (.registerKey p 0)
    let s2 : WorldState := (sliceSystem.applyLaneStep s1 baseLane a2).1
    have hbp0 : shellBasePolicyAt sliceMechanisms s 0 = sliceReadBasePolicy (initLane baseLane (0, 0)) 0 := by
      unfold shellBasePolicyAt; rw [hbh0, Option.getD_some]; rfl
    have hacc1 : (sliceSystem.applyLaneStep s baseLane a1).2.1 = .accept := by
      change shellJudge sliceMechanisms 0 (getLane s baseLane)
        (shellBasePolicyAt sliceMechanisms s 0) a1 = .accept
      rw [hbp0]; unfold shellJudge
      have hpre : sliceMechanisms.checkPre (getLane s baseLane)
          (sliceReadBasePolicy (initLane baseLane (0, 0)) 0).activeVerifiers a1 = .accept := by
        change sliceCheckPre (getLane s baseLane) (sliceReadBasePolicy (initLane baseLane (0, 0)) 0).activeVerifiers a1 = .accept
        simp [sliceCheckPre, sliceCeilings, a1, mkAct]
      rw [hpre]; dsimp only [a1, mkAct]
      change sliceJudgeSignIn (sliceReadBasePolicy (initLane baseLane (0, 0)) 0).activeVerifiers 0 = .accept
      decide
    have hlane1 : getLane s1 baseLane =
        { getLane s baseLane with entries := (getLane s baseLane).entries ++ [a1] } := by
      change getLane (shellApplyStep sliceMechanisms s baseLane a1).1 baseLane = _
      rw [getLane_shellApply_same]
      unfold shellStepLocal
      have hj : shellJudge sliceMechanisms a1.edition (getLane s baseLane)
          (shellBasePolicyAt sliceMechanisms s a1.basePt) a1 = .accept := hacc1
      rw [hj]
    have hbh1 : s1.baseHist[0]? = some (initLane baseLane (0, 0)) := by
      change (s.baseHist ++ [_])[0]? = some (initLane baseLane (0, 0))
      have hpos : 0 < s.baseHist.length := by
        cases hh : s.baseHist with
        | nil => rw [hh] at hbh0; cases hbh0
        | cons _ _ => exact Nat.zero_lt_succ _
      rw [List.getElem?_append_left hpos]; exact hbh0
    have hbp1 : shellBasePolicyAt sliceMechanisms s1 0 = sliceReadBasePolicy (initLane baseLane (0, 0)) 0 := by
      unfold shellBasePolicyAt; rw [hbh1, Option.getD_some]; rfl
    have hgov1 : sliceReadGov (getLane s1 baseLane) = initGov 0 := by
      rw [hlane1, sliceReadGov_append_nonGov (getLane s baseLane) a1 (by simp [a1, mkAct]), hgov]
    have hacc2 : (sliceSystem.applyLaneStep s1 baseLane a2).2.1 = .accept := by
      change shellJudge sliceMechanisms 0 (getLane s1 baseLane)
        (shellBasePolicyAt sliceMechanisms s1 0) a2 = .accept
      rw [hbp1]; unfold shellJudge
      have hpre : sliceMechanisms.checkPre (getLane s1 baseLane)
          (sliceReadBasePolicy (initLane baseLane (0, 0)) 0).activeVerifiers a2 = .accept := by
        change sliceCheckPre (getLane s1 baseLane) (sliceReadBasePolicy (initLane baseLane (0, 0)) 0).activeVerifiers a2 = .accept
        simp [sliceCheckPre, sliceCeilings, a2, mkAct]
      rw [hpre]; dsimp only [a2, mkAct]; rw [sm_judgeRegKey]; unfold sliceJudgeRegKey
      have hown0 : partyIsOwner (readGovFiber (getLane s1 baseLane)).gov (.person 0) = true := by
        change partyIsOwner (sliceReadGov (getLane s1 baseLane)) (.person 0) = true
        rw [hgov1]; decide
      simp [hown0]
    have hlane2 : getLane s2 baseLane =
        { getLane s baseLane with entries := (getLane s baseLane).entries ++ [a1, a2] } := by
      change getLane (shellApplyStep sliceMechanisms s1 baseLane a2).1 baseLane = _
      rw [getLane_shellApply_same]
      unfold shellStepLocal
      have hj : shellJudge sliceMechanisms a2.edition (getLane s1 baseLane)
          (shellBasePolicyAt sliceMechanisms s1 a2.basePt) a2 = .accept := hacc2
      rw [hj, hlane1]; simp [List.append_assoc]
    have hbh2 : s2.baseHist[0]? = some (initLane baseLane (0, 0)) := by
      change (s1.baseHist ++ [_])[0]? = some (initLane baseLane (0, 0))
      have hpos : 0 < s1.baseHist.length := by
        cases hh : s1.baseHist with
        | nil => rw [hh] at hbh1; cases hbh1
        | cons _ _ => exact Nat.zero_lt_succ _
      rw [List.getElem?_append_left hpos]; exact hbh1
    have hr2 : Reachable sliceSystem s2 :=
      (hr.laneStep baseLane a1 (Nat.zero_le _)).laneStep baseLane a2 (Nat.zero_le _)
    have hln2 : (getLane s2 baseLane).lane = baseLane := by rw [hlane2]; exact hln
    have hgen2 : (getLane s2 baseLane).genesis = (0, 0) := by rw [hlane2]; exact hgen
    have hgov2 : sliceReadGov (getLane s2 baseLane) = initGov 0 := by
      rw [hlane2]
      let ls1 : AcceptedLog := { getLane s baseLane with entries := (getLane s baseLane).entries ++ [a1] }
      have hstep1 : sliceReadGov ls1 = sliceReadGov (getLane s baseLane) :=
        sliceReadGov_append_nonGov (getLane s baseLane) a1 (by simp [a1, mkAct])
      have hstep2 : sliceReadGov { ls1 with entries := ls1.entries ++ [a2] } = sliceReadGov ls1 :=
        sliceReadGov_append_nonGov ls1 a2 (by simp [a2, mkAct])
      have heq : ({ getLane s baseLane with entries := (getLane s baseLane).entries ++ [a1, a2] } : AcceptedLog) =
          { ls1 with entries := ls1.entries ++ [a2] } := by
        simp [ls1, List.append_assoc]
      rw [heq, hstep2, hstep1, hgov]
    have hsigMono : ∀ q, sliceHasSignedInIn (getLane s baseLane) q = true →
        sliceHasSignedInIn (getLane s2 baseLane) q = true := by
      intro q hq
      rw [hlane2]
      let ls1 : AcceptedLog := { getLane s baseLane with entries := (getLane s baseLane).entries ++ [a1] }
      have heq : ({ getLane s baseLane with entries := (getLane s baseLane).entries ++ [a1, a2] } : AcceptedLog) =
          { ls1 with entries := ls1.entries ++ [a2] } := by simp [ls1, List.append_assoc]
      rw [heq]
      exact sliceHasSignedInIn_mono ls1 a2 q (sliceHasSignedInIn_mono (getLane s baseLane) a1 q hq)
    have hkeyMono : ∀ q, hasAnyKeyIn (getLane s baseLane) q = true →
        hasAnyKeyIn (getLane s2 baseLane) q = true := by
      intro q hq
      rw [hasAnyKeyIn_iff] at hq ⊢
      rcases hq with ⟨k, hk⟩
      rw [hlane2]
      let ls1 : AcceptedLog := { getLane s baseLane with entries := (getLane s baseLane).entries ++ [a1] }
      have heq : ({ getLane s baseLane with entries := (getLane s baseLane).entries ++ [a1, a2] } : AcceptedLog) =
          { ls1 with entries := ls1.entries ++ [a2] } := by simp [ls1, List.append_assoc]
      rw [heq]
      exact ⟨k, sliceHasKeyIn_mono ls1 a2 q k (sliceHasKeyIn_mono (getLane s baseLane) a1 q k hk)⟩
    have hsigP : sliceHasSignedInIn (getLane s2 baseLane) p = true := by
      rw [hlane2]
      let ls1 : AcceptedLog := { getLane s baseLane with entries := (getLane s baseLane).entries ++ [a1] }
      have heq : ({ getLane s baseLane with entries := (getLane s baseLane).entries ++ [a1, a2] } : AcceptedLog) =
          { ls1 with entries := ls1.entries ++ [a2] } := by simp [ls1, List.append_assoc]
      rw [heq]
      have h1 : sliceHasSignedInIn ls1 p = true := by
        unfold sliceHasSignedInIn; dsimp only [ls1]
        rw [readGovFiber_append_eq _ a1 (by simp [a1, mkAct, actFiber])]
        unfold stepGovView; simp [a1, mkAct]
      exact sliceHasSignedInIn_mono ls1 a2 p h1
    have hkeyP : hasAnyKeyIn (getLane s2 baseLane) p = true := by
      rw [hlane2, hasAnyKeyIn_iff]
      let ls1 : AcceptedLog := { getLane s baseLane with entries := (getLane s baseLane).entries ++ [a1] }
      have heq : ({ getLane s baseLane with entries := (getLane s baseLane).entries ++ [a1, a2] } : AcceptedLog) =
          { ls1 with entries := ls1.entries ++ [a2] } := by simp [ls1, List.append_assoc]
      rw [heq]
      refine ⟨0, ?_⟩
      unfold sliceHasKeyIn
      rw [readGovFiber_append_eq ls1 a2 (by simp [a2, mkAct, actFiber])]
      unfold stepGovView; simp [a2, mkAct]
    rcases ih s2 (t + 2) hr2 hln2 hgen2 hgov2 hbh2 with ⟨hrF, hlnF, hgenF, hgovF, hbhF, hsigF, hkeyF, hrestF⟩
    refine ⟨hrF, hlnF, hgenF, hgovF, hbhF, fun q hq => hsigF q (hsigMono q hq),
            fun q hq => hkeyF q (hkeyMono q hq), ?_⟩
    intro q hq
    rcases List.mem_cons.mp hq with rfl | hqm
    · exact ⟨hsigF q hsigP, hkeyF q hkeyP⟩
    · exact hrestF q hqm

/-- W+12: Parametric Weighted-Governance Realizability for arbitrary valid `(ws, T)`. -/
theorem slice_w12 : Witness_ParametricWeightedGov sliceSystem := by
  intro ws hnd hlen hpos hno50
  let T := totalWeight ws / 2 + 1
  let gTarget : GovState :=
    { owners := ws, threshold := T, closed := false, silence := { enabled := false, timeout := 0 } }
  have hWge3 : totalWeight ws ≥ 3 := by
    have hge := totalWeight_ge_length ws hpos
    omega
  have hValid : ValidGov true gTarget := by
    refine ⟨hnd, hpos, by dsimp only [gTarget, T]; omega, by dsimp only [gTarget, T]; omega, ?_, ?_, fun _ => rfl⟩
    · intro _ x hx
      have hlt := hno50 x hx
      dsimp only [gTarget, T]; omega
    · intro _ _ x hx
      have hlt := hno50 x hx
      dsimp only [gTarget, T]; omega
  let s0 := sliceSystem.deploy 0 0
  let sP := prepOwners s0 (ws.map Prod.fst) 1
  have hprep := prepOwners_spec (ws.map Prod.fst) s0 1 (.deploy 0 0) rfl rfl rfl rfl
  rcases hprep with ⟨hrP, hlnP, hgenP, hgovP, hbhP, _, _, hAllP⟩
  change Reachable sliceSystem sP at hrP
  change (getLane sP baseLane).lane = baseLane at hlnP
  change (getLane sP baseLane).genesis = (0, 0) at hgenP
  change sliceReadGov (getLane sP baseLane) = initGov 0 at hgovP
  change ∀ q ∈ ws.map Prod.fst,
    sliceHasSignedInIn (getLane sP baseLane) q = true ∧ hasAnyKeyIn (getLane sP baseLane) q = true at hAllP
  let aComp := mkAct 999999 999999 0 0 (.person 0) (.govAct (.compound ws T false) [(0, some (mkSig 0))])
  let sFinal := (sliceSystem.applyLaneStep sP baseLane aComp).1
  have hbpP : shellBasePolicyAt sliceMechanisms sP 0 = sliceReadBasePolicy (initLane baseLane (0, 0)) 0 := by
    unfold shellBasePolicyAt; rw [hbhP, Option.getD_some]; rfl
  have haccComp : (sliceSystem.applyLaneStep sP baseLane aComp).2.1 = .accept := by
    change shellJudge sliceMechanisms 0 (getLane sP baseLane)
      (shellBasePolicyAt sliceMechanisms sP 0) aComp = .accept
    rw [hbpP]; unfold shellJudge
    have hpre : sliceMechanisms.checkPre (getLane sP baseLane)
        (sliceReadBasePolicy (initLane baseLane (0, 0)) 0).activeVerifiers aComp = .accept := by
      change sliceCheckPre (getLane sP baseLane) (sliceReadBasePolicy (initLane baseLane (0, 0)) 0).activeVerifiers aComp = .accept
      simp [sliceCheckPre, sliceCeilings, aComp, mkAct]
    rw [hpre]; dsimp only [aComp, mkAct]
    rw [hlnP]; dsimp only [baseLane]
    rw [sm_judgeGov]
    unfold sliceJudgeGov; dsimp only
    have hvw : voiceWeight (readGovFiber (getLane sP baseLane)).gov
        (validVoters (true || (sliceReadBasePolicy (initLane baseLane (0, 0)) 0).optInSigLanes.contains (getLane sP baseLane).lane)
          (sliceReadBasePolicy (initLane baseLane (0, 0)) 0).registeredKeys [(0, some (mkSig 0))]) = 1 := by
      have hreg : (sliceReadBasePolicy (initLane baseLane (0, 0)) 0).registeredKeys = [(0, 0)] := rfl
      rw [Bool.true_or, hreg]
      change voiceWeight (sliceReadGov (getLane sP baseLane)) [0] = 1
      rw [hgovP]; decide
    change (if voiceWeight (readGovFiber (getLane sP baseLane)).gov
          (validVoters (true || (sliceReadBasePolicy (initLane baseLane (0, 0)) 0).optInSigLanes.contains (getLane sP baseLane).lane)
            (sliceReadBasePolicy (initLane baseLane (0, 0)) 0).registeredKeys [(0, some (mkSig 0))]) <
        (readGovFiber (getLane sP baseLane)).gov.threshold then Verdict.refuse 171
      else if !(ws.all (fun x => ownerPrecondOk true (getLane sP baseLane) x.1)) = true then Verdict.refuse 161
      else if !(validGovB true (stepGovAct true (readGovFiber (getLane sP baseLane)) (.compound ws T false) 999999).gov) = true then Verdict.refuse 181
      else Verdict.accept) = Verdict.accept
    have hgv : (readGovFiber (getLane sP baseLane)).gov = initGov 0 := hgovP
    rw [hvw, hgv]
    have hnotLt : ¬((1 : Nat) < (initGov 0).threshold) := by decide
    simp only [hnotLt, ite_false]
    have hPreAll : ws.all (fun x => ownerPrecondOk true (getLane sP baseLane) x.1) = true := by
      rw [List.all_eq_true]
      intro x hx
      have hmem : x.1 ∈ ws.map Prod.fst := List.mem_map_of_mem hx
      have hok := hAllP x.1 hmem
      unfold ownerPrecondOk
      simp only [Bool.and_eq_true, Bool.or_eq_true, ite_true]
      exact ⟨Or.inr hok.1, hok.2⟩
    simp only [hPreAll]
    have hApp : (stepGovAct true (readGovFiber (getLane sP baseLane)) (.compound ws T false) 999999).gov = gTarget := by
      unfold stepGovAct; rw [hgv]; rfl
    rw [hApp]
    have hvgB : validGovB true gTarget = true := validGovB_complete true gTarget hValid
    simp [hvgB]
  have hrFinal : Reachable sliceSystem sFinal := hrP.laneStep baseLane aComp (Nat.zero_le _)
  have hgovFinal : sliceSystem.laneGov sFinal baseLane = gTarget := by
    change sliceReadGov (getLane (shellApplyStep sliceMechanisms sP baseLane aComp).1 baseLane) = gTarget
    rw [getLane_shellApply_same]
    unfold shellStepLocal
    have hj : shellJudge sliceMechanisms aComp.edition (getLane sP baseLane)
        (shellBasePolicyAt sliceMechanisms sP aComp.basePt) aComp = .accept := haccComp
    rw [hj, sliceReadGov_append_gov _ aComp _ _ rfl]
    unfold stepGovAct
    have hgv : (readGovFiber (getLane sP baseLane)).gov = initGov 0 := hgovP
    rw [hgv]; rfl
  refine ⟨sFinal, T, hrFinal, by rw [hgovFinal], by rw [hgovFinal], by rw [hgovFinal]; exact hValid⟩

/-! --- V2 HARDENED ANTI-STUB WITNESSES (`W+13..W+20`) --- -/

/-- W+13: Live cross-lane verifier revocation & non-trivial `baseDepot` replay. -/
theorem slice_w13 : Witness_LiveVerifierRevocationAcrossLanes sliceSystem := by
  let s0 := sliceSystem.deploy 0 0
  let aHb := mkAct 1 1 0 0 (.person 0) .heartbeat
  let sAlt := (sliceSystem.applyLaneStep s0 baseLane aHb).1
  let aRev := mkAct 2 2 0 0 (.person 0) (.revokeVerifier 0)
  let s1 := (sliceSystem.applyLaneStep s0 baseLane aRev).1
  let auth : AuthOutcome := { person := 0, verifier := 0, basePt := 1 }
  let aProbe := mkAct 3 3 0 1 (.person 0) (.writeFact 0 1 1 (.value (.nat 7)) none) (auth := some auth)
  have hr0 : Reachable sliceSystem s0 := .deploy 0 0
  have hrAlt : Reachable sliceSystem sAlt := hr0.laneStep baseLane aHb (by decide)
  have hr1 : Reachable sliceSystem s1 := hr0.laneStep baseLane aRev (by decide)
  have hr1After : Reachable sliceSystem (sliceSystem.applyLaneStep s1 1 aProbe).1 :=
    hr1.laneStep 1 aProbe (by decide)
  refine ⟨s0, sAlt, 1, 0, aRev, aProbe, auth, hr0, hrAlt, by decide, by decide, rfl, by decide,
          rfl, by decide, by decide, rfl, rfl, by decide, by decide, by decide, by decide,
          level3_law_4 sliceMechanisms _ hr1After 1, ?_⟩
  change shellReplay sliceMechanisms (sliceSystem.laneActs sAlt baseLane) 1 [aProbe] (0, 0) ≠
         shellReplay sliceMechanisms (sliceSystem.laneActs s1 baseLane) 1 [aProbe] (0, 0)
  decide

/-- W+14: Live `delegateBaseRule` letting delegate update base rules with empty voices. -/
theorem slice_w14 : Witness_LiveDelegateBaseRule sliceSystem := by
  let s0 := sliceSystem.deploy 0 0
  let aDel := mkAct 1 1 0 0 (.person 0) (.govAct (.delegateBaseRule policyPart (.person 1)) [(0, some (mkSig 0))])
  let aUpd := mkAct 2 2 0 1 (.person 1) (.govAct (.updateBaseRules policyPart 1 [.halt] false) [])
  exact ⟨s0, aDel, aUpd, policyPart, .person 1, [(0, some (mkSig 0))], 1, [.halt],
         .deploy 0 0, rfl, by decide, rfl, rfl, by decide, by decide⟩

private def w15_spGive : GrantSpec :=
  { permId := 256, kind := .give, fromPerm := none, giver := .person 0,
    holder := .person 1, part := 0, rights := [.see, .write] }
private def w15_a1 : StampedAct := mkAct 1 1 0 0 (.person 0) (.grantPerm w15_spGive)
private def w15_spBor : GrantSpec :=
  { permId := 257, kind := .borrow, fromPerm := some 256, giver := .person 1,
    holder := .reaction 1, part := 0, rights := [.write] }
private def w15_a2 : StampedAct := mkAct 2 2 0 0 (.person 1) (.grantPerm w15_spBor)
private def w15_prog : VMProg := [.constNat 1, .constNat 1, .readFact, .hash, .emit]
private def w15_a3 : StampedAct := mkAct 3 3 0 0 (.person 0) (.installCode .storedReaction 1 0 w15_prog (some 257))
private def w15_rel : ReleaseSpec :=
  { releaseId := 1, srcPart := 0, dstPart := none, toNetwork := true, grantor := 0, fromPerm := 256 }
private def w15_a4 : StampedAct := mkAct 4 4 0 0 (.person 0) (.grantRelease w15_rel)
private def w15_aWriteA : StampedAct := mkAct 5 5 0 0 (.person 0) (.writeFact 0 1 1 (.value (.nat 10)) none)
private def w15_aWriteB : StampedAct := mkAct 5 5 0 0 (.person 0) (.writeFact 0 1 1 (.value (.nat 20)) none)
private def w15_trigger : StampedAct := mkAct 10 10 0 0 (.person 0) (.writeFact 0 2 2 (.value (.nat 1)) none)
private def w15_c : CauseStamp := { triggerActId := 10, reactionId := 1, depth := 1 }
private def w15_emA : StampedAct :=
  { actId := 11, time := 10, edition := 0, basePt := 0, cause := some w15_c,
    raw := { sender := .reaction 1, auth := none, usedPerm := some 257,
             payload := .callOutIntent 0 10, basedOn := some 10,
             versionParts := [0], actSteps := 1, actBytes := 1, sig := none } }
private def w15_emB : StampedAct :=
  { actId := 11, time := 10, edition := 0, basePt := 0, cause := some w15_c,
    raw := { sender := .reaction 1, auth := none, usedPerm := some 257,
             payload := .callOutIntent 0 20, basedOn := some 10,
             versionParts := [0], actSteps := 1, actBytes := 1, sig := none } }

private def w15_lsBase : AcceptedLog := { lane := 1, genesis := (0, 0), entries := [w15_a1, w15_a2, w15_a3, w15_a4] }
private def w15_lsA : AcceptedLog := { lane := 1, genesis := (0, 0), entries := [w15_a1, w15_a2, w15_a3, w15_a4, w15_aWriteA] }
private def w15_lsB : AcceptedLog := { lane := 1, genesis := (0, 0), entries := [w15_a1, w15_a2, w15_a3, w15_a4, w15_aWriteB] }
private def w15_bp0 : BasePolicySlice := sliceReadBasePolicy (initLane 0 (0, 0)) 0

private theorem w15_base_judges :
    shellJudge sliceMechanisms w15_a1.edition (initLane 1 (0, 0)) w15_bp0 w15_a1 = .accept ∧
    shellJudge sliceMechanisms w15_a2.edition { lane := 1, genesis := (0, 0), entries := [w15_a1] } w15_bp0 w15_a2 = .accept ∧
    shellJudge sliceMechanisms w15_a3.edition { lane := 1, genesis := (0, 0), entries := [w15_a1, w15_a2] } w15_bp0 w15_a3 = .accept ∧
    shellJudge sliceMechanisms w15_a4.edition { lane := 1, genesis := (0, 0), entries := [w15_a1, w15_a2, w15_a3] } w15_bp0 w15_a4 = .accept ∧
    shellJudge sliceMechanisms w15_aWriteA.edition w15_lsBase w15_bp0 w15_aWriteA = .accept ∧
    shellJudge sliceMechanisms w15_aWriteB.edition w15_lsBase w15_bp0 w15_aWriteB = .accept := by
  exact ⟨by decide, by decide, by decide, by decide, by decide, by decide⟩

private theorem w15_emit_judges :
    shellJudge sliceMechanisms w15_emA.edition w15_lsA w15_bp0 w15_emA = .accept ∧
    shellJudge sliceMechanisms w15_emB.edition w15_lsB w15_bp0 w15_emB = .accept ∧
    sliceMkReaction [] w15_lsA 1 w15_trigger = some w15_emA ∧
    sliceMkReaction [] w15_lsB 1 w15_trigger = some w15_emB := by
  exact ⟨by decide, by decide, by decide, by decide⟩

private theorem w15_obs_checks :
    sliceReadPartGate w15_lsA none (.person 0) 0 none = some { rows := [(1, 1, .value (.nat 10))], basedOns := [(5, none)], indexStale := [] } ∧
    sliceReadPartGate w15_lsB none (.person 0) 0 none = some { rows := [(1, 1, .value (.nat 20))], basedOns := [(5, none)], indexStale := [] } ∧
    sliceCanRight w15_lsA (.person 0) 0 .see = true ∧
    sliceCanRight w15_lsB (.person 0) 0 .see = true ∧
    (slicePermMeta w15_lsA 256).isSome = true ∧
    (slicePermMeta w15_lsB 256).isSome = true ∧
    w15_rel ∈ sliceLaneReleases w15_lsA ∧
    w15_rel ∈ sliceLaneReleases w15_lsB := by
  exact ⟨by decide, by decide, by decide, by decide, by decide, by decide,
         by change w15_rel ∈ [w15_rel]; exact List.mem_cons_self,
         by change w15_rel ∈ [w15_rel]; exact List.mem_cons_self⟩

/-- W+15: VM-driven fact-reading reaction & `.toNetwork` `.callOutIntent` release with distinct digests. -/
theorem slice_w15 : Witness_VMReactionReadsFactAndCallOut sliceSystem := by
  let s0 : WorldState := sliceSystem.deploy 0 0
  let s1 : WorldState := (shellApplyStep sliceMechanisms s0 1 w15_a1).1
  let s2 : WorldState := (shellApplyStep sliceMechanisms s1 1 w15_a2).1
  let s3 : WorldState := (shellApplyStep sliceMechanisms s2 1 w15_a3).1
  let sBase : WorldState := (shellApplyStep sliceMechanisms s3 1 w15_a4).1
  let sA : WorldState := (shellApplyStep sliceMechanisms sBase 1 w15_aWriteA).1
  let sB : WorldState := (shellApplyStep sliceMechanisms sBase 1 w15_aWriteB).1
  have hbaseHist : ∀ (st : WorldState) (a : StampedAct), (shellApplyStep sliceMechanisms st 1 a).1.baseHist = st.baseHist := fun _ _ => rfl
  have hbpBase : ∀ (st : WorldState) (a : StampedAct),
      shellBasePolicyAt sliceMechanisms (shellApplyStep sliceMechanisms st 1 a).1 0 = shellBasePolicyAt sliceMechanisms st 0 := by
    intro st a; unfold shellBasePolicyAt; rw [hbaseHist, getLane_shellApply_ne sliceMechanisms st (by decide)]
  have hbp0 : shellBasePolicyAt sliceMechanisms s0 0 = w15_bp0 := rfl
  have hbp1 : shellBasePolicyAt sliceMechanisms s1 0 = w15_bp0 := by rw [hbpBase]; exact hbp0
  have hbp2 : shellBasePolicyAt sliceMechanisms s2 0 = w15_bp0 := by rw [hbpBase]; exact hbp1
  have hbp3 : shellBasePolicyAt sliceMechanisms s3 0 = w15_bp0 := by rw [hbpBase]; exact hbp2
  have hbpB : shellBasePolicyAt sliceMechanisms sBase 0 = w15_bp0 := by rw [hbpBase]; exact hbp3
  have hbpA : shellBasePolicyAt sliceMechanisms sA 0 = w15_bp0 := by rw [hbpBase]; exact hbpB
  have hbpBv : shellBasePolicyAt sliceMechanisms sB 0 = w15_bp0 := by rw [hbpBase]; exact hbpB
  have hStepLane1 : ∀ (st : WorldState) (a : StampedAct) (es : List StampedAct),
      getLane st 1 = { lane := 1, genesis := (0, 0), entries := es } →
      shellJudge sliceMechanisms a.edition (getLane st 1) (shellBasePolicyAt sliceMechanisms st a.basePt) a = .accept →
      getLane (shellApplyStep sliceMechanisms st 1 a).1 1 = { lane := 1, genesis := (0, 0), entries := es ++ [a] } := by
    intro st a es hl hv
    rw [getLane_shellApply_same]; unfold shellStepLocal; dsimp only
    rw [hv, hl]
  have hgetSomeOf : ∀ (st : WorldState) (a : StampedAct),
      shellJudge sliceMechanisms a.edition (getLane st 1) (shellBasePolicyAt sliceMechanisms st a.basePt) a = .accept →
      nmGet (shellApplyStep sliceMechanisms st 1 a).1.lanes 1 = some (getLane (shellApplyStep sliceMechanisms st 1 a).1 1) := by
    intro st a hv
    have hacc : (shellStepLocal sliceMechanisms a.edition (getLane st 1)
        (shellBasePolicyAt sliceMechanisms st a.basePt) a).2.1 = .accept := by
      unfold shellStepLocal; rw [hv]
    rw [getLane_shellApply_same]
    unfold shellApplyStep; dsimp only
    rw [hacc, natMap_get_set_same]
  have hStepVer1 : ∀ (st : WorldState) (a : StampedAct),
      (shellApplyStep sliceMechanisms st 1 a).2.1 =
        shellJudge sliceMechanisms a.edition (getLane st 1) (shellBasePolicyAt sliceMechanisms st a.basePt) a :=
    fun _ _ => rfl
  rcases w15_base_judges with ⟨hj1, hj2, hj3, hj4, hjA, hjB⟩
  rcases w15_emit_judges with ⟨hjEmA, hjEmB, hmkA0, hmkB0⟩
  rcases w15_obs_checks with ⟨hoRdA, hoRdB, hoSeeA, hoSeeB, hoPermA, hoPermB, hoRelA, hoRelB⟩
  have hl1 : getLane s1 1 = { lane := 1, genesis := (0, 0), entries := [w15_a1] } :=
    hStepLane1 s0 w15_a1 [] rfl (by change shellJudge _ _ _ (shellBasePolicyAt _ s0 0) _ = _; rw [hbp0]; exact hj1)
  have hl2 : getLane s2 1 = { lane := 1, genesis := (0, 0), entries := [w15_a1, w15_a2] } :=
    hStepLane1 s1 w15_a2 [w15_a1] hl1 (by change shellJudge _ _ _ (shellBasePolicyAt _ s1 0) _ = _; rw [hl1, hbp1]; exact hj2)
  have hl3 : getLane s3 1 = { lane := 1, genesis := (0, 0), entries := [w15_a1, w15_a2, w15_a3] } :=
    hStepLane1 s2 w15_a3 [w15_a1, w15_a2] hl2 (by change shellJudge _ _ _ (shellBasePolicyAt _ s2 0) _ = _; rw [hl2, hbp2]; exact hj3)
  have hlBase : getLane sBase 1 = w15_lsBase :=
    hStepLane1 s3 w15_a4 [w15_a1, w15_a2, w15_a3] hl3 (by change shellJudge _ _ _ (shellBasePolicyAt _ s3 0) _ = _; rw [hl3, hbp3]; exact hj4)
  have hvA : shellJudge sliceMechanisms w15_aWriteA.edition (getLane sBase 1) (shellBasePolicyAt sliceMechanisms sBase w15_aWriteA.basePt) w15_aWriteA = .accept := by
    change shellJudge _ _ _ (shellBasePolicyAt _ sBase 0) _ = _; rw [hlBase, hbpB]; exact hjA
  have hvB : shellJudge sliceMechanisms w15_aWriteB.edition (getLane sBase 1) (shellBasePolicyAt sliceMechanisms sBase w15_aWriteB.basePt) w15_aWriteB = .accept := by
    change shellJudge _ _ _ (shellBasePolicyAt _ sBase 0) _ = _; rw [hlBase, hbpB]; exact hjB
  have hlA : getLane sA 1 = w15_lsA :=
    hStepLane1 sBase w15_aWriteA [w15_a1, w15_a2, w15_a3, w15_a4] hlBase hvA
  have hlB : getLane sB 1 = w15_lsB :=
    hStepLane1 sBase w15_aWriteB [w15_a1, w15_a2, w15_a3, w15_a4] hlBase hvB
  have hlogBase0 : (getLog sBase baseLane).length = 0 := by
    dsimp only [sBase, s3, s2, s1]
    rw [getLog_shellApply_ne (hne := by decide), getLog_shellApply_ne (hne := by decide),
        getLog_shellApply_ne (hne := by decide), getLog_shellApply_ne (hne := by decide)]; rfl
  have hlogA0 : (getLog sA baseLane).length = 0 := by
    dsimp only [sA]; rw [getLog_shellApply_ne (hne := by decide)]; exact hlogBase0
  have hlogB0 : (getLog sB baseLane).length = 0 := by
    dsimp only [sB]; rw [getLog_shellApply_ne (hne := by decide)]; exact hlogBase0
  have hrBase : Reachable sliceSystem sBase :=
    ((((Reachable.deploy 0 0).laneStep 1 w15_a1 (Nat.zero_le _)).laneStep 1 w15_a2 (Nat.zero_le _)).laneStep 1 w15_a3 (Nat.zero_le _)).laneStep 1 w15_a4 (Nat.zero_le _)
  have hrA : Reachable sliceSystem sA := hrBase.laneStep 1 w15_aWriteA (Nat.zero_le _)
  have hrB : Reachable sliceSystem sB := hrBase.laneStep 1 w15_aWriteB (Nat.zero_le _)
  have hlogNoCause : ∀ (st : WorldState) (a : StampedAct), a.cause = none →
      (getLog st 1).any (fun e => match e.act.cause with | some c => c.reactionId == 1 && c.triggerActId == 10 | none => false) = false →
      (getLog (shellApplyStep sliceMechanisms st 1 a).1 1).any (fun e => match e.act.cause with | some c => c.reactionId == 1 && c.triggerActId == 10 | none => false) = false := by
    intro st a hc hprev; rw [getLog_shellApply_same, List.any_append, hprev]; simp [hc]
  have hnoBase : (getLog sBase 1).any (fun e => match e.act.cause with | some c => c.reactionId == 1 && c.triggerActId == 10 | none => false) = false :=
    hlogNoCause s3 w15_a4 rfl (hlogNoCause s2 w15_a3 rfl (hlogNoCause s1 w15_a2 rfl (hlogNoCause s0 w15_a1 rfl rfl)))
  have hnoA : (getLog sA 1).any (fun e => match e.act.cause with | some c => c.reactionId == 1 && c.triggerActId == 10 | none => false) = false :=
    hlogNoCause sBase w15_aWriteA rfl hnoBase
  have hnoB : (getLog sB 1).any (fun e => match e.act.cause with | some c => c.reactionId == 1 && c.triggerActId == 10 | none => false) = false :=
    hlogNoCause sBase w15_aWriteB rfl hnoBase
  have hmkLift : ∀ (log : List LaneLogEntry) (ls : AcceptedLog),
      log.any (fun e => match e.act.cause with | some c => c.reactionId == 1 && c.triggerActId == 10 | none => false) = false →
      sliceMkReaction log ls 1 w15_trigger = sliceMkReaction [] ls 1 w15_trigger := by
    intro log ls hno; unfold sliceMkReaction; dsimp only [w15_trigger, mkAct] at hno ⊢; rw [hno]; rfl
  have hmA : sliceMkReaction (getLog sA 1) (getLane sA 1) 1 w15_trigger = some w15_emA := by
    rw [hmkLift _ _ hnoA, hlA]; exact hmkA0
  have hmB : sliceMkReaction (getLog sB 1) (getLane sB 1) 1 w15_trigger = some w15_emB := by
    rw [hmkLift _ _ hnoB, hlB]; exact hmkB0
  let sA' := (shellApplyStep sliceMechanisms sA 1 w15_emA).1
  let sB' := (shellApplyStep sliceMechanisms sB 1 w15_emB).1
  have hstepOf : ∀ (st : WorldState) (em : StampedAct),
      sliceMkReaction (getLog st 1) (getLane st 1) 1 w15_trigger = some em →
      (getLog st baseLane).length = 0 →
      ({ em with basePt := 0, raw := { em.raw with sender := .reaction 1 } } : StampedAct) = em →
      sliceSystem.stepReaction st 1 1 w15_trigger = ((shellApplyStep sliceMechanisms st 1 em).1, some em) := by
    intro st em hmk hlen hid
    rw [slice_stepReaction_eq, hmk, hlen]; dsimp only
    exact congrArg (fun x => ((shellApplyStep sliceMechanisms st 1 x).1, some x)) hid
  have hstepA : sliceSystem.stepReaction sA 1 1 w15_trigger = (sA', some w15_emA) :=
    hstepOf sA w15_emA hmA hlogA0 rfl
  have hstepB : sliceSystem.stepReaction sB 1 1 w15_trigger = (sB', some w15_emB) :=
    hstepOf sB w15_emB hmB hlogB0 rfl
  have hrelA : w15_rel ∈ sliceSystem.activeReleases sA := by
    rw [slice_activeReleases_eq]
    have hmemL : w15_rel ∈ sliceLaneReleases (getLane sA 1) := by rw [hlA]; exact hoRelA
    exact natMap_fold_append_mem sliceLaneReleases sA.lanes (hgetSomeOf sBase w15_aWriteA hvA) hmemL []
  have hrelB : w15_rel ∈ sliceSystem.activeReleases sB := by
    rw [slice_activeReleases_eq]
    have hmemL : w15_rel ∈ sliceLaneReleases (getLane sB 1) := by rw [hlB]; exact hoRelB
    exact natMap_fold_append_mem sliceLaneReleases sB.lanes (hgetSomeOf sBase w15_aWriteB hvB) hmemL []
  have haccEmA : (shellApplyStep sliceMechanisms sA 1 w15_emA).2.1 = .accept := by
    rw [hStepVer1, hlA]
    have hbpA' : shellBasePolicyAt sliceMechanisms sA w15_emA.basePt = w15_bp0 := hbpA
    rw [hbpA']; exact hjEmA
  have haccEmB : (shellApplyStep sliceMechanisms sB 1 w15_emB).2.1 = .accept := by
    rw [hStepVer1, hlB]
    have hbpBv' : shellBasePolicyAt sliceMechanisms sB w15_emB.basePt = w15_bp0 := hbpBv
    rw [hbpBv']; exact hjEmB
  have hintentOf : ∀ (st : WorldState) (em : StampedAct) (pOut : PartId) (d : Digest),
      em.raw.payload = .callOutIntent pOut d →
      (shellApplyStep sliceMechanisms st 1 em).2.1 = .accept →
      hasAcceptedIntent sliceSystem (shellApplyStep sliceMechanisms st 1 em).1 1 em.actId := by
    intro st em pOut d hpl hacc
    refine ⟨⟨em, (shellApplyStep sliceMechanisms st 1 em).2.1, (shellApplyStep sliceMechanisms st 1 em).2.2⟩,
            ?_, rfl, hacc, by rw [hpl]⟩
    change _ ∈ getLog (shellApplyStep sliceMechanisms st 1 em).1 1
    rw [getLog_shellApply_same]; exact List.mem_append_right _ List.mem_cons_self
  have hintA : hasAcceptedIntent sliceSystem sA' 1 w15_emA.actId := hintentOf sA w15_emA 0 10 rfl haccEmA
  have hintB : hasAcceptedIntent sliceSystem sB' 1 w15_emB.actId := hintentOf sB w15_emB 0 20 rfl haccEmB
  let rdA : ObservableRead := { rows := [(1, 1, .value (.nat 10))], basedOns := [(5, none)], indexStale := [] }
  let rdB : ObservableRead := { rows := [(1, 1, .value (.nat 20))], basedOns := [(5, none)], indexStale := [] }
  have hrdA : sliceSystem.readPart sA (.person 0) 1 0 none = some rdA := by
    rw [slice_readPart_eq, hlA]; exact hoRdA
  have hrdB : sliceSystem.readPart sB (.person 0) 1 0 none = some rdB := by
    rw [slice_readPart_eq, hlB]; exact hoRdB
  have hseeA : sliceSystem.canSee sA (.person 0) 1 0 = true := by rw [slice_canSee_eq, hlA]; exact hoSeeA
  have hseeB : sliceSystem.canSee sB (.person 0) 1 0 = true := by rw [slice_canSee_eq, hlB]; exact hoSeeB
  have hpermA : sliceSystem.hasPerm sA 256 = true := by
    rw [slice_hasPerm_eq]; change (slicePermMeta (getLane sA 1) 256).isSome = true; rw [hlA]; exact hoPermA
  have hpermB : sliceSystem.hasPerm sB 256 = true := by
    rw [slice_hasPerm_eq]; change (slicePermMeta (getLane sB 1) 256).isSome = true; rw [hlB]; exact hoPermB
  refine ⟨sA, sB, 1, 1, w15_trigger, 0, 1, 1, .nat 10, .nat 20, rdA, rdB, sA', sB', w15_emA, w15_emB, 10, 20, w15_rel, .person 0,
          hrA, hrB, by decide, rfl, hrdA, List.mem_cons_self, hrdB, List.mem_cons_self,
          hrelA, hrelB, rfl, rfl, hseeA, hpermA, hseeB, hpermB,
          hstepA, hstepB, rfl, rfl, by decide, hintA, hintB⟩

/-- W+16: `[5,5,1,1], T=6` silence removal with atomic `(w, T)` projection into `ValidGov true`. -/
theorem slice_w16 : Witness_SilenceProject5511 sliceSystem := by
  let sInit := sliceSystem.deploy 0 0
  let a1 := mkAct 1 1 0 0 (.person 0) (.signInRecord 1 0)
  let s1 := (sliceSystem.applyLaneStep sInit baseLane a1).1
  let a2 := mkAct 2 2 0 1 (.person 0) (.registerKey 1 1)
  let s2 := (sliceSystem.applyLaneStep s1 baseLane a2).1
  let a3 := mkAct 3 3 0 2 (.person 0) (.signInRecord 2 0)
  let s3 := (sliceSystem.applyLaneStep s2 baseLane a3).1
  let a4 := mkAct 4 4 0 3 (.person 0) (.registerKey 2 2)
  let s4 := (sliceSystem.applyLaneStep s3 baseLane a4).1
  let a5 := mkAct 5 5 0 4 (.person 0) (.signInRecord 3 0)
  let s5 := (sliceSystem.applyLaneStep s4 baseLane a5).1
  let a6 := mkAct 6 6 0 5 (.person 0) (.registerKey 3 3)
  let s6 := (sliceSystem.applyLaneStep s5 baseLane a6).1
  let aComp := mkAct 7 7 0 6 (.person 0)
    (.govAct (.compound [(0, 5), (1, 5), (2, 1), (3, 1)] 6 false) [(0, some (mkSig 0))])
  let s7 := (sliceSystem.applyLaneStep s6 baseLane aComp).1
  let cfg : SilenceCfg := { enabled := true, timeout := 10 }
  let aSil := mkAct 8 8 0 7 (.person 0)
    (.govAct (.setSilence cfg) [(0, some (mkSig 0)), (1, some (mkSig 1))])
  let s0 := (sliceSystem.applyLaneStep s7 baseLane aSil).1
  let aChal := mkAct 9 10 0 8 (.person 0) (.govAct (.challengeSilent 1) [])
  let sChal := (sliceSystem.applyLaneStep s0 baseLane aChal).1
  let aRem := mkAct 10 25 0 9 (.person 0) (.govAct (.removeSilent 1 6) [])
  let sAfter := (sliceSystem.applyLaneStep sChal baseLane aRem).1
  have hr0 : Reachable sliceSystem s0 :=
    ((((((((Reachable.deploy 0 0).laneStep baseLane a1 (by decide)).laneStep baseLane a2 (by decide)).laneStep baseLane a3 (by decide)).laneStep baseLane a4 (by decide)).laneStep baseLane a5 (by decide)).laneStep baseLane a6 (by decide)).laneStep baseLane aComp (by decide)).laneStep baseLane aSil (by decide)
  have hrChal : Reachable sliceSystem sChal := hr0.laneStep baseLane aChal (by decide)
  refine ⟨s0, sChal, sAfter, 0, 1, 2, 3, aChal, aRem, [], 6, [],
          hr0, hrChal, by decide, by decide, by decide, by decide, by decide, by decide,
          by decide, by decide, by decide, rfl, applyStep_eq_of_accept (by decide),
          by decide, rfl, applyStep_eq_of_accept (by decide), by decide,
          validGovB_sound true _ (by decide)⟩

/-- W+17: Non-base multi-owner realizability on lane 1. -/
theorem slice_w17 : Witness_NonBaseMultiOwner sliceSystem := by
  let s0 := sliceSystem.deploy 0 0
  let a1 := mkAct 1 1 0 0 (.person 0) (.signInRecord 1 0)
  let s1 := (sliceSystem.applyLaneStep s0 1 a1).1
  let a2 := mkAct 2 2 0 0 (.person 0) (.govAct (.compound [(0, 1), (1, 1)] 2 false) [(0, none)])
  let s2 := (sliceSystem.applyLaneStep s1 1 a2).1
  have hr2 : Reachable sliceSystem s2 :=
    ((Reachable.deploy 0 0).laneStep 1 a1 (by decide)).laneStep 1 a2 (by decide)
  refine ⟨s2, 1, 1, 1, hr2, by decide, by decide, ?_, by decide, validGovB_sound false _ (by decide)⟩
  change (1, 1) ∈ [(0, 1), (1, 1)]
  exact List.mem_cons_of_mem _ (List.mem_cons_self ..)

/-- W+18: `putBlobRef` Proof-of-Possession check & digest row write into `readPart`. -/
theorem slice_w18 : Witness_BlobRefPoPAndDigestRow sliceSystem := by
  let s := sliceSystem.deploy 0 0
  let aGood := mkAct 1 1 0 0 (.person 0) (.putBlobRef 0 1 1 77 77)
  let aBad := mkAct 2 2 0 0 (.person 0) (.putBlobRef 0 1 1 77 88)
  let rd : ObservableRead := { rows := [(1, 1, .value (.digest 77))], basedOns := [(1, none)], indexStale := [] }
  refine ⟨s, 1, 0, 1, 1, 77, 88, .person 0, aGood, aBad, rd, .deploy 0 0,
          by decide, by decide, by decide, rfl, rfl, rfl, rfl,
          by decide, by decide, List.mem_cons_self .., by decide⟩

/-- W+19: Live `baseLane` `globalRules` refusing a non-base pure part write + `replayLane` check. -/
theorem slice_w19 : Witness_BaseGlobalRuleRefusesNonBaseWrite sliceSystem := by
  let s0 := sliceSystem.deploy 0 0
  let aHb := mkAct 1 1 0 0 (.person 0) .heartbeat
  let sAlt := (sliceSystem.applyLaneStep s0 baseLane aHb).1
  let aRule := mkAct 2 2 0 0 (.person 0)
    (.govAct (.updateBaseRules policyPart 1 [.add] false) [(0, some (mkSig 0))])
  let s1 := (sliceSystem.applyLaneStep s0 baseLane aRule).1
  let aWrite := mkAct 3 3 0 1 (.person 0) (.writeFact 0 1 1 (.value (.nat 5)) none)
  have hr0 : Reachable sliceSystem s0 := .deploy 0 0
  have hrAlt : Reachable sliceSystem sAlt := hr0.laneStep baseLane aHb (by decide)
  have hr1 : Reachable sliceSystem s1 := hr0.laneStep baseLane aRule (by decide)
  have hr2 : Reachable sliceSystem (sliceSystem.applyLaneStep s1 1 aWrite).1 :=
    hr1.laneStep 1 aWrite (by decide)
  refine ⟨s0, sAlt, 1, 0, aRule, aWrite, 1, [.add], [(0, some (mkSig 0))],
          hr0, hrAlt, by decide, by decide, by decide, rfl, by decide, rfl,
          by decide, by decide, by decide, by decide,
          level3_law_4 sliceMechanisms _ hr2 1, ?_⟩
  change shellReplay sliceMechanisms (sliceSystem.laneActs sAlt baseLane) 1 [aWrite] (0, 0) ≠
         shellReplay sliceMechanisms (sliceSystem.laneActs s1 baseLane) 1 [aWrite] (0, 0)
  decide

/-- W+20: Live `optInSigLanes` enforcement via `setOptInSig l true` on `baseLane`. -/
theorem slice_w20 : Witness_OptInSigLaneEnforced sliceSystem := by
  let s0 := sliceSystem.deploy 0 0
  let aOpt := mkAct 1 1 0 0 (.person 0) (.govAct (.setOptInSig 1 true) [(0, some (mkSig 0))])
  let aUnsig := mkAct 2 2 0 1 (.person 0) (.govAct (.changeT 1) [(0, none)])
  let aSig := mkAct 3 3 0 1 (.person 0) (.govAct (.changeT 1) [(0, some (mkSig 0))])
  exact ⟨s0, 1, aOpt, aUnsig, aSig, .changeT 1, [(0, some (mkSig 0))], 0, mkSig 0,
         .deploy 0 0, by decide, by decide, rfl, by decide, by decide, rfl, rfl, rfl,
         rfl, by decide, by decide, by decide⟩

theorem sliceWitnesses : AllWitnesses sliceSystem where
  w_genesis_to_3_weighted                 := slice_w1
  w_multikey_one_voice                    := slice_w2
  w_silence_recovery                      := slice_w3
  w_give_survives_borrow_cascades         := slice_w4
  w_three_state_layer_hop                 := slice_w5
  w_replaces_ok_and_stale                 := slice_w6
  w_stored_rule_refuse                    := slice_w7
  w_stale_index_isolation                 := slice_w8
  w_reaction_dedup_and_ifc_release        := slice_w9
  w_blob_isolation_and_replay             := slice_w10
  w_email_erase_and_replay                := slice_w11
  w_parametric_weighted_gov               := slice_w12
  w_live_verifier_revocation_across_lanes := slice_w13
  w_live_delegate_base_rule               := slice_w14
  w_vm_reaction_reads_fact_and_callout    := slice_w15
  w_silence_project_5511                  := slice_w16
  w_non_base_multi_owner                  := slice_w17
  w_blob_ref_pop_and_digest_row           := slice_w18
  w_base_global_rule_refuses_non_base     := slice_w19
  w_opt_in_sig_lane_enforced              := slice_w20

/-! ===========================================================================
    SECTION 8 — ADVERSARIAL ATTACK IMMUNITY SUITE (`W-1`..`W-12`)
    =========================================================================== -/

theorem slice_a1 : Attack_SybilOwnerInflation sliceSystem := by
  intro s l a act voices hr hp hfive hlt
  cases hv : (sliceSystem.applyLaneStep s l a).2.1 with
  | refuse _ => rfl
  | accept =>
    have hge := sliceLaws.law_17 s hr l a act voices hp hfive hv
    omega

theorem slice_a2 : Attack_MultiKeySoloCoup sliceSystem := by
  intro s l a act pid sig1 sig2 hr hlen hp hfive
  cases hv : (sliceSystem.applyLaneStep s l a).2.1 with
  | refuse _ => rfl
  | accept =>
    have hge := sliceLaws.law_17 s hr l a act [(pid, sig1), (pid, sig2)] hp hfive hv
    have hne : (sliceSystem.laneGov s l).owners ≠ [] := by
      intro hem; rw [hem] at hlen; simp at hlen
    have hvg := sliceLaws.law_18 s hr l hne
    have hvw : voiceWeight (sliceSystem.laneGov s l) [pid, pid] =
        ownerWeight (sliceSystem.laneGov s l) pid := by
      unfold voiceWeight
      have he : [pid, pid].eraseDups = [pid] := by
        rw [List.eraseDups_cons]; simp
      rw [he]; simp
    have hlt : ownerWeight (sliceSystem.laneGov s l) pid < (sliceSystem.laneGov s l).threshold := by
      unfold ownerWeight
      cases hf : (sliceSystem.laneGov s l).owners.find? (fun x => x.1 == pid) with
      | none => exact hvg.2.2.1
      | some x =>
        have hmem := List.mem_of_find?_eq_some hf
        exact hvg.2.2.2.2.1 hlen x hmem
    simp only [List.map_cons, List.map_nil] at hge
    rw [hvw] at hge
    omega

theorem slice_a3 : Attack_BorrowToGiveLaundering sliceSystem :=
  fun s l a spec usedPid hr hp hup hk hsg =>
    (sliceLaws.law_25).2.1 s hr l a spec usedPid hp hup hk hsg

theorem slice_a4 : Attack_BorrowEndsLender sliceSystem :=
  fun s l a usedPid parPid hr hp hup hk hpar =>
    (sliceLaws.law_25).2.2.2 s hr l a usedPid parPid hp hup hk (Or.inr hpar)

theorem slice_a5 : Attack_WriteOnlyOracle sliceSystem :=
  ⟨fun s l a p e k rv tid hr hns hp => (sliceLaws.law_39).1 s hr l a p e k rv tid hp hns,
   fun s l p a_sec a_probe hr hns hne hu1 hu2 hp1 hp2 =>
     (sliceLaws.law_13).2 s hr l p p a_sec a_probe hp1 hp2 (Or.inr ⟨hns, hne, hu1, hu2⟩)
       (by cases a_probe.raw.payload with
           | writeFact _ _ _ _ rep => cases rep <;> simp [hns]
           | _ => exact hns)⟩

theorem slice_a6 : Attack_CrossPartQuotaProbe sliceSystem :=
  fun s l pA pB aSec who hr hne hp =>
    sliceLaws.law_43 s hr l aSec pB pA who hne.symm hp

theorem slice_a7 : Attack_ReactionUnreleasedLeak sliceSystem := by
  intro s l rid trigger emitted pSrc hr hnoRel hsrc hstep
  have h45 := (sliceLaws.law_45).1 s hr l rid trigger emitted hstep
  rw [hsrc] at h45
  cases hpl : emitted.raw.payload <;>
    simp only [hpl, ActPayload.targetPart?, hnoRel, List.not_mem_nil,
               false_and, exists_false, or_false] at h45 ⊢ <;>
    exact h45

theorem slice_a8 : Attack_CrossPartBlobProbe sliceSystem := by
  intro s u l p d hr hns
  cases hb : sliceSystem.blobRead s u l p d with
  | none => rfl
  | some bs =>
    have hsee := (sliceLaws.law_46).2 s hr u l p d (by simp [hb])
    rw [hns] at hsee; cases hsee

theorem slice_a9 : Attack_ByteLimitRamBomb sliceSystem :=
  fun s l a hr _ hbytes => sliceLaws.law_49 s hr l a (Or.inr hbytes)

theorem slice_a10 : Attack_CauseChainBomb sliceSystem :=
  fun s l a c hr hc hgt => (sliceLaws.law_44).2.1 s hr l a c hc hgt

/-- W-11: Unauthenticated `registerKey` blocked. -/
theorem slice_a11 : Attack_UnauthRegisterKey sliceSystem := by
  intro (s : WorldState) l a targetOwner k _ hp hne hnotOwn
  change (shellJudge sliceMechanisms a.edition (getLane s l)
    (shellBasePolicyAt sliceMechanisms s a.basePt) a).isAccept = false
  unfold shellJudge
  cases sliceMechanisms.checkPre (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
  | refuse _ => rfl
  | accept =>
    rw [hp]; dsimp only; rw [sm_judgeRegKey]; unfold sliceJudgeRegKey
    have hb1 : (a.raw.sender == .person targetOwner) = false := beq_false_of_ne hne
    have hb2 : partyIsOwner (readGovFiber (getLane s l)).gov a.raw.sender = false := hnotOwn
    simp [hb1, hb2, Verdict.isAccept]

/-- W-12: Unchallenged or premature `removeSilent` blocked. -/
theorem slice_a12 : Attack_UnchallengedOrEarlyRemoveSilent sliceSystem := by
  intro (s : WorldState) l a target projT voices hr hp hnoChal
  cases hv : (sliceSystem.applyLaneStep s l a).2.1 with
  | refuse _ => rfl
  | accept =>
    exfalso; apply hnoChal
    change shellJudge sliceMechanisms a.edition (getLane s l)
      (shellBasePolicyAt sliceMechanisms s a.basePt) a = .accept at hv
    unfold shellJudge at hv
    cases hpre : sliceMechanisms.checkPre (getLane s l)
        (shellBasePolicyAt sliceMechanisms s a.basePt).activeVerifiers a with
    | refuse _ => rw [hpre] at hv; cases hv
    | accept =>
      rw [hpre, hp] at hv; dsimp only at hv; rw [sm_judgeGov] at hv
      have hmat : hasMatureChallengeB (readGovFiber (getLane s l)).challenges
          target (readGovFiber (getLane s l)).gov.silence.timeout a.time = true := by
        cases hl : (getLane s l).lane with
        | zero =>
          rw [hl] at hv; dsimp only at hv; unfold sliceJudgeGov at hv; dsimp only at hv
          split at hv
          · rename_i hc; simp only [Bool.and_eq_true] at hc; exact hc.1.2
          · cases hv
        | succ _ =>
          rw [hl] at hv; dsimp only at hv; unfold sliceJudgeGov at hv; dsimp only at hv
          split at hv
          · rename_i hc; simp only [Bool.and_eq_true] at hc; exact hc.1.2
          · cases hv
      unfold hasMatureChallengeB at hmat
      rcases List.any_eq_true.mp hmat with ⟨⟨tgt0, t0⟩, hmem, hcond⟩
      simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at hcond
      rcases hcond with ⟨rfl, hge⟩
      rcases reachable_challengesInv hr l tgt0 t0 hmem with ⟨pre, e_c, suf, hlog, hacc, hchal, htime, hnohb⟩
      exact ⟨pre, e_c, suf, hlog, hacc, hchal, by rw [htime]; exact hge, hnohb⟩

theorem sliceAttacks : AllAntiAttacks sliceSystem where
  a_sybil_2step_owner_inflation         := slice_a1
  a_multikey_solo_coup                  := slice_a2
  a_borrow_to_give_laundering           := slice_a3
  a_borrow_ends_lender                  := slice_a4
  a_write_only_oracle                   := slice_a5
  a_cross_part_quota_probe              := slice_a6
  a_reaction_unreleased_leak            := slice_a7
  a_cross_part_blob_probe               := slice_a8
  a_byte_limit_ram_bomb                 := slice_a9
  a_cause_chain_bomb                    := slice_a10
  a_unauth_register_key                 := slice_a11
  a_unchallenged_or_early_remove_silent := slice_a12

/-! ===========================================================================
    SECTION 9 — LEVEL-3 CERTS, REFUSAL NECESSITY (`T_nec`) & IRREDUCIBILITY
    =========================================================================== -/

/-- Exact 12 machine-checked Level-3 parametric shell theorems (`∀ p : SliceParams, Law_i (sliceShell p)`). -/
def sliceLevel3Certs (i : Fin 51) : OptProof (∀ p : SliceParams, lawByIdx i (sliceShell p)) :=
  if h : i.val = 0  then .some (fun p => by simp only [lawByIdx, h]; exact level3_law_1 p)
  else if h : i.val = 1  then .some (fun p => by simp only [lawByIdx, h]; exact level3_law_2 p)
  else if h : i.val = 2  then .some (fun p => by simp only [lawByIdx, h]; exact level3_law_3 p)
  else if h : i.val = 3  then .some (fun p => by simp only [lawByIdx, h]; exact level3_law_4 p)
  else if h : i.val = 4  then .some (fun p => by simp only [lawByIdx, h]; exact level3_law_5 p)
  else if h : i.val = 5  then .some (fun p => by simp only [lawByIdx, h]; exact level3_law_6 p)
  else if h : i.val = 7  then .some (fun p => by simp only [lawByIdx, h]; exact level3_law_8 p)
  else if h : i.val = 30 then .some (fun p => by simp only [lawByIdx, h]; exact level3_law_31 p)
  else if h : i.val = 40 then .some (fun p => by simp only [lawByIdx, h]; exact level3_law_41 p)
  else if h : i.val = 46 then .some (fun p => by simp only [lawByIdx, h]; exact level3_law_47 p)
  else if h : i.val = 47 then .some (fun p => by simp only [lawByIdx, h]; exact level3_law_48 p)
  else if h : i.val = 50 then .some (fun p => by simp only [lawByIdx, h]; exact level3_law_51 p)
  else .none

/-! #### 9.1 Single-Branch Refusal-Necessity Certificates (`RefusalCert`, `T_nec`) -/

/-- Surgical single-branch relaxation: replaces ONLY the single named refusal
    code `code` with `.accept`, leaving every other guard in the kernel intact! -/
private def relaxCode (code : Nat) (v : Verdict) : Verdict :=
  match v with
  | .refuse r => if r == code then .accept else .refuse r
  | .accept   => .accept

private def paramsRelaxPreCode (code : Nat) : SliceParams :=
  { sliceMechanisms with checkPre := fun ls vers a => relaxCode code (sliceCheckPre ls vers a) }

private def paramsRelaxGovCode (code : Nat) : SliceParams :=
  { sliceMechanisms with judgeGov := fun b ls bp act vs a => relaxCode code (sliceJudgeGov b ls bp act vs a) }

private def paramsRelaxLimCode (code : Nat) : SliceParams :=
  { sliceMechanisms with judgeLimits := fun ls bp lim vs => relaxCode code (sliceJudgeLimits ls bp lim vs) }

private def paramsRelaxPermCode (code : Nat) : SliceParams :=
  { sliceMechanisms with judgePerm := fun ls a op => relaxCode code (sliceJudgePerm ls a op) }

private def paramsRelaxPartCode (code : Nat) : SliceParams :=
  { sliceMechanisms with judgePart := fun ed ls bp a pt op => relaxCode code (sliceJudgePart ed ls bp a pt op) }

private def paramsRelaxRegKeyCode (code : Nat) : SliceParams :=
  { sliceMechanisms with judgeRegKey := fun ls a tgt k => relaxCode code (sliceJudgeRegKey ls a tgt k) }

private def mkRefusalCert (name : String) (lawIdx : Fin 51) (stmt : Prop)
    (h : stmt) : RefusalCert :=
  { branchName := name, violatedLaw := lawIdx, statement := stmt, proof := h }

-- 1. sliceCheckPre: code 491 (steps > max || bytes > max) → breaks Law 49
private theorem ref_491_ceilings : ¬ Law_49 (sliceShell (paramsRelaxPreCode 491)) := by
  intro h
  let a : StampedAct := { mkAct 1 1 0 0 (.person 0) .heartbeat with
    raw := { (mkAct 1 1 0 0 (.person 0) .heartbeat).raw with actSteps := 1001 } }
  have hf := h ((sliceShell (paramsRelaxPreCode 491)).deploy 0 0) (.deploy 0 0) 0 a (Or.inl (by decide))
  have ht : ((sliceShell (paramsRelaxPreCode 491)).applyLaneStep
      ((sliceShell (paramsRelaxPreCode 491)).deploy 0 0) 0 a).2.1.isAccept = true := by decide
  rw [ht] at hf; cases hf

-- 2. sliceCheckPre: code 421 (person act with cause) → breaks Law 42(b)
private theorem ref_421_personCause : ¬ Law_42 (sliceShell (paramsRelaxPreCode 421)) := by
  intro h
  let a : StampedAct := { mkAct 1 1 0 0 (.person 0) .heartbeat with cause := some ⟨0, 0, 1⟩ }
  have hnone := h.2.1 ((sliceShell (paramsRelaxPreCode 421)).deploy 0 0) (.deploy 0 0) 0 a 0 rfl (by decide)
  cases hnone

-- 3. sliceCheckPre: code 441 (cause depth > maxCauseDepth) → breaks Law 44(2)
private theorem ref_441_causeDepth : ¬ Law_44 (sliceShell (paramsRelaxPreCode 441)) := by
  intro h
  let a : StampedAct := { mkAct 1 1 0 0 (.agent 1) .heartbeat with cause := some ⟨0, 0, 9⟩ }
  have hf := h.2.1 ((sliceShell (paramsRelaxPreCode 441)).deploy 0 0) (.deploy 0 0) 0 a ⟨0, 0, 9⟩ rfl (by decide)
  have ht : ((sliceShell (paramsRelaxPreCode 441)).applyLaneStep
      ((sliceShell (paramsRelaxPreCode 441)).deploy 0 0) 0 a).2.1.isAccept = true := by decide
  rw [ht] at hf; cases hf

-- 4. sliceCheckPre: code 301 (revoked/inactive auth verifier) → breaks Law 30
private theorem ref_301_badVerifier : ¬ Law_30 (sliceShell (paramsRelaxPreCode 301)) := by
  intro h
  let auth : AuthOutcome := { person := 0, verifier := 1, basePt := 0 }
  let a : StampedAct := mkAct 1 1 0 0 (.person 0) .heartbeat (auth := some auth)
  have hf := h ((sliceShell (paramsRelaxPreCode 301)).deploy 0 0) (.deploy 0 0) 0 a auth rfl (by decide)
  have ht : ((sliceShell (paramsRelaxPreCode 301)).applyLaneStep
      ((sliceShell (paramsRelaxPreCode 301)).deploy 0 0) 0 a).2.1.isAccept = true := by decide
  rw [ht] at hf; cases hf

-- 5. sliceJudgeGov: code 171 (quorum on five ops & compound) → breaks Law 17
private theorem ref_171_govQuorum : ¬ Law_17 (sliceShell (paramsRelaxGovCode 171)) := by
  intro h
  let s0 := (sliceShell (paramsRelaxGovCode 171)).deploy 0 0
  let a := mkAct 1 1 0 0 (.person 0) (.govAct (.changeT 1) [])
  have hge := h s0 (.deploy 0 0) 0 a (.changeT 1) [] rfl rfl (by decide)
  have hlt : voiceWeight ((sliceShell (paramsRelaxGovCode 171)).laneGov s0 0) [] <
             ((sliceShell (paramsRelaxGovCode 171)).laneGov s0 0).threshold := by decide
  simp only [List.map_nil] at hge; omega

-- 6. sliceJudgeGov: code 161 (owner key & sign-in precondition) → breaks Law 16
private theorem ref_161_ownerPrecond : ¬ Law_16 (sliceShell (paramsRelaxGovCode 161)) := by
  intro h
  let s0 := (sliceShell (paramsRelaxGovCode 161)).deploy 0 0
  let a := mkAct 1 1 0 0 (.person 0) (.govAct (.addOwner 1 1) [(0, some (mkSig 0))])
  let s1 := ((sliceShell (paramsRelaxGovCode 161)).applyLaneStep s0 0 a).1
  have hr1 : Reachable (sliceShell (paramsRelaxGovCode 161)) s1 := (Reachable.deploy 0 0).laneStep 0 a (by decide)
  have hmem : (1, 1) ∈ ((sliceShell (paramsRelaxGovCode 161)).laneGov s1 0).owners := by
    change (1, 1) ∈ [(0, 1), (1, 1)]; exact List.mem_cons_of_mem _ (List.mem_cons_self ..)
  have hsig := (h s1 hr1 0 1 1 hmem).2 (by decide)
  have hfalse : (sliceShell (paramsRelaxGovCode 161)).hasSignedIn s1 1 = false := by decide
  rw [hfalse] at hsig; cases hsig

-- 7. sliceJudgeGov: code 181 (validGovB invariant on five ops) → breaks Law 18
private theorem ref_181_validGov : ¬ Law_18 (sliceShell (paramsRelaxGovCode 181)) := by
  intro h
  let s0 := (sliceShell (paramsRelaxGovCode 181)).deploy 0 0
  let a := mkAct 1 1 0 0 (.person 0) (.govAct (.changeT 99) [(0, some (mkSig 0))])
  let s1 := ((sliceShell (paramsRelaxGovCode 181)).applyLaneStep s0 0 a).1
  have hr1 : Reachable (sliceShell (paramsRelaxGovCode 181)) s1 := (Reachable.deploy 0 0).laneStep 0 a (by decide)
  have hvg := h s1 hr1 0 (by decide)
  have hbad : totalWeight ((sliceShell (paramsRelaxGovCode 181)).laneGov s1 0).owners <
              ((sliceShell (paramsRelaxGovCode 181)).laneGov s1 0).threshold := by decide
  have hge := hvg.2.2.2.1; omega

-- 8. sliceJudgeGov: code 211 (setSilence requires quorum) → breaks Law 21(b)
private theorem ref_211_setSilenceQuorum : ¬ Law_21 (sliceShell (paramsRelaxGovCode 211)) := by
  intro h
  let s0 := (sliceShell (paramsRelaxGovCode 211)).deploy 0 0
  let cfg : SilenceCfg := { enabled := true, timeout := 10 }
  let a := mkAct 1 1 0 0 (.person 0) (.govAct (.setSilence cfg) [])
  have hge := h.2.1 s0 (.deploy 0 0) 0 a cfg [] rfl (by decide)
  have hlt : voiceWeight ((sliceShell (paramsRelaxGovCode 211)).laneGov s0 0) [] <
             ((sliceShell (paramsRelaxGovCode 211)).laneGov s0 0).threshold := by decide
  simp only [List.map_nil] at hge; omega

-- 9. sliceJudgeGov: code 213 (removeSilent requires silence enabled & challenge & validGov) → breaks Law 21(c)
private theorem ref_213_removeSilent : ¬ Law_21 (sliceShell (paramsRelaxGovCode 213)) := by
  intro h
  let s0 := (sliceShell (paramsRelaxGovCode 213)).deploy 0 0
  let a := mkAct 1 1 0 0 (.person 0) (.govAct (.removeSilent 0 1) [])
  have hen := (h.2.2 s0 (.deploy 0 0) 0 a 0 1 [] rfl (by decide)).1
  have hf : ((sliceShell (paramsRelaxGovCode 213)).laneGov s0 0).silence.enabled = false := by decide
  rw [hf] at hen; cases hen

-- 10. sliceJudgeGov: code 101 (updateBaseRules refused on non-base lanes) → breaks Law 10(1)
private theorem ref_101_baseRuleNonBase : ¬ Law_10 (sliceShell (paramsRelaxGovCode 101)) := by
  intro h
  let s0 := (sliceShell (paramsRelaxGovCode 101)).deploy 0 0
  let a := mkAct 1 1 0 0 (.person 0) (.govAct (.updateBaseRules 0 1 [.halt] true) [])
  have hf := (h s0 (.deploy 0 0) 1 a 0 1 [.halt] [] rfl).1 (by decide)
  have ht : ((sliceShell (paramsRelaxGovCode 101)).applyLaneStep s0 1 a).2.1.isAccept = true := by decide
  rw [ht] at hf; cases hf

-- 11. sliceJudgeGov: code 103 (updateBaseRules widening refused on base) → breaks Law 10(2)
private theorem ref_103_baseRuleWiden : ¬ Law_10 (sliceShell (paramsRelaxGovCode 103)) := by
  intro h
  let s0 := (sliceShell (paramsRelaxGovCode 103)).deploy 0 0
  let a := mkAct 1 1 0 0 (.person 0) (.govAct (.updateBaseRules 0 1 [.halt] true) [(0, some (mkSig 0))])
  have hf := (h s0 (.deploy 0 0) baseLane a 0 1 [.halt] [(0, some (mkSig 0))] rfl).2 rfl (by decide)
  have ht : ((sliceShell (paramsRelaxGovCode 103)).applyLaneStep s0 baseLane a).2.1.isAccept = true := by decide
  rw [ht] at hf; cases hf

-- 12. sliceJudgeGov: code 221 (updateBaseRules requires quorum or delegation) → breaks Law 22
private theorem ref_221_baseRuleAuth : ¬ Law_22 (sliceShell (paramsRelaxGovCode 221)) := by
  intro h
  let s0 := (sliceShell (paramsRelaxGovCode 221)).deploy 0 0
  let a := mkAct 1 1 0 0 (.person 1) (.govAct (.updateBaseRules 0 1 [.halt] false) [])
  have hor := h s0 (.deploy 0 0) a 0 1 [.halt] false [] rfl (by decide)
  rcases hor with hge | hmem
  · have hlt : voiceWeight ((sliceShell (paramsRelaxGovCode 221)).laneGov s0 baseLane) [] <
               ((sliceShell (paramsRelaxGovCode 221)).laneGov s0 baseLane).threshold := by decide
    simp only [List.map_nil] at hge; omega
  · cases hmem

-- 13. sliceJudgeLimits: code 501 (setLimits requires quorum & cap) → breaks Law 50
private theorem ref_501_setLimits : ¬ Law_50 (sliceShell (paramsRelaxLimCode 501)) := by
  intro h
  let s0 := (sliceShell (paramsRelaxLimCode 501)).deploy 0 0
  let bigLim : LaneLimits := { maxOpsPerAct := 99999, maxBytesPerAct := 99999, maxActsPerTurn := 99999, maxQuotaPerRootPart := 99999 }
  let a := mkAct 1 1 0 0 (.person 0) (.setLimits bigLim [])
  have h50 := h.1 s0 (.deploy 0 0) 0 a bigLim [] rfl (by decide)
  have hlt : voiceWeight ((sliceShell (paramsRelaxLimCode 501)).laneGov s0 0) [] <
             ((sliceShell (paramsRelaxLimCode 501)).laneGov s0 0).threshold := by decide
  have hge := h50.1; simp only [List.map_nil] at hge; omega

-- 14. sliceJudgePerm: code 241 (permLaneOf partition check) → breaks Law 25(b) via cross-lane permId shadow
private theorem ref_241_permLanePartition : ¬ Law_25 (sliceShell (paramsRelaxPermCode 241)) := by
  intro h
  let S := sliceShell (paramsRelaxPermCode 241)
  let s0 := S.deploy 0 0
  let sp0 : GrantSpec := { permId := 256, kind := .give, fromPerm := none, giver := .person 0,
                           holder := .person 1, part := 0, rights := [.see] }
  let a1 := mkAct 1 1 0 0 (.person 0) (.grantPerm sp0)
  let s1 := (S.applyLaneStep s0 1 a1).1
  let sp1 : GrantSpec := { permId := 257, kind := .borrow, fromPerm := some 256, giver := .person 1,
                           holder := .person 1, part := 0, rights := [.see] }
  let a2 := mkAct 2 2 0 0 (.person 1) (.grantPerm sp1)
  let s2 := (S.applyLaneStep s1 1 a2).1
  let spShadow : GrantSpec := { permId := 257, kind := .give, fromPerm := none, giver := .person 0,
                                holder := .person 0, part := 0, rights := [.see] }
  let a3 := mkAct 3 3 0 0 (.person 0) (.grantPerm spShadow)
  let s3 := (S.applyLaneStep s2 0 a3).1
  have hr3 : Reachable S s3 :=
    (((Reachable.deploy 0 0).laneStep 1 a1 (by decide)).laneStep 1 a2 (by decide)).laneStep 0 a3 (by decide)
  let spBad : GrantSpec := { permId := 1, kind := .give, fromPerm := none, giver := .person 0,
                             holder := .person 2, part := 0, rights := [.see] }
  let aBad := mkAct 4 4 0 0 (.person 0) (.grantPerm spBad) (usedPerm := some 257)
  have hf := h.2.1 s3 hr3 0 aBad spBad 257 rfl rfl (by decide) rfl
  have ht : (S.applyLaneStep s3 0 aBad).2.1.isAccept = true := by decide
  rw [ht] at hf; cases hf

-- 15. sliceJudgePerm: code 242 (duplicate permId) → breaks Law 29 (write-only duplicate grants see!)
private theorem ref_242_dupPermId : ¬ Law_29 (sliceShell (paramsRelaxPermCode 242)) := by
  intro h
  let S := sliceShell (paramsRelaxPermCode 242)
  let s0 := S.deploy 0 0
  let sp1 : GrantSpec := { permId := 0, kind := .give, fromPerm := none, giver := .person 0,
                           holder := .person 1, part := 0, rights := [.see, .write] }
  let a1 := mkAct 1 1 0 0 (.person 0) (.grantPerm sp1)
  let s1 := (S.applyLaneStep s0 0 a1).1
  have hr1 : Reachable S s1 := (Reachable.deploy 0 0).laneStep 0 a1 (by decide)
  let sp2 : GrantSpec := { permId := 0, kind := .give, fromPerm := none, giver := .person 0,
                           holder := .person 2, part := 0, rights := [.write] }
  let a2 := mkAct 2 2 0 0 (.person 0) (.grantPerm sp2)
  have hf := (h s1 hr1 0 a2 sp2 rfl (by decide)).1 rfl (by decide)
  have ht : S.canSee (S.applyLaneStep s1 0 a2).1 (.person 2) 0 0 = true := by decide
  rw [ht] at hf; cases hf

-- 16. sliceJudgePerm: code 231 (system cannot hold a permission) → breaks Law 23(b)(1)
private theorem ref_231_systemHolder : ¬ Law_23 (sliceShell (paramsRelaxPermCode 231)) := by
  intro h
  let S := sliceShell (paramsRelaxPermCode 231)
  let s0 := S.deploy 0 0
  let sp : GrantSpec := { permId := 0, kind := .give, fromPerm := none, giver := .person 0,
                          holder := .system, part := 0, rights := [.see] }
  let a := mkAct 1 1 0 0 (.person 0) (.grantPerm sp)
  let s1 := (S.applyLaneStep s0 0 a).1
  have hr1 : Reachable S s1 := (Reachable.deploy 0 0).laneStep 0 a (by decide)
  have hne := (h.2 s1 hr1).1 0 (by decide)
  have heq : S.permHolder s1 0 = some .system := by decide
  exact hne heq

-- 17. sliceJudgePerm: code 243 (spec.giver must equal sender) → breaks Law 24(1)
private theorem ref_243_giverEqSender : ¬ Law_24 (sliceShell (paramsRelaxPermCode 243)) := by
  intro h
  let S := sliceShell (paramsRelaxPermCode 243)
  let s0 := S.deploy 0 0
  let sp : GrantSpec := { permId := 0, kind := .give, fromPerm := none, giver := .person 0,
                          holder := .person 2, part := 0, rights := [.see] }
  let a := mkAct 1 1 0 0 (.person 1) (.grantPerm sp)
  have h24 := h s0 (.deploy 0 0) 0 a sp rfl (by decide)
  have hneq : sp.giver ≠ a.raw.sender := by decide
  exact hneq h24.1

-- 18. sliceJudgePerm: code 244 (giver must hold every granted right) → breaks Law 24(2)
private theorem ref_244_giverRights : ¬ Law_24 (sliceShell (paramsRelaxPermCode 244)) := by
  intro h
  let S := sliceShell (paramsRelaxPermCode 244)
  let s0 := S.deploy 0 0
  let sp : GrantSpec := { permId := 0, kind := .give, fromPerm := none, giver := .person 1,
                          holder := .person 2, part := 0, rights := [.see] }
  let a := mkAct 1 1 0 0 (.person 1) (.grantPerm sp)
  have h24 := h s0 (.deploy 0 0) 0 a sp rfl (by decide)
  have hsee : S.canSee s0 sp.giver 0 sp.part = true := h24.2 .see (List.mem_cons_self ..)
  have hf : S.canSee s0 (.person 1) 0 0 = false := by decide
  rw [hf] at hsee; cases hsee

-- 19. sliceJudgePerm: code 251 (only person can receive give) → breaks Law 25(a)
private theorem ref_251_giveNonPerson : ¬ Law_25 (sliceShell (paramsRelaxPermCode 251)) := by
  intro h
  let S := sliceShell (paramsRelaxPermCode 251)
  let s0 := S.deploy 0 0
  let sp : GrantSpec := { permId := 0, kind := .give, fromPerm := none, giver := .person 0,
                          holder := .agent 1, part := 0, rights := [.see] }
  let a := mkAct 1 1 0 0 (.person 0) (.grantPerm sp)
  have h25 := h.1 s0 (.deploy 0 0) 0 a sp rfl rfl (by decide)
  have ht : (S.applyLaneStep s0 0 a).2.1.isAccept = true := by decide
  rw [ht] at h25; cases h25

-- 20. sliceJudgePerm: code 252 (borrower cannot launder borrow into give) → breaks Law 25(b)
private theorem ref_252_borrowLaunder : ¬ Law_25 (sliceShell (paramsRelaxPermCode 252)) := by
  intro h
  let S := sliceShell (paramsRelaxPermCode 252)
  let s0 := S.deploy 0 0
  let sp0 : GrantSpec := { permId := 0, kind := .give, fromPerm := none, giver := .person 0,
                           holder := .person 1, part := 0, rights := [.see] }
  let a1 := mkAct 1 1 0 0 (.person 0) (.grantPerm sp0)
  let s1 := (S.applyLaneStep s0 0 a1).1
  let sp1 : GrantSpec := { permId := 1, kind := .borrow, fromPerm := some 0, giver := .person 1,
                           holder := .person 2, part := 0, rights := [.see] }
  let a2 := mkAct 2 2 0 0 (.person 1) (.grantPerm sp1)
  let s2 := (S.applyLaneStep s1 0 a2).1
  have hr2 : Reachable S s2 := ((Reachable.deploy 0 0).laneStep 0 a1 (by decide)).laneStep 0 a2 (by decide)
  let spBad : GrantSpec := { permId := 2, kind := .give, fromPerm := none, giver := .person 2,
                             holder := .person 3, part := 0, rights := [.see] }
  let aBad := mkAct 3 3 0 0 (.person 2) (.grantPerm spBad) (usedPerm := some 1)
  have hf := h.2.1 s2 hr2 0 aBad spBad 1 rfl rfl (by decide) rfl
  have ht : (S.applyLaneStep s2 0 aBad).2.1.isAccept = true := by decide
  rw [ht] at hf; cases hf

-- 21. sliceJudgePerm: code 255 (borrow cannot revoke itself or parent) → breaks Law 25(d)
private theorem ref_255_borrowEndsLender : ¬ Law_25 (sliceShell (paramsRelaxPermCode 255)) := by
  intro h
  let S := sliceShell (paramsRelaxPermCode 255)
  let s0 := S.deploy 0 0
  let sp0 : GrantSpec := { permId := 0, kind := .give, fromPerm := none, giver := .person 0,
                           holder := .person 1, part := 0, rights := [.see] }
  let a1 := mkAct 1 1 0 0 (.person 0) (.grantPerm sp0)
  let s1 := (S.applyLaneStep s0 0 a1).1
  let sp1 : GrantSpec := { permId := 1, kind := .borrow, fromPerm := some 0, giver := .person 1,
                           holder := .person 0, part := 0, rights := [.see] }
  let a2 := mkAct 2 2 0 0 (.person 1) (.grantPerm sp1)
  let s2 := (S.applyLaneStep s1 0 a2).1
  have hr2 : Reachable S s2 := ((Reachable.deploy 0 0).laneStep 0 a1 (by decide)).laneStep 0 a2 (by decide)
  let aRev := mkAct 3 3 0 0 (.person 0) (.revokePerm 0) (usedPerm := some 1)
  have hf := h.2.2.2 s2 hr2 0 aRev 1 0 rfl rfl (by decide) (Or.inr (by decide))
  have ht : (S.applyLaneStep s2 0 aRev).2.1.isAccept = true := by decide
  rw [ht] at hf; cases hf

-- 23. sliceJudgePart: code 201 (closed lane refuses writes) → breaks Law 20(2)(a)
private theorem ref_201_closedWrite : ¬ Law_20 (sliceShell (paramsRelaxPartCode 201)) := by
  intro h
  let S := sliceShell (paramsRelaxPartCode 201)
  let s0 := S.deploy 0 0
  let aClose := mkAct 1 1 0 0 (.person 0) (.govAct .closeLane [(0, none)])
  let s1 := (S.applyLaneStep s0 1 aClose).1
  have hr1 : Reachable S s1 := (Reachable.deploy 0 0).laneStep 1 aClose (by decide)
  let aWrite := mkAct 2 2 0 0 (.person 0) (.writeFact 0 1 1 (.value (.nat 1)) none)
  have hf := (h.2 s1 hr1 1 (by decide)).1 aWrite 0 (by decide)
  have ht : (S.applyLaneStep s1 1 aWrite).2.1.isAccept = true := by decide
  rw [ht] at hf; cases hf

-- 24. sliceJudgePart: code 391 (:replaces requires :see) → breaks Law 39(1)
private theorem ref_391_replacesWithoutSee : ¬ Law_39 (sliceShell (paramsRelaxPartCode 391)) := by
  intro h
  let S := sliceShell (paramsRelaxPartCode 391)
  let s0 := S.deploy 0 0
  let spW : GrantSpec := { permId := 0, kind := .give, fromPerm := none, giver := .person 0,
                           holder := .person 1, part := 0, rights := [.write] }
  let a1 := mkAct 1 1 0 0 (.person 0) (.grantPerm spW)
  let s1 := (S.applyLaneStep s0 0 a1).1
  let aSeed := mkAct 2 2 0 0 (.person 0) (.writeFact 0 1 1 (.value (.nat 1)) none)
  let s2 := (S.applyLaneStep s1 0 aSeed).1
  have hr2 : Reachable S s2 := ((Reachable.deploy 0 0).laneStep 0 a1 (by decide)).laneStep 0 aSeed (by decide)
  let aRep := mkAct 3 3 0 0 (.person 1) (.writeFact 0 1 1 (.value (.nat 2)) (some 2))
  have hf := h.1 s2 hr2 0 aRep 0 1 1 (.value (.nat 2)) 2 rfl (by decide)
  have ht : (S.applyLaneStep s2 0 aRep).2.1.isAccept = true := by decide
  rw [ht] at hf; cases hf

-- 25. sliceJudgePart: code 151 (callOutResult requires prior callOutIntent) → breaks Law 15
private theorem ref_151_callOutNoIntent : ¬ Law_15 (sliceShell (paramsRelaxPartCode 151)) := by
  intro h
  let S := sliceShell (paramsRelaxPartCode 151)
  let s0 := S.deploy 0 0
  let a := mkAct 1 1 0 0 (.person 0) (.callOutResult 0 77 (.nat 1))
  have hi := h s0 (.deploy 0 0) 0 a 0 77 (.nat 1) rfl (by decide)
  rcases hi with ⟨e, hmem, _⟩
  cases hmem

def sliceRefusalCerts : List RefusalCert :=
  [ mkRefusalCert "pre_491_ceilings"       ⟨48, by decide⟩ (¬ Law_49 (sliceShell (paramsRelaxPreCode 491)))  ref_491_ceilings
  , mkRefusalCert "pre_421_personNoCause"  ⟨41, by decide⟩ (¬ Law_42 (sliceShell (paramsRelaxPreCode 421)))  ref_421_personCause
  , mkRefusalCert "pre_441_maxCauseDepth"  ⟨43, by decide⟩ (¬ Law_44 (sliceShell (paramsRelaxPreCode 441)))  ref_441_causeDepth
  , mkRefusalCert "pre_301_activeVerifier" ⟨29, by decide⟩ (¬ Law_30 (sliceShell (paramsRelaxPreCode 301)))  ref_301_badVerifier
  , mkRefusalCert "gov_171_quorum"         ⟨16, by decide⟩ (¬ Law_17 (sliceShell (paramsRelaxGovCode 171)))  ref_171_govQuorum
  , mkRefusalCert "gov_161_ownerPrecond"   ⟨15, by decide⟩ (¬ Law_16 (sliceShell (paramsRelaxGovCode 161)))  ref_161_ownerPrecond
  , mkRefusalCert "gov_181_validGov"       ⟨17, by decide⟩ (¬ Law_18 (sliceShell (paramsRelaxGovCode 181)))  ref_181_validGov
  , mkRefusalCert "gov_211_setSilenceQ"    ⟨20, by decide⟩ (¬ Law_21 (sliceShell (paramsRelaxGovCode 211)))  ref_211_setSilenceQuorum
  , mkRefusalCert "gov_213_removeSilent"   ⟨20, by decide⟩ (¬ Law_21 (sliceShell (paramsRelaxGovCode 213)))  ref_213_removeSilent
  , mkRefusalCert "gov_101_baseRuleNonBase" ⟨9, by decide⟩ (¬ Law_10 (sliceShell (paramsRelaxGovCode 101)))  ref_101_baseRuleNonBase
  , mkRefusalCert "gov_103_baseRuleWiden"  ⟨9,  by decide⟩ (¬ Law_10 (sliceShell (paramsRelaxGovCode 103)))  ref_103_baseRuleWiden
  , mkRefusalCert "gov_221_baseRuleAuth"   ⟨21, by decide⟩ (¬ Law_22 (sliceShell (paramsRelaxGovCode 221)))  ref_221_baseRuleAuth
  , mkRefusalCert "lim_501_quorumAndCap"   ⟨49, by decide⟩ (¬ Law_50 (sliceShell (paramsRelaxLimCode 501)))  ref_501_setLimits
  , mkRefusalCert "perm_241_lanePartition" ⟨24, by decide⟩ (¬ Law_25 (sliceShell (paramsRelaxPermCode 241))) ref_241_permLanePartition
  , mkRefusalCert "perm_242_dupPermId"     ⟨28, by decide⟩ (¬ Law_29 (sliceShell (paramsRelaxPermCode 242))) ref_242_dupPermId
  , mkRefusalCert "perm_231_noSystemHolder" ⟨22, by decide⟩ (¬ Law_23 (sliceShell (paramsRelaxPermCode 231))) ref_231_systemHolder
  , mkRefusalCert "perm_243_giverEqSender" ⟨23, by decide⟩ (¬ Law_24 (sliceShell (paramsRelaxPermCode 243))) ref_243_giverEqSender
  , mkRefusalCert "perm_244_giverRights"   ⟨23, by decide⟩ (¬ Law_24 (sliceShell (paramsRelaxPermCode 244))) ref_244_giverRights
  , mkRefusalCert "perm_251_giveOnlyPerson" ⟨24, by decide⟩ (¬ Law_25 (sliceShell (paramsRelaxPermCode 251))) ref_251_giveNonPerson
  , mkRefusalCert "perm_252_borrowLaunder" ⟨24, by decide⟩ (¬ Law_25 (sliceShell (paramsRelaxPermCode 252))) ref_252_borrowLaunder
  , mkRefusalCert "perm_255_borrowEndsLend" ⟨24, by decide⟩ (¬ Law_25 (sliceShell (paramsRelaxPermCode 255))) ref_255_borrowEndsLender
  , mkRefusalCert "part_201_closedLane"    ⟨19, by decide⟩ (¬ Law_20 (sliceShell (paramsRelaxPartCode 201))) ref_201_closedWrite
  , mkRefusalCert "part_391_replacesSee"   ⟨38, by decide⟩ (¬ Law_39 (sliceShell (paramsRelaxPartCode 391))) ref_391_replacesWithoutSee
  , mkRefusalCert "part_151_callOutIntent" ⟨14, by decide⟩ (¬ Law_15 (sliceShell (paramsRelaxPartCode 151))) ref_151_callOutNoIntent
  ]

/-! #### 9.2 Mechanism Irreducibility Certificates (`IrredCert`) -/

private def paramsAblateOverlay : SliceParams :=
  { sliceMechanisms with readPartGate := fun child parOpt u pt idx =>
      if !(sliceCanRight child u pt .see) then none
      else match parOpt with
        | none     => some (sliceReadPartFiber child pt idx)
        | some par =>
            if sliceCanRight par u pt .see then some (sliceReadPartFiber par pt idx)
            else some (sliceReadPartFiber child pt idx) }

private theorem irred_overlay_law38 : ¬ Law_38 (sliceShell paramsAblateOverlay) := by
  intro h
  let s0 := (sliceShell paramsAblateOverlay).deploy 0 0
  let aParHide := mkAct 1 1 0 0 (.person 0) (.writeFact 0 1 1 .hide none)
  let sA := ((sliceShell paramsAblateOverlay).applyLaneStep s0 1 aParHide).1
  have hrA : Reachable (sliceShell paramsAblateOverlay) sA := (Reachable.deploy 0 0).laneStep 1 aParHide (by decide)
  let aParVal := mkAct 2 2 0 0 (.person 0) (.writeFact 0 1 1 (.value (.nat 7)) none)
  have h38 := h sA hrA (.person 0) 2 1 0 1 1 aParVal (.nat 7) rfl (by decide) (by decide) rfl
    ⟨{ rows := [(1, 1, .hide)], basedOns := [(1, none)], indexStale := [] }, by decide, List.mem_cons_self ..⟩
  rcases h38 with ⟨rd', hrd', hmem⟩
  have heq : (sliceShell paramsAblateOverlay).readPart ((sliceShell paramsAblateOverlay).applyLaneStep sA 1 aParVal).1
               (.person 0) 2 0 none =
             some { rows := [(1, 1, .value (.nat 7))], basedOns := [(1, none), (2, none)], indexStale := [] } := by
    decide
  rw [heq] at hrd'; injection hrd' with h'; subst h'
  rcases List.mem_cons.mp hmem with h0 | h0
  · cases h0
  · cases h0

private def paramsAblateRefusedFilter : SliceParams :=
  { sliceMechanisms with readRefusedIn := fun log _ _ aid =>
      (log.find? (fun e => e.act.actId == aid && !e.verdict.isAccept)).map LaneLogEntry.receipt }

private theorem irred_refusedAuth : ¬ Law_40 (sliceShell paramsAblateRefusedFilter) := by
  intro h
  let s0 := (sliceShell paramsAblateRefusedFilter).deploy 0 0
  let aBad := mkAct 1 1 0 0 (.person 1) (.writeFact 0 1 1 (.value (.nat 1)) none)
  let s1 := ((sliceShell paramsAblateRefusedFilter).applyLaneStep s0 0 aBad).1
  have hr1 : Reachable (sliceShell paramsAblateRefusedFilter) s1 := (Reachable.deploy 0 0).laneStep 0 aBad (by decide)
  have h40 := h.1 s1 hr1 (.person 2) 0 1
    { actId := 1, verdict := .refuse 245, sender := .person 1, part := some 0, visibleDetails := 0 } (by decide)
  rcases h40 with heq | ho
  · cases heq
  · have hf : partyIsOwner ((sliceShell paramsAblateRefusedFilter).laneGov s1 0) (.person 2) = false := by decide
    rw [hf] at ho; cases ho

private def paramsAblateIndexStale : SliceParams :=
  { sliceMechanisms with indexIsStale := fun _ _ _ => false }

private theorem irred_indexStale : ¬ Witness_StaleIndexIsolation (sliceShell paramsAblateIndexStale) := by
  intro h
  rcases h with ⟨_, _, _, _, _, _, _, _, _, _, _, _, htrue, _⟩
  cases htrue

private def paramsAblateVMBudget : SliceParams :=
  { sliceMechanisms with runVM := fun _ _ _ sb _ _ => { ok := true, output := [], stepsUsed := sb + 1, bytesUsed := 0 } }

private theorem irred_vmBudget : ¬ Law_11 (sliceShell paramsAblateVMBudget) := by
  intro h
  have hle := (h.1 0 .laneRule [] 0 0 { rows := [], basedOns := [], indexStale := [] }).1
  dsimp only [sliceShell, paramsAblateVMBudget] at hle
  omega

private theorem irred_regKeyAuth : ¬ Attack_UnauthRegisterKey (sliceShell (paramsRelaxRegKeyCode 311)) := by
  intro h
  let S := sliceShell (paramsRelaxRegKeyCode 311)
  let s0 := S.deploy 0 0
  let a := mkAct 1 1 0 0 (.person 2) (.registerKey 1 9)
  have hf := h s0 0 a 1 9 (.deploy 0 0) rfl (by decide) (by decide)
  have ht : (S.applyLaneStep s0 0 a).2.1.isAccept = true := by decide
  rw [ht] at hf; cases hf

private def paramsAblateOptInSig : SliceParams :=
  { sliceMechanisms with isOptInSig := fun _ _ => false }

private theorem irred_optInSig : ¬ Witness_OptInSigLaneEnforced (sliceShell paramsAblateOptInSig) := by
  intro h
  rcases h with ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, _, htrue, _⟩
  cases htrue

private def paramsAblateRemoveSilentChal : SliceParams :=
  paramsRelaxGovCode 213

private theorem irred_removeSilentChal : ¬ Attack_UnchallengedOrEarlyRemoveSilent (sliceShell paramsAblateRemoveSilentChal) := by
  intro h
  let S := sliceShell paramsAblateRemoveSilentChal
  let s0 := S.deploy 0 0
  let a := mkAct 1 1 0 0 (.person 0) (.govAct (.removeSilent 0 1) [])
  have hf := h s0 0 a 0 1 [] (.deploy 0 0) rfl (by
    rintro ⟨pre, e_c, suf, hlog, _⟩
    dsimp only [s0, S, sliceShell, getLog, nmGet] at hlog
    cases pre <;> cases hlog)
  have ht : (S.applyLaneStep s0 0 a).2.1.isAccept = true := by decide
  rw [ht] at hf; cases hf

def sliceIrredCerts : List IrredCert :=
  [ { mechanismName := "sliceCheckPre_ceilings",  statement := ¬ Law_49 (sliceShell (paramsRelaxPreCode 491)),  proof := ref_491_ceilings }
  , { mechanismName := "sliceJudgeGov_quorum",    statement := ¬ Law_17 (sliceShell (paramsRelaxGovCode 171)),  proof := ref_171_govQuorum }
  , { mechanismName := "sliceJudgeGov_validGov",  statement := ¬ Law_18 (sliceShell (paramsRelaxGovCode 181)),  proof := ref_181_validGov }
  , { mechanismName := "sliceJudgeLimits_cap",    statement := ¬ Law_50 (sliceShell (paramsRelaxLimCode 501)),  proof := ref_501_setLimits }
  , { mechanismName := "sliceJudgePerm_bimodal",  statement := ¬ Law_25 (sliceShell (paramsRelaxPermCode 251)), proof := ref_251_giveNonPerson }
  , { mechanismName := "sliceJudgePart_replaces", statement := ¬ Law_39 (sliceShell (paramsRelaxPartCode 391)), proof := ref_391_replacesWithoutSee }
  , { mechanismName := "sliceOverlayRead_3state", statement := ¬ Law_38 (sliceShell paramsAblateOverlay), proof := irred_overlay_law38 }
  , { mechanismName := "sliceReadRefusedIn_auth", statement := ¬ Law_40 (sliceShell paramsAblateRefusedFilter), proof := irred_refusedAuth }
  , { mechanismName := "sliceIndexIsStale_fold",  statement := ¬ Witness_StaleIndexIsolation (sliceShell paramsAblateIndexStale), proof := irred_indexStale }
  , { mechanismName := "sliceRunVM_metered",      statement := ¬ Law_11 (sliceShell paramsAblateVMBudget), proof := irred_vmBudget }
  , { mechanismName := "sliceJudgeRegKey_auth",   statement := ¬ Attack_UnauthRegisterKey (sliceShell (paramsRelaxRegKeyCode 311)), proof := irred_regKeyAuth }
  , { mechanismName := "sliceIsOptInSig_live",    statement := ¬ Witness_OptInSigLaneEnforced (sliceShell paramsAblateOptInSig), proof := irred_optInSig }
  , { mechanismName := "sliceRemoveSilent_chal",  statement := ¬ Attack_UnchallengedOrEarlyRemoveSilent (sliceShell paramsAblateRemoveSilentChal), proof := irred_removeSilentChal }
  ]

/-! ===========================================================================
    SECTION 10 — CANDIDATE SUBMISSION & COURTROOM AUDIT (`#judge_candidate`)
    =========================================================================== -/

def sliceCandidate : W1Candidate where
  name         := "SliceCoalgebra (Universal View-Functor / Pure Log-Reading Machine)"
  ShellParams  := SliceParams
  shell        := sliceShell
  mechanisms   := sliceMechanisms
  system       := sliceSystem
  h_system_eq  := rfl
  laws         := sliceLaws
  witnesses    := sliceWitnesses
  attacks      := sliceAttacks
  level3Certs  := sliceLevel3Certs
  refusalTotal := 41
  refusalCerts := sliceRefusalCerts
  irredCerts   := sliceIrredCerts

end Waist1.Candidates.SliceCoalgebra

#judge_candidate Waist1.Candidates.SliceCoalgebra.sliceCandidate


