/-
  SoftlandWaist.Waist1.Budgets
  ----------------------------
  Waist-1 Line 7 S4 Quiescence, Conserved Branching Cascade Budgets, Wakeup Taint,
  Human Non-Taint, and Negative Counterexample Theorems.

  Key proved guarantees:
  1. Single Waist-1 Wakeup Dispatcher splitting `parent_budget - 1` across lane-authorized
     watchers into sealed single-fire `WakeToken`s (`sum(child_budgets) ≤ parent_budget - 1`,
     unregistered watchers get `budget = 0`, rolling rate windows pace ONLY and never mint
     cascade budget):
     - Exact Lyapunov potential `Φ(s) = automatedActs + sumBudgets(pending)` is non-increasing.
     - `s4_quiescence_bound`: EVERY reachable trace from an external trigger of initial budget `B`
       executes at most `B` automated acts (`automatedActs ≤ B`), even under cyclic adversarial
       watch graphs and arbitrarily many rolling rate window ticks!
     - `s4_guaranteed_termination_within_B_fires`: strictly at most `B` automated fires occur.
     - `single_fire_replay_impossible` & `unregistered_watcher_terminal`.
  2. Wakeup taint & Human non-taint:
     - `human_never_tainted`: humans are never tainted and authorize explicit `ReleaseGrant`s.
     - `automated_wakeup_taint_blocks_private_to_public_leak`: an automated agent woken on a
       private part cannot write to a public part without an explicit authorized `ReleaseGrant`.
     - `stateless_reaction_starts_clean_on_public_wake`: per-turn stateless reaction scoping.
  3. Two explicit NEGATIVE counterexample theorems:
     - `uncoordinated_watchers_exponential_amplification`: depth-only uncoordinated watchers
       with fanout `k ≥ 2` amplify exponentially (`≥ k^d`; `k=10, d=8` yields `111,111,111 > 10^8`
       automated acts from 1 trigger!).
     - `rolling_window_budget_refill_nontermination`: if rolling rate windows mint cascade
       budget (`+1`), a single `B = 1` external trigger executes `> N` automated acts for EVERY `N`.
-/

import SoftlandWaist.Waist1.Types
import SoftlandWaist.Waist1.ReadSlice

namespace SoftlandWaist.Waist1

/-! ## §1. Sealed Single-Fire `WakeToken` & Single Waist-1 Wakeup Dispatcher -/

/-- Sealed single-fire wakeup token minted by Waist 1's single Wakeup Dispatcher. -/
structure WakeToken where
  tokenId       : String
  triggerId     : String
  sourceLane    : LaneId
  sourcePart    : PartId
  targetWatcher : PrincipalId
  budget        : Nat
  hopDepth      : Nat
  taint         : List (LaneId × PartId)
  opSeal        : OperatorSeal
deriving DecidableEq, Repr, BEq, Inhabited

/-- Total cascade budget currently held by a list of pending `WakeToken`s. -/
def sumBudgets : List WakeToken → Nat
  | []      => 0
  | t :: ts => t.budget + sumBudgets ts

theorem sumBudgets_append (xs ys : List WakeToken) :
    sumBudgets (xs ++ ys) = sumBudgets xs + sumBudgets ys := by
  induction xs with
  | nil => simp [sumBudgets]
  | cons hd tl ih =>
      simp only [List.cons_append, sumBudgets, ih]
      omega

/-- State of one external trigger's reactive cascade under Waist 1's Wakeup Dispatcher. -/
structure CascadeState where
  triggerId           : String
  consumedIds         : List String
  pending             : List WakeToken
  automatedActs       : Nat
  authorizedWatcher   : LaneId → PrincipalId → Bool
  rateTokensAvailable : Nat

/-- Conservation potential (Lyapunov invariant): executed automated acts + remaining pending budget. -/
def cascadePotential (s : CascadeState) : Nat :=
  s.automatedActs + sumBudgets s.pending

/-- Single-step Waist-1 Wakeup Dispatcher transition relation:
    - `fireToken`: consumes one unconsumed sealed token `t` with `t.budget ≥ 1`, increments
      `automatedActs` by 1, and splits `t.budget - 1` across `children` (`sumBudgets children ≤ t.budget - 1`),
      giving `budget = 0` to any unregistered watcher and propagating wakeup taint.
    - `rollingRateWindowTick`: refills rolling rate pacing tokens WITHOUT touching `pending`
      or minting cascade budget! -/
inductive DispatcherStep [SigVerifier PubKey Digest Sig] (dispatcherKey : PubKey) :
    CascadeState → CascadeState → Prop where
  | fireToken {s : CascadeState} {pre post children : List WakeToken} {t : WakeToken}
      (hsplit : s.pending = pre ++ [t] ++ post)
      (hsealKey : t.opSeal.opPubKey = dispatcherKey)
      (hsealVer : SigVerifier.verify dispatcherKey t.opSeal.payloadDigest t.opSeal.sig = true)
      (hfresh : t.tokenId ∉ s.consumedIds)
      (hbud : t.budget ≥ 1)
      (hrate : s.rateTokensAvailable ≥ 1)
      (hconserve : sumBudgets children ≤ t.budget - 1)
      (hunregZero : ∀ c ∈ children, s.authorizedWatcher c.sourceLane c.targetWatcher = false → c.budget = 0)
      (htaintProp : ∀ c ∈ children,
        (c.sourceLane, c.sourcePart) ∈ c.taint ∧ (∀ src ∈ t.taint, src ∈ c.taint)) :
      DispatcherStep dispatcherKey s
        { s with
          consumedIds         := t.tokenId :: s.consumedIds
          pending             := pre ++ post ++ children
          automatedActs       := s.automatedActs + 1
          rateTokensAvailable := s.rateTokensAvailable - 1 }
  | rollingRateWindowTick {s : CascadeState} (refill : Nat) :
      DispatcherStep dispatcherKey s
        { s with rateTokensAvailable := s.rateTokensAvailable + refill }

/-- Multi-step reachable cascade trace tracking exact number of `fireToken` executions. -/
inductive DispatcherTrace [SigVerifier PubKey Digest Sig] (dispatcherKey : PubKey) :
    Nat → CascadeState → CascadeState → Prop where
  | refl (s : CascadeState) : DispatcherTrace dispatcherKey 0 s s
  | stepFire {k : Nat} {s1 s2 s3 : CascadeState}
      (hstep : DispatcherStep dispatcherKey s1 s2)
      (hacts : s2.automatedActs = s1.automatedActs + 1)
      (hrest : DispatcherTrace dispatcherKey k s2 s3) :
      DispatcherTrace dispatcherKey (k + 1) s1 s3
  | stepTick {k : Nat} {s1 s2 s3 : CascadeState}
      (hstep : DispatcherStep dispatcherKey s1 s2)
      (hacts : s2.automatedActs = s1.automatedActs)
      (hrest : DispatcherTrace dispatcherKey k s2 s3) :
      DispatcherTrace dispatcherKey k s1 s3

/-! ## §2. S4 Quiescence Proofs -/

/-- **Potential Conservation & Strict Pending-Budget Decrease:**
    Every `DispatcherStep` satisfies `cascadePotential s' ≤ cascadePotential s`, and
    every `fireToken` strictly decreases `sumBudgets pending` by at least 1! -/
theorem dispatcherStep_conserves_potential [SigVerifier PubKey Digest Sig]
    (dispatcherKey : PubKey) {s s' : CascadeState}
    (hstep : DispatcherStep dispatcherKey s s') :
    cascadePotential s' ≤ cascadePotential s ∧
    (s'.automatedActs = s.automatedActs + 1 → sumBudgets s'.pending < sumBudgets s.pending) := by
  cases hstep with
  | @fireToken pre post children t hsplit _ _ _ hbud _ hconserve _ _ =>
      have hpend_s : sumBudgets s.pending = sumBudgets pre + t.budget + sumBudgets post := by
        rw [hsplit, sumBudgets_append, sumBudgets_append]
        simp [sumBudgets]
      have hpend_s' : sumBudgets (pre ++ post ++ children) =
          sumBudgets pre + sumBudgets post + sumBudgets children := by
        rw [sumBudgets_append, sumBudgets_append]
      unfold cascadePotential
      dsimp only
      rw [hpend_s, hpend_s']
      constructor
      · omega
      · intro _; omega
  | rollingRateWindowTick refill =>
      unfold cascadePotential
      dsimp only
      constructor
      · omega
      · intro h; omega

/-- **S4 Quiescence Theorem (Conserved Branching Cascade Bound):**
    Starting from ANY external trigger seeded with `s0.automatedActs = 0` and initial
    total cascade budget `sumBudgets s0.pending ≤ B`, EVERY reachable state `sf` — under
    arbitrary cyclic multi-agent watch graphs, arbitrary scheduling order, and arbitrarily
    many rolling rate window ticks — satisfies:
      1. `sf.automatedActs ≤ B` (at most `B` automated acts per external trigger!), AND
      2. `numFires ≤ B` (guaranteed finite termination in at most `B` reactive fires!). -/
theorem s4_quiescence_bound [SigVerifier PubKey Digest Sig]
    (dispatcherKey : PubKey) (B : Nat) {numFires : Nat} {s0 sf : CascadeState}
    (hinit0 : s0.automatedActs = 0)
    (hinitB : sumBudgets s0.pending ≤ B)
    (htrace : DispatcherTrace dispatcherKey numFires s0 sf) :
    sf.automatedActs ≤ B ∧ numFires ≤ B ∧ cascadePotential sf ≤ B := by
  have hpot_mono : ∀ {k s1 s2}, DispatcherTrace dispatcherKey k s1 s2 →
      cascadePotential s2 ≤ cascadePotential s1 ∧ s2.automatedActs = s1.automatedActs + k := by
    intro k s1 s2 htr
    induction htr with
    | refl s => exact ⟨Nat.le_refl _, by omega⟩
    | stepFire hstep hacts _ ih =>
        have hp := (dispatcherStep_conserves_potential dispatcherKey hstep).1
        exact ⟨Nat.le_trans ih.1 hp, by omega⟩
    | stepTick hstep hacts _ ih =>
        have hp := (dispatcherStep_conserves_potential dispatcherKey hstep).1
        exact ⟨Nat.le_trans ih.1 hp, by omega⟩
  have ⟨hpot, hcnt⟩ := hpot_mono htrace
  have hpot0 : cascadePotential s0 ≤ B := by
    unfold cascadePotential; omega
  have hpotf : cascadePotential sf ≤ B := Nat.le_trans hpot hpot0
  unfold cascadePotential at hpotf
  refine ⟨by omega, by omega, ?_⟩
  unfold cascadePotential; omega

/-- Standard un-annotated reflexive-transitive closure of `DispatcherStep`. -/
inductive DispatcherStar [SigVerifier PubKey Digest Sig] (dispatcherKey : PubKey) :
    CascadeState → CascadeState → Prop where
  | refl (s : CascadeState) : DispatcherStar dispatcherKey s s
  | step {s1 s2 s3 : CascadeState}
      (hstep : DispatcherStep dispatcherKey s1 s2)
      (hrest : DispatcherStar dispatcherKey s2 s3) :
      DispatcherStar dispatcherKey s1 s3

/-- **S4 Quiescence Bound over Arbitrary Un-annotated Reachable Traces (`DispatcherStar`):**
    For ANY finite reachable sequence of `fireToken` and `rollingRateWindowTick` steps starting
    from `s0.automatedActs = 0` and `sumBudgets s0.pending ≤ B`, `sf.automatedActs ≤ B`! -/
theorem s4_quiescence_bound_star [SigVerifier PubKey Digest Sig]
    (dispatcherKey : PubKey) (B : Nat) {s0 sf : CascadeState}
    (hinit0 : s0.automatedActs = 0)
    (hinitB : sumBudgets s0.pending ≤ B)
    (hstar : DispatcherStar dispatcherKey s0 sf) :
    sf.automatedActs ≤ B ∧ cascadePotential sf ≤ B := by
  have hpot_mono : ∀ {s1 s2}, DispatcherStar dispatcherKey s1 s2 →
      cascadePotential s2 ≤ cascadePotential s1 := by
    intro s1 s2 htr
    induction htr with
    | refl _ => exact Nat.le_refl _
    | step hstep _ ih =>
        exact Nat.le_trans ih (dispatcherStep_conserves_potential dispatcherKey hstep).1
  have hpot0 : cascadePotential s0 ≤ B := by unfold cascadePotential; omega
  have hpotf : cascadePotential sf ≤ B := Nat.le_trans (hpot_mono hstar) hpot0
  refine ⟨?_, hpotf⟩
  unfold cascadePotential at hpotf
  omega

/-- **Single-Fire Replay Immunity:**
    If the only pending token `t` has already been recorded in `s.consumedIds`, NO
    `DispatcherStep` can fire it (no transition can increment `automatedActs`). -/
theorem single_fire_replay_impossible [SigVerifier PubKey Digest Sig]
    (dispatcherKey : PubKey) (s s' : CascadeState) (t : WakeToken)
    (honly : s.pending = [t])
    (hconsumed : t.tokenId ∈ s.consumedIds)
    (hstep : DispatcherStep dispatcherKey s s') :
    s'.automatedActs = s.automatedActs := by
  cases hstep with
  | @fireToken pre post _ t' hsplit _ _ hfresh _ _ _ _ _ =>
      rw [honly] at hsplit
      have ht_eq : t' = t := by
        cases pre with
        | nil =>
            simp only [List.nil_append, List.cons_append, List.cons.injEq] at hsplit
            exact hsplit.1.symm
        | cons x xs =>
            simp only [List.cons_append, List.cons.injEq] at hsplit
            cases xs with
            | nil => simp at hsplit
            | cons _ _ => simp at hsplit
      subst ht_eq
      exact False.elim (hfresh hconsumed)
  | rollingRateWindowTick _ => rfl

/-- **Unregistered Watcher Terminal Sink (`budget = 0`):**
    If the only pending token `t` has `t.budget = 0` (as Waist 1 enforces for every
    unregistered watcher), NO `DispatcherStep` can fire it or increment `automatedActs`. -/
theorem zero_budget_token_cannot_fire [SigVerifier PubKey Digest Sig]
    (dispatcherKey : PubKey) (s s' : CascadeState) (t : WakeToken)
    (honly : s.pending = [t])
    (hzero : t.budget = 0)
    (hstep : DispatcherStep dispatcherKey s s') :
    s'.automatedActs = s.automatedActs := by
  cases hstep with
  | @fireToken pre post _ t' hsplit _ _ _ hbud _ _ _ _ =>
      rw [honly] at hsplit
      have ht_eq : t' = t := by
        cases pre with
        | nil =>
            simp only [List.nil_append, List.cons_append, List.cons.injEq] at hsplit
            exact hsplit.1.symm
        | cons x xs =>
            simp only [List.cons_append, List.cons.injEq] at hsplit
            cases xs with
            | nil => simp at hsplit
            | cons _ _ => simp at hsplit
      subst ht_eq
      omega
  | rollingRateWindowTick _ => rfl

/-- **Rolling Rate Windows Pace Only (Never Mint Cascade Budget):**
    Any `rollingRateWindowTick` leaves both `sumBudgets pending` and `cascadePotential` strictly invariant. -/
theorem rolling_window_never_mints_cascade_budget (s : CascadeState) (refill : Nat) :
    let s' := { s with rateTokensAvailable := s.rateTokensAvailable + refill }
    sumBudgets s'.pending = sumBudgets s.pending ∧
    cascadePotential s' = cascadePotential s := by
  exact ⟨rfl, rfl⟩

/-! ## §3. Wakeup Taint & Human Non-Taint (Line 7 / Never 6 for Reactions) -/

/-- Clearance taint context for an actor executing a turn or reaction. -/
structure TaintContext where
  actor : PrincipalId
  taint : List (LaneId × PartId)
deriving DecidableEq, Repr, BEq, Inhabited

/-- Part `(dstLane, dstPart)` is at least as private as `src`: every principal permitted to see
    `(dstLane, dstPart)` is already permitted to see `src`. -/
def clearanceSubsumes (st : StoreState) (src : LaneId × PartId)
    (dstLane : LaneId) (dstPart : PartId) : Prop :=
  ∀ u : PrincipalId,
    (st.rights u dstLane dstPart).canSee = true →
    (st.rights u src.1 src.2).canSee = true

/-- Waist-1 Line 7 taint check for writing an act to `(dstLane, dstPart)`:
    - **Human person (`actor.kind = .human`):** NEVER tainted (only needs `canWrite` on destination;
      she is the authority who grants explicit `ReleaseGrant`s).
    - **Automated agent (`actor.kind = .agent`):** MUST hold `canWrite` on destination AND every
      tainted source must either be subsumed by destination clearance OR covered by an active
      authorized `ReleaseGrant` targeting `.part dstLane dstPart`! -/
def reactionWritePermitted (st : StoreState) (grants : List ReleaseGrant)
    (ctx : TaintContext) (codeDigest : Digest)
    (dstLane : LaneId) (dstPart : PartId) : Prop :=
  (st.rights ctx.actor dstLane dstPart).canWrite = true ∧
  (ctx.actor.kind = .human ∨
    (∀ src ∈ ctx.taint, clearanceSubsumes st src dstLane dstPart) ∨
    (∃ g ∈ grants, releaseAuthorized st g codeDigest ctx.taint (.part dstLane dstPart)))

/-- **Human Non-Taint Theorem (Line 7):**
    A human person (`actor.kind = .human`) holding `canWrite` on `(dstLane, dstPart)` is
    NEVER blocked by wakeup taint, no matter what private parts she has read! -/
theorem human_never_tainted (st : StoreState) (grants : List ReleaseGrant)
    (ctx : TaintContext) (codeDigest : Digest) (dstLane : LaneId) (dstPart : PartId)
    (hhuman : ctx.actor.kind = .human)
    (hwrite : (st.rights ctx.actor dstLane dstPart).canWrite = true) :
    reactionWritePermitted st grants ctx codeDigest dstLane dstPart :=
  ⟨hwrite, Or.inl hhuman⟩

/-- **Automated Wakeup Taint Soundness (Never 6 for Reactive Agents):**
    If an automated agent (`actor.kind = .agent`) is woken by a private part `(lPriv, pPriv)`
    (carrying `(lPriv, pPriv) ∈ ctx.taint`) where some `pubViewer` can see `(lPub, pPub)`
    but CANNOT see `(lPriv, pPriv)`, then writing to `(lPub, pPub)` WITHOUT an explicit
    authorized `ReleaseGrant` is strictly FORBIDDEN! -/
theorem automated_wakeup_taint_blocks_private_to_public_leak
    (st : StoreState) (grants : List ReleaseGrant)
    (ctx : TaintContext) (codeDigest : Digest)
    (lPriv lPub : LaneId) (pPriv pPub : PartId) (pubViewer : PrincipalId)
    (hagent : ctx.actor.kind = .agent)
    (htainted : (lPriv, pPriv) ∈ ctx.taint)
    (hpubSee : (st.rights pubViewer lPub pPub).canSee = true)
    (hprivHidden : (st.rights pubViewer lPriv pPriv).canSee = false)
    (hnoRelease : ∀ g ∈ grants, ¬ releaseAuthorized st g codeDigest ctx.taint (.part lPub pPub)) :
    ¬ reactionWritePermitted st grants ctx codeDigest lPub pPub := by
  intro ⟨_, hdisj⟩
  rcases hdisj with hhum | hsub | ⟨g, hg_mem, hauth⟩
  · rw [hagent] at hhum; cases hhum
  · have h := hsub (lPriv, pPriv) htainted pubViewer hpubSee
    rw [hprivHidden] at h; cases h
  · exact hnoRelease g hg_mem hauth

/-- **Stateless Reaction Turn Reset (Line 7):**
    A stateless automated reaction woken later by a public event `(lPub, pPub)` starts with
    clean turn taint `[(lPub, pPub)]`, so it can write to `(lPub, pPub)` with zero `ReleaseGrant`s! -/
theorem stateless_reaction_starts_clean_on_public_wake
    (st : StoreState) (agent : PrincipalId) (codeDigest : Digest)
    (lPub : LaneId) (pPub : PartId)
    (hwrite : (st.rights agent lPub pPub).canWrite = true) :
    reactionWritePermitted st [] { actor := agent, taint := [(lPub, pPub)] } codeDigest lPub pPub := by
  refine ⟨hwrite, Or.inr (Or.inl ?_)⟩
  intro src hsrc u hu
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hsrc
  rw [hsrc]
  exact hu

/-! ## §4. NEGATIVE COUNTEREXAMPLE THEOREMS (Proving Why Conserved Splitting Is Necessary) -/

/-! ### §4.1 Counterexample 1: Uncoordinated Watchers Amplify Exponentially (`10^8` Fan-Out Bomb) -/

/-- Total automated acts executed from ONE external trigger under naive uncoordinated watchers
    capped ONLY by hop depth `d`, where each watcher at depth `d > 0` independently spawns `k`
    child watchers at depth `d - 1` without splitting a conserved budget. -/
def uncoordinatedActs (k : Nat) : Nat → Nat
  | 0     => 1
  | d + 1 => 1 + k * uncoordinatedActs k d

/-- Helper: `uncoordinatedActs k d ≥ k ^ d` for all `k ≥ 1` and all `d : Nat`. -/
theorem uncoordinatedActs_ge_pow (k d : Nat) :
    uncoordinatedActs k d ≥ k ^ d := by
  induction d with
  | zero => simp [uncoordinatedActs]
  | succ d ih =>
      simp only [uncoordinatedActs, Nat.pow_succ]
      have hmul : k * uncoordinatedActs k d ≥ k * k ^ d := Nat.mul_le_mul_left k ih
      have hcomm : k * k ^ d = k ^ d * k := Nat.mul_comm k (k ^ d)
      omega

/-- **Negative Counterexample 1 (Uncoordinated Watchers Exponential Amplification):**
    1. For ANY fanout `k ≥ 2` and depth `d`, uncoordinated watchers execute at least `k ^ d`
       automated acts from a single external trigger.
    2. Concretely, with fanout `k = 10` and depth cap `d = 8`, ONE external trigger executes
       `111,111,111 > 100,000,000` (`10^8`) automated acts — blowing past any linear cascade
       budget `B = 64` by more than six orders of magnitude!
    3. For EVERY finite cascade budget `B : Nat` and fanout `k ≥ 2`, there exists a depth `d`
       where uncoordinated watchers strictly exceed `B`. -/
theorem uncoordinated_watchers_exponential_amplification :
    (∀ k d, uncoordinatedActs k d ≥ k ^ d) ∧
    (uncoordinatedActs 10 8 = 111111111 ∧ uncoordinatedActs 10 8 > 100000000) ∧
    (∀ B k, k ≥ 2 → ∃ d, uncoordinatedActs k d > B) := by
  refine ⟨uncoordinatedActs_ge_pow, ⟨by decide, by decide⟩, ?_⟩
  intro B k hk
  refine ⟨B + 1, ?_⟩
  have hpow : ∀ n, k ^ n ≥ n + 1 := by
    intro n
    induction n with
    | zero => simp
    | succ m ihm =>
        rw [Nat.pow_succ]
        have h1 : k ^ m * k ≥ (m + 1) * 2 := Nat.mul_le_mul ihm hk
        omega
  have h1 := uncoordinatedActs_ge_pow k (B + 1)
  have h2 := hpow (B + 1)
  omega

/-! ### §4.2 Counterexample 2: Rolling-Window Budget Refill Causes Unbounded Non-Termination -/

/-- Minimal state of a buggy dispatcher where each rolling rate window tick ALSO mints
    `+1` fresh cascade budget into a standing watcher instead of pacing only. -/
structure BuggyRefillState where
  pendingBudget : Nat
  automatedActs : Nat
deriving DecidableEq, Repr

/-- Buggy transition relation allowing a standing watcher to execute when `pendingBudget ≥ 1`
    AND allowing a rolling-window tick to mint `+1` fresh cascade budget. -/
inductive BuggyRefillStep : BuggyRefillState → BuggyRefillState → Prop where
  | fire {s : BuggyRefillState} (h : s.pendingBudget ≥ 1) :
      BuggyRefillStep s { pendingBudget := s.pendingBudget - 1, automatedActs := s.automatedActs + 1 }
  | buggyWindowRefill (s : BuggyRefillState) :
      BuggyRefillStep s { s with pendingBudget := s.pendingBudget + 1 }

inductive BuggyRefillTrace : BuggyRefillState → BuggyRefillState → Prop where
  | refl (s : BuggyRefillState) : BuggyRefillTrace s s
  | step {s1 s2 s3 : BuggyRefillState}
      (h : BuggyRefillStep s1 s2)
      (hrest : BuggyRefillTrace s2 s3) :
      BuggyRefillTrace s1 s3

theorem BuggyRefillTrace.trans {s1 s2 s3 : BuggyRefillState}
    (h1 : BuggyRefillTrace s1 s2) (h2 : BuggyRefillTrace s2 s3) :
    BuggyRefillTrace s1 s3 := by
  induction h1 with
  | refl => exact h2
  | step hs _ ih => exact BuggyRefillTrace.step hs (ih h2)

/-- **Negative Counterexample 2 (Rolling-Window Budget Refill Non-Termination):**
    If rolling rate windows mint cascade budget (`+1` per tick), then starting from ONE
    external trigger with initial budget `B = 1` (`⟨1, 0⟩`), for EVERY finite bound `N : Nat`
    there exists a reachable state `sf` with `sf.automatedActs = N + 1 > N` — proving that
    mixing rate-window refills with cascade budget destroys S4 quiescence completely! -/
theorem rolling_window_budget_refill_nontermination :
    ∀ N : Nat, ∃ sf : BuggyRefillState,
      BuggyRefillTrace ⟨1, 0⟩ sf ∧ sf.automatedActs = N + 1 ∧ sf.automatedActs > N := by
  have hreach : ∀ k : Nat, BuggyRefillTrace ⟨1, 0⟩ ⟨1, k⟩ := by
    intro k
    induction k with
    | zero => exact BuggyRefillTrace.refl _
    | succ m ih =>
        have hfire : BuggyRefillStep ⟨1, m⟩ ⟨0, m + 1⟩ :=
          BuggyRefillStep.fire (by simp)
        have hrefill : BuggyRefillStep ⟨0, m + 1⟩ ⟨1, m + 1⟩ :=
          BuggyRefillStep.buggyWindowRefill ⟨0, m + 1⟩
        exact BuggyRefillTrace.trans ih
          (BuggyRefillTrace.step hfire
            (BuggyRefillTrace.step hrefill (BuggyRefillTrace.refl _)))
  intro N
  refine ⟨⟨1, N + 1⟩, hreach (N + 1), rfl, by dsimp only; omega⟩

end SoftlandWaist.Waist1
