/-
  SoftlandWaist.Waist2.AsksAndTriage (W2.5)
  -----------------------------------------
  Constructive Waist-2 model for bidirectional K-hop asks & constructive/falsifiable
  3-bucket triage:
  1. K-hop ask forwarding across read-only boundaries into target `:inbox` (`:write`
     without `:see`) with `visited`-lane loop cuts, per-sender inbox quotas, and
     complete stripping of intermediate private-lane state.
  2. Single-use attenuated reply `#softland/voucher` (spent locally on origin line,
     obeying Waist-1 A5).
  3. 3-Bucket Triage:
     - Bucket 1: concrete recipe resolvable within receiver's `:see` clearance
     - Bucket 2: buildable bundle digest or capability voucher + optional watch slot
     - Bucket 3: structured `"needs code"` claim naming a missing Waist-1 primitive
       and executable `(testInput, expectedOutput)` check
     Plus a concrete 15-node AST triage classifier (`triageClassifyAst`) verified &
     executed via Waist-1's `evalTop`.
  4. Honest Bucket-3 Falsification by pure Waist-2 15-node AST bundle (including a
     concrete falsification witness showing `(fn [x] (int.add x x))` refutes a bogus
     `"int.double"` needs-code claim on `corePrimitives`!) and Edition-Announcement
     auto-wake when Waist 1 deploys a genuinely new primitive.
-/

import SoftlandWaist.Waist1.Types
import SoftlandWaist.Waist1.Eval
import SoftlandWaist.Waist1.Governance
import SoftlandWaist.Waist1.ReadSlice
import SoftlandWaist.Waist1.Budgets

namespace SoftlandWaist.Waist2

open SoftlandWaist.Waist1

/-! ## §1. K-Hop Ask Forwarding, Visited-Lane Loop Cut, & Zero Intermediate Leakage -/

/-- Ask message forwarded up the K-deep `builds-on` dependency tree into an upstream `:inbox`. -/
structure AskEnvelope where
  askId           : String
  originLane      : LaneId
  originReplyPart : PartId
  requester       : PrincipalId
  question        : Val
  replyVoucher    : VoucherRef
  visitedHops     : List LaneId
deriving DecidableEq, Repr, BEq, Inhabited

/-- Well-formedness of an attached single-use reply `#softland/voucher`:
    targets ONLY the requester's reply slot with write-without-see (`RightSet.inbox`)
    and `singleUse = true`. -/
def ValidReplyVoucher (ask : AskEnvelope) : Prop :=
  ask.replyVoucher.targetLane = ask.originLane ∧
  ask.replyVoucher.targetPart = ask.originReplyPart ∧
  ask.replyVoucher.maxRights = RightSet.inbox ∧
  ask.replyVoucher.singleUse = true

/-- One lane node participating in K-hop ask routing.
    `privateState` represents hidden private data on intermediate lanes that MUST NEVER
    leak into forwarded asks unless an explicit `Release` is authorized. -/
structure AskHopNode where
  laneId         : LaneId
  privateState   : Val
  handlesLocally : Bool
  upstreamLane   : Option LaneId
  senderCounts   : PrincipalId → Nat
  quotaLimit     : Nat

/-- Multi-lane ask routing network. -/
structure AskNetwork where
  nodes : LaneId → Option AskHopNode

/-- Deterministic outcome of K-hop ask forwarding. -/
inductive ForwardResult where
  | deliveredToInbox (targetLane : LaneId) (deliveredAsk : AskEnvelope) (hopTrace : List LaneId)
  | cycleCut         (offendingLane : LaneId) (hopTrace : List LaneId)
  | quotaExceeded    (targetLane : LaneId)
  | noUpstream       (lastLane : LaneId)
  | fuelExhausted    (hopTrace : List LaneId)
deriving DecidableEq, Repr, BEq, Inhabited

/-- Total, deterministic K-hop ask forwarder with `visited` loop cut and per-sender inbox quota.
    Structurally NEVER reads `node.privateState` on any intermediate lane! Zero `partial`. -/
def forwardAsk (net : AskNetwork) (fuel : Nat) (visited : List LaneId)
    (curLane : LaneId) (ask : AskEnvelope) : ForwardResult :=
  match fuel with
  | 0 => .fuelExhausted visited.reverse
  | f' + 1 =>
      if listHas curLane visited then
        .cycleCut curLane (visited.reverse ++ [curLane])
      else
        match net.nodes curLane with
        | none => .noUpstream curLane
        | some node =>
            let nextVisited := curLane :: visited
            if node.handlesLocally then
              if node.senderCounts ask.requester < node.quotaLimit then
                .deliveredToInbox curLane
                  { ask with visitedHops := nextVisited.reverse }
                  nextVisited.reverse
              else
                .quotaExceeded curLane
            else
              match node.upstreamLane with
              | none    => .noUpstream curLane
              | some up => forwardAsk net f' nextVisited up ask

/-- **W2.5 Theorem 1a (Loop Termination & Immediate Cycle Cut):**
    Whenever forwarding encounters a lane already in `visited` with nonzero fuel,
    it immediately cuts the loop and returns `.cycleCut` naming the offending lane & trace. -/
theorem forwardAsk_cuts_visited_cycle (net : AskNetwork) (fuel : Nat)
    (visited : List LaneId) (curLane : LaneId) (ask : AskEnvelope)
    (hmem : curLane ∈ visited) :
    forwardAsk net (fuel + 1) visited curLane ask =
    .cycleCut curLane (visited.reverse ++ [curLane]) := by
  have hhas : listHas curLane visited = true := (listHas_iff curLane visited).2 hmem
  simp [forwardAsk, hhas]

/-- **W2.5 Theorem 1b (2-Hop Mutual Forwarding Cycle Cut `A -> B -> A`):** -/
theorem forwardAsk_detects_mutual_cycle (net : AskNetwork) (lA lB : LaneId)
    (nA nB : AskHopNode) (ask : AskEnvelope)
    (hne : lA ≠ lB)
    (hA : net.nodes lA = some nA) (hB : net.nodes lB = some nB)
    (hFwdA : nA.handlesLocally = false) (hUpA : nA.upstreamLane = some lB)
    (hFwdB : nB.handlesLocally = false) (hUpB : nB.upstreamLane = some lA) :
    forwardAsk net 3 [] lA ask = .cycleCut lA [lA, lB, lA] := by
  have hne' : lB ≠ lA := fun h => hne h.symm
  simp [forwardAsk, listHas, hA, hB, hFwdA, hUpA, hFwdB, hUpB, hne, hne']

/-- **W2.5 Theorem 1c (Finite-Network Loop Termination — Never Fuel-Starved on Any Cyclic Graph):**
    On ANY finite network `allLanes : List LaneId` closed under `upstreamLane`, starting with
    `fuel ≥ allLanes.length + 1` from `visited = []`, `forwardAsk` NEVER hits `.fuelExhausted` —
    every cycle is cut cleanly by `visited` with an explicit `.cycleCut` witness! -/
def AskNetworkClosed (allLanes : List LaneId) (net : AskNetwork) : Prop :=
  ∀ l node up, net.nodes l = some node → node.upstreamLane = some up → up ∈ allLanes

def unvisitedLanes (allLanes visited : List LaneId) : Nat :=
  (allLanes.filter (fun x => !listHas x visited)).length

private theorem unvisitedLanes_cons_le (allLanes visited : List LaneId) (l : LaneId) :
    unvisitedLanes allLanes (l :: visited) ≤ unvisitedLanes allLanes visited := by
  induction allLanes with
  | nil => exact Nat.le_refl 0
  | cons hd tl ih =>
      unfold unvisitedLanes at ih ⊢
      simp only [List.filter_cons]
      cases h1 : listHas hd (l :: visited) with
      | true =>
          cases listHas hd visited <;> simp <;> omega
      | false =>
          have h2 : listHas hd visited = false := by
            simp only [listHas, Bool.or_eq_false_iff] at h1
            exact h1.2
          simp [h2]
          omega

private theorem unvisitedLanes_cons_lt (allLanes visited : List LaneId) (l : LaneId)
    (hmem : l ∈ allLanes) (hnotvis : listHas l visited = false) :
    unvisitedLanes allLanes (l :: visited) < unvisitedLanes allLanes visited := by
  induction allLanes with
  | nil => cases hmem
  | cons hd tl ih =>
      unfold unvisitedLanes at ih ⊢
      simp only [List.filter_cons]
      by_cases hEq : hd = l
      · subst hEq
        have hle := unvisitedLanes_cons_le tl visited hd
        unfold unvisitedLanes at hle
        have h1 : listHas hd (hd :: visited) = true := by simp [listHas]
        simp only [h1, hnotvis, Bool.not_true, Bool.not_false, Bool.false_eq_true, ↓reduceIte,
                   List.length_cons]
        omega
      · have hmem_tl : l ∈ tl := by
          rcases List.mem_cons.1 hmem with rfl | htl
          · exact False.elim (hEq rfl)
          · exact htl
        have hlt := ih hmem_tl
        have hne : l ≠ hd := fun h => hEq h.symm
        have hsame : listHas hd (l :: visited) = listHas hd visited := by
          simp [listHas, hne]
        rw [hsame]
        cases listHas hd visited <;> simp <;> omega

theorem forwardAsk_never_fuelExhausted_on_finite_network
    (allLanes : List LaneId) (net : AskNetwork) (hclosed : AskNetworkClosed allLanes net) :
    ∀ (fuel : Nat) (visited : List LaneId) (curLane : LaneId) (ask : AskEnvelope),
      curLane ∈ allLanes →
      fuel ≥ unvisitedLanes allLanes visited + 1 →
      ∀ tr, forwardAsk net fuel visited curLane ask ≠ .fuelExhausted tr := by
  intro fuel
  induction fuel with
  | zero => intro _ _ _ _ hge; omega
  | succ f' ih =>
      intro visited curLane ask hmem hge tr
      simp only [forwardAsk]
      cases hvis : listHas curLane visited with
      | true => simp
      | false =>
          have hlt := unvisitedLanes_cons_lt allLanes visited curLane hmem hvis
          simp only [Bool.false_eq_true, ↓reduceIte]
          cases hn : net.nodes curLane with
          | none => simp
          | some node =>
              dsimp only
              cases node.handlesLocally with
              | true =>
                  simp only [↓reduceIte]
                  split <;> simp
              | false =>
                  simp only [Bool.false_eq_true, ↓reduceIte]
                  cases hup : node.upstreamLane with
                  | none => simp
                  | some up =>
                      exact ih (curLane :: visited) up ask (hclosed curLane node up hn hup) (by omega) tr

theorem forwardAsk_terminates_cleanly_on_arbitrary_cyclic_network
    (allLanes : List LaneId) (net : AskNetwork) (hclosed : AskNetworkClosed allLanes net)
    (curLane : LaneId) (ask : AskEnvelope) (hmem : curLane ∈ allLanes) :
    ∀ tr, forwardAsk net (allLanes.length + 1) [] curLane ask ≠ .fuelExhausted tr := by
  have hunvis : unvisitedLanes allLanes [] = allLanes.length := by
    unfold unvisitedLanes
    have hfilt : allLanes.filter (fun x => !listHas x []) = allLanes := by
      induction allLanes with
      | nil => rfl
      | cons hd tl ih => simp [listHas]
    rw [hfilt]
  exact forwardAsk_never_fuelExhausted_on_finite_network allLanes net hclosed
    (allLanes.length + 1) [] curLane ask hmem (by rw [hunvis]; exact Nat.le_refl _)

/-- Two `AskNetwork`s agree on routing metadata & quotas while potentially differing
    ARBITRARILY on EVERY intermediate lane's `privateState`. -/
def AskNetwork.sameRoutingDiffSecrets (n1 n2 : AskNetwork) : Prop :=
  ∀ l,
    match n1.nodes l, n2.nodes l with
    | none, none => True
    | some a, some b =>
        a.laneId = b.laneId ∧
        a.handlesLocally = b.handlesLocally ∧
        a.upstreamLane = b.upstreamLane ∧
        a.senderCounts = b.senderCounts ∧
        a.quotaLimit = b.quotaLimit
    | _, _ => False

/-- **W2.5 Theorem 2 (Zero Intermediate Private-Lane Leakage):**
    Arbitrary mutations to `privateState` on EVERY intermediate lane along a K-hop
    forwarding path leave `forwardAsk` (and the delivered `AskEnvelope`) bit-for-bit identical! -/
theorem forwardAsk_zero_intermediate_private_leak
    (n1 n2 : AskNetwork) (hsame : AskNetwork.sameRoutingDiffSecrets n1 n2) :
    ∀ (fuel : Nat) (visited : List LaneId) (curLane : LaneId) (ask : AskEnvelope),
      forwardAsk n1 fuel visited curLane ask = forwardAsk n2 fuel visited curLane ask
  | 0, _, _, _ => rfl
  | f' + 1, visited, curLane, ask => by
      simp only [forwardAsk]
      split
      · rfl
      · have hnode := hsame curLane
        cases h1 : n1.nodes curLane with
        | none =>
            rw [h1] at hnode
            cases h2 : n2.nodes curLane with
            | none => rfl
            | some _ => rw [h2] at hnode; exact False.elim hnode
        | some a =>
            rw [h1] at hnode
            cases h2 : n2.nodes curLane with
            | none => rw [h2] at hnode; exact False.elim hnode
            | some b =>
                rw [h2] at hnode
                rcases hnode with ⟨_, hHand, hUp, hCnt, hLim⟩
                dsimp only
                rw [hHand, hUp, hCnt, hLim]
                cases b.handlesLocally with
                | true => rfl
                | false =>
                    cases b.upstreamLane with
                    | none => rfl
                    | some up =>
                        exact forwardAsk_zero_intermediate_private_leak n1 n2 hsame f' (curLane :: visited) up ask

/-- **W2.5 Theorem 3 (Write-Without-See `:inbox` Delivery Reveals Zero Hidden Inbox Counts):**
    Submitting a forwarded ask to `(targetLane, PartId.inbox)` where the requester holds
    `:write` without `:see` (`RightSet.inbox`) returns `visiblePartSeq = none`, completely
    invariant to prior secret asks written by other senders (via Waist-1 `ReadSlice`). -/
theorem ask_inbox_delivery_zero_count_leak
    (st : StoreState) (requester : PrincipalId) (targetLane : LaneId)
    (otherAskAct myAskAct : OrdinaryAct) (ruleDigest : Digest)
    (hmy : myAskAct.lane = targetLane ∧ myAskAct.part = PartId.inbox ∧ myAskAct.sender = requester)
    (hinbox : st.rights requester targetLane PartId.inbox = RightSet.inbox) :
    let ansWithoutOther := (appendJudgedAct st myAskAct .taken ruleDigest).2
    let stAfterOther    := (appendJudgedAct st otherAskAct .taken ruleDigest).1
    let ansWithOther    := (appendJudgedAct stAfterOther myAskAct .taken ruleDigest).2
    ansWithoutOther = ansWithOther ∧ ansWithOther.visiblePartSeq = none := by
  have hnoSee : (st.rights requester targetLane PartId.inbox).canSee = false := by
    rw [hinbox]; rfl
  exact inbox_secret_write_does_not_leak_in_sender_answer
    st requester targetLane otherAskAct myAskAct ruleDigest hmy hnoSee

/-! ## §2. Single-Use Reply `#softland/voucher` Redemption & A5 Safety -/

/-- Local reply-slot state on the requester's own line tracking spent single-use vouchers. -/
structure ReplySlotState where
  laneId        : LaneId
  replyPart     : PartId
  activeGrants  : GrantTable
  spentVouchers : List String
  replies       : List Val

/-- Redeem a single-use reply `#softland/voucher` strictly locally on `slot.laneId`'s line. -/
def redeemReplyVoucher (slot : ReplySlotState) (caller : PrincipalId)
    (v : VoucherRef) (replyPayload : Val) : Option ReplySlotState :=
  if v.targetLane == slot.laneId &&
     v.targetPart == slot.replyPart &&
     v.singleUse &&
     v.maxRights.canWrite &&
     !listHas v.grantId slot.spentVouchers &&
     (match v.boundTo with | none => true | some b => b == caller) &&
     (match slot.activeGrants.lookup v.grantId with
      | some rec => rec.active
      | none     => false) then
    some { slot with
      spentVouchers := v.grantId :: slot.spentVouchers
      replies       := replyPayload :: slot.replies }
  else
    none

/-- **W2.5 Theorem 4 (Reply Voucher Single-Use & Non-Tautological A5 Non-Escalation):**
    1. Once a single-use reply voucher `v` is redeemed on the origin line, any replay of `v`
       is unconditionally rejected.
    2. Under a well-formed acyclic `DelegationWF` table on `slot.activeGrants`, if `v` is lent
       from any strict ancestor grant `anc` (`IsStrictAncestor slot.activeGrants anc v.grantId`),
       NO `GrantRevokeStep` by `v.grantId` can EVER revoke `anc` (Waist-1 `A5`)! -/
theorem reply_voucher_single_use_and_a5
    (slot slot' : ReplySlotState) (caller1 caller2 : PrincipalId)
    (v : VoucherRef) (r1 r2 : Val)
    (hredeem : redeemReplyVoucher slot caller1 v r1 = some slot') :
    redeemReplyVoucher slot' caller2 v r2 = none ∧
    (DelegationWF slot.activeGrants → ∀ (anc : String) (t' : GrantTable),
      IsStrictAncestor slot.activeGrants anc v.grantId →
      ¬ GrantRevokeStep slot.activeGrants v.grantId anc t') := by
  constructor
  · unfold redeemReplyVoucher at hredeem
    by_cases hcond : (v.targetLane == slot.laneId &&
        v.targetPart == slot.replyPart &&
        v.singleUse &&
        v.maxRights.canWrite &&
        !listHas v.grantId slot.spentVouchers &&
        (match v.boundTo with | none => true | some b => b == caller1) &&
        (match slot.activeGrants.lookup v.grantId with
         | some rec => rec.active
         | none     => false)) = true
    · simp only [hcond, ↓reduceIte] at hredeem
      injection hredeem with hst
      subst hst
      have hsp : listHas v.grantId (v.grantId :: slot.spentVouchers) = true := by
        simp [listHas]
      simp [redeemReplyVoucher, hsp]
    · simp only [hcond] at hredeem
      cases hredeem
  · intro hwf anc t' hanc
    exact a5_lent_grant_cannot_end_strict_ancestor slot.activeGrants hwf hanc t'

/-! ## §3. 3-Bucket Triage & Concrete 15-Node AST Triage Classifier -/

/-- Structured Bucket-3 `"needs code"` claim naming a missing Waist-1 primitive AND an
    executable `(testInput, expectedOutput)` falsification test. -/
structure Bucket3Claim where
  askId          : String
  missingPrim    : PrimId
  testInput      : Val
  expectedOutput : Val
  maxFuel        : Nat
  maxBytes       : Nat
deriving DecidableEq, Repr, BEq, Inhabited

/-- 3-Bucket Triage reply taxonomy (Sid's notebook pages `(2)` & `(3)`). -/
inductive TriageBucket where
  | bucket1Recipe    (toolId : String) (toolDigest : Digest) (srcLane : LaneId) (srcPart : PartId)
  | bucket2Buildable (bundleOrVoucher : Digest ⊕ VoucherRef) (watchSlot : Option String)
  | bucket3NeedsCode (claim : Bucket3Claim)
deriving DecidableEq, Repr, BEq

/-- Concrete Waist-2 15-node AST classifier routing an ask triage descriptor map
    `{:has-recipe bool, :buildable bool}` into `:bucket-1 | :bucket-2 | :bucket-3`:
    `(fn [desc]
       (if (map.get desc :has-recipe)
         :bucket-1
         (if (map.get desc :buildable)
           :bucket-2
           :bucket-3)))` -/
def triageClassifyAst : Expr :=
  .fnE 1
    (.ifE (.primE ⟨"map.get"⟩ [.var 0, .lit (.kw ":has-recipe")])
      (.lit (.kw ":bucket-1"))
      (.ifE (.primE ⟨"map.get"⟩ [.var 0, .lit (.kw ":buildable")])
        (.lit (.kw ":bucket-2"))
        (.lit (.kw ":bucket-3"))))

theorem triageClassifyAst_verifies :
    verifyAst corePrimitives .tool 16 0 none false triageClassifyAst = true := by
  decide

private theorem lookup_mapGet_w25 : corePrimitives.lookup ⟨"map.get"⟩ = some primMapGet := rfl
private theorem sz_hr_kw  : ":has-recipe".utf8ByteSize = 11 := rfl
private theorem sz_bl_kw  : ":buildable".utf8ByteSize  = 10 := rfl
private theorem sz_b1_kw  : ":bucket-1".utf8ByteSize   = 9  := rfl
private theorem sz_b2_kw  : ":bucket-2".utf8ByteSize   = 9  := rfl
private theorem sz_b3_kw  : ":bucket-3".utf8ByteSize   = 9  := rfl

/-- End-to-end execution witness proving `triageClassifyAst` classifies all 3 buckets
    cleanly on Waist-1's `evalTop`. -/
theorem triageClassifyAst_exec_all_3_buckets (ctx : PrimContext) :
    let d1 := Val.map [(.kw ":has-recipe", .bool true),  (.kw ":buildable", .bool false)]
    let d2 := Val.map [(.kw ":has-recipe", .bool false), (.kw ":buildable", .bool true)]
    let d3 := Val.map [(.kw ":has-recipe", .bool false), (.kw ":buildable", .bool false)]
    (evalTop corePrimitives .tool ctx 128 512 [] (.callE triageClassifyAst [.lit d1])).outcome =
      .ok (.data (.kw ":bucket-1")) ∧
    (evalTop corePrimitives .tool ctx 128 512 [] (.callE triageClassifyAst [.lit d2])).outcome =
      .ok (.data (.kw ":bucket-2")) ∧
    (evalTop corePrimitives .tool ctx 128 512 [] (.callE triageClassifyAst [.lit d3])).outcome =
      .ok (.data (.kw ":bucket-3")) := by
  have hne : Val.kw ":buildable" ≠ Val.kw ":has-recipe" := by decide
  refine ⟨?_, ?_, ?_⟩ <;>
    simp [triageClassifyAst, evalTop, evalExpr, evalList, lookup_mapGet_w25, primMapGet,
          modeAllows, extractDataVals, chargeBytes, RVal.isTruthy, Val.lookupMap,
          Val.byteSize, Val.byteSizePairs, sz_hr_kw, sz_bl_kw, sz_b1_kw, sz_b2_kw, sz_b3_kw, hne]

/-- Clearance condition ensuring Bucket-1 recipes resolve strictly within receiver's `:see` slice. -/
def bucket1ClearanceValid (st : StoreState) (receiver : PrincipalId) : TriageBucket → Prop
  | .bucket1Recipe _ _ srcL srcP => (st.rights receiver srcL srcP).canSee = true
  | _ => True

/-! ## §4. Honest Bucket-3 Falsification by Pure Waist-2 Bundle & Edition-Announcement Auto-Wake -/

/-- Lifecycle state of a Bucket-3 `"needs code"` claim. -/
inductive Bucket3State where
  | blockedNeedsCode (claim : Bucket3Claim)
  | falsifiedByWaist2 (claim : Bucket3Claim) (bundleDigest : Digest) (bundleAst : Expr)
  | wokenByEdition (claim : Bucket3Claim) (newEdition : Digest) (addedPrim : PrimId) (wake : WakeToken)
deriving Repr

/-- A pure Waist-2 15-node AST bundle `ast` constructively falsifies `claim` under deployed
    Waist-1 primitive table `table` iff:
    1. `ast` passes Waist-1's static verifier `verifyAst` using ONLY currently deployed primitives
       in `table` (zero Clojure deploy!), AND
    2. evaluating `(.callE ast [.lit claim.testInput])` via Waist-1's `evalTop` returns
       `.ok (.data claim.expectedOutput)` within `(claim.maxFuel, claim.maxBytes)`! -/
def ValidWaist2Falsifier (table : PrimTable) (ctx : PrimContext)
    (claim : Bucket3Claim) (ast : Expr) : Prop :=
  verifyAst table .tool 32 0 none false ast = true ∧
  (evalTop table .tool ctx claim.maxFuel claim.maxBytes []
    (.callE ast [.lit claim.testInput])).outcome = .ok (.data claim.expectedOutput)

/-- Exact honesty predicate: a Bucket-3 claim stands un-falsified iff its named primitive is
    genuinely absent from Waist 1's deployed `table` AND no pure Waist-2 15-node AST bundle
    satisfies the claim's executable check! -/
def Bucket3StandsUnfalsified (table : PrimTable) (ctx : PrimContext)
    (claim : Bucket3Claim) : Prop :=
  table.lookup claim.missingPrim = none ∧
  ∀ ast : Expr, ¬ ValidWaist2Falsifier table ctx claim ast

/-- Apply a verified pure Waist-2 falsifier to a blocked Bucket-3 claim. -/
def applyWaist2Falsifier (claim : Bucket3Claim) (bundleDigest : Digest) (ast : Expr) :
    Bucket3State :=
  .falsifiedByWaist2 claim bundleDigest ast

/-- **W2.5 Theorem 5a (Honest Bucket-3 Falsification Soundness):**
    Submitting ANY valid pure Waist-2 15-node AST bundle `ast` satisfying `ValidWaist2Falsifier`
    proves `¬ Bucket3StandsUnfalsified table ctx claim` (refuting the `"needs code"` claim
    without touching Clojure!). -/
theorem bucket3_falsification_refutes_needs_code
    (table : PrimTable) (ctx : PrimContext) (claim : Bucket3Claim) (ast : Expr)
    (hfals : ValidWaist2Falsifier table ctx claim ast) :
    ¬ Bucket3StandsUnfalsified table ctx claim := by
  intro ⟨_, hno⟩
  exact hno ast hfals

private theorem lookup_intAdd_w25 : corePrimitives.lookup ⟨"int.add"⟩ = some primIntAdd := rfl

/-- **W2.5 Theorem 5b (Concrete End-to-End Bucket-3 Falsification Witness on `corePrimitives`):**
    Suppose a claim asserts that doubling an integer (`21 -> 42`) needs a new Waist-1 Clojure
    primitive `"int.double"`. Even though `"int.double"` is absent from `corePrimitives`,
    a watching builder submits the pure Waist-2 15-node AST bundle `(fn [x] (int.add x x))` —
    which verifies under `verifyAst corePrimitives .tool` and evaluates `21 -> 42` on `evalTop`,
    constructively falsifying the Bucket-3 claim! -/
theorem concrete_bucket3_falsified_by_pure_waist2_bundle (ctx : PrimContext) :
    let claim : Bucket3Claim :=
      { askId := "ask-double-1"
      , missingPrim := ⟨"int.double"⟩
      , testInput := .int 21
      , expectedOutput := .int 42
      , maxFuel := 64
      , maxBytes := 256 }
    let doubleAst : Expr := .fnE 1 (.primE ⟨"int.add"⟩ [.var 0, .var 0])
    corePrimitives.lookup claim.missingPrim = none ∧
    ValidWaist2Falsifier corePrimitives ctx claim doubleAst ∧
    ¬ Bucket3StandsUnfalsified corePrimitives ctx claim := by
  intro claim doubleAst
  have hMissing : corePrimitives.lookup claim.missingPrim = none := by decide
  have hVer : verifyAst corePrimitives .tool 32 0 none false doubleAst = true := by decide
  have hEval : (evalTop corePrimitives .tool ctx claim.maxFuel claim.maxBytes []
      (.callE doubleAst [.lit claim.testInput])).outcome = .ok (.data claim.expectedOutput) := by
    simp [claim, doubleAst, evalTop, evalExpr, evalList, lookup_intAdd_w25, primIntAdd,
          modeAllows, extractDataVals, chargeBytes, Val.byteSize]
  have hfals : ValidWaist2Falsifier corePrimitives ctx claim doubleAst := ⟨hVer, hEval⟩
  exact ⟨hMissing, hfals, bucket3_falsification_refutes_needs_code corePrimitives ctx claim doubleAst hfals⟩

/-- Edition-Announcement emitted when Waist 1 deploys a new edition adding a genuine new primitive. -/
structure EditionAnnouncement where
  newEdition : Digest
  addedSpec  : PrimSpec
  wakeToken  : WakeToken

/-- Extend a Waist-1 `PrimTable` with the newly deployed edition's primitive. -/
def deployEdition (oldTable : PrimTable) (ann : EditionAnnouncement) : PrimTable :=
  { specs := ann.addedSpec :: oldTable.specs }

/-- Auto-wake handler invoked on blocked Bucket-3 claims when an `EditionAnnouncement` arrives
    (requiring a nonzero conserved Waist-1 `WakeToken` budget). -/
def applyEditionAnnouncement (ann : EditionAnnouncement) : Bucket3State → Bucket3State
  | .blockedNeedsCode claim =>
      if claim.missingPrim == ann.addedSpec.id && decide (ann.wakeToken.budget ≥ 1) then
        .wokenByEdition claim ann.newEdition ann.addedSpec.id ann.wakeToken
      else
        .blockedNeedsCode claim
  | other => other

/-- **W2.5 Theorem 6 (Edition-Announcement Auto-Wake Semantics):**
    When Waist 1 deploys a new edition adding `claim.missingPrim` and emits an
    `EditionAnnouncement` with a conserved `WakeToken` (`budget ≥ 1`):
    1. Every blocked Bucket-3 claim watching `claim.missingPrim` automatically transitions to
       `.wokenByEdition claim ann.newEdition ann.addedSpec.id ann.wakeToken`.
    2. Any blocked claim watching a DIFFERENT primitive remains untouched (`.blockedNeedsCode`).
    3. Under `deployEdition oldTable ann`, `claim.missingPrim` is now present in the primitive
       table, so `Bucket3StandsUnfalsified` no longer holds! -/
theorem edition_announcement_auto_wake_semantics
    (oldTable : PrimTable) (ctx : PrimContext)
    (ann : EditionAnnouncement) (claim otherClaim : Bucket3Claim)
    (hmatch : claim.missingPrim = ann.addedSpec.id)
    (hother : otherClaim.missingPrim ≠ ann.addedSpec.id)
    (hbud : ann.wakeToken.budget ≥ 1) :
    let newTable := deployEdition oldTable ann
    applyEditionAnnouncement ann (.blockedNeedsCode claim) =
      .wokenByEdition claim ann.newEdition ann.addedSpec.id ann.wakeToken ∧
    applyEditionAnnouncement ann (.blockedNeedsCode otherClaim) =
      .blockedNeedsCode otherClaim ∧
    newTable.lookup claim.missingPrim = some ann.addedSpec ∧
    ¬ Bucket3StandsUnfalsified newTable ctx claim := by
  intro newTable
  have hbeqSelf : ∀ p : PrimId, (p == p) = true := by
    intro p; cases p with | mk n => change (n == n) = true; simp
  have hbeqNe : ∀ {p1 p2 : PrimId}, p1 ≠ p2 → (p1 == p2) = false := by
    intro p1 p2 hne
    cases p1 with | mk n1 =>
    cases p2 with | mk n2 =>
    have hn : n1 ≠ n2 := fun h => hne (by rw [h])
    change (n1 == n2) = false
    exact beq_false_of_ne hn
  have hbeq1 : (claim.missingPrim == ann.addedSpec.id) = true := by
    rw [hmatch]; exact hbeqSelf _
  have hbeq2 : (otherClaim.missingPrim == ann.addedSpec.id) = false :=
    hbeqNe hother
  have hlu : newTable.lookup claim.missingPrim = some ann.addedSpec := by
    unfold newTable deployEdition PrimTable.lookup
    simp [List.find?, hmatch, hbeqSelf]
  refine ⟨?_, ?_, hlu, ?_⟩
  · simp [applyEditionAnnouncement, hbeq1, hbud]
  · simp [applyEditionAnnouncement, hbeq2]
  · intro ⟨hnone, _⟩
    rw [hlu] at hnone
    cases hnone

end SoftlandWaist.Waist2
