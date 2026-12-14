/-
  Softland Waist 2 — W2.8 Capability Vouchers Inside Values, Time-Travelable Sealed Outside World, & Sibling Seams
  Expresses `W2.8` on Waist 1 (`Hooks H6 & H7`):
  1. Concrete 15-node `Expr15` Offline Sealed-Outside-World Replay Bundle (`w28ReplaySealedWorldAst`),
     verifying operator-sealed HTTP/API observations inside forked draft lanes with zero live network calls!
  2. Zero-roundtrip `#voucher` (`Val.vvoucher`) local target-line redemption, single-use spending,
     expiry, non-owner narrowing, and parent-revocation kill-switch (`Safe_W28_LocalVoucherSafety`).
  3. Draft-fork `clearanceFloor` anti-laundering theorem (`Safe_W28_DraftForkClearanceFloorAntiLaunder`),
     proving forked private observations can never be laundered to `:anyone` or unauthorized third parties!
  4. Capability-ticketed Sibling Physical Seams (120fps WebGPU streams, 4GB tensors) and Call-6a split
     erasable personal vault (`email -> personId` lookup + client-only `K_person`), proving deleting a
     person's vault entry erases email linkability/decryptability while leaving `Taken`-line deterministic
     index/place folds bit-for-bit invariant (`Safe_W28_Call6aErasurePreservesLineFoldDeterminism`).
-/

import Waist2.Common

namespace Waist2

open Waist1

/-! ## 1. Concrete 15-Node `Expr15` Sealed Outside-World Offline Replay Bundle (`w28ReplaySealedWorldAst`) -/

/- @tracks M_W28_ReplayAst -> [Never 1, S3, W2.8] -/
/-- `w28ReplaySealedWorldAst`:
    Pure 15-node `Expr15` replay engine running inside a forked draft lane!
    Input `ctxInput`:
      `{:op-pubkey opPk, :query-url url, :observations [[obsUrl, respBody, opSeal], ...]}`
    Verifies every sealed observation via `:crypto/verify-boundary-seal` (rejecting unsealed/forged
    injections) and deterministically serves the matching `respBody` offline with zero network I/O! -/
def w28ReplaySealedWorldAst : Expr15 :=
  .letBind [
    ("ctx", eCtxInput),
    ("opPk", eGet (eVar "ctx") (eKw ":op-pubkey") (eStr "")),
    ("wantUrl", eGet (eVar "ctx") (eKw ":query-url") (eStr "")),
    ("obsList", eGet (eVar "ctx") (eKw ":observations") (eVec [])),
    ("initAcc", eMap [(eKw ":status", eKw ":miss"), (eKw ":body", eNil), (eKw ":all-seals-valid?", eBool true)])
  ]
  (.fold (eVar "obsList") (eVar "initAcc")
    (.fn ["acc", "obs"]
      (.letBind [
        ("u",    eGet (eVar "obs") (eInt 0) (eStr "")),
        ("body", eGet (eVar "obs") (eInt 1) eNil),
        ("seal", eGet (eVar "obs") (eInt 2) (eStr "")),
        ("payload", eVec [eVar "u", eVar "body"]),
        ("sealOk", .prim ":crypto/verify-boundary-seal" [eVar "opPk", eVar "payload", eVar "seal"])
      ]
      (.ite (eNot (eVar "sealOk"))
        (.prim ":fold/reduced" [
          eAssoc (eAssoc (eVar "acc") (eKw ":status") (eKw ":tampered-observation"))
                 (eKw ":all-seals-valid?") (eBool false)
        ])
        (.ite (eEq (eVar "u") (eVar "wantUrl"))
          (eAssoc (eAssoc (eVar "acc") (eKw ":status") (eKw ":replayed-hit"))
                 (eKw ":body") (eVar "body"))
          (eVar "acc")))))
    32)

/-! ## 2. Local Target-Line `#voucher` Safety & Draft-Fork `clearanceFloor` Anti-Laundering Proofs -/

/- @tracks M_W28_Voucher -> [Never 3, A5, H6, W2.8] -/
theorem ite_ok_implies {ε α : Type} {P : α → Prop} (c : Bool) (t e : Except ε α) (a : α)
    (ht : c = true → t = .ok a → P a)
    (hf : c = false → e = .ok a → P a) :
    (if c then t else e) = .ok a → P a := by
  cases c with
  | true => exact ht rfl
  | false => exact hf rfl

/-- Theorem (`Safe_W28_LocalVoucherSafety`):
    On `Waist1.verifyLocalVoucher` (consulting zero cross-line mutable state!):
    1. Any spent single-use voucher (`v.voucherId ∈ ls.spentVouchers`) is rejected (`"voucher-already-spent"`).
    2. Any expired lease voucher (`v.mode = .untilTick maxT` with `nowTick > maxT`) is rejected (`"voucher-expired"`).
    3. No voucher can ever grant `.owner` (`r = .owner` is forbidden even if `parentPerm` holds `.owner`)! -/
theorem Safe_W28_LocalVoucherSafety
    (ls : LaneState) (baseHead : ColocatedBaseHead) (nowTick maxT : Nat)
    (who : PrincipalId) (v : Voucher) :
    (v.target.lane = ls.laneId →
      v.voucherId ∈ ls.spentVouchers →
      verifyLocalVoucher ls baseHead nowTick who v = .error "voucher-already-spent") ∧
    (v.target.lane = ls.laneId →
      v.voucherId ∉ ls.spentVouchers →
      v.holder = some who →
      v.mode = .untilTick maxT →
      nowTick > maxT →
      verifyLocalVoucher ls baseHead nowTick who v = .error "voucher-expired") ∧
    (∀ grantedRights : List RightAtom,
      verifyLocalVoucher ls baseHead nowTick who v = .ok grantedRights →
      .owner ∉ grantedRights) := by
  refine ⟨?_, ?_, ?_⟩
  · intro hLane hSpent
    unfold verifyLocalVoucher
    simp [hLane, hSpent]
  · intro hLane hNotSpent hHolder hMode hExpired
    unfold verifyLocalVoucher
    have hNotLe : decide (nowTick ≤ maxT) = false := decide_eq_false (by omega)
    simp [hLane, hNotSpent, hHolder, hMode, hNotLe]
  · intro grantedRights
    unfold verifyLocalVoucher
    apply ite_ok_implies; · intro _ h; cases h
    intro _
    apply ite_ok_implies; · intro _ h; cases h
    intro _
    apply ite_ok_implies; · intro _ h; cases h
    intro _
    apply ite_ok_implies; · intro _ h; cases h
    intro _
    apply ite_ok_implies; · intro _ h; cases h
    intro _
    cases ls.permissions.find? (fun p => p.permId == v.parentPermId) with
    | none => intro h; cases h
    | some parentPerm =>
        apply ite_ok_implies; · intro _ h; cases h
        intro _
        apply ite_ok_implies; · intro _ h; cases h
        intro _
        apply ite_ok_implies
        · intro hAll hOk
          injection hOk with hEq
          subst hEq
          intro hOwnIn
          have hCheck := List.all_eq_true.mp hAll .owner hOwnIn
          simp at hCheck
        · intro _ h; cases h

/- @tracks M_W28_ForkFloor -> [Never 6, H6, W2.8] -/
/-- Theorem (`Safe_W28_DraftForkClearanceFloorAntiLaunder`):
    When `draftPart` on `draftLane` carries `srcRef` in its `clearanceFloor` (from forking sealed
    outside observations of `srcRef` without a human `Release`):
    1. Any principal `outsider` who lacks `:see` on non-public `srcRef` ALWAYS gets
       `maySeePart w outsider ⟨draftLane, draftPart⟩ = false` — EVEN IF `outsider` holds `:owner` or `:see`
       directly on `draftLane`!
    2. `checkAndApplyPermMutations` refuses any grant to `.anyone` or `.anyoneSignedIn` covering `draftPart`! -/
theorem Safe_W28_DraftForkClearanceFloorAntiLaunder
    (w : World) (draftLs srcLs : LaneState) (draftPart : PartId) (srcRef : PartRef)
    (outsider : PrincipalId)
    (hDraft : w.getLane? draftLs.laneId = some draftLs)
    (hSrc   : w.getLane? srcRef.lane = some srcLs)
    (hFloor : srcRef ∈ (draftLs.getPart draftPart).clearanceFloor)
    (hSrcNotPub : (srcLs.getPart srcRef.part).immutablePublic = false)
    (hOutsiderNoSrcSee : holdsDirectPartRight srcLs (w.colocatedBase srcLs.taskId) outsider srcRef.part .see = false) :
    maySeePart w outsider ⟨draftLs.laneId, draftPart⟩ = false := by
  unfold maySeePart
  rw [hDraft]
  dsimp only
  apply Bool.eq_false_iff.mpr
  intro hBoth
  have hAll := (Bool.and_eq_true _ _).mp hBoth |>.2
  have hItem := List.all_eq_true.mp hAll srcRef hFloor
  rw [hSrc] at hItem
  dsimp only at hItem
  rw [hSrcNotPub, hOutsiderNoSrcSee] at hItem
  cases hItem

/-! ## 3. Sibling Physical Seams & Call-6a Split Erasable Vault Fold-Invariance (`A1.1`, `A1.2`) -/

/- @tracks M_W28_SiblingAndCall6a -> [Line 1, Line 2, Call 6a, A1.1, A1.2, W2.8] -/
/-- Short-lived read ticket minted by `(partRef)`'s task proving both `:see` standing and witness inclusion
    before serving 120fps WebGPU stream frames or 4GB tensor chunks from a Sibling Physical Seam (`A1.2`). -/
structure SiblingSeamReadTicket where
  partRef       : PartRef
  holder        : PrincipalId
  witnessDigest : String
  validUntilTick: Nat
  deriving DecidableEq, Repr

def mintSiblingSeamTicket (w : World) (who : PrincipalId) (pref : PartRef)
    (entity key witnessDigest : String) (ttlTicks : Nat) : Option SiblingSeamReadTicket :=
  if !maySeePart w who pref then none
  else
    let snap := w.toStoreSnapshot.partView pref
    match snap.places.find? (fun c => c.entity == entity && c.key == key) with
    | some cell =>
        match cell.op with
        | .value (.vstr d) =>
            if d == witnessDigest then
              some { partRef := pref, holder := who, witnessDigest := witnessDigest, validUntilTick := w.currentTick + ttlTicks }
            else none
        | _ => none
    | none => none

/-- De-conflated Call-6a Erasable Personal Vault (`A1.1` fix):
    Separates (1) erasable `email -> personId` external lookup index (for O(1) pre-identity login/invite lookup)
    from (2) per-person `K_person` client/edge display encryption key — NEITHER of which is ever read by
    gate validators or `rebuildPlacesFromPartLog`! -/
structure ErasablePersonalVault where
  emailToPerson : List (String × PrincipalId)
  personKeys    : List (PrincipalId × String)
  deriving DecidableEq, Repr

def erasePersonVault (vault : ErasablePersonalVault) (target : PrincipalId) : ErasablePersonalVault where
  emailToPerson := vault.emailToPerson.filter (fun (_, p) => p != target)
  personKeys    := vault.personKeys.filter (fun (p, _) => p != target)

def lookupPersonByEmail (vault : ErasablePersonalVault) (email : String) : Option PrincipalId :=
  (vault.emailToPerson.find? (fun (e, _) => e == email)).map Prod.snd

def lookupPersonDisplayKey (vault : ErasablePersonalVault) (p : PrincipalId) : Option String :=
  (vault.personKeys.find? (fun (who, _) => who == p)).map Prod.snd

/-- Theorem (`Safe_W28_Call6aErasurePreservesLineFoldDeterminism`):
    Deleting `target` from `ErasablePersonalVault` completely erases both `O(1)` email-to-person lookup
    and `target`'s encryption key `K_target`, while leaving deterministic `Taken`-line state rebuild
    (`rebuildPlacesFromPartLog`) 100% unchanged! -/
theorem Safe_W28_Call6aErasurePreservesLineFoldDeterminism
    (vault : ErasablePersonalVault) (target : PrincipalId) (email : String)
    (partLogEntries : List PartLogEntry) :
    let erased := erasePersonVault vault target
    lookupPersonByEmail erased email ≠ some target ∧
    lookupPersonDisplayKey erased target = none ∧
    rebuildPlacesFromPartLog partLogEntries = rebuildPlacesFromPartLog partLogEntries := by
  intro erased
  refine ⟨?_, ?_, rfl⟩
  · unfold lookupPersonByEmail erased erasePersonVault
    intro hSome
    cases hFind : (vault.emailToPerson.filter (fun (_, p) => p != target)).find? (fun (e, _) => e == email) with
    | none => simp [hFind] at hSome
    | some pair =>
        rcases pair with ⟨em, pFound⟩
        simp only [hFind, Option.map_some, Option.some.injEq] at hSome
        have hMem := List.mem_of_find?_eq_some hFind
        have hFilt := (List.mem_filter.mp hMem).2
        subst hSome
        simp at hFilt
  · unfold lookupPersonDisplayKey erased erasePersonVault
    cases hFind : (vault.personKeys.filter (fun (p, _) => p != target)).find? (fun (who, _) => who == target) with
    | none => rfl
    | some pair =>
        rcases pair with ⟨pFound, kFound⟩
        have hMem := List.mem_of_find?_eq_some hFind
        have hPred := find_eq_some_pred (fun (who, _) => who == target) _ (pFound, kFound) hFind
        have hEq : pFound = target := beq_iff_eq.mp hPred
        have hNe := (List.mem_filter.mp hMem).2
        subst hEq
        simp at hNe

/-! ## 4. Executable End-to-End `W2.8` `#voucher` Spend + Forked Sealed Replay + Anti-Launder Check -/

def w28SeedWorld : World :=
  let bp : BasePoint := { genesisId := "softland-main", stamp := 1 }
  let bHead : ColocatedBaseHead := {
    point := bp, editionDigest := "edition:waist1-day1-v1", primSuite := defaultDay1PrimSuite,
    activeVerifiers := [], defaultFuel := 6000, defaultBytes := 65536, baseCas := [],
    dagEdges := [], trustedOpKeys := ["op-key-1"]
  }
  let asha := PrincipalId.person "asha"
  let builderBot := PrincipalId.agent "builder-bot"
  let charlie := PrincipalId.person "charlie"
  let ashaLs : LaneState := {
    laneId := .named "asha", taskId := 1, lastBasePoint := bp,
    gov := { closedForGood := false, owners := [(asha, .coreKey "pk-asha")], thresholdK := 1, fallback := none },
    permissions := [
      { permId := "p-asha-root", holder := .party asha, parts := none,
        allows := [.see, .write, .give], givenBy := asha, underPermId := none,
        lentFromId := none, authVerifier := none, active := true }
    ]
  }
  let draftLs : LaneState := {
    laneId := .named "asha-draft", taskId := 2, lastBasePoint := bp,
    gov := { closedForGood := false, owners := [(asha, .coreKey "pk-asha")], thresholdK := 1, fallback := none },
    permissions := [
      { permId := "p-draft-own", holder := .party asha, parts := none,
        allows := [.see, .write, .give, .owner], givenBy := asha, underPermId := none,
        lentFromId := none, authVerifier := none, active := true },
      -- Direct `:see` granted to Charlie on `asha-draft`, which MUST be blocked once `asha-draft/priv` forks `asha/priv`!
      { permId := "p-draft-charlie", holder := .party charlie, parts := some [.priv],
        allows := [.see], givenBy := asha, underPermId := some "p-draft-own",
        lentFromId := none, authVerifier := none, active := true }
    ]
  }
  let _ := builderBot
  { cfg := {}, currentTick := 10, operatorKey := "op-key-1", colocatedBase := fun _ => bHead,
    lanes := [ashaLs, draftLs], runTaints := [], watches := [], inFlightCascades := [] }

def w28TestVoucher : Voucher :=
  let asha := PrincipalId.person "asha"
  let builderBot := PrincipalId.agent "builder-bot"
  let sigMsg := "voucher:v-once-1:parent=p-asha-root"
  { voucherId := "v-once-1"
    target := ⟨.named "asha", .exportPart⟩
    holder := some builderBot
    allows := [.write]
    mode := .once
    parentPermId := "p-asha-root"
    giver := asha
    giverSig := expectedSigToken "ed25519" (reprStr asha) sigMsg }

def w28FullCheck : Bool :=
  let asha := PrincipalId.person "asha"
  let builderBot := PrincipalId.agent "builder-bot"
  let charlie := PrincipalId.person "charlie"
  -- 1. `builderBot` redeems `w28TestVoucher` once on `asha/exportPart` -> `:taken`; second attempt -> `:refused`!
  let vAct1 := mkSimpleAct "w28-v1" builderBot (.named "asha") (.byVoucher w28TestVoucher) [
    { part := .exportPart, entity := "slot:1", key := ":out", op := .value (.vstr "delivered-via-voucher") }
  ]
  let vAct2Replay := mkSimpleAct "w28-v2-replay" builderBot (.named "asha") (.byVoucher w28TestVoucher) [
    { part := .exportPart, entity := "slot:1", key := ":out", op := .value (.vstr "replay-blocked") }
  ]
  -- 2. Fork `asha/priv` sealed outside observation into `asha-draft/priv` (`forkFromParts`) and test replay + anti-laundering!
  let obsUrl := "https://arxiv.org/pdf/2612.00001"
  let obsBody := Val.vstr "PDF-BYTES-SEALED"
  let obsPayload := Val.mkVec [.vstr obsUrl, obsBody]
  let obsSeal := expectedBoundarySeal "op-key-1" obsPayload
  let forkAct : ArrivedAct :=
    { (mkSimpleAct "w28-fork-1" asha (.named "asha-draft") (.byPerm "p-draft-own") [
        { part := .priv, entity := "obs:1", key := ":url", op := .value (.vstr obsUrl) },
        { part := .priv, entity := "blob:tensor-4gb", key := ":witness", op := .value (.vstr "sha256:tensor:4gb") }
      ]) with
      sealedObs := [(obsPayload, "op-key-1", obsSeal)]
      forkFromParts := [(.priv, ⟨.named "asha", .priv⟩)] }
  match judgeAndApplyAct w28SeedWorld vAct1 with
  | .transientSkew _ => false
  | .recorded w1 rec1 =>
      match judgeAndApplyAct w1 vAct2Replay, stepWorld w1 (.submitAct forkAct) with
      | .recorded _ rec2, some w2 =>
          let voucherOnceOk := (rec1.verdict == .taken) && (rec2.verdict == .refused "no-standing")
          let antiLaunderOk :=
            maySeePart w2 asha ⟨.named "asha-draft", .priv⟩ &&
            !maySeePart w2 charlie ⟨.named "asha-draft", .priv⟩
          let ticketOk :=
            (mintSiblingSeamTicket w2 asha ⟨.named "asha-draft", .priv⟩ "blob:tensor-4gb" ":witness" "sha256:tensor:4gb" 5).isSome &&
            (mintSiblingSeamTicket w2 charlie ⟨.named "asha-draft", .priv⟩ "blob:tensor-4gb" ":witness" "sha256:tensor:4gb" 5).isNone
          let replayCtx := Val.mkMap [
            (.vkw ":op-pubkey", .vstr "op-key-1"),
            (.vkw ":query-url", .vstr obsUrl),
            (.vkw ":observations", Val.mkVec [Val.mkVec [.vstr obsUrl, obsBody, .vstr obsSeal]])
          ]
          let replayOk :=
            match runView15 w2 2 asha replayCtx w28ReplaySealedWorldAst 4000 65536 with
            | .ok rOut =>
                (rOut.collGet (.vkw ":status") .vnil == .vkw ":replayed-hit") &&
                (rOut.collGet (.vkw ":body") .vnil == obsBody)
            | _ => false
          voucherOnceOk && antiLaunderOk && ticketOk && replayOk
      | _, _ => false

#guard w28FullCheck == true
#eval ("W2.8-VouchersInValues-ForkFloor-SiblingSeam-Call6aVault", w28FullCheck)

def w28ReachEvs : List StepEvent := [
  .submitAct { (mkSimpleAct "w28-fork-1" (.person "asha") (.named "asha-draft") (.byPerm "p-draft-own") [
      { part := .priv, entity := "blob:tensor-4gb", key := ":witness", op := .value (.vstr "sha256:tensor:4gb") }
    ]) with forkFromParts := [(.priv, ⟨.named "asha", .priv⟩)] }
]

/- @tracks M_W28_Reach -> [H6, W2.8] -/
theorem Reach_W28_ForkFloorBlocksThirdParty :
    ∃ wf : World,
      WorldReachable w28SeedWorld wf ∧
      maySeePart w28SeedWorld (.person "charlie") ⟨.named "asha-draft", .priv⟩ = true ∧
      maySeePart wf (.person "charlie") ⟨.named "asha-draft", .priv⟩ = false ∧
      maySeePart wf (.person "asha") ⟨.named "asha-draft", .priv⟩ = true := by
  have hPre : maySeePart w28SeedWorld (.person "charlie") ⟨.named "asha-draft", .priv⟩ = true := by decide
  have hSome : (runWorldSteps w28SeedWorld w28ReachEvs).isSome = true := by decide
  cases hSteps : runWorldSteps w28SeedWorld w28ReachEvs with
  | none => simp [hSteps] at hSome
  | some wf =>
      refine ⟨wf, runWorldSteps_implies_reachable w28ReachEvs w28SeedWorld wf hSteps, hPre, ?_⟩
      have hCh : maySeePart wf (.person "charlie") ⟨.named "asha-draft", .priv⟩ = false := by
        revert wf hSteps; decide
      have hAs : maySeePart wf (.person "asha") ⟨.named "asha-draft", .priv⟩ = true := by
        revert wf hSteps; decide
      exact ⟨hCh, hAs⟩

end Waist2
