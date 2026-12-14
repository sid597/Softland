/-
  SoftlandWaist.Waist2.Watches (W2.6)
  -----------------------------------
  Constructive Waist-2 model for reactive `"watch this state"` multi-agent collaboration
  under Waist-1 `WakeToken`s, wakeup taint, and human non-taint:
  1. Watch subscription data model + concrete 15-node tagged-tree AST reaction handler
     (`watchReactionAst`) verified by `verifyAst` and executed on Waist-1's `evalTop`.
  2. Budget-conserving child fan-out helper (`splitBudgetChildren`) enforcing
     `sumBudgets children ≤ parent.budget - 1`, unregistered watcher -> `budget = 0`,
     and transitive wakeup taint propagation across arbitrary multi-agent watch chains.
  3. Proved theorems:
     - `multi_agent_pipeline_s4_quiescence`: ANY multi-agent watch pipeline (even cyclic!)
       composes under Waist-1's Wakeup Dispatcher with guaranteed `automatedActs ≤ B` per
       external trigger (plus concrete 3-agent pipeline composition witness!).
     - `watch_single_fire_replay_blocked`: single-fire consumption prevents duplicate wakes.
     - `taint_propagates_across_pipeline` & `pipeline_zero_private_to_public_leak_without_release`:
       wakeup taint propagates transitively from an initial private-part wake through arbitrary
       multi-agent hops, strictly blocking any private-to-public write without an authorized
       Waist-1 `ReleaseGrant`.
     - `human_actor_never_tainted_and_stateless_clean_wake`: humans are never tainted and
       stateless reactions woken later by public events start clean.
-/

import SoftlandWaist.Waist1.Types
import SoftlandWaist.Waist1.Eval
import SoftlandWaist.Waist1.ReadSlice
import SoftlandWaist.Waist1.Budgets

namespace SoftlandWaist.Waist2

open SoftlandWaist.Waist1

/-! ## §1. Reactive Watch Subscriptions & Concrete 15-Node AST Reaction Handler -/

/-- A Waist-2 `"watch this state"` subscription stored as mutable data on a lane. -/
structure WatchSubscription where
  watchId       : String
  sourceLane    : LaneId
  sourcePart    : PartId
  watcher       : PrincipalId
  targetLane    : LaneId
  targetPart    : PartId
  handlerDigest : Digest
  handlerAst    : Expr
  budgetShare   : Nat
deriving Repr

/-- Concrete 15-node tagged-tree AST reaction handler:
    `(fn [ev]
       (if (int.lt 0 (map.get ev :priority))
         {:action :dispatch
          :item-id (map.get ev :item-id)
          :next-priority (int.sub (map.get ev :priority) 1)}
         {:action :noop}))` -/
def watchReactionAst : Expr :=
  .fnE 1
    (.ifE (.primE ⟨"int.lt"⟩ [.lit (.int 0), .primE ⟨"map.get"⟩ [.var 0, .lit (.kw ":priority")]])
      (.mapE
        [ (.lit (.kw ":action"),        .lit (.kw ":dispatch"))
        , (.lit (.kw ":item-id"),       .primE ⟨"map.get"⟩ [.var 0, .lit (.kw ":item-id")])
        , (.lit (.kw ":next-priority"), .primE ⟨"int.sub"⟩
            [.primE ⟨"map.get"⟩ [.var 0, .lit (.kw ":priority")], .lit (.int 1)]) ])
      (.mapE [ (.lit (.kw ":action"), .lit (.kw ":noop")) ]))

theorem watchReactionAst_verifies :
    verifyAst corePrimitives .tool 16 0 none false watchReactionAst = true := by
  decide

private theorem lookup_intLt_w26  : corePrimitives.lookup ⟨"int.lt"⟩  = some primIntLt  := rfl
private theorem lookup_intSub_w26 : corePrimitives.lookup ⟨"int.sub"⟩ = some primIntSub := rfl
private theorem lookup_mapGet_w26 : corePrimitives.lookup ⟨"map.get"⟩ = some primMapGet := rfl

private theorem sz_prio_kw : ":priority".utf8ByteSize      = 9  := rfl
private theorem sz_item_kw : ":item-id".utf8ByteSize       = 8  := rfl
private theorem sz_act_kw  : ":action".utf8ByteSize        = 7  := rfl
private theorem sz_disp_kw : ":dispatch".utf8ByteSize      = 9  := rfl
private theorem sz_npri_kw : ":next-priority".utf8ByteSize = 14 := rfl
private theorem sz_noop_kw : ":noop".utf8ByteSize          = 5  := rfl
private theorem sz_ask1    : "ask-1".utf8ByteSize          = 5  := rfl

/-- End-to-end execution witness of `watchReactionAst` on Waist-1's `evalTop` for both
    an active watch event (`:priority 3 -> :dispatch` with `:next-priority 2`) and a
    quiescent watch event (`:priority 0 -> :noop`). -/
theorem watchReactionAst_exec_active_and_quiescent (ctx : PrimContext) :
    let evActive := Val.map [(.kw ":item-id", .str "ask-1"), (.kw ":priority", .int 3)]
    let evIdle   := Val.map [(.kw ":item-id", .str "ask-1"), (.kw ":priority", .int 0)]
    let expectedActive := Val.map (Val.canonicalMap
      [ (.kw ":action", .kw ":dispatch")
      , (.kw ":item-id", .str "ask-1")
      , (.kw ":next-priority", .int 2) ])
    let expectedIdle := Val.map (Val.canonicalMap [(.kw ":action", .kw ":noop")])
    (evalTop corePrimitives .tool ctx 128 1024 [] (.callE watchReactionAst [.lit evActive])).outcome =
      .ok (.data expectedActive) ∧
    (evalTop corePrimitives .tool ctx 128 1024 [] (.callE watchReactionAst [.lit evIdle])).outcome =
      .ok (.data expectedIdle) := by
  have hne : Val.kw ":priority" ≠ Val.kw ":item-id" := by decide
  have hszAct : 91 + (1 + Val.byteSizePairs (Val.canonicalMap
      [ (.kw ":action", .kw ":dispatch")
      , (.kw ":item-id", .str "ask-1")
      , (.kw ":next-priority", .int 2) ])) ≤ 962 := by decide
  have hszIdle : 14 + (1 + Val.byteSizePairs (Val.canonicalMap
      [ (.kw ":action", .kw ":noop") ])) ≤ 962 := by decide
  refine ⟨?_, ?_⟩ <;>
    simp [watchReactionAst, evalTop, evalExpr, evalList, evalPairs,
          lookup_intLt_w26, lookup_intSub_w26, lookup_mapGet_w26,
          primIntLt, primIntSub, primMapGet, modeAllows, extractDataVals, chargeBytes,
          RVal.isTruthy, Val.lookupMap, Val.byteSize, Val.byteSizePairs,
          sz_prio_kw, sz_item_kw, sz_act_kw, sz_disp_kw, sz_npri_kw, sz_noop_kw, sz_ask1,
          hne, hszAct, hszIdle]

/-! ## §2. Conserved Budget Fan-Out & Multi-Agent Pipeline Composition -/

/-- Constructive budget allocator for a reaction turn waking a list of downstream subscribers
    `subs` from a parent `WakeToken` with `parent.budget ≥ 1`:
    - Starts with `remaining := parent.budget - 1`.
    - Each authorized subscriber receives `min sub.budgetShare remaining`, subtracting from `remaining`.
    - Any unregistered subscriber receives `budget := 0` (terminal sink!).
    - Every emitted child token inherits BOTH `(sub.sourceLane, sub.sourcePart)` AND all of `parent.taint`. -/
def allocateChildTokens
    (authorizedWatcher : LaneId → PrincipalId → Bool)
    (parent : WakeToken) (childSeal : OperatorSeal) (idx : Nat) :
    Nat → List WatchSubscription → List WakeToken
  | _, [] => []
  | rem, sub :: rest =>
      let isAuth := authorizedWatcher sub.sourceLane sub.watcher
      let alloc  := if isAuth then min sub.budgetShare rem else 0
      let tok : WakeToken :=
        { tokenId       := parent.tokenId ++ ":" ++ toString idx
        , triggerId     := parent.triggerId
        , sourceLane    := sub.sourceLane
        , sourcePart    := sub.sourcePart
        , targetWatcher := sub.watcher
        , budget        := alloc
        , hopDepth      := parent.hopDepth + 1
        , taint         := (sub.sourceLane, sub.sourcePart) :: parent.taint
        , opSeal        := childSeal }
      tok :: allocateChildTokens authorizedWatcher parent childSeal (idx + 1) (rem - alloc) rest

/-- **Conservation Lemma for `allocateChildTokens`:**
    For ANY subscription list (even maliciously requesting huge `budgetShare`s or cyclic graphs!),
    `sumBudgets (allocateChildTokens ... rem subs) ≤ rem`, EVERY unregistered watcher gets `budget = 0`,
    and EVERY emitted child preserves wakeup taint transitively! -/
theorem allocateChildTokens_conserves_budget_and_taint
    (authorizedWatcher : LaneId → PrincipalId → Bool)
    (parent : WakeToken) (childSeal : OperatorSeal) :
    ∀ (idx rem : Nat) (subs : List WatchSubscription),
      let children := allocateChildTokens authorizedWatcher parent childSeal idx rem subs
      sumBudgets children ≤ rem ∧
      (∀ c ∈ children, authorizedWatcher c.sourceLane c.targetWatcher = false → c.budget = 0) ∧
      (∀ c ∈ children, (c.sourceLane, c.sourcePart) ∈ c.taint ∧ ∀ src ∈ parent.taint, src ∈ c.taint) := by
  intro idx rem subs
  induction subs generalizing idx rem with
  | nil =>
      refine ⟨Nat.zero_le _, fun _ hc => by simp [allocateChildTokens] at hc,
              fun _ hc => by simp [allocateChildTokens] at hc⟩
  | cons sub rest ih =>
      simp only [allocateChildTokens]
      let alloc := if authorizedWatcher sub.sourceLane sub.watcher then min sub.budgetShare rem else 0
      have halloc_le : alloc ≤ rem := by
        dsimp only [alloc]
        split <;> omega
      have hrec := ih (idx + 1) (rem - alloc)
      refine ⟨?_, ?_, ?_⟩
      · simp only [sumBudgets]
        have hsum : sumBudgets (allocateChildTokens authorizedWatcher parent childSeal (idx + 1) (rem - alloc) rest) ≤ rem - alloc :=
          hrec.1
        dsimp only [alloc] at halloc_le hsum ⊢
        omega
      · intro c hc hunreg
        simp only [List.mem_cons] at hc
        rcases hc with rfl | htl
        · dsimp only at hunreg ⊢
          simp [hunreg]
        · exact hrec.2.1 c htl hunreg
      · intro c hc
        simp only [List.mem_cons] at hc
        rcases hc with rfl | htl
        · exact ⟨List.mem_cons_self .., fun src hs => List.mem_cons_of_mem _ hs⟩
        · exact hrec.2.2 c htl

/-! ## §3. Multi-Agent Pipeline S4 Quiescence & Transitive Wakeup-Taint Soundness -/

/-- Pipeline step combining a Waist-1 `DispatcherStep` with the Waist-1 write-taint check
    (`reactionWritePermitted`) whenever a woken watcher writes to `(dstLane, dstPart)`. -/
inductive PipelineStep [SigVerifier PubKey Digest Sig]
    (dispatcherKey : PubKey) (st : StoreState) (grants : List ReleaseGrant) :
    CascadeState → CascadeState → Prop where
  | reactiveEmit {s1 s2 : CascadeState} {pre post children : List WakeToken} {t : WakeToken}
      {codeDigest : Digest} {dstLane : LaneId} {dstPart : PartId}
      (hsplit : s1.pending = pre ++ [t] ++ post)
      (hwrite : reactionWritePermitted st grants { actor := t.targetWatcher, taint := t.taint }
                  codeDigest dstLane dstPart)
      (hdisp : DispatcherStep dispatcherKey s1 s2)
      (hs2 : s2 = { s1 with
        consumedIds := t.tokenId :: s1.consumedIds
        pending := pre ++ post ++ children
        automatedActs := s1.automatedActs + 1
        rateTokensAvailable := s1.rateTokensAvailable - 1 }) :
      PipelineStep dispatcherKey st grants s1 s2
  | rateTick {s1 s2 : CascadeState} (refill : Nat)
      (hdisp : DispatcherStep dispatcherKey s1 s2)
      (hs2 : s2 = { s1 with rateTokensAvailable := s1.rateTokensAvailable + refill }) :
      PipelineStep dispatcherKey st grants s1 s2

/-- Multi-step multi-agent reactive pipeline trace. -/
inductive PipelineTrace [SigVerifier PubKey Digest Sig]
    (dispatcherKey : PubKey) (st : StoreState) (grants : List ReleaseGrant) :
    CascadeState → CascadeState → Prop where
  | refl (s : CascadeState) : PipelineTrace dispatcherKey st grants s s
  | step {s1 s2 s3 : CascadeState}
      (h : PipelineStep dispatcherKey st grants s1 s2)
      (hrest : PipelineTrace dispatcherKey st grants s2 s3) :
      PipelineTrace dispatcherKey st grants s1 s3

/-- Every `PipelineTrace` embeds cleanly into Waist-1's `DispatcherStar`. -/
theorem pipelineTrace_to_dispatcherStar [SigVerifier PubKey Digest Sig]
    (dispatcherKey : PubKey) (st : StoreState) (grants : List ReleaseGrant)
    {s0 sf : CascadeState}
    (htr : PipelineTrace dispatcherKey st grants s0 sf) :
    DispatcherStar dispatcherKey s0 sf := by
  induction htr with
  | refl s => exact DispatcherStar.refl s
  | step hstep _ ih =>
      cases hstep with
      | reactiveEmit _ _ hdisp _ => exact DispatcherStar.step hdisp ih
      | rateTick _ hdisp _ => exact DispatcherStar.step hdisp ih

/-- **W2.6 Theorem 1 (Multi-Agent Pipeline S4 Quiescence):**
    ANY multi-agent `"watch this state"` pipeline (including cyclic multi-agent topologies and
    standing `:base` agents across arbitrarily many rolling rate-window refills!) seeded with
    external-trigger budget `B` executes **at most `B` automated acts** (`sf.automatedActs ≤ B`). -/
theorem multi_agent_pipeline_s4_quiescence [SigVerifier PubKey Digest Sig]
    (dispatcherKey : PubKey) (st : StoreState) (grants : List ReleaseGrant)
    (B : Nat) {s0 sf : CascadeState}
    (hinit0 : s0.automatedActs = 0)
    (hinitB : sumBudgets s0.pending ≤ B)
    (htrace : PipelineTrace dispatcherKey st grants s0 sf) :
    sf.automatedActs ≤ B ∧ cascadePotential sf ≤ B :=
  s4_quiescence_bound_star dispatcherKey B hinit0 hinitB
    (pipelineTrace_to_dispatcherStar dispatcherKey st grants htrace)

/-- **W2.6 Theorem 2 (Single-Fire Replay Protection in Watch Pipelines):**
    Replaying an already-consumed waking token id cannot increment `automatedActs`. -/
theorem watch_single_fire_replay_blocked [SigVerifier PubKey Digest Sig]
    (dispatcherKey : PubKey) (s s' : CascadeState) (t : WakeToken)
    (honly : s.pending = [t]) (hconsumed : t.tokenId ∈ s.consumedIds)
    (hstep : DispatcherStep dispatcherKey s s') :
    s'.automatedActs = s.automatedActs :=
  single_fire_replay_impossible dispatcherKey s s' t honly hconsumed hstep

/-- **W2.6 Theorem 3 (Transitive Wakeup Taint Preservation Across Multi-Agent Pipelines):**
    If EVERY initially pending token in `s0` is tainted by private source `(lPriv, pPriv)`,
    then across ANY reachable `DispatcherStar` trace (of arbitrary multi-agent hop depth!),
    EVERY pending token in `sf` STILL carries `(lPriv, pPriv) ∈ tok.taint`! -/
theorem taint_propagates_across_pipeline [SigVerifier PubKey Digest Sig]
    (dispatcherKey : PubKey) (privSrc : LaneId × PartId)
    {s0 sf : CascadeState}
    (hinit : ∀ tok ∈ s0.pending, privSrc ∈ tok.taint)
    (hstar : DispatcherStar dispatcherKey s0 sf) :
    ∀ tok ∈ sf.pending, privSrc ∈ tok.taint := by
  induction hstar with
  | refl _ => exact hinit
  | step hstep _ ih =>
      apply ih
      cases hstep with
      | @fireToken pre post children t hsplit _ _ _ _ _ _ _ htaintProp =>
          intro tok htok
          simp only [List.mem_append] at htok
          rcases htok with (hpre | hpost) | hchild
          · exact hinit tok (by rw [hsplit]; simp [hpre])
          · exact hinit tok (by rw [hsplit]; simp [hpost])
          · have ht_taint : privSrc ∈ t.taint := hinit t (by rw [hsplit]; simp)
            exact (htaintProp tok hchild).2 privSrc ht_taint
      | rollingRateWindowTick _ =>
          exact hinit

/-- **W2.6 Theorem 4 (Zero Private-to-Public Leak Across Multi-Agent Pipelines Without Authorized Release):**
    Suppose a multi-agent cascade starts from a private-part wake `(lPriv, pPriv)` (where
    `pubViewer` can see `(lPub, pPub)` but CANNOT see `(lPriv, pPriv)`). Then at EVERY reachable
    downstream stage `sf`, for EVERY pending automated agent token `tok ∈ sf.pending`
    (`tok.targetWatcher.kind = .agent`), writing to `(lPub, pPub)` WITHOUT an explicit
    authorized `ReleaseGrant` is **strictly forbidden**! -/
theorem pipeline_zero_private_to_public_leak_without_release [SigVerifier PubKey Digest Sig]
    (dispatcherKey : PubKey) (st : StoreState) (grants : List ReleaseGrant)
    (lPriv lPub : LaneId) (pPriv pPub : PartId) (pubViewer : PrincipalId)
    {s0 sf : CascadeState}
    (hinit : ∀ tok ∈ s0.pending, (lPriv, pPriv) ∈ tok.taint)
    (hpubSee : (st.rights pubViewer lPub pPub).canSee = true)
    (hprivHidden : (st.rights pubViewer lPriv pPriv).canSee = false)
    (hstar : DispatcherStar dispatcherKey s0 sf)
    (tok : WakeToken) (htok : tok ∈ sf.pending)
    (hagent : tok.targetWatcher.kind = .agent)
    (codeDigest : Digest)
    (hnoRelease : ∀ g ∈ grants, ¬ releaseAuthorized st g codeDigest tok.taint (.part lPub pPub)) :
    ¬ reactionWritePermitted st grants { actor := tok.targetWatcher, taint := tok.taint }
        codeDigest lPub pPub := by
  have htainted : (lPriv, pPriv) ∈ tok.taint :=
    taint_propagates_across_pipeline dispatcherKey (lPriv, pPriv) hinit hstar tok htok
  exact automated_wakeup_taint_blocks_private_to_public_leak
    st grants { actor := tok.targetWatcher, taint := tok.taint }
    codeDigest lPriv lPub pPriv pPub pubViewer hagent htainted hpubSee hprivHidden hnoRelease

/-- **W2.6 Theorem 5 (Human Non-Taint & Stateless Public Clean Reset):**
    1. A human actor in a watch workflow is NEVER tainted regardless of `taint`.
    2. A stateless agent woken later on a public part `(lPub, pPub)` starts clean and can
       write back to `(lPub, pPub)` with zero `ReleaseGrant`s. -/
theorem watch_human_nontaint_and_stateless_clean
    (st : StoreState) (grants : List ReleaseGrant)
    (human agent : PrincipalId) (codeDigest : Digest)
    (lPub : LaneId) (pPub : PartId) (anyTaint : List (LaneId × PartId))
    (hhum : human.kind = .human)
    (hwh : (st.rights human lPub pPub).canWrite = true)
    (hwa : (st.rights agent lPub pPub).canWrite = true) :
    reactionWritePermitted st grants { actor := human, taint := anyTaint } codeDigest lPub pPub ∧
    reactionWritePermitted st [] { actor := agent, taint := [(lPub, pPub)] } codeDigest lPub pPub :=
  ⟨human_never_tainted st grants { actor := human, taint := anyTaint } codeDigest lPub pPub hhum hwh,
   stateless_reaction_starts_clean_on_public_wake st agent codeDigest lPub pPub hwa⟩

/-- **W2.6 Theorem 6 (Concrete 3-Agent Pipeline Composition Witness):**
    Demonstrates a real non-vacuous `DispatcherStar` execution of a 3-agent reactive pipeline
    (`Agent1` woken with `B = 6`, splitting `[3, 2]` to `Agent2` and `Agent3` via `allocateChildTokens`),
    proving `sumBudgets children = 5 ≤ 6 - 1`, `automatedActs = 1 ≤ 6`, AND transitive taint
    preservation on both `Agent2` and `Agent3`! -/
theorem three_agent_pipeline_composition_witness [SigVerifier PubKey Digest Sig]
    (dispatcherKey : PubKey) (opSeal : OperatorSeal)
    (lPriv lMid lOut : LaneId) (agent1 agent2 agent3 : PrincipalId)
    (hsealKey : opSeal.opPubKey = dispatcherKey)
    (hsealVer : SigVerifier.verify dispatcherKey opSeal.payloadDigest opSeal.sig = true) :
    let auth : LaneId → PrincipalId → Bool := fun _ _ => true
    let rootTok : WakeToken :=
      { tokenId := "w-root", triggerId := "trig-1"
      , sourceLane := lPriv, sourcePart := PartId.priv
      , targetWatcher := agent1, budget := 6, hopDepth := 0
      , taint := [(lPriv, PartId.priv)], opSeal := opSeal }
    let sub2 : WatchSubscription :=
      { watchId := "sub-2", sourceLane := lMid, sourcePart := PartId.inbox
      , watcher := agent2, targetLane := lOut, targetPart := PartId.exportPart
      , handlerDigest := ⟨"d-h2"⟩, handlerAst := watchReactionAst, budgetShare := 3 }
    let sub3 : WatchSubscription :=
      { watchId := "sub-3", sourceLane := lMid, sourcePart := PartId.inbox
      , watcher := agent3, targetLane := lOut, targetPart := PartId.exportPart
      , handlerDigest := ⟨"d-h3"⟩, handlerAst := watchReactionAst, budgetShare := 2 }
    let children := allocateChildTokens auth rootTok opSeal 0 5 [sub2, sub3]
    let s0 : CascadeState :=
      { triggerId := "trig-1", consumedIds := [], pending := [rootTok]
      , automatedActs := 0, authorizedWatcher := auth, rateTokensAvailable := 10 }
    let s1 : CascadeState :=
      { triggerId := "trig-1", consumedIds := ["w-root"], pending := children
      , automatedActs := 1, authorizedWatcher := auth, rateTokensAvailable := 9 }
    DispatcherStar dispatcherKey s0 s1 ∧
    sumBudgets children = 5 ∧
    s1.automatedActs ≤ 6 ∧
    (∀ tok ∈ s1.pending, (lPriv, PartId.priv) ∈ tok.taint) := by
  intro auth rootTok sub2 sub3 children s0 s1
  have hAlloc := allocateChildTokens_conserves_budget_and_taint auth rootTok opSeal 0 5 [sub2, sub3]
  have hStep : DispatcherStep dispatcherKey s0 s1 := by
    have h := DispatcherStep.fireToken (dispatcherKey := dispatcherKey)
      (s := s0) (pre := []) (post := []) (children := children) (t := rootTok)
      rfl hsealKey hsealVer (by simp [s0]) (by simp [rootTok]) (by simp [s0])
      hAlloc.1 hAlloc.2.1 hAlloc.2.2
    simpa [s0, s1, rootTok] using h
  have hStar : DispatcherStar dispatcherKey s0 s1 :=
    DispatcherStar.step hStep (DispatcherStar.refl s1)
  have hSum5 : sumBudgets children = 5 := by
    simp [children, allocateChildTokens, sumBudgets, auth, sub2, sub3]
  have hTaint : ∀ tok ∈ s1.pending, (lPriv, PartId.priv) ∈ tok.taint :=
    taint_propagates_across_pipeline dispatcherKey (lPriv, PartId.priv)
      (by intro tok htok; simp [s0, rootTok] at htok; subst htok; simp) hStar
  exact ⟨hStar, hSum5, by simp [s1], hTaint⟩

end SoftlandWaist.Waist2
