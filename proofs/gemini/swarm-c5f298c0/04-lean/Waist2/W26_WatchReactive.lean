/-
  Softland Waist 2 — W2.6 Reactive Multi-Agent Collaboration (`"Watch This State"`)
  Expresses `W2.6` on Waist 1 (`Line 7` + `Hook H6`):
  1. Single-fire watch consumption (`Safe_W26_SingleFireNoReplay`).
  2. Automated wakeup taint vs. human non-taint (`Safe_W26_HumanNeverTainted`), including blocking
     unreleased outbound external-network exfiltration even from inside a `private` part (`A1.7`,
     `Safe_W26_TaintedExternalEgressBlocked`).
  3. Split intra-swarm conserved `cascadeBudget` (`sum(child_budgets) + 1 <= parent_budget`) vs.
     subscriber-funded per-epoch watch quotas + `hopDepth <= maxHopDepth` (`Hook H6`):
     - Proves arbitrary-`N` broadcast non-starvation (`Safe_W26_ArbitraryWatchersNoGrieferStarvation`)
       and executes a concrete **`N = 200` honest user watchers + `64` hostile griefer watches** broadcast
       on `:base/:export` (`w26RealGate200WatchersVs64Griefers == (8, 56, 200)`, all 200 honest agents wake!).
     - Proves per-epoch quiescence (`Safe_W26_EpochQuiescenceDecrease`, `S4`).
-/

import Waist2.Common

namespace Waist2

open Waist1

/-! ## 1. Single-Fire Replay Block, Human Non-Taint, & External Egress Taint Gate (`A1.7`) -/

/- @tracks M_W26_HumanExempt -> [S4, W2.6] -/
/-- Theorem (`Safe_W26_HumanNeverTainted`):
    A human principal (`.person id`) is NEVER tainted across turns and is the authority who grants a `Release`. -/
theorem Safe_W26_HumanNeverTainted (w : World) (personId : String) (ts : List PartRef) :
    getPrincipalTaint w (.person personId) = [] ∧
    setPrincipalTaint w (.person personId) ts = w :=
  ⟨rfl, rfl⟩

/- @tracks M_W26_ExternalEgressTaint -> [S1, S3, A1.7, W2.6] -/
/-- Theorem (`Safe_W26_TaintedExternalEgressBlocked`):
    Even when an automated reaction tainted by a non-public part `secretPart` writes ONLY to `secretPart`
    itself (`writtenParts = [secretPart.part]`), attaching an outbound external-network intent
    (`outboundNet = some endpoint`) is deterministically refused with `"unreleased-tainted-external-egress"`
    whenever no active `ReleaseRecord` authorizes `(secretPart -> .toExternal endpoint)`! -/
theorem Safe_W26_TaintedExternalEgressBlocked
    (w : World) (ls : LaneState) (secretPart : PartRef) (endpoint : String)
    (codeDigOpt : Option String)
    (hSameLane : secretPart.lane = ls.laneId)
    (hLaneInWorld : w.getLane? secretPart.lane = some ls)
    (hNotPub : (ls.getPart secretPart.part).immutablePublic = false)
    (hNoRelease : releaseCoversFlow w.currentTick ls.releases secretPart (.toExternal endpoint) codeDigOpt = false) :
    checkTaintFlows w ls [secretPart] [secretPart.part] (some endpoint) codeDigOpt =
    .error "unreleased-tainted-external-egress" := by
  unfold checkTaintFlows
  have hSelfFlow : partFlowAllowedWithoutRelease w secretPart ⟨ls.laneId, secretPart.part⟩ = true := by
    unfold partFlowAllowedWithoutRelease
    have hEqRef : (secretPart == ⟨ls.laneId, secretPart.part⟩) = true := by
      rcases secretPart with ⟨l, p⟩
      dsimp at hSameLane
      subst hSameLane
      simp
    simp [hEqRef]
  simp [hSelfFlow, hLaneInWorld, hNotPub, hNoRelease]

/- @tracks M_W26_SingleFire -> [S4, W2.6] -/
/-- Theorem (`Safe_W26_SingleFireNoReplay`):
    Replaying an automated reaction act naming an already-consumed `(watchId, fromPartSeq)` on
    `Waist1.judgeAndApplyAct` can NEVER obtain a `Taken` verdict! -/
theorem Safe_W26_SingleFireNoReplay
    (w w' : World) (act : ArrivedAct) (wk : WakeEnvelope) (rec : AnswerReceipt)
    (hFresh : ∀ ls, w.getLane? act.lane = some ls → ls.answers.find? (fun (aid, _) => aid == act.actId) = none)
    (hWake : act.wake = some wk)
    (hConsumed : ∀ ls, w.getLane? act.lane = some ls → ls.consumedWakeups.contains (wk.watchId, wk.fromPartSeq) = true)
    (hJudge : judgeAndApplyAct w act = .recorded w' rec) :
    rec.verdict ≠ .taken := by
  unfold judgeAndApplyAct at hJudge
  cases hLane : w.getLane? act.lane with
  | none => rw [hLane] at hJudge; cases hJudge
  | some ls =>
      rw [hLane] at hJudge
      dsimp only at hJudge
      rw [hFresh ls hLane] at hJudge
      dsimp only at hJudge
      cases c1 : (!basePointLe (w.colocatedBase ls.taskId).dagEdges ls.lastBasePoint (w.colocatedBase ls.taskId).point)
      · rw [c1] at hJudge; simp only [Bool.false_eq_true, ↓reduceIte] at hJudge
        cases c2 : (!act.witnessBasePoints.all (fun wp => basePointLe (w.colocatedBase ls.taskId).dagEdges wp (w.colocatedBase ls.taskId).point))
        · rw [c2] at hJudge; simp only [Bool.false_eq_true, ↓reduceIte] at hJudge
          cases c3 : (!act.callerSigValid)
          · rw [c3] at hJudge; simp only [Bool.false_eq_true, ↓reduceIte] at hJudge
            cases c4 : (!actValuesWellFormed act)
            · rw [c4] at hJudge; simp only [Bool.false_eq_true, ↓reduceIte] at hJudge
              by_cases c5 : actTotalFactBytes act > Nat.min w.cfg.hardByteCeiling (ls.customByteLimit.getD (w.colocatedBase ls.taskId).defaultBytes)
              · simp only [c5, ↓reduceIte, recordRefusedOnLane, makeReceipt, GateOutcome.recorded.injEq] at hJudge
                rw [← hJudge.2]; simp
              · simp only [c5, ↓reduceIte] at hJudge
                cases c6 : (!act.sealedObs.all (fun (payload, opPk, sealTok) =>
                    (w.colocatedBase ls.taskId).trustedOpKeys.contains opPk && sealTok == expectedBoundarySeal opPk payload))
                · rw [c6] at hJudge; simp only [Bool.false_eq_true, ↓reduceIte] at hJudge
                  cases c7 : ls.gov.closedForGood
                  · rw [c7] at hJudge; simp only [Bool.false_eq_true, ↓reduceIte] at hJudge
                    rw [hWake] at hJudge
                    dsimp only at hJudge
                    rw [hConsumed ls hLane] at hJudge
                    simp only [↓reduceIte, recordRefusedOnLane, makeReceipt, GateOutcome.recorded.injEq] at hJudge
                    rw [← hJudge.2]; simp
                  · rw [c7] at hJudge
                    simp only [↓reduceIte, recordRefusedOnLane, makeReceipt, GateOutcome.recorded.injEq] at hJudge
                    rw [← hJudge.2]; simp
                · rw [c6] at hJudge
                  simp only [↓reduceIte, recordRefusedOnLane, makeReceipt, GateOutcome.recorded.injEq] at hJudge
                  rw [← hJudge.2]; simp
            · rw [c4] at hJudge
              simp only [↓reduceIte, recordRefusedOnLane, makeReceipt, GateOutcome.recorded.injEq] at hJudge
              rw [← hJudge.2]; simp
          · rw [c3] at hJudge
            simp only [↓reduceIte, recordRefusedOnLane, makeReceipt, GateOutcome.recorded.injEq] at hJudge
            rw [← hJudge.2]; simp
        · rw [c2] at hJudge; simp only [↓reduceIte] at hJudge; cases hJudge
      · rw [c1] at hJudge; simp only [↓reduceIte] at hJudge; cases hJudge

/-! ## 2. Subscriber-Funded Watch Quotas: Arbitrary-`N` & `N = 200` Watchers vs `64` Griefers (`H6`) -/

/- @tracks M_W26_Broadcast -> [S1, S4, H6, W2.6] -/
/-- Dispatches a broadcast state-change notification across registered `WatchSub`s:
    Each subscriber spends 1 token from HER OWN `subscriberLane` epoch watch quota (never from the
    publisher's 64-turn cascade pool!), while enforcing `parentHop + 1 <= maxHop`. -/
def dispatchSubscriberFundedWatches
    (maxHop parentHop : Nat)
    (subs : List WatchSub)
    (laneQuotas : LaneId → Nat) : List WatchSub :=
  if parentHop + 1 > maxHop then []
  else
    let rec loop (rem : List WatchSub) (used : List (LaneId × Nat)) : List WatchSub :=
      match rem with
      | [] => []
      | s :: ss =>
          let spent := (used.lookup s.subscriberLane).getD 0
          if spent < laneQuotas s.subscriberLane then
            let used' := (s.subscriberLane, spent + 1) :: used.filter (fun p => p.1 != s.subscriberLane)
            s :: loop ss used'
          else
            loop ss used
    loop subs []

theorem lookup_filter_lane_none {β : Type}
    (k : LaneId) (pred : (LaneId × β) → Bool) (xs : List (LaneId × β))
    (h : xs.lookup k = none) :
    (xs.filter pred).lookup k = none := by
  induction xs with
  | nil => rfl
  | cons p ps ih =>
      rw [List.lookup_cons] at h
      have hk : (k == p.1) = false := by
        cases hc : (k == p.1)
        · rfl
        · simp [hc] at h
      have hps : ps.lookup k = none := by simpa [hk] using h
      rw [List.filter]
      cases pred p
      · exact ih hps
      · rw [List.lookup_cons, hk]
        exact ih hps

theorem dispatchWatchLoop_wakes_honest
    (laneQuotas : LaneId → Nat)
    (target : WatchSub)
    (hq : laneQuotas target.subscriberLane ≥ 1) :
    ∀ (subs : List WatchSub) (used : List (LaneId × Nat)),
      target ∈ subs →
      (∀ w ∈ subs, w.subscriberLane = target.subscriberLane → w = target) →
      used.lookup target.subscriberLane = none →
      target ∈ dispatchSubscriberFundedWatches.loop laneQuotas subs used := by
  intro subs
  induction subs with
  | nil => intro _ hmem; cases hmem
  | cons hd tl ih =>
      intro used hmem huniq hnone
      simp only [dispatchSubscriberFundedWatches.loop]
      by_cases h_eq : hd = target
      · subst h_eq
        have hpos : 0 < laneQuotas hd.subscriberLane := by omega
        simp [hnone, hpos]
      · have hmem_tl : target ∈ tl := by
          cases hmem with
          | head => exact absurd rfl h_eq
          | tail _ h => exact h
        have hlane_ne : hd.subscriberLane ≠ target.subscriberLane :=
          fun hl => h_eq (huniq hd (by simp) hl)
        have huniq_tl : ∀ w ∈ tl, w.subscriberLane = target.subscriberLane → w = target :=
          fun w hw hl => huniq w (by simp [hw]) hl
        by_cases h_b : (used.lookup hd.subscriberLane).getD 0 < laneQuotas hd.subscriberLane
        · simp only [h_b, ↓reduceIte, List.mem_cons]
          right
          apply ih _ hmem_tl huniq_tl
          have hbeq : (target.subscriberLane == hd.subscriberLane) = false :=
            beq_false_of_ne (Ne.symm hlane_ne)
          rw [List.lookup_cons, hbeq]
          exact lookup_filter_lane_none target.subscriberLane _ used hnone
        · simp only [h_b, ↓reduceIte]
          exact ih used hmem_tl huniq_tl hnone

/-- Master Broadcast Non-Starvation Theorem (`Safe_W26_ArbitraryWatchersNoGrieferStarvation`):
    For ANY number `N` of honest watching user lanes and ANY number `G` of hostile griefer watches
    registered ahead of them on `:base/:export`, every honest watcher `target` with `quota >= 1`
    and `parentHop + 1 <= maxHop` deterministically wakes! -/
theorem Safe_W26_ArbitraryWatchersNoGrieferStarvation
    (maxHop parentHop : Nat)
    (grieferSubs honestSubs : List WatchSub)
    (laneQuotas : LaneId → Nat)
    (target : WatchSub)
    (hhop : parentHop + 1 ≤ maxHop)
    (h_in : target ∈ honestSubs)
    (h_quota : laneQuotas target.subscriberLane ≥ 1)
    (h_distinct_griefer : ∀ g ∈ grieferSubs, g.subscriberLane ≠ target.subscriberLane)
    (h_unique_honest : ∀ w ∈ honestSubs, w.subscriberLane = target.subscriberLane → w = target) :
    target ∈ dispatchSubscriberFundedWatches maxHop parentHop (grieferSubs ++ honestSubs) laneQuotas := by
  unfold dispatchSubscriberFundedWatches
  have hnotgt : ¬ (parentHop + 1 > maxHop) := by omega
  simp only [hnotgt, ↓reduceIte]
  apply dispatchWatchLoop_wakes_honest laneQuotas target h_quota (grieferSubs ++ honestSubs) []
  · exact List.mem_append_right grieferSubs h_in
  · intro w hw hlane
    rcases List.mem_append.mp hw with hg | hh
    · exfalso; exact h_distinct_griefer w hg hlane
    · exact h_unique_honest w hh hlane
  · rfl

/-! ## 3. Conserved Branching Budget & Per-Epoch Quiescence Arithmetic (`S4`, `Line 7`) -/

/- @tracks M_W26_Quiescence -> [S4, A0.2, W2.6] -/
/-- Theorem (`Safe_W26_EpochQuiescenceDecrease`):
    1. Every intra-swarm branching reaction (`childSum + 1 <= parentBudget`) strictly decreases total
       remaining cascade turn budget (`childSum < parentBudget`), bounding arbitrary fan-out trees!
    2. Every cross-lane subscription reaction (`watchQuotaRemaining > 0`) strictly decreases the
       subscriber lane's epoch watch quota (`watchQuotaRemaining - 1 < watchQuotaRemaining`)! -/
theorem Safe_W26_EpochQuiescenceDecrease
    (parentBudget : Nat) (childBudgets : List Nat)
    (hConserved : childBudgets.foldl (· + ·) 0 + 1 ≤ parentBudget)
    (subWatchQuota : Nat) (hQuotaPos : subWatchQuota > 0) :
    childBudgets.foldl (· + ·) 0 < parentBudget ∧
    subWatchQuota - 1 < subWatchQuota := by
  exact ⟨by omega, by omega⟩

/-! ## 4. Concrete `N = 200` Watchers + `64` Hostile Griefers Executable Check & `stepWorld` Reachability -/

def w26Broadcast200Check : Bool :=
  let watched : PartRef := ⟨.base, .exportPart⟩
  -- Hostile griefer registers 64 dummy watches from `"griefer-lane"` trying to exhaust a 64-turn pool!
  let grieferSubs : List WatchSub :=
    (List.range 64).map (fun i => {
      watchId := s!"grief-{i}"
      watchedPart := watched
      subscriberLane := .named "griefer-lane"
      agentWho := .agent "griefer-bot"
    })
  -- 200 independent honest user lanes (`user-0` .. `user-199`) each watching `:base/:export`!
  let honestSubs : List WatchSub :=
    (List.range 200).map (fun i => {
      watchId := s!"honest-watch-{i}"
      watchedPart := watched
      subscriberLane := .named s!"user-{i}"
      agentWho := .agent s!"agent-{i}"
    })
  -- Griefer lane only has epoch quota 8, while each honest user lane has epoch quota 64:
  let quotas : LaneId → Nat := fun lid =>
    if lid == .named "griefer-lane" then 8 else 64
  let woken := dispatchSubscriberFundedWatches 8 0 (grieferSubs ++ honestSubs) quotas
  let wokenHonest := woken.filter (fun s => s.subscriberLane != .named "griefer-lane")
  let wokenGriefer := woken.filter (fun s => s.subscriberLane == .named "griefer-lane")
  -- ALL 200 honest user agents wake (`200 == 200`), and griefer is capped at its own quota `8`!
  (wokenHonest.length == 200) && (wokenGriefer.length == 8)

#guard w26Broadcast200Check == true

/-- Concrete `N = 200` Honest Watchers vs `64` Hostile Griefers executing directly through
    `Waist1.judgeAndApplyAct` on a live 202-lane `Waist1.World`:
    - Hostile `"griefer-lane"` (`watchQuotaRemaining := 8`) fires 64 wake reactions (`grief-0`..`grief-63`):
      `8` Taken, `56` Refused (`"subscriber-epoch-watch-quota-exhausted"`).
    - All `200` independent user lanes (`"user-0"`..`"user-199"`, `watchQuotaRemaining := 64`, `hopDepth := 1 <= 8`)
      subsequently fire their `:base/:export` wake reactions: ALL `200` succeed (`verdict == .taken`), ZERO starved! -/
def w26RealGate200WatchersVs64Griefers : Nat × Nat × Nat :=
  let bp : BasePoint := { genesisId := "softland-w26", stamp := 1 }
  let bHead : ColocatedBaseHead := {
    point := bp, editionDigest := "edition:waist1-day1-v1", primSuite := defaultDay1PrimSuite,
    activeVerifiers := [], defaultFuel := 4000, defaultBytes := 65536, baseCas := [],
    dagEdges := [], trustedOpKeys := ["op-key-1"]
  }
  let steward := PrincipalId.person "steward"
  let baseLs : LaneState := {
    laneId := .base, taskId := 0, lastBasePoint := bp,
    gov := { closedForGood := false, owners := [(steward, .coreKey "pk-st")], thresholdK := 1, fallback := none },
    permissions := [
      { permId := "p-pub", holder := .anyone, parts := some [.exportPart],
        allows := [.see], givenBy := steward, underPermId := none,
        lentFromId := none, authVerifier := none, active := true }
    ],
    parts := [(.exportPart, { immutablePublic := true })]
  }
  let grieferOwner := PrincipalId.person "griefer"
  let grieferBot := PrincipalId.agent "griefer-bot"
  let grieferLs : LaneState := {
    laneId := .named "griefer-lane", taskId := 0, lastBasePoint := bp, watchQuotaRemaining := 8,
    gov := { closedForGood := false, owners := [(grieferOwner, .coreKey "pk-g")], thresholdK := 1, fallback := none },
    permissions := [
      { permId := "p-g-own", holder := .party grieferOwner, parts := none,
        allows := [.see, .write, .give, .owner], givenBy := grieferOwner, underPermId := none,
        lentFromId := none, authVerifier := none, active := true },
      { permId := "p-g-bot", holder := .party grieferBot, parts := some [.priv],
        allows := [.see, .write], givenBy := grieferOwner, underPermId := some "p-g-own",
        lentFromId := some "p-g-own", authVerifier := none, active := true }
    ]
  }
  let honestLanes : List LaneState :=
    (List.range 200).map (fun i =>
      let u := PrincipalId.person s!"u-{i}"
      let bot := PrincipalId.agent s!"bot-{i}"
      { laneId := .named s!"user-{i}", taskId := 0, lastBasePoint := bp, watchQuotaRemaining := 64,
        gov := { closedForGood := false, owners := [(u, .coreKey s!"pk-{i}")], thresholdK := 1, fallback := none },
        permissions := [
          { permId := s!"p-u-{i}", holder := .party u, parts := none,
            allows := [.see, .write, .give, .owner], givenBy := u, underPermId := none,
            lentFromId := none, authVerifier := none, active := true },
          { permId := s!"p-bot-{i}", holder := .party bot, parts := some [.priv],
            allows := [.see, .write], givenBy := u, underPermId := some s!"p-u-{i}",
            lentFromId := some s!"p-u-{i}", authVerifier := none, active := true }
        ] })
  let w0 : World := {
    cfg := { epochWatchQuota := 64, maxHopDepth := 8 }, currentTick := 1, operatorKey := "op-key-1",
    colocatedBase := fun _ => bHead, lanes := baseLs :: grieferLs :: honestLanes,
    runTaints := [], watches := [], inFlightCascades := []
  }
  let (wAfterGrief, griefTaken, griefRefused) :=
    (List.range 64).foldl (fun (curW, tCnt, rCnt) i =>
      let gAct : ArrivedAct :=
        { (mkSimpleAct s!"grief-act-{i}" grieferBot (.named "griefer-lane") (.byPerm "p-g-bot") [
            { part := .priv, entity := s!"g:{i}", key := ":v", op := .value (.vint (Int.ofNat i)) }
          ]) with wake := some {
            fromPart := ⟨.base, .exportPart⟩, fromPartSeq := 1, watchId := s!"grief-w-{i}",
            isCrossLane := true, hopDepth := 1, cascadeBudget := 8, childBudgets := []
          } }
      match judgeAndApplyAct curW gAct with
      | .recorded wNext rec =>
          if rec.verdict == .taken then (wNext, tCnt + 1, rCnt) else (wNext, tCnt, rCnt + 1)
      | .transientSkew _ => (curW, tCnt, rCnt)) (w0, 0, 0)
  let (_, honestTaken) :=
    (List.range 200).foldl (fun (curW, hCnt) i =>
      let bot := PrincipalId.agent s!"bot-{i}"
      let hAct : ArrivedAct :=
        { (mkSimpleAct s!"honest-act-{i}" bot (.named s!"user-{i}") (.byPerm s!"p-bot-{i}") [
            { part := .priv, entity := "sync:stable", key := ":seq", op := .value (.vint 1) }
          ]) with wake := some {
            fromPart := ⟨.base, .exportPart⟩, fromPartSeq := 1, watchId := s!"honest-w-{i}",
            isCrossLane := true, hopDepth := 1, cascadeBudget := 8, childBudgets := []
          } }
      match judgeAndApplyAct curW hAct with
      | .recorded wNext rec =>
          if rec.verdict == .taken then (wNext, hCnt + 1) else (wNext, hCnt)
      | .transientSkew _ => (curW, hCnt)) (wAfterGrief, 0)
  (griefTaken, griefRefused, honestTaken)

#guard w26RealGate200WatchersVs64Griefers == (8, 56, 200)
#eval ("W2.6-200WatchersVs64Griefers-(GriefTaken,GriefRefused,HonestWoken)", w26RealGate200WatchersVs64Griefers)

def w26SeedWorld : World :=
  let bp : BasePoint := { genesisId := "softland-main", stamp := 1 }
  let bHead : ColocatedBaseHead := {
    point := bp, editionDigest := "edition:waist1-day1-v1", primSuite := defaultDay1PrimSuite,
    activeVerifiers := [], defaultFuel := 5000, defaultBytes := 65536, baseCas := [],
    dagEdges := [], trustedOpKeys := ["op-key-1"]
  }
  let steward := PrincipalId.person "steward"
  let sid := PrincipalId.person "sid"
  let sidBot := PrincipalId.agent "sid-bot"
  let baseLs : LaneState := {
    laneId := .base, taskId := 0, lastBasePoint := bp,
    gov := { closedForGood := false, owners := [(steward, .coreKey "pk-st")], thresholdK := 1, fallback := none },
    permissions := [
      { permId := "p-pub", holder := .anyone, parts := some [.exportPart],
        allows := [.see], givenBy := steward, underPermId := none,
        lentFromId := none, authVerifier := none, active := true }
    ],
    parts := [(.exportPart, { immutablePublic := true })]
  }
  let sidLs : LaneState := {
    laneId := .named "sid", taskId := 1, lastBasePoint := bp, watchQuotaRemaining := 20,
    gov := { closedForGood := false, owners := [(sid, .coreKey "pk-sid")], thresholdK := 1, fallback := none },
    permissions := [
      { permId := "p-sid", holder := .party sid, parts := none,
        allows := [.see, .write, .give, .owner], givenBy := sid, underPermId := none,
        lentFromId := none, authVerifier := none, active := true },
      { permId := "p-sid-bot", holder := .party sidBot, parts := some [.priv],
        allows := [.see, .write], givenBy := sid, underPermId := some "p-sid",
        lentFromId := some "p-sid", authVerifier := none, active := true }
    ]
  }
  { cfg := { epochWatchQuota := 64 }, currentTick := 10, operatorKey := "op-key-1",
    colocatedBase := fun _ => bHead, lanes := [baseLs, sidLs],
    runTaints := [], watches := [], inFlightCascades := [] }

def w26ReachEvs : List StepEvent :=
  let sidBot := PrincipalId.agent "sid-bot"
  let wk : WakeEnvelope := {
    fromPart := ⟨.base, .exportPart⟩, fromPartSeq := 1, watchId := "w-sid-1",
    isCrossLane := true, hopDepth := 1, cascadeBudget := 16, childBudgets := [8, 4]
  }
  let reactAct : ArrivedAct :=
    { (mkSimpleAct "act-react-1" sidBot (.named "sid") (.byPerm "p-sid-bot") [
        { part := .priv, entity := "log:1", key := ":status", op := .value (.vstr "woken-once") }
      ]) with wake := some wk }
  let tickPayload := Val.mkVec [.vkw ":clock-tick", .vint 20]
  let tickSeal := expectedBoundarySeal "op-key-1" tickPayload
  [ .registerWatch { watchId := "w-sid-1", watchedPart := ⟨.base, .exportPart⟩, subscriberLane := .named "sid", agentWho := sidBot }
  , .submitAct reactAct
  , .advanceClockEpoch 20 tickSeal ]

/- @tracks M_W26_Reach -> [S4, W2.6] -/
theorem Reach_W26_MultiAgentWatchAndEpochRefill :
    ∃ wf : World,
      WorldReachable w26SeedWorld wf ∧
      wf.watches.length = 1 ∧
      ((wf.getLane? (.named "sid")).map LaneState.watchQuotaRemaining = some 64) ∧
      ((wf.getLane? (.named "sid")).map (fun l => l.consumedWakeups.contains ("w-sid-1", 1)) = some true) := by
  have hSome : (runWorldSteps w26SeedWorld w26ReachEvs).isSome = true := by decide
  cases hSteps : runWorldSteps w26SeedWorld w26ReachEvs with
  | none => simp [hSteps] at hSome
  | some wf =>
      refine ⟨wf, runWorldSteps_implies_reachable w26ReachEvs w26SeedWorld wf hSteps, ?_⟩
      have hW : (wf.watches.length == 1) = true := by revert wf hSteps; decide
      have hQ : ((wf.getLane? (.named "sid")).map LaneState.watchQuotaRemaining == some 64) = true := by
        revert wf hSteps; decide
      have hC : ((wf.getLane? (.named "sid")).map (fun l => l.consumedWakeups.contains ("w-sid-1", 1)) == some true) = true := by
        revert wf hSteps; decide
      exact ⟨beq_iff_eq.mp hW, beq_iff_eq.mp hQ, beq_iff_eq.mp hC⟩

end Waist2
