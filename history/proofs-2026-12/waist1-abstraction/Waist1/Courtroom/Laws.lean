/-
  Waist1/Courtroom/Laws.lean
  -----------------------------------------------------------------------------
  Extensional formalization of ALL 51 Waist 1 laws (`proofs/LAWS.md`) over the
  candidate-independent observational interface `W1System`.

  Security/isolation laws (Laws 3, 9, 13, 35, 36, 37, 40, 44, 45) are stated
  extensionally via 2-trace observational non-interference rather than internal
  syntactic tags.

  Where literal `LAWS.md` has provable formal cracks (cf. `Waist1.Contradictions`),
  each minimal amendment is explicitly tagged `-- [PROPOSED AMENDMENT A1..A7]`.

  Zero `sorry`, zero custom axioms, Lean 4.36.0 (`Init`/`Std` only).
-/
import Waist1.Courtroom.Interface

namespace Waist1.Courtroom

/-! ### Helper Predicates for Extensional Law Statements -/

/-- List prefix relation `xs <+: ys`. -/
def IsPrefix {α : Type} (xs ys : List α) : Prop :=
  ∃ zs, ys = xs ++ zs

/-- Whether an act payload targets ONLY a single data part `p` (without changing
    governance, permissions, limits, or base policy). -/
def ActPayload.isPurePartWrite (p : PartId) : ActPayload → Bool
  | .writeFact p' _ _ _ _ => p' == p
  | _                     => false

/-- Whether an entry for `aid` exists in `log` and was refused. -/
def isRefusedIn (log : List LaneLogEntry) (aid : ActId) : Prop :=
  ∃ e ∈ log, e.act.actId = aid ∧ e.verdict.isAccept = false

/-- Whether `S` has a prior accepted `callOutIntent` with `actId = intentId`. -/
def hasAcceptedIntent (S : W1System) (s : S.State) (l : LaneId) (intentId : ActId) : Prop :=
  ∃ e ∈ S.laneLog s l,
    e.act.actId = intentId ∧
    e.verdict = .accept ∧
    match e.act.raw.payload with
    | .callOutIntent _ _ => true
    | _                  => false

/-- Whether a `Party` is a lane owner in `g`. -/
def partyIsOwner (g : GovState) : Party → Bool
  | .person pid => isOwner g pid
  | _           => false

/-- Check that every right in `rs` is currently held by `who` on `(l, p)`. -/
def holdsRights (S : W1System) (s : S.State) (who : Party)
    (l : LaneId) (p : PartId) (rs : List Right) : Prop :=
  ∀ r ∈ rs, match r with
    | .see   => S.canSee s who l p = true
    | .write => S.canWrite s who l p = true

/-! ===========================================================================
    SECTION A — THE RECORD (Laws 1–4)
    =========================================================================== -/

/-- **Law 1**: A line only grows. An act in a line is never erased across any
    reachable transition (the two erasable stores in Section I are beside the lines). -/
def Law_1 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l,
    (∀ a, IsPrefix (S.laneLog s l) (S.laneLog (S.applyLaneStep s l a).1 l)) ∧
    (∀ l2 a, l2 ≠ l → S.laneLog (S.applyLaneStep s l2 a).1 l = S.laneLog s l) ∧
    (∀ rid tr, IsPrefix (S.laneLog s l) (S.laneLog (S.stepReaction s l rid tr).1 l)) ∧
    (∀ l2 p b, S.laneLog (S.blobPut s l2 p b).1 l = S.laneLog s l) ∧
    (∀ u l2 p d, S.laneLog (S.blobErase s u l2 p d) l = S.laneLog s l) ∧
    (∀ p e, S.laneLog (S.emailStore s p e) l = S.laneLog s l) ∧
    (∀ p, S.laneLog (S.emailErase s p) l = S.laneLog s l)

/-- **Law 2**: Every act is judged once by the state before it and kept whether
    taken or refused. A refused act changes no semantic state (governance, limits,
    base point, permissions, or part reads). -/
def Law_2 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a,
    let res := S.applyLaneStep s l a
    let s' := res.1
    let v  := res.2.1
    let rc := res.2.2
    S.laneLog s' l = S.laneLog s l ++ [⟨a, v, rc⟩] ∧
    (v.isAccept = false →
      S.laneGov s' l = S.laneGov s l ∧
      S.laneLimits s' l = S.laneLimits s l ∧
      S.laneBasePt s' l = S.laneBasePt s l ∧
      (∀ u p, S.canSee s' u l p = S.canSee s u l p ∧
              S.canWrite s' u l p = S.canWrite s u l p) ∧
      (∀ pid, S.hasPerm s' pid = S.hasPerm s pid) ∧
      (∀ u p idx, S.readPart s' u l p idx = S.readPart s u l p idx))

/-- **Law 3**: Lanes have no order between them (steps on distinct non-base lanes
    commute), and a verdict reads only its own lane's past and the base's policy
    at the act's base point (2-state extensional non-interference). -/
def Law_3 (S : W1System) : Prop :=
  (∀ s, Reachable S s → ∀ l a,
    let loc := S.stepLaneLocal a.edition (S.laneState s l) (S.basePolicyAt s a.basePt) a
    let wrd := S.applyLaneStep s l a
    S.laneState wrd.1 l = loc.1 ∧ wrd.2.1 = loc.2.1 ∧ wrd.2.2 = loc.2.2) ∧
  (∀ s, Reachable S s → ∀ l1 l2 a1 a2,
    l1 ≠ l2 → l1 ≠ baseLane → l2 ≠ baseLane →
    let s12 := (S.applyLaneStep (S.applyLaneStep s l1 a1).1 l2 a2).1
    let s21 := (S.applyLaneStep (S.applyLaneStep s l2 a2).1 l1 a1).1
    S.laneState s12 l1 = S.laneState s21 l1 ∧
    S.laneState s12 l2 = S.laneState s21 l2 ∧
    S.laneLog s12 l1 = S.laneLog s21 l1 ∧
    S.laneLog s12 l2 = S.laneLog s21 l2) ∧
  (∀ s1 s2, Reachable S s1 → Reachable S s2 → ∀ l a,
    S.laneState s1 l = S.laneState s2 l →
    S.basePolicyAt s1 a.basePt = S.basePolicyAt s2 a.basePt →
    (S.applyLaneStep s1 l a).2 = (S.applyLaneStep s2 l a).2)

/-- **Law 4**: A second run of the gates over the depots alone gives the exact
    same lane tables (deterministic replay). -/
def Law_4 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l,
    S.replayLane (S.laneActs s baseLane) l (S.laneActs s l) (S.genesisCfg s) =
    S.laneState s l

/-! ===========================================================================
    SECTION B — JUDGING (Laws 5–10)
    =========================================================================== -/

/-- **Law 5**: Before the depot, the door stamps act id, time, rules edition, and
    base point. Maker's `:version` (`versionParts`) names only the act's list of
    parts and does not alter the four door stamps. -/
def Law_5 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l raw aid t ed tok,
    let sa := S.doorStamp s l raw aid t ed tok
    sa.actId = aid ∧ sa.time = t ∧ sa.edition = ed ∧ sa.raw = raw ∧
    ∀ vp',
      let sa' := S.doorStamp s l { raw with versionParts := vp' } aid t ed tok
      sa'.actId = sa.actId ∧ sa'.time = sa.time ∧
      sa'.edition = sa.edition ∧ sa'.basePt = sa.basePt

/-- **Law 6**: An old act keeps its answer when code changes; every shipped rules
    edition stays runnable and keeps its verdict for acts stamped with it even
    after newer editions land (under causal door base points). -/
def Law_6 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a_old a_new,
    a_old.basePt ≤ (S.laneLog s baseLane).length →
    a_new.edition > a_old.edition →
    let resOld := S.applyLaneStep s l a_old
    a_new.basePt ≤ (S.laneLog resOld.1 baseLane).length →
    let s2 := (S.applyLaneStep resOld.1 l a_new).1
    S.replayLane (S.laneActs s2 baseLane) l (S.laneActs s2 l) (S.genesisCfg s2) =
      S.laneState s2 l ∧
    (∃ e ∈ S.laneLog s2 l, e.act = a_old ∧ e.verdict = resOld.2.1)

/-- **Law 7** *(FP3)*: A lane's base point only moves forward. -/
def Law_7 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a,
    S.laneBasePt s l ≤ S.laneBasePt (S.applyLaneStep s l a).1 l

/-- **Law 8**: Sealed-world judging — anything from outside needed by a verdict
    enters as a sealed fact in a line or base policy slice; no verdict reads
    anything outside the lines. -/
def Law_8 (S : W1System) : Prop :=
  ∀ s1 s2, Reachable S s1 → Reachable S s2 → ∀ l a,
    S.laneState s1 l = S.laneState s2 l →
    S.basePolicyAt s1 a.basePt = S.basePolicyAt s2 a.basePt →
    (S.applyLaneStep s1 l a).2.1 = (S.applyLaneStep s2 l a).2.1

/-- **Law 9**: Base policy reaches every lane, and ONLY `policyPart` of `baseLane`
    is copied to tasks: writes to non-policy parts of `baseLane` never change
    `basePolicyAt` or verdicts on other lanes. -/
def Law_9 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ a p,
    p ≠ policyPart →
    a.raw.payload.isPurePartWrite p = true →
    let s' := (S.applyLaneStep s baseLane a).1
    ∀ bp, S.basePolicyAt s' bp = S.basePolicyAt s bp

/-- **Law 10** *(FP4)*:
    -- [PROPOSED AMENDMENT A7] Scoped to syntactic/monotone widening flag `widens`:
    A base change that widens what is accepted cannot be tried first on a live
    non-base lane (and is refused on `baseLane` when widening is disallowed). -/
def Law_10 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a part rid prog voices,
    a.raw.payload = .govAct (.updateBaseRules part rid prog true) voices →
    (l ≠ baseLane → (S.applyLaneStep s l a).2.1.isAccept = false) ∧
    (l = baseLane → (S.basePolicyAt s a.basePt).wideningAllowed = false →
      (S.applyLaneStep s l a).2.1.isAccept = false)

/-! ===========================================================================
    SECTION C — STORED CODE (Laws 11–15)
    =========================================================================== -/

/-- **Law 11**: Single small 16-op metered pure interpreter bounded in steps and
    bytes, no I/O, no BigDecimal literals (`VMOp` has none), positive op costs,
    and zero-budget non-empty programs halt cleanly (`ok = false`). -/
def Law_11 (S : W1System) : Prop :=
  (∀ ed site prog sb bb view,
    let res := S.runVM ed site prog sb bb view
    res.stepsUsed ≤ sb ∧ res.bytesUsed ≤ bb) ∧
  (∀ ed op, S.editionOpCost ed op ≥ 1) ∧
  (∀ ed site op rest bb view,
    (S.runVM ed site (op :: rest) 0 bb view).ok = false)

/-- **Law 12**: The same core interpreter executes all four sites: lane rules,
    index folds, sign-in verifiers, and stored reactions, deterministically. -/
def Law_12 (S : W1System) : Prop :=
  ∀ ed prog sb bb view,
    (S.runVM ed .laneRule prog sb bb view).stepsUsed ≤ sb ∧
    (S.runVM ed .indexFold prog sb bb view).stepsUsed ≤ sb ∧
    (S.runVM ed .signInVerifier prog sb bb view).stepsUsed ≤ sb ∧
    (S.runVM ed .storedReaction prog sb bb view).stepsUsed ≤ sb

/-- **Law 13** *(FP1)*:
    -- [PROPOSED AMENDMENT A4] Stored rule on `(a, p)` reads only
    `Obs(sender(a)) ∩ Obs(p)` (closing the write-only stored-rule oracle!).
    A stored rule can only refuse, never runs on recovery/fixed-path acts, and
    cannot leak secret facts outside `Obs(sender) ∩ Obs(p)` into a verdict. -/
def Law_13 (S : W1System) : Prop :=
  -- (a) Installing a lane rule never turns a fixed-gate refusal into acceptance
  --     and never blocks recovery/fixed-path acts.
  (∀ s, Reachable S s → ∀ l aRule rid p prog lperm a,
    aRule.raw.payload = .installCode .laneRule rid p prog lperm →
    let sWithRule := (S.applyLaneStep s l aRule).1
    ((S.applyLaneStep s l a).2.1.isAccept = false →
      (S.applyLaneStep sWithRule l a).2.1.isAccept = false) ∧
    (a.raw.payload.isRecoveryOrFixedPath = true →
      (S.applyLaneStep sWithRule l a).2.1 = (S.applyLaneStep s l a).2.1)) ∧
  -- (b) [A4] 2-trace non-interference: secret write outside `Obs(sender) ∩ Obs(p_rule)`
  --     cannot flip the verdict of a subsequent write on `p_rule` (for independent
  --     root-lenders when `p_sec = p_rule`, so per-part quota is not self-consumed).
  (∀ s, Reachable S s → ∀ l p_sec p_rule a_sec a,
    a_sec.raw.payload.isPurePartWrite p_sec = true →
    a.raw.payload.isPurePartWrite p_rule = true →
    (p_sec ≠ p_rule ∨
      (S.canSee s a.raw.sender l p_sec = false ∧
       a_sec.raw.sender ≠ a.raw.sender ∧
       a_sec.raw.usedPerm = none ∧
       a.raw.usedPerm = none)) →
    (match a.raw.payload with
      | .writeFact _ _ _ _ none => True
      | _                       => S.canSee s a.raw.sender l p_rule = false) →
    let sAfterSec := (S.applyLaneStep s l a_sec).1
    (S.applyLaneStep sAfterSec l a).2.1 = (S.applyLaneStep s l a).2.1)

/-- **Law 14** *(FP2)*: An index fold never refuses or delays a write; a fold
    that fails marks only its own `(lane, part, indexId)` stale; folds are per part. -/
def Law_14 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l aFold idxId p prog lperm,
    aFold.raw.payload = .installCode .indexFold idxId p prog lperm →
    let sWithFold := (S.applyLaneStep s l aFold).1
    (∀ a pW, a.raw.payload.isPurePartWrite pW = true →
      (S.applyLaneStep sWithFold l a).2.1 = (S.applyLaneStep s l a).2.1) ∧
    (∀ p2 idx2, (p2 ≠ p ∨ idx2 ≠ idxId) →
      S.indexIsStale sWithFold l p2 idx2 = S.indexIsStale s l p2 idx2)

/-- **Law 15**: The gate makes no calls out (pure `stepLaneLocal`); an external
    call is an intent act on a line, and a result-act requires a prior accepted
    intent on the same lane. -/
def Law_15 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a p intentId val,
    a.raw.payload = .callOutResult p intentId val →
    (S.applyLaneStep s l a).2.1 = .accept →
    hasAcceptedIntent S s l intentId

/-! ===========================================================================
    SECTION D — OWNERS — THE FIXED PATH (Laws 16–23)
    =========================================================================== -/

/-- **Law 16** *(FP5)*:
    -- [PROPOSED AMENDMENT A7] Genesis bootstraps the first base owner (`p0, k0`).
    Only a person (`PersonId`) is an owner; every non-genesis owner must have
    signed in first, and every `baseLane` owner must have a registered key. -/
def Law_16 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l pid w,
    (pid, w) ∈ (S.laneGov s l).owners →
    (l = baseLane → ∃ k, S.ownerHasKey s pid k = true) ∧
    (pid ≠ (S.genesisCfg s).1 → S.hasSignedIn s pid = true)

/-- **Law 17**:
    -- [PROPOSED AMENDMENT A1] Weighted voices (`w_i ≥ 1, T ≥ 1`) against `T`:
    The five owner acts and atomic compound gov transition pass ONLY when the
    deduplicated consenting owner weight reaches `T`. -/
def Law_17 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a act voices,
    a.raw.payload = .govAct act voices →
    act.isFiveOrCompound = true →
    (S.applyLaneStep s l a).2.1 = .accept →
    voiceWeight (S.laneGov s l) (voices.map Prod.fst) ≥ (S.laneGov s l).threshold

/-- **Law 18**:
    -- [PROPOSED AMENDMENT A1] Every reachable initialized governance state
    satisfies `ValidGov (l == baseLane)`:
    (1) remaining owners reach `T`; (2) with 2+ owners, none reaches `T` alone;
    (3) in `baseLane` with 3+ owners, every owner can be removed by the rest
    (Reading A: `W - w_i ≥ T`). -/
def Law_18 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l,
    (S.laneGov s l).owners ≠ [] →
    ValidGov (l == baseLane) (S.laneGov s l)

/-- **Law 19**:
    -- [PROPOSED AMENDMENT A3] No lane limit and no stored rule applies to the
    five owner acts OR the extended recovery path (silence, heartbeat, quorum
    limits, perm revoke, verifier revoke, key registration). -/
def Law_19 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l aLim lim voices a,
    aLim.raw.payload = .setLimits lim voices →
    a.raw.payload.isRecoveryOrFixedPath = true →
    let sLim := (S.applyLaneStep s l aLim).1
    (S.applyLaneStep s l a).2.1 = .accept →
    (S.applyLaneStep sLim l a).2.1 = .accept

/-- **Law 20**: Closing takes `T`; a closed lane refuses ordinary writes but
    stays readable (`readPart` succeeds for authorized readers); `baseLane`
    never closes. -/
def Law_20 (S : W1System) : Prop :=
  (∀ s, Reachable S s → (S.laneGov s baseLane).closed = false) ∧
  (∀ s, Reachable S s → ∀ l,
    (S.laneGov s l).closed = true →
    (∀ a p, a.raw.payload.isPurePartWrite p = true →
      (S.applyLaneStep s l a).2.1.isAccept = false) ∧
    (∀ u p idx, S.canSee s u l p = true → (S.readPart s u l p idx).isSome = true))

/-- **Law 21** *(FP6)*:
    -- [PROPOSED AMENDMENT A2] Silence timer is off by default at genesis;
    enabling/configuring it takes `T`; silence removal is accepted ONLY when
    enabled and lands in `ValidGov (l == baseLane)` via atomic `(T, w)` projection. -/
def Law_21 (S : W1System) : Prop :=
  (∀ p0 k0, (S.laneGov (S.deploy p0 k0) baseLane).silence.enabled = false) ∧
  (∀ s, Reachable S s → ∀ l a cfg voices,
    a.raw.payload = .govAct (.setSilence cfg) voices →
    (S.applyLaneStep s l a).2.1 = .accept →
    voiceWeight (S.laneGov s l) (voices.map Prod.fst) ≥ (S.laneGov s l).threshold) ∧
  (∀ s, Reachable S s → ∀ l a target projT voices,
    a.raw.payload = .govAct (.removeSilent target projT) voices →
    (S.applyLaneStep s l a).2.1 = .accept →
    (S.laneGov s l).silence.enabled = true ∧
    ValidGov (l == baseLane) (S.laneGov (S.applyLaneStep s l a).1 l))

/-- **Law 22**: Changing `baseLane`'s global rules takes `T` in `baseLane`, unless
    `baseLane`'s owners delegated that part to the sender. -/
def Law_22 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ a part rid prog w voices,
    a.raw.payload = .govAct (.updateBaseRules part rid prog w) voices →
    (S.applyLaneStep s baseLane a).2.1 = .accept →
    voiceWeight (S.laneGov s baseLane) (voices.map Prod.fst) ≥ (S.laneGov s baseLane).threshold ∨
    (part, a.raw.sender) ∈ (S.basePolicyAt s a.basePt).baseRuleDelegated

/-- **Law 23** *(FP9)*:
    -- [PROPOSED AMENDMENT A7] Deploy names `baseLane`'s first owner with her key;
    `Party.system` owns nothing and holds no permission (`see`/`write`/`hasPerm`). -/
def Law_23 (S : W1System) : Prop :=
  (∀ p0 k0,
    (S.laneGov (S.deploy p0 k0) baseLane).owners = [(p0, 1)] ∧
    (S.laneGov (S.deploy p0 k0) baseLane).threshold = 1 ∧
    S.ownerHasKey (S.deploy p0 k0) p0 k0 = true) ∧
  (∀ s, Reachable S s →
    (∀ pid, S.hasPerm s pid = true → S.permHolder s pid ≠ some .system) ∧
    (∀ l p, S.canSee s .system l p = false ∧ S.canWrite s .system l p = false))

/-! ===========================================================================
    SECTION E — PERMISSIONS (Laws 24–29)
    =========================================================================== -/

/-- **Law 24**: A permission comes only from someone who holds it; nobody raises
    her own standing. -/
def Law_24 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a spec,
    a.raw.payload = .grantPerm spec →
    (S.applyLaneStep s l a).2.1 = .accept →
    spec.giver = a.raw.sender ∧
    holdsRights S s spec.giver l spec.part spec.rights

/-- **Law 25**:
    -- [PROPOSED AMENDMENT A7] Borrowed permissions only narrow, are live-capped
    by what lenders hold now, fall when lender ends, cannot be laundered into
    `give`, and cannot end what they were lent from; agents/runs/reactions ONLY borrow. -/
def Law_25 (S : W1System) : Prop :=
  -- (a) Agents, runs, and reactions can ONLY receive `borrow`, never `give`.
  (∀ s, Reachable S s → ∀ l a spec,
    a.raw.payload = .grantPerm spec →
    spec.holder.isPerson = false →
    spec.kind = .give →
    (S.applyLaneStep s l a).2.1.isAccept = false) ∧
  -- (b) [A7] A borrower acting via a `borrow` perm cannot launder it into `give`.
  (∀ s, Reachable S s → ∀ l a spec usedPid,
    a.raw.payload = .grantPerm spec →
    a.raw.usedPerm = some usedPid →
    S.permKind s usedPid = some .borrow →
    spec.kind = .give →
    (S.applyLaneStep s l a).2.1.isAccept = false) ∧
  -- (c) Every standing `borrow` has a standing parent permission (falls with lender).
  (∀ s, Reachable S s → ∀ pid,
    S.hasPerm s pid = true →
    S.permKind s pid = some .borrow →
    ∃ par, S.permParent s pid = some par ∧ S.hasPerm s par = true) ∧
  -- (d) Nothing lent can revoke itself or the permission it was lent from.
  (∀ s, Reachable S s → ∀ l a usedPid targetPid,
    a.raw.payload = .revokePerm targetPid →
    a.raw.usedPerm = some usedPid →
    S.permKind s usedPid = some .borrow →
    (targetPid = usedPid ∨ S.permParent s usedPid = some targetPid) →
    (S.applyLaneStep s l a).2.1.isAccept = false)

/-- **Law 26**: A `give` to a person stands on its own (never ends merely because
    its giver's own permission ended), and every standing permission keeps the
    name of who gave it (`permGiver`). -/
def Law_26 (S : W1System) : Prop :=
  (∀ s, Reachable S s → ∀ pid,
    S.hasPerm s pid = true → (S.permGiver s pid).isSome = true) ∧
  (∀ s, Reachable S s → ∀ l a giverPid givePid p,
    a.raw.payload = .revokePerm giverPid →
    givePid ≠ giverPid →
    S.hasPerm s givePid = true →
    S.permKind s givePid = some .give →
    S.permHolder s givePid = some (.person p) →
    S.hasPerm (S.applyLaneStep s l a).1 givePid = true)

/-- **Law 27** *(FP7)*: Removing an owner ends her ownership only (does not revoke
    her standalone `give` permissions). -/
def Law_27 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a target givePid,
    (∃ voices, a.raw.payload = .govAct (.removeOwner target) voices ∨
      ∃ pt, a.raw.payload = .govAct (.removeSilent target pt) voices) →
    S.hasPerm s givePid = true →
    S.permKind s givePid = some .give →
    S.permHolder s givePid = some (.person target) →
    S.hasPerm (S.applyLaneStep s l a).1 givePid = true

/-- **Law 28**: Every owner can see permissions in her lane, and any single owner
    can end an ordinary permission in her lane. -/
def Law_28 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a ownerPid permId,
    a.raw.sender = .person ownerPid →
    a.raw.payload = .revokePerm permId →
    isOwner (S.laneGov s l) ownerPid = true →
    S.hasPerm s permId = true →
    S.permLane s permId = some l →
    a.cause = none →
    a.raw.usedPerm = none →
    (∀ auth, a.raw.auth = some auth → S.isActiveVerifier s a.basePt auth.verifier = true) →
    a.raw.actSteps ≤ S.ceilings.maxActSteps →
    a.raw.actBytes ≤ S.ceilings.maxActBytes →
    (l ∉ (S.basePolicyAt s a.basePt).optInSigLanes ∧ l ≠ baseLane) →
    let res := S.applyLaneStep s l a
    res.2.1 = .accept ∧ S.hasPerm res.1 permId = false

/-- **Law 29**: `see` and `write` are separate rights per part: granting `[.write]`
    does not imply `canSee`, and granting `[.see]` does not imply `canWrite`. -/
def Law_29 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a spec,
    a.raw.payload = .grantPerm spec →
    (S.applyLaneStep s l a).2.1 = .accept →
    (spec.rights = [.write] →
      S.canSee s spec.holder l spec.part = false →
      S.canSee (S.applyLaneStep s l a).1 spec.holder l spec.part = false) ∧
    (spec.rights = [.see] →
      S.canWrite s spec.holder l spec.part = false →
      S.canWrite (S.applyLaneStep s l a).1 spec.holder l spec.part = false)

/-! ===========================================================================
    SECTION F — IDENTITY (Laws 30–33)
    =========================================================================== -/

/-- **Law 30**: Sign-in verifier is stored code in `baseLane` run at the door as
    of `basePt`; revoking it ends what it established from that base point on. -/
def Law_30 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a auth,
    a.raw.auth = some auth →
    S.isActiveVerifier s a.basePt auth.verifier = false →
    (S.applyLaneStep s l a).2.1.isAccept = false

/-- **Law 31**: A provider's token or email never enters a line; only the sealed
    `AuthOutcome(person, verifier, basePt)` enters (`doorStamp` is invariant to
    raw token strings). -/
def Law_31 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l raw aid t ed tok1 tok2,
    S.doorStamp s l raw aid t ed tok1 = S.doorStamp s l raw aid t ed tok2

/-- **Law 32**: Fixed-code key signature (`crypto.verifySig`) is required for
    voices on `baseLane`'s fixed path and on opt-in lanes (read at `a.basePt`
    per Law 3); ordinary acts on non-opt-in lanes do not require a signature. -/
def Law_32 (S : W1System) : Prop :=
  (∀ s, Reachable S s → ∀ l a act voices,
    (l = baseLane ∨ l ∈ (S.basePolicyAt s a.basePt).optInSigLanes) →
    a.raw.payload = .govAct act voices →
    act.isFiveOrCompound = true →
    (S.applyLaneStep s l a).2.1 = .accept →
    ∃ pid sig, (pid, some sig) ∈ voices ∧
      (pid, sig.key) ∈ (S.basePolicyAt s a.basePt).registeredKeys ∧
      S.crypto.verifySig sig.key sig.payloadHash sig = true) ∧
  (∀ s, Reachable S s → ∀ l a p,
    l ≠ baseLane →
    l ∉ (S.basePolicyAt s a.basePt).optInSigLanes →
    a.raw.payload.isPurePartWrite p = true →
    (S.applyLaneStep s l a).2.1 =
      (S.applyLaneStep s l { a with raw := { a.raw with sig := none } }).2.1)

/-- **Law 33**: Keys belong to a person and weight belongs to the owner; several
    valid keys registered at `a.basePt` belonging to the same person count as
    ONE voice (never double-counted). -/
def Law_33 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a act pid s1 s2 rest,
    (pid, s1.key) ∈ (S.basePolicyAt s a.basePt).registeredKeys →
    (pid, s2.key) ∈ (S.basePolicyAt s a.basePt).registeredKeys →
    S.crypto.verifySig s1.key s1.payloadHash s1 = true →
    S.crypto.verifySig s2.key s2.payloadHash s2 = true →
    a.raw.payload = .govAct act ((pid, some s1) :: (pid, some s2) :: rest) →
    (S.applyLaneStep s l a).2.1 =
      (S.applyLaneStep s l
        { a with raw := { a.raw with payload := .govAct act ((pid, some s1) :: rest) } }).2.1

/-! ===========================================================================
    SECTION G — PARTS AND READING (Laws 34–40)
    =========================================================================== -/

/-- **Law 34**: A fact sits at `[lane, part, entity, key]`; a lane is the single
    order and a part is the unit of audience (`readPart` is part-scoped). -/
def Law_34 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a p1 p2 u idx,
    p1 ≠ p2 →
    a.raw.payload.isPurePartWrite p1 = true →
    S.readPart (S.applyLaneStep s l a).1 u l p2 idx = S.readPart s u l p2 idx

/-- **Law 35**: A part is read whole (all it ever said up to query point), and
    any two readers with the same clearance see the exact same `ObservableRead`. -/
def Law_35 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l p u1 u2 idx,
    S.canSee s u1 l p = true →
    S.canSee s u2 l p = true →
    (∀ par, S.parentLayer s l = some par →
      S.canSee s u1 par p = S.canSee s u2 par p) →
    S.readPart s u1 l p idx = S.readPart s u2 l p idx

/-- **Law 36**: Every lane-wide observable number (stamps, counts, limits,
    indexes, receipts) is per-part or hidden — 2-trace non-interference across
    unauthorized parts. -/
def Law_36 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l u p_sec p_pub a_sec idx idxId,
    p_sec ≠ p_pub →
    S.canSee s u l p_sec = false →
    a_sec.raw.payload.isPurePartWrite p_sec = true →
    let s' := (S.applyLaneStep s l a_sec).1
    S.readPart s' u l p_pub idx = S.readPart s u l p_pub idx ∧
    S.partyCount s' u l p_pub = S.partyCount s u l p_pub ∧
    S.indexIsStale s' l p_pub idxId = S.indexIsStale s l p_pub idxId

/-- **Law 37**:
    -- [PROPOSED AMENDMENT A7] Read-time layer resolution:
    The store serves a part ONLY to those with `canSee` at every hop through
    `parentLayer` and at any past point `atIdx`. -/
def Law_37 (S : W1System) : Prop :=
  (∀ s, Reachable S s → ∀ u l p idx,
    (S.readPart s u l p idx).isSome = true → S.canSee s u l p = true) ∧
  (∀ s, Reachable S s → ∀ u l par p a_par idx,
    S.parentLayer s l = some par →
    S.canSee s u par p = false →
    a_par.raw.payload.isPurePartWrite p = true →
    S.readPart (S.applyLaneStep s par a_par).1 u l p idx = S.readPart s u l p idx)

/-- **Law 38**:
    -- [PROPOSED AMENDMENT A7] Three-state fact row (`value`, `hide`, `inherit`)
    resolved at read time using left-regular overlay semantics (`RowVal.over`). -/
def Law_38 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ u l par p e k a_par v_par,
    S.parentLayer s l = some par →
    S.canSee s u l p = true →
    S.canSee s u par p = true →
    a_par.raw.payload = .writeFact p e k (.value v_par) none →
    (∃ rd, S.readPart s u l p none = some rd ∧ (e, k, .hide) ∈ rd.rows) →
    ∃ rd', S.readPart (S.applyLaneStep s par a_par).1 u l p none = some rd' ∧
      (e, k, .hide) ∈ rd'.rows

/-- **Law 39**: `:replaces` is optional and requires `canSee`; with `:replaces`,
    a stale write is refused; without it, both writes are kept; `:based-on` is
    kept on every accepted act and returned by `readPart`. -/
def Law_39 (S : W1System) : Prop :=
  -- (a) `:replaces` requires `canSee` (closes write-only `:replaces` oracle!).
  (∀ s, Reachable S s → ∀ l a p e k rv targetId,
    a.raw.payload = .writeFact p e k rv (some targetId) →
    S.canSee s a.raw.sender l p = false →
    (S.applyLaneStep s l a).2.1.isAccept = false) ∧
  -- (b) `:based-on` is preserved on every accepted write and returned in `readPart`.
  (∀ s, Reachable S s → ∀ l a p e k rv rep u,
    a.raw.payload = .writeFact p e k rv rep →
    (S.applyLaneStep s l a).2.1 = .accept →
    let s' := (S.applyLaneStep s l a).1
    S.canSee s' u l p = true →
    ∃ rd, S.readPart s' u l p none = some rd ∧ (a.actId, a.raw.basedOn) ∈ rd.basedOns)

/-- **Law 40**: A refused act is read ONLY by its sender and the lane's owners;
    her receipt reveals no hidden-part count (2-trace non-interference). -/
def Law_40 (S : W1System) : Prop :=
  (∀ s, Reachable S s → ∀ u l aid rcpt,
    S.readRefused s u l aid = some rcpt →
    u = rcpt.sender ∨ partyIsOwner (S.laneGov s l) u = true) ∧
  (∀ s, Reachable S s → ∀ l p_sec p_pub a_sec a_u,
    p_sec ≠ p_pub →
    S.canSee s a_u.raw.sender l p_sec = false →
    a_sec.raw.payload.isPurePartWrite p_sec = true →
    a_u.raw.payload.isPurePartWrite p_pub = true →
    let sAfterSec := (S.applyLaneStep s l a_sec).1
    (S.applyLaneStep s l a_u).2.1.isAccept = false →
    (S.applyLaneStep sAfterSec l a_u).2.2 = (S.applyLaneStep s l a_u).2.2)

/-! ===========================================================================
    SECTION H — REACTIONS (Laws 41–45)
    =========================================================================== -/

/-- **Law 41**: Reactions run outside (as borrowed `agent`/`run` parties) and
    inside (core `stepReaction` emitting acts stamped with `Party.reaction`). -/
def Law_41 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l rid trigger emitted,
    (S.stepReaction s l rid trigger).2 = some emitted →
    emitted.raw.sender = .reaction rid

/-- **Law 42**: A stored reaction is lent to and falls with its lender; the core
    stamps `cause` so replay never fires it twice; a person's own acts carry no
    cause (`cause = none`). -/
def Law_42 (S : W1System) : Prop :=
  -- (a) Emitted reaction acts carry `cause = some c` with matching trigger/rid,
  --     and a second run on the same `(rid, trigger)` does NOT re-fire.
  (∀ s, Reachable S s → ∀ l rid trigger s1 emitted,
    S.stepReaction s l rid trigger = (s1, some emitted) →
    (∃ c, emitted.cause = some c ∧ c.triggerActId = trigger.actId ∧ c.reactionId = rid) ∧
    (S.stepReaction s1 l rid trigger).2 = none) ∧
  -- (b) A person's own accepted acts carry no cause stamp.
  (∀ s, Reachable S s → ∀ l a pid,
    a.raw.sender = .person pid →
    (S.applyLaneStep s l a).2.1 = .accept →
    a.cause = none) ∧
  -- (c) Reaction borrowing falls when lender perm ends.
  (∀ s, Reachable S s → ∀ l rid trigger emitted pid,
    (S.stepReaction s l rid trigger).2 = some emitted →
    emitted.raw.usedPerm = some pid →
    S.hasPerm s pid = true)

/-- **Law 43**:
    -- [PROPOSED AMENDMENT A5] Uniform per-(root-lender, part) accounting across
    all parties (person, agent, run, stored reaction), with lender answering for
    borrowers and strict isolation across parts. -/
def Law_43 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a p1 p2 who,
    p1 ≠ p2 →
    a.raw.payload.isPurePartWrite p1 = true →
    S.partyCount (S.applyLaneStep s l a).1 who l p2 = S.partyCount s who l p2

/-- **Law 44**: Cause chains obey a maximum depth (`ceilings.maxCauseDepth`), and
    no shared pool exists that one party can drain for another (2-trace
    non-interference across distinct root-lenders). -/
def Law_44 (S : W1System) : Prop :=
  (∀ s, Reachable S s → ∀ l rid trigger emitted c,
    (S.stepReaction s l rid trigger).2 = some emitted →
    emitted.cause = some c →
    c.depth ≤ S.ceilings.maxCauseDepth) ∧
  (∀ s, Reachable S s → ∀ l a c,
    a.cause = some c →
    c.depth > S.ceilings.maxCauseDepth →
    (S.applyLaneStep s l a).2.1.isAccept = false) ∧
  (∀ s, Reachable S s → ∀ l p_a p_b (a_other a_me : StampedAct),
    a_other.raw.sender ≠ a_me.raw.sender →
    p_a ≠ p_b →
    a_other.raw.payload.isPurePartWrite p_a = true →
    a_me.raw.payload.isPurePartWrite p_b = true →
    let sAfterOther := (S.applyLaneStep s l a_other).1
    S.partyCount sAfterOther a_me.raw.sender l p_b = S.partyCount s a_me.raw.sender l p_b)

/-- **Law 45**:
    -- [PROPOSED AMENDMENT A6] Stored code run by the core writes without release
    ONLY to the same fiber `(l, p_src)` (closing dynamic audience drift!).
    Cross-part writes or network `callOutIntent` require an active `Borrow`-rooted
    `ReleaseSpec` from a person holding `see(p_src)`. A person is NEVER held back. -/
def Law_45 (S : W1System) : Prop :=
  (∀ s, Reachable S s → ∀ l rid trigger emitted,
    (S.stepReaction s l rid trigger).2 = some emitted →
    match trigger.raw.payload.targetPart?, emitted.raw.payload with
    | some p_src, .callOutIntent _ _ =>
        ∃ rel ∈ S.activeReleases s,
          rel.srcPart = p_src ∧ rel.toNetwork = true ∧
          S.canSee s (.person rel.grantor) l p_src = true ∧
          S.hasPerm s rel.fromPerm = true
    | some p_src, payload =>
        match payload.targetPart? with
        | some p_dst =>
            p_dst = p_src ∨
            ∃ rel ∈ S.activeReleases s,
              rel.srcPart = p_src ∧ rel.dstPart = some p_dst ∧
              S.canSee s (.person rel.grantor) l p_src = true ∧
              S.hasPerm s rel.fromPerm = true
        | none => True
    | none, _ => True) ∧
  (∀ s, Reachable S s → ∀ l a aRel pid p e k rv rel,
    a.raw.sender = .person pid →
    a.raw.payload = .writeFact p e k rv none →
    aRel.raw.payload = .grantRelease rel →
    -- A person is never held back by IFC: granting a release cannot unlock
    -- (or alter) a person's own direct write verdict.
    (S.applyLaneStep (S.applyLaneStep s l aRel).1 l a).2.1 =
      (S.applyLaneStep s l a).2.1)

/-! ===========================================================================
    SECTION I — BESIDE THE LINES (Laws 46–48)
    =========================================================================== -/

/-- **Law 46**:
    -- [PROPOSED AMENDMENT A7] Per-`(lane, part)` holds with Proof-of-Possession:
    Bytes live beside the line (`blobPut` returns `crypto.hashBytes bytes`);
    reading bytes requires `canSee` on `(lane, part)`. -/
def Law_46 (S : W1System) : Prop :=
  (∀ s, Reachable S s → ∀ l p b,
    (S.blobPut s l p b).2 = S.crypto.hashBytes b) ∧
  (∀ s, Reachable S s → ∀ u l p d,
    (S.blobRead s u l p d).isSome = true → S.canSee s u l p = true)

/-- **Law 47**:
    -- [PROPOSED AMENDMENT A7] Writer or lane owners can erase a `(lane, part)`
    blob hold; the digest stays in `laneLog`, and erasing `(l1, p1)` NEVER removes
    another `(l2, p2)` hold on the same digest. -/
def Law_47 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ caller l1 p1 l2 p2 d u,
    (l1 ≠ l2 ∨ p1 ≠ p2) →
    let s' := S.blobErase s caller l1 p1 d
    S.laneLog s' l1 = S.laneLog s l1 ∧
    S.blobRead s' u l2 p2 d = S.blobRead s u l2 p2 d

/-- **Law 48**: Exactly two exterior stores can erase (`BlobStore` and
    `EmailVault`); nothing in `laneLog` can be erased, and erasing either
    exterior store preserves deterministic `replayLane` (Law 4). -/
def Law_48 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l,
    (∀ caller l2 p2 d,
      let s' := S.blobErase s caller l2 p2 d
      S.laneLog s' l = S.laneLog s l ∧
      S.replayLane (S.laneActs s' baseLane) l (S.laneActs s' l) (S.genesisCfg s') =
        S.laneState s l) ∧
    (∀ pid,
      let s' := S.emailErase s pid
      S.laneLog s' l = S.laneLog s l ∧
      S.replayLane (S.laneActs s' baseLane) l (S.laneActs s' l) (S.genesisCfg s') =
        S.laneState s l)

/-! ===========================================================================
    SECTION J — LIMITS (Laws 49–51)
    =========================================================================== -/

/-- **Law 49**: The compiled code holds hard ceilings on one act (steps & bytes)
    and one turn. -/
def Law_49 (S : W1System) : Prop :=
  ∀ s, Reachable S s → ∀ l a,
    (a.raw.actSteps > S.ceilings.maxActSteps ∨ a.raw.actBytes > S.ceilings.maxActBytes) →
    (S.applyLaneStep s l a).2.1.isAccept = false

/-- **Law 50** *(FP8)*:
    -- [PROPOSED AMENDMENT A3, A5] Lane owners set `laneLimits` by quorum `T`
    (preventing single-owner limit=0 bricking!), capped by `basePolicyAt.capLimits`,
    and isolated per `(root-lender, part)`. -/
def Law_50 (S : W1System) : Prop :=
  (∀ s, Reachable S s → ∀ l a lim voices,
    a.raw.payload = .setLimits lim voices →
    (S.applyLaneStep s l a).2.1 = .accept →
    voiceWeight (S.laneGov s l) (voices.map Prod.fst) ≥ (S.laneGov s l).threshold ∧
    lim.le (S.basePolicyAt s a.basePt).capLimits) ∧
  (∀ s, Reachable S s → ∀ l,
    (S.laneLimits s l).le (S.basePolicyAt s (S.laneBasePt s l)).capLimits)

/-- **Law 51**: The code holds NO lifetime total for a lane: verdicts do not
    depend on cumulative historical log length when per-act/per-turn state agrees. -/
def Law_51 (S : W1System) : Prop :=
  ∀ s1 s2, Reachable S s1 → Reachable S s2 → ∀ l a,
    S.laneState s1 l = S.laneState s2 l →
    S.basePolicyAt s1 a.basePt = S.basePolicyAt s2 a.basePt →
    (S.laneLog s1 l).length ≠ (S.laneLog s2 l).length →
    (S.applyLaneStep s1 l a).2.1 = (S.applyLaneStep s2 l a).2.1

/-! ===========================================================================
    INDEXED DISPATCH & CLOSED 51-LAW BUNDLE
    =========================================================================== -/

/-- Exact 0-indexed dispatch (`0 ↦ Law_1`, ..., `50 ↦ Law_51`). -/
def lawByIdx (i : Fin 51) (S : W1System) : Prop :=
  match i.val with
  | 0  => Law_1 S  | 1  => Law_2 S  | 2  => Law_3 S  | 3  => Law_4 S  | 4  => Law_5 S
  | 5  => Law_6 S  | 6  => Law_7 S  | 7  => Law_8 S  | 8  => Law_9 S  | 9  => Law_10 S
  | 10 => Law_11 S | 11 => Law_12 S | 12 => Law_13 S | 13 => Law_14 S | 14 => Law_15 S
  | 15 => Law_16 S | 16 => Law_17 S | 17 => Law_18 S | 18 => Law_19 S | 19 => Law_20 S
  | 20 => Law_21 S | 21 => Law_22 S | 22 => Law_23 S | 23 => Law_24 S | 24 => Law_25 S
  | 25 => Law_26 S | 26 => Law_27 S | 27 => Law_28 S | 28 => Law_29 S | 29 => Law_30 S
  | 30 => Law_31 S | 31 => Law_32 S | 32 => Law_33 S | 33 => Law_34 S | 34 => Law_35 S
  | 35 => Law_36 S | 36 => Law_37 S | 37 => Law_38 S | 38 => Law_39 S | 39 => Law_40 S
  | 40 => Law_41 S | 41 => Law_42 S | 42 => Law_43 S | 43 => Law_44 S | 44 => Law_45 S
  | 45 => Law_46 S | 46 => Law_47 S | 47 => Law_48 S | 48 => Law_49 S | 49 => Law_50 S
  | _  => Law_51 S

/-- Tags the 9 final-pass (FP) laws in `LAWS.md` (7, 10, 13, 14, 16, 21, 23, 27, 50)
    for standardized perturbation resilience tracking. -/
def isFPLaw (i : Fin 51) : Bool :=
  match i.val + 1 with
  | 7 | 10 | 13 | 14 | 16 | 21 | 23 | 27 | 50 => true
  | _ => false

/-- Closed 51-law proof record required of every candidate (zero extra hypotheses!). -/
structure All51Laws (S : W1System) : Prop where
  law_1  : Law_1 S
  law_2  : Law_2 S
  law_3  : Law_3 S
  law_4  : Law_4 S
  law_5  : Law_5 S
  law_6  : Law_6 S
  law_7  : Law_7 S
  law_8  : Law_8 S
  law_9  : Law_9 S
  law_10 : Law_10 S
  law_11 : Law_11 S
  law_12 : Law_12 S
  law_13 : Law_13 S
  law_14 : Law_14 S
  law_15 : Law_15 S
  law_16 : Law_16 S
  law_17 : Law_17 S
  law_18 : Law_18 S
  law_19 : Law_19 S
  law_20 : Law_20 S
  law_21 : Law_21 S
  law_22 : Law_22 S
  law_23 : Law_23 S
  law_24 : Law_24 S
  law_25 : Law_25 S
  law_26 : Law_26 S
  law_27 : Law_27 S
  law_28 : Law_28 S
  law_29 : Law_29 S
  law_30 : Law_30 S
  law_31 : Law_31 S
  law_32 : Law_32 S
  law_33 : Law_33 S
  law_34 : Law_34 S
  law_35 : Law_35 S
  law_36 : Law_36 S
  law_37 : Law_37 S
  law_38 : Law_38 S
  law_39 : Law_39 S
  law_40 : Law_40 S
  law_41 : Law_41 S
  law_42 : Law_42 S
  law_43 : Law_43 S
  law_44 : Law_44 S
  law_45 : Law_45 S
  law_46 : Law_46 S
  law_47 : Law_47 S
  law_48 : Law_48 S
  law_49 : Law_49 S
  law_50 : Law_50 S
  law_51 : Law_51 S

end Waist1.Courtroom
