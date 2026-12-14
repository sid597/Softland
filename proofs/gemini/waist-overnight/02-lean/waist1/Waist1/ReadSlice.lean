/-
  Waist1/ReadSlice.lean

  Formal analysis of Line 4's Read & Validator-Verdict Slice Non-Interference
  across BOTH multiple lines (`LaneId`) AND multiple parts of one line (`PartId`, Call 3),
  parameterized by `grantSeesHistory` (Line 5), AND directly bridged to `Waist1.Core`!

  Red-team remediation (`W1-11`):
  - Scrubbed raw `GrantInterval.startStamp`/`endStamp` from `MendedView.activeGrants`
    via `MendedGrantSummary` (`lane, part, isStanding, authEpoch` ONLY).
  - Scrubbed raw sequential `actId` from `MendedFactEntry` (resolving in-slice `refTarget`
    to contiguous `windowIdx`) and from `MendedS33Receipt` (`receiptIdx, lane, part, verdict`).
  - Replaced circular `LowEquiv` with non-circular `RawSecretStep` / `RawSecretEquiv`
    defined strictly on raw `SliceState` perturbations (ZERO mention of `MendedView`!).
  - Proved `mended_slice_closes_W1_11_startStamp_and_actId` on the exact red-team
    `seqWorldNoSecrets` vs `seqWorldWithThreeHiddenPreGrantActs` witness.
  - Bridged `Waist1.Core.Waist1State` directly to `SliceState` via `projectCoreToSlice`
    and proved universal `core_hidden_write_preserves_mendedView`!

  Part I — Faithfully models the proposed slice in `00-WAIST-1-AND-WAIST-2.md` §2.1 Line 4
  AND `src-store`'s `main` read/push behavior, then PROVES 9 concrete leak theorems WITH
  minimal `#eval` counterexample traces covering ALL 3 leak cases + `A3`/`A4`/`A4-bis`:
    - Leak 1a (`leak_1a_visible_act_unscrubbed_ref_pointer`):
      Visible act in `partExport` carrying raw unscrubbed pointer to hidden `partPrivate` act.
    - Leak 1b (`leak_1b_deref_existence_oracle_may_not_see_vs_not_made`):
      Dereferencing distinguishing `:may-not-see` vs `:not-made` (`src-store` `MODEL.md#L159`).
    - Leak 2a (`leak_2a_lane_global_stamp_gap`):
      Lane-global `stamp` gapped by hidden same-lane part writes or hidden refusals.
    - Leak 2b (`leak_2b_proposed_absolute_partSeq_pregrant_and_revoked_gap`):
      Even per-part non-refusal `partSeq` (as proposed on the page!) leaks pre-grant AND
      revoked-gap secret act counts if raw absolute `partSeq` is exposed!
    - Leak 2c (`leak_2c_s33_refused_act_stamp_probe`):
      `S33` raisable `Refused` receipt carrying `laneStamp` (as in `src-store`) lets an
      unauthorized prober measure hidden activity via two probes!
    - Leak 3a (`leak_3a_sender_own_answer_validator_and_shared_quota`):
      Sender's own `Taken`/`Refused` answer leaking hidden state via non-slice validator
      or lane-shared (non-isolated) quota!
    - Leak 3b (`leak_3b_main_push_A3_none_aba`):
      `main` `A3` `NONE>` ABA push leak (snapshot equality without monotonic `authEpoch`).
    - Leak 3c (`leak_3c_main_push_A4_post_revoke`):
      `main` `A4` post-revoke push leak (`facts` push overtaking `rights` push).
    - Leak 3d (`leak_3d_main_push_A4bis_shared_pushes_pregrant`):
      `main` `A4-bis` shared-`:pushes` pre-grant leak (joining another reader's proxy).

  Part II — Defines the EXACT mended read slice (`mendedFullView`, `mendedDeref`,
  `mendedValidatorVerdict`, `mendedPerSenderQuotaCheck`) and PROVES:
    - `mended_slice_noninterference`: Full 4-surface non-interference under non-circular
      `RawSecretEquiv` for BOTH `grantSeesHistory = false` and `true`!
    - `mended_slice_closes_W1_11_startStamp_and_actId`: Explicit anti-regression closure
      of `W1-11` on the exact sequential pre-grant counterexample worlds.
    - `core_hidden_write_preserves_mendedView`: Direct universal bridge proving that ANY
      hidden `Core.executeAct (.writeFact ...)` induces `RawSecretEquiv` and leaves
      `mendedFullView` invariant!
    - `Reach_mended_slice` & `Reach_core_to_readslice_bridge`: Non-vacuous witnesses.
-/

import Waist1.Safety

namespace Waist1

-- ============================================================================
-- 1. Read-Slice Domain Model (Cross-Line, Cross-Part, S33, Quotas, Live Pushes)
-- ============================================================================

abbrev ReaderId := Nat
abbrev ActId    := Nat

inductive CoreReceiptVerdict where
  | taken
  | refusedStandingOrForm
  | refusedSenderQuota
  deriving DecidableEq, Repr

/-- An act recorded on a lane's line (carrying both lane-global stamp and per-part counter
    so we can contrast naive lane-stamp, page-proposed absolute `partSeq`, and mended re-indexing). -/
structure SliceAct where
  actId       : ActId
  lane        : LaneId
  part        : PartId
  sender      : ReaderId
  laneStamp   : Nat
  partSeq     : Nat           -- absolute per-part counter (incremented on Taken acts in `(lane, part)`)
  isTaken     : Bool
  coreVerdict : CoreReceiptVerdict
  val         : Nat
  refTarget   : Option (LaneId × PartId × ActId)  -- optional cross-part / cross-line pointer
  ruleDigest  : Nat
  deriving DecidableEq, Repr

/-- A reader's clearance interval on `(lane, part)`.
    - `startStamp`: when clearance begins (ignored for lower bound when `grantSeesHistory = true`).
    - `endStamp`: `none` while standing, `some rev` once revoked at `rev` (acts at `stamp < rev` visible).
    - `authEpoch`: strictly monotonic authorization epoch preventing `A3` ABA confusion. -/
structure GrantInterval where
  reader     : ReaderId
  lane       : LaneId
  part       : PartId
  startStamp : Nat
  endStamp   : Option Nat
  authEpoch  : Nat
  deriving DecidableEq, Repr

/-- A live-push event in the transport layer, carrying flags that distinguish `main`'s
    un-ordered / shared / ABA push anomalies (`A3`, `A4`, `A4-bis`) from commit-atomic pushes. -/
structure LivePushEvent where
  lane                        : LaneId
  part                        : PartId
  factStamp                   : Nat
  factVal                     : Nat
  commitEpoch                 : Nat   -- authoritative lane commit epoch at `factStamp`
  deliveredBeforeRightsUpdate : Bool  -- `A4`: facts push arrived before revoke rights push
  sharedFromEarlierReader     : Bool  -- `A4-bis`: served from another reader's shared `:pushes`
  rightsSnapshotABAMatched    : Bool  -- `A3`: `NONE>` / ABA equality matched stale snapshot
  deriving DecidableEq, Repr

/-- Complete snapshot state for Line-4 read-slice non-interference analysis. -/
structure SliceState where
  acts                : List SliceAct
  grants              : List GrantInterval
  existingParts       : List (LaneId × PartId)
  laneSharedQuotaUsed : List (LaneId × Nat)
  perSenderQuotaUsed  : List (LaneId × PartId × ReaderId × Nat)
  livePushes          : List LivePushEvent
  releases            : List (ReaderId × Nat)
  deriving DecidableEq, Repr

-- ============================================================================
-- 2. Clearance Window Membership & Raw Secret-Perturbation Equivalence
--    (`RawSecretStep` / `RawSecretEquiv` — STRICTLY NON-CIRCULAR, `W1-11` fix)
-- ============================================================================

/-- Check whether `st` falls inside clearance interval `g`, parameterized by
    Line 5's `grantSeesHistory` (`Waist1Config.line5_grantSeesHistory`). -/
def stampInInterval (st : Nat) (g : GrantInterval) (gsh : Bool := false) : Bool :=
  (gsh || decide (g.startStamp ≤ st)) &&
  match g.endStamp with
  | none     => true
  | some rev => decide (st < rev)

def hasClearanceAt (r : ReaderId) (grants : List GrantInterval)
    (lid : LaneId) (pid : PartId) (st : Nat) (gsh : Bool := false) : Bool :=
  grants.any (fun g =>
    g.reader == r && g.lane == lid && g.part == pid && stampInInterval st g gsh)

def hasClearanceWithEpoch (r : ReaderId) (grants : List GrantInterval)
    (lid : LaneId) (pid : PartId) (st : Nat) (epoch : Nat) (gsh : Bool := false) : Bool :=
  grants.any (fun g =>
    g.reader == r && g.lane == lid && g.part == pid &&
    g.authEpoch == epoch && stampInInterval st g gsh)

def grantsOf (r : ReaderId) (s : SliceState) : List GrantInterval :=
  s.grants.filter (fun g => g.reader == r)

def releasesOf (r : ReaderId) (s : SliceState) : List (ReaderId × Nat) :=
  s.releases.filter (fun (rc, _) => rc == r)

def visibleTakenActs (r : ReaderId) (s : SliceState) (gsh : Bool := false) : List SliceAct :=
  s.acts.filter (fun a => a.isTaken && hasClearanceAt r s.grants a.lane a.part a.laneStamp gsh)

def ownSubmittedActs (r : ReaderId) (s : SliceState) : List SliceAct :=
  s.acts.filter (fun a => a.sender == r)

def lookupPerSenderQuota (s : SliceState) (l : LaneId) (p : PartId) (r : ReaderId) : Nat :=
  match s.perSenderQuotaUsed.find? (fun (l', p', r', _) => l' == l && p' == p && r' == r) with
  | some (_, _, _, n) => n
  | none              => 0

def lookupLaneSharedQuota (s : SliceState) (l : LaneId) : Nat :=
  match s.laneSharedQuotaUsed.find? (fun (l', _) => l' == l) with
  | some (_, n) => n
  | none        => 0

/-- Raw pointer lookup inside a list of acts (used ONLY by legacy/naive leak models). -/
def resolveInSlice (vis : List SliceAct) (ptr : LaneId × PartId × ActId) : Option Nat :=
  match vis.find? (fun a => a.lane == ptr.1 && a.part == ptr.2.1 && a.actId == ptr.2.2) with
  | some a => some a.val
  | none   => none

/-- Raw helper: a reference pointer `ref` names NO taken act visible to `r` in `s`. -/
def refPointsOutsideVisible (gsh : Bool) (r : ReaderId) (s : SliceState)
    (ref : Option (LaneId × PartId × ActId)) : Prop :=
  match ref with
  | none => True
  | some (l, p, aid) =>
    ∀ x ∈ s.acts,
      x.isTaken = true →
      hasClearanceAt r s.grants x.lane x.part x.laneStamp gsh = true →
      ¬ (x.lane = l ∧ x.part = p ∧ x.actId = aid)

/-- Uniform stamp & actId offset helpers (models sequential pre-grant / inter-lane
    activity shifting raw timestamps and raw act IDs without changing low content). -/
def shiftRef (dActId : Nat) : Option (LaneId × PartId × ActId) → Option (LaneId × PartId × ActId)
  | none             => none
  | some (l, p, aid) => some (l, p, aid + dActId)

def shiftAct (dStamp dActId : Nat) (a : SliceAct) : SliceAct :=
  { a with
    actId     := a.actId + dActId
    laneStamp := a.laneStamp + dStamp
    refTarget := shiftRef dActId a.refTarget }

def shiftGrant (dStamp : Nat) (g : GrantInterval) : GrantInterval :=
  { g with
    startStamp := g.startStamp + dStamp
    endStamp   := g.endStamp.map (· + dStamp) }

def shiftPush (dStamp : Nat) (e : LivePushEvent) : LivePushEvent :=
  { e with factStamp := e.factStamp + dStamp }

def shiftSliceState (dStamp dActId : Nat) (s : SliceState) : SliceState :=
  { s with
    acts       := s.acts.map (shiftAct dStamp dActId)
    grants     := s.grants.map (shiftGrant dStamp)
    livePushes := s.livePushes.map (shiftPush dStamp) }

/-- Raw, NON-CIRCULAR single-step secret perturbation on `SliceState` (`W1-11` fix).
    Defined strictly on raw `SliceState` fields — NEVER references `MendedView`,
    `mendedVisibleFacts`, `mendedS33Receipts`, or `mendedFullView`! -/
inductive RawSecretStep (gsh : Bool) (r : ReaderId) : SliceState → SliceState → Prop where
  /-- Insert any act `a` that is neither submitted by `r` nor visible to `r`. -/
  | insertHiddenAct (s : SliceState) (pre post : List SliceAct) (a : SliceAct)
      (hActs : s.acts = pre ++ post)
      (hNotOwn : a.sender ≠ r)
      (hHidden : a.isTaken = false ∨ hasClearanceAt r s.grants a.lane a.part a.laneStamp gsh = false) :
      RawSecretStep gsh r s { s with acts := pre ++ a :: post }

  /-- Alter a non-visible reference pointer on an act `a` (neither old nor new target is
      a taken act visible to `r`). -/
  | alterHiddenRef (s : SliceState) (pre post : List SliceAct) (a : SliceAct)
      (ref' : Option (LaneId × PartId × ActId))
      (hActs : s.acts = pre ++ a :: post)
      (hOldOut : refPointsOutsideVisible gsh r s a.refTarget)
      (hNewOut : refPointsOutsideVisible gsh r s ref') :
      RawSecretStep gsh r s { s with acts := pre ++ { a with refTarget := ref' } :: post }

  /-- Perturb raw counters (`laneStamp`, `partSeq`, `ruleDigest`) on an act `a` without
      crossing `r`'s visibility boundary. -/
  | perturbActCounters (s : SliceState) (pre post : List SliceAct) (a : SliceAct)
      (st' pSeq' dig' : Nat)
      (hActs : s.acts = pre ++ a :: post)
      (hVisSame : a.isTaken = false ∨
        hasClearanceAt r s.grants a.lane a.part a.laneStamp gsh =
        hasClearanceAt r s.grants a.lane a.part st' gsh) :
      RawSecretStep gsh r s
        { s with acts := pre ++ { a with laneStamp := st', partSeq := pSeq', ruleDigest := dig' } :: post }

  /-- Uniformly shift ALL raw stamps (`laneStamp`, `startStamp`, `endStamp`, `factStamp`)
      by `+ dStamp` AND ALL raw `actId`s (including `refTarget` IDs) by `+ dActId`.
      Directly models pre-grant / inter-lane sequential stamp & actId offsets (`W1-11`). -/
  | shiftStampsAndActIds (s : SliceState) (dStamp dActId : Nat) :
      RawSecretStep gsh r s (shiftSliceState dStamp dActId s)

  /-- Insert a clearance interval belonging to another reader (`g.reader ≠ r`). -/
  | insertOtherGrant (s : SliceState) (pre post : List GrantInterval) (g : GrantInterval)
      (hGrants : s.grants = pre ++ post)
      (hOther : g.reader ≠ r) :
      RawSecretStep gsh r s { s with grants := pre ++ g :: post }

  /-- Insert an arbitrary `(lane, part)` entry into `existingParts` (models hidden part existence). -/
  | insertExistingPart (s : SliceState) (pre post : List (LaneId × PartId)) (ep : LaneId × PartId)
      (hParts : s.existingParts = pre ++ post) :
      RawSecretStep gsh r s { s with existingParts := pre ++ ep :: post }

  /-- Replace lane-shared quota table arbitrarily (models hidden cross-sender lane load). -/
  | setLaneSharedQuota (s : SliceState) (q' : List (LaneId × Nat)) :
      RawSecretStep gsh r s { s with laneSharedQuotaUsed := q' }

  /-- Insert a per-sender quota entry belonging to another sender (`r' ≠ r`). -/
  | insertOtherSenderQuota (s : SliceState)
      (pre post : List (LaneId × PartId × ReaderId × Nat))
      (l : LaneId) (p : PartId) (r' : ReaderId) (n : Nat)
      (hQuota : s.perSenderQuotaUsed = pre ++ post)
      (hOther : r' ≠ r) :
      RawSecretStep gsh r s { s with perSenderQuotaUsed := pre ++ (l, p, r', n) :: post }

  /-- Insert a live-push event that is NOT authorized for `r` at its `(factStamp, commitEpoch)`
      (models `A3` ABA, `A4` post-revoke, and `A4-bis` pre-grant unauthorized pushes). -/
  | insertUnauthorizedPush (s : SliceState) (pre post : List LivePushEvent) (e : LivePushEvent)
      (hPushes : s.livePushes = pre ++ post)
      (hUnauth : hasClearanceWithEpoch r s.grants e.lane e.part e.factStamp e.commitEpoch gsh = false) :
      RawSecretStep gsh r s { s with livePushes := pre ++ e :: post }

  /-- Perturb raw transport metadata (`factStamp`, `deliveredBeforeRightsUpdate`,
      `sharedFromEarlierReader`, `rightsSnapshotABAMatched`) on a live push without
      crossing `r`'s epoch-authorized clearance predicate. -/
  | perturbPushMeta (s : SliceState) (pre post : List LivePushEvent) (e : LivePushEvent)
      (st' : Nat) (bRev bShared bABA : Bool)
      (hPushes : s.livePushes = pre ++ e :: post)
      (hAuthSame :
        hasClearanceWithEpoch r s.grants e.lane e.part e.factStamp e.commitEpoch gsh =
        hasClearanceWithEpoch r s.grants e.lane e.part st' e.commitEpoch gsh) :
      RawSecretStep gsh r s
        { s with livePushes := pre ++
            { e with factStamp := st', deliveredBeforeRightsUpdate := bRev,
                     sharedFromEarlierReader := bShared, rightsSnapshotABAMatched := bABA } :: post }

  /-- Insert a release addressed to another recipient (`rc ≠ r`). -/
  | insertOtherRelease (s : SliceState) (pre post : List (ReaderId × Nat)) (rc : ReaderId) (v : Nat)
      (hRels : s.releases = pre ++ post)
      (hOther : rc ≠ r) :
      RawSecretStep gsh r s { s with releases := pre ++ (rc, v) :: post }

/-- Non-circular secret-perturbation equivalence: reflexive-symmetric-transitive closure
    of `RawSecretStep`. -/
inductive RawSecretEquiv (gsh : Bool) (r : ReaderId) : SliceState → SliceState → Prop where
  | refl  (s : SliceState) : RawSecretEquiv gsh r s s
  | step  {s1 s2 : SliceState} : RawSecretStep gsh r s1 s2 → RawSecretEquiv gsh r s1 s2
  | symm  {s1 s2 : SliceState} : RawSecretEquiv gsh r s1 s2 → RawSecretEquiv gsh r s2 s1
  | trans {s1 s2 s3 : SliceState} :
      RawSecretEquiv gsh r s1 s2 → RawSecretEquiv gsh r s2 s3 → RawSecretEquiv gsh r s1 s3

-- ============================================================================
-- 3. PART I: Faithfully Modeled Proposed & `main` Slices + PROVED LEAK THEOREMS
-- ============================================================================

-- Common actors for minimal counterexample traces
def rAlice : ReaderId := 1   -- lane owner / secret writer
def rBob   : ReaderId := 2   -- low-clearance reader / prober
def rEve   : ReaderId := 3   -- unauthorized external prober

-- ----------------------------------------------------------------------------
-- LEAK 1a: Visible act naming a hidden one (unscrubbed cross-part `refTarget`)
-- ----------------------------------------------------------------------------

/-- Naive/proposed slice that filters to visible acts and returns `none` on deref,
    but leaves raw `refTarget` metadata unscrubbed on visible acts. -/
def naiveUnscrubbedSlice (r : ReaderId) (s : SliceState) :
    List (LaneId × PartId × ActId × Nat × Option (LaneId × PartId × ActId)) :=
  (visibleTakenActs r s).map (fun a => (a.lane, a.part, a.actId, a.val, a.refTarget))

def leak1a_s1 : SliceState :=
  { acts :=
      [ { actId := 10, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 1, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 999, refTarget := none, ruleDigest := 1001 }
      , { actId := 11, lane := 1, part := partExport, sender := rAlice, laneStamp := 2, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 42, refTarget := some (1, partPrivate, 10), ruleDigest := 1001 } ]
    grants := [{ reader := rBob, lane := 1, part := partExport, startStamp := 0, endStamp := none, authEpoch := 1 }]
    existingParts := [(1, partPrivate), (1, partExport)]
    laneSharedQuotaUsed := [], perSenderQuotaUsed := [], livePushes := [], releases := [] }

def leak1a_s2 : SliceState :=
  { leak1a_s1 with
    acts :=
      [ { actId := 11, lane := 1, part := partExport, sender := rAlice, laneStamp := 1, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 42, refTarget := none, ruleDigest := 1001 } ] }

theorem leak_1a_visible_act_unscrubbed_ref_pointer :
    RawSecretEquiv false rBob leak1a_s1 leak1a_s2 ∧
    naiveUnscrubbedSlice rBob leak1a_s1 ≠ naiveUnscrubbedSlice rBob leak1a_s2 := by
  have h1 : RawSecretEquiv false rBob leak1a_s2
      { leak1a_s2 with
        acts :=
          [ { actId := 11, lane := 1, part := partExport, sender := rAlice, laneStamp := 2, partSeq := 1,
              isTaken := true, coreVerdict := .taken, val := 42, refTarget := none, ruleDigest := 1001 } ] } :=
    .step (.perturbActCounters leak1a_s2 [] []
      { actId := 11, lane := 1, part := partExport, sender := rAlice, laneStamp := 1, partSeq := 1,
        isTaken := true, coreVerdict := .taken, val := 42, refTarget := none, ruleDigest := 1001 }
      2 1 1001 rfl (Or.inr rfl))
  let sMid1 : SliceState :=
    { leak1a_s2 with
      acts :=
        [ { actId := 11, lane := 1, part := partExport, sender := rAlice, laneStamp := 2, partSeq := 1,
            isTaken := true, coreVerdict := .taken, val := 42, refTarget := none, ruleDigest := 1001 } ] }
  let sMid2 : SliceState :=
    { leak1a_s2 with
      acts :=
        [ { actId := 11, lane := 1, part := partExport, sender := rAlice, laneStamp := 2, partSeq := 1,
            isTaken := true, coreVerdict := .taken, val := 42, refTarget := some (1, partPrivate, 10), ruleDigest := 1001 } ] }
  have h2 : RawSecretEquiv false rBob sMid1 sMid2 :=
    .step (.alterHiddenRef sMid1 [] []
      { actId := 11, lane := 1, part := partExport, sender := rAlice, laneStamp := 2, partSeq := 1,
        isTaken := true, coreVerdict := .taken, val := 42, refTarget := none, ruleDigest := 1001 }
      (some (1, partPrivate, 10)) rfl trivial (by
        intro x hx _ _ hEq
        simp only [sMid1, List.mem_singleton] at hx
        subst hx
        simp [partExport, partPrivate] at hEq))
  have h3 : RawSecretEquiv false rBob sMid2 leak1a_s1 :=
    .step (.insertHiddenAct sMid2 []
      [ { actId := 11, lane := 1, part := partExport, sender := rAlice, laneStamp := 2, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 42, refTarget := some (1, partPrivate, 10), ruleDigest := 1001 } ]
      { actId := 10, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 1, partSeq := 1,
        isTaken := true, coreVerdict := .taken, val := 999, refTarget := none, ruleDigest := 1001 }
      rfl (by decide) (Or.inr rfl))
  refine ⟨.symm (.trans h1 (.trans h2 h3)), ?_⟩
  intro h
  simp [naiveUnscrubbedSlice, visibleTakenActs, leak1a_s1, leak1a_s2, hasClearanceAt, stampInInterval,
        rBob, rAlice, partPrivate, partExport] at h

-- ----------------------------------------------------------------------------
-- LEAK 1b: Dereferencing hidden item distinguishing `:may-not-see` vs `:not-made`
--          (faithfully models `src-store` `MODEL.md#L159`, `sources.clj#L287-L296`)
-- ----------------------------------------------------------------------------

inductive NaiveDerefResult where
  | found (val : Nat)
  | mayNotSee
  | notMade
  deriving DecidableEq, Repr

def naiveDeref (r : ReaderId) (s : SliceState) (ptr : LaneId × PartId × ActId) : NaiveDerefResult :=
  match resolveInSlice (visibleTakenActs r s) ptr with
  | some v => .found v
  | none   =>
    if s.existingParts.contains (ptr.1, ptr.2.1) then .mayNotSee else .notMade

def leak1b_s1 : SliceState :=
  { acts := []
    grants := [{ reader := rBob, lane := 1, part := partExport, startStamp := 0, endStamp := none, authEpoch := 1 }]
    existingParts := [(1, partExport), (2, partPrivate)]
    laneSharedQuotaUsed := [], perSenderQuotaUsed := [], livePushes := [], releases := [] }

def leak1b_s2 : SliceState :=
  { leak1b_s1 with existingParts := [(1, partExport)] }

theorem leak_1b_deref_existence_oracle_may_not_see_vs_not_made :
    RawSecretEquiv false rBob leak1b_s1 leak1b_s2 ∧
    naiveDeref rBob leak1b_s1 (2, partPrivate, 1) ≠ naiveDeref rBob leak1b_s2 (2, partPrivate, 1) := by
  refine ⟨.symm (.step (.insertExistingPart leak1b_s2 [(1, partExport)] [] (2, partPrivate) rfl)),
          by decide⟩

-- ----------------------------------------------------------------------------
-- LEAK 2a: Lane-global `stamp` gap from hidden part or hidden refusal
-- ----------------------------------------------------------------------------

def naiveLaneStampSlice (r : ReaderId) (s : SliceState) : List (Nat × Nat) :=
  (visibleTakenActs r s).map (fun a => (a.laneStamp, a.val))

def leak2a_s1 : SliceState :=
  { acts :=
      [ { actId := 1, lane := 1, part := partExport, sender := rAlice, laneStamp := 1, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 10, refTarget := none, ruleDigest := 1001 }
      , { actId := 2, lane := 1, part := partExport, sender := rAlice, laneStamp := 2, partSeq := 2,
          isTaken := true, coreVerdict := .taken, val := 20, refTarget := none, ruleDigest := 1001 } ]
    grants := [{ reader := rBob, lane := 1, part := partExport, startStamp := 0, endStamp := none, authEpoch := 1 }]
    existingParts := [(1, partPrivate), (1, partExport)]
    laneSharedQuotaUsed := [], perSenderQuotaUsed := [], livePushes := [], releases := [] }

def leak2a_s2 : SliceState :=
  { leak2a_s1 with
    acts :=
      [ { actId := 1, lane := 1, part := partExport, sender := rAlice, laneStamp := 1, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 10, refTarget := none, ruleDigest := 1001 }
      , { actId := 90, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 2, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 777, refTarget := none, ruleDigest := 1001 }
      , { actId := 91, lane := 1, part := partExport, sender := rEve, laneStamp := 3, partSeq := 1,
          isTaken := false, coreVerdict := .refusedStandingOrForm, val := 0, refTarget := none, ruleDigest := 1001 }
      , { actId := 2, lane := 1, part := partExport, sender := rAlice, laneStamp := 4, partSeq := 2,
          isTaken := true, coreVerdict := .taken, val := 20, refTarget := none, ruleDigest := 1001 } ] }

theorem leak_2a_lane_global_stamp_gap :
    RawSecretEquiv false rBob leak2a_s1 leak2a_s2 ∧
    naiveLaneStampSlice rBob leak2a_s1 ≠ naiveLaneStampSlice rBob leak2a_s2 := by
  let a1 : SliceAct :=
    { actId := 1, lane := 1, part := partExport, sender := rAlice, laneStamp := 1, partSeq := 1,
      isTaken := true, coreVerdict := .taken, val := 10, refTarget := none, ruleDigest := 1001 }
  let a2Old : SliceAct :=
    { actId := 2, lane := 1, part := partExport, sender := rAlice, laneStamp := 2, partSeq := 2,
      isTaken := true, coreVerdict := .taken, val := 20, refTarget := none, ruleDigest := 1001 }
  let a2New : SliceAct := { a2Old with laneStamp := 4 }
  let a90 : SliceAct :=
    { actId := 90, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 2, partSeq := 1,
      isTaken := true, coreVerdict := .taken, val := 777, refTarget := none, ruleDigest := 1001 }
  let a91 : SliceAct :=
    { actId := 91, lane := 1, part := partExport, sender := rEve, laneStamp := 3, partSeq := 1,
      isTaken := false, coreVerdict := .refusedStandingOrForm, val := 0, refTarget := none, ruleDigest := 1001 }
  let sMid1 : SliceState := { leak2a_s1 with acts := [a1, a2New] }
  let sMid2 : SliceState := { leak2a_s1 with acts := [a1, a91, a2New] }
  have h1 : RawSecretEquiv false rBob leak2a_s1 sMid1 :=
    .step (.perturbActCounters leak2a_s1 [a1] [] a2Old 4 2 1001 rfl (Or.inr rfl))
  have h2 : RawSecretEquiv false rBob sMid1 sMid2 :=
    .step (.insertHiddenAct sMid1 [a1] [a2New] a91 rfl (by decide) (Or.inl rfl))
  have h3 : RawSecretEquiv false rBob sMid2 leak2a_s2 :=
    .step (.insertHiddenAct sMid2 [a1] [a91, a2New] a90 rfl (by decide) (Or.inr rfl))
  exact ⟨.trans h1 (.trans h2 h3), by decide⟩

-- ----------------------------------------------------------------------------
-- LEAK 2b: CRITICAL FINDING ON THE PAGE'S OWN LINE-4 PROPOSAL!
--          Per-part `partSeq` (even skipping `Refused` acts!) STILL leaks BOTH:
--          (i) pre-grant secret act counts ("from when she was let in"), AND
--          (ii) revoked-gap secret act counts (when revoked and later re-granted)!
-- ----------------------------------------------------------------------------

def pageProposedPartSeqSlice (r : ReaderId) (s : SliceState) : List (PartId × Nat × Nat) :=
  (visibleTakenActs r s).map (fun a => (a.part, a.partSeq, a.val))

def leak2b_pregrant_s1 : SliceState :=
  { acts :=
      [ { actId := 10, lane := 1, part := partExport, sender := rAlice, laneStamp := 5, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 100, refTarget := none, ruleDigest := 1001 } ]
    grants := [{ reader := rBob, lane := 1, part := partExport, startStamp := 5, endStamp := none, authEpoch := 1 }]
    existingParts := [(1, partExport)]
    laneSharedQuotaUsed := [], perSenderQuotaUsed := [], livePushes := [], releases := [] }

def leak2b_pregrant_s2 : SliceState :=
  { leak2b_pregrant_s1 with
    acts :=
      [ { actId := 1, lane := 1, part := partExport, sender := rAlice, laneStamp := 1, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 501, refTarget := none, ruleDigest := 1001 }
      , { actId := 2, lane := 1, part := partExport, sender := rAlice, laneStamp := 2, partSeq := 2,
          isTaken := true, coreVerdict := .taken, val := 502, refTarget := none, ruleDigest := 1001 }
      , { actId := 3, lane := 1, part := partExport, sender := rAlice, laneStamp := 3, partSeq := 3,
          isTaken := true, coreVerdict := .taken, val := 503, refTarget := none, ruleDigest := 1001 }
      , { actId := 10, lane := 1, part := partExport, sender := rAlice, laneStamp := 5, partSeq := 4,
          isTaken := true, coreVerdict := .taken, val := 100, refTarget := none, ruleDigest := 1001 } ] }

def leak2b_revoked_s1 : SliceState :=
  { acts :=
      [ { actId := 1, lane := 1, part := partExport, sender := rAlice, laneStamp := 1, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 10, refTarget := none, ruleDigest := 1001 }
      , { actId := 2, lane := 1, part := partExport, sender := rAlice, laneStamp := 10, partSeq := 2,
          isTaken := true, coreVerdict := .taken, val := 20, refTarget := none, ruleDigest := 1001 } ]
    grants :=
      [ { reader := rBob, lane := 1, part := partExport, startStamp := 1, endStamp := some 3, authEpoch := 1 }
      , { reader := rBob, lane := 1, part := partExport, startStamp := 10, endStamp := none, authEpoch := 2 } ]
    existingParts := [(1, partExport)]
    laneSharedQuotaUsed := [], perSenderQuotaUsed := [], livePushes := [], releases := [] }

def leak2b_revoked_s2 : SliceState :=
  { leak2b_revoked_s1 with
    acts :=
      [ { actId := 1, lane := 1, part := partExport, sender := rAlice, laneStamp := 1, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 10, refTarget := none, ruleDigest := 1001 }
      , { actId := 50, lane := 1, part := partExport, sender := rAlice, laneStamp := 5, partSeq := 2,
          isTaken := true, coreVerdict := .taken, val := 901, refTarget := none, ruleDigest := 1001 }
      , { actId := 51, lane := 1, part := partExport, sender := rAlice, laneStamp := 6, partSeq := 3,
          isTaken := true, coreVerdict := .taken, val := 902, refTarget := none, ruleDigest := 1001 }
      , { actId := 2, lane := 1, part := partExport, sender := rAlice, laneStamp := 10, partSeq := 4,
          isTaken := true, coreVerdict := .taken, val := 20, refTarget := none, ruleDigest := 1001 } ] }

theorem leak_2b_proposed_absolute_partSeq_pregrant_and_revoked_gap :
    (RawSecretEquiv false rBob leak2b_pregrant_s1 leak2b_pregrant_s2 ∧
     pageProposedPartSeqSlice rBob leak2b_pregrant_s1 ≠ pageProposedPartSeqSlice rBob leak2b_pregrant_s2) ∧
    (RawSecretEquiv false rBob leak2b_revoked_s1 leak2b_revoked_s2 ∧
     pageProposedPartSeqSlice rBob leak2b_revoked_s1 ≠ pageProposedPartSeqSlice rBob leak2b_revoked_s2) := by
  have hPre : RawSecretEquiv false rBob leak2b_pregrant_s1 leak2b_pregrant_s2 := by
    let a10Old : SliceAct :=
      { actId := 10, lane := 1, part := partExport, sender := rAlice, laneStamp := 5, partSeq := 1,
        isTaken := true, coreVerdict := .taken, val := 100, refTarget := none, ruleDigest := 1001 }
    let a10New : SliceAct := { a10Old with partSeq := 4 }
    let p1 : SliceAct :=
      { actId := 1, lane := 1, part := partExport, sender := rAlice, laneStamp := 1, partSeq := 1,
        isTaken := true, coreVerdict := .taken, val := 501, refTarget := none, ruleDigest := 1001 }
    let p2 : SliceAct :=
      { actId := 2, lane := 1, part := partExport, sender := rAlice, laneStamp := 2, partSeq := 2,
        isTaken := true, coreVerdict := .taken, val := 502, refTarget := none, ruleDigest := 1001 }
    let p3 : SliceAct :=
      { actId := 3, lane := 1, part := partExport, sender := rAlice, laneStamp := 3, partSeq := 3,
        isTaken := true, coreVerdict := .taken, val := 503, refTarget := none, ruleDigest := 1001 }
    let m1 : SliceState := { leak2b_pregrant_s1 with acts := [a10New] }
    let m2 : SliceState := { leak2b_pregrant_s1 with acts := [p3, a10New] }
    let m3 : SliceState := { leak2b_pregrant_s1 with acts := [p2, p3, a10New] }
    exact .trans (.step (.perturbActCounters leak2b_pregrant_s1 [] [] a10Old 5 4 1001 rfl (Or.inr rfl)))
      (.trans (.step (.insertHiddenAct m1 [] [a10New] p3 rfl (by decide) (Or.inr rfl)))
        (.trans (.step (.insertHiddenAct m2 [] [p3, a10New] p2 rfl (by decide) (Or.inr rfl)))
                (.step (.insertHiddenAct m3 [] [p2, p3, a10New] p1 rfl (by decide) (Or.inr rfl)))))
  have hRev : RawSecretEquiv false rBob leak2b_revoked_s1 leak2b_revoked_s2 := by
    let r1 : SliceAct :=
      { actId := 1, lane := 1, part := partExport, sender := rAlice, laneStamp := 1, partSeq := 1,
        isTaken := true, coreVerdict := .taken, val := 10, refTarget := none, ruleDigest := 1001 }
    let r2Old : SliceAct :=
      { actId := 2, lane := 1, part := partExport, sender := rAlice, laneStamp := 10, partSeq := 2,
        isTaken := true, coreVerdict := .taken, val := 20, refTarget := none, ruleDigest := 1001 }
    let r2New : SliceAct := { r2Old with partSeq := 4 }
    let g1 : SliceAct :=
      { actId := 50, lane := 1, part := partExport, sender := rAlice, laneStamp := 5, partSeq := 2,
        isTaken := true, coreVerdict := .taken, val := 901, refTarget := none, ruleDigest := 1001 }
    let g2 : SliceAct :=
      { actId := 51, lane := 1, part := partExport, sender := rAlice, laneStamp := 6, partSeq := 3,
        isTaken := true, coreVerdict := .taken, val := 902, refTarget := none, ruleDigest := 1001 }
    let m1 : SliceState := { leak2b_revoked_s1 with acts := [r1, r2New] }
    let m2 : SliceState := { leak2b_revoked_s1 with acts := [r1, g2, r2New] }
    exact .trans (.step (.perturbActCounters leak2b_revoked_s1 [r1] [] r2Old 10 4 1001 rfl (Or.inr rfl)))
      (.trans (.step (.insertHiddenAct m1 [r1] [r2New] g2 rfl (by decide) (Or.inr rfl)))
              (.step (.insertHiddenAct m2 [r1] [g2, r2New] g1 rfl (by decide) (Or.inr rfl))))
  exact ⟨⟨hPre, by decide⟩, ⟨hRev, by decide⟩⟩

-- ----------------------------------------------------------------------------
-- LEAK 2c: CRITICAL FINDING ON `S33` RAISABLE REFUSED ACTS!
--          Returning `laneStamp` (as `src-store/MODEL.md#L150` does) on a sender's own
--          `Refused` receipt lets an unauthorized prober count hidden acts!
-- ----------------------------------------------------------------------------

def naiveS33SenderReceipts (r : ReaderId) (s : SliceState) :
    List (ActId × Nat × CoreReceiptVerdict) :=
  (ownSubmittedActs r s).map (fun a => (a.actId, a.laneStamp, a.coreVerdict))

def leak2c_s1 : SliceState :=
  { acts :=
      [ { actId := 1, lane := 1, part := partPrivate, sender := rEve, laneStamp := 1, partSeq := 0,
          isTaken := false, coreVerdict := .refusedStandingOrForm, val := 0, refTarget := none, ruleDigest := 1001 }
      , { actId := 2, lane := 1, part := partPrivate, sender := rEve, laneStamp := 2, partSeq := 0,
          isTaken := false, coreVerdict := .refusedStandingOrForm, val := 0, refTarget := none, ruleDigest := 1001 } ]
    grants := []
    existingParts := [(1, partPrivate)]
    laneSharedQuotaUsed := [], perSenderQuotaUsed := [], livePushes := [], releases := [] }

def leak2c_s2 : SliceState :=
  { leak2c_s1 with
    acts :=
      [ { actId := 1, lane := 1, part := partPrivate, sender := rEve, laneStamp := 1, partSeq := 0,
          isTaken := false, coreVerdict := .refusedStandingOrForm, val := 0, refTarget := none, ruleDigest := 1001 }
      , { actId := 70, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 2, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 801, refTarget := none, ruleDigest := 1001 }
      , { actId := 71, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 3, partSeq := 2,
          isTaken := true, coreVerdict := .taken, val := 802, refTarget := none, ruleDigest := 1001 }
      , { actId := 2, lane := 1, part := partPrivate, sender := rEve, laneStamp := 4, partSeq := 0,
          isTaken := false, coreVerdict := .refusedStandingOrForm, val := 0, refTarget := none, ruleDigest := 1001 } ] }

theorem leak_2c_s33_refused_act_stamp_probe :
    RawSecretEquiv false rEve leak2c_s1 leak2c_s2 ∧
    naiveS33SenderReceipts rEve leak2c_s1 ≠ naiveS33SenderReceipts rEve leak2c_s2 := by
  let e1 : SliceAct :=
    { actId := 1, lane := 1, part := partPrivate, sender := rEve, laneStamp := 1, partSeq := 0,
      isTaken := false, coreVerdict := .refusedStandingOrForm, val := 0, refTarget := none, ruleDigest := 1001 }
  let e2Old : SliceAct :=
    { actId := 2, lane := 1, part := partPrivate, sender := rEve, laneStamp := 2, partSeq := 0,
      isTaken := false, coreVerdict := .refusedStandingOrForm, val := 0, refTarget := none, ruleDigest := 1001 }
  let e2New : SliceAct := { e2Old with laneStamp := 4 }
  let a70 : SliceAct :=
    { actId := 70, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 2, partSeq := 1,
      isTaken := true, coreVerdict := .taken, val := 801, refTarget := none, ruleDigest := 1001 }
  let a71 : SliceAct :=
    { actId := 71, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 3, partSeq := 2,
      isTaken := true, coreVerdict := .taken, val := 802, refTarget := none, ruleDigest := 1001 }
  let m1 : SliceState := { leak2c_s1 with acts := [e1, e2New] }
  let m2 : SliceState := { leak2c_s1 with acts := [e1, a71, e2New] }
  refine ⟨.trans (.step (.perturbActCounters leak2c_s1 [e1] [] e2Old 4 0 1001 rfl (Or.inl rfl)))
            (.trans (.step (.insertHiddenAct m1 [e1] [e2New] a71 rfl (by decide) (Or.inr rfl)))
                    (.step (.insertHiddenAct m2 [e1] [a71, e2New] a70 rfl (by decide) (Or.inr rfl)))),
          by decide⟩

-- ----------------------------------------------------------------------------
-- LEAK 3a: Answer to sender's own act via (i) validator peeking hidden part
--          and (ii) lane-shared (non-isolated) quota!
-- ----------------------------------------------------------------------------

def naiveValidatorAnswer (s : SliceState) (targetSecretVal : Nat) : Bool :=
  s.acts.any (fun a => a.isTaken && a.lane == 1 && a.part == partPrivate && a.val == targetSecretVal)

def naiveSharedQuotaAnswer (s : SliceState) (lid : LaneId) (cap : Nat) : Bool :=
  decide (lookupLaneSharedQuota s lid < cap)

def leak3a_s1 : SliceState :=
  { acts :=
      [ { actId := 1, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 1, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 111, refTarget := none, ruleDigest := 1001 } ]
    grants := [{ reader := rBob, lane := 1, part := partInbox, startStamp := 0, endStamp := none, authEpoch := 1 }]
    existingParts := [(1, partPrivate), (1, partInbox)]
    laneSharedQuotaUsed := [(1, 1)]
    perSenderQuotaUsed  := [(1, partInbox, rBob, 1)]
    livePushes := [], releases := [] }

def leak3a_s2 : SliceState :=
  { leak3a_s1 with
    acts :=
      [ { actId := 1, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 1, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 777, refTarget := none, ruleDigest := 1001 } ]
    laneSharedQuotaUsed := [(1, 5)] }

theorem leak_3a_sender_own_answer_validator_and_shared_quota :
    RawSecretEquiv false rBob leak3a_s1 leak3a_s2 ∧
    naiveValidatorAnswer leak3a_s1 777 ≠ naiveValidatorAnswer leak3a_s2 777 ∧
    naiveSharedQuotaAnswer leak3a_s1 1 5 ≠ naiveSharedQuotaAnswer leak3a_s2 1 5 := by
  let sEmpty : SliceState := { leak3a_s1 with acts := [] }
  let sMid : SliceState :=
    { leak3a_s1 with
      acts :=
        [ { actId := 1, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 1, partSeq := 1,
            isTaken := true, coreVerdict := .taken, val := 777, refTarget := none, ruleDigest := 1001 } ] }
  have hDrop : RawSecretEquiv false rBob sEmpty leak3a_s1 :=
    .step (.insertHiddenAct sEmpty [] []
      { actId := 1, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 1, partSeq := 1,
        isTaken := true, coreVerdict := .taken, val := 111, refTarget := none, ruleDigest := 1001 }
      rfl (by decide) (Or.inr rfl))
  have hIns : RawSecretEquiv false rBob sEmpty sMid :=
    .step (.insertHiddenAct sEmpty [] []
      { actId := 1, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 1, partSeq := 1,
        isTaken := true, coreVerdict := .taken, val := 777, refTarget := none, ruleDigest := 1001 }
      rfl (by decide) (Or.inr rfl))
  have hQ : RawSecretEquiv false rBob sMid leak3a_s2 :=
    .step (.setLaneSharedQuota sMid [(1, 5)])
  exact ⟨.trans (.symm hDrop) (.trans hIns hQ), by decide, by decide⟩

-- ----------------------------------------------------------------------------
-- LEAK 3b, 3c, 3d: `main` Live Push Leaks `A3`, `A4`, `A4-bis`
-- ----------------------------------------------------------------------------

def mainPushStreamA3 (r : ReaderId) (s : SliceState) : List (LaneId × PartId × Nat) :=
  (s.livePushes.filter (fun e =>
    hasClearanceWithEpoch r s.grants e.lane e.part e.factStamp e.commitEpoch ||
    e.rightsSnapshotABAMatched)).map (fun e => (e.lane, e.part, e.factVal))

def mainPushStreamA4 (r : ReaderId) (s : SliceState) : List (LaneId × PartId × Nat) :=
  (s.livePushes.filter (fun e =>
    hasClearanceWithEpoch r s.grants e.lane e.part e.factStamp e.commitEpoch ||
    (e.deliveredBeforeRightsUpdate &&
     s.grants.any (fun g => g.reader == r && g.lane == e.lane && g.part == e.part)))).map
       (fun e => (e.lane, e.part, e.factVal))

def mainPushStreamA4bis (r : ReaderId) (s : SliceState) : List (LaneId × PartId × Nat) :=
  (s.livePushes.filter (fun e =>
    hasClearanceWithEpoch r s.grants e.lane e.part e.factStamp e.commitEpoch ||
    (e.sharedFromEarlierReader &&
     s.grants.any (fun g => g.reader == r && g.lane == e.lane && g.part == e.part)))).map
       (fun e => (e.lane, e.part, e.factVal))

def leak3b_A3_s1 : SliceState :=
  { acts := []
    grants := [{ reader := rBob, lane := 1, part := partExport, startStamp := 10, endStamp := none, authEpoch := 2 }]
    existingParts := [(1, partExport)], laneSharedQuotaUsed := [], perSenderQuotaUsed := []
    livePushes := [], releases := [] }

def leak3b_A3_s2 : SliceState :=
  { leak3b_A3_s1 with
    livePushes :=
      [{ lane := 1, part := partExport, factStamp := 5, factVal := 9999, commitEpoch := 1,
         deliveredBeforeRightsUpdate := false, sharedFromEarlierReader := false,
         rightsSnapshotABAMatched := true }] }

theorem leak_3b_main_push_A3_none_aba :
    RawSecretEquiv false rBob leak3b_A3_s1 leak3b_A3_s2 ∧
    mainPushStreamA3 rBob leak3b_A3_s1 ≠ mainPushStreamA3 rBob leak3b_A3_s2 :=
  ⟨.step (.insertUnauthorizedPush leak3b_A3_s1 [] []
    { lane := 1, part := partExport, factStamp := 5, factVal := 9999, commitEpoch := 1,
      deliveredBeforeRightsUpdate := false, sharedFromEarlierReader := false,
      rightsSnapshotABAMatched := true } rfl rfl), by decide⟩

def leak3c_A4_s1 : SliceState :=
  { acts := []
    grants := [{ reader := rBob, lane := 1, part := partExport, startStamp := 1, endStamp := some 2, authEpoch := 1 }]
    existingParts := [(1, partExport)], laneSharedQuotaUsed := [], perSenderQuotaUsed := []
    livePushes := [], releases := [] }

def leak3c_A4_s2 : SliceState :=
  { leak3c_A4_s1 with
    livePushes :=
      [{ lane := 1, part := partExport, factStamp := 3, factVal := 8888, commitEpoch := 2,
         deliveredBeforeRightsUpdate := true, sharedFromEarlierReader := false,
         rightsSnapshotABAMatched := false }] }

theorem leak_3c_main_push_A4_post_revoke :
    RawSecretEquiv false rBob leak3c_A4_s1 leak3c_A4_s2 ∧
    mainPushStreamA4 rBob leak3c_A4_s1 ≠ mainPushStreamA4 rBob leak3c_A4_s2 :=
  ⟨.step (.insertUnauthorizedPush leak3c_A4_s1 [] []
    { lane := 1, part := partExport, factStamp := 3, factVal := 8888, commitEpoch := 2,
      deliveredBeforeRightsUpdate := true, sharedFromEarlierReader := false,
      rightsSnapshotABAMatched := false } rfl rfl), by decide⟩

def leak3d_A4bis_s1 : SliceState :=
  { acts := []
    grants := [{ reader := rBob, lane := 1, part := partExport, startStamp := 5, endStamp := none, authEpoch := 2 }]
    existingParts := [(1, partExport)], laneSharedQuotaUsed := [], perSenderQuotaUsed := []
    livePushes := [], releases := [] }

def leak3d_A4bis_s2 : SliceState :=
  { leak3d_A4bis_s1 with
    livePushes :=
      [{ lane := 1, part := partExport, factStamp := 1, factVal := 7777, commitEpoch := 1,
         deliveredBeforeRightsUpdate := false, sharedFromEarlierReader := true,
         rightsSnapshotABAMatched := false }] }

theorem leak_3d_main_push_A4bis_shared_pushes_pregrant :
    RawSecretEquiv false rBob leak3d_A4bis_s1 leak3d_A4bis_s2 ∧
    mainPushStreamA4bis rBob leak3d_A4bis_s1 ≠ mainPushStreamA4bis rBob leak3d_A4bis_s2 :=
  ⟨.step (.insertUnauthorizedPush leak3d_A4bis_s1 [] []
    { lane := 1, part := partExport, factStamp := 1, factVal := 7777, commitEpoch := 1,
      deliveredBeforeRightsUpdate := false, sharedFromEarlierReader := true,
      rightsSnapshotABAMatched := false } rfl rfl), by decide⟩

-- ============================================================================
-- 4. PART II: EXACT MENDED READ SLICE & NON-CIRCULAR NON-INTERFERENCE THEOREM
-- ============================================================================

/-- Contiguous 0-based re-indexing helper (pure Lean 4, zero gaps!). -/
def enumFrom {α : Type} : Nat → List α → List (Nat × α)
  | _, []      => []
  | i, x :: xs => (i, x) :: enumFrom (i + 1) xs

/-- Resolve a raw pointer `(lane, part, actId)` to its contiguous 0-based `windowIdx`
    strictly within `vis` (scrubbing raw `actId` completely, closing `W1-11`!). -/
def findWindowIdxAux : Nat → List SliceAct → (LaneId × PartId × ActId) → Option Nat
  | _, [], _ => none
  | idx, a :: rest, ptr =>
    if a.lane == ptr.1 && a.part == ptr.2.1 && a.actId == ptr.2.2 then some idx
    else findWindowIdxAux (idx + 1) rest ptr

def scrubRefToWindowIdx (vis : List SliceAct) (ref : Option (LaneId × PartId × ActId)) :
    Option (LaneId × PartId × Nat) :=
  match ref with
  | none => none
  | some tgt =>
    match findWindowIdxAux 0 vis tgt with
    | some widx => some (tgt.1, tgt.2.1, widx)
    | none      => none

/-- Scrubbed clearance summary (`W1-11` fix): ZERO raw `startStamp` or `endStamp` exposed! -/
structure MendedGrantSummary where
  lane       : LaneId
  part       : PartId
  isStanding : Bool
  authEpoch  : Nat
  deriving DecidableEq, Repr

def grantSummary (g : GrantInterval) : MendedGrantSummary :=
  { lane := g.lane, part := g.part, isStanding := g.endStamp.isNone, authEpoch := g.authEpoch }

def grantSummariesOf (r : ReaderId) (s : SliceState) : List MendedGrantSummary :=
  (grantsOf r s).map grantSummary

/-- A single visible fact in the mended slice (`W1-11` fix):
    - `windowIdx`: contiguous 0-based index strictly within `r`'s visible sequence,
    - ZERO raw `actId`, ZERO `laneStamp`, ZERO `partSeq`,
    - `refTarget`: resolved strictly to `(lane, part, targetWindowIdx)` inside `r`'s slice,
      or `none` if the referenced act is hidden! -/
structure MendedFactEntry where
  windowIdx : Nat
  lane      : LaneId
  part      : PartId
  sender    : ReaderId
  val       : Nat
  refTarget : Option (LaneId × PartId × Nat)
  deriving DecidableEq, Repr

/-- A single `S33` sender receipt in the mended slice (`W1-11` fix):
    - `receiptIdx`: contiguous 0-based per-sender index (ZERO `actId`, `laneStamp`, or `partSeq`!),
    - `verdict`: depends ONLY on core standing/form and sender-isolated quota/view! -/
structure MendedS33Receipt where
  receiptIdx : Nat
  lane       : LaneId
  part       : PartId
  verdict    : CoreReceiptVerdict
  deriving DecidableEq, Repr

/-- Complete mended observation surface for reader `r` (`W1-11` scrubbed). -/
structure MendedView where
  visibleFacts       : List MendedFactEntry
  ownReceipts        : List MendedS33Receipt
  livePushFeed       : List (LaneId × PartId × Nat)
  authorizedReleases : List (ReaderId × Nat)
  activeGrants       : List MendedGrantSummary
  deriving DecidableEq, Repr

def visibleActCore (vis : List SliceAct) (a : SliceAct) :
    LaneId × PartId × ReaderId × Nat × Option (LaneId × PartId × Nat) :=
  (a.lane, a.part, a.sender, a.val, scrubRefToWindowIdx vis a.refTarget)

def ownReceiptCore (a : SliceAct) : LaneId × PartId × CoreReceiptVerdict :=
  (a.lane, a.part, a.coreVerdict)

def authorizedPushCore (r : ReaderId) (s : SliceState) (gsh : Bool := false) :
    List (LaneId × PartId × Nat) :=
  (s.livePushes.filter (fun e =>
    hasClearanceWithEpoch r s.grants e.lane e.part e.factStamp e.commitEpoch gsh)).map
      (fun e => (e.lane, e.part, e.factVal))

def mendedVisibleFacts (r : ReaderId) (s : SliceState) (gsh : Bool := false) :
    List MendedFactEntry :=
  let vis := visibleTakenActs r s gsh
  let cores := vis.map (visibleActCore vis)
  (enumFrom 0 cores).map (fun (idx, (l, p, snd, v, ref)) =>
    { windowIdx := idx, lane := l, part := p, sender := snd, val := v, refTarget := ref })

def mendedS33Receipts (r : ReaderId) (s : SliceState) : List MendedS33Receipt :=
  let recs := (ownSubmittedActs r s).map ownReceiptCore
  (enumFrom 0 recs).map (fun (idx, (l, p, v)) =>
    { receiptIdx := idx, lane := l, part := p, verdict := v })

def mendedFullView (r : ReaderId) (s : SliceState) (gsh : Bool := false) : MendedView :=
  { visibleFacts       := mendedVisibleFacts r s gsh
    ownReceipts        := mendedS33Receipts r s
    livePushFeed       := authorizedPushCore r s gsh
    authorizedReleases := releasesOf r s
    activeGrants       := grantSummariesOf r s }

/-- Mended pointer dereference by slice-local `(lane, part, windowIdx)`:
    returns `some val` iff `(lane, part, windowIdx)` resolves inside `r`'s visible slice,
    and returns `none` UNIFORMLY whether the target is hidden OR does not exist
    (eliminating the `:may-not-see` vs `:not-made` existence oracle AND raw `actId`!). -/
def mendedDeref (r : ReaderId) (s : SliceState) (ptr : LaneId × PartId × Nat)
    (gsh : Bool := false) : Option Nat :=
  match (mendedVisibleFacts r s gsh).find?
    (fun f => f.lane == ptr.1 && f.part == ptr.2.1 && f.windowIdx == ptr.2.2) with
  | some f => some f.val
  | none   => none

/-- Mended validator verdict: any non-release validator is a pure function of the sender's
    `MendedView` (Line 4: "a validator is also a view")! -/
def mendedValidatorVerdict (validator : MendedView → Bool) (r : ReaderId) (s : SliceState)
    (gsh : Bool := false) : Bool :=
  validator (mendedFullView r s gsh)

/-- Mended per-sender isolated inbox quota check (eliminating cross-sender shared-quota oracle!). -/
def mendedPerSenderQuotaCheck (quotaCap : Nat) (r : ReaderId) (s : SliceState)
    (l : LaneId) (p : PartId) : Bool :=
  decide (lookupPerSenderQuota s l p r < quotaCap)

-- ============================================================================
-- 5. Structural Invariance Lemmas for Non-Circular `RawSecretStep`
-- ============================================================================

private theorem enumFrom_map_fst {α : Type} : ∀ (k : Nat) (xs : List α),
    (enumFrom k xs).map Prod.fst = (List.range xs.length).map (fun i => k + i)
  | _, [] => rfl
  | k, _ :: tl => by
      simp only [enumFrom, List.map_cons, List.length_cons, List.range_succ_eq_map,
                 List.map_map, Nat.add_zero]
      congr 1
      rw [enumFrom_map_fst (k + 1) tl]
      have hfun : (fun i => k + 1 + i) = (fun x => k + (x + 1)) := by
        funext x; omega
      simp [Function.comp_def, hfun]

/-- `mendedVisibleFacts` ALWAYS has strictly contiguous 0-based numbering `0, 1, ..., n - 1`
    with ZERO gaps (regardless of hidden parts, pre-grant acts, revoked gaps, or `Refused` acts!). -/
theorem mended_numbering_contiguous_no_gaps (r : ReaderId) (s : SliceState) (gsh : Bool := false) :
    (mendedVisibleFacts r s gsh).map (fun f => f.windowIdx) =
      List.range (mendedVisibleFacts r s gsh).length := by
  unfold mendedVisibleFacts
  dsimp only
  have hlen : ∀ {α : Type} (k : Nat) (xs : List α), (enumFrom k xs).length = xs.length := by
    intro α k xs; induction xs generalizing k with
    | nil => rfl
    | cons _ tl ih => simp [enumFrom, ih]
  rw [List.map_map, List.length_map, hlen]
  have hcomp : ((fun f : MendedFactEntry => f.windowIdx) ∘
      (fun x : Nat × (LaneId × PartId × ReaderId × Nat × Option (LaneId × PartId × Nat)) =>
        { windowIdx := x.1, lane := x.2.1, part := x.2.2.1,
          sender := x.2.2.2.1, val := x.2.2.2.2.1, refTarget := x.2.2.2.2.2 })) = Prod.fst := rfl
  rw [hcomp, enumFrom_map_fst 0]
  simp

private theorem stampInInterval_shift (dStamp st : Nat) (g : GrantInterval) (gsh : Bool) :
    stampInInterval (st + dStamp) (shiftGrant dStamp g) gsh = stampInInterval st g gsh := by
  unfold stampInInterval shiftGrant
  have h1 : decide (g.startStamp + dStamp ≤ st + dStamp) = decide (g.startStamp ≤ st) := by
    by_cases h : g.startStamp ≤ st
    · simp [h]
    · have h' : ¬ (g.startStamp + dStamp ≤ st + dStamp) := by omega
      simp [h, h']
  rw [h1]
  cases hend : g.endStamp with
  | none => rfl
  | some rev =>
    simp only [Option.map_some]
    have h2 : decide (st + dStamp < rev + dStamp) = decide (st < rev) := by
      by_cases h : st < rev
      · simp [h]
      · have h' : ¬ (st + dStamp < rev + dStamp) := by omega
        simp [h, h']
    rw [h2]

private theorem hasClearanceAt_shift (dStamp : Nat) (r : ReaderId) (grants : List GrantInterval)
    (lid : LaneId) (pid : PartId) (st : Nat) (gsh : Bool) :
    hasClearanceAt r (grants.map (shiftGrant dStamp)) lid pid (st + dStamp) gsh =
    hasClearanceAt r grants lid pid st gsh := by
  unfold hasClearanceAt
  rw [List.any_map]
  congr 1
  funext g
  simp only [Function.comp_def]
  rw [stampInInterval_shift]
  rfl

private theorem hasClearanceWithEpoch_shift (dStamp : Nat) (r : ReaderId)
    (grants : List GrantInterval) (lid : LaneId) (pid : PartId) (st epoch : Nat) (gsh : Bool) :
    hasClearanceWithEpoch r (grants.map (shiftGrant dStamp)) lid pid (st + dStamp) epoch gsh =
    hasClearanceWithEpoch r grants lid pid st epoch gsh := by
  unfold hasClearanceWithEpoch
  rw [List.any_map]
  congr 1
  funext g
  simp only [Function.comp_def]
  rw [stampInInterval_shift]
  rfl

private theorem findWindowIdxAux_shift (dStamp dActId : Nat) (l : LaneId) (p : PartId) (aid : ActId) :
    ∀ (idx : Nat) (vis : List SliceAct),
      findWindowIdxAux idx (vis.map (shiftAct dStamp dActId)) (l, p, aid + dActId) =
      findWindowIdxAux idx vis (l, p, aid)
  | _, [] => rfl
  | idx, a :: rest => by
      simp only [List.map_cons, findWindowIdxAux, shiftAct]
      have hbeq : (a.actId + dActId == aid + dActId) = (a.actId == aid) := by
        by_cases h : a.actId = aid
        · subst h; simp
        · have h1 : (a.actId == aid) = false := beq_false_of_ne h
          have h2 : (a.actId + dActId == aid + dActId) = false :=
            beq_false_of_ne (fun heq => h (Nat.add_right_cancel heq))
          rw [h1, h2]
      rw [hbeq]
      split
      · rfl
      · exact findWindowIdxAux_shift dStamp dActId l p aid (idx + 1) rest

private theorem scrubRefToWindowIdx_shift (dStamp dActId : Nat) (vis : List SliceAct)
    (ref : Option (LaneId × PartId × ActId)) :
    scrubRefToWindowIdx (vis.map (shiftAct dStamp dActId)) (shiftRef dActId ref) =
    scrubRefToWindowIdx vis ref := by
  cases ref with
  | none => rfl
  | some tgt =>
    rcases tgt with ⟨l, p, aid⟩
    simp only [shiftRef, scrubRefToWindowIdx, findWindowIdxAux_shift]

private theorem findWindowIdxAux_none_of_not_mem (l : LaneId) (p : PartId) (aid : ActId) :
    ∀ (idx : Nat) (vis : List SliceAct),
      (∀ x ∈ vis, ¬ (x.lane = l ∧ x.part = p ∧ x.actId = aid)) →
      findWindowIdxAux idx vis (l, p, aid) = none
  | _, [], _ => rfl
  | idx, a :: rest, h => by
      simp only [findWindowIdxAux]
      have hcond : (a.lane == l && a.part == p && a.actId == aid) = false := by
        cases hc : (a.lane == l && a.part == p && a.actId == aid) with
        | false => rfl
        | true =>
          simp only [Bool.and_eq_true, beq_iff_eq] at hc
          exact absurd ⟨hc.1.1, hc.1.2, hc.2⟩ (h a (List.mem_cons_self ..))
      rw [hcond]
      exact findWindowIdxAux_none_of_not_mem l p aid (idx + 1) rest
        (fun x hx => h x (List.mem_cons_of_mem a hx))

private theorem findWindowIdxAux_same_keys (ptr : LaneId × PartId × ActId) :
    ∀ (idx : Nat) (xs ys : List SliceAct),
      xs.map (fun a => (a.lane, a.part, a.actId)) = ys.map (fun a => (a.lane, a.part, a.actId)) →
      findWindowIdxAux idx xs ptr = findWindowIdxAux idx ys ptr
  | _, [], [], _ => rfl
  | _, _ :: _, [], h => by simp at h
  | _, [], _ :: _, h => by simp at h
  | idx, a :: xs, b :: ys, h => by
      simp only [List.map_cons, List.cons.injEq, Prod.mk.injEq] at h
      rcases h with ⟨⟨hl, hp, haid⟩, htl⟩
      simp only [findWindowIdxAux, hl, hp, haid]
      split
      · rfl
      · exact findWindowIdxAux_same_keys ptr (idx + 1) xs ys htl

private theorem scrubRefToWindowIdx_same_keys {vis1 vis2 : List SliceAct}
    (hkeys : vis1.map (fun a => (a.lane, a.part, a.actId)) = vis2.map (fun a => (a.lane, a.part, a.actId)))
    (ref : Option (LaneId × PartId × ActId)) :
    scrubRefToWindowIdx vis1 ref = scrubRefToWindowIdx vis2 ref := by
  cases ref with
  | none => rfl
  | some ptr =>
    simp only [scrubRefToWindowIdx, findWindowIdxAux_same_keys ptr 0 vis1 vis2 hkeys]

private theorem scrubRefToWindowIdx_none_of_outside {gsh : Bool} {r : ReaderId} {s : SliceState}
    {ref : Option (LaneId × PartId × ActId)}
    (hout : refPointsOutsideVisible gsh r s ref) :
    scrubRefToWindowIdx (visibleTakenActs r s gsh) ref = none := by
  cases ref with
  | none => rfl
  | some ptr =>
    rcases ptr with ⟨l, p, aid⟩
    simp only [scrubRefToWindowIdx]
    have hnone : findWindowIdxAux 0 (visibleTakenActs r s gsh) (l, p, aid) = none := by
      apply findWindowIdxAux_none_of_not_mem
      intro x hx
      unfold visibleTakenActs at hx
      rw [List.mem_filter] at hx
      simp only [Bool.and_eq_true] at hx
      exact hout x hx.1 hx.2.1 hx.2.2
    rw [hnone]

private theorem hasClearanceAt_insert_other (r : ReaderId) (pre post : List GrantInterval)
    (g : GrantInterval) (hOther : g.reader ≠ r) (lid : LaneId) (pid : PartId) (st : Nat) (gsh : Bool) :
    hasClearanceAt r (pre ++ g :: post) lid pid st gsh =
    hasClearanceAt r (pre ++ post) lid pid st gsh := by
  unfold hasClearanceAt
  have hneq : (g.reader == r) = false := beq_false_of_ne hOther
  simp [List.any_append, hneq]

private theorem hasClearanceWithEpoch_insert_other (r : ReaderId) (pre post : List GrantInterval)
    (g : GrantInterval) (hOther : g.reader ≠ r) (lid : LaneId) (pid : PartId) (st epoch : Nat) (gsh : Bool) :
    hasClearanceWithEpoch r (pre ++ g :: post) lid pid st epoch gsh =
    hasClearanceWithEpoch r (pre ++ post) lid pid st epoch gsh := by
  unfold hasClearanceWithEpoch
  have hneq : (g.reader == r) = false := beq_false_of_ne hOther
  simp [List.any_append, hneq]

private theorem find_insert_false {α : Type} (p : α → Bool) (pre post : List α) (x : α)
    (h : p x = false) :
    (pre ++ x :: post).find? p = (pre ++ post).find? p := by
  induction pre with
  | nil => simp [h]
  | cons hd tl ih =>
    simp only [List.cons_append, List.find?]
    cases p hd <;> simp [ih]

/-- Single-step soundness of `RawSecretStep` on BOTH `mendedFullView` and `lookupPerSenderQuota`. -/
theorem rawSecretStep_preserves {gsh : Bool} {r : ReaderId} {s1 s2 : SliceState}
    (hstep : RawSecretStep gsh r s1 s2) :
    mendedFullView r s1 gsh = mendedFullView r s2 gsh ∧
    (∀ l p, lookupPerSenderQuota s1 l p r = lookupPerSenderQuota s2 l p r) := by
  cases hstep with
  | insertHiddenAct pre post a hActs hNotOwn hHidden =>
    have hVis : visibleTakenActs r { s1 with acts := pre ++ a :: post } gsh =
                visibleTakenActs r s1 gsh := by
      unfold visibleTakenActs
      rw [hActs]
      have ha : (a.isTaken && hasClearanceAt r s1.grants a.lane a.part a.laneStamp gsh) = false := by
        rcases hHidden with hf | hnc
        · simp [hf]
        · simp [hnc]
      simp [List.filter_append, ha]
    have hOwn : ownSubmittedActs r { s1 with acts := pre ++ a :: post } = ownSubmittedActs r s1 := by
      unfold ownSubmittedActs
      rw [hActs]
      have hne : (a.sender == r) = false := beq_false_of_ne hNotOwn
      simp [List.filter_append, hne]
    refine ⟨?_, fun _ _ => rfl⟩
    unfold mendedFullView mendedVisibleFacts mendedS33Receipts authorizedPushCore releasesOf grantSummariesOf grantsOf
    rw [hVis, hOwn]

  | alterHiddenRef pre post a ref' hActs hOldOut hNewOut =>
    let a' : SliceAct := { a with refTarget := ref' }
    let s' : SliceState := { s1 with acts := pre ++ a' :: post }
    let vis1 := visibleTakenActs r s1 gsh
    let vis2 := visibleTakenActs r s' gsh
    let keep : SliceAct → Bool := fun x => x.isTaken && hasClearanceAt r s1.grants x.lane x.part x.laneStamp gsh
    have hKeepEq : keep a' = keep a := rfl
    have hVis1 : vis1 = pre.filter keep ++ (if keep a then [a] else []) ++ post.filter keep := by
      change (s1.acts.filter keep) = _
      rw [hActs]
      cases hk : keep a <;> simp [List.filter_append, hk]
    have hVis2 : vis2 = pre.filter keep ++ (if keep a then [a'] else []) ++ post.filter keep := by
      change ((pre ++ a' :: post).filter keep) = _
      cases hk : keep a <;> simp [List.filter_append, hKeepEq, hk]
    have hKeys : vis1.map (fun x => (x.lane, x.part, x.actId)) =
                 vis2.map (fun x => (x.lane, x.part, x.actId)) := by
      rw [hVis1, hVis2]
      cases hk : keep a <;> simp [a']
    have hCoreEq : vis1.map (visibleActCore vis1) = vis2.map (visibleActCore vis2) := by
      have hMapSame : ∀ xs : List SliceAct,
          xs.map (visibleActCore vis1) = xs.map (visibleActCore vis2) := by
        intro xs
        apply List.map_congr_left
        intro x _
        unfold visibleActCore
        rw [scrubRefToWindowIdx_same_keys hKeys x.refTarget]
      rw [hMapSame vis1]
      have hMid : visibleActCore vis2 a = visibleActCore vis2 a' := by
        unfold visibleActCore
        have h1 : scrubRefToWindowIdx vis2 a.refTarget = none := by
          rw [← scrubRefToWindowIdx_same_keys hKeys]
          exact scrubRefToWindowIdx_none_of_outside hOldOut
        have h2 : scrubRefToWindowIdx vis2 a'.refTarget = none := by
          rw [← scrubRefToWindowIdx_same_keys hKeys]
          exact scrubRefToWindowIdx_none_of_outside hNewOut
        simp only [a', h1, h2]
      have hL : vis1.map (visibleActCore vis2) =
                (pre.filter keep ++ (if keep a then [a] else []) ++ post.filter keep).map (visibleActCore vis2) :=
        congrArg (List.map (visibleActCore vis2)) hVis1
      have hR : vis2.map (visibleActCore vis2) =
                (pre.filter keep ++ (if keep a then [a'] else []) ++ post.filter keep).map (visibleActCore vis2) :=
        congrArg (List.map (visibleActCore vis2)) hVis2
      rw [hL, hR]
      cases hk : keep a with
      | false => simp
      | true => simp [hMid]
    have hOwnEq : (ownSubmittedActs r s1).map ownReceiptCore =
                  (ownSubmittedActs r s').map ownReceiptCore := by
      unfold ownSubmittedActs
      rw [hActs]
      simp only [s', List.filter_append, List.filter_cons, List.map_append]
      cases ha : (a.sender == r) <;> simp [a', ownReceiptCore]
    have hMV : mendedVisibleFacts r s1 gsh = mendedVisibleFacts r s' gsh := by
      unfold mendedVisibleFacts
      dsimp only
      exact congrArg (fun cs => (enumFrom 0 cs).map (fun (idx, (l, p, snd, v, ref)) =>
        ({ windowIdx := idx, lane := l, part := p, sender := snd, val := v, refTarget := ref } : MendedFactEntry))) hCoreEq
    have hMR : mendedS33Receipts r s1 = mendedS33Receipts r s' := by
      unfold mendedS33Receipts
      dsimp only
      exact congrArg (fun rs => (enumFrom 0 rs).map (fun (idx, (l, p, v)) =>
        ({ receiptIdx := idx, lane := l, part := p, verdict := v } : MendedS33Receipt))) hOwnEq
    refine ⟨?_, fun _ _ => rfl⟩
    unfold mendedFullView
    rw [hMV, hMR]
    rfl

  | perturbActCounters pre post a st' pSeq' dig' hActs hVisSame =>
    let a' : SliceAct := { a with laneStamp := st', partSeq := pSeq', ruleDigest := dig' }
    let s' : SliceState := { s1 with acts := pre ++ a' :: post }
    let vis1 := visibleTakenActs r s1 gsh
    let vis2 := visibleTakenActs r s' gsh
    let keep : SliceAct → Bool := fun x => x.isTaken && hasClearanceAt r s1.grants x.lane x.part x.laneStamp gsh
    have hKeepEq : keep a' = keep a := by
      rcases hVisSame with hf | hEq
      · simp [keep, a', hf]
      · simp [keep, a', hEq]
    have hVis1 : vis1 = pre.filter keep ++ (if keep a then [a] else []) ++ post.filter keep := by
      change (s1.acts.filter keep) = _
      rw [hActs]
      cases hk : keep a <;> simp [List.filter_append, hk]
    have hVis2 : vis2 = pre.filter keep ++ (if keep a then [a'] else []) ++ post.filter keep := by
      change ((pre ++ a' :: post).filter keep) = _
      cases hk : keep a <;> simp [List.filter_append, hKeepEq, hk]
    have hKeys : vis1.map (fun x => (x.lane, x.part, x.actId)) =
                 vis2.map (fun x => (x.lane, x.part, x.actId)) := by
      rw [hVis1, hVis2]
      cases hk : keep a <;> simp [a']
    have hCoreEq : vis1.map (visibleActCore vis1) = vis2.map (visibleActCore vis2) := by
      have hMapSame : ∀ xs : List SliceAct,
          xs.map (visibleActCore vis1) = xs.map (visibleActCore vis2) := by
        intro xs
        apply List.map_congr_left
        intro x _
        unfold visibleActCore
        rw [scrubRefToWindowIdx_same_keys hKeys x.refTarget]
      rw [hMapSame vis1]
      have hMid : visibleActCore vis2 a = visibleActCore vis2 a' := rfl
      have hL : vis1.map (visibleActCore vis2) =
                (pre.filter keep ++ (if keep a then [a] else []) ++ post.filter keep).map (visibleActCore vis2) :=
        congrArg (List.map (visibleActCore vis2)) hVis1
      have hR : vis2.map (visibleActCore vis2) =
                (pre.filter keep ++ (if keep a then [a'] else []) ++ post.filter keep).map (visibleActCore vis2) :=
        congrArg (List.map (visibleActCore vis2)) hVis2
      rw [hL, hR]
      cases hk : keep a with
      | false => simp
      | true => simp [hMid]
    have hOwnEq : (ownSubmittedActs r s1).map ownReceiptCore =
                  (ownSubmittedActs r s').map ownReceiptCore := by
      unfold ownSubmittedActs
      rw [hActs]
      simp only [s', List.filter_append, List.filter_cons, List.map_append]
      cases ha : (a.sender == r) <;> simp [a', ownReceiptCore]
    have hMV : mendedVisibleFacts r s1 gsh = mendedVisibleFacts r s' gsh := by
      unfold mendedVisibleFacts
      dsimp only
      exact congrArg (fun cs => (enumFrom 0 cs).map (fun (idx, (l, p, snd, v, ref)) =>
        ({ windowIdx := idx, lane := l, part := p, sender := snd, val := v, refTarget := ref } : MendedFactEntry))) hCoreEq
    have hMR : mendedS33Receipts r s1 = mendedS33Receipts r s' := by
      unfold mendedS33Receipts
      dsimp only
      exact congrArg (fun rs => (enumFrom 0 rs).map (fun (idx, (l, p, v)) =>
        ({ receiptIdx := idx, lane := l, part := p, verdict := v } : MendedS33Receipt))) hOwnEq
    refine ⟨?_, fun _ _ => rfl⟩
    unfold mendedFullView
    rw [hMV, hMR]
    rfl

  | shiftStampsAndActIds dStamp dActId =>
    have hVisShift : visibleTakenActs r (shiftSliceState dStamp dActId s1) gsh =
                     (visibleTakenActs r s1 gsh).map (shiftAct dStamp dActId) := by
      unfold visibleTakenActs shiftSliceState
      rw [List.filter_map]
      congr 1
      apply List.filter_congr
      intro a _
      simp only [Function.comp_def, shiftAct, hasClearanceAt_shift]
    have hVisCore : (visibleTakenActs r (shiftSliceState dStamp dActId s1) gsh).map
                      (visibleActCore (visibleTakenActs r (shiftSliceState dStamp dActId s1) gsh)) =
                    (visibleTakenActs r s1 gsh).map (visibleActCore (visibleTakenActs r s1 gsh)) := by
      rw [hVisShift, List.map_map]
      apply List.map_congr_left
      intro a _
      simp only [Function.comp_def, visibleActCore, shiftAct, scrubRefToWindowIdx_shift]
    have hOwnCore : (ownSubmittedActs r (shiftSliceState dStamp dActId s1)).map ownReceiptCore =
                    (ownSubmittedActs r s1).map ownReceiptCore := by
      unfold ownSubmittedActs shiftSliceState
      rw [List.filter_map, List.map_map]
      congr 1
    have hPush : authorizedPushCore r (shiftSliceState dStamp dActId s1) gsh =
                 authorizedPushCore r s1 gsh := by
      unfold authorizedPushCore shiftSliceState
      rw [List.filter_map, List.map_map]
      have hfilt : s1.livePushes.filter ((fun e =>
          hasClearanceWithEpoch r (s1.grants.map (shiftGrant dStamp)) e.lane e.part e.factStamp e.commitEpoch gsh) ∘
          shiftPush dStamp) =
          s1.livePushes.filter (fun e =>
            hasClearanceWithEpoch r s1.grants e.lane e.part e.factStamp e.commitEpoch gsh) := by
        apply List.filter_congr
        intro e _
        simp only [Function.comp_def, shiftPush, hasClearanceWithEpoch_shift]
      rw [hfilt]
      rfl
    have hGrants : grantSummariesOf r (shiftSliceState dStamp dActId s1) = grantSummariesOf r s1 := by
      unfold grantSummariesOf grantsOf shiftSliceState
      rw [List.filter_map, List.map_map]
      have hfilt : s1.grants.filter ((fun g => g.reader == r) ∘ shiftGrant dStamp) =
                   s1.grants.filter (fun g => g.reader == r) := by
        apply List.filter_congr
        intro g _; rfl
      rw [hfilt]
      apply List.map_congr_left
      intro g _
      simp only [Function.comp_def, grantSummary, shiftGrant]
      cases g.endStamp <;> rfl
    refine ⟨?_, fun _ _ => rfl⟩
    unfold mendedFullView mendedVisibleFacts mendedS33Receipts
    dsimp only
    rw [hVisCore, hOwnCore, hPush, hGrants]
    rfl

  | insertOtherGrant pre post g hGrants hOther =>
    have hVis : visibleTakenActs r { s1 with grants := pre ++ g :: post } gsh =
                visibleTakenActs r s1 gsh := by
      unfold visibleTakenActs
      rw [hGrants]
      apply List.filter_congr
      intro a _
      simp only [hasClearanceAt_insert_other r pre post g hOther]
    have hPush : authorizedPushCore r { s1 with grants := pre ++ g :: post } gsh =
                 authorizedPushCore r s1 gsh := by
      unfold authorizedPushCore
      rw [hGrants]
      congr 1
      apply List.filter_congr
      intro e _
      exact hasClearanceWithEpoch_insert_other r pre post g hOther e.lane e.part e.factStamp e.commitEpoch gsh
    have hGr : grantSummariesOf r { s1 with grants := pre ++ g :: post } = grantSummariesOf r s1 := by
      unfold grantSummariesOf grantsOf
      rw [hGrants]
      have hne : (g.reader == r) = false := beq_false_of_ne hOther
      simp [List.filter_append, hne]
    refine ⟨?_, fun _ _ => rfl⟩
    unfold mendedFullView mendedVisibleFacts mendedS33Receipts
    dsimp only
    rw [hVis, hPush, hGr]
    rfl

  | insertExistingPart pre post ep hParts =>
    exact ⟨rfl, fun _ _ => rfl⟩

  | setLaneSharedQuota q' =>
    exact ⟨rfl, fun _ _ => rfl⟩

  | insertOtherSenderQuota pre post l p r' n hQuota hOther =>
    refine ⟨rfl, fun l0 p0 => ?_⟩
    unfold lookupPerSenderQuota
    rw [hQuota]
    have hne : (l == l0 && p == p0 && r' == r) = false := by
      have hr : (r' == r) = false := beq_false_of_ne hOther
      simp [hr]
    rw [find_insert_false (fun (l', p', r'', _) => l' == l0 && p' == p0 && r'' == r) pre post (l, p, r', n) hne]

  | insertUnauthorizedPush pre post e hPushes hUnauth =>
    have hPush : authorizedPushCore r { s1 with livePushes := pre ++ e :: post } gsh =
                 authorizedPushCore r s1 gsh := by
      unfold authorizedPushCore
      rw [hPushes]
      simp [List.filter_append, hUnauth]
    refine ⟨?_, fun _ _ => rfl⟩
    unfold mendedFullView
    rw [hPush]
    rfl

  | perturbPushMeta pre post e st' bRev bShared bABA hPushes hAuthSame =>
    let e' : LivePushEvent :=
      { e with factStamp := st', deliveredBeforeRightsUpdate := bRev,
               sharedFromEarlierReader := bShared, rightsSnapshotABAMatched := bABA }
    have hPush : authorizedPushCore r { s1 with livePushes := pre ++ e' :: post } gsh =
                 authorizedPushCore r s1 gsh := by
      unfold authorizedPushCore
      rw [hPushes]
      simp only [List.filter_append, List.filter_cons, List.map_append]
      change _ = (pre.filter _).map _ ++ ((if hasClearanceWithEpoch r s1.grants e.lane e.part e.factStamp e.commitEpoch gsh then e :: post.filter _ else post.filter _).map _)
      rw [← hAuthSame]
      cases hasClearanceWithEpoch r s1.grants e.lane e.part e.factStamp e.commitEpoch gsh <;> simp [e']
    refine ⟨?_, fun _ _ => rfl⟩
    unfold mendedFullView
    rw [hPush]
    rfl

  | insertOtherRelease pre post rc v hRels hOther =>
    have hRel : releasesOf r { s1 with releases := pre ++ (rc, v) :: post } = releasesOf r s1 := by
      unfold releasesOf
      rw [hRels]
      have hne : (rc == r) = false := beq_false_of_ne hOther
      simp [List.filter_append, hne]
    refine ⟨?_, fun _ _ => rfl⟩
    unfold mendedFullView
    rw [hRel]
    rfl

/-- MAIN NON-CIRCULAR NON-INTERFERENCE THEOREM (`mended_slice_noninterference`, Line 4 & §2.2 #6):
    Under non-circular `RawSecretEquiv gsh r s1 s2` (for BOTH `grantSeesHistory = false` and `true`),
    ALL FOUR mended observation surfaces are provably IDENTICAL:
    1. Full `mendedFullView` (contiguously re-indexed visible facts with scrubbed refs & NO raw `actId`,
       separate `S33` receipt channel with NO `actId`/`laneStamp`/`partSeq`,
       commit-epoch-checked live push stream, releases, and `MendedGrantSummary` with NO `startStamp`/`endStamp`),
    2. Cross-part & cross-line slice-local pointer dereferencing `mendedDeref` (uniform `none`),
    3. Every pure view-contained validator verdict `mendedValidatorVerdict`,
    4. Every per-sender isolated quota check `mendedPerSenderQuotaCheck`.
    Closes ALL 9 leaks (`1a`..`3d`) AND red-team `W1-11` simultaneously! -/
theorem mended_slice_noninterference
    (gsh : Bool) (r : ReaderId) (s1 s2 : SliceState)
    (heq : RawSecretEquiv gsh r s1 s2)
    (ptr : LaneId × PartId × Nat)
    (validator : MendedView → Bool)
    (quotaCap : Nat) (l : LaneId) (p : PartId) :
    mendedFullView r s1 gsh = mendedFullView r s2 gsh ∧
    mendedDeref r s1 ptr gsh = mendedDeref r s2 ptr gsh ∧
    mendedValidatorVerdict validator r s1 gsh = mendedValidatorVerdict validator r s2 gsh ∧
    mendedPerSenderQuotaCheck quotaCap r s1 l p = mendedPerSenderQuotaCheck quotaCap r s2 l p := by
  have hCore : mendedFullView r s1 gsh = mendedFullView r s2 gsh ∧
               (∀ l0 p0, lookupPerSenderQuota s1 l0 p0 r = lookupPerSenderQuota s2 l0 p0 r) := by
    induction heq with
    | refl _ => exact ⟨rfl, fun _ _ => rfl⟩
    | step hst => exact rawSecretStep_preserves hst
    | symm _ ih => exact ⟨ih.1.symm, fun l0 p0 => (ih.2 l0 p0).symm⟩
    | trans _ _ ih1 ih2 => exact ⟨ih1.1.trans ih2.1, fun l0 p0 => (ih1.2 l0 p0).trans (ih2.2 l0 p0)⟩
  have hFull := hCore.1
  have hVis : mendedVisibleFacts r s1 gsh = mendedVisibleFacts r s2 gsh := by
    have := congrArg MendedView.visibleFacts hFull
    exact this
  refine ⟨hFull, ?_, ?_, ?_⟩
  · unfold mendedDeref; rw [hVis]
  · unfold mendedValidatorVerdict; rw [hFull]
  · unfold mendedPerSenderQuotaCheck; rw [hCore.2 l p]

-- ============================================================================
-- 6. EXPLICIT RED-TEAM `W1-11` ANTI-REGRESSION CLOSURE
-- ============================================================================

/-- Exact sequential-stamp world 1 from red-team `W1-11` (zero hidden pre-grant acts). -/
def w11_seqWorldNoSecrets : SliceState :=
  { acts :=
      [ { actId := 1, lane := 1, part := partExport, sender := rAlice, laneStamp := 1, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 100, refTarget := none, ruleDigest := 1001 } ]
    grants :=
      [ { reader := rBob, lane := 1, part := partExport, startStamp := 1, endStamp := none, authEpoch := 1 } ]
    existingParts := [(1, partExport)]
    laneSharedQuotaUsed := [], perSenderQuotaUsed := [], livePushes := [], releases := [] }

/-- Exact sequential-stamp world 2 from red-team `W1-11` (3 hidden `partPrivate` acts before Bob
    is granted at sequential `startStamp := 4`, pushing Bob's visible act to `actId := 4, laneStamp := 4`). -/
def w11_seqWorldWithThreeHiddenPreGrantActs : SliceState :=
  { acts :=
      [ { actId := 1, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 1, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 501, refTarget := none, ruleDigest := 1001 }
      , { actId := 2, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 2, partSeq := 2,
          isTaken := true, coreVerdict := .taken, val := 502, refTarget := none, ruleDigest := 1001 }
      , { actId := 3, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 3, partSeq := 3,
          isTaken := true, coreVerdict := .taken, val := 503, refTarget := none, ruleDigest := 1001 }
      , { actId := 4, lane := 1, part := partExport, sender := rAlice, laneStamp := 4, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 100, refTarget := none, ruleDigest := 1001 } ]
    grants :=
      [ { reader := rBob, lane := 1, part := partExport, startStamp := 4, endStamp := none, authEpoch := 1 } ]
    existingParts := [(1, partPrivate), (1, partExport)]
    laneSharedQuotaUsed := [], perSenderQuotaUsed := [], livePushes := [], releases := [] }

/-- `W1-11` ANTI-REGRESSION THEOREM:
    Under BOTH `grantSeesHistory = false` and `true`, the exact sequential-stamp red-team worlds
    `w11_seqWorldNoSecrets` and `w11_seqWorldWithThreeHiddenPreGrantActs` are non-circularly
    equivalent (`RawSecretEquiv`) AND produce IDENTICAL `mendedFullView` (no `startStamp`,
    no `endStamp`, no raw `actId` leak!). -/
theorem mended_slice_closes_W1_11_startStamp_and_actId (gsh : Bool) :
    RawSecretEquiv gsh rBob w11_seqWorldNoSecrets w11_seqWorldWithThreeHiddenPreGrantActs ∧
    mendedFullView rBob w11_seqWorldNoSecrets gsh =
      mendedFullView rBob w11_seqWorldWithThreeHiddenPreGrantActs gsh ∧
    (mendedFullView rBob w11_seqWorldNoSecrets gsh).visibleFacts.length = 1 ∧
    (mendedFullView rBob w11_seqWorldNoSecrets gsh).activeGrants =
      [{ lane := 1, part := partExport, isStanding := true, authEpoch := 1 }] := by
  let s1 := shiftSliceState 3 3 w11_seqWorldNoSecrets
  let a4 : SliceAct :=
    { actId := 4, lane := 1, part := partExport, sender := rAlice, laneStamp := 4, partSeq := 1,
      isTaken := true, coreVerdict := .taken, val := 100, refTarget := none, ruleDigest := 1001 }
  let h1 : SliceAct :=
    { actId := 1, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 1, partSeq := 1,
      isTaken := true, coreVerdict := .taken, val := 501, refTarget := none, ruleDigest := 1001 }
  let h2 : SliceAct :=
    { actId := 2, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 2, partSeq := 2,
      isTaken := true, coreVerdict := .taken, val := 502, refTarget := none, ruleDigest := 1001 }
  let h3 : SliceAct :=
    { actId := 3, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 3, partSeq := 3,
      isTaken := true, coreVerdict := .taken, val := 503, refTarget := none, ruleDigest := 1001 }
  let s2 : SliceState := { s1 with acts := [h3, a4] }
  let s3 : SliceState := { s1 with acts := [h2, h3, a4] }
  let s4 : SliceState := { s1 with acts := [h1, h2, h3, a4] }
  have hStep0 : RawSecretEquiv gsh rBob w11_seqWorldNoSecrets s1 :=
    .step (.shiftStampsAndActIds w11_seqWorldNoSecrets 3 3)
  have hStep1 : RawSecretEquiv gsh rBob s1 s2 :=
    .step (.insertHiddenAct s1 [] [a4] h3 rfl (by decide) (Or.inr (by cases gsh <;> rfl)))
  have hStep2 : RawSecretEquiv gsh rBob s2 s3 :=
    .step (.insertHiddenAct s2 [] [h3, a4] h2 rfl (by decide) (Or.inr (by cases gsh <;> rfl)))
  have hStep3 : RawSecretEquiv gsh rBob s3 s4 :=
    .step (.insertHiddenAct s3 [] [h2, h3, a4] h1 rfl (by decide) (Or.inr (by cases gsh <;> rfl)))
  have hStep4 : RawSecretEquiv gsh rBob s4 w11_seqWorldWithThreeHiddenPreGrantActs :=
    .step (.insertExistingPart s4 [] [(1, partExport)] (1, partPrivate) rfl)
  have hEqv : RawSecretEquiv gsh rBob w11_seqWorldNoSecrets w11_seqWorldWithThreeHiddenPreGrantActs :=
    .trans hStep0 (.trans hStep1 (.trans hStep2 (.trans hStep3 hStep4)))
  have hView := (mended_slice_noninterference gsh rBob _ _ hEqv (1, partExport, 0) (fun _ => true) 1 1 partExport).1
  exact ⟨hEqv, hView, by cases gsh <;> rfl, by cases gsh <;> rfl⟩

-- ============================================================================
-- 7. DIRECT `Core.Waist1State → ReadSlice.SliceState` BRIDGE (`W1-11` Core Seam)
-- ============================================================================

/-- Tag a `Core.Principal` into `ReaderId` so `none` (`0`) never collides with any principal (`id + 1`). -/
def readerTag (p : Principal) : ReaderId := p.id + 1

def optSenderTag : Option Principal → ReaderId
  | some p => readerTag p
  | none   => 0

def valTag : ConcreteVal → Nat
  | .atom n       => n
  | .text s       => s.length
  | .ptr l _ _    => l
  | .voucher vc   => vc.voucherId
  | .pair a _     => valTag a

def coreVerdictToSlice : Verdict → CoreReceiptVerdict
  | .taken                   => .taken
  | .refused .budgetExceeded => .refusedSenderQuota
  | .refused _               => .refusedStandingOrForm

/-- Check whether ANY standing `:see` permission in `perms` covers `(lid, pid)` for principal ID `rid`. -/
def hasSeeIdOn {R : Type} [RightLattice R] (perms : List (PermRecord R))
    (lid : LaneId) (pid : PartId) (rid : Nat) : Bool :=
  perms.any (fun p =>
    p.lane == lid &&
    p.holder.id == rid &&
    partScopeContains p.part (some pid) &&
    permStands perms p.permId &&
    RightLattice.allowsSee (effectiveRights perms p.permId))

def projectCoreEntry (e : JudgedEntry ConcreteVal Nat) : SliceAct :=
  { actId       := e.entryIdx
    lane        := e.lane
    part        := e.part
    sender      := optSenderTag e.sender
    laneStamp   := e.basePoint
    partSeq     := e.entryIdx
    isTaken     := (e.verdict == .taken)
    coreVerdict := coreVerdictToSlice e.verdict
    val         := match e.payload with | some v => valTag v | none => 0
    refTarget   := none
    ruleDigest  := e.ruleDigest }

def projectCoreGrants (perms : List (PermRecord StdRight)) (knownParts : List PartId) :
    List GrantInterval :=
  perms.flatMap (fun p =>
    if permStands perms p.permId && RightLattice.allowsSee (effectiveRights perms p.permId) then
      match p.part with
      | some pid =>
        [{ reader := readerTag p.holder, lane := p.lane, part := pid,
           startStamp := 0, endStamp := none, authEpoch := p.permId }]
      | none =>
        knownParts.map (fun pid =>
          { reader := readerTag p.holder, lane := p.lane, part := pid,
            startStamp := 0, endStamp := none, authEpoch := p.permId })
    else [])

def projectCoreReleases (rels : List ReleaseRecord) : List (ReaderId × Nat) :=
  rels.map (fun rr => (readerTag rr.authorizedBy, rr.sourcePart))

/-- Direct projection from `Core.Waist1State` to `ReadSlice.SliceState`. -/
def projectCoreToSlice (knownParts : List PartId)
    (s : Waist1State ConcreteVal StdRight Nat) : SliceState :=
  { acts                := s.ledger.map projectCoreEntry
    grants              := projectCoreGrants s.perms knownParts
    existingParts       := s.lanes.flatMap (fun l => knownParts.map (fun pid => (l.laneId, pid)))
    laneSharedQuotaUsed := []
    perSenderQuotaUsed  := []
    livePushes          := []
    releases            := projectCoreReleases s.releases }

private theorem projectCoreGrants_no_clearance
    (gsh : Bool) (perms : List (PermRecord StdRight)) (knownParts : List PartId)
    (lid : LaneId) (pid : PartId) (reader : Principal) (st : Nat)
    (hNoSee : hasSeeIdOn perms lid pid reader.id = false) :
    hasClearanceAt (readerTag reader) (projectCoreGrants perms knownParts) lid pid st gsh = false := by
  cases hc : hasClearanceAt (readerTag reader) (projectCoreGrants perms knownParts) lid pid st gsh with
  | false => rfl
  | true =>
    exfalso
    unfold hasClearanceAt at hc
    rw [List.any_eq_true] at hc
    rcases hc with ⟨g, hgMem, hgPred⟩
    simp only [Bool.and_eq_true, beq_iff_eq] at hgPred
    rcases hgPred with ⟨⟨⟨hgReader, hgLane⟩, hgPart⟩, _⟩
    unfold projectCoreGrants at hgMem
    rw [List.mem_flatMap] at hgMem
    rcases hgMem with ⟨p, hpMem, hgIn⟩
    cases hok : (permStands perms p.permId && RightLattice.allowsSee (effectiveRights perms p.permId)) with
    | false => simp [hok] at hgIn
    | true =>
      simp only [hok, ↓reduceIte] at hgIn
      simp only [Bool.and_eq_true] at hok
      have hHit : hasSeeIdOn perms lid pid reader.id = true := by
        unfold hasSeeIdOn
        rw [List.any_eq_true]
        refine ⟨p, hpMem, ?_⟩
        cases hpPart : p.part with
        | some pid' =>
          simp only [hpPart, List.mem_singleton] at hgIn
          subst hgIn
          dsimp only at hgReader hgLane hgPart
          have hid : p.holder.id = reader.id := Nat.succ.inj hgReader
          simp [hgLane, hid, partScopeContains, hgPart, hok.1, hok.2]
        | none =>
          simp only [hpPart, List.mem_map] at hgIn
          rcases hgIn with ⟨pid', _, hEq⟩
          subst hEq
          dsimp only at hgReader hgLane hgPart
          have hid : p.holder.id = reader.id := Nat.succ.inj hgReader
          simp [hgLane, hid, partScopeContains, hok.1, hok.2]
      rw [hNoSee] at hHit
      exact Bool.noConfusion hHit

private theorem updateLane_lastBasePoint_laneIds {P : Type} (lanes : List (LaneMeta P))
    (lid : LaneId) (bp : P) :
    (updateLane lanes lid (fun lm => { lm with lastBasePoint := bp })).map (fun l => l.laneId) =
    lanes.map (fun l => l.laneId) := by
  unfold updateLane
  rw [List.map_map]
  apply List.map_congr_left
  intro l _
  simp only [Function.comp_def]
  split <;> rfl

private theorem flatMap_eq_of_map_laneId_eq {P : Type} (knownParts : List PartId)
    {l1 l2 : List (LaneMeta P)}
    (h : l1.map (fun l => l.laneId) = l2.map (fun l => l.laneId)) :
    l1.flatMap (fun l => knownParts.map (fun pid => (l.laneId, pid))) =
    l2.flatMap (fun l => knownParts.map (fun pid => (l.laneId, pid))) := by
  have h1 : ∀ ls : List (LaneMeta P),
      ls.flatMap (fun l => knownParts.map (fun pid => (l.laneId, pid))) =
      (ls.map (fun l => l.laneId)).flatMap (fun lid => knownParts.map (fun pid => (lid, pid))) := by
    intro ls
    induction ls with
    | nil => rfl
    | cons hd tl ih => simp [List.flatMap_cons, ih]
  rw [h1 l1, h1 l2, h]

private theorem core_writeFact_step_shape
    (cfg : Waist1Config) (s : Waist1State ConcreteVal StdRight Nat)
    (reader : Principal)
    (lid : LaneId) (pid : PartId) (auth : AuthProof) (actPerm : PermId)
    (entity key : Nat) (val : ConcreteVal) (origin : FactOrigin)
    (readsFrom : List (LaneId × PartId)) (stripProm : Bool)
    (seedSlots : List (LaneId × Nat)) (bp steps bytes : Nat)
    (hOtherSender : ∀ who, auth.claimedPrincipal = some who → who.id ≠ reader.id) :
    let s' := executeAct cfg s
      (.writeFact lid pid auth actPerm entity key val origin readsFrom stripProm seedSlots bp steps bytes)
    ∃ e,
      s'.perms = s.perms ∧
      s'.releases = s.releases ∧
      s'.lanes.map (fun l => l.laneId) = s.lanes.map (fun l => l.laneId) ∧
      s'.ledger = s.ledger ++ [e] ∧
      optSenderTag e.sender ≠ readerTag reader ∧
      ((e.verdict == .taken) = false ∨ (e.lane = lid ∧ e.part = pid)) := by
  have hNotEq : optSenderTag auth.claimedPrincipal ≠ readerTag reader := by
    cases hcl : auth.claimedPrincipal with
    | none =>
      intro hEq
      exact Nat.zero_ne_add_one reader.id hEq
    | some who =>
      intro hEq
      exact hOtherSender who hcl (Nat.succ.inj hEq)
  let P : Waist1State ConcreteVal StdRight Nat → Prop := fun s' =>
    ∃ e,
      s'.perms = s.perms ∧
      s'.releases = s.releases ∧
      s'.lanes.map (fun l => l.laneId) = s.lanes.map (fun l => l.laneId) ∧
      s'.ledger = s.ledger ++ [e] ∧
      optSenderTag e.sender ≠ readerTag reader ∧
      ((e.verdict == .taken) = false ∨ (e.lane = lid ∧ e.part = pid))
  have hRef : ∀ (a : AuthProof) (hNotEq : optSenderTag a.claimedPrincipal ≠ readerTag reader)
      r stepLim byteLim tag,
      P (recordRefusal s lid pid a r steps bytes stepLim byteLim tag) := by
    intro a hNotEq r stepLim byteLim tag
    exact ⟨_, rfl, rfl, rfl, rfl, hNotEq, Or.inl rfl⟩
  have hIte : ∀ (c : Bool) (t e : Waist1State ConcreteVal StdRight Nat),
      (c = true → P t) → (c = false → P e) → P (if c then t else e) := by
    intro c t e ht hf
    cases hc : c with
    | true  => simpa using ht hc
    | false => simpa using hf hc
  have hIteP : ∀ (c : Prop) [Decidable c] (t e : Waist1State ConcreteVal StdRight Nat),
      (c → P t) → (¬ c → P e) → P (if c then t else e) := by
    intro c _ t e ht hf
    by_cases hc : c <;> simp [hc, ht, hf]
  change P (executeAct cfg s
    (.writeFact lid pid auth actPerm entity key val origin readsFrom stripProm seedSlots bp steps bytes))
  cases auth with
  | magicSystemClaim =>
    dsimp only [executeAct]
    exact hRef .magicSystemClaim hNotEq ..
  | coreKeySig _ _ | verifiedSession _ _ | unverifiedClaim _ =>
    dsimp only [executeAct]
    apply hIte; · intro _; exact hRef _ hNotEq ..
    intro _
    cases hcl : AuthProof.claimedPrincipal _ with
    | none => exact hRef _ hNotEq ..
    | some who =>
      apply hIte; · intro _; exact hRef _ hNotEq ..
      intro _
      cases hfl : findLane s lid with
      | none => exact hRef _ hNotEq ..
      | some l =>
        apply hIte; · intro _; exact hRef _ hNotEq ..
        intro _
        apply hIte; · intro _; exact hRef _ hNotEq ..
        intro _
        apply hIte; · intro _; exact hRef _ hNotEq ..
        intro _
        apply hIte; · intro _; exact hRef _ hNotEq ..
        intro _
        apply hIte; · intro _; exact hRef _ hNotEq ..
        intro _
        apply hIte; · intro _; exact hRef _ hNotEq ..
        intro _
        apply hIteP; · intro _; exact hRef _ hNotEq ..
        intro _
        dsimp only
        apply hIte; · intro _; exact hRef _ hNotEq ..
        intro _
        refine ⟨_, rfl, rfl, updateLane_lastBasePoint_laneIds s.lanes lid bp, rfl, ?_, Or.inr ⟨rfl, rfl⟩⟩
        rw [← hcl]; exact hNotEq

/-- DIRECT UNIVERSAL `Core → ReadSlice` NON-INTERFERENCE THEOREM (`W1-11` Core Seam):
    For ANY `cfg : Waist1Config`, ANY `Core` state `s`, ANY `knownParts`, ANY `gsh : Bool`,
    and ANY `writeFact` request by another sender on a `(lid, pid)` where `reader` has NO
    standing `:see` permission, executing that act in `Core.executeAct`:
    1. Induces a single non-circular `RawSecretEquiv` step on `projectCoreToSlice`, AND
    2. Leaves `mendedFullView` (and `mendedDeref`, `mendedValidatorVerdict`) IDENTICAL! -/
theorem core_hidden_write_preserves_mendedView
    (cfg : Waist1Config) (gsh : Bool) (knownParts : List PartId)
    (s : Waist1State ConcreteVal StdRight Nat)
    (reader : Principal)
    (lid : LaneId) (pid : PartId) (auth : AuthProof) (actPerm : PermId)
    (entity key : Nat) (val : ConcreteVal) (origin : FactOrigin)
    (readsFrom : List (LaneId × PartId)) (stripProm : Bool)
    (seedSlots : List (LaneId × Nat)) (bp steps bytes : Nat)
    (hOtherSender : ∀ who, auth.claimedPrincipal = some who → who.id ≠ reader.id)
    (hNoSee : hasSeeIdOn s.perms lid pid reader.id = false) :
    let req : ActRequest ConcreteVal StdRight Nat :=
      .writeFact lid pid auth actPerm entity key val origin readsFrom stripProm seedSlots bp steps bytes
    let s' := executeAct cfg s req
    RawSecretEquiv gsh (readerTag reader)
      (projectCoreToSlice knownParts s) (projectCoreToSlice knownParts s') ∧
    mendedFullView (readerTag reader) (projectCoreToSlice knownParts s') gsh =
      mendedFullView (readerTag reader) (projectCoreToSlice knownParts s) gsh := by
  intro req s'
  rcases core_writeFact_step_shape cfg s reader lid pid auth actPerm entity key val origin
      readsFrom stripProm seedSlots bp steps bytes hOtherSender with
    ⟨e, hPerms, hRels, hLanes, hLed, hSnd, hHid⟩
  have hProjEq : projectCoreToSlice knownParts s' =
      { projectCoreToSlice knownParts s with
        acts := s.ledger.map projectCoreEntry ++ [projectCoreEntry e] } := by
    unfold projectCoreToSlice
    rw [hPerms, hRels, hLed, List.map_append, List.map_singleton,
        flatMap_eq_of_map_laneId_eq knownParts hLanes]
  have hStep : RawSecretStep gsh (readerTag reader)
      (projectCoreToSlice knownParts s) (projectCoreToSlice knownParts s') := by
    rw [hProjEq]
    have hHidAct : (projectCoreEntry e).isTaken = false ∨
        hasClearanceAt (readerTag reader) (projectCoreToSlice knownParts s).grants
          (projectCoreEntry e).lane (projectCoreEntry e).part (projectCoreEntry e).laneStamp gsh = false := by
      rcases hHid with hRef | ⟨hL, hP⟩
      · exact Or.inl hRef
      · right
        simp only [projectCoreToSlice, projectCoreEntry, hL, hP]
        exact projectCoreGrants_no_clearance gsh s.perms knownParts lid pid reader e.basePoint hNoSee
    exact RawSecretStep.insertHiddenAct
      (projectCoreToSlice knownParts s) (s.ledger.map projectCoreEntry) [] (projectCoreEntry e)
      (by simp [projectCoreToSlice]) hSnd hHidAct
  have hEqv : RawSecretEquiv gsh (readerTag reader)
      (projectCoreToSlice knownParts s) (projectCoreToSlice knownParts s') := .step hStep
  have hView := (mended_slice_noninterference gsh (readerTag reader) _ _ hEqv
    (lid, pid, 0) (fun _ => true) 1 lid pid).1
  exact ⟨hEqv, hView.symm⟩

def bridgeKnownParts : List PartId := [0, partPrivate, partExport, partInbox]

def bridgeSetupTrace : List (ActRequest ConcreteVal StdRight Nat) :=
  [ .makeLane 1 (.coreKeySig pAlice 101) StdRight.fullOwner 1 10 64
  , .grantPerm 1 (some partExport) (.coreKeySig pAlice 101) 1 pBob StdRight.seeOnly false [] 2 10 64
  , .writeFact 1 partExport (.coreKeySig pAlice 101) 1 10 1 (.atom 42) .internal [] false [] 3 10 64 ]

def bridgeStateBefore : Waist1State ConcreteVal StdRight Nat :=
  runTrace strictMajorityConfig (witnessBaseState strictMajorityConfig) bridgeSetupTrace

def bridgeHiddenReq : ActRequest ConcreteVal StdRight Nat :=
  .writeFact 1 partPrivate (.coreKeySig pAlice 101) 1 99 1 (.atom 9999) .internal [] false [] 4 10 64

def bridgeStateAfter : Waist1State ConcreteVal StdRight Nat :=
  executeAct strictMajorityConfig bridgeStateBefore bridgeHiddenReq

/-- Non-vacuous `Core → ReadSlice` multi-step execution bridge witness:
    runs real `Core.runTrace` steps (`makeLane`, `grantPerm` to Bob on `partExport`,
    visible write on `partExport`, then hidden write by Alice on `partPrivate`),
    confirming `projectCoreToSlice` exposes the real visible fact while remaining
    100% invariant across the real `Core` hidden write! -/
theorem Reach_core_to_readslice_bridge :
    Reachable strictMajorityConfig (witnessBaseState strictMajorityConfig) bridgeStateAfter ∧
    bridgeStateAfter.facts.length = 2 ∧
    (mendedFullView (readerTag pBob) (projectCoreToSlice bridgeKnownParts bridgeStateBefore)).visibleFacts.length = 2 ∧
    (mendedFullView (readerTag pBob) (projectCoreToSlice bridgeKnownParts bridgeStateBefore)).visibleFacts.any (fun f => f.val == 42) = true ∧
    (mendedFullView (readerTag pBob) (projectCoreToSlice bridgeKnownParts bridgeStateAfter)).visibleFacts.any (fun f => f.val == 9999) = false ∧
    mendedFullView (readerTag pBob) (projectCoreToSlice bridgeKnownParts bridgeStateAfter) =
      mendedFullView (readerTag pBob) (projectCoreToSlice bridgeKnownParts bridgeStateBefore) := by
  have hReach : Reachable strictMajorityConfig (witnessBaseState strictMajorityConfig) bridgeStateAfter :=
    Reachable.step
      (runTrace_reachable strictMajorityConfig bridgeSetupTrace (witnessBaseState strictMajorityConfig))
      (Step.exec bridgeStateBefore bridgeHiddenReq)
  have hInv := (core_hidden_write_preserves_mendedView strictMajorityConfig false bridgeKnownParts
    bridgeStateBefore pBob
    1 partPrivate (.coreKeySig pAlice 101) 1 99 1 (.atom 9999) .internal [] false [] 4 10 64
    (by intro who hw; simp [AuthProof.claimedPrincipal] at hw; subst hw; decide)
    rfl).2
  exact ⟨hReach, rfl, rfl, rfl, rfl, hInv⟩

-- ============================================================================
-- 8. PAIRED NON-VACUOUS WITNESS (`Reach_mended_slice`) & `#eval` Diagnostics
-- ============================================================================

/-- Rich multi-part, multi-lane, multi-interval world 1 (baseline hidden state). -/
def mendedWorld1 : SliceState :=
  { acts :=
      [ { actId := 101, lane := 1, part := partExport, sender := rAlice, laneStamp := 1, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 10, refTarget := none, ruleDigest := 1001 }
      , { actId := 102, lane := 1, part := partPrivate, sender := rBob, laneStamp := 2, partSeq := 0,
          isTaken := false, coreVerdict := .refusedStandingOrForm, val := 0, refTarget := none, ruleDigest := 1001 }
      , { actId := 103, lane := 1, part := partExport, sender := rAlice, laneStamp := 10, partSeq := 2,
          isTaken := true, coreVerdict := .taken, val := 20, refTarget := some (1, partExport, 101), ruleDigest := 1001 } ]
    grants :=
      [ { reader := rBob, lane := 1, part := partExport, startStamp := 1, endStamp := some 4, authEpoch := 1 }
      , { reader := rBob, lane := 1, part := partExport, startStamp := 10, endStamp := none, authEpoch := 2 } ]
    existingParts := [(1, partExport)]
    laneSharedQuotaUsed := [(1, 1)]
    perSenderQuotaUsed  := [(1, partInbox, rBob, 1)]
    livePushes :=
      [ { lane := 1, part := partExport, factStamp := 10, factVal := 20, commitEpoch := 2,
          deliveredBeforeRightsUpdate := false, sharedFromEarlierReader := false,
          rightsSnapshotABAMatched := false } ]
    releases := [(rBob, 42)] }

/-- Rich world 2 differing wildly in EVERY hidden channel simultaneously — INCLUDING
    shifted `startStamp`/`endStamp` (+10) AND shifted raw `actId`s (+500) (`W1-11`),
    pre-grant & revoked-gap secret acts, hidden `partPrivate`, Eve's refused acts,
    hidden pointer on act 601, full shared lane quota `(1, 999)`, hidden release,
    and ALL THREE adversarial `main` push anomalies (`A3`, `A4`, `A4-bis`)! -/
def mendedWorld2 : SliceState :=
  { acts :=
      [ { actId := 900, lane := 1, part := partExport, sender := rAlice, laneStamp := 10, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 9999, refTarget := none, ruleDigest := 1001 }
      , { actId := 601, lane := 1, part := partExport, sender := rAlice, laneStamp := 11, partSeq := 2,
          isTaken := true, coreVerdict := .taken, val := 10, refTarget := some (1, partExport, 900), ruleDigest := 1001 }
      , { actId := 901, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 12, partSeq := 1,
          isTaken := true, coreVerdict := .taken, val := 8888, refTarget := none, ruleDigest := 1001 }
      , { actId := 902, lane := 1, part := partExport, sender := rEve, laneStamp := 13, partSeq := 2,
          isTaken := false, coreVerdict := .refusedStandingOrForm, val := 0, refTarget := none, ruleDigest := 1001 }
      , { actId := 602, lane := 1, part := partPrivate, sender := rBob, laneStamp := 14, partSeq := 1,
          isTaken := false, coreVerdict := .refusedStandingOrForm, val := 0, refTarget := none, ruleDigest := 2002 }
      , { actId := 903, lane := 1, part := partExport, sender := rAlice, laneStamp := 15, partSeq := 3,
          isTaken := true, coreVerdict := .taken, val := 7777, refTarget := none, ruleDigest := 1001 }
      , { actId := 904, lane := 1, part := partExport, sender := rAlice, laneStamp := 16, partSeq := 4,
          isTaken := true, coreVerdict := .taken, val := 6666, refTarget := none, ruleDigest := 1001 }
      , { actId := 603, lane := 1, part := partExport, sender := rAlice, laneStamp := 22, partSeq := 5,
          isTaken := true, coreVerdict := .taken, val := 20, refTarget := some (1, partExport, 601), ruleDigest := 1001 } ]
    grants :=
      [ { reader := rBob, lane := 1, part := partExport, startStamp := 11, endStamp := some 14, authEpoch := 1 }
      , { reader := rBob, lane := 1, part := partExport, startStamp := 20, endStamp := none, authEpoch := 2 } ]
    existingParts := [(1, partExport), (1, partPrivate), (2, partPrivate)]
    laneSharedQuotaUsed := [(1, 999)]
    perSenderQuotaUsed  := [(1, partInbox, rBob, 1), (1, partInbox, rEve, 50)]
    livePushes :=
      [ { lane := 1, part := partExport, factStamp := 10, factVal := 9999, commitEpoch := 0,
          deliveredBeforeRightsUpdate := false, sharedFromEarlierReader := true,
          rightsSnapshotABAMatched := false }
      , { lane := 1, part := partExport, factStamp := 15, factVal := 7777, commitEpoch := 1,
          deliveredBeforeRightsUpdate := true, sharedFromEarlierReader := false,
          rightsSnapshotABAMatched := false }
      , { lane := 1, part := partExport, factStamp := 22, factVal := 5555, commitEpoch := 1,
          deliveredBeforeRightsUpdate := false, sharedFromEarlierReader := false,
          rightsSnapshotABAMatched := true }
      , { lane := 1, part := partExport, factStamp := 22, factVal := 20, commitEpoch := 2,
          deliveredBeforeRightsUpdate := false, sharedFromEarlierReader := false,
          rightsSnapshotABAMatched := false } ]
    releases := [(rBob, 42), (rAlice, 999)] }

/-- Paired non-vacuous witness (`Reach_mended_slice`):
    Exhibits two genuinely distinct rich multi-part worlds (`mendedWorld1 ≠ mendedWorld2`,
    differing EVEN in raw `startStamp`/`endStamp` and raw `actId`!) connected by an EXPLICIT
    non-circular `RawSecretEquiv` proof, yielding IDENTICAL `mendedFullView` (with 2 visible
    facts re-indexed `[0, 1]`, in-slice pointer mapped to `windowIdx = 0`, hidden pointer
    scrubbed to `none`, 1 `S33` receipt, and exact epoch-checked live push) while
    `pageProposedPartSeqSlice` leaks! -/
theorem Reach_mended_slice :
    mendedWorld1 ≠ mendedWorld2 ∧
    RawSecretEquiv false rBob mendedWorld1 mendedWorld2 ∧
    mendedFullView rBob mendedWorld1 = mendedFullView rBob mendedWorld2 ∧
    (mendedFullView rBob mendedWorld1).visibleFacts.length = 2 ∧
    (mendedFullView rBob mendedWorld1).ownReceipts.length = 1 ∧
    (mendedFullView rBob mendedWorld1).livePushFeed = [(1, partExport, 20)] ∧
    mendedDeref rBob mendedWorld1 (1, partPrivate, 0) = none ∧
    mendedDeref rBob mendedWorld2 (1, partPrivate, 0) = none ∧
    mendedDeref rBob mendedWorld2 (1, partExport, 0) = some 10 ∧
    pageProposedPartSeqSlice rBob mendedWorld1 ≠ pageProposedPartSeqSlice rBob mendedWorld2 := by
  have hEqv : RawSecretEquiv false rBob mendedWorld1 mendedWorld2 := by
    let w1 := shiftSliceState 10 500 mendedWorld1
    let a601a : SliceAct :=
      { actId := 601, lane := 1, part := partExport, sender := rAlice, laneStamp := 11, partSeq := 1,
        isTaken := true, coreVerdict := .taken, val := 10, refTarget := none, ruleDigest := 1001 }
    let a601b : SliceAct := { a601a with partSeq := 2 }
    let a601c : SliceAct := { a601b with refTarget := some (1, partExport, 900) }
    let a602a : SliceAct :=
      { actId := 602, lane := 1, part := partPrivate, sender := rBob, laneStamp := 12, partSeq := 0,
        isTaken := false, coreVerdict := .refusedStandingOrForm, val := 0, refTarget := none, ruleDigest := 1001 }
    let a602b : SliceAct := { a602a with laneStamp := 14, partSeq := 1, ruleDigest := 2002 }
    let a603a : SliceAct :=
      { actId := 603, lane := 1, part := partExport, sender := rAlice, laneStamp := 20, partSeq := 2,
        isTaken := true, coreVerdict := .taken, val := 20, refTarget := some (1, partExport, 601), ruleDigest := 1001 }
    let a603b : SliceAct := { a603a with laneStamp := 22, partSeq := 5 }
    let h900 : SliceAct :=
      { actId := 900, lane := 1, part := partExport, sender := rAlice, laneStamp := 10, partSeq := 1,
        isTaken := true, coreVerdict := .taken, val := 9999, refTarget := none, ruleDigest := 1001 }
    let h901 : SliceAct :=
      { actId := 901, lane := 1, part := partPrivate, sender := rAlice, laneStamp := 12, partSeq := 1,
        isTaken := true, coreVerdict := .taken, val := 8888, refTarget := none, ruleDigest := 1001 }
    let h902 : SliceAct :=
      { actId := 902, lane := 1, part := partExport, sender := rEve, laneStamp := 13, partSeq := 2,
        isTaken := false, coreVerdict := .refusedStandingOrForm, val := 0, refTarget := none, ruleDigest := 1001 }
    let h903 : SliceAct :=
      { actId := 903, lane := 1, part := partExport, sender := rAlice, laneStamp := 15, partSeq := 3,
        isTaken := true, coreVerdict := .taken, val := 7777, refTarget := none, ruleDigest := 1001 }
    let h904 : SliceAct :=
      { actId := 904, lane := 1, part := partExport, sender := rAlice, laneStamp := 16, partSeq := 4,
        isTaken := true, coreVerdict := .taken, val := 6666, refTarget := none, ruleDigest := 1001 }
    let w2 : SliceState := { w1 with acts := [a601b, a602a, a603a] }
    let w3 : SliceState := { w1 with acts := [a601c, a602a, a603a] }
    let w4 : SliceState := { w1 with acts := [a601c, a602b, a603a] }
    let w5 : SliceState := { w1 with acts := [a601c, a602b, a603b] }
    let w6 : SliceState := { w1 with acts := [h900, a601c, a602b, a603b] }
    let w7 : SliceState := { w1 with acts := [h900, a601c, h902, a602b, a603b] }
    let w8 : SliceState := { w1 with acts := [h900, a601c, h901, h902, a602b, a603b] }
    let w9 : SliceState := { w1 with acts := [h900, a601c, h901, h902, a602b, h904, a603b] }
    let w10 : SliceState := { w1 with acts := [h900, a601c, h901, h902, a602b, h903, h904, a603b] }
    let w11 : SliceState := { w10 with existingParts := [(1, partExport), (1, partPrivate)] }
    let w12 : SliceState := { w10 with existingParts := [(1, partExport), (1, partPrivate), (2, partPrivate)] }
    let w13 : SliceState := { w12 with laneSharedQuotaUsed := [(1, 999)] }
    let w14 : SliceState := { w13 with perSenderQuotaUsed := [(1, partInbox, rBob, 1), (1, partInbox, rEve, 50)] }
    let pGoodOld : LivePushEvent :=
      { lane := 1, part := partExport, factStamp := 20, factVal := 20, commitEpoch := 2,
        deliveredBeforeRightsUpdate := false, sharedFromEarlierReader := false, rightsSnapshotABAMatched := false }
    let pGoodNew : LivePushEvent := { pGoodOld with factStamp := 22 }
    let pA3 : LivePushEvent :=
      { lane := 1, part := partExport, factStamp := 22, factVal := 5555, commitEpoch := 1,
        deliveredBeforeRightsUpdate := false, sharedFromEarlierReader := false, rightsSnapshotABAMatched := true }
    let pA4 : LivePushEvent :=
      { lane := 1, part := partExport, factStamp := 15, factVal := 7777, commitEpoch := 1,
        deliveredBeforeRightsUpdate := true, sharedFromEarlierReader := false, rightsSnapshotABAMatched := false }
    let pA4b : LivePushEvent :=
      { lane := 1, part := partExport, factStamp := 10, factVal := 9999, commitEpoch := 0,
        deliveredBeforeRightsUpdate := false, sharedFromEarlierReader := true, rightsSnapshotABAMatched := false }
    let w15 : SliceState := { w14 with livePushes := [pGoodNew] }
    let w16 : SliceState := { w14 with livePushes := [pA3, pGoodNew] }
    let w17 : SliceState := { w14 with livePushes := [pA4, pA3, pGoodNew] }
    let w18 : SliceState := { w14 with livePushes := [pA4b, pA4, pA3, pGoodNew] }
    have s0 : RawSecretEquiv false rBob mendedWorld1 w1 := .step (.shiftStampsAndActIds mendedWorld1 10 500)
    have s1 : RawSecretEquiv false rBob w1 w2 := .step (.perturbActCounters w1 [] [a602a, a603a] a601a 11 2 1001 rfl (Or.inr rfl))
    have s2 : RawSecretEquiv false rBob w2 w3 := .step (.alterHiddenRef w2 [] [a602a, a603a] a601b (some (1, partExport, 900)) rfl trivial (by
      intro x hx _ _ hEq
      simp only [w2, List.mem_cons, List.not_mem_nil, or_false] at hx
      rcases hx with rfl | rfl | rfl <;> simp [a601b, a601a, a602a, a603a] at hEq))
    have s3 : RawSecretEquiv false rBob w3 w4 := .step (.perturbActCounters w3 [a601c] [a603a] a602a 14 1 2002 rfl (Or.inl rfl))
    have s4 : RawSecretEquiv false rBob w4 w5 := .step (.perturbActCounters w4 [a601c, a602b] [] a603a 22 5 1001 rfl (Or.inr rfl))
    have s5 : RawSecretEquiv false rBob w5 w6 := .step (.insertHiddenAct w5 [] [a601c, a602b, a603b] h900 rfl (by decide) (Or.inr rfl))
    have s6 : RawSecretEquiv false rBob w6 w7 := .step (.insertHiddenAct w6 [h900, a601c] [a602b, a603b] h902 rfl (by decide) (Or.inl rfl))
    have s7 : RawSecretEquiv false rBob w7 w8 := .step (.insertHiddenAct w7 [h900, a601c] [h902, a602b, a603b] h901 rfl (by decide) (Or.inr rfl))
    have s8 : RawSecretEquiv false rBob w8 w9 := .step (.insertHiddenAct w8 [h900, a601c, h901, h902, a602b] [a603b] h904 rfl (by decide) (Or.inr rfl))
    have s9 : RawSecretEquiv false rBob w9 w10 := .step (.insertHiddenAct w9 [h900, a601c, h901, h902, a602b] [h904, a603b] h903 rfl (by decide) (Or.inr rfl))
    have s10 : RawSecretEquiv false rBob w10 w11 := .step (.insertExistingPart w10 [(1, partExport)] [] (1, partPrivate) rfl)
    have s11 : RawSecretEquiv false rBob w11 w12 := .step (.insertExistingPart w11 [(1, partExport), (1, partPrivate)] [] (2, partPrivate) rfl)
    have s12 : RawSecretEquiv false rBob w12 w13 := .step (.setLaneSharedQuota w12 [(1, 999)])
    have s13 : RawSecretEquiv false rBob w13 w14 := .step (.insertOtherSenderQuota w13 [(1, partInbox, rBob, 1)] [] 1 partInbox rEve 50 rfl (by decide))
    have s14 : RawSecretEquiv false rBob w14 w15 := .step (.perturbPushMeta w14 [] [] pGoodOld 22 false false false rfl rfl)
    have s15 : RawSecretEquiv false rBob w15 w16 := .step (.insertUnauthorizedPush w15 [] [pGoodNew] pA3 rfl rfl)
    have s16 : RawSecretEquiv false rBob w16 w17 := .step (.insertUnauthorizedPush w16 [] [pA3, pGoodNew] pA4 rfl rfl)
    have s17 : RawSecretEquiv false rBob w17 w18 := .step (.insertUnauthorizedPush w17 [] [pA4, pA3, pGoodNew] pA4b rfl rfl)
    have s18 : RawSecretEquiv false rBob w18 mendedWorld2 := .step (.insertOtherRelease w18 [(rBob, 42)] [] rAlice 999 rfl (by decide))
    exact .trans s0 (.trans s1 (.trans s2 (.trans s3 (.trans s4 (.trans s5 (.trans s6
      (.trans s7 (.trans s8 (.trans s9 (.trans s10 (.trans s11 (.trans s12
        (.trans s13 (.trans s14 (.trans s15 (.trans s16 (.trans s17 s18)))))))))))))))))
  have hView := (mended_slice_noninterference false rBob mendedWorld1 mendedWorld2 hEqv
    (1, partExport, 0) (fun _ => true) 1 1 partExport).1
  exact ⟨by decide, hEqv, hView, rfl, rfl, rfl, rfl, rfl, rfl, by decide⟩

/-- Compact `#eval` counterexample report covering ALL 9 leaks, `W1-11` closure,
    and the mended view equivalence! -/
def leakCounterexampleReport : String :=
  let s :=
    [ s!"Leak 1a (unscrubbed ref):        s1={repr (naiveUnscrubbedSlice rBob leak1a_s1)}  vs  s2={repr (naiveUnscrubbedSlice rBob leak1a_s2)}"
    , s!"Leak 1b (deref existence):       s1={repr (naiveDeref rBob leak1b_s1 (2, partPrivate, 1))}  vs  s2={repr (naiveDeref rBob leak1b_s2 (2, partPrivate, 1))}"
    , s!"Leak 2a (lane stamp gap):        s1={repr (naiveLaneStampSlice rBob leak2a_s1)}  vs  s2={repr (naiveLaneStampSlice rBob leak2a_s2)}"
    , s!"Leak 2b-i (proposed pre-grant):  s1={repr (pageProposedPartSeqSlice rBob leak2b_pregrant_s1)}  vs  s2={repr (pageProposedPartSeqSlice rBob leak2b_pregrant_s2)}"
    , s!"Leak 2b-ii (proposed rev-gap):   s1={repr (pageProposedPartSeqSlice rBob leak2b_revoked_s1)}  vs  s2={repr (pageProposedPartSeqSlice rBob leak2b_revoked_s2)}"
    , s!"Leak 2c (S33 refused probe):     s1={repr (naiveS33SenderReceipts rEve leak2c_s1)}  vs  s2={repr (naiveS33SenderReceipts rEve leak2c_s2)}"
    , s!"Leak 3a-i (validator oracle):    s1={naiveValidatorAnswer leak3a_s1 777}  vs  s2={naiveValidatorAnswer leak3a_s2 777}"
    , s!"Leak 3a-ii (shared quota):       s1={naiveSharedQuotaAnswer leak3a_s1 1 5}  vs  s2={naiveSharedQuotaAnswer leak3a_s2 1 5}"
    , s!"Leak 3b (main A3 NONE> ABA):     s1={repr (mainPushStreamA3 rBob leak3b_A3_s1)}  vs  s2={repr (mainPushStreamA3 rBob leak3b_A3_s2)}"
    , s!"Leak 3c (main A4 post-revoke):   s1={repr (mainPushStreamA4 rBob leak3c_A4_s1)}  vs  s2={repr (mainPushStreamA4 rBob leak3c_A4_s2)}"
    , s!"Leak 3d (main A4-bis shared):    s1={repr (mainPushStreamA4bis rBob leak3d_A4bis_s1)}  vs  s2={repr (mainPushStreamA4bis rBob leak3d_A4bis_s2)}"
    , s!"W1-11 CLOSED (startStamp/actId): equal={decide (mendedFullView rBob w11_seqWorldNoSecrets = mendedFullView rBob w11_seqWorldWithThreeHiddenPreGrantActs)}, grants={repr (mendedFullView rBob w11_seqWorldNoSecrets).activeGrants}"
    , s!"MENDED SLICE (world1 == world2): equal={decide (mendedFullView rBob mendedWorld1 = mendedFullView rBob mendedWorld2)}, facts={repr (mendedFullView rBob mendedWorld1).visibleFacts}, receipts={repr (mendedFullView rBob mendedWorld1).ownReceipts}, pushes={repr (mendedFullView rBob mendedWorld1).livePushFeed}"
    ]
  String.intercalate "\n" s

end Waist1
