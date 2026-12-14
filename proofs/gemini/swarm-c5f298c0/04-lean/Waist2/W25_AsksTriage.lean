/-
  Softland Waist 2 — W2.5 Bidirectional K-Hop Asks & Constructive / Falsifiable 3-Bucket Triage Loop
  Expresses `W2.5` on Waist 1:
  1. Concrete 15-node `Expr15` bundles for:
     - `w25VerifyRefusalReceiptAst`: Verifying gate-sealed `S33` refusal receipts (`Hook H4`, stamp-scrubbed);
     - `w25ForwardAskStripAst`: Forwarding asks `K` hops across read-only boundaries while stripping
       private intermediate context and embedded `#voucher`s (`:voucher/strip`);
     - `w25ThreeBucketTriageAst`: Triaging asks against `:sys/edition-manifest` (`Hook H1`) into
       Bucket 1 (`answerable-now`), Bucket 2 (`buildable-or-grantable` + scoped `PartId.thread askId`),
       or Bucket 3 (`needs-code` naming the missing Waist-1 primitive).
  2. Constructive Bucket-3 falsification by pure Waist-2 bundles & deploy-manifest (`H1`) auto-wake
     theorems (`Safe_W25_Bucket3FalsificationAndDeployAutoWake`), plus `:appendOwn` blind-inbox
     stamp-privacy, CAS-oracle refusal, and root-lender quota isolation (`Safe_W25_BlindInboxPrivacy`).
-/

import Waist2.Common

namespace Waist2

open Waist1

/-! ## 1. Concrete 15-Node `Expr15` Asks, Forwarding, & 3-Bucket Triage Bundles -/

/- @tracks M_W25_VerifyRefusal -> [S33, H4, W2.5] -/
/-- `w25VerifyRefusalReceiptAst`:
    Verifies a raised `S33` `AnswerReceipt` inside `Waist1.runTree15` using `:crypto/verify-boundary-seal`
    without needing or exposing any internal `lineSeq` or hidden `partSeq`! -/
def w25VerifyRefusalReceiptAst : Expr15 :=
  .letBind [
    ("req", eCtxInput),
    ("opPk",       eGet (eVar "req") (eKw ":op-pubkey") (eStr "")),
    ("actId",      eGet (eVar "req") (eKw ":act-id") (eStr "")),
    ("actDig",     eGet (eVar "req") (eKw ":act-digest") (eStr "")),
    ("verdictStr", eGet (eVar "req") (eKw ":verdict-str") (eStr "")),
    ("ruleDig",    eGet (eVar "req") (eKw ":rule-digest") (eStr "")),
    ("genId",      eGet (eVar "req") (eKw ":genesis-id") (eStr "")),
    ("bpStamp",    eGet (eVar "req") (eKw ":base-stamp") (eInt 0)),
    ("seal",       eGet (eVar "req") (eKw ":gate-seal") (eStr "")),
    ("payload",    eVec [eVar "actId", eVar "actDig", eVar "verdictStr", eVar "ruleDig", eVar "genId", eVar "bpStamp"]),
    ("validSeal",  .prim ":crypto/verify-boundary-seal" [eVar "opPk", eVar "payload", eVar "seal"])
  ]
  (eMap [
    (eKw ":genuine-refusal?", eVar "validSeal"),
    (eKw ":act-id", eVar "actId"),
    (eKw ":rule-digest", eVar "ruleDig")
  ])

/- @tracks M_W25_ForwardStrip -> [S1, S2, W2.5] -/
/-- `w25ForwardAskStripAst`:
    Sanitizes an ask before forwarding `K` hops upstream across a read-only boundary:
    retains ONLY public ask fields (`:ask-id`, `:in-schema`, `:out-schema`, `:req-prim`, `:check-digest`),
    drops intermediate private lane notes (`:private-context`, `:intermediate-lane`), and strips any
    embedded capability vouchers via `:voucher/strip`! -/
def w25ForwardAskStripAst : Expr15 :=
  .letBind [
    ("rawAsk", eCtxInput),
    ("cleanAsk", .prim ":voucher/strip" [eVar "rawAsk"])
  ]
  (eMap [
    (eKw ":ask-id",       eGet (eVar "cleanAsk") (eKw ":ask-id") (eStr "")),
    (eKw ":in-schema",    eGet (eVar "cleanAsk") (eKw ":in-schema") (eStr "")),
    (eKw ":out-schema",   eGet (eVar "cleanAsk") (eKw ":out-schema") (eStr "")),
    (eKw ":req-prim",     eGet (eVar "cleanAsk") (eKw ":req-prim") (eStr "")),
    (eKw ":check-digest", eGet (eVar "cleanAsk") (eKw ":check-digest") (eStr ""))
  ])

/- @tracks M_W25_TriageAst -> [A2, S3, H1, W2.5] -/
/-- `w25ThreeBucketTriageAst`:
    Pure 15-node 3-Bucket Triage evaluator running on `:base`!
    Input `ctxInput`: `{:ask-id id, :tool-entity "tool:pdf", :req-prim ":digest/sha256-canon", :check-digest chk}`
    1. Checks if `:base/:export` already has a `:value` at `(:tool-entity, ":digest")` -> **Bucket 1** (`:bucket-1-answerable-now`).
    2. Else inspects Waist 1's live `:sys/edition-manifest` (`Hook H1`):
       - If `:req-prim` is already present in `:primitives` (or empty) -> **Bucket 2** (`:bucket-2-buildable-in-softland`,
         assigning watch target `[:base :export :tool-entity]` and scoped reply thread `[:thread :ask-id]`)!
       - If `:req-prim` is absent from Waist 1's `:primitives` -> **Bucket 3** (`:bucket-3-needs-code`,
         recording `:missing-primitive` and `:check-digest` as a falsifiable convergence claim)! -/
def w25ThreeBucketTriageAst : Expr15 :=
  .letBind [
    ("ask", eCtxInput),
    ("askId",   eGet (eVar "ask") (eKw ":ask-id") (eStr "ask-0")),
    ("toolEnt", eGet (eVar "ask") (eKw ":tool-entity") (eStr "")),
    ("reqPrim", eGet (eVar "ask") (eKw ":req-prim") (eStr "")),
    ("chkDig",  eGet (eVar "ask") (eKw ":check-digest") (eStr "")),
    ("existingCell", eStoreGet (eKw ":base") (eKw ":export") (eVar "toolEnt") (eStr ":digest")),
    ("existingTag",  eGet (eVar "existingCell") (eInt 0) (eKw ":inherit"))
  ]
  (.ite (eEq (eVar "existingTag") (eKw ":value"))
    (eMap [
      (eKw ":bucket", eKw ":bucket-1-answerable-now"),
      (eKw ":ask-id", eVar "askId"),
      (eKw ":recipe-digest", eGet (eVar "existingCell") (eInt 1) eNil)
    ])
    (.letBind [
      ("manifest", .prim ":sys/edition-manifest" []),
      ("prims", eGet (eVar "manifest") (eKw ":primitives") (eVec [])),
      ("hasPrim",
        .ite (eEq (eVar "reqPrim") (eStr ""))
          (eBool true)
          (.fold (eVar "prims") (eBool false)
            (.fn ["found", "pair"]
              (.ite (eEq (eGet (eVar "pair") (eInt 0) eNil) (eVar "reqPrim"))
                (.prim ":fold/reduced" [eBool true])
                (eVar "found")))
            64))
    ]
    (.ite (eVar "hasPrim")
      (eMap [
        (eKw ":bucket", eKw ":bucket-2-buildable-in-softland"),
        (eKw ":ask-id", eVar "askId"),
        (eKw ":watch-slot", eVec [eKw ":base", eKw ":export", eVar "toolEnt"]),
        (eKw ":reply-part", eVec [eKw ":thread", eVar "askId"])
      ])
      (eMap [
        (eKw ":bucket", eKw ":bucket-3-needs-code"),
        (eKw ":ask-id", eVar "askId"),
        (eKw ":missing-primitive", eVar "reqPrim"),
        (eKw ":check-digest", eVar "chkDig")
      ]))))

/-! ## 2. Falsifiable Bucket-3 Convergence Gauge & Deploy Auto-Wake Proofs -/

/- @tracks M_W25_Bucket3Gauge -> [A2, S3, H1, W2.5] -/
inductive Bucket3State where
  | unfalsifiedNeedsCode (missingPrim : String) (checkDigest : String)
  | falsifiedByWaist2    (solvingBundleDigest : String)
  | resolvedByWaist1Deploy (newEditionDigest : String)
  deriving DecidableEq, Repr

structure CandidateWaist2Solution where
  bundleDigest     : String
  requiredPrims    : List String
  passesAskCheck   : String → Bool -- evaluates `checkDigest` test vector

/-- Transition of a Bucket-3 `"needs code"` claim when a builder submits a pure Waist-2 bundle
    OR when a new Waist-1 edition manifest (`Hook H1`) deploys on `:base`. -/
def stepBucket3Claim (currentManifestPrims : List String) (st : Bucket3State)
    (candidateOpt : Option CandidateWaist2Solution)
    (deployedEditionOpt : Option (String × List String)) : Bucket3State :=
  match st with
  | .falsifiedByWaist2 d => .falsifiedByWaist2 d
  | .resolvedByWaist1Deploy ed => .resolvedByWaist1Deploy ed
  | .unfalsifiedNeedsCode missingPrim checkDig =>
      match candidateOpt with
      | some sol =>
          if sol.requiredPrims.all (fun p => currentManifestPrims.contains p) &&
             sol.passesAskCheck checkDig then
            .falsifiedByWaist2 sol.bundleDigest
          else st
      | none =>
          match deployedEditionOpt with
          | some (newEd, newPrims) =>
              if newPrims.contains missingPrim then .resolvedByWaist1Deploy newEd
              else st
          | none => st

/-- Theorem (`Safe_W25_Bucket3FalsificationAndDeployAutoWake`):
    1. Submitting a pure Waist-2 bundle using ONLY existing Waist-1 primitives (`sol.requiredPrims ⊆ manifest`)
       that satisfies `checkDig` deterministically falsifies the Bucket-3 `"needs code"` claim!
    2. Deploying a real new Waist-1 primitive (`missingPrim ∈ newPrims`) deterministically resolves
       and wakes blocked Bucket-3 claims watching `missingPrim`! -/
theorem Safe_W25_Bucket3FalsificationAndDeployAutoWake
    (manifestPrims : List String) (missingPrim checkDig : String)
    (sol : CandidateWaist2Solution)
    (hPure : sol.requiredPrims.all (fun p => manifestPrims.contains p) = true)
    (hCheck : sol.passesAskCheck checkDig = true)
    (newEd : String) (newPrims : List String)
    (hDeployed : newPrims.contains missingPrim = true) :
    stepBucket3Claim manifestPrims (.unfalsifiedNeedsCode missingPrim checkDig) (some sol) none =
      .falsifiedByWaist2 sol.bundleDigest ∧
    stepBucket3Claim manifestPrims (.unfalsifiedNeedsCode missingPrim checkDig) none (some (newEd, newPrims)) =
      .resolvedByWaist1Deploy newEd := by
  dsimp only [stepBucket3Claim]
  rw [hPure, hCheck, hDeployed]
  exact ⟨rfl, rfl⟩

/- @tracks M_W25_BlindInboxPrivacy -> [A2.3, A2.4, H4, W2.5] -/
theorem recordRefused_verdict_ne_taken (w w' : World) (ls : LaneState) (bh : ColocatedBaseHead)
    (act : ArrivedAct) (rd rsn : String) (rec : AnswerReceipt)
    (h : recordRefusedOnLane w ls bh act rd rsn = .recorded w' rec) :
    rec.verdict ≠ .taken := by
  simp only [recordRefusedOnLane, makeReceipt, GateOutcome.recorded.injEq] at h
  rw [← h.2]
  simp

theorem ite_recorded_cases_w25 {P : Prop} [Decidable P] {t e : GateOutcome} {w' : World} {rec : AnswerReceipt}
    (h : (if P then t else e) = .recorded w' rec) :
    (P ∧ t = .recorded w' rec) ∨ (¬P ∧ e = .recorded w' rec) := by
  split at h
  · rename_i hp; exact Or.inl ⟨hp, h⟩
  · rename_i hnp; exact Or.inr ⟨hnp, h⟩

/-- Theorem (`Safe_W25_BlindInboxCasOracleBlocked`):
    On `Waist1.judgeAndApplyAct`, any caller submitting an act to an `inbox` part where the caller
    lacks `:see` (`maySeePart w act.who ⟨act.lane, .inbox⟩ = false`) and attempting a CAS probe
    (`ce ∈ act.basedOn` with `ce.part = .inbox`) CANNOT obtain a `Taken` verdict — closing the 1-bit
    blind-write CAS oracle (`A2.4`)! -/
theorem Safe_W25_BlindInboxCasOracleBlocked
    (w : World) (act : ArrivedAct) (ce : CasExpect) (w' : World) (rec : AnswerReceipt)
    (hFresh : ∀ ls, w.getLane? act.lane = some ls → ls.answers.find? (fun (aid, _) => aid == act.actId) = none)
    (hIn : ce ∈ act.basedOn)
    (hPart : ce.part = .inbox)
    (hNoSee : maySeePart w act.who ⟨act.lane, .inbox⟩ = false)
    (hJudge : judgeAndApplyAct w act = .recorded w' rec) :
    rec.verdict ≠ .taken := by
  unfold judgeAndApplyAct at hJudge
  cases hLane : w.getLane? act.lane with
  | none => rw [hLane] at hJudge; cases hJudge
  | some ls =>
      have hAns := hFresh ls hLane
      rw [hLane] at hJudge
      dsimp only at hJudge
      rw [hAns] at hJudge
      dsimp only at hJudge
      have hLaneId : ls.laneId = act.lane := by
        unfold World.getLane? at hLane
        exact beq_iff_eq.mp (find_eq_some_pred (fun l => l.laneId == act.lane) w.lanes ls hLane)
      have hAllFalse : act.basedOn.all (fun c => maySeePart w act.who ⟨ls.laneId, c.part⟩) = false := by
        apply Bool.eq_false_iff.mpr
        intro hAll
        have hMem := List.all_eq_true.mp hAll ce hIn
        rw [hLaneId, hPart, hNoSee] at hMem
        cases hMem
      rcases ite_recorded_cases_w25 hJudge with ⟨_, hJudge⟩ | ⟨_, hJudge⟩; · cases hJudge
      rcases ite_recorded_cases_w25 hJudge with ⟨_, hJudge⟩ | ⟨_, hJudge⟩; · cases hJudge
      rcases ite_recorded_cases_w25 hJudge with ⟨_, hJudge⟩ | ⟨_, hJudge⟩; · exact recordRefused_verdict_ne_taken _ _ _ _ _ _ _ _ hJudge
      rcases ite_recorded_cases_w25 hJudge with ⟨_, hJudge⟩ | ⟨_, hJudge⟩; · exact recordRefused_verdict_ne_taken _ _ _ _ _ _ _ _ hJudge
      try dsimp only at hJudge
      rcases ite_recorded_cases_w25 hJudge with ⟨_, hJudge⟩ | ⟨_, hJudge⟩; · exact recordRefused_verdict_ne_taken _ _ _ _ _ _ _ _ hJudge
      rcases ite_recorded_cases_w25 hJudge with ⟨_, hJudge⟩ | ⟨_, hJudge⟩; · exact recordRefused_verdict_ne_taken _ _ _ _ _ _ _ _ hJudge
      rcases ite_recorded_cases_w25 hJudge with ⟨_, hJudge⟩ | ⟨_, hJudge⟩; · exact recordRefused_verdict_ne_taken _ _ _ _ _ _ _ _ hJudge
      try dsimp only at hJudge
      split at hJudge
      · exact recordRefused_verdict_ne_taken _ _ _ _ _ _ _ _ hJudge
      · try dsimp only at hJudge
        split at hJudge
        · exact recordRefused_verdict_ne_taken _ _ _ _ _ _ _ _ hJudge
        · try dsimp only at hJudge
          rcases ite_recorded_cases_w25 hJudge with ⟨_, hJudge⟩ | ⟨_, hJudge⟩; · exact recordRefused_verdict_ne_taken _ _ _ _ _ _ _ _ hJudge
          rcases ite_recorded_cases_w25 hJudge with ⟨_, hJudge⟩ | ⟨_, hJudge⟩; · exact recordRefused_verdict_ne_taken _ _ _ _ _ _ _ _ hJudge
          rcases ite_recorded_cases_w25 hJudge with ⟨_, hJudge⟩ | ⟨hNotCasRef, _⟩
          · exact recordRefused_verdict_ne_taken _ _ _ _ _ _ _ _ hJudge
          · rw [hAllFalse] at hNotCasRef
            exact False.elim (hNotCasRef rfl)

/-- Theorem (`Safe_W25_SubLoanSharesRootAccountableQuota`):
    Any delegated sub-run acting under a lent permission `childId` (`pChild.lentFromId = some rootId`)
    traces deterministically back to the root human/steward holder `rootOwner` (`pRoot.holder = .party rootOwner`),
    preventing Sybil sub-runs from multiplying `:appendOwn` blind-inbox quotas (`A2.4`)! -/
theorem Safe_W25_SubLoanSharesRootAccountableQuota
    (perms : List PermissionRecord) (subWho rootOwner : PrincipalId)
    (childId rootId : String) (pChild pRoot : PermissionRecord)
    (hChild : perms.find? (fun p => p.permId == childId) = some pChild)
    (hChildLent : pChild.lentFromId = some rootId)
    (hRoot : perms.find? (fun p => p.permId == rootId) = some pRoot)
    (hRootHolder : pRoot.holder = .party rootOwner)
    (hRootNotLent : pRoot.lentFromId = none) :
    rootAccountablePrincipal perms subWho (some childId) = rootOwner := by
  simp [rootAccountablePrincipal, rootAccountablePrincipalAux,
        hChild, hChildLent, hRoot, hRootHolder, hRootNotLent]

/-! ## 3. Executable End-to-End `W2.5` `S33` Refusal -> Blind Inbox Ask -> 3-Bucket Triage -> Scoped Thread Reply -/

def w25SeedWorld : World :=
  let bp : BasePoint := { genesisId := "softland-main", stamp := 1 }
  let bHead : ColocatedBaseHead := {
    point := bp, editionDigest := "edition:waist1-day1-v1", primSuite := defaultDay1PrimSuite,
    activeVerifiers := [], defaultFuel := 6000, defaultBytes := 65536, baseCas := [],
    dagEdges := [], trustedOpKeys := ["op-key-1"]
  }
  let steward := PrincipalId.person "steward"
  let asha := PrincipalId.person "asha"
  let ashaRun1 := PrincipalId.run "asha-run-1"
  let baseLs : LaneState := {
    laneId := .base, taskId := 0, lastBasePoint := bp,
    gov := { closedForGood := false, owners := [(steward, .coreKey "pk-st")], thresholdK := 1, fallback := none },
    permissions := [
      { permId := "p-st", holder := .party steward, parts := none,
        allows := [.see, .write, .give, .owner], givenBy := steward, underPermId := none,
        lentFromId := none, authVerifier := none, active := true },
      -- Public `:export` is `:see` for everyone
      { permId := "p-pub-exp", holder := .anyone, parts := some [.exportPart],
        allows := [.see], givenBy := steward, underPermId := some "p-st",
        lentFromId := none, authVerifier := none, active := true },
      -- Blind `:inbox`: signed-in users hold `:appendOwn` ONLY (NO `:see` on others' private asks!)
      { permId := "p-blind-inbox", holder := .anyoneSignedIn, parts := some [.inbox],
        allows := [.appendOwn], givenBy := steward, underPermId := some "p-st",
        lentFromId := none, authVerifier := none, active := true },
      { permId := "p-asha-inbox", holder := .party asha, parts := some [.inbox],
        allows := [.appendOwn], givenBy := steward, underPermId := some "p-st",
        lentFromId := none, authVerifier := none, active := true },
      { permId := "p-asha-run1", holder := .party ashaRun1, parts := some [.inbox],
        allows := [.appendOwn], givenBy := asha, underPermId := some "p-asha-inbox",
        lentFromId := some "p-asha-inbox", authVerifier := none, active := true },
      -- Scoped reply part `PartId.thread "ask-pdf-1"` readable ONLY by Asha (not Mallory!)
      { permId := "p-thread-asha", holder := .party asha, parts := some [.thread "ask-pdf-1"],
        allows := [.see], givenBy := steward, underPermId := some "p-st",
        lentFromId := none, authVerifier := none, active := true }
    ],
    parts := [(.exportPart, { immutablePublic := true }), (.inbox, { maxQuotaPerRoot := 4 })]
  }
  { cfg := {}, currentTick := 10, operatorKey := "op-key-1", colocatedBase := fun _ => bHead,
    lanes := [baseLs], runTaints := [], watches := [], inFlightCascades := [] }

def w25FullCheck : Bool :=
  let steward := PrincipalId.person "steward"
  let asha := PrincipalId.person "asha"
  let ashaRun1 := PrincipalId.run "asha-run-1"
  let mallory := PrincipalId.person "mallory"
  -- 1. Asha attempts to write directly to `:base/:export` -> Refused (`S33`), receipt has `visiblePartSeqs == []`
  --    and a valid `gateSeal` verified by `w25VerifyRefusalReceiptAst`!
  let badAct := mkSimpleAct "act-s33-1" asha .base (.byPerm "p-asha-inbox") [
    { part := .exportPart, entity := "tool:pdf", key := ":digest", op := .value (.vstr "v1") }
  ]
  match judgeAndApplyAct w25SeedWorld badAct with
  | .transientSkew _ => false
  | .recorded w1 refRec =>
      let refNoGap := ((w1.toStoreSnapshot.partView ⟨.base, .exportPart⟩).headPartSeq == 0) &&
                      refRec.visiblePartSeqs.isEmpty
      let verifyCtx := Val.mkMap [
        (.vkw ":op-pubkey", .vstr "op-key-1"),
        (.vkw ":act-id", .vstr refRec.actId),
        (.vkw ":act-digest", .vstr refRec.actDigest),
        (.vkw ":verdict-str", .vstr (reprStr refRec.verdict)),
        (.vkw ":rule-digest", .vstr refRec.ruleDigest),
        (.vkw ":genesis-id", .vstr refRec.basePoint.genesisId),
        (.vkw ":base-stamp", .vint (Int.ofNat refRec.basePoint.stamp)),
        (.vkw ":gate-seal", .vstr refRec.gateSeal)
      ]
      let sealVerified :=
        match runView15 w1 0 steward verifyCtx w25VerifyRefusalReceiptAst 4000 65536 with
        | .ok out => out.collGet (.vkw ":genuine-refusal?") .vnil == .vbool true
        | _ => false
      -- 2. Asha's delegated run `ashaRun1` raises an ask into `:base/:inbox` under Asha's root prefix:
      --    `Taken` receipt MUST scrub `visiblePartSeqs == []` (blind write!) AND charge Asha's root quota!
      let askEntity := s!"{reprStr asha}/ask-pdf-1"
      let askAct := mkSimpleAct "act-ask-1" ashaRun1 .base (.byPerm "p-asha-run1") [
        { part := .inbox, entity := askEntity, key := ":ask", op := .value (.vstr "need-pdf-claims") }
      ]
      match judgeAndApplyAct w1 askAct with
      | .transientSkew _ => false
      | .recorded w2 askRec =>
          let blindReceiptScrubbed := (askRec.verdict == .taken) && askRec.visiblePartSeqs.isEmpty
          -- 3. Triage evaluates Bucket 2 (when `:req-prim` exists in Waist 1) vs Bucket 3 (when missing),
          --    and Steward replies in scoped `PartId.thread "ask-pdf-1"` (visible to Asha, hidden from Mallory!)
          let rawForwardAsk := Val.mkMap [
            (.vkw ":ask-id", .vstr "ask-pdf-1"),
            (.vkw ":in-schema", .vstr "application/pdf"),
            (.vkw ":out-schema", .vstr "discourse/claim"),
            (.vkw ":req-prim", .vstr ":digest/sha256-canon"),
            (.vkw ":check-digest", .vstr "chk-1"),
            (.vkw ":private-context", .vstr "asha-secret-draft-notes"),
            (.vkw ":leaked-voucher", .vvoucher {
              voucherId := "v-leak-1", target := ⟨.base, .inbox⟩, holder := some asha,
              allows := [.appendOwn], mode := .once, parentPermId := "p-st",
              giver := steward, giverSig := "sig" })
          ]
          let forwardStripOk :=
            match runView15 w2 0 asha rawForwardAsk w25ForwardAskStripAst 4000 65536 with
            | .ok fwdOut =>
                !fwdOut.containsVoucher &&
                (fwdOut.collGet (.vkw ":private-context") .vnil == .vnil) &&
                (fwdOut.collGet (.vkw ":ask-id") .vnil == .vstr "ask-pdf-1")
            | _ => false
          let askB2 := Val.mkMap [
            (.vkw ":ask-id", .vstr "ask-pdf-1"),
            (.vkw ":tool-entity", .vstr "tool:pdf"),
            (.vkw ":req-prim", .vstr ":digest/sha256-canon"),
            (.vkw ":check-digest", .vstr "chk-1")
          ]
          let askB3 := Val.mkMap [
            (.vkw ":ask-id", .vstr "ask-gpu-9"),
            (.vkw ":tool-entity", .vstr "tool:webgpu-ray"),
            (.vkw ":req-prim", .vstr ":webgpu/raytrace-hw"),
            (.vkw ":check-digest", .vstr "chk-9")
          ]
          let triageOk :=
            match runView15 w2 0 steward askB2 w25ThreeBucketTriageAst 4000 65536,
                  runView15 w2 0 steward askB3 w25ThreeBucketTriageAst 4000 65536 with
            | .ok r2, .ok r3 =>
                (r2.collGet (.vkw ":bucket") .vnil == .vkw ":bucket-2-buildable-in-softland") &&
                (r3.collGet (.vkw ":bucket") .vnil == .vkw ":bucket-3-needs-code")
            | _, _ => false
          let replyAct := mkSimpleAct "act-reply-1" steward .base (.byPerm "p-st") [
            { part := .thread "ask-pdf-1", entity := "reply:1", key := ":bucket", op := .value (.vkw ":bucket-2") }
          ]
          match stepWorld w2 (.submitAct replyAct) with
          | none => false
          | some w3 =>
              let threadScoped :=
                maySeePart w3 asha ⟨.base, .thread "ask-pdf-1"⟩ &&
                !maySeePart w3 mallory ⟨.base, .thread "ask-pdf-1"⟩ &&
                !maySeePart w3 asha ⟨.base, .inbox⟩
              refNoGap && sealVerified && blindReceiptScrubbed && forwardStripOk && triageOk && threadScoped

#guard w25FullCheck == true
#eval ("W2.5-KHopAsks-S33Refusal-3BucketTriage-BlindInbox", w25FullCheck)

def w25ReachEvs : List StepEvent := [
  .submitAct (mkSimpleAct "act-s33-1" (.person "asha") .base (.byPerm "p-asha-inbox") [
    { part := .exportPart, entity := "tool:pdf", key := ":digest", op := .value (.vstr "v1") }
  ]),
  .submitAct (mkSimpleAct "act-reply-1" (.person "steward") .base (.byPerm "p-st") [
    { part := .thread "ask-pdf-1", entity := "reply:1", key := ":bucket", op := .value (.vkw ":bucket-2") }
  ])
]

/- @tracks M_W25_Reach -> [S33, W2.5] -/
theorem Reach_W25_RefusalRaiseAndScopedReply :
    ∃ wf : World,
      WorldReachable w25SeedWorld wf ∧
      ((wf.toStoreSnapshot.partView ⟨.base, .exportPart⟩).headPartSeq = 0) ∧
      ((wf.toStoreSnapshot.partView ⟨.base, .thread "ask-pdf-1"⟩).headPartSeq = 1) ∧
      maySeePart wf (.person "asha") ⟨.base, .thread "ask-pdf-1"⟩ = true ∧
      maySeePart wf (.person "mallory") ⟨.base, .thread "ask-pdf-1"⟩ = false := by
  have hSome : (runWorldSteps w25SeedWorld w25ReachEvs).isSome = true := by decide
  cases hSteps : runWorldSteps w25SeedWorld w25ReachEvs with
  | none => simp [hSteps] at hSome
  | some wf =>
      refine ⟨wf, runWorldSteps_implies_reachable w25ReachEvs w25SeedWorld wf hSteps, ?_⟩
      have hProps :
        (((wf.toStoreSnapshot.partView ⟨.base, .exportPart⟩).headPartSeq == 0) &&
         ((wf.toStoreSnapshot.partView ⟨.base, .thread "ask-pdf-1"⟩).headPartSeq == 1) &&
         maySeePart wf (.person "asha") ⟨.base, .thread "ask-pdf-1"⟩ &&
         !maySeePart wf (.person "mallory") ⟨.base, .thread "ask-pdf-1"⟩) = true := by
        revert wf hSteps
        decide
      revert hProps
      intro hP
      simp only [Bool.and_eq_true, Bool.not_eq_true', beq_iff_eq] at hP
      exact ⟨hP.1.1.1, hP.1.1.2, hP.1.2, hP.2⟩

end Waist2
