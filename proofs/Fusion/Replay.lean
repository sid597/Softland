import Fusion.Bounds

/-!
# Multi-line, Base, and Core Runner Replay Confluence from the Frame Lemma

This module lifts the single-line table step (`laneStepQuery`) into a unified
multi-line system row space (`SysKey` / `SysVal`) via `Query.mapKeys`, modeling:

1. **The Base line** (`SysEvent.base a`): judges `a` against Base's `LaneKey`
   rows and previously committed Base snapshots, updates Base's `LaneKey` rows
   and record, and commits snapshot `L = env .baseTip` (`PolicyScalars` and
   touched `PersonStanding` rows) before advancing `.baseTip` to `L + 1`.
2. **Arbitrarily many concurrent lanes** (`SysEvent.lane lid a`): judges `a`
   against lane `lid`'s own `LaneKey` rows and historical `.baseSnap` rows
   (unclamped — never reading `.baseTip`, `.baseLine`, or any other lane), and
   appends any judged entry at index `env (.laneRecLen lid)`.
3. **The core's runner** (`SysEvent.runner srcLid idx`, laws 42, 44, 45): reads
   the immutable judged slot `.laneRec srcLid idx`, marks `.runnerDone srcLid idx`,
   and stamps the reaction outbox (`stampReaction` with `ActId.caused` and
   `Cause`) when the judged entry was `.taken`.

## Which interleavings are meant, and what is assumed of base points

`ValidInterleaving t outboxFor env tr` characterizes every global schedule
`tr : List SysEvent` of Base acts, lane acts across any number of lanes, and
runner firings such that:
- Each line's own order is fixed by its projection (`projBase tr` for Base and
  `projLane lid tr` for each lane `lid : Nat`);
- **Base-point existence (Law 5):** when `.lane lid a` is judged at `env`, its
  stamped base point already exists in Base (`a.stamp.base < env .baseTip`);
- **Causal runner readiness:** when `.runner srcLid idx` fires at `env`, the
  judged record slot `idx` on `srcLid` already exists
  (`idx < env (.laneRecLen srcLid)`). Duplicate `.runner srcLid idx` firings are
  allowed anywhere after slot `idx` exists.

From `RowStep.commute_of_disjoint` and `RowStep.write_frame` alone, we prove:
- Pairwise disjoint-footprint commutation across distinct lanes
  (`commute_diff_lanes`), Base vs. any valid lane act (`commute_base_and_lane`),
  runner vs. Base (`commute_runner_and_base`), runner vs. any lane act
  (`commute_runner_and_lane`), and distinct runner slots (`commute_diff_runners`);
- Trace canonicalization by repeated adjacent `RowStep.commute_of_disjoint`
  swaps (`execTrace_bubble_base`, `execTrace_bubble_lane`);
- Universal equivalence of every valid interleaving with `Machine.runBase` and
  `Machine.run` (`replay_matches_fold_machine`) and confluence of any two valid
  interleavings with the same per-line projections
  (`replay_interleaving_confluence`, `replay_interleaving_confluence_v3_empty`);
- Runner firing idempotence (`runner_step_idempotent`) and reaction re-delivery
  idempotence under `idsOnce = true` (`reaction_redelivery_idempotent`);
- Sharpness witnesses (`premature_base_point_changes_record`,
  `same_lane_reorder_changes_record`) showing that neither Law 5's base-point
  existence condition nor per-line order preservation can be dropped.

No `sorry`, no `axiom`, no `partial`, no `opaque`, no `native_decide`.
-/

namespace Fusion

open Machine

/-! ## 1. Bounding Base-snapshot reads of `laneStepQuery` -/

@[simp] private theorem reads_pure_monad {K : Type} {V : K → Type} {α : Type}
    (env : (k : K) → V k) (x : α) :
    (pure x : Query K V α).reads env = [] := rfl

private theorem eval_ite_query {K : Type} {V : K → Type} {α : Type}
    (c : Prop) [Decidable c] (q1 q2 : Query K V α) (env : (k : K) → V k) :
    (if c then q1 else q2).eval env = if c then q1.eval env else q2.eval env := by
  by_cases hc : c <;> simp [hc]

/-- The Base snapshot index addressed by a `BaseKey`. -/
def BaseKey.pt : BaseKey → Nat
  | .policy pt => pt
  | .person pt _ => pt

/-- `noBaseReads q` means `q` never reads any `TableKey.base` row on any environment. -/
def noBaseReads {α : Type} (q : TQuery α) : Prop :=
  ∀ (env : (k : TableKey) → TableVal k) (bk : BaseKey),
    TableKey.base bk ∉ q.reads env

/-- `baseReadsBounded B q` means every `TableKey.base bk` read by `q` has `bk.pt ≤ B`. -/
def baseReadsBounded (B : Nat) {α : Type} (q : TQuery α) : Prop :=
  ∀ (env : (k : TableKey) → TableVal k) (bk : BaseKey),
    TableKey.base bk ∈ q.reads env → bk.pt ≤ B

private theorem noBaseReads_pure {α : Type} (x : α) :
    noBaseReads (pure x : TQuery α) := by
  intro _ _ h; cases h

private theorem noBaseReads_readLane (lk : LaneKey) :
    noBaseReads (readLane lk) := by
  intro _ _ h
  simp only [readLane_eq, Query.reads_read, List.mem_singleton] at h
  cases h

private theorem noBaseReads_readOverlayLane (ws : List TWrite) (lk : LaneKey) :
    noBaseReads (readOverlayLane ws lk) := by
  unfold readOverlayLane readOverlay
  cases latestPending ws (.lane lk) with
  | some v => exact noBaseReads_pure v
  | none =>
    intro _ _ h
    simp only [Query.reads_read, List.mem_singleton] at h
    cases h

private theorem noBaseReads_bind {α β : Type} {q : TQuery α} {f : α → TQuery β}
    (hq : noBaseReads q) (hf : ∀ x, noBaseReads (f x)) :
    noBaseReads (q >>= f) := by
  intro env bk hm
  rw [Query.reads_bind_monad] at hm
  rcases List.mem_append.mp hm with h1 | h2
  · exact hq env bk h1
  · exact hf (q.eval env) env bk h2

private theorem noBaseReads_map {α β : Type} {g : α → β} {q : TQuery α}
    (hq : noBaseReads q) : noBaseReads (g <$> q) := by
  intro env bk hm
  rw [Query.reads_map_monad] at hm
  exact hq env bk hm

private theorem noBaseReads_ite {α : Type} {c : Prop} [Decidable c]
    {q1 q2 : TQuery α} (h1 : noBaseReads q1) (h2 : noBaseReads q2) :
    noBaseReads (if c then q1 else q2) := by
  by_cases hc : c
  · simp only [hc, ↓reduceIte]; exact h1
  · simp only [hc, ↓reduceIte]; exact h2

private theorem noBaseReads_allQuery {α : Type} {f : α → TQuery Bool}
    (hf : ∀ x, noBaseReads (f x)) : ∀ xs : List α, noBaseReads (allQuery f xs)
  | [] => noBaseReads_pure true
  | x :: xs =>
    noBaseReads_bind (hf x) (fun _ =>
      noBaseReads_ite (noBaseReads_allQuery hf xs) (noBaseReads_pure false))

private theorem noBaseReads_anyQuery {α : Type} {f : α → TQuery Bool}
    (hf : ∀ x, noBaseReads (f x)) : ∀ xs : List α, noBaseReads (anyQuery f xs)
  | [] => noBaseReads_pure false
  | x :: xs =>
    noBaseReads_bind (hf x) (fun _ =>
      noBaseReads_ite (noBaseReads_pure true) (noBaseReads_anyQuery hf xs))

private theorem noBaseReads_mapQuery {α β : Type} {f : α → TQuery β}
    (hf : ∀ x, noBaseReads (f x)) : ∀ xs : List α, noBaseReads (mapQuery f xs)
  | [] => noBaseReads_pure []
  | x :: xs =>
    noBaseReads_bind (hf x) (fun y =>
      noBaseReads_bind (noBaseReads_mapQuery hf xs) (fun ys => noBaseReads_pure (y :: ys)))

private theorem noBaseReads_filterMapQuery {α β : Type} {f : α → TQuery (Option β)}
    (hf : ∀ x, noBaseReads (f x)) : ∀ xs : List α, noBaseReads (filterMapQuery f xs)
  | [] => noBaseReads_pure []
  | x :: xs =>
    noBaseReads_bind (hf x) (fun y? =>
      noBaseReads_bind (noBaseReads_filterMapQuery hf xs) (fun ys =>
        match y? with
        | some y => noBaseReads_pure (y :: ys)
        | none => noBaseReads_pure ys))

private theorem noBaseReads_foldlQuery {α β : Type} {f : β → α → TQuery β}
    (hf : ∀ b a, noBaseReads (f b a)) :
    ∀ (xs : List α) (init : β), noBaseReads (foldlQuery f init xs)
  | [], init => noBaseReads_pure init
  | x :: xs, init =>
    noBaseReads_bind (hf init x) (fun b' => noBaseReads_foldlQuery hf xs b')

private theorem baseReadsBounded_of_noBase {α : Type} (B : Nat) {q : TQuery α}
    (hq : noBaseReads q) : baseReadsBounded B q :=
  fun env bk hm => False.elim (hq env bk hm)

private theorem baseReadsBounded_pure {α : Type} (B : Nat) (x : α) :
    baseReadsBounded B (pure x : TQuery α) :=
  baseReadsBounded_of_noBase B (noBaseReads_pure x)

private theorem baseReadsBounded_readBase {B : Nat} {bk : BaseKey} (h : bk.pt ≤ B) :
    baseReadsBounded B (readBase bk) := by
  intro _ bk' hm
  simp only [readBase_eq, Query.reads_read, List.mem_singleton] at hm
  cases hm
  exact h

private theorem baseReadsBounded_bind {B : Nat} {α β : Type}
    {q : TQuery α} {f : α → TQuery β}
    (hq : baseReadsBounded B q) (hf : ∀ x, baseReadsBounded B (f x)) :
    baseReadsBounded B (q >>= f) := by
  intro env bk hm
  rw [Query.reads_bind_monad] at hm
  rcases List.mem_append.mp hm with h1 | h2
  · exact hq env bk h1
  · exact hf (q.eval env) env bk h2

private theorem baseReadsBounded_map {B : Nat} {α β : Type} {g : α → β} {q : TQuery α}
    (hq : baseReadsBounded B q) : baseReadsBounded B (g <$> q) := by
  intro env bk hm
  rw [Query.reads_map_monad] at hm
  exact hq env bk hm

private theorem baseReadsBounded_ite {B : Nat} {α : Type} {c : Prop} [Decidable c]
    {q1 q2 : TQuery α} (h1 : baseReadsBounded B q1) (h2 : baseReadsBounded B q2) :
    baseReadsBounded B (if c then q1 else q2) := by
  by_cases hc : c
  · simp only [hc, ↓reduceIte]; exact h1
  · simp only [hc, ↓reduceIte]; exact h2

private theorem baseReadsBounded_allQuery {B : Nat} {α : Type} {f : α → TQuery Bool}
    (hf : ∀ x, baseReadsBounded B (f x)) :
    ∀ xs : List α, baseReadsBounded B (allQuery f xs)
  | [] => baseReadsBounded_pure B true
  | x :: xs =>
    baseReadsBounded_bind (hf x) (fun _ =>
      baseReadsBounded_ite
        (baseReadsBounded_allQuery hf xs) (baseReadsBounded_pure B false))

private theorem baseReadsBounded_anyQuery {B : Nat} {α : Type} {f : α → TQuery Bool}
    (hf : ∀ x, baseReadsBounded B (f x)) :
    ∀ xs : List α, baseReadsBounded B (anyQuery f xs)
  | [] => baseReadsBounded_pure B false
  | x :: xs =>
    baseReadsBounded_bind (hf x) (fun _ =>
      baseReadsBounded_ite
        (baseReadsBounded_pure B true) (baseReadsBounded_anyQuery hf xs))

/-! ### `noBaseReads` for all lane-only queries -/

local macro "step_noBase_core" : tactic =>
  `(tactic| (
      (try dsimp only)
      first
      | apply noBaseReads_pure
      | apply noBaseReads_readLane
      | apply noBaseReads_readOverlayLane
      | refine noBaseReads_bind ?_ (fun _ => ?_)
      | apply noBaseReads_map
      | apply noBaseReads_ite
      | refine noBaseReads_allQuery (fun _ => ?_) _
      | refine noBaseReads_anyQuery (fun _ => ?_) _
      | refine noBaseReads_mapQuery (fun _ => ?_) _
      | refine noBaseReads_filterMapQuery (fun _ => ?_) _
      | refine noBaseReads_foldlQuery (fun _ _ => ?_) _ _
      | split))

private theorem noBaseReads_walkChainLive :
    ∀ (fuel : Nat) (curr : Id), noBaseReads (walkChainLive fuel curr)
  | 0, _ => noBaseReads_pure false
  | fuel + 1, curr => by
    unfold walkChainLive
    repeat (first | apply noBaseReads_walkChainLive fuel | step_noBase_core)

private theorem noBaseReads_tableStands (i : Id) : noBaseReads (tableStands i) := by
  unfold tableStands
  repeat (first | apply noBaseReads_walkChainLive | step_noBase_core)

private theorem noBaseReads_tableRootHolder (i : Id) : noBaseReads (tableRootHolder i) := by
  unfold tableRootHolder; repeat step_noBase_core

private theorem noBaseReads_tableChainLength (i : Id) : noBaseReads (tableChainLength i) := by
  unfold tableChainLength; repeat step_noBase_core

private theorem noBaseReads_walkLenderAbove (who : Party) :
    ∀ (fuel : Nat) (curr : Id), noBaseReads (walkLenderAbove who fuel curr)
  | 0, _ => noBaseReads_pure false
  | fuel + 1, curr => by
    unfold walkLenderAbove
    repeat (first | apply noBaseReads_walkLenderAbove who fuel | step_noBase_core)

private theorem noBaseReads_tableLenderAbove (who : Party) (e : Id) :
    noBaseReads (tableLenderAbove who e) := by
  unfold tableLenderAbove
  repeat (first | apply noBaseReads_walkLenderAbove | step_noBase_core)

private theorem noBaseReads_tableStood (a : Act) : noBaseReads (tableStood a) := by
  unfold tableStood; repeat step_noBase_core

private theorem noBaseReads_tableActRoot (a : Act) : noBaseReads (tableActRoot a) := by
  unfold tableActRoot
  repeat (first | apply noBaseReads_tableStood | apply noBaseReads_tableRootHolder | step_noBase_core)

private theorem noBaseReads_tableMaySee (who : Party) (pl : Place) :
    noBaseReads (tableMaySee who pl) := by
  unfold tableMaySee
  repeat (first | apply noBaseReads_tableStands | step_noBase_core)

private theorem noBaseReads_tableOwnerState : noBaseReads tableOwnerState := by
  unfold tableOwnerState; repeat step_noBase_core

private theorem noBaseReads_tableIsBase : noBaseReads tableIsBase := by
  unfold tableIsBase; repeat step_noBase_core

private theorem noBaseReads_tableUnmade : noBaseReads tableUnmade := by
  unfold tableUnmade; repeat step_noBase_core

private theorem noBaseReads_tableInBase (t : Table) : noBaseReads (tableInBase t) := by
  unfold tableInBase
  repeat (first | exact noBaseReads_tableIsBase | exact noBaseReads_tableUnmade | step_noBase_core)

private theorem noBaseReads_tableOpenFor (t : Table) : noBaseReads (tableOpenFor t) := by
  unfold tableOpenFor
  repeat (first | exact noBaseReads_tableUnmade | step_noBase_core)

private theorem noBaseReads_tableStaleUnder (m : Stale) (pl : Place) (st : Start) (x : Id) :
    noBaseReads (tableStaleUnder m pl st x) := by
  unfold tableStaleUnder; repeat step_noBase_core

private theorem noBaseReads_tableNamesOk (m : Stale) (pl : Place) (st : Start) :
    noBaseReads (tableNamesOk m pl st) := by
  unfold tableNamesOk
  repeat (first | apply noBaseReads_tableStaleUnder | step_noBase_core)

private theorem noBaseReads_tableLiveWith (m : Stale) (a : Act) :
    noBaseReads (tableLiveWith m a) := by
  unfold tableLiveWith
  repeat (first | apply noBaseReads_tableStands | apply noBaseReads_tableNamesOk | step_noBase_core)

private theorem noBaseReads_tablePlaced (t : Table) (a : Act) :
    noBaseReads (tablePlaced t a) := by
  unfold tablePlaced; repeat step_noBase_core

private theorem noBaseReads_tableTimedOut (timer : Option Nat) (now : Stamp) (p : Nat) :
    noBaseReads (tableTimedOut timer now p) := by
  unfold tableTimedOut; repeat step_noBase_core

private theorem noBaseReads_tableBySilence (a : Act) (now : Stamp) (os : OwnerState)
    (voters : List Id) : noBaseReads (tableBySilence a now os voters) := by
  unfold tableBySilence
  repeat (first | apply noBaseReads_tableTimedOut | step_noBase_core)

private theorem noBaseReads_tableTBacked (t : Table) (a : Act) (now : Stamp) :
    noBaseReads (tableTBacked t a now) := by
  unfold tableTBacked
  repeat (first | exact noBaseReads_tableOwnerState | apply noBaseReads_tableBySilence | step_noBase_core)

private theorem noBaseReads_tableSeatsAccount (a : Act) (os : OwnerState) :
    noBaseReads (tableSeatsAccount a os) := by
  unfold tableSeatsAccount; repeat step_noBase_core

private theorem noBaseReads_tableVoiceSigned (t : Table) (c : Content) :
    noBaseReads (tableVoiceSigned t c) := by
  unfold tableVoiceSigned
  repeat (first | exact noBaseReads_tableIsBase | exact noBaseReads_tableOwnerState | step_noBase_core)

private theorem noBaseReads_tableMakes (t : Table) (a : Act) :
    noBaseReads (tableMakes t a) := by
  unfold tableMakes
  repeat (first | exact noBaseReads_tableUnmade | step_noBase_core)

private theorem noBaseReads_tableMustSign (t : Table) (a : Act) :
    noBaseReads (tableMustSign t a) := by
  unfold tableMustSign
  repeat (first | exact noBaseReads_tableUnmade | exact noBaseReads_tableIsBase
                | exact noBaseReads_tableOwnerState | step_noBase_core)

private theorem noBaseReads_tableGiverByName (who : Party) (it : Item) :
    noBaseReads (tableGiverByName who it) := by
  unfold tableGiverByName
  repeat (first | apply noBaseReads_tableStands | step_noBase_core)

private theorem noBaseReads_tableEndBacked (t : Table) (a : Act) (now : Stamp)
    (mine : List Item) (e : Id) : noBaseReads (tableEndBacked t a now mine e) := by
  unfold tableEndBacked
  repeat (first | apply noBaseReads_tableStands | apply noBaseReads_tableGiverByName
                | apply noBaseReads_tableLenderAbove | apply noBaseReads_tableTBacked
                | step_noBase_core)

private theorem noBaseReads_tableEndLevel (t : Table) (e : Id) :
    noBaseReads (tableEndLevel t e) := by
  unfold tableEndLevel; repeat step_noBase_core

private theorem noBaseReads_tableSilentShape (c : Content) :
    noBaseReads (tableSilentShape c) := by
  unfold tableSilentShape
  repeat (first | exact noBaseReads_tableOwnerState | step_noBase_core)

private theorem noBaseReads_tableContentLevel (t : Table) (c : Content) :
    noBaseReads (tableContentLevel t c) := by
  unfold tableContentLevel
  repeat (first | apply noBaseReads_tableSilentShape | apply noBaseReads_tableEndLevel | step_noBase_core)

private theorem noBaseReads_tableActLevel (t : Table) (a : Act) :
    noBaseReads (tableActLevel t a) := by
  unfold tableActLevel
  repeat (first | apply noBaseReads_tableContentLevel | apply noBaseReads_tableEndLevel | step_noBase_core)

private theorem noBaseReads_tableLevelAt (t : Table) (now : Stamp) (a : Act) :
    noBaseReads (tableLevelAt t now a) := by
  unfold tableLevelAt
  repeat (first | exact noBaseReads_tableOwnerState | apply noBaseReads_tableBySilence
                | apply noBaseReads_tableActLevel | step_noBase_core)

private theorem noBaseReads_tableJudgingPoint (t : Table) (a : Act) :
    noBaseReads (tableJudgingPoint t a) := by
  unfold tableJudgingPoint
  repeat (first | apply noBaseReads_tableMaySee | step_noBase_core)

private theorem noBaseReads_tableRulesOf (t : Table) (pl : Place) :
    noBaseReads (tableRulesOf t pl) := by
  unfold tableRulesOf; repeat step_noBase_core

private theorem noBaseReads_tableRuleObjects (bySee canSee : Bool) (pl : Place)
    (r : Rule) (st : Start) :
    noBaseReads (tableRuleObjects bySee canSee pl r st) := by
  unfold tableRuleObjects
  repeat (first | apply noBaseReads_tableStaleUnder | step_noBase_core)

private theorem noBaseReads_tableCauseOk (a : Act) : noBaseReads (tableCauseOk a) := by
  unfold tableCauseOk; repeat step_noBase_core

private theorem noBaseReads_startCore (ws0 : List TWrite) (it : Item) :
    noBaseReads (startCore ws0 it) := by
  unfold startCore; repeat step_noBase_core

private theorem noBaseReads_startPlace (ws0 : List TWrite) (it : Item) :
    noBaseReads (startPlace ws0 it) := by
  unfold startPlace; repeat step_noBase_core

private theorem noBaseReads_startQuota (ws0 : List TWrite) (it : Item) :
    noBaseReads (startQuota ws0 it) := by
  unfold startQuota; repeat step_noBase_core

private theorem noBaseReads_startGov (ws0 : List TWrite) (it : Item) :
    noBaseReads (startGov ws0 it) := by
  unfold startGov; repeat step_noBase_core

private theorem noBaseReads_startRights (ws0 : List TWrite) (it : Item) :
    noBaseReads (startRights ws0 it) := by
  unfold startRights; repeat step_noBase_core

private theorem noBaseReads_startChallenge (t : Table) (ws0 : List TWrite) (it : Item) :
    noBaseReads (startChallenge t ws0 it) := by
  unfold startChallenge; repeat step_noBase_core

private theorem noBaseReads_startBase (ws0 : List TWrite) (it : Item) :
    noBaseReads (startBase ws0 it) := by
  unfold startBase; repeat step_noBase_core

private theorem noBaseReads_pushStartWrites (t : Table) (ws : List TWrite) (it : Item) :
    noBaseReads (pushStartWrites t ws it) := by
  unfold pushStartWrites
  repeat (first | apply noBaseReads_startCore | apply noBaseReads_startPlace
                | apply noBaseReads_startQuota | apply noBaseReads_startGov
                | apply noBaseReads_startRights | apply noBaseReads_startChallenge
                | apply noBaseReads_startBase | step_noBase_core)

private theorem noBaseReads_pushEndWrites (ws : List TWrite) (e : Id) :
    noBaseReads (pushEndWrites ws e) := by
  unfold pushEndWrites; repeat step_noBase_core

/-! ### `baseReadsBounded` for the Base-reading queries -/

private theorem baseReadsBounded_queryPure {α : Type} (B : Nat) (x : α) :
    baseReadsBounded B (Query.pure x) :=
  baseReadsBounded_pure B x

local macro "step_baseBounded_fast_leaves" : tactic =>
  `(tactic| (
      (try dsimp only)
      (apply baseReadsBounded_of_noBase;
       first
       | with_reducible apply noBaseReads_readLane
       | with_reducible exact noBaseReads_tableIsBase
       | with_reducible exact noBaseReads_tableOwnerState
       | with_reducible exact noBaseReads_tableUnmade
       | with_reducible apply noBaseReads_tableInBase
       | with_reducible apply noBaseReads_tableOpenFor
       | with_reducible apply noBaseReads_tableMakes
       | with_reducible apply noBaseReads_tableMustSign
       | with_reducible apply noBaseReads_tablePlaced
       | with_reducible apply noBaseReads_tableStood
       | with_reducible apply noBaseReads_tableActRoot
       | with_reducible apply noBaseReads_tableChainLength
       | with_reducible apply noBaseReads_tableTBacked
       | with_reducible apply noBaseReads_tableSeatsAccount
       | with_reducible apply noBaseReads_tableVoiceSigned
       | with_reducible apply noBaseReads_tableLevelAt
       | with_reducible apply noBaseReads_tableMaySee
       | with_reducible apply noBaseReads_tableRulesOf
       | with_reducible apply noBaseReads_tableRuleObjects
       | with_reducible apply noBaseReads_tableLiveWith
       | with_reducible apply noBaseReads_tableEndBacked
       | (with_reducible apply noBaseReads_filterMapQuery; intro _; apply noBaseReads_readLane))))

local macro "step_baseBounded_combinators" : tactic =>
  `(tactic| (
      (try dsimp only)
      first
      | step_baseBounded_fast_leaves
      | apply baseReadsBounded_pure
      | apply baseReadsBounded_queryPure
      | (apply baseReadsBounded_readBase; dsimp only [BaseKey.pt]; assumption)
      | refine baseReadsBounded_bind ?_ (fun _ => ?_)
      | apply baseReadsBounded_map
      | apply baseReadsBounded_ite
      | refine baseReadsBounded_allQuery (fun _ => ?_) _
      | refine baseReadsBounded_anyQuery (fun _ => ?_) _))

local macro "step_baseBounded_leaves" : tactic =>
  `(tactic| split)

private theorem baseReadsBounded_tableSigned {B : Nat} (a : Act) {siPt : Nat}
    (hsi : siPt ≤ B) : baseReadsBounded B (tableSigned a siPt) := by
  unfold tableSigned
  repeat (first | step_baseBounded_combinators | step_baseBounded_leaves)

private theorem baseReadsBounded_tablePayloadOk {B : Nat} (t : Table) (a : Act)
    {siPt : Nat} (hsi : siPt ≤ B) (st : Start) :
    baseReadsBounded B (tablePayloadOk t a siPt st) := by
  unfold tablePayloadOk
  repeat (first | with_reducible exact baseReadsBounded_tableSigned a hsi
                | step_baseBounded_combinators
                | step_baseBounded_leaves)

private theorem ite_bind_eq {α β : Type} (c : Prop) [Decidable c]
    (q1 q2 : TQuery α) (jp : α → TQuery β) :
    (if c then q1 >>= jp else q2 >>= jp) = ((if c then q1 else q2) >>= jp) := by
  by_cases hc : c <;> simp [hc]

private theorem baseReadsBounded_tableStartBacked {B : Nat} (t : Table) (a : Act)
    (now : Stamp) {siPt : Nat} (hsi : siPt ≤ B) (mine : List Item) (st : Start) :
    baseReadsBounded B (tableStartBacked t a now siPt mine st) := by
  unfold tableStartBacked
  dsimp only
  simp only [ite_bind_eq]
  repeat (first | with_reducible apply baseReadsBounded_tablePayloadOk _ _ hsi
                | with_reducible exact baseReadsBounded_tableSigned a hsi
                | step_baseBounded_combinators
                | step_baseBounded_leaves)

private theorem baseReadsBounded_tableBacked {B : Nat} (t : Table) (a : Act)
    (now : Stamp) {siPt : Nat} (hsi : siPt ≤ B) :
    baseReadsBounded B (tableBacked t a now siPt) := by
  unfold tableBacked
  repeat (first | with_reducible exact baseReadsBounded_tableSigned a hsi
                | with_reducible apply baseReadsBounded_tableStartBacked _ _ _ hsi
                | step_baseBounded_combinators
                | step_baseBounded_leaves)

private theorem baseReadsBounded_tableMayMake {B : Nat} {nowPt : Nat}
    (hnow : nowPt ≤ B) (a : Act) :
    baseReadsBounded B (tableMayMake nowPt a) := by
  unfold tableMayMake
  repeat (first | step_baseBounded_combinators | step_baseBounded_leaves)

private theorem baseReadsBounded_tableRefuser {B : Nat} (t : Table) (a : Act)
    {now : Stamp} (hnow : now.base ≤ B) :
    baseReadsBounded B (tableRefuser t a now) := by
  unfold tableRefuser
  repeat (first | with_reducible exact baseReadsBounded_tableMayMake hnow a
                | step_baseBounded_combinators
                | step_baseBounded_leaves)

theorem tableJudgingPoint_base_le (t : Table) (a : Act)
    (env : (k : TableKey) → TableVal k) :
    ((tableJudgingPoint t a).eval env).base ≤
      max a.stamp.base (env (.lane (.reached a.place))).base := by
  unfold tableJudgingPoint
  by_cases hb : (t.blindAtOwnStamp && a.place != .fixed) = true
  · simp only [hb, ↓reduceIte, Query.eval_bind_monad]
    by_cases hs : (!(tableMaySee a.sender.who a.place).eval env) = true
    · simp only [hs, ↓reduceIte, Query.eval_pure_monad]
      exact Nat.le_max_left _ _
    · simp only [hs, Bool.false_eq_true, ↓reduceIte, Query.eval_bind_monad,
        Query.eval_pure_monad, readLane_eq, Query.eval_read]
      exact Nat.le_refl _
  · simp only [hb, Bool.false_eq_true, ↓reduceIte, Query.eval_bind_monad,
      Query.eval_pure_monad, readLane_eq, Query.eval_read]
    exact Nat.le_refl _

/-- **Base-Read Bound for `laneStepQuery`.**
Every `TableKey.base bk` dynamically read by `laneStepQuery t a` on `env` has
`bk.pt ≤ max a.stamp.base (env (.lane (.reached a.place))).base`. In particular,
whenever both `a.stamp.base < L` and `(env (.lane (.reached a.place))).base < L`,
`laneStepQuery t a` never reads any Base snapshot at point `≥ L`. -/
theorem laneStepQuery_baseReads_le (t : Table) (a : Act)
    (env : (k : TableKey) → TableVal k) (bk : BaseKey)
    (hmem : TableKey.base bk ∈ (laneStepQuery t a).reads env) :
    bk.pt ≤ max a.stamp.base (env (.lane (.reached a.place))).base := by
  let B := max a.stamp.base (env (.lane (.reached a.place))).base
  have hjudge : TableKey.base bk ∈ (tableJudge t a).reads env → bk.pt ≤ B := by
    unfold tableJudge
    rw [Query.reads_bind_monad]
    intro hm
    rcases List.mem_append.mp hm with h1 | h2
    · exact False.elim (noBaseReads_tableJudgingPoint t a env bk h1)
    · have hnow : ((tableJudgingPoint t a).eval env).base ≤ B :=
        tableJudgingPoint_base_le t a env
      have hsi : (if t.signInAtJudging then ((tableJudgingPoint t a).eval env).base else a.stamp.base) ≤ B := by
        split
        · exact hnow
        · exact Nat.le_max_left _ _
      suffices hrest : baseReadsBounded B _ from hrest env bk h2
      repeat (first | with_reducible exact baseReadsBounded_tableBacked t a _ hsi
                    | with_reducible exact baseReadsBounded_tableRefuser t a hnow
                    | step_baseBounded_combinators
                    | step_baseBounded_leaves)
  have hans : TableKey.base bk ∈ (tableAnswer t a).reads env → bk.pt ≤ B := by
    unfold tableAnswer
    by_cases h1 : (!t.idsOnce) = true
    · simp only [h1, ↓reduceIte, Query.reads_map_monad]
      exact hjudge
    · simp only [h1, Bool.false_eq_true, ↓reduceIte]
      by_cases h2 : (!a.idOk) = true
      · simp only [h2, ↓reduceIte, reads_pure_monad]
        intro h; cases h
      · simp only [h2, Bool.false_eq_true, ↓reduceIte, Query.reads_bind_monad]
        intro hm
        rcases List.mem_append.mp hm with hr1 | hr2
        · exact False.elim (noBaseReads_readLane (.actHeld a.id) env bk hr1)
        · cases hact : (readLane (.actHeld a.id)).eval env with
          | some _ =>
            rw [hact] at hr2
            simp only [reads_pure_monad] at hr2; cases hr2
          | none =>
            rw [hact] at hr2
            dsimp only at hr2
            by_cases hc : t.causes = true
            · simp only [hc, ↓reduceIte, Query.reads_bind_monad] at hr2
              rcases List.mem_append.mp hr2 with hc1 | hc2
              · exact False.elim (noBaseReads_tableCauseOk a env bk hc1)
              · by_cases hcok : (!(tableCauseOk a).eval env) = true
                · simp only [hcok, ↓reduceIte, reads_pure_monad] at hc2; cases hc2
                · simp only [hcok, Bool.false_eq_true, ↓reduceIte, Query.reads_map_monad] at hc2
                  exact hjudge hc2
            · simp only [hc, Bool.false_eq_true, ↓reduceIte, Query.reads_map_monad] at hr2
              exact hjudge hr2
  unfold laneStepQuery at hmem
  rw [Query.reads_bind_monad] at hmem
  rcases List.mem_append.mp hmem with h1 | h2
  · exact hans h1
  · suffices hpost : noBaseReads _ from False.elim (hpost env bk h2)
    repeat (first | apply noBaseReads_tableJudgingPoint
                  | apply noBaseReads_tableActRoot
                  | apply noBaseReads_pushStartWrites
                  | apply noBaseReads_pushEndWrites
                  | step_noBase_core)

/-! ## 2. Unified multi-line + Base + core runner table space -/

/-- Unified row keys across the Base line, Base policy/standing snapshots,
arbitrarily many concurrent lanes `lid : Nat`, and the core's runner state. -/
inductive SysKey where
  | baseLine (k : LaneKey)
  | baseRecord
  | baseTip
  | baseActivePersons
  | baseSnap (bk : BaseKey)
  | lane (lid : Nat) (k : LaneKey)
  | laneRecLen (lid : Nat)
  | laneRec (lid : Nat) (idx : Nat)
  | runnerDone (srcLid : Nat) (idx : Nat)
  | runnerOutbox (srcLid : Nat) (idx : Nat)
deriving DecidableEq, Repr

/-- Value type stored at each `SysKey`. -/
@[reducible] def SysVal : SysKey → Type
  | .baseLine k => LaneVal k
  | .baseRecord => List Judged
  | .baseTip => Nat
  | .baseActivePersons => List Nat
  | .baseSnap bk => BaseVal bk
  | .lane _ k => LaneVal k
  | .laneRecLen _ => Nat
  | .laneRec _ _ => Option Judged
  | .runnerDone _ _ => Bool
  | .runnerOutbox _ _ => List (Nat × Act)

abbrev SysEnv := (k : SysKey) → SysVal k
abbrev SysQuery := Query SysKey SysVal
abbrev SysWrite := RowWrite SysKey SysVal

/-- Stored reaction specification fired by the core's runner (laws 42, 44, 45). -/
structure ReactionSpec where
  rxId : Nat
  targetLane : Nat
  place : Place
  starts : List Start := []
  ends : List Id := []
  standsOn : List Id := []
deriving DecidableEq, Repr

/-- The core's runner stamps a stored reaction fired by a taken `Judged` act `j`
on lane `srcLid` with `ActId.caused (.reaction spec.rxId) j.act.id` and `Cause`
(laws 42, 44, 45). -/
def stampReaction (srcLid : Nat) (j : Judged) (spec : ReactionSpec) : Nat × Act :=
  let prevDepth := (j.act.cause.map (·.depth)).getD 0
  (spec.targetLane,
   { id := .caused (.reaction spec.rxId) j.act.id
     sender := { who := .reaction spec.rxId }
     place := spec.place
     stamp := j.point
     starts := spec.starts
     ends := spec.ends
     standsOn := spec.standsOn
     cause := some { act := j.act.id
                     place := if spec.targetLane == srcLid then some j.act.place else none
                     depth := prevDepth + 1 } })

@[simp] theorem stampReaction_idOk (srcLid : Nat) (j : Judged) (spec : ReactionSpec) :
    (stampReaction srcLid j spec).2.idOk = true := by
  simp [stampReaction, Act.idOk, ActId.sender]

@[simp] theorem stampReaction_base_eq (srcLid : Nat) (j : Judged) (spec : ReactionSpec) :
    (stampReaction srcLid j spec).2.stamp.base = j.point.base := rfl

/-- Canonical runner outbox generator from a table of `ReactionSpec`s. -/
def stampReactions (specs : Nat → Judged → List ReactionSpec)
    (srcLid : Nat) (j : Judged) : List (Nat × Act) :=
  (specs srcLid j).map (stampReaction srcLid j)

/-- Key embedding for judging a Base act at current `baseTip = L`: `LaneKey`s
map to `.baseLine`, and `BaseKey`s clamp to `min pt (L - 1)` (matching
`BaseRecord.at` on the `L` existing Base snapshots `0 .. L - 1`). -/
def baseTableKey (L : Nat) : TableKey → SysKey
  | .lane k => .baseLine k
  | .base (.policy pt) => .baseSnap (.policy (min pt (L - 1)))
  | .base (.person pt p) => .baseSnap (.person (min pt (L - 1)) p)

def baseTableCast (L : Nat) : ∀ k : TableKey, SysVal (baseTableKey L k) → TableVal k
  | .lane _, v => v
  | .base (.policy _), v => v
  | .base (.person _ _), v => v

/-- Key embedding for judging an act on lane `lid`: `LaneKey`s map to
`.lane lid`, and `BaseKey`s map directly (unclamped) to `.baseSnap` — never
reading `.baseTip`, `.baseLine`, or any other lane. -/
def laneTableKey (lid : Nat) : TableKey → SysKey
  | .lane k => .lane lid k
  | .base bk => .baseSnap bk

def laneTableCast (lid : Nat) : ∀ k : TableKey, SysVal (laneTableKey lid k) → TableVal k
  | .lane _, v => v
  | .base _, v => v

def liftBaseWrites : List TWrite → List SysWrite
  | [] => []
  | ⟨.lane lk, v⟩ :: rest => ⟨.baseLine lk, v⟩ :: liftBaseWrites rest
  | ⟨.base _, _⟩ :: rest => liftBaseWrites rest

def liftLaneWrites (lid : Nat) : List TWrite → List SysWrite
  | [] => []
  | ⟨.lane lk, v⟩ :: rest => ⟨.lane lid lk, v⟩ :: liftLaneWrites lid rest
  | ⟨.base _, _⟩ :: rest => liftLaneWrites lid rest

/-- Extract `PolicyScalars` from Base's updated `.baseLine` overlay (5 point reads). -/
def queryBasePolicyScalars (wsBase : List SysWrite) : SysQuery PolicyScalars := do
  let ways ← readOverlay wsBase (.baseLine .baseWays)
  let ml ← readOverlay wsBase (.baseLine .baseMaxLends)
  let cap ← readOverlay wsBase (.baseLine .baseCap)
  let gr ← readOverlay wsBase (.baseLine .baseGlobalRules)
  let lb ← readOverlay wsBase (.baseLine .baseLanesByRight)
  pure { ways := ways.map (·.2)
         maxLends := ml
         cap := cap
         globalRules := gr.filterMap (·.2)
         lanesByRight := lb }

/-- Extract `PersonStanding` for `p` from Base's updated `.baseLine` overlay (3 point reads). -/
def queryBasePersonStanding (wsBase : List SysWrite) (p : Nat) : SysQuery PersonStanding := do
  let si ← readOverlay wsBase (.baseLine (.personSignedIn p))
  let lk ← readOverlay wsBase (.baseLine (.liveKeys p))
  let pm ← readOverlay wsBase (.baseLine (.personMakers p))
  pure { signedIn := si
         keys := lk.filterMap (·.2)
         makersFor := pm.map (fun _ => .person p) }

/-- Map a list through a `SysQuery` action. -/
def sysMapQuery {α β : Type} (f : α → SysQuery β) : List α → SysQuery (List β)
  | [] => pure []
  | x :: xs => do
    let y ← f x
    let ys ← sysMapQuery f xs
    pure (y :: ys)

/-- Persons newly mentioned in `starts` on Base standing items (`.key`, `.vault`, `.maker`). -/
def mentionedBasePersons (starts : List Start) : List Nat :=
  starts.filterMap (fun st =>
    if st.kind == .key || st.kind == .vault || st.kind == .maker then
      match st.holder with | .person p => some p | _ => none
    else none)

/-- One system event in a multi-line + Base + runner execution. -/
inductive SysEvent where
  | base (a : Act)
  | lane (lid : Nat) (a : Act)
  | runner (srcLid : Nat) (idx : Nat)
deriving DecidableEq, Repr

def SysEvent.isBase : SysEvent → Bool
  | .base _ => true
  | _ => false

def baseRecWrites (r : List Judged) : Option Judged → List SysWrite
  | some j => [⟨.baseRecord, r ++ [j]⟩]
  | none => []

def laneRecWrites (lid idx : Nat) : Option Judged → List SysWrite
  | some j => [⟨.laneRec lid idx, some j⟩, ⟨.laneRecLen lid, idx + 1⟩]
  | none => []

/-- **One system transition step as a `RowStep SysKey SysVal Unit`.** -/
def sysEventStep (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (ev : SysEvent) : RowStep SysKey SysVal Unit :=
  show SysQuery (Unit × List SysWrite) from
  match ev with
  | .base a => do
    let L ← Query.read .baseTip
    let a' := if t.baseAtOwnPosition then
        { a with stamp := { a.stamp with base := L } }
      else a
    let stepRes ← (laneStepQuery t a').mapKeys (baseTableKey L) (baseTableCast L)
    let j? := stepRes.1.2
    let ws := stepRes.2
    let wsBase := liftBaseWrites ws
    let r ← Query.read .baseRecord
    let recWrites := baseRecWrites r j?
    let prevActive ← Query.read .baseActivePersons
    let active' := dedupNat (prevActive ++ mentionedBasePersons a'.starts)
    let psc ← queryBasePolicyScalars wsBase
    let psts ← sysMapQuery (fun p => do
        let pst ← queryBasePersonStanding wsBase p
        pure (⟨.baseSnap (.person L p), pst⟩ : SysWrite)) active'
    pure ((),
      wsBase ++ recWrites ++
      [⟨.baseActivePersons, active'⟩, ⟨.baseSnap (.policy L), psc⟩] ++
      psts ++ [⟨.baseTip, L + 1⟩])
  | .lane lid a => do
    let stepRes ← (laneStepQuery t a).mapKeys (laneTableKey lid) (laneTableCast lid)
    let j? := stepRes.1.2
    let ws := stepRes.2
    let wsLane := liftLaneWrites lid ws
    let idx ← Query.read (.laneRecLen lid)
    let recWrites := laneRecWrites lid idx j?
    pure ((), wsLane ++ recWrites)
  | .runner srcLid idx => do
    let done ← Query.read (.runnerDone srcLid idx)
    if done then
      pure ((), [])
    else
      let j? ← Query.read (.laneRec srcLid idx)
      let out := match j? with
        | some j => if j.verdict == Verdict.taken then outboxFor srcLid j else []
        | none => []
      pure ((), [⟨.runnerDone srcLid idx, true⟩, ⟨.runnerOutbox srcLid idx, out⟩])

/-- Execute one `SysEvent` on `env`. -/
def execEvent (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (ev : SysEvent) : SysEnv :=
  ((sysEventStep t outboxFor ev).exec env).1

/-- Execute a trace of `SysEvent`s from `env0`. -/
def execTrace (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env0 : SysEnv) (tr : List SysEvent) : SysEnv :=
  tr.foldl (execEvent t outboxFor) env0

@[simp] theorem execTrace_nil (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) : execTrace t outboxFor env [] = env := rfl

@[simp] theorem execTrace_cons (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (ev : SysEvent) (rest : List SysEvent) :
    execTrace t outboxFor env (ev :: rest) =
      execTrace t outboxFor (execEvent t outboxFor env ev) rest := rfl

theorem execTrace_append (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (tr₁ tr₂ : List SysEvent) :
    execTrace t outboxFor env (tr₁ ++ tr₂) =
      execTrace t outboxFor (execTrace t outboxFor env tr₁) tr₂ :=
  List.foldl_append

/-- Per-line act projections of a global event trace. -/
def projBase : List SysEvent → List Act
  | [] => []
  | .base a :: rest => a :: projBase rest
  | _ :: rest => projBase rest

def projLane (lid : Nat) : List SysEvent → List Act
  | [] => []
  | .lane lid' a :: rest =>
    if lid' == lid then a :: projLane lid rest else projLane lid rest
  | _ :: rest => projLane lid rest

def nonBaseEvents (tr : List SysEvent) : List SysEvent :=
  tr.filter (fun ev => !ev.isBase)

def otherNonBaseEvents (lid : Nat) (tr : List SysEvent) : List SysEvent :=
  tr.filter (fun
    | .lane lid' _ => lid' != lid
    | _ => true)

/-- Read lane `lid`'s materialized `List Judged` record out of `SysEnv`. -/
def extractLaneRecord (env : SysEnv) (lid : Nat) : List Judged :=
  (List.range (env (.laneRecLen lid))).filterMap (fun i => env (.laneRec lid i))

/-- Initial `SysEnv` from Base bootstrap state `sBase` and per-lane initial
states `initLane : Nat → State`. Snapshot `0` holds `policyOf sBase`; future
person snapshot slots `pt + 1` start at default `{}`. -/
def initSysEnv (t : Table) (sBase : State) (initLane : Nat → State) : SysEnv
  | .baseLine k => (LaneTables.ofState t sBase).get k
  | .baseRecord => []
  | .baseTip => 1
  | .baseActivePersons =>
    dedupNat (sBase.started.filterMap (fun it =>
      if it.kind == .key || it.kind == .vault || it.kind == .maker then
        match it.holder with | .person p => some p | _ => none
      else none))
  | .baseSnap (.policy 0) => PolicyScalars.ofPolicy (policyOf sBase)
  | .baseSnap (.policy (_ + 1)) => {}
  | .baseSnap (.person 0 p) => PersonStanding.ofPolicy (policyOf sBase) p
  | .baseSnap (.person (_ + 1) _) => {}
  | .lane lid k => (LaneTables.ofState t (initLane lid)).get k
  | .laneRecLen _ => 0
  | .laneRec _ _ => none
  | .runnerDone _ _ => false
  | .runnerOutbox _ _ => []

/-! ## 3. Read/write footprints and pairwise commutation from `RowStep.commute_of_disjoint` -/

/-- Over-approximation of `.base a`'s read keys when `env .baseTip = L`. -/
def isBaseStepReadKey (L : Nat) : SysKey → Prop
  | .baseTip | .baseRecord | .baseActivePersons | .baseLine _ => True
  | .baseSnap bk => bk.pt ≤ L - 1
  | _ => False

/-- Over-approximation of `.base a`'s write keys when `env .baseTip = L`. -/
def isBaseStepWriteKey (L : Nat) : SysKey → Prop
  | .baseTip | .baseRecord | .baseActivePersons | .baseLine _ => True
  | .baseSnap bk => bk.pt = L
  | _ => False

/-- Over-approximation of `.lane lid a`'s read keys with Base-point bound `B`. -/
def isLaneStepReadKey (lid B : Nat) : SysKey → Prop
  | .lane lid' _ => lid' = lid
  | .laneRecLen lid' => lid' = lid
  | .baseSnap bk => bk.pt ≤ B
  | _ => False

/-- Over-approximation of `.lane lid a`'s write keys when `env (.laneRecLen lid) = rlen`. -/
def isLaneStepWriteKey (lid rlen : Nat) : SysKey → Prop
  | .lane lid' _ => lid' = lid
  | .laneRecLen lid' => lid' = lid
  | .laneRec lid' idx => lid' = lid ∧ idx = rlen
  | _ => False

/-- Over-approximation of `.runner srcLid idx`'s read keys. -/
def isRunnerReadKey (srcLid idx : Nat) : SysKey → Prop
  | .runnerDone s i => s = srcLid ∧ i = idx
  | .laneRec s i => s = srcLid ∧ i = idx
  | _ => False

/-- Over-approximation of `.runner srcLid idx`'s write keys. -/
def isRunnerWriteKey (srcLid idx : Nat) : SysKey → Prop
  | .runnerDone s i => s = srcLid ∧ i = idx
  | .runnerOutbox s i => s = srcLid ∧ i = idx
  | _ => False

private theorem liftBaseWrites_keys :
    ∀ (ws : List TWrite) (k : SysKey),
      k ∈ (liftBaseWrites ws).map (·.1) → ∃ lk, k = .baseLine lk
  | [], _, h => by cases h
  | ⟨.lane lk, _⟩ :: rest, k, h => by
    simp only [liftBaseWrites, List.map_cons, List.mem_cons] at h
    rcases h with rfl | hrest
    · exact ⟨lk, rfl⟩
    · exact liftBaseWrites_keys rest k hrest
  | ⟨.base _, _⟩ :: rest, k, h => by
    simp only [liftBaseWrites] at h
    exact liftBaseWrites_keys rest k h

private theorem liftLaneWrites_keys (lid : Nat) :
    ∀ (ws : List TWrite) (k : SysKey),
      k ∈ (liftLaneWrites lid ws).map (·.1) → ∃ lk, k = .lane lid lk
  | [], _, h => by cases h
  | ⟨.lane lk, _⟩ :: rest, k, h => by
    simp only [liftLaneWrites, List.map_cons, List.mem_cons] at h
    rcases h with rfl | hrest
    · exact ⟨lk, rfl⟩
    · exact liftLaneWrites_keys lid rest k hrest
  | ⟨.base _, _⟩ :: rest, k, h => by
    simp only [liftLaneWrites] at h
    exact liftLaneWrites_keys lid rest k h

private theorem readOverlay_baseLine_reads (ws : List SysWrite) (lk : LaneKey)
    (env : SysEnv) {k : SysKey} (hk : k ∈ (readOverlay ws (.baseLine lk)).reads env) :
    k = .baseLine lk := by
  unfold readOverlay at hk
  cases hlp : latestPending ws (.baseLine lk) with
  | some _ =>
    rw [hlp] at hk
    simp only [reads_pure_monad] at hk; cases hk
  | none =>
    rw [hlp] at hk
    simp only [Query.reads_read, List.mem_singleton] at hk
    exact hk

private theorem queryBasePolicyScalars_reads (ws : List SysWrite) (env : SysEnv)
    {k : SysKey} (hk : k ∈ (queryBasePolicyScalars ws).reads env) :
    ∃ lk, k = .baseLine lk := by
  unfold queryBasePolicyScalars at hk
  simp only [Query.reads_bind_monad, reads_pure_monad, List.append_nil, List.mem_append] at hk
  rcases hk with h1 | h2 | h3 | h4 | h5
  · exact ⟨_, readOverlay_baseLine_reads ws _ env h1⟩
  · exact ⟨_, readOverlay_baseLine_reads ws _ env h2⟩
  · exact ⟨_, readOverlay_baseLine_reads ws _ env h3⟩
  · exact ⟨_, readOverlay_baseLine_reads ws _ env h4⟩
  · exact ⟨_, readOverlay_baseLine_reads ws _ env h5⟩

private theorem queryBasePersonStanding_reads (ws : List SysWrite) (p : Nat) (env : SysEnv)
    {k : SysKey} (hk : k ∈ (queryBasePersonStanding ws p).reads env) :
    ∃ lk, k = .baseLine lk := by
  unfold queryBasePersonStanding at hk
  simp only [Query.reads_bind_monad, reads_pure_monad, List.append_nil, List.mem_append] at hk
  rcases hk with h1 | h2 | h3
  · exact ⟨_, readOverlay_baseLine_reads ws _ env h1⟩
  · exact ⟨_, readOverlay_baseLine_reads ws _ env h2⟩
  · exact ⟨_, readOverlay_baseLine_reads ws _ env h3⟩

private theorem sysMapQuery_personStanding_reads (ws : List SysWrite) (L : Nat) :
    ∀ (ps : List Nat) (env : SysEnv) {k : SysKey},
      k ∈ (sysMapQuery (fun p => do
        let pst ← queryBasePersonStanding ws p
        pure (⟨.baseSnap (.person L p), pst⟩ : SysWrite)) ps).reads env →
      ∃ lk, k = .baseLine lk
  | [], _, _, hk => by simp [sysMapQuery] at hk
  | p :: ps, env, _, hk => by
    simp only [sysMapQuery, Query.reads_bind_monad, reads_pure_monad,
      List.append_nil, List.mem_append] at hk
    rcases hk with h1 | h2
    · exact queryBasePersonStanding_reads ws p env h1
    · exact sysMapQuery_personStanding_reads ws L ps env h2

private theorem sysMapQuery_personStanding_writes (ws : List SysWrite) (L : Nat) :
    ∀ (ps : List Nat) (env : SysEnv),
      ((sysMapQuery (fun p => do
        let pst ← queryBasePersonStanding ws p
        pure (⟨.baseSnap (.person L p), pst⟩ : SysWrite)) ps).eval env) =
      ps.map (fun p => (⟨.baseSnap (.person L p), (queryBasePersonStanding ws p).eval env⟩ : SysWrite))
  | [], _ => rfl
  | p :: ps, env => by
    simp only [sysMapQuery, Query.eval_bind_monad, Query.eval_pure_monad, List.map_cons]
    exact congrArg _ (sysMapQuery_personStanding_writes ws L ps env)

theorem baseStep_rdFootprint_in (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (a : Act) (env : SysEnv) {k : SysKey}
    (hk : k ∈ (sysEventStep t outboxFor (.base a)).rdFootprint env) :
    isBaseStepReadKey (env .baseTip) k := by
  unfold RowStep.rdFootprint sysEventStep at hk
  simp only [Query.reads_bind_monad, Query.reads_read, Query.eval_read,
    reads_pure_monad, List.append_nil, List.mem_append, List.mem_singleton] at hk
  let L := env .baseTip
  rcases hk with rfl | hmap | rfl | rfl | hpol | hpsts
  · trivial
  · rw [Query.reads_mapKeys] at hmap
    rcases List.mem_map.mp hmap with ⟨tk, _, rfl⟩
    cases tk with
    | lane _ => trivial
    | base bk =>
      cases bk with
      | policy pt => exact Nat.min_le_right pt (L - 1)
      | person pt _ => exact Nat.min_le_right pt (L - 1)
  · trivial
  · trivial
  · rcases queryBasePolicyScalars_reads _ env hpol with ⟨_, rfl⟩; trivial
  · rcases sysMapQuery_personStanding_reads _ L _ env hpsts with ⟨_, rfl⟩; trivial

theorem baseStep_wrFootprint_in (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (a : Act) (env : SysEnv) {k : SysKey}
    (hk : k ∈ (sysEventStep t outboxFor (.base a)).wrFootprint env) :
    isBaseStepWriteKey (env .baseTip) k := by
  unfold RowStep.wrFootprint RowStep.writes sysEventStep at hk
  simp only [Query.eval_bind_monad, Query.eval_read, Query.eval_pure_monad,
    sysMapQuery_personStanding_writes] at hk
  simp only [List.map_append, List.mem_append, List.map_cons, List.map_nil,
    List.mem_cons, List.not_mem_nil, or_false] at hk
  rcases hk with (((hws | hrec) | (rfl | rfl)) | hpsts) | rfl
  · rcases liftBaseWrites_keys _ k hws with ⟨_, rfl⟩; trivial
  · unfold baseRecWrites at hrec
    split at hrec
    · simp only [List.map_cons, List.map_nil, List.mem_singleton] at hrec
      subst hrec; trivial
    · simp only [List.map_nil] at hrec; cases hrec
  · trivial
  · rfl
  · rcases List.mem_map.mp hpsts with ⟨w, hw, rfl⟩
    rcases List.mem_map.mp hw with ⟨p, _, rfl⟩
    rfl
  · trivial

theorem laneStep_rdFootprint_in (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (lid : Nat) (a : Act) (env : SysEnv) {k : SysKey}
    (hk : k ∈ (sysEventStep t outboxFor (.lane lid a)).rdFootprint env) :
    isLaneStepReadKey lid (max a.stamp.base (env (.lane lid (.reached a.place))).base) k := by
  unfold RowStep.rdFootprint sysEventStep at hk
  simp only [Query.reads_bind_monad, Query.reads_read, reads_pure_monad,
    List.append_nil, List.mem_append, List.mem_singleton] at hk
  rcases hk with hmap | rfl
  · rw [Query.reads_mapKeys] at hmap
    rcases List.mem_map.mp hmap with ⟨tk, htk, rfl⟩
    cases tk with
    | lane lk => rfl
    | base bk =>
      have hle := laneStepQuery_baseReads_le t a
        (fun k' => laneTableCast lid k' (env (laneTableKey lid k'))) bk htk
      exact hle
  · rfl

theorem laneStep_wrFootprint_in (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (lid : Nat) (a : Act) (env : SysEnv) {k : SysKey}
    (hk : k ∈ (sysEventStep t outboxFor (.lane lid a)).wrFootprint env) :
    isLaneStepWriteKey lid (env (.laneRecLen lid)) k := by
  unfold RowStep.wrFootprint RowStep.writes sysEventStep at hk
  simp only [Query.eval_bind_monad, Query.eval_read, Query.eval_pure_monad,
    List.map_append, List.mem_append] at hk
  rcases hk with hws | hrec
  · rcases liftLaneWrites_keys lid _ k hws with ⟨_, rfl⟩; rfl
  · unfold laneRecWrites at hrec
    split at hrec
    · simp only [List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at hrec
      rcases hrec with rfl | rfl
      · exact ⟨rfl, rfl⟩
      · rfl
    · simp only [List.map_nil] at hrec; cases hrec

theorem runnerStep_rdFootprint_in (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (srcLid idx : Nat) (env : SysEnv) {k : SysKey}
    (hk : k ∈ (sysEventStep t outboxFor (.runner srcLid idx)).rdFootprint env) :
    isRunnerReadKey srcLid idx k := by
  unfold RowStep.rdFootprint sysEventStep at hk
  simp only [Query.reads_bind_monad, Query.reads_read, Query.eval_read,
    List.mem_append, List.mem_singleton] at hk
  rcases hk with rfl | hrest
  · exact ⟨rfl, rfl⟩
  · by_cases hd : env (.runnerDone srcLid idx) = true
    · simp only [hd, ↓reduceIte, reads_pure_monad] at hrest; cases hrest
    · simp only [hd, Bool.false_eq_true, ↓reduceIte, Query.reads_bind_monad,
        Query.reads_read, reads_pure_monad, List.append_nil, List.mem_singleton] at hrest
      subst hrest; exact ⟨rfl, rfl⟩

theorem runnerStep_wrFootprint_in (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (srcLid idx : Nat) (env : SysEnv) {k : SysKey}
    (hk : k ∈ (sysEventStep t outboxFor (.runner srcLid idx)).wrFootprint env) :
    isRunnerWriteKey srcLid idx k := by
  unfold RowStep.wrFootprint RowStep.writes sysEventStep at hk
  simp only [Query.eval_bind_monad, Query.eval_read] at hk
  by_cases hd : env (.runnerDone srcLid idx) = true
  · simp only [hd, ↓reduceIte, Query.eval_pure_monad, List.map_nil] at hk; cases hk
  · simp only [hd, Bool.false_eq_true, ↓reduceIte, Query.eval_bind_monad,
      Query.eval_read, Query.eval_pure_monad, List.map_cons, List.map_nil,
      List.mem_cons, List.not_mem_nil, or_false] at hk
    rcases hk with rfl | rfl <;> exact ⟨rfl, rfl⟩

/-! ### Pairwise commutation derived purely from `RowStep.commute_of_disjoint` -/

/-- **Cross-Lane Commutation (from `RowStep.commute_of_disjoint`).**
Any two acts on distinct lanes `lid₁ ≠ lid₂` have disjoint dynamic footprints
and commute on every `SysKey`. -/
theorem commute_diff_lanes (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) {lid₁ lid₂ : Nat} (hne : lid₁ ≠ lid₂) (a₁ a₂ : Act) :
    ∀ k : SysKey,
      execEvent t outboxFor (execEvent t outboxFor env (.lane lid₁ a₁)) (.lane lid₂ a₂) k =
      execEvent t outboxFor (execEvent t outboxFor env (.lane lid₂ a₂)) (.lane lid₁ a₁) k := by
  have hcomm := RowStep.commute_of_disjoint
    (sysEventStep t outboxFor (.lane lid₁ a₁))
    (sysEventStep t outboxFor (.lane lid₂ a₂))
    env
    (fun k hw hr => by
      have pw := laneStep_wrFootprint_in t outboxFor lid₁ a₁ env hw
      have pr := laneStep_rdFootprint_in t outboxFor lid₂ a₂ env hr
      cases k <;> simp only [isLaneStepWriteKey, isLaneStepReadKey] at pw pr
      · exact hne (pw.symm.trans pr)
      · exact hne (pw.symm.trans pr))
    (fun k hw hr => by
      have pw := laneStep_wrFootprint_in t outboxFor lid₂ a₂ env hw
      have pr := laneStep_rdFootprint_in t outboxFor lid₁ a₁ env hr
      cases k <;> simp only [isLaneStepWriteKey, isLaneStepReadKey] at pw pr
      · exact hne (pr.symm.trans pw)
      · exact hne (pr.symm.trans pw))
    (fun k hw1 hw2 => by
      have pw1 := laneStep_wrFootprint_in t outboxFor lid₁ a₁ env hw1
      have pw2 := laneStep_wrFootprint_in t outboxFor lid₂ a₂ env hw2
      cases k <;> simp only [isLaneStepWriteKey] at pw1 pw2
      · exact hne (pw1.symm.trans pw2)
      · exact hne (pw1.symm.trans pw2)
      · exact hne (pw1.1.symm.trans pw2.1))
  exact hcomm.2.2

/-- **Base vs. Lane Commutation (from `RowStep.commute_of_disjoint`, Law 5).**
Whenever `1 ≤ env .baseTip`, `a.stamp.base < env .baseTip`, and lane `lid`'s
reached clock at `a.place` has base `< env .baseTip`, `.lane lid a` only reads
Base snapshots strictly below `env .baseTip`, while `.base b` only writes Base
snapshots at `env .baseTip`; hence they commute on every `SysKey`. -/
theorem commute_base_and_lane (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (b : Act) (lid : Nat) (a : Act)
    (_htip : 1 ≤ env .baseTip)
    (hstamp : a.stamp.base < env .baseTip)
    (hreach : (env (.lane lid (.reached a.place))).base < env .baseTip) :
    ∀ k : SysKey,
      execEvent t outboxFor (execEvent t outboxFor env (.base b)) (.lane lid a) k =
      execEvent t outboxFor (execEvent t outboxFor env (.lane lid a)) (.base b) k := by
  have hmax_lt : max a.stamp.base (env (.lane lid (.reached a.place))).base < env .baseTip :=
    Nat.max_lt.mpr ⟨hstamp, hreach⟩
  have hcomm := RowStep.commute_of_disjoint
    (sysEventStep t outboxFor (.base b))
    (sysEventStep t outboxFor (.lane lid a))
    env
    (fun k hw hr => by
      have pw := baseStep_wrFootprint_in t outboxFor b env hw
      have pr := laneStep_rdFootprint_in t outboxFor lid a env hr
      cases k <;> simp only [isBaseStepWriteKey, isLaneStepReadKey] at pw pr
      omega)
    (fun k hw hr => by
      have pw := laneStep_wrFootprint_in t outboxFor lid a env hw
      have pr := baseStep_rdFootprint_in t outboxFor b env hr
      cases k <;> simp only [isLaneStepWriteKey, isBaseStepReadKey] at pw pr)
    (fun k hw1 hw2 => by
      have pw1 := baseStep_wrFootprint_in t outboxFor b env hw1
      have pw2 := laneStep_wrFootprint_in t outboxFor lid a env hw2
      cases k <;> simp only [isBaseStepWriteKey, isLaneStepWriteKey] at pw1 pw2)
  exact hcomm.2.2

/-- **Runner vs. Base Commutation (from `RowStep.commute_of_disjoint`).** -/
theorem commute_runner_and_base (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (srcLid idx : Nat) (b : Act) :
    ∀ k : SysKey,
      execEvent t outboxFor (execEvent t outboxFor env (.runner srcLid idx)) (.base b) k =
      execEvent t outboxFor (execEvent t outboxFor env (.base b)) (.runner srcLid idx) k := by
  have hcomm := RowStep.commute_of_disjoint
    (sysEventStep t outboxFor (.runner srcLid idx))
    (sysEventStep t outboxFor (.base b))
    env
    (fun k hw hr => by
      have pw := runnerStep_wrFootprint_in t outboxFor srcLid idx env hw
      have pr := baseStep_rdFootprint_in t outboxFor b env hr
      cases k <;> simp only [isRunnerWriteKey, isBaseStepReadKey] at pw pr)
    (fun k hw hr => by
      have pw := baseStep_wrFootprint_in t outboxFor b env hw
      have pr := runnerStep_rdFootprint_in t outboxFor srcLid idx env hr
      cases k <;> simp only [isBaseStepWriteKey, isRunnerReadKey] at pw pr)
    (fun k hw1 hw2 => by
      have pw1 := runnerStep_wrFootprint_in t outboxFor srcLid idx env hw1
      have pw2 := baseStep_wrFootprint_in t outboxFor b env hw2
      cases k <;> simp only [isRunnerWriteKey, isBaseStepWriteKey] at pw1 pw2)
  exact hcomm.2.2

/-- **Runner vs. Lane Commutation (from `RowStep.commute_of_disjoint`).**
Whenever `srcLid ≠ lid` or record slot `idx` already exists on `lid`
(`idx < env (.laneRecLen lid)`), `.runner srcLid idx` and `.lane lid a` have
disjoint dynamic footprints and commute on every `SysKey`. -/
theorem commute_runner_and_lane (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (srcLid idx lid : Nat) (a : Act)
    (hready : srcLid ≠ lid ∨ idx < env (.laneRecLen lid)) :
    ∀ k : SysKey,
      execEvent t outboxFor (execEvent t outboxFor env (.runner srcLid idx)) (.lane lid a) k =
      execEvent t outboxFor (execEvent t outboxFor env (.lane lid a)) (.runner srcLid idx) k := by
  have hcomm := RowStep.commute_of_disjoint
    (sysEventStep t outboxFor (.runner srcLid idx))
    (sysEventStep t outboxFor (.lane lid a))
    env
    (fun k hw hr => by
      have pw := runnerStep_wrFootprint_in t outboxFor srcLid idx env hw
      have pr := laneStep_rdFootprint_in t outboxFor lid a env hr
      cases k <;> simp only [isRunnerWriteKey, isLaneStepReadKey] at pw pr)
    (fun k hw hr => by
      have pw := laneStep_wrFootprint_in t outboxFor lid a env hw
      have pr := runnerStep_rdFootprint_in t outboxFor srcLid idx env hr
      cases k <;> simp only [isLaneStepWriteKey, isRunnerReadKey] at pw pr
      rcases hready with hne | hlt
      · exact hne (pr.1.symm.trans pw.1)
      · have hi : idx = env (.laneRecLen lid) := pr.2.symm.trans pw.2
        omega)
    (fun k hw1 hw2 => by
      have pw1 := runnerStep_wrFootprint_in t outboxFor srcLid idx env hw1
      have pw2 := laneStep_wrFootprint_in t outboxFor lid a env hw2
      cases k <;> simp only [isRunnerWriteKey, isLaneStepWriteKey] at pw1 pw2)
  exact hcomm.2.2

/-- **Distinct-Slot Runner Commutation (from `RowStep.commute_of_disjoint`).** -/
theorem commute_diff_runners (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) {src₁ idx₁ src₂ idx₂ : Nat}
    (hne : (src₁, idx₁) ≠ (src₂, idx₂)) :
    ∀ k : SysKey,
      execEvent t outboxFor (execEvent t outboxFor env (.runner src₁ idx₁)) (.runner src₂ idx₂) k =
      execEvent t outboxFor (execEvent t outboxFor env (.runner src₂ idx₂)) (.runner src₁ idx₁) k := by
  have hne' : ¬(src₁ = src₂ ∧ idx₁ = idx₂) := fun ⟨h1, h2⟩ => hne (by subst h1 h2; rfl)
  have hcomm := RowStep.commute_of_disjoint
    (sysEventStep t outboxFor (.runner src₁ idx₁))
    (sysEventStep t outboxFor (.runner src₂ idx₂))
    env
    (fun k hw hr => by
      have pw := runnerStep_wrFootprint_in t outboxFor src₁ idx₁ env hw
      have pr := runnerStep_rdFootprint_in t outboxFor src₂ idx₂ env hr
      cases k <;> simp only [isRunnerWriteKey, isRunnerReadKey] at pw pr
      exact hne' ⟨pw.1.symm.trans pr.1, pw.2.symm.trans pr.2⟩)
    (fun k hw hr => by
      have pw := runnerStep_wrFootprint_in t outboxFor src₂ idx₂ env hw
      have pr := runnerStep_rdFootprint_in t outboxFor src₁ idx₁ env hr
      cases k <;> simp only [isRunnerWriteKey, isRunnerReadKey] at pw pr
      exact hne' ⟨pr.1.symm.trans pw.1, pr.2.symm.trans pw.2⟩)
    (fun k hw1 hw2 => by
      have pw1 := runnerStep_wrFootprint_in t outboxFor src₁ idx₁ env hw1
      have pw2 := runnerStep_wrFootprint_in t outboxFor src₂ idx₂ env hw2
      cases k <;> simp only [isRunnerWriteKey] at pw1 pw2
      · exact hne' ⟨pw1.1.symm.trans pw2.1, pw1.2.symm.trans pw2.2⟩
      · exact hne' ⟨pw1.1.symm.trans pw2.1, pw1.2.symm.trans pw2.2⟩)
  exact hcomm.2.2

/-! ## 4. Runner firing idempotence and reaction re-delivery idempotence -/

/-- **Runner Firing Idempotence.**
Executing `.runner srcLid idx` a second time sees `.runnerDone srcLid idx = true`,
emits zero writes, and leaves every `SysKey` unchanged. -/
theorem runner_step_idempotent (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (srcLid idx : Nat) :
    ∀ k : SysKey,
      execEvent t outboxFor (execEvent t outboxFor env (.runner srcLid idx))
        (.runner srcLid idx) k =
      execEvent t outboxFor env (.runner srcLid idx) k := by
  let env₁ := execEvent t outboxFor env (.runner srcLid idx)
  have hdone : env₁ (.runnerDone srcLid idx) = true := by
    dsimp only [env₁, execEvent, RowStep.exec, sysEventStep]
    simp only [Query.eval_bind_monad, Query.eval_read]
    by_cases hd : env (.runnerDone srcLid idx) = true
    · simp [hd]
    · simp only [hd, Bool.false_eq_true, ↓reduceIte, Query.eval_bind_monad,
        Query.eval_read, Query.eval_pure_monad, applyEnv_cons, applyEnv_nil]
      have hne : SysKey.runnerDone srcLid idx ≠ SysKey.runnerOutbox srcLid idx := by
        intro e; cases e
      rw [writeEnv_ne _ _ hne, writeEnv_self]
  intro k
  change ((sysEventStep t outboxFor (.runner srcLid idx)).exec env₁).1 k = env₁ k
  apply RowStep.write_frame
  unfold RowStep.wrFootprint RowStep.writes sysEventStep
  simp [Query.eval_bind_monad, Query.eval_read, hdone]

/-- **Reaction Re-Delivery Idempotence (`idsOnce = true`, Law 42 & Law 54).**
Under `t.idsOnce = true` (`Table.v3`), re-delivering any already-held well-formed
act `a` (including any runner-stamped reaction `stampReaction srcLid j spec`,
since `stampReaction_idOk` holds) emits zero writes and leaves every `SysKey`
unchanged (`RowStep.write_frame`). -/
theorem reaction_redelivery_idempotent {t : Table}
    (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (lid : Nat) (a : Act) (j0 : Judged)
    (hids : t.idsOnce = true) (hid : a.idOk = true)
    (hheld : env (.lane lid (.actHeld a.id)) = some j0) :
    ∀ k : SysKey, execEvent t outboxFor env (.lane lid a) k = env k := by
  intro k
  apply RowStep.write_frame
  unfold RowStep.wrFootprint RowStep.writes sysEventStep
  simp only [Query.eval_bind_monad, Query.eval_read, Query.eval_pure_monad, Query.eval_mapKeys]
  have hans : (tableAnswer t a).eval
      (fun tk => laneTableCast lid tk (env (laneTableKey lid tk))) =
      (if j0.act.sent == a.sent then .again j0.verdict else .used) := by
    unfold tableAnswer
    simp [hids, hid, laneTableKey, laneTableCast, hheld]
  unfold laneStepQuery
  simp only [Query.eval_bind_monad, hans]
  by_cases hs : (j0.act.sent == a.sent) = true <;>
    simp [hs, liftLaneWrites, laneRecWrites]

/-! ## 5. Valid interleavings, readiness preservation, and trace canonicalization -/

/-- System readiness invariant: Base has at least snapshot `0` (`1 ≤ env .baseTip`),
and every lane's reached clock at every place sits strictly below `env .baseTip`. -/
def SysReady (env : SysEnv) : Prop :=
  1 ≤ env .baseTip ∧
  ∀ (lid : Nat) (pl : Place), (env (.lane lid (.reached pl))).base < env .baseTip

/-- **Valid Interleavings of Base, Lanes, and the Core's Runner.**
- `.base a` may step at any time;
- `.lane lid a` may step whenever its stamped base point already exists
  (`a.stamp.base < env .baseTip`, Law 5);
- `.runner srcLid idx` may step whenever judged entry `idx` already exists on
  `srcLid` (`idx < env (.laneRecLen srcLid)`). -/
inductive ValidInterleaving (t : Table) (outboxFor : Nat → Judged → List (Nat × Act)) :
    SysEnv → List SysEvent → Prop where
  | nil {env : SysEnv} :
      ValidInterleaving t outboxFor env []
  | base {env : SysEnv} {a : Act} {rest : List SysEvent} :
      ValidInterleaving t outboxFor (execEvent t outboxFor env (.base a)) rest →
      ValidInterleaving t outboxFor env (.base a :: rest)
  | lane {env : SysEnv} {lid : Nat} {a : Act} {rest : List SysEvent} :
      a.stamp.base < env .baseTip →
      ValidInterleaving t outboxFor (execEvent t outboxFor env (.lane lid a)) rest →
      ValidInterleaving t outboxFor env (.lane lid a :: rest)
  | runner {env : SysEnv} {srcLid idx : Nat} {rest : List SysEvent} :
      idx < env (.laneRecLen srcLid) →
      ValidInterleaving t outboxFor (execEvent t outboxFor env (.runner srcLid idx)) rest →
      ValidInterleaving t outboxFor env (.runner srcLid idx :: rest)

private theorem applyEnv_liftLaneWrites_of_lane (lid : Nat) :
    ∀ (ws : List TWrite), (∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) →
      ∀ (env : SysEnv) (lk : LaneKey),
        applyEnv env (liftLaneWrites lid ws) (.lane lid lk) =
        applyEnv (fun tk => laneTableCast lid tk (env (laneTableKey lid tk))) ws (.lane lk)
  | [], _, _, _ => rfl
  | ⟨.base bk0, _⟩ :: _, hlane, _, _ => by
    rcases hlane _ (List.Mem.head _) with ⟨_, h⟩; cases h
  | ⟨.lane lk0, v⟩ :: rest, hlane, env, lk => by
    simp only [liftLaneWrites, applyEnv_cons]
    have hstep : (fun tk => laneTableCast lid tk
        (writeEnv env ⟨.lane lid lk0, v⟩ (laneTableKey lid tk))) =
        writeEnv (fun tk => laneTableCast lid tk (env (laneTableKey lid tk))) ⟨.lane lk0, v⟩ := by
      funext tk
      cases tk with
      | base bk =>
        have hne1 : SysKey.baseSnap bk ≠ SysKey.lane lid lk0 := by intro e; cases e
        have hne2 : TableKey.base bk ≠ TableKey.lane lk0 := by intro e; cases e
        simp [laneTableKey, laneTableCast, writeEnv_ne _ _ hne1, writeEnv_ne _ _ hne2]
      | lane lk' =>
        by_cases heq : lk' = lk0
        · subst heq; simp [laneTableKey, laneTableCast]
        · have hne1 : SysKey.lane lid lk' ≠ SysKey.lane lid lk0 :=
            fun e => heq (by cases e; rfl)
          have hne2 : TableKey.lane lk' ≠ TableKey.lane lk0 :=
            fun e => heq (by cases e; rfl)
          simp [laneTableKey, laneTableCast, writeEnv_ne _ _ hne1, writeEnv_ne _ _ hne2]
    rw [← hstep]
    exact applyEnv_liftLaneWrites_of_lane lid rest
      (fun w hw => hlane w (List.Mem.tail _ hw))
      (writeEnv env ⟨.lane lid lk0, v⟩) lk

private theorem applyEnv_liftBaseWrites_of_lane (L : Nat) :
    ∀ (ws : List TWrite), (∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) →
      ∀ (env : SysEnv) (lk : LaneKey),
        applyEnv env (liftBaseWrites ws) (.baseLine lk) =
        applyEnv (fun tk => baseTableCast L tk (env (baseTableKey L tk))) ws (.lane lk)
  | [], _, _, _ => rfl
  | ⟨.base _, _⟩ :: _, hlane, _, _ => by
    rcases hlane _ (List.Mem.head _) with ⟨_, h⟩; cases h
  | ⟨.lane lk0, v⟩ :: rest, hlane, env, lk => by
    simp only [liftBaseWrites, applyEnv_cons]
    have hstep : (fun tk => baseTableCast L tk
        (writeEnv env ⟨.baseLine lk0, v⟩ (baseTableKey L tk))) =
        writeEnv (fun tk => baseTableCast L tk (env (baseTableKey L tk))) ⟨.lane lk0, v⟩ := by
      funext tk
      cases tk with
      | base bk =>
        cases bk with
        | policy pt =>
          have hne1 : SysKey.baseSnap (.policy (min pt (L - 1))) ≠ SysKey.baseLine lk0 := by intro e; cases e
          have hne2 : TableKey.base (.policy pt) ≠ TableKey.lane lk0 := by intro e; cases e
          simp [baseTableKey, baseTableCast, writeEnv_ne _ _ hne1, writeEnv_ne _ _ hne2]
        | person pt p =>
          have hne1 : SysKey.baseSnap (.person (min pt (L - 1)) p) ≠ SysKey.baseLine lk0 := by intro e; cases e
          have hne2 : TableKey.base (.person pt p) ≠ TableKey.lane lk0 := by intro e; cases e
          simp [baseTableKey, baseTableCast, writeEnv_ne _ _ hne1, writeEnv_ne _ _ hne2]
      | lane lk' =>
        by_cases heq : lk' = lk0
        · subst heq; simp [baseTableKey, baseTableCast]
        · have hne1 : SysKey.baseLine lk' ≠ SysKey.baseLine lk0 :=
            fun e => heq (by cases e; rfl)
          have hne2 : TableKey.lane lk' ≠ TableKey.lane lk0 :=
            fun e => heq (by cases e; rfl)
          simp [baseTableKey, baseTableCast, writeEnv_ne _ _ hne1, writeEnv_ne _ _ hne2]
    rw [← hstep]
    exact applyEnv_liftBaseWrites_of_lane L rest
      (fun w hw => hlane w (List.Mem.tail _ hw))
      (writeEnv env ⟨.baseLine lk0, v⟩) lk

private theorem baseStep_tip_eq (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (b : Act) :
    execEvent t outboxFor env (.base b) .baseTip = env .baseTip + 1 := by
  dsimp only [execEvent, RowStep.exec, sysEventStep]
  simp only [Query.eval_bind_monad, Query.eval_read, Query.eval_pure_monad,
    applyEnv_append, applyEnv_cons, applyEnv_nil, writeEnv_self]

private theorem baseStep_preserves_lane (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (b : Act) (lid : Nat) (lk : LaneKey) :
    execEvent t outboxFor env (.base b) (.lane lid lk) = env (.lane lid lk) := by
  apply RowStep.write_frame
  intro hw
  have pw := baseStep_wrFootprint_in t outboxFor b env hw
  cases pw

private theorem baseStep_preserves_laneRecLen (t : Table)
    (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (b : Act) (lid : Nat) :
    execEvent t outboxFor env (.base b) (.laneRecLen lid) = env (.laneRecLen lid) := by
  apply RowStep.write_frame
  intro hw
  have pw := baseStep_wrFootprint_in t outboxFor b env hw
  cases pw

private theorem laneStep_preserves_baseTip (t : Table)
    (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (lid : Nat) (a : Act) :
    execEvent t outboxFor env (.lane lid a) .baseTip = env .baseTip := by
  apply RowStep.write_frame
  intro hw
  have pw := laneStep_wrFootprint_in t outboxFor lid a env hw
  cases pw

private theorem laneStep_laneRecLen_mono (t : Table)
    (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (lid : Nat) (a : Act) :
    env (.laneRecLen lid) ≤ execEvent t outboxFor env (.lane lid a) (.laneRecLen lid) := by
  dsimp only [execEvent, RowStep.exec, sysEventStep]
  simp only [Query.eval_bind_monad, Query.eval_read, Query.eval_pure_monad, applyEnv_append]
  have hno_len : SysKey.laneRecLen lid ∉
      (liftLaneWrites lid (((laneStepQuery t a).mapKeys (laneTableKey lid) (laneTableCast lid)).eval env).2).map (·.1) := by
    intro hm
    rcases liftLaneWrites_keys lid _ _ hm with ⟨_, h⟩; cases h
  cases (((laneStepQuery t a).mapKeys (laneTableKey lid) (laneTableCast lid)).eval env).1.2 with
  | none =>
    simp only [laneRecWrites, applyEnv_nil]
    rw [applyEnv_frame env _ hno_len]
    exact Nat.le_refl _
  | some j =>
    simp only [laneRecWrites, applyEnv_cons, applyEnv_nil, writeEnv_self]
    exact Nat.le_succ _

private theorem putLane_preserves_reached
    (subEnv : (k : TableKey) → TableVal k) (pl : Place)
    (ws : List TWrite) (lk : LaneKey) (v : LaneVal lk)
    (hne : ∀ p', lk ≠ .reached p') :
    applyEnv subEnv (putLane ws lk v) (.lane (.reached pl)) =
    applyEnv subEnv ws (.lane (.reached pl)) := by
  unfold putLane
  rw [applyEnv_putWrite, writeEnv_ne _ _ (fun eq => hne pl (by cases eq; rfl))]

private theorem startBase_preserves_reached
    (subEnv : (k : TableKey) → TableVal k) (pl : Place) (it : Item) (ws : List TWrite) :
    applyEnv subEnv ((startBase ws it).eval subEnv) (.lane (.reached pl)) =
    applyEnv subEnv ws (.lane (.reached pl)) := by
  unfold startBase
  cases it.kind <;>
    simp only [beq_iff_eq, eq_self, reduceCtorEq, ↓reduceIte,
      Query.eval_bind_monad, Query.eval_pure_monad] <;>
    repeat (first
      | rfl
      | rw [putLane_preserves_reached _ _ _ _ _ (by intro _ eq; cases eq)]
      | simp only [eval_ite_query, Query.eval_bind_monad, Query.eval_pure_monad]
      | split)

private theorem pushStartWrites_preserves_reached {t : Table} :
    ∀ (its : List Item) (ws0 : List TWrite)
      (subEnv : (k : TableKey) → TableVal k) (pl : Place),
      applyEnv subEnv ((foldlQuery (pushStartWrites t) ws0 its).eval subEnv) (.lane (.reached pl)) =
      applyEnv subEnv ws0 (.lane (.reached pl))
  | [], _, _, _ => rfl
  | it :: its, ws0, subEnv, pl => by
    simp only [foldlQuery, Query.eval_bind_monad]
    rw [pushStartWrites_preserves_reached its _ subEnv pl]
    have hc1 : ∀ ws, applyEnv subEnv ((startCore ws it).eval subEnv) (.lane (.reached pl)) =
        applyEnv subEnv ws (.lane (.reached pl)) := by
      intro ws; unfold startCore
      repeat (first
        | rfl
        | rw [putLane_preserves_reached _ _ _ _ _ (by intro _ eq; cases eq)]
        | simp only [eval_ite_query, Query.eval_bind_monad, Query.eval_pure_monad]
        | split)
    have hc2 : ∀ ws, applyEnv subEnv ((startPlace ws it).eval subEnv) (.lane (.reached pl)) =
        applyEnv subEnv ws (.lane (.reached pl)) := by
      intro ws; unfold startPlace
      repeat (first
        | rfl
        | rw [putLane_preserves_reached _ _ _ _ _ (by intro _ eq; cases eq)]
        | simp only [eval_ite_query, Query.eval_bind_monad, Query.eval_pure_monad]
        | split)
    have hc3 : ∀ ws, applyEnv subEnv ((startQuota ws it).eval subEnv) (.lane (.reached pl)) =
        applyEnv subEnv ws (.lane (.reached pl)) := by
      intro ws; unfold startQuota
      repeat (first
        | rfl
        | rw [putLane_preserves_reached _ _ _ _ _ (by intro _ eq; cases eq)]
        | simp only [eval_ite_query, Query.eval_bind_monad, Query.eval_pure_monad]
        | split)
    have hc4 : ∀ ws, applyEnv subEnv ((startGov ws it).eval subEnv) (.lane (.reached pl)) =
        applyEnv subEnv ws (.lane (.reached pl)) := by
      intro ws; unfold startGov
      repeat (first
        | rfl
        | rw [putLane_preserves_reached _ _ _ _ _ (by intro _ eq; cases eq)]
        | simp only [eval_ite_query, Query.eval_bind_monad, Query.eval_pure_monad]
        | split)
    have hc5 : ∀ ws, applyEnv subEnv ((startRights ws it).eval subEnv) (.lane (.reached pl)) =
        applyEnv subEnv ws (.lane (.reached pl)) := by
      intro ws; unfold startRights
      repeat (first
        | rfl
        | rw [putLane_preserves_reached _ _ _ _ _ (by intro _ eq; cases eq)]
        | simp only [eval_ite_query, Query.eval_bind_monad, Query.eval_pure_monad]
        | split)
    have hc6 : ∀ ws, applyEnv subEnv ((startChallenge t ws it).eval subEnv) (.lane (.reached pl)) =
        applyEnv subEnv ws (.lane (.reached pl)) := by
      intro ws; unfold startChallenge
      repeat (first
        | rfl
        | rw [putLane_preserves_reached _ _ _ _ _ (by intro _ eq; cases eq)]
        | simp only [Query.eval_bind_monad, Query.eval_pure_monad]
        | split)
    unfold pushStartWrites
    simp only [Query.eval_bind_monad]
    rw [startBase_preserves_reached, hc6, hc5, hc4, hc3, hc2, hc1]

private theorem pushEndWrites_preserves_reached :
    ∀ (es : List Id) (ws0 : List TWrite)
      (subEnv : (k : TableKey) → TableVal k) (pl : Place),
      applyEnv subEnv ((foldlQuery pushEndWrites ws0 es).eval subEnv) (.lane (.reached pl)) =
      applyEnv subEnv ws0 (.lane (.reached pl))
  | [], _, _, _ => rfl
  | e :: es, ws0, subEnv, pl => by
    simp only [foldlQuery, Query.eval_bind_monad]
    rw [pushEndWrites_preserves_reached es _ subEnv pl]
    unfold pushEndWrites
    simp only [Query.eval_bind_monad]
    cases (readOverlayLane (putLane ws0 (.ended e) true) (.item e)).eval subEnv with
    | none =>
      simp only [Query.eval_pure_monad]
      exact putLane_preserves_reached _ _ _ _ _ (by intro _ eq; cases eq)
    | some it =>
      dsimp only
      cases it.kind <;>
        simp only [beq_iff_eq, Bool.or_eq_true, eq_self, reduceCtorEq, or_false, false_or,
          ↓reduceIte, Query.eval_bind_monad, Query.eval_pure_monad] <;>
        repeat (first
          | rfl
          | rw [putLane_preserves_reached _ _ _ _ _ (by intro _ eq; cases eq)]
          | simp only [Query.eval_bind_monad, Query.eval_pure_monad]
          | split)

/-- Executing any valid single event preserves `SysReady`. -/
theorem execEvent_preserves_sysReady (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    {env : SysEnv} (hrdy : SysReady env) :
    (∀ b : Act, SysReady (execEvent t outboxFor env (.base b))) ∧
    (∀ (lid : Nat) (a : Act), a.stamp.base < env .baseTip →
      SysReady (execEvent t outboxFor env (.lane lid a))) ∧
    (∀ (srcLid idx : Nat), SysReady (execEvent t outboxFor env (.runner srcLid idx))) := by
  refine ⟨?_, ?_, ?_⟩
  · intro b
    refine ⟨?_, ?_⟩
    · rw [baseStep_tip_eq]; exact Nat.le_succ_of_le hrdy.1
    · intro lid pl
      rw [baseStep_preserves_lane, baseStep_tip_eq]
      exact Nat.lt_succ_of_lt (hrdy.2 lid pl)
  · intro lid a hstamp
    rw [SysReady, laneStep_preserves_baseTip]
    refine ⟨hrdy.1, ?_⟩
    intro lid' pl
    by_cases hl : lid' = lid
    · subst hl
      dsimp only [execEvent, RowStep.exec, sysEventStep]
      simp only [Query.eval_bind_monad, Query.eval_read, Query.eval_pure_monad,
        applyEnv_append, Query.eval_mapKeys]
      let subEnv : (k : TableKey) → TableVal k :=
        fun tk => laneTableCast lid' tk (env (laneTableKey lid' tk))
      have hrec_no : ∀ j? : Option Judged,
          applyEnv
            (applyEnv env (liftLaneWrites lid' ((laneStepQuery t a).eval subEnv).2))
            (laneRecWrites lid' (env (.laneRecLen lid')) j?)
            (.lane lid' (.reached pl)) =
          applyEnv env (liftLaneWrites lid' ((laneStepQuery t a).eval subEnv).2)
            (.lane lid' (.reached pl)) := by
        intro j?
        cases j? with
        | none => rfl
        | some j =>
          simp only [laneRecWrites, applyEnv_cons, applyEnv_nil]
          rw [writeEnv_ne _ _ (by intro eq; cases eq),
              writeEnv_ne _ _ (by intro eq; cases eq)]
      rw [hrec_no]
      have hlane_ws : ∀ w ∈ ((laneStepQuery t a).eval subEnv).2, ∃ lk, w.1 = TableKey.lane lk :=
        laneStepQuery_writes_lane t a subEnv
      rw [applyEnv_liftLaneWrites_of_lane lid' _ hlane_ws env (.reached pl)]
      -- Bound `(applyEnv subEnv ((laneStepQuery t a).eval subEnv).2 (.lane (.reached pl))).base`
      unfold laneStepQuery
      rw [Query.eval_bind_monad]
      cases (tableAnswer t a).eval subEnv with
      | again _ | used =>
        simp only [Query.eval_pure_monad, applyEnv_nil]
        exact hrdy.2 lid' pl
      | judged v =>
        dsimp only
        have hnow_le : ((tableJudgingPoint t a).eval subEnv).base ≤
            max a.stamp.base (env (.lane lid' (.reached a.place))).base :=
          tableJudgingPoint_base_le t a subEnv
        simp only [eval_ite_query, Query.eval_bind_monad, Query.eval_pure_monad]
        have hws0_pres : ∀ (ws0 : List TWrite),
            (∀ p', applyEnv subEnv ws0 (.lane (.reached p')) = subEnv (.lane (.reached p'))) →
            (applyEnv subEnv
              (if v == .taken then
                putLane
                  ((foldlQuery pushEndWrites
                    ((foldlQuery (pushStartWrites t) ws0
                      (a.starts.map (fun st =>
                        { st with place := a.place, stamp := (tableJudgingPoint t a).eval subEnv }))).eval subEnv)
                    a.ends).eval subEnv)
                  (.reached a.place)
                  (((tableJudgingPoint t a).eval subEnv).later
                    ((readOverlayLane
                      ((foldlQuery pushEndWrites
                        ((foldlQuery (pushStartWrites t) ws0
                          (a.starts.map (fun st =>
                            { st with place := a.place, stamp := (tableJudgingPoint t a).eval subEnv }))).eval subEnv)
                        a.ends).eval subEnv)
                      (.reached a.place)).eval subEnv))
              else ws0)
              (.lane (.reached pl))).base < env .baseTip := by
          intro ws0 hws0
          by_cases hv : (v == .taken) = true
          · simp only [hv, ↓reduceIte, readOverlayLane_eq, eval_readOverlay]
            unfold putLane
            rw [applyEnv_putWrite]
            by_cases hpl : pl = a.place
            · subst hpl
              rw [writeEnv_self, pushEndWrites_preserves_reached,
                  pushStartWrites_preserves_reached, hws0 a.place]
              change (((tableJudgingPoint t a).eval subEnv).later
                (env (.lane lid' (.reached a.place)))).base < env .baseTip
              unfold Stamp.later
              have hr_lt := hrdy.2 lid' a.place
              exact Nat.max_lt.mpr
                ⟨Nat.lt_of_le_of_lt hnow_le (Nat.max_lt.mpr ⟨hstamp, hr_lt⟩), hr_lt⟩
            · have hne : TableKey.lane (.reached pl) ≠ TableKey.lane (.reached a.place) :=
                fun eq => hpl (by cases eq; rfl)
              rw [writeEnv_ne _ _ hne, pushEndWrites_preserves_reached,
                  pushStartWrites_preserves_reached, hws0 pl]
              exact hrdy.2 lid' pl
          · simp only [hv, Bool.false_eq_true, ↓reduceIte, hws0 pl]
            exact hrdy.2 lid' pl
        have snd_ite : ∀ {α β : Type} (c : Prop) [Decidable c] (x y : α × β),
            (if c then x else y).2 = if c then x.2 else y.2 := by
          intro _ _ c _ x y; by_cases hc : c <;> simp [hc]
        by_cases hid : a.idOk = true
        · simp only [hid, ↓reduceIte]
          by_cases hnone : ((readLane (.actHeld a.id)).eval subEnv).isNone = true
          · simp only [hnone, ↓reduceIte, snd_ite]
            apply hws0_pres
            intro p'
            simp only [applyEnv_cons, applyEnv_nil]
            exact writeEnv_ne _ _ (by intro eq; cases eq)
          · simp only [hnone, Bool.false_eq_true, ↓reduceIte, snd_ite]
            exact hws0_pres [] (fun _ => rfl)
        · simp only [hid, Bool.false_eq_true, ↓reduceIte, snd_ite]
          exact hws0_pres [] (fun _ => rfl)
    · have hunch : execEvent t outboxFor env (.lane lid a) (.lane lid' (.reached pl)) =
          env (.lane lid' (.reached pl)) := by
        apply RowStep.write_frame
        intro hw
        have pw := laneStep_wrFootprint_in t outboxFor lid a env hw
        exact hl pw
      rw [hunch]
      exact hrdy.2 lid' pl
  · intro srcLid idx
    have htip_eq : execEvent t outboxFor env (.runner srcLid idx) .baseTip = env .baseTip := by
      apply RowStep.write_frame
      intro hw
      have pw := runnerStep_wrFootprint_in t outboxFor srcLid idx env hw
      cases pw
    rw [SysReady, htip_eq]
    refine ⟨hrdy.1, ?_⟩
    intro lid pl
    have hlane_eq : execEvent t outboxFor env (.runner srcLid idx) (.lane lid (.reached pl)) =
        env (.lane lid (.reached pl)) := by
      apply RowStep.write_frame
      intro hw
      have pw := runnerStep_wrFootprint_in t outboxFor srcLid idx env hw
      cases pw
    rw [hlane_eq]
    exact hrdy.2 lid pl

/-! ### Phase 1 & Phase 2 trace canonicalization by adjacent `RowStep.commute_of_disjoint` swaps -/

private theorem push_lane_past_bases (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (lid : Nat) (a : Act) :
    ∀ (bs : List Act) (env : SysEnv),
      SysReady env →
      a.stamp.base < env .baseTip →
      execTrace t outboxFor (execEvent t outboxFor env (.lane lid a)) (bs.map .base) =
        execEvent t outboxFor (execTrace t outboxFor env (bs.map .base)) (.lane lid a) ∧
      SysReady (execTrace t outboxFor env (bs.map .base)) ∧
      a.stamp.base < (execTrace t outboxFor env (bs.map .base)) .baseTip
  | [], env, hrdy, hst => ⟨rfl, hrdy, hst⟩
  | b :: bs, env, hrdy, hst => by
    simp only [List.map_cons, execTrace_cons]
    have hswap : execEvent t outboxFor (execEvent t outboxFor env (.lane lid a)) (.base b) =
        execEvent t outboxFor (execEvent t outboxFor env (.base b)) (.lane lid a) :=
      funext (fun k => (commute_base_and_lane t outboxFor env b lid a hrdy.1 hst
        (hrdy.2 lid a.place) k).symm)
    rw [hswap]
    have hrdy' : SysReady (execEvent t outboxFor env (.base b)) :=
      (execEvent_preserves_sysReady t outboxFor hrdy).1 b
    have hst' : a.stamp.base < (execEvent t outboxFor env (.base b)) .baseTip := by
      rw [baseStep_tip_eq]; omega
    exact push_lane_past_bases t outboxFor lid a bs _ hrdy' hst'

private theorem push_runner_past_bases (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (srcLid idx : Nat) :
    ∀ (bs : List Act) (env : SysEnv),
      SysReady env →
      execTrace t outboxFor (execEvent t outboxFor env (.runner srcLid idx)) (bs.map .base) =
        execEvent t outboxFor (execTrace t outboxFor env (bs.map .base)) (.runner srcLid idx) ∧
      SysReady (execTrace t outboxFor env (bs.map .base)) ∧
      (execTrace t outboxFor env (bs.map .base)) (.laneRecLen srcLid) = env (.laneRecLen srcLid)
  | [], env, hrdy => ⟨rfl, hrdy, rfl⟩
  | b :: bs, env, hrdy => by
    simp only [List.map_cons, execTrace_cons]
    have hswap : execEvent t outboxFor (execEvent t outboxFor env (.runner srcLid idx)) (.base b) =
        execEvent t outboxFor (execEvent t outboxFor env (.base b)) (.runner srcLid idx) :=
      funext (commute_runner_and_base t outboxFor env srcLid idx b)
    rw [hswap]
    have hrdy' : SysReady (execEvent t outboxFor env (.base b)) :=
      (execEvent_preserves_sysReady t outboxFor hrdy).1 b
    have ⟨heq, hrdyB, hlen⟩ := push_runner_past_bases t outboxFor srcLid idx bs _ hrdy'
    exact ⟨heq, hrdyB, hlen.trans (baseStep_preserves_laneRecLen t outboxFor env b srcLid)⟩

/-- **Phase 1 Canonicalization (from `commute_base_and_lane` & `commute_runner_and_base`).**
Every `ValidInterleaving` trace `tr` from a `SysReady` state `env` produces the
exact same `SysEnv` on every `SysKey` as running all Base acts `(projBase tr)`
first and all non-Base events `(nonBaseEvents tr)` second; moreover,
`nonBaseEvents tr` remains a `ValidInterleaving` after Base finishes. -/
theorem execTrace_bubble_base (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    {env : SysEnv} {tr : List SysEvent}
    (hvalid : ValidInterleaving t outboxFor env tr) (hrdy : SysReady env) :
    execTrace t outboxFor env tr =
      execTrace t outboxFor env ((projBase tr).map .base ++ nonBaseEvents tr) ∧
    SysReady (execTrace t outboxFor env ((projBase tr).map .base)) ∧
    ValidInterleaving t outboxFor
      (execTrace t outboxFor env ((projBase tr).map .base)) (nonBaseEvents tr) := by
  induction hvalid with
  | nil => exact ⟨rfl, hrdy, .nil⟩
  | @base env0 b rest _ ih =>
    have hrdy1 := (execEvent_preserves_sysReady t outboxFor hrdy).1 b
    rcases ih hrdy1 with ⟨heq, hrdyB, hvalB⟩
    simp only [projBase, nonBaseEvents, List.filter_cons, SysEvent.isBase,
      Bool.not_true, Bool.false_eq_true, ↓reduceIte, List.map_cons, List.cons_append,
      execTrace_cons]
    exact ⟨heq, hrdyB, hvalB⟩
  | @lane env0 lid a rest hstamp _ ih =>
    have hrdy1 := (execEvent_preserves_sysReady t outboxFor hrdy).2.1 lid a hstamp
    rcases ih hrdy1 with ⟨heq, _, hvalB⟩
    rcases push_lane_past_bases t outboxFor lid a (projBase rest) env0 hrdy hstamp with
      ⟨hpush, hrdyB, hstB⟩
    simp only [projBase, nonBaseEvents, List.filter_cons, SysEvent.isBase,
      Bool.not_false, ↓reduceIte, execTrace_cons]
    rw [heq, execTrace_append, hpush, execTrace_append]
    simp only [execTrace_cons]
    rw [hpush] at hvalB
    exact ⟨rfl, hrdyB, .lane hstB hvalB⟩
  | @runner env0 srcLid idx rest hidx _ ih =>
    have hrdy1 := (execEvent_preserves_sysReady t outboxFor hrdy).2.2 srcLid idx
    rcases ih hrdy1 with ⟨heq, _, hvalB⟩
    rcases push_runner_past_bases t outboxFor srcLid idx (projBase rest) env0 hrdy with
      ⟨hpush, hrdyB, hlenB⟩
    simp only [projBase, nonBaseEvents, List.filter_cons, SysEvent.isBase,
      Bool.not_false, ↓reduceIte, execTrace_cons]
    rw [heq, execTrace_append, hpush, execTrace_append]
    simp only [execTrace_cons]
    rw [hpush] at hvalB
    have hidxB : idx < (execTrace t outboxFor env0 ((projBase rest).map .base)) (.laneRecLen srcLid) := by
      rw [hlenB]; exact hidx
    exact ⟨rfl, hrdyB, .runner hidxB hvalB⟩

private theorem nonBaseEvents_no_base (tr : List SysEvent) :
    ∀ ev ∈ nonBaseEvents tr, ev.isBase = false := by
  intro ev hm
  rcases List.mem_filter.mp hm with ⟨_, h⟩
  simpa using h

private theorem push_diff_lane_past_lane (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    {lid' lid : Nat} (hne : lid' ≠ lid) (a' : Act) :
    ∀ (as : List Act) (env : SysEnv),
      execTrace t outboxFor (execEvent t outboxFor env (.lane lid' a')) (as.map (.lane lid)) =
      execEvent t outboxFor (execTrace t outboxFor env (as.map (.lane lid))) (.lane lid' a')
  | [], _ => rfl
  | a :: as, env => by
    simp only [List.map_cons, execTrace_cons]
    have hswap : execEvent t outboxFor (execEvent t outboxFor env (.lane lid' a')) (.lane lid a) =
        execEvent t outboxFor (execEvent t outboxFor env (.lane lid a)) (.lane lid' a') :=
      funext (commute_diff_lanes t outboxFor env hne a' a)
    rw [hswap]
    exact push_diff_lane_past_lane t outboxFor hne a' as _

private theorem push_runner_past_lane (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (srcLid idx lid : Nat) :
    ∀ (as : List Act) (env : SysEnv),
      (srcLid ≠ lid ∨ idx < env (.laneRecLen lid)) →
      execTrace t outboxFor (execEvent t outboxFor env (.runner srcLid idx)) (as.map (.lane lid)) =
      execEvent t outboxFor (execTrace t outboxFor env (as.map (.lane lid))) (.runner srcLid idx)
  | [], _, _ => rfl
  | a :: as, env, hready => by
    simp only [List.map_cons, execTrace_cons]
    have hswap : execEvent t outboxFor (execEvent t outboxFor env (.runner srcLid idx)) (.lane lid a) =
        execEvent t outboxFor (execEvent t outboxFor env (.lane lid a)) (.runner srcLid idx) :=
      funext (commute_runner_and_lane t outboxFor env srcLid idx lid a hready)
    rw [hswap]
    have hready' : srcLid ≠ lid ∨ idx < (execEvent t outboxFor env (.lane lid a)) (.laneRecLen lid) := by
      rcases hready with hne | hlt
      · exact Or.inl hne
      · exact Or.inr (Nat.lt_of_lt_of_le hlt (laneStep_laneRecLen_mono t outboxFor env lid a))
    exact push_runner_past_lane t outboxFor srcLid idx lid as _ hready'

/-- **Phase 2 Canonicalization (from `commute_diff_lanes` & `commute_runner_and_lane`).**
For any non-Base `ValidInterleaving` trace `tr` and any target lane `lid : Nat`,
`tr` produces the exact same `SysEnv` on every `SysKey` as running all of lane
`lid`'s acts `(projLane lid tr)` first and `otherNonBaseEvents lid tr` second. -/
theorem execTrace_bubble_lane (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (lid : Nat) {env : SysEnv} {tr : List SysEvent}
    (hvalid : ValidInterleaving t outboxFor env tr)
    (hnoBase : ∀ ev ∈ tr, ev.isBase = false) :
    execTrace t outboxFor env tr =
      execTrace t outboxFor env ((projLane lid tr).map (.lane lid) ++ otherNonBaseEvents lid tr) := by
  induction hvalid with
  | nil => rfl
  | @base _ b _ _ _ =>
    have hb := hnoBase (.base b) (List.Mem.head _)
    cases hb
  | @lane env0 lid' a rest _ _ ih =>
    have hno' : ∀ ev ∈ rest, ev.isBase = false :=
      fun ev hm => hnoBase ev (List.Mem.tail _ hm)
    have heq := ih hno'
    by_cases hl : lid' = lid
    · subst hl
      simp only [projLane, beq_self_eq_true, ↓reduceIte, otherNonBaseEvents,
        List.filter_cons, bne_self_eq_false, Bool.false_eq_true, List.map_cons,
        List.cons_append, execTrace_cons]
      exact heq
    · have hbeq : (lid' == lid) = false := beq_eq_false_iff_ne.mpr hl
      have hbne : (lid' != lid) = true := bne_iff_ne.mpr hl
      simp only [projLane, hbeq, Bool.false_eq_true, ↓reduceIte, otherNonBaseEvents,
        List.filter_cons, hbne, execTrace_cons]
      rw [heq, execTrace_append,
          push_diff_lane_past_lane t outboxFor hl a (projLane lid rest) env0,
          execTrace_append]
      rfl
  | @runner env0 srcLid idx rest hidx _ ih =>
    have hno' : ∀ ev ∈ rest, ev.isBase = false :=
      fun ev hm => hnoBase ev (List.Mem.tail _ hm)
    have heq := ih hno'
    have hready : srcLid ≠ lid ∨ idx < env0 (.laneRecLen lid) := by
      by_cases hs : srcLid = lid
      · subst hs; exact Or.inr hidx
      · exact Or.inl hs
    simp only [projLane, otherNonBaseEvents, List.filter_cons, ↓reduceIte, execTrace_cons]
    rw [heq, execTrace_append,
        push_runner_past_lane t outboxFor srcLid idx lid (projLane lid rest) env0 hready,
        execTrace_append]
    rfl

/-! ### Frame invariance across decoupled suffixes (`RowStep.write_frame`) -/

private def isAnyBaseKey : SysKey → Prop
  | .baseLine _ | .baseRecord | .baseTip | .baseActivePersons | .baseSnap _ => True
  | _ => False

private theorem nonBase_preserves_baseKeys (t : Table)
    (outboxFor : Nat → Judged → List (Nat × Act)) :
    ∀ (tr : List SysEvent), (∀ ev ∈ tr, ev.isBase = false) →
      ∀ (env : SysEnv) {k : SysKey}, isAnyBaseKey k →
        execTrace t outboxFor env tr k = env k
  | [], _, _, _, _ => rfl
  | ev :: rest, hno, env, k, hk => by
    rw [execTrace_cons,
        nonBase_preserves_baseKeys t outboxFor rest (fun e hm => hno e (List.Mem.tail _ hm)) _ hk]
    cases ev with
    | base _ => cases hno _ (List.Mem.head _)
    | lane lid a =>
      apply RowStep.write_frame
      intro hw
      have pw := laneStep_wrFootprint_in t outboxFor lid a env hw
      cases k <;> simp only [isAnyBaseKey, isLaneStepWriteKey] at hk pw
    | runner srcLid idx =>
      apply RowStep.write_frame
      intro hw
      have pw := runnerStep_wrFootprint_in t outboxFor srcLid idx env hw
      cases k <;> simp only [isAnyBaseKey, isRunnerWriteKey] at hk pw

private def isTargetLaneKey (lid : Nat) : SysKey → Prop
  | .lane lid' _ => lid' = lid
  | .laneRecLen lid' => lid' = lid
  | .laneRec lid' _ => lid' = lid
  | _ => False

private theorem otherNonBase_preserves_targetLane (t : Table)
    (outboxFor : Nat → Judged → List (Nat × Act)) (lid : Nat) :
    ∀ (tr : List SysEvent),
      (∀ ev ∈ tr, ev.isBase = false ∧ (∀ lid' a, ev = .lane lid' a → lid' ≠ lid)) →
      ∀ (env : SysEnv) {k : SysKey}, isTargetLaneKey lid k →
        execTrace t outboxFor env tr k = env k
  | [], _, _, _, _ => rfl
  | ev :: rest, htr, env, k, hk => by
    rw [execTrace_cons,
        otherNonBase_preserves_targetLane t outboxFor lid rest
          (fun e hm => htr e (List.Mem.tail _ hm)) _ hk]
    have ⟨hnb, hnl⟩ := htr ev (List.Mem.head _)
    cases ev with
    | base _ => cases hnb
    | lane lid' a =>
      have hne : lid' ≠ lid := hnl lid' a rfl
      apply RowStep.write_frame
      intro hw
      have pw := laneStep_wrFootprint_in t outboxFor lid' a env hw
      cases k <;> simp only [isTargetLaneKey, isLaneStepWriteKey] at hk pw
      · exact hne (pw.symm.trans hk)
      · exact hne (pw.symm.trans hk)
      · exact hne (pw.1.symm.trans hk)
    | runner srcLid idx =>
      apply RowStep.write_frame
      intro hw
      have pw := runnerStep_wrFootprint_in t outboxFor srcLid idx env hw
      cases k <;> simp only [isTargetLaneKey, isRunnerWriteKey] at hk pw

private theorem otherNonBaseEvents_props (lid : Nat) {tr : List SysEvent}
    (hnoBase : ∀ ev ∈ tr, ev.isBase = false) :
    ∀ ev ∈ otherNonBaseEvents lid tr,
      ev.isBase = false ∧ (∀ lid' a, ev = .lane lid' a → lid' ≠ lid) := by
  intro ev hm
  rcases List.mem_filter.mp hm with ⟨hmem, hkeep⟩
  refine ⟨hnoBase ev hmem, ?_⟩
  intro lid' a heq
  subst heq
  exact bne_iff_ne.mp hkeep

/-! ## 6. Sequential Base and Lane agreement with `Machine.runBase` and `Machine.run` -/

private theorem personStanding_empty_of_not_mentioned_local (pol : Policy) (p : Nat)
    (hno_si : p ∉ pol.signedIn)
    (hno_k : p ∉ pol.keys.map (·.1))
    (hno_m : p ∉ pol.makers.map (·.2)) :
    PersonStanding.ofPolicy pol p = {} := by
  unfold PersonStanding.ofPolicy
  have h1 : pol.signedIn.contains p = false := by
    cases hc : pol.signedIn.contains p with
    | false => rfl
    | true => exact False.elim (hno_si (List.contains_iff_mem.mp hc))
  have h2 : (pol.keys.filter (fun k => k.1 == p)).map (·.2) = [] := by
    rw [List.map_eq_nil_iff, List.filter_eq_nil_iff]
    intro ⟨q, _⟩ hqk hqp
    simp only [beq_iff_eq] at hqp; subst hqp
    exact hno_k (List.mem_map_of_mem hqk)
  have h3 : (pol.makers.filter (fun m => m.2 == p)).map (·.1) = [] := by
    rw [List.map_eq_nil_iff, List.filter_eq_nil_iff]
    intro ⟨_, q⟩ hmq hqp
    simp only [beq_iff_eq] at hqp; subst hqp
    exact hno_m (List.mem_map_of_mem hmq)
  rw [h1, h2, h3]

/-- Invariant relating Base's `SysEnv` state to `(lBase, base)` of `Machine.runBase`. -/
structure SysBaseInv (t : Table) (lBase : Line) (base : BaseRecord) (env : SysEnv) : Prop where
  tip_eq : env .baseTip = base.length
  len_pos : 1 ≤ base.length
  wf : StateWf lBase.state
  line_eq : ∀ lk : LaneKey, env (.baseLine lk) = foldLaneVal t lBase lk
  rec_eq : env .baseRecord = lBase.record
  active_cov : ∀ it ∈ lBase.state.started,
    (it.kind == .key || it.kind == .vault || it.kind == .maker) = true →
    ∀ p, it.holder = .person p → p ∈ env .baseActivePersons
  pol_eq : ∀ pt < base.length,
    env (.baseSnap (.policy pt)) = PolicyScalars.ofPolicy (base.getD pt {})
  per_eq : ∀ pt < base.length, ∀ p,
    env (.baseSnap (.person pt p)) = PersonStanding.ofPolicy (base.getD pt {}) p
  future_per_empty : ∀ pt, base.length ≤ pt → ∀ p,
    env (.baseSnap (.person pt p)) = {}

private theorem initSysEnv_baseInv (t : Table) (sBase : State) (initLane : Nat → State)
    (hwf_b : StateWf sBase) :
    SysBaseInv t ⟨sBase, []⟩ [policyOf sBase] (initSysEnv t sBase initLane) := by
  have hm := ofState_matchesFold t sBase hwf_b.chain
  refine ⟨rfl, by simp, hwf_b, hm, rfl, ?_, ?_, ?_, ?_⟩
  · intro it hit hk p hhold
    dsimp only [initSysEnv]
    rw [mem_dedupNat]
    exact List.mem_filterMap.mpr ⟨it, hit, by simp [hk, hhold]⟩
  · intro pt hpt
    have h0 : pt = 0 := by simp at hpt; omega
    subst h0; rfl
  · intro pt hpt p
    have h0 : pt = 0 := by simp at hpt; omega
    subst h0; rfl
  · intro pt hpt p
    have hpos : 1 ≤ pt := by simpa using hpt
    rcases Nat.exists_eq_add_of_le hpos with ⟨k, rfl⟩
    rw [Nat.add_comm 1 k]; rfl

private theorem getD_snoc_lt_local {α : Type} :
    ∀ (xs : List α) (y d : α) (q : Nat), q < xs.length →
      (xs ++ [y]).getD q d = xs.getD q d
  | [], _, _, _, h => by simp at h
  | _ :: _, _, _, 0, _ => by simp [List.getD]
  | _ :: xs, y, d, q + 1, h => by
    have hq : q < xs.length := by simp at h; omega
    simpa [List.getD] using getD_snoc_lt_local xs y d q hq

private theorem getD_snoc_self_local {α : Type} :
    ∀ (xs : List α) (y d : α), (xs ++ [y]).getD xs.length d = y
  | [], _, _ => by simp [List.getD]
  | _ :: xs, y, d => by
    simp only [List.cons_append, List.length_cons, List.getD]
    exact getD_snoc_self_local xs y d

private theorem applyEnv_personPsts (L : Nat) (valFn : Nat → PersonStanding) :
    ∀ (ps : List Nat), ps.Nodup → ∀ (env0 : SysEnv) (q : Nat),
      applyEnv env0 (ps.map (fun p => (⟨.baseSnap (.person L p), valFn p⟩ : SysWrite)))
        (.baseSnap (.person L q)) =
      if q ∈ ps then valFn q else env0 (.baseSnap (.person L q))
  | [], _, _, _ => by simp
  | p :: ps, hnd, env0, q => by
    simp only [List.nodup_cons] at hnd
    simp only [List.map_cons, applyEnv_cons,
      applyEnv_personPsts L valFn ps hnd.2 _ q, List.mem_cons]
    by_cases hqp : q = p
    · subst hqp
      simp [hnd.1]
    · have hne : SysKey.baseSnap (.person L q) ≠ SysKey.baseSnap (.person L p) :=
        fun eq => hqp (by cases eq; rfl)
      by_cases hqps : q ∈ ps <;> simp [hqp, hqps, writeEnv_ne _ _ hne]

private theorem execEvent_base_eq (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (b : Act) {L : Nat} (hL : env .baseTip = L) :
    execEvent t outboxFor env (.base b) =
      let b' := if t.baseAtOwnPosition then
          { b with stamp := { b.stamp with base := L } }
        else b
      let subEnv : (k : TableKey) → TableVal k :=
        fun tk => baseTableCast L tk (env (baseTableKey L tk))
      let res := (laneStepQuery t b').eval subEnv
      let wsBase := liftBaseWrites res.2
      let recWrites := baseRecWrites (env .baseRecord) res.1.2
      let active' := dedupNat (env .baseActivePersons ++ mentionedBasePersons b'.starts)
      let psc := (queryBasePolicyScalars wsBase).eval env
      let psts := active'.map (fun p => (⟨.baseSnap (.person L p),
          (queryBasePersonStanding wsBase p).eval env⟩ : SysWrite))
      applyEnv env (wsBase ++ recWrites ++
        [⟨.baseActivePersons, active'⟩, ⟨.baseSnap (.policy L), psc⟩] ++
        psts ++ [⟨.baseTip, L + 1⟩]) := by
  subst hL
  dsimp only [execEvent, RowStep.exec, sysEventStep]
  simp only [Query.eval_bind_monad, Query.eval_read, Query.eval_pure_monad,
    Query.eval_mapKeys, sysMapQuery_personStanding_writes]

private theorem execBaseStep_preserves_inv {t : Table} (hwf_t : tableWf t = true)
    (outboxFor : Nat → Judged → List (Nat × Act))
    {lBase : Line} {base : BaseRecord} {env : SysEnv}
    (hinv : SysBaseInv t lBase base env) (b : Act) :
    let (lBase', base') := baseStep t (lBase, base) b
    SysBaseInv t lBase' base' (execEvent t outboxFor env (.base b)) := by
  dsimp only
  unfold baseStep
  dsimp only
  let L := base.length
  let b' := if t.baseAtOwnPosition then
      { b with stamp := { b.stamp with base := L } }
    else b
  let lBase' := lBase.step t base b'
  let subEnv : (k : TableKey) → TableVal k :=
    fun tk => baseTableCast L tk (env (baseTableKey L tk))
  have hsub : EnvMatches t base lBase subEnv true := by
    refine ⟨hinv.line_eq, ?_, ?_⟩
    · intro pt _
      have hlt : min pt (L - 1) < L := by have := hinv.len_pos; omega
      change env (.baseSnap (.policy (min pt (L - 1)))) = _
      rw [hinv.pol_eq _ hlt]; rfl
    · intro pt p _
      have hlt : min pt (L - 1) < L := by have := hinv.len_pos; omega
      change env (.baseSnap (.person (min pt (L - 1)) p)) = _
      rw [hinv.per_eq _ hlt p]; rfl
  have hstep := eval_laneStepQuery hwf_t hsub hinv.wf b' (Or.inl rfl)
  rw [execEvent_base_eq t outboxFor env b hinv.tip_eq]
  dsimp only
  rcases hev : (laneStepQuery t b').eval subEnv with ⟨⟨ans, j?⟩, ws⟩
  rw [hev] at hstep
  dsimp only at hstep ⊢
  rcases hstep with ⟨_, hjrec, hlane_ws, hval, hwf'⟩
  let wsBase := liftBaseWrites ws
  let recWrites : List SysWrite := baseRecWrites (env .baseRecord) j?
  let active' := dedupNat (env .baseActivePersons ++ mentionedBasePersons b'.starts)
  let psc := (queryBasePolicyScalars wsBase).eval env
  let psts : List SysWrite := active'.map (fun p => (⟨.baseSnap (.person L p),
      (queryBasePersonStanding wsBase p).eval env⟩ : SysWrite))
  change SysBaseInv t lBase' (base ++ [policyOf lBase'.state])
    (applyEnv env (wsBase ++ recWrites ++
      ([⟨.baseActivePersons, active'⟩, ⟨.baseSnap (.policy L), psc⟩] : List SysWrite) ++
      psts ++ ([⟨.baseTip, L + 1⟩] : List SysWrite)))
  let env1 := applyEnv env wsBase
  have henv1_line : ∀ lk : LaneKey, env1 (.baseLine lk) = foldLaneVal t lBase' lk := by
    intro lk
    dsimp only [env1, wsBase]
    rw [applyEnv_liftBaseWrites_of_lane L ws hlane_ws env lk]
    exact hval lk
  -- Build a `LaneTables` witness matching `lBase'` so we can reuse `extractPolicyScalars_eq` / `extractPersonStanding_eq`
  let tb' := LaneTables.ofState t lBase'.state
  have htb'_match : MatchesFold t { state := lBase'.state, record := [] } tb' :=
    ofState_matchesFold t lBase'.state hwf'.chain
  have hpsc_eq : psc = PolicyScalars.ofPolicy (policyOf lBase'.state) := by
    have heq_tb : psc = extractPolicyScalars tb' := by
      dsimp only [psc, queryBasePolicyScalars]
      simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_readOverlay]
      change { ways := (env1 (.baseLine .baseWays)).map (·.2),
               maxLends := env1 (.baseLine .baseMaxLends),
               cap := env1 (.baseLine .baseCap),
               globalRules := (env1 (.baseLine .baseGlobalRules)).filterMap (·.2),
               lanesByRight := env1 (.baseLine .baseLanesByRight) } = extractPolicyScalars tb'
      unfold extractPolicyScalars
      rw [henv1_line .baseWays, henv1_line .baseMaxLends, henv1_line .baseCap,
          henv1_line .baseGlobalRules, henv1_line .baseLanesByRight,
          htb'_match .baseWays, htb'_match .baseMaxLends, htb'_match .baseCap,
          htb'_match .baseGlobalRules, htb'_match .baseLanesByRight]
      rfl
    rw [heq_tb]
    exact extractPolicyScalars_eq t { state := lBase'.state, record := [] } tb'
      htb'_match hwf'.chain.nodup
  have hpst_eq : ∀ p, (queryBasePersonStanding wsBase p).eval env =
      PersonStanding.ofPolicy (policyOf lBase'.state) p := by
    intro p
    have heq_tb : (queryBasePersonStanding wsBase p).eval env = extractPersonStanding tb' p := by
      dsimp only [queryBasePersonStanding]
      simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_readOverlay]
      change { signedIn := env1 (.baseLine (.personSignedIn p)),
               keys := (env1 (.baseLine (.liveKeys p))).filterMap (·.2),
               makersFor := (env1 (.baseLine (.personMakers p))).map (fun _ => .person p) } =
             extractPersonStanding tb' p
      unfold extractPersonStanding
      rw [henv1_line (.personSignedIn p), henv1_line (.liveKeys p), henv1_line (.personMakers p),
          htb'_match (.personSignedIn p), htb'_match (.liveKeys p), htb'_match (.personMakers p)]
      rfl
    rw [heq_tb]
    exact extractPersonStanding_eq t { state := lBase'.state, record := [] } tb' p htb'_match
  -- Helper: tail writes after `wsBase` do not touch `.baseLine`
  let tailWrites : List SysWrite :=
    recWrites ++ [⟨.baseActivePersons, active'⟩, ⟨.baseSnap (.policy L), psc⟩] ++
    psts ++ [⟨.baseTip, L + 1⟩]
  have htail_no_line : ∀ lk, SysKey.baseLine lk ∉ tailWrites.map (·.1) := by
    intro lk hm
    simp only [tailWrites, psts, List.map_append, List.mem_append, List.map_cons,
      List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at hm
    rcases hm with (((hrec | (h1 | h2)) | hp) | htip)
    · cases j? <;> simp [recWrites, baseRecWrites] at hrec
    · cases h1
    · cases h2
    · rcases List.mem_map.mp hp with ⟨w, hw, heq⟩
      rcases List.mem_map.mp hw with ⟨_, _, rfl⟩
      cases heq
    · cases htip
  have hwsBase_no : ∀ k : SysKey, (∀ lk, k ≠ .baseLine lk) → k ∉ wsBase.map (·.1) := by
    intro k hne hm
    rcases liftBaseWrites_keys ws k hm with ⟨lk, rfl⟩
    exact hne lk rfl
  refine ⟨?_, by simp, hwf', ?_, ?_, ?_, ?_, ?_, ?_⟩
  · -- `tip_eq`
    simp [L, applyEnv_append, applyEnv_cons, applyEnv_nil, writeEnv_self]
  · -- `line_eq`
    intro lk
    have hsplit_tw : wsBase ++ recWrites ++
        ([⟨.baseActivePersons, active'⟩, ⟨.baseSnap (.policy L), psc⟩] : List SysWrite) ++
        psts ++ ([⟨.baseTip, L + 1⟩] : List SysWrite) = wsBase ++ tailWrites := by
      simp [tailWrites, List.append_assoc]
    rw [hsplit_tw, applyEnv_append, applyEnv_frame _ tailWrites (htail_no_line lk)]
    exact henv1_line lk
  · -- `rec_eq`
    have hno_after_rec : SysKey.baseRecord ∉
        (([⟨.baseActivePersons, active'⟩, ⟨.baseSnap (.policy L), psc⟩] : List SysWrite) ++
          psts ++ ([⟨.baseTip, L + 1⟩] : List SysWrite)).map (·.1) := by
      intro hm
      simp only [psts, List.map_append, List.mem_append, List.map_cons, List.map_nil,
        List.mem_cons, List.not_mem_nil, or_false] at hm
      rcases hm with ((h1 | h2) | hp) | h3
      · cases h1
      · cases h2
      · rcases List.mem_map.mp hp with ⟨w, hw, heq⟩
        rcases List.mem_map.mp hw with ⟨_, _, rfl⟩
        cases heq
      · cases h3
    have hsplit_rec : wsBase ++ recWrites ++
        ([⟨.baseActivePersons, active'⟩, ⟨.baseSnap (.policy L), psc⟩] : List SysWrite) ++
        psts ++ ([⟨.baseTip, L + 1⟩] : List SysWrite) =
        (wsBase ++ recWrites) ++
        (([⟨.baseActivePersons, active'⟩, ⟨.baseSnap (.policy L), psc⟩] : List SysWrite) ++
          psts ++ ([⟨.baseTip, L + 1⟩] : List SysWrite)) := by
      simp [List.append_assoc]
    rw [hsplit_rec, applyEnv_append, applyEnv_frame _ _ hno_after_rec, applyEnv_append]
    dsimp only [recWrites]
    cases j? with
    | none =>
      simp only [baseRecWrites, applyEnv_nil]
      rw [applyEnv_frame env wsBase (hwsBase_no .baseRecord (by intro _ e; cases e)),
          hinv.rec_eq]
      exact hjrec
    | some j =>
      simp only [baseRecWrites, applyEnv_cons, applyEnv_nil, writeEnv_self]
      rw [hinv.rec_eq]
      exact hjrec
  · -- `active_cov`
    have hact_val : applyEnv env
        (wsBase ++ recWrites ++
          ([⟨.baseActivePersons, active'⟩, ⟨.baseSnap (.policy L), psc⟩] : List SysWrite) ++
          psts ++ ([⟨.baseTip, L + 1⟩] : List SysWrite)) .baseActivePersons = active' := by
      have hno_after : SysKey.baseActivePersons ∉
          (([⟨.baseSnap (.policy L), psc⟩] : List SysWrite) ++ psts ++
            ([⟨.baseTip, L + 1⟩] : List SysWrite)).map (·.1) := by
        intro hm
        simp only [psts, List.map_append, List.mem_append, List.map_cons, List.map_nil,
          List.mem_cons, List.not_mem_nil, or_false] at hm
        rcases hm with (h1 | hp) | h2
        · cases h1
        · rcases List.mem_map.mp hp with ⟨w, hw, heq⟩
          rcases List.mem_map.mp hw with ⟨_, _, rfl⟩
          cases heq
        · cases h2
      have hsplit : wsBase ++ recWrites ++
          ([⟨.baseActivePersons, active'⟩, ⟨.baseSnap (.policy L), psc⟩] : List SysWrite) ++
          psts ++ ([⟨.baseTip, L + 1⟩] : List SysWrite) =
          (wsBase ++ recWrites ++ ([⟨.baseActivePersons, active'⟩] : List SysWrite)) ++
          (([⟨.baseSnap (.policy L), psc⟩] : List SysWrite) ++ psts ++
            ([⟨.baseTip, L + 1⟩] : List SysWrite)) := by
        simp [List.append_assoc]
      rw [hsplit, applyEnv_append, applyEnv_frame _ _ hno_after,
          applyEnv_append, applyEnv_cons, applyEnv_nil, writeEnv_self]
    rw [hact_val]
    intro it hit hk p hhold
    dsimp only [active']
    rw [mem_dedupNat, List.mem_append]
    change it ∈ lBase'.state.started at hit
    dsimp only [lBase', Line.step] at hit
    cases hans_b : lBase.answer t base b' with
    | again _ | used =>
      rw [hans_b] at hit
      exact Or.inl (hinv.active_cov it hit hk p hhold)
    | judged v =>
      rw [hans_b] at hit
      dsimp only at hit
      by_cases hv : (v == .taken) = true
      · simp only [hv, ↓reduceIte, State.take, List.mem_append] at hit
        rcases hit with hold_it | hnew_it
        · exact Or.inl (hinv.active_cov it hold_it hk p hhold)
        · rcases List.mem_map.mp hnew_it with ⟨st, hst, rfl⟩
          refine Or.inr (List.mem_filterMap.mpr ⟨st, hst, ?_⟩)
          change (st.kind == .key || st.kind == .vault || st.kind == .maker) = true at hk
          change st.holder = Party.person p at hhold
          simp [hk, hhold]
      · simp only [hv, Bool.false_eq_true, ↓reduceIte] at hit
        exact Or.inl (hinv.active_cov it hit hk p hhold)
  · -- `pol_eq`
    intro pt hpt
    simp only [List.length_append, List.length_singleton] at hpt
    have hno_after_pol : ∀ q, SysKey.baseSnap (.policy q) ∉
        (psts ++ ([⟨.baseTip, L + 1⟩] : List SysWrite)).map (·.1) := by
      intro q hm
      simp only [psts, List.map_append, List.mem_append, List.map_cons, List.map_nil,
        List.mem_singleton] at hm
      rcases hm with hp | htip
      · rcases List.mem_map.mp hp with ⟨w, hw, heq⟩
        rcases List.mem_map.mp hw with ⟨_, _, rfl⟩
        cases heq
      · cases htip
    rw [List.append_assoc _ psts, applyEnv_append, applyEnv_frame _ _ (hno_after_pol pt)]
    by_cases hlt : pt < L
    · have hneL : SysKey.baseSnap (.policy pt) ≠ SysKey.baseSnap (.policy L) :=
        fun eq => (by cases eq; omega)
      rw [applyEnv_append, applyEnv_cons, applyEnv_cons, applyEnv_nil,
          writeEnv_ne _ _ hneL, writeEnv_ne _ _ (by intro eq; cases eq),
          applyEnv_append,
          applyEnv_frame _ recWrites (by cases j? <;> simp [recWrites, baseRecWrites]),
          applyEnv_frame env wsBase (hwsBase_no _ (by intro _ eq; cases eq)),
          getD_snoc_lt_local base _ {} pt hlt]
      exact hinv.pol_eq pt hlt
    · have heqL : pt = L := by omega
      subst heqL
      rw [applyEnv_append, applyEnv_cons, applyEnv_cons, applyEnv_nil, writeEnv_self,
          getD_snoc_self_local, hpsc_eq]
  · -- `per_eq`
    intro pt hpt p
    simp only [List.length_append, List.length_singleton] at hpt
    rw [applyEnv_append, applyEnv_cons, applyEnv_nil,
        writeEnv_ne _ _ (by intro eq; cases eq), applyEnv_append]
    have hpre_per : ∀ q, applyEnv env (wsBase ++ recWrites ++
        [⟨.baseActivePersons, active'⟩, ⟨.baseSnap (.policy L), psc⟩])
        (.baseSnap (.person q p)) = env (.baseSnap (.person q p)) := by
      intro q
      rw [applyEnv_append, applyEnv_cons, applyEnv_cons, applyEnv_nil,
          writeEnv_ne _ _ (by intro eq; cases eq),
          writeEnv_ne _ _ (by intro eq; cases eq),
          applyEnv_append,
          applyEnv_frame _ recWrites (by cases j? <;> simp [recWrites, baseRecWrites]),
          applyEnv_frame env wsBase (hwsBase_no _ (by intro _ eq; cases eq))]
    by_cases hlt : pt < L
    · have hno_psts : SysKey.baseSnap (.person pt p) ∉ psts.map (·.1) := by
        intro hm
        rcases List.mem_map.mp hm with ⟨w, hw, heq⟩
        rcases List.mem_map.mp hw with ⟨_, _, rfl⟩
        cases heq; omega
      rw [applyEnv_frame _ psts hno_psts, hpre_per pt,
          getD_snoc_lt_local base _ {} pt hlt]
      exact hinv.per_eq pt hlt p
    · have heqL : pt = L := by omega
      subst heqL
      rw [getD_snoc_self_local]
      (try dsimp only [psts])
      rw [applyEnv_personPsts L (fun q => (queryBasePersonStanding wsBase q).eval env)
            active' (nodup_dedupNat _) _ p]
      by_cases hp : p ∈ active'
      · simp only [hp, ↓reduceIte, hpst_eq p]
      · simp only [hp, ↓reduceIte]
        rw [hpre_per L, hinv.future_per_empty L (Nat.le_refl L) p]
        -- Show `p` has no `.vault`, `.key`, or `.maker` in `lBase'.state.started`
        have hnot_started : ∀ it ∈ lBase'.state.started,
            (it.kind == .key || it.kind == .vault || it.kind == .maker) = true →
            it.holder ≠ .person p := by
          intro it hit hk hhold
          apply hp
          dsimp only [active']
          rw [mem_dedupNat, List.mem_append]
          change it ∈ lBase'.state.started at hit
          dsimp only [lBase', Line.step] at hit
          cases hans_b : lBase.answer t base b' with
          | again _ | used =>
            rw [hans_b] at hit
            exact Or.inl (hinv.active_cov it hit hk p hhold)
          | judged v =>
            rw [hans_b] at hit
            dsimp only at hit
            by_cases hv : (v == .taken) = true
            · simp only [hv, ↓reduceIte, State.take, List.mem_append] at hit
              rcases hit with hold_it | hnew_it
              · exact Or.inl (hinv.active_cov it hold_it hk p hhold)
              · rcases List.mem_map.mp hnew_it with ⟨st, hst, rfl⟩
                refine Or.inr (List.mem_filterMap.mpr ⟨st, hst, ?_⟩)
                change (st.kind == .key || st.kind == .vault || st.kind == .maker) = true at hk
                change st.holder = Party.person p at hhold
                simp [hk, hhold]
            · simp only [hv, Bool.false_eq_true, ↓reduceIte] at hit
              exact Or.inl (hinv.active_cov it hit hk p hhold)
        symm
        apply personStanding_empty_of_not_mentioned_local (policyOf lBase'.state) p
        · intro hsi
          unfold policyOf at hsi
          rcases List.mem_filterMap.mp hsi with ⟨it, hit_f, hhold⟩
          rcases List.mem_filter.mp hit_f with ⟨hit_m, hkind⟩
          cases hh : it.holder with
          | person q =>
            rw [hh] at hhold; injection hhold with hqp; subst hqp
            exact hnot_started it hit_m (by simp [hkind]) hh
          | _ => rw [hh] at hhold; cases hhold
        · intro hk
          unfold policyOf at hk
          rcases List.mem_map.mp hk with ⟨⟨q, _⟩, hqk, hqp⟩
          dsimp only at hqp; subst hqp
          rcases List.mem_filterMap.mp hqk with ⟨it, hit_f, hkn⟩
          rcases List.mem_filter.mp hit_f with ⟨hit_m, hke⟩
          simp only [Bool.and_eq_true] at hke
          cases hh : it.holder with
          | person q' =>
            cases hn : numOf it with
            | some _ =>
              rw [hh, hn] at hkn; injection hkn with hpair
              rcases Prod.mk.inj hpair with ⟨rfl, _⟩
              exact hnot_started it hit_m (by simp [hke.1]) hh
            | none => rw [hh, hn] at hkn; cases hkn
          | _ => rw [hh] at hkn; cases hkn
        · intro hm
          unfold policyOf at hm
          rcases List.mem_map.mp hm with ⟨⟨_, q⟩, hwq, hqp⟩
          dsimp only at hqp; subst hqp
          rcases List.mem_filterMap.mp hwq with ⟨it, hit_f, hhold⟩
          rcases List.mem_filter.mp hit_f with ⟨hit_m, hke⟩
          simp only [Bool.and_eq_true] at hke
          cases hh : it.holder with
          | person q' =>
            rw [hh] at hhold; injection hhold with hpair
            rcases Prod.mk.inj hpair with ⟨_, rfl⟩
            exact hnot_started it hit_m (by simp [hke.1]) hh
          | _ => rw [hh] at hhold; cases hhold
  · -- `future_per_empty`
    intro pt hpt p
    simp only [List.length_append, List.length_singleton] at hpt
    have hgt : L < pt := hpt
    have hno_all : SysKey.baseSnap (.person pt p) ∉
        (wsBase ++ recWrites ++
          ([⟨.baseActivePersons, active'⟩, ⟨.baseSnap (.policy L), psc⟩] : List SysWrite) ++
          psts ++ ([⟨.baseTip, L + 1⟩] : List SysWrite)).map (·.1) := by
      intro hm
      simp only [psts, List.map_append, List.mem_append, List.map_cons, List.map_nil,
        List.mem_cons, List.not_mem_nil, or_false] at hm
      rcases hm with (((hws | hrec) | (h1 | h2)) | hp) | h3
      · rcases liftBaseWrites_keys ws _ hws with ⟨_, h⟩; cases h
      · dsimp only [recWrites] at hrec; cases j? <;> simp [baseRecWrites] at hrec
      · cases h1
      · cases h2
      · rcases List.mem_map.mp hp with ⟨w, hw, heq⟩
        rcases List.mem_map.mp hw with ⟨_, _, rfl⟩
        cases heq; omega
      · cases h3
    rw [applyEnv_frame env _ hno_all]
    exact hinv.future_per_empty pt (by omega) p

private theorem execBaseSeq_inv {t : Table} (hwf_t : tableWf t = true)
    (outboxFor : Nat → Judged → List (Nat × Act)) :
    ∀ (bs : List Act) (lBase : Line) (base : BaseRecord) (env : SysEnv),
      SysBaseInv t lBase base env →
      let (lBase', base') := bs.foldl (baseStep t) (lBase, base)
      SysBaseInv t lBase' base' (execTrace t outboxFor env (bs.map .base))
  | [], _, _, _, hinv => hinv
  | b :: bs, lBase, base, env, hinv => by
    simp only [List.foldl_cons, List.map_cons, execTrace_cons]
    exact execBaseSeq_inv hwf_t outboxFor bs _ _ _
      (execBaseStep_preserves_inv hwf_t outboxFor hinv b)

private theorem baseSeq_preserves_laneInit (t : Table)
    (outboxFor : Nat → Judged → List (Nat × Act)) :
    ∀ (bs : List Act) (env : SysEnv) (lid : Nat),
      (∀ lk, execTrace t outboxFor env (bs.map .base) (.lane lid lk) = env (.lane lid lk)) ∧
      execTrace t outboxFor env (bs.map .base) (.laneRecLen lid) = env (.laneRecLen lid) ∧
      (∀ idx, execTrace t outboxFor env (bs.map .base) (.laneRec lid idx) = env (.laneRec lid idx))
  | [], _, _ => ⟨fun _ => rfl, rfl, fun _ => rfl⟩
  | b :: bs, env, lid => by
    simp only [List.map_cons, execTrace_cons]
    rcases baseSeq_preserves_laneInit t outboxFor bs (execEvent t outboxFor env (.base b)) lid with
      ⟨h1, h2, h3⟩
    refine ⟨fun lk => (h1 lk).trans (baseStep_preserves_lane t outboxFor env b lid lk),
            h2.trans (baseStep_preserves_laneRecLen t outboxFor env b lid),
            fun idx => (h3 idx).trans ?_⟩
    apply RowStep.write_frame
    intro hw
    have pw := baseStep_wrFootprint_in t outboxFor b env hw
    cases pw

/-- Per-lane invariant during sequential execution of `(projLane lid tr).map (.lane lid)`
against a fixed Base state satisfying `SysBaseInv`. -/
structure SysLaneInv (t : Table) (base : BaseRecord) (lid : Nat) (l : Line) (env : SysEnv) : Prop where
  wf : StateWf l.state
  reach_lt : ∀ pl : Place, (reachedOf l.state pl).base < base.length
  lane_eq : ∀ lk : LaneKey, env (.lane lid lk) = foldLaneVal t l lk
  rec_len : env (.laneRecLen lid) = l.record.length
  rec_at : ∀ i < l.record.length, env (.laneRec lid i) = l.record[i]?
  pol_eq : ∀ pt < base.length,
    env (.baseSnap (.policy pt)) = PolicyScalars.ofPolicy (base.getD pt {})
  per_eq : ∀ pt < base.length, ∀ p,
    env (.baseSnap (.person pt p)) = PersonStanding.ofPolicy (base.getD pt {}) p
  tip_eq : env .baseTip = base.length

private theorem filterMap_congr_local {α β : Type} {f g : α → Option β} :
    ∀ (xs : List α), (∀ x ∈ xs, f x = g x) → xs.filterMap f = xs.filterMap g
  | [], _ => rfl
  | x :: xs, h => by
    simp only [List.filterMap_cons, h x (List.Mem.head _),
      filterMap_congr_local xs (fun y hy => h y (List.Mem.tail _ hy))]

private theorem filterMap_range_getElem? {α : Type} :
    ∀ (xs : List α), (List.range xs.length).filterMap (fun i => xs[i]?) = xs
  | [] => rfl
  | x :: xs => by
    have hsnoc : ∀ (ys : List α) (y : α),
        (List.range (ys ++ [y]).length).filterMap (fun i => (ys ++ [y])[i]?) =
        (List.range ys.length).filterMap (fun i => ys[i]?) ++ [y] := by
      intro ys y
      rw [List.length_append, List.length_singleton, List.range_succ, List.filterMap_append]
      congr 1
      · apply filterMap_congr_local
        intro i hi
        have hlt : i < ys.length := List.mem_range.mp hi
        exact List.getElem?_append_left hlt
      · simp
    induction xs using listSnocInd generalizing x with
    | nil => rfl
    | snoc pre last ih =>
      rw [← List.cons_append, hsnoc (x :: pre) last, ih x]

theorem SysLaneInv.extractRecord_eq {t : Table} {base : BaseRecord} {lid : Nat}
    {l : Line} {env : SysEnv} (hinv : SysLaneInv t base lid l env) :
    extractLaneRecord env lid = l.record := by
  unfold extractLaneRecord
  rw [hinv.rec_len]
  have hcongr : (List.range l.record.length).filterMap (fun i => env (.laneRec lid i)) =
      (List.range l.record.length).filterMap (fun i => l.record[i]?) := by
    apply filterMap_congr_local
    intro i hi
    exact hinv.rec_at i (List.mem_range.mp hi)
  rw [hcongr]
  exact filterMap_range_getElem? l.record

private theorem execLaneStep_preserves_inv {t : Table} (hwf_t : tableWf t = true)
    (outboxFor : Nat → Judged → List (Nat × Act))
    {base : BaseRecord} {lid : Nat} {l : Line} {env : SysEnv}
    (hinv : SysLaneInv t base lid l env) (a : Act)
    (hstamp : a.stamp.base < base.length) :
    SysLaneInv t base lid (l.step t base a) (execEvent t outboxFor env (.lane lid a)) := by
  let subEnv : (k : TableKey) → TableVal k :=
    fun tk => laneTableCast lid tk (env (laneTableKey lid tk))
  have hsub : EnvMatches t base l subEnv false := by
    refine ⟨hinv.lane_eq, ?_, ?_⟩
    · intro pt hpt
      rcases hpt with hcl | hlt; · cases hcl
      change env (.baseSnap (.policy pt)) = _
      rw [hinv.pol_eq pt hlt]
      unfold BaseRecord.at
      rw [Nat.min_eq_left (by omega)]
    · intro pt p hpt
      rcases hpt with hcl | hlt; · cases hcl
      change env (.baseSnap (.person pt p)) = _
      rw [hinv.per_eq pt hlt p]
      unfold BaseRecord.at
      rw [Nat.min_eq_left (by omega)]
  have hpts : false = true ∨ (a.stamp.base < base.length ∧ (reachedOf l.state a.place).base < base.length) :=
    Or.inr ⟨hstamp, hinv.reach_lt a.place⟩
  have hstep := eval_laneStepQuery hwf_t hsub hinv.wf a hpts
  let env' := execEvent t outboxFor env (.lane lid a)
  let l' := l.step t base a
  have hbaseSnap_unch : ∀ bk : BaseKey, env' (.baseSnap bk) = env (.baseSnap bk) := by
    intro bk
    apply RowStep.write_frame
    intro hw
    have pw := laneStep_wrFootprint_in t outboxFor lid a env hw
    cases pw
  have htip_unch : env' .baseTip = env .baseTip :=
    laneStep_preserves_baseTip t outboxFor env lid a
  have hpol_eq' : ∀ pt < base.length,
      env' (.baseSnap (.policy pt)) = PolicyScalars.ofPolicy (base.getD pt {}) := by
    intro pt hpt; rw [hbaseSnap_unch]; exact hinv.pol_eq pt hpt
  have hper_eq' : ∀ pt < base.length, ∀ p,
      env' (.baseSnap (.person pt p)) = PersonStanding.ofPolicy (base.getD pt {}) p := by
    intro pt hpt p; rw [hbaseSnap_unch]; exact hinv.per_eq pt hpt p
  have htip_eq' : env' .baseTip = base.length := by
    rw [htip_unch]; exact hinv.tip_eq
  have hreach_lt' : ∀ pl : Place, (reachedOf l'.state pl).base < base.length := by
    intro pl
    dsimp only [l', Line.step]
    cases l.answer t base a with
    | again _ | used =>
      exact hinv.reach_lt pl
    | judged v =>
      dsimp only
      by_cases hv : (v == .taken) = true
      · simp only [hv, ↓reduceIte]
        rw [reachedOf_take]
        by_cases hpl : pl = a.place
        · subst hpl
          simp only [beq_self_eq_true, ↓reduceIte]
          have hjp_eq : judgingPoint t l.state a = (tableJudgingPoint t a).eval subEnv :=
            (eval_tableJudgingPoint hsub.lane_eq hinv.wf.chain a).symm
          have hjp_le : (judgingPoint t l.state a).base ≤
              max a.stamp.base (reachedOf l.state a.place).base := by
            rw [hjp_eq]
            have hle := tableJudgingPoint_base_le t a subEnv
            have hsub_r : subEnv (.lane (.reached a.place)) = reachedOf l.state a.place :=
              hinv.lane_eq (.reached a.place)
            rw [hsub_r] at hle
            exact hle
          unfold Stamp.later
          exact Nat.max_lt.mpr
            ⟨Nat.lt_of_le_of_lt hjp_le (Nat.max_lt.mpr ⟨hstamp, hinv.reach_lt a.place⟩),
             hinv.reach_lt a.place⟩
        · simp only [beq_eq_false_iff_ne.mpr hpl, Bool.false_eq_true, ↓reduceIte]
          exact hinv.reach_lt pl
      · simp only [hv, Bool.false_eq_true, ↓reduceIte]
        exact hinv.reach_lt pl
  rcases hev : (laneStepQuery t a).eval subEnv with ⟨⟨ans, j?⟩, ws⟩
  rw [hev] at hstep
  dsimp only at hstep
  rcases hstep with ⟨_, hjrec, hlane_ws, hval, hwf'⟩
  have hws_no_rec : ∀ k : SysKey, (∀ lk, k ≠ .lane lid lk) → k ∉ (liftLaneWrites lid ws).map (·.1) := by
    intro k hne hm
    rcases liftLaneWrites_keys lid ws k hm with ⟨lk, rfl⟩
    exact hne lk rfl
  have henv'_eq : ∀ k : SysKey,
      execEvent t outboxFor env (.lane lid a) k =
        applyEnv env (liftLaneWrites lid ws ++
          laneRecWrites lid (env (.laneRecLen lid)) j?) k := by
    intro k
    dsimp only [execEvent, RowStep.exec, sysEventStep]
    simp only [Query.eval_bind_monad, Query.eval_read, Query.eval_pure_monad, Query.eval_mapKeys]
    change applyEnv env (liftLaneWrites lid ((laneStepQuery t a).eval subEnv).2 ++
        laneRecWrites lid (env (.laneRecLen lid)) ((laneStepQuery t a).eval subEnv).1.2) k = _
    rw [hev]
  refine ⟨hwf', hreach_lt', ?_, ?_, ?_, hpol_eq', hper_eq', htip_eq'⟩
  · -- `lane_eq`
    intro lk
    rw [henv'_eq, applyEnv_append]
    cases j? with
    | none =>
      simp only [laneRecWrites, applyEnv_nil]
      rw [applyEnv_liftLaneWrites_of_lane lid ws hlane_ws env lk]
      exact hval lk
    | some j =>
      simp only [laneRecWrites, applyEnv_cons, applyEnv_nil]
      rw [writeEnv_ne _ _ (by intro eq; cases eq),
          writeEnv_ne _ _ (by intro eq; cases eq),
          applyEnv_liftLaneWrites_of_lane lid ws hlane_ws env lk]
      exact hval lk
  · -- `rec_len`
    rw [henv'_eq, applyEnv_append]
    cases j? with
    | none =>
      simp only [laneRecWrites, applyEnv_nil]
      rw [applyEnv_frame env _ (hws_no_rec _ (by intro _ eq; cases eq)),
          hinv.rec_len, ← hjrec]
    | some j =>
      simp only [laneRecWrites, applyEnv_cons, applyEnv_nil, writeEnv_self]
      rw [hinv.rec_len, ← hjrec, List.length_append, List.length_singleton]
  · -- `rec_at`
    intro i hi
    rw [henv'_eq, applyEnv_append, ← hjrec]
    cases j? with
    | none =>
      simp only [← hjrec] at hi
      simp only [laneRecWrites, applyEnv_nil]
      rw [applyEnv_frame env _ (hws_no_rec _ (by intro _ eq; cases eq))]
      exact hinv.rec_at i hi
    | some j =>
      simp only [← hjrec, List.length_append, List.length_singleton] at hi
      simp only [laneRecWrites, applyEnv_cons, applyEnv_nil]
      rw [writeEnv_ne _ _ (by intro eq; cases eq)]
      by_cases hlt : i < l.record.length
      · have hne_idx : SysKey.laneRec lid i ≠ SysKey.laneRec lid (env (.laneRecLen lid)) := by
          rw [hinv.rec_len]; intro eq; cases eq; omega
        rw [writeEnv_ne _ _ hne_idx,
            applyEnv_frame env _ (hws_no_rec _ (by intro _ eq; cases eq)),
            hinv.rec_at i hlt, List.getElem?_append_left hlt]
      · have heq_idx : i = l.record.length := by omega
        subst heq_idx
        rw [← hinv.rec_len, writeEnv_self, hinv.rec_len]
        simp

private theorem nonBase_valid_lane_stamps_lt {t : Table}
    {outboxFor : Nat → Judged → List (Nat × Act)} :
    ∀ {tr : List SysEvent} {env : SysEnv},
      ValidInterleaving t outboxFor env tr →
      (∀ ev ∈ tr, ev.isBase = false) →
      ∀ (lid : Nat) (a : Act), a ∈ projLane lid tr → a.stamp.base < env .baseTip
  | _, _, .nil, _, _, _, ha => by cases ha
  | _, _, @ValidInterleaving.base _ _ _ b _ _, hno, _, _, _ => by
    cases hno (.base b) (List.Mem.head _)
  | _, env0, @ValidInterleaving.lane _ _ _ lid' a0 rest hst hrest, hno, lid, a, ha => by
    have htip : execEvent t outboxFor env0 (.lane lid' a0) .baseTip = env0 .baseTip :=
      laneStep_preserves_baseTip t outboxFor env0 lid' a0
    have hno' : ∀ ev ∈ rest, ev.isBase = false := fun e hm => hno e (List.Mem.tail _ hm)
    by_cases hl : lid' = lid
    · subst hl
      simp only [projLane, beq_self_eq_true, ↓reduceIte, List.mem_cons] at ha
      rcases ha with rfl | htail
      · exact hst
      · rw [← htip]
        exact nonBase_valid_lane_stamps_lt hrest hno' lid' a htail
    · simp only [projLane, beq_eq_false_iff_ne.mpr hl, Bool.false_eq_true, ↓reduceIte] at ha
      rw [← htip]
      exact nonBase_valid_lane_stamps_lt hrest hno' lid a ha
  | _, env0, @ValidInterleaving.runner _ _ _ srcLid idx rest _ hrest, hno, lid, a, ha => by
    have htip : execEvent t outboxFor env0 (.runner srcLid idx) .baseTip = env0 .baseTip := by
      apply RowStep.write_frame
      intro hw
      have pw := runnerStep_wrFootprint_in t outboxFor srcLid idx env0 hw
      cases pw
    simp only [projLane] at ha
    rw [← htip]
    exact nonBase_valid_lane_stamps_lt hrest (fun e hm => hno e (List.Mem.tail _ hm)) lid a ha

private theorem execLaneSeq_inv {t : Table} (hwf_t : tableWf t = true)
    (outboxFor : Nat → Judged → List (Nat × Act))
    {base : BaseRecord} (lid : Nat) :
    ∀ (as : List Act) (l : Line) (env : SysEnv),
      SysLaneInv t base lid l env →
      (∀ a ∈ as, a.stamp.base < base.length) →
      SysLaneInv t base lid (as.foldl (Line.step t base) l)
        (execTrace t outboxFor env (as.map (.lane lid)))
  | [], _, _, hinv, _ => hinv
  | a :: as, l, env, hinv, hstamps => by
    simp only [List.foldl_cons, List.map_cons, execTrace_cons]
    exact execLaneSeq_inv hwf_t outboxFor lid as (l.step t base a)
      (execEvent t outboxFor env (.lane lid a))
      (execLaneStep_preserves_inv hwf_t outboxFor hinv a (hstamps a (List.Mem.head _)))
      (fun a' ha' => hstamps a' (List.Mem.tail _ ha'))

/-! ### Runner outbox evaluation across `otherNonBaseEvents srcLid` -/

private theorem runner_on_otherNonBase (t : Table)
    (outboxFor : Nat → Judged → List (Nat × Act)) (srcLid idx : Nat) :
    ∀ (tr : List SysEvent),
      (∀ ev ∈ tr, ev.isBase = false ∧ (∀ lid' a, ev = .lane lid' a → lid' ≠ srcLid)) →
      ∀ (env : SysEnv),
        execTrace t outboxFor env tr (.laneRec srcLid idx) = env (.laneRec srcLid idx) ∧
        ((.runner srcLid idx ∈ tr ∨ env (.runnerDone srcLid idx) = true) →
          (env (.runnerDone srcLid idx) = true →
            execTrace t outboxFor env tr (.runnerDone srcLid idx) = true ∧
            execTrace t outboxFor env tr (.runnerOutbox srcLid idx) =
              env (.runnerOutbox srcLid idx)) ∧
          (env (.runnerDone srcLid idx) = false →
            .runner srcLid idx ∈ tr →
            execTrace t outboxFor env tr (.runnerDone srcLid idx) = true ∧
            execTrace t outboxFor env tr (.runnerOutbox srcLid idx) =
              match env (.laneRec srcLid idx) with
              | some j => if j.verdict == .taken then outboxFor srcLid j else []
              | none => []))
  | [], _, env => by
    refine ⟨rfl, fun _ => ⟨fun hd => ⟨hd, rfl⟩, fun _ hm => by cases hm⟩⟩
  | ev :: rest, htr, env => by
    have hrest_props : ∀ e ∈ rest, e.isBase = false ∧ (∀ lid' a, e = .lane lid' a → lid' ≠ srcLid) :=
      fun e hm => htr e (List.Mem.tail _ hm)
    let env₁ := execEvent t outboxFor env ev
    have ⟨hrec_rest, hrun_rest⟩ := runner_on_otherNonBase t outboxFor srcLid idx rest hrest_props env₁
    have ⟨hnb, hnl⟩ := htr ev (List.Mem.head _)
    have hrec1 : env₁ (.laneRec srcLid idx) = env (.laneRec srcLid idx) := by
      cases ev with
      | base _ => cases hnb
      | lane lid' a =>
        have hne := hnl lid' a rfl
        apply RowStep.write_frame
        intro hw
        have pw := laneStep_wrFootprint_in t outboxFor lid' a env hw
        exact hne pw.1.symm
      | runner s' i' =>
        apply RowStep.write_frame
        intro hw
        have pw := runnerStep_wrFootprint_in t outboxFor s' i' env hw
        cases pw
    simp only [execTrace_cons]
    refine ⟨hrec_rest.trans hrec1, ?_⟩
    intro hor
    by_cases hev_self : ev = .runner srcLid idx
    · subst hev_self
      refine ⟨?_, ?_⟩
      · intro hd
        have hd1 : env₁ (.runnerDone srcLid idx) = true := by
          dsimp only [env₁, execEvent, RowStep.exec, sysEventStep]
          simp [Query.eval_bind_monad, Query.eval_read, hd]
        have hout1 : env₁ (.runnerOutbox srcLid idx) = env (.runnerOutbox srcLid idx) := by
          dsimp only [env₁, execEvent, RowStep.exec, sysEventStep]
          simp [Query.eval_bind_monad, Query.eval_read, hd]
        have ⟨hA, _⟩ := hrun_rest (Or.inr hd1)
        rcases hA hd1 with ⟨hdoneF, houtF⟩
        exact ⟨hdoneF, houtF.trans hout1⟩
      · intro hdf _
        have hne_do : SysKey.runnerDone srcLid idx ≠ SysKey.runnerOutbox srcLid idx := by
          intro eq; cases eq
        have hd1 : env₁ (.runnerDone srcLid idx) = true := by
          dsimp only [env₁, execEvent, RowStep.exec, sysEventStep]
          simp only [Query.eval_bind_monad, Query.eval_read, hdf, Bool.false_eq_true,
            ↓reduceIte, Query.eval_pure_monad, applyEnv_cons, applyEnv_nil,
            writeEnv_ne _ _ hne_do, writeEnv_self]
        have hout1 : env₁ (.runnerOutbox srcLid idx) =
            (match env (.laneRec srcLid idx) with
             | some j => if j.verdict == .taken then outboxFor srcLid j else []
             | none => []) := by
          dsimp only [env₁, execEvent, RowStep.exec, sysEventStep]
          simp only [Query.eval_bind_monad, Query.eval_read, hdf, Bool.false_eq_true,
            ↓reduceIte, Query.eval_pure_monad, applyEnv_cons, applyEnv_nil, writeEnv_self]
        have ⟨hA, _⟩ := hrun_rest (Or.inr hd1)
        rcases hA hd1 with ⟨hdoneF, houtF⟩
        exact ⟨hdoneF, houtF.trans hout1⟩
    · -- `ev ≠ .runner srcLid idx`: `ev` leaves `.runnerDone srcLid idx` and `.runnerOutbox srcLid idx` untouched
      have hunch_done : env₁ (.runnerDone srcLid idx) = env (.runnerDone srcLid idx) := by
        apply RowStep.write_frame
        intro hw
        cases ev with
        | base _ => cases hnb
        | lane lid' a =>
          have pw := laneStep_wrFootprint_in t outboxFor lid' a env hw; cases pw
        | runner s' i' =>
          have pw := runnerStep_wrFootprint_in t outboxFor s' i' env hw
          exact hev_self (by rw [pw.1, pw.2])
      have hunch_out : env₁ (.runnerOutbox srcLid idx) = env (.runnerOutbox srcLid idx) := by
        apply RowStep.write_frame
        intro hw
        cases ev with
        | base _ => cases hnb
        | lane lid' a =>
          have pw := laneStep_wrFootprint_in t outboxFor lid' a env hw; cases pw
        | runner s' i' =>
          have pw := runnerStep_wrFootprint_in t outboxFor s' i' env hw
          exact hev_self (by rw [pw.1, pw.2])
      have hor' : .runner srcLid idx ∈ rest ∨ env₁ (.runnerDone srcLid idx) = true := by
        rcases hor with hm | hd
        · rcases List.mem_cons.mp hm with rfl | htail
          · exact False.elim (hev_self rfl)
          · exact Or.inl htail
        · exact Or.inr (hunch_done.trans hd)
      rcases hrun_rest hor' with ⟨hA, hB⟩
      refine ⟨?_, ?_⟩
      · intro hd
        rcases hA (hunch_done.trans hd) with ⟨h1, h2⟩
        exact ⟨h1, h2.trans hunch_out⟩
      · intro hdf hm
        rcases List.mem_cons.mp hm with rfl | htail
        · exact False.elim (hev_self rfl)
        · rcases hB (hunch_done.trans hdf) htail with ⟨h1, h2⟩
          rw [hrec1] at h2
          exact ⟨h1, h2⟩

private theorem nonBaseEvents_cons (ev : SysEvent) (rest : List SysEvent) :
    nonBaseEvents (ev :: rest) =
      if !ev.isBase then ev :: nonBaseEvents rest else nonBaseEvents rest :=
  List.filter_cons

private theorem projLane_nonBaseEvents (lid : Nat) :
    ∀ (tr : List SysEvent), projLane lid (nonBaseEvents tr) = projLane lid tr
  | [] => rfl
  | .base _ :: rest => by
    rw [nonBaseEvents_cons]
    simp only [SysEvent.isBase, Bool.not_true, Bool.false_eq_true, ↓reduceIte, projLane]
    exact projLane_nonBaseEvents lid rest
  | .lane lid' a :: rest => by
    rw [nonBaseEvents_cons]
    simp only [SysEvent.isBase, Bool.not_false, ↓reduceIte, projLane]
    by_cases h : (lid' == lid) = true
    · simp only [h, ↓reduceIte, projLane_nonBaseEvents lid rest]
    · simp only [h, Bool.false_eq_true, ↓reduceIte, projLane_nonBaseEvents lid rest]
  | .runner _ _ :: rest => by
    rw [nonBaseEvents_cons]
    simp only [SysEvent.isBase, Bool.not_false, ↓reduceIte, projLane]
    exact projLane_nonBaseEvents lid rest

/-! ## 7. Main Replay Theorems: Universal Equivalence & Interleaving Confluence -/

/-- **Universal Multi-Line + Base + Runner Replay Equivalence (`∀ tr`).**
For *every* `Table` satisfying `tableWf` (including `Table.v3` and `Table.page`),
*every* runner reaction function `outboxFor`, *every* Base bootstrap state `sBase`
(`StateWf sBase`), *every* family of initial lane states `initLane : Nat → State`
(`∀ lid, StateWf (initLane lid)` with initial reached base `= 0`), and *every*
`ValidInterleaving` schedule `tr : List SysEvent` from `initSysEnv t sBase initLane`:

1. Base's record equals `(Machine.runBase t sBase (projBase tr)).1.record`;
2. Every Base `LaneKey` row equals `foldLaneVal` on `(Machine.runBase t sBase (projBase tr)).1`;
3. Every lane `lid`'s record equals
   `(Machine.run t (Machine.runBase t sBase (projBase tr)).2 (initLane lid) (projLane lid tr)).record`;
4. Every lane `lid`'s `LaneKey` rows equal `foldLaneVal` on
   `Machine.run t (Machine.runBase t sBase (projBase tr)).2 (initLane lid) (projLane lid tr)`;
5. Every `(srcLid, idx)` fired by `.runner srcLid idx ∈ tr` is marked `done = true`
   and holds the exact reaction outbox for entry `idx` of lane `srcLid`'s record. -/
theorem replay_matches_fold_machine {t : Table} (hwf_t : tableWf t = true)
    (outboxFor : Nat → Judged → List (Nat × Act))
    {sBase : State} (hwf_base : StateWf sBase)
    {initLane : Nat → State} (hwf_lanes : ∀ lid, StateWf (initLane lid))
    (hreach0 : ∀ lid pl, (reachedOf (initLane lid) pl).base = 0)
    {tr : List SysEvent}
    (hvalid : ValidInterleaving t outboxFor (initSysEnv t sBase initLane) tr) :
    let envFinal := execTrace t outboxFor (initSysEnv t sBase initLane) tr
    let (lBaseFinal, baseFinal) := Machine.runBase t sBase (projBase tr)
    envFinal .baseRecord = lBaseFinal.record ∧
    (∀ lk : LaneKey, envFinal (.baseLine lk) = foldLaneVal t lBaseFinal lk) ∧
    (∀ lid : Nat, extractLaneRecord envFinal lid =
      (Machine.run t baseFinal (initLane lid) (projLane lid tr)).record) ∧
    (∀ (lid : Nat) (lk : LaneKey), envFinal (.lane lid lk) =
      foldLaneVal t (Machine.run t baseFinal (initLane lid) (projLane lid tr)) lk) ∧
    (∀ (srcLid idx : Nat), .runner srcLid idx ∈ tr →
      envFinal (.runnerDone srcLid idx) = true ∧
      envFinal (.runnerOutbox srcLid idx) =
        match (Machine.run t baseFinal (initLane srcLid) (projLane srcLid tr)).record[idx]? with
        | some j => if j.verdict == .taken then outboxFor srcLid j else []
        | none => []) := by
  dsimp only
  let env0 := initSysEnv t sBase initLane
  have hrdy0 : SysReady env0 := by
    refine ⟨Nat.le_refl 1, ?_⟩
    intro lid pl
    have hm := ofState_matchesFold t (initLane lid) (hwf_lanes lid).chain (.reached pl)
    dsimp only [env0, initSysEnv]
    rw [hm]
    dsimp only [foldLaneVal]
    rw [hreach0 lid pl]
    exact Nat.zero_lt_one
  rcases execTrace_bubble_base t outboxFor hvalid hrdy0 with ⟨hbub1, _, hvalNB⟩
  let envBase := execTrace t outboxFor env0 ((projBase tr).map .base)
  have hnoBase_NB : ∀ ev ∈ nonBaseEvents tr, ev.isBase = false := nonBaseEvents_no_base tr
  have hbaseInv : SysBaseInv t (Machine.runBase t sBase (projBase tr)).1
      (Machine.runBase t sBase (projBase tr)).2 envBase := by
    have h0 := execBaseSeq_inv hwf_t outboxFor (projBase tr) ⟨sBase, []⟩ [policyOf sBase] env0
      (initSysEnv_baseInv t sBase initLane hwf_base)
    unfold Machine.runBase
    exact h0
  have hprojLane_NB : ∀ lid, projLane lid (nonBaseEvents tr) = projLane lid tr :=
    fun lid => projLane_nonBaseEvents lid tr
  -- Helper building `SysLaneInv` after `((projBase tr).map .base) ++ ((projLane lid tr).map (.lane lid))`
  have hlaneAfter : ∀ lid : Nat,
      SysLaneInv t (Machine.runBase t sBase (projBase tr)).2 lid
        (Machine.run t (Machine.runBase t sBase (projBase tr)).2 (initLane lid) (projLane lid tr))
        (execTrace t outboxFor envBase ((projLane lid tr).map (.lane lid))) := by
    intro lid
    rcases baseSeq_preserves_laneInit t outboxFor (projBase tr) env0 lid with ⟨hl_eq, hlen_eq, _⟩
    have hlaneInv0 : SysLaneInv t (Machine.runBase t sBase (projBase tr)).2 lid
        ⟨initLane lid, []⟩ envBase := by
      refine ⟨hwf_lanes lid, ?_, ?_, ?_, ?_, hbaseInv.pol_eq, hbaseInv.per_eq, hbaseInv.tip_eq⟩
      · intro pl; rw [hreach0 lid pl]; exact hbaseInv.len_pos
      · intro lk; dsimp only [envBase]; rw [hl_eq lk]
        exact ofState_matchesFold t (initLane lid) (hwf_lanes lid).chain lk
      · dsimp only [envBase]; rw [hlen_eq]; rfl
      · intro _ hi; simp at hi
    have hstamps : ∀ a ∈ projLane lid tr,
        a.stamp.base < (Machine.runBase t sBase (projBase tr)).2.length := by
      intro a ha
      rw [← hprojLane_NB lid] at ha
      rw [← hbaseInv.tip_eq]
      exact nonBase_valid_lane_stamps_lt hvalNB hnoBase_NB lid a ha
    exact execLaneSeq_inv hwf_t outboxFor lid (projLane lid tr) ⟨initLane lid, []⟩
      envBase hlaneInv0 hstamps
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · -- 1. Base record
    rw [hbub1, execTrace_append,
        nonBase_preserves_baseKeys t outboxFor (nonBaseEvents tr) hnoBase_NB envBase (k := .baseRecord) trivial]
    exact hbaseInv.rec_eq
  · -- 2. Base `LaneKey` tables
    intro lk
    rw [hbub1, execTrace_append,
        nonBase_preserves_baseKeys t outboxFor (nonBaseEvents tr) hnoBase_NB envBase (k := .baseLine lk) trivial]
    exact hbaseInv.line_eq lk
  · -- 3. Per-lane `extractLaneRecord`
    intro lid
    have hbub2 := execTrace_bubble_lane t outboxFor lid hvalNB hnoBase_NB
    rw [hprojLane_NB lid] at hbub2
    have heq_env : execTrace t outboxFor env0 tr =
        execTrace t outboxFor
          (execTrace t outboxFor envBase ((projLane lid tr).map (.lane lid)))
          (otherNonBaseEvents lid (nonBaseEvents tr)) := by
      rw [hbub1, execTrace_append, hbub2, execTrace_append]
    let envAfterLane := execTrace t outboxFor envBase ((projLane lid tr).map (.lane lid))
    have hlen_pres : execTrace t outboxFor env0 tr (.laneRecLen lid) =
        envAfterLane (.laneRecLen lid) := by
      rw [heq_env]
      exact otherNonBase_preserves_targetLane t outboxFor lid _
        (otherNonBaseEvents_props lid hnoBase_NB) envAfterLane (k := .laneRecLen lid) rfl
    have hslot_pres : ∀ i, execTrace t outboxFor env0 tr (.laneRec lid i) =
        envAfterLane (.laneRec lid i) := by
      intro i
      rw [heq_env]
      exact otherNonBase_preserves_targetLane t outboxFor lid _
        (otherNonBaseEvents_props lid hnoBase_NB) envAfterLane (k := .laneRec lid i) rfl
    unfold extractLaneRecord
    rw [hlen_pres]
    have hcongr : (List.range (envAfterLane (.laneRecLen lid))).filterMap
        (fun i => execTrace t outboxFor env0 tr (.laneRec lid i)) =
        extractLaneRecord envAfterLane lid := by
      unfold extractLaneRecord
      apply filterMap_congr_local
      intro i _; exact hslot_pres i
    rw [hcongr]
    exact (hlaneAfter lid).extractRecord_eq
  · -- 4. Per-lane `LaneKey` tables
    intro lid lk
    have hbub2 := execTrace_bubble_lane t outboxFor lid hvalNB hnoBase_NB
    rw [hprojLane_NB lid] at hbub2
    rw [hbub1, execTrace_append, hbub2, execTrace_append,
        otherNonBase_preserves_targetLane t outboxFor lid _
          (otherNonBaseEvents_props lid hnoBase_NB) _ (k := .lane lid lk) rfl]
    exact (hlaneAfter lid).lane_eq lk
  · -- 5. Core runner `done` and `outbox` for every fired `(srcLid, idx)`
    intro srcLid idx hmem
    have hbub2 := execTrace_bubble_lane t outboxFor srcLid hvalNB hnoBase_NB
    rw [hprojLane_NB srcLid] at hbub2
    rw [hbub1, execTrace_append, hbub2, execTrace_append]
    let envAfterSrc := execTrace t outboxFor envBase ((projLane srcLid tr).map (.lane srcLid))
    have hdone0 : envAfterSrc (.runnerDone srcLid idx) = false := by
      have h1 : ∀ (as : List Act) (e : SysEnv),
          execTrace t outboxFor e (as.map (.lane srcLid)) (.runnerDone srcLid idx) =
          e (.runnerDone srcLid idx) := by
        intro as
        induction as with
        | nil => intro _; rfl
        | cons a rest ih =>
          intro e
          simp only [List.map_cons, execTrace_cons]
          rw [ih]
          apply RowStep.write_frame
          intro hw
          have pw := laneStep_wrFootprint_in t outboxFor srcLid a e hw
          cases pw
      have h2 : ∀ (bs : List Act) (e : SysEnv),
          execTrace t outboxFor e (bs.map .base) (.runnerDone srcLid idx) =
          e (.runnerDone srcLid idx) := by
        intro bs
        induction bs with
        | nil => intro _; rfl
        | cons b rest ih =>
          intro e
          simp only [List.map_cons, execTrace_cons]
          rw [ih]
          apply RowStep.write_frame
          intro hw
          have pw := baseStep_wrFootprint_in t outboxFor b e hw
          cases pw
      dsimp only [envAfterSrc, envBase]
      rw [h1, h2]
      rfl
    have hmem_other : .runner srcLid idx ∈ otherNonBaseEvents srcLid (nonBaseEvents tr) := by
      unfold otherNonBaseEvents nonBaseEvents
      rw [List.mem_filter]
      refine ⟨List.mem_filter.mpr ⟨hmem, rfl⟩, rfl⟩
    -- Notice `idx < (Machine.run ...).record.length` because `.runner srcLid idx ∈ tr` was valid!
    have hidx_lt : idx <
        (Machine.run t (Machine.runBase t sBase (projBase tr)).2 (initLane srcLid) (projLane srcLid tr)).record.length := by
      have hval_nb_lt : ∀ {tr' : List SysEvent} {e : SysEnv},
          ValidInterleaving t outboxFor e tr' →
          .runner srcLid idx ∈ tr' →
          idx < execTrace t outboxFor e tr' (.laneRecLen srcLid) := by
        intro tr' e hv
        induction hv with
        | nil => intro hm; cases hm
        | @base e0 b rest _ ih =>
          intro hm
          rcases List.mem_cons.mp hm with h0 | htail
          · cases h0
          · exact ih htail
        | @lane e0 lid' a rest _ _ ih =>
          intro hm
          rcases List.mem_cons.mp hm with h0 | htail
          · cases h0
          · exact ih htail
        | @runner e0 s' i' rest hlt_cur hrest ih =>
          intro hm
          rcases List.mem_cons.mp hm with h0 | htail
          · cases h0
            -- `e (.laneRecLen srcLid)` never decreases along any trace!
            have hmono_tr : ∀ (xs : List SysEvent) (eA : SysEnv),
                eA (.laneRecLen srcLid) ≤ execTrace t outboxFor eA xs (.laneRecLen srcLid) := by
              intro xs
              induction xs with
              | nil => intro _; exact Nat.le_refl _
              | cons ev' xs' ihx =>
                intro eA
                simp only [execTrace_cons]
                refine Nat.le_trans ?_ (ihx _)
                cases ev' with
                | base b =>
                  rw [baseStep_preserves_laneRecLen]; exact Nat.le_refl _
                | lane lid' a =>
                  by_cases hl : lid' = srcLid
                  · subst hl; exact laneStep_laneRecLen_mono t outboxFor eA lid' a
                  · have hfr : execEvent t outboxFor eA (.lane lid' a) (.laneRecLen srcLid) =
                        eA (.laneRecLen srcLid) := by
                      apply RowStep.write_frame
                      intro hw
                      have pw := laneStep_wrFootprint_in t outboxFor lid' a eA hw
                      exact hl pw.symm
                    rw [hfr]; exact Nat.le_refl _
                | runner s2 i2 =>
                  have hfr : execEvent t outboxFor eA (.runner s2 i2) (.laneRecLen srcLid) =
                      eA (.laneRecLen srcLid) := by
                    apply RowStep.write_frame
                    intro hw
                    have pw := runnerStep_wrFootprint_in t outboxFor s2 i2 eA hw
                    cases pw
                  rw [hfr]; exact Nat.le_refl _
            have hfr0 : execEvent t outboxFor e0 (.runner srcLid idx) (.laneRecLen srcLid) =
                e0 (.laneRecLen srcLid) := by
              apply RowStep.write_frame
              intro hw
              have pw := runnerStep_wrFootprint_in t outboxFor srcLid idx e0 hw
              cases pw
            simp only [execTrace_cons]
            exact Nat.lt_of_lt_of_le hlt_cur (by rw [← hfr0]; exact hmono_tr rest _)
          · exact ih htail
      have h1 := hval_nb_lt hvalid hmem
      rw [hbub1, execTrace_append, hbub2, execTrace_append,
          otherNonBase_preserves_targetLane t outboxFor srcLid _
            (otherNonBaseEvents_props srcLid hnoBase_NB) envAfterSrc (k := .laneRecLen srcLid) rfl] at h1
      dsimp only [envAfterSrc] at h1
      rw [(hlaneAfter srcLid).rec_len] at h1
      exact h1
    have hrec_slot : envAfterSrc (.laneRec srcLid idx) =
        (Machine.run t (Machine.runBase t sBase (projBase tr)).2 (initLane srcLid) (projLane srcLid tr)).record[idx]? :=
      (hlaneAfter srcLid).rec_at idx hidx_lt
    rcases runner_on_otherNonBase t outboxFor srcLid idx
      (otherNonBaseEvents srcLid (nonBaseEvents tr))
      (otherNonBaseEvents_props srcLid hnoBase_NB) envAfterSrc with ⟨_, hrun⟩
    rcases (hrun (Or.inl hmem_other)).2 hdone0 hmem_other with ⟨hdF, houtF⟩
    rw [hrec_slot] at houtF
    cases hslot_v : (Machine.run t (Machine.runBase t sBase (projBase tr)).2 (initLane srcLid) (projLane srcLid tr)).record[idx]? with
    | none =>
      rw [hslot_v] at houtF
      exact ⟨hdF, houtF⟩
    | some j =>
      rw [hslot_v] at houtF
      exact ⟨hdF, houtF⟩

/-- **Main Interleaving Confluence Theorem (from the Frame Lemma).**
Any two `ValidInterleaving` traces `tr₁` and `tr₂` of Base, arbitrarily many
lanes, and the core's runner that keep each line's own order
(`projBase tr₁ = projBase tr₂` and `∀ lid, projLane lid tr₁ = projLane lid tr₂`)
— with each lane act's base point existing when it is judged — give Base and
every lane the exact same record and table state, and give every runner slot
fired in both traces the exact same outbox. -/
theorem replay_interleaving_confluence {t : Table} (hwf_t : tableWf t = true)
    (outboxFor : Nat → Judged → List (Nat × Act))
    {sBase : State} (hwf_base : StateWf sBase)
    {initLane : Nat → State} (hwf_lanes : ∀ lid, StateWf (initLane lid))
    (hreach0 : ∀ lid pl, (reachedOf (initLane lid) pl).base = 0)
    {tr₁ tr₂ : List SysEvent}
    (hvalid₁ : ValidInterleaving t outboxFor (initSysEnv t sBase initLane) tr₁)
    (hvalid₂ : ValidInterleaving t outboxFor (initSysEnv t sBase initLane) tr₂)
    (hproj_base : projBase tr₁ = projBase tr₂)
    (hproj_lanes : ∀ lid : Nat, projLane lid tr₁ = projLane lid tr₂) :
    let env₁ := execTrace t outboxFor (initSysEnv t sBase initLane) tr₁
    let env₂ := execTrace t outboxFor (initSysEnv t sBase initLane) tr₂
    env₁ .baseRecord = env₂ .baseRecord ∧
    (∀ lk : LaneKey, env₁ (.baseLine lk) = env₂ (.baseLine lk)) ∧
    (∀ lid : Nat, extractLaneRecord env₁ lid = extractLaneRecord env₂ lid) ∧
    (∀ (lid : Nat) (lk : LaneKey), env₁ (.lane lid lk) = env₂ (.lane lid lk)) ∧
    (∀ (srcLid idx : Nat), .runner srcLid idx ∈ tr₁ → .runner srcLid idx ∈ tr₂ →
      env₁ (.runnerOutbox srcLid idx) = env₂ (.runnerOutbox srcLid idx)) := by
  dsimp only
  rcases replay_matches_fold_machine hwf_t outboxFor hwf_base hwf_lanes hreach0 hvalid₁ with
    ⟨hbRec₁, hbLine₁, hlRec₁, hlLine₁, hRun₁⟩
  rcases replay_matches_fold_machine hwf_t outboxFor hwf_base hwf_lanes hreach0 hvalid₂ with
    ⟨hbRec₂, hbLine₂, hlRec₂, hlLine₂, hRun₂⟩
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · rw [hbRec₁, hbRec₂, hproj_base]
  · intro lk; rw [hbLine₁ lk, hbLine₂ lk, hproj_base]
  · intro lid; rw [hlRec₁ lid, hlRec₂ lid, hproj_base, hproj_lanes lid]
  · intro lid lk; rw [hlLine₁ lid lk, hlLine₂ lid lk, hproj_base, hproj_lanes lid]
  · intro srcLid idx hm1 hm2
    rw [(hRun₁ srcLid idx hm1).2, (hRun₂ srcLid idx hm2).2, hproj_base, hproj_lanes srcLid]

/-- Zero-hypothesis corollary of `replay_interleaving_confluence` for `Table.v3`
starting from empty Base and lane states `{}`. -/
theorem replay_interleaving_confluence_v3_empty
    (outboxFor : Nat → Judged → List (Nat × Act))
    {tr₁ tr₂ : List SysEvent}
    (hvalid₁ : ValidInterleaving Table.v3 outboxFor (initSysEnv Table.v3 {} (fun _ => {})) tr₁)
    (hvalid₂ : ValidInterleaving Table.v3 outboxFor (initSysEnv Table.v3 {} (fun _ => {})) tr₂)
    (hproj_base : projBase tr₁ = projBase tr₂)
    (hproj_lanes : ∀ lid : Nat, projLane lid tr₁ = projLane lid tr₂) :
    let env₁ := execTrace Table.v3 outboxFor (initSysEnv Table.v3 {} (fun _ => {})) tr₁
    let env₂ := execTrace Table.v3 outboxFor (initSysEnv Table.v3 {} (fun _ => {})) tr₂
    env₁ .baseRecord = env₂ .baseRecord ∧
    (∀ lk : LaneKey, env₁ (.baseLine lk) = env₂ (.baseLine lk)) ∧
    (∀ lid : Nat, extractLaneRecord env₁ lid = extractLaneRecord env₂ lid) ∧
    (∀ (lid : Nat) (lk : LaneKey), env₁ (.lane lid lk) = env₂ (.lane lid lk)) ∧
    (∀ (srcLid idx : Nat), .runner srcLid idx ∈ tr₁ → .runner srcLid idx ∈ tr₂ →
      env₁ (.runnerOutbox srcLid idx) = env₂ (.runnerOutbox srcLid idx)) :=
  replay_interleaving_confluence wf_v3 outboxFor StateWf.empty
    (fun _ => StateWf.empty) (fun _ _ => rfl) hvalid₁ hvalid₂ hproj_base hproj_lanes

/-! ## 8. Sharpness witnesses: neither Law 5 nor per-line order can be dropped -/

/-- Base act signing in person 1 via `.vault` on Base (door act, `.system`). -/
def v3BaseSignInPerson1Act : Act :=
  { id := .picked .system 1
    sender := { who := .system }
    place := .fixed
    starts := [
      { id := 1, kind := .vault, holder := .person 1, payload := .body .none }
    ] }

/-- Door act on Base (`Table.v3`) signing in person `1` via `.vault` on
`.person 1` (`Table.v3.entry .vault` has `sits := .person`, `startedBy := .door`). -/
def v3BaseBootstrapWayAndVaultAct : Act :=
  { id := .picked .system 1
    sender := { who := .system }
    place := .person 1
    starts := [
      { id := 1, kind := .vault, holder := .person 1, payload := .body .none }
    ] }

/-- Bootstrap Base state (`State.base3`) with owner `0`, sign-in way `0` at
snapshot `0`, and person `1` NOT yet signed in until Base act `1`
(`v3BaseBootstrapWayAndVaultAct`). -/
def v3WayOnlyBaseInit : State :=
  State.base3 [⟨99, 0, 1⟩] 1 98 [(100, 0)] [] []

theorem v3WayOnlyBaseInit_wf : StateWf v3WayOnlyBaseInit :=
  StateWf.of_bootstrap v3WayOnlyBaseInit (by decide) rfl (by decide) (by decide) (by decide)

def v3MakeLaneAtBase1Act : Act :=
  { v3MakeOpenLaneAct with stamp := { base := 1 } }

/-- **Sharpness Witness 1: Dropping Law 5's Base-Point-Existence Condition Breaks Confluence.**
Consider the valid trace `[.base v3BaseBootstrapWayAndVaultAct, .lane 0 v3MakeLaneAtBase1Act]`
versus the *invalid* premature-Base-point schedule
`[.lane 0 v3MakeLaneAtBase1Act, .base v3BaseBootstrapWayAndVaultAct]` (which has
identical `projBase` and `projLane 0`, but judges `v3MakeLaneAtBase1Act` stamped
at `base := 1` when `env .baseTip = 1` before Base point `1` exists).
- In the valid schedule, `v3MakeLaneAtBase1Act` sees person `1` signed in at Base
  point `1` and is **`.taken`**;
- Against Base before Base act `1` (or in the premature table schedule where
  person snapshot `(1, 1)` is still `{}`), `v3MakeLaneAtBase1Act` is **refused**! -/
theorem premature_base_point_changes_record :
    let out0 : Nat → Judged → List (Nat × Act) := fun _ _ => []
    let env0 := initSysEnv Table.v3 v3WayOnlyBaseInit (fun _ => {})
    let trValid : List SysEvent :=
      [.base v3BaseBootstrapWayAndVaultAct, .lane 0 v3MakeLaneAtBase1Act]
    let trPremature : List SysEvent :=
      [.lane 0 v3MakeLaneAtBase1Act, .base v3BaseBootstrapWayAndVaultAct]
    projBase trValid = projBase trPremature ∧
    (∀ lid, projLane lid trValid = projLane lid trPremature) ∧
    ValidInterleaving Table.v3 out0 env0 trValid ∧
    ¬ ValidInterleaving Table.v3 out0 env0 trPremature ∧
    (extractLaneRecord (execTrace Table.v3 out0 env0 trValid) 0).map (·.verdict) = [.taken] ∧
    (Machine.run Table.v3 (Machine.runBase Table.v3 v3WayOnlyBaseInit []).2 {}
      [v3MakeLaneAtBase1Act]).record.map (·.verdict) = [.refused .code] := by
  dsimp only
  let out0 : Nat → Judged → List (Nat × Act) := fun _ _ => []
  let env0 := initSysEnv Table.v3 v3WayOnlyBaseInit (fun _ => {})
  have hval : ValidInterleaving Table.v3 out0 env0
      [.base v3BaseBootstrapWayAndVaultAct, .lane 0 v3MakeLaneAtBase1Act] := by
    apply ValidInterleaving.base
    apply ValidInterleaving.lane
    · rw [baseStep_tip_eq]; decide
    · exact ValidInterleaving.nil
  have hnot_val : ¬ ValidInterleaving Table.v3 out0 env0
      [.lane 0 v3MakeLaneAtBase1Act, .base v3BaseBootstrapWayAndVaultAct] := by
    intro hv
    cases hv with
    | lane hlt _ =>
      change 1 < 1 at hlt
      omega
  have hrep := replay_matches_fold_machine wf_v3 out0 v3WayOnlyBaseInit_wf
    (fun _ => StateWf.empty) (fun _ _ => rfl) hval
  refine ⟨rfl, ?_, hval, hnot_val, ?_, by decide⟩
  · intro lid
    by_cases h0 : (0 == lid) = true <;> simp [projLane, h0]
  · rw [hrep.2.2.1 0]
    decide

/-- **Sharpness Witness 2: Dropping Per-Line Order Preservation Breaks Confluence.**
On lane `0` under `Table.v3`, `[v3MakeOpenLaneAct, v3GivePart0WriteAct]` yields
verdicts `[.taken, .taken]`, whereas swapping those two acts on the *same* lane
yields `[.refused .live, .taken]`. -/
theorem same_lane_reorder_changes_record :
    (Machine.run Table.v3 v3DemoBase {}
      [v3MakeOpenLaneAct, v3GivePart0WriteAct]).record.map (·.verdict) =
      [.taken, .taken] ∧
    (Machine.run Table.v3 v3DemoBase {}
      [v3GivePart0WriteAct, v3MakeOpenLaneAct]).record.map (·.verdict) =
      [.refused .live, .taken] ∧
    (Machine.run Table.v3 v3DemoBase {}
      [v3MakeOpenLaneAct, v3GivePart0WriteAct]).record ≠
    (Machine.run Table.v3 v3DemoBase {}
      [v3GivePart0WriteAct, v3MakeOpenLaneAct]).record := by
  refine ⟨by decide, by decide, ?_⟩
  intro heq
  have hv := congrArg (List.map (·.verdict)) heq
  revert hv
  decide

end Fusion
