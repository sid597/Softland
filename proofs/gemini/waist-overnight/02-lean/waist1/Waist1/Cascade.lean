/-
  Waist1/Cascade.lean

  Formalization and proofs for Line 7's Conserved Branching Cascade Turn Budget,
  Single-Fire Wakeups, Wakeup Taint, and Human Non-Taint
  (00-WAIST-1-AND-WAIST-2.md §2.1 Line 7, §2.2 #5–#6, W2.6; 01-SEED-PROSE.md S4).

  Main results:
  1. Static arbitrary-branching cascade tree theorem:
     `cascade_tree_total_turns_le_budget`:
     Whenever every node satisfies `budget ≥ 1` and `sum(child_budgets) ≤ parent_budget - 1`,
     the total number of spawned reactive turns across the entire tree is `≤ root.budget`.
     Closes the `10^8` fan-out bomb (`cascade_closes_fanout_bomb`).
  2. Dynamic multi-agent reactive queue transition system (`CascadeStep` / `CascadeReachable`):
     - `cascadeStep_potential_strict_decrease`: total remaining budget strictly drops by ≥ 1 per turn.
     - `cascade_trace_total_turns_bound`: total fired turns + remaining queue budget ≤ initial seed budget.
     - `cascade_terminates_well_founded`: total termination / quiescence bound (at most `B` turns).
     - `cascade_single_fire_unique`: no `wakeId` ever fires twice.
     - `cascade_automated_taint_safe` & `cascade_human_never_tainted`: wakeup taint applies ONLY
       to automated reactions; humans are never tainted and authorize `release`.
  3. Non-vacuous multi-branch witness (`Reach_cascade_multibranch`) proved over BOTH the
     arbitrary-branching tree, the dynamic reactive queue, AND the full `Waist1.Core` ledger!
-/

import Waist1.Core

namespace Waist1

-- ============================================================================
-- 1. Arbitrary-Branching Cascade Trees & Total Turn Bound
-- ============================================================================

/-- An arbitrary-branching cascade tree of spawned reactive turns. -/
inductive CascadeTree where
  | node (wakeId : Nat) (budget : Nat) (children : List CascadeTree)
  deriving Repr

def CascadeTree.budget : CascadeTree → Nat
  | .node _ b _ => b

def CascadeTree.totalTurns : CascadeTree → Nat
  | .node _ _ cs => 1 + totalTurnsList cs
where
  totalTurnsList : List CascadeTree → Nat
    | []      => 0
    | c :: cs => c.totalTurns + totalTurnsList cs

def CascadeTree.childBudgetsSum (cs : List CascadeTree) : Nat :=
  match cs with
  | []      => 0
  | c :: rest => c.budget + childBudgetsSum rest

def CascadeTree.maxDepth : CascadeTree → Nat
  | .node _ _ cs => 1 + maxDepthList cs
where
  maxDepthList : List CascadeTree → Nat
    | []      => 0
    | c :: cs => Nat.max c.maxDepth (maxDepthList cs)

/-- Conserved branching cascade budget invariant:
    Every reactive node consumes ≥ 1 turn (`budget ≥ 1`), splits at most `budget - 1`
    across ALL its spawned children (`sum(child_budgets) ≤ budget - 1`), and every
    child subtree is likewise conserved. -/
inductive CascadeTree.Conserved : CascadeTree → Prop where
  | node (wakeId budget : Nat) (cs : List CascadeTree)
      (hpos : budget ≥ 1)
      (hcons : CascadeTree.childBudgetsSum cs ≤ budget - 1)
      (hchildren : ∀ c ∈ cs, CascadeTree.Conserved c) :
      CascadeTree.Conserved (.node wakeId budget cs)

/-- Optional depth-cap invariant (e.g., `maxCascadeDepth = some 8`). -/
inductive CascadeTree.DepthBounded : Nat → CascadeTree → Prop where
  | node (d wakeId budget : Nat) (cs : List CascadeTree)
      (hpos : d ≥ 1)
      (hchildren : ∀ c ∈ cs, CascadeTree.DepthBounded (d - 1) c) :
      CascadeTree.DepthBounded d (.node wakeId budget cs)

/-- Helper: sum of `totalTurns` over a forest of conserved trees is bounded by
    the sum of their root budgets. -/
theorem cascade_totalTurns_mutual :
    (∀ t : CascadeTree, t.Conserved → t.totalTurns ≤ t.budget) ∧
    (∀ cs : List CascadeTree, (∀ c ∈ cs, c.Conserved) →
      CascadeTree.totalTurns.totalTurnsList cs ≤ CascadeTree.childBudgetsSum cs) := by
  have htree : ∀ t : CascadeTree, t.Conserved → t.totalTurns ≤ t.budget := by
    intro t
    refine CascadeTree.recOn (motive_1 := fun t => t.Conserved → t.totalTurns ≤ t.budget)
      (motive_2 := fun cs => (∀ c ∈ cs, c.Conserved) →
        CascadeTree.totalTurns.totalTurnsList cs ≤ CascadeTree.childBudgetsSum cs)
      t ?_ ?_ ?_
    · intro wakeId budget cs ihList hc
      cases hc with
      | node _ _ _ hpos hcons hch =>
        have hlistBound := ihList hch
        simp only [CascadeTree.totalTurns, CascadeTree.budget]
        omega
    · intro _
      simp [CascadeTree.totalTurns.totalTurnsList, CascadeTree.childBudgetsSum]
    · intro hd tl ihHd ihTl hall
      have hhd : hd.Conserved := hall hd (List.mem_cons_self ..)
      have htl : ∀ c ∈ tl, c.Conserved := fun c hc => hall c (List.mem_cons_of_mem hd hc)
      have hb1 := ihHd hhd
      have hb2 := ihTl htl
      simp only [CascadeTree.totalTurns.totalTurnsList, CascadeTree.childBudgetsSum]
      omega
  refine ⟨htree, ?_⟩
  intro cs hall
  induction cs with
  | nil => simp [CascadeTree.totalTurns.totalTurnsList, CascadeTree.childBudgetsSum]
  | cons hd tl ih =>
    have hb1 := htree hd (hall hd (List.mem_cons_self ..))
    have hb2 := ih (fun c hc => hall c (List.mem_cons_of_mem hd hc))
    simp only [CascadeTree.totalTurns.totalTurnsList, CascadeTree.childBudgetsSum]
    omega

/-- MAIN TREE THEOREM: Any conserved branching cascade tree executes at most
    `root.budget` total turns across arbitrary branching widths and depths! -/
theorem cascade_tree_total_turns_le_budget (t : CascadeTree) (hc : t.Conserved) :
    t.totalTurns ≤ t.budget :=
  cascade_totalTurns_mutual.1 t hc

/-- Corollary: A manual-only external act (`budget = 0`) cannot root any conserved
    automated cascade tree (0 reactive turns spawned). -/
theorem cascade_zero_budget_manual_only (wakeId : Nat) (cs : List CascadeTree) :
    ¬ CascadeTree.Conserved (.node wakeId 0 cs) := by
  intro hc
  cases hc with
  | node _ _ _ hpos _ _ => omega

/-- Corollary: With default seed budget `64`, even arbitrary wide branching trees
    execute at most `64` total turns — closing the `10^8` fan-out bomb! -/
theorem cascade_closes_fanout_bomb (t : CascadeTree)
    (hc : t.Conserved) (hb : t.budget ≤ 64) :
    t.totalTurns ≤ 64 ∧ t.totalTurns < 100000000 := by
  have h1 := cascade_tree_total_turns_le_budget t hc
  omega

/-- Corollary: Optional hop depth cap `D` additionally bounds `t.maxDepth ≤ D`. -/
theorem cascade_depth_bounded (t : CascadeTree) (d : Nat) (hd : t.DepthBounded d) :
    t.maxDepth ≤ d := by
  induction hd with
  | node d wakeId budget cs hpos hch ih =>
    simp only [CascadeTree.maxDepth]
    have hlist : ∀ (xs : List CascadeTree),
        (∀ c ∈ xs, c.maxDepth ≤ d - 1) →
        CascadeTree.maxDepth.maxDepthList xs ≤ d - 1 := by
      intro xs
      induction xs with
      | nil => intro _; simp [CascadeTree.maxDepth.maxDepthList]
      | cons hd' tl' ih' =>
        intro hall
        have h1 := hall hd' (List.mem_cons_self ..)
        have h2 := ih' (fun c hc => hall c (List.mem_cons_of_mem hd' hc))
        simp only [CascadeTree.maxDepth.maxDepthList]
        exact Nat.max_le.mpr ⟨h1, h2⟩
    have hbound := hlist cs ih
    omega

-- ============================================================================
-- 2. Dynamic Multi-Agent Reactive Queue Transition System (Quiescence + Taint)
-- ============================================================================

/-- A pending reactive watch/wakeup event waiting to fire. -/
structure PendingWake where
  wakeId     : Nat
  actor      : Principal
  wakingPart : PartId          -- clearance part of the event that woke this reaction
  budget     : Nat             -- conserved remaining cascade turns allocated to this branch
  depth      : Nat             -- hop depth from external seed act
  deriving DecidableEq, Repr

/-- Audit record of a fired reactive turn. -/
structure FiredTurn where
  wakeId      : Nat
  actor       : Principal
  wakingPart  : PartId
  targetPart  : PartId
  hasRelease  : Bool
  budgetIn    : Nat
  childrenOut : List Nat
  deriving DecidableEq, Repr

/-- Dynamic reactive swarm state. -/
structure CascadeState where
  pending       : List PendingWake
  consumedIds   : List Nat
  firedTurns    : List FiredTurn
  deriving DecidableEq, Repr

def queueBudget : List PendingWake → Nat
  | []      => 0
  | w :: ws => w.budget + queueBudget ws

theorem queueBudget_append (xs ys : List PendingWake) :
    queueBudget (xs ++ ys) = queueBudget xs + queueBudget ys := by
  induction xs with
  | nil => simp [queueBudget]
  | cons x xs ih =>
    simp only [List.cons_append, queueBudget, ih]
    omega

/-- Dynamic reactive step (popping any queued wakeup `w`, enforcing single-fire,
    wakeup taint / human non-taint, optional depth cap, and conserved budget split). -/
inductive CascadeStep (maxDepth : Option Nat) : CascadeState → CascadeState → Prop where
  | fire (pre post children : List PendingWake) (w : PendingWake)
      (consumed : List Nat) (fired : List FiredTurn)
      (targetPart : PartId) (hasRelease : Bool)
      -- Single-fire wakeup consumption (Line 7): never fires the same `wakeId` twice!
      (hfresh : w.wakeId ∉ consumed)
      -- Conserved branching cascade budget (`sum(child_budgets) ≤ parent_budget - 1`):
      (hpos : w.budget ≥ 1)
      (hsplit : queueBudget children ≤ w.budget - 1)
      -- Optional hop depth cap:
      (hdepth : ∀ d, maxDepth = some d → w.depth < d ∧ ∀ c ∈ children, c.depth = w.depth + 1)
      -- Wakeup taint (Line 7): automated reactions cannot write outside `w.wakingPart`
      -- without an authorized `release`; humans are NEVER tainted!
      (htaint : w.actor.isHuman = false → w.wakingPart ≠ targetPart → hasRelease = true) :
      CascadeStep maxDepth
        { pending := pre ++ w :: post
          consumedIds := consumed
          firedTurns := fired }
        { pending := pre ++ post ++ children
          consumedIds := w.wakeId :: consumed
          firedTurns := fired ++ [{ wakeId := w.wakeId
                                    actor := w.actor
                                    wakingPart := w.wakingPart
                                    targetPart := targetPart
                                    hasRelease := hasRelease
                                    budgetIn := w.budget
                                    childrenOut := children.map PendingWake.budget }] }

inductive CascadeReachable (maxDepth : Option Nat) : CascadeState → CascadeState → Prop where
  | refl (s : CascadeState) : CascadeReachable maxDepth s s
  | step {s₁ s₂ s₃ : CascadeState} :
      CascadeReachable maxDepth s₁ s₂ →
      CascadeStep maxDepth s₂ s₃ →
      CascadeReachable maxDepth s₁ s₃

/-- Strict potential decrease: EVERY reactive turn strictly lowers `queueBudget` by ≥ 1! -/
theorem cascadeStep_potential_strict_decrease {md : Option Nat} {s s' : CascadeState}
    (hstep : CascadeStep md s s') :
    queueBudget s'.pending + 1 ≤ queueBudget s.pending := by
  cases hstep with
  | fire pre post children w consumed fired targetPart hasRelease _ hpos hsplit _ _ =>
    simp only [queueBudget_append, queueBudget]
    omega

/-- Accounting invariant: executed turns + remaining queue budget never increases! -/
theorem cascadeStep_turns_plus_budget_le {md : Option Nat} {s s' : CascadeState}
    (hstep : CascadeStep md s s') :
    s'.firedTurns.length + queueBudget s'.pending ≤ s.firedTurns.length + queueBudget s.pending := by
  have hdec := cascadeStep_potential_strict_decrease hstep
  cases hstep with
  | fire pre post children w consumed fired targetPart hasRelease _ _ _ _ _ =>
    simp only [List.length_append, List.length_singleton] at hdec ⊢
    omega

/-- MAIN DYNAMIC QUIESCENCE THEOREM (S4 & Line 7):
    Across ANY arbitrary interleaving and ANY branching fan-out from initial state `s0`,
    total fired automated turns is ALWAYS bounded by `queueBudget s0.pending`! -/
theorem cascade_trace_total_turns_bound {md : Option Nat} {s0 s : CascadeState}
    (hreach : CascadeReachable md s0 s) :
    s.firedTurns.length + queueBudget s.pending ≤ s0.firedTurns.length + queueBudget s0.pending := by
  induction hreach with
  | refl => exact Nat.le_refl _
  | step _ hstep ih =>
    exact Nat.le_trans (cascadeStep_turns_plus_budget_le hstep) ih

/-- Corollary for a fresh external act seeding budget `B` (0 turns fired initially):
    at most `B` total automated turns can EVER execute before mandatory quiescence! -/
theorem cascade_seed_quiescence_bound {md : Option Nat} {s0 s : CascadeState}
    (hinit : s0.firedTurns = [])
    (hreach : CascadeReachable md s0 s) :
    s.firedTurns.length ≤ queueBudget s0.pending := by
  have h := cascade_trace_total_turns_bound hreach
  rw [hinit] at h
  simp only [List.length_nil, Nat.zero_add] at h
  omega

/-- No infinite reactive chain exists: any step sequence of length `k` satisfies `k ≤ queueBudget s0.pending`. -/
inductive CascadeStepsN (md : Option Nat) : Nat → CascadeState → CascadeState → Prop where
  | zero (s : CascadeState) : CascadeStepsN md 0 s s
  | succ {n : Nat} {s₁ s₂ s₃ : CascadeState} :
      CascadeStep md s₁ s₂ →
      CascadeStepsN md n s₂ s₃ →
      CascadeStepsN md (n + 1) s₁ s₃

theorem cascade_terminates_in_at_most_budget_steps {md : Option Nat} :
    ∀ (n : Nat) (s0 s : CascadeState),
      CascadeStepsN md n s0 s → n ≤ queueBudget s0.pending := by
  intro n
  induction n with
  | zero => intro s0 _ _; exact Nat.zero_le _
  | succ k ih =>
    intro s0 s hsteps
    cases hsteps with
    | succ hstep hrest =>
      have hdec := cascadeStep_potential_strict_decrease hstep
      have hrestBound := ih _ _ hrest
      omega

/-- Single-fire uniqueness (`List.Nodup` in pure Lean 4, no Mathlib). -/
inductive UniqueList {α : Type} : List α → Prop where
  | nil : UniqueList []
  | cons {x : α} {xs : List α} : x ∉ xs → UniqueList xs → UniqueList (x :: xs)

theorem cascade_single_fire_unique {md : Option Nat} {s0 s : CascadeState}
    (hinit : UniqueList s0.consumedIds)
    (hreach : CascadeReachable md s0 s) :
    UniqueList s.consumedIds := by
  induction hreach with
  | refl => exact hinit
  | step _ hstep ih =>
    cases hstep with
    | fire _ _ _ _ _ _ _ _ hfresh _ _ _ _ =>
      exact .cons hfresh ih

/-- Wakeup taint safety across arbitrary reachable cascades:
    Every automated (non-human) fired turn either stayed inside its waking part
    or carried an explicitly authorized `release`. -/
theorem cascade_automated_taint_safe {md : Option Nat} {s0 s : CascadeState}
    (hinit : ∀ f ∈ s0.firedTurns, f.actor.isHuman = false → f.wakingPart ≠ f.targetPart → f.hasRelease = true)
    (hreach : CascadeReachable md s0 s) :
    ∀ f ∈ s.firedTurns, f.actor.isHuman = false → f.wakingPart ≠ f.targetPart → f.hasRelease = true := by
  induction hreach with
  | refl => exact hinit
  | step _ hstep ih =>
    cases hstep with
    | fire _ _ _ w _ fired targetPart hasRelease _ _ _ _ htaint =>
      intro f hf hauto hcross
      simp only [List.mem_append, List.mem_singleton] at hf
      rcases hf with hfOld | rfl
      · exact ih f hfOld hauto hcross
      · exact htaint hauto hcross

/-- Human non-taint witness: a human principal woken by a private part (`partPrivate`)
    is NEVER tainted and CAN take a cross-part step to `partExport` without pre-existing
    automated release gating (she IS the one who authorizes a `release`). -/
theorem cascade_human_never_tainted (humanId : Nat) :
    let human : Principal := { id := humanId, kind := .human }
    let w : PendingWake := { wakeId := 1, actor := human, wakingPart := partPrivate, budget := 1, depth := 0 }
    let s0 : CascadeState := { pending := [w], consumedIds := [], firedTurns := [] }
    ∃ s1, CascadeStep (some 8) s0 s1 ∧
          s1.firedTurns.length = 1 ∧
          (∀ f ∈ s1.firedTurns, f.wakingPart = partPrivate ∧ f.targetPart = partExport ∧ f.actor = human) := by
  intro human w s0
  refine ⟨{ pending := [], consumedIds := [1],
            firedTurns := [{ wakeId := 1, actor := human, wakingPart := partPrivate,
                             targetPart := partExport, hasRelease := false,
                             budgetIn := 1, childrenOut := [] }] }, ?_, rfl, ?_⟩
  · have hstep := CascadeStep.fire (maxDepth := some 8)
      [] [] [] w [] [] partExport false
      (by simp) (Nat.le_refl 1) (by simp [queueBudget, w])
      (by intro d hd; cases hd; exact ⟨Nat.zero_lt_succ 7, by intro _ hc; cases hc⟩)
      (by intro hauto; simp [w, human, Principal.isHuman] at hauto)
    simpa [s0] using hstep
  · intro f hf
    simp only [List.mem_singleton] at hf
    subst hf
    exact ⟨rfl, rfl, rfl⟩

-- ============================================================================
-- 3. Non-Vacuous Multi-Branch Cascade Witness (`Reach_cascade_multibranch` + `#eval`)
-- ============================================================================

/-- Concrete multi-branch, 3-level conserved cascade tree with root budget `12`:
    - Root (wake 100, budget 12) splits into 3 heterogeneous branches [5, 4, 2] (sum 11 ≤ 11):
      - Branch A (wake 101, budget 5) -> 2 children [2, 2] (sum 4 ≤ 4):
        - Leaf A1 (wake 111, budget 2) -> 1 child [1] (wake 121)
        - Leaf A2 (wake 112, budget 2) -> 1 child [1] (wake 122)
      - Branch B (wake 102, budget 4) -> 3 children [1, 1, 1] (sum 3 ≤ 3):
        - Leaves B1 (113), B2 (114), B3 (115)
      - Branch C (wake 103, budget 2) -> 1 child [1] (wake 116)
    Total turns = 1 + (1 + 2 + 2) + (1 + 1 + 1 + 1) + (1 + 1) = 12 (exact tight bound!). -/
def sampleMultiBranchTree : CascadeTree :=
  .node 100 12
    [ .node 101 5
        [ .node 111 2 [.node 121 1 []]
        , .node 112 2 [.node 122 1 []] ]
    , .node 102 4
        [ .node 113 1 []
        , .node 114 1 []
        , .node 115 1 [] ]
    , .node 103 2
        [ .node 116 1 [] ] ]

theorem sampleMultiBranchTree_conserved : sampleMultiBranchTree.Conserved := by
  unfold sampleMultiBranchTree
  refine .node 100 12 _ (by decide) (by decide) ?_
  intro c hc
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hc
  rcases hc with rfl | rfl | rfl
  · refine .node 101 5 _ (by decide) (by decide) ?_
    intro c1 hc1
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hc1
    rcases hc1 with rfl | rfl
    · refine .node 111 2 _ (by decide) (by decide) ?_
      intro c2 hc2; simp only [List.mem_singleton] at hc2; subst hc2
      exact .node 121 1 [] (by decide) (by decide) (by intro _ h; cases h)
    · refine .node 112 2 _ (by decide) (by decide) ?_
      intro c2 hc2; simp only [List.mem_singleton] at hc2; subst hc2
      exact .node 122 1 [] (by decide) (by decide) (by intro _ h; cases h)
  · refine .node 102 4 _ (by decide) (by decide) ?_
    intro c1 hc1
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hc1
    rcases hc1 with rfl | rfl | rfl
    · exact .node 113 1 [] (by decide) (by decide) (by intro _ h; cases h)
    · exact .node 114 1 [] (by decide) (by decide) (by intro _ h; cases h)
    · exact .node 115 1 [] (by decide) (by decide) (by intro _ h; cases h)
  · refine .node 103 2 _ (by decide) (by decide) ?_
    intro c1 hc1
    simp only [List.mem_singleton] at hc1; subst hc1
    exact .node 116 1 [] (by decide) (by decide) (by intro _ h; cases h)

/-- Concrete multi-step `Waist1.Core` trace exercising REAL `MintedSlot` seeding & redemption,
    multi-branch conserved cascades, duplicate-wakeup refusal, slot-derived tainted automated
    cross-part refusal, human cross-part non-taint, AND fan-out budget-overflow refusal! -/
def cascadeWitnessInit : Waist1State ConcreteVal StdRight Nat :=
  let alice : Principal := { id := 1, kind := .human }
  let botA  : Principal := { id := 10, kind := .agent }
  let botB  : Principal := { id := 11, kind := .agent }
  genesisState convergedProposalConfig alice 100 StdRight.fullOwner 9999
    [(botA, 110), (botB, 111)]
    [(botA, 210), (botB, 211)]

def cascadeWitnessTrace : List (ActRequest ConcreteVal StdRight Nat) :=
  let alice : Principal := { id := 1, kind := .human }
  let botA  : Principal := { id := 10, kind := .agent }
  let botB  : Principal := { id := 11, kind := .agent }
  let slRoot : MintedSlot := { wakingActId := 3, slotIdx := 0, targetLane := 1, wakingPart := partExport,  allocBudget := 12, depth := 0 }
  let slPriv : MintedSlot := { wakingActId := 4, slotIdx := 0, targetLane := 1, wakingPart := partPrivate, allocBudget := 2,  depth := 0 }
  let slBrA  : MintedSlot := { wakingActId := 5, slotIdx := 0, targetLane := 1, wakingPart := partExport,  allocBudget := 5,  depth := 1 }
  let slBrB  : MintedSlot := { wakingActId := 5, slotIdx := 1, targetLane := 1, wakingPart := partExport,  allocBudget := 4,  depth := 1 }
  let slBrC  : MintedSlot := { wakingActId := 5, slotIdx := 2, targetLane := 1, wakingPart := partExport,  allocBudget := 2,  depth := 1 }
  let slA1   : MintedSlot := { wakingActId := 6, slotIdx := 0, targetLane := 1, wakingPart := partExport,  allocBudget := 2,  depth := 2 }
  [ -- 0. Alice makes lane 1
    .makeLane 1 (.coreKeySig alice 100) StdRight.fullOwner 1 10 64
  , -- 1. Alice lends write/see on lane 1 to agent botA (permId = 2)
    .grantPerm 1 none (.coreKeySig alice 100) 1 botA StdRight.seeWrite true [] 2 10 64
  , -- 2. Alice lends write/see on lane 1 to agent botB (permId = 3)
    .grantPerm 1 none (.coreKeySig alice 100) 1 botB StdRight.seeWrite true [] 3 10 64
  , -- 3. Manual write on `partExport` seeds root slot `(3, 0, budget 12)` -> TAKEN!
    .writeFact 1 partExport (.coreKeySig alice 100) 1 1 0 (.atom 3) .internal [] false [(1, 12)] 4 10 64
  , -- 4. Manual write on `partPrivate` seeds private slot `(4, 0, budget 2)` -> TAKEN!
    .writeFact 1 partPrivate (.coreKeySig alice 100) 1 1 1 (.atom 4) .internal [] false [(1, 2)] 5 10 64
  , -- 5. Root reaction redeems `(3, 0)` (budget 12), splits into [5, 4, 2] -> TAKEN!
    .reactiveAct 1 partExport (.verifiedSession botA 210) 2 slRoot [(1, 5), (1, 4), (1, 2)] (.atom 100) 6 10 64
  , -- 6. Branch A redeems `(5, 0)` (budget 5), splits into [2, 2] -> TAKEN!
    .reactiveAct 1 partExport (.verifiedSession botB 211) 3 slBrA [(1, 2), (1, 2)] (.atom 101) 7 10 64
  , -- 7. Branch B redeems `(5, 1)` (budget 4), splits into [1, 1, 1] -> TAKEN!
    .reactiveAct 1 partExport (.verifiedSession botA 210) 2 slBrB [(1, 1), (1, 1), (1, 1)] (.atom 102) 8 10 64
  , -- 8. Branch C redeems `(5, 2)` (budget 2), splits into [1] -> TAKEN!
    .reactiveAct 1 partExport (.verifiedSession botB 211) 3 slBrC [(1, 1)] (.atom 103) 9 10 64
  , -- 9. Adversarial replay of `(3, 0)` -> REFUSED (.duplicateWakeup)!
    .reactiveAct 1 partExport (.verifiedSession botA 210) 2 slRoot [] (.atom 999) 10 10 64
  , -- 10. Adversarial tainted automated cross-part write redeeming `partPrivate` slot `(4, 0)` -> REFUSED (.taintedAutomatedLeak)!
    .reactiveAct 1 partExport (.verifiedSession botA 210) 2 slPriv [] (.atom 888) 11 10 64
  , -- 11. Adversarial fan-out bomb redeeming `(6, 0)` (budget 2) trying [1, 1] (sum=2 > 1) -> REFUSED (.cascadeBudgetExceeded)!
    .reactiveAct 1 partExport (.verifiedSession botB 211) 3 slA1 [(1, 1), (1, 1)] (.atom 777) 12 10 64
  , -- 12. Human Alice redeems `partPrivate` slot `(4, 0)` writing to `partExport` (human never tainted!) -> TAKEN!
    .reactiveAct 1 partExport (.coreKeySig alice 100) 1 slPriv [] (.atom 202) 13 10 64
  ]

def cascadeWitnessFinal : Waist1State ConcreteVal StdRight Nat :=
  runTrace convergedProposalConfig cascadeWitnessInit cascadeWitnessTrace

/-- Non-vacuous multi-branch witness theorem (`Reach_cascade_multibranch`):
    Proves both the tight 12-turn conserved 3-branch tree AND the reachable multi-step
    `Waist1.Core` trace with real `MintedSlot` seeding/redemption, 4 branching reactive takes,
    1 human non-tainted release, 3 adversarial refusals, and exact Core budget conservation! -/
theorem Reach_cascade_multibranch :
    sampleMultiBranchTree.Conserved ∧
    sampleMultiBranchTree.totalTurns = 12 ∧
    sampleMultiBranchTree.budget = 12 ∧
    sampleMultiBranchTree.maxDepth = 4 ∧
    Reachable convergedProposalConfig cascadeWitnessInit cascadeWitnessFinal ∧
    cascadeWitnessFinal.consumedWakeIds = [(1, 3, 0), (1, 5, 0), (1, 5, 1), (1, 5, 2), (1, 4, 0)] ∧
    cascadeWitnessFinal.reactiveTurnsFired + slotsBudget cascadeWitnessFinal.unredeemedSlots ≤
      cascadeWitnessFinal.seededCascadeBudget ∧
    (cascadeWitnessFinal.ledger.map (fun e => e.verdict)) =
      [ .taken, .taken, .taken, .taken, .taken, .taken, .taken, .taken, .taken
      , .refused .duplicateWakeup
      , .refused .taintedAutomatedLeak
      , .refused .cascadeBudgetExceeded
      , .taken ] := by
  refine ⟨sampleMultiBranchTree_conserved, rfl, rfl, rfl,
          runTrace_reachable convergedProposalConfig cascadeWitnessTrace cascadeWitnessInit,
          rfl, by decide, rfl⟩

/-- Compact human-readable `#eval` summary of the multi-branch cascade witness. -/
def cascadeWitnessSummary : String :=
  let treeTurns := sampleMultiBranchTree.totalTurns
  let treeBudget := sampleMultiBranchTree.budget
  let treeDepth := sampleMultiBranchTree.maxDepth
  let verdicts := cascadeWitnessFinal.ledger.map (fun e => (e.entryIdx, e.verdict))
  s!"CascadeTree(turns={treeTurns}/{treeBudget}, depth={treeDepth}), fired={cascadeWitnessFinal.reactiveTurnsFired}, remainingSlotBud={slotsBudget cascadeWitnessFinal.unredeemedSlots}, seeded={cascadeWitnessFinal.seededCascadeBudget}, consumedWakes={repr cascadeWitnessFinal.consumedWakeIds}, verdicts={repr verdicts}"

-- ============================================================================
-- 4. Cross-Lane Budget Equivocation (`C-06`) & Atomic Waking-Line Slot Minting
-- ============================================================================

/-- Unslotted naive cross-lane fan-out: if `m` independent downstream watchers each read
    a waking act's `parentBudget` and independently claim `parentBudget - 1` without
    atomic budget-slot minting on the waking line, turns grow exponentially (`m^d`). -/
def naiveFanoutTurns (m : Nat) : Nat → Nat
  | 0     => 1
  | d + 1 => 1 + m * naiveFanoutTurns m d

/-- `C-06` Counterexample Theorem: without atomic waking-line budget-slot minting,
    even 2-way cross-lane watching clones budgets exponentially (`2^(d+1) - 1` turns),
    turning seed budget `B = 5` at depth `4` into `31 > 5` turns! -/
theorem attack_C06_cross_lane_budget_cloning_blowup :
    (∀ d, naiveFanoutTurns 2 d + 1 = 2 ^ (d + 1)) ∧
    naiveFanoutTurns 2 4 = 31 ∧
    naiveFanoutTurns 2 4 > 5 := by
  refine ⟨?_, rfl, by decide⟩
  intro d
  induction d with
  | zero => rfl
  | succ k ih =>
    simp only [naiveFanoutTurns, Nat.pow_succ]
    omega

/-- Multi-lane slotted cascade state across independent Rama tasks/lanes
    (sharing `MintedSlot` directly with `Waist1.Core`!). -/
structure SlottedCascadeState where
  unredeemed   : List MintedSlot
  redeemedKeys : List (Nat × Nat)
  firedCount   : Nat
  deriving DecidableEq, Repr

/-- Cross-lane slotted cascade step: `firingLane` redeems ONE unredeemed slot pinned to
    `firingLane` (single-use key `(wakingActId, slotIdx)`) and atomically mints disjoint
    child slots on the waking line whose budgets satisfy `slotsBudget newSlots ≤ sl.allocBudget - 1`. -/
inductive SlottedCascadeStep (maxDepth : Option Nat) :
    SlottedCascadeState → SlottedCascadeState → Prop where
  | redeemAndMint (pre post newSlots : List MintedSlot) (sl : MintedSlot)
      (redeemed : List (Nat × Nat)) (fired : Nat)
      (firingLane : LaneId) (firingActId : Nat)
      (hlane  : sl.targetLane = firingLane)
      (hfresh : sl.key ∉ redeemed)
      (hpos   : sl.allocBudget ≥ 1)
      (hsplit : slotsBudget newSlots ≤ sl.allocBudget - 1)
      (hactId : ∀ c ∈ newSlots, c.wakingActId = firingActId)
      (huniq  : UniqueList (newSlots.map MintedSlot.key))
      (hdepth : ∀ d, maxDepth = some d → sl.depth < d ∧ ∀ c ∈ newSlots, c.depth = sl.depth + 1) :
      SlottedCascadeStep maxDepth
        { unredeemed := pre ++ sl :: post, redeemedKeys := redeemed, firedCount := fired }
        { unredeemed := pre ++ post ++ newSlots
          redeemedKeys := sl.key :: redeemed
          firedCount := fired + 1 }

inductive SlottedCascadeReachable (maxDepth : Option Nat) :
    SlottedCascadeState → SlottedCascadeState → Prop where
  | refl (s : SlottedCascadeState) : SlottedCascadeReachable maxDepth s s
  | step {s₁ s₂ s₃ : SlottedCascadeState} :
      SlottedCascadeReachable maxDepth s₁ s₂ →
      SlottedCascadeStep maxDepth s₂ s₃ →
      SlottedCascadeReachable maxDepth s₁ s₃

/-- `C-06` Anti-Equivocation Theorem: across arbitrary multi-lane interleavings,
    no minted slot `(wakingActId, slotIdx)` is EVER double-spent across lanes or watchers. -/
theorem cascade_slotted_no_equivocation {md : Option Nat} {s0 s : SlottedCascadeState}
    (hinit : UniqueList s0.redeemedKeys)
    (hreach : SlottedCascadeReachable md s0 s) :
    UniqueList s.redeemedKeys := by
  induction hreach with
  | refl => exact hinit
  | step _ hstep ih =>
    cases hstep with
    | redeemAndMint _ _ _ _ _ _ _ _ _ hfresh _ _ _ _ _ =>
      exact .cons hfresh ih

/-- `C-06` Cross-Lane Budget Conservation Theorem: across arbitrary cross-lane interleavings,
    total executed turns plus remaining unredeemed slot budget NEVER exceeds the initial seed budget! -/
theorem cascade_slotted_cross_lane_conservation {md : Option Nat} {s0 s : SlottedCascadeState}
    (hreach : SlottedCascadeReachable md s0 s) :
    s.firedCount + slotsBudget s.unredeemed ≤ s0.firedCount + slotsBudget s0.unredeemed := by
  induction hreach with
  | refl => exact Nat.le_refl _
  | step _ hstep ih =>
    cases hstep with
    | redeemAndMint pre post newSlots sl redeemed fired _ _ _ _ hpos hsplit _ _ _ =>
      simp only [slotsBudget_append, slotsBudget] at ih ⊢
      omega

/-- Branching Tier-2 (`A1-F10` / `C-06`) Anonymous Read-Only Watcher Tree:
    Anonymous cross-line `:see` watchers receive `0` upstream budget and draw from their own
    rolling-window buckets (`localBucket`), even across arbitrary window refills.
    Unlike Tier 1 (linear conservation `≤ B`), branching Tier-2 requires BOTH mandatory
    inherited `hopDepth < maxDepth` AND bounded per-event watcher fan-out `maxFanout`
    (otherwise `b` independent watchers per hop still produce `b^maxDepth` turns!). -/
inductive Tier2BranchTree where
  | node (depth : Nat) (children : List Tier2BranchTree)
  deriving Repr

def Tier2BranchTree.totalTurns : Tier2BranchTree → Nat
  | .node _ cs => 1 + totalList cs
where
  totalList : List Tier2BranchTree → Nat
    | []      => 0
    | c :: cs => c.totalTurns + totalList cs

inductive Tier2BranchTree.Bounded (maxDepth maxFanout : Nat) : Tier2BranchTree → Prop where
  | node (d : Nat) (cs : List Tier2BranchTree) :
      d ≤ maxDepth →
      cs.length ≤ maxFanout →
      (cs ≠ [] → d < maxDepth) →
      (∀ c ∈ cs, ∃ d', c = .node d' _ ∧ d' = d + 1) →
      (∀ c ∈ cs, Tier2BranchTree.Bounded maxDepth maxFanout c) →
      Tier2BranchTree.Bounded maxDepth maxFanout (.node d cs)

def Tier2BranchTree.rootDepth : Tier2BranchTree → Nat
  | .node d _ => d

/-- Exact branching Tier-2 quiescence bound (`C-06` / `W1` Axis-2 upgrade):
    For any branching Tier-2 anonymous-watcher tree bounded by `(maxDepth, maxFanout)`
    rooted at `d ≤ maxDepth`, total turns across ALL branches is ALWAYS finite and bounded by
    `(maxFanout + 1) ^ (maxDepth - d)`! (And for unbounded `maxFanout`, `attack_C06` proves
    exponential `m^d` blowup — explaining why Tier-2 MUST pair depth caps with per-lane rate buckets.) -/
theorem cascade_tier2_anonymous_watcher_quiescence {maxDepth maxFanout : Nat} :
    ∀ {t : Tier2BranchTree},
      t.Bounded maxDepth maxFanout →
      t.totalTurns ≤ (maxFanout + 1) ^ (maxDepth - t.rootDepth) := by
  intro t hb
  induction hb with
  | node d cs hle hlen hnonempty hdepth _ ih =>
    simp only [Tier2BranchTree.totalTurns, Tier2BranchTree.rootDepth]
    cases cs with
    | nil =>
      simp only [Tier2BranchTree.totalTurns.totalList, Nat.add_zero]
      exact Nat.one_le_pow _ _ (Nat.succ_pos maxFanout)
    | cons c rest =>
      have hlt : d < maxDepth := hnonempty (List.cons_ne_nil c rest)
      have hsub : maxDepth - d = (maxDepth - (d + 1)) + 1 := by omega
      have hlist : ∀ (xs : List Tier2BranchTree),
          (∀ x ∈ xs, x.totalTurns ≤ (maxFanout + 1) ^ (maxDepth - (d + 1))) →
          Tier2BranchTree.totalTurns.totalList xs ≤ xs.length * (maxFanout + 1) ^ (maxDepth - (d + 1)) := by
        intro xs
        induction xs with
        | nil => intro _; simp [Tier2BranchTree.totalTurns.totalList]
        | cons x xs' ih' =>
          intro hall
          have h1 := hall x (List.mem_cons_self ..)
          have h2 := ih' (fun y hy => hall y (List.mem_cons_of_mem x hy))
          simp only [Tier2BranchTree.totalTurns.totalList, List.length_cons]
          have : (xs'.length + 1) * (maxFanout + 1) ^ (maxDepth - (d + 1)) =
              xs'.length * (maxFanout + 1) ^ (maxDepth - (d + 1)) + (maxFanout + 1) ^ (maxDepth - (d + 1)) :=
            Nat.succ_mul ..
          omega
      have hallChild : ∀ x ∈ c :: rest, x.totalTurns ≤ (maxFanout + 1) ^ (maxDepth - (d + 1)) := by
        intro x hx
        have hih := ih x hx
        rcases hdepth x hx with ⟨d', hxEq, hd'⟩
        cases x with
        | node dx xcs =>
          simp only [Tier2BranchTree.node.injEq] at hxEq
          have hdx : dx = d + 1 := hxEq.1.trans hd'
          simpa [Tier2BranchTree.rootDepth, hdx] using hih
      have hsum := hlist (c :: rest) hallChild
      have hmul : (c :: rest).length * (maxFanout + 1) ^ (maxDepth - (d + 1)) ≤
          maxFanout * (maxFanout + 1) ^ (maxDepth - (d + 1)) :=
        Nat.mul_le_mul_right _ hlen
      have hpow1 : 1 ≤ (maxFanout + 1) ^ (maxDepth - (d + 1)) :=
        Nat.one_le_pow _ _ (Nat.succ_pos maxFanout)
      rw [hsub, Nat.pow_succ]
      have hexp : (maxFanout + 1) ^ (maxDepth - (d + 1)) * (maxFanout + 1) =
          (maxFanout + 1) ^ (maxDepth - (d + 1)) * maxFanout + (maxFanout + 1) ^ (maxDepth - (d + 1)) := by
        rw [Nat.mul_succ]
      rw [Nat.mul_comm ((maxFanout + 1) ^ (maxDepth - (d + 1))) maxFanout] at hexp
      omega

/-- Non-vacuous 4-lane cross-lane slotted cascade witness (`Reach_cascade_slotted_cross_lane`):
    Lane 1 (seed slot budget 6) atomically mints two disjoint slots for Lane 2 (budget 3) and
    Lane 3 (budget 2); Lane 2 redeems its slot and mints a slot for Lane 4 (budget 2);
    Lane 3 and Lane 4 redeem their slots independently — 4 total turns across 4 lanes ≤ 6,
    with zero slot equivocation! -/
theorem Reach_cascade_slotted_cross_lane :
    let seed : MintedSlot := { wakingActId := 0, slotIdx := 0, targetLane := 1, wakingPart := partExport, allocBudget := 6, depth := 0 }
    let s0 : SlottedCascadeState := { unredeemed := [seed], redeemedKeys := [], firedCount := 0 }
    ∃ sf, SlottedCascadeReachable (some 8) s0 sf ∧
          sf.firedCount = 4 ∧
          slotsBudget sf.unredeemed = 0 ∧
          UniqueList sf.redeemedKeys ∧
          sf.redeemedKeys = [(2, 0), (1, 1), (1, 0), (0, 0)] := by
  intro seed s0
  let sl10 : MintedSlot := { wakingActId := 1, slotIdx := 0, targetLane := 2, wakingPart := partExport, allocBudget := 3, depth := 1 }
  let sl11 : MintedSlot := { wakingActId := 1, slotIdx := 1, targetLane := 3, wakingPart := partExport, allocBudget := 2, depth := 1 }
  let sl20 : MintedSlot := { wakingActId := 2, slotIdx := 0, targetLane := 4, wakingPart := partExport, allocBudget := 2, depth := 2 }
  let s1 : SlottedCascadeState := { unredeemed := [sl10, sl11], redeemedKeys := [(0, 0)], firedCount := 1 }
  let s2 : SlottedCascadeState := { unredeemed := [sl11, sl20], redeemedKeys := [(1, 0), (0, 0)], firedCount := 2 }
  let s3 : SlottedCascadeState := { unredeemed := [sl20], redeemedKeys := [(1, 1), (1, 0), (0, 0)], firedCount := 3 }
  let s4 : SlottedCascadeState := { unredeemed := [], redeemedKeys := [(2, 0), (1, 1), (1, 0), (0, 0)], firedCount := 4 }
  have h01 : SlottedCascadeStep (some 8) s0 s1 := by
    have h := SlottedCascadeStep.redeemAndMint (maxDepth := some 8)
      [] [] [sl10, sl11] seed [] 0 1 1 rfl (by simp) (by decide) (by decide)
      (by intro c hc; simp only [List.mem_cons, List.not_mem_nil, or_false] at hc; rcases hc with rfl | rfl <;> rfl)
      (.cons (by decide) (.cons (by simp) .nil))
      (by intro d hd; cases hd; refine ⟨by decide, ?_⟩
          intro c hc; simp only [List.mem_cons, List.not_mem_nil, or_false] at hc; rcases hc with rfl | rfl <;> rfl)
    simpa [s0, s1, seed, MintedSlot.key] using h
  have h12 : SlottedCascadeStep (some 8) s1 s2 := by
    have h := SlottedCascadeStep.redeemAndMint (maxDepth := some 8)
      [] [sl11] [sl20] sl10 [(0, 0)] 1 2 2 rfl (by decide) (by decide) (by decide)
      (by intro c hc; simp only [List.mem_singleton] at hc; subst hc; rfl)
      (.cons (by simp) .nil)
      (by intro d hd; cases hd; refine ⟨by decide, ?_⟩
          intro c hc; simp only [List.mem_singleton] at hc; subst hc; rfl)
    simpa [s1, s2, sl10, MintedSlot.key] using h
  have h23 : SlottedCascadeStep (some 8) s2 s3 := by
    have h := SlottedCascadeStep.redeemAndMint (maxDepth := some 8)
      [] [sl20] [] sl11 [(1, 0), (0, 0)] 2 3 3 rfl (by decide) (by decide) (by decide)
      (by intro _ hc; cases hc) .nil
      (by intro d hd; cases hd; exact ⟨by decide, by intro _ hc; cases hc⟩)
    simpa [s2, s3, sl11, MintedSlot.key] using h
  have h34 : SlottedCascadeStep (some 8) s3 s4 := by
    have h := SlottedCascadeStep.redeemAndMint (maxDepth := some 8)
      [] [] [] sl20 [(1, 1), (1, 0), (0, 0)] 3 4 4 rfl (by decide) (by decide) (by decide)
      (by intro _ hc; cases hc) .nil
      (by intro d hd; cases hd; exact ⟨by decide, by intro _ hc; cases hc⟩)
    simpa [s3, s4, sl20, MintedSlot.key] using h
  have hreach : SlottedCascadeReachable (some 8) s0 s4 :=
    .step (.step (.step (.step (.refl s0) h01) h12) h23) h34
  exact ⟨s4, hreach, rfl, rfl, cascade_slotted_no_equivocation .nil hreach, rfl⟩

end Waist1
