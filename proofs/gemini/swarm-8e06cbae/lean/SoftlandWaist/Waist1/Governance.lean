/-
  SoftlandWaist.Waist1.Governance
  -------------------------------
  Waist-1 Floor Governance, A5 Narrowing Delegation, 2-Act-Safe S73, S72,
  the Call 4 vs Call 5 Inactivity Tension Theorem, and Cross-Lane Session Attestation.

  Key proved guarantees:
  1. Native Waist-1 parameterized governance thresholds (`kOfN`, `majority` `2k > n`,
     `monotone`) evaluated over DISTINCT `OwnerPrincipalId`s — NEVER raw key counts
     (blocking multi-key single-owner coups) and NEVER mutable `:base` code on the
     governance path (preserving Line 3).
  2. Synced group owners with strictly monotonic `groupEpoch` (blocking stale
     removed-member replay across lines).
  3. 2-act-safe (in fact `k`-act trace-safe!) S73 + owner-stuffing resistance +
     S72 sole-owner purposeful closure (never `:base`, never 0 owners).
  4. Exact Call 4 vs Call 5 Tension Theorem for Sid:
     - Half 1: Unconditional Floor S73 makes `n = 2` clock-inactivity recovery
       impossible under ANY narrowing `:base` rule.
     - Half 2: Adding an explicit Waist-1 time-locked inactivity escape hatch
       restores `n = 2` recovery while preserving S73 against active co-owners.
  5. A5 narrowing delegation lattice covering permissions, `#softland/voucher`,
     and `:release` grants ("Nothing that is lent can be used to end what it is lent from").
  6. Cross-lane gate/operator-sealed `SessionLease` carrying `verifierDigest D`:
     revoking `D` at `base-point` immediately invalidates active sessions minted by `D`
     while leaving `:core-key` governance completely untouched.
-/

import SoftlandWaist.Waist1.Types

namespace SoftlandWaist.Waist1

/-! ## §1. Distinct-Owner Helpers -/

def listHas {α : Type} [DecidableEq α] (x : α) : List α → Bool
  | []      => false
  | y :: ys => decide (y = x) || listHas x ys

theorem listHas_iff {α : Type} [DecidableEq α] (x : α) (xs : List α) :
    listHas x xs = true ↔ x ∈ xs := by
  induction xs with
  | nil => simp [listHas]
  | cons y ys ih =>
      simp only [listHas, Bool.or_eq_true, decide_eq_true_eq, List.mem_cons, ih]
      exact ⟨fun h => h.elim (fun heq => Or.inl heq.symm) Or.inr,
             fun h => h.elim (fun heq => Or.inl heq.symm) Or.inr⟩

theorem listHas_false_iff {α : Type} [DecidableEq α] (x : α) (xs : List α) :
    listHas x xs = false ↔ x ∉ xs := by
  have h := listHas_iff x xs
  cases hval : listHas x xs <;> simp_all

def dedupOwners : List OwnerPrincipalId → List OwnerPrincipalId
  | [] => []
  | x :: xs =>
      let rest := dedupOwners xs
      if listHas x rest then rest else x :: rest

theorem mem_dedupOwners {x : OwnerPrincipalId} {xs : List OwnerPrincipalId} :
    x ∈ dedupOwners xs ↔ x ∈ xs := by
  induction xs generalizing x with
  | nil => simp [dedupOwners]
  | cons hd tl ih =>
      simp only [dedupOwners]
      cases hhas : listHas hd (dedupOwners tl) with
      | true =>
          have hmem : hd ∈ dedupOwners tl := (listHas_iff hd _).1 hhas
          have hhd_tl : hd ∈ tl := (ih (x := hd)).1 hmem
          simp only [↓reduceIte, ih, List.mem_cons]
          exact ⟨fun h => Or.inr h, fun h => h.elim (fun heq => heq ▸ hhd_tl) id⟩
      | false =>
          simp only [Bool.false_eq_true, ↓reduceIte, List.mem_cons, ih]

theorem nodup_dedupOwners (xs : List OwnerPrincipalId) : (dedupOwners xs).Nodup := by
  induction xs with
  | nil => simp [dedupOwners]
  | cons hd tl ih =>
      simp only [dedupOwners]
      cases hhas : listHas hd (dedupOwners tl) with
      | true => simp [ih]
      | false =>
          have hnot : hd ∉ dedupOwners tl := (listHas_false_iff hd _).1 hhas
          simp only [Bool.false_eq_true, ↓reduceIte]
          exact List.nodup_cons.2 ⟨hnot, ih⟩

theorem dedupOwners_of_nodup {xs : List OwnerPrincipalId} (hnd : xs.Nodup) :
    dedupOwners xs = xs := by
  induction xs with
  | nil => rfl
  | cons hd tl ih =>
      rcases List.nodup_cons.1 hnd with ⟨hnot, htl⟩
      have hrec := ih htl
      simp only [dedupOwners, hrec]
      have hf : listHas hd tl = false := (listHas_false_iff hd tl).2 hnot
      simp [hf]

theorem dedupOwners_cons_length_ge {x : OwnerPrincipalId} {xs : List OwnerPrincipalId}
    (hnd : xs.Nodup) : (dedupOwners (x :: xs)).length ≥ xs.length := by
  simp only [dedupOwners, dedupOwners_of_nodup hnd]
  split <;> simp

theorem length_ge_two_of_mem_ne {α : Type} {a b : α} {xs : List α}
    (ha : a ∈ xs) (hb : b ∈ xs) (hne : a ≠ b) : xs.length ≥ 2 := by
  cases xs with
  | nil => cases ha
  | cons x rest =>
      cases rest with
      | nil =>
          simp only [List.mem_cons, List.not_mem_nil, or_false] at ha hb
          exact False.elim (hne (ha.trans hb.symm))
      | cons y ys => simp

/-- If every element in `xs` equals a single owner `o`, then `(dedupOwners xs).length ≤ 1`. -/
theorem dedupOwners_singleton_bound (o : OwnerPrincipalId) (xs : List OwnerPrincipalId)
    (hall : ∀ x ∈ xs, x = o) :
    (dedupOwners xs).length ≤ 1 := by
  induction xs with
  | nil => simp [dedupOwners]
  | cons hd tl ih =>
      have hhd : hd = o := hall hd (List.mem_cons_self ..)
      have htl : ∀ x ∈ tl, x = o := fun x hx => hall x (List.mem_cons_of_mem hd hx)
      have ihb := ih htl
      simp only [dedupOwners]
      cases hhas : listHas hd (dedupOwners tl) with
      | true => simpa using ihb
      | false =>
          have hnot : hd ∉ dedupOwners tl := (listHas_false_iff hd _).1 hhas
          simp only [Bool.false_eq_true, ↓reduceIte]
          cases hres : dedupOwners tl with
          | nil => simp
          | cons y ys =>
              have hy_mem : y ∈ tl := (mem_dedupOwners).1 (by rw [hres]; exact List.mem_cons_self ..)
              have hy_eq : y = o := htl y hy_mem
              have : hd ∈ dedupOwners tl := by rw [hres, hhd, ← hy_eq]; exact List.mem_cons_self ..
              exact False.elim (hnot this)

/-! ## §2. Waist-1 Fixed Governance State, Keys, Groups, & Thresholds -/

/-- Waist-1 native governance threshold specification.
    `:base` may supply a default value on lane creation, but evaluation happens
    exclusively inside Waist 1's fixed governance path (zero `:base` code executed). -/
inductive GovThreshold where
  | kOfN (k : Nat)
  | majority  -- strict majority `2k > n` (blocks 2-of-5 coups)
deriving DecidableEq, Repr, BEq, Inhabited

/-- Core-key signature attributed to a specific `OwnerPrincipalId`. -/
structure CoreKeySig where
  owner  : OwnerPrincipalId
  pubKey : PubKey
  sig    : Sig
deriving DecidableEq, Repr, BEq, Inhabited

/-- Group-owner approval carrying its synced `groupEpoch` and member signatures. -/
structure GroupApproval where
  groupId    : OwnerPrincipalId
  epoch      : Nat
  memberSigs : List CoreKeySig
deriving DecidableEq, Repr, BEq, Inhabited

/-- Approval attached to a governance act. -/
inductive GovApproval where
  | personSig (s : CoreKeySig)
  | groupSig  (g : GroupApproval)
deriving DecidableEq, Repr, BEq, Inhabited

def GovApproval.ownerOf : GovApproval → OwnerPrincipalId
  | .personSig s => s.owner
  | .groupSig g  => g.groupId

/-- Synced snapshot of a group owner recorded on a lane's line with monotonic `epoch`. -/
structure GroupSnapshot where
  groupId   : OwnerPrincipalId
  epoch     : Nat
  members   : List OwnerPrincipalId
  threshold : Nat
deriving DecidableEq, Repr, BEq, Inhabited

/-- Pending time-locked inactivity challenge (used ONLY in the explicit escape-hatch model §5.2). -/
structure InactivityChallenge where
  challenger : OwnerPrincipalId
  target     : OwnerPrincipalId
  startedAt  : Nat
deriving DecidableEq, Repr, BEq, Inhabited

/-- Fixed Waist-1 governance state of a single lane. -/
structure LaneGovState where
  laneId           : LaneId
  closed           : Bool
  owners           : List OwnerPrincipalId
  threshold        : GovThreshold
  coreKeys         : OwnerPrincipalId → List PubKey
  groupSnapshots   : OwnerPrincipalId → Option GroupSnapshot
  reservedRoom     : Nat
  lastClockTick    : Nat
  pendingChallenge : Option InactivityChallenge

/-- Check a single person core-key signature against `coreKeys` (never `:base` sign-in data!). -/
def verifyPersonCoreSig [SigVerifier PubKey Digest Sig]
    (coreKeys : OwnerPrincipalId → List PubKey)
    (actDigest : Digest) (s : CoreKeySig) : Bool :=
  (s.owner.kind == .person) &&
  listHas s.pubKey (coreKeys s.owner) &&
  SigVerifier.verify s.pubKey actDigest s.sig

/-- Deduplicated distinct verified group members signing a `GroupApproval` at synced `snap`. -/
def validGroupMemberSigners [SigVerifier PubKey Digest Sig]
    (coreKeys : OwnerPrincipalId → List PubKey)
    (snap : GroupSnapshot) (actDigest : Digest) (sigs : List CoreKeySig) : List OwnerPrincipalId :=
  dedupOwners <|
    (sigs.filter (fun s =>
      listHas s.owner snap.members && verifyPersonCoreSig coreKeys actDigest s)).map (·.owner)

/-- Verify a group approval against the lane's synced `GroupSnapshot` with strictly monotonic `epoch`. -/
def verifyGroupApproval [SigVerifier PubKey Digest Sig]
    (state : LaneGovState) (actDigest : Digest) (g : GroupApproval) : Bool :=
  match state.groupSnapshots g.groupId with
  | none => false
  | some snap =>
      (g.groupId.kind == .group) &&
      listHas g.groupId state.owners &&
      (snap.groupId == g.groupId) &&
      decide (snap.threshold ≥ 1) &&
      decide (g.epoch ≥ snap.epoch) &&
      decide ((validGroupMemberSigners state.coreKeys snap actDigest g.memberSigs).length ≥ snap.threshold)

/-- Verify a single `GovApproval` and return its attributed active `OwnerPrincipalId` if valid. -/
def verifyGovApproval [SigVerifier PubKey Digest Sig]
    (state : LaneGovState) (actDigest : Digest) : GovApproval → Option OwnerPrincipalId
  | .personSig s =>
      if listHas s.owner state.owners && verifyPersonCoreSig state.coreKeys actDigest s then
        some s.owner
      else
        none
  | .groupSig g =>
      if verifyGroupApproval state actDigest g then
        some g.groupId
      else
        none

/-- Distinct active `OwnerPrincipalId`s that validly approved `actDigest` (never raw key count!). -/
def distinctValidOwners [SigVerifier PubKey Digest Sig]
    (state : LaneGovState) (actDigest : Digest) (approvals : List GovApproval) :
    List OwnerPrincipalId :=
  dedupOwners (approvals.filterMap (verifyGovApproval state actDigest))

theorem distinctValidOwners_subset_attributed [SigVerifier PubKey Digest Sig]
    (state : LaneGovState) (actDigest : Digest) (approvals : List GovApproval)
    {o : OwnerPrincipalId} (h : o ∈ distinctValidOwners state actDigest approvals) :
    ∃ a ∈ approvals, a.ownerOf = o ∧ o ∈ state.owners := by
  unfold distinctValidOwners at h
  rw [mem_dedupOwners, List.mem_filterMap] at h
  rcases h with ⟨a, ha_mem, ha_some⟩
  cases a with
  | personSig s =>
      simp only [verifyGovApproval] at ha_some
      split at ha_some
      · rename_i hcond
        simp only [Option.some.injEq] at ha_some
        subst ha_some
        simp only [Bool.and_eq_true] at hcond
        exact ⟨.personSig s, ha_mem, rfl, (listHas_iff _ _).1 hcond.1⟩
      · cases ha_some
  | groupSig g =>
      simp only [verifyGovApproval] at ha_some
      split at ha_some
      · rename_i hcond
        simp only [Option.some.injEq] at ha_some
        subst ha_some
        unfold verifyGroupApproval at hcond
        cases hsnap : state.groupSnapshots g.groupId with
        | none => rw [hsnap] at hcond; cases hcond
        | some snap =>
            rw [hsnap] at hcond
            simp only [Bool.and_eq_true] at hcond
            exact ⟨.groupSig g, ha_mem, rfl, (listHas_iff _ _).1 hcond.1.1.1.1.2⟩
      · cases ha_some

/-- **Multi-Key Single-Owner Coup Immunity:**
    Even if a single owner `o` submits arbitrarily many valid cryptographic signatures
    using distinct core keys `[pk_1, ..., pk_m]`, `distinctValidOwners` has length ≤ 1! -/
theorem multi_key_single_owner_counts_at_most_one [SigVerifier PubKey Digest Sig]
    (state : LaneGovState) (actDigest : Digest) (o : OwnerPrincipalId)
    (approvals : List GovApproval)
    (hall : ∀ a ∈ approvals, a.ownerOf = o) :
    (distinctValidOwners state actDigest approvals).length ≤ 1 := by
  unfold distinctValidOwners
  apply dedupOwners_singleton_bound o
  intro x hx
  rw [List.mem_filterMap] at hx
  rcases hx with ⟨a, ha_mem, ha_some⟩
  have hao := hall a ha_mem
  cases a with
  | personSig s =>
      simp only [verifyGovApproval] at ha_some
      split at ha_some
      · simp only [Option.some.injEq] at ha_some
        rw [← ha_some]; exact hao
      · cases ha_some
  | groupSig g =>
      simp only [verifyGovApproval] at ha_some
      split at ha_some
      · simp only [Option.some.injEq] at ha_some
        rw [← ha_some]; exact hao
      · cases ha_some

/-- **Stale Removed-Member Group Replay Immunity:**
    Once a lane syncs group `G` to epoch `eNew > eOld` (where member `removed` is no longer in
    `snapNew.members`), BOTH:
    (a) any approval stamped with stale epoch `eOld < eNew` is rejected; AND
    (b) any approval at epoch `eNew` signed only by `removed` + `< threshold - 1` active members
        is rejected because `removed` is filtered out of `validGroupMemberSigners`. -/
theorem stale_group_epoch_replay_blocked [SigVerifier PubKey Digest Sig]
    (state : LaneGovState) (actDigest : Digest) (g : GroupApproval) (snap : GroupSnapshot)
    (hsynced : state.groupSnapshots g.groupId = some snap)
    (hstale : g.epoch < snap.epoch) :
    verifyGroupApproval state actDigest g = false := by
  unfold verifyGroupApproval
  rw [hsynced]
  have hge : decide (g.epoch ≥ snap.epoch) = false := by
    simp; omega
  simp [hge]

theorem removed_member_excluded_from_group_quorum [SigVerifier PubKey Digest Sig]
    (coreKeys : OwnerPrincipalId → List PubKey) (snap : GroupSnapshot)
    (actDigest : Digest) (sigs : List CoreKeySig) (removed : OwnerPrincipalId)
    (hnotmem : removed ∉ snap.members) :
    removed ∉ validGroupMemberSigners coreKeys snap actDigest sigs := by
  intro hmem
  unfold validGroupMemberSigners at hmem
  rw [mem_dedupOwners, List.mem_map] at hmem
  rcases hmem with ⟨s, hs_filt, hs_eq⟩
  rw [List.mem_filter] at hs_filt
  have hcond := hs_filt.2
  simp only [Bool.and_eq_true] at hcond
  rw [hs_eq] at hcond
  exact hnotmem ((listHas_iff _ _).1 hcond.1)

/-! ## §3. 2-Act-Safe S73, Authenticated `syncGroup`, Dead-End Prevention, S72, & Majority Quorum -/

/-- Structural and maintenance governance operations on Waist 1's fixed governance path.
    `syncGroup` carries cryptographic `groupSigs` proving the prior group quorum approved
    the monotonic epoch advance (closing unauthenticated group-hijack attacks). -/
inductive GovOp where
  | closeLane
  | transferLane (newOwners : List OwnerPrincipalId) (newThresh : GovThreshold)
  | removeOwner  (target : OwnerPrincipalId)
  | addOwner     (newOwner : OwnerPrincipalId)
  | setThreshold (newThresh : GovThreshold)
  | syncGroup    (snap : GroupSnapshot) (groupSigs : List CoreKeySig)
  | rotateOwnKey (owner : OwnerPrincipalId) (newKeys : List PubKey)
deriving DecidableEq, Repr, BEq

def GovThreshold.satisfied (t : GovThreshold) (numSigners numOwners : Nat) : Bool :=
  match t with
  | .kOfN k   => decide (numSigners ≥ max k 1)
  | .majority => decide (2 * numSigners > numOwners)

/-- Never 4 (No Dead-End Governance): a lane's `(owners, threshold)` pair is satisfiable
    iff `owners` is non-empty, deduplicated (`Nodup`), and achievable by `owners`
    (`k ≤ owners.length` for `.kOfN k`; always achievable for `.majority` when `length ≥ 1`). -/
def thresholdSatisfiable (owners : List OwnerPrincipalId) (t : GovThreshold) : Prop :=
  owners.length ≥ 1 ∧
  owners.Nodup ∧
  match t with
  | .kOfN k   => k ≤ owners.length
  | .majority => True

theorem thresholdSatisfiable_implies_quorum_achievable
    (owners : List OwnerPrincipalId) (t : GovThreshold)
    (hsat : thresholdSatisfiable owners t) :
    t.satisfied owners.length owners.length = true ∧
    (owners.length ≥ 2 → owners.length ≥ 2) ∧
    owners.length ≥ 1 := by
  rcases hsat with ⟨hlen, _, ht⟩
  refine ⟨?_, id, hlen⟩
  cases t with
  | kOfN k =>
      simp only [GovThreshold.satisfied, decide_eq_true_eq]
      omega
  | majority =>
      simp only [GovThreshold.satisfied, decide_eq_true_eq]
      omega

/-- Minimum distinct active owners required by Waist 1's fixed governance path
    for any structural governance mutation (`close`, `transfer`, `remove`, `add`, `setThreshold`).
    Crucially enforces 2-act-safe S73: whenever `owners.length ≥ 2`, AT LEAST 2 distinct
    active owners are required for ALL structural mutations (closing the 2-act bypass
    and blocking single-owner sockpuppet owner-stuffing!). -/
def floorStructuralQuorumMet (state : LaneGovState) (signers : List OwnerPrincipalId) : Prop :=
  state.closed = false ∧
  state.reservedRoom ≥ 1 ∧
  state.threshold.satisfied signers.length state.owners.length = true ∧
  (state.owners.length ≥ 2 → signers.length ≥ 2) ∧
  signers.length ≥ 1

/-- Single-step Waist-1 fixed-path governance transition relation:
    - Enforces 2-act-safe S73 (`floorStructuralQuorumMet`) on all structural mutations.
    - Enforces Never 4 (`thresholdSatisfiable`) on `transferLane`, `removeOwner`, `setThreshold`.
    - Enforces cryptographic authentication on `syncGroup`: advancing an existing group
      snapshot requires a verified quorum of the PRIOR `oldSnap.members` signing `d`, and
      initializing a brand-new group snapshot requires active lane `floorStructuralQuorumMet`. -/
inductive GovStep [SigVerifier PubKey Digest Sig] :
    LaneGovState → GovOp → Digest → List GovApproval → LaneGovState → Prop where
  | closeLane {s : LaneGovState} {d : Digest} {approvals : List GovApproval}
      (hnotBase : s.laneId.isBase = false)
      (hquorum : floorStructuralQuorumMet s (distinctValidOwners s d approvals)) :
      GovStep s .closeLane d approvals { s with closed := true }
  | transferLane {s : LaneGovState} {d : Digest} {approvals : List GovApproval}
      {newOwners : List OwnerPrincipalId} {newThresh : GovThreshold}
      (hsat : thresholdSatisfiable (dedupOwners newOwners) newThresh)
      (hquorum : floorStructuralQuorumMet s (distinctValidOwners s d approvals)) :
      GovStep s (.transferLane newOwners newThresh) d approvals
        { s with owners := dedupOwners newOwners, threshold := newThresh }
  | removeOwner {s : LaneGovState} {d : Digest} {approvals : List GovApproval}
      {target : OwnerPrincipalId}
      (hsat : thresholdSatisfiable (s.owners.filter (fun o => decide (o ≠ target))) s.threshold)
      (hquorum : floorStructuralQuorumMet s (distinctValidOwners s d approvals)) :
      GovStep s (.removeOwner target) d approvals
        { s with owners := s.owners.filter (fun o => decide (o ≠ target)) }
  | addOwner {s : LaneGovState} {d : Digest} {approvals : List GovApproval}
      {newOwner : OwnerPrincipalId}
      (hquorum : floorStructuralQuorumMet s (distinctValidOwners s d approvals)) :
      GovStep s (.addOwner newOwner) d approvals
        { s with owners := dedupOwners (newOwner :: s.owners) }
  | setThreshold {s : LaneGovState} {d : Digest} {approvals : List GovApproval}
      {newThresh : GovThreshold}
      (hsat : thresholdSatisfiable s.owners newThresh)
      (hquorum : floorStructuralQuorumMet s (distinctValidOwners s d approvals)) :
      GovStep s (.setThreshold newThresh) d approvals
        { s with threshold := newThresh }
  | syncGroup {s : LaneGovState} {d : Digest} {approvals : List GovApproval}
      {snap : GroupSnapshot} {groupSigs : List CoreKeySig}
      (hopen : s.closed = false)
      (hsnapWF : snap.threshold ≥ 1 ∧ snap.members.Nodup ∧ snap.threshold ≤ snap.members.length)
      (hauth : match s.groupSnapshots snap.groupId with
        | some oldSnap =>
            snap.epoch > oldSnap.epoch ∧
            (validGroupMemberSigners s.coreKeys oldSnap d groupSigs).length ≥ oldSnap.threshold
        | none =>
            floorStructuralQuorumMet s (distinctValidOwners s d approvals)) :
      GovStep s (.syncGroup snap groupSigs) d approvals
        { s with groupSnapshots := fun g => if g = snap.groupId then some snap else s.groupSnapshots g }
  | rotateOwnKey {s : LaneGovState} {d : Digest} {approvals : List GovApproval}
      {owner : OwnerPrincipalId} {newKeys : List PubKey}
      (hopen : s.closed = false)
      (hmem : owner ∈ distinctValidOwners s d approvals)
      (hnonEmpty : newKeys ≠ []) :
      GovStep s (.rotateOwnKey owner newKeys) d approvals
        { s with coreKeys := fun o => if o = owner then newKeys else s.coreKeys o }

/-- Multi-step governance trace where every step's approvals satisfy predicate `P`. -/
inductive GovTrace [SigVerifier PubKey Digest Sig] (P : List GovApproval → Prop) :
    LaneGovState → LaneGovState → Prop where
  | refl (s : LaneGovState) : GovTrace P s s
  | step {s1 s2 s3 : LaneGovState} {op : GovOp} {d : Digest} {approvals : List GovApproval}
      (hP : P approvals)
      (hstep : GovStep s1 op d approvals s2)
      (hrest : GovTrace P s2 s3) :
      GovTrace P s1 s3

/-- Multi-step governance trace predicated over BOTH the operation `op` and its `approvals`
    (used for cryptographic-signer-level security proofs including `syncGroup`). -/
inductive GovOpTrace [SigVerifier PubKey Digest Sig] (P : GovOp → List GovApproval → Prop) :
    LaneGovState → LaneGovState → Prop where
  | refl (s : LaneGovState) : GovOpTrace P s s
  | step {s1 s2 s3 : LaneGovState} {op : GovOp} {d : Digest} {approvals : List GovApproval}
      (hP : P op approvals)
      (hstep : GovStep s1 op d approvals s2)
      (hrest : GovOpTrace P s2 s3) :
      GovOpTrace P s1 s3

/-- **Forged / Unauthenticated Group Sync Blocked:**
    An attacker cannot advance a synced group `oldSnap` without a verified cryptographic
    quorum of `oldSnap.members` signing `d`! -/
theorem forged_group_sync_blocked [SigVerifier PubKey Digest Sig]
    (s s' : LaneGovState) (d : Digest) (approvals : List GovApproval)
    (snap oldSnap : GroupSnapshot) (groupSigs : List CoreKeySig)
    (hcur : s.groupSnapshots snap.groupId = some oldSnap)
    (hinsufficient : (validGroupMemberSigners s.coreKeys oldSnap d groupSigs).length < oldSnap.threshold) :
    ¬ GovStep s (.syncGroup snap groupSigs) d approvals s' := by
  intro hstep
  cases hstep with
  | syncGroup _ _ hauth =>
      rw [hcur] at hauth
      omega

/-- Cryptographic-signer restriction: EVERY `CoreKeySig` appearing anywhere in `op`
    (including inside `.syncGroup _ groupSigs`) or `approvals` (both `.personSig` and
    nested `.groupSig.memberSigs`) belongs strictly to `attacker`!
    Crucially, `attacker` IS freely allowed to submit `.groupSig` claims naming other
    group owners AND `.syncGroup` calls attempting to hijack them! -/
def OnlyCryptoSignedBy (attacker : OwnerPrincipalId) (op : GovOp) (approvals : List GovApproval) : Prop :=
  (∀ a ∈ approvals, match a with
    | .personSig s => s.owner = attacker
    | .groupSig g  => ∀ ms ∈ g.memberSigs, ms.owner = attacker) ∧
  (match op with
    | .syncGroup _ groupSigs => ∀ ms ∈ groupSigs, ms.owner = attacker
    | _                      => True)

/-- No other group owner `g ≠ attacker` is unilaterally controlled by `attacker` alone
    (every synced group `g ≠ attacker` has a valid threshold `≥ 1` AND either excludes
    `attacker` from `members` or requires `threshold ≥ 2` distinct members). -/
def NoUnilateralGroupControl (s : LaneGovState) (attacker : OwnerPrincipalId) : Prop :=
  ∀ g snap, g ≠ attacker → s.groupSnapshots g = some snap →
    snap.threshold ≥ 1 ∧ (attacker ∉ snap.members ∨ snap.threshold ≥ 2)

theorem validGroupMemberSigners_single_attacker [SigVerifier PubKey Digest Sig]
    (coreKeys : OwnerPrincipalId → List PubKey) (snap : GroupSnapshot)
    (d : Digest) (sigs : List CoreKeySig) (attacker : OwnerPrincipalId)
    (honly : ∀ ms ∈ sigs, ms.owner = attacker) :
    (attacker ∉ snap.members → validGroupMemberSigners coreKeys snap d sigs = []) ∧
    (validGroupMemberSigners coreKeys snap d sigs).length ≤ 1 := by
  constructor
  · intro hnotmem
    unfold validGroupMemberSigners
    have hfilt_empty :
        sigs.filter (fun s => listHas s.owner snap.members && verifyPersonCoreSig coreKeys d s) = [] := by
      cases h : sigs.filter (fun s => listHas s.owner snap.members && verifyPersonCoreSig coreKeys d s) with
      | nil => rfl
      | cons x xs =>
          have hx_mem : x ∈ sigs.filter (fun s => listHas s.owner snap.members && verifyPersonCoreSig coreKeys d s) := by
            rw [h]; exact List.mem_cons_self ..
          rw [List.mem_filter] at hx_mem
          have hcond := hx_mem.2
          simp only [Bool.and_eq_true] at hcond
          have hxm := (listHas_iff _ _).1 hcond.1
          rw [honly x hx_mem.1] at hxm
          exact False.elim (hnotmem hxm)
    rw [hfilt_empty]; rfl
  · unfold validGroupMemberSigners
    apply dedupOwners_singleton_bound attacker
    intro x hx
    rw [List.mem_map] at hx
    rcases hx with ⟨ms, hms_f, rfl⟩
    rw [List.mem_filter] at hms_f
    exact honly ms hms_f.1

theorem distinctValidOwners_crypto_single_attacker [SigVerifier PubKey Digest Sig]
    (s : LaneGovState) (d : Digest) (attacker : OwnerPrincipalId) (approvals : List GovApproval)
    (hnoCtrl : NoUnilateralGroupControl s attacker)
    (honly : ∀ a ∈ approvals, match a with
      | .personSig ps => ps.owner = attacker
      | .groupSig g   => ∀ ms ∈ g.memberSigs, ms.owner = attacker) :
    (distinctValidOwners s d approvals).length ≤ 1 := by
  unfold distinctValidOwners
  apply dedupOwners_singleton_bound attacker
  intro x hx
  rw [List.mem_filterMap] at hx
  rcases hx with ⟨a, ha_mem, ha_some⟩
  have ha_only := honly a ha_mem
  cases a with
  | personSig ps =>
      simp only [verifyGovApproval] at ha_some
      split at ha_some
      · simp only [Option.some.injEq] at ha_some
        rw [← ha_some]; exact ha_only
      · cases ha_some
  | groupSig g =>
      simp only [verifyGovApproval] at ha_some
      split at ha_some
      · rename_i hvg
        simp only [Option.some.injEq] at ha_some
        subst ha_some
        by_cases hga : g.groupId = attacker
        · exact hga
        · unfold verifyGroupApproval at hvg
          cases hsnap : s.groupSnapshots g.groupId with
          | none => rw [hsnap] at hvg; cases hvg
          | some snap =>
              rw [hsnap] at hvg
              simp only [Bool.and_eq_true, decide_eq_true_eq] at hvg
              have hlen := hvg.2
              have hth1 := hvg.1.1.2
              have hbound := validGroupMemberSigners_single_attacker s.coreKeys snap d g.memberSigs attacker ha_only
              rcases (hnoCtrl g.groupId snap hga hsnap).2 with hnotmem | hge2
              · rw [hbound.1 hnotmem] at hlen; simp at hlen; omega
              · have hle1 := hbound.2; omega
      · cases ha_some

/-- Helper: under `owners.length ≥ 2`, any single owner's approvals (even with 100 distinct keys)
    can NEVER satisfy `floorStructuralQuorumMet`. -/
theorem single_owner_cannot_satisfy_floor_quorum [SigVerifier PubKey Digest Sig]
    (s : LaneGovState) (d : Digest) (attacker : OwnerPrincipalId) (approvals : List GovApproval)
    (hn : s.owners.length ≥ 2)
    (hall : ∀ a ∈ approvals, a.ownerOf = attacker) :
    ¬ floorStructuralQuorumMet s (distinctValidOwners s d approvals) := by
  intro hq
  have hge2 := hq.2.2.2.1 hn
  have hle1 := multi_key_single_owner_counts_at_most_one s d attacker approvals hall
  omega

/-- **Cryptographic 2-Act-Safe (and Arbitrary `k`-Act Trace-Safe!) S73 Theorem (incl. Group Co-Owners):**
    Starting from ANY open lane with `owners.length ≥ 2`, a loyal co-owner `victim ∈ owners`
    (person OR synced group!), and `NoUnilateralGroupControl s0 attacker`:
    Across ANY finite sequence of governance acts where EVERY cryptographic `CoreKeySig`
    (including `.personSig`, `.groupSig.memberSigs`, AND `.syncGroup.groupSigs`!) belongs
    solely to `attacker` — even when `attacker` attempts fabricated `syncGroup` hijacks,
    `.groupSig` spoofing, multi-key stuffing, `removeOwner`, `addOwner`, `setThreshold`,
    `transferLane`, or `closeLane` in ANY order! —
    `sf.closed = false ∧ victim ∈ sf.owners ∧ sf.owners.length ≥ 2` ALWAYS holds! -/
theorem s73_cryptographic_trace_safe [SigVerifier PubKey Digest Sig]
    (s0 sf : LaneGovState) (attacker victim : OwnerPrincipalId)
    (hopen0 : s0.closed = false)
    (hvic0 : victim ∈ s0.owners)
    (hn0 : s0.owners.length ≥ 2)
    (hnoCtrl0 : NoUnilateralGroupControl s0 attacker)
    (htrace : GovOpTrace (OnlyCryptoSignedBy attacker) s0 sf) :
    sf.closed = false ∧ victim ∈ sf.owners ∧ sf.owners.length ≥ 2 ∧ NoUnilateralGroupControl sf attacker := by
  induction htrace with
  | refl s => exact ⟨hopen0, hvic0, hn0, hnoCtrl0⟩
  | step hP hstep hrest ih =>
      rename_i s1 s2 s3 op d approvals
      have hle1 := distinctValidOwners_crypto_single_attacker s1 d attacker approvals hnoCtrl0 hP.1
      have hnoQ : ¬ floorStructuralQuorumMet s1 (distinctValidOwners s1 d approvals) := by
        intro hq; have hge2 := hq.2.2.2.1 hn0; omega
      cases hstep with
      | closeLane _ hq => exact False.elim (hnoQ hq)
      | transferLane _ hq => exact False.elim (hnoQ hq)
      | removeOwner _ hq => exact False.elim (hnoQ hq)
      | addOwner hq => exact False.elim (hnoQ hq)
      | setThreshold _ hq => exact False.elim (hnoQ hq)
      | @syncGroup _ _ snap groupSigs _ _ hauth =>
          by_cases hga : snap.groupId = attacker
          · refine ih hopen0 hvic0 hn0 ?_
            intro g sn hne hget
            dsimp only at hget
            have hne_s : g ≠ snap.groupId := by rw [hga]; exact hne
            simp only [hne_s, ↓reduceIte] at hget
            exact hnoCtrl0 g sn hne hget
          · cases hcur : s1.groupSnapshots snap.groupId with
            | none =>
                rw [hcur] at hauth
                exact False.elim (hnoQ hauth)
            | some oldSnap =>
                rw [hcur] at hauth
                dsimp only at hauth
                have hbound := validGroupMemberSigners_single_attacker s1.coreKeys oldSnap d groupSigs attacker hP.2
                have ⟨hth1, hctrl⟩ := hnoCtrl0 snap.groupId oldSnap hga hcur
                rcases hctrl with hnotmem | hge2
                · rw [hbound.1 hnotmem] at hauth
                  simp at hauth
                  omega
                · have := hbound.2; omega
      | rotateOwnKey _ _ _ =>
          exact ih hopen0 hvic0 hn0 hnoCtrl0

/-- **2-Act-Safe (and Arbitrary `k`-Act Trace-Safe!) S73 Theorem (Owner-Attributed Form):**
    Starting from ANY open lane with `owners.length ≥ 2` containing a loyal co-owner `victim`,
    NO finite sequence of governance acts attributed solely to a single rogue owner `attacker`
    can EVER close the lane, remove `victim`, or shrink `owners.length` below 2! -/
theorem s73_multi_step_trace_safe [SigVerifier PubKey Digest Sig]
    (s0 sf : LaneGovState) (attacker victim : OwnerPrincipalId)
    (hopen0 : s0.closed = false)
    (hvic0 : victim ∈ s0.owners)
    (hn0 : s0.owners.length ≥ 2)
    (htrace : GovTrace (fun approvals => ∀ a ∈ approvals, a.ownerOf = attacker) s0 sf) :
    sf.closed = false ∧ victim ∈ sf.owners ∧ sf.owners.length ≥ 2 := by
  induction htrace with
  | refl s => exact ⟨hopen0, hvic0, hn0⟩
  | step hP hstep hrest ih =>
      rename_i s1 s2 s3 op d approvals
      have hnoQ := single_owner_cannot_satisfy_floor_quorum s1 d attacker approvals hn0 hP
      cases hstep with
      | closeLane _ hq => exact False.elim (hnoQ hq)
      | transferLane _ hq => exact False.elim (hnoQ hq)
      | removeOwner _ hq => exact False.elim (hnoQ hq)
      | addOwner hq => exact False.elim (hnoQ hq)
      | setThreshold _ hq => exact False.elim (hnoQ hq)
      | syncGroup _ _ _ => exact ih hopen0 hvic0 hn0
      | rotateOwnKey _ _ _ => exact ih hopen0 hvic0 hn0

/-- **Multi-Key Single-Owner Coup Blocked on `GovStep`:**
    Even when a single owner `attacker` submits multiple distinct valid core keys,
    NO structural governance step (`closeLane`, `transferLane`, `removeOwner`, `addOwner`,
    `setThreshold`) can succeed when `owners.length ≥ 2`. -/
theorem multi_key_single_owner_coup_blocked [SigVerifier PubKey Digest Sig]
    (s s' : LaneGovState) (attacker : OwnerPrincipalId)
    (d : Digest) (approvals : List GovApproval)
    (hn : s.owners.length ≥ 2)
    (hall : ∀ a ∈ approvals, a.ownerOf = attacker) :
    (¬ GovStep s .closeLane d approvals s') ∧
    (∀ newOwners newThresh, ¬ GovStep s (.transferLane newOwners newThresh) d approvals s') ∧
    (∀ target, ¬ GovStep s (.removeOwner target) d approvals s') ∧
    (∀ newOwner, ¬ GovStep s (.addOwner newOwner) d approvals s') ∧
    (∀ newThresh, ¬ GovStep s (.setThreshold newThresh) d approvals s') := by
  have hnoQ := single_owner_cannot_satisfy_floor_quorum s d attacker approvals hn hall
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro h; cases h with | closeLane _ hq => exact hnoQ hq
  · intro _ _ h; cases h with | transferLane _ hq => exact hnoQ hq
  · intro _ h; cases h with | removeOwner _ hq => exact hnoQ hq
  · intro _ h; cases h with | addOwner hq => exact hnoQ hq
  · intro _ h; cases h with | setThreshold _ hq => exact hnoQ hq

/-- **S72 Purposeful-Only Closure:**
    No governance operation other than an explicit `.closeLane` can ever close a lane. -/
theorem s72_non_close_acts_never_close [SigVerifier PubKey Digest Sig]
    (s s' : LaneGovState) (op : GovOp) (d : Digest) (approvals : List GovApproval)
    (hne : op ≠ .closeLane)
    (hstep : GovStep s op d approvals s') :
    s'.closed = s.closed := by
  cases hstep with
  | closeLane _ _ => exact False.elim (hne rfl)
  | transferLane _ _ => rfl
  | removeOwner _ _ => rfl
  | addOwner _ => rfl
  | setThreshold _ _ => rfl
  | syncGroup _ _ _ => rfl
  | rotateOwnKey _ _ _ => rfl

/-- Open parameterized monotone quorum family evaluated natively by Waist 1 over
    distinct `OwnerPrincipalId`s. -/
structure MonotoneQuorum where
  accepts : List OwnerPrincipalId → List OwnerPrincipalId → Prop
  monotone : ∀ owners s1 s2, (∀ x ∈ s1, x ∈ s2) → accepts owners s1 → accepts owners s2
  s73Floor : ∀ owners signers, owners.length ≥ 2 → accepts owners signers → signers.length ≥ 2

theorem monotone_quorum_blocks_single_owner [SigVerifier PubKey Digest Sig]
    (Q : MonotoneQuorum) (s : LaneGovState) (d : Digest)
    (attacker : OwnerPrincipalId) (approvals : List GovApproval)
    (hn : s.owners.length ≥ 2)
    (hall : ∀ a ∈ approvals, a.ownerOf = attacker) :
    ¬ Q.accepts s.owners (distinctValidOwners s d approvals) := by
  intro hacc
  have hge2 := Q.s73Floor s.owners _ hn hacc
  have hle1 := multi_key_single_owner_counts_at_most_one s d attacker approvals hall
  omega

/-- **Owner-Stuffing Resistance:**
    In any lane with `n ≥ 2` owners, a single owner cannot execute `addOwner` to stuff
    sockpuppet owners and hijack majority/quorum control. -/
theorem owner_stuffing_blocked [SigVerifier PubKey Digest Sig]
    (s s' : LaneGovState) (attacker sockpuppet : OwnerPrincipalId)
    (d : Digest) (approvals : List GovApproval)
    (hn : s.owners.length ≥ 2)
    (hall : ∀ a ∈ approvals, a.ownerOf = attacker) :
    ¬ GovStep s (.addOwner sockpuppet) d approvals s' := by
  intro hstep
  cases hstep with
  | addOwner hq => exact single_owner_cannot_satisfy_floor_quorum s d attacker approvals hn hall hq

/-- **Majority `2k > n` Blocks 2-of-5 Coup (Call 5 Day-1 Default):**
    Under `GovThreshold.majority` on a 5-owner lane, 2 distinct signing owners fail quorum. -/
theorem majority_blocks_2_of_5_coup
    (s : LaneGovState) (signers : List OwnerPrincipalId)
    (hth : s.threshold = .majority)
    (hn : s.owners.length = 5)
    (hsig : signers.length ≤ 2) :
    ¬ floorStructuralQuorumMet s signers := by
  intro hq
  have hsat := hq.2.2.1
  rw [hth, hn] at hsat
  simp [GovThreshold.satisfied] at hsat
  omega

theorem distinctValidOwners_singleton_person [SigVerifier PubKey Digest Sig]
    (s : LaneGovState) (d : Digest) (o : OwnerPrincipalId) (pk : PubKey) (sig : Sig)
    (hmem : o ∈ s.owners) (hperson : o.kind = .person)
    (hpk : pk ∈ s.coreKeys o) (hver : SigVerifier.verify pk d sig = true) :
    distinctValidOwners s d [.personSig ⟨o, pk, sig⟩] = [o] := by
  have h1 : listHas o s.owners = true := (listHas_iff o s.owners).2 hmem
  have h2 : listHas pk (s.coreKeys o) = true := (listHas_iff pk (s.coreKeys o)).2 hpk
  have hv : verifyGovApproval s d (.personSig ⟨o, pk, sig⟩) = some o := by
    have hpk_eq : (OwnerKind.person == OwnerKind.person) = true := rfl
    simp [verifyGovApproval, verifyPersonCoreSig, h1, hperson, hpk_eq, h2, hver]
  unfold distinctValidOwners
  rw [List.filterMap_cons_some hv, List.filterMap_nil]
  simp [dedupOwners, listHas]

/-- **S72 (Sole-Owner Purposeful Closure) + Never-Close-`:base` + Never-Dead-End Governance:**
    1. A sole owner `o` of a non-`:base` open lane with reserved room and a verified core key
       can ALWAYS purposefully close her lane (independent of any `:base` validators!).
    2. `:base` (`laneId.isBase = true`) can NEVER be closed by ANY approvals.
    3. Every governance transition preserves `thresholdSatisfiable` (non-empty `Nodup` owners
       AND satisfiable threshold — zero deadlocked governance!). -/
theorem s72_sole_owner_purposeful_close [SigVerifier PubKey Digest Sig]
    (s : LaneGovState) (o : OwnerPrincipalId) (pk : PubKey) (sig : Sig) (d : Digest)
    (hnotBase : s.laneId.isBase = false)
    (hopen : s.closed = false)
    (hroom : s.reservedRoom ≥ 1)
    (hsole : s.owners = [o])
    (hperson : o.kind = .person)
    (hpk : pk ∈ s.coreKeys o)
    (hver : SigVerifier.verify pk d sig = true)
    (hth : s.threshold = .kOfN 1 ∨ s.threshold = .majority) :
    GovStep s .closeLane d [.personSig ⟨o, pk, sig⟩] { s with closed := true } := by
  apply GovStep.closeLane hnotBase
  have hvalid : distinctValidOwners s d [.personSig ⟨o, pk, sig⟩] = [o] :=
    distinctValidOwners_singleton_person s d o pk sig
      (by rw [hsole]; exact List.mem_cons_self ..) hperson hpk hver
  refine ⟨hopen, hroom, ?_, ?_, ?_⟩
  · rw [hvalid, hsole]
    rcases hth with ht | ht <;> simp [ht, GovThreshold.satisfied]
  · rw [hsole]; intro h; simp at h
  · rw [hvalid]; simp

theorem base_lane_never_closed [SigVerifier PubKey Digest Sig]
    (s0 sf : LaneGovState)
    (hbase : s0.laneId.isBase = true)
    (hopen0 : s0.closed = false)
    (htrace : GovTrace (fun _ => True) s0 sf) :
    sf.closed = false ∧ sf.laneId.isBase = true := by
  induction htrace with
  | refl s => exact ⟨hopen0, hbase⟩
  | step _ hstep hrest ih =>
      cases hstep with
      | closeLane hnotBase _ => rw [hbase] at hnotBase; cases hnotBase
      | transferLane _ hq => exact ih hbase hq.1
      | removeOwner _ hq => exact ih hbase hq.1
      | addOwner hq => exact ih hbase hq.1
      | setThreshold _ hq => exact ih hbase hq.1
      | syncGroup ho _ _ => exact ih hbase ho
      | rotateOwnKey ho _ _ => exact ih hbase ho

/-- **Never 4 (No Dead-End Governance — Full Satisfiability Preservation):**
    Every `GovStep` preserves `thresholdSatisfiable s.owners s.threshold`
    (non-empty `Nodup` owner set AND satisfiable threshold, so the active owner set
    can NEVER become permanently deadlocked!). -/
theorem no_dead_end_governance [SigVerifier PubKey Digest Sig]
    (s s' : LaneGovState) (op : GovOp) (d : Digest) (approvals : List GovApproval)
    (hsat : thresholdSatisfiable s.owners s.threshold)
    (hstep : GovStep s op d approvals s') :
    thresholdSatisfiable s'.owners s'.threshold ∧
    s'.threshold.satisfied s'.owners.length s'.owners.length = true := by
  have hpres : thresholdSatisfiable s'.owners s'.threshold := by
    cases hstep with
    | closeLane _ _ => exact hsat
    | transferLane hsat' _ => exact hsat'
    | removeOwner hsat' _ => exact hsat'
    | addOwner _ =>
        rename_i newOwner _
        rcases hsat with ⟨hlen, hnd, ht⟩
        have hlen_ge := dedupOwners_cons_length_ge (x := newOwner) hnd
        dsimp only [thresholdSatisfiable]
        refine ⟨by omega, nodup_dedupOwners _, ?_⟩
        cases hth : s.threshold with
        | kOfN k =>
            rw [hth] at ht
            omega
        | majority => trivial
    | setThreshold hsat' _ => exact hsat'
    | syncGroup _ _ _ => exact hsat
    | rotateOwnKey _ _ _ => exact hsat
  exact ⟨hpres, (thresholdSatisfiable_implies_quorum_achievable s'.owners s'.threshold hpres).1⟩

theorem no_zero_owner_dead_end [SigVerifier PubKey Digest Sig]
    (s s' : LaneGovState) (op : GovOp) (d : Digest) (approvals : List GovApproval)
    (hsat : thresholdSatisfiable s.owners s.threshold)
    (hstep : GovStep s op d approvals s') :
    s'.owners.length ≥ 1 :=
  (no_dead_end_governance s s' op d approvals hsat hstep).1.1

/-- **Deadlock Counterexample Witness (Verifier #17 #2):**
    On a 3-owner lane `[o1, o2, o3]` with `threshold = .kOfN 3`, removing `o3` (leaving 2 < 3),
    raising threshold to `.kOfN 99`, or transferring to `[o1]` with `.kOfN 2` are ALL rejected! -/
theorem deadlock_threshold_mutations_rejected [SigVerifier PubKey Digest Sig]
    (s s' : LaneGovState) (o1 o2 o3 : OwnerPrincipalId) (d : Digest) (approvals : List GovApproval)
    (h13 : o1 ≠ o3) (h23 : o2 ≠ o3)
    (howners : s.owners = [o1, o2, o3])
    (hth : s.threshold = .kOfN 3) :
    (¬ GovStep s (.removeOwner o3) d approvals s') ∧
    (¬ GovStep s (.setThreshold (.kOfN 99)) d approvals s') ∧
    (¬ GovStep s (.transferLane [o1] (.kOfN 2)) d approvals s') := by
  refine ⟨?_, ?_, ?_⟩
  · intro hstep
    cases hstep with
    | removeOwner hsat _ =>
        have ht := hsat.2.2
        rw [hth, howners] at ht
        simp [h13, h23] at ht
  · intro hstep
    cases hstep with
    | setThreshold hsat _ =>
        have ht := hsat.2.2
        rw [howners] at ht
        simp at ht
  · intro hstep
    cases hstep with
    | transferLane hsat _ =>
        have ht := hsat.2.2
        simp [dedupOwners, listHas] at ht

/-! ## §4. THE CALL 4 vs CALL 5 TENSION THEOREM FOR SID -/

/-! ### §4.1 Half 1: Unconditional Floor S73 Makes `n = 2` Inactivity Recovery Impossible
    Under ANY Narrowing `:base` Rule -/

/-- Any `:base` governance rule may only narrow (never widen) Waist 1's fixed Floor gate. -/
abbrev NarrowingBaseRule := LaneGovState → GovOp → Bool

inductive NarrowedGovStep [SigVerifier PubKey Digest Sig] (baseRule : NarrowingBaseRule) :
    LaneGovState → GovOp → Digest → List GovApproval → LaneGovState → Prop where
  | mk {s s' : LaneGovState} {op : GovOp} {d : Digest} {approvals : List GovApproval}
      (hfloor : GovStep s op d approvals s')
      (hbase  : baseRule s op = true) :
      NarrowedGovStep baseRule s op d approvals s'

inductive NarrowedGovTrace [SigVerifier PubKey Digest Sig]
    (baseRule : NarrowingBaseRule) (P : List GovApproval → Prop) :
    LaneGovState → LaneGovState → Prop where
  | refl (s : LaneGovState) : NarrowedGovTrace baseRule P s s
  | step {s1 s2 s3 : LaneGovState} {op : GovOp} {d : Digest} {approvals : List GovApproval}
      (hP : P approvals)
      (hstep : NarrowedGovStep baseRule s1 op d approvals s2)
      (hrest : NarrowedGovTrace baseRule P s2 s3) :
      NarrowedGovTrace baseRule P s1 s3

/-- **Exact Tension Theorem (Half 1 — Impossibility):**
    Suppose a lane has `n = 2` distinct owners `[o1, o2]` (`o1 ≠ o2`), and `o2` vanishes
    permanently (never produces another signature). Then under unconditional Floor S73,
    for EVERY narrowing `:base` rule `R : NarrowingBaseRule` (no matter how clever a
    `:base` clock-inactivity fallback is written in Waist-2 data!) and EVERY finite trace
    where `o2` does not sign, `o2` remains an owner forever and the lane can NEVER be
    closed or handed away by `o1` alone! -/
theorem s73_n2_inactivity_recovery_impossible [SigVerifier PubKey Digest Sig]
    (s0 sf : LaneGovState) (o1 o2 : OwnerPrincipalId)
    (baseRule : NarrowingBaseRule)
    (hopen0 : s0.closed = false)
    (hne : o1 ≠ o2)
    (hpair : s0.owners = [o1, o2])
    (htrace : NarrowedGovTrace baseRule
      (fun approvals => ∀ a ∈ approvals, a.ownerOf ≠ o2) s0 sf) :
    sf.closed = false ∧ o2 ∈ sf.owners ∧ sf.owners = [o1, o2] := by
  induction htrace with
  | refl s =>
      refine ⟨hopen0, ?_, hpair⟩
      rw [hpair]; simp
  | step hP hstep hrest ih =>
      rename_i s1 s2 s3 op d approvals
      rcases hstep with ⟨hfloor, _⟩
      -- Any valid signer in `s1` (whose owners are `[o1, o2]`) with `ownerOf ≠ o2` must equal `o1`!
      have hall_o1 : ∀ x ∈ distinctValidOwners s1 d approvals, x = o1 := by
        intro x hx
        rcases distinctValidOwners_subset_attributed s1 d approvals hx with ⟨a, ha_mem, ha_own, hx_mem⟩
        rw [hpair] at hx_mem
        simp only [List.mem_cons, List.not_mem_nil, or_false] at hx_mem
        rcases hx_mem with rfl | rfl
        · rfl
        · exact False.elim (hP a ha_mem ha_own)
      have hcard_le1 : (distinctValidOwners s1 d approvals).length ≤ 1 := by
        unfold distinctValidOwners
        apply dedupOwners_singleton_bound o1
        intro x hx
        exact hall_o1 x (by unfold distinctValidOwners; exact mem_dedupOwners.2 hx)
      have hnoQ : ¬ floorStructuralQuorumMet s1 (distinctValidOwners s1 d approvals) := by
        intro hq
        have hlen2 : (List.cons o1 [o2]).length ≥ 2 := by simp
        rw [← hpair] at hlen2
        have hge2 := hq.2.2.2.1 hlen2
        omega
      cases hfloor with
      | closeLane _ hq => exact False.elim (hnoQ hq)
      | transferLane _ hq => exact False.elim (hnoQ hq)
      | removeOwner _ hq => exact False.elim (hnoQ hq)
      | addOwner hq => exact False.elim (hnoQ hq)
      | setThreshold _ hq => exact False.elim (hnoQ hq)
      | syncGroup _ _ _ => exact ih hopen0 hpair
      | rotateOwnKey _ _ _ => exact ih hopen0 hpair

/-! ### §4.2 Half 2: Explicit Waist-1 Time-Locked Inactivity Escape Hatch Restores `n = 2`
    Recovery While Preserving S73 Against Active Co-Owners -/

structure InactivityHatchConfig where
  timeout     : Nat
  timeout_pos : timeout > 0

/-- Extended Waist-1 governance operations adding an explicit operator-clock-witnessed
    time-locked inactivity escape hatch. -/
inductive HatchGovOp where
  | baseOp                    (op : GovOp)
  | operatorClockTick         (newTick : Nat) (opSeal : OperatorSeal)
  | challengeInactivity       (challenger target : OwnerPrincipalId)
  | ownerHeartbeat            (owner : OwnerPrincipalId)
  | finalizeInactivityRemoval (challenger target : OwnerPrincipalId)
deriving DecidableEq, Repr

/-- Clamp a `.kOfN` threshold when the inactivity escape hatch removes a vanished co-owner,
    so the remaining owner(s) are never deadlocked with `k > owners.length`. -/
def clampThreshold (owners : List OwnerPrincipalId) : GovThreshold → GovThreshold
  | .kOfN k   => .kOfN (min k owners.length)
  | .majority => .majority

inductive HatchGovStep [SigVerifier PubKey Digest Sig]
    (cfg : InactivityHatchConfig) (opPubKey : PubKey) :
    LaneGovState → HatchGovOp → Digest → List GovApproval → LaneGovState → Prop where
  | baseOp {s s' : LaneGovState} {op : GovOp} {d : Digest} {approvals : List GovApproval}
      (h : GovStep s op d approvals s') :
      HatchGovStep cfg opPubKey s (.baseOp op) d approvals s'
  | operatorClockTick {s : LaneGovState} {newTick : Nat} {opSeal : OperatorSeal}
      {d : Digest} {approvals : List GovApproval}
      (hmono : newTick ≥ s.lastClockTick)
      (hopKey : opSeal.opPubKey = opPubKey)
      (hver : SigVerifier.verify opPubKey opSeal.payloadDigest opSeal.sig = true) :
      HatchGovStep cfg opPubKey s (.operatorClockTick newTick opSeal) d approvals
        { s with lastClockTick := newTick }
  | challengeInactivity {s : LaneGovState} {challenger target : OwnerPrincipalId}
      {d : Digest} {approvals : List GovApproval}
      (hopen : s.closed = false)
      (hchall : challenger ∈ distinctValidOwners s d approvals)
      (htarg : target ∈ s.owners)
      (hne : challenger ≠ target)
      (hnoPending : s.pendingChallenge = none) :
      HatchGovStep cfg opPubKey s (.challengeInactivity challenger target) d approvals
        { s with pendingChallenge := some ⟨challenger, target, s.lastClockTick⟩ }
  | ownerHeartbeat {s : LaneGovState} {owner : OwnerPrincipalId}
      {d : Digest} {approvals : List GovApproval}
      (hopen : s.closed = false)
      (howner : owner ∈ distinctValidOwners s d approvals) :
      HatchGovStep cfg opPubKey s (.ownerHeartbeat owner) d approvals
        { s with pendingChallenge :=
            match s.pendingChallenge with
            | some c => if c.target = owner then none else some c
            | none   => none }
  | finalizeInactivityRemoval {s : LaneGovState} {challenger target : OwnerPrincipalId}
      {d : Digest} {approvals : List GovApproval} {c : InactivityChallenge}
      (hopen : s.closed = false)
      (hchall : challenger ∈ distinctValidOwners s d approvals)
      (hpend : s.pendingChallenge = some c)
      (htarg : c.target = target)
      (hne : challenger ≠ target)
      (helapsed : s.lastClockTick ≥ c.startedAt + cfg.timeout)
      (hremains : (s.owners.filter (fun o => decide (o ≠ target))).length ≥ 1) :
      HatchGovStep cfg opPubKey s (.finalizeInactivityRemoval challenger target) d approvals
        { s with
          owners := s.owners.filter (fun o => decide (o ≠ target)),
          threshold := clampThreshold (s.owners.filter (fun o => decide (o ≠ target))) s.threshold,
          pendingChallenge := none }

/-- Trace of extended escape-hatch governance steps. -/
inductive HatchGovTrace [SigVerifier PubKey Digest Sig]
    (cfg : InactivityHatchConfig) (opPubKey : PubKey)
    (StepPred : LaneGovState → HatchGovOp → List GovApproval → Prop) :
    LaneGovState → LaneGovState → Prop where
  | refl (s : LaneGovState) : HatchGovTrace cfg opPubKey StepPred s s
  | step {s1 s2 s3 : LaneGovState} {op : HatchGovOp} {d : Digest} {approvals : List GovApproval}
      (hP : StepPred s1 op approvals)
      (hstep : HatchGovStep cfg opPubKey s1 op d approvals s2)
      (hrest : HatchGovTrace cfg opPubKey StepPred s2 s3) :
      HatchGovTrace cfg opPubKey StepPred s1 s3

/-- **Exact Tension Theorem (Half 2A — Recovery Restored for `n = 2`):**
    With the explicit Waist-1 time-locked inactivity escape hatch, in an `n = 2` lane `[o1, o2]`
    where `o2` vanishes, `o1` + an operator-sealed clock advance `lastClockTick + timeout` CAN
    remove vanished `o2` cleanly in 3 steps (`challenge -> clockTick -> finalize`), restoring liveness! -/
theorem inactivity_hatch_restores_n2_recovery [SigVerifier PubKey Digest Sig]
    (cfg : InactivityHatchConfig) (opPubKey : PubKey)
    (s0 : LaneGovState) (o1 o2 : OwnerPrincipalId)
    (pk1 : PubKey) (sig1 : Sig) (d : Digest) (clockSeal : OperatorSeal)
    (hopen : s0.closed = false)
    (hne : o1 ≠ o2)
    (howners : s0.owners = [o1, o2])
    (hnoPend : s0.pendingChallenge = none)
    (hperson : o1.kind = .person)
    (hpk : pk1 ∈ s0.coreKeys o1)
    (hver1 : SigVerifier.verify pk1 d sig1 = true)
    (hsealKey : clockSeal.opPubKey = opPubKey)
    (hsealVer : SigVerifier.verify opPubKey clockSeal.payloadDigest clockSeal.sig = true) :
    ∃ sf,
      HatchGovTrace cfg opPubKey (fun _ _ _ => True) s0 sf ∧
      sf.owners = [o1] ∧
      o2 ∉ sf.owners := by
  let app1 : List GovApproval := [.personSig ⟨o1, pk1, sig1⟩]
  have ho1_mem : o1 ∈ s0.owners := by rw [howners]; exact List.mem_cons_self ..
  have ho2_mem : o2 ∈ s0.owners := by rw [howners]; simp
  have hvalid0 : o1 ∈ distinctValidOwners s0 d app1 := by
    rw [distinctValidOwners_singleton_person s0 d o1 pk1 sig1 ho1_mem hperson hpk hver1]
    exact List.mem_cons_self ..
  let s1 : LaneGovState := { s0 with pendingChallenge := some ⟨o1, o2, s0.lastClockTick⟩ }
  have hstep1 : HatchGovStep cfg opPubKey s0 (.challengeInactivity o1 o2) d app1 s1 :=
    HatchGovStep.challengeInactivity hopen hvalid0 ho2_mem hne hnoPend
  let t1 := s0.lastClockTick + cfg.timeout
  let s2 : LaneGovState := { s1 with lastClockTick := t1 }
  have hstep2 : HatchGovStep cfg opPubKey s1 (.operatorClockTick t1 clockSeal) d [] s2 :=
    HatchGovStep.operatorClockTick (by simp [s1, t1]) hsealKey hsealVer
  have hvalid2 : o1 ∈ distinctValidOwners s2 d app1 := by
    rw [distinctValidOwners_singleton_person s2 d o1 pk1 sig1 ho1_mem hperson hpk hver1]
    exact List.mem_cons_self ..
  have hfilt : s2.owners.filter (fun o => decide (o ≠ o2)) = [o1] := by
    simp [s2, s1, howners, hne]
  let sf : LaneGovState :=
    { s2 with
      owners := [o1],
      threshold := clampThreshold [o1] s2.threshold,
      pendingChallenge := none }
  have hstep3 : HatchGovStep cfg opPubKey s2 (.finalizeInactivityRemoval o1 o2) d app1 sf := by
    have h := HatchGovStep.finalizeInactivityRemoval (cfg := cfg) (opPubKey := opPubKey)
      (s := s2) (challenger := o1) (target := o2) (d := d) (approvals := app1)
      (c := ⟨o1, o2, s0.lastClockTick⟩)
      hopen hvalid2 rfl rfl hne (by simp [s2, t1]) (by rw [hfilt]; simp)
    rw [hfilt] at h
    exact h
  refine ⟨sf, ?_, rfl, ?_⟩
  · exact HatchGovTrace.step trivial hstep1
      (HatchGovTrace.step trivial hstep2
        (HatchGovTrace.step trivial hstep3 (HatchGovTrace.refl sf)))
  · intro hmem
    simp only [sf, List.mem_cons, List.not_mem_nil, or_false] at hmem
    exact hne hmem.symm

/-- Formal active co-owner liveness condition: whenever a pending challenge targets `victim`,
    no clock tick advances to `c.startedAt + cfg.timeout` before `victim` cancels it via heartbeat.
    (Equivalently: an active co-owner checks in within every `timeout` window.) -/
def ActiveCoOwnerStep (cfg : InactivityHatchConfig) (attacker victim : OwnerPrincipalId)
    (s : LaneGovState) (op : HatchGovOp) (approvals : List GovApproval) : Prop :=
  match op with
  | .operatorClockTick newTick _ =>
      ∀ c, s.pendingChallenge = some c → c.target = victim → newTick < c.startedAt + cfg.timeout
  | .ownerHeartbeat owner => owner = victim
  | _ => ∀ a ∈ approvals, a.ownerOf = attacker

/-- **Exact Tension Theorem (Half 2B — S73 Preserved Against Active Co-Owners):**
    Even WITH the explicit Waist-1 inactivity escape hatch enabled, against ANY active co-owner
    `victim` (who responds before `timeout` elapses), NO sequence of acts by a rogue co-owner
    `attacker` alone (using `baseOp`, `challengeInactivity`, `finalizeInactivityRemoval`, or
    multiple keys) can EVER remove `victim`, close the lane, or shrink `owners.length` below 2! -/
theorem inactivity_hatch_preserves_s73_against_active_coowner [SigVerifier PubKey Digest Sig]
    (cfg : InactivityHatchConfig) (opPubKey : PubKey)
    (s0 sf : LaneGovState) (attacker victim : OwnerPrincipalId)
    (hopen0 : s0.closed = false)
    (hvic0 : victim ∈ s0.owners)
    (hn0 : s0.owners.length ≥ 2)
    (hne : attacker ≠ victim)
    (hpend0 : ∀ c, s0.pendingChallenge = some c → c.target = victim → s0.lastClockTick < c.startedAt + cfg.timeout)
    (htrace : HatchGovTrace cfg opPubKey (ActiveCoOwnerStep cfg attacker victim) s0 sf) :
    sf.closed = false ∧ victim ∈ sf.owners ∧ sf.owners.length ≥ 2 := by
  induction htrace with
  | refl s => exact ⟨hopen0, hvic0, hn0⟩
  | step hP hstep hrest ih =>
      rename_i s1 s2 s3 op d approvals
      cases hstep with
      | baseOp hgov =>
          have hnoQ := single_owner_cannot_satisfy_floor_quorum s1 d attacker approvals hn0 hP
          cases hgov with
          | closeLane _ hq => exact False.elim (hnoQ hq)
          | transferLane _ hq => exact False.elim (hnoQ hq)
          | removeOwner _ hq => exact False.elim (hnoQ hq)
          | addOwner hq => exact False.elim (hnoQ hq)
          | setThreshold _ hq => exact False.elim (hnoQ hq)
          | syncGroup _ _ _ => exact ih hopen0 hvic0 hn0 hpend0
          | rotateOwnKey _ _ _ => exact ih hopen0 hvic0 hn0 hpend0
      | operatorClockTick _ _ _ =>
          exact ih hopen0 hvic0 hn0 hP
      | challengeInactivity _ _ _ _ _ =>
          refine ih hopen0 hvic0 hn0 ?_
          intro c hc _
          simp only [Option.some.injEq] at hc
          subst hc
          dsimp only
          have htp := cfg.timeout_pos
          omega
      | @ownerHeartbeat owner _ _ _ _ =>
          refine ih hopen0 hvic0 hn0 ?_
          intro c hc htarg
          have hown : owner = victim := hP
          subst hown
          cases hcur : s1.pendingChallenge with
          | none => simp [hcur] at hc
          | some c0 =>
              simp only [hcur] at hc
              by_cases hct : c0.target = owner
              · simp [hct] at hc
              · simp [hct] at hc
                subst hc
                exact False.elim (hct htarg)
      | @finalizeInactivityRemoval challenger target _ _ c _ hchall hpend htarg hneCT helapsed _ =>
          have htneV : target ≠ victim := by
            intro hteq
            have hlt := hpend0 c hpend (by rw [htarg, hteq])
            omega
          have hchAttr := distinctValidOwners_subset_attributed s1 d approvals hchall
          rcases hchAttr with ⟨a, ha_mem, ha_own, hch_mem⟩
          have hch_eq : challenger = attacker := by
            rw [← ha_own]; exact hP a ha_mem
          have hvic_surv : victim ∈ s1.owners.filter (fun o => decide (o ≠ target)) := by
            rw [List.mem_filter]
            exact ⟨hvic0, by simp [htneV.symm]⟩
          have hatt_surv : attacker ∈ s1.owners.filter (fun o => decide (o ≠ target)) := by
            rw [List.mem_filter]
            refine ⟨by rw [← hch_eq]; exact hch_mem, ?_⟩
            have : attacker ≠ target := by rw [← hch_eq]; exact hneCT
            simp [this]
          have hlen_surv : (s1.owners.filter (fun o => decide (o ≠ target))).length ≥ 2 :=
            length_ge_two_of_mem_ne hatt_surv hvic_surv hne
          exact ih hopen0 hvic_surv hlen_surv (fun c hc => by cases hc)

/-! ## §5. A5 Narrowing Delegation Lattice (`perm`, `#softland/voucher`, `:release`) -/

/-- Scope of a `:release` grant (pinned code digest + authorized source parts). -/
structure ReleaseGrantScope where
  pinnedDigest : Digest
  sources      : List (LaneId × PartId)
deriving DecidableEq, Repr, BEq, Inhabited

/-- Kinds of lent authority governed by A5 narrowing delegation. -/
inductive GrantKind where
  | perm
  | voucher (v : VoucherRef)
  | release (scope : ReleaseGrantScope)
deriving DecidableEq, Repr, BEq

/-- A grant record stored locally on a lane's line.
    - `parent = none`: root grant issued directly by lane ownership.
    - `parent = some pid`: lent/sub-delegated from grant `pid`. -/
structure GrantRecord where
  grantId : String
  parent  : Option String
  grantor : PrincipalId
  grantee : PrincipalId
  rights  : RightSet
  kind    : GrantKind
  active  : Bool
deriving DecidableEq, Repr, BEq

abbrev GrantTable := List GrantRecord

def GrantTable.lookup (t : GrantTable) (gid : String) : Option GrantRecord :=
  t.find? (fun g => g.grantId == gid)

/-- Reflexive-transitive ancestor relation over `parent` links in a `GrantTable`. -/
inductive IsAncestor (t : GrantTable) : String → String → Prop where
  | refl (gid : String) : IsAncestor t gid gid
  | parentStep {anc mid desc : String} {gdesc : GrantRecord}
      (hl : t.lookup desc = some gdesc)
      (hp : gdesc.parent = some mid)
      (hrest : IsAncestor t anc mid) :
      IsAncestor t anc desc

/-- Strict (1+ parent hops) ancestor relation: `anc` is strictly upstream of `desc`
    in the delegation chain (`desc` was lent directly or transitively from `anc`). -/
inductive IsStrictAncestor (t : GrantTable) : String → String → Prop where
  | parent {pid desc : String} {gdesc : GrantRecord}
      (hl : t.lookup desc = some gdesc)
      (hp : gdesc.parent = some pid) :
      IsStrictAncestor t pid desc
  | step {anc mid desc : String} {gdesc : GrantRecord}
      (hl : t.lookup desc = some gdesc)
      (hp : gdesc.parent = some mid)
      (hup : IsStrictAncestor t anc mid) :
      IsStrictAncestor t anc desc

theorem strictAncestor_to_ancestor (t : GrantTable) {anc desc : String}
    (h : IsStrictAncestor t anc desc) : IsAncestor t anc desc := by
  induction h with
  | parent hl hp => exact IsAncestor.parentStep hl hp (IsAncestor.refl _)
  | step hl hp _ ih => exact IsAncestor.parentStep hl hp ih

/-- Well-formedness invariant enforced by Waist-1 gate on every grant creation (Acyclic Narrowing A5):
    0. Acyclicity: there exists a strict delegation depth/rank function decreasing along every
       `parent` link (`rank pid < rank gid`), making cyclic parent chains impossible!
    1. Every sub-lent grant's `rights` narrows its parent (`NarrowingLattice.le g.rights p.rights`).
    2. Lending requires parent's `canGive = true` (so `:see`/`:write` alone can never sub-lend!).
    3. Every `#softland/voucher` grant narrows `v.maxRights ≤ g.rights`.
    4. Every `:release` grant requires parent's `canRelease = true`, and sub-lent release
       grants narrow their source list (`sc.sources ⊆ psc.sources`). -/
def DelegationWF (t : GrantTable) : Prop :=
  ∃ rank : String → Nat,
    ∀ gid g, t.lookup gid = some g →
      (match g.kind with
       | .voucher v => NarrowingLattice.le v.maxRights g.rights
       | _          => True) ∧
      (∀ pid, g.parent = some pid →
        rank pid < rank gid ∧
        ∃ p, t.lookup pid = some p ∧
          NarrowingLattice.le g.rights p.rights ∧
          p.rights.canGive = true ∧
          (match g.kind with
           | .release sc =>
               p.rights.canRelease = true ∧
               (match p.kind with
                | .release psc => ∀ src ∈ sc.sources, src ∈ psc.sources
                | _            => True)
           | _ => True))

/-- Strict ancestry strictly decreases delegation rank (proving acyclicity). -/
theorem strictAncestor_rank_lt {t : GrantTable} {rank : String → Nat}
    (hrank : ∀ gid g, t.lookup gid = some g → ∀ pid, g.parent = some pid → rank pid < rank gid)
    {anc desc : String} (h : IsStrictAncestor t anc desc) :
    rank anc < rank desc := by
  induction h with
  | parent hl hp => exact hrank _ _ hl _ hp
  | step hl hp _ ih => exact Nat.lt_trans ih (hrank _ _ hl _ hp)

/-- Acyclicity corollary 1: no grant is a strict ancestor of itself. -/
theorem strictAncestor_irrefl (t : GrantTable) (hwf : DelegationWF t) (gid : String) :
    ¬ IsStrictAncestor t gid gid := by
  rcases hwf with ⟨rank, hwfR⟩
  intro h
  have hlt := strictAncestor_rank_lt (fun id g hl pid hp => ((hwfR id g hl).2 pid hp).1) h
  omega

/-- Acyclicity corollary 2: strict ancestry is asymmetric (`a ≺ b → ¬ b ≺ a`). -/
theorem strictAncestor_asymm (t : GrantTable) (hwf : DelegationWF t) {a b : String}
    (hab : IsStrictAncestor t a b) : ¬ IsStrictAncestor t b a := by
  rcases hwf with ⟨rank, hwfR⟩
  intro hba
  have h1 := strictAncestor_rank_lt (fun id g hl pid hp => ((hwfR id g hl).2 pid hp).1) hab
  have h2 := strictAncestor_rank_lt (fun id g hl pid hp => ((hwfR id g hl).2 pid hp).1) hba
  omega

/-- **Narrowing Transitivity along Arbitrary Delegation Chains:**
    For any `K`-hop lending chain `anc -> ... -> desc`, the leaf grant's rights are
    bounded above by the ancestor's rights in the `NarrowingLattice`. -/
theorem delegation_narrowing_transitive (t : GrantTable) (hwf : DelegationWF t)
    {anc desc : String} (hanc : IsAncestor t anc desc) :
    ∀ gAnc gDesc, t.lookup anc = some gAnc → t.lookup desc = some gDesc →
      NarrowingLattice.le gDesc.rights gAnc.rights := by
  rcases hwf with ⟨rank, hwfR⟩
  induction hanc with
  | refl =>
      intro g1 g2 h1 h2
      rw [h1] at h2; cases h2
      exact NarrowingLattice.le_refl _
  | parentStep hl hp hrest ih =>
      intro gAnc gDesc hAnc hDesc
      rw [hl] at hDesc; cases hDesc
      rcases ((hwfR _ _ hl).2 _ hp).2 with ⟨gMid, hMid, hleStep, _, _⟩
      have hleUp := ih gAnc gMid hAnc hMid
      exact NarrowingLattice.le_trans _ _ _ hleStep hleUp

/-- **Voucher Rights Bounded by Root Grantor (`#softland/voucher` A5):** -/
theorem voucher_rights_bounded_by_ancestor (t : GrantTable) (hwf : DelegationWF t)
    {anc desc : String} {gAnc gDesc : GrantRecord} {v : VoucherRef}
    (hanc : IsAncestor t anc desc)
    (hAnc : t.lookup anc = some gAnc)
    (hDesc : t.lookup desc = some gDesc)
    (hv : gDesc.kind = .voucher v) :
    NarrowingLattice.le v.maxRights gAnc.rights := by
  rcases hwf with ⟨rank, hwfR⟩
  have h1 := (hwfR _ _ hDesc).1
  rw [hv] at h1
  have h2 := delegation_narrowing_transitive t ⟨rank, hwfR⟩ hanc gAnc gDesc hAnc hDesc
  exact NarrowingLattice.le_trans _ _ _ h1 h2

/-- Concrete revoke operation marking `targetGrantId` inactive while keeping all other records intact. -/
def revokeGrantInTable (t : GrantTable) (targetGrantId : String) : GrantTable :=
  t.map (fun g => if g.grantId == targetGrantId then { g with active := false } else g)

/-- Revoking `targetGrantId` leaves lookup of every distinct `gid ≠ targetGrantId` completely unchanged. -/
theorem lookup_revokeGrantInTable_ne (t : GrantTable) (targetGrantId gid : String)
    (hne : gid ≠ targetGrantId) :
    (revokeGrantInTable t targetGrantId).lookup gid = t.lookup gid := by
  induction t with
  | nil => rfl
  | cons hd tl ih =>
      unfold revokeGrantInTable GrantTable.lookup at ih ⊢
      simp only [List.map_cons, List.find?_cons]
      by_cases hmatch : hd.grantId = gid
      · have hne_t : hd.grantId ≠ targetGrantId := by rw [hmatch]; exact hne
        have hbt : (hd.grantId == targetGrantId) = false := beq_false_of_ne hne_t
        have hbg : (hd.grantId == gid) = true := by rw [hmatch]; simp
        simp [hbt, hbg]
      · have hbg : (hd.grantId == gid) = false := beq_false_of_ne hmatch
        by_cases hmt : hd.grantId = targetGrantId
        · have hbt : (hd.grantId == targetGrantId) = true := by rw [hmt]; simp
          simp only [hbt, ↓reduceIte, hbg]
          exact ih
        · have hbt : (hd.grantId == targetGrantId) = false := beq_false_of_ne hmt
          simp only [hbt, Bool.false_eq_true, ↓reduceIte, hbg]
          exact ih

/-- Effective standing of a grant: active itself AND every ancestor in its chain up to a
    root grant (`parent = none`) is active! -/
inductive EffectiveActive (t : GrantTable) : String → Prop where
  | root {gid : String} {g : GrantRecord}
      (hl : t.lookup gid = some g)
      (hact : g.active = true)
      (hroot : g.parent = none) :
      EffectiveActive t gid
  | child {gid pid : String} {g : GrantRecord}
      (hl : t.lookup gid = some g)
      (hact : g.active = true)
      (hp : g.parent = some pid)
      (hparentActive : EffectiveActive t pid) :
      EffectiveActive t gid

/-- Genuine operational Waist-1 grant-revocation transition:
    - `selfEnd`: an `EffectiveActive` grant holder MAY voluntarily relinquish/end her OWN grant.
    - `downwardRevoke`: an `EffectiveActive` grantor MAY revoke any grant strictly lent downward
      from `actorGrantId` (`IsStrictAncestor t actorGrantId targetGrantId`).
    Crucially, `GrantRevokeStep` is defined constructively by legitimate downward/self authority
    (NOT by negating `IsAncestor`!), so upward-ending impossibility follows non-tautologically
    from delegation acyclicity! -/
inductive GrantRevokeStep : GrantTable → String → String → GrantTable → Prop where
  | selfEnd {t : GrantTable} {gid : String}
      (hact : EffectiveActive t gid) :
      GrantRevokeStep t gid gid (revokeGrantInTable t gid)
  | downwardRevoke {t : GrantTable} {actorGid targetGid : String}
      (hact : EffectiveActive t actorGid)
      (hdesc : IsStrictAncestor t actorGid targetGid) :
      GrantRevokeStep t actorGid targetGid (revokeGrantInTable t targetGid)

/-- **Self-End Permitted:** Any `EffectiveActive` grant holder may voluntarily end her own grant. -/
theorem a5_self_end_permitted (t : GrantTable) (gid : String) (hact : EffectiveActive t gid) :
    GrantRevokeStep t gid gid (revokeGrantInTable t gid) :=
  GrantRevokeStep.selfEnd hact

/-- **Non-Tautological A5 Theorem ("Nothing that is lent can be used to end what it is lent from"):**
    Under `DelegationWF t` (acyclic narrowing delegation), if `anc` is ANY strict ancestor of
    `actorGid` (`IsStrictAncestor t anc actorGid`), then NO `GrantRevokeStep` authorized by
    `actorGid` (whether perm, `#softland/voucher`, or `:release`) can EVER revoke `anc`!
    Proved non-tautologically via strict delegation-rank acyclicity (`strictAncestor_irrefl`
    and `strictAncestor_asymm`). -/
theorem a5_lent_grant_cannot_end_strict_ancestor (t : GrantTable) (hwf : DelegationWF t)
    {anc actorGid : String} (hanc : IsStrictAncestor t anc actorGid) :
    ∀ t', ¬ GrantRevokeStep t actorGid anc t' := by
  intro t' hstep
  cases hstep with
  | selfEnd _ =>
      exact strictAncestor_irrefl t hwf anc hanc
  | downwardRevoke _ hdesc =>
      exact strictAncestor_asymm t hwf hanc hdesc

/-- **Ending a Child Preserves Every Strict Ancestor's `EffectiveActive` Standing:**
    Under `DelegationWF t`, revoking `targetGid` leaves every strict ancestor `anc`
    (`IsStrictAncestor t anc targetGid`) and its entire parent chain up to the root
    completely intact and `EffectiveActive`! -/
theorem revoke_preserves_ancestor_effectiveActive (t : GrantTable) (hwf : DelegationWF t)
    {anc targetGid : String}
    (hanc : IsStrictAncestor t anc targetGid)
    (hact : EffectiveActive t anc) :
    EffectiveActive (revokeGrantInTable t targetGid) anc := by
  rcases hwf with ⟨rank, hwfR⟩
  have hrank : ∀ gid g, t.lookup gid = some g → ∀ pid, g.parent = some pid → rank pid < rank gid :=
    fun id g hl pid hp => ((hwfR id g hl).2 pid hp).1
  have hlt_anc : rank anc < rank targetGid := strictAncestor_rank_lt hrank hanc
  suffices ∀ gid, EffectiveActive t gid → rank gid < rank targetGid →
      EffectiveActive (revokeGrantInTable t targetGid) gid from
    this anc hact hlt_anc
  intro gid hga
  induction hga with
  | @root gid' g hl ha hr =>
      intro hlt
      have hne : gid' ≠ targetGid := by intro heq; rw [heq] at hlt; omega
      have hl' : (revokeGrantInTable t targetGid).lookup gid' = some g := by
        rw [lookup_revokeGrantInTable_ne t targetGid gid' hne]; exact hl
      exact EffectiveActive.root hl' ha hr
  | @child gid' pid' g hl ha hp _ ih =>
      intro hlt
      have hne : gid' ≠ targetGid := by intro heq; rw [heq] at hlt; omega
      have hl' : (revokeGrantInTable t targetGid).lookup gid' = some g := by
        rw [lookup_revokeGrantInTable_ne t targetGid gid' hne]; exact hl
      have hlt_p : rank pid' < rank targetGid := Nat.lt_trans (hrank gid' g hl pid' hp) hlt
      exact EffectiveActive.child hl' ha hp (ih hlt_p)

/-- **Ending a Permission Preserves Its Parent Chain (Record Retention):**
    Revoking `targetGrantId` leaves every distinct record `g` (`g.grantId ≠ targetGrantId`)
    present unchanged in the grant table. -/
theorem revoke_preserves_parent_chain (t : GrantTable) (targetGrantId otherId : String)
    (g : GrantRecord) (hne : otherId ≠ targetGrantId)
    (hmem : g ∈ t) (hid : g.grantId = otherId) :
    g ∈ revokeGrantInTable t targetGrantId := by
  unfold revokeGrantInTable
  rw [List.mem_map]
  refine ⟨g, hmem, ?_⟩
  have hbeq : (g.grantId == targetGrantId) = false := by
    rw [hid]
    exact beq_false_of_ne hne
  simp [hbeq]

/-! ## §6. Cross-Lane Session Attestation (`SessionLease`) & Instant Verifier Revocation -/

/-- Short-lived gate/operator-sealed session lease minted by a `:base` sign-in verifier `D`.
    Carried across lanes so revoking `D` at `base-point` invalidates active sessions immediately
    while leaving `:core-key` governance completely untouched. -/
structure SessionLease where
  sessionId      : String
  principal      : PrincipalId
  ephemeralKey   : PubKey
  verifierDigest : Digest
  mintedAt       : BasePoint
  expiresAt      : Nat
  opSeal         : OperatorSeal
deriving DecidableEq, Repr, BEq, Inhabited

/-- Abstract `:base` policy function mapping a `BasePoint` to active sign-in verifier digests. -/
abbrev BaseVerifierPolicy := BasePoint → Digest → Bool

/-- Waist-1 session validation check at a lane's current `basePoint` and operator clock `now`. -/
def sessionValidAt [SigVerifier PubKey Digest Sig]
    (opPubKey : PubKey) (policy : BaseVerifierPolicy)
    (bp : BasePoint) (now : Nat) (lease : SessionLease) : Bool :=
  (lease.opSeal.opPubKey == opPubKey) &&
  SigVerifier.verify opPubKey lease.opSeal.payloadDigest lease.opSeal.sig &&
  decide (now ≤ lease.expiresAt) &&
  policy bp lease.verifierDigest

/-- **Immediate Session Invalidation on Verifier Revocation:**
    If `:base` revokes sign-in verifier digest `D` at policy point `bp'`
    (`policy bp' D = false`), EVERY active `SessionLease` minted by `D` on ANY lane
    becomes immediately invalid at `bp'` — even before its `expiresAt` clock tick! -/
theorem revoke_verifier_invalidates_active_sessions [SigVerifier PubKey Digest Sig]
    (opPubKey : PubKey) (policy : BaseVerifierPolicy)
    (bp' : BasePoint) (now : Nat) (lease : SessionLease) (D : Digest)
    (hminted : lease.verifierDigest = D)
    (hrevoked : policy bp' D = false) :
    sessionValidAt opPubKey policy bp' now lease = false := by
  unfold sessionValidAt
  rw [hminted, hrevoked]
  simp

/-- Combined lane + policy state demonstrating strict separation of `:base` sign-in verifiers
    from Waist-1 `:core-key` governance. -/
structure LaneWithPolicy where
  gov       : LaneGovState
  basePoint : BasePoint
  policy    : BaseVerifierPolicy

def LaneWithPolicy.govStep [SigVerifier PubKey Digest Sig]
    (l : LaneWithPolicy) (op : GovOp) (d : Digest) (approvals : List GovApproval)
    (gov' : LaneGovState) : Prop :=
  GovStep l.gov op d approvals gov'

/-- **Core-Key Governance Immunity to `:base` Verifier Revocation:**
    Advancing `base-point` to `bp'` and revoking ANY (or ALL!) `:base` sign-in verifiers
    leaves every `:core-key` governance transition on the lane completely untouched (`↔`). -/
theorem revoke_verifier_leaves_core_key_governance_untouched [SigVerifier PubKey Digest Sig]
    (l : LaneWithPolicy) (bp' : BasePoint) (policy' : BaseVerifierPolicy)
    (op : GovOp) (d : Digest) (approvals : List GovApproval) (gov' : LaneGovState) :
    let lRevoked : LaneWithPolicy := { l with basePoint := bp', policy := policy' }
    lRevoked.govStep op d approvals gov' ↔ l.govStep op d approvals gov' := by
  exact Iff.rfl

end SoftlandWaist.Waist1
