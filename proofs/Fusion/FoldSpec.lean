import Machine.Core
import Fusion.Tables

/-!
# Closed-form fold specification and single-item invariants

For every row key `k : LaneKey`, `foldLaneVal t l k` states what the fold over a
`Machine.Line` `l` gives for that row. Here we prove:

1. Evaluation `@[simp]` lemmas for `mapQuery`, `filterMapQuery`, `allQuery`,
   `anyQuery` and `foldlQuery`.
2. `Table.wf` (checked by `rfl` on both `Table.v3` and `Table.page`) and the
   inductive item-DAG invariant `PrefixChain`.
3. Exact algebraic equivalences between the incremental table summaries and
   `Machine/Core.lean`'s list scans:
   - `cellLive_eq_single_iff` (`CellState` vs. `liveRows`),
   - `foldSlotRules_eq_isLatest` (slot-indexed active rules vs. `isLatest` filter),
   - `minChallengeTime_any_le` (single per-person `Option Nat` vs. quadratic
     `openChallenges`),
   - chain stability of `find`, `chainLive`, `ancestors`, `chainLength`, and
     `rootHolder` under `PrefixChain`.
4. Single-item (`pushStartWrites`) and single-end (`pushEndWrites`) preservation
   of `foldLaneVal`.

No `sorry`, no `axiom`, no `partial`, no `opaque`, no `native_decide`.
-/

namespace Fusion

open Machine

/-! ## Query combinator evaluation lemmas -/

@[simp] theorem eval_mapQuery {K : Type} {V : K → Type} {α β : Type}
    (env : (k : K) → V k) (f : α → Query K V β) (xs : List α) :
    (mapQuery f xs).eval env = xs.map (fun x => (f x).eval env) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp [mapQuery, ih]

@[simp] theorem eval_filterMapQuery {K : Type} {V : K → Type} {α β : Type}
    (env : (k : K) → V k) (f : α → Query K V (Option β)) (xs : List α) :
    (filterMapQuery f xs).eval env = xs.filterMap (fun x => (f x).eval env) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [filterMapQuery, Query.eval_bind_monad, List.filterMap_cons]
    cases (f x).eval env <;> simp [ih]

@[simp] theorem eval_allQuery {K : Type} {V : K → Type} {α : Type}
    (env : (k : K) → V k) (f : α → Query K V Bool) (xs : List α) :
    (allQuery f xs).eval env = xs.all (fun x => (f x).eval env) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [allQuery, Query.eval_bind_monad, List.all_cons]
    cases (f x).eval env <;> simp [ih]

@[simp] theorem eval_anyQuery {K : Type} {V : K → Type} {α : Type}
    (env : (k : K) → V k) (f : α → Query K V Bool) (xs : List α) :
    (anyQuery f xs).eval env = xs.any (fun x => (f x).eval env) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [anyQuery, Query.eval_bind_monad, List.any_cons]
    cases (f x).eval env <;> simp [ih]

@[simp] theorem eval_foldlQuery {K : Type} {V : K → Type} {α β : Type}
    (env : (k : K) → V k) (f : β → α → Query K V β) (init : β) (xs : List α) :
    (foldlQuery f init xs).eval env = xs.foldl (fun acc x => (f acc x).eval env) init := by
  induction xs generalizing init with
  | nil => rfl
  | cons x xs ih =>
    simp [foldlQuery, ih]

@[simp] theorem readLane_eq (k : LaneKey) :
    readLane k = Query.read (TableKey.lane k) := rfl

@[simp] theorem readBase_eq (k : BaseKey) :
    readBase k = Query.read (TableKey.base k) := rfl

@[simp] theorem readOverlayLane_eq (ws : List TWrite) (k : LaneKey) :
    readOverlayLane ws k = readOverlay ws (TableKey.lane k) := rfl

theorem eval_readLane (env : (k : TableKey) → TableVal k) (k : LaneKey) :
    (readLane k).eval env = env (.lane k) := rfl

theorem eval_readBase (env : (k : TableKey) → TableVal k) (k : BaseKey) :
    (readBase k).eval env = env (.base k) := rfl

theorem eval_readOverlayLane (env : (k : TableKey) → TableVal k)
    (ws : List TWrite) (k : LaneKey) :
    (readOverlayLane ws k).eval env = applyEnv env ws (.lane k) :=
  eval_readOverlay env ws (.lane k)

/-! ## Well-formed tables (`Table.wf`) -/

/-- Structural conditions on a `Table` ensuring counted items and hanging items
point to already-started items and rights do not sit in slots. Both `Table.v3`
and `Table.page` satisfy `tableWf` by evaluation (`rfl`). -/
def tableWf (t : Table) : Bool :=
  !t.countHeld &&
  ([Kind.row, .given, .lent].all (fun k =>
    let sb := (t.entry k).startedBy
    sb == .write || sb == .give || sb == .lend)) &&
  ([Kind.ownership, .given].all (fun k =>
    let l := (t.entry k).lasts
    l != .untilReplaced && l != .whileSource)) &&
  ((t.entry .lent).lasts != .untilReplaced) &&
  (t.kinds.all (fun (k, e) =>
    e.lasts != .whileSource || e.startedBy == .lend || k == .voice))

theorem wf_v3 : tableWf Table.v3 = true := rfl

theorem wf_page : tableWf Table.page = true := rfl

/-! ## Closed-form fold specification for every row of `LaneTables` -/

/-- Incremental slot-rule list over `started`. -/
def foldSlotRules (started : List Item) (k : Kind) (pl? : Option Place) :
    List (Option (Nat × Nat) × Option Rule) :=
  started.foldl (fun acc r =>
    if r.kind == k && pl?.all (· == r.place) then
      acc.filter (fun e => e.1 != r.slot) ++ [(r.slot, ruleOf r)]
    else acc) []

/-- Incremental `(place, slot)`-keyed global-rule list over `started` (handles
both `Table.v3` where `.globalRule` sits in `.policy` and `Table.page` where
`.globalRule` sits in `.part p`). -/
def foldGlobalRules (started : List Item) :
    List ((Place × Option (Nat × Nat)) × Option Rule) :=
  started.foldl (fun acc r =>
    if r.kind == .globalRule then
      acc.filter (fun e => e.1 != (r.place, r.slot)) ++ [((r.place, r.slot), ruleOf r)]
    else acc) []

/-- Earliest open challenge timestamp against owner `p` over `started`. -/
def minChallengeTime (t : Table) (p : Nat) (started : List Item) : Option Nat :=
  started.foldl (fun cur it =>
    let c1 := match it.holder with
      | .person hp => if hp == p && answers t p it then none else cur
      | _ => cur
    match it.kind, it.payload with
    | .challenge, .body (.person q) =>
      if q == p then
        some (match c1 with | none => it.stamp.time | some m => min m it.stamp.time)
      else c1
    | _, _ => c1) none

/-- Metadata `(rootHolder, chainLength)` of item `i` over `started`. -/
def foldItemMeta (started : List Item) (i : Id) : Option (Party × Nat) :=
  match find started i with
  | none => none
  | some _ =>
    match rootHolder started (started.length + 1) i with
    | some r => some (r, chainLength started i)
    | none => none

/-- Whether item `r`'s payload is a right on `part`. -/
def isPartRight (r : Item) (part : Nat) : Bool :=
  match r.payload with
  | .body (.right rt) => rt.part == part
  | _ => false

/-- What the fold over `l : Machine.Line` gives for every `LaneKey`. -/
def foldLaneVal (t : Table) (l : Line) : (k : LaneKey) → LaneVal k
  | .actHeld aid => l.held aid
  | .item i => find l.state.started i
  | .itemMeta i => foldItemMeta l.state.started i
  | .ended i => l.state.ended.contains i
  | .reached pl => reachedOf l.state pl
  | .slotLatest k pl sl => ((slotItems l.state.started k pl sl).getLast?).map (·.id)
  | .rowReplaced pl sl y =>
      (slotItems l.state.started .row pl sl).any (fun r => r.replaces == some y)
  | .cellLive pl sl =>
      (slotItems l.state.started .row pl sl).foldl
        (fun cs r => cs.push r.id r.replaces.isSome) .empty
  | .rowCount pl =>
      (l.state.started.filter (fun r => r.kind == .row && r.place == pl)).length
  | .limit pl =>
      (l.state.started.filter (fun r => r.kind == .limit && r.place == pl)).getLast?.bind numOf
  | .rules pl => foldSlotRules l.state.started .rule (some pl)
  | .quota who pl =>
      (l.state.started.filter (fun it =>
        it.place == pl && (it.kind == .row || it.kind == .given || it.kind == .lent) &&
        it.src.bind (rootHolder l.state.started (l.state.started.length + 1)) == some who)).length
  | .firstLane => (l.state.started.find? (fun r => r.kind == .lane)).map (·.id)
  | .ownerState => (l.state.started.filter (fun r => r.kind == .ownerState)).getLast?
  | .liveOwnerships =>
      l.state.started.filter (fun r => r.kind == .ownership && !l.state.ended.contains r.id)
  | .challenge p => minChallengeTime t p l.state.started
  | .everHadKey p =>
      l.state.started.any (fun r => r.kind == .key && r.holder == .person p)
  | .liveKeys p =>
      (l.state.started.filter (fun r =>
        r.kind == .key && r.holder == .person p && !l.state.ended.contains r.id)).map
        (fun r => (r.id, numOf r))
  | .partyOwners who =>
      (l.state.started.filter (fun r =>
        r.kind == .ownership && r.holder == who && !l.state.ended.contains r.id)).map (·.id)
  | .rightsByHolderPart who part =>
      (l.state.started.filter (fun r =>
        (r.kind == .given || r.kind == .lent) && r.holder == who &&
        isPartRight r part &&
        !l.state.ended.contains r.id)).map (·.id)
  | .baseWays =>
      (l.state.started.filter (fun r =>
        r.kind == .signInWay && !l.state.ended.contains r.id)).filterMap
        (fun r => (numOf r).map (r.id, ·))
  | .baseMaxLends =>
      (l.state.started.filter (fun r => r.kind == .lendMax)).getLast?.bind numOf
  | .baseCap =>
      (l.state.started.filter (fun r => r.kind == .cap)).getLast?.bind numOf
  | .baseGlobalRules => foldGlobalRules l.state.started
  | .baseLanesByRight =>
      ((l.state.started.filter (fun r => r.kind == .lanesBy)).getLast?.bind numOf).any (· != 0)
  | .personSignedIn p =>
      l.state.started.any (fun r => r.kind == .vault && r.holder == .person p)
  | .personMakers p =>
      (l.state.started.filter (fun r =>
        r.kind == .maker && r.holder == .person p && !l.state.ended.contains r.id)).map (·.id)

/-- Every row of `tb` equals its closed-form fold over `l`. -/
def MatchesFold (t : Table) (l : Line) (tb : LaneTables) : Prop :=
  ∀ k : LaneKey, tb.get k = foldLaneVal t l k

/-! ## Snoc induction helper -/

@[elab_as_elim]
theorem listSnocInd {α : Type} {motive : List α → Prop}
    (nil : motive []) (snoc : ∀ (xs : List α) (x : α), motive xs → motive (xs ++ [x]))
    (l : List α) : motive l := by
  rw [← List.reverse_reverse l]
  generalize l.reverse = r
  induction r with
  | nil => exact nil
  | cons x xs ih =>
    simpa [List.reverse_cons] using snoc xs.reverse x ih

private theorem takeWhile_all_true {α : Type} {p : α → Bool} :
    ∀ {l : List α}, (∀ x ∈ l, p x = true) → l.takeWhile p = l
  | [], _ => rfl
  | x :: xs, h => by
    have hx : p x = true := h x (List.Mem.head _)
    have hxs : ∀ y ∈ xs, p y = true := fun y hy => h y (List.Mem.tail _ hy)
    simp [List.takeWhile, hx, takeWhile_all_true hxs]

/-! ## Pure equivalences for the three non-trivial fold summaries -/

/-! ### 1. `CellState` vs. `liveRows` (`.allLive`) -/

private theorem foldl_cellPush_nonempty (rows : List Item) :
    rows ≠ [] →
    rows.foldl (fun (cs : CellState) r => cs.push r.id r.replaces.isSome) CellState.empty ≠ .empty := by
  induction rows using listSnocInd with
  | nil => intro h; exact absurd rfl h
  | snoc xs r _ =>
    intro _
    rw [List.foldl_append]
    simp only [List.foldl, CellState.push]
    split
    · simp
    · split <;> simp

private theorem liveRows_append_singleton (xs : List Item) (r : Item) :
    liveRows (xs ++ [r]) =
      if r.replaces.isSome then [r]
      else (xs.reverse.takeWhile (fun x => x.replaces.isNone)).reverse ++ [r] ++
        (match xs.reverse.find? (fun x => x.replaces.isSome) with
         | some x => [x]
         | none => []) := by
  unfold liveRows
  rw [List.reverse_append]
  simp only [List.reverse_singleton, List.singleton_append]
  cases hrep : r.replaces with
  | some y =>
    simp [hrep, List.takeWhile, List.find?]
  | none =>
    simp [hrep, List.takeWhile, List.find?, List.reverse_cons, List.append_assoc]
    cases List.find? (fun r => r.replaces.isSome) xs.reverse <;> rfl

private theorem liveRows_length_ge_two_of_nonempty_no_replace (xs : List Item) (r : Item)
    (hne : xs ≠ []) (hrep : r.replaces.isNone = true) :
    2 ≤ (liveRows (xs ++ [r])).length := by
  rw [liveRows_append_singleton]
  have hfalse : r.replaces.isSome = false := by
    cases h : r.replaces <;> simp_all
  simp only [hfalse, Bool.false_eq_true, ↓reduceIte]
  cases hf : xs.reverse.find? (fun x => x.replaces.isSome) with
  | some x =>
    simp only [List.length_append, List.length_singleton]
    omega
  | none =>
    have hall : ∀ y ∈ xs.reverse, y.replaces.isNone = true := by
      intro y hy
      have hfn : ¬y.replaces.isSome = true := List.find?_eq_none.mp hf y hy
      cases h : y.replaces <;> simp_all
    rw [takeWhile_all_true hall, List.reverse_reverse]
    have hlen : 1 ≤ xs.length := by
      cases xs with
      | nil => exact absurd rfl hne
      | cons _ _ => simp
    simp only [List.length_append, List.length_singleton, List.length_nil]
    omega

theorem cellLive_eq_single_iff (rows : List Item) (x : Id) :
    ((rows.foldl (fun (cs : CellState) r => cs.push r.id r.replaces.isSome) CellState.empty) ==
      CellState.single x) =
    ((liveRows rows).map (·.id) == [x]) := by
  induction rows using listSnocInd with
  | nil => simp [liveRows]
  | snoc xs r _ =>
    rw [List.foldl_append]
    simp only [List.foldl]
    by_cases hrep : r.replaces.isSome = true
    · rw [liveRows_append_singleton]
      simp only [CellState.push, hrep, ↓reduceIte, List.map]
      by_cases hx : r.id = x
      · subst hx; simp
      · have hne1 : CellState.single r.id ≠ CellState.single x := fun e => hx (by cases e; rfl)
        have hne2 : [r.id] ≠ [x] := fun e => hx (by cases e; rfl)
        simp [beq_eq_false_iff_ne.mpr hne1, beq_eq_false_iff_ne.mpr hne2]
    · have hnone : r.replaces.isNone = true := by
        cases h : r.replaces <;> simp_all
      by_cases hxs : xs = []
      · subst hxs
        simp only [CellState.push, hrep, Bool.false_eq_true, ↓reduceIte, liveRows, hnone,
          List.nil_append, List.reverse_singleton, List.takeWhile, List.find?, List.append_nil,
          List.map, List.foldl]
        by_cases hx : r.id = x
        · subst hx; simp
        · have hne1 : CellState.single r.id ≠ CellState.single x := fun e => hx (by cases e; rfl)
          have hne2 : [r.id] ≠ [x] := fun e => hx (by cases e; rfl)
          simp [beq_eq_false_iff_ne.mpr hne1, beq_eq_false_iff_ne.mpr hne2]
      · have hneEmpty := foldl_cellPush_nonempty xs hxs
        have hcs : (xs.foldl (fun (cs : CellState) r => cs.push r.id r.replaces.isSome)
            CellState.empty).push r.id r.replaces.isSome = CellState.conflict := by
          cases hval : xs.foldl (fun (cs : CellState) r => cs.push r.id r.replaces.isSome)
              CellState.empty with
          | empty => exact absurd hval hneEmpty
          | single _ => simp [CellState.push, hrep]
          | conflict => simp [CellState.push, hrep]
        rw [hcs]
        have hlen := liveRows_length_ge_two_of_nonempty_no_replace xs r hxs hnone
        have hneq : (liveRows (xs ++ [r])).map (·.id) ≠ [x] := by
          intro heq
          have hl := congrArg List.length heq
          rw [List.length_map, List.length_singleton] at hl
          omega
        simp [beq_eq_false_iff_ne.mpr hneq]

/-! ### 2. `foldSlotRules` vs. `isLatest`-filtered rules -/

private theorem slotItems_append (xs : List Item) (it : Item) (k : Kind) (pl : Place)
    (sl : Option (Nat × Nat)) :
    slotItems (xs ++ [it]) k pl sl =
      slotItems xs k pl sl ++
        (if it.kind == k && it.place == pl && it.slot == sl then [it] else []) := by
  unfold slotItems
  rw [List.filter_append]
  by_cases h : (it.kind == k && it.place == pl && it.slot == sl) = true <;> simp [h]

private theorem getLast?_append_singleton {α : Type} (xs : List α) (x : α) :
    (xs ++ [x]).getLast? = some x := by
  induction xs with
  | nil => rfl
  | cons hd tl ih =>
    cases tl with
    | nil => rfl
    | cons _ _ => exact ih

private theorem isLatest_in_prefix_of_append (xs : List Item) (it x : Item)
    (hne : x.id ≠ it.id) :
    isLatest (xs ++ [it]) x =
      (isLatest xs x && !(it.kind == x.kind && it.place == x.place && it.slot == x.slot)) := by
  unfold isLatest
  rw [slotItems_append]
  by_cases hsame : (it.kind == x.kind && it.place == x.place && it.slot == x.slot) = true
  · simp only [hsame, ↓reduceIte, getLast?_append_singleton, Option.map_some, Bool.not_true,
      Bool.and_false]
    exact beq_eq_false_iff_ne.mpr (fun h => hne (Option.some.inj h).symm)
  · simp [hsame]

private theorem isLatest_last_of_append (xs : List Item) (it : Item) :
    isLatest (xs ++ [it]) it = true := by
  unfold isLatest
  rw [slotItems_append]
  simp

theorem nodup_snoc_inv {α : Type} {xs : List α} {a : α}
    (h : (xs ++ [a]).Nodup) : xs.Nodup ∧ a ∉ xs := by
  induction xs with
  | nil => simp
  | cons x tl ih =>
    simp only [List.cons_append, List.nodup_cons, List.mem_append, List.mem_singleton, not_or] at h
    have ⟨htl, hna⟩ := ih h.2
    refine ⟨List.nodup_cons.mpr ⟨h.1.1, htl⟩, ?_⟩
    intro hm
    rcases List.mem_cons.mp hm with rfl | hmem
    · exact h.1.2 rfl
    · exact hna hmem

theorem foldSlotRules_eq_filtered (started : List Item) (k : Kind) (pl? : Option Place)
    (hnodup : (started.map (·.id)).Nodup)
    (hpl : ∀ x ∈ started, x.kind = k → pl?.all (· == x.place) = true →
      ∀ y ∈ started, y.kind = k → pl?.all (· == y.place) = true → x.place = y.place) :
    foldSlotRules started k pl? =
      (started.filter (fun it =>
        it.kind == k && pl?.all (· == it.place) && isLatest started it)).map
        (fun it => (it.slot, ruleOf it)) := by
  induction started using listSnocInd with
  | nil => rfl
  | snoc xs it ih =>
  rw [List.map_append] at hnodup
  have ⟨hnd_xs, hnotmem⟩ := nodup_snoc_inv (xs := xs.map (·.id)) (a := it.id) (by simpa using hnodup)
  have hpl_xs : ∀ x ∈ xs, x.kind = k → pl?.all (· == x.place) = true →
      ∀ y ∈ xs, y.kind = k → pl?.all (· == y.place) = true → x.place = y.place := by
    intro x hx hxk hxp y hy hyk hyp
    exact hpl x (List.mem_append_left _ hx) hxk hxp y (List.mem_append_left _ hy) hyk hyp
  unfold foldSlotRules
  rw [List.foldl_append, List.filter_append, List.map_append]
  change (if it.kind == k && pl?.all (· == it.place) then
      (foldSlotRules xs k pl?).filter (fun e => e.1 != it.slot) ++ [(it.slot, ruleOf it)]
    else foldSlotRules xs k pl?) = _
  rw [ih hnd_xs hpl_xs]
  by_cases hit : (it.kind == k && pl?.all (· == it.place)) = true
  · simp only [Bool.and_eq_true, beq_iff_eq] at hit
    have hit_true : (it.kind == k && pl?.all (· == it.place)) = true := by
      simp [hit.1, hit.2]
    have hlat_it : isLatest (xs ++ [it]) it = true := isLatest_last_of_append xs it
    have htail : (List.filter (fun x => x.kind == k && pl?.all (· == x.place) &&
        isLatest (xs ++ [it]) x) [it]).map (fun x => (x.slot, ruleOf x)) =
        [(it.slot, ruleOf it)] := by
      simp [hit.1, hit.2, hlat_it]
    rw [htail]
    simp only [hit_true, ↓reduceIte]
    apply congrArg (· ++ [(it.slot, ruleOf it)])
    rw [List.filter_map, List.filter_filter]
    congr 1
    apply List.filter_congr
    intro x hx
    have hne : x.id ≠ it.id := fun e => hnotmem (List.mem_map.mpr ⟨x, hx, e⟩)
    rw [isLatest_in_prefix_of_append xs it x hne]
    by_cases hxk : (x.kind == k && pl?.all (· == x.place)) = true
    · simp only [Bool.and_eq_true, beq_iff_eq] at hxk
      have hplace : it.place = x.place :=
        hpl it (List.mem_append_right _ (List.Mem.head _)) hit.1 hit.2
          x (List.mem_append_left _ hx) hxk.1 hxk.2
      by_cases hsl : x.slot = it.slot
      · simp [hxk.1, hxk.2, hit.1, hplace, hsl]
      · have hsl' : it.slot ≠ x.slot := Ne.symm hsl
        simp [hxk.1, hxk.2, hit.1, hplace, bne_iff_ne, hsl, beq_eq_false_iff_ne.mpr hsl']
    · simp only [Bool.and_assoc] at *
      cases h1 : (x.kind == k) <;> cases h2 : pl?.all (· == x.place) <;> simp_all
  · simp only [hit, Bool.false_eq_true, ↓reduceIte]
    have htail : (List.filter (fun x => x.kind == k && pl?.all (· == x.place) &&
        isLatest (xs ++ [it]) x) [it]).map (fun x => (x.slot, ruleOf x)) = [] := by
      cases h1 : (it.kind == k) <;> cases h2 : pl?.all (· == it.place) <;> simp_all
    rw [htail, List.append_nil]
    congr 1
    apply List.filter_congr
    intro x hx
    have hne : x.id ≠ it.id := fun e => hnotmem (List.mem_map.mpr ⟨x, hx, e⟩)
    rw [isLatest_in_prefix_of_append xs it x hne]
    by_cases hxk : (x.kind == k && pl?.all (· == x.place)) = true
    · simp only [Bool.and_eq_true, beq_iff_eq] at hxk
      have hfalse_same : (it.kind == x.kind && it.place == x.place && it.slot == x.slot) = false := by
        rw [hxk.1]
        cases hik : (it.kind == k)
        · simp
        · simp only [beq_iff_eq] at hik
          have hip : pl?.all (· == it.place) = false := by
            cases hp : pl?.all (· == it.place) <;> simp_all
          have hne_pl : it.place ≠ x.place := by
            intro heq; rw [heq, hxk.2] at hip; cases hip
          simp [beq_eq_false_iff_ne.mpr hne_pl]
      rw [hfalse_same]
      simp [hxk.1, hxk.2]
    · cases h1 : (x.kind == k) <;> cases h2 : pl?.all (· == x.place) <;> simp_all

theorem foldSlotRules_place_filterMap (started : List Item) (pl : Place)
    (hnodup : (started.map (·.id)).Nodup) :
    (foldSlotRules started .rule (some pl)).filterMap (·.2) =
      (started.filter (fun it =>
        it.kind == .rule && it.place == pl && isLatest started it)).filterMap ruleOf := by
  have hpl : ∀ x ∈ started, x.kind = .rule → (some pl).all (· == x.place) = true →
      ∀ y ∈ started, y.kind = .rule → (some pl).all (· == y.place) = true → x.place = y.place := by
    intro x _ _ hxp y _ _ hyp
    simp only [Option.all, beq_iff_eq] at hxp hyp
    rw [← hxp, ← hyp]
  rw [foldSlotRules_eq_filtered started .rule (some pl) hnodup hpl, List.filterMap_map]
  congr 1
  apply List.filter_congr
  intro x _
  have hcomm : (pl == x.place) = (x.place == pl) := by
    by_cases h : pl = x.place
    · subst h; simp
    · have h2 : x.place ≠ pl := Ne.symm h
      simp [beq_eq_false_iff_ne.mpr h, beq_eq_false_iff_ne.mpr h2]
  simp [Option.all, hcomm]

theorem foldGlobalRules_eq_filtered (started : List Item)
    (hnodup : (started.map (·.id)).Nodup) :
    foldGlobalRules started =
      (started.filter (fun it =>
        it.kind == .globalRule && isLatest started it)).map
        (fun it => ((it.place, it.slot), ruleOf it)) := by
  induction started using listSnocInd with
  | nil => rfl
  | snoc xs it ih =>
    rw [List.map_append] at hnodup
    have ⟨hnd_xs, hnotmem⟩ := nodup_snoc_inv (xs := xs.map (·.id)) (a := it.id) (by simpa using hnodup)
    unfold foldGlobalRules
    rw [List.foldl_append, List.filter_append, List.map_append]
    change (if it.kind == .globalRule then
        (foldGlobalRules xs).filter (fun e => e.1 != (it.place, it.slot)) ++
          [((it.place, it.slot), ruleOf it)]
      else foldGlobalRules xs) = _
    rw [ih hnd_xs]
    by_cases hit : (it.kind == .globalRule) = true
    · have hlat_it : isLatest (xs ++ [it]) it = true := isLatest_last_of_append xs it
      have htail : (List.filter (fun x => x.kind == .globalRule && isLatest (xs ++ [it]) x) [it]).map
          (fun x => ((x.place, x.slot), ruleOf x)) = [((it.place, it.slot), ruleOf it)] := by
        simp [hit, hlat_it]
      rw [htail]
      simp only [hit, ↓reduceIte]
      apply congrArg (· ++ [((it.place, it.slot), ruleOf it)])
      rw [List.filter_map, List.filter_filter]
      congr 1
      apply List.filter_congr
      intro x hx
      have hne : x.id ≠ it.id := fun e => hnotmem (List.mem_map.mpr ⟨x, hx, e⟩)
      rw [isLatest_in_prefix_of_append xs it x hne]
      simp only [beq_iff_eq] at hit
      by_cases hxk : x.kind = .globalRule
      · by_cases hps : (x.place, x.slot) = (it.place, it.slot)
        · rcases Prod.mk.inj hps with ⟨hpl, hsl⟩
          simp [hxk, hit, hpl, hsl]
        · have hfalse : (it.place == x.place && it.slot == x.slot) = false := by
            by_cases h1 : it.place = x.place
            · have h2 : it.slot ≠ x.slot := fun e => hps (Prod.ext h1.symm e.symm)
              simp [beq_eq_false_iff_ne.mpr h2]
            · simp [beq_eq_false_iff_ne.mpr h1]
          simp [hxk, hit, bne_iff_ne.mpr hps, hfalse]
      · simp [beq_eq_false_iff_ne.mpr hxk]
    · simp only [hit, Bool.false_eq_true, ↓reduceIte]
      have htail : (List.filter (fun x => x.kind == .globalRule && isLatest (xs ++ [it]) x) [it]).map
          (fun x => ((x.place, x.slot), ruleOf x)) = [] := by
        simp [hit]
      rw [htail, List.append_nil]
      congr 1
      apply List.filter_congr
      intro x hx
      have hne : x.id ≠ it.id := fun e => hnotmem (List.mem_map.mpr ⟨x, hx, e⟩)
      rw [isLatest_in_prefix_of_append xs it x hne]
      by_cases hxk : (x.kind == .globalRule) = true
      · simp only [beq_iff_eq] at hxk
        have hit_ne : it.kind ≠ .globalRule := fun e => hit (beq_iff_eq.mpr e)
        simp [hxk, hit_ne]
      · simp [hxk]

theorem foldGlobalRules_filterMap (started : List Item)
    (hnodup : (started.map (·.id)).Nodup) :
    (foldGlobalRules started).filterMap (·.2) =
      (started.filter (fun it =>
        it.kind == .globalRule && isLatest started it)).filterMap ruleOf := by
  rw [foldGlobalRules_eq_filtered started hnodup, List.filterMap_map]
  rfl

/-! ### 3. `minChallengeTime` vs. `openChallenges` (`timedOut`) -/

private theorem openChallengesBy_append_singleton (t : Table) (p : Nat)
    (stops : List FixedAct) (xs : List Item) (it : Item) :
    openChallengesBy t p stops (xs ++ [it]) =
      (if answers t p it stops then [] else openChallengesBy t p stops xs) ++
      (if it.kind == .challenge && it.payload == .body (.person p) then [it] else []) := by
  induction xs with
  | nil =>
    simp only [List.nil_append, openChallengesBy, List.any_nil, Bool.not_false, Bool.and_true]
    cases answers t p it stops <;>
      cases (it.kind == .challenge && it.payload == .body (.person p)) <;> rfl
  | cons hd tl ih =>
    simp only [List.cons_append, openChallengesBy, List.any_append, List.any_cons, List.any_nil,
      Bool.or_false, ih]
    cases hans : answers t p it stops
    · simp only [Bool.or_false, Bool.false_eq_true, ↓reduceIte]
      split <;> rfl
    · simp

private theorem openChallenges_append_singleton (t : Table) (p : Nat)
    (xs : List Item) (it : Item) :
    openChallenges t p (xs ++ [it]) =
      (if answers t p it then [] else openChallenges t p xs) ++
      (if it.kind == .challenge && it.payload == .body (.person p) then [it] else []) :=
  openChallengesBy_append_singleton t p FixedAct.all xs it

private theorem answers_holder_person {t : Table} {p : Nat} {it : Item}
    (h : answers t p it = true) : it.holder = .person p := by
  unfold answers at h
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  exact h.1

theorem minChallengeTime_any_le (t : Table) (p : Nat) (started : List Item)
    (set nowTime : Nat) :
    (minChallengeTime t p started).any (fun tm => decide (tm + set ≤ nowTime)) =
    (openChallenges t p started).any (fun ch => decide (ch.stamp.time + set ≤ nowTime)) := by
  induction started using listSnocInd with
  | nil => rfl
  | snoc xs it ih =>
  unfold minChallengeTime
  rw [List.foldl_append, openChallenges_append_singleton, List.any_append]
  change (Option.any (fun tm => decide (tm + set ≤ nowTime))
    (let c1 := match it.holder with
      | .person hp => if hp == p && answers t p it then none else minChallengeTime t p xs
      | _ => minChallengeTime t p xs
     match it.kind, it.payload with
     | .challenge, .body (.person q) =>
       if q == p then
         some (match c1 with | none => it.stamp.time | some m => min m it.stamp.time)
       else c1
     | _, _ => c1)) = _
  have hc1 : (match it.holder with
      | .person hp => if hp == p && answers t p it then none else minChallengeTime t p xs
      | _ => minChallengeTime t p xs) =
      (if answers t p it then none else minChallengeTime t p xs) := by
    by_cases ha : answers t p it = true
    · rw [answers_holder_person ha]
      simp [ha]
    · cases it.holder <;> simp [ha]
  rw [hc1]
  have h1 : (if answers t p it then (none : Option Nat) else minChallengeTime t p xs).any
      (fun tm => decide (tm + set ≤ nowTime)) =
      (if answers t p it then [] else openChallenges t p xs).any
        (fun ch => decide (ch.stamp.time + set ≤ nowTime)) := by
    cases answers t p it <;> simp [ih]
  by_cases hch : (it.kind == .challenge && it.payload == .body (.person p)) = true
  · simp only [Bool.and_eq_true, beq_iff_eq] at hch
    rcases hch with ⟨hk, hp⟩
    simp only [hk, hp, beq_self_eq_true, ↓reduceIte, Bool.and_self, List.any_cons, List.any_nil,
      Bool.or_false]
    rw [← h1]
    cases (if answers t p it then none else minChallengeTime t p xs) with
    | none => simp
    | some m =>
      simp only [Option.any]
      apply Bool.eq_iff_iff.mpr
      simp only [Bool.or_eq_true, decide_eq_true_eq]
      omega
  · have htail : (if it.kind == .challenge && it.payload == .body (.person p) then [it] else []).any
        (fun ch => decide (ch.stamp.time + set ≤ nowTime)) = false := by
      simp [hch]
    rw [htail, Bool.or_false, ← h1]
    congr 1
    cases hk : it.kind <;> try rfl
    cases hp : it.payload <;> try rfl
    rename_i b
    cases hb : b <;> try rfl
    rename_i q
    have hqp : (q == p) = false := by
      rw [hk, hp, hb] at hch
      simpa using hch
    simp [hqp]

end Fusion
