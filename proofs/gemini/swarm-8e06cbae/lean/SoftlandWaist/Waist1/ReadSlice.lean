/-
  SoftlandWaist.Waist1.ReadSlice
  ------------------------------
  Waist-1 Line 4 Read Slice, Non-Interference Across Parts & Lines (All 3 Leak Cases),
  `perm-epoch` Proxy-Gating Theorem (A3 / A4 / A4-bis Elimination + Negative Counterexample),
  Explicit `Release` Interface (Never 6), and Sibling Physical Seam Clearance Invariants.

  Key proved guarantees:
  1. Single-part ordinary acts + orthogonal `:see`/`:write`/`:give`/`:release` rights
     (inbox = `:write` without `:see`, zero special part kinds).
  2. Contiguous per-part `part-seq` on `Taken` acts: `Refused` acts (`S33`) change no
     state and create zero gaps; lane-global `laneStamp` is stripped from all reader views
     and `SenderAnswer`s; `visiblePartSeq` in `SenderAnswer` is exposed ONLY when the sender
     holds `:see` on `(lane, part)` (closing the write-without-see `:inbox` sequence leak!).
  3. Uniform shared clearance per `:see` part + Non-interference for ALL 3 leak cases:
     - Case 1: Visible entry pointing to a hidden part reads as `Val.nil`.
     - Case 2: Hidden-part acts, other-sender `Refused` (`S33`) acts, secret `:inbox` writes,
       and `B8` `:base/:admission` acts leave `viewer`'s projection, `partSeq`, `BasePoint`,
       and `SenderAnswer`s bit-for-bit identical.
     - Case 3: Pure validators and views over `viewer`'s authorized slice yield identical
       `(outcome, fuelUsed, bytesUsed)` across hidden-indistinguishable states.
  4. `perm-epoch` proxy gating eliminates A3 (`NONE>` ABA), A4 (post-revoke out-of-order push
     leak), and A4-bis (shared-part pre-grant leak) under arbitrary out-of-order network delivery,
     paired with an explicit negative counterexample proving naive dual-proxy leaks A4.
  5. Explicit `Release` interface (pinned `TreeDigest`, explicit sources, sink `:part | :verdict
     | :view | :egress`) preventing silent outbound network exfiltration (Never 6) and TOCTOU swaps.
  6. Sibling Physical Seam contract: back-arrow witnesses only, clearance + `perm-epoch` stream
     cuts, and erasable Call 6a vault isolation from pure `EvalMode.fold` rebuilds.
-/

import SoftlandWaist.Waist1.Types
import SoftlandWaist.Waist1.Eval

namespace SoftlandWaist.Waist1

/-! ## §1. Multi-Lane, Multi-Part Store State & Single-Part Ordinary Acts -/

/-- Single-part ordinary act targeting strictly one `(lane, part)`. -/
structure OrdinaryAct where
  actId         : ActId
  lane          : LaneId
  part          : PartId
  sender        : PrincipalId
  seenBasePoint : BasePoint
  payload       : Val
deriving DecidableEq, Repr, BEq, Inhabited

/-- Internal judged act record stored on a lane's append-only line. -/
structure RecordedEntry where
  act        : OrdinaryAct
  verdict    : Verdict
  ruleDigest : Digest
  basePoint  : BasePoint
  partSeq    : Option Nat  -- `some n` iff `verdict = .taken`; `none` iff `verdict = .refused`
  laneStamp  : Nat         -- internal lane ordering stamp; NEVER exposed to readers or senders!
deriving DecidableEq, Repr, BEq, Inhabited

/-- Public answer returned to an act's sender (`S33` raisable).
    - NEVER contains internal `laneStamp`.
    - Contains `visiblePartSeq = some n` ONLY IF `verdict = .taken` AND sender holds `:see`
      on `(lane, part)` (so write-without-see `:inbox` senders cannot observe other senders'
      inbox counts!). -/
structure SenderAnswer where
  actId          : ActId
  lane           : LaneId
  part           : PartId
  verdict        : Verdict
  ruleDigest     : Digest
  basePoint      : BasePoint
  visiblePartSeq : Option Nat
deriving DecidableEq, Repr, BEq, Inhabited

/-- Visible projection of one `Taken` entry in a part where viewer has `:see`. -/
structure VisibleEntry where
  partSeq    : Nat
  actId      : ActId
  sender     : PrincipalId
  ruleDigest : Digest
  basePoint  : BasePoint
  payload    : Val
deriving DecidableEq, Repr, BEq, Inhabited

/-- Multi-lane, multi-part Waist-1 store state. -/
structure StoreState where
  rights           : PrincipalId → LaneId → PartId → RightSet
  permEpoch        : LaneId → Nat
  entries          : LaneId → List RecordedEntry  -- chronological order (oldest first)
  basePolicySeq    : BaseId → Nat
  baseAdmissionSeq : BaseId → Nat
  currentBasePoint : BasePoint

/-- Next contiguous `part-seq` for `(lane, part)` counting ONLY `Taken` acts on `part`. -/
def StoreState.nextPartSeq (st : StoreState) (l : LaneId) (p : PartId) : Nat :=
  (st.entries l).countP (fun e => decide (e.act.part = p ∧ e.verdict = .taken))

/-- Project one `RecordedEntry` to a `SenderAnswer` for its sender (stripping `laneStamp`
    and gating `visiblePartSeq` by sender's `:see` standing!). -/
def projectSenderAnswer (rights : PrincipalId → LaneId → PartId → RightSet)
    (e : RecordedEntry) : SenderAnswer :=
  { actId          := e.act.actId
  , lane           := e.act.lane
  , part           := e.act.part
  , verdict        := e.verdict
  , ruleDigest     := e.ruleDigest
  , basePoint      := e.basePoint
  , visiblePartSeq :=
      if decide (e.verdict = .taken) && (rights e.act.sender e.act.lane e.act.part).canSee then
        e.partSeq
      else
        none }

/-- Append a judged single-part ordinary act to `st`.
    - `Taken` assigns contiguous `partSeq = some (st.nextPartSeq act.lane act.part)`.
    - `Refused` (`S33`) assigns `partSeq = none` (zero numbering gap!) and changes no rights/policy. -/
def appendJudgedAct (st : StoreState) (act : OrdinaryAct) (verdict : Verdict)
    (ruleDigest : Digest) : StoreState × SenderAnswer :=
  let pseq :=
    match verdict with
    | .taken     => some (st.nextPartSeq act.lane act.part)
    | .refused _ => none
  let entry : RecordedEntry :=
    { act        := act
    , verdict    := verdict
    , ruleDigest := ruleDigest
    , basePoint  := st.currentBasePoint
    , partSeq    := pseq
    , laneStamp  := (st.entries act.lane).length }
  let st' : StoreState :=
    { st with entries := fun l => if l = act.lane then st.entries l ++ [entry] else st.entries l }
  (st', projectSenderAnswer st.rights entry)

/-- Update `:see` (or part rights) on `(lane, part)`, atomically bumping `permEpoch lane`. -/
def updatePartRights (st : StoreState) (u : PrincipalId) (l : LaneId) (p : PartId)
    (newRights : RightSet) : StoreState :=
  { st with
    rights    := fun u' l' p' => if u' = u ∧ l' = l ∧ p' = p then newRights else st.rights u' l' p'
    permEpoch := fun l' => if l' = l then st.permEpoch l + 1 else st.permEpoch l' }

theorem updatePartRights_bumps_permEpoch (st : StoreState) (u : PrincipalId)
    (l : LaneId) (p : PartId) (r : RightSet) :
    (updatePartRights st u l p r).permEpoch l = st.permEpoch l + 1 := by
  simp [updatePartRights]

/-- Gate-stamped monotonic `base-point` advance (`B3` / Never 2):
    advancing a lane's `currentBasePoint` via `BasePoint.join` with the task's colocated
    `:base/:policy` replica ALWAYS moves forward and NEVER rolls back! -/
def advanceBasePoint (st : StoreState) (replicaPolicyBp : BasePoint) : StoreState :=
  { st with currentBasePoint := BasePoint.join st.currentBasePoint replicaPolicyBp }

theorem b3_monotonic_base_point_preserved (st : StoreState) (replicaPolicyBp : BasePoint) :
    BasePoint.le st.currentBasePoint (advanceBasePoint st replicaPolicyBp).currentBasePoint ∧
    BasePoint.le replicaPolicyBp (advanceBasePoint st replicaPolicyBp).currentBasePoint :=
  ⟨CausalPoint.le_join_left (P := BasePoint) st.currentBasePoint replicaPolicyBp,
   CausalPoint.le_join_right (P := BasePoint) st.currentBasePoint replicaPolicyBp⟩

/-! ## §2. Contiguous Per-Part `part-seq` Invariant (Non-Gapping S33 Refusals) -/

/-- Extract the list of `partSeq`s of all `Taken` entries on `(l, p)`. -/
def takenPartSeqs (entries : List RecordedEntry) (p : PartId) : List Nat :=
  entries.filterMap (fun e =>
    if e.act.part = p ∧ e.verdict = .taken then e.partSeq else none)

/-- Contiguity invariant: the `Taken` entries on every `(l, p)` carry exact contiguous
    sequence numbers `[0, 1, ..., k-1]` where `k = nextPartSeq`. -/
def PartSeqContiguous (st : StoreState) : Prop :=
  ∀ l p, takenPartSeqs (st.entries l) p = List.range (st.nextPartSeq l p)

theorem takenPartSeqs_append (xs ys : List RecordedEntry) (p : PartId) :
    takenPartSeqs (xs ++ ys) p = takenPartSeqs xs p ++ takenPartSeqs ys p := by
  unfold takenPartSeqs
  exact List.filterMap_append

/-- **Contiguous `part-seq` Theorem:**
    Appending ANY judged act (`Taken` on `p`, `Refused` on `p` [`S33`], or `Taken`/`Refused`
    on any sibling part `p' ≠ p` of the same lane!) preserves exact contiguous numbering
    `[0, 1, ..., k-1]` on EVERY `(l, p)` with zero gaps! -/
theorem appendJudgedAct_preserves_contiguity (st : StoreState) (act : OrdinaryAct)
    (verdict : Verdict) (ruleDigest : Digest)
    (hcont : PartSeqContiguous st) :
    PartSeqContiguous (appendJudgedAct st act verdict ruleDigest).1 := by
  intro l p
  unfold appendJudgedAct StoreState.nextPartSeq
  dsimp only
  by_cases hl : l = act.lane
  · subst hl
    simp only [↓reduceIte]
    rw [takenPartSeqs_append, List.countP_append]
    have hprev := hcont act.lane p
    unfold StoreState.nextPartSeq at hprev
    rw [hprev]
    cases verdict with
    | taken =>
        by_cases hp : act.part = p
        · subst hp
          simp [takenPartSeqs, List.range_succ]
        · simp [takenPartSeqs, hp]
    | refused reason =>
        simp [takenPartSeqs]
  · simp only [hl, ↓reduceIte]
    exact hcont l p

/-! ## §3. Uniform Shared Clearance per `:see` Part & All 3 Leak Cases (Non-Interference) -/

/-- Extract the visible entries of part `(l, p)` for `viewer`.
    Returns `[]` if viewer lacks `:see`; otherwise returns ONLY `Taken` entries on `p`
    with internal `laneStamp` stripped. -/
def visiblePartSlice (st : StoreState) (viewer : PrincipalId) (l : LaneId) (p : PartId) :
    List VisibleEntry :=
  if (st.rights viewer l p).canSee then
    (st.entries l).filterMap (fun e =>
      if e.act.part = p ∧ e.verdict = .taken then
        match e.partSeq with
        | some seq =>
            some { partSeq    := seq
                 , actId      := e.act.actId
                 , sender     := e.act.sender
                 , ruleDigest := e.ruleDigest
                 , basePoint  := e.basePoint
                 , payload    := e.act.payload }
        | none => none
      else none)
  else
    []

/-- **Uniform Shared Clearance per `:see` Part (Call 3 / Line 4):**
    Any two principals with `:see` on `(l, p)` observe the EXACT identical visible slice. -/
theorem uniform_shared_clearance_per_see_part (st : StoreState) (u v : PrincipalId)
    (l : LaneId) (p : PartId)
    (hu : (st.rights u l p).canSee = true)
    (hv : (st.rights v l p).canSee = true) :
    visiblePartSlice st u l p = visiblePartSlice st v l p := by
  simp [visiblePartSlice, hu, hv]

/-- All `SenderAnswer`s observable by `viewer` for acts submitted by `viewer` on lane `l`. -/
def senderAnswersFor (st : StoreState) (viewer : PrincipalId) (l : LaneId) : List SenderAnswer :=
  ((st.entries l).filter (fun e => decide (e.act.sender = viewer))).map (projectSenderAnswer st.rights)

/-- Cross-part / cross-lane item reference (for Leak Case 1: visible act naming a hidden one). -/
structure ItemRef where
  targetLane : LaneId
  targetPart : PartId
  seq        : Nat
deriving DecidableEq, Repr, BEq, Inhabited

/-- Dereference an `ItemRef` strictly through `viewer`'s authorized `visiblePartSlice`.
    Pointers to hidden items ALWAYS read as `Val.nil`. -/
def derefVisible (st : StoreState) (viewer : PrincipalId) (ref : ItemRef) : Val :=
  match (visiblePartSlice st viewer ref.targetLane ref.targetPart).find? (fun e => e.partSeq == ref.seq) with
  | some ve => ve.payload
  | none    => .nil

/-- **Leak Case 1 Non-Interference (Visible Naming Hidden):**
    If `viewer` lacks `:see` on `(ref.targetLane, ref.targetPart)`, dereferencing `ref`
    returns `Val.nil` regardless of arbitrary hidden contents in `st1` vs `st2`. -/
theorem leak_case_1_visible_naming_hidden_noninterference
    (st1 st2 : StoreState) (viewer : PrincipalId) (ref : ItemRef)
    (h1 : (st1.rights viewer ref.targetLane ref.targetPart).canSee = false)
    (h2 : (st2.rights viewer ref.targetLane ref.targetPart).canSee = false) :
    derefVisible st1 viewer ref = .nil ∧ derefVisible st2 viewer ref = .nil := by
  simp [derefVisible, visiblePartSlice, h1, h2]

/-- Low-equivalence relation: two multi-lane, multi-part states are indistinguishable to `viewer`
    iff `viewer` has identical `:see` standing, identical `BasePoint` (`:base/:policy`),
    identical visible part slices on all `:see` parts, and identical `SenderAnswer`s —
    while hidden parts, other senders' `Refused` acts (`S33`), secret `:inbox` writes,
    `B8` `:base/:admission` acts, and internal `laneStamp`s may differ arbitrarily! -/
def ViewerIndistinguishable (viewer : PrincipalId) (s1 s2 : StoreState) : Prop :=
  (∀ l p, (s1.rights viewer l p).canSee = (s2.rights viewer l p).canSee) ∧
  s1.currentBasePoint = s2.currentBasePoint ∧
  (∀ l p, visiblePartSlice s1 viewer l p = visiblePartSlice s2 viewer l p) ∧
  (∀ l, senderAnswersFor s1 viewer l = senderAnswersFor s2 viewer l)

/-- **Leak Case 2A (Hidden-Part & Cross-Part Isolation, including Write-Without-See `:inbox`):**
    Appending ANY act (`Taken` or `Refused`) by any other sender `act.sender ≠ viewer` to ANY
    part where `viewer` lacks `:see` (even on the SAME lane, e.g., `:private` or another user's
    write to `:inbox`) leaves `viewer`'s entire observable view bit-for-bit identical! -/
theorem hidden_part_act_noninterference (st : StoreState) (viewer : PrincipalId)
    (act : OrdinaryAct) (verdict : Verdict) (ruleDigest : Digest)
    (hnoSee : (st.rights viewer act.lane act.part).canSee = false)
    (hother : act.sender ≠ viewer) :
    ViewerIndistinguishable viewer st (appendJudgedAct st act verdict ruleDigest).1 := by
  refine ⟨fun _ _ => rfl, rfl, ?_, ?_⟩
  · intro l p
    unfold appendJudgedAct visiblePartSlice
    dsimp only
    by_cases hl : l = act.lane
    · subst hl
      simp only [↓reduceIte]
      by_cases hsee : (st.rights viewer act.lane p).canSee = true
      · have hpne : act.part ≠ p := by
          intro hpeq; rw [hpeq] at hnoSee; rw [hnoSee] at hsee; cases hsee
        simp [hsee, List.filterMap_append, hpne]
      · have hseef : (st.rights viewer act.lane p).canSee = false := by
          cases h : (st.rights viewer act.lane p).canSee
          · rfl
          · exact False.elim (hsee h)
        simp [hseef]
    · simp [hl]
  · intro l
    unfold appendJudgedAct senderAnswersFor
    dsimp only
    by_cases hl : l = act.lane
    · subst hl
      simp [List.filter_append, hother]
    · simp [hl]

/-- **Leak Case 2B (`S33` Non-Gapping Refusals on Visible Parts):**
    Appending ANY `Refused` act by another sender `act.sender ≠ viewer` — EVEN ON A PART THAT
    `viewer` CAN SEE! — leaves `viewer`'s visible slice, `partSeq`s, and `SenderAnswer`s
    bit-for-bit identical! -/
theorem s33_other_refused_act_noninterference (st : StoreState) (viewer : PrincipalId)
    (act : OrdinaryAct) (reason : String) (ruleDigest : Digest)
    (hother : act.sender ≠ viewer) :
    ViewerIndistinguishable viewer st (appendJudgedAct st act (.refused reason) ruleDigest).1 := by
  refine ⟨fun _ _ => rfl, rfl, ?_, ?_⟩
  · intro l p
    unfold appendJudgedAct visiblePartSlice
    dsimp only
    by_cases hl : l = act.lane
    · subst hl
      simp [List.filterMap_append]
    · simp [hl]
  · intro l
    unfold appendJudgedAct senderAnswersFor
    dsimp only
    by_cases hl : l = act.lane
    · subst hl
      simp [List.filter_append, hother]
    · simp [hl]

/-- **Leak Case 2C (`B8` `:base/:admission` Isolation from `BasePoint`):**
    Recording a `:base/:admission` act (consuming a single-use invite, advancing
    `baseAdmissionSeq` and `:base` `laneStamp` without changing `basePolicySeq`/`currentBasePoint`)
    is completely invisible to any `viewer` without `:see` on `:base/:admission`. -/
theorem b8_admission_act_noninterference (st : StoreState) (viewer : PrincipalId)
    (baseId : BaseId) (act : OrdinaryAct) (verdict : Verdict) (ruleDigest : Digest)
    (hlane : act.lane = baseId.toLaneId)
    (hpart : act.part = PartId.admission)
    (hnoSee : (st.rights viewer baseId.toLaneId PartId.admission).canSee = false)
    (hother : act.sender ≠ viewer) :
    let st1 := (appendJudgedAct st act verdict ruleDigest).1
    let st2 := { st1 with baseAdmissionSeq := fun b =>
      if b = baseId then st1.baseAdmissionSeq b + 1 else st1.baseAdmissionSeq b }
    ViewerIndistinguishable viewer st st2 := by
  have h1 := hidden_part_act_noninterference st viewer act verdict ruleDigest
    (by rw [hlane, hpart]; exact hnoSee) hother
  exact h1

/-- **Leak Case 2D (Write-Without-See `:inbox` Sender Answer Non-Interference):**
    When `alice` has write-without-see (`canSee = false`) on `(lane, :inbox)`, a secret prior
    `Taken` write by `bob` to `(lane, :inbox)` does NOT leak into `alice`'s `SenderAnswer`
    (neither via `visiblePartSeq` — which is `none` — nor via `laneStamp` — which is stripped!). -/
theorem inbox_secret_write_does_not_leak_in_sender_answer
    (st : StoreState) (alice : PrincipalId) (lane : LaneId)
    (bobAct aliceAct : OrdinaryAct) (ruleDigest : Digest)
    (halicePart : aliceAct.lane = lane ∧ aliceAct.part = PartId.inbox ∧ aliceAct.sender = alice)
    (haliceNoSee : (st.rights alice lane PartId.inbox).canSee = false) :
    let ansWithoutBob := (appendJudgedAct st aliceAct .taken ruleDigest).2
    let stAfterBob    := (appendJudgedAct st bobAct .taken ruleDigest).1
    let ansWithBob    := (appendJudgedAct stAfterBob aliceAct .taken ruleDigest).2
    ansWithoutBob = ansWithBob ∧ ansWithBob.visiblePartSeq = none := by
  rcases halicePart with ⟨hl, hp, hs⟩
  simp [appendJudgedAct, projectSenderAnswer, hl, hp, hs, haliceNoSee]

/-- **Negative Counterexample (Why Stripping `laneStamp` and Gating `:inbox` `partSeq` Is Load-Bearing):**
    A naive `SenderAnswer` that exposes `partSeq` even when sender lacks `:see` (`:inbox`)
    produces DIFFERENT answers for `alice` depending on whether `bob` secretly wrote to `:inbox`! -/
theorem naive_exposed_inbox_partseq_leaks
    (st : StoreState) (lane : LaneId)
    (bobAct aliceAct : OrdinaryAct) (ruleDigest : Digest)
    (hbob : bobAct.lane = lane ∧ bobAct.part = PartId.inbox)
    (halice : aliceAct.lane = lane ∧ aliceAct.part = PartId.inbox) :
    let naivePartSeq (s : StoreState) := s.nextPartSeq aliceAct.lane aliceAct.part
    let stAfterBob := (appendJudgedAct st bobAct .taken ruleDigest).1
    naivePartSeq stAfterBob = naivePartSeq st + 1 ∧ naivePartSeq stAfterBob ≠ naivePartSeq st := by
  rcases hbob with ⟨hbl, hbp⟩
  rcases halice with ⟨hal, hap⟩
  intro naivePartSeq stAfterBob
  have heq : naivePartSeq stAfterBob = naivePartSeq st + 1 := by
    simp [naivePartSeq, stAfterBob, appendJudgedAct, StoreState.nextPartSeq, hbl, hbp, hal, hap,
          List.countP_append]
  exact ⟨heq, by omega⟩

/-- Serialize a `VisibleEntry` into canonical `Val` data for pure evaluators (views/validators/folds). -/
def visibleEntryToVal (ve : VisibleEntry) : Val :=
  .vec [.int (Int.ofNat ve.partSeq), .str ve.actId.id, .str ve.sender.id,
        .digest ve.ruleDigest, ve.payload]

/-- Build a `PrimContext` strictly from `viewer`'s authorized `visiblePartSlice` (zero hidden peeks!). -/
def buildAuthorizedContext (st : StoreState) (viewer : PrincipalId)
    (ownLane : LaneId) (ownPart : PartId) (otherPart : PartId)
    (catalog : List (String × String)) : PrimContext :=
  { ownLane    := ownLane
  , ownState   := .vec ((visiblePartSlice st viewer ownLane ownPart).map visibleEntryToVal)
  , otherLanes := fun l =>
      if (st.rights viewer l otherPart).canSee then
        some (.vec ((visiblePartSlice st viewer l otherPart).map visibleEntryToVal))
      else
        none
  , catalog    := catalog }

/-- **Leak Case 3 Non-Interference (Validator Verdicts & Pure Views over Authorized Slice):**
    For ANY two `ViewerIndistinguishable` states `s1, s2`, ANY `PrimTable`, ANY pure mode
    (`validator`, `fold`, `view`, `tool`), and ANY 15-node AST `e : Expr`, evaluating `e`
    over `viewer`'s authorized slice produces the **EXACT IDENTICAL** `(outcome, fuelUsed, bytesUsed)`! -/
theorem leak_case_3_validator_and_view_noninterference
    (s1 s2 : StoreState) (viewer : PrincipalId)
    (hind : ViewerIndistinguishable viewer s1 s2)
    (table : PrimTable) (mode : EvalMode)
    (ownLane : LaneId) (ownPart otherPart : PartId)
    (catalog : List (String × String))
    (fuelLimit byteLimit : Nat) (env : List RVal) (e : Expr) :
    evalTop table mode (buildAuthorizedContext s1 viewer ownLane ownPart otherPart catalog)
      fuelLimit byteLimit env e =
    evalTop table mode (buildAuthorizedContext s2 viewer ownLane ownPart otherPart catalog)
      fuelLimit byteLimit env e := by
  have hctx :
      buildAuthorizedContext s1 viewer ownLane ownPart otherPart catalog =
      buildAuthorizedContext s2 viewer ownLane ownPart otherPart catalog := by
    unfold buildAuthorizedContext
    have hown := hind.2.2.1 ownLane ownPart
    have hother : (fun l =>
        if (s1.rights viewer l otherPart).canSee then
          some (Val.vec ((visiblePartSlice s1 viewer l otherPart).map visibleEntryToVal))
        else none) =
      (fun l =>
        if (s2.rights viewer l otherPart).canSee then
          some (Val.vec ((visiblePartSlice s2 viewer l otherPart).map visibleEntryToVal))
        else none) := by
      funext l
      rw [hind.1 l otherPart, hind.2.2.1 l otherPart]
    rw [hown, hother]
  rw [hctx]

/-! ## §4. `perm-epoch` Proxy-Gating Theorem (Eliminating `A3`, `A4`, `A4-bis`) + Negative Counterexample -/

/-- Server-side ground-truth permission history indexed by strictly monotonic `permEpoch`.
    Every `:see` grant or revoke advances the server epoch by 1 (never reused, never `NONE>`). -/
structure ServerPermHistory where
  permAt : Nat → PrincipalId → PartId → Bool

/-- Permission update message emitted by the permission proxy stream. -/
structure PermUpdateMsg where
  epoch   : Nat
  part    : PartId
  allowed : Bool
deriving DecidableEq, Repr, BEq, Inhabited

/-- Data/index push emitted by the data proxy stream, stamped with the server's `emitEpoch`. -/
structure IndexDataPush where
  emitEpoch : Nat
  part      : PartId
  payload   : Val
deriving DecidableEq, Repr, BEq, Inhabited

/-- Edge/client proxy gate tracking confirmed `knownEpoch` and `:see` standing at that epoch. -/
structure PermEpochGateState where
  knownEpoch     : Nat
  allowedAtKnown : PartId → Bool

/-- Invariant: the client gate's `allowedAtKnown` matches the server's true standing at `knownEpoch`. -/
def GateEpochSynced (hist : ServerPermHistory) (viewer : PrincipalId)
    (g : PermEpochGateState) : Prop :=
  ∀ p, g.allowedAtKnown p = hist.permAt g.knownEpoch viewer p

/-- Valid server-originated permission snapshot update for `viewer` at `newEpoch`. -/
def applyPermSnapshot (hist : ServerPermHistory) (viewer : PrincipalId)
    (g : PermEpochGateState) (newEpoch : Nat) : PermEpochGateState :=
  if newEpoch ≥ g.knownEpoch then
    { knownEpoch := newEpoch, allowedAtKnown := fun p => hist.permAt newEpoch viewer p }
  else
    g

/-- Arbitrary out-of-order delivery of permission snapshots preserves `GateEpochSynced`. -/
theorem applyPermSnapshot_preserves_synced (hist : ServerPermHistory) (viewer : PrincipalId)
    (g : PermEpochGateState) (newEpoch : Nat)
    (hsync : GateEpochSynced hist viewer g) :
    GateEpochSynced hist viewer (applyPermSnapshot hist viewer g newEpoch) := by
  unfold applyPermSnapshot GateEpochSynced
  split
  · intro p; rfl
  · exact hsync

/-- **Waist-1 `perm-epoch` Proxy Delivery Gate:**
    A data push `d` emitted at `d.emitEpoch` is delivered to `viewer` ONLY IF
    `d.emitEpoch == g.knownEpoch` AND `g.allowedAtKnown d.part = true`. -/
def permEpochDeliver (g : PermEpochGateState) (d : IndexDataPush) : Bool :=
  (d.emitEpoch == g.knownEpoch) && g.allowedAtKnown d.part

/-- **Master `perm-epoch` Proxy-Gating Theorem (Eliminating `A3`, `A4`, and `A4-bis`):**
    Under ANY out-of-order network interleaving of permission snapshots and data pushes:
    1. Soundness: Whenever `permEpochDeliver g d = true`, `viewer` genuinely had server-side
       `:see` standing at the EXACT epoch `d.emitEpoch` (`hist.permAt d.emitEpoch viewer d.part = true`)
       AND `d.emitEpoch = g.knownEpoch`.
    2. **A3 (`NONE>` ABA) eliminated:** Any stale push with `d.emitEpoch < g.knownEpoch` is dropped,
       even across grant -> revoke -> re-grant cycles.
    3. **A4 (Post-revoke out-of-order push leak) eliminated:** Any push emitted at post-revoke
       epoch `eRevoke` (`hist.permAt eRevoke viewer p = false`) is NEVER delivered — neither
       before the client learns `eRevoke` (`eRevoke ≠ g.knownEpoch`) nor after (`allowed = false`)!
    4. **A4-bis (Shared-part pre-grant leak) eliminated:** Any pre-grant push emitted at `ePre`
       (`hist.permAt ePre viewer p = false`) is NEVER delivered after the client receives a
       later grant at `eGrant > ePre` (`ePre ≠ eGrant`)! -/
theorem perm_epoch_gate_eliminates_A3_A4_A4bis
    (hist : ServerPermHistory) (viewer : PrincipalId)
    (g : PermEpochGateState) (hsync : GateEpochSynced hist viewer g)
    (d : IndexDataPush) :
    (permEpochDeliver g d = true →
      d.emitEpoch = g.knownEpoch ∧ hist.permAt d.emitEpoch viewer d.part = true) ∧
    (d.emitEpoch ≠ g.knownEpoch → permEpochDeliver g d = false) ∧
    (hist.permAt d.emitEpoch viewer d.part = false → permEpochDeliver g d = false) := by
  refine ⟨?_, ?_, ?_⟩
  · intro hdel
    unfold permEpochDeliver at hdel
    simp only [Bool.and_eq_true, beq_iff_eq] at hdel
    rcases hdel with ⟨heq, hallow⟩
    refine ⟨heq, ?_⟩
    rw [heq, ← hsync d.part]
    exact hallow
  · intro hne
    unfold permEpochDeliver
    have hbf : (d.emitEpoch == g.knownEpoch) = false := beq_false_of_ne hne
    simp [hbf]
  · intro hrev
    by_cases heq : d.emitEpoch = g.knownEpoch
    · unfold permEpochDeliver
      rw [hsync d.part, ← heq, hrev]
      simp
    · unfold permEpochDeliver
      have hbf : (d.emitEpoch == g.knownEpoch) = false := beq_false_of_ne heq
      simp [hbf]

/-- Adversarial out-of-order network interleaving of permission-proxy snapshots and
    data-proxy pushes, collecting every push delivered to `viewer`. -/
inductive ProxyTrace (hist : ServerPermHistory) (viewer : PrincipalId) :
    PermEpochGateState → PermEpochGateState → List IndexDataPush → Prop where
  | refl (g : PermEpochGateState) : ProxyTrace hist viewer g g []
  | recvPerm {g1 g2 : PermEpochGateState} {delivered : List IndexDataPush} (newEpoch : Nat)
      (hrest : ProxyTrace hist viewer (applyPermSnapshot hist viewer g1 newEpoch) g2 delivered) :
      ProxyTrace hist viewer g1 g2 delivered
  | recvPush {g1 g2 : PermEpochGateState} {delivered : List IndexDataPush} (d : IndexDataPush)
      (hrest : ProxyTrace hist viewer g1 g2 delivered) :
      ProxyTrace hist viewer g1 g2 (if permEpochDeliver g1 d then d :: delivered else delivered)

/-- **Inductive Multi-Step Trace Proof (Eliminating `A3`, `A4`, `A4-bis` Under Arbitrary Reordering):**
    Across ANY finite adversarial interleaving of out-of-order permission updates and data pushes,
    EVERY push ever delivered to `viewer` genuinely had server-side `:see` standing at its exact
    emission epoch `d.emitEpoch`! -/
theorem proxy_trace_zero_leaks_A3_A4_A4bis
    (hist : ServerPermHistory) (viewer : PrincipalId)
    {g0 gf : PermEpochGateState} {delivered : List IndexDataPush}
    (hsync0 : GateEpochSynced hist viewer g0)
    (htrace : ProxyTrace hist viewer g0 gf delivered) :
    ∀ d ∈ delivered, hist.permAt d.emitEpoch viewer d.part = true := by
  induction htrace with
  | refl _ =>
      intro d hd; cases hd
  | recvPerm newEpoch _ ih =>
      exact ih (applyPermSnapshot_preserves_synced hist viewer _ newEpoch hsync0)
  | recvPush d _ ih =>
      intro x hx
      split at hx
      · rename_i hdel
        simp only [List.mem_cons] at hx
        rcases hx with rfl | hrest
        · exact ((perm_epoch_gate_eliminates_A3_A4_A4bis hist viewer _ hsync0 x).1 hdel).2
        · exact ih hsync0 x hrest
      · exact ih hsync0 x hx

/-- **Negative Counterexample (Naive Dual-Proxy A4 Leak):**
    Without `perm-epoch` gating (`naiveDeliver g d = g.allowedAtKnown d.part`), a post-revoke
    secret push emitted at epoch `2` (`permAt 2 = false`) arriving BEFORE the epoch-2 revoke
    update reaches the client (still at `knownEpoch = 1, allowed = true`) LEAKS to `viewer`,
    whereas `permEpochDeliver` strictly blocks it! -/
theorem naive_dual_proxy_a4_leak_counterexample (viewer : PrincipalId) (p : PartId) (secret : Val) :
    let hist : ServerPermHistory :=
      { permAt := fun e _ _ => decide (e = 1) }
    let clientAtE1 : PermEpochGateState :=
      { knownEpoch := 1, allowedAtKnown := fun _ => true }
    let postRevokePush : IndexDataPush :=
      { emitEpoch := 2, part := p, payload := secret }
    let naiveDeliver (g : PermEpochGateState) (d : IndexDataPush) : Bool := g.allowedAtKnown d.part
    GateEpochSynced hist viewer clientAtE1 ∧
    hist.permAt postRevokePush.emitEpoch viewer p = false ∧
    naiveDeliver clientAtE1 postRevokePush = true ∧
    permEpochDeliver clientAtE1 postRevokePush = false := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro _; rfl
  · rfl
  · rfl
  · rfl

/-! ## §5. Explicit `Release` Interface (Never 6) & Sibling Physical Seam Invariants -/

/-- Explicit release destination sink covering all cross-clearance flows including outbound egress. -/
inductive ReleaseSink where
  | part    (lane : LaneId) (p : PartId)
  | verdict
  | view
  | egress  (endpoint : String)
deriving DecidableEq, Repr, BEq, Inhabited

/-- Explicit Waist-1 `ReleaseGrant` pinning exact code `TreeDigest`, sources, and target sink. -/
structure ReleaseGrant where
  releaseId        : String
  authorizer       : PrincipalId
  pinnedTreeDigest : Digest
  sources          : List (LaneId × PartId)
  sink             : ReleaseSink
  active           : Bool
deriving DecidableEq, Repr, BEq, Inhabited

/-- Waist-1 authorization check for executing a release with code `codeDigest` over `usedSources`
    into `targetSink`. -/
def releaseAuthorized (st : StoreState) (grant : ReleaseGrant)
    (codeDigest : Digest) (usedSources : List (LaneId × PartId))
    (targetSink : ReleaseSink) : Prop :=
  grant.active = true ∧
  grant.pinnedTreeDigest = codeDigest ∧
  grant.sink = targetSink ∧
  (∀ src ∈ usedSources, src ∈ grant.sources) ∧
  (∀ src ∈ grant.sources,
    (st.rights grant.authorizer src.1 src.2).canSee = true ∧
    (st.rights grant.authorizer src.1 src.2).canRelease = true)

/-- Outbound network egress gate: an egress call is permitted iff backed by an authorized
    `ReleaseGrant` explicitly targeting `.egress endpoint`. -/
def egressPermitted (st : StoreState) (grants : List ReleaseGrant)
    (codeDigest : Digest) (usedSources : List (LaneId × PartId)) (endpoint : String) : Prop :=
  ∃ g ∈ grants, releaseAuthorized st g codeDigest usedSources (.egress endpoint)

/-- **Never 6 (No Silent Outbound Network Egress & TOCTOU Digest Pinning):**
    1. Without an active `ReleaseGrant` targeting `.egress endpoint`, outbound network egress
       is unconditionally forbidden.
    2. Swapping the code tree from `pinnedTreeDigest` to any `swappedDigest ≠ pinnedTreeDigest`
       (TOCTOU swap) immediately invalidates the `ReleaseGrant`.
    3. A principal lacking `canRelease` on any source part cannot authorize a `ReleaseGrant`. -/
theorem no_silent_outbound_egress (st : StoreState) (grants : List ReleaseGrant)
    (codeDigest : Digest) (usedSources : List (LaneId × PartId)) (endpoint : String)
    (hnone : ∀ g ∈ grants, g.sink ≠ .egress endpoint) :
    ¬ egressPermitted st grants codeDigest usedSources endpoint := by
  intro ⟨g, hg_mem, hauth⟩
  exact hnone g hg_mem hauth.2.2.1

theorem release_toctou_code_swap_rejected (st : StoreState) (grant : ReleaseGrant)
    (swappedDigest : Digest) (usedSources : List (LaneId × PartId)) (targetSink : ReleaseSink)
    (hswap : swappedDigest ≠ grant.pinnedTreeDigest) :
    ¬ releaseAuthorized st grant swappedDigest usedSources targetSink := by
  intro hauth
  exact hswap hauth.2.1.symm

theorem release_requires_canRelease_on_all_sources (st : StoreState) (grant : ReleaseGrant)
    (codeDigest : Digest) (usedSources : List (LaneId × PartId)) (targetSink : ReleaseSink)
    (src : LaneId × PartId) (hsrc : src ∈ grant.sources)
    (hnoRel : (st.rights grant.authorizer src.1 src.2).canRelease = false) :
    ¬ releaseAuthorized st grant codeDigest usedSources targetSink := by
  intro hauth
  have hcr := (hauth.2.2.2.2 src hsrc).2
  rw [hnoRel] at hcr
  cases hcr

/-! ### §5.2 Sibling Physical Seam Clearance & Erasable Vault Contract (`W2.8` & Call 6a) -/

/-- Sibling Physical Seam (e.g. 120fps WebGPU cursor stream, tensor store, or Call 6a
    per-person erasable key vault) attached alongside lines exclusively via immutable witnesses. -/
structure SiblingSeamState where
  seamLane    : LaneId
  seamPart    : PartId
  streamEpoch : Nat
  blobs       : Digest → Option (List UInt8)

/-- Combined store + sibling seam state. -/
structure SystemWithSeam where
  store : StoreState
  seam  : SiblingSeamState

/-- Crypto-shredding / mutating an erasable sibling seam (e.g., deleting a person's Call 6a key). -/
def eraseSiblingVault (sys : SystemWithSeam) (newBlobs : Digest → Option (List UInt8)) :
    SystemWithSeam :=
  { sys with seam := { sys.seam with blobs := newBlobs } }

/-- **Sibling Seam Invariant 1 & 3 (Back-Arrow Witness Only & Pure Fold Erasure Isolation):**
    Mutating or completely crypto-shredding an erasable sibling seam (`blobs := fun _ => none`):
    (a) NEVER reverse-mutates any judged act on any line; AND
    (b) leaves EVERY `EvalMode.fold` index rebuild over `Taken` acts 100% identical and total
        (because pure folds read only line `Val.digest` witnesses and never dereference erasable blobs!). -/
theorem sibling_seam_erasure_preserves_lines_and_pure_folds
    (sys : SystemWithSeam) (newBlobs : Digest → Option (List UInt8))
    (viewer : PrincipalId) (table : PrimTable)
    (ownLane : LaneId) (ownPart otherPart : PartId) (catalog : List (String × String))
    (fuelLimit byteLimit : Nat) (env : List RVal) (foldExpr : Expr) :
    let sys' := eraseSiblingVault sys newBlobs
    sys'.store = sys.store ∧
    evalTop table .fold (buildAuthorizedContext sys'.store viewer ownLane ownPart otherPart catalog)
      fuelLimit byteLimit env foldExpr =
    evalTop table .fold (buildAuthorizedContext sys.store viewer ownLane ownPart otherPart catalog)
      fuelLimit byteLimit env foldExpr := by
  exact ⟨rfl, rfl⟩

/-- **Sibling Seam Invariant 2 (Clearance + `perm-epoch` Read/120fps Cut):**
    Streaming from a sibling physical seam uses the exact same `permEpochDeliver` gate,
    so revoking `:see` (bumping `permEpoch`) cuts off high-rate sibling streams identically
    to part reads (zero A4 stream leak). -/
def seamStreamDeliver (g : PermEpochGateState) (seam : SiblingSeamState) : Bool :=
  (seam.streamEpoch == g.knownEpoch) && g.allowedAtKnown seam.seamPart

theorem sibling_seam_stream_cut_sound
    (hist : ServerPermHistory) (viewer : PrincipalId)
    (g : PermEpochGateState) (hsync : GateEpochSynced hist viewer g)
    (seam : SiblingSeamState)
    (hrev : hist.permAt seam.streamEpoch viewer seam.seamPart = false) :
    seamStreamDeliver g seam = false := by
  unfold seamStreamDeliver
  by_cases heq : seam.streamEpoch = g.knownEpoch
  · rw [hsync seam.seamPart, ← heq, hrev]; simp
  · have hbf : (seam.streamEpoch == g.knownEpoch) = false := beq_false_of_ne heq
    simp [hbf]

end SoftlandWaist.Waist1
