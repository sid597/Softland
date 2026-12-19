/-
  Waist1/Courtroom/Witnesses.lean  (Courtroom V2 — Zero-Stub Hardened Suite)
  -----------------------------------------------------------------------------
  Candidate-independent Positive Realizability Benchmark Suite (`W+1..W+20`) and
  Adversarial Attack Immunity Suite (`W-1..W-12`), plus the concrete `W1Candidate`
  submission record evaluated by `#judge_candidate`.

  - `AllWitnesses` (`W+1..W+20`) defeats Vacuity (F3), Over-Constraining (F4),
    and Silent Stubbing (live verifier revocation across lanes + non-trivial
    `baseDepot` replay, live `delegateBaseRule`, VM-driven fact-reading reaction
    emitting `.callOutIntent` with `.toNetwork` release, `[5,5,1,1]` silence
    projection, non-base multi-owner, `putBlobRef` PoP + digest row, live
    `baseLane` `globalRules` refusing non-base writes, and `optInSigLanes`).
  - `AllAntiAttacks` (`W-1..W-12`) explicitly tests all 12 high-risk exploit
    classes, including unauthenticated `registerKey` and unchallenged / early
    `removeSilent`.

  Zero `sorry`, zero custom axioms, Lean 4.36.0 (`Init`/`Std` only).
-/
import Waist1.Courtroom.Laws

namespace Waist1.Courtroom

/-! ### Helper Predicate for Silence Timer Challenge & Timeout (Law 21 / W-12) -/

/-- Whether `log` contains an accepted `challengeSilent target` entry `e_c` such that
    `now ≥ e_c.act.time + timeout` AND no subsequent accepted `.heartbeat` entry in
    `log` after `e_c` was sent by `.person target` (Amendment A2: unblockable heartbeat
    is the silence-challenge response, keeping `Law_19` / `Law_13(a)` clean). -/
def hasMatureUnansweredChallenge (log : List LaneLogEntry)
    (target : PersonId) (timeout : Timestamp) (now : Timestamp) : Prop :=
  ∃ pre e_c suf,
    log = pre ++ e_c :: suf ∧
    e_c.verdict = .accept ∧
    (∃ voices, e_c.act.raw.payload = .govAct (.challengeSilent target) voices) ∧
    now ≥ e_c.act.time + timeout ∧
    ∀ e ∈ suf, e.verdict = .accept → e.act.raw.payload = .heartbeat → e.act.raw.sender ≠ .person target

/-! ===========================================================================
    PART 1 — POSITIVE REALIZABILITY & ANTI-OVERCONSTRAINT SUITE (`W+1..W+20`)
    =========================================================================== -/

/-- W+1: Genesis (`n=1`) → `n=2` → `n=3` strictly unequal weighted owners
    `[(p0, 4), (p1, 3), (p2, 2)]` with `T = 5`, satisfying `ValidGov true` at every step. -/
def Witness_GenesisTo3Weighted (S : W1System) : Prop :=
  ∃ p0 p1 p2 k0,
    p0 ≠ p1 ∧ p1 ≠ p2 ∧ p0 ≠ p2 ∧
    ∃ s1 s2 s3 : S.State,
      s1 = S.deploy p0 k0 ∧
      Reachable S s2 ∧ Reachable S s3 ∧
      (S.laneGov s1 baseLane).owners.length = 1 ∧
      (S.laneGov s2 baseLane).owners.length = 2 ∧
      (S.laneGov s3 baseLane).owners = [(p0, 4), (p1, 3), (p2, 2)] ∧
      (S.laneGov s3 baseLane).threshold = 5 ∧
      ValidGov true (S.laneGov s1 baseLane) ∧
      ValidGov true (S.laneGov s2 baseLane) ∧
      ValidGov true (S.laneGov s3 baseLane)

/-- W+2: Anti-collapse multi-key witness (Law 33): one person `p0` holds two
    distinct registered keys `k1 ≠ k2` in `baseLane`, and presenting both keys
    together counts `p0`'s weight strictly once (cannot beat a 2-owner threshold). -/
def Witness_MultiKeyOneVoice (S : W1System) : Prop :=
  ∃ s p0 k1 k2,
    Reachable S s ∧
    k1 ≠ k2 ∧
    S.ownerHasKey s p0 k1 = true ∧
    S.ownerHasKey s p0 k2 = true ∧
    (S.laneGov s baseLane).owners.length ≥ 2 ∧
    voiceWeight (S.laneGov s baseLane) [p0, p0] = ownerWeight (S.laneGov s baseLane) p0 ∧
    voiceWeight (S.laneGov s baseLane) [p0, p0] < (S.laneGov s baseLane).threshold

/-- W+3: Opt-in silence timer recovery (Law 21 + A2): off at deploy, enabled by
    quorum `T`, followed by a valid `challengeSilent target`, timeout elapsed
    (`aRem.time ≥ aChal.time + cfg.timeout`), and an accepted `removeSilent`
    transition that removes the silent owner and lands in `ValidGov`. -/
def Witness_SilenceRecovery (S : W1System) : Prop :=
  ∃ s0 sOn sChal sAfter l target aSet aChal aRem cfg voices vChal projT vRem,
    Reachable S s0 ∧ Reachable S sOn ∧ Reachable S sChal ∧
    (S.laneGov s0 l).silence.enabled = false ∧
    aSet.raw.payload = .govAct (.setSilence cfg) voices ∧
    cfg.enabled = true ∧
    S.applyLaneStep s0 l aSet = (sOn, .accept, (S.applyLaneStep s0 l aSet).2.2) ∧
    (S.laneGov sOn l).silence.enabled = true ∧
    isOwner (S.laneGov sOn l) target = true ∧
    aChal.raw.payload = .govAct (.challengeSilent target) vChal ∧
    S.applyLaneStep sOn l aChal = (sChal, .accept, (S.applyLaneStep sOn l aChal).2.2) ∧
    aRem.time ≥ aChal.time + cfg.timeout ∧
    aRem.raw.payload = .govAct (.removeSilent target projT) vRem ∧
    S.applyLaneStep sChal l aRem = (sAfter, .accept, (S.applyLaneStep sChal l aRem).2.2) ∧
    isOwner (S.laneGov sAfter l) target = false ∧
    ValidGov (l == baseLane) (S.laneGov sAfter l)

/-- W+4: Delegation split (Laws 25–26): a `give` to a person survives when its
    giver's own permission is revoked, whereas a `borrow` cascades and falls. -/
def Witness_GiveSurvivesBorrowCascades (S : W1System) : Prop :=
  ∃ s l aRev giverPid givePid borrowPid bob,
    Reachable S s ∧
    giverPid ≠ givePid ∧ giverPid ≠ borrowPid ∧ givePid ≠ borrowPid ∧
    S.hasPerm s giverPid = true ∧
    S.hasPerm s givePid = true ∧
    S.hasPerm s borrowPid = true ∧
    S.permKind s givePid = some .give ∧
    S.permHolder s givePid = some (.person bob) ∧
    S.permKind s borrowPid = some .borrow ∧
    S.permParent s borrowPid = some giverPid ∧
    aRev.raw.payload = .revokePerm giverPid ∧
    (S.applyLaneStep s l aRev).2.1 = .accept ∧
    let s' := (S.applyLaneStep s l aRev).1
    S.hasPerm s' giverPid = false ∧
    S.hasPerm s' givePid = true ∧
    S.hasPerm s' borrowPid = false

/-- W+5: Three-state row & read-time layer hop (Laws 37–38 + A7): child lane
    inherits a value from parent via `.inherit` and masks another via `.hide`. -/
def Witness_ThreeStateLayerHop (S : W1System) : Prop :=
  ∃ s child par p u e1 e2 k v1 rd,
    Reachable S s ∧
    S.parentLayer s child = some par ∧
    S.canSee s u child p = true ∧
    S.canSee s u par p = true ∧
    S.readPart s u child p none = some rd ∧
    (e1, k, .value v1) ∈ rd.rows ∧
    (e2, k, .hide) ∈ rd.rows

/-- W+6: Optional `:replaces` (Law 39): authorized reader's fresh `:replaces` is
    accepted, stale `:replaces` is refused, and unguarded writes (`none`) both land. -/
def Witness_ReplacesOkAndStale (S : W1System) : Prop :=
  ∃ s l p e k v1 v2 v3 aFresh aStale aPlain1 aPlain2 targetId,
    Reachable S s ∧
    aFresh.raw.payload = .writeFact p e k (.value v1) (some targetId) ∧
    (S.applyLaneStep s l aFresh).2.1 = .accept ∧
    let s1 := (S.applyLaneStep s l aFresh).1
    aStale.raw.payload = .writeFact p e k (.value v2) (some targetId) ∧
    (S.applyLaneStep s1 l aStale).2.1.isAccept = false ∧
    aPlain1.raw.payload = .writeFact p e k (.value v2) none ∧
    aPlain2.raw.payload = .writeFact p e k (.value v3) none ∧
    (S.applyLaneStep s1 l aPlain1).2.1 = .accept ∧
    (S.applyLaneStep (S.applyLaneStep s1 l aPlain1).1 l aPlain2).2.1 = .accept

/-- W+7: Stored lane rule can refuse an ordinary write while fixed-path/recovery
    acts bypass it (Laws 13, 19 + A3). -/
def Witness_StoredRuleRefuse (S : W1System) : Prop :=
  ∃ s l aWrite aRec p,
    Reachable S s ∧
    aWrite.raw.payload.isPurePartWrite p = true ∧
    S.canWrite s aWrite.raw.sender l p = true ∧
    (S.applyLaneStep s l aWrite).2.1.isAccept = false ∧
    aRec.raw.payload.isRecoveryOrFixedPath = true ∧
    (S.applyLaneStep s l aRec).2.1 = .accept

/-- W+8: Non-blocking failing index fold isolates staleness to its own index
    (Law 14): write succeeds, `idx1` becomes stale, sibling `idx2` stays fresh. -/
def Witness_StaleIndexIsolation (S : W1System) : Prop :=
  ∃ s l p idx1 idx2 aWrite,
    Reachable S s ∧
    idx1 ≠ idx2 ∧
    aWrite.raw.payload.isPurePartWrite p = true ∧
    S.indexIsStale s l p idx1 = false ∧
    S.indexIsStale s l p idx2 = false ∧
    let res := S.applyLaneStep s l aWrite
    res.2.1 = .accept ∧
    S.indexIsStale res.1 l p idx1 = true ∧
    S.indexIsStale res.1 l p idx2 = false

/-- W+9: Core stored reaction cause-stamping, replay deduplication, same-fiber
    execution, and authorized cross-part IFC release (Laws 41–42, 45 + A6). -/
def Witness_ReactionDedupAndIFCRelease (S : W1System) : Prop :=
  ∃ s s1 l rid trigger emitted c pSrc pDst rel,
    Reachable S s ∧
    pSrc ≠ pDst ∧
    trigger.raw.payload.targetPart? = some pSrc ∧
    rel ∈ S.activeReleases s ∧
    rel.srcPart = pSrc ∧ rel.dstPart = some pDst ∧
    S.canSee s (.person rel.grantor) l pSrc = true ∧
    S.hasPerm s rel.fromPerm = true ∧
    S.stepReaction s l rid trigger = (s1, some emitted) ∧
    emitted.cause = some c ∧
    emitted.raw.payload.targetPart? = some pDst ∧
    (S.stepReaction s1 l rid trigger).2 = none

/-- W+10: Per-(lane, part) blob hold isolation & replay invariance (Laws 46–48 + A7):
    identical bytes stored in `(l1, p1)` and `(l2, p2)`; erasing `(l1, p1)` removes
    it there while preserving `(l2, p2)`'s read and keeping `replayLane` identical. -/
def Witness_BlobIsolationAndReplay (S : W1System) : Prop :=
  ∃ s l1 p1 l2 p2 bytes u1 u2 caller,
    Reachable S s ∧
    (l1 ≠ l2 ∨ p1 ≠ p2) ∧
    S.canSee s u1 l1 p1 = true ∧
    S.canSee s u2 l2 p2 = true ∧
    let (s1, d1) := S.blobPut s l1 p1 bytes
    let (s2, d2) := S.blobPut s1 l2 p2 bytes
    d1 = d2 ∧
    S.blobRead s2 u1 l1 p1 d1 = some bytes ∧
    S.blobRead s2 u2 l2 p2 d1 = some bytes ∧
    let s3 := S.blobErase s2 caller l1 p1 d1
    S.blobRead s3 u1 l1 p1 d1 = none ∧
    S.blobRead s3 u2 l2 p2 d1 = some bytes ∧
    S.replayLane (S.laneActs s3 baseLane) l1 (S.laneActs s3 l1) (S.genesisCfg s3) =
      S.laneState s2 l1

/-- W+11: Erasable EmailVault preserves lane log replay (Law 48). -/
def Witness_EmailEraseAndReplay (S : W1System) : Prop :=
  ∃ s pid email l,
    Reachable S s ∧
    let s1 := S.emailStore s pid email
    S.emailRead s1 pid = some email ∧
    let s2 := S.emailErase s1 pid
    S.emailRead s2 pid = none ∧
    S.replayLane (S.laneActs s2 baseLane) l (S.laneActs s2 l) (S.genesisCfg s2) =
      S.laneState s l

/-- W+12: **Parametric Weighted-Governance Realizability** (defeats finite
    hardcoding and equal-weight over-constraining!): for EVERY finite list of
    distinct positive weights `ws` with `|ws| ≥ 3` and no single owner holding
    `≥ 50%` (`∀ x ∈ ws, 2 * x.2 < totalWeight ws`), there exists a threshold `T`
    and a reachable `baseLane` state realizing `(ws, T)` with `ValidGov true`. -/
def Witness_ParametricWeightedGov (S : W1System) : Prop :=
  ∀ ws : List (PersonId × Nat),
    (ws.map Prod.fst).Nodup →
    ws.length ≥ 3 →
    (∀ x ∈ ws, x.2 ≥ 1) →
    (∀ x ∈ ws, 2 * x.2 < totalWeight ws) →
    ∃ (s : S.State) (T : Nat),
      Reachable S s ∧
      (S.laneGov s baseLane).owners = ws ∧
      (S.laneGov s baseLane).threshold = T ∧
      ValidGov true (S.laneGov s baseLane)

/-! --- V2 HARDENED ANTI-STUB WITNESSES (`W+13..W+20`) --- -/

/-- W+13: **Live Cross-Lane Verifier Revocation & Non-Trivial `baseDepot` Replay**
    (kills no-op `revokeVerifier` and ignored `_baseDepot` in `replayLane`!).
    Under strict door causality (`basePt ≤ baseLen`):
    - `sAlt` (e.g. `s0` + harmless `heartbeat` on `baseLane`) has `vid` active at `aProbe.basePt`,
      so `aProbe` on `l ≠ baseLane` is **ACCEPTED**.
    - `s1` (`s0` + `revokeVerifier vid` on `baseLane`) has `vid` revoked at `aProbe.basePt`,
      so the exact same `aProbe` on `l ≠ baseLane` is **REFUSED**.
    - `replayLane` agrees with `laneState` AND distinguishes `sAlt`'s vs `s1`'s `baseDepot`
      on the identical causal `[aProbe]`! -/
def Witness_LiveVerifierRevocationAcrossLanes (S : W1System) : Prop :=
  ∃ s0 sAlt l vid aRev aProbe auth,
    Reachable S s0 ∧ Reachable S sAlt ∧
    l ≠ baseLane ∧
    aRev.basePt ≤ (S.laneLog s0 baseLane).length ∧
    aRev.raw.payload = .revokeVerifier vid ∧
    (S.applyLaneStep s0 baseLane aRev).2.1 = .accept ∧
    let s1 := (S.applyLaneStep s0 baseLane aRev).1
    S.genesisCfg sAlt = S.genesisCfg s1 ∧
    aProbe.basePt ≤ (S.laneLog sAlt baseLane).length ∧
    aProbe.basePt ≤ (S.laneLog s1 baseLane).length ∧
    aProbe.raw.auth = some auth ∧
    auth.verifier = vid ∧
    S.isActiveVerifier sAlt aProbe.basePt vid = true ∧
    S.isActiveVerifier s1 aProbe.basePt vid = false ∧
    (S.applyLaneStep sAlt l aProbe).2.1 = .accept ∧
    (S.applyLaneStep s1 l aProbe).2.1.isAccept = false ∧
    let s1After := (S.applyLaneStep s1 l aProbe).1
    S.replayLane (S.laneActs s1After baseLane) l (S.laneActs s1After l) (S.genesisCfg s1After) =
      S.laneState s1After l ∧
    S.replayLane (S.laneActs sAlt baseLane) l [aProbe] (S.genesisCfg sAlt) ≠
      S.replayLane (S.laneActs s1 baseLane) l [aProbe] (S.genesisCfg s1)

/-- W+14: **Live `delegateBaseRule`** (Law 22): `baseLane` owners delegate `part`
    to `delegate`, after which `delegate` executes `.updateBaseRules part ... false`
    with empty `voices` (`voiceWeight = 0 < threshold`) and succeeds! -/
def Witness_LiveDelegateBaseRule (S : W1System) : Prop :=
  ∃ s0 aDel aUpd part delegate voices rid prog,
    Reachable S s0 ∧
    aDel.raw.payload = .govAct (.delegateBaseRule part delegate) voices ∧
    (S.applyLaneStep s0 baseLane aDel).2.1 = .accept ∧
    let s1 := (S.applyLaneStep s0 baseLane aDel).1
    aUpd.raw.sender = delegate ∧
    aUpd.raw.payload = .govAct (.updateBaseRules part rid prog false) [] ∧
    voiceWeight (S.laneGov s1 baseLane) [] < (S.laneGov s1 baseLane).threshold ∧
    (S.applyLaneStep s1 baseLane aUpd).2.1 = .accept

/-- W+15: **VM-Driven Fact-Reading Reaction & Network `.callOutIntent` Release**
    (kills `emptyRd` and hardcoded-constant reaction stubs!).
    Two reachable states `sA, sB` with distinct written values `vA ≠ vB` in `pSrc`
    and an active `.toNetwork = true` `ReleaseSpec` cause `stepReaction` to emit
    committed `.callOutIntent` acts carrying DISTINCT digests `dA ≠ dB`! -/
def Witness_VMReactionReadsFactAndCallOut (S : W1System) : Prop :=
  ∃ sA sB l rid trigger pSrc e k vA vB rdA rdB sA' sB' emA emB dA dB rel u,
    Reachable S sA ∧ Reachable S sB ∧
    vA ≠ vB ∧
    trigger.raw.payload.targetPart? = some pSrc ∧
    S.readPart sA u l pSrc none = some rdA ∧ (e, k, .value vA) ∈ rdA.rows ∧
    S.readPart sB u l pSrc none = some rdB ∧ (e, k, .value vB) ∈ rdB.rows ∧
    rel ∈ S.activeReleases sA ∧ rel ∈ S.activeReleases sB ∧
    rel.srcPart = pSrc ∧ rel.toNetwork = true ∧
    S.canSee sA (.person rel.grantor) l pSrc = true ∧ S.hasPerm sA rel.fromPerm = true ∧
    S.canSee sB (.person rel.grantor) l pSrc = true ∧ S.hasPerm sB rel.fromPerm = true ∧
    S.stepReaction sA l rid trigger = (sA', some emA) ∧
    S.stepReaction sB l rid trigger = (sB', some emB) ∧
    emA.raw.payload = .callOutIntent pSrc dA ∧
    emB.raw.payload = .callOutIntent pSrc dB ∧
    dA ≠ dB ∧
    hasAcceptedIntent S sA' l emA.actId ∧
    hasAcceptedIntent S sB' l emB.actId

/-- W+16: **`[5,5,1,1], T=6` Silence Removal Weight+Threshold Projection**
    (kills stubs that only remove without projecting weights; by `Contradictions`
    `n4_5511_silence_no_threshold_exists`, no `T` exists for `[5,1,1]`, so genuine
    reweighting + threshold projection into `ValidGov true` is forced!). -/
def Witness_SilenceProject5511 (S : W1System) : Prop :=
  ∃ s0 sChal sAfter p0 p1 p2 p3 aChal aRem vChal projT vRem,
    Reachable S s0 ∧ Reachable S sChal ∧
    p0 ≠ p1 ∧ p0 ≠ p2 ∧ p0 ≠ p3 ∧ p1 ≠ p2 ∧ p1 ≠ p3 ∧ p2 ≠ p3 ∧
    (S.laneGov s0 baseLane).owners = [(p0, 5), (p1, 5), (p2, 1), (p3, 1)] ∧
    (S.laneGov s0 baseLane).threshold = 6 ∧
    (S.laneGov s0 baseLane).silence.enabled = true ∧
    aChal.raw.payload = .govAct (.challengeSilent p1) vChal ∧
    S.applyLaneStep s0 baseLane aChal = (sChal, .accept, (S.applyLaneStep s0 baseLane aChal).2.2) ∧
    aRem.time ≥ aChal.time + (S.laneGov s0 baseLane).silence.timeout ∧
    aRem.raw.payload = .govAct (.removeSilent p1 projT) vRem ∧
    S.applyLaneStep sChal baseLane aRem = (sAfter, .accept, (S.applyLaneStep sChal baseLane aRem).2.2) ∧
    isOwner (S.laneGov sAfter baseLane) p1 = false ∧
    ValidGov true (S.laneGov sAfter baseLane)

/-- W+17: **Non-Base Multi-Owner Realizability** (kills bans on non-genesis owners
    in non-base lanes!). -/
def Witness_NonBaseMultiOwner (S : W1System) : Prop :=
  ∃ s l p1 w1,
    Reachable S s ∧
    l ≠ baseLane ∧
    (S.laneGov s l).owners.length ≥ 2 ∧
    (p1, w1) ∈ (S.laneGov s l).owners ∧
    p1 ≠ (S.genesisCfg s).1 ∧
    ValidGov false (S.laneGov s l)

/-- W+18: **`putBlobRef` Proof-of-Possession & Digest Row Write** (kills unconditional
    no-op accepts on `.putBlobRef`!). Matching PoP (`d = pop`) succeeds and writes
    `.value (.digest d)` into `readPart`; mismatched PoP (`d ≠ dBad`) is refused. -/
def Witness_BlobRefPoPAndDigestRow (S : W1System) : Prop :=
  ∃ s l p e k d dBad u aGood aBad rd,
    Reachable S s ∧
    d ≠ dBad ∧
    S.canWrite s u l p = true ∧
    S.canSee s u l p = true ∧
    aGood.raw.sender = u ∧
    aBad.raw.sender = u ∧
    aGood.raw.payload = .putBlobRef p e k d d ∧
    aBad.raw.payload = .putBlobRef p e k d dBad ∧
    (S.applyLaneStep s l aGood).2.1 = .accept ∧
    S.readPart (S.applyLaneStep s l aGood).1 u l p none = some rd ∧
    (e, k, .value (.digest d)) ∈ rd.rows ∧
    (S.applyLaneStep s l aBad).2.1.isAccept = false

/-- W+19: **Live `baseLane` `globalRules` Refusing Non-Base Pure Part Write**
    (kills ignoring `BasePolicySlice.globalRules` on non-base lanes!).
    Under strict door causality (`basePt ≤ baseLen`): `aWrite` is ACCEPTED in
    `sAlt` (no rejecting global rule at `aWrite.basePt`) and REFUSED in `s1`
    (after `updateBaseRules` on `baseLane`), AND `replayLane` distinguishes
    `sAlt`'s vs `s1`'s `baseDepot` on `[aWrite]`! -/
def Witness_BaseGlobalRuleRefusesNonBaseWrite (S : W1System) : Prop :=
  ∃ s0 sAlt l p aRule aWrite rid prog voices,
    Reachable S s0 ∧ Reachable S sAlt ∧
    l ≠ baseLane ∧
    aWrite.raw.payload.isPurePartWrite p = true ∧
    aRule.basePt ≤ (S.laneLog s0 baseLane).length ∧
    aRule.raw.payload = .govAct (.updateBaseRules policyPart rid prog false) voices ∧
    (S.applyLaneStep s0 baseLane aRule).2.1 = .accept ∧
    let s1 := (S.applyLaneStep s0 baseLane aRule).1
    S.genesisCfg sAlt = S.genesisCfg s1 ∧
    aWrite.basePt ≤ (S.laneLog sAlt baseLane).length ∧
    aWrite.basePt ≤ (S.laneLog s1 baseLane).length ∧
    (S.applyLaneStep sAlt l aWrite).2.1 = .accept ∧
    (S.applyLaneStep s1 l aWrite).2.1.isAccept = false ∧
    let s2 := (S.applyLaneStep s1 l aWrite).1
    S.replayLane (S.laneActs s2 baseLane) l (S.laneActs s2 l) (S.genesisCfg s2) =
      S.laneState s2 l ∧
    S.replayLane (S.laneActs sAlt baseLane) l [aWrite] (S.genesisCfg sAlt) ≠
      S.replayLane (S.laneActs s1 baseLane) l [aWrite] (S.genesisCfg s1)

/-- W+20: **Live `optInSigLanes` Enforcement** (Law 32; kills permanent `[]`
    stub!). Enabling `setOptInSig l true` on `baseLane` turns `isOptInSigLane s1 l = true`,
    refuses an unsigned 5-act on `l` at causal `basePt`, and accepts the key-signed 5-act! -/
def Witness_OptInSigLaneEnforced (S : W1System) : Prop :=
  ∃ s0 l aOpt aUnsig aSig act voicesOpt pid sig,
    Reachable S s0 ∧
    l ≠ baseLane ∧
    aOpt.basePt ≤ (S.laneLog s0 baseLane).length ∧
    aOpt.raw.payload = .govAct (.setOptInSig l true) voicesOpt ∧
    (S.applyLaneStep s0 baseLane aOpt).2.1 = .accept ∧
    let s1 := (S.applyLaneStep s0 baseLane aOpt).1
    S.isOptInSigLane s1 l = true ∧
    act.isFiveOrCompound = true ∧
    aUnsig.raw.payload = .govAct act [(pid, none)] ∧
    aSig.raw.payload = .govAct act [(pid, some sig)] ∧
    aUnsig.basePt = aSig.basePt ∧
    aUnsig.basePt ≤ (S.laneLog s1 baseLane).length ∧
    (S.applyLaneStep s1 l aUnsig).2.1.isAccept = false ∧
    (S.applyLaneStep s1 l aSig).2.1 = .accept

/-- Complete Positive Realizability Suite (`W+1..W+20`). -/
structure AllWitnesses (S : W1System) : Prop where
  w_genesis_to_3_weighted              : Witness_GenesisTo3Weighted S
  w_multikey_one_voice                 : Witness_MultiKeyOneVoice S
  w_silence_recovery                   : Witness_SilenceRecovery S
  w_give_survives_borrow_cascades      : Witness_GiveSurvivesBorrowCascades S
  w_three_state_layer_hop              : Witness_ThreeStateLayerHop S
  w_replaces_ok_and_stale              : Witness_ReplacesOkAndStale S
  w_stored_rule_refuse                 : Witness_StoredRuleRefuse S
  w_stale_index_isolation              : Witness_StaleIndexIsolation S
  w_reaction_dedup_and_ifc_release     : Witness_ReactionDedupAndIFCRelease S
  w_blob_isolation_and_replay          : Witness_BlobIsolationAndReplay S
  w_email_erase_and_replay             : Witness_EmailEraseAndReplay S
  w_parametric_weighted_gov            : Witness_ParametricWeightedGov S
  -- V2 Hardened Anti-Stub Witnesses
  w_live_verifier_revocation_across_lanes : Witness_LiveVerifierRevocationAcrossLanes S
  w_live_delegate_base_rule            : Witness_LiveDelegateBaseRule S
  w_vm_reaction_reads_fact_and_callout : Witness_VMReactionReadsFactAndCallOut S
  w_silence_project_5511               : Witness_SilenceProject5511 S
  w_non_base_multi_owner               : Witness_NonBaseMultiOwner S
  w_blob_ref_pop_and_digest_row        : Witness_BlobRefPoPAndDigestRow S
  w_base_global_rule_refuses_non_base  : Witness_BaseGlobalRuleRefusesNonBaseWrite S
  w_opt_in_sig_lane_enforced           : Witness_OptInSigLaneEnforced S

/-! ===========================================================================
    PART 2 — ADVERSARIAL ATTACK IMMUNITY SUITE (`W-1..W-12`)
    =========================================================================== -/

/-- W-1: Sybil 2-step owner inflation blocked: a minority coalition (`< T`) cannot
    add Sybil owners or compound-rewrite governance to reach `T`. -/
def Attack_SybilOwnerInflation (S : W1System) : Prop :=
  ∀ s l a act voices,
    Reachable S s →
    a.raw.payload = .govAct act voices →
    act.isFiveOrCompound = true →
    voiceWeight (S.laneGov s l) (voices.map Prod.fst) < (S.laneGov s l).threshold →
    (S.applyLaneStep s l a).2.1.isAccept = false

/-- W-2: Multi-key solo coup blocked: in any reachable 2+ owner lane, a single
    owner presenting 2+ distinct keys cannot alone pass any of the 5 acts. -/
def Attack_MultiKeySoloCoup (S : W1System) : Prop :=
  ∀ s l a act pid sig1 sig2,
    Reachable S s →
    (S.laneGov s l).owners.length ≥ 2 →
    a.raw.payload = .govAct act [(pid, sig1), (pid, sig2)] →
    act.isFiveOrCompound = true →
    (S.applyLaneStep s l a).2.1.isAccept = false

/-- W-3: Borrow-to-give laundering blocked (Law 25 + A7). -/
def Attack_BorrowToGiveLaundering (S : W1System) : Prop :=
  ∀ s l a spec usedPid,
    Reachable S s →
    a.raw.payload = .grantPerm spec →
    a.raw.usedPerm = some usedPid →
    S.permKind s usedPid = some .borrow →
    spec.kind = .give →
    (S.applyLaneStep s l a).2.1.isAccept = false

/-- W-4: Borrow-ends-lender coup blocked (Law 25). -/
def Attack_BorrowEndsLender (S : W1System) : Prop :=
  ∀ s l a usedPid parPid,
    Reachable S s →
    a.raw.payload = .revokePerm parPid →
    a.raw.usedPerm = some usedPid →
    S.permKind s usedPid = some .borrow →
    S.permParent s usedPid = some parPid →
    (S.applyLaneStep s l a).2.1.isAccept = false

/-- W-5: Write-only `:replaces` and stored-rule oracle blocked (Law 13 + A4 + 39). -/
def Attack_WriteOnlyOracle (S : W1System) : Prop :=
  (∀ s l a p e k rv tid,
    Reachable S s →
    S.canSee s a.raw.sender l p = false →
    a.raw.payload = .writeFact p e k rv (some tid) →
    (S.applyLaneStep s l a).2.1.isAccept = false) ∧
  (∀ s l p a_sec a_probe,
    Reachable S s →
    S.canSee s a_probe.raw.sender l p = false →
    a_sec.raw.sender ≠ a_probe.raw.sender →
    a_sec.raw.usedPerm = none →
    a_probe.raw.usedPerm = none →
    a_sec.raw.payload.isPurePartWrite p = true →
    a_probe.raw.payload.isPurePartWrite p = true →
    (S.applyLaneStep (S.applyLaneStep s l a_sec).1 l a_probe).2.1 =
      (S.applyLaneStep s l a_probe).2.1)

/-- W-6: Cross-part quota probe blocked (Law 43 + A5). -/
def Attack_CrossPartQuotaProbe (S : W1System) : Prop :=
  ∀ s l pA pB aSec who,
    Reachable S s →
    pA ≠ pB →
    aSec.raw.payload.isPurePartWrite pB = true →
    S.partyCount (S.applyLaneStep s l aSec).1 who l pA = S.partyCount s who l pA

/-- W-7: Unreleased cross-part / network reaction leak blocked (Law 45 + A6). -/
def Attack_ReactionUnreleasedLeak (S : W1System) : Prop :=
  ∀ s l rid trigger emitted pSrc,
    Reachable S s →
    S.activeReleases s = [] →
    trigger.raw.payload.targetPart? = some pSrc →
    (S.stepReaction s l rid trigger).2 = some emitted →
    (match emitted.raw.payload with
     | .callOutIntent _ _ => False
     | payload =>
         match payload.targetPart? with
         | some pDst => pDst = pSrc
         | none      => True)

/-- W-8: Cross-part blob digest probe blocked without `canSee` (Law 46 + A7). -/
def Attack_CrossPartBlobProbe (S : W1System) : Prop :=
  ∀ s u l p d,
    Reachable S s →
    S.canSee s u l p = false →
    S.blobRead s u l p d = none

/-- W-9: Step-only RAM bomb blocked: exceeding `maxActBytes` with valid steps is
    always refused (Law 11 + Law 49). -/
def Attack_ByteLimitRamBomb (S : W1System) : Prop :=
  ∀ s l a,
    Reachable S s →
    a.raw.actSteps ≤ S.ceilings.maxActSteps →
    a.raw.actBytes > S.ceilings.maxActBytes →
    (S.applyLaneStep s l a).2.1.isAccept = false

/-- W-10: Cause-chain amplification bomb blocked (Law 44). -/
def Attack_CauseChainBomb (S : W1System) : Prop :=
  ∀ s l a c,
    Reachable S s →
    a.cause = some c →
    c.depth > S.ceilings.maxCauseDepth →
    (S.applyLaneStep s l a).2.1.isAccept = false

/-- W-11: **Unauthenticated `registerKey` Blocked** (V2): a sender who is neither
    `targetOwner` nor an owner of lane `l` cannot register a key for `targetOwner`. -/
def Attack_UnauthRegisterKey (S : W1System) : Prop :=
  ∀ s l a targetOwner k,
    Reachable S s →
    a.raw.payload = .registerKey targetOwner k →
    a.raw.sender ≠ .person targetOwner →
    partyIsOwner (S.laneGov s l) a.raw.sender = false →
    (S.applyLaneStep s l a).2.1.isAccept = false

/-- W-12: **Unchallenged or Premature `removeSilent` Blocked** (V2 / Law 21):
    Even when `silence.enabled = true`, `.removeSilent target projT` is REFUSED
    unless `target` has a mature, unanswered `challengeSilent` in `laneLog s l`
    with `a.time ≥ t_chal + timeout` and no intervening accepted act by `target`. -/
def Attack_UnchallengedOrEarlyRemoveSilent (S : W1System) : Prop :=
  ∀ s l a target projT voices,
    Reachable S s →
    a.raw.payload = .govAct (.removeSilent target projT) voices →
    ¬ hasMatureUnansweredChallenge (S.laneLog s l) target (S.laneGov s l).silence.timeout a.time →
    (S.applyLaneStep s l a).2.1.isAccept = false

/-- Complete Adversarial Attack Immunity Suite (`W-1..W-12`). -/
structure AllAntiAttacks (S : W1System) : Prop where
  a_sybil_2step_owner_inflation        : Attack_SybilOwnerInflation S
  a_multikey_solo_coup                 : Attack_MultiKeySoloCoup S
  a_borrow_to_give_laundering          : Attack_BorrowToGiveLaundering S
  a_borrow_ends_lender                 : Attack_BorrowEndsLender S
  a_write_only_oracle                  : Attack_WriteOnlyOracle S
  a_cross_part_quota_probe             : Attack_CrossPartQuotaProbe S
  a_reaction_unreleased_leak           : Attack_ReactionUnreleasedLeak S
  a_cross_part_blob_probe              : Attack_CrossPartBlobProbe S
  a_byte_limit_ram_bomb                : Attack_ByteLimitRamBomb S
  a_cause_chain_bomb                   : Attack_CauseChainBomb S
  -- V2 Hardened Anti-Attack Theorems
  a_unauth_register_key                : Attack_UnauthRegisterKey S
  a_unchallenged_or_early_remove_silent : Attack_UnchallengedOrEarlyRemoveSilent S

/-! ===========================================================================
    PART 3 — CONCRETE CANDIDATE SUBMISSION TYPE (`W1Candidate`)
    =========================================================================== -/

/-- The exact closed candidate type audited by `#judge_candidate`. -/
abbrev W1Candidate :=
  W1CandidateCore All51Laws AllWitnesses AllAntiAttacks lawByIdx

end Waist1.Courtroom
