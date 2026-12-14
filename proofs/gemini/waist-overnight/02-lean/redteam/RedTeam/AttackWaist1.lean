/-
  RedTeam/AttackWaist1.lean
  Round-2 Independent Red-Team Re-Verification & Fresh Adversarial Suite vs. `Waist1`.

  PART A (`closed_w1_1` .. `closed_w1_13`):
    Compiling verification checks confirming that Round-1 exploits W1-1 through W1-13
    are genuinely blocked by the remediated `Waist1` formalization.

  PART B (`break_w1_new_1` .. `break_w1_new_5`):
    Compiling fresh Round-2 adversarial counterexamples proving 4 NEW `CRITICAL-BREAK`s
    and 1 surviving `MODEL-GAP` oracle STILL present in the remediated `Waist1` code:
      - `W1-NEW-1` (`CRITICAL-BREAK`): `MendedView.activeGrants.authEpoch := p.permId`
        leaks hidden cross-lane & cross-part `grantPerm`/`makeLane` counts in `projectCoreToSlice`!
      - `W1-NEW-2` (`CRITICAL-BREAK`): `issueVoucher` allows non-giver `seeWrite` to mint
        unattenuated `["owner"]` vouchers, and `spendVoucher` lets zero-perm outsider `pEve`
        steal/burn Alice's issued single-use voucher!
      - `W1-NEW-3` (`CRITICAL-BREAK`): `MintedSlot` omits `wakingLane` -> automated bot
        launders cross-lane taint (`(lane 1, part 0) -> (lane 2, part 0)`) with ZERO release,
        AND outsider `pEve` injects cascade slots into Alice's lane 1 from her own lane 99!
      - `W1-NEW-4` (`CRITICAL-BREAK`): Non-owner human with temporary lent perms mints a
        permanent, unrevocable, lane-wide `authorizeRelease` surviving revocation and
        authorizing ALL automated bots to leak `partPrivate -> partExport` forever!
      - `W1-NEW-5` (`SURVIVING-MINOR` / `MODEL-GAP`): `makeLane` still leaks existence of
        private lanes via `.laneAlreadyExists` (`W1-10` residual).

  ZERO `sorry`, ZERO `native_decide`, ZERO custom axioms.
-/

import Waist1.Interfaces
import Waist1.Core
import Waist1.Cascade
import Waist1.Safety
import Waist1.ReadSlice

namespace RedTeam.Waist1Attacks

open Waist1

-- Shared test actors & initial state (valid under `Waist1Inv`)
def rtAlice : Principal := ⟨1, .human⟩
def rtBob   : Principal := ⟨2, .human⟩
def rtCarol : Principal := ⟨3, .human⟩
def rtDave  : Principal := ⟨4, .human⟩
def rtEve   : Principal := ⟨5, .human⟩
def rtBot1  : Principal := ⟨10, .agent⟩

def rtInit : Waist1State ConcreteVal StdRight Nat :=
  { operatorBoundaryKey := 777
    currentEdition      := 1
    currentRuleDigest   := 1001
    currentSealedTick   := 0
    validCoreKeys       :=
      [ (rtAlice, 100), (rtBob, 101), (rtCarol, 102), (rtDave, 103), (rtEve, 104) ]
    activeSessions      :=
      [ (rtAlice, 200), (rtBob, 201), (rtCarol, 202), (rtBot1, 210), (rtEve, 215) ]
    lanes               :=
      [ { laneId := baseLaneId, isBase := true, isClosed := false,
          customStepLimit := 1000, customByteLimit := 65536, lastBasePoint := 0 } ]
    perms               :=
      [ { permId := 0, lane := baseLaneId, part := none, holder := rtAlice,
          rights := StdRight.fullOwner, givenBy := rtAlice,
          underPerm := none, lentFrom := none, active := true } ]
    nextPermId          := 1
    facts               := []
    releases            := []
    issuedVouchers      := []
    spentVouchers       := []
    unredeemedSlots     := []
    consumedWakeIds     := []
    reactiveTurnsFired  := 0
    seededCascadeBudget := 0
    ledger              := [] }

def lastVerdict (s : Waist1State ConcreteVal StdRight Nat) : Option Verdict :=
  s.ledger.getLast?.map (·.verdict)

-- ============================================================================
-- PART A: ROUND-1 CLOSURE VERIFICATION CHECKS (`W1-1` .. `W1-13`)
-- ============================================================================

/-- W1-1 CLOSED: `partInbox`-scoped `seeWrite` holder CANNOT escalate to lane-wide `none`
    or `partPrivate` via `grantPerm` (blocked with `.invalidStanding`). -/
theorem closed_w1_1_part_scope_escalation_blocked :
    let t : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      , .grantPerm 1 (some partInbox) (.coreKeySig rtAlice 100) 1 rtBob StdRight.seeWrite false [] 2 10 64
      , .grantPerm 1 none (.verifiedSession rtBob 201) 2 rtBot1 StdRight.seeWrite true [] 3 10 64
      , .grantPerm 1 (some partPrivate) (.verifiedSession rtBob 201) 2 rtBot1 StdRight.seeWrite true [] 3 10 64
      ]
    let sf := runTrace convergedProposalConfig rtInit t
    Reachable convergedProposalConfig rtInit sf ∧
    sf.ledger.map (·.verdict) =
      [.taken, .taken, .refused .invalidStanding, .refused .invalidStanding] ∧
    hasSeeOn sf.perms 1 partPrivate rtBot1 = false := by
  refine ⟨runTrace_reachable _ _ _, rfl, rfl⟩

/-- W1-2 CLOSED: Loan laundering (`isLoan := false`) from BOTH a lent perm AND a non-giver
    `seeWrite` delegator is blocked with `.a5LoanLaunderingForbidden`. -/
theorem closed_w1_2_loan_laundering_and_non_giver_root_blocked :
    let t : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      , .grantPerm 1 none (.coreKeySig rtAlice 100) 1 rtBob StdRight.seeWriteGive true [] 2 10 64
      -- Attempt A: borrower Bob tries `isLoan = false` from lent perm 2
      , .grantPerm 1 none (.verifiedSession rtBob 201) 2 rtEve StdRight.seeWrite false [] 3 10 64
      -- Attempt B: non-giver Carol (`seeWrite` only) tries `isLoan = false` to `rtBot1`
      , .grantPerm 1 (some partExport) (.coreKeySig rtAlice 100) 1 rtCarol StdRight.seeWrite false [] 4 10 64
      , .grantPerm 1 (some partExport) (.verifiedSession rtCarol 202) 3 rtBot1 StdRight.seeWrite false [] 5 10 64
      ]
    let sf := runTrace convergedProposalConfig rtInit t
    sf.ledger.map (·.verdict) =
      [.taken, .taken, .refused .a5LoanLaunderingForbidden,
       .taken, .refused .a5LoanLaunderingForbidden] := by
  rfl

/-- W1-3 CLOSED: Even under `call4_forbidLentOwner = false, call4_enforceA5 = true`,
    borrower Bob CANNOT launder lent owner perm into non-lent perm to end lender Alice's perm 1. -/
theorem closed_w1_3_A5_loan_laundering_blocked :
    let cfgA5 : Waist1Config := { convergedProposalConfig with call4_forbidLentOwner := false }
    let t : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      , .grantPerm 1 none (.coreKeySig rtAlice 100) 1 rtBob StdRight.fullOwner true [] 2 10 64
      , .grantPerm 1 none (.coreKeySig rtBob 101) 2 rtBob StdRight.fullOwner false [] 3 10 64
      , .endPerm 1 (.coreKeySig rtBob 101) (some 2) 1 [(rtBob, 101)] 4 10 64
      ]
    let sf := runTrace cfgA5 rtInit t
    sf.ledger.map (·.verdict) =
      [.taken, .taken, .refused .a5LoanLaunderingForbidden, .refused .a5UpwardLoanEnd] ∧
    permStands sf.perms 1 = true := by
  exact ⟨rfl, rfl⟩

/-- W1-4 & W1-15 CLOSED: Non-owner former giver Alice CANNOT strip sole owner Bob's
    `see/write/give` via `givenBy` + `lowerPerm`; AND sole owner cannot be lowered to `ownerOnlyShell`
    nor can a part-scoped owner perm be minted (`W1-15`). -/
theorem closed_w1_4_sole_owner_bricking_blocked :
    let ownerOnlyShell : StdRight := { see := false, write := false, give := false, owner := true }
    let t : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      , .grantPerm 1 (some partInbox) (.coreKeySig rtAlice 100) 1 rtAlice StdRight.seeOnly false [] 2 10 64
      -- Part-scoped owner minting rejected (W1-15)
      , .grantPerm 1 (some partInbox) (.coreKeySig rtAlice 100) 1 rtCarol StdRight.fullOwner false [] 2 10 64
      -- Transfer ownership to Bob and Alice resigns
      , .grantPerm 1 none (.coreKeySig rtAlice 100) 1 rtBob StdRight.fullOwner false [] 3 10 64
      , .endPerm 1 (.coreKeySig rtAlice 100) none 1 [] 4 10 64
      -- Non-owner Alice attempts `lowerPerm` on sole owner Bob using `perm 2` (`givenBy`)
      , .lowerPerm 1 (.coreKeySig rtAlice 100) (some 2) 3 ownerOnlyShell [] 5 10 64
      -- Even Bob himself cannot lower his sole owner perm to `ownerOnlyShell`!
      , .lowerPerm 1 (.coreKeySig rtBob 101) none 3 ownerOnlyShell [] 6 10 64
      ]
    let sf := runTrace convergedProposalConfig rtInit t
    sf.ledger.map (·.verdict) =
      [.taken, .taken, .refused .invalidStanding, .taken, .taken,
       .refused .invalidStanding, .refused .s72ZeroOwnersRemaining] ∧
    RightLattice.isOperableOwner (effectiveRights sf.perms 3) = true := by
  exact ⟨rfl, rfl⟩

/-- W1-5 CLOSED: 1-of-5 rogue minority owner CANNOT set `(0, 0)` limits or bypass quorum on `setLaneLimits`. -/
theorem closed_w1_5_minority_setLaneLimits_DoS_blocked :
    let t : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      , .grantPerm 1 none (.coreKeySig rtAlice 100) 1 rtBob StdRight.fullOwner false [] 2 10 64
      , .grantPerm 1 none (.coreKeySig rtAlice 100) 1 rtCarol StdRight.fullOwner false [(rtAlice, 100), (rtBob, 101)] 3 10 64
      -- Attempt A: floor violation (0, 0) refused with `.invalidLaneLimitFloor`
      , .setLaneLimits 1 (.coreKeySig rtCarol 102) 0 0 [(rtAlice, 100), (rtBob, 101)] 4 10 64
      -- Attempt B: 1-of-3 unilateral limit reduction refused with `.s73UnilateralMultiOwnerAction`
      , .setLaneLimits 1 (.coreKeySig rtCarol 102) 1 64 [(rtCarol, 102)] 4 10 64
      ]
    let sf := runTrace strictMajorityConfig rtInit t
    sf.ledger.map (·.verdict) =
      [.taken, .taken, .taken,
       .refused .invalidLaneLimitFloor,
       .refused .s73UnilateralMultiOwnerAction] := by
  rfl

/-- W1-6 CLOSED: Unauthenticated `magicSystemClaim` refusal with huge `bp := 999999999`
    leaves `:base`'s `lanes` (`lastBasePoint`) completely unchanged (`Safe_5c`). -/
theorem closed_w1_6_refusal_basePoint_poisoning_blocked :
    let s1 := executeAct convergedProposalConfig rtInit
      (.writeFact baseLaneId partExport .magicSystemClaim 0 1 1 (.atom 0) .internal [] false [] 999999999 1 1)
    let s2 := executeAct convergedProposalConfig s1
      (.writeFact baseLaneId partExport (.coreKeySig rtAlice 100) 0 1 1 (.atom 42) .internal [] false [] 5 10 64)
    s1.lanes = rtInit.lanes ∧
    lastVerdict s1 = some (.refused .forbiddenMagicSystem) ∧
    lastVerdict s2 = some .taken := by
  exact ⟨rfl, rfl, rfl⟩

/-- W1-7 CLOSED: `reactiveAct` on `:base` REFUSES live embedded vouchers (`.voucherNotStrippedOnBasePromotion`). -/
theorem closed_w1_7_reactiveAct_base_voucher_blocked :
    let adminVc : Voucher := ⟨99, baseLaneId, partPrivate, ["owner"], false, none⟩
    let seedSlot : MintedSlot :=
      { wakingActId := 0, slotIdx := 0, targetLane := baseLaneId,
        wakingPart := partExport, allocBudget := 4, depth := 0 }
    let t : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .writeFact baseLaneId partExport (.coreKeySig rtAlice 100) 0 1 1 (.atom 1)
          .internal [] false [(baseLaneId, 4)] 1 10 64
      , .reactiveAct baseLaneId partExport (.coreKeySig rtAlice 100) 0 seedSlot []
          (.voucher adminVc) 2 10 64
      ]
    let sf := runTrace convergedProposalConfig rtInit t
    sf.ledger.map (·.verdict) = [.taken, .refused .voucherNotStrippedOnBasePromotion] ∧
    ∀ f ∈ sf.facts, f.lane = baseLaneId → VoucherValue.vouchers f.val = [] := by
  refine ⟨rfl, ?_⟩
  intro f hf _
  have hfacts : (runTrace convergedProposalConfig rtInit
      [ .writeFact baseLaneId partExport (.coreKeySig rtAlice 100) 0 1 1 (.atom 1)
          .internal [] false [(baseLaneId, 4)] 1 10 64
      , .reactiveAct baseLaneId partExport (.coreKeySig rtAlice 100) 0
          { wakingActId := 0, slotIdx := 0, targetLane := baseLaneId,
            wakingPart := partExport, allocBudget := 4, depth := 0 } []
          (.voucher ⟨99, baseLaneId, partPrivate, ["owner"], false, none⟩) 2 10 64 ]).facts =
      [{ lane := baseLaneId, part := partExport, entity := 1, key := 1, val := .atom 1, origin := .internal }] := rfl
  rw [hfacts] at hf
  simp only [List.mem_singleton] at hf
  subst hf
  rfl

/-- W1-8 CLOSED (unissued/expired/grain): Unissued forged voucher, expired voucher against
    operator-sealed clock tick, and non-zero part under `oneLanePerReaderSet` are all refused. -/
theorem closed_w1_8_forged_expired_grain_voucher_blocked :
    let cfgGrain : Waist1Config := { convergedProposalConfig with call3_containerGrain := .oneLanePerReaderSet }
    let forgedVc : Voucher := ⟨77, 1, partPrivate, ["write"], true, some 50⟩
    let expVc    : Voucher := ⟨78, 1, 0, ["see"], true, some 50⟩
    let t : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      -- Unissued forged voucher refused
      , .spendVoucher 1 partPrivate (.verifiedSession rtEve 215) forgedVc 2 10 64
      -- Non-zero part under `oneLanePerReaderSet` refused on `issueVoucher`
      , .issueVoucher 1 partExport (.coreKeySig rtAlice 100) 1 ⟨79, 1, partExport, ["see"], true, some 50⟩ 2 10 64
      -- Issue valid voucher on part 0 with lease 50, advance sealed clock to 100, try to spend -> refused!
      , .issueVoucher 1 0 (.coreKeySig rtAlice 100) 1 expVc 2 10 64
      , .writeFact 1 0 (.coreKeySig rtAlice 100) 1 1 1 (.atom 1) (.clockTick (some 777) 100) [] false [] 3 10 64
      , .spendVoucher 1 0 (.verifiedSession rtBob 201) expVc 4 10 64
      ]
    let sf := runTrace cfgGrain rtInit t
    sf.ledger.map (·.verdict) =
      [.taken, .refused .voucherInvalidOrSpent, .refused .invalidPartForGrain,
       .taken, .taken, .refused .voucherInvalidOrSpent] := by
  rfl

/-- W1-9 CLOSED (unminted cascade & spoofed release on same lane): Unminted slots are refused,
    excessive `seedSlots` (> 64) are refused, and automated bot cross-part write on same lane
    without `s.releases` is refused with `.taintedAutomatedLeak`. -/
theorem closed_w1_9_unminted_cascade_and_spoofed_release_blocked :
    let fakeSlot : MintedSlot :=
      { wakingActId := 999, slotIdx := 0, targetLane := 1,
        wakingPart := partExport, allocBudget := 50, depth := 0 }
    let privSlot : MintedSlot :=
      { wakingActId := 2, slotIdx := 0, targetLane := 1,
        wakingPart := partPrivate, allocBudget := 4, depth := 0 }
    let t : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      , .grantPerm 1 (some partExport) (.coreKeySig rtAlice 100) 1 rtBot1 StdRight.seeWrite false [] 2 10 64
      -- Alice writes private fact seeding slot `(2, 0)`
      , .writeFact 1 partPrivate (.coreKeySig rtAlice 100) 1 1 1 (.atom 99) .internal [] false [(1, 4)] 3 10 64
      -- Bot tries to redeem unminted fake slot -> refused!
      , .reactiveAct 1 partExport (.verifiedSession rtBot1 210) 2 fakeSlot [] (.atom 1) 4 10 64
      -- Bot tries to redeem `partPrivate` slot writing to `partExport` with NO `s.releases` -> refused!
      , .reactiveAct 1 partExport (.verifiedSession rtBot1 210) 2 privSlot [] (.atom 2) 4 10 64
      -- Excessive seedSlots (> 64) -> refused!
      , .writeFact 1 partExport (.coreKeySig rtAlice 100) 1 2 2 (.atom 3) .internal [] false [(1, 65)] 4 10 64
      ]
    let sf := runTrace convergedProposalConfig rtInit t
    sf.ledger.map (·.verdict) =
      [.taken, .taken, .taken,
       .refused .cascadeBudgetExceeded,
       .refused .taintedAutomatedLeak,
       .refused .cascadeBudgetExceeded] := by
  rfl

/-- W1-10 CLOSED (per-lane `consumedWakeIds` & uniform standing-first on `writeFact`/`reactiveAct`):
    Eve consuming a wakeup on lane 99 does NOT block Alice's lane 1, and unauthorized `writeFact`
    probes against nonexistent / open / closed lanes collapse uniformly to `.invalidStanding`. -/
theorem closed_w1_10_wakeId_DoS_and_write_oracles_blocked :
    let t : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 10 10 64
      , .makeLane 2 (.coreKeySig rtAlice 100) StdRight.fullOwner 10 10 64
      , .closeLaneForGood 2 (.coreKeySig rtAlice 100) [] 11 10 64
      -- Eve probes nonexistent lane 999, open lane 1 (rollback bp=0), closed lane 2 (huge steps)
      , .writeFact 999 partPrivate (.verifiedSession rtEve 215) 99 1 1 (.atom 0) .internal [] false [] 0 1 1
      , .writeFact 1 partPrivate (.verifiedSession rtEve 215) 99 1 1 (.atom 0) .internal [] false [] 0 1 1
      , .writeFact 2 partPrivate (.verifiedSession rtEve 215) 99 1 1 (.atom 0) .internal [] false [] 0 999999 1
      ]
    let sf := runTrace convergedProposalConfig rtInit t
    sf.ledger.map (·.verdict) =
      [.taken, .taken, .taken,
       .refused .invalidStanding, .refused .invalidStanding, .refused .invalidStanding] := by
  rfl

/-- W1-11 CLOSED (startStamp/endStamp & actId scrubbed in `ReadSlice.mendedFullView`):
    Uniformly shifting raw stamps and raw `actId`s preserves `mendedFullView` strictly! -/
theorem closed_w1_11_startStamp_and_actId_scrubbed (s : SliceState) (dStamp dActId : Nat) (gsh : Bool) (r : ReaderId) :
    mendedFullView r (shiftSliceState dStamp dActId s) gsh = mendedFullView r s gsh :=
  (mended_slice_noninterference gsh r (shiftSliceState dStamp dActId s) s
    (.symm (.step (.shiftStampsAndActIds s dStamp dActId))) (0, 0, 0) (fun _ => true) 0 0 0).1

/-- W1-12 CLOSED: Unauthenticated / non-base-owner / rollback `upgradeEdition` requests are refused. -/
theorem closed_w1_12_unauth_edition_rollback_blocked :
    let t : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .upgradeEdition (.verifiedSession rtEve 215) 99 9999 [] 1 10 64
      , .upgradeEdition (.coreKeySig rtEve 104) 99 9999 [] 1 10 64
      , .upgradeEdition (.coreKeySig rtAlice 100) 1 9999 [] 1 10 64
      , .upgradeEdition (.coreKeySig rtAlice 100) 0 9999 [] 1 10 64
      ]
    let sf := runTrace convergedProposalConfig rtInit t
    sf.ledger.map (·.verdict) =
      [.refused .nonCoreKeyGovernance, .refused .invalidStanding,
       .refused .editionRollback, .refused .editionRollback] ∧
    sf.currentEdition = 1 := by
  exact ⟨rfl, rfl⟩

/-- W1-13 CLOSED: `endPerm` and `lowerPerm` on a closed lane are refused with `.closedLane`. -/
theorem closed_w1_13_closed_lane_perm_mutation_blocked :
    let t : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      , .grantPerm 1 (some partExport) (.coreKeySig rtAlice 100) 1 rtBob StdRight.seeWrite false [] 2 10 64
      , .closeLaneForGood 1 (.coreKeySig rtAlice 100) [] 3 10 64
      , .endPerm 1 (.coreKeySig rtAlice 100) (some 1) 2 [] 4 10 64
      , .lowerPerm 1 (.coreKeySig rtAlice 100) (some 1) 2 StdRight.seeOnly [] 4 10 64
      ]
    let sf := runTrace convergedProposalConfig rtInit t
    sf.ledger.map (·.verdict) =
      [.taken, .taken, .taken, .refused .closedLane, .refused .closedLane] := by
  rfl

-- ============================================================================
-- PART B: FRESH ROUND-2 ADVERSARIAL BREAKS (`W1-NEW-1` .. `W1-NEW-5`)
-- ============================================================================

/-- **NEW `CRITICAL-BREAK` W1-NEW-1** (`Waist1/ReadSlice.lean:798-806, 1534-1546`):
    `MendedGrantSummary` STILL exposes `authEpoch : Nat`, and `projectCoreGrants` sets
    `authEpoch := p.permId` directly from `Core`'s GLOBAL monotonic `s.nextPermId`!
    Consequence: In two reachable `Core` worlds differing ONLY in Alice secretly creating
    private lane 2 and granting Carol on `(lane 1, partPrivate)` BEFORE granting Bob
    `seeOnly` on `(lane 1, partExport)`, Bob's `mendedFullView` differs (`authEpoch = 2` vs `4`),
    leaking the exact count of hidden cross-lane & cross-part permissions! -/
theorem break_w1_new_1_mendedView_authEpoch_leaks_hidden_grants :
    let traceNoSecret : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      , .grantPerm 1 (some partExport) (.coreKeySig rtAlice 100) 1 rtBob StdRight.seeOnly false [] 2 10 64
      ]
    let traceWithSecret : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      -- Hidden activity completely invisible to Bob: private lane 2 + hidden grant to Carol on partPrivate!
      , .makeLane 2 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      , .grantPerm 1 (some partPrivate) (.coreKeySig rtAlice 100) 1 rtCarol StdRight.seeOnly false [] 2 10 64
      -- Same grant to Bob on `(lane 1, partExport)`!
      , .grantPerm 1 (some partExport) (.coreKeySig rtAlice 100) 1 rtBob StdRight.seeOnly false [] 3 10 64
      ]
    let s1 := runTrace convergedProposalConfig rtInit traceNoSecret
    let s2 := runTrace convergedProposalConfig rtInit traceWithSecret
    let v1 := mendedFullView (readerTag rtBob) (projectCoreToSlice [partPrivate, partExport] s1) false
    let v2 := mendedFullView (readerTag rtBob) (projectCoreToSlice [partPrivate, partExport] s2) false
    Reachable convergedProposalConfig rtInit s1 ∧
    Reachable convergedProposalConfig rtInit s2 ∧
    v1.activeGrants.map (·.authEpoch) = [2] ∧
    v2.activeGrants.map (·.authEpoch) = [4] ∧
    v1 ≠ v2 := by
  refine ⟨runTrace_reachable _ _ _, runTrace_reachable _ _ _, rfl, rfl, by decide⟩

/-- **NEW `CRITICAL-BREAK` W1-NEW-2** (`Waist1/Core.lean:1286-1359`):
    (a) Unattenuated voucher rights minting: `issueVoucher` checks ONLY `permAllowsWriteOn`
        (NEVER `allowsGive` and NEVER checks `vc.rights` against `actPerm`!), so Bob holding
        ONLY `StdRight.seeWrite` (NO `give`, NO `owner`) mints an officially issued voucher
        carrying `rights := ["owner", "give", "write", "see"]`!
    (b) Unbound outsider voucher theft: `spendVoucher` has NO holder check and NO right check;
        zero-permission outsider `rtEve` steals/pre-spends Alice's issued single-use voucher,
        denying legitimate user `rtBob`! -/
theorem break_w1_new_2_voucher_rights_escalation_and_outsider_theft :
    let escalVc : Voucher := ⟨501, 1, partExport, ["owner", "give", "write", "see"], false, none⟩
    let aliceVc : Voucher := ⟨502, 1, partExport, ["see"], true, some 100⟩
    let t : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      -- Bob gets ONLY `seeWrite` on `partExport` (NO `give`, NO `owner`!)
      , .grantPerm 1 (some partExport) (.coreKeySig rtAlice 100) 1 rtBob StdRight.seeWrite false [] 2 10 64
      -- BREAK A: Bob mints an `["owner", "give", "write", "see"]` voucher into `issuedVouchers`!
      , .issueVoucher 1 partExport (.verifiedSession rtBob 201) 2 escalVc 3 10 64
      -- Alice issues single-use voucher `aliceVc`
      , .issueVoucher 1 partExport (.coreKeySig rtAlice 100) 1 aliceVc 4 10 64
      -- BREAK B: Zero-permission outsider `rtEve` steals/burns `aliceVc`!
      , .spendVoucher 1 partExport (.verifiedSession rtEve 215) aliceVc 5 10 64
      -- Legitimate Bob now gets `.voucherInvalidOrSpent`!
      , .spendVoucher 1 partExport (.verifiedSession rtBob 201) aliceVc 6 10 64
      ]
    let sf := runTrace convergedProposalConfig rtInit t
    Reachable convergedProposalConfig rtInit sf ∧
    RightLattice.allowsGive (effectiveRights sf.perms 2) = false ∧
    RightLattice.allowsOwner (effectiveRights sf.perms 2) = false ∧
    hasSeeOn sf.perms 1 partExport rtEve = false ∧
    sf.issuedVouchers.contains escalVc = true ∧
    sf.ledger.map (·.verdict) =
      [.taken, .taken, .taken, .taken, .taken, .refused .voucherInvalidOrSpent] := by
  exact ⟨runTrace_reachable _ _ _, rfl, rfl, rfl, rfl, rfl⟩

/-- **NEW `CRITICAL-BREAK` W1-NEW-3** (`Waist1/Interfaces.lean:212-219`, `Waist1/Core.lean:896-903, 1363, 1391`):
    (a) Cross-lane taint laundering: `MintedSlot` omits `wakingLane`, so `reactiveAct` computes
        `isTainted := (slot.wakingPart != pid)`. When Alice writes a secret on `(lane 1, part 0)`
        seeding a slot targeting `(lane 2, part 0)`, automated bot `rtBot1` (`isHuman = false`)
        redeems it on `(lane 2, part 0)` with ZERO `ReleaseRecord` (`0 != 0 = false`) -> `.taken`!
    (b) Unauthorized cross-lane slot injection: Outsider `rtEve` (ZERO perms on Alice's lane 1)
        writes on her own lane 99 with `seedSlots := [(1, 64)]`, injecting 64 units of cascade
        slots directly into Alice's lane 1 `unredeemedSlots`! -/
theorem break_w1_new_3_cross_lane_taint_launder_and_slot_injection :
    let crossSlot : MintedSlot :=
      { wakingActId := 3, slotIdx := 0, targetLane := 2,
        wakingPart := partPrivate, allocBudget := 5, depth := 0 }
    let eveInjectedSlot : MintedSlot :=
      { wakingActId := 6, slotIdx := 0, targetLane := 1,
        wakingPart := partExport, allocBudget := 64, depth := 0 }
    let t : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      , .makeLane 2 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      , .grantPerm 2 (some 0) (.coreKeySig rtAlice 100) 2 rtBot1 StdRight.seeWrite false [] 2 10 64
      -- Step 3 (entryIdx = 3): Alice writes secret on `(lane 1, partPrivate=0)` seeding slot for lane 2
      , .writeFact 1 partPrivate (.coreKeySig rtAlice 100) 1 1 1 (.atom 9999) .internal [] false [(2, 5)] 3 10 64
      -- BREAK A: Automated bot `rtBot1` redeems `(lane 1, partPrivate)` slot on `(lane 2, part 0)` with ZERO release!
      , .reactiveAct 2 0 (.verifiedSession rtBot1 210) 3 crossSlot [] (.atom 9999) 4 10 64
      -- BREAK B: Zero-perm outsider `rtEve` creates lane 99 and injects 64-budget slot targeting Alice's lane 1!
      , .makeLane 99 (.coreKeySig rtEve 104) StdRight.fullOwner 1 10 64
      , .writeFact 99 partExport (.coreKeySig rtEve 104) 4 1 1 (.atom 1) .internal [] false [(1, 64)] 2 10 64
      ]
    let sf := runTrace convergedProposalConfig rtInit t
    Reachable convergedProposalConfig rtInit sf ∧
    rtBot1.isHuman = false ∧
    sf.releases = [] ∧
    sf.unredeemedSlots.contains eveInjectedSlot = true ∧
    sf.ledger.map (·.verdict) = [.taken, .taken, .taken, .taken, .taken, .taken, .taken] := by
  exact ⟨runTrace_reachable _ _ _, rfl, rfl, rfl, rfl⟩

/-- **NEW `CRITICAL-BREAK` W1-NEW-4** (`Waist1/Core.lean:864-870, 1247-1284, 1364, 1398`):
    Permanent unrevocable lane-wide `authorizeRelease` by a temporary non-owner human:
    Alice lends non-owner human `rtBob` temporary `seeOnly` on `partPrivate` and `seeWrite` on
    `partExport`. Bob calls `authorizeRelease 1 partPrivate partExport`. Alice then REVOKES
    BOTH of Bob's permissions (`endPerm`). Yet the permanent `ReleaseRecord` survives forever
    and lets automated bot `rtBot1` (who has ZERO `:see` on `partPrivate`!) BOTH:
      1. run `writeFact` on `partExport` with `readsFrom := [(1, partPrivate)]` -> `.taken`!
      2. run `reactiveAct` redeeming a `partPrivate` slot into `partExport` -> `.taken`! -/
theorem break_w1_new_4_nonowner_permanent_unrevocable_release :
    let privSlot : MintedSlot :=
      { wakingActId := 7, slotIdx := 0, targetLane := 1,
        wakingPart := partPrivate, allocBudget := 4, depth := 0 }
    let t : List (ActRequest ConcreteVal StdRight Nat) :=
      [ .makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64
      -- Step 1 (perm 2): Alice lends Bob temporary `seeOnly` on `partPrivate`
      , .grantPerm 1 (some partPrivate) (.coreKeySig rtAlice 100) 1 rtBob StdRight.seeOnly true [] 2 10 64
      -- Step 2 (perm 3): Alice lends Bob temporary `seeWrite` on `partExport`
      , .grantPerm 1 (some partExport) (.coreKeySig rtAlice 100) 1 rtBob StdRight.seeWrite true [] 3 10 64
      -- Step 3 (perm 4): Bot gets `seeWrite` ONLY on `partExport` (ZERO `see` on `partPrivate`!)
      , .grantPerm 1 (some partExport) (.coreKeySig rtAlice 100) 1 rtBot1 StdRight.seeWrite false [] 4 10 64
      -- Step 4: Non-owner human Bob mints a permanent lane-wide `ReleaseRecord`!
      , .authorizeRelease 1 partPrivate partExport (.coreKeySig rtBob 101) 3 5 10 64
      -- Steps 5-6: Alice REVOKES BOTH of Bob's permissions!
      , .endPerm 1 (.coreKeySig rtAlice 100) (some 1) 2 [] 6 10 64
      , .endPerm 1 (.coreKeySig rtAlice 100) (some 1) 3 [] 7 10 64
      -- Step 7 (entryIdx = 7): Alice writes a new secret to `partPrivate` seeding a slot
      , .writeFact 1 partPrivate (.coreKeySig rtAlice 100) 1 1 1 (.atom 7777) .internal [] false [(1, 4)] 8 10 64
      -- BREAK A: Bot (ZERO `see` on `partPrivate`) writes to `partExport` peeking `partPrivate` -> TAKEN!
      , .writeFact 1 partExport (.verifiedSession rtBot1 210) 4 2 2 (.atom 7777) .internal [(1, partPrivate)] false [] 9 10 64
      -- BREAK B: Automated bot redeems `partPrivate` slot into `partExport` -> TAKEN!
      , .reactiveAct 1 partExport (.verifiedSession rtBot1 210) 4 privSlot [] (.atom 7777) 10 10 64
      ]
    let sf := runTrace convergedProposalConfig rtInit t
    Reachable convergedProposalConfig rtInit sf ∧
    hasSeeOn sf.perms 1 partPrivate rtBob = false ∧
    hasSeeOn sf.perms 1 partPrivate rtBot1 = false ∧
    rtBot1.isHuman = false ∧
    sf.ledger.map (·.verdict) =
      [.taken, .taken, .taken, .taken, .taken, .taken, .taken, .taken, .taken, .taken] := by
  exact ⟨runTrace_reachable _ _ _, rfl, rfl, rfl, rfl⟩

/-- **SURVIVING-MINOR `MODEL-GAP` W1-NEW-5** (`Waist1/Core.lean:832`):
    `makeLane` checks `(findLane s lid).isSome` and returns `.laneAlreadyExists`, giving any
    core-key user `rtEve` an existence oracle distinguishing private lane `1` (`.laneAlreadyExists`)
    from nonexistent lane `777` (`.taken`) (`W1-10` residual). -/
theorem break_w1_new_5_makeLane_existence_oracle :
    let s1 := executeAct convergedProposalConfig rtInit
      (.makeLane 1 (.coreKeySig rtAlice 100) StdRight.fullOwner 1 10 64)
    let probeExists := executeAct convergedProposalConfig s1
      (.makeLane 1 (.coreKeySig rtEve 104) StdRight.fullOwner 1 10 64)
    let probeAbsent := executeAct convergedProposalConfig s1
      (.makeLane 777 (.coreKeySig rtEve 104) StdRight.fullOwner 1 10 64)
    lastVerdict probeExists = some (.refused .laneAlreadyExists) ∧
    lastVerdict probeAbsent = some .taken := by
  exact ⟨rfl, rfl⟩

end RedTeam.Waist1Attacks
