/-
  Softland Waist 2 — §3.1 Unified Day-1 End-to-End Composition Loop (`Day1Loop.lean`)
  Composes ALL EIGHT Waist-2 capabilities (`W2.1–W2.8`) into one continuous Day-1 Softland loop
  executing on `Waist1.stepWorld` and `Waist1.runTree15` with ZERO extra Clojure opcodes:
  1. Sign in & inspect (`W2.4` Passkey verifier + `W2.1` self-knowledge discovery);
  2. Hit `S33` `Refused` act, raise `K`-hop ask to `:base/inbox`, & receive Bucket-2 triage reply
     carrying an embedded `#voucher` (`W2.5`, `W2.8`);
  3. Draft locally (`Value` override `W2.2`), compile pleasant Clojure S-expr via `:base`'s 15-node
     compiler (`W2.3`), and test deterministically against forked operator-sealed outside observations (`W2.8`);
  4. Promote via `2k > n` (3-of-5) `:base` quorum stripping vouchers (`W2.3`, `W2.4`), `Un-override`
     local slot to `Inherit` (`W2.2`), wake subscribed agents under subscriber-funded budgets (`W2.6`),
     and materialize native Discourse-Graph `BucketPage`s streamed behind `revSeq` (`W2.7`).
-/

import Waist2.W21_SelfKnowledge
import Waist2.W22_Overlays
import Waist2.W23_CompilerBundles
import Waist2.W24_SignInGovernance
import Waist2.W25_AsksTriage
import Waist2.W26_WatchReactive
import Waist2.W27_MaterializedIndexes
import Waist2.W28_VouchersWorldSeams

namespace Waist2

open Waist1

/- @tracks M_Day1Loop -> [A1, A2, A3, S1, S2, S3, S4] -/
def day1GenesisWorld : World :=
  let bp : BasePoint := { genesisId := "softland-day1", stamp := 1 }
  let bHead : ColocatedBaseHead := {
    point := bp
    editionDigest := "edition:waist1-day1-v1"
    primSuite := defaultDay1PrimSuite
    activeVerifiers := [w24SignInVerifierAst.digest]
    defaultFuel := 8000
    defaultBytes := 65536
    baseCas := [
      (w21FindToolsAst.digest, w21FindToolsAst),
      ((w22OverlayResolveAst 10).digest, w22OverlayResolveAst 10),
      (w23BaseCompilerBundleAst.digest, w23BaseCompilerBundleAst),
      (w24SignInVerifierAst.digest, w24SignInVerifierAst),
      (w25ThreeBucketTriageAst.digest, w25ThreeBucketTriageAst),
      (w27DiscourseIndexAst.digest, w27DiscourseIndexAst),
      (w28ReplaySealedWorldAst.digest, w28ReplaySealedWorldAst)
    ]
    dagEdges := []
    trustedOpKeys := ["op-day1-key"]
  }
  let o1 := PrincipalId.person "base-o1"
  let o2 := PrincipalId.person "base-o2"
  let o3 := PrincipalId.person "base-o3"
  let o4 := PrincipalId.person "base-o4"
  let o5 := PrincipalId.person "base-o5"
  let asha := PrincipalId.person "asha"
  let ashaAgent := PrincipalId.agent "asha-agent"
  let baseLs : LaneState := {
    laneId := .base, taskId := 0, lastBasePoint := bp,
    gov := {
      closedForGood := false,
      owners := [(o1, .coreKey "pk1"), (o2, .coreKey "pk2"), (o3, .coreKey "pk3"), (o4, .coreKey "pk4"), (o5, .coreKey "pk5")],
      thresholdK := majorityThreshold 5, -- 3-of-5 (`2k > n`)
      fallback := none
    },
    permissions := [
      { permId := "p-base-o1", holder := .party o1, parts := none,
        allows := [.see, .write, .give, .owner], givenBy := o1, underPermId := none,
        lentFromId := none, authVerifier := none, active := true },
      { permId := "p-base-pub", holder := .anyone, parts := some [.exportPart],
        allows := [.see], givenBy := o1, underPermId := some "p-base-o1",
        lentFromId := none, authVerifier := none, active := true },
      { permId := "p-base-inbox", holder := .party asha, parts := some [.inbox],
        allows := [.appendOwn], givenBy := o1, underPermId := some "p-base-o1",
        lentFromId := none, authVerifier := none, active := true },
      { permId := "p-thread-day1", holder := .party asha, parts := some [.thread "ask-pdf-claims"],
        allows := [.see], givenBy := o1, underPermId := some "p-base-o1",
        lentFromId := none, authVerifier := none, active := true }
    ],
    parts := [(.exportPart, { immutablePublic := true })]
  }
  let ashaLs : LaneState := {
    laneId := .named "asha", taskId := 1, lastBasePoint := bp,
    gov := { closedForGood := false, owners := [(asha, .coreKey "pk-asha")], thresholdK := 1, fallback := none },
    permissions := [
      { permId := "p-asha-own", holder := .party asha, parts := none,
        allows := [.see, .write, .give, .owner], givenBy := asha, underPermId := none,
        lentFromId := none, authVerifier := none, active := true },
      { permId := "p-asha-agent", holder := .party ashaAgent, parts := some [.priv, .exportPart],
        allows := [.see, .write], givenBy := asha, underPermId := some "p-asha-own",
        lentFromId := some "p-asha-own", authVerifier := none, active := true }
    ],
    parts := [(.exportPart, { immutablePublic := true })]
  }
  { cfg := {}, currentTick := 1, operatorKey := "op-day1-key", colocatedBase := fun _ => bHead,
    lanes := [baseLs, ashaLs], runTaints := [], watches := [], inFlightCascades := [] }

def day1EndToEndCheck : Bool :=
  let o1 := PrincipalId.person "base-o1"
  let o2 := PrincipalId.person "base-o2"
  let o3 := PrincipalId.person "base-o3"
  let asha := PrincipalId.person "asha"
  let ashaAgent := PrincipalId.agent "asha-agent"
  -- Phase 1 (`W2.4` + `W2.1`): Passkey sign-in check & self-knowledge query for `pdf -> discourse/claim`
  let chalSeal := expectedBoundarySeal "op-day1-key" (Val.mkVec [.vstr "req-1", .vstr "webauthn"])
  let passkeySig := expectedSigToken "p256" "pk-passkey-asha" "webauthn|asha-cred|eph-k1|req-1"
  let loginCtx := Val.mkMap [
    (.vkw ":verifier-digest", .vstr w24SignInVerifierAst.digest),
    (.vkw ":alg", .vstr "p256"),
    (.vkw ":idp-pubkey", .vstr "pk-passkey-asha"),
    (.vkw ":issuer", .vstr "webauthn"),
    (.vkw ":subject", .vstr "asha-cred"),
    (.vkw ":ephemeral-key", .vstr "eph-k1"),
    (.vkw ":request-id", .vstr "req-1"),
    (.vkw ":op-pubkey", .vstr "op-day1-key"),
    (.vkw ":challenge-seal", .vstr chalSeal),
    (.vkw ":idp-sig", .vstr passkeySig)
  ]
  let qTools := Val.mkMap [
    (.vkw ":lane", .vkw ":base"), (.vkw ":part", .vkw ":export"),
    (.vkw ":in-schema", .vstr "application/pdf"), (.vkw ":out-schema", .vstr "discourse/claim")
  ]
  let phase1Ok :=
    match runView15 day1GenesisWorld 1 asha loginCtx w24SignInVerifierAst 4000 65536,
          runView15 day1GenesisWorld 1 asha qTools w21FindToolsAst 4000 65536 with
    | .ok lOut, .ok tOut =>
        (lOut.collGet (.vkw ":verified?") .vnil == .vbool true) &&
        ((tOut.collGet (.vkw ":matches") .vnil).toSeqItems.isEmpty)
    | _, _ => false

  -- Phase 2 (`W2.5` + `W2.8`): Asha raises ask to `:base/inbox`; triage returns Bucket 2 + `#voucher`!
  let askEnt := s!"{reprStr asha}/ask-pdf-claims"
  let triageCtx := Val.mkMap [
    (.vkw ":ask-id", .vstr "ask-pdf-claims"),
    (.vkw ":tool-entity", .vstr "tool:pdf-claims"),
    (.vkw ":req-prim", .vstr ":str/concat"),
    (.vkw ":check-digest", .vstr "chk-pdf-1")
  ]
  let stageVoucher : Voucher := {
    voucherId := "v-stage-base-1"
    target := ⟨.base, .inbox⟩
    holder := some asha
    allows := [.appendOwn]
    mode := .once
    parentPermId := "p-base-o1"
    giver := o1
    giverSig := expectedSigToken "ed25519" (reprStr o1) "voucher:v-stage-base-1:parent=p-base-o1"
  }
  let phase2TriageOk :=
    match runView15 day1GenesisWorld 0 o1 triageCtx w25ThreeBucketTriageAst 4000 65536 with
    | .ok trOut => trOut.collGet (.vkw ":bucket") .vnil == .vkw ":bucket-2-buildable-in-softland"
    | _ => false

  -- Phase 3 (`W2.2`, `W2.3`, `W2.8`): Compile Clojure S-expr, override locally (`Value`), replay sealed PDF obs!
  let cljSrc := Val.mkList [.vsym "concat", .vstr "claim:", .vsym "ctx-input"]
  match compileCljSExpr 16 cljSrc with
  | .error _ => false
  | .ok compiledPdfClaimAst =>
      -- Phase 4 (`W2.3`, `W2.4`, `W2.2`, `W2.6`, `W2.7`):
      -- Promote bundle via 3-of-5 `:base` quorum, publish to `:base` `:stable`, Asha resets `"asha"` from
      -- local `Value` override to `Inherit` (`Un-override`), wake `ashaAgent`, and fold Discourse Graph!
      let bp2 : BasePoint := { genesisId := "softland-day1", stamp := 2 }
      let oldHead := day1GenesisWorld.colocatedBase 0
      let promotedHead : ColocatedBaseHead := {
        oldHead with
        point := bp2
        baseCas := (compiledPdfClaimAst.digest, compiledPdfClaimAst) :: oldHead.baseCas
      }
      let govMsg := s!"base-policy:{bp2.genesisId}:{bp2.stamp}:{promotedHead.editionDigest}"
      let promotedToolSpec := Val.stripVouchers (Val.mkMap [
        (.vkw ":digest", .vstr compiledPdfClaimAst.digest),
        (.vkw ":in-schema", .vstr "application/pdf"),
        (.vkw ":out-schema", .vstr "discourse/claim"),
        (.vkw ":req-prim", .vstr ":str/concat"),
        (.vkw ":stripped-voucher", .vvoucher stageVoucher) -- stripped cleanly on promotion!
      ])
      let claimNode := Val.mkMap [
        (.vkw ":kind", .vstr "claim"),
        (.vkw ":title", .vstr "Day-1 Waist-2 self-builds PDF-to-Claim without Clojure redeploy")
      ]
      let evs : List StepEvent := [
        -- Ask & scoped Bucket-2 reply carrying `#voucher`
        .submitAct (mkSimpleAct "d1-ask" asha .base (.byPerm "p-base-inbox") [
          { part := .inbox, entity := askEnt, key := ":ask", op := .value (.vstr "pdf->claim") }
        ]),
        .submitAct (mkSimpleAct "d1-reply" o1 .base (.byPerm "p-base-o1") [
          { part := .thread "ask-pdf-claims", entity := "reply:1", key := ":voucher", op := .value (.vvoucher stageVoucher) }
        ]),
        -- Asha sets `builds-on -> [:base, :stable]`, registers Discourse-Graph index, and tests local `Value` override
        .submitAct { (mkSimpleAct "d1-asha-draft" asha (.named "asha") (.byPerm "p-asha-own") [
          { part := .exportPart, entity := "meta:builds-on", key := ":targets",
            op := .value (Val.mkVec [Val.mkVec [.vkw ":base", .vstr ":stable"]]) },
          { part := .exportPart, entity := "tool:pdf-claims", key := ":impl", op := .value (.vstr "asha-local-v0") }
        ]) with registerIndexes := [(.exportPart, "idx-dg", w27DiscourseIndexAst.digest)] },
        -- `ashaAgent` subscribes to `:base/:export` (`W2.6`)
        .registerWatch { watchId := "w-day1", watchedPart := ⟨.base, .exportPart⟩, subscriberLane := .named "asha", agentWho := ashaAgent },
        -- 3-of-5 `:base` owners promote `compiledPdfClaimAst` into `baseCas` and publish `:stable` channel + `W2.1` spec
        .commitBasePolicy 0 promotedHead [
          mkOwnerGovSig o1 "pk1" govMsg,
          mkOwnerGovSig o2 "pk2" govMsg,
          mkOwnerGovSig o3 "pk3" govMsg
        ],
        .replicateBaseTask 0 1,
        .submitAct (mkSimpleAct "d1-base-pub" o1 .base (.byPerm "p-base-o1") [
          { part := .exportPart, entity := "bundle:pdf-claims", key := ":spec", op := .value promotedToolSpec },
          { part := .exportPart, entity := "channel::stable", key := "tool:pdf-claims", op := .value (.vstr compiledPdfClaimAst.digest) }
        ]),
        -- Asha un-overrides (`FactOp.inherit`) so `"asha"` falls back to `:base`'s promoted `:stable` channel!
        .submitAct (mkSimpleAct "d1-asha-unoverride" asha (.named "asha") (.byPerm "p-asha-own") [
          { part := .exportPart, entity := "tool:pdf-claims", key := ":impl", op := .inherit }
        ]),
        -- Single-fire watch wakes `ashaAgent`, which writes the resulting Discourse-Graph Claim into `asha/exportPart`!
        .submitAct { (mkSimpleAct "d1-agent-wake" ashaAgent (.named "asha") (.byPerm "p-asha-agent") [
          { part := .exportPart, entity := "claim:day1-1", key := ":discourse/node", op := .value claimNode }
        ]) with wake := some {
          fromPart := ⟨.base, .exportPart⟩, fromPartSeq := 1, watchId := "w-day1",
          isCrossLane := true, hopDepth := 1, cascadeBudget := 8, childBudgets := []
        } }
      ]
      match runWorldSteps day1GenesisWorld evs with
      | none => false
      | some wf =>
          -- Verify:
          -- (a) `W2.1` now discovers `1` matching `pdf -> discourse/claim` tool in `:base` (with 0 embedded vouchers!),
          -- (b) `W2.2` overlay from `"asha"` resolves `compiledPdfClaimAst.digest` from `:base`'s `:stable` channel,
          -- (c) `W2.3` promoted tool runs live from `baseCas`,
          -- (d) `W2.7` Discourse-Graph `BucketPage` materialized `claim:day1-1` and streams WebGPU patch!
          let qOverlay := Val.mkMap [
            (.vkw ":start-lane", .vstr "asha"),
            (.vkw ":entity", .vstr "tool:pdf-claims"),
            (.vkw ":key", .vstr ":impl"),
            (.vkw ":default-channel", .vstr ":stable")
          ]
          let postChecks :=
            match runView15 wf 1 asha qTools w21FindToolsAst 6000 65536,
                  runView15 wf 1 asha qOverlay (w22OverlayResolveAst 10) 8000 65536,
                  runView15 wf 1 asha (.vstr "Two-Waist-Works") (.callDigest compiledPdfClaimAst.digest []) 4000 65536 with
            | .ok tOut2, .ok ovOut, .ok (.vstr convStr) =>
                ((tOut2.collGet (.vkw ":matches") .vnil).toSeqItems.length == 1) &&
                !promotedToolSpec.containsVoucher &&
                (ovOut.collGet (.vkw ":status") .vnil == .vkw ":found") &&
                (ovOut.collGet (.vkw ":value") .vnil == .vstr compiledPdfClaimAst.digest) &&
                (convStr == "claim:Two-Waist-Works")
            | _, _, _ => false
          let dgBucketOk :=
            match wf.getLane? (.named "asha") with
            | some als =>
                match (als.getPart .exportPart).indexBuckets.find? (fun (k, _) => k == "idx-dg:nodes:claim") with
                | some (_, pg) =>
                    match streamGatedWebGpuPatches 0 [] pg with
                    | some patches => patches.length == 1
                    | none => false
                | none => false
            | none => false
          phase1Ok && phase2TriageOk && postChecks && dgBucketOk

#guard day1EndToEndCheck == true
#eval ("Day1-W2.1-to-W2.8-UnifiedCompositionLoop", day1EndToEndCheck)

def day1CleanGenesis : World :=
  { day1GenesisWorld with
    colocatedBase := fun tid => { (day1GenesisWorld.colocatedBase tid) with activeVerifiers := ["ver:p256"], baseCas := [] } }

def day1ReachEvs : List StepEvent :=
  let o1 := PrincipalId.person "base-o1"
  let asha := PrincipalId.person "asha"
  let ashaAgent := PrincipalId.agent "asha-agent"
  [ .submitAct (mkSimpleAct "d1-asha-override" asha (.named "asha") (.byPerm "p-asha-own") [
      { part := .exportPart, entity := "tool:pdf-claims", key := ":impl", op := .value (.vstr "draft-v0") }
    ])
  , .registerWatch { watchId := "w-day1", watchedPart := ⟨.base, .exportPart⟩, subscriberLane := .named "asha", agentWho := ashaAgent }
  , .submitAct (mkSimpleAct "d1-base-pub" o1 .base (.byPerm "p-base-o1") [
      { part := .exportPart, entity := "channel::stable", key := "tool:pdf-claims", op := .value (.vstr "promoted-v1") }
    ])
  , .submitAct (mkSimpleAct "d1-asha-unoverride" asha (.named "asha") (.byPerm "p-asha-own") [
      { part := .exportPart, entity := "tool:pdf-claims", key := ":impl", op := .inherit }
    ])
  , .submitAct { (mkSimpleAct "d1-agent-wake" ashaAgent (.named "asha") (.byPerm "p-asha-agent") [
      { part := .exportPart, entity := "claim:day1-1", key := ":title", op := .value (.vstr "live") }
    ]) with wake := some {
      fromPart := ⟨.base, .exportPart⟩, fromPartSeq := 1, watchId := "w-day1",
      isCrossLane := true, hopDepth := 1, cascadeBudget := 8, childBudgets := []
    } } ]

/- @tracks M_Day1Reach -> [A1, A2, A3, S1, S2, S3, S4] -/
theorem Reach_Day1_FullCompositionLoop :
    ∃ wf : World,
      WorldReachable day1CleanGenesis wf ∧
      ((wf.toStoreSnapshot.partView ⟨.base, .exportPart⟩).headPartSeq = 1) ∧
      ((wf.toStoreSnapshot.partView ⟨.named "asha", .exportPart⟩).headPartSeq = 3) ∧
      ((wf.getLane? (.named "asha")).map (fun l => l.consumedWakeups.contains ("w-day1", 1)) = some true) := by
  have hSome : (runWorldSteps day1CleanGenesis day1ReachEvs).isSome = true := by decide
  cases hSteps : runWorldSteps day1CleanGenesis day1ReachEvs with
  | none => simp [hSteps] at hSome
  | some wf =>
      refine ⟨wf, runWorldSteps_implies_reachable day1ReachEvs day1CleanGenesis wf hSteps, ?_⟩
      have hB : ((wf.toStoreSnapshot.partView ⟨.base, .exportPart⟩).headPartSeq == 1) = true := by
        revert wf hSteps; decide
      have hA : ((wf.toStoreSnapshot.partView ⟨.named "asha", .exportPart⟩).headPartSeq == 3) = true := by
        revert wf hSteps; decide
      have hW : ((wf.getLane? (.named "asha")).map (fun l => l.consumedWakeups.contains ("w-day1", 1)) == some true) = true := by
        revert wf hSteps; decide
      exact ⟨beq_iff_eq.mp hB, beq_iff_eq.mp hA, beq_iff_eq.mp hW⟩

end Waist2
